# Common enemy helpers (fixed ROM, range C9AC-D598). X = enemy record (middle), 38 slots of $18 at X=$19C0..$1D38
Handler entry (from CD31): X = record, B = state*2 (byte -$0E, signed), A is NOT defined. Return with RTS. Return X unchanged: CFED uses it after the call.
Coordinates: x = -$0D/-$0C (+ fraction -$0B) is the chip's y = MONITOR HORIZONTAL, 0 at the right edge, growing to the LEFT. y = +3 b0/-$0A (+ fraction -9) is the chip's x = MONITOR VERTICAL, growing down.
  So x moves with scroll_y ($10B9) and y with scroll_x ($10B8).

## Record fields (single sprite enemy, layout 0; it owns 2 slots, the second one (+8..+$1F) holds variables)
-$10 status: b0 in use, b1 has a sprite, b2 dying (explosion runs), b3 can be stood on, b4 hit by a shot, b5 hit / killed, b6 can be hit and hurts, b7 on screen (set by CFED). Collisions need b7+b6
-$0F type  -$0E state  -8 sprite byte 0 (code)  -7 sprite byte 1 (colour, sub tile)  -6 word animation pointer  -4 animation timer  -3 facing 0-15 (or b7)
-2 word x speed (8.8 pixels per frame)  0 word y speed  +2 flags: b1 player 2 is the target / made the hit, b2 no score, b3 no death sound, b4 armoured (sound $04, no impact flash)
+3 sprite byte 4: b0 y bit 8, b1-3 size, b4-5 flip, b6-7 code  +4 layout  +5 number of slots  +6 word script pointer OR x acceleration
+8 status of the 2nd slot (1 = reserved, not drawn)  +9/+$0A centre x / y for collisions  +$0D size for contact with a player  +$0F size for shots (0 = none)
+$12 word y acceleration  +$15 timer  +$16 item kind / variant  +$17 item kind handed to the player  +$18 direction to the player 0-15 (aim result)
+$1A hit points (platform kind for CF90)  +$1D script timer  +$1E word: target player record OR speed limit

| addr | name | in | out / effect | destroys |
|---|---|---|---|---|
| CE22 | enemy_spawn | A type, B layout (from FAF3), spawn_x 3B02, spawn_y 3B04, 3B06/07 = type/layout (must be stored too) | C=1 done, X = record, also in spawn_last 3B5D; C=0 no room | A,B,X,Y,10A2; U kept |
| D08B | enemy_damage (D067 drops item, D06D, D073, D07F boss, D085: other sound / death records) | X; b4/b5 of the status | returns if alive. If dead or dying it does NOT return: it plays sound, score, explosion, and returns to the caller of the handler | A,Y,U; B kept |
| CFC9 | enemy_free_if_outside | X | frees all slots when outside the picture; usual last JMP of a handler | A,B,Y |
| CFD5 | enemy_free | X | clears the status of all its slots | A,B,Y |
| D28B | enemy_anim_start | U = bank B list, one pointer per slot with a sprite (status b1) | loads attribute, colour, first timer and code | A,B,U,Y |
| D2C8 | enemy_anim_start_one | U = bank B animation itself, X = slot | same for one slot | A,B,U,Y |
| D2E8 | enemy_anim_step (D2DB: one slot) | X | 10A1 = OR of the flags met this frame: 0 nothing, b7 usually end, 1.. event | A,B,U |
| D20B | enemy_color_start | U = bank B: colour index, frames, colour word, script | starts the one shared colour cycle | A,B,U,Y |
| D244 | enemy_color_step | - | steps the shared cycle, at most once per frame for all enemies; clears 10A1, then flags | A,B,U,Y |
| D38F | enemy_move | X | x += speed -2, y += speed 0 (with fractions) | A,B |
| D388 / D382 | enemy_accel_y_move / enemy_accel_xy_move | X | y speed += +$12 (D382 also x speed += +6), then move | A,B |
| D361 / D343 | enemy_swing_y_move / enemy_swing_x_move | X, limit +$1E | speed += acceleration; acceleration reversed when abs(speed) >= limit; then move | A,B |
| D462 | motion_script_start | U = frames, x speed, y speed, further steps | +$1D, speeds, +6 = next step | A,B,U |
| D474 | motion_script_step | X | next step when +$1D runs out. End: 0, flags, pointer; flag b4 stops x, b5 stops y, others go to 10A1 | A,B,U |
| D480 | spawn_script_start | U = list of (delay, type, dx, dy), ended by delay 0 | +6, +$1D; delay 0 spawns at once. 10A1 as below | A,B,U,Y |
| D48C | spawn_script_step | X | 10A1: 0 waiting, 1 one was spawned, $FF list is over. No free slot: tries again next frame | A,B,U,Y |
| D3BA | target_nearest_player | X | Y and +$1E = record of the nearer player that can be hit, +2 b1 = player 2 | A,B |
| D417 | aim_at_target | X, +$1E | +$18 = direction 0-15 to the target; unchanged when the target cannot be hit | A,B,U,Y |
| D39B | turn_amount | -3 facing, +$18 direction | B and 10DA = shortest signed turn (-7..8) | A,U |
| D4E6 | accel_to_target | X, +$1E | +6 and +$12 = acceleration towards the target, by distance | A,B,U,Y |
| D58D | in_window (D58A: window F4B6) | U = 8 bytes: x min, x max, y min, y max | C=1 inside. Stage types 0-2 test only y, types 3-5 only x. Clears 10A1! | A,B,U,Y |
| D423 | random | - | A | - |
| D4F2 | enemy_score | X | score of the type (F411) to the player in +2 b1 | A,B,U |
| D444 | kill_everything | - | kill_all 3B2C on, clears 6 records X=1930-19A8, player shots and the enemies of 1660 | all |
| CF90 | platform_find | A = x, B = y | A = kind (+$1A) of the enemy with status b3 under the point, 0 = none; Y record; 10A6 = its x speed, 10A4 = its y speed | B |
| C9AC | color_anim_start | U = bank B pointer list, B = count | starts palette animations (2*32 channels at 3B80) | A,B,U,Y; X kept |
| E3F3 | (range e0) set sizes | U = +$0D, +$0F, +$1A | stores them, state + 1, U advanced by 3 | A,B |
All helpers that JMP into bank B leave bank B selected.
