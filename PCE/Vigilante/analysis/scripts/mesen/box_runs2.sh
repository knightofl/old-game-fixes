#!/bin/sh
# More variety for the Phase 6 probe: real boss gauge, weapon, crouching attacks, mortal player. Output: analysis/phase6/dynamic/run3/
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../../.." && pwd)
mkdir -p "$ROOT/analysis/phase6/dynamic/run3"
# name mode frames seed stage boss-hp(- = untouched) weapon(-/1) low(-/1)
cat <<'LIST' | xargs -P 14 -n 8 sh -c '
  root=$0; out=$root/analysis/phase6/dynamic/run3
  [ "$6" = - ] || export PROBE_BOSSHP=$6; [ "$7" = - ] || export PROBE_WEAPON=1; [ "$8" = - ] || export PROBE_LOW=1
  BOT_NAME=$1 BOT_MODE=$2 BOT_FRAMES=$3 BOT_SEED=$4 BOT_STAGE=$5 BOT_KEEPBOSS=1 BOT_SHOT=6000 RUN_OUT=$out MESEN_SCRIPT_DIR=$root/analysis/scripts/mesen \
    BOT_PROBE=$root/analysis/scripts/mesen/probe_box.lua RUN_HOME=$root/analysis/mesen_home/$1 \
    "$root/analysis/scripts/mesen/run.sh" "$root/analysis/scripts/mesen/bot.lua" 3000 >"$out/$1.stdout" 2>&1
  echo "$1 exit=$?"
' "$ROOT"
p0 ghost 24000 61 0 3 - -
q0 god 40000 62 0 - - -
q1 god 40000 63 1 - - -
q2 god 40000 64 2 - - -
q3 god 40000 65 3 - - -
q4 god 40000 66 4 - - -
l0 god 40000 71 0 - - 1
l1 god 40000 72 1 - - 1
l3 god 40000 74 3 - - 1
l4 god 40000 75 4 - - 1
w0 god 40000 81 0 - 1 -
w2 god 40000 83 2 - 1 1
m0 mortal 40000 91 0 - - -
m4 mortal 40000 92 4 - - -
LIST
