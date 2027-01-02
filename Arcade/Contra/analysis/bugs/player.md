# Suspected original bugs: players (8B07-9FAF, b6:6000-6683)

Note: the fixes were later built as source edits (analysis/fixes/fixes.txt, tools/fix.py) and measured in fixed ROM sets under runtime/. Results: docs/suspected-bugs.md. "Fix: none" below means: none of the same length.

Runs: tools/mame.sh with analysis/evidence/player/edge.lua, types.lua or watch.lua. "Search" = analysis/evidence/player/sim2.c, an exhaustive search of the player's positions over the type maps of stages 0 and 6
(no enemies, no pose lock, no scroll limits). "Forced" = memory was written to reach the situation.
Evidence marks: OBSERVED (seen in the running game or literally in the listing), INFERRED, UNKNOWN.

## 9013 stepping back onto a ledge at the wrong pixel freezes the game
Code: two faults together.
1. `player_fall` (8F54) stores +9 = 1 ("rising, ignore floors") also when the player only walked over an edge. +9 is cleared at 8F3A, but only while the feet are over free cells (code 0).
   Who turns round in the very first frame of the fall has the feet in the floor cell again with +9 = 1: `player_land` (8F72) ignores the floor and he sinks through it.
2. `floor_wall` (9013) restores the old sideways position and jumps back to `player_floor_test` without a limit. The old position is free only if the player came from the side. Who sinks into a wall from above has a wall there too: endless loop.
Intended: 1. land again. 2. the wall code expects a player who comes from the side; code 5 (9032) has a counter for the same purpose (+$34), code 3 has none.
Effect in play: measured in stage 6 at the first cliff (distance 2F8, wall below the ledge). Input: run right, turn left exactly one pixel behind the edge, after 4 frames up instead of left. Eleven frames later 9013 runs 325 times per frame,
the frame counter stands still and 18 frames later (310 ms) the watchdog resets the machine: the credit is gone. With left held the player falls through the ledge and dies (also measured). Only the bosses of the place were switched off (forced: 1D40).
The turn has to come at one certain pixel, so it is rare, but no other condition is needed. The search finds the same trap at every ledge with a wall below it: stage 6 distances 2F0, 520, 818, BF8, D50, 1240, 13E8, 1410; stage 0 distance 540.
Certainty: proven. OBSERVED: code, the loop count, the reset, the fall through the ledge. INFERRED: the intention; the other places (from the search, not played).
Fix (proposal): 8F56 A7 09 -> 6F 09 (STA 9,X becomes CLR 9,X: a fall may land at once; a jump sets +9 itself at 90D3). OBSERVED, in a run made before ROM patches in the emulator were ruled out (patched in memory only, no file changed), same input: the player lands on the ledge in the next frame.
Fourth pass, OBSERVED (tools/mame/ledge.lua): that change alone is not enough. Who steps off the same ledge and turns back again and again lands 1 pixel lower each time; the 8th time the feet (v $98) are in the wall cell and 9013 loops for ever, with and without the change at 8F56. Complete fix: also stop at 901E when the undone position is the same as before, and treat the wall as floor (JMP floor_solid): at most 2 runs per frame, the game goes on.

## 8FB1 landing while the picture scrolls sideways puts the player one pixel too high
Code: `player_fit_floor` ends with `SUBD <scroll_dx`. That reads two separate bytes, scroll_dx (height) and scroll_dy (sideways), as one 8.8 word. The sideways scroll is subtracted from the fraction of the height and borrows from the pixel.
Intended: subtract scroll_dx from the pixel byte only, as 901C, 9038 and 8ED3 do (SUBA).
Effect in play: measured in stage 6: v = 70.01 instead of 71.00 when he lands while the picture moves. One pixel, not noticeable; the floor test still finds the floor.
Certainty: proven, harmless. OBSERVED: code and measured height. INFERRED: the intention.

## b6:6414 a swimmer who moves under water can be touched by enemies again
Code: diving clears b6 of the status (8B8D, "cannot be hit") for the 95 frames under water. `plr_move_right` sets b6 again whenever the player is inside the picture and does not blink (6414); it does not ask for state 4.
Bullets have their own test for state 4 (b0:7871). The contact test with soldiers (b0:7913) looks only at b6.
Intended: safe under water in any case, as the clearing at 8B8D and the bullet test show.
Effect in play: a swimmer who keeps still is safe, one who swims sideways dies when a soldier touches him. Measured with a soldier record forced onto the player (analysis/evidence/player/dive.lua): still: status 81, nothing happens during
the whole dive, he dies only on coming up; swimming: status C1 from the first moving frame, dead 8 frames later. UNKNOWN: whether a soldier ever gets low enough in the water of stage 0 without force.
Certainty: proven (forced). OBSERVED: code, status values, both outcomes. INFERRED: the intention.
Fix: none of the same length found; the test for state 4 needs extra bytes at b6:6410 or b0:7913.

## 9B87 / 9C73 no entry for stage 7 in the tables of the walk out
Code: both tables have 7 entries (stage 0-6); the stage number is not checked.
Effect in play: none. Stage 7 is only the ending picture, no player record runs there.
Certainty: refuted (not a bug). OBSERVED: table length. INFERRED: no player record in stage 7.

## Remarks
- 90A6: b6 of the weapon byte makes the jump higher (speed -5.0, 102 instead of 66 pixels; forced and measured), but no item sets it: the pickup values at F4E7 are 20 02 04 0A 14 80. A cut feature or a test aid (INFERRED).
- 9032: floor code 5 (step) is in no map cell that is ever loaded into the type map. The routine is reached only from 8FFE (in the air over water after the stage is won).
- 9277: "R" (fast shots) has no effect on laser and spread: the loop moves those twice per frame anyway.
- 9AAB: the short firing pose (3 frames) is chosen by b2 of the weapon byte, so fire ($14) gets it as well as the machine gun ($04).
- 8C82, 9C5C, 9CED, b6:6079: code or tests without effect; no path reaches the first three.
- 9DB5 / 9D94: the barrier goes on in the next stage, but only the high byte of its time is stored: up to 255 frames are lost (OBSERVED: $0787 at the end of stage 2, $0700 at the start of stage 3).
