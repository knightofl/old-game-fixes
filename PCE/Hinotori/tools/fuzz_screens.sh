#!/bin/sh
# 창까지 섞은 무작위 조작 12판(각 30,000프레임)에서 멈춤을 찾는다. 사용법: fuzz_screens.sh 출력폴더
cd "$(dirname "$0")/.."; mkdir -p "$1"; export OUT=$(realpath "$1")
P=""; for a in $(seq 80 4 236); do P="$P$(printf '26%02x=1,' $a)"; done
for b in "1 2 3 4" "5 6 7 8" "9 10 11 12"; do for s in $b; do sh tools/fuzz_screens_one.sh $s "690:${P}2674=3,2678=6,2684=2,2645=C8" & done; wait; done
