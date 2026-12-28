; CODE2: translated from the arcade code b1:512B - b1:6476

; Direction +$0D towards the target in x: $40 right, $C0 left. In: X enemy. All other registers kept.
heading_to_target_x:
        ; b1:512B PSHS Y,B,A
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        pha
        ; b1:512D LDA target_side ; b0 = target on the left
        lda a:target_side
        ; b1:5130 LDY #heading_x_tbl
        ldx #<(heading_x_tbl)
        stx z:rY
        ldx #>(heading_x_tbl)
        stx z:rY+1
        ; b1:5134 ANDA #$01 ; 0 = target on the right, 1 = left
        and #$01
        ; b1:5136 LDA A,Y
        tay
        lda (rY),y
        ; b1:5138 STA <<$0D,X
        ldy #13
        sta (rX),y
        tax
        ; b1:513A PULS A,B,Y,PC
        php
        ply
        sty z:rT
        pla
        plx
        stx z:rY+1
        plx
        stx z:rY
        ldy z:rT
        phy
        plp
        rts

; Turn the direction +$0D by 180 degrees.
heading_reverse:
        ; b1:513E LDA <<$0D,X
        ldy #13
        lda (rX),y
        ; b1:5140 EORA #$80
        eor #$80
        ; b1:5142 STA <<$0D,X
        ldy #13
        sta (rX),y
        ; b1:5144 RTS
        rts

; Direction +$0D up or down, whichever leads to the middle of the picture (more room there). In: X enemy.
heading_to_middle:
        ; b1:5145 LEAS <<-1,S
        phx
        ; b1:5147 CLR ,S ; $00 = up
        tsx
        stz a:$2101+0,x
        ; b1:5149 LDD <<6,X ; height on the screen = y + z - cam_y
        ldy #7
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b1:514B ADDD <<8,X ; y + z
        tax
        clc
        lda z:rB
        ldy #9
        adc (rX),y
        sta z:rB
        txa
        dey
        adc (rX),y
        ; b1:514D SUBD <cam_y
        tax
        sec
        lda z:rB
        sbc z:cam_y+1
        sta z:rB
        txa
        sbc z:cam_y
        ; b1:514F CMPD #$0080 ; more than 128 pixels up: down
        cmp #$00
        bne L265_
        ldx z:rB
        cpx #$80
L265_:
        ; b1:5153 BCS b1_loc_5159
        bcc b1_loc_5159
        ; b1:5155 LDA #$80
        lda #$80
        ; b1:5157 STA ,S
        tsx
        sta a:$2101+0,x
b1_loc_5159:
        ; b1:5159 LDA ,S
        tsx
        lda a:$2101+0,x
        ; b1:515B STA <<$0D,X
        ldy #13
        sta (rX),y
        ; b1:515D LEAS <<1,S
        plx
        ; b1:515F RTS
        rts

; Direction +$0D towards the target in depth: $00 up (+y), $80 down.
heading_to_target_y:
        ; b1:5160 LDA target_side
        lda a:target_side
        ; b1:5163 ANDA #$02 ; b1 = target at lower y
        and #$02
        ; b1:5165 LSRA  ; b1 to b0
        lsr a
        ; b1:5166 LDY #heading_y_tbl
        ldx #<(heading_y_tbl)
        stx z:rY
        ldx #>(heading_y_tbl)
        stx z:rY+1
        ; b1:516A LDA A,Y
        tay
        lda (rY),y
        ; b1:516C STA <<$0D,X
        ldy #13
        sta (rX),y
        ; b1:516E RTS
        rts

; Set X to the position corrected by the collision (move_new). In: X object. All registers kept.
obj_move_commit:
        ; b1:530A PSHS U,Y,X,DP,B,A
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ldx z:rB
        phx
        pha
        ; b1:530C LDY #move_new ; source for the common copy
        ldx #<(move_new)
        stx z:rY
        ldx #>(move_new)
        stx z:rY+1
b1_loc_5310:
        ; b1:5310 LDD ,Y++ ; also used by obj_move_undo
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        inc z:rY
        bne L295_
        inc z:rY+1
L295_:
        inc z:rY
        bne L296_
        inc z:rY+1
L296_:
        ; b1:5312 STD <<4,X
        ldy #4
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b1:5314 LDD ,Y++ ; y
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        inc z:rY
        bne L297_
        inc z:rY+1
L297_:
        inc z:rY
        bne L298_
        inc z:rY+1
L298_:
        ; b1:5316 STD <<6,X
        ldy #6
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b1:5318 LDD ,Y++ ; z
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        inc z:rY
        bne L299_
        inc z:rY+1
L299_:
        inc z:rY
        bne L300_
        inc z:rY+1
L300_:
        ; b1:531A STD <<8,X
        ldy #8
        sta (rX),y
        tax
        lda z:rB
        iny
        sta (rX),y
        sax
        tax
        bne L301_
        ldx z:rB
        beq L301_
        ldx #1
L301_:
        ; b1:531C PULS A,B,DP,X,Y,U,PC
        php
        ply
        sty z:rT
        pla
        plx
        stx z:rB
        plx
        stx z:rY+1
        plx
        stx z:rY
        ldy z:rT
        phy
        plp
        rts

; Put X back to the position before obj_move_collide (move_old). In: X object. All registers kept.
obj_move_undo:
        ; b1:531E PSHS U,Y,X,DP,B,A
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ldx z:rB
        phx
        pha
        ; b1:5320 LDY #move_old
        ldx #<(move_old)
        stx z:rY
        ldx #>(move_old)
        stx z:rY+1
        ; b1:5324 BRA b1_loc_5310
        jmp b1_loc_5310
look_ahead_skip:
        ; b1:5326 LEAS <<4,S ; exit of enemy_look_ahead: nothing done, carry clear
        php
        ply
        sty z:rT
        plx
        plx
        plx
        plx
        ldy z:rT
        phy
        plp
        ; b1:5328 ANDCC #$FE
        clc
        ; b1:532A PULS A,B,DP,X,Y,U,PC
        php
        ply
        sty z:rT
        pla
        plx
        stx z:rB
        plx
        stx z:rY+1
        plx
        stx z:rY
        plx
        stx z:rU+1
        plx
        stx z:rU
        ldy z:rT
        phy
        plp
        rts

; Before a step: look for a wall one step (16 pixels) ahead. Low enough: jump on it (state $11, carry set). Too high: AI mode $0E, turn round.
; In: X enemy, target_*. Not with heavy items, dynamite or whip in the hand (codes 3-7) and not for the types 2, 4-7 and $0A.
enemy_look_ahead:
        ; b1:532C PSHS U,Y,X,DP,B,A
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ldx z:rB
        phx
        pha
        ; b1:532E LEAS <<-4,S
        phx
        phx
        phx
        phx
        ; b1:5330 LDA <$21,X
        ldy #33
        lda (rX),y
        ; b1:5333 CMPA #$03 ; item codes 3, 5 and 6: no look-ahead
        cmp #$03
        ; b1:5335 BEQ look_ahead_skip ; heavy items are carried over the head: cannot jump
        beq look_ahead_skip
        ; b1:5337 CMPA #$05
        cmp #$05
        ; b1:5339 BEQ look_ahead_skip
        beq look_ahead_skip
        ; b1:533B CMPA #$06
        cmp #$06
        ; b1:533D BEQ look_ahead_skip
        beq look_ahead_skip
        ; b1:533F LDA <<1,X ; type to index 0-$0A
        ldy #1
        lda (rX),y
        ; b1:5341 LDU #probe_type_skip
        ldx #<(probe_type_skip)
        stx z:rU
        ldx #>(probe_type_skip)
        stx z:rU+1
        ; b1:5344 CMPA #$22
        cmp #$22
        ; b1:5346 BCS b1_loc_534A
        bcc b1_loc_534A
        ; b1:5348 SUBA #$17 ; types $22 and up follow after type $0A
        sec
        sbc #$17
b1_loc_534A:
        ; b1:534A SUBA #$02
        sec
        sbc #$02
        ; b1:534C LDA A,U
        tay
        lda (rU),y
        ; b1:534E BNE look_ahead_skip ; not 0 = this type does not look ahead
        bne look_ahead_skip
        ; b1:5350 LDA <$21,X ; item code 4, and 7 and up: no look-ahead either
        ldy #33
        lda (rX),y
        ; b1:5353 CMPA #$03
        cmp #$03
        ; b1:5355 BCS b1_loc_535B
        bcc b1_loc_535B
        ; b1:5357 CMPA #$05
        cmp #$05
        ; b1:5359 BNE look_ahead_skip
        bne look_ahead_skip
b1_loc_535B:
        ; b1:535B LDA <$53,X ; not while a grace time runs
        ldy #83
        lda (rX),y
        ; b1:535E BEQ b1_loc_5365
        beq b1_loc_5365
        ; b1:5360 DEC <$53,X ; one call less
        ldy #83
        lda (rX),y
        dec a
        sta (rX),y
        ; b1:5363 BRA look_ahead_skip
        jmp look_ahead_skip
b1_loc_5365:
        ; b1:5365 LDY target_obj ; Y = target
        ldx a:target_obj+1
        stx z:rY
        ldx a:target_obj
        stx z:rY+1
        ; b1:5369 LDU #col_old_x
        ldx #<(col_old_x)
        stx z:rU
        ldx #>(col_old_x)
        stx z:rU+1
        ; b1:536C CLRA  ; A = 0: short step
        cla
        ; b1:536D JSR col_probe_ahead ; x and y one step ahead into the query
        jsr col_probe_ahead
        ; b1:5370 LDD <<8,X
        ldy #9
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b1:5372 CMPD <<8,Y ; same height: only when the target is further than the probed step
        ldy #8
        cmp (rY),y
        bne L302_
        tax
        lda z:rB
        iny
        cmp (rY),y
        sax
L302_:
        ; b1:5375 BNE b1_loc_5389
        bne b1_loc_5389
        ; b1:5377 LDD <<6,U ; step in x
        ldy #7
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; b1:5379 SUBD ,U
        tax
        sec
        lda z:rB
        ldy #1
        sbc (rU),y
        sta z:rB
        txa
        dey
        sbc (rU),y
        tax
        ; b1:537B BPL b1_loc_5384
        bpl b1_loc_5384
        ; b1:537D STD <<1,S ; absolute value
        tsx
        sta a:$2101+1,x
        ldy z:rB
        say
        sta a:$2101+2,x
        say
        ; b1:537F LDD #$0000
        stz z:rB
        lda #$00
        ; b1:5382 SUBD <<1,S
        tsx
        tay
        sec
        lda z:rB
        sbc a:$2101+2,x
        sta z:rB
        tya
        sbc a:$2101+1,x
b1_loc_5384:
        ; b1:5384 CMPB target_dx ; target is nearer than the wall could be
        ldx z:rB
        cpx a:target_dx
        ; b1:5387 BCC look_ahead_skip
        bcc *+5
        jmp look_ahead_skip
b1_loc_5389:
        ; b1:5389 LDA <$15,X
        ldy #21
        lda (rX),y
        ; b1:538C ANDA #$40 ; in the air
        and #$40
        ; b1:538E BNE look_ahead_none
        beq *+5
        jmp look_ahead_none
        ; b1:5390 LDD <<6,X ; only the x of the probe is used, y stays
        ldy #7
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b1:5392 STD <<2,U
        ldy #2
        sta (rU),y
        tax
        lda z:rB
        iny
        sta (rU),y
        sax
        ; b1:5394 STD <<8,U
        ldy #8
        sta (rU),y
        lda z:rB
        iny
        sta (rU),y
        ; b1:5396 LDD <<8,X ; same height
        ldy #9
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b1:5398 STD <<4,U
        ldy #4
        sta (rU),y
        tax
        lda z:rB
        iny
        sta (rU),y
        sax
        ; b1:539A STD <<$0A,U
        ldy #10
        sta (rU),y
        lda z:rB
        iny
        sta (rU),y
        ; b1:539C LDA <<$0D,X
        ldy #13
        lda (rX),y
        ; b1:539E ANDA #$80 ; direction to the left mirrors the probe points
        and #$80
        ; b1:53A0 STA <<$0C,U
        ldy #12
        sta (rU),y
        ; b1:53A2 JSR far_load_hitbox ; probe points of the pose, then the map
        jsr far_s_load_hitbox
        ; b1:53A5 JSR far_col_map_check
        jsr far_s_far_col_map_check
        ; b1:53A8 LDA col_blocked
        lda a:col_blocked
        ; b1:53AB ANDA #$05 ; b0 or b2 = blocked in x
        and #$05
        ; b1:53AD BEQ look_ahead_none ; way is free
        bne *+5
        jmp look_ahead_none
        ; b1:53AF CLRA  ; once more, 48 pixels higher
        cla
        ; b1:53B0 JSR col_probe_ahead
        jsr col_probe_ahead
        ; b1:53B3 LDD <<8,X
        ldy #9
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b1:53B5 STD <<4,U
        ldy #4
        sta (rU),y
        tax
        lda z:rB
        iny
        sta (rU),y
        sax
        ; b1:53B7 ADDD #$0030 ; same probe $30 higher
        tax
        clc
        lda z:rB
        adc #$30
        sta z:rB
        txa
        adc #$00
        ; b1:53BA STD <<$0A,U
        ldy #10
        sta (rU),y
        lda z:rB
        iny
        sta (rU),y
        ; b1:53BC LDA <<3,X ; here the facing mirrors the points
        ldy #3
        lda (rX),y
        ; b1:53BE ANDA #$80
        and #$80
        ; b1:53C0 STA <<$0C,U
        ldy #12
        sta (rU),y
        ; b1:53C2 JSR far_load_hitbox
        jsr far_s_load_hitbox
        ; b1:53C5 JSR far_col_map_check
        jsr far_s_far_col_map_check
        ; b1:53C8 LDA col_blocked ; blocked there as well: too high
        lda a:col_blocked
        ; b1:53CB ANDA #$05
        and #$05
        ; b1:53CD BNE b1_loc_53E4
        bne b1_loc_53E4
        ; b1:53CF LDD <<6,X
        ldy #7
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b1:53D1 CMPD <<6,Y ; free above and target not further up: jump
        ldy #6
        cmp (rY),y
        bne L303_
        tax
        lda z:rB
        iny
        cmp (rY),y
        sax
L303_:
        ; b1:53D4 BCS look_ahead_none
        bcc look_ahead_none
        ; b1:53D6 LDA #$11 ; state $11
        lda #$11
        ; b1:53D8 STA <$1B,X
        ldy #27
        sta (rX),y
        ; b1:53DB LDA #$00 ; kind 0
        lda #$00
        ; b1:53DD STA <$4E,X
        ldy #78
        sta (rX),y
        tax
        ; b1:53E0 ORCC #$01 ; carry set = jump started
        sec
        ; b1:53E2 BRA look_ahead_exit
        bra look_ahead_exit
b1_loc_53E4:
        ; b1:53E4 LDA target_side ; too high: detour only when walking towards the target
        lda a:target_side
        ; b1:53E7 ANDA #$01
        and #$01
        ; b1:53E9 BEQ b1_loc_53F1 ; target on the right
        beq b1_loc_53F1
        ; b1:53EB TST <<$0D,X ; target on the left: b7 of the direction set = walks left
        ldy #13
        lda (rX),y
        ; b1:53ED BPL look_ahead_none
        bpl look_ahead_none
        ; b1:53EF BRA b1_loc_53F5
        bra b1_loc_53F5
b1_loc_53F1:
        ; b1:53F1 TST <<$0D,X ; target on the right: b7 clear = walks right
        ldy #13
        lda (rX),y
        ; b1:53F3 BMI look_ahead_none
        bmi look_ahead_none
b1_loc_53F5:
        ; b1:53F5 LDA <$1B,X
        ldy #27
        lda (rX),y
        ; b1:53F8 ANDA #$3F
        and #$3F
        ; b1:53FA CMPA #$12 ; state $12 climbs
        cmp #$12
        ; b1:53FC BEQ look_ahead_none
        beq look_ahead_none
        ; b1:53FE LDA #$0E ; mode $0E, stored at b1:5400
        lda #$0E
        ; b1:5400 STA <$38,X ; AI mode $0E: turn round
        ldy #56
        sta (rX),y
        tax
look_ahead_none:
        ; b1:5403 ANDCC #$FE ; carry clear = nothing was decided
        clc
look_ahead_exit:
        ; b1:5405 LEAS <<4,S
        php
        ply
        sty z:rT
        plx
        plx
        plx
        plx
        ldy z:rT
        phy
        plp
        ; b1:5407 PULS A,B,DP,X,Y,U,PC
        php
        ply
        sty z:rT
        pla
        plx
        stx z:rB
        plx
        stx z:rY+1
        plx
        stx z:rY
        plx
        stx z:rU+1
        plx
        stx z:rU
        ldy z:rT
        phy
        plp
        rts

; Build a collision query one step ahead of X. In: X object, U = col_old_x, A = 0 short step, else long step.
; The direction +$0D is reduced to 8 sectors; only x, y are written, the caller fills in z and the facing.
col_probe_ahead:
        ; b1:5409 PSHS Y,A
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        pha
        ; b1:540B LDD <<4,X ; query: old x
        ldy #5
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b1:540D STD ,U
        sta (rU)
        lda z:rB
        ldy #1
        sta (rU),y
        ; b1:540F LDY #probe_step_short ; normal case: 16 pixels in x, nothing in y
        ldx #<(probe_step_short)
        stx z:rY
        ldx #>(probe_step_short)
        stx z:rY+1
        ; b1:5413 TST ,S ; A at entry: which table
        tsx
        lda a:$2101+0,x
        ; b1:5415 BEQ b1_loc_541B
        beq b1_loc_541B
        ; b1:5417 LDY #probe_step_long ; long step; not reached, both callers clear A
        ldx #<(probe_step_long)
        stx z:rY
        ldx #>(probe_step_long)
        stx z:rY+1
b1_loc_541B:
        ; b1:541B LDA <<$0D,X ; direction / $20 = sector 0-7
        ldy #13
        lda (rX),y
        ; b1:541D LSRA
        lsr a
        ; b1:541E LSRA
        lsr a
        ; b1:541F LSRA
        lsr a
        ; b1:5420 ANDA #$1C ; * 4 = offset of a dx,dy pair
        and #$1C
        ; b1:5422 LEAY A,Y
        clx
        tay
        bpl L304_
        dex
L304_:
        clc
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        ; b1:5424 LDD ,Y++ ; new x = x + dx
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        inc z:rY
        bne L305_
        inc z:rY+1
L305_:
        inc z:rY
        bne L306_
        inc z:rY+1
L306_:
        ; b1:5426 ADDD <<4,X
        tax
        clc
        lda z:rB
        ldy #5
        adc (rX),y
        sta z:rB
        txa
        dey
        adc (rX),y
        ; b1:5428 CMPA #$FF ; negative x becomes 0
        cmp #$FF
        ; b1:542A BNE b1_loc_542F
        bne b1_loc_542F
        ; b1:542C LDD #$0000 ; not reached in play: x would have to be below 16, the maps start at $20
        stz z:rB
        lda #$00
b1_loc_542F:
        ; b1:542F STD <<6,U ; query: new x
        ldy #6
        sta (rU),y
        lda z:rB
        iny
        sta (rU),y
        ; b1:5431 LDD <<6,X ; old y
        ldy #7
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b1:5433 STD <<2,U
        ldy #2
        sta (rU),y
        tax
        lda z:rB
        iny
        sta (rU),y
        sax
        ; b1:5435 ADDD ,Y++ ; new y = y + dy
        tax
        clc
        lda z:rB
        ldy #1
        adc (rY),y
        sta z:rB
        txa
        dey
        adc (rY),y
        inc z:rY
        bne L307_
        inc z:rY+1
L307_:
        inc z:rY
        bne L308_
        inc z:rY+1
L308_:
        ; b1:5437 STD <<8,U
        ldy #8
        sta (rU),y
        lda z:rB
        iny
        sta (rU),y
        ; b1:5439 PULS A,Y,PC
        pla
        plx
        stx z:rY+1
        plx
        stx z:rY
        rts

; After a step of an enemy: decide whether the corrected position is taken. In: X enemy, U-independent; collision result of obj_move_collide.
; Floor below: take it. No floor (an edge): jump down (state $11) when the target is lower, else step back and walk the other way (AI mode $0E).
enemy_wall_react:
        ; b1:5486 PSHS U,Y,X,DP,B,A
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ldx z:rB
        phx
        pha
        ; b1:5488 LDU target_obj
        ldx a:target_obj+1
        stx z:rU
        ldx a:target_obj
        stx z:rU+1
        ; b1:548B LDA col_floor ; any of the four probes on a normal floor (b7-b4)
        lda a:col_floor
        ; b1:548E ANDA #$F0
        and #$F0
        ; b1:5490 BNE wall_accept ; yes: position accepted
        beq *+5
        jmp wall_accept
        ; b1:5492 LDA col_floor2 ; or on a floor of the kinds 8-$0C (stairs, conveyor belt, crate)
        lda a:col_floor2
        ; b1:5495 ANDA #$F0
        and #$F0
        ; b1:5497 BNE wall_accept
        beq *+5
        jmp wall_accept
        ; b1:5499 LDA <$21,X ; item code in the hand: 3, 5 and 6 are the heavy items carried with both hands (kinds 0, 4, 3), no jump with them
        ldy #33
        lda (rX),y
        ; b1:549C CMPA #$03
        cmp #$03
        ; b1:549E BEQ wall_turn_round
        beq wall_turn_round
        ; b1:54A0 CMPA #$05
        cmp #$05
        ; b1:54A2 BEQ wall_turn_round
        beq wall_turn_round
        ; b1:54A4 CMPA #$06
        cmp #$06
        ; b1:54A6 BEQ wall_turn_round
        beq wall_turn_round
        ; b1:54A8 LDA <<1,X ; type - 2 = index
        ldy #1
        lda (rX),y
        ; b1:54AA CMPA #$22
        cmp #$22
        ; b1:54AC BCS b1_loc_54B0
        bcc b1_loc_54B0
        ; b1:54AE SUBA #$17 ; types $22 and up share the tables of types $B and up
        sec
        sbc #$17
b1_loc_54B0:
        ; b1:54B0 SUBA #$02
        sec
        sbc #$02
        ; b1:54B2 LDY #wall_react_type_tbl
        ldx #<(wall_react_type_tbl)
        stx z:rY
        ldx #>(wall_react_type_tbl)
        stx z:rY+1
        ; b1:54B6 LDA A,Y ; not 0: this type never jumps down
        tay
        lda (rY),y
        ; b1:54B8 BNE wall_turn_round
        bne wall_turn_round
        ; b1:54BA LDD <<8,U ; height of the target
        ldy #9
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; b1:54BC CMPD <<8,X ; target at the same height or higher: turn round
        ldy #8
        cmp (rX),y
        bne L309_
        tax
        lda z:rB
        iny
        cmp (rX),y
        sax
L309_:
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b1:54BF BEQ wall_turn_round
        beq wall_turn_round
        ; b1:54C1 BCC wall_turn_round
        bcc wall_turn_round
        ; b1:54C3 LDA <$15,U ; target in the air: its height means nothing yet, turn round
        ldy #21
        lda (rU),y
        ; b1:54C6 BITA #$40
        bit #$40
        ; b1:54C8 BNE wall_turn_round
        bne wall_turn_round
        ; b1:54CA LDA #$11 ; state $11 = leap, kind +$4E = 1: down from a ledge
        lda #$11
        ; b1:54CC STA <$1B,X
        ldy #27
        sta (rX),y
        ; b1:54CF LDA #$01
        lda #$01
        ; b1:54D1 STA <$4E,X
        ldy #78
        sta (rX),y
        ; b1:54D4 BRA wall_accept
        bra wall_accept
wall_turn_round:
        ; b1:54D6 LDA <$38,X ; stay on this level
        ldy #56
        lda (rX),y
        ; b1:54D9 ANDA #$0F
        and #$0F
        ; b1:54DB CMPA #$0E ; mode $0E (detour) runs already: only step back
        cmp #$0E
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b1:54DD BEQ wall_step_back
        beq wall_step_back
        ; b1:54DF LDA #$0E ; start the detour, walking in the opposite direction
        lda #$0E
        ; b1:54E1 STA <$38,X
        ldy #56
        sta (rX),y
        ; b1:54E4 LDA <<$0D,X
        ldy #13
        lda (rX),y
        ; b1:54E6 ADDA #$80 ; opposite direction
        clc
        adc #$80
        ; b1:54E8 STA <<$0D,X
        ldy #13
        sta (rX),y
wall_step_back:
        ; b1:54EA JSR obj_move_undo ; restore the position from before the move
        jsr obj_move_undo
        ; b1:54ED BRA b1_loc_54F2
        bra b1_loc_54F2
wall_accept:
        ; b1:54EF JSR obj_move_commit
        jsr obj_move_commit
b1_loc_54F2:
        ; b1:54F2 PULS A,B,DP,X,Y,U,PC
        pla
        plx
        stx z:rB
        plx
        stx z:rY+1
        plx
        stx z:rY
        plx
        stx z:rU+1
        plx
        stx z:rU
        rts

; State $19: entrance of the last boss (type 2, spawn record b0:6548). He waits at x $1B8C, z $160, $60 above the floor, and is moved in steps to the gate at x $1AD4.
; Seven steps in intro_step (b7 = step initialised), one call in two passes. Ends in state 0. In: X enemy.
state19_boss_entry:
        ; b1:54FF LDA <$1B,X ; b7 clear: state is new
        ldy #27
        lda (rX),y
        ; b1:5502 BMI b1_loc_550A
        bmi b1_loc_550A
        ; b1:5504 JSR far_state_begin
        jsr far_s_state_begin
        ; b1:5507 CLR intro_step ; first call: start with step 0
        stz a:intro_step
b1_loc_550A:
        ; b1:550A LDA intro_step ; number of the step
        lda a:intro_step
        ; b1:550D ANDA #$0F
        and #$0F
        ; b1:550F LSLA
        asl a
        ; b1:5510 LDY #intro_step_tbl
        ldx #<(intro_step_tbl)
        stx z:rY
        ldx #>(intro_step_tbl)
        stx z:rY+1
        ; b1:5514 JMP [A,Y] ; every step ends with RTS to the enemy loop
        tax
        jmp (T_b1_5514,x)

; Step 0: alternate two poses with random timing until three enemies have come out of b1:6376.
intro_wait:
        ; b1:5525 LDY #intro_wait_poses
        ldx #<(intro_wait_poses)
        stx z:rY
        ldx #>(intro_wait_poses)
        stx z:rY+1
        ; b1:5529 LDA intro_step ; b7 = initialised
        lda a:intro_step
        ; b1:552C BMI b1_loc_553D
        bmi b1_loc_553D
        ; b1:552E ORA #$80
        ora #$80
        ; b1:5530 STA intro_step ; first call: pose index 0, 16 calls
        sta a:intro_step
        ; b1:5533 CLR <$18,X
        ldy #24
        cla
        sta (rX),y
        ; b1:5536 LDA #$10
        lda #$10
        ; b1:5538 STA <$19,X
        ldy #25
        sta (rX),y
        ; b1:553B LDA ,Y
        lda (rY)
b1_loc_553D:
        ; b1:553D DEC <$19,X ; this pose goes on
        ldy #25
        lda (rX),y
        dec a
        sta (rX),y
        ; b1:5540 BNE b1_loc_5564
        bne b1_loc_5564
        ; b1:5542 INC <$18,X ; other pose: index 0 or 1
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; b1:5545 LDA <$18,X
        ldy #24
        lda (rX),y
        ; b1:5548 CMPA #$02
        cmp #$02
        rol a
        eor #1
        ror a
        ; b1:554A BCS b1_loc_5550
        bcs b1_loc_5550
        ; b1:554C CLR <$18,X
        ldy #24
        cla
        sta (rX),y
        ; b1:554F CLRA
        cla
        clc
b1_loc_5550:
        ; b1:5550 LDA A,Y
        tay
        lda (rY),y
        ; b1:5552 ORA <<3,X ; b7 of the pose = facing
        ldy #3
        ora (rX),y
        ; b1:5554 STA <<2,X
        ldy #2
        sta (rX),y
        ; b1:5556 JSR far_random
        jsr far_random
        ; b1:5559 ANDA #$07 ; random pause from intro_wait_times
        and #$07
        ; b1:555B LDY #intro_wait_times
        ldx #<(intro_wait_times)
        stx z:rY
        ldx #>(intro_wait_times)
        stx z:rY+1
        ; b1:555F LDA A,Y
        tay
        lda (rY),y
        ; b1:5561 STA <$19,X ; calls until the next change
        ldy #25
        sta (rX),y
b1_loc_5564:
        ; b1:5564 LDA final_spawn_n ; three guards sent down by final_spawn
        lda a:final_spawn_n
        ; b1:5567 CMPA #$03
        cmp #$03
        ; b1:5569 BCS b1_loc_5570 ; not yet: go on waiting
        bcc b1_loc_5570
        ; b1:556B LDA #$01 ; next step
        lda #$01
        ; b1:556D STA intro_step
        sta a:intro_step
        tax
b1_loc_5570:
        ; b1:5570 RTS
        php
        say
        pla
        eor #1
        pha
        say
        plp
        rts

; Step 1: poses $19 and $1A, 8 calls each. The item that showed the boss until now (boss_stand_in_spawn b5:5C69) is freed.
intro_get_up:
        ; b1:557B LDA intro_step
        lda a:intro_step
        ; b1:557E BMI b1_loc_5597
        bmi b1_loc_5597
        ; b1:5580 ORA #$80 ; first call
        ora #$80
        ; b1:5582 STA intro_step
        sta a:intro_step
        ; b1:5585 CLR <$18,X
        ldy #24
        cla
        sta (rX),y
        ; b1:5588 LDA #$19 ; pose $19 for 8 calls
        lda #$19
        ; b1:558A STA <<2,X
        ldy #2
        sta (rX),y
        ; b1:558C LDA #$08
        lda #$08
        ; b1:558E STA <$19,X
        ldy #25
        sta (rX),y
        ; b1:5591 LDY intro_prop ; item record of the stand-in: not active any more
        ldx a:intro_prop+1
        stx z:rY
        ldx a:intro_prop
        stx z:rY+1
        ; b1:5595 CLR ,Y
        tax
        cla
        sta (rY)
        clc
        sax
b1_loc_5597:
        ; b1:5597 DEC <$19,X ; count the calls of this pose
        ldy #25
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; b1:559A BNE b1_loc_55AF
        bne b1_loc_55AF
        ; b1:559C INC <$18,X ; second pose, after that the step is over
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; b1:559F LDA <$18,X
        ldy #24
        lda (rX),y
        ; b1:55A2 CMPA #$02
        cmp #$02
        rol a
        eor #1
        ror a
        ; b1:55A4 BCC b1_loc_55B0
        bcc b1_loc_55B0
        ; b1:55A6 LDA #$1A ; pose $1A for 8 calls
        lda #$1A
        ; b1:55A8 STA <<2,X
        ldy #2
        sta (rX),y
        ; b1:55AA LDA #$08
        lda #$08
        ; b1:55AC STA <$19,X
        ldy #25
        sta (rX),y
        tax
b1_loc_55AF:
        ; b1:55AF RTS
        rts
b1_loc_55B0:
        ; b1:55B0 LDA #$02 ; step 2
        lda #$02
        ; b1:55B2 STA intro_step
        sta a:intro_step
        tax
        ; b1:55B5 RTS
        rts

; Step 2: walk to the right until x reaches $1BC0, 2 pixels per call.
intro_walk_right:
        ; b1:55B6 LDA intro_step
        lda a:intro_step
        ; b1:55B9 BMI b1_loc_55E3
        bmi b1_loc_55E3
        ; b1:55BB ORA #$80 ; first call
        ora #$80
        ; b1:55BD STA intro_step
        sta a:intro_step
        ; b1:55C0 CLR <$18,X
        ldy #24
        cla
        sta (rX),y
        ; b1:55C3 LDA #$00 ; +$37 = 0: normal walking pictures
        lda #$00
        ; b1:55C5 STA <$37,X
        ldy #55
        sta (rX),y
        ; b1:55C8 STA <<3,X ; facing right
        ldy #3
        sta (rX),y
        ; b1:55CA LDA #$00
        lda #$00
        ; b1:55CC ORA <<3,X
        ldy #3
        ora (rX),y
        ; b1:55CE STA <<2,X ; pose 0 = first walking picture
        ldy #2
        sta (rX),y
        ; b1:55D0 LDA #$01
        lda #$01
        ; b1:55D2 STA <$19,X
        ldy #25
        sta (rX),y
        ; b1:55D5 LDA #$40 ; direction $40 = +x
        lda #$40
        ; b1:55D7 STA <<$0D,X
        ldy #13
        sta (rX),y
        ; b1:55D9 LDA #$10 ; speed $10 = 2 pixels per call
        lda #$10
        ; b1:55DB STA <<$0E,X
        ldy #14
        sta (rX),y
        ; b1:55DD LDY intro_prop ; freed a second time, no effect
        ldx a:intro_prop+1
        stx z:rY
        ldx a:intro_prop
        stx z:rY+1
        ; b1:55E1 CLR ,Y
        tax
        cla
        sta (rY)
        clc
        sax
b1_loc_55E3:
        ; b1:55E3 JSR far_object_move ; no collision test in this scene
        jsr far_object_move
        ; b1:55E6 LDD <<4,X ; $1BC0 = end of this walk
        ldy #5
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b1:55E8 CMPD #$1BC0
        cmp #$1B
        bne L310_
        ldx z:rB
        cpx #$C0
L310_:
        ; b1:55EC BCS b1_loc_55F3
        bcc b1_loc_55F3
        ; b1:55EE LDA #$03 ; step 3
        lda #$03
        ; b1:55F0 STA intro_step
        sta a:intro_step
b1_loc_55F3:
        ; b1:55F3 JSR far_walk_animate
        php
        say
        pla
        eor #1
        pha
        say
        plp
        jsr far_walk_animate
        ; b1:55F6 RTS
        rts

; Step 3: out of sight at x $1B4E, y $B0, z $100 for $30 calls = 96 passes.
intro_hidden_1:
        ; b1:55F7 LDA intro_step
        lda a:intro_step
        ; b1:55FA BMI b1_loc_562A
        bmi b1_loc_562A
        ; b1:55FC ORA #$80 ; first call: put at floor level, where step 4 starts
        ora #$80
        ; b1:55FE STA intro_step
        sta a:intro_step
        ; b1:5601 LDD #$1B4E
        ldx #$4E
        stx z:rB
        lda #$1B
        ; b1:5604 STD <<4,X
        ldy #4
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b1:5606 LDD #$00B0 ; y = $B0
        ldx #$B0
        stx z:rB
        lda #$00
        ; b1:5609 STD <<6,X
        ldy #6
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b1:560B LDD #$0100 ; z = $100, ground level
        stz z:rB
        lda #$01
        ; b1:560E STD <<8,X
        ldy #8
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b1:5610 LDA #$C0 ; direction $C0 = -x, used by step 4
        lda #$C0
        ; b1:5612 STA <<$0D,X
        ldy #13
        sta (rX),y
        ; b1:5614 LDA #$7F ; pose $7F is not drawn
        lda #$7F
        ; b1:5616 STA <<2,X
        ldy #2
        sta (rX),y
        ; b1:5618 LDA #$30
        lda #$30
        ; b1:561A STA <$19,X ; wait 48 calls
        ldy #25
        sta (rX),y
        ; b1:561D LDA #$00
        lda #$00
        ; b1:561F STA <$37,X
        ldy #55
        sta (rX),y
        ; b1:5622 CLR <<$0E,X ; speed 0
        ldy #14
        tax
        cla
        sta (rX),y
        sax
        ; b1:5624 LDY intro_prop ; item freed again, no effect
        ldx a:intro_prop+1
        stx z:rY
        ldx a:intro_prop
        stx z:rY+1
        ; b1:5628 CLR ,Y
        tax
        cla
        sta (rY)
        clc
        sax
b1_loc_562A:
        ; b1:562A DEC <$19,X ; count down
        ldy #25
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; b1:562D BNE b1_loc_5634
        bne b1_loc_5634
        ; b1:562F LDA #$04 ; step 4
        lda #$04
        ; b1:5631 STA intro_step
        sta a:intro_step
        tax
b1_loc_5634:
        ; b1:5634 RTS
        rts

; Step 4: poses $5A/$5B in turn, 16 calls each, to the left until x is below $1AFE.
intro_walk_left:
        ; b1:5635 LDY #intro_walk_poses
        ldx #<(intro_walk_poses)
        stx z:rY
        ldx #>(intro_walk_poses)
        stx z:rY+1
        ; b1:5639 LDA intro_step
        lda a:intro_step
        ; b1:563C BMI b1_loc_564C
        bmi b1_loc_564C
        ; b1:563E ORA #$80 ; first call
        ora #$80
        ; b1:5640 STA intro_step
        sta a:intro_step
        ; b1:5643 LDA #$10 ; speed $10 = 2 pixels per call
        lda #$10
        ; b1:5645 STA <<$0E,X
        ldy #14
        sta (rX),y
        ; b1:5647 LDA #$10 ; 16 calls per picture; direction $C0 was set in the step before
        lda #$10
        ; b1:5649 STA <$19,X
        ldy #25
        sta (rX),y
b1_loc_564C:
        ; b1:564C DEC <$19,X ; this picture goes on
        ldy #25
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; b1:564F BNE b1_loc_5668
        bne b1_loc_5668
        ; b1:5651 INC <$18,X ; the other picture
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; b1:5654 LDA <$18,X
        ldy #24
        lda (rX),y
        ; b1:5657 CMPA #$02
        cmp #$02
        rol a
        eor #1
        ror a
        ; b1:5659 BCS b1_loc_565F
        bcs b1_loc_565F
        ; b1:565B CLR <$18,X
        ldy #24
        cla
        sta (rX),y
        ; b1:565E CLRA
        cla
        clc
b1_loc_565F:
        ; b1:565F LDA A,Y
        tay
        lda (rY),y
        ; b1:5661 STA <<2,X ; pose without the facing bit
        ldy #2
        sta (rX),y
        ; b1:5663 LDA #$10
        lda #$10
        ; b1:5665 STA <$19,X
        ldy #25
        sta (rX),y
b1_loc_5668:
        ; b1:5668 JSR far_object_move ; move without collision
        jsr far_object_move
        ; b1:566B LDD <<4,X ; $1AFE = end of this walk
        ldy #5
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b1:566D CMPD #$1AFE
        cmp #$1A
        bne L311_
        ldx z:rB
        cpx #$FE
L311_:
        ; b1:5671 BCC b1_loc_5678
        bcs b1_loc_5678
        ; b1:5673 LDA #$05 ; step 5
        lda #$05
        ; b1:5675 STA intro_step
        sta a:intro_step
        tax
b1_loc_5678:
        ; b1:5678 RTS
        php
        say
        pla
        eor #1
        pha
        say
        plp
        rts

; Step 5: out of sight behind the gate at x $1AD4, y $A5, z $100 for $30 calls, then ask for the gate to open (b7 of gate_flags).
intro_hidden_2:
        ; b1:567B LDA intro_step
        lda a:intro_step
        ; b1:567E BMI b1_loc_56A8
        bmi b1_loc_56A8
        ; b1:5680 ORA #$80 ; first call
        ora #$80
        ; b1:5682 STA intro_step
        sta a:intro_step
        ; b1:5685 LDD #$1AD4
        ldx #$D4
        stx z:rB
        lda #$1A
        ; b1:5688 STD <<4,X
        ldy #4
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b1:568A LDD #$00A5 ; y = $A5, in the gate
        ldx #$A5
        stx z:rB
        lda #$00
        ; b1:568D STD <<6,X
        ldy #6
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b1:568F LDD #$0100 ; z = $100, ground level
        stz z:rB
        lda #$01
        ; b1:5692 STD <<8,X
        ldy #8
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b1:5694 LDA #$C0 ; direction $C0
        lda #$C0
        ; b1:5696 STA <<$0D,X
        ldy #13
        sta (rX),y
        ; b1:5698 LDA #$7F ; not drawn
        lda #$7F
        ; b1:569A STA <<2,X
        ldy #2
        sta (rX),y
        ; b1:569C LDA #$30
        lda #$30
        ; b1:569E STA <$19,X ; wait 48 calls
        ldy #25
        sta (rX),y
        ; b1:56A1 LDA #$00
        lda #$00
        ; b1:56A3 STA <$37,X
        ldy #55
        sta (rX),y
        ; b1:56A6 CLR <<$0E,X
        ldy #14
        tax
        cla
        sta (rX),y
        clc
        sax
b1_loc_56A8:
        ; b1:56A8 DEC <$19,X ; count down
        ldy #25
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; b1:56AB BNE b1_loc_56B7
        bne b1_loc_56B7
        ; b1:56AD LDA #$06 ; step 6
        lda #$06
        ; b1:56AF STA intro_step
        sta a:intro_step
        ; b1:56B2 LDA #$80 ; b7 = request to gate_run in bank 0, which sets b0 when the gate is open
        lda #$80
        ; b1:56B4 STA gate_flags ; bank 0 answers in b0 of the same byte
        sta a:gate_flags
        tax
b1_loc_56B7:
        ; b1:56B7 RTS
        rts

; Step 6: wait until the gate is open (b0 of gate_flags), then stand there (pose 7), ask for the gate to close and go to state 0. All in one call.
intro_finish:
        ; b1:56B8 LDA gate_flags ; b0 = gate is open
        lda a:gate_flags
        ; b1:56BB BITA #$01
        tax
        and #$01
        sax
        ; b1:56BD BEQ b1_loc_56F4 ; still moving: wait
        beq b1_loc_56F4
        ; b1:56BF LDA intro_step
        lda a:intro_step
        ; b1:56C2 BMI b1_loc_56DA
        bmi b1_loc_56DA
        ; b1:56C4 ORA #$80
        ora #$80
        ; b1:56C6 STA intro_step
        sta a:intro_step
        ; b1:56C9 LDA #$08 ; speed 8 for the one step below
        lda #$08
        ; b1:56CB STA <<$0E,X
        ldy #14
        sta (rX),y
        ; b1:56CD LDA #$01
        lda #$01
        ; b1:56CF STA <$19,X
        ldy #25
        sta (rX),y
        ; b1:56D2 CLR <$18,X
        ldy #24
        tax
        cla
        sta (rX),y
        sax
        ; b1:56D5 CLR <<3,X ; facing right, normal walking pictures
        ldy #3
        tax
        cla
        sta (rX),y
        sax
        ; b1:56D7 CLR <$37,X
        ldy #55
        tax
        cla
        sta (rX),y
        clc
        sax
b1_loc_56DA:
        ; b1:56DA JSR far_walk_animate ; one step to the left (direction $C0), 1 pixel
        jsr far_walk_animate
        ; b1:56DD JSR far_object_move
        jsr far_object_move
        ; b1:56E0 LDA #$07 ; pose 7 = standing
        lda #$07
        ; b1:56E2 STA <<2,X
        ldy #2
        sta (rX),y
        ; b1:56E4 LDA gate_flags ; b7 again: the gate closes behind him
        lda a:gate_flags
        ; b1:56E7 ORA #$80
        ora #$80
        ; b1:56E9 STA gate_flags
        sta a:gate_flags
        ; b1:56EC LDA #$00
        lda #$00
        ; b1:56EE STA <$1B,X ; state 0: normal behaviour from now on
        ldy #27
        sta (rX),y
        ; b1:56F1 CLR intro_step ; free for a new game
        stz a:intro_step
        ldx #0
        clc
b1_loc_56F4:
        ; b1:56F4 RTS
        rts

; Only player 1.
measure_p1:
        ; b1:572D LDY #player1
        ldx #<(player1)
        stx z:rY
        ldx #>(player1)
        stx z:rY+1
        ; b1:5731 JSR enemy_measure_player
        jsr enemy_measure_player
        ; b1:5734 JSR far_rank_add_p1 ; list of player 1
        jsr far_rank_add_p1
        ; b1:5737 RTS
        rts

; Both players: measure both, the bank 5 routine enters the enemy in the list of the closer one.
measure_both:
        ; b1:5743 LDY #player1
        ldx #<(player1)
        stx z:rY
        ldx #>(player1)
        stx z:rY+1
        ; b1:5747 JSR enemy_measure_player
        jsr enemy_measure_player
        ; b1:574A LDY #player2
        ldx #<(player2)
        stx z:rY
        ldx #>(player2)
        stx z:rY+1
        ; b1:574E JSR enemy_measure_player
        jsr enemy_measure_player
        ; b1:5751 JSR far_rank_add_nearer
        jsr far_rank_add_nearer
        ; b1:5754 RTS
        rts

; Distances are taken 16 pixels further on in x for somebody who lies on the ground (state 5): the feet are at x, the body lies in front.
enemy_measure_player:
        ; b1:5755 LEAS <<-$0F,S
        tay
        tsx
        txa
        sec
        sbc #15
        tax
        txs
        tya
        ; b1:5757 LDD <<4,Y ; S+0 = x of the player, S+2 = x of the enemy, both are changed for a moment
        ldy #5
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        ; b1:5759 STD ,S
        tsx
        sta a:$2101+0,x
        ldy z:rB
        say
        sta a:$2101+1,x
        say
        ; b1:575B LDD <<4,X
        ldy #5
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b1:575D STD <<2,S
        tsx
        sta a:$2101+2,x
        ldy z:rB
        say
        sta a:$2101+3,x
        say
        ; b1:575F LDA <$1B,Y ; an object in state 5 is measured 16 pixels further along its facing
        ldy #27
        lda (rY),y
        ; b1:5762 ANDA #$7F
        and #$7F
        ; b1:5764 CMPA #$05
        cmp #$05
        ; b1:5766 BNE b1_loc_5776
        bne b1_loc_5776
        ; b1:5768 LDD #$0010 ; +16 when looking right, -16 when looking left
        ldx #$10
        stx z:rB
        lda #$00
        ; b1:576B TST <<3,Y
        ldy #3
        tax
        lda (rY),y
        sax
        ; b1:576D BPL b1_loc_5772
        bpl b1_loc_5772
        ; b1:576F LDD #$FFF0
        ldx #$F0
        stx z:rB
        lda #$FF
b1_loc_5772:
        ; b1:5772 ADDD <<4,Y
        tax
        clc
        lda z:rB
        ldy #5
        adc (rY),y
        sta z:rB
        txa
        dey
        adc (rY),y
        ; b1:5774 STD <<4,Y ; player x moved for the measurement
        ldy #4
        sta (rY),y
        lda z:rB
        iny
        sta (rY),y
b1_loc_5776:
        ; b1:5776 LDA <$1B,X ; the same for the enemy; the mask $0F also takes state $15 for state 5 (bug, no enemy uses $15)
        ldy #27
        lda (rX),y
        ; b1:5779 ANDA #$0F
        and #$0F
        ; b1:577B CMPA #$05
        cmp #$05
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b1:577D BNE b1_loc_578D
        bne b1_loc_578D
        ; b1:577F LDD #$0010
        ldx #$10
        stx z:rB
        lda #$00
        ; b1:5782 TST <<3,X
        ldy #3
        tax
        lda (rX),y
        sax
        ; b1:5784 BPL b1_loc_5789
        bpl b1_loc_5789
        ; b1:5786 LDD #$FFF0
        ldx #$F0
        stx z:rB
        lda #$FF
b1_loc_5789:
        ; b1:5789 ADDD <<4,X
        tax
        clc
        lda z:rB
        ldy #5
        adc (rX),y
        sta z:rB
        txa
        dey
        adc (rX),y
        ; b1:578B STD <<4,X ; enemy x moved
        ldy #4
        sta (rX),y
        tax
        lda z:rB
        iny
        sta (rX),y
        sax
b1_loc_578D:
        ; b1:578D STY <tmp0 ; the player is the second object for the distance
        ldx z:rY
        stx z:tmp0+1
        ldx z:rY+1
        stx z:tmp0
        ; b1:5790 JSR far_object_delta_xy ; object_delta_xy: tmp0 side bits, tmp1 |dx|, tmp3 |dy|
        jsr far_object_delta_xy
        ; b1:5793 CMPY #$03A2 ; Y tells which player was measured
        ldx z:rY+1
        cpx #$03
        bne L313_
        ldx z:rY
        cpx #$A2
L313_:
        ; b1:5797 BNE b1_loc_57C3
        bne b1_loc_57C3
        ; b1:5799 LDA <$13,X ; player 1: side bits into b1-b0 of +$13
        ldy #19
        lda (rX),y
        ; b1:579C ANDA #$FC
        and #$FC
        ; b1:579E ORA <tmp0
        ora z:tmp0
        ; b1:57A0 STA <$13,X
        ldy #19
        sta (rX),y
        ; b1:57A3 LDD <tmp1 ; |dx| as a word
        ldx z:tmp1+1
        stx z:rB
        lda z:tmp1
        ; b1:57A5 TST <tmp1
        ldx z:tmp1
        ; b1:57A7 BEQ b1_loc_57AD ; high byte 0: fits into a byte
        beq b1_loc_57AD
        ; b1:57A9 LDA #$FF ; limited to $FF
        lda #$FF
        ; b1:57AB STA <tmp2
        sta z:tmp2
b1_loc_57AD:
        ; b1:57AD LDA <tmp2
        lda z:tmp2
        ; b1:57AF STA <$3A,X ; +$3A = |dx| to player 1
        ldy #58
        sta (rX),y
        ; b1:57B2 LDD <tmp3 ; the same for |dy|
        ldx z:tmp3+1
        stx z:rB
        lda z:tmp3
        ; b1:57B4 TST <tmp3
        ldx z:tmp3
        ; b1:57B6 BEQ b1_loc_57BC
        beq b1_loc_57BC
        ; b1:57B8 LDA #$FF ; not reached: the walkable depth is less than 256
        lda #$FF
        ; b1:57BA STA <tmp4
        sta z:tmp4
b1_loc_57BC:
        ; b1:57BC LDA <tmp4
        lda z:tmp4
        ; b1:57BE STA <$3B,X ; +$3B = |dy| to player 1
        ldy #59
        sta (rX),y
        ; b1:57C1 BRA b1_loc_57EB
        bra b1_loc_57EB
b1_loc_57C3:
        ; b1:57C3 LDA <$14,X ; player 2: side bits into b1-b0 of +$14
        ldy #20
        lda (rX),y
        ; b1:57C6 ANDA #$FC
        and #$FC
        ; b1:57C8 ORA <tmp0
        ora z:tmp0
        ; b1:57CA STA <$14,X
        ldy #20
        sta (rX),y
        ; b1:57CD LDD <tmp1 ; |dx|
        ldx z:tmp1+1
        stx z:rB
        lda z:tmp1
        ; b1:57CF TST <tmp1
        ldx z:tmp1
        ; b1:57D1 BEQ b1_loc_57D7
        beq b1_loc_57D7
        ; b1:57D3 LDA #$FF ; limited to $FF
        lda #$FF
        ; b1:57D5 STA <tmp2
        sta z:tmp2
b1_loc_57D7:
        ; b1:57D7 LDA <tmp2
        lda z:tmp2
        ; b1:57D9 STA <$3C,X ; +$3C = |dx| to player 2
        ldy #60
        sta (rX),y
        ; b1:57DC LDD <tmp3 ; |dy|
        ldx z:tmp3+1
        stx z:rB
        lda z:tmp3
        ; b1:57DE TST <tmp3
        ldx z:tmp3
        ; b1:57E0 BEQ b1_loc_57E6
        beq b1_loc_57E6
        ; b1:57E2 LDA #$FF
        lda #$FF
        ; b1:57E4 STA <tmp4
        sta z:tmp4
b1_loc_57E6:
        ; b1:57E6 LDA <tmp4
        lda z:tmp4
        ; b1:57E8 STA <$3D,X ; +$3D = |dy| to player 2
        ldy #61
        sta (rX),y
b1_loc_57EB:
        ; b1:57EB LDD ,S ; undo the 16 pixel shifts
        tsx
        ldy a:$2101+1,x
        sty z:rB
        lda a:$2101+0,x
        ; b1:57ED STD <<4,Y
        ldy #4
        sta (rY),y
        lda z:rB
        iny
        sta (rY),y
        ; b1:57EF LDD <<2,S
        tsx
        ldy a:$2101+3,x
        sty z:rB
        lda a:$2101+2,x
        ; b1:57F1 STD <<4,X ; x of the enemy
        ldy #4
        sta (rX),y
        tax
        lda z:rB
        iny
        sta (rX),y
        sax
        ; b1:57F3 LEAS <<$0F,S
        php
        ply
        sty z:rT
        tay
        tsx
        txa
        clc
        adc #15
        tax
        txs
        tya
        ldy z:rT
        phy
        plp
        ; b1:57F5 RTS
        rol a
        eor #1
        ror a
        rts

; Runs every 32 frames after the sort (b5:6F7F).
enemies_rank:
        ; b1:57F6 PSHS U,Y,X,DP,B,A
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
        ; b1:57F8 LDD #$0000
        stz z:rB
        lda #$00
        ; b1:57FB STA p1_near_count ; +$3F of a player = number of near enemies; written only here, never read
        sta a:p1_near_count
        ; b1:57FE STA p2_near_count
        sta a:p2_near_count
        ; b1:5801 STA player1+$3E ; +$3E of a player, never read either
        sta a:player1+$3E
        ; b1:5804 STA player2+$3E
        sta a:player2+$3E
        ; b1:5807 STD p1_nearest_enemy ; no nearest enemy yet
        sta a:p1_nearest_enemy
        ldx z:rB
        stx a:p1_nearest_enemy+1
        ; b1:580A STD p2_nearest_enemy
        sta a:p2_nearest_enemy
        ldx z:rB
        stx a:p2_nearest_enemy+1
        ; b1:580D LDA <player_mask
        lda z:player_mask
        ; b1:580F ANDA #$03 ; which players are in the game
        and #$03
        ; b1:5811 LSLA
        asl a
        ; b1:5812 LDY #rank_mask_tbl
        ldx #<(rank_mask_tbl)
        stx z:rY
        ldx #>(rank_mask_tbl)
        stx z:rY+1
        ; b1:5816 JSR [A,Y]
        tax
        jsr JT_b1_5816
        ; b1:5818 PULS A,B,DP,X,Y,U,PC
        php
        ply
        sty z:rT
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
        ldy z:rT
        phy
        plp
        rts

; No player in the game.
rank_none:
        ; b1:5822 RTS  ; not reached: the game loop ends when nobody plays
        rts

; All enemies go for player 1: near list first, then the far list; the rank counts on in tmp0.
rank_p1:
        ; b1:5823 CLR <tmp0 ; rank 0 for the nearest one
        stz z:tmp0
        clc
        ; b1:5825 LDA <near_p1_n ; enemies closer than $40
        lda z:near_p1_n
        ; b1:5827 BEQ b1_loc_583B
        beq b1_loc_583B
        ; b1:5829 STA p1_near_count
        sta a:p1_near_count
        ; b1:582C LDY #$0082 ; points at the enemy index of the first pair
        ldx #$82
        stx z:rY
        stz z:rY+1
        ; b1:5830 CLR <tmp1 ; entries done
        stz z:tmp1
        clc
b1_loc_5832:
        ; b1:5832 JSR far_rank_assign_p1 ; enemy at Y gets rank tmp0; Y goes on by 2
        jsr far_rank_assign_p1
        ; b1:5835 LDA <tmp1
        lda z:tmp1
        ; b1:5837 CMPA <near_p1_n
        cmp z:near_p1_n
        rol a
        eor #1
        ror a
        ; b1:5839 BCS b1_loc_5832
        bcs b1_loc_5832
b1_loc_583B:
        ; b1:583B LDA <far_p1_n ; then those further away; tmp0 goes on counting
        lda z:far_p1_n
        ; b1:583D BEQ b1_loc_584E
        beq b1_loc_584E
        ; b1:583F LDY #$0095 ; enemy number of the first far pair
        ldx #$95
        stx z:rY
        stz z:rY+1
        ; b1:5843 CLR <tmp1
        stz z:tmp1
        clc
b1_loc_5845:
        ; b1:5845 JSR far_rank_assign_p1 ; as above
        jsr far_rank_assign_p1
        ; b1:5848 LDA <tmp1
        lda z:tmp1
        ; b1:584A CMPA <far_p1_n
        cmp z:far_p1_n
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b1:584C BCS b1_loc_5845
        bcs b1_loc_5845
b1_loc_584E:
        ; b1:584E RTS
        rts

; Same for player 2.
rank_p2:
        ; b1:584F CLR <tmp0 ; rare, see b1:5738; also when player 1 is out for a moment (b1:587E)
        stz z:tmp0
        clc
        ; b1:5851 LDA <near_p2_n ; near list of player 2
        lda z:near_p2_n
        ; b1:5853 BEQ b1_loc_5867
        beq b1_loc_5867
        ; b1:5855 STA p2_near_count
        sta a:p2_near_count
        ; b1:5858 LDY #$00A8 ; enemy number of its first pair
        ldx #$A8
        stx z:rY
        stz z:rY+1
        ; b1:585C CLR <tmp1
        stz z:tmp1
        clc
b1_loc_585E:
        ; b1:585E JSR far_rank_assign_p2 ; give the next rank
        jsr far_rank_assign_p2
        ; b1:5861 LDA <tmp1
        lda z:tmp1
        ; b1:5863 CMPA <near_p2_n
        cmp z:near_p2_n
        rol a
        eor #1
        ror a
        ; b1:5865 BCS b1_loc_585E
        bcs b1_loc_585E
b1_loc_5867:
        ; b1:5867 LDA <far_p2_n ; far list of player 2
        lda z:far_p2_n
        ; b1:5869 BEQ b1_loc_587A
        beq b1_loc_587A
        ; b1:586B LDY #$00BB ; enemy number of its first pair
        ldx #$BB
        stx z:rY
        stz z:rY+1
        ; b1:586F CLR <tmp1
        stz z:tmp1
        clc
b1_loc_5871:
        ; b1:5871 JSR far_rank_assign_p2 ; give the next rank
        jsr far_rank_assign_p2
        ; b1:5874 LDA <tmp1
        lda z:tmp1
        ; b1:5876 CMPA <far_p2_n
        cmp z:far_p2_n
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b1:5878 BCS b1_loc_5871
        bcs b1_loc_5871
b1_loc_587A:
        ; b1:587A RTS
        rts

; Two players: merge the lists alternately, then rank entry by entry for player 1 and player 2 in turn.
rank_both:
        ; b1:587B LDA player1
        lda a:player1
        ; b1:587E LBPL rank_p2 ; player 1 not active: only player 2
        bpl rank_p2
        ; b1:5882 LDA player2
        lda a:player2
        ; b1:5885 LBPL rank_p1 ; player 2 not active: only player 1
        bmi *+5
        jmp rank_p1
        ; b1:5889 PSHS U,Y,X,DP,B,A
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; b1:588B CLR <tmp2 ; tmp2 / tmp3 = length of the merged near / far list
        stz z:tmp2
        ; b1:588D CLR <tmp3
        stz z:tmp3
        ; b1:588F CLR <tmp4 ; tmp4 = player who takes the first entry
        stz z:tmp4
        ; b1:5891 LDA <near_p1_n ; near list of player 1
        lda z:near_p1_n
        ; b1:5893 BNE b1_loc_589B
        bne b1_loc_589B
        ; b1:5895 LDA <near_p2_n ; both near lists empty: far lists only
        lda z:near_p2_n
        ; b1:5897 BEQ b1_loc_58DB
        bne *+5
        jmp b1_loc_58DB
        ; b1:5899 INC <tmp4 ; near list of player 1 empty: start with player 2
        inc z:tmp4
b1_loc_589B:
        ; b1:589B LDA <near_p1_n ; entries left to copy: tmp0 from X, tmp1 from Y
        lda z:near_p1_n
        ; b1:589D STA <tmp0
        sta z:tmp0
        ; b1:589F LDA <near_p2_n
        lda z:near_p2_n
        ; b1:58A1 STA <tmp1
        sta z:tmp1
        ; b1:58A3 LDU #near_merged ; U = write position
        ldx #<(near_merged)
        stx z:rU
        ldx #>(near_merged)
        stx z:rU+1
        ; b1:58A6 LDX #$0081 ; X = near list of player 1
        ldx #$81
        stx z:rX
        stz z:rX+1
        ; b1:58A9 LDY #$00A7 ; Y = near list of player 2
        ldx #$A7
        stx z:rY
        stz z:rY+1
        ; b1:58AD TST <tmp4
        ldx z:tmp4
        ; b1:58AF BEQ b1_loc_58BD
        beq b1_loc_58BD
        ; b1:58B1 TFR X,D ; player 2 first: exchange list pointers and counts
        ldx z:rX
        stx z:rB
        lda z:rX+1
        ; b1:58B3 TFR Y,X
        ldx z:rY
        stx z:rX
        ldx z:rY+1
        stx z:rX+1
        ; b1:58B5 TFR D,Y
        ldx z:rB
        stx z:rY
        sta z:rY+1
        ; b1:58B7 LDD <tmp0 ; and the two counts
        ldx z:tmp0+1
        stx z:rB
        lda z:tmp0
        ; b1:58B9 STA <tmp1
        sta z:tmp1
        ; b1:58BB STB <tmp0
        ldx z:rB
        stx z:tmp0
b1_loc_58BD:
        ; b1:58BD TST <tmp0 ; take one from the first list
        ldx z:tmp0
        ; b1:58BF BEQ b1_loc_58C9
        beq b1_loc_58C9
        ; b1:58C1 LDD ,X++ ; distance and number together
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        inc z:rX
        bne L314_
        inc z:rX+1
L314_:
        inc z:rX
        bne L315_
        inc z:rX+1
L315_:
        ; b1:58C3 STD ,U++
        sta (rU)
        lda z:rB
        ldy #1
        sta (rU),y
        inc z:rU
        bne L316_
        inc z:rU+1
L316_:
        inc z:rU
        bne L317_
        inc z:rU+1
L317_:
        ; b1:58C5 INC <tmp2
        inc z:tmp2
        ; b1:58C7 DEC <tmp0
        dec z:tmp0
b1_loc_58C9:
        ; b1:58C9 TST <tmp1 ; take one from the second list
        ldx z:tmp1
        ; b1:58CB BEQ b1_loc_58D5
        beq b1_loc_58D5
        ; b1:58CD LDD ,Y++
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        inc z:rY
        bne L318_
        inc z:rY+1
L318_:
        inc z:rY
        bne L319_
        inc z:rY+1
L319_:
        ; b1:58CF STD ,U++
        sta (rU)
        lda z:rB
        ldy #1
        sta (rU),y
        inc z:rU
        bne L320_
        inc z:rU+1
L320_:
        inc z:rU
        bne L321_
        inc z:rU+1
L321_:
        ; b1:58D1 INC <tmp2
        inc z:tmp2
        ; b1:58D3 DEC <tmp1
        dec z:tmp1
b1_loc_58D5:
        ; b1:58D5 LDA <tmp0 ; until both are empty
        lda z:tmp0
        ; b1:58D7 ORA <tmp1
        ora z:tmp1
        ; b1:58D9 BNE b1_loc_58BD
        bne b1_loc_58BD
b1_loc_58DB:
        ; b1:58DB LDU #far_merged ; far lists the same way, but always starting with player 1, whoever is next in tmp4 (see b1:5930)
        ldx #<(far_merged)
        stx z:rU
        ldx #>(far_merged)
        stx z:rU+1
        ; b1:58DE LDX #$0094
        ldx #$94
        stx z:rX
        stz z:rX+1
        ; b1:58E1 LDY #$00BA ; Y = far list of player 2
        ldx #$BA
        stx z:rY
        stz z:rY+1
        ; b1:58E5 LDA <far_p1_n ; both counts
        lda z:far_p1_n
        ; b1:58E7 LDB <far_p2_n
        ldx z:far_p2_n
        stx z:rB
        ; b1:58E9 STD <tmp0
        sta z:tmp0
        ldx z:rB
        stx z:tmp0+1
b1_loc_58EB:
        ; b1:58EB TST <tmp0
        ldx z:tmp0
        ; b1:58ED BEQ b1_loc_58F7
        beq b1_loc_58F7
        ; b1:58EF LDD ,X++ ; one of player 1
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        inc z:rX
        bne L322_
        inc z:rX+1
L322_:
        inc z:rX
        bne L323_
        inc z:rX+1
L323_:
        ; b1:58F1 STD ,U++
        sta (rU)
        lda z:rB
        ldy #1
        sta (rU),y
        inc z:rU
        bne L324_
        inc z:rU+1
L324_:
        inc z:rU
        bne L325_
        inc z:rU+1
L325_:
        ; b1:58F3 INC <tmp3
        inc z:tmp3
        ; b1:58F5 DEC <tmp0
        dec z:tmp0
b1_loc_58F7:
        ; b1:58F7 TST <tmp1
        ldx z:tmp1
        ; b1:58F9 BEQ b1_loc_5903
        beq b1_loc_5903
        ; b1:58FB LDD ,Y++ ; one of player 2
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        inc z:rY
        bne L326_
        inc z:rY+1
L326_:
        inc z:rY
        bne L327_
        inc z:rY+1
L327_:
        ; b1:58FD STD ,U++
        sta (rU)
        lda z:rB
        ldy #1
        sta (rU),y
        inc z:rU
        bne L328_
        inc z:rU+1
L328_:
        inc z:rU
        bne L329_
        inc z:rU+1
L329_:
        ; b1:58FF INC <tmp3
        inc z:tmp3
        ; b1:5901 DEC <tmp1
        dec z:tmp1
b1_loc_5903:
        ; b1:5903 LDA <tmp0 ; until both are empty
        lda z:tmp0
        ; b1:5905 ORA <tmp1
        ora z:tmp1
        ; b1:5907 BNE b1_loc_58EB
        bne b1_loc_58EB
        ; b1:5909 CLR <tmp0 ; next rank for player 1
        stz z:tmp0
        ; b1:590B CLR <tmp1 ; next rank for player 2
        stz z:tmp1
        ; b1:590D LDA <tmp2 ; no near enemies
        lda z:tmp2
        ; b1:590F BEQ b1_loc_5926
        beq b1_loc_5926
        ; b1:5911 LDY #near_merged_no ; enemy number in the first pair
        ldx #<(near_merged_no)
        stx z:rY
        ldx #>(near_merged_no)
        stx z:rY+1
        ; b1:5915 CLR <tmp5
        stz z:tmp5
        clc
b1_loc_5917:
        ; b1:5917 JSR far_rank_assign_both ; this enemy goes for player tmp4 and gets his next rank
        jsr far_rank_assign_both
        ; b1:591A LDA <tmp4
        lda z:tmp4
        ; b1:591C EORA #$01 ; alternate, also when one list was longer than the other
        eor #$01
        ; b1:591E STA <tmp4
        sta z:tmp4
        ; b1:5920 LDA <tmp5 ; until all near ones are done
        lda z:tmp5
        ; b1:5922 CMPA <tmp2
        cmp z:tmp2
        rol a
        eor #1
        ror a
        ; b1:5924 BCS b1_loc_5917
        bcs b1_loc_5917
b1_loc_5926:
        ; b1:5926 LDY #far_merged_no ; now the far ones; tmp4 goes on from the near list
        ldx #<(far_merged_no)
        stx z:rY
        ldx #>(far_merged_no)
        stx z:rY+1
        ; b1:592A CLR <tmp5 ; entries done
        stz z:tmp5
        clc
        ; b1:592C LDA <tmp3
        lda z:tmp3
        ; b1:592E BEQ b1_loc_593F
        beq b1_loc_593F
b1_loc_5930:
        ; b1:5930 JSR far_rank_assign_both ; the turn goes on from the near list: after an odd number of near entries the first far enemy, nearest to player 1, goes for player 2
        jsr far_rank_assign_both
        ; b1:5933 LDA <tmp4 ; the other player is next
        lda z:tmp4
        ; b1:5935 EORA #$01
        eor #$01
        ; b1:5937 STA <tmp4
        sta z:tmp4
        ; b1:5939 LDA <tmp5 ; until all far ones are done
        lda z:tmp5
        ; b1:593B CMPA <tmp3
        cmp z:tmp3
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b1:593D BCS b1_loc_5930
        bcs b1_loc_5930
b1_loc_593F:
        ; b1:593F PULS A,B,DP,X,Y,U,PC
        php
        ply
        sty z:rT
        plx
        stx z:rU+1
        plx
        stx z:rU
        ldy z:rT
        phy
        plp
        rts

; ptr_0e = enemies + $55 * index at $0F.
enemy_record_ptr:
        ; b1:5941 PSHS Y,X,B,A
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ldx z:rB
        phx
        ; b1:5943 LDX #enemies
        ldx #<(enemies)
        stx z:rX
        ldx #>(enemies)
        stx z:rX+1
        ; b1:5946 LDA <tmp15
        lda z:tmp15
        ; b1:5948 LDB #$55
        ldx #$55
        stx z:rB
        ; b1:594A MUL
        jsr mul8
        ; b1:594B LEAX D,X ; record = base + $55 * number
        tax
        clc
        lda z:rB
        adc z:rX
        sta z:rX
        txa
        adc z:rX+1
        sta z:rX+1
        ; b1:594D STX <ptr_0e
        ldx z:rX
        stx z:ptr_0e+1
        ldx z:rX+1
        stx z:ptr_0e
        ; b1:594F PULS A,B,X,Y,PC
        plx
        stx z:rB
        plx
        stx z:rX+1
        plx
        stx z:rX
        rts

; AI mode 0: react to a target who holds somebody, is held or lies on the ground. In: X enemy. Carry set = AI mode +$38 changed.
ai_check_player_hold:
        ; b1:5951 PSHS Y,X,DP,B,A
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        pha
        ; b1:5953 LDY target_obj
        ldx a:target_obj+1
        stx z:rY
        ldx a:target_obj
        stx z:rY+1
        ; b1:5957 LDA <$1B,Y ; state of the target
        ldy #27
        lda (rY),y
        ; b1:595A ANDA #$7F
        and #$7F
        ; b1:595C CMPA #$0A ; state $0A: held from behind, his front is open. Mode 6 (walk round him) only when he does not face this enemy
        cmp #$0A
        ; b1:595E BNE b1_loc_5969
        bne b1_loc_5969
        ; b1:5960 JSR target_faces_enemy
        jsr target_faces_enemy
        ; b1:5963 BEQ b1_loc_5996 ; he looks here: go on and hit him
        beq b1_loc_5996
        ; b1:5965 LDA #$06
        lda #$06
        ; b1:5967 BNE b1_loc_598F
        bne b1_loc_598F
b1_loc_5969:
        ; b1:5969 CMPA #$09 ; states 6, 8, 9: he holds somebody and looks at him
        cmp #$09
        ; b1:596B BEQ b1_loc_5975
        beq b1_loc_5975
        ; b1:596D CMPA #$06
        cmp #$06
        ; b1:596F BEQ b1_loc_5975
        beq b1_loc_5975
        ; b1:5971 CMPA #$08
        cmp #$08
        ; b1:5973 BNE b1_loc_597E
        bne b1_loc_597E
b1_loc_5975:
        ; b1:5975 JSR target_faces_enemy ; mode 6 only when he faces this enemy: get behind him
        jsr target_faces_enemy
        ; b1:5978 BNE b1_loc_5996
        bne b1_loc_5996
b1_loc_597A:
        ; b1:597A LDA #$06 ; mode 6 = circle round
        lda #$06
        ; b1:597C BRA b1_loc_598F
        bra b1_loc_598F
b1_loc_597E:
        ; b1:597E CMPA #$0C ; state $0C: held from the front, not visible himself
        cmp #$0C
        ; b1:5980 BEQ b1_loc_597A
        beq b1_loc_597A
        ; b1:5982 CMPA #$05 ; state 5: he lies on the ground
        cmp #$05
        ; b1:5984 BNE b1_loc_5996
        bne b1_loc_5996
        ; b1:5986 LDA target_dx
        lda a:target_dx
        ; b1:5989 CMPA #$2C
        cmp #$2C
        ; b1:598B BCC b1_loc_5996 ; $2C pixels or more: far enough
        bcs b1_loc_5996
        ; b1:598D LDA #$0B ; mode $0B: back off, so that he can get up
        lda #$0B
b1_loc_598F:
        ; b1:598F STA <$38,X ; new AI mode, b7 clear = starts from the beginning
        ldy #56
        sta (rX),y
        tax
        ; b1:5992 ORCC #$01
        sec
        ; b1:5994 PULS A,B,DP,X,Y,PC
        php
        ply
        sty z:rT
        pla
        plx
        stx z:rY+1
        plx
        stx z:rY
        ldy z:rT
        phy
        plp
        rts
b1_loc_5996:
        ; b1:5996 ANDCC #$FE ; nothing changed
        clc
        ; b1:5998 PULS A,B,DP,X,Y,PC
        php
        ply
        sty z:rT
        pla
        plx
        stx z:rY+1
        plx
        stx z:rY
        ldy z:rT
        phy
        plp
        rts

; AI mode 6, only while the target is held or holds somebody: end the walk round him when the enemy stands on the useful side.
; Carry set = +$38 changed to 0 (attack), 1 (get behind him) or 2 (get in front of him).
ai_hold_followup:
        ; b1:599A PSHS Y,X,DP,B,A
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        pha
        ; b1:599C LDY target_obj
        ldx a:target_obj+1
        stx z:rY
        ldx a:target_obj
        stx z:rY+1
        ; b1:59A0 LDA <$1B,Y ; state of the target
        ldy #27
        lda (rY),y
        ; b1:59A3 ANDA #$3F
        and #$3F
        ; b1:59A5 CMPA #$0A ; held from behind: his front is the place to hit
        cmp #$0A
        ; b1:59A7 BNE b1_loc_59B7
        bne b1_loc_59B7
        ; b1:59A9 JSR target_faces_enemy
        jsr target_faces_enemy
        ; b1:59AC BEQ b1_loc_59DF ; he looks here already: attack
        beq b1_loc_59DF
        ; b1:59AE JSR rank2_same_side ; circling makes sense only while the enemy of rank 2 is on another side
        jsr rank2_same_side
        ; b1:59B1 BNE b1_loc_59E7 ; not on the side of the third enemy: keep circling
        bne b1_loc_59E7
        ; b1:59B3 LDA #$02 ; mode 2: get in front
        lda #$02
        ; b1:59B5 BNE b1_loc_59E0 ; always taken
        bne b1_loc_59E0
b1_loc_59B7:
        ; b1:59B7 CMPA #$09 ; states 6, 8, 9 = he holds somebody: his back is the place to hit
        cmp #$09
        ; b1:59B9 BEQ b1_loc_59C3
        beq b1_loc_59C3
        ; b1:59BB CMPA #$06
        cmp #$06
        ; b1:59BD BEQ b1_loc_59C3
        beq b1_loc_59C3
        ; b1:59BF CMPA #$08
        cmp #$08
        ; b1:59C1 BNE b1_loc_59D1
        bne b1_loc_59D1
b1_loc_59C3:
        ; b1:59C3 JSR target_faces_enemy ; looks away: attack
        jsr target_faces_enemy
        ; b1:59C6 BNE b1_loc_59DF
        bne b1_loc_59DF
        ; b1:59C8 JSR rank2_same_side ; he holds somebody and looks here
        jsr rank2_same_side
        ; b1:59CB BNE b1_loc_59E7
        bne b1_loc_59E7
        ; b1:59CD LDA #$01 ; mode 1: get behind him
        lda #$01
        ; b1:59CF BNE b1_loc_59E0 ; always taken
        bne b1_loc_59E0
b1_loc_59D1:
        ; b1:59D1 LDA target_dy ; target neither of these states: mode 0 once it is closer than 4 in y and $24 in x
        lda a:target_dy
        ; b1:59D4 CMPA #$04 ; rows more than 3 apart: keep circling
        cmp #$04
        ; b1:59D6 BCC b1_loc_59E7
        bcs b1_loc_59E7
        ; b1:59D8 LDA target_dx
        lda a:target_dx
        ; b1:59DB CMPA #$24 ; $24 pixels or more in x: keep circling
        cmp #$24
        ; b1:59DD BCC b1_loc_59E7
        bcs b1_loc_59E7
b1_loc_59DF:
        ; b1:59DF CLRA  ; mode 0: attack
        cla
b1_loc_59E0:
        ; b1:59E0 STA <$38,X ; new AI mode
        ldy #56
        sta (rX),y
        tax
        ; b1:59E3 ORCC #$01
        sec
        ; b1:59E5 PULS A,B,DP,X,Y,PC
        php
        ply
        sty z:rT
        pla
        plx
        stx z:rY+1
        plx
        stx z:rY
        ldy z:rT
        phy
        plp
        rts
b1_loc_59E7:
        ; b1:59E7 ANDCC #$FE ; mode 6 goes on
        clc
        ; b1:59E9 PULS A,B,DP,X,Y,PC
        php
        ply
        sty z:rT
        pla
        plx
        stx z:rY+1
        plx
        stx z:rY
        ldy z:rT
        phy
        plp
        rts

; AI mode 7 (keep a distance), meant for the enemy of rank 2: join in (mode 0, carry set) while the target holds the rank 0 enemy from the front
; and rank 1 stands on the other side. Never works: +$39 has b7 set whenever a state routine runs ($BAC8), so the compare with 2 fails (bug).
ai_rank2_attack:
        ; b1:59EB PSHS Y,X,B,A
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        pha
        ; b1:59ED LDA <$39,X
        ldy #57
        lda (rX),y
        ; b1:59F0 CMPA #$02 ; A is $82 for rank 2 here ($BAC8 sets b7), so this never holds; b1:43D9 masks b7 first
        cmp #$02
        ; b1:59F2 BNE b1_loc_5A32
        bne b1_loc_5A32
        ; b1:59F4 LDY target_obj ; not reached, see above
        ldx a:target_obj+1
        stx z:rY
        ldx a:target_obj
        stx z:rY+1
        ; b1:59F8 LDA <$54,Y ; index of the rank 0 enemy
        ldy #84
        lda (rY),y
        ; b1:59FB STA <tmp15
        sta z:tmp15
        ; b1:59FD JSR enemy_record_ptr ; ptr_0e = record of the rank 0 enemy
        jsr enemy_record_ptr
        ; b1:5A00 LDY <ptr_0e
        ldx z:ptr_0e+1
        stx z:rY
        ldx z:ptr_0e
        stx z:rY+1
        ; b1:5A03 LDA <$1B,Y ; only if he is held (state $0C)
        ldy #27
        lda (rY),y
        ; b1:5A06 ANDA #$3F
        and #$3F
        ; b1:5A08 CMPA #$0C
        cmp #$0C
        ; b1:5A0A BNE b1_loc_5A32
        bne b1_loc_5A32
        ; b1:5A0C JSR rank1_same_side ; rank 1 on this side already: stay back
        jsr rank1_same_side
        ; b1:5A0F BEQ b1_loc_5A32
        beq b1_loc_5A32
        ; b1:5A11 LDY target_obj
        ldx a:target_obj+1
        stx z:rY
        ldx a:target_obj
        stx z:rY+1
        ; b1:5A15 LDA <$1B,Y ; state of the target
        ldy #27
        lda (rY),y
        ; b1:5A18 ANDA #$3F
        and #$3F
        ; b1:5A1A CMPA #$0A ; held from behind: he must look at this enemy
        cmp #$0A
        ; b1:5A1C BNE b1_loc_5A25
        bne b1_loc_5A25
        ; b1:5A1E JSR target_faces_enemy
        jsr target_faces_enemy
        ; b1:5A21 BEQ b1_loc_5A2A
        beq b1_loc_5A2A
        ; b1:5A23 BNE b1_loc_5A32
        bne b1_loc_5A32
b1_loc_5A25:
        ; b1:5A25 JSR target_faces_enemy ; any other state: he must look away
        jsr target_faces_enemy
        ; b1:5A28 BEQ b1_loc_5A32
        beq b1_loc_5A32
b1_loc_5A2A:
        ; b1:5A2A CLRA  ; mode 0: approach and attack
        cla
        ; b1:5A2B STA <$38,X
        ldy #56
        sta (rX),y
        tax
        ; b1:5A2E ORCC #$01
        sec
        ; b1:5A30 PULS A,B,X,Y,PC
        php
        ply
        sty z:rT
        pla
        plx
        stx z:rY+1
        plx
        stx z:rY
        ldy z:rT
        phy
        plp
        rts
b1_loc_5A32:
        ; b1:5A32 ANDCC #$FE ; no change
        clc
        ; b1:5A34 PULS A,B,X,Y,PC
        php
        ply
        sty z:rT
        pla
        plx
        stx z:rY+1
        plx
        stx z:rY
        ldy z:rT
        phy
        plp
        rts

; Step back from a target that attacks. In: X enemy. Carry set = move away now. b5 of +$38 = retreat in progress.
; Not a matter of chance as intended: see b1:5A84.
ai_evade_attack:
        ; b1:5A36 PSHS U,Y,X,DP,B,A
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ldx z:rB
        phx
        pha
        ; b1:5A38 LDA <$38,X
        ldy #56
        lda (rX),y
        ; b1:5A3B ANDA #$20
        and #$20
        ; b1:5A3D BNE evade_reach_check ; retreating already: only check the distance
        beq *+5
        jmp evade_reach_check
        ; b1:5A3F LDY target_obj
        ldx a:target_obj+1
        stx z:rY
        ldx a:target_obj
        stx z:rY+1
        ; b1:5A43 LDA <$1B,Y ; state of the target
        ldy #27
        lda (rY),y
        ; b1:5A46 ANDA #$3F
        and #$3F
        ; b1:5A48 CMPA #$07 ; 7 = attack
        cmp #$07
        ; b1:5A4A LBNE evade_no
        beq *+5
        jmp evade_no
        ; b1:5A4E LDA <frame_count ; passes; an enemy moves in every second one
        lda z:frame_count
        ; b1:5A50 ANDA #$0E ; decide only in 2 of 16 frames
        and #$0E
        ; b1:5A52 LBNE evade_no
        beq *+5
        jmp evade_no
        ; b1:5A56 LDA <$1E,Y ; attack number of the target
        ldy #30
        lda (rY),y
        ; b1:5A59 ANDA #$7F
        and #$7F
        ; b1:5A5B CMPA #$09 ; attack 9 is tested apart, but both ways need a target that faces this enemy
        cmp #$09
        ; b1:5A5D BNE b1_loc_5A66
        bne b1_loc_5A66
        ; b1:5A5F JSR target_faces_enemy ; attack 9 = kicks an item
        jsr target_faces_enemy
        ; b1:5A62 BNE evade_no ; looks away: no danger
        beq *+5
        jmp evade_no
        ; b1:5A64 BEQ b1_loc_5A6B ; attack 9 and he looks here: same as the other attacks
        beq b1_loc_5A6B
b1_loc_5A66:
        ; b1:5A66 JSR target_faces_enemy
        jsr target_faces_enemy
        ; b1:5A69 BNE evade_no ; looks away: no danger
        beq *+5
        jmp evade_no
b1_loc_5A6B:
        ; b1:5A6B LDB <<1,X ; type - 2 = index, types $22 and up follow after $0C
        ldy #1
        lda (rX),y
        sta z:rB
        ; b1:5A6D CMPB #$22
        ldx z:rB
        cpx #$22
        ; b1:5A6F BCS b1_loc_5A73
        bcc b1_loc_5A73
        ; b1:5A71 SUBB #$17
        lda z:rB
        sec
        sbc #$17
        sta z:rB
b1_loc_5A73:
        ; b1:5A73 SUBB #$02
        lda z:rB
        sec
        sbc #$02
        sta z:rB
        ; b1:5A75 LDA #$07 ; highest level
        lda #$07
        ; b1:5A77 STA <tmp0
        sta z:tmp0
        ; b1:5A79 LDY #evade_chance_tbl
        ldx #<(evade_chance_tbl)
        stx z:rY
        ldx #>(evade_chance_tbl)
        stx z:rY+1
        ; b1:5A7D LDA B,Y ; level by type, 2 or 3
        ldy z:rB
        lda (rY),y
        ; b1:5A7F STA <tmp1
        sta z:tmp1
        ; b1:5A81 JSR far_chance_roll ; A = $FF with a chance of (3 or 4 + difficulty) / 8, else 0
        php
        say
        pla
        eor #1
        pha
        say
        plp
        jsr far_chance_roll
        ; b1:5A84 BEQ evade_no ; meant: 0 = no reaction. But Z comes from the bank register write in bank5_pop, never 0: always retreats (bug)
        beq evade_no
evade_reach_check:
        ; b1:5A86 LDY target_obj
        ldx a:target_obj+1
        stx z:rY
        ldx a:target_obj
        stx z:rY+1
        ; b1:5A8A LDA <$1E,Y ; attack of the target selects the two distances
        ldy #30
        lda (rY),y
        ; b1:5A8D ANDA #$7F
        and #$7F
        ; b1:5A8F LSLA  ; 2 bytes per attack
        asl a
        ; b1:5A90 LDY #attack_reach_tbl
        ldx #<(attack_reach_tbl)
        stx z:rY
        ldx #>(attack_reach_tbl)
        stx z:rY+1
        ; b1:5A94 LEAY A,Y
        clx
        tay
        bpl L330_
        dex
L330_:
        clc
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        ; b1:5A96 LDA ,Y+
        lda (rY)
        inc z:rY
        bne L331_
        inc z:rY+1
L331_:
        tax
        ; b1:5A98 BMI evade_end ; $FF: attacks $14-$17, only from inside a hold: ignored
        bmi evade_end
        ; b1:5A9A CMPA target_dx ; |dx| within the first distance: retreat
        cmp a:target_dx
        ; b1:5A9D BCC b1_loc_5AAD
        bcs b1_loc_5AAD
        ; b1:5A9F LDA ,Y+ ; |dx| within the second distance: retreat
        lda (rY)
        inc z:rY
        bne L332_
        inc z:rY+1
L332_:
        ; b1:5AA1 CMPA target_dx
        cmp a:target_dx
        ; b1:5AA4 BCC b1_loc_5AAD
        bcs b1_loc_5AAD
        ; b1:5AA6 LDA #$04 ; out of reach: AI mode 4, wait for the target
        lda #$04
        ; b1:5AA8 STA <$38,X
        ldy #56
        sta (rX),y
        ; b1:5AAB BRA evade_end
        bra evade_end
b1_loc_5AAD:
        ; b1:5AAD LDA <$38,X ; b5 = retreat in progress
        ldy #56
        lda (rX),y
        ; b1:5AB0 ORA #$20
        ora #$20
        ; b1:5AB2 STA <$38,X
        ldy #56
        sta (rX),y
        ; b1:5AB5 LDA target_dy ; more than 11 rows apart: no need to move
        lda a:target_dy
        ; b1:5AB8 CMPA #$0C ; retreat only while |dy| is below $0C
        cmp #$0C
        ; b1:5ABA BCC evade_no
        bcs evade_no
        ; b1:5ABC ORCC #$01 ; the caller walks away from the target
        sec
        ; b1:5ABE BRA b1_loc_5ACA
        bra b1_loc_5ACA
evade_end:
        ; b1:5AC0 LDA <$38,X ; b5 off: retreat over
        ldy #56
        lda (rX),y
        ; b1:5AC3 ANDA #$DF
        and #$DF
        ; b1:5AC5 STA <$38,X
        ldy #56
        sta (rX),y
evade_no:
        ; b1:5AC8 ANDCC #$FE ; no retreat now
        clc
b1_loc_5ACA:
        ; b1:5ACA PULS A,B,DP,X,Y,U,PC
        pla
        plx
        stx z:rB
        plx
        stx z:rY+1
        plx
        stx z:rY
        rts

; Duck (state 4, pose $10) under attack 1 or the jump kick of a target close by. In: X enemy. Carry set = state 4 entered.
ai_try_state4:
        ; b1:5B07 LEAS <<-4,S ; 4 bytes of stack, not used
        phx
        phx
        phx
        phx
        ; b1:5B09 LDA <$21,X ; item code in the hand
        ldy #33
        lda (rX),y
        ; b1:5B0C CMPA #$03 ; weapon codes 0, 1, 2, 4 and 6 only
        cmp #$03
        ; b1:5B0E BCS b1_loc_5B1A
        bcc b1_loc_5B1A
        ; b1:5B10 CMPA #$04
        cmp #$04
        ; b1:5B12 BEQ b1_loc_5B1A ; 4 = dynamite: allowed; 0 = nothing, 1 = knife, 2 = kind 7 are allowed too
        beq b1_loc_5B1A
        ; b1:5B14 CMPA #$06
        cmp #$06
        ; b1:5B16 LBNE duck_no ; 6 = kind 3, a heavy one, passes as well; 3, 5, 7: never ducks
        beq *+5
        jmp duck_no
b1_loc_5B1A:
        ; b1:5B1A LDA <frame_count
        lda z:frame_count
        ; b1:5B1C ANDA #$06 ; decide only in 2 of 8 frames
        and #$06
        ; b1:5B1E BNE duck_no ; not a pass for decisions
        beq *+5
        jmp duck_no
        ; b1:5B20 LDY target_obj
        ldx a:target_obj+1
        stx z:rY
        ldx a:target_obj
        stx z:rY+1
        ; b1:5B24 LDD <<8,Y ; height of the target above the enemy
        ldy #9
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        ; b1:5B26 SUBD <<8,X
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
        bne L333_
        ldx z:rB
        beq L333_
        ldx #1
L333_:
        ; b1:5B28 BMI duck_no ; lower: no danger
        bpl *+5
        jmp duck_no
        ; b1:5B2A CMPD #$0050 ; $50 pixels or more above
        cmp #$00
        bne L334_
        ldx z:rB
        cpx #$50
L334_:
        ; b1:5B2E BCC duck_no
        bcc *+5
        jmp duck_no
        ; b1:5B30 LDA target_dy
        lda a:target_dy
        ; b1:5B33 CMPA #$04 ; not in the same row
        cmp #$04
        ; b1:5B35 BCC duck_no
        bcc *+5
        jmp duck_no
        ; b1:5B37 LDA target_dx
        lda a:target_dx
        ; b1:5B3A CMPA #$24 ; $24 pixels or more away
        cmp #$24
        ; b1:5B3C BCC duck_no
        bcs duck_no
        ; b1:5B3E LDA <$1B,Y ; state of the target
        ldy #27
        lda (rY),y
        ; b1:5B41 ANDA #$3F
        and #$3F
        ; b1:5B43 CMPA #$07 ; 7 = attack
        cmp #$07
        ; b1:5B45 BNE duck_no
        bne duck_no
        ; b1:5B47 LDA <$1E,Y ; attack number
        ldy #30
        lda (rY),y
        ; b1:5B4A ANDA #$7F
        and #$7F
        ; b1:5B4C CMPA #$01 ; 1 = strike with pose $1E
        cmp #$01
        ; b1:5B4E BEQ b1_loc_5B54
        beq b1_loc_5B54
        ; b1:5B50 CMPA #$02 ; 2 = jump kick; all others: do not duck
        cmp #$02
        ; b1:5B52 BNE duck_no
        bne duck_no
b1_loc_5B54:
        ; b1:5B54 LDB <<1,X
        ldy #1
        lda (rX),y
        sta z:rB
        ; b1:5B56 TST <$17,X ; b7 = last boss, he should get a level of his own
        ldy #23
        lda (rX),y
        ; b1:5B59 BPL b1_loc_5B5C
        bpl b1_loc_5B5C
        ; b1:5B5B CLRB  ; B = 0 becomes -2 below: level read from b1:5B83, the $FE of an ANDCC (bug). Difficulty 0 and 1: never ducks, 2 and 3: nearly always
        stz z:rB
b1_loc_5B5C:
        ; b1:5B5C CMPB #$22 ; type - 2 = index
        ldx z:rB
        cpx #$22
        ; b1:5B5E BCS b1_loc_5B62
        bcc b1_loc_5B62
        ; b1:5B60 SUBB #$17
        lda z:rB
        sec
        sbc #$17
        sta z:rB
b1_loc_5B62:
        ; b1:5B62 SUBB #$02
        lda z:rB
        sec
        sbc #$02
        sta z:rB
        ; b1:5B64 LDA #$07 ; highest level
        lda #$07
        ; b1:5B66 STA <tmp0
        sta z:tmp0
        ; b1:5B68 LDY #state4_level_tbl
        ldx #<(state4_level_tbl)
        stx z:rY
        ldx #>(state4_level_tbl)
        stx z:rY+1
        ; b1:5B6C LDA B,Y ; level by enemy type
        ldy z:rB
        lda (rY),y
        ; b1:5B6E STA <tmp1 ; level for chance_roll
        sta z:tmp1
        ; b1:5B70 JSR far_chance_roll ; A = $FF with a chance of (level + 1 + difficulty) / 8
        rol a
        eor #1
        ror a
        jsr far_chance_roll
        ; b1:5B73 TSTA  ; 0 = duck: a higher level or difficulty makes it rarer, the other way round than at the other places
        tax
        ; b1:5B74 BNE duck_no
        bne duck_no
        ; b1:5B76 LDB #$04 ; state 4 = get up, crouched in pose $10
        ldx #$04
        stx z:rB
        ; b1:5B78 STB <$1B,X
        tax
        lda z:rB
        ldy #27
        sta (rX),y
        sax
        ; b1:5B7B LEAS <<4,S
        php
        ply
        sty z:rT
        plx
        plx
        plx
        plx
        ldy z:rT
        phy
        plp
        ; b1:5B7D ORCC #$01 ; state changed
        sec
        ; b1:5B7F RTS
        rts
duck_no:
        ; b1:5B80 LEAS <<4,S ; no change
        php
        ply
        sty z:rT
        plx
        plx
        plx
        plx
        ldy z:rT
        phy
        plp
        ; b1:5B82 ANDCC #$FE
        clc
        ; b1:5B84 RTS
        rts

; In: X enemy. Out: Z set = the target looks towards this enemy (his facing compared with target_side). All registers kept.
target_faces_enemy:
        ; b1:5B90 PSHS U,Y,X,B,A
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ldx z:rB
        phx
        pha
        ; b1:5B92 LDU target_obj
        ldx a:target_obj+1
        stx z:rU
        ldx a:target_obj
        stx z:rU+1
        ; b1:5B95 LDA target_side ; b0 = target is on the left of the enemy
        lda a:target_side
        ; b1:5B98 ANDA #$01
        and #$01
        ; b1:5B9A LDY #facing_to_enemy_tbl
        ldx #<(facing_to_enemy_tbl)
        stx z:rY
        ldx #>(facing_to_enemy_tbl)
        stx z:rY+1
        ; b1:5B9E LDB <<3,U ; facing of the target
        tax
        ldy #3
        lda (rU),y
        sta z:rB
        sax
        ; b1:5BA0 CMPB A,Y ; on the left he must look right (0), on the right left ($80)
        tay
        lda z:rB
        cmp (rY),y
        ; b1:5BA2 PULS A,B,X,Y,U,PC
        php
        ply
        sty z:rT
        pla
        plx
        stx z:rB
        plx
        stx z:rY+1
        plx
        stx z:rY
        plx
        stx z:rU+1
        plx
        stx z:rU
        ldy z:rT
        phy
        plp
        php
        say
        pla
        eor #1
        pha
        say
        plp
        rts

; In: X enemy. Out: Z set = the enemy of rank 0 with the same target is on the same side of it as X. All registers kept.
rank0_same_side:
        ; b1:5BB6 PSHS Y,X,B,A
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ldx z:rB
        phx
        pha
        ; b1:5BB8 CLRA  ; rank 0
        cla
rank_n_same_side:
        ; b1:5BB9 LDY #p1_near_enemies ; common part, A = rank
        ldx #<(p1_near_enemies)
        stx z:rY
        ldx #>(p1_near_enemies)
        stx z:rY+1
        ; b1:5BBD LDB <$14,X ; list of nearest enemies of player 1
        tax
        ldy #20
        lda (rX),y
        sta z:rB
        sax
        ; b1:5BC0 BITB #$40 ; b6 of +$14 = target is player 2
        tax
        lda z:rB
        and #$40
        sax
        ; b1:5BC2 BEQ b1_loc_5BC8
        beq b1_loc_5BC8
        ; b1:5BC4 LDY #p2_near_enemies
        ldx #<(p2_near_enemies)
        stx z:rY
        ldx #>(p2_near_enemies)
        stx z:rY+1
b1_loc_5BC8:
        ; b1:5BC8 LDB A,Y ; number of the enemy with that rank
        tay
        lda (rY),y
        sta z:rB
        ; b1:5BCA STB <tmp15
        ldx z:rB
        stx z:tmp15
        ; b1:5BCC JSR enemy_record_ptr ; ptr_0e = its record
        jsr enemy_record_ptr
        ; b1:5BCF LDY <ptr_0e
        ldx z:ptr_0e+1
        stx z:rY
        ldx z:ptr_0e
        stx z:rY+1
        ; b1:5BD2 LDA <$14,X ; side bits: +$13 for player 1, +$14 for player 2
        ldy #20
        lda (rX),y
        ; b1:5BD5 BITA #$40
        bit #$40
        ; b1:5BD7 BNE b1_loc_5BE1
        bne b1_loc_5BE1
        ; b1:5BD9 LDA <$13,X ; player 1: b0 of both +$13
        ldy #19
        lda (rX),y
        ; b1:5BDC EORA <$13,Y
        ldy #19
        eor (rY),y
        ; b1:5BDF BRA b1_loc_5BE7
        bra b1_loc_5BE7
b1_loc_5BE1:
        ; b1:5BE1 LDA <$14,X ; player 2: b0 of both +$14
        ldy #20
        lda (rX),y
        ; b1:5BE4 EORA <$14,Y
        ldy #20
        eor (rY),y
b1_loc_5BE7:
        ; b1:5BE7 ANDA #$01 ; 0 = same side
        and #$01
        ; b1:5BE9 PULS A,B,X,Y,PC
        php
        ply
        sty z:rT
        pla
        plx
        stx z:rB
        plx
        stx z:rY+1
        plx
        stx z:rY
        ldy z:rT
        phy
        plp
        rts

; Same test for the enemy of rank 1. Not reached: its only caller b1:5A0C is cut off by the bug at b1:59F0.
rank1_same_side:
        ; b1:5BF1 PSHS Y,X,B,A
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ldx z:rB
        phx
        pha
        ; b1:5BF3 LDA #$01
        lda #$01
        ; b1:5BF5 BRA rank_n_same_side
        bra rank_n_same_side

; Same test for the enemy of rank 2.
rank2_same_side:
        ; b1:5BF7 PSHS Y,X,B,A
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ldx z:rB
        phx
        pha
        ; b1:5BF9 LDA #$02
        lda #$02
        ; b1:5BFB BRA rank_n_same_side
        jmp rank_n_same_side

; In: X enemy on its way to the item at +$41. Forget it if somebody has taken it or it lies on another level.
target_item_check:
        ; b1:5DFC LDY <$41,X ; item record
        ldy #65
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; b1:5E00 LDA <$16,Y
        ldy #22
        lda (rY),y
        ; b1:5E03 BMI b1_loc_5E0C ; b7 = carried by somebody
        bmi b1_loc_5E0C
        ; b1:5E05 LDD <<8,Y ; height of the item
        ldy #9
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        ; b1:5E07 CMPD <<8,X
        ldy #8
        cmp (rX),y
        bne L337_
        tax
        lda z:rB
        iny
        cmp (rX),y
        sax
L337_:
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b1:5E0A BEQ b1_loc_5E18 ; still there
        beq b1_loc_5E18
b1_loc_5E0C:
        ; b1:5E0C LDD #$0000 ; no item
        stz z:rB
        lda #$00
        ; b1:5E0F STD <$41,X
        ldy #65
        sta (rX),y
        tax
        lda z:rB
        iny
        sta (rX),y
        sax
        ; b1:5E12 STA <$21,X ; empty hand
        ldy #33
        sta (rX),y
        ; b1:5E15 STA <$38,X ; AI mode 0
        ldy #56
        sta (rX),y
        tax
b1_loc_5E18:
        ; b1:5E18 RTS
        rts

; State 1, in the air: what the flying body does after a step. In: X object, collision result of obj_move_collide.
; Wall: x speed reversed. Floor: state 5 (lies), but on stairs and tops of crates (kinds $0A-$0C) or with only the later probe points on solid floor it bounces.
knockback_bounce:
        ; b1:5EDE PSHS U,Y,X,DP,B,A
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ldx z:rB
        phx
        pha
        ; b1:5EE0 JSR obj_move_commit ; take the corrected position
        jsr obj_move_commit
        ; b1:5EE3 LDA col_blocked ; sides blocked in this step
        lda a:col_blocked
        ; b1:5EE6 ANDA #$0F
        and #$0F
        ; b1:5EE8 BEQ bounce_floor_test ; none
        beq bounce_floor_test
        ; b1:5EEA TST <<$0F,X ; moving to the left
        ldy #15
        tax
        lda (rX),y
        sax
        ; b1:5EEC BPL b1_loc_5EFD
        bpl b1_loc_5EFD
        ; b1:5EEE BITA #$01
        bit #$01
        ; b1:5EF0 BNE bounce_floor_test ; b0 = something on the right, it flies to the left: no matter
        bne bounce_floor_test
        ; b1:5EF2 BITA #$04
        bit #$04
        ; b1:5EF4 BNE b1_loc_5F0C ; b2 = wall on the left
        bne b1_loc_5F0C
        ; b1:5EF6 LDD #$FFFF ; blocked in depth only: x speed almost 0, but still negative
        ldx #$FF
        stx z:rB
        lda #$FF
        ; b1:5EF9 STD <<$0F,X
        ldy #15
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b1:5EFB BRA bounce_floor_test
        bra bounce_floor_test
b1_loc_5EFD:
        ; b1:5EFD BITA #$04 ; flies to the right; b2 = something on the left: no matter
        bit #$04
        ; b1:5EFF BNE bounce_floor_test
        bne bounce_floor_test
        ; b1:5F01 BITA #$01
        bit #$01
        ; b1:5F03 BNE b1_loc_5F0C ; b0 = wall on the right
        bne b1_loc_5F0C
        ; b1:5F05 LDD #$0000 ; blocked in depth only: stop in x
        stz z:rB
        lda #$00
        ; b1:5F08 STD <<$0F,X
        ldy #15
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b1:5F0A BRA bounce_floor_test
        bra bounce_floor_test
b1_loc_5F0C:
        ; b1:5F0C LDD #$0000 ; blocked in the direction of flight: reverse
        stz z:rB
        lda #$00
        ; b1:5F0F SUBD <<$0F,X
        tax
        sec
        lda z:rB
        ldy #16
        sbc (rX),y
        sta z:rB
        txa
        dey
        sbc (rX),y
        rol a
        eor #1
        ror a
        ; b1:5F11 STD <<$0F,X
        ldy #15
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b1:5F13 BRA bounce_floor_test
        bra bounce_floor_test
bounce_floor_test:
        ; b1:5F15 LDA col_floor ; solid floor below the probe points
        lda a:col_floor
        ; b1:5F18 ANDA #$F0
        and #$F0
        ; b1:5F1A BEQ b1_loc_5F22
        beq b1_loc_5F22
        ; b1:5F1C BITA #$80 ; b7 = first point: body lies down
        bit #$80
        ; b1:5F1E BNE bounce_lie_down
        beq *+5
        jmp bounce_lie_down
        ; b1:5F20 BRA bounce_up ; only another point: edge, bounce off it
        bra bounce_up
b1_loc_5F22:
        ; b1:5F22 LDA col_floor2 ; or a special floor
        lda a:col_floor2
        ; b1:5F25 ANDA #$F0
        and #$F0
        ; b1:5F27 BEQ b1_loc_5F7A ; nothing below: flies on
        bne *+5
        jmp b1_loc_5F7A
        ; b1:5F29 LDA col_surface
        lda a:col_surface
        ; b1:5F2C CMPA #$0A ; cell types $0A-$0C (stacked boxes, top of a crate) bounce
        cmp #$0A
        rol a
        eor #1
        ror a
        ; b1:5F2E BCS bounce_lie_down ; kinds 8 and 9 (conveyor belt): lies down
        bcc *+5
        jmp bounce_lie_down
        ; b1:5F30 CMPA #$0D ; $0D and up do not come with these bits
        cmp #$0D
        rol a
        eor #1
        ror a
        ; b1:5F32 BCC bounce_lie_down
        bcs *+5
        jmp bounce_lie_down
bounce_up:
        ; b1:5F34 LDD <cam_x ; bounce only for x between cam_x+$32 and cam_x+$BF
        ldx z:cam_x+1
        stx z:rB
        lda z:cam_x
        ; b1:5F36 ADDD #$0031
        tax
        clc
        lda z:rB
        adc #$31
        sta z:rB
        txa
        adc #$00
        ; b1:5F39 CMPD <<4,X
        ldy #4
        cmp (rX),y
        bne L342_
        tax
        lda z:rB
        iny
        cmp (rX),y
        sax
L342_:
        rol a
        eor #1
        ror a
        ; b1:5F3C BCC bounce_lie_down ; at the left border: no bounce
        bcs *+5
        jmp bounce_lie_down
        ; b1:5F3E ADDD #$008E
        tax
        clc
        lda z:rB
        adc #$8E
        sta z:rB
        txa
        adc #$00
        ; b1:5F41 CMPD <<4,X
        ldy #4
        cmp (rX),y
        bne L343_
        tax
        lda z:rB
        iny
        cmp (rX),y
        sax
L343_:
        rol a
        eor #1
        ror a
        ; b1:5F44 BCS bounce_lie_down ; at the right border: no bounce
        bcs bounce_lie_down
        ; b1:5F46 LDA <$15,X ; +$15 b6 = in the air, movement mode 2 = ballistic
        ldy #21
        lda (rX),y
        ; b1:5F49 ORA #$40
        ora #$40
        ; b1:5F4B STA <$15,X
        ldy #21
        sta (rX),y
        ; b1:5F4E LDA ,X
        lda (rX)
        ; b1:5F50 ANDA #$F0
        and #$F0
        ; b1:5F52 ORA #$02 ; ballistic, stays in state 1
        ora #$02
        ; b1:5F54 STA ,X
        sta (rX)
        ; b1:5F56 LDY #bounce_z_speed
        ldx #<(bounce_z_speed)
        stx z:rY
        ldx #>(bounce_z_speed)
        stx z:rY+1
        ; b1:5F5A LDA <$22,X ; z speed by hit code +$22
        ldy #34
        lda (rX),y
        ; b1:5F5D LSLA  ; 2 bytes per kind of fall
        asl a
        ; b1:5F5E LDD A,Y
        tay
        lda (rY),y
        tax
        iny
        lda (rY),y
        sta z:rB
        txa
        ; b1:5F60 STD <$11,X ; start speed upwards
        ldy #17
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b1:5F63 LDD <<$0F,X ; old x speed, for its sign
        ldy #16
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b1:5F65 STD <tmp0
        sta z:tmp0
        ldx z:rB
        stx z:tmp0+1
        ; b1:5F67 LDD #$0200 ; x speed 2, sign as before
        stz z:rB
        lda #$02
        ; b1:5F6A STD <<$0F,X
        ldy #15
        sta (rX),y
        tax
        lda z:rB
        iny
        sta (rX),y
        sax
        ; b1:5F6C TST <tmp0
        ldx z:tmp0
        ; b1:5F6E BPL b1_loc_5F7A ; flew to the right
        bpl b1_loc_5F7A
        ; b1:5F70 JSR far_speed_x_negate ; flew to the left: -2
        jsr far_speed_x_negate
        ; b1:5F73 BRA b1_loc_5F7A
        bra b1_loc_5F7A
bounce_lie_down:
        ; b1:5F75 LDA #$05 ; state 5 = lying on the floor
        lda #$05
        ; b1:5F77 STA <$1B,X
        ldy #27
        sta (rX),y
        tax
b1_loc_5F7A:
        ; b1:5F7A PULS A,B,DP,X,Y,U,PC
        php
        ply
        sty z:rT
        pla
        plx
        stx z:rB
        plx
        stx z:rY+1
        plx
        stx z:rY
        ldy z:rT
        phy
        plp
        rts

; At the end of getting up: types 4-7 with empty hands hit or grab a target close by. In: X enemy. Carry set = state 7 entered.
enemy_unarmed_attack:
        ; b1:5F90 PSHS U,Y,X,B,A
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ldx z:rB
        phx
        pha
        ; b1:5F92 LEAS <<-4,S ; S+2 = height of the target above the enemy
        phx
        phx
        phx
        phx
        ; b1:5F94 LDA <$21,X
        ldy #33
        lda (rX),y
        ; b1:5F97 BNE b1_loc_600D ; something in the hand
        beq *+5
        jmp b1_loc_600D
        ; b1:5F99 LDU target_obj
        ldx a:target_obj+1
        stx z:rU
        ldx a:target_obj
        stx z:rU+1
        ; b1:5F9C LDD <<8,U
        ldy #9
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; b1:5F9E SUBD <<8,X ; target 0 to $F higher, |dy| below 5, |dx| below $24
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
        bne L344_
        ldx z:rB
        beq L344_
        ldx #1
L344_:
        ; b1:5FA0 BMI b1_loc_600D ; target lower: no
        bpl *+5
        jmp b1_loc_600D
        ; b1:5FA2 TSTA
        tax
        ; b1:5FA3 BNE b1_loc_600D ; far above: no
        beq *+5
        jmp b1_loc_600D
        ; b1:5FA5 STB <<2,S
        tsx
        lda z:rB
        sta a:$2101+2,x
        ; b1:5FA7 LDA <<1,X
        ldy #1
        lda (rX),y
        ; b1:5FA9 CMPA #$04
        cmp #$04
        ; b1:5FAB BCS b1_loc_600D ; types 2 and 3
        bcs *+5
        jmp b1_loc_600D
        ; b1:5FAD CMPA #$08
        cmp #$08
        ; b1:5FAF BCC b1_loc_600D ; types 8 and up
        bcc *+5
        jmp b1_loc_600D
        ; b1:5FB1 LDA target_dy
        lda a:target_dy
        ; b1:5FB4 CMPA #$05
        cmp #$05
        ; b1:5FB6 BCC b1_loc_600D ; more than 4 rows apart
        bcc *+5
        jmp b1_loc_600D
        ; b1:5FB8 LDA target_dx
        lda a:target_dx
        ; b1:5FBB CMPA #$24
        cmp #$24
        ; b1:5FBD BCC b1_loc_600D ; $24 pixels or more away
        bcc *+5
        jmp b1_loc_600D
        ; b1:5FBF LDA <<2,S
        tsx
        lda a:$2101+2,x
        ; b1:5FC1 CMPA #$10
        cmp #$10
        ; b1:5FC3 BCC b1_loc_600D ; 16 pixels or more above
        bcs b1_loc_600D
        ; b1:5FC5 LDY #unarmed_attack_tbl
        ldx #<(unarmed_attack_tbl)
        stx z:rY
        ldx #>(unarmed_attack_tbl)
        stx z:rY+1
        ; b1:5FC9 LDA <<1,X
        ldy #1
        lda (rX),y
        ; b1:5FCB SUBA #$04 ; row = type - 4
        sec
        sbc #$04
        ; b1:5FCD LSLA
        asl a
        ; b1:5FCE LSLA
        asl a
        ; b1:5FCF LSLA  ; 8 bytes per row
        asl a
        ; b1:5FD0 PSHS A
        pha
        ; b1:5FD2 JSR far_random ; random choice from the row of the type
        jsr far_random
        ; b1:5FD5 ANDA #$07
        and #$07
        ; b1:5FD7 ORA ,S ; row + random column
        tsx
        ora a:$2101+0,x
        ; b1:5FD9 LDB A,Y
        tay
        lda (rY),y
        sta z:rB
        ; b1:5FDB PULS A
        pla
        ; b1:5FDD STB <$1E,X ; attack number
        lda z:rB
        ldy #30
        sta (rX),y
        ; b1:5FE0 LDA #$07 ; state 7 = attack
        lda #$07
        ; b1:5FE2 STA <$1B,X
        ldy #27
        sta (rX),y
        ; b1:5FE5 LDA #$00
        lda #$00
        ; b1:5FE7 STA <$1D,X ; +$1D = 0: no attack state counted yet
        ldy #29
        sta (rX),y
        ; b1:5FEA CMPB #$01 ; attack 1 = hold: target goes to state $0C, both linked through +$2D
        ldx z:rB
        cpx #$01
        ; b1:5FEC BNE b1_loc_6009
        bne b1_loc_6009
        ; b1:5FEE LDA <$1B,U
        ldy #27
        lda (rU),y
        ; b1:5FF1 ANDA #$3F ; state $0C = held by somebody already
        and #$3F
        ; b1:5FF3 CMPA #$0C
        cmp #$0C
        ; b1:5FF5 BNE b1_loc_5FFE
        bne b1_loc_5FFE
        ; b1:5FF7 LDA #$00 ; rare: a second enemy grabs in the same moment
        lda #$00
        ; b1:5FF9 STA <$1E,X
        ldy #30
        sta (rX),y
        tax
        ; b1:5FFC BRA b1_loc_6009
        bra b1_loc_6009
b1_loc_5FFE:
        ; b1:5FFE LDA #$0C ; target: held from the front, hidden, drawn with the enemy
        lda #$0C
        ; b1:6000 STA <$1B,U
        ldy #27
        sta (rU),y
        ; b1:6003 STU <$2D,X ; each one points to the other
        lda z:rU+1
        ldy #45
        sta (rX),y
        lda z:rU
        iny
        sta (rX),y
        ; b1:6006 STX <$2D,U
        lda z:rX+1
        ldy #45
        sta (rU),y
        lda z:rX
        iny
        sta (rU),y
b1_loc_6009:
        ; b1:6009 ORCC #$01 ; carry set = attack started
        sec
        ; b1:600B BRA b1_loc_600F
        bra b1_loc_600F
b1_loc_600D:
        ; b1:600D ANDCC #$FE ; no attack
        clc
b1_loc_600F:
        ; b1:600F LEAS <<4,S
        php
        ply
        sty z:rT
        plx
        plx
        plx
        plx
        ldy z:rT
        phy
        plp
        ; b1:6011 PULS A,B,X,Y,U,PC
        php
        ply
        sty z:rT
        pla
        plx
        stx z:rB
        plx
        stx z:rY+1
        plx
        stx z:rY
        plx
        stx z:rU+1
        plx
        stx z:rU
        ldy z:rT
        phy
        plp
        rts

; State $1A, guard at z $160: walk to the left until x is below $1B80, then jump (state $1B). In: X enemy.
state1a_walk_to_edge:
        ; b1:63DD LDA <$1B,X
        ldy #27
        lda (rX),y
        ; b1:63E0 BMI b1_loc_63FD
        bmi b1_loc_63FD
        ; b1:63E2 ORA #$80 ; first call
        ora #$80
        ; b1:63E4 STA <$1B,X
        ldy #27
        sta (rX),y
        ; b1:63E7 LDA ,X
        lda (rX)
        ; b1:63E9 ANDA #$F0 ; motion mode 1
        and #$F0
        ; b1:63EB ORA #$01
        ora #$01
        ; b1:63ED STA ,X
        sta (rX)
        ; b1:63EF LDA #$10 ; speed $10 = 2 pixels per call
        lda #$10
        ; b1:63F1 STA <<$0E,X
        ldy #14
        sta (rX),y
        ; b1:63F3 LDA #$C0 ; direction $C0 = to the left
        lda #$C0
        ; b1:63F5 STA <<$0D,X
        ldy #13
        sta (rX),y
        ; b1:63F7 CLR <$19,X
        ldy #25
        tax
        cla
        sta (rX),y
        sax
        ; b1:63FA CLR <$18,X
        ldy #24
        tax
        cla
        sta (rX),y
        clc
        sax
b1_loc_63FD:
        ; b1:63FD JSR far_object_move ; no collision test up there
        jsr far_object_move
        ; b1:6400 JSR far_walk_animate
        jsr far_walk_animate
        ; b1:6403 LDD <<4,X
        ldy #5
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b1:6405 CMPD #$1B80
        cmp #$1B
        bne L360_
        ldx z:rB
        cpx #$80
L360_:
        ; b1:6409 BCC b1_loc_6410 ; not at the edge yet
        bcs b1_loc_6410
        ; b1:640B LDA #$1B ; state $1B
        lda #$1B
        ; b1:640D STA <$1B,X
        ldy #27
        sta (rX),y
        tax
b1_loc_6410:
        ; b1:6410 RTS
        php
        say
        pla
        eor #1
        pha
        say
        plp
        rts

; State $1B: jump from the edge, land at z = $100, then state 4.
state1b_jump_down:
        ; b1:6411 LDA <$1B,X
        ldy #27
        lda (rX),y
        ; b1:6414 BMI b1_loc_6439
        bmi b1_loc_6439
        ; b1:6416 ORA #$80 ; first call
        ora #$80
        ; b1:6418 STA <$1B,X
        ldy #27
        sta (rX),y
        ; b1:641B LDA ,X
        lda (rX)
        ; b1:641D ANDA #$F0 ; motion mode 2
        and #$F0
        ; b1:641F ORA #$02
        ora #$02
        ; b1:6421 STA ,X
        sta (rX)
        ; b1:6423 LDD #$FE00 ; x speed -2
        stz z:rB
        lda #$FE
        ; b1:6426 STD <<$0F,X
        ldy #15
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b1:6428 LDD #$0400 ; z speed +4
        stz z:rB
        lda #$04
        ; b1:642B STD <$11,X
        ldy #17
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b1:642E LDD #$0080 ; gravity $80/256 per step; +$0D is no direction in movement mode 2
        ldx #$80
        stx z:rB
        lda #$00
        ; b1:6431 STD <<$0D,X
        ldy #13
        sta (rX),y
        tax
        lda z:rB
        iny
        sta (rX),y
        sax
        ; b1:6433 CLR <$19,X ; picture 0
        ldy #25
        tax
        cla
        sta (rX),y
        sax
        ; b1:6436 CLR <$18,X
        ldy #24
        tax
        cla
        sta (rX),y
        clc
        sax
b1_loc_6439:
        ; b1:6439 JSR far_object_move
        jsr far_object_move
        ; b1:643C LDA #$97 ; pose $97, then $98 after 16 calls (looking left)
        lda #$97
        ; b1:643E ADDA <$18,X
        clc
        ldy #24
        adc (rX),y
        ; b1:6441 STA <<2,X
        ldy #2
        sta (rX),y
        ; b1:6443 INC <$19,X
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; b1:6446 LDA <$19,X
        ldy #25
        lda (rX),y
        ; b1:6449 CMPA #$10 ; 16 calls over
        cmp #$10
        ; b1:644B BCS b1_loc_6458
        bcc b1_loc_6458
        ; b1:644D CLR <$19,X
        ldy #25
        cla
        sta (rX),y
        ; b1:6450 LDA <$18,X ; stays on the second picture
        ldy #24
        lda (rX),y
        ; b1:6453 BNE b1_loc_6458
        bne b1_loc_6458
        ; b1:6455 INC <$18,X
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
b1_loc_6458:
        ; b1:6458 LDD <<8,X
        ldy #9
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b1:645A CMPD #$0100
        cmp #$01
        bne L361_
        ldx z:rB
        cpx #$00
L361_:
        ; b1:645E BCC b1_loc_6476 ; still above the floor
        bcs b1_loc_6476
        ; b1:6460 LDD #$0100 ; on the floor
        stz z:rB
        lda #$01
        ; b1:6463 STD <<8,X
        ldy #8
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b1:6465 LDA #$04 ; state 4 = crouched, then gets up
        lda #$04
        ; b1:6467 STA <$1B,X
        ldy #27
        sta (rX),y
        ; b1:646A LDD <cam_x
        ldx z:cam_x+1
        stx z:rB
        lda z:cam_x
        ; b1:646C ADDD #$0110 ; landed further right than cam_x+$110: x is set to that
        tax
        clc
        lda z:rB
        adc #$10
        sta z:rB
        txa
        adc #$01
        ; b1:646F CMPD <<4,X
        ldy #4
        cmp (rX),y
        bne L362_
        tax
        lda z:rB
        iny
        cmp (rX),y
        sax
L362_:
        ; b1:6472 BCC b1_loc_6476 ; inside the picture
        bcs b1_loc_6476
        ; b1:6474 STD <<4,X
        ldy #4
        sta (rX),y
        tax
        lda z:rB
        iny
        sta (rX),y
        sax
        tax
        bne L363_
        ldx z:rB
        beq L363_
        ldx #1
L363_:
b1_loc_6476:
        ; b1:6476 RTS
        php
        say
        pla
        eor #1
        pha
        say
        plp
        rts
