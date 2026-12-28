; CODE1: translated from the arcade code b5:5DA6 - b5:5DD8

; Item kind 2: roller at the end of the conveyor belt, poses 0-2 for ever. The timer is never cleared, so after the first 8 calls the picture
; changes in every call (2 frames); each time the timer wraps the roller stands still for 8 calls. See analysis/bugs/b5a.md.
; The kinds 3-7 of the table BC27 also point here, but $BBEC handles them elsewhere.
item_loop_anim:
        ; b5:5DA6 LDY #loop_anim_pose
        ldx #<(loop_anim_pose)
        stx z:rY
        ldx #>(loop_anim_pose)
        stx z:rY+1
        ; b5:5DAA LDA <$1B,X ; first call: timers to 0
        ldy #27
        lda (rX),y
        ; b5:5DAD BMI b5_loc_5DB2
        bmi b5_loc_5DB2
        ; b5:5DAF JSR far_state_begin
        jsr state_begin
b5_loc_5DB2:
        ; b5:5DB2 LDA <$18,X ; step
        ldy #24
        lda (rX),y
        ; b5:5DB5 LDA A,Y
        tay
        lda (rY),y
        ; b5:5DB7 STA <<2,X
        ldy #2
        sta (rX),y
        ; b5:5DB9 INC <$19,X ; free running, 0-255: no CLR when the picture changes
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; b5:5DBC LDA <$19,X ; meant as 8 calls per picture, but true for all values 8-255
        ldy #25
        lda (rX),y
        ; b5:5DBF CMPA #$08
        cmp #$08
        ; b5:5DC1 BCS b5_loc_5DD0
        bcc b5_loc_5DD0
        ; b5:5DC3 INC <$18,X
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; b5:5DC6 LDA <$18,X
        ldy #24
        lda (rX),y
        ; b5:5DC9 CMPA #$03 ; 3 pictures
        cmp #$03
        ; b5:5DCB BCS b5_loc_5DD0
        bcc b5_loc_5DD0
        ; b5:5DCD CLR <$18,X
        ldy #24
        cla
        sta (rX),y
b5_loc_5DD0:
        ; b5:5DD0 LDA <mission ; only in mission 1
        lda z:mission
        ; b5:5DD2 CMPA #$01
        cmp #$01
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:5DD4 BEQ b5_loc_5DD8
        beq b5_loc_5DD8
        ; b5:5DD6 CLR ,X ; not reached: the item leaves the keeping range (b5:6A1B) before the mission number changes
        tax
        cla
        sta (rX)
        clc
        sax
b5_loc_5DD8:
        ; b5:5DD8 RTS
        rts
