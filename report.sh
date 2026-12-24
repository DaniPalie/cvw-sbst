#!/usr/bin/env bash
# Riassume i fault non rilevati (ND) e possibly detected (PD) dell'ultimo run di Z01X.
# Uso: bash report.sh [cartella del run]
set -eu
run=${1:-$(ls -td "$HOME"/tft/cvw/run/syn_polito_rv32e/zoix/2*/ | head -1)}
f="$run/cvw_coverage.sff"
echo "Run: $run"
for s in ND PD; do
    echo "== $s prime: numero, valore bloccato, tipo di cella e pin"
    grep " $s [01] {PORT" "$f" | sed -E \
        -e "s/^.* $s ([01]) \{PORT \"[^\"]*regf\.(.*)\"\}.*/SA\1 \2/" \
        -e 's/\\rf_reg\[[0-9]+\]\[[0-9]+\] */latch del bit/' \
        -e 's/\\regs\.rows\[[0-9]+\]\.cg */clock gate/' \
        -e 's/ U[0-9]+\./ porta./' | sort | uniq -c | sort -rn
done
echo "== ND nelle porte logiche, uno per uno"
grep ' ND [01] {PORT' "$f" | grep -v 'rf_reg' | sed -E 's/^.* ND ([01]) \{PORT "[^"]*regf\.(.*)"\}.*/SA\1 \2/' | paste -sd';' - | fold -w 150
