#!/bin/sh
cd "$(dirname "$0")/.."; R=$PWD
cat runtime/log/*.cov | awk '$1=="D"&&$2=="main"{print ($3=="-"?"":"b"$3":")$4}' | sort -u > runtime/dread.txt
XDG_CONFIG_HOME=$R/ghidra/config $GHIDRA_INSTALL_DIR/support/analyzeHeadless $R/ghidra ddragon -process main_fixed_8000.bin -noanalysis -readOnly -scriptPath $R/tools/ghidra_scripts -postScript ProbeDD.java $R/runtime/dread.txt $R/analysis/map/main.all $R/runtime/probe.txt > runtime/probe.log 2>&1
grep -E 'Exception|DD probe' runtime/probe.log | head -5; wc -l < runtime/probe.txt
