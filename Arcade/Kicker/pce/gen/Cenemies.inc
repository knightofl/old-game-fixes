update_enemies:
        ; 90AF JSR check_enemy_player_hits
        jsr check_enemy_player_hits
        ; 90B2 JSR update_hazards
        jsr update_hazards
        ; 90B5 LDA <boss_round
        lda boss_round
        ; 90B7 CMPA #$01
        cmp #<($01)
        ; 90B9 BNE loc_90BE
        bne loc_90BE
        ; 90BB JSR check_boss_attack_hit
        jsr check_boss_attack_hit
loc_90BE:
        ; 90BE LDX #enemy_ix
        ldx #<(enemy_ix-80)
        stx rRX
        ldx #>(enemy_ix-80)
        stx rRX+1
        ; 90C1 LDB #$04
        ldx #<($04)
        stx rB
        ; 90C3 LDA <boss_round
        lda boss_round
        ; 90C5 BNE enemy_update_loop
        bne enemy_update_loop
        ; 90C7 LDB #$05
        ldx #<($05)
        stx rB
enemy_update_loop:
        ; 90C9 LDA <<-$10,X
        ldy #64
        lda (rRX),y
        ; 90CB BEQ enemy_update_next
        beq enemy_update_next
        ; 90CD LDA <<-$0F,X
        ldy #65
        lda (rRX),y
        ; 90CF CMPA #$04
        cmp #<($04)
        ; 90D1 BNE loc_90DC
        bne loc_90DC
        ; 90D3 STB <slot_loop_count
        ldx rB
        stx slot_loop_count
        ; 90D5 JSR actor_knocked_out
        jsr actor_knocked_out
        ; 90D8 LDB <slot_loop_count
        ldx slot_loop_count
        stx rB
        ; 90DA BRA enemy_update_next
        bra enemy_update_next
loc_90DC:
        ; 90DC CMPA #$10
        cmp #<($10)
        ; 90DE BCC enemy_timed_pose
        bcs enemy_timed_pose
        ; 90E0 CMPA #$07
        cmp #<($07)
        ; 90E2 BCC enemy_update_next
        bcs enemy_update_next
        ; 90E4 CMPA #$05
        cmp #<($05)
        ; 90E6 BNE loc_90F1
        bne loc_90F1
        ; 90E8 STB <slot_loop_count
        ldx rB
        stx slot_loop_count
        ; 90EA JSR actor_knocked_out
        jsr actor_knocked_out
        ; 90ED LDB <slot_loop_count
        ldx slot_loop_count
        stx rB
        ; 90EF BRA enemy_update_next
        bra enemy_update_next
loc_90F1:
        ; 90F1 CMPA #$06
        cmp #<($06)
        ; 90F3 BNE loc_90FE
        bne loc_90FE
        ; 90F5 STB <slot_loop_count
        ldx rB
        stx slot_loop_count
        ; 90F7 JSR actor_slide
        jsr actor_slide
        ; 90FA LDB <slot_loop_count
        ldx slot_loop_count
        stx rB
        ; 90FC BRA enemy_update_next
        bra enemy_update_next
loc_90FE:
        ; 90FE STB <slot_loop_count
        ldx rB
        stx slot_loop_count
        ; 9100 JSR update_actor
        jsr update_actor
        ; 9103 LDB <slot_loop_count
        ldx slot_loop_count
        stx rB
enemy_update_next:
        ; 9105 LEAX <$40,X
        tax
        clc
        lda rRX
        adc #64
        sta rRX
        bcc L174_
        inc rRX+1
L174_:
        txa
        ; 9108 DECB 
        dec rB
        ; 9109 LBNE enemy_update_loop
        bne enemy_update_loop
loc_910D:
        ; 910D RTS 
        rts
enemy_timed_pose:
        ; 910E PSHS B
        ldx rB
        phx
        ; 9110 LDA <<8,X
        ldy #88
        lda (rRX),y
        ; 9112 ANDA #$C0
        and #<($C0)
        ; 9114 BNE loc_911A
        bne loc_911A
        ; 9116 DEC <<$0A,X
        ldy #90
        lda (rRX),y
        dec a
        sta (rRX),y
        ; 9118 BNE loc_9128
        bne loc_9128
loc_911A:
        ; 911A LDA <<-$0F,X
        ldy #65
        lda (rRX),y
        ; 911C SUBA #$10
        sec
        sbc #<($10)
        ; 911E LSLA 
        asl a
        ; 911F LDU #enemy_attack_state_tbl
        ldx #<(enemy_attack_state_tbl-80)
        stx rRU
        ldx #>(enemy_attack_state_tbl-80)
        stx rRU+1
        ; 9122 JSR [A,U]
        clc
        adc #80
        tay
        lda (rRU),y
        sta rJ+1
        iny
        lda (rRU),y
        sta rJ
        jsr rcall_J
        ; 9124 LDA <<$0C,X
        ldy #92
        lda (rRX),y
        ; 9126 STA <<-$0F,X
        ldy #65
        sta (rRX),y
loc_9128:
        ; 9128 LDA <<-$0F,X
        ldy #65
        lda (rRX),y
        ; 912A CMPA #$10
        cmp #<($10)
        ; 912C BNE loc_913C
        bne loc_913C
        ; 912E LDA <<4,X
        ldy #84
        lda (rRX),y
        ; 9130 CMPA #$0A
        cmp #<($0A)
        ; 9132 BCC loc_9139
        bcs loc_9139
        ; 9134 JSR step_anim_2sprite
        jsr step_anim_2sprite
        ; 9137 BRA loc_913C
        bra loc_913C
loc_9139:
        ; 9139 JSR step_anim_4sprite
        jsr step_anim_4sprite
loc_913C:
        ; 913C PULS B
        plx
        stx rB
        ; 913E BRA enemy_update_next
        bra enemy_update_next
pose_end_launch_object:
        ; 9140 LDU <$26,X
        ldy #119
        lda (rRX),y
        sec
        sbc #80
        sta rRU
        dey
        lda (rRX),y
        sbc #0
        sta rRU+1
        ; 9143 LDA <<6,U
        ldy #86
        lda (rRU),y
        ; 9145 BEQ pose_end_turn
        beq pose_end_turn
        ; 9147 CLR <<6,U
        ldy #86
        cla
        sta (rRU),y
        ; 9149 LDA <<-$0C,U
        ldy #68
        lda (rRU),y
        ; 914B ADDA #$10
        clc
        adc #<($10)
        ; 914D CMPA #$20
        cmp #<($20)
        ; 914F BCS pose_end_turn
        bcc pose_end_turn
        ; 9151 INC <<-$10,U
        ldy #64
        lda (rRU),y
        inc a
        sta (rRU),y
        ; 9153 JSR set_anim_from_state
        jsr set_anim_from_state
        ; 9156 JSR snd_sfx_16
        jsr snd_sfx_16
pose_end_turn:
        ; 9159 RTS 
        rts
pose_end_jump_kick:
        ; 915A LDA #$01
        lda #<($01)
        ; 915C LDB <<4,X
        ldy #84
        tax
        lda (rRX),y
        sta rB
        sax
        ; 915E CMPB #$07
        ldx rB
        cpx #<($07)
        ; 9160 BNE loc_9164
        bne loc_9164
        ; 9162 LDA #$03
        lda #<($03)
loc_9164:
        ; 9164 LDB <<-3,X
        ldy #77
        tax
        lda (rRX),y
        sta rB
        sax
        ; 9166 JSR set_anim
        jsr set_anim
        ; 9169 JSR move_attack_pose
        jsr move_attack_pose
        ; 916C RTS 
        rts
pose_end_flying_kick:
        ; 916D LDA #$02
        lda #<($02)
        ; 916F LDB <<4,X
        ldy #84
        tax
        lda (rRX),y
        sta rB
        sax
        ; 9171 CMPB #$07
        ldx rB
        cpx #<($07)
        ; 9173 BNE loc_9177
        bne loc_9177
        ; 9175 LDA #$04
        lda #<($04)
loc_9177:
        ; 9177 LDB <<-3,X
        ldy #77
        tax
        lda (rRX),y
        sta rB
        sax
        ; 9179 JSR set_anim
        jsr set_anim
        ; 917C LDA <<-$0A,X
        ldy #70
        lda (rRX),y
        ; 917E LDB <difficulty
        ldx difficulty
        stx rB
        ; 9180 CMPB #$10
        ldx rB
        cpx #<($10)
        ; 9182 BCS loc_918C
        bcc loc_918C
        ; 9184 LDB <frame_count_lo
        ldx frame_count_lo
        stx rB
        ; 9186 ANDB #$01
        tax
        lda rB
        and #<($01)
        sta rB
        sax
        ; 9188 BNE loc_918C
        bne loc_918C
        ; 918A ADDA #$10
        clc
        adc #<($10)
loc_918C:
        ; 918C ADDA #$08
        clc
        adc #<($08)
        ; 918E STA <<-$0A,X
        ldy #70
        sta (rRX),y
        ; 9190 JSR move_attack_pose
        jsr move_attack_pose
        ; 9193 RTS 
        rts
update_actor:
        ; 9194 LDA <<3,X
        ldy #83
        lda (rRX),y
        ; 9196 CMPA #$0A
        cmp #<($0A)
        ; 9198 BCS update_enemy
        bcc update_enemy
        ; 919A LDA <$31,X
        ldy #129
        lda (rRX),y
        ; 919D CMPA #$07
        cmp #<($07)
        ; 919F LBEQ boss_st_hurt
        jeq boss_st_hurt
        ; 91A3 CMPA #$08
        cmp #<($08)
        ; 91A5 LBEQ run_boss_state
        jeq run_boss_state
        ; 91A9 JSR update_boss_logic
        jsr update_boss_logic
        ; 91AC LDX #boss_body_ix
        ldx #<(boss_body_ix-80)
        stx rRX
        ldx #>(boss_body_ix-80)
        stx rRX+1
        ; 91AF LDA <$32,X
        ldy #130
        lda (rRX),y
        ; 91B2 LBNE loc_910D
        jne loc_910D
        ; 91B6 JSR move_actor
        jsr move_actor
        ; 91B9 JSR place_boss_sprites
        jsr place_boss_sprites
        ; 91BC JMP step_anim_4sprite
        jmp step_anim_4sprite
update_enemy:
        ; 91BF JSR step_anim_2sprite
        jsr step_anim_2sprite
move_actor:
        ; 91C2 JSR check_target_reached
        jsr check_target_reached
        ; 91C5 LDA <<-$0F,X
        ldy #65
        lda (rRX),y
        ; 91C7 LBNE actor_airborne
        jne actor_airborne
        ; 91CB JSR move_x_bounce
        jsr move_x_bounce
        ; 91CE JSR check_ledge
        jsr check_ledge
        ; 91D1 BCC loc_91E6
        bcc loc_91E6
        ; 91D3 LDU #$0100
        ldx #<($0100-80)
        stx rRU
        ldx #>($0100-80)
        stx rRU+1
        ; 91D6 LDA <<-3,X
        ldy #77
        lda (rRX),y
        ; 91D8 BEQ loc_91DD
        beq loc_91DD
        ; 91DA LDU #$FF00
        ldx #<($FF00-80)
        stx rRU
        ldx #>($FF00-80)
        stx rRU+1
loc_91DD:
        ; 91DD STU <<-2,X
        ldy #79
        clc
        lda rRU
        adc #80
        sta (rRX),y
        dey
        lda rRU+1
        adc #0
        sta (rRX),y
        ; 91DF LDU #$0280
        ldx #<($0280-80)
        stx rRU
        ldx #>($0280-80)
        stx rRU+1
        ; 91E2 STU ,X
        ldy #81
        clc
        lda rRU
        adc #80
        sta (rRX),y
        dey
        lda rRU+1
        adc #0
        sta (rRX),y
        ; 91E4 BRA loc_920E
        bra loc_920E
loc_91E6:
        ; 91E6 JSR check_attack
        jsr check_attack
        ; 91E9 BCS loc_920E
        bcs loc_920E
        ; 91EB JSR choose_direction
        jsr choose_direction
        ; 91EE CMPB <<-3,X
        ldy #77
        lda rB
        cmp (rRX),y
        ; 91F0 BEQ loc_920E
        beq loc_920E
        ; 91F2 STB <<-3,X
        ldy #77
        lda rB
        sta (rRX),y
        ; 91F4 JSR set_anim_from_state
        jsr set_anim_from_state
        ; 91F7 JSR set_velocity_for_dir
        jsr set_velocity_for_dir
        ; 91FA LDB <<-3,X
        ldy #77
        lda (rRX),y
        sta rB
        ; 91FC BITB #$01
        lda rB
        and #<($01)
        ; 91FE BEQ loc_920E
        beq loc_920E
        ; 9200 INC <<-$0F,X
        ldy #65
        lda (rRX),y
        inc a
        sta (rRX),y
        ; 9202 LDA <<-$0F,X
        ldy #65
        lda (rRX),y
        ; 9204 STA <<$0C,X
        ldy #92
        sta (rRX),y
        ; 9206 LDA #$10
        lda #<($10)
        ; 9208 STA <<$0A,X
        ldy #90
        sta (rRX),y
        ; 920A LDA #$11
        lda #<($11)
        ; 920C STA <<-$0F,X
        ldy #65
        sta (rRX),y
loc_920E:
        ; 920E RTS 
        rts
update_hazards:
        ; 920F LDA <boss_round
        lda boss_round
        ; 9211 BNE loc_9217
        bne loc_9217
        ; 9213 LDA <enemies_left
        lda enemies_left
        ; 9215 BEQ loc_9265
        jeq loc_9265
loc_9217:
        ; 9217 LDX #hazard_ix
        ldx #<(hazard_ix-80)
        stx rRX
        ldx #>(hazard_ix-80)
        stx rRX+1
        ; 921A LDB #$02
        ldx #<($02)
        stx rB
hazard_loop:
        ; 921C LDA <<-$10,X
        ldy #64
        lda (rRX),y
        ; 921E BEQ hazard_next
        beq hazard_next
        ; 9220 LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 9222 ADDA #$08
        clc
        adc #<($08)
        ; 9224 CMPA #$10
        cmp #<($10)
        ; 9226 BCC loc_922F
        bcs loc_922F
        ; 9228 CLRA 
        cla
        ; 9229 STA <<-$10,X
        ldy #64
        sta (rRX),y
        ; 922B STA <<-$0F,X
        ldy #65
        sta (rRX),y
        ; 922D BRA hazard_next
        bra hazard_next
loc_922F:
        ; 922F LDA <<4,X
        ldy #84
        lda (rRX),y
        ; 9231 CMPA #$09
        cmp #<($09)
        ; 9233 BEQ update_dropped_object
        beq update_dropped_object
        ; 9235 CMPA #$08
        cmp #<($08)
        ; 9237 BNE hazard_next
        bne hazard_next
        ; 9239 LDA <<-$0F,X
        ldy #65
        lda (rRX),y
        ; 923B BEQ loc_9255
        beq loc_9255
        ; 923D LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 923F ADDA #$18
        clc
        adc #<($18)
        ; 9241 CMPA #$30
        cmp #<($30)
        ; 9243 BCS loc_9255
        bcc loc_9255
        ; 9245 LDA pl_x
        lda pl_x
        ; 9248 SUBA <<-$0C,X
        ldy #68
        sec
        sbc (rRX),y
        ; 924A ADDA #$08
        clc
        adc #<($08)
        ; 924C CMPA #$10
        cmp #<($10)
        ; 924E BHI loc_9255
        beq L175_
        bcs loc_9255
L175_:
        ; 9250 CLR <<-$0F,X
        ldy #65
        cla
        sta (rRX),y
        ; 9252 INC <$11,X
        ldy #97
        lda (rRX),y
        inc a
        sta (rRX),y
loc_9255:
        ; 9255 STB <slot_loop_count
        ldx rB
        stx slot_loop_count
        ; 9257 JSR step_anim_1sprite
        jsr step_anim_1sprite
        ; 925A JSR update_wave_flight
        jsr update_wave_flight
        ; 925D LDB <slot_loop_count
        ldx slot_loop_count
        stx rB
hazard_next:
        ; 925F LEAX <$20,X
        tax
        clc
        lda rRX
        adc #32
        sta rRX
        bcc L176_
        inc rRX+1
L176_:
        txa
        ; 9262 DECB 
        dec rB
        ; 9263 BNE hazard_loop
        bne hazard_loop
loc_9265:
        ; 9265 RTS 
        rts
update_dropped_object:
        ; 9266 LDA <<9,X
        ldy #89
        lda (rRX),y
        ; 9268 BNE loc_928D
        bne loc_928D
        ; 926A LDA <<-$0F,X
        ldy #65
        lda (rRX),y
        ; 926C BNE loc_927C
        bne loc_927C
        ; 926E LDA <-$2C,X
        ldy #36
        lda (rRX),y
        ; 9271 STA <<-$0C,X
        ldy #68
        sta (rRX),y
        ; 9273 LDA <-$2A,X
        ldy #38
        lda (rRX),y
        ; 9276 SUBA #$0C
        sec
        sbc #<($0C)
        ; 9278 STA <<-$0A,X
        ldy #70
        sta (rRX),y
        ; 927A BRA loc_928D
        bra loc_928D
loc_927C:
        ; 927C JSR step_anim_1sprite
        jsr step_anim_1sprite
        ; 927F LDD <<-$0A,X
        ldy #71
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 9281 ADDD ,X
        ldy #81
        tax
        clc
        lda rB
        adc (rRX),y
        sta rB
        txa
        dey
        adc (rRX),y
        ; 9283 STD <<-$0A,X
        ldy #70
        sta (rRX),y
        iny
        tax
        lda rB
        sta (rRX),y
        sax
        ; 9285 CMPA #$08
        cmp #<($08)
        ; 9287 BHI loc_928D
        beq L177_
        bcs loc_928D
L177_:
        ; 9289 CLR <<-$10,X
        ldy #64
        cla
        sta (rRX),y
        ; 928B CLR <<-$0F,X
        ldy #65
        cla
        sta (rRX),y
loc_928D:
        ; 928D RTS 
        rts
actor_airborne:
        ; 928E LDA <<-$0F,X
        ldy #65
        lda (rRX),y
        ; 9290 CMPA #$03
        cmp #<($03)
        ; 9292 LBEQ actor_attack_air
        jeq actor_attack_air
        ; 9296 JSR move_x_bounce
        jsr move_x_bounce
        ; 9299 LDD <<-$0A,X
        ldy #71
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 929B ADDD ,X
        ldy #81
        tax
        clc
        lda rB
        adc (rRX),y
        sta rB
        txa
        dey
        adc (rRX),y
        ; 929D STD <<-$0A,X
        ldy #70
        sta (rRX),y
        iny
        tax
        lda rB
        sta (rRX),y
        sax
        ; 929F ADDA #$10
        clc
        adc #<($10)
        ; 92A1 STD <$16,X
        ldy #102
        sta (rRX),y
        iny
        tax
        lda rB
        sta (rRX),y
        sax
        ; 92A4 CMPA #$F8
        cmp #<($F8)
        ; 92A6 BLS loc_92D2
        bcc loc_92D2
        beq loc_92D2
        ; 92A8 LDD #$0400
        stz rB
        lda #>($0400)
        ; 92AB STD ,X
        ldy #80
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 92AD CLR <<-$0A,X
        ldy #70
        cla
        sta (rRX),y
        ; 92AF LDA #$10
        lda #<($10)
        ; 92B1 STA <$16,X
        ldy #102
        sta (rRX),y
        ; 92B4 LDD <<-2,X
        ldy #79
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        tax
        ora rB
        sax
        ; 92B6 BNE loc_92C8
        bne loc_92C8
        ; 92B8 LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 92BA CMPA #$80
        cmp #<($80)
        ; 92BC BHI loc_92C3
        beq L178_
        bcs loc_92C3
L178_:
        ; 92BE LDD #$0100
        stz rB
        lda #>($0100)
        ; 92C1 BRA loc_92C6
        bra loc_92C6
loc_92C3:
        ; 92C3 LDD #$FF00
        stz rB
        lda #>($FF00)
loc_92C6:
        ; 92C6 STD <<-2,X
        ldy #78
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
loc_92C8:
        ; 92C8 LDA #$20
        lda #<($20)
        ; 92CA STA <<5,X
        ldy #85
        sta (rRX),y
        ; 92CC LDA #$02
        lda #<($02)
        ; 92CE STA <<-$0F,X
        ldy #65
        sta (rRX),y
        ; 92D0 BRA loc_9324
        jmp loc_9324
loc_92D2:
        ; 92D2 LDD ,X
        ldy #81
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ora #0
        ; 92D4 BMI loc_92DB
        bmi loc_92DB
        ; 92D6 SUBD #$0030
        tax
        sec
        lda rB
        sbc #<($0030)
        sta rB
        txa
        sbc #>($0030)
        ; 92D9 BRA loc_92E7
        bra loc_92E7
loc_92DB:
        ; 92DB SUBD #$0038
        tax
        sec
        lda rB
        sbc #<($0038)
        sta rB
        txa
        sbc #>($0038)
        ; 92DE CMPD #$FC00
        cmp #>($FC00)
        bne L179_
        ldx rB
        cpx #<($FC00)
L179_:
        ; 92E2 BCC loc_92E7
        bcs loc_92E7
        ; 92E4 LDD #$FC00
        stz rB
        lda #>($FC00)
loc_92E7:
        ; 92E7 STD ,X
        ldy #80
        sta (rRX),y
        iny
        tax
        lda rB
        sta (rRX),y
        sax
        ora #0
        bne L180_
        ldx rB
        beq L180_
        ldx #1
L180_:
        ; 92E9 BEQ loc_92ED
        beq loc_92ED
        ; 92EB BPL loc_9324
        bpl loc_9324
loc_92ED:
        ; 92ED JSR find_floor_for_object
        jsr find_floor_for_object
        ; 92F0 BCC loc_9324
        bcc loc_9324
        ; 92F2 LDB <<-$0F,X
        ldy #65
        tax
        lda (rRX),y
        sta rB
        sax
        ; 92F4 CMPB #$01
        ldx rB
        cpx #<($01)
        ; 92F6 BNE actor_land
        bne actor_land
        ; 92F8 CMPA <<5,X
        ldy #85
        cmp (rRX),y
        ; 92FA BNE actor_land
        bne actor_land
        ; 92FC LDB <<-3,X
        ldy #77
        tax
        lda (rRX),y
        sta rB
        sax
        ; 92FE CMPB #$01
        ldx rB
        cpx #<($01)
        ; 9300 BEQ loc_9324
        beq loc_9324
actor_land:
        ; 9302 STA <<-$0A,X
        ldy #70
        sta (rRX),y
        ; 9304 STA <<5,X
        ldy #85
        sta (rRX),y
        ; 9306 ADDA #$10
        clc
        adc #<($10)
        ; 9308 STA <$16,X
        ldy #102
        sta (rRX),y
        ; 930B LDD #$0000
        stz rB
        lda #>($0000)
        ; 930E STD ,X
        ldy #80
        sta (rRX),y
        iny
        tax
        lda rB
        sta (rRX),y
        sax
        ; 9310 STA <<-$0F,X
        ldy #65
        sta (rRX),y
        ; 9312 LDB <<-2,X
        ldy #78
        tax
        lda (rRX),y
        sta rB
        sax
        ; 9314 BPL loc_9318
        bpl loc_9318
        ; 9316 LDA #$02
        lda #<($02)
loc_9318:
        ; 9318 CMPA <<-3,X
        ldy #77
        cmp (rRX),y
        ; 931A BEQ loc_9324
        beq loc_9324
        ; 931C STA <<-3,X
        ldy #77
        sta (rRX),y
        ; 931E JSR set_anim_from_state
        jsr set_anim_from_state
        ; 9321 JMP set_velocity_for_dir
        jmp set_velocity_for_dir
loc_9324:
        ; 9324 RTS 
        rts
check_attack:
        ; 9325 LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 9327 ADDA #$18
        clc
        adc #<($18)
        ; 9329 CMPA #$30
        cmp #<($30)
        ; 932B BCS attack_none
        bcc attack_none
        ; 932D JSR get_difficulty_record
        jsr get_difficulty_record
        ; 9330 LDA <<3,U
        ldy #83
        lda (rRU),y
        ; 9332 STA <tmp_50
        sta tmp_50
        ; 9334 LDA <<4,X
        ldy #84
        lda (rRX),y
        ; 9336 CMPA #$0A
        cmp #<($0A)
        ; 9338 BCC attack_none
        bcs attack_none
        ; 933A LDA <<3,X
        ldy #83
        lda (rRX),y
        ; 933C CMPA #$06
        cmp #<($06)
        ; 933E BHI attack_none
        beq L181_
        bcs attack_none
L181_:
        ; 9340 LSLA 
        asl a
        ; 9341 LDU #enemy_attack_check_tbl
        ldx #<(enemy_attack_check_tbl-80)
        stx rRU
        ldx #>(enemy_attack_check_tbl-80)
        stx rRU+1
        ; 9344 JMP [A,U]
        clc
        adc #80
        tay
        lda (rRU),y
        sta rJ+1
        iny
        lda (rRU),y
        sta rJ
        jmp (rJ+$2000)
attack_none:
        ; 9346 CLRA 
        cla
        clc
        ; 9347 RTS 
        rts
attack_jump_kick_level:
        ; 9348 INC <<$0D,X
        ldy #93
        lda (rRX),y
        inc a
        sta (rRX),y
        ; 934A LDB <<$0D,X
        ldy #93
        lda (rRX),y
        sta rB
        ; 934C CMPB <tmp_50
        ldx rB
        cpx tmp_50
        ; 934E BEQ start_jump_kick
        beq start_jump_kick
        ; 9350 LDA pl_y
        lda pl_y
        ; 9353 CMPA <<-$0A,X
        ldy #70
        cmp (rRX),y
        ; 9355 BNE loc_9399
        bne loc_9399
        ; 9357 LDA <<-3,X
        ldy #77
        lda (rRX),y
        ; 9359 BEQ loc_935F
        beq loc_935F
        ; 935B LDA #$50
        lda #<($50)
        ; 935D BRA loc_9361
        bra loc_9361
loc_935F:
        ; 935F LDA #$B0
        lda #<($B0)
loc_9361:
        ; 9361 ADDA pl_x
        clc
        adc pl_x
        ; 9364 SUBA <<-$0C,X
        ldy #68
        sec
        sbc (rRX),y
        ; 9366 CMPA #$10
        cmp #<($10)
        ; 9368 BCC loc_9399
        bcs loc_9399
start_jump_kick:
        ; 936A CLR <<$0D,X
        ldy #93
        cla
        sta (rRX),y
        ; 936C LDB #$03
        ldx #<($03)
        stx rB
        ; 936E STB <<-$0F,X
        ldy #65
        lda rB
        sta (rRX),y
        ; 9370 LDD #$0380
        ldx #<($0380)
        stx rB
        lda #>($0380)
        ; 9373 STD ,X
        ldy #80
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 9375 LDA <<-3,X
        ldy #77
        lda (rRX),y
        ; 9377 BEQ loc_937E
        beq loc_937E
        ; 9379 LDD #$FE00
        stz rB
        lda #>($FE00)
        ; 937C BRA loc_9381
        bra loc_9381
loc_937E:
        ; 937E LDD #$0200
        stz rB
        lda #>($0200)
loc_9381:
        ; 9381 STD <<-2,X
        ldy #78
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 9383 LDA <<-$0F,X
        ldy #65
        lda (rRX),y
        ; 9385 STA <<$0C,X
        ldy #92
        sta (rRX),y
        ; 9387 LDA #$12
        lda #<($12)
        ; 9389 STA <<-$0F,X
        ldy #65
        sta (rRX),y
        ; 938B LDA #$10
        lda #<($10)
        ; 938D STA <<$0A,X
        ldy #90
        sta (rRX),y
        ; 938F LDD #$554E
        ldx #<($554E)
        stx rB
        lda #>($554E)
        ; 9392 STA <<-8,X
        ldy #72
        sta (rRX),y
        ; 9394 STB <$18,X
        ldy #104
        tax
        lda rB
        sta (rRX),y
        sax
        ; 9397 COMA 
        eor #$FF
        sec
        ; 9398 RTS 
        rts
loc_9399:
        ; 9399 CLRA 
        cla
        clc
        ; 939A RTS 
        rts
attack_flying_kick:
        ; 939B INC <<$0D,X
        ldy #93
        lda (rRX),y
        inc a
        sta (rRX),y
        ; 939D LDB <<$0D,X
        ldy #93
        lda (rRX),y
        sta rB
        ; 939F CMPB <tmp_50
        ldx rB
        cpx tmp_50
        ; 93A1 BEQ start_flying_kick
        beq start_flying_kick
        ; 93A3 LDA pl_y
        lda pl_y
        ; 93A6 CMPA <<-$0A,X
        ldy #70
        cmp (rRX),y
        ; 93A8 BNE loc_93EF
        jne loc_93EF
        ; 93AA LDA <<-3,X
        ldy #77
        lda (rRX),y
        ; 93AC BEQ loc_93B2
        beq loc_93B2
        ; 93AE LDA #$40
        lda #<($40)
        ; 93B0 BRA loc_93B4
        bra loc_93B4
loc_93B2:
        ; 93B2 LDA #$C0
        lda #<($C0)
loc_93B4:
        ; 93B4 ADDA pl_x
        clc
        adc pl_x
        ; 93B7 SUBA <<-$0C,X
        ldy #68
        sec
        sbc (rRX),y
        ; 93B9 CMPA #$10
        cmp #<($10)
        ; 93BB BCC loc_93EF
        bcs loc_93EF
start_flying_kick:
        ; 93BD CLR <<$0D,X
        ldy #93
        cla
        sta (rRX),y
        ; 93BF LDB #$03
        ldx #<($03)
        stx rB
        ; 93C1 STB <<-$0F,X
        ldy #65
        lda rB
        sta (rRX),y
        ; 93C3 LDB <<-$0C,X
        ldy #68
        lda (rRX),y
        sta rB
        ; 93C5 LDA <<-3,X
        ldy #77
        lda (rRX),y
        ; 93C7 BEQ loc_93D0
        beq loc_93D0
        ; 93C9 LDU #$FE00
        ldx #<($FE00-80)
        stx rRU
        ldx #>($FE00-80)
        stx rRU+1
        ; 93CC SUBB #$40
        lda rB
        sec
        sbc #<($40)
        sta rB
        ; 93CE BRA loc_93D5
        bra loc_93D5
loc_93D0:
        ; 93D0 LDU #$0200
        ldx #<($0200-80)
        stx rRU
        ldx #>($0200-80)
        stx rRU+1
        ; 93D3 ADDB #$40
        lda rB
        clc
        adc #<($40)
        sta rB
loc_93D5:
        ; 93D5 STU <<-2,X
        ldy #79
        clc
        lda rRU
        adc #80
        sta (rRX),y
        dey
        lda rRU+1
        adc #0
        sta (rRX),y
        ; 93D7 STB <<9,X
        ldy #89
        lda rB
        sta (rRX),y
        ; 93D9 LDA <<-$0F,X
        ldy #65
        lda (rRX),y
        ; 93DB STA <<$0C,X
        ldy #92
        sta (rRX),y
        ; 93DD LDA #$13
        lda #<($13)
        ; 93DF STA <<-$0F,X
        ldy #65
        sta (rRX),y
        ; 93E1 LDA #$10
        lda #<($10)
        ; 93E3 STA <<$0A,X
        ldy #90
        sta (rRX),y
        ; 93E5 LDD #$554E
        ldx #<($554E)
        stx rB
        lda #>($554E)
        ; 93E8 STA <<-8,X
        ldy #72
        sta (rRX),y
        ; 93EA STB <$18,X
        ldy #104
        tax
        lda rB
        sta (rRX),y
        sax
        ; 93ED COMA 
        eor #$FF
        sec
        ; 93EE RTS 
        rts
loc_93EF:
        ; 93EF CLRA 
        cla
        clc
        ; 93F0 RTS 
        rts
attack_jump_kick_any:
        ; 93F1 INC <<$0D,X
        ldy #93
        lda (rRX),y
        inc a
        sta (rRX),y
        ; 93F3 LDB <<$0D,X
        ldy #93
        lda (rRX),y
        sta rB
        ; 93F5 CMPB <tmp_50
        ldx rB
        cpx tmp_50
        ; 93F7 BEQ start_jump_kick_any
        beq start_jump_kick_any
        ; 93F9 LDA <<-3,X
        ldy #77
        lda (rRX),y
        ; 93FB BEQ loc_9401
        beq loc_9401
        ; 93FD LDA #$50
        lda #<($50)
        ; 93FF BRA loc_9403
        bra loc_9403
loc_9401:
        ; 9401 LDA #$B0
        lda #<($B0)
loc_9403:
        ; 9403 ADDA pl_x
        clc
        adc pl_x
        ; 9406 SUBA <<-$0C,X
        ldy #68
        sec
        sbc (rRX),y
        ; 9408 CMPA #$10
        cmp #<($10)
        ; 940A BCC loc_943B
        bcs loc_943B
start_jump_kick_any:
        ; 940C CLR <<$0D,X
        ldy #93
        cla
        sta (rRX),y
        ; 940E LDB #$03
        ldx #<($03)
        stx rB
        ; 9410 STB <<-$0F,X
        ldy #65
        lda rB
        sta (rRX),y
        ; 9412 LDD #$0380
        ldx #<($0380)
        stx rB
        lda #>($0380)
        ; 9415 STD ,X
        ldy #80
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 9417 LDA <<-3,X
        ldy #77
        lda (rRX),y
        ; 9419 BEQ loc_9420
        beq loc_9420
        ; 941B LDD #$FE00
        stz rB
        lda #>($FE00)
        ; 941E BRA loc_9423
        bra loc_9423
loc_9420:
        ; 9420 LDD #$0200
        stz rB
        lda #>($0200)
loc_9423:
        ; 9423 STD <<-2,X
        ldy #78
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 9425 LDA <<-$0F,X
        ldy #65
        lda (rRX),y
        ; 9427 STA <<$0C,X
        ldy #92
        sta (rRX),y
        ; 9429 LDA #$12
        lda #<($12)
        ; 942B STA <<-$0F,X
        ldy #65
        sta (rRX),y
        ; 942D LDA #$10
        lda #<($10)
        ; 942F STA <<$0A,X
        ldy #90
        sta (rRX),y
        ; 9431 LDD #$554E
        ldx #<($554E)
        stx rB
        lda #>($554E)
        ; 9434 STA <<-8,X
        ldy #72
        sta (rRX),y
        ; 9436 STB <$18,X
        ldy #104
        tax
        lda rB
        sta (rRX),y
        sax
        ; 9439 COMA 
        eor #$FF
        sec
        ; 943A RTS 
        rts
loc_943B:
        ; 943B CLRA 
        cla
        clc
        ; 943C RTS 
        rts
attack_charge:
        ; 943D INC <<$0D,X
        ldy #93
        lda (rRX),y
        inc a
        sta (rRX),y
        ; 943F LDB <<$0D,X
        ldy #93
        lda (rRX),y
        sta rB
        ; 9441 CMPB <tmp_50
        ldx rB
        cpx tmp_50
        ; 9443 BEQ start_charge
        beq start_charge
        ; 9445 LDA pl_y
        lda pl_y
        ; 9448 CMPA <<-$0A,X
        ldy #70
        cmp (rRX),y
        ; 944A BNE loc_9481
        jne loc_9481
        ; 944C LDA <<-3,X
        ldy #77
        lda (rRX),y
        ; 944E BEQ loc_9454
        beq loc_9454
        ; 9450 LDA #$40
        lda #<($40)
        ; 9452 BRA loc_9456
        bra loc_9456
loc_9454:
        ; 9454 LDA #$C0
        lda #<($C0)
loc_9456:
        ; 9456 ADDA pl_x
        clc
        adc pl_x
        ; 9459 SUBA <<-$0C,X
        ldy #68
        sec
        sbc (rRX),y
        ; 945B CMPA #$10
        cmp #<($10)
        ; 945D BCC loc_9481
        bcs loc_9481
start_charge:
        ; 945F CLR <<$0D,X
        ldy #93
        cla
        sta (rRX),y
        ; 9461 LDB #$03
        ldx #<($03)
        stx rB
        ; 9463 STB <<-$0F,X
        ldy #65
        lda rB
        sta (rRX),y
        ; 9465 LDB <<-$0C,X
        ldy #68
        lda (rRX),y
        sta rB
        ; 9467 LDA <<-3,X
        ldy #77
        lda (rRX),y
        ; 9469 BEQ loc_9472
        beq loc_9472
        ; 946B LDU #$FF00
        ldx #<($FF00-80)
        stx rRU
        ldx #>($FF00-80)
        stx rRU+1
        ; 946E SUBB #$40
        lda rB
        sec
        sbc #<($40)
        sta rB
        ; 9470 BRA loc_9477
        bra loc_9477
loc_9472:
        ; 9472 LDU #$0100
        ldx #<($0100-80)
        stx rRU
        ldx #>($0100-80)
        stx rRU+1
        ; 9475 ADDB #$40
        lda rB
        clc
        adc #<($40)
        sta rB
loc_9477:
        ; 9477 STB <<9,X
        ldy #89
        lda rB
        sta (rRX),y
        ; 9479 TFR U,D
        clc
        lda rRU
        adc #80
        sta rB
        lda rRU+1
        adc #0
        ; 947B ADDD <<-2,X
        ldy #79
        tax
        clc
        lda rB
        adc (rRX),y
        sta rB
        txa
        dey
        adc (rRX),y
        ; 947D STD <<-2,X
        ldy #78
        sta (rRX),y
        iny
        tax
        lda rB
        sta (rRX),y
        sax
        ; 947F COMA 
        eor #$FF
        sec
        ; 9480 RTS 
        rts
loc_9481:
        ; 9481 CLRA 
        cla
        clc
        ; 9482 RTS 
        rts
attack_never:
        ; 9483 CLRA 
        cla
        clc
        ; 9484 RTS 
        rts
actor_attack_air:
        ; 9485 LDA <<3,X
        ldy #83
        lda (rRX),y
        ; 9487 CMPA #$06
        cmp #<($06)
        ; 9489 BHI air_rts
        beq L182_
        bcs air_rts
L182_:
        ; 948B LSLA 
        asl a
        ; 948C LDU #enemy_air_update_tbl
        ldx #<(enemy_air_update_tbl-80)
        stx rRU
        ldx #>(enemy_air_update_tbl-80)
        stx rRU+1
        ; 948F JMP [A,U]
        clc
        adc #80
        tay
        lda (rRU),y
        sta rJ+1
        iny
        lda (rRU),y
        sta rJ
        jmp (rJ+$2000)
air_rts:
        ; 9491 RTS 
        rts
air_jump_kick:
        ; 9492 JSR move_attack_pose
        jsr move_attack_pose
        ; 9495 LDA <<-$0A,X
        ldy #70
        lda (rRX),y
        ; 9497 LDB <<-$0C,X
        ldy #68
        tax
        lda (rRX),y
        sta rB
        sax
        ; 9499 ADDB #$10
        tax
        lda rB
        clc
        adc #<($10)
        sta rB
        sax
        ; 949B CMPB #$20
        ldx rB
        cpx #<($20)
        ; 949D BCS loc_94BF
        bcc loc_94BF
        ; 949F LDD ,X
        ldy #81
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ora #0
        ; 94A1 BMI loc_94A8
        bmi loc_94A8
        ; 94A3 SUBD #$0030
        tax
        sec
        lda rB
        sbc #<($0030)
        sta rB
        txa
        sbc #>($0030)
        ; 94A6 BRA loc_94B4
        bra loc_94B4
loc_94A8:
        ; 94A8 SUBD #$0038
        tax
        sec
        lda rB
        sbc #<($0038)
        sta rB
        txa
        sbc #>($0038)
        ; 94AB CMPD #$FC00
        cmp #>($FC00)
        bne L183_
        ldx rB
        cpx #<($FC00)
L183_:
        ; 94AF BCC loc_94B4
        bcs loc_94B4
        ; 94B1 LDD #$FC00
        stz rB
        lda #>($FC00)
loc_94B4:
        ; 94B4 STD ,X
        ldy #80
        sta (rRX),y
        iny
        tax
        lda rB
        sta (rRX),y
        sax
        ora #0
        ; 94B6 BPL loc_94E0
        bpl loc_94E0
        ; 94B8 JSR find_floor_for_object
        jsr find_floor_for_object
        ; 94BB BCC loc_94E0
        bcc loc_94E0
        ; 94BD STA <<5,X
        ldy #85
        sta (rRX),y
loc_94BF:
        ; 94BF STA <<-$0A,X
        ldy #70
        sta (rRX),y
        ; 94C1 ADDA #$10
        clc
        adc #<($10)
        ; 94C3 STA <$16,X
        ldy #102
        sta (rRX),y
        ; 94C6 LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 94C8 STA <$14,X
        ldy #100
        sta (rRX),y
        ; 94CB LDD #$0000
        stz rB
        lda #>($0000)
        ; 94CE STD ,X
        ldy #80
        sta (rRX),y
        iny
        tax
        lda rB
        sta (rRX),y
        sax
        ; 94D0 STA <<-$0F,X
        ldy #65
        sta (rRX),y
        ; 94D2 LDB <<-2,X
        ldy #78
        tax
        lda (rRX),y
        sta rB
        sax
        ; 94D4 BPL loc_94D8
        bpl loc_94D8
        ; 94D6 LDA #$02
        lda #<($02)
loc_94D8:
        ; 94D8 STA <<-3,X
        ldy #77
        sta (rRX),y
        ; 94DA JSR set_anim_from_state
        jsr set_anim_from_state
        ; 94DD JMP set_velocity_for_dir
        jmp set_velocity_for_dir
loc_94E0:
        ; 94E0 RTS 
        rts
air_flying_kick:
        ; 94E1 JSR move_attack_pose
        jsr move_attack_pose
        ; 94E4 LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 94E6 ADDA #$10
        clc
        adc #<($10)
        ; 94E8 CMPA #$20
        cmp #<($20)
        ; 94EA BCS loc_94FA
        bcc loc_94FA
        ; 94EC LDA <<9,X
        ldy #89
        lda (rRX),y
        ; 94EE SUBA <<-$0C,X
        ldy #68
        sec
        sbc (rRX),y
        ; 94F0 ADDA #$08
        clc
        adc #<($08)
        ; 94F2 CMPA #$10
        cmp #<($10)
        ; 94F4 BCC loc_951B
        bcs loc_951B
        ; 94F6 LDA <<5,X
        ldy #85
        lda (rRX),y
        ; 94F8 STA <<-$0A,X
        ldy #70
        sta (rRX),y
loc_94FA:
        ; 94FA LDA <<-$0A,X
        ldy #70
        lda (rRX),y
        ; 94FC ADDA #$10
        clc
        adc #<($10)
        ; 94FE STA <$16,X
        ldy #102
        sta (rRX),y
        ; 9501 LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 9503 STA <$14,X
        ldy #100
        sta (rRX),y
        ; 9506 LDD #$0000
        stz rB
        lda #>($0000)
        ; 9509 STD ,X
        ldy #80
        sta (rRX),y
        iny
        tax
        lda rB
        sta (rRX),y
        sax
        ; 950B STA <<-$0F,X
        ldy #65
        sta (rRX),y
        ; 950D LDB <<-2,X
        ldy #78
        tax
        lda (rRX),y
        sta rB
        sax
        ; 950F BPL loc_9513
        bpl loc_9513
        ; 9511 LDA #$02
        lda #<($02)
loc_9513:
        ; 9513 STA <<-3,X
        ldy #77
        sta (rRX),y
        ; 9515 JSR set_anim_from_state
        jsr set_anim_from_state
        ; 9518 JMP set_velocity_for_dir
        jmp set_velocity_for_dir
loc_951B:
        ; 951B RTS 
        rts
air_jump_kick_deep:
        ; 951C JSR move_attack_pose
        jsr move_attack_pose
        ; 951F LDA <<-$0A,X
        ldy #70
        lda (rRX),y
        ; 9521 LDB <<-$0C,X
        ldy #68
        tax
        lda (rRX),y
        sta rB
        sax
        ; 9523 ADDB #$10
        tax
        lda rB
        clc
        adc #<($10)
        sta rB
        sax
        ; 9525 CMPB #$20
        ldx rB
        cpx #<($20)
        ; 9527 BCS loc_9553
        bcc loc_9553
        ; 9529 LDD ,X
        ldy #81
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ora #0
        ; 952B BMI loc_9532
        bmi loc_9532
        ; 952D SUBD #$0030
        tax
        sec
        lda rB
        sbc #<($0030)
        sta rB
        txa
        sbc #>($0030)
        ; 9530 BRA loc_953E
        bra loc_953E
loc_9532:
        ; 9532 SUBD #$0038
        tax
        sec
        lda rB
        sbc #<($0038)
        sta rB
        txa
        sbc #>($0038)
        ; 9535 CMPD #$FC00
        cmp #>($FC00)
        bne L184_
        ldx rB
        cpx #<($FC00)
L184_:
        ; 9539 BCC loc_953E
        bcs loc_953E
        ; 953B LDD #$FC00
        stz rB
        lda #>($FC00)
loc_953E:
        ; 953E STD ,X
        ldy #80
        sta (rRX),y
        iny
        tax
        lda rB
        sta (rRX),y
        sax
        ora #0
        ; 9540 BPL loc_9574
        bpl loc_9574
        ; 9542 JSR find_floor_for_object
        jsr find_floor_for_object
        ; 9545 BCC loc_9574
        bcc loc_9574
        ; 9547 LDB <frame_count_lo
        ldx frame_count_lo
        stx rB
        ; 9549 ANDB #$0F
        tax
        lda rB
        and #<($0F)
        sta rB
        sax
        ; 954B BEQ loc_9551
        beq loc_9551
        ; 954D CMPA #$20
        cmp #<($20)
        ; 954F BNE loc_9574
        bne loc_9574
loc_9551:
        ; 9551 STA <<5,X
        ldy #85
        sta (rRX),y
loc_9553:
        ; 9553 STA <<-$0A,X
        ldy #70
        sta (rRX),y
        ; 9555 ADDA #$10
        clc
        adc #<($10)
        ; 9557 STA <$16,X
        ldy #102
        sta (rRX),y
        ; 955A LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 955C STA <$14,X
        ldy #100
        sta (rRX),y
        ; 955F LDD #$0000
        stz rB
        lda #>($0000)
        ; 9562 STD ,X
        ldy #80
        sta (rRX),y
        iny
        tax
        lda rB
        sta (rRX),y
        sax
        ; 9564 STA <<-$0F,X
        ldy #65
        sta (rRX),y
        ; 9566 LDB <<-2,X
        ldy #78
        tax
        lda (rRX),y
        sta rB
        sax
        ; 9568 BPL loc_956C
        bpl loc_956C
        ; 956A LDA #$02
        lda #<($02)
loc_956C:
        ; 956C STA <<-3,X
        ldy #77
        sta (rRX),y
        ; 956E JSR set_anim_from_state
        jsr set_anim_from_state
        ; 9571 JMP set_velocity_for_dir
        jmp set_velocity_for_dir
loc_9574:
        ; 9574 RTS 
        rts
air_charge:
        ; 9575 JSR move_x_bounce
        jsr move_x_bounce
        ; 9578 JSR check_ledge
        jsr check_ledge
        ; 957B BCC loc_9590
        bcc loc_9590
        ; 957D LDU #$0100
        ldx #<($0100-80)
        stx rRU
        ldx #>($0100-80)
        stx rRU+1
        ; 9580 LDA <<-3,X
        ldy #77
        lda (rRX),y
        ; 9582 BEQ loc_9587
        beq loc_9587
        ; 9584 LDU #$FF00
        ldx #<($FF00-80)
        stx rRU
        ldx #>($FF00-80)
        stx rRU+1
loc_9587:
        ; 9587 STU <<-2,X
        ldy #79
        tax
        clc
        lda rRU
        adc #80
        sta (rRX),y
        dey
        lda rRU+1
        adc #0
        sta (rRX),y
        sax
        ; 9589 LDU #$0280
        ldx #<($0280-80)
        stx rRU
        ldx #>($0280-80)
        stx rRU+1
        ; 958C STU ,X
        ldy #81
        tax
        clc
        lda rRU
        adc #80
        sta (rRX),y
        dey
        lda rRU+1
        adc #0
        sta (rRX),y
        sax
        ; 958E BRA loc_959D
        bra loc_959D
loc_9590:
        ; 9590 LDA <<9,X
        ldy #89
        lda (rRX),y
        ; 9592 SUBA <<-$0C,X
        ldy #68
        sec
        sbc (rRX),y
        ; 9594 ADDA #$08
        clc
        adc #<($08)
        ; 9596 CMPA #$10
        cmp #<($10)
        ; 9598 BCC loc_95AD
        bcs loc_95AD
        ; 959A LDD #$0000
        stz rB
        lda #>($0000)
loc_959D:
        ; 959D STA <<-$0F,X
        ldy #65
        sta (rRX),y
        ; 959F LDB <<-2,X
        ldy #78
        tax
        lda (rRX),y
        sta rB
        sax
        ; 95A1 BPL loc_95A5
        bpl loc_95A5
        ; 95A3 LDA #$02
        lda #<($02)
loc_95A5:
        ; 95A5 STA <<-3,X
        ldy #77
        sta (rRX),y
        ; 95A7 JSR set_anim_from_state
        jsr set_anim_from_state
        ; 95AA JMP set_velocity_for_dir
        jmp set_velocity_for_dir
loc_95AD:
        ; 95AD RTS 
        rts
air_jump_kick_alias:
        ; 95AE JMP air_jump_kick
        jmp air_jump_kick
actor_knocked_out:
        ; 95B1 LDA <<8,X
        ldy #88
        lda (rRX),y
        ; 95B3 CMPA #$FF
        cmp #<($FF)
        ; 95B5 BEQ loc_960F
        jeq loc_960F
        ; 95B7 LDA <frame_count_lo
        lda frame_count_lo
        ; 95B9 ANDA #$03
        and #<($03)
        ; 95BB BNE loc_95CD
        bne loc_95CD
        ; 95BD INC <<9,X
        ldy #89
        lda (rRX),y
        inc a
        sta (rRX),y
        ; 95BF LDB <<9,X
        ldy #89
        lda (rRX),y
        sta rB
        ; 95C1 ANDB #$03
        lda rB
        and #<($03)
        sta rB
        ; 95C3 STB <<9,X
        ldy #89
        lda rB
        sta (rRX),y
        ; 95C5 LDA <<9,X
        ldy #89
        lda (rRX),y
        ; 95C7 LDU #enemy_spin_frame_tbl
        ldx #<(enemy_spin_frame_tbl-80)
        stx rRU
        ldx #>(enemy_spin_frame_tbl-80)
        stx rRU+1
        ; 95CA LSLA 
        asl a
        ; 95CB JSR [A,U]
        clc
        adc #80
        tay
        lda (rRU),y
        sta rJ+1
        iny
        lda (rRU),y
        sta rJ
        jsr rcall_J
loc_95CD:
        ; 95CD LDD <<-$0A,X
        ldy #71
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 95CF ADDD ,X
        ldy #81
        tax
        clc
        lda rB
        adc (rRX),y
        sta rB
        txa
        dey
        adc (rRX),y
        ; 95D1 STD <<-$0A,X
        ldy #70
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 95D3 LDD <$16,X
        ldy #103
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 95D6 ADDD ,X
        ldy #81
        tax
        clc
        lda rB
        adc (rRX),y
        sta rB
        txa
        dey
        adc (rRX),y
        ; 95D8 STD <$16,X
        ldy #102
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 95DB LDD <<-$0C,X
        ldy #69
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 95DD ADDD <<-2,X
        ldy #79
        tax
        clc
        lda rB
        adc (rRX),y
        sta rB
        txa
        dey
        adc (rRX),y
        ; 95DF STD <<-$0C,X
        ldy #68
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 95E1 LDD <$14,X
        ldy #101
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 95E4 ADDD <<-2,X
        ldy #79
        tax
        clc
        lda rB
        adc (rRX),y
        sta rB
        txa
        dey
        adc (rRX),y
        ; 95E6 STD <$14,X
        ldy #100
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 95E9 LDA <<-$0A,X
        ldy #70
        lda (rRX),y
        ; 95EB ADDA #$08
        clc
        adc #<($08)
        ; 95ED CMPA #$10
        cmp #<($10)
        ; 95EF BCS loc_95F9
        bcc loc_95F9
        ; 95F1 LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 95F3 ADDA #$08
        clc
        adc #<($08)
        ; 95F5 CMPA #$10
        cmp #<($10)
        ; 95F7 BHI loc_960F
        beq L185_
        bcs loc_960F
L185_:
loc_95F9:
        ; 95F9 CLR <<-$10,X
        ldy #64
        cla
        sta (rRX),y
        ; 95FB CLR <$10,X
        ldy #96
        cla
        sta (rRX),y
        ; 95FE CLR <<-$0F,X
        ldy #65
        cla
        sta (rRX),y
        ; 9600 CLR <$11,X
        ldy #97
        cla
        sta (rRX),y
        ; 9603 CLR <<8,X
        ldy #88
        cla
        sta (rRX),y
        ; 9605 CLR <$28,X
        ldy #120
        cla
        sta (rRX),y
        ; 9608 PSHS X
        ldx rRX
        phx
        ldx rRX+1
        phx
        ; 960A JSR assign_enemy_types
        jsr assign_enemy_types
        ; 960D PULS X
        plx
        stx rRX+1
        plx
        stx rRX
loc_960F:
        ; 960F LDA <<-$0F,X
        ldy #65
        lda (rRX),y
        ; 9611 CMPA #$04
        cmp #<($04)
        ; 9613 BEQ loc_962A
        beq loc_962A
        ; 9615 LDD ,X
        ldy #81
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 9617 CMPD #$0400
        cmp #>($0400)
        bne L186_
        ldx rB
        cpx #<($0400)
L186_:
        ; 961B BCS loc_9625
        bcc loc_9625
        ; 961D CMPD #$F900
        cmp #>($F900)
        bne L187_
        ldx rB
        cpx #<($F900)
L187_:
        ; 9621 BHI loc_9625
        beq L188_
        bcs loc_9625
L188_:
        ; 9623 BRA loc_962A
        bra loc_962A
loc_9625:
        ; 9625 ADDD #$FFD0
        tax
        clc
        lda rB
        adc #<($FFD0)
        sta rB
        txa
        adc #>($FFD0)
        ; 9628 STD ,X
        ldy #80
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
loc_962A:
        ; 962A RTS 
        rts
spin_frame_0:
        ; 962B LDD <<-$0A,X
        ldy #71
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 962D ADDA #$08
        clc
        adc #<($08)
        ; 962F STD <<-$0A,X
        ldy #70
        sta (rRX),y
        iny
        tax
        lda rB
        sta (rRX),y
        sax
        ; 9631 STD <$16,X
        ldy #102
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 9634 LDD <<-$0C,X
        ldy #69
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 9636 ADDA #$08
        clc
        adc #<($08)
        ; 9638 STD <<-$0C,X
        ldy #68
        sta (rRX),y
        iny
        tax
        lda rB
        sta (rRX),y
        sax
        ; 963A SUBA #$10
        sec
        sbc #<($10)
        ; 963C STD <$14,X
        ldy #100
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 963F LDA #$90
        lda #<($90)
        ; 9641 LDB <<-7,X
        ldy #73
        tax
        lda (rRX),y
        sta rB
        sax
        ; 9643 ANDB #$0F
        tax
        lda rB
        and #<($0F)
        sta rB
        sax
        ; 9645 STD <<-8,X
        ldy #72
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 9647 LDA #$98
        lda #<($98)
        ; 9649 STD <$18,X
        ldy #104
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 964C RTS 
        rts
spin_frame_1:
        ; 964D LDD <<-$0A,X
        ldy #71
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 964F SUBA #$08
        sec
        sbc #<($08)
        ; 9651 STD <<-$0A,X
        ldy #70
        sta (rRX),y
        iny
        tax
        lda rB
        sta (rRX),y
        sax
        ; 9653 ADDA #$10
        clc
        adc #<($10)
        ; 9655 STD <$16,X
        ldy #102
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 9658 LDD <<-$0C,X
        ldy #69
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 965A SUBA #$08
        sec
        sbc #<($08)
        ; 965C STD <<-$0C,X
        ldy #68
        sta (rRX),y
        iny
        tax
        lda rB
        sta (rRX),y
        sax
        ; 965E STD <$14,X
        ldy #100
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 9661 LDA #$85
        lda #<($85)
        ; 9663 LDB <<-7,X
        ldy #73
        tax
        lda (rRX),y
        sta rB
        sax
        ; 9665 ANDB #$0F
        tax
        lda rB
        and #<($0F)
        sta rB
        sax
        ; 9667 ORB #$40
        tax
        lda rB
        ora #<($40)
        sta rB
        sax
        ; 9669 STD <<-8,X
        ldy #72
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 966B LDA #$8D
        lda #<($8D)
        ; 966D STD <$18,X
        ldy #104
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 9670 RTS 
        rts
spin_frame_2:
        ; 9671 LDD <<-$0A,X
        ldy #71
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 9673 ADDA #$08
        clc
        adc #<($08)
        ; 9675 STD <<-$0A,X
        ldy #70
        sta (rRX),y
        iny
        tax
        lda rB
        sta (rRX),y
        sax
        ; 9677 STD <$16,X
        ldy #102
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 967A LDD <<-$0C,X
        ldy #69
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 967C ADDA #$08
        clc
        adc #<($08)
        ; 967E STD <<-$0C,X
        ldy #68
        sta (rRX),y
        iny
        tax
        lda rB
        sta (rRX),y
        sax
        ; 9680 SUBA #$10
        sec
        sbc #<($10)
        ; 9682 STD <$14,X
        ldy #100
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 9685 LDA #$98
        lda #<($98)
        ; 9687 LDB <<-7,X
        ldy #73
        tax
        lda (rRX),y
        sta rB
        sax
        ; 9689 ANDB #$0F
        tax
        lda rB
        and #<($0F)
        sta rB
        sax
        ; 968B ORB #$80
        tax
        lda rB
        ora #<($80)
        sta rB
        sax
        ; 968D STD <<-8,X
        ldy #72
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 968F LDA #$90
        lda #<($90)
        ; 9691 STD <$18,X
        ldy #104
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 9694 RTS 
        rts
spin_frame_3:
        ; 9695 LDD <<-$0A,X
        ldy #71
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 9697 SUBA #$08
        sec
        sbc #<($08)
        ; 9699 STD <<-$0A,X
        ldy #70
        sta (rRX),y
        iny
        tax
        lda rB
        sta (rRX),y
        sax
        ; 969B ADDA #$10
        clc
        adc #<($10)
        ; 969D STD <$16,X
        ldy #102
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 96A0 LDD <<-$0C,X
        ldy #69
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 96A2 SUBA #$08
        sec
        sbc #<($08)
        ; 96A4 STD <<-$0C,X
        ldy #68
        sta (rRX),y
        iny
        tax
        lda rB
        sta (rRX),y
        sax
        ; 96A6 STD <$14,X
        ldy #100
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 96A9 LDA #$8D
        lda #<($8D)
        ; 96AB LDB <<-7,X
        ldy #73
        tax
        lda (rRX),y
        sta rB
        sax
        ; 96AD ANDB #$0F
        tax
        lda rB
        and #<($0F)
        sta rB
        sax
        ; 96AF STD <<-8,X
        ldy #72
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 96B1 LDA #$85
        lda #<($85)
        ; 96B3 STD <$18,X
        ldy #104
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 96B6 RTS 
        rts
actor_slide:
        ; 96B7 LDD <<-$0C,X
        ldy #69
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 96B9 ADDD <<-2,X
        ldy #79
        tax
        clc
        lda rB
        adc (rRX),y
        sta rB
        txa
        dey
        adc (rRX),y
        ; 96BB STD <<-$0C,X
        ldy #68
        sta (rRX),y
        iny
        tax
        lda rB
        sta (rRX),y
        sax
        ; 96BD STD <$14,X
        ldy #100
        sta (rRX),y
        iny
        tax
        lda rB
        sta (rRX),y
        sax
        ; 96C0 ADDA #$10
        clc
        adc #<($10)
        ; 96C2 CMPA #$20
        cmp #<($20)
        ; 96C4 BCS loc_96D0
        bcc loc_96D0
        ; 96C6 LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 96C8 SUBA <<6,X
        ldy #86
        sec
        sbc (rRX),y
        ; 96CA ADDA #$08
        clc
        adc #<($08)
        ; 96CC CMPA #$10
        cmp #<($10)
        ; 96CE BHI loc_96E2
        beq L189_
        bcs loc_96E2
L189_:
loc_96D0:
        ; 96D0 INC <<$0E,X
        ldy #94
        lda (rRX),y
        inc a
        sta (rRX),y
        ; 96D2 LDA <<$0E,X
        ldy #94
        lda (rRX),y
        ; 96D4 CMPA #$02
        cmp #<($02)
        ; 96D6 BHI loc_96E3
        beq L190_
        bcs loc_96E3
L190_:
        ; 96D8 CLR <<-$0F,X
        ldy #65
        cla
        sta (rRX),y
        ; 96DA CLR <$11,X
        ldy #97
        cla
        sta (rRX),y
        ; 96DD CLR <<8,X
        ldy #88
        cla
        sta (rRX),y
        ; 96DF CLR <$28,X
        ldy #120
        cla
        sta (rRX),y
loc_96E2:
        ; 96E2 RTS 
        rts
loc_96E3:
        ; 96E3 RTS 
        rts
check_target_reached:
        ; 96E4 LDD <<6,X
        ldy #87
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 96E6 SUBA <<-$0C,X
        ldy #68
        sec
        sbc (rRX),y
        ; 96E8 ADDA #$08
        clc
        adc #<($08)
        ; 96EA CMPA #$10
        cmp #<($10)
        ; 96EC BHI loc_9713
        beq L191_
        bcs loc_9713
L191_:
        ; 96EE SUBB <<5,X
        ldy #85
        lda rB
        sec
        sbc (rRX),y
        sta rB
        ; 96F0 BCS loc_96F8
        bcc loc_96F8
        ; 96F2 CMPB #$28
        ldx rB
        cpx #<($28)
        ; 96F4 BLS loc_96F8
        bcc loc_96F8
        beq loc_96F8
        ; 96F6 BRA loc_9713
        bra loc_9713
loc_96F8:
        ; 96F8 LDU #enemy_behaviour_remap
        ldx #<(enemy_behaviour_remap-80)
        stx rRU
        ldx #>(enemy_behaviour_remap-80)
        stx rRU+1
        ; 96FB LDA <<2,X
        ldy #82
        lda (rRX),y
        ; 96FD ANDA #$0F
        and #<($0F)
        ; 96FF CMPA #$07
        cmp #<($07)
        ; 9701 BLS loc_9704
        bcc loc_9704
        beq loc_9704
        ; 9703 CLRA 
        cla
loc_9704:
        ; 9704 LDA A,U
        tax
        clc
        adc #80
        tay
        txa
        lda (rRU),y
        ; 9706 STA <tmp_50
        sta tmp_50
        ; 9708 LDA <<2,X
        ldy #82
        lda (rRX),y
        ; 970A ANDA #$F0
        and #<($F0)
        ; 970C ORA <tmp_50
        ora tmp_50
        ; 970E STA <<2,X
        ldy #82
        sta (rRX),y
        ; 9710 JSR pick_new_target
        jsr pick_new_target
loc_9713:
        ; 9713 RTS 
        rts
choose_direction:
        ; 9714 LDB <<-3,X
        ldy #77
        lda (rRX),y
        sta rB
        ; 9716 LDD #$0000
        stz rB
        lda #>($0000)
        ; 9719 STD <tmp_50
        sta tmp_50
        ldx rB
        stx tmp_50+1
        ; 971B STA <tmp_52
        sta tmp_52
        ; 971D LDA <<6,X
        ldy #86
        lda (rRX),y
        ; 971F SUBA <<-$0C,X
        ldy #68
        sec
        sbc (rRX),y
        ; 9721 BCC loc_9728
        bcs loc_9728
        ; 9723 INC <tmp_51
        inc tmp_51
        ; 9725 INC <tmp_51
        inc tmp_51
        ; 9727 NEGA 
        eor #$FF
        inc a
loc_9728:
        ; 9728 STA <tmp_50
        sta tmp_50
        ; 972A LDA <<7,X
        ldy #87
        lda (rRX),y
        ; 972C SUBA <<5,X
        ldy #85
        sec
        sbc (rRX),y
        ; 972E BCS loc_973A
        bcc loc_973A
        ; 9730 CMPA #$28
        cmp #<($28)
        ; 9732 BCS loc_975B
        bcc loc_975B
        ; 9734 INC <tmp_52
        inc tmp_52
        ; 9736 INC <tmp_52
        inc tmp_52
        ; 9738 BRA loc_973B
        bra loc_973B
loc_973A:
        ; 973A NEGA 
        eor #$FF
        inc a
loc_973B:
        ; 973B CMPA #$28
        cmp #<($28)
        ; 973D BCS loc_9752
        bcc loc_9752
        ; 973F LDB <tmp_50
        ldx tmp_50
        stx rB
        ; 9741 CMPB #$28
        ldx rB
        cpx #<($28)
        ; 9743 BCS loc_9752
        bcc loc_9752
        ; 9745 LDB >$000F
        ldx zero_byte
        stx rB
        ; 9748 ANDB #$0F
        tax
        lda rB
        and #<($0F)
        sta rB
        sax
        ; 974A CMPB #$01
        ldx rB
        cpx #<($01)
        ; 974C BEQ loc_975B
        beq loc_975B
        ; 974E CMPB #$02
        ldx rB
        cpx #<($02)
        ; 9750 BEQ loc_9756
        beq loc_9756
loc_9752:
        ; 9752 SUBA <tmp_50
        sec
        sbc tmp_50
        ; 9754 BCS loc_975B
        bcc loc_975B
loc_9756:
        ; 9756 LDB <tmp_52
        ldx tmp_52
        stx rB
        ; 9758 INCB 
        inc rB
        ; 9759 BRA loc_975D
        bra loc_975D
loc_975B:
        ; 975B LDB <tmp_51
        ldx tmp_51
        stx rB
loc_975D:
        ; 975D CMPB #$03
        ldx rB
        cpx #<($03)
        ; 975F BNE loc_977E
        bne loc_977E
        ; 9761 PSHS B
        ldx rB
        phx
        ; 9763 LDA <<5,X
        ldy #85
        lda (rRX),y
        ; 9765 ADDA #$3F
        clc
        adc #<($3F)
        ; 9767 LDB <<-$0C,X
        ldy #68
        tax
        lda (rRX),y
        sta rB
        sax
        ; 9769 JSR find_floor_at
        jsr find_floor_at
        ; 976C BCS loc_977C
        bcs loc_977C
        ; 976E LDA #$F0
        lda #<($F0)
        ; 9770 LDB <frame_count
        ldx frame_count
        stx rB
        ; 9772 BITB #$01
        tax
        lda rB
        and #<($01)
        sax
        ; 9774 BNE loc_9778
        bne loc_9778
        ; 9776 LDA #$10
        lda #<($10)
loc_9778:
        ; 9778 LDB <<-$0A,X
        ldy #70
        tax
        lda (rRX),y
        sta rB
        sax
        ; 977A STD <<6,X
        ldy #86
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
loc_977C:
        ; 977C PULS B
        plx
        stx rB
loc_977E:
        ; 977E RTS 
        rts
pick_new_target:
        ; 977F LDA <<2,X
        ldy #82
        lda (rRX),y
        ; 9781 ANDA #$0F
        and #<($0F)
        ; 9783 CMPA #$07
        cmp #<($07)
        ; 9785 BLS loc_9788
        bcc loc_9788
        beq loc_9788
        ; 9787 CLRA 
        cla
loc_9788:
        ; 9788 LSLA 
        asl a
        ; 9789 LDU #enemy_target_tbl
        ldx #<(enemy_target_tbl-80)
        stx rRU
        ldx #>(enemy_target_tbl-80)
        stx rRU+1
        ; 978C JMP [A,U]
        clc
        adc #80
        tay
        lda (rRU),y
        sta rJ+1
        iny
        lda (rRU),y
        sta rJ
        jmp (rJ+$2000)
target_player:
        ; 978E LDA pl_x
        lda pl_x
        ; 9791 LDB pl_floor_y
        ldx pl_floor_y
        stx rB
        ; 9794 TFR D,U
        tax
        sec
        lda rB
        sbc #80
        sta rRU
        txa
        sbc #0
        sta rRU+1
        txa
        ; 9796 CMPB <<7,X
        ldy #87
        tax
        lda rB
        cmp (rRX),y
        sax
        ; 9798 BNE loc_97B2
        bne loc_97B2
        ; 979A SUBA <<6,X
        ldy #86
        sec
        sbc (rRX),y
        ; 979C ADDA #$10
        clc
        adc #<($10)
        ; 979E CMPA #$20
        cmp #<($20)
        ; 97A0 BHI loc_97B2
        beq L192_
        bcs loc_97B2
L192_:
        ; 97A2 LDA <<6,X
        ldy #86
        lda (rRX),y
        ; 97A4 LDB <<7,X
        ldy #87
        tax
        lda (rRX),y
        sta rB
        sax
        ; 97A6 CMPB #$20
        ldx rB
        cpx #<($20)
        ; 97A8 BEQ loc_97AE
        beq loc_97AE
        ; 97AA SUBB #$40
        tax
        lda rB
        sec
        sbc #<($40)
        sta rB
        sax
        ; 97AC BRA loc_97B0
        bra loc_97B0
loc_97AE:
        ; 97AE ADDB #$40
        tax
        lda rB
        clc
        adc #<($40)
        sta rB
        sax
loc_97B0:
        ; 97B0 TFR D,U
        tax
        sec
        lda rB
        sbc #80
        sta rRU
        txa
        sbc #0
        sta rRU+1
loc_97B2:
        ; 97B2 STU <<6,X
        ldy #87
        clc
        lda rRU
        adc #80
        sta (rRX),y
        dey
        lda rRU+1
        adc #0
        sta (rRX),y
        ; 97B4 RTS 
        rts
target_route_1:
        ; 97B5 LDU #enemy_path_1
        ldx #<(enemy_path_1-80)
        stx rRU
        ldx #>(enemy_path_1-80)
        stx rRU+1
        ; 97B8 LDA #$C0
        lda #<($C0)
        ; 97BA JMP target_next_waypoint
        bra target_next_waypoint
target_route_2:
        ; 97BD LDU #enemy_path_2
        ldx #<(enemy_path_2-80)
        stx rRU
        ldx #>(enemy_path_2-80)
        stx rRU+1
        ; 97C0 LDA #$90
        lda #<($90)
        ; 97C2 JMP target_next_waypoint
        bra target_next_waypoint
target_route_3:
        ; 97C5 LDU #enemy_path_3
        ldx #<(enemy_path_3-80)
        stx rRU
        ldx #>(enemy_path_3-80)
        stx rRU+1
        ; 97C8 LDA #$D0
        lda #<($D0)
        ; 97CA JMP target_next_waypoint
        bra target_next_waypoint
target_route_4:
        ; 97CD LDU #enemy_path_4
        ldx #<(enemy_path_4-80)
        stx rRU
        ldx #>(enemy_path_4-80)
        stx rRU+1
        ; 97D0 LDA #$D0
        lda #<($D0)
        ; 97D2 JMP target_next_waypoint
        bra target_next_waypoint
target_route_5:
        ; 97D5 LDU #enemy_path_5
        ldx #<(enemy_path_5-80)
        stx rRU
        ldx #>(enemy_path_5-80)
        stx rRU+1
        ; 97D8 LDA #$C0
        lda #<($C0)
target_next_waypoint:
        ; 97DA STA <tmp_50
        sta tmp_50
        ; 97DC LDA <<2,X
        ldy #82
        lda (rRX),y
        ; 97DE ADDA #$10
        clc
        adc #<($10)
        ; 97E0 CMPA <tmp_50
        cmp tmp_50
        ; 97E2 BCS loc_97E6
        bcc loc_97E6
        ; 97E4 ANDA #$0F
        and #<($0F)
loc_97E6:
        ; 97E6 STA <<2,X
        ldy #82
        sta (rRX),y
        ; 97E8 ANDA #$F0
        and #<($F0)
        ; 97EA LSRA 
        lsr a
        ; 97EB LSRA 
        lsr a
        ; 97EC LSRA 
        lsr a
        ; 97ED LDD A,U
        tax
        clc
        adc #81
        tay
        txa
        lda (rRU),y
        sta rB
        dey
        lda (rRU),y
        ; 97EF STD <<6,X
        ldy #86
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 97F1 RTS 
        rts
target_beside_player_a:
        ; 97F2 LDA pl_x
        lda pl_x
        ; 97F5 LDB pl_facing
        ldx pl_facing
        stx rB
        ; 97F8 BEQ loc_9804
        beq loc_9804
        ; 97FA CMPA #$40
        cmp #<($40)
        ; 97FC BHI loc_9800
        beq L193_
        bcs loc_9800
L193_:
        ; 97FE LDA #$40
        lda #<($40)
loc_9800:
        ; 9800 SUBA #$30
        sec
        sbc #<($30)
        ; 9802 BRA loc_980C
        bra loc_980C
loc_9804:
        ; 9804 CMPA #$C0
        cmp #<($C0)
        ; 9806 BCS loc_980A
        bcc loc_980A
        ; 9808 LDA #$C0
        lda #<($C0)
loc_980A:
        ; 980A ADDA #$30
        clc
        adc #<($30)
loc_980C:
        ; 980C LDB pl_floor_y
        ldx pl_floor_y
        stx rB
        ; 980F STD <<6,X
        ldy #86
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 9811 RTS 
        rts
target_beside_player_b:
        ; 9812 LDA pl_x
        lda pl_x
        ; 9815 LDB pl_facing
        ldx pl_facing
        stx rB
        ; 9818 BEQ loc_9824
        beq loc_9824
        ; 981A CMPA #$D0
        cmp #<($D0)
        ; 981C BCS loc_9820
        bcc loc_9820
        ; 981E LDA #$D0
        lda #<($D0)
loc_9820:
        ; 9820 ADDA #$20
        clc
        adc #<($20)
        ; 9822 BRA loc_982C
        bra loc_982C
loc_9824:
        ; 9824 CMPA #$30
        cmp #<($30)
        ; 9826 BHI loc_982A
        beq L194_
        bcs loc_982A
L194_:
        ; 9828 LDA #$30
        lda #<($30)
loc_982A:
        ; 982A SUBA #$20
        sec
        sbc #<($20)
loc_982C:
        ; 982C LDB pl_floor_y
        ldx pl_floor_y
        stx rB
        ; 982F STD <<6,X
        ldy #86
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 9831 RTS 
        rts
unused_target_player:
        ; 9832 CMPB <<7,X
        ldy #87
        lda rB
        cmp (rRX),y
        ; 9834 BNE loc_9849
        bne loc_9849
        ; 9836 LDA pl_x
        lda pl_x
        ; 9839 SUBA <<6,X
        ldy #86
        sec
        sbc (rRX),y
        ; 983B ADDA #$10
        clc
        adc #<($10)
        ; 983D CMPA #$20
        cmp #<($20)
        ; 983F BHI loc_9849
        beq L195_
        bcs loc_9849
L195_:
        ; 9841 LDA <<2,X
        ldy #82
        lda (rRX),y
        ; 9843 ADDA #$06
        clc
        adc #<($06)
        ; 9845 STA <<2,X
        ldy #82
        sta (rRX),y
        ; 9847 BRA loc_984E
        bra loc_984E
loc_9849:
        ; 9849 LDA pl_x
        lda pl_x
        ; 984C STD <<6,X
        ldy #86
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
loc_984E:
        ; 984E RTS 
        rts
set_velocity_for_dir:
        ; 984F LDU #enemy_vert_speed_tbl
        ldx #<(enemy_vert_speed_tbl-80)
        stx rRU
        ldx #>(enemy_vert_speed_tbl-80)
        stx rRU+1
        ; 9852 LDA <<-3,X
        ldy #77
        lda (rRX),y
        ; 9854 LSLA 
        asl a
        ; 9855 LEAU A,U
        clx
        ora #0
        bpl L196_
        dex
L196_:
        clc
        adc rRU
        sta rRU
        txa
        adc rRU+1
        sta rRU+1
        ; 9857 LDU ,U
        ldy #81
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
        ; 9859 STU ,X
        ldy #81
        clc
        lda rRU
        adc #80
        sta (rRX),y
        dey
        lda rRU+1
        adc #0
        sta (rRX),y
        ; 985B LDU #enemy_walk_speed_tbl
        ldx #<(enemy_walk_speed_tbl-80)
        stx rRU
        ldx #>(enemy_walk_speed_tbl-80)
        stx rRU+1
        ; 985E LDA <difficulty
        lda difficulty
        ; 9860 LDB <<4,X
        ldy #84
        tax
        lda (rRX),y
        sta rB
        sax
        ; 9862 CMPB #$0A
        ldx rB
        cpx #<($0A)
        ; 9864 BCS loc_9868
        bcc loc_9868
        ; 9866 ADDA #$05
        clc
        adc #<($05)
loc_9868:
        ; 9868 CMPA #$20
        cmp #<($20)
        ; 986A BCS loc_986E
        bcc loc_986E
        ; 986C LDA #$1F
        lda #<($1F)
loc_986E:
        ; 986E LSLA 
        asl a
        ; 986F LDU A,U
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
        ; 9871 LDA <<-3,X
        ldy #77
        lda (rRX),y
        ; 9873 BEQ loc_9882
        beq loc_9882
        ; 9875 BITA #$01
        bit #<($01)
        ; 9877 BNE loc_9886
        bne loc_9886
        ; 9879 TFR U,D
        clc
        lda rRU
        adc #80
        sta rB
        lda rRU+1
        adc #0
        ; 987B COMA 
        eor #$FF
        ; 987C COMB 
        tax
        lda rB
        eor #$FF
        sta rB
        sax
        ; 987D ADDD #$0001
        tax
        clc
        lda rB
        adc #<($0001)
        sta rB
        txa
        adc #>($0001)
        ; 9880 TFR D,U
        tax
        sec
        lda rB
        sbc #80
        sta rRU
        txa
        sbc #0
        sta rRU+1
loc_9882:
        ; 9882 STU <<-2,X
        ldy #79
        clc
        lda rRU
        adc #80
        sta (rRX),y
        dey
        lda rRU+1
        adc #0
        sta (rRX),y
        ; 9884 BRA loc_988B
        bra loc_988B
loc_9886:
        ; 9886 LDD #$0000
        stz rB
        lda #>($0000)
        ; 9889 STD <<-2,X
        ldy #78
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
loc_988B:
        ; 988B RTS 
        rts
move_x_bounce:
        ; 988C LDD <<-$0C,X
        ldy #69
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 988E ADDD <<-2,X
        ldy #79
        tax
        clc
        lda rB
        adc (rRX),y
        sta rB
        txa
        dey
        adc (rRX),y
        ; 9890 CMPD #$0800
        cmp #>($0800)
        bne L197_
        ldx rB
        cpx #<($0800)
L197_:
        ; 9894 BCC loc_98B0
        bcs loc_98B0
        ; 9896 LDA #$00
        lda #<($00)
        ; 9898 STA <<-3,X
        ldy #77
        sta (rRX),y
        ; 989A JSR set_anim_from_state
        jsr set_anim_from_state
        ; 989D LDD #$0000
        stz rB
        lda #>($0000)
        ; 98A0 SUBD <<-2,X
        ldy #79
        tax
        sec
        lda rB
        sbc (rRX),y
        sta rB
        txa
        dey
        sbc (rRX),y
        ; 98A2 STD <<-2,X
        ldy #78
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 98A4 CLRA 
        cla
        ; 98A5 STA <<-3,X
        ldy #77
        sta (rRX),y
        ; 98A7 JSR set_anim_from_state
        jsr set_anim_from_state
        ; 98AA JSR set_velocity_for_dir
        jsr set_velocity_for_dir
        ; 98AD LDD #$0800
        stz rB
        lda #>($0800)
loc_98B0:
        ; 98B0 CMPD #$F800
        cmp #>($F800)
        bne L198_
        ldx rB
        cpx #<($F800)
L198_:
        ; 98B4 BLS loc_98D1
        bcc loc_98D1
        beq loc_98D1
        ; 98B6 LDA #$02
        lda #<($02)
        ; 98B8 STA <<-3,X
        ldy #77
        sta (rRX),y
        ; 98BA JSR set_anim_from_state
        jsr set_anim_from_state
        ; 98BD LDD #$0000
        stz rB
        lda #>($0000)
        ; 98C0 SUBD <<-2,X
        ldy #79
        tax
        sec
        lda rB
        sbc (rRX),y
        sta rB
        txa
        dey
        sbc (rRX),y
        ; 98C2 STD <<-2,X
        ldy #78
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 98C4 LDA #$02
        lda #<($02)
        ; 98C6 STA <<-3,X
        ldy #77
        sta (rRX),y
        ; 98C8 JSR set_anim_from_state
        jsr set_anim_from_state
        ; 98CB JSR set_velocity_for_dir
        jsr set_velocity_for_dir
        ; 98CE LDD #$F800
        stz rB
        lda #>($F800)
loc_98D1:
        ; 98D1 STD <<-$0C,X
        ldy #68
        sta (rRX),y
        iny
        tax
        lda rB
        sta (rRX),y
        sax
        ; 98D3 STD <$14,X
        ldy #100
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 98D6 RTS 
        rts
move_attack_pose:
        ; 98D7 LDD <$14,X
        ldy #101
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 98DA ADDD <<-2,X
        ldy #79
        tax
        clc
        lda rB
        adc (rRX),y
        sta rB
        txa
        dey
        adc (rRX),y
        ; 98DC STD <$14,X
        ldy #100
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 98DF LDA <<-3,X
        ldy #77
        lda (rRX),y
        ; 98E1 BEQ loc_98E7
        beq loc_98E7
        ; 98E3 LDA #$F0
        lda #<($F0)
        ; 98E5 BRA loc_98E9
        bra loc_98E9
loc_98E7:
        ; 98E7 LDA #$10
        lda #<($10)
loc_98E9:
        ; 98E9 ADDA <$14,X
        ldy #100
        clc
        adc (rRX),y
        ; 98EC STD <<-$0C,X
        ldy #68
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 98EE LDD <<-$0A,X
        ldy #71
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 98F0 ADDD ,X
        ldy #81
        tax
        clc
        lda rB
        adc (rRX),y
        sta rB
        txa
        dey
        adc (rRX),y
        ; 98F2 STD <<-$0A,X
        ldy #70
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 98F4 LDA <<4,X
        ldy #84
        lda (rRX),y
        ; 98F6 CMPA #$01
        cmp #<($01)
        ; 98F8 BNE loc_9901
        bne loc_9901
        ; 98FA LDD <<-$0A,X
        ldy #71
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 98FC SUBD #$0300
        tax
        sec
        lda rB
        sbc #<($0300)
        sta rB
        txa
        sbc #>($0300)
        ; 98FF BRA loc_9903
        bra loc_9903
loc_9901:
        ; 9901 LDD <<-$0A,X
        ldy #71
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
loc_9903:
        ; 9903 STD <$16,X
        ldy #102
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 9906 RTS 
        rts
check_ledge:
        ; 9907 LDA <<-$0A,X
        ldy #70
        lda (rRX),y
        ; 9909 DECA 
        dec a
        ; 990A LDB <<-3,X
        ldy #77
        tax
        lda (rRX),y
        sta rB
        sax
        ; 990C BEQ loc_9912
        beq loc_9912
        ; 990E LDB #$FB
        ldx #<($FB)
        stx rB
        ; 9910 BRA loc_9914
        bra loc_9914
loc_9912:
        ; 9912 LDB #$05
        ldx #<($05)
        stx rB
loc_9914:
        ; 9914 ADDB <<-$0C,X
        ldy #68
        tax
        lda rB
        clc
        adc (rRX),y
        sta rB
        sax
        ; 9916 JSR find_floor_at
        jsr find_floor_at
        ; 9919 BCS loc_9921
        bcs loc_9921
        ; 991B LDA #$02
        lda #<($02)
        ; 991D STA <<-$0F,X
        ldy #65
        sta (rRX),y
        ; 991F COMA 
        eor #$FF
        sec
        ; 9920 RTS 
        rts
loc_9921:
        ; 9921 CLRA 
        cla
        clc
        ; 9922 RTS 
        rts
unused_stage_sound:
        ; 9923 LDU #stage_tune_stub_tbl
        ldx #<(stage_tune_stub_tbl-80)
        stx rRU
        ldx #>(stage_tune_stub_tbl-80)
        stx rRU+1
        ; 9926 LDA <stage_in_loop
        lda stage_in_loop
        ; 9928 LSLA 
        asl a
        ; 9929 JMP [A,U]
        clc
        adc #80
        tay
        lda (rRU),y
        sta rJ+1
        iny
        lda (rRU),y
        sta rJ
        jmp (rJ+$2000)
check_enemy_player_hits:
        ; 992B LDX #enemy_ix
        ldx #<(enemy_ix-80)
        stx rRX
        ldx #>(enemy_ix-80)
        stx rRX+1
        ; 992E LDB #$03
        ldx #<($03)
        stx rB
        ; 9930 LDA <boss_round
        lda boss_round
        ; 9932 BNE loc_9936
        bne loc_9936
        ; 9934 LDB #$05
        ldx #<($05)
        stx rB
loc_9936:
        ; 9936 STB <tmp_50
        ldx rB
        stx tmp_50
contact_loop:
        ; 9938 LDA <<-$0F,X
        ldy #65
        lda (rRX),y
        ; 993A CMPA #$07
        cmp #<($07)
        ; 993C LBCC contact_next
        jcs contact_next
        ; 9940 LDA <<-$10,X
        ldy #64
        lda (rRX),y
        ; 9942 LBEQ contact_next
        jeq contact_next
        ; 9946 LDA <<8,X
        ldy #88
        lda (rRX),y
        ; 9948 CMPA #$FF
        cmp #<($FF)
        ; 994A LBEQ contact_next
        jeq contact_next
        ; 994E BITA #$C0
        bit #<($C0)
        ; 9950 BNE enemy_take_hit
        jne enemy_take_hit
        ; 9952 LDA <$28,X
        ldy #120
        lda (rRX),y
        ; 9955 STA <<8,X
        ldy #88
        sta (rRX),y
        ; 9957 CMPA #$FF
        cmp #<($FF)
        ; 9959 LBEQ contact_next
        jeq contact_next
        ; 995D BITA #$C0
        bit #<($C0)
        ; 995F BNE enemy_take_hit
        jne enemy_take_hit
        ; 9961 BITA #$02
        bit #<($02)
        ; 9963 LBNE contact_next
        jne contact_next
        ; 9967 LDA pl_airborne
        lda pl_airborne
        ; 996A LBNE contact_next
        jne contact_next
        ; 996E LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 9970 SUBA pl_x
        sec
        sbc pl_x
        ; 9973 ADDA #$08
        clc
        adc #<($08)
        ; 9975 CMPA #$10
        cmp #<($10)
        ; 9977 LBHI loc_9A3E
        beq L199_
        jcs loc_9A3E
L199_:
        ; 997B LDA <<-$0A,X
        ldy #70
        lda (rRX),y
        ; 997D SUBA pl_y
        sec
        sbc pl_y
        ; 9980 ADDA #$08
        clc
        adc #<($08)
        ; 9982 CMPA #$1C
        cmp #<($1C)
        ; 9984 LBHI contact_next
        beq L200_
        jcs contact_next
L200_:
        ; 9988 CLR pl_knock_left
        stz pl_knock_left
        ; 998B LDA pl_x
        lda pl_x
        ; 998E CMPA <<-$0C,X
        ldy #68
        cmp (rRX),y
        ; 9990 BCC loc_9995
        bcs loc_9995
        ; 9992 INC pl_knock_left
        inc pl_knock_left
loc_9995:
        ; 9995 TST contact_lock
        ldx contact_lock
        ; 9998 LBNE loc_9A3D
        jne loc_9A3D
        ; 999C CLR pl_action
        stz pl_action
        ; 999F INC contact_lock
        inc contact_lock
        ; 99A2 LDA #$F0
        lda #<($F0)
        ; 99A4 LDB pl_x
        ldx pl_x
        stx rB
        ; 99A7 CMPB <<-$0C,X
        ldy #68
        tax
        lda rB
        cmp (rRX),y
        sax
        ; 99A9 BMI loc_99AD
        bmi loc_99AD
        ; 99AB LDA #$10
        lda #<($10)
loc_99AD:
        ; 99AD STA <<6,X
        ldy #86
        sta (rRX),y
        ; 99AF LDB <<5,X
        ldy #85
        lda (rRX),y
        sta rB
        ; 99B1 LDA pl_x
        lda pl_x
        ; 99B4 CMPA #$28
        cmp #<($28)
        ; 99B6 BCS loc_99BC
        bcc loc_99BC
        ; 99B8 CMPA #$D8
        cmp #<($D8)
        ; 99BA BCS loc_99C4
        bcc loc_99C4
loc_99BC:
        ; 99BC LDB #$60
        ldx #<($60)
        stx rB
        ; 99BE CMPB <<7,X
        ldy #87
        lda rB
        cmp (rRX),y
        ; 99C0 BNE loc_99C4
        bne loc_99C4
        ; 99C2 ADDB #$40
        lda rB
        clc
        adc #<($40)
        sta rB
loc_99C4:
        ; 99C4 STB <<7,X
        ldy #87
        lda rB
        sta (rRX),y
        ; 99C6 JSR player_take_hit
        jsr player_take_hit
        ; 99C9 BRA loc_9A3D
        jmp loc_9A3D
enemy_take_hit:
        ; 99CB LDA <<8,X
        ldy #88
        lda (rRX),y
        ; 99CD STA <$28,X
        ldy #120
        sta (rRX),y
        ; 99D0 LDA <<-$0F,X
        ldy #65
        lda (rRX),y
        ; 99D2 CMPA #$04
        cmp #<($04)
        ; 99D4 BEQ contact_next
        jeq contact_next
        ; 99D6 CMPA #$05
        cmp #<($05)
        ; 99D8 BEQ contact_next
        jeq contact_next
        ; 99DA CMPA #$06
        cmp #<($06)
        ; 99DC BEQ contact_next
        jeq contact_next
        ; 99DE LDA <<8,X
        ldy #88
        lda (rRX),y
        ; 99E0 LDU #$0500
        ldx #<($0500-80)
        stx rRU
        ldx #>($0500-80)
        stx rRU+1
        ; 99E3 BITA #$20
        bit #<($20)
        ; 99E5 BEQ loc_99EA
        beq loc_99EA
        ; 99E7 LDU #$FB00
        ldx #<($FB00-80)
        stx rRU
        ldx #>($FB00-80)
        stx rRU+1
loc_99EA:
        ; 99EA STU <<-2,X
        ldy #79
        tax
        clc
        lda rRU
        adc #80
        sta (rRX),y
        dey
        lda rRU+1
        adc #0
        sta (rRX),y
        sax
        ; 99EC LDU #$0300
        ldx #<($0300-80)
        stx rRU
        ldx #>($0300-80)
        stx rRU+1
        ; 99EF STU ,X
        ldy #81
        tax
        clc
        lda rRU
        adc #80
        sta (rRX),y
        dey
        lda rRU+1
        adc #0
        sta (rRX),y
        sax
        ; 99F1 LDB #$04
        ldx #<($04)
        stx rB
        ; 99F3 BITA #$80
        bit #<($80)
        ; 99F5 BEQ loc_9A0A
        beq loc_9A0A
        ; 99F7 LDD #$0300
        stz rB
        lda #>($0300)
        ; 99FA STD ,X
        ldy #80
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 99FC LDA <<-2,X
        ldy #78
        lda (rRX),y
        ; 99FE BMI loc_9A04
        bmi loc_9A04
        ; 9A00 SUBA #$03
        sec
        sbc #<($03)
        ; 9A02 BRA loc_9A06
        bra loc_9A06
loc_9A04:
        ; 9A04 ADDA #$03
        clc
        adc #<($03)
loc_9A06:
        ; 9A06 STA <<-2,X
        ldy #78
        sta (rRX),y
        ; 9A08 LDB #$05
        ldx #<($05)
        stx rB
loc_9A0A:
        ; 9A0A STB <<-$0F,X
        ldy #65
        lda rB
        sta (rRX),y
        ; 9A0C CLR <<9,X
        ldy #89
        cla
        sta (rRX),y
        ; 9A0E LDB #$03
        ldx #<($03)
        stx rB
        ; 9A10 LDA <boss_round
        lda boss_round
        ; 9A12 CMPA #$01
        cmp #<($01)
        ; 9A14 BEQ loc_9A18
        beq loc_9A18
        ; 9A16 LDB #$05
        ldx #<($05)
        stx rB
loc_9A18:
        ; 9A18 CMPB <enemies_left
        ldx rB
        cpx enemies_left
        ; 9A1A BCC loc_9A1F
        bcs loc_9A1F
        ; 9A1C INC spawn_pending
        inc spawn_pending
loc_9A1F:
        ; 9A1F LDA <enemies_left
        lda enemies_left
        ; 9A21 BEQ loc_9A2F
        beq loc_9A2F
        ; 9A23 DEC <enemies_left
        dec enemies_left
        ; 9A25 BNE loc_9A2F
        bne loc_9A2F
        ; 9A27 LDA <stage_phase
        lda stage_phase
        ; 9A29 BNE loc_9A2F
        bne loc_9A2F
        ; 9A2B LDA #$80
        lda #<($80)
        ; 9A2D STA <midstage_timer
        sta midstage_timer
loc_9A2F:
        ; 9A2F LDB #$03
        ldx #<($03)
        stx rB
        ; 9A31 JSR set_anim_from_type
        jsr set_anim_from_type
contact_next:
        ; 9A34 LEAX <$40,X
        tax
        clc
        lda rRX
        adc #64
        sta rRX
        bcc L201_
        inc rRX+1
L201_:
        txa
        ; 9A37 DEC <tmp_50
        dec tmp_50
        ; 9A39 LBNE contact_loop
        jne contact_loop
loc_9A3D:
        ; 9A3D RTS 
        rts
loc_9A3E:
        ; 9A3E CLR <<$0B,X
        ldy #91
        cla
        sta (rRX),y
        ; 9A40 BRA contact_next
        bra contact_next
check_boss_attack_hit:
        ; 9A42 LDA <boss_round
        lda boss_round
        ; 9A44 CMPA #$01
        cmp #<($01)
        ; 9A46 BNE loc_9A3D
        bne loc_9A3D
        ; 9A48 LDA pl_airborne
        lda pl_airborne
        ; 9A4B LBNE loc_9A3D
        bne loc_9A3D
        ; 9A4F LDA boss_state
        lda boss_state
        ; 9A52 CMPA #$06
        cmp #<($06)
        ; 9A54 BHI loc_9A3D
        beq L202_
        bcs loc_9A3D
L202_:
        ; 9A56 LDB boss_dir
        ldx boss_dir
        stx rB
        ; 9A59 BEQ loc_9A5D
        beq loc_9A5D
        ; 9A5B ADDA #$07
        clc
        adc #<($07)
loc_9A5D:
        ; 9A5D LDX #boss_ctl_ix
        ldx #<(boss_ctl_ix-80)
        stx rRX
        ldx #>(boss_ctl_ix-80)
        stx rRX+1
        ; 9A60 LDU #boss_hit_check_tbl
        ldx #<(boss_hit_check_tbl-80)
        stx rRU
        ldx #>(boss_hit_check_tbl-80)
        stx rRU+1
        ; 9A63 LSLA 
        asl a
        ; 9A64 JSR [A,U]
        clc
        adc #80
        tay
        lda (rRU),y
        sta rJ+1
        iny
        lda (rRU),y
        sta rJ
        jsr rcall_J
        ; 9A66 BCC loc_9A3D
        bcc loc_9A3D
        ; 9A68 CLR pl_knock_left
        stz pl_knock_left
        ; 9A6B LDA pl_x
        lda pl_x
        ; 9A6E CMPA <<-$0C,X
        ldy #68
        cmp (rRX),y
        ; 9A70 BCC loc_9A75
        bcs loc_9A75
        ; 9A72 INC pl_knock_left
        inc pl_knock_left
loc_9A75:
        ; 9A75 TST contact_lock
        ldx contact_lock
        ; 9A78 LBNE loc_9A3D
        bne loc_9A3D
        ; 9A7C CLR pl_action
        stz pl_action
        ; 9A7F INC contact_lock
        inc contact_lock
        ; 9A82 JMP player_take_hit
        jmp player_take_hit
hitbox_body:
        ; 9A85 LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 9A87 SUBA #$08
        sec
        sbc #<($08)
        ; 9A89 SUBA pl_x
        sec
        sbc pl_x
        ; 9A8C ADDA #$12
        clc
        adc #<($12)
        ; 9A8E CMPA #$1F
        cmp #<($1F)
        ; 9A90 BHI loc_9A9F
        beq L203_
        bcs loc_9A9F
L203_:
        ; 9A92 LDA <<-$0A,X
        ldy #70
        lda (rRX),y
        ; 9A94 SUBA pl_y
        sec
        sbc pl_y
        ; 9A97 ADDA #$08
        clc
        adc #<($08)
        ; 9A99 CMPA #$18
        cmp #<($18)
        ; 9A9B BHI loc_9A9F
        beq L204_
        bcs loc_9A9F
L204_:
        ; 9A9D COMA 
        eor #$FF
        sec
        ; 9A9E RTS 
        rts
loc_9A9F:
        ; 9A9F CLRA 
        cla
        clc
        ; 9AA0 RTS 
        rts
hitbox_body_or_limb:
        ; 9AA1 LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 9AA3 SUBA #$08
        sec
        sbc #<($08)
        ; 9AA5 SUBA pl_x
        sec
        sbc pl_x
        ; 9AA8 ADDA #$14
        clc
        adc #<($14)
        ; 9AAA CMPA #$28
        cmp #<($28)
        ; 9AAC BHI loc_9AB9
        beq L205_
        bcs loc_9AB9
L205_:
        ; 9AAE LDA <<-$0A,X
        ldy #70
        lda (rRX),y
        ; 9AB0 SUBA pl_y
        sec
        sbc pl_y
        ; 9AB3 ADDA #$08
        clc
        adc #<($08)
        ; 9AB5 CMPA #$18
        cmp #<($18)
        ; 9AB7 BLS loc_9ADC
        bcc loc_9ADC
        beq loc_9ADC
loc_9AB9:
        ; 9AB9 LDA <$30,X
        ldy #128
        lda (rRX),y
        ; 9ABC BEQ loc_9ADE
        beq loc_9ADE
        ; 9ABE LDA <$34,X
        ldy #132
        lda (rRX),y
        ; 9AC1 SUBA #$08
        sec
        sbc #<($08)
        ; 9AC3 LDB <<-3,X
        ldy #77
        tax
        lda (rRX),y
        sta rB
        sax
        ; 9AC5 BEQ loc_9AC9
        beq loc_9AC9
        ; 9AC7 ADDA #$10
        clc
        adc #<($10)
loc_9AC9:
        ; 9AC9 SUBA pl_x
        sec
        sbc pl_x
        ; 9ACC ADDA #$10
        clc
        adc #<($10)
        ; 9ACE CMPA #$20
        cmp #<($20)
        ; 9AD0 BHI loc_9ADE
        beq L206_
        bcs loc_9ADE
L206_:
        ; 9AD2 LDA <$36,X
        ldy #134
        lda (rRX),y
        ; 9AD5 SUBA pl_y
        sec
        sbc pl_y
        ; 9AD8 CMPA #$18
        cmp #<($18)
        ; 9ADA BHI loc_9ADE
        beq L207_
        bcs loc_9ADE
L207_:
loc_9ADC:
        ; 9ADC COMA 
        eor #$FF
        sec
        ; 9ADD RTS 
        rts
loc_9ADE:
        ; 9ADE CLRA 
        cla
        clc
        ; 9ADF RTS 
        rts
hitbox_wide:
        ; 9AE0 LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 9AE2 SUBA #$08
        sec
        sbc #<($08)
        ; 9AE4 SUBA pl_x
        sec
        sbc pl_x
        ; 9AE7 ADDA #$18
        clc
        adc #<($18)
        ; 9AE9 CMPA #$30
        cmp #<($30)
        ; 9AEB LBHI loc_9AFE
        beq L208_
        bcs loc_9AFE
L208_:
        ; 9AEF LDA <<-$0A,X
        ldy #70
        lda (rRX),y
        ; 9AF1 SUBA pl_y
        sec
        sbc pl_y
        ; 9AF4 ADDA #$08
        clc
        adc #<($08)
        ; 9AF6 CMPA #$10
        cmp #<($10)
        ; 9AF8 LBHI loc_9AFE
        beq L209_
        bcs loc_9AFE
L209_:
        ; 9AFC COMA 
        eor #$FF
        sec
        ; 9AFD RTS 
        rts
loc_9AFE:
        ; 9AFE CLRA 
        cla
        clc
        ; 9AFF RTS 
        rts
hitbox_medium_wide:
        ; 9B00 LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 9B02 SUBA #$08
        sec
        sbc #<($08)
        ; 9B04 SUBA pl_x
        sec
        sbc pl_x
        ; 9B07 ADDA #$17
        clc
        adc #<($17)
        ; 9B09 CMPA #$2E
        cmp #<($2E)
        ; 9B0B LBHI loc_9B1E
        beq L210_
        bcs loc_9B1E
L210_:
        ; 9B0F LDA <<-$0A,X
        ldy #70
        lda (rRX),y
        ; 9B11 SUBA pl_y
        sec
        sbc pl_y
        ; 9B14 ADDA #$08
        clc
        adc #<($08)
        ; 9B16 CMPA #$18
        cmp #<($18)
        ; 9B18 LBHI loc_9B1E
        beq L211_
        bcs loc_9B1E
L211_:
        ; 9B1C COMA 
        eor #$FF
        sec
        ; 9B1D RTS 
        rts
loc_9B1E:
        ; 9B1E CLRA 
        cla
        clc
        ; 9B1F RTS 
        rts
hitbox_one_side:
        ; 9B20 LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 9B22 SUBA #$08
        sec
        sbc #<($08)
        ; 9B24 SUBA pl_x
        sec
        sbc pl_x
        ; 9B27 ADDA #$0D
        clc
        adc #<($0D)
        ; 9B29 CMPA #$1E
        cmp #<($1E)
        ; 9B2B LBHI loc_9B3E
        beq L212_
        bcs loc_9B3E
L212_:
        ; 9B2F LDA <<-$0A,X
        ldy #70
        lda (rRX),y
        ; 9B31 SUBA pl_y
        sec
        sbc pl_y
        ; 9B34 ADDA #$08
        clc
        adc #<($08)
        ; 9B36 CMPA #$18
        cmp #<($18)
        ; 9B38 LBHI loc_9B3E
        beq L213_
        bcs loc_9B3E
L213_:
        ; 9B3C COMA 
        eor #$FF
        sec
        ; 9B3D RTS 
        rts
loc_9B3E:
        ; 9B3E CLRA 
        cla
        clc
        ; 9B3F RTS 
        rts
hitbox_long_side:
        ; 9B40 LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 9B42 SUBA #$08
        sec
        sbc #<($08)
        ; 9B44 SUBA pl_x
        sec
        sbc pl_x
        ; 9B47 ADDA #$18
        clc
        adc #<($18)
        ; 9B49 CMPA #$2B
        cmp #<($2B)
        ; 9B4B LBHI loc_9B5E
        beq L214_
        bcs loc_9B5E
L214_:
        ; 9B4F LDA <<-$0A,X
        ldy #70
        lda (rRX),y
        ; 9B51 SUBA pl_y
        sec
        sbc pl_y
        ; 9B54 ADDA #$08
        clc
        adc #<($08)
        ; 9B56 CMPA #$18
        cmp #<($18)
        ; 9B58 LBHI loc_9B5E
        beq L215_
        bcs loc_9B5E
L215_:
        ; 9B5C COMA 
        eor #$FF
        sec
        ; 9B5D RTS 
        rts
loc_9B5E:
        ; 9B5E CLRA 
        cla
        clc
        ; 9B5F RTS 
        rts
