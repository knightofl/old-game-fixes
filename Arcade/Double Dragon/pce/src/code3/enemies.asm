; CODE3: translated from the arcade code BB22 - BB2B

; State $12, bank 1 $4D90: on a ladder or fence, phase in +$37
enemy_state12:
        ; BB22 JSR bank1_or
        jsr far_s_bank1_or
        ; BB25 JSR v_enemy_state12_climb
        jsr enemy_state12_climb
        ; BB28 JSR bank0_select_cc
        jsr far_s_bank0_select_cc
        ; BB2B RTS
        rts
