# 사용법: sh pce/test/tune.sh "40 4D" 초 : 소리 하나씩을 두 기계에서 녹음(runtime/snd/ta*.wav, tp*.wav)해 견준다. NOARC=1 = 아케이드 녹음을 다시 쓴다
# 비교(tune.py)에는 numpy가 필요하다. PY = numpy가 있는 파이썬
cd "$(dirname "$0")/../.." || exit 1; W=$(grep "\.snd_w$" pce/build/contra.lbl | cut -c6-9); mkdir -p runtime/snd
for c in $1; do export K_CMD=$c; ( [ -n "$NOARC" ] || K_TAG=ta$c tools/mame.sh tune.lua $((11+$2)) -wavwrite "$PWD/runtime/snd/ta$c.wav" 2>/dev/null | grep CMD > runtime/snd/ta$c.txt) &
(K_TAG=tp$c K_BUF=$W tools/mame_pce.sh tune.lua $((4+$2)) -wavwrite "$PWD/runtime/snd/tp$c.wav" 2>/dev/null | grep CMD > runtime/snd/tp$c.txt) & done; wait
"${PY:-python3}" pce/test/tune.py "$2" $1
