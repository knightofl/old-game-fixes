# 연속 8장을 찍어 점 단위로 견준다. 사용법: [M_..=..] T=이름 sh pce/test/match.sh 시작프레임 ..
cd "$(dirname "$0")/../.." || exit 1; mkdir -p runtime/log;
F=""; for s in "$@"; do for i in 0 1 2 3 4 5 6 7; do F="$F$((s+i)),"; done; done
sh pce/test/shots.sh ${F%,} runtime/snap/$T.png 1; python3 tools/framematch.py runtime/snap/arc$T runtime/snap/pce_pce$T | awk '{ if ((NR-1)%8 < 5) print }'
