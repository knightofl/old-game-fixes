#!/bin/sh
# ROM을 조립한다. 조립기 위치는 CA65/LD65로 바꿀 수 있다.
#   ./build.sh        원본과 같은 ROM  -> build/vigilante.pce        (SHA-256을 원본과 비교)
#   ./build.sh fixed  버그 수정판 ROM  -> build/vigilante_fixed.pce  (SHA-256을 시험한 판과 비교)
set -eu
cd "$(dirname -- "$0")"
TOOLS=${TOOLS:-../analysis/tools/root/usr/bin}
mkdir -p build
case "${1:-original}" in
    original) FIX=0; NAME=vigilante; LABELS=labels; SUM=2581fae9ab10ca6da900c09c68594e632d394b9a1eb885f4cd01e0f1382a1cb6 ;;
    fixed)    FIX=1; NAME=vigilante_fixed; LABELS=labels_fixed; SUM=5d03de5e83255d04015d61fe1fcc1601be2dc0dac16a4f86ee2a7b6e29f5417e ;;
    *) echo "사용법: $0 [fixed]" >&2; exit 2 ;;
esac
"${CA65:-$TOOLS/ca65}" -g -D BUGFIX=$FIX -I src -o build/$NAME.o src/rom.s
"${LD65:-$TOOLS/ld65}" -C rom.cfg -o build/$NAME.pce -Ln build/$LABELS.txt build/$NAME.o
rm -f build/$NAME.o
[ -z "$SUM" ] || echo "$SUM  build/$NAME.pce" | sha256sum -c
