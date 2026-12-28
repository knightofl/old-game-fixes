#!/bin/sh
# tools/sndrec.sh "cmds" : record both machines and compare
cd "$(dirname "$0")/.."; S=$(echo "$1" | tr ',' '\n' | awk -F: '{s+=$2} END {print int(s)+6}')
(K_TAG=sa K_CMDS=$1 tools/mame.sh sndtest.lua $S -wavwrite $PWD/runtime/arc.wav >/dev/null 2>&1) & (K_TAG=sp K_CMDS=$1 tools/mame_pce.sh sndtest.lua $S -wavwrite $PWD/runtime/pce.wav >/dev/null 2>&1); wait
../kicker/runtime/venv/bin/python tools/sndcmp.py "$1"
