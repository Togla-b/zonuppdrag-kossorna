## Fråga

Hur använder jag jq och vilka flaggor kan jag använda?

## Svar

`jq` är ett terminalverktyg för att läsa, filtrera och bearbeta JSON. Du kan till exempel visa innehållet mer lättläst, plocka ut ett fält eller välja poster som matchar ett villkor.

Grundformen är:

```bash
jq 'filter' fil.json
```

Filtret talar om vad du vill göra med innehållet.

### Ett enkelt exempel

Anta att `person.json` innehåller:

```json
{"namn":"Alex","alder":25}
```

Visa hela innehållet med tydliga indrag:

```bash
jq . person.json
```

Punkten `.` betyder hela innehållet.

Visa bara namnet:

```bash
jq -r '.namn' person.json
```

Resultat:

```text
Alex
```

`.namn` väljer fältet namn. Flaggan `-r` gör att texten visas utan JSON-citattecken.

### Välja poster med select

Om `personer.json` innehåller en lista:

```json
[
  {"namn":"Alex","alder":25},
  {"namn":"Sam","alder":17}
]
```

kan du visa personerna som är minst 18 år:

```bash
jq '.[] | select(.alder >= 18)' personer.json
```

- `.[]` går igenom personerna i listan.
- `|` skickar varje person vidare till nästa del av filtret.
- `select(...)` behåller bara de personer som uppfyller villkoret.
- `>= 18` betyder 18 eller högre.

`select` är en funktion i jq, inte en kommandoflagga.

### Användbara flaggor

| Flagga | Vad den gör |
| --- | --- |
| `-r` | Visar textvärden utan JSON-citattecken. |
| `-c` | Skriver varje resultat kompakt på en rad. |
| `-s` | Samlar alla JSON-värden från indata i en lista innan filtret körs. |
| `--arg namn värde` | Skapar en textvariabel som kan användas i filtret. |

Exempel med `-c`:

```bash
jq -c '.[]' personer.json
```

Det visar en person per rad istället för flera rader med indrag.

Exempel med `--arg`:

```bash
jq --arg namn "Alex" '.[] | select(.namn == $namn)' personer.json
```

Det väljer personen som heter Alex. `--arg` skickar in texten som variabeln `$namn`, och `==` betyder lika med.

### Räkna innehåll

Om filen innehåller en lista kan du räkna antalet poster så här:

```bash
jq 'length' personer.json
```

Resultatet blir `2` för listan ovan.

Om filen istället innehåller ett separat JSON-objekt på varje rad kan du först samla objekten med `-s`:

```bash
jq -s 'length' handelser.json
```

Skillnaden är alltså hur filen är uppbyggd: en lista eller flera separata JSON-objekt.

I Bash sätter du normalt enkla citattecken runt filtret, så att terminalen inte försöker tolka exempelvis `$namn` innan jq får det.

---

### Cirka 2026-10-29

## Fråga

Hur visste du att det var dem portarna som avvisades av brandväggen?

## Svar

Man måste titta på svaret till försöket, inte bara portnumret. Ett tyst drop ger inget svar. En brandvägg kan avvisa med till exempel ICMP administratively prohibited eller TCP RST. En stängd TCP port kan också svara med RST, så RST ensamt bevisar inte vem som avvisade. Man behöver läsa paketens innehåll och sammanhanget i fångsten.

Portnumren i sig visar inte att filtret avvisade dem. De konkreta portarna och lösningsorden från min personliga CTF uppgift är utelämnade här.

---

## Fråga

Var får du D4 NTP och sånt från?

## Svar

`D4` är ett radnamn i flödestabellen. Det är ingen särskild nftables funktion. `NTP` är protokollet för att synkronisera klockan, vanligtvis över UDP port 123. Beskrivningen kopplar brandväggsregeln till det flöde som den ska tillåta.

---

## Fråga

Vad menar du med vår flödestabell?

## Svar

Det är tabellen där ni skriver vilken trafik som behövs: från vem, till vem, vilket protokoll och vilken port. Där står också varför trafiken behövs och var den ska filtreras. Brandväggsreglerna ska följa den tabellen.

---

## Fråga

Jag vill själv lära mig att hitta dessa, hur hade jag kunnat veta vart jag ska börja?

## Svar

Börja med vad uppgiften frågar efter. Om du letar efter misslyckade inloggningar som till slut lyckas, sök först efter inloggningsrader. Jämför sedan server, källadress och tid mellan de misslyckade och lyckade försöken. En lyckad inloggning ensam visar inte hela kedjan.

```bash
grep -E 'sshd.*(Failed|Accepted)' ~/ctf/U5.4-loggjakt.log
```

`-E` använder utökade reguljära uttryck. `(Failed|Accepted)` matchar antingen Failed eller Accepted.

---

## Fråga

Vart hittade du domännamnet i loggen?

## Svar

Det stod i argumentet till curl i EXECVE posten:

```text
a3="https://demo.example.org/x.sh"
```

Här används en påhittad exempeladress. Domännamnet finns i argumentet till curl. EXECVE posten kopplas till SYSCALL posten med samma tid och serienummer. Ett numeriskt auid kan koppla kommandot till ett inloggat konto, medan unset inte ger den kopplingen. Adressen i loggen ska läsas som bevis, inte köras som ett nytt kommando.

---

### Cirka 2026-11-08

## Fråga

Vad menas med diskstödd kö?

## Svar

Det är en kö som använder minne men också kan spara väntande meddelanden på disk. I vår konfiguration gjorde `queue.filename` att kön fick stöd för disk, och `queue.saveOnShutdown="on"` sparade väntande meddelanden vid en ordnad avstängning. Därför kunde meddelandena finnas kvar efter en omstart av rsyslog. Det betyder inte att varje meddelande alltid skrivs direkt till disk eller att allt är skyddat vid ett plötsligt strömavbrott.

---

### Cirka 2026-11-08

## Fråga

Student i detta fallet var väl jag?

## Svar

Ja, `student` var kontot du loggade in med på din elevserver. `auid=1000` visade den ursprungliga inloggade användaren. När du körde med sudo kunde processen ha `euid=0`, alltså root behörighet, samtidigt som auid fortfarande visade student. Det ger spårbarhet till kontot som startade sessionen.

---

### Cirka 2026-11-09

## Fråga

Hur skapar jag händelsen?

## Svar

Du kan skapa ett loggmeddelande med `logger` på servern som skickar sina loggar vidare:

```bash
logger -p user.notice -t sparbarhet "U5.5 DIN_IDENTIFIERARE"
```

Byt ut `DIN_IDENTIFIERARE` mot den du fått. Kommandot skapar meddelandet lokalt. Det är rsyslog konfigurationen som avgör om det skickas vidare över TLS och vilket format det får.

---

## Fråga

Vad menar du med prioritet och tagg i -p och -t?

## Svar

I `logger` väljer `-p` loggens facility och severity, till exempel `user.notice`. Facility är kategorin och severity är allvarlighetsnivån. `-t` sätter en tagg, till exempel `sparbarhet`, så att du lättare kan känna igen och söka efter meddelandet.

---

## Fråga

Vad betyder till exempel Flags P?

## Svar

I tcpdump betyder `P` TCP flaggan PSH, push. Den signalerar att mottagaren ska göra datan tillgänglig för applikationen utan att vänta på mer data i samma ström. I `[P.]` betyder punkten ACK. Det är vanligt att se på paket med data, men flaggan visar inte vad innehållet är eller att det är krypterat.

---

## Fråga

Vad betyder ack 1?

## Svar

ACK numret visar nästa byte som mottagaren förväntar sig från motparten. Med tcpdumps vanliga relativa sekvensnummer betyder `ack 1` att nästa förväntade byte har nummer 1 i den riktningen. Det är inte en räknare som säger att ett paket har tagits emot. SYN förbrukar också ett sekvensnummer.

---

## Fråga

Vad visar det när tcpdump säger listening on eth1?

## Svar

Det betyder att tcpdump har börjat lyssna på nätverkskortet eth1. Det bevisar inte att trafiken du söker har kommit fram. Du måste vänta på paket som matchar filtret, eller skapa en testhändelse som ger trafik.

```bash
sudo tcpdump -nn -i eth1 'host 192.0.2.10 and port 6514'
```

`-nn` visar adresser och portar som siffror. `-i` väljer nätverkskort. `host` behövs framför adressen i det här filtret. Adressen är ett dokumentationsexempel, inte loggserverns riktiga adress.

---

## Fråga

På Wazuh, var ser jag loggarna?

## Svar

I Discover kan du välja indexet `wazuh-alerts-*` för att se händelser som har blivit larm. Välj rätt tidsperiod och filtrera på till exempel `rule.id` eller källadress. Alla insamlade händelser finns inte nödvändigtvis i alerts. I kursmiljön används `wazuh-archives-*` för den bredare insamlade loggmängden.

---

## Fråga

Vad betyder sort och uniq -c när jag räknar källadresser?

## Svar

`sort` lägger raderna i ordning så att lika adresser hamnar bredvid varandra. `uniq -c` räknar hur många gånger varje intilliggande grupp förekommer.

```bash
jq -r '.data.srcip' fil.json | sort | uniq -c | sort -nr
```

Här plockar jq ut adresserna. Sista `sort -nr` sorterar antalet numeriskt med största värdet först. Många händelser från en adress är en ledtråd, men bevisar inte ensamt att det är ett angrepp.

---

### Cirka 2026-11-26

## Fråga

Vad betyder permissive=0 i en AVC logg?

## Svar

Det betyder att överträdelsen blockerades, inte bara loggades i permissivt läge. Läs också `comm` för processens namn, `scontext` för processens domän, `tcontext` för resursens typ och klamrarna efter `denied` för operationen som nekades. I zonvakt testet nekades skrivning till katalogen /etc, som hade typen `etc_t`.

---

### 2026-12-02

## Fråga

Vad är bra flaggor för att läsa auditloggen med ausearch?

## Svar

`ausearch` används för att söka i auditloggar. De här flaggorna är bra att känna till:

| Flagga | Vad den gör |
| --- | --- |
| `-if FIL` | Läser en särskild loggfil istället för systemets vanliga auditloggar. |
| `-m avc` | Söker efter SELinux överträdelser av typen AVC. |
| `-i` | Gör värden mer läsbara och avkodar bland annat kommandoraden i PROCTITLE. |
| `-a NUMMER` | Väljer händelser med ett visst audit serienummer. |
| `-c zonvakt` | Filtrerar på processnamnet zonvakt, alltså fältet comm. |
| `-ts recent` | Söker från tio minuter tillbaka. |
| `-f /sökväg` | Söker efter händelser som berör den angivna sökvägen. Det är inte samma sak som att välja en indatafil. |

Läs SELinux överträdelser i en hämtad fil:

```bash
ausearch -if ~/ctf/U7.4-audit.log -m avc -i
```

Visa posterna för ett visst händelsenummer:

```bash
ausearch -if ~/ctf/U7.4-audit.log -a 1234 -i
```

Då kan du läsa AVC, SYSCALL och PROCTITLE tillsammans. Numret 1234 är ett exempel. Kontrollera att både tidsstämpeln och serienumret matchar, eftersom samma serienummer kan återanvändas efter en omstart.

Sök efter nya SELinux överträdelser för zonvakt på din egen server:

```bash
sudo ausearch -m avc -c zonvakt -ts recent -i
```

På den egna servern behövs normalt sudo för systemets auditloggar. För den hämtade filen på jump behövs det inte.

---

### 2026-12-02

## Fråga

Hjälp mig göra ett skript som kollar om min tjänst zonvakt kör i egen domän utan permissive undantag, webbkatalogen har rätt SELinux märkning, SELinux har enforcing nu och som i omstart.

## Svar

Du kan göra ett Bash skript som läser av inställningarna utan att ändra dem. Det skriver GÄLLER eller GÄLLER INTE för varje kontroll. Om någon kontroll misslyckas avslutas det med felkod 1, annars 0.

Spara detta i `/usr/local/bin/verifiera-hardning`:

```bash
#!/bin/bash

fel=0

rapport() {
    if [ "$1" -eq 0 ]; then
        echo "GÄLLER $2"
    else
        echo "GÄLLER INTE $2"
        fel=1
    fi
}

# SELinux nu och efter omstart.
if [ "$(getenforce)" = "Enforcing" ] &&
   grep -Eq '^[[:space:]]*SELINUX=enforcing[[:space:]]*$' /etc/selinux/config; then
    rapport 0 "SELinux enforcing nu och efter omstart"
else
    rapport 1 "SELinux enforcing nu och efter omstart"
fi

# Bestående regel och märkning på webbkatalogen och kvittot.
if semanage fcontext -l -C |
   grep -F '/srv/zonwebb(/.*)?' |
   grep -q 'httpd_sys_content_t' &&
   [ -d /srv/zonwebb ] &&
   [ -f /srv/zonwebb/kvitto.txt ] &&
   matchpathcon -V /srv/zonwebb /srv/zonwebb/kvitto.txt >/dev/null 2>&1; then
    rapport 0 "Webbkatalogen har bestående regel och rätt SELinux märkning"
else
    rapport 1 "Webbkatalogen har bestående regel och rätt SELinux märkning"
fi

# Laddad policy, aktiv tjänst och rätt processdomän.
moduler=$(semodule -l)
modulstatus=$?
permissiva=$(semanage permissive -l)
permissivstatus=$?

if [ "$modulstatus" -eq 0 ] &&
   [ "$permissivstatus" -eq 0 ] &&
   grep -Eq '^zonvakt([[:space:]]|$)' <<< "$moduler" &&
   ! grep -Eq '^[[:space:]]*zonvakt_t[[:space:]]*$' <<< "$permissiva" &&
   systemctl is-active --quiet zonvakt &&
   ps -eZ | grep -q ':zonvakt_t:'; then
    rapport 0 "Zonvakt kör i egen domän med laddad policy utan permissivt undantag"
else
    rapport 1 "Zonvakt kör i egen domän med laddad policy utan permissivt undantag"
fi

exit "$fel"
```

Kontrollerna fungerar så här:

- `getenforce` läser SELinux läget just nu. Raden i `/etc/selinux/config` visar det konfigurerade läget vid start. Ett omstartstest bekräftar att det faktiskt blir enforcing efter omstarten.
- `semanage fcontext -l -C` visar den lokala, bestående märkningsregeln. `matchpathcon -V` jämför märkningen på katalogen och kvittot med den förväntade märkningen.
- `semodule -l` kontrollerar att zonvakt modulen är laddad. `semanage permissive -l` används för att kontrollera att zonvakt_t inte har ett permissivt undantag.
- `systemctl is-active` kontrollerar att tjänsten är aktiv. `ps -eZ` visar processernas SELinux domäner, där skriptet letar efter zonvakt_t.
- `exit "$fel"` gör att ett annat program kan läsa om kontrollen gick bra eller inte, utan att behöva tolka texten.

Gör filen körbar och kör den med:

```bash
sudo chmod 755 /usr/local/bin/verifiera-hardning
sudo /usr/local/bin/verifiera-hardning
```

Starta sedan om servern och kör skriptet igen för att kontrollera att inställningarna finns kvar. Skriptet använder inte `setenforce` eller `restorecon`, eftersom det ska verifiera inställningarna och inte rätta till dem.



## Jag har använt AI för att rensa till mina loggar så att inget information som har kunnat vara känslig finns med i repot, som interna IP adresser, CTF lösningsdelar etc.