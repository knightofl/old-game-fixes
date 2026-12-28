compact_enemy_slots:
        ; 9B60 LDX #spr31A0_on
        ldx #<(spr31A0_on-80)
        stx rRX
        ldx #>(spr31A0_on-80)
        stx rRX+1
        ; 9B63 LEAU <$40,X
        tax
        clc
        lda rRX
        adc #<(64)
        sta rRU
        lda rRX+1
        adc #>(64)
        sta rRU+1
        txa
        ; 9B66 LDA #$02
        lda #<($02)
        ; 9B68 STA <tmp_50
        sta tmp_50
loc_9B6A:
        ; 9B6A LDA ,X
        ldy #80
        lda (rRX),y
        ; 9B6C BNE loc_9B8E
        bne loc_9B8E
loc_9B6E:
        ; 9B6E LDA ,U
        ldy #80
        lda (rRU),y
        ; 9B70 BNE loc_9B7B
        bne loc_9B7B
        ; 9B72 LEAU <$40,U
        tax
        clc
        lda rRU
        adc #64
        sta rRU
        bcc L216_
        inc rRU+1
L216_:
        txa
        ; 9B75 DEC <tmp_50
        dec tmp_50
        ; 9B77 BNE loc_9B6E
        bne loc_9B6E
        ; 9B79 BRA loc_9B98
        bra loc_9B98
loc_9B7B:
        ; 9B7B LDA #$20
        lda #<($20)
        ; 9B7D STA <tmp_51
        sta tmp_51
loc_9B7F:
        ; 9B7F LDD ,U++
        ldy #81
        lda (rRU),y
        sta rB
        dey
        lda (rRU),y
        tax
        clc
        lda rRU
        adc #2
        sta rRU
        bcc L217_
        inc rRU+1
L217_:
        txa
        ; 9B81 STD ,X++
        ldy #80
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        tax
        clc
        lda rRX
        adc #2
        sta rRX
        bcc L218_
        inc rRX+1
L218_:
        txa
        ; 9B83 DEC <tmp_51
        dec tmp_51
        ; 9B85 BNE loc_9B7F
        bne loc_9B7F
        ; 9B87 CLR <-$20,U
        ldy #48
        cla
        sta (rRU),y
        ; 9B8A CLR ,U
        ldy #80
        cla
        sta (rRU),y
        ; 9B8C BRA loc_9B94
        bra loc_9B94
loc_9B8E:
        ; 9B8E LEAU <$40,U
        tax
        clc
        lda rRU
        adc #64
        sta rRU
        bcc L219_
        inc rRU+1
L219_:
        txa
        ; 9B91 LEAX <$40,X
        tax
        clc
        lda rRX
        adc #64
        sta rRX
        bcc L220_
        inc rRX+1
L220_:
        txa
loc_9B94:
        ; 9B94 DEC <tmp_50
        dec tmp_50
        ; 9B96 BNE loc_9B6A
        jne loc_9B6A
loc_9B98:
        ; 9B98 RTS 
        rts
init_boss:
        ; 9B99 LDA #$01
        lda #<($01)
        ; 9B9B STA <boss_round
        sta boss_round
        ; 9B9D JSR compact_enemy_slots
        jsr compact_enemy_slots
        ; 9BA0 LDX #boss_body_ix
        ldx #<(boss_body_ix-80)
        stx rRX
        ldx #>(boss_body_ix-80)
        stx rRX+1
        ; 9BA3 LDU #$0000
        ldx #<($0000-80)
        stx rRU
        ldx #>($0000-80)
        stx rRU+1
        ; 9BA6 LDB #$60
        ldx #<($60)
        stx rB
loc_9BA8:
        ; 9BA8 STU ,X++
        ldy #81
        clc
        lda rRU
        adc #80
        sta (rRX),y
        dey
        lda rRU+1
        adc #0
        sta (rRX),y
        tax
        clc
        lda rRX
        adc #2
        sta rRX
        bcc L221_
        inc rRX+1
L221_:
        txa
        ; 9BAA DECB 
        dec rB
        ; 9BAB BNE loc_9BA8
        bne loc_9BA8
        ; 9BAD LDX #boss_body_ix
        ldx #<(boss_body_ix-80)
        stx rRX
        ldx #>(boss_body_ix-80)
        stx rRX+1
        ; 9BB0 LDA <stage_in_loop
        lda stage_in_loop
        ; 9BB2 ADDA #$0A
        clc
        adc #<($0A)
        ; 9BB4 STA <<4,X
        ldy #84
        sta (rRX),y
        ; 9BB6 STA <<3,X
        ldy #83
        sta (rRX),y
        ; 9BB8 CLRA 
        cla
        ; 9BB9 STA <<-3,X
        ldy #77
        sta (rRX),y
        ; 9BBB JSR set_anim_from_state
        jsr set_anim_from_state
        ; 9BBE INC <<-$10,X
        ldy #64
        lda (rRX),y
        inc a
        sta (rRX),y
        ; 9BC0 INC <$10,X
        ldy #96
        lda (rRX),y
        inc a
        sta (rRX),y
        ; 9BC3 INC <$30,X
        ldy #128
        lda (rRX),y
        inc a
        sta (rRX),y
        ; 9BC6 INC <$50,X
        ldy #160
        lda (rRX),y
        inc a
        sta (rRX),y
        ; 9BC9 LDA #$00
        lda #<($00)
        ; 9BCB STA <<2,X
        ldy #82
        sta (rRX),y
        ; 9BCD CLRA 
        cla
        ; 9BCE STA <<-$0F,X
        ldy #65
        sta (rRX),y
        ; 9BD0 STA <<8,X
        ldy #88
        sta (rRX),y
        ; 9BD2 STA <<-2,X
        ldy #78
        sta (rRX),y
        ; 9BD4 STA ,X
        ldy #80
        sta (rRX),y
        ; 9BD6 LDA #$01
        lda #<($01)
        ; 9BD8 STA <<$0F,X
        ldy #95
        sta (rRX),y
        ; 9BDA LDD #$80C0
        ldx #<($80C0)
        stx rB
        lda #>($80C0)
        ; 9BDD STA <<-$0C,X
        ldy #68
        sta (rRX),y
        ; 9BDF STB <<-$0A,X
        ldy #70
        lda rB
        sta (rRX),y
        ; 9BE1 LDD #$E0B0
        ldx #<($E0B0)
        stx rB
        lda #>($E0B0)
        ; 9BE4 STD <<6,X
        ldy #86
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 9BE6 JSR place_boss_sprites
        jsr place_boss_sprites
        ; 9BE9 RTS 
        rts
place_boss_sprites:
        ; 9BEA LDU #boss_body_ix
        ldx #<(boss_body_ix-80)
        stx rRU
        ldx #>(boss_body_ix-80)
        stx rRU+1
        ; 9BED LDA <<-$0C,U
        ldy #68
        lda (rRU),y
        ; 9BEF STA <$14,U
        ldy #100
        sta (rRU),y
        ; 9BF2 ADDA #$10
        clc
        adc #<($10)
        ; 9BF4 STA <$34,U
        ldy #132
        sta (rRU),y
        ; 9BF7 STA <$54,U
        ldy #164
        sta (rRU),y
        ; 9BFA LDA <<-$0A,U
        ldy #70
        lda (rRU),y
        ; 9BFC STA <$36,U
        ldy #134
        sta (rRU),y
        ; 9BFF ADDA #$10
        clc
        adc #<($10)
        ; 9C01 STA <$16,U
        ldy #102
        sta (rRU),y
        ; 9C04 STA <$56,U
        ldy #166
        sta (rRU),y
        ; 9C07 LDB <<-$0C,U
        ldy #68
        lda (rRU),y
        sta rB
        ; 9C09 LDA <$32,U
        ldy #130
        lda (rRU),y
        ; 9C0C BEQ loc_9C11
        beq loc_9C11
        ; 9C0E LEAU <$40,U
        tax
        clc
        lda rRU
        adc #64
        sta rRU
        bcc L222_
        inc rRU+1
L222_:
        txa
loc_9C11:
        ; 9C11 LDA <<-3,U
        ldy #77
        lda (rRU),y
        ; 9C13 BEQ loc_9C19
        beq loc_9C19
        ; 9C15 SUBB #$10
        lda rB
        sec
        sbc #<($10)
        sta rB
        ; 9C17 BRA loc_9C1B
        bra loc_9C1B
loc_9C19:
        ; 9C19 ADDB #$20
        lda rB
        clc
        adc #<($20)
        sta rB
loc_9C1B:
        ; 9C1B STB boss_limb_x
        ldx rB
        stx boss_limb_x
        ; 9C1E LDA <<-$0A,U
        ldy #70
        lda (rRU),y
        ; 9C20 ADDA #$08
        clc
        adc #<($08)
        ; 9C22 STA boss_limb_y
        sta boss_limb_y
        ; 9C25 RTS 
        rts
update_orbit_object:
        ; 9C26 LDA pl_x
        lda pl_x
        ; 9C29 LDB pl_y
        ldx pl_y
        stx rB
        ; 9C2C ADDB #$0A
        tax
        lda rB
        clc
        adc #<($0A)
        sta rB
        sax
        ; 9C2E STD <tmp_50
        sta tmp_50
        ldx rB
        stx tmp_50+1
        ; 9C30 LDA #$20
        lda #<($20)
        ; 9C32 STA <tmp_52
        sta tmp_52
        ; 9C34 LDA <<$0C,X
        ldy #92
        lda (rRX),y
        ; 9C36 ADDA <<$0E,X
        ldy #94
        clc
        adc (rRX),y
        ; 9C38 STA <<$0C,X
        ldy #92
        sta (rRX),y
        ; 9C3A CMPA #$40
        cmp #<($40)
        ; 9C3C BCS loc_9C53
        bcc loc_9C53
        ; 9C3E BMI loc_9C44
        bmi loc_9C44
        ; 9C40 LDA #$3F
        lda #<($3F)
        ; 9C42 BRA loc_9C45
        bra loc_9C45
loc_9C44:
        ; 9C44 CLRA 
        cla
loc_9C45:
        ; 9C45 STA <<$0C,X
        ldy #92
        sta (rRX),y
        ; 9C47 NEG <<$0E,X
        ldy #94
        lda #0
        sec
        sbc (rRX),y
        sta (rRX),y
        ; 9C49 INC <<$0D,X
        ldy #93
        lda (rRX),y
        inc a
        sta (rRX),y
        ; 9C4B LDA <<$0D,X
        ldy #93
        lda (rRX),y
        ; 9C4D CMPA #$04
        cmp #<($04)
        ; 9C4F BNE loc_9C53
        bne loc_9C53
        ; 9C51 CLR <<$0D,X
        ldy #93
        cla
        sta (rRX),y
loc_9C53:
        ; 9C53 LDA <<$0D,X
        ldy #93
        lda (rRX),y
        ; 9C55 LDU #orbit_quadrant_tbl
        ldx #<(orbit_quadrant_tbl-80)
        stx rRU
        ldx #>(orbit_quadrant_tbl-80)
        stx rRU+1
        ; 9C58 LSLA 
        asl a
        ; 9C59 JSR [A,U]
        clc
        adc #80
        tay
        lda (rRU),y
        sta rJ+1
        iny
        lda (rRU),y
        sta rJ
        jsr rcall_J
        ; 9C5B LDA <frame_count_lo
        lda frame_count_lo
        ; 9C5D BITA #$01
        bit #<($01)
        ; 9C5F BNE loc_9C61
        bne loc_9C61
loc_9C61:
        ; 9C61 RTS 
        rts
orbit_quadrant_0:
        ; 9C62 LDA <<$0C,X
        ldy #92
        lda (rRX),y
        ; 9C64 LDU #sine_tbl
        ldx #<(sine_tbl-80)
        stx rRU
        ldx #>(sine_tbl-80)
        stx rRU+1
        ; 9C67 LDA A,U
        tax
        clc
        adc #80
        tay
        txa
        lda (rRU),y
        ; 9C69 LDB <tmp_52
        ldx tmp_52
        stx rB
        ; 9C6B MUL 
        jsr mul8
        ; 9C6C ADDA <tmp_50
        clc
        adc tmp_50
        ; 9C6E STA <<-$0C,X
        ldy #68
        sta (rRX),y
        ; 9C70 LDA #$3F
        lda #<($3F)
        ; 9C72 SUBA <<$0C,X
        ldy #92
        sec
        sbc (rRX),y
        ; 9C74 LDA A,U
        tax
        clc
        adc #80
        tay
        txa
        lda (rRU),y
        ; 9C76 LDB <tmp_52
        ldx tmp_52
        stx rB
        ; 9C78 MUL 
        jsr mul8
        ; 9C79 ADDA <tmp_51
        clc
        adc tmp_51
        ; 9C7B STA <<-$0A,X
        ldy #70
        sta (rRX),y
        ; 9C7D RTS 
        rts
orbit_quadrant_1:
        ; 9C7E LDA <<$0C,X
        ldy #92
        lda (rRX),y
        ; 9C80 LDU #sine_tbl
        ldx #<(sine_tbl-80)
        stx rRU
        ldx #>(sine_tbl-80)
        stx rRU+1
        ; 9C83 LDA A,U
        tax
        clc
        adc #80
        tay
        txa
        lda (rRU),y
        ; 9C85 LDB <tmp_52
        ldx tmp_52
        stx rB
        ; 9C87 MUL 
        jsr mul8
        ; 9C88 ADDA <tmp_50
        clc
        adc tmp_50
        ; 9C8A STA <<-$0C,X
        ldy #68
        sta (rRX),y
        ; 9C8C LDA #$3F
        lda #<($3F)
        ; 9C8E SUBA <<$0C,X
        ldy #92
        sec
        sbc (rRX),y
        ; 9C90 LDA A,U
        tax
        clc
        adc #80
        tay
        txa
        lda (rRU),y
        ; 9C92 LDB <tmp_52
        ldx tmp_52
        stx rB
        ; 9C94 MUL 
        jsr mul8
        ; 9C95 NEGA 
        eor #$FF
        inc a
        ; 9C96 ADDA <tmp_51
        clc
        adc tmp_51
        ; 9C98 STA <<-$0A,X
        ldy #70
        sta (rRX),y
        ; 9C9A RTS 
        rts
orbit_quadrant_2:
        ; 9C9B LDA <<$0C,X
        ldy #92
        lda (rRX),y
        ; 9C9D LDU #sine_tbl
        ldx #<(sine_tbl-80)
        stx rRU
        ldx #>(sine_tbl-80)
        stx rRU+1
        ; 9CA0 LDA A,U
        tax
        clc
        adc #80
        tay
        txa
        lda (rRU),y
        ; 9CA2 LDB <tmp_52
        ldx tmp_52
        stx rB
        ; 9CA4 MUL 
        jsr mul8
        ; 9CA5 NEGA 
        eor #$FF
        inc a
        ; 9CA6 ADDA <tmp_50
        clc
        adc tmp_50
        ; 9CA8 STA <<-$0C,X
        ldy #68
        sta (rRX),y
        ; 9CAA LDA #$3F
        lda #<($3F)
        ; 9CAC SUBA <<$0C,X
        ldy #92
        sec
        sbc (rRX),y
        ; 9CAE LDA A,U
        tax
        clc
        adc #80
        tay
        txa
        lda (rRU),y
        ; 9CB0 LDB <tmp_52
        ldx tmp_52
        stx rB
        ; 9CB2 MUL 
        jsr mul8
        ; 9CB3 NEGA 
        eor #$FF
        inc a
        ; 9CB4 ADDA <tmp_51
        clc
        adc tmp_51
        ; 9CB6 STA <<-$0A,X
        ldy #70
        sta (rRX),y
        ; 9CB8 RTS 
        rts
orbit_quadrant_3:
        ; 9CB9 LDA <<$0C,X
        ldy #92
        lda (rRX),y
        ; 9CBB LDU #sine_tbl
        ldx #<(sine_tbl-80)
        stx rRU
        ldx #>(sine_tbl-80)
        stx rRU+1
        ; 9CBE LDA A,U
        tax
        clc
        adc #80
        tay
        txa
        lda (rRU),y
        ; 9CC0 LDB <tmp_52
        ldx tmp_52
        stx rB
        ; 9CC2 MUL 
        jsr mul8
        ; 9CC3 NEGA 
        eor #$FF
        inc a
        ; 9CC4 ADDA <tmp_50
        clc
        adc tmp_50
        ; 9CC6 STA <<-$0C,X
        ldy #68
        sta (rRX),y
        ; 9CC8 LDA #$3F
        lda #<($3F)
        ; 9CCA SUBA <<$0C,X
        ldy #92
        sec
        sbc (rRX),y
        ; 9CCC LDA A,U
        tax
        clc
        adc #80
        tay
        txa
        lda (rRU),y
        ; 9CCE LDB <tmp_52
        ldx tmp_52
        stx rB
        ; 9CD0 MUL 
        jsr mul8
        ; 9CD1 ADDA <tmp_51
        clc
        adc tmp_51
        ; 9CD3 STA <<-$0A,X
        ldy #70
        sta (rRX),y
        ; 9CD5 RTS 
        rts
update_wave_flight:
        ; 9CD6 LDD <<2,X
        ldy #83
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 9CD8 ADDD <<5,X
        ldy #86
        tax
        clc
        lda rB
        adc (rRX),y
        sta rB
        txa
        dey
        adc (rRX),y
        ; 9CDA STD <<2,X
        ldy #82
        sta (rRX),y
        iny
        tax
        lda rB
        sta (rRX),y
        sax
        ; 9CDC CMPA #$40
        cmp #<($40)
        ; 9CDE BCS loc_9CFC
        bcc loc_9CFC
        ; 9CE0 BMI loc_9CE7
        bmi loc_9CE7
        ; 9CE2 LDD #$3F00
        stz rB
        lda #>($3F00)
        ; 9CE5 BRA loc_9CEA
        bra loc_9CEA
loc_9CE7:
        ; 9CE7 LDD #$0000
        stz rB
        lda #>($0000)
loc_9CEA:
        ; 9CEA STD <<2,X
        ldy #82
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 9CEC LDD <<5,X
        ldy #86
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 9CEE COMA 
        eor #$FF
        ; 9CEF COMB 
        tax
        lda rB
        eor #$FF
        sta rB
        sax
        ; 9CF0 ADDD #$0001
        tax
        clc
        lda rB
        adc #<($0001)
        sta rB
        txa
        adc #>($0001)
        ; 9CF3 STD <<5,X
        ldy #85
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 9CF5 LDA <<7,X
        ldy #87
        lda (rRX),y
        ; 9CF7 INCA 
        inc a
        ; 9CF8 ANDA #$03
        and #<($03)
        ; 9CFA STA <<7,X
        ldy #87
        sta (rRX),y
loc_9CFC:
        ; 9CFC LDA <<7,X
        ldy #87
        lda (rRX),y
        ; 9CFE LDU #sine_quadrant_tbl
        ldx #<(sine_quadrant_tbl-80)
        stx rRU
        ldx #>(sine_quadrant_tbl-80)
        stx rRU+1
        ; 9D01 LSLA 
        asl a
        ; 9D02 JSR [A,U]
        clc
        adc #80
        tay
        lda (rRU),y
        sta rJ+1
        iny
        lda (rRU),y
        sta rJ
        jsr rcall_J
        ; 9D04 LDD <<-$0C,X
        ldy #69
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 9D06 ADDD <<-2,X
        ldy #79
        tax
        clc
        lda rB
        adc (rRX),y
        sta rB
        txa
        dey
        adc (rRX),y
        ; 9D08 STD <<-$0C,X
        ldy #68
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 9D0A LDD <<$0E,X
        ldy #95
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 9D0C ADDD ,X
        ldy #81
        tax
        clc
        lda rB
        adc (rRX),y
        sta rB
        txa
        dey
        adc (rRX),y
        ; 9D0E STD <<$0E,X
        ldy #94
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 9D10 RTS 
        rts
wave_quadrant_0:
        ; 9D11 LDA <<2,X
        ldy #82
        lda (rRX),y
        ; 9D13 LDU #sine_tbl
        ldx #<(sine_tbl-80)
        stx rRU
        ldx #>(sine_tbl-80)
        stx rRU+1
        ; 9D16 LDA A,U
        tax
        clc
        adc #80
        tay
        txa
        lda (rRU),y
        ; 9D18 LDB <<$0D,X
        ldy #93
        tax
        lda (rRX),y
        sta rB
        sax
        ; 9D1A MUL 
        jsr mul8
        ; 9D1B ADDA <<$0E,X
        ldy #94
        clc
        adc (rRX),y
        ; 9D1D STA <<-$0A,X
        ldy #70
        sta (rRX),y
        ; 9D1F RTS 
        rts
wave_quadrant_1:
        ; 9D20 LDA <<2,X
        ldy #82
        lda (rRX),y
        ; 9D22 LDU #sine_tbl
        ldx #<(sine_tbl-80)
        stx rRU
        ldx #>(sine_tbl-80)
        stx rRU+1
        ; 9D25 LDA A,U
        tax
        clc
        adc #80
        tay
        txa
        lda (rRU),y
        ; 9D27 LDB <<$0D,X
        ldy #93
        tax
        lda (rRX),y
        sta rB
        sax
        ; 9D29 MUL 
        jsr mul8
        ; 9D2A ADDA <<$0E,X
        ldy #94
        clc
        adc (rRX),y
        ; 9D2C STA <<-$0A,X
        ldy #70
        sta (rRX),y
        ; 9D2E RTS 
        rts
wave_quadrant_2:
        ; 9D2F LDA <<2,X
        ldy #82
        lda (rRX),y
        ; 9D31 LDU #sine_tbl
        ldx #<(sine_tbl-80)
        stx rRU
        ldx #>(sine_tbl-80)
        stx rRU+1
        ; 9D34 LDA A,U
        tax
        clc
        adc #80
        tay
        txa
        lda (rRU),y
        ; 9D36 LDB <<$0D,X
        ldy #93
        tax
        lda (rRX),y
        sta rB
        sax
        ; 9D38 MUL 
        jsr mul8
        ; 9D39 NEGA 
        eor #$FF
        inc a
        ; 9D3A ADDA <<$0E,X
        ldy #94
        clc
        adc (rRX),y
        ; 9D3C STA <<-$0A,X
        ldy #70
        sta (rRX),y
        ; 9D3E RTS 
        rts
wave_quadrant_3:
        ; 9D3F LDA <<2,X
        ldy #82
        lda (rRX),y
        ; 9D41 LDU #sine_tbl
        ldx #<(sine_tbl-80)
        stx rRU
        ldx #>(sine_tbl-80)
        stx rRU+1
        ; 9D44 LDA A,U
        tax
        clc
        adc #80
        tay
        txa
        lda (rRU),y
        ; 9D46 LDB <<$0D,X
        ldy #93
        tax
        lda (rRX),y
        sta rB
        sax
        ; 9D48 MUL 
        jsr mul8
        ; 9D49 NEGA 
        eor #$FF
        inc a
        ; 9D4A ADDA <<$0E,X
        ldy #94
        clc
        adc (rRX),y
        ; 9D4C STA <<-$0A,X
        ldy #70
        sta (rRX),y
        ; 9D4E RTS 
        rts
get_difficulty_record:
        ; 9D4F LDU #difficulty_tbl
        ldx #<(difficulty_tbl-80)
        stx rRU
        ldx #>(difficulty_tbl-80)
        stx rRU+1
        ; 9D52 LDA <difficulty
        lda difficulty
        ; 9D54 CMPA #$1F
        cmp #<($1F)
        ; 9D56 BLS loc_9D5A
        bcc loc_9D5A
        beq loc_9D5A
        ; 9D58 LDA #$1F
        lda #<($1F)
loc_9D5A:
        ; 9D5A LDB #$07
        ldx #<($07)
        stx rB
        ; 9D5C MUL 
        jsr mul8
        ; 9D5D LEAU D,U
        tax
        clc
        lda rB
        adc rRU
        sta rRU
        txa
        adc rRU+1
        sta rRU+1
        ; 9D5F RTS 
        rts
update_boss_logic:
        ; 9D60 JSR boss_check_player_range
        jsr boss_check_player_range
        ; 9D63 BSR run_boss_state
        jsr run_boss_state
        ; 9D65 JSR boss_choose_attack
        jsr boss_choose_attack
        ; 9D68 JMP boss_flash_last_hit
        jmp boss_flash_last_hit
run_boss_state:
        ; 9D6B LDX #boss_ctl_ix
        ldx #<(boss_ctl_ix-80)
        stx rRX
        ldx #>(boss_ctl_ix-80)
        stx rRX+1
        ; 9D6E LDA <<-$0F,X
        ldy #65
        lda (rRX),y
        ; 9D70 LSLA 
        asl a
        ; 9D71 LDU #boss_state_tbl
        ldx #<(boss_state_tbl-80)
        stx rRU
        ldx #>(boss_state_tbl-80)
        stx rRU+1
        ; 9D74 JMP [A,U]
        clc
        adc #80
        tay
        lda (rRU),y
        sta rJ+1
        iny
        lda (rRU),y
        sta rJ
        jmp (rJ+$2000)
boss_idle:
        ; 9D76 LDB <<-5,X
        ldy #75
        lda (rRX),y
        sta rB
        ; 9D78 INCB 
        inc rB
        ; 9D79 BNE loc_9D7C
        bne loc_9D7C
        ; 9D7B DECB 
        dec rB
loc_9D7C:
        ; 9D7C STB <<-5,X
        ldy #75
        lda rB
        sta (rRX),y
        ; 9D7E RTS 
        rts
boss_st_approach:
        ; 9D7F LDA <<-$0D,X
        ldy #67
        lda (rRX),y
        ; 9D81 LSLA 
        asl a
        ; 9D82 LDU #boss_st1_step_tbl
        ldx #<(boss_st1_step_tbl-80)
        stx rRU
        ldx #>(boss_st1_step_tbl-80)
        stx rRU+1
        ; 9D85 JMP [A,U]
        clc
        adc #80
        tay
        lda (rRU),y
        sta rJ+1
        iny
        lda (rRU),y
        sta rJ
        jmp (rJ+$2000)
approach_init:
        ; 9D87 INC <<-$0D,X
        ldy #67
        lda (rRX),y
        inc a
        sta (rRX),y
        ; 9D89 JSR boss_side_of_player
        jsr boss_side_of_player
        ; 9D8C LDX #boss_body_ix
        ldx #<(boss_body_ix-80)
        stx rRX
        ldx #>(boss_body_ix-80)
        stx rRX+1
        ; 9D8F STB <<-3,X
        ldy #77
        lda rB
        sta (rRX),y
        ; 9D91 LDD #$0200
        stz rB
        lda #>($0200)
        ; 9D94 TST <<-3,X
        ldy #77
        tax
        lda (rRX),y
        sax
        ; 9D96 BEQ loc_9D9D
        beq loc_9D9D
        ; 9D98 COMA 
        eor #$FF
        ; 9D99 COMB 
        tax
        lda rB
        eor #$FF
        sta rB
        sax
        ; 9D9A ADDD #$0001
        tax
        clc
        lda rB
        adc #<($0001)
        sta rB
        txa
        adc #>($0001)
loc_9D9D:
        ; 9D9D STD <<-2,X
        ldy #78
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 9D9F LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 9DA1 ADDA #$08
        clc
        adc #<($08)
        ; 9DA3 SUBA pl_x
        sec
        sbc pl_x
        ; 9DA6 ADDA #$1E
        clc
        adc #<($1E)
        ; 9DA8 CMPA #$3C
        cmp #<($3C)
        ; 9DAA LBHI set_anim_from_state
        beq L223_
        jcs set_anim_from_state
L223_:
        ; 9DAE RTS 
        rts
approach_walk:
        ; 9DAF LDX #boss_body_ix
        ldx #<(boss_body_ix-80)
        stx rRX
        ldx #>(boss_body_ix-80)
        stx rRX+1
        ; 9DB2 LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 9DB4 ADDA #$08
        clc
        adc #<($08)
        ; 9DB6 SUBA pl_x
        sec
        sbc pl_x
        ; 9DB9 ADDA #$1E
        clc
        adc #<($1E)
        ; 9DBB CMPA #$3C
        cmp #<($3C)
        ; 9DBD BLS loc_9DCB
        bcc loc_9DCB
        beq loc_9DCB
        ; 9DBF JSR step_anim_4sprite
        jsr step_anim_4sprite
        ; 9DC2 LDD <<-2,X
        ldy #79
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 9DC4 ADDD <<-$0C,X
        ldy #69
        tax
        clc
        lda rB
        adc (rRX),y
        sta rB
        txa
        dey
        adc (rRX),y
        ; 9DC6 STD <<-$0C,X
        ldy #68
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 9DC8 JMP place_boss_sprites
        jmp place_boss_sprites
loc_9DCB:
        ; 9DCB LDX #boss_ctl_ix
        ldx #<(boss_ctl_ix-80)
        stx rRX
        ldx #>(boss_ctl_ix-80)
        stx rRX+1
        ; 9DCE LDA #$16
        lda #<($16)
        ; 9DD0 STA <<-6,X
        ldy #74
        sta (rRX),y
        ; 9DD2 LDA boss_body_dir
        lda boss_body_dir
        ; 9DD5 STA <<-3,X
        ldy #77
        sta (rRX),y
        ; 9DD7 INC <<-$0D,X
        ldy #67
        lda (rRX),y
        inc a
        sta (rRX),y
        ; 9DD9 LDA #$01
        lda #<($01)
        ; 9DDB STA <<3,X
        ldy #83
        sta (rRX),y
        ; 9DDD JMP set_boss_pose
        jmp set_boss_pose
approach_recover:
        ; 9DE0 DEC <<-6,X
        ldy #74
        lda (rRX),y
        dec a
        sta (rRX),y
        ; 9DE2 BNE loc_9DF1
        bne loc_9DF1
        ; 9DE4 CLRA 
        cla
        ; 9DE5 STA <<-$0F,X
        ldy #65
        sta (rRX),y
        ; 9DE7 STA <<-$0D,X
        ldy #67
        sta (rRX),y
        ; 9DE9 STA <<-5,X
        ldy #75
        sta (rRX),y
        ; 9DEB STA flyby_sprite
        sta flyby_sprite
        ; 9DEE JMP boss_pose_stand
        jmp boss_pose_stand
loc_9DF1:
        ; 9DF1 RTS 
        rts
boss_st_dodge:
        ; 9DF2 LDA <<-$0D,X
        ldy #67
        lda (rRX),y
        ; 9DF4 LSLA 
        asl a
        ; 9DF5 LDU #boss_st2_step_tbl
        ldx #<(boss_st2_step_tbl-80)
        stx rRU
        ldx #>(boss_st2_step_tbl-80)
        stx rRU+1
        ; 9DF8 JMP [A,U]
        clc
        adc #80
        tay
        lda (rRU),y
        sta rJ+1
        iny
        lda (rRU),y
        sta rJ
        jmp (rJ+$2000)
dodge_init:
        ; 9DFA LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 9DFC STA <<5,X
        ldy #85
        sta (rRX),y
        ; 9DFE INC <<-$0D,X
        ldy #67
        lda (rRX),y
        inc a
        sta (rRX),y
        ; 9E00 LDD #$0200
        stz rB
        lda #>($0200)
        ; 9E03 TST pl_facing
        ldx pl_facing
        ; 9E06 BEQ loc_9E0D
        beq loc_9E0D
        ; 9E08 COMA 
        eor #$FF
        ; 9E09 COMB 
        tax
        lda rB
        eor #$FF
        sta rB
        sax
        ; 9E0A ADDD #$0001
        tax
        clc
        lda rB
        adc #<($0001)
        sta rB
        txa
        adc #>($0001)
loc_9E0D:
        ; 9E0D STD <<-2,X
        ldy #78
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 9E0F RTS 
        rts
dodge_move:
        ; 9E10 LDD <<-2,X
        ldy #79
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 9E12 ADDD <<-$0C,X
        ldy #69
        tax
        clc
        lda rB
        adc (rRX),y
        sta rB
        txa
        dey
        adc (rRX),y
        ; 9E14 STD <<-$0C,X
        ldy #68
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 9E16 LDX #boss_body_ix
        ldx #<(boss_body_ix-80)
        stx rRX
        ldx #>(boss_body_ix-80)
        stx rRX+1
        ; 9E19 JSR place_boss_sprites
        jsr place_boss_sprites
        ; 9E1C LDX #boss_ctl_ix
        ldx #<(boss_ctl_ix-80)
        stx rRX
        ldx #>(boss_ctl_ix-80)
        stx rRX+1
        ; 9E1F LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 9E21 SUBA <<5,X
        ldy #85
        sec
        sbc (rRX),y
        ; 9E23 ADDA #$0A
        clc
        adc #<($0A)
        ; 9E25 CMPA #$14
        cmp #<($14)
        ; 9E27 BCS loc_9E2F
        bcc loc_9E2F
        ; 9E29 CLR <<-$0F,X
        ldy #65
        cla
        sta (rRX),y
        ; 9E2B CLR <<-$0D,X
        ldy #67
        cla
        sta (rRX),y
        ; 9E2D CLR <<-5,X
        ldy #75
        cla
        sta (rRX),y
loc_9E2F:
        ; 9E2F RTS 
        rts
boss_st_strike_a:
        ; 9E30 LDA <<-$0D,X
        ldy #67
        lda (rRX),y
        ; 9E32 LSLA 
        asl a
        ; 9E33 LDU #boss_st3_step_tbl
        ldx #<(boss_st3_step_tbl-80)
        stx rRU
        ldx #>(boss_st3_step_tbl-80)
        stx rRU+1
        ; 9E36 JMP [A,U]
        clc
        adc #80
        tay
        lda (rRU),y
        sta rJ+1
        iny
        lda (rRU),y
        sta rJ
        jmp (rJ+$2000)
strike_a_init:
        ; 9E38 BSR boss_side_of_player
        jsr boss_side_of_player
        ; 9E3A STB <<-3,X
        ldy #77
        lda rB
        sta (rRX),y
        ; 9E3C LDA #$16
        lda #<($16)
        ; 9E3E STA <<-6,X
        ldy #74
        sta (rRX),y
        ; 9E40 INC <<-$0D,X
        ldy #67
        lda (rRX),y
        inc a
        sta (rRX),y
        ; 9E42 LDA #$02
        lda #<($02)
        ; 9E44 STA <<3,X
        ldy #83
        sta (rRX),y
        ; 9E46 JMP set_boss_pose
        jmp set_boss_pose
strike_a_wait:
        ; 9E49 DEC <<-6,X
        ldy #74
        lda (rRX),y
        dec a
        sta (rRX),y
        ; 9E4B BNE loc_9E56
        bne loc_9E56
        ; 9E4D CLR <<-$0D,X
        ldy #67
        cla
        sta (rRX),y
        ; 9E4F CLR <<-$0F,X
        ldy #65
        cla
        sta (rRX),y
        ; 9E51 CLR <<-5,X
        ldy #75
        cla
        sta (rRX),y
        ; 9E53 JMP boss_pose_stand
        jmp boss_pose_stand
loc_9E56:
        ; 9E56 RTS 
        rts
boss_side_of_player:
        ; 9E57 CLRB 
        stz rB
        ; 9E58 LDA boss_x
        lda boss_x
        ; 9E5B ADDA #$08
        clc
        adc #<($08)
        ; 9E5D SUBA pl_x
        sec
        sbc pl_x
        ; 9E60 BCS loc_9E63
        bcc loc_9E63
        ; 9E62 INCB 
        inc rB
loc_9E63:
        ; 9E63 RTS 
        rts
boss_st_jump_up:
        ; 9E64 LDA <<-$0D,X
        ldy #67
        lda (rRX),y
        ; 9E66 LSLA 
        asl a
        ; 9E67 LDU #boss_st4_step_tbl
        ldx #<(boss_st4_step_tbl-80)
        stx rRU
        ldx #>(boss_st4_step_tbl-80)
        stx rRU+1
        ; 9E6A JMP [A,U]
        clc
        adc #80
        tay
        lda (rRU),y
        sta rJ+1
        iny
        lda (rRU),y
        sta rJ
        jmp (rJ+$2000)
boss_jump_init:
        ; 9E6C BSR boss_side_of_player
        jsr boss_side_of_player
        ; 9E6E STB <<-3,X
        ldy #77
        lda rB
        sta (rRX),y
        ; 9E70 INC <<-$0D,X
        ldy #67
        lda (rRX),y
        inc a
        sta (rRX),y
        ; 9E72 LDD #$0360
        ldx #<($0360)
        stx rB
        lda #>($0360)
        ; 9E75 STD ,X
        ldy #80
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 9E77 LDA #$04
        lda #<($04)
        ; 9E79 STA <<3,X
        ldy #83
        sta (rRX),y
        ; 9E7B JMP set_boss_pose
        jmp set_boss_pose
boss_jump_fall:
        ; 9E7E LDD <<-$0A,X
        ldy #71
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 9E80 ADDD ,X
        ldy #81
        tax
        clc
        lda rB
        adc (rRX),y
        sta rB
        txa
        dey
        adc (rRX),y
        ; 9E82 STD <<-$0A,X
        ldy #70
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 9E84 JSR find_floor_for_object
        jsr find_floor_for_object
        ; 9E87 BCC loc_9E9E
        bcc loc_9E9E
        ; 9E89 STA boss_y
        sta boss_y
        ; 9E8C STA boss_floor_y
        sta boss_floor_y
        ; 9E8F CLR <<-$0D,X
        ldy #67
        cla
        sta (rRX),y
        ; 9E91 CLR <<-$0F,X
        ldy #65
        cla
        sta (rRX),y
        ; 9E93 CLR <<-5,X
        ldy #75
        cla
        sta (rRX),y
        ; 9E95 JSR boss_pose_stand
        jsr boss_pose_stand
        ; 9E98 LDX #boss_body_ix
        ldx #<(boss_body_ix-80)
        stx rRX
        ldx #>(boss_body_ix-80)
        stx rRX+1
        ; 9E9B JMP place_boss_sprites
        jmp place_boss_sprites
loc_9E9E:
        ; 9E9E LDD ,X
        ldy #81
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 9EA0 SUBD #$0030
        tax
        sec
        lda rB
        sbc #<($0030)
        sta rB
        txa
        sbc #>($0030)
        ; 9EA3 STD ,X
        ldy #80
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 9EA5 LDA <<-$0A,X
        ldy #70
        lda (rRX),y
        ; 9EA7 LDB <<-$0C,X
        ldy #68
        tax
        lda (rRX),y
        sta rB
        sax
        ; 9EA9 SUBB #$10
        tax
        lda rB
        sec
        sbc #<($10)
        sta rB
        sax
        ; 9EAB LDX #boss_body_ix
        ldx #<(boss_body_ix-80)
        stx rRX
        ldx #>(boss_body_ix-80)
        stx rRX+1
        ; 9EAE STA <<-$0A,X
        ldy #70
        sta (rRX),y
        ; 9EB0 STB <<-$0C,X
        ldy #68
        lda rB
        sta (rRX),y
        ; 9EB2 JMP place_boss_sprites
        jmp place_boss_sprites
boss_st_jump_kick:
        ; 9EB5 LDA <<-$0D,X
        ldy #67
        lda (rRX),y
        ; 9EB7 LSLA 
        asl a
        ; 9EB8 LDU #boss_st5_step_tbl
        ldx #<(boss_st5_step_tbl-80)
        stx rRU
        ldx #>(boss_st5_step_tbl-80)
        stx rRU+1
        ; 9EBB JMP [A,U]
        clc
        adc #80
        tay
        lda (rRU),y
        sta rJ+1
        iny
        lda (rRU),y
        sta rJ
        jmp (rJ+$2000)
jump_kick_init:
        ; 9EBD BRA boss_jump_init
        jmp boss_jump_init
jump_kick_fly:
        ; 9EBF LDD #$01C0
        ldx #<($01C0)
        stx rB
        lda #>($01C0)
        ; 9EC2 TST <<-3,X
        ldy #77
        tax
        lda (rRX),y
        sax
        ; 9EC4 BEQ loc_9ECB
        beq loc_9ECB
        ; 9EC6 COMA 
        eor #$FF
        ; 9EC7 COMB 
        tax
        lda rB
        eor #$FF
        sta rB
        sax
        ; 9EC8 ADDD #$0001
        tax
        clc
        lda rB
        adc #<($0001)
        sta rB
        txa
        adc #>($0001)
loc_9ECB:
        ; 9ECB ADDD <<-$0C,X
        ldy #69
        tax
        clc
        lda rB
        adc (rRX),y
        sta rB
        txa
        dey
        adc (rRX),y
        ; 9ECD STD <<-$0C,X
        ldy #68
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 9ECF LDA ,X
        ldy #80
        lda (rRX),y
        ; 9ED1 BPL boss_jump_fall
        jpl boss_jump_fall
        ; 9ED3 LDA #$01
        lda #<($01)
        ; 9ED5 STA <<3,X
        ldy #83
        sta (rRX),y
        ; 9ED7 PSHS X
        ldx rRX
        phx
        ldx rRX+1
        phx
        ; 9ED9 JSR set_boss_pose
        jsr set_boss_pose
        ; 9EDC PULS X
        plx
        stx rRX+1
        plx
        stx rRX
        ; 9EDE BRA boss_jump_fall
        jmp boss_jump_fall
boss_st_strike_b:
        ; 9EE0 LDA <<-$0D,X
        ldy #67
        lda (rRX),y
        ; 9EE2 LSLA 
        asl a
        ; 9EE3 LDU #boss_st6_step_tbl
        ldx #<(boss_st6_step_tbl-80)
        stx rRU
        ldx #>(boss_st6_step_tbl-80)
        stx rRU+1
        ; 9EE6 JMP [A,U]
        clc
        adc #80
        tay
        lda (rRU),y
        sta rJ+1
        iny
        lda (rRU),y
        sta rJ
        jmp (rJ+$2000)
strike_b_init:
        ; 9EE8 JSR boss_side_of_player
        jsr boss_side_of_player
        ; 9EEB STB <<-3,X
        ldy #77
        lda rB
        sta (rRX),y
        ; 9EED LDA #$16
        lda #<($16)
        ; 9EEF STA <<-6,X
        ldy #74
        sta (rRX),y
        ; 9EF1 INC <<-$0D,X
        ldy #67
        lda (rRX),y
        inc a
        sta (rRX),y
        ; 9EF3 LDA #$03
        lda #<($03)
        ; 9EF5 STA <<3,X
        ldy #83
        sta (rRX),y
        ; 9EF7 JMP set_boss_pose
        jmp set_boss_pose
strike_b_wait:
        ; 9EFA DEC <<-6,X
        ldy #74
        lda (rRX),y
        dec a
        sta (rRX),y
        ; 9EFC BNE loc_9F07
        bne loc_9F07
        ; 9EFE CLR <<-$0D,X
        ldy #67
        cla
        sta (rRX),y
        ; 9F00 CLR <<-$0F,X
        ldy #65
        cla
        sta (rRX),y
        ; 9F02 CLR <<-5,X
        ldy #75
        cla
        sta (rRX),y
        ; 9F04 JMP boss_pose_stand
        jmp boss_pose_stand
loc_9F07:
        ; 9F07 RTS 
        rts
boss_st_hurt:
        ; 9F08 LDX #boss_ctl_ix
        ldx #<(boss_ctl_ix-80)
        stx rRX
        ldx #>(boss_ctl_ix-80)
        stx rRX+1
        ; 9F0B LDA <<-$0D,X
        ldy #67
        lda (rRX),y
        ; 9F0D LSLA 
        asl a
        ; 9F0E LDU #boss_st7_step_tbl
        ldx #<(boss_st7_step_tbl-80)
        stx rRU
        ldx #>(boss_st7_step_tbl-80)
        stx rRU+1
        ; 9F11 JMP [A,U]
        clc
        adc #80
        tay
        lda (rRU),y
        sta rJ+1
        iny
        lda (rRU),y
        sta rJ
        jmp (rJ+$2000)
hurt_init:
        ; 9F13 LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 9F15 STA <<5,X
        ldy #85
        sta (rRX),y
        ; 9F17 LDD #$0000
        stz rB
        lda #>($0000)
        ; 9F1A STD ,X
        ldy #80
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 9F1C LDD #$0400
        stz rB
        lda #>($0400)
        ; 9F1F PSHS B,A
        ldx rB
        phx
        pha
        ; 9F21 JSR boss_side_of_player
        jsr boss_side_of_player
        ; 9F24 TSTB 
        ldx rB
        ; 9F25 PULS A,B
        php
        pla
        sta rT
        pla
        plx
        stx rB
        ldx rT
        phx
        plp
        ; 9F27 BNE loc_9F2E
        bne loc_9F2E
        ; 9F29 COMA 
        eor #$FF
        ; 9F2A COMB 
        tax
        lda rB
        eor #$FF
        sta rB
        sax
        ; 9F2B ADDD #$0001
        tax
        clc
        lda rB
        adc #<($0001)
        sta rB
        txa
        adc #>($0001)
loc_9F2E:
        ; 9F2E STD <<-2,X
        ldy #78
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 9F30 INC <<-$0D,X
        ldy #67
        lda (rRX),y
        inc a
        sta (rRX),y
        ; 9F32 LDX #boss_body_ix
        ldx #<(boss_body_ix-80)
        stx rRX
        ldx #>(boss_body_ix-80)
        stx rRX+1
        ; 9F35 LDA #$05
        lda #<($05)
        ; 9F37 CLRB 
        stz rB
loc_9F38:
        ; 9F38 STB <<-$0B,X
        ldy #69
        tax
        lda rB
        sta (rRX),y
        sax
        ; 9F3A STB <<-9,X
        ldy #71
        tax
        lda rB
        sta (rRX),y
        sax
        ; 9F3C LEAX <$20,X
        tax
        clc
        lda rRX
        adc #32
        sta rRX
        bcc L224_
        inc rRX+1
L224_:
        txa
        ; 9F3F DECA 
        dec a
        ; 9F40 BNE loc_9F38
        bne loc_9F38
        ; 9F42 RTS 
        rts
hurt_slide:
        ; 9F43 LDX #boss_body_ix
        ldx #<(boss_body_ix-80)
        stx rRX
        ldx #>(boss_body_ix-80)
        stx rRX+1
        ; 9F46 LDA #$05
        lda #<($05)
        ; 9F48 STA <tmp_50
        sta tmp_50
loc_9F4A:
        ; 9F4A LDD <<-$0C,X
        ldy #69
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 9F4C ADDD boss_vx
        tax
        clc
        lda rB
        adc boss_vx+1
        sta rB
        txa
        adc boss_vx
        ; 9F4F STD <<-$0C,X
        ldy #68
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 9F51 LDD <<-$0A,X
        ldy #71
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 9F53 ADDD boss_ctl_ix
        tax
        clc
        lda rB
        adc boss_ctl_ix+1
        sta rB
        txa
        adc boss_ctl_ix
        ; 9F56 STD <<-$0A,X
        ldy #70
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 9F58 LEAX <$20,X
        tax
        clc
        lda rRX
        adc #32
        sta rRX
        bcc L225_
        inc rRX+1
L225_:
        txa
        ; 9F5B DEC <tmp_50
        dec tmp_50
        ; 9F5D BNE loc_9F4A
        bne loc_9F4A
        ; 9F5F LDX #boss_ctl_ix
        ldx #<(boss_ctl_ix-80)
        stx rRX
        ldx #>(boss_ctl_ix-80)
        stx rRX+1
        ; 9F62 LDD ,X
        ldy #81
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 9F64 SUBD #$0050
        tax
        sec
        lda rB
        sbc #<($0050)
        sta rB
        txa
        sbc #>($0050)
        ; 9F67 STD ,X
        ldy #80
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 9F69 JSR find_floor_for_object
        jsr find_floor_for_object
        ; 9F6C BCC loc_9F97
        bcc loc_9F97
        ; 9F6E CLR ,X
        ldy #80
        tax
        cla
        sta (rRX),y
        sax
        ; 9F70 CLR <<1,X
        ldy #81
        tax
        cla
        sta (rRX),y
        sax
        ; 9F72 STA <<-$0A,X
        ldy #70
        sta (rRX),y
        ; 9F74 STA <-$4A,X
        ldy #6
        sta (rRX),y
        ; 9F77 STA boss_floor_y
        sta boss_floor_y
        ; 9F7A ADDA #$10
        clc
        adc #<($10)
        ; 9F7C STA <$16,X
        ldy #102
        sta (rRX),y
        ; 9F7F STA <-$2A,X
        ldy #38
        sta (rRX),y
        ; 9F82 SUBA #$08
        sec
        sbc #<($08)
        ; 9F84 STA <$56,X
        ldy #166
        sta (rRX),y
        ; 9F87 LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 9F89 SUBA <<5,X
        ldy #85
        sec
        sbc (rRX),y
        ; 9F8B ADDA #$30
        clc
        adc #<($30)
        ; 9F8D CMPA #$60
        cmp #<($60)
        ; 9F8F BCS loc_9F97
        bcc loc_9F97
        ; 9F91 LDA #$0A
        lda #<($0A)
        ; 9F93 STA <<-6,X
        ldy #74
        sta (rRX),y
        ; 9F95 INC <<-$0D,X
        ldy #67
        lda (rRX),y
        inc a
        sta (rRX),y
loc_9F97:
        ; 9F97 RTS 
        rts
hurt_shake:
        ; 9F98 DEC <<-6,X
        ldy #74
        lda (rRX),y
        dec a
        sta (rRX),y
        ; 9F9A BEQ loc_9FB8
        beq loc_9FB8
        ; 9F9C LDX #boss_body_ix
        ldx #<(boss_body_ix-80)
        stx rRX
        ldx #>(boss_body_ix-80)
        stx rRX+1
        ; 9F9F LDA #$05
        lda #<($05)
        ; 9FA1 STA <tmp_50
        sta tmp_50
loc_9FA3:
        ; 9FA3 LDB #$01
        ldx #<($01)
        stx rB
        ; 9FA5 LDA <frame_count_lo
        lda frame_count_lo
        ; 9FA7 ANDA #$02
        and #<($02)
        ; 9FA9 BNE loc_9FAC
        bne loc_9FAC
        ; 9FAB NEGB 
        tax
        lda rB
        eor #$FF
        inc a
        sta rB
        sax
loc_9FAC:
        ; 9FAC ADDB <<-$0C,X
        ldy #68
        lda rB
        clc
        adc (rRX),y
        sta rB
        ; 9FAE STB <<-$0C,X
        ldy #68
        lda rB
        sta (rRX),y
        ; 9FB0 LEAX <$20,X
        tax
        clc
        lda rRX
        adc #32
        sta rRX
        bcc L226_
        inc rRX+1
L226_:
        txa
        ; 9FB3 DEC <tmp_50
        dec tmp_50
        ; 9FB5 BNE loc_9FA3
        bne loc_9FA3
        ; 9FB7 RTS 
        rts
loc_9FB8:
        ; 9FB8 CLR <<-$0F,X
        ldy #65
        cla
        sta (rRX),y
        ; 9FBA CLR <<-$0D,X
        ldy #67
        cla
        sta (rRX),y
        ; 9FBC LDA <difficulty
        lda difficulty
        ; 9FBE COMA 
        eor #$FF
        ; 9FBF ANDA #$1F
        and #<($1F)
        ; 9FC1 STA <<-5,X
        ldy #75
        sta (rRX),y
        ; 9FC3 JMP boss_pose_stand
        jmp boss_pose_stand
boss_st_defeated:
        ; 9FC6 LDA <<-$0D,X
        ldy #67
        lda (rRX),y
        ; 9FC8 LSLA 
        asl a
        ; 9FC9 LDU #boss_st8_step_tbl
        ldx #<(boss_st8_step_tbl-80)
        stx rRU
        ldx #>(boss_st8_step_tbl-80)
        stx rRU+1
        ; 9FCC JMP [A,U]
        clc
        adc #80
        tay
        lda (rRU),y
        sta rJ+1
        iny
        lda (rRU),y
        sta rJ
        jmp (rJ+$2000)
defeated_init:
        ; 9FCE LDD #$0180
        ldx #<($0180)
        stx rB
        lda #>($0180)
        ; 9FD1 TST pl_facing
        ldx pl_facing
        ; 9FD4 BEQ loc_9FDB
        beq loc_9FDB
        ; 9FD6 COMA 
        eor #$FF
        ; 9FD7 COMB 
        tax
        lda rB
        eor #$FF
        sta rB
        sax
        ; 9FD8 ADDD #$0001
        tax
        clc
        lda rB
        adc #<($0001)
        sta rB
        txa
        adc #>($0001)
loc_9FDB:
        ; 9FDB STD <<-2,X
        ldy #78
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 9FDD INC <<-$0D,X
        ldy #67
        lda (rRX),y
        inc a
        sta (rRX),y
        ; 9FDF LDD #$02C0
        ldx #<($02C0)
        stx rB
        lda #>($02C0)
        ; 9FE2 STD ,X
        ldy #80
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 9FE4 PSHS X
        ldx rRX
        phx
        ldx rRX+1
        phx
        ; 9FE6 JSR boss_pose_stand
        jsr boss_pose_stand
        ; 9FE9 PULS X
        plx
        stx rRX+1
        plx
        stx rRX
        ; 9FEB LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 9FED SUBA #$07
        sec
        sbc #<($07)
        ; 9FEF LDB <<-$0A,X
        ldy #70
        tax
        lda (rRX),y
        sta rB
        sax
        ; 9FF1 ADDB #$26
        tax
        lda rB
        clc
        adc #<($26)
        sta rB
        sax
        ; 9FF3 TFR D,U
        tax
        sec
        lda rB
        sbc #80
        sta rRU
        txa
        sbc #0
        sta rRU+1
        ; 9FF5 LDA #$08
        lda #<($08)
        ; 9FF7 JMP award_points_at
        jmp award_points_at
defeated_fly:
        ; 9FFA LDD <<-$0C,X
        ldy #69
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 9FFC ADDD <<-2,X
        ldy #79
        tax
        clc
        lda rB
        adc (rRX),y
        sta rB
        txa
        dey
        adc (rRX),y
        ; 9FFE STD <<-$0C,X
        ldy #68
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; A000 LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; A002 SUBA #$07
        sec
        sbc #<($07)
        ; A004 CMPA #$02
        cmp #<($02)
        ; A006 BLS remove_boss
        bcc remove_boss
        beq remove_boss
        ; A008 CMPA #$FE
        cmp #<($FE)
        ; A00A BCC remove_boss
        bcs remove_boss
        ; A00C LDD <<-$0A,X
        ldy #71
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; A00E ADDD ,X
        ldy #81
        tax
        clc
        lda rB
        adc (rRX),y
        sta rB
        txa
        dey
        adc (rRX),y
        ; A010 STD <<-$0A,X
        ldy #70
        sta (rRX),y
        iny
        tax
        lda rB
        sta (rRX),y
        sax
        ; A012 CMPA #$08
        cmp #<($08)
        ; A014 BHI loc_A034
        beq L227_
        bcs loc_A034
L227_:
remove_boss:
        ; A016 LDX #spr3260_on
        ldx #<(spr3260_on-80)
        stx rRX
        ldx #>(spr3260_on-80)
        stx rRX+1
        ; A019 LDD #$00A0
        ldx #<($00A0)
        stx rB
        lda #>($00A0)
loc_A01C:
        ; A01C STA ,X+
        ldy #80
        sta (rRX),y
        inc rRX
        bne L228_
        inc rRX+1
L228_:
        ; A01E DECB 
        dec rB
        ; A01F BNE loc_A01C
        bne loc_A01C
        ; A021 CLR <boss_round
        stz boss_round
        ; A023 LDA <enemies_left
        lda enemies_left
        ; A025 CMPA #$03
        cmp #<($03)
        ; A027 BLS loc_A033
        bcc loc_A033
        beq loc_A033
        ; A029 CMPA #$04
        cmp #<($04)
        ; A02B BEQ loc_A030
        beq loc_A030
        ; A02D INC spawn_pending
        inc spawn_pending
loc_A030:
        ; A030 INC spawn_pending
        inc spawn_pending
loc_A033:
        ; A033 RTS 
        rts
loc_A034:
        ; A034 LDD ,X
        ldy #81
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; A036 SUBD #$0030
        tax
        sec
        lda rB
        sbc #<($0030)
        sta rB
        txa
        sbc #>($0030)
        ; A039 STD ,X
        ldy #80
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; A03B LDA <<-$0A,X
        ldy #70
        lda (rRX),y
        ; A03D LDB <<-$0C,X
        ldy #68
        tax
        lda (rRX),y
        sta rB
        sax
        ; A03F SUBB #$10
        tax
        lda rB
        sec
        sbc #<($10)
        sta rB
        sax
        ; A041 LDX #boss_body_ix
        ldx #<(boss_body_ix-80)
        stx rRX
        ldx #>(boss_body_ix-80)
        stx rRX+1
        ; A044 STA <<-$0A,X
        ldy #70
        sta (rRX),y
        ; A046 STB <<-$0C,X
        ldy #68
        lda rB
        sta (rRX),y
        ; A048 JMP place_boss_sprites
        jmp place_boss_sprites
boss_st_weapon_a:
        ; A04B LDA <<-$0D,X
        ldy #67
        lda (rRX),y
        ; A04D LSLA 
        asl a
        ; A04E LDU #boss_st9_step_tbl
        ldx #<(boss_st9_step_tbl-80)
        stx rRU
        ldx #>(boss_st9_step_tbl-80)
        stx rRU+1
        ; A051 JMP [A,U]
        clc
        adc #80
        tay
        lda (rRU),y
        sta rJ+1
        iny
        lda (rRU),y
        sta rJ
        jmp (rJ+$2000)
weapon_a_frame0:
        ; A053 JSR boss_side_of_player
        jsr boss_side_of_player
        ; A056 STB <<-3,X
        ldy #77
        lda rB
        sta (rRX),y
        ; A058 LDA #$04
        lda #<($04)
        ; A05A STA <<-6,X
        ldy #74
        sta (rRX),y
        ; A05C STA shot0_borrowed
        sta shot0_borrowed
        ; A05F INC <<-$0D,X
        ldy #67
        lda (rRX),y
        inc a
        sta (rRX),y
        ; A061 JSR boss_pose_stand
        jsr boss_pose_stand
        ; A064 CLRB 
        stz rB
draw_weapon_a:
        ; A065 STB <tmp_51
        ldx rB
        stx tmp_51
        ; A067 LDU #spr32E0_ix
        ldx #<(spr32E0_ix-80)
        stx rRU
        ldx #>(spr32E0_ix-80)
        stx rRU+1
        ; A06A LDX #boss_ctl_ix
        ldx #<(boss_ctl_ix-80)
        stx rRX
        ldx #>(boss_ctl_ix-80)
        stx rRX+1
        ; A06D LDA #$10
        lda #<($10)
        ; A06F LDB #$80
        ldx #<($80)
        stx rB
        ; A071 TST boss_dir
        ldx boss_dir
        ; A074 BEQ loc_A078
        beq loc_A078
        ; A076 CLRB 
        stz rB
        ; A077 NEGA 
        eor #$FF
        inc a
loc_A078:
        ; A078 STA <tmp_50
        sta tmp_50
        ; A07A LDA #$0C
        lda #<($0C)
        ; A07C TST boss_dir
        ldx boss_dir
        ; A07F BEQ loc_A082
        beq loc_A082
        ; A081 NEGA 
        eor #$FF
        inc a
loc_A082:
        ; A082 STA <tmp_52
        sta tmp_52
        ; A084 LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; A086 SUBA #$07
        sec
        sbc #<($07)
        ; A088 ADDA <tmp_52
        clc
        adc tmp_52
        ; A08A STA <<-$0C,U
        ldy #68
        sta (rRU),y
        ; A08C STA <<-$10,U
        ldy #64
        sta (rRU),y
        ; A08E ADDA <tmp_50
        clc
        adc tmp_50
        ; A090 STA <$14,U
        ldy #100
        sta (rRU),y
        ; A093 STA <$10,U
        ldy #96
        sta (rRU),y
        ; A096 ADDA <tmp_50
        clc
        adc tmp_50
        ; A098 STA <$54,U
        ldy #164
        sta (rRU),y
        ; A09B STA <$50,U
        ldy #160
        sta (rRU),y
        ; A09E LDA <<-$0A,X
        ldy #70
        lda (rRX),y
        ; A0A0 ADDA #$0E
        clc
        adc #<($0E)
        ; A0A2 STA <<-$0A,U
        ldy #70
        sta (rRU),y
        ; A0A4 STA <$16,U
        ldy #102
        sta (rRU),y
        ; A0A7 STA <$56,U
        ldy #166
        sta (rRU),y
        ; A0AA PSHS U
        ldx rRU
        phx
        ldx rRU+1
        phx
        ; A0AC LDU #boss_part_attr_tbl
        ldx #<(boss_part_attr_tbl-80)
        stx rRU
        ldx #>(boss_part_attr_tbl-80)
        stx rRU+1
        ; A0AF LDA <stage_in_loop
        lda stage_in_loop
        ; A0B1 ORB A,U
        tax
        clc
        adc #80
        tay
        txa
        lda rB
        ora (rRU),y
        sta rB
        ; A0B3 PULS U
        plx
        stx rRU+1
        plx
        stx rRU
        ; A0B5 PSHS B
        ldx rB
        phx
        ; A0B7 LDB <tmp_51
        ldx tmp_51
        stx rB
        ; A0B9 LDA #$03
        lda #<($03)
        ; A0BB MUL 
        jsr mul8
        ; A0BC LEAY B,Y
        lda rB
        clx
        ora #0
        bpl L229_
        dex
L229_:
        clc
        adc rRY
        sta rRY
        txa
        adc rRY+1
        sta rRY+1
        ; A0BE PULS B
        plx
        stx rB
        ; A0C0 LDA ,Y+
        ldy #80
        lda (rRY),y
        inc rRY
        bne L230_
        inc rRY+1
L230_:
        ; A0C2 STD <<-8,U
        ldy #72
        sta (rRU),y
        iny
        tax
        lda rB
        sta (rRU),y
        sax
        ; A0C4 TSTA 
        ora #0
        ; A0C5 BNE loc_A0C9
        bne loc_A0C9
        ; A0C7 CLR <<-$10,U
        ldy #64
        cla
        sta (rRU),y
loc_A0C9:
        ; A0C9 LDA ,Y+
        ldy #80
        lda (rRY),y
        inc rRY
        bne L231_
        inc rRY+1
L231_:
        ; A0CB STD <$18,U
        ldy #104
        sta (rRU),y
        iny
        tax
        lda rB
        sta (rRU),y
        sax
        ; A0CE TSTA 
        ora #0
        ; A0CF BNE loc_A0D4
        bne loc_A0D4
        ; A0D1 CLR <$10,U
        ldy #96
        cla
        sta (rRU),y
loc_A0D4:
        ; A0D4 LDA ,Y
        ldy #80
        lda (rRY),y
        ; A0D6 STD <$58,U
        ldy #168
        sta (rRU),y
        iny
        tax
        lda rB
        sta (rRU),y
        sax
        ; A0D9 TSTA 
        ora #0
        ; A0DA BNE loc_A0DF
        bne loc_A0DF
        ; A0DC CLR <$50,U
        ldy #160
        cla
        sta (rRU),y
loc_A0DF:
        ; A0DF JMP snd_sfx_09
        jmp snd_sfx_09
weapon_a_frame1:
        ; A0E2 DEC <<-6,X
        ldy #74
        lda (rRX),y
        dec a
        sta (rRX),y
        ; A0E4 BNE loc_A0F5
        bne loc_A0F5
        ; A0E6 LDA #$04
        lda #<($04)
        ; A0E8 STA <<-6,X
        ldy #74
        sta (rRX),y
        ; A0EA INC <<-$0D,X
        ldy #67
        lda (rRX),y
        inc a
        sta (rRX),y
        ; A0EC LDY #boss_st9_parts
        ldx #<(boss_st9_parts-80)
        stx rRY
        ldx #>(boss_st9_parts-80)
        stx rRY+1
        ; A0F0 LDB #$01
        ldx #<($01)
        stx rB
        ; A0F2 JMP draw_weapon_a
        jmp draw_weapon_a
loc_A0F5:
        ; A0F5 RTS 
        rts
weapon_a_frame2:
        ; A0F6 DEC <<-6,X
        ldy #74
        lda (rRX),y
        dec a
        sta (rRX),y
        ; A0F8 BNE loc_A109
        bne loc_A109
        ; A0FA LDA #$18
        lda #<($18)
        ; A0FC STA <<-6,X
        ldy #74
        sta (rRX),y
        ; A0FE INC <<-$0D,X
        ldy #67
        lda (rRX),y
        inc a
        sta (rRX),y
        ; A100 LDY #boss_st9_parts
        ldx #<(boss_st9_parts-80)
        stx rRY
        ldx #>(boss_st9_parts-80)
        stx rRY+1
        ; A104 LDB #$02
        ldx #<($02)
        stx rB
        ; A106 JMP draw_weapon_a
        jmp draw_weapon_a
loc_A109:
        ; A109 RTS 
        rts
weapon_a_end:
        ; A10A DEC <<-6,X
        ldy #74
        lda (rRX),y
        dec a
        sta (rRX),y
        ; A10C BNE loc_A121
        bne loc_A121
        ; A10E CLRA 
        cla
        ; A10F STA <<-$0F,X
        ldy #65
        sta (rRX),y
        ; A111 STA <<-5,X
        ldy #75
        sta (rRX),y
        ; A113 STA <<-$0D,X
        ldy #67
        sta (rRX),y
        ; A115 STA flyby_sprite
        sta flyby_sprite
        ; A118 STA flyby_sprite2
        sta flyby_sprite2
        ; A11B STA spr3340_on
        sta spr3340_on
        ; A11E STA shot0_borrowed
        sta shot0_borrowed
loc_A121:
        ; A121 RTS 
        rts
boss_st_long_jump:
        ; A122 LDA <<-$0D,X
        ldy #67
        lda (rRX),y
        ; A124 LSLA 
        asl a
        ; A125 LDU #boss_st10_step_tbl
        ldx #<(boss_st10_step_tbl-80)
        stx rRU
        ldx #>(boss_st10_step_tbl-80)
        stx rRU+1
        ; A128 JMP [A,U]
        clc
        adc #80
        tay
        lda (rRU),y
        sta rJ+1
        iny
        lda (rRU),y
        sta rJ
        jmp (rJ+$2000)
long_jump_init:
        ; A12A JSR boss_side_of_player
        jsr boss_side_of_player
        ; A12D STB <<-3,X
        ldy #77
        lda rB
        sta (rRX),y
        ; A12F INC <<-$0D,X
        ldy #67
        lda (rRX),y
        inc a
        sta (rRX),y
        ; A131 LDD #$0220
        ldx #<($0220)
        stx rB
        lda #>($0220)
        ; A134 STD ,X
        ldy #80
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; A136 LDA #$04
        lda #<($04)
        ; A138 STA <<3,X
        ldy #83
        sta (rRX),y
        ; A13A JMP set_boss_pose
        jmp set_boss_pose
long_jump_fly:
        ; A13D LDD #$0280
        ldx #<($0280)
        stx rB
        lda #>($0280)
        ; A140 TST <<-3,X
        ldy #77
        tax
        lda (rRX),y
        sax
        ; A142 BEQ loc_A149
        beq loc_A149
        ; A144 COMA 
        eor #$FF
        ; A145 COMB 
        tax
        lda rB
        eor #$FF
        sta rB
        sax
        ; A146 ADDD #$0001
        tax
        clc
        lda rB
        adc #<($0001)
        sta rB
        txa
        adc #>($0001)
loc_A149:
        ; A149 ADDD <<-$0C,X
        ldy #69
        tax
        clc
        lda rB
        adc (rRX),y
        sta rB
        txa
        dey
        adc (rRX),y
        ; A14B STD <<-$0C,X
        ldy #68
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; A14D LDA ,X
        ldy #80
        lda (rRX),y
        ; A14F LBPL boss_jump_fall
        jpl boss_jump_fall
        ; A153 LDA #$01
        lda #<($01)
        ; A155 STA <<3,X
        ldy #83
        sta (rRX),y
        ; A157 PSHS X
        ldx rRX
        phx
        ldx rRX+1
        phx
        ; A159 JSR set_boss_pose
        jsr set_boss_pose
        ; A15C PULS X
        plx
        stx rRX+1
        plx
        stx rRX
        ; A15E JMP boss_jump_fall
        jmp boss_jump_fall
boss_st_weapon_b:
        ; A161 LDA <<-$0D,X
        ldy #67
        lda (rRX),y
        ; A163 LSLA 
        asl a
        ; A164 LDU #boss_st11_step_tbl
        ldx #<(boss_st11_step_tbl-80)
        stx rRU
        ldx #>(boss_st11_step_tbl-80)
        stx rRU+1
        ; A167 JMP [A,U]
        clc
        adc #80
        tay
        lda (rRU),y
        sta rJ+1
        iny
        lda (rRU),y
        sta rJ
        jmp (rJ+$2000)
weapon_b_frame0:
        ; A169 JSR boss_side_of_player
        jsr boss_side_of_player
        ; A16C STB <<-3,X
        ldy #77
        lda rB
        sta (rRX),y
        ; A16E LDA #$04
        lda #<($04)
        ; A170 STA <<-6,X
        ldy #74
        sta (rRX),y
        ; A172 STA shot0_borrowed
        sta shot0_borrowed
        ; A175 INC <<-$0D,X
        ldy #67
        lda (rRX),y
        inc a
        sta (rRX),y
        ; A177 LDA #$03
        lda #<($03)
        ; A179 STA <<3,X
        ldy #83
        sta (rRX),y
        ; A17B JSR set_boss_pose
        jsr set_boss_pose
        ; A17E CLRB 
        stz rB
draw_weapon_b:
        ; A17F STB <tmp_51
        ldx rB
        stx tmp_51
        ; A181 LDU #spr32E0_ix
        ldx #<(spr32E0_ix-80)
        stx rRU
        ldx #>(spr32E0_ix-80)
        stx rRU+1
        ; A184 LDX #boss_ctl_ix
        ldx #<(boss_ctl_ix-80)
        stx rRX
        ldx #>(boss_ctl_ix-80)
        stx rRX+1
        ; A187 LDY #boss_st11_parts
        ldx #<(boss_st11_parts-80)
        stx rRY
        ldx #>(boss_st11_parts-80)
        stx rRY+1
        ; A18B LDA #$10
        lda #<($10)
        ; A18D LDB #$80
        ldx #<($80)
        stx rB
        ; A18F TST boss_dir
        ldx boss_dir
        ; A192 BEQ loc_A196
        beq loc_A196
        ; A194 CLRB 
        stz rB
        ; A195 NEGA 
        eor #$FF
        inc a
loc_A196:
        ; A196 STA <tmp_50
        sta tmp_50
        ; A198 LDA #$17
        lda #<($17)
        ; A19A TST boss_dir
        ldx boss_dir
        ; A19D BEQ loc_A1A0
        beq loc_A1A0
        ; A19F NEGA 
        eor #$FF
        inc a
loc_A1A0:
        ; A1A0 STA <tmp_52
        sta tmp_52
        ; A1A2 LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; A1A4 SUBA #$07
        sec
        sbc #<($07)
        ; A1A6 ADDA <tmp_52
        clc
        adc tmp_52
        ; A1A8 STA <<-$0C,U
        ldy #68
        sta (rRU),y
        ; A1AA STA <<-$10,U
        ldy #64
        sta (rRU),y
        ; A1AC ADDA <tmp_50
        clc
        adc tmp_50
        ; A1AE STA <$14,U
        ldy #100
        sta (rRU),y
        ; A1B1 STA <$10,U
        ldy #96
        sta (rRU),y
        ; A1B4 ADDA <tmp_50
        clc
        adc tmp_50
        ; A1B6 STA <$54,U
        ldy #164
        sta (rRU),y
        ; A1B9 STA <$50,U
        ldy #160
        sta (rRU),y
        ; A1BC LDA <<-$0A,X
        ldy #70
        lda (rRX),y
        ; A1BE ADDA #$08
        clc
        adc #<($08)
        ; A1C0 STA <<-$0A,U
        ldy #70
        sta (rRU),y
        ; A1C2 STA <$16,U
        ldy #102
        sta (rRU),y
        ; A1C5 STA <$56,U
        ldy #166
        sta (rRU),y
        ; A1C8 PSHS U
        ldx rRU
        phx
        ldx rRU+1
        phx
        ; A1CA LDU #boss_part_attr_tbl
        ldx #<(boss_part_attr_tbl-80)
        stx rRU
        ldx #>(boss_part_attr_tbl-80)
        stx rRU+1
        ; A1CD LDA <stage_in_loop
        lda stage_in_loop
        ; A1CF ORB A,U
        tax
        clc
        adc #80
        tay
        txa
        lda rB
        ora (rRU),y
        sta rB
        ; A1D1 PULS U
        plx
        stx rRU+1
        plx
        stx rRU
        ; A1D3 PSHS B
        ldx rB
        phx
        ; A1D5 LDB <tmp_51
        ldx tmp_51
        stx rB
        ; A1D7 LDA #$03
        lda #<($03)
        ; A1D9 MUL 
        jsr mul8
        ; A1DA LEAY B,Y
        lda rB
        clx
        ora #0
        bpl L232_
        dex
L232_:
        clc
        adc rRY
        sta rRY
        txa
        adc rRY+1
        sta rRY+1
        ; A1DC PULS B
        plx
        stx rB
        ; A1DE LDA ,Y+
        ldy #80
        lda (rRY),y
        inc rRY
        bne L233_
        inc rRY+1
L233_:
        ; A1E0 STD <<-8,U
        ldy #72
        sta (rRU),y
        iny
        tax
        lda rB
        sta (rRU),y
        sax
        ; A1E2 TSTA 
        ora #0
        ; A1E3 BNE loc_A1E7
        bne loc_A1E7
        ; A1E5 CLR <<-$10,U
        ldy #64
        cla
        sta (rRU),y
loc_A1E7:
        ; A1E7 LDA ,Y+
        ldy #80
        lda (rRY),y
        inc rRY
        bne L234_
        inc rRY+1
L234_:
        ; A1E9 STD <$18,U
        ldy #104
        sta (rRU),y
        iny
        tax
        lda rB
        sta (rRU),y
        sax
        ; A1EC TSTA 
        ora #0
        ; A1ED BNE loc_A1F2
        bne loc_A1F2
        ; A1EF CLR <$10,U
        ldy #96
        cla
        sta (rRU),y
loc_A1F2:
        ; A1F2 LDA ,Y
        ldy #80
        lda (rRY),y
        ; A1F4 STD <$58,U
        ldy #168
        sta (rRU),y
        iny
        tax
        lda rB
        sta (rRU),y
        sax
        ; A1F7 TSTA 
        ora #0
        ; A1F8 BNE loc_A1FD
        bne loc_A1FD
        ; A1FA CLR <$50,U
        ldy #160
        cla
        sta (rRU),y
loc_A1FD:
        ; A1FD JMP snd_sfx_17
        jmp snd_sfx_17
weapon_b_frame1:
        ; A200 DEC <<-6,X
        ldy #74
        lda (rRX),y
        dec a
        sta (rRX),y
        ; A202 BNE loc_A213
        bne loc_A213
        ; A204 LDA #$04
        lda #<($04)
        ; A206 STA <<-6,X
        ldy #74
        sta (rRX),y
        ; A208 INC <<-$0D,X
        ldy #67
        lda (rRX),y
        inc a
        sta (rRX),y
        ; A20A LDY #boss_st11_parts
        ldx #<(boss_st11_parts-80)
        stx rRY
        ldx #>(boss_st11_parts-80)
        stx rRY+1
        ; A20E LDB #$01
        ldx #<($01)
        stx rB
        ; A210 JMP draw_weapon_b
        jmp draw_weapon_b
loc_A213:
        ; A213 RTS 
        rts
weapon_b_frame2:
        ; A214 DEC <<-6,X
        ldy #74
        lda (rRX),y
        dec a
        sta (rRX),y
        ; A216 BNE loc_A227
        bne loc_A227
        ; A218 LDA #$10
        lda #<($10)
        ; A21A STA <<-6,X
        ldy #74
        sta (rRX),y
        ; A21C INC <<-$0D,X
        ldy #67
        lda (rRX),y
        inc a
        sta (rRX),y
        ; A21E LDY #boss_st11_parts
        ldx #<(boss_st11_parts-80)
        stx rRY
        ldx #>(boss_st11_parts-80)
        stx rRY+1
        ; A222 LDB #$02
        ldx #<($02)
        stx rB
        ; A224 JMP draw_weapon_b
        jmp draw_weapon_b
loc_A227:
        ; A227 RTS 
        rts
weapon_b_end:
        ; A228 DEC <<-6,X
        ldy #74
        lda (rRX),y
        dec a
        sta (rRX),y
        ; A22A BNE loc_A242
        bne loc_A242
        ; A22C CLRA 
        cla
        ; A22D STA <<-$0F,X
        ldy #65
        sta (rRX),y
        ; A22F STA <<-5,X
        ldy #75
        sta (rRX),y
        ; A231 STA <<-$0D,X
        ldy #67
        sta (rRX),y
        ; A233 STA flyby_sprite
        sta flyby_sprite
        ; A236 STA flyby_sprite2
        sta flyby_sprite2
        ; A239 STA spr3340_on
        sta spr3340_on
        ; A23C STA shot0_borrowed
        sta shot0_borrowed
        ; A23F JSR boss_pose_stand
        jsr boss_pose_stand
loc_A242:
        ; A242 RTS 
        rts
boss_pose_stand:
        ; A243 CLRA 
        cla
        ; A244 STA <<3,X
        ldy #83
        sta (rRX),y
set_boss_pose:
        ; A246 LDX #boss_ctl_ix
        ldx #<(boss_ctl_ix-80)
        stx rRX
        ldx #>(boss_ctl_ix-80)
        stx rRX+1
        ; A249 LDY #boss_body_ix
        ldx #<(boss_body_ix-80)
        stx rRY
        ldx #>(boss_body_ix-80)
        stx rRY+1
        ; A24D LDU #boss_pose_ptr_tbl
        ldx #<(boss_pose_ptr_tbl-80)
        stx rRU
        ldx #>(boss_pose_ptr_tbl-80)
        stx rRU+1
        ; A250 LDA <<4,Y
        ldy #84
        lda (rRY),y
        ; A252 ANDA #$7F
        and #<($7F)
        ; A254 SUBA #$0A
        sec
        sbc #<($0A)
        ; A256 LSLA 
        asl a
        ; A257 LDU A,U
        tax
        clc
        adc #81
        tay
        txa
        lda (rRU),y
        sec
        sbc #80
        sta rT
        dey
        lda (rRU),y
        sbc #0
        sta rRU+1
        lda rT
        sta rRU
        ; A259 LDA #$0C
        lda #<($0C)
        ; A25B LDB <<3,X
        ldy #83
        tax
        lda (rRX),y
        sta rB
        sax
        ; A25D MUL 
        jsr mul8
        ; A25E LEAU B,U
        lda rB
        clx
        ora #0
        bpl L235_
        dex
L235_:
        clc
        adc rRU
        sta rRU
        txa
        adc rRU+1
        sta rRU+1
        ; A260 LDA <<-3,X
        ldy #77
        lda (rRX),y
        ; A262 BEQ loc_A266
        beq loc_A266
        ; A264 LEAU <<6,U
        tax
        clc
        lda rRU
        adc #6
        sta rRU
        bcc L236_
        inc rRU+1
L236_:
        txa
loc_A266:
        ; A266 LDD ,U++
        ldy #81
        lda (rRU),y
        sta rB
        dey
        lda (rRU),y
        tax
        clc
        lda rRU
        adc #2
        sta rRU
        bcc L237_
        inc rRU+1
L237_:
        txa
        ; A268 STA <<-8,X
        ldy #72
        sta (rRX),y
        ; A26A STB <$18,X
        ldy #104
        lda rB
        sta (rRX),y
        ; A26D LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; A26F STA <$14,X
        ldy #100
        sta (rRX),y
        ; A272 SUBA #$10
        sec
        sbc #<($10)
        ; A274 STA <$14,Y
        ldy #100
        sta (rRY),y
        ; A277 STA <$10,X
        ldy #96
        sta (rRX),y
        ; A27A STA <$10,Y
        ldy #96
        sta (rRY),y
        ; A27D LDA <<-$0A,X
        ldy #70
        lda (rRX),y
        ; A27F ADDA #$10
        clc
        adc #<($10)
        ; A281 STA <$16,X
        ldy #102
        sta (rRX),y
        ; A284 STA <$16,Y
        ldy #102
        sta (rRY),y
        ; A287 LDD ,U++
        ldy #81
        lda (rRU),y
        sta rB
        dey
        lda (rRU),y
        tax
        clc
        lda rRU
        adc #2
        sta rRU
        bcc L238_
        inc rRU+1
L238_:
        txa
        ; A289 STA <<-8,Y
        ldy #72
        sta (rRY),y
        ; A28B STB <$18,Y
        ldy #104
        lda rB
        sta (rRY),y
        ; A28E LDD ,U++
        ldy #81
        lda (rRU),y
        sta rB
        dey
        lda (rRU),y
        tax
        clc
        lda rRU
        adc #2
        sta rRU
        bcc L239_
        inc rRU+1
L239_:
        txa
        ; A290 STA <$38,X
        ldy #136
        sta (rRX),y
        ; A293 ADDB <<-$0C,X
        ldy #68
        lda rB
        clc
        adc (rRX),y
        sta rB
        ; A295 STB <$30,X
        ldy #128
        lda rB
        sta (rRX),y
        ; A298 STB <$34,X
        ldy #132
        lda rB
        sta (rRX),y
        ; A29B LDA <<-$0A,X
        ldy #70
        lda (rRX),y
        ; A29D ADDA #$08
        clc
        adc #<($08)
        ; A29F STA <$36,X
        ldy #134
        sta (rRX),y
        ; A2A2 LDA #$05
        lda #<($05)
        ; A2A4 STA <tmp_52
        sta tmp_52
        ; A2A6 CLRB 
        stz rB
        ; A2A7 LDA <<-3,X
        ldy #77
        lda (rRX),y
        ; A2A9 BNE loc_A2AD
        bne loc_A2AD
        ; A2AB LDB #$80
        ldx #<($80)
        stx rB
loc_A2AD:
        ; A2AD LDX #boss_body_ix
        ldx #<(boss_body_ix-80)
        stx rRX
        ldx #>(boss_body_ix-80)
        stx rRX+1
loc_A2B0:
        ; A2B0 STB <<-7,X
        ldy #73
        lda rB
        sta (rRX),y
        ; A2B2 LDA <<-8,X
        ldy #72
        lda (rRX),y
        ; A2B4 CMPA #$33
        cmp #<($33)
        ; A2B6 BNE loc_A2BA
        bne loc_A2BA
        ; A2B8 CLR <<-$10,X
        ldy #64
        cla
        sta (rRX),y
loc_A2BA:
        ; A2BA LEAX <$20,X
        tax
        clc
        lda rRX
        adc #32
        sta rRX
        bcc L240_
        inc rRX+1
L240_:
        txa
        ; A2BD DEC <tmp_52
        dec tmp_52
        ; A2BF BNE loc_A2B0
        bne loc_A2B0
        ; A2C1 RTS 
        rts
boss_check_player_range:
        ; A2C2 LDX #boss_ctl_ix
        ldx #<(boss_ctl_ix-80)
        stx rRX
        ldx #>(boss_ctl_ix-80)
        stx rRX+1
        ; A2C5 CLRB 
        stz rB
        ; A2C6 LDA <<-$0F,X
        ldy #65
        lda (rRX),y
        ; A2C8 BNE loc_A2E9
        bne loc_A2E9
        ; A2CA LDA pl_floor_y
        lda pl_floor_y
        ; A2CD CMPA boss_floor_y
        cmp boss_floor_y
        ; A2D0 BNE boss_out_of_range
        bne boss_out_of_range
        ; A2D2 LDA boss_body_state
        lda boss_body_state
        ; A2D5 BNE boss_out_of_range
        bne boss_out_of_range
        ; A2D7 LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; A2D9 SUBA #$07
        sec
        sbc #<($07)
        ; A2DB SUBA pl_x
        sec
        sbc pl_x
        ; A2DE BCC loc_A2E1
        bcs loc_A2E1
        ; A2E0 NEGA 
        eor #$FF
        inc a
loc_A2E1:
        ; A2E1 CMPA #$3F
        cmp #<($3F)
        ; A2E3 BHI boss_out_of_range
        beq L241_
        bcs boss_out_of_range
L241_:
        ; A2E5 LDB #$01
        ldx #<($01)
        stx rB
        ; A2E7 STB <<-$0E,X
        ldy #66
        lda rB
        sta (rRX),y
loc_A2E9:
        ; A2E9 LDA <frame_count_lo
        lda frame_count_lo
        ; A2EB ANDA #$03
        and #<($03)
        ; A2ED BNE loc_A2F1
        bne loc_A2F1
        ; A2EF LDA <<2,X
        ldy #82
        lda (rRX),y
loc_A2F1:
        ; A2F1 INCA 
        inc a
        ; A2F2 BNE loc_A2F5
        bne loc_A2F5
        ; A2F4 DECA 
        dec a
loc_A2F5:
        ; A2F5 STA <<2,X
        ldy #82
        sta (rRX),y
        ; A2F7 RTS 
        rts
boss_out_of_range:
        ; A2F8 STB <<-$0E,X
        ldy #66
        lda rB
        sta (rRX),y
        ; A2FA STB <<2,X
        ldy #82
        lda rB
        sta (rRX),y
        ; A2FC INCB 
        inc rB
        ; A2FD STB spr3280_on
        ldx rB
        stx spr3280_on
        ; A300 STB spr32C0_on
        ldx rB
        stx spr32C0_on
loc_A303:
        ; A303 RTS 
        rts
boss_choose_attack:
        ; A304 LDX #boss_ctl_ix
        ldx #<(boss_ctl_ix-80)
        stx rRX
        ldx #>(boss_ctl_ix-80)
        stx rRX+1
        ; A307 LDD <<-$0F,X
        ldy #66
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; A309 TSTB 
        ldx rB
        ; A30A BEQ loc_A303
        beq loc_A303
        ; A30C TSTA 
        ora #0
        ; A30D BNE loc_A303
        bne loc_A303
        ; A30F LDA pl_action
        lda pl_action
        ; A312 CMPA #$06
        cmp #<($06)
        ; A314 BNE loc_A325
        bne loc_A325
        ; A316 JSR boss_side_of_player
        jsr boss_side_of_player
        ; A319 EORB #$01
        lda rB
        eor #<($01)
        sta rB
        ; A31B LSLB 
        asl rB
        ; A31C CMPB pl_facing
        ldx rB
        cpx pl_facing
        ; A31F BNE loc_A325
        bne loc_A325
        ; A321 LDA #$02
        lda #<($02)
        ; A323 BRA loc_A34B
        bra loc_A34B
loc_A325:
        ; A325 LDA pl_airborne
        lda pl_airborne
        ; A328 BEQ loc_A373
        jeq loc_A373
        ; A32A JSR boss_side_of_player
        jsr boss_side_of_player
        ; A32D LDA pl_action
        lda pl_action
        ; A330 TSTB 
        ldx rB
        ; A331 BEQ loc_A33B
        beq loc_A33B
        ; A333 CMPA #$04
        cmp #<($04)
        ; A335 BNE loc_A343
        bne loc_A343
        ; A337 BRA loc_A33F
        bra loc_A33F
        ; A339 BRA loc_A34B
        bra loc_A34B
loc_A33B:
        ; A33B CMPA #$05
        cmp #<($05)
        ; A33D BNE loc_A343
        bne loc_A343
loc_A33F:
        ; A33F LDA #$03
        lda #<($03)
        ; A341 BRA loc_A34B
        bra loc_A34B
loc_A343:
        ; A343 CMPA #$03
        cmp #<($03)
        ; A345 BNE loc_A373
        bne loc_A373
        ; A347 LDA #$04
        lda #<($04)
        ; A349 BRA loc_A34B
        bra loc_A34B
loc_A34B:
        ; A34B LDU #boss_counter_range_tbl
        ldx #<(boss_counter_range_tbl-80)
        stx rRU
        ldx #>(boss_counter_range_tbl-80)
        stx rRU+1
loc_A34E:
        ; A34E CMPA <<2,U
        ldy #82
        cmp (rRU),y
        ; A350 BNE loc_A36F
        bne loc_A36F
        ; A352 LDB <<-$0C,X
        ldy #68
        tax
        lda (rRX),y
        sta rB
        sax
        ; A354 SUBB #$07
        tax
        lda rB
        sec
        sbc #<($07)
        sta rB
        sax
        ; A356 SUBB pl_x
        tax
        lda rB
        sec
        sbc pl_x
        sta rB
        sax
        ; A359 BCC loc_A35C
        bcs loc_A35C
        ; A35B NEGB 
        tax
        lda rB
        eor #$FF
        inc a
        sta rB
        sax
loc_A35C:
        ; A35C CMPB ,U
        ldy #80
        tax
        lda rB
        cmp (rRU),y
        sax
        ; A35E BCS loc_A373
        bcc loc_A373
        ; A360 CMPB <<1,U
        ldy #81
        tax
        lda rB
        cmp (rRU),y
        sax
        ; A362 BHI loc_A373
        beq L242_
        bcs loc_A373
L242_:
        ; A364 LDB <frame_count_lo
        ldx frame_count_lo
        stx rB
        ; A366 ANDB #$01
        tax
        lda rB
        and #<($01)
        sta rB
        sax
        ; A368 BNE loc_A373
        bne loc_A373
        ; A36A STA <<-$0F,X
        ldy #65
        sta (rRX),y
        ; A36C CLR <<2,X
        ldy #82
        cla
        sta (rRX),y
        ; A36E RTS 
        rts
loc_A36F:
        ; A36F LEAU <<3,U
        tax
        clc
        lda rRU
        adc #3
        sta rRU
        bcc L243_
        inc rRU+1
L243_:
        txa
        ; A371 BRA loc_A34E
        bra loc_A34E
loc_A373:
        ; A373 LDA #$06
        lda #<($06)
        ; A375 STA <tmp_50
        sta tmp_50
        ; A377 LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; A379 SUBA #$08
        sec
        sbc #<($08)
        ; A37B SUBA pl_x
        sec
        sbc pl_x
        ; A37E BCC loc_A381
        bcs loc_A381
        ; A380 NEGA 
        eor #$FF
        inc a
loc_A381:
        ; A381 LDU #boss_action_range_tbl
        ldx #<(boss_action_range_tbl-80)
        stx rRU
        ldx #>(boss_action_range_tbl-80)
        stx rRU+1
loc_A384:
        ; A384 CMPA ,U
        ldy #80
        cmp (rRU),y
        ; A386 BCS loc_A390
        bcc loc_A390
        ; A388 CMPA <<1,U
        ldy #81
        cmp (rRU),y
        ; A38A BHI loc_A390
        beq L244_
        bcs loc_A390
L244_:
        ; A38C LDA <<2,U
        ldy #82
        lda (rRU),y
        ; A38E BRA loc_A397
        bra loc_A397
loc_A390:
        ; A390 LEAU <<3,U
        tax
        clc
        lda rRU
        adc #3
        sta rRU
        bcc L245_
        inc rRU+1
L245_:
        txa
        ; A392 DEC <tmp_50
        dec tmp_50
        ; A394 BNE loc_A384
        bne loc_A384
        ; A396 RTS 
        rts
loc_A397:
        ; A397 LDB <difficulty
        ldx difficulty
        stx rB
        ; A399 COMB 
        tax
        lda rB
        eor #$FF
        sta rB
        sax
        ; A39A ANDB #$1F
        tax
        lda rB
        and #<($1F)
        sta rB
        sax
        ; A39C ADDB #$07
        tax
        lda rB
        clc
        adc #<($07)
        sta rB
        sax
        ; A39E CMPB <<-5,X
        ldy #75
        tax
        lda rB
        cmp (rRX),y
        sax
        ; A3A0 BHI loc_A3BF
        beq L246_
        bcs loc_A3BF
L246_:
        ; A3A2 CMPA #$09
        cmp #<($09)
        ; A3A4 BNE loc_A3BB
        bne loc_A3BB
        ; A3A6 LDB <stage_in_loop
        ldx stage_in_loop
        stx rB
        ; A3A8 CMPB #$02
        ldx rB
        cpx #<($02)
        ; A3AA BEQ loc_A3B8
        beq loc_A3B8
        ; A3AC CMPB #$04
        ldx rB
        cpx #<($04)
        ; A3AE BEQ loc_A3B8
        beq loc_A3B8
        ; A3B0 CMPB #$03
        ldx rB
        cpx #<($03)
        ; A3B2 BEQ loc_A3C0
        beq loc_A3C0
        ; A3B4 LDA #$0A
        lda #<($0A)
        ; A3B6 BRA loc_A3BB
        bra loc_A3BB
loc_A3B8:
        ; A3B8 CLR shot0_pending
        stz shot0_pending
loc_A3BB:
        ; A3BB STA <<-$0F,X
        ldy #65
        sta (rRX),y
        ; A3BD CLR <<2,X
        ldy #82
        cla
        sta (rRX),y
loc_A3BF:
        ; A3BF RTS 
        rts
loc_A3C0:
        ; A3C0 LDA #$0B
        lda #<($0B)
        ; A3C2 CLR shot0_pending
        stz shot0_pending
        ; A3C5 BRA loc_A3B8
        bra loc_A3B8
boss_flash_last_hit:
        ; A3C7 LDX #boss_ctl_ix
        ldx #<(boss_ctl_ix-80)
        stx rRX
        ldx #>(boss_ctl_ix-80)
        stx rRX+1
        ; A3CA LDA <<4,X
        ldy #84
        lda (rRX),y
        ; A3CC CMPA #$04
        cmp #<($04)
        ; A3CE BNE loc_A3F6
        bne loc_A3F6
        ; A3D0 LDB <<-7,X
        ldy #73
        lda (rRX),y
        sta rB
        ; A3D2 ANDB #$F0
        lda rB
        and #<($F0)
        sta rB
        ; A3D4 LDA <frame_count_lo
        lda frame_count_lo
        ; A3D6 ANDA #$02
        and #<($02)
        ; A3D8 BNE loc_A3DC
        bne loc_A3DC
        ; A3DA ORB #$02
        lda rB
        ora #<($02)
        sta rB
loc_A3DC:
        ; A3DC STB <<-7,X
        ldy #73
        lda rB
        sta (rRX),y
        ; A3DE STB <$19,X
        ldy #105
        lda rB
        sta (rRX),y
        ; A3E1 STB <$39,X
        ldy #137
        lda rB
        sta (rRX),y
        ; A3E4 STB <-$27,X
        ldy #41
        lda rB
        sta (rRX),y
        ; A3E7 STB <-$47,X
        ldy #9
        lda rB
        sta (rRX),y
        ; A3EA LDA <<-$0F,X
        ldy #65
        lda (rRX),y
        ; A3EC CMPA #$0B
        cmp #<($0B)
        ; A3EE BNE loc_A3F6
        bne loc_A3F6
        ; A3F0 STB spr3300_attr
        ldx rB
        stx spr3300_attr
        ; A3F3 STB spr3340_attr
        ldx rB
        stx spr3340_attr
loc_A3F6:
        ; A3F6 RTS 
        rts
