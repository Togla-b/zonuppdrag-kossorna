# U1.3 – Lagerkartan

**Ansvarig:** Gabriel  
**Server:** elev-44  
**Verktyg:** Wireshark  
**Paketfångst:** U1.3-lagerkartan.pcap  
**Datum för fångsten:** 2026-10-07

## Protokollöversikt

Paketfångsten innehåller totalt 102 paket.

| Protokoll | Antal paket | Andel | TCP/IP-lager |
|---|---:|---:|---|
| Ethernet | 102 | 100 % | Nätverksåtkomst |
| IPv4 | 98 | 96,1 % | Internet |
| TCP | 70 | 68,6 % | Transport |
| UDP | 18 | 17,6 % | Transport |
| DNS | 20 | 19,6 % | Applikation |
| HTTP | 6 | 5,9 % | Applikation |
| ICMP | 10 | 9,8 % | Internet |
| ARP | 4 | 3,9 % | Nätverksåtkomst |

## Trafikbaslinje

| Protokoll | Funktion | Paketbevis | Bedömning |
|---|---|---|---|
| DNS | Namnuppslag | 5–22, 26 och 28 | Normal trafik |
| HTTP | Hämtning av webbinnehåll | 36, 38, 46, 48, 56, 58 | Normal trafik |
| ICMP | Kontroll av nåbarhet | 63–72 | Normal trafik |
| ARP | Koppla IP-adress till MAC-adress | 1–4 | Normal trafik |

## Observationer

### DNS

Jag använde filtret `dns` och hittade 20 paket.
Fångsten innehåller både DNS-frågor och svar.
Flera svar visar att domännamnet inte finns.

### HTTP

Jag använde filtret `http` och hittade tre GET-förfrågningar
och tre svar med statuskod 200 OK.

### ICMP

Jag använde filtret `icmp` och hittade fem pingförfrågningar
och fem svar. Samtliga förfrågningar besvarades.

### ARP

Jag använde filtret `arp` och hittade två ARP-frågor
och två svar. Trafiken används för adressupplösning.

## Slutsats

De undersökta flödena visar förväntad nätverkstrafik.
Paketfångsten kan användas som en baslinje för att jämföra
med framtida avvikelser.

Den korta fångsten representerar däremot inte all normal
trafik över en längre tidsperiod.
