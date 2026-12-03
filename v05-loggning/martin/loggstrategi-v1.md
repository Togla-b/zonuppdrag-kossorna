# Loggstrategi v1 – elev-36 (Martin, Loggzon 10.40.5.5)

Version 1 · 2026-11-06 · Loggserver: 172.20.1.58:6514 (TLS)

## Syfte

Loggarna ska göra det möjligt att i efterhand ta reda på vem som gjorde vad, när och på vilken server, även om servern har tagits över. Loggzonen är klassad med hög känslighet och hög driftkritikalitet. Därför prioriteras källor som visar inloggningar, root-kommandon och nekade flöden, och de skickas centralt över TLS där ingen elev kan ändra dem.

## 1. Loggkällekarta

| Källa | Var / hur den läses | Exempelrad (klistrad) | Vilken fråga den besvarar | Rotation | Hur långt bakåt | Tidsformat |
| --- | --- | --- | --- | --- | --- | --- |
| Systemlogg | /var/log/messages · `sudo tail` | `2026-11-06T13:21:37.804850+00:00 172.20.1.136 elev-36 sparbarhet[99863] VA1-martin` | Q4 | Varje vecka, 4 kopior | Ca 4–5 veckor | Centralt: RFC 5424, mikrosekunder och tidszon |
| Autentisering | /var/log/secure · `sudo tail` | `2026-11-06T13:21:59.432481+00:00 172.20.1.136 elev-36 sudo[99865] student : TTY=pts/0 ; PWD=/home/student ; USER=root ; COMMAND=/usr/bin/touch /tmp/VA4-martin` | Q1, Q2 | Varje vecka, 4 kopior | Ca 4–5 veckor | Centralt: RFC 5424, mikrosekunder och tidszon |
| Brandvägg (nftables) | Kärnloggen via journalen · `journalctl -k -g ZON-` | `2026-11-06T13:09:12.722496+00:00 172.20.1.136 elev-36 kernel ZON-UT-DROP IN= OUT=eth0 SRC=2.28.100.109 DST=1.1.1.1 ... DPT=83 ... SYN` | Q3 | Följer messages och journalen | Ca 4–5 veckor | Centralt: RFC 5424, mikrosekunder och tidszon |
| Audit | /var/log/audit/audit.log · `sudo ausearch -k root-cmd -i` | `type=SYSCALL msg=audit(1793971319.441:9604): ... auid=1000 uid=0 euid=0 ... comm="touch" exe="/usr/bin/touch" key="root-cmd"` | Q2 | Efter storlek: 5 × 8 MB | Beror på mängd, ca 40 MB | Unix-tid med millisekunder + serienummer |
| Journal | /run/log/journal · `journalctl` | Samma händelser som systemloggen och brandväggen – samma händelse i två lagringar | Q4 | Bara i minnet | Till senaste omstart | Mikrosekunder internt |
| rsyslogs egen logg | Journalen · `journalctl -u rsyslog` | (fel och varningar om leveransen, t.ex. att anslutningen till 172.20.1.58 bröts) | Q5 | Följer journalen | Till senaste omstart | Mikrosekunder internt |
| cron | /var/log/cron | – | Ingen – struken | Varje vecka, 4 kopior | Ca 4–5 veckor | – |
| maillog | /var/log/maillog | – | Ingen – struken | Varje vecka, 4 kopior | Ca 4–5 veckor | – |

## 2. Fem frågor och urval

| Fråga (tidsspann, subjekt, vad som ska fastställas) | Källor som krävs | Går att besvara idag? |
| --- | --- | --- |
| Q1. Loggade någon in via SSH på elev-36 från en annan adress än jump (172.20.1.2) under vecka 45? | Autentisering (secure) | Ja |
| Q2. Vilka kommandon kördes som root på elev-36 mellan 4 och 6 november, och vilken inloggad person (auid) körde dem? | Audit, autentisering (sudo) | Ja – visat med VA4: auid=1000 (student) |
| Q3. Vilka anslutningsförsök från elev-36 till internet, utanför flödestabellen, stoppades av brandväggen den 6 november? | Brandvägg (ZON-UT-DROP) | Ja – visat med VA3b (DPT=83) |
| Q4. Om elev-36 slutar skicka loggar: när hände det, och vilken var den sista händelsen innan? | Systemlogg, journal, alla källor centralt | Delvis – syns centralt, men journalen försvinner lokalt vid omstart |
| Q5. Fanns det perioder under vecka 45 då elev-36 inte kunde leverera loggar till loggservern, och kom de köade händelserna fram i efterhand? | rsyslogs egen logg, mottagningstid centralt | Ja – visat i U5.2 |

**Urval – skickas centralt:** systemlogg, autentisering, brandvägg och audit. Alla fyra skickas över TLS till 172.20.1.58:6514 (se verifieringsanteckningen).

**Motivering utifrån klassificeringen:** loggzonen har hög känslighet. Den som tar över loggservern kan påverka hela teamets spårbarhet. Därför räcker det inte att veta att någon loggade in (secure). Vi måste också kunna visa vad personen gjorde som root (audit, auid) och vilka flöden som stoppades (brandvägg).

## 3. Strukna källor och skäl

| Struken källa | Varför ingen fråga behöver den |
| --- | --- |
| cron | Inga schemalagda jobb körs på elev-36 som behöver följas upp |
| maillog | Ingen e-posttjänst körs på servern |
| spooler | Ingen utskriftstjänst |
| dnf.log | Paketuppdateringar besvarar ingen av frågorna |

Observera: journalen och /var/log/messages räknas inte som två källor till urvalet. Det är samma händelser i två lagringar.

## 4. Transport, skydd och verifiering

- **Transport:** TLS till 172.20.1.58:6514. Loggserverns certifikat kontrolleras mot kursens CA och namnet log.sec.chas-lab.dev. Klartextvägen till tcp/514 från vecka 4 är borttagen.
- **Format:** RFC 5424 (RSYSLOG_SyslogProtocol23Format), med mikrosekunder och tidszon, så att händelser från olika servrar kan läggas i en tidslinje.
- **Skydd:** se skyddsbeskrivning.md.
- **Verifiering:** se verifieringsanteckning.md, med VA1–VA4 och avvikelsen med dubbel leverans.

## 5. Kända brister och nästa steg

- Journalen sparas bara i minnet och försvinner vid omstart. Förslag: skapa /var/log/journal.
- Kön har ingen gräns (queue.maxDiskSpace saknas). Förslag: sätt en gräns.
- Lagringstiden på loggservern är okänd. Fråga till läraren.
- Lokal lagring räcker bara cirka fyra veckor, så den centrala loggen är den enda som räcker för intrång som upptäcks sent.
