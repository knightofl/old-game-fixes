#!/bin/sh
# 사용법: tools/mame_pce.sh SCRIPT.lua SECONDS [extra mame args]   화면 없이 실행. M_SET=mikiej = 석돌이판, M_ROM = 다른 이미지. 먼저 pce/tools/build.py로 만들어 둔다
ROOT=$(cd "$(dirname "$0")/.." && pwd); S=$1; T=$2; shift 2
export PCE_BUILD="${PCE_BUILD:-$ROOT/pce/gen/${M_SET:-mikie}}"; H="$ROOT/runtime/home/pce_${M_TAG:-run}"; mkdir -p "$H"; rm -rf "$H/cfg"
cd "$ROOT/runtime" && SDL_VIDEODRIVER=dummy SDL_VIDEO_DRIVER=dummy SDL_AUDIODRIVER=dummy SDL_AUDIO_DRIVER=dummy exec nice -n 10 mame pce -cart "${M_ROM:-$PCE_BUILD/mikie.pce}" -homepath "$H" -cfg_directory "$H/cfg" \
 -nvram_directory "$H/nvram" -snapshot_directory "snap/pce_${M_TAG:-run}" -state_directory "$H/sta" -diff_directory "$H/diff" -inipath "$H" \
 -keyboardprovider none -mouseprovider none -joystickprovider none -video none -sound none -nothrottle -skip_gameinfo -autoboot_delay 0 -autoboot_script "$ROOT/tools/mame/$S" \
 -seconds_to_run "$T" "$@"
