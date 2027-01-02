# Suspected bugs, main CPU $9FB1-$BE4F (enemy shots, foes, spawning)

Note: the fixes were later built as source edits (analysis/fixes/fixes.txt, tools/fix.py) and measured in fixed ROM sets under runtime/. Results: docs/suspected-bugs.md. "Fix: none" below means: none of the same length.
Tools: tools/mame with analysis/evidence/foes/q*.lua; "forced" = RAM (or, once, a CPU register) was written by the script. ROM contents were never changed. Fixes are proposals judged from the listing only.
h grows to the left, v down (see contra.h).

## A5D6 Type 1 always measures the distance to player 1
Code (OBSERVED, listing): `LDA p1_pos_h / SUBA -$0C,X`; the types 2, 3, $B, $20, $21 use the target record in +9.
Intended (INFERRED): the target +9, which foe_new and the spawn list have set for this foe too.
Effect (OBSERVED, stage 6, player 2 alone, 7 of 7 stopped, 5 logged in full): the record of player 1 is empty and its h is 0, so "within 64 pixels" holds at the screen edge: the foe stops as soon as it is active, at h = $F6 or $03, while player 2 stands at h = $81 and the target +9 is $12D0. It lies at the edge and fires its three shots there. With player 1 in the game it stops near him, whichever player is the target.
Certainty: proven. Fix: none of the same length (LDU 9,X / LDA -$0C,U needs one byte more).

## BC6F Spawn points at the h = $F4 border (left on the monitor) are 32 pixels too high (stage 3)
Code (OBSERVED): both sides look for ground at v = $32; the h = $0A point ("left" in the notes, right on the monitor) is stored at v = $32 (BC59), the h = $F4 point ("right") at v = $12 (BC6F).
Intended (INFERRED): $32 on both sides.
Effect (OBSERVED, stage 3): a point only sends a foe if there is ground at its own position. On the right that is true only where another ledge happens to be 32 pixels higher. Same run, 150 s: left 7 points, 42 foes ready; right 9 points, 0 ready, 4448 failed tests. Other runs: 91 left / 9 right and 74 / 7. So stage 3 has almost no soldiers from the left border of the monitor.
Counter test (forced: register B set to $32 at BC72, ROM unchanged): right side 45 ready, no failed test, foes stand on the ledges.
Certainty: proven (that $32 was meant is inferred). Fix: BC6F CC F4 12 -> CC F4 32

## A2E8 Pieces of the burst rocket have no target
Code (OBSERVED): eshot4_fly reads the target from +6 to decide near which height a piece may land; eshot3_burst (A28D-A2B3) sets type, state, position, speed and picture but not +6.
Effect (OBSERVED, stage 3): +6 is what the last user of the record left. 59 of 602 tests used target $0000: the "height of the target" is then the ROM byte at $FFF6 ($80), so those pieces can only land at v = $87-$B0 (computed) instead of near the player. In the other tests it was the player whom the former shot was aimed at; with two players that can be the other one (INFERRED, runs had one player).
Certainty: proven. Fix: none of the same length.

## AC7E The dying shield gunner can still be hit
Code (OBSERVED): foeC_shielded runs its own hit test after every state handler, also after foe_die_start and foe_dying.
Effect (OBSERVED, stage 6): 41 of 45 hits on the weak point fell into state -2. Each one swallows the shot and starts the death again (script, upward throw, 48 frames). Four measured gunners were gone after 62, 56, 126 and 64 frames instead of 48 (3, 2, 32 and 8 hits). He cannot hurt the player meanwhile (status b6 is clear); he only stops shots meant for others.
Certainty: proven. Fix: no small one.

## A859 The strike of the frogman ignores the barrier
Code (OBSERVED): foe4_hit_player tests only the status of the player. All other hits (b0:788F, b0:7939, b0:7A0E) look at +5 b7, the barrier.
Effect (OBSERVED, forced: b7 kept set by the script, stage 0, difficulty 6): the player record went to state $FF (dying) with b7 set.
Intended (INFERRED): the barrier should protect here as well. The frogman exists only at difficulty 4 and 6.
Certainty: behaviour proven, intention likely. Fix: no small one.

## B190 A walker without a free shot record does not try again
Code (OBSERVED): on failure cfoe0_walk returns with +5 = 0; the timer then counts 256 frames. The other failure (too far at the side, B201) sets 16.
Effect (OBSERVED, forced: all 8 records occupied for one frame): one attempt instead of three; he has left the corridor after 55 frames with the timer at $CA. Not seen without force: in 32 counted attempts at least 4 of 8 records were free, and none of 25 more failed.
Certainty: code proven, harmless in practice. Fix: B190 24 21 -> 24 6F (branch to B201)

## A7A7 The rifleman loses 256 frames when he cannot shoot
Code (OBSERVED): the same pattern in type 3: eshot_fire fails, +5 stays 0. The neighbouring case A7A2 repeats in the next frame.
Effect (OBSERVED, stage 3, not forced): at f9826 and again at f10082, 256 frames later, a man at h = $B0 facing larger h was refused by the edge test of eshot_fire (h + 16 must be below $C0) and stood idle.
Certainty: proven, small. Fix: A7A7 24 35 -> 24 36 (branch to A7DF, try again in the next frame)

## AB11 Soldier type $12 does not throw at the player
Found in the third pass by the relocation test (stage 6 differed only when the ROM moved).
Code (OBSERVED): AAF2 loads U with the table AAFA. For type $12 the branch AB11 -> AB1F jumps over LDU 9,X (AB13), so foe_calc_lob_speed (AB3E) reads "h of the target" at AAFA - $0C = AAEE, a code byte: $84.
Effect (OBSERVED, stage 6, 3 throws at f7831, f7879, f7998): U = AAFA, byte $84, while the target 1210 stood at x = $81. The throw always lands at h = $84, wherever the player is.
Certainty: code proven. That he was meant to aim is INFERRED (the other types aim with the same routine when the target is near their height).
Fix: load U before the type test (AB0D: LDU 9,X, LDA -$0F,X; remove AB13), same length.

## BB9A A foe from the left compares his target with the height $80 instead of his own
Found in the fourth pass: the compiled pseudocode (written as the code was meant) gave another foe type than the ROM in 4 of 21 recorded calls (tools/pv.py).
Code (OBSERVED): foe_new computes the height of the new foe in B (BB8C-BB92). On the left side it then loads B with $80 for the direction (BB9A), and BBA1 subtracts the height of the target from B, which is no longer the height of the foe. If the result is not within 16 pixels, the foe becomes type 0, who does not shoot.
Effect: only foes with a type above 0 from the left points, that is stage 6 (spawn_h_pick gives 1, 2, 0, 0 in turn there). They keep their type when the target is at v = $70-$90, wherever they appear themselves.
Certainty: code proven, result OBSERVED in the recorded calls. The intention is INFERRED.
Fix: BB9A C6 80 E7 5D -> 86 80 A7 5D (A instead of B; A is not needed any more). Same length.

## B3D5 Middle man of the group: speed left, direction right
Code (OBSERVED): equal places give speed $FEC0 but the direction $80.
Effect (OBSERVED, stages 1 and 4): he waits at h = $70 and leaves towards smaller h with direction $80 / $86. The running script has no direction, and the direction is only used by the edge test of eshot_fire, which passes at h = $70 either way. Nothing is visible.
Certainty: refuted as a bug with an effect; a slip in the code. Fix (cosmetic): B3D8 20 EB -> 20 F5

## A9DA / bA:7158 Missing end mark in the script of the rocket
Code (OBSERVED): the fourth duration is $04, not $84, so the pointer bytes would be read as a frame.
Effect: none. eshot3_rise (A247) never calls obj_animate; only the first picture ($F8) is shown until the burst script replaces it (OBSERVED in the listing; the snapshots of the rocket show one picture).
Certainty: data error proven, effect refuted. Fix: bA:7161 04 -> 84

## A15D Shot type 6 points to a state table
Nobody creates type 6 (OBSERVED in the listing; not seen in the stages 0-6). Certainty: harmless.

## Remarks
- ACF9: the shield gunner's own hit test requests no score, so he gives no points; every other soldier gives 500 (listing).
- B441, B1B4: a foe that throws the lobbed shot keeps +5 = 0, so it throws only once per crossing (OBSERVED, forced view $0B). View $0B is the last leg before the boss in both bases.
- B823-B82A, BD30-BD37: the list counter would wrap and write behind the last record if two more foes shared a position after the records ran out; the lists never do that. An entry is lost when no record is free; not seen.
- B378: the second place of the second man is $66, the mirrored table has $62.
- A3A8: second call of penalty_shots in the same frame; it finds the records in use.
- BD5B: spawn_v_get_x hands a position as foe type to foe_new; the caller sets type 0 afterwards.
