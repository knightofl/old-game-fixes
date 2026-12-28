* bank1_bank1_vectors - starts at $4000

* Entry vectors of bank 1, called through the stubs in the fixed ROM.
v_draw_list_add
        JMP    draw_list_add            ; 4000 7e4100

v_draw_list_send
        JMP    draw_list_send           ; 4003 7e411e

v_floor_conveyor
        JMP    floor_conveyor           ; 4006 7e5c88  effects of the floor under an object

v_floor_pit_4
        JMP    floor_pit_4              ; 4009 7e5cee

v_floor_pit_6
        JMP    floor_pit_6              ; 400C 7e5dd0

v_floor_hazard_5
        JMP    floor_hazard_5           ; 400F 7e5dda

v_floor_probe
        JMP    floor_probe              ; 4012 7e5e19

v_enemies_measure
        JMP    enemies_measure          ; 4015 7e56f5  every second frame: distances of all enemies to the players

v_enemies_rank
        JMP    enemies_rank             ; 4018 7e57f6

v_enemies_seek_items
        JMP    enemies_seek_items       ; 401B 7e519c

v_enemy_state0_ai
        JMP    enemy_state0_ai          ; 401E 7e4313

v_enemy_state6_hold
        JMP    enemy_state6_hold        ; 4021 7e4af7  enemy only; the player has a routine of his own for state 6

v_enemy_state10_ambush
        JMP    enemy_state10_ambush     ; 4024 7e4b7b

v_enemy_state11_leap
        JMP    enemy_state11_leap       ; 4027 7e4c0e

v_enemy_state12_climb
        JMP    enemy_state12_climb      ; 402A 7e4d90  states of enemies, called through BADD

v_enemy_state17_shake
        JMP    enemy_state17_shake      ; 402D 7e5061

v_knockback_bounce
        JMP    knockback_bounce         ; 4030 7e5ede

v_state19_boss_entry
        JMP    state19_boss_entry       ; 4033 7e54ff

v_enemy_frame_check
        JMP    enemy_frame_check        ; 4036 7e5e91  carry set = this is the frame of this enemy

v_target_faces_enemy
        JMP    target_faces_enemy       ; 4039 7e5b90

v_heading_reverse
        JMP    heading_reverse          ; 403C 7e513e  the stub at FA10 has no caller

v_heading_to_target_x
        JMP    heading_to_target_x      ; 403F 7e512b

v_ai_walk
        JMP    ai_walk                  ; 4042 7e4466

v_climb_step_top
        JMP    climb_step_top           ; 4045 7e4f7e  climbing, shared by players and enemies

v_climb_step_bottom
        JMP    climb_step_bottom        ; 4048 7e4ffd

v_climb_move
        JMP    climb_move               ; 404B 7e4e4b

v_obj_move_commit
        JMP    obj_move_commit          ; 404E 7e530a

v_obj_move_collide
        JMP    obj_move_collide         ; 4051 7e529f  steps with collision

v_face_partner
        JMP    face_partner             ; 4054 7e5171

v_autowalk_direction
        JMP    autowalk_direction       ; 4057 7e5e55  scripted walk of the players

v_enemy_unarmed_attack
        JMP    enemy_unarmed_attack     ; 405A 7e5f90

v_energy_random_check
        JMP    energy_random_check      ; 405D 7e60fb  chance of a held enemy to break free ($A2EA), not seen in play
v_enemy_range_attack
        JMP    enemy_range_attack       ; 4060 7e6169  no caller found

v_enemy_state13_walk_in
        JMP    enemy_state13_walk_in    ; 4063 7e50a7  states $13, $14 and $15 share one routine

v_enemy_state14_walk_in
        JMP    enemy_state13_walk_in    ; 4066 7e50a7

v_enemy_state15_walk_in
        JMP    enemy_state13_walk_in    ; 4069 7e50a7

v_react8_death
        JMP    react8_death             ; 406C 7e420b  deaths

v_enemy_drop_behind
        JMP    enemy_drop_behind        ; 406F 7e61ba

v_stub_61d4
        JMP    b1_stub_61d4             ; 4072 7e61d4  target is a bare RTS

v_enemy_load_target
        JMP    enemy_load_target        ; 4075 7e5bfd

v_drop_held_item
        JMP    drop_held_item           ; 4078 7e5c32  let go of the item in the hand

v_player_place_start
        JMP    player_place_start       ; 407B 7e61d5

v_final_spawn
        JMP    final_spawn              ; 407E 7e6376

v_state1a_walk_to_edge
        JMP    state1a_walk_to_edge     ; 4081 7e63dd  last scene of mission 3

v_state1b_jump_down
        JMP    state1b_jump_down        ; 4084 7e6411

v_intro_door_make_panels
        JMP    intro_door_make_panels   ; 4087 7e6246  garage door of the first scene

v_clamp_y_mission_x0f
        JMP    clamp_y_mission_x0f      ; 408A 7e6486

v_intro_door_open_step
        JMP    intro_door_open_step     ; 408D 7e6281

v_player_double_tap
        JMP    player_double_tap        ; 4090 7e630d
v_unused_4093
        JMP    b1_stub_64aa             ; 4093 7e64aa  target is a bare RTS, no caller found
v_unused_4096
        JMP    b1_stub_64aa             ; 4096 7e64aa  the same

v_final_duel_check
        JMP    final_duel_check         ; 4099 7e4279  also called from $8737

v_demo_input_read
        JMP    demo_input_read          ; 409C 7e6501

v_demo_input_write
        JMP    demo_input_write         ; 409F 7e6526  recording of the demo input, no effect in ROM

v_react9_two_poses
        JMP    react9_two_poses         ; 40A2 7e42d1
v_unused_40a5
        JMP    b1_stub_64aa             ; 40A5 7e64aa  the same bare RTS

v_clamp_y_final
        JMP    clamp_y_final            ; 40A8 7e64ab

v_clamp_bottom_mission1
        JMP    clamp_bottom_mission1    ; 40AB 7e64cd

* Rest of the vector table of an older build. The targets do not fit this ROM, nothing calls these.
stale_vectors
        FCB    $7E,$5D,$DC              ; 40AE
        FCB    $7E,$72,$9C              ; 40B1
        FCB    $7E,$72,$9D              ; 40B4
        FCB    $7E,$6D,$63              ; 40B7
        FCB    $7E,$6D,$D2              ; 40BA
        FCB    $7E,$6E,$59              ; 40BD
        FCB    $7E,$43,$C3              ; 40C0
        FCB    $7E,$73,$5E              ; 40C3
        FCB    $7E,$75,$39              ; 40C6
        FCB    $7E,$75,$5F              ; 40C9
        FCB    $7E,$75,$9C              ; 40CC
        FCB    $7E,$66,$CC              ; 40CF
        FCB    $7E,$77,$57              ; 40D2
        FCB    $7E,$76,$74              ; 40D5  stale
        FCB    $7E,$76,$2F              ; 40D8
        FCB    $7E,$75,$A9              ; 40DB
        FCB    $7E,$75,$EC              ; 40DE
        FCB    $7E,$76,$B2              ; 40E1
        FCB    $7E,$76,$FE              ; 40E4
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 40E7
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 40F1
        FCB    $00,$00,$00,$00,$00      ; 40FB
