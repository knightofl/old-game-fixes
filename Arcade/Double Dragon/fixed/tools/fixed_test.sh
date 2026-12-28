#!/bin/sh
# fixed_test.sh "name|SECONDS|K_... K_..." ... : same inputs on the corrected arcade set (build_fix) and the corrected port (fixed/pce/build); RAM of every pass and all sound commands compared
cd "$(dirname "$0")/.."; R=$PWD; export K_ROMS=../build_fix K_ROM=$R/fixed/pce/build/ddragon.pce K_LBL=$R/fixed/pce/build/ddragon.lbl
for j in "$@"; do n=${j%%|*}; e=${j#*|}; t=${e%%|*}; e=${e#*|}
 (env $e K_TAG=xa_$n tools/mame.sh ${SCRIPT:-cmdsync.lua} $t > runtime/log/xa_$n.txt 2>&1)& (env $e K_TAG=xp_$n tools/mame_pce.sh ${SCRIPT:-cmdsync.lua} $t > runtime/log/xp_$n.txt 2>&1)&
done; wait
for j in "$@"; do n=${j%%|*}; echo "== $j" | cut -c1-200; grep -h "passes\|HIT\|rror" runtime/log/xa_$n.txt runtime/log/xp_$n.txt; N=${N:-8} python3 -I tools/syncdiff.py xa_$n xp_$n; python3 -I tools/cmddiff.py xa_$n xp_$n | tail -3; [ -n "$KEEPBIN" ] || rm -f runtime/sync_xa_$n.bin runtime/sync_xp_$n.bin; done
