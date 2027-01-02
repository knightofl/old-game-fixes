#!/bin/sh
# 잘 나오지 않는 객체 A 종류를 섞어 캡처한다. 사용법: fuzz_types.sh 출력폴더 초 루틴마다_최대
cd "$(dirname "$0")/.."
python3 -I tools/rare.py tools/phase2_cfg.py | sort -u > build/rare.txt
export CAP_RARE=$PWD/build/rare.txt CAP_MAX=$3 CAP_FUZZ=1 CAP_RND=C4C0 CAP_ADDR="0xC80B 0xC809 0xC821 0xC820 0xC860 0xC385" CAP_TYPES="1 5 5 15 15 22 26 48 48"
rm -rf "$1"; mkdir -p "$1"
for a in $(seq 0 17); do echo "$a $((a*37%180))"; done |
OUT=$1 S=$2 xargs -P 14 -L1 sh -c 'n=$(printf %02d $0); CAP_SEED=9$0 CAP_POS=$1 sh tools/capture.sh $0 $S 60 -1 $OUT/t$n >$OUT/log$n 2>&1'
