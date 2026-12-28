# Double Dragon for the PC Engine: complete source

`sh build.sh` assembles `ddragon.pce` (HuCard, 1 MB) with ca65 / ld65 (cc65) and compares its checksum with `ddragon.sha256`.
Nothing outside of this folder is needed. The folder is written by `pce/tools/make_source.py`; change `pce/asm` or the tools, not these files.

## Where to begin
1. `ddragon.asm`: kernel (reset, interrupts, controllers, far calls, sample player) and the list of all other files in ROM order. `ddragon.cfg`: memory map.
2. `hw.inc`: hardware registers, use of the VRAM, macros. `ram.inc`: variables of the arcade program.
3. `code0/fixed.asm`, `code5/bank0.asm` ...: the game.

| file | content |
|---|---|
| `video/start.asm`, `frame.asm` | cold start; end of a frame, pause, waiting frames |
| `video/palettes.asm`, `clears.asm` | arcade colours -> PC Engine colours, palette sets; clearing |
| `video/text_pages.asm`, `title.asm` | pages without a map; title picture |
| `video/sprites.asm` | replaces the sprite CPU: sorting, poses, pattern cache in VRAM |
| `video/text_sprites.asm` | score, clock and messages in front of the map |
| `video/map.asm`, `staff_roll.asm` | scrolling map, changed tiles; ending text |
| `sound.asm`, `rom_sound.asm` | PSG player; songs as readable events, voices, waves, samples |
| `code0` - `code5` | the translated game, 16 KB per segment; the file names are those of the arcade source `src/main` |
| `tables.asm`, `far_calls.asm` | tables of the fixed arcade ROM; calls between the segments |
| `arcade_rom/bank0-5.asm` | tables, maps and texts of the switched arcade ROM banks |
| `rom_gfx.asm`, `gfx/*.bin` | pictures, with a description of every format |

## How to read the translated code

            ; b0:4025 ANDA #$0F ; b3-0 = motion mode          <- arcade: bank, address, 6809 instruction ; what it is for
            and #$0F                                          <- the HuC6280 code that does the same

- A of the 6809 is A. B, X, Y, U are the zero page variables `rB`, `rX`, `rY`, `rU`. The pointers hold the
  same addresses as on the arcade, because the RAM is visible at $0000 as well as at $2000.
- Words of the game stay high byte first, as on the arcade (`.dbyt`).
- `name+R` (R = $2000), in hand written code: a variable of the arcade while the hardware registers cover the RAM at $0000.
- Names and explanations are the same as in `src/main`; addresses in comments are arcade addresses.
- Some instructions have no code below them: their result is not used here (for example flags), or the hardware does not exist.
- `far_s_...` calls a routine in another segment, `far_n_...` one of the hand written routines in `video/`. X and Y of the HuC6280 are lost.
- A `LDY #table` before `JSR [A,Y]` still loads a number, but the jump uses the table `T_...` in `jump_tables.asm`.

## ROM
| bank | content | seen at |
|---|---|---|
| 0 | kernel, sound player | $E000 always |
| 1 | tables | $8000 always |
| 2-3 | `video/` | $A000 |
| 4-15 | `code0` - `code5` | $A000 |
| 16-27 | arcade banks 0-5 | $4000 |
| 28-58 | map tiles | $4000 |
| 59-111 | sprites | $4000, $6000 |
| 112-118 | font, title | $4000, $6000 |
| 119-127 | sound | $4000, $6000 |
