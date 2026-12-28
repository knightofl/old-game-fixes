; CODE1: translated from the arcade code B7E3 - B811

; Bank 5 $68A2: object X touched by a bullet (item kind $0F): reaction and loss of energy. The flags on return are those of the bank restore, not a result of the routine
; The only caller is the jump attack of enemy type 3 ($AC1D), which is planned in mission 1 only (b5:4609), where there are no bullets
b5_item0f_hit:
        ; B7E3 JSR bank5_or ; not seen in play: that attack is hardly ever chosen
        jsr far_s_bank5_or
        ; B7E6 JSR v_object_bullet_contact
        jsr far_s_object_bullet_contact
        ; B7E9 PSHS CC ; keep the result flags
        php
        ; B7EB JSR bank0_select
        jsr far_s_bank0_select
        ; B7EE PULS CC,PC
        plp
        rts

; Bank 5 $7537: enemy X waits before its attack, +$3F counts down. Out: carry set = attack now, clear = wait or the target has left
b5_attack_wait:
        ; B806 JSR bank5_or
        jsr far_s_bank5_or
        ; B809 JSR v_attack_wait
        jsr attack_wait
        ; B80C PSHS CC ; keep the carry
        php
        ; B80E JSR bank0_select
        jsr far_s_bank0_select
        ; B811 PULS CC,PC
        plp
        rts
