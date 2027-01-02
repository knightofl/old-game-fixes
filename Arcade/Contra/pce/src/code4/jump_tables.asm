; CODE4: jump_tables의 점프 표

; Jump tables: T_ + bank and address of the arcade instruction that jumps through the table (f = fixed ROM); the index is a multiple of 2
T_b0_690A:
        .word clear_all_scores
        .word clear_score_p1
        .word clear_score_p2
        .word clear_high_score
T_b0_693C:
        .word draw_all_scores
        .word draw_score_p1
        .word draw_score_p2
        .word draw_high_score
T_8124:
        .word far_n_cmd_clear_screen
        .word cmd_text
        .word cmd_set_text_attr
        .word cmd_set_digit_attr
        .word cmd_add_score
        .word cmd_clear_score
        .word cmd_draw_score
        .word no_state
        .word cmd_nop
        .word cmd_nop
        .word cmd_draw_credits
        .word cmd_nop
        .word cmd_nop
        .word cmd_draw_ranking
        .word cmd_draw_bonus_info
        .word cmd_nop_0f
        .word cmd_draw_top_line
T_A0D0:
        .word eshot_speed_x3_4
        .word eshot_speed_x1
        .word eshot_speed_x5_4
        .word eshot_speed_x3_2
T_A628:
        .word foe1_fire
        .word foe1_recoil
T_A698:
        .word foe2_run_ground
        .word foe2_run_air
T_A710:
        .word foe2_fire
        .word foe2_recoil
T_AAF8:
        .word foeB_throw_now
        .word foeB_after_throw
T_ADE7:
        .word foeA_hidden
        .word foeA_fire
        .word foeA_after_shot
        .word foeA_close
T_B15B:
        .word far_s_cfoe_dying
        .word far_s_cfoe_die_start
        .word cfoe_start_walk
        .word cfoe0_walk
T_B1CA:
        .word aimshot_speed_x1
        .word aimshot_speed_x5_4
        .word aimshot_speed_x3_2
        .word aimshot_speed_x2
T_B2F7:
        .word far_s_cfoe_dying
        .word far_s_cfoe_die_start
        .word cfoe2_start
        .word cfoe2_to_place1
        .word cfoe2_shoot1
        .word cfoe2_to_place2
        .word cfoe2_shoot2
        .word cfoe2_leave
T_B4F9:
        .word far_s_cfoe_dying
        .word far_s_cfoe_die_start
        .word cfoe1_start
        .word cfoe5_jump
        .word cfoe1_stand
T_B62C:
        .word foe21_run
        .word foe21_fire
        .word foe21_after_shot
        .word foe21_leave
