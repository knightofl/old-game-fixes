# Bugs in bank 1, $5400-$7FFF
Measured with watch.lua. "Forced" = memory written by K_SET. Long run = K_AI K_KEEP K_WEAK K_TWO, seed 3, 30400 passes, missions 0-2.

## b1:5DA9 A body that faces right jumps out of the picture when it falls into a hole
Code: `LDD B,Y / TST 2,X / BPL 5DB6 / STD tmp0 / (negate) / 5DB6 LDD tmp0 / ADDD 4,X`. With pose b7 clear the shift is not stored; tmp0:tmp1 still holds pose, old tmp1.
Intended: x + shift facing right, x - shift facing left. The six shifts equal the first offsets of the probe records $914A-$9162, which the map test mirrors by facing in the same way.
Effect in play: once in the long run, pass 22251, mission 2: player 1 at x $0BBF, pose $0D, tmp0:tmp1 = $0DFA, so x + $0DFA. Forced: pose $0A x $0062 -> $0AE2, pose $0C x $0062 -> $0CE2;
facing left is right ($8A: $0062 -> $007E, $8C: $0062 -> $0052). The falling body is outside the picture at once instead of being seen in the hole.
Certainty: proven. Fix: b1:5DA9 6D 02 2A 09 DD 00 -> DD 00 6D 02 2A 07 (store first, then test; not run).

## b1:5A84 Enemies always step back from an attack, the random decision has no effect
Code: `JSR far_chance_roll / BEQ 5AC8`. The stub ends with bank5_pop, `STA IO_BANKSWITCH / PULS A,PC`: Z belongs to the bank number, which is never 0 here.
Intended: result 0 = no reaction. The other caller, b1:5B73, has a TSTA before its branch.
Effect in play: the result was 0 in 17 of 41 rolls of the long run; the branch cannot be taken, so these enemies retreat too. Level table b1:5ACC and difficulty have no influence here.
Certainty: proven from the code; the rolls are measured, the different behaviour after a fix was not run.
Fix: b1:5A79 10 8E 5A CC A6 A5 97 01 BD FC 0A 27 42 -> CE 5A CC A6 C5 97 01 BD FC 0A 4D 27 42 (table through U, which is saved and free here; the byte won holds TSTA; not run).

## b1:59F0 The third enemy never joins in while the first one is held
Code: `LDA $39,X / CMPA #$02 / BNE`. $BAC8 sets b7 of +$39 before any state routine runs.
Intended: compare the rank without b7, as b1:43D9 does (`ANDA #$7F`).
Effect in play: AI mode 7 is rare in the runs. Forced rank 2 before $BAC5: A was $82 (998 times) or $80 (1678 times) at b1:59F0, never $02. With $02 forced at b1:59ED the code behind it runs
(b1:5A0C reached 33 times in 9000 passes), but the last step b1:5A2A was not reached. b1:59F4-5A30 and b1:5BF1 are therefore cut off in the original.
Certainty: proven. Fix: b1:59F1 02 -> 82 (not run).

## b1:5CE8 Every object beside the conveyor belt stops the sound effect channel, again and again
Code: `LDA #$FE / STA IO_SOUNDLATCH` for each object that is not on the belt, in each update, in the area with scroll_mode 3 of mission 1.
Intended: probably once, when the belt noise ($0F) has to end. b1:5CCA goes through the attract mode test, this one does not.
Effect in play: 6246 times in the long run, two or three per pass. By the notes of the sound program $FE keys off channel 7 and, by a bug there ($834D), releases channel 6, the seventh voice of the music.
The belt noise was not heard in this run (b1:5CCC not reached), so one object cutting the noise of another follows from the code only. A sound sent in the same moment may be lost: not tested.
Certainty: repeated writes proven, that it is unintended likely. No fix of the same size: leaving the write out would never end the noise.

## b1:5B5B The last enemy of a mission (+$17 b7) reads his duck level from code
Code: `CLRB`, then `SUBB #$02` gives index -2 into b1:5B85: b1:5B83 = $FE, the operand of an ANDCC.
Intended: open; a level of his own, or row 0.
Effect: from the arithmetic, difficulty 0 and 1: the level is limited to 7, he never ducks; 2 and 3: it wraps to 0 and 1, he ducks 7 or 6 times of 8. Not reached in the long run (b1:5B5B: 0).
Certainty: wrong read proven, intention open. Possible fix: b1:5B5B 5F -> 12 (NOP: level of his own type; not run).

## b1:61BA Enemies left behind in mission 3 are not removed
Code: jumps to b1:606E when cam_x >= $1906 and x < $1906. There mission 3 with area_no not 0 goes to b1:60CF, which reads the side byte S+0; this routine never wrote it.
Intended: remove the enemy, as the common part does elsewhere. The area before ends at cam_x $1905 and counts area_no up, so the removal cannot happen.
Effect in play: none seen, b1:61CE was not reached in 9000 passes of mission 3. If it is, the enemy turns to a direction read with a random index.
Certainty: proven from the code, no known effect. No small fix.

## b1:5A8F No attack ($FF) reads in front of the distance table
Code: `LDA $1E,Y / ANDA #$7F / LSLA / LDY #attack_reach_tbl / LEAY A,Y`. With +$1E = $FF (the target has not attacked yet) A is $FE = -2: the bytes at $5AD5 are read, $03 $03, the end of
evade_chance_tbl. The entry is used as distances of 3 pixels, so the enemy practically never retreats, which is right by chance; the $FF for "ignore" is missing in front of the table.
Found by the relocation test: with other bytes in front of the table two player games took another course (pass 4891 and 16152).
Certainty: proven. Fix: none needed.

## Remarks
- b1:5930 (likely an oversight): the merged far list starts with player 1 whoever is next, and the turn goes on from the near list. In 30 of the first 59 rankings of the long run the first far enemy got the player who is further away (or equally far). Alternating the targets itself is intended.
- b1:5D63: the shift for the partner is applied to X a second time (X was not changed). Not reached; the poses of a hold are not in fall_poses, so probably without effect.
- b1:5B74: ducking gets rarer with higher level and difficulty, the reverse of b5:51AF. Intention open.
- b1:5779: mask $0F takes state $15 for state 5; no spawn record uses $15.
- b1:5A5B: attack 9 is tested apart, both ways do the same.
- b1:5E8D: writes the direction of player 1 also when X is player 2; not reached, area_no is 1 at the end of mission 3.
- b1:55DD, b1:5624: free the item record of the boss picture again after b1:5591. An item created there in between would vanish; not seen.
- b1:5CF7: for a player +$4B is the lowest score byte; it never is 4 or 6, all awards are multiples of 10.
- b1:545B, b1:62BC: tables without use.
