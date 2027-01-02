cd /Users/knightofl/rea-work/contra; export PV_LIST=../tools/pv/list2.txt PV_N=10
t() { n=$1; s=$2; shift 2; env K_PLAY=1 K_TAG=q_$n ${=@} tools/mame.sh pvtrace.lua $s > runtime/log/pv_q_$n.txt 2>&1 & }
t s6 205 K_STAGE=6 K_GOD=1 K_KEEP=1 K_WEAK=1; t s6h 230 K_STAGE=6 K_GOD=1 K_KEEP=1 K_SEED=5 K_WEAPON=3 K_DSW=DSW2:18=00 K_POKE=600:3FC0=0F
t s6b 200 K_STAGE=6 K_GOD=1 K_KEEP=1 K_WEAK=1 K_SEED=3 K_TWO=1
t a1 24 K_STAGE=1 K_TWO=1 K_GOD=1 K_KEEP=1 K_WEAPON=4 K_POKE=900:3B2D=1; t a4 24 K_STAGE=4 K_GOD=1 K_KEEP=1 K_WEAPON=14 K_POKE=900:3B2D=1; t a6 20 K_STAGE=6 K_KEEP=1 K_POKE=750:3B2D=1; t a3 160 K_STAGE=4 K_GOD=1 K_KEEP=1 K_SEED=6; wait
