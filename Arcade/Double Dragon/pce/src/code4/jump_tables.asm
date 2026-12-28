; CODE4: jump tables

; Jump tables: T_ + bank and address of the arcade instruction that jumps through the table (f = fixed ROM); the index is a multiple of 2
T_b0_4EBA:
        .word scroll_script_m0
        .word scroll_script_m1
        .word scroll_script_m2
        .word scroll_script_m3
T_b0_522A:
        .word door_step_open
        .word door_step_release
        .word door_step_close
        .word door_step_wait_closed
        .word door_step_end
T_b0_557F:
        .word gate_boss_enter
        .word gate_boss_wait
        .word gate_boss_end
T_b0_5CC4:
        .word lift_step0_create
        .word lift_step1_up
        .word lift_step2_open
        .word lift_step3_release
        .word lift_step4_close
        .word lift_step5_down
        .word lift_step6_next
T_b3_7220:
        .word end_npc_begin_0
        .word end_npc_begin_fall
        .word end_npc_begin_nop
        .word end_npc_begin_walk
        .word end_npc_begin_nop
        .word end_npc_begin_nop
        .word end_npc_begin_fall
        .word end_npc_begin_nop
T_b5_72A2:
        .word items_remove_left
        .word items_remove_above
        .word items_remove_left
        .word items_remove_left
T_B4CB:
        .word intro_victim_stand
        .word intro_victim_hit
        .word no_state
        .word no_state
        .word intro_victim_lift
        .word intro_victim_carried
T_B5CA:
        .word intro_attacker_wait
        .word no_state
        .word intro_attacker_walk
        .word intro_attacker_punch
T_E086:
        .word scroll_init_mission0
        .word scroll_init_common
        .word scroll_init_common
        .word scroll_init_mission3
