#!/bin/sh
# Phase 7 runs with probe_rest.lua. Output: analysis/phase7/dynamic/.  usage: rest_runs.sh < list
# list columns: name mode frames seed stage goal
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../../.." && pwd)
mkdir -p "$ROOT/analysis/phase7/dynamic"
xargs -P 14 -n 6 sh -c '
  root=$0; out=$root/analysis/phase7/dynamic
  REST_GOAL=$6 BOT_NAME=$1 BOT_MODE=$2 BOT_FRAMES=$3 BOT_SEED=$4 BOT_STAGE=$5 BOT_KEEPBOSS=1 BOT_SHOT=6000 RUN_OUT=$out \
    MESEN_SCRIPT_DIR=$root/analysis/scripts/mesen BOT_PROBE=$root/analysis/scripts/mesen/probe_rest.lua \
    RUN_HOME=$root/analysis/mesen_home/$1 "$root/analysis/scripts/mesen/run.sh" "$root/analysis/scripts/mesen/bot.lua" 1500 >"$out/$1.stdout" 2>&1
  echo "$1 exit=$?"
' "$ROOT"
