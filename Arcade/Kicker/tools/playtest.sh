#!/bin/sh
# usage: tools/playtest.sh STAGE LOOP SEED [FRAMES] - same input on both machines, then RAM comparison
cd "$(dirname "$0")/.."; export K_ROOT=$PWD K_STAGE=$1 K_LOOP=$2 K_SEED=$3 K_MAX=${4:-6000} K_TAG=s$1l$2r$3
rm -f runtime/play_${K_TAG}*; tools/mame.sh ${K_LUA:-play.lua} 400 >/dev/null 2>&1; tools/mame_pce.sh ${K_LUA:-play.lua} 400 2>&1 | grep -E "GUARD|LOST|over|ERROR" | sort | uniq -c | head; python3 -I tools/playdiff.py $K_TAG
