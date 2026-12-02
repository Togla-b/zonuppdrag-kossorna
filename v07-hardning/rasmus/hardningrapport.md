### Härdningsrapport – elev-20
Rasmus · Team kossorna · 2026-11-24

## Inledning

elev-20 är webbserver i DMZ. Den tar emot trafik utifrån och är därför den server som lättast kan angripas.

Rapporten beskriver fem härdningsåtgärder. För varje åtgärd anges motivering, effekt och hur effekten verifierades.

## Åtgärd 1 – SELinux i enforcing, nu och efter omstart

**Motivering.** Om en tjänst tas över och SELinux inte är enforcing finns inget som begränsar en process som kör som root.

**P1–P4.** SELinux är aktiverat med policyn targeted och kör i enforcing, både nu och i konfigurationsfilen.
*Dom: stämmer.* Belägg: `sestatus` → SELinux status: enabled, Loaded policy name: targeted, Current mode: enforcing, Mode from config file: enforcing.

**P5.** Konfigurationsfilen har `SELINUX=enforcing`.
*Dom: stämmer.* Belägg: `verifiera-hardning`, kontroll 1b → GÄLLER.

**P6.** Servern startar i enforcing efter omstart.
*Dom: stämmer.* Belägg: `verifiera-hardning` efter omstart 2026-11-24 → GÄLLER.

**P7.** Enforcing blockerar, permissive loggar bara.
*Dom: stämmer.* Belägg: `overtrad` nekades, och AVC-raden har `permissive=0`.

**P8.** Targeted låser in utvalda tjänster, andra kör unconfined.
*Dom: stämmer.* Belägg: `ps -eZ` → zonvakt körde som `unconfined_service_t` innan den fick egen policy.

## Åtgärd 2 – zonvakt under egen policy (zonvakt_t), inte permissiv

**Motivering.** zonvakt kör som root och tar emot anslutningar från nätet. Utan egen policy kan den göra allt som root får göra.

**P9.** Policymodulen zonvakt är installerad.
*Dom: stämmer.* Belägg: `sudo semodule -l | grep zonvakt` → `zonvakt`.

**P10.** zonvakt kör i den egna domänen zonvakt_t.
*Dom: stämmer.* Belägg: `ps -eZ | grep zonvakt` → `system_u:system_r:zonvakt_t:s0`.

**P11.** Domänen zonvakt_t är inte permissiv.
*Dom: stämmer.* Belägg: `sudo semanage permissive -l` → zonvakt_t finns inte med.

**P12 (rättad).** Policyn begränsar vad tjänsten får göra. Att den också begränsar en angripare som tagit över tjänsten är en slutsats.
*Dom: ogrundat i utkastets form, rättad.* Utkastet påstod att policyn begränsar en angripare, men en övertagning är inte testad. Belägg för den rättade formen: `overtrad` nekades.

## Åtgärd 3 – Test av tillåten och nekad åtkomst

**Motivering.** En policy är bara bra om tjänsten fortfarande fungerar och det förbjudna faktiskt stoppas.

**P13–P14.** Tjänsten fungerar i enforcing.
*Dom: stämmer.* Belägg: `echo hej | nc -w2 127.0.0.1 7520` → ok.

**P15.** Försök att skriva i /etc nekas.
*Dom: stämmer.* Belägg: `echo overtrad | nc -w2 127.0.0.1 7520` → nekad: Permission denied.

**P16–P18, P20.** Skrivningen stoppades och loggades som AVC.
*Dom: stämmer.* Belägg: `sudo ausearch -m avc -c zonvakt` → `denied { write }` från zonvakt_t mot etc_t, `permissive=0`.

**P19.** Det var SELinux som stoppade skrivningen.
*Dom: stämmer.* Belägg: `ps -eo user,label,comm | grep zonvakt` → zonvakt kör som root, så filrättigheterna hade tillåtit skrivningen.

## Åtgärd 4 – Loggning lokalt och i Wazuh

**Motivering.** En nekad handling måste synas centralt, annars upptäcker ingen ett försök.

**P21.** AVC-händelsen syns lokalt.
*Dom: stämmer.* Belägg: `sudo ausearch -m avc -c zonvakt`.

**P22.** AVC-händelsen syns i Wazuh.
*Dom: stämmer.* Belägg: Discover, `wazuh-archives-*`.

**P23 (rättad).** Händelsen skickas till Wazuh. Att den finns kvar centralt om den lokala loggen raderas är inte testat.
*Dom: ogrundat i utkastets form, rättad.* Utkastet påstod att loggen finns kvar, men det är inte testat.

## Åtgärd 5 – Bestående filkontext för /srv/zonwebb (httpd_sys_content_t)

**Motivering.** httpd ska bara läsa webbinnehåll. Utan en bestående regel slutar sidan fungera vid nästa relabel.

**P24.** kvitto.txt har typen httpd_sys_content_t.
*Dom: stämmer.* Belägg: `ls -Z /srv/zonwebb/kvitto.txt` → `httpd_sys_content_t`.

**P25–P26.** Etiketten är satt med `semanage fcontext` och `restorecon`, och tål relabel.
*Dom: stämmer.* Belägg: `sudo semanage fcontext -l | grep zonwebb` → regeln för `/srv/zonwebb(/.*)?`.

**P27 (rättad).** Webbservern får läsa filen.
*Dom: ogrundat i utkastet, nu testat.* Utkastet skrev att det inte var testat. Belägg: `curl -s -o /dev/null -w '%{http_code}\n' http://127.0.0.1/zon/kvitto.txt` → `200`.

## Sammanfattning – verifieringsskriptet

**P28–P29.** verifiera-hardning rapporterar GÄLLER på alla fyra kontroller och avslutas med slutkod 0.
*Dom: stämmer.* Belägg: `sudo verifiera-hardning; echo "slutkod $?"` → fyra rader GÄLLER, slutkod 0.

**P30 (rättad).** Skriptet med fyra kontroller kördes efter omstart.
*Dom: fel, rättad.* Omstarten i U7.5 gjordes när skriptet bara hade tre kontroller. Belägg för den rättade formen: ny omstart 2026-11-24 → fyra GÄLLER, slutkod 0.

**P31.** Kontrollerna håller efter omstart.
*Dom: stämmer.* Belägg: samma som P30.

**Borttaget råd.** AI:n föreslog att testa skriptet med `setenforce 0`. Det togs bort, eftersom SELinux aldrig ska sättas i permissive för att testa.

Av 31 påståenden i AI-utkastet stämde 27. Ett var fel (P30) och tre var ogrundade (P12, P23, P27). Alla fyra är rättade ovan.

**Inte testat:** andra förbjudna handlingar än att skriva i /etc, larm och regelnivå i Wazuh, och en verklig övertagning av zonvakt.
