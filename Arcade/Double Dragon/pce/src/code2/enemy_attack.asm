; CODE2: translated from the arcade code b5:4100 - b5:52D0

; Column of the move tables for enemy X. In: X = enemy, RAM mission 0-3. Out: A = table set 0-2 for b5:4257; B kept, Y lost.
; The tables hold eight equal bytes per mission, so the result is simply the mission number, limited to 2: missions 2 and 3 share a set.
enemy_attack_set:
        ; b5:4100 LDA <<1,X ; enemy type, 2-$0A and $22, $23
        ldy #1
        lda (rX),y
        ; b5:4102 CMPA #$22 ; types $22 and $23 are variants of 8 and 9
        cmp #$22
        ; b5:4104 BCS b5_loc_4108 ; below $22: number as it is
        bcc b5_loc_4108
        ; b5:4106 SUBA #$17 ; $22 -> $0B, $23 -> $0C
        sec
        sbc #$17
b5_loc_4108:
        ; b5:4108 SUBA #$02 ; the first enemy type is 2
        sec
        sbc #$02
        ; b5:410A LSLA  ; pointers are 2 bytes
        asl a
        ; b5:410B LDY #attack_set_tbl
        ldx #<(attack_set_tbl)
        stx z:rY
        ldx #>(attack_set_tbl)
        stx z:rY+1
        ; b5:410F LDY A,Y ; table of the type
        tay
        lda (rY),y
        sta z:rT
        iny
        lda (rY),y
        sta z:rY
        lda z:rT
        sta z:rY+1
        ; b5:4112 LDA <mission ; 8 bytes per mission
        lda z:mission
        ; b5:4114 LSLA
        asl a
        ; b5:4115 LSLA
        asl a
        ; b5:4116 LSLA
        asl a
        ; b5:4117 LEAY A,Y ; row of the mission
        clx
        tay
        bpl L498_
        dex
L498_:
        clc
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        ; b5:4119 JSR random_b5 ; random number 0-7 ...
        jsr random_b5
        ; b5:411C ANDA #$07 ; ... = column; without effect, all 8 are equal
        and #$07
        ; b5:411E LDA A,Y ; set 0-2
        tay
        lda (rY),y
        ; b5:4120 RTS
        rts

; Choose the next move of an enemy; b5:4DD9 starts it once the target is in reach.
; In: X = enemy, A = table set (b5:4100), target_* loaded. Out: +$1C = planned move, b5 of +$13 = plan exists. U kept.
enemy_attack_choose:
        ; b5:4257 PSHS U
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; b5:4259 LEAS <<-3,S ; ,S+1 = offset of the table row
        phx
        phx
        phx
        ; b5:425B LDB <<1,X ; type to index: 2-$0A, then $22 and $23
        tax
        ldy #1
        lda (rX),y
        sta z:rB
        sax
        ; b5:425D CMPB #$22
        ldx z:rB
        cpx #$22
        ; b5:425F BCS b5_loc_4263
        bcc b5_loc_4263
        ; b5:4261 SUBB #$17
        tax
        lda z:rB
        sec
        sbc #$17
        sta z:rB
        sax
b5_loc_4263:
        ; b5:4263 SUBB #$02 ; first enemy type is 2
        tax
        lda z:rB
        sec
        sbc #$02
        sta z:rB
        sax
        ; b5:4265 LDY #attack_move_tbl ; tables by type
        ldx #<(attack_move_tbl)
        stx z:rY
        ldx #>(attack_move_tbl)
        stx z:rY+1
        ; b5:4269 LSLB  ; pointers are 2 bytes
        asl z:rB
        ; b5:426A LDY B,Y
        ldy z:rB
        tax
        lda (rY),y
        sta z:rT
        iny
        lda (rY),y
        sta z:rY
        lda z:rT
        sta z:rY+1
        sax
        ; b5:426D LSLA  ; one pointer per set
        asl a
        ; b5:426E LDY A,Y ; 5 rows of 16 bytes
        tay
        lda (rY),y
        sta z:rT
        iny
        lda (rY),y
        sta z:rY
        lda z:rT
        sta z:rY+1
        ; b5:4271 STY <tmp0 ; kept in tmp0 over the calls below
        ldx z:rY
        stx z:tmp0+1
        ldx z:rY+1
        stx z:tmp0
        ; b5:4274 LDY target_obj ; the player this enemy is after
        ldx a:target_obj+1
        stx z:rY
        ldx a:target_obj
        stx z:rY+1
        ; b5:4278 LDB <$1B,Y ; what the target is doing picks the row
        ldy #27
        lda (rY),y
        sta z:rB
        ; b5:427B ANDB #$3F ; state without b7 (started) and b6
        lda z:rB
        and #$3F
        sta z:rB
        ; b5:427D LDU #attack_row_by_state ; row offset by state
        ldx #<(attack_row_by_state)
        stx z:rU
        ldx #>(attack_row_by_state)
        stx z:rU+1
        ; b5:4280 LDA B,U ; $20 holds, $30 held or holding from behind, $40 stunned
        ldy z:rB
        lda (rU),y
        ; b5:4282 BNE b5_loc_428B ; one of these: row is fixed
        bne b5_loc_428B
        ; b5:4284 JSR far_target_faces_enemy ; any other state: Z set = the target looks at this enemy
        jsr far_s_far_target_faces_enemy
        ; b5:4287 BEQ b5_loc_428B ; yes: row 0
        beq b5_loc_428B
        ; b5:4289 LDA #$10 ; no: row 1, moves against a turned back
        lda #$10
b5_loc_428B:
        ; b5:428B STA <<1,S
        tsx
        sta a:$2101+1,x
        ; b5:428D JSR random_b5 ; random number 0-7 ...
        jsr random_b5
        ; b5:4290 ANDA #$07 ; ... = column, only 8 of the 16 are used
        and #$07
        ; b5:4292 ORA <<1,S ; row + column
        tsx
        ora a:$2101+1,x
        ; b5:4294 LDY <tmp0
        ldx z:tmp0+1
        stx z:rY
        ldx z:tmp0
        stx z:rY+1
        ; b5:4297 LDB A,Y ; the move
        tay
        lda (rY),y
        sta z:rB
        ; b5:4299 STB <$1C,X ; planned move; $1C is not the running move, that is +$1E
        lda z:rB
        ldy #28
        sta (rX),y
        ; b5:429C JSR attack_drop_if_unreachable ; types 4-7: grabs only a target that can be grabbed
        jsr attack_drop_if_unreachable
        ; b5:429F JSR attack_adapt_to_weapon ; a weapon in the hand changes the move
        jsr attack_adapt_to_weapon
        ; b5:42A2 JSR enemy_type2_counter ; no effect on the plan: a type 2 enemy may strike back at once
        jsr enemy_type2_counter
        ; b5:42A5 LDA <$13,X
        ldy #19
        lda (rX),y
        ; b5:42A8 ORA #$20 ; b5 = a move is planned
        ora #$20
        ; b5:42AA STA <$13,X
        ldy #19
        sta (rX),y
        ; b5:42AD LEAS <<3,S
        plx
        plx
        plx
        ; b5:42AF PULS U,PC
        plx
        stx z:rU+1
        plx
        stx z:rU
        rts

; Replace the planned move +$1C by one that suits the item in the hand of enemy X.
; +$21 = item code: 0 nothing, 1 knife, 2 bat (kind 7), 3 barrel (kind 0), 4 dynamite, 5 crate, 6 boulder (kind 3), 7 whip (kind $0E).
attack_adapt_to_weapon:
        ; b5:42B1 LDA <$21,X ; item code
        ldy #33
        lda (rX),y
        ; b5:42B4 BEQ b5_loc_42BE ; empty hands: keep the move
        beq b5_loc_42BE
        ; b5:42B6 LDY #attack_weapon_tbl ; routine by code - 1
        ldx #<(attack_weapon_tbl)
        stx z:rY
        ldx #>(attack_weapon_tbl)
        stx z:rY+1
        ; b5:42BA DECA
        dec a
        ; b5:42BB LSLA
        asl a
        ; b5:42BC JMP [A,Y] ; the routine returns to the caller
        tax
        jmp (T_b5_42BC,x)
b5_loc_42BE:
        ; b5:42BE RTS
        rts

; Knife and dynamite: the move stays. Throwing them is decided by b5:6945.
attack_weapon_keep:
        ; b5:42CD RTS
        rts

; Bat and whip: swing them. Two tables run one after the other: b5:4351 first turns the kick from behind or the grab into move 0,
; then b5:432D turns moves 0 and 4 into the swing of the type. So a planned grab ends up as a swing too.
attack_weapon_light:
        ; b5:42CE LDY #attack_replace_one ; pairs move, replacement, two bytes for each type from 0 on
        ldx #<(attack_replace_one)
        stx z:rY
        ldx #>(attack_replace_one)
        stx z:rY+1
        ; b5:42D2 LDA <<1,X ; type to index, here without the - 2
        ldy #1
        lda (rX),y
        ; b5:42D4 CMPA #$22
        cmp #$22
        ; b5:42D6 BCS b5_loc_42DA
        bcc b5_loc_42DA
        ; b5:42D8 SUBA #$17 ; $22 -> $0B, $23 -> $0C
        sec
        sbc #$17
b5_loc_42DA:
        ; b5:42DA LSLA
        asl a
        ; b5:42DB LDB A,Y ; move to replace, $FF = none
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; b5:42DD CMPB <$1C,X ; compare with the planned move
        tax
        lda z:rB
        ldy #28
        cmp (rX),y
        sax
        ; b5:42E0 BNE b5_loc_42E8 ; no: keep
        bne b5_loc_42E8
        ; b5:42E2 INCA  ; replacement behind it
        inc a
        ; b5:42E3 LDA A,Y
        tay
        lda (rY),y
        ; b5:42E5 STA <$1C,X ; new planned move
        ldy #28
        sta (rX),y
b5_loc_42E8:
        ; b5:42E8 LDA <<1,X ; one more rule for type 3 alone
        ldy #1
        lda (rX),y
        ; b5:42EA CMPA #$03
        cmp #$03
        ; b5:42EC BNE b5_loc_42FA
        bne b5_loc_42FA
        ; b5:42EE LDA <$1C,X ; never reached: type 3 cannot carry anything (its list at b1:5282 is empty and no spawn record gives it an item)
        ldy #28
        lda (rX),y
        ; b5:42F1 CMPA #$0A ; the grab from the front ...
        cmp #$0A
        ; b5:42F3 BNE b5_loc_42FA
        bne b5_loc_42FA
        ; b5:42F5 LDA #$03 ; ... becomes the jump kick
        lda #$03
        ; b5:42F7 STA <$1C,X
        ldy #28
        sta (rX),y
b5_loc_42FA:
        ; b5:42FA LDY #attack_replace_rows ; second table, rows of 6 bytes
        ldx #<(attack_replace_rows)
        stx z:rY
        ldx #>(attack_replace_rows)
        stx z:rY+1
        ; b5:42FE CLRB  ; high byte of the product below comes from MUL, this CLRB has no effect
        stz z:rB
        ; b5:42FF LDA <<1,X ; type to index once more
        ldy #1
        lda (rX),y
        ; b5:4301 CMPA #$22
        cmp #$22
        ; b5:4303 BCS b5_loc_4307
        bcc b5_loc_4307
        ; b5:4305 SUBA #$17
        sec
        sbc #$17
b5_loc_4307:
        ; b5:4307 SUBA #$02 ; types 2 and 4-7 have no row
        sec
        sbc #$02
        ; b5:4309 BEQ b5_loc_432C
        beq b5_loc_432C
        ; b5:430B CMPA #$01 ; type 3 = row 0
        cmp #$01
        ; b5:430D BEQ b5_loc_4317
        beq b5_loc_4317
        ; b5:430F CMPA #$06 ; 4-7: done
        cmp #$06
        ; b5:4311 BCS b5_loc_432C
        bcc b5_loc_432C
        ; b5:4313 SUBA #$05 ; types 8, 9, $0A, $22, $23 = rows 1-5
        sec
        sbc #$05
        ; b5:4315 TFR A,B
        sta z:rB
b5_loc_4317:
        ; b5:4317 LDA #$06 ; row length
        lda #$06
        ; b5:4319 MUL
        jsr mul8
        ; b5:431A LEAY D,Y
        tax
        clc
        lda z:rB
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
b5_loc_431C:
        ; b5:431C LDA ,Y+ ; look for the planned move among the first entries
        lda (rY)
        inc z:rY
        bne L499_
        inc z:rY+1
L499_:
        ; b5:431E CMPA #$FF ; end of the list: keep it
        cmp #$FF
        ; b5:4320 BEQ b5_loc_432C
        beq b5_loc_432C
        ; b5:4322 CMPA <$1C,X
        ldy #28
        cmp (rX),y
        ; b5:4325 BNE b5_loc_431C
        bne b5_loc_431C
        ; b5:4327 LDA <<2,Y ; Y is one past the key: the replacement stands 3 bytes behind the key
        ldy #2
        lda (rY),y
        ; b5:4329 STA <$1C,X ; new planned move
        ldy #28
        sta (rX),y
b5_loc_432C:
        ; b5:432C RTS
        rts

; Barrel, crate and boulder: one fixed move per type, the throw of the heavy item.
attack_weapon_heavy:
        ; b5:436B LDA <<1,X ; type to index 0-$0A
        ldy #1
        lda (rX),y
        ; b5:436D CMPA #$22
        cmp #$22
        ; b5:436F BCS b5_loc_4373
        bcc b5_loc_4373
        ; b5:4371 SUBA #$17 ; $22 -> $0B
        sec
        sbc #$17
b5_loc_4373:
        ; b5:4373 SUBA #$02
        sec
        sbc #$02
        ; b5:4375 LDY #attack_heavy_move ; one byte per type
        ldx #<(attack_heavy_move)
        stx z:rY
        ldx #>(attack_heavy_move)
        stx z:rY+1
        ; b5:4379 LDA A,Y ; move for this type
        tay
        lda (rY),y
        ; b5:437B CMPA #$FF ; $FF: this type does not lift heavy things, keep
        cmp #$FF
        ; b5:437D BEQ b5_loc_4382
        beq b5_loc_4382
        ; b5:437F STA <$1C,X
        ldy #28
        sta (rX),y
b5_loc_4382:
        ; b5:4382 RTS
        rts

; Types 4-7 (the big men) with empty hands: only a target on the same floor that stands, reels or is stunned can be seized, else move 0 (punch).
; In: X = enemy. Changes +$1C.
attack_drop_if_unreachable:
        ; b5:438E LDA <$21,X ; carries something: keep the move
        ldy #33
        lda (rX),y
        ; b5:4391 BNE b5_loc_43BE
        bne b5_loc_43BE
        ; b5:4393 LDA <<1,X ; types 4-7 only
        ldy #1
        lda (rX),y
        ; b5:4395 CMPA #$04
        cmp #$04
        ; b5:4397 BCS b5_loc_43BE
        bcc b5_loc_43BE
        ; b5:4399 CMPA #$08 ; 8 and up: not these
        cmp #$08
        ; b5:439B BCC b5_loc_43BE
        bcs b5_loc_43BE
        ; b5:439D LDY target_obj ; the player he is after
        ldx a:target_obj+1
        stx z:rY
        ldx a:target_obj
        stx z:rY+1
        ; b5:43A1 LDD <<8,X ; height of both
        ldy #9
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b5:43A3 CMPD <<8,Y
        ldy #8
        cmp (rY),y
        bne L500_
        tax
        lda z:rB
        iny
        cmp (rY),y
        sax
L500_:
        ; b5:43A6 BNE b5_loc_43B9 ; not on the same floor: punch
        bne b5_loc_43B9
        ; b5:43A8 LDA <$1B,Y ; state of the target
        ldy #27
        lda (rY),y
        ; b5:43AB ANDA #$3F
        and #$3F
        ; b5:43AD CMPA #$04 ; states from 4 on: punch
        cmp #$04
        ; b5:43AF BCC b5_loc_43B9
        bcs b5_loc_43B9
        ; b5:43B1 LDY #attack_reach_state ; 0 stands, 2 hit, 3 stunned = 0
        ldx #<(attack_reach_state)
        stx z:rY
        ldx #>(attack_reach_state)
        stx z:rY+1
        ; b5:43B5 LDA A,Y ; 0 = can be seized
        tay
        lda (rY),y
        ; b5:43B7 BEQ b5_loc_43BE
        beq b5_loc_43BE
b5_loc_43B9:
        ; b5:43B9 LDA #$00 ; move 0
        lda #$00
        ; b5:43BB STA <$1C,X
        ldy #28
        sta (rX),y
b5_loc_43BE:
        ; b5:43BE RTS
        rts

; Counter-attack of the last boss (type 2): when his target uses attack 8 (blow with a half turn) near him he answers with attack 3 at once, chance 3 in 4.
; In: X = enemy, target_*. Called for every plan and once per update in mission 3. The attack state is set without the usual plan.
enemy_type2_counter:
        ; b5:43C3 LDA <<1,X ; type 2 only
        ldy #1
        lda (rX),y
        ; b5:43C5 CMPA #$02
        cmp #$02
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:43C7 BNE b5_loc_4420
        beq *+5
        jmp b5_loc_4420
        ; b5:43C9 LDA <$15,X ; b6 = airborne
        ldy #21
        lda (rX),y
        ; b5:43CC BITA #$40
        bit #$40
        ; b5:43CE BNE b5_loc_4420 ; not while he jumps
        beq *+5
        jmp b5_loc_4420
        ; b5:43D0 LDA <$1B,X ; only from state 0
        ldy #27
        lda (rX),y
        ; b5:43D3 ANDA #$3F
        and #$3F
        ; b5:43D5 CMPA #$00
        cmp #$00
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:43D7 BNE b5_loc_4420
        beq *+5
        jmp b5_loc_4420
        ; b5:43D9 LDY target_obj ; from here on only with an idle boss near his target
        ldx a:target_obj+1
        stx z:rY
        ldx a:target_obj
        stx z:rY+1
        ; b5:43DD LDA <$1B,Y
        ldy #27
        lda (rY),y
        ; b5:43E0 ANDA #$3F ; the target attacks (7) ...
        and #$3F
        ; b5:43E2 CMPA #$07
        cmp #$07
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:43E4 BNE b5_loc_4420
        bne b5_loc_4420
        ; b5:43E6 LDA <$1E,Y ; number of the attack
        ldy #30
        lda (rY),y
        ; b5:43E9 CMPA #$08 ; ... with attack 8
        cmp #$08
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:43EB BNE b5_loc_4420
        bne b5_loc_4420
        ; b5:43ED LDA <$15,X ; tested before, still on the ground. From here to the end not reached in play: it needs attack 8 of the player in the few frames the boss is idle
        ldy #21
        lda (rX),y
        ; b5:43F0 BITA #$40
        bit #$40
        ; b5:43F2 BNE b5_loc_4420
        bne b5_loc_4420
        ; b5:43F4 JSR random_b5 ; 1 of 4: let it pass
        jsr random_b5
        ; b5:43F7 ANDA #$03
        and #$03
        ; b5:43F9 BEQ b5_loc_4420
        beq b5_loc_4420
        ; b5:43FB LDA <$1B,X ; his state is 0 here, so the next test never applies
        ldy #27
        lda (rX),y
        ; b5:43FE ANDA #$3F
        and #$3F
        ; b5:4400 CMPA #$07
        cmp #$07
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:4402 BNE b5_loc_440B
        bne b5_loc_440B
        ; b5:4404 LDA <$1E,X ; already running attack 3
        ldy #30
        lda (rX),y
        ; b5:4407 CMPA #$03
        cmp #$03
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:4409 BEQ b5_loc_4420
        beq b5_loc_4420
b5_loc_440B:
        ; b5:440B LDA #$07 ; state 7 = attack
        lda #$07
        ; b5:440D STA <$1B,X ; starts anew, b7 clear
        ldy #27
        sta (rX),y
        ; b5:4410 LDA #$03 ; attack 3: poses $25, $26
        lda #$03
        ; b5:4412 STA <$1E,X
        ldy #30
        sta (rX),y
        ; b5:4415 JSR far_target_faces_enemy ; Z set = the target looks at him
        jsr far_s_far_target_faces_enemy
        ; b5:4418 BEQ b5_loc_4420
        beq b5_loc_4420
        ; b5:441A LDA <<3,X ; turned away: only sets the bit "looks left", so he may strike with his own back to a target on the right
        ldy #3
        lda (rX),y
        ; b5:441C ORA #$80
        ora #$80
        ; b5:441E STA <<3,X
        ldy #3
        sta (rX),y
b5_loc_4420:
        ; b5:4420 RTS
        rts

; Random byte. Out: A, flags of the last addition; B kept. The same code as b0:45B1 with the same seed bytes rng_0-rng_3.
random_b5:
        ; b5:4DB3 PSHS DP,B
        ldx z:rB
        phx
        ; b5:4DB5 CLRA
        cla
        clc
        ; b5:4DB6 TFR A,DP ; direct page 0
        ; b5:4DB8 LDB #$04 ; 4 rounds
        ldx #$04
        stx z:rB
        ; b5:4DBA INC <rng_0 ; two bytes count up with each call
        inc z:rng_0
        ; b5:4DBC INC <rng_2
        inc z:rng_2
b5_loc_4DBE:
        ; b5:4DBE ROR <rng_1 ; shift register over rng_1, rng_2, rng_3; the carry enters at the top
        ror z:rng_1
        ; b5:4DC0 ROR <rng_2
        ror z:rng_2
        ; b5:4DC2 ROR <rng_3
        ror z:rng_3
        ; b5:4DC4 BCS b5_loc_4DCC ; a 1 came out: only shift
        bcs b5_loc_4DCC
        ; b5:4DC6 LDA <rng_2 ; a 0: mix rng_0 into rng_2
        lda z:rng_2
        ; b5:4DC8 ADCA <rng_0
        adc z:rng_0
        ; b5:4DCA STA <rng_2
        sta z:rng_2
b5_loc_4DCC:
        ; b5:4DCC DECB
        dec z:rB
        ; b5:4DCD BNE b5_loc_4DBE
        bne b5_loc_4DBE
        ; b5:4DCF LDA <rng_1 ; sum of the three as result
        lda z:rng_1
        ; b5:4DD1 ADCA <rng_3 ; with the carries of both additions
        adc z:rng_3
        ; b5:4DD3 STA <rng_3
        sta z:rng_3
        ; b5:4DD5 ADCA <rng_2 ; result, rng_3 keeps the sum so far
        adc z:rng_2
        ; b5:4DD7 PULS B,DP,PC
        plx
        stx z:rB
        rts

; Start the planned move of enemy X when the target is in reach.
; In: X = enemy, target_*, +$1C and b5 of +$13. Out: carry set = started (state 7, +$1E = move), carry clear = not. U kept.
; The plan stays when the target is only too far, too near or at another depth; it is dropped when its state or a ladder makes the move impossible.
enemy_attack_execute:
        ; b5:4DD9 PSHS U ; locals: ,S row, ,S+2 height difference, ,S+4 1 = target much higher
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; b5:4DDB LEAS <<-6,S
        phx
        phx
        phx
        phx
        phx
        phx
        ; b5:4DDD LDA <$13,X ; b5 = a move is planned
        ldy #19
        lda (rX),y
        ; b5:4DE0 ANDA #$20
        and #$20
        ; b5:4DE2 LBEQ attack_exec_no ; none
        bne *+5
        jmp attack_exec_no
        ; b5:4DE6 LDD <<6,X ; one forbidden place, without a test of the mission:
        ldy #7
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b5:4DE8 CMPD #$0060 ; y $60 and deeper ...
        cmp #$00
        bne L501_
        ldx z:rB
        cpx #$60
L501_:
        ; b5:4DEC BCS attack_exec_check_depth
        bcc attack_exec_check_depth
        ; b5:4DEE LDD <<4,X ; ... and x $1760-$18EF, beside the statue walk of mission 3: the enemy is still outside the walk
        ldy #5
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b5:4DF0 CMPD #$1760
        cmp #$17
        bne L502_
        ldx z:rB
        cpx #$60
L502_:
        ; b5:4DF4 BCS attack_exec_check_depth
        bcc attack_exec_check_depth
        ; b5:4DF6 CMPD #$18F0
        cmp #$18
        bne L503_
        ldx z:rB
        cpx #$F0
L503_:
        ; b5:4DFA LBCS attack_exec_no
        bcs *+5
        jmp attack_exec_no
attack_exec_check_depth:
        ; b5:4DFE LDU target_obj ; U = target player from here on
        ldx a:target_obj+1
        stx z:rU
        ldx a:target_obj
        stx z:rU+1
        ; b5:4E01 LDA target_dy ; distance in depth
        lda a:target_dy
        ; b5:4E04 CMPA #$04 ; 3 or less: in line
        cmp #$04
        ; b5:4E06 BCS b5_loc_4E17
        bcc b5_loc_4E17
        ; b5:4E08 LDB <$31,U ; +$31 b3, b4 = on a ladder
        tax
        ldy #49
        lda (rU),y
        sta z:rB
        sax
        ; b5:4E0B BITB #$18 ; a climbing target may be 7 off, the ladder is not quite in line
        tax
        lda z:rB
        and #$18
        sax
        ; b5:4E0D LBEQ attack_exec_no
        bne *+5
        jmp attack_exec_no
        ; b5:4E11 CMPA #$08
        cmp #$08
        ; b5:4E13 LBCC attack_exec_no
        bcc *+5
        jmp attack_exec_no
b5_loc_4E17:
        ; b5:4E17 LDA target_dx ; distance across
        lda a:target_dx
        ; b5:4E1A CMPA #$10 ; nearer than 16 pixels: the blow would go past it
        cmp #$10
        ; b5:4E1C LBCS attack_exec_no
        bcs *+5
        jmp attack_exec_no
        ; b5:4E20 LDA <$1B,U ; state of the target
        ldy #27
        lda (rU),y
        ; b5:4E23 ANDA #$3F
        and #$3F
        ; b5:4E25 LDY #attack_state_row ; row of the reach table, or $FF
        ldx #<(attack_state_row)
        stx z:rY
        ldx #>(attack_state_row)
        stx z:rY+1
        ; b5:4E29 LDA A,Y
        tay
        lda (rY),y
        ; b5:4E2B LBMI attack_exec_drop_plan ; cannot be hit in this state (falls, lies, gets up ...): drop the plan
        bpl *+5
        jmp attack_exec_drop_plan
        ; b5:4E2F STA ,S
        tsx
        sta a:$2101+0,x
        ; b5:4E31 LDD <<8,U ; height of the target above the enemy
        ldy #9
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; b5:4E33 SUBD <<8,X
        tax
        sec
        lda z:rB
        ldy #9
        sbc (rX),y
        sta z:rB
        txa
        dey
        sbc (rX),y
        tax
        ; b5:4E35 LBMI attack_exec_no ; target is lower: wait
        bpl *+5
        jmp attack_exec_no
        ; b5:4E39 STD <<2,S
        tsx
        sta a:$2101+2,x
        ldy z:rB
        say
        sta a:$2101+3,x
        say
        ; b5:4E3B LDA <$31,X ; enemy on a ladder itself: drop the plan
        ldy #49
        lda (rX),y
        ; b5:4E3E ANDA #$18
        and #$18
        ; b5:4E40 LBNE attack_exec_drop_plan
        beq *+5
        jmp attack_exec_drop_plan
        ; b5:4E44 LDA <$31,U ; b3, b4 = target on a ladder
        ldy #49
        lda (rU),y
        ; b5:4E47 ANDA #$18
        and #$18
        ; b5:4E49 BEQ b5_loc_4E81 ; no: the planned move is good
        bne *+5
        jmp b5_loc_4E81
        ; b5:4E4B CLR <<4,S ; yes: choose another move by the height of the target
        tsx
        stz a:$2101+4,x
        ; b5:4E4D LDD <<2,S
        tsx
        ldy a:$2101+3,x
        sty z:rB
        lda a:$2101+2,x
        ; b5:4E4F CMPD #$0070 ; $70 and higher: out of reach
        cmp #$00
        bne L504_
        ldx z:rB
        cpx #$70
L504_:
        ; b5:4E53 LBCC attack_exec_no
        bcc *+5
        jmp attack_exec_no
        ; b5:4E57 CMPD #$0010 ; below $10: feet of the target at hand
        cmp #$00
        bne L505_
        ldx z:rB
        cpx #$10
L505_:
        ; b5:4E5B BCS b5_loc_4E5F
        bcc b5_loc_4E5F
        ; b5:4E5D INC <<4,S ; 1 = target $10 or more higher
        tsx
        inc a:$2101+4,x
b5_loc_4E5F:
        ; b5:4E5F LDY #attack_climber_move ; 12 bytes per type, 6 per height
        ldx #<(attack_climber_move)
        stx z:rY
        ldx #>(attack_climber_move)
        stx z:rY+1
        ; b5:4E63 LDA <<1,X ; type to index
        ldy #1
        lda (rX),y
        ; b5:4E65 CMPA #$22
        cmp #$22
        ; b5:4E67 BCS b5_loc_4E6B ; below $22: number as it is
        bcc b5_loc_4E6B
        ; b5:4E69 SUBA #$17 ; $22 -> $0B
        sec
        sbc #$17
b5_loc_4E6B:
        ; b5:4E6B SUBA #$02
        sec
        sbc #$02
        ; b5:4E6D LDB #$0C
        ldx #$0C
        stx z:rB
        ; b5:4E6F MUL
        jsr mul8
        ; b5:4E70 LEAY D,Y
        tax
        clc
        lda z:rB
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        ; b5:4E72 LDA <<4,S ; half of the row by height
        tsx
        lda a:$2101+4,x
        ; b5:4E74 LDB #$06
        ldx #$06
        stx z:rB
        ; b5:4E76 MUL
        jsr mul8
        ; b5:4E77 LEAY D,Y
        tax
        clc
        lda z:rB
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        ; b5:4E79 LDA <$21,X ; column = item code. Only columns 0-5 exist: codes 6 and 7 read the next half row or the next type, see analysis/bugs/b5a.md
        ldy #33
        lda (rX),y
        ; b5:4E7C LDA A,Y
        tay
        lda (rY),y
        ; b5:4E7E STA <$1C,X ; new planned move
        ldy #28
        sta (rX),y
b5_loc_4E81:
        ; b5:4E81 LDB <$1C,X ; now the reach of the move
        ldy #28
        lda (rX),y
        sta z:rB
        ; b5:4E84 LDY #enemy_attack_reach_tbl ; type to index
        ldx #<(enemy_attack_reach_tbl)
        stx z:rY
        ldx #>(enemy_attack_reach_tbl)
        stx z:rY+1
        ; b5:4E88 LDA <<1,X
        ldy #1
        lda (rX),y
        ; b5:4E8A CMPA #$22
        cmp #$22
        ; b5:4E8C BCS b5_loc_4E90
        bcc b5_loc_4E90
        ; b5:4E8E SUBA #$17
        sec
        sbc #$17
b5_loc_4E90:
        ; b5:4E90 SUBA #$02
        sec
        sbc #$02
        ; b5:4E92 LSLA
        asl a
        ; b5:4E93 LDY A,Y ; 6 row pointers
        tay
        tax
        lda (rY),y
        sta z:rT
        iny
        lda (rY),y
        sta z:rY
        lda z:rT
        sta z:rY+1
        sax
        ; b5:4E96 TST ,S ; row 0 = target is free
        tsx
        tay
        lda a:$2101+0,x
        say
        ; b5:4E98 BNE b5_loc_4EA1
        bne b5_loc_4EA1
        ; b5:4E9A JSR far_target_faces_enemy ; Z set = it looks at the enemy
        jsr far_s_far_target_faces_enemy
        ; b5:4E9D BEQ b5_loc_4EA1
        beq b5_loc_4EA1
        ; b5:4E9F INC ,S ; turned away: row 1
        tsx
        inc a:$2101+0,x
b5_loc_4EA1:
        ; b5:4EA1 LDB ,S ; row pointer
        tsx
        ldy a:$2101+0,x
        sty z:rB
        ; b5:4EA3 LSLB
        asl z:rB
        ; b5:4EA4 LDY B,Y
        ldy z:rB
        lda (rY),y
        sta z:rT
        iny
        lda (rY),y
        sta z:rY
        lda z:rT
        sta z:rY+1
        ; b5:4EA7 LDB <$3A,X ; distance across to player 1 ...
        ldy #58
        lda (rX),y
        sta z:rB
        ; b5:4EAA LDA <$14,X ; b6 of +$14 = the target is player 2
        ldy #20
        lda (rX),y
        ; b5:4EAD ANDA #$40 ; target is player 1
        and #$40
        ; b5:4EAF BEQ b5_loc_4EB4
        beq b5_loc_4EB4
        ; b5:4EB1 LDB <$3C,X ; ... or player 2
        ldy #60
        lda (rX),y
        sta z:rB
b5_loc_4EB4:
        ; b5:4EB4 LDA <$1C,X ; the move is the column
        ldy #28
        lda (rX),y
        ; b5:4EB7 CMPB A,Y ; all reaches are $20: start at a distance of $10-$1F
        tay
        tax
        lda z:rB
        cmp (rY),y
        sax
        ; b5:4EB9 BCC attack_exec_no ; too far: wait
        bcs attack_exec_no
        ; b5:4EBB STA <$1E,X ; +$1E = move that runs
        ldy #30
        sta (rX),y
        ; b5:4EBE CMPA #$01 ; types 4-7: move 1 seizes the target
        cmp #$01
        ; b5:4EC0 BNE b5_loc_4ED7
        bne b5_loc_4ED7
        ; b5:4EC2 LDA <<1,X ; move 1 of types 4-7 grabs the target
        ldy #1
        lda (rX),y
        ; b5:4EC4 CMPA #$04
        cmp #$04
        ; b5:4EC6 BCS b5_loc_4ED7
        bcc b5_loc_4ED7
        ; b5:4EC8 CMPA #$08 ; other types: 1 is a normal attack
        cmp #$08
        ; b5:4ECA BCC b5_loc_4ED7
        bcs b5_loc_4ED7
        ; b5:4ECC LDA #$0C ; target: state $0C = held, invisible, drawn together with the holder
        lda #$0C
        ; b5:4ECE STA <$1B,U
        ldy #27
        sta (rU),y
        ; b5:4ED1 STX <$2D,U ; +$2D = partner, both ways
        lda z:rX+1
        ldy #45
        sta (rU),y
        lda z:rX
        iny
        sta (rU),y
        ; b5:4ED4 STU <$2D,X
        lda z:rU+1
        ldy #45
        sta (rX),y
        lda z:rU
        iny
        sta (rX),y
b5_loc_4ED7:
        ; b5:4ED7 LDA #$07 ; state 7 = attack
        lda #$07
        ; b5:4ED9 STA <$1B,X
        ldy #27
        sta (rX),y
        ; b5:4EDC LDA <$13,X
        ldy #19
        lda (rX),y
        ; b5:4EDF ANDA #$DF ; plan carried out
        and #$DF
        ; b5:4EE1 STA <$13,X
        ldy #19
        sta (rX),y
        ; b5:4EE4 LEAS <<6,S
        tay
        tsx
        txa
        clc
        adc #6
        tax
        txs
        tya
        ; b5:4EE6 ORCC #$01 ; carry set = started
        sec
        ; b5:4EE8 PULS U,PC
        plx
        stx z:rU+1
        plx
        stx z:rU
        rts
attack_exec_drop_plan:
        ; b5:4EEA LDA <$13,X ; drop the plan
        ldy #19
        lda (rX),y
        ; b5:4EED ANDA #$DF
        and #$DF
        ; b5:4EEF STA <$13,X
        ldy #19
        sta (rX),y
attack_exec_no:
        ; b5:4EF2 LEAS <<6,S
        tay
        tsx
        txa
        clc
        adc #6
        tax
        txs
        tya
        ; b5:4EF4 ANDCC #$FE ; carry clear = nothing started
        clc
        ; b5:4EF6 PULS U,PC
        plx
        stx z:rU+1
        plx
        stx z:rU
        rts

; Decide by chance whether enemy X plans an attack now. Called in every update of AI mode 0. All registers kept.
; In: target_*, +$13, +$38. Out: plan in +$1C and b5 of +$13, or b6 of +$38 = refused, no new throw of the dice before frame_count passes a multiple of 16.
enemy_attack_plan:
        ; b5:510F PSHS U,Y,X,B,A
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ldx z:rB
        phx
        pha
        ; b5:5111 LEAS <<-1,S ; ,S = column of the chance table
        phx
        ; b5:5113 LDY target_obj
        ldx a:target_obj+1
        stx z:rY
        ldx a:target_obj
        stx z:rY+1
        ; b5:5117 LDA <$13,X ; b5 = move already planned
        ldy #19
        lda (rX),y
        ; b5:511A ANDA #$20
        and #$20
        ; b5:511C LBNE attack_plan_exit
        beq *+5
        jmp attack_plan_exit
        ; b5:5120 LDA <$38,X ; b6 = refused a moment ago
        ldy #56
        lda (rX),y
        ; b5:5123 ANDA #$40
        and #$40
        ; b5:5125 LBNE attack_plan_pause
        beq *+5
        jmp attack_plan_pause
        ; b5:5129 LDA target_dy ; depth
        lda a:target_dy
        ; b5:512C CMPA #$1C ; $1C and more: too far to think of it
        cmp #$1C
        rol a
        eor #1
        ror a
        ; b5:512E LBCC attack_plan_exit
        bcs *+5
        jmp attack_plan_exit
        ; b5:5132 LDA target_dx ; across
        lda a:target_dx
        ; b5:5135 CMPA #$3C ; $3C and more: too far
        cmp #$3C
        rol a
        eor #1
        ror a
        ; b5:5137 LBCC attack_plan_exit
        bcs *+5
        jmp attack_plan_exit
        ; b5:513B LDA <<1,X ; type to index
        ldy #1
        lda (rX),y
        ; b5:513D CMPA #$22
        cmp #$22
        ; b5:513F BCS b5_loc_5143
        bcc b5_loc_5143
        ; b5:5141 SUBA #$17 ; $22 -> $0B
        sec
        sbc #$17
b5_loc_5143:
        ; b5:5143 SUBA #$02
        sec
        sbc #$02
        ; b5:5145 STA ,S
        tsx
        sta a:$2101+0,x
        ; b5:5147 LSLA  ; 6 columns per type: * 4 + * 2
        asl a
        ; b5:5148 LSLA
        asl a
        ; b5:5149 ADDA ,S
        tsx
        clc
        adc a:$2101+0,x
        ; b5:514B ADDA ,S
        tsx
        clc
        adc a:$2101+0,x
        ; b5:514D STA ,S
        tsx
        sta a:$2101+0,x
        ; b5:514F LDA <$1B,Y ; state of the target
        ldy #27
        lda (rY),y
        ; b5:5152 ANDA #$3F
        and #$3F
        ; b5:5154 CMPA #$09 ; 9 = it holds somebody from behind
        cmp #$09
        ; b5:5156 BNE b5_loc_5165
        bne b5_loc_5165
        ; b5:5158 JSR far_target_faces_enemy ; Z set = it looks here
        php
        say
        pla
        eor #1
        pha
        say
        plp
        jsr far_s_far_target_faces_enemy
        ; b5:515B BEQ attack_plan_exit ; yes: do not attack
        bne *+5
        jmp attack_plan_exit
        ; b5:515D LDA ,S ; column 2
        tsx
        lda a:$2101+0,x
        ; b5:515F ADDA #$02 ; column 2: $04 or $05
        clc
        adc #$02
        ; b5:5161 STA ,S
        tsx
        sta a:$2101+0,x
        ; b5:5163 BRA attack_plan_roll
        bra attack_plan_roll
b5_loc_5165:
        ; b5:5165 CMPA #$0A ; $0A = it is held from behind
        cmp #$0A
        ; b5:5167 BNE b5_loc_5176
        bne b5_loc_5176
        ; b5:5169 JSR far_target_faces_enemy ; only a target that looks here, its front is open
        php
        say
        pla
        eor #1
        pha
        say
        plp
        jsr far_s_far_target_faces_enemy
        ; b5:516C BNE attack_plan_exit
        beq *+5
        jmp attack_plan_exit
        ; b5:516E LDA ,S ; column 3
        tsx
        lda a:$2101+0,x
        ; b5:5170 ADDA #$03
        clc
        adc #$03
        ; b5:5172 STA ,S
        tsx
        sta a:$2101+0,x
        ; b5:5174 BRA attack_plan_roll
        bra attack_plan_roll
b5_loc_5176:
        ; b5:5176 CMPA #$06 ; 6 and 8 = it holds somebody in front of it
        cmp #$06
        ; b5:5178 BEQ b5_loc_517E
        beq b5_loc_517E
        ; b5:517A CMPA #$08
        cmp #$08
        ; b5:517C BNE b5_loc_518B
        bne b5_loc_518B
b5_loc_517E:
        ; b5:517E JSR far_target_faces_enemy ; only from behind
        php
        say
        pla
        eor #1
        pha
        say
        plp
        jsr far_s_far_target_faces_enemy
        ; b5:5181 BEQ attack_plan_exit
        bne *+5
        jmp attack_plan_exit
        ; b5:5183 LDA ,S ; column 4
        tsx
        lda a:$2101+0,x
        ; b5:5185 ADDA #$04
        clc
        adc #$04
        ; b5:5187 STA ,S
        tsx
        sta a:$2101+0,x
        ; b5:5189 BRA attack_plan_roll
        bra attack_plan_roll
b5_loc_518B:
        ; b5:518B CMPA #$03 ; 3 = stunned
        cmp #$03
        ; b5:518D BNE b5_loc_5197
        bne b5_loc_5197
        ; b5:518F LDA ,S ; column 5, the greatest chance
        tsx
        lda a:$2101+0,x
        ; b5:5191 ADDA #$05
        clc
        adc #$05
        ; b5:5193 STA ,S
        tsx
        sta a:$2101+0,x
        ; b5:5195 BRA attack_plan_roll
        bra attack_plan_roll
b5_loc_5197:
        ; b5:5197 JSR far_target_faces_enemy ; all other states: Z set = it looks here
        php
        say
        pla
        eor #1
        pha
        say
        plp
        jsr far_s_far_target_faces_enemy
        ; b5:519A BEQ attack_plan_roll ; yes: column 0
        beq attack_plan_roll
        ; b5:519C INC ,S ; no: column 1
        tsx
        inc a:$2101+0,x
attack_plan_roll:
        ; b5:519E LDA ,S ; upper limit of the level: 7 = always
        tsx
        lda a:$2101+0,x
        ; b5:51A0 LDB #$07
        ldx #$07
        stx z:rB
        ; b5:51A2 STB <tmp0
        ldx z:rB
        stx z:tmp0
        ; b5:51A4 LDY #attack_chance_tbl ; row by type, column by situation
        ldx #<(attack_chance_tbl)
        stx z:rY
        ldx #>(attack_chance_tbl)
        stx z:rY+1
        ; b5:51A8 LDB A,Y ; level of this situation
        tay
        lda (rY),y
        sta z:rB
        ; b5:51AA STB <tmp1
        ldx z:rB
        stx z:tmp1
        ; b5:51AC JSR chance_roll ; $FF with a chance of (level + difficulty + 1) / 8
        jsr chance_roll
        ; b5:51AF BNE b5_loc_51BB ; yes
        bne b5_loc_51BB
        ; b5:51B1 LDA <$38,X ; +$38 = AI mode, b6 = pause
        ldy #56
        lda (rX),y
        ; b5:51B4 ORA #$40 ; refused: b6 = wait
        ora #$40
        ; b5:51B6 STA <$38,X
        ldy #56
        sta (rX),y
        ; b5:51B9 BRA attack_plan_exit
        bra attack_plan_exit
b5_loc_51BB:
        ; b5:51BB JSR enemy_attack_set ; table set by mission
        jsr enemy_attack_set
        ; b5:51BE JSR enemy_attack_choose ; choose the move
        jsr enemy_attack_choose
        ; b5:51C1 BRA attack_plan_exit
        bra attack_plan_exit
attack_plan_pause:
        ; b5:51C3 LDA <frame_count ; wait until frame_count b1-b3 are 0, at most 14 frames
        lda z:frame_count
        ; b5:51C5 ANDA #$0E
        and #$0E
        ; b5:51C7 BNE attack_plan_exit
        bne attack_plan_exit
        ; b5:51C9 LDA <$38,X ; the next call throws again
        ldy #56
        lda (rX),y
        ; b5:51CC ANDA #$BF
        and #$BF
        ; b5:51CE STA <$38,X
        ldy #56
        sta (rX),y
attack_plan_exit:
        ; b5:51D1 LEAS <<1,S
        plx
        ; b5:51D3 PULS A,B,X,Y,U,PC
        pla
        plx
        stx z:rB
        plx
        stx z:rY+1
        plx
        stx z:rY
        rts

; Random decision that gets more likely with the difficulty. In: tmp1 = level, tmp0 = upper limit of the level (0-7).
; Out: A = $FF and Z clear with a chance of (n + 1) / 8, else A = 0 and Z set; n = min(level + difficulty, limit). tmp0 is changed.
chance_roll:
        ; b5:5217 PSHS Y,X,DP,B
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ; b5:5219 LDA <tmp1 ; level ...
        lda z:tmp1
        ; b5:521B ADDA <difficulty ; ... + 0 easy to 3 hardest
        clc
        adc z:difficulty
        ; b5:521D CMPA <tmp0 ; not above the limit
        cmp z:tmp0
        ; b5:521F BCS b5_loc_5223
        bcc b5_loc_5223
        ; b5:5221 LDA <tmp0
        lda z:tmp0
b5_loc_5223:
        ; b5:5223 LSLA  ; 8 columns per level
        asl a
        ; b5:5224 LSLA
        asl a
        ; b5:5225 LSLA
        asl a
        ; b5:5226 STA <tmp0
        sta z:tmp0
        ; b5:5228 JSR random_b5 ; random number 0-7 ...
        jsr random_b5
        ; b5:522B ANDA #$07 ; ... = column
        and #$07
        ; b5:522D ORA <tmp0
        ora z:tmp0
        ; b5:522F LDY #chance_tbl
        ldx #<(chance_tbl)
        stx z:rY
        ldx #>(chance_tbl)
        stx z:rY+1
        ; b5:5233 LDA A,Y ; sets Z for the caller; PULS leaves the flags alone
        tay
        lda (rY),y
        ; b5:5235 PULS B,DP,X,Y,PC
        php
        ply
        sty z:rT
        plx
        stx z:rY+1
        plx
        stx z:rY
        ldy z:rT
        phy
        plp
        rts

; Walking and climbing pictures of object X (players and enemies), one call per update of the object.
; +$37 = sequence: 0 and 1 walk, 2-7 climb (2, 4 up; 3, 5 down; 6 right, 7 left), 8 step off at the top, 9 at the bottom. +$18 = step, +$19 = calls left. Sets pose +$2 with the facing in b7.
walk_animate:
        ; b5:5277 LDA <<2,X ; pose without the facing
        ldy #2
        lda (rX),y
        ; b5:5279 ANDA #$7F
        and #$7F
        ; b5:527B CMPA #$7F ; $7F = invisible: leave it
        cmp #$7F
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:527D BEQ b5_loc_52D0
        bne *+5
        jmp b5_loc_52D0
        ; b5:527F LDA <$37,X
        ldy #55
        lda (rX),y
        ; b5:5282 LDY #walk_seq_tbl ; list of the sequences
        ldx #<(walk_seq_tbl)
        stx z:rY
        ldx #>(walk_seq_tbl)
        stx z:rY+1
        ; b5:5286 LSLA
        asl a
        ; b5:5287 LDY A,Y ; Y = sequence: count, then pairs of pose and time
        tay
        tax
        lda (rY),y
        sta z:rT
        iny
        lda (rY),y
        sta z:rY
        lda z:rT
        sta z:rY+1
        sax
        ; b5:528A DEC <$19,X ; picture is still on
        ldy #25
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; b5:528D BPL b5_loc_52D0 ; not used up
        bmi *+5
        jmp b5_loc_52D0
        ; b5:528F LDA <$18,X
        ldy #24
        lda (rX),y
        ; b5:5292 LDB <$31,X ; b3, b4 = climbing: always goes on
        tax
        ldy #49
        lda (rX),y
        sta z:rB
        sax
        ; b5:5295 ANDB #$18
        tax
        lda z:rB
        and #$18
        sta z:rB
        sax
        ; b5:5297 BNE b5_loc_529D
        bne b5_loc_529D
        ; b5:5299 LDB <<$0E,X ; on the floor only while it has a speed
        tax
        ldy #14
        lda (rX),y
        sta z:rB
        sax
        ; b5:529B BEQ b5_loc_529E ; stands: same picture again
        beq b5_loc_529E
b5_loc_529D:
        ; b5:529D INCA  ; next step
        inc a
b5_loc_529E:
        ; b5:529E CMPA ,Y ; past the last step: start again
        cmp (rY)
        ; b5:52A0 BCS b5_loc_52A3
        bcc b5_loc_52A3
        ; b5:52A2 CLRA  ; start again
        cla
b5_loc_52A3:
        ; b5:52A3 STA <$18,X ; +$18 = step
        ldy #24
        sta (rX),y
        ; b5:52A6 LSLA  ; pair = 1 + 2 * step
        asl a
        ; b5:52A7 INCA
        inc a
        ; b5:52A8 LDB A,Y ; pose
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; b5:52AA ORB <<3,X ; with the facing
        tax
        lda z:rB
        ldy #3
        ora (rX),y
        sta z:rB
        sax
        ; b5:52AC STB <<2,X
        tax
        lda z:rB
        ldy #2
        sta (rX),y
        sax
        ; b5:52AE LDB <$37,X ; sequences 0 and 1 have a second set of poses
        tax
        ldy #55
        lda (rX),y
        sta z:rB
        sax
        ; b5:52B1 CMPB #$02 ; sequences 0 and 1 have a second set of poses
        ldx z:rB
        cpx #$02
        rol a
        eor #1
        ror a
        ; b5:52B3 BCC b5_loc_52CA
        bcc b5_loc_52CA
        ; b5:52B5 LDB <$21,X ; item code in the hand
        tax
        ldy #33
        lda (rX),y
        sta z:rB
        sax
        ; b5:52B8 CMPB #$03 ; 3 barrel
        ldx z:rB
        cpx #$03
        ; b5:52BA BEQ b5_loc_52C4
        beq b5_loc_52C4
        ; b5:52BC CMPB #$05 ; 5 crate
        ldx z:rB
        cpx #$05
        ; b5:52BE BEQ b5_loc_52C4
        beq b5_loc_52C4
        ; b5:52C0 CMPB #$06 ; 6 boulder
        ldx z:rB
        cpx #$06
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:52C2 BNE b5_loc_52CA
        bne b5_loc_52CA
b5_loc_52C4:
        ; b5:52C4 LDB <<2,X ; arms up with a heavy item: 4-7 become $4E-$51, 0-3 become $4A-$4D
        tax
        ldy #2
        lda (rX),y
        sta z:rB
        sax
        ; b5:52C6 ADDB #$4A ; poses with a carried item
        tax
        lda z:rB
        clc
        adc #$4A
        sta z:rB
        sax
        ; b5:52C8 STB <<2,X
        tax
        lda z:rB
        ldy #2
        sta (rX),y
        sax
b5_loc_52CA:
        ; b5:52CA INCA  ; time of the picture
        inc a
        ; b5:52CB LDB A,Y
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; b5:52CD STB <$19,X ; in updates of the object
        tax
        lda z:rB
        ldy #25
        sta (rX),y
        sax
b5_loc_52D0:
        ; b5:52D0 RTS
        rts
