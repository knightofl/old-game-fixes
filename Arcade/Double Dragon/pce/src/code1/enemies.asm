; CODE1: translated from the arcade code BB2C - BB35

; State $17, bank 1 $5061: entrance pause: poses $20/$21 in turn, 8 calls each, then state 0. Seen at the enemies that break out of walls; the boss of mission 2 goes through it without showing the poses
enemy_state17:
        ; BB2C JSR bank1_or
        jsr far_s_bank1_or
        ; BB2F JSR v_enemy_state17_shake
        jsr enemy_state17_shake
        ; BB32 JSR bank0_select_cc
        jsr far_s_bank0_select_cc
        ; BB35 RTS
        rts
