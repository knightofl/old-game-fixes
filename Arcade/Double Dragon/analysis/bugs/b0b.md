# b0:5835-b0:7FFF: suspected original bugs

Runs with watch.lua / private probes: missions 1-2 (seed 3, 14900 passes), last mission (seed 5, 7000 passes). "Forced" = set up by writing RAM.

## b0:78B3 / b0:78BA item list of mission 3 does not exist (wild read)
Code: `LDA spawn_mission / LSLA / LDY A,Y (item_place_tbl) / LDB spawn_section / LSLB / LDY B,Y`. The table has 3 entries (missions 0-2). Entry 3 is the word behind it, $7999, which is
the first list itself; its bytes are then taken as pointers: section 0 -> $FFFF, section 1 -> $0004. From there 7-byte records are read out of the zero page until a byte $FF turns up.
Intended: an empty list for mission 3 (a list with only $FF exists for other sections).
Effect: measured (seed 3): section 0 made two items of kind 0 and one of kind 4, stopped at $054D; section 1 made four (kinds 4, 0, 0, 3), stopped at $0487. Kinds and places depend on RAM,
so they differ from game to game; most lie outside the walkable area and are freed later. At most 2 per kind.
Same code with spawn_mission 4 (after the last boss): list at $FF00, ends at $FF07, no item made: harmless.
Certainty: proven, measured. Fix: none with the same number of bytes found (a table entry has to be added).

## b0:6A5E hit set of pose $7F (wild read), used at b0:6ADD / b0:6ADF
Code: `LDY #hit_pose_tbl / LDY D,Y` with D = pose * 2. The table has 127 entries (poses 0-$7E); pose $7F (hidden) reads the word behind it, so hit_set_none is used as a list of sets.
By class the "sets" are $0000, $7796, $784A, $6FF2 and, for types 8 and up, $FFFF.
Intended: hidden objects are replaced by their partner (b0:685C does this for players); enemies are not checked.
Effect: seen in mission 2 (passes 5820-5821) with an enemy of type 8, both as attacker and defender. Set $FFFF: priority = [$FFFF] = low byte of the reset vector = 0, so it is no attack;
its body box pointer comes from RAM $0001, so a hit on the invisible enemy depends on RAM. No hit through it was seen.
Certainty: proven, measured; visible effect open. Fix: none in place.

## b0:610C script of mission 4 after the last boss (wild read)
Code: `LDY A,Y / LDY B,Y` with spawn_mission 4 (b0:5F9A adds 1 during the stage end sequence); section_script tables exist for 0-3. The script pointer becomes $2030, RAM shared with the sprite CPU.
Intended: b0:5F94 excludes only mission 2 area 4; the end of mission 3 was forgotten.
Effect: measured at pass 6630 of a run in the last mission: reads $FF (end mark), because MAME returns $FF while the sprite CPU runs. No enemy. What the real board returns there is unknown;
any other value would create an enemy from random bytes.
Certainty: proven; harmless in MAME, open on hardware. Fix: none in place.

## b0:5B33 wall_holes_draw changes its own loop counter
Code: `LDA hole_index / ADDA #$02 / STA hole_index / JSR wall_hole_draw ... INC hole_index / CMPA hole_index / BNE loop`. The 2 (bit 0 = wall 2) is never taken off again, and only equality with 4 ends the loop.
Intended: number = bit + 2 for the drawing only.
Effect: the picture is right, because only ONE bit of wall_broken is ever set: b5:5DFD reads slot 0 instead of slot 1, so the second wall is redrawn through b6 of its slot. The two faults hide each other.
But if the first wall is 4 or 5 (21 of 32 random cases) the counter jumps over 4 and the loop makes 258 turns in every pass until the end of the area: the last fight runs slower.
Measured (forced pair 4, 2; passes 6100-6400): 431 frames, with the fix 325, that is 1.44 against 1.08 frames per pass.
CAUTION: repairing only b5:5DFD sets two bits; for walls 2 and 3 the loop then draws the holes 2 and 5
(seen in the picture at pass 6300: a third, wrong hole at the right). Repair both together: the picture is right again.
Certainty: proven, measured. Fix (tried in MAME, with pair 4, 2 and, together with b5:5DFD A6 A4 -> A6 21, with pair 3, 2; pass 6300 of the second one looked at):
Fix: b0:5B1F 7F 0A 92 86 01 B7 0A 93 -> CC 02 01 FD 0A 92 12 12
Fix: b0:5B37 02 -> 00
Fix: b0:5B6F 02 00 00 04 -> 04 00 00 06

## b0:5E05 lift_step2_open has no RTS
Code: `... STA lift_door_ctl / INC gate_frame` and then straight into lift_step1_up (b0:5E12).
Intended: every other step routine ends with RTS.
Effect: step 1 sets b4 of gate_flags and gate_timer = 1, so step 3 skips its set-up (b0:5E58-5E63 never runs) and the first enemy leaves the lift 47 passes after the door is open instead of at once.
Certainty: proven as code; that it is a mistake is likely. Fix (not tried; drops the AND, the door is closed and not moving then):
Fix: b0:5E05 B6 0E 16 84 C7 8A 10 B7 0E 16 7C 0A EE -> B6 0E 16 8A 10 B7 0E 16 7C 0A EE 39 12

## b0:7AB3 owner of an item is not left out
Code: `CMPY <$1F,X / BEQ no contact`: compares the item address with energy and damage of the object.
Intended: CMPX <$1F,Y (+$1F of an item = its owner).
Effect: an owner can touch his own item. An owner hit by his own whip was looked for and not seen in 21900 passes; the box of the lash lies in front of him.
Certainty: likely, no effect seen. Fix (not tried): b0:7AB3 10 AC 88 1F -> AC A8 1F 12

## b0:7B05 item_moving_tbl is too short
Code: `LDX #item_moving_tbl / LDA A,X` with the item state; 12 entries (0-$0B), but states go up to $13. States $0C-$13 read the code behind: 34 30 10 9F 0E A6 A8 1B; $10, $11 and $13 give b1 = "moves".
Intended: 0 for a knife that has hit (state $11).
Effect: a thrown knife that has hit one enemy can hit a second one next to it one pass later, also with damage $10. Seen twice in 17 forced throws (passes 961 and 2158). In normal play a
knife in state $11 was seen touching a player (pass 3784); whether that hurt was not logged.
Certainty: proven (forced). Fix: none in place.

## b0:7AE3 / b0:7AF7 +$34 of an item is a byte of the next record
Code: `LDA <$34,Y / ANDA #$FE / STA <$34,Y`; item records are $21 long, so this is +$13 of the next item. object_clear_bits (b0:6386) clears +$13 to +$16 of a new item and with it the bits
"thrown by" of the item before it.
Effect: a flying item may forget who threw it if the next record is filled at that moment; for the last record the byte lies behind the table. Not seen in play.
Certainty: proven as code, effect open. Fix: none in place.

## Overlap tests use the low byte of the distance only (b0:6B7E, 6BBF, 69B0, 69C3, 7D92)
Code: the high byte of the difference is dropped before the compare, so 256 pixels apart count as 0.
Effect: enemies are limited to 48 pixels before (b0:68CF) and players share one picture. Items are tested up to $130 from cam_x: contact at 256 pixels is possible there. Not seen in 21900 passes.
Certainty: proven as code, no effect seen. Fix: none in place.

## b0:61CC a full enemy table loses the rest of the script
Code: `STY spawn_resume`, b5 of spawn_flags on, then b7 = done. Nobody reads spawn_resume or b5; the zone routine (b0:6046) does go on.
Effect: none, 8 records are always enough at a new section. Certainty: proven as code.

## Remarks
- b0:698C: a hidden player 2 is hit through the box of the enemy that holds him; for player 1 (b0:6957) the test is left out.
- b0:61FF: camera relative enemies skip object_reset, so old fields and the old pose of the record stay (seen: +$21 = 2 and +$41 = $077C at pass 2775).
- b0:796B: mission 2 section 4 lists three rocks, the limit is two.
- b0:62C0: test in depth that a BRA jumps over. b0:633E, b0:6EAB: no path leads there. b0:6D64: thrown enemies were to knock over others, no caller.
- b0:6266: a random first state would be read from the zone table. No record uses it.
- b0:6C0D: the entry type $FC would go on one byte too early. No list uses it.
- b0:5CE9: lamp bits b0-b2 of lift_door_ctl have no reader; +$48/+$49 of enemies are written and never read.
