# Zonuppdraget för team Kossorna - Boiler Room Uppgift

## Teamnamn: 
Kossorna

## Medlemmar
- Gabriel
- Algot
- Rasmus
- Martin
- Kareem
- Andre

## Ambitionsnivå
* Vårt mål är att lära oss så mycket som möjligt och utveckla vårt sammarbete i gruppen.
* Vi arbetar för att projektet ska bli så bra som möjligt.

## Kommunikation
- **Vår kanal:** team_kossorna_malmö_itsx26
- **Vi svarar inom:** Under inplanerad tid så ska man ha koll på kanalen och under resterande tid så kollar man när det finns möjlighet.
- **Blir vi sena eller borta hör vi av oss via:** Kanalen där ma kan skriva t.ex. om man är sjuk, om man blir sen eller om det har kommit upp något.

## Så fattar vi beslut
1. Alla lägger fram sina idéer.
2. Vi väger konsekvenserna och jämför vilket arbetssätt som blir smidigast.
3. Vi röstar – idén med flest röster kör vi på.


## Roller
- **Facilitator:** Kareem + Andre
- **Tidhållare:** Rasmus
- **Kundens röst:** Algot
- **Presentatörer:** Martin + Gabriel

## Våra regler

- Vi arbetar alltid under den inplanerade tiden. Om någon är sjuk eller borta ansvarar personen själv för att ta reda på var vi står och vilken riktning projektet har tagit.
- Alla lovar att delta i grupparbeten och Boiler Room-aktiviteter.
- Vi är aktiva i Slack-gruppen om inget hindrar oss.
- **När något skaver:** vi säger till tidigt med jag-budskap.
## Projektöversikt

Zonuppdraget är ett projekt inom kursen Infrastruktur
och nätverksgrunder.

Projektet omfattar nätverksanalys, adressplanering,
segmentering, central loggning, detektion,
systemhärdning och incidenthantering.

## Läsanvisning

Börja med [beslutsunderlaget](v09-redovisning-material/beslutsunderlag.md). Där står varför lösningen ser ut som den gör. Läs sedan [adressplanen](v02-adressplan/adressplan.md) och [flödestabellen](v03-zonmodell/flodestabell.md): de visar zonerna och vilken trafik som är tillåten, och varje brandväggsregel har ett flödes-id (D eller F) som går att följa till regelverket i v04. Testprotokollen i v04 visar att reglerna fungerar. Loggning, detektion och härdning finns i v05–v07, och incidentrapporten i v08 visar vad som hände och vad vi ändrade. Varje medlems egna filer ligger i en undermapp med medlemmens namn, se tabellen "Individuella ansvarsområden".

## Innehållsförteckning

| Vecka | Område | Dokumentation |
|---|---|---|
| V1 | TCP/IP, tillgångar och trafikbaslinje | [Nätverksanalys](v01-tillgangar-och-baslinje/) |
| V2 | Adressplan och VLSM | [Adressplan](v02-adressplan/adressplan.md) |
| V3 | Zonmodell och tillitsregler | [Zonmodell](v03-zonmodell/zonmodell.md), [Flödestabell](v03-zonmodell/flodestabell.md) |
| V4 | Segmentering och verifiering | [Regelverk](v04-regelverk/), [Testskript](scripts/) |
| V5 | Central loggning och TLS | [Loggning](v05-loggning/) |
| V6 | SOC, detektion och incidentrutiner | [Detektioner](v06-detektion/), [Playbooks](v06-detektion/playbooks.md) |
| V7 | SELinux och härdning | [Härdningsdokumentation](v07-hardning/) |
| V8 | Incidentutredning | [Incidentrapport](v08-incident/incidentrapport.md) |
| V9 | Beslutsunderlag och slutredovisning | [Beslutsunderlag](v09-redovisning-material/beslutsunderlag.md), [Demomaterial](v09-redovisning-material/) |

## Individuella ansvarsområden

| Medlem | Zon | Dokumentation |
|---|---|---|
| Gabriel | Administration | [Verifiering](scripts/gabriel/verifiering/), [Loggning](v05-loggning/gabriel/), [Detektion](v06-detektion/gabriel/), [Härdning](v07-hardning/gabriel/) |
| Martin | Logg | [Regelverk](v04-regelverk/martin/), [Loggning](v05-loggning/martin/), [Detektion](v06-detektion/martin/), [Härdning](v07-hardning/martin/) |
| Algot | CTF | [Verifiering](scripts/algot/), [Triage](v06-detektion/algot/), [Härdning](v07-hardning/algot/) |
| Rasmus | DMZ | [Regelverk](v04-regelverk/rasmus/), [Detektion](v06-detektion/rasmus/), [Härdning](v07-hardning/rasmus/) |
| Kareem | Elev | [Regelverk](v04-regelverk/Kareem/), [Härdning](v07-hardning/kareem/) |
| Andre | Drift | [Regelverk](v04-regelverk/andre/) |

## AI-användning och kritisk granskning

- [Gemensam AI-användning](metod/ai-anvandning.md)
- [Gabriels AI-logg](Ai-logg/Gabriel/elev44-AI-logg.md)
- [Martins AI-logg](metod/Martins%20AI%20logg.md)
- [Algots AI-logg](Ai-logg/Algot/Ai-logg-algot.md)
- [Rasmus AI-logg](Ai-logg/rasmus/Ai-logg.md)

Individuella metodbilagor och rättelseloggar
finns även under respektive medlems härdningsdokumentation.

## Slutredovisning

- [Demo 1 – Segmentering](v09-redovisning-material/demo1.md)
- [Demo 2 – Loggning och detektion](v09-redovisning-material/demo2.md)
- [Detektion av root-kommandon](v09-redovisning-material/detektion3-rootkommandon.md)

## Leveransstatus

Projektets genomförda kontroller, identifierade
avvikelser och kvarstående risker finns dokumenterade
i respektive rapport och testprotokoll.

Beslutsunderlaget beskriver säkerhetsbesluten
och motiveringarna bakom lösningen.
