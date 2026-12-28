#!/bin/sh
# repeat Ghidra -> flows -> tables until the instruction count is stable
cd "$(dirname "$0")/.."; last=
for i in 1 2 3 4 5 6 7 8; do
 N=30 tools/run_ghidra.sh main > runtime/iter.txt; python3 -I tools/flows.py > runtime/flows.txt; python3 -I tools/tables.py main --write > runtime/tables.txt
 n=$(grep -o 'instructions [0-9]*' runtime/iter.txt); echo "$n $(tail -1 runtime/flows.txt)"; [ "$n" = "$last" ] && break; last=$n
done; grep -v 'Save succ' runtime/iter.txt | tail -20; cat analysis/dump/main/bad.tsv
