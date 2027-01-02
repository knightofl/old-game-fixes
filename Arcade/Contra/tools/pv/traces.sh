cd /Users/knightofl/rea-work/contra; rm -f runtime/pv/*.trc; export PV_LIST=pv/list.txt PV_N=${PV_N:-8}
t() { n=$1; s=$2; shift 2; env K_TAG=$n ${=@} tools/mame.sh pvtrace.lua $s > runtime/log/pv_$n.txt 2>&1 & }
P="K_PLAY=1 K_KEEP=1 K_GOD=1 K_WEAK=1"
t idle 110; t s0 90 K_PLAY=1 K_KEEP=1 K_STAGE=0 K_WEAK=1; t s1 100 $P K_STAGE=1 K_WEAPON=2; t s2 60 $P K_STAGE=2 K_WEAPON=4; t s3 130 $P K_STAGE=3; t s4 100 K_PLAY=1 K_KEEP=1 K_WEAK=1 K_STAGE=4 K_SEED=3 K_WEAPON=A; wait
t s5 90 $P K_STAGE=5 K_WEAPON=4; t s6 170 $P K_STAGE=6 K_WEAPON=2 K_SEED=2; t two 100 K_PLAY=1 K_TWO=1 K_SEED=8 K_STAGE=6 K_WEAK=1; t die 80 K_PLAY=1 K_STAGE=0 K_SEED=4; t s7 100 K_PLAY=1 K_STAGE=7; t svc 40 K_SERVICE=1; wait
