#!/bin/sh
# 이 폴더만으로 두 판의 ROM을 만든다. 사용법: sh build.sh [출력폴더] [ja|kr]   (기본: build, 두 판 모두)
# cc65의 ca65, ld65가 필요하다. PATH에 없으면 CC65_BIN에 폴더를 적는다.
set -eu
O="${1:-build}"; mkdir -p "$O"; O="$(cd "$O" && pwd)"
L="${2:-ja kr}"
cd "$(dirname "$0")"
if [ -n "${CC65_BIN:-}" ]; then AS="$CC65_BIN/ca65" LD="$CC65_BIN/ld65"
elif command -v ca65 >/dev/null; then AS=ca65 LD=ld65
else T="$PWD/../../vigilante/analysis/tools/root/usr/bin"; AS="$T/ca65" LD="$T/ld65"; fi
for v in $L; do
  if [ "$v" = kr ]; then N=hinotori_kr D="-D KOREAN" W=dc17050ff09ecd5b924f132f0175bdb94d060cfa6d96aa150f588c87a766a657
  else N=hinotori D= W=ce373fc98af302414964d147a70dc53daea815945d041e8c5eb3a0149dae4423; fi
  OBJ=
  for u in kernel/zregs kernel/play game/main screens/main data/main; do      # 순서 = ROM 안의 순서
    o="$O/$N-$(echo $u | tr / _).o"
    "$AS" -g $D -I include -I . -I kernel -o "$o" -l "${o%.o}.lst" "$u.s"
    OBJ="$OBJ $o"
  done
  "$LD" -C game.cfg -o "$O/$N.pce" -Ln "$O/$N.lbl" -m "$O/$N.map" $OBJ
  S=$(sha256sum "$O/$N.pce" | cut -d' ' -f1)
  [ "$S" = "$W" ] && R="1.00 배포본과 같음" || R="1.00 배포본과 다름"
  echo "$O/$N.pce  $S  $R"
done
