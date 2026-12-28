#!/bin/sh
# usage: tools/sound_test.sh [seconds]   MAME (headless) records commands, interrupts and chip writes of the sound CPU; the C driver
# analysis/pseudocode/14_sound.c must produce the same writes. Two recordings: all commands from a parked main CPU, then random play of both players.
R=$(cd "$(dirname "$0")/.." && pwd); L="$R/runtime/log"; export K_TAG="${K_TAG:-sndtest}"; bad=0
cc -std=c2x -O1 -Wno-unused -o "$R/runtime/sound_replay" "$R/tools/sound_replay.c" || exit 1
run() { rm -f "$L/$K_TAG.rec"; K_OUT="log/$K_TAG.rec" "$R/tools/mame.sh" sndrec.lua "$1" >/dev/null 2>&1; [ -s "$L/$K_TAG.rec" ] || { echo "no recording made" >&2; exit 1; }
  "$R/runtime/sound_replay" "$R/regions/sound_8000.bin" "$L/$K_TAG.rec" || bad=1; }
all=""; for c in 01 02 03 04 05 06 07 08 09 0A 0B 0C 0D 0E 0F 10 11 12; do all="$all$c:6,04:1,"; done
for c in 80 81 82 83 84 85 86 87 88 89 8A 8B 8C 8D 8E 8F 90 91 92 93 94 95 96 97 98 99 9A; do all="$all$c:0.3,"; done
all="${all}01:2,F0:1,F1:1,F2:1,F3:1,F4:1,F5:1,F6:1,09:3,04:0.1,F7:1,FE:1,F8:1,7F:1,FF:1,F9:1,FA:1,FB:1,FC:1,07:3,07:1,02:0,86:0,09:2,FD:1"
export K_CMDS="$all"; run 400; unset K_CMDS
K_TWO=1 run "${1:-300}"
exit $bad
