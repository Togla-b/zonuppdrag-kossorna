## Kompletterande verifiering – 2026-11-30

### Syfte

Syftet med verifieringen är att kontrollera att detektionen
för root-kommandon fungerar i praktiken och att vanliga
användarkommandon inte genererar onödiga larm.

### Kontroll av monitor

- Status: Enabled
- Kontrollintervall: 1 minut
- Tidsfönster: 5 minuter
- Index: `wazuh-archives-*`
- Trigger: `root-command-detected`
- Tröskelvärde: Antal matchande händelser > 0
- Severity: 3 (Medium)

### Positivt test

Testet genomfördes på labbservern för att kontrollera att
ett kommando med root-behörighet genererar ett larm.

**Tid:** 2026-11-30 09:34:46 UTC

**Kommandon:**

```bash
date -u
sudo /usr/bin/true
```

**Förväntat resultat:**

Root-kommandot registreras av auditd, skickas vidare till
Wazuh och genererar ett larm.

**Verifiering av lokal logg:**

```bash
sudo ausearch -k root_commands -ts recent -i | grep -w true
```

En träff hittades i den lokala auditloggen.

**Verifiering i Wazuh Discover:**

```text
full_log: "root_commands" AND full_log: "true"
```

Sökningen gav en träff i Wazuh.

**Larmresultat:**

| Kontroll | Resultat |
|---|---|
| Trigger | root-command-detected |
| Starttid i Wazuh | 2026-11-30 10:35 |
| Sluttid i Wazuh | 2026-11-30 10:46 |
| Severity | 3 (Medium) |
| State | Completed |
| Resultat | Godkänt |

Tidszonen i Wazuh behöver bekräftas. Om Wazuh visar
svensk lokal tid stämmer larmets starttid överens
med tidpunkten för testet.

### Negativt test

Testet genomfördes för att kontrollera att vanliga
användarkommandon inte genererar root-larm.

**Tid:** 2026-11-30 09:49:19 UTC

**Kommandon:**

```bash
date -u
whoami
ls
pwd
```

**Förväntat resultat:**

Inget nytt root-larm ska genereras eftersom kommandona
körs utan root-behörighet.

**Faktiskt resultat:**

Vid uppföljningen i Wazuh hade inget nytt larm
registrerats. Det senaste larmet var fortfarande
det som startade 10:35 och avslutades 10:46.

**Resultat:** Godkänt, förutsatt att hela testfönstret
och efterföljande monitorcykel har passerat.

### Sammanställning

| Kontroll | Status |
|---|---|
| Monitor aktiverad | Verifierat |
| Lokal auditlogg | Verifierat |
| Central loggning i Wazuh | Verifierat |
| Positivt test | Godkänt |
| Negativt test | Inget nytt larm observerat |
| Normaltrafikmätning | Återstår |
| Korrelation med incident V8 | Återstår |

### Slutsats

Detektionen fungerar vid det positiva testet.
Root-kommandot registrerades lokalt och en matchande
loggpost hittades i Wazuh. Monitorn genererade ett larm.

Vid det negativa testet observerades inget nytt larm
när vanliga användarkommandon kördes utan sudo.

Inga ändringar i monitorns konfiguration eller
serverns säkerhetsinställningar behövdes.

En längre normaltrafikmätning återstår för att bedöma
risken för falska positiva larm.

### Informationssäkerhet

Interna IP-adresser, värdnamn och fullständiga råloggar
har utelämnats ur denna kompletterande dokumentation.
