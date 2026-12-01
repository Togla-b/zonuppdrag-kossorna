# Vecka 7 – Härdningslista

**Server:** elev-20
**Ansvarig:** Rasmus
**Zon:** DMZ

| Nr | Åtgärd | Motivering – varför just här | Förväntad effekt | Hur den verifierades | Skript? |
|---|---|---|---|---|---|
| 1 | SELinux i enforcing, även efter omstart | I permissive loggas överträdelser men stoppas inte, och `setenforce` försvinner vid omstart. Därför måste det stå i `/etc/selinux/config`. | Det som policyn inte tillåter blockeras och loggas, även om en angripare tar över en tjänst. | `getenforce` → Enforcing, `sestatus` → Mode from config file: enforcing | Ja |
| 2 | `/srv/zonwebb` märkt `httpd_sys_content_t` med `semanage fcontext` + `restorecon` | Utan rätt etikett får httpd inte läsa kvittot (403). `chcon` försvinner vid relabel, `semanage` sparar regeln. | httpd får läsa, men inte skriva, i `/srv/zonwebb`. Etiketten tål relabel. | `ls -Z` → httpd_sys_content_t, `curl` → 200 | Ja |
| 3 | zonvakt under egen tvingande policy (`zonvakt_t`) | Som `unconfined_service_t` kunde `overtrad` skriva i `/etc` trots enforcing. | zonvakt får bara göra sitt jobb. `overtrad` blockeras och loggas som AVC, lokalt och i Wazuh. | `ps -eZ` → zonvakt_t, `hej` → ok, `overtrad` → nekad, AVC `permissive=0` | Ja |
| 4 | Brandväggen släpper bara in ctf på tcp/80 och tcp/7520 (D7, D8) | Utan reglerna når ctf inte tjänsterna. Öppna portar för alla vore onödigt brett. | Bara ctf (172.20.1.10) når de två portarna. | `nft list ruleset \| grep -E 'D7\|D8'` | Nej |

## Kort sammanfattning

SELinux är enforcing, även efter omstart. Webbkatalogen har en etikett som tål relabel, och zonvakt kör i en egen domän som bara får göra sitt jobb. Brandväggen släpper bara in ctf, och `verifiera-hardning` kontrollerar rad 1–3.
