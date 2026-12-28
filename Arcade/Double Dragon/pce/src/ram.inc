; Variables of the arcade program at their old addresses. The RAM of the PC Engine starts at $2000 (direct page and stack must be there);
; the same RAM is seen at $0000. name+R (R = $2000) is used by hand written code while the hardware registers cover $0000.
; The variables of the port itself are in ddragon.asm, sound.asm and video/data.asm.

tmp0                    = $0000   ; scratch / routine arguments (interrupt code uses them too)
tmp1                    = $0001   ; scratch / routine arguments
tmp2                    = $0002   ; scratch / routine arguments
tmp3                    = $0003   ; scratch / routine arguments
tmp4                    = $0004   ; scratch / routine arguments
tmp5                    = $0005   ; scratch / routine arguments
tmp6                    = $0006   ; scratch / routine arguments
tmp7                    = $0007   ; scratch / routine arguments
tmp8                    = $0008   ; scratch / routine arguments
tmp9                    = $0009   ; scratch / routine arguments
tmp10                   = $000A   ; scratch / routine arguments
tmp11                   = $000B   ; scratch / routine arguments
tmp12                   = $000C   ; scratch / routine arguments
ptr_0e                  = $000E   ; result pointer of the index to record helpers (index goes in at $0F)
tmp15                   = $000F   ; scratch: second index or argument
coin_bits               = $0020   ; coin and service switches just accepted (b7 service, b6 coin 2, b5 coin 1 after the shift at $898D)
credits                 = $0021   ; BCD
nmi_state               = $0022   ; main loop / NMI handshake: b0 frame ready, b1 NMI done, b5 FIRQ running, b7 NMI running
hiscore                 = $0023   ; 3 bytes BCD, the best score so far
hiscore_mid             = $0024   ; second byte of the high score
hiscore_low             = $0025   ; third byte of the high score
in_game                 = $0026   ; 0 = attract mode
player_mask             = $0029   ; b0/b1 = player 1/2 joined, b7 = two player game
cur_player              = $002A   ; index of the player being processed, 0 or 1
cam_spare               = $002B   ; sent to $21FE with the view position, never written: always 0
coin_count              = $002D   ; no instruction uses it by name
nmi_busy                = $002F   ; not zero while the NMI handler does the frame transfer
old_byte_queue_n        = $0035   ; bytes waiting in the unused queue at $0031 (b0:47CA)
mission                 = $0036   ; 0-3
section                 = $0037   ; part of the mission
area_no                 = $0038   ; part of the mission (enemy group and scroll area); not a loop count
bank_shadow             = $003A   ; last value written to IO_BANKSWITCH
cam_x                   = $003C   ; 16 bit scroll position
cam_x_lo                = $003D   ; low byte of cam_x; read with cam_x_frac as an 8.8 value
cam_x_frac              = $003E   ; 1/256 pixel
cam_y                   = $003F   ; 16 bit scroll position
cam_y_lo                = $0040   ; low byte of cam_y; read with cam_y_frac as an 8.8 value
cam_y_frac              = $0041   ; 1/256 pixel
rng_0                   = $0043   ; random numbers: counted by every call
rng_1                   = $0044   ; 24 bit shift register rng_1-rng_3, high byte
rng_2                   = $0045   ; counted by every call as well, middle byte
rng_3                   = $0046   ; low byte
pal_set_spr             = $004B   ; sprite palette set wanted, 0-5
pal_set_spr_old         = $004C   ; set already loaded, $FF = none
pal_set_fg              = $004D   ; text palette set wanted, only 0 exists
pal_set_fg_old          = $004E   ; set already loaded
pal_set_bg              = $004F   ; background palette set wanted, 0-12
pal_set_bg_old          = $0050   ; set already loaded
frame_count             = $0051   ; counts the frames; used for animation and random choices
difficulty              = $0055   ; from DSW1, 0-3 through the table at $8257
old_sound_n             = $0056   ; entries in the unused sound queue (b0:4285)
old_sound_queue         = $0058   ; 4 bytes, only the unused routine at b0:4285 reads them
msg_slots               = $0060   ; delayed or blinking messages, 4 bytes each: message, delay, X, Y argument; room for 8, only the first 4 are processed (b0:4242)
near_p1_n               = $0080   ; number of enemies closer than $40 to player 1; pairs (distance code, enemy index) follow at $0081
far_p1_n                = $0093   ; same for the enemies further away; pairs (|dx|, enemy index) at $0094
near_p2_n               = $00A6   ; as $0080 for player 2; pairs at $00A7
far_p2_n                = $00B9   ; as $0093 for player 2; pairs at $00BA
coin_history            = $01F9   ; start of the coin switch history, one byte of samples per switch
pal_offset              = $0200   ; displacement between the two palette planes, not a RAM variable
draw_copy_old           = $0281   ; object copies of the unused routine at b0:4736, 8 bytes each
draw_list               = $0381   ; pointers of the objects to draw, up to 16 (draw_list_n counts bytes)
draw_list_n             = $03A1   ; length of draw_list in bytes, 0 = empty
player1                 = $03A2   ; object record, size $5E, see analysis/ANNOTATE.md
p1_x                    = $03A6   ; player1+4
p1_z                    = $03AA   ; player1+8
p1_energy               = $03C1   ; player1+$1F
p1_climb_flags          = $03D3   ; player1+$31: b4 climbs, b3 on a ladder: no steps sideways; stays set after a fall off a ladder until the next climb ends
p1_nearest_enemy        = $03DE   ; player1+$3C, pointer to the enemy with rank 0
p1_near_count           = $03E1   ; player1+$3F, copy of near_p1_n
p1_lives                = $03EA   ; player1+$48
p1_score                = $03EB   ; player1+$49, 3 bytes BCD
p1_status               = $03EE   ; player1+$4C
p1_near_enemies         = $03F6   ; player1+$54, enemy indices of rank 0-2
player2                 = $0400   ; object record
p2_x                    = $0404   ; player2+4
p2_energy               = $041F   ; player 2: energy
p2_climb_flags          = $0431   ; player2+$31
p2_nearest_enemy        = $043C   ; player2+$3C
p2_near_count           = $043F   ; player2+$3F
p2_lives                = $0448   ; player 2: spare lives
p2_score                = $0449   ; player 2: score, 3 bytes BCD
p2_status               = $044C   ; player2+$4C, as p1_status
p2_near_enemies         = $0454   ; player2+$54
enemies                 = $045E   ; 9 enemy records of $55 bytes (the ninth, $0706, is the boss)
enemy9                  = $0706   ; ninth enemy record, used for the boss
items                   = $075B   ; weapon / item records, 16 entries of size $21
end_npc                 = $096B   ; item record 16, the figure of the ending scene (b3:71ED)
aux_effect              = $098C   ; item record 17, muzzle flash (b3:70F6) or effect of the ending scene (b3:7420)
p1_marker               = $09AD   ; item record 18, the marker shown above player 1
p2_marker               = $09CE   ; item record 19, the marker shown above player 2
enemy_count             = $09EF   ; enemies alive or announced
enemy_index             = $09F0   ; index of the enemy being processed, 0-8
boss_wait_flag          = $09F1   ; b7 = the boss does not restart AI mode 0. Never written, only cleared with the RAM, so always 0
stage_flags             = $09F2   ; b7 = an enemy with b7 of +$17 is gone
near_merged             = $09F9   ; near pairs of both players, taken alternately
near_merged_no          = $09FA   ; enemy number of the first entry of near_merged
far_merged              = $0A1D   ; far pairs of both players, taken alternately
far_merged_no           = $0A1E   ; enemy number of the first entry of far_merged
view_state              = $0A41   ; start of the scroll variables, $0A41-$0A6A
view_vx                 = $0A42   ; horizontal scroll speed, signed 8.8 pixels per frame
view_vy                 = $0A44   ; vertical scroll speed, signed 8.8, positive = up
view_next_x             = $0A46   ; view_x after this frame, 16 bit pixels
view_next_x_frac        = $0A48   ; 1/256 pixel
view_next_y             = $0A49   ; view_y after this frame
view_next_y_frac        = $0A4B   ; 1/256 pixel
scroll_vote_p1          = $0A4C   ; scroll speed player 1 asks for (-$100, 0, $100), then the position it was derived from
scroll_vote_p2          = $0A50   ; same for player 2
area_done               = $0A54   ; not 0: the current scroll area is finished, go to the next one
area_index              = $0A55   ; scroll area inside the mission
scroll_mode             = $0A56   ; 0 stop, 1 right only, 2 left only, 3 free between the limits, 4 scripted
scroll_min_x            = $0A57   ; left limit of the area
scroll_max_x            = $0A59   ; right limit of the area
view_region             = $0A5B   ; region of the map found by bg_palette_by_x
view_region_old         = $0A5C   ; copy of view_region, written only
bg_pal_new              = $0A5D   ; background palette set wanted for the region
bg_pal_cur              = $0A5E   ; background palette set in use
view_x                  = $0A5F   ; left edge of the view in the world, 16 bit pixels
view_x_lo               = $0A60   ; low byte of view_x; read with view_x_frac as an 8.8 value
view_x_frac             = $0A61   ; 1/256 pixel
view_y                  = $0A62   ; bottom edge of the view in the world, counts upwards
view_y_lo               = $0A63   ; low byte of view_y; read with view_y_frac as an 8.8 value
view_y_frac             = $0A64   ; 1/256 pixel
drawn_right             = $0A65   ; right edge of the tiles drawn in the background map (view_x+$140)
drawn_right_frac        = $0A67   ; 1/256 pixel
drawn_top               = $0A68   ; top edge of the tiles drawn in the background map (view_y+$110)
drawn_top_frac          = $0A6A   ; 1/256 pixel
hit_idx_a               = $0A6B   ; number of object A: 0/1 = player, 2 and up = enemy_index+2; the two bytes are indexed as a table
hit_idx_b               = $0A6C   ; number of object B
hit_set_a               = $0A6D   ; hit set of object A (see b0:6FEA)
hit_set_b               = $0A6F   ; hit set of object B
hit_obj_a               = $0A71   ; record of object A
hit_obj_b               = $0A73   ; record of object B
atk_idx                 = $0A75   ; attacker of the current test, chosen from A and B
atk_obj                 = $0A76   ; pointer to the attacking object
atk_set                 = $0A78   ; pointer to the data set of the attacker
box1_x                  = $0A7A   ; left edge of box 1, the attack box or the box of the item
box1_pos                = $0A7C   ; position of box 1 on the axis being tested (depth or height)
atk_box                 = $0A7E   ; pointer to the attack box
def_idx                 = $0A82   ; defender of the current test
def_obj                 = $0A83   ; pointer to the object that is hit
def_set                 = $0A85   ; pointer to the data set of the defender
box2_x                  = $0A87   ; left edge of box 2, the body box
box2_pos                = $0A89   ; position of box 2 on the axis being tested
def_box                 = $0A8D   ; pointer to the body box
atk_react               = $0A8F   ; reaction list of the attacker, written at b0:6BCC and never read
hole_index              = $0A92   ; wall number for wall_hole_draw, 0-5
hole_mask               = $0A93   ; bit of wall_broken tested by the loop of wall_holes_draw
hole_visible            = $0A94   ; b6 and b5 set = the hole is inside the picture
wall_pick_done          = $0A95   ; b7 = the two walls of mission 3 are chosen
wall_delay1             = $0A96   ; passes until the enemy of the first wall appears; always 0
wall_delay2             = $0A97   ; the same for the second wall; starts at $80
wall_rec1               = $0A98   ; only b7 is used: enemy of wall 0 created already; wall 0 is never started
wall_rec2               = $0A9E   ; b7 = enemy of wall 1 created; +2 wall number data, +4 pointer to the start position, only written
spawn_flags             = $0AAE   ; of the section: b7 script worked off, b6 items placed, b5 no free record (never read), b4 group running, b3-0 rest of the group
spawn_x_base            = $0AAF   ; added to the high byte of +$48; nothing writes it, so always 0
spawn_resume            = $0AB0   ; where the script stopped for want of a free record; written, never read
spawn_group_pos         = $0AB3   ; position in the group, times 8 passes the extra delay of the enemy; no group in the ROM
spawn_limit             = $0AB4   ; nothing writes it; only read in code that is not reached
enemy_flag45_n          = $0AB5   ; enemies in play whose +$45 is not 0
zone_flags              = $0AB6   ; b7 list of the zone looked at, b6 list not finished, b5 stopped before its end (never read)
zone_resume             = $0AB7   ; list entry to go on with in the next pass
zone_limit              = $0AB9   ; greatest number of camera relative enemies alive at the same time
zone_entry              = $0ABA   ; current entry of zone_spawn_tbl
bg_anim_state           = $0ABC   ; b7 = animated background records set up (b4:7DAF)
bg_anim_recs            = $0ABD   ; 2 records of 8 bytes, see b4:7DAF
col_cycle_state         = $0ACD   ; b7 = colour cycling records initialised
col_cycle_recs          = $0ACE   ; 5 bytes each: flags (b7 used, b6/b5 inside the X range), step, timer, pointer to the record at $EDAC
game_ram_size           = $0ACF   ; not an address: length of the clear from $03A2 to $0E70
gate_flags              = $0AEC   ; b7 start request, b6 moving, b0 open; mission 1 code at b0:5C93 uses it too
gate_timer              = $0AED   ; passes in this step
gate_frame              = $0AEE   ; picture of the gate animation
gate_rec                = $0AEF   ; pointer to the gate record
gate_boss_flags         = $0AF1   ; b7 gate set up, b6 entrance started, b0 entrance finished; in mission 1 (index) the number of the lit lamp of the lift
gate_boss_step          = $0AF2   ; step of the entrance of the boss
lift_enemy_n            = $0AF3   ; enemies of the wave, 0-3
lift_released_n         = $0AF4   ; enemies of the wave put into play so far
lift_enemies            = $0AF5   ; pointers to the 3 enemies of the wave; the routine at b0:49A0 uses the bytes as flags
title_step_n            = $0AF6   ; step of the title sequence
title_timer             = $0AF7   ; title: frame counter of a step; in mission 1 (index) second entry of lift_enemies
trap_door_flags         = $0AF8   ; mission 3 (index): b7, b6, b0 all equal = trap door closed; title: palette or colour number; second half of a lift_enemies entry
lift_enemies_3          = $0AF9   ; third entry of lift_enemies
door_flags              = $0AFB   ; b7 initialised, b0 finished
door_step               = $0AFC   ; step of the door sequence
door_timer              = $0AFD   ; waiting time of the step, always 0
credits_row             = $0B00   ; last tile row drawn by the staff roll
scroll_script_flags     = $0B02   ; scripted scrolling: b7 = the view of mission 1 stands at the lift (read at $AFBC), b0 = first part of mission 2 done
ending_flags            = $0B03   ; b7 pair scene over, b6 fade to black over, b0 frame and message drawn
spawn_mission           = $0B04   ; mission and section whose enemies are used; one ahead during the stage end sequence
spawn_section           = $0B05   ; section that belongs to spawn_mission
door_enemies            = $0B06   ; pointers to the enemies created behind the door
door_enemy_n            = $0B0F   ; enemies created
door_released_n         = $0B10   ; enemies released
fade_state              = $0B11   ; final fade out: b7 started, b0 finished
fade_timer              = $0B12   ; passes in this step
fade_step               = $0B13   ; step of the fade out
credits_state           = $0B14   ; b7 = staff roll started
wall_enemies_counted    = $0B19   ; b7 = the enemies behind the walls were added to enemy_count
col_cycle_n             = $0B1A   ; number of colour cycling records
unused_0B1B             = $0B1B   ; cleared, never read
unused_0B1C             = $0B1C   ; cleared, never read
unused_0B1D             = $0B1D   ; cleared, never read
unused_0B1E             = $0B1E   ; cleared, never read
go_sign_shown           = $0B1F   ; not 0: go sign already shown for this wave
stage_pal_done          = $0B20   ; b7 = palette patch of stage_pal_patch done
mission3_music_done     = $0B21   ; b7 = sound started
final_spawn_n           = $0B22   ; enemies created by b1:6376, stops at 3
col_old_x               = $0B31   ; collision query: old x,y,z, new x,y,z, facing
col_old_y               = $0B33   ; position before the move: Y
col_old_z               = $0B35   ; height
col_new_x               = $0B37   ; collision input: position after the move
col_new_y               = $0B39   ; position after the move: Y
col_new_z               = $0B3B   ; height
col_facing              = $0B3D   ; nonzero mirrors the probe X offsets
col_probes              = $0B3E   ; 4 probe points of 3 bytes: X, Y, height offset from the object, signed; all 0 = not used
col_probes_y            = $0B3F   ; Y of the first probe
col_probe2              = $0B41   ; second probe
col_probe3              = $0B44   ; third probe
col_probe4              = $0B47   ; fourth probe
col_surface             = $0B4A   ; kind of map cell hit; 4 and 6 = fall, 5 = state $18, 9 = moving floor
col_blocked             = $0B4B   ; low nibble: b0 blocked towards +x, b2 blocked towards -x (from the bounce code at b1:5EDE)
col_floor2              = $0B4C   ; collision result: as the high nibble of col_floor for surface kinds 8-$0C
col_floor               = $0B4D   ; result: b7-b4 = probe 1-4 stands on a solid surface, b3-b0 = probe 1-4 at a climbable front
col_out_x               = $0B4E   ; result: corrected position, X
col_out_y               = $0B50   ; y after the collision correction
col_out_z               = $0B52   ; result: corrected height; Y + Z while the collision code runs
col_object              = $0B54   ; object being tested
col_list_ptr            = $0B56   ; position in the list of map boxes; item record during the item test
col_probe_n             = $0B58   ; probe point being tested, 1-4
col_move_dir            = $0B59   ; direction of the move, 0 = none, 1 = Y up, clockwise to 8
col_probe_x             = $0B5A   ; probe point X
col_probe_edge          = $0B5C   ; probe X, less or plus Y for the slanted boxes
col_probe_edge_lo       = $0B5D   ; low byte
col_probe_y             = $0B5E   ; probe point Y (depth)
col_probe_y_lo          = $0B5F   ; low byte
col_probe_h             = $0B60   ; probe point height above the ground plane, less 1
col_probe_h_lo          = $0B61   ; low byte
col_box_x               = $0B62   ; box X, less or plus Y for the slanted boxes
col_box_x_lo            = $0B63   ; low byte
col_box_y               = $0B64   ; front side of the box
col_box_y_lo            = $0B65   ; low byte
col_box_h               = $0B66   ; height of the bottom of the box
col_box_h_lo            = $0B67   ; low byte
col_dist_top            = $0B68   ; distance from the probe to the top of the box; FF = side cannot be used
col_dist_x0             = $0B69   ; distance to the low X side
col_dist_y0             = $0B6A   ; distance to the low Y side
col_dist_x1             = $0B6B   ; distance to the high X side
col_dist_y1             = $0B6C   ; distance to the high Y side
col_dist_bottom         = $0B6D   ; distance to the bottom
col_n_ramp              = $0B6E   ; count of type F contacts, never read
col_n_top               = $0B6F   ; count of floor contacts, never read
col_n_side              = $0B70   ; count of side contacts, never read
col_n_climb             = $0B71   ; count of climbable contacts, never read
pal_queue               = $0B80   ; pending palette writes: address word + colour word
pal_queue_n             = $0BC0   ; single colours waiting in pal_queue
pal_queue16             = $0BC1   ; pending palette rows: address word + 16 colour words
pal_queue16_n           = $0DE1   ; rows waiting in pal_queue16
move_new                = $0DEF   ; corrected x,y,z of the last obj_move_collide (copy of col_out_x and the two words after it)
col_save_end            = $0DF5   ; end + 1 of the saved collision result $0DEB-$0DF4 (copied downwards)
move_old                = $0DFB   ; x,y,z before the last obj_move_collide
climb_users             = $0E0B   ; enemies on a ladder or fence, limit 1 (b5:6CE6)
climb_users_2           = $0E0C   ; second counter, only decremented (b1:4FD2, A79A): b5:6CDF masks the index to 0
climb_list_0            = $0E0D   ; cleared, never filled
climb_list_2            = $0E0F   ; two enemies on a wide ladder; never filled, that ladder type does not exist
wall_break_req          = $0E13   ; 2 slots: b7 = request, b6 = running, low bits = wall number
wall_break_req2         = $0E14   ; second slot of wall_break_req
wall_broken             = $0E15   ; one bit per wall that has been broken
lift_door_ctl           = $0E16   ; b4 = open, b3 = close, b5 = moving, b7 = fully open
door_request            = $0E17   ; to the door animation in bank 5: b7 open, b6 close, b5 accepted, b0-3 door number
door_is_open            = $0E18   ; b0 = door is open, written by the door animation in bank 5
wall_slot               = $0E19   ; loop index into wall_break_req
lift_flags              = $0E1A   ; b7 = lift exists, b0/b1 = player 1/2 ready, b2 = arrived
lift_item               = $0E1B   ; pointer to the item record of the lift
loop_anim_spawned       = $0E1D   ; b7 = the animated item of mission 1 exists
trap_slot               = $0E1E   ; loop index into trap_req
trap_req                = $0E1F   ; one byte per player: b7 = request, b6 = running, low 5 bits = trap number
trap_best               = $0E21   ; 3 bytes per player: trap number and distance of the nearest trap
stage_end_phase         = $0E2D   ; stage exit sequence: b3-0 step, b7 step initialised, FF = sequence over
stage_end_ready         = $0E2E   ; b0/b1 = player 1/2 has reached the target of the step (or is out of the game)
intro_door_n            = $0E2F   ; door panels opened in the mission 0 intro, players start walking at 5
intro_ready             = $0E30   ; b0/b1 = player 1/2 has finished the intro walk (or is not playing)
intro_door_hold         = $0E31   ; not 0: the garage door stays shut
ambusher_spawned        = $0E32   ; b0-b2, one bit per item of b5:5B6D
item_spawned            = $0E33   ; b7/b6 = b5:5BCB, b4 = b5:5C94, b3 = b5:5A85
start_blink_timer       = $0E34   ; passes of the blinking text
start_blink_phase       = $0E35   ; b7: 0 text on, 1 off; b0 selects the text
item12_spawned          = $0E36   ; b0/b1, one bit per item of b5:5C55
item6_free_n            = $0E37   ; knives (item kind 6) that nobody carries, at most 1 dropped by enemies
item5_free_n            = $0E38   ; item kind 5 that nobody carries, at most 1 dropped by enemies
item0_n                 = $0E39   ; items of kind 0 placed in the section, at most 2 (b0:7942)
item4_n                 = $0E3A   ; items of kind 4 placed in the section, at most 2
item3_n                 = $0E3B   ; items of kind 3 placed in the section, at most 2
bank_save_nmi           = $0E3D   ; bank of the interrupted program
sub_done                = $0E3E   ; set by the IRQ from the sprite CPU
sign_active             = $0E3F   ; GO sign: not 0 = requested by go_sign_check (b0:51DF), b7 = running
sign_on                 = $0E40   ; 1 = the sign is lit
sign_timer              = $0E41   ; passes in this phase
sign_count              = $0E42   ; times the sign was lit, cleared together with sign_timer at b5:7218
bank_save_5             = $0E43   ; bank of the caller while a far_ routine runs in bank 5
bank_save_0             = $0E44   ; bank of the caller while a far_ routine runs in bank 0
bank_save_4             = $0E45   ; bank of the caller while a far_ routine runs in bank 4
bank_save_1             = $0E46   ; bank of the caller while a far_ routine runs in bank 1
target_dx               = $0E48   ; |dx| to the target player, limited to $FF
target_dy               = $0E49   ; |dy| to the target player, limited to $FF
target_side             = $0E4A   ; b0 = target is at lower x than the enemy, b1 = at lower y
target_obj              = $0E4B   ; pointer to the player this enemy is after
continue_timer          = $0E4D   ; frames left to continue
demo_timer              = $0E50   ; frames left of the demo game
stage_ending            = $0E52   ; b7 set while the stage end sequence runs
intro_prop              = $0E53   ; pointer to the object created at b5:5C90, removed when the intro moves on
intro_step              = $0E55   ; step of the scripted entry at b1:54FF, b7 = step initialised
clock_hi                = $0E5D   ; BCD, stays 0 with the start values in this ROM
clock_lo                = $0E5E   ; BCD time left
clock_ticks             = $0E5F   ; passes / 2 since the last count
clock_tens              = $0E61   ; digit for the display
clock_units             = $0E62   ; digit for the display
clock_flags             = $0E63   ; b7 = time over was shown
nmi_enable              = $0E71   ; b7 set: the NMI handler does the frame transfer
nmi_enable_save         = $0E72   ; nmi_enable during the coin handler
hiscore_tbl             = $0E73   ; 5 entries of 6 bytes: score BCD 3, name 3
hiscore_names           = $0E76   ; name part of the first entry
u_stack_top             = $0EFF   ; start value of U, nothing is pushed there
palette_lo              = $1000   ; palette RAM: green and red, 512 bytes
palette_hi              = $1200   ; palette RAM: blue, 512 bytes
fg_vram                 = $1800   ; text layer: 32 x 32 characters, attribute and number
com_ram                 = $2000   ; buffer shared with the sprite CPU
com_sprites             = $2081   ; hardware sprite list built by the sprite CPU, 5 bytes per sprite
com_cam_x               = $21F9   ; cam_x for the sprite CPU
com_cam_y               = $21FB   ; cam_y for the sprite CPU
com_sprite_n            = $21FD   ; number of entries in com_sprites
sprite_ram              = $2800   ; hardware sprite list
bg_vram                 = $3000   ; map of 32 x 32 tiles

; Jump tables of the arcade. The port has its own (T_..., jump_tables.asm): the value loaded here is not used
player_state_tbl = 0
walk_substate_tbl = 0
player_attack_tbl = 0
grapple_step_tbl = 0
obj_knocked_tbl = 0
enemy_attacks_type2 = 0
enemy_attacks_type3 = 0
enemy_attacks_type4 = 0
enemy_attacks_type5 = 0
enemy_attacks_type6 = 0
enemy_attacks_type7 = 0
enemy_attacks_type8 = 0
enemy_attacks_type9 = 0
enemy_attacks_type10 = 0
stage_end_missions = 0
stage_end_m1_steps = 0
stage_end_m2_steps = 0
exit_m2_s0_steps = 0
exit_m2_s1_steps = 0
exit_m3_2p_steps = 0
exit_m3_1p_steps = 0
intro_victim_state_tbl = 0
intro_attacker_state_tbl = 0
enemy_mission_tbl = 0
enemy_state_tbl = 0
item_type_tbl = 0
item_type_tbl_b5 = 0
item0_begin_tbl = 0
item0_state_tbl = 0
item4_begin_tbl = 0
item4_state_tbl = 0
item3_init_tbl = 0
item3_state_tbl = 0
item6_init_tbl = 0
item6_state_tbl = 0
item7_init_tbl = 0
item7_state_tbl = 0
item5_init_tbl = 0
item5_state_tbl = 0
item14_init_tbl = 0
item14_state_tbl = 0
stage_scroll_init_tbl = 0
