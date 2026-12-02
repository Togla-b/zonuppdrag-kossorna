# AI-logg – Kurs 2

**AI-verktyg:** ChatGPT  
**Period:** Oktober–december 2026

## 1. Nftables och brandväggsregler

**Datum:** 2026-10-28

**Syfte:**  
Förstå hur brandväggsregler fungerar och hur regelverket sparas efter en omstart.

**AI:s svar:**  
AI förklarade skillnaden mellan inkommande och utgående trafik, default deny och hur nftables laddar sitt regelverk.

**Kritik och kontroll:**  
Jag kontrollerade det aktiva regelverket och att nftables var aktiverat med `systemctl`. Jag jämförde konfigurationen med kommandonas resultat.

## 2. Segmentering och Admin-zonen

**Datum:** 2026-11-03

**Syfte:**  
Diskutera brandväggsregler för min Admin-zon och hur de skulle anpassas efter gruppens flödestabell.

**AI:s svar:**  
AI gav förslag på hur reglerna kunde begränsas till specifika IP-adresser, portar och nätverksinterface.

**Kritik och kontroll:**  
Jag förtydligade att ändringarna för zonen endast skulle påverka eth2 och att befintliga regler för övriga interface skulle bevaras. Detta för att undvika att påverka fungerande tjänster och SSH-anslutningen.

## 3. Krypterad loggning

**Datum:** November 2026

**Syfte:**  
Förstå hur TLS används för att skicka loggar på ett säkert sätt till en loggserver.

**AI:s svar:**  
AI förklarade hur certifikat, kryptering och rsyslog fungerar tillsammans.

**Kritik och kontroll:**  
Jag jämförde förklaringen med min egen loggningskonfiguration och genomförde praktiska tester i labbmiljön. Detta gav mig en bättre förståelse för krypterad loggning och säker överföring av information.

## 4. Förberedelse inför muntlig validering

**Datum:** 2026-11-23–2026-11-25

**Syfte:**  
Testa mina kunskaper inför den muntliga valideringen.

**AI:s svar:**  
AI ställde frågor om bland annat default deny, krypterad loggning, tidssynkronisering och incidenthantering.

**Kritik och kontroll:**  
Jag svarade med egna ord och fick därefter återkoppling på mina svar. Det hjälpte mig att identifiera vilka områden jag behövde repetera och utveckla mina egna förklaringar.

## 5. MITRE ATT&CK

**Datum:** Vecka 8, november 2026

**Syfte:**  
Fördjupa min förståelse för hur olika tekniker inom MITRE ATT&CK kan kopplas till en incident.

**AI:s svar:**  
AI förklarade skillnaden mellan olika tekniker, exempelvis nätverksskanning, lösenordsattacker och användning av giltiga konton.

**Kritik och kontroll:**  
Jag jämförde förklaringarna med händelserna i uppgift U8.2 och resonerade kring i vilken ordning teknikerna användes. Resultatet verifierades genom att uppgiften godkändes i CTF-miljön.

## 6. Verifiering och testresultat

**Datum:** 2026-12-01

**Syfte:**  
Förstå skillnaden mellan en öppen, avvisad och blockerad anslutning.

**AI:s svar:**  
AI förklarade olika testutfall och hur dessa kan undersökas med hjälp av brandväggsloggar.

**Kritik och kontroll:**  
Jag jämförde resultaten från mina testkörningar med det aktiva regelverket. En avvisad anslutning behöver exempelvis inte innebära att brandväggen blockerar trafiken, eftersom det även kan bero på att ingen tjänst lyssnar på porten.

Jag använde därför loggarna som kompletterande underlag vid bedömningen av resultaten.

## 7. Avgränsning utifrån uppgiftens krav

**Datum:** 2026-12-01

**Syfte:**  
Säkerställa att min individuella verifiering följde lärarens återkoppling.

**AI:s svar:**  
AI föreslog ytterligare kontroller i Wazuh som en del av verifieringen.

**Kritik och kontroll:**  
Förslaget gick utanför det som efterfrågades i lärarens återkoppling. Jag uppmärksammade detta och hänvisade tillbaka till uppgiftens instruktioner.

Jag valde att prioritera testskriptet, testprotokollet och granskningen av brandväggsregelverket. Detta var ett exempel på när AI:s rekommendation behövde korrigeras och anpassas till uppgiftens faktiska krav.

## Egen reflektion

Under kurs 2 har jag använt AI som stöd vid instudering, felsökning, kodförståelse och dokumentation.

Jag har jämfört AI:s förklaringar med kursmaterialet och kontrollerat förslag genom praktiska tester i labbmiljön. Vid behov har jag ifrågasatt svaren och gjort egna bedömningar.

AI har hjälpt mig att utveckla min förståelse för olika tekniska begrepp. Samtidigt har jag lärt mig vikten av att kritiskt granska information och inte utgå från att alla AI-genererade svar är korrekta eller relevanta.
