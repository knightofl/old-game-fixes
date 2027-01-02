# 사용법: sh pce/test/trans.sh : 화면이 바뀌는 순간을 프레임마다 찍는다. 눈으로 볼 것: 반쯤 그린 그림, 틀린 색, 남은 타일
# runtime/transN.png = 스테이지 0-6에서 다음으로(한 줄씩), transG.png = 스테이지 1, 2, 4, 7에서 게임 오버 -> 타이틀
cd "$(dirname "$0")/../.." || exit 1; cp pce/test/trans.lua runtime/; rm -rf runtime/snap/[NG]?; export K_WEAK=1 K_WEAPON=2 K_KEEP=1 K_GOD=1 K_BIAS=30 V_S=1
for s in 0 1 2 3 4 5 6; do (K_POKEAT="250:1005=5,250:1007=0" K_STAGE=$s V_A=250 V_B=330 K_MAX=331 K_TAG=N$s tools/mame_pce.sh ../../runtime/trans.lua 60 -snapname N$s/%i >/dev/null 2>&1) & done; wait
for s in 1 2 4 7; do (K_POKEAT="450:1005=6,450:1007=0" K_STAGE=$s V_A=1300 V_B=1800 K_MAX=1801 K_TAG=G$s tools/mame_pce.sh ../../runtime/trans.lua 200 -snapname G$s/%i >/dev/null 2>&1) & done; wait
python3 -I pce/tools/crop.py runtime/snap/[NG]?/*.png
python3 -I pce/test/trans.py runtime/transN.png N0 N1 N2 N3 N4 N5 N6; python3 -I pce/test/trans.py runtime/transG.png G1 G2 G4 G7
