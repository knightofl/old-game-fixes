#!/bin/sh
# usage: tools/run_ghidra.sh main|sound|sub    rebuild the saved program from seeds + map, dump the listing
set -e
ROOT=$(cd "$(dirname "$0")/.." && pwd); C=$1
export XDG_CONFIG_HOME="$ROOT/ghidra/config"
case $C in main) B=main_fixed_8000 L=H6309 A=0x8000;; sound) B=sound_8000 L=6809 A=0x8000;; sub) B=sub_c000 L=HD63701 A=0xc000;; esac
python3 -I "$ROOT/tools/seeds.py" $C > "$ROOT/analysis/map/$C.seeds"
touch "$ROOT/analysis/map/$C.map"; cat "$ROOT/analysis/map/$C.map" "$ROOT"/analysis/map/$C.flo[w]* > "$ROOT/analysis/map/$C.all" 2>/dev/null || true
python3 -I "$ROOT/tools/ghidra_names.py" $C > "$ROOT/runtime/names_$C.tsv" 2>/dev/null || true
"$GHIDRA_INSTALL_DIR/support/analyzeHeadless" "$ROOT/ghidra" ddragon -import "$ROOT/regions/$B.bin" -overwrite -noanalysis \
 -loader BinaryLoader -loader-baseAddr $A -processor $L:BE:16:default -scriptPath "$ROOT/tools/ghidra_scripts" \
 -preScript SetupDD.java $C "$ROOT/regions" \
 -postScript DisasmDD.java "$ROOT/analysis/map/$C.seeds" "$ROOT/analysis/map/$C.all" "$ROOT/analysis/dump/$C" -postScript NamesDD.java "$ROOT/runtime/names_$C.tsv" > "$ROOT/analysis/ghidra_$C.log" 2>&1 || true
grep -E 'DD (names|NAME|OV|FA|NO|UN|ins)|ERROR|Exception|Save succeeded' "$ROOT/analysis/ghidra_$C.log" | cut -c1-170 | head -${N:-40}
