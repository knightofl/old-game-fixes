# Shao-lin's Road for the PC Engine

`python3 pce/tools/build.py` -> `pce/build/shaolin.pce` (128 KB HuCard image, arcade bugs `flame` and `score` fixed)
`python3 pce/tools/build.py original` -> `pce/build_orig/shaolin.pce` (behaves exactly like the arcade program)
Add `kicker` for the title logo of the Kicker set. Needs Python 3 and ca65 / ld65 (cc65).

`python3 pce/tools/make_source.py [original]` -> `pce/src` / `pce/src_orig`: commented disassembly of the finished ROM; `build.sh` in it
rebuilds the identical ROM without the translator. Run it after every change of the ROM.

Controls: D-pad, II kick, I jump, RUN start (1 player) / pause, SELECT start (2 players, taking turns), RUN + SELECT reset.

## How it works
- `tools/translate.py` turns the 6809 source (`src/`) into HuC6280 assembly. 6809 A = CPU A; B, X, Y, U live in zero page; RAM keeps
  its arcade addresses ($2800-$3FFF is RAM on both machines). Liveness analysis drops side effects nobody uses.
- `tools/port_config.py`: which routines are replaced by hand written code, I/O mapping, code that draws, text changes, injected guards.
- `asm/main.s`: kernel (interrupts, video, joypad) and the hand written routines. `asm/psg.s`: the sound driver is the original one;
  its SN76489 writes go to a register layer that is played on the PSG eight times per frame.
- `tools/make_gfx.py`: tiles and sprites turned upright, mirrored tile copies, palettes, period tables.
- Picture: 224 x 240. The arcade shows 224 x 256; the lowest 16 lines (floor, credit line) are cut.
- Banks: 0 kernel ($E000), 1-5 game ($4000-$DFFF), 6-7 tiles, 8-11 sprites, 12-13 palettes and mirrored tiles, 14 sound, 15 stage maps
  (14 and 15 are switched into $C000).

## Tests (MAME, no window)
- `tools/playtest.sh STAGE LOOP SEED [FRAMES]`: random play on the arcade, the same input on the port, RAM compared frame by frame.
  `tools/playtest_all.sh`: all stages, summary in `runtime/playtest.txt`.
- `tools/mame/sync.lua` + `tools/syncdiff.py`: the same for the attract demo. `tools/shots.py`: picture sheets.
- `tools/mame/snd.lua` + `tools/snddiff.py`: bytes sent to the sound chips. `tools/wavdiff.py`: recordings compared by tone and loudness.
- `tools/mame/flow.lua` (`K_CASE=pause|soft|over|two`): start buttons, pause, reset, game over with name entry, two players.
- `tools/mednafen_pce.sh SECONDS [ROM]` + `tools/movframes.py`: second emulator, no window, own settings folder. No input: title and demo only.
- Not tested on real hardware.

`tools/irqcheck.py` lists the variables shared by the sound code and the game (only snd_cmd, snd_cmd_pending are allowed).

Interrupts: the sound driver runs inside the timer interrupt and may stop the game anywhere, so it has its own register set (`sB`, `sRX`..).
Every routine of the driver must be marked `snd` in `translate.py` (the one at $A6D0 was missed at first and cleared the game's B now and then).

Beware: 16 bit reads are not atomic here. The task queue read in the main loop needed a second read (`task_arg_again`).
