# Double Dragon for the PC Engine - design (HuCard, 1 MB, no mapper)

Method as in ../kicker/pce: the 6809 game logic is translated automatically, hardware access is hand written, and RAM is compared
frame by frame with the arcade program in MAME.

## Measured (tools/prof.py, tools/inv.py, tools/mame/stk.lua)
- 13 500 instructions per frame on the arcade, about half of them in wait loops. Stack depth 59 bytes.
- Sprites: at most 64 cells of 16x16 in view, up to 19 on one line (PCE: 16) in rare frames. 3400 distinct cells = 425 KB.
- Background: world map of 54 screens, 1780 tiles, 6496 distinct 8x8 patterns with flips = 203 KB. At most 262 tiles in the 512x512 map.
- Palettes: 8 background + 8 text + 8 sprite, fits the 16 + 16 of the PCE.

## Memory map
| logical | content |
|---|---|
| 0000-1FFF | RAM, same addresses as the arcade ($0000-$0EFF); the I/O page is mapped here only inside kernel routines |
| 2000-3FFF | the same RAM again (zero page and stack must be here). Stack 0100-01FF (unused by the game), registers of the translator D0-FF |
| 4000-7FFF | data window: arcade ROM bank at its original addresses, follows bank_shadow |
| 8000-9FFF | tables of the arcade fixed ROM (relocated) |
| A000-DFFF | code window, 16 KB segments, far calls through a trampoline |
| E000-FFFF | kernel: interrupts, far calls, video, sprites |
RAM: 1000-13FF palette shadow, 1800-1FFF text shadow, 1400-17FF and 0F00-0FFF kernel.

## Video
- BAT 64x64 = the arcade 512x512 map. Tiles are cached in VRAM per 16x16 tile (4 patterns).
- Text layer: drawn as sprites over the game (scores, time, energy), in the BAT on pages without background.
- Sprite list of the sprite CPU is rebuilt natively from the draw list ($0381) with a pattern cache in VRAM.

## Decisions 2026-12-24 (after measuring, tools/romsizes.py)
- Picture 240 x 224: the arcade text layer blacks out rows 0-1, 30-31 and columns 0, 31, so nothing visible is lost.
- BAT 64 x 32 (2048 words). Only 224 lines are visible, so world Y is used modulo 256; columns and rows are drawn natively just in time.
- Tile slots: graph colouring over an 18 x 16 tile window: 215 slots of 64 words = 13760 words (21 x 18 needed 249).
- Text in play = sprites composed from the text shadow (1800-1FFF); CREDIT is not shown in play. Pages without a map: text in the BAT.
- VRAM words: BAT 2048, SATB 256, tiles 13760, text sprites about 3072, rest about 13600 = sprite cache in blocks of 4 cells.
- ROM, 8 KB banks: kernel 1, fixed tables 1, code 12-14, arcade banks 12, tiles 27, cells 54, poses 6, tables 4, font 2, title 4; about 6 banks
  stay for sound. Samples are 122880 bytes at 7.8 kHz, so they go in at half rate (about 60 KB); unused code areas of the arcade bank
  images (15 KB in pieces of 256 bytes or more) take what does not fit.
- Frame hand-over: the store to IO_NMI_ACK at the end of the three main loops becomes `frame_sync` (wait for vblank, upload, nmi_state b1 = 1);
  wait_vblank / delay_frames become native and also poll RUN in attract mode instead of the coin interrupt.
- Palette and text writes stay translated (they hit the RAM shadows); only 3000-37FF (map) and 2000-29FF (shared, sprite RAM) writers are native:
  3000-37FF would hit the RAM mirror at 1000-17FF.
- Far calls cost about 60 cycles: small hot leaf routines are copied into every code segment that uses them.
- Branches: assemble all long, read the addresses from the label file, shorten what is in range, assemble again.

## Added while finishing (2026-12-24)
- Two sprite tables (VR_SATB, VR_SATB2; sprite cache now 51 blocks) and `wait_shown`: the vertical blank is only waited for before the map changes. Two players
  in mission 4 went from 1.39 to 1.03 frames per pass.
- A far call changes X and Y: arguments in X/Y must be stored before it (`bg_put`).
- Pages that stand still (GAME OVER, CONTINUE) keep the figures in the sprite table: additional text goes behind them (`txt_tail`).
- Sound: note data of the ROM is played directly instead of converted YM2151 logs (much smaller; the logs only serve as reference).
