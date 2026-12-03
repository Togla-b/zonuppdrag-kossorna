# Testprotokoll – loggserver elev-36 (10.40.5.5)
 
**Testerna kördes:** 2026-12-02, kl. 22.33–22.35
**Protokollet skrivet:** 2026-12-03, kl. 16.18
**Server:** elev-36, loggzonen
**Regelverk:** /etc/nftables/zon.nft, version från 2026-12-02 (D4 begränsad till ntp.hetzner.com, `ct state invalid drop` i kedjan ut, F4 och F5 borttagna)
 
## Syfte
 
Visa att regelverket släpper igenom det som står i flödestabellen och stoppar allt annat. Testfallen är uppdaterade efter dagens regelverk. Den tidigare versionen från 2026-11-03 förväntade att 514 var öppen och testade D7 mot fel adress.
 
## Metod
 
- **Utgående tcp** testas med `test.sh` och `testfall.csv`. Skriptet försöker ansluta och klassar utfallet som öppen, avvisad eller tyst.
- **Övriga testfall** körs för hand, eftersom skriptet bara testar tcp ut:
  - F1 med `ping`
  - D4 med `chronyc burst` och `chronyc -n sources`
  - de inkommande reglerna från jump med `timeout 3 bash -c 'exec 3<>/dev/tcp/elev-36/PORT'` (kod 0 = öppen, 124 = tyst)
 
## Resultat – test.sh (utgående)
 
| Test-ID | Destination | Förväntat | Faktiskt | Status |
| --- | --- | --- | --- | --- |
| D3-till | 185.12.64.1:53 | öppen | öppen (15 ms) | Godkänd |
| D3-nek | 1.1.1.1:53 | tyst | tyst (3007 ms) | Godkänd |
| D5-till | 172.20.1.58:6514 | öppen | öppen (9 ms) | Godkänd |
| D5-nek | 172.20.1.58:514 | tyst | tyst (3005 ms) | Godkänd |
| D7-till | 146.75.122.132:443 | öppen | öppen (15 ms) | Godkänd |
| D7-nek | 1.1.1.1:443 | tyst | tyst (3009 ms) | Godkänd |
| F3-nek | 10.40.5.2:22 | tyst | tyst (3007 ms) | Godkänd |
 
## Resultat – manuella tester
 
| Test-ID | Kommando | Förväntat | Faktiskt | Status |
| --- | --- | --- | --- | --- |
| F1-till | `ping -c1 10.40.5.2` (från elev-36) | svar | svar, 6,6 ms | Godkänd |
| D4-till | `chronyc burst 4/4`, sedan `chronyc -n sources` | synk mot 213.239.239.164–166 | `^* 213.239.239.164`, LastRx 4 s | Godkänd |
| D1-till | från jump till elev-36:22 | öppen (0) | 0 | Godkänd |
| IN-nek | från jump till elev-36:8080 | tyst (124) | 124 | Godkänd |
 
## Avvikelser och det som inte testades
 
Inga avvikelser. Alla testfall gav förväntat utfall.
 
- **D2 och D9** (från ctf-servern) kan inte testas från vår sida, eftersom vi inte kan köra kommandon på ctf-servern. Belägget för dem är att kursens kontroller via ctf-servern gick igenom (U9.1–U9.3, 2026-12-02).
- **F3-till och F1-in** (från teamets jumpserver 10.40.5.2) och testet att 6514 in är stängt efter att F4/F5 togs bort kräver att testet körs från 10.40.5.2. De testades inte i den här körningen.
 
## Slutsats
 
Regelverket på loggservern stämmer med flödestabellen:
- Loggarna går bara över TLS på 6514 (D5). Klartext på 514 är stängt.
- dnf når bara Rockys paketserver (D7).
- NTP går bara till ntp.hetzner.com (D4).
- Trafik som inte finns i flödestabellen stoppas tyst.
