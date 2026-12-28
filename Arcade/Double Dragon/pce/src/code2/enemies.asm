; CODE2: translated from the arcade code BB36 - BB81

; State $19, bank 1 $54FF: entrance of the last boss in 7 steps
enemy_state19:
        ; BB36 JSR bank1_or
        jsr far_s_bank1_or
        ; BB39 JSR v_state19_boss_entry
        jsr state19_boss_entry
        ; BB3C JSR bank0_select_cc
        jsr far_s_bank0_select_cc
        ; BB3F RTS
        rts

; State $1A, bank 1 $63DD: reinforcement of the last fight walks along the ledge to X $1B80, then state $1B
enemy_state1a:
        ; BB6E JSR bank1_or
        jsr far_s_bank1_or
        ; BB71 JSR v_state1a_walk_to_edge
        jsr state1a_walk_to_edge
        ; BB74 JSR bank0_select_cc
        jsr far_s_bank0_select_cc
        ; BB77 RTS
        rts

; State $1B, bank 1 $6411: jumps down from the ledge
enemy_state1b:
        ; BB78 JSR bank1_or
        jsr far_s_bank1_or
        ; BB7B JSR v_state1b_jump_down
        jsr state1b_jump_down
        ; BB7E JSR bank0_select_cc
        jsr far_s_bank0_select_cc
        ; BB81 RTS
        rts
