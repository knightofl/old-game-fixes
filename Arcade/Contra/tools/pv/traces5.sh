cd /Users/knightofl/rea-work/contra; rm -f runtime/pv/v_*.trc; export PV_LIST=../tools/pv/list3.txt PV_N=10
t() { n=$1; s=$2; w=$3; shift 3; env K_PLAY=1 K_TAG=v_$n PV_WITH=$w ${=@} tools/mame.sh pvtrace.lua $s > runtime/log/pv_v_$n.txt 2>&1 & }
F=../tools/mame/force.lua; G="K_GOD=1 K_KEEP=1"
t f4 60 $F F_FOE=4 K_KEEP=1 K_STAGE=0; t h4 60 $F PV_LIST=../tools/pv/list4.txt F_FOE=4 F_HIT4=1 K_KEEP=1 K_STAGE=0; t f10 60 $F F_FOE=10 $G K_STAGE=0 K_SEED=3; t f5 30 $F F_FOE=5 $G K_STAGE=0; t f6 30 $F F_FOE=6 $G K_STAGE=0; t f9 30 $F F_FOE=9 $G K_STAGE=0; t fB 60 $F F_FOE=B $G K_STAGE=0; wait
t t11 100 $F F_ENEMY=10:11 $G K_STAGE=1 K_WEAK=1 K_WEAPON=2; t t1b 60 $F F_ENEMY=0:1B F_FLY=1 $G K_STAGE=0; t sw 90 $F F_SWING=1 F_FLY=1 $G K_STAGE=0; t fD 30 $F F_FOE=D $G K_STAGE=0; t svc 40 $F K_SERVICE=1 K_PLAY=0 F_SVC=4; wait
t ju1 205 $F F_JUMP=1 $G K_STAGE=6 K_WEAK=1; t ju2 230 $F F_JUMP=1 $G K_STAGE=6 K_SEED=5 K_WEAPON=3; t jf 205 $F F_JUMP=2 $G K_STAGE=6 K_WEAK=1; t ob1 150 $F F_OBJ=1 $G K_STAGE=1 K_SEED=3; t ob4 150 $F F_OBJ=1 $G K_STAGE=4 K_SEED=3 K_WEAPON=A; t ob4w 100 $F F_OBJ=1 K_KEEP=1 K_WEAK=1 K_STAGE=4 K_SEED=3 K_WEAPON=A; wait
