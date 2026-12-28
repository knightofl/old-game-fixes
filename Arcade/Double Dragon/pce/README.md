# Double Dragon for the PC Engine

`python3 -I pce/tools/build.py` -> `pce/build/ddragon.pce` (1 MB HuCard image, no mapper, all 128 banks used).
Add `gfx` or `snd` after changes in `make_gfx.py` / `make_snd.py`. Needs Python 3, ca65 / ld65 (cc65) and the ROM regions in `regions/`.

Controls: D-pad, I = punch (button 3), II = kick (button 1), jump (button 2) = SELECT, III of a 6 button pad, or I + II. Jump + I = elbow, jump + II = turning kick. 6 button pad (recognised by itself): I punch, II kick, III jump, IV elbow, V turning kick, VI jump kick, SELECT head butt.
RUN = start / pause / continue; in the demo RUN goes to the start page, the other keys to the title page;
SELECT on the start page = two players (second pad through a multitap), RUN + SELECT + I + II = reset. 9 credits.

## Source
`src/` is the complete commented source: `sh pce/src/build.sh` builds the identical ROM with ca65 / ld65 alone (start with `src/README.md`).
It is written by `tools/make_source.py` after `tools/build.py`; edit `asm/`, the tools or `analysis/notes`, not `src/`.
`tools/density.py FILE...` counts comments.

## How it works
- `tools/translate.py` (`ir.py`, `emit.py`) turns the 6809 source into HuC6280 code. RAM keeps its arcade addresses. `tools/config.py` lists what is hand written.
- `asm/main.s` kernel, `asm/native.s` video, map, sprites, text, palettes, `asm/snd.s` sound. Design and decisions: `PLAN.md`.
- Sprites: poses of the sprite CPU are cached in VRAM in blocks of 4 cells; objects are sorted by depth as on the arcade. Two sprite tables in VRAM
  take turns, so the next pass may start before the picture is shown (`wait_shown`).
- Background: every tile has a fixed VRAM slot (graph colouring). Tiles changed by the game are kept in a list (`ov_*`) until they scroll out.
- Pace: one pass per 60 Hz frame (arcade 57.4 Hz). With 10 or more objects the arcade needs two frames for its sprite CPU; the port waits as well.
- Sound: the original note data of the arcade sound ROM is played on the PSG. The 7 FM voices of a song share 4 tone channels and 1 tone/noise channel, the softest
  note gives way; channel 5 plays effects and samples (4 bit, 3.5 kHz, timer interrupt). Waves and envelopes are computed from the FM voices.

## Differences from the arcade
- Picture 240 x 224: the outer columns and rows, black on the arcade, are not shown. CREDIT is not shown during a fight (sprites per line).
- "PUSH RUN!" on the title page. More than 16 sprite cells on one line are cut by the hardware.
- Only one sample or effect at a time (arcade: two samples and one effect); the scream of the opening scene has the blow mixed in. Songs 05, 08, 0B are left out: no code of the game starts them.
- Mission 4 has no item list in the arcade ROM (it reads through a wild pointer): the port uses an empty one. After the last boss the arcade also reads
  its spawn script outside of the table and finds an end mark; the port ends the script there.
- All other original bugs are kept (list: `analysis/BUGS.md`). The version with the corrected bugs is `fixed/pce/src/ddragon_fixed.pce`.
- Full comparison with the arcade, in Korean: `docs/3_PC엔진판_차이점.md`.

## Tests (MAME without window, see the head of each file)
- `tools/multi.sh "name|K_SEED=3 K_TWO=1"`: the same inputs on arcade and port, all RAM compared after every pass (`tools/mame/sync.lua`, `tools/syncdiff.py`).
- `tools/mame/tail.lua`: pictures of the ending. `tools/pce_sheet.py`, `tools/crop.py`: picture sheets and enlarged parts.
- `tools/sndrec.sh "FD:1,01:15"`: recordings of songs and samples compared (`tools/mame/sndtest.lua`, `tools/sndcmp.py`). `tools/mame/cmdlog.lua`: sound commands.
- `tools/mame/pace.lua`: frames per pass. `tools/mame/pceprof.lua` + `tools/pceprof.py`: profile by routine.
- `tools/mednafen_pce.sh SECONDS` + `tools/movframes.py`: second emulator (title and demo).
- Not tested on real hardware.
- `tools/mame/cmdsync.lua` + `tools/cmddiff.py`: order of all sound commands, arcade against port.
- `tools/mame/padtest.lua`: presses the keys of a 2 or 6 button pad through the controller port and prints the attacks that follow.
- `tools/mame/introvram.lua` + `tools/sprlimit.py`: dots lost by the limit of 16 cells per line.
- Last full check, ROM 36cafa54... (before the garage door was cut into 5 instead of 6 cells, graphics only; short checks repeated): 101001 passes in 6 runs (demo, two players through all missions, one player, last mission with ending, two without refilled energy), 0 RAM differences.
