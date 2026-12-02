# Incidentrapport – milstolpe 8

Team Kossorna · 2026-11-30

## Sammanfattning

Den 18 november 2026 skannade en intern adress elev-36, gissade SSH-lösenord tills ett konto släpptes in och förde sedan ut data via en DNS-tunnel, allt på ungefär 37 sekunder (11:17:56–11:18:33 UTC). Bara den lyckade inloggningen syns i loggen, så skanningen, lösenordsgissningen och tunneln hade inte upptäckts utan paketfångsten. Samtidigt försökte en felkonfigurerad Wazuh-agent nå tcp/1514 var femte sekund, vilket såg ut som en skanning men inte var en del av angreppet.

**Tidsreferens: UTC ur fångsten. Huvudfall: elev-36.**

Loggposterna kommer från elev-36:s ström i Wazuh (U8.3). "Angriparen" är den interna adress som angriper, "servern" är elev-36. Adresserna står i fångsten.

## Tidslinje

Observationer och slutsatser står på olika rader. Slutsatser är märkta **[Slutsats]**.

| Rad | Tid (UTC) | Typ | Vad | Nätverksbevis | Loggbevis |
| --- | --- | --- | --- | --- | --- |
| T1 | 11:17:56–11:18:07 | Observation | Angriparen skickar SYN från källport 44000 mot 220 portar på servern, som svarar med RST | Paket 95–539 | Ingen post hittad (lucka L1) |
| T2 | Se T1 | **[Slutsats]** | T1 är en skanning, ATT&CK T1046 | Bygger på T1 | Bygger på T1 |
| T3 | 11:18:04–11:18:20 | Observation | 16 korta SSH-försök från angriparen mot tcp/22 | Paket 417–685 | Ingen post hittad (lucka L4) |
| T4 | Se T3 | **[Slutsats]** | T3 är brute force, ATT&CK T1110 | Bygger på T3 | Bygger på T3 |
| T5 | 11:18:20 | Observation | En längre SSH-session från angriparen, källport 49259 | Paket 695–744 | 11:18:21, sshd, "Accepted password for student … port 49259" (U8.3) |
| T6 | Se T5 | **[Slutsats]** | T5 är en lyckad inloggning med ett giltigt konto, ATT&CK T1078 | Bygger på T5 | Bygger på T5 |
| T7 | 11:18:29–11:18:33 | Observation | 14 TXT-frågor från servern med kodade namn, fyra av dem med sekvensnummer och ord ur flaggan | Paket 710–738 | Ingen post hittad (lucka L2) |
| T8 | Se T7 | **[Slutsats]** | T7 är exfiltrering via DNS-tunnel, ATT&CK T1048 | Bygger på T7 | Bygger på T7 |
| T9 | 11:15:55–11:18:50 | Observation | 36 försök från samma källa till samma mål på tcp/1514, ungefär var femte sekund, RST varje gång. Började två minuter före angreppet. | Paket 5–759 | Inte sökt, eftersom det inte är ett angreppssteg |
| T10 | Se T9 | **[Slutsats]** | T9 är en felkonfigurerad Wazuh-agent, inte ett angrepp | Bygger på T9 | Bygger på T9 |

Ingen lateral rörelse (T1021) syns i huvudfallet: all SSH går mellan angriparen och vår server.

## Korrelationstabell

| Steg | Nätverksbevis | Loggbevis | Larmade en detektion? | Lucka |
| --- | --- | --- | --- | --- |
| 1 – Skanning | Paket 95–539, 11:17:56–11:18:07 UTC, angriparen → servern, SYN mot 220 portar från källport 44000 | Ingen post hittad | Nej | Ja, se L1 |
| 2 – Brute force mot SSH | Paket 417–685, 11:18:04–11:18:20 UTC, angriparen → servern tcp/22, 16 försök | Ingen post hittad. Scenariots logg (`/var/log/remote/inmatat/elev-36/scenario.log`) innehåller bara Accepted-poster. Sökningen kontrollerad mot posten i steg 3. | Nej, inga Failed-poster nådde Wazuh, så T1110-monitorn hade inget att larma på | Ja, se L4 |
| 3 – Lyckad SSH-inloggning | Paket 695–744, 11:18:20 UTC, angriparen → servern tcp/22, källport 49259 | 11:18:21, sshd på servern, "Accepted password for student … port 49259" (U8.3) | Nej, monitorn larmar bara på misslyckade försök | Nej |
| 4 – Exfiltrering via DNS-tunnel | Paket 710–738, 11:18:29–11:18:33 UTC, servern → resolvern udp/53, 14 TXT-frågor med kodade namn | Ingen post hittad | Nej | Ja, se L2 |

Felkonfigurationen (Wazuh-agenten mot tcp/1514, paket 5–759, 11:15:55–11:18:50 UTC) är inget angreppssteg och står därför inte i tabellen. Den finns i tidslinjen, rad T9–T10.

## Skillnader mot huvudfallet

| Steg | elev-[NN] | elev-[NN] | elev-[NN] | Skillnad |
| --- | --- | --- | --- | --- |
| 1 – Skanning | [Finns? Samma ordning?] | [ ] | [ ] | [ ] |
| 2 – Brute force mot SSH | [ ] | [ ] | [ ] | [ ] |
| 3 – Lyckad SSH-inloggning | [ ] | [ ] | [ ] | [ ] |
| 4 – Exfiltrering via DNS-tunnel | [ ] | [ ] | [ ] | [ ] |
| Lateral rörelse (finns inte i huvudfallet) | [ ] | [ ] | [ ] | [Om den finns hos någon annan: ett steg som huvudfallet saknar] |

## Dömda AI-förslag

Förslagen kommer från AI-stöd (Claude) under analysen av huvudfallet. Ingen fångst, inga adresser och inga värdnamn matades in, bara beskrivningar.

| Nr | Förslag | Dom | Skäl | Paketnummer |
| --- | --- | --- | --- | --- |
| A1 | Filtret `dns.flags.response==0` för att hitta tunneln | Stämmer | Visade TXT-frågorna med kodade namn | 710–738 |
| A2 | Filtret `tcp.flags.syn==1 && tcp.flags.ack==0` för att hitta skanningen | Stämmer | Visade SYN mot många portar från en källa | 95–539 |
| A3 | Hypotesen att felkonfigurationen ligger på tcp/80 | Fel | Försöken mot port 80 kom från flera olika källor, alltså vanlig trafik och ingen trasig klient | 17 med flera |
| A4 | Hypotesen att felkonfigurationen ligger i UDP och syns som ICMP port unreachable | Fel | Filtren `udp && !dns` och `icmp` gav inga sådana paket | – |
| A5 | Hypotesen att porten som återkommer i RST-paketen är skannerns källport | Stämmer | RST-paketen gick till port 44000, och alla 220 SYN i skanningen kom från den | 95–539 |
| A6 | Hypotesen att lateral rörelse (T1021) finns i fångsten | Fel | Konversationerna på tcp/22 visar bara SSH mellan angriparen och servern | 417–695 |
| A7 | Hypotesen att den första kodade labeln är ett ord i flaggan | Fel | Avkodad med base32 gav den skräp, alltså en brusfråga | En av 710–738 |

## Luckorna

| Lucka | Steg | Källa som hade behövts | Varför den saknades |
| --- | --- | --- | --- |
| L1 | 1 – Skanning | Paketfiltrets logg för nekad inkommande trafik (`ZON-IN-DROP`) | Trafiken passerar ingen punkt som loggar: servern svarade med RST, alltså släppte brandväggen in SYN-paketen i stället för att droppa och logga dem |
| L2 | 4 – DNS-tunnel | Logg över DNS-frågor från resolvern | Loggas inte: ingen loggkälla för DNS-frågor finns i loggstrategin |
| L3 | (Lateral rörelse, finns inte i huvudfallet) | sshd-loggen på den tredje servern | [Om den finns hos någon annan: når inte loggservern?] |
| L4 | 2 – Brute force mot SSH | sshd:s poster om misslyckade inloggningar (Failed password, Invalid user) | Når inte loggservern: bara de lyckade inloggningarna finns i loggströmmen, så T1110-detektionen kunde inte larma |

## Ändringsförslag

| Lucka | Ändringsförslag | Ger underlag för rad i tidslinjen |
| --- | --- | --- |
| L1 | Default deny inkommande på alla servrar, med loggregel sist i kedjan `in`, så att en skanning droppas och loggas i stället för att besvaras. Lägg en detektion som larmar när en källa ger många `ZON-IN-DROP` på kort tid. | T1 |
| L2 | Tillåt DNS ut **bara** till de egna resolvrarna (D3), logga DNS-frågor på resolvern och lägg en detektion på TXT-frågor och långa namn mot samma okända domän. | T7 |
| L3 | SSH till servrarna bara från jump, och en detektion på `sshd` Accepted från någon annan adress än jump. | T5 |
| L4 | Skicka `authpriv` (sshd, även misslyckade inloggningar) från alla servrar till loggservern, och verifiera med ett felaktigt inloggningsförsök att posten syns i Wazuh. | T3 |

## Luckor att svara på i beslutsunderlaget (vecka 9)

- L1: Varför släppte brandväggen in skanningen i stället för att droppa och logga den?
- L2: Ska DNS-loggning ingå i loggstrategin, och vilka frågor ska den besvara?
- L3: Ska SSH mellan servrar förbjudas helt, eller bara larma?
- L4: Varför når inte misslyckade inloggningar loggservern, och hur verifierar vi att de gör det?
