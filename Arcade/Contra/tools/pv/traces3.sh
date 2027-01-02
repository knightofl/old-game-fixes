cd /Users/knightofl/rea-work/contra; export PV_LIST=../tools/pv/list2.txt PV_N=8
t() { n=$1; s=$2; shift 2; while [ $(ps ax | grep -c "[m]ame .*pvtrace.lua") -ge 7 ]; do sleep 3; done; env K_TAG=y_$n "$@" tools/mame.sh pvtrace.lua $s > runtime/log/pv_y_$n.txt 2>&1 & sleep 1; }
for sd in 1 2 3 4 5; do t j$sd 260 K_PLAY=1 K_KEEP=1 K_GOD=1 K_STAGE=6 K_SEED=$sd K_WEAPON=2 K_ROMS=roms; done
for sd in 1 2; do t b$sd 260 K_PLAY=1 K_KEEP=1 K_WEAK=1 K_STAGE=1 K_SEED=$sd K_WEAPON=8A; t c$sd 260 K_PLAY=1 K_KEEP=1 K_WEAK=1 K_STAGE=4 K_SEED=$sd K_WEAPON=A; done
for sd in 1 2 3; do t n$sd 200 K_PLAY=1 K_TWO=1 K_SEED=$sd K_STAGE=6 K_POKE=1200:107C=12; done
t w 200 K_PLAY=1 K_KEEP=1 K_STAGE=0 K_SEED=3
wait
