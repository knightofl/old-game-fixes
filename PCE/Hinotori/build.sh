#!/bin/sh
# 플레이 ROM build/hinotori_play.pce와 비교용 시험 ROM build/test.pce를 만들고, 배포본을 release/hinotori_v버전.pce로 둔다.
# build.sh kr = 한글판(release/hinotori_kr_v버전.pce). build/에는 마지막으로 만든 쪽이 남는다.
# 버전은 VERSION 파일에 적는다. 버그를 고칠 때마다 0.01씩 올린다. build/는 지워도 다시 만들어진다.
set -eu
[ "${1:-ja}" = kr ] && PCE_LANG=kr || PCE_LANG=ja; export PCE_LANG
cd "$(dirname "$0")"
TB="${CC65_BIN:-$PWD/../vigilante/analysis/tools/root/usr/bin}"
ROM="${MSX_ROM:-$PWD/../hinotori/Hinotori - Houou Hen (Japan).rom}"
mkdir -p build/play build/mesen_home/MesenCE
[ -f build/mesen_home/MesenCE/settings.json ] || echo '{}' > build/mesen_home/MesenCE/settings.json      # 없으면 시험 때 Mesen이 첫 실행 창에서 멈춘다
rm -f build/hinotori_play.pce build/test.pce
[ -d build/area ] || sh tools/dump_areas.sh "$ROM"
if [ ! -f build/vram/ram.bin ]; then
  mkdir -p build/vram
  VOUT="$PWD/build/vram" SDL_VIDEODRIVER=dummy SDL_AUDIODRIVER=dummy \
    openmsx -machine C-BIOS_MSX2 -cart "$ROM" -romtype Konami -script tools/msx_vram.tcl >/dev/null 2>&1
fi
python3 -I tools/convert_area.py "$ROM" build/area build/play
python3 -I tools/screens.py "$ROM" build/play $((12 + $(stat -c %s build/play/data.bin) / 8192))
python3 -I tools/z80to6280.py tools/phase2_cfg.py build/z80code.s > build/convert.log
python3 -I tools/asm_far.py "$TB/ca65" build/z80code.s build/z80code.o build/z80code.lst src
python3 -I tools/z80to6280.py tools/phase5_cfg.py build/scrcode.s >> build/convert.log
python3 -I tools/asm_far.py "$TB/ca65" build/scrcode.s build/scrcode.o build/scrcode.lst src
"$TB/ca65" -g -I src -o build/zregs.o src/zregs.s
for v in play test; do
  sed -e '/^\.include "sound.s"/{r src/sound.s' -e 'd}' -e '/^\.include "screen.s"/{r src/screen.s' -e 'd}' src/play.s > build/$v.s
  [ $v = test ] && sed -i '1i TEST = 1' build/$v.s
  sed -i "s#data.bin#play/data.bin#; s#data.inc#play/data.inc#; s#screens.inc#play/screens.inc#; s#screens.bin#play/screens.bin#" build/$v.s
  python3 -I tools/asm_far.py "$TB/ca65" build/$v.s build/$v.o build/$v.lst src
done
"$TB/ld65" -C src/play.cfg -o build/hinotori_play.pce -Ln build/play.lbl -m build/play.map build/zregs.o build/play.o build/z80code.o build/scrcode.o
"$TB/ld65" -C src/play.cfg -o build/test.pce -Ln build/test.lbl -m build/test.map build/zregs.o build/test.o build/z80code.o
grep -A14 "^Segment list" build/play.map
sha256sum build/hinotori_play.pce
mkdir -p release
[ $PCE_LANG = kr ] && N=hinotori_kr_v || N=hinotori_v
OUT="release/$N$(cat VERSION).pce"
if [ -f "$OUT" ] && ! cmp -s "$OUT" build/hinotori_play.pce; then
  echo "$OUT 은 내용이 다른 채로 이미 있다. 덮어쓰지 않았다. VERSION을 올려라." >&2
  exit 1
fi
cp build/hinotori_play.pce "$OUT"
echo "$OUT"
