# Vecka 1 – Nätverksgrunder och trafikanalys
Datum: 5–9 oktober 2026

Syfte
Jag använde AI för att förstå grunderna i nätverkskommunikation och hur man analyserar nätverkstrafik. Jag ville bland annat förstå TCP, UDP, DNS och hur olika anslutningar syns i Wireshark.

Svar
AI hjälpte mig att förstå hur TCP-anslutningar fungerar, bland annat genom TCP three-way handshake. Jag fick även hjälp att förstå skillnaden mellan TCP och UDP och vad olika nätverksfält och portar betyder.

Vi diskuterade också hur man kan använda Wireshark för att hitta avvikande trafik i en PCAP-fil.

Kritik och egen kontroll
Jag använde Wireshark för att själv undersöka paketen och jämföra det jag såg med AI:s förklaringar. Jag försökte förstå varför en anslutning kunde vara misstänkt i stället för att bara acceptera en färdig slutsats.

Jag lärde mig att en IP-adress eller en port i sig inte bevisar att något är skadligt. Man behöver titta på sammanhanget och trafiken runt omkring.

# Vecka 2 – IP-adressering, subnät och routing
Datum: 12–16 oktober 2026

Syfte
Jag använde AI för att få hjälp med IP-adressering, subnetting och routing. Jag behövde framför allt förstå hur olika nätverksdelar hänger ihop och hur man kan kontrollera serverns nätverkskonfiguration.

Svar
AI förklarade hur nätmasker, nätverksadresser och broadcastadresser fungerar. Jag fick även hjälp att tolka kommandon som ip addr, ip route och ipcalc.

Vi arbetade även med adressplanering, bland annat nätverket 10.40.186.0/24, och diskuterade hur man kan dela upp ett nätverk i mindre delar.

Kritik och egen kontroll
Jag kontrollerade förslagen genom att använda ipcalc och jämföra dem med nätverksinformationen på min egen server.

Jag märkte att det är viktigt att skilja mellan en adress som tillhör ett nätverk och en adress som faktiskt är tilldelad ett nätverksinterface. Jag behövde därför kontrollera både IP-adresserna och routingtabellen innan jag drog slutsatser.

# Vecka 3 – Nätverkssegmentering och säkerhetsprinciper
Datum: 19–23 oktober 2026

Syfte
Jag använde AI för att förstå nätverkssegmentering, Zero Trust och Least Privilege. Jag ville förstå hur dessa principer kan användas för att begränsa åtkomst mellan olika delar av ett nätverk.

Svar
AI förklarade varför man inte ska lita automatiskt på trafik bara för att den kommer från ett internt nätverk. Vi diskuterade även hur segmentering och begränsade behörigheter kan minska risken om en enhet eller server blir komprometterad.

Jag fick hjälp att koppla teorin till hur nätverk och brandväggsregler kan byggas upp.

Kritik och egen kontroll
Jag försökte koppla förklaringarna till kursens nätverksmiljö och de olika flöden som skulle tillåtas eller blockeras.

Jag insåg att det inte räcker att känna till begreppen. Man behöver också kunna förklara varför en viss kommunikation behövs och varför annan trafik ska blockeras.

# Vecka 4 – Brandväggar, nftables och nätverkstester

Syfte
Jag använde AI mycket under arbetet med nftables och brandväggskonfigurationen. Jag behövde hjälp att förstå hur regler fungerar, hur kedjorna input och output används och varför vissa anslutningar fungerade eller blockerades.

Jag använde även AI som stöd när vi arbetade med testning av nätverksflöden och brandväggsregler.

Svar
AI hjälpte mig att förstå principen default drop och hur man bygger upp regler för att endast tillåta nödvändig trafik. Vi gick även igenom hur reglernas ordning påverkar resultatet och hur man kan använda kommandon som:

sudo nft list ruleset
sudo nft list chain inet zon in
sudo nft list chain inet zon ut
Vi diskuterade också skillnaden mellan att ändra ett aktivt regelverk och att ändra en konfigurationsfil som ska laddas vid omstart.

Kritik och egen kontroll
Jag kontrollerade reglerna på servern genom att läsa det aktiva regelverket och jämföra det med konfigurationsfilen. Jag upptäckte att det inte alltid räcker att en regel finns i filen eller att ett kommando har körts. Man måste kontrollera vad som faktiskt är aktivt.

Jag behövde också vara uppmärksam på att regler som läggs in direkt i minnet kan försvinna vid omstart om de inte finns i den permanenta konfigurationen.

Under arbetet med testskriptet upptäckte vi senare flera brister efter lärarens återkoppling. Jag använde AI för att förstå hur testresultaten räknades fram och varför vissa tester inte gav tillförlitliga slutsatser. Jag arbetade om skriptet, körde det igen och granskade resultatfilen.

# Vecka 5 – Central loggning, rsyslog och TLS
Datum: 2–6 november 2026

Syfte
Jag använde AI för att förstå hur central loggning fungerar och för att felsöka rsyslog mot kursens loggserver. Jag behövde hjälp med TLS, certifikat, nätverksanslutningar och hur loggar skickas vidare.

Svar
AI förklarade hur rsyslog kan skicka loggar krypterat med TLS och vad inställningar som StreamDriver, AuthMode och PermittedPeers betyder.

Vi arbetade även med loggservern log.sec.chas-lab.dev och port TCP/6514. AI hjälpte mig att förstå hur en CA-fil används för att kontrollera serverns certifikat.

Vi gick också igenom hur rsyslog kan använda en diskbaserad kö när loggservern inte är tillgänglig.

Utöver detta arbetade vi med auditd och hur kommandon som körs med root-behörighet kan registreras.

Kritik och egen kontroll
Jag kontrollerade konfigurationen med rsyslogd -N1 för att se om den var giltig. Jag testade även nätverksanslutningen med Netcat och undersökte brandväggsreglerna när anslutningen till loggservern inte fungerade.

För att kontrollera köhanteringen blockerade jag tillfälligt anslutningen till loggservern, startade om rsyslog och skapade en testlogg. När jag tog bort blockeringen kunde loggarna skickas vidare och kontrollen godkändes.

Jag märkte att AI:s förslag behövde kontrolleras mot den faktiska miljön. Ett kommando kan vara korrekt i sig men ändå inte fungera om exempelvis brandväggen blockerar anslutningen eller om fel certifikat används.

# Vecka 6 – Logganalys och Wazuh
Datum: 9–13 november 2026

Syfte
Jag använde AI som stöd när jag arbetade med logganalys och Wazuh. Jag ville förstå hur man hittar misstänkt aktivitet, filtrerar loggar och skiljer mellan vanliga händelser och säkerhetslarm.

Svar
AI hjälpte mig att resonera kring hur man kan söka efter upprepade misslyckade inloggningsförsök och identifiera IP-adresser som förekommer ofta i loggarna.

Vi diskuterade också skillnaden mellan en logghändelse och ett säkerhetslarm. En logghändelse registrerar något som har hänt, medan ett säkerhetslarm uppmärksammar en händelse som uppfyller vissa kriterier.

Jag fick även hjälp att förstå hur filtrering i Wazuh fungerar och varför man behöver välja rätt värd när man undersöker loggar.

Kritik och egen kontroll
Jag kontrollerade sökningarna i Wazuh och upptäckte att Data View wazuh-archives-* innehöll loggar från flera servrar, inte bara min egen.

Därför behövde jag filtrera på rätt värd, exempelvis elev-13, för att inte blanda ihop logghändelser från olika maskiner.

Jag använde även AI för att förstå resultat från logganalys, men kontrollerade själv vilka IP-adresser och händelser som faktiskt förekom i loggmaterialet.

# Vecka 7 – Zonvakt, SELinux och Linux-säkerhet
Datum: 16–20 november 2026

Syfte
Jag använde AI för att förstå SELinux och hur man kan begränsa en tjänsts behörigheter. Jag behövde även stöd med felsökning av Zonvakt och förståelsen för hur en tjänst körs med en säkerhetskontext.

Svar
AI förklarade skillnaden mellan DAC och MAC och hur SELinux kan användas för att begränsa vad en process får göra.

Vi gick igenom SELinux-läget, säkerhetskontexter och hur man kan undersöka en process med exempelvis:

getenforce
ps -eZ
ausearch
Vi diskuterade även policyfilerna för Zonvakt och hur en tjänst kan få begränsade rättigheter i stället för att köras med onödigt höga behörigheter.

Kritik och egen kontroll
Jag kontrollerade tjänstens status och säkerhetskontext på servern. Jag använde även SELinux-information och loggar för att förstå vad som faktiskt blockerades.

Jag lärde mig att man inte bör lösa ett SELinux-problem genom att bara stänga av skyddet. Det är bättre att undersöka vilken åtkomst som saknas och om den verkligen behövs.

# Vecka 8 – Incidentutredning och PCAP-analys
Datum: 23–27 november 2026

Syfte
Jag använde AI för att förstå hur man utreder en säkerhetsincident genom att analysera nätverkstrafik och loggar. Jag behövde stöd med att tolka PCAP-filer, identifiera möjliga angreppssteg och skapa en tidslinje över vad som hade hänt.

Svar
AI hjälpte mig att förstå hur man kan använda Wireshark för att undersöka nätverkstrafik och hitta avvikande beteenden.

Vi gick igenom bland annat SSH-trafik, DNS-förfrågningar och hur man kan använda filter för att hitta intressanta paket. Vi diskuterade även hur man kan koppla samman information från PCAP-filer med Wazuh-larm och placera olika händelser i rätt ordning enligt MITRE ATT&CK.

Jag fick även stöd med att sammanställa incidentrapporten och formulera möjliga förklaringar till vad som hade hänt.

Kritik och egen kontroll
Jag kontrollerade själv informationen i Wireshark och jämförde tidsstämplar, IP-adresser och paket med informationen från Wazuh.

Jag lärde mig att man måste skilja på vad man faktiskt kan bevisa och vad som bara är en möjlig förklaring. Exempelvis innebär en SSH-anslutning till en annan server inte automatiskt att en lateral förflyttning har skett.