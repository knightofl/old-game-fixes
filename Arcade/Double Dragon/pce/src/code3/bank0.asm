; CODE3: translated from the arcade code b0:4073 - b0:41B5

; Mode 1: move X and Y by angle +$0D and speed +$0E ($10 = 2 pixels per frame straight on, see angle_to_velocity). In: X = object.
; Angle: 0 = +Y (away from the viewer), $40 = +X (right), $80 = -Y, $C0 = -X.
move_angle_xy:
        ; b0:4073 PSHS U,Y,X,DP,B,A
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ldx z:rB
        phx
        ; b0:4075 LDB <<$0E,X ; B = speed, A = angle
        ldy #14
        lda (rX),y
        sta z:rB
        ; b0:4077 LDA <<$0D,X
        ldy #13
        lda (rX),y
        ; b0:4079 LBSR angle_to_velocity ; tmp0 = X speed, tmp2 = Y speed, signed 8.8
        jsr angle_to_velocity
        ; b0:407C LDA <<5,X ; X position + X speed, 24 bit
        ldy #5
        lda (rX),y
        ; b0:407E LDB <<$0A,X
        tax
        ldy #10
        lda (rX),y
        sta z:rB
        sax
        ; b0:4080 ADDD <tmp0 ; plus X speed
        tax
        clc
        lda z:rB
        adc z:tmp0+1
        sta z:rB
        txa
        adc z:tmp0
        ; b0:4082 STB <<$0A,X
        tax
        lda z:rB
        ldy #10
        sta (rX),y
        sax
        ; b0:4084 STA <<5,X
        ldy #5
        sta (rX),y
        ; b0:4086 LDA <<4,X ; carry into the high byte
        ldy #4
        lda (rX),y
        ; b0:4088 ADCA #$00 ; carry of the lower 16 bits
        adc #$00
        ; b0:408A STA <<4,X
        ldy #4
        sta (rX),y
        ; b0:408C LDA <tmp0 ; speed to the left: extend the sign
        lda z:tmp0
        ; b0:408E BPL b0_loc_4096 ; to the right: done
        bpl b0_loc_4096
        ; b0:4090 LDA <<4,X
        ldy #4
        lda (rX),y
        ; b0:4092 ADDA #$FF ; the high byte of a negative speed is $FF
        clc
        adc #$FF
        ; b0:4094 STA <<4,X
        ldy #4
        sta (rX),y
b0_loc_4096:
        ; b0:4096 LDB <<$0B,X ; the same for Y (depth)
        ldy #11
        lda (rX),y
        sta z:rB
        ; b0:4098 LDA <<7,X
        ldy #7
        lda (rX),y
        ; b0:409A ADDD <tmp2 ; plus Y speed
        tax
        clc
        lda z:rB
        adc z:tmp2+1
        sta z:rB
        txa
        adc z:tmp2
        ; b0:409C STB <<$0B,X
        tax
        lda z:rB
        ldy #11
        sta (rX),y
        sax
        ; b0:409E STA <<7,X
        ldy #7
        sta (rX),y
        ; b0:40A0 LDA <<6,X ; carry into the high byte
        ldy #6
        lda (rX),y
        ; b0:40A2 ADCA #$00
        adc #$00
        ; b0:40A4 STA <<6,X
        ldy #6
        sta (rX),y
        ; b0:40A6 LDA <tmp2 ; speed towards the viewer: extend the sign
        lda z:tmp2
        ; b0:40A8 BPL b0_loc_40B0 ; away from the viewer: done
        bpl b0_loc_40B0
        ; b0:40AA LDA <<6,X
        ldy #6
        lda (rX),y
        ; b0:40AC ADDA #$FF
        clc
        adc #$FF
        ; b0:40AE STA <<6,X
        ldy #6
        sta (rX),y
b0_loc_40B0:
        ; b0:40B0 PULS A,B,DP,X,Y,U,PC
        plx
        stx z:rB
        plx
        stx z:rX+1
        plx
        stx z:rX
        rts

; Angle and speed to two components. In: A = angle (256 per turn), B = speed. Out: tmp0 = sine part (X), tmp2 = cosine part (Y or Z), signed 8.8.
; There is no sine table: in every octant one component is $20 * speed, the other a linear ramp 0-$20 * speed. Speed 8 = 1 pixel per frame
; straight on; diagonals are longer by the factor 1.41, so walk_speed_tbl ($8C86) uses 12 instead of 16 for them.
angle_to_velocity:
        ; b0:4159 PSHS Y,X,B,A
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
        ; b0:415B LEAS <<-8,S ; work area: 0 octant, 1 position in the octant, 2 entry of octant_tbl, 3 X part, 4 Y part; 8 = angle, 9 = speed
        tay
        tsx
        txa
        sec
        sbc #8
        tax
        txs
        tya
        ; b0:415D LSRA  ; angle / 32 = octant 0-7
        lsr a
        ; b0:415E LSRA
        lsr a
        ; b0:415F LSRA
        lsr a
        ; b0:4160 LSRA
        lsr a
        ; b0:4161 LSRA
        lsr a
        ; b0:4162 STA ,S ; octant
        tsx
        sta a:$2101+0,x
        ; b0:4164 TFR A,B
        sta z:rB
        ; b0:4166 LDA <<8,S ; the angle again
        tsx
        lda a:$2101+8,x
        ; b0:4168 ANDA #$1F
        and #$1F
        ; b0:416A STA <<1,S ; position inside the octant, 0-31
        tsx
        sta a:$2101+1,x
        ; b0:416C LDX #octant_tbl ; b0 = which component is the ramp, b7 = ramp falls
        ldx #<(octant_tbl)
        stx z:rX
        ldx #>(octant_tbl)
        stx z:rX+1
        ; b0:416F LDB B,X
        ldy z:rB
        lda (rX),y
        sta z:rB
        ; b0:4171 STB <<2,S
        tsx
        lda z:rB
        sta a:$2101+2,x
        ; b0:4173 ANDB #$01
        lda z:rB
        and #$01
        sta z:rB
        ; b0:4175 ADDB #$03 ; stack slot of the ramp component: 3 = X, 4 = Y
        lda z:rB
        clc
        adc #$03
        sta z:rB
        ; b0:4177 LDA <<1,S
        tsx
        lda a:$2101+1,x
        ; b0:4179 TST <<2,S
        tsx
        tay
        lda a:$2101+2,x
        say
        ; b0:417B BPL b0_loc_4181 ; ramp rises with the angle
        bpl b0_loc_4181
        ; b0:417D COMA  ; odd octants count down: $20 - position
        eor #$FF
        ; b0:417E ANDA #$1F
        and #$1F
        ; b0:4180 INCA  ; $1F - position + 1
        inc a
b0_loc_4181:
        ; b0:4181 STA B,S ; store the ramp
        say
        tsx
        txa
        clc
        adc z:rB
        tax
        say
        sta a:$2101+0,x
        ; b0:4183 EORB #$07 ; the other slot (3 <-> 4) gets the constant $20
        lda z:rB
        eor #$07
        sta z:rB
        ; b0:4185 LDA #$20 ; $20 = full length
        lda #$20
        ; b0:4187 STA B,S
        say
        tsx
        txa
        clc
        adc z:rB
        tax
        say
        sta a:$2101+0,x
        ; b0:4189 LDA <<4,S ; Y part * speed
        tsx
        lda a:$2101+4,x
        ; b0:418B LDB <<9,S
        tsx
        ldy a:$2101+9,x
        sty z:rB
        ; b0:418D MUL
        jsr mul8
        ; b0:418E STD <tmp2 ; tmp2 = second component
        sta z:tmp2
        ldx z:rB
        stx z:tmp2+1
        ; b0:4190 LDA <<3,S ; X part * speed
        tsx
        lda a:$2101+3,x
        ; b0:4192 LDB <<9,S
        tsx
        ldy a:$2101+9,x
        sty z:rB
        ; b0:4194 MUL
        jsr mul8
        ; b0:4195 STD <tmp0 ; tmp0 = X component
        sta z:tmp0
        ldx z:rB
        stx z:tmp0+1
        ; b0:4197 LDA <<8,S ; b7 of the angle = left half
        tsx
        lda a:$2101+8,x
        ; b0:4199 BPL b0_loc_41A2 ; right half: positive
        bpl b0_loc_41A2
        ; b0:419B LDD #$0000 ; angle $80-$FF: X component negative
        stz z:rB
        lda #$00
        ; b0:419E SUBD <tmp0
        tax
        sec
        lda z:rB
        sbc z:tmp0+1
        sta z:rB
        txa
        sbc z:tmp0
        ; b0:41A0 STD <tmp0
        sta z:tmp0
        ldx z:rB
        stx z:tmp0+1
b0_loc_41A2:
        ; b0:41A2 LDA <<8,S ; $40-$BF = lower half
        tsx
        lda a:$2101+8,x
        ; b0:41A4 CMPA #$40
        cmp #$40
        ; b0:41A6 BCS b0_loc_41B3 ; $00-$3F: positive
        bcc b0_loc_41B3
        ; b0:41A8 CMPA #$C0
        cmp #$C0
        ; b0:41AA BCC b0_loc_41B3 ; $C0-$FF: positive
        bcs b0_loc_41B3
        ; b0:41AC LDD #$0000 ; angle $40-$BF: Y component negative
        stz z:rB
        lda #$00
        ; b0:41AF SUBD <tmp2
        tax
        sec
        lda z:rB
        sbc z:tmp2+1
        sta z:rB
        txa
        sbc z:tmp2
        ; b0:41B1 STD <tmp2
        sta z:tmp2
        ldx z:rB
        stx z:tmp2+1
b0_loc_41B3:
        ; b0:41B3 LEAS <<8,S
        tay
        tsx
        txa
        clc
        adc #8
        tax
        txs
        tya
        ; b0:41B5 PULS A,B,X,Y,PC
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
