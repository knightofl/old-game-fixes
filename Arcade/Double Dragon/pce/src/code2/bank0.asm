; CODE2: translated from the arcade code b0:45D7 - b0:4E4A

; Distances between two objects. In: X = object, tmp0 (word) = other object. Out: tmp1 (word) = |dX|, tmp3 (word) = |dY|,
; tmp0 (byte) = signs: b0 = the other one is further left, b1 = nearer to the viewer (smaller Y). All registers kept.
object_delta_xy:
        ; b0:45D7 PSHS U,Y,X,DP,B,A
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ldx z:rB
        phx
        pha
        ; b0:45D9 LDY <tmp0
        ldx z:tmp0+1
        stx z:rY
        ldx z:tmp0
        stx z:rY+1
        ; b0:45DC CLR <tmp0 ; the byte becomes the result
        stz z:tmp0
        ; b0:45DE LDD <<6,Y ; other Y - own Y
        ldy #7
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        ; b0:45E0 SUBD <<6,X
        tax
        sec
        lda z:rB
        ldy #7
        sbc (rX),y
        sta z:rB
        txa
        dey
        sbc (rX),y
        ; b0:45E2 STD <tmp3
        sta z:tmp3
        ldx z:rB
        stx z:tmp3+1
        tax
        ; b0:45E4 BPL b0_loc_45F3 ; the other one is further away or at the same depth
        bpl b0_loc_45F3
        ; b0:45E6 LDA <tmp0 ; negative: note it and make it positive
        lda z:tmp0
        ; b0:45E8 ORA #$02
        ora #$02
        ; b0:45EA STA <tmp0
        sta z:tmp0
        ; b0:45EC LDD #$0000
        stz z:rB
        lda #$00
        ; b0:45EF SUBD <tmp3
        tax
        sec
        lda z:rB
        sbc z:tmp3+1
        sta z:rB
        txa
        sbc z:tmp3
        ; b0:45F1 STD <tmp3 ; distance
        sta z:tmp3
        ldx z:rB
        stx z:tmp3+1
b0_loc_45F3:
        ; b0:45F3 LDD <<4,Y ; other X - own X
        ldy #5
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        ; b0:45F5 SUBD <<4,X
        tax
        sec
        lda z:rB
        ldy #5
        sbc (rX),y
        sta z:rB
        txa
        dey
        sbc (rX),y
        ; b0:45F7 STD <tmp1
        sta z:tmp1
        ldx z:rB
        stx z:tmp1+1
        tax
        ; b0:45F9 BPL b0_loc_4608 ; the other one is to the right or level
        bpl b0_loc_4608
        ; b0:45FB LDA <tmp0 ; negative: note it and make it positive
        lda z:tmp0
        ; b0:45FD ORA #$01
        ora #$01
        ; b0:45FF STA <tmp0
        sta z:tmp0
        ; b0:4601 LDD #$0000
        stz z:rB
        lda #$00
        ; b0:4604 SUBD <tmp1
        tax
        sec
        lda z:rB
        sbc z:tmp1+1
        sta z:rB
        txa
        sbc z:tmp1
        ; b0:4606 STD <tmp1 ; distance
        sta z:tmp1
        ldx z:rB
        stx z:tmp1+1
b0_loc_4608:
        ; b0:4608 PULS A,B,DP,X,Y,U,PC
        pla
        plx
        stx z:rB
        plx
        stx z:rY+1
        plx
        stx z:rY
        rol a
        eor #1
        ror a
        rts

; Direction to another object in 8 steps. In: X = object, tmp0 (word) = other object. Out: A = $20 * step: 0 = away (+Y), $40 = right, $80 = to the viewer,
; $C0 = left; tmp1, tmp3 = distances. Other registers kept.
object_direction8:
        ; b0:46E0 PSHS Y,X,B
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ldx z:rB
        phx
        ; b0:46E2 LEAS <<-5,S
        phx
        phx
        phx
        phx
        phx
        ; b0:46E4 JSR object_delta_xy ; tmp1 = |dX|, tmp3 = |dY|, tmp0 = signs
        jsr object_delta_xy
        ; b0:46E7 LDA <tmp0
        lda z:tmp0
        ; b0:46E9 TFR A,B
        sta z:rB
        ; b0:46EB LSLA
        asl a
        ; b0:46EC LSLA
        asl a
        ; b0:46ED LSLA
        asl a
        ; b0:46EE ANDA #$08 ; b3 = the other one is to the left
        and #$08
        ; b0:46F0 STA <tmp0
        sta z:tmp0
        ; b0:46F2 LSLB  ; b1 of the signs to b2
        asl z:rB
        ; b0:46F3 ANDB #$04 ; b2 = it is nearer to the viewer
        lda z:rB
        and #$04
        sta z:rB
        ; b0:46F5 ORB <tmp0
        lda z:rB
        ora z:tmp0
        sta z:rB
        ; b0:46F7 STB <tmp0 ; index so far: signs in b3-2
        ldx z:rB
        stx z:tmp0
        ; b0:46F9 LDD <tmp1
        ldx z:tmp1+1
        stx z:rB
        lda z:tmp1
        ; b0:46FB CMPD <tmp3 ; b0-1: 0 mostly Y, 1 and 3 diagonal, 2 mostly X
        cmp z:tmp3
        bne L18_
        ldx z:rB
        cpx z:tmp3+1
L18_:
        ; b0:46FE BCS b0_loc_470F ; |dY| is larger
        bcc b0_loc_470F
        ; b0:4700 INC <tmp0 ; |dX| is the larger one or equal: class 2
        inc z:tmp0
        ; b0:4702 INC <tmp0
        inc z:tmp0
        ; b0:4704 LSRA  ; |dX| / 2
        lsr a
        ; b0:4705 RORB
        ror z:rB
        ; b0:4706 CMPD <tmp3 ; diagonal when the smaller distance is more than half of the larger one
        cmp z:tmp3
        bne L19_
        ldx z:rB
        cpx z:tmp3+1
L19_:
        ; b0:4709 BCC b0_loc_471A ; |dY| is at most half: straight
        bcs b0_loc_471A
        ; b0:470B INC <tmp0 ; class 3
        inc z:tmp0
        ; b0:470D BRA b0_loc_471A
        bra b0_loc_471A
b0_loc_470F:
        ; b0:470F LDD <tmp3 ; |dY| is larger
        ldx z:tmp3+1
        stx z:rB
        lda z:tmp3
        ; b0:4711 LSRA  ; |dY| / 2
        lsr a
        ; b0:4712 RORB
        ror z:rB
        ; b0:4713 CMPD <tmp1 ; at most half of it to the side: straight
        cmp z:tmp1
        bne L20_
        ldx z:rB
        cpx z:tmp1+1
L20_:
        ; b0:4716 BCC b0_loc_471A ; |dX| is at most half: straight
        bcs b0_loc_471A
        ; b0:4718 INC <tmp0 ; class 1: diagonal
        inc z:tmp0
b0_loc_471A:
        ; b0:471A LDY #direction8_tbl ; signs and class to direction
        ldx #<(direction8_tbl)
        stx z:rY
        ldx #>(direction8_tbl)
        stx z:rY+1
        ; b0:471E LDB <tmp0
        ldx z:tmp0
        stx z:rB
        ; b0:4720 LDA B,Y ; A = direction
        ldy z:rB
        lda (rY),y
        ; b0:4722 LEAS <<5,S
        plx
        plx
        plx
        plx
        plx
        ; b0:4724 PULS B,X,Y,PC
        plx
        stx z:rB
        plx
        stx z:rY+1
        plx
        stx z:rY
        rol a
        eor #1
        ror a
        rts

; Start song 1 once when cam_x reaches $1960, on the way to the last boss.
mission3_music:
        ; b0:4E33 LDA mission3_music_done
        lda a:mission3_music_done
        ; b0:4E36 BMI b0_loc_4E4A ; b7 = started already
        bmi b0_loc_4E4A
        ; b0:4E38 LDD <cam_x
        ldx z:cam_x+1
        stx z:rB
        lda z:cam_x
        ; b0:4E3A CMPD #$1960
        cmp #$19
        bne L30_
        ldx z:rB
        cpx #$60
L30_:
        rol a
        eor #1
        ror a
        ; b0:4E3E BCS b0_loc_4E4A ; not there yet
        bcs b0_loc_4E4A
        ; b0:4E40 LDA #$01 ; song 1
        lda #$01
        ; b0:4E42 JSR sound_play
        jsr sound_play
        ; b0:4E45 LDA #$80 ; done flag
        lda #$80
        ; b0:4E47 STA mission3_music_done
        sta a:mission3_music_done
b0_loc_4E4A:
        ; b0:4E4A RTS
        rts
