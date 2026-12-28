; CODE2: translated from the arcade code b1:4C0E - b1:4D1B

; Enemy state $11: jump or fall until there is floor below, then state 4. In: X enemy, kind +$4E: 0 up over an obstacle (b1:53DD),
; 1 down from an edge (b1:54D1), 2 off a ladder (never set), 3 scripted entrance (b1:4BB1, b5:69D2). +$18 = pose index, +$19 = calls left.
enemy_state11_leap:
        ; b1:4C0E PSHS U,Y,X,DP,B,A
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ldx z:rB
        phx
        pha
        ; b1:4C10 LDY #leap_pose_ptrs ; four pointers to the same pose list
        ldx #<(leap_pose_ptrs)
        stx z:rY
        ldx #>(leap_pose_ptrs)
        stx z:rY+1
        ; b1:4C14 LDA <$4E,X ; kind of leap
        ldy #78
        lda (rX),y
        ; b1:4C17 TFR A,B
        sta z:rB
        ; b1:4C19 LSLA
        asl a
        ; b1:4C1A LDY A,Y
        tay
        lda (rY),y
        sta z:rT
        iny
        lda (rY),y
        sta z:rY
        lda z:rT
        sta z:rY+1
        ; b1:4C1D LDA <$1B,X
        ldy #27
        lda (rX),y
        ; b1:4C20 LBMI b1_loc_4CBA ; already flying
        bpl *+5
        jmp b1_loc_4CBA
        ; b1:4C24 PSHS Y ; pose list is needed again below
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ; b1:4C26 JSR far_state_begin
        jsr far_s_state_begin
        ; b1:4C29 LDU #leap_jump_ptrs ; list of jump numbers for the kind
        ldx #<(leap_jump_ptrs)
        stx z:rU
        ldx #>(leap_jump_ptrs)
        stx z:rU+1
        ; b1:4C2C TFR B,A
        lda z:rB
        ; b1:4C2E LSLA
        asl a
        ; b1:4C2F LDU A,U
        tay
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        ; b1:4C31 CMPB #$02 ; kinds 0 and 1: y - 3
        ldx z:rB
        cpx #$02
        ; b1:4C33 BCC b1_loc_4C42 ; 2 or 3
        bcs b1_loc_4C42
        ; b1:4C35 PSHS B ; jump off a little nearer to the viewer
        ldx z:rB
        phx
        ; b1:4C37 LDD <<6,X ; y - 3
        ldy #7
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b1:4C39 ADDD #$FFFD
        tax
        clc
        lda z:rB
        adc #$FD
        sta z:rB
        txa
        adc #$FF
        ; b1:4C3C STD <<6,X
        ldy #6
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b1:4C3E PULS B
        plx
        stx z:rB
        ; b1:4C40 BRA b1_loc_4C7A
        jmp b1_loc_4C7A
b1_loc_4C42:
        ; b1:4C42 CMPB #$02 ; kind 2: y offset by direction sector
        ldx z:rB
        cpx #$02
        ; b1:4C44 BNE b1_loc_4C5F
        bne b1_loc_4C5F
        ; b1:4C46 LDB <<$0D,X ; not reached: no code sets kind 2, although climb_fall_off sets the direction for it (bug, see b1:4F5C)
        ldy #13
        lda (rX),y
        sta z:rB
        ; b1:4C48 LSRB
        lsr z:rB
        ; b1:4C49 LSRB
        lsr z:rB
        ; b1:4C4A LSRB
        lsr z:rB
        ; b1:4C4B LSRB
        lsr z:rB
        ; b1:4C4C LSRB
        lsr z:rB
        ; b1:4C4D ANDB #$07 ; direction / 32 = sector 0-7
        lda z:rB
        and #$07
        sta z:rB
        ; b1:4C4F PSHS U,B
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ldx z:rB
        phx
        ; b1:4C51 LDU #leap_dy_sector
        ldx #<(leap_dy_sector)
        stx z:rU
        ldx #>(leap_dy_sector)
        stx z:rU+1
        ; b1:4C54 LSLB  ; words
        asl z:rB
        ; b1:4C55 LDD B,U
        ldy z:rB
        lda (rU),y
        tax
        iny
        lda (rU),y
        sta z:rB
        txa
        ; b1:4C57 ADDD <<6,X ; 16 nearer to the viewer
        tax
        clc
        lda z:rB
        ldy #7
        adc (rX),y
        sta z:rB
        txa
        dey
        adc (rX),y
        ; b1:4C59 STD <<6,X
        ldy #6
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b1:4C5B PULS B,U
        plx
        stx z:rB
        plx
        stx z:rU+1
        plx
        stx z:rU
        ; b1:4C5D BRA b1_loc_4C7A
        bra b1_loc_4C7A
b1_loc_4C5F:
        ; b1:4C5F LDA <mission ; kind 3: y offset by mission and entrance
        lda z:mission
        ; b1:4C61 LSLA
        asl a
        ; b1:4C62 LDU A,U ; U = jump numbers of the mission
        tay
        tax
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        sax
        ; b1:4C64 LDB <$4B,X ; entrance, from 1. 0 here (kind 3 without an entrance) would read the bytes before the tables
        tax
        ldy #75
        lda (rX),y
        sta z:rB
        sax
        ; b1:4C67 DECB
        dec z:rB
        ; b1:4C68 LDY #leap_dy_mission
        ldx #<(leap_dy_mission)
        stx z:rY
        ldx #>(leap_dy_mission)
        stx z:rY+1
        ; b1:4C6C LDY A,Y ; Y = y offsets of the mission
        tay
        lda (rY),y
        sta z:rT
        iny
        lda (rY),y
        sta z:rY
        lda z:rT
        sta z:rY+1
        ; b1:4C6F PSHS B
        ldx z:rB
        phx
        ; b1:4C71 LSLB
        asl z:rB
        ; b1:4C72 LDD B,Y
        ldy z:rB
        lda (rY),y
        tax
        iny
        lda (rY),y
        sta z:rB
        txa
        ; b1:4C74 ADDD <<6,X ; y at once 16 nearer: out of the window or door frame
        tax
        clc
        lda z:rB
        ldy #7
        adc (rX),y
        sta z:rB
        txa
        dey
        adc (rX),y
        ; b1:4C76 STD <<6,X
        ldy #6
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b1:4C78 PULS B
        plx
        stx z:rB
b1_loc_4C7A:
        ; b1:4C7A LDA B,U ; jump number
        ldy z:rB
        lda (rU),y
        ; b1:4C7C PSHS A ; kept on the stack while +$13 is tested
        pha
        ; b1:4C7E LDA <$13,X ; b6 of +$13 = fell off surface $0A-$0C: jump number 5
        ldy #19
        lda (rX),y
        ; b1:4C81 BITA #$40
        bit #$40
        ; b1:4C83 BEQ b1_loc_4C89
        beq b1_loc_4C89
        ; b1:4C85 LDA #$05 ; 5 = z speed 6, x speed 2: a real jump off the special floor
        lda #$05
        ; b1:4C87 STA ,S
        tsx
        sta a:$2101+0,x
b1_loc_4C89:
        ; b1:4C89 PULS A
        pla
        ; b1:4C8B JSR far_ballistic_start ; load speeds from the list at b0:482E, movement mode 2 (ballistic)
        jsr far_ballistic_start
        ; b1:4C8E PULS Y ; pose list
        plx
        stx z:rY+1
        plx
        stx z:rY
        ; b1:4C90 LDA ,X
        lda (rX)
        ; b1:4C92 ANDA #$F0 ; motion mode 2: speeds +$0F, +$11 and gravity +$0D
        and #$F0
        ; b1:4C94 ORA #$02
        ora #$02
        ; b1:4C96 STA ,X
        sta (rX)
        ; b1:4C98 LDA ,Y+ ; first pose $17, 8 calls
        lda (rY)
        inc z:rY
        bne L254_
        inc z:rY+1
L254_:
        ; b1:4C9A ORA <<3,X
        ldy #3
        ora (rX),y
        ; b1:4C9C STA <<2,X
        ldy #2
        sta (rX),y
        ; b1:4C9E LDA ,Y
        lda (rY)
        ; b1:4CA0 STA <$19,X
        ldy #25
        sta (rX),y
        ; b1:4CA3 LDA <$15,X
        ldy #21
        lda (rX),y
        ; b1:4CA6 ORA #$40 ; in the air
        ora #$40
        ; b1:4CA8 STA <$15,X
        ldy #21
        sta (rX),y
        ; b1:4CAB LDA <$13,X ; b6 is used up
        ldy #19
        lda (rX),y
        ; b1:4CAE ANDA #$BF
        and #$BF
        ; b1:4CB0 STA <$13,X
        ldy #19
        sta (rX),y
        ; b1:4CB3 TST <<3,X
        ldy #3
        tax
        lda (rX),y
        sax
        ; b1:4CB5 BPL b1_loc_4CBA ; facing left: x speed negated
        bpl b1_loc_4CBA
        ; b1:4CB7 JSR far_speed_x_negate ; presets are made for facing right
        jsr far_speed_x_negate
b1_loc_4CBA:
        ; b1:4CBA DEC <$19,X ; pose timer
        ldy #25
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; b1:4CBD BNE b1_loc_4CD7
        bne b1_loc_4CD7
        ; b1:4CBF LDA <$18,X ; index stops at 2
        ldy #24
        lda (rX),y
        ; b1:4CC2 CMPA #$02
        cmp #$02
        ; b1:4CC4 BCC b1_loc_4CCA
        bcs b1_loc_4CCA
        ; b1:4CC6 INCA
        inc a
        ; b1:4CC7 STA <$18,X
        ldy #24
        sta (rX),y
b1_loc_4CCA:
        ; b1:4CCA LSLA
        asl a
        ; b1:4CCB LDB A,Y ; pose
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; b1:4CCD ORB <<3,X
        tax
        lda z:rB
        ldy #3
        ora (rX),y
        sta z:rB
        sax
        ; b1:4CCF STB <<2,X
        tax
        lda z:rB
        ldy #2
        sta (rX),y
        sax
        ; b1:4CD1 INCA
        inc a
        ; b1:4CD2 LDB A,Y ; calls
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; b1:4CD4 STB <$19,X
        tax
        lda z:rB
        ldy #25
        sta (rX),y
        sax
b1_loc_4CD7:
        ; b1:4CD7 JSR obj_move_collide ; one step of the flight
        jsr far_s_obj_move_collide
        ; b1:4CDA JSR obj_move_commit ; take the position after collision
        jsr obj_move_commit
        ; b1:4CDD LDA <$11,X ; z speed; positive = up
        ldy #17
        lda (rX),y
        ; b1:4CE0 BPL b1_loc_4D1B ; still going up
        bpl b1_loc_4D1B
        ; b1:4CE2 LDA col_floor
        lda a:col_floor
        ; b1:4CE5 ANDA #$F0 ; normal floor
        and #$F0
        ; b1:4CE7 BNE b1_loc_4D03
        bne b1_loc_4D03
        ; b1:4CE9 LDA col_floor2
        lda a:col_floor2
        ; b1:4CEC ANDA #$F0 ; surface of kind 8-$0C counts as floor too
        and #$F0
        ; b1:4CEE BEQ b1_loc_4D1B
        beq b1_loc_4D1B
        ; b1:4CF0 LDA col_surface ; which special floor
        lda a:col_surface
        ; b1:4CF3 CMPA #$0A
        cmp #$0A
        ; b1:4CF5 BCS b1_loc_4D03 ; 8, 9: ordinary landing
        bcc b1_loc_4D03
        ; b1:4CF7 CMPA #$0D
        cmp #$0D
        ; b1:4CF9 BCC b1_loc_4D03
        bcs b1_loc_4D03
        ; b1:4CFB LDA <$13,X ; $0A-$0C: from there the next leap needs jump number 5
        ldy #19
        lda (rX),y
        ; b1:4CFE ORA #$40 ; remembered for the next leap
        ora #$40
        ; b1:4D00 STA <$13,X
        ldy #19
        sta (rX),y
b1_loc_4D03:
        ; b1:4D03 LDA #$04 ; landed: state 4, movement mode 1
        lda #$04
        ; b1:4D05 STA <$1B,X
        ldy #27
        sta (rX),y
        ; b1:4D08 LDA ,X ; +$0D is a direction again
        lda (rX)
        ; b1:4D0A ANDA #$F0
        and #$F0
        ; b1:4D0C ORA #$01
        ora #$01
        ; b1:4D0E STA ,X ; motion mode 1
        sta (rX)
        ; b1:4D10 LDA <$15,X ; not in the air any more
        ldy #21
        lda (rX),y
        ; b1:4D13 ANDA #$BF
        and #$BF
        ; b1:4D15 STA <$15,X
        ldy #21
        sta (rX),y
        ; b1:4D18 CLR <$4B,X ; entry finished
        ldy #75
        lda #0
        sta (rX),y
        clc
b1_loc_4D1B:
        ; b1:4D1B PULS A,B,DP,X,Y,U,PC
        php
        ply
        sty z:rT
        pla
        plx
        stx z:rB
        plx
        stx z:rY+1
        plx
        stx z:rY
        plx
        stx z:rU+1
        plx
        stx z:rU
        ldy z:rT
        phy
        plp
        rts
