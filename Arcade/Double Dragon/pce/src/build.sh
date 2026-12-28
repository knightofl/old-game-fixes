#!/bin/sh
# assembles ddragon.pce in this folder (ca65 and ld65 of cc65) and compares its checksum with the finished ROM
cd "$(dirname "$0")" || exit 1
ca65 -g -o ddragon.o ddragon.asm && ld65 -C ddragon.cfg -o ddragon.pce -m ddragon.map -Ln ddragon.lbl ddragon.o && rm ddragon.o || exit 1
shasum -a 256 -c ddragon.sha256
