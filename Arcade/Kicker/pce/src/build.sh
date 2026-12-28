#!/bin/sh
# assembles shaolin.pce in this folder and compares its checksum with the ROM this source was made from
cd "$(dirname "$0")" || exit 1
ca65 --bin-include-dir gfx -o shaolin.o shaolin.asm && ld65 -C shaolin.cfg -o shaolin.pce shaolin.o && rm shaolin.o || exit 1
shasum -a 256 -c shaolin.sha256
