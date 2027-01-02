#!/bin/sh
# 사용법: capture.sh 구역 초 간격 무기 출력폴더
set -eu
ROM="${MSX_ROM:-$(dirname "$0")/../../hinotori/Hinotori - Houou Hen (Japan).rom}"
CAP_AREA=$1 CAP_SECS=$2 CAP_EVERY=$3 CAP_WEAPON=$4 CAP_OUT=$5 SDL_VIDEODRIVER=dummy SDL_AUDIODRIVER=dummy \
  openmsx -machine C-BIOS_MSX2 -cart "$ROM" -romtype Konami -script "$(dirname "$0")/msx_capture.tcl"
