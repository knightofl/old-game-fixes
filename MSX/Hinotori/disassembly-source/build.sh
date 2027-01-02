#!/bin/sh
# usage: sh build.sh [outdir]      assembles the 16 banks with sjasmplus and joins them into the 128KB ROM
set -eu
here=$(cd "$(dirname "$0")" && pwd)
out=${1:-"$here/build"}
mkdir -p "$out"
out=$(cd "$out" && pwd)
cd "$here/banks"            # INCBIN paths are relative to this directory
: > "$out/hinotori.rom"
for n in 00 01 02 03 04 05 06 07 08 09 10 11 12 13 14 15; do
    sjasmplus --nologo --msg=war --raw="$out/bank$n.bin" "bank$n.asm"
    cat "$out/bank$n.bin" >> "$out/hinotori.rom"
done
expected=79bfdbbd0e9e6a6e6d49389339e02789538724fab0b8790ae0c52314887f05b3
sum=$(sha256sum "$out/hinotori.rom")
actual=${sum%% *}
echo "$sum"
if [ "$actual" != "$expected" ]; then
    echo "MISMATCH: the original ROM is $expected (normal if you edited the sources)" >&2
    exit 1
fi
echo "OK: identical to the original ROM"
