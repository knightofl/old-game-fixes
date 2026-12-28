; CODE1: translated from the arcade code b1:4AF7 - b1:4BC8

; Enemy state 6: has grabbed the player at +$2D from the front (type 3, $ABF0). Poses, then the attack out of the hold (state 8).
; Not seen in play. +$18 = pose index, +$19 = calls in this pose.
enemy_state6_hold:
        ; b1:4AF7 LDY <$2D,X
        ldy #45
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; b1:4AFB LDA <$1B,X ; b7 = started
        ldy #27
        lda (rX),y
        ; b1:4AFE BMI b1_loc_4B11
        bmi b1_loc_4B11
        ; b1:4B00 LDA <$15,X ; not hit any more (b4 of +$15)
        ldy #21
        lda (rX),y
        ; b1:4B03 ANDA #$EF ; b4 of +$15 cleared
        and #$EF
        ; b1:4B05 STA <$15,X
        ldy #21
        sta (rX),y
        ; b1:4B08 JSR far_state_begin
        jsr state_begin
        ; b1:4B0B JSR face_partner
        jsr face_partner
        ; b1:4B0E CLR <$25,Y ; no hits yet: hits free the held player
        ldy #37
        cla
        sta (rY),y
b1_loc_4B11:
        ; b1:4B11 LDY #enemy_hold_poses ; 2 bytes per pose
        ldx #<(enemy_hold_poses)
        stx z:rY
        ldx #>(enemy_hold_poses)
        stx z:rY+1
        ; b1:4B15 LDA <$18,X
        ldy #24
        lda (rX),y
        ; b1:4B18 LSLA
        asl a
        ; b1:4B19 INCA
        inc a
        ; b1:4B1A LDB <$19,X
        tax
        ldy #25
        lda (rX),y
        sta z:rB
        sax
        ; b1:4B1D CMPB A,Y ; time of this pose used up
        tay
        lda z:rB
        cmp (rY),y
        ; b1:4B1F BCS b1_loc_4B2E
        bcc b1_loc_4B2E
        ; b1:4B21 LDA <$18,X
        ldy #24
        lda (rX),y
        ; b1:4B24 CMPA #$02
        cmp #$02
        ; b1:4B26 BCC b1_loc_4B2E ; last pose stays
        bcs b1_loc_4B2E
        ; b1:4B28 INC <$18,X ; next pose
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; b1:4B2B CLR <$19,X
        ldy #25
        cla
        sta (rX),y
b1_loc_4B2E:
        ; b1:4B2E INC <$19,X
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; b1:4B31 LDA <$18,X ; show it
        ldy #24
        lda (rX),y
        ; b1:4B34 LSLA
        asl a
        ; b1:4B35 LDB A,Y
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; b1:4B37 ORB <<3,X
        tax
        lda z:rB
        ldy #3
        ora (rX),y
        sta z:rB
        sax
        ; b1:4B39 STB <<2,X
        tax
        lda z:rB
        ldy #2
        sta (rX),y
        sax
        ; b1:4B3B TST <$18,X
        ldy #24
        tax
        lda (rX),y
        sax
        ; b1:4B3E BEQ b1_loc_4B64 ; still the first pose
        beq b1_loc_4B64
        ; b1:4B40 LDA <$19,X
        ldy #25
        lda (rX),y
        ; b1:4B43 CMPA #$08 ; the second pose has lasted 8 calls: attack. The third pose is therefore never shown
        cmp #$08
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b1:4B45 BCS b1_loc_4B64
        bcs b1_loc_4B64
        ; b1:4B47 LDY #hold_attacks ; choose one of two attacks
        ldx #<(hold_attacks)
        stx z:rY
        ldx #>(hold_attacks)
        stx z:rY+1
        ; b1:4B4B LDA <frame_count
        lda z:frame_count
        ; b1:4B4D LSRA
        lsr a
        ; b1:4B4E ANDA #$01
        and #$01
        ; b1:4B50 LDB #$07 ; row and column from the frame counter = random choice
        ldx #$07
        stx z:rB
        ; b1:4B52 MUL  ; row * 7
        jsr mul8
        ; b1:4B53 LEAY D,Y
        tax
        clc
        lda z:rB
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        ; b1:4B55 LDA <frame_count ; uses the same bit as the row, so only 8 of the 16 bytes count; still half and half
        lda z:frame_count
        ; b1:4B57 LSRA
        lsr a
        ; b1:4B58 ANDA #$07
        and #$07
        ; b1:4B5A LDA A,Y
        tay
        lda (rY),y
        ; b1:4B5C STA <$1E,X ; attack number $11 or $12
        ldy #30
        sta (rX),y
        ; b1:4B5F LDA #$08 ; state 8 = attack during a hold
        lda #$08
        ; b1:4B61 STA <$1B,X ; state 8 without b7: starts anew
        ldy #27
        sta (rX),y
        tax
b1_loc_4B64:
        ; b1:4B64 RTS
        rts

; Enemy state $10: sits in a window or behind a wall until a player has passed the trigger x, then leaps in. +$4B = entrance number, from 1.
enemy_state10_ambush:
        ; b1:4B7B LDY #ambush_mission_tbl
        ldx #<(ambush_mission_tbl)
        stx z:rY
        ldx #>(ambush_mission_tbl)
        stx z:rY+1
        ; b1:4B7F LDA <mission ; table of the mission
        lda z:mission
        ; b1:4B81 LSLA
        asl a
        ; b1:4B82 LDY A,Y
        tay
        lda (rY),y
        sta z:rT
        iny
        lda (rY),y
        sta z:rY
        lda z:rT
        sta z:rY+1
        ; b1:4B85 LDA <$4B,X ; entrance
        ldy #75
        lda (rX),y
        ; b1:4B88 DECA
        dec a
        ; b1:4B89 LSLA  ; 4 bytes per entrance
        asl a
        ; b1:4B8A LSLA
        asl a
        ; b1:4B8B LEAY A,Y
        clx
        tay
        bpl L249_
        dex
L249_:
        clc
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        ; b1:4B8D LDA <$1B,X
        ldy #27
        lda (rX),y
        ; b1:4B90 BMI b1_loc_4B9B ; started: only watch
        bmi b1_loc_4B9B
        ; b1:4B92 JSR far_state_begin
        jsr state_begin
        ; b1:4B95 LDA ,Y ; waiting pose: $67 in most entrances, 7 = standing
        lda (rY)
        ; b1:4B97 ORA <<3,X
        ldy #3
        ora (rX),y
        ; b1:4B99 STA <<2,X
        ldy #2
        sta (rX),y
b1_loc_4B9B:
        ; b1:4B9B LDD <<1,Y ; trigger
        ldy #2
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        ; b1:4B9D CMPD p1_x ; player 1 further right than the trigger
        cmp a:p1_x
        bne L250_
        ldx z:rB
        cpx a:p1_x+1
L250_:
        ; b1:4BA1 BCC b1_loc_4BBA ; not passed yet: look at player 2
        bcs b1_loc_4BBA
        ; b1:4BA3 LDD <<8,X ; height of the enemy
        ldy #9
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b1:4BA5 CMPD p1_z ; player at the same height: no leap, state 4
        cmp a:p1_z
        bne L251_
        ldx z:rB
        cpx a:p1_z+1
L251_:
        ; b1:4BA9 BNE b1_loc_4BAF
        bne b1_loc_4BAF
b1_loc_4BAB:
        ; b1:4BAB LDA #$04 ; rare: only when player 1 is exactly as high as the entrance. State 4 = gets up, no leap
        lda #$04
        ; b1:4BAD BRA b1_loc_4BB6
        bra b1_loc_4BB6
b1_loc_4BAF:
        ; b1:4BAF LDA <<3,Y ; kind of leap from the entrance
        ldy #3
        lda (rY),y
        ; b1:4BB1 STA <$4E,X ; kind of leap, always 3
        ldy #78
        sta (rX),y
        ; b1:4BB4 LDA #$11 ; state $11
        lda #$11
b1_loc_4BB6:
        ; b1:4BB6 STA <$1B,X
        ldy #27
        sta (rX),y
        tax
b1_loc_4BB9:
        ; b1:4BB9 RTS  ; keep waiting
        php
        say
        pla
        eor #1
        pha
        say
        plp
        rts
b1_loc_4BBA:
        ; b1:4BBA CMPD p2_x
        cmp a:p2_x
        bne L252_
        ldx z:rB
        cpx a:p2_x+1
L252_:
        ; b1:4BBE BCC b1_loc_4BB9 ; player 2 has not passed either
        bcs b1_loc_4BB9
        ; b1:4BC0 LDD <<8,X
        ldy #9
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b1:4BC2 CMPD p1_z ; p2_z was meant (bug)
        cmp a:p1_z
        bne L253_
        ldx z:rB
        cpx a:p1_z+1
L253_:
        ; b1:4BC6 BNE b1_loc_4BAF
        bne b1_loc_4BAF
        ; b1:4BC8 BRA b1_loc_4BAB ; as at b1:4BAB
        bra b1_loc_4BAB
