#!/bin/sh
# 구역 24곳에서 드문 경로를 섞어 캡처한다. 씨앗 SEEDS+1개씩. 사용법: fuzz_run.sh 출력폴더 초 루틴마다_최대
cd "$(dirname "$0")/.."
python3 -I tools/rare.py tools/phase2_cfg.py | sort -u > build/rare.txt
export CAP_RARE=$PWD/build/rare.txt CAP_MAX=$3 CAP_FUZZ=1 CAP_RND=C4C0 CAP_ADDR="0xC80B 0xC809 0xC821 0xC820 0xC860 0xC385"
rm -rf "$1"; mkdir -p "$1"
for r in $(seq 0 ${SEEDS:-2}); do for a in $(seq 0 23); do echo "$a $(((a+5+r)%7)) $r"; done; done | OUT=$1 S=$2 xargs -P 12 -L1 sh -c 'n=$(printf %02d $0)$2; CAP_SEED=$2 sh tools/capture.sh $0 $S 60 $1 $OUT/f$n >$OUT/log$n 2>&1'
