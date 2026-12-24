#!/usr/bin/env bash
# Segue un fault a mano (docs/coverage.md): blocca un filo del register file nella
# simulazione gate-level e confronta le store con quelle del core sano.
# Uso: bash inject.sh <filo di regf> <0|1> [test]     esempio: bash inject.sh n88 0
set -u
net=$1; val=$2; t=${3:-regfile/twopass_pair}
cd "$HOME/tft/cvw/cvw-sbst" || exit 1
runs=../run/syn_polito_rv32e/questa/gate
last() { ls -td "$runs"/2*/ | head -1; }
work=$(mktemp -d)

echo "== Core sano"
make gate CONFIG=base TESTS="$t" > "$work/good.txt" 2>&1 || { tail -20 "$work/good.txt"; exit 1; }
good=$(last); cp "$good/stores.log" "$work/good_stores.log"
grep "^$t" "$work/good.txt"

echo "== Core con $net bloccato a $val"
echo "force -freeze {/cvw_tb/dut/ieu/dp/regf/$net} $val" > "$work/inject.do"
make gate CONFIG=base TESTS="$t" DO="$work/inject.do" > "$work/bad.txt" 2>&1
bad=$(last)
[ "$bad" != "$good" ] || { echo "La seconda simulazione non e' partita:"; tail -20 "$work/bad.txt"; exit 1; }
grep -i -E "^$t|Whole program|\*\* Error" "$work/bad.txt"

echo "== Store diverse (< sano, > guasto)"
if diff "$work/good_stores.log" "$bad/stores.log" > "$work/diff.txt"; then
    echo "nessuna: fault NON rilevato"
else
    echo "$(grep -c '^[<>]' "$work/diff.txt") righe diverse: fault RILEVATO. Le prime:"
    head -12 "$work/diff.txt"
fi
