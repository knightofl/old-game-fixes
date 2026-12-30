#!/bin/sh
# Recreate the Ghidra project from the ROM (import, bank 0 seeding, Phase 2 banks and tables).
# Replaces analysis/ghidra_project; manual edits made in the database are lost.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
ROM="$ROOT/Vigilante (Japan) (En).pce"
H="$ROOT/analysis/scripts/ghidra_headless.sh"
S="$ROOT/analysis/scripts/ghidra"
mkdir -p "$ROOT/analysis/ghidra_project" "$ROOT/analysis/work/bank0" "$ROOT/analysis/phase2"

"$H" "$ROOT/analysis/ghidra_project" vigilante -import "$ROM" -overwrite \
  -processor HuC6280:LE:16:default -loader BinaryLoader -loader-baseAddr 0xE000 \
  -loader-fileOffset 0 -loader-length 0x2000 -loader-blockName ROM_BANK00 -noanalysis \
  -scriptPath "$S" -postScript Bank0Triage.java "$ROOT/analysis/work/bank0" \
  > "$ROOT/analysis/work/import.log" 2>&1

"$H" "$ROOT/analysis/ghidra_project" vigilante -process -noanalysis \
  -scriptPath "$S" -postScript Phase2Banks.java "$ROM" "$ROOT/analysis/phase2" \
  > "$ROOT/analysis/phase2/ghidra_phase2.log" 2>&1

grep -hE 'TRIAGE\||P2\||ERROR|\.java:[0-9]+|Save succeeded' \
  "$ROOT/analysis/work/import.log" "$ROOT/analysis/phase2/ghidra_phase2.log"
