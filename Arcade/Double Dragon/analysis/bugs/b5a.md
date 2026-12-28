# b5:4000-5FFF: enemy attack choice, player placement, grabs, stage items

Measured with `tools/mame/watch.lua`; "pass" = one main loop pass. Items are updated in every second pass ("call").
Missions are the RAM values 0-3.

## b5:5E3C stone block 0 of player 2 never frees its slot
- Code: `LDA ,Y / ANDA #$1F / CMPA <$1E,X / BEQ / LEAY 1,Y / CLR ,Y` looks for the slot of trap_req that holds this block. It compares only the number, not b6 "running".
  An empty slot 0 is $00 and passes for block 0. If player 2 owns block 0 (slot 1 = $40), slot 0 is cleared and slot 1 keeps $40.
- Intended: free the slot that is running with this number. b5:57C5-57F1 tests b7/b6 before it compares numbers.
- Effect in play: from then on player 2 gets no blocks (b5:57F3), and block 0 is out of use for player 1 too (b5:57DD). Player 2 in the corridor of mission 3 is not attacked from
  the wall any more. Seen by itself with 2 players, seed 3, K_MISSION=3: request at pass 865, trap_req = 00 40 from pass 920 to the end of the run (pass 9000);
  all later blocks belonged to player 1. Block 0 is chosen for a player at x $15E8-$15F7 (nearest block on his left), near the entrance.
- Certainty: proven.
- Fix: test slot 1 first with its running bit: no room in place. The compare with b6 fits when the value is kept in the item as $40+n: `B5:5923 C4 1F -> C4 5F` and `B5:5E3E 84 1F -> 84 5F`
  does not work alone, because b5:5925 stores the same B that indexes trap_items three times shifted: B = $40+n shifted left by 3 loses b6 ($40 * 8 = $200, 8 bit), n * 8 stays correct.
  So both changes together (one byte each, +$1E of the item = $40+n) are right as long as nothing else reads +$1E of kind $0B. Not tested in the game.

## b5:5725 stone blocks: the harder the game, the fewer blocks
- Code: tmp0 = 7, tmp1 = 4, `JSR chance_roll / TSTA / BNE b5_loc_5705`. chance_roll answers $FF ("yes") with a chance of (level + difficulty + 1) / 8. Here "yes" leaves the routine.
- Intended: probably a block on "yes", as b5:51AC does with the same routine (`BNE` = attack); all other uses of the difficulty in the enemy code make the game harder.
  Against it: b1:5B73 (random switch to state 4) also acts on 0, so the author may have read the answer as "miss" in both places.
- Effect in play: chance per throw (one in 32 passes for each player) 3/8, 2/8, 1/8, 0 for easy, medium, hard, hardest. Measured with K_POKE="55=..", 2800 passes in mission 3:
  difficulty 0: 62 of 175 throws passed; difficulty 3: 0 of 175, no block at all in the corridor. On the hardest setting the trap does not exist.
- Certainty: effect proven, intention likely.
- Fix: B5:5725 26 DE -> 27 DE (BNE -> BEQ; 5/8 to 8/8).

## b5:5DB9 roller of the conveyor belt turns 8 times too fast and stops now and then
- Code: `INC <$19,X / LDA <$19,X / CMPA #$08 / BCS` next picture when the timer has reached 8, but the timer is not cleared.
- Intended: 8 calls per picture. Every other animation reloads its timer when the picture changes.
- Effect in play: first picture change after 8 calls, then one in every call (each second pass) while the timer runs from 8 to 255, then a stop of 8 calls.
  Logged in mission 1: changes at passes 12453, 12455, 12457 ... 12947, then 12965, 12967 ...
- Certainty: proven (missing reset); that the speed was wanted is possible, the stop is certainly not.
- Fix: B5:5DBF 81 08 25 0D -> 84 07 26 0D (ANDA #$07 / BNE: a new picture every 8 calls). Not tested in the game.

## b5:5DFD breaking wall: slot 0 is read for the wall of slot 1
- Code: `LDA ,Y / ANDA #$0F / CMPA <$1E,X / BEQ / LDA ,Y / ANDA #$0F / STA ,Y`, then the bit of wall A is set in wall_broken. The second `LDA ,Y` reads the same byte again.
- Intended: slot 1, as b5:5E45 does with `LEAY 1,Y`.
- Effect in play: slot 1 keeps b6 "running" for ever, and the bit of the wall in slot 0 is set instead of its own. Logged in mission 0: wall 1 broken at pass 2807, wall_broken = 01 (wall 0),
  wall_break_req = 00 41. Mission 3: walls 2 and 4 broken, wall_break_req = 02 44, wall_broken = 01 instead of 05.
  Nothing is seen on the screen: b6 also keeps bank 0 from starting the wall again (b0:58CD, b0:5A7E) and lets b0:5B5F redraw the hole all the time.
- Certainty: proven, without visible effect.
- Fix: none advised. Clearing slot 1 alone would lose the hole in mission 0 when it scrolls out and back (b0:5B2F draws only running walls there), and in mission 3 a second bit in wall_broken
  would meet the counting fault of b0:5B33.

## b5:4E79 move against a climbing target: no columns for item codes 6 and 7
- Code: `LDA <$21,X / LDA A,Y` in rows of 6 bytes (codes 0-5); code 6 = boulder, 7 = whip exist too.
- Intended: 8 columns, or codes 6 and 7 treated like 3 and 5.
- Effect in play: the byte of the next row is taken. Type 9 with a boulder uses the jump kick or the punch instead of the throw, type $0A with the whip the punch. Type $23 with a boulder and a target $10 or more
  higher reads the pointer behind the table: move $4F. Forced with K_SET (type $23, code 6, climbing target): +$1E = $4F, state 7 was entered 6 times in 300 passes, the enemy stands there while the delay read
  from outside the table b5:751F runs and then gives up; no crash seen.
- Certainty: proven in the code. $4F cannot happen with the enemies of this ROM: in mission 2 type $23 stands only at x $913 and $961, the boulders begin at $1098. The harmless cases need a boulder or whip
  carrier below a climbing player; not seen.
- Fix: none in place.

## b5:53FF item in the hand of a respawning player is freed without reducing the counter of its kind
- Code: clears the item record, holder and pointers. b1:60B2 does the same for enemies and also decrements item0_n, item3_n or item4_n.
- Intended: probably the same here.
- Effect in play: a later part of the mission would place one barrel, boulder or crate less (limit 2, b0:7942). Never executed, also not in a run with 84 respawns: falls and hits drop the item before.
- Certainty: open (only the difference in the code is proven).

## Remarks
- b5:4415 the counter-attack of the boss turns him left whenever the target looks away, never right. It should depend on target_side. Not reached in play (needs attack 8 at an idle boss).
- b5:55CF the attempt to hold the other player can never succeed, b5:55FD refuses types 0 and 1. Two instructions of leftover function.
- b5:5337 with player 2 alone X is not set before `LEAX <$5E,X`. The routine has no caller.
- b5:56CC compare with $20 is made useless by the compare with 8 behind it.
- b5:4100 the random column has no effect, all columns are equal. b5:42FE CLRB, b5:43ED, b5:43FB, b5:579B, b5:5B56: no effect.
- b5:4F91 rows are too short for some moves (types 3-9); the next row or a pointer is read. In play this is always $20, except types 6 and 7 throwing a heavy item at a held player: $50.
- b5:4DE8 the forbidden place at x $1760-$18EF is tested in all missions; only mission 3 has such an x.
- b5:53AC with the camera in the first 32 pixels of the world the tests for right side and lower edge are left out too. No effect, nobody can fall there.
- b5:5CDF, b5:5D26 the lift writes the sound latch directly and so is heard in attract mode as well; the attract demo does not get that far.
- b5:5DDC, b5:4421-44DF, b5:4458, b5:5321-5378 and the vectors marked "no caller" are leftovers; the second half of b5:56EF is a copy.
