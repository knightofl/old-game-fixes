#!/bin/sh
# Phase 8: the same runs on the original and on the bug-fixed ROM. Output: analysis/phase8/dynamic/{orig,fixed}/
# FIX_B3=still|follow: see probe_fix.lua. stdin: name mode frames seed stage(-) key(-) inject(-) weapon(-/1)
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../../.." && pwd)
mkdir -p "$ROOT/analysis/phase8/dynamic/orig" "$ROOT/analysis/phase8/dynamic/fixed"
sed 's/.*/orig &\nfixed &/' | xargs -P 14 -n 9 sh -c '
  root=$0; out=$root/analysis/phase8/dynamic/$1
  [ "$1" = orig ] && rom="$root/Vigilante (Japan) (En).pce" || rom=$root/disasm/build/vigilante_fixed.pce
  [ "$6" = - ] || export BOT_STAGE=$6; [ "$7" = - ] || export FIX_KEY=$7 REST_GOAL=hang; [ "$8" = - ] || export FIX_INJECT=$8; [ "$9" = - ] || export PROBE_WEAPON=1
  BOT_NAME=$2 BOT_MODE=$3 BOT_FRAMES=$4 BOT_SEED=$5 BOT_KEEPBOSS=1 BOT_SHOT=6000 RUN_OUT=$out ROM_PATH=$rom \
    MESEN_SCRIPT_DIR=$root/analysis/scripts/mesen BOT_PROBE=$root/analysis/scripts/mesen/probe_fix.lua RUN_HOME=$root/analysis/mesen_home/$1_$2 \
    "$root/analysis/scripts/mesen/run.sh" "$root/analysis/scripts/mesen/bot.lua" 3000 >"$out/$2.stdout" 2>&1
  echo "$1 $2 exit=$?"; rm -rf "$root/analysis/mesen_home/$1_$2"
' "$ROOT"
