#!/bin/sh
cd /Users/knightofl/rea-work/contra
export K_PLAY=1 K_STAGE=6 K_GOD=${G-1} K_KEEP=1 K_WEAK=1 K_WEAPON=${W-3} K_TAG=${TG-w_boss1}
T=$1; O=$2; shift 2; perl -e 'alarm ${AL-300}; exec @ARGV' tools/mame.sh ../../analysis/evidence/boss/fight.lua $T "$@" > analysis/evidence/boss/$O.txt 2>&1
