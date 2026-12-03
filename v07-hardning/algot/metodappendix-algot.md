# Metodappendix – AI-användning

## Användning av AI

Jag har använt AI som stöd under arbetet med SELinux och hardening. AI har hjälpt mig att förstå kommandon, felsöka problem och få förslag på hur jag kan kontrollera att konfigurationen fungerar.

Jag har själv utfört kommandona på servern och kontrollerat resultaten innan jag har använt förslagen.

## Exempel på när AI hade fel

Under arbetet med zonvakt föreslog AI lösningar som inte fungerade direkt. Två exempel var felsökning av SELinux och en nftables-regel.

### Exempel 1 – SELinux och port 7513

**Prompt (sammanfattning):**

Hjälp mig att felsöka varför zonvakt inte fungerar som förväntat trots att tjänsten lyssnar på port 7513.

**AI:s råsvar (sammanfattat):**

AI föreslog att SELinux stoppade tjänsten från att binda porten och rekommenderade att lägga till följande regel:

```bash
corenet_tcp_bind_generic_node(zonvakt_t)
```

**Rättelse:**

Förslaget behövde kontrolleras mot SELinux-loggarna. Vi hittade ett AVC-meddelande med `node_bind` och port 7513. Det visade att problemet behövde felsökas utifrån den faktiska SELinux-händelsen, inte bara genom att lägga till en generell regel.

### Exempel 2 – nftables

**Prompt (sammanfattning):**

Hjälp mig att skapa en nftables-regel som tillåter trafik till zonvakt på port 7513.

**AI:s råsvar (sammanfattat):**

AI föreslog en regel med ett `comment` som gav syntaxfel när den kördes.

**Rättelse:**

Jag tog bort kommentaren och använde följande regel:

```bash
ip saddr 172.20.1.10 tcp dport 7513 accept
```

Därefter fungerade regeln.

## Slutsats

AI har fungerat som ett hjälpmedel och bollplank, men jag har inte litat blint på svaren. Jag har verifierat förslagen genom egna tester och kommandon.