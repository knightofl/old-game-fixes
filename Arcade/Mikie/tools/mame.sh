#!/bin/sh
# usage: [M_ROMS=/절대/경로] [M_SET=mikiehs] tools/mame.sh SCRIPT.lua SECONDS [추가 mame 인자]   창 없이 실행한다. 만들어지는 파일은 모두 runtime/ 안에 둔다.
ROOT=$(cd "$(dirname "$0")/.." && pwd); S=$1; T=$2; shift 2
H=home/${M_TAG:-run}; mkdir -p "$ROOT/runtime/$H" "$ROOT/runtime/log"
rm -rf "$ROOT/runtime/$H/cfg"   # 저장된 DIP 설정이 다음 실행에 섞이지 않게 한다
cd "$ROOT/runtime" && SDL_VIDEODRIVER=dummy SDL_VIDEO_DRIVER=dummy SDL_AUDIODRIVER=dummy SDL_AUDIO_DRIVER=dummy exec nice -n 10 mame "${M_SET:-mikie}" -rompath "${M_ROMS:-$ROOT}" -homepath $H -cfg_directory $H/cfg \
 -nvram_directory $H/nvram -snapshot_directory "snap/${M_TAG:-run}" -state_directory $H/sta -diff_directory $H/diff -inipath $H \
 -keyboardprovider none -mouseprovider none -joystickprovider none -video none -sound none -nothrottle -skip_gameinfo -autoboot_delay 0 -autoboot_script "$ROOT/tools/mame/$S" \
 -seconds_to_run "$T" "$@"
