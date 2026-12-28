round_init_layout1:
        ; 74B4 LDU #layout_pairs_m1
        ldx #<(layout_pairs_m1-80)
        stx rRU
        ldx #>(layout_pairs_m1-80)
        stx rRU+1
        ; 74B7 LDD #$8040
        ldx #<($8040)
        stx rB
        lda #>($8040)
        ; 74BA STA <<1,U
        ldy #81
        sta (rRU),y
        ; 74BC STB <<2,U
        ldy #82
        lda rB
        sta (rRU),y
        ; 74BE STB <<5,U
        ldy #85
        lda rB
        sta (rRU),y
        ; 74C0 STB <<8,U
        ldy #88
        lda rB
        sta (rRU),y
        ; 74C2 LDD #$5020
        ldx #<($5020)
        stx rB
        lda #>($5020)
        ; 74C5 STA <<4,U
        ldy #84
        sta (rRU),y
        ; 74C7 STB <<7,U
        ldy #87
        lda rB
        sta (rRU),y
        ; 74C9 BRA round_init_enemies
        bra round_init_enemies
round_init_enemies:
        ; 74CB LDA <boss_round
        lda boss_round
        ; 74CD CMPA #$01
        cmp #<($01)
        ; 74CF BNE loc_74D8
        bne loc_74D8
        ; 74D1 JSR init_boss
        jsr init_boss
        ; 74D4 LDB #$03
        ldx #<($03)
        stx rB
        ; 74D6 BRA loc_74DA
        bra loc_74DA
loc_74D8:
        ; 74D8 LDB #$05
        ldx #<($05)
        stx rB
loc_74DA:
        ; 74DA CMPB <enemies_left
        ldx rB
        cpx enemies_left
        ; 74DC BLS loc_74E4
        bcc loc_74E4
        beq loc_74E4
        ; 74DE LDB <enemies_left
        ldx enemies_left
        stx rB
        ; 74E0 LBEQ loc_7576
        jeq loc_7576
loc_74E4:
        ; 74E4 STB <tmp_51
        ldx rB
        stx tmp_51
        ; 74E6 LDX #enemy_ix
        ldx #<(enemy_ix-80)
        stx rRX
        ldx #>(enemy_ix-80)
        stx rRX+1
        ; 74E9 LDY #spawn_pos_tbl
        ldx #<(spawn_pos_tbl-80)
        stx rRY
        ldx #>(spawn_pos_tbl-80)
        stx rRY+1
loc_74ED:
        ; 74ED LDD ,Y++
        ldy #81
        lda (rRY),y
        sta rB
        dey
        lda (rRY),y
        tax
        clc
        lda rRY
        adc #2
        sta rRY
        bcc L114_
        inc rRY+1
L114_:
        txa
        ; 74EF STA <<-$0C,X
        ldy #68
        sta (rRX),y
        ; 74F1 STA <$14,X
        ldy #100
        sta (rRX),y
        ; 74F4 STB <<-$0A,X
        ldy #70
        lda rB
        sta (rRX),y
        ; 74F6 STB <<5,X
        ldy #85
        lda rB
        sta (rRX),y
        ; 74F8 ADDB #$10
        lda rB
        clc
        adc #<($10)
        sta rB
        ; 74FA STB <$16,X
        ldy #102
        lda rB
        sta (rRX),y
        ; 74FD INC <<-$10,X
        ldy #64
        lda (rRX),y
        inc a
        sta (rRX),y
        ; 74FF INC <$10,X
        ldy #96
        lda (rRX),y
        inc a
        sta (rRX),y
        ; 7502 LDD #$0000
        stz rB
        lda #>($0000)
        ; 7505 STD <<-$0F,X
        ldy #65
        sta (rRX),y
        iny
        tax
        lda rB
        sta (rRX),y
        sax
        ; 7507 STA <<-$0D,X
        ldy #67
        sta (rRX),y
        ; 7509 STD <<-2,X
        ldy #78
        sta (rRX),y
        iny
        tax
        lda rB
        sta (rRX),y
        sax
        ; 750B STD ,X
        ldy #80
        sta (rRX),y
        iny
        tax
        lda rB
        sta (rRX),y
        sax
        ; 750D STA <<8,X
        ldy #88
        sta (rRX),y
        ; 750F STA <$28,X
        ldy #120
        sta (rRX),y
        ; 7512 INCA 
        inc a
        ; 7513 STA <<-3,X
        ldy #77
        sta (rRX),y
        ; 7515 LDD #$8080
        ldx #<($8080)
        stx rB
        lda #>($8080)
        ; 7518 STD <<6,X
        ldy #86
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 751A LDA #$02
        lda #<($02)
        ; 751C STA <<$0F,X
        ldy #95
        sta (rRX),y
        ; 751E CMPX #$31B0
        ldx rRX+1
        cpx #>($31B0-80)
        bne L115_
        ldx rRX
        cpx #<($31B0-80)
L115_:
        ; 7521 BNE loc_7527
        bne loc_7527
        ; 7523 LDA #$07
        lda #<($07)
        ; 7525 STA <<4,X
        ldy #84
        sta (rRX),y
loc_7527:
        ; 7527 PSHS Y
        ldx rRY
        phx
        ldx rRY+1
        phx
        ; 7529 JSR set_anim_from_state
        jsr set_anim_from_state
        ; 752C PULS Y
        plx
        stx rRY+1
        plx
        stx rRY
        ; 752E LEAX <$40,X
        tax
        clc
        lda rRX
        adc #64
        sta rRX
        bcc L116_
        inc rRX+1
L116_:
        txa
        ; 7531 DEC <tmp_51
        dec tmp_51
        ; 7533 BNE loc_74ED
        jne loc_74ED
        ; 7535 JSR assign_enemy_attr2
        jsr assign_enemy_attr2
assign_enemy_types:
        ; 7538 LDX #enemy_ix
        ldx #<(enemy_ix-80)
        stx rRX
        ldx #>(enemy_ix-80)
        stx rRX+1
        ; 753B JSR get_difficulty_record
        jsr get_difficulty_record
        ; 753E LDA ,U
        ldy #80
        lda (rRU),y
        ; 7540 LDB #$08
        ldx #<($08)
        stx rB
        ; 7542 MUL 
        jsr mul8
        ; 7543 LDU #formation_behaviour_tbl
        ldx #<(formation_behaviour_tbl-80)
        stx rRU
        ldx #>(formation_behaviour_tbl-80)
        stx rRU+1
        ; 7546 LEAU D,U
        tax
        clc
        lda rB
        adc rRU
        sta rRU
        txa
        adc rRU+1
        sta rRU+1
        ; 7548 LDB #$03
        ldx #<($03)
        stx rB
        ; 754A LDA <boss_round
        lda boss_round
        ; 754C CMPA #$01
        cmp #<($01)
        ; 754E BEQ loc_7552
        beq loc_7552
        ; 7550 LDB #$05
        ldx #<($05)
        stx rB
loc_7552:
        ; 7552 STB <tmp_50
        ldx rB
        stx tmp_50
        ; 7554 CLRB 
        stz rB
loc_7555:
        ; 7555 LDA ,U+
        ldy #80
        lda (rRU),y
        inc rRU
        bne L117_
        inc rRU+1
L117_:
        ; 7557 STA <tmp_51
        sta tmp_51
        ora #0
        ; 7559 BEQ loc_7573
        beq loc_7573
loc_755B:
        ; 755B LDA assign_all_slots
        lda assign_all_slots
        ; 755E BNE loc_7564
        bne loc_7564
        ; 7560 LDA <<-$10,X
        ldy #64
        lda (rRX),y
        ; 7562 BEQ loc_7568
        beq loc_7568
loc_7564:
        ; 7564 STB <<2,X
        ldy #82
        lda rB
        sta (rRX),y
        ; 7566 DEC <tmp_51
        dec tmp_51
loc_7568:
        ; 7568 LEAX <$40,X
        tax
        clc
        lda rRX
        adc #64
        sta rRX
        bcc L118_
        inc rRX+1
L118_:
        txa
        ; 756B DEC <tmp_50
        dec tmp_50
        ; 756D BEQ loc_7576
        beq loc_7576
        ; 756F TST <tmp_51
        ldx tmp_51
        ; 7571 BNE loc_755B
        bne loc_755B
loc_7573:
        ; 7573 INCB 
        inc rB
        ; 7574 BRA loc_7555
        bra loc_7555
loc_7576:
        ; 7576 RTS 
        rts
assign_enemy_attr2:
        ; 7577 LDX #enemy_ix
        ldx #<(enemy_ix-80)
        stx rRX
        ldx #>(enemy_ix-80)
        stx rRX+1
        ; 757A JSR get_difficulty_record
        jsr get_difficulty_record
        ; 757D LDA <<1,U
        ldy #81
        lda (rRU),y
        ; 757F LDB #$07
        ldx #<($07)
        stx rB
        ; 7581 MUL 
        jsr mul8
        ; 7582 LDU #formation_attack_tbl
        ldx #<(formation_attack_tbl-80)
        stx rRU
        ldx #>(formation_attack_tbl-80)
        stx rRU+1
        ; 7585 LEAU D,U
        tax
        clc
        lda rB
        adc rRU
        sta rRU
        txa
        adc rRU+1
        sta rRU+1
        ; 7587 LDB #$03
        ldx #<($03)
        stx rB
        ; 7589 LDA <boss_round
        lda boss_round
        ; 758B CMPA #$01
        cmp #<($01)
        ; 758D BEQ loc_7591
        beq loc_7591
        ; 758F LDB #$05
        ldx #<($05)
        stx rB
loc_7591:
        ; 7591 STB <tmp_50
        ldx rB
        stx tmp_50
        ; 7593 CLRB 
        stz rB
loc_7594:
        ; 7594 LDA ,U+
        ldy #80
        lda (rRU),y
        inc rRU
        bne L119_
        inc rRU+1
L119_:
        ; 7596 STA <tmp_51
        sta tmp_51
        ora #0
        ; 7598 BEQ loc_75B2
        beq loc_75B2
loc_759A:
        ; 759A LDA assign_all_slots
        lda assign_all_slots
        ; 759D BNE loc_75A3
        bne loc_75A3
        ; 759F LDA <<-$10,X
        ldy #64
        lda (rRX),y
        ; 75A1 BEQ loc_75A7
        beq loc_75A7
loc_75A3:
        ; 75A3 STB <<3,X
        ldy #83
        lda rB
        sta (rRX),y
        ; 75A5 DEC <tmp_51
        dec tmp_51
loc_75A7:
        ; 75A7 LEAX <$40,X
        tax
        clc
        lda rRX
        adc #64
        sta rRX
        bcc L120_
        inc rRX+1
L120_:
        txa
        ; 75AA DEC <tmp_50
        dec tmp_50
        ; 75AC BEQ loc_75B5
        beq loc_75B5
        ; 75AE TST <tmp_51
        ldx tmp_51
        ; 75B0 BNE loc_759A
        bne loc_759A
loc_75B2:
        ; 75B2 INCB 
        inc rB
        ; 75B3 BRA loc_7594
        bra loc_7594
loc_75B5:
        ; 75B5 RTS 
        rts
enemy_slot_reset:
        ; 75B6 LDB #$20
        ldx #<($20)
        stx rB
        ; 75B8 STB <<5,X
        ldy #85
        lda rB
        sta (rRX),y
        ; 75BA ADDB #$10
        lda rB
        clc
        adc #<($10)
        sta rB
        ; 75BC STB <$16,X
        ldy #102
        lda rB
        sta (rRX),y
        ; 75BF INC <<-$10,X
        ldy #64
        lda (rRX),y
        inc a
        sta (rRX),y
        ; 75C1 INC <$10,X
        ldy #96
        lda (rRX),y
        inc a
        sta (rRX),y
        ; 75C4 LDD #$0000
        stz rB
        lda #>($0000)
        ; 75C7 STD <<-$0F,X
        ldy #65
        sta (rRX),y
        iny
        tax
        lda rB
        sta (rRX),y
        sax
        ; 75C9 STA <<-$0D,X
        ldy #67
        sta (rRX),y
        ; 75CB STD <<-2,X
        ldy #78
        sta (rRX),y
        iny
        tax
        lda rB
        sta (rRX),y
        sax
        ; 75CD STD ,X
        ldy #80
        sta (rRX),y
        iny
        tax
        lda rB
        sta (rRX),y
        sax
        ; 75CF STA <<8,X
        ldy #88
        sta (rRX),y
        ; 75D1 STA <$28,X
        ldy #120
        sta (rRX),y
        ; 75D4 CMPX #$31B0
        ldx rRX+1
        cpx #>($31B0-80)
        bne L121_
        ldx rRX
        cpx #<($31B0-80)
L121_:
        ; 75D7 BNE loc_75DB
        bne loc_75DB
        ; 75D9 LDA #$07
        lda #<($07)
loc_75DB:
        ; 75DB STA <<4,X
        ldy #84
        sta (rRX),y
        ; 75DD LDU #respawn_bytes_tbl
        ldx #<(respawn_bytes_tbl-80)
        stx rRU
        ldx #>(respawn_bytes_tbl-80)
        stx rRU+1
        ; 75E0 INC spawn_dir_cycle
        inc spawn_dir_cycle
        ; 75E3 LDA spawn_dir_cycle
        lda spawn_dir_cycle
        ; 75E6 ANDA #$03
        and #<($03)
        ; 75E8 LSLA 
        asl a
        ; 75E9 LDD A,U
        tax
        clc
        adc #81
        tay
        txa
        lda (rRU),y
        sta rB
        dey
        lda (rRU),y
        ; 75EB STD <<6,X
        ldy #86
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 75ED CLRA 
        cla
        ; 75EE INCA 
        inc a
        ; 75EF STA <<-3,X
        ldy #77
        sta (rRX),y
        ; 75F1 JMP set_anim_from_state
        jmp set_anim_from_state
init_spawner_records:
        ; 75F4 LDY #spawner_records
        ldx #<(spawner_records-80)
        stx rRY
        ldx #>(spawner_records-80)
        stx rRY+1
        ; 75F8 LDA <stage_x2
        lda stage_x2
        ; 75FA LDU #stage_door_ptr_tbl
        ldx #<(stage_door_ptr_tbl-80)
        stx rRU
        ldx #>(stage_door_ptr_tbl-80)
        stx rRU+1
        ; 75FD LDU A,U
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
        ; 75FF LDA #$02
        lda #<($02)
loc_7601:
        ; 7601 LDX ,U++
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
        bcc L122_
        inc rRU+1
L122_:
        txa
        ; 7603 STX <<3,Y
        ldy #84
        tax
        clc
        lda rRX
        adc #80
        sta (rRY),y
        dey
        lda rRX+1
        adc #0
        sta (rRY),y
        sax
        ; 7605 LDB ,U+
        ldy #80
        tax
        lda (rRU),y
        sta rB
        sax
        inc rRU
        bne L123_
        inc rRU+1
L123_:
        ; 7607 STB <<6,Y
        ldy #86
        tax
        lda rB
        sta (rRY),y
        sax
        ; 7609 LDX ,U++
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
        bcc L124_
        inc rRU+1
L124_:
        txa
        ; 760B STX <<7,Y
        ldy #88
        tax
        clc
        lda rRX
        adc #80
        sta (rRY),y
        dey
        lda rRX+1
        adc #0
        sta (rRY),y
        sax
        ; 760D LEAY <<$0B,Y
        tax
        clc
        lda rRY
        adc #11
        sta rRY
        bcc L125_
        inc rRY+1
L125_:
        txa
        ; 760F DECA 
        dec a
        ; 7610 BNE loc_7601
        jne loc_7601
        ; 7612 RTS 
        rts
player_frame_extra:
        ; 7613 JSR player_update
        jsr player_update
        ; 7616 JSR update_enemies
        jsr update_enemies
        ; 7619 JMP update_spawning
        jmp update_spawning
player_update:
        ; 761C LDX #pl_dead
        ldx #<(pl_dead-80)
        stx rRX
        ldx #>(pl_dead-80)
        stx rRX+1
        ; 761F INCA 
        inc a
        ; 7620 STA pl_upper_on
        sta pl_upper_on
        ; 7623 LDD #$0180
        ldx #<($0180)
        stx rB
        lda #>($0180)
        ; 7626 STD pl_item_walk_speed
        sta pl_item_walk_speed
        ldx rB
        stx pl_item_walk_speed+1
        ; 7629 JSR player_energy_and_item
        jsr player_energy_and_item
        ; 762C LDA <<-$0F,X
        ldy #65
        lda (rRX),y
        ; 762E CMPA #$03
        cmp #<($03)
        ; 7630 BNE loc_7650
        bne loc_7650
        ; 7632 LDA <<-7,X
        ldy #73
        lda (rRX),y
        ; 7634 ORA #$02
        ora #<($02)
        ; 7636 STA <<-7,X
        ldy #73
        sta (rRX),y
        ; 7638 STA pl_limb_attr
        sta pl_limb_attr
        ; 763B STA pl_upper_attr
        sta pl_upper_attr
        ; 763E LDB <frame_count_lo
        ldx frame_count_lo
        stx rB
        ; 7640 ANDB #$04
        tax
        lda rB
        and #<($04)
        sta rB
        sax
        ; 7642 BEQ loc_7650
        beq loc_7650
        ; 7644 LDA <<-7,X
        ldy #73
        lda (rRX),y
        ; 7646 ANDA #$FC
        and #<($FC)
        ; 7648 STA <<-7,X
        ldy #73
        sta (rRX),y
        ; 764A STA pl_limb_attr
        sta pl_limb_attr
        ; 764D STA pl_upper_attr
        sta pl_upper_attr
loc_7650:
        ; 7650 INCA 
        inc a
        ; 7651 STA pl_body_on
        sta pl_body_on
        ; 7654 STA pl_upper_on
        sta pl_upper_on
        ; 7657 LDA <stage_phase
        lda stage_phase
        ; 7659 BNE loc_76D3
        jne loc_76D3
        ; 765B LDA <flyby_state
        lda flyby_state
        ; 765D CMPA #$02
        cmp #<($02)
        ; 765F BEQ loc_76D3
        jeq loc_76D3
        ; 7661 LDA flyby_active
        lda flyby_active
        ; 7664 BNE flyby_move
        bne flyby_move
        ; 7666 LDA special_hit_count
        lda special_hit_count
        ; 7669 CMPA #$02
        cmp #<($02)
        ; 766B BNE loc_76D3
        jne loc_76D3
        ; 766D STA flyby_sprite
        sta flyby_sprite
        ; 7670 LDA #$10
        lda #<($10)
        ; 7672 STA boss_limb_x
        sta boss_limb_x
        ; 7675 LDA pl_y
        lda pl_y
        ; 7678 ADDA #$08
        clc
        adc #<($08)
        ; 767A STA boss_limb_y
        sta boss_limb_y
        ; 767D STA spr3300_y
        sta spr3300_y
        ; 7680 LDA #$80
        lda #<($80)
        ; 7682 STA spr32E0_attr
        sta spr32E0_attr
        ; 7685 STA spr3300_attr
        sta spr3300_attr
        ; 7688 LDA <stage_in_loop
        lda stage_in_loop
        ; 768A LDU #stage_flyby_code_tbl
        ldx #<(stage_flyby_code_tbl-80)
        stx rRU
        ldx #>(stage_flyby_code_tbl-80)
        stx rRU+1
        ; 768D LDB A,U
        tax
        clc
        adc #80
        tay
        txa
        lda (rRU),y
        sta rB
        ; 768F STB spr32E0_code
        ldx rB
        stx spr32E0_code
        ; 7692 LDA #$01
        lda #<($01)
        ; 7694 STA flyby_active
        sta flyby_active
        ; 7697 STA <flyby_state
        sta flyby_state
        ; 7699 LDD #$0405
        ldx #<($0405)
        stx rB
        lda #>($0405)
        ; 769C JSR post_task
        jsr post_task
        ; 769F JSR snd_sfx_15
        jsr snd_sfx_15
flyby_move:
        ; 76A2 LDD boss_limb_x
        ldx boss_limb_x+1
        stx rB
        lda boss_limb_x
        ; 76A5 CMPA #$E8
        cmp #<($E8)
        ; 76A7 BHI flyby_end
        beq L126_
        bcs flyby_end
L126_:
        ; 76A9 ADDD #$0140
        tax
        clc
        lda rB
        adc #<($0140)
        sta rB
        txa
        adc #>($0140)
        ; 76AC STD boss_limb_x
        sta boss_limb_x
        ldx rB
        stx boss_limb_x+1
        ; 76AF ADDA #$10
        clc
        adc #<($10)
        ; 76B1 STD spr3300_x
        sta spr3300_x
        ldx rB
        stx spr3300_x+1
        ; 76B4 BRA loc_76D3
        bra loc_76D3
flyby_end:
        ; 76B6 LDA #$02
        lda #<($02)
        ; 76B8 STA <flyby_state
        sta flyby_state
        ; 76BA CLRA 
        cla
        ; 76BB STA flyby_sprite
        sta flyby_sprite
        ; 76BE STA flyby_sprite2
        sta flyby_sprite2
        ; 76C1 STA boss_limb_x
        sta boss_limb_x
        ; 76C4 STA boss_limb_y
        sta boss_limb_y
        ; 76C7 STA spr32E0_code
        sta spr32E0_code
        ; 76CA STA spr32E0_attr
        sta spr32E0_attr
        ; 76CD STA flyby_active
        sta flyby_active
        ; 76D0 STA special_hit_count
        sta special_hit_count
loc_76D3:
        ; 76D3 RTS 
        rts
flyby_collect:
        ; 76D4 LDA spr3300_code
        lda spr3300_code
        ; 76D7 CMPA #$50
        cmp #<($50)
        ; 76D9 BEQ loc_76D3
        beq loc_76D3
        ; 76DB JSR snd_sfx_0d
        jsr snd_sfx_0d
        ; 76DE LDD #$4650
        ldx #<($4650)
        stx rB
        lda #>($4650)
        ; 76E1 STA spr32E0_code
        sta spr32E0_code
        ; 76E4 STB spr3300_code
        ldx rB
        stx spr3300_code
        ; 76E7 STB flyby_sprite2
        ldx rB
        stx flyby_sprite2
        ; 76EA LDD #$0407
        ldx #<($0407)
        stx rB
        lda #>($0407)
        ; 76ED JMP post_task
        jmp post_task
player_energy_and_item:
        ; 76F0 LDA clear_timer
        lda clear_timer
        ; 76F3 BNE energy_bar_draw
        bne energy_bar_draw
        ; 76F5 LDA <<-$0D,X
        ldy #67
        lda (rRX),y
        ; 76F7 BNE energy_bar_draw
        bne energy_bar_draw
        ; 76F9 LDA <<-$0F,X
        ldy #65
        lda (rRX),y
        ; 76FB CMPA #$03
        cmp #<($03)
        ; 76FD BNE energy_bar_draw
        bne energy_bar_draw
        ; 76FF STA <<-$0D,X
        ldy #67
        sta (rRX),y
        ; 7701 LDB <stage_x2
        ldx stage_x2
        stx rB
        ; 7703 LDY #stage_event_sound_tbl
        ldx #<(stage_event_sound_tbl-80)
        stx rRY
        ldx #>(stage_event_sound_tbl-80)
        stx rRY+1
        ; 7707 JSR [B,Y]
        lda rB
        clc
        adc #80
        tay
        lda (rRY),y
        sta rJ+1
        iny
        lda (rRY),y
        sta rJ
        jsr rcall_J
        ; 7709 BRA energy_bar_draw
        bra energy_bar_draw
energy_bar_draw:
        ; 770B LDB #$01
        ldx #<($01)
        stx rB
        ; 770D LDA <frame_count_lo
        lda frame_count_lo
        ; 770F ANDA #$08
        and #<($08)
        ; 7711 BEQ loc_7715
        beq loc_7715
        ; 7713 LDB #$00
        stz rB
loc_7715:
        ; 7715 LDA <<-$0F,X
        ldy #65
        lda (rRX),y
        ; 7717 BEQ player_item_check
        beq player_item_check
        ; 7719 LDA <<-$0F,X
        ldy #65
        lda (rRX),y
        ; 771B CMPA #$04
        cmp #<($04)
        ; 771D BEQ loc_773A
        beq loc_773A
        ; 771F STA <tmp_51
        sta tmp_51
        ; 7721 LDY #vram_3E23
        ldx #<(vram_3E23-80)
        stx rRY
        ldx #>(vram_3E23-80)
        stx rRY+1
loc_7725:
        ; 7725 LEAY <-$20,Y
        tax
        sec
        lda rRY
        sbc #32
        sta rRY
        bcs L127_
        dec rRY+1
L127_:
        txa
        ; 7728 DEC <tmp_51
        dec tmp_51
        ; 772A BEQ loc_7734
        beq loc_7734
        ; 772C LDA #$01
        lda #<($01)
        ; 772E STA >-$400,Y
        ldy #80
        jsr vput4Y
        ; 7732 BRA loc_7725
        bra loc_7725
loc_7734:
        ; 7734 STB >-$400,Y
        ldy #80
        tax
        lda rB
        phx
        jsr vput4Y
        plx
        sax
        ; 7738 BRA player_item_check
        bra player_item_check
loc_773A:
        ; 773A LDA #$01
        lda #<($01)
        ; 773C STA cram_39C3
        ldx #<(cram_39C3)
        stx rP
        ldx #>(cram_39C3)
        stx rP+1
        cly
        jsr vputP
player_item_check:
        ; 773F LDA <<-$0E,X
        ldy #66
        lda (rRX),y
        ; 7741 BEQ loc_774C
        beq loc_774C
        ; 7743 CMPA #$6F
        cmp #<($6F)
        ; 7745 BNE loc_7749
        bne loc_7749
        ; 7747 INC <<6,X
        ldy #86
        lda (rRX),y
        inc a
        sta (rRX),y
loc_7749:
        ; 7749 JMP player_step_with_item
        jmp player_step_with_item
loc_774C:
        ; 774C LDA <<-1,X
        ldy #79
        lda (rRX),y
        ; 774E BNE item_object_update
        bne item_object_update
        ; 7750 CLRA 
        cla
        ; 7751 STA item_on
        sta item_on
        ; 7754 STA item_x
        sta item_x
        ; 7757 STA item_y
        sta item_y
        ; 775A JMP item_done
        jmp item_done
item_object_update:
        ; 775D PSHS X
        ldx rRX
        phx
        ldx rRX+1
        phx
        ; 775F LDX #item_vel_y
        ldx #<(item_vel_y-80)
        stx rRX
        ldx #>(item_vel_y-80)
        stx rRX+1
        ; 7762 LDA item_phase
        lda item_phase
        ; 7765 CMPA #$01
        cmp #<($01)
        ; 7767 BEQ item_launch
        beq item_launch
        ; 7769 CMPA #$03
        cmp #<($03)
        ; 776B BEQ item_launch
        beq item_launch
        ; 776D LDA item_mode
        lda item_mode
        ; 7770 CMPA #$01
        cmp #<($01)
        ; 7772 LBEQ item_thrown_move
        jeq item_thrown_move
        ; 7776 BRA item_fly
        jmp item_fly
item_launch:
        ; 7778 LDA pl_floor_y
        lda pl_floor_y
        ; 777B CMPA #$A0
        cmp #<($A0)
        ; 777D BNE loc_7784
        bne loc_7784
        ; 777F LDD #$0500
        stz rB
        lda #>($0500)
        ; 7782 BRA loc_7787
        bra loc_7787
loc_7784:
        ; 7784 LDD #$0600
        stz rB
        lda #>($0600)
loc_7787:
        ; 7787 STD ,X
        ldy #80
        sta (rRX),y
        iny
        tax
        lda rB
        sta (rRX),y
        sax
        ; 7789 STA <<-$10,X
        ldy #64
        sta (rRX),y
        ; 778B LDA item_phase
        lda item_phase
        ; 778E CMPA #$03
        cmp #<($03)
        ; 7790 BEQ loc_779B
        beq loc_779B
        ; 7792 LDD last_hit_xy
        ldx last_hit_xy+1
        stx rB
        lda last_hit_xy
        ; 7795 STA item_x
        sta item_x
        ; 7798 STB item_y
        ldx rB
        stx item_y
loc_779B:
        ; 779B LDA item_type
        lda item_type
        ; 779E CMPA #$02
        cmp #<($02)
        ; 77A0 BEQ loc_77A6
        beq loc_77A6
        ; 77A2 CMPA #$03
        cmp #<($03)
        ; 77A4 BNE item_launch_type
        bne item_launch_type
loc_77A6:
        ; 77A6 LDA pl_x
        lda pl_x
        ; 77A9 LDB pl_y
        ldx pl_y
        stx rB
        ; 77AC STA item_x
        sta item_x
        ; 77AF STB item_y
        ldx rB
        stx item_y
item_launch_type:
        ; 77B2 LDA pl_facing
        lda pl_facing
        ; 77B5 STA <<4,X
        ldy #84
        sta (rRX),y
        ; 77B7 LDA item_type
        lda item_type
        ; 77BA BEQ loc_77C0
        beq loc_77C0
        ; 77BC CMPA #$04
        cmp #<($04)
        ; 77BE BNE loc_77C5
        bne loc_77C5
loc_77C0:
        ; 77C0 LDA #$01
        lda #<($01)
        ; 77C2 STA item_type
        sta item_type
loc_77C5:
        ; 77C5 LDA item_type
        lda item_type
        ; 77C8 LDU #item_code_tbl
        ldx #<(item_code_tbl-80)
        stx rRU
        ldx #>(item_code_tbl-80)
        stx rRU+1
        ; 77CB LDB A,U
        tax
        clc
        adc #80
        tay
        txa
        lda (rRU),y
        sta rB
        ; 77CD STB item_code
        ldx rB
        stx item_code
        ; 77D0 LDA item_phase
        lda item_phase
        ; 77D3 CMPA #$01
        cmp #<($01)
        ; 77D5 BEQ loc_77E3
        beq loc_77E3
        ; 77D7 JSR snd_sfx_06
        jsr snd_sfx_06
        ; 77DA INC pl_walk_start
        inc pl_walk_start
        ; 77DD CLR orbit_started
        stz orbit_started
        ; 77E0 CLR item_mode
        stz item_mode
loc_77E3:
        ; 77E3 INC item_phase
        inc item_phase
item_fly:
        ; 77E6 LDD <<-$0A,X
        ldy #71
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 77E8 CMPA #$F0
        cmp #<($F0)
        ; 77EA BCS loc_77EE
        bcc loc_77EE
        ; 77EC CLR <<-$10,X
        ldy #64
        tax
        cla
        sta (rRX),y
        sax
loc_77EE:
        ; 77EE ADDA ,X
        ldy #80
        clc
        adc (rRX),y
        ; 77F0 STD <<-$0A,X
        ldy #70
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 77F2 LDD ,X
        ldy #81
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 77F4 SUBD #$0030
        tax
        sec
        lda rB
        sbc #<($0030)
        sta rB
        txa
        sbc #>($0030)
        ; 77F7 STD ,X
        ldy #80
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 77F9 LDA item_phase
        lda item_phase
        ; 77FC CMPA #$04
        cmp #<($04)
        ; 77FE BEQ loc_7810
        beq loc_7810
        ; 7800 LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 7802 LDB <<4,X
        ldy #84
        tax
        lda (rRX),y
        sta rB
        sax
        ; 7804 BEQ loc_780A
        beq loc_780A
        ; 7806 ADDA #$01
        clc
        adc #<($01)
        ; 7808 BRA loc_780C
        bra loc_780C
loc_780A:
        ; 780A SUBA #$01
        sec
        sbc #<($01)
loc_780C:
        ; 780C STA <<-$0C,X
        ldy #68
        sta (rRX),y
        ; 780E BRA loc_782C
        bra loc_782C
loc_7810:
        ; 7810 LDB <<4,X
        ldy #84
        lda (rRX),y
        sta rB
        ; 7812 BEQ loc_781B
        beq loc_781B
        ; 7814 LDD <<-$0C,X
        ldy #69
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 7816 ADDD #$0200
        tax
        clc
        lda rB
        adc #<($0200)
        sta rB
        txa
        adc #>($0200)
        ; 7819 BRA loc_7820
        bra loc_7820
loc_781B:
        ; 781B LDD <<-$0C,X
        ldy #69
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 781D SUBD #$0200
        tax
        sec
        lda rB
        sbc #<($0200)
        sta rB
        txa
        sbc #>($0200)
loc_7820:
        ; 7820 STD <<-$0C,X
        ldy #68
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 7822 LDA item_type
        lda item_type
        ; 7825 CMPA #$02
        cmp #<($02)
        ; 7827 BNE loc_782C
        bne loc_782C
        ; 7829 CLR shot2_on
        stz shot2_on
loc_782C:
        ; 782C LDA #$80
        lda #<($80)
        ; 782E STA <<-7,X
        ldy #73
        sta (rRX),y
        ; 7830 LDB <frame_count_lo
        ldx frame_count_lo
        stx rB
        ; 7832 ANDB #$03
        lda rB
        and #<($03)
        sta rB
        ; 7834 BNE item_offscreen_check
        bne item_offscreen_check
        ; 7836 LDA #$82
        lda #<($82)
        ; 7838 STA <<-7,X
        ldy #73
        sta (rRX),y
        ; 783A BRA item_offscreen_check
        bra item_offscreen_check
item_thrown_move:
        ; 783C LDB item_throw_timer
        ldx item_throw_timer
        stx rB
        ; 783F BNE loc_7849
        bne loc_7849
        ; 7841 CLR pl_item_timer
        stz pl_item_timer
        ; 7844 LDA #$03
        lda #<($03)
        ; 7846 STA item_phase
        sta item_phase
loc_7849:
        ; 7849 LDB pl_facing
        ldx pl_facing
        stx rB
        ; 784C BNE loc_7855
        bne loc_7855
        ; 784E LDD <<-$0C,X
        ldy #69
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 7850 ADDD #$0480
        tax
        clc
        lda rB
        adc #<($0480)
        sta rB
        txa
        adc #>($0480)
        ; 7853 BRA loc_785A
        bra loc_785A
loc_7855:
        ; 7855 LDD <<-$0C,X
        ldy #69
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 7857 SUBD #$0480
        tax
        sec
        lda rB
        sbc #<($0480)
        sta rB
        txa
        sbc #>($0480)
loc_785A:
        ; 785A STD <<-$0C,X
        ldy #68
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 785C LDA #$02
        lda #<($02)
        ; 785E STA hit_test_mode
        sta hit_test_mode
        ; 7861 PSHS X
        ldx rRX
        phx
        ldx rRX+1
        phx
        ; 7863 LDA #$02
        lda #<($02)
        ; 7865 STA attack_source
        sta attack_source
        ; 7868 JSR attack_test_enemies
        jsr attack_test_enemies
        ; 786B PULS X
        plx
        stx rRX+1
        plx
        stx rRX
item_offscreen_check:
        ; 786D LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 786F CMPA #$F8
        cmp #<($F8)
        ; 7871 BHI item_lost
        beq L128_
        bcs item_lost
L128_:
        ; 7873 CMPA #$08
        cmp #<($08)
        ; 7875 BCS item_lost
        bcc item_lost
        ; 7877 LDA <<-$0A,X
        ldy #70
        lda (rRX),y
        ; 7879 CMPA #$10
        cmp #<($10)
        ; 787B BHI item_catch_test
        beq L129_
        bcs item_catch_test
L129_:
item_lost:
        ; 787D INC item_type
        inc item_type
        ; 7880 CLRA 
        cla
        ; 7881 CLRB 
        stz rB
        ; 7882 STA <<-$10,X
        ldy #64
        sta (rRX),y
        ; 7884 STD <<-$0C,X
        ldy #68
        sta (rRX),y
        iny
        tax
        lda rB
        sta (rRX),y
        sax
        ; 7886 STD <<-$0A,X
        ldy #70
        sta (rRX),y
        iny
        tax
        lda rB
        sta (rRX),y
        sax
        ; 7888 STA item_phase
        sta item_phase
        ; 788B STA pl_item_timer
        sta pl_item_timer
        ; 788E STA item_mode
        sta item_mode
item_catch_test:
        ; 7891 PULS X
        plx
        stx rRX+1
        plx
        stx rRX
        ; 7893 LDU #item_vel_y
        ldx #<(item_vel_y-80)
        stx rRU
        ldx #>(item_vel_y-80)
        stx rRU+1
        ; 7896 LDA ,U
        ldy #80
        lda (rRU),y
        ; 7898 BPL item_done
        bpl item_done
        ; 789A LDA <<-$0C,U
        ldy #68
        lda (rRU),y
        ; 789C SUBA <<-$0C,X
        ldy #68
        sec
        sbc (rRX),y
        ; 789E ADDA #$0D
        clc
        adc #<($0D)
        ; 78A0 CMPA #$1A
        cmp #<($1A)
        ; 78A2 BCS loc_78A6
        bcc loc_78A6
        ; 78A4 BRA item_done
        bra item_done
loc_78A6:
        ; 78A6 LDA <<-$0A,U
        ldy #70
        lda (rRU),y
        ; 78A8 SUBA <<-$0A,X
        ldy #70
        sec
        sbc (rRX),y
        ; 78AA ADDA #$0D
        clc
        adc #<($0D)
        ; 78AC CMPA #$1A
        cmp #<($1A)
        ; 78AE BHI item_done
        beq L130_
        bcs item_done
L130_:
        ; 78B0 LDA item_type
        lda item_type
        ; 78B3 CMPA #$02
        cmp #<($02)
        ; 78B5 BNE loc_78C9
        bne loc_78C9
        ; 78B7 LDA <<$0A,X
        ldy #90
        lda (rRX),y
        ; 78B9 CMPA #$0A
        cmp #<($0A)
        ; 78BB BNE loc_78C9
        bne loc_78C9
        ; 78BD CLR contact_lock
        stz contact_lock
        ; 78C0 LDD #$0F07
        ldx #<($0F07)
        stx rB
        lda #>($0F07)
        ; 78C3 STA pl_body_code
        sta pl_body_code
        ; 78C6 STB pl_upper_code
        ldx rB
        stx pl_upper_code
loc_78C9:
        ; 78C9 LDA item_type
        lda item_type
        ; 78CC CMPA #$01
        cmp #<($01)
        ; 78CE BNE loc_78E0
        bne loc_78E0
        ; 78D0 LDA #$90
        lda #<($90)
        ; 78D2 STA <<-$0E,X
        ldy #66
        sta (rRX),y
        ; 78D4 LDA item_throw_timer
        lda item_throw_timer
        ; 78D7 BNE loc_78E4
        bne loc_78E4
        ; 78D9 LDA #$90
        lda #<($90)
        ; 78DB STA item_throw_timer
        sta item_throw_timer
        ; 78DE BRA loc_78E4
        bra loc_78E4
loc_78E0:
        ; 78E0 LDA #$60
        lda #<($60)
        ; 78E2 STA <<-$0E,X
        ldy #66
        sta (rRX),y
loc_78E4:
        ; 78E4 CLRA 
        cla
        ; 78E5 CLRB 
        stz rB
        ; 78E6 STA <<-1,X
        ldy #79
        sta (rRX),y
        ; 78E8 STA shot_fire_req
        sta shot_fire_req
        ; 78EB STA item_on
        sta item_on
        ; 78EE STA item_mode
        sta item_mode
        ; 78F1 JSR snd_sfx_0b
        jsr snd_sfx_0b
item_done:
        ; 78F4 LDA item_type
        lda item_type
        ; 78F7 CMPA #$02
        cmp #<($02)
        ; 78F9 BEQ loc_790D
        beq loc_790D
        ; 78FB LDA <<$0A,X
        ldy #90
        lda (rRX),y
        ; 78FD BNE loc_790D
        bne loc_790D
        ; 78FF LDD #$0300
        stz rB
        lda #>($0300)
        ; 7902 STD <<$0C,X
        ldy #92
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 7904 LDD #$0580
        ldx #<($0580)
        stx rB
        lda #>($0580)
        ; 7907 STD <<$0E,X
        ldy #94
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 7909 LDA <<-$0A,X
        ldy #70
        lda (rRX),y
        ; 790B STA <<$0B,X
        ldy #91
        sta (rRX),y
loc_790D:
        ; 790D JMP player_step
        jmp player_step
attack_test_foot:
        ; 7910 LDA #$01
        lda #<($01)
        ; 7912 STA hit_test_mode
        sta hit_test_mode
attack_test_enemies:
        ; 7915 LDA <round_end_flag
        lda round_end_flag
        ; 7917 BEQ loc_791A
        beq loc_791A
        ; 7919 RTS 
        rts
loc_791A:
        ; 791A LDX #pl_dead
        ldx #<(pl_dead-80)
        stx rRX
        ldx #>(pl_dead-80)
        stx rRX+1
        ; 791D LDA <boss_round
        lda boss_round
        ; 791F BNE loc_7925
        bne loc_7925
        ; 7921 LDA #$11
        lda #<($11)
        ; 7923 BRA loc_7927
        bra loc_7927
loc_7925:
        ; 7925 LDA #$06
        lda #<($06)
loc_7927:
        ; 7927 STA <tmp_50
        sta tmp_50
        ; 7929 CLR <tmp_52
        stz tmp_52
        ; 792B LDU #enemy_ix
        ldx #<(enemy_ix-80)
        stx rRU
        ldx #>(enemy_ix-80)
        stx rRU+1
        ; 792E LDA hit_test_mode
        lda hit_test_mode
        ; 7931 CMPA #$02
        cmp #<($02)
        ; 7933 BEQ loc_7939
        beq loc_7939
        ; 7935 LDA <<-$0E,X
        ldy #66
        lda (rRX),y
        ; 7937 BEQ loc_793F
        beq loc_793F
loc_7939:
        ; 7939 LDY #item_vel_y
        ldx #<(item_vel_y-80)
        stx rRY
        ldx #>(item_vel_y-80)
        stx rRY+1
        ; 793D BRA item_scan_loop
        bra item_scan_loop
loc_793F:
        ; 793F LDA item_mode
        lda item_mode
        ; 7942 CMPA #$01
        cmp #<($01)
        ; 7944 BEQ loc_7939
        beq loc_7939
        ; 7946 LDY #spr3140_ix
        ldx #<(spr3140_ix-80)
        stx rRY
        ldx #>(spr3140_ix-80)
        stx rRY+1
foot_scan_loop:
        ; 794A LDA <<-$0C,U
        ldy #68
        lda (rRU),y
        ; 794C SUBA <<-$0C,Y
        ldy #68
        sec
        sbc (rRY),y
        ; 794E ADDA #$0E
        clc
        adc #<($0E)
        ; 7950 CMPA #$1C
        cmp #<($1C)
        ; 7952 BCS loc_7956
        bcc loc_7956
        ; 7954 BRA loc_7962
        bra loc_7962
loc_7956:
        ; 7956 LDA <<-$0A,Y
        ldy #70
        lda (rRY),y
        ; 7958 SUBA #$08
        sec
        sbc #<($08)
        ; 795A SUBA <<-$0A,U
        ldy #70
        sec
        sbc (rRU),y
        ; 795C ADDA #$08
        clc
        adc #<($08)
        ; 795E CMPA #$10
        cmp #<($10)
        ; 7960 BCS loc_7972
        bcc loc_7972
loc_7962:
        ; 7962 LEAU <$20,U
        tax
        clc
        lda rRU
        adc #32
        sta rRU
        bcc L131_
        inc rRU+1
L131_:
        txa
        ; 7965 DEC <tmp_50
        dec tmp_50
        ; 7967 BNE foot_scan_loop
        bne foot_scan_loop
        ; 7969 CLR <tmp_51
        stz tmp_51
        ; 796B LDA <boss_round
        lda boss_round
        ; 796D LBNE boss_hit_test
        jne boss_hit_test
        ; 7971 RTS 
        rts
loc_7972:
        ; 7972 LDA <<-$10,U
        ldy #64
        lda (rRU),y
        ; 7974 BEQ loc_7962
        beq loc_7962
        ; 7976 LDA <<-$0F,U
        ldy #65
        lda (rRU),y
        ; 7978 CMPA #$07
        cmp #<($07)
        ; 797A BEQ loc_7962
        beq loc_7962
        ; 797C LDA <<8,U
        ldy #88
        lda (rRU),y
        ; 797E BITA #$C0
        bit #<($C0)
        ; 7980 BNE loc_7962
        bne loc_7962
        ; 7982 BRA foot_hit
        jmp foot_hit
item_scan_loop:
        ; 7984 LDA <<-$0C,U
        ldy #68
        lda (rRU),y
        ; 7986 SUBA <<-$0C,Y
        ldy #68
        sec
        sbc (rRY),y
        ; 7988 ADDA #$0E
        clc
        adc #<($0E)
        ; 798A CMPA #$1C
        cmp #<($1C)
        ; 798C BCS loc_7990
        bcc loc_7990
        ; 798E BRA loc_799A
        bra loc_799A
loc_7990:
        ; 7990 LDA <<-$0A,U
        ldy #70
        lda (rRU),y
        ; 7992 SUBA <<-$0A,Y
        ldy #70
        sec
        sbc (rRY),y
        ; 7994 ADDA #$0E
        clc
        adc #<($0E)
        ; 7996 CMPA #$1C
        cmp #<($1C)
        ; 7998 BCS loc_79AA
        bcc loc_79AA
loc_799A:
        ; 799A LEAU <$20,U
        tax
        clc
        lda rRU
        adc #32
        sta rRU
        bcc L132_
        inc rRU+1
L132_:
        txa
        ; 799D DEC <tmp_50
        dec tmp_50
        ; 799F BNE item_scan_loop
        bne item_scan_loop
        ; 79A1 CLR <tmp_51
        stz tmp_51
        ; 79A3 LDA <boss_round
        lda boss_round
        ; 79A5 LBNE boss_hit_test
        jne boss_hit_test
        ; 79A9 RTS 
        rts
loc_79AA:
        ; 79AA LDA <<-$10,U
        ldy #64
        lda (rRU),y
        ; 79AC BEQ loc_799A
        beq loc_799A
        ; 79AE LDA <<-$0F,U
        ldy #65
        lda (rRU),y
        ; 79B0 CMPA #$07
        cmp #<($07)
        ; 79B2 BEQ loc_799A
        beq loc_799A
        ; 79B4 LDA <<8,U
        ldy #88
        lda (rRU),y
        ; 79B6 BITA #$C0
        bit #<($C0)
        ; 79B8 BNE loc_799A
        bne loc_799A
item_hit:
        ; 79BA LDB <<3,X
        ldy #83
        tax
        lda (rRX),y
        sta rB
        sax
        ; 79BC BEQ hit_apply
        beq hit_apply
        ; 79BE INC <tmp_52
        inc tmp_52
        ; 79C0 LDB flyby_active
        ldx flyby_active
        stx rB
        ; 79C3 BEQ loc_79D7
        beq loc_79D7
        ; 79C5 LEAU ,U
        ; 79C7 CMPU #$32F0
        ldx rRU+1
        cpx #>($32F0-80)
        bne L133_
        ldx rRU
        cpx #<($32F0-80)
L133_:
        ; 79CB LBEQ flyby_collect
        jeq flyby_collect
        ; 79CF CMPU #$3310
        ldx rRU+1
        cpx #>($3310-80)
        bne L134_
        ldx rRU
        cpx #<($3310-80)
L134_:
        ; 79D3 LBEQ flyby_collect
        jeq flyby_collect
loc_79D7:
        ; 79D7 JMP hit_apply_item
        jmp hit_apply_item
foot_hit:
        ; 79DA LDB flyby_active
        ldx flyby_active
        stx rB
        ; 79DD BEQ loc_79F1
        beq loc_79F1
        ; 79DF LEAU ,U
        ; 79E1 CMPU #$32F0
        ldx rRU+1
        cpx #>($32F0-80)
        bne L135_
        ldx rRU
        cpx #<($32F0-80)
L135_:
        ; 79E5 LBEQ flyby_collect
        jeq flyby_collect
        ; 79E9 CMPU #$3310
        ldx rRU+1
        cpx #>($3310-80)
        bne L136_
        ldx rRU
        cpx #<($3310-80)
L136_:
        ; 79ED LBEQ flyby_collect
        jeq flyby_collect
loc_79F1:
        ; 79F1 LDB <<3,X
        ldy #83
        tax
        lda (rRX),y
        sta rB
        sax
        ; 79F3 BEQ hit_apply
        beq hit_apply
        ; 79F5 INC <tmp_52
        inc tmp_52
hit_apply:
        ; 79F7 LDB <<-$0E,X
        ldy #66
        tax
        lda (rRX),y
        sta rB
        sax
        ; 79F9 BNE hit_apply_item
        jne hit_apply_item
        ; 79FB LDB <<-1,X
        ldy #79
        tax
        lda (rRX),y
        sta rB
        sax
        ; 79FD BNE loc_7A20
        bne loc_7A20
        ; 79FF LDB <boss_round
        ldx boss_round
        stx rB
        ; 7A01 BNE loc_7A09
        bne loc_7A09
        ; 7A03 LDB <tmp_50
        ldx tmp_50
        stx rB
        ; 7A05 CMPB #$06
        ldx rB
        cpx #<($06)
        ; 7A07 BLS loc_7A20
        bcc loc_7A20
        beq loc_7A20
loc_7A09:
        ; 7A09 LEAU ,U
        ; 7A0B CMPU #$31B0
        ldx rRU+1
        cpx #>($31B0-80)
        bne L137_
        ldx rRU
        cpx #<($31B0-80)
L137_:
        ; 7A0F BEQ loc_7A17
        beq loc_7A17
        ; 7A11 CMPU #$31D0
        ldx rRU+1
        cpx #>($31D0-80)
        bne L138_
        ldx rRU
        cpx #<($31D0-80)
L138_:
        ; 7A15 BNE loc_7A20
        bne loc_7A20
loc_7A17:
        ; 7A17 LDB #$01
        ldx #<($01)
        stx rB
        ; 7A19 STB <<-1,X
        ldy #79
        tax
        lda rB
        sta (rRX),y
        sax
        ; 7A1B INC special_hit_count
        inc special_hit_count
        ; 7A1E BRA loc_7A2C
        bra loc_7A2C
loc_7A20:
        ; 7A20 LDB <<-$0E,X
        ldy #66
        tax
        lda (rRX),y
        sta rB
        sax
        ; 7A22 BNE loc_7A2C
        bne loc_7A2C
        ; 7A24 LDB item_throw_timer
        ldx item_throw_timer
        stx rB
        ; 7A27 BNE loc_7A2C
        bne loc_7A2C
        ; 7A29 CLR special_hit_count
        stz special_hit_count
loc_7A2C:
        ; 7A2C LDB <<-3,X
        ldy #77
        tax
        lda (rRX),y
        sta rB
        sax
        ; 7A2E BNE loc_7A34
        bne loc_7A34
        ; 7A30 ORA #$90
        ora #<($90)
        ; 7A32 BRA loc_7A36
        bra loc_7A36
loc_7A34:
        ; 7A34 ORA #$B0
        ora #<($B0)
loc_7A36:
        ; 7A36 STA <<8,U
        ldy #88
        sta (rRU),y
        ; 7A38 LDB <<3,X
        ldy #83
        lda (rRX),y
        sta rB
        ; 7A3A BEQ loc_7A3E
        beq loc_7A3E
        ; 7A3C INC <tmp_52
        inc tmp_52
loc_7A3E:
        ; 7A3E LDA combo_timer
        lda combo_timer
        ; 7A41 BNE loc_7A4D
        bne loc_7A4D
        ; 7A43 LDA #$10
        lda #<($10)
        ; 7A45 STA combo_timer
        sta combo_timer
        ; 7A48 CLR combo_hit
        stz combo_hit
        ; 7A4B BRA loc_7A52
        bra loc_7A52
loc_7A4D:
        ; 7A4D LDA #$01
        lda #<($01)
        ; 7A4F STA combo_hit
        sta combo_hit
loc_7A52:
        ; 7A52 PSHS U
        ldx rRU
        phx
        ldx rRU+1
        phx
        ; 7A54 JSR snd_sfx_0d
        jsr snd_sfx_0d
        ; 7A57 PULS U
        plx
        stx rRU+1
        plx
        stx rRU
        ; 7A59 BRA hit_score_popup
        bra hit_score_popup
hit_apply_item:
        ; 7A5B LDB <<-3,X
        ldy #77
        tax
        lda (rRX),y
        sta rB
        sax
        ; 7A5D BNE loc_7A6D
        bne loc_7A6D
        ; 7A5F LDB <hit_dir_unused
        ldx hit_dir_unused
        stx rB
        ; 7A61 BMI loc_7A67
        bmi loc_7A67
        ; 7A63 ORA #$50
        ora #<($50)
        ; 7A65 BRA loc_7A69
        bra loc_7A69
loc_7A67:
        ; 7A67 ORA #$40
        ora #<($40)
loc_7A69:
        ; 7A69 STA <<8,U
        ldy #88
        sta (rRU),y
        ; 7A6B BRA hit_score_popup
        bra hit_score_popup
loc_7A6D:
        ; 7A6D LDB <hit_dir_unused
        ldx hit_dir_unused
        stx rB
        ; 7A6F BMI loc_7A75
        bmi loc_7A75
        ; 7A71 ORA #$70
        ora #<($70)
        ; 7A73 BRA loc_7A77
        bra loc_7A77
loc_7A75:
        ; 7A75 ORA #$60
        ora #<($60)
loc_7A77:
        ; 7A77 STA <<8,U
        ldy #88
        sta (rRU),y
        ; 7A79 PSHS U
        ldx rRU
        phx
        ldx rRU+1
        phx
        ; 7A7B JSR snd_sfx_07_b
        jsr snd_sfx_07_b
        ; 7A7E PULS U
        plx
        stx rRU+1
        plx
        stx rRU
hit_score_popup:
        ; 7A80 LDA <<-$0C,U
        ldy #68
        lda (rRU),y
        ; 7A82 LDB <<-$0A,U
        ldy #70
        tax
        lda (rRU),y
        sta rB
        sax
        ; 7A84 STD last_hit_xy
        sta last_hit_xy
        ldx rB
        stx last_hit_xy+1
        ; 7A87 ADDB #$10
        tax
        lda rB
        clc
        adc #<($10)
        sta rB
        sax
        ; 7A89 TFR D,U
        tax
        sec
        lda rB
        sbc #80
        sta rRU
        txa
        sbc #0
        sta rRU+1
        ; 7A8B LDA #$01
        lda #<($01)
        ; 7A8D LDB <tmp_52
        ldx tmp_52
        stx rB
        ; 7A8F BEQ loc_7A93
        beq loc_7A93
        ; 7A91 LDA #$04
        lda #<($04)
loc_7A93:
        ; 7A93 LDB item_mode
        ldx item_mode
        stx rB
        ; 7A96 CMPB #$01
        ldx rB
        cpx #<($01)
        ; 7A98 BEQ award_points_at
        beq award_points_at
        ; 7A9A LDB combo_hit
        ldx combo_hit
        stx rB
        ; 7A9D BEQ award_points_at
        beq award_points_at
        ; 7A9F LDA #$06
        lda #<($06)
award_points_at:
        ; 7AA0 STA <popup_points_index
        sta popup_points_index
        ; 7AA1 LDB hurry_active
        ldx hurry_active
        stx rB
        ; 7AA2 BNE loc_7B02
        jne loc_7B02
        ; 7AA3 PSHS A
        pha
        ; 7AA4 LDY #popup_score_sprite
        ldx #<(popup_score_sprite-80)
        stx rRY
        ldx #>(popup_score_sprite-80)
        stx rRY+1
        ; 7AAE LDA combo_hit
        lda combo_hit
        ; 7AB1 BNE loc_7ABB
        bne loc_7ABB
        ; 7AB3 LDA ,Y
        ldy #80
        lda (rRY),y
        ; 7AB5 BEQ loc_7ABB
        beq loc_7ABB
        ; 7AB7 PULS B
        plx
        stx rB
        ; 7AB9 BRA loc_7B02
        jmp loc_7B02
loc_7ABB:
        ; 7ABB INC ,Y
        ldy #80
        lda (rRY),y
        inc a
        sta (rRY),y
        ; 7ABD TFR U,D
        clc
        lda rRU
        adc #80
        sta rB
        lda rRU+1
        adc #0
        ; 7ABF STA <<4,Y
        ldy #84
        sta (rRY),y
        ; 7AC1 STB <<6,Y
        ldy #86
        tax
        lda rB
        sta (rRY),y
        sax
        ; 7AC3 STD <popup_xy
        sta popup_xy
        ldx rB
        stx popup_xy+1
        ; 7AC5 PULS B
        plx
        stx rB
        ; 7AC7 TFR B,A
        lda rB
        ; 7AC9 LDU #popup_code_tbl
        ldx #<(popup_code_tbl-80)
        stx rRU
        ldx #>(popup_code_tbl-80)
        stx rRU+1
        ; 7ACC LDA A,U
        tax
        clc
        adc #80
        tay
        txa
        lda (rRU),y
        ; 7ACE STA <<8,Y
        ldy #88
        sta (rRY),y
        ; 7AD0 LDA #$80
        lda #<($80)
        ; 7AD2 STA <<9,Y
        ldy #89
        sta (rRY),y
        ; 7AD4 LDA #$20
        lda #<($20)
        ; 7AD6 STA <$12,Y
        ldy #98
        sta (rRY),y
        ; 7AD9 STB <popup_points_index
        ldx rB
        stx popup_points_index
        ; 7ADB LDA hurry_active
        lda hurry_active
        ; 7ADE BNE loc_7B02
        bne loc_7B02
        ; 7AE0 LDY #popup_fx_sprite
        ldx #<(popup_fx_sprite-80)
        stx rRY
        ldx #>(popup_fx_sprite-80)
        stx rRY+1
        ; 7AE4 INC ,Y
        ldy #80
        lda (rRY),y
        inc a
        sta (rRY),y
        ; 7AE6 LDA #$20
        lda #<($20)
        ; 7AE8 STA <$12,Y
        ldy #98
        sta (rRY),y
        ; 7AEB LDD <popup_xy
        ldx popup_xy+1
        stx rB
        lda popup_xy
        ; 7AED SUBB #$08
        tax
        lda rB
        sec
        sbc #<($08)
        sta rB
        sax
        ; 7AEF STB <<6,Y
        ldy #86
        tax
        lda rB
        sta (rRY),y
        sax
        ; 7AF1 LDB <<-3,X
        ldy #77
        tax
        lda (rRX),y
        sta rB
        sax
        ; 7AF3 BNE loc_7AF9
        bne loc_7AF9
        ; 7AF5 ADDA #$05
        clc
        adc #<($05)
        ; 7AF7 BRA loc_7AFB
        bra loc_7AFB
loc_7AF9:
        ; 7AF9 SUBA #$05
        sec
        sbc #<($05)
loc_7AFB:
        ; 7AFB STA <<4,Y
        ldy #84
        sta (rRY),y
        ; 7AFD LDD #$2880
        ldx #<($2880)
        stx rB
        lda #>($2880)
        ; 7B00 STD <<8,Y
        ldy #88
        sta (rRY),y
        iny
        lda rB
        sta (rRY),y
loc_7B02:
        ; 7B02 LDB <popup_points_index
        ldx popup_points_index
        stx rB
        ; 7B04 INCB 
        inc rB
        ; 7B05 LDA #$04
        lda #<($04)
        ; 7B07 JSR post_task
        jsr post_task
        ; 7B0A CLR combo_hit
        stz combo_hit
        ; 7B0D RTS 
        rts
damage_popup:
        ; 7B0E LDA <<-$0F,X
        ldy #65
        lda (rRX),y
        ; 7B10 CMPA #$04
        cmp #<($04)
        ; 7B12 BEQ loc_7B37
        beq loc_7B37
        ; 7B14 LDB hurry_active
        ldx hurry_active
        stx rB
        ; 7B17 BNE loc_7B37
        bne loc_7B37
        ; 7B19 LDU #damage_popup_code_tbl
        ldx #<(damage_popup_code_tbl-80)
        stx rRU
        ldx #>(damage_popup_code_tbl-80)
        stx rRU+1
        ; 7B1C LDA A,U
        tax
        clc
        adc #80
        tay
        txa
        lda (rRU),y
        ; 7B1E LDB #$80
        ldx #<($80)
        stx rB
        ; 7B20 STD spr33E0_code
        sta spr33E0_code
        ldx rB
        stx spr33E0_code+1
        ; 7B23 LDA #$30
        lda #<($30)
        ; 7B25 STA popup_fx_sprite
        sta popup_fx_sprite
        ; 7B28 STA popup_fx_timer
        sta popup_fx_timer
        ; 7B2B LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 7B2D STA spr33E0_x
        sta spr33E0_x
        ; 7B30 LDA <<-$0A,X
        ldy #70
        lda (rRX),y
        ; 7B32 ADDA #$20
        clc
        adc #<($20)
        ; 7B34 STA spr33E0_y
        sta spr33E0_y
loc_7B37:
        ; 7B37 RTS 
        rts
round_clear_sequence:
        ; 7B38 JSR update_enemies
        jsr update_enemies
        ; 7B3B JSR scroll_camera
        jsr scroll_camera
        ; 7B3E JSR redraw_edge_column
        jsr redraw_edge_column
        ; 7B41 LDX #pl_dead
        ldx #<(pl_dead-80)
        stx rRX
        ldx #>(pl_dead-80)
        stx rRX+1
        ; 7B44 LDA clear_timer
        lda clear_timer
        ; 7B47 BNE clear_bonus_tick
        bne clear_bonus_tick
        ; 7B49 LDA #$D0
        lda #<($D0)
        ; 7B4B STA clear_timer
        sta clear_timer
        ; 7B4E STA contact_lock
        sta contact_lock
        ; 7B51 LDA <<-$0F,X
        ldy #65
        lda (rRX),y
        ; 7B53 STA clear_damage_saved
        sta clear_damage_saved
        ; 7B56 LDD #$0F07
        ldx #<($0F07)
        stx rB
        lda #>($0F07)
        ; 7B59 STA pl_body_code
        sta pl_body_code
        ; 7B5C STB pl_upper_code
        ldx rB
        stx pl_upper_code
        ; 7B5F LDA #$80
        lda #<($80)
        ; 7B61 STA pl_body_attr
        sta pl_body_attr
        ; 7B64 STA pl_upper_attr
        sta pl_upper_attr
        ; 7B67 LDA pl_x
        lda pl_x
        ; 7B6A STA pl_upper_x
        sta pl_upper_x
        ; 7B6D LDA pl_y
        lda pl_y
        ; 7B70 ADDA #$10
        clc
        adc #<($10)
        ; 7B72 STA pl_upper_y
        sta pl_upper_y
        ; 7B75 CLR pl_limb_on
        stz pl_limb_on
        ; 7B78 CLR item_on
        stz item_on
        ; 7B7B CLR shot2_on
        stz shot2_on
clear_bonus_tick:
        ; 7B7E LDY #vram_3E23
        ldx #<(vram_3E23-80)
        stx rRY
        ldx #>(vram_3E23-80)
        stx rRY+1
        ; 7B82 LDB #$01
        ldx #<($01)
        stx rB
        ; 7B84 LDA <<-$0F,X
        ldy #65
        lda (rRX),y
        ; 7B86 BEQ loc_7BA6
        beq loc_7BA6
        ; 7B88 CMPA #$04
        cmp #<($04)
        ; 7B8A BEQ loc_7B96
        beq loc_7B96
loc_7B8C:
        ; 7B8C LEAY <-$20,Y
        tax
        sec
        lda rRY
        sbc #32
        sta rRY
        bcs L139_
        dec rRY+1
L139_:
        txa
        ; 7B8F STB >-$400,Y
        ldy #80
        tax
        lda rB
        phx
        jsr vput4Y
        plx
        sax
        ; 7B93 DECA 
        dec a
        ; 7B94 BNE loc_7B8C
        bne loc_7B8C
loc_7B96:
        ; 7B96 LDA <<-$0F,X
        ldy #65
        lda (rRX),y
        ; 7B98 CMPA #$04
        cmp #<($04)
        ; 7B9A LBEQ clear_victory
        beq clear_victory
        ; 7B9E LDA <frame_count_lo
        lda frame_count_lo
        ; 7BA0 ANDA #$0F
        and #<($0F)
        ; 7BA2 LBNE loc_7C93
        jne loc_7C93
loc_7BA6:
        ; 7BA6 LDY #vram_3E23
        ldx #<(vram_3E23-80)
        stx rRY
        ldx #>(vram_3E23-80)
        stx rRY+1
        ; 7BAA INC <<-$0F,X
        ldy #65
        lda (rRX),y
        inc a
        sta (rRX),y
        ; 7BAC LDA <<-$0F,X
        ldy #65
        lda (rRX),y
        ; 7BAE CMPA #$04
        cmp #<($04)
        ; 7BB0 BEQ clear_victory
        beq clear_victory
        ; 7BB2 LDB #$01
        ldx #<($01)
        stx rB
loc_7BB4:
        ; 7BB4 LEAY <-$20,Y
        tax
        sec
        lda rRY
        sbc #32
        sta rRY
        bcs L140_
        dec rRY+1
L140_:
        txa
        ; 7BB7 DECA 
        dec a
        ; 7BB8 BNE loc_7BB4
        bne loc_7BB4
        ; 7BBA STB >-$400,Y
        ldy #80
        tax
        lda rB
        phx
        jsr vput4Y
        plx
        sax
        ; 7BBE JSR snd_stop_sfx_02
        jsr snd_stop_sfx_02
        ; 7BC1 LDD #$0407
        ldx #<($0407)
        stx rB
        lda #>($0407)
        ; 7BC4 JMP post_task
        jmp post_task
clear_victory:
        ; 7BC7 DEC clear_timer
        dec clear_timer
        ; 7BCA LDA clear_timer
        lda clear_timer
        ; 7BCD CMPA #$C0
        cmp #<($C0)
        ; 7BCF LBHI loc_7C93
        beq L141_
        jcs loc_7C93
L141_:
        ; 7BD3 LDA clear_damage_saved
        lda clear_damage_saved
        ; 7BD6 CMPA #$03
        cmp #<($03)
        ; 7BD8 BEQ clear_victory_pose
        beq clear_victory_pose
        ; 7BDA LDD #$70D0
        ldx #<($70D0)
        stx rB
        lda #>($70D0)
        ; 7BDD STA spr3360_x
        sta spr3360_x
        ; 7BE0 STB spr3360_y
        ldx rB
        stx spr3360_y
        ; 7BE3 STB spr3380_y
        ldx rB
        stx spr3380_y
        ; 7BE6 ADDA #$10
        clc
        adc #<($10)
        ; 7BE8 STA spr3380_x
        sta spr3380_x
        ; 7BEB STA spr3360_on
        sta spr3360_on
        ; 7BEE STA spr3380_on
        sta spr3380_on
        ; 7BF1 STA upper_hit_3136
        sta upper_hit_3136
        ; 7BF4 LDA clear_damage_saved
        lda clear_damage_saved
        ; 7BF7 LDU #clear_popup_code_tbl
        ldx #<(clear_popup_code_tbl-80)
        stx rRU
        ldx #>(clear_popup_code_tbl-80)
        stx rRU+1
        ; 7BFA LDA A,U
        tax
        clc
        adc #80
        tay
        txa
        lda (rRU),y
        ; 7BFC LDB #$80
        ldx #<($80)
        stx rB
        ; 7BFE STD spr3360_code
        sta spr3360_code
        ldx rB
        stx spr3360_code+1
        ; 7C01 LDD #$5080
        ldx #<($5080)
        stx rB
        lda #>($5080)
        ; 7C04 STD spr3380_code
        sta spr3380_code
        ldx rB
        stx spr3380_code+1
clear_victory_pose:
        ; 7C07 CLR shot2_on
        stz shot2_on
        ; 7C0A LDD #$1D15
        ldx #<($1D15)
        stx rB
        lda #>($1D15)
        ; 7C0D STA pl_body_code
        sta pl_body_code
        ; 7C10 STB pl_upper_code
        ldx rB
        stx pl_upper_code
        ; 7C13 LDA pl_limb_code
        lda pl_limb_code
        ; 7C16 CMPA #$1E
        cmp #<($1E)
        ; 7C18 BEQ loc_7C93
        jeq loc_7C93
        ; 7C1A JSR snd_sfx_10
        jsr snd_sfx_10
        ; 7C1D LDD #$1E16
        ldx #<($1E16)
        stx rB
        lda #>($1E16)
        ; 7C20 STA pl_limb_code
        sta pl_limb_code
        ; 7C23 STB item_code
        ldx rB
        stx item_code
        ; 7C26 LDD #$3132
        ldx #<($3132)
        stx rB
        lda #>($3132)
        ; 7C29 STA spr33C0_code
        sta spr33C0_code
        ; 7C2C STB spr33E0_code
        ldx rB
        stx spr33E0_code
        ; 7C2F LDA #$3B
        lda #<($3B)
        ; 7C31 STA spr33A0_code
        sta spr33A0_code
        ; 7C34 LDA #$80
        lda #<($80)
        ; 7C36 STA pl_limb_on
        sta pl_limb_on
        ; 7C39 STA item_on
        sta item_on
        ; 7C3C STA pl_limb_attr
        sta pl_limb_attr
        ; 7C3F STA item_attr
        sta item_attr
        ; 7C42 STA pl_body_attr
        sta pl_body_attr
        ; 7C45 STA pl_upper_attr
        sta pl_upper_attr
        ; 7C48 STA spr33A0_attr
        sta spr33A0_attr
        ; 7C4B STA spr33C0_attr
        sta spr33C0_attr
        ; 7C4E STA spr33E0_attr
        sta spr33E0_attr
        ; 7C51 STA spr33A0_on
        sta spr33A0_on
        ; 7C54 STA popup_score_sprite
        sta popup_score_sprite
        ; 7C57 STA popup_fx_sprite
        sta popup_fx_sprite
        ; 7C5A LDA pl_x
        lda pl_x
        ; 7C5D STA pl_upper_x
        sta pl_upper_x
        ; 7C60 ADDA #$10
        clc
        adc #<($10)
        ; 7C62 STA pl_limb_x
        sta pl_limb_x
        ; 7C65 STA item_x
        sta item_x
        ; 7C68 LDA pl_x
        lda pl_x
        ; 7C6B SUBA #$08
        sec
        sbc #<($08)
        ; 7C6D STA spr33C0_x
        sta spr33C0_x
        ; 7C70 ADDA #$10
        clc
        adc #<($10)
        ; 7C72 STA spr33E0_x
        sta spr33E0_x
        ; 7C75 ADDA #$10
        clc
        adc #<($10)
        ; 7C77 STA spr33A0_x
        sta spr33A0_x
        ; 7C7A LDA pl_y
        lda pl_y
        ; 7C7D STA pl_limb_y
        sta pl_limb_y
        ; 7C80 ADDA #$10
        clc
        adc #<($10)
        ; 7C82 STA pl_upper_y
        sta pl_upper_y
        ; 7C85 STA item_y
        sta item_y
        ; 7C88 ADDA #$10
        clc
        adc #<($10)
        ; 7C8A STA spr33A0_y
        sta spr33A0_y
        ; 7C8D STA spr33C0_y
        sta spr33C0_y
        ; 7C90 STA spr33E0_y
        sta spr33E0_y
loc_7C93:
        ; 7C93 LDA clear_timer
        lda clear_timer
        ; 7C96 CMPA #$A0
        cmp #<($A0)
        ; 7C98 BNE loc_7C9D
        bne loc_7C9D
        ; 7C9A JSR snd_stop_music_06
        jsr snd_stop_music_06
loc_7C9D:
        ; 7C9D RTS 
        rts
shot_test_enemies:
        ; 7C9E LDA <boss_round
        lda boss_round
        ; 7CA0 BNE loc_7CA6
        bne loc_7CA6
        ; 7CA2 LDA #$11
        lda #<($11)
        ; 7CA4 BRA loc_7CA8
        bra loc_7CA8
loc_7CA6:
        ; 7CA6 LDA #$06
        lda #<($06)
loc_7CA8:
        ; 7CA8 STA <tmp_50
        sta tmp_50
        ; 7CAA CLR <tmp_52
        stz tmp_52
        ; 7CAC LDU #enemy_ix
        ldx #<(enemy_ix-80)
        stx rRU
        ldx #>(enemy_ix-80)
        stx rRU+1
        ; 7CAF LDY #item_vel_y
        ldx #<(item_vel_y-80)
        stx rRY
        ldx #>(item_vel_y-80)
        stx rRY+1
loc_7CB3:
        ; 7CB3 LDA <<-$0C,U
        ldy #68
        lda (rRU),y
        ; 7CB5 SUBA <<-$0C,Y
        ldy #68
        sec
        sbc (rRY),y
        ; 7CB7 ADDA #$0B
        clc
        adc #<($0B)
        ; 7CB9 CMPA #$16
        cmp #<($16)
        ; 7CBB BCS loc_7CBF
        bcc loc_7CBF
        ; 7CBD BRA loc_7CC9
        bra loc_7CC9
loc_7CBF:
        ; 7CBF LDA <<-$0A,U
        ldy #70
        lda (rRU),y
        ; 7CC1 SUBA <<-$0A,Y
        ldy #70
        sec
        sbc (rRY),y
        ; 7CC3 ADDA #$08
        clc
        adc #<($08)
        ; 7CC5 CMPA #$10
        cmp #<($10)
        ; 7CC7 BCS loc_7CD4
        bcc loc_7CD4
loc_7CC9:
        ; 7CC9 LEAU <$20,U
        tax
        clc
        lda rRU
        adc #32
        sta rRU
        bcc L142_
        inc rRU+1
L142_:
        txa
        ; 7CCC DEC <tmp_50
        dec tmp_50
        ; 7CCE BNE loc_7CB3
        bne loc_7CB3
        ; 7CD0 CLR <tmp_51
        stz tmp_51
        ; 7CD2 BRA loc_7CFD
        bra loc_7CFD
loc_7CD4:
        ; 7CD4 LDA <<-$10,U
        ldy #64
        lda (rRU),y
        ; 7CD6 BEQ loc_7CC9
        beq loc_7CC9
        ; 7CD8 LDA <<-$0F,U
        ldy #65
        lda (rRU),y
        ; 7CDA CMPA #$07
        cmp #<($07)
        ; 7CDC BEQ loc_7CC9
        beq loc_7CC9
        ; 7CDE LDA <<8,U
        ldy #88
        lda (rRU),y
        ; 7CE0 BITA #$C0
        bit #<($C0)
        ; 7CE2 BNE loc_7CC9
        bne loc_7CC9
        ; 7CE4 LDB flyby_active
        ldx flyby_active
        stx rB
        ; 7CE7 BEQ loc_7CFB
        beq loc_7CFB
        ; 7CE9 LEAU ,U
        ; 7CEB CMPU #$32F0
        ldx rRU+1
        cpx #>($32F0-80)
        bne L143_
        ldx rRU
        cpx #<($32F0-80)
L143_:
        ; 7CEF LBEQ flyby_collect
        jeq flyby_collect
        ; 7CF3 CMPU #$3310
        ldx rRU+1
        cpx #>($3310-80)
        bne L144_
        ldx rRU
        cpx #<($3310-80)
L144_:
        ; 7CF7 LBEQ flyby_collect
        jeq flyby_collect
loc_7CFB:
        ; 7CFB BRA loc_7D5E
        jmp loc_7D5E
loc_7CFD:
        ; 7CFD LDA item_mode
        lda item_mode
        ; 7D00 CMPA #$03
        cmp #<($03)
        ; 7D02 BEQ loc_7D38
        beq loc_7D38
        ; 7D04 LDA <boss_round
        lda boss_round
        ; 7D06 BNE loc_7D0C
        bne loc_7D0C
        ; 7D08 LDA #$11
        lda #<($11)
        ; 7D0A BRA loc_7D0E
        bra loc_7D0E
loc_7D0C:
        ; 7D0C LDA #$06
        lda #<($06)
loc_7D0E:
        ; 7D0E STA <tmp_50
        sta tmp_50
        ; 7D10 CLR <tmp_52
        stz tmp_52
        ; 7D12 LDU #enemy_ix
        ldx #<(enemy_ix-80)
        stx rRU
        ldx #>(enemy_ix-80)
        stx rRU+1
        ; 7D15 LDY #spr3180_ix
        ldx #<(spr3180_ix-80)
        stx rRY
        ldx #>(spr3180_ix-80)
        stx rRY+1
loc_7D19:
        ; 7D19 LDA <<-$0C,U
        ldy #68
        lda (rRU),y
        ; 7D1B SUBA <<-$0C,Y
        ldy #68
        sec
        sbc (rRY),y
        ; 7D1D ADDA #$0B
        clc
        adc #<($0B)
        ; 7D1F CMPA #$16
        cmp #<($16)
        ; 7D21 BCS loc_7D25
        bcc loc_7D25
        ; 7D23 BRA loc_7D2F
        bra loc_7D2F
loc_7D25:
        ; 7D25 LDA <<-$0A,U
        ldy #70
        lda (rRU),y
        ; 7D27 SUBA <<-$0A,Y
        ldy #70
        sec
        sbc (rRY),y
        ; 7D29 ADDA #$08
        clc
        adc #<($08)
        ; 7D2B CMPA #$10
        cmp #<($10)
        ; 7D2D BCS loc_7D3D
        bcc loc_7D3D
loc_7D2F:
        ; 7D2F LEAU <$20,U
        tax
        clc
        lda rRU
        adc #32
        sta rRU
        bcc L145_
        inc rRU+1
L145_:
        txa
        ; 7D32 DEC <tmp_50
        dec tmp_50
        ; 7D34 BNE loc_7D19
        bne loc_7D19
        ; 7D36 CLR <tmp_51
        stz tmp_51
loc_7D38:
        ; 7D38 LDA <boss_round
        lda boss_round
        ; 7D3A BNE boss_hit_test
        bne boss_hit_test
        ; 7D3C RTS 
        rts
loc_7D3D:
        ; 7D3D LDA <<-$10,U
        ldy #64
        lda (rRU),y
        ; 7D3F BEQ loc_7D2F
        beq loc_7D2F
        ; 7D41 LDA <<-$0F,U
        ldy #65
        lda (rRU),y
        ; 7D43 CMPA #$07
        cmp #<($07)
        ; 7D45 BEQ loc_7D2F
        beq loc_7D2F
        ; 7D47 LDA <<8,U
        ldy #88
        lda (rRU),y
        ; 7D49 BITA #$C0
        bit #<($C0)
        ; 7D4B BNE loc_7D2F
        bne loc_7D2F
        ; 7D4D LDB flyby_active
        ldx flyby_active
        stx rB
        ; 7D50 BEQ loc_7D5C
        beq loc_7D5C
        ; 7D52 LEAU ,U
        ; 7D54 CMPU #$32F0
        ldx rRU+1
        cpx #>($32F0-80)
        bne L146_
        ldx rRU
        cpx #<($32F0-80)
L146_:
        ; 7D58 LBEQ flyby_collect
        jeq flyby_collect
loc_7D5C:
        ; 7D5C BRA loc_7D68
        bra loc_7D68
loc_7D5E:
        ; 7D5E LDB <<3,X
        ldy #83
        tax
        lda (rRX),y
        sta rB
        sax
        ; 7D60 BEQ loc_7D64
        beq loc_7D64
        ; 7D62 INC <tmp_52
        inc tmp_52
loc_7D64:
        ; 7D64 ORA #$B0
        ora #<($B0)
        ; 7D66 BRA loc_7D70
        bra loc_7D70
loc_7D68:
        ; 7D68 LDB <<3,X
        ldy #83
        tax
        lda (rRX),y
        sta rB
        sax
        ; 7D6A BEQ loc_7D6E
        beq loc_7D6E
        ; 7D6C INC <tmp_52
        inc tmp_52
loc_7D6E:
        ; 7D6E ORA #$90
        ora #<($90)
loc_7D70:
        ; 7D70 STA <<8,U
        ldy #88
        sta (rRU),y
        ; 7D72 LDB <<3,X
        ldy #83
        lda (rRX),y
        sta rB
        ; 7D74 BEQ loc_7D78
        beq loc_7D78
        ; 7D76 INC <tmp_52
        inc tmp_52
loc_7D78:
        ; 7D78 LDA item_mode
        lda item_mode
        ; 7D7B CMPA #$02
        cmp #<($02)
        ; 7D7D BNE loc_7D81
        bne loc_7D81
        ; 7D7F CLR <<-$10,Y
        ldy #64
        cla
        sta (rRY),y
loc_7D81:
        ; 7D81 PSHS U
        ldx rRU
        phx
        ldx rRU+1
        phx
        ; 7D83 JSR snd_sfx_0d
        jsr snd_sfx_0d
        ; 7D86 PULS U
        plx
        stx rRU+1
        plx
        stx rRU
        ; 7D88 JSR hit_score_popup
        jsr hit_score_popup
        ; 7D8B RTS 
        rts
boss_hit_test:
        ; 7D8C LDA boss_state
        lda boss_state
        ; 7D8F CMPA #$06
        cmp #<($06)
        ; 7D91 BLS loc_7D94
        bcc loc_7D94
        beq loc_7D94
loc_7D93:
        ; 7D93 RTS 
        rts
loc_7D94:
        ; 7D94 LDA attack_source
        lda attack_source
        ; 7D97 CMPA #$01
        cmp #<($01)
        ; 7D99 BNE loc_7DA4
        bne loc_7DA4
        ; 7D9B STA attack_source_count
        sta attack_source_count
        ; 7D9E LDY #spr3140_ix
        ldx #<(spr3140_ix-80)
        stx rRY
        ldx #>(spr3140_ix-80)
        stx rRY+1
        ; 7DA2 BRA boss_test_source
        bra boss_test_source
loc_7DA4:
        ; 7DA4 CMPA #$02
        cmp #<($02)
        ; 7DA6 BNE loc_7DB3
        bne loc_7DB3
        ; 7DA8 LDA #$01
        lda #<($01)
        ; 7DAA STA attack_source_count
        sta attack_source_count
        ; 7DAD LDY #item_vel_y
        ldx #<(item_vel_y-80)
        stx rRY
        ldx #>(item_vel_y-80)
        stx rRY+1
        ; 7DB1 BRA boss_test_source
        bra boss_test_source
loc_7DB3:
        ; 7DB3 CMPA #$03
        cmp #<($03)
        ; 7DB5 BNE loc_7D93
        bne loc_7D93
        ; 7DB7 LDA #$02
        lda #<($02)
        ; 7DB9 STA attack_source_count
        sta attack_source_count
        ; 7DBC LDY #item_vel_y
        ldx #<(item_vel_y-80)
        stx rRY
        ldx #>(item_vel_y-80)
        stx rRY+1
        ; 7DC0 BRA boss_test_source
        bra boss_test_source
loc_7DC2:
        ; 7DC2 LDY #spr3180_ix
        ldx #<(spr3180_ix-80)
        stx rRY
        ldx #>(spr3180_ix-80)
        stx rRY+1
boss_test_source:
        ; 7DC6 LDA #$0B
        lda #<($0B)
        ; 7DC8 STA <tmp_50
        sta tmp_50
        ; 7DCA CLR <tmp_52
        stz tmp_52
        ; 7DCC LDU #boss_body_ix
        ldx #<(boss_body_ix-80)
        stx rRU
        ldx #>(boss_body_ix-80)
        stx rRU+1
loc_7DCF:
        ; 7DCF LDA <<-$0C,U
        ldy #68
        lda (rRU),y
        ; 7DD1 SUBA <<-$0C,Y
        ldy #68
        sec
        sbc (rRY),y
        ; 7DD3 ADDA #$0A
        clc
        adc #<($0A)
        ; 7DD5 CMPA #$14
        cmp #<($14)
        ; 7DD7 BCS loc_7DDB
        bcc loc_7DDB
        ; 7DD9 BRA loc_7DE5
        bra loc_7DE5
loc_7DDB:
        ; 7DDB LDA <<-$0A,U
        ldy #70
        lda (rRU),y
        ; 7DDD SUBA <<-$0A,Y
        ldy #70
        sec
        sbc (rRY),y
        ; 7DDF ADDA #$0A
        clc
        adc #<($0A)
        ; 7DE1 CMPA #$14
        cmp #<($14)
        ; 7DE3 BCS loc_7DF4
        bcc loc_7DF4
loc_7DE5:
        ; 7DE5 LEAU <$20,U
        tax
        clc
        lda rRU
        adc #32
        sta rRU
        bcc L147_
        inc rRU+1
L147_:
        txa
        ; 7DE8 DEC <tmp_50
        dec tmp_50
        ; 7DEA BNE loc_7DCF
        bne loc_7DCF
        ; 7DEC DEC attack_source_count
        dec attack_source_count
        ; 7DEF BNE loc_7DC2
        bne loc_7DC2
        ; 7DF1 CLR <tmp_51
        stz tmp_51
        ; 7DF3 RTS 
        rts
loc_7DF4:
        ; 7DF4 LDA <<-$10,U
        ldy #64
        lda (rRU),y
        ; 7DF6 BEQ loc_7DE5
        beq loc_7DE5
        ; 7DF8 LDA <tmp_50
        lda tmp_50
        ; 7DFA CMPA #$06
        cmp #<($06)
        ; 7DFC BLS boss_part_hit
        jcc boss_part_hit
        jeq boss_part_hit
        ; 7DFE CLRA 
        cla
        ; 7DFF STA boss_substate
        sta boss_substate
        ; 7E02 STA boss_cooldown
        sta boss_cooldown
        ; 7E05 STA boss_body_state
        sta boss_body_state
        ; 7E08 STA boss_body_dir
        sta boss_body_dir
        ; 7E0B PSHS U,X
        ldx rRU
        phx
        ldx rRU+1
        phx
        ldx rRX
        phx
        ldx rRX+1
        phx
        ; 7E0D LDX #boss_body_ix
        ldx #<(boss_body_ix-80)
        stx rRX
        ldx #>(boss_body_ix-80)
        stx rRX+1
        ; 7E10 JSR set_anim_from_state
        jsr set_anim_from_state
        ; 7E13 JSR set_velocity_for_dir
        jsr set_velocity_for_dir
        ; 7E16 CLR <$70,X
        ldy #192
        cla
        sta (rRX),y
        ; 7E19 CLR >$90,X
        ldy #224
        cla
        sta (rRX),y
        ; 7E1D CLR >$D0,X
        tax
        clc
        lda rRX
        adc #<(208+80)
        sta rP
        lda rRX+1
        adc #>(208+80)
        sta rP+1
        txa
        ldy #0
        cla
        sta (rP),y
        ; 7E21 PULS X,U
        plx
        stx rRX+1
        plx
        stx rRX
        plx
        stx rRU+1
        plx
        stx rRU
        ; 7E23 PSHS U
        ldx rRU
        phx
        ldx rRU+1
        phx
        ; 7E25 JSR snd_sfx_12
        jsr snd_sfx_12
        ; 7E28 PULS U
        plx
        stx rRU+1
        plx
        stx rRU
        ; 7E2A INC boss_hit_count
        inc boss_hit_count
        ; 7E2D LDA boss_hit_count
        lda boss_hit_count
        ; 7E30 CMPA #$05
        cmp #<($05)
        ; 7E32 BCS loc_7E4D
        bcc loc_7E4D
        ; 7E34 PSHS U
        ldx rRU
        phx
        ldx rRU+1
        phx
        ; 7E36 JSR snd_sfx_07
        jsr snd_sfx_07
        ; 7E39 PULS U
        plx
        stx rRU+1
        plx
        stx rRU
        ; 7E3B LDA #$02
        lda #<($02)
        ; 7E3D STA <boss_round
        sta boss_round
        ; 7E3F PSHS X
        ldx rRX
        phx
        ldx rRX+1
        phx
        ; 7E41 LDX #boss_ctl_ix
        ldx #<(boss_ctl_ix-80)
        stx rRX
        ldx #>(boss_ctl_ix-80)
        stx rRX+1
        ; 7E44 JSR boss_pose_stand
        jsr boss_pose_stand
        ; 7E47 PULS X
        plx
        stx rRX+1
        plx
        stx rRX
        ; 7E49 LDA #$08
        lda #<($08)
        ; 7E4B BRA loc_7E4F
        bra loc_7E4F
loc_7E4D:
        ; 7E4D LDA #$07
        lda #<($07)
loc_7E4F:
        ; 7E4F STA boss_state
        sta boss_state
        ; 7E52 LDA #$01
        lda #<($01)
        ; 7E54 STA hit_test_mode
        sta hit_test_mode
        ; 7E57 LDA attack_source
        lda attack_source
        ; 7E5A CMPA #$01
        cmp #<($01)
        ; 7E5C BNE loc_7E6A
        bne loc_7E6A
        ; 7E5E LDA pl_limb_x
        lda pl_limb_x
        ; 7E61 ADDA #$08
        clc
        adc #<($08)
        ; 7E63 LDB pl_limb_y
        ldx pl_limb_y
        stx rB
        ; 7E66 ADDB #$10
        tax
        lda rB
        clc
        adc #<($10)
        sta rB
        sax
        ; 7E68 BRA loc_7E72
        bra loc_7E72
loc_7E6A:
        ; 7E6A LDA <<-$0C,U
        ldy #68
        lda (rRU),y
        ; 7E6C ADDA #$08
        clc
        adc #<($08)
        ; 7E6E LDB <<-$0A,U
        ldy #70
        tax
        lda (rRU),y
        sta rB
        sax
        ; 7E70 ADDB #$10
        tax
        lda rB
        clc
        adc #<($10)
        sta rB
        sax
loc_7E72:
        ; 7E72 TFR D,U
        tax
        sec
        lda rB
        sbc #80
        sta rRU
        txa
        sbc #0
        sta rRU+1
        ; 7E74 LDA #$06
        lda #<($06)
        ; 7E76 JMP award_points_at
        jmp award_points_at
boss_part_hit:
        ; 7E79 LDA <<8,U
        ldy #88
        lda (rRU),y
        ; 7E7B BITA #$C0
        bit #<($C0)
        ; 7E7D LBNE loc_7DE5
        jne loc_7DE5
        ; 7E81 ORA #$C0
        ora #<($C0)
        ; 7E83 STA <<8,U
        ldy #88
        sta (rRU),y
        ; 7E85 LDA #$01
        lda #<($01)
        ; 7E87 STA hit_test_mode
        sta hit_test_mode
        ; 7E8A PSHS U,Y
        ldx rRU
        phx
        ldx rRU+1
        phx
        ldx rRY
        phx
        ldx rRY+1
        phx
        ; 7E8C JSR snd_sfx_0d
        jsr snd_sfx_0d
        ; 7E8F PULS Y,U
        plx
        stx rRY+1
        plx
        stx rRY
        plx
        stx rRU+1
        plx
        stx rRU
        ; 7E91 LDA <<-$0C,U
        ldy #68
        lda (rRU),y
        ; 7E93 LDB <<-$0A,U
        ldy #70
        tax
        lda (rRU),y
        sta rB
        sax
        ; 7E95 ADDB #$10
        tax
        lda rB
        clc
        adc #<($10)
        sta rB
        sax
        ; 7E97 TFR D,U
        tax
        sec
        lda rB
        sbc #80
        sta rRU
        txa
        sbc #0
        sta rRU+1
        ; 7E99 LDA #$04
        lda #<($04)
        ; 7E9B JMP award_points_at
        jmp award_points_at
player_step:
        ; 7E9E JSR player_control
        jsr player_control
        ; 7EA1 JMP item_blink
        jmp item_blink
player_control:
        ; 7EA4 LDA item_type
        lda item_type
        ; 7EA7 CMPA #$03
        cmp #<($03)
        ; 7EA9 LBNE shots_update
        bne shots_update
        ; 7EAD LDA item_phase
        lda item_phase
        ; 7EB0 BNE shots_update
        bne shots_update
        ; 7EB2 LDA item_mode
        lda item_mode
        ; 7EB5 CMPA #$03
        cmp #<($03)
        ; 7EB7 BNE shots_update
        bne shots_update
        ; 7EB9 LDA orbit_started
        lda orbit_started
        ; 7EBC BNE loc_7ED6
        bne loc_7ED6
        ; 7EBE CLRA 
        cla
        ; 7EBF STA orbit_angle
        sta orbit_angle
        ; 7EC2 STA orbit_quadrant
        sta orbit_quadrant
        ; 7EC5 LDA #$14
        lda #<($14)
        ; 7EC7 STA orbit_radius
        sta orbit_radius
        ; 7ECA STA orbit_started
        sta orbit_started
        ; 7ECD STA item_on
        sta item_on
        ; 7ED0 LDD #$0580
        ldx #<($0580)
        stx rB
        lda #>($0580)
        ; 7ED3 STD item_code
        sta item_code
        ldx rB
        stx item_code+1
loc_7ED6:
        ; 7ED6 LDX #item_vel_y
        ldx #<(item_vel_y-80)
        stx rRX
        ldx #>(item_vel_y-80)
        stx rRX+1
        ; 7ED9 JSR update_orbit_object
        jsr update_orbit_object
        ; 7EDC LDA #$02
        lda #<($02)
        ; 7EDE STA attack_source
        sta attack_source
        ; 7EE1 JSR shot_test_enemies
        jsr shot_test_enemies
shots_update:
        ; 7EE4 LDA shot_fire_req
        lda shot_fire_req
        ; 7EE7 LBEQ player_input
        jeq player_input
        ; 7EEB LDA item_phase
        lda item_phase
        ; 7EEE LBNE player_input
        jne player_input
        ; 7EF2 LDA item_mode
        lda item_mode
        ; 7EF5 CMPA #$02
        cmp #<($02)
        ; 7EF7 LBNE player_input
        jne player_input
        ; 7EFB LDB #$02
        ldx #<($02)
        stx rB
        ; 7EFD STB shot_loop_count
        ldx rB
        stx shot_loop_count
        ; 7F00 LDU #item_on
        ldx #<(item_on-80)
        stx rRU
        ldx #>(item_on-80)
        stx rRU+1
loc_7F03:
        ; 7F03 LDA ,U
        ldy #80
        lda (rRU),y
        ; 7F05 BNE loc_7F21
        bne loc_7F21
        ; 7F07 LDA pl_kick_req
        lda pl_kick_req
        ; 7F0A BEQ loc_7F68
        jeq loc_7F68
        ; 7F0C LDA pl_x
        lda pl_x
        ; 7F0F LDB pl_y
        ldx pl_y
        stx rB
        ; 7F12 STA <<4,U
        ldy #84
        sta (rRU),y
        ; 7F14 ADDB #$0A
        lda rB
        clc
        adc #<($0A)
        sta rB
        ; 7F16 STB <<6,U
        ldy #86
        lda rB
        sta (rRU),y
        ; 7F18 STB ,U
        ldy #80
        lda rB
        sta (rRU),y
        ; 7F1A PSHS U
        ldx rRU
        phx
        ldx rRU+1
        phx
        ; 7F1C JSR snd_sfx_0f
        jsr snd_sfx_0f
        ; 7F1F PULS U
        plx
        stx rRU+1
        plx
        stx rRU
loc_7F21:
        ; 7F21 LDA shot_loop_count
        lda shot_loop_count
        ; 7F24 CMPA #$01
        cmp #<($01)
        ; 7F26 BNE loc_7F49
        bne loc_7F49
        ; 7F28 LDD #$2680
        ldx #<($2680)
        stx rB
        lda #>($2680)
        ; 7F2B STD <<8,U
        ldy #88
        sta (rRU),y
        iny
        lda rB
        sta (rRU),y
        ; 7F2D LDA <<4,U
        ldy #84
        lda (rRU),y
        ; 7F2F ADDA #$04
        clc
        adc #<($04)
        ; 7F31 STA <<4,U
        ldy #84
        sta (rRU),y
        ; 7F33 PSHS U
        ldx rRU
        phx
        ldx rRU+1
        phx
        ; 7F35 LDA #$03
        lda #<($03)
        ; 7F37 STA attack_source
        sta attack_source
        ; 7F3A JSR shot_test_enemies
        jsr shot_test_enemies
        ; 7F3D PULS U
        plx
        stx rRU+1
        plx
        stx rRU
        ; 7F3F LDA <<4,U
        ldy #84
        lda (rRU),y
        ; 7F41 CMPA #$E8
        cmp #<($E8)
        ; 7F43 BCS loc_7F68
        bcc loc_7F68
        ; 7F45 CLR ,U
        ldy #80
        cla
        sta (rRU),y
        ; 7F47 BRA loc_7F68
        bra loc_7F68
loc_7F49:
        ; 7F49 LDD #$2600
        stz rB
        lda #>($2600)
        ; 7F4C STD <<8,U
        ldy #88
        sta (rRU),y
        iny
        lda rB
        sta (rRU),y
        ; 7F4E LDA <<4,U
        ldy #84
        lda (rRU),y
        ; 7F50 SUBA #$04
        sec
        sbc #<($04)
        ; 7F52 STA <<4,U
        ldy #84
        sta (rRU),y
        ; 7F54 PSHS U
        ldx rRU
        phx
        ldx rRU+1
        phx
        ; 7F56 LDA #$03
        lda #<($03)
        ; 7F58 STA attack_source
        sta attack_source
        ; 7F5B JSR shot_test_enemies
        jsr shot_test_enemies
        ; 7F5E PULS U
        plx
        stx rRU+1
        plx
        stx rRU
        ; 7F60 LDA <<4,U
        ldy #84
        lda (rRU),y
        ; 7F62 CMPA #$10
        cmp #<($10)
        ; 7F64 BHI loc_7F68
        beq L148_
        bcs loc_7F68
L148_:
        ; 7F66 CLR ,U
        ldy #80
        cla
        sta (rRU),y
loc_7F68:
        ; 7F68 LEAU <$20,U
        tax
        clc
        lda rRU
        adc #32
        sta rRU
        bcc L149_
        inc rRU+1
L149_:
        txa
        ; 7F6B DEC shot_loop_count
        dec shot_loop_count
        ; 7F6E BNE loc_7F03
        jne loc_7F03
        ; 7F70 CLR pl_kick_req
        stz pl_kick_req
player_input:
        ; 7F73 LDX #pl_dead
        ldx #<(pl_dead-80)
        stx rRX
        ldx #>(pl_dead-80)
        stx rRX+1
        ; 7F76 LDD <<-$0A,X
        ldy #71
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 7F78 ADDA #$10
        clc
        adc #<($10)
        ; 7F7A STD pl_upper_y
        sta pl_upper_y
        ldx rB
        stx pl_upper_y+1
        ; 7F7D STA pl_upper_on
        sta pl_upper_on
        ; 7F80 LDA <<$0A,X
        ldy #90
        lda (rRX),y
        ; 7F82 BNE loc_7F96
        bne loc_7F96
        ; 7F84 LDA <<3,X
        ldy #83
        lda (rRX),y
        ; 7F86 BNE loc_7F96
        bne loc_7F96
        ; 7F88 LDD #$0300
        stz rB
        lda #>($0300)
        ; 7F8B STD <<$0C,X
        ldy #92
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 7F8D LDD #$0580
        ldx #<($0580)
        stx rB
        lda #>($0580)
        ; 7F90 STD <<$0E,X
        ldy #94
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 7F92 LDA <<-$0A,X
        ldy #70
        lda (rRX),y
        ; 7F94 STA <<$0B,X
        ldy #91
        sta (rRX),y
loc_7F96:
        ; 7F96 LDB #$01
        ldx #<($01)
        stx rB
        ; 7F98 LDA <ctrl_play_old
        lda ctrl_play_old
        ; 7F9A COMA 
        eor #$FF
        ; 7F9B ANDA <ctrl_play
        and ctrl_play
        ; 7F9D BITA #$01
        bit #<($01)
        ; 7F9F BEQ loc_7FA3
        beq loc_7FA3
        ; 7FA1 STB <<6,X
        ldy #86
        tax
        lda rB
        sta (rRX),y
        sax
loc_7FA3:
        ; 7FA3 BITA #$02
        bit #<($02)
        ; 7FA5 BEQ loc_7FA9
        beq loc_7FA9
        ; 7FA7 STB <<6,X
        ldy #86
        tax
        lda rB
        sta (rRX),y
        sax
loc_7FA9:
        ; 7FA9 BITA #$04
        bit #<($04)
        ; 7FAB BEQ loc_7FB1
        beq loc_7FB1
        ; 7FAD LDB #$0A
        ldx #<($0A)
        stx rB
        ; 7FAF STB <<6,X
        ldy #86
        tax
        lda rB
        sta (rRX),y
        sax
loc_7FB1:
        ; 7FB1 BITA #$08
        bit #<($08)
        ; 7FB3 BEQ loc_7FB9
        beq loc_7FB9
        ; 7FB5 LDB #$14
        ldx #<($14)
        stx rB
        ; 7FB7 STB <<6,X
        ldy #86
        tax
        lda rB
        sta (rRX),y
        sax
loc_7FB9:
        ; 7FB9 BITA #$20
        bit #<($20)
        ; 7FBB BEQ loc_7FC1
        beq loc_7FC1
        ; 7FBD LDB #$01
        ldx #<($01)
        stx rB
        ; 7FBF STB <<4,X
        ldy #84
        tax
        lda rB
        sta (rRX),y
        sax
loc_7FC1:
        ; 7FC1 BITA #$10
        bit #<($10)
        ; 7FC3 BEQ loc_7FC7
        beq loc_7FC7
        ; 7FC5 STB <<5,X
        ldy #85
        lda rB
        sta (rRX),y
loc_7FC7:
        ; 7FC7 LDU #player_state_tbl
        ldx #<(player_state_tbl-80)
        stx rRU
        ldx #>(player_state_tbl-80)
        stx rRU+1
        ; 7FCA LDA <<$0A,X
        ldy #90
        lda (rRX),y
        ; 7FCC LSLA 
        asl a
        ; 7FCD JMP [A,U]
        clc
        adc #80
        tay
        lda (rRU),y
        sta rJ+1
        iny
        lda (rRU),y
        sta rJ
        jmp (rJ+$2000)
act_idle_walk:
        ; 7FCF LDA <ctrl_play
        lda ctrl_play
        ; 7FD1 BITA #$04
        bit #<($04)
        ; 7FD3 BNE try_floor_up
        bne try_floor_up
        ; 7FD5 BITA #$08
        bit #<($08)
        ; 7FD7 BNE try_floor_down
        bne try_floor_down
        ; 7FD9 LDA <ctrl_play
        lda ctrl_play
        ; 7FDB BITA #$01
        bit #<($01)
        ; 7FDD LBNE act_walk_left
        jne act_walk_left
        ; 7FE1 BITA #$02
        bit #<($02)
        ; 7FE3 LBNE act_walk_right
        jne act_walk_right
        ; 7FE7 LDA <<4,X
        ldy #84
        lda (rRX),y
        ; 7FE9 LBNE act_jump
        jne act_jump
        ; 7FED LDA <<5,X
        ldy #85
        lda (rRX),y
        ; 7FEF LBNE act_kick
        jne act_kick
        ; 7FF3 LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 7FF5 STA pl_upper_x
        sta pl_upper_x
        ; 7FF8 LDA <<-$0A,X
        ldy #70
        lda (rRX),y
        ; 7FFA ADDA #$10
        clc
        adc #<($10)
        ; 7FFC STA pl_upper_y
        sta pl_upper_y
        ; 7FFF RTS 
        rts
try_floor_up:
        ; 8000 LDB <<$0B,X
        ldy #91
        lda (rRX),y
        sta rB
        ; 8002 CMPB #$A0
        ldx rB
        cpx #<($A0)
        ; 8004 BNE act_floor_up
        bne act_floor_up
        ; 8006 BRA loc_801F
        bra loc_801F
try_floor_down:
        ; 8008 LDB <<$0B,X
        ldy #91
        lda (rRX),y
        sta rB
        ; 800A CMPB #$20
        ldx rB
        cpx #<($20)
        ; 800C LBNE act_floor_down
        jne act_floor_down
        ; 8010 CLR <<$0A,X
        ldy #90
        cla
        sta (rRX),y
        ; 8012 LDA <<4,X
        ldy #84
        lda (rRX),y
        ; 8014 LBNE act_jump
        jne act_jump
        ; 8018 LDA <<5,X
        ldy #85
        lda (rRX),y
        ; 801A LBNE act_kick
        jne act_kick
        ; 801E RTS 
        rts
loc_801F:
        ; 801F CLR <<$0A,X
        ldy #90
        cla
        sta (rRX),y
        ; 8021 JMP act_jump
        jmp act_jump
act_floor_up:
        ; 8024 LDA <<$0A,X
        ldy #90
        lda (rRX),y
        ; 8026 BNE floor_up_move
        bne floor_up_move
        ; 8028 LDD #$0B03
        ldx #<($0B03)
        stx rB
        lda #>($0B03)
        ; 802B STA <<-8,X
        ldy #72
        sta (rRX),y
        ; 802D STB pl_upper_code
        ldx rB
        stx pl_upper_code
        ; 8030 STB pl_upper_on
        ldx rB
        stx pl_upper_on
        ; 8033 LDA #$0C
        lda #<($0C)
        ; 8035 STA pl_limb_on
        sta pl_limb_on
        ; 8038 STA pl_limb_code
        sta pl_limb_code
        ; 803B LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 803D STA pl_upper_x
        sta pl_upper_x
        ; 8040 LDA #$01
        lda #<($01)
        ; 8042 STA <<$0A,X
        ldy #90
        sta (rRX),y
floor_up_move:
        ; 8044 LDA #$01
        lda #<($01)
        ; 8046 STA <<3,X
        ldy #83
        sta (rRX),y
        ; 8048 LDD <<-$0A,X
        ldy #71
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 804A ADDD <<$0E,X
        ldy #95
        tax
        clc
        lda rB
        adc (rRX),y
        sta rB
        txa
        dey
        adc (rRX),y
        ; 804C CMPA #$F0
        cmp #<($F0)
        ; 804E BHI loc_805A
        beq L150_
        bcs loc_805A
L150_:
        ; 8050 STD <<-$0A,X
        ldy #70
        sta (rRX),y
        iny
        tax
        lda rB
        sta (rRX),y
        sax
        ; 8052 STD pl_limb_y
        sta pl_limb_y
        ldx rB
        stx pl_limb_y+1
        ; 8055 ADDA #$10
        clc
        adc #<($10)
        ; 8057 STD pl_upper_y
        sta pl_upper_y
        ldx rB
        stx pl_upper_y+1
loc_805A:
        ; 805A LDD <<$0E,X
        ldy #95
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 805C SUBD #$0038
        tax
        sec
        lda rB
        sbc #<($0038)
        sta rB
        txa
        sbc #>($0038)
        ; 805F STD <<$0E,X
        ldy #94
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 8061 LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 8063 LDB <<-3,X
        ldy #77
        tax
        lda (rRX),y
        sta rB
        sax
        ; 8065 BNE loc_8078
        bne loc_8078
        ; 8067 ADDA #$10
        clc
        adc #<($10)
        ; 8069 STA pl_limb_x
        sta pl_limb_x
        ; 806C LDA #$80
        lda #<($80)
        ; 806E STA <<-7,X
        ldy #73
        sta (rRX),y
        ; 8070 STA pl_upper_attr
        sta pl_upper_attr
        ; 8073 STA pl_limb_attr
        sta pl_limb_attr
        ; 8076 BRA loc_8087
        bra loc_8087
loc_8078:
        ; 8078 SUBA #$10
        sec
        sbc #<($10)
        ; 807A STA pl_limb_x
        sta pl_limb_x
        ; 807D LDA #$00
        lda #<($00)
        ; 807F STA <<-7,X
        ldy #73
        sta (rRX),y
        ; 8081 STA pl_upper_attr
        sta pl_upper_attr
        ; 8084 STA pl_limb_attr
        sta pl_limb_attr
loc_8087:
        ; 8087 LDA <<$0E,X
        ldy #94
        lda (rRX),y
        ; 8089 LBPL loc_80C7
        bpl loc_80C7
        ; 808D JSR find_floor_for_object
        jsr find_floor_for_object
        ; 8090 LBCC loc_80C7
        bcc loc_80C7
        ; 8094 CLRB 
        stz rB
        ; 8095 STB <<4,X
        ldy #84
        tax
        lda rB
        sta (rRX),y
        sax
        ; 8097 STB <<3,X
        ldy #83
        tax
        lda rB
        sta (rRX),y
        sax
        ; 8099 LDB <<2,X
        ldy #82
        tax
        lda (rRX),y
        sta rB
        sax
        ; 809B BNE loc_80A7
        bne loc_80A7
        ; 809D LDB <<5,X
        ldy #85
        tax
        lda (rRX),y
        sta rB
        sax
        ; 809F BEQ loc_80A7
        beq loc_80A7
        ; 80A1 LDB #$02
        ldx #<($02)
        stx rB
        ; 80A3 STB <<5,X
        ldy #85
        tax
        lda rB
        sta (rRX),y
        sax
        ; 80A5 BRA loc_80AE
        bra loc_80AE
loc_80A7:
        ; 80A7 CLRB 
        stz rB
        ; 80A8 STB <<$0A,X
        ldy #90
        tax
        lda rB
        sta (rRX),y
        sax
        ; 80AA STB <<2,X
        ldy #82
        tax
        lda rB
        sta (rRX),y
        sax
        ; 80AC STB <<5,X
        ldy #85
        tax
        lda rB
        sta (rRX),y
        sax
loc_80AE:
        ; 80AE STA <<-$0A,X
        ldy #70
        sta (rRX),y
        ; 80B0 ADDA #$10
        clc
        adc #<($10)
        ; 80B2 STA pl_upper_y
        sta pl_upper_y
        ; 80B5 LDD #$0F07
        ldx #<($0F07)
        stx rB
        lda #>($0F07)
        ; 80B8 STA <<-8,X
        ldy #72
        sta (rRX),y
        ; 80BA STB pl_upper_code
        ldx rB
        stx pl_upper_code
        ; 80BD CLRA 
        cla
        ; 80BE STA pl_limb_on
        sta pl_limb_on
        ; 80C1 STA pl_limb_x
        sta pl_limb_x
        ; 80C4 STA pl_limb_y
        sta pl_limb_y
loc_80C7:
        ; 80C7 LDA <<5,X
        ldy #85
        lda (rRX),y
        ; 80C9 LBNE jump_kick
        jne jump_kick
        ; 80CD RTS 
        rts
act_floor_down:
        ; 80CE LDA <<3,X
        ldy #83
        lda (rRX),y
        ; 80D0 BNE floor_down_move
        bne floor_down_move
        ; 80D2 LDA #$02
        lda #<($02)
        ; 80D4 STA <<$0A,X
        ldy #90
        sta (rRX),y
        ; 80D6 LDD #$0100
        stz rB
        lda #>($0100)
        ; 80D9 STD <<$0C,X
        ldy #92
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 80DB LDD #$0B03
        ldx #<($0B03)
        stx rB
        lda #>($0B03)
        ; 80DE STA <<-8,X
        ldy #72
        sta (rRX),y
        ; 80E0 STB pl_upper_code
        ldx rB
        stx pl_upper_code
        ; 80E3 LDA #$0C
        lda #<($0C)
        ; 80E5 STA pl_limb_on
        sta pl_limb_on
        ; 80E8 STA pl_limb_code
        sta pl_limb_code
        ; 80EB LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 80ED STA pl_upper_x
        sta pl_upper_x
floor_down_move:
        ; 80F0 LDA #$01
        lda #<($01)
        ; 80F2 STA <<3,X
        ldy #83
        sta (rRX),y
        ; 80F4 LDD <<-$0A,X
        ldy #71
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 80F6 ADDD <<$0C,X
        ldy #93
        tax
        clc
        lda rB
        adc (rRX),y
        sta rB
        txa
        dey
        adc (rRX),y
        ; 80F8 STD <<-$0A,X
        ldy #70
        sta (rRX),y
        iny
        tax
        lda rB
        sta (rRX),y
        sax
        ; 80FA STD pl_limb_y
        sta pl_limb_y
        ldx rB
        stx pl_limb_y+1
        ; 80FD ADDA #$10
        clc
        adc #<($10)
        ; 80FF STD pl_upper_y
        sta pl_upper_y
        ldx rB
        stx pl_upper_y+1
        ; 8102 STA pl_upper_on
        sta pl_upper_on
        ; 8105 LDD <<$0C,X
        ldy #93
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 8107 SUBD #$0030
        tax
        sec
        lda rB
        sbc #<($0030)
        sta rB
        txa
        sbc #>($0030)
        ; 810A STD <<$0C,X
        ldy #92
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 810C LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 810E LDB <<-3,X
        ldy #77
        tax
        lda (rRX),y
        sta rB
        sax
        ; 8110 BNE loc_8124
        bne loc_8124
        ; 8112 ADDA #$10
        clc
        adc #<($10)
        ; 8114 STA pl_limb_x
        sta pl_limb_x
        ; 8117 LDA #$80
        lda #<($80)
        ; 8119 STA <<-7,X
        ldy #73
        sta (rRX),y
        ; 811B STA pl_upper_attr
        sta pl_upper_attr
        ; 811E STA pl_limb_attr
        sta pl_limb_attr
        ; 8121 LBRA loc_8133
        bra loc_8133
loc_8124:
        ; 8124 SUBA #$10
        sec
        sbc #<($10)
        ; 8126 STA pl_limb_x
        sta pl_limb_x
        ; 8129 LDA #$00
        lda #<($00)
        ; 812B STA <<-7,X
        ldy #73
        sta (rRX),y
        ; 812D STA pl_upper_attr
        sta pl_upper_attr
        ; 8130 STA pl_limb_attr
        sta pl_limb_attr
loc_8133:
        ; 8133 LDA <<$0C,X
        ldy #92
        lda (rRX),y
        ; 8135 BMI loc_8171
        bmi loc_8171
        ; 8137 LDA <<$0B,X
        ldy #91
        lda (rRX),y
        ; 8139 SUBA #$08
        sec
        sbc #<($08)
        ; 813B CMPA <<-$0A,X
        ldy #70
        cmp (rRX),y
        ; 813D LBHI loc_8171
        beq L151_
        bcs loc_8171
L151_:
        ; 8141 LDA <ctrl_play
        lda ctrl_play
        ; 8143 BITA #$08
        bit #<($08)
        ; 8145 LBNE loc_81C3
        jne loc_81C3
        ; 8149 LDA <<$0B,X
        ldy #91
        lda (rRX),y
        ; 814B STA <<-$0A,X
        ldy #70
        sta (rRX),y
        ; 814D ADDA #$10
        clc
        adc #<($10)
        ; 814F STA pl_upper_y
        sta pl_upper_y
        ; 8152 LDD #$0F07
        ldx #<($0F07)
        stx rB
        lda #>($0F07)
        ; 8155 STA <<-8,X
        ldy #72
        sta (rRX),y
        ; 8157 STB pl_upper_code
        ldx rB
        stx pl_upper_code
        ; 815A CLRA 
        cla
        ; 815B STA pl_limb_on
        sta pl_limb_on
        ; 815E STA pl_limb_x
        sta pl_limb_x
        ; 8161 STA pl_limb_y
        sta pl_limb_y
        ; 8164 CLRB 
        stz rB
        ; 8165 STB <<4,X
        ldy #84
        lda rB
        sta (rRX),y
        ; 8167 STB <<3,X
        ldy #83
        lda rB
        sta (rRX),y
        ; 8169 CLRB 
        stz rB
        ; 816A STB <<$0A,X
        ldy #90
        lda rB
        sta (rRX),y
        ; 816C STB <<2,X
        ldy #82
        lda rB
        sta (rRX),y
        ; 816E STB <<5,X
        ldy #85
        lda rB
        sta (rRX),y
        ; 8170 RTS 
        rts
loc_8171:
        ; 8171 LDA <<8,X
        ldy #88
        lda (rRX),y
        ; 8173 BNE loc_8175
        bne loc_8175
loc_8175:
        ; 8175 LDA <<$0B,X
        ldy #91
        lda (rRX),y
        ; 8177 STA <<8,X
        ldy #88
        sta (rRX),y
        ; 8179 SUBA #$0D
        sec
        sbc #<($0D)
        ; 817B CMPA <<-$0A,X
        ldy #70
        cmp (rRX),y
        ; 817D LBCS loc_81BD
        jcc loc_81BD
        ; 8181 JSR find_floor_for_object
        jsr find_floor_for_object
        ; 8184 LBCC loc_81BD
        jcc loc_81BD
        ; 8188 CLRB 
        stz rB
        ; 8189 STB <<4,X
        ldy #84
        tax
        lda rB
        sta (rRX),y
        sax
        ; 818B STB <<3,X
        ldy #83
        tax
        lda rB
        sta (rRX),y
        sax
        ; 818D LDB <<2,X
        ldy #82
        tax
        lda (rRX),y
        sta rB
        sax
        ; 818F BNE loc_819B
        bne loc_819B
        ; 8191 LDB <<5,X
        ldy #85
        tax
        lda (rRX),y
        sta rB
        sax
        ; 8193 BEQ loc_819B
        beq loc_819B
        ; 8195 LDB #$02
        ldx #<($02)
        stx rB
        ; 8197 STB <<5,X
        ldy #85
        tax
        lda rB
        sta (rRX),y
        sax
        ; 8199 BRA loc_81A4
        bra loc_81A4
loc_819B:
        ; 819B CLRB 
        stz rB
        ; 819C STB <<$0A,X
        ldy #90
        tax
        lda rB
        sta (rRX),y
        sax
        ; 819E STB <<2,X
        ldy #82
        tax
        lda rB
        sta (rRX),y
        sax
        ; 81A0 STB <<5,X
        ldy #85
        tax
        lda rB
        sta (rRX),y
        sax
        ; 81A2 STB <<8,X
        ldy #88
        tax
        lda rB
        sta (rRX),y
        sax
loc_81A4:
        ; 81A4 STA <<-$0A,X
        ldy #70
        sta (rRX),y
        ; 81A6 ADDA #$10
        clc
        adc #<($10)
        ; 81A8 STA pl_upper_y
        sta pl_upper_y
        ; 81AB LDD #$0F07
        ldx #<($0F07)
        stx rB
        lda #>($0F07)
        ; 81AE STA <<-8,X
        ldy #72
        sta (rRX),y
        ; 81B0 STB pl_upper_code
        ldx rB
        stx pl_upper_code
        ; 81B3 CLRB 
        stz rB
        ; 81B4 STB pl_limb_on
        ldx rB
        stx pl_limb_on
        ; 81B7 STB pl_limb_x
        ldx rB
        stx pl_limb_x
        ; 81BA STB pl_limb_y
        ldx rB
        stx pl_limb_y
loc_81BD:
        ; 81BD LDA <<5,X
        ldy #85
        lda (rRX),y
        ; 81BF LBNE jump_kick
        jne jump_kick
loc_81C3:
        ; 81C3 RTS 
        rts
act_walk_right:
        ; 81C4 LDA <<$0A,X
        ldy #90
        lda (rRX),y
        ; 81C6 BNE walk_right_move
        bne walk_right_move
        ; 81C8 LDA #$04
        lda #<($04)
        ; 81CA STA <<$0A,X
        ldy #90
        sta (rRX),y
        ; 81CC STA pl_upper_on
        sta pl_upper_on
walk_right_move:
        ; 81CF CLR <<-3,X
        ldy #77
        cla
        sta (rRX),y
        ; 81D1 LDD <<-$0C,X
        ldy #69
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 81D3 STA <camera_target_x
        sta camera_target_x
        ; 81D5 CMPA #$E7
        cmp #<($E7)
        ; 81D7 BHI walk_floor_check
        beq L152_
        jcs walk_floor_check
L152_:
        ; 81D9 ADDD #$0180
        tax
        clc
        lda rB
        adc #<($0180)
        sta rB
        txa
        adc #>($0180)
        ; 81DC STD <<-$0C,X
        ldy #68
        sta (rRX),y
        iny
        tax
        lda rB
        sta (rRX),y
        sax
        ; 81DE STD pl_upper_x
        sta pl_upper_x
        ldx rB
        stx pl_upper_x+1
        ; 81E1 ADDA #$10
        clc
        adc #<($10)
        ; 81E3 STD pl_limb_x
        sta pl_limb_x
        ldx rB
        stx pl_limb_x+1
        ; 81E6 BRA walk_anim
        bra walk_anim
act_walk_left:
        ; 81E8 LDA <<$0A,X
        ldy #90
        lda (rRX),y
        ; 81EA BNE walk_left_move
        bne walk_left_move
        ; 81EC LDA #$05
        lda #<($05)
        ; 81EE STA <<$0A,X
        ldy #90
        sta (rRX),y
        ; 81F0 STA pl_upper_on
        sta pl_upper_on
walk_left_move:
        ; 81F3 LDA #$02
        lda #<($02)
        ; 81F5 STA <<-3,X
        ldy #77
        sta (rRX),y
        ; 81F7 LDD <<-$0C,X
        ldy #69
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 81F9 STA <camera_target_x
        sta camera_target_x
        ; 81FB CMPA #$18
        cmp #<($18)
        ; 81FD BCS walk_floor_check
        bcc walk_floor_check
        ; 81FF SUBD #$0180
        tax
        sec
        lda rB
        sbc #<($0180)
        sta rB
        txa
        sbc #>($0180)
        ; 8202 STD <<-$0C,X
        ldy #68
        sta (rRX),y
        iny
        tax
        lda rB
        sta (rRX),y
        sax
        ; 8204 STD pl_upper_x
        sta pl_upper_x
        ldx rB
        stx pl_upper_x+1
        ; 8207 SUBA #$10
        sec
        sbc #<($10)
        ; 8209 STD pl_limb_x
        sta pl_limb_x
        ldx rB
        stx pl_limb_x+1
walk_anim:
        ; 820C LDA <<3,X
        ldy #83
        lda (rRX),y
        ; 820E BNE walk_floor_check
        bne walk_floor_check
        ; 8210 LDA <<6,X
        ldy #86
        lda (rRX),y
        ; 8212 BEQ walk_floor_check
        beq walk_floor_check
        ; 8214 LDU #player_anim_tbl
        ldx #<(player_anim_tbl-80)
        stx rRU
        ldx #>(player_anim_tbl-80)
        stx rRU+1
        ; 8217 LDB <<-3,X
        ldy #77
        lda (rRX),y
        sta rB
        ; 8219 BNE loc_821F
        bne loc_821F
        ; 821B LDB #$0B
        ldx #<($0B)
        stx rB
        ; 821D BRA loc_8221
        bra loc_8221
loc_821F:
        ; 821F LDB #$0C
        ldx #<($0C)
        stx rB
loc_8221:
        ; 8221 JSR start_anim_2sprite
        jsr start_anim_2sprite
walk_floor_check:
        ; 8224 LDA <<3,X
        ldy #83
        lda (rRX),y
        ; 8226 BNE loc_8235
        bne loc_8235
        ; 8228 JSR find_floor_for_object
        jsr find_floor_for_object
        ; 822B BCS loc_8235
        bcs loc_8235
        ; 822D CLRB 
        stz rB
        ; 822E STB <<$0A,X
        ldy #90
        lda rB
        sta (rRX),y
        ; 8230 STB <<6,X
        ldy #86
        lda rB
        sta (rRX),y
        ; 8232 JMP act_tumble
        jmp act_tumble
loc_8235:
        ; 8235 LDA <<4,X
        ldy #84
        lda (rRX),y
        ; 8237 BNE walk_end
        bne walk_end
        ; 8239 LDA <<5,X
        ldy #85
        lda (rRX),y
        ; 823B BNE walk_end
        bne walk_end
        ; 823D JSR step_anim_2sprite
        jsr step_anim_2sprite
        ; 8240 CLR pl_limb_on
        stz pl_limb_on
walk_end:
        ; 8243 LDA <<4,X
        ldy #84
        lda (rRX),y
        ; 8245 BNE jump_move
        bne jump_move
        ; 8247 LDA <<5,X
        ldy #85
        lda (rRX),y
        ; 8249 CMPA #$02
        cmp #<($02)
        ; 824B BEQ jump_move
        beq jump_move
        ; 824D CLRB 
        stz rB
        ; 824E STB <<$0A,X
        ldy #90
        lda rB
        sta (rRX),y
        ; 8250 STB <<3,X
        ldy #83
        lda rB
        sta (rRX),y
        ; 8252 STB <<6,X
        ldy #86
        lda rB
        sta (rRX),y
        ; 8254 LDA <<5,X
        ldy #85
        lda (rRX),y
        ; 8256 LBNE act_kick
        jne act_kick
        ; 825A RTS 
        rts
act_jump:
        ; 825B LDA <<$0A,X
        ldy #90
        lda (rRX),y
        ; 825D BNE loc_8264
        bne loc_8264
        ; 825F LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 8261 STA pl_upper_x
        sta pl_upper_x
loc_8264:
        ; 8264 LDA <<$0A,X
        ldy #90
        lda (rRX),y
        ; 8266 CMPA #$03
        cmp #<($03)
        ; 8268 BEQ jump_move
        beq jump_move
        ; 826A LDA <<$0A,X
        ldy #90
        lda (rRX),y
        ; 826C CMPA #$04
        cmp #<($04)
        ; 826E LBEQ walk_right_move
        jeq walk_right_move
        ; 8272 CMPA #$05
        cmp #<($05)
        ; 8274 LBEQ walk_left_move
        jeq walk_left_move
        ; 8278 CMPA #$07
        cmp #<($07)
        ; 827A BEQ jump_move
        beq jump_move
        ; 827C LDA #$03
        lda #<($03)
        ; 827E STA <<$0A,X
        ldy #90
        sta (rRX),y
jump_move:
        ; 8280 LDA <<3,X
        ldy #83
        lda (rRX),y
        ; 8282 BNE jump_integrate
        bne jump_integrate
        ; 8284 LDD #$0B03
        ldx #<($0B03)
        stx rB
        lda #>($0B03)
        ; 8287 STA <<-8,X
        ldy #72
        sta (rRX),y
        ; 8289 STB pl_upper_code
        ldx rB
        stx pl_upper_code
        ; 828C STB pl_upper_on
        ldx rB
        stx pl_upper_on
        ; 828F LDA #$0C
        lda #<($0C)
        ; 8291 STA pl_limb_code
        sta pl_limb_code
        ; 8294 STA pl_limb_on
        sta pl_limb_on
        ; 8297 LDA <<-3,X
        ldy #77
        lda (rRX),y
        ; 8299 BNE loc_82AF
        bne loc_82AF
        ; 829B LDA #$80
        lda #<($80)
        ; 829D STA pl_limb_attr
        sta pl_limb_attr
        ; 82A0 STA pl_body_attr
        sta pl_body_attr
        ; 82A3 STA pl_upper_attr
        sta pl_upper_attr
        ; 82A6 LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 82A8 ADDA #$10
        clc
        adc #<($10)
        ; 82AA STA pl_limb_x
        sta pl_limb_x
        ; 82AD BRA jump_integrate
        bra jump_integrate
loc_82AF:
        ; 82AF LDA #$00
        lda #<($00)
        ; 82B1 STA pl_limb_attr
        sta pl_limb_attr
        ; 82B4 STA pl_body_attr
        sta pl_body_attr
        ; 82B7 STA pl_upper_attr
        sta pl_upper_attr
        ; 82BA LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 82BC SUBA #$10
        sec
        sbc #<($10)
        ; 82BE STA pl_limb_x
        sta pl_limb_x
jump_integrate:
        ; 82C1 LDA #$01
        lda #<($01)
        ; 82C3 STA <<3,X
        ldy #83
        sta (rRX),y
        ; 82C5 LDD <<-$0A,X
        ldy #71
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 82C7 ADDD <<$0C,X
        ldy #93
        tax
        clc
        lda rB
        adc (rRX),y
        sta rB
        txa
        dey
        adc (rRX),y
        ; 82C9 CMPA #$F0
        cmp #<($F0)
        ; 82CB BHI loc_82D7
        beq L153_
        bcs loc_82D7
L153_:
        ; 82CD STD <<-$0A,X
        ldy #70
        sta (rRX),y
        iny
        tax
        lda rB
        sta (rRX),y
        sax
        ; 82CF STD pl_limb_y
        sta pl_limb_y
        ldx rB
        stx pl_limb_y+1
        ; 82D2 ADDA #$10
        clc
        adc #<($10)
        ; 82D4 STD pl_upper_y
        sta pl_upper_y
        ldx rB
        stx pl_upper_y+1
loc_82D7:
        ; 82D7 LDD <<$0C,X
        ldy #93
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 82D9 SUBD #$0028
        tax
        sec
        lda rB
        sbc #<($0028)
        sta rB
        txa
        sbc #>($0028)
        ; 82DC STD <<$0C,X
        ldy #92
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 82DE LDA <<$0C,X
        ldy #92
        lda (rRX),y
        ; 82E0 BPL jump_kick_check
        jpl jump_kick_check
        ; 82E2 JSR find_floor_for_object
        jsr find_floor_for_object
        ; 82E5 BCC jump_kick_check
        bcc jump_kick_check
        ; 82E7 CLRB 
        stz rB
        ; 82E8 STB <<3,X
        ldy #83
        tax
        lda rB
        sta (rRX),y
        sax
        ; 82EA STB <<4,X
        ldy #84
        tax
        lda rB
        sta (rRX),y
        sax
        ; 82EC LDB <<2,X
        ldy #82
        tax
        lda (rRX),y
        sta rB
        sax
        ; 82EE BNE loc_82FA
        bne loc_82FA
        ; 82F0 LDB <<5,X
        ldy #85
        tax
        lda (rRX),y
        sta rB
        sax
        ; 82F2 BEQ loc_82FA
        beq loc_82FA
        ; 82F4 LDB #$02
        ldx #<($02)
        stx rB
        ; 82F6 STB <<5,X
        ldy #85
        tax
        lda rB
        sta (rRX),y
        sax
        ; 82F8 BRA loc_8309
        bra loc_8309
loc_82FA:
        ; 82FA CLRB 
        stz rB
        ; 82FB STB <<$0A,X
        ldy #90
        tax
        lda rB
        sta (rRX),y
        sax
        ; 82FD STB <<2,X
        ldy #82
        tax
        lda rB
        sta (rRX),y
        sax
        ; 82FF STB <<5,X
        ldy #85
        tax
        lda rB
        sta (rRX),y
        sax
        ; 8301 STB <<8,X
        ldy #88
        tax
        lda rB
        sta (rRX),y
        sax
        ; 8303 STB pl_limb_on
        ldx rB
        stx pl_limb_on
        ; 8306 STB pl_limb_y
        ldx rB
        stx pl_limb_y
loc_8309:
        ; 8309 STA <<-$0A,X
        ldy #70
        sta (rRX),y
        ; 830B ADDA #$08
        clc
        adc #<($08)
        ; 830D STA pl_limb_y
        sta pl_limb_y
        ; 8310 ADDA #$08
        clc
        adc #<($08)
        ; 8312 STA pl_upper_y
        sta pl_upper_y
        ; 8315 LDD #$0F07
        ldx #<($0F07)
        stx rB
        lda #>($0F07)
        ; 8318 STA <<-8,X
        ldy #72
        sta (rRX),y
        ; 831A STB pl_upper_code
        ldx rB
        stx pl_upper_code
jump_kick_check:
        ; 831D LDA <<5,X
        ldy #85
        lda (rRX),y
        ; 831F BNE jump_kick
        bne jump_kick
        ; 8321 RTS 
        rts
jump_kick:
        ; 8322 LDA <<9,X
        ldy #89
        lda (rRX),y
        ; 8324 BNE loc_832F
        bne loc_832F
        ; 8326 LDA item_mode
        lda item_mode
        ; 8329 CMPA #$02
        cmp #<($02)
        ; 832B LBEQ act_kick
        jeq act_kick
loc_832F:
        ; 832F LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 8331 STA pl_upper_x
        sta pl_upper_x
        ; 8334 LDA <<2,X
        ldy #82
        lda (rRX),y
        ; 8336 LBNE loc_83E6
        jne loc_83E6
        ; 833A LDA <<9,X
        ldy #89
        lda (rRX),y
        ; 833C BNE loc_8352
        bne loc_8352
        ; 833E LDA #$13
        lda #<($13)
        ; 8340 STA <<9,X
        ldy #89
        sta (rRX),y
        ; 8342 LDD #$0B03
        ldx #<($0B03)
        stx rB
        lda #>($0B03)
        ; 8345 STA <<-8,X
        ldy #72
        sta (rRX),y
        ; 8347 STB pl_upper_code
        ldx rB
        stx pl_upper_code
        ; 834A LDA #$0C
        lda #<($0C)
        ; 834C STA pl_limb_code
        sta pl_limb_code
        ; 834F JSR snd_sfx_08
        jsr snd_sfx_08
loc_8352:
        ; 8352 DEC <<9,X
        ldy #89
        lda (rRX),y
        dec a
        sta (rRX),y
        ; 8354 LDA <<9,X
        ldy #89
        lda (rRX),y
        ; 8356 CMPA #$10
        cmp #<($10)
        ; 8358 BLS loc_835D
        bcc loc_835D
        beq loc_835D
        ; 835A JMP loc_83E6
        jmp loc_83E6
loc_835D:
        ; 835D LDA <<9,X
        ldy #89
        lda (rRX),y
        ; 835F CMPA #$03
        cmp #<($03)
        ; 8361 BLS jump_kick_retract
        bcc jump_kick_retract
        beq jump_kick_retract
        ; 8363 LDD #$1A11
        ldx #<($1A11)
        stx rB
        lda #>($1A11)
        ; 8366 STA <<-8,X
        ldy #72
        sta (rRX),y
        ; 8368 STB pl_upper_code
        ldx rB
        stx pl_upper_code
        ; 836B LDA #$12
        lda #<($12)
        ; 836D STA pl_limb_on
        sta pl_limb_on
        ; 8370 STA pl_limb_code
        sta pl_limb_code
        ; 8373 LDA <<-$0A,X
        ldy #70
        lda (rRX),y
        ; 8375 ADDA #$08
        clc
        adc #<($08)
        ; 8377 STA pl_limb_y
        sta pl_limb_y
        ; 837A LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 837C LDB <<-3,X
        ldy #77
        tax
        lda (rRX),y
        sta rB
        sax
        ; 837E BNE loc_838C
        bne loc_838C
        ; 8380 ADDA #$10
        clc
        adc #<($10)
        ; 8382 STA pl_limb_x
        sta pl_limb_x
        ; 8385 LDA #$80
        lda #<($80)
        ; 8387 STA pl_limb_attr
        sta pl_limb_attr
        ; 838A BRA loc_8396
        bra loc_8396
loc_838C:
        ; 838C SUBA #$10
        sec
        sbc #<($10)
        ; 838E STA pl_limb_x
        sta pl_limb_x
        ; 8391 LDA #$00
        lda #<($00)
        ; 8393 STA pl_limb_attr
        sta pl_limb_attr
loc_8396:
        ; 8396 LDA #$01
        lda #<($01)
        ; 8398 STA attack_source
        sta attack_source
        ; 839B JSR attack_test_foot
        jsr attack_test_foot
        ; 839E BRA loc_83E6
        bra loc_83E6
jump_kick_retract:
        ; 83A0 LDA <<-8,X
        ldy #72
        lda (rRX),y
        ; 83A2 CMPA #$0B
        cmp #<($0B)
        ; 83A4 BEQ loc_83B3
        beq loc_83B3
        ; 83A6 LDD #$0B03
        ldx #<($0B03)
        stx rB
        lda #>($0B03)
        ; 83A9 STA <<-8,X
        ldy #72
        sta (rRX),y
        ; 83AB STB pl_upper_code
        ldx rB
        stx pl_upper_code
        ; 83AE LDA #$0C
        lda #<($0C)
        ; 83B0 STA pl_limb_code
        sta pl_limb_code
loc_83B3:
        ; 83B3 LDA <<9,X
        ldy #89
        lda (rRX),y
        ; 83B5 BNE loc_83E6
        bne loc_83E6
        ; 83B7 CLR <<5,X
        ldy #85
        cla
        sta (rRX),y
        ; 83B9 LDA #$01
        lda #<($01)
        ; 83BB STA <<2,X
        ldy #82
        sta (rRX),y
        ; 83BD LDA <<3,X
        ldy #83
        lda (rRX),y
        ; 83BF BNE loc_83D9
        bne loc_83D9
        ; 83C1 LDD #$0F07
        ldx #<($0F07)
        stx rB
        lda #>($0F07)
        ; 83C4 STA <<-8,X
        ldy #72
        sta (rRX),y
        ; 83C6 STB pl_upper_code
        ldx rB
        stx pl_upper_code
        ; 83C9 CLRA 
        cla
        ; 83CA CLRB 
        stz rB
        ; 83CB STA pl_limb_on
        sta pl_limb_on
        ; 83CE STD pl_limb_x
        sta pl_limb_x
        ldx rB
        stx pl_limb_x+1
        ; 83D1 STD pl_limb_y
        sta pl_limb_y
        ldx rB
        stx pl_limb_y+1
        ; 83D4 STB <<$0A,X
        ldy #90
        lda rB
        sta (rRX),y
        ; 83D6 STB <<2,X
        ldy #82
        lda rB
        sta (rRX),y
        ; 83D8 RTS 
        rts
loc_83D9:
        ; 83D9 LDD #$0B03
        ldx #<($0B03)
        stx rB
        lda #>($0B03)
        ; 83DC STA <<-8,X
        ldy #72
        sta (rRX),y
        ; 83DE STB pl_upper_code
        ldx rB
        stx pl_upper_code
        ; 83E1 LDA #$0C
        lda #<($0C)
        ; 83E3 STA pl_limb_code
        sta pl_limb_code
loc_83E6:
        ; 83E6 RTS 
        rts
act_kick:
        ; 83E7 LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 83E9 STA pl_upper_x
        sta pl_upper_x
        ; 83EC LDA item_mode
        lda item_mode
        ; 83EF CMPA #$02
        cmp #<($02)
        ; 83F1 LBNE kick_ground
        bne kick_ground
        ; 83F5 LDA <<9,X
        ldy #89
        lda (rRX),y
        ; 83F7 LBNE kick_ground
        bne kick_ground
        ; 83FB LDA #$01
        lda #<($01)
        ; 83FD STA shot_fire_req
        sta shot_fire_req
        ; 8400 CLR <<9,X
        ldy #89
        cla
        sta (rRX),y
        ; 8402 LDA <<-3,X
        ldy #77
        lda (rRX),y
        ; 8404 LDB item_on
        ldx item_on
        stx rB
        ; 8407 BNE loc_840E
        bne loc_840E
        ; 8409 STA shot1_dir
        sta shot1_dir
        ; 840C BRA loc_8416
        bra loc_8416
loc_840E:
        ; 840E LDB shot2_on
        ldx shot2_on
        stx rB
        ; 8411 BNE loc_8417
        bne loc_8417
        ; 8413 STA shot2_dir
        sta shot2_dir
loc_8416:
        ; 8416 RTS 
        rts
loc_8417:
        ; 8417 CLR <<5,X
        ldy #85
        cla
        sta (rRX),y
        ; 8419 RTS 
        rts
kick_ground:
        ; 841A LDA <<$0A,X
        ldy #90
        lda (rRX),y
        ; 841C BNE loc_8431
        bne loc_8431
        ; 841E LDD #$1810
        ldx #<($1810)
        stx rB
        lda #>($1810)
        ; 8421 STA <<-8,X
        ldy #72
        sta (rRX),y
        ; 8423 STB pl_upper_code
        ldx rB
        stx pl_upper_code
        ; 8426 LDA #$0C
        lda #<($0C)
        ; 8428 STA <<9,X
        ldy #89
        sta (rRX),y
        ; 842A LDA #$06
        lda #<($06)
        ; 842C STA <<$0A,X
        ldy #90
        sta (rRX),y
        ; 842E JSR snd_sfx_08
        jsr snd_sfx_08
loc_8431:
        ; 8431 DEC <<9,X
        ldy #89
        lda (rRX),y
        dec a
        sta (rRX),y
        ; 8433 LDA <<9,X
        ldy #89
        lda (rRX),y
        ; 8435 CMPA #$0A
        cmp #<($0A)
        ; 8437 BLS loc_843C
        bcc loc_843C
        beq loc_843C
        ; 8439 LBRA loc_84D3
        jmp loc_84D3
loc_843C:
        ; 843C LDA <<9,X
        ldy #89
        lda (rRX),y
        ; 843E CMPA #$03
        cmp #<($03)
        ; 8440 BLS kick_retract
        bcc kick_retract
        beq kick_retract
        ; 8442 LDA <<-8,X
        ldy #72
        lda (rRX),y
        ; 8444 CMPA #$19
        cmp #<($19)
        ; 8446 BEQ loc_8487
        beq loc_8487
        ; 8448 LDD #$1911
        ldx #<($1911)
        stx rB
        lda #>($1911)
        ; 844B STA <<-8,X
        ldy #72
        sta (rRX),y
        ; 844D STB pl_upper_code
        ldx rB
        stx pl_upper_code
        ; 8450 LDA #$12
        lda #<($12)
        ; 8452 STA pl_limb_on
        sta pl_limb_on
        ; 8455 STA pl_limb_code
        sta pl_limb_code
        ; 8458 LDA <<-$0A,X
        ldy #70
        lda (rRX),y
        ; 845A ADDA #$08
        clc
        adc #<($08)
        ; 845C STA pl_limb_y
        sta pl_limb_y
        ; 845F LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 8461 LDB <<-3,X
        ldy #77
        tax
        lda (rRX),y
        sta rB
        sax
        ; 8463 BNE loc_8477
        bne loc_8477
        ; 8465 ADDA #$10
        clc
        adc #<($10)
        ; 8467 STA pl_limb_x
        sta pl_limb_x
        ; 846A LDA #$80
        lda #<($80)
        ; 846C STA pl_limb_attr
        sta pl_limb_attr
        ; 846F STA pl_upper_attr
        sta pl_upper_attr
        ; 8472 STA pl_body_attr
        sta pl_body_attr
        ; 8475 BRA loc_8487
        bra loc_8487
loc_8477:
        ; 8477 SUBA #$10
        sec
        sbc #<($10)
        ; 8479 STA pl_limb_x
        sta pl_limb_x
        ; 847C LDA #$00
        lda #<($00)
        ; 847E STA pl_limb_attr
        sta pl_limb_attr
        ; 8481 STA pl_upper_attr
        sta pl_upper_attr
        ; 8484 STA pl_body_attr
        sta pl_body_attr
loc_8487:
        ; 8487 LDA #$01
        lda #<($01)
        ; 8489 STA attack_source
        sta attack_source
        ; 848C JSR attack_test_foot
        jsr attack_test_foot
        ; 848F BRA loc_84D3
        bra loc_84D3
kick_retract:
        ; 8491 LDA <<-8,X
        ldy #72
        lda (rRX),y
        ; 8493 CMPA #$18
        cmp #<($18)
        ; 8495 BEQ loc_84AA
        beq loc_84AA
        ; 8497 LDD #$1810
        ldx #<($1810)
        stx rB
        lda #>($1810)
        ; 849A STA <<-8,X
        ldy #72
        sta (rRX),y
        ; 849C STB pl_upper_code
        ldx rB
        stx pl_upper_code
        ; 849F CLRA 
        cla
        ; 84A0 CLRB 
        stz rB
        ; 84A1 STA pl_limb_on
        sta pl_limb_on
        ; 84A4 STD pl_limb_x
        sta pl_limb_x
        ldx rB
        stx pl_limb_x+1
        ; 84A7 STD pl_limb_y
        sta pl_limb_y
        ldx rB
        stx pl_limb_y+1
loc_84AA:
        ; 84AA CLR <tmp_51
        stz tmp_51
        ; 84AC LDA <<9,X
        ldy #89
        lda (rRX),y
        ; 84AE BNE loc_84D3
        bne loc_84D3
        ; 84B0 CLRB 
        stz rB
        ; 84B1 STB <<5,X
        ldy #85
        lda rB
        sta (rRX),y
        ; 84B3 STB <<$0A,X
        ldy #90
        lda rB
        sta (rRX),y
        ; 84B5 STB <<9,X
        ldy #89
        lda rB
        sta (rRX),y
        ; 84B7 LDB <<-3,X
        ldy #77
        lda (rRX),y
        sta rB
        ; 84B9 BNE loc_84C4
        bne loc_84C4
        ; 84BB LDA #$80
        lda #<($80)
        ; 84BD STA <<-7,X
        ldy #73
        sta (rRX),y
        ; 84BF STA pl_upper_attr
        sta pl_upper_attr
        ; 84C2 BRA loc_84CB
        bra loc_84CB
loc_84C4:
        ; 84C4 LDA #$00
        lda #<($00)
        ; 84C6 STA <<-7,X
        ldy #73
        sta (rRX),y
        ; 84C8 STA pl_upper_attr
        sta pl_upper_attr
loc_84CB:
        ; 84CB LDD #$0901
        ldx #<($0901)
        stx rB
        lda #>($0901)
        ; 84CE STA <<-8,X
        ldy #72
        sta (rRX),y
        ; 84D0 STB pl_upper_code
        ldx rB
        stx pl_upper_code
loc_84D3:
        ; 84D3 RTS 
        rts
act_tumble:
        ; 84D4 LDA <<$0A,X
        ldy #90
        lda (rRX),y
        ; 84D6 LBNE tumble_wait
        jne tumble_wait
        ; 84DA LDD #$2D25
        ldx #<($2D25)
        stx rB
        lda #>($2D25)
        ; 84DD STA pl_body_code
        sta pl_body_code
        ; 84E0 STB pl_upper_code
        ldx rB
        stx pl_upper_code
        ; 84E3 STA pl_limb_on
        sta pl_limb_on
        ; 84E6 LDA #$01
        lda #<($01)
        ; 84E8 STA <<3,X
        ldy #83
        sta (rRX),y
        ; 84EA STA contact_lock
        sta contact_lock
        ; 84ED LDA #$30
        lda #<($30)
        ; 84EF STA <<9,X
        ldy #89
        sta (rRX),y
        ; 84F1 LDX #spr3140_ix
        ldx #<(spr3140_ix-80)
        stx rRX
        ldx #>(spr3140_ix-80)
        stx rRX+1
        ; 84F4 LDA pl_x
        lda pl_x
        ; 84F7 ADDA #$05
        clc
        adc #<($05)
        ; 84F9 STA pl_upper_x
        sta pl_upper_x
        ; 84FC LDA pl_x
        lda pl_x
        ; 84FF SUBA #$05
        sec
        sbc #<($05)
        ; 8501 STA pl_limb_x
        sta pl_limb_x
        ; 8504 LDA pl_upper_y
        lda pl_upper_y
        ; 8507 SUBA #$04
        sec
        sbc #<($04)
        ; 8509 STA pl_limb_y
        sta pl_limb_y
        ; 850C LDA #$80
        lda #<($80)
        ; 850E STA pl_body_attr
        sta pl_body_attr
        ; 8511 STA pl_upper_attr
        sta pl_upper_attr
        ; 8514 STA pl_limb_attr
        sta pl_limb_attr
        ; 8517 LDU #player_anim_tbl
        ldx #<(player_anim_tbl-80)
        stx rRU
        ldx #>(player_anim_tbl-80)
        stx rRU+1
        ; 851A LDB #$05
        ldx #<($05)
        stx rB
        ; 851C LDA pl_facing
        lda pl_facing
        ; 851F BEQ loc_853E
        beq loc_853E
        ; 8521 LDA pl_x
        lda pl_x
        ; 8524 SUBA #$05
        sec
        sbc #<($05)
        ; 8526 STA pl_upper_x
        sta pl_upper_x
        ; 8529 LDA pl_x
        lda pl_x
        ; 852C ADDA #$05
        clc
        adc #<($05)
        ; 852E STA pl_limb_x
        sta pl_limb_x
        ; 8531 LDA #$00
        lda #<($00)
        ; 8533 STA pl_body_attr
        sta pl_body_attr
        ; 8536 STA pl_upper_attr
        sta pl_upper_attr
        ; 8539 STA pl_limb_attr
        sta pl_limb_attr
        ; 853C LDB #$06
        ldx #<($06)
        stx rB
loc_853E:
        ; 853E JSR start_anim_1sprite
        jsr start_anim_1sprite
        ; 8541 LDX #pl_dead
        ldx #<(pl_dead-80)
        stx rRX
        ldx #>(pl_dead-80)
        stx rRX+1
        ; 8544 JSR snd_sfx_03
        jsr snd_sfx_03
        ; 8547 INC <<2,X
        ldy #82
        lda (rRX),y
        inc a
        sta (rRX),y
        ; 8549 LDA #$08
        lda #<($08)
        ; 854B STA <<$0A,X
        ldy #90
        sta (rRX),y
        ; 854D BRA tumble_anim
        bra tumble_anim
act_fall:
        ; 854F LDA <<$0A,X
        ldy #90
        lda (rRX),y
        ; 8551 BNE fall_move
        jne fall_move
        ; 8553 LDD #$0100
        stz rB
        lda #>($0100)
        ; 8556 STD <<$0C,X
        ldy #92
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
fall_start:
        ; 8558 LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 855A STA pl_upper_x
        sta pl_upper_x
        ; 855D LDU #player_anim_tbl
        ldx #<(player_anim_tbl-80)
        stx rRU
        ldx #>(player_anim_tbl-80)
        stx rRU+1
        ; 8560 LDA boss_state
        lda boss_state
        ; 8563 CMPA #$09
        cmp #<($09)
        ; 8565 BEQ loc_856B
        beq loc_856B
        ; 8567 LDB #$04
        ldx #<($04)
        stx rB
        ; 8569 BRA loc_856D
        bra loc_856D
loc_856B:
        ; 856B LDB #$0D
        ldx #<($0D)
        stx rB
loc_856D:
        ; 856D JSR start_anim_2sprite
        jsr start_anim_2sprite
        ; 8570 LDA #$09
        lda #<($09)
        ; 8572 STA <<$0A,X
        ldy #90
        sta (rRX),y
        ; 8574 BRA fall_move
        bra fall_move
fall_landed:
        ; 8576 LDA <<$0A,X
        ldy #90
        lda (rRX),y
        ; 8578 BNE tumble_wait
        bne tumble_wait
        ; 857A LDA #$20
        lda #<($20)
        ; 857C STA <<9,X
        ldy #89
        sta (rRX),y
        ; 857E JSR snd_sfx_05
        jsr snd_sfx_05
        ; 8581 INC <<2,X
        ldy #82
        lda (rRX),y
        inc a
        sta (rRX),y
        ; 8583 LDA #$08
        lda #<($08)
        ; 8585 STA <<$0A,X
        ldy #90
        sta (rRX),y
        ; 8587 INC <<-$0F,X
        ldy #65
        lda (rRX),y
        inc a
        sta (rRX),y
        ; 8589 JSR damage_popup
        jsr damage_popup
tumble_wait:
        ; 858C LDA <<-$0F,X
        ldy #65
        lda (rRX),y
        ; 858E CMPA #$04
        cmp #<($04)
        ; 8590 BNE tumble_anim
        bne tumble_anim
        ; 8592 LDA #$01
        lda #<($01)
        ; 8594 STA ,X
        ldy #80
        sta (rRX),y
        ; 8596 CLR <<$0A,X
        ldy #90
        cla
        sta (rRX),y
        ; 8598 JMP player_die
        jmp player_die
tumble_anim:
        ; 859B LDX #spr3140_ix
        ldx #<(spr3140_ix-80)
        stx rRX
        ldx #>(spr3140_ix-80)
        stx rRX+1
        ; 859E JSR step_anim_1sprite
        jsr step_anim_1sprite
        ; 85A1 LDX #pl_dead
        ldx #<(pl_dead-80)
        stx rRX
        ldx #>(pl_dead-80)
        stx rRX+1
        ; 85A4 DEC <<9,X
        ldy #89
        lda (rRX),y
        dec a
        sta (rRX),y
        ; 85A6 BNE loc_8625
        jne loc_8625
        ; 85A8 LDA <<2,X
        ldy #82
        lda (rRX),y
        ; 85AA CMPA #$02
        cmp #<($02)
        ; 85AC BEQ tumble_recovered
        jeq tumble_recovered
        ; 85AE CLR <<$0A,X
        ldy #90
        cla
        sta (rRX),y
        ; 85B0 BRA act_fall
        jmp act_fall
fall_move:
        ; 85B2 CLR pl_limb_on
        stz pl_limb_on
        ; 85B5 LDA #$01
        lda #<($01)
        ; 85B7 STA <<3,X
        ldy #83
        sta (rRX),y
        ; 85B9 LDD <<-$0A,X
        ldy #71
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 85BB ADDD <<$0C,X
        ldy #93
        tax
        clc
        lda rB
        adc (rRX),y
        sta rB
        txa
        dey
        adc (rRX),y
        ; 85BD STD <<-$0A,X
        ldy #70
        sta (rRX),y
        iny
        tax
        lda rB
        sta (rRX),y
        sax
        ; 85BF ADDA #$10
        clc
        adc #<($10)
        ; 85C1 STD pl_upper_y
        sta pl_upper_y
        ldx rB
        stx pl_upper_y+1
        ; 85C4 LDD <<$0C,X
        ldy #93
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 85C6 SUBD #$0030
        tax
        sec
        lda rB
        sbc #<($0030)
        sta rB
        txa
        sbc #>($0030)
        ; 85C9 STD <<$0C,X
        ldy #92
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 85CB CLR <<4,X
        ldy #84
        cla
        sta (rRX),y
        ; 85CD CLR <<5,X
        ldy #85
        cla
        sta (rRX),y
        ; 85CF JSR find_floor_for_object
        jsr find_floor_for_object
        ; 85D2 BCC loc_85E7
        bcc loc_85E7
        ; 85D4 LDB <<$0B,X
        ldy #91
        tax
        lda (rRX),y
        sta rB
        sax
        ; 85D6 STB ,-S
        ldx rB
        phx
        ; 85D8 CMPA ,S+
        plx
        stx rT
        cmp rT
        ; 85DA BHI loc_85E7
        beq L154_
        bcs loc_85E7
L154_:
        ; 85DC STA <<-$0A,X
        ldy #70
        sta (rRX),y
        ; 85DE ADDA #$10
        clc
        adc #<($10)
        ; 85E0 STA pl_upper_y
        sta pl_upper_y
        ; 85E3 CLR <<$0A,X
        ldy #90
        cla
        sta (rRX),y
        ; 85E5 BRA fall_landed
        jmp fall_landed
loc_85E7:
        ; 85E7 JSR step_anim_2sprite
        jsr step_anim_2sprite
        ; 85EA RTS 
        rts
tumble_recovered:
        ; 85EB LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 85ED LDD #$0880
        ldx #<($0880)
        stx rB
        lda #>($0880)
        ; 85F0 STD <<-8,X
        ldy #72
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 85F2 LDA #$00
        lda #<($00)
        ; 85F4 STD pl_upper_code
        sta pl_upper_code
        ldx rB
        stx pl_upper_code+1
        ; 85F7 LDB <<-3,X
        ldy #77
        tax
        lda (rRX),y
        sta rB
        sax
        ; 85F9 BEQ loc_8607
        beq loc_8607
        ; 85FB ADDA #$10
        clc
        adc #<($10)
        ; 85FD LDD #$0800
        stz rB
        lda #>($0800)
        ; 8600 STD <<-8,X
        ldy #72
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 8602 LDA #$00
        lda #<($00)
        ; 8604 STD pl_upper_code
        sta pl_upper_code
        ldx rB
        stx pl_upper_code+1
loc_8607:
        ; 8607 INCA 
        inc a
        ; 8608 STA <<6,X
        ldy #86
        sta (rRX),y
        ; 860A CLRB 
        stz rB
        ; 860B STB <<$0A,X
        ldy #90
        lda rB
        sta (rRX),y
        ; 860D STB <<2,X
        ldy #82
        lda rB
        sta (rRX),y
        ; 860F STB <<3,X
        ldy #83
        lda rB
        sta (rRX),y
        ; 8611 STB <<9,X
        ldy #89
        lda rB
        sta (rRX),y
        ; 8613 STB <<4,X
        ldy #84
        lda rB
        sta (rRX),y
        ; 8615 STB <<5,X
        ldy #85
        lda rB
        sta (rRX),y
        ; 8617 STB pl_hit_by_shot
        ldx rB
        stx pl_hit_by_shot
        ; 861A STB pl_hit_event
        ldx rB
        stx pl_hit_event
        ; 861D STB cleared_3034
        ldx rB
        stx cleared_3034
        ; 8620 LDA #$20
        lda #<($20)
        ; 8622 STA pl_hit_grace
        sta pl_hit_grace
loc_8625:
        ; 8625 RTS 
        rts
player_take_hit:
        ; 8626 LDX #pl_dead
        ldx #<(pl_dead-80)
        stx rRX
        ldx #>(pl_dead-80)
        stx rRX+1
        ; 8629 LDA pl_hit_by_shot
        lda pl_hit_by_shot
        ; 862C BEQ player_take_hit_check
        beq player_take_hit_check
        ; 862E JSR snd_sfx_14
        jsr snd_sfx_14
        ; 8631 LDD #$0280
        ldx #<($0280)
        stx rB
        lda #>($0280)
        ; 8634 STD <<$0C,X
        ldy #92
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 8636 LDA #$01
        lda #<($01)
        ; 8638 STA <<2,X
        ldy #82
        sta (rRX),y
        ; 863A JMP fall_start
        jmp fall_start
player_take_hit_check:
        ; 863D LDA <<-$0E,X
        ldy #66
        lda (rRX),y
        ; 863F BEQ loc_8644
        beq loc_8644
        ; 8641 JMP player_take_hit_item
        jmp player_take_hit_item
loc_8644:
        ; 8644 LDA <<-$0F,X
        ldy #65
        lda (rRX),y
        ; 8646 CMPA #$03
        cmp #<($03)
        ; 8648 LBEQ player_die
        jeq player_die
        ; 864C LDA <<$0A,X
        ldy #90
        lda (rRX),y
        ; 864E BNE act_hit_stagger
        bne act_hit_stagger
        ; 8650 LDA #$10
        lda #<($10)
        ; 8652 STA <<9,X
        ldy #89
        sta (rRX),y
        ; 8654 CLR pl_limb_on
        stz pl_limb_on
        ; 8657 LDD #$1F17
        ldx #<($1F17)
        stx rB
        lda #>($1F17)
        ; 865A STA <<-8,X
        ldy #72
        sta (rRX),y
        ; 865C STB pl_upper_code
        ldx rB
        stx pl_upper_code
        ; 865F JSR snd_sfx_0a
        jsr snd_sfx_0a
        ; 8662 INC <<-$0F,X
        ldy #65
        lda (rRX),y
        inc a
        sta (rRX),y
        ; 8664 LDA #$0A
        lda #<($0A)
        ; 8666 STA <<$0A,X
        ldy #90
        sta (rRX),y
        ; 8668 STA <<3,X
        ldy #83
        sta (rRX),y
        ; 866A JSR damage_popup
        jsr damage_popup
act_hit_stagger:
        ; 866D LDA <<9,X
        ldy #89
        lda (rRX),y
        ; 866F CMPA #$08
        cmp #<($08)
        ; 8671 BCS stagger_tick
        jcc stagger_tick
        ; 8673 LDB hurry_active
        ldx hurry_active
        stx rB
        ; 8676 BNE loc_867D
        bne loc_867D
        ; 8678 LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 867A STA spr33E0_x
        sta spr33E0_x
loc_867D:
        ; 867D LDA <<1,X
        ldy #81
        lda (rRX),y
        ; 867F BNE knock_left
        bne knock_left
knock_right:
        ; 8681 CLRB 
        stz rB
        ; 8682 STB <<-3,X
        ldy #77
        lda rB
        sta (rRX),y
        ; 8684 STB <<1,X
        ldy #81
        lda rB
        sta (rRX),y
        ; 8686 LDD <<-$0C,X
        ldy #69
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 8688 STA <camera_target_x
        sta camera_target_x
        ; 868A CMPA #$E7
        cmp #<($E7)
        ; 868C BHI knock_left
        beq L155_
        bcs knock_left
L155_:
        ; 868E ADDD #$0300
        tax
        clc
        lda rB
        adc #<($0300)
        sta rB
        txa
        adc #>($0300)
        ; 8691 STD <<-$0C,X
        ldy #68
        sta (rRX),y
        iny
        tax
        lda rB
        sta (rRX),y
        sax
        ; 8693 ADDA #$08
        clc
        adc #<($08)
        ; 8695 STD pl_upper_x
        sta pl_upper_x
        ldx rB
        stx pl_upper_x+1
        ; 8698 LDA #$80
        lda #<($80)
        ; 869A STA <<-7,X
        ldy #73
        sta (rRX),y
        ; 869C STA pl_upper_attr
        sta pl_upper_attr
        ; 869F STA pl_limb_attr
        sta pl_limb_attr
        ; 86A2 BRA loc_86C5
        bra loc_86C5
knock_left:
        ; 86A4 LDA #$02
        lda #<($02)
        ; 86A6 STA <<-3,X
        ldy #77
        sta (rRX),y
        ; 86A8 STA <<1,X
        ldy #81
        sta (rRX),y
        ; 86AA LDD <<-$0C,X
        ldy #69
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 86AC STA <camera_target_x
        sta camera_target_x
        ; 86AE CMPA #$18
        cmp #<($18)
        ; 86B0 BCS knock_right
        bcc knock_right
        ; 86B2 SUBD #$0300
        tax
        sec
        lda rB
        sbc #<($0300)
        sta rB
        txa
        sbc #>($0300)
        ; 86B5 STD <<-$0C,X
        ldy #68
        sta (rRX),y
        iny
        tax
        lda rB
        sta (rRX),y
        sax
        ; 86B7 SUBA #$08
        sec
        sbc #<($08)
        ; 86B9 STD pl_upper_x
        sta pl_upper_x
        ldx rB
        stx pl_upper_x+1
        ; 86BC CLRA 
        cla
        ; 86BD STA <<-7,X
        ldy #73
        sta (rRX),y
        ; 86BF STA pl_upper_attr
        sta pl_upper_attr
        ; 86C2 STA pl_limb_attr
        sta pl_limb_attr
loc_86C5:
        ; 86C5 JSR find_floor_for_object
        jsr find_floor_for_object
        ; 86C8 BCS stagger_tick
        bcs stagger_tick
        ; 86CA CLRB 
        stz rB
        ; 86CB STB <<$0A,X
        ldy #90
        lda rB
        sta (rRX),y
        ; 86CD STB <<6,X
        ldy #86
        lda rB
        sta (rRX),y
        ; 86CF STB <<9,X
        ldy #89
        lda rB
        sta (rRX),y
        ; 86D1 STB <<1,X
        ldy #81
        lda rB
        sta (rRX),y
        ; 86D3 JMP act_tumble
        jmp act_tumble
stagger_tick:
        ; 86D6 DEC <<9,X
        ldy #89
        lda (rRX),y
        dec a
        sta (rRX),y
        ; 86D8 LDA <<9,X
        ldy #89
        lda (rRX),y
        ; 86DA CMPA #$08
        cmp #<($08)
        ; 86DC BHI loc_8722
        beq L156_
        bcs loc_8722
L156_:
        ; 86DE LDA <frame_count_lo
        lda frame_count_lo
        ; 86E0 ANDA #$04
        and #<($04)
        ; 86E2 BEQ loc_86EF
        beq loc_86EF
        ; 86E4 LDB #$80
        ldx #<($80)
        stx rB
        ; 86E6 LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 86E8 ADDA #$08
        clc
        adc #<($08)
        ; 86EA STA pl_upper_x
        sta pl_upper_x
        ; 86ED BRA loc_86F8
        bra loc_86F8
loc_86EF:
        ; 86EF LDB #$00
        stz rB
        ; 86F1 LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 86F3 SUBA #$08
        sec
        sbc #<($08)
        ; 86F5 STA pl_upper_x
        sta pl_upper_x
loc_86F8:
        ; 86F8 STB <<-7,X
        ldy #73
        lda rB
        sta (rRX),y
        ; 86FA STB pl_upper_attr
        ldx rB
        stx pl_upper_attr
        ; 86FD LDA <<9,X
        ldy #89
        lda (rRX),y
        ; 86FF BNE loc_8722
        bne loc_8722
        ; 8701 LDD #$0F07
        ldx #<($0F07)
        stx rB
        lda #>($0F07)
        ; 8704 STA <<-8,X
        ldy #72
        sta (rRX),y
        ; 8706 STB pl_upper_code
        ldx rB
        stx pl_upper_code
        ; 8709 LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 870B STA pl_upper_x
        sta pl_upper_x
        ; 870E STA <<6,X
        ldy #86
        sta (rRX),y
        ; 8710 CLRA 
        cla
        ; 8711 STA <<$0A,X
        ldy #90
        sta (rRX),y
        ; 8713 STA <<9,X
        ldy #89
        sta (rRX),y
        ; 8715 STA <<3,X
        ldy #83
        sta (rRX),y
        ; 8717 STA <<1,X
        ldy #81
        sta (rRX),y
        ; 8719 STA <<4,X
        ldy #84
        sta (rRX),y
        ; 871B STA <<5,X
        ldy #85
        sta (rRX),y
        ; 871D LDA #$20
        lda #<($20)
        ; 871F STA pl_hit_grace
        sta pl_hit_grace
loc_8722:
        ; 8722 RTS 
        rts
player_die:
        ; 8723 LDD #$0100
        stz rB
        lda #>($0100)
        ; 8726 STA <round_end_flag
        sta round_end_flag
        ; 8728 LDA <boss_round
        lda boss_round
        ; 872A CMPA #$02
        cmp #<($02)
        ; 872C BNE loc_8730
        bne loc_8730
        ; 872E STB <boss_round
        ldx rB
        stx boss_round
loc_8730:
        ; 8730 STB item_on
        ldx rB
        stx item_on
        ; 8733 STB contact_lock
        ldx rB
        stx contact_lock
        ; 8736 RTS 
        rts
player_step_with_item:
        ; 8737 LDA item_type
        lda item_type
        ; 873A CMPA #$02
        cmp #<($02)
        ; 873C BEQ item_mode_shoot
        beq item_mode_shoot
        ; 873E CMPA #$03
        cmp #<($03)
        ; 8740 BEQ item_mode_orbit
        beq item_mode_orbit
        ; 8742 BRA item_mode_carry
        bra item_mode_carry
item_mode_shoot:
        ; 8744 LDA #$02
        lda #<($02)
        ; 8746 STA item_mode
        sta item_mode
        ; 8749 JMP player_step
        jmp player_step
item_mode_orbit:
        ; 874C LDA #$03
        lda #<($03)
        ; 874E STA item_mode
        sta item_mode
        ; 8751 JMP player_step
        jmp player_step
item_mode_carry:
        ; 8754 CLR pl_limb_on
        stz pl_limb_on
        ; 8757 LDX #pl_dead
        ldx #<(pl_dead-80)
        stx rRX
        ldx #>(pl_dead-80)
        stx rRX+1
        ; 875A LDA #$01
        lda #<($01)
        ; 875C STA item_on
        sta item_on
        ; 875F LDA <<-$0A,X
        ldy #70
        lda (rRX),y
        ; 8761 CMPA item_y
        cmp item_y
        ; 8764 BNE loc_876E
        bne loc_876E
        ; 8766 LDA <<3,X
        ldy #83
        lda (rRX),y
        ; 8768 BNE loc_876E
        bne loc_876E
        ; 876A LDA <<-2,X
        ldy #78
        lda (rRX),y
        ; 876C BNE loc_8798
        bne loc_8798
loc_876E:
        ; 876E LDA <<-3,X
        ldy #77
        lda (rRX),y
        ; 8770 BNE item_follow_left
        bne item_follow_left
item_follow_right:
        ; 8772 LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 8774 SUBA #$10
        sec
        sbc #<($10)
        ; 8776 STA item_x
        sta item_x
        ; 8779 LDA <<-$0A,X
        ldy #70
        lda (rRX),y
        ; 877B STA item_y
        sta item_y
        ; 877E LDD #$0480
        ldx #<($0480)
        stx rB
        lda #>($0480)
        ; 8781 STD item_code
        sta item_code
        ldx rB
        stx item_code+1
        ; 8784 BRA loc_8798
        bra loc_8798
item_follow_left:
        ; 8786 LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 8788 ADDA #$10
        clc
        adc #<($10)
        ; 878A STA item_x
        sta item_x
        ; 878D LDA <<-$0A,X
        ldy #70
        lda (rRX),y
        ; 878F STA item_y
        sta item_y
        ; 8792 LDD #$0400
        stz rB
        lda #>($0400)
        ; 8795 STD item_code
        sta item_code
        ldx rB
        stx item_code+1
loc_8798:
        ; 8798 JSR item_action_dispatch
        jsr item_action_dispatch
item_blink:
        ; 879B LDA item_type
        lda item_type
        ; 879E LDB item_attr
        ldx item_attr
        stx rB
        ; 87A1 LDB item_attr
        ldx item_attr
        stx rB
        ; 87A4 ANDB #$80
        lda rB
        and #<($80)
        sta rB
        ; 87A6 ORB #$00
        lda rB
        ora #<($00)
        sta rB
        ; 87A8 STB item_attr
        ldx rB
        stx item_attr
        ; 87AB LDA <<-$0E,X
        ldy #66
        lda (rRX),y
        ; 87AD CMPA #$20
        cmp #<($20)
        ; 87AF BHI loc_87C7
        beq L157_
        bcs loc_87C7
L157_:
        ; 87B1 LDB <frame_count_lo
        ldx frame_count_lo
        stx rB
        ; 87B3 ANDB #$03
        lda rB
        and #<($03)
        sta rB
        ; 87B5 BNE loc_87C7
        bne loc_87C7
        ; 87B7 LDA item_type
        lda item_type
        ; 87BA LDB item_attr
        ldx item_attr
        stx rB
        ; 87BD LDB item_attr
        ldx item_attr
        stx rB
        ; 87C0 ANDB #$80
        lda rB
        and #<($80)
        sta rB
        ; 87C2 ORB #$02
        lda rB
        ora #<($02)
        sta rB
        ; 87C4 STB item_attr
        ldx rB
        stx item_attr
loc_87C7:
        ; 87C7 RTS 
        rts
item_action_dispatch:
        ; 87C8 LDA <<$0A,X
        ldy #90
        lda (rRX),y
        ; 87CA BNE loc_87DA
        bne loc_87DA
        ; 87CC LDD #$0300
        stz rB
        lda #>($0300)
        ; 87CF STD <<$0C,X
        ldy #92
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 87D1 LDD #$0580
        ldx #<($0580)
        stx rB
        lda #>($0580)
        ; 87D4 STD <<$0E,X
        ldy #94
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 87D6 LDA <<-$0A,X
        ldy #70
        lda (rRX),y
        ; 87D8 STA <<$0B,X
        ldy #91
        sta (rRX),y
loc_87DA:
        ; 87DA LDB #$01
        ldx #<($01)
        stx rB
        ; 87DC LDA <ctrl_play_old
        lda ctrl_play_old
        ; 87DE COMA 
        eor #$FF
        ; 87DF ANDA <ctrl_play
        and ctrl_play
        ; 87E1 BITA #$01
        bit #<($01)
        ; 87E3 BEQ loc_87E7
        beq loc_87E7
        ; 87E5 STB <<6,X
        ldy #86
        tax
        lda rB
        sta (rRX),y
        sax
loc_87E7:
        ; 87E7 BITA #$02
        bit #<($02)
        ; 87E9 BEQ loc_87ED
        beq loc_87ED
        ; 87EB STB <<6,X
        ldy #86
        tax
        lda rB
        sta (rRX),y
        sax
loc_87ED:
        ; 87ED BITA #$20
        bit #<($20)
        ; 87EF BEQ loc_87F5
        beq loc_87F5
        ; 87F1 LDB #$01
        ldx #<($01)
        stx rB
        ; 87F3 STB <<4,X
        ldy #84
        tax
        lda rB
        sta (rRX),y
        sax
loc_87F5:
        ; 87F5 BITA #$10
        bit #<($10)
        ; 87F7 BEQ loc_87FB
        beq loc_87FB
        ; 87F9 STB <<5,X
        ldy #85
        lda rB
        sta (rRX),y
loc_87FB:
        ; 87FB LDU #player_state_alt_tbl
        ldx #<(player_state_alt_tbl-80)
        stx rRU
        ldx #>(player_state_alt_tbl-80)
        stx rRU+1
        ; 87FE LDA <<$0A,X
        ldy #90
        lda (rRX),y
        ; 8800 LSLA 
        asl a
        ; 8801 JMP [A,U]
        clc
        adc #80
        tay
        lda (rRU),y
        sta rJ+1
        iny
        lda (rRU),y
        sta rJ
        jmp (rJ+$2000)
itm_idle_walk:
        ; 8803 LDA <ctrl_play
        lda ctrl_play
        ; 8805 BITA #$04
        bit #<($04)
        ; 8807 BNE itm_try_floor_up
        bne itm_try_floor_up
        ; 8809 BITA #$08
        bit #<($08)
        ; 880B BNE itm_try_floor_down
        bne itm_try_floor_down
        ; 880D LDA <ctrl_play
        lda ctrl_play
        ; 880F BITA #$01
        bit #<($01)
        ; 8811 LBNE itm_walk_left
        jne itm_walk_left
        ; 8815 BITA #$02
        bit #<($02)
        ; 8817 LBNE itm_walk_right
        jne itm_walk_right
        ; 881B LDA <<4,X
        ldy #84
        lda (rRX),y
        ; 881D LBNE itm_jump
        jne itm_jump
        ; 8821 LDA <<5,X
        ldy #85
        lda (rRX),y
        ; 8823 LBNE itm_swing
        jne itm_swing
        ; 8827 LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 8829 STA pl_upper_x
        sta pl_upper_x
        ; 882C LDA <<-$0A,X
        ldy #70
        lda (rRX),y
        ; 882E ADDA #$10
        clc
        adc #<($10)
        ; 8830 STA pl_upper_y
        sta pl_upper_y
        ; 8833 RTS 
        rts
itm_try_floor_up:
        ; 8834 LDB <<$0B,X
        ldy #91
        lda (rRX),y
        sta rB
        ; 8836 CMPB #$A0
        ldx rB
        cpx #<($A0)
        ; 8838 BNE itm_floor_up
        bne itm_floor_up
        ; 883A BRA loc_8853
        bra loc_8853
itm_try_floor_down:
        ; 883C LDB <<$0B,X
        ldy #91
        lda (rRX),y
        sta rB
        ; 883E CMPB #$20
        ldx rB
        cpx #<($20)
        ; 8840 LBNE itm_floor_down
        jne itm_floor_down
        ; 8844 CLR <<$0A,X
        ldy #90
        cla
        sta (rRX),y
        ; 8846 LDA <<4,X
        ldy #84
        lda (rRX),y
        ; 8848 LBNE itm_jump
        jne itm_jump
        ; 884C LDA <<5,X
        ldy #85
        lda (rRX),y
        ; 884E LBNE itm_swing
        jne itm_swing
        ; 8852 RTS 
        rts
loc_8853:
        ; 8853 CLR <<$0A,X
        ldy #90
        cla
        sta (rRX),y
        ; 8855 JMP itm_jump
        jmp itm_jump
itm_floor_up:
        ; 8858 LDA <<$0A,X
        ldy #90
        lda (rRX),y
        ; 885A BNE loc_8873
        bne loc_8873
        ; 885C CLR pl_limb_on
        stz pl_limb_on
        ; 885F LDD #$0A02
        ldx #<($0A02)
        stx rB
        lda #>($0A02)
        ; 8862 STA <<-8,X
        ldy #72
        sta (rRX),y
        ; 8864 STB pl_upper_code
        ldx rB
        stx pl_upper_code
        ; 8867 STB pl_upper_on
        ldx rB
        stx pl_upper_on
        ; 886A LDA #$04
        lda #<($04)
        ; 886C STA item_code
        sta item_code
        ; 886F LDA #$01
        lda #<($01)
        ; 8871 STA <<$0A,X
        ldy #90
        sta (rRX),y
loc_8873:
        ; 8873 LDA #$01
        lda #<($01)
        ; 8875 STA <<3,X
        ldy #83
        sta (rRX),y
        ; 8877 LDA <<-$0A,X
        ldy #70
        lda (rRX),y
        ; 8879 CMPA #$F0
        cmp #<($F0)
        ; 887B BCS itm_floor_up_move
        bcc itm_floor_up_move
        ; 887D LDD <<$0E,X
        ldy #95
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 887F SUBD #$0038
        tax
        sec
        lda rB
        sbc #<($0038)
        sta rB
        txa
        sbc #>($0038)
        ; 8882 STD <<$0E,X
        ldy #94
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 8884 LDA <<$0E,X
        ldy #94
        lda (rRX),y
        ; 8886 LBPL loc_88DD
        jpl loc_88DD
itm_floor_up_move:
        ; 888A LDD <<-$0A,X
        ldy #71
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 888C ADDD <<$0E,X
        ldy #95
        tax
        clc
        lda rB
        adc (rRX),y
        sta rB
        txa
        dey
        adc (rRX),y
        ; 888E STD <<-$0A,X
        ldy #70
        sta (rRX),y
        iny
        tax
        lda rB
        sta (rRX),y
        sax
        ; 8890 STD item_y
        sta item_y
        ldx rB
        stx item_y+1
        ; 8893 ADDA #$10
        clc
        adc #<($10)
        ; 8895 STD pl_upper_y
        sta pl_upper_y
        ldx rB
        stx pl_upper_y+1
        ; 8898 LDD <<$0E,X
        ldy #95
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 889A SUBD #$0038
        tax
        sec
        lda rB
        sbc #<($0038)
        sta rB
        txa
        sbc #>($0038)
        ; 889D STD <<$0E,X
        ldy #94
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 889F LDA <<$0E,X
        ldy #94
        lda (rRX),y
        ; 88A1 LBPL loc_88DD
        bpl loc_88DD
        ; 88A5 JSR find_floor_for_object
        jsr find_floor_for_object
        ; 88A8 LBCC loc_88DD
        bcc loc_88DD
        ; 88AC CLRB 
        stz rB
        ; 88AD STB <<4,X
        ldy #84
        tax
        lda rB
        sta (rRX),y
        sax
        ; 88AF STB <<3,X
        ldy #83
        tax
        lda rB
        sta (rRX),y
        sax
        ; 88B1 LDB <<2,X
        ldy #82
        tax
        lda (rRX),y
        sta rB
        sax
        ; 88B3 BNE loc_88BF
        bne loc_88BF
        ; 88B5 LDB <<5,X
        ldy #85
        tax
        lda (rRX),y
        sta rB
        sax
        ; 88B7 BEQ loc_88BF
        beq loc_88BF
        ; 88B9 LDB #$02
        ldx #<($02)
        stx rB
        ; 88BB STB <<5,X
        ldy #85
        tax
        lda rB
        sta (rRX),y
        sax
        ; 88BD BRA loc_88C6
        bra loc_88C6
loc_88BF:
        ; 88BF CLRB 
        stz rB
        ; 88C0 STB <<$0A,X
        ldy #90
        tax
        lda rB
        sta (rRX),y
        sax
        ; 88C2 STB <<2,X
        ldy #82
        tax
        lda rB
        sta (rRX),y
        sax
        ; 88C4 STB <<5,X
        ldy #85
        tax
        lda rB
        sta (rRX),y
        sax
loc_88C6:
        ; 88C6 STA <<-$0A,X
        ldy #70
        sta (rRX),y
        ; 88C8 STA item_y
        sta item_y
        ; 88CB ADDA #$10
        clc
        adc #<($10)
        ; 88CD STA pl_upper_y
        sta pl_upper_y
        ; 88D0 LDD #$0901
        ldx #<($0901)
        stx rB
        lda #>($0901)
        ; 88D3 STA <<-8,X
        ldy #72
        sta (rRX),y
        ; 88D5 STB pl_upper_code
        ldx rB
        stx pl_upper_code
        ; 88D8 LDA #$04
        lda #<($04)
        ; 88DA STA item_code
        sta item_code
loc_88DD:
        ; 88DD LDA <<5,X
        ldy #85
        lda (rRX),y
        ; 88DF LBNE itm_jump_attack
        jne itm_jump_attack
        ; 88E3 RTS 
        rts
itm_floor_down:
        ; 88E4 LDA <<3,X
        ldy #83
        lda (rRX),y
        ; 88E6 BNE itm_floor_down_move
        bne itm_floor_down_move
        ; 88E8 CLR pl_limb_on
        stz pl_limb_on
        ; 88EB LDA #$02
        lda #<($02)
        ; 88ED STA <<$0A,X
        ldy #90
        sta (rRX),y
        ; 88EF LDD #$0100
        stz rB
        lda #>($0100)
        ; 88F2 STD <<$0C,X
        ldy #92
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 88F4 LDD #$0A02
        ldx #<($0A02)
        stx rB
        lda #>($0A02)
        ; 88F7 STA <<-8,X
        ldy #72
        sta (rRX),y
        ; 88F9 STB pl_upper_code
        ldx rB
        stx pl_upper_code
        ; 88FC STB pl_upper_on
        ldx rB
        stx pl_upper_on
        ; 88FF LDA #$04
        lda #<($04)
        ; 8901 STA item_code
        sta item_code
itm_floor_down_move:
        ; 8904 LDA #$01
        lda #<($01)
        ; 8906 STA <<3,X
        ldy #83
        sta (rRX),y
        ; 8908 LDD <<-$0A,X
        ldy #71
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 890A ADDD <<$0C,X
        ldy #93
        tax
        clc
        lda rB
        adc (rRX),y
        sta rB
        txa
        dey
        adc (rRX),y
        ; 890C STD <<-$0A,X
        ldy #70
        sta (rRX),y
        iny
        tax
        lda rB
        sta (rRX),y
        sax
        ; 890E STD item_y
        sta item_y
        ldx rB
        stx item_y+1
        ; 8911 ADDA #$10
        clc
        adc #<($10)
        ; 8913 STD pl_upper_y
        sta pl_upper_y
        ldx rB
        stx pl_upper_y+1
        ; 8916 LDD <<$0C,X
        ldy #93
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 8918 SUBD #$0030
        tax
        sec
        lda rB
        sbc #<($0030)
        sta rB
        txa
        sbc #>($0030)
        ; 891B STD <<$0C,X
        ldy #92
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 891D LDA <<$0C,X
        ldy #92
        lda (rRX),y
        ; 891F BMI loc_8957
        bmi loc_8957
        ; 8921 LDA <<$0B,X
        ldy #91
        lda (rRX),y
        ; 8923 SUBA #$08
        sec
        sbc #<($08)
        ; 8925 CMPA <<-$0A,X
        ldy #70
        cmp (rRX),y
        ; 8927 LBHI loc_8957
        beq L158_
        bcs loc_8957
L158_:
        ; 892B LDA <ctrl_play
        lda ctrl_play
        ; 892D BITA #$08
        bit #<($08)
        ; 892F BNE loc_89A1
        jne loc_89A1
        ; 8931 LDA <<$0B,X
        ldy #91
        lda (rRX),y
        ; 8933 STA <<-$0A,X
        ldy #70
        sta (rRX),y
        ; 8935 STA item_y
        sta item_y
        ; 8938 ADDA #$10
        clc
        adc #<($10)
        ; 893A STA pl_upper_y
        sta pl_upper_y
        ; 893D LDD #$0901
        ldx #<($0901)
        stx rB
        lda #>($0901)
        ; 8940 STA <<-8,X
        ldy #72
        sta (rRX),y
        ; 8942 STB pl_upper_code
        ldx rB
        stx pl_upper_code
        ; 8945 LDA #$04
        lda #<($04)
        ; 8947 STA item_code
        sta item_code
        ; 894A CLRB 
        stz rB
        ; 894B STB <<4,X
        ldy #84
        lda rB
        sta (rRX),y
        ; 894D STB <<3,X
        ldy #83
        lda rB
        sta (rRX),y
        ; 894F CLRB 
        stz rB
        ; 8950 STB <<$0A,X
        ldy #90
        lda rB
        sta (rRX),y
        ; 8952 STB <<2,X
        ldy #82
        lda rB
        sta (rRX),y
        ; 8954 STB <<5,X
        ldy #85
        lda rB
        sta (rRX),y
        ; 8956 RTS 
        rts
loc_8957:
        ; 8957 LDA <<$0B,X
        ldy #91
        lda (rRX),y
        ; 8959 SUBA #$0D
        sec
        sbc #<($0D)
        ; 895B CMPA <<-$0A,X
        ldy #70
        cmp (rRX),y
        ; 895D LBCS loc_899B
        bcc loc_899B
        ; 8961 JSR find_floor_for_object
        jsr find_floor_for_object
        ; 8964 LBCC loc_899B
        bcc loc_899B
        ; 8968 CLRB 
        stz rB
        ; 8969 STB <<4,X
        ldy #84
        tax
        lda rB
        sta (rRX),y
        sax
        ; 896B STB <<3,X
        ldy #83
        tax
        lda rB
        sta (rRX),y
        sax
        ; 896D LDB <<2,X
        ldy #82
        tax
        lda (rRX),y
        sta rB
        sax
        ; 896F BNE loc_897B
        bne loc_897B
        ; 8971 LDB <<5,X
        ldy #85
        tax
        lda (rRX),y
        sta rB
        sax
        ; 8973 BEQ loc_897B
        beq loc_897B
        ; 8975 LDB #$02
        ldx #<($02)
        stx rB
        ; 8977 STB <<5,X
        ldy #85
        tax
        lda rB
        sta (rRX),y
        sax
        ; 8979 BRA loc_8984
        bra loc_8984
loc_897B:
        ; 897B CLRB 
        stz rB
        ; 897C STB <<$0A,X
        ldy #90
        tax
        lda rB
        sta (rRX),y
        sax
        ; 897E STB <<2,X
        ldy #82
        tax
        lda rB
        sta (rRX),y
        sax
        ; 8980 STB <<5,X
        ldy #85
        tax
        lda rB
        sta (rRX),y
        sax
        ; 8982 STB <<8,X
        ldy #88
        tax
        lda rB
        sta (rRX),y
        sax
loc_8984:
        ; 8984 STA <<-$0A,X
        ldy #70
        sta (rRX),y
        ; 8986 STA item_y
        sta item_y
        ; 8989 ADDA #$10
        clc
        adc #<($10)
        ; 898B STA pl_upper_y
        sta pl_upper_y
        ; 898E LDD #$0901
        ldx #<($0901)
        stx rB
        lda #>($0901)
        ; 8991 STA <<-8,X
        ldy #72
        sta (rRX),y
        ; 8993 STB pl_upper_code
        ldx rB
        stx pl_upper_code
        ; 8996 LDA #$04
        lda #<($04)
        ; 8998 STA item_code
        sta item_code
loc_899B:
        ; 899B LDA <<5,X
        ldy #85
        lda (rRX),y
        ; 899D LBNE itm_jump_attack
        jne itm_jump_attack
loc_89A1:
        ; 89A1 RTS 
        rts
itm_walk_right:
        ; 89A2 LDA <<$0A,X
        ldy #90
        lda (rRX),y
        ; 89A4 BNE itm_walk_right_move
        bne itm_walk_right_move
        ; 89A6 LDA #$80
        lda #<($80)
        ; 89A8 STA item_attr
        sta item_attr
        ; 89AB LDA <<-$0A,X
        ldy #70
        lda (rRX),y
        ; 89AD ADDA #$10
        clc
        adc #<($10)
        ; 89AF STA pl_upper_y
        sta pl_upper_y
        ; 89B2 LDA #$04
        lda #<($04)
        ; 89B4 STA <<$0A,X
        ldy #90
        sta (rRX),y
itm_walk_right_move:
        ; 89B6 CLR <<-3,X
        ldy #77
        cla
        sta (rRX),y
        ; 89B8 LDD <<-$0C,X
        ldy #69
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 89BA STA <camera_target_x
        sta camera_target_x
        ; 89BC CMPA #$E7
        cmp #<($E7)
        ; 89BE LBHI itm_walk_floor_check
        beq L159_
        jcs itm_walk_floor_check
L159_:
        ; 89C2 ADDD pl_item_walk_speed
        tax
        clc
        lda rB
        adc pl_item_walk_speed+1
        sta rB
        txa
        adc pl_item_walk_speed
        ; 89C5 STD <<-$0C,X
        ldy #68
        sta (rRX),y
        iny
        tax
        lda rB
        sta (rRX),y
        sax
        ; 89C7 STD pl_upper_x
        sta pl_upper_x
        ldx rB
        stx pl_upper_x+1
        ; 89CA LDA <<6,X
        ldy #86
        lda (rRX),y
        ; 89CC BEQ loc_89D2
        beq loc_89D2
        ; 89CE INC <<-2,X
        ldy #78
        lda (rRX),y
        inc a
        sta (rRX),y
        ; 89D0 BRA loc_8A36
        jmp loc_8A36
loc_89D2:
        ; 89D2 LDA <<-2,X
        ldy #78
        lda (rRX),y
        ; 89D4 BEQ loc_89E3
        beq loc_89E3
        ; 89D6 LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 89D8 SUBA item_x
        sec
        sbc item_x
        ; 89DB ADDA #$10
        clc
        adc #<($10)
        ; 89DD CMPA #$20
        cmp #<($20)
        ; 89DF BCS loc_8A36
        jcc loc_8A36
        ; 89E1 CLR <<-2,X
        ldy #78
        cla
        sta (rRX),y
loc_89E3:
        ; 89E3 LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 89E5 SUBA #$10
        sec
        sbc #<($10)
        ; 89E7 STD item_x
        sta item_x
        ldx rB
        stx item_x+1
        ; 89EA BRA loc_8A36
        jmp loc_8A36
itm_walk_left:
        ; 89EC LDA <<$0A,X
        ldy #90
        lda (rRX),y
        ; 89EE BNE itm_walk_left_move
        bne itm_walk_left_move
        ; 89F0 LDA #$00
        lda #<($00)
        ; 89F2 STA item_attr
        sta item_attr
        ; 89F5 LDA <<-$0A,X
        ldy #70
        lda (rRX),y
        ; 89F7 ADDA #$10
        clc
        adc #<($10)
        ; 89F9 STA pl_upper_y
        sta pl_upper_y
        ; 89FC LDA #$05
        lda #<($05)
        ; 89FE STA <<$0A,X
        ldy #90
        sta (rRX),y
itm_walk_left_move:
        ; 8A00 LDA #$02
        lda #<($02)
        ; 8A02 STA <<-3,X
        ldy #77
        sta (rRX),y
        ; 8A04 LDD <<-$0C,X
        ldy #69
        dey
        lda (rRX),y
        ; 8A06 STA <camera_target_x
        sta camera_target_x
        ; 8A08 CMPA #$18
        cmp #<($18)
        ; 8A0A BCS itm_walk_floor_check
        bcc itm_walk_floor_check
        ; 8A0C LDD <<-$0C,X
        ldy #69
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 8A0E SUBD pl_item_walk_speed
        tax
        sec
        lda rB
        sbc pl_item_walk_speed+1
        sta rB
        txa
        sbc pl_item_walk_speed
        ; 8A11 STD <<-$0C,X
        ldy #68
        sta (rRX),y
        iny
        tax
        lda rB
        sta (rRX),y
        sax
        ; 8A13 STD pl_upper_x
        sta pl_upper_x
        ldx rB
        stx pl_upper_x+1
        ; 8A16 LDA <<6,X
        ldy #86
        lda (rRX),y
        ; 8A18 BEQ loc_8A1E
        beq loc_8A1E
        ; 8A1A INC <<-2,X
        ldy #78
        lda (rRX),y
        inc a
        sta (rRX),y
        ; 8A1C BRA loc_8A36
        bra loc_8A36
loc_8A1E:
        ; 8A1E LDA <<-2,X
        ldy #78
        lda (rRX),y
        ; 8A20 BEQ loc_8A2F
        beq loc_8A2F
        ; 8A22 LDA item_x
        lda item_x
        ; 8A25 SUBA <<-$0C,X
        ldy #68
        sec
        sbc (rRX),y
        ; 8A27 ADDA #$10
        clc
        adc #<($10)
        ; 8A29 CMPA #$20
        cmp #<($20)
        ; 8A2B BCS loc_8A36
        bcc loc_8A36
        ; 8A2D CLR <<-2,X
        ldy #78
        cla
        sta (rRX),y
loc_8A2F:
        ; 8A2F LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 8A31 ADDA #$10
        clc
        adc #<($10)
        ; 8A33 STA item_x
        sta item_x
loc_8A36:
        ; 8A36 LDA <<6,X
        ldy #86
        lda (rRX),y
        ; 8A38 BEQ itm_walk_floor_check
        beq itm_walk_floor_check
        ; 8A3A LDU #player_anim_tbl
        ldx #<(player_anim_tbl-80)
        stx rRU
        ldx #>(player_anim_tbl-80)
        stx rRU+1
        ; 8A3D LDB <<-3,X
        ldy #77
        lda (rRX),y
        sta rB
        ; 8A3F JSR start_anim_2sprite
        jsr start_anim_2sprite
itm_walk_floor_check:
        ; 8A42 LDA <<3,X
        ldy #83
        lda (rRX),y
        ; 8A44 BNE loc_8A58
        bne loc_8A58
        ; 8A46 LDA #$04
        lda #<($04)
        ; 8A48 STA item_code
        sta item_code
        ; 8A4B JSR find_floor_for_object
        jsr find_floor_for_object
        ; 8A4E BCS loc_8A5D
        bcs loc_8A5D
        ; 8A50 CLRB 
        stz rB
        ; 8A51 STB <<$0A,X
        ldy #90
        lda rB
        sta (rRX),y
        ; 8A53 STB <<6,X
        ldy #86
        lda rB
        sta (rRX),y
        ; 8A55 JMP itm_tumble
        jmp itm_tumble
loc_8A58:
        ; 8A58 LDA #$04
        lda #<($04)
        ; 8A5A STA item_code
        sta item_code
loc_8A5D:
        ; 8A5D LDA <<4,X
        ldy #84
        lda (rRX),y
        ; 8A5F BNE loc_8A68
        bne loc_8A68
        ; 8A61 LDA <<5,X
        ldy #85
        lda (rRX),y
        ; 8A63 BNE loc_8A68
        bne loc_8A68
        ; 8A65 JSR step_anim_2sprite
        jsr step_anim_2sprite
loc_8A68:
        ; 8A68 LDA <<4,X
        ldy #84
        lda (rRX),y
        ; 8A6A BNE loc_8A9C
        bne loc_8A9C
        ; 8A6C LDA <<5,X
        ldy #85
        lda (rRX),y
        ; 8A6E CMPA #$02
        cmp #<($02)
        ; 8A70 BEQ loc_8A9C
        beq loc_8A9C
        ; 8A72 CLRB 
        stz rB
        ; 8A73 STB <<$0A,X
        ldy #90
        lda rB
        sta (rRX),y
        ; 8A75 STB <<3,X
        ldy #83
        lda rB
        sta (rRX),y
        ; 8A77 STB <<6,X
        ldy #86
        lda rB
        sta (rRX),y
        ; 8A79 LDA <<5,X
        ldy #85
        lda (rRX),y
        ; 8A7B LBNE itm_swing
        jne itm_swing
        ; 8A7F RTS 
        rts
itm_jump:
        ; 8A80 LDA <<$0A,X
        ldy #90
        lda (rRX),y
        ; 8A82 CMPA #$03
        cmp #<($03)
        ; 8A84 BEQ loc_8A9C
        beq loc_8A9C
        ; 8A86 LDA <<$0A,X
        ldy #90
        lda (rRX),y
        ; 8A88 CMPA #$04
        cmp #<($04)
        ; 8A8A LBEQ itm_walk_right_move
        jeq itm_walk_right_move
        ; 8A8E CMPA #$05
        cmp #<($05)
        ; 8A90 LBEQ itm_walk_left_move
        jeq itm_walk_left_move
        ; 8A94 CMPA #$07
        cmp #<($07)
        ; 8A96 BEQ loc_8A9C
        beq loc_8A9C
        ; 8A98 LDA #$03
        lda #<($03)
        ; 8A9A STA <<$0A,X
        ldy #90
        sta (rRX),y
loc_8A9C:
        ; 8A9C LDA <<3,X
        ldy #83
        lda (rRX),y
        ; 8A9E BNE loc_8AAD
        bne loc_8AAD
        ; 8AA0 LDD #$0A02
        ldx #<($0A02)
        stx rB
        lda #>($0A02)
        ; 8AA3 STA <<-8,X
        ldy #72
        sta (rRX),y
        ; 8AA5 STB pl_upper_code
        ldx rB
        stx pl_upper_code
        ; 8AA8 LDA #$04
        lda #<($04)
        ; 8AAA STA item_code
        sta item_code
loc_8AAD:
        ; 8AAD LDA #$01
        lda #<($01)
        ; 8AAF STA <<3,X
        ldy #83
        sta (rRX),y
        ; 8AB1 LDA <<-$0A,X
        ldy #70
        lda (rRX),y
        ; 8AB3 CMPA #$F0
        cmp #<($F0)
        ; 8AB5 BCS loc_8AC4
        bcc loc_8AC4
        ; 8AB7 LDD <<$0C,X
        ldy #93
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 8AB9 SUBD #$0038
        tax
        sec
        lda rB
        sbc #<($0038)
        sta rB
        txa
        sbc #>($0038)
        ; 8ABC STD <<$0C,X
        ldy #92
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 8ABE LDA <<$0C,X
        ldy #92
        lda (rRX),y
        ; 8AC0 LBPL loc_88DD
        jpl loc_88DD
loc_8AC4:
        ; 8AC4 LDD <<-$0A,X
        ldy #71
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 8AC6 ADDD <<$0C,X
        ldy #93
        tax
        clc
        lda rB
        adc (rRX),y
        sta rB
        txa
        dey
        adc (rRX),y
        ; 8AC8 STD <<-$0A,X
        ldy #70
        sta (rRX),y
        iny
        tax
        lda rB
        sta (rRX),y
        sax
        ; 8ACA STD item_y
        sta item_y
        ldx rB
        stx item_y+1
        ; 8ACD ADDA #$10
        clc
        adc #<($10)
        ; 8ACF STD pl_upper_y
        sta pl_upper_y
        ldx rB
        stx pl_upper_y+1
        ; 8AD2 LDD <<$0C,X
        ldy #93
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 8AD4 SUBD #$0028
        tax
        sec
        lda rB
        sbc #<($0028)
        sta rB
        txa
        sbc #>($0028)
        ; 8AD7 STD <<$0C,X
        ldy #92
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 8AD9 LDA <<$0C,X
        ldy #92
        lda (rRX),y
        ; 8ADB BPL loc_8B15
        bpl loc_8B15
        ; 8ADD JSR find_floor_for_object
        jsr find_floor_for_object
        ; 8AE0 BCC loc_8B15
        bcc loc_8B15
        ; 8AE2 CLRB 
        stz rB
        ; 8AE3 STB <<3,X
        ldy #83
        tax
        lda rB
        sta (rRX),y
        sax
        ; 8AE5 STB <<4,X
        ldy #84
        tax
        lda rB
        sta (rRX),y
        sax
        ; 8AE7 LDB <<2,X
        ldy #82
        tax
        lda (rRX),y
        sta rB
        sax
        ; 8AE9 BNE loc_8AF5
        bne loc_8AF5
        ; 8AEB LDB <<5,X
        ldy #85
        tax
        lda (rRX),y
        sta rB
        sax
        ; 8AED BEQ loc_8AF5
        beq loc_8AF5
        ; 8AEF LDB #$02
        ldx #<($02)
        stx rB
        ; 8AF1 STB <<5,X
        ldy #85
        tax
        lda rB
        sta (rRX),y
        sax
        ; 8AF3 BRA loc_8AFE
        bra loc_8AFE
loc_8AF5:
        ; 8AF5 CLRB 
        stz rB
        ; 8AF6 STB <<$0A,X
        ldy #90
        tax
        lda rB
        sta (rRX),y
        sax
        ; 8AF8 STB <<2,X
        ldy #82
        tax
        lda rB
        sta (rRX),y
        sax
        ; 8AFA STB <<5,X
        ldy #85
        tax
        lda rB
        sta (rRX),y
        sax
        ; 8AFC STB <<8,X
        ldy #88
        tax
        lda rB
        sta (rRX),y
        sax
loc_8AFE:
        ; 8AFE STA <<-$0A,X
        ldy #70
        sta (rRX),y
        ; 8B00 STA item_y
        sta item_y
        ; 8B03 ADDA #$10
        clc
        adc #<($10)
        ; 8B05 STA pl_upper_y
        sta pl_upper_y
        ; 8B08 LDD #$0901
        ldx #<($0901)
        stx rB
        lda #>($0901)
        ; 8B0B STA <<-8,X
        ldy #72
        sta (rRX),y
        ; 8B0D STB pl_upper_code
        ldx rB
        stx pl_upper_code
        ; 8B10 LDA #$04
        lda #<($04)
        ; 8B12 STA item_code
        sta item_code
loc_8B15:
        ; 8B15 LDA <<5,X
        ldy #85
        lda (rRX),y
        ; 8B17 BNE itm_jump_attack
        bne itm_jump_attack
        ; 8B19 RTS 
        rts
itm_jump_attack:
        ; 8B1A LDA <<2,X
        ldy #82
        lda (rRX),y
        ; 8B1C LBNE loc_8C33
        jne loc_8C33
        ; 8B20 LDA <<9,X
        ldy #89
        lda (rRX),y
        ; 8B22 BNE loc_8B2B
        bne loc_8B2B
        ; 8B24 LDA #$19
        lda #<($19)
        ; 8B26 STA <<9,X
        ldy #89
        sta (rRX),y
        ; 8B28 JSR snd_sfx_0e
        jsr snd_sfx_0e
loc_8B2B:
        ; 8B2B DEC <<9,X
        ldy #89
        lda (rRX),y
        dec a
        sta (rRX),y
        ; 8B2D LDA <<9,X
        ldy #89
        lda (rRX),y
        ; 8B2F CMPA #$16
        cmp #<($16)
        ; 8B31 BLS loc_8B66
        bcc loc_8B66
        beq loc_8B66
        ; 8B33 LDA <<-$0A,X
        ldy #70
        lda (rRX),y
        ; 8B35 ADDA #$10
        clc
        adc #<($10)
        ; 8B37 STA pl_upper_y
        sta pl_upper_y
        ; 8B3A STA item_y
        sta item_y
        ; 8B3D LDD #$0A02
        ldx #<($0A02)
        stx rB
        lda #>($0A02)
        ; 8B40 STA <<-8,X
        ldy #72
        sta (rRX),y
        ; 8B42 STB pl_upper_code
        ldx rB
        stx pl_upper_code
        ; 8B45 LDA #$04
        lda #<($04)
        ; 8B47 STA item_code
        sta item_code
        ; 8B4A LDA #$02
        lda #<($02)
        ; 8B4C STA attack_source
        sta attack_source
        ; 8B4F JSR attack_test_foot
        jsr attack_test_foot
        ; 8B52 LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 8B54 LDB <<-3,X
        ldy #77
        tax
        lda (rRX),y
        sta rB
        sax
        ; 8B56 BNE loc_8B5F
        bne loc_8B5F
        ; 8B58 ADDA #$10
        clc
        adc #<($10)
        ; 8B5A STA item_x
        sta item_x
        ; 8B5D BRA loc_8BD7
        jmp loc_8BD7
loc_8B5F:
        ; 8B5F SUBA #$10
        sec
        sbc #<($10)
        ; 8B61 STA item_x
        sta item_x
        ; 8B64 BRA loc_8BD7
        jmp loc_8BD7
loc_8B66:
        ; 8B66 LDA <<9,X
        ldy #89
        lda (rRX),y
        ; 8B68 CMPA #$13
        cmp #<($13)
        ; 8B6A BLS loc_8B8B
        bcc loc_8B8B
        beq loc_8B8B
        ; 8B6C LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 8B6E STA item_x
        sta item_x
        ; 8B71 LDA <<-$0A,X
        ldy #70
        lda (rRX),y
        ; 8B73 ADDA #$20
        clc
        adc #<($20)
        ; 8B75 STA item_y
        sta item_y
        ; 8B78 LDD #$0A02
        ldx #<($0A02)
        stx rB
        lda #>($0A02)
        ; 8B7B STA <<-8,X
        ldy #72
        sta (rRX),y
        ; 8B7D STB pl_upper_code
        ldx rB
        stx pl_upper_code
        ; 8B80 LDA #$02
        lda #<($02)
        ; 8B82 STA attack_source
        sta attack_source
        ; 8B85 JSR attack_test_foot
        jsr attack_test_foot
        ; 8B88 JMP loc_8C33
        jmp loc_8C33
loc_8B8B:
        ; 8B8B LDA <<9,X
        ldy #89
        lda (rRX),y
        ; 8B8D CMPA #$10
        cmp #<($10)
        ; 8B8F BLS loc_8BA9
        bcc loc_8BA9
        beq loc_8BA9
        ; 8B91 LDD #$3435
        ldx #<($3435)
        stx rB
        lda #>($3435)
        ; 8B94 STA <<-8,X
        ldy #72
        sta (rRX),y
        ; 8B96 STB pl_upper_code
        ldx rB
        stx pl_upper_code
        ; 8B99 LDA <<-$0A,X
        ldy #70
        lda (rRX),y
        ; 8B9B STA pl_upper_y
        sta pl_upper_y
        ; 8B9E ADDA #$10
        clc
        adc #<($10)
        ; 8BA0 STA item_y
        sta item_y
        ; 8BA3 LDA <<-3,X
        ldy #77
        lda (rRX),y
        ; 8BA5 BNE loc_8BCB
        bne loc_8BCB
        ; 8BA7 BRA loc_8BBD
        bra loc_8BBD
loc_8BA9:
        ; 8BA9 LDD #$3C3D
        ldx #<($3C3D)
        stx rB
        lda #>($3C3D)
        ; 8BAC STA <<-8,X
        ldy #72
        sta (rRX),y
        ; 8BAE STB pl_upper_code
        ldx rB
        stx pl_upper_code
        ; 8BB1 LDA <<-$0A,X
        ldy #70
        lda (rRX),y
        ; 8BB3 STA pl_upper_y
        sta pl_upper_y
        ; 8BB6 STA item_y
        sta item_y
        ; 8BB9 LDA <<-3,X
        ldy #77
        lda (rRX),y
        ; 8BBB BNE loc_8BCB
        bne loc_8BCB
loc_8BBD:
        ; 8BBD LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 8BBF ADDA #$10
        clc
        adc #<($10)
        ; 8BC1 STA pl_upper_x
        sta pl_upper_x
        ; 8BC4 ADDA #$10
        clc
        adc #<($10)
        ; 8BC6 STA item_x
        sta item_x
        ; 8BC9 BRA loc_8BD7
        bra loc_8BD7
loc_8BCB:
        ; 8BCB LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 8BCD SUBA #$10
        sec
        sbc #<($10)
        ; 8BCF STA pl_upper_x
        sta pl_upper_x
        ; 8BD2 SUBA #$10
        sec
        sbc #<($10)
        ; 8BD4 STA item_x
        sta item_x
loc_8BD7:
        ; 8BD7 LDA #$02
        lda #<($02)
        ; 8BD9 STA attack_source
        sta attack_source
        ; 8BDC JSR attack_test_foot
        jsr attack_test_foot
        ; 8BDF LDA <<9,X
        ldy #89
        lda (rRX),y
        ; 8BE1 BNE loc_8C33
        jne loc_8C33
        ; 8BE3 CLR <<5,X
        ldy #85
        cla
        sta (rRX),y
        ; 8BE5 LDA <<-$0A,X
        ldy #70
        lda (rRX),y
        ; 8BE7 STA item_y
        sta item_y
        ; 8BEA ADDA #$10
        clc
        adc #<($10)
        ; 8BEC STA pl_upper_y
        sta pl_upper_y
        ; 8BEF LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 8BF1 STA pl_upper_x
        sta pl_upper_x
        ; 8BF4 LDB <<-3,X
        ldy #77
        tax
        lda (rRX),y
        sta rB
        sax
        ; 8BF6 BNE loc_8C04
        bne loc_8C04
        ; 8BF8 SUBA #$10
        sec
        sbc #<($10)
        ; 8BFA STA item_x
        sta item_x
        ; 8BFD LDA #$80
        lda #<($80)
        ; 8BFF STA item_attr
        sta item_attr
        ; 8C02 BRA loc_8C0E
        bra loc_8C0E
loc_8C04:
        ; 8C04 ADDA #$10
        clc
        adc #<($10)
        ; 8C06 STA item_x
        sta item_x
        ; 8C09 LDA #$00
        lda #<($00)
        ; 8C0B STA item_attr
        sta item_attr
loc_8C0E:
        ; 8C0E LDA #$01
        lda #<($01)
        ; 8C10 STA <<2,X
        ldy #82
        sta (rRX),y
        ; 8C12 LDA <<3,X
        ldy #83
        lda (rRX),y
        ; 8C14 BNE loc_8C26
        bne loc_8C26
        ; 8C16 LDD #$0901
        ldx #<($0901)
        stx rB
        lda #>($0901)
        ; 8C19 STA <<-8,X
        ldy #72
        sta (rRX),y
        ; 8C1B STB pl_upper_code
        ldx rB
        stx pl_upper_code
        ; 8C1E CLRB 
        stz rB
        ; 8C1F STB <<$0A,X
        ldy #90
        lda rB
        sta (rRX),y
        ; 8C21 STB <<2,X
        ldy #82
        lda rB
        sta (rRX),y
        ; 8C23 STB <<8,X
        ldy #88
        lda rB
        sta (rRX),y
        ; 8C25 RTS 
        rts
loc_8C26:
        ; 8C26 LDD #$0A02
        ldx #<($0A02)
        stx rB
        lda #>($0A02)
        ; 8C29 STA <<-8,X
        ldy #72
        sta (rRX),y
        ; 8C2B STB pl_upper_code
        ldx rB
        stx pl_upper_code
        ; 8C2E LDA #$04
        lda #<($04)
        ; 8C30 STB item_code
        ldx rB
        stx item_code
loc_8C33:
        ; 8C33 RTS 
        rts
itm_swing:
        ; 8C34 LDA <<$0A,X
        ldy #90
        lda (rRX),y
        ; 8C36 BNE loc_8C5C
        bne loc_8C5C
        ; 8C38 LDD #$3F37
        ldx #<($3F37)
        stx rB
        lda #>($3F37)
        ; 8C3B STA <<-8,X
        ldy #72
        sta (rRX),y
        ; 8C3D STB pl_upper_code
        ldx rB
        stx pl_upper_code
        ; 8C40 LDA #$04
        lda #<($04)
        ; 8C42 STA item_code
        sta item_code
        ; 8C45 LDA #$0A
        lda #<($0A)
        ; 8C47 STA <<9,X
        ldy #89
        sta (rRX),y
        ; 8C49 LDA #$06
        lda #<($06)
        ; 8C4B STA <<$0A,X
        ldy #90
        sta (rRX),y
        ; 8C4D LDA <<-$0A,X
        ldy #70
        lda (rRX),y
        ; 8C4F ADDA #$10
        clc
        adc #<($10)
        ; 8C51 STA pl_upper_y
        sta pl_upper_y
        ; 8C54 LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 8C56 STA pl_upper_x
        sta pl_upper_x
        ; 8C59 JSR snd_sfx_0e
        jsr snd_sfx_0e
loc_8C5C:
        ; 8C5C DEC <<9,X
        ldy #89
        lda (rRX),y
        dec a
        sta (rRX),y
        ; 8C5E LDA <<9,X
        ldy #89
        lda (rRX),y
        ; 8C60 CMPA #$08
        cmp #<($08)
        ; 8C62 BLS loc_8C6F
        bcc loc_8C6F
        beq loc_8C6F
        ; 8C64 LDA #$02
        lda #<($02)
        ; 8C66 STA attack_source
        sta attack_source
        ; 8C69 JSR attack_test_foot
        jsr attack_test_foot
        ; 8C6C JMP loc_8CD5
        jmp loc_8CD5
loc_8C6F:
        ; 8C6F LDA <<9,X
        ldy #89
        lda (rRX),y
        ; 8C71 CMPA #$05
        cmp #<($05)
        ; 8C73 BLS loc_8C93
        bcc loc_8C93
        beq loc_8C93
        ; 8C75 LDA #$02
        lda #<($02)
        ; 8C77 STA attack_source
        sta attack_source
        ; 8C7A JSR attack_test_foot
        jsr attack_test_foot
        ; 8C7D LDD #$3E36
        ldx #<($3E36)
        stx rB
        lda #>($3E36)
        ; 8C80 STA <<-8,X
        ldy #72
        sta (rRX),y
        ; 8C82 STB pl_upper_code
        ldx rB
        stx pl_upper_code
        ; 8C85 LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 8C87 STA item_x
        sta item_x
        ; 8C8A LDA <<-$0A,X
        ldy #70
        lda (rRX),y
        ; 8C8C ADDA #$04
        clc
        adc #<($04)
        ; 8C8E STA item_y
        sta item_y
        ; 8C91 BRA loc_8CD5
        bra loc_8CD5
loc_8C93:
        ; 8C93 LDD #$3E36
        ldx #<($3E36)
        stx rB
        lda #>($3E36)
        ; 8C96 STA <<-8,X
        ldy #72
        sta (rRX),y
        ; 8C98 STB pl_upper_code
        ldx rB
        stx pl_upper_code
        ; 8C9B LDA <<-$0A,X
        ldy #70
        lda (rRX),y
        ; 8C9D ADDA #$08
        clc
        adc #<($08)
        ; 8C9F STA item_y
        sta item_y
        ; 8CA2 LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 8CA4 LDB <<-3,X
        ldy #77
        tax
        lda (rRX),y
        sta rB
        sax
        ; 8CA6 BNE loc_8CAF
        bne loc_8CAF
        ; 8CA8 ADDA #$10
        clc
        adc #<($10)
        ; 8CAA STA item_x
        sta item_x
        ; 8CAD BRA loc_8CB4
        bra loc_8CB4
loc_8CAF:
        ; 8CAF SUBA #$10
        sec
        sbc #<($10)
        ; 8CB1 STA item_x
        sta item_x
loc_8CB4:
        ; 8CB4 CLR <tmp_51
        stz tmp_51
        ; 8CB6 LDA #$02
        lda #<($02)
        ; 8CB8 STA attack_source
        sta attack_source
        ; 8CBB JSR attack_test_foot
        jsr attack_test_foot
        ; 8CBE LDA item_type
        lda item_type
        ; 8CC1 CMPA #$01
        cmp #<($01)
        ; 8CC3 BNE loc_8CD5
        bne loc_8CD5
        ; 8CC5 CLR <<-$0E,X
        ldy #66
        cla
        sta (rRX),y
        ; 8CC7 CLR <<9,X
        ldy #89
        cla
        sta (rRX),y
        ; 8CC9 CLR <<$0A,X
        ldy #90
        cla
        sta (rRX),y
        ; 8CCB LDA #$01
        lda #<($01)
        ; 8CCD STA item_mode
        sta item_mode
        ; 8CD0 LDA #$05
        lda #<($05)
        ; 8CD2 STA item_phase
        sta item_phase
loc_8CD5:
        ; 8CD5 RTS 
        rts
itm_tumble:
        ; 8CD6 CLR <<-$0E,X
        ldy #66
        cla
        sta (rRX),y
        ; 8CD8 LDA #$03
        lda #<($03)
        ; 8CDA STA <<-1,X
        ldy #79
        sta (rRX),y
        ; 8CDC JMP act_tumble
        jmp act_tumble
itm_tumble_unused:
        ; 8CDF LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 8CE1 STA pl_upper_x
        sta pl_upper_x
        ; 8CE4 LDA <<$0A,X
        ldy #90
        lda (rRX),y
        ; 8CE6 LBNE itm_tumble_wait
        jne itm_tumble_wait
        ; 8CEA LDA #$01
        lda #<($01)
        ; 8CEC STA <<3,X
        ldy #83
        sta (rRX),y
        ; 8CEE STA contact_lock
        sta contact_lock
        ; 8CF1 LDA #$30
        lda #<($30)
        ; 8CF3 STA <<9,X
        ldy #89
        sta (rRX),y
        ; 8CF5 LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 8CF7 SUBA #$10
        sec
        sbc #<($10)
        ; 8CF9 STA item_x
        sta item_x
        ; 8CFC LDA #$80
        lda #<($80)
        ; 8CFE STA item_attr
        sta item_attr
        ; 8D01 LDA pl_x
        lda pl_x
        ; 8D04 ADDA #$05
        clc
        adc #<($05)
        ; 8D06 STA pl_upper_x
        sta pl_upper_x
        ; 8D09 LDA pl_x
        lda pl_x
        ; 8D0C SUBA #$05
        sec
        sbc #<($05)
        ; 8D0E STA pl_limb_x
        sta pl_limb_x
        ; 8D11 LDA pl_upper_y
        lda pl_upper_y
        ; 8D14 SUBA #$04
        sec
        sbc #<($04)
        ; 8D16 STA pl_limb_y
        sta pl_limb_y
        ; 8D19 LDA #$80
        lda #<($80)
        ; 8D1B STA pl_body_attr
        sta pl_body_attr
        ; 8D1E STA pl_upper_attr
        sta pl_upper_attr
        ; 8D21 STA pl_limb_attr
        sta pl_limb_attr
        ; 8D24 LDU #player_anim_tbl
        ldx #<(player_anim_tbl-80)
        stx rRU
        ldx #>(player_anim_tbl-80)
        stx rRU+1
        ; 8D27 LDB #$05
        ldx #<($05)
        stx rB
        ; 8D29 LDA <<-3,X
        ldy #77
        lda (rRX),y
        ; 8D2B BEQ loc_8D56
        beq loc_8D56
        ; 8D2D LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 8D2F ADDA #$10
        clc
        adc #<($10)
        ; 8D31 STA item_x
        sta item_x
        ; 8D34 LDA #$00
        lda #<($00)
        ; 8D36 STA item_attr
        sta item_attr
        ; 8D39 LDA pl_x
        lda pl_x
        ; 8D3C SUBA #$05
        sec
        sbc #<($05)
        ; 8D3E STA pl_upper_x
        sta pl_upper_x
        ; 8D41 LDA pl_x
        lda pl_x
        ; 8D44 ADDA #$05
        clc
        adc #<($05)
        ; 8D46 STA pl_limb_x
        sta pl_limb_x
        ; 8D49 LDA #$00
        lda #<($00)
        ; 8D4B STA pl_body_attr
        sta pl_body_attr
        ; 8D4E STA pl_upper_attr
        sta pl_upper_attr
        ; 8D51 STA pl_limb_attr
        sta pl_limb_attr
        ; 8D54 LDB #$06
        ldx #<($06)
        stx rB
loc_8D56:
        ; 8D56 LDX #spr3140_ix
        ldx #<(spr3140_ix-80)
        stx rRX
        ldx #>(spr3140_ix-80)
        stx rRX+1
        ; 8D59 JSR start_anim_1sprite
        jsr start_anim_1sprite
        ; 8D5C LDX #pl_dead
        ldx #<(pl_dead-80)
        stx rRX
        ldx #>(pl_dead-80)
        stx rRX+1
        ; 8D5F JSR snd_sfx_03
        jsr snd_sfx_03
        ; 8D62 INC <<2,X
        ldy #82
        lda (rRX),y
        inc a
        sta (rRX),y
        ; 8D64 LDA #$08
        lda #<($08)
        ; 8D66 STA <<$0A,X
        ldy #90
        sta (rRX),y
        ; 8D68 BRA itm_tumble_anim
        jmp itm_tumble_anim
itm_fall:
        ; 8D6A LDA <<$0A,X
        ldy #90
        lda (rRX),y
        ; 8D6C BNE itm_fall_move
        jne itm_fall_move
        ; 8D6E LDD #$0100
        stz rB
        lda #>($0100)
        ; 8D71 STD <<$0C,X
        ldy #92
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
itm_fall_start:
        ; 8D73 CLR pl_limb_on
        stz pl_limb_on
        ; 8D76 LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 8D78 STA item_x
        sta item_x
        ; 8D7B STA pl_upper_x
        sta pl_upper_x
        ; 8D7E LDA <<-$0A,X
        ldy #70
        lda (rRX),y
        ; 8D80 ADDA #$10
        clc
        adc #<($10)
        ; 8D82 STA item_y
        sta item_y
        ; 8D85 LDD #$0480
        ldx #<($0480)
        stx rB
        lda #>($0480)
        ; 8D88 STD item_code
        sta item_code
        ldx rB
        stx item_code+1
        ; 8D8B LDU #player_anim_tbl
        ldx #<(player_anim_tbl-80)
        stx rRU
        ldx #>(player_anim_tbl-80)
        stx rRU+1
        ; 8D8E LDA boss_state
        lda boss_state
        ; 8D91 CMPA #$09
        cmp #<($09)
        ; 8D93 BEQ loc_8D99
        beq loc_8D99
        ; 8D95 LDB #$04
        ldx #<($04)
        stx rB
        ; 8D97 BRA loc_8D9B
        bra loc_8D9B
loc_8D99:
        ; 8D99 LDB #$0D
        ldx #<($0D)
        stx rB
loc_8D9B:
        ; 8D9B JSR start_anim_2sprite
        jsr start_anim_2sprite
        ; 8D9E LDA #$09
        lda #<($09)
        ; 8DA0 STA <<$0A,X
        ldy #90
        sta (rRX),y
        ; 8DA2 BRA itm_fall_move
        bra itm_fall_move
itm_fall_landed:
        ; 8DA4 LDA <<$0A,X
        ldy #90
        lda (rRX),y
        ; 8DA6 BNE itm_tumble_wait
        bne itm_tumble_wait
        ; 8DA8 LDA #$20
        lda #<($20)
        ; 8DAA STA <<9,X
        ldy #89
        sta (rRX),y
        ; 8DAC JSR snd_sfx_05
        jsr snd_sfx_05
        ; 8DAF INC <<2,X
        ldy #82
        lda (rRX),y
        inc a
        sta (rRX),y
        ; 8DB1 LDA #$08
        lda #<($08)
        ; 8DB3 STA <<$0A,X
        ldy #90
        sta (rRX),y
        ; 8DB5 INC <<-$0F,X
        ldy #65
        lda (rRX),y
        inc a
        sta (rRX),y
        ; 8DB7 JSR damage_popup
        jsr damage_popup
itm_tumble_wait:
        ; 8DBA LDA <<-$0F,X
        ldy #65
        lda (rRX),y
        ; 8DBC CMPA #$04
        cmp #<($04)
        ; 8DBE BNE itm_tumble_anim
        bne itm_tumble_anim
        ; 8DC0 LDA #$01
        lda #<($01)
        ; 8DC2 STA ,X
        ldy #80
        sta (rRX),y
        ; 8DC4 CLR <<$0A,X
        ldy #90
        cla
        sta (rRX),y
        ; 8DC6 JMP player_die_item
        jmp player_die_item
itm_tumble_anim:
        ; 8DC9 LDX #spr3140_ix
        ldx #<(spr3140_ix-80)
        stx rRX
        ldx #>(spr3140_ix-80)
        stx rRX+1
        ; 8DCC JSR step_anim_1sprite
        jsr step_anim_1sprite
        ; 8DCF LDX #pl_dead
        ldx #<(pl_dead-80)
        stx rRX
        ldx #>(pl_dead-80)
        stx rRX+1
        ; 8DD2 DEC <<9,X
        ldy #89
        lda (rRX),y
        dec a
        sta (rRX),y
        ; 8DD4 LBNE loc_8E60
        jne loc_8E60
        ; 8DD8 LDA <<2,X
        ldy #82
        lda (rRX),y
        ; 8DDA CMPA #$02
        cmp #<($02)
        ; 8DDC BEQ itm_tumble_recovered
        jeq itm_tumble_recovered
        ; 8DDE CLR <<$0A,X
        ldy #90
        cla
        sta (rRX),y
        ; 8DE0 BRA itm_fall
        jmp itm_fall
itm_fall_move:
        ; 8DE2 LDA #$01
        lda #<($01)
        ; 8DE4 STA <<3,X
        ldy #83
        sta (rRX),y
        ; 8DE6 LDD <<-$0A,X
        ldy #71
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 8DE8 ADDD <<$0C,X
        ldy #93
        tax
        clc
        lda rB
        adc (rRX),y
        sta rB
        txa
        dey
        adc (rRX),y
        ; 8DEA STD <<-$0A,X
        ldy #70
        sta (rRX),y
        iny
        tax
        lda rB
        sta (rRX),y
        sax
        ; 8DEC ADDD #$1000
        tax
        clc
        lda rB
        adc #<($1000)
        sta rB
        txa
        adc #>($1000)
        ; 8DEF STD pl_upper_y
        sta pl_upper_y
        ldx rB
        stx pl_upper_y+1
        ; 8DF2 STD item_y
        sta item_y
        ldx rB
        stx item_y+1
        ; 8DF5 LDD <<$0C,X
        ldy #93
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 8DF7 SUBD #$0030
        tax
        sec
        lda rB
        sbc #<($0030)
        sta rB
        txa
        sbc #>($0030)
        ; 8DFA STD <<$0C,X
        ldy #92
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 8DFC JSR find_floor_for_object
        jsr find_floor_for_object
        ; 8DFF BCC loc_8E17
        bcc loc_8E17
        ; 8E01 LDB <<$0B,X
        ldy #91
        tax
        lda (rRX),y
        sta rB
        sax
        ; 8E03 STB ,-S
        ldx rB
        phx
        ; 8E05 CMPA ,S+
        plx
        stx rT
        cmp rT
        ; 8E07 BHI loc_8E17
        beq L160_
        bcs loc_8E17
L160_:
        ; 8E09 STA <<-$0A,X
        ldy #70
        sta (rRX),y
        ; 8E0B ADDA #$10
        clc
        adc #<($10)
        ; 8E0D STA pl_upper_y
        sta pl_upper_y
        ; 8E10 STA item_y
        sta item_y
        ; 8E13 CLR <<$0A,X
        ldy #90
        cla
        sta (rRX),y
        ; 8E15 BRA itm_fall_landed
        jmp itm_fall_landed
loc_8E17:
        ; 8E17 JSR step_anim_2sprite
        jsr step_anim_2sprite
        ; 8E1A RTS 
        rts
itm_tumble_recovered:
        ; 8E1B LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 8E1D LDY #$0980
        ldx #<($0980-80)
        stx rRY
        ldx #>($0980-80)
        stx rRY+1
        ; 8E21 LDU #$0180
        ldx #<($0180-80)
        stx rRU
        ldx #>($0180-80)
        stx rRU+1
        ; 8E24 LDB <<-3,X
        ldy #77
        tax
        lda (rRX),y
        sta rB
        sax
        ; 8E26 BEQ loc_8E33
        beq loc_8E33
        ; 8E28 ADDA #$10
        clc
        adc #<($10)
        ; 8E2A LDY #$0900
        ldx #<($0900-80)
        stx rRY
        ldx #>($0900-80)
        stx rRY+1
        ; 8E2E LDU #$0100
        ldx #<($0100-80)
        stx rRU
        ldx #>($0100-80)
        stx rRU+1
        ; 8E31 BRA loc_8E35
        bra loc_8E35
loc_8E33:
        ; 8E33 SUBA #$10
        sec
        sbc #<($10)
loc_8E35:
        ; 8E35 STA item_x
        sta item_x
        ; 8E38 STA <<6,X
        ldy #86
        sta (rRX),y
        ; 8E3A STY <<-8,X
        ldy #73
        clc
        lda rRY
        adc #80
        sta (rRX),y
        dey
        lda rRY+1
        adc #0
        sta (rRX),y
        ; 8E3D STU pl_upper_code
        clc
        lda rRU
        adc #80
        sta pl_upper_code+1
        lda rRU+1
        adc #0
        sta pl_upper_code
        ; 8E40 LDA <<-$0A,X
        ldy #70
        lda (rRX),y
        ; 8E42 STA item_y
        sta item_y
        ; 8E45 CLRB 
        stz rB
        ; 8E46 STB <<$0A,X
        ldy #90
        lda rB
        sta (rRX),y
        ; 8E48 STB <<2,X
        ldy #82
        lda rB
        sta (rRX),y
        ; 8E4A STB <<3,X
        ldy #83
        lda rB
        sta (rRX),y
        ; 8E4C STB <<9,X
        ldy #89
        lda rB
        sta (rRX),y
        ; 8E4E STB <<4,X
        ldy #84
        lda rB
        sta (rRX),y
        ; 8E50 STB <<5,X
        ldy #85
        lda rB
        sta (rRX),y
        ; 8E52 STB pl_hit_by_shot
        ldx rB
        stx pl_hit_by_shot
        ; 8E55 STB pl_hit_event
        ldx rB
        stx pl_hit_event
        ; 8E58 STB cleared_3034
        ldx rB
        stx cleared_3034
        ; 8E5B LDA #$20
        lda #<($20)
        ; 8E5D STA pl_hit_grace
        sta pl_hit_grace
loc_8E60:
        ; 8E60 RTS 
        rts
player_take_hit_item:
        ; 8E61 LDA item_mode
        lda item_mode
        ; 8E64 CMPA #$02
        cmp #<($02)
        ; 8E66 BNE loc_8E6B
        bne loc_8E6B
        ; 8E68 JMP loc_8644
        jmp loc_8644
loc_8E6B:
        ; 8E6B LDX #pl_dead
        ldx #<(pl_dead-80)
        stx rRX
        ldx #>(pl_dead-80)
        stx rRX+1
        ; 8E6E LDA pl_hit_by_shot
        lda pl_hit_by_shot
        ; 8E71 BEQ itm_take_hit_check
        beq itm_take_hit_check
        ; 8E73 JSR snd_sfx_14
        jsr snd_sfx_14
        ; 8E76 LDD #$0280
        ldx #<($0280)
        stx rB
        lda #>($0280)
        ; 8E79 STD <<$0C,X
        ldy #92
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 8E7B LDA #$01
        lda #<($01)
        ; 8E7D STA <<2,X
        ldy #82
        sta (rRX),y
        ; 8E7F JMP itm_fall_start
        jmp itm_fall_start
itm_take_hit_check:
        ; 8E82 LDA <<-$0F,X
        ldy #65
        lda (rRX),y
        ; 8E84 CMPA #$03
        cmp #<($03)
        ; 8E86 LBEQ player_die_item
        jeq player_die_item
        ; 8E8A LDA <<$0A,X
        ldy #90
        lda (rRX),y
        ; 8E8C BNE itm_hit_stagger
        bne itm_hit_stagger
        ; 8E8E LDA #$10
        lda #<($10)
        ; 8E90 STA <<9,X
        ldy #89
        sta (rRX),y
        ; 8E92 STA item_on
        sta item_on
        ; 8E95 CLR pl_limb_on
        stz pl_limb_on
        ; 8E98 LDD #$1F17
        ldx #<($1F17)
        stx rB
        lda #>($1F17)
        ; 8E9B STA <<-8,X
        ldy #72
        sta (rRX),y
        ; 8E9D STB pl_upper_code
        ldx rB
        stx pl_upper_code
        ; 8EA0 JSR snd_sfx_0a
        jsr snd_sfx_0a
        ; 8EA3 INC <<-$0F,X
        ldy #65
        lda (rRX),y
        inc a
        sta (rRX),y
        ; 8EA5 LDA #$0A
        lda #<($0A)
        ; 8EA7 STA <<$0A,X
        ldy #90
        sta (rRX),y
        ; 8EA9 STA <<3,X
        ldy #83
        sta (rRX),y
        ; 8EAB JSR damage_popup
        jsr damage_popup
itm_hit_stagger:
        ; 8EAE LDA <<9,X
        ldy #89
        lda (rRX),y
        ; 8EB0 CMPA #$08
        cmp #<($08)
        ; 8EB2 BCS itm_stagger_tick
        jcc itm_stagger_tick
        ; 8EB4 LDA hurry_active
        lda hurry_active
        ; 8EB7 BNE loc_8EBE
        bne loc_8EBE
        ; 8EB9 LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 8EBB STA spr33E0_x
        sta spr33E0_x
loc_8EBE:
        ; 8EBE LDA <<1,X
        ldy #81
        lda (rRX),y
        ; 8EC0 BNE itm_knock_left
        bne itm_knock_left
itm_knock_right:
        ; 8EC2 CLRA 
        cla
        ; 8EC3 STA <<-3,X
        ldy #77
        sta (rRX),y
        ; 8EC5 STA <<1,X
        ldy #81
        sta (rRX),y
        ; 8EC7 LDD <<-$0C,X
        ldy #69
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 8EC9 STA <camera_target_x
        sta camera_target_x
        ; 8ECB CMPA #$E7
        cmp #<($E7)
        ; 8ECD BHI itm_knock_left
        beq L161_
        bcs itm_knock_left
L161_:
        ; 8ECF ADDD #$0300
        tax
        clc
        lda rB
        adc #<($0300)
        sta rB
        txa
        adc #>($0300)
        ; 8ED2 STD <<-$0C,X
        ldy #68
        sta (rRX),y
        iny
        tax
        lda rB
        sta (rRX),y
        sax
        ; 8ED4 ADDA #$08
        clc
        adc #<($08)
        ; 8ED6 STD pl_upper_x
        sta pl_upper_x
        ldx rB
        stx pl_upper_x+1
        ; 8ED9 SUBA #$10
        sec
        sbc #<($10)
        ; 8EDB STD item_x
        sta item_x
        ldx rB
        stx item_x+1
        ; 8EDE LDA <<-$0A,X
        ldy #70
        lda (rRX),y
        ; 8EE0 STA item_y
        sta item_y
        ; 8EE3 LDA #$80
        lda #<($80)
        ; 8EE5 STA <<-7,X
        ldy #73
        sta (rRX),y
        ; 8EE7 STA pl_upper_attr
        sta pl_upper_attr
        ; 8EEA STA pl_limb_attr
        sta pl_limb_attr
        ; 8EED BRA loc_8F1A
        bra loc_8F1A
itm_knock_left:
        ; 8EEF LDA #$02
        lda #<($02)
        ; 8EF1 STA <<-3,X
        ldy #77
        sta (rRX),y
        ; 8EF3 STA <<1,X
        ldy #81
        sta (rRX),y
        ; 8EF5 LDD <<-$0C,X
        ldy #69
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 8EF7 STA <camera_target_x
        sta camera_target_x
        ; 8EF9 CMPA #$18
        cmp #<($18)
        ; 8EFB BCS itm_knock_right
        bcc itm_knock_right
        ; 8EFD SUBD #$0300
        tax
        sec
        lda rB
        sbc #<($0300)
        sta rB
        txa
        sbc #>($0300)
        ; 8F00 STD <<-$0C,X
        ldy #68
        sta (rRX),y
        iny
        tax
        lda rB
        sta (rRX),y
        sax
        ; 8F02 SUBA #$08
        sec
        sbc #<($08)
        ; 8F04 STD pl_upper_x
        sta pl_upper_x
        ldx rB
        stx pl_upper_x+1
        ; 8F07 SUBA #$10
        sec
        sbc #<($10)
        ; 8F09 STD item_x
        sta item_x
        ldx rB
        stx item_x+1
        ; 8F0C LDA <<-$0A,X
        ldy #70
        lda (rRX),y
        ; 8F0E STA item_y
        sta item_y
        ; 8F11 CLRA 
        cla
        ; 8F12 STA <<-7,X
        ldy #73
        sta (rRX),y
        ; 8F14 STA pl_upper_attr
        sta pl_upper_attr
        ; 8F17 STA pl_limb_attr
        sta pl_limb_attr
loc_8F1A:
        ; 8F1A JSR find_floor_for_object
        jsr find_floor_for_object
        ; 8F1D BCS itm_stagger_tick
        bcs itm_stagger_tick
        ; 8F1F CLRB 
        stz rB
        ; 8F20 STB <<$0A,X
        ldy #90
        lda rB
        sta (rRX),y
        ; 8F22 STB <<6,X
        ldy #86
        lda rB
        sta (rRX),y
        ; 8F24 STB <<9,X
        ldy #89
        lda rB
        sta (rRX),y
        ; 8F26 STB <<1,X
        ldy #81
        lda rB
        sta (rRX),y
        ; 8F28 JMP itm_tumble
        jmp itm_tumble
itm_stagger_tick:
        ; 8F2B DEC <<9,X
        ldy #89
        lda (rRX),y
        dec a
        sta (rRX),y
        ; 8F2D LDA <<9,X
        ldy #89
        lda (rRX),y
        ; 8F2F CMPA #$08
        cmp #<($08)
        ; 8F31 BHI loc_8F77
        beq L162_
        bcs loc_8F77
L162_:
        ; 8F33 LDA <frame_count_lo
        lda frame_count_lo
        ; 8F35 ANDA #$04
        and #<($04)
        ; 8F37 BEQ loc_8F44
        beq loc_8F44
        ; 8F39 LDB #$80
        ldx #<($80)
        stx rB
        ; 8F3B LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 8F3D ADDA #$08
        clc
        adc #<($08)
        ; 8F3F STA pl_upper_x
        sta pl_upper_x
        ; 8F42 BRA loc_8F4D
        bra loc_8F4D
loc_8F44:
        ; 8F44 LDB #$00
        stz rB
        ; 8F46 LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 8F48 SUBA #$08
        sec
        sbc #<($08)
        ; 8F4A STA pl_upper_x
        sta pl_upper_x
loc_8F4D:
        ; 8F4D STB <<-7,X
        ldy #73
        lda rB
        sta (rRX),y
        ; 8F4F STB pl_upper_attr
        ldx rB
        stx pl_upper_attr
        ; 8F52 LDA <<9,X
        ldy #89
        lda (rRX),y
        ; 8F54 BNE loc_8F77
        bne loc_8F77
        ; 8F56 LDD #$0F07
        ldx #<($0F07)
        stx rB
        lda #>($0F07)
        ; 8F59 STA <<-8,X
        ldy #72
        sta (rRX),y
        ; 8F5B STB pl_upper_code
        ldx rB
        stx pl_upper_code
        ; 8F5E LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 8F60 STA pl_upper_x
        sta pl_upper_x
        ; 8F63 STA <<6,X
        ldy #86
        sta (rRX),y
        ; 8F65 CLRA 
        cla
        ; 8F66 STA <<$0A,X
        ldy #90
        sta (rRX),y
        ; 8F68 STA <<9,X
        ldy #89
        sta (rRX),y
        ; 8F6A STA <<3,X
        ldy #83
        sta (rRX),y
        ; 8F6C STA <<1,X
        ldy #81
        sta (rRX),y
        ; 8F6E STA <<4,X
        ldy #84
        sta (rRX),y
        ; 8F70 STA <<5,X
        ldy #85
        sta (rRX),y
        ; 8F72 LDA #$20
        lda #<($20)
        ; 8F74 STA pl_hit_grace
        sta pl_hit_grace
loc_8F77:
        ; 8F77 RTS 
        rts
player_die_item:
        ; 8F78 LDD #$0100
        stz rB
        lda #>($0100)
        ; 8F7B STA <round_end_flag
        sta round_end_flag
        ; 8F7D LDA <boss_round
        lda boss_round
        ; 8F7F CMPA #$02
        cmp #<($02)
        ; 8F81 BNE loc_8F85
        bne loc_8F85
        ; 8F83 STB <boss_round
        ldx rB
        stx boss_round
loc_8F85:
        ; 8F85 CLRA 
        cla
        ; 8F86 STA item_on
        sta item_on
        ; 8F89 STA contact_lock
        sta contact_lock
        ; 8F8C RTS 
        rts
        ; 8F8D JMP player_take_hit_item
        jmp player_take_hit_item
        ; 8F90 BRA player_die_item
        bra player_die_item
