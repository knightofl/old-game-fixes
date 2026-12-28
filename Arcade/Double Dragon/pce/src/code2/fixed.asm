; CODE2: translated from the arcade code 9CB8 - 9DBE

; State 4: gets up, pose $10 for 8 calls. Then: player without energy dies (state 1, reaction 8); player with energy goes to state 0;
; enemy waits while its target is in a jump attack, then may attack at once, else state 0. In: X object, target_obj.
obj_state_get_up:
        ; 9CB8 LDA <$1B,X ; state byte, b7 = running
        ldy #27
        lda (rX),y
        ; 9CBB BMI loc_9CDE
        bmi loc_9CDE
        ; 9CBD JSR state_begin ; first call
        jsr far_s_state_begin
        ; 9CC0 LDA <<1,X ; players have no entrance
        ldy #1
        lda (rX),y
        ; 9CC2 CMPA #$02
        cmp #$02
        rol a
        eor #1
        ror a
        ; 9CC4 BCS loc_9CC9
        bcs loc_9CC9
        ; 9CC6 CLR <$4B,X ; enemy: no longer bound to an entrance
        ldy #75
        cla
        sta (rX),y
        clc
loc_9CC9:
        ; 9CC9 LDA ,X ; motion mode 1 = direction and speed
        lda (rX)
        ; 9CCB ANDA #$F0
        and #$F0
        ; 9CCD ORA #$01
        ora #$01
        ; 9CCF STA ,X
        sta (rX)
        ; 9CD1 LDA <$15,X
        ldy #21
        lda (rX),y
        ; 9CD4 ANDA #$BF ; b6 of +$15 off: on the ground
        and #$BF
        ; 9CD6 STA <$15,X
        ldy #21
        sta (rX),y
        ; 9CD9 LDA #$08 ; 8 frames
        lda #$08
        ; 9CDB STA <$19,X
        ldy #25
        sta (rX),y
loc_9CDE:
        ; 9CDE LDA <$19,X ; calls left, stays 0 at the end
        ldy #25
        lda (rX),y
        ; 9CE1 BEQ get_up_done
        beq get_up_done
        ; 9CE3 DEC <$19,X
        ldy #25
        lda (rX),y
        dec a
        sta (rX),y
        ; 9CE6 LBNE get_up_show ; not yet: only the pose
        beq *+5
        jmp get_up_show
get_up_done:
        ; 9CEA LDA <<1,X ; player or enemy
        ldy #1
        lda (rX),y
        ; 9CEC CMPA #$02
        cmp #$02
        rol a
        eor #1
        ror a
        ; 9CEE BCS get_up_player
        bcs get_up_player
        ; 9CF0 LDY #player1 ; target of the enemy: player 1, or player 2 if b6 of +$14
        ldx #<(player1)
        stx z:rY
        ldx #>(player1)
        stx z:rY+1
        ; 9CF4 LDA <$14,X
        ldy #20
        lda (rX),y
        ; 9CF7 ANDA #$40
        and #$40
        ; 9CF9 BEQ loc_9CFE
        beq loc_9CFE
        ; 9CFB LEAY <$5E,Y ; player 2
        tay
        clc
        lda z:rY
        adc #94
        sta z:rY
        bcc L759_
        inc z:rY+1
L759_:
        tya
loc_9CFE:
        ; 9CFE LDA <$1B,Y
        ldy #27
        lda (rY),y
        ; 9D01 ANDA #$7F ; state of the target
        and #$7F
        ; 9D03 CMPA #$07 ; 7 = attack
        cmp #$07
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; 9D05 BNE get_up_choose ; no attack: get up
        bne get_up_choose
        ; 9D07 LDA <$15,Y ; b6 of +$15 = the target is in the air
        ldy #21
        lda (rY),y
        ; 9D0A BITA #$40
        bit #$40
        ; 9D0C LBNE get_up_show ; then stay in state 4, pose $10
        beq *+5
        jmp get_up_show
        ; 9D10 BEQ get_up_choose ; always taken here
        beq get_up_choose
get_up_player:
        ; 9D12 LDA <$1F,X ; player with energy
        ldy #31
        lda (rX),y
        ; 9D15 BNE get_up_choose
        bne get_up_choose
        ; 9D17 LDA stage_flags ; b7 of stage_flags = the boss is beaten: the player survives without energy
        lda a:stage_flags
        ; 9D1A BMI get_up_choose
        bmi get_up_choose
        ; 9D1C LDA #$08 ; reaction 8 = death
        lda #$08
        ; 9D1E STA <$22,X
        ldy #34
        sta (rX),y
        ; 9D21 LDA #$01 ; state 1
        lda #$01
        ; 9D23 JMP get_up_set_state
        jmp get_up_set_state
get_up_choose:
        ; 9D26 LDA <$3A,X ; also passed by a player, whose +$3A-$3D are something else; harmless, his row in the table is $FF
        ldy #58
        lda (rX),y
        ; 9D29 STA <tmp0 ; tmp0 = distance in x
        sta z:tmp0
        ; 9D2B LDA <$3B,X
        ldy #59
        lda (rX),y
        ; 9D2E STA <tmp1 ; tmp1 = distance in depth
        sta z:tmp1
        ; 9D30 LDB <$14,X ; b6 of +$14 = the target is player 2
        ldy #20
        lda (rX),y
        sta z:rB
        ; 9D33 BITB #$40
        lda z:rB
        and #$40
        ; 9D35 BEQ loc_9D41
        beq loc_9D41
        ; 9D37 LDA <$3C,X ; distances to player 2
        ldy #60
        lda (rX),y
        ; 9D3A STA <tmp0
        sta z:tmp0
        ; 9D3C LDA <$3D,X
        ldy #61
        lda (rX),y
        ; 9D3F STA <tmp1
        sta z:tmp1
loc_9D41:
        ; 9D41 LDA <tmp1 ; depth
        lda z:tmp1
        ; 9D43 CMPA #$04 ; 4 pixels or more away: no attack
        cmp #$04
        rol a
        eor #1
        ror a
        ; 9D45 BCC get_up_no_attack
        bcs *+5
        jmp get_up_no_attack
        ; 9D47 LDA <tmp0
        lda z:tmp0
        ; 9D49 CMPA #$20 ; $20 pixels or more: no attack
        cmp #$20
        rol a
        eor #1
        ror a
        ; 9D4B BCC get_up_no_attack
        bcs *+5
        jmp get_up_no_attack
        ; 9D4D CMPA #$04 ; nearer than 4 pixels: no attack
        cmp #$04
        rol a
        eor #1
        ror a
        ; 9D4F BCS get_up_no_attack
        bcc *+5
        jmp get_up_no_attack
        ; 9D51 LDY target_obj ; the target must stand
        ldx a:target_obj+1
        stx z:rY
        ldx a:target_obj
        stx z:rY+1
        ; 9D55 LDA <$1B,Y
        ldy #27
        lda (rY),y
        ; 9D58 ANDA #$3F
        and #$3F
        ; 9D5A CMPA #$04 ; state 4 and up: no attack, so 0, 2 or 3 remain
        cmp #$04
        rol a
        eor #1
        ror a
        ; 9D5C BCC get_up_no_attack
        bcs *+5
        jmp get_up_no_attack
        ; 9D5E CMPA #$01 ; knocked down: no attack
        cmp #$01
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; 9D60 BEQ get_up_no_attack
        beq get_up_no_attack
        ; 9D62 LDA <$1F,X ; energy of the enemy
        ldy #31
        lda (rX),y
        ; 9D65 CMPA #$04 ; below 4: no attack
        cmp #$04
        rol a
        eor #1
        ror a
        ; 9D67 BCS get_up_no_attack
        bcs get_up_no_attack
        ; 9D69 LDA <<1,X
        ldy #1
        lda (rX),y
        ; 9D6B CMPA #$03 ; type 3 does not roll the dice
        cmp #$03
        ; 9D6D BEQ get_up_attack
        beq get_up_attack
        ; 9D6F LDY #get_up_attack_chance
        ldx #<(get_up_attack_chance)
        stx z:rY
        ldx #>(get_up_attack_chance)
        stx z:rY+1
        ; 9D73 LDA <mission ; row of 8 by mission
        lda z:mission
        ; 9D75 LSLA
        asl a
        ; 9D76 LSLA
        asl a
        ; 9D77 LSLA
        asl a
        ; 9D78 LEAY A,Y
        clx
        tay
        bpl L760_
        dex
L760_:
        clc
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        ; 9D7A JSR far_random_fe86 ; others by chance, by mission and random number
        jsr far_s_random
        ; 9D7D ANDA #$07 ; random number 0-7
        and #$07
        ; 9D7F LDA A,Y
        tay
        lda (rY),y
        ; 9D81 BNE get_up_no_attack ; $FF = no attack
        bne get_up_no_attack
get_up_attack:
        ; 9D83 LDY #get_up_attack_tbl ; attack by type
        ldx #<(get_up_attack_tbl)
        stx z:rY
        ldx #>(get_up_attack_tbl)
        stx z:rY+1
        ; 9D87 LDA <<1,X
        ldy #1
        lda (rX),y
        ; 9D89 CMPA #$22
        cmp #$22
        ; 9D8B BCS loc_9D8F
        bcc loc_9D8F
        ; 9D8D SUBA #$17 ; types $22 and $23 are the entries 11 and 12
        sec
        sbc #$17
loc_9D8F:
        ; 9D8F LDA A,Y
        tay
        lda (rY),y
        ; 9D91 CMPA #$FF ; this type has none
        cmp #$FF
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; 9D93 BEQ get_up_no_attack
        beq get_up_no_attack
        ; 9D95 STA <$1E,X ; attack number
        ldy #30
        sta (rX),y
        ; 9D98 LDA #$00 ; variant 0
        lda #$00
        ; 9D9A STA <$1D,X
        ldy #29
        sta (rX),y
        ; 9D9D LDA #$07 ; state 7 = attack
        lda #$07
        ; 9D9F BRA get_up_set_state
        bra get_up_set_state
get_up_no_attack:
        ; 9DA1 JSR bank1_push ; select bank 1
        jsr far_s_bank1_push
        ; 9DA4 JSR v_enemy_unarmed_attack ; bank 1 $5F90: types 4-7 may grab or punch a target that is close; carry set = state 7 already set
        jsr enemy_unarmed_attack
        ; 9DA7 PSHS CC
        php
        ; 9DA9 JSR bank1_pop
        jsr far_s_bank1_pop
        ; 9DAC PULS CC
        plp
        ; 9DAE BCS loc_9DB5 ; keep that state
        bcs loc_9DB5
        ; 9DB0 LDA #$00 ; state 0
        lda #$00
get_up_set_state:
        ; 9DB2 STA <$1B,X
        ldy #27
        sta (rX),y
loc_9DB5:
        ; 9DB5 JSR far_enemy_face_target_fc14 ; bank 5 $6BE1: turn to the target. BUG: also run for a player, who then gets the facing meant for the enemy handled last
        jsr far_enemy_face_target_fc14
get_up_show:
        ; 9DB8 LDA #$10 ; pose $10 = kneeling
        lda #$10
        ; 9DBA ORA <<3,X
        ldy #3
        ora (rX),y
        ; 9DBC STA <<2,X
        ldy #2
        sta (rX),y
        ; 9DBE RTS
        rts
