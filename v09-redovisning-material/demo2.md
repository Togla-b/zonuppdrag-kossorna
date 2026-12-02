# Demo 2 – SSH Brute Force och Wazuh

## Syfte

Syftet är att verifiera att upprepade misslyckade
SSH-inloggningar upptäcks av Wazuh och genererar
ett larm i vår SOC-miljö.

## Identifierad felkonfiguration

Vid granskning av monitorn SSH-BruteForce-5712
upptäcktes att queryn saknade ett tidsfilter.

Sökningen gav 216 matchande dokument trots att
inget nytt test hade genomförts. Tröskelvärdet
var 8 dokument, vilket gjorde att larmet låg
kvar som aktivt.

Historiska händelser räknades tillsammans utan
någon tidsbegränsning.

## Korrigering

Den ursprungliga queryn säkerhetskopierades innan
ändringen genomfördes.

Följande tidsfilter lades till:

```json
{
    "range": {
        "timestamp": {
            "gte": "now-5m",
            "lte": "now"
        }
    }
}
```

Efter korrigeringen gav sökningen 0 träffar.
Det tidigare aktiva larmet avslutades och
monitorn förblev aktiverad.

| Kontroll | Före | Efter |
|---|---|---|
| Tidsfönster | Saknas | 5 minuter |
| Matchande dokument | 216 | 0 |
| Larmstatus | Active | Completed |
| Tröskelvärde | 8 | 8 |

## Monitorinställningar

| Inställning | Värde |
|---|---|
| Monitor | SSH-BruteForce-5712 |
| Typ | Per query monitor |
| Metod | Extraction query editor |
| Index | wazuh-alerts-4.x-* |
| Kontrollintervall | 1 minut |
| Tidsfönster | 5 minuter |
| Regel-ID | 5710 och 5712 |
| Källfilter | CTF-servern |
| Tröskelvärde | Minst 8 matchande dokument |
| Trigger | SSH Brute Force Detected |
| Severity | 1 (Highest) |
| Status | Enabled |

### Query

```json
{
    "query": {
        "bool": {
            "filter": [
                {
                    "term": {
                        "data.srcip": {
                            "value": "MASKERAD_IP",
                            "boost": 1
                        }
                    }
                },
                {
                    "terms": {
                        "rule.id": [
                            "5710",
                            "5712"
                        ],
                        "boost": 1
                    }
                },
                {
                    "range": {
                        "timestamp": {
                            "gte": "now-5m",
                            "lte": "now"
                        }
                    }
                }
            ],
            "adjust_pure_negative": true,
            "boost": 1
        }
    }
}
```

### Trigger condition

```java
return ctx.results[0].hits.total.value >= 8;
```

## Positivt test – 2026-12-01

Testet genomfördes med lärarens godkända
CTF-simulering U6.2.

Följande kommandon kördes på jump:

```bash
date -u
kontrollera U6.2 start
```

CTF-servern genomförde enligt kontrollens svar
tolv misslyckade SSH-inloggningar med påhittade
användarnamn mot den egna labbservern.

### Förväntat resultat

Wazuh registrerar autentiseringsförsöken och
monitorn genererar ett larm när tröskelvärdet
uppnås inom tidsfönstret.

### Faktiskt resultat

Ett nytt larm genererades med namnet
SSH Brute Force Detected.

| Kontroll | Resultat |
|---|---|
| Teststart UTC | 09:38:31 |
| Teststart CET | 10:38:31 |
| Logghändelse CET | 10:38:39.728 |
| Larmstart CET | 10:39 |
| Larm observerat CET | 10:40 |
| Severity | 1 |
| State vid kontroll | Active |
| Testresultat | Godkänt |

## Regeldetaljer

| Fält | Värde |
|---|---|
| rule.id | 5710 |
| rule.description | sshd: Attempt to login using a non-existent user |
| rule.level | 5 |
| rule.mitre.id | T1110.001, T1021.004 |
| rule.mitre.technique | Password Guessing, SSH |
| rule.mitre.tactic | Credential Access, Lateral Movement |

## MITRE ATT&CK

- T1110.001 – Password Guessing:
  Försök att gissa inloggningsuppgifter.

- T1021.004 – SSH:
  Fjärråtkomst till system via SSH.

MITRE-kopplingen beskriver möjliga angreppstekniker.
Den bevisar inte att en inloggning lyckades.

## Tidsmätning

En matchande logghändelse registrerades cirka
8,7 sekunder efter teststart.

Larmet genererades under minuten 10:39 CET
och observerades 10:40 CET.

Exakt detektionstid kunde inte fastställas
eftersom larmets starttid visades utan sekunder.

## Slutsats

Det positiva testet visar att monitorn fungerar
efter korrigeringen av tidsfönstret.

Tidigare historiska händelser höll larmet aktivt.
Efter korrigeringen avslutades det gamla larmet
och den nya CTF-simuleringen genererade ett nytt.

Ändringen förbättrar detektionens relevans genom
att endast räkna aktuella händelser inom ett
tidsfönster på fem minuter.

Monitorn är fortfarande begränsad till en specifik
källadress. Den täcker därför inte automatiskt
SSH-angrepp från andra källor.

En längre normaltrafikmätning behövs för att
bedöma förekomsten av falska positiva larm.

## Informationssäkerhet

Interna IP-adresser, värdnamn och fullständiga
råloggar har utelämnats ur dokumentationen.
