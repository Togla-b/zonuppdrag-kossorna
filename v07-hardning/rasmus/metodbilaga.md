# Vecka 7 – Metodbilaga

**Server:** elev-20
**Ansvarig:** Rasmus
**Kurs:** Vecka 7 – Härdning med Mandatory Access Control
**Grupp:** Kossorna

## 1. Underlag som matades in

Jag använde resultat från min egen labbserver som underlag. Inga hemligheter eller interna IP-adresser fanns med (se avsnitt 5).

### SELinux-status

Kommando: `sestatus`

```text
SELinux status:                 enabled
Loaded policy name:             targeted
Current mode:                   enforcing
Mode from config file:          enforcing
```

### Policymodul och domän

Kommando: `sudo semodule -l | grep zonvakt` och `ps -eZ | grep zonvakt`

```text
zonvakt
system_u:system_r:zonvakt_t:s0 ... zonvakt
```

### Test av policyn

Kommando: `echo hej | nc -w 2 127.0.0.1 7520` och `echo overtrad | nc -w 2 127.0.0.1 7520`

```text
zonvakt elev-20 ok
zonvakt elev-20 nekad: Permission denied
```

AVC i `ausearch`: `denied { write }` från `zonvakt_t` mot `etc_t`, `tclass=dir`, `permissive=0`. Samma händelse hittades i Wazuh.

### Webbkatalogens etikett

Kommando: `ls -Z /srv/zonwebb/kvitto.txt`

```text
unconfined_u:object_r:httpd_sys_content_t:s0 /srv/zonwebb/kvitto.txt
```

### Verifieringsskript

Kommando: `verifiera-hardning; echo "slutkod $?"`

```text
GÄLLER SELinux är enforcing
GÄLLER SELinux enforcing efter en omstart
GÄLLER kvitto.txt har httpd_sys_content_t
GÄLLER zonvakt kör i zonvakt_t
slutkod 0
```

## 2. Prompt

```text
Skriv ett första utkast till en härdningsrapport för min labbserver elev-20, vecka 7: Härdning med Mandatory Access Control.

Använd ENDAST följande verifierade underlag:
- sestatus: SELinux enabled, Current mode enforcing, Mode from config file enforcing, policy targeted.
- /etc/selinux/config innehåller SELINUX=enforcing.
- semodule -l: modulen zonvakt är installerad.
- ps -eZ: zonvakt kör som system_u:system_r:zonvakt_t:s0.
- Test: "hej" till tjänsten ger "ok". "overtrad" (försök att skriva i /etc) ger "nekad: Permission denied".
- AVC: denied { write } från zonvakt_t mot etc_t, tclass=dir, permissive=0. Händelsen syns lokalt och i Wazuh.
- ls -Z: /srv/zonwebb/kvitto.txt har httpd_sys_content_t, satt med semanage fcontext och restorecon.
- verifiera-hardning: fyra rader GÄLLER och slutkod 0. Skriptet testades före och efter omstart.

Beskriv varje härdningsåtgärd, dess säkerhetseffekt och hur den verifierades.
Numrera varje faktapåstående (Påstående 1, 2, 3 ...) så att jag kan granska dem ett och ett.
Skriv på enkel svenska. Skilj på vad kommandona bevisar och vad som behöver mer verifiering.
Hitta inte på tester eller resultat.
```

## 3. Råsvar

*AI:ns svar är oredigerat. Bara formateringen (rubriker, listor och tabell) är ändrad så att det går att läsa på GitHub. Orden är desamma.*

# Härdningsrapport: elev-20, vecka 7

**Tema:** Härdning med Mandatory Access Control (SELinux)
**Status:** Första utkast, inte granskat

Så läser du märkningen:

- [Bevis: källa] betyder att ett kommando eller test i underlaget visar detta direkt.
- [Tolkning] är en slutsats som bygger på bevisen men inte har testats för sig.

### 1. Sammanfattning

SELinux är aktiverat i enforcing-läge med policyn targeted. Tjänsten zonvakt kör i en egen domän genom en egen policymodul. Ett test visar att SELinux stoppar tjänsten när den försöker skriva i /etc. Händelsen loggas både lokalt och i Wazuh. En webbfil har fått rätt SELinux-etikett på ett sätt som håller över tid. Ett verifieringsskript godkände härdningen både före och efter omstart.

### 2. Åtgärd 1: SELinux i enforcing-läge

**Påståenden**

- **Påstående 1** [Bevis: sestatus]: SELinux är aktiverat.
- **Påstående 2** [Bevis: sestatus]: Det nuvarande läget är enforcing.
- **Påstående 3** [Bevis: sestatus]: Policyn som används är targeted.
- **Påstående 4** [Bevis: sestatus]: Läget i konfigurationsfilen är enforcing.
- **Påstående 5** [Bevis: /etc/selinux/config]: Filen innehåller raden SELINUX=enforcing.
- **Påstående 6** [Tolkning]: Eftersom konfigurationsfilen säger enforcing ska SELinux starta i enforcing även efter en omstart.

**Säkerhetseffekt**

- **Påstående 7** [Tolkning]: I enforcing-läge blockerar SELinux åtkomster som policyn inte tillåter. I permissive-läge loggas de bara.
- **Påstående 8** [Tolkning]: Med targeted-policyn är utvalda tjänster inlåsta i egna domäner, medan andra processer kan köra utan inlåsning (unconfined).

**Behöver mer verifiering**

- Spara utdata från sestatus direkt efter en omstart. Skriptet i åtgärd 6 kördes efter omstart, men underlaget säger inte om det kontrollerar just enforcing-läget.

### 3. Åtgärd 2: Egen policymodul för zonvakt

**Påståenden**

- **Påstående 9** [Bevis: semodule -l]: Policymodulen zonvakt är installerad.
- **Påstående 10** [Bevis: ps -eZ]: Processen zonvakt kör med kontexten system_u:system_r:zonvakt_t:s0.
- **Påstående 11** [Tolkning]: Tjänsten kör i en egen domän (zonvakt_t) och inte som unconfined.

**Säkerhetseffekt**

- **Påstående 12** [Tolkning]: Tjänsten får bara göra det som policyn för zonvakt_t tillåter. Om någon tar över tjänsten begränsar policyn vad den personen kan göra.

**Behöver mer verifiering**

- Vilka regler modulen innehåller. Underlaget visar att modulen finns, inte vad den tillåter. Bifoga gärna .te-filen.
- Att zonvakt_t inte är en permissive-domän: semanage permissive -l.
- Vilken etikett programfilen för zonvakt har (ls -Z på programfilen).

### 4. Åtgärd 3: Test av tillåten och nekad åtkomst

**Påståenden**

- **Påstående 13** [Bevis: test]: Meddelandet "hej" till tjänsten gav svaret "ok".
- **Påstående 14** [Tolkning]: Tjänsten fungerar normalt med SELinux i enforcing.
- **Påstående 15** [Bevis: test]: Meddelandet "overtrad", som försöker skriva i /etc, gav svaret "nekad: Permission denied".
- **Påstående 16** [Bevis: AVC-logg]: Loggen visar denied { write } från zonvakt_t mot etc_t med tclass=dir.
- **Påstående 17** [Bevis: AVC-logg]: Händelsen har permissive=0.
- **Påstående 18** [Tolkning]: permissive=0 betyder att skrivningen faktiskt stoppades och inte bara loggades.
- **Påstående 19** [Tolkning]: Det var SELinux som stoppade skrivförsöket i /etc.

**Säkerhetseffekt**

- **Påstående 20** [Tolkning]: Även om zonvakt försöker ändra systemets konfigurationskatalog /etc så stoppas det.

**Behöver mer verifiering**

- Koppla AVC-raden till just testet genom tid, pid och programnamn, till exempel med ausearch -m AVC -ts recent. "Permission denied" kan i sig också komma från vanliga filrättigheter.
- Vilken användare zonvakt kör som. Om den kör som root hade vanliga filrättigheter inte stoppat skrivningen, och då stärks påstående 19.
- Bara en förbjuden handling testades: att skriva i /etc. Andra förbjudna handlingar har inte testats.

### 5. Åtgärd 4: Loggning till Wazuh

**Påståenden**

- **Påstående 21** [Bevis: observation]: AVC-händelsen syns lokalt på servern.
- **Påstående 22** [Bevis: observation]: AVC-händelsen syns i Wazuh.

**Säkerhetseffekt**

- **Påstående 23** [Tolkning]: Nekade åtkomster samlas centralt. Där kan de upptäckas och sparas även om loggarna på servern ändras eller raderas.

**Behöver mer verifiering**

- Vilken lokal loggfil händelsen syns i. Underlaget anger ingen fil.
- Vilken Wazuh-regel och nivå händelsen fick, och om den ger ett larm.
- Bifoga en skärmbild eller loggrad som bevis.

### 6. Åtgärd 5: Filkontext för /srv/zonwebb/kvitto.txt

**Påståenden**

- **Påstående 24** [Bevis: ls -Z]: Filen /srv/zonwebb/kvitto.txt har typen httpd_sys_content_t.
- **Påstående 25** [Bevis: underlag]: Etiketten sattes med semanage fcontext och restorecon.
- **Påstående 26** [Tolkning]: Eftersom regeln lades in med semanage fcontext finns etiketten kvar när filsystemet märks om. Med chcon hade den försvunnit.

**Säkerhetseffekt**

- **Påstående 27** [Tolkning]: Webbserverprocesser i targeted-policyn får läsa filen. Webbservern får alltså rätt åtkomst utan att SELinux behöver stängas av eller göras mindre strikt.

**Behöver mer verifiering**

- Visa själva regeln: semanage fcontext -l | grep zonwebb.
- Att en webbserver faktiskt kan leverera filen, till exempel med curl. Det är inte testat.
- Att övriga filer i /srv/zonwebb har rätt etikett.

### 7. Åtgärd 6: Verifieringsskriptet verifiera-hardning

**Påståenden**

- **Påstående 28** [Bevis: skriptkörning]: Skriptet skrev ut fyra rader med GÄLLER.
- **Påstående 29** [Bevis: skriptkörning]: Skriptet avslutades med slutkod 0.
- **Påstående 30** [Bevis: underlag]: Skriptet kördes både före och efter omstart.
- **Påstående 31** [Tolkning]: Det som skriptet kontrollerar håller även efter omstart.

**Behöver mer verifiering**

- Underlaget säger inte vad de fyra kontrollerna är. Beskriv dem och bifoga skriptet.
- Kontrollera att skriptet kan visa ett fel, så att det inte alltid skriver GÄLLER. Kör det till exempel en gång med setenforce 0 och se att det då inte godkänner.

### 8. Översikt: vad är bevisat och vad är kvar?

| Område | Bevisat av kommando eller test | Behöver mer verifiering |
|---|---|---|
| SELinux-läge | Enforcing nu och i konfigurationen (P1–P5) | sestatus sparad efter omstart |
| Modulen zonvakt | Installerad, egen domän (P9–P10) | Regler i modulen, inte permissive |
| Nekad skrivning | Testet nekades, AVC med permissive=0 (P15–P17) | Koppla AVC till testet, användare, fler tester |
| Wazuh | Händelsen syns (P22) | Regel, nivå, larm |
| Filkontext | Rätt typ, satt med semanage (P24–P25) | semanage fcontext -l, test med webbserver |
| Skript | 4 × GÄLLER, slutkod 0, före och efter omstart (P28–P30) | Vad det kontrollerar, att det kan visa fel |

### 9. Inte testat (påstå inte detta i slutrapporten)

- Nätverksregler eller portar för zonvakt.
- Andra förbjudna handlingar än att skriva i /etc.
- Att webbservern faktiskt levererar kvitto.txt.
- Larm i Wazuh (underlaget visar bara att händelsen syns där).

## 4. Rättelselogg

Jag granskade AI-utkastets 31 påståenden mot min server. 27 stämde, 3 var ogrundade (12, 23, 31) och 1 var fel (30). AI:n gav också ett farligt råd: att testa skriptet med `setenforce 0`. Den fullständiga granskningen finns i `rattelselogg.md`.

| Påst. nr | Ändrat till | Varför |
|---|---|---|
| 12 | Policyn begränsar vad tjänsten får göra. Att den begränsar en angripare är en slutsats. | Ogrundat, inte testat |
| 23 | Att loggen finns kvar i Wazuh om den raderas lokalt är inte testat. | Ogrundat, inte testat |
| 27 | Webbservern levererar filen: `curl` gav 200. | AI:n skrev att det inte var testat |
| 30 | Ny omstart 24/11 gav 4 × GÄLLER, slutkod 0. | Fel (inaktuellt). Omstarten gjordes med tre kontroller. |
| Råd | Testa utan att sänka skyddet. | Farligt. SELinux ska aldrig i permissive för att testa. |

### Tidigare AI-fel under arbetet (U7.3)

**Problem:** Med zonvakt i enforcing gav båda testerna "Connection reset by peer".
**AI:ns förslag:** AI:n gissade att passwd/sssd-reglerna saknades.
**Vad som avgjorde:** `journalctl -u zonvakt` visade `PermissionError` vid `conn.sendall`.
**Rättelse:** Jag lade till `read write` i tcp_socket-regeln. Efter det gav `hej` ok och `overtrad` blev nekad.
**Lärdom:** Jag märkte att AI:n föreslog saker som inte fanns i studieguiden, och det fick mig att ifrågasätta förslaget. Det riktiga felet hittade jag i tjänstens egen logg med `journalctl`, inte i AI:ns gissning. Nästa gång läser jag loggen först innan jag ändrar något.

## 5. Utelämningslista

Följande matades medvetet inte in:

- Lösenord och privata SSH-nycklar.
- Tokens och andra hemligheter.
- CTF-flaggor och kvittots innehåll.
- Interna IP-adresser, eftersom de inte är publika.
- Policyfilen och nftables-regelverket. De behövs inte för att verifiera härdningen.

Servernamnet `elev-20`, SELinux-typer och sökvägar behölls, så att verifieringen går att förstå.
