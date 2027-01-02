cd /Users/knightofl/rea-work/contra
t() { n=$1; s=$2; shift 2; while [ $(ps ax | grep -c "[m]ame .*reach.lua") -ge 7 ]; do sleep 3; done; env K_TAG=r4_$n "$@" tools/mame.sh reach.lua $s > runtime/log/r4_$n.txt 2>&1 & sleep 1; }
S=K_DSW=DSW3:04=00
t svcA 260 $S,DSW1:0F=00,DSW1:F0=00,DSW3:01=00,DSW3:08=00,DSW2:80=80 "R_BTN=SYSTEM:18:3000:6:0:500:99999,SYSTEM:8:24:6:12:9200:99999"
t svcB 260 $S,DSW1:F0=00 "R_BTN=SYSTEM:18:2400:6:0:500:99999"
t svcC 200 $S,DSW1:0F=00 "R_BTN=SYSTEM:18:900:6:0:500:99999,SYSTEM:8:20:6:12:4000:99999"
t coin2 90 K_PLAY=1 "R_BTN=SYSTEM:2:50:5:0:500:9999,SYSTEM:4:70:5:9:500:9999"
t coin2b 60 K_DSW=DSW1:F0=E0 "R_BTN=SYSTEM:2:50:5:0:1000:9999,SYSTEM:4:300:5:9:700:9999"
t coin2c 60 K_DSW=DSW1:0F=00 "R_BTN=SYSTEM:8:400:5:0:1000:9999,SYSTEM:4:300:5:9:700:9999"
t score 90 K_PLAY=1 K_STAGE=0 K_POKE=1200:107C=12 K_DSW=DSW2:80=80
for st in 0 6 1 3 4 5 2; do for sd in 31 32 33; do t p$st$sd 150 K_PLAY=1 K_KEEP=1 K_GOD=1 K_TWO=1 K_STAGE=$st K_SEED=$sd K_WEAK=$((sd%2)) "R_BTN=P1:5:90:14:0:700:99999,P1:20:90:4:3:700:99999,P2:5:130:20:0:700:99999,P2:20:65:4:0:700:99999"; done; done
wait
