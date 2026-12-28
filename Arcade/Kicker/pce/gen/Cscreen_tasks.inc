task_clear_screen:
        ; 6EAE LDX #scroll_row_vram_tbl
        ldx #<(scroll_row_vram_tbl-80)
        stx rRX
        ldx #>(scroll_row_vram_tbl-80)
        stx rRX+1
        ; 6EB1 LDA <camera_x_lo
        lda camera_x_lo
        ; 6EB3 LSRA 
        lsr a
        ; 6EB4 LSRA 
        lsr a
        ; 6EB5 ANDA #$FE
        and #<($FE)
        ; 6EB7 LDX A,X
        tax
        clc
        adc #81
        tay
        txa
        lda (rRX),y
        sec
        sbc #80
        sta rT
        dey
        lda (rRX),y
        sbc #0
        sta rRX+1
        lda rT
        sta rRX
        ; 6EB9 LEAX <<-4,X
        tax
        sec
        lda rRX
        sbc #4
        sta rRX
        bcs L61_
        dec rRX+1
L61_:
        txa
        ; 6EBB LDA #$20
        lda #<($20)
        ; 6EBD STA <task_tmp_6D
        sta task_tmp_6D
loc_6EBF:
        ; 6EBF LDA #$20
        lda #<($20)
        ; 6EC1 STA <task_tmp_6C
        sta task_tmp_6C
        ; 6EC3 LDA #$10
        lda #<($10)
loc_6EC5:
        ; 6EC5 STB >-$400,X
        ldy #80
        tax
        lda rB
        phx
        jsr vput4X
        plx
        sax
        ; 6EC9 STA ,X+
        ldy #80
        jsr vputX
        inc rRX
        bne L62_
        inc rRX+1
L62_:
        ; 6ECB CMPX #$4000
        ldx rRX+1
        cpx #>($4000-80)
        bne L63_
        ldx rRX
        cpx #<($4000-80)
L63_:
        ; 6ECE BNE loc_6ED3
        bne loc_6ED3
        ; 6ED0 LDX #VIDEORAM
        ldx #<(VIDEORAM-80)
        stx rRX
        ldx #>(VIDEORAM-80)
        stx rRX+1
loc_6ED3:
        ; 6ED3 DEC <task_tmp_6C
        dec task_tmp_6C
        ; 6ED5 BNE loc_6EC5
        bne loc_6EC5
        ; 6ED7 DEC <task_tmp_6D
        dec task_tmp_6D
        ; 6ED9 BNE loc_6EBF
        bne loc_6EBF
        ; 6EDB LDD #$38FF
        ldx #<($38FF)
        stx rB
        lda #>($38FF)
        ; 6EDE STA <camera_x_lo
        sta camera_x_lo
        ; 6EE0 STB <scroll_y
        ldx rB
        stx scroll_y
        ; 6EE2 STB IO_SCROLL
        ; 6EE5 LDA <game_active
        lda game_active
        ; 6EE7 BNE loc_6EF3
        bne loc_6EF3
        ; 6EE9 LDA <attract_state
        lda attract_state
        ; 6EEB CMPA #$01
        cmp #<($01)
        ; 6EED BEQ loc_6F48
        jeq loc_6F48
        ; 6EEF CMPA #$04
        cmp #<($04)
        ; 6EF1 BEQ loc_6F48
        jeq loc_6F48
loc_6EF3:
        ; 6EF3 LDB #$00
        stz rB
        ; 6EF5 LDY #msg_score_headers
        ldx #<(msg_score_headers-80)
        stx rRY
        ldx #>(msg_score_headers-80)
        stx rRY+1
        ; 6EF9 LDX #vram_3FA0
        ldx #<(vram_3FA0-80)
        stx rRX
        ldx #>(vram_3FA0-80)
        stx rRX+1
        ; 6EFC BSR print_string_attr_b
        jsr print_string_attr_b
        ; 6EFE LDB #$00
        stz rB
        ; 6F00 LDU #score
        ldx #<(score-80)
        stx rRU
        ldx #>(score-80)
        stx rRU+1
        ; 6F03 TST <cur_player
        ldx cur_player
        ; 6F05 BEQ loc_6F0A
        beq loc_6F0A
        ; 6F07 LDU #other_player_score
        ldx #<(other_player_score-80)
        stx rRU
        ldx #>(other_player_score-80)
        stx rRU+1
loc_6F0A:
        ; 6F0A LDX #vram_3F60
        ldx #<(vram_3F60-80)
        stx rRX
        ldx #>(vram_3F60-80)
        stx rRX+1
        ; 6F0D JSR draw_score_6digits
        jsr draw_score_6digits
        ; 6F10 LDB #$00
        stz rB
        ; 6F12 LDX #vram_3E60
        ldx #<(vram_3E60-80)
        stx rRX
        ldx #>(vram_3E60-80)
        stx rRX+1
        ; 6F15 BSR print_string_attr_b
        jsr print_string_attr_b
        ; 6F17 LDB #$00
        stz rB
        ; 6F19 LDU #hi_score
        ldx #<(hi_score-80)
        stx rRU
        ldx #>(hi_score-80)
        stx rRU+1
        ; 6F1C LDX #vram_3E20
        ldx #<(vram_3E20-80)
        stx rRX
        ldx #>(vram_3E20-80)
        stx rRX+1
        ; 6F1F JSR draw_score_6digits
        jsr draw_score_6digits
        ; 6F22 TST <game_active
        ldx game_active
        ; 6F24 BEQ loc_6F2A
        beq loc_6F2A
        ; 6F26 LDA <two_player_game
        lda two_player_game
        ; 6F28 STA <show_2p_score
        sta show_2p_score
loc_6F2A:
        ; 6F2A TST <show_2p_score
        ldx show_2p_score
        ; 6F2C BEQ loc_6F48
        beq loc_6F48
        ; 6F2E LDB #$00
        stz rB
        ; 6F30 LDX #vram_3D20
        ldx #<(vram_3D20-80)
        stx rRX
        ldx #>(vram_3D20-80)
        stx rRX+1
        ; 6F33 JSR print_string_attr_b
        jsr print_string_attr_b
        ; 6F36 LDB #$00
        stz rB
        ; 6F38 LDU #score
        ldx #<(score-80)
        stx rRU
        ldx #>(score-80)
        stx rRU+1
        ; 6F3B TST <cur_player
        ldx cur_player
        ; 6F3D BNE loc_6F42
        bne loc_6F42
        ; 6F3F LDU #other_player_score
        ldx #<(other_player_score-80)
        stx rRU
        ldx #>(other_player_score-80)
        stx rRU+1
loc_6F42:
        ; 6F42 LDX #vram_3CE0
        ldx #<(vram_3CE0-80)
        stx rRX
        ldx #>(vram_3CE0-80)
        stx rRX+1
        ; 6F45 JSR draw_score_6digits
        jsr draw_score_6digits
loc_6F48:
        ; 6F48 CLR <screen_busy
        stz screen_busy
        ; 6F4A RTS 
        rts
print_string_attr_b:
        ; 6F4B LDA ,Y+
        ldy #80
        lda (rRY),y
        inc rRY
        bne L64_
        inc rRY+1
L64_:
        ; 6F4D CMPA #$3F
        cmp #<($3F)
        ; 6F4F BEQ loc_6F5E
        beq loc_6F5E
        ; 6F51 SUBA #$30
        sec
        sbc #<($30)
        ; 6F53 STA ,X
        ldy #80
        jsr vputX
        ; 6F55 STB >-$400,X
        ldy #80
        tax
        lda rB
        phx
        jsr vput4X
        plx
        sax
        ; 6F59 LEAX <-$20,X
        tax
        sec
        lda rRX
        sbc #32
        sta rRX
        bcs L65_
        dec rRX+1
L65_:
        txa
        ; 6F5C BRA print_string_attr_b
        bra print_string_attr_b
loc_6F5E:
        ; 6F5E RTS 
        rts
task_print_string:
        ; 6F5F LSLB 
        asl rB
        ; 6F60 BCS erase_string
        jcs erase_string
        ; 6F62 BMI defer_string
        jmi defer_string
        ; 6F64 ANDB #$7F
        lda rB
        and #<($7F)
        sta rB
        ; 6F66 LDX #msg_ptr_tbl
        ldx #<(msg_ptr_tbl-80)
        stx rRX
        ldx #>(msg_ptr_tbl-80)
        stx rRX+1
        ; 6F69 LDU B,X
        tax
        lda rB
        clc
        adc #81
        tay
        txa
        lda (rRX),y
        sec
        sbc #80
        sta rRU
        dey
        lda (rRX),y
        sbc #0
        sta rRU+1
        ; 6F6B LDA <text_attr
        lda text_attr
loc_6F6D:
        ; 6F6D LDX ,U++
        ldy #81
        tax
        lda (rRU),y
        sec
        sbc #80
        sta rT
        dey
        lda (rRU),y
        sbc #0
        sta rRX+1
        lda rT
        sta rRX
        sax
        tax
        clc
        lda rRU
        adc #2
        sta rRU
        bcc L66_
        inc rRU+1
L66_:
        txa
print_string_body:
        ; 6F6F LDB ,U+
        ldy #80
        tax
        lda (rRU),y
        sta rB
        sax
        inc rRU
        bne L67_
        inc rRU+1
L67_:
        ldx rB
        ; 6F71 BEQ loc_6F83
        beq loc_6F83
        ; 6F73 CMPB #$3F
        ldx rB
        cpx #<($3F)
        ; 6F75 BEQ loc_6FB3
        jeq loc_6FB3
        ; 6F77 CMPB #$2F
        ldx rB
        cpx #<($2F)
        ; 6F79 BEQ loc_6F6D
        beq loc_6F6D
        ; 6F7B SUBB #$30
        tax
        lda rB
        sec
        sbc #<($30)
        sta rB
        sax
        ; 6F7D STA >-$400,X
        ldy #80
        jsr vput4X
        ; 6F81 STB ,X
        ldy #80
        tax
        lda rB
        phx
        jsr vputX
        plx
        sax
loc_6F83:
        ; 6F83 LEAX <-$20,X
        tax
        sec
        lda rRX
        sbc #32
        sta rRX
        bcs L68_
        dec rRX+1
L68_:
        txa
        ; 6F86 CMPX #$3C00
        ldx rRX+1
        cpx #>($3C00-80)
        bne L69_
        ldx rRX
        cpx #<($3C00-80)
L69_:
        ; 6F89 BCC print_string_body
        bcs print_string_body
        ; 6F8B LEAX >$400,X
        tax
        clc
        lda rRX
        adc #<(1024)
        sta rRX
        lda rRX+1
        adc #>(1024)
        sta rRX+1
        txa
        ; 6F8F BRA print_string_body
        bra print_string_body
erase_string:
        ; 6F91 LDX #msg_ptr_tbl
        ldx #<(msg_ptr_tbl-80)
        stx rRX
        ldx #>(msg_ptr_tbl-80)
        stx rRX+1
        ; 6F94 LDU B,X
        tax
        lda rB
        clc
        adc #81
        tay
        txa
        lda (rRX),y
        sec
        sbc #80
        sta rRU
        dey
        lda (rRX),y
        sbc #0
        sta rRU+1
        ; 6F96 LDA <text_attr
        lda text_attr
loc_6F98:
        ; 6F98 LDX ,U++
        ldy #81
        tax
        lda (rRU),y
        sec
        sbc #80
        sta rT
        dey
        lda (rRU),y
        sbc #0
        sta rRX+1
        lda rT
        sta rRX
        sax
        tax
        clc
        lda rRU
        adc #2
        sta rRU
        bcc L71_
        inc rRU+1
L71_:
        txa
loc_6F9A:
        ; 6F9A LDB ,U+
        ldy #80
        tax
        lda (rRU),y
        sta rB
        sax
        inc rRU
        bne L72_
        inc rRU+1
L72_:
        ldx rB
        ; 6F9C BEQ loc_6FAE
        beq loc_6FAE
        ; 6F9E CMPB #$3F
        ldx rB
        cpx #<($3F)
        ; 6FA0 BEQ loc_6FB3
        beq loc_6FB3
        ; 6FA2 CMPB #$2F
        ldx rB
        cpx #<($2F)
        ; 6FA4 BEQ loc_6F98
        beq loc_6F98
        ; 6FA6 LDB #$10
        ldx #<($10)
        stx rB
        ; 6FA8 STB ,X
        ldy #80
        tax
        lda rB
        phx
        jsr vputX
        plx
        sax
        ; 6FAA STA >-$400,X
        ldy #80
        jsr vput4X
loc_6FAE:
        ; 6FAE LEAX <-$20,X
        tax
        sec
        lda rRX
        sbc #32
        sta rRX
        bcs L73_
        dec rRX+1
L73_:
        txa
        ; 6FB1 BRA loc_6F9A
        bra loc_6F9A
loc_6FB3:
        ; 6FB3 RTS 
        rts
defer_string:
        ; 6FB4 LDA #$01
        lda #<($01)
        ; 6FB6 STA <pending_text_flag
        sta pending_text_flag
        ; 6FB8 LDX #msg_ptr_tbl
        ldx #<(msg_ptr_tbl-80)
        stx rRX
        ldx #>(msg_ptr_tbl-80)
        stx rRX+1
        ; 6FBB ANDB #$7F
        lda rB
        and #<($7F)
        sta rB
        ; 6FBD LDU B,X
        tax
        lda rB
        clc
        adc #81
        tay
        txa
        lda (rRX),y
        sec
        sbc #80
        sta rRU
        dey
        lda (rRX),y
        sbc #0
        sta rRU+1
        ; 6FBF LDX ,U++
        ldy #81
        lda (rRU),y
        sec
        sbc #80
        sta rT
        dey
        lda (rRU),y
        sbc #0
        sta rRX+1
        lda rT
        sta rRX
        tax
        clc
        lda rRU
        adc #2
        sta rRU
        bcc L74_
        inc rRU+1
L74_:
        txa
        ; 6FC1 STX <pending_text_vram
        clc
        lda rRX
        adc #80
        sta pending_text_vram+1
        lda rRX+1
        adc #0
        sta pending_text_vram
        ; 6FC3 STU <pending_text_ptr
        clc
        lda rRU
        adc #80
        sta pending_text_ptr+1
        lda rRU+1
        adc #0
        sta pending_text_ptr
        ; 6FC5 RTS 
        rts
task_set_text_attr:
        ; 6FC6 STB <text_attr
        ldx rB
        stx text_attr
        ; 6FC8 RTS 
        rts
task_set_digit_attr:
        ; 6FC9 STB <digit_attr
        ldx rB
        stx digit_attr
        ; 6FCB RTS 
        rts
task_add_score:
        ; 6FCC LDA <game_active
        lda game_active
        ; 6FCE BEQ loc_7030
        jeq loc_7030
        ; 6FD0 LSLB 
        asl rB
        ; 6FD1 LDY #score_value_ptr_tbl
        ldx #<(score_value_ptr_tbl-80)
        stx rRY
        ldx #>(score_value_ptr_tbl-80)
        stx rRY+1
        ; 6FD5 LDX #stage_timer
        ldx #<(stage_timer-80)
        stx rRX
        ldx #>(stage_timer-80)
        stx rRX+1
        ; 6FD8 LDY B,Y
        tax
        lda rB
        clc
        adc #81
        tay
        txa
        lda (rRY),y
        sec
        sbc #80
        sta rT
        dey
        lda (rRY),y
        sbc #0
        sta rRY+1
        lda rT
        sta rRY
        ; 6FDB LDA ,-X
        ldx rRX
        bne L75_
        dec rRX+1
L75_:
        dec rRX
        ldy #80
        lda (rRX),y
        ; 6FDD ADDA ,-Y
        ldx rRY
        bne L76_
        dec rRY+1
L76_:
        dec rRY
        ldy #80
        sed
        clc
        adc (rRY),y
        cld
        ; 6FDF DAA 
        ; 6FE0 STA ,X
        ldy #80
        sta (rRX),y
        ; 6FE2 LDA ,-X
        ldx rRX
        bne L77_
        dec rRX+1
L77_:
        dec rRX
        ldy #80
        lda (rRX),y
        ; 6FE4 ADCA ,-Y
        ldx rRY
        bne L78_
        dec rRY+1
L78_:
        dec rRY
        ldy #80
        sed
        adc (rRY),y
        cld
        ; 6FE6 DAA 
        ; 6FE7 STA ,X
        ldy #80
        sta (rRX),y
        ; 6FE9 LDA ,-X
        ldx rRX
        bne L79_
        dec rRX+1
L79_:
        dec rRX
        ldy #80
        lda (rRX),y
        ; 6FEB ADCA ,-Y
        ldx rRY
        bne L80_
        dec rRY+1
L80_:
        dec rRY
        ldy #80
        sed
        adc (rRY),y
        cld
        ; 6FED DAA 
        ; 6FEE STA ,X
        ldy #80
        sta (rRX),y
        ; 6FF0 LDA ,-X
        ldx rRX
        bne L81_
        dec rRX+1
L81_:
        dec rRX
        ldy #80
        lda (rRX),y
        ; 6FF2 ADCA ,-Y
        ldx rRY
        bne L82_
        dec rRY+1
L82_:
        dec rRY
        ldy #80
        sed
        adc (rRY),y
        cld
        ; 6FF4 DAA 
        ; 6FF5 STA ,X
        ldy #80
        sta (rRX),y
        ; 6FF7 LDD ,X
        ldy #81
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 6FF9 CMPD <hi_score
        cmp hi_score
        bne L83_
        ldx rB
        cpx hi_score+1
L83_:
        ; 6FFC BHI loc_7007
        beq L84_
        bcs loc_7007
L84_:
        ; 6FFE BCS loc_701C
        bcc loc_701C
        ; 7000 LDD <<2,X
        ldy #83
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 7002 CMPD <hi_score_2
        cmp hi_score_2
        bne L85_
        ldx rB
        cpx hi_score_2+1
L85_:
        ; 7005 BCS loc_701C
        bcc loc_701C
loc_7007:
        ; 7007 LDU #hi_score
        ldx #<(hi_score-80)
        stx rRU
        ldx #>(hi_score-80)
        stx rRU+1
        ; 700A LDD ,X
        ldy #81
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 700C STD ,U
        ldy #80
        sta (rRU),y
        iny
        lda rB
        sta (rRU),y
        ; 700E LDD <<2,X
        ldy #83
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 7010 STD <<2,U
        ldy #82
        sta (rRU),y
        iny
        lda rB
        sta (rRU),y
        ; 7012 LDB #$00
        stz rB
        ; 7014 LDU #hi_score
        ldx #<(hi_score-80)
        stx rRU
        ldx #>(hi_score-80)
        stx rRU+1
        ; 7017 LDX #vram_3E20
        ldx #<(vram_3E20-80)
        stx rRX
        ldx #>(vram_3E20-80)
        stx rRX+1
        ; 701A BSR draw_score_6digits
        jsr draw_score_6digits
loc_701C:
        ; 701C LDX #vram_3F60
        ldx #<(vram_3F60-80)
        stx rRX
        ldx #>(vram_3F60-80)
        stx rRX+1
        ; 701F LDU #score
        ldx #<(score-80)
        stx rRU
        ldx #>(score-80)
        stx rRU+1
        ; 7022 LDB #$00
        stz rB
        ; 7024 TST <cur_player
        ldx cur_player
        ; 7026 BEQ loc_702D
        beq loc_702D
        ; 7028 LDX #vram_3CE0
        ldx #<(vram_3CE0-80)
        stx rRX
        ldx #>(vram_3CE0-80)
        stx rRX+1
        ; 702B LDB #$00
        stz rB
loc_702D:
        ; 702D JMP draw_score_6digits
        bra draw_score_6digits
loc_7030:
        ; 7030 RTS 
        rts
draw_score_6digits:
        ; 7031 TST ,U
        ldy #80
        lda (rRU),y
        ; 7033 BNE loc_709E
        jne loc_709E
        ; 7035 BRA loc_7050
        bra loc_7050
draw_bcd_8digits:
        ; 7037 LDA ,U
        ldy #80
        lda (rRU),y
        ; 7039 LSRA 
        lsr a
        ; 703A LSRA 
        lsr a
        ; 703B LSRA 
        lsr a
        ; 703C LSRA 
        lsr a
        ; 703D ANDA #$0F
        and #<($0F)
        ; 703F BNE loc_708E
        bne loc_708E
        ; 7041 LDA #$10
        lda #<($10)
        ; 7043 LBSR put_digit
        jsr put_digit
        ; 7046 LDA ,U
        ldy #80
        lda (rRU),y
        ; 7048 ANDA #$0F
        and #<($0F)
        ; 704A BNE loc_7098
        bne loc_7098
        ; 704C LDA #$10
        lda #<($10)
        ; 704E BSR put_digit
        jsr put_digit
loc_7050:
        ; 7050 LDA <<1,U
        ldy #81
        lda (rRU),y
        ; 7052 LSRA 
        lsr a
        ; 7053 LSRA 
        lsr a
        ; 7054 LSRA 
        lsr a
        ; 7055 LSRA 
        lsr a
        ; 7056 ANDA #$0F
        and #<($0F)
        ; 7058 BNE loc_709E
        bne loc_709E
        ; 705A LDA #$10
        lda #<($10)
        ; 705C BSR put_digit
        jsr put_digit
        ; 705E LDA <<1,U
        ldy #81
        lda (rRU),y
        ; 7060 ANDA #$0F
        and #<($0F)
        ; 7062 BNE loc_70A8
        bne loc_70A8
        ; 7064 LDA #$10
        lda #<($10)
        ; 7066 BSR put_digit
        jsr put_digit
        ; 7068 LDA <<2,U
        ldy #82
        lda (rRU),y
        ; 706A LSRA 
        lsr a
        ; 706B LSRA 
        lsr a
        ; 706C LSRA 
        lsr a
        ; 706D LSRA 
        lsr a
        ; 706E ANDA #$0F
        and #<($0F)
        ; 7070 BNE loc_70AE
        bne loc_70AE
        ; 7072 LDA #$10
        lda #<($10)
        ; 7074 BSR put_digit
        jsr put_digit
        ; 7076 LDA <<2,U
        ldy #82
        lda (rRU),y
        ; 7078 ANDA #$0F
        and #<($0F)
        ; 707A BNE loc_70B8
        bne loc_70B8
        ; 707C LDA #$10
        lda #<($10)
        ; 707E BSR put_digit
        jsr put_digit
        ; 7080 LDA <<3,U
        ldy #83
        lda (rRU),y
        ; 7082 LSRA 
        lsr a
        ; 7083 LSRA 
        lsr a
        ; 7084 LSRA 
        lsr a
        ; 7085 LSRA 
        lsr a
        ; 7086 ANDA #$0F
        and #<($0F)
        ; 7088 BNE loc_70BE
        bne loc_70BE
        ; 708A LDA #$10
        lda #<($10)
        ; 708C BRA loc_70C6
        bra loc_70C6
loc_708E:
        ; 708E LDA ,U
        ldy #80
        lda (rRU),y
        ; 7090 LSRA 
        lsr a
        ; 7091 LSRA 
        lsr a
        ; 7092 LSRA 
        lsr a
        ; 7093 LSRA 
        lsr a
        ; 7094 ANDA #$0F
        and #<($0F)
        ; 7096 BSR put_digit
        jsr put_digit
loc_7098:
        ; 7098 LDA ,U
        ldy #80
        lda (rRU),y
        ; 709A ANDA #$0F
        and #<($0F)
        ; 709C BSR put_digit
        jsr put_digit
loc_709E:
        ; 709E LDA <<1,U
        ldy #81
        lda (rRU),y
        ; 70A0 LSRA 
        lsr a
        ; 70A1 LSRA 
        lsr a
        ; 70A2 LSRA 
        lsr a
        ; 70A3 LSRA 
        lsr a
        ; 70A4 ANDA #$0F
        and #<($0F)
        ; 70A6 BSR put_digit
        jsr put_digit
loc_70A8:
        ; 70A8 LDA <<1,U
        ldy #81
        lda (rRU),y
        ; 70AA ANDA #$0F
        and #<($0F)
        ; 70AC BSR put_digit
        jsr put_digit
loc_70AE:
        ; 70AE LDA <<2,U
        ldy #82
        lda (rRU),y
        ; 70B0 LSRA 
        lsr a
        ; 70B1 LSRA 
        lsr a
        ; 70B2 LSRA 
        lsr a
        ; 70B3 LSRA 
        lsr a
        ; 70B4 ANDA #$0F
        and #<($0F)
        ; 70B6 BSR put_digit
        jsr put_digit
loc_70B8:
        ; 70B8 LDA <<2,U
        ldy #82
        lda (rRU),y
        ; 70BA ANDA #$0F
        and #<($0F)
        ; 70BC BSR put_digit
        jsr put_digit
loc_70BE:
        ; 70BE LDA <<3,U
        ldy #83
        lda (rRU),y
        ; 70C0 LSRA 
        lsr a
        ; 70C1 LSRA 
        lsr a
        ; 70C2 LSRA 
        lsr a
        ; 70C3 LSRA 
        lsr a
        ; 70C4 ANDA #$0F
        and #<($0F)
loc_70C6:
        ; 70C6 BSR put_digit
        jsr put_digit
        ; 70C8 LDA <<3,U
        ldy #83
        lda (rRU),y
        ; 70CA ANDA #$0F
        and #<($0F)
put_digit:
        ; 70CC STB >-$400,X
        ldy #80
        tax
        lda rB
        phx
        jsr vput4X
        plx
        sax
        ; 70D0 STA ,X
        ldy #80
        jsr vputX
        ; 70D2 LEAX <-$20,X
        tax
        sec
        lda rRX
        sbc #32
        sta rRX
        bcs L86_
        dec rRX+1
L86_:
        txa
        ; 70D5 RTS 
        rts
task_reset_score:
        ; 70D6 LSLB 
        asl rB
        ; 70D7 LDY #score_clear_tbl
        ldx #<(score_clear_tbl-80)
        stx rRY
        ldx #>(score_clear_tbl-80)
        stx rRY+1
        ; 70DB JMP [B,Y]
        lda rB
        clc
        adc #80
        tay
        lda (rRY),y
        sta rJ+1
        iny
        lda (rRY),y
        sta rJ
        jmp (rJ+$2000)
reset_current_score:
        ; 70DD LDX #score
        ldx #<(score-80)
        stx rRX
        ldx #>(score-80)
        stx rRX+1
        ; 70E0 TST <cur_player
        ldx cur_player
        ; 70E2 BEQ loc_70E7
        beq loc_70E7
        ; 70E4 LDX #other_score_end
        ldx #<(other_score_end-80)
        stx rRX
        ldx #>(other_score_end-80)
        stx rRX+1
loc_70E7:
        ; 70E7 BRA clear_4_bytes
        bra clear_4_bytes
reset_other_score:
        ; 70E9 LDX #other_score_end
        ldx #<(other_score_end-80)
        stx rRX
        ldx #>(other_score_end-80)
        stx rRX+1
        ; 70EC TST <cur_player
        ldx cur_player
        ; 70EE BEQ loc_70F3
        beq loc_70F3
        ; 70F0 LDX #score
        ldx #<(score-80)
        stx rRX
        ldx #>(score-80)
        stx rRX+1
loc_70F3:
        ; 70F3 BRA clear_4_bytes
        bra clear_4_bytes
reset_hi_score:
        ; 70F5 LDX #hi_score
        ldx #<(hi_score-80)
        stx rRX
        ldx #>(hi_score-80)
        stx rRX+1
        ; 70F8 BRA clear_4_bytes
        bra clear_4_bytes
reset_all_scores:
        ; 70FA BSR reset_current_score
        jsr reset_current_score
        ; 70FC BSR reset_other_score
        jsr reset_other_score
        ; 70FE BRA reset_hi_score
        bra reset_hi_score
clear_4_bytes:
        ; 7100 CLR ,X+
        ldy #80
        cla
        sta (rRX),y
        inc rRX
        bne L87_
        inc rRX+1
L87_:
        ; 7102 CLR ,X+
        ldy #80
        cla
        sta (rRX),y
        inc rRX
        bne L88_
        inc rRX+1
L88_:
        ; 7104 CLR ,X+
        ldy #80
        cla
        sta (rRX),y
        inc rRX
        bne L89_
        inc rRX+1
L89_:
        ; 7106 CLR ,X
        ldy #80
        cla
        sta (rRX),y
        ; 7108 RTS 
        rts
task_draw_score:
        ; 7109 TSTB 
        ldx rB
        ; 710A BEQ loc_7114
        beq loc_7114
        ; 710C CMPB #$02
        ldx rB
        cpx #<($02)
        ; 710E BCS loc_7142
        bcc loc_7142
        ; 7110 BEQ loc_7155
        jeq loc_7155
        ; 7112 BRA loc_7136
        bra loc_7136
loc_7114:
        ; 7114 LDU #score
        ldx #<(score-80)
        stx rRU
        ldx #>(score-80)
        stx rRU+1
        ; 7117 TST <cur_player
        ldx cur_player
        ; 7119 BEQ loc_711E
        beq loc_711E
        ; 711B LDU #other_score_end
        ldx #<(other_score_end-80)
        stx rRU
        ldx #>(other_score_end-80)
        stx rRU+1
loc_711E:
        ; 711E LDX #vram_3F60
        ldx #<(vram_3F60-80)
        stx rRX
        ldx #>(vram_3F60-80)
        stx rRX+1
        ; 7121 LDB <digit_attr
        ldx digit_attr
        stx rB
        ; 7123 LBSR draw_bcd_8digits
        jsr draw_bcd_8digits
        ; 7126 LDU #score
        ldx #<(score-80)
        stx rRU
        ldx #>(score-80)
        stx rRU+1
        ; 7129 TST <cur_player
        ldx cur_player
        ; 712B BNE loc_7130
        bne loc_7130
        ; 712D LDU #other_score_end
        ldx #<(other_score_end-80)
        stx rRU
        ldx #>(other_score_end-80)
        stx rRU+1
loc_7130:
        ; 7130 LDX #vram_3CE0
        ldx #<(vram_3CE0-80)
        stx rRX
        ldx #>(vram_3CE0-80)
        stx rRX+1
        ; 7133 LBSR draw_bcd_8digits
        jsr draw_bcd_8digits
loc_7136:
        ; 7136 LDU #hi_score
        ldx #<(hi_score-80)
        stx rRU
        ldx #>(hi_score-80)
        stx rRU+1
        ; 7139 LDX #vram_3E20
        ldx #<(vram_3E20-80)
        stx rRX
        ldx #>(vram_3E20-80)
        stx rRX+1
        ; 713C LDB <digit_attr
        ldx digit_attr
        stx rB
        ; 713E JSR draw_bcd_8digits
        jsr draw_bcd_8digits
        ; 7141 RTS 
        rts
loc_7142:
        ; 7142 LDU #score
        ldx #<(score-80)
        stx rRU
        ldx #>(score-80)
        stx rRU+1
        ; 7145 TST <cur_player
        ldx cur_player
        ; 7147 BEQ loc_714C
        beq loc_714C
        ; 7149 LDU #other_score_end
        ldx #<(other_score_end-80)
        stx rRU
        ldx #>(other_score_end-80)
        stx rRU+1
loc_714C:
        ; 714C LDX #vram_3F60
        ldx #<(vram_3F60-80)
        stx rRX
        ldx #>(vram_3F60-80)
        stx rRX+1
        ; 714F LDB <digit_attr
        ldx digit_attr
        stx rB
        ; 7151 JSR draw_bcd_8digits
        jsr draw_bcd_8digits
        ; 7154 RTS 
        rts
loc_7155:
        ; 7155 LDU #score
        ldx #<(score-80)
        stx rRU
        ldx #>(score-80)
        stx rRU+1
        ; 7158 TST <cur_player
        ldx cur_player
        ; 715A BNE loc_715F
        bne loc_715F
        ; 715C LDU #other_score_end
        ldx #<(other_score_end-80)
        stx rRU
        ldx #>(other_score_end-80)
        stx rRU+1
loc_715F:
        ; 715F LDX #vram_3CE0
        ldx #<(vram_3CE0-80)
        stx rRX
        ldx #>(vram_3CE0-80)
        stx rRX+1
        ; 7162 LDB <digit_attr
        ldx digit_attr
        stx rB
        ; 7164 JSR draw_bcd_8digits
        jsr draw_bcd_8digits
        ; 7167 RTS 
        rts
print_attr_string:
        ; 7207 LDX #cmsg_ptr_tbl
        ldx #<(cmsg_ptr_tbl-80)
        stx rRX
        ldx #>(cmsg_ptr_tbl-80)
        stx rRX+1
        ; 720A LSLB 
        asl rB
        ; 720B BCS loc_722D
        bcs loc_722D
        ; 720D LDU B,X
        tax
        lda rB
        clc
        adc #81
        tay
        txa
        lda (rRX),y
        sec
        sbc #80
        sta rRU
        dey
        lda (rRX),y
        sbc #0
        sta rRU+1
loc_720F:
        ; 720F LDX ,U++
        ldy #81
        lda (rRU),y
        sec
        sbc #80
        sta rT
        dey
        lda (rRU),y
        sbc #0
        sta rRX+1
        lda rT
        sta rRX
        tax
        clc
        lda rRU
        adc #2
        sta rRU
        bcc L90_
        inc rRU+1
L90_:
        txa
        ; 7211 LDB ,U+
        ldy #80
        lda (rRU),y
        sta rB
        inc rRU
        bne L91_
        inc rRU+1
L91_:
loc_7213:
        ; 7213 LDA ,U+
        ldy #80
        lda (rRU),y
        inc rRU
        bne L92_
        inc rRU+1
L92_:
        ora #0
        ; 7215 BEQ loc_7227
        beq loc_7227
        ; 7217 CMPA #$3F
        cmp #<($3F)
        ; 7219 BEQ loc_722C
        beq loc_722C
        ; 721B CMPA #$2F
        cmp #<($2F)
        ; 721D BEQ loc_720F
        beq loc_720F
        ; 721F SUBA #$30
        sec
        sbc #<($30)
        ; 7221 STA ,X
        ldy #80
        jsr vputX
        ; 7223 STB >-$400,X
        ldy #80
        tax
        lda rB
        phx
        jsr vput4X
        plx
        sax
loc_7227:
        ; 7227 LEAX <-$20,X
        tax
        sec
        lda rRX
        sbc #32
        sta rRX
        bcs L93_
        dec rRX+1
L93_:
        txa
        ; 722A BRA loc_7213
        bra loc_7213
loc_722C:
        ; 722C RTS 
        rts
loc_722D:
        ; 722D LDU B,X
        tax
        lda rB
        clc
        adc #81
        tay
        txa
        lda (rRX),y
        sec
        sbc #80
        sta rRU
        dey
        lda (rRX),y
        sbc #0
        sta rRU+1
loc_722F:
        ; 722F LDX ,U++
        ldy #81
        lda (rRU),y
        sec
        sbc #80
        sta rT
        dey
        lda (rRU),y
        sbc #0
        sta rRX+1
        lda rT
        sta rRX
        tax
        clc
        lda rRU
        adc #2
        sta rRU
        bcc L94_
        inc rRU+1
L94_:
        txa
        ; 7231 LDB ,U+
        ldy #80
        lda (rRU),y
        sta rB
        inc rRU
        bne L95_
        inc rRU+1
L95_:
loc_7233:
        ; 7233 LDA ,U+
        ldy #80
        lda (rRU),y
        inc rRU
        bne L96_
        inc rRU+1
L96_:
        ora #0
        ; 7235 BEQ loc_7247
        beq loc_7247
        ; 7237 CMPA #$3F
        cmp #<($3F)
        ; 7239 BEQ loc_722C
        beq loc_722C
        ; 723B CMPA #$2F
        cmp #<($2F)
        ; 723D BEQ loc_722F
        beq loc_722F
        ; 723F LDA #$10
        lda #<($10)
        ; 7241 STA ,X
        ldy #80
        jsr vputX
        ; 7243 STB >-$400,X
        ldy #80
        tax
        lda rB
        phx
        jsr vput4X
        plx
        sax
loc_7247:
        ; 7247 LEAX <-$20,X
        tax
        sec
        lda rRX
        sbc #32
        sta rRX
        bcs L97_
        dec rRX+1
L97_:
        txa
        ; 724A BRA loc_7233
        bra loc_7233
draw_hud_column:
        ; 724C LDX #vram_3D83
        ldx #<(vram_3D83-80)
        stx rRX
        ldx #>(vram_3D83-80)
        stx rRX+1
        ; 724F LDY #status_column_tiles
        ldx #<(status_column_tiles-80)
        stx rRY
        ldx #>(status_column_tiles-80)
        stx rRY+1
        ; 7253 CLRB 
        stz rB
        ; 7254 LDA #$09
        lda #<($09)
        ; 7256 STA <tmp_50
        sta tmp_50
loc_7258:
        ; 7258 LDA ,Y+
        ldy #80
        lda (rRY),y
        inc rRY
        bne L98_
        inc rRY+1
L98_:
        ; 725A STA ,X
        ldy #80
        jsr vputX
        ; 725C STB >-$400,X
        ldy #80
        tax
        lda rB
        phx
        jsr vput4X
        plx
        sax
        ; 7260 LEAX <$20,X
        tax
        clc
        lda rRX
        adc #32
        sta rRX
        bcc L99_
        inc rRX+1
L99_:
        txa
        ; 7263 DEC <tmp_50
        dec tmp_50
        ; 7265 BNE loc_7258
        bne loc_7258
        ; 7267 RTS 
        rts
task_draw_lives:
        ; 72E1 LDX #vram_3FA2
        ldx #<(vram_3FA2-80)
        stx rRX
        ldx #>(vram_3FA2-80)
        stx rRX+1
        ; 72E4 LDB #$08
        ldx #<($08)
        stx rB
        ; 72E6 PSHS B
        ldx rB
        phx
        ; 72E8 LDD #$1010
        ldx #<($1010)
        stx rB
        lda #>($1010)
loc_72EB:
        ; 72EB STD ,X
        ldy #80
        jsr vputX
        ldy #81
        tax
        lda rB
        phx
        jsr vputX
        plx
        sax
        ; 72ED LEAX <-$20,X
        tax
        sec
        lda rRX
        sbc #32
        sta rRX
        bcs L100_
        dec rRX+1
L100_:
        txa
        ; 72F0 DEC ,S
        tsx
        dec $2101+0,x
        ; 72F2 BNE loc_72EB
        bne loc_72EB
        ; 72F4 LEAS <<1,S
        plx
        ; 72F6 LDB <lives
        ldx lives
        stx rB
        ; 72F8 CMPB #$01
        ldx rB
        cpx #<($01)
        ; 72FA BLS loc_7329
        bcc loc_7329
        beq loc_7329
        ; 72FC DECB 
        dec rB
        ; 72FD CMPB #$04
        ldx rB
        cpx #<($04)
        ; 72FF BHI loc_730E
        beq L101_
        bcs loc_730E
L101_:
        ; 7301 PSHS B
        ldx rB
        phx
        ; 7303 LDX #vram_3FA2
        ldx #<(vram_3FA2-80)
        stx rRX
        ldx #>(vram_3FA2-80)
        stx rRX+1
loc_7306:
        ; 7306 BSR draw_life_icon
        jsr draw_life_icon
        ; 7308 DEC ,S
        tsx
        dec $2101+0,x
        ; 730A BNE loc_7306
        bne loc_7306
        ; 730C PULS B,PC
        plx
        stx rB
        rts
loc_730E:
        ; 730E LDX #vram_3FA2
        ldx #<(vram_3FA2-80)
        stx rRX
        ldx #>(vram_3FA2-80)
        stx rRX+1
        ; 7311 BSR draw_life_icon
        jsr draw_life_icon
        ; 7313 LDA <digit_attr
        lda digit_attr
        ; 7315 PSHS U,Y,A
        ldx rRU
        phx
        ldx rRU+1
        phx
        ldx rRY
        phx
        ldx rRY+1
        phx
        pha
        ; 7317 LDA #$00
        lda #<($00)
        ; 7319 STA <digit_attr
        sta digit_attr
        ; 731B LDX #vram_3F62
        ldx #<(vram_3F62-80)
        stx rRX
        ldx #>(vram_3F62-80)
        stx rRX+1
        ; 731E LDB <lives
        ldx lives
        stx rB
        ; 7320 DECB 
        dec rB
        ; 7321 CLRA 
        cla
        ; 7322 JSR draw_number
        jsr draw_number
        ; 7325 PULS A,Y,U
        pla
        plx
        stx rRY+1
        plx
        stx rRY
        plx
        stx rRU+1
        plx
        stx rRU
        ; 7327 STA <digit_attr
        sta digit_attr
loc_7329:
        ; 7329 RTS 
        rts
draw_life_icon:
        ; 732A LDY #$3040
        ldx #<($3040-80)
        stx rRY
        ldx #>($3040-80)
        stx rRY+1
        ; 732E LDD #$0000
        stz rB
        lda #>($0000)
        ; 7331 BSR put_life_icon_column
        jsr put_life_icon_column
        ; 7333 LDY #$3141
        ldx #<($3141-80)
        stx rRY
        ldx #>($3141-80)
        stx rRY+1
        ; 7337 LDD #$0000
        stz rB
        lda #>($0000)
put_life_icon_column:
        ; 733A STY ,X
        jsr vputYX
        ; 733D STD >-$400,X
        ldy #80
        jsr vput4X
        ldy #81
        tax
        lda rB
        phx
        jsr vput4X
        plx
        sax
        ; 7341 LEAX <-$20,X
        tax
        sec
        lda rRX
        sbc #32
        sta rRX
        bcs L102_
        dec rRX+1
L102_:
        txa
        ; 7344 RTS 
        rts
task_draw_credits:
        ; 7345 LDB #$04
        ldx #<($04)
        stx rB
        ; 7347 LDA <free_play
        lda free_play
        ; 7349 LBNE print_attr_string
        jne print_attr_string
        ; 734D CLRB 
        stz rB
        ; 734E JSR print_attr_string
        jsr print_attr_string
        ; 7351 CLRA 
        cla
        clc
        ; 7352 LDB <credits
        ldx credits
        stx rB
        ; 7354 LDX #vram_3CBF
        ldx #<(vram_3CBF-80)
        stx rRX
        ldx #>(vram_3CBF-80)
        stx rRX+1
        ; 7357 JMP draw_number
        jmp draw_number
task_draw_step_number:
        ; 735A LDB #$02
        ldx #<($02)
        stx rB
        ; 735C JSR print_attr_string
        jsr print_attr_string
        ; 735F LDX #vram_3CA1
        ldx #<(vram_3CA1-80)
        stx rRX
        ldx #>(vram_3CA1-80)
        stx rRX+1
        ; 7362 LDA <digit_attr
        lda digit_attr
        ; 7364 STA <task_tmp_6C
        sta task_tmp_6C
        ; 7366 LDA #$00
        lda #<($00)
        ; 7368 STA <digit_attr
        sta digit_attr
        ; 736A LDA #$05
        lda #<($05)
        ; 736C LDB <loop_count
        ldx loop_count
        stx rB
        ; 736E MUL 
        jsr mul8
        ; 736F ADDB <stage_in_loop
        lda rB
        clc
        adc stage_in_loop
        sta rB
        ; 7371 CLRA 
        cla
        ; 7372 ADDD #$0001
        tax
        clc
        lda rB
        adc #<($0001)
        sta rB
        txa
        adc #>($0001)
        ; 7375 PSHS U,Y
        ldx rRU
        phx
        ldx rRU+1
        phx
        ldx rRY
        phx
        ldx rRY+1
        phx
        ; 7377 JSR draw_number
        jsr draw_number
        ; 737A PULS Y,U
        plx
        stx rRY+1
        plx
        stx rRY
        plx
        stx rRU+1
        plx
        stx rRU
        ; 737C LDA <task_tmp_6C
        lda task_tmp_6C
        ; 737E STA <digit_attr
        sta digit_attr
        ; 7380 RTS 
        rts
task_draw_ranking:
        ; 7381 LDB #$01
        ldx #<($01)
        stx rB
        ; 7383 JSR print_attr_string
        jsr print_attr_string
        ; 7386 LDB #$05
        ldx #<($05)
        stx rB
        ; 7388 JSR print_attr_string
        jsr print_attr_string
        ; 738B LDB #$08
        ldx #<($08)
        stx rB
        ; 738D STB <task_tmp_6C
        ldx rB
        stx task_tmp_6C
        ; 738F CLR <task_tmp_6D
        stz task_tmp_6D
loc_7391:
        ; 7391 LDA <task_tmp_6D
        lda task_tmp_6D
        ; 7393 LSLA 
        asl a
        ; 7394 LSLA 
        asl a
        ; 7395 ADDA <task_tmp_6D
        clc
        adc task_tmp_6D
        ; 7397 LDY #ranking_row_tbl
        ldx #<(ranking_row_tbl-80)
        stx rRY
        ldx #>(ranking_row_tbl-80)
        stx rRY+1
        ; 739B LEAY A,Y
        clx
        ora #0
        bpl L103_
        dex
L103_:
        clc
        adc rRY
        sta rRY
        txa
        adc rRY+1
        sta rRY+1
        ; 739D LDU ,Y++
        ldy #81
        lda (rRY),y
        sec
        sbc #80
        sta rT
        dey
        lda (rRY),y
        sbc #0
        sta rRU+1
        lda rT
        sta rRU
        tax
        clc
        lda rRY
        adc #2
        sta rRY
        bcc L104_
        inc rRY+1
L104_:
        txa
        ; 739F LDX ,Y++
        ldy #81
        lda (rRY),y
        sec
        sbc #80
        sta rT
        dey
        lda (rRY),y
        sbc #0
        sta rRX+1
        lda rT
        sta rRX
        tax
        clc
        lda rRY
        adc #2
        sta rRY
        bcc L105_
        inc rRY+1
L105_:
        txa
        ; 73A1 LDB ,Y
        ldy #80
        lda (rRY),y
        sta rB
        ; 73A3 STB >-$400,X
        ldy #80
        tax
        lda rB
        phx
        jsr vput4X
        plx
        sax
        ; 73A7 STB >-$420,X
        ldy #48
        tax
        lda rB
        phx
        jsr vput4X
        plx
        sax
        ; 73AB STB >-$440,X
        ldy #16
        tax
        lda rB
        phx
        jsr vput4X
        plx
        sax
        ; 73AF LDA ,U+
        ldy #80
        lda (rRU),y
        inc rRU
        bne L106_
        inc rRU+1
L106_:
        ; 73B1 STA ,X
        ldy #80
        jsr vputX
        ; 73B3 LDA ,U+
        ldy #80
        lda (rRU),y
        inc rRU
        bne L107_
        inc rRU+1
L107_:
        ; 73B5 STA <-$20,X
        ldy #48
        jsr vputX
        ; 73B8 LDA ,U+
        ldy #80
        lda (rRU),y
        inc rRU
        bne L108_
        inc rRU+1
L108_:
        ; 73BA STA <-$40,X
        ldy #16
        jsr vputX
        ; 73BD LEAX <-$80,X
        tax
        sec
        lda rRX
        sbc #128
        sta rRX
        bcs L109_
        dec rRX+1
L109_:
        txa
        ; 73C0 BSR draw_ranking_step
        jsr draw_ranking_step
        ; 73C2 LEAX <-$20,X
        tax
        sec
        lda rRX
        sbc #32
        sta rRX
        bcs L110_
        dec rRX+1
L110_:
        txa
        ; 73C5 JSR draw_bcd_8digits
        jsr draw_bcd_8digits
        ; 73C8 INC <task_tmp_6D
        inc task_tmp_6D
        ; 73CA DEC <task_tmp_6C
        dec task_tmp_6C
        ; 73CC BNE loc_7391
        jne loc_7391
        ; 73CE RTS 
        rts
task_draw_bonus_info:
        ; 7416 TST <extend_repeat_flag
        ldx extend_repeat_flag
        ; 7418 BNE loc_7437
        bne loc_7437
        ; 741A LDX cmsg_bonus_first
        lda cmsg_bonus_first+1
        sec
        sbc #80
        sta rRX
        lda cmsg_bonus_first
        sbc #0
        sta rRX+1
        ; 741D LEAX >-$1C0,X
        tax
        clc
        lda rRX
        adc #<(-448)
        sta rRX
        lda rRX+1
        adc #>(-448)
        sta rRX+1
        txa
        ; 7421 LDU #task_tmp_6C
        ldx #<(task_tmp_6C-80)
        stx rRU
        ldx #>(task_tmp_6C-80)
        stx rRU+1
        ; 7424 LDD <extend_first
        ldx extend_first+1
        stx rB
        lda extend_first
        ; 7426 STD <task_tmp_6C
        sta task_tmp_6C
        ldx rB
        stx task_tmp_6C+1
        ; 7428 CLR <task_tmp_6E
        stz task_tmp_6E
        ; 742A CLR <task_tmp_6F
        stz task_tmp_6F
        ; 742C LDB #$00
        stz rB
        ; 742E JSR draw_bcd_8digits
        jsr draw_bcd_8digits
        ; 7431 LDB #$06
        ldx #<($06)
        stx rB
        ; 7433 JSR print_attr_string
        jsr print_attr_string
        ; 7436 RTS 
        rts
loc_7437:
        ; 7437 LDX cmsg_bonus_first
        lda cmsg_bonus_first+1
        sec
        sbc #80
        sta rRX
        lda cmsg_bonus_first
        sbc #0
        sta rRX+1
        ; 743A LEAX >-$1C0,X
        tax
        clc
        lda rRX
        adc #<(-448)
        sta rRX
        lda rRX+1
        adc #>(-448)
        sta rRX+1
        txa
        ; 743E LDU #task_tmp_6C
        ldx #<(task_tmp_6C-80)
        stx rRU
        ldx #>(task_tmp_6C-80)
        stx rRU+1
        ; 7441 LDD <extend_first
        ldx extend_first+1
        stx rB
        lda extend_first
        ; 7443 STD <task_tmp_6C
        sta task_tmp_6C
        ldx rB
        stx task_tmp_6C+1
        ; 7445 CLR <task_tmp_6E
        stz task_tmp_6E
        ; 7447 CLR <task_tmp_6F
        stz task_tmp_6F
        ; 7449 LDB #$00
        stz rB
        ; 744B JSR draw_bcd_8digits
        jsr draw_bcd_8digits
        ; 744E LDX cmsg_bonus_every
        lda cmsg_bonus_every+1
        sec
        sbc #80
        sta rRX
        lda cmsg_bonus_every
        sbc #0
        sta rRX+1
        ; 7451 LEAX >-$1C0,X
        tax
        clc
        lda rRX
        adc #<(-448)
        sta rRX
        lda rRX+1
        adc #>(-448)
        sta rRX+1
        txa
        ; 7455 LDU #task_tmp_6C
        ldx #<(task_tmp_6C-80)
        stx rRU
        ldx #>(task_tmp_6C-80)
        stx rRU+1
        ; 7458 LDD <extend_step
        ldx extend_step+1
        stx rB
        lda extend_step
        ; 745A STD <task_tmp_6C
        sta task_tmp_6C
        ldx rB
        stx task_tmp_6C+1
        ; 745C CLR <task_tmp_6E
        stz task_tmp_6E
        ; 745E CLR <task_tmp_6F
        stz task_tmp_6F
        ; 7460 LDB #$00
        stz rB
        ; 7462 JSR draw_bcd_8digits
        jsr draw_bcd_8digits
        ; 7465 LDB #$07
        ldx #<($07)
        stx rB
        ; 7467 JSR print_attr_string
        jsr print_attr_string
        ; 746A RTS 
        rts
init_player_object:
        ; 746B LDX #pl_dead
        ldx #<(pl_dead-80)
        stx rRX
        ldx #>(pl_dead-80)
        stx rRX+1
        ; 746E LDA #$80
        lda #<($80)
        ; 7470 STA <<-$10,X
        ldy #64
        sta (rRX),y
        ; 7472 STA pl_upper_on
        sta pl_upper_on
        ; 7475 STA <<-$0C,X
        ldy #68
        sta (rRX),y
        ; 7477 STA pl_upper_x
        sta pl_upper_x
        ; 747A STA pl_upper_attr
        sta pl_upper_attr
        ; 747D STA <<-7,X
        ldy #73
        sta (rRX),y
        ; 747F LDA #$20
        lda #<($20)
        ; 7481 STA <<-$0A,X
        ldy #70
        sta (rRX),y
        ; 7483 ADDA #$10
        clc
        adc #<($10)
        ; 7485 STA pl_upper_y
        sta pl_upper_y
        ; 7488 LDD #$0800
        stz rB
        lda #>($0800)
        ; 748B STA <<-8,X
        ldy #72
        sta (rRX),y
        ; 748D STB pl_upper_code
        ldx rB
        stx pl_upper_code
        ; 7490 LDD #player_anim_0
        ldx #<(player_anim_0)
        stx rB
        lda #>(player_anim_0)
        ; 7493 STD <<-6,X
        ldy #74
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
init_stage_objects:
        ; 7495 JSR init_spawner_records
        jsr init_spawner_records
        ; 7498 LDA <stage_x2
        lda stage_x2
        ; 749A LDU #stage_setup_tbl
        ldx #<(stage_setup_tbl-80)
        stx rRU
        ldx #>(stage_setup_tbl-80)
        stx rRU+1
        ; 749D JSR [A,U]
        clc
        adc #80
        tay
        lda (rRU),y
        sta rJ+1
        iny
        lda (rRU),y
        sta rJ
        jsr rcall_J
set_stage_timer:
        ; 749F LDA <enemies_left
        lda enemies_left
        ; 74A1 LDU #stage_time_tbl
        ldx #<(stage_time_tbl-80)
        stx rRU
        ldx #>(stage_time_tbl-80)
        stx rRU+1
        ; 74A4 LSRA 
        lsr a
        ; 74A5 LSRA 
        lsr a
        ; 74A6 CMPA #$05
        cmp #<($05)
        ; 74A8 BLS loc_74AC
        bcc loc_74AC
        beq loc_74AC
        ; 74AA LDA #$05
        lda #<($05)
loc_74AC:
        ; 74AC LDA A,U
        tax
        clc
        adc #80
        tay
        txa
        lda (rRU),y
        ; 74AE CLRB 
        stz rB
        ; 74AF STD <stage_timer
        sta stage_timer
        ldx rB
        stx stage_timer+1
        ; 74B1 STD <stage_time_initial
        sta stage_time_initial
        ldx rB
        stx stage_time_initial+1
        ; 74B3 RTS 
        rts
