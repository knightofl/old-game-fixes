; CODE2: translated from the arcade code F900 - FD6B

; Call stubs. "_push/_pop": the bank of the caller is saved in one byte per target bank and restored; "_or": the current bank must be 0,
; because the bank bits are only added. A, B, X, Y, U and the carry reach the routine and come back unchanged, N and Z do not
; (bank1_pop and bank0_select_cc keep all flags).
; call b5:6ED3 through its vector b5:4096. From any bank, returns to it
far_rank_add_p1:
        ; F900 JSR bank5_push
        jsr bank5_push
        ; F903 JSR v_rank_add_p1
        jsr rank_add_p1
        ; F906 JSR bank5_pop
        jsr bank5_pop
        ; F909 RTS
        rts

; call b5:6F1A through its vector b5:4099. From any bank, returns to it
far_rank_add_p2:
        ; F90A JSR bank5_push ; not seen in the runs: only when player 2 goes on alone (b1:5738)
        jsr bank5_push
        ; F90D JSR v_rank_add_p2
        jsr rank_add_p2
        ; F910 JSR bank5_pop
        jsr bank5_pop
        ; F913 RTS
        rts

; call b5:6F61 through its vector b5:409C. From any bank, returns to it
far_rank_add_nearer:
        ; F914 JSR bank5_push
        jsr bank5_push
        ; F917 JSR v_rank_add_nearer
        jsr rank_add_nearer
        ; F91A JSR bank5_pop
        jsr bank5_pop
        ; F91D RTS
        rts

; call b5:7011 through its vector b5:4084. From any bank, returns to it
far_rank_assign_p1:
        ; F91E JSR bank5_push
        jsr bank5_push
        ; F921 JSR v_rank_assign_p1
        jsr rank_assign_p1
        ; F924 JSR bank5_pop
        jsr bank5_pop
        ; F927 RTS
        rts

; call b5:708A through its vector b5:4087. From any bank, returns to it
far_rank_assign_p2:
        ; F928 JSR bank5_push ; not seen in the runs: only while player 1 is out (b1:584F)
        jsr bank5_push
        ; F92B JSR v_rank_assign_p2
        jsr rank_assign_p2
        ; F92E JSR bank5_pop
        jsr bank5_pop
        ; F931 RTS
        rts

; call b5:7103 through its vector b5:407B. From any bank, returns to it
far_rank_assign_both:
        ; F932 JSR bank5_push
        jsr bank5_push
        ; F935 JSR v_rank_assign_both
        jsr rank_assign_both
        ; F938 JSR bank5_pop
        jsr bank5_pop
        ; F93B RTS
        rts

; call b5:6BE1 through its vector b5:4090. From any bank, returns to it
far_enemy_face_target:
        ; F93C JSR bank5_push
        jsr bank5_push
        ; F93F JSR v_enemy_face_target
        jsr enemy_face_target
        ; F942 JSR bank5_pop
        jsr bank5_pop
        ; F945 RTS
        rts

; call b0:42D3 through its vector b0:401B. From any bank, returns to it
far_score_add:
        ; F946 JSR bank0_push
        jsr bank0_push
        ; F949 JSR v_score_add
        jsr far_s_score_add
        ; F94C JSR bank0_pop
        jsr bank0_pop
        ; F94F RTS
        rts

; call b1:4C0E through its vector b1:4027. From bank 0, returns to bank 0
far_enemy_state11_leap:
        ; F9E2 JSR bank1_or
        jsr far_s_bank1_or
        ; F9E5 JSR v_enemy_state11_leap
        jsr enemy_state11_leap
        ; F9E8 JSR bank0_select_cc
        jsr far_s_bank0_select_cc
        ; F9EB RTS
        rts

; call b5:6447 through its vector b5:4057. From any bank, returns to it
far_print_number:
        ; FA00 JSR bank5_push
        jsr bank5_push
        ; FA03 JSR v_print_number
        jsr far_s_print_number
        ; FA06 JSR bank5_pop
        jsr bank5_pop
        ; FA09 RTS
        rts

; call b1:512B through its vector b1:403F. From any bank, returns to it
far_heading_to_target_x:
        ; FA60 JSR bank1_push
        jsr far_s_bank1_push
        ; FA63 JSR v_heading_to_target_x
        jsr heading_to_target_x
        ; FA66 JSR bank1_pop
        jsr far_s_bank1_pop
        ; FA69 RTS
        rts

; call b1:4466 through its vector b1:4042. From any bank, returns to it
far_ai_walk:
        ; FAD0 JSR bank1_push
        jsr far_s_bank1_push
        ; FAD3 JSR v_ai_walk
        jsr ai_walk
        ; FAD6 JSR bank1_pop
        jsr far_s_bank1_pop
        ; FAD9 RTS
        rts

; Save the bank in bank_save_0 and select bank 0. A kept. Not nestable: one save byte for all calls
bank0_push:
        ; FB24 PSHS A
        pha
        ; FB26 LDA <bank_shadow
        lda z:bank_shadow
        ; FB28 STA bank_save_0 ; one level only
        sta a:bank_save_0
        ; FB2B ANDA #$1F
        and #$1F
        ; FB2D STA <bank_shadow ; bank 0
        sta z:bank_shadow
        ; FB2F STA IO_BANKSWITCH
        jsr setbank
        ; FB32 PULS A,PC
        php
        ply
        sty z:rT
        pla
        ldy z:rT
        phy
        plp
        rts

; Back to the bank in bank_save_0. A and the carry kept. The old bank bits need no clearing, bank 0 has none
bank0_pop:
        ; FB34 PSHS A
        pha
        ; FB36 LDA bank_save_0
        lda a:bank_save_0
        ; FB39 ANDA #$E0 ; only the bank bits of the saved value
        and #$E0
        ; FB3B ORA <bank_shadow
        ora z:bank_shadow
        ; FB3D STA <bank_shadow
        sta z:bank_shadow
        ; FB3F STA IO_BANKSWITCH
        jsr setbank
        ; FB42 PULS A,PC
        php
        ply
        sty z:rT
        pla
        ldy z:rT
        phy
        plp
        rts

; call b0:46E0 through its vector b0:4003. From any bank, returns to it
far_object_direction8:
        ; FB44 JSR bank0_push
        jsr bank0_push
        ; FB47 JSR v_object_direction8
        jsr object_direction8
        ; FB4A JSR bank0_pop
        jsr bank0_pop
        ; FB4D RTS
        rts

; call b0:45D7 through its vector b0:4006. From any bank, returns to it
far_object_delta_xy:
        ; FB4E JSR bank0_push
        jsr bank0_push
        ; FB51 JSR v_object_delta_xy
        jsr object_delta_xy
        ; FB54 JSR bank0_pop
        jsr bank0_pop
        ; FB57 RTS
        rts

; call b0:401E through its vector b0:4009. From any bank, returns to it
far_object_move:
        ; FB58 JSR bank0_push
        jsr bank0_push
        ; FB5B JSR v_object_move
        jsr far_s_object_move
        ; FB5E JSR bank0_pop
        jsr bank0_pop
        ; FB61 RTS
        rts

; call b0:4804 through its vector b0:400C. From any bank, returns to it
far_ballistic_start:
        ; FB62 JSR bank0_push
        jsr bank0_push
        ; FB65 JSR v_ballistic_start
        jsr far_s_ballistic_start
        ; FB68 JSR bank0_pop
        jsr bank0_pop
        ; FB6B RTS
        rts

; call b0:47DB through its vector b0:400F. From any bank, returns to it
far_speed_x_negate:
        ; FB6C JSR bank0_push
        jsr bank0_push
        ; FB6F JSR v_speed_x_negate
        jsr far_s_speed_x_negate
        ; FB72 JSR bank0_pop
        jsr bank0_pop
        ; FB75 RTS
        rts

; call b0:45B1 through its vector b0:4012. From any bank, returns to it
far_random:
        ; FB76 JSR bank0_push
        jsr bank0_push
        ; FB79 JSR v_random
        jsr far_s_random
        ; FB7C JSR bank0_pop
        jsr bank0_pop
        ; FB7F RTS
        rts

; call b5:4DD9 through its vector b5:4006. From any bank, returns to it
far_enemy_attack_execute:
        ; FB8A JSR bank5_push
        jsr bank5_push
        ; FB8D JSR v_enemy_attack_execute
        jsr enemy_attack_execute
        ; FB90 JSR bank5_pop
        jsr bank5_pop
        ; FB93 RTS
        rts

; call b5:510F through its vector b5:4009. From any bank, returns to it
far_enemy_attack_plan:
        ; FB94 JSR bank5_push
        jsr bank5_push
        ; FB97 JSR v_enemy_attack_plan
        jsr enemy_attack_plan
        ; FB9A JSR bank5_pop
        jsr bank5_pop
        ; FB9D RTS
        rts

; call b5:6C1A through its vector b5:406C. From any bank, returns to it
far_enemy_try_ladder:
        ; FB9E JSR bank5_push
        jsr bank5_push
        ; FBA1 JSR v_enemy_try_ladder
        jsr enemy_try_ladder
        ; FBA4 JSR bank5_pop
        jsr bank5_pop
        ; FBA7 RTS
        rts

; call b5:6D17 through its vector b5:40A2. From any bank, returns to it
far_enemy_mode_f_check:
        ; FBA8 JSR bank5_push
        jsr bank5_push
        ; FBAB JSR v_enemy_mode_f_check
        jsr enemy_mode_f_check
        ; FBAE JSR bank5_pop
        jsr bank5_pop
        ; FBB1 RTS
        rts

; call b5:5217 through its vector b5:400C. From any bank, returns to it
far_chance_roll:
        ; FC0A JSR bank5_push
        jsr bank5_push
        ; FC0D JSR v_chance_roll
        jsr chance_roll
        ; FC10 JSR bank5_pop
        jsr bank5_pop
        ; FC13 RTS
        rts

; call b5:6BE1 through its vector b5:4090. From any bank, returns to it
far_enemy_face_target_fc14:
        ; FC14 JSR bank5_push
        jsr bank5_push
        ; FC17 JSR v_enemy_face_target
        jsr enemy_face_target
        ; FC1A JSR bank5_pop
        jsr bank5_pop
        ; FC1D RTS
        rts

; call b5:5277 through its vector b5:400F. From any bank, returns to it
far_walk_animate:
        ; FC1E JSR bank5_push
        jsr bank5_push
        ; FC21 JSR v_walk_animate
        jsr walk_animate
        ; FC24 JSR bank5_pop
        jsr bank5_pop
        ; FC27 RTS
        rts

; Save the bank in bank_save_5 and select bank 5. A kept
bank5_push:
        ; FC28 PSHS A
        pha
        ; FC2A LDA <bank_shadow
        lda z:bank_shadow
        ; FC2C STA bank_save_5 ; one level only
        sta a:bank_save_5
        ; FC2F ANDA #$1F
        and #$1F
        ; FC31 ORA #$A0 ; bank bits 101
        ora #$A0
        ; FC33 STA <bank_shadow
        sta z:bank_shadow
        ; FC35 STA IO_BANKSWITCH
        jsr setbank
        ; FC38 PULS A,PC
        php
        ply
        sty z:rT
        pla
        ldy z:rT
        phy
        plp
        rts

; Back to the bank in bank_save_5. A and the carry kept
bank5_pop:
        ; FC3A PSHS A
        pha
        ; FC3C LDA <bank_shadow
        lda z:bank_shadow
        ; FC3E ANDA #$1F
        and #$1F
        ; FC40 STA <bank_shadow ; bank 0 in the shadow while the bits are put together
        sta z:bank_shadow
        ; FC42 LDA bank_save_5
        lda a:bank_save_5
        ; FC45 ANDA #$E0 ; only the bank bits of the saved value
        and #$E0
        ; FC47 ORA <bank_shadow
        ora z:bank_shadow
        ; FC49 STA <bank_shadow
        sta z:bank_shadow
        ; FC4B STA IO_BANKSWITCH
        jsr setbank
        ; FC4E PULS A,PC
        php
        ply
        sty z:rT
        pla
        ldy z:rT
        phy
        plp
        rts

; call b5:6084 through its vector b5:4048. From bank 0, returns to bank 0
far_hud_draw:
        ; FC5A JSR bank5_or
        jsr far_s_bank5_or
        ; FC5D JSR v_hud_draw
        jsr hud_draw
        ; FC60 JSR bank0_select
        jsr far_s_bank0_select
        ; FC63 RTS
        rts

; call b1:50A7 through its vector b1:4069. From bank 0, returns to bank 0
far_enemy_state13_walk_in_fd62:
        ; FD62 JSR bank1_or ; not seen in the runs: enemy state $15, the third variant of walking in
        jsr far_s_bank1_or
        ; FD65 JSR v_enemy_state15_walk_in
        jsr far_s_enemy_state13_walk_in
        ; FD68 JSR bank0_select_cc
        jsr far_s_bank0_select_cc
        ; FD6B RTS
        rts
JT_b1_43AD:
        jmp (T_b1_43AD,x)
JT_b1_5816:
        jmp (T_b1_5816,x)
