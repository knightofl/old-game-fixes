#!/bin/sh
# 엘리베이터 액션 소스를 조립해 원본 롬 파일로 나누고, 원본의 SHA1 과 대조한다.
# 필요한 것: pasmo (Z80), dasm (68705). 데비안/우분투에서는  sudo apt install pasmo dasm
# 쓰는 법:  sh build.sh        결과는 build 폴더에 나온다
set -e
cd "$(dirname "$0")"
mkdir -p build
pasmo --bin elevator_main.asm  build/main.bin
pasmo --bin elevator_sound.asm build/sound.bin
dasm elevator_mcu.asm -f3 -obuild/mcu_080.bin >build/dasm.log || { cat build/dasm.log; exit 1; }

cd build
cut_() { dd if="$1" of="$2" bs=$4 skip=$3 count=1 2>/dev/null; }
cut_ main.bin  ba3__01.2764.ic1   0 8192
cut_ main.bin  ba3__02.2764.ic2   1 8192
cut_ main.bin  ba3__03-1.2764.ic3 2 8192
cut_ main.bin  ba3__04-1.2764.ic6 3 8192
cut_ sound.bin ba3__09.2732.ic70  0 4096
cut_ sound.bin ba3__10.2732.ic71  1 4096
# 보호칩의 000h~07Fh 는 0 으로 채운다
{ dd if=/dev/zero bs=128 count=1 2>/dev/null; cat mcu_080.bin; } > ba3__11.mc68705p3.ic24

cat > sha1.txt <<'SUMS'
b4341d2c87285d7a3d1773e2d94b3f621ebb4489  ba3__01.2764.ic1
9dff36dcaf43a2403b9a3497512dfec228144a7c  ba3__02.2764.ic2
0f324c3adec27fcfebd779328db6f1da6cc8d227  ba3__03-1.2764.ic3
ae41e0089c7f445fa271f6af7e141b112f0009e6  ba3__04-1.2764.ic6
abb916d675ee85032697d656121d4f525202cab3  ba3__09.2732.ic70
9970fba3afeaaaa7fd217f0704fb9df9cf13cf65  ba3__10.2732.ic71
4c8f5d926ae2bec8fcb70692125b9e1c863166c6  ba3__11.mc68705p3.ic24
SUMS
if sha1sum -c sha1.txt; then
  echo "일곱 개 모두 원본과 똑같습니다."
else
  echo "원본과 다른 파일이 있습니다." ; exit 1
fi
