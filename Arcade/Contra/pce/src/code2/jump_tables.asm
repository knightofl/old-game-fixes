; CODE2: jump_tables의 점프 표

; Jump tables: T_ + bank and address of the arcade instruction that jumps through the table (f = fixed ROM); the index is a multiple of 2
T_b6_6367:
        .word plr_move_fixed
        .word plr_move_up
        .word plr_move_none
        .word far_s_plr_move_right
        .word plr_move_none
T_bA_72DB:
        .word comp_load_parts012
        .word comp_load_part0
        .word comp_load_parts012
        .word comp_load_parts123
        .word comp_load_parts123
        .word comp_load_parts012
        .word comp_load_parts123
        .word comp_load_parts123
        .word comp_load_parts0123
        .word comp_load_parts0123
        .word comp_load_parts0123
        .word comp_load_part0
        .word comp_load_part0
        .word comp_load_part0
        .word comp_load_parts123
        .word comp_load_parts012
T_bA_72F8:
        .word comp_load_parts012
        .word comp_load_part0
        .word comp_load_parts012
        .word comp_load_parts123
        .word comp_load_parts123
        .word comp_load_parts012
        .word comp_load_parts123
        .word comp_load_parts123
        .word comp_load_parts0123
        .word comp_load_parts0123
        .word comp_load_parts0123
        .word comp_load_part0
        .word comp_load_part0
        .word comp_load_part0
        .word comp_load_parts123
        .word comp_load_parts012
T_bA_73B9:
        .word comp_step_parts012
        .word comp_step_none
        .word comp_step_parts012
        .word comp_step_two_scripts
        .word comp_step_two_scripts
        .word comp_step_parts012
        .word comp_step_two_scripts
        .word comp_step_two_scripts
        .word comp_step_parts0123
        .word comp_step_parts0123
        .word comp_step_parts0123
        .word comp_step_part0
        .word comp_step_part0
        .word comp_step_part0
        .word comp_step_two_scripts
        .word comp_step_parts012
T_bA_74A3:
        .word comp_place_0
        .word comp_place_none
        .word comp_place_2
        .word comp_place_3
        .word comp_place_4
        .word comp_place_5
        .word comp_place_6
        .word comp_place_7
        .word comp_place_8
        .word comp_place_9
        .word comp_place_a
        .word comp_flip_part0
        .word comp_flip_part0
        .word comp_flip_part0
        .word comp_place_e
        .word comp_place_f
T_8F66:
        .word obj_animate
        .word player_land
        .word obj_animate
        .word player_leave_water
        .word player_leave_water
T_9372:
        .word shot_impact_wall
        .word shot_ricochet_start
        .word shot_ricochet
        .word shot_flash_start
        .word shot_flash
        .word shot_flash_corridor
T_8B73:
        .word player_st_dying
        .word player_st_stand
        .word player_st_air
        .word player_st_lying
        .word player_st_water
        .word player_st_under_water
T_8F21:
        .word floor_air
        .word floor_solid
        .word floor_water
        .word floor_wall
        .word floor_moving
        .word floor_step
        .word floor_bottom
        .word floor_block
T_8FD3:
        .word far_s_player_enter_water
        .word far_s_player_fall_in_water
        .word player_water_nop
        .word obj_animate
        .word obj_animate
T_942E:
        .word far_s_dying_start
        .word far_s_dying_fly
        .word far_s_dying_lie
        .word far_s_dying_next_life
        .word far_s_dying_wait
T_96C8:
        .word corridor_st_stand
        .word corridor_st_air
        .word corridor_st_lying
        .word corridor_st_shock
T_9AC5:
        .word corridor_pose_stand
        .word corridor_move
        .word far_s_corridor_pose_lying
T_9B85:
        .word stage_end_run_right
        .word far_s_stage_end_walk_away
        .word far_s_stage_end_run_side
        .word stage_end_run_middle
        .word far_s_stage_end_walk_away
        .word far_s_stage_end_run_side
        .word far_s_stage_end_stand
T_9C71:
        .word stage_end_run_right
        .word stage_end_walking_away
        .word stage_end_to_lift
        .word stage_end_run_middle
        .word stage_end_walking_away
        .word stage_end_to_lift
        .word stage_end_nop
T_9FAF:
        .word pl_anim_ground
        .word player_move
        .word pl_anim_state2
        .word pl_anim_state3
T_A54E:
        .word foe_run_ground
        .word foe_run_air
        .word foe_sinking
T_C5B1:
        .word map_cell_still
        .word map_cell_scroll_x
        .word map_cell_scroll_x
        .word map_cell_scroll_y
        .word map_cell_scroll_y
        .word map_cell_none
