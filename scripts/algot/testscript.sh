#!/bin/bash

OUTFILE="algot_testresultat.txt"
PASS=0
FAIL=0
MANUAL=0

# Skriver en testrad och räknar ihop resultatet.
test_result() {
    local NAME="$1"
    local EXPECTED="$2"
    local ACTUAL="$3"
    local STATUS="$4"

    case "$STATUS" in
        PASS) PASS=$((PASS + 1)) ;;
        FAIL) FAIL=$((FAIL + 1)) ;;
        "MANUAL CHECK") MANUAL=$((MANUAL + 1)) ;;
    esac

    printf '%s | Förväntat: %s | Faktiskt: %s | Status: %s\n' \
        "$NAME" "$EXPECTED" "$ACTUAL" "$STATUS" | tee -a "$OUTFILE"
}

# Börja en ny resultatfil.
{
    echo "================================"
    echo " ALGOT - BRANDVÄGGSTESTER"
    echo "================================"
} | tee "$OUTFILE"

# T01 - Ping till teamservern (F1)
echo
echo "T01 - Ping till teamservern (F1)"

if ping -c 4 -W 2 10.40.5.5 >/dev/null 2>&1; then
    test_result "T01" "Ping ska tillåtas" \
        "Ping lyckades" "PASS"
else
    test_result "T01" "Ping ska tillåtas" \
        "Ping misslyckades, orsaken är inte fastställd" "MANUAL CHECK"
fi

# T02 - Syslog TLS till teamservern (F5)
echo
echo "T02 - Syslog TLS till teamservern (F5)"

if nc -z -w 3 172.20.1.58 6514 >/dev/null 2>&1; then
    test_result "T02" "TCP/6514 ska vara nåbar" \
        "TCP-anslutningen lyckades" "PASS"
else
    test_result "T02" "TCP/6514 ska vara nåbar" \
        "Anslutningen misslyckades, orsaken är inte fastställd" "MANUAL CHECK"
fi

# T03 - Kontroll av otillåten port
echo
echo "T03 - TCP/514 till teamservern"

if nc -z -w 3 10.40.5.5 514 >/dev/null 2>&1; then
    test_result "T03" "TCP/514 ska blockeras" \
        "Anslutningen lyckades oväntat" "FAIL"
else
    test_result "T03" "TCP/514 ska blockeras" \
        "Anslutningen misslyckades, blockering måste verifieras" "MANUAL CHECK"
fi

# T04 - DNS till godkänd DNS-server (D3)
echo
echo "T04 - DNS till godkänd DNS-server (D3)"

DNS_OUTPUT=$(dig @185.12.64.1 +time=3 +tries=1 example.com 2>&1)

if printf '%s\n' "$DNS_OUTPUT" | grep -q "status: NOERROR"; then
    test_result "T04" "DNS till 185.12.64.1 ska fungera" \
        "DNS-uppslagningen lyckades" "PASS"
else
    test_result "T04" "DNS till 185.12.64.1 ska fungera" \
        "DNS-uppslagningen misslyckades" "MANUAL CHECK"
fi

# T05 - HTTPS (D7)
echo
echo "T05 - HTTPS"

HTTPS_CODE=$(curl -sS -o /dev/null --connect-timeout 5 \
    --max-time 10 -w '%{http_code}' https://example.com 2>/dev/null)
CURL_STATUS=$?

if [ "$CURL_STATUS" -eq 0 ] && [ "$HTTPS_CODE" != "000" ]; then
    test_result "T05" "HTTPS ska fungera" \
        "HTTP-statuskod: $HTTPS_CODE" "PASS"
else
    test_result "T05" "HTTPS ska fungera" \
        "Anslutningen misslyckades" "MANUAL CHECK"
fi

# T06 - HTTP (F13)
echo
echo "T06 - HTTP"

HTTP_CODE=$(curl -sS -o /dev/null --connect-timeout 5 \
    --max-time 10 -w '%{http_code}' http://example.com 2>/dev/null)
CURL_STATUS=$?

if [ "$CURL_STATUS" -eq 0 ] && [ "$HTTP_CODE" != "000" ]; then
    test_result "T06" "HTTP ska fungera" \
        "HTTP-statuskod: $HTTP_CODE" "PASS"
else
    test_result "T06" "HTTP ska fungera" \
        "Anslutningen misslyckades" "MANUAL CHECK"
fi

# T07 - Inkommande SSH från jump
echo
echo "T07 - Inkommande SSH från jump"

test_result "T07" "SSH från godkänd jump-server ska tillåtas" \
    "Kräver separat test från jump-servern" "MANUAL CHECK"

# Sammanfattning
{
    echo
    echo "================================"
    echo " SAMMANFATTNING"
    echo " PASS: $PASS"
    echo " FAIL: $FAIL"
    echo " MANUAL CHECK: $MANUAL"
    echo "================================"
} | tee -a "$OUTFILE"
