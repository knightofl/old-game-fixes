; CODE5: jump tables

; Jump tables: T_ + bank and address of the arcade instruction that jumps through the table (f = fixed ROM); the index is a multiple of 2
T_b0_49C7:
        .word title_step_fade_in
        .word title_step_flash
T_b0_7B4A:
        .word item_contact_0
        .word far_s_no_event
        .word far_s_no_event
        .word item_contact_3
        .word item_contact_4
        .word item_contact_5
        .word item_contact_6
        .word item_contact_7
        .word far_s_no_event
        .word item_contact_9
        .word far_s_no_event
        .word item_contact_B
        .word far_s_no_event
        .word far_s_no_event
        .word item_contact_E
        .word item_contact_F
T_b3_6CD8:
        .word name_entry_nop
        .word name_entry_enter
        .word name_entry_delete
        .word name_entry_nop
        .word name_entry_enter
        .word name_entry_nop
        .word name_entry_nop
        .word name_entry_nop
T_b3_748B:
        .word end_effect_swing_right
        .word end_effect_swing_left
T_b5_5432:
        .word player_respawn_m0
        .word player_respawn_m1
        .word player_respawn_m2
        .word player_respawn_m3
