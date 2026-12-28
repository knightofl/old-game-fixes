; CODE5: translated from the arcade code b5:651B - b5:6640

; Load the time of the mission, draw the clock and erase the TIME OVER message. Called at the start of a mission ($8302), when a player
; joins ($87B6), when one respawns after the time was over ($84E0) and before the final duel ($B0B8). All registers kept.
clock_init:
        ; b5:651B PSHS Y,X,B,A
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ldx z:rB
        phx
        pha
        ; b5:651D LDY #clock_start_values
        ldx #<(clock_start_values)
        stx z:rY
        ldx #>(clock_start_values)
        stx z:rY+1
        ; b5:6521 LDA <mission ; mission 3 has a second value for section 1 and up
        lda z:mission
        ; b5:6523 CMPA #$03
        cmp #$03
        ; b5:6525 BNE b5_loc_652D
        bne b5_loc_652D
        ; b5:6527 TST <section ; last mission, first section: normal value
        ldx z:section
        ; b5:6529 BEQ b5_loc_652D
        beq b5_loc_652D
        ; b5:652B LDA #$04 ; entry 4: the final duel has a short time
        lda #$04
b5_loc_652D:
        ; b5:652D LDB A,Y
        tay
        lda (rY),y
        sta z:rB
        ; b5:652F CLRA
        cla
        ; b5:6530 STD clock_hi ; clock_hi = 0: at most 99 counts
        sta a:clock_hi
        ldx z:rB
        stx a:clock_hi+1
        ; b5:6533 CLR clock_ticks
        stz a:clock_ticks
        ; b5:6536 LDY #clock_caption ; caption TIME in tiles, 2 rows of 4
        ldx #<(clock_caption)
        stx z:rY
        ldx #>(clock_caption)
        stx z:rY+1
        ; b5:653A LDA #$00 ; colour 0
        lda #$00
        ; b5:653C LDX #fg_vram+$11A ; row 4, column 13
        ldx #<(fg_vram+$11A)
        stx z:rX
        ldx #>(fg_vram+$11A)
        stx z:rX+1
b5_loc_653F:
        ; b5:653F LDB ,Y+
        tax
        lda (rY)
        sta z:rB
        sax
        inc z:rY
        bne L631_
        inc z:rY+1
L631_:
        ; b5:6541 CMPB #$FF ; end of the row
        ldx z:rB
        cpx #$FF
        ; b5:6543 BEQ b5_loc_6549
        beq b5_loc_6549
        ; b5:6545 STD ,X++
        sta (rX)
        tax
        lda z:rB
        ldy #1
        sta (rX),y
        sax
        inc z:rX
        bne L632_
        inc z:rX+1
L632_:
        inc z:rX
        bne L633_
        inc z:rX+1
L633_:
        ; b5:6547 BRA b5_loc_653F
        bra b5_loc_653F
b5_loc_6549:
        ; b5:6549 LDX #fg_vram+$15A ; row 5, column 13
        ldx #<(fg_vram+$15A)
        stx z:rX
        ldx #>(fg_vram+$15A)
        stx z:rX+1
b5_loc_654C:
        ; b5:654C LDB ,Y+
        tax
        lda (rY)
        sta z:rB
        sax
        inc z:rY
        bne L634_
        inc z:rY+1
L634_:
        ; b5:654E CMPB #$FF
        ldx z:rB
        cpx #$FF
        ; b5:6550 BEQ b5_loc_6556
        beq b5_loc_6556
        ; b5:6552 STD ,X++
        sta (rX)
        tax
        lda z:rB
        ldy #1
        sta (rX),y
        sax
        inc z:rX
        bne L635_
        inc z:rX+1
L635_:
        inc z:rX
        bne L636_
        inc z:rX+1
L636_:
        ; b5:6554 BRA b5_loc_654C
        bra b5_loc_654C
b5_loc_6556:
        ; b5:6556 JSR clock_draw
        jsr far_s_clock_draw
        ; b5:6559 CLR clock_flags ; TIME OVER not shown
        stz a:clock_flags
        clc
        ; b5:655C LDA #$9F ; message $1F with b7 = erase
        lda #$9F
        ; b5:655E JSR text_print
        jsr far_s_text_print
        ; b5:6561 PULS A,B,X,Y,PC
        pla
        plx
        stx z:rB
        plx
        stx z:rX+1
        plx
        stx z:rX
        plx
        stx z:rY+1
        plx
        stx z:rY
        rts

; Draw the lives of both players next to their pictures, 9 at most (the switch for endless lives stores 99)
hud_draw_lives:
        ; b5:6608 PSHS X
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ; b5:660A LDA p1_lives ; lives left, BCD
        lda a:p1_lives
        ; b5:660D CMPA #$09
        cmp #$09
        ; b5:660F BCS b5_loc_6613
        bcc b5_loc_6613
        ; b5:6611 LDA #$09 ; show 9
        lda #$09
b5_loc_6613:
        ; b5:6613 LDX #tall_digits
        ldx #<(tall_digits)
        stx z:rX
        ldx #>(tall_digits)
        stx z:rX+1
        ; b5:6616 LSLA  ; two tiles per digit
        asl a
        ; b5:6617 LEAX A,X
        clx
        tay
        bpl L643_
        dex
L643_:
        clc
        adc z:rX
        sta z:rX
        txa
        adc z:rX+1
        sta z:rX+1
        ; b5:6619 LDA #$00 ; colour 0
        lda #$00
        ; b5:661B LDB ,X+ ; upper half: row 28, column 4
        tax
        lda (rX)
        sta z:rB
        sax
        inc z:rX
        bne L644_
        inc z:rX+1
L644_:
        ; b5:661D STD fg_vram+$708
        sta a:fg_vram+$708
        ldx z:rB
        stx a:fg_vram+$708+1
        ; b5:6620 LDB ,X+ ; lower half: row 29
        tax
        lda (rX)
        sta z:rB
        sax
        inc z:rX
        bne L645_
        inc z:rX+1
L645_:
        ; b5:6622 STD fg_vram+$748
        sta a:fg_vram+$748
        ldx z:rB
        stx a:fg_vram+$748+1
        ; b5:6625 LDA p2_lives ; the same for player 2
        lda a:p2_lives
        ; b5:6628 CMPA #$09
        cmp #$09
        ; b5:662A BCS b5_loc_662E
        bcc b5_loc_662E
        ; b5:662C LDA #$09 ; show 9
        lda #$09
b5_loc_662E:
        ; b5:662E LDX #tall_digits
        ldx #<(tall_digits)
        stx z:rX
        ldx #>(tall_digits)
        stx z:rX+1
        ; b5:6631 LSLA
        asl a
        ; b5:6632 LEAX A,X
        php
        clx
        tay
        bpl L646_
        dex
L646_:
        clc
        adc z:rX
        sta z:rX
        txa
        adc z:rX+1
        sta z:rX+1
        plp
        ; b5:6634 LDA #$00
        lda #$00
        ; b5:6636 LDB ,X+ ; upper half: row 28, column 24
        tax
        lda (rX)
        sta z:rB
        sax
        inc z:rX
        bne L647_
        inc z:rX+1
L647_:
        ; b5:6638 STD fg_vram+$730
        sta a:fg_vram+$730
        ldx z:rB
        stx a:fg_vram+$730+1
        ; b5:663B LDB ,X+ ; lower half: row 29
        tax
        lda (rX)
        sta z:rB
        sax
        inc z:rX
        bne L648_
        inc z:rX+1
L648_:
        ; b5:663D STD fg_vram+$770
        sta a:fg_vram+$770
        ldx z:rB
        stx a:fg_vram+$770+1
        ; b5:6640 PULS X,PC
        plx
        stx z:rX+1
        plx
        stx z:rX
        rts
