# Suspected original bugs, bank 0 $4000-$5834

## b0:435C from 990000 points on every score event gives an extra life
Code: the limit of the next extra life is built by adding `bonus_step_tbl` once per life given, in one BCD byte (10000 points): `ADDA ,Y / DAA / STA 1,S / DEC ,S / BNE`. The carry of `DAA` is ignored.
Delivered setting (30000, then every 60000): the 17th limit is 990000, the next one should be 1050000 and becomes 050000. Setting 1 (40000, every 80000): 920000, then 000000 instead of 1000000.
Intended: no further life, since the score itself stops at 999990 (`$4301`), where the program does look at the carry.
Effect in play: with the score forced to 989800 and 16 lives given ($03EF = $10): life at 990050 as it should be, then one with each of the next 8 score events (990250, 990450, 990650 ...).
Limits seen at $436D: 99, 05, 11, 17, 23, 29, 35, 41, 47. The lives counter stops at 99. Needs 990000 points in one credit, so hardly ever seen.
Certainty: proven (forced score).
Fix: b0:435C A6 61 AB A4 19 A7 61 6A E4 26 F5 EC 61 32 63 -> A6 61 AB A4 19 24 02 86 FF 6A E4 26 F5 32 63
(the sum stays in A; on a carry the limit becomes $FF, which no score reaches; B is 0 already). Tested in memory: one life at 990050, none in the next 8 events; at 870000 the normal limits 87 and 93 as before.

## b0:4067 height is sign extended by the X speed (motion mode 0)
Code: `move_xz` adds the Z speed (+$11) to the height, then tests `LDA $0F,X / BPL` and adds $FF to the high byte of the height. +$0F is the X speed.
Intended: `LDA $11,X`, as move_ballistic does at $4105 with the same fields.
Effect in play: none. The height would jump by 256 pixels per frame when the speeds have different signs, but no living object has mode 0. The routine was entered once in 31500 passes with two players,
and in the runs of the last mission by enemy records whose flags were 0: they had been freed in the same frame.
Certainty: proven from the code, without effect.
Fix: none in place, the test of +$11 needs one byte more (A6 0F -> A6 88 11).

## Remarks
- b0:42CA flip_screen_set can only set b2 of the bank register (`ORB <bank_shadow`): the flip switch turned on during operation has no effect until RAM $3A is cleared. From the code, not run.
- b0:42BC the cabinet switch is tested, both ways load the same value.
- b0:46B4 an object at X -$120 to -$21 counts as visible wherever the camera is. Only possible at the start of mission 0, where the map begins at X 0; not looked for in play.
- b0:5506 the gate of mission 2 is animated twice per frame while mission is below 3: 32 passes for the opening (measured: pass 29670 to 29701), 48 for the gate of mission 3 with three frames. Perhaps not intended.
- b0:4E56 mission 2 has 13 area records; when its last enemies are dead area 13 is loaded, which is the first record of mission 3 (right only, limit $18DE). Seen in play: the limit $1329 is gone and the view moved on to $132B
  before the stage end sequence took over; no visible harm.
- b0:5304 all 8 rows begin with type $0A and only one enemy is created, so the random choice at the door has no effect; the pause between two enemies ($5366) is never used.
- b0:4793 (unused draw_list_add_old) `LDA #7 / BNE` always branches, the test for state 7 behind it is dead. b1:41A2 has it right.
- b0:47F9 (unused speed_x_min_one) `SUBD #0` never sets the carry, so every negative speed becomes -1.0.
- b0:48A7 (unused msg_slot_add_old) `LDB #4` for the step to the next slot destroys the frame count in B; it also searches 8 slots while msg_slots_run handles 4.
- b0:4906 (unused div16_8) compares only the low byte of the remainder: wrong for divisors above $80.
- b0:4DC4 $0B1B-$0B1E are cleared at every mission start and used nowhere.
