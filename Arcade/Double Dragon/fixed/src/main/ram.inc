* Hardware registers and RAM variables

tmp0                    EQU    $0000   ; scratch / routine arguments (interrupt code uses them too)
tmp1                    EQU    $0001   ; scratch / routine arguments
tmp2                    EQU    $0002   ; scratch / routine arguments
tmp3                    EQU    $0003   ; scratch / routine arguments
tmp4                    EQU    $0004   ; scratch / routine arguments
tmp5                    EQU    $0005   ; scratch / routine arguments
tmp6                    EQU    $0006   ; scratch / routine arguments
tmp7                    EQU    $0007   ; scratch / routine arguments
tmp8                    EQU    $0008   ; scratch / routine arguments
tmp9                    EQU    $0009   ; scratch / routine arguments
tmp10                   EQU    $000A   ; scratch / routine arguments
tmp11                   EQU    $000B   ; scratch / routine arguments
tmp12                   EQU    $000C   ; scratch / routine arguments
ptr_0e                  EQU    $000E   ; result pointer of the index to record helpers (index goes in at $0F)
tmp15                   EQU    $000F   ; scratch: second index or argument
coin_bits               EQU    $0020   ; coin and service switches just accepted (b7 service, b6 coin 2, b5 coin 1 after the shift at $898D)
credits                 EQU    $0021   ; BCD
nmi_state               EQU    $0022   ; main loop / NMI handshake: b0 frame ready, b1 NMI done, b5 FIRQ running, b7 NMI running
hiscore                 EQU    $0023   ; 3 bytes BCD, the best score so far
hiscore_mid             EQU    $0024   ; second byte of the high score
hiscore_low             EQU    $0025   ; third byte of the high score
in_game                 EQU    $0026   ; 0 = attract mode
player_mask             EQU    $0029   ; b0/b1 = player 1/2 joined, b7 = two player game
cur_player              EQU    $002A   ; index of the player being processed, 0 or 1
cam_spare               EQU    $002B   ; sent to $21FE with the view position, never written: always 0
coin_count              EQU    $002D   ; no instruction uses it by name
nmi_busy                EQU    $002F   ; not zero while the NMI handler does the frame transfer
old_byte_queue_n        EQU    $0035   ; bytes waiting in the unused queue at $0031 (b0:47CA)
mission                 EQU    $0036   ; 0-3
section                 EQU    $0037   ; part of the mission
area_no                 EQU    $0038   ; part of the mission (enemy group and scroll area); not a loop count
bank_shadow             EQU    $003A   ; last value written to IO_BANKSWITCH
cam_x                   EQU    $003C   ; 16 bit scroll position
cam_x_lo                EQU    $003D   ; low byte of cam_x; read with cam_x_frac as an 8.8 value
cam_x_frac              EQU    $003E   ; 1/256 pixel
cam_y                   EQU    $003F   ; 16 bit scroll position
cam_y_lo                EQU    $0040   ; low byte of cam_y; read with cam_y_frac as an 8.8 value
cam_y_frac              EQU    $0041   ; 1/256 pixel
rng_0                   EQU    $0043   ; random numbers: counted by every call
rng_1                   EQU    $0044   ; 24 bit shift register rng_1-rng_3, high byte
rng_2                   EQU    $0045   ; counted by every call as well, middle byte
rng_3                   EQU    $0046   ; low byte
pal_set_spr             EQU    $004B   ; sprite palette set wanted, 0-5
pal_set_spr_old         EQU    $004C   ; set already loaded, $FF = none
pal_set_fg              EQU    $004D   ; text palette set wanted, only 0 exists
pal_set_fg_old          EQU    $004E   ; set already loaded
pal_set_bg              EQU    $004F   ; background palette set wanted, 0-12
pal_set_bg_old          EQU    $0050   ; set already loaded
frame_count             EQU    $0051   ; counts the frames; used for animation and random choices
difficulty              EQU    $0055   ; from DSW1, 0-3 through the table at $8257
old_sound_n             EQU    $0056   ; entries in the unused sound queue (b0:4285)
old_sound_queue         EQU    $0058   ; 4 bytes, only the unused routine at b0:4285 reads them
msg_slots               EQU    $0060   ; delayed or blinking messages, 4 bytes each: message, delay, X, Y argument; room for 8, only the first 4 are processed (b0:4242)
near_p1_n               EQU    $0080   ; number of enemies closer than $40 to player 1; pairs (distance code, enemy index) follow at $0081
far_p1_n                EQU    $0093   ; same for the enemies further away; pairs (|dx|, enemy index) at $0094
near_p2_n               EQU    $00A6   ; as $0080 for player 2; pairs at $00A7
far_p2_n                EQU    $00B9   ; as $0093 for player 2; pairs at $00BA
coin_history            EQU    $01F9   ; start of the coin switch history, one byte of samples per switch
pal_offset              EQU    $0200   ; displacement between the two palette planes, not a RAM variable
draw_copy_old           EQU    $0281   ; object copies of the unused routine at b0:4736, 8 bytes each
draw_list               EQU    $0381   ; pointers of the objects to draw, up to 16 (draw_list_n counts bytes)
draw_list_n             EQU    $03A1   ; length of draw_list in bytes, 0 = empty
player1                 EQU    $03A2   ; object record, size $5E, see analysis/ANNOTATE.md
p1_x                    EQU    $03A6   ; player1+4
p1_z                    EQU    $03AA   ; player1+8
p1_energy               EQU    $03C1   ; player1+$1F
p1_climb_flags          EQU    $03D3   ; player1+$31: b4 climbs, b3 on a ladder: no steps sideways; stays set after a fall off a ladder until the next climb ends
p1_nearest_enemy        EQU    $03DE   ; player1+$3C, pointer to the enemy with rank 0
p1_near_count           EQU    $03E1   ; player1+$3F, copy of near_p1_n
p1_lives                EQU    $03EA   ; player1+$48
p1_score                EQU    $03EB   ; player1+$49, 3 bytes BCD
p1_status               EQU    $03EE   ; player1+$4C
p1_near_enemies         EQU    $03F6   ; player1+$54, enemy indices of rank 0-2
player2                 EQU    $0400   ; object record
p2_x                    EQU    $0404   ; player2+4
p2_energy               EQU    $041F   ; player 2: energy
p2_climb_flags          EQU    $0431   ; player2+$31
p2_nearest_enemy        EQU    $043C   ; player2+$3C
p2_near_count           EQU    $043F   ; player2+$3F
p2_lives                EQU    $0448   ; player 2: spare lives
p2_score                EQU    $0449   ; player 2: score, 3 bytes BCD
p2_status               EQU    $044C   ; player2+$4C, as p1_status
p2_near_enemies         EQU    $0454   ; player2+$54
enemies                 EQU    $045E   ; 9 enemy records of $55 bytes (the ninth, $0706, is the boss)
enemy9                  EQU    $0706   ; ninth enemy record, used for the boss
items                   EQU    $075B   ; weapon / item records, 16 entries of size $21
end_npc                 EQU    $096B   ; item record 16, the figure of the ending scene (b3:71ED)
aux_effect              EQU    $098C   ; item record 17, muzzle flash (b3:70F6) or effect of the ending scene (b3:7420)
p1_marker               EQU    $09AD   ; item record 18, the marker shown above player 1
p2_marker               EQU    $09CE   ; item record 19, the marker shown above player 2
enemy_count             EQU    $09EF   ; enemies alive or announced
enemy_index             EQU    $09F0   ; index of the enemy being processed, 0-8
boss_wait_flag          EQU    $09F1   ; b7 = the boss does not restart AI mode 0. Never written, only cleared with the RAM, so always 0
stage_flags             EQU    $09F2   ; b7 = an enemy with b7 of +$17 is gone
near_merged             EQU    $09F9   ; near pairs of both players, taken alternately
near_merged_no          EQU    $09FA   ; enemy number of the first entry of near_merged
far_merged              EQU    $0A1D   ; far pairs of both players, taken alternately
far_merged_no           EQU    $0A1E   ; enemy number of the first entry of far_merged
view_state              EQU    $0A41   ; start of the scroll variables, $0A41-$0A6A
view_vx                 EQU    $0A42   ; horizontal scroll speed, signed 8.8 pixels per frame
view_vy                 EQU    $0A44   ; vertical scroll speed, signed 8.8, positive = up
view_next_x             EQU    $0A46   ; view_x after this frame, 16 bit pixels
view_next_x_frac        EQU    $0A48   ; 1/256 pixel
view_next_y             EQU    $0A49   ; view_y after this frame
view_next_y_frac        EQU    $0A4B   ; 1/256 pixel
scroll_vote_p1          EQU    $0A4C   ; scroll speed player 1 asks for (-$100, 0, $100), then the position it was derived from
scroll_vote_p2          EQU    $0A50   ; same for player 2
area_done               EQU    $0A54   ; not 0: the current scroll area is finished, go to the next one
area_index              EQU    $0A55   ; scroll area inside the mission
scroll_mode             EQU    $0A56   ; 0 stop, 1 right only, 2 left only, 3 free between the limits, 4 scripted
scroll_min_x            EQU    $0A57   ; left limit of the area
scroll_max_x            EQU    $0A59   ; right limit of the area
view_region             EQU    $0A5B   ; region of the map found by bg_palette_by_x
view_region_old         EQU    $0A5C   ; copy of view_region, written only
bg_pal_new              EQU    $0A5D   ; background palette set wanted for the region
bg_pal_cur              EQU    $0A5E   ; background palette set in use
view_x                  EQU    $0A5F   ; left edge of the view in the world, 16 bit pixels
view_x_lo               EQU    $0A60   ; low byte of view_x; read with view_x_frac as an 8.8 value
view_x_frac             EQU    $0A61   ; 1/256 pixel
view_y                  EQU    $0A62   ; bottom edge of the view in the world, counts upwards
view_y_lo               EQU    $0A63   ; low byte of view_y; read with view_y_frac as an 8.8 value
view_y_frac             EQU    $0A64   ; 1/256 pixel
drawn_right             EQU    $0A65   ; right edge of the tiles drawn in the background map (view_x+$140)
drawn_right_frac        EQU    $0A67   ; 1/256 pixel
drawn_top               EQU    $0A68   ; top edge of the tiles drawn in the background map (view_y+$110)
drawn_top_frac          EQU    $0A6A   ; 1/256 pixel
hit_idx_a               EQU    $0A6B   ; number of object A: 0/1 = player, 2 and up = enemy_index+2; the two bytes are indexed as a table
hit_idx_b               EQU    $0A6C   ; number of object B
hit_set_a               EQU    $0A6D   ; hit set of object A (see b0:6FEA)
hit_set_b               EQU    $0A6F   ; hit set of object B
hit_obj_a               EQU    $0A71   ; record of object A
hit_obj_b               EQU    $0A73   ; record of object B
atk_idx                 EQU    $0A75   ; attacker of the current test, chosen from A and B
atk_obj                 EQU    $0A76   ; pointer to the attacking object
atk_set                 EQU    $0A78   ; pointer to the data set of the attacker
box1_x                  EQU    $0A7A   ; left edge of box 1, the attack box or the box of the item
box1_pos                EQU    $0A7C   ; position of box 1 on the axis being tested (depth or height)
atk_box                 EQU    $0A7E   ; pointer to the attack box
def_idx                 EQU    $0A82   ; defender of the current test
def_obj                 EQU    $0A83   ; pointer to the object that is hit
def_set                 EQU    $0A85   ; pointer to the data set of the defender
box2_x                  EQU    $0A87   ; left edge of box 2, the body box
box2_pos                EQU    $0A89   ; position of box 2 on the axis being tested
def_box                 EQU    $0A8D   ; pointer to the body box
atk_react               EQU    $0A8F   ; reaction list of the attacker, written at b0:6BCC and never read
hole_index              EQU    $0A92   ; wall number for wall_hole_draw, 0-5
hole_mask               EQU    $0A93   ; bit of wall_broken tested by the loop of wall_holes_draw
hole_visible            EQU    $0A94   ; b6 and b5 set = the hole is inside the picture
wall_pick_done          EQU    $0A95   ; b7 = the two walls of mission 3 are chosen
wall_delay1             EQU    $0A96   ; passes until the enemy of the first wall appears; always 0
wall_delay2             EQU    $0A97   ; the same for the second wall; starts at $80
wall_rec1               EQU    $0A98   ; only b7 is used: enemy of wall 0 created already; wall 0 is never started
wall_rec2               EQU    $0A9E   ; b7 = enemy of wall 1 created; +2 wall number data, +4 pointer to the start position, only written
spawn_flags             EQU    $0AAE   ; of the section: b7 script worked off, b6 items placed, b5 no free record (never read), b4 group running, b3-0 rest of the group
spawn_x_base            EQU    $0AAF   ; added to the high byte of +$48; nothing writes it, so always 0
spawn_resume            EQU    $0AB0   ; where the script stopped for want of a free record; written, never read
spawn_group_pos         EQU    $0AB3   ; position in the group, times 8 passes the extra delay of the enemy; no group in the ROM
spawn_limit             EQU    $0AB4   ; nothing writes it; only read in code that is not reached
enemy_flag45_n          EQU    $0AB5   ; enemies in play whose +$45 is not 0
zone_flags              EQU    $0AB6   ; b7 list of the zone looked at, b6 list not finished, b5 stopped before its end (never read)
zone_resume             EQU    $0AB7   ; list entry to go on with in the next pass
zone_limit              EQU    $0AB9   ; greatest number of camera relative enemies alive at the same time
zone_entry              EQU    $0ABA   ; current entry of zone_spawn_tbl
bg_anim_state           EQU    $0ABC   ; b7 = animated background records set up (b4:7DAF)
bg_anim_recs            EQU    $0ABD   ; 2 records of 8 bytes, see b4:7DAF
col_cycle_state         EQU    $0ACD   ; b7 = colour cycling records initialised
col_cycle_recs          EQU    $0ACE   ; 5 bytes each: flags (b7 used, b6/b5 inside the X range), step, timer, pointer to the record at $EDAC
game_ram_size           EQU    $0ACF   ; not an address: length of the clear from $03A2 to $0E70
gate_flags              EQU    $0AEC   ; b7 start request, b6 moving, b0 open; mission 1 code at b0:5C93 uses it too
gate_timer              EQU    $0AED   ; passes in this step
gate_frame              EQU    $0AEE   ; picture of the gate animation
gate_rec                EQU    $0AEF   ; pointer to the gate record
gate_boss_flags         EQU    $0AF1   ; b7 gate set up, b6 entrance started, b0 entrance finished; in mission 1 (index) the number of the lit lamp of the lift
gate_boss_step          EQU    $0AF2   ; step of the entrance of the boss
lift_enemy_n            EQU    $0AF3   ; enemies of the wave, 0-3
lift_released_n         EQU    $0AF4   ; enemies of the wave put into play so far
lift_enemies            EQU    $0AF5   ; pointers to the 3 enemies of the wave; the routine at b0:49A0 uses the bytes as flags
title_step_n            EQU    $0AF6   ; step of the title sequence
title_timer             EQU    $0AF7   ; title: frame counter of a step; in mission 1 (index) second entry of lift_enemies
trap_door_flags         EQU    $0AF8   ; mission 3 (index): b7, b6, b0 all equal = trap door closed; title: palette or colour number; second half of a lift_enemies entry
lift_enemies_3          EQU    $0AF9   ; third entry of lift_enemies
door_flags              EQU    $0AFB   ; b7 initialised, b0 finished
door_step               EQU    $0AFC   ; step of the door sequence
door_timer              EQU    $0AFD   ; waiting time of the step, always 0
credits_row             EQU    $0B00   ; last tile row drawn by the staff roll
scroll_script_flags     EQU    $0B02   ; scripted scrolling: b7 = the view of mission 1 stands at the lift (read at $AFBC), b0 = first part of mission 2 done
ending_flags            EQU    $0B03   ; b7 pair scene over, b6 fade to black over, b0 frame and message drawn
spawn_mission           EQU    $0B04   ; mission and section whose enemies are used; one ahead during the stage end sequence
spawn_section           EQU    $0B05   ; section that belongs to spawn_mission
door_enemies            EQU    $0B06   ; pointers to the enemies created behind the door
door_enemy_n            EQU    $0B0F   ; enemies created
door_released_n         EQU    $0B10   ; enemies released
fade_state              EQU    $0B11   ; final fade out: b7 started, b0 finished
fade_timer              EQU    $0B12   ; passes in this step
fade_step               EQU    $0B13   ; step of the fade out
credits_state           EQU    $0B14   ; b7 = staff roll started
wall_enemies_counted    EQU    $0B19   ; b7 = the enemies behind the walls were added to enemy_count
col_cycle_n             EQU    $0B1A   ; number of colour cycling records
unused_0B1B             EQU    $0B1B   ; cleared, never read
unused_0B1C             EQU    $0B1C   ; cleared, never read
unused_0B1D             EQU    $0B1D   ; cleared, never read
unused_0B1E             EQU    $0B1E   ; cleared, never read
go_sign_shown           EQU    $0B1F   ; not 0: go sign already shown for this wave
stage_pal_done          EQU    $0B20   ; b7 = palette patch of stage_pal_patch done
mission3_music_done     EQU    $0B21   ; b7 = sound started
final_spawn_n           EQU    $0B22   ; enemies created by b1:6376, stops at 3
col_old_x               EQU    $0B31   ; collision query: old x,y,z, new x,y,z, facing
col_old_y               EQU    $0B33   ; position before the move: Y
col_old_z               EQU    $0B35   ; height
col_new_x               EQU    $0B37   ; collision input: position after the move
col_new_y               EQU    $0B39   ; position after the move: Y
col_new_z               EQU    $0B3B   ; height
col_facing              EQU    $0B3D   ; nonzero mirrors the probe X offsets
col_probes              EQU    $0B3E   ; 4 probe points of 3 bytes: X, Y, height offset from the object, signed; all 0 = not used
col_probes_y            EQU    $0B3F   ; Y of the first probe
col_probe2              EQU    $0B41   ; second probe
col_probe3              EQU    $0B44   ; third probe
col_probe4              EQU    $0B47   ; fourth probe
col_surface             EQU    $0B4A   ; kind of map cell hit; 4 and 6 = fall, 5 = state $18, 9 = moving floor
col_blocked             EQU    $0B4B   ; low nibble: b0 blocked towards +x, b2 blocked towards -x (from the bounce code at b1:5EDE)
col_floor2              EQU    $0B4C   ; collision result: as the high nibble of col_floor for surface kinds 8-$0C
col_floor               EQU    $0B4D   ; result: b7-b4 = probe 1-4 stands on a solid surface, b3-b0 = probe 1-4 at a climbable front
col_out_x               EQU    $0B4E   ; result: corrected position, X
col_out_y               EQU    $0B50   ; y after the collision correction
col_out_z               EQU    $0B52   ; result: corrected height; Y + Z while the collision code runs
col_object              EQU    $0B54   ; object being tested
col_list_ptr            EQU    $0B56   ; position in the list of map boxes; item record during the item test
col_probe_n             EQU    $0B58   ; probe point being tested, 1-4
col_move_dir            EQU    $0B59   ; direction of the move, 0 = none, 1 = Y up, clockwise to 8
col_probe_x             EQU    $0B5A   ; probe point X
col_probe_edge          EQU    $0B5C   ; probe X, less or plus Y for the slanted boxes
col_probe_edge_lo       EQU    $0B5D   ; low byte
col_probe_y             EQU    $0B5E   ; probe point Y (depth)
col_probe_y_lo          EQU    $0B5F   ; low byte
col_probe_h             EQU    $0B60   ; probe point height above the ground plane, less 1
col_probe_h_lo          EQU    $0B61   ; low byte
col_box_x               EQU    $0B62   ; box X, less or plus Y for the slanted boxes
col_box_x_lo            EQU    $0B63   ; low byte
col_box_y               EQU    $0B64   ; front side of the box
col_box_y_lo            EQU    $0B65   ; low byte
col_box_h               EQU    $0B66   ; height of the bottom of the box
col_box_h_lo            EQU    $0B67   ; low byte
col_dist_top            EQU    $0B68   ; distance from the probe to the top of the box; FF = side cannot be used
col_dist_x0             EQU    $0B69   ; distance to the low X side
col_dist_y0             EQU    $0B6A   ; distance to the low Y side
col_dist_x1             EQU    $0B6B   ; distance to the high X side
col_dist_y1             EQU    $0B6C   ; distance to the high Y side
col_dist_bottom         EQU    $0B6D   ; distance to the bottom
col_n_ramp              EQU    $0B6E   ; count of type F contacts, never read
col_n_top               EQU    $0B6F   ; count of floor contacts, never read
col_n_side              EQU    $0B70   ; count of side contacts, never read
col_n_climb             EQU    $0B71   ; count of climbable contacts, never read
pal_queue               EQU    $0B80   ; pending palette writes: address word + colour word
pal_queue_n             EQU    $0BC0   ; single colours waiting in pal_queue
pal_queue16             EQU    $0BC1   ; pending palette rows: address word + 16 colour words
pal_queue16_n           EQU    $0DE1   ; rows waiting in pal_queue16
move_new                EQU    $0DEF   ; corrected x,y,z of the last obj_move_collide (copy of col_out_x and the two words after it)
col_save_end            EQU    $0DF5   ; end + 1 of the saved collision result $0DEB-$0DF4 (copied downwards)
move_old                EQU    $0DFB   ; x,y,z before the last obj_move_collide
climb_users             EQU    $0E0B   ; enemies on a ladder or fence, limit 1 (b5:6CE6)
climb_users_2           EQU    $0E0C   ; second counter, only decremented (b1:4FD2, A79A): b5:6CDF masks the index to 0
climb_list_0            EQU    $0E0D   ; cleared, never filled
climb_list_2            EQU    $0E0F   ; two enemies on a wide ladder; never filled, that ladder type does not exist
wall_break_req          EQU    $0E13   ; 2 slots: b7 = request, b6 = running, low bits = wall number
wall_break_req2         EQU    $0E14   ; second slot of wall_break_req
wall_broken             EQU    $0E15   ; one bit per wall that has been broken
lift_door_ctl           EQU    $0E16   ; b4 = open, b3 = close, b5 = moving, b7 = fully open
door_request            EQU    $0E17   ; to the door animation in bank 5: b7 open, b6 close, b5 accepted, b0-3 door number
door_is_open            EQU    $0E18   ; b0 = door is open, written by the door animation in bank 5
wall_slot               EQU    $0E19   ; loop index into wall_break_req
lift_flags              EQU    $0E1A   ; b7 = lift exists, b0/b1 = player 1/2 ready, b2 = arrived
lift_item               EQU    $0E1B   ; pointer to the item record of the lift
loop_anim_spawned       EQU    $0E1D   ; b7 = the animated item of mission 1 exists
trap_slot               EQU    $0E1E   ; loop index into trap_req
trap_req                EQU    $0E1F   ; one byte per player: b7 = request, b6 = running, low 5 bits = trap number
trap_best               EQU    $0E21   ; 3 bytes per player: trap number and distance of the nearest trap
stage_end_phase         EQU    $0E2D   ; stage exit sequence: b3-0 step, b7 step initialised, FF = sequence over
stage_end_ready         EQU    $0E2E   ; b0/b1 = player 1/2 has reached the target of the step (or is out of the game)
intro_door_n            EQU    $0E2F   ; door panels opened in the mission 0 intro, players start walking at 5
intro_ready             EQU    $0E30   ; b0/b1 = player 1/2 has finished the intro walk (or is not playing)
intro_door_hold         EQU    $0E31   ; not 0: the garage door stays shut
ambusher_spawned        EQU    $0E32   ; b0-b2, one bit per item of b5:5B6D
item_spawned            EQU    $0E33   ; b7/b6 = b5:5BCB, b4 = b5:5C94, b3 = b5:5A85
start_blink_timer       EQU    $0E34   ; passes of the blinking text
start_blink_phase       EQU    $0E35   ; b7: 0 text on, 1 off; b0 selects the text
item12_spawned          EQU    $0E36   ; b0/b1, one bit per item of b5:5C55
item6_free_n            EQU    $0E37   ; knives (item kind 6) that nobody carries, at most 1 dropped by enemies
item5_free_n            EQU    $0E38   ; item kind 5 that nobody carries, at most 1 dropped by enemies
item0_n                 EQU    $0E39   ; items of kind 0 placed in the section, at most 2 (b0:7942)
item4_n                 EQU    $0E3A   ; items of kind 4 placed in the section, at most 2
item3_n                 EQU    $0E3B   ; items of kind 3 placed in the section, at most 2
bank_save_nmi           EQU    $0E3D   ; bank of the interrupted program
sub_done                EQU    $0E3E   ; set by the IRQ from the sprite CPU
sign_active             EQU    $0E3F   ; GO sign: not 0 = requested by go_sign_check (b0:51DF), b7 = running
sign_on                 EQU    $0E40   ; 1 = the sign is lit
sign_timer              EQU    $0E41   ; passes in this phase
sign_count              EQU    $0E42   ; times the sign was lit, cleared together with sign_timer at b5:7218
bank_save_5             EQU    $0E43   ; bank of the caller while a far_ routine runs in bank 5
bank_save_0             EQU    $0E44   ; bank of the caller while a far_ routine runs in bank 0
bank_save_4             EQU    $0E45   ; bank of the caller while a far_ routine runs in bank 4
bank_save_1             EQU    $0E46   ; bank of the caller while a far_ routine runs in bank 1
target_dx               EQU    $0E48   ; |dx| to the target player, limited to $FF
target_dy               EQU    $0E49   ; |dy| to the target player, limited to $FF
target_side             EQU    $0E4A   ; b0 = target is at lower x than the enemy, b1 = at lower y
target_obj              EQU    $0E4B   ; pointer to the player this enemy is after
continue_timer          EQU    $0E4D   ; frames left to continue
demo_timer              EQU    $0E50   ; frames left of the demo game
stage_ending            EQU    $0E52   ; b7 set while the stage end sequence runs
intro_prop              EQU    $0E53   ; pointer to the object created at b5:5C90, removed when the intro moves on
intro_step              EQU    $0E55   ; step of the scripted entry at b1:54FF, b7 = step initialised
clock_hi                EQU    $0E5D   ; BCD, stays 0 with the start values in this ROM
clock_lo                EQU    $0E5E   ; BCD time left
clock_ticks             EQU    $0E5F   ; passes / 2 since the last count
clock_tens              EQU    $0E61   ; digit for the display
clock_units             EQU    $0E62   ; digit for the display
clock_flags             EQU    $0E63   ; b7 = time over was shown
nmi_enable              EQU    $0E71   ; b7 set: the NMI handler does the frame transfer
nmi_enable_save         EQU    $0E72   ; nmi_enable during the coin handler
hiscore_tbl             EQU    $0E73   ; 5 entries of 6 bytes: score BCD 3, name 3
hiscore_names           EQU    $0E76   ; name part of the first entry
u_stack_top             EQU    $0EFF   ; start value of U, nothing is pushed there
palette_lo              EQU    $1000   ; palette RAM: green and red, 512 bytes
palette_hi              EQU    $1200   ; palette RAM: blue, 512 bytes
fg_vram                 EQU    $1800   ; text layer: 32 x 32 characters, attribute and number
com_ram                 EQU    $2000   ; buffer shared with the sprite CPU
com_sprites             EQU    $2081   ; hardware sprite list built by the sprite CPU, 5 bytes per sprite
com_cam_x               EQU    $21F9   ; cam_x for the sprite CPU
com_cam_y               EQU    $21FB   ; cam_y for the sprite CPU
com_sprite_n            EQU    $21FD   ; number of entries in com_sprites
sprite_ram              EQU    $2800   ; hardware sprite list
bg_vram                 EQU    $3000   ; map of 32 x 32 tiles
IO_P1                   EQU    $3800   ; player 1, active low: b0-3 right left up down, b4 b5 buttons 1 and 2, b6 b7 start 1 and 2
IO_P2                   EQU    $3801   ; player 2: b0-5 as IO_P1, b6 b7 coin 1 and 2
IO_EXTRA                EQU    $3802   ; b0 service coin, b1 b2 button 3 of player 1 and 2, b3 vertical blank, b4 sprite CPU still running
IO_DSW0                 EQU    $3803   ; DIP switches: coinage, cabinet
IO_DSW1                 EQU    $3804   ; DIP switches: difficulty, demo sound, extra life, lives
IO_BANKSWITCH           EQU    $3808   ; b7-5 ROM bank, b4 halts the sprite CPU, b3 resets it (0), b2 picture not turned, b1 b0 bit 8 of scroll Y and X
IO_SCROLLX_LO           EQU    $3809   ; scroll X, low 8 bits
IO_SCROLLY_LO           EQU    $380A   ; scroll Y, low 8 bits
IO_NMI_ACK              EQU    $380B   ; any write takes back the NMI (vertical blank)
IO_FIRQ_ACK             EQU    $380C   ; any write takes back the FIRQ (every 16 lines)
IO_IRQ_ACK              EQU    $380D   ; any write takes back the IRQ (from the sprite CPU)
IO_SOUNDLATCH           EQU    $380E   ; command for the sound CPU, starts its IRQ
IO_SUB_NMI              EQU    $380F   ; any write starts the NMI of the sprite CPU
