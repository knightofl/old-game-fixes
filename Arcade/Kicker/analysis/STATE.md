# STATE (handoff)
## CURRENT GOAL: PC Engine port of Shao-lin's Road (user request). Read pce/README.md first.
- Works in MAME (headless, tools/mame_pce.sh): title, demo, play, bosses. Faithful build = pce/build_orig, normal build = pce/build (bug fixes).
- Verified in MAME: demo 1500 frames; random play on all stages, loops 0 and 2 (10 x 6000 frames, pce/build_orig against the arcade ROM) and
  5 runs of 5000 frames of pce/build against the arcade ROM with the same two fixes: 0 bytes differ, 0 frames lost.
- Also run: pause, reset, game over with name entry, two players (tools/mame/flow.lua). Mednafen: title and demo look right.
- Commented disassembly: pce/src, pce/src_orig (pce/tools/make_source.py); both rebuild the identical ROM.
- Hardware facts with sources: references/pce-hardware.md.
- See "Port to do" below. The analysis goal under it is finished.
- Original bugs, fixes and port differences for the user: docs/bugs-and-differences.md (Korean).

## Port to do
- Nothing open in emulators. Untested: real hardware (line interrupt at line 32, picture height on a TV), other emulators with input.
- Accepted: colours are the nearest of 512 (stage 5 rock slightly greener), lowest 16 arcade lines cut, game speed 1.3 % slower (59.8 Hz).

Goal: complete disassembly source of the whole game (MAME set `kicker`, 6809). Static analysis only.
Status: COMPLETE - rebuild byte-identical, all 17 zip members reproduced in build/.

## Target
- kicker.zip sha256 2f866aa3a74d26b2f32a880b06bbaddef31d3b0450529b041d1af0fa966df0d6
- analysis/maincpu_6000.bin sha256 faf7c90578edb1326d3ad4b8e5e136a622e877ad17e83c23bec63b60b6dae974

## Tooling
- Ghidra 12.2 headless, 6809:BE:16:default, persistent project analysis/ghidra/kicker, saved by tools/run.sh.
  Driven directly: REA raw-binary has no 6809 support, so there is no REA Evidence.
- tools/gen.py (src/), tools/build.py, tools/gfx.py; usage in README.md. src/ is generated: edit analysis/notes.
- lwasm 4.23 built locally in runtime/lwtools (not installed) gives identical output; avoid 4.24/4.25 (upstream checksums changed).

## Facts
- RESET $B853, IRQ $620D, NMI $A75C, DP $2A, game stack $29C0; 10127 instructions; code $6000-$BA3A.
- run.sh uses -noanalysis on purpose: auto-analysis decodes data tables as code.
- 765 local branch labels keep automatic names (loc_XXXX); no routine or data label does.

- Runtime checks in MAME done with user authorisation: references/runtime-findings.md (answers, original bugs, open items).
- MAME 0.289 was installed with Homebrew. ALWAYS run it through tools/mame.sh: SDL dummy driver, no window, one instance at a time.

- Base ROM set: kicker.zip (complete merged set: kicker, shaolins, shaolinb). kicker_1.zip was a subset and was deleted on user request.
- Follow-up plan agreed with the user, in order: 1 relocation safety DONE, 2 coverage DONE (97.2 %), 3 RAM names DONE
  (36 automatic RAM names left; loc_ labels are local branch targets and stay), 4 boss state $B / bird object DONE,
  5 lwasm build DONE (identical), 6 C-like pseudocode DONE:
  analysis/pseudocode/ (kicker.h, 01 main loop, 02 player, 03 enemies and doors, 04 boss, 05 hazards).
  Check with `python3 -I tools/pseudo_check.py` (C syntax, addresses). It is a reading aid, never executed.

- Bug-fix builds DONE: tools/bugfix.py (flame, score by default; throw optional), results in references/runtime-findings.md.

- No automatic RAM names left; comments marked "?" resolved. Unused variables confirmed with tools/mame/ramreads.lua.
- Pseudocode now also covers 06 sound, 07 attract/setup/initials, 08 screen, 09 self-test and test mode.
  06_sound.c is complete C and verified: tools/sound_test.sh (MAME recording against the C driver), 0 differences.

## Unresolved
- Purpose of the byte pairs at $3048-$304F written for stage 2 ($74B4): no reader in the listing and none at runtime.
- About 280 instructions were never executed (list: runtime/cov4.txt); their comments are static reading only.

## Next-session prompt
"analysis/STATE.md와 pce/README.md를 읽고 PC엔진 이식의 Port to do 항목을 이어서 진행하라."
