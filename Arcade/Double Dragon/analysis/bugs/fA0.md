# Suspected original bugs, main CPU $A000-$AFFF

## A0B6 Held enemy measures the distance to the other player with his depth
Code: `$A0B4 LDD +4,X / SUBD +6,Y`: X position of the held enemy (type 3) minus the DEPTH of the player who is not the holder. The result must be below 28 pixels and gives the side.
Intended: `+4,Y`, the X position. The test before it ($A09A) already compares the depths +6 with +6, and the same kind of test at $ABD3 uses +4 with +4.
Effect in play: only in a two player game with an enemy of type 3 held from behind. The enemy should kick the second player who stands in front of him; he does so only if his X happens to lie within
28 pixels of that player's depth (about $0E0-$150), which is possible in mission 1 only, where type 3 does not appear. Measured with all enemies forced to type 3 (9000 passes, seed 3): the test was
reached 3 times, passes 877-881; enemy X $00F7 looking left, player X $00DD: 26 pixels, right side, a kick was due, and none came. So in the shipped game this kick practically never happens.
Certainty: proven (code), effect measured with forced types.
Fix: A0B6 A3 26 -> A3 24

## A675 Falling player does not notice special floors
Code: `$A672 LDA col_floor2 / ANDA #$0F / BEQ` "not landed".
Intended: `ANDA #$F0`. The collision code reports the surfaces 8-$0C in b7-b4 of this byte (b4:44F7, bit $80 shifted by the probe number 0-3), b3-b0 are never set. The sister routines $8FDC (player jump),
$8D87 (edge), $AC89 and $AD2C (enemy jumps), b1:5F25 (knock-down) all use $F0.
Effect in play: a player in state $11 or $0F who falls onto a box of surface 8, 9 or $0A (b4:5818-$58D9, second half of mission 2: stacked boxes, conveyor, lift) should stay in the falling state, without
control, until he slides onto normal floor. Not observed: in 17600 passes (missions 1 and 2, two players) the test ran 891 times and never with a special floor; a forced fall near the boxes landed on normal floor.
Certainty: proven (code), effect open.
Fix: A675 84 0F -> 84 F0

## A3F7 Letting go of a held enemy stores the flags in the wrong record
Code: `$A3F2 LDA +$16,Y / ANDA #$F9 / STA +$16,X`: the hold flags of the enemy are cleared and written to the player.
Intended: `STA +$16,Y`; the block before it ($A3EA) has just done the player, and $9F2D-$9F32 does the same pair of blocks with ,Y.
Effect in play: none seen. An enemy never gets b1 or b2 of +$16 (they are only set for players: $92A3, $9ED2), so there is nothing to clear and the player receives 0.
Certainty: proven (code), no visible effect.
Fix: A3F7 A7 88 16 -> A7 A8 16

## AC1D Jump of type 3 is refused by a carry that means something else
Code: `JSR b5_item0f_hit / BCS go on / state 0`. The routine (b5:68A2) returns no result; its carry is that of `CMPA #$0F` when an item is touched, or the 0 left by the LSLA at $A904.
Intended: probably "not hit by a bullet -> jump, hit -> stop", with a result that got lost. Now it jumps only when an item of kind 0-$0E is touched; when a bullet hits, state 0 overwrites the hit reaction.
Effect in play: none, attack 2 is only planned in mission 1 and type 3 does not appear there. Forced (all enemies type 3, 6000 passes): 5 starts, all refused. Forced with a touched item: a proper jump.
Certainty: likely (the intention is a guess).

## Remarks
- $A9B6: a punch with the other hand starts with picture $14 instead of $15, the first entry of that row in $AA72 is never shown. One picture, not noticeable.
- $A606: a fall towards the back (heading up) moves to the right at 1.5 pixels per frame, a fall towards the front (heading down) goes straight.
- $A839: the third height threshold and picture of each record at $A84C can never be used, the second threshold is always 0. The facing change (+8) is 0 in all records.
- $A79A: climb_users_2 is counted down for enemies that came through AI mode $0F, but never up; nothing tests it. The list at $0E0F is always empty.
- $A18D: phase 4 of the struggle (gentle release) is complete with pictures, but no code starts it.
- $AB35, $AB39: states 6 and 8 are tested here although the table at $AB76 has refused them before.
- $A2F0, $A8AA: the stub at $A8A4 returns a carry that nobody uses.
