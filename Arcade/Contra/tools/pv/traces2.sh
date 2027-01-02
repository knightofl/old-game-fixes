cd /Users/knightofl/rea-work/contra; export PV_LIST=../tools/pv/list2.txt PV_N=8
t() { n=$1; s=$2; shift 2; while [ $(ps ax | grep -c "[m]ame .*pvtrace.lua") -ge 7 ]; do sleep 3; done; env K_TAG=x_$n "$@" tools/mame.sh pvtrace.lua $s > runtime/log/pv_x_$n.txt 2>&1 & sleep 1; }
G="K_PLAY=1 K_KEEP=1 K_GOD=1 K_WEAK=1"; S=K_DSW=DSW3:04=00
for st in 0 1 2 3 4 5 6; do t s${st}a 300 ${=G} K_STAGE=$st K_SEED=41; t s${st}b 200 K_PLAY=1 K_KEEP=1 K_GOD=1 K_STAGE=$st K_SEED=42; done
t over 160 K_PLAY=1 K_SEED=5 K_POKE=1200:107C=12; t over2 160 K_PLAY=1 K_TWO=1 K_SEED=6 K_POKE=1200:107C=12
t svcB 260 $S,DSW1:F0=00 "R_BTN=SYSTEM:18:2400:6:0:500:99999"
t svcA 260 $S,DSW3:01=00 "R_BTN=SYSTEM:18:3000:6:0:500:99999,SYSTEM:8:24:6:12:9200:99999"
t coin 90 K_DSW=DSW1:0F=00 "R_BTN=SYSTEM:8:400:5:0:1000:9999,SYSTEM:4:300:5:9:700:9999"
wait
