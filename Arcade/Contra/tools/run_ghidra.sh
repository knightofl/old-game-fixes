#!/bin/sh
# usage: tools/run_ghidra.sh main|sound    rebuild the saved program from seeds + map + notes, dump the listing
set -e
ROOT=$(cd "$(dirname "$0")/.." && pwd); C=$1
G=${GHIDRA_INSTALL_DIR:-/Users/knightofl/apps/ghidra_12.2_PUBLIC}
case $C in main) B=main_fixed_8000 L=H6309;; sound) B=sound_8000 L=6809;; esac
mkdir -p "$ROOT/runtime"; python3 -I "$ROOT/tools/seeds.py" $C > "$ROOT/analysis/map/$C.seeds"
touch "$ROOT/analysis/map/$C.map"; cat "$ROOT/analysis/map/$C.map" "$ROOT"/analysis/map/$C.flo[w]* > "$ROOT/analysis/map/$C.all" 2>/dev/null || true
python3 -I "$ROOT/tools/ghidra_names.py" $C > "$ROOT/runtime/names_$C.tsv" 2>/dev/null || : > "$ROOT/runtime/names_$C.tsv"
"$G/support/analyzeHeadless" "$ROOT/ghidra" contra -import "$ROOT/regions/$B.bin" -overwrite -noanalysis \
 -loader BinaryLoader -loader-baseAddr 0x8000 -processor $L:BE:16:default -scriptPath "$ROOT/tools/ghidra_scripts" \
 -preScript SetupCT.java $C "$ROOT/regions" \
 -postScript DisasmCT.java "$ROOT/analysis/map/$C.seeds" "$ROOT/analysis/map/$C.all" "$ROOT/analysis/dump/$C" -postScript NamesCT.java "$ROOT/runtime/names_$C.tsv" > "$ROOT/analysis/ghidra_$C.log" 2>&1 || true
grep -E 'CT (names|NAME|OV|FA|NO|UN|ins)|ERROR|Exception|Save succeeded' "$ROOT/analysis/ghidra_$C.log" | cut -c1-170 | head -${N:-40}
