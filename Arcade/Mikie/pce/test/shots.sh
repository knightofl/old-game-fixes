# 같은 프레임의 두 화면을 나란히. 사용법: [M_..=..] sh pce/test/shots.sh "프레임,.." 출력.png [배율]    왼쪽이 아케이드(224 x 256), 오른쪽이 PC 엔진(224 x 240)
cd "$(dirname "$0")/../.." || exit 1; mkdir -p runtime/log; T=${T:-sh}; M=$(echo $1 | tr ',' '\n' | sort -n | tail -1); rm -rf runtime/snap/arc$T runtime/snap/pce_pce$T
T=$T M_SHOTS=$1 M_N=$((M+3)) sh pce/test/cmp.sh > /dev/null
A=$(ls runtime/snap/arc$T/*/*.png); B=$(ls runtime/snap/pce_pce$T/*/*.png); L=""; i=1; for a in $A; do L="$L $a $(echo $B | cut -d' ' -f$i)"; i=$((i+1)); done
python3 tools/shots.py $2 ${3:-2} $L
