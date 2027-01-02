# Main CPU C9AC-E020: suspected original bugs

Note: the fixes were later built as source edits (analysis/fixes/fixes.txt, tools/fix.py) and measured in fixed ROM sets under runtime/. Results: docs/suspected-bugs.md. "Fix: none" below means: none of the same length.
Runs: analysis/evidence/enemies_a/maze.lua (walks through the bases, logs rooms, spawns and slots). "forced" = memory was changed to reach the situation.
Evidence marks: OBSERVED = in the listing or in the running game, INFERRED, UNKNOWN. No ROM was patched. Fixes are proposals judged from the listing only.

## D51C Weapon box can be hit while it is still above the picture (stage 3)
Code: state 0 of the types 1-6 sets status b6 (can be hit) at once; all guns, capsules and cores do it only inside a window. enemy_finish (CFED) sets b7 (on screen) from the horizontal position alone,
and the centre +$0A used by enemy_collisions (CEC2) has 8 bits. A box at v -$60 ... -$11 therefore has a hit area at v $B0-$FF, near the lower edge of the picture.
Intended: hits only on the visible box, as in D604-D616 (capsule) and D96D-D979 (core).
Effect in play: only stage 3 scrolls this way; its two boxes (h $20 and $18, near the right edge) each catch shots within 12 pixels of that place while they wait above the picture. The shot vanishes with an impact and the hit
sound $15; the box loses one of its 255 closed hit points, which means nothing. Seen twice in one run (frames 1134 and 1182: box type 4 at v $1BD / $1C1, shots at v $CA / $D1). Position of the player and scrolling were forced,
the shots and the hits were not. Five other set-ups of 14-45 s gave no such hit.
OBSERVED: code, early b6, the two hits (set-up forced). INFERRED: the intention. UNKNOWN: how often it happens in normal play.
Certainty: proven. Fix: none of the same length found (b6 would have to be set in D526 after the window test).

## DDD2 Type 1E: first delay not initialised
Code: state 1 (DDDE) counts +$15 down and then gives the armour plate its 12 hit points; neither state 0 nor enemy_spawn writes +$15.
Intended: a delay about as long as the 192 frames of the gun 1D and the core 10.
Effect in play: small. The byte is 0 in the cleared object RAM, and no other user of these slots (digits 29, item 24) writes it, so the plate is safe for 256 frames: seen for all 1E in stages 1 and 4.
If the core of the room dies before the count is over, kill_all removes the plate and the rest stays in the slot. The core needs 192 + 8 + 36 (explosion) = 236 frames at least, so the rest is 20 at most:
the plate at the same place in the next room is then safe for that short time only. Seen in stage 4 with one forced hit per frame on the core: rest 20, the next plate was ready after 20 frames instead of 256.
OBSERVED: code, 256 frames in every room that was not forced to end early, the rest of 20 (forced). INFERRED: 236 frames as the minimum (192 + 8 + 9 pictures of 4 frames), the intended delay.
Certainty: proven, nearly without effect. Fix: none of the same length found.

## CD66, CE19 Rest of the placement list lost when no slot is free
Code: place_screen and place_room clear their request flag first and return at the first enemy that finds no slots.
Effect in play: never. Slots needed (2 each): stage 2 18, stage 5 14 of 26 on chip 1, which is empty at the start. Base rooms: chip 1 marker 2 + at most 8 of 26 (2 were in use in every room seen);
chip 2 digits 6 + at most two plates 4 + one item 2 = 12 of 12. A second item is impossible: the soldier that drops it (foe type 5) comes once per core room (flag 336F, cleared at C972) and none come in other rooms.
OBSERVED: code, lists, slots in use in the running game (rooms were entered with a forced walk). INFERRED: the upper limits.
Certainty: refuted (code is as described, the situation cannot arise).

## D661 Item variants 6 and 7
Code: the capsule takes 3 bits of its start place as variant (D5D3, D5F1), item_pickup_codes (F4E7) and item_tumble_anims have 6 entries.
Effect in play: never. The capsules of the lists give 3 (stage 0), 5 and 0 (stage 3), 2, 0, 1, 5, 0 (stage 6); boxes give 0-5, soldiers 1-4. A capsule placed at xxx110 or xxx111 would read behind the table.
OBSERVED: code, tables, lists; the pictures of the variants 0-5 (forced). INFERRED: no other source of variants.
Certainty: refuted (trap for whoever edits the lists).

## Remarks
- DFCA: stores the third byte of the shot record at -2 (speed) instead of +2 (flags); overwritten at E00B, the value is 0.
- CA9E, CAAD: marks for the distances $6FE and $10FE of stage 6 are set and never read.
- D079, D0CC, D1D4, D206: code without any way in. CA3A: flags in colour scripts are supported, the stage scripts have none.
- DB81: the random delay 0 of an after-explosion lasts 256 frames.
- D94C: no boss_dead here; type 2C, made at DA40, finishes stage 3.
