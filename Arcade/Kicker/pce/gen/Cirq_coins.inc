read_inputs:
        ; 626B LDA <in_system_old2
        lda in_system_old2
        ; 626D STA <in_system_old3
        sta in_system_old3
        ; 626F LDA <in_system_old
        lda in_system_old
        ; 6271 STA <in_system_old2
        sta in_system_old2
        ; 6273 LDA <in_system
        lda in_system
        ; 6275 STA <in_system_old
        sta in_system_old
        ; 6277 LDA <in_p1
        lda in_p1
        ; 6279 STA <in_p1_old
        sta in_p1_old
        ; 627B LDA <in_p2
        lda in_p2
        ; 627D STA <in_p2_old
        sta in_p2_old
        ; 627F LDA IO_SYSTEM
        lda pad_system
        ; 6282 COMA 
        eor #$FF
        ; 6283 STA <in_system
        sta in_system
        ; 6285 LDA IO_P1
        lda pad_p1
        ; 6288 COMA 
        eor #$FF
        ; 6289 LDB IO_P2
        ldx pad_p2
        stx rB
        ; 628C COMB 
        tax
        lda rB
        eor #$FF
        sta rB
        sax
        ; 628D STD <in_p1
        sta in_p1
        ldx rB
        stx in_p1+1
        ; 628F RTS 
        rts
service_coins:
        ; 6290 LDX #coin1_state
        ldx #<(coin1_state-80)
        stx rRX
        ldx #>(coin1_state-80)
        stx rRX+1
        ; 6293 LDU #coin1_counter_out
        ldx #<(coin1_counter_out-80)
        stx rRU
        ldx #>(coin1_counter_out-80)
        stx rRU+1
        ; 6296 BSR pulse_coin_counter
        jsr pulse_coin_counter
        ; 6298 LDB <ctrl_shadow
        ldx ctrl_shadow
        stx rB
        ; 629A TST ,U
        ldy #80
        lda (rRU),y
        ; 629C BEQ loc_62A2
        beq loc_62A2
        ; 629E ORB #$08
        lda rB
        ora #<($08)
        sta rB
        ; 62A0 BRA loc_62A4
        bra loc_62A4
loc_62A2:
        ; 62A2 ANDB #$F7
        lda rB
        and #<($F7)
        sta rB
loc_62A4:
        ; 62A4 STB <ctrl_shadow
        ldx rB
        stx ctrl_shadow
        ; 62A6 STB >IO_CTRL
        ; 62A9 LEAX <<5,X
        tax
        clc
        lda rRX
        adc #5
        sta rRX
        bcc L3_
        inc rRX+1
L3_:
        txa
        ; 62AB LDU #coin2_counter_out
        ldx #<(coin2_counter_out-80)
        stx rRU
        ldx #>(coin2_counter_out-80)
        stx rRU+1
        ; 62AE BSR pulse_coin_counter
        jsr pulse_coin_counter
        ; 62B0 LDB <ctrl_shadow
        ldx ctrl_shadow
        stx rB
        ; 62B2 TST ,U
        ldy #80
        lda (rRU),y
        ; 62B4 BEQ loc_62BA
        beq loc_62BA
        ; 62B6 ORB #$10
        lda rB
        ora #<($10)
        sta rB
        ; 62B8 BRA loc_62BC
        bra loc_62BC
loc_62BA:
        ; 62BA ANDB #$EF
        lda rB
        and #<($EF)
        sta rB
loc_62BC:
        ; 62BC STB <ctrl_shadow
        ldx rB
        stx ctrl_shadow
        ; 62BE STB >IO_CTRL
        ; 62C1 BSR detect_coin_edges
        jsr detect_coin_edges
        ; 62C3 STB <tmp_50
        ldx rB
        stx tmp_50
        ; 62C5 BSR register_coins
        jsr register_coins
        ; 62C7 RTS 
        rts
pulse_coin_counter:
        ; 62C8 CLRA 
        cla
        ; 62C9 LDB <<2,X
        ldy #82
        tax
        lda (rRX),y
        sta rB
        sax
        ; 62CB BEQ loc_62D7
        beq loc_62D7
        ; 62CD DECB 
        dec rB
        ; 62CE STB <<2,X
        ldy #82
        tax
        lda rB
        sta (rRX),y
        sax
        ; 62D0 CMPB #$1E
        ldx rB
        cpx #<($1E)
        ; 62D2 BNE loc_62E4
        bne loc_62E4
        ; 62D4 STA ,U
        ldy #80
        sta (rRU),y
        ; 62D6 RTS 
        rts
loc_62D7:
        ; 62D7 LDB ,X
        ldy #80
        tax
        lda (rRX),y
        sta rB
        sax
        ; 62D9 BEQ loc_62E4
        beq loc_62E4
        ; 62DB DEC ,X
        ldy #80
        tax
        lda (rRX),y
        dec a
        sta (rRX),y
        sax
        ; 62DD INCA 
        inc a
        ; 62DE STA ,U
        ldy #80
        sta (rRU),y
        ; 62E0 LDB #$3C
        ldx #<($3C)
        stx rB
        ; 62E2 STB <<2,X
        ldy #82
        lda rB
        sta (rRX),y
loc_62E4:
        ; 62E4 RTS 
        rts
detect_coin_edges:
        ; 62E5 LDB <in_system
        ldx in_system
        stx rB
        ; 62E7 ORB <in_system_old
        lda rB
        ora in_system_old
        sta rB
        ; 62E9 COMB 
        tax
        lda rB
        eor #$FF
        sta rB
        sax
        ; 62EA ANDB <in_system_old2
        lda rB
        and in_system_old2
        sta rB
        ; 62EC ANDB <in_system_old3
        lda rB
        and in_system_old3
        sta rB
        ; 62EE ANDB #$07
        lda rB
        and #<($07)
        sta rB
        ; 62F0 BEQ loc_631F
        beq loc_631F
        ; 62F2 PSHS B
        ldx rB
        phx
        ; 62F4 TST <game_active
        ldx game_active
        ; 62F6 BNE loc_62FB
        bne loc_62FB
        ; 62F8 JSR snd_stop_sfx_01
        jsr snd_stop_sfx_01
loc_62FB:
        ; 62FB PULS B,PC
        plx
        stx rB
        rts
register_coins:
        ; 62FD LDB <tmp_50
        ldx tmp_50
        stx rB
        ; 62FF BITB #$01
        lda rB
        and #<($01)
        ; 6301 BEQ loc_6308
        beq loc_6308
        ; 6303 LDX #coin1_state
        ldx #<(coin1_state-80)
        stx rRX
        ldx #>(coin1_state-80)
        stx rRX+1
        ; 6306 BSR count_coin
        jsr count_coin
loc_6308:
        ; 6308 LDB <tmp_50
        ldx tmp_50
        stx rB
        ; 630A BITB #$02
        lda rB
        and #<($02)
        ; 630C BEQ loc_6313
        beq loc_6313
        ; 630E LDX #coin2_state
        ldx #<(coin2_state-80)
        stx rRX
        ldx #>(coin2_state-80)
        stx rRX+1
        ; 6311 BSR count_coin
        jsr count_coin
loc_6313:
        ; 6313 LDB <tmp_50
        ldx tmp_50
        stx rB
        ; 6315 BITB #$04
        lda rB
        and #<($04)
        ; 6317 BEQ loc_631F
        beq loc_631F
        ; 6319 INC <credits
        inc credits
        ; 631B BNE loc_631F
        bne loc_631F
        ; 631D DEC <credits
        dec credits
loc_631F:
        ; 631F RTS 
        rts
count_coin:
        ; 6320 INC ,X
        ldy #80
        lda (rRX),y
        inc a
        sta (rRX),y
        ; 6322 INC <<1,X
        ldy #81
        lda (rRX),y
        inc a
        sta (rRX),y
        ; 6324 LDA <<1,X
        ldy #81
        lda (rRX),y
        ; 6326 CMPA <<3,X
        ldy #83
        cmp (rRX),y
        ; 6328 BNE loc_631F
        bne loc_631F
        ; 632A LDA <<4,X
        ldy #84
        lda (rRX),y
        ; 632C ADDA <credits
        clc
        adc credits
        ; 632E BCS loc_6332
        bcs loc_6332
        ; 6330 STA <credits
        sta credits
loc_6332:
        ; 6332 CLR <<1,X
        ldy #81
        cla
        sta (rRX),y
        ; 6334 RTS 
        rts
