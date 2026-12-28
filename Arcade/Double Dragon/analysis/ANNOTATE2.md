# Second pass: a source that explains itself

The first pass gave every routine a name and one line. This pass makes ONE range of the listing readable for somebody who never saw it, answers the open
questions with the running program, and writes the range as C-like pseudocode. Notation, record layout and note format: `analysis/ANNOTATE.md` (read it first;
its rules on evidence and naming hold; the ban on MAME is lifted, see below). Hardware: `references/hardware_ddragon.md`. Names: `src/main/ram.inc`.
Kinds of enemies and items, missions and their sections: see the notes that exist (`grep` in analysis/notes/main).

## Your files (write nothing else)
1. `analysis/notes/<cpu>/<name>.notes` of your range: edit it. Every note is one line; a C line for an address that has one already must be replaced, not doubled.
2. `analysis/pseudocode/<given name>.c`
3. `analysis/bugs/<name>.md`
Scratch: `runtime/w_<name>/`. Other agents edit the other ranges at the same time. If a note outside your range is wrong, put it in your final report, do not edit.
Never run gen.py without --check, build.py, iterate.sh, Ghidra, or anything in pce/.

## 1. Comments (C, H, D lines)
- Aim: at least 40 % of the instructions have a comment, no more than 8 instructions in a row without comment or header, except plain register saving or obvious
  unrolled copies. Measure: `python3 -I tools/density.py main START END -g`. Meaning counts, not the number: a comment that repeats the instruction is worse than none.
- Say what a value means (state 7 = lying on the floor; $60 = 96 pixels in depth; b6 = airborne), why a branch is taken ("too far away: walk instead"),
  which case each compare selects, what registers hold at entry of a loop, units (pixels, frames = passes of the main loop, 1/256 pixel).
- Every routine header (H lines): purpose; In: registers and RAM; Out: registers, flags, RAM; when it is called if that is not obvious. Keep it to 1-5 lines.
- Every data table: what the index is, what each column is; use D lines with a sensible number of items per line, and a C comment on entries that have a meaning.
- Rename loc_ labels that are reused or important (L lines) when a name says more; others may stay. Never rename labels that have a name outside your range.
- RAM without a name (ram_/zp_) used only in your range: name it (R). Low bytes of a 16 bit variable: name_lo.
- Plain English, short, no marketing, ASCII only.

## 2. Open questions
- Every "?" that marks a guess, "unknown", "not established" in your notes: settle it from the code or by running the game, then reword as fact. If it stays open say what was
  tried ("not reached in play; only written here"). Question marks that phrase a test ("in the air?") become statements ("in the air: skip").
- Code never executed (listed by density.py -g; the list is from long scripted play of all missions with 1 and 2 players): say why in a comment at its start: no caller, a value never produced (which), a rare
  situation (which), or service/error code. Do not call it dead unless no path leads to it. You may force the situation with K_SET / K_POKE to see what the code does; mark forced findings as such.
- Running: `K_TAG=w_<name>1 K_AI=1 K_KEEP=1 K_WEAK=1 K_TWO=1 K_SEED=3 K_MAX=6000 K_PC=... K_SHOW=... tools/mame.sh watch.lua 300 | tail -40`; read the head of `tools/mame/watch.lua` and `tools/mame/sync.lua`.
  K_TAG must start with w_<name>. No window opens. At most ONE MAME at a time per agent (the machine is shared), prefer runs below 15000 passes. Remove `runtime/sync_<K_TAG>.bin` afterwards (large).
  K_AI=1 K_KEEP=1 K_WEAK=1 K_TWO=1 K_SEED=3: mission 1 from pass 1, mission 2 from 5035, mission 3 from 17412, mission 4 from 30452 (in RAM mission is 0-3). K_MISSION=3 starts in the last mission.
  K_MISSION=1 and 2 give a broken start, do not use. Pictures: K_SNAPS=n with `-snapname "w_<name>/%i"` -> runtime/snap/w_<name>/; look at them with the read tool (one at a time, they are small).

## 3. Original bugs -> analysis/bugs/<name>.md
One entry per suspected bug: `## <address> short title`, then: Code (what it does, the 2-6 instructions), Intended (and why we think so, e.g. a sister routine that does it right), Effect in play
(measured with watch.lua if it can be reached: how often, what is seen), Certainty (proven / likely / open). Smallest possible fix in place (same number of bytes) if there is one: `Fix: ADDR old bytes -> new bytes`,
bytes from the listing. Odd code with no effect counts as a remark, one line each under `## Remarks`. No bug found: say so.

## 4. Pseudocode -> analysis/pseudocode/<file>.c
- `#include "dd.h"`. C that compiles (`python3 -I tools/pseudo_check.py analysis/pseudocode/<file>.c`), shaped for reading: structured control flow, named fields and variables, no gotos where avoidable, small
  helpers for repeated 6809 idioms. Function names = labels of the listing, with the address behind the head: `static void stage_end(void)   /* @8550 */`. Address marks at important places inside.
- Must be complete in behaviour for the routines you cover: every condition, limit and constant as in the code; oddities noted. Data tables: short ones as arrays, long ones as extern with a description.
  Trivial bank call stubs, unused code and pure data ranges need only a mention. Declare what you call from other ranges as extern with the name of the listing.
- Width matters: signed or unsigned compares, 8 bit wrap-around, high byte first.

## Final report (at most 25 lines)
Density before/after, questions settled (address: answer) and still open, bugs (address, one line, certainty), wrong notes outside your range (address, what is right), suspected listing errors.
