; CODE5: translated from the arcade code b1:50C3 - b1:50F2

; Step 0: wait for the trigger x of entrance +$4B (0-3 direct, 4-8 as 0-4, higher as 4). The records of the ROM use 4 and 5.
walk_in_wait:
        ; b1:50C3 LDA <$4B,X
        ldy #75
        lda (rX),y
        ; b1:50C6 CMPA #$04 ; 0-3
        cmp #$04
        ; b1:50C8 BCS b1_loc_50D2
        bcc b1_loc_50D2
        ; b1:50CA SUBA #$04 ; 4 and up: subtract 4
        sec
        sbc #$04
        ; b1:50CC CMPA #$05
        cmp #$05
        ; b1:50CE BCS b1_loc_50D2
        bcc b1_loc_50D2
        ; b1:50D0 LDA #$04 ; not reached: no record has an entrance above 8
        lda #$04
b1_loc_50D2:
        ; b1:50D2 LDY #walk_in_x_tbl
        ldx #<(walk_in_x_tbl)
        stx z:rY
        ldx #>(walk_in_x_tbl)
        stx z:rY+1
        ; b1:50D6 LSLA
        asl a
        ; b1:50D7 LDD A,Y
        tay
        lda (rY),y
        tax
        iny
        lda (rY),y
        sta z:rB
        txa
        ; b1:50D9 CMPD p1_x ; trigger below x of player 1
        cmp a:p1_x
        bne L263_
        ldx z:rB
        cpx a:p1_x+1
L263_:
        ; b1:50DD BCS b1_loc_50E5
        bcc b1_loc_50E5
        ; b1:50DF CMPD p2_x ; player 2
        cmp a:p2_x
        bne L264_
        ldx z:rB
        cpx a:p2_x+1
L264_:
        ; b1:50E3 BCC b1_loc_50F2 ; nobody has passed: wait
        bcs b1_loc_50F2
b1_loc_50E5:
        ; b1:50E5 LDA #$01 ; step 1
        lda #$01
        ; b1:50E7 STA <$1E,X ; the timer +$1D is still 0
        ldy #30
        sta (rX),y
        ; b1:50EA LDA ,X ; can be hit from now on
        lda (rX)
        ; b1:50EC ANDA #$F0
        and #$F0
        ; b1:50EE ORA #$C1 ; active, in play, movement mode 1
        ora #$C1
        ; b1:50F0 STA ,X
        sta (rX)
        tax
b1_loc_50F2:
        ; b1:50F2 RTS
        php
        say
        pla
        eor #1
        pha
        say
        plp
        rts
