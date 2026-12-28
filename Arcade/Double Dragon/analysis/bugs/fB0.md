# Original bugs, main CPU $B000-$BFFF

Checked in MAME with `tools/mame/chk_drum.lua` (forces the state of one oil drum; `FIX=1` writes all three fixes into the ROM image) and a played run of 38000 passes
through all missions with two players.

## BEC0 Items that sink in the water stay counted
Code: state $0C, common to all item kinds that can be carried, ends with `CLR ,X` / `LDA <$17,X` / `CMPA #$06` / `BNE` / `DEC item6_free_n`. Only the knife is taken off its counter.
Intended: the counters of the other kinds as well: `item5_free_n` (dynamite), `item0_n`, `item4_n`, `item3_n`. The other routines that remove an item outside the picture
(b5:6A93, b5:6DB3, b5:72D1, b5:7321) lower the counter of the kind by a table (b5:734B). The dynamite does it itself when it explodes ($C9A1).
Effect in play: the counters are cleared only when a game starts, not between missions. Dynamite in the water: `item5_free_n` stays 1, so for the rest of the game enemies no
longer throw dynamite (b5:6959) and any dynamite an enemy drops vanishes at once (b1:5C77, b5:6BD0). Drum, box, rock: two of a kind in the water and b0:7942 places no more
of that kind; rocks are the only kind placed again after the water.
Forced (a lying drum put into state $0C): `item0_n` was 2 before and 2 after the record was freed. In the played run no item reached the water (floor kind 5, only in
mission 2 at X $C00-$D80), so it is rare.
Certainty: code and wrong counter proven (forced); consequences for later items read from the code.
Fix: BEE2 6F 84 A6 88 17 81 06 26 03 7A 0E 37 39 -> CC 00 00 ED 04 39 12 12 12 12 12 12 39
(sets X = 0 instead of freeing: far left of the view, so the item is not drawn, and b5:6A1B, called next, frees it and lowers the right counter. Tested with the forced drum:
freed in the same pass, `item0_n` 2 -> 1. After the end of the boss b5:6A1B does nothing; the item then stays invisible at X 0 until the stage is left.)

## BE1D Oil drum rolling to the left flips for a moment when it stops
Code: `LDA <$0E,X` / `BNE` / `LDA #$05` / `STA <$1B,X` / `BRA $BE55`: at speed 0 the state routine returns without setting the picture; `item0_state_run` then does `EORA #$80`
on the old picture, which is already mirrored.
Intended: every other state routine stores the unmirrored picture first; the box ($C129) and the rock ($C3E1) do so in their last update too.
Effect in play: each time a drum that faces left comes to rest it is shown the wrong way round for one update = 2 passes. Forced: pose $85, then $05 for one update, then $85.
Certainty: proven.
Fix: BE22 20 31 -> 20 0C (go on at $BE30, which stores the picture). Tested: the picture stays $85 throughout.

## BD6E Kicked oil drum: RTS missing behind the set-up of state $13
Code: `... LDA #$30` / `STA <$0E,X`, then the next routine `item0_state_run` begins; its RTS returns to `item0_state_begin`.
Intended: an RTS; the same routines of the rock ($C339) and of the box ($C091) have it.
Effect in play: one update of state $13 too many before the first movement: at most one friction step ($2E instead of $30, when b2 of `frame_count` is set). Step and timer are
cleared afterwards. Not visible.
Certainty: missing RTS proven, effect as calculated from the code; the forced test began with b2 clear and showed no difference.
Fix: BD6E A6 84 84 F0 8A 01 A7 84 86 30 A7 0E -> 17 FF 45 86 30 A7 0E 39 12 12 12 12 (LBSR item0_begin_stop, speed, RTS)

## Remarks
- BB9E: the check for a carried item whose holder has empty hands covers kinds 3-7 and $0E, not the oil drum (kind 0), which can be carried too. The check never found anything in play.
- BCF4 (and $C00B, $C2BD): a rebound takes 2.00 off the X speed and only a negative result is raised to 1.00; a speed of 2.00 to 2.99 comes out as 0 to 0.99. A knocked loose drum
  or box starts with exactly 2.00 and would drop straight down at a wall.
- B899: ROM 4 is tested up to $DFFF only; the second half with the check sums is not tested.
- B8D7: no time limit: if the sprite CPU does not answer at all, the program stops without a message; "63701 ERROR" only comes for a wrong answer. Forced: ERROR is printed and the program stops at $B8ED.
- B83F: a bad work RAM or ROM is reported, but the game starts all the same.
- B81E: the RAM test runs with NMI and IRQ possible and includes the stack page; an interrupt that hits just while a byte of its stack frame is tested would give a false error. Not seen.
- B8FC sets U, not S; U is not used as a stack pointer afterwards. No effect.
- B5F0: the man's step counter is protected against running over, but he walks only 16 frames. B771 clears six records, the scene uses five.
- Outside this range: b1:5E8B writes the heading $90 always to player 1 instead of the player at X (exit walk in mission 3, area 0).
