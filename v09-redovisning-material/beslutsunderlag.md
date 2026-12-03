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
- [Reviderad flödestabell](../v03-zonmodell/flodestabellreviderad.md)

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

- [Flödestabell](../v03-zonmodell/flodestabellreviderad.md)
- [Gabriels testprotokoll](../scripts/gabriel/verifiering/testprotokoll.md)
- [DMZ-säkerhetsplan](../v04-regelverk/rasmus/dmz_sakerhetsplan.md)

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
| L4 – Brute Force | Central SSH-loggning och T1110-monitor | Verifierad på elev-44 |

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
