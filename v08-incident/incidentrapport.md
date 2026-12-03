# Incidentrapport – Milstolpe 8

**Team:** Kossorna  
**Datum:** 2026-11-30  
**Tidsreferens:** UTC  
**Huvudfall:** Martin, elev-36

## 1. Sammanfattning

Den 18 november 2026 observerades ett angrepp mot elev-36
i kursens scenariofångst.

Angreppet bestod av portskanning, lösenordsgissning,
en lyckad SSH-inloggning och exfiltrering via DNS.

En felkonfigurerad tjänst försökte samtidigt ansluta
till port 1514 ungefär var femte sekund.

Genom att jämföra paketfångsten med loggarna i Wazuh
kunde vi identifiera händelser och luckor i loggningen.

## 2. Tidslinje – Huvudfallet

| Tid (UTC) | Observation | Bedömning | Paketnummer |
|---|---|---|---|
| 11:17:56–11:18:07 | SYN mot många olika portar | T1046 – Network Service Discovery | 95–539 |
| 11:18:04–11:18:20 | Upprepade korta SSH-sessioner | T1110 – Brute Force | 417–685 |
| 11:18:20 | Längre SSH-session och matchande inloggningslogg | T1078 – Valid Accounts | 695–744 |
| 11:18:29–11:18:33 | DNS-frågor med kodade namn | T1048 – Exfiltration Over Alternative Protocol | 710–738 |
| 11:15:55–11:18:50 | Återkommande anslutningar till port 1514 | Felkonfiguration | 5–759 |

Ingen lateral rörelse observerades i huvudfallet.

## 3. Korrelation mellan paketfångst och loggar

| Händelse | Nätverksbevis | Loggbevis | Detektion |
|---|---|---|---|
| Portskanning | Paket 95–539 | Ingen matchande post hittad | Inget larm hittat |
| Brute Force | Paket 417–685 | Ingen matchande post hittad | Inget larm hittat |
| Lyckad SSH-inloggning | Paket 695–744 | SSH Accepted kl. 11:18:21 UTC | Inget larm hittat |
| DNS-tunnel | Paket 710–738 | Ingen matchande post hittad | Inget larm hittat |

Den lyckade SSH-inloggningen kunde verifieras genom att
jämföra tidpunkt, källadress och källport i paketfångsten
med loggposten i Wazuh.

## 4. Individuella scenarier

Varje gruppmedlem fyller i sina observationer från
U8.1–U8.4 och anger relevanta skillnader mot huvudfallet.

| Medlem | T1046 Skanning | T1110 Brute Force | T1078 Valid Accounts | T1021 Lateral rörelse | T1048 Exfiltrering | Felkonfiguration |
|---|---|---|---|---|---|---|
| Martin | Ja | Ja | Ja | Nej | Ja | TCP/1514 |
| Gabriel | Ja | Ja | Ja | Ja | Ja | TCP/1514 |
| Algot | | | | | | |
| Kareem | | | | | | |
| Rasmus | | | | | | |
| Andre | | | | | | |

### Martin – elev-36

Huvudfallet finns dokumenterat i tidslinjen ovan.

### Gabriel – elev-44

Till skillnad från huvudfallet innehöll min fångst
även misstänkt lateral rörelse.

I paket 690–699, TCP Stream 263, observerade jag
en SSH-anslutning från min server till en annan
intern server den 18 november 2026 kl. 11:12:22 UTC.

TCP-handskakningen genomfördes och SSH-trafik utväxlades.

Händelsen är förenlig med T1021.004 – SSH.
Paketfångsten bekräftar anslutningen men inte att
autentiseringen lyckades.

- **Filter:** `tcp.stream == 263`
- **Paketnummer:** 690–699
- **Tid:** 11:12:22 UTC
- **Destinationsport:** TCP/22

### Algot - elev 13

En SYN-skanning mot flera portar observerades i min fångst. Händelsen är förenlig med **T1046 – Network Service Discovery**.

- **Filter:** `tcp.flags.syn == 1 && tcp.flags.ack == 0`
- **Paketnummer:** 83–527 (222 träffar)
- **Tid:** 12:08:27–12:08:38 UTC

Det observerades även 18 korta SSH-anslutningar. Detta kan tyda på upprepade inloggningsförsök och är möjligtvis förenligt med **T1110 – Brute Force**. Paketfångsten bekräftar dock inte att lösenordsförsök genomfördes.

- **Filter:** `tcp.flags.syn == 1 && tcp.flags.ack == 0 && tcp.dstport == 22`
- **Antal paket:** 18
- **Tid:** Ej fastställd
- **Destinationsport:** TCP/22

I TCP Stream 262 observerades en SSH-session med SSHv2-trafik i båda riktningarna. Händelsen kan vara förenlig med **T1078 – Valid Accounts**, men paketfångsten bekräftar inte att autentiseringen lyckades.

- **Filter:** `tcp.stream == 262`
- **Paketnummer:** 683–742 (10 paket)
- **Tid:** 12:08:50–12:09:07 UTC
- **Protokoll:** SSHv2

Det observerades även DNS TXT-trafik från min server. Trafiken kan vara förenlig med **T1048 – Exfiltration Over Alternative Protocol**, men det går inte att bekräfta att data faktiskt exfiltrerades.

- **Filter:** `dns.qry.type == 16`
- **Paketnummer:** 704–737 (28 paket)
- **Tid:** 12:08:59–12:09:04 UTC

Till skillnad från huvudfallet observerades även en avvikande SSH-anslutning mellan två interna servrar. Händelsen kan tyda på lateral rörelse och är förenlig med **T1021.004 – SSH**. Underlaget räcker dock inte för att bekräfta att det faktiskt var lateral förflyttning.

### Kareem

- Observation:
- Paketnummer:
- Tid (UTC):
- ATT&CK-teknik:
- Skillnad mot huvudfallet:

### Rasmus

- Observation:
- Paketnummer:
- Tid (UTC):
- ATT&CK-teknik:
- Skillnad mot huvudfallet:

### Andre

- Observation:
- Paketnummer:
- Tid (UTC):
- ATT&CK-teknik:
- Skillnad mot huvudfallet:

## 5. Granskning av AI-förslag

Följande AI-förslag granskades mot huvudfallet.

| Nr | AI-förslag | Dom | Motivering |
|---|---|---|---|
| A1 | Undersöka DNS-frågorna | Stämmer | Avvikande DNS-frågor observerades |
| A2 | Undersöka SYN-paket för att identifiera skanning | Stämmer | Många portar kontaktades från samma källa |
| A3 | Felkonfigurationen gäller port 80 | Fel | Trafiken stämde inte med felkonfigurationens mönster |
| A4 | Felkonfigurationen orsakar ICMP port unreachable | Fel | Inga sådana paket hittades |
| A5 | Lateral rörelse förekommer i huvudfallet | Fel | Ingen SSH-anslutning till en tredje server observerades |

AI användes som stöd för analysen.
Slutsatserna kontrollerades mot paketfångsten.

## 6. Identifierade luckor

| ID | Händelse | Lucka |
|---|---|---|
| L1 | Portskanning | Ingen matchande brandväggslogg hittades |
| L2 | DNS-tunnel | DNS-frågor saknas i den redovisade loggstrategin |
| L3 | Lateral rörelse | Autentiseringen på destinationsservern är inte verifierad i Gabriels scenario |
| L4 | Brute Force | Misslyckade SSH-inloggningar saknades i huvudfallets scenariologg |

En utebliven träff betyder inte automatiskt att en
loggkälla saknas. Sökning, tidsfönster och loggkedja
måste kontrolleras innan orsaken kan fastställas.

## 7. Ändringsförslag

| Lucka | Föreslagen åtgärd | Syfte |
|---|---|---|
| L1 | Verifiera brandväggens loggning och skapa detektion för upprepade nekade anslutningar | Upptäcka portskanning |
| L2 | Inför loggning och övervakning av DNS-frågor | Upptäcka avvikande DNS-trafik |
| L3 | Begränsa SSH mellan servrar till godkända flöden och samla SSH-loggar centralt | Minska risken för lateral rörelse |
| L4 | Verifiera central loggning och detektion av misslyckade SSH-inloggningar | Upptäcka Brute Force |

Föreslagna ändringar ska följas upp i beslutsunderlaget
för vecka 9.

## 8. Slutsats

Incidentutredningen visar varför paketfångster och
central loggning behöver komplettera varandra.

Paketfångsten visar nätverkstrafiken medan loggarna
kan ge information om exempelvis lyckade inloggningar.

Genom segmentering, TLS-loggning och detektioner
i Wazuh kan vi förbättra spårbarheten och minska
risken för att framtida incidenter förblir oupptäckta.
