# Contra (Konami GX633) hardware facts
Sources (retrieved 2026-12-25, copies in this directory):
- https://github.com/mamedev/mame/blob/master/src/mame/konami/contra.cpp -> mame_contra.cpp (memory map, ROM list, DIP switches)
- https://github.com/mamedev/mame/blob/master/src/mame/konami/k007121.cpp -> mame_k007121.cpp (video chip registers, sprite format)
- https://github.com/mamedev/mame/blob/master/src/mame/konami/k007452.cpp -> mame_k007452.cpp (multiplier / divider)
- https://github.com/mamedev/mame/blob/master/src/mame/konami/konamipt.h -> mame_konamipt.h (input bits)

## Main CPU HD6309E 3 MHz (IRQ = vblank from 007121 #1)
0000-0007 K1_CTRL0-7 (first 007121)   0060-0067 K2_CTRL0-7 (second 007121)
  0 scroll x low  1 b0 scroll x high, b1 row/column scroll, b2 column  2 scroll y  3 b0 tile bank, b3 sprite buffer (0: +000, 1: +800), b4 5 extra columns
  4 low nibble tile bits, high nibble mask  5 attribute bits used for the tile bank  6 b4-5 palette bank  7 b0 NMI b1 IRQ b2 FIRQ enable, b3 flip
0008-000D 007452: write 8,9 = factors (9 starts); read 8 = product low, 9 = high. write A,B = divisor, C,D = dividend (D starts);
          read A,B = remainder low, high; C,D = quotient low, high. (offsets as in the MAME source)
0010 SYSTEM b0 coin1 b1 coin2 b2 service b3 start1 b4 start2; 0011 P1, 0012 P2: b0 left b1 right b2 up b3 down b4 button1 b5 button2 (all active low)
0014 DSW1 coinage  0015 DSW2: b0-1 lives (3=2,2=3,1=5,0=7), b2 cabinet, b3-4 bonus life, b5-6 difficulty (3 easy .. 0 hardest), b7 demo sounds (0 = on)
0016 DSW3: b0 flip screen, b1 upright controls, b2 service mode, b3 mono/stereo (0 = mono)
0018 coin counters b0,b1  001A sound IRQ  001C sound latch  001E watchdog
0020-005F scroll RAM #1, 0080-00BF scroll RAM #2
0C00-0CFF palette: 128 colours, little endian xBGR 555   1000-1FFF work RAM
2000 colour A / 2400 tiles A / 2800 colour B (text column) / 2C00 tiles B of chip 1; 3000 / 3800 sprite buffers of chip 1
4000 colour / 4400 tiles of chip 2; 4800-4FFF RAM; 5000 / 5800 sprite buffers of chip 2
6000-7FFF ROM bank window, write 7000 = bank select; 8000-FFFF fixed ROM
Sprite (5 bytes): 0 code, 1 b7-4 colour b3-2 sub tile b1-0 code bits 9-8, 2 y, 3 x low, 4 b7-6 code bits 11-10, b5 flip y, b4 flip x, b3-1 size (0 16x16, 1 16x8, 2 8x16, 3 8x8, 4 32x32), b0 x high
The picture is mounted rotated (ROT90): the monitor is vertical. "x" and "y" in the notes are the chip's coordinates unless stated otherwise.
At most 264 64-pixel sprite blocks are drawn per frame; the unused part of the sprite buffers ($300-$7FF) is free RAM and the game keeps variables there.

## Sound CPU MC6809E 1.79 MHz
0000 sound latch (read)  2000/2001 YM2151 address/data (read = status, b7 busy, b1 timer B)  4000 IRQ acknowledge  6000-67FF RAM  8000-FFFF ROM
