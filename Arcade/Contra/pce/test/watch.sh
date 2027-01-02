# 사용법: K_STAGE=.. sh pce/test/watch.sh 프레임-프레임:주소-주소
cd "$(dirname "$0")/../.." || exit 1; b=${1#*-}; export K_WATCH=$1 K_MAX=$((${b%%:*}+2)) K_KEEP=1
echo arc; K_TAG=arcw tools/mame.sh sync.lua 200 2>&1 | grep "^W"; echo pce; K_TAG=pcew tools/mame_pce.sh sync.lua 200 2>&1 | grep "^W" | while read w f a p pc bk; do echo "$w $f $a $(python3 -I pce/test/where.py $((( 0x$bk - 4)/2)) $pc 2>/dev/null || echo $pc $bk)"; done
