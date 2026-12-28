; CODE1: translated from the arcade code b3:7097 - b3:70F5

; Item +$2 (picture) for the state in +$31: 0 flies, 1 has hit the map, 2 has hit an object (set at b5:68CC)
bullet_animate:
        ; b3:7097 PSHS U,Y,X,DP,B,A
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ldx z:rB
        phx
        ; b3:7099 LDY #bullet_anim_tbl
        ldx #<(bullet_anim_tbl)
        stx z:rY
        ldx #>(bullet_anim_tbl)
        stx z:rY+1
        ; b3:709D LDA <$31,X ; state
        ldy #49
        lda (rX),y
        ; b3:70A0 ANDA #$03
        and #$03
        ; b3:70A2 LSLA  ; pointer table
        asl a
        ; b3:70A3 JSR [A,Y] ; X = item
        tax
        jsr JT_b3_70A3
        ; b3:70A5 PULS A,B,DP,X,Y,U,PC
        plx
        stx z:rB
        plx
        stx z:rY+1
        plx
        stx z:rY
        rts

; Flying: picture 0, b7 = mirrored for the right-hand angles
bullet_anim_fly:
        ; b3:70AD LDA #$00
        lda #$00
        ; b3:70AF LDB <<$0D,X
        tax
        ldy #13
        lda (rX),y
        sta z:rB
        sax
        ; b3:70B1 BMI b3_loc_70B5 ; angle $C0: to the left, as drawn
        bmi b3_loc_70B5
        ; b3:70B3 ORA #$80
        ora #$80
b3_loc_70B5:
        ; b3:70B5 STA <<2,X
        ldy #2
        sta (rX),y
        ; b3:70B7 RTS
        rts

; Has hit a wall: pictures 7 and 8, 4 frames each, then the item is freed
bullet_anim_wall:
        ; b3:70B8 LDA #$07
        lda #$07
        ; b3:70BA ADDA <$18,X ; picture step 0 or 1
        clc
        ldy #24
        adc (rX),y
        ; b3:70BD LDB <<$0D,X
        tax
        ldy #13
        lda (rX),y
        sta z:rB
        sax
        ; b3:70BF BPL b3_loc_70C3 ; to the right: picture as stored
        bpl b3_loc_70C3
        ; b3:70C1 ORA #$80 ; to the left: mirrored. Not in the logs, the boss always stood on the left when he shot
        ora #$80
b3_loc_70C3:
        ; b3:70C3 STA <<2,X
        ldy #2
        sta (rX),y
        ; b3:70C5 INC <$19,X ; frame counter
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; b3:70C8 LDA <$19,X
        ldy #25
        lda (rX),y
        ; b3:70CB CMPA #$04 ; 4 frames
        cmp #$04
        rol a
        eor #1
        ror a
        ; b3:70CD BCS b3_loc_70DE
        bcs b3_loc_70DE
        ; b3:70CF CLR <$19,X ; next picture
        ldy #25
        cla
        sta (rX),y
        clc
        ; b3:70D2 LDA <$18,X
        ldy #24
        lda (rX),y
        ; b3:70D5 EORA #$01 ; 0 -> 1 -> 0
        eor #$01
        ; b3:70D7 STA <$18,X
        ldy #24
        sta (rX),y
        tax
        ; b3:70DA BNE b3_loc_70DE ; second picture
        bne b3_loc_70DE
        ; b3:70DC CLR ,X ; back at step 0: both shown, record free
        cla
        sta (rX)
        clc
b3_loc_70DE:
        ; b3:70DE RTS
        rts

; Has hit a player or enemy: picture 2 for 4 frames, then the item is freed
bullet_anim_end:
        ; b3:70DF LDA #$02
        lda #$02
        ; b3:70E1 LDB <<$0D,X
        tax
        ldy #13
        lda (rX),y
        sta z:rB
        sax
        ; b3:70E3 BPL b3_loc_70E7 ; to the right: mirrored
        bpl b3_loc_70E7
        ; b3:70E5 ORA #$80
        ora #$80
b3_loc_70E7:
        ; b3:70E7 STA <<2,X
        ldy #2
        sta (rX),y
        ; b3:70E9 INC <$19,X ; frame counter
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; b3:70EC LDA <$19,X
        ldy #25
        lda (rX),y
        ; b3:70EF CMPA #$04 ; 4 frames
        cmp #$04
        rol a
        eor #1
        ror a
        ; b3:70F1 BCS b3_loc_70F5
        bcs b3_loc_70F5
        ; b3:70F3 CLR ,X ; record free
        cla
        sta (rX)
        clc
b3_loc_70F5:
        ; b3:70F5 RTS
        rts
