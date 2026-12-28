# Kicker / Shao-lin's Road (Konami GX477) hardware facts

Source (fetched 2026-12-23 with Tavily extract):
https://raw.githubusercontent.com/mamedev/mame/master/src/mame/konami/shaolins.cpp
(MAME master, BSD-3-Clause, Allard van der Bas). External documentation, not an observation of this ROM.

## CPU
- MC6809E, 18.432 MHz / 12 = 1.536 MHz. Plain 6809 (no KONAMI-1 opcode encryption).
- IRQ: asserted (HOLD_LINE) at scanline 240 (vblank).
- NMI: pulsed when (scanline & 0x1f) == 0x10 and bit1 of $0000 latch is set.
- Video: 384x264 total, visible 256x224 (lines 16..239), 60.606 Hz, ROT90.

## Memory map
| Addr | R/W | Function |
|---|---|---|
| $0000 | W | bit0 flip screen, bit1 NMI enable, bit3/4 coin counters |
| $0100 | W | watchdog reset |
| $0200-$02FF | R | current scanline (vpos) |
| $0300 | W | SN76489A #1 trigger (clock 1.536 MHz) |
| $0400 | W | SN76489A #2 trigger (clock 3.072 MHz) |
| $0500 | R | DSW2 |
| $0600 | R | DSW3 |
| $0700 | R | SYSTEM (coin1, coin2, service, start1, start2; active low) |
| $0701 | R | P1 (left,right,up,down,btn1,btn2 = bits0..5; active low) |
| $0702 | R | P2 (same layout) |
| $0703 | R | DSW1 |
| $0800 | W | SN76489A #1 data latch |
| $1000 | W | SN76489A #2 data latch |
| $1800 | W | palette bank (bits 0..2) |
| $2000 | W | scroll Y for tile columns 4..31 (value+1) |
| $2800-$2BFF | RW | spriteram 0 ("RAM bank 2") |
| $3000-$33FF | RW | spriteram 1 ("RAM bank 1") |
| $3800-$3BFF | RW | color RAM |
| $3C00-$3FFF | RW | video RAM |
| $4000-$5FFF | R | "Machine checks for extra ROM" (empty socket) |
| $6000-$FFFF | R | program ROM |

Not listed by MAME: any general work RAM outside $2800-$3FFF. Where work RAM lives must be
determined from the program itself (likely parts of the $2800-$37FF 2K blocks).

## Tile attributes (color RAM)
bit6 = tile code bit 8, bit5 = flip Y, bits0..3 = color; color bank = palette bank * 16.
Tilemap 32x32, row-major, per-column scroll.

## Sprites
24 sprites, 2 bytes per entry in each spriteram, offs = 0,2,..,46:
- spriteram0[offs]   : bits0..3 color, bit6 = NOT flipx, bit7 = flipy
- spriteram0[offs+1] : sy = 241 - value
- spriteram1[offs]   : sx
- spriteram1[offs+1] : code

## ROM load map (MAME set "kicker")
| File | Region | Offset | Size | SHA1 (verified locally: see analysis/rom_sha1.txt) |
|---|---|---|---|---|
| 477l03.d9  | maincpu | $6000 | $2000 | 70a9d81b73bbd4ff6b627a3e4102d5328a946d20 |
| 477l04.d10 | maincpu | $8000 | $4000 | a9da783b29a63a46912a29715e8d11dc4cd22265 |
| 477l05.d11 | maincpu | $C000 | $4000 | 52d098386fe87ae97d4dfefab0bd3a902f66d70b |
| 477k06.a10 | tiles   | $0000 | $2000 | 29eb66e2... |
| 477k07.a11 | tiles   | $2000 | $2000 | dfcd445c... |
| 477k02.h15 | sprites | $0000 | $4000 | 65ae4813... |
| 477k01.h14 | sprites | $4000 | $4000 | 97d27609... |
| 477j10.a12 | proms $000 red | 477j11.a13 $100 green | 477j12.a14 $200 blue |
| 477j09.b8  | proms $300 char lookup | 477j08.f16 $400 sprite lookup |

Sets "shaolins" (chars 477j06/477j07) and "shaolinb" (bootleg; 6.i1/7.j1, 1.l8/2.m8) share the
identical program ROMs; only graphics files differ.

## Graphics formats (MAME gfx_layout; bit offsets, MSB-first within a byte)
- chars: 512 x 8x8x4bpp, planes {512*16*8+4, 512*16*8+0, 4, 0}, x {0,1,2,3,64..67},
  y {0..7}*8, 16 bytes per char. (first plane listed = MSB)
- sprites: 256 x 16x16x4bpp, planes {256*64*8+4, +0, 4, 0}, x {0..3,64..67,128..131,192..195},
  y {0..7}*8 then {32..39}*8, 64 bytes per sprite.

## Palette
RGB weights from resistors 2200/1000/470/220 ohm (bit0..bit3), 470 ohm pulldown.
Lookup: final colour = (bank<<5) | (0x10 for chars, 0 for sprites) | (prom & 0x0f).
