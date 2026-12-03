# Härdningsrapport – Vecka 7

**Ansvarig:** Gabriel Trpkoski  
**Server:** elev-44  
**Zon:** Admin  
**Team:** Kossorna  
**Operativsystem:** Rocky Linux 9

## 1. Syfte

Syftet med härdningen är att minska risken för obehörig åtkomst
och begränsa vad tjänster och processer får göra på servern.

Admin-zonen behöver skyddas eftersom den används för
administration av andra system i nätverket.

## 2. Genomförda härdningsåtgärder

### Åtgärd 1 – SELinux i Enforcing

SELinux är aktiverat och körs i Enforcing-läge.
Det innebär att åtgärder som inte tillåts av policyn blockeras.

**Verifiering:**

- `getenforce` visade Enforcing.
- `sestatus` visade enforcing både för aktuellt läge
  och i konfigurationsfilen.

**Resultat:** Godkänt.

### Åtgärd 2 – Egen SELinux-policy för zonvakt

Jag skapade en egen SELinux-policy för tjänsten zonvakt.
Syftet är att begränsa tjänstens åtkomst till resurser
som den behöver för att fungera.

**Verifiering:**

- `sudo semodule -l | grep zonvakt` visade att modulen
  var installerad.
- `ps -eZ | grep zonvakt` visade att tjänsten körs
  i domänen zonvakt_t.
- Ett negativt test visade att en otillåten skrivning
  blockerades.

**Resultat:** Godkänt.

### Åtgärd 3 – SELinux-etikett för webbservern

Webbserverns katalog har fått SELinux-typen
`httpd_sys_content_t` för att kunna hanteras enligt
webbserverns säkerhetspolicy.

**Verifiering:**

- `ls -Zd /srv/zonwebb` visade den förväntade etiketten.

**Resultat:** Godkänt för kontrollen av etiketten.

Kontrollen av etiketten bevisar inte ensam att
webbservern kan leverera sidan.

## 3. Verifieringsskript

Jag skapade ett skript som kontrollerar att
härdningsåtgärderna fortfarande gäller.

Skriptet ändrar inga säkerhetsinställningar utan
läser endast av serverns tillstånd.

| Kontroll | Resultat |
|---|---|
| SELinux körs i Enforcing | GÄLLER |
| Zonvakt körs i zonvakt_t | GÄLLER |
| Webbkatalogen har rätt SELinux-etikett | GÄLLER |

Samtliga tre kontroller godkändes även efter omstart.
Skriptet avslutades med exitkod 0.

[Verifieringsskript](verifiera-hardning.sh)

## 4. Granskning av AI

Jag använde AI som stöd för att skapa ett utkast
till härdningsrapporten.

Jag granskade 12 påståenden mot resultaten från
min egen server. 11 påståenden bedömdes som
stämmande och ett som ogrundat.

Det ogrundade påståendet handlade om användningsområdet
för SELinux-typen httpd_sys_content_t. Mitt kommando
visade vilken etikett katalogen hade, men bevisade
inte vad etiketten var avsedd för.

Det lärde mig att skilja mellan vad ett kommando
faktiskt visar och vilka slutsatser AI drar.

## 5. Dokumentation

- [Härdningslista](hardningslista.md)
- [Granskningsprotokoll](granskningsprotokoll.md)
- [Metodbilaga](metodbilaga.md)
- [Verifieringsskript](verifiera-hardning.sh)
- [SELinux-policy](zonvakt.te)
- [Filkontexter](zonvakt.fc)

## 6. Slutsats

Jag har genomfört och verifierat tre härdningsåtgärder
på min server. SELinux begränsar processernas åtkomst
och minskar risken för att en komprometterad tjänst
kan orsaka ytterligare skada.

Verifieringsskriptet gör det möjligt att kontrollera
härdningen igen utan att ändra konfigurationen.
