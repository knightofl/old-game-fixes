#!/bin/sh
# 이 폴더에 contra.pce 를 조립하고(cc65의 ca65, ld65) 완성된 ROM의 체크섬과 견준다
cd "$(dirname "$0")" || exit 1
ca65 -g -o contra.o contra.asm && ld65 -C contra.cfg -o contra.pce -m contra.map -Ln contra.lbl contra.o && rm contra.o || exit 1
shasum -a 256 -c contra.sha256
