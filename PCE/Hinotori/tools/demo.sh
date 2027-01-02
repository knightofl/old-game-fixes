#!/bin/sh
# 데모 3편을 원본과 PCE에서 같은 난수로 돌려 틱마다 비교한다. 사용법: demo.sh 작업폴더
cd "$(dirname "$0")/.."; mkdir -p "$1"; D=$(realpath "$1"); ROM="${MSX_ROM:-$PWD/../hinotori/Hinotori - Houou Hen (Japan).rom}"
[ -s $D/ticks.bin ] || VOUT=$D DSECS=345 SDL_VIDEODRIVER=dummy SDL_AUDIODRIVER=dummy openmsx -machine C-BIOS_MSX2 -cart "$ROM" -romtype Konami -script tools/msx_demo.tcl 2>&1 | grep -a "틱\|초과"
DIR=$D TICKS=${TICKS:-6075} LBL=$PWD/build/play.lbl HOME=$PWD/build/mesen_home XDG_CONFIG_HOME=$PWD/build/mesen_home \
 ${MESEN_BIN:-$HOME/apps/mesen/Mesen} --testrunner tools/demo.lua build/hinotori_play.pce --timeout=900 --pcEngine.port1.type=PceAvenuePad6 \
 --pcEngine.ramPowerOnState=AllZeros --debug.scriptWindow.allowIoOsAccess=true --debug.scriptWindow.scriptTimeout=60 | grep -v Uninit
python3 -I tools/cmp_demo.py $D
