# Suspected original bugs: enemy types, second part (E021-F102, F980-F9E8)

Note: the fixes were later built as source edits (analysis/fixes/fixes.txt, tools/fix.py) and measured in fixed ROM sets under runtime/. Results: docs/suspected-bugs.md. "Fix: none" below means: none of the same length.

Runs: tools/mame.sh with analysis/evidence/enemies_b/log.lua, covr.lua, ring.lua. "Forced" = memory was written to reach the situation. Horizontal position h: 0 = right edge.

## EF9E distance test before a shot adds in 8 bits
Code: |dh| + |dv| to the player is added in A without looking at the carry, then compared with the smallest distance of the shot kind (bB:7D49: $10 for kinds 0 and 1, 1 for the others).
Intended: no shot when the player is nearer than 16 pixels. A sum of 256-271 is far away but wraps to 0-15.
Effect in play: forced: with a sum of 261 all 5 of 5 shots were refused, with 300 every shot was fired. The enemy starts a new pause (EFA4), so a whole burst is lost. Kinds 0 and 1 are types 0D, 1C and 0E;
kinds 2-5 (limit 1) are hit only by a sum of exactly 256. In 180 s runs of stages 0, 1, 3, 4 and 6 (119 tests) no sum was above 255: it needs an enemy and a player in opposite corners.
Certainty: proven, rare and hardly noticeable.
No small fix: a branch on the carry needs 2 bytes more.

## E674 music fade requested in every frame of the last explosion (type 2D)
Code: when both heads are destroyed (pair_dead = 2), each frame of the running explosion requests sound $80 (fade out the music).
Intended: once, as types 15 (E198) and 3A (EAE2) do.
Effect in play: measured: 72 requests in 72 frames. The fade itself is not disturbed (the command only sets its flag again), but the queue sends one sound per frame, so other sounds of these frames come late, about 19 frames in the normal case.
Forced (both heads destroyed in the same frame): 2 requests per frame, 144 in all; the 64 byte queue (11B0-11EF) overflows and about one round of sounds is lost.
Certainty: proven, a small delay of sounds in normal play.
No small fix of the same length found.

## E0F1, E196, E2D5, E649 one hit more than the hit points
Code: types 25, 15, 26 and 2D have their own hit code: subtract 1, alive if there is no borrow (BCC). They die at hit points + 1 hits. enemy_damage and type 3A use BLS: exactly the number of hit points.
Intended: probably the same count everywhere; the tables do not tell.
Effect in play: measured with type 15: $22 hit points, destroyed by hit 35.
Certainty: the difference is proven; that it is a mistake is open.
Fix (only if unwanted): BCC -> BHI, 24 -> 22 in each of the four branches.

## bB:7AE2 colour script of type 20 ends with duration 0
Code: the last step is 00 00 1F. enemy_color_step takes duration 0 as an end record and reads its pointer from the next two bytes, 1F7A (RAM). Read from the code, not run.
Intended: 01 00 1F, a last colour.
Effect in play: none with one car: the script is stepped at 56, 48 ... 8 hit points, 7 times, and the faulty entry would be the 8th step. Both cars share the script; if the second (distance 1792) appears while the first (1600) is alive,
its start resets the script and together they can make more than 7 steps. The entry at 1F7A lies in cleared RAM: duration 0, the colour then just stays.
Certainty: faulty data proven, no visible effect (likely, 8th step not produced).
Fix: bB:7AE2 00 -> 01 is not enough alone, there is no end record behind it.

## Refuted
- Rings (type 26) in flight ignore kill_all_enemies and fly on after boss 15 is dead. They cannot kill: from boss_dead on the player's status is $81, b6 (can be hit) is off. Measured without protection.
- Switches 41 / 42 toggle instead of setting a value. spawning_off, homing_off, type34_dying and lift_sound_on are cleared when a stage starts (b0:7212, 3B00-3FBF), so they cannot get out of step.
- type34_dying stays set after the head is gone. All larvae of the enemy list come before the head (distance 5128-5184, head 5192).

## Remarks
- E39E: type 1B is a complete enemy that nothing creates.
- E5F8: type 2D gets a speed that is never used. E6BC: load without effect. E750, EA88, EAFD: branches to the next instruction. E87E, E882: load and store of the same word.
- E728: both heads count down the same timer, so the rate grows twice as fast while both live. May be intended.
- E629: both heads add 1 to spawning_off. No effect, it is only tested for 0.
- E911: the first delay of a flame nozzle is random 0-31; 0 means 256 frames.
- EC4D: other egg times without a player, but the values are the same.
