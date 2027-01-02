# 사용법: K_STAGE=.. K_DUMP=프레임 sh pce/test/dv.sh : 그 프레임의 VRAM을 떠서 스프라이트 캐시를 검사
cd "$(dirname "$0")/../.." || exit 1; mkdir -p runtime/log; export K_KEEP=1 K_WEAK=1 K_WEAPON=2 K_MAX=$((K_DUMP+9)) K_TAG=sp9; tools/mame_pce.sh ../../pce/test/dv.lua 600 | grep -i error; python3 -I pce/test/dv.py
