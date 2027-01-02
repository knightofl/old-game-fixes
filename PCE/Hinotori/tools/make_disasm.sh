#!/bin/sh
# 두 판을 빌드하고 disassembly-source/를 다시 만든 다음, 그 소스만으로 조립해 배포본과 같은지 확인한다.
set -eu
cd "$(dirname "$0")/.."
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
sh build.sh kr > /dev/null; cp -r build "$T/kr"
sh build.sh > /dev/null
rm -rf disassembly-source
python3 -I tools/make_disasm.py build "$T/kr" ../hinotori/disassembly-source/banks disassembly-source
cp tools/disasm/* disassembly-source/
sh disassembly-source/build.sh "$T/out"
V=$(cat VERSION)
cmp "$T/out/hinotori.pce" "release/hinotori_v$V.pce"
cmp "$T/out/hinotori_kr.pce" "release/hinotori_kr_v$V.pce"
echo "두 판 모두 release/의 $V 과 바이트까지 같다"
