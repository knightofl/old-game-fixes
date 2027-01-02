; CODE1: jump_tables의 점프 표

; Jump tables: T_ + bank and address of the arcade instruction that jumps through the table (f = fixed ROM); the index is a multiple of 2
T_b6_6712:
        .word far_s_boss_setup
        .word far_s_boss_walk_in
        .word far_s_jumper_fight
T_b6_6697:
        .word jumper_update
        .word far_s_dropper_update
        .word jumper_update
T_b6_6F90:
        .word far_s_launch_explode
        .word far_s_launch_explode_start
        .word far_s_lander_begin
        .word far_s_lander_fall
        .word far_s_lander_settle
        .word far_s_lander_run
T_b6_701C:
        .word far_s_launch_explode
        .word far_s_launch_explode_start
        .word far_s_diver_begin
        .word far_s_diver_fly
        .word far_s_diver_dive
        .word far_s_lander_settle
        .word far_s_diver_roll
        .word far_s_obj_add_speed
T_8A60:
        .word collide_normal
        .word collide_normal
        .word collide_normal
        .word collide_normal
        .word collide_normal
        .word far_s_collide_type5
T_A03C:
        .word foes_update_normal
        .word foes_update_normal
        .word foes_update_normal
        .word foes_update_normal
        .word foes_update_normal
        .word foes_update_type5
T_A132:
        .word eshot0_straight
        .word eshot1_roller
        .word eshot2_lob
        .word eshot3_shell
        .word eshot4_piece
        .word eshot5_delayed
        .word no_state
        .word eshot7_main
        .word eshot8_dropped
        .word eshot9_far
        .word eshotA_far
        .word eshotB_aimed_big
eshot1_states:
        .word far_s_eshot1_fall
        .word eshot_explode
        .word far_s_eshot1_start
        .word far_s_eshot1_roll
        .word far_s_eshot1_drop
eshot2_states:
        .word far_s_eshot2_fly
        .word eshot_explode
eshot3_states:
        .word far_s_eshot3_rise
        .word far_s_eshot3_burst
eshot4_states:
        .word far_s_eshot4_fly
        .word eshot_explode
eshot5_states:
        .word far_s_eshot5_start
        .word far_s_eshot5_wait
        .word far_s_eshot5_fall
        .word eshot_explode
eshot8_states:
        .word far_s_eshot8_start
        .word eshot8_fly
        .word eshot_explode
T_A3D3:
        .word foe0_runner
        .word foe1_low_shooter
        .word foe2_shooter
        .word foe3_aimer
        .word far_s_foe4_leaper
        .word foe5_none
        .word foe6_none
        .word foe7_lobber
        .word foe8_dropper
        .word foe9_none
        .word foeA_popup
        .word foeB_thrower
        .word foeC_shielded
        .word foe_none
        .word foeA_popup
        .word foe_none
        .word far_s_foe10_edge_stopper
        .word foe11_lobber_once
        .word foe12_passenger
        .word foe13_passenger
        .word foe14_carrier
        .word foe14_carrier
        .word foe16_far
        .word foe17_far
        .word foe_none
        .word foe_none
        .word foe_none
        .word foe_none
        .word foe_none
        .word foe_none
        .word foe_none
        .word foe_none
        .word foe20_diver
        .word foe21_three_shots
T_A3F6:
        .word foe_border_x_y
        .word foe_border_scroll_y
        .word foe_border_scroll_y
        .word foe_border_x_y
        .word foe_border_x_y
        .word foe_border_x_y
T_A4EC:
        .word foe_dying
        .word foe_die_start
        .word foe_start_run
        .word far_s_foe_run
T_A5B2:
        .word foe_dying
        .word foe_die_start
        .word far_s_foe1_start
        .word far_s_foe1_run
        .word far_s_foe1_shoot
        .word far_s_foe_run
T_A67D:
        .word foe_dying
        .word foe_die_start
        .word far_s_foe2_start
        .word far_s_foe2_run
        .word far_s_foe2_shoot
        .word far_s_foe_run
T_A773:
        .word foe_dying
        .word foe_die_start
        .word foe3_start
        .word far_s_foe3_fire
        .word far_s_foe3_recoil
T_A966:
        .word foe_dying
        .word foe_die_start
        .word far_s_foe7_start
        .word far_s_foe7_wait
        .word far_s_foe7_fire
        .word far_s_foe7_after_shot
        .word far_s_foe7_close
T_AA20:
        .word foe_dying
        .word foe_die_start
        .word foe11_start
        .word far_s_foe11_wait
        .word far_s_foe7_fire
        .word far_s_foe7_after_shot
        .word far_s_foe7_close
T_AA56:
        .word far_s_foe8_init
        .word foe8_launch
T_AA86:
        .word foe_dying
        .word foe_die_start
        .word far_s_foeB_start
        .word far_s_foeB_run
        .word far_s_foeB_throw
        .word far_s_foe_run
T_AC82:
        .word foe_dying
        .word foe_die_start
        .word far_s_foeC_start
        .word far_s_foeC_fire
        .word far_s_foeC_after_shot
        .word far_s_foe_run
T_AD9E:
        .word far_s_foeA_dying
        .word foe_die_start
        .word far_s_foeA_start
        .word far_s_foeA_work
T_AF36:
        .word foe_dying
        .word foe_die_start
        .word far_s_foe14_start
        .word far_s_foe14_drive
T_B039:
        .word foe_dying
        .word foe_die_start
        .word far_s_foeB_start
        .word far_s_foeB_throw
T_B059:
        .word cshot_none
        .word cshot0_straight
        .word far_s_cshot1_lob
T_B06D:
        .word far_s_cshot_explode
        .word eshot_explode
        .word far_s_cshot0_wait
        .word far_s_cshot0_fly
        .word far_s_cshot0_end
T_B129:
        .word far_s_cfoe0_walker
        .word cfoe1_jumper
        .word far_s_cfoe2_group
        .word cfoe3_thrower
        .word cfoe4_runner
        .word far_s_cfoe5_special
        .word cfoe3_thrower
        .word cfoe4_runner
T_B283:
        .word foe_dying
        .word cfoe_die_start
        .word far_s_cfoe1_start
        .word far_s_cfoe1_jump
        .word far_s_cfoe1_stand
T_B416:
        .word cfoe_dying
        .word cfoe_die_start
        .word far_s_cfoe_start_walk
        .word far_s_cfoe3_walk
T_B4A3:
        .word foe_dying
        .word cfoe_die_start
        .word far_s_cfoe4_start
        .word far_s_cfoe4_run
T_B594:
        .word foe_dying
        .word foe_die_start
        .word foe20_start
        .word foe20_work
T_B5C9:
        .word foe20_run
        .word foe20_fall
T_B60F:
        .word foe_dying
        .word foe_die_start
        .word foe21_start
        .word far_s_foe21_work
T_B9BD:
        .word spawn_type0
        .word spawn_vertical
        .word spawn_none
        .word spawn_horizontal
        .word spawn_none
        .word spawn_corridor
T_C063:
        .word stage_run_still
        .word stage_run_scroll_x
        .word stage_run_scroll_x
        .word stage_run_scroll_y
        .word stage_run_scroll_y
        .word stage_run_maze
T_C1A0:
        .word maze_step_init
        .word maze_step_first
        .word far_s_maze_step_play
        .word maze_step_end
T_CA77:
        .word color_events_none
        .word color_events_none
        .word color_events_none
        .word color_events_stage3
        .word color_events_none
        .word color_events_none
        .word color_events_stage6
        .word color_events_none
T_CC7E:
        .word far_s_stage0_color_anim
        .word far_s_base_color_anim
        .word far_s_stage2_color_anim
        .word far_s_stage3_color_anim
        .word far_s_base_color_anim
        .word far_s_stage5_color_anim
        .word stage6_color_anim
        .word stage6_color_anim
T_CD12:
        .word place_screen
        .word place_scroll_x
        .word place_none
        .word place_scroll_y
        .word place_none
        .word place_room
T_CD31:
        .word flyer_main
        .word enemy_01_weapon_box
        .word enemy_01_weapon_box
        .word enemy_01_weapon_box
        .word enemy_01_weapon_box
        .word enemy_01_weapon_box
        .word enemy_01_weapon_box
        .word item_main
        .word blast_main
        .word blast_main
        .word blast_main
        .word far_s_blast_b_main
        .word core0c_main
        .word far_s_gun_d_main
        .word gun_e_main
        .word far_s_enemy_0f_map_marker
        .word target_10_main
        .word target_11_main
        .word after_blast_main
        .word gun_13_main
        .word gun_14_main
        .word boss_15_main
        .word far_s_loop16_main
        .word far_s_mover17_main
        .word core18_main
        .word far_s_platform_main
        .word dropper_1a_main
        .word sway_1b_main
        .word gun_1c_main
        .word gun_1d_main
        .word target_1e_main
        .word bouncer_1f_main
        .word car_main
        .word blast_21_main
        .word lift_right_main
        .word lift_left_main
        .word item24_main
        .word far_s_target_25_main
        .word thrown_26_main
        .word far_s_burst_27_main
        .word burst_28_main
        .word far_s_enemy_anim_step
        .word far_s_loop2a_main
        .word far_s_loop2b_main
        .word boss_blast_main
        .word far_s_boss_2d_main
        .word homing_2e_main
        .word hatch_2f_main
        .word emitter_main
        .word emitter_main
        .word emitter_main
        .word emitter_main
        .word boss_34_main
        .word flyer_35_main
        .word egg_36_main
        .word egg_37_main
        .word creature_38_main
        .word creature_39_main
        .word boss_3a_main
        .word blast_3b_main
        .word blast_3b_main
        .word press_3d_main
        .word press_3e_main
        .word press_3f_main
        .word homing_40_main
        .word switch_41_main
        .word switch_42_main
T_D50C:
        .word weapon_box_init
        .word far_s_weapon_box_closed
        .word far_s_weapon_box_opening
        .word far_s_weapon_box_open
        .word far_s_weapon_box_closing
T_D59F:
        .word far_s_flyer_init
        .word far_s_flyer_fly
T_D62D:
        .word far_s_item_init
        .word far_s_item_fall
T_D711:
        .word far_s_item24_init
        .word far_s_item24_fall
        .word far_s_item24_wait
T_D872:
        .word far_s_blast_init
        .word far_s_blast_wait_window
        .word far_s_blast_delay
        .word far_s_blast_replace
        .word far_s_blast_step_1
        .word far_s_blast_wait_other
        .word far_s_blast_delay
        .word far_s_blast_replace
        .word far_s_blast_step_2
        .word far_s_blast_last
T_D94F:
        .word far_s_core18_init
        .word far_s_core18_wait
        .word far_s_core18_full
        .word far_s_core18_weak
        .word far_s_core18_explode
        .word far_s_core18_end
T_DA4F:
        .word far_s_core0c_init
        .word far_s_core0c_wait
        .word far_s_core0c_wait_scroll
        .word far_s_core0c_full
        .word far_s_core0c_weak
        .word far_s_core0c_explode
        .word far_s_core0c_end
T_DB61:
        .word far_s_after_blast_init
        .word far_s_after_blast_wait
        .word far_s_after_blast_delay
        .word far_s_after_blast_run
T_DC93:
        .word far_s_gun_1c_init
        .word far_s_gun_wait_window
        .word far_s_gun_open
        .word far_s_gun_raise
        .word far_s_gun_1c_aim
        .word far_s_gun_recoil
        .word far_s_gun_turn_back
        .word far_s_gun_close
        .word far_s_enemy_free_if_outside
T_DCB7:
        .word far_s_gun_e_init
        .word far_s_gun_e_wait
        .word far_s_gun_e_open
        .word far_s_gun_e_aim
        .word far_s_gun_recoil
        .word far_s_gun_e_turn_back
        .word far_s_gun_close
        .word far_s_enemy_free_if_outside
T_DD73:
        .word far_s_gun_13_init
        .word far_s_gun_fixed_wait
        .word far_s_gun_fixed_shoot
        .word far_s_gun_fixed_recoil
T_DDB6:
        .word far_s_gun_14_init
        .word far_s_gun_fixed_wait
        .word far_s_gun_fixed_shoot
        .word far_s_gun_fixed_recoil
T_DDD0:
        .word far_s_target_1e_init
        .word far_s_target_1e_delay
        .word far_s_target_1e_hit
T_DE07:
        .word far_s_gun_1d_init
        .word far_s_gun_1d_appear
        .word far_s_gun_1d_shoot
        .word far_s_gun_1d_recoil
T_DE63:
        .word far_s_target_10_init
        .word far_s_target_10_appear
        .word far_s_target_10_level1
        .word far_s_target_10_level2
        .word far_s_target_10_level3
T_DEBB:
        .word far_s_target_11_init
        .word far_s_target_11_appear
        .word far_s_target_11_fight
T_E06D:
        .word far_s_burst_28_init
        .word far_s_burst_28_wait
        .word far_s_burst_open
        .word far_s_burst_28_fire
        .word far_s_burst_after_fire
        .word far_s_burst_close
T_E141:
        .word boss_15_init
        .word boss_15_wait
        .word far_s_boss_15_fight
T_E28A:
        .word far_s_thrown_26_init
        .word far_s_thrown_26_aim
        .word far_s_thrown_26_fly
T_E300:
        .word lift_right_init
        .word lift_right_wait
        .word far_s_lift_rise
        .word lift_end_stage
T_E30B:
        .word lift_left_init
        .word lift_left_wait
        .word far_s_lift_rise
        .word lift_end_stage
T_E3A4:
        .word far_s_sway_1b_init
        .word far_s_sway_1b_move
T_E3E5:
        .word far_s_dropper_1a_init
        .word far_s_dropper_1a_run
T_E432:
        .word far_s_bouncer_1f_init
        .word far_s_bouncer_1f_hang
        .word far_s_bouncer_1f_fall
        .word far_s_bouncer_1f_rise
T_E4AD:
        .word far_s_car_init
        .word far_s_car_wait
        .word far_s_car_drive
        .word far_s_car_fight
T_E7BA:
        .word far_s_homing_40_init
        .word far_s_homing_40_aim
        .word far_s_homing_fly
T_E7D2:
        .word homing_2e_init
        .word far_s_homing_2e_aim
        .word far_s_homing_fly
T_E88C:
        .word far_s_blast_4part_init
        .word far_s_boss_blast_run
T_E8B7:
        .word far_s_blast_4part_init
        .word far_s_blast_21_run
T_E8C9:
        .word far_s_blast_4part_init
        .word far_s_blast_3b_run
T_E900:
        .word far_s_emitter_init
        .word far_s_emitter_run
T_E979:
        .word far_s_eshot7_init
        .word far_s_eshot7_wait
        .word far_s_eshot7_move
        .word far_s_eshot7_stand
T_E9D2:
        .word far_s_press_3d_init
        .word far_s_press_move
T_E9D7:
        .word far_s_press_3e_init
        .word far_s_press_move
T_E9DC:
        .word far_s_press_3f_init
        .word far_s_press_move
T_EA14:
        .word far_s_boss_3a_init
        .word far_s_boss_3a_wait
        .word far_s_boss_3a_full
        .word far_s_boss_3a_weak
        .word far_s_boss_3a_explode
        .word far_s_boss_3a_chain
        .word far_s_boss_3a_pause
        .word far_s_boss_3a_fade
T_EB90:
        .word far_s_hatch_2f_init
        .word far_s_hatch_2f_wait
        .word far_s_hatch_2f_run
T_EBD2:
        .word far_s_egg_36_init
        .word far_s_egg_wait
        .word far_s_egg_delay
        .word far_s_egg_36_open
        .word far_s_egg_36_run
T_EC76:
        .word far_s_egg_37_init
        .word far_s_egg_wait
        .word far_s_egg_delay
        .word far_s_egg_37_open
        .word far_s_egg_37_run
T_EC90:
        .word far_s_creature_38_init
        .word far_s_creature_38_fall
        .word far_s_creature_38_run
        .word far_s_creature_38_leap
        .word far_s_creature_move
T_ED6B:
        .word far_s_creature_39_init
        .word far_s_creature_39_rise
        .word far_s_creature_39_run
        .word far_s_creature_39_leap
        .word far_s_creature_move
T_ED90:
        .word far_s_boss_34_init
        .word far_s_boss_34_wait
        .word far_s_boss_34_idle
        .word far_s_boss_34_open
        .word far_s_boss_34_release
        .word far_s_boss_34_close
T_EE5D:
        .word far_s_flyer_35_init
        .word far_s_flyer_35_start
        .word far_s_flyer_35_fly
