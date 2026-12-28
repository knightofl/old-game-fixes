; CODE1: translated from the arcade code 9F50 - 9FFC

loc_9F50:
        ; 9F50 RTS
        rol a
        eor #1
        ror a
        rts

; Number of the fighter pair for the pose tables. In: X = the object that shows both, partner at +$2D. Out: B = 0-5, Y = partner.
; In state 6 and 8 X is the holder, in state $0A X is the held object
hold_pairing:
        ; 9F5B CLRB
        stz z:rB
        ; 9F5C LDY <$2D,X ; partner
        ldy #45
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; 9F60 LDA <<1,X ; type of X
        ldy #1
        lda (rX),y
        ; 9F62 CMPA #$02 ; X is an enemy
        cmp #$02
        ; 9F64 BCC loc_9F7A
        bcs loc_9F7A
        ; 9F66 LDA <<1,Y ; 0 = X and the partner are players
        ldy #1
        lda (rY),y
        ; 9F68 CMPA #$02
        cmp #$02
        ; 9F6A BCS loc_9F81
        bcc loc_9F81
        ; 9F6C INCB
        inc z:rB
        ; 9F6D CMPA #$03 ; 1 = X player, partner type 3
        cmp #$03
        ; 9F6F BEQ loc_9F81
        beq loc_9F81
        ; 9F71 INCB
        inc z:rB
        ; 9F72 CMPA #$02 ; 2 = X player, partner any other type
        cmp #$02
        ; 9F74 BNE loc_9F81
        bne loc_9F81
        ; 9F76 LDB #$05 ; 5 = X player, partner type 2; rare: the player must walk into that enemy while it is dazed
        ldx #$05
        stx z:rB
        ; 9F78 BRA loc_9F81
        bra loc_9F81
loc_9F7A:
        ; 9F7A LDB #$03 ; 3 = X is type 3
        ldx #$03
        stx z:rB
        ; 9F7C CMPA #$03
        cmp #$03
        ; 9F7E BEQ loc_9F81
        beq loc_9F81
        ; 9F80 INCB  ; 4 = X is any other enemy
        inc z:rB
loc_9F81:
        ; 9F81 RTS
        rts

; Grapple step 0: two poses of 8 calls, then step 1. In: X held object.
grapple_start:
        ; 9F82 JSR hold_pairing ; B = pairing
        jsr hold_pairing
        ; 9F85 LDY #held_grabbed_pose_tbl
        ldx #<(held_grabbed_pose_tbl)
        stx z:rY
        ldx #>(held_grabbed_pose_tbl)
        stx z:rY+1
        ; 9F89 LSLB  ; 2 poses per pairing
        asl z:rB
        ; 9F8A LEAY B,Y
        php
        lda z:rB
        clx
        tay
        bpl L762_
        dex
L762_:
        clc
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        plp
        ; 9F8C LDA <$2F,X ; step, b7 = initialised
        ldy #47
        lda (rX),y
        ; 9F8F BMI loc_9FA1
        bmi loc_9FA1
        ; 9F91 ORA #$80
        ora #$80
        ; 9F93 STA <$2F,X
        ldy #47
        sta (rX),y
        ; 9F96 LDA ,Y+ ; first pose
        lda (rY)
        inc z:rY
        bne L763_
        inc z:rY+1
L763_:
        ; 9F98 ORA <<3,X
        ldy #3
        ora (rX),y
        ; 9F9A STA <<2,X
        ldy #2
        sta (rX),y
        ; 9F9C LDA #$08 ; 8 calls
        lda #$08
        ; 9F9E STA <$19,X
        ldy #25
        sta (rX),y
loc_9FA1:
        ; 9FA1 DEC <$19,X ; calls left in this pose
        ldy #25
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; 9FA4 BNE loc_9FDA
        beq *+5
        jmp loc_9FDA
        ; 9FA6 INC <$18,X ; next pose
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; 9FA9 LDA <$18,X
        ldy #24
        lda (rX),y
        ; 9FAC CMPA #$02 ; two poses
        cmp #$02
        rol a
        eor #1
        ror a
        ; 9FAE BCC loc_9FBD
        bcc loc_9FBD
        ; 9FB0 LDB A,Y ; second pose
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; 9FB2 ORB <<3,X
        tax
        lda z:rB
        ldy #3
        ora (rX),y
        sta z:rB
        sax
        ; 9FB4 STB <<2,X
        tax
        lda z:rB
        ldy #2
        sta (rX),y
        sax
        ; 9FB6 LDB #$08
        ldx #$08
        stx z:rB
        ; 9FB8 STB <$19,X
        tax
        lda z:rB
        ldy #25
        sta (rX),y
        sax
        ; 9FBB BRA loc_9FDA
        bra loc_9FDA
loc_9FBD:
        ; 9FBD LDA #$01 ; step 1 = struggle
        lda #$01
        ; 9FBF STA <$2F,X
        ldy #47
        sta (rX),y
        ; 9FC2 CLR <$19,X ; timer and pose index for the next step
        ldy #25
        cla
        sta (rX),y
        ; 9FC5 CLR <$18,X
        ldy #24
        cla
        sta (rX),y
        ; 9FC8 LDY <$2D,X ; holder
        ldy #45
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; 9FCC LDA <<1,Y ; the holder is a player: link it back to X
        ldy #1
        lda (rY),y
        ; 9FCE CMPA #$02
        cmp #$02
        rol a
        eor #1
        ror a
        ; 9FD0 BCC loc_9FDA
        bcc loc_9FDA
        ; 9FD2 LDA #$FF ; +$2F of the holder = $FF
        lda #$FF
        ; 9FD4 STA <$2F,Y
        ldy #47
        sta (rY),y
        ; 9FD7 STX <$2D,Y
        tax
        lda z:rX+1
        ldy #45
        sta (rY),y
        lda z:rX
        iny
        sta (rY),y
        txa
loc_9FDA:
        ; 9FDA RTS
        rts

; Grapple step 1, continues to $A0FD: a held player breaks free with button 2 (step 2) or kicks forward with button 1 (step 3);
; a held enemy decides at $A047, only type 3 can do both. In: X held object.
grapple_control:
        ; 9FDB PSHS U
        ; 9FDD LDA <<1,X ; type below 2 = player
        ldy #1
        lda (rX),y
        ; 9FDF CMPA #$02
        cmp #$02
        rol a
        eor #1
        ror a
        ; 9FE1 LBCC loc_A047 ; enemy
        bcs *+5
        jmp loc_A047
        ; 9FE5 LDA <$43,X ; buttons held down
        ldy #67
        lda (rX),y
        ; 9FE8 ANDA #$20 ; button 2
        and #$20
        ; 9FEA BEQ loc_A016
        beq loc_A016
        ; 9FEC LDA #$02 ; step 2 = break free
        lda #$02
        ; 9FEE STA <$2F,X
        ldy #47
        sta (rX),y
        ; 9FF1 CLR <$18,X ; pose index
        ldy #24
        cla
        sta (rX),y
        ; 9FF4 LDA #$05
        lda #$05
        ; 9FF6 STA <$1A,X ; +$1A = 5, never read
        ldy #26
        sta (rX),y
        ; 9FF9 JSR hold_pairing ; B = pairing
        jsr hold_pairing
        ; 9FFC LDY #held_break_free_pose_tbl
        ldx #<(held_break_free_pose_tbl)
        stx z:rY
        ldx #>(held_break_free_pose_tbl)
        stx z:rY+1
