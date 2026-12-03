# Demo 2 – Släpps igenom och larmar (SSH brute force)

## Syfte

Visa kedjan från händelse till larm: ett försök som brandväggen släpper igenom (SSH) loggas på servern, skickas krypterat till den centrala loggservern, syns i Wazuh och ger larm i vår monitor. Det är beat 2 i leveransmötet.

## Testet – 2026-12-02 kl. 21.53

Testet kördes med kursens godkända CTF-simulering U9.3. På jump:

```bash
date; kontrollera U9.3 start
```

CTF-servern gjorde misslyckade SSH-inloggningar med påhittade användarnamn mot elev-36 (loggservern).

## Kedjan och beläggen

| Steg | Vad som händer | Belägg | Bild |
|---|---|---|---|
| 1 | sshd loggar försöket på servern (Invalid user … from CTF-servern) | `full_log` i Wazuh visar den ursprungliga loggraden | 8a |
| 2 | rsyslog skickar loggen över TLS på tcp/6514 (flöde D5) | Loggsök visar kanalen TLS. Händelsen 20:53:23.010, mottagen 20:53:23.061 UTC, alltså 51 ms senare | 8b |
| 3 | Den centrala loggservern lagrar loggen | `location: /var/log/remote/elev-36/syslog.log` i Wazuh | 8a |
| 4 | Monitorn larmar | SSH-kontroll elev-36 larmade 21.53, samma minut som försöken | 8c |
| – | Kursens kontroll bekräftar | `kontrollera U9.3`: "Din egen monitor larmade på inloggningsförsöken" | 8d |

### Bild 8a – försöket i Wazuh, lagrat på loggservern
![8a](demo-bilder/8a-forsoken-i-wazuh_1.png)

### Bild 8b – loggen kom fram över TLS
![8b](demo-bilder/8b-loggen-over-TLS_1.png)

### Bild 8c – monitorn larmar 21.53
![8c](demo-bilder/8c-larm-ssh-kontroll_2.png)

### Bild 8d – kursens kontroll bekräftar
![8d](demo-bilder/8d-kontrollera-U9.3_2.png)

## Krav

MCFFS 2026:11 4 kap. 21 § (vad som loggas), 23 § (rätt tid, tidsstämplar i UTC) och 25 § (skydd vid överföring, TLS).

## Monitorinställningar – SSH-kontroll elev-36

| Inställning | Värde |
|---|---|
| Typ | Per query monitor, visual editor |
| Index | `wazuh-alerts-*` |
| Tidsfält | `@timestamp` |
| Kontrollintervall | 1 minut |
| Tidsfönster | 5 minuter |
| Filter | `rule.id` är 5710, `location` är `/var/log/remote/elev-36/syslog.log` |
| Gruppering | `data.srcip` (per källadress) |
| Trigger | Minst 5 försök från samma källa (IS ABOVE 4) |
| Severity | 1 (Highest) |

## Felet vi hittade och rättade

När testet kördes första gången larmade inte monitorn.

### Jämförelse före och efter

| Kontroll | Före | Efter |
|---|---|---|
| location-filter | `location is *elev-36*` | `location is /var/log/remote/elev-36/syslog.log` |
| Tidsfönster | 1 minut | 5 minuter |
| Träffar i förhandsgranskningen | 0 | 7 |
| Larm | Inget | Larm 21.53 |

### Orsak

Operatorn "is" kräver exakt värde, så jokertecknen gjorde att filtret aldrig matchade. Med ett fönster på 1 minut hann dessutom försöken falla ur fönstret innan de var indexerade.

## Triage enligt playbook 1 (brute force mot SSH)

| Fas | Resultat | Bild |
|---|---|---|
| Analys | Larmet 21.53–21.59, källa CTF-servern | 9a |
| Lyckades någon inloggning? | Nej. Inga träffar på `rule.id 5715` från samma källa, på någon server, de senaste 30 minuterna | 9b |
| Åtgärd | Avfärdat: kopplat till dokumenterat test (U9.3). Med okänd källa: eskalera med källadress, användarnamn och tider, och spärra adressen efter godkännande | – |
| Efterarbete | Dokumenterat i triageloggen, monitorn rättad | – |

### Bild 9a – larmet i monitorn
![9a](demo-bilder/9a-larmet-i-monitorn.png)

### Bild 9b – ingen lyckad inloggning
![9b](demo-bilder/9b-ingen-lyckad-inloggning.png)

## MITRE ATT&CK

**T1110 – Brute Force (T1110.001 Password Guessing).**

Kopplingen beskriver tekniken, den bevisar inte att en inloggning lyckades.

## Tidigare test – SSH-BruteForce-5712 (2026-12-01)

Teamets första brute force-monitor (SSH-BruteForce-5712, extraction query, `rule.id` 5710 och 5712, filtrerad på CTF-servern, minst 8 träffar på 5 minuter) saknade först tidsfilter. 216 historiska träffar höll larmet aktivt.

Efter att ett tidsfönster på 5 minuter lagts till gav sökningen 0 träffar, och ett nytt test (`kontrollera U6.2 start`, 10.38 CET) gav larm 10.39 CET.

Den monitorn är begränsad till en källadress, och därför används SSH-kontroll elev-36 i demon: den grupperar per källadress och fångar försök från vilken källa som helst.

## Kvar att göra

- En längre normaltrafikmätning för att bedöma falsklarm.
- Ett långsamt angrepp (färre än 5 försök på 5 minuter) larmar inte.
- Interna IP-adresser, värdnamn och fullständiga råloggar har utelämnats ur dokumentationen.
