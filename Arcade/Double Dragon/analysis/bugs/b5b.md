# Bugs in b5:6000-7FFF (HUD, item contact, enemy control)

## b5:67F7 Player 1 gets the points when player 2 hits an enemy with an item
Code: item_hit starts with `LDA $34,Y / ANDA #$93 / STA $34,Y`, which clears the thrower bits b6 (player 1), b5 (player 2), b3 and b2 of the item. Later
`LDB $34,Y / BITB #$20 / BEQ / LEAX $5E,X` ($6848-$6852) asks b5 to choose the player who gets the points. b5 is always 0 there.
Intended: 200, 500 or 800 points for the thrower; otherwise the test and the LEAX to player 2 make no sense.
Effect in play: with two players all points for thrown and kicked items go to player 1. $6852 is executed in none of the coverage logs. Forced with W_THR in
tools/mame/chk_thrown.lua (item record marked as thrown, hit left to the game): bits $25 (player 2) twice and $45 (player 1) once, player 1 got 200 points all three times.
Certainty: proven.
Fix: b5:67F7 84 93 -> 84 B3 (b5 survives until the next throw; the throwers $9884 and $9A1C clear it before they set their own mark). Tested with the
changed byte in the same forced run: player 2 got his 2 x 200, player 1 his 200. Not tested in a long game.

## b5:6CB3 The height of the enemy destroys the AI mode when it climbs a fence
Code: B is the later AI mode and its low nibble the index of the list of climbers. `CLRB` ($6CA7), then for surface 2 `LDD <8,X` loads the height for two compares
and leaves its low byte in B; $6CDD stores that B, $6CDF uses `ANDB #$0F` as index into climb_users, $6CF4 writes it to +$38.
Intended: a fixed value like the other surfaces (0, or $80 for surface $0F). Perhaps 1: the limit is index + 1, and climb_end (b1:4FD2) and $A79A keep a second
list with climb_users_2 ($0E0C), which no code fills.
Effect in play: as long as the low nibble of the height is 0 the index is 0, and only 0 or $80 is stored (found in play by another analysis; my own three runs did not
reach $6CB3). With another height a byte up to 15 behind climb_users would be counted up.
Certainty: the overwritten register is proven, a visible effect is not known. The intended value is open, so no fix is given.

## b5:6EE5, b5:6F2C Squared distance without the carry
Code: `dx * dx + dy * dy` with `ADDD ,S`, then only the high byte is used. For dx below $40 and dy of $F8 or more the sum can exceed $FFFF.
Intended: a far enemy sorts behind the near ones; the wrapped value makes it one of the nearest.
Effect in play: not seen. No overflow in any of my runs (9442 sums in a whole game with two players, 33000 passes, and about 2000-3700 in each of the others).
Certainty: arithmetic proven, reachability open. No fix of the same length found.

## b5:72E9, b5:733B Item counters lowered without a test for 0
Code: `LDY A,Y / DEC ,Y`. The sister routines $6AB6, $6DC8 and $6EC0 have `TST / BEQ` in front of the DEC.
Intended: the same test. A counter of 0 would become $FF and block that kind of item (limit tests are "2 or more", "1 or more").
Effect in play: not seen; a write above $7F to $0E37-$0E3B was logged in no run except by the RAM test.
Certainty: open.

## Remarks
- b5:6E00 `ANDA #$F7 / STA $4C,X`: A holds the state, not +$4C, so the status of the player becomes the state number (6 seen). Probably a missing load. No effect seen, he dies at once.
- b5:686E `STA $16,X` in the branch for a carried knife writes to the object that was hit instead of the item (,Y). Never reached: both callers leave when the item is carried.
- b5:6905 The test of b6 (in the air) has two branches to the same place. $68FF sets a bit that is set already.
- b5:6D06 `TSTB` after `ANDB #$0F`: always 0 in play, so +$31 b3 is set for fences too.
- b5:6E16 `LDA #$0A / BNE` always branches.
- b5:6B23 All eight chances of the machine gun are 0: the random number at $6AFD has no influence.
- b5:69A3 The case "attacks already" cannot occur, the state is 0 or $10 there.
- b5:724C The fourth flash of the GO sign is erased in the pass in which it is drawn; only its sound is heard.
- b5:608C hud_draw prints fields 0 and 1 but not 5 (score of player 2). No bug in play: the text layer is not cleared between missions, and pictures at the start of
  mission 2 show the right score (5980).
