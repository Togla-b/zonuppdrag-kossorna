1. Demo: Trafik stoppas av brandväggen
Syfte: Visa att otillåten trafik stoppas av nftables och att händelsen loggas.

Förberedelser:
- Använd en teammedlems server som testmaskin.
- Kontrollera att den kan nå din server på gruppnätet.
- Din server har IP-adressen 10.40.5.10 på eth2.
- Kontrollera vilken IP-adress testmaskinen har.
- Välj en TCP-port som inte tillåts av brandväggen.
På din server:

Kontrollera brandväggsreglerna:
sudo nft list chain inet zon in


Öppna en separat terminal för att följa loggarna:
sudo journalctl -kf


På teammedlemmens server:

Gör ett kontrollerat anslutningsförsök mot din server på den valda porten:
nc -vz 10.40.5.10 PORT


Byt PORT mot den överenskomna porten.

Vad kunden ska se:
1. Anslutningsförsöket från testmaskinen.
2. Att anslutningen inte tillåts.
3. En loggrad med prefixet ZON-IN-DROP.
4. Den matchande regeln i nftables.
