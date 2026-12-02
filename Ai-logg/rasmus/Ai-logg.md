# AI-logg – Rasmus (Kossorna)

Regel jag följt: AI:ns svar är ett förslag. Inget går in i rapporten innan det är kontrollerat mot servern, studieguiden eller ett verktyg. Lösenord, nycklar, tokens och flaggor matas aldrig in.

## Användning vecka 1–8

| V | Vad jag frågade AI:n | Hur jag kontrollerade svaret |
|---|---|---|
| Alla | Planera veckan, förklara begrepp jag inte förstod, göra studiespel och flashcards från studieguiden | Jämförde förklaringen med studieguiden och källorna (RFC, NIST), och testade i labben när det gick |
| 2 | Kolla mina uträkningar av mask, prefix och VLSM (Ö1, r8, Ö8) | Räknade för hand först och jämförde med `ipcalc` |
| 4 | Hjälpa mig förstå kommentarerna i zon.nft | `nft -c -f` före laddning, `test.sh` på elev-20 och på jump |
| 7 | Felsöka zonvakt-policyn och skriva härdningsrapporten | `journalctl`, `ausearch -m AVC`, `ps -eZ`, `getenforce` |

#	Vad jag frågade	AI:s påstående (kort)	Hur jag kontrollerade	Dom	Min reflektion
1. 	Vad är SELinux, vilka kommandon visar läget?	getenforce = läget nu, raden i /etc/selinux/config = läget efter omstart, sestatus visar båda	Körde alla tre, alla sa enforcing. kontrollera U7.1 godkände	stämmer	
2. Varför 403?	SELinux (MAC) stoppar, inte filrättigheterna (DAC)	ls -l visade -rw-r--r--. ls -Z visade var_t. AVC: denied { getattr }, httpd_t → var_t, permissive=0	stämmer	
2. Varför semanage och inte chcon?	chcon försvinner vid relabel. semanage fcontext sparar regeln, restorecon tillämpar den	restorecon -Rv visade "var_t → httpd_sys_content_t". curl gav kvittot	stämmer	
4. Varningen AH00558?	Bara en varning (ServerName), inget fel	Samma utskrift sa "Syntax OK", reload utan fel	stämmer	


## När AI:n hade fel

**1. Zonvakt, U7.3 (vecka 7)**
- **Problem:** Med enforcing gav tjänsten "Connection reset by peer".
- **AI:n:** gissade att passwd/sssd-regler saknades.
- **Så upptäckte jag det:** förslaget fanns inte i studieguiden, så jag läste tjänstens logg. `journalctl -u zonvakt` visade `PermissionError` vid `conn.sendall`.
- **Rättelse:** lade till `read write` i tcp_socket-regeln. Efter det svarade `hej` med ok och `overtrad` blev nekad.

## Min reflektion

Jag har lärt mig att inte lita för mycket på AI, och jag har lärt mig att använda AI bättre. Jag har lärt mig att planera mina studier med AI och att låta den förklara begrepp. När AI:n föreslog något som inte fanns i studieguiden kollade jag loggen, och där syntes det riktiga felet. Nu kontrollerar jag alltid AI:ns svar mot servern eller källan innan jag använder det.