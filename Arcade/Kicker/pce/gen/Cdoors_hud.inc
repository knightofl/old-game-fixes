update_spawning:
        ; A3F7 BSR schedule_door
        jsr schedule_door
        ; A3F9 JMP update_doors
        jmp update_doors
schedule_door:
        ; A3FC LDA spawn_pending
        lda spawn_pending
        ; A3FF BEQ loc_A443
        jeq loc_A443
        ; A401 LDU #door1
        ldx #<(door1-80)
        stx rRU
        ldx #>(door1-80)
        stx rRU+1
        ; A404 CLRA 
        cla
        ; A405 LDB pl_x
        ldx pl_x
        stx rB
        ; A408 ADDD <camera_x
        tax
        clc
        lda rB
        adc camera_x+1
        sta rB
        txa
        adc camera_x
        ; A40A SUBD #$0010
        tax
        sec
        lda rB
        sbc #<($0010)
        sta rB
        txa
        sbc #>($0010)
        ; A40D STD <tmp_52
        sta tmp_52
        ldx rB
        stx tmp_52+1
        ; A40F SUBD <<-6,U
        ldy #75
        tax
        sec
        lda rB
        sbc (rRU),y
        sta rB
        txa
        dey
        sbc (rRU),y
        ; A411 BCC loc_A418
        bcs loc_A418
        ; A413 COMA 
        eor #$FF
        ; A414 COMB 
        tax
        lda rB
        eor #$FF
        sta rB
        sax
        ; A415 ADDD #$0001
        tax
        clc
        lda rB
        adc #<($0001)
        sta rB
        txa
        adc #>($0001)
loc_A418:
        ; A418 STD <tmp_54
        sta tmp_54
        ldx rB
        stx tmp_54+1
        ; A41A LDD <tmp_52
        ldx tmp_52+1
        stx rB
        lda tmp_52
        ; A41C SUBD <<5,U
        ldy #86
        tax
        sec
        lda rB
        sbc (rRU),y
        sta rB
        txa
        dey
        sbc (rRU),y
        ; A41E BCC loc_A425
        bcs loc_A425
        ; A420 COMA 
        eor #$FF
        ; A421 COMB 
        tax
        lda rB
        eor #$FF
        sta rB
        sax
        ; A422 ADDD #$0001
        tax
        clc
        lda rB
        adc #<($0001)
        sta rB
        txa
        adc #>($0001)
loc_A425:
        ; A425 CMPD <tmp_54
        cmp tmp_54
        bne L247_
        ldx rB
        cpx tmp_54+1
L247_:
        ; A428 BLS loc_A432
        bcc loc_A432
        beq loc_A432
        ; A42A LDA ,U
        ldy #80
        lda (rRU),y
        ; A42C BEQ open_door
        beq open_door
        ; A42E LEAU <<-$0B,U
        tax
        sec
        lda rRU
        sbc #11
        sta rRU
        bcs L248_
        dec rRU+1
L248_:
        txa
        ; A430 BRA loc_A43A
        bra loc_A43A
loc_A432:
        ; A432 LEAU <<-$0B,U
        tax
        sec
        lda rRU
        sbc #11
        sta rRU
        bcs L249_
        dec rRU+1
L249_:
        txa
        ; A434 LDA ,U
        ldy #80
        lda (rRU),y
        ; A436 BEQ open_door
        beq open_door
        ; A438 LEAU <<$0B,U
        tax
        clc
        lda rRU
        adc #11
        sta rRU
        bcc L250_
        inc rRU+1
L250_:
        txa
loc_A43A:
        ; A43A LDA ,U
        ldy #80
        lda (rRU),y
        ; A43C BNE loc_A443
        bne loc_A443
open_door:
        ; A43E INC ,U
        ldy #80
        lda (rRU),y
        inc a
        sta (rRU),y
        ; A440 DEC spawn_pending
        dec spawn_pending
loc_A443:
        ; A443 RTS 
        rts
update_doors:
        ; A444 LDU #spawner_records
        ldx #<(spawner_records-80)
        stx rRU
        ldx #>(spawner_records-80)
        stx rRU+1
        ; A447 LDA #$02
        lda #<($02)
        ; A449 STA <tmp_53
        sta tmp_53
loc_A44B:
        ; A44B LDY #door_state_tbl
        ldx #<(door_state_tbl-80)
        stx rRY
        ldx #>(door_state_tbl-80)
        stx rRY+1
        ; A44F LDA ,U
        ldy #80
        lda (rRU),y
        ; A451 LSLA 
        asl a
        ; A452 JSR [A,Y]
        clc
        adc #80
        tay
        lda (rRY),y
        sta rJ+1
        iny
        lda (rRY),y
        sta rJ
        jsr rcall_J
        ; A454 LEAU <<$0B,U
        tax
        clc
        lda rRU
        adc #11
        sta rRU
        bcc L251_
        inc rRU+1
L251_:
        txa
        ; A456 DEC <tmp_53
        dec tmp_53
        ; A458 BNE loc_A44B
        bne loc_A44B
        ; A45A RTS 
        rts
door_open:
        ; A45B LDY #door_gfx_a_ptr_tbl
        ldx #<(door_gfx_a_ptr_tbl-80)
        stx rRY
        ldx #>(door_gfx_a_ptr_tbl-80)
        stx rRY+1
        ; A45F LDA <stage_x2
        lda stage_x2
        ; A461 LDY A,Y
        tax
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
        ; A464 JSR draw_tile_rect
        jsr draw_tile_rect
        ; A467 LDA #$20
        lda #<($20)
        ; A469 STA <<2,U
        ldy #82
        sta (rRU),y
        ; A46B INC ,U
        ldy #80
        lda (rRU),y
        inc a
        sta (rRU),y
door_idle:
        ; A46D RTS 
        rts
door_wait_slot:
        ; A46E DEC <<2,U
        ldy #82
        lda (rRU),y
        dec a
        sta (rRU),y
        ; A470 BNE loc_A48E
        bne loc_A48E
        ; A472 JSR find_free_enemy_slot
        jsr find_free_enemy_slot
        ; A475 BCC loc_A47A
        bcc loc_A47A
        ; A477 INC <<2,U
        ldy #82
        lda (rRU),y
        inc a
        sta (rRU),y
        ; A479 RTS 
        rts
loc_A47A:
        ; A47A STX <<9,U
        ldy #90
        clc
        lda rRX
        adc #80
        sta (rRU),y
        dey
        lda rRX+1
        adc #0
        sta (rRU),y
        ; A47C LDD #$2080
        ldx #<($2080)
        stx rB
        lda #>($2080)
        ; A47F STD <<-8,X
        ldy #72
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; A481 LDD #$0107
        ldx #<($0107)
        stx rB
        lda #>($0107)
        ; A484 STD <<-$10,X
        ldy #64
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; A486 BSR place_at_door
        jsr place_at_door
        ; A488 LDA #$40
        lda #<($40)
        ; A48A STA <<2,U
        ldy #82
        sta (rRU),y
        ; A48C INC ,U
        ldy #80
        lda (rRU),y
        inc a
        sta (rRU),y
loc_A48E:
        ; A48E RTS 
        rts
door_blink:
        ; A48F LDX <<9,U
        ldy #90
        lda (rRU),y
        sec
        sbc #80
        sta rRX
        dey
        lda (rRU),y
        sbc #0
        sta rRX+1
        ; A491 DEC <<2,U
        ldy #82
        lda (rRU),y
        dec a
        sta (rRU),y
        ; A493 BEQ door_release
        beq door_release
        ; A495 LDA #$05
        lda #<($05)
        ; A497 LDB <frame_count_lo
        ldx frame_count_lo
        stx rB
        ; A499 ANDB #$08
        tax
        lda rB
        and #<($08)
        sta rB
        sax
        ; A49B BEQ loc_A49F
        beq loc_A49F
        ; A49D LDA #$20
        lda #<($20)
loc_A49F:
        ; A49F STA <<-8,X
        ldy #72
        sta (rRX),y
        ; A4A1 RTS 
        rts
door_release:
        ; A4A2 PSHS U,X
        ldx rRU
        phx
        ldx rRU+1
        phx
        ldx rRX
        phx
        ldx rRX+1
        phx
        ; A4A4 JSR enemy_slot_reset
        jsr enemy_slot_reset
        ; A4A7 PULS X,U
        plx
        stx rRX+1
        plx
        stx rRX
        plx
        stx rRU+1
        plx
        stx rRU
        ; A4A9 LDA #$07
        lda #<($07)
        ; A4AB STA <<-$0F,X
        ldy #65
        sta (rRX),y
        ; A4AD BSR place_at_door
        jsr place_at_door
        ; A4AF LDA <difficulty
        lda difficulty
        ; A4B1 COMA 
        eor #$FF
        ; A4B2 ANDA #$1F
        and #<($1F)
        ; A4B4 LSRA 
        lsr a
        ; A4B5 LSRA 
        lsr a
        ; A4B6 LDB #$FF
        ldx #<($FF)
        stx rB
        ; A4B8 MUL 
        jsr mul8
        ; A4B9 ADDD #$000A
        tax
        clc
        lda rB
        adc #<($000A)
        sta rB
        txa
        adc #>($000A)
        ; A4BC STD <door_open_delay
        sta door_open_delay
        ldx rB
        stx door_open_delay+1
        ; A4BE LDD <stage_time_initial
        ldx stage_time_initial+1
        stx rB
        lda stage_time_initial
        ; A4C0 SUBD <stage_timer
        tax
        sec
        lda rB
        sbc stage_timer+1
        sta rB
        txa
        sbc stage_timer
        ; A4C2 CMPD <door_open_delay
        cmp door_open_delay
        bne L252_
        ldx rB
        cpx door_open_delay+1
L252_:
        ; A4C5 BCS door_emerge
        bcc door_emerge
        ; A4C7 CLRA 
        cla
        ; A4C8 LDB pl_x
        ldx pl_x
        stx rB
        ; A4CB ADDD <camera_x
        tax
        clc
        lda rB
        adc camera_x+1
        sta rB
        txa
        adc camera_x
        ; A4CD SUBD #$0010
        tax
        sec
        lda rB
        sbc #<($0010)
        sta rB
        txa
        sbc #>($0010)
        ; A4D0 CMPD <<5,U
        ldy #86
        dey
        cmp (rRU),y
        bne L253_
        iny
        tax
        lda rB
        cmp (rRU),y
        sax
L253_:
        ; A4D3 BHI loc_A4D9
        beq L254_
        bcs loc_A4D9
L254_:
        ; A4D5 LDA #$02
        lda #<($02)
        ; A4D7 BRA loc_A4DA
        bra loc_A4DA
loc_A4D9:
        ; A4D9 CLRA 
        cla
loc_A4DA:
        ; A4DA STA <<-3,X
        ldy #77
        sta (rRX),y
        ; A4DC PSHS U
        ldx rRU
        phx
        ldx rRU+1
        phx
        ; A4DE INC <<-3,X
        ldy #77
        lda (rRX),y
        inc a
        sta (rRX),y
        ; A4E0 PULS U
        plx
        stx rRU+1
        plx
        stx rRU
door_emerge:
        ; A4E2 LDA <<-$0A,X
        ldy #70
        lda (rRX),y
        ; A4E4 ADDA #$0C
        clc
        adc #<($0C)
        ; A4E6 STA <<-$0A,X
        ldy #70
        sta (rRX),y
        ; A4E8 ADDA #$10
        clc
        adc #<($10)
        ; A4EA STA <$16,X
        ldy #102
        sta (rRX),y
        ; A4ED LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; A4EF STA <$14,X
        ldy #100
        sta (rRX),y
        ; A4F2 LDA #$0A
        lda #<($0A)
        ; A4F4 STA <<2,U
        ldy #82
        sta (rRU),y
        ; A4F6 INC ,U
        ldy #80
        lda (rRU),y
        inc a
        sta (rRU),y
        ; A4F8 RTS 
        rts
place_at_door:
        ; A4F9 LDD <<5,U
        ldy #86
        lda (rRU),y
        sta rB
        dey
        lda (rRU),y
        ; A4FB SUBD <camera_x
        tax
        sec
        lda rB
        sbc camera_x+1
        sta rB
        txa
        sbc camera_x
        ; A4FD ADDD #$0010
        tax
        clc
        lda rB
        adc #<($0010)
        sta rB
        txa
        adc #>($0010)
        ; A500 STB <<-$0C,X
        ldy #68
        lda rB
        sta (rRX),y
        ; A502 LDA <<7,U
        ldy #87
        lda (rRU),y
        ; A504 STA <<-$0A,X
        ldy #70
        sta (rRX),y
        ; A506 RTS 
        rts
unused_face_player:
        ; A507 CLRA 
        cla
        ; A508 LDB pl_x
        ldx pl_x
        stx rB
        ; A50B ADDD <camera_x
        tax
        clc
        lda rB
        adc camera_x+1
        sta rB
        txa
        adc camera_x
        ; A50D SUBD #$0010
        tax
        sec
        lda rB
        sbc #<($0010)
        sta rB
        txa
        sbc #>($0010)
        ; A510 CMPD <<5,U
        ldy #86
        dey
        cmp (rRU),y
        bne L255_
        iny
        tax
        lda rB
        cmp (rRU),y
        sax
L255_:
        ; A513 BHI loc_A519
        beq L256_
        bcs loc_A519
L256_:
        ; A515 LDA #$02
        lda #<($02)
        ; A517 BRA loc_A51A
        bra loc_A51A
loc_A519:
        ; A519 CLRA 
        cla
loc_A51A:
        ; A51A STA <<-3,X
        ldy #77
        sta (rRX),y
        ; A51C PSHS U
        ldx rRU
        phx
        ldx rRU+1
        phx
        ; A51E INC <<-3,X
        ldy #77
        lda (rRX),y
        inc a
        sta (rRX),y
        ; A520 PULS U
        plx
        stx rRU+1
        plx
        stx rRU
        ; A522 RTS 
        rts
door_close:
        ; A523 DEC <<2,U
        ldy #82
        lda (rRU),y
        dec a
        sta (rRU),y
        ; A525 BNE loc_A53D
        bne loc_A53D
        ; A527 LDX <<9,U
        ldy #90
        lda (rRU),y
        sec
        sbc #80
        sta rRX
        dey
        lda (rRU),y
        sbc #0
        sta rRX+1
        ; A529 CLR <<-$0F,X
        ldy #65
        cla
        sta (rRX),y
        ; A52B LDY #door_gfx_b_ptr_tbl
        ldx #<(door_gfx_b_ptr_tbl-80)
        stx rRY
        ldx #>(door_gfx_b_ptr_tbl-80)
        stx rRY+1
        ; A52F LDA <stage_x2
        lda stage_x2
        ; A531 LDY A,Y
        tax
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
        ; A534 JSR draw_tile_rect
        jsr draw_tile_rect
        ; A537 LDA #$18
        lda #<($18)
        ; A539 STA <<2,U
        ldy #82
        sta (rRU),y
        ; A53B INC ,U
        ldy #80
        lda (rRU),y
        inc a
        sta (rRU),y
loc_A53D:
        ; A53D RTS 
        rts
door_cooldown:
        ; A53E DEC <<2,U
        ldy #82
        lda (rRU),y
        dec a
        sta (rRU),y
        ; A540 BNE loc_A544
        bne loc_A544
        ; A542 CLR ,U
        ldy #80
        cla
        sta (rRU),y
loc_A544:
        ; A544 RTS 
        rts
find_free_enemy_slot:
        ; A545 LDB #$03
        ldx #<($03)
        stx rB
        ; A547 LDA <boss_round
        lda boss_round
        ; A549 CMPA #$01
        cmp #<($01)
        ; A54B BEQ loc_A54F
        beq loc_A54F
        ; A54D LDB #$05
        ldx #<($05)
        stx rB
loc_A54F:
        ; A54F LDX #enemy_ix
        ldx #<(enemy_ix-80)
        stx rRX
        ldx #>(enemy_ix-80)
        stx rRX+1
loc_A552:
        ; A552 LDA <<-$10,X
        ldy #64
        lda (rRX),y
        ; A554 BEQ loc_A55E
        beq loc_A55E
        ; A556 LEAX <$40,X
        tax
        clc
        lda rRX
        adc #64
        sta rRX
        bcc L257_
        inc rRX+1
L257_:
        txa
        ; A559 DECB 
        dec rB
        ; A55A BNE loc_A552
        bne loc_A552
        ; A55C COMA 
        eor #$FF
        sec
        ; A55D RTS 
        rts
loc_A55E:
        ; A55E CLRA 
        cla
        clc
        ; A55F RTS 
        rts
draw_tile_rect:
        ; A560 LDX <<3,U
        ldy #84
        lda (rRU),y
        sec
        sbc #80
        sta rRX
        dey
        lda (rRU),y
        sbc #0
        sta rRX+1
loc_A562:
        ; A562 LDA <<8,U
        ldy #88
        lda (rRU),y
loc_A564:
        ; A564 LDB ,Y+
        ldy #80
        tax
        lda (rRY),y
        sta rB
        sax
        inc rRY
        bne L258_
        inc rRY+1
L258_:
        ; A566 STB ,X+
        ldy #80
        tax
        lda rB
        phx
        jsr vputX
        plx
        sax
        inc rRX
        bne L259_
        inc rRX+1
L259_:
        ; A568 DECA 
        dec a
        ; A569 BNE loc_A564
        bne loc_A564
        ; A56B LDB ,Y
        ldy #80
        lda (rRY),y
        sta rB
        ; A56D BEQ loc_A578
        beq loc_A578
        ; A56F LDA <<8,U
        ldy #88
        lda (rRU),y
        ; A571 ADDA #$20
        clc
        adc #<($20)
        ; A573 NEGA 
        eor #$FF
        inc a
        ; A574 LEAX A,X
        clx
        ora #0
        bpl L260_
        dex
L260_:
        clc
        adc rRX
        sta rRX
        txa
        adc rRX+1
        sta rRX+1
        ; A576 BRA loc_A562
        bra loc_A562
loc_A578:
        ; A578 RTS 
        rts
update_time_warning:
        ; A579 LDA hurry_active
        lda hurry_active
        ; A57C BEQ loc_A5B7
        jeq loc_A5B7
        ; A57E LDX #spr33C0_ix
        ldx #<(spr33C0_ix-80)
        stx rRX
        ldx #>(spr33C0_ix-80)
        stx rRX+1
        ; A581 LDU #time_warning_state_tbl
        ldx #<(time_warning_state_tbl-80)
        stx rRU
        ldx #>(time_warning_state_tbl-80)
        stx rRU+1
        ; A584 LDA time_warning_step
        lda time_warning_step
        ; A587 LSLA 
        asl a
        ; A588 JMP [A,U]
        clc
        adc #80
        tay
        lda (rRU),y
        sta rJ+1
        iny
        lda (rRU),y
        sta rJ
        jmp (rJ+$2000)
warning_init:
        ; A58A LDU #time_warning_init_tbl
        ldx #<(time_warning_init_tbl-80)
        stx rRU
        ldx #>(time_warning_init_tbl-80)
        stx rRU+1
        ; A58D LDA #$02
        lda #<($02)
        ; A58F STA <tmp_50
        sta tmp_50
loc_A591:
        ; A591 LDD ,U++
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
        bcc L261_
        inc rRU+1
L261_:
        txa
        ; A593 STA <<-$10,X
        ldy #64
        sta (rRX),y
        ; A595 STA <<-$0C,X
        ldy #68
        sta (rRX),y
        ; A597 STA <<4,X
        ldy #84
        sta (rRX),y
        ; A599 STB <<-8,X
        ldy #72
        lda rB
        sta (rRX),y
        ; A59B LDD #$9080
        ldx #<($9080)
        stx rB
        lda #>($9080)
        ; A59E STA <<-$0A,X
        ldy #70
        sta (rRX),y
        ; A5A0 STB <<-7,X
        ldy #73
        lda rB
        sta (rRX),y
        ; A5A2 LEAX <$20,X
        tax
        clc
        lda rRX
        adc #32
        sta rRX
        bcc L262_
        inc rRX+1
L262_:
        txa
        ; A5A5 DEC <tmp_50
        dec tmp_50
        ; A5A7 BNE loc_A591
        bne loc_A591
        ; A5A9 LDA <game_active
        lda game_active
        ; A5AB BEQ loc_A5B4
        beq loc_A5B4
        ; A5AD LDU #time_warning_tune_tbl
        ldx #<(time_warning_tune_tbl-80)
        stx rRU
        ldx #>(time_warning_tune_tbl-80)
        stx rRU+1
        ; A5B0 LDA <stage_x2
        lda stage_x2
        ; A5B2 JSR [A,U]
        clc
        adc #80
        tay
        lda (rRU),y
        sta rJ+1
        iny
        lda (rRU),y
        sta rJ
        jsr rcall_J
loc_A5B4:
        ; A5B4 INC time_warning_step
        inc time_warning_step
loc_A5B7:
        ; A5B7 RTS 
        rts
warning_enter:
        ; A5B8 BSR warning_scroll
        jsr warning_scroll
        ; A5BA SUBA #$A0
        sec
        sbc #<($A0)
        ; A5BC ADDA #$04
        clc
        adc #<($04)
        ; A5BE CMPA #$08
        cmp #<($08)
        ; A5C0 BHI loc_A5C5
        beq L263_
        bcs loc_A5C5
L263_:
        ; A5C2 INC time_warning_step
        inc time_warning_step
loc_A5C5:
        ; A5C5 RTS 
        rts
warning_scroll:
        ; A5C6 LDD <<4,X
        ldy #85
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; A5C8 SUBD #$0180
        tax
        sec
        lda rB
        sbc #<($0180)
        sta rB
        txa
        sbc #>($0180)
        ; A5CB STD <<4,X
        ldy #84
        sta (rRX),y
        iny
        tax
        lda rB
        sta (rRX),y
        sax
        ; A5CD STA <<-$0C,X
        ldy #68
        sta (rRX),y
        ; A5CF ADDA #$10
        clc
        adc #<($10)
        ; A5D1 STA <$14,X
        ldy #100
        sta (rRX),y
        ; A5D4 RTS 
        rts
warning_leave:
        ; A5D5 BSR warning_scroll
        jsr warning_scroll
        ; A5D7 CMPA #$08
        cmp #<($08)
        ; A5D9 BHI loc_A5E7
        beq L264_
        bcs loc_A5E7
L264_:
        ; A5DB CLRA 
        cla
        ; A5DC STA <<-$10,X
        ldy #64
        sta (rRX),y
        ; A5DE STA <$10,X
        ldy #96
        sta (rRX),y
        ; A5E1 STA hurry_active
        sta hurry_active
        ; A5E4 STA time_warning_step
        sta time_warning_step
loc_A5E7:
        ; A5E7 RTS 
        rts
draw_enemies_left:
        ; A5E8 LDX #vram_3E62
        ldx #<(vram_3E62-80)
        stx rRX
        ldx #>(vram_3E62-80)
        stx rRX+1
        ; A5EB BSR enemies_left_div3
        jsr enemies_left_div3
        ; A5ED STA <tmp_50
        sta tmp_50
        ; A5EF LDB <tmp_51
        ldx tmp_51
        stx rB
        ; A5F1 BEQ loc_A5FD
        beq loc_A5FD
        ; A5F3 LDA #$4F
        lda #<($4F)
loc_A5F5:
        ; A5F5 STA ,X
        ldy #80
        jsr vputX
        ; A5F7 LEAX <-$20,X
        tax
        sec
        lda rRX
        sbc #32
        sta rRX
        bcs L265_
        dec rRX+1
L265_:
        txa
        ; A5FA DECB 
        dec rB
        ; A5FB BNE loc_A5F5
        bne loc_A5F5
loc_A5FD:
        ; A5FD LDU #enemy_count_tile_tbl
        ldx #<(enemy_count_tile_tbl-80)
        stx rRU
        ldx #>(enemy_count_tile_tbl-80)
        stx rRU+1
        ; A600 LDA <tmp_50
        lda tmp_50
        ; A602 LDA A,U
        tax
        clc
        adc #80
        tay
        txa
        lda (rRU),y
        ; A604 STA ,X
        ldy #80
        jsr vputX
        ; A606 LDA #$10
        lda #<($10)
        ; A608 STA <-$20,X
        ldy #48
        jsr vputX
        ; A60B STA <-$40,X
        ldy #16
        jsr vputX
loc_A60E:
        ; A60E RTS 
        rts
enemies_left_div3:
        ; A60F CLR <tmp_51
        stz tmp_51
        ; A611 LDA <enemies_left
        lda enemies_left
loc_A613:
        ; A613 TSTA 
        ora #0
        ; A614 BEQ loc_A60E
        beq loc_A60E
        ; A616 CMPA #$03
        cmp #<($03)
        ; A618 BCS loc_A60E
        bcc loc_A60E
        ; A61A INC <tmp_51
        inc tmp_51
        ; A61C SUBA #$03
        sec
        sbc #<($03)
        ; A61E BRA loc_A613
        bra loc_A613
