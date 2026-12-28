; Calls from one code segment into another. far_s_NAME: routine of the game, far_n_NAME: hand written routine.
; Often used ones have their own copy of the bank switching (macro farcall in hw.inc)

far_s_far_col_map_check:
        farcall far_col_map_check, CODEBANK+6
far_s_hits_check:
        farcall hits_check, CODEBANK+10
far_s_enemies_spawn:
        farcall enemies_spawn, CODEBANK+8
far_s_scroll_update:
        farcall scroll_update, CODEBANK+8
far_s_col_map_check:
        farcall col_map_check, CODEBANK+6
far_n_clear_bg_vram:
        farcall clear_bg_vram, NATIVEBANK
far_n_clear_sprites:
        farcall clear_sprites, NATIVEBANK
far_n_palette_sets_init:
        farcall palette_sets_init, NATIVEBANK
far_n_palette_sets_load:
        farcall palette_sets_load, NATIVEBANK
far_n_clear_fg_vram:
        farcall clear_fg_vram, NATIVEBANK
far_n_draw_list_send:
        farcall draw_list_send, NATIVEBANK
far_n_scroll_regs_write:
        farcall scroll_regs_write, NATIVEBANK
far_n_scroll_regs_request:
        farcall scroll_regs_request, NATIVEBANK
far_n_bg_palette_change:
        farcall bg_palette_change, NATIVEBANK
far_n_title_letters_draw:
        farcall title_letters_draw, NATIVEBANK
far_n_title_bg_blank:
        farcall title_bg_blank, NATIVEBANK
far_n_title_bg_draw:
        farcall title_bg_draw, NATIVEBANK
far_n_credits_clear:
        farcall credits_clear, NATIVEBANK
far_n_credits_scroll_write:
        farcall credits_scroll_write, NATIVEBANK
far_n_clear_zp_tail:
        farcall clear_zp_tail, NATIVEBANK
far_n_bg_putn:
        farcall bg_putn, NATIVEBANK
far_n_frame_end:
        farcall frame_end, NATIVEBANK
far_n_idle_frame:
        farcall idle_frame, NATIVEBANK

; Rarely used routines: Y = number in the tables below, far_small does the call
far_s_lift_event:
        ldy #0
        jmp far_small
far_s_bg_anim_draw:
        ldy #1
        jmp far_small
far_s_object_move:
        ldy #2
        jmp far_small
far_s_attack_buttons:
        ldy #3
        jmp far_small
far_s_walk_check_edge:
        ldy #4
        jmp far_small
far_s_enemy_state0_ai:
        ldy #5
        jmp far_small
far_s_grab_try:
        ldy #6
        jmp far_small
far_s_enemy_offscreen:
        ldy #7
        jmp far_small
far_s_far_object_move:
        ldy #8
        jmp far_small
far_s_obj_move_collide:
        ldy #9
        jmp far_small
far_s_final_spawn:
        ldy #10
        jmp far_small
far_s_type2_try_shot:
        ldy #11
        jmp far_small
far_s_enemy_drop_behind:
        ldy #12
        jmp far_small
far_s_enemy_type2_counter:
        ldy #13
        jmp far_small
far_s_wall_event_m0:
        ldy #14
        jmp far_small
far_s_load_hitbox:
        ldy #15
        jmp far_small
far_s_wall_hole_draw:
        ldy #16
        jmp far_small
far_s_far_draw_list_add:
        ldy #17
        jmp far_small
far_s_draw_list_add:
        ldy #18
        jmp far_small
far_s_target_faces_enemy:
        ldy #19
        jmp far_small
far_s_far_target_faces_enemy:
        ldy #20
        jmp far_small
far_s_player_finish_stunned:
        ldy #21
        jmp far_small
far_s_player_check_dazed_target:
        ldy #22
        jmp far_small
far_s_far_b5_nop_55a8:
        ldy #23
        jmp far_small
far_s_far_obj_move_collide:
        ldy #24
        jmp far_small
far_s_knockback_bounce:
        ldy #25
        jmp far_small
far_s_obj_knocked_land:
        ldy #26
        jmp far_small
far_s_rank_sort_all:
        ldy #27
        jmp far_small
far_s_enemies_rank:
        ldy #28
        jmp far_small
far_s_enemies_seek_items:
        ldy #29
        jmp far_small
far_s_bank1_push:
        ldy #30
        jmp far_small
far_s_bank1_pop:
        ldy #31
        jmp far_small
far_s_delay_frames:
        ldy #32
        jmp far_small
far_s_state_begin:
        ldy #33
        jmp far_small
far_s_bank0_select:
        ldy #34
        jmp far_small
far_s_bank5_or:
        ldy #35
        jmp far_small
far_s_chance_roll:
        ldy #36
        jmp far_small
far_s_move_with_map:
        ldy #37
        jmp far_small
far_s_door_spawn_step_run:
        ldy #38
        jmp far_small
far_s_door_tiles_draw:
        ldy #39
        jmp far_small
far_s_far_draw_list_send:
        ldy #40
        jmp far_small
far_s_credit_draw:
        ldy #41
        jmp far_small
far_s_far_text_print:
        ldy #42
        jmp far_small
far_s_hit_release_partner:
        ldy #43
        jmp far_small
far_s_random:
        ldy #44
        jmp far_small
far_s_far_player_respawn_place:
        ldy #45
        jmp far_small
far_s_bank1_or:
        ldy #46
        jmp far_small
far_s_bank0_select_cc:
        ldy #47
        jmp far_small
far_s_far_print_number_fc78:
        ldy #48
        jmp far_small
far_s_obj_move_commit:
        ldy #49
        jmp far_small
far_s_far_walk_animate:
        ldy #50
        jmp far_small
far_s_far_floor_probe:
        ldy #51
        jmp far_small
far_s_bank4_or:
        ldy #52
        jmp far_small
far_s_floor_effect_blocked:
        ldy #53
        jmp far_small
far_s_sign_draw:
        ldy #54
        jmp far_small
far_s_text_print:
        ldy #55
        jmp far_small
far_s_print_number:
        ldy #56
        jmp far_small
far_s_b1_sound_play:
        ldy #57
        jmp far_small
far_s_sound_play_b5:
        ldy #58
        jmp far_small
far_s_title_draw:
        ldy #59
        jmp far_small
far_s_lives_from_dsw:
        ldy #60
        jmp far_small
far_s_stage_scroll_init:
        ldy #61
        jmp far_small
far_s_far_hud_draw:
        ldy #62
        jmp far_small
far_s_far_clock_init:
        ldy #63
        jmp far_small
far_s_hud_draw_lives:
        ldy #64
        jmp far_small
far_s_hud_draw_energy:
        ldy #65
        jmp far_small
far_s_clock_draw:
        ldy #66
        jmp far_small
far_s_fall_adjust_x:
        ldy #67
        jmp far_small
far_s_score_add:
        ldy #68
        jmp far_small
far_s_door_spawn_init:
        ldy #69
        jmp far_small
far_s_spawn_item8:
        ldy #70
        jmp far_small
far_s_mission_intro:
        ldy #71
        jmp far_small
far_s_item3_state_init:
        ldy #72
        jmp far_small
far_s_item_move:
        ldy #73
        jmp far_small
far_s_item3_animate:
        ldy #74
        jmp far_small
far_s_item_next_state:
        ldy #75
        jmp far_small
far_s_col_cycle_init:
        ldy #76
        jmp far_small
far_s_ballistic_start:
        ldy #77
        jmp far_small
far_s_speed_x_negate:
        ldy #78
        jmp far_small
far_s_cf_8048:
        ldy #79
        jmp far_small
far_s_attract_start:
        ldy #80
        jmp far_small
far_s_credit_wait_start:
        ldy #81
        jmp far_small
far_s_move_angle_xy:
        ldy #82
        jmp far_small
far_s_angle_to_velocity:
        ldy #83
        jmp far_small
far_s_far_demo_input_read:
        ldy #84
        jmp far_small
far_s_mission3_music:
        ldy #85
        jmp far_small
far_s_area_trig_cam_00D4:
        ldy #86
        jmp far_small
far_s_area_trig_cam_01CE:
        ldy #87
        jmp far_small
far_s_area_trig_cam_0380:
        ldy #88
        jmp far_small
far_s_area_trig_view_057C:
        ldy #89
        jmp far_small
far_s_area_trig_view_0750:
        ldy #90
        jmp far_small
far_s_area_trig_view_0909:
        ldy #91
        jmp far_small
far_s_area_trig_cam_0B10:
        ldy #92
        jmp far_small
far_s_area_trig_cam_0DE6:
        ldy #93
        jmp far_small
far_s_area_trig_cam_1000:
        ldy #94
        jmp far_small
far_s_area_trig_m2_wave_end:
        ldy #95
        jmp far_small
far_s_area_trig_cam_1200:
        ldy #96
        jmp far_small
far_s_area_trig_cam_1241:
        ldy #97
        jmp far_small
far_s_area_trig_cam_1308:
        ldy #98
        jmp far_small
far_s_area_trig_enemies_dead_same_wave:
        ldy #99
        jmp far_small
far_s_area_trig_view_18DE:
        ldy #100
        jmp far_small
far_s_area_trig_view_1A05:
        ldy #101
        jmp far_small
far_s_gate_boss_run:
        ldy #102
        jmp far_small
far_s_gate_animate:
        ldy #103
        jmp far_small
far_s_gate_draw:
        ldy #104
        jmp far_small
far_s_wall_start_1:
        ldy #105
        jmp far_small
far_s_wall_start_2:
        ldy #106
        jmp far_small
far_s_walk_in_wait:
        ldy #107
        jmp far_small
far_s_walk_in_move:
        ldy #108
        jmp far_small
far_s_measure_p1:
        ldy #109
        jmp far_small
far_s_measure_both:
        ldy #110
        jmp far_small
far_s_enemy_measure_player:
        ldy #111
        jmp far_small
far_s_far_rank_add_p2:
        ldy #112
        jmp far_small
far_s_obj_move_undo:
        ldy #113
        jmp far_small
far_s_bullet_move:
        ldy #114
        jmp far_small
far_s_bullet_animate:
        ldy #115
        jmp far_small
far_s_end_npc_state_begin:
        ldy #116
        jmp far_small
far_s_end_npc_move:
        ldy #117
        jmp far_small
far_s_end_npc_wait:
        ldy #118
        jmp far_small
far_s_end_npc_fall:
        ldy #119
        jmp far_small
far_s_end_npc_land:
        ldy #120
        jmp far_small
far_s_end_npc_walk:
        ldy #121
        jmp far_small
far_s_end_npc_stand:
        ldy #122
        jmp far_small
far_s_end_npc_together:
        ldy #123
        jmp far_small
far_s_end_npc_fall_away:
        ldy #124
        jmp far_small
far_s_end_npc_finish:
        ldy #125
        jmp far_small
far_s_stage_items_m0:
        ldy #126
        jmp far_small
far_s_stage_items_m2:
        ldy #127
        jmp far_small
far_s_stage_items_m3:
        ldy #128
        jmp far_small
far_s_item_find_free:
        ldy #129
        jmp far_small
far_s_item_init:
        ldy #130
        jmp far_small
far_s_far_score_add:
        ldy #131
        jmp far_small
far_s_drop_item:
        ldy #132
        jmp far_small
far_s_hiscore_show:
        ldy #133
        jmp far_small
far_s_far_sign_draw:
        ldy #134
        jmp far_small
far_s_b3_ending_update:
        ldy #135
        jmp far_small
far_s_stage_end_update:
        ldy #136
        jmp far_small
far_s_ending_name_entry:
        ldy #137
        jmp far_small
far_s_continue_blink:
        ldy #138
        jmp far_small
far_s_final_duel_check:
        ldy #139
        jmp far_small
far_s_h_state_walk:
        ldy #140
        jmp far_small
far_s_obj_state_knocked:
        ldy #141
        jmp far_small
far_s_obj_state_hit:
        ldy #142
        jmp far_small
far_s_obj_state_dazed:
        ldy #143
        jmp far_small
far_s_obj_state_get_up:
        ldy #144
        jmp far_small
far_s_obj_state_lying:
        ldy #145
        jmp far_small
far_s_player_state_hold:
        ldy #146
        jmp far_small
far_s_player_state_hold_behind:
        ldy #147
        jmp far_small
far_s_obj_state_grapple:
        ldy #148
        jmp far_small
far_s_obj_state_fall_out:
        ldy #149
        jmp far_small
far_s_obj_state_pick_up:
        ldy #150
        jmp far_small
far_s_obj_state_lift_item:
        ldy #151
        jmp far_small
far_s_obj_state_removed_by_terrain:
        ldy #152
        jmp far_small
far_s_attack_alternating:
        ldy #153
        jmp far_small
far_s_attack_strike_1e:
        ldy #154
        jmp far_small
far_s_attack_jump:
        ldy #155
        jmp far_small
far_s_attack_strike_36:
        ldy #156
        jmp far_small
far_s_attack_strike_1c:
        ldy #157
        jmp far_small
far_s_attack_jump_turn:
        ldy #158
        jmp far_small
far_s_attack_strike_2c:
        ldy #159
        jmp far_small
far_s_attack_strike_turn:
        ldy #160
        jmp far_small
far_s_attack_kick_item:
        ldy #161
        jmp far_small
far_s_attack_strike_1a:
        ldy #162
        jmp far_small
far_s_attack_throw_item:
        ldy #163
        jmp far_small
far_s_attack_throw_item_back:
        ldy #164
        jmp far_small
far_s_attack_swing_weapon:
        ldy #165
        jmp far_small
far_s_attack_swing_weapon_back:
        ldy #166
        jmp far_small
far_s_attack_hurl_item:
        ldy #167
        jmp far_small
far_s_attack_hurl_item_back:
        ldy #168
        jmp far_small
far_s_attack_hold_throw:
        ldy #169
        jmp far_small
far_s_attack_hold_hit:
        ldy #170
        jmp far_small
far_s_item_release:
        ldy #171
        jmp far_small
far_s_far_enemy_remove_mission1:
        ldy #172
        jmp far_small
far_s_far_enemy_remove_mission2:
        ldy #173
        jmp far_small
far_s_far_enemy_state6_hold:
        ldy #174
        jmp far_small
far_s_enemy_state_attack:
        ldy #175
        jmp far_small
far_s_far_enemy_state10_ambush:
        ldy #176
        jmp far_small
far_s_far_enemy_state11_leap:
        ldy #177
        jmp far_small
far_s_enemy_state12:
        ldy #178
        jmp far_small
far_s_far_enemy_state13_walk_in_fd62:
        ldy #179
        jmp far_small
far_s_enemy_state17:
        ldy #180
        jmp far_small
far_s_enemy_state19:
        ldy #181
        jmp far_small
far_s_enemy_state1a:
        ldy #182
        jmp far_small
far_s_enemy_state1b:
        ldy #183
        jmp far_small
far_s_item0_update:
        ldy #184
        jmp far_small
far_s_item4_update:
        ldy #185
        jmp far_small
far_s_item5_update:
        ldy #186
        jmp far_small
far_s_item7_update:
        ldy #187
        jmp far_small
far_s_item14_update:
        ldy #188
        jmp far_small
far_s_item_lift:
        ldy #189
        jmp far_small
far_s_item_loop_anim:
        ldy #190
        jmp far_small
far_s_item8_update:
        ldy #191
        jmp far_small
far_s_item_ambusher:
        ldy #192
        jmp far_small
far_s_item_wall_break:
        ldy #193
        jmp far_small
far_s_item_trap:
        ldy #194
        jmp far_small
far_s_item_door:
        ldy #195
        jmp far_small
far_s_item_lift_door:
        ldy #196
        jmp far_small
far_s_item6_state_init:
        ldy #197
        jmp far_small
far_s_item6_animate:
        ldy #198
        jmp far_small
far_s_col_cycle_step:
        ldy #199
        jmp far_small
far_s_bank3_or:
        ldy #200
        jmp far_small
far_s_name_entry_update:
        ldy #201
        jmp far_small
far_s_far_random:
        ldy #202
        jmp far_small
far_s_h_walk_move:
        ldy #203
        jmp far_small
far_s_enemy_attack_grab_behind:
        ldy #204
        jmp far_small
far_s_far_heading_to_target_x:
        ldy #205
        jmp far_small
far_s_far_ai_walk:
        ldy #206
        jmp far_small
far_s_items_remove_behind:
        ldy #207
        jmp far_small
far_s_player_respawn:
        ldy #208
        jmp far_small
far_s_player_read_input:
        ldy #209
        jmp far_small
far_s_player_state_attack:
        ldy #210
        jmp far_small
far_s_obj_state_partner_hidden:
        ldy #211
        jmp far_small
far_s_obj_state_airborne:
        ldy #212
        jmp far_small
far_s_far_player_leave_screen:
        ldy #213
        jmp far_small
far_s_object_bullet_contact:
        ldy #214
        jmp far_small
far_s_climb_move:
        ldy #215
        jmp far_small
far_s_climb_step_top:
        ldy #216
        jmp far_small
far_s_climb_step_bottom:
        ldy #217
        jmp far_small
far_s_bullet_spawn:
        ldy #218
        jmp far_small
far_s_enemy_state13_walk_in:
        ldy #219
        jmp far_small
far_s_far_object_direction8:
        ldy #220
        jmp far_small
far_s_wave_next:
        ldy #221
        jmp far_small
far_s_no_event:
        ldy #222
        jmp far_small
far_s_far_print_number:
        ldy #223
        jmp far_small
far_s_end_npc_update:
        ldy #224
        jmp far_small
far_s_game_start:
        ldy #225
        jmp far_small
far_s_far_name_entry_update:
        ldy #226
        jmp far_small
far_s_input_read:
        ldy #227
        jmp far_small

; Addresses of these routines, low bytes
fs_lo:
        .byte <(lift_event), <(bg_anim_draw), <(object_move), <(attack_buttons), <(walk_check_edge), <(enemy_state0_ai)
        .byte <(grab_try), <(enemy_offscreen), <(far_object_move), <(obj_move_collide), <(final_spawn), <(type2_try_shot)
        .byte <(enemy_drop_behind), <(enemy_type2_counter), <(wall_event_m0), <(load_hitbox), <(wall_hole_draw), <(far_draw_list_add)
        .byte <(draw_list_add), <(target_faces_enemy), <(far_target_faces_enemy), <(player_finish_stunned), <(player_check_dazed_target), <(far_b5_nop_55a8)
        .byte <(far_obj_move_collide), <(knockback_bounce), <(obj_knocked_land), <(rank_sort_all), <(enemies_rank), <(enemies_seek_items)
        .byte <(bank1_push), <(bank1_pop), <(delay_frames), <(state_begin), <(bank0_select), <(bank5_or)
        .byte <(chance_roll), <(move_with_map), <(door_spawn_step_run), <(door_tiles_draw), <(far_draw_list_send), <(credit_draw)
        .byte <(far_text_print), <(hit_release_partner), <(random), <(far_player_respawn_place), <(bank1_or), <(bank0_select_cc)
        .byte <(far_print_number_fc78), <(obj_move_commit), <(far_walk_animate), <(far_floor_probe), <(bank4_or), <(floor_effect_blocked)
        .byte <(sign_draw), <(text_print), <(print_number), <(b1_sound_play), <(sound_play_b5), <(title_draw)
        .byte <(lives_from_dsw), <(stage_scroll_init), <(far_hud_draw), <(far_clock_init), <(hud_draw_lives), <(hud_draw_energy)
        .byte <(clock_draw), <(fall_adjust_x), <(score_add), <(door_spawn_init), <(spawn_item8), <(mission_intro)
        .byte <(item3_state_init), <(item_move), <(item3_animate), <(item_next_state), <(col_cycle_init), <(ballistic_start)
        .byte <(speed_x_negate), <(cf_8048), <(attract_start), <(credit_wait_start), <(move_angle_xy), <(angle_to_velocity)
        .byte <(far_demo_input_read), <(mission3_music), <(area_trig_cam_00D4), <(area_trig_cam_01CE), <(area_trig_cam_0380), <(area_trig_view_057C)
        .byte <(area_trig_view_0750), <(area_trig_view_0909), <(area_trig_cam_0B10), <(area_trig_cam_0DE6), <(area_trig_cam_1000), <(area_trig_m2_wave_end)
        .byte <(area_trig_cam_1200), <(area_trig_cam_1241), <(area_trig_cam_1308), <(area_trig_enemies_dead_same_wave), <(area_trig_view_18DE), <(area_trig_view_1A05)
        .byte <(gate_boss_run), <(gate_animate), <(gate_draw), <(wall_start_1), <(wall_start_2), <(walk_in_wait)
        .byte <(walk_in_move), <(measure_p1), <(measure_both), <(enemy_measure_player), <(far_rank_add_p2), <(obj_move_undo)
        .byte <(bullet_move), <(bullet_animate), <(end_npc_state_begin), <(end_npc_move), <(end_npc_wait), <(end_npc_fall)
        .byte <(end_npc_land), <(end_npc_walk), <(end_npc_stand), <(end_npc_together), <(end_npc_fall_away), <(end_npc_finish)
        .byte <(stage_items_m0), <(stage_items_m2), <(stage_items_m3), <(item_find_free), <(item_init), <(far_score_add)
        .byte <(drop_item), <(hiscore_show), <(far_sign_draw), <(b3_ending_update), <(stage_end_update), <(ending_name_entry)
        .byte <(continue_blink), <(final_duel_check), <(h_state_walk), <(obj_state_knocked), <(obj_state_hit), <(obj_state_dazed)
        .byte <(obj_state_get_up), <(obj_state_lying), <(player_state_hold), <(player_state_hold_behind), <(obj_state_grapple), <(obj_state_fall_out)
        .byte <(obj_state_pick_up), <(obj_state_lift_item), <(obj_state_removed_by_terrain), <(attack_alternating), <(attack_strike_1e), <(attack_jump)
        .byte <(attack_strike_36), <(attack_strike_1c), <(attack_jump_turn), <(attack_strike_2c), <(attack_strike_turn), <(attack_kick_item)
        .byte <(attack_strike_1a), <(attack_throw_item), <(attack_throw_item_back), <(attack_swing_weapon), <(attack_swing_weapon_back), <(attack_hurl_item)
        .byte <(attack_hurl_item_back), <(attack_hold_throw), <(attack_hold_hit), <(item_release), <(far_enemy_remove_mission1), <(far_enemy_remove_mission2)
        .byte <(far_enemy_state6_hold), <(enemy_state_attack), <(far_enemy_state10_ambush), <(far_enemy_state11_leap), <(enemy_state12), <(far_enemy_state13_walk_in_fd62)
        .byte <(enemy_state17), <(enemy_state19), <(enemy_state1a), <(enemy_state1b), <(item0_update), <(item4_update)
        .byte <(item5_update), <(item7_update), <(item14_update), <(item_lift), <(item_loop_anim), <(item8_update)
        .byte <(item_ambusher), <(item_wall_break), <(item_trap), <(item_door), <(item_lift_door), <(item6_state_init)
        .byte <(item6_animate), <(col_cycle_step), <(bank3_or), <(name_entry_update), <(far_random), <(h_walk_move)
        .byte <(enemy_attack_grab_behind), <(far_heading_to_target_x), <(far_ai_walk), <(items_remove_behind), <(player_respawn), <(player_read_input)
        .byte <(player_state_attack), <(obj_state_partner_hidden), <(obj_state_airborne), <(far_player_leave_screen), <(object_bullet_contact), <(climb_move)
        .byte <(climb_step_top), <(climb_step_bottom), <(bullet_spawn), <(enemy_state13_walk_in), <(far_object_direction8), <(wave_next)
        .byte <(no_event), <(far_print_number), <(end_npc_update), <(game_start), <(far_name_entry_update), <(input_read)
; high bytes
fs_hi:
        .byte >(lift_event), >(bg_anim_draw), >(object_move), >(attack_buttons), >(walk_check_edge), >(enemy_state0_ai)
        .byte >(grab_try), >(enemy_offscreen), >(far_object_move), >(obj_move_collide), >(final_spawn), >(type2_try_shot)
        .byte >(enemy_drop_behind), >(enemy_type2_counter), >(wall_event_m0), >(load_hitbox), >(wall_hole_draw), >(far_draw_list_add)
        .byte >(draw_list_add), >(target_faces_enemy), >(far_target_faces_enemy), >(player_finish_stunned), >(player_check_dazed_target), >(far_b5_nop_55a8)
        .byte >(far_obj_move_collide), >(knockback_bounce), >(obj_knocked_land), >(rank_sort_all), >(enemies_rank), >(enemies_seek_items)
        .byte >(bank1_push), >(bank1_pop), >(delay_frames), >(state_begin), >(bank0_select), >(bank5_or)
        .byte >(chance_roll), >(move_with_map), >(door_spawn_step_run), >(door_tiles_draw), >(far_draw_list_send), >(credit_draw)
        .byte >(far_text_print), >(hit_release_partner), >(random), >(far_player_respawn_place), >(bank1_or), >(bank0_select_cc)
        .byte >(far_print_number_fc78), >(obj_move_commit), >(far_walk_animate), >(far_floor_probe), >(bank4_or), >(floor_effect_blocked)
        .byte >(sign_draw), >(text_print), >(print_number), >(b1_sound_play), >(sound_play_b5), >(title_draw)
        .byte >(lives_from_dsw), >(stage_scroll_init), >(far_hud_draw), >(far_clock_init), >(hud_draw_lives), >(hud_draw_energy)
        .byte >(clock_draw), >(fall_adjust_x), >(score_add), >(door_spawn_init), >(spawn_item8), >(mission_intro)
        .byte >(item3_state_init), >(item_move), >(item3_animate), >(item_next_state), >(col_cycle_init), >(ballistic_start)
        .byte >(speed_x_negate), >(cf_8048), >(attract_start), >(credit_wait_start), >(move_angle_xy), >(angle_to_velocity)
        .byte >(far_demo_input_read), >(mission3_music), >(area_trig_cam_00D4), >(area_trig_cam_01CE), >(area_trig_cam_0380), >(area_trig_view_057C)
        .byte >(area_trig_view_0750), >(area_trig_view_0909), >(area_trig_cam_0B10), >(area_trig_cam_0DE6), >(area_trig_cam_1000), >(area_trig_m2_wave_end)
        .byte >(area_trig_cam_1200), >(area_trig_cam_1241), >(area_trig_cam_1308), >(area_trig_enemies_dead_same_wave), >(area_trig_view_18DE), >(area_trig_view_1A05)
        .byte >(gate_boss_run), >(gate_animate), >(gate_draw), >(wall_start_1), >(wall_start_2), >(walk_in_wait)
        .byte >(walk_in_move), >(measure_p1), >(measure_both), >(enemy_measure_player), >(far_rank_add_p2), >(obj_move_undo)
        .byte >(bullet_move), >(bullet_animate), >(end_npc_state_begin), >(end_npc_move), >(end_npc_wait), >(end_npc_fall)
        .byte >(end_npc_land), >(end_npc_walk), >(end_npc_stand), >(end_npc_together), >(end_npc_fall_away), >(end_npc_finish)
        .byte >(stage_items_m0), >(stage_items_m2), >(stage_items_m3), >(item_find_free), >(item_init), >(far_score_add)
        .byte >(drop_item), >(hiscore_show), >(far_sign_draw), >(b3_ending_update), >(stage_end_update), >(ending_name_entry)
        .byte >(continue_blink), >(final_duel_check), >(h_state_walk), >(obj_state_knocked), >(obj_state_hit), >(obj_state_dazed)
        .byte >(obj_state_get_up), >(obj_state_lying), >(player_state_hold), >(player_state_hold_behind), >(obj_state_grapple), >(obj_state_fall_out)
        .byte >(obj_state_pick_up), >(obj_state_lift_item), >(obj_state_removed_by_terrain), >(attack_alternating), >(attack_strike_1e), >(attack_jump)
        .byte >(attack_strike_36), >(attack_strike_1c), >(attack_jump_turn), >(attack_strike_2c), >(attack_strike_turn), >(attack_kick_item)
        .byte >(attack_strike_1a), >(attack_throw_item), >(attack_throw_item_back), >(attack_swing_weapon), >(attack_swing_weapon_back), >(attack_hurl_item)
        .byte >(attack_hurl_item_back), >(attack_hold_throw), >(attack_hold_hit), >(item_release), >(far_enemy_remove_mission1), >(far_enemy_remove_mission2)
        .byte >(far_enemy_state6_hold), >(enemy_state_attack), >(far_enemy_state10_ambush), >(far_enemy_state11_leap), >(enemy_state12), >(far_enemy_state13_walk_in_fd62)
        .byte >(enemy_state17), >(enemy_state19), >(enemy_state1a), >(enemy_state1b), >(item0_update), >(item4_update)
        .byte >(item5_update), >(item7_update), >(item14_update), >(item_lift), >(item_loop_anim), >(item8_update)
        .byte >(item_ambusher), >(item_wall_break), >(item_trap), >(item_door), >(item_lift_door), >(item6_state_init)
        .byte >(item6_animate), >(col_cycle_step), >(bank3_or), >(name_entry_update), >(far_random), >(h_walk_move)
        .byte >(enemy_attack_grab_behind), >(far_heading_to_target_x), >(far_ai_walk), >(items_remove_behind), >(player_respawn), >(player_read_input)
        .byte >(player_state_attack), >(obj_state_partner_hidden), >(obj_state_airborne), >(far_player_leave_screen), >(object_bullet_contact), >(climb_move)
        .byte >(climb_step_top), >(climb_step_bottom), >(bullet_spawn), >(enemy_state13_walk_in), >(far_object_direction8), >(wave_next)
        .byte >(no_event), >(far_print_number), >(end_npc_update), >(game_start), >(far_name_entry_update), >(input_read)
; and their banks
fs_bank:
        .byte <(CODEBANK+8), <(CODEBANK+8), <(CODEBANK+0), <(CODEBANK+10), <(CODEBANK+10), <(CODEBANK+4)
        .byte <(CODEBANK+8), <(CODEBANK+6), <(CODEBANK+4), <(CODEBANK+0), <(CODEBANK+10), <(CODEBANK+4)
        .byte <(CODEBANK+6), <(CODEBANK+4), <(CODEBANK+8), <(CODEBANK+0), <(CODEBANK+8), <(CODEBANK+0)
        .byte <(CODEBANK+0), <(CODEBANK+4), <(CODEBANK+0), <(CODEBANK+10), <(CODEBANK+0), <(CODEBANK+0)
        .byte <(CODEBANK+0), <(CODEBANK+4), <(CODEBANK+0), <(CODEBANK+4), <(CODEBANK+4), <(CODEBANK+6)
        .byte <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+10), <(CODEBANK+2), <(CODEBANK+0), <(CODEBANK+0)
        .byte <(CODEBANK+4), <(CODEBANK+0), <(CODEBANK+8), <(CODEBANK+10), <(CODEBANK+0), <(CODEBANK+0)
        .byte <(CODEBANK+0), <(CODEBANK+6), <(CODEBANK+0), <(CODEBANK+10), <(CODEBANK+0), <(CODEBANK+0)
        .byte <(CODEBANK+0), <(CODEBANK+4), <(CODEBANK+4), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+10)
        .byte <(CODEBANK+10), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+8), <(CODEBANK+6), <(CODEBANK+10)
        .byte <(CODEBANK+10), <(CODEBANK+8), <(CODEBANK+4), <(CODEBANK+10), <(CODEBANK+10), <(CODEBANK+0)
        .byte <(CODEBANK+0), <(CODEBANK+10), <(CODEBANK+10), <(CODEBANK+10), <(CODEBANK+10), <(CODEBANK+8)
        .byte <(CODEBANK+6), <(CODEBANK+6), <(CODEBANK+6), <(CODEBANK+6), <(CODEBANK+10), <(CODEBANK+2)
        .byte <(CODEBANK+2), <(CODEBANK+10), <(CODEBANK+10), <(CODEBANK+0), <(CODEBANK+6), <(CODEBANK+6)
        .byte <(CODEBANK+10), <(CODEBANK+4), <(CODEBANK+10), <(CODEBANK+10), <(CODEBANK+10), <(CODEBANK+8)
        .byte <(CODEBANK+10), <(CODEBANK+10), <(CODEBANK+10), <(CODEBANK+10), <(CODEBANK+10), <(CODEBANK+10)
        .byte <(CODEBANK+10), <(CODEBANK+10), <(CODEBANK+10), <(CODEBANK+10), <(CODEBANK+10), <(CODEBANK+10)
        .byte <(CODEBANK+8), <(CODEBANK+8), <(CODEBANK+8), <(CODEBANK+8), <(CODEBANK+8), <(CODEBANK+10)
        .byte <(CODEBANK+4), <(CODEBANK+4), <(CODEBANK+4), <(CODEBANK+4), <(CODEBANK+4), <(CODEBANK+4)
        .byte <(CODEBANK+6), <(CODEBANK+2), <(CODEBANK+8), <(CODEBANK+4), <(CODEBANK+10), <(CODEBANK+10)
        .byte <(CODEBANK+10), <(CODEBANK+10), <(CODEBANK+10), <(CODEBANK+8), <(CODEBANK+10), <(CODEBANK+10)
        .byte <(CODEBANK+6), <(CODEBANK+6), <(CODEBANK+6), <(CODEBANK+6), <(CODEBANK+6), <(CODEBANK+4)
        .byte <(CODEBANK+10), <(CODEBANK+10), <(CODEBANK+10), <(CODEBANK+10), <(CODEBANK+2), <(CODEBANK+10)
        .byte <(CODEBANK+10), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2)
        .byte <(CODEBANK+4), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2)
        .byte <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2)
        .byte <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2)
        .byte <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2)
        .byte <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+10), <(CODEBANK+10)
        .byte <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+2), <(CODEBANK+4), <(CODEBANK+6), <(CODEBANK+4)
        .byte <(CODEBANK+2), <(CODEBANK+4), <(CODEBANK+4), <(CODEBANK+4), <(CODEBANK+6), <(CODEBANK+6)
        .byte <(CODEBANK+6), <(CODEBANK+6), <(CODEBANK+6), <(CODEBANK+6), <(CODEBANK+2), <(CODEBANK+8)
        .byte <(CODEBANK+4), <(CODEBANK+10), <(CODEBANK+10), <(CODEBANK+10), <(CODEBANK+6), <(CODEBANK+6)
        .byte <(CODEBANK+6), <(CODEBANK+8), <(CODEBANK+10), <(CODEBANK+10), <(CODEBANK+4), <(CODEBANK+0)
        .byte <(CODEBANK+4), <(CODEBANK+4), <(CODEBANK+4), <(CODEBANK+8), <(CODEBANK+0), <(CODEBANK+0)
        .byte <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+6)
        .byte <(CODEBANK+6), <(CODEBANK+6), <(CODEBANK+10), <(CODEBANK+0), <(CODEBANK+4), <(CODEBANK+0)
        .byte <(CODEBANK+0), <(CODEBANK+4), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0), <(CODEBANK+0)
