# Suspected original bugs: stage set-up and maps (BE50-C9AB), aiming, collisions, name entry (b0:74F7-7FFF)

Note: the fixes were later built as source edits (analysis/fixes/fixes.txt, tools/fix.py) and measured in fixed ROM sets under runtime/. Results: docs/suspected-bugs.md. "Fix: none" below means: none of the same length.

Runs: tools/mame.sh with watch.lua and analysis/evidence/maps/{touch,touch2,drag,rank,walk}.lua. OBSERVED = literally in the listing or in the running game, INFERRED, UNKNOWN. "Forced" = RAM was written to reach the situation.
No ROM was patched; the fixes are proposals judged from the listing. A changed ROM also needs new checksums (800C / 80E6 test the program ROMs).

## b0:79A2 a protected player who touches the boss object of stage 6 resets the machine
Code (OBSERVED): the frame's tests run in the order hit_shots_soldiers, hit_bullets_players, hit_soldiers_players. The last one first calls hit_boss_players (7975), which on contact branches to body_touch (7939).
body_touch expects U = the enemy touched and tmp54 = enemies left in the loop of 7919. Here both are left over from hit_bullets_player for player 2 (7864):
- player 2 cannot be hit (not in the game, blinking, dying): U = $1540, tmp54 = $0C, because the loop never started. This is the normal case with one player.
- player 2 can be hit: the loop has finished, U = $1660, tmp54 = 0.
A player without protection dies correctly (795F uses only X). With +5 b7 (barrier) 793D-7946 write step $FF, sub step 0 into the record at U and clear b6 of its status, give 500 points, and the loop at 796D goes on from there.
Mechanism of the reset (OBSERVED, touch2.lua follows every instruction): U = $1540 is the first enemy shot. If it is in flight, the next eshots_update runs it with state $FF, and eshot_run_state (A191) reads the word in FRONT of the state table:
- type 1 (thrown by the boss at distance 1A0): word before A196 = 6ED6, the operand of JMP [A,U]. The CPU jumps to 6ED6 in whatever bank is selected (bank A: picture data) and arrives at $8000 one frame after the touch.
- types 2, 3, 4, 5, 8: the word is A191 (operand of the JMP in front): JMP to itself for ever, the watchdog resets the machine. INFERRED from the listing.
- types 0 and $0A have no state table, type 9 finds the address of its picture routine in front of the table (6C2F): no reset. Type 7 (word before F819) and $0B: not examined, they do not occur together with this boss.
Effect in play:
- One player: reset in frame 1013, 925, 1043 (seeds 1, 2, 3 with K_GOD), and with an ordinary barrier of 2047 frames given once by RAM write ($1232 = $80, as an item does): seeds 2 and 3 of 3; in seed 1 the barrier had run out and the player just died.
  All credits and the game are lost. If the first shot record is free: 500 points and sound $27 in every frame of contact, the boss is not hurt.
- One player, further records: 796D goes on with $1588, $15D0, $1618 (shots 3, 6, 9), then the soldiers from $1660 on: these are tested correctly.
- Two players: 500 points per frame of contact (54 touches in 60 s, seed 1), soldier record 0 marked as dying. The loop runs 255 more passes through the RAM; a "status" >= $C0 with fitting bytes gets the same writes: OBSERVED twice at $5868
  (sprite RAM of chip 2) in seed 3. When both players touch, the second starts at $5E60 and continues into ROM (no effect). No reset seen in 4 runs of 60 s.
Can it happen in normal play? The defect is real, but this ROM set hardly offers the barrier in time. The item "B" (variant 5) comes only from the capsules (type 0) at distance 180 of stage 3 and EE0 of stage 6 (enemy lists FCF4; the boxes of types 1-6
give variant type - 1 and type 6 is in no list; soldiers in the bases drop variants 1-4). The three bosses come at 1A0, 800 and CA0 of stage 6, all BEFORE EE0, move with the picture and were gone by about D70 in three runs (forced: not shot down).
A barrier from stage 3 would have to survive the rest of that stage and the stages 4 and 5 in 2047 frames (34 s; it is carried over, 9DB5). So: not reachable in practice (INFERRED). A change of the lists or a protection cheat makes it reachable at once.
Intended: UNKNOWN whether the player should pass unharmed or hurt the boss; as written "the touched soldier dies" cannot be meant for a boss with 28 hits and 5000 points.
Certainty: defect, 500 points and reset proven (protection forced); normal play: practically unreachable.
Fix (a protected player ignores the boss; same length, no other code touched): b0:797D, 13 bytes
  A6 10 81 C0 25 21 F6 1D 40 C1 C0 25 1A  ->  A6 10 B4 1D 40 81 C0 25 1E E6 05 2B 1A
  LDA -$10,X / ANDA $1D40 / CMPA #$C0 / BCS 79A4 / LDB 5,X / BMI 79A4: b7 and b6 of both status bytes are tested in one step, the room gained tests the barrier. The rest (798A-79A2) stays; body_touch is then only entered for unprotected players.

## b0:7C04 player 1 pushed out of the ranking goes on entering a name behind the table
Code (OBSERVED): ranks are 0-7. When player 2 is inserted at or above player 1, the rank of player 1 is raised by one and compared with 9. From rank 7 it becomes 8, so the branch "out of the list" (7C08) is never taken: 8 would need no second push, there are only two players.
Intended: compare with 8: clear the colour of player 1, one player less (the code for it is there).
Effect in play (scores and game step forced, two players, player 1 = 10000 = 8th place, player 2 = 13800): ranks 8 and 3, 2 players enter names. Player 1's name pointer is $1160, behind the table ($1120-$115F), his tile address $2639 is a line below the last entry,
in the KONAMI logo: the stick changes logo tiles, the three letters went to $1160-$1162 as $74 $75 $76 (tile codes of the logo). No name of player 1 is in the table, and the entry waits for him or for the time limit (255 * 8 frames).
$1160-$1167 have no reader (no reference in the listing), the command queue starts at $1170, so nothing else is damaged. Needs: player 1 ends exactly 8th and player 2 has at least the same score.
Certainty: proven (forced scores).
Fix: b0:7C05 09 -> 08 (CMPA #$08).

## C979 pictures of the electric fence change in every frame
Code (OBSERVED): `DEC core_anim_time / BNE draw / RTS`: returns when the timer reaches 0, draws in all other frames, and sets the timer to 16 after each picture.
Intended (INFERRED): BEQ: a new picture every 16 frames.
Effect in play (OBSERVED, stage 1, frames 1761-1777): the first call (timer 1) draws nothing, then every frame the next of 7 pictures; one round takes 7 frames instead of 112. Seen: the two yellow flashes across the floor of a core room. They flicker quickly, which looks right for
an electric fence; the player's contact does not use the picture.
Cost: 80 tiles with colours are drawn in every frame.
Certainty: the inverted test is proven; that the slow version was wanted is only likely.
Fix (only if unwanted): C979 26 01 -> 27 01.

## C22B room value 4 ends the stage
Code (OBSERVED): leaving a cell whose byte in the walking direction is 4 goes to step 3 (end) instead of the next cell.
Effect in play: none. The value 4 is in neither maze (all 704 bytes of both arrays read); the branch C22D -> C25B is never taken, the end comes through boss_dead (C210). Left over from another way to end a base (INFERRED).
Certainty: refuted as a bug: dead test.

## C193, C411, C4D4 type codes of map B are written to ROM addresses 6800-6BFF
Code (OBSERVED): the drawing routines add $2400 to the tile address for the type map. For chip 1 that is $4800, for chip 2 $6800-$6BFF, the bank window.
Effect in play: 3008 such writes in 40 s of stage 0. The window is ROM and only $7000 selects a bank ($6800 + $3FF = $6BFF never reaches it), so they do nothing but cost time.
Certainty: refuted as a bug: harmless.

## Remarks
- C0DB, C170: map B repeats after $300 pixels, but is compared with $308 after 8 was added: correct, not an error.
- b0:77C6: the boss is tested after every soldier that was missed, up to 10 times per shot. The result is the same; the shot is used up at the first hit.
- b0:7AA5: sound_request with a table that maps every number to itself; numbers above $2F would read behind the table, none is used here.
- C5F8: map_type_at in a base returns the h coordinate instead of a type; no routine of the bases uses it.
- C114, C606: unused code without a caller. F2BC / F2E5 / F2A9: stage type 4 is complete but no stage has it.
