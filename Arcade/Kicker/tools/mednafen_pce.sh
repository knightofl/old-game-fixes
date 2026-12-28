#!/bin/sh
# usage: tools/mednafen_pce.sh SECONDS [ROM]   Mednafen without window or sound device, own settings folder; records
# runtime/mdfn/out.mov (PNG frames) and out.wav. Pictures: tools/movframes.py
ROOT=$(cd "$(dirname "$0")/.." && pwd); H="$ROOT/runtime/mdfn"; mkdir -p "$H"; rm -f "$H/out.mov" "$H/out.wav"
cp "${2:-$ROOT/pce/build/shaolin.pce}" "$H/rom.pce"
MEDNAFEN_HOME="$H" SDL_VIDEODRIVER=dummy SDL_AUDIODRIVER=dummy nice -n 10 mednafen -video.driver softfb -sound 1 -sound.driver sdl -pce.slstart 0 -pce.slend 239 -qtrecord.vcodec png \
  -qtrecord.w_double_threshold 1 -qtrecord.h_double_threshold 1 -qtrecord "$H/out.mov" -soundrecord "$H/out.wav" "$H/rom.pce" > "$H/log.txt" 2>&1 &
P=$!; sleep "$1"; kill -INT $P; sleep 2; kill -9 $P 2>/dev/null; ls -la "$H"/out.*
