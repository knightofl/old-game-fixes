; CODE0: translated from the arcade code F960 - FFB4

; call b5:68D0 through its vector b5:4069. From bank 0, returns to bank 0
far_enemy_remove_far:
        ; F960 JSR bank5_or
        jsr bank5_or
        ; F963 JSR v_enemy_remove_far
        jsr enemy_remove_far
        ; F966 JSR bank0_select
        jsr bank0_select
        ; F969 RTS
        rts

; call b5:6945 through its vector b5:406F. From bank 0, returns to bank 0
far_enemy_throw_item:
        ; F96A JSR bank5_or
        jsr bank5_or
        ; F96D JSR v_enemy_throw_item
        jsr enemy_throw_item
        ; F970 JSR bank0_select
        jsr bank0_select
        ; F973 RTS
        rts

; call b5:6ABD through its vector b5:408A. From bank 0, returns to bank 0
far_type2_try_shot:
        ; F974 JSR bank5_or
        jsr bank5_or
        ; F977 JSR v_type2_try_shot
        jsr far_s_type2_try_shot
        ; F97A JSR bank0_select
        jsr bank0_select
        ; F97D RTS
        rts

; call b5:6B2B through its vector b5:408D. From bank 0, returns to bank 0
far_enemies_leave:
        ; F97E JSR bank5_or
        jsr bank5_or
        ; F981 JSR v_enemies_leave
        jsr enemies_leave
        ; F984 JSR bank0_select
        jsr bank0_select
        ; F987 RTS
        rts

; call b1:5E19 through its vector b1:4012. From bank 0, returns to bank 0
far_floor_probe:
        ; F988 JSR bank1_or
        jsr bank1_or
        ; F98B JSR v_floor_probe
        jsr floor_probe
        ; F98E JSR bank0_select_cc
        jsr bank0_select_cc
        ; F991 RTS
        rts

; call b5:66F1 through its vector b5:4063. From bank 0, returns to bank 0
far_enemy_item_contact:
        ; F992 JSR bank5_or
        jsr bank5_or
        ; F995 JSR v_enemy_item_contact
        jsr enemy_item_contact
        ; F998 JSR bank0_select
        jsr bank0_select
        ; F99B RTS
        rts

; call b1:56F5 through its vector b1:4015. From bank 0, returns to bank 0
far_enemies_measure:
        ; F99C JSR bank1_or
        jsr bank1_or
        ; F99F JSR v_enemies_measure
        jsr enemies_measure
        ; F9A2 JSR bank0_select_cc
        jsr bank0_select_cc
        ; F9A5 RTS
        rts

; call b5:6F7F through its vector b5:409F. From bank 0, returns to bank 0
far_rank_sort_all:
        ; F9A6 JSR bank5_or
        jsr bank5_or
        ; F9A9 JSR v_rank_sort_all
        jsr far_s_rank_sort_all
        ; F9AC JSR bank0_select
        jsr bank0_select
        ; F9AF RTS
        rts

; call b1:57F6 through its vector b1:4018. From bank 0, returns to bank 0
far_enemies_rank:
        ; F9B0 JSR bank1_or
        jsr bank1_or
        ; F9B3 JSR v_enemies_rank
        jsr far_s_enemies_rank
        ; F9B6 JSR bank0_select_cc
        jsr bank0_select_cc
        ; F9B9 RTS
        rts

; call b1:519C through its vector b1:401B. From bank 0, returns to bank 0
far_enemies_seek_items:
        ; F9BA JSR bank1_or
        jsr bank1_or
        ; F9BD JSR v_enemies_seek_items
        jsr far_s_enemies_seek_items
        ; F9C0 JSR bank0_select_cc
        jsr bank0_select_cc
        ; F9C3 RTS
        rts

; call b1:4313 through its vector b1:401E. From bank 0, returns to bank 0
far_enemy_state0_ai:
        ; F9C4 JSR bank1_or
        jsr bank1_or
        ; F9C7 JSR v_enemy_state0_ai
        jsr far_s_enemy_state0_ai
        ; F9CA JSR bank0_select_cc
        jsr bank0_select_cc
        ; F9CD RTS
        rts

; call b1:529F through its vector b1:4051. From any bank, returns to it
far_obj_move_collide:
        ; FA24 JSR bank1_push
        jsr bank1_push
        ; FA27 JSR v_obj_move_collide
        jsr obj_move_collide
        ; FA2A JSR bank1_pop
        jsr bank1_pop
        ; FA2D RTS
        rts

; call b5:5829 through its vector b5:401B. From bank 0, returns to bank 0
far_stage_items_update:
        ; FA56 JSR bank5_or
        jsr bank5_or
        ; FA59 JSR v_stage_items_update
        jsr stage_items_update
        ; FA5C JSR bank0_select
        jsr bank0_select
        ; FA5F RTS
        rts

; call b1:5C88 through its vector b1:4006. From bank 0, returns to bank 0
far_floor_conveyor:
        ; FBC0 JSR bank1_or
        jsr bank1_or
        ; FBC3 JSR v_floor_conveyor
        jsr floor_conveyor
        ; FBC6 JSR bank0_select_cc
        jsr bank0_select_cc
        ; FBC9 RTS
        rts

; call b1:5CEE through its vector b1:4009. From bank 0, returns to bank 0
far_floor_pit_4:
        ; FBCA JSR bank1_or
        jsr bank1_or
        ; FBCD JSR v_floor_pit_4
        jsr floor_pit_4
        ; FBD0 JSR bank0_select_cc
        jsr bank0_select_cc
        ; FBD3 RTS
        rts

; call b1:5DD0 through its vector b1:400C. From bank 0, returns to bank 0
far_floor_pit_6:
        ; FBD4 JSR bank1_or
        jsr bank1_or
        ; FBD7 JSR v_floor_pit_6
        jsr floor_pit_6
        ; FBDA JSR bank0_select_cc
        jsr bank0_select_cc
        ; FBDD RTS
        rts

; call b1:5DDA through its vector b1:400F. From bank 0, returns to bank 0
far_floor_hazard_5:
        ; FBDE JSR bank1_or
        jsr bank1_or
        ; FBE1 JSR v_floor_hazard_5
        jsr floor_hazard_5
        ; FBE4 JSR bank0_select_cc
        jsr bank0_select_cc
        ; FBE7 RTS
        rts

; call b1:61BA through its vector b1:406F. From bank 0, returns to bank 0
far_enemy_drop_behind:
        ; FBE8 JSR bank1_or
        jsr bank1_or
        ; FBEB JSR v_enemy_drop_behind
        jsr far_s_enemy_drop_behind
        ; FBEE JSR bank0_select_cc
        jsr bank0_select_cc
        ; FBF1 RTS
        rts

; call b5:43C3 through its vector b5:40C0. From bank 0, returns to bank 0
far_enemy_type2_counter:
        ; FBF2 JSR bank5_or
        jsr bank5_or
        ; FBF5 JSR v_enemy_type2_counter
        jsr far_s_enemy_type2_counter
        ; FBF8 JSR bank0_select
        jsr bank0_select
        ; FBFB RTS
        rts

; call b1:5B90 through its vector b1:4039. From any bank, returns to it
far_target_faces_enemy:
        ; FC00 JSR bank1_push
        jsr bank1_push
        ; FC03 JSR v_target_faces_enemy
        jsr far_s_target_faces_enemy
        ; FC06 JSR bank1_pop
        jsr bank1_pop
        ; FC09 RTS
        rts

; call b5:5FFF through its vector b5:4045. From bank 0, returns to bank 0
far_text_print:
        ; FC50 JSR bank5_or
        jsr bank5_or
        ; FC53 JSR v_text_print
        jsr text_print
        ; FC56 JSR bank0_select
        jsr bank0_select
        ; FC59 RTS
        rts

; call b5:6447 through its vector b5:4057. From bank 0, returns to bank 0
far_print_number_fc78:
        ; FC78 JSR bank5_or
        jsr bank5_or
        ; FC7B JSR v_print_number
        jsr print_number
        ; FC7E JSR bank0_select
        jsr bank0_select
        ; FC81 RTS
        rts

; Select bank 5, from bank 0 only: the bits are added. A kept
bank5_or:
        ; FC82 PSHS A
        pha
        ; FC84 LDA <bank_shadow
        lda z:bank_shadow
        ; FC86 ORA #$A0 ; bank bits 101
        ora #$A0
        ; FC88 STA <bank_shadow
        sta z:bank_shadow
        ; FC8A STA IO_BANKSWITCH
        jsr setbank
        ; FC8D PULS A,PC
        php
        ply
        sty z:rT
        pla
        ldy z:rT
        phy
        plp
        rts

; Select bank 0. A and the carry kept, N and Z not
bank0_select:
        ; FC8F PSHS A
        pha
        ; FC91 LDA <bank_shadow
        lda z:bank_shadow
        ; FC93 ANDA #$1F ; bank bits 0
        and #$1F
        ; FC95 STA <bank_shadow
        sta z:bank_shadow
        ; FC97 STA IO_BANKSWITCH
        jsr setbank
        ; FC9A PULS A,PC
        pla
        rts

; call b5:5391 through its vector b5:4015. From bank 0, returns to bank 0
far_player_leave_screen:
        ; FCB4 JSR bank5_or
        jsr bank5_or
        ; FCB7 JSR v_player_leave_screen
        jsr player_leave_screen
        ; FCBA JSR bank0_select
        jsr bank0_select
        ; FCBD RTS
        rts

; call b5:6568 through its vector b5:4054. From bank 0, returns to bank 0
far_clock_update:
        ; FCC8 JSR bank5_or
        jsr bank5_or
        ; FCCB JSR v_clock_update
        jsr clock_update
        ; FCCE JSR bank0_select
        jsr bank0_select
        ; FCD1 RTS
        rts

; mission 3 only: call b5:68A2 through its vector b5:40AB. From bank 0, returns to bank 0; A is lost
far_object_bullet_contact:
        ; FD18 LDA <mission
        lda z:mission
        ; FD1A CMPA #$03 ; only the last boss shoots
        cmp #$03
        ; FD1C BNE loc_FD27
        bne loc_FD27
        ; FD1E JSR bank5_or
        rol a
        eor #1
        ror a
        jsr bank5_or
        ; FD21 JSR v_object_bullet_contact
        jsr object_bullet_contact
        ; FD24 JSR bank0_select
        jsr bank0_select
loc_FD27:
        ; FD27 RTS  ; bank 0 in both cases
        rts

; call b1:50A7 through its vector b1:4063. From bank 0, returns to bank 0
far_enemy_state13_walk_in:
        ; FD4E JSR bank1_or
        jsr bank1_or
        ; FD51 JSR v_enemy_state13_walk_in
        jsr enemy_state13_walk_in
        ; FD54 JSR bank0_select_cc
        jsr bank0_select_cc
        ; FD57 RTS
        rts

; call b1:50A7 through its vector b1:4066. From bank 0, returns to bank 0
far_enemy_state13_walk_in_fd58:
        ; FD58 JSR bank1_or
        jsr bank1_or
        ; FD5B JSR v_enemy_state14_walk_in
        jsr enemy_state13_walk_in
        ; FD5E JSR bank0_select_cc
        jsr bank0_select_cc
        ; FD61 RTS
        rts

; call b5:55A8 through its vector b5:4039. From bank 0, returns to bank 0
far_b5_nop_55a8:
        ; FD70 JSR bank5_or
        jsr bank5_or
        ; FD73 JSR v_b5_nop_55a8
        jsr b5_nop_55a8
        ; FD76 JSR bank0_select
        jsr bank0_select
        ; FD79 RTS
        rts

; call b5:55A9 through its vector b5:403C. From bank 0, returns to bank 0
far_player_grab_from_behind:
        ; FD7A JSR bank5_or
        jsr bank5_or
        ; FD7D JSR v_player_grab_from_behind
        jsr player_grab_from_behind
        ; FD80 JSR bank0_select
        jsr bank0_select
        ; FD83 RTS
        rts

; call b4:4000. From bank 0, returns to bank 0; A is lost on the way in
far_col_map_check_fd84:
        ; FD84 LDA <bank_shadow
        lda z:bank_shadow
        ; FD86 ORA #$80 ; bank 4 added to bank 0
        ora #$80
        ; FD88 STA <bank_shadow
        sta z:bank_shadow
        ; FD8A STA IO_BANKSWITCH
        jsr setbank
        ; FD8D JSR col_map_check
        jsr far_s_col_map_check
        ; FD90 JSR bank0_select
        jsr bank0_select
        ; FD93 RTS
        rts

; Save the bank in bank_save_1 and select bank 1. A kept
bank1_push:
        ; FDA0 PSHS A
        pha
        ; FDA2 LDA <bank_shadow
        lda z:bank_shadow
        ; FDA4 STA bank_save_1 ; one level only
        sta a:bank_save_1
        ; FDA7 ANDA #$1F
        and #$1F
        ; FDA9 ORA #$20 ; bank bits 001
        ora #$20
        ; FDAB STA <bank_shadow
        sta z:bank_shadow
        ; FDAD STA IO_BANKSWITCH
        jsr setbank
        ; FDB0 PULS A,PC
        pla
        rts

; Back to the bank in bank_save_1. A and all flags kept
bank1_pop:
        ; FDB2 PSHS A,CC
        pha
        php
        ; FDB4 LDA <bank_shadow
        lda z:bank_shadow
        ; FDB6 ANDA #$1F
        and #$1F
        ; FDB8 STA <bank_shadow
        sta z:bank_shadow
        ; FDBA LDA bank_save_1 ; bank of the caller
        lda a:bank_save_1
        ; FDBD ANDA #$E0
        and #$E0
        ; FDBF ORA <bank_shadow ; its bits into the shadow
        ora z:bank_shadow
        ; FDC1 STA <bank_shadow
        sta z:bank_shadow
        ; FDC3 STA IO_BANKSWITCH
        jsr setbank
        ; FDC6 PULS CC,A,PC
        ply
        sty z:rT
        pla
        ldy z:rT
        phy
        plp
        rts

; call b1:4100 through its vector b1:4000. From any bank, returns to it
far_draw_list_add:
        ; FF10 JSR bank1_push
        jsr bank1_push
        ; FF13 JSR v_draw_list_add
        jsr draw_list_add
        ; FF16 JSR bank1_pop
        jsr bank1_pop
        ; FF19 RTS
        rts

; call b1:411E through its vector b1:4003. From any bank, returns to it
far_draw_list_send:
        ; FF1A JSR bank1_push
        jsr bank1_push
        ; FF1D JSR v_draw_list_send
        jsr far_n_draw_list_send
        ; FF20 JSR bank1_pop
        jsr bank1_pop
        ; FF23 RTS
        rts

; call b3:6C22 through its vector b3:6C03. From bank 0, returns to bank 0
far_name_entry_update:
        ; FF54 JSR bank3_or ; name entry: not seen in the runs, they keep the energy full and never end with a high score
        jsr far_s_bank3_or
        ; FF57 JSR b3_name_entry
        jsr far_s_name_entry_update
loc_FF5A:
        ; FF5A JSR bank0_select ; shared end of two stubs
        jsr bank0_select
        ; FF5D RTS
        rts

; call b5:7203 through its vector b5:40A5. From bank 3, returns to bank 3
far_sign_update:
        ; FF5E JSR bank5_or
        jsr bank5_or
        ; FF61 JSR v_sign_update
        jsr sign_update
        ; FF64 BRA loc_FF5A ; saves two bytes
        bra loc_FF5A

; Select bank 4, from bank 0 only: the bits are added. A kept
bank4_or:
        ; FF80 PSHS A
        ; FF82 LDA <bank_shadow
        lda z:bank_shadow
        ; FF84 ORA #$80 ; bank bits 100
        ora #$80
        ; FF86 STA <bank_shadow
        sta z:bank_shadow
        ; FF88 STA IO_BANKSWITCH
        jsr setbank
        ; FF8B PULS A,PC
        rts

; call b4:7D9D through its vector b4:7809. From bank 0, returns to bank 0
far_bg_anim_update:
        ; FFAB JSR bank4_or
        jsr bank4_or
        ; FFAE JSR b4_bg_anim_update
        jsr bg_anim_update
        ; FFB1 JSR bank0_select
        jsr bank0_select
        ; FFB4 RTS
        rts
JT_b0_402C:
        jmp (T_b0_402C,x)
JT_b0_4DEC:
        jmp (T_b0_4DEC,x)
JT_b0_5087:
        jmp (T_b0_5087,x)
JT_b1_5714:
        jmp (T_b1_5714,x)
JT_b3_7283:
        jmp (T_b3_7283,x)
JT_8AF1:
        jmp (T_8AF1,x)
JT_BAD7:
        jmp (T_BAD7,x)
JT_BBC8:
        jmp (T_BBC8,x)
JT_BC21:
        jmp (T_BC21,x)
