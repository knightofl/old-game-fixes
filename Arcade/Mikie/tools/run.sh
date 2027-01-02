#!/bin/sh
# usage: tools/run.sh main|sound        맵과 주석을 Ghidra DB에 적용하고 저장한 뒤 목록을 덤프한다.
#        tools/run.sh main|sound new    DB를 새로 만든다 (map 파일만으로 다시 만들어진다)
# 자동 분석은 데이터 표를 코드로 풀어 버리므로 쓰지 않는다. 코드 위치는 analysis/CPU/map 이 정한다.
set -e
ROOT=$(cd "$(dirname "$0")/.." && pwd)
G=${GHIDRA_INSTALL_DIR:-/Users/knightofl/apps/ghidra_12.2_PUBLIC}
C=$1
case $C in
  main) BIN=maincpu_6000.bin; LANG_ID=6809:BE:16:default; BASE=0x6000;;
  sound) BIN=audiocpu_0000.bin; LANG_ID=z80:LE:16:default; BASE=0x0000;;
  *) echo "main|sound"; exit 1;;
esac
P="$ROOT/analysis/ghidra"; S="$ROOT/tools/ghidra"; LOG="$ROOT/analysis/$C/ghidra_run.log"
if [ "$2" = new ]; then
  "$G/support/analyzeHeadless" "$P" mikie_$C -import "$ROOT/analysis/$C/$BIN" -overwrite -noanalysis \
    -loader BinaryLoader -loader-baseAddr $BASE -processor $LANG_ID \
    -scriptPath "$S" -postScript Setup.java $C > "$ROOT/analysis/$C/ghidra_import.log" 2>&1
fi
"$G/support/analyzeHeadless" "$P" mikie_$C -process $BIN -noanalysis -scriptPath "$S" \
  -preScript Apply.java "$ROOT/analysis/$C/map" \
  -postScript ApplyNotes.java "$ROOT/analysis/$C/notes" \
  -postScript Dump.java "$ROOT/analysis/$C/dump" > "$LOG" 2>&1
grep -E 'OVERLAP|BADPTR|FAILED|NOTES |UNKNOWN DIR|ERROR|Exception|Save succeeded' "$LOG" | sed -E "s/^INFO  Apply[A-Za-z]*.java> //" | head -60
wc -l "$ROOT/analysis/$C/dump/insns.tsv" "$ROOT/analysis/$C/dump/bad.tsv"
