#!/bin/sh
# Launch the autoplay coverage runs in parallel. Output: analysis/phase4/dynamic/<name>.{cdl,log}
# usage: analysis/scripts/mesen/coverage_runs.sh [prefix]     (BOT_XREF=1 in the environment also traces readers)
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../../.." && pwd)
OUT="$ROOT/analysis/phase4/dynamic"
mkdir -p "$OUT"
# name mode frames seed stage(-=natural)
sed "s/^/${1:-}/" <<'EOF' | xargs -P 14 -n 5 sh -c '
  root=$0; out=$root/analysis/phase4/dynamic
  stage=$5; [ "$stage" = - ] && stage=
  BOT_NAME=$1 BOT_MODE=$2 BOT_FRAMES=$3 BOT_SEED=$4 BOT_STAGE=$stage RUN_OUT=$out \
    RUN_HOME=$root/analysis/mesen_home/$1 \
    "$root/analysis/scripts/mesen/run.sh" "$root/analysis/scripts/mesen/bot.lua" 3000 >"$out/$1.stdout" 2>&1
  echo "$1 exit=$?"
' "$ROOT"
ghost_all ghost 120000 11 -
ghost_s0 ghost 60000 1 0
ghost_s1 ghost 60000 2 1
ghost_s2 ghost 60000 3 2
ghost_s3 ghost 60000 4 3
ghost_s4 ghost 60000 5 4
god_s0 god 40000 21 0
god_s1 god 40000 22 1
god_s2 god 40000 23 2
god_s3 god 40000 24 3
god_s4 god 40000 25 4
mortal_a mortal 40000 31 -
mortal_b mortal 40000 32 3
attract attract 40000 41 -
EOF
