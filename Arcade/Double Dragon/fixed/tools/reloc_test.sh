#!/bin/sh
# usage: tools/reloc_test.sh ROMSDIR  (runtime/ROMSDIR)   every scenario on the original and on that build, frame by frame
cd "$(dirname "$0")/.."; R=$1
go(){ n=$1; t=$2; shift 2; for s in roms $R; do P=$(cat runtime/$s/item_pc.txt 2>/dev/null || echo 78A2); (env K_ITEMFIX=$P K_ROMS=$s K_TAG=fr_${s}_$n "$@" tools/mame.sh frames.lua $t >/dev/null 2>&1; rm -f runtime/sync_fr_${s}_$n.bin)& done; }
export K_KEEP=1 K_AI=1 K_WEAK=1
go idle 120 K_MODE=idle; go p2 1500 K_TWO=1 K_SEED=3 K_MAX=39100; go m3 400 K_MISSION=3 K_SEED=2 K_MAX=10601; go lose 200 K_KEEP=0 K_AI=0 K_WEAK=0 K_TWO=1 K_SEED=5 K_MAX=9000; wait
for n in idle p2 m3 lose; do a=runtime/log/fr_roms_$n.frames; b=runtime/log/fr_${R}_$n.frames
 if cmp -s $a $b; then echo "$n same, $(wc -l <$a) frames, last $(tail -1 $a | cut -d' ' -f4-)"; else echo "$n DIFFERENT"; diff $a $b | sed -n '2p;/^>/{p;q;}'; wc -l $a $b | head -2; python3 -I tools/framepass.py $a $b; fi; done
