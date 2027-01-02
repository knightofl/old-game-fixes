#!/bin/sh
cd /Users/knightofl/rea-work/contra/analysis/evidence/boss; export F_COV=1 AL=520
TG=w_boss_c1 F_V=1 F_HP=14 F_PAD=0 W=2 K_DSW="DSW2:60=00" ./f.sh 60 c1
TG=w_boss_c2 F_V=2 F_HP=28 F_PAD=1 ./f.sh 150 c2
TG=w_boss_c3 F_V=1 F_HP=14 F_PAD=0 K_TWO=1 K_POKE="*:108D=09" K_SEED=2 ./f.sh 60 c3
TG=w_boss_c4 F_V=2 F_HP=28 F_PAD=1 G=0 W=0 K_SEED=2 ./f.sh 190 c4
TG=w_boss_c5 F_V=0 F_HP=10 G=0 W=0 K_SEED=3 K_DSW="DSW2:18=08" ./f.sh 150 c5
