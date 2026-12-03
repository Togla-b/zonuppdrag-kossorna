# Testprotokoll – Admin-zon

**Datum:** 2026-12-01 – 2026-12-03
**Server:** elev-44  
**Zon:** Administration

## 1. Syfte

Syftet med verifieringen är att kontrollera att mitt brandväggsregelverk tillåter nödvändig trafik och blockerar övrig trafik enligt principen default deny.

## 2. Metod

Jag har utgått från förövningen i vecka 4 och använt `test.sh` och `testfall.csv`. Skriptet jämför förväntat utfall med faktiskt utfall och sparar resultatet i en CSV-fil och en loggfil.

Testerna genomfördes från min labbserver och skolans jumpserver för att kontrollera både inkommande och utgående trafik.

## 3. Testresultat – 2026-12-01

| Test-ID | Förväntat | Faktiskt | Status |
|---|---|---|---|
| F1-till-01 | Öppen | Öppen | Godkänd |
| F1-nek-01 | Inget pingsvar | Inget pingsvar | Godkänd |
| F1-till-in | Öppen | Ej testad | Ej verifierad |
| F14-nek-in | Tyst | Ej testad | Ej verifierad |
| F2-till-01 | Öppen | Öppen | Godkänd |
| F2-nek-01 | Tyst | Tyst | Godkänd |
| F3-till-01 | Öppen | Öppen | Godkänd |
| F3-nek-01 | Tyst | Tyst | Godkänd |
| F5-till-01 | Öppen | Avvisad | Avvikelse |
| F5-nek-01 | Tyst | Tyst | Godkänd |
| D1-till-01 | Öppen | Öppen | Godkänd |
| D1-nek-01 | Tyst | Tyst | Godkänd |
| D2-till-01 | Öppen | Ej testad | Ej verifierad |
| D2-nek-01 | Tyst | Ej testad | Ej verifierad |
| D3-till-01 | Öppen | Öppen | Godkänd |
| D3-nek-01 | Tyst | Tyst | Godkänd |
| D3-till-02 | Öppen | Öppen | Godkänd |
| D3-nek-02 | Tyst | Tyst | Godkänd |
| D5-till-01 | Öppen | Öppen | Godkänd |
| D5-nek-01 | Tyst | Tyst | Godkänd |
| D7-till-01 | Öppen | Öppen | Godkänd |
| D7-nek-01 | Tyst | Tyst | Godkänd |

## 4. Förklaring av resultaten

- **F1:** Ping till teamservern fungerar. Ping till gatewayen gav inget svar enligt förväntat utfall.
- **F2:** SSH till den testade elevservern fungerar medan HTTP inte får något svar.
- **F3:** SSH till den testade CTF-zonen fungerar medan HTTP inte får något svar.
- **F5:** Anslutningen till teamets loggserver på TCP/6514 avvisades. Regeln tillåter trafiken från min server, men orsaken till avvisningen är inte fastställd. TCP/514 gav timeout enligt förväntat utfall.
- **D1:** SSH från jumpservern fungerar. HTTP blockeras, vilket även bekräftades genom brandväggsloggen ZON-IN-DROP.
- **D2:** Testerna kunde inte genomföras eftersom de kräver åtkomst till rätt källserver.
- **D3:** DNS fungerar över både TCP och UDP till godkänd DNS-server. Förfrågningar till en icke godkänd DNS-server gav timeout.
- **D5:** TCP/6514 till skolans loggserver fungerar medan TCP/514 gav timeout.
- **D7:** HTTPS till Rockys paketserver fungerar medan HTTPS till ett icke godkänt mål gav timeout.
- **F14:** Det inkommande testet från teamnätet kunde inte genomföras från rätt källserver.

## 5. Kompletterande funktionskontroller

### D4 – NTP

Kontrollerades med `chronyc sources -n`. Resultatet visar att servern har fungerande tidssynkronisering.

### D6 – DHCP

Kontrollerades genom NetworkManagers loggar. Resultatet visar att serverns IP-adress förnyas regelbundet.

Dessa två kontroller visar fungerande tjänster, men separata nekade tester har inte genomförts.

## 6. Slutsats

Totalt omfattade testfallslistan 22 testfall:

- 17 godkända
- 1 avvikelse
- 4 ej genomförda

Resultaten visar att de flesta testade flöden fungerar enligt förväntat utfall. Jag har även kunnat bekräfta inkommande blockering genom brandväggsloggar.

Verifieringen är inte heltäckande eftersom vissa inkommande flöden kräver andra källservrar och vissa regler ännu inte har separata tillåtna och nekade testfall. Dessa begränsningar redovisas för att inte dra slutsatser som saknar bevis.
## 7. Hantering av verifieringsbevis

Samtliga testresultat och tillhörande brandväggsloggar har sparats lokalt som verifieringsbevis.

Eftersom projektets GitHub-repository är offentligt publiceras inte råloggarna. Detta för att minska risken för exponering av känslig nätverksinformation, IP-adresser och MAC-adresser.

Testresultaten redovisas istället i testprotokollet. Originalfilerna finns bevarade och kan visas för läraren vid behov.
## 8. Granskning av brandväggsregelverket

D8 togs bort eftersom CA-certifikatet redan finns lokalt
och TCP/80 inte längre behövs för den löpande loggningen.

Regelverkets syntax kontrollerades innan ändringen aktiverades.

Efter borttagningen verifierades följande:

- D8 finns inte längre i det aktiva regelverket.
- Rsyslog har en etablerad anslutning på TCP/6514.
- Testmeddelandet M9-D8-VERIFIERING-elev44 mottogs
  i Wazuh den 1 december 2026 kl. 22:08:40.

Resultatet visar att loggkedjan fortfarande fungerar
efter borttagningen av D8.

D7 har även begränsats till paketserverns kända IP-adress
på TCP/443 enligt principen om minsta möjliga åtkomst.

Den publika IP-adressen har ersatts med PUBLIC_IP i
den publicerade testfallslistan. Originalet finns
kvar på labbservern.
## 9. Spårbarhet mot flödestabellen

| Regel-ID | Kommentar |
|---|---|
| F1 | ICMP tillåts mellan teamservrarna. Avviker från F10 och F11. |
| F2 | Stämmer med flödestabellen. |
| F3 | CTF-serverns faktiska adress är .10 istället för .9. |
| F5 | Regeln togs bort den 3 december. Loggningen hanteras genom D5. |
| F9 | SSH-åtkomst sker via skolans jumpserver enligt D1. |
| F10 | Den tidigare nekande regeln för DMZ har tagits bort. |
| F11 | Den tidigare nekande regeln för CTF har tagits bort. |
| F13 | Referenserna i brandväggens kommentarer har tagits bort. Gruppens slutliga beslut om flödestabellen inväntas. |
| F14 | Implementerad genom policy drop. |

Avvikelser mellan flödestabellen och det aktiva
regelverket har identifierats och dokumenterats.
Ändringar i gruppens gemensamma flödestabell behöver
samordnas med gruppen.
## 10. Förklaring av testskriptet

Testskriptet utgår från förövningen i vecka 4 och har anpassats för min Admin-zon.

Skriptet läser testfall.csv rad för rad och kontrollerar att testet körs från en server som har den angivna källadressen. Därefter genomförs testet beroende på vilket protokoll som anges.
TCP testas med /dev/tcp och timeout, DNS över UDP testas med dig och ICMP testas med ping.

Det faktiska utfallet jämförs sedan med det förväntade utfallet. Om resultaten stämmer överens markeras testet som godkänt, annars som en avvikelse. Tester som inte kan genomföras markeras som ej testade.

Resultaten sparas i en tidsstämplad CSV-fil och en loggfil för dokumentation och spårbarhet.

Skriptet ändrar inte brandväggens regelverk. Det används endast för verifiering.

## 11. Slutverifiering – 2026-12-03

### Ändringar i regelverket

- D4 har begränsats till Hetzners tre NTP-adresser: 213.239.239.164, 213.239.239.165 och 213.239.239.166.
- F5 har tagits bort eftersom loggningen redan hanteras genom D5.
- Referenser till F13 har tagits bort från kommentarerna för D3, D4 och D7.
- Regelverket säkerhetskopierades och syntaxen kontrollerades innan ändringarna aktiverades.

### Resultat från sluttestet

Testskriptet kördes den 3 december kl. 12:45:59 UTC mot det uppdaterade regelverket.

| Resultat | Antal |
|---|---:|
| Godkända | 16 |
| Avvikelser | 0 |
| Ej genomförda | 6 |
| Totalt | 22 |

Samtliga genomförda testfall gav förväntat resultat. De sex inkommande testfallen kräver andra källservrar. Två av dessa, D1-testerna, verifierades från jumpservern den 1 december.

### Verifiering av blockerad trafik

Sju av nio nekade testfall kunde bekräftas direkt genom brandväggsloggarna med prefixet ZON-UT-DROP.

De övriga två gav förväntad timeout men saknade motsvarande loggrad i sluttestet. En möjlig förklaring är brandväggens begränsning av loggningsfrekvensen.

Efter borttagningen av F5 blockeras TCP/514 och TCP/6514 till teamets loggserver enligt F14.

### Verifiering av NTP och TLS

D4 verifierades med `chronyc -n sources`. Servern mottog ett nytt NTP-svar från 213.239.239.165 efter ändringen.

D5 verifierades genom en etablerad anslutning på TCP/6514 och testmeddelandet M9-SLUTTEST-elev44, som mottogs i Wazuh den 3 december kl. 13:52:39 svensk tid.

### Slutsats

Samtliga genomförda tester i sluttestet gav förväntat resultat. NTP och TLS-loggningen fungerar även efter ändringarna.

Fullständig testtäckning saknas fortfarande för vissa inkommande flöden samt separata tillåtna och nekade tester för D4, D6, U7.2 och U7.3.

Resultatfiler och brandväggsloggar finns sparade lokalt som verifieringsbevis.
