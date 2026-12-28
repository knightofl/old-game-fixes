; CODE5: translated from the arcade code B77C - B7D1

; Wait A frames. In: A frames. Out: A = 0, B kept
delay_frames:
        ; B77C PSHS B
        ldx z:rB
        phx
loc_B77E:
        ; B77E BSR wait_vblank ; one VBLANK pulse per turn
        jsr wait_vblank
        ; B780 BSR wait_vblank_end ; and its end, so one frame per turn
        jsr wait_vblank_end
        ; B782 DECA
        dec a
        ; B783 BNE loc_B77E
        bne loc_B77E
        ; B785 PULS B,PC
        plx
        stx z:rB
        rts

; Bank 3 $715E: the ending, active in mission 3 with one player at exit step 2. Out: B = 0 when active, 1 when not
b3_ending_update:
        ; B7C0 LDA <bank_shadow
        lda z:bank_shadow
        ; B7C2 ORA #$60 ; bank 3
        ora #$60
        ; B7C4 STA <bank_shadow
        sta z:bank_shadow
        ; B7C6 STA IO_BANKSWITCH
        jsr setbank
        ; B7C9 JSR b3_ending
        jsr ending_update
        ; B7CC PSHS CC ; the flags survive the bank change; B is the result
        ; B7CE JSR bank0_select
        jsr far_s_bank0_select
        ; B7D1 PULS CC,PC
        rts
