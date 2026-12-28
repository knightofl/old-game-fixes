; CODE1: translated from the arcade code F9CE - FDE1

; call b1:4AF7 through its vector b1:4021. From bank 0, returns to bank 0
far_enemy_state6_hold:
        ; F9CE JSR bank1_or ; not seen in the runs: enemy state 6, holding a player
        jsr far_s_bank1_or
        ; F9D1 JSR v_enemy_state6_hold
        jsr enemy_state6_hold
        ; F9D4 JSR bank0_select_cc
        jsr far_s_bank0_select_cc
        ; F9D7 RTS
        rts

; call b1:4B7B through its vector b1:4024. From bank 0, returns to bank 0
far_enemy_state10_ambush:
        ; F9D8 JSR bank1_or
        jsr far_s_bank1_or
        ; F9DB JSR v_enemy_state10_ambush
        jsr enemy_state10_ambush
        ; F9DE JSR bank0_select_cc
        jsr far_s_bank0_select_cc
        ; F9E1 RTS
        rts

; call b1:5171 through its vector b1:4054. From any bank, returns to it
far_face_partner:
        ; FA1A JSR bank1_push
        jsr far_s_bank1_push
        ; FA1D JSR v_face_partner
        jsr face_partner
        ; FA20 JSR bank1_pop
        jsr far_s_bank1_pop
        ; FA23 RTS
        rts

; call b1:530A through its vector b1:404E. From any bank, returns to it
far_obj_move_commit:
        ; FA2E JSR bank1_push
        jsr far_s_bank1_push
        ; FA31 JSR v_obj_move_commit
        jsr far_s_obj_move_commit
        ; FA34 JSR bank1_pop
        jsr far_s_bank1_pop
        ; FA37 RTS
        rts

; call b1:4E4B through its vector b1:404B. From any bank, returns to it
far_climb_move:
        ; FA38 JSR bank1_push
        jsr far_s_bank1_push
        ; FA3B JSR v_climb_move
        jsr far_s_climb_move
        ; FA3E JSR bank1_pop
        jsr far_s_bank1_pop
        ; FA41 RTS
        rts

; call b1:4F7E through its vector b1:4045. From any bank, returns to it; no caller
far_climb_step_top:
        ; FA42 JSR bank1_push
        jsr far_s_bank1_push
        ; FA45 JSR v_climb_step_top
        jsr far_s_climb_step_top
        ; FA48 JSR bank1_pop
        jsr far_s_bank1_pop
        ; FA4B RTS
        rts

; call b1:4FFD through its vector b1:4048. From any bank, returns to it; no caller
far_climb_step_bottom:
        ; FA4C JSR bank1_push
        jsr far_s_bank1_push
        ; FA4F JSR v_climb_step_bottom
        jsr far_s_climb_step_bottom
        ; FA52 JSR bank1_pop
        jsr far_s_bank1_pop
        ; FA55 RTS
        rts

; call b5:6608 through its vector b5:405A. From bank 0, returns to bank 0
far_hud_draw_lives_fae4:
        ; FAE4 JSR bank5_or ; not seen in the runs: start of the duel of the two players at the end of mission 3 ($B0BB)
        jsr far_s_bank5_or
        ; FAE7 JSR v_hud_draw_lives
        jsr far_s_hud_draw_lives
        ; FAEA JSR bank0_select
        jsr far_s_bank0_select
        ; FAED RTS
        rts

; call b5:735C through its vector b5:40C3. From bank 0, returns to bank 0
far_attack_prepare:
        ; FAEE JSR bank5_or
        jsr far_s_bank5_or
        ; FAF1 JSR v_attack_prepare
        jsr attack_prepare
        ; FAF4 JSR bank0_select
        jsr far_s_bank0_select
        ; FAF7 RTS
        rts

; call b3:6FBF through its vector b3:6C12. From bank 5, returns to bank 5; A is lost
far_bullet_spawn:
        ; FDC8 LDA <bank_shadow ; in the coverage runs the last boss did not fire (b5:77A5)
        lda z:bank_shadow
        ; FDCA ANDA #$1F
        and #$1F
        ; FDCC ORA #$60 ; bank bits 011
        ora #$60
        ; FDCE STA <bank_shadow
        sta z:bank_shadow
        ; FDD0 STA IO_BANKSWITCH
        jsr setbank
        ; FDD3 JSR b3_bullet_spawn
        jsr far_s_bullet_spawn
        ; FDD6 LDA <bank_shadow
        lda z:bank_shadow
        ; FDD8 ANDA #$1F
        and #$1F
        ; FDDA ORA #$A0 ; back to bank 5, the only caller is there
        ora #$A0
        ; FDDC STA IO_BANKSWITCH
        jsr setbank
        ; FDDF STA <bank_shadow
        sta z:bank_shadow
        ; FDE1 RTS
        rts
JT_b3_70A3:
        jmp (T_b3_70A3,x)
JT_8BEC:
        jmp (T_8BEC,x)
JT_B18A:
        jmp (T_B18A,x)
