# Uppföljning – Granskning av testskriptet
Datum: 25 november 2026

Syfte
Jag använde AI för att gå tillbaka till testskriptet algot_ctf_tests.sh efter lärarens återkoppling. Läraren hade pekat ut att testerna var svåra att förklara och att vissa resultat inte stämde med vad testerna faktiskt kontrollerade.

Jag ville förstå bristerna och förbättra skriptet så att jag själv kan förklara hur det fungerar.

Svar
Vi gick igenom skriptet test för test och undersökte hur funktioner, returkoder och statusar användes.

Vi identifierade bland annat att T02 alltid gav MANUAL CHECK oavsett resultatet av pingtestet. Vi diskuterade också att ett misslyckat SSH-test inte automatiskt bevisar att brandväggen blockerar trafiken.

Vi upptäckte även att DNS-, HTTP- och HTTPS-testerna kontrollerade externa tjänster och därför inte bevisade att just våra specifika brandväggsregler fungerade.

Jag fick hjälp att arbeta fram en tydligare version som visar förväntat resultat, faktiskt resultat och status separat.

# Kritik och egen kontroll
Jag körde den nya versionen på servern och granskade resultatfilen. Den gav fyra PASS och tre MANUAL CHECK.

Jag behövde dock tänka på att ett PASS inte alltid betyder att brandväggsregeln är korrekt. Exempelvis visar ett lyckat HTTPS-test mot example.com att anslutningen fungerar, men inte att just F13-regeln är orsaken till att den fungerar.

Den nya versionen är tydligare än den gamla, men jag behöver fortfarande förbättra själva testningen utifrån lärarens instruktioner och studieguidens exempel med test.sh och testfall.csv.