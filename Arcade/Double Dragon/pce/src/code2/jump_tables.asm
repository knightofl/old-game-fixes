; CODE2: jump tables

; Jump tables: T_ + bank and address of the arcade instruction that jumps through the table (f = fixed ROM); the index is a multiple of 2
T_b1_43AD:
        .word ai_mode0_approach
        .word ai_mode1_get_behind
        .word ai_mode2_get_in_front
        .word ai_mode3_fetch_item
        .word ai_mode4_wait
        .word ai_mode5_attack_only
        .word ai_mode6_circle
        .word ai_mode7_keep_distance
        .word ai_mode8_retreat
        .word ai_mode9_reset
        .word ai_mode9_reset
        .word ai_modeB_back_off
        .word ai_modeC_leave
        .word ai_modeE_detour
        .word ai_modeE_detour
        .word ai_modeF_go_to_ladder
T_b1_4706:
        .word circle_0_leave_row
        .word circle_1_to_target
        .word circle_2_past_target
        .word circle_3_back_to_row
T_b1_5514:
        .word intro_wait
        .word intro_get_up
        .word intro_walk_right
        .word intro_hidden_1
        .word intro_walk_left
        .word intro_hidden_2
        .word intro_finish
T_b1_5816:
        .word rank_none
        .word rank_p1
        .word rank_p2
        .word rank_both
T_b5_42BC:
        .word attack_weapon_keep
        .word attack_weapon_light
        .word attack_weapon_heavy
        .word attack_weapon_keep
        .word attack_weapon_heavy
        .word attack_weapon_heavy
        .word attack_weapon_light
T_b5_5F45:
        .word ambusher_wait
        .word ambusher_strike
