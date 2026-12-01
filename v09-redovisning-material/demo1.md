# Demo 1 – Root Command Detection och Wazuh

## Syfte

Syftet är att verifiera att kommandon som körs
med root-behörighet registreras av auditd,
skickas vidare till Wazuh och genererar ett larm.

Detektionen ska även kontrolleras för att
säkerställa att vanliga användarkommandon inte
genererar onödiga root-larm.

## Loggkedja

1. Ett kommando körs med root-behörighet.
2. Auditd registrerar händelsen.
3. Loggen skickas vidare genom rsyslog.
4. Wazuh tar emot och indexerar loggen.
5. Monitorn söker efter matchande händelser.
6. Ett larm genereras när villkoret uppfylls.

## Monitorinställningar

| Inställning | Värde |
|---|---|
| Monitortyp | Per query monitor |
| Metod | Visual editor |
| Index | wazuh-archives-* |
| Tidsfält | @timestamp |
| Kontrollintervall | 1 minut |
| Tidsfönster | 5 minuter |
| Aggregation | COUNT OF documents |
| Filter | full_log innehåller root_commands |
| Källfilter | Egen labbserver |
| Tröskelvärde | Antal matchande dokument > 0 |
| Trigger | root-command-detected |
| Severity | 3 (Medium) |
| Status | Enabled |

## Positivt test – 2026-11-30

Testet genomfördes på den egna labbservern
med ett ofarligt kommando som inte ändrar
några filer eller systeminställningar.

### Testkommando

```bash
date -u
sudo /usr/bin/true
```

### Förväntat resultat

Root-kommandot ska registreras av auditd,
skickas till Wazuh och generera ett larm.

### Verifiering av lokal auditlogg

```bash
sudo ausearch -k root_commands -ts recent -i | grep -w true
```

En träff för testkommandot hittades i den
lokala auditloggen.

### Verifiering i Wazuh Discover

Index:

```text
wazuh-archives-*
```

Sökfilter:

```text
full_log: "root_commands" AND full_log: "true"
```

Sökningen gav en träff i Wazuh.

### Faktiskt resultat

Ett nytt larm med namnet root-command-detected
registrerades i Wazuh.

| Kontroll | Resultat |
|---|---|
| Testdatum | 2026-11-30 |
| Teststart UTC | 09:34:46 |
| Teststart CET | 10:34:46 |
| Larmstart CET | 10:35 |
| Larmslut CET | 10:46 |
| Trigger | root-command-detected |
| Severity | 3 (Medium) |
| State vid kontroll | Completed |
| Testresultat | Godkänt |

## Negativt test – 2026-11-30

Syftet med det negativa testet var att
kontrollera att vanliga användarkommandon
inte genererar ett root-larm.

### Testkommandon

```bash
date -u
whoami
ls
pwd
```

Kommandona kördes utan sudo.

### Förväntat resultat

Inget nytt root-larm ska genereras.

### Faktiskt resultat

Vid uppföljningen i Wazuh hade inget nytt
larm registrerats.

Det senaste larmet var fortfarande det som
startade 10:35 och avslutades 10:46.

| Kontroll | Resultat |
|---|---|
| Teststart UTC | 09:49:19 |
| Teststart CET | 10:49:19 |
| Root-behörighet | Nej |
| Förväntat resultat | Inget nytt larm |
| Faktiskt resultat | Inget nytt larm observerat |

## Tidsmätning

| Händelse | Tid CET |
|---|---|
| Positivt test startas | 10:34:46 |
| Larm genereras | 10:35 |
| Larm avslutas | 10:46 |
| Negativt test startas | 10:49:19 |

Larmet genererades under minuten efter
teststart.

Exakt detektionstid kunde inte fastställas
eftersom larmets starttid visades utan sekunder.

Tiderna för Wazuh-larmet anges utifrån
antagandet att gränssnittet visar CET.

Ytterligare sudo-kommandon kördes vid
verifieringen av auditloggen. Dessa kan
ha bidragit till larmets varaktighet.

## Triage enligt playbook

När ett root-larm genereras ska analytikern:

1. Kontrollera vilken server larmet gäller.
2. Identifiera vilket kommando som kördes.
3. Kontrollera användare och tidpunkt.
4. Undersöka om aktiviteten var godkänd.
5. Bedöma om händelsen behöver eskaleras.
6. Dokumentera observationer och slutsats.

### Bedömning av testhändelsen

Händelsen var förväntad och orsakades av
ett godkänt verifieringstest.

Ingen eskalering behövdes eftersom
root-kommandot kördes avsiktligt inom
den egna labbmiljön.

Ett root-larm innebär inte automatiskt
att ett angrepp har genomförts.

## Begränsningar

- Detektionen är begränsad till den egna
  labbservern genom monitorns källfilter.
- Legitima administrativa root-kommandon
  kan också generera larm.
- Detektionen skiljer inte automatiskt mellan
  godkänd och skadlig root-aktivitet.
- Det negativa testet omfattar endast de
  användarkommandon som testades.
- En längre normaltrafikmätning återstår.
- Exakt tidpunkt för uppföljningen av det
  negativa testet dokumenterades inte.

## Sammanställning

| Kontroll | Resultat |
|---|---|
| Monitor aktiverad | Verifierat |
| Monitorinställningar | Verifierat |
| Lokal auditlogg | Verifierat |
| Central loggning | Verifierat |
| Positivt test | Godkänt |
| Negativt test | Inget nytt larm observerat |
| Tidsmätning | Ungefärlig |
| Normaltrafikmätning | Återstår |

## Slutsats

Det positiva testet visar att root-detektionen
fungerar i den egna labbmiljön.

Testkommandot registrerades lokalt och en
matchande loggpost hittades i Wazuh.
Monitorn genererade ett nytt larm.

Vid det negativa testet observerades inget
nytt larm när vanliga användarkommandon
kördes utan root-behörighet.

Inga ändringar i monitorns konfiguration
eller serverns säkerhetsinställningar
behövdes under verifieringen.

Detektionen bidrar till ökad synlighet över
privilegierad aktivitet och ger SOC-analytikern
underlag för vidare incidentutredning.

## Informationssäkerhet

Interna IP-adresser, värdnamn och fullständiga
råloggar har utelämnats ur dokumentationen.
