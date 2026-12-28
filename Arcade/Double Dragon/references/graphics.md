# Graphics ROMs, PROMs, samples

Sources: `gfx_layout`, `ROM_LOAD` and the draw functions of MAME `technos/ddragon.cpp` (local copies `mame_ddragon.cpp`, `mame_ddragon_v.cpp`,
from https://github.com/mamedev/mame/tree/master/src/mame/technos). The layouts are verified here by `tools/gfx.py`: ROM -> PNG -> ROM is byte-identical
for the 13 graphics ROMs and the 2 PROMs (2026-12-24).

`python3 -I tools/gfx.py extract` writes `assets/`; `build` turns the PNGs and PROM texts back into ROMs in `build/` and compares.
A PNG pixel is the 4 bit colour number; 0 is transparent for text and sprites. The palette in the PNG is a grey scale for viewing only.

| Layer | ROMs (region) | Tile | Count | Palette rows of 16 |
|---|---|---|---|---|
| Text | 21j-5 (chars, 32 KB) | 8 x 8, $20 bytes | 1024 | 0-7 |
| Sprites | 21j-a ... 21j-h (sprites, 512 KB) | 16 x 16, $40 bytes in each half | 4096 | 8-15 |
| Background | 21j-8 21j-9 21j-i 21j-j (tiles, 256 KB) | 16 x 16, $40 bytes in each half | 2048 | 16-23 |

## Bit layout
Text: a byte holds two pixels.
- plane offsets 0 2 4 6 (first = most significant), x offsets 1 0 65 64 129 128 193 192 (bits), y offset 8 per row.
- so byte `row + 8 * (x / 2)`: pixel x even = bits 6 4 2 0, pixel x odd = bits 7 5 3 1.

Tiles and sprites: planes 3 and 2 are in the second half of the region, planes 1 and 0 in the first half, each byte holds 4 pixels.
- byte `row + 16 * (x / 4)` of both halves; the 4 pixels run from bit 3 (x = 3 of the group is the highest bit) down: x offsets 3 2 1 0.
- first half: high nibble = plane 1, low nibble = plane 0; second half: high nibble = plane 3, low nibble = plane 2.

## Palette
$1000-$11FF (bits 7-4 green, 3-0 red) and $1200-$13FF (bits 3-0 blue): 384 colours in 24 rows. In the ROM a colour is the word $0GRB;
`palette_row_copy` ($EEAC) splits it. Row tables: `pal_sets_spr` $EED5, `pal_sets_bg` $F215, `pal_sets_fg` $F7E5.

## PROMs
- 21j-k-0.101 (256 bytes): layer priorities. 21j-l-0.16 (512 bytes): sprite timing. MAME loads both but does not use them, so their contents are not
  interpreted here. The game program cannot read them.

## Samples
21j-6 and 21j-7: 4 bit MSM5205 ADPCM, high nibble first, one ROM per chip, 12 MHz / 32 / 48 = 7812.5 samples per second (MAME clock).
The table `snd_samples` in the sound ROM has 27 entries (commands $80-$9A). `gfx.py extract` writes them as `assets/samples/XX.wav` (decoder as in MAME, one way only:
the ROMs themselves stay the source for these two).

## Video RAM (MAME draw functions)
- Text $1800-$1FFF: 32 x 32 cells of 2 bytes: attribute (b7-5 palette row, b2-0 tile high bits), tile. Colour 0 transparent.
- Background $3000-$37FF: 32 x 32 cells of 2 bytes in four pages of 16 x 16: cell = col & 15 | (row & 15) << 4 | (col & 16) << 4 | (row & 16) << 5.
  Attribute: b7 flip y, b6 flip x, b5-3 palette row, b2-0 tile high bits.
- Sprites $2800, 5 bytes each: +0 y, +1 b7 visible, b5-4 size (1 = 16 x 32, 2 = 32 x 16, 3 = 32 x 32), b3 flip x, b2 flip y, b1 x bit 8, b0 y bit 8,
  +2 b7-4 palette row, b3-0 tile high bits, +3 tile, +4 x. Screen position: x = 240 - x, y = 232 - y; the two low tile bits are masked by the size.
