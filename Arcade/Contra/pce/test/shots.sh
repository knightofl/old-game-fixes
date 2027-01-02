# 사용법: sh pce/test/shots.sh 스테이지 "프레임,.." 출력.png [열]  : 같은 프레임의 아케이드(위)와 PC 엔진(아래)
cd "$(dirname "$0")/../.." || exit 1; rm -rf runtime/snap/a$1 runtime/snap/p$1; export K_STAGE=$1 K_SHOTS=$2 K_MAX=$((${2##*,}+1)) K_KEEP=1
(K_TAG=sa$1 tools/mame.sh sync.lua 600 -snapname a$1/%i >/dev/null 2>&1) & K_TAG=sp$1 tools/mame_pce.sh sync.lua 600 -snapname p$1/%i >/dev/null 2>&1; wait
rm -f runtime/sync_s[ap]$1.bin; n=$(echo $2 | tr ',' '\n' | wc -l | tr -d " "); A=$(ls runtime/snap/a$1/*.png | head -n $n); P=$(ls runtime/snap/p$1/*.png | head -n $n); python3 -I pce/tools/crop.py $P; python3 -I pce/tools/sheet.py $3 $((n)) 1 $A $P
