#!/bin/sh
# usage: tools/sound_test.sh [seconds]   MAME (headless) records the sound chip writes, the C driver must produce the same
R=$(cd "$(dirname "$0")/.." && pwd); export K_ROOT="$R"
rm -f "$R/runtime/log/psg.txt"
"$R/tools/mame.sh" psg.lua "${1:-300}" >/dev/null 2>&1
[ -s "$R/runtime/log/psg.txt" ] || { echo "no recording made" >&2; exit 1; }
cc -std=c2x -O1 -Wno-unused -o "$R/runtime/sound_replay" "$R/tools/sound_replay.c" && "$R/runtime/sound_replay" "$R/analysis/maincpu_6000.bin" "$R/runtime/log/psg.txt"
