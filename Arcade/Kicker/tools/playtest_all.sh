#!/bin/sh
# all stages at loop 0 and loop 2 with a frozen copy of the current faithful build (pce/build_orig); summary in runtime/playtest.txt
cd "$(dirname "$0")/.."; rm -rf runtime/frozen; mkdir runtime/frozen; cp pce/build_orig/shaolin.pce pce/build_orig/shaolin.lbl runtime/frozen/; export K_BUILD=$PWD/runtime/frozen
: > runtime/playtest.txt
for l in ${LOOPS:-0 2}; do for s in 0 1 2 3 4; do K_SHOT=${K_SHOT:-1500} tools/playtest.sh $s $l $((s+l+3)) ${1:-6000} >> runtime/playtest.txt; rm -f runtime/play_s${s}l${l}*.bin; done; done
