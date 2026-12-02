# Testprotokoll – elev-06 (10.40.5.17)
Datum: 2026-12-02

## Resultat

| id | förväntat | faktiskt |
|---|---|---|
| D5-till | oppen | oppen (20 ms) |
| D5-tls | oppen | oppen (11 ms) |
| F13-nek | tyst | tyst (3007 ms) |
| D5-nek | tyst | tyst (3009 ms) |
| F4-nek | tyst | tyst (3007 ms) |

## Loggrader för nekade fall

Dec 02 09:54:08 elev-06 kernel: ZON-UT-DROP IN= OUT=eth0 SRC=2.28.104.220 DST=93.184.216.34 LEN=60 TOS=0x00 PREC=0x00 TTL=64 ID=6902 DF PROTO=TCP SPT=42328 DPT=8080 WINDOW=64240 RES=0x00 SYN URGP=0

Dec 02 09:54:12 elev-06 kernel: ZON-UT-DROP IN= OUT=eth1 SRC=172.20.1.106 DST=172.20.1.58 LEN=60 TOS=0x00 PREC=0x00 TTL=64 ID=42016 DF PROTO=TCP SPT=37936 DPT=8080 WINDOW=64860 RES=0x00 SYN URGP=0

Dec 02 09:54:15 elev-06 kernel: ZON-UT-DROP IN= OUT=eth2 SRC=10.40.5.17 DST=10.40.5.5 LEN=60 TOS=0x00 PREC=0x00 TTL=64 ID=24264 DF PROTO=TCP SPT=38482 DPT=8080 WINDOW=64860 RES=0x00 SYN URGP=0

## Förklaring

- F13-nek: tcp/8080 till 93.184.216.34 – ingen regel släpper det, policy drop i chain ut.
- D5-nek: tcp/8080 till 172.20.1.58 – regeln D5 släpper bara port 514 och 6514, inte 8080.
- F4-nek: tcp/8080 till 10.40.5.5 – regeln F4 släpper bara port 514, inte 8080.   
