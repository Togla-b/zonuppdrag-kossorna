# DMZ-säkerhetsplan – elev-20

**Ansvarig:** Rasmus (team Kossorna)
**Server:** elev-20, webbserver i DMZ
**Regelverk:** [`zon.nft`](zon.nft) · **Tester:** [`testfall.csv`](testfall.csv) · **Flödestabell:** [`README.md`](README.md)

---

## 1. Vad som skyddas och varför den ligger i DMZ

elev-20 är teamets publika webbserver. Den är klassad **medel**: den innehåller ingen känslig data själv, men om den står still förlorar verksamheten sin webbtjänst.

Den ligger i en egen zon, DMZ, eftersom den är den enda servern som tar emot trafik från internet. Den är därför den server som mest troligt blir hackad. DMZ ska se till att en angripare som tar över webbservern **inte kommer vidare** till något viktigare.

| Gränssnitt | Nät | Används till |
|---|---|---|
| eth0 | Internet | Webb in (80/443), uppdateringar och NTP ut |
| eth1 | Labbnätet 172.20.1.0/24 | Jump, ctf-kontroller, loggservern |
| eth2 | Teamnätet (10.40.5.37) | Adminservern, ICMP inom teamet |

## 2. Grundregel: allt är nekat i båda riktningarna

Båda kedjorna (`in` och `ut`) har `policy drop`. Bara flöden som står i flödestabellen är tillåtna.

- **Inkommande** nekas så att ingen kan nå tjänster som inte ska vara publika.
- **Utgående** nekas så att en hackad webbserver inte kan ringa hem, ladda ner verktyg eller skicka ut data.

Först i båda kedjorna står `ct state established,related accept`, så att svar på tillåtna anslutningar kommer fram.

## 3. Tillåtna flöden

**In till webbservern**

| Id | Från | Port | Varför |
|---|---|---|---|
| F8 | Internet (eth0) | tcp 80, 443 | Webbtjänsten, det enda som ska vara publikt |
| D1 | Jump 172.20.1.2 | tcp 22 | Administration, bara via jump |
| F3 | Adminservern 10.40.5.2 | tcp 22 | Administration från teamets adminserver |
| D2, D7, D8 | ctf 172.20.1.10 | tcp 22, 80, 7520 | Kursens kontroller |
| F1 | Teamnätet (eth2) | ICMP | Felsökning inom teamet |

**Ut från webbservern**

| Id | Till | Port | Varför |
|---|---|---|---|
| D3 | Hetzners DNS 185.12.64.1–2 | 53 | Namnuppslag, bara mot de egna resolvrarna |
| D4 | Internet | udp 123 | Rätt tid, krävs för att loggarna ska kunna korreleras |
| D5 / D5-TLS | Loggservern 172.20.1.58 | tcp 514 / 6514 | Skicka loggar centralt |
| D6 | DHCP | udp 67 | Behålla adressen |
| F13 | Internet | tcp 80, 443 | Säkerhetsuppdateringar med dnf |
| F1 | Teamnätet (eth2) | ICMP | Felsökning inom teamet |

## 4. Skydd mot lateral rörelse

Om webbservern blir hackad ska angriparen inte kunna gå vidare.

- **F10** stoppar alla nya anslutningar från webbservern till adminservern 10.40.5.2. Adminservern får SSH:a in (F3), men DMZ får aldrig börja prata med admin.
- **Inga flöden till interna servrar.** Webbservern har ingen regel ut mot databasen eller andra servrar. Det som inte står i tabellen nekas.
- **SSH ut är nekat** (test T7). En angripare kan inte hoppa vidare med SSH från webbservern.
- **DNS bara mot Hetzner** (test T5). Det försvårar DNS-tunnlar mot egna servrar.

## 5. Loggning

- Allt som droppas loggas med prefixen `ZON-IN-DROP` och `ZON-UT-DROP`, högst 10 per minut så att loggen inte översvämmas.
- Loggarna skickas till loggservern 172.20.1.58 över TLS (tcp/6514). En angripare med root på webbservern kan radera lokala loggar, men inte det som redan har skickats.
- Från loggarna går det att se försök att nå stängda portar in, och försök från en hackad server att ta sig ut.

## 6. Härdning med SELinux

- SELinux körs i **enforcing**, både nu och efter omstart (U7.1).
- Webbinnehållet i `/srv/zonwebb` har rätt kontext via `semanage fcontext`, så att den tål en relabel (U7.2).
- Tjänsten zonvakt kör i en egen domän, `zonvakt_t`, som inte är permissiv (U7.3).
- Även om webbprocessen tas över begränsar SELinux vilka filer och portar den kommer åt.

## 7. Hur det testas

- `test.sh` med `testfall.csv` testar 10 fall: tillåtna och nekade flöden in och ut. Alla 10 gav förväntat resultat.
- De inkommande testerna körs från jump, inte från elev-20 själv, eftersom trafik från servern till sig själv går via `lo` och alltid släpps.
- Före varje laddning kontrolleras syntaxen med `nft -c -f zon.nft`.

## 8. Kvarstående risker

| Risk | Varför den finns kvar | Vad som kunde göras |
|---|---|---|
| F13 släpper tcp 80/443 till hela internet | dnf använder speglar på många adresser | Använd en intern spegel eller en proxy |
| D4 NTP till hela internet | NTP-servrarna har inga fasta adresser | Låt servern hämta tid från en egen tidsserver |
| D5 syslog i klartext på tcp/514 är kvar | Används parallellt med TLS | Ta bort D5 när TLS är verifierat |
| F1 släpper all ICMP från teamnätet | Enkelt vid felsökning | Begränsa till echo-request och echo-reply |
| Webbtjänsten själv kan ha sårbarheter | Paketfiltret ser bara portar, inte innehåll | Uppdatera regelbundet; en WAF kunde stoppa angrepp mot appen |