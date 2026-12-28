# Suspected bugs, fixed ROM $C000-$CFFF (items and weapons)

"Forced" = an item record or a position was written into a running game (saved states of a natural run) and the code ran on from there. The fixes marked "tested" were
patched into the ROM image in memory and the same situation was run again.

## CD19 Knife or dynamite lost down the shaft of mission 2 stays counted as loose
Code: `LDA #$12 / STA $1B,X / CLR ,X`: at surface 4 the record is freed in mission 2 (index 1), without `DEC item6_free_n` ($0E37) or `DEC item5_free_n` ($0E38).
Intended: every other way out counts down: item_vanish (BEEB, knife), item5_explode (C9A1), item6_hit_effect (C687), item_remove_offscreen (b5:6ABA).
Effect in play: an enemy throws a knife (dynamite) only while the counter is 0 (b5:694C, b5:6959), and a second loose one is deleted (b1:5C70). After one loss enemies
never throw that weapon again; nothing resets the counter at the next mission (a counter set to 1 was still 1 after 5000 passes, across the change to mission 3).
Forced: a knife that fell on the conveyor was carried to the shaft; $0E37 stayed 1. Box and drum have no such effect.
Certainty: proven; not seen without forcing (nothing landed on the conveyor in the AI runs).
Fix: `CD17: 26 07 -> 20 07` (tested): the item falls down the shaft in state $0A and item_remove_offscreen frees and counts it.

## CD71 Dynamite that falls into the water stays counted as loose
Code: surface 5 sets state $0C; item_vanish (BEC0) ends with `CMPA #$06 / BNE / DEC item6_free_n`: only the knife is counted down.
Intended: the same for kind 5 and $0E38, see item5_explode.
Effect in play: as above for dynamite: after one stick in the river of mission 3 no enemy throws dynamite any more. Forced: thrown stick into the water, splash, $0E38 stayed 1.
Certainty: proven; forced.
Fix: none of the same size found (item_vanish has no room for a second counter).

## CC9A Dynamite blinking in the hand jumps out of it at a wall, and the player keeps an invisible weapon
Code: item_move and item_next_state skip only the states 0 (held) and 5 (rest). The blinking state $10 of item5_held is also "in the hand", but gets the map test and item_check_wall:
a contact in X sets state 7 (rebound). The holder is not told: +$21 = 4 and +$41 stay, and b7 of the item's +$16 stays set.
Intended: state $10 treated like state 0.
Effect in play: stand close to a wall (8 pixels) with the stick in the hand: after 64 frames it flies backwards out of the hand, burns on the floor and explodes there, while the player
keeps the carrying poses and can pick up nothing until the "throw" with the empty hand. Forced at the concrete block of mission 2 (player X $05C2): state 7 at pass 80, player +$21 = 4 for the rest of the run.
Without the wall the stick explodes in the hand and the explosion makes the player let go.
Certainty: proven; forced.
Fix: none of the same size found.

## CC9A Hit mark of a knife turns into a flying piece of garbage at a wall
Code: item6_hit_effect sets the sprite type +1 to $20 for the 4 updates of the burst. item_check_wall may replace state $11 by 7 in the meantime; the type is never set back to $0F,
and the record goes on as a knife (7, 8, 5) with knife poses of sprite type $20.
Intended: states $11 (and 4, the explosion) should not be subject to the wall.
Effect in play: a knife that hits somebody who stands directly in front of a wall leaves a flying block of wrong sprites that then lies on the floor. Forced: seen on the screen; the item also stays
counted in item6_free_n and can be picked up.
Certainty: proven; forced.
Fix: none of the same size found.

## CD0A Items are carried away by the closed trap door in front of the throne (mission 4)
Code: `CMPA #$04 / BEQ gap / CMPA #$07 / BNE exit`: surface 7 sends the item into state $0A. The floor is still there, and state $0A has no landing (CC30, CBF5), so the item glides
4 pixels per update to the side it faces, along the floor.
Intended: only when the trap door is open: map box type 7 is meant to work only while $0AF8 says so (b4:426E), and nothing in the game opens it on purpose (b3:7261, state 6 of the ending is never set).
But $0AF8 is also the low byte of the second entry of lift_enemies ($0AF5): the lift waves of mission 2 leave $045E, $04B3 there, and $B3 has b7 and b0 set and b6 clear = open.
Effect in play: seen in a natural run: $0AF8 = $B3 from mission 2 to the end, surface 7 reported for enemies in mission 4. People are not affected (no routine asks for 7). Forced: a bat that
came down at X $1A44, Y $90 slid 2 pixels per frame to X $1B48 and out of the world.
Certainty: proven (code and RAM); sliding forced.
Fix: `CD0A: 81 07 -> 81 04` (tested: the bat rests where it lands).

## C44C A rock kicked over an edge vanishes in the air
Code: item3_fall: `INC $19,X / CMPA #$04 / BCS / CLR ,X`: the record is freed after 4 updates.
Intended: the drum (BEBB) and the box (C1A8) only set the pose, fall and rest below (CC63). The lines look like a copy of the routine for the removed state $12.
Effect in play: rocks lie in sections 3 and 4 of mission 3, those of section 4 on a ledge (Z $130). Forced: kicked to the left from X $12A8 the rock leaves the edge at $128B and is gone after 8 frames, 6 pixels lower.
Certainty: likely (it could be meant to get rid of the rock).
Fix: `C44C: 6F 84 -> 12 12` (tested: it falls to the floor below and rests, Y + Z right on the slope).

## CB74 Item that faces left disappears before the end of the conveyor
Code: item_belt_probe_dx holds negative X offsets, so that the only probe is behind the item. col_map_check mirrors the offsets when +3 is not 0 (b4:4030), the motion is always toward +X.
Intended: the probe behind the item in the direction of the belt, whatever its facing.
Effect in play: facing left the probe is 32 (24) pixels ahead: forced, a box was removed at X $085A, on the middle of the belt; facing right it goes to the end.
Certainty: proven; forced.
Fix: none of the same size found.

## C035 Items creep on the conveyor at a quarter of its speed
Code: `LDA #$04 / STA $0E,X`: 0.5 pixel per update = 1 pixel in 4 frames, for box, rock, knife, bat, dynamite and whip.
Intended: the drum has $10 (BD1E) = 1 pixel per frame, exactly the speed of a player on the belt (measured: X $082E -> $0838 in 10 passes; the box needs 40).
Effect in play: visible when something lands on the belt: it slides back against the belt and the people on it. Forced.
Certainty: likely (the drum, the only one with the right speed, does not exist in mission 2).
Fix: `C035: 86 04 -> 86 10`, the same at C2E3, C550, C712, C847, CA7A (tested for the box).

## Remarks
- C222, C565, C68B, C727, C7AE, C85C, C9EA, CA8F, CB19: routines of state $12 never run, CD19 sets the state and frees the record in one go.
- C60A: item6_expire (a loose knife blinks and goes) is complete, but nothing sets state 3 for a knife.
- C178, C433: landing states of box and rock have no way in, both bounce.
- C55F, C721, C856, CA89, CC1A: fall from an edge for small weapons: not reached, they never slide.
- CB14, CB19: pose $0B (coiled, in the hand) for a loose whip instead of $16; not reached.
- CD28, CD36-CD44: compares without effect. CD7C: reserves 15 bytes of stack, uses one.
- CEA2: the hiding test compares the whole type byte, the table lookups use b5-b0 only; no holder type has b7 or b6 set.
- b0:7AE3 (not in this range): `STA $34,Y` for an item, whose record is only $21 long: the byte is +$13 of the next item. No effect seen, +$13 of items is not used.
