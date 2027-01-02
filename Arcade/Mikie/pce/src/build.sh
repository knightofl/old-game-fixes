#!/bin/sh
# 이 폴더에 mikie.pce 와 mikiej.pce(신입사원 석돌이)를 조립하고(cc65의 ca65, ld65) 완성된 ROM의 체크섬과 견준다. 하나만: sh build.sh mikiej
cd "$(dirname "$0")" || exit 1
for s in ${1:-mikie mikiej}; do
  ca65 -g -I gfx/$s --bin-include-dir gfx/$s -o $s.o mikie.asm && ld65 -C mikie.cfg -o $s.pce -m $s.map -Ln $s.lbl $s.o && rm $s.o || exit 1
  grep " $s.pce" checksums.sha256 | shasum -a 256 -c - || exit 1
done
