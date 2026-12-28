#!/bin/sh
# Re-apply analysis/map to the persistent Ghidra project, save it, and re-dump the listing.
# Auto-analysis stays off: it speculatively disassembles data tables. Code comes from analysis/map only.
set -e
ROOT=$(cd "$(dirname "$0")/.." && pwd)
G=${GHIDRA_INSTALL_DIR:-/Users/knightofl/apps/ghidra_12.2_PUBLIC}
"$G/support/analyzeHeadless" "$ROOT/analysis/ghidra" kicker -process maincpu_6000.bin -noanalysis \
  -scriptPath "$ROOT/tools/ghidra" \
  -preScript Apply.java "$ROOT/analysis/map" \
  -postScript ApplyNotes.java "$ROOT/analysis/notes" \
  -postScript Dump.java "$ROOT/analysis/dump" > "$ROOT/analysis/ghidra_run.log" 2>&1
grep -E 'OVERLAP|FAILED|NOTES |UNKNOWN DIR|ERROR|Exception|Save succeeded' "$ROOT/analysis/ghidra_run.log" | sed -E "s/^INFO  Apply[A-Za-z]*.java> //" | head -60
wc -l < "$ROOT/analysis/dump/insns.tsv"
