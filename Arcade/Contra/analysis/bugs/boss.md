# Suspected original bugs: big object of stage 6 (b6:6684-713E), service mode (bank 2), sprite scripts (bank A), colours (bank B)

Note: the fixes were later built as source edits (analysis/fixes/fixes.txt, tools/fix.py) and measured in fixed ROM sets under runtime/. Results: docs/suspected-bugs.md. "Fix: none" below means: none of the same length.

Runs: tools/mame.sh with analysis/evidence/boss/fight.lua (f.sh), anim.lua, svc.lua or watch.lua. "Forced" = RAM was written to reach the situation (hit points held, records marked as used). No ROM was changed.
Evidence marks: OBSERVED (seen in the running game or literally in the listing), INFERRED, UNKNOWN.

## b6:69B9 the damaged soldier does not throw faster
Code (OBSERVED): with less than 16 hits left the pause until the next throw is halved in A and compared with 12. `BHI` jumps over `LDA #12` and also over `STA +$1A`, so the half is stored only in the form of the 12. Pauses of 26-127 frames stay as they are, 0-25 become 12.
Intended (INFERRED): half the pause, at least 12 frames; otherwise the halving has no purpose.
Effect in play: OBSERVED with 10 hits held (forced), variant 2: pauses 58, 68, 92 and 122 frames, exactly the values of the undamaged soldier in the same place of the random series; intended would be 29, 34, 46, 61. Variant 0 the same: 46, 58, 92, 68.
Certainty: proven.
Fix (proposal, judged from the listing): b6:69B9 22 05 -> 22 02 (the branch then goes to the STA at 69BD).

## b6:6A7D number of throws is masked with a left over register
Code (OBSERVED): `INC +$2B / ANDB +$2B` without loading B. B still holds what jumper_pace left: distance to the turning point + 4, or the low byte of the speed after a turn ($40 or $C0). If the AND is 0, variant 2 throws three balls instead of discs.
Intended (INFERRED): every 4th time, as in jumper_choose_strong (6A91: INC +$35, LDA, BITA #3).
Effect in play: only against one player with the normal weapon and no barrier while the soldier has 16-31 hits left. OBSERVED (hits held at 28, forced), 8 throws each in two runs: three balls once in one run, 3 times in the other; an every 4th count would have given 2 each.
The choice looks random to the player, nothing breaks.
Certainty: proven that B is not loaded; the intention is INFERRED.
Fix: none of the same length (LDB +$2B / ANDB #3 needs 2 bytes more).

## b6:6B8B throw in the air ignores "no free record"
Code (OBSERVED): boss_throw searches 8 of the 12 enemy shot records; on failure C = 0 and U is the 9th record. The caller does not test C and writes type $0B, state 0 and a target point there.
Effect in play: forced (8 records marked as used at 6B8B): U = $1600; the 9th record was free, only its type and speed words changed, its status stayed 0: the ball is lost, nothing else happens. The arm movement is shown.
If the 9th record were in use, that shot would become an aimed shot at its place (INFERRED). Its users are the few routines that search all 12 records, such as shot_group_spawn (flames, far away from this place). In all unforced runs a record was free.
Certainty: missing test proven; harmless in practice (likely).
Fix: none of the same length.

## b6:6C8B the middle explosion is not in the middle
Code (OBSERVED): boss_explode_start and boss_explode put part 2 at 16 pixels right of and above part 1 (centre of the picture). Both are actions: jumper_fight (68A2) and dropper_fight (6DD3) call boss_place_parts right after the action, which puts part 2 back to 32 pixels right.
Intended (INFERRED): three blasts in a diagonal over the body.
Effect in play: OBSERVED (snapshots): three blasts in an L: lower left, lower right, upper left; nothing in the centre or at the upper right.
Certainty: proven, cosmetic. No small fix.

## b6:7080 result of diver_tile_at_player is not used
Code (OBSERVED): the kind of the map tile below foe $17 is looked up when it is at the height of its target, but the next instruction loads A anew.
Effect in play: none, only time. Certainty: refuted as a bug with an effect; rest of a removed test (INFERRED).

## b2:61E4 / b2:6C37 service mode shows 4 lives for the 5 lives setting
Code (OBSERVED): svc_lives_digits = 7 4 3 2, the game uses lives_table (b0:6547) 2 3 5 7 with the inverted switches.
Effect: OBSERVED with DSW2 b1-0 = 01: the switch screen shows "PLAYER'S LIVES 4", the game starts with 5 (1081 = 05, written at b0:6ED1).
Certainty: proven.
Fix (proposal): b2:6C37 04 -> 05

## bA:73EE, 7424, 7458 kinds 8-F compared with a signed shift
Code (OBSERVED): the kind in front of a jump target is shifted down with ASRA. For kinds 8-F the result is F8-FF and never equals the stored kind, so the script is loaded completely instead of only its next frame.
Effect in play: none. A full load sets the same codes and attributes. OBSERVED in 110 s of each stage 0-6: full loads came only at real changes of the kind (4 or 6 -> 7, 9 -> 8, 8 -> B).
A target whose duration already has b7 would stay 128 frames longer; none was met.
Certainty: slip proven, effect refuted.
Fix (cosmetic): 47 -> 44 (LSRA) in each of the four shifts at 73EE, 7424 and 7458.

## bA:6F02, 6F08, 6F0E, 7164 pictures with an end mark but no pointer
Code (OBSERVED): one frame with duration $86 and no pointer behind it. The first load keeps b7, so the frame lasts 134 frames.
Effect in play: none. OBSERVED in 110 s of each stage 0-6 (every pointer that was followed was logged): 6F10 and 7166 were loaded, but the words behind the four pictures were never read as pointers. The states that show them (A62E, A65E, A716, A794) do not run
the animation at all, or replace the picture earlier (OBSERVED in the listing); other pictures of the same kind say $FF.
Certainty: refuted.

## bA:7158 missing end mark in the script of the rocket
Settled in foes.md: data error proven, no effect, because the rocket never runs its animation (A247). Agrees with the log here: 7158 was never stepped.

## bB:7AC9 colour script of the armoured car (last step 7AE2)
Settled in enemies_b.md (bB:7AE2): duration 0 in the last step is taken as an end record, but the step is not reached by one car. Not run here.

## Touching the big object with a barrier: reset (b0:79A2 -> 7939)
Only the side of this range; the case itself is handled in the notes of b0. The object brings the touch about by itself: jumper_player_near (6AA3) looks for a player on the ground within 72 pixels and jumps towards and over him (action 3: 1.5 pixels per frame to the left).
A barrier does not keep it away: 69DC-69EA only wait for dying and blinking players, and 6A07 even counts b7 of the weapon byte (the barrier) as a "better weapon", which switches the dodging on. So a player with a barrier who waits near variant 0 or 2 is touched soon (INFERRED from the listing).
The object is never changed by the touch: 7940 writes to the left over U, not to $1D50.

## Remarks
- 69C1: the pause can be 0, which means 256 frames. The series has 128 different values; from a cleared start value the 0 comes at the 47th throw.
- 6B33: action 2 (jump back) has speeds but is never chosen.
- 6C85: clears the status of a fifth part ($1DA0) that does not exist; harmless.
- 6D6E: test for picture $C0, which no animation gives to part 1. The dropper resets its colour in every frame and so never flashes, although boss_flash runs for it too.
- 6A07: more than 31 hits left (harder settings) clears the tested bit, so the soldier dodges at 32-34 hits, not at 16-31, and again below 16.
- b2:68E0: the tests of DSW3 b2 and demo_sound_on have no effect.
