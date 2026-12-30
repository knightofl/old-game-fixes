#!/bin/sh
# Run a Lua script against the ROM in Mesen's headless test runner; all Mesen state stays under analysis/.
# usage: analysis/scripts/mesen/run.sh <script.lua> [timeout_sec]
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../../.." && pwd)
OUT="${RUN_OUT:-$ROOT/analysis/phase3/dynamic}"
MHOME="${RUN_HOME:-$ROOT/analysis/mesen_home}"
mkdir -p "$MHOME/MesenCE" "$OUT"
[ -f "$MHOME/MesenCE/settings.json" ] || echo '{}' > "$MHOME/MesenCE/settings.json"
SCRIPT=$(realpath "$1")
cd "$OUT"
MESEN_OUT="$OUT" HOME="$MHOME" XDG_CONFIG_HOME="$MHOME" \
exec "${MESEN_BIN:-/home/nightpilot/apps/mesen/Mesen}" --testrunner "$SCRIPT" "${ROM_PATH:-$ROOT/Vigilante (Japan) (En).pce}" \
  --timeout="${2:-60}" --pcEngine.port1.type=PceController --pcEngine.ramPowerOnState=AllZeros --debug.scriptWindow.allowIoOsAccess=true --debug.scriptWindow.scriptTimeout=30
