sprites_rts:
        ; 8FA0 RTS 
        rts
build_sprite_buffer:
        ; 8FA1 LDU #sprite_buffer
        ldx #<(sprite_buffer-80)
        stx rRU
        ldx #>(sprite_buffer-80)
        stx rRU+1
        ; 8FA4 LDA #$18
        lda #<($18)
        ; 8FA6 LDX #spr33E0_ix
        ldx #<(spr33E0_ix-80)
        stx rRX
        ldx #>(spr33E0_ix-80)
        stx rRX+1
        ; 8FA9 STA <tmp_50
        sta tmp_50
loc_8FAB:
        ; 8FAB JSR emit_sprite
        jsr emit_sprite
        ; 8FAE LEAX <-$20,X
        tax
        sec
        lda rRX
        sbc #32
        sta rRX
        bcs L163_
        dec rRX+1
L163_:
        txa
        ; 8FB1 DEC <tmp_50
        dec tmp_50
        ; 8FB3 BNE loc_8FAB
        bne loc_8FAB
        ; 8FB5 CLRA 
        cla
clear_unused_sprites:
        ; 8FB6 CMPU #$3100
        ldx rRU+1
        cpx #>($3100-80)
        bne L164_
        ldx rRU
        cpx #<($3100-80)
L164_:
        ; 8FBA BCC sprites_rts
        bcs sprites_rts
        ; 8FBC STA <<1,U
        ldy #81
        sta (rRU),y
        ; 8FBE LEAU <<4,U
        tax
        clc
        lda rRU
        adc #4
        sta rRU
        bcc L165_
        inc rRU+1
L165_:
        txa
        ; 8FC0 BRA clear_unused_sprites
        bra clear_unused_sprites
emit_sprite:
        ; 8FC2 LDB <sprite_flip
        ldx sprite_flip
        stx rB
        ; 8FC4 BEQ emit_sprite_upright
        beq emit_sprite_upright
        ; 8FC6 LDB <<-$10,X
        ldy #64
        lda (rRX),y
        sta rB
        ; 8FC8 BEQ loc_8FF5
        jeq loc_8FF5
        ; 8FCA LDA <<-7,X
        ldy #73
        lda (rRX),y
        ; 8FCC EORA #$C0
        eor #<($C0)
        ; 8FCE STA ,U+
        ldy #80
        sta (rRU),y
        inc rRU
        bne L166_
        inc rRU+1
L166_:
        ; 8FD0 LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 8FD2 COMA 
        eor #$FF
        ; 8FD3 SUBA #$07
        sec
        sbc #<($07)
        ; 8FD5 LDB <<-$0A,X
        ldy #70
        tax
        lda (rRX),y
        sta rB
        sax
        ; 8FD7 STD ,U++
        ldy #80
        sta (rRU),y
        iny
        lda rB
        sta (rRU),y
        tax
        clc
        lda rRU
        adc #2
        sta rRU
        bcc L167_
        inc rRU+1
L167_:
        txa
        ; 8FD9 LDA <<-8,X
        ldy #72
        lda (rRX),y
        ; 8FDB STA ,U+
        ldy #80
        sta (rRU),y
        inc rRU
        bne L168_
        inc rRU+1
L168_:
        ; 8FDD RTS 
        rts
emit_sprite_upright:
        ; 8FDE LDB <<-$10,X
        ldy #64
        lda (rRX),y
        sta rB
        ; 8FE0 BEQ loc_8FF5
        beq loc_8FF5
        ; 8FE2 LDA <<-7,X
        ldy #73
        lda (rRX),y
        ; 8FE4 STA ,U+
        ldy #80
        sta (rRU),y
        inc rRU
        bne L169_
        inc rRU+1
L169_:
        ; 8FE6 LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 8FE8 SUBA #$07
        sec
        sbc #<($07)
        ; 8FEA LDB <<-$0A,X
        ldy #70
        tax
        lda (rRX),y
        sta rB
        sax
        ; 8FEC COMB 
        tax
        lda rB
        eor #$FF
        sta rB
        sax
        ; 8FED SUBB #$0F
        tax
        lda rB
        sec
        sbc #<($0F)
        sta rB
        sax
        ; 8FEF STD ,U++
        ldy #80
        sta (rRU),y
        iny
        lda rB
        sta (rRU),y
        tax
        clc
        lda rRU
        adc #2
        sta rRU
        bcc L170_
        inc rRU+1
L170_:
        txa
        ; 8FF1 LDB <<-8,X
        ldy #72
        lda (rRX),y
        sta rB
        ; 8FF3 STB ,U+
        ldy #80
        lda rB
        sta (rRU),y
        inc rRU
        bne L171_
        inc rRU+1
L171_:
loc_8FF5:
        ; 8FF5 RTS 
        rts
update_round_timers:
        ; 8FF6 JSR update_time_warning
        jsr update_time_warning
        ; 8FF9 BSR check_player_lost
        jsr check_player_lost
        ; 8FFB BSR check_bonus_life
        jsr check_bonus_life
        ; 8FFD JSR draw_enemies_left
        jsr draw_enemies_left
        ; 9000 BRA tick_effect_timers
        bra tick_effect_timers
check_player_lost:
        ; 9002 LDB <round_end_flag
        ldx round_end_flag
        stx rB
        ; 9004 BEQ loc_9009
        beq loc_9009
        ; 9006 JSR start_player_death
        jsr start_player_death
loc_9009:
        ; 9009 RTS 
        rts
check_bonus_life:
        ; 900A LDA <game_active
        lda game_active
        ; 900C BEQ loc_9041
        beq loc_9041
        ; 900E LDX #score
        ldx #<(score-80)
        stx rRX
        ldx #>(score-80)
        stx rRX+1
        ; 9011 LDD ,X
        ldy #81
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 9013 CMPD <next_extend_score
        cmp next_extend_score
        bne L172_
        ldx rB
        cpx next_extend_score+1
L172_:
        ; 9016 BCS loc_9041
        bcc loc_9041
        ; 9018 LDA <extend_repeat_flag
        lda extend_repeat_flag
        ; 901A BNE loc_9020
        bne loc_9020
        ; 901C LDA <first_extend_done
        lda first_extend_done
        ; 901E BNE loc_9041
        bne loc_9041
loc_9020:
        ; 9020 LDA #$01
        lda #<($01)
        ; 9022 STA <first_extend_done
        sta first_extend_done
        ; 9024 JSR snd_sfx_0c
        jsr snd_sfx_0c
        ; 9027 INC <lives
        inc lives
        ; 9029 LDD #$0B00
        stz rB
        lda #>($0B00)
        ; 902C JSR post_task
        jsr post_task
        ; 902F LDA <extend_repeat_flag
        lda extend_repeat_flag
        ; 9031 BEQ loc_9041
        beq loc_9041
        ; 9033 LDA <next_extend_score_1
        lda next_extend_score_1
        ; 9035 ADDA <extend_step_1
        sed
        clc
        adc extend_step_1
        cld
        ; 9037 DAA 
        ; 9038 STA <next_extend_score_1
        sta next_extend_score_1
        ; 903A LDA <next_extend_score
        lda next_extend_score
        ; 903C ADCA <extend_step
        sed
        adc extend_step
        cld
        ; 903E DAA 
        ; 903F STA <next_extend_score
        sta next_extend_score
loc_9041:
        ; 9041 RTS 
        rts
tick_effect_timers:
        ; 9042 LDA <frame_count_lo
        lda frame_count_lo
        ; 9044 ANDA #$01
        and #<($01)
        ; 9046 BNE loc_905C
        bne loc_905C
        ; 9048 LDA pl_item_timer
        lda pl_item_timer
        ; 904B BEQ loc_905C
        beq loc_905C
        ; 904D DEC pl_item_timer
        dec pl_item_timer
        ; 9050 LDA pl_item_timer
        lda pl_item_timer
        ; 9053 CMPA #$01
        cmp #<($01)
        ; 9055 BNE loc_905C
        bne loc_905C
        ; 9057 LDA #$03
        lda #<($03)
        ; 9059 STA item_phase
        sta item_phase
loc_905C:
        ; 905C LDU #popup_fx_sprite
        ldx #<(popup_fx_sprite-80)
        stx rRU
        ldx #>(popup_fx_sprite-80)
        stx rRU+1
        ; 905F LDA ,U
        ldy #80
        lda (rRU),y
        ; 9061 BEQ loc_906A
        beq loc_906A
        ; 9063 DEC <$12,U
        ldy #98
        lda (rRU),y
        dec a
        sta (rRU),y
        ; 9066 BNE loc_906A
        bne loc_906A
        ; 9068 CLR ,U
        ldy #80
        cla
        sta (rRU),y
loc_906A:
        ; 906A LDA pl_hit_grace
        lda pl_hit_grace
        ; 906D BEQ loc_9077
        beq loc_9077
        ; 906F DEC pl_hit_grace
        dec pl_hit_grace
        ; 9072 BNE loc_9077
        bne loc_9077
        ; 9074 CLR contact_lock
        stz contact_lock
loc_9077:
        ; 9077 LDA <frame_count_lo
        lda frame_count_lo
        ; 9079 ANDA #$01
        and #<($01)
        ; 907B BNE loc_9085
        bne loc_9085
        ; 907D LDA item_throw_timer
        lda item_throw_timer
        ; 9080 BEQ loc_9085
        beq loc_9085
        ; 9082 DEC item_throw_timer
        dec item_throw_timer
loc_9085:
        ; 9085 LDA combo_timer
        lda combo_timer
        ; 9088 BEQ loc_908F
        beq loc_908F
        ; 908A DEC combo_timer
        dec combo_timer
        ; 908D BNE loc_9092
        bne loc_9092
loc_908F:
        ; 908F CLR combo_hit
        stz combo_hit
loc_9092:
        ; 9092 LDA hurry_active
        lda hurry_active
        ; 9095 BNE loc_90AE
        bne loc_90AE
        ; 9097 LDU #popup_score_sprite
        ldx #<(popup_score_sprite-80)
        stx rRU
        ldx #>(popup_score_sprite-80)
        stx rRU+1
        ; 909A LDB #$02
        ldx #<($02)
        stx rB
loc_909C:
        ; 909C LDA <$12,U
        ldy #98
        lda (rRU),y
        ; 909F BEQ loc_90A8
        beq loc_90A8
        ; 90A1 DEC <$12,U
        ldy #98
        lda (rRU),y
        dec a
        sta (rRU),y
        ; 90A4 BNE loc_90A8
        bne loc_90A8
        ; 90A6 CLR ,U
        ldy #80
        cla
        sta (rRU),y
loc_90A8:
        ; 90A8 LEAU <$20,U
        tax
        clc
        lda rRU
        adc #32
        sta rRU
        bcc L173_
        inc rRU+1
L173_:
        txa
        ; 90AB DECB 
        dec rB
        ; 90AC BNE loc_909C
        bne loc_909C
loc_90AE:
        ; 90AE RTS 
        rts
