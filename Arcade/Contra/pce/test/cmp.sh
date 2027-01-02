# 사용법: [K_...=..] sh pce/test/cmp.sh [N]   아케이드와 PC 엔진판을 같은 조건으로 돌려 비교. NOARC=1 = 아케이드 기록을 다시 쓴다
cd "$(dirname "$0")/../.." || exit 1; mkdir -p runtime/log; T=${T:-x}
[ -z "$NOARC" ] && (K_TAG=arc$T tools/mame.sh sync.lua ${SEC:-300} > runtime/log/arc$T.txt 2>&1) &
K_TAG=pce$T tools/mame_pce.sh sync.lua ${SEC:-300} > runtime/log/pce$T.txt 2>&1; wait
tail -2 runtime/log/arc$T.txt runtime/log/pce$T.txt | cut -c1-150; N=${1:-30} python3 -I tools/syncdiff.py arc$T pce$T
