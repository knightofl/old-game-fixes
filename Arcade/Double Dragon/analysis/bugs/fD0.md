# D000-FFFF: suspected original bugs

No bug with a visible effect in normal play was found. Three tests are wrong as written; their data hides it.
Runs: 37000 passes with two scripted players through all four missions (seed 3), RAM recorded every pass.

## E1C8 / E1DE maximum player distance tested for "equal"
Code: `CMPD #$0080 / BNE loc_E1D0 / LDD #0 / STD view_vx`; the same for the depth with `CMPD 2,S / BNE loc_E1E6`.
Intended: probably "at this distance or more, do not scroll"; at 129 pixels the stop is lifted again.
Effect: small. From 129 pixels on the view can go on until both players are in opposite scroll bands (64 and 192), where their votes cancel
out: at most 15 pixels. $8CE9 keeps both players between $30 and $C1, so nobody leaves the picture. In the run the X stop was active in 138
passes. X distance above 128: 27 passes, the view moved in 1 of them (pass 4176, a player thrown out of a hold, put back in the next pass).
The depth limit was never reached (largest distance 84, limit 127; mission 3: 28, limit 32).
Certainty: likely (the code does this; that ">=" was meant is inferred).
Fix: E1C8 26 06 -> 25 06; E1DE 26 06 -> 25 06 (BNE -> BCS). Not tried in the game.

## E470 / E556 reversed limit test when the view enters the next screen to the right or above
Code: `CMPD $0F,S (left limit of the new screen) / BHI refuse`; upwards `CMPD $0D,S (lower limit) / BHI refuse`.
Intended: refuse a position BELOW the lower limit. The other direction ($E57C and its sister for X) and the cross axis ($E47A) do it right.
Effect: none. The view moves by one pixel and arrives exactly on $xx00, and the limit of every screen it enters is 0, so the values are equal.
At a speed of two pixels it would arrive at $xx01 and stick at the border. Neither refusal ($E481, $E551, $E568) occurred in the run.
Certainty: proven as code, without effect with this data.
Fix: E470 22 0F -> 25 0F; E556 22 10 -> 25 10 (BHI -> BCS). Not tried in the game.

## E9A3 region compare reads the wrong record
Code: `STB view_region / CMPB 3,X / BEQ done`: X points to the record BEHIND the current one, and +3 is its palette set, not a region number.
Intended: leave when the region has not changed (view_region_old, written at $E9C8 and never read, was probably meant).
Effect: none. No entry of the table makes the compare true, and $E9B4 compares the palette set properly.
Certainty: proven as code, without effect.
Fix: none needed.

## Remarks
- EED5: row 5 of sprite set 0 has the pointer $0000: the loader copies RAM $0000-$001F as colours. No object of mission 0 uses the row (types 3 and $1C do not occur there).
- EDDE: the palette patch for the gate boss writes palette RAM during the picture, not through the queue: one frame can show mixed colours (not looked at in pictures).
- EC5C: entry 0 of the screen numbers of mission 3 is $2C instead of 0. Never asked for: an empty map byte counts as mission 0.
- E92E/E933: `ANDA #$01` twice.
- E2F6, E3C1: positions stored in the vote records that nobody reads.
- E755-E75B cannot run: the screen border test at $E73E always comes first.
- E40F, E4F5 (view below 0) cannot run: scroll script and limits stop the view before.
- E06C, F8F5, F95A, F9EC, FAFB, FBFC, FD6C: left over bytes, each equal to the low byte of its own address.
- 27 call stubs have no caller (marked in the notes); E0F6, E7F1, E8BD, E8C8, E955, E965, E969 are routines without a caller in use.
