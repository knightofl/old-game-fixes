# 조건을 바꿔 가며 길게 견준다. 사용법: sh pce/test/long.sh   결과는 runtime/log/L_*.txt
cd "$(dirname "$0")/../.." || exit 1; mkdir -p runtime/log; rm -rf runtime/longrom; mkdir -p runtime/longrom; cp pce/gen/${M_SET:-mikie}/mikie.pce pce/gen/${M_SET:-mikie}/mikie.lbl runtime/longrom; export PCE_BUILD=$PWD/runtime/longrom N=8; rm -f runtime/log/L_*.txt
j(){ t=$1; shift; env T=L$t "$@" sh pce/test/cmp.sh > runtime/log/L_$t.txt 2>&1 & while [ $(jobs -r | wc -l) -ge ${JOBS:-6} ]; do sleep 1; done; }
for l in 1 2 3 5; do for s in 0 1 2 3 4 5 6; do j r$s$l M_STAGE=$s M_LOOP=$l M_LEVEL=$((l*6)) M_SEED=$l$s M_EXIT=$((l%2)) M_N=6000; done; done
for s in 0 2 4 5 6; do j die$s M_STAGE=$s M_CHEAT=0 M_SEED=9$s M_N=9000; done
j end M_STAGE=6 M_END=1 M_SEED=4 M_N=6000; j end2 M_STAGE=6 M_END=1 M_SEED=5 M_LOOP=2 M_N=7000
for s in 0 3; do j two$s M_STAGE=$s M_TWO=1 M_CHEAT=0 M_SEED=8$s M_N=9000; done
for s in 1 3; do j f$s M_STAGE=$s M_FLOOR=2 M_SEED=3 M_EXIT=1 M_N=6000; done
j attr M_ATTRACT=1 M_N=12000
wait
