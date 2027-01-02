#!/bin/sh
# 문·석상·관문 앞에서 시작해 캡처한다. 사용법: fuzz_doors.sh 출력폴더 초 루틴마다_최대
cd "$(dirname "$0")/.."
python3 -I tools/rare.py tools/phase2_cfg.py | sort -u > build/rare.txt
export CAP_RARE=$PWD/build/rare.txt CAP_MAX=$3 CAP_FUZZ=1 CAP_RND=C4C0 CAP_ADDR="0xC80B 0xC809 0xC821 0xC820 0xC860 0xC385"
rm -rf "$1"; mkdir -p "$1"
# 구역 위치 (뱅크 9 배치 목록에서 종류 1~5, 8, 10h인 항목 두 행 앞)
printf '%s\n' "0 158" "1 98" "1 130" "1 1" "2 1" "3 114" "4 1" "5 94" "5 170" "5 115" "6 82" "7 154" "8 114" "8 123" "9 146" "10 75" \
  "11 34" "11 182" "12 62" "13 166" "14 142" "14 149" "15 64" "15 106" "16 158" "17 2" "17 84" "18 36" "19 36" "20 36" "21 36" "22 36" "23 36" "6 60" "3 60" |
OUT=$1 S=$2 xargs -P 12 -L1 sh -c 'n=$(printf %02d_%03d $0 $1); CAP_SEED=$1 CAP_POS=$1 sh tools/capture.sh $0 $S 60 3 $OUT/d$n >$OUT/log$n 2>&1'
