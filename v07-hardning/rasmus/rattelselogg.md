# Vecka 7 – Rättelselogg

**Server:** elev-20
**Ansvarig:** Rasmus
**Underlag:** AI-utkastet i `metodbilaga.md` avsnitt 3, granskat mot servern.

Dom: **stämmer** = servern bekräftar · **fel** = servern motsäger · **ogrundat** = servern avgör inte saken.

| Påst. nr | Påstående (kort) | Dom | Kommando som avgjorde | Faktiskt utfall | Feltyp | Ändrat till |
|---|---|---|---|---|---|---|
| 1–6 | SELinux aktiverat, enforcing nu och efter omstart, policy targeted | stämmer | `sestatus`, `verifiera-hardning` efter omstart | enforcing, Mode from config file: enforcing | | |
| 7–8 | Enforcing blockerar, targeted låser in utvalda tjänster | stämmer | `overtrad`-testet, `ps -eZ` före egen policy | nekad, tidigare `unconfined_service_t` | | |
| 9–11 | Modulen zonvakt installerad, kör som `zonvakt_t`, inte permissive | stämmer | `semodule -l`, `ps -eZ`, `semanage permissive -l` | zonvakt, zonvakt_t, finns inte i permissive-listan | | |
| 12 | Policyn begränsar en angripare som tagit över tjänsten | ogrundat | – | En övertagning är inte testad | ogrundat | Policyn begränsar vad tjänsten får göra (`overtrad` nekas). Att den också begränsar en angripare är en slutsats. |
| 13–18, 20 | `hej` → ok, `overtrad` → nekad, AVC `denied { write }` på `etc_t`, `permissive=0` | stämmer | `nc` till port 7520, `ausearch -m avc -c zonvakt` | ok, nekad, AVC med permissive=0 | | |
| 19 | Det var SELinux som stoppade skrivningen | stämmer | `ps -eo user,label,comm \| grep zonvakt` | zonvakt kör som root, så filrättigheterna hade tillåtit det | | |
| 21–22 | AVC syns lokalt och i Wazuh | stämmer | `ausearch`, Discover `wazuh-archives-*` | händelsen hittad på båda ställena | | |
| 23 | Loggen finns kvar centralt även om den raderas lokalt | ogrundat | – | Inte testat | ogrundat | Händelsen skickas till Wazuh. Att den finns kvar om den lokala loggen raderas är inte testat. |
| 24–26 | `httpd_sys_content_t` satt med `semanage fcontext` + `restorecon`, tål relabel | stämmer | `ls -Z`, `semanage fcontext -l \| grep zonwebb` | etiketten och regeln finns | | |
| 27 | Webbservern får läsa filen | ogrundat | `curl -s -o /dev/null -w "%{http_code}\n" …/zon/kvitto.txt` | 200 | ogrundat | AI:n skrev att det inte var testat. Nu är det testat. |
| 28–29 | Skriptet ger fyra GÄLLER, slutkod 0 | stämmer | `verifiera-hardning; echo "slutkod $?"` | 4 × GÄLLER, slutkod 0 | | |
| 30 | Skriptet med fyra kontroller kördes efter omstart | **fel** | min arbetslogg | Omstarten gjordes med tre kontroller, den fjärde lades till efteråt | inaktuellt | Ny omstart 24/11 gav 4 × GÄLLER, slutkod 0. |
| 31 | Kontrollerna håller efter omstart | stämmer (efter ny omstart) | `systemctl reboot` + `verifiera-hardning` | 4 × GÄLLER, slutkod 0 | | |
| Råd | "Testa skriptet med `setenforce 0`" | **fel** | studieguiden | SELinux ska aldrig sättas i permissive för att testa | farligt råd | Testa utan att sänka skyddet. |

## Slutsats

27 påståenden stämde, ett var fel och tre var ogrundade. AI:n gav mig också ett farligt råd, `setenforce 0`. Det sätter SELinux i permissive, så att angrepp bara loggas och inte stoppas längre. Påståendet som var fel gällde skriptet: jag gjorde omstarten innan jag lade till den fjärde kontrollen, så AI:n trodde att alla fyra var testade efter omstart. Jag lärde mig att varje påstående måste kontrolleras mot servern, även när det låter rimligt.
