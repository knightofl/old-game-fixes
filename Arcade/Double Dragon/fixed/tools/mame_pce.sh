#!/bin/sh
# usage: tools/mame_pce.sh SCRIPT.lua SECONDS [extra mame args]   headless run of pce/build/ddragon.pce (K_ROM = other image)
ROOT=$(cd "$(dirname "$0")/.." && pwd); S=$1; T=$2; shift 2
H="$ROOT/runtime/home/pce_${K_TAG:-run}"; mkdir -p "$H"; rm -rf "$H/cfg"
cd "$ROOT/runtime" && SDL_VIDEODRIVER=dummy SDL_VIDEO_DRIVER=dummy SDL_AUDIODRIVER=dummy SDL_AUDIO_DRIVER=dummy exec nice -n 10 mame pce -cart "${K_ROM:-$ROOT/pce/build/ddragon.pce}" -homepath "$H" -cfg_directory "$H/cfg" \
 -nvram_directory "$H/nvram" -snapshot_directory snap -state_directory "$H/sta" -diff_directory "$H/diff" -inipath "$H" \
 -keyboardprovider none -mouseprovider none -joystickprovider none -video none -sound none -nothrottle -skip_gameinfo -autoboot_delay 0 -autoboot_script "$ROOT/tools/mame/$S" \
 -seconds_to_run "$T" "$@"
