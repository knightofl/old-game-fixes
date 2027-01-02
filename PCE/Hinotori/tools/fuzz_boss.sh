#!/bin/sh
# 보스 여섯과 무기 일곱을 짝지어 보스전을 캡처한다. 사용법: fuzz_boss.sh 출력폴더 초 루틴마다_최대
cd "$(dirname "$0")/.."
python3 -I tools/rare.py tools/phase2_cfg.py | sort -u > build/rare.txt
export CAP_RARE=$PWD/build/rare.txt CAP_MAX=$3 CAP_FUZZ=1 CAP_BOSS=1 CAP_RND=C4C0 CAP_ADDR="0xC80B 0xC809 0xC821 0xC820 0xC860 0xC385"
rm -rf "$1"; mkdir -p "$1"
for r in 0 1 2; do for a in 18 19 20 21 22 23; do for w in 0 1 2 3 4 5 6; do echo "$a $w $r"; done; done; done |
OUT=$1 S=$2 xargs -P 14 -L1 sh -c 'CAP_SEED=$2$1 CAP_POS=31 sh tools/capture.sh $0 $S 60 $1 $OUT/b$0_$1$2 >$OUT/log$0_$1$2 2>&1'
