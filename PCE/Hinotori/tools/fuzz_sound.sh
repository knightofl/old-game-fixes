#!/bin/sh
# 모든 사운드 번호를 원본 드라이버에 넣고 틱마다 저장한다. 사용법: fuzz_sound.sh 출력폴더
cd "$(dirname "$0")/.."; ROM="${MSX_ROM:-$PWD/../hinotori/Hinotori - Houou Hen (Japan).rom}"; export ROM
rm -rf "$1"; mkdir -p "$1"
python3 -I - <<'P' | OUT=$1 xargs -P 14 -d '\n' -L1 sh -c 'set -- $0; n=$1; gap=$2; secs=$3; shift 3; SOUT=$OUT/$n.bin SSEED=$n SGAP=$gap SSECS=$secs SLIST="$*" SDL_VIDEODRIVER=dummy SDL_AUDIODRIVER=dummy openmsx -machine C-BIOS_MSX2 -cart "$ROM" -romtype Konami -script tools/msx_sound.tcl >$OUT/$n.log 2>&1'
bgm = list(range(0x37, 0x70, 3)) + [0x70, 0x74]
k = 0
for b in bgm:                       # 곡마다 90초
    print(k, 100000, 90, b); k += 1
for r in range(3):                  # 효과음을 하나씩, 곡 위에
    print(k, 90, 90, 0x37 if r else 0x74, *[x for e in range(1, 0x37) for x in [e]]); k += 1
P
