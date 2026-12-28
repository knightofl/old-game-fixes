#!/bin/sh
# usage: tools/mame_pce.sh SCRIPT.lua SECONDS [extra mame args]   headless run of pce/build/shaolin.pce (K_BUILD = other directory)
ROOT=$(cd "$(dirname "$0")/.." && pwd); S=$1; T=$2; shift 2
pgrep -qf "mame (kicker|shaolins|pce)" && { echo "MAME is already running" >&2; exit 1; }
rm -rf "$ROOT/runtime/home/cfg"; export K_ROOT="$ROOT"
cd "$ROOT/runtime" && SDL_VIDEODRIVER=dummy SDL_VIDEO_DRIVER=dummy SDL_AUDIODRIVER=dummy SDL_AUDIO_DRIVER=dummy exec nice -n 10 mame pce -cart "${K_BUILD:-$ROOT/pce/build}/shaolin.pce" -homepath home -cfg_directory home/cfg \
 -nvram_directory home/nvram -snapshot_directory snap -state_directory home/sta -diff_directory home/diff -inipath home \
 -keyboardprovider none -mouseprovider none -joystickprovider none -video none -sound none -nothrottle -skip_gameinfo -autoboot_delay 0 -autoboot_script "$ROOT/tools/mame/$S" \
 -seconds_to_run "$T" "$@"
