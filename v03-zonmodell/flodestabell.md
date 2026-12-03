## Översikt: alla flöden

Varje rad är ett flöde som en verksamhetsfunktion behöver. **Allt som inte står i tabellen är nekat, både inkommande och utgående** (policy drop i nftables och standard-neka i molnbrandväggen).

Flöden inom det privata nätet (10.40.5.0/24) filtreras på värden, eftersom molnbrandväggen inte ser dem.

### F-flöden – mellan zonerna

| ID | Källa | Mål | Protokoll/port | Riktning | Beslut | Motivering (verksamhetsfunktion) | Filtreras var |
| --- | --- | --- | --- | --- | --- | --- | --- |
| F1 | Alla teamservrar | Alla teamservrar | ICMP echo-request | Båda (källa ut, mål in) | Tillåt | Felsökning: se att en server lever innan man letar fel i tjänsten | nft output (källa) + nft input (mål) |
| F2 | Jumpserver 10.40.5.2 | Elevservrar 10.40.5.17–.22 | TCP/22 | Jump → Elev | Tillåt | Administratörerna når elevservrarna bara via jump, så all admin går genom en loggad väg | nft output Jump + nft input Elev |
| F3 | Jumpserver 10.40.5.2 | Logg .5, CTF .9, Drift .33, Webb .37 | TCP/22 | Jump → server | Tillåt | Samma som F2: en enda väg för administration till övriga servrar | nft output Jump + nft input på resp. server |
| F6 | Elevservrar .17–.22 | CTF-server 10.40.5.9 | [?] port enligt övning | Elev → CTF | Tillåt vid behov | Eleverna lämnar in och testar CTF-övningar | nft output Elev + nft input CTF |
| F7 | Övervakning 10.40.5.33 | Alla övriga servrar | ICMP [?] + övervakningsport | Drift → server | Tillåt vid behov (planerad) | Driften ser om servrarna är uppe innan användarna märker ett fel | nft output Drift + nft input på resp. server |
| F8 | Internet | Webbserver 10.40.5.37 (publik IP) | TCP/80, TCP/443 | Internet → DMZ | Tillåt | Kunderna ska nå företagets webbplats. Det är DMZ:ns enda uppgift | Moln + nft input Webb |
| F9 | Internet (helst bara skolans IP) | Jumpserver (publik IP) | TCP/22 | Internet → Jump | Tillåt | Administratörerna loggar in utifrån. Jump är enda ingången | Moln + nft input Jump |
| F10 | DMZ 10.40.5.37 | Jumpserver 10.40.5.2 | Alla | DMZ → Jump | Neka | Webbservern är mest utsatt. Tas den över ska angriparen inte nå jump, som når allt | nft output Webb + nft input Jump |
| F11 | CTF 10.40.5.9 | Jumpserver 10.40.5.2 | Alla | CTF → Jump | Neka | CTF-servern kör övningskod. Den ska inte kunna nå administrationen | nft output CTF + nft input Jump |
| F12 | Internet | Alla servrar utom Jump och Webb | Alla | Internet → in | Neka | Bara de två servrar som har en uppgift mot internet syns utifrån | Moln |
| F13 | Alla servrar | Internet | – | Ut | **Ersatt** av D3, D4 och D7 | Var för bred (alla adresser på 53, 80, 443, 123). Smalnad efter Peters kommentar | – |
| F14 | All övrig trafik | – | Alla | Båda | Neka | Blockera som standard: det som ingen kan motivera stängs | Policy drop i nft + standard-neka i Moln |

### D-flöden – drift och kursmiljö (gäller varje server)

| ID | Källa | Mål | Protokoll/port | Riktning | Beslut | Motivering (verksamhetsfunktion) | Filtreras var |
| --- | --- | --- | --- | --- | --- | --- | --- |
| D1 | Kursens jump 172.20.1.2 | Servern | TCP/22 | In | Tillåt | Kursens enda inloggningsväg till servern | nft input |
| D2 | CTF 172.20.1.10 | Servern | TCP/22 | In | Tillåt | Kursens kontroller (`kontrollera`) loggar in och läser av servern | nft input |
| D3 | Servern | Hetzners resolvrar 185.12.64.1, 185.12.64.2 | UDP+TCP/53 | Ut | Tillåt | Namnuppslag. Bara Hetzners resolvrar, så att DNS inte kan gå till en okänd server | nft output |
| D4 | Servern | Hetzners NTP 213.239.239.164, 213.239.239.165 | UDP/123 | Ut | Tillåt | Rätt tid gör att loggarna från olika servrar går att jämföra | nft output |
| D5 | Servern | Loggserver 172.20.1.58 | TCP/6514 (syslog över TLS) | Ut | Tillåt | Loggarna lämnar servern direkt och krypterat, så att root inte kan radera det som redan skickats | nft output |
| D6 | Servern (UDP 68) | DHCP (UDP 67) | UDP 68 → 67 | Ut | Tillåt | Servern förnyar sin adress. Utan den tappar den nätet | nft output |
| D7 | Servern | Rockys paketserver 146.75.122.132 | TCP/443 | Ut | Tillåt | Säkerhetsuppdateringar med dnf. Bara Rockys server, inte hela internet | nft output + Moln ut /32 |
| D8 | – | – | – | – | **Borttagen** | CA-certifikatet finns redan lokalt, så flödet behövs inte (se Gabriels testprotokoll) | – |
| D9 | CTF 172.20.1.10 | Servern | TCP/75NN (zonvakt) | In | Tillåt | Kursens zonvakt-test (vecka 7, U7.3) | nft input |
| D10 | CTF 172.20.1.10 | Servern | TCP/80 | In | Tillåt | Kursens webbtest (vecka 7, U7.2) | nft input |

**Risk D7:** dl.rockylinux.org ligger bakom Fastly (CDN). Byter adressen slutar dnf att fungera. Kontrollera med `getent hosts dl.rockylinux.org` och uppdatera regeln om adressen ändras.

### Borttagna flöden

| ID | Vad det var | Varför borttaget |
| --- | --- | --- |
| F4 | Elevservrar → egen loggserver 10.40.5.5, TCP/6514 | Ingen tjänst tar emot på 6514 på vår loggserver (kräver eget certifikat). Alla servrar skickar till kursens loggserver via D5 |
| F5 | Jump, CTF, Drift, Webb → egen loggserver 10.40.5.5, TCP/6514 | Samma skäl som F4 |
| F13 | Alla servrar → Internet, DNS/HTTP/HTTPS/NTP | För bred. Ersatt av D3, D4 och D7 |
| D8 | – | CA-certifikatet finns lokalt |

### Kvar att fastställa

Tabellen beskriver det **avsedda** regelverket. Att en regel står här betyder inte att den är implementerad och testad. Det visar testprotokollen i `v04-regelverk` och `scripts/`.

| Punkt | Vad som behöver kontrolleras |
| --- | --- |
| CTF-adressen | Adressplanen säger 10.40.5.9, men jump och loggservern använder 10.40.5.10 i nft. Ska stämma överallt |
| F6 | Vilka portar CTF-övningarna faktiskt använder |
| F7 | Vilken övervakningsport som används, och om ICMP räcker |
| F9 | Om SSH till jump kan begränsas till skolans publika IP |
| D4 | Smalnad på elev-20 och elev-36 (nft och moln). Övriga servrar ska ändra från alla adresser till Hetzners NTP-adresser |
| D5 | elev-20 har kvar TCP/514 tills kern.* går över TLS |
| D7 | Att 146.75.122.132 fortfarande motsvarar dl.rockylinux.org. Molnbrandväggen ut ska vara /32 |
| D9 | Rätt zonvaktsport per server (75NN) |

## Regler per person

Varje person lägger in sina rader utöver den gemensamma grunden. "Motpart" är källa för input-regler och mål för output-regler. Neka-regler (F10, F11) läggs **före** F1 så att de vinner.

### Gabriel – Jumpserver 10.40.5.2 (Administrationszon)

| Var | Motpart | Protokoll/port | Beslut | Flöde |
| --- | --- | --- | --- | --- |
| nft input | Jump 172.20.1.2 | TCP/22 | Tillåt | D1 |
| nft input | CTF 172.20.1.10 | TCP/22 | Tillåt | D2 |
| nft input (eth1) | CTF 172.20.1.10 | TCP/7544 (zonvakt) | Tillåt | D9 |
| nft input (eth1) | CTF 172.20.1.10 | TCP/80 | Tillåt | D10 |
| nft input (eth2) | 10.40.5.0/24 | ICMP echo-request | Tillåt | F1 |
| nft input | 10.40.5.37 (DMZ), 10.40.5.10 (CTF) | Allt utom ICMP | Neka (policy drop) | F10, F11 |
| nft output (eth2) | 10.40.5.17–.22 | TCP/22 | Tillåt | F2 |
| nft output (eth2) | 10.40.5.5, .10, .33, .37 | TCP/22 | Tillåt | F3 |
| nft output (eth2) | 10.40.5.5, .10, .17–.22, .33, .37 | ICMP echo-request | Tillåt | F1 |
| nft output | Hetzners resolvrar 185.12.64.1, .2 | UDP+TCP/53 | Tillåt | D3 |
| nft output | Internet (alla adresser) | UDP/123 | Tillåt | D4 [?] ej smalnad än |
| nft output | Rockys paketserver 146.75.122.132 | TCP/443 | Tillåt | D7 |
| nft output | Loggserver 172.20.1.58 | TCP/6514 (TLS) | Tillåt | D5 |
| nft output (eth2) | 10.40.5.5 | TCP/6514 (TLS) | Tillåt | F5 [?] regeln finns kvar, men F5 är borttagen |
| nft output | DHCP | UDP 68 → 67 | Tillåt | D6 |

### Martin – Loggserver 10.40.5.5 (Loggzon)

| Var | Motpart | Protokoll/port | Beslut | Flöde |
| --- | --- | --- | --- | --- |
| Moln ut | ntp.hetzner.com 213.239.239.164, .165, .166 (/32) | UDP/123 (NTP) | Tillåt | D4 |
| Moln ut | Rockys paketserver 146.75.122.132/32 | TCP/443 | Tillåt | D7 |
| nft input | Jump 172.20.1.2 | TCP/22 | Tillåt | D1 |
| nft input | CTF 172.20.1.10 | TCP/22 | Tillåt | D2 |
| nft input | 10.40.5.2, .5, .10, .17, .33, .37 | ICMP echo-request | Tillåt | F1 |
| nft input (eth2) | 10.40.5.2 | TCP/22 | Tillåt | F3 |
| nft input | CTF 172.20.1.10 | TCP/7536 (zonvakt) | Tillåt | D9 |
| nft output | Hetzners resolvrar 185.12.64.1, .2 | UDP+TCP/53 (DNS) | Tillåt | D3 |
| nft output | ntp.hetzner.com 213.239.239.164, .165, .166 | UDP/123 (NTP) | Tillåt | D4 |
| nft output | Loggserver 172.20.1.58 | TCP/6514 (TLS) | Tillåt | D5 |
| nft output | DHCP | UDP 68 → 67 | Tillåt | D6 |
| nft output | 10.40.5.2, .5, .10, .17, .33, .37 | ICMP echo-request | Tillåt | F1 |
| nft output | Rockys paketserver 146.75.122.132 | TCP/443 | Tillåt | D7 |

### Algot – CTF-server 10.40.5.9 (CTF-zon)

| Var | Motpart | Protokoll/port | Beslut | Flöde |
| --- | --- | --- | --- | --- |
| Moln | Internet | Alla | Neka | F12 |
| nft input | 10.40.5.2 | TCP/22 | Tillåt | F3 |
| nft input | 10.40.5.17–.22 | Övningsportar [?] | Tillåt vid behov | F6 |
| nft input | 10.40.5.33 | ICMP + övervakningsport | Tillåt | F7 |
| nft input | Teamservrar | ICMP echo-request | Tillåt | F1 |
| nft output | 10.40.5.2 | Alla nya anslutningar | Neka | F11 |
| nft output | Loggserver 172.20.1.58 | TCP/6514 (TLS) | Tillåt | D5 |
| nft output | Teamservrar (ej .2) | ICMP echo-request | Tillåt | F1 |
| nft output | Internet | DNS, HTTP/S, NTP | Tillåt | F13 → [?] uppdatera till D3, D4, D7 |

### Kareem – Elevservrar 10.40.5.17–.22 (Elevzon, alla sex)

| Var | Motpart | Protokoll/port | Beslut | Flöde |
| --- | --- | --- | --- | --- |
| Moln | Internet | Alla | Neka | F12 |
| nft input | 10.40.5.2 | TCP/22 | Tillåt | F2 |
| nft input | 10.40.5.33 | ICMP + övervakningsport | Tillåt | F7 |
| nft input | Teamservrar | ICMP echo-request | Tillåt | F1 |
| nft output | Loggserver 172.20.1.58 | TCP/6514 (TLS) | Tillåt | D5 |
| nft output | 10.40.5.9 | Övningsportar [?] | Tillåt vid behov | F6 |
| nft output | Teamservrar | ICMP echo-request | Tillåt | F1 |
| nft output | Internet | DNS, HTTP/S, NTP | Tillåt | F13 → [?] uppdatera till D3, D4, D7 |

### Andre – Övervakningsserver 10.40.5.33 (Driftzon, planerad)

| Var | Motpart | Protokoll/port | Beslut | Flöde |
| --- | --- | --- | --- | --- |
| Moln | Internet | Alla | Neka | F12 |
| nft input | 10.40.5.2 | TCP/22 | Tillåt | F3 |
| nft input | Teamservrar | ICMP echo-request | Tillåt | F1 |
| nft output | Alla övriga servrar | ICMP + övervakningsport | Tillåt | F7 |
| nft output | Loggserver 172.20.1.58 | TCP/6514 (TLS) | Tillåt | D5 |
| nft output | Internet | DNS, HTTP/S, NTP | Tillåt | F13 → [?] uppdatera till D3, D4, D7 |

### Rasmus – Webbserver elev-20, 10.40.5.37 / 172.20.1.120 (DMZ)

| Var | Motpart | Protokoll/port | Beslut | Flöde |
| --- | --- | --- | --- | --- |
| Moln | Internet | TCP/80, TCP/443 | Tillåt | F8 |
| Moln | Internet | Övriga portar | Neka | F12 |
| Moln ut | Rockys paketserver 146.75.122.132/32 | TCP/443 | Tillåt | D7 |
| nft input | Jump 172.20.1.2 | TCP/22 | Tillåt | D1 |
| nft input | CTF 172.20.1.10 | TCP/22 | Tillåt | D2 |
| nft input (eth0) | Internet | TCP/80, TCP/443 | Tillåt | F8 |
| nft input (eth2) | 10.40.5.2 | TCP/22 | Tillåt | F3 |
| nft input (eth2) | Teamservrar | ICMP echo-request | Tillåt | F1 |
| nft input | CTF 172.20.1.10 | TCP/7520 (zonvakt) | Tillåt | D9 |
| nft input | CTF 172.20.1.10 | TCP/80 | Tillåt | D10 |
| nft output | 10.40.5.2 | Alla nya anslutningar | Neka | F10 |
| nft output | Hetzners resolvrar 185.12.64.1, .2 | UDP+TCP/53 | Tillåt | D3 |
| nft output | Hetzners NTP 213.239.239.164, .165 | UDP/123 | Tillåt | D4 |
| nft output | Loggserver 172.20.1.58 | TCP/6514 (TLS) | Tillåt | D5 |
| nft output | DHCP | UDP 68 → 67 | Tillåt | D6 |
| nft output | Rockys paketserver 146.75.122.132 | TCP/443 | Tillåt | D7 |
| nft output (eth2) | Teamservrar (ej .2) | ICMP echo-request | Tillåt | F1 |
| nft in + ut | Trasiga paket | `ct state invalid` | Neka | F14 |
