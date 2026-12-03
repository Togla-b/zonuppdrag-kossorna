# Beslutsunderlag – Zonuppdraget

**Team:** Kossorna  
**Datum:** 2026-12-03  
**Kurs:** Infrastruktur och nätverksgrunder

## Syfte

Detta dokument beskriver våra säkerhetsbeslut,
varför vi har tagit dem och vilka alternativ
som har övervägts.

Målet är att skapa en säker miljö med begränsad
åtkomst, central loggning och möjlighet att
upptäcka och utreda incidenter.

## Beslutslista

| # | Område | Beslut | Bortvalt alternativ | Avgörande skäl | Källa | Tillgång eller krav |
|---|---|---|---|---|---|---|
| 1 | Zoner | Sex zoner efter roll, en server per zon | Platt nät, eller en gemensam serverzon | Servrar med hög känslighet (jump, logg, CTF) ska inte dela zon med servrar som har medel | NIST SP 800-207, adressplanens klassning | Jumpserver, loggserver (hög) |
| 2 | Zoner | Administration bara via jump (F2, F3, D1) | SSH direkt från internet till varje server | En enda loggad väg in gör det möjligt att se vem som loggade in | Kursens molnregel, NIST SP 800-207 | Alla servrar, MCFFS 4 kap. 21 § |
| 3 | Flöden | Default deny både in och ut, varje regel har ett flödes-id | Öppet ut mot internet (tidigare F13) | Ett öppet utflöde gjorde DNS-tunneln i incidenten möjlig | NIST SP 800-41, incidentrapporten | Alla servrar |
| 4 | Flöden | D4 bara till ntp.hetzner.com och D7 bara till Rockys paketserver, i nft och molnbrandvägg | UDP/123 och TCP/443 till alla adresser | Minsta möjliga öppning, bara den server som tjänsten behöver | Peters kommentar, testprotokollen i v04 | Alla servrar |
| 5 | Loggkällor | sshd och autentisering skickas centralt | Bara systemloggen | Vi måste kunna svara på vem som loggade in och när | MCFFS 4 kap. 21 § | Alla servrar |
| 6 | Loggkällor | auditd (root-kommandon) och paketfiltrets drop-loggar (ZON-IN-DROP, ZON-UT-DROP) | Logga allt från alla servrar | Ger svar på vad som kördes som root och vilken trafik som stoppades, utan onödigt brus | MCFFS 4 kap. 21 § | Jump, loggserver |
| 7 | Skydd av loggkedjan | Loggarna skickas centralt över TLS, tcp/6514 (D5) | Klartext på tcp/514, eller bara lokal lagring | Klartext kan läsas och ändras på vägen, och lokala loggar kan raderas av root | MCFFS 4 kap. 25 §, RFC 5425 | Loggarna (beläggen) |
| 8 | Skydd av loggkedjan | Tiden synkas med chrony (D4), tidsstämplar i UTC | Osynkad lokal tid | Händelser från olika servrar måste gå att jämföra | MCFFS 4 kap. 23 § | Loggarna, incidentrapportering (cybersäkerhetslagen 2 kap. 5–8 §§) |
| 9 | Detektioner | Brute force: minst 5 misslyckade SSH-inloggningar från samma källa inom 5 minuter, grupperat per källa | Larm på varje försök, eller filter på en enda källadress | En feltryckning ska inte larma, men ett angrepp från vilken källa som helst ska | MITRE ATT&CK T1110, incidentrapporten (lucka L4) | Alla servrar med SSH |
| 10 | Detektioner | Zonöverträdelse: larm redan vid en ZON-UT-DROP | Högre tröskel | Brusmätningen gav 20 träffar på 168 timmar, alla egna tester, så varje träff är värd att titta på | Brusmätning i v06, incidentrapporten (DNS-tunneln) | Alla servrar |

## ADR-001 – Zonbaserad segmentering

**Status:** Beslutad

### Kontext

Ett platt nätverk innebär att ett intrång på en
server kan påverka andra system i nätverket.

Administrationszonen och loggzonen har hög
känslighet eftersom de hanterar administration
och säkerhetsloggar.

### Alternativ

1. Ett gemensamt nätverk utan segmentering.
2. Segmentering utifrån verksamhetens funktioner.
3. Mikrosegmentering med en separat zon per server.

### Beslut

Vi valde att dela in nätverket i sex säkerhetszoner:

- Administration
- Logg
- CTF
- Elev
- Drift
- DMZ

Nätverket är uppdelat med VLSM och trafiken
filtreras med nftables och molnbrandväggar.

### Motivering

Zonbaserad segmentering begränsar åtkomsten
mellan olika verksamhetsfunktioner.

Beslutet stödjer Zero Trust och principen om
minsta möjliga åtkomst.

Mikrosegmentering kan ge bättre isolering men
kräver fler regler och mer administration.
Det kan vara lämpligare om servrarna inom samma
zon har olika säkerhetskrav.

### Konsekvenser

- Minskad risk för lateral rörelse.
- Tydligare ansvar för varje zon.
- Fler brandväggsregler behöver underhållas.
- Segmenteringen behöver verifieras regelbundet.

**Underlag:**

- [Adressplan](../v02-adressplan/adressplan.md)
- [Flödestabell](../v03-zonmodell/flodestabell.md)

## ADR-002 – Default Deny och begränsade trafikflöden

**Status:** Beslutad, med kvarstående verifieringsarbete

### Kontext

Servrarna behöver kunna kommunicera för administration,
uppdateringar, DNS, NTP och loggning. De behöver däremot
inte ha obegränsad åtkomst till andra system.

### Alternativ

1. Tillåta all trafik och blockera kända hot.
2. Blockera all trafik som standard och endast
   tillåta godkända flöden.

### Beslut

Vi använder policy drop för inkommande och utgående
trafik och tillåter nödvändiga flöden enligt flödestabellen.

Vi har även valt att ersätta det breda flödet F13
med mer begränsade regler för DNS, NTP och HTTPS.

### Motivering

En server ska endast kunna kommunicera med de
tjänster som behövs för dess funktion.

Det minskar risken för obehörig åtkomst och
begränsar möjligheten att ett intrång sprids.

### Konsekvenser

- Minskad attackyta.
- Bättre kontroll över nätverkstrafiken.
- Nya tjänster kan kräva nya regler.
- Ändrade paketserveradresser kan påverka uppdateringar.
- Samtliga tillåtna och nekade flöden behöver testas.

**Underlag:**

- [Flödestabell](../v03-zonmodell/flodestabell.md)
- [Gabriels testprotokoll](../scripts/gabriel/verifiering/testprotokoll.md)
- [Rasmus testprotokoll](../v04-regelverk/rasmus/testprotokoll.md)

## ADR-003 – Central loggning över TLS

**Status:** Beslutad och verifierad på dokumenterade servrar

### Kontext

Lokala loggar kan ändras eller raderas om en
angripare får administratörsbehörighet.

Loggar kan även innehålla känslig information
som behöver skyddas under överföringen.

### Alternativ

1. Endast lokal loggning.
2. Central loggning utan kryptering på TCP/514.
3. Central loggning över TLS på TCP/6514.

### Beslut

Vi valde central loggning över TLS till kursens
loggserver med rsyslog.

Loggarna analyseras i Wazuh och systemklockorna
synkroniseras med Chrony.

Den planerade egna loggmottagaren i teamets loggzon
används inte i den nuvarande labbmiljön.

### Motivering

Central loggning ger bättre spårbarhet och gör
det möjligt att utreda händelser även om lokala
loggar har raderats.

TLS skyddar loggarna under överföringen.
Synkroniserad tid gör att händelser från olika
servrar kan jämföras.

Loggstrategin ska stödja incidentutredning och
verksamhetens behov av säkerhetsövervakning.

### Loggkällor

| Loggkälla | Fråga som loggen ska besvara |
|---|---|
| SSH | Vem försökte logga in och lyckades det? |
| Auditd | Vilka administrativa åtgärder utfördes? |
| Nftables | Vilken trafik blockerades? |
| Systemloggar | Vilka systemhändelser och fel inträffade? |
| SELinux | Vilka otillåtna åtgärder blockerades? |

### Konsekvenser

- Bättre underlag för incidentutredningar.
- Skyddad överföring av känsliga loggar.
- Beroende av den centrala loggservern.
- Lagringstid och åtkomst behöver följas upp.
- Loggkedjan behöver övervakas för att upptäcka avbrott.

**Underlag:**

- [Central loggning](../v05-loggning/gabriel/centralloggning.md)
- [Skyddsbeskrivning](../v05-loggning/martin/skyddsbeskrivning.md)

## ADR-004 – Förbättrad detektion efter incidentutredningen

**Status:** Delvis genomförd

### Kontext

Under incidentutredningen i vecka 8 identifierade
vi luckor mellan paketfångsten och loggarna.

Vissa händelser kunde observeras i Wireshark
men saknade motsvarande loggbevis.

### Alternativ

1. Behålla befintlig loggning och utreda
   incidenter manuellt.
2. Komplettera loggningen med automatiska
   detektioner och tydliga incidentrutiner.

### Beslut

Vi valde att förbättra detektionen i Wazuh
och verifiera att säkerhetshändelser kan
upptäckas centralt.

Gabriel har skapat en egen SSH-monitor märkt
med MITRE ATT&CK T1110 – Brute Force.

### Motivering

Misslyckade SSH-inloggningar behöver kunna
upptäckas innan ett eventuellt intrång leder
till ytterligare skador.

Detektionerna gör det även lättare att
påbörja en incidentutredning i tid.

### Uppföljning från vecka 8

| Lucka | Åtgärd | Status |
|---|---|---|
| L1 – Portskanning | Förbättrad detektion av blockerad trafik | Delvis verifierad |
| L2 – DNS-tunnel | Kompletterande DNS-loggning | Föreslagen |
| L3 – Lateral rörelse | Begränsade SSH-flöden och bättre spårbarhet | Delvis genomförd |
| L4 – Brute Force | Central SSH-loggning och T1110-monitor | Verifierad på elev-44 och elev-36 (U9.3, 2026-12-02) |
### Verifiering

Gabriels SSH-monitor verifierades genom U9.3
och U9.4.

Segmentering, TLS-loggning och detektion
fungerade tillsammans inom tio minuter vid
det genomförda sluttestet.

### Konsekvenser

- Snabbare upptäckt av misstänkta händelser.
- Bättre underlag för incidenthantering.
- Risk för falsklarm vid legitim aktivitet.
- Detektioner och playbooks behöver följas upp.

**Underlag:**

- [Incidentrapport](../v08-incident/incidentrapport.md)
- [SSH-detektion](../v06-detektion/gabriel/detektion-ssh-bruteforce.md)
- [Gemensamma playbooks](../v06-detektion/playbooks.md)

## Kvarstående risker

| Risk | Föreslagen uppföljning |
|---|---|
| Komprometterad administrationsserver | Begränsa åtkomst och övervaka administrativa händelser |
| Avbrott i loggkedjan | Övervaka loggöverföring och köhantering |
| Ofullständig DNS-loggning | Utvärdera loggning på resolvern |
| Ofullständig testtäckning | Komplettera ej genomförda testfall |
| Ändrade paketserveradresser | Underhåll regler för systemuppdateringar |
| Falsklarm | Följ upp detektionernas träffmängd |

## Referenser från kursmaterialet

- NIST SP 800-207 – Zero Trust Architecture.
- Cybersäkerhetslagen (2025:1506).
- MCFFS 2026:11 – säkerhetsåtgärder, loggning och segmentering.
- MITRE ATT&CK.
- Projektets adressplan, flödestabell och verifieringsprotokoll.

## Slutsats

Vi har valt en lösning som balanserar säkerhet,
funktionalitet och administrativt arbete.

Segmentering, härdning, central loggning och
detektion kompletterar varandra och ger bättre
skydd och spårbarhet.
