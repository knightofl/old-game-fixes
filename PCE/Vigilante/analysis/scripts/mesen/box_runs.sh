#!/bin/sh
# Hit box / score / boss defeat probe. Output: analysis/phase6/dynamic/
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../../.." && pwd)
mkdir -p "$ROOT/analysis/phase6/dynamic"
# name mode frames seed stage boss-hp
cat <<'LIST' | xargs -P 10 -n 6 sh -c '
  root=$0; out=$root/analysis/phase6/dynamic
  BOT_NAME=$1 BOT_MODE=$2 BOT_FRAMES=$3 BOT_SEED=$4 BOT_STAGE=$5 PROBE_BOSSHP=$6 BOT_KEEPBOSS=1 BOT_SHOT=6000 RUN_OUT=$out \
    BOT_PROBE=$root/analysis/scripts/mesen/probe_box.lua RUN_HOME=$root/analysis/mesen_home/$1 \
    "$root/analysis/scripts/mesen/run.sh" "$root/analysis/scripts/mesen/bot.lua" 3000 >"$out/$1.stdout" 2>&1
  echo "$1 exit=$?"
' "$ROOT"
x0 ghost 20000 1 0 3
x1 ghost 20000 2 1 3
x2 ghost 20000 3 2 3
x3 ghost 20000 4 3 3
x4 ghost 20000 5 4 3
y0 god 20000 21 0 3
y1 god 20000 22 1 3
y2 god 20000 23 2 3
y3 god 20000 24 3 3
y4 god 20000 25 4 3
z0 ghost 20000 41 0 3
z4 ghost 20000 45 4 3
LIST
