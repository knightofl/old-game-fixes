# 사용법: sh pce/test/spr.sh "스테이지들" 프레임 : 스프라이트가 한 줄 16칸을 넘어 빠지는 비율
cd "$(dirname "$0")/../.." || exit 1; mkdir -p runtime/log; for s in $1; do (cp pce/test/spr.lua runtime/spr$s.lua; K_KEEP=1 K_STAGE=$s K_MAX=$2 K_TAG=q$s tools/mame_pce.sh ../../runtime/spr$s.lua 300 > runtime/log/spr$s.txt 2>&1; rm runtime/spr$s.lua) & done; wait
for s in $1; do python3 -I pce/test/spr.py runtime/spr_q$s.bin; done; rm -f runtime/spr_q*.bin
