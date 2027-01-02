; CODE0: 점프 표

; 점프 표: T_ + 표로 뛰는 아케이드 명령의 주소. 색인은 2의 배수
T_6655:
        .word gs_new_game
        .word gs_turn_start
        .word gs_load_room
        .word gs_place_player
        .word gs_play
        .word gs_change_room
        .word gs_caught
        .word gs_turn_end
T_66B5:
        .word far_s_new_game_init
        .word far_s_new_game_clear
        .word far_s_new_game_wait
T_6741:
        .word far_s_turn_clear
        .word far_s_turn_set_flip
        .word far_s_turn_go
T_6781:
        .word far_s_room_show_start
        .word far_s_room_wait_music
        .word far_s_room_load_objects
        .word far_s_room_draw
        .word far_s_room_finish
T_6899:
        .word far_s_change_begin
        .word far_s_change_enter
        .word far_s_change_wait
        .word far_s_change_go
        .word far_s_ending_play
        .word far_s_ending_wait
        .word far_s_ending_skip
        .word far_s_ending_next_lap
T_69A1:
        .word far_s_caught_anim
        .word caught_skip
        .word far_s_caught_lose_life
        .word far_s_caught_wait
T_6A79:
        .word far_s_turn_end_check
        .word far_s_rank_clear
        .word far_s_rank_check
        .word far_s_name_entry
        .word far_s_name_show_result
        .word far_s_next_turn
T_7D1A:
        .word move_by_pad
        .word player_seated
        .word scene_dispatch
        .word player_seated
        .word far_s_state_headbutt
        .word state_doorway
        .word state_knocked
        .word state_throwing
        .word far_s_hip_bump
T_8308:
        .word far_s_r1_mid_floor
        .word far_s_r1_stair_top
        .word far_s_r1_stairs_upper
        .word far_s_r1_landing
        .word far_s_r1_stairs_lower
        .word far_s_r1_bottom_floor
        .word far_s_r1_top_floor
        .word far_s_r3_top_floor
        .word far_s_r3_stair_top
        .word far_s_r3_stairs_upper
        .word far_s_path3_seg3
        .word far_s_path3_seg4
        .word far_s_path3_seg5
        .word far_s_path3_seg6
T_7DEF:
        .word velocity_right
        .word velocity_down
        .word velocity_left
        .word velocity_up
T_7F23:
        .word limit_right
        .word limit_down
        .word limit_left
        .word limit_up
        .word undo_right
        .word undo_down
        .word undo_left
        .word undo_up
T_867B:
        .word far_s_doorway_right
        .word far_s_doorway_down
        .word far_s_doorway_left
        .word far_s_doorway_up
T_97C6:
        .word far_s_scene_hide
        .word far_s_scene_appear
        .word far_s_scene_wait
        .word far_s_scene_walk_left
        .word far_s_scene_walk_right
        .word far_s_scene_walk_left
        .word far_s_scene_end
T_9CA8:
        .word room0_clock
        .word hall_clock
        .word room2_clock
        .word hall_clock
        .word room4_clock
        .word room5_clock
        .word room2_clock
        .word room2_clock
T_A725:
        .word room0_enemies
        .word room1_enemies
        .word room2_enemies
        .word room3_enemies
        .word room4_enemies
        .word room5_enemies
        .word room6_enemies
        .word room0_teacher
        .word enter_open_door
        .word enter_spawn
        .word enter_wait
        .word enter_walk
        .word teacher_at_board
        .word teacher_chase
        .word teacher_return
        .word teacher_write
        .word teacher_approach
        .word far_s_teacher_scold
        .word teacher_go_back
T_A736:
        .word room0_teacher
        .word enter_open_door
        .word enter_spawn
        .word enter_wait
        .word enter_walk
T_B258:
        .word far_s_shot_aim
        .word far_s_shot_launch
        .word far_s_shot_fly
        .word far_s_shot_linger
        .word shot_remove
T_A9C4:
        .word far_s_throw_pose
        .word throw_release
T_AD4C:
        .word zone_check_room0
        .word zone_check_room1
        .word zone_check_room2
        .word zone_check_room3
        .word zone_check_list
        .word zone_check_list
        .word zone_check_list
T_ADE1:
        .word room1_obj1
        .word enter_open_door
        .word enter_spawn
        .word enter_wait
        .word enter_walk
T_AE01:
        .word room2_obj1
        .word enter_open_door
        .word enter_spawn
        .word enter_wait
        .word enter_walk
T_AF2D:
        .word room4_obj1
        .word enter_open_door
        .word enter_spawn
        .word enter_wait
        .word enter_walk
T_B090:
        .word cook_wait
        .word cook_windup
        .word cook_release
T_B2E4:
        .word far_s_volley_wait
        .word volley_aim
        .word far_s_volley_next
        .word volley_fly
T_B3FF:
        .word far_s_volley_shot_fly
        .word far_s_shot_linger
        .word shot_remove
T_A75F:
        .word teacher_at_board
        .word teacher_chase
        .word teacher_return
T_A780:
        .word teacher_write
        .word teacher_approach
        .word far_s_teacher_scold
        .word teacher_go_back
T_AF0A:
        .word room3_obj1
        .word enter_open_door
        .word enter_spawn
        .word enter_wait
        .word enter_walk
T_B45B:
        .word far_s_corridor1_sec0
        .word far_s_corridor1_sec1
        .word far_s_corridor1_sec2
        .word far_s_corridor1_sec3
        .word far_s_corridor1_sec4
        .word far_s_corridor1_sec5
        .word far_s_corridor1_sec6
T_B5C4:
        .word far_s_corridor3_sec0
        .word far_s_corridor3_sec1
        .word far_s_corridor3_sec2
        .word far_s_corridor3_sec3
        .word far_s_corridor3_sec4
        .word far_s_corridor3_sec5
        .word far_s_corridor3_sec6
T_B6E1:
        .word far_s_chaser2_r1_seg0
        .word far_s_corridor1_sec1
        .word far_s_corridor1_sec2
        .word far_s_corridor1_sec3
        .word far_s_corridor1_sec4
        .word far_s_chaser2_r1_seg5
        .word far_s_chaser2_r1_seg6
T_B81B:
        .word far_s_chaser2_r3_seg0
        .word far_s_corridor3_sec1
        .word far_s_corridor3_sec2
        .word far_s_corridor3_sec3
        .word far_s_corridor3_sec4
        .word far_s_chaser2_r3_seg5
        .word far_s_chaser2_r3_seg6
T_B871:
        .word far_s_thrower_wait
        .word far_s_thrower_enter
        .word thrower_aim
        .word thrower_leave
T_B9C8:
        .word far_s_thrown_fly
        .word thrown_end
