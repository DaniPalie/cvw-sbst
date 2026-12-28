#!/usr/bin/env bash
# Registra le firme attese dei due test su tutte le configurazioni (make golden),
# controlla l'isolamento e raccoglie i file da caricare in ~/golden.
# Uso: bash golden.sh [configurazioni]     esempio: bash golden.sh c cnt
set -u
tests="regfile/twopass regfile/twopass_pair"
configs=${*:-a b base c cnt crypto f m pmp sv zbk}
out=$HOME/golden
logs=$HOME/golden_log
cd "$HOME/tft/cvw/cvw-sbst" || exit 1
mkdir -p "$logs"
bad=

for c in $configs; do
    log=$logs/$c.txt
    if make golden CONFIG="$c" TESTS="$tests" > "$log" 2>&1; then
        echo "$c: ok"
    else
        echo "$c: FALLITA (tutto l'output in $log)"
        bad="$bad $c"
    fi
    # Le righe dell'ultima tabella: firma, attesa, cicli, massimo, risultato
    grep '^regfile/' "$log" | tail -2
    if [ "${bad##* }" = "$c" ]; then
        grep -E 'Unexpected trap|did not complete|longer than|Whole program|[Ee]rror' "$log" | grep -v '^regfile/' | tail -6
    fi
done

for t in $tests; do
    mkdir -p "$out/${t#regfile/}"
    cp "tests/$t"/golden_*.inc "$out/${t#regfile/}/" 2>/dev/null
done

echo "== Isolamento su base"
if make isolation CONFIG=base TESTS="$tests" > "$logs/isolation.txt" 2>&1; then echo ok; else echo FALLITO; fi
grep '^regfile/' "$logs/isolation.txt"

echo "== Riassunto"
for t in $tests; do
    d=$out/${t#regfile/}
    echo "$t: $(ls "$d" | wc -l) file su 11, firme: $(grep -h define "$d"/*.inc 2>/dev/null | awk '{print $3}' | sort | uniq -c | xargs)"
done
echo "Configurazioni fallite:${bad:- nessuna}"
echo "File da caricare: $out"
