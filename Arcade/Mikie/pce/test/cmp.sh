# 사용법: [M_...=..] sh pce/test/cmp.sh   아케이드와 PC 엔진판을 같은 조건으로 돌려 RAM을 견준다. NOARC=1 = 아케이드 기록을 다시 쓴다. T = 이름표
cd "$(dirname "$0")/../.." || exit 1; mkdir -p runtime/log; T=${T:-x}
[ -z "$NOARC" ] && (M_TAG=arc$T tools/mame.sh sync.lua ${SEC:-900} > runtime/log/arc$T.txt 2>&1) &
M_TAG=pce$T tools/mame_pce.sh sync.lua ${SEC:-900} > runtime/log/pce$T.txt 2>&1; wait
python3 tools/syncdiff.py arc$T pce$T
