### Ogiltig och etablerad trafik

Regeln `ct state invalid` kontrollerar trafik som brandväggen bedömer som ogiltig. Sådan trafik loggas först och blockeras sedan med `drop`.

Regeln `ct state established,related accept` tillåter trafik som tillhör redan etablerade anslutningar eller är relaterad till en befintlig anslutning. Det gör att paket i en redan godkänd anslutning inte behöver kontrolleras mot alla regler igen.

### Loopback-trafik

Regeln `iifname "lo" accept` tillåter trafik som kommer via loopback-interfacet. Det används för intern kommunikation på samma dator och behöver därför inte blockeras av brandväggen.

### SSH och intern trafik

Reglerna tillåter inkommande trafik till SSH-port 22 från jump-servern (`172.20.1.2`) och CTF-servern (`172.20.1.10`). Den tredje regeln tillåter även trafik från CTF-servern till port 26735.

Genom att ange specifika käll-IP-adresser begränsas åtkomsten till dessa tjänster. Trafik från andra IP-adresser till dessa portar tillåts inte av dessa regler och blockeras av brandväggens standardpolicy.

### Blockering av förbjuden port 23978

Reglerna hanterar inkommande trafik till TCP-port 23978. Den första regeln loggar trafiken med prefixet `ZON-IN-REJECT`, med en begränsning på 10 paket per minut och en initial burst på 5 paket. Detta förhindrar att loggarna fylls med för många meddelanden.

Den andra regeln använder `reject with tcp reset`, vilket innebär att anslutningen aktivt avvisas genom att skicka tillbaka en TCP Reset. Trafiken tillåts alltså inte.

### Blockering av otillåten IP-adress

Reglerna hanterar trafik från IP-adressen `172.20.1.203` till TCP-port 26735. Den första regeln loggar sådan trafik med prefixet `ZON-IN-DROP`, med en begränsning på 10 paket per minut och en burst på 5 paket. Den andra regeln blockerar trafiken med `drop`.

Syftet är att förhindra att den angivna IP-adressen når tjänsten på port 26735 och samtidigt skapa loggar över blockeringsförsöken.

### SSH från administration

Regeln `iifname "eth2" ip saddr 10.40.5.2 tcp dport 22 accept` tillåter SSH-anslutningar på port 22 från IP-adressen `10.40.5.2`, men endast om trafiken kommer in via interfacet `eth2`. Detta begränsar SSH-åtkomsten till den angivna administrationsdatorn på rätt nätverksinterface.

### ICMP från teamnätverket

Regeln tillåter inkommande ICMP echo-request (ping) från hela subnätet `10.40.5.0/24` via interfacet `eth2`. Det gör att datorer inom teamets nätverk kan pinga servern för att kontrollera nätverksanslutningen.

### Loggning av övrig blockerad inkommande trafik

Den sista regeln loggar övrig inkommande trafik som inte matchat någon tidigare regel. Loggningen begränsas till 10 paket per minut med en burst på 5 paket för att undvika att loggarna fylls för snabbt. Eftersom kedjan har standardpolicy `drop` blockeras trafiken efter att den har loggats.

### Etablerad och intern utgående trafik

Regeln `ct state established,related accept` tillåter trafik som tillhör redan etablerade eller relaterade anslutningar. Det gör att paket i befintliga anslutningar inte behöver gå igenom alla regler igen.

Regeln `oifname "lo" accept` tillåter utgående trafik via loopback-interfacet. Det används för intern kommunikation på samma dator.

### DNS till godkända DNS-servrar

Reglerna tillåter utgående DNS-trafik till IP-adresserna `185.12.64.1` och `185.12.64.2` på port 53. Den första regeln tillåter UDP och den andra tillåter TCP. Genom att ange specifika destinationsadresser begränsas vilka DNS-servrar som får användas.

### D5 – Loggning till loggservern

Reglerna tillåter utgående TCP-trafik till loggservern `172.20.1.58` på port 514 och 6514. Port 514 används för vanlig syslogtrafik och port 6514 används för syslog över TLS, vilket innebär att loggarna skickas krypterat. Min aktiva rsyslog-konfiguration använder port 6514.

### D6 – DHCP

Regeln tillåter utgående DHCP-trafik från UDP-port 68 till UDP-port 67. Den används när servern kommunicerar med en DHCP-server för att få nätverksinställningar, exempelvis en IP-adress.

### D7 – HTTPS

Regeln tillåter utgående HTTPS-trafik på TCP-port 443. Den används bland annat för att servern ska kunna hämta uppdateringar via en krypterad anslutning.

### F5 – Loggning till teamets loggserver

Regeln tillåter utgående TCP-trafik via `eth2` till loggservern `10.40.5.5` på port 6514. Den används för att skicka loggar till teamets loggserver över TLS.

### F1 – Ping till teamets nätverk

Regeln tillåter utgående ping via `eth2` till alla adresser inom nätverket `10.40.5.0/24`. Det gör att servern kan skicka pingförfrågningar till andra servrar i teamets nätverk för att kontrollera om de går att nå.

### F13 – HTTP

Jag tog bort den breda HTTP-regeln på TCP-port 80 via eth0 eftersom den tillät utgående trafik till alla destinationsadresser. Rocky Linux paketkällor använder HTTPS och efter ändringen kunde jag köra `dnf check-update` och hämta information om tillgängliga uppdateringar. Det visar att HTTPS-regeln på port 443 fungerar för de paketkällor som kontrollerades.

### D4 – NTP

Jag begränsade NTP-regeln till IP-adressen `213.239.239.164` på UDP-port 123, eftersom det är adressen till tidsservern `ntp1.hetzner.de` som Chrony använder. Efter ändringen kontrollerade jag med `chronyc tracking` och såg att tidssynkroniseringen fortfarande fungerade.

### F11 – Blockering av nya anslutningar till Jump

Regeln blockerar nya utgående anslutningar från CTF-servern till Jump-servern (`10.40.5.2`) via interfacet `eth2`. Genom att använda ct state new blockeras nya anslutningsförsök, medan svarstrafik från redan etablerade anslutningar fortfarande tillåts. Regeln följer projektets krav på att CTF-servern inte ska kunna initiera anslutningar till Jump-servern.