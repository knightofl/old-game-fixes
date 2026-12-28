update_stage_hazards:
        ; AFA1 JSR flag_low_level_event
        jsr flag_low_level_event
        ; AFA4 BSR check_round_clear
        jsr check_round_clear
        ; AFA6 JSR ensure_one_enemy_flag_clear
        jsr ensure_one_enemy_flag_clear
        ; AFA9 JSR enemies_try_throw
        jsr enemies_try_throw
        ; AFAC JSR special_enemy_try_throw
        jsr special_enemy_try_throw
        ; AFAF JSR update_projectiles
        jsr update_projectiles
        ; AFB2 JSR spawn_periodic_hazard
        jsr spawn_periodic_hazard
        ; AFB5 JSR check_player_hit_special
        jsr check_player_hit_special
        ; AFB8 JSR check_player_hit_by_projectiles
        jsr check_player_hit_by_projectiles
        ; AFBB JSR check_all_enemies_gone
        jsr check_all_enemies_gone
        ; AFBE JMP update_time_limit
        jmp update_time_limit
check_round_clear:
        ; AFC1 LDA <stage_phase
        lda stage_phase
        ; AFC3 BEQ check_round_clear_end
        beq check_round_clear_end
        ; AFC5 LDA <enemies_left
        lda enemies_left
        ; AFC7 BNE check_round_clear_end
        bne check_round_clear_end
        ; AFC9 LDA <boss_round
        lda boss_round
        ; AFCB CMPA #$01
        cmp #<($01)
        ; AFCD BEQ check_round_clear_end
        beq check_round_clear_end
        ; AFCF CLR clear_timer
        stz clear_timer
        ; AFD2 LDA #$05
        lda #<($05)
        ; AFD4 STA <sub_state
        sta sub_state
check_round_clear_end:
        ; AFD6 RTS 
        rts
find_floor_for_object:
        ; AFD7 LDA <<-$0A,X
        ldy #70
        lda (rRX),y
        ; AFD9 LDB <<-$0C,X
        ldy #68
        tax
        lda (rRX),y
        sta rB
        sax
        ; AFDB DECA 
        dec a
find_floor_at:
        ; AFDC STA <tmp_50
        sta tmp_50
        ; AFDE STB <tmp_51
        ldx rB
        stx tmp_51
        ; AFE0 LDA <<4,X
        ldy #84
        lda (rRX),y
        ; AFE2 CMPA #$0A
        cmp #<($0A)
        ; AFE4 BCS find_floor_adjust_done
        bcc find_floor_adjust_done
        ; AFE6 ADDB #$08
        lda rB
        clc
        adc #<($08)
        sta rB
        ; AFE8 STB <tmp_51
        ldx rB
        stx tmp_51
find_floor_adjust_done:
        ; AFEA LDU #floor_seg_ptr_tbl
        ldx #<(floor_seg_ptr_tbl-80)
        stx rRU
        ldx #>(floor_seg_ptr_tbl-80)
        stx rRU+1
        ; AFED LDA <stage_x2
        lda stage_x2
        ; AFEF LDU A,U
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
find_floor_next_platform:
        ; AFF1 LDA <tmp_50
        lda tmp_50
        ; AFF3 SUBA ,U
        ldy #80
        sec
        sbc (rRU),y
        ; AFF5 BCC find_floor_skip
        bcs find_floor_skip
        ; AFF7 NEGA 
        eor #$FF
        inc a
        ; AFF8 CMPA #$0C
        cmp #<($0C)
        ; AFFA BHI find_floor_skip
        beq L270_
        bcs find_floor_skip
L270_:
        ; AFFC CLRA 
        cla
        ; AFFD LDB <tmp_51
        ldx tmp_51
        stx rB
        ; AFFF SUBD #$0010
        tax
        sec
        lda rB
        sbc #<($0010)
        sta rB
        txa
        sbc #>($0010)
        ; B002 ADDD <camera_x
        tax
        clc
        lda rB
        adc camera_x+1
        sta rB
        txa
        adc camera_x
        ; B004 CMPD <<1,U
        ldy #82
        dey
        cmp (rRU),y
        bne L271_
        iny
        tax
        lda rB
        cmp (rRU),y
        sax
L271_:
        ; B007 BCS find_floor_skip
        bcc find_floor_skip
        ; B009 CMPD <<3,U
        ldy #84
        dey
        cmp (rRU),y
        bne L272_
        iny
        tax
        lda rB
        cmp (rRU),y
        sax
L272_:
        ; B00C BHI find_floor_skip
        beq L273_
        bcs find_floor_skip
L273_:
        ; B00E LDA ,U
        ldy #80
        lda (rRU),y
find_floor_hit:
        ; B010 COMB 
        tax
        lda rB
        eor #$FF
        sta rB
        sax
        sec
        ; B011 RTS 
        rts
find_floor_skip:
        ; B012 LEAU <<5,U
        tax
        clc
        lda rRU
        adc #5
        sta rRU
        bcc L274_
        inc rRU+1
L274_:
        txa
        ; B014 TST ,U
        ldy #80
        lda (rRU),y
        ; B016 BNE find_floor_next_platform
        bne find_floor_next_platform
        ; B018 LDA #$20
        lda #<($20)
        ; B01A CMPA <tmp_50
        cmp tmp_50
        ; B01C BCC find_floor_hit
        bcs find_floor_hit
        ; B01E CLRA 
        cla
        clc
        ; B01F RTS 
        rts
flag_low_level_event:
        ; B020 TST <round_end_flag
        ldx round_end_flag
        ; B022 BNE flag_low_level_event_end
        bne flag_low_level_event_end
        ; B024 LDA pl_y
        lda pl_y
        ; B027 CMPA #$10
        cmp #<($10)
        ; B029 BHI flag_low_level_event_end
        beq L275_
        bcs flag_low_level_event_end
L275_:
        ; B02B LDA #$01
        lda #<($01)
        ; B02D STA <round_end_flag
        sta round_end_flag
flag_low_level_event_end:
        ; B02F RTS 
        rts
check_player_hit_by_projectiles:
        ; B030 LDX #spr3340_ix
        ldx #<(spr3340_ix-80)
        stx rRX
        ldx #>(spr3340_ix-80)
        stx rRX+1
        ; B033 LDB #$04
        ldx #<($04)
        stx rB
        ; B035 STB <tmp_50
        ldx rB
        stx tmp_50
projectile_hit_loop:
        ; B037 LDA <<-$10,X
        ldy #64
        lda (rRX),y
        ; B039 BEQ projectile_hit_next
        beq projectile_hit_next
        ; B03B LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; B03D SUBA pl_x
        sec
        sbc pl_x
        ; B040 LDB <<4,X
        ldy #84
        tax
        lda (rRX),y
        sta rB
        sax
        ; B042 CMPB #$09
        ldx rB
        cpx #<($09)
        ; B044 BNE projectile_hit_narrow
        bne projectile_hit_narrow
        ; B046 ADDA #$0A
        clc
        adc #<($0A)
        ; B048 CMPA #$14
        cmp #<($14)
        ; B04A BHI projectile_hit_next
        beq L276_
        bcs projectile_hit_next
L276_:
        ; B04C BRA projectile_hit_check_level
        bra projectile_hit_check_level
projectile_hit_narrow:
        ; B04E ADDA #$06
        clc
        adc #<($06)
        ; B050 CMPA #$0C
        cmp #<($0C)
        ; B052 BHI projectile_hit_next
        beq L277_
        bcs projectile_hit_next
L277_:
projectile_hit_check_level:
        ; B054 LDA <<-$0A,X
        ldy #70
        lda (rRX),y
        ; B056 SUBA pl_y
        sec
        sbc pl_y
        ; B059 ADDA #$08
        clc
        adc #<($08)
        ; B05B CMPA #$1B
        cmp #<($1B)
        ; B05D BHI projectile_hit_next
        beq L278_
        bcs projectile_hit_next
L278_:
        ; B05F CLR pl_hit_by_shot
        stz pl_hit_by_shot
        ; B062 LDA pl_airborne
        lda pl_airborne
        ; B065 BEQ projectile_hit_side
        beq projectile_hit_side
        ; B067 INC pl_hit_by_shot
        inc pl_hit_by_shot
projectile_hit_side:
        ; B06A CLR pl_knock_left
        stz pl_knock_left
        ; B06D LDA <<9,X
        ldy #89
        lda (rRX),y
        ; B06F BNE projectile_hit_next
        bne projectile_hit_next
        ; B071 LDA pl_x
        lda pl_x
        ; B074 CMPA <<-$0C,X
        ldy #68
        cmp (rRX),y
        ; B076 BCC projectile_hit_apply
        bcs projectile_hit_apply
        ; B078 INC pl_knock_left
        inc pl_knock_left
projectile_hit_apply:
        ; B07B TST contact_lock
        ldx contact_lock
        ; B07E BNE projectile_hit_end
        bne projectile_hit_end
        ; B080 CLR pl_action
        stz pl_action
        ; B083 INC contact_lock
        inc contact_lock
        ; B086 CLR <<-$10,X
        ldy #64
        cla
        sta (rRX),y
        ; B088 JSR player_take_hit
        jsr player_take_hit
        ; B08B BRA projectile_hit_end
        bra projectile_hit_end
projectile_hit_next:
        ; B08D LEAX <$20,X
        tax
        clc
        lda rRX
        adc #32
        sta rRX
        bcc L279_
        inc rRX+1
L279_:
        txa
        ; B090 DEC <tmp_50
        dec tmp_50
        ; B092 BNE projectile_hit_loop
        jne projectile_hit_loop
projectile_hit_end:
        ; B094 RTS 
        rts
enemies_try_throw:
        ; B095 LDA <difficulty
        lda difficulty
        ; B097 CMPA #$06
        cmp #<($06)
        ; B099 BCS throw_scan_end
        jcc throw_scan_end
        ; B09B LDA boss_state
        lda boss_state
        ; B09E CMPA #$09
        cmp #<($09)
        ; B0A0 BEQ throw_scan_end
        jeq throw_scan_end
        ; B0A2 CMPA #$0B
        cmp #<($0B)
        ; B0A4 BEQ throw_scan_end
        jeq throw_scan_end
        ; B0A6 CMPA #$20
        cmp #<($20)
        ; B0A8 BCS throw_mask_index
        bcc throw_mask_index
        ; B0AA LDA #$1F
        lda #<($1F)
throw_mask_index:
        ; B0AC LDU #attack_rate_mask_tbl
        ldx #<(attack_rate_mask_tbl-80)
        stx rRU
        ldx #>(attack_rate_mask_tbl-80)
        stx rRU+1
        ; B0AF LDA A,U
        tax
        clc
        adc #80
        tay
        txa
        lda (rRU),y
        ; B0B1 STA <tmp_50
        sta tmp_50
        ; B0B3 LDA <frame_count_lo
        lda frame_count_lo
        ; B0B5 ANDA <tmp_50
        and tmp_50
        ; B0B7 BNE throw_scan_end
        jne throw_scan_end
        ; B0B9 LDX #enemy_ix
        ldx #<(enemy_ix-80)
        stx rRX
        ldx #>(enemy_ix-80)
        stx rRX+1
        ; B0BC LDB #$03
        ldx #<($03)
        stx rB
        ; B0BE LDA <boss_round
        lda boss_round
        ; B0C0 BNE throw_scan_start
        bne throw_scan_start
        ; B0C2 LDB #$05
        ldx #<($05)
        stx rB
throw_scan_start:
        ; B0C4 STB <tmp_50
        ldx rB
        stx tmp_50
throw_scan_loop:
        ; B0C6 LDA <<-$10,X
        ldy #64
        lda (rRX),y
        ; B0C8 BEQ throw_scan_next
        beq throw_scan_next
        ; B0CA LDA <<8,X
        ldy #88
        lda (rRX),y
        ; B0CC BITA #$12
        bit #<($12)
        ; B0CE BNE throw_scan_next
        bne throw_scan_next
        ; B0D0 LDA <<$0B,X
        ldy #91
        lda (rRX),y
        ; B0D2 CMPA #$02
        cmp #<($02)
        ; B0D4 BCC throw_scan_next
        bcs throw_scan_next
        ; B0D6 LDA <<-$0A,X
        ldy #70
        lda (rRX),y
        ; B0D8 CMPA pl_floor_y
        cmp pl_floor_y
        ; B0DB BNE throw_scan_next
        bne throw_scan_next
        ; B0DD LDB <<-3,X
        ldy #77
        lda (rRX),y
        sta rB
        ; B0DF LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; B0E1 SUBA pl_x
        sec
        sbc pl_x
        ; B0E4 BCC throw_check_right
        bcs throw_check_right
        ; B0E6 CMPB #$00
        ldx rB
        cpx #<($00)
        ; B0E8 BNE throw_scan_next
        bne throw_scan_next
        ; B0EA BRA throw_check_distance
        bra throw_check_distance
throw_check_right:
        ; B0EC CMPB #$02
        ldx rB
        cpx #<($02)
        ; B0EE BNE throw_scan_next
        bne throw_scan_next
throw_check_distance:
        ; B0F0 ADDA #$50
        clc
        adc #<($50)
        ; B0F2 CMPA #$A0
        cmp #<($A0)
        ; B0F4 BLS throw_scan_next
        bcc throw_scan_next
        beq throw_scan_next
        ; B0F6 JSR spawn_projectile
        jsr spawn_projectile
        ; B0F9 BCC throw_scan_end
        bcc throw_scan_end
        ; B0FB INC <<$0B,X
        ldy #91
        lda (rRX),y
        inc a
        sta (rRX),y
        ; B0FD BRA throw_scan_end
        bra throw_scan_end
throw_scan_next:
        ; B0FF LEAX <$40,X
        tax
        clc
        lda rRX
        adc #64
        sta rRX
        bcc L280_
        inc rRX+1
L280_:
        txa
        ; B102 DEC <tmp_50
        dec tmp_50
        ; B104 BNE throw_scan_loop
        bne throw_scan_loop
throw_scan_end:
        ; B106 RTS 
        rol a
        eor #1
        ror a
        rts
spawn_projectile:
        ; B107 LDA boss_state
        lda boss_state
        ; B10A CMPA #$09
        cmp #<($09)
        ; B10C BEQ throw_scan_end
        beq throw_scan_end
        ; B10E CMPA #$0B
        cmp #<($0B)
        ; B110 BEQ throw_scan_end
        beq throw_scan_end
        ; B112 LDA <<-$0F,X
        ldy #65
        lda (rRX),y
        ; B114 CMPA #$10
        cmp #<($10)
        ; B116 BCC throw_scan_end
        bcs throw_scan_end
        ; B118 LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; B11A ADDA #$18
        clc
        adc #<($18)
        ; B11C CMPA #$30
        cmp #<($30)
        ; B11E BCS throw_scan_end
        bcc throw_scan_end
        ; B120 LDU #spr3340_ix
        ldx #<(spr3340_ix-80)
        stx rRU
        ldx #>(spr3340_ix-80)
        stx rRU+1
        ; B123 LDB #$04
        ldx #<($04)
        stx rB
projectile_find_slot:
        ; B125 LDA <<6,U
        ldy #86
        lda (rRU),y
        ; B127 BNE projectile_slot_next
        bne projectile_slot_next
        ; B129 LDA <<-$10,U
        ldy #64
        lda (rRU),y
        ; B12B BEQ projectile_slot_found
        beq projectile_slot_found
projectile_slot_next:
        ; B12D LEAU <$20,U
        tax
        clc
        lda rRU
        adc #32
        sta rRU
        bcc L281_
        inc rRU+1
L281_:
        txa
        ; B130 DECB 
        dec rB
        ; B131 BNE projectile_find_slot
        bne projectile_find_slot
        ; B133 CLRA 
        cla
        clc
        ; B134 RTS 
        rts
projectile_slot_found:
        ; B135 CLR <<-$0F,U
        ldy #65
        cla
        sta (rRU),y
        ; B137 CLR <<4,U
        ldy #84
        cla
        sta (rRU),y
        ; B139 CLR <<-$0D,X
        ldy #67
        cla
        sta (rRX),y
        ; B13B INC <<6,U
        ldy #86
        lda (rRU),y
        inc a
        sta (rRU),y
        ; B13D LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; B13F STA <<-$0C,U
        ldy #68
        sta (rRU),y
        ; B141 LDA <<-$0A,X
        ldy #70
        lda (rRX),y
        ; B143 ADDA #$04
        clc
        adc #<($04)
        ; B145 STA <<-$0A,U
        ldy #70
        sta (rRU),y
        ; B147 LDA #$10
        lda #<($10)
        ; B149 STA <<3,U
        ldy #83
        sta (rRU),y
        ; B14B LDY #projectile_anim_dir0
        ldx #<(projectile_anim_dir0-80)
        stx rRY
        ldx #>(projectile_anim_dir0-80)
        stx rRY+1
        ; B14F LDA <<-3,X
        ldy #77
        lda (rRX),y
        ; B151 BEQ projectile_anim_set
        beq projectile_anim_set
        ; B153 LDY #projectile_anim_dir1
        ldx #<(projectile_anim_dir1-80)
        stx rRY
        ldx #>(projectile_anim_dir1-80)
        stx rRY+1
projectile_anim_set:
        ; B157 STY <<-6,U
        ldy #75
        clc
        lda rRY
        adc #80
        sta (rRU),y
        dey
        lda rRY+1
        adc #0
        sta (rRU),y
        ; B15A CLRA 
        cla
        ; B15B STA <<-4,U
        ldy #76
        sta (rRU),y
        ; B15D LDY #$0280
        ldx #<($0280-80)
        stx rRY
        ldx #>($0280-80)
        stx rRY+1
        ; B161 LDB <<-$0C,X
        ldy #68
        lda (rRX),y
        sta rB
        ; B163 ADDB #$80
        lda rB
        clc
        adc #<($80)
        sta rB
        ; B165 LDA <<-3,X
        ldy #77
        lda (rRX),y
        ; B167 STA <<-3,U
        ldy #77
        sta (rRU),y
        ora #0
        ; B169 BEQ projectile_velocity_set
        beq projectile_velocity_set
        ; B16B SUBB #$FF
        lda rB
        sec
        sbc #<($FF)
        sta rB
        ; B16D LDY #$FD80
        ldx #<($FD80-80)
        stx rRY
        ldx #>($FD80-80)
        stx rRY+1
projectile_velocity_set:
        ; B171 STB <<2,U
        ldy #82
        lda rB
        sta (rRU),y
        ; B173 TFR Y,D
        clc
        lda rRY
        adc #80
        sta rB
        lda rRY+1
        adc #0
        ; B175 STD <<-2,U
        ldy #78
        sta (rRU),y
        iny
        lda rB
        sta (rRU),y
        ; B177 LDD #$0000
        stz rB
        lda #>($0000)
        ; B17A STD ,U
        ldy #80
        sta (rRU),y
        iny
        lda rB
        sta (rRU),y
        ; B17C STU <$26,X
        ldy #119
        clc
        lda rRU
        adc #80
        sta (rRX),y
        dey
        lda rRU+1
        adc #0
        sta (rRX),y
        ; B17F LDA <<-$0F,X
        ldy #65
        lda (rRX),y
        ; B181 STA <<$0C,X
        ldy #92
        sta (rRX),y
        ; B183 LDA #$10
        lda #<($10)
        ; B185 STA <<-$0F,X
        ldy #65
        sta (rRX),y
        ; B187 LDA #$10
        lda #<($10)
        ; B189 STA <<$0A,X
        ldy #90
        sta (rRX),y
        ; B18B LDU #enemy_throw_anim_tbl
        ldx #<(enemy_throw_anim_tbl-80)
        stx rRU
        ldx #>(enemy_throw_anim_tbl-80)
        stx rRU+1
        ; B18E LDB <<-3,X
        ldy #77
        lda (rRX),y
        sta rB
        ; B190 BEQ projectile_sprite_select
        beq projectile_sprite_select
        ; B192 LDB #$01
        ldx #<($01)
        stx rB
projectile_sprite_select:
        ; B194 CMPX #$31B0
        ldx rRX+1
        cpx #>($31B0-80)
        bne L282_
        ldx rRX
        cpx #<($31B0-80)
L282_:
        ; B197 BNE projectile_start_anim
        bne projectile_start_anim
        ; B199 ADDB #$02
        lda rB
        clc
        adc #<($02)
        sta rB
projectile_start_anim:
        ; B19B JSR start_anim_2sprite
        jsr start_anim_2sprite
        ; B19E COMA 
        eor #$FF
        sec
        ; B19F RTS 
        rts
update_projectiles:
        ; B1A0 LDA <boss_round
        lda boss_round
        ; B1A2 CMPA #$01
        cmp #<($01)
        ; B1A4 BEQ update_projectiles_start
        beq update_projectiles_start
        ; B1A6 LDA <enemies_left
        lda enemies_left
        ; B1A8 BNE update_projectiles_start
        bne update_projectiles_start
        ; B1AA CLR spr3340_on
        stz spr3340_on
update_projectiles_start:
        ; B1AD LDX #spr3340_ix
        ldx #<(spr3340_ix-80)
        stx rRX
        ldx #>(spr3340_ix-80)
        stx rRX+1
        ; B1B0 LDB #$04
        ldx #<($04)
        stx rB
        ; B1B2 STB <tmp_50
        ldx rB
        stx tmp_50
update_projectile_loop:
        ; B1B4 LDA <<-$10,X
        ldy #64
        lda (rRX),y
        ; B1B6 BEQ projectile_next
        jeq projectile_next
        ; B1B8 LDA <<9,X
        ldy #89
        lda (rRX),y
        ; B1BA BNE projectile_next
        jne projectile_next
        ; B1BC LDA <<-$0D,X
        ldy #67
        lda (rRX),y
        ; B1BE BNE projectile_check_remove
        bne projectile_check_remove
        ; B1C0 LDA <<4,X
        ldy #84
        lda (rRX),y
        ; B1C2 CMPA #$09
        cmp #<($09)
        ; B1C4 BEQ projectile_check_remove
        beq projectile_check_remove
        ; B1C6 LDA <<-$0F,X
        ldy #65
        lda (rRX),y
        ; B1C8 BEQ projectile_fly
        beq projectile_fly
        ; B1CA LDA <<3,X
        ldy #83
        lda (rRX),y
        ; B1CC CMPA #$10
        cmp #<($10)
        ; B1CE BHI projectile_remove
        beq L283_
        bcs projectile_remove
L283_:
        ; B1D0 DEC <<3,X
        ldy #83
        lda (rRX),y
        dec a
        sta (rRX),y
        ; B1D2 BNE projectile_next
        bne projectile_next
        ; B1D4 BRA projectile_check_remove
        bra projectile_check_remove
projectile_fly:
        ; B1D6 JSR step_anim_1sprite
        jsr step_anim_1sprite
        ; B1D9 LDD <<-2,X
        ldy #79
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; B1DB ADDD <<-$0C,X
        ldy #69
        tax
        clc
        lda rB
        adc (rRX),y
        sta rB
        txa
        dey
        adc (rRX),y
        ; B1DD STD <<-$0C,X
        ldy #68
        sta (rRX),y
        iny
        tax
        lda rB
        sta (rRX),y
        sax
        ; B1DF ADDA #$0A
        clc
        adc #<($0A)
        ; B1E1 CMPA #$14
        cmp #<($14)
        ; B1E3 BCS projectile_remove
        bcc projectile_remove
        ; B1E5 LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; B1E7 SUBA <<2,X
        ldy #82
        sec
        sbc (rRX),y
        ; B1E9 ADDA #$10
        clc
        adc #<($10)
        ; B1EB CMPA #$20
        cmp #<($20)
        ; B1ED BCC projectile_check_remove
        bcs projectile_check_remove
        ; B1EF LDA #$C0
        lda #<($C0)
        ; B1F1 STA <<8,X
        ldy #88
        sta (rRX),y
        ; B1F3 INC <<-$0F,X
        ldy #65
        lda (rRX),y
        inc a
        sta (rRX),y
        ; B1F5 LDA #$20
        lda #<($20)
        ; B1F7 STA <<-8,X
        ldy #72
        sta (rRX),y
        ; B1F9 BRA projectile_next
        bra projectile_next
projectile_check_remove:
        ; B1FB LDA <<8,X
        ldy #88
        lda (rRX),y
        ; B1FD BITA #$C0
        bit #<($C0)
        ; B1FF BEQ projectile_next
        beq projectile_next
projectile_remove:
        ; B201 CLR <<8,X
        ldy #88
        cla
        sta (rRX),y
        ; B203 CLR <<-$10,X
        ldy #64
        cla
        sta (rRX),y
projectile_next:
        ; B205 LEAX <$20,X
        tax
        clc
        lda rRX
        adc #32
        sta rRX
        bcc L284_
        inc rRX+1
L284_:
        txa
        ; B208 DEC <tmp_50
        dec tmp_50
        ; B20A BNE update_projectile_loop
        jne update_projectile_loop
update_projectiles_end:
        ; B20C RTS 
        rts
check_player_hit_special:
        ; B20D LDX #spr32E0_ix
        ldx #<(spr32E0_ix-80)
        stx rRX
        ldx #>(spr32E0_ix-80)
        stx rRX+1
        ; B210 LDA <-$4F,X
        ldy #1
        lda (rRX),y
        ; B213 CMPA #$09
        cmp #<($09)
        ; B215 BEQ hit_special_check_phase
        beq hit_special_check_phase
        ; B217 CMPA #$0B
        cmp #<($0B)
        ; B219 BNE hit_special_end
        jne hit_special_end
hit_special_check_phase:
        ; B21B LDA <-$4D,X
        ldy #3
        lda (rRX),y
        ; B21E CMPA #$03
        cmp #<($03)
        ; B220 BNE hit_special_end
        jne hit_special_end
        ; B222 LDB #$04
        ldx #<($04)
        stx rB
        ; B224 STB <tmp_50
        ldx rB
        stx tmp_50
hit_special_loop:
        ; B226 LDA <<-$10,X
        ldy #64
        lda (rRX),y
        ; B228 BEQ hit_special_next
        beq hit_special_next
        ; B22A LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; B22C SUBA pl_x
        sec
        sbc pl_x
        ; B22F ADDA #$0C
        clc
        adc #<($0C)
        ; B231 CMPA #$18
        cmp #<($18)
        ; B233 BHI hit_special_next
        beq L285_
        bcs hit_special_next
L285_:
        ; B235 LDA <<-$0A,X
        ldy #70
        lda (rRX),y
        ; B237 SUBA pl_y
        sec
        sbc pl_y
        ; B23A ADDA #$05
        clc
        adc #<($05)
        ; B23C CMPA #$19
        cmp #<($19)
        ; B23E BHI hit_special_next
        beq L286_
        bcs hit_special_next
L286_:
        ; B240 CLR pl_hit_by_shot
        stz pl_hit_by_shot
        ; B243 CLR pl_hit_event
        stz pl_hit_event
        ; B246 CLR pl_knock_left
        stz pl_knock_left
        ; B249 LDA pl_x
        lda pl_x
        ; B24C CMPA boss_x
        cmp boss_x
        ; B24F BCC hit_special_apply
        bcs hit_special_apply
        ; B251 INC pl_knock_left
        inc pl_knock_left
hit_special_apply:
        ; B254 TST contact_lock
        ldx contact_lock
        ; B257 BNE hit_special_end
        bne hit_special_end
        ; B259 CLR pl_action
        stz pl_action
        ; B25C INC contact_lock
        inc contact_lock
        ; B25F INC pl_hit_event
        inc pl_hit_event
        ; B262 INC pl_hit_by_shot
        inc pl_hit_by_shot
        ; B265 JSR player_take_hit
        jsr player_take_hit
        ; B268 BRA hit_special_end
        bra hit_special_end
hit_special_next:
        ; B26A LDA <tmp_50
        lda tmp_50
        ; B26C CMPA #$03
        cmp #<($03)
        ; B26E BNE hit_special_step
        bne hit_special_step
        ; B270 DEC <tmp_50
        dec tmp_50
        ; B272 LEAX <$20,X
        tax
        clc
        lda rRX
        adc #32
        sta rRX
        bcc L287_
        inc rRX+1
L287_:
        txa
hit_special_step:
        ; B275 LEAX <$20,X
        tax
        clc
        lda rRX
        adc #32
        sta rRX
        bcc L288_
        inc rRX+1
L288_:
        txa
        ; B278 DEC <tmp_50
        dec tmp_50
        ; B27A BNE hit_special_loop
        bne hit_special_loop
hit_special_end:
        ; B27C RTS 
        rts
spawn_periodic_hazard:
        ; B27D LDA <loop_count
        lda loop_count
        ; B27F BEQ update_projectiles_end
        jeq update_projectiles_end
        ; B281 LDA <frame_count_lo
        lda frame_count_lo
        ; B283 ANDA #$FF
        and #<($FF)
        ; B285 BNE update_projectiles_end
        jne update_projectiles_end
        ; B287 LDX #hazard_ix
        ldx #<(hazard_ix-80)
        stx rRX
        ldx #>(hazard_ix-80)
        stx rRX+1
        ; B28A LDA <<-$10,X
        ldy #64
        lda (rRX),y
        ; B28C LBNE update_projectiles_end
        jne update_projectiles_end
        ; B290 INC <<-$10,X
        ldy #64
        lda (rRX),y
        inc a
        sta (rRX),y
        ; B292 CLR <<-$0F,X
        ldy #65
        cla
        sta (rRX),y
        ; B294 LDA #$08
        lda #<($08)
        ; B296 STA <<4,X
        ldy #84
        sta (rRX),y
        ; B298 LDD #$0000
        stz rB
        lda #>($0000)
        ; B29B STD <<2,X
        ldy #82
        sta (rRX),y
        iny
        tax
        lda rB
        sta (rRX),y
        sax
        ; B29D STA <<7,X
        ldy #87
        sta (rRX),y
        ; B29F LDD #$E000
        stz rB
        lda #>($E000)
        ; B2A2 STD <<$0E,X
        ldy #94
        sta (rRX),y
        iny
        tax
        lda rB
        sta (rRX),y
        sax
        ; B2A4 STD <<-$0A,X
        ldy #70
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; B2A6 LDD #$1000
        stz rB
        lda #>($1000)
        ; B2A9 STD <<-$0C,X
        ldy #68
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; B2AB LDA #$10
        lda #<($10)
        ; B2AD STA <<$0D,X
        ldy #93
        sta (rRX),y
        ; B2AF LDD #$0180
        ldx #<($0180)
        stx rB
        lda #>($0180)
        ; B2B2 STD <<5,X
        ldy #85
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; B2B4 LDD #$0100
        stz rB
        lda #>($0100)
        ; B2B7 STD <<-2,X
        ldy #78
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; B2B9 JSR set_anim_from_state
        jsr set_anim_from_state
        ; B2BC LDA boss_state
        lda boss_state
        ; B2BF CMPA #$09
        cmp #<($09)
        ; B2C1 BEQ hit_special_end
        jeq hit_special_end
        ; B2C3 LDA <$10,X
        ldy #96
        lda (rRX),y
        ; B2C6 BNE hit_special_end
        jne hit_special_end
        ; B2C8 LDA <$26,X
        ldy #118
        lda (rRX),y
        ; B2CB BNE hit_special_end
        jne hit_special_end
        ; B2CD INC <<-$0F,X
        ldy #65
        lda (rRX),y
        inc a
        sta (rRX),y
        ; B2CF LEAX <$20,X
        tax
        clc
        lda rRX
        adc #32
        sta rRX
        bcc L289_
        inc rRX+1
L289_:
        txa
        ; B2D2 CLR <<-$0F,X
        ldy #65
        cla
        sta (rRX),y
        ; B2D4 INC <<-$10,X
        ldy #64
        lda (rRX),y
        inc a
        sta (rRX),y
        ; B2D6 LDA #$09
        lda #<($09)
        ; B2D8 STA <<4,X
        ldy #84
        sta (rRX),y
        ; B2DA LDA <-$2C,X
        ldy #36
        lda (rRX),y
        ; B2DD STA <<-$0C,X
        ldy #68
        sta (rRX),y
        ; B2DF LDA <-$2A,X
        ldy #38
        lda (rRX),y
        ; B2E2 SUBA #$0C
        sec
        sbc #<($0C)
        ; B2E4 STA <<-$0A,X
        ldy #70
        sta (rRX),y
        ; B2E6 LDD #$FD00
        stz rB
        lda #>($FD00)
        ; B2E9 STD ,X
        ldy #80
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; B2EB JMP set_anim_from_state
        jmp set_anim_from_state
ensure_one_enemy_flag_clear:
        ; B2EE LDX #enemy_ix
        ldx #<(enemy_ix-80)
        stx rRX
        ldx #>(enemy_ix-80)
        stx rRX+1
        ; B2F1 LDB #$03
        ldx #<($03)
        stx rB
        ; B2F3 LDA <boss_round
        lda boss_round
        ; B2F5 CMPA #$01
        cmp #<($01)
        ; B2F7 BEQ enemy_flag_scan
        beq enemy_flag_scan
enemy_flag_scan_start:
        ; B2F9 LDB #$05
        ldx #<($05)
        stx rB
enemy_flag_scan:
        ; B2FB LDA <<-$10,X
        ldy #64
        lda (rRX),y
        ; B2FD BEQ enemy_flag_scan_next
        beq enemy_flag_scan_next
        ; B2FF LDA <<2,X
        ldy #82
        lda (rRX),y
        ; B301 BEQ enemy_flag_end
        beq enemy_flag_end
enemy_flag_scan_next:
        ; B303 LEAX <$40,X
        tax
        clc
        lda rRX
        adc #64
        sta rRX
        bcc L290_
        inc rRX+1
L290_:
        txa
        ; B306 DECB 
        dec rB
        ; B307 BNE enemy_flag_scan
        bne enemy_flag_scan
enemy_flag_clear_one:
        ; B309 LDX #enemy_ix
        ldx #<(enemy_ix-80)
        stx rRX
        ldx #>(enemy_ix-80)
        stx rRX+1
        ; B30C LDB #$05
        ldx #<($05)
        stx rB
enemy_flag_find_active:
        ; B30E LDA <<-$10,X
        ldy #64
        lda (rRX),y
        ; B310 BEQ enemy_flag_find_next
        beq enemy_flag_find_next
        ; B312 CLR <<2,X
        ldy #82
        cla
        sta (rRX),y
        ; B314 BRA enemy_flag_end
        bra enemy_flag_end
enemy_flag_find_next:
        ; B316 LEAX <$40,X
        tax
        clc
        lda rRX
        adc #64
        sta rRX
        bcc L291_
        inc rRX+1
L291_:
        txa
        ; B319 DECB 
        dec rB
        ; B31A BNE enemy_flag_find_active
        bne enemy_flag_find_active
enemy_flag_end:
        ; B31C RTS 
        rts
check_all_enemies_gone:
        ; B31D LDX #enemy_ix
        ldx #<(enemy_ix-80)
        stx rRX
        ldx #>(enemy_ix-80)
        stx rRX+1
        ; B320 LDB #$05
        ldx #<($05)
        stx rB
enemies_gone_scan:
        ; B322 LDA <<-$10,X
        ldy #64
        lda (rRX),y
        ; B324 BNE enemies_gone_reset_timer
        bne enemies_gone_reset_timer
        ; B326 LEAX <$40,X
        tax
        clc
        lda rRX
        adc #64
        sta rRX
        bcc L292_
        inc rRX+1
L292_:
        txa
        ; B329 DECB 
        dec rB
        ; B32A BNE enemies_gone_scan
        bne enemies_gone_scan
        ; B32C LDA <enemies_left
        lda enemies_left
        ; B32E BEQ enemies_gone_no_event
        beq enemies_gone_no_event
        ; B330 LDA spawn_pending
        lda spawn_pending
        ; B333 BNE enemies_gone_reset_timer
        bne enemies_gone_reset_timer
        ; B335 INC idle_spawn_timer
        inc idle_spawn_timer
        ; B338 LDA idle_spawn_timer
        lda idle_spawn_timer
        ; B33B CMPA #$F0
        cmp #<($F0)
        ; B33D BCS enemies_gone_end
        bcc enemies_gone_end
        ; B33F LDA <enemies_left
        lda enemies_left
        ; B341 STA spawn_pending
        sta spawn_pending
enemies_gone_no_event:
        ; B344 CLR <boss_round
        stz boss_round
enemies_gone_reset_timer:
        ; B346 CLR idle_spawn_timer
        stz idle_spawn_timer
enemies_gone_end:
        ; B349 RTS 
        rts
update_time_limit:
        ; B34A LDD <stage_timer
        ldx stage_timer+1
        stx rB
        lda stage_timer
        ; B34C SUBD #$0001
        tax
        sec
        lda rB
        sbc #<($0001)
        sta rB
        txa
        sbc #>($0001)
        ; B34F STD <stage_timer
        sta stage_timer
        ldx rB
        stx stage_timer+1
        ; B351 CMPD #$0280
        cmp #>($0280)
        bne L293_
        ldx rB
        cpx #<($0280)
L293_:
        ; B355 BNE time_limit_check_zero
        bne time_limit_check_zero
        ; B357 LDA #$01
        lda #<($01)
        ; B359 STA hurry_active
        sta hurry_active
        ; B35C RTS 
        rts
time_limit_check_zero:
        ; B35D LDD <stage_timer
        ldx stage_timer+1
        stx rB
        lda stage_timer
        tax
        ora rB
        sax
        ; B35F BNE time_limit_end
        bne time_limit_end
        ; B361 LDA <round_end_flag
        lda round_end_flag
        ; B363 BNE time_limit_end
        bne time_limit_end
        ; B365 LDA #$02
        lda #<($02)
        ; B367 STA <round_end_flag
        sta round_end_flag
        ; B369 CLR pl_action
        stz pl_action
        ; B36C CLR item_on
        stz item_on
        ; B36F CLR shot2_on
        stz shot2_on
time_limit_end:
        ; B372 RTS 
        rts
special_enemy_try_throw:
        ; B373 LDA <boss_round
        lda boss_round
        ; B375 CMPA #$01
        cmp #<($01)
        ; B377 BNE special_throw_end
        bne special_throw_end
        ; B379 LDA <stage_in_loop
        lda stage_in_loop
        ; B37B CMPA #$02
        cmp #<($02)
        ; B37D BEQ special_throw_end
        beq special_throw_end
        ; B37F CMPA #$03
        cmp #<($03)
        ; B381 BEQ special_throw_end
        beq special_throw_end
        ; B383 LDA <difficulty
        lda difficulty
        ; B385 CMPA #$04
        cmp #<($04)
        ; B387 BLS special_throw_end
        bcc special_throw_end
        beq special_throw_end
        ; B389 CMPA #$20
        cmp #<($20)
        ; B38B BCS special_throw_rate_limit
        bcc special_throw_rate_limit
        ; B38D LDA #$1F
        lda #<($1F)
special_throw_rate_limit:
        ; B38F LDU #attack_rate_mask_tbl
        ldx #<(attack_rate_mask_tbl-80)
        stx rRU
        ldx #>(attack_rate_mask_tbl-80)
        stx rRU+1
        ; B392 LDA A,U
        tax
        clc
        adc #80
        tay
        txa
        lda (rRU),y
        ; B394 STA <tmp_50
        sta tmp_50
        ; B396 LDA <frame_count_lo
        lda frame_count_lo
        ; B398 ANDA <tmp_50
        and tmp_50
        ; B39A BNE special_throw_end
        bne special_throw_end
        ; B39C LDX #boss_body_ix
        ldx #<(boss_body_ix-80)
        stx rRX
        ldx #>(boss_body_ix-80)
        stx rRX+1
        ; B39F LDA <<-$10,X
        ldy #64
        lda (rRX),y
        ; B3A1 BEQ special_throw_end
        beq special_throw_end
        ; B3A3 LDA <<-$0A,X
        ldy #70
        lda (rRX),y
        ; B3A5 CMPA pl_floor_y
        cmp pl_floor_y
        ; B3A8 BNE special_throw_end
        bne special_throw_end
        ; B3AA LDB <<-3,X
        ldy #77
        lda (rRX),y
        sta rB
        ; B3AC LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; B3AE SUBA pl_x
        sec
        sbc pl_x
        ; B3B1 BCC special_throw_check_right
        bcs special_throw_check_right
        ; B3B3 CMPB #$00
        ldx rB
        cpx #<($00)
        ; B3B5 BNE special_throw_end
        bne special_throw_end
        ; B3B7 BRA special_throw_check_distance
        bra special_throw_check_distance
special_throw_check_right:
        ; B3B9 CMPB #$02
        ldx rB
        cpx #<($02)
        ; B3BB BNE special_throw_end
        bne special_throw_end
special_throw_check_distance:
        ; B3BD ADDA #$50
        clc
        adc #<($50)
        ; B3BF CMPA #$A0
        cmp #<($A0)
        ; B3C1 BLS special_throw_end
        bcc special_throw_end
        beq special_throw_end
        ; B3C3 JSR spawn_special_projectile
        jsr spawn_special_projectile
special_throw_end:
        ; B3C6 RTS 
        rts
spawn_special_projectile:
        ; B3C7 LDX #boss_body_ix
        ldx #<(boss_body_ix-80)
        stx rRX
        ldx #>(boss_body_ix-80)
        stx rRX+1
        ; B3CA LDA <<-$0F,X
        ldy #65
        lda (rRX),y
        ; B3CC CMPA #$10
        cmp #<($10)
        ; B3CE BCC special_throw_end
        bcs special_throw_end
        ; B3D0 LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; B3D2 ADDA #$08
        clc
        adc #<($08)
        ; B3D4 ADDA #$18
        clc
        adc #<($18)
        ; B3D6 CMPA #$30
        cmp #<($30)
        ; B3D8 BCS special_throw_end
        bcc special_throw_end
        ; B3DA LDU #spr33A0_ix
        ldx #<(spr33A0_ix-80)
        stx rRU
        ldx #>(spr33A0_ix-80)
        stx rRU+1
        ; B3DD LDA <<6,U
        ldy #86
        lda (rRU),y
        ; B3DF BNE special_throw_end
        bne special_throw_end
        ; B3E1 LDA <<-$10,U
        ldy #64
        lda (rRU),y
        ; B3E3 BNE special_throw_end
        bne special_throw_end
        ; B3E5 CLR <<-$0F,U
        ldy #65
        cla
        sta (rRU),y
        ; B3E7 CLR <<4,U
        ldy #84
        cla
        sta (rRU),y
        ; B3E9 CLR <<-$0D,X
        ldy #67
        cla
        sta (rRX),y
        ; B3EB INC <<6,U
        ldy #86
        lda (rRU),y
        inc a
        sta (rRU),y
        ; B3ED LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; B3EF ADDA #$08
        clc
        adc #<($08)
        ; B3F1 STA <<-$0C,U
        ldy #68
        sta (rRU),y
        ; B3F3 LDA <<-$0A,X
        ldy #70
        lda (rRX),y
        ; B3F5 ADDA #$04
        clc
        adc #<($04)
        ; B3F7 STA <<-$0A,U
        ldy #70
        sta (rRU),y
        ; B3F9 LDA #$10
        lda #<($10)
        ; B3FB STA <<3,U
        ldy #83
        sta (rRU),y
        ; B3FD LDY #special_projectile_anim_dir0
        ldx #<(special_projectile_anim_dir0-80)
        stx rRY
        ldx #>(special_projectile_anim_dir0-80)
        stx rRY+1
        ; B401 LDA <<-3,X
        ldy #77
        lda (rRX),y
        ; B403 BEQ special_anim_set
        beq special_anim_set
        ; B405 LDY #special_projectile_anim_dir1
        ldx #<(special_projectile_anim_dir1-80)
        stx rRY
        ldx #>(special_projectile_anim_dir1-80)
        stx rRY+1
special_anim_set:
        ; B409 STY <<-6,U
        ldy #75
        clc
        lda rRY
        adc #80
        sta (rRU),y
        dey
        lda rRY+1
        adc #0
        sta (rRU),y
        ; B40C CLRA 
        cla
        ; B40D STA <<-4,U
        ldy #76
        sta (rRU),y
        ; B40F LDY #$0280
        ldx #<($0280-80)
        stx rRY
        ldx #>($0280-80)
        stx rRY+1
        ; B413 LDB <<-$0C,X
        ldy #68
        lda (rRX),y
        sta rB
        ; B415 ADDB #$80
        lda rB
        clc
        adc #<($80)
        sta rB
        ; B417 LDA <<-3,X
        ldy #77
        lda (rRX),y
        ; B419 STA <<-3,U
        ldy #77
        sta (rRU),y
        ora #0
        ; B41B BEQ special_velocity_set
        beq special_velocity_set
        ; B41D LDY #$FD80
        ldx #<($FD80-80)
        stx rRY
        ldx #>($FD80-80)
        stx rRY+1
special_velocity_set:
        ; B421 STB <<2,U
        ldy #82
        lda rB
        sta (rRU),y
        ; B423 TFR Y,D
        clc
        lda rRY
        adc #80
        sta rB
        lda rRY+1
        adc #0
        ; B425 STD <<-2,U
        ldy #78
        sta (rRU),y
        iny
        lda rB
        sta (rRU),y
        ; B427 LDD #$0000
        stz rB
        lda #>($0000)
        ; B42A STD ,U
        ldy #80
        sta (rRU),y
        iny
        lda rB
        sta (rRU),y
        ; B42C STU <$26,X
        ldy #119
        clc
        lda rRU
        adc #80
        sta (rRX),y
        dey
        lda rRU+1
        adc #0
        sta (rRX),y
        ; B42F LDA <<-$0F,X
        ldy #65
        lda (rRX),y
        ; B431 STA <<$0C,X
        ldy #92
        sta (rRX),y
        ; B433 LDA #$10
        lda #<($10)
        ; B435 STA <<-$0F,X
        ldy #65
        sta (rRX),y
        ; B437 LDA #$20
        lda #<($20)
        ; B439 STA <<$0A,X
        ldy #90
        sta (rRX),y
        ; B43B LDU #boss_throw_anim_ptr_tbl
        ldx #<(boss_throw_anim_ptr_tbl-80)
        stx rRU
        ldx #>(boss_throw_anim_ptr_tbl-80)
        stx rRU+1
        ; B43E LDA <<4,X
        ldy #84
        lda (rRX),y
        ; B440 CMPA #$0A
        cmp #<($0A)
        ; B442 BCS special_spawn_end
        bcc special_spawn_end
        ; B444 SUBA #$0A
        sec
        sbc #<($0A)
        ; B446 LSLA 
        asl a
        ; B447 LDU A,U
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
        ; B449 LDB <<-3,X
        ldy #77
        lda (rRX),y
        sta rB
        ; B44B BEQ special_anim_select
        beq special_anim_select
        ; B44D LDB #$01
        ldx #<($01)
        stx rB
special_anim_select:
        ; B44F JMP start_anim_4sprite
        jmp start_anim_4sprite
special_spawn_end:
        ; B452 RTS 
        rts
