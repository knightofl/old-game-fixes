#!/bin/sh
# 부팅부터 모든 상태를 따라가며 화면 저장: screen.sh 출력 "프레임들" "시작-끝:버튼;...". 환경변수 PAD INV POKE T N WATCH DUMP ENDT BOSS6
cd "$(dirname "$0")/.."; mkdir -p "$1"; rm -f "$1"/f*.png
OUT=$(realpath "$1") FRAMES=$2 KEYS=${3:-} LBL=$PWD/build/play.lbl HOME=$PWD/build/mesen_home XDG_CONFIG_HOME=$PWD/build/mesen_home \
 "${MESEN_BIN:-$HOME/apps/mesen/Mesen}" --testrunner tools/screen.lua build/hinotori_play.pce --timeout=${T:-120} --pcEngine.port1.type=${PAD:-PceAvenuePad6} \
 --pcEngine.ramPowerOnState=AllZeros --debug.scriptWindow.allowIoOsAccess=true --debug.scriptWindow.scriptTimeout=30 | grep -v Uninit | head -${N:-40}
