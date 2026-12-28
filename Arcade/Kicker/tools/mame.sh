#!/bin/sh
# usage: tools/mame.sh SCRIPT.lua SECONDS [extra mame args]   headless run, everything stays in runtime/
ROOT=$(cd "$(dirname "$0")/.." && pwd); S=$1; T=$2; shift 2
pgrep -qf "mame kicker" && { echo "MAME is already running" >&2; exit 1; }
rm -rf "$ROOT/runtime/home/cfg"  # saved DIP settings must not leak into the next run
cd "$ROOT/runtime" && SDL_VIDEODRIVER=dummy SDL_VIDEO_DRIVER=dummy SDL_AUDIODRIVER=dummy SDL_AUDIO_DRIVER=dummy exec nice -n 10 mame kicker -rompath "$ROOT/runtime/${K_ROMS:-roms_rebuilt}" -homepath home -cfg_directory home/cfg \
 -nvram_directory home/nvram -snapshot_directory snap -state_directory home/sta -diff_directory home/diff -inipath home \
 -keyboardprovider none -mouseprovider none -joystickprovider none -video none -sound none -nothrottle -skip_gameinfo -autoboot_delay 0 -autoboot_script "$ROOT/tools/mame/$S" \
 -seconds_to_run "$T" "$@"
