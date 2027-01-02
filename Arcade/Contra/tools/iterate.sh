#!/bin/sh
# repeat Ghidra -> flows until the instruction count is stable
cd "$(dirname "$0")/.."; last=; touch analysis/map/main.map
for i in 1 2 3 4 5 6 7 8 9 10; do
 N=60 tools/run_ghidra.sh main > runtime/iter.txt; python3 -I tools/flows.py > runtime/flows.txt || { cat runtime/flows.txt; exit 1; }
 n=$(grep -o 'instructions [0-9]*' runtime/iter.txt); echo "$n $(head -1 runtime/flows.txt)"; [ "$n" = "$last" ] && break; last=$n
done; grep -v 'Save succ' runtime/iter.txt | tail -40; tail -n +2 runtime/flows.txt; cat analysis/dump/main/bad.tsv
