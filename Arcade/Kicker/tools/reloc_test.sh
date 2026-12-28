#!/bin/sh
# usage: tools/reloc_test.sh base|ROMDIR ...   play every scenario once, one MAME at a time, no window
# base records the reference from runtime/roms_rebuilt; anything else is compared with it.
ROOT=$(cd "$(dirname "$0")/.." && pwd); export K_ROOT="$ROOT"; W=$1; L="$ROOT/runtime/log"
[ "$W" = base ] && export K_ROMS=roms_rebuilt || export K_ROMS="$W"
for s in idle:0:0 service:0:0 play:0:0 play:0:1 play:1:1 play:2:1 play:3:1 play:4:1; do
  IFS=: read -r mode st lp <<E
$s
E
  t=290; [ $mode = service ] && t=120
  K_MODE=$mode K_STAGE=$st K_LOOP=$lp K_SEED=$((st+3)) K_TAG=rel K_OUT=$W-$mode$st$lp "$ROOT/tools/mame.sh" frames.lua $t >/dev/null 2>&1
  if [ "$W" != base ]; then
    if cmp -s "$L/base-$mode$st$lp.frames" "$L/$W-$mode$st$lp.frames"; then echo "$mode$st$lp same, $(wc -l < "$L/$W-$mode$st$lp.frames") frames"
    else echo "$mode$st$lp DIFFERENT at:"; diff "$L/base-$mode$st$lp.frames" "$L/$W-$mode$st$lp.frames" | sed -n '2p;/^>/{p;q;}'; fi
  else echo "$mode$st$lp $(tail -1 "$L/base-$mode$st$lp.frames")"; fi
done
