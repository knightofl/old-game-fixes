#!/usr/bin/env python3
"""Decode player animation records from ROM bank 6 (mapped at $C000 by FUN_4d75/4d91).

Layout as read by FUN_4d91 -> FUN_452a -> FUN_4d25/4cb8 -> FUN_e20f:
  anim:  u8 header (hi nibble = frame mask, lo nibble = speed mask), u16 frame[(hdr>>4)+1]
  frame: u8 flags|count (low 5 bits), count * 6 bytes of sprite parts, u16 box_a, u16 box_b
  box:   s8 dx, u8 width, s8 dy, u8 height   (box_a -> $27EE hurtbox, box_b -> $27F6.. attack box)

Usage: python3 -I anim.py <rom> <hexaddr> [...]
"""
import sys

ROM = open(sys.argv[1], "rb").read()
BANK = 6


def off(addr):
    if not 0xC000 <= addr <= 0xDFFF:
        raise ValueError(f"pointer ${addr:04X} is outside bank {BANK} window")
    return BANK * 0x2000 + addr - 0xC000


def u8(a):
    return ROM[off(a)]


def u16(a):
    return u8(a) | u8(a + 1) << 8


def s8(v):
    return v - 256 if v & 0x80 else v


def box(a):
    return s8(u8(a)), u8(a + 1), s8(u8(a + 2)), u8(a + 3)


for arg in sys.argv[2:]:
    anim = int(arg, 16)
    hdr = u8(anim)
    count = (hdr >> 4) + 1
    print(f"${anim:04X} hdr=${hdr:02X} frames={count} speed_mask=${hdr & 15:X}")
    if (hdr >> 4) & ((hdr >> 4) + 1):
        print("  note: frame mask is not 2^n-1; indices are (counter_hi & mask)")
    for i in range(count):
        try:
            f = u16(anim + 1 + 2 * i)
            n = u8(f) & 0x1F
            tail = f + 1 + 6 * n
            a, b = box(u16(tail)), box(u16(tail + 2))
        except ValueError as e:
            print(f"  [{i:2}] {e}")
            continue
        print(f"  [{i:2}] frame=${f:04X} flags=${u8(f) & 0xE0:02X} sprites={n:2} hurt={a} attack={b}")
