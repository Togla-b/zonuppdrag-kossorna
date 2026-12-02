# AI-logg – Martin, elev-36
 
Kurs: ITSX26 Kurs 2, Infrastruktur och nätverksgrunder · Teamrepo: zonuppdrag-kossorna
 
Jag har använt AI (Claude) som en lärare: jag ber om ledtrådar och förklaringar, svarar själv först och kontrollerar svaren på min egen server. Loggen tar upp de tillfällen där AI-stödet påverkade arbetet mest. Inga fångster, lösenord eller nycklar har matats in.
 
## Loggen
 
Tiderna är svensk tid. För dagar som skrevs i efterhand står bara datumet.
 
## Vecka 1
 
### Tisdag 6 oktober 2026
 
Utkast skrivet av Claude (AI) utifrån dagens chatt.
 
**Vad jag frågade:** Hur jag skulle förklara min lösning på U1.5, den gömda servern.
 
**Vad AI:n svarade:** En tydligare formulering av min förklaring.
 
**Vad jag gjorde med svaret och hur jag kontrollerade det:** Lösningen var min egen: ARP-förfrågan för att hitta värden, kontroll av alla portar, kontroll av tjänsten och sedan curl. AI:n hjälpte bara till med formuleringen.
 
**Fel AI:n gjorde och hur jag upptäckte det:** Inga fel noterade.
 
### Onsdag 7 oktober 2026
 
Utkast skrivet av Claude (AI) utifrån dagens chatt.
 
**Vad jag frågade:** Om jag hade förstått rätt hur ett paket går mellan lager 2 och lager 3, och om mina parningar av privat nyckel, publik nyckel, ssh-agent och jump-server var rätt.
 
**Vad AI:n svarade:** Att jag hade förstått grundidén rätt och att alla fyra parningarna stämde. Att en kopierad privat nyckel är farlig för att någon annan kan logga in som jag, inte för att man blir utelåst, som jag först trodde.
 
**Vad jag gjorde med svaret och hur jag kontrollerade det:** Jag svarade själv först på alla frågor och använde AI:n för att kontrollera mina svar.
 
**Fel AI:n gjorde och hur jag upptäckte det:** Inga fel noterade.
 
## Vecka 2
 
### Måndag 12 oktober 2026
 
Utkast skrivet av Claude (AI) utifrån dagens chatt.
 
**Vad jag frågade:** Vad en hash faktiskt bevisar i bonusövningen Forensisk loggning.
 
**Vad AI:n svarade:** Att hashen bara visar att filen inte har ändrats, inte när eller av vem. Det är det loggfilerna ska visa.
 
**Vad jag gjorde med svaret och hur jag kontrollerade det:** Att loggfilerna saknades i en kamrats inlämning kom jag själv fram till, och AI:n bekräftade det. `sha256sum -c` gav FAILED eftersom Canvas hade döpt om filen, så jag räknade ut summan själv och jämförde för hand.
 
**Fel AI:n gjorde och hur jag upptäckte det:** Inga fel noterade.
 
### Fredag 16 oktober 2026
 
Utkast skrivet av Claude (AI) utifrån dagens chatt.
 
**Vad jag frågade:** Hjälp att sortera grupperna efter storlek och räkna fram en adressplan med VLSM.
 
**Vad AI:n svarade:** En tabell med prefix, nätadress, användbara adresser och broadcast.
 
**Vad jag gjorde med svaret och hur jag kontrollerade det:** Går inte att återskapa i efterhand.
 
**Fel AI:n gjorde och hur jag upptäckte det:** AI:n räknade först med en egen exempeladress i stället för uppgiftens startadress. Jag såg det och gav rätt startadress.
 
## Vecka 3
 
### Tisdag 20 oktober 2026
 
Utkast skrivet av Claude (AI) utifrån dagens chatt.
 
**Vad jag frågade:** Om mitt eget svar på en VLSM-uppgift var rätt, och vilka av fem påståenden som är implicit tillit.
 
**Vad AI:n svarade:** Att två av mina delar var rätt, men att en del var för liten och att en adress inte var en giltig nätadress. Att påstående 1 och 4 är tydligast implicit tillit.
 
**Vad jag gjorde med svaret och hur jag kontrollerade det:** Jag räknade själv först och använde AI:n för att hitta mina fel.
 
**Fel AI:n gjorde och hur jag upptäckte det:** Inga fel noterade.
 
### Onsdag 21 oktober 2026
 
Utkast skrivet av Claude (AI) utifrån dagens chatt.
 
**Vad jag frågade:** Vad flaggorna `-w` och `-E` gör i grep, och hur man läser den långa manualen för nft.
 
**Vad AI:n svarade:** Att `-w` bara matchar hela ord och att `-E` behövs för `|` och parenteser. Att man använder man-sidan som ett uppslagsverk och söker med `/`.
 
**Vad jag gjorde med svaret och hur jag kontrollerade det:** Jag skrev texterna till U3.3 och U3.4 själv och lät AI:n bara rätta stavning.
 
**Fel AI:n gjorde och hur jag upptäckte det:** Inga fel noterade.
 
## Vecka 4
 
### Onsdag 28 oktober 2026
 
Utkast skrivet av Claude (AI) utifrån dagens chatt.
 
**Vad jag frågade:** Om jag hade förstått U4.1 rätt. Jag bad om ledtrådar, inte raka svar. Och varför brandväggsloggen inte nådde loggservern i U4.2.
 
**Vad AI:n svarade:** Frågor att fundera på i stället för svar. För U4.2: att en parentes saknades i rsyslog-filen och att rsyslog inte hade startats om.
 
**Vad jag gjorde med svaret och hur jag kontrollerade det:** Jag startade om rsyslog, kontrollerade med `systemctl status rsyslog` att felraderna var borta och körde `kontrollera U4.2`.
 
**Fel AI:n gjorde och hur jag upptäckte det:** Inga fel noterade.
 
## Vecka 5
 
### Måndag 2 november 2026
 
Utkast skrivet av Claude (AI) utifrån dagens chatt.
 
**Vad jag frågade:** Vilken PRI local5.info har.
 
**Vad AI:n svarade:** 174 (21 × 8 + 6).
 
**Vad jag gjorde med svaret och hur jag kontrollerade det:** Jag räknade ut det själv först. AI:n bekräftade att det stämde.
 
**Fel AI:n gjorde och hur jag upptäckte det:** Inga fel noterade.
 
### Onsdag 4 november 2026
 
Utkast skrivet av Claude (AI) utifrån dagens chatt.
 
**Vad jag frågade:** Om jag hade förstått syslograden i Ö2 rätt: PRI, version, tidsstämpel, värdnamn, program och process-id.
 
**Vad AI:n svarade:** Att början var rätt, och vilka fält jag saknade.
 
**Vad jag gjorde med svaret och hur jag kontrollerade det:** Jag skrev förklaringen själv. Jag bestämde själv att bara nämna PRI-numret i Ö2, eftersom jag räknar ut det i Ö3.
 
**Fel AI:n gjorde och hur jag upptäckte det:** Inga fel noterade.
 
### Fredag 6 november 2026
 
Utkast skrivet av Claude (AI) utifrån dagens chatt.
 
**Vad jag frågade:** Hjälp att skriva verifieringsanteckningen och skyddsbeskrivningen för min loggkedja.
 
**Vad AI:n svarade:** Utkast som byggde på mina kommandon och utdata från servern.
 
**Vad jag gjorde med svaret och hur jag kontrollerade det:** Varje påstående har ett belägg från min server. Testerna VA1–VA4 körde jag själv och kontrollerade med `loggsök` på jump.
 
**Fel AI:n gjorde och hur jag upptäckte det:** Inga fel noterade.
 
## Vecka 6
 
### Vecka 6, dag oklar (cirka 11–13 november 2026)
 
Utkast skrivet av Claude (AI) utifrån dagens chatt.
 
**Vad jag frågade:** Vilket värde triggern i min monitor skulle ha, och varför loggposter från andra elever hamnade under min server.
 
**Vad AI:n svarade:** Att jag först skulle mäta bruset och sedan välja tröskel. Att posterna kanske kom via min server, om den fortfarande tog emot syslog på port 514.
 
**Vad jag gjorde med svaret och hur jag kontrollerade det:** Jag mätte bruset i Discover med samma filter som monitorn och framkallade en händelse för att se att larmet gick. AI:ns förklaring till posterna ifrågasatte jag, eftersom vi skickar allt över TLS. Jag kontrollerade med `grep imtcp /etc/rsyslog.conf` och `ss -tlnp` att servern inte tog emot något på 514, så förklaringen kunde strykas.
 
**Fel AI:n gjorde och hur jag upptäckte det:** AI:ns förklaring stämde inte. Jag visade det med två kommandon. När samtalet spårade ut bad jag AI:n hålla sig till zonöverträdelsen.
 
## Vecka 7
 
### Onsdag 18 november 2026
 
Utkast skrivet av Claude (AI) utifrån dagens chatt.
 
**Vad jag frågade:** Ett utkast till härdningsrapport utifrån min härdningslista och utdata från servern.
 
**Vad AI:n svarade:** Ett utkast med fem åtgärder. Prompten och råsvaret finns i metodbilagan.
 
**Vad jag gjorde med svaret och hur jag kontrollerade det:** Jag numrerade 20 påståenden och dömde vart och ett mot servern med ett kommando. Rättelserna finns i `rattelselogg.md`.
 
**Fel AI:n gjorde och hur jag upptäckte det:** Två påståenden var fel och två var ogrundade. Jag hittade dem när jag kontrollerade på servern.
 
### Vecka 7, dag oklar
 
Utkast skrivet av Claude (AI) utifrån dagens chatt.
 
**Vad jag frågade:** Varför zonvakt inte fungerade i U7.3, och mina svar på Ö3.
 
**Vad AI:n svarade:** AI:n letade efter felet i brandväggen och i bruset från SELinux. I Ö3 blandade den ihop `getenforce` och config-filen.
 
**Vad jag gjorde med svaret och hur jag kontrollerade det:** Felet i U7.3 löstes med en kollegas guide.
 
**Fel AI:n gjorde och hur jag upptäckte det:** AI:n letade på fel ställe i U7.3 och hade inte kollat lärarens tips som låg i projektet. I Ö3 såg jag själv att AI:n hade läst frågan fel.
 
## Vecka 8
 
### Måndag 23 november 2026
 
Utkast skrivet av Claude (AI) utifrån dagens chatt.
 
**Vad jag frågade:** Att uppdatera härdningsrapporten med den egna porttypen från U7.6.
 
**Vad AI:n svarade:** Ett nytt påstående, P21.
 
**Vad jag gjorde med svaret och hur jag kontrollerade det:** Jag kontrollerade P21 på servern med `sudo semanage port -l | grep zonvakt`.
 
**Fel AI:n gjorde och hur jag upptäckte det:** AI:n hade räknat fel i tre filer (15 i stället för 16 påståenden som stämmer). Det upptäcktes när jag bad den kontrollera filerna.
 
### Tisdag 24 november 2026
 
Utkast skrivet av Claude (AI) utifrån dagens chatt.
 
**Vad jag frågade:** Om min ordning av angreppsstegen i U8.2 var rätt, och hur man skiljer en felkonfiguration från en skanning i U8.4.
 
**Vad AI:n svarade:** Att jag skulle kontrollera om lateral rörelse fanns. För U8.4 trodde AI:n först på port 80 och sedan på UDP.
 
**Vad jag gjorde med svaret och hur jag kontrollerade det:** Jag kontrollerade med `tcp.port == 22` att det bara fanns SSH mellan två adresser och tog bort lateral rörelse. Rätt port i U8.4 hittade jag själv med Ändpunkter i Wireshark.
 
**Fel AI:n gjorde och hur jag upptäckte det:** Båda gissningarna i U8.4 var fel. Jag hittade rätt port själv. I Ö1–Ö3 skrev AI:n in saker från lösningsförslagen som jag inte hade sagt, och jag bad den bara skriva det jag sagt.
 
### Onsdag 25 november 2026
 
Utkast skrivet av Claude (AI) utifrån dagens chatt.
 
**Vad jag frågade:** Övningsuppgifterna Ö4–Ö10. Jag sa vad jag tänkte och fick ledande frågor tillbaka.
 
**Vad AI:n svarade:** Ledande frågor i stället för svar.
 
**Vad jag gjorde med svaret och hur jag kontrollerade det:** Jag svarade själv och jämförde med lösningsförslagen först när alla tio var klara.
 
**Fel AI:n gjorde och hur jag upptäckte det:** I Ö4 skrev AI:n att en människa inte gör samma sak var femte sekund. Jag rättade det, eftersom en skanning också kan vara automatisk.
 
### Måndag 30 november 2026
 
Utkast skrivet av Claude (AI) utifrån dagens chatt.
 
**Vad jag frågade:** Hur incidentrapporten för milstolpe 8 kunde struktureras utifrån mina värden från Wireshark och Wazuh. Vad dnf-kommandona i Peters tips gör, om D7 måste finnas med och varför F12 inte syns i molnbrandväggen.
 
**Vad AI:n svarade:** Ett utkast till rapporten med de rubriker Peters mall kräver. Att molnbrandväggen nekar inkommande trafik som standard, så F12 behöver ingen egen regel.
 
**Vad jag gjorde med svaret och hur jag kontrollerade det:** Värdena i rapporten tog jag ur min egen fångst och Wazuh. Jag läste i föreläsningen från vecka 4 att D7 är valfri och tog bort den helt, i både nftables och molnbrandväggen. Jag kontrollerade med `nft list ruleset` och `moln brandvägg regel lista`.
 
**Fel AI:n gjorde och hur jag upptäckte det:** AI:n föreslog `meta skuid` och `oifname` för D7. Jag såg att det inte fanns i kursen och bad AI:n följa studieguiden.
 
## Vecka 9
 
### Tisdag 1 december 2026
 
Utkast skrivet av Claude (AI) utifrån dagens chatt.
 
**Vad jag frågade:** Ledtrådar till övningsuppgifterna Ö1–Ö10 för vecka 9. Hur man smalnar av D7 enligt kursen, om D7 måste finnas med och varför molnbrandväggen nekar inkommande trafik utan någon regel. Hjälp att skriva min del av flödestabellen så att den stämmer med servern.
 
**Vad AI:n svarade:** Ledande frågor till Ö-uppgifterna och en omformulering av det jag sa. Peters metod från tipset inför U7.3: peka dnf på Rockys paketserver och släpp bara ut https dit. Ett utkast till min del av flödestabellen utifrån mitt regelverk och min molnbrandvägg.
 
**Vad jag gjorde med svaret och hur jag kontrollerade det:** Jag svarade själv på alla tio Ö-uppgifterna och jämförde med lösningsförslaget först när alla var klara. Jag smalnade av D7 till en adress i både nftables och molnbrandväggen och kontrollerade med `dnf repolist`, `sudo dnf makecache`, `sudo nft list ruleset` och `moln brandvägg regel lista`. Jag bytte F4 och F5 från port 514 till 6514 och bestämde själv att förklara i flödestabellen att ingen tjänst tar emot där ännu. Reglerna fanns redan på min server, och tabellen skulle bara visa dem i repot. Jag jämförde den rad för rad med servern.
 
**Fel AI:n gjorde och hur jag upptäckte det:**
- I Ö4 lade AI:n till hur händelserna fångas i labbmiljön. Jag såg att frågan bara gällde de fem slagen och hur länge loggarna sparas, och bad AI:n ta bort det.
- När jag ville ha F4 och F5 på 6514 började AI:n guida mig att bygga ett eget certifikat och ta emot loggar på riktigt. Jag stoppade det, eftersom jag bara ville visa hur det skulle se ut i verkligheten och förklara det i dokumentationen.
- AI:n hänvisade till en fil i repot som inte längre fanns efter ombyggnaden. Jag sa att den inte fanns och hittade flödestabellen själv i den nya mappen.
- AI:n slog ihop molnbrandväggen och nftables på samma rad i flödestabellen. Jag förklarade för AI:n att det är två olika brandväggar: molnbrandväggen ställer jag in från jump, och nftables ligger på min server. Jag förklarade också hur molnbrandväggen fungerar: utan in-regler nekas allt inkommande, och när man har skrivit en ut-regel nekas all annan utgående trafik. Sedan sa jag själv hur tabellen skulle byggas: två rader för molnbrandväggens ut-regler (D4 och D7) och därefter nftables in och ut. AI:n bekräftade.