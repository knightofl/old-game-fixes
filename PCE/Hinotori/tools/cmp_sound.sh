#!/bin/sh
# 사용법: cmp_sound.sh 캡처폴더. 파일마다 한 줄씩 결과를 낸다.
cd "$(dirname "$0")/.."; export LBL=$PWD/build/test.lbl HOME=$PWD/build/mesen_home XDG_CONFIG_HOME=$PWD/build/mesen_home
ls "$1"/*.bin | sort -V | xargs -P 14 -I{} sh -c 'SND={} "${MESEN_BIN:-$HOME/apps/mesen/Mesen}" --testrunner tools/run_sound.lua build/test.pce --timeout=100 --pcEngine.ramPowerOnState=AllZeros --debug.scriptWindow.allowIoOsAccess=true --debug.scriptWindow.scriptTimeout=60 | grep -v Uninit | sort -u | sed "s#^#$(basename {} .bin): #"'
