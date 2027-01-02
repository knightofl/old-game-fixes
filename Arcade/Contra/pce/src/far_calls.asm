; 먼 호출: 다른 코드 세그먼트의 루틴을 부르는 작은 연결 루틴. 자주 불리는 것은 매크로 farcall, 나머지는 번호로 far_small 을 거친다

far_s_shots_update:
        farcall shots_update, CODEBANK+4
far_s_player_dispatch:
        farcall player_dispatch, CODEBANK+4
far_s_comp_place:
        farcall comp_place, CODEBANK+4
far_s_obj_animate:
        farcall obj_animate, CODEBANK+4
far_n_title_draw_tiles:
        farcall title_draw_tiles, NATIVEBANK
far_n_cmd_clear_screen:
        farcall cmd_clear_screen, NATIVEBANK
far_n_boot:
        farcall boot, NATIVEBANK
far_n_frame_end:
        farcall frame_end, NATIVEBANK
far_n_bg_reset_n:
        farcall bg_reset_n, NATIVEBANK
far_n_still_n:
        farcall still_n, NATIVEBANK
far_n_walls_n:
        farcall walls_n, NATIVEBANK
far_n_room_n:
        farcall room_n, NATIVEBANK
far_n_core_n:
        farcall core_n, NATIVEBANK
far_n_repl_n:
        farcall repl_n, NATIVEBANK
far_s_obj_move:
        ldy #0
        jmp far_small
far_s_enemy_damage_drop_item:
        ldy #1
        jmp far_small
far_s_map_type_at:
        ldy #2
        jmp far_small
far_s_shot_side_start:
        ldy #3
        jmp far_small
far_s_enemy_damage:
        ldy #4
        jmp far_small
far_s_script_set:
        ldy #5
        jmp far_small
far_s_corridor_shot_init:
        ldy #6
        jmp far_small
far_s_shot_far_start:
        ldy #7
        jmp far_small
far_s_plr_aim_turn:
        ldy #8
        jmp far_small
far_s_foe_fall:
        ldy #9
        jmp far_small
far_s_obj_fall:
        ldy #10
        jmp far_small
far_s_boss_flash:
        ldy #11
        jmp far_small
far_s_boss_edge_check:
        ldy #12
        jmp far_small
far_s_map_a_find_strip:
        ldy #13
        jmp far_small
far_s_enemy_damage_y:
        ldy #14
        jmp far_small
far_s_map_a_dest_row:
        ldy #15
        jmp far_small
far_s_map_draw_row:
        ldy #16
        jmp far_small
far_s_maze_dir_blocked:
        ldy #17
        jmp far_small
far_s_platform_find:
        ldy #18
        jmp far_small
far_s_player_set_body:
        ldy #19
        jmp far_small
far_s_cfoe_remove_at_side:
        ldy #20
        jmp far_small
far_s_enemy_anim_start:
        ldy #21
        jmp far_small
far_s_sound_request:
        ldy #22
        jmp far_small
far_s_en_speed_to_target:
        ldy #23
        jmp far_small
far_s_plr_scroll:
        ldy #24
        jmp far_small
far_s_enemy_anim_step:
        ldy #25
        jmp far_small
far_s_player_fit_floor:
        ldy #26
        jmp far_small
far_s_sound_request_b0_mapped:
        ldy #27
        jmp far_small
far_s_burst_3_step:
        ldy #28
        jmp far_small
far_s_foe_init_y_bit8_parts:
        ldy #29
        jmp far_small
far_s_enemy_spawn:
        ldy #30
        jmp far_small
far_s_foe_choose_target:
        ldy #31
        jmp far_small
far_s_eshot_land:
        ldy #32
        jmp far_small
far_s_corridor_anim_body:
        ldy #33
        jmp far_small
far_s_player_set_gun:
        ldy #34
        jmp far_small
far_s_map_a_dest_col:
        ldy #35
        jmp far_small
far_s_map_draw_col_chip1:
        ldy #36
        jmp far_small
far_s_foe_on_ground:
        ldy #37
        jmp far_small
far_s_loc_DE9A:
        ldy #38
        jmp far_small
far_s_spawn_type0_pick:
        ldy #39
        jmp far_small
far_s_spawn_foe:
        ldy #40
        jmp far_small
far_s_foe_set_status_u:
        ldy #41
        jmp far_small
far_s_foe_new:
        ldy #42
        jmp far_small
far_s_spawn_h_set_timer:
        ldy #43
        jmp far_small
far_s_spawn_h_pick:
        ldy #44
        jmp far_small
far_s_map_replace_blocks:
        ldy #45
        jmp far_small
far_s_map_cell_at:
        ldy #46
        jmp far_small
far_s_cmd_add:
        ldy #47
        jmp far_small
far_s_eshoot_sound_0c:
        ldy #48
        jmp far_small
far_s_stage5_skip_wait:
        ldy #49
        jmp far_small
far_s_color_anim_start:
        ldy #50
        jmp far_small
far_s_set_sizes_hp:
        ldy #51
        jmp far_small
far_s_target_nearest_player:
        ldy #52
        jmp far_small
far_s_aim_at_target:
        ldy #53
        jmp far_small
far_s_eshot_find_free:
        ldy #54
        jmp far_small
far_s_script_set_body:
        ldy #55
        jmp far_small
far_s_enemy_free:
        ldy #56
        jmp far_small
far_s_eshot_fire:
        ldy #57
        jmp far_small
far_s_accel_to_target:
        ldy #58
        jmp far_small
far_s_loc_E833:
        ldy #59
        jmp far_small
far_s_eshoot_init:
        ldy #60
        jmp far_small
far_s_enemy_color_start:
        ldy #61
        jmp far_small
far_s_burst_restart:
        ldy #62
        jmp far_small
far_s_loc_E2F4:
        ldy #63
        jmp far_small
far_s_foe_start_run:
        ldy #64
        jmp far_small
far_s_motion_script_start:
        ldy #65
        jmp far_small
far_s_spawn_v_set_timer:
        ldy #66
        jmp far_small
far_s_spawn_v_get_x:
        ldy #67
        jmp far_small
far_s_still_draw_map_a:
        ldy #68
        jmp far_small
far_s_scroll_distance_reset:
        ldy #69
        jmp far_small
far_s_maze_draw_room:
        ldy #70
        jmp far_small
far_s_base_map_draw:
        ldy #71
        jmp far_small
far_s_base_timer_start:
        ldy #72
        jmp far_small
far_s_foe_free:
        ldy #73
        jmp far_small
far_s_spawn_script_start:
        ldy #74
        jmp far_small
far_s_foe7_start:
        ldy #75
        jmp far_small
far_s_foe_set_status:
        ldy #76
        jmp far_small
far_s_objs_clear:
        ldy #77
        jmp far_small
far_s_kill_everything:
        ldy #78
        jmp far_small
far_s_spawn_corridor_pick:
        ldy #79
        jmp far_small
far_s_spawn_foe_of_8:
        ldy #80
        jmp far_small
far_s_set_sizes_scaled_hp:
        ldy #81
        jmp far_small
far_s_shots_clear:
        ldy #82
        jmp far_small
far_s_generators_init:
        ldy #83
        jmp far_small
far_s_c0_644C:
        ldy #84
        jmp far_small
far_s_irq_handler:
        ldy #85
        jmp far_small
far_s_cmd_loop:
        ldy #86
        jmp far_small
far_s_snd_die_28:
        ldy #87
        jmp far_small
far_s_snd_die_1f:
        ldy #88
        jmp far_small
far_s_snd_die_22:
        ldy #89
        jmp far_small
far_s_snd_die_29b:
        ldy #90
        jmp far_small
far_s_snd_die_23:
        ldy #91
        jmp far_small
far_s_spawn_script_step:
        ldy #92
        jmp far_small
far_s_foes_kill_all:
        ldy #93
        jmp far_small
far_s_homing_start:
        ldy #94
        jmp far_small
far_s_enemy_score:
        ldy #95
        jmp far_small
far_s_dropper_1a_step:
        ldy #96
        jmp far_small
far_s_shot_group_spawn:
        ldy #97
        jmp far_small
far_s_eshoot_lob:
        ldy #98
        jmp far_small
far_s_flyer_main:
        ldy #99
        jmp far_small
far_s_enemy_01_weapon_box:
        ldy #100
        jmp far_small
far_s_item_main:
        ldy #101
        jmp far_small
far_s_blast_main:
        ldy #102
        jmp far_small
far_s_core0c_main:
        ldy #103
        jmp far_small
far_s_gun_e_main:
        ldy #104
        jmp far_small
far_s_target_10_main:
        ldy #105
        jmp far_small
far_s_target_11_main:
        ldy #106
        jmp far_small
far_s_after_blast_main:
        ldy #107
        jmp far_small
far_s_gun_13_main:
        ldy #108
        jmp far_small
far_s_gun_14_main:
        ldy #109
        jmp far_small
far_s_boss_15_main:
        ldy #110
        jmp far_small
far_s_core18_main:
        ldy #111
        jmp far_small
far_s_dropper_1a_main:
        ldy #112
        jmp far_small
far_s_sway_1b_main:
        ldy #113
        jmp far_small
far_s_gun_1c_main:
        ldy #114
        jmp far_small
far_s_gun_1d_main:
        ldy #115
        jmp far_small
far_s_target_1e_main:
        ldy #116
        jmp far_small
far_s_bouncer_1f_main:
        ldy #117
        jmp far_small
far_s_car_main:
        ldy #118
        jmp far_small
far_s_blast_21_main:
        ldy #119
        jmp far_small
far_s_lift_right_main:
        ldy #120
        jmp far_small
far_s_lift_left_main:
        ldy #121
        jmp far_small
far_s_item24_main:
        ldy #122
        jmp far_small
far_s_thrown_26_main:
        ldy #123
        jmp far_small
far_s_burst_28_main:
        ldy #124
        jmp far_small
far_s_boss_blast_main:
        ldy #125
        jmp far_small
far_s_homing_2e_main:
        ldy #126
        jmp far_small
far_s_hatch_2f_main:
        ldy #127
        jmp far_small
far_s_emitter_main:
        ldy #128
        jmp far_small
far_s_boss_34_main:
        ldy #129
        jmp far_small
far_s_flyer_35_main:
        ldy #130
        jmp far_small
far_s_egg_36_main:
        ldy #131
        jmp far_small
far_s_egg_37_main:
        ldy #132
        jmp far_small
far_s_creature_38_main:
        ldy #133
        jmp far_small
far_s_creature_39_main:
        ldy #134
        jmp far_small
far_s_boss_3a_main:
        ldy #135
        jmp far_small
far_s_blast_3b_main:
        ldy #136
        jmp far_small
far_s_press_3d_main:
        ldy #137
        jmp far_small
far_s_press_3e_main:
        ldy #138
        jmp far_small
far_s_press_3f_main:
        ldy #139
        jmp far_small
far_s_homing_40_main:
        ldy #140
        jmp far_small
far_s_switch_41_main:
        ldy #141
        jmp far_small
far_s_switch_42_main:
        ldy #142
        jmp far_small
far_s_lives_add_and_draw:
        ldy #143
        jmp far_small
far_s_player_record_init:
        ldy #144
        jmp far_small
far_s_lives_draw_one:
        ldy #145
        jmp far_small
far_s_orbit_part_init:
        ldy #146
        jmp far_small
far_s_orbit_part_move:
        ldy #147
        jmp far_small
far_s_boss_setup:
        ldy #148
        jmp far_small
far_s_boss_walk_in:
        ldy #149
        jmp far_small
far_s_jumper_fight:
        ldy #150
        jmp far_small
far_s_dropper_update:
        ldy #151
        jmp far_small
far_s_boss_set_status:
        ldy #152
        jmp far_small
far_s_boss_place_parts:
        ldy #153
        jmp far_small
far_s_boss_center_part2:
        ldy #154
        jmp far_small
far_s_anim4_update:
        ldy #155
        jmp far_small
far_s_launch_explode:
        ldy #156
        jmp far_small
far_s_launch_explode_start:
        ldy #157
        jmp far_small
far_s_lander_begin:
        ldy #158
        jmp far_small
far_s_lander_fall:
        ldy #159
        jmp far_small
far_s_lander_settle:
        ldy #160
        jmp far_small
far_s_lander_run:
        ldy #161
        jmp far_small
far_s_diver_begin:
        ldy #162
        jmp far_small
far_s_diver_fly:
        ldy #163
        jmp far_small
far_s_diver_dive:
        ldy #164
        jmp far_small
far_s_diver_roll:
        ldy #165
        jmp far_small
far_s_obj_add_speed:
        ldy #166
        jmp far_small
far_s_collide_type5:
        ldy #167
        jmp far_small
far_s_player_redraw:
        ldy #168
        jmp far_small
far_s_shot_beam_copy:
        ldy #169
        jmp far_small
far_s_script_set_by_dir:
        ldy #170
        jmp far_small
far_s_eshot1_fall:
        ldy #171
        jmp far_small
far_s_eshot1_start:
        ldy #172
        jmp far_small
far_s_eshot1_roll:
        ldy #173
        jmp far_small
far_s_eshot1_drop:
        ldy #174
        jmp far_small
far_s_eshot2_fly:
        ldy #175
        jmp far_small
far_s_eshot3_rise:
        ldy #176
        jmp far_small
far_s_eshot3_burst:
        ldy #177
        jmp far_small
far_s_eshot4_fly:
        ldy #178
        jmp far_small
far_s_eshot5_start:
        ldy #179
        jmp far_small
far_s_eshot5_wait:
        ldy #180
        jmp far_small
far_s_eshot5_fall:
        ldy #181
        jmp far_small
far_s_eshot8_start:
        ldy #182
        jmp far_small
far_s_disc_update:
        ldy #183
        jmp far_small
far_s_triple_begin:
        ldy #184
        jmp far_small
far_s_foe4_leaper:
        ldy #185
        jmp far_small
far_s_foe10_edge_stopper:
        ldy #186
        jmp far_small
far_s_foe_run:
        ldy #187
        jmp far_small
far_s_foe1_start:
        ldy #188
        jmp far_small
far_s_foe1_run:
        ldy #189
        jmp far_small
far_s_foe1_shoot:
        ldy #190
        jmp far_small
far_s_foe2_start:
        ldy #191
        jmp far_small
far_s_foe2_run:
        ldy #192
        jmp far_small
far_s_foe2_shoot:
        ldy #193
        jmp far_small
far_s_foe3_fire:
        ldy #194
        jmp far_small
far_s_foe3_recoil:
        ldy #195
        jmp far_small
far_s_foe7_wait:
        ldy #196
        jmp far_small
far_s_foe7_fire:
        ldy #197
        jmp far_small
far_s_foe7_after_shot:
        ldy #198
        jmp far_small
far_s_foe7_close:
        ldy #199
        jmp far_small
far_s_foe11_wait:
        ldy #200
        jmp far_small
far_s_foe8_init:
        ldy #201
        jmp far_small
far_s_foeB_start:
        ldy #202
        jmp far_small
far_s_foeB_run:
        ldy #203
        jmp far_small
far_s_foeB_throw:
        ldy #204
        jmp far_small
far_s_foeC_start:
        ldy #205
        jmp far_small
far_s_foeC_fire:
        ldy #206
        jmp far_small
far_s_foeC_after_shot:
        ldy #207
        jmp far_small
far_s_foeC_hit_test:
        ldy #208
        jmp far_small
far_s_foeA_dying:
        ldy #209
        jmp far_small
far_s_foeA_start:
        ldy #210
        jmp far_small
far_s_foeA_work:
        ldy #211
        jmp far_small
far_s_foe14_start:
        ldy #212
        jmp far_small
far_s_foe14_drive:
        ldy #213
        jmp far_small
far_s_cshot1_lob:
        ldy #214
        jmp far_small
far_s_cshot_explode:
        ldy #215
        jmp far_small
far_s_cshot0_wait:
        ldy #216
        jmp far_small
far_s_cshot0_fly:
        ldy #217
        jmp far_small
far_s_cshot0_end:
        ldy #218
        jmp far_small
far_s_cfoe0_walker:
        ldy #219
        jmp far_small
far_s_cfoe2_group:
        ldy #220
        jmp far_small
far_s_cfoe5_special:
        ldy #221
        jmp far_small
far_s_cfoe1_start:
        ldy #222
        jmp far_small
far_s_cfoe1_jump:
        ldy #223
        jmp far_small
far_s_cfoe1_stand:
        ldy #224
        jmp far_small
far_s_cfoe_start_walk:
        ldy #225
        jmp far_small
far_s_cfoe3_walk:
        ldy #226
        jmp far_small
far_s_cfoe4_start:
        ldy #227
        jmp far_small
far_s_cfoe4_run:
        ldy #228
        jmp far_small
far_s_foe21_work:
        ldy #229
        jmp far_small
far_s_eshot_aimed:
        ldy #230
        jmp far_small
far_s_maze_step_play:
        ldy #231
        jmp far_small
far_s_maze_go_forward:
        ldy #232
        jmp far_small
far_s_palette_load_nr:
        ldy #233
        jmp far_small
far_s_stage0_color_anim:
        ldy #234
        jmp far_small
far_s_base_color_anim:
        ldy #235
        jmp far_small
far_s_stage2_color_anim:
        ldy #236
        jmp far_small
far_s_stage3_color_anim:
        ldy #237
        jmp far_small
far_s_stage5_color_anim:
        ldy #238
        jmp far_small
far_s_blast_b_main:
        ldy #239
        jmp far_small
far_s_gun_d_main:
        ldy #240
        jmp far_small
far_s_enemy_0f_map_marker:
        ldy #241
        jmp far_small
far_s_loop16_main:
        ldy #242
        jmp far_small
far_s_mover17_main:
        ldy #243
        jmp far_small
far_s_platform_main:
        ldy #244
        jmp far_small
far_s_target_25_main:
        ldy #245
        jmp far_small
far_s_burst_27_main:
        ldy #246
        jmp far_small
far_s_loop2a_main:
        ldy #247
        jmp far_small
far_s_loop2b_main:
        ldy #248
        jmp far_small
far_s_boss_2d_main:
        ldy #249
        jmp far_small
far_s_weapon_box_closed:
        ldy #250
        jmp far_small
far_s_weapon_box_opening:
        ldy #251
        jmp far_small
far_s_weapon_box_open:
        ldy #252
        jmp far_small
far_s_weapon_box_closing:
        ldy #253
        jmp far_small
far_s_flyer_init:
        ldy #254
        jmp far_small
far_s_flyer_fly:
        ldy #255
        jmp far_small
far_s_item_init:
        ldy #0
        jmp far_small1
far_s_item_fall:
        ldy #1
        jmp far_small1
far_s_room_change_remove:
        ldy #2
        jmp far_small1
far_s_item24_init:
        ldy #3
        jmp far_small1
far_s_item24_fall:
        ldy #4
        jmp far_small1
far_s_item24_wait:
        ldy #5
        jmp far_small1
far_s_blast_init:
        ldy #6
        jmp far_small1
far_s_blast_wait_window:
        ldy #7
        jmp far_small1
far_s_blast_delay:
        ldy #8
        jmp far_small1
far_s_blast_replace:
        ldy #9
        jmp far_small1
far_s_blast_step_1:
        ldy #10
        jmp far_small1
far_s_blast_wait_other:
        ldy #11
        jmp far_small1
far_s_blast_step_2:
        ldy #12
        jmp far_small1
far_s_blast_last:
        ldy #13
        jmp far_small1
far_s_core18_init:
        ldy #14
        jmp far_small1
far_s_core18_wait:
        ldy #15
        jmp far_small1
far_s_core18_full:
        ldy #16
        jmp far_small1
far_s_core18_weak:
        ldy #17
        jmp far_small1
far_s_core18_explode:
        ldy #18
        jmp far_small1
far_s_core18_end:
        ldy #19
        jmp far_small1
far_s_core0c_init:
        ldy #20
        jmp far_small1
far_s_core0c_wait:
        ldy #21
        jmp far_small1
far_s_core0c_wait_scroll:
        ldy #22
        jmp far_small1
far_s_core0c_full:
        ldy #23
        jmp far_small1
far_s_core0c_weak:
        ldy #24
        jmp far_small1
far_s_core0c_explode:
        ldy #25
        jmp far_small1
far_s_core0c_end:
        ldy #26
        jmp far_small1
far_s_after_blast_init:
        ldy #27
        jmp far_small1
far_s_after_blast_wait:
        ldy #28
        jmp far_small1
far_s_after_blast_delay:
        ldy #29
        jmp far_small1
far_s_after_blast_run:
        ldy #30
        jmp far_small1
far_s_gun_1c_init:
        ldy #31
        jmp far_small1
far_s_gun_wait_window:
        ldy #32
        jmp far_small1
far_s_gun_open:
        ldy #33
        jmp far_small1
far_s_gun_raise:
        ldy #34
        jmp far_small1
far_s_gun_1c_aim:
        ldy #35
        jmp far_small1
far_s_gun_recoil:
        ldy #36
        jmp far_small1
far_s_gun_turn_back:
        ldy #37
        jmp far_small1
far_s_gun_close:
        ldy #38
        jmp far_small1
far_s_enemy_free_if_outside:
        ldy #39
        jmp far_small1
far_s_gun_e_init:
        ldy #40
        jmp far_small1
far_s_gun_e_wait:
        ldy #41
        jmp far_small1
far_s_gun_e_open:
        ldy #42
        jmp far_small1
far_s_gun_e_aim:
        ldy #43
        jmp far_small1
far_s_gun_e_turn_back:
        ldy #44
        jmp far_small1
far_s_gun_13_init:
        ldy #45
        jmp far_small1
far_s_gun_fixed_wait:
        ldy #46
        jmp far_small1
far_s_gun_fixed_shoot:
        ldy #47
        jmp far_small1
far_s_gun_fixed_recoil:
        ldy #48
        jmp far_small1
far_s_gun_14_init:
        ldy #49
        jmp far_small1
far_s_enemy_damage_snd1f:
        ldy #50
        jmp far_small1
far_s_target_1e_init:
        ldy #51
        jmp far_small1
far_s_target_1e_delay:
        ldy #52
        jmp far_small1
far_s_target_1e_hit:
        ldy #53
        jmp far_small1
far_s_gun_1d_init:
        ldy #54
        jmp far_small1
far_s_gun_1d_appear:
        ldy #55
        jmp far_small1
far_s_gun_1d_shoot:
        ldy #56
        jmp far_small1
far_s_gun_1d_recoil:
        ldy #57
        jmp far_small1
far_s_target_10_init:
        ldy #58
        jmp far_small1
far_s_target_10_appear:
        ldy #59
        jmp far_small1
far_s_target_10_level1:
        ldy #60
        jmp far_small1
far_s_target_10_level2:
        ldy #61
        jmp far_small1
far_s_target_10_level3:
        ldy #62
        jmp far_small1
far_s_target_11_init:
        ldy #63
        jmp far_small1
far_s_target_11_appear:
        ldy #64
        jmp far_small1
far_s_target_11_fight:
        ldy #65
        jmp far_small1
far_s_burst_28_init:
        ldy #66
        jmp far_small1
far_s_burst_28_wait:
        ldy #67
        jmp far_small1
far_s_burst_open:
        ldy #68
        jmp far_small1
far_s_burst_28_fire:
        ldy #69
        jmp far_small1
far_s_burst_after_fire:
        ldy #70
        jmp far_small1
far_s_burst_close:
        ldy #71
        jmp far_small1
far_s_boss_15_fight:
        ldy #72
        jmp far_small1
far_s_thrown_26_init:
        ldy #73
        jmp far_small1
far_s_thrown_26_aim:
        ldy #74
        jmp far_small1
far_s_thrown_26_fly:
        ldy #75
        jmp far_small1
far_s_lift_rise:
        ldy #76
        jmp far_small1
far_s_sway_1b_init:
        ldy #77
        jmp far_small1
far_s_sway_1b_move:
        ldy #78
        jmp far_small1
far_s_dropper_1a_init:
        ldy #79
        jmp far_small1
far_s_dropper_1a_run:
        ldy #80
        jmp far_small1
far_s_bouncer_1f_init:
        ldy #81
        jmp far_small1
far_s_bouncer_1f_hang:
        ldy #82
        jmp far_small1
far_s_bouncer_1f_fall:
        ldy #83
        jmp far_small1
far_s_bouncer_1f_rise:
        ldy #84
        jmp far_small1
far_s_enemy_damage_type20:
        ldy #85
        jmp far_small1
far_s_car_damage_color:
        ldy #86
        jmp far_small1
far_s_car_init:
        ldy #87
        jmp far_small1
far_s_car_wait:
        ldy #88
        jmp far_small1
far_s_car_drive:
        ldy #89
        jmp far_small1
far_s_car_fight:
        ldy #90
        jmp far_small1
far_s_homing_40_init:
        ldy #91
        jmp far_small1
far_s_homing_40_aim:
        ldy #92
        jmp far_small1
far_s_homing_fly:
        ldy #93
        jmp far_small1
far_s_homing_2e_aim:
        ldy #94
        jmp far_small1
far_s_blast_4part_init:
        ldy #95
        jmp far_small1
far_s_boss_blast_run:
        ldy #96
        jmp far_small1
far_s_blast_21_run:
        ldy #97
        jmp far_small1
far_s_blast_3b_run:
        ldy #98
        jmp far_small1
far_s_emitter_init:
        ldy #99
        jmp far_small1
far_s_emitter_run:
        ldy #100
        jmp far_small1
far_s_eshot7_init:
        ldy #101
        jmp far_small1
far_s_eshot7_wait:
        ldy #102
        jmp far_small1
far_s_eshot7_move:
        ldy #103
        jmp far_small1
far_s_eshot7_stand:
        ldy #104
        jmp far_small1
far_s_press_3d_init:
        ldy #105
        jmp far_small1
far_s_press_move:
        ldy #106
        jmp far_small1
far_s_press_3e_init:
        ldy #107
        jmp far_small1
far_s_press_3f_init:
        ldy #108
        jmp far_small1
far_s_boss_3a_init:
        ldy #109
        jmp far_small1
far_s_boss_3a_wait:
        ldy #110
        jmp far_small1
far_s_boss_3a_full:
        ldy #111
        jmp far_small1
far_s_boss_3a_weak:
        ldy #112
        jmp far_small1
far_s_boss_3a_explode:
        ldy #113
        jmp far_small1
far_s_boss_3a_chain:
        ldy #114
        jmp far_small1
far_s_boss_3a_pause:
        ldy #115
        jmp far_small1
far_s_boss_3a_fade:
        ldy #116
        jmp far_small1
far_s_hatch_2f_init:
        ldy #117
        jmp far_small1
far_s_hatch_2f_wait:
        ldy #118
        jmp far_small1
far_s_hatch_2f_run:
        ldy #119
        jmp far_small1
far_s_egg_36_init:
        ldy #120
        jmp far_small1
far_s_egg_wait:
        ldy #121
        jmp far_small1
far_s_egg_delay:
        ldy #122
        jmp far_small1
far_s_egg_36_open:
        ldy #123
        jmp far_small1
far_s_egg_36_run:
        ldy #124
        jmp far_small1
far_s_egg_37_init:
        ldy #125
        jmp far_small1
far_s_egg_37_open:
        ldy #126
        jmp far_small1
far_s_egg_37_run:
        ldy #127
        jmp far_small1
far_s_creature_38_init:
        ldy #128
        jmp far_small1
far_s_creature_38_fall:
        ldy #129
        jmp far_small1
far_s_creature_38_run:
        ldy #130
        jmp far_small1
far_s_creature_38_leap:
        ldy #131
        jmp far_small1
far_s_creature_move:
        ldy #132
        jmp far_small1
far_s_creature_39_init:
        ldy #133
        jmp far_small1
far_s_creature_39_rise:
        ldy #134
        jmp far_small1
far_s_creature_39_run:
        ldy #135
        jmp far_small1
far_s_creature_39_leap:
        ldy #136
        jmp far_small1
far_s_enemy_damage_split:
        ldy #137
        jmp far_small1
far_s_boss_34_init:
        ldy #138
        jmp far_small1
far_s_boss_34_wait:
        ldy #139
        jmp far_small1
far_s_boss_34_idle:
        ldy #140
        jmp far_small1
far_s_boss_34_open:
        ldy #141
        jmp far_small1
far_s_boss_34_release:
        ldy #142
        jmp far_small1
far_s_boss_34_close:
        ldy #143
        jmp far_small1
far_s_flyer_35_init:
        ldy #144
        jmp far_small1
far_s_flyer_35_start:
        ldy #145
        jmp far_small1
far_s_flyer_35_fly:
        ldy #146
        jmp far_small1
far_s_plr_move_right:
        ldy #147
        jmp far_small1
far_s_shot_flicker:
        ldy #148
        jmp far_small1
far_s_shot_spiral_move:
        ldy #149
        jmp far_small1
far_s_player_enter_water:
        ldy #150
        jmp far_small1
far_s_player_fall_in_water:
        ldy #151
        jmp far_small1
far_s_dying_start:
        ldy #152
        jmp far_small1
far_s_dying_fly:
        ldy #153
        jmp far_small1
far_s_dying_lie:
        ldy #154
        jmp far_small1
far_s_dying_next_life:
        ldy #155
        jmp far_small1
far_s_dying_wait:
        ldy #156
        jmp far_small1
far_s_corridor_pose_lying:
        ldy #157
        jmp far_small1
far_s_weapon_save:
        ldy #158
        jmp far_small1
far_s_stage_end_walk_away:
        ldy #159
        jmp far_small1
far_s_stage_end_run_side:
        ldy #160
        jmp far_small1
far_s_stage_end_stand:
        ldy #161
        jmp far_small1
far_s_lift_move:
        ldy #162
        jmp far_small1
far_s_plr_leave_stage:
        ldy #163
        jmp far_small1
far_s_plr_wait_leave:
        ldy #164
        jmp far_small1
far_s_player_barrier_start:
        ldy #165
        jmp far_small1
far_s_cmd_add_b0:
        ldy #166
        jmp far_small1
far_s_sound_enqueue:
        ldy #167
        jmp far_small1
far_s_game_play:
        ldy #168
        jmp far_small1
far_s_picture_show:
        ldy #169
        jmp far_small1
far_s_palette_banks_0_1:
        ldy #170
        jmp far_small1
far_s_join_players:
        ldy #171
        jmp far_small1
far_s_game_poll_join:
        ldy #172
        jmp far_small1
far_s_continue_give_lives:
        ldy #173
        jmp far_small1
far_s_orbit_start:
        ldy #174
        jmp far_small1
far_s_foe_dying:
        ldy #175
        jmp far_small1
far_s_foe_die_start:
        ldy #176
        jmp far_small1
far_s_stage_type_run:
        ldy #177
        jmp far_small1
far_s_stage_frame:
        ldy #178
        jmp far_small1
far_s_random:
        ldy #179
        jmp far_small1
far_s_boss_3a_pulse_speed:
        ldy #180
        jmp far_small1
far_s_script_set_upper:
        ldy #181
        jmp far_small1
far_s_foe_sink:
        ldy #182
        jmp far_small1
far_s_cfoe_dying:
        ldy #183
        jmp far_small1
far_s_cfoe_die_start:
        ldy #184
        jmp far_small1
far_s_loc_D2A3:
        ldy #185
        jmp far_small1
far_s_loc_D2F3:
        ldy #186
        jmp far_small1
far_s_in_window:
        ldy #187
        jmp far_small1
far_s_burst_wait_again:
        ldy #188
        jmp far_small1
far_s_burst_end_check:
        ldy #189
        jmp far_small1
far_s_turn_amount:
        ldy #190
        jmp far_small1
far_s_eshoot_step:
        ldy #191
        jmp far_small1
far_s_enemy_move:
        ldy #192
        jmp far_small1
far_s_eshoot_place:
        ldy #193
        jmp far_small1
far_s_boss_explode:
        ldy #194
        jmp far_small1
far_s_player_anim_body:
        ldy #195
        jmp far_small1
far_s_eshot_explode:
        ldy #196
        jmp far_small1
far_s_enemy_accel_y_move:
        ldy #197
        jmp far_small1
far_s_foe0_runner:
        ldy #198
        jmp far_small1
far_s_loc_DBA4:
        ldy #199
        jmp far_small1
far_s_burst_init_sizes:
        ldy #200
        jmp far_small1
far_s_enemy_color_step:
        ldy #201
        jmp far_small1
far_s_loc_E7D7:
        ldy #202
        jmp far_small1
far_s_wait_window_then_hittable:
        ldy #203
        jmp far_small1
far_s_egg_init_common:
        ldy #204
        jmp far_small1
far_s_egg_open_common:
        ldy #205
        jmp far_small1
far_s_egg_run_common:
        ldy #206
        jmp far_small1
NSMALL = 463
fs_lo:  .byte <(obj_move), <(enemy_damage_drop_item), <(map_type_at), <(shot_side_start), <(enemy_damage), <(script_set), <(corridor_shot_init), <(shot_far_start), <(plr_aim_turn), <(foe_fall), <(obj_fall), <(boss_flash), <(boss_edge_check), <(map_a_find_strip), <(enemy_damage_y), <(map_a_dest_row), <(map_draw_row), <(maze_dir_blocked), <(platform_find), <(player_set_body), <(cfoe_remove_at_side), <(enemy_anim_start), <(sound_request), <(en_speed_to_target), <(plr_scroll), <(enemy_anim_step), <(player_fit_floor), <(sound_request_b0_mapped), <(burst_3_step), <(foe_init_y_bit8_parts), <(enemy_spawn), <(foe_choose_target), <(eshot_land), <(corridor_anim_body), <(player_set_gun), <(map_a_dest_col), <(map_draw_col_chip1), <(foe_on_ground), <(loc_DE9A), <(spawn_type0_pick), <(spawn_foe), <(foe_set_status_u), <(foe_new), <(spawn_h_set_timer), <(spawn_h_pick), <(map_replace_blocks), <(map_cell_at), <(cmd_add), <(eshoot_sound_0c), <(stage5_skip_wait), <(color_anim_start), <(set_sizes_hp), <(target_nearest_player), <(aim_at_target), <(eshot_find_free), <(script_set_body), <(enemy_free), <(eshot_fire), <(accel_to_target), <(loc_E833), <(eshoot_init), <(enemy_color_start), <(burst_restart), <(loc_E2F4), <(foe_start_run), <(motion_script_start), <(spawn_v_set_timer), <(spawn_v_get_x), <(still_draw_map_a), <(scroll_distance_reset), <(maze_draw_room), <(base_map_draw), <(base_timer_start), <(foe_free), <(spawn_script_start), <(foe7_start), <(foe_set_status), <(objs_clear), <(kill_everything), <(spawn_corridor_pick), <(spawn_foe_of_8), <(set_sizes_scaled_hp), <(shots_clear), <(generators_init), <(c0_644C), <(irq_handler), <(cmd_loop), <(snd_die_28), <(snd_die_1f), <(snd_die_22), <(snd_die_29b), <(snd_die_23), <(spawn_script_step), <(foes_kill_all), <(homing_start), <(enemy_score), <(dropper_1a_step), <(shot_group_spawn), <(eshoot_lob), <(flyer_main), <(enemy_01_weapon_box), <(item_main), <(blast_main), <(core0c_main), <(gun_e_main), <(target_10_main), <(target_11_main), <(after_blast_main), <(gun_13_main), <(gun_14_main), <(boss_15_main), <(core18_main), <(dropper_1a_main), <(sway_1b_main), <(gun_1c_main), <(gun_1d_main), <(target_1e_main), <(bouncer_1f_main), <(car_main), <(blast_21_main), <(lift_right_main), <(lift_left_main), <(item24_main), <(thrown_26_main), <(burst_28_main), <(boss_blast_main), <(homing_2e_main), <(hatch_2f_main), <(emitter_main), <(boss_34_main), <(flyer_35_main), <(egg_36_main), <(egg_37_main), <(creature_38_main), <(creature_39_main), <(boss_3a_main), <(blast_3b_main), <(press_3d_main), <(press_3e_main), <(press_3f_main), <(homing_40_main), <(switch_41_main), <(switch_42_main), <(lives_add_and_draw), <(player_record_init), <(lives_draw_one), <(orbit_part_init), <(orbit_part_move), <(boss_setup), <(boss_walk_in), <(jumper_fight), <(dropper_update), <(boss_set_status), <(boss_place_parts), <(boss_center_part2), <(anim4_update), <(launch_explode), <(launch_explode_start), <(lander_begin), <(lander_fall), <(lander_settle), <(lander_run), <(diver_begin), <(diver_fly), <(diver_dive), <(diver_roll), <(obj_add_speed), <(collide_type5), <(player_redraw), <(shot_beam_copy), <(script_set_by_dir), <(eshot1_fall), <(eshot1_start), <(eshot1_roll), <(eshot1_drop), <(eshot2_fly), <(eshot3_rise), <(eshot3_burst), <(eshot4_fly), <(eshot5_start), <(eshot5_wait), <(eshot5_fall), <(eshot8_start), <(disc_update), <(triple_begin), <(foe4_leaper), <(foe10_edge_stopper), <(foe_run), <(foe1_start), <(foe1_run), <(foe1_shoot), <(foe2_start), <(foe2_run), <(foe2_shoot), <(foe3_fire), <(foe3_recoil), <(foe7_wait), <(foe7_fire), <(foe7_after_shot), <(foe7_close), <(foe11_wait), <(foe8_init), <(foeB_start), <(foeB_run), <(foeB_throw), <(foeC_start), <(foeC_fire), <(foeC_after_shot), <(foeC_hit_test), <(foeA_dying), <(foeA_start), <(foeA_work), <(foe14_start), <(foe14_drive), <(cshot1_lob), <(cshot_explode), <(cshot0_wait), <(cshot0_fly), <(cshot0_end), <(cfoe0_walker), <(cfoe2_group), <(cfoe5_special), <(cfoe1_start), <(cfoe1_jump), <(cfoe1_stand), <(cfoe_start_walk), <(cfoe3_walk), <(cfoe4_start), <(cfoe4_run), <(foe21_work), <(eshot_aimed), <(maze_step_play), <(maze_go_forward), <(palette_load_nr), <(stage0_color_anim), <(base_color_anim), <(stage2_color_anim), <(stage3_color_anim), <(stage5_color_anim), <(blast_b_main), <(gun_d_main), <(enemy_0f_map_marker), <(loop16_main), <(mover17_main), <(platform_main), <(target_25_main), <(burst_27_main), <(loop2a_main), <(loop2b_main), <(boss_2d_main), <(weapon_box_closed), <(weapon_box_opening), <(weapon_box_open), <(weapon_box_closing), <(flyer_init), <(flyer_fly), <(item_init), <(item_fall), <(room_change_remove), <(item24_init), <(item24_fall), <(item24_wait), <(blast_init), <(blast_wait_window), <(blast_delay), <(blast_replace), <(blast_step_1), <(blast_wait_other), <(blast_step_2), <(blast_last), <(core18_init), <(core18_wait), <(core18_full), <(core18_weak), <(core18_explode), <(core18_end), <(core0c_init), <(core0c_wait), <(core0c_wait_scroll), <(core0c_full), <(core0c_weak), <(core0c_explode), <(core0c_end), <(after_blast_init), <(after_blast_wait), <(after_blast_delay), <(after_blast_run), <(gun_1c_init), <(gun_wait_window), <(gun_open), <(gun_raise), <(gun_1c_aim), <(gun_recoil), <(gun_turn_back), <(gun_close), <(enemy_free_if_outside), <(gun_e_init), <(gun_e_wait), <(gun_e_open), <(gun_e_aim), <(gun_e_turn_back), <(gun_13_init), <(gun_fixed_wait), <(gun_fixed_shoot), <(gun_fixed_recoil), <(gun_14_init), <(enemy_damage_snd1f), <(target_1e_init), <(target_1e_delay), <(target_1e_hit), <(gun_1d_init), <(gun_1d_appear), <(gun_1d_shoot), <(gun_1d_recoil), <(target_10_init), <(target_10_appear), <(target_10_level1), <(target_10_level2), <(target_10_level3), <(target_11_init), <(target_11_appear), <(target_11_fight), <(burst_28_init), <(burst_28_wait), <(burst_open), <(burst_28_fire), <(burst_after_fire), <(burst_close), <(boss_15_fight), <(thrown_26_init), <(thrown_26_aim), <(thrown_26_fly), <(lift_rise), <(sway_1b_init), <(sway_1b_move), <(dropper_1a_init), <(dropper_1a_run), <(bouncer_1f_init), <(bouncer_1f_hang), <(bouncer_1f_fall), <(bouncer_1f_rise), <(enemy_damage_type20), <(car_damage_color), <(car_init), <(car_wait), <(car_drive), <(car_fight), <(homing_40_init), <(homing_40_aim), <(homing_fly), <(homing_2e_aim), <(blast_4part_init), <(boss_blast_run), <(blast_21_run), <(blast_3b_run), <(emitter_init), <(emitter_run), <(eshot7_init), <(eshot7_wait), <(eshot7_move), <(eshot7_stand), <(press_3d_init), <(press_move), <(press_3e_init), <(press_3f_init), <(boss_3a_init), <(boss_3a_wait), <(boss_3a_full), <(boss_3a_weak), <(boss_3a_explode), <(boss_3a_chain), <(boss_3a_pause), <(boss_3a_fade), <(hatch_2f_init), <(hatch_2f_wait), <(hatch_2f_run), <(egg_36_init), <(egg_wait), <(egg_delay), <(egg_36_open), <(egg_36_run), <(egg_37_init), <(egg_37_open), <(egg_37_run), <(creature_38_init), <(creature_38_fall), <(creature_38_run), <(creature_38_leap), <(creature_move), <(creature_39_init), <(creature_39_rise), <(creature_39_run), <(creature_39_leap), <(enemy_damage_split), <(boss_34_init), <(boss_34_wait), <(boss_34_idle), <(boss_34_open), <(boss_34_release), <(boss_34_close), <(flyer_35_init), <(flyer_35_start), <(flyer_35_fly), <(plr_move_right), <(shot_flicker), <(shot_spiral_move), <(player_enter_water), <(player_fall_in_water), <(dying_start), <(dying_fly), <(dying_lie), <(dying_next_life), <(dying_wait), <(corridor_pose_lying), <(weapon_save), <(stage_end_walk_away), <(stage_end_run_side), <(stage_end_stand), <(lift_move), <(plr_leave_stage), <(plr_wait_leave), <(player_barrier_start), <(cmd_add_b0), <(sound_enqueue), <(game_play), <(picture_show), <(palette_banks_0_1), <(join_players), <(game_poll_join), <(continue_give_lives), <(orbit_start), <(foe_dying), <(foe_die_start), <(stage_type_run), <(stage_frame), <(random), <(boss_3a_pulse_speed), <(script_set_upper), <(foe_sink), <(cfoe_dying), <(cfoe_die_start), <(loc_D2A3), <(loc_D2F3), <(in_window), <(burst_wait_again), <(burst_end_check), <(turn_amount), <(eshoot_step), <(enemy_move), <(eshoot_place), <(boss_explode), <(player_anim_body), <(eshot_explode), <(enemy_accel_y_move), <(foe0_runner), <(loc_DBA4), <(burst_init_sizes), <(enemy_color_step), <(loc_E7D7), <(wait_window_then_hittable), <(egg_init_common), <(egg_open_common), <(egg_run_common)
fs_hi:  .byte >(obj_move), >(enemy_damage_drop_item), >(map_type_at), >(shot_side_start), >(enemy_damage), >(script_set), >(corridor_shot_init), >(shot_far_start), >(plr_aim_turn), >(foe_fall), >(obj_fall), >(boss_flash), >(boss_edge_check), >(map_a_find_strip), >(enemy_damage_y), >(map_a_dest_row), >(map_draw_row), >(maze_dir_blocked), >(platform_find), >(player_set_body), >(cfoe_remove_at_side), >(enemy_anim_start), >(sound_request), >(en_speed_to_target), >(plr_scroll), >(enemy_anim_step), >(player_fit_floor), >(sound_request_b0_mapped), >(burst_3_step), >(foe_init_y_bit8_parts), >(enemy_spawn), >(foe_choose_target), >(eshot_land), >(corridor_anim_body), >(player_set_gun), >(map_a_dest_col), >(map_draw_col_chip1), >(foe_on_ground), >(loc_DE9A), >(spawn_type0_pick), >(spawn_foe), >(foe_set_status_u), >(foe_new), >(spawn_h_set_timer), >(spawn_h_pick), >(map_replace_blocks), >(map_cell_at), >(cmd_add), >(eshoot_sound_0c), >(stage5_skip_wait), >(color_anim_start), >(set_sizes_hp), >(target_nearest_player), >(aim_at_target), >(eshot_find_free), >(script_set_body), >(enemy_free), >(eshot_fire), >(accel_to_target), >(loc_E833), >(eshoot_init), >(enemy_color_start), >(burst_restart), >(loc_E2F4), >(foe_start_run), >(motion_script_start), >(spawn_v_set_timer), >(spawn_v_get_x), >(still_draw_map_a), >(scroll_distance_reset), >(maze_draw_room), >(base_map_draw), >(base_timer_start), >(foe_free), >(spawn_script_start), >(foe7_start), >(foe_set_status), >(objs_clear), >(kill_everything), >(spawn_corridor_pick), >(spawn_foe_of_8), >(set_sizes_scaled_hp), >(shots_clear), >(generators_init), >(c0_644C), >(irq_handler), >(cmd_loop), >(snd_die_28), >(snd_die_1f), >(snd_die_22), >(snd_die_29b), >(snd_die_23), >(spawn_script_step), >(foes_kill_all), >(homing_start), >(enemy_score), >(dropper_1a_step), >(shot_group_spawn), >(eshoot_lob), >(flyer_main), >(enemy_01_weapon_box), >(item_main), >(blast_main), >(core0c_main), >(gun_e_main), >(target_10_main), >(target_11_main), >(after_blast_main), >(gun_13_main), >(gun_14_main), >(boss_15_main), >(core18_main), >(dropper_1a_main), >(sway_1b_main), >(gun_1c_main), >(gun_1d_main), >(target_1e_main), >(bouncer_1f_main), >(car_main), >(blast_21_main), >(lift_right_main), >(lift_left_main), >(item24_main), >(thrown_26_main), >(burst_28_main), >(boss_blast_main), >(homing_2e_main), >(hatch_2f_main), >(emitter_main), >(boss_34_main), >(flyer_35_main), >(egg_36_main), >(egg_37_main), >(creature_38_main), >(creature_39_main), >(boss_3a_main), >(blast_3b_main), >(press_3d_main), >(press_3e_main), >(press_3f_main), >(homing_40_main), >(switch_41_main), >(switch_42_main), >(lives_add_and_draw), >(player_record_init), >(lives_draw_one), >(orbit_part_init), >(orbit_part_move), >(boss_setup), >(boss_walk_in), >(jumper_fight), >(dropper_update), >(boss_set_status), >(boss_place_parts), >(boss_center_part2), >(anim4_update), >(launch_explode), >(launch_explode_start), >(lander_begin), >(lander_fall), >(lander_settle), >(lander_run), >(diver_begin), >(diver_fly), >(diver_dive), >(diver_roll), >(obj_add_speed), >(collide_type5), >(player_redraw), >(shot_beam_copy), >(script_set_by_dir), >(eshot1_fall), >(eshot1_start), >(eshot1_roll), >(eshot1_drop), >(eshot2_fly), >(eshot3_rise), >(eshot3_burst), >(eshot4_fly), >(eshot5_start), >(eshot5_wait), >(eshot5_fall), >(eshot8_start), >(disc_update), >(triple_begin), >(foe4_leaper), >(foe10_edge_stopper), >(foe_run), >(foe1_start), >(foe1_run), >(foe1_shoot), >(foe2_start), >(foe2_run), >(foe2_shoot), >(foe3_fire), >(foe3_recoil), >(foe7_wait), >(foe7_fire), >(foe7_after_shot), >(foe7_close), >(foe11_wait), >(foe8_init), >(foeB_start), >(foeB_run), >(foeB_throw), >(foeC_start), >(foeC_fire), >(foeC_after_shot), >(foeC_hit_test), >(foeA_dying), >(foeA_start), >(foeA_work), >(foe14_start), >(foe14_drive), >(cshot1_lob), >(cshot_explode), >(cshot0_wait), >(cshot0_fly), >(cshot0_end), >(cfoe0_walker), >(cfoe2_group), >(cfoe5_special), >(cfoe1_start), >(cfoe1_jump), >(cfoe1_stand), >(cfoe_start_walk), >(cfoe3_walk), >(cfoe4_start), >(cfoe4_run), >(foe21_work), >(eshot_aimed), >(maze_step_play), >(maze_go_forward), >(palette_load_nr), >(stage0_color_anim), >(base_color_anim), >(stage2_color_anim), >(stage3_color_anim), >(stage5_color_anim), >(blast_b_main), >(gun_d_main), >(enemy_0f_map_marker), >(loop16_main), >(mover17_main), >(platform_main), >(target_25_main), >(burst_27_main), >(loop2a_main), >(loop2b_main), >(boss_2d_main), >(weapon_box_closed), >(weapon_box_opening), >(weapon_box_open), >(weapon_box_closing), >(flyer_init), >(flyer_fly), >(item_init), >(item_fall), >(room_change_remove), >(item24_init), >(item24_fall), >(item24_wait), >(blast_init), >(blast_wait_window), >(blast_delay), >(blast_replace), >(blast_step_1), >(blast_wait_other), >(blast_step_2), >(blast_last), >(core18_init), >(core18_wait), >(core18_full), >(core18_weak), >(core18_explode), >(core18_end), >(core0c_init), >(core0c_wait), >(core0c_wait_scroll), >(core0c_full), >(core0c_weak), >(core0c_explode), >(core0c_end), >(after_blast_init), >(after_blast_wait), >(after_blast_delay), >(after_blast_run), >(gun_1c_init), >(gun_wait_window), >(gun_open), >(gun_raise), >(gun_1c_aim), >(gun_recoil), >(gun_turn_back), >(gun_close), >(enemy_free_if_outside), >(gun_e_init), >(gun_e_wait), >(gun_e_open), >(gun_e_aim), >(gun_e_turn_back), >(gun_13_init), >(gun_fixed_wait), >(gun_fixed_shoot), >(gun_fixed_recoil), >(gun_14_init), >(enemy_damage_snd1f), >(target_1e_init), >(target_1e_delay), >(target_1e_hit), >(gun_1d_init), >(gun_1d_appear), >(gun_1d_shoot), >(gun_1d_recoil), >(target_10_init), >(target_10_appear), >(target_10_level1), >(target_10_level2), >(target_10_level3), >(target_11_init), >(target_11_appear), >(target_11_fight), >(burst_28_init), >(burst_28_wait), >(burst_open), >(burst_28_fire), >(burst_after_fire), >(burst_close), >(boss_15_fight), >(thrown_26_init), >(thrown_26_aim), >(thrown_26_fly), >(lift_rise), >(sway_1b_init), >(sway_1b_move), >(dropper_1a_init), >(dropper_1a_run), >(bouncer_1f_init), >(bouncer_1f_hang), >(bouncer_1f_fall), >(bouncer_1f_rise), >(enemy_damage_type20), >(car_damage_color), >(car_init), >(car_wait), >(car_drive), >(car_fight), >(homing_40_init), >(homing_40_aim), >(homing_fly), >(homing_2e_aim), >(blast_4part_init), >(boss_blast_run), >(blast_21_run), >(blast_3b_run), >(emitter_init), >(emitter_run), >(eshot7_init), >(eshot7_wait), >(eshot7_move), >(eshot7_stand), >(press_3d_init), >(press_move), >(press_3e_init), >(press_3f_init), >(boss_3a_init), >(boss_3a_wait), >(boss_3a_full), >(boss_3a_weak), >(boss_3a_explode), >(boss_3a_chain), >(boss_3a_pause), >(boss_3a_fade), >(hatch_2f_init), >(hatch_2f_wait), >(hatch_2f_run), >(egg_36_init), >(egg_wait), >(egg_delay), >(egg_36_open), >(egg_36_run), >(egg_37_init), >(egg_37_open), >(egg_37_run), >(creature_38_init), >(creature_38_fall), >(creature_38_run), >(creature_38_leap), >(creature_move), >(creature_39_init), >(creature_39_rise), >(creature_39_run), >(creature_39_leap), >(enemy_damage_split), >(boss_34_init), >(boss_34_wait), >(boss_34_idle), >(boss_34_open), >(boss_34_release), >(boss_34_close), >(flyer_35_init), >(flyer_35_start), >(flyer_35_fly), >(plr_move_right), >(shot_flicker), >(shot_spiral_move), >(player_enter_water), >(player_fall_in_water), >(dying_start), >(dying_fly), >(dying_lie), >(dying_next_life), >(dying_wait), >(corridor_pose_lying), >(weapon_save), >(stage_end_walk_away), >(stage_end_run_side), >(stage_end_stand), >(lift_move), >(plr_leave_stage), >(plr_wait_leave), >(player_barrier_start), >(cmd_add_b0), >(sound_enqueue), >(game_play), >(picture_show), >(palette_banks_0_1), >(join_players), >(game_poll_join), >(continue_give_lives), >(orbit_start), >(foe_dying), >(foe_die_start), >(stage_type_run), >(stage_frame), >(random), >(boss_3a_pulse_speed), >(script_set_upper), >(foe_sink), >(cfoe_dying), >(cfoe_die_start), >(loc_D2A3), >(loc_D2F3), >(in_window), >(burst_wait_again), >(burst_end_check), >(turn_amount), >(eshoot_step), >(enemy_move), >(eshoot_place), >(boss_explode), >(player_anim_body), >(eshot_explode), >(enemy_accel_y_move), >(foe0_runner), >(loc_DBA4), >(burst_init_sizes), >(enemy_color_step), >(loc_E7D7), >(wait_window_then_hittable), >(egg_init_common), >(egg_open_common), >(egg_run_common)
fs_bank: .byte <(CODEBANK+2), <(CODEBANK+0), <(CODEBANK+4), <(CODEBANK+10), <(CODEBANK+0), <(CODEBANK+4), <(CODEBANK+8), <(CODEBANK+6), <(CODEBANK+12), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+10), <(CODEBANK+12), <(CODEBANK+12), <(CODEBANK+0), <(CODEBANK+12), <(CODEBANK+12), <(CODEBANK+12), <(CODEBANK+4), <(CODEBANK+10), <(CODEBANK+12), <(CODEBANK+0), <(CODEBANK+4), <(CODEBANK+10), <(CODEBANK+10), <(CODEBANK+0), <(CODEBANK+12), <(CODEBANK+6), <(CODEBANK+8), <(CODEBANK+12), <(CODEBANK+6), <(CODEBANK+8), <(CODEBANK+10), <(CODEBANK+10), <(CODEBANK+12), <(CODEBANK+12), <(CODEBANK+10), <(CODEBANK+4), <(CODEBANK+0), <(CODEBANK+12), <(CODEBANK+8), <(CODEBANK+2), <(CODEBANK+8), <(CODEBANK+12), <(CODEBANK+12), <(CODEBANK+6), <(CODEBANK+4), <(CODEBANK+6), <(CODEBANK+0), <(CODEBANK+12), <(CODEBANK+6), <(CODEBANK+6), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+8), <(CODEBANK+4), <(CODEBANK+0), <(CODEBANK+8), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+8), <(CODEBANK+0), <(CODEBANK+2), <(CODEBANK+6), <(CODEBANK+12), <(CODEBANK+12), <(CODEBANK+10), <(CODEBANK+6), <(CODEBANK+6), <(CODEBANK+6), <(CODEBANK+6), <(CODEBANK+2), <(CODEBANK+6), <(CODEBANK+4), <(CODEBANK+2), <(CODEBANK+6), <(CODEBANK+8), <(CODEBANK+12), <(CODEBANK+8), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+6), <(CODEBANK+6), <(CODEBANK+6), <(CODEBANK+8), <(CODEBANK+12), <(CODEBANK+12), <(CODEBANK+12), <(CODEBANK+12), <(CODEBANK+12), <(CODEBANK+6), <(CODEBANK+8), <(CODEBANK+10), <(CODEBANK+6), <(CODEBANK+6), <(CODEBANK+10), <(CODEBANK+8), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+6), <(CODEBANK+12), <(CODEBANK+6), <(CODEBANK+10), <(CODEBANK+10), <(CODEBANK+10), <(CODEBANK+10), <(CODEBANK+10), <(CODEBANK+10), <(CODEBANK+10), <(CODEBANK+10), <(CODEBANK+10), <(CODEBANK+10), <(CODEBANK+10), <(CODEBANK+10), <(CODEBANK+10), <(CODEBANK+10), <(CODEBANK+10), <(CODEBANK+10), <(CODEBANK+10), <(CODEBANK+10), <(CODEBANK+10), <(CODEBANK+10), <(CODEBANK+10), <(CODEBANK+6), <(CODEBANK+10), <(CODEBANK+10), <(CODEBANK+4), <(CODEBANK+10), <(CODEBANK+12), <(CODEBANK+10), <(CODEBANK+8), <(CODEBANK+10), <(CODEBANK+10), <(CODEBANK+10), <(CODEBANK+10), <(CODEBANK+12), <(CODEBANK+10), <(CODEBANK+10), <(CODEBANK+12), <(CODEBANK+10), <(CODEBANK+12), <(CODEBANK+6), <(CODEBANK+12), <(CODEBANK+4), <(CODEBANK+12), <(CODEBANK+10), <(CODEBANK+8), <(CODEBANK+12), <(CODEBANK+8), <(CODEBANK+8), <(CODEBANK+8), <(CODEBANK+6), <(CODEBANK+4), <(CODEBANK+8), <(CODEBANK+8), <(CODEBANK+8), <(CODEBANK+4), <(CODEBANK+12), <(CODEBANK+12), <(CODEBANK+10), <(CODEBANK+8), <(CODEBANK+12), <(CODEBANK+8), <(CODEBANK+8), <(CODEBANK+8), <(CODEBANK+8), <(CODEBANK+8), <(CODEBANK+8), <(CODEBANK+8), <(CODEBANK+10), <(CODEBANK+10), <(CODEBANK+10), <(CODEBANK+12), <(CODEBANK+12), <(CODEBANK+12), <(CODEBANK+8), <(CODEBANK+8), <(CODEBANK+8), <(CODEBANK+8), <(CODEBANK+8), <(CODEBANK+8), <(CODEBANK+8), <(CODEBANK+8), <(CODEBANK+8), <(CODEBANK+8), <(CODEBANK+8), <(CODEBANK+8), <(CODEBANK+6), <(CODEBANK+6), <(CODEBANK+6), <(CODEBANK+6), <(CODEBANK+6), <(CODEBANK+6), <(CODEBANK+6), <(CODEBANK+6), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+6), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+12), <(CODEBANK+10), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+12), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+12), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+12), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+12), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+12), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+12), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+12), <(CODEBANK+0), <(CODEBANK+12), <(CODEBANK+12), <(CODEBANK+0), <(CODEBANK+12), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+12), <(CODEBANK+0), <(CODEBANK+12), <(CODEBANK+12), <(CODEBANK+0), <(CODEBANK+12), <(CODEBANK+12), <(CODEBANK+0), <(CODEBANK+12), <(CODEBANK+8), <(CODEBANK+0), <(CODEBANK+8), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+12), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+6), <(CODEBANK+0), <(CODEBANK+6), <(CODEBANK+0), <(CODEBANK+6), <(CODEBANK+0), <(CODEBANK+12), <(CODEBANK+12), <(CODEBANK+12), <(CODEBANK+12), <(CODEBANK+6), <(CODEBANK+8), <(CODEBANK+8), <(CODEBANK+8), <(CODEBANK+12), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+10), <(CODEBANK+12), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+12), <(CODEBANK+0), <(CODEBANK+10), <(CODEBANK+10), <(CODEBANK+10), <(CODEBANK+12), <(CODEBANK+6), <(CODEBANK+0), <(CODEBANK+6), <(CODEBANK+6), <(CODEBANK+6), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+6), <(CODEBANK+6), <(CODEBANK+12), <(CODEBANK+10), <(CODEBANK+6), <(CODEBANK+12), <(CODEBANK+6), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+12), <(CODEBANK+12), <(CODEBANK+12), <(CODEBANK+6), <(CODEBANK+10), <(CODEBANK+10), <(CODEBANK+10), <(CODEBANK+10), <(CODEBANK+6), <(CODEBANK+10), <(CODEBANK+10), <(CODEBANK+10), <(CODEBANK+12), <(CODEBANK+6), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+8), <(CODEBANK+8), <(CODEBANK+8), <(CODEBANK+10), <(CODEBANK+12), <(CODEBANK+10), <(CODEBANK+12), <(CODEBANK+12), <(CODEBANK+10), <(CODEBANK+10), <(CODEBANK+10), <(CODEBANK+6), <(CODEBANK+12), <(CODEBANK+12), <(CODEBANK+12), <(CODEBANK+8), <(CODEBANK+10), <(CODEBANK+12), <(CODEBANK+10), <(CODEBANK+12), <(CODEBANK+12), <(CODEBANK+6), <(CODEBANK+2), <(CODEBANK+4), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+4), <(CODEBANK+4), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+2), <(CODEBANK+4), <(CODEBANK+2), <(CODEBANK+0), <(CODEBANK+2), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+2), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0)
