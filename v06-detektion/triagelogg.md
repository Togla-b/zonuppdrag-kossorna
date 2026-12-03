# Triagelogg – Milstolpe 6
 
**Team:** Kossorna  
**Verktyg:** Wazuh  
**Syfte:** Dokumentera observation, analys, slutsats och åtgärd för teamets fyra detektioner.
 
## 1. Brute force mot SSH
 
**Playbook:** Brute force mot SSH  
**Berörd server:** `elev-13`, verifierat larm på `elev-36`  
**Monitor:** `SSH-kontroll elev-36`  
**Status:** Larm verifierat 2026-12-02
 
**Observation:**  
I SSH-loggarna på `elev-13` har vi observerat upprepade misslyckade inloggningsförsök, bland annat `Invalid user` från IP-adressen `172.20.1.10`. Flera olika användarnamn förekommer. Vi har även genomfört tester med misslyckade inloggningar.
 
**Analys:**  
Händelserna kan tyda på lösenordsgissning eller försök att identifiera giltiga användarkonton. Vi behöver kontrollera antalet försök från samma IP, om någon lyckad inloggning följde och om andra servrar berördes.
 
**Slutsats:**  
Aktiviteten liknar ett brute force-försök. Larmet 2026-12-02 är verifierat och kopplat till ett godkänt test (U9.3), se verifieringen nedan.
 
**Åtgärd:**  
Undersök vidare och verifiera att SSH-loggarna når Wazuh. Eskalera om aktiviteten inte kan förklaras eller om en misstänkt lyckad inloggning upptäcks. Avfärda dokumenterade testhändelser.
 
**Verifiering 2026-12-02 (`elev-36`):**  
- Händelse 21.53: ctf-servern gjorde misslyckade SSH-inloggningar med påhittade användarnamn (kursens test, `kontrollera U9.3 start`).
- Loggkedjan: loggraden var framme på loggservern över TLS 20:53:23.061 UTC, 51 ms efter händelsen.
- Larm: monitorn `SSH-kontroll elev-36` (minst 5 försök från samma källa inom 5 minuter) larmade 21.53–21.59.
- Lyckade inloggningar: inga träffar på `rule.id 5715` från samma källa, på någon server, de senaste 30 minuterna.
- Åtgärd: avfärdat, kopplat till dokumenterat test (U9.3).
- Belägg med bilder: `v09-redovisning-material/demo2.md`.
 
---
 
## 2. Zonöverträdelse – blockerad trafik
 
**Playbook:** Zonöverträdelse  
**Berörd server:** `elev-36`  
**Monitor:** `Zonöverträdelse elev-36`  
**Status:** Larm verifierat 2026-12-03
 
**Observation:**  
Brandväggen nftables har registrerat blockerad utgående trafik med loggprefixet `ZON-UT-DROP`. I dokumentationen finns testhändelser mot `1.1.1.1` på port 81 och 8080.
 
Under ett mätfönster på 24 timmar registrerades 6 träffar och under 168 timmar registrerades 20 träffar. Enligt dokumentationen var samtliga framkallade tester.
 
**Analys:**  
Den blockerade trafiken stämmer med den definierade detektionen. En sådan händelse kan bero på obehörig kommunikation eller felkonfiguration, men i detta fall är den dokumenterade trafiken kopplad till gruppens tester.
 
**Slutsats:**  
De dokumenterade testhändelserna bedöms som legitim testaktivitet. Det finns inget i underlaget som visar att dessa tester var skadliga.
 
**Åtgärd:**  
Avfärda de kända testhändelserna efter kontroll mot testplanen. Behåll brandväggens blockering. Eskalera framtida okända eller misstänkta zonöverträdelser enligt playbooken.
 
**Verifiering 2026-12-03:**  
- Händelse framkallad 15:34 UTC på `elev-36`: `timeout 3 bash -c 'exec 3<>/dev/tcp/1.1.1.1/8080'`, kod 124 (stoppad tyst).
- Larm från monitorn `Zonöverträdelse elev-36` 15:34 UTC, samma minut som händelsen.
- Larmet matchar den framkallade händelsen och avfärdas som dokumenterat test. Se `v06-detektion/martin/02-zonovertradelse.md`.
 
---
 
## 3. Kommando som körs som root
 
**Playbook:** Kommando som körs som root  
**Berörd server:** `elev-44` (Admin-zonen)  
**Monitor:** `root-commands-elev44-grupp`  
**Trigger:** `root-command-detected`  
**Status:** Larm verifierat, exakt händelsekoppling återstår
 
**Observation:**  
Den 11 november genomfördes ett planerat test där kommandot `sudo /usr/bin/touch /tmp/root-monitor-test` kördes på Adminservern.
 
Auditd registrerade root-aktivitet med nyckeln `root_commands`. Wazuh har även registrerat ett larm med allvarlighetsgrad 3 (Medium), som startade kl. 11:50 och avslutades kl. 11:56.
 
Vid en senare kontroll av loggarna hittades även processen `unix_chkpwd` kl. 11:49:46 svensk tid. Loggen visade `auid=1000`, `euid=0`, `success=yes` och `key="root_commands"`.
 
**Analys:**  
Detektionen identifierar kommandon och processer som körs med root-behörighet. Sådan aktivitet är inte automatiskt skadlig eftersom legitim systemadministration också kan utlösa larm.
 
Monitorn och dess trigger har kontrollerats i Wazuh. Larmet kl. 11:50 ligger tidsmässigt nära de registrerade händelserna, men vi har ännu inte fastställt exakt vilken logghändelse som utlöste det.
 
**Slutsats:**  
Det planerade `touch`-kommandot är legitim testaktivitet. Wazuh-monitorn har bekräftats kunna utlösa larm, men kopplingen mellan det specifika testkommandot och larmet behöver verifieras ytterligare.
 
**Åtgärd:**  
Dokumentera testaktiviteten. Ingen incidentåtgärd krävs för det godkända testet. Okända eller misstänkta root-kommandon ska undersökas och vid behov eskaleras.
 
**Verifiering som återstår:**  
- Kontrollera motsvarande `touch`-logg och dess tidsstämpel.
- Jämför logghändelsen med larmets tid.
- Dokumentera eventuellt negativt test.
 
---
 
## 4. Skapande av nya användarkonton

**Playbook:** Skapande av nya användarkonton (se `v06-detektion/rasmus/playbook-nya-konton.md`)  
**Berörd server:** `elev-20` (DMZ)  
**Monitor:** Ingen, händelsen hittas med sökning i Discover  
**Status:** Händelse verifierad 2026-12-02, monitor återstår

**Observation:**  
Den 2 december genomfördes ett planerat test där kommandot `sudo useradd -M -s /sbin/nologin pbtest-rasmus` kördes på webbservern.

Auditd registrerade händelsen `type=ADD_USER` med `acct="pbtest-rasmus"`, `res=success` och `AUID="student"`. Händelsen syntes i Wazuh (`wazuh-archives-*`) kl. 16:03:23 svensk tid, med location `/var/log/remote/elev-20/syslog.log`.

Ett tidigare försök kl. 14:45:32 UTC syntes bara som `EXECVE`. `ausearch -m ADD_USER` gav inga träffar, så inget konto skapades då.

**Analys:**  
Skapandet av ett nytt användarkonto kan vara en godkänd administrativ åtgärd, men kan också vara ett tecken på att en angripare vill behålla åtkomsten (T1136.001).

`AUID` visar vem som loggade in och körde kommandot, även efter sudo. Kontot skapades utan grupp (`-G`) och lades därför inte i `wheel`, så det fick ingen sudo-behörighet. `EXECVE` visar bara att ett kommando startades, medan `ADD_USER` med `res=success` visar att kontot faktiskt skapades.

**Slutsats:**  
Det planerade kontot är legitim testaktivitet. Kontot skapades av en känd administratör vid en planerad tidpunkt.

**Åtgärd:**  
Dokumentera testaktiviteten. Kontot togs bort med `userdel pbtest-rasmus`. Okända konton ska eskaleras, och vid bekräftad obehörig aktivitet låses kontot med `usermod -L` innan något raderas, så att bevisen finns kvar.

**Verifiering 2026-12-02 (`elev-20`):**  
- Händelse 15:03:22 UTC: `sudo useradd -M -s /sbin/nologin pbtest-rasmus`, kod 0.
- Loggkedjan: auditd → audisp-syslog → rsyslog över TLS 6514 → loggservern → Wazuh.
- Sökning: `location: *elev-20* and full_log: *ADD_USER*` gav en träff med `res=success`.
- Behörighet: kontot skapades utan `-G`, alltså inte i gruppen `wheel`.
- Åtgärd: avfärdat som dokumenterat test, kontot borttaget.

**Verifiering som återstår:**  
- En Alerting-monitor som larmar på `ADD_USER`.


## Sammanfattning
 
| Detektion | Bedömning | Status |
|---|---|---|
| Brute force mot SSH | Larm verifierat 2026-12-02 21.53 (U9.3), ingen lyckad inloggning | Verifierad |
| Zonöverträdelse | Larm verifierat 2026-12-03 15:34 UTC, dokumenterat test | Verifierad |
| Root-kommandon | Planerat test är legitimt | Larm verifierat, exakt händelsekoppling återstår |
| Nya användarkonton | Godkänt test på elev-20 2026-12-02 15:03 UTC, kontot borttaget | Händelse verifierad, monitor återstår | 
## Test av playbooks
 
Varje playbook ska genomföras av en annan gruppmedlem än den som skrev den.
 
| Playbook | Testad av | Datum | Resultat |
|---|---|---|---|
| Brute force mot SSH | Martin | 2026-12-02 | Följd från larm till åtgärd, se avsnitt 1 och demo2.md |
| Zonöverträdelse | Ej dokumenterat | – | Återstår att dokumentera |
| Root-kommandon | Ej dokumenterat | – | Återstår att dokumentera |
| Nya användarkonton | Ej dokumenterat | – | Återstår att dokumentera |
