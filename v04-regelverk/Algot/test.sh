#!/bin/bash

echo "V04-test för 10.40.5.10"
echo

# F1 – Ping
if ping -c 1 -W 2 10.40.5.5 >/dev/null 2>&1; then
    echo "PASS F1: Ping fungerar"
else
    echo "FAIL F1: Ping fungerar inte"
fi

# D3 – DNS
if dig +time=2 +tries=1 @185.12.64.1 example.com >/dev/null 2>&1; then
    echo "PASS D3: DNS fungerar"
else
    echo "FAIL D3: DNS fungerar inte"
fi

# D5 – Loggserver
if nc -z -w 3 172.20.1.58 6514 >/dev/null 2>&1; then
    echo "PASS D5: Loggservern nås"
else
    echo "FAIL D5: Loggservern nås inte"
fi

# D7 – HTTPS
if nc -z -w 3 146.75.122.132 443 >/dev/null 2>&1; then
    echo "PASS D7: HTTPS fungerar"
else
    echo "FAIL D7: HTTPS fungerar inte"
fi

# F3 – SSH till CTF
if nc -z -w 3 10.40.5.10 22 >/dev/null 2>&1; then
    echo "PASS F3: SSH till CTF fungerar"
else
    echo "FAIL F3: SSH till CTF fungerar inte"
fi

# F11 – SSH till Jump ska blockeras
if nc -z -w 3 10.40.5.2 22 >/dev/null 2>&1; then
    echo "FAIL F11: SSH till Jump tillåts oväntat"
else
    echo "PASS F11: SSH till Jump blockeras"
fi

echo
echo "V04-test klart."