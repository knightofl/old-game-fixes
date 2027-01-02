; CODE5: jump_tables의 점프 표

; Jump tables: T_ + bank and address of the arcade instruction that jumps through the table (f = fixed ROM); the index is a multiple of 2
T_b6_6450:
        .word plr_scroll_none
        .word plr_scroll_up
        .word plr_scroll_none
        .word plr_scroll_right
        .word plr_scroll_none
T_b6_68A0:
        .word far_s_boss_explode
        .word boss_explode_start
        .word jumper_walk
        .word jumper_jump
        .word jumper_jump
        .word jumper_jump
        .word jumper_throw
        .word jumper_throw
T_b6_68EE:
        .word jumper_throw_begin
        .word jumper_throw_wait
        .word jumper_throw_release
T_b6_6993:
        .word jumper_walk_begin
        .word jumper_walk_step
T_b6_6A1F:
        .word jumper_choose_strong
        .word jumper_choose_weak
T_b6_6B08:
        .word jumper_jump_begin
        .word jumper_jump_takeoff
        .word jumper_jump_air
        .word jumper_jump_end
        .word jumper_jump_fall
T_b6_6C2C:
        .word disc_begin
        .word disc_flatter
        .word disc_level
        .word disc_rise
        .word disc_fly
T_b6_6D6A:
        .word dropper_setup
        .word dropper_move_in
        .word dropper_fight
T_b6_6DD1:
        .word far_s_boss_explode
        .word boss_explode_start
        .word dropper_action
T_b6_6E3E:
        .word launch_a_wait
        .word launch_a_open
        .word launch_a_close
T_b6_6F16:
        .word launch_b_wait
        .word launch_b_open
        .word launch_b_close
T_94EA:
        .word dying_nop
        .word dying_floor
        .word dying_water
        .word dying_wall
        .word dying_floor
        .word dying_nop
        .word dying_floor
        .word dying_nop
T_A5CD:
        .word foe1_run_ground
        .word foe1_run_air
T_AAA2:
        .word foeB_run_ground
        .word foeB_run_air
T_B0C6:
        .word cshot1_start
        .word cshot1_rise
        .word cshot1_fall
        .word far_s_eshot_explode
