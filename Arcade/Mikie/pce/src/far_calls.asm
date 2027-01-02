; 먼 호출: 다른 코드 세그먼트의 루틴을 부르는 작은 연결 루틴. 자주 불리는 것은 매크로 farcall, 나머지는 번호로 far_small 을 거친다

far_s_room_step:
        farcall room_step, CODEBANK+2
far_n_frame_end:
        farcall frame_end, NATIVEBANK
far_s_items_update:
        ldy #0
        jmp far_small
far_s_choose_dir:
        ldy #1
        jmp far_small
far_s_point_blocked:
        ldy #2
        jmp far_small
far_s_level_param:
        ldy #3
        jmp far_small
far_s_anim_step:
        ldy #4
        jmp far_small
far_s_velocity_left:
        ldy #5
        jmp far_small
far_s_dancer_kick:
        ldy #6
        jmp far_small
far_s_velocity_right:
        ldy #7
        jmp far_small
far_s_garden_scenery:
        ldy #8
        jmp far_small
far_s_check_obstacles:
        ldy #9
        jmp far_small
far_s_too_many_visits:
        ldy #10
        jmp far_small
far_s_calc_draw_flip:
        ldy #11
        jmp far_small
far_s_build_sprites:
        ldy #12
        jmp far_small
far_s_velocity_down_only:
        ldy #13
        jmp far_small
far_s_velocity_up_only:
        ldy #14
        jmp far_small
far_s_anim_set:
        ldy #15
        jmp far_small
far_s_snd_headbutt:
        ldy #16
        jmp far_small
far_s_scale_dx:
        ldy #17
        jmp far_small
far_s_teacher_write_move:
        ldy #18
        jmp far_small
far_s_find_student:
        ldy #19
        jmp far_small
far_s_post_task:
        ldy #20
        jmp far_small
far_s_knock_down:
        ldy #21
        jmp far_small
far_s_award_points:
        ldy #22
        jmp far_small
far_s_reverse_dir:
        ldy #23
        jmp far_small
far_s_aim_setup:
        ldy #24
        jmp far_small
far_s_set_dir_velocity:
        ldy #25
        jmp far_small
far_s_snd_letter:
        ldy #26
        jmp far_small
far_s_snd_hall_throw:
        ldy #27
        jmp far_small
far_s_open_entry_door:
        ldy #28
        jmp far_small
far_s_spawn_chaser:
        ldy #29
        jmp far_small
far_s_snd_garden_ambient:
        ldy #30
        jmp far_small
far_s_close_entry_door:
        ldy #31
        jmp far_small
far_s_player_room_init:
        ldy #32
        jmp far_small
far_s_snd_request:
        ldy #33
        jmp far_small
far_s_snd_throw:
        ldy #34
        jmp far_small
far_s_on_player_caught:
        ldy #35
        jmp far_small
far_s_check_furniture:
        ldy #36
        jmp far_small
far_s_snd_stop:
        ldy #37
        jmp far_small
far_s_place_at_seat:
        ldy #38
        jmp far_small
far_s_snd_room_ready:
        ldy #39
        jmp far_small
far_s_snd_coin:
        ldy #40
        jmp far_small
far_s_snd_extra_life:
        ldy #41
        jmp far_small
far_s_c_6097:
        ldy #42
        jmp far_small
far_s_irq_handler:
        ldy #43
        jmp far_small
far_s_task_loop:
        ldy #44
        jmp far_small
far_s_new_game_init:
        ldy #45
        jmp far_small
far_s_new_game_clear:
        ldy #46
        jmp far_small
far_s_new_game_wait:
        ldy #47
        jmp far_small
far_s_turn_clear:
        ldy #48
        jmp far_small
far_s_turn_set_flip:
        ldy #49
        jmp far_small
far_s_turn_go:
        ldy #50
        jmp far_small
far_s_room_show_start:
        ldy #51
        jmp far_small
far_s_room_wait_music:
        ldy #52
        jmp far_small
far_s_room_load_objects:
        ldy #53
        jmp far_small
far_s_room_draw:
        ldy #54
        jmp far_small
far_s_room_finish:
        ldy #55
        jmp far_small
far_s_change_begin:
        ldy #56
        jmp far_small
far_s_change_enter:
        ldy #57
        jmp far_small
far_s_change_wait:
        ldy #58
        jmp far_small
far_s_change_go:
        ldy #59
        jmp far_small
far_s_ending_play:
        ldy #60
        jmp far_small
far_s_ending_wait:
        ldy #61
        jmp far_small
far_s_ending_skip:
        ldy #62
        jmp far_small
far_s_ending_next_lap:
        ldy #63
        jmp far_small
far_s_caught_anim:
        ldy #64
        jmp far_small
far_s_caught_lose_life:
        ldy #65
        jmp far_small
far_s_caught_wait:
        ldy #66
        jmp far_small
far_s_turn_end_check:
        ldy #67
        jmp far_small
far_s_rank_clear:
        ldy #68
        jmp far_small
far_s_rank_check:
        ldy #69
        jmp far_small
far_s_name_entry:
        ldy #70
        jmp far_small
far_s_name_show_result:
        ldy #71
        jmp far_small
far_s_next_turn:
        ldy #72
        jmp far_small
far_s_state_headbutt:
        ldy #73
        jmp far_small
far_s_hip_bump:
        ldy #74
        jmp far_small
far_s_r1_mid_floor:
        ldy #75
        jmp far_small
far_s_r1_stair_top:
        ldy #76
        jmp far_small
far_s_r1_stairs_upper:
        ldy #77
        jmp far_small
far_s_r1_landing:
        ldy #78
        jmp far_small
far_s_r1_stairs_lower:
        ldy #79
        jmp far_small
far_s_r1_bottom_floor:
        ldy #80
        jmp far_small
far_s_r1_top_floor:
        ldy #81
        jmp far_small
far_s_r3_top_floor:
        ldy #82
        jmp far_small
far_s_r3_stair_top:
        ldy #83
        jmp far_small
far_s_r3_stairs_upper:
        ldy #84
        jmp far_small
far_s_path3_seg3:
        ldy #85
        jmp far_small
far_s_path3_seg4:
        ldy #86
        jmp far_small
far_s_path3_seg5:
        ldy #87
        jmp far_small
far_s_path3_seg6:
        ldy #88
        jmp far_small
far_s_doorway_right:
        ldy #89
        jmp far_small
far_s_doorway_down:
        ldy #90
        jmp far_small
far_s_doorway_left:
        ldy #91
        jmp far_small
far_s_doorway_up:
        ldy #92
        jmp far_small
far_s_stub_8729:
        ldy #93
        jmp far_small
far_s_stub_8728:
        ldy #94
        jmp far_small
far_s_scene_hide:
        ldy #95
        jmp far_small
far_s_scene_appear:
        ldy #96
        jmp far_small
far_s_scene_wait:
        ldy #97
        jmp far_small
far_s_scene_walk_left:
        ldy #98
        jmp far_small
far_s_scene_walk_right:
        ldy #99
        jmp far_small
far_s_scene_end:
        ldy #100
        jmp far_small
far_s_snd_time_warning:
        ldy #101
        jmp far_small
far_s_teacher_scold:
        ldy #102
        jmp far_small
far_s_shot_aim:
        ldy #103
        jmp far_small
far_s_shot_launch:
        ldy #104
        jmp far_small
far_s_shot_fly:
        ldy #105
        jmp far_small
far_s_shot_linger:
        ldy #106
        jmp far_small
far_s_throw_pose:
        ldy #107
        jmp far_small
far_s_volley_wait:
        ldy #108
        jmp far_small
far_s_volley_next:
        ldy #109
        jmp far_small
far_s_volley_shot_fly:
        ldy #110
        jmp far_small
far_s_corridor1_sec0:
        ldy #111
        jmp far_small
far_s_corridor1_sec1:
        ldy #112
        jmp far_small
far_s_corridor1_sec2:
        ldy #113
        jmp far_small
far_s_corridor1_sec3:
        ldy #114
        jmp far_small
far_s_corridor1_sec4:
        ldy #115
        jmp far_small
far_s_corridor1_sec5:
        ldy #116
        jmp far_small
far_s_corridor1_sec6:
        ldy #117
        jmp far_small
far_s_corridor3_sec0:
        ldy #118
        jmp far_small
far_s_corridor3_sec1:
        ldy #119
        jmp far_small
far_s_corridor3_sec2:
        ldy #120
        jmp far_small
far_s_corridor3_sec3:
        ldy #121
        jmp far_small
far_s_corridor3_sec4:
        ldy #122
        jmp far_small
far_s_corridor3_sec5:
        ldy #123
        jmp far_small
far_s_corridor3_sec6:
        ldy #124
        jmp far_small
far_s_chaser2_r1_seg0:
        ldy #125
        jmp far_small
far_s_chaser2_r1_seg5:
        ldy #126
        jmp far_small
far_s_chaser2_r1_seg6:
        ldy #127
        jmp far_small
far_s_chaser2_r3_seg0:
        ldy #128
        jmp far_small
far_s_chaser2_r3_seg5:
        ldy #129
        jmp far_small
far_s_chaser2_r3_seg6:
        ldy #130
        jmp far_small
far_s_thrower_wait:
        ldy #131
        jmp far_small
far_s_thrower_enter:
        ldy #132
        jmp far_small
far_s_thrown_fly:
        ldy #133
        jmp far_small
far_s_place_logo:
        ldy #134
        jmp far_small
far_s_read_player_input:
        ldy #135
        jmp far_small
far_s_state_game:
        ldy #136
        jmp far_small
far_s_check_konami_nam:
        ldy #137
        jmp far_small
far_s_gs_load_room:
        ldy #138
        jmp far_small
far_s_gs_place_player:
        ldy #139
        jmp far_small
far_s_gs_play:
        ldy #140
        jmp far_small
far_s_gs_change_room:
        ldy #141
        jmp far_small
far_s_gs_caught:
        ldy #142
        jmp far_small
far_s_open_push:
        ldy #143
        jmp far_small
far_s_open_walk_right:
        ldy #144
        jmp far_small
far_s_shot_remove:
        ldy #145
        jmp far_small
far_s_snd_heart_out:
        ldy #146
        jmp far_small
NSMALL = 147
fs_lo:  .byte <(items_update), <(choose_dir), <(point_blocked), <(level_param), <(anim_step), <(velocity_left), <(dancer_kick), <(velocity_right), <(garden_scenery), <(check_obstacles), <(too_many_visits), <(calc_draw_flip), <(build_sprites), <(velocity_down_only), <(velocity_up_only), <(anim_set), <(snd_headbutt), <(scale_dx), <(teacher_write_move), <(find_student), <(post_task), <(knock_down), <(award_points), <(reverse_dir), <(aim_setup), <(set_dir_velocity), <(snd_letter), <(snd_hall_throw), <(open_entry_door), <(spawn_chaser), <(snd_garden_ambient), <(close_entry_door), <(player_room_init), <(snd_request), <(snd_throw), <(on_player_caught), <(check_furniture), <(snd_stop), <(place_at_seat), <(snd_room_ready), <(snd_coin), <(snd_extra_life), <(c_6097), <(irq_handler), <(task_loop), <(new_game_init), <(new_game_clear), <(new_game_wait), <(turn_clear), <(turn_set_flip), <(turn_go), <(room_show_start), <(room_wait_music), <(room_load_objects), <(room_draw), <(room_finish), <(change_begin), <(change_enter), <(change_wait), <(change_go), <(ending_play), <(ending_wait), <(ending_skip), <(ending_next_lap), <(caught_anim), <(caught_lose_life), <(caught_wait), <(turn_end_check), <(rank_clear), <(rank_check), <(name_entry), <(name_show_result), <(next_turn), <(state_headbutt), <(hip_bump), <(r1_mid_floor), <(r1_stair_top), <(r1_stairs_upper), <(r1_landing), <(r1_stairs_lower), <(r1_bottom_floor), <(r1_top_floor), <(r3_top_floor), <(r3_stair_top), <(r3_stairs_upper), <(path3_seg3), <(path3_seg4), <(path3_seg5), <(path3_seg6), <(doorway_right), <(doorway_down), <(doorway_left), <(doorway_up), <(stub_8729), <(stub_8728), <(scene_hide), <(scene_appear), <(scene_wait), <(scene_walk_left), <(scene_walk_right), <(scene_end), <(snd_time_warning), <(teacher_scold), <(shot_aim), <(shot_launch), <(shot_fly), <(shot_linger), <(throw_pose), <(volley_wait), <(volley_next), <(volley_shot_fly), <(corridor1_sec0), <(corridor1_sec1), <(corridor1_sec2), <(corridor1_sec3), <(corridor1_sec4), <(corridor1_sec5), <(corridor1_sec6), <(corridor3_sec0), <(corridor3_sec1), <(corridor3_sec2), <(corridor3_sec3), <(corridor3_sec4), <(corridor3_sec5), <(corridor3_sec6), <(chaser2_r1_seg0), <(chaser2_r1_seg5), <(chaser2_r1_seg6), <(chaser2_r3_seg0), <(chaser2_r3_seg5), <(chaser2_r3_seg6), <(thrower_wait), <(thrower_enter), <(thrown_fly), <(place_logo), <(read_player_input), <(state_game), <(check_konami_nam), <(gs_load_room), <(gs_place_player), <(gs_play), <(gs_change_room), <(gs_caught), <(open_push), <(open_walk_right), <(shot_remove), <(snd_heart_out)
fs_hi:  .byte >(items_update), >(choose_dir), >(point_blocked), >(level_param), >(anim_step), >(velocity_left), >(dancer_kick), >(velocity_right), >(garden_scenery), >(check_obstacles), >(too_many_visits), >(calc_draw_flip), >(build_sprites), >(velocity_down_only), >(velocity_up_only), >(anim_set), >(snd_headbutt), >(scale_dx), >(teacher_write_move), >(find_student), >(post_task), >(knock_down), >(award_points), >(reverse_dir), >(aim_setup), >(set_dir_velocity), >(snd_letter), >(snd_hall_throw), >(open_entry_door), >(spawn_chaser), >(snd_garden_ambient), >(close_entry_door), >(player_room_init), >(snd_request), >(snd_throw), >(on_player_caught), >(check_furniture), >(snd_stop), >(place_at_seat), >(snd_room_ready), >(snd_coin), >(snd_extra_life), >(c_6097), >(irq_handler), >(task_loop), >(new_game_init), >(new_game_clear), >(new_game_wait), >(turn_clear), >(turn_set_flip), >(turn_go), >(room_show_start), >(room_wait_music), >(room_load_objects), >(room_draw), >(room_finish), >(change_begin), >(change_enter), >(change_wait), >(change_go), >(ending_play), >(ending_wait), >(ending_skip), >(ending_next_lap), >(caught_anim), >(caught_lose_life), >(caught_wait), >(turn_end_check), >(rank_clear), >(rank_check), >(name_entry), >(name_show_result), >(next_turn), >(state_headbutt), >(hip_bump), >(r1_mid_floor), >(r1_stair_top), >(r1_stairs_upper), >(r1_landing), >(r1_stairs_lower), >(r1_bottom_floor), >(r1_top_floor), >(r3_top_floor), >(r3_stair_top), >(r3_stairs_upper), >(path3_seg3), >(path3_seg4), >(path3_seg5), >(path3_seg6), >(doorway_right), >(doorway_down), >(doorway_left), >(doorway_up), >(stub_8729), >(stub_8728), >(scene_hide), >(scene_appear), >(scene_wait), >(scene_walk_left), >(scene_walk_right), >(scene_end), >(snd_time_warning), >(teacher_scold), >(shot_aim), >(shot_launch), >(shot_fly), >(shot_linger), >(throw_pose), >(volley_wait), >(volley_next), >(volley_shot_fly), >(corridor1_sec0), >(corridor1_sec1), >(corridor1_sec2), >(corridor1_sec3), >(corridor1_sec4), >(corridor1_sec5), >(corridor1_sec6), >(corridor3_sec0), >(corridor3_sec1), >(corridor3_sec2), >(corridor3_sec3), >(corridor3_sec4), >(corridor3_sec5), >(corridor3_sec6), >(chaser2_r1_seg0), >(chaser2_r1_seg5), >(chaser2_r1_seg6), >(chaser2_r3_seg0), >(chaser2_r3_seg5), >(chaser2_r3_seg6), >(thrower_wait), >(thrower_enter), >(thrown_fly), >(place_logo), >(read_player_input), >(state_game), >(check_konami_nam), >(gs_load_room), >(gs_place_player), >(gs_play), >(gs_change_room), >(gs_caught), >(open_push), >(open_walk_right), >(shot_remove), >(snd_heart_out)
fs_bank: .byte <(CODEBANK+4), <(CODEBANK+4), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+6), <(CODEBANK+0), <(CODEBANK+4), <(CODEBANK+0), <(CODEBANK+8), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+2), <(CODEBANK+0), <(CODEBANK+6), <(CODEBANK+2), <(CODEBANK+4), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+4), <(CODEBANK+0), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+8), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+6), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+0), <(CODEBANK+2), <(CODEBANK+8), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+6), <(CODEBANK+4), <(CODEBANK+4), <(CODEBANK+4), <(CODEBANK+4), <(CODEBANK+2), <(CODEBANK+4), <(CODEBANK+8), <(CODEBANK+2), <(CODEBANK+4), <(CODEBANK+2), <(CODEBANK+6), <(CODEBANK+4), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+4), <(CODEBANK+4), <(CODEBANK+2), <(CODEBANK+4), <(CODEBANK+4), <(CODEBANK+4), <(CODEBANK+4), <(CODEBANK+8), <(CODEBANK+4), <(CODEBANK+4), <(CODEBANK+4), <(CODEBANK+4), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+4), <(CODEBANK+6), <(CODEBANK+2), <(CODEBANK+6), <(CODEBANK+6), <(CODEBANK+6), <(CODEBANK+6), <(CODEBANK+6), <(CODEBANK+6), <(CODEBANK+6), <(CODEBANK+6), <(CODEBANK+6), <(CODEBANK+6), <(CODEBANK+6), <(CODEBANK+6), <(CODEBANK+6), <(CODEBANK+6), <(CODEBANK+8), <(CODEBANK+8), <(CODEBANK+8), <(CODEBANK+8), <(CODEBANK+6), <(CODEBANK+6), <(CODEBANK+2), <(CODEBANK+8), <(CODEBANK+8), <(CODEBANK+8), <(CODEBANK+8), <(CODEBANK+8), <(CODEBANK+2), <(CODEBANK+8), <(CODEBANK+4), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+8), <(CODEBANK+4), <(CODEBANK+8), <(CODEBANK+2), <(CODEBANK+6), <(CODEBANK+6), <(CODEBANK+6), <(CODEBANK+6), <(CODEBANK+6), <(CODEBANK+6), <(CODEBANK+6), <(CODEBANK+6), <(CODEBANK+6), <(CODEBANK+6), <(CODEBANK+6), <(CODEBANK+6), <(CODEBANK+6), <(CODEBANK+6), <(CODEBANK+6), <(CODEBANK+6), <(CODEBANK+6), <(CODEBANK+6), <(CODEBANK+6), <(CODEBANK+6), <(CODEBANK+6), <(CODEBANK+8), <(CODEBANK+8), <(CODEBANK+4), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+2), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+0), <(CODEBANK+2)
