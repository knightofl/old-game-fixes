#!/bin/sh
# 24개 구역에 들어간 직후의 VRAM·RAM을 openMSX에서 저장한다 (build/area). 사용법: dump_areas.sh 원본.rom
cd "$(dirname "$0")/.."; ROM=$1; export ROM
(for s in 0 1 2 3 4 5; do for c in 0 1 2; do echo $((s*3+c)) $((s*3+(c+1)%3)) $((40+s*7+c*13)); done; echo $((s*3+1)) $((18+s)) 31; done) |
xargs -P 12 -L1 sh -c 'd=build/area/r$0_$1; mkdir -p $d; AOUT=$PWD/$d A1=$0 A2=$1 APOS=$2 SDL_VIDEODRIVER=dummy SDL_AUDIODRIVER=dummy openmsx -machine C-BIOS_MSX2 -cart "$ROM" -romtype Konami -script tools/msx_area.tcl >$d/log 2>&1'
