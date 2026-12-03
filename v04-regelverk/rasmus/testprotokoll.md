**Server:** elev-20 (webbserver i DMZ) · **Testad av:** Rasmus · **Regelverk:** [`zon.nft`](zon.nft) · **Testfall:** [`testfall.csv`](testfall.csv)

| Förbättring | Ändring | Bevis |
|---|---|---|
| Begränsa F13 till dnf-adressen | F13 ersatt av **D7**: `oifname "eth0" ip daddr 146.75.122.132 tcp dport 443`. Repona pekar på `baseurl=https://dl.rockylinux.org/...` i stället för mirrorlist. Molnbrandväggen ut ändrad från 0.0.0.0/0 till 146.75.122.132/32 | T6-till, T6-nek, `dnf makecache --refresh` |
| Begränsa D4 till NTP-adresserna | **D4** bara till 213.239.239.164 och 213.239.239.165 (ntp2.hetzner.de), i nft och molnbrandväggen | `chronyc sources`: `^* ntp2.hetzner.de` |
| `ct state invalid drop` i `ut` | Tillagd direkt efter `established,related` | `nft list chain inet zon ut` |
| kern.* över TLS, ta bort D5 (514) och gör om T2 | `60-brandvagg.conf` (kern.* till 514) flyttad till `/root`. Diskkön flyttad in i `50-tls.conf`, som skickar allt över TLS 6514. Regeln för 514 borttagen ur nft | ZON-UT-DROP i Wazuh efter ändringen, T2-nek, T1-till |
| T9–T11 från jump | Körda på jump | T9, T10, T11 nedan |

## Steg för steg

**1. dnf mot en fast adress**
- Kopia: `/root/yum.repos.d.bak`.
- `dnf config-manager --save --setopt=<repo>.mirrorlist= --setopt=<repo>.baseurl=https://dl.rockylinux.org/pub/rocky/$releasever/<repo>/$basearch/os/` för baseos, appstream och extras.
- `getent hosts dl.rockylinux.org` gav 146.75.122.132.
- `sudo dnf makecache --refresh` gav "Metadata cache created", både efter nft-ändringen och efter molnbrandväggen.

**2. zon.nft**
- Kopior: `/etc/nftables/zon.nft.bak-e20` (före ändringarna) och `/root/zon.nft.bak-e20-2` (före borttagningen av 514).
- Kontroll före varje laddning: `sudo nft -c -f /etc/nftables/zon.nft` gav inga fel.
- Laddning: `sudo nft -f /etc/nftables/zon.nft`. Sedan testade jag inloggning via jump i ett nytt fönster, och den fungerade.
- `systemctl is-enabled nftables` gav `enabled`. `/etc/sysconfig/nftables.conf` innehåller `include "/etc/nftables/zon.nft"`, så reglerna laddas vid omstart.
- Kommentarerna döptes om så att de stämmer med gruppens flödestabell: D7 webb från ctf → **D10**, D8 zonvakt → **D9**, D5-TLS → **D5**.

**3. Molnbrandväggen** (`moln brandvägg regel …` på jump)

Jag lade in de smala reglerna först och tog bort de breda sedan, så att det aldrig fanns ett glapp.

| Före | Efter |
|---|---|
| in tcp 80 0.0.0.0/0 "F3 webb från internet" | in tcp 80 0.0.0.0/0 "F8 webb från internet" |
| out udp 123 0.0.0.0/0 "D4 NTP" | out udp 123 213.239.239.164/32 "D4 NTP Hetzner 1" |
| | out udp 123 213.239.239.165/32 "D4 NTP Hetzner 2" |
| out tcp 443 0.0.0.0/0 "D7" | out tcp 443 146.75.122.132/32 "D7 dnf bara till Rockys paketserver" |
| out tcp 80 0.0.0.0/0 "HTTP för att hämta certifikat" | borttagen (dnf använder bara 443, CA-certifikatet finns lokalt) |

**4. kern.* över TLS**
- Kopior: `/root/60-brandvagg.conf.bak-e20` och `/root/50-tls.conf.bak-e20`.
- `50-tls.conf` saknar väljare, så den skickar **alla** meddelanden, även kern, över TLS till 172.20.1.58:6514. `60-brandvagg.conf` skickade en extra kopia av kern.* i klartext på 514.
- Jag lade till `queue.type="LinkedList" queue.filename="fwd_tls" queue.saveOnShutdown="on" action.resumeRetryCount="-1"` i `50-tls.conf`, så att inget tappas om loggservern är nere. Sedan flyttade jag `60-brandvagg.conf` till `/root`.
- `sudo rsyslogd -N1` gav inga fel. Efter `systemctl restart rsyslog` var tjänsten `active (running)`. Varningarna "certificate/key file is not set" betyder att elev-20 saknar eget klientcertifikat. Servern verifieras ändå mot `ca.pem`.
- **Bevis:** T3 (port 80 till log) kl. 13:11:31 UTC gav `ZON-UT-DROP ... OUT=eth1 SRC=172.20.1.120 DST=172.20.1.58 ... DPT=80 SYN` i `journalctl -k`. Samma rad syns i Wazuh (`wazuh-archives-*`, `location: *elev-20* and full_log: "ZON-UT-DROP"`, 5 träffar), och det är efter att klartextvägen togs bort. Testmeddelandet `logger "TLS-TEST-RASMUS ..."` syns också (1 träff).

## Resultat

| Test | Var | Mål | Väntat | Fick | Tid (UTC) |
|---|---|---|---|---|---|
| T1-till | elev-20 | 172.20.1.58:6514 (D5 TLS) | oppen | rc 0 | 13:37 |
| T2-nek | elev-20 | 172.20.1.58:514 (klartext borttagen) | tyst | rc 124 | 13:37 |
| T3-nek | elev-20 | 172.20.1.58:80 | tyst + ZON-UT-DROP i Wazuh | rc 124, syns i Wazuh | 13:11 |
| T6-till | elev-20 | dl.rockylinux.org:443 (D7) | oppen | rc 0 | 13:37 |
| T6-nek | elev-20 | 1.1.1.1:443 | tyst | rc 124 | 13:37 |
| T9-till | jump | elev-20:22 (D1) | oppen | rc 0 | 13:39 |
| T10-nek | jump | elev-20:80 (D10 bara ctf) | tyst | rc 124 | 13:39 |
| T11-nek | jump | elev-20:7520 (D9 bara ctf) | tyst | rc 124 | 13:39 |

Kommando: `timeout 3 bash -c '</dev/tcp/MÅL/PORT'; echo $?`. 0 = öppen, 124 = tyst (timeout). T9–T11 körs från jump, eftersom trafik från elev-20 till sig själv går via `lo` och alltid släpps.

## Lärdomar
1. Första sökningen `full_log: *ZON-UT-DROP*` gav inga träffar fast loggarna kom fram. Bindestrecken gör att Wazuh delar upp texten i flera ord, och då matchar inte jokertecknen. Med citattecken, `full_log: "ZON-UT-DROP"`, fanns raderna. Jag kontrollerade att kedjan fungerade (senaste träffen från elev-20 var efter omstarten) innan jag drog slutsatsen att det var sökningen som var fel.
2. Första laddningen av nft gjorde jag utan nödbroms. Det gick bra, eftersom den öppna sessionen hölls uppe av `established,related`. Vid andra laddningen startade jag nödbromsen först.

## Kvarstående risk
- **D7:** dl.rockylinux.org ligger bakom Fastly (CDN). Byter adressen slutar dnf att fungera. Kontrollera med `getent hosts dl.rockylinux.org` och uppdatera nft och molnbrandväggen.
