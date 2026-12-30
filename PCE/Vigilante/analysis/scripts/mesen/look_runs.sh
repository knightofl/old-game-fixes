#!/bin/sh
# Look/weapon probe runs. Output: analysis/phase5/dynamic/
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../../.." && pwd)
mkdir -p "$ROOT/analysis/phase5/dynamic"
# name mode frames seed stage weapon(-=none)
cat <<'LIST' | xargs -P 12 -n 6 sh -c '
  root=$0; out=$root/analysis/phase5/dynamic
  w=$6; [ "$w" = - ] && w=
  BOT_NAME=$1 BOT_MODE=$2 BOT_FRAMES=$3 BOT_SEED=$4 BOT_STAGE=$5 BOT_WEAPON=$w BOT_KEEPBOSS=1 BOT_SHOT=1000000 RUN_OUT=$out \
    BOT_PROBE=$root/analysis/scripts/mesen/probe_look.lua RUN_HOME=$root/analysis/mesen_home/$1 \
    "$root/analysis/scripts/mesen/run.sh" "$root/analysis/scripts/mesen/bot.lua" 3000 >"$out/$1.stdout" 2>&1
  echo "$1 exit=$?"
' "$ROOT"
l0 ghost 30000 1 0 -
l1 ghost 30000 2 1 -
l2 ghost 30000 3 2 -
l3 ghost 30000 4 3 -
l4 ghost 30000 5 4 -
LIST
