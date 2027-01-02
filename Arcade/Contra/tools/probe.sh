#!/bin/sh
# usage: tools/probe.sh main|sound    trial-decode undefined ROM of the saved program (read-only) -> runtime/probe_CPU.txt
ROOT=$(cd "$(dirname "$0")/.." && pwd); G=${GHIDRA_INSTALL_DIR:-/Users/knightofl/apps/ghidra_12.2_PUBLIC}
case $1 in main) B=main_fixed_8000;; sound) B=sound_8000;; esac; mkdir -p "$ROOT/runtime"; : > "$ROOT/runtime/none"
"$G/support/analyzeHeadless" "$ROOT/ghidra" contra -process $B.bin -noanalysis -readOnly -scriptPath "$ROOT/tools/ghidra_scripts" \
 -postScript ProbeCT.java "$ROOT/runtime/none" "$ROOT/analysis/map/$1.all" "$ROOT/runtime/probe_$1.txt" 2>&1 | grep -E "CT probe|ERROR|Exception"
