# Rasmus – Webbserver i DMZ (elev-20): regelverk och säkerhetsplan

**Ansvarig:** Rasmus (team Kossorna)
**Server:** elev-20, webbserver i DMZ
**Regelverk:** [`zon.nft`](zon.nft) · **Tester:** [`testfall.csv`](testfall.csv), [`testprotokoll.md`](testprotokoll.md) · **Teamets flödestabell:** `v03-zonmodell/`

Den här filen är både säkerhetsplanen (varför) och regelverkets dokumentation (vad och hur det är testat). Avsnitt 1–2 och 7–9 förklarar *varför*. Avsnitt 3–6 och 10 visar *vad* regelverket gör och hur det är testat.

---

## 1. Vad som skyddas och varför den ligger i DMZ

elev-20 är teamets publika webbserver. Den är klassad **medel**: den innehåller ingen känslig data själv, men om den står still förlorar verksamheten sin webbtjänst.

Den ligger i en egen zon, DMZ, eftersom den är den enda servern som tar emot trafik från internet. Den är därför den server som mest troligt blir hackad. DMZ ska se till att en angripare som tar över webbservern **inte kommer vidare** till något viktigare.

| Gränssnitt | Nät | Används till |
|---|---|---|
| eth0 | Internet | Webb in (80/443), uppdateringar (bara Rockys paketserver) och NTP (bara Hetzner) ut |
| eth1 | Labbnätet 172.20.1.0/24 | Jump, ctf-kontroller, loggservern |
| eth2 | Teamnätet (10.40.5.37) | Adminservern, ICMP inom teamet |

## 2. Grundregel: allt är nekat i båda riktningarna

Båda kedjorna (`in` och `ut`) har `policy drop`. Bara flöden som står i flödestabellen är tillåtna.

- **Inkommande** nekas så att ingen kan nå tjänster som inte ska vara publika.
- **Utgående** nekas så att en hackad webbserver inte kan ringa hem, ladda ner verktyg eller skicka ut data.

Först i båda kedjorna står `ct state established,related accept`, så att svar på tillåtna anslutningar kommer fram. Direkt efter står `ct state invalid drop`, som slänger trasiga paket som inte hör till någon anslutning. Trafik inom servern (`lo`) är tillåten. Allt annat som nekas loggas med prefixet `ZON-IN-DROP` eller `ZON-UT-DROP`. Undantaget är F10 (se avsnitt 5).

## 3. Flödestabell

**D = kursens flöden** (labbnätet 172.20.1.x). **F = teamets flöden** (från `v03-zonmodell/`). Varje id står som kommentar på regeln i `zon.nft`.

| ID | Riktning | Från | Till | Port | Varför |
|---|---|---|---|---|---|
| D1 | in | jump 172.20.1.2 | elev-20 | TCP/22 | SSH för administration, bara via jump |
| D2 | in | ctf 172.20.1.10 | elev-20 | TCP/22 | Kontrollskriptet loggar in |
| D3 | ut | elev-20 | DNS 185.12.64.1–.2 | 53 TCP/UDP | Namnuppslag, bara mot de egna resolvrarna |
| D4 | ut | elev-20 | Hetzners NTP 213.239.239.164, .165 (eth0) | UDP/123 | Rätt tid, krävs för att loggarna ska kunna korreleras |
| D5 | ut | elev-20 | log 172.20.1.58 | TCP/6514 | Syslog över TLS, allt inklusive kern.* (klartext 514 borttagen 3/12) |
| D6 | ut | elev-20 | DHCP-server | UDP 68→67 | Förnya adressen |
| D7 | ut | elev-20 | Rockys paketserver 146.75.122.132 (eth0) | TCP/443 | Säkerhetsuppdateringar med dnf. Ersätter F13 |
| D9 | in | ctf 172.20.1.10 | elev-20 | TCP/7520 | zonvakt-kontroll i U7.3 (hette D8) |
| D10 | in | ctf 172.20.1.10 | elev-20 | TCP/80 | Webbkontroll i U7.2 (hette D7) |
| F1 | in/ut | teamnätet (eth2) | elev-20 | ICMP | Ping för felsökning inom teamet |
| F3 | in | adminservern 10.40.5.2 | elev-20 | TCP/22 | SSH från teamets admin |
| F8 | in | internet (eth0) | elev-20 | TCP/80, 443 | Webbtjänsten, det enda som ska vara publikt |
| F10 | ut | elev-20 | adminservern 10.40.5.2 | nya anslutningar | **Neka.** En kapad webbserver ska inte kunna nå admin. |
| ~~F13~~ | ut | elev-20 | internet (eth0) | TCP/80, 443 | **Borttagen 3/12.** För bred, ersatt av D7 |

## 4. Vad regelverket släpper mer än tabellen

Det här är medvetna avvikelser. Jag skriver ut dem så att ingen tror att regelverket är snävare än det är.

- **F1 släpper all ICMP**, inte bara echo-request som teamets tabell säger. Det gäller in och ut på eth2. Skäl: felmeddelanden som "destination unreachable" behövs för felsökning. Risk: fler ICMP-typer än nödvändigt är öppna på teamnätet. Snävare variant: `icmp type echo-request`.
- **F8 släpper alla källor på internet** till 80 och 443. Det är meningen med en publik webbserver.
- ~~**F13 och D4 går till alla adresser på internet.**~~ **Åtgärdat 3/12 efter Peters kommentar.** dnf använder nu `baseurl=https://dl.rockylinux.org/...` i stället för mirrorlist, så D7 kan låsas till 146.75.122.132:443. D4 går bara till Hetzners två NTP-adresser. Samma begränsning finns i molnbrandväggen (/32). Kvarvarande risk: dl.rockylinux.org ligger bakom Fastly, så adressen kan ändras. Kontrollera med `getent hosts dl.rockylinux.org`.

## 5. F10 – vad regeln faktiskt gör

Regeln `ip daddr 10.40.5.2 drop` stoppar bara **nya** anslutningar från min server till adminservern. Regeln `ct state established,related accept` står först i kedjan. Därför går svaren på SSH från adminservern (F3) ut som vanligt. Det är rätt: admin ska kunna logga in på mig, men jag ska inte kunna öppna något mot admin.

Det F10 kastar loggas **inte**, eftersom regeln står före loggregeln. Vill man se försök mot admin i loggen behöver regeln ett `log prefix`.

## 6. Flöden i teamets tabell som inte finns här

- **F5 (syslog till teamets server .5) är struken.** Martins elev-36 (.5) tar inte emot loggar. Jag skickar till kursens loggserver via D5 (TLS) i stället, som Gabriel och Martin.
- **F7 (övervakning från .33) är inte gjord.** Teamet har inte bestämt någon övervakningsport. Ping från .33 släpps in av F1.

## 7. Skydd mot lateral rörelse

Om webbservern blir hackad ska angriparen inte kunna gå vidare.

- **F10** stoppar alla nya anslutningar från webbservern till adminservern 10.40.5.2. Adminservern får SSH:a in (F3), men DMZ får aldrig börja prata med admin.
- **Inga flöden till interna servrar.** Webbservern har ingen regel ut mot databasen eller andra servrar. Det som inte står i tabellen nekas.
- **SSH ut är nekat** (test T7). En angripare kan inte hoppa vidare med SSH från webbservern.
- **DNS bara mot Hetzner** (test T5). Det försvårar DNS-tunnlar mot egna servrar.
- **443 ut bara till Rockys paketserver** (test T6-nek). En angripare kan inte skicka ut data över HTTPS till en egen server.

## 8. Loggning

- Allt som droppas loggas med prefixen `ZON-IN-DROP` och `ZON-UT-DROP`, högst 10 per minut så att loggen inte översvämmas.
- Loggarna skickas till loggservern 172.20.1.58 över TLS (tcp/6514). En angripare med root på webbservern kan radera lokala loggar, men inte det som redan har skickats.
- Även brandväggsloggarna (kern.*) går över TLS. Klartextvägen på tcp/514 är borttagen. rsyslog har en diskkö (`queue.type="LinkedList"`, `action.resumeRetryCount="-1"`), så inget tappas om loggservern är nere en stund. Verifierat i Wazuh 2026-12-03 (se testprotokollet).
- Från loggarna går det att se försök att nå stängda portar in, och försök från en hackad server att ta sig ut.

## 9. Härdning med SELinux

- SELinux körs i **enforcing**, både nu och efter omstart (U7.1).
- Webbinnehållet i `/srv/zonwebb` har rätt kontext via `semanage fcontext`, så att den tål en relabel (U7.2).
- Tjänsten zonvakt kör i en egen domän, `zonvakt_t`, som inte är permissiv (U7.3).
- Även om webbprocessen tas över begränsar SELinux vilka filer och portar den kommer åt.

## 10. Tester

Utfallsord: **oppen** = anslutningen gick fram. **avvisad** = snabbt nej (RST eller ICMP-fel). **tyst** = inget svar före timeout.

Varje nekat test går mot en port där **en tjänst lyssnar** (eller som är en vanlig tjänst). Då bevisar `tyst` att det är filtret som stoppar, inte att inget lyssnar.

| Test | Regel | Var det körs | Väntat | Fick |
|---|---|---|---|---|
| T1 | D5, 6514 till log (TLS) | elev-20 | oppen | oppen |
| T2 | ingen regel, 514 till log (klartext borttagen) | elev-20 | tyst | tyst |
| T3 | ingen regel, 80 till log | elev-20 | tyst | tyst |
| T4 | D3, DNS över TCP till Hetzner | elev-20 | oppen | oppen |
| T5 | ingen regel, DNS till 1.1.1.1 | elev-20 | tyst | tyst |
| T6-till | D7, 443 till dl.rockylinux.org | elev-20 | oppen | oppen |
| T6-nek | ingen regel, 443 till 1.1.1.1 | elev-20 | tyst | tyst |
| T7 | ingen regel, SSH ut till internet | elev-20 | tyst | tyst |
| T8 | F10, SSH till adminservern | elev-20 | tyst | tyst |
| T9 | D1, SSH från jump | jump | oppen | oppen |
| T10 | D10, jump till port 80 | jump | tyst | tyst |
| T11 | D9, jump till zonvakt 7520 | jump | tyst | tyst |

T1–T8 kördes med `./test.sh` på elev-20. T1, T2, T3 och T6 kördes om för hand 2026-12-03 efter Peters ändringar. T9–T11 kördes på jump 2026-12-03 13:39 UTC med samma anslutningstest (`timeout 3 bash -c '</dev/tcp/elev-20/PORT'`). De får inte köras från elev-20 mot sig själv, för då går trafiken via `lo` och släpps alltid.

T10 är det interna testet: httpd lyssnar på 80, ctf når den (D10), men jump nekas. T11 visar samma sak för zonvakt (D9). Det visar mikrosegmentering på labbnätet.

Före varje laddning kontrolleras syntaxen med `nft -c -f zon.nft`.

**Testas för hand** (skriptet kan bara TCP):
- F1: `ping -c 2 10.40.5.5` ska svara. `ping -c 2 10.40.5.2` ska vara tyst (F10 står före F1). Med `tcpdump -nn -i eth2 icmp` syns att pingen till .2 aldrig lämnar servern.
- F8: `curl -I http://<publik adress>/` från din egen dator ska ge svar.

Kolumnen `faktiskt` i `testfall.csv` kommer från körningen av `test.sh`. Där ett test kördes om för hand står returkod och tid.

## 11. Kvarstående risker

| Risk | Varför den finns kvar | Vad som kunde göras |
|---|---|---|
| ~~F13 släpper tcp 80/443 till hela internet~~ | **Åtgärdat 3/12:** D7 bara till 146.75.122.132:443 (nft + moln) | – |
| D7:s adress kan ändras | dl.rockylinux.org ligger bakom Fastly (CDN) | Kontrollera med `getent hosts`, eller använd en intern spegel |
| ~~D4 NTP till hela internet~~ | **Åtgärdat 3/12:** bara Hetzners två NTP-adresser (nft + moln) | – |
| ~~D5 syslog i klartext på tcp/514 är kvar~~ | **Åtgärdat 3/12:** kern.* går över TLS, 514 borttagen, T2 ger tyst | – |
| F1 släpper all ICMP från teamnätet | Enkelt vid felsökning | Begränsa till echo-request och echo-reply |
| Webbtjänsten själv kan ha sårbarheter | Paketfiltret ser bara portar, inte innehåll | Uppdatera regelbundet; en WAF kunde stoppa angrepp mot appen |

## 12. Ändringar efter Peters kommentar (2026-12-03)

| Vad | Före | Efter |
|---|---|---|
| Trasiga paket i `ut` | saknades | `ct state invalid drop` direkt efter `established,related` |
| dnf ut | F13: tcp 80, 443 till hela internet | D7: tcp 443 bara till 146.75.122.132 (nft + moln /32) |
| NTP ut | D4: udp 123 till hela internet | D4: bara 213.239.239.164 och .165 (nft + moln /32) |
| Loggning | kern.* i klartext på 514 + allt annat över TLS 6514 | allt över TLS 6514, med diskkö. 514 borttagen ur nft |
| Namn | D7 webb ctf, D8 zonvakt, D5-TLS | D10, D9, D5 (samma som gruppens flödestabell) |

Bevis och kommandon finns i [`testprotokoll.md`](testprotokoll.md).
