#!/usr/bin/env bash
# Inizio sessione sulla VM: scarica CVW e la suite, installa la netlist.
# Uso: bash start.sh [percorso dello zip della netlist]
# Si puo' rilanciare: quello che c'e' gia' non viene riscaricato.
set -eu

TAG=tft_sbst-2026-27
BRANCH=${BRANCH:-test/1-regfile-sbst}
WORK=${WORK:-$HOME/tft}
ZIP_NAME=cvw-sbst_gate_base_2026-27.zip

# Lo username GitHub si ricava dall'indirizzo da cui e' stato clonato questo script.
here=$(cd "$(dirname "$0")" && pwd)
url=$(git -C "$here" remote get-url origin)
user=$(basename "$(dirname "$url")")

echo "== Cartella di lavoro: $WORK (utente GitHub: $user)"
df -h "$HOME"
mkdir -p "$WORK"
cd "$WORK"

[ -d cvw ] || git clone --depth 1 --branch "$TAG" https://github.com/cad-polito-it/cvw.git
cd cvw
if [ -d cvw-sbst ]; then
    git -C cvw-sbst pull --ff-only
else
    git clone --branch "$BRANCH" "https://github.com/$user/cvw-sbst.git"
fi
cd cvw-sbst
git config core.hooksPath scripts/hooks

echo "== Strumenti"
# Il GCC viene cercato dal flusso anche in queste due cartelle, oltre che nel PATH.
search=/opt/riscv-2023.10.18/bin:/opt/cvw_toolchain/bin:$PATH
for t in vlog vsim zoix fmsh fault_report riscv64-unknown-elf-gcc python3 make; do
    printf '%-26s %s\n' "$t" "$(PATH=$search command -v "$t" || echo 'NON TROVATO')"
done

echo "== Netlist"
zip=${1:-$(find "$HOME" -name "$ZIP_NAME" -print -quit 2>/dev/null || true)}
if [ -n "$zip" ] && [ -f "$zip" ]; then
    make install-gate CONFIG=base REF="$(realpath "$zip")"
else
    echo "$ZIP_NAME non trovato: scaricalo e rilancia  bash start.sh <zip>"
fi

echo "== Fatto. Ora:  cd $PWD"
