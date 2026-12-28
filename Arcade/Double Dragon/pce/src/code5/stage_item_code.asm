; CODE5: translated from the arcade code b5:5DDD - b5:5EAF

; Item kind $0A: a wall breaks open, 4 pictures of 8 frames; then the item goes and a bit is set in wall_broken.
; For a wall of slot 1 slot 0 is read by mistake: slot 1 keeps b6 for ever and the bit of the wall in slot 0 is set again. The two faults cancel out:
; b6 keeps bank 0 from starting the wall again and lets it redraw the hole. See analysis/bugs/b5a.md.
item_wall_break:
        ; b5:5DDD DEC <$19,X ; time of the picture
        ldy #25
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; b5:5DE0 BNE b5_loc_5E1C
        bne b5_loc_5E1C
        ; b5:5DE2 LDY #wall_break_pose
        ldx #<(wall_break_pose)
        stx z:rY
        ldx #>(wall_break_pose)
        stx z:rY+1
        ; b5:5DE6 INC <$18,X ; next picture
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; b5:5DE9 LDA <$18,X
        ldy #24
        lda (rX),y
        ; b5:5DEC CMPA #$04
        cmp #$04
        rol a
        eor #1
        ror a
        ; b5:5DEE BCS b5_loc_5E13 ; more pictures
        bcs b5_loc_5E13
        ; b5:5DF0 LDY #wall_break_req ; free the request slot of this wall
        ldx #<(wall_break_req)
        stx z:rY
        ldx #>(wall_break_req)
        stx z:rY+1
        ; b5:5DF4 LDA ,Y
        lda (rY)
        ; b5:5DF6 ANDA #$0F ; number without b7 and b6
        and #$0F
        ; b5:5DF8 CMPA <$1E,X
        ldy #30
        cmp (rX),y
        ; b5:5DFB BEQ b5_loc_5E01 ; slot 0: right
        beq b5_loc_5E01
        ; b5:5DFD LDA ,Y ; slot 1 is meant (LDA 1,Y, compare b5:5E45), but this reads slot 0 again
        lda (rY)
        ; b5:5DFF ANDA #$0F
        and #$0F
b5_loc_5E01:
        ; b5:5E01 STA ,Y ; b7, b6 of slot 0 off; A = number of the wall in slot 0, also when this is the wall of slot 1
        sta (rY)
        ; b5:5E03 LDY #wall_broken_bit
        ldx #<(wall_broken_bit)
        stx z:rY
        ldx #>(wall_broken_bit)
        stx z:rY+1
        ; b5:5E07 LDB wall_broken ; b0-b3 = wall 2-5 broken (mission 3), b0, b1 = wall 0, 1 (mission 0)
        ldx a:wall_broken
        stx z:rB
        ; b5:5E0A ORB A,Y
        tay
        tax
        lda z:rB
        ora (rY),y
        sta z:rB
        sax
        ; b5:5E0C STB wall_broken ; hole stays open (b0:5B1F)
        ldx z:rB
        stx a:wall_broken
        ; b5:5E0F CLR ,X ; item free
        tax
        cla
        sta (rX)
        clc
        sax
        ; b5:5E11 BRA b5_loc_5E1C
        bra b5_loc_5E1C
b5_loc_5E13:
        ; b5:5E13 LDA A,Y
        tay
        lda (rY),y
        ; b5:5E15 STA <<2,X
        ldy #2
        sta (rX),y
        ; b5:5E17 LDA #$04 ; 4 updates
        lda #$04
        ; b5:5E19 STA <$19,X
        ldy #25
        sta (rX),y
b5_loc_5E1C:
        ; b5:5E1C RTS
        rts

; Item kind $0B: stone block that shoots out of the wall and goes back, 11 steps in 56 frames; hits with damage $14 (b0:7BEF). Then its slot in trap_req is freed.
item_trap:
        ; b5:5E27 DEC <$19,X ; time of the picture
        ldy #25
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; b5:5E2A BNE b5_loc_5E5A
        bne b5_loc_5E5A
        ; b5:5E2C INC <$18,X ; next step
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; b5:5E2F LDA <$18,X
        ldy #24
        lda (rX),y
        ; b5:5E32 CMPA #$0B
        cmp #$0B
        ; b5:5E34 BCS b5_loc_5E4B
        bcc b5_loc_5E4B
        ; b5:5E36 CLR ,X ; item free
        cla
        sta (rX)
        ; b5:5E38 LDY #trap_req
        ldx #<(trap_req)
        stx z:rY
        ldx #>(trap_req)
        stx z:rY+1
        ; b5:5E3C LDA ,Y ; find the slot that holds this block
        lda (rY)
        ; b5:5E3E ANDA #$1F
        and #$1F
        ; b5:5E40 CMPA <$1E,X ; number only: an empty slot 0 looks like block 0, then slot 0 is cleared instead of slot 1. See analysis/bugs/b5a.md
        ldy #30
        cmp (rX),y
        ; b5:5E43 BEQ b5_loc_5E47
        beq b5_loc_5E47
        ; b5:5E45 LEAY <<1,Y ; slot 1. Never executed in the test runs: the first block of player 2 was block 0 there, its slot stayed busy after that
        inc z:rY
        bne L588_
        inc z:rY+1
L588_:
b5_loc_5E47:
        ; b5:5E47 CLR ,Y ; slot free
        tax
        cla
        sta (rY)
        clc
        sax
        ; b5:5E49 BRA b5_loc_5E5A
        bra b5_loc_5E5A
b5_loc_5E4B:
        ; b5:5E4B LDY #trap_steps
        ldx #<(trap_steps)
        stx z:rY
        ldx #>(trap_steps)
        stx z:rY+1
        ; b5:5E4F LSLA  ; pair of pose and time
        asl a
        ; b5:5E50 LDB A,Y
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; b5:5E52 STB <<2,X
        tax
        lda z:rB
        ldy #2
        sta (rX),y
        sax
        ; b5:5E54 INCA
        inc a
        ; b5:5E55 LDB A,Y
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; b5:5E57 STB <$19,X
        tax
        lda z:rB
        ldy #25
        sta (rX),y
        sax
b5_loc_5E5A:
        ; b5:5E5A RTS
        rts

; Item kind $0C: movement of the door in missions 0 and 2, two pictures; afterwards the item goes and door_is_open holds the result, bank 0 draws the tiles.
item_door:
        ; b5:5E71 DEC <$19,X ; time of the picture
        ldy #25
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; b5:5E74 BNE b5_loc_5E9C
        bne b5_loc_5E9C
        ; b5:5E76 LDA <$16,X ; +$16 b7 = closing
        ldy #22
        lda (rX),y
        ; b5:5E79 BMI b5_loc_5E87
        bmi b5_loc_5E87
        ; b5:5E7B INC <$18,X ; opening: step 0, 1
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; b5:5E7E LDA <$18,X
        ldy #24
        lda (rX),y
        ; b5:5E81 CMPA #$02
        cmp #$02
        ; b5:5E83 BCS door_show_step
        bcc door_show_step
        ; b5:5E85 BCC b5_loc_5E8C ; always
        bcs b5_loc_5E8C
b5_loc_5E87:
        ; b5:5E87 DEC <$18,X ; closing: step 1, 0
        ldy #24
        lda (rX),y
        dec a
        sta (rX),y
        ; b5:5E8A BPL door_show_step
        bpl door_show_step
b5_loc_5E8C:
        ; b5:5E8C CLR ,X ; item free
        cla
        sta (rX)
        clc
        ; b5:5E8E LDA <$16,X
        ldy #22
        lda (rX),y
        ; b5:5E91 BPL b5_loc_5E97
        bpl b5_loc_5E97
        ; b5:5E93 CLR door_is_open ; bank 0 waits for 0 = closed
        stz a:door_is_open
        clc
        ; b5:5E96 RTS
        rts
b5_loc_5E97:
        ; b5:5E97 LDA #$01 ; 1 = open: the enemies behind it come out (b0:5340)
        lda #$01
        ; b5:5E99 STA door_is_open
        sta a:door_is_open
b5_loc_5E9C:
        ; b5:5E9C RTS
        rts
door_show_step:
        ; b5:5E9D LDY #door_steps ; show the step
        ldx #<(door_steps)
        stx z:rY
        ldx #>(door_steps)
        stx z:rY+1
        ; b5:5EA1 LDA <$18,X
        ldy #24
        lda (rX),y
        ; b5:5EA4 LSLA
        asl a
        ; b5:5EA5 LDB A,Y
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; b5:5EA7 STB <<2,X
        tax
        lda z:rB
        ldy #2
        sta (rX),y
        sax
        ; b5:5EA9 INCA
        inc a
        ; b5:5EAA LDB A,Y
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; b5:5EAC STB <$19,X
        tax
        lda z:rB
        ldy #25
        sta (rX),y
        sax
        ; b5:5EAF RTS
        rts
