# Demo 1 – Otillåten trafik stoppas

**Ansvarig:** Gabriel  
**Testdatum:** 2026-12-02

## 1. Förberedelse

Paketräknaren före anslutningsförsöket.
Räknaren visar 0 paket och 0 bytes.

![Räknare före test](demo1-bilder/01-counter-fore.png)

## 2. Otillåtet anslutningsförsök

En gruppmedlem försöker ansluta till Adminzonen
via TCP-port 8080.

- Förväntat resultat: Timeout.
- Faktiskt resultat: Timeout, exitkod 124.

![Anslutningsförsök](demo1-bilder/02-anslutningsforsok.png)

## 3. Regelverket – Default deny

- Policy drop.
- Endast uttryckligen tillåten trafik accepteras.
- TCP/8080 saknar en tillåtande regel för teamnätet.

![Regelverk](demo1-bilder/03-regelverk.png)

## 4. Loggövervakning

![Loggövervakning](demo1-bilder/04-loggovervakning.png)

Ingen ny loggrad registrerades och räknaren
förblev oförändrad.

Trafiken kan ha stoppats av avsändarens
utgående brandvägg.

## 5. Slutsats

| Kontroll | Resultat |
|---|---|
| Anslutning via TCP/8080 | Timeout |
| Exitkod | 124 |
| Default deny | Aktiv |
| Exakt blockeringspunkt | Ej verifierad |

Segmentering och default deny minskar
angreppsytan och risken för lateral förflyttning.