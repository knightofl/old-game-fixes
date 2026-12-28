# Suspected bugs, bank 1 $4000-$53FF

## b1:4A3C Detour of an enemy lasts 1-3 steps instead of 16, 8 and 2
Code: `LDY #detour_times / LDB A,Y / STA $54,X`. The table value goes to B and is thrown away (`LDB <difficulty` follows); the index A is stored as the number of calls.
Intended: `LDA A,Y`. The table b1:4A76 (24, 16, 8, 2) has no other reader. After the random turn (every fourth detour in a row) A holds the random number & $8F, so the count
becomes 0-15 or 128-143 (0 counts as 256) and the table would be read behind its end; entry 0 (24) was clearly meant for that case.
Effect in play: an enemy who meets a wall steps away 1-3 times and comes back at once, or rarely walks off for a long time (it stops earlier when the target is within 20 pixels in x
or 20 and more away in depth). Measured (AI play, 14000 passes): 25 detours started; the ones logged stored 1, 2, 3 and, after the turn, $0F.
Certainty: proven (code), visible effect small.
Fix, both parts: `4A28: 84 8F 1F 89 C4 0F 4D 2A 01 50 EB 0D E7 0D -> 1F 89 C4 0F 4D 2A 01 50 EB 0D E7 0D 4F 12` (the mask is not needed; CLRA + NOP at the end give index 0),
`4A3A: E6 A6 -> A6 A6`. Not tested.

## b1:4BC2 Ambush: height of player 1 is compared when player 2 has passed
Code: `CMPD p2_x / BCC wait / LDD $08,X / CMPD p1_z`. The branch for player 1 just above does the same with p1_x and p1_z.
Intended: p2_z ($0408).
Effect in play: only matters if one of the players is exactly as high as the entrance ($0170, $0163, $0150, $0143 or $00F0; the ground is $0100): then the enemy gets up (state 4) instead of leaping,
or leaps although player 2 stands at its height. Never seen (3 ambushes in 14000 passes, all with a leap).
Certainty: proven, practically without effect.
Fix: `4BC2: 10 B3 03 AA -> 10 B3 04 08`

## b1:4ADA Mode $0F: the enemy always follows player 1 down the ladder
Code: `LDY #player1 / LDA ,X / ANDA #$C0 / BNE skip / LEAY $5E,Y`. X is the enemy that is just running, so its b7 is always set and the LEAY for player 2 is never done.
Intended: `LDA ,Y`: take player 2 when player 1 is not in the game.
Effect in play: with player 2 alone the partner is the unused record of player 1; climb_enemy_follow then goes by its old height. Mode $0F did not occur in any run
(mission 2 section 1, cam_x from $1100 on, and an enemy that fell off a ladder before).
Certainty: proven (code), effect not observed.
Fix: `4ADA: A6 84 -> A6 A4`

## b1:49D0 Enemy that flees with a whip does not take it along
Code: `LDA $21,X / CMPA #$07 / BCC clear / LDU $41,X ... clear: STA ,U / STD $1F,U / STA $16,U`. For item code 7 the branch skips the LDU, so U is still the U of the caller.
Intended: only the counting should be skipped, as in the sister routines b1:6098 and b5:6D99, which load the item pointer first.
Effect: 0 is written to $0EFF, $0F15, $0F1E and $0F1F (U was $0EFF in every logged call), the record of the whip stays in use, marked as carried by an enemy that is gone. Needs a type $0A
enemy that flees after the end of the boss; not observed.
Certainty: proven (code).
Fix: `49D0: 81 07 24 16 EE 88 41 -> EE 88 41 81 07 24 13`

## b1:49DB Wrong item counter lowered, and no test for 0
Code: `LDA $21,X / LDY #item_count_offsets / LDA A,Y / ... / DEC ,Y`. The index is the item code. Table: codes 0-6 -> none, item6_free_n, none, item0_n, item4_n, item5_free_n, item3_n.
Code 4 is dynamite (kind 5) and code 5 is kind 4 (table b0:6409), so these two are exchanged. b1:60BC reads the same table with the item KIND as index, where 4 and 5 are right but
0 is not counted, 3 lowers item0_n and 6 lowers item3_n. The correct table by kind is b5:734B (`04 FF FF 08 06 02 00`).
Besides, item5_free_n and item6_free_n count only items that nobody carries, so a carried knife or dynamite should not be counted off; here there is no test for 0 as at b1:60C7, and the counter can become $FF.
Effect: a counter at $FF keeps enemies from throwing (b5:694F asks for 0) until it is set right; a counter too low allows one item more. Only for enemies that leave with an item.
Certainty: proven (code), effect in play not observed.
Fix: none in place, both users share the table.

## b1:4F5C Falling off a ladder: kind of leap not set
Code: `LDA #$11 / STA $1B,X`, then direction and facing by the phase; +$4E is not written.
Intended: kind 2 ("off a ladder"): state $11 has a branch for it (b1:4C42-4C5D) that uses the direction just set here with two tables of its own, and no code in the ROM ever stores 2.
Effect: an enemy falls with the kind of its last leap. After a scripted entrance that is 3, with +$4B = 0 now: the jump number and the y offset are read from the bytes before the tables
(in mission 0 jump number $54, far behind the 15 entries, and the word at b1:4D70 = $4D8C is added to y; in the others jump 4 and -16, which is harmless). In 14000 passes only players fell off (3 times; they have their own state $11).
Certainty: likely (the unused branch speaks for it), not seen with an enemy.
Fix: none with the same number of bytes.

## Remarks
- b1:438B `BITA boss_wait_flag`: $09F1 is never written, so the boss gets mode 9 (= mode 0) at every decision. Probably a leftover.
- b1:4589 tests b5 of +$16, which nothing sets; the bit "created with a knife or dynamite" is b5 of +$17.
- b1:474C an obstacle exactly in the eighth call of step 0 marks step 1 as initialised, so the enemy walks in depth, not towards the target, until something stops it.
- b1:47E1 step 2 of the circle does not undo a blocked step as steps 0, 1 and 3 do; the position is then the uncorrected one for one call.
- b1:4853 compares |dy| with $20 although it is below 4 there: never true.
- b1:4923 cam_x - $10 wraps below $10: every enemy would be removed at once. No boss there. Seen only with stage_flags forced in mission 0.
- b1:4B4B row and column of the attack choice use the same bit of frame_count; half of the table is not used, the chance is 1:1 anyway.
- b1:4B43 the third pose of the hold (b1:4B69) can not be reached, the attack comes first.
- b1:4DFF an enemy always has b3 of +$31, so it climbs a fence only straight up and down; phases 4-7 and the table b1:5034 are not used by enemies.
- b1:4FD2 second list of climbers ($0E0C, $0E0F): only taken down, never filled.
- b1:518A the facing taken from the table is overwritten at b1:5193, the table b1:5197 has no effect.
- b1:5246 loads state $0D and does not use it.
- AI modes 5, $0A and $0D are not set by any code.
