#!/bin/sh
# Combat probe runs, one or two per stage with the boss left at its real HP. Output: analysis/phase5/dynamic/
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../../.." && pwd)
mkdir -p "$ROOT/analysis/phase5/dynamic"
# name mode frames seed stage
cat <<'LIST' | xargs -P 12 -n 5 sh -c '
  root=$0; out=$root/analysis/phase5/dynamic
  BOT_NAME=$1 BOT_MODE=$2 BOT_FRAMES=$3 BOT_SEED=$4 BOT_STAGE=$5 BOT_KEEPBOSS=1 BOT_SHOT=6000 RUN_OUT=$out \
    BOT_PROBE=$root/analysis/scripts/mesen/probe_enemy.lua RUN_HOME=$root/analysis/mesen_home/$1 \
    "$root/analysis/scripts/mesen/run.sh" "$root/analysis/scripts/mesen/bot.lua" 3000 >"$out/$1.stdout" 2>&1
  echo "$1 exit=$?"
' "$ROOT"
g0 ghost 60000 1 0
g1 ghost 60000 2 1
g2 ghost 60000 3 2
g3 ghost 60000 4 3
g4 ghost 60000 5 4
d0 god 60000 21 0
d1 god 60000 22 1
d2 god 60000 23 2
d3 god 60000 24 3
d4 god 60000 25 4
g0b ghost 60000 101 0
g4b ghost 60000 105 4
LIST
