; CODE5: translated from the arcade code FA70 - FFDC

; call b5:6608 through its vector b5:405A. From bank 0, returns to bank 0
far_hud_draw_lives:
        ; FA70 JSR bank5_or ; not seen in the runs: extra life by score (b0:438E)
        jsr far_s_bank5_or
        ; FA73 JSR v_hud_draw_lives
        jsr hud_draw_lives
        ; FA76 JSR bank0_select
        jsr far_s_bank0_select
        ; FA79 RTS
        rts

; call b4:780C through its vector b4:7800. From bank 3, returns to bank 3
far_fade_update:
        ; FA80 JSR bank4_set
        jsr bank4_set
        ; FA83 JSR b4_fade_update
        jsr fade_update
        ; FA86 JSR bank3_set
        jsr bank3_set
        ; FA89 RTS
        rts

; Select bank 4. A kept
bank4_set:
        ; FA8A PSHS A
        ; FA8C LDA <bank_shadow
        lda z:bank_shadow
        ; FA8E ANDA #$1F ; out with the old bank
        and #$1F
        ; FA90 ORA #$80 ; bank bits 100
        ora #$80
        ; FA92 STA <bank_shadow
        sta z:bank_shadow
        ; FA94 STA IO_BANKSWITCH
        jsr setbank
        ; FA97 PULS A,PC
        rts

; call b1:6501 through its vector b1:409C. From bank 0, returns to bank 0; A is lost
far_demo_input_read:
        ; FAA0 LDA <bank_shadow
        lda z:bank_shadow
        ; FAA2 ANDA #$1F ; bank 1 without a subroutine
        and #$1F
        ; FAA4 ORA #$20
        ora #$20
        ; FAA6 STA <bank_shadow ; A of the caller is lost
        sta z:bank_shadow
        ; FAA8 STA IO_BANKSWITCH
        jsr setbank
        ; FAAB LBSR v_demo_input_read
        jsr demo_input_read
        ; FAAE LDA <bank_shadow
        lda z:bank_shadow
        ; FAB0 ANDA #$1F ; bank 0
        and #$1F
        ; FAB2 STA <bank_shadow
        sta z:bank_shadow
        ; FAB4 STA IO_BANKSWITCH
        jsr setbank
        ; FAB7 RTS
        rts

; call b5:725A through its vector b5:4093. From bank 0, returns to bank 0
far_sign_draw:
        ; FADA JSR bank5_or
        jsr far_s_bank5_or
        ; FADD JSR v_sign_draw
        jsr sign_draw
        ; FAE0 JSR bank0_select
        jsr far_s_bank0_select
        ; FAE3 RTS
        rts

; call b5:53D6 through its vector b5:4018. From bank 0, returns to bank 0
far_player_respawn_place:
        ; FCAA JSR bank5_or
        jsr far_s_bank5_or
        ; FCAD JSR v_player_respawn_place
        jsr player_respawn_place
        ; FCB0 JSR bank0_select
        jsr far_s_bank0_select
        ; FCB3 RTS
        rts

; call b5:651B through its vector b5:4051. From bank 0, returns to bank 0
far_clock_init:
        ; FCBE JSR bank5_or
        jsr far_s_bank5_or
        ; FCC1 JSR v_clock_init
        jsr clock_init
        ; FCC4 JSR bank0_select
        jsr far_s_bank0_select
        ; FCC7 RTS
        rts

; call b5:6D61 through its vector b5:40B7. From bank 0, returns to bank 0
far_enemy_remove_mission1:
        ; FD3A JSR bank5_or
        jsr far_s_bank5_or
        ; FD3D JSR v_enemy_remove_mission1
        jsr enemy_remove_mission1
        ; FD40 JSR bank0_select
        jsr far_s_bank0_select
        ; FD43 RTS
        rts

; call b5:6E57 through its vector b5:40BD. From bank 0, returns to bank 0
far_enemy_remove_mission2:
        ; FD44 JSR bank5_or
        jsr far_s_bank5_or
        ; FD47 JSR v_enemy_remove_mission2
        jsr enemy_remove_mission2
        ; FD4A JSR bank0_select
        jsr far_s_bank0_select
        ; FD4D RTS
        rts

; Select bank 3, from bank 0 only: the bits are added. A is lost
bank3_or:
        ; FF4A LDA <bank_shadow
        lda z:bank_shadow
        ; FF4C ORA #$60
        ora #$60
        ; FF4E STA <bank_shadow
        sta z:bank_shadow
        ; FF50 STA IO_BANKSWITCH
        jsr setbank
        ; FF53 RTS
        rts

; Select bank 5 from any bank. A kept
bank5_set:
        ; FF8D PSHS A
        pha
        ; FF8F LDA <bank_shadow
        lda z:bank_shadow
        ; FF91 ANDA #$1F ; out with the old bank
        and #$1F
        ; FF93 ORA #$A0 ; bank bits 101
        ora #$A0
        ; FF95 STA <bank_shadow
        sta z:bank_shadow
        ; FF97 STA IO_BANKSWITCH
        jsr setbank
        ; FF9A PULS A,PC
        php
        ply
        sty z:rT
        pla
        ldy z:rT
        phy
        plp
        rts

; Select bank 3 from any bank. A kept
bank3_set:
        ; FF9C PSHS A
        pha
        ; FF9E LDA <bank_shadow
        lda z:bank_shadow
        ; FFA0 ANDA #$1F ; out with the old bank
        and #$1F
        ; FFA2 ORA #$60 ; bank bits 011
        ora #$60
        ; FFA4 STA <bank_shadow
        sta z:bank_shadow
        ; FFA6 STA IO_BANKSWITCH
        jsr setbank
        ; FFA9 PULS A,PC
        pla
        rts

; call b4:7BBE through its vector b4:7803. From bank 0, returns to bank 0
far_intro_palette_load:
        ; FFB5 JSR bank4_or
        jsr far_s_bank4_or
        ; FFB8 JSR b4_intro_palette
        jsr intro_palette_load
        ; FFBB JSR bank0_select
        jsr far_s_bank0_select
        ; FFBE RTS
        rts

; call b5:5FFF through its vector b5:4045. From bank 3, returns to bank 3
far_text_print_ffc9:
        ; FFC9 JSR bank5_set ; not seen in the runs: name entry (b3:6C87) and closing message of the ending (b3:7405)
        jsr bank5_set
        ; FFCC JSR v_text_print
        jsr far_s_text_print
        ; FFCF JSR bank3_set
        jsr bank3_set
        ; FFD2 RTS
        rts

; call b0:4449 through its vector b0:4000. From bank 3, returns to bank 3
far_input_read_ffd3:
        ; FFD3 JSR bank0_select ; not seen in the runs: name entry (b3:6E0F)
        jsr far_s_bank0_select
        ; FFD6 JSR v_input_read
        jsr far_s_input_read
        ; FFD9 JSR bank3_set
        jsr bank3_set
        ; FFDC RTS
        rts
JT_b0_49C7:
        jmp (T_b0_49C7,x)
JT_b0_7B4A:
        jmp (T_b0_7B4A,x)
JT_b3_6CD8:
        jmp (T_b3_6CD8,x)
JT_b3_748B:
        jmp (T_b3_748B,x)
