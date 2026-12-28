; CODE1: jump tables

; Jump tables: T_ + bank and address of the arcade instruction that jumps through the table (f = fixed ROM); the index is a multiple of 2
T_b3_70A3:
        .word bullet_anim_fly
        .word bullet_anim_wall
        .word bullet_anim_end
T_8BEC:
        .word far_s_h_walk_move
        .word far_s_h_walk_move
        .word h_walk_climb
        .word h_walk_climb
        .word h_walk_climb
        .word h_walk_climb
        .word h_walk_climb
        .word h_walk_climb
        .word far_climb_step_top
        .word far_climb_step_bottom
T_9F4E:
        .word grapple_start
        .word grapple_control
        .word held_break_free
        .word held_kick
        .word held_release
T_A6F7:
        .word obj_knocked_down
        .word obj_knocked_down
        .word obj_knocked_down
        .word obj_knocked_down
        .word obj_knocked_down
        .word obj_knocked_down
        .word obj_knocked_down
        .word obj_knocked_down
        .word obj_knocked_death
        .word obj_knocked_stagger
enemy_attack_ptrs:
        .word enemy_attack_ptrs_A91E
        .word enemy_attack_ptrs_A928
        .word enemy_attack_ptrs_A950
        .word enemy_attack_ptrs_A958
        .word enemy_attack_ptrs_A960
        .word enemy_attack_ptrs_A96A
        .word enemy_attack_ptrs_A974
        .word enemy_attack_ptrs_A980
        .word enemy_attack_ptrs_A98C
        .word enemy_attack_ptrs_A974
        .word enemy_attack_ptrs_A980
enemy_attack_ptrs_A91E:
        .word enemy_t2_attack0
        .word enemy_t2_attack1
        .word enemy_t2_attack2
        .word enemy_t2_attack3
        .word enemy_t2_attack4
enemy_attack_ptrs_A928:
        .word enemy_attack_punch
        .word attack_strike_1e
        .word enemy_attack_jump
        .word enemy_attack_jump_kick
        .word attack_strike_1c
        .word attack_strike_36
        .word attack_strike_36
        .word attack_strike_turn
        .word attack_strike_1a
        .word attack_kick_item
        .word enemy_attack_grab_front
        .word far_s_enemy_attack_grab_behind
        .word attack_hurl_item
        .word attack_throw_item
        .word attack_swing_weapon
        .word attack_strike_2c
        .word attack_strike_1a
        .word attack_hold_throw
        .word attack_hold_hit
        .word attack_jump_turn
enemy_attack_ptrs_A950:
        .word enemy_attack_punch
        .word enemy_attack_throw
        .word enemy_big_attack2
        .word attack_hurl_item
enemy_attack_ptrs_A958:
        .word enemy_attack_punch
        .word enemy_attack_throw
        .word enemy_big_attack2
        .word attack_hurl_item
enemy_attack_ptrs_A960:
        .word enemy_attack_punch
        .word enemy_attack_throw
        .word enemy_big_attack2
        .word enemy_big_attack3
        .word attack_hurl_item
enemy_attack_ptrs_A96A:
        .word enemy_attack_punch
        .word enemy_attack_throw
        .word enemy_big_attack2
        .word enemy_big_attack3
        .word attack_hurl_item
enemy_attack_ptrs_A974:
        .word enemy_attack_punch
        .word enemy_attack_jump_kick
        .word attack_swing_weapon
        .word attack_throw_item
        .word enemy_t8_attack4
        .word far_s_enemy_attack_grab_behind
enemy_attack_ptrs_A980:
        .word enemy_attack_punch
        .word attack_swing_weapon
        .word attack_throw_item
        .word attack_hurl_item
        .word far_s_enemy_attack_grab_behind
        .word enemy_attack_jump_kick
enemy_attack_ptrs_A98C:
        .word enemy_attack_punch
        .word obj_attack_item_7
        .word obj_attack_item_7
        .word obj_attack_item_7
        .word attack_strike_1c
T_AEF4:
        .word stage_end_mission1
        .word stage_end_mission2
        .word stage_end_mission3
        .word exit_mission3
T_AF0D:
        .word stage_end_step_walk
        .word stage_end_step_text
        .word stage_end_step_leave
T_AF9C:
        .word stage_end_step_walk
        .word stage_end_m2_text
        .word stage_end_m2_lift_wait
        .word stage_end_m2_lift_ride
        .word stage_end_step_walk
        .word stage_end_step_leave
exit_m2_ptrs:
        .word exit_m2_ptrs_B00B
        .word exit_m2_ptrs_B013
exit_m2_ptrs_B00B:
        .word stage_end_step_walk
        .word stage_end_step_walk
        .word stage_end_step_text
        .word stage_end_step_leave
exit_m2_ptrs_B013:
        .word exit_m2_s1_step0
        .word exit_m2_s1_step1
T_B086:
        .word stage_end_step_walk
        .word exit_m3_2p_step1
T_B0D8:
        .word stage_end_step_walk
        .word exit_m3_1p_step1
        .word exit_step_nop
T_B18A:
        .word h_state_walk
        .word obj_state_knocked
        .word obj_state_hit
        .word obj_state_dazed
        .word far_s_obj_state_get_up
        .word obj_state_lying
        .word player_state_hold
        .word far_s_player_state_attack
        .word far_s_player_state_attack
        .word player_state_hold_behind
        .word obj_state_grapple
        .word obj_state_fall_out
        .word far_s_obj_state_partner_hidden
        .word obj_state_pick_up
        .word h_state_walk
        .word far_s_obj_state_airborne
        .word far_s_obj_state_partner_hidden
        .word far_s_obj_state_airborne
        .word far_s_obj_state_partner_hidden
        .word far_s_obj_state_partner_hidden
        .word far_s_obj_state_partner_hidden
        .word far_s_obj_state_partner_hidden
        .word obj_state_lift_item
        .word far_s_obj_state_partner_hidden
        .word obj_state_removed_by_terrain
