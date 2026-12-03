# Playbook – Nya användarkonton (DMZ, elev-20)

**Loggkälla:** auditd (EXECVE) → audisp-syslog → rsyslog TLS 6514 → loggservern → Wazuh
**ATT&CK:** T1136.001 Create Account: Local Account
**Syfte:** Upptäcka om någon skapar ett lokalt konto på webbservern för att kunna komma tillbaka (persistens).

**Varför elev-20:** webbservern tar emot trafik från internet och är den server som mest troligt blir hackad först. Ett nytt konto där är ett tecken på att en angripare vill stanna kvar.

### 1. Förberedelse
- Kontrollera att loggar från `elev-20` når Wazuh (Discover, `wazuh-archives-*`, `location: *elev-20*`).
- Ha listan över godkända konton och planerade ändringar tillgänglig.

### 2. Upptäckt och analys
- Välj tidsintervallet kring larmet (30 minuter).
- DQL i `wazuh-archives-*` (studieguide v6: tid → värd → fält):

`location: *elev-20* and full_log: *ADD_USER*`

- Läs `full_log`:
  - `acct="..."` = kontot som skapades
  - `res=success` = kontot skapades verkligen
  - `AUID="..."` = vem som loggade in och körde det, även efter sudo
- Försök som inte lyckades syns bara som EXECVE: `location: *elev-20* and full_log: *useradd*`. EXECVE visar ett försök, ADD_USER visar att kontot skapades.
- Tidszon: `full_log` är i UTC, Discover visar svensk tid (UTC+1).
- Kontrollera om kontot har lagts i gruppen `wheel`, alltså fått sudo:
  `location: *elev-20* and full_log: *wheel*`
- Ta bort värdfiltret för att se om samma konto har skapats på fler servrar.
- Jämför med godkända ändringar.

### 3. Begränsning och återställning
- Godkänt test eller planerad ändring: dokumentera och avfärda.
- Okänt konto: eskalera till ansvarig med kontonamn, tid, server, auid och loggutdrag.
- Bekräftat obehörigt: ansvarig beslutar om kontot ska låsas (`usermod -L`). Lås först i stället för att radera, så att bevisen finns kvar.

### 4. Uppföljning
- Dokumentera i triageloggen.
- Notera falsklarm (t.ex. paketinstallationer som skapar systemkonton) och justera filtret vid behov.

### Test
| Tid (UTC) | Kommando | Syns i Wazuh | Resultat |
|---|---|---|---|
| 2026-12-02 14:45:32 | `sudo useradd -M -s /sbin/nologin pbtest-rasmus` | Bara EXECVE (`a0="sudo" a1="useradd" ... a5="pbtest-rasmus"`) | Kontot skapades inte: `userdel` sa "does not exist" och `ausearch -m ADD_USER` gav inga träffar. Bara sudo startade. |
| 2026-12-02 15:03:22 | samma kommando, `echo $?` = 0 | Ja, `type=ADD_USER ... acct="pbtest-rasmus" ... res=success ... AUID="student"`, location `/var/log/remote/elev-20/syslog.log`, Discover 16:03:23 | Godkänt test, avfärdat. Kontot borttaget med `userdel`. |

**Lärdomar:**
1. Första filtret (`predecoder.program_name: useradd`) gav inga träffar, eftersom händelsen kommer från auditd med programnamnet `audisp-syslog`. Jag kontrollerade fältets värde i träffen och bytte filter.
2. EXECVE bevisar bara att kommandot startades. Jag kontrollerade med `ausearch -m ADD_USER` och såg att det första försöket inte skapade något konto. Därför söker playbooken på ADD_USER med `res=success`.
