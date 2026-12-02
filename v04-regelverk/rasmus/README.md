# Rasmus – Webbserver i DMZ (elev-20)

Brandväggen finns i `zon.nft`. Testerna finns i `testfall.csv`.

Båda kedjorna har **policy drop**. Bara flödena nedan är öppna. Svar på tillåtna anslutningar släpps igenom med `ct state established,related`. Trasiga paket (`ct state invalid`) slängs. Trafik inom servern (`lo`) är tillåten. Allt annat som nekas loggas med prefixet `ZON-IN-DROP` eller `ZON-UT-DROP`. Undantaget är F10 (se nedan).

## Flödestabell

**D = kursens flöden** (labbnätet 172.20.1.x). **F = teamets flöden** (från `v03-zonmodell/flodestabell.md`). Varje id står som kommentar på regeln i `zon.nft`.

| ID | Riktning | Från | Till | Port | Varför |
|---|---|---|---|---|---|
| D1 | in | jump 172.20.1.2 | elev-20 | TCP/22 | SSH för administration |
| D2 | in | ctf 172.20.1.10 | elev-20 | TCP/22 | Kontrollskriptet loggar in |
| D3 | ut | elev-20 | DNS 185.12.64.1–.2 | 53 TCP/UDP | Namnuppslag |
| D4 | ut | elev-20 | internet (eth0) | UDP/123 | Tidssynk (NTP) |
| D5 | ut | elev-20 | log 172.20.1.58 | TCP/514 | Syslog i klartext (vecka 4) |
| D5-TLS | ut | elev-20 | log 172.20.1.58 | TCP/6514 | Syslog över TLS (vecka 5) |
| D6 | ut | elev-20 | DHCP-server | UDP 68→67 | Förnya adressen |
| D7 | in | ctf 172.20.1.10 | elev-20 | TCP/80 | Webbkontroll i U7.2 |
| D8 | in | ctf 172.20.1.10 | elev-20 | TCP/7520 | zonvakt-kontroll i U7.3 |
| F1 | in/ut | teamnätet (eth2) | elev-20 | ICMP | Ping för felsökning |
| F3 | in | adminservern 10.40.5.2 | elev-20 | TCP/22 | SSH från teamets admin |
| F8 | in | internet (eth0) | elev-20 | TCP/80, 443 | Webbsidan |
| F10 | ut | elev-20 | adminservern 10.40.5.2 | nya anslutningar | **Neka.** En kapad webbserver ska inte kunna nå admin. |
| F13 | ut | elev-20 | internet (eth0) | TCP/80, 443 | Paketuppdateringar (dnf) |

## Vad regelverket släpper mer än tabellen

Det här är medvetna avvikelser. Jag skriver ut dem så att ingen tror att regelverket är snävare än det är.

- **F1 släpper all ICMP**, inte bara echo-request som teamets tabell säger. Det gäller in och ut på eth2. Skäl: felmeddelanden som "destination unreachable" behövs för felsökning. Risk: fler ICMP-typer än nödvändigt är öppna på teamnätet. Snävare variant: `icmp type echo-request`.
- **F8 släpper alla källor på internet** till 80 och 443. Det är meningen med en publik webbserver.
- **F13 och D4 går till alla adresser på internet.** Uppdateringsspeglar och NTP-servrar byter adress, så jag kan inte lista dem. Risk: en kapad server kan skicka data ut över 443. Det är den största kvarvarande luckan.

## F10 – vad regeln faktiskt gör

Regeln `ip daddr 10.40.5.2 drop` stoppar bara **nya** anslutningar från min server till adminservern. Regeln `ct state established,related accept` står först i kedjan. Därför går svaren på SSH från adminservern (F3) ut som vanligt. Det är rätt: admin ska kunna logga in på mig, men jag ska inte kunna öppna något mot admin.

Det F10 kastar loggas **inte**, eftersom regeln står före loggregeln. Vill man se försök mot admin i loggen behöver regeln ett `log prefix`.

## Flöden i teamets tabell som inte finns här

- **F5 (syslog till teamets server .5) är struken.** Martins elev-36 (.5) tar inte emot loggar. Jag skickar till kursens loggserver via D5-TLS i stället, som Gabriel och Martin.
- **F7 (övervakning från .33) är inte gjord.** Teamet har inte bestämt någon övervakningsport. Ping från .33 släpps in av F1.

## Tester

Utfallsord: **oppen** = anslutningen gick fram. **avvisad** = snabbt nej (RST eller ICMP-fel). **tyst** = inget svar före timeout.

Varje nekat test går mot en port där **en tjänst lyssnar** (eller som är en vanlig tjänst). Då bevisar `tyst` att det är filtret som stoppar, inte att inget lyssnar.

| Test | Regel | Var det körs | Väntat | Fick |
|---|---|---|---|---|
| T1 | D5-TLS, 6514 till log | elev-20 | oppen | oppen |
| T2 | D5, 514 till log | elev-20 | oppen | oppen |
| T3 | ingen regel, 80 till log | elev-20 | tyst | tyst |
| T4 | D3, DNS över TCP till Hetzner | elev-20 | oppen | oppen |
| T5 | ingen regel, DNS till 1.1.1.1 | elev-20 | tyst | tyst |
| T6 | F13, 443 till internet | elev-20 | oppen | oppen |
| T7 | ingen regel, SSH ut till internet | elev-20 | tyst | tyst |
| T8 | F10, SSH till adminservern | elev-20 | tyst | tyst |
| T9 | D1, SSH från jump | jump | oppen | oppen |
| T10 | D7, jump till port 80 | jump | tyst | tyst |

T1–T8 kördes med `./test.sh` på elev-20. T9–T10 kördes på jump med samma anslutningstest (`timeout 3 bash -c 'exec 3<>/dev/tcp/elev-20/PORT'`). De får inte köras från elev-20 mot sig själv, för då går trafiken via `lo` och släpps alltid.

T10 är det interna testet: httpd lyssnar på 80, ctf når den (D7), men jump nekas. Det visar mikrosegmentering på labbnätet.

**Testas för hand** (skriptet kan bara TCP):
- F1: `ping -c 2 10.40.5.5` ska svara. `ping -c 2 10.40.5.2` ska vara tyst (F10 står före F1). Med `tcpdump -nn -i eth2 icmp` syns att pingen till .2 aldrig lämnar servern.
- F8: `curl -I http://<publik adress>/` från din egen dator ska ge svar.

Kolumnen `faktiskt` fylls i från körningen av `test.sh`, inte för hand.
