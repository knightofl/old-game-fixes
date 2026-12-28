; CODE2: translated from the arcade code b1:50FD - b1:512A

; Step 1: 8 calls straight towards the viewer (-y) with speed $10 = 2 pixels per call, without collision.
walk_in_move:
        ; b1:50FD LDA <$1E,X
        ldy #30
        lda (rX),y
        ; b1:5100 BMI b1_loc_5114 ; started
        bmi b1_loc_5114
        ; b1:5102 ORA #$80
        ora #$80
        ; b1:5104 STA <$1E,X
        ldy #30
        sta (rX),y
        ; b1:5107 LDA #$80 ; direction $80 = down
        lda #$80
        ; b1:5109 STA <<$0D,X
        ldy #13
        sta (rX),y
        ; b1:510B LDA #$08 ; 8 calls
        lda #$08
        ; b1:510D STA <$1D,X
        ldy #29
        sta (rX),y
        ; b1:5110 LDA #$10 ; speed
        lda #$10
        ; b1:5112 STA <<$0E,X
        ldy #14
        sta (rX),y
b1_loc_5114:
        ; b1:5114 DEC <$1D,X
        ldy #29
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; b1:5117 BNE b1_loc_5121
        bne b1_loc_5121
        ; b1:5119 LDA #$00 ; state 0
        lda #$00
        ; b1:511B STA <$1B,X
        ldy #27
        sta (rX),y
        ; b1:511E CLR <$4B,X ; entry finished
        ldy #75
        tax
        cla
        sta (rX),y
        clc
        sax
b1_loc_5121:
        ; b1:5121 JSR far_object_move ; one step, face the target, walking pictures
        jsr far_object_move
        ; b1:5124 JSR far_enemy_face_target
        jsr far_enemy_face_target
        ; b1:5127 JSR far_walk_animate
        jsr far_walk_animate
        ; b1:512A RTS
        rts
