#!/bin/sh
cd /Users/knightofl/rea-work/contra
r(){ t=$1; s=$2; shift 2; env K_TAG=w_player_$t K_PLAY=1 "$@" tools/mame.sh cov.lua $s > analysis/evidence/player/cov_$t.txt 2>&1; }
r b1 14 K_STAGE=0 K_POKE=600:1232=80,660:121A=2,700:121A=1,740:121A=0
# stage 2 won with the player on the right; two players forced for the second half
r b2 18 K_STAGE=2 K_GOD=1 K_POKE=700:1204=30,701:3B2D=1
r b3 16 K_STAGE=5 K_TWO=1 K_GOD=1 K_KEEP=1 K_POKE=700:1015=3,701:3B2D=1
# player 1 out, player 2 goes on
r b4 18 K_STAGE=0 K_TWO=1 K_POKE=600:1081=1,602:1201=FF,602:120E=0
echo done
