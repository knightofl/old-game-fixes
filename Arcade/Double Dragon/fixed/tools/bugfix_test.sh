#!/bin/sh
# play the ROM set of tools/bugfix.py (build_fix/ddragon) through all missions; prints passes, route and frames for each run
cd "$(dirname "$0")/.."; export K_ROMS=../build_fix K_AI=1
r(){ t=bf_$1; s=$2; shift 2; (env K_TAG=$t "$@" tools/mame.sh sync.lua $s > runtime/log/$t.txt 2>&1)& }
r demo 60 K_MODE=demo K_MAX=1300; r two 1500 K_KEEP=1 K_WEAK=1 K_TWO=1 K_SEED=3 K_MAX=39100; r two7 1500 K_KEEP=1 K_WEAK=1 K_TWO=1 K_SEED=7 K_MAX=39100
r end 500 K_KEEP=1 K_WEAK=1 K_MISSION=3 K_SEED=2 K_MAX=12000; r end2 900 K_KEEP=1 K_TWO=1 K_MISSION=3 K_SEED=4 K_MAX=20000; r real 700 K_AI=0 K_TWO=1 K_SEED=5 K_MAX=9000; wait
for t in demo two two7 end end2 real; do echo "== $t"; grep passes runtime/log/bf_$t.txt; python3 -I tools/syncdiff.py bf_$t bf_$t | head -2 | cut -c1-420; done; rm -f runtime/sync_bf_*.bin
