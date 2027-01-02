#!/bin/sh
# usage: tools/reloc_test.sh base | ROMSET      play all scenarios (8 at a time) without a window. "base" records the reference from runtime/roms, anything else is compared with it, frame by frame.
# Allowed: only RAM writes by lib.lua (stage choice, lives, protection), the same in both runs.
ROOT=$(cd "$(dirname "$0")/.." && pwd); W=$1; L="$ROOT/runtime/log"; T=${T:-150}
[ "$W" = base ] && export K_ROMS=roms || export K_ROMS="$W"
r(){ n=$1; shift; env "$@" K_OUT="$W-$n" K_TAG="rel_$W$n" "$ROOT/tools/mame.sh" frames.lua $T > "$L/$W-$n.txt" 2>&1; }
P="K_PLAY=1 K_KEEP=1 K_GOD=1 K_WEAK=1"
r idle K_X=1 & r service K_SERVICE=1 & r s0 K_PLAY=1 K_SEED=4 K_STAGE=0 & r s1 $P K_STAGE=1 K_WEAPON=A &
r s2 $P K_STAGE=2 K_SEED=2 & r s3 $P K_STAGE=3 K_TWO=1 & wait
r s4 $P K_STAGE=4 K_SEED=3 K_WEAPON=4 & r s5 $P K_STAGE=5 K_TWO=1 K_WEAPON=14 & r s6 K_PLAY=1 K_KEEP=1 K_WEAK=1 K_STAGE=6 K_SEED=3 & r s6two K_PLAY=1 K_KEEP=1 K_TWO=1 K_STAGE=6 K_SEED=5 & r s6god $P K_STAGE=6 K_WEAPON=2 & r two K_PLAY=1 K_TWO=1 K_SEED=8 & wait
for n in idle service s0 s1 s2 s3 s4 s5 s6 s6two s6god two; do c="$L/$W-$n.frames"
  if [ "$W" = base ]; then echo "$n $(tail -1 "$c")"; elif cmp -s "$L/base-$n.frames" "$c"; then echo "$n same, $(wc -l < "$c") frames"
  else python3 -I "$ROOT/tools/framediff.py" "$n" "$L/base-$n.frames" "$c"; fi; done
