# Verifiering av central loggning
Loggning från servern skickas till den centrala loggservern 172.20.1.58 via TLS på TCP-port 6514.

Anslutningen till loggservern har testats och fungerar. Vi har även kontrollerat att logghändelser från servern kommer fram och visas i Wazuh.

![wazuh](image.png)
Bild på wazuh med loggar från Elev-13 (Jag)