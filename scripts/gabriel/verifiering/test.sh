#!/usr/bin/env bash
# Verifiering av Admin-zon
# Läser testfall från CSV och jämför förväntat utfall
# med faktiskt utfall. Ändrar inte brandväggen.

fil="${1:-testfall.csv}"

if [[ ! -f "$fil" ]]; then
    echo "Testfallslistan saknas."
    exit 1
fi

mkdir -p resultat
stamp=$(date +%Y%m%d_%H%M%S)
csv="resultat/resultat_$stamp.csv"
log="resultat/fullkorning_$stamp.log"

echo "id,kalla,destination,port,protokoll,riktning,forvantat,faktiskt,status,tid_ms" > "$csv"

echo "Teststart: $(date -Is)" | tee "$log"
echo "Server: $(hostname)" | tee -a "$log"

tail -n +2 "$fil" | while IFS=, read -r id kalla dest port proto riktn forv _; do

    [[ -z "$id" ]] && continue

    # Kontrollera att testet körs från rätt källadress.
    if ! ip -4 -o addr show | awk '{print $4}' | cut -d/ -f1 | grep -Fxq "$kalla"; then
        utfall="ej_testat"
        status="ANNAN_KALLSERVER"
        ms=0
    else
        start=$(date +%s%N)

        # Genomför test beroende på protokoll.
        if [[ "$proto" == "tcp" ]]; then
            fel=$(LC_ALL=C timeout 3 bash -c 'exec 3<>/dev/tcp/"$1"/"$2"' _ "$dest" "$port" 2>&1)
            rc=$?

            if [[ "$rc" -eq 0 ]]; then
                utfall="oppen"
            elif [[ "$rc" -eq 124 ]]; then
                utfall="tyst"
            elif [[ "$fel" == *"Connection refused"* ]]; then
                utfall="avvisad"
            else
                utfall="fel"
            fi
                elif [[ "$proto" == "udp" && "$port" == "53" ]]; then
            svar=$(LC_ALL=C dig -b "$kalla" @"$dest" example.com A +notcp +ignore +time=3 +tries=1 2>&1)
            rc=$?

            if [[ "$rc" -eq 0 && "$svar" == *"status: NOERROR"* ]]; then
                utfall="oppen"
            elif [[ "$svar" == *"timed out"* ]]; then
                utfall="tyst"
            else
                utfall="fel"
            fi
        elif [[ "$proto" == "icmp" ]]; then
            ping -n -I "$kalla" -c 1 -W 3 "$dest" >/dev/null 2>&1
            rc=$?

            if [[ "$rc" -eq 0 ]]; then
                utfall="oppen"
            elif [[ "$rc" -eq 1 ]]; then
                utfall="inget_ping_svar"
            else
                utfall="fel"
            fi

        else
            utfall="ej_testat"
        fi

        ms=$(( ($(date +%s%N) - start) / 1000000 ))

        # Jämför förväntat och faktiskt utfall.
        if [[ "$utfall" == "$forv" ]]; then
            status="GODKAND"
        elif [[ "$utfall" == "ej_testat" ]]; then
            status="EJ_TESTAT"
        else
            status="AVVIKELSE"
        fi
    fi

    # Spara resultat.
    echo "$id,$kalla,$dest,$port,$proto,$riktn,$forv,$utfall,$status,$ms" >> "$csv"

    echo "$id | $riktn | $kalla -> $dest:$port | Forvantat: $forv | Faktiskt: $utfall | $status | $ms ms" | tee -a "$log"

done

echo "--- Sammanfattning ---" | tee -a "$log"

awk -F, 'NR>1 {antal[$9]++} END {
    for (status in antal)
        print status ": " antal[status]
}' "$csv" | tee -a "$log"

echo "Resultat: $csv"
echo "Fullkorning: $log"
