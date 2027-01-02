#!/bin/sh
# 사용법: shot.sh 출력폴더 "프레임 번호들" "시작-끝:버튼,...;..."
cd "$(dirname "$0")/.."; mkdir -p "$1"
OUT=$(realpath "$1") FRAMES=$2 KEYS=${3:-} LBL=$PWD/build/play.lbl HOME=$PWD/build/mesen_home XDG_CONFIG_HOME=$PWD/build/mesen_home \
 "${MESEN_BIN:-$HOME/apps/mesen/Mesen}" --testrunner tools/shot.lua "${ROM_PATH:-build/hinotori_play.pce}" --timeout=120 --pcEngine.port1.type=${PAD:-PceController} \
 --pcEngine.ramPowerOnState=AllZeros --debug.scriptWindow.allowIoOsAccess=true --debug.scriptWindow.scriptTimeout=30 | grep -v Uninit
