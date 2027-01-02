; CODE0: jump_tables의 점프 표

; Jump tables: T_ + bank and address of the arcade instruction that jumps through the table (f = fixed ROM); the index is a multiple of 2
T_CBA4:
        .word map_marker_init
        .word enemy_anim_step
T_D793:
        .word platform_init
        .word platform_move
T_D7D1:
        .word loop16_init
        .word loop_wait_window
        .word loop_delay
        .word loop_run
T_D7D6:
        .word loop2a_init
        .word loop_wait_window
        .word loop_delay
        .word loop_run
T_D7DB:
        .word loop2b_init
        .word loop_wait_window
        .word loop_delay
        .word loop_run
T_D821:
        .word mover17_init
        .word mover17_wait_window
        .word mover17_delay
        .word mover17_run
T_D93E:
        .word blast_init_common
        .word blast_b_wait
        .word blast_delay
        .word blast_replace
        .word blast_last
T_DB9F:
        .word gun_d_init
        .word gun_wait_window
        .word gun_open
        .word gun_raise
        .word gun_d_aim
        .word gun_recoil
        .word gun_turn_back
        .word gun_close
        .word enemy_free_if_outside
T_DF19:
        .word burst_27_init
        .word burst_27_appear
        .word burst_open
        .word burst_27_fire
        .word burst_after_fire
        .word burst_close
T_E0B0:
        .word target_25_init
        .word target_25_appear
        .word target_25_fight
T_D0FD:
        .word far_s_snd_die_28
        .word snd_die_2d
        .word far_s_snd_die_1f
        .word far_s_snd_die_22
T_D101:
        .word snd_die_29
        .word snd_die_2d
        .word far_s_snd_die_29b
        .word far_s_snd_die_23
T_D13E:
        .word die_drop_item
        .word die_split
        .word die_start
T_D141:
        .word dying_split
        .word dying
        .word dying_boss
        .word dying_stage_boss
T_E6A6:
        .word boss_2d_rest_start
        .word boss_2d_rest
        .word boss_2d_split
        .word boss_2d_apart
        .word boss_2d_join
T_E5EE:
        .word boss_2d_init
        .word boss_2d_wait
        .word boss_2d_fight
T_E831:
        .word homing_brake
        .word homing_follow
T_F07B:
        .word eshoot_sound_09
        .word eshoot_sound_09
        .word eshoot_sound_0c
        .word eshoot_sound_0c
        .word eshoot_sound_09
        .word eshoot_sound_09
        .word far_s_flyer_main
        .word far_s_enemy_01_weapon_box
        .word far_s_enemy_01_weapon_box
        .word far_s_enemy_01_weapon_box
        .word far_s_enemy_01_weapon_box
        .word far_s_enemy_01_weapon_box
        .word far_s_enemy_01_weapon_box
        .word far_s_item_main
        .word far_s_blast_main
        .word far_s_blast_main
        .word far_s_blast_main
        .word blast_b_main
        .word far_s_core0c_main
        .word gun_d_main
        .word far_s_gun_e_main
        .word enemy_0f_map_marker
        .word far_s_target_10_main
        .word far_s_target_11_main
        .word far_s_after_blast_main
        .word far_s_gun_13_main
        .word far_s_gun_14_main
        .word far_s_boss_15_main
        .word loop16_main
        .word mover17_main
        .word far_s_core18_main
        .word platform_main
        .word far_s_dropper_1a_main
        .word far_s_sway_1b_main
        .word far_s_gun_1c_main
        .word far_s_gun_1d_main
        .word far_s_target_1e_main
        .word far_s_bouncer_1f_main
        .word far_s_car_main
        .word far_s_blast_21_main
        .word far_s_lift_right_main
        .word far_s_lift_left_main
        .word far_s_item24_main
        .word target_25_main
        .word far_s_thrown_26_main
        .word burst_27_main
        .word far_s_burst_28_main
        .word enemy_anim_step
        .word loop2a_main
        .word loop2b_main
        .word far_s_boss_blast_main
        .word boss_2d_main
        .word far_s_homing_2e_main
        .word far_s_hatch_2f_main
        .word far_s_emitter_main
        .word far_s_emitter_main
        .word far_s_emitter_main
        .word far_s_emitter_main
        .word far_s_boss_34_main
        .word far_s_flyer_35_main
        .word far_s_egg_36_main
        .word far_s_egg_37_main
        .word far_s_creature_38_main
        .word far_s_creature_39_main
        .word far_s_boss_3a_main
        .word far_s_blast_3b_main
        .word far_s_blast_3b_main
        .word far_s_press_3d_main
        .word far_s_press_3e_main
        .word far_s_press_3f_main
        .word far_s_homing_40_main
        .word far_s_switch_41_main
        .word far_s_switch_42_main
