; CODE1: translated from the arcade code b1:5061 - b1:50A4

; Enemy state $17: steps out of a broken wall, poses $20 and $21 in turn, 4 times 8 calls, then state 0. Enemies out of a door and the
; boss of mission 2 start with state $57 (b6 set): no poses, only the grace time without look-ahead.
enemy_state17_shake:
        ; b1:5061 LDY #state17_poses
        ldx #<(state17_poses)
        stx z:rY
        ldx #>(state17_poses)
        stx z:rY+1
        ; b1:5065 LDA <$1B,X
        ldy #27
        lda (rX),y
        ; b1:5068 BITA #$40 ; b6 of +$1B ends the state early
        bit #$40
        ; b1:506A BNE b1_loc_509A ; b6: through a door, nothing to climb over
        bne b1_loc_509A
        ; b1:506C TSTA
        tax
        ; b1:506D BMI b1_loc_507D ; started
        bmi b1_loc_507D
        ; b1:506F JSR far_state_begin ; first pose
        jsr state_begin
        ; b1:5072 LDA ,Y+
        lda (rY)
        inc z:rY
        bne L262_
        inc z:rY+1
L262_:
        ; b1:5074 ORA <<3,X
        ldy #3
        ora (rX),y
        ; b1:5076 STA <<2,X
        ldy #2
        sta (rX),y
        ; b1:5078 LDA #$08
        lda #$08
        ; b1:507A STA <$19,X
        ldy #25
        sta (rX),y
b1_loc_507D:
        ; b1:507D DEC <$19,X ; calls left in this pose
        ldy #25
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; b1:5080 BNE b1_loc_5099
        bne b1_loc_5099
        ; b1:5082 INC <$18,X
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; b1:5085 LDA <$18,X
        ldy #24
        lda (rX),y
        ; b1:5088 CMPA #$04 ; four poses shown
        cmp #$04
        rol a
        eor #1
        ror a
        ; b1:508A BCC b1_loc_509A
        bcc b1_loc_509A
        ; b1:508C ANDA #$01 ; $20, $21 in turn
        and #$01
        ; b1:508E LDA A,Y
        tay
        lda (rY),y
        ; b1:5090 ORA <<3,X
        ldy #3
        ora (rX),y
        ; b1:5092 STA <<2,X
        ldy #2
        sta (rX),y
        ; b1:5094 LDA #$08
        lda #$08
        ; b1:5096 STA <$19,X
        ldy #25
        sta (rX),y
        tax
b1_loc_5099:
        ; b1:5099 RTS
        rts
b1_loc_509A:
        ; b1:509A LDA #$00 ; state 0: starts to think
        lda #$00
        ; b1:509C STA <$1B,X
        ldy #27
        sta (rX),y
        ; b1:509F LDA #$10 ; +$53: the wall or door frame it came through must not count as an obstacle
        lda #$10
        ; b1:50A1 STA <$53,X
        ldy #83
        sta (rX),y
        tax
        ; b1:50A4 RTS
        rts
