state_init:
attract_code:
        ; 6335 BSR update_flip_screen
        jsr update_flip_screen
        ; 6337 LDD #$38FF
        ldx #<($38FF)
        stx rB
        lda #>($38FF)
        ; 633A STA <camera_x_lo
        sta camera_x_lo
        ; 633C STB <scroll_y
        ldx rB
        stx scroll_y
        ; 633E STB IO_SCROLL
        ; 6341 CLR <sub_state
        stz sub_state
        ; 6343 CLR <sub_phase
        stz sub_phase
        ; 6345 CLR <sub_step
        stz sub_step
        ; 6347 CLR <game_active
        stz game_active
        ; 6349 INC <main_state
        inc main_state
        ; 634B RTS 
        rts
state_attract:
        ; 635E LDA <attract_state
        lda attract_state
        ; 6360 LSLA 
        asl a
        ; 6361 LDX #attract_state_tbl
        ldx #<(attract_state_tbl-80)
        stx rRX
        ldx #>(attract_state_tbl-80)
        stx rRX+1
        ; 6364 JSR [A,X]
        clc
        adc #80
        tay
        lda (rRX),y
        sta rJ+1
        iny
        lda (rRX),y
        sta rJ
        jsr rcall_J
        ; 6366 LDB <credits
        ldx credits
        stx rB
        ; 6368 ORB <free_play
        lda rB
        ora free_play
        sta rB
        ; 636A BEQ loc_63B0
        beq loc_63B0
        ; 636C LDA <in_system
        lda in_system
        ; 636E BITA #$08
        bit #<($08)
        ; 6370 BEQ loc_6381
        beq loc_6381
        ; 6372 LDD #$0000
        stz rB
        lda #>($0000)
        ; 6375 TST <free_play
        ldx free_play
        ; 6377 BNE loc_6396
        bne loc_6396
        ; 6379 TST <credits
        ldx credits
        ; 637B BEQ loc_63B0
        beq loc_63B0
        ; 637D DEC <credits
        dec credits
        ; 637F BRA loc_6396
        bra loc_6396
loc_6381:
        ; 6381 BITA #$10
        bit #<($10)
        ; 6383 BEQ loc_63B0
        beq loc_63B0
        ; 6385 TST <free_play
        ldx free_play
        ; 6387 BNE loc_6393
        bne loc_6393
        ; 6389 LDA <credits
        lda credits
        ; 638B CMPA #$02
        cmp #<($02)
        ; 638D BCS loc_63B0
        bcc loc_63B0
        ; 638F SUBA #$02
        sec
        sbc #<($02)
        ; 6391 STA <credits
        sta credits
loc_6393:
        ; 6393 LDD #$0001
        ldx #<($0001)
        stx rB
        lda #>($0001)
loc_6396:
        ; 6396 STD <cur_player
        sta cur_player
        ldx rB
        stx cur_player+1
        ; 6398 LDA #$01
        lda #<($01)
        ; 639A STA <game_active
        sta game_active
        ; 639C LDD #$0501
        ldx #<($0501)
        stx rB
        lda #>($0501)
        ; 639F JSR post_task
        jsr post_task
        ; 63A2 INCB 
        inc rB
        ; 63A3 JSR post_task
        jsr post_task
        ; 63A6 CLR <attract_state
        stz attract_state
        ; 63A8 CLR <sub_state
        stz sub_state
        ; 63AA CLR <sub_phase
        stz sub_phase
        ; 63AC CLR <sub_step
        stz sub_step
        ; 63AE INC <main_state
        inc main_state
loc_63B0:
        ; 63B0 LDA <credits
        lda credits
        ; 63B2 STA <credits_prev
        sta credits_prev
        ; 63B4 RTS 
        rts
attract_init:
        ; 63B5 LDA #$05
        lda #<($05)
        ; 63B7 STA IO_PALBANK
        sta pal_bank
        ; 63BA INC <attract_state
        inc attract_state
        ; 63BC RTS 
        rts
attract_title:
        ; 63BD LBSR refresh_credits_on_change
        jsr refresh_credits_on_change
        ; 63C0 LDA <credits
        lda credits
        ; 63C2 DECA 
        dec a
        ; 63C3 ORA <free_play
        ora free_play
        ; 63C5 BNE loc_63D9
        bne loc_63D9
        ; 63C7 LDA <credits_prev
        lda credits_prev
        ; 63C9 CMPA <credits
        cmp credits
        ; 63CB LBCC loc_63D9
        bcs loc_63D9
        ; 63CF CLR <state_timer
        stz state_timer
        ; 63D1 LDA <sub_state
        lda sub_state
        ; 63D3 CMPA #$04
        cmp #<($04)
        ; 63D5 LBNE restart_title
        jne restart_title
loc_63D9:
        ; 63D9 LDA <sub_state
        lda sub_state
        ; 63DB LSLA 
        asl a
        ; 63DC LDY #title_step_tbl
        ldx #<(title_step_tbl-80)
        stx rRY
        ldx #>(title_step_tbl-80)
        stx rRY+1
        ; 63E0 JSR [A,Y]
        clc
        adc #80
        tay
        lda (rRY),y
        sta rJ+1
        iny
        lda (rRY),y
        sta rJ
        jsr rcall_J
        ; 63E2 JMP update_sprites
        jmp update_sprites
title_clear_screen:
        ; 63E5 TST <screen_busy
        ldx screen_busy
        ; 63E7 BNE loc_63FB
        bne loc_63FB
        ; 63E9 JSR update_flip_screen
        jsr update_flip_screen
        ; 63EC JSR clear_work_ram
        jsr clear_work_ram
        ; 63EF LDA #$01
        lda #<($01)
        ; 63F1 STA <screen_busy
        sta screen_busy
        ; 63F3 LDD #$0000
        stz rB
        lda #>($0000)
        ; 63F6 JSR post_task
        jsr post_task
        ; 63F9 INC <sub_state
        inc sub_state
loc_63FB:
        ; 63FB RTS 
        rts
title_draw_logo:
        ; 63FC TST <screen_busy
        ldx screen_busy
        ; 63FE BNE loc_6416
        bne loc_6416
        ; 6400 LDA #$05
        lda #<($05)
        ; 6402 STA IO_PALBANK
        sta pal_bank
        ; 6405 LDX #title_task_list
        ldx #<(title_task_list-80)
        stx rRX
        ldx #>(title_task_list-80)
        stx rRX+1
        ; 6408 JSR post_task_list
        jsr post_task_list
        ; 640B JSR draw_title_logo
        jsr draw_title_logo
        ; 640E LDA <credits
        lda credits
        ; 6410 ORA <free_play
        ora free_play
        ; 6412 BNE loc_6417
        bne loc_6417
        ; 6414 INC <sub_state
        inc sub_state
loc_6416:
        ; 6416 RTS 
        rts
loc_6417:
        ; 6417 LDA #$04
        lda #<($04)
        ; 6419 STA <sub_state
        sta sub_state
        ; 641B RTS 
        rts
draw_title_logo:
        ; 642B LDU #title_logo_tiles
        ldx #<(title_logo_tiles-80)
        stx rRU
        ldx #>(title_logo_tiles-80)
        stx rRU+1
        ; 642E LDY #title_logo_attrs
        ldx #<(title_logo_attrs-80)
        stx rRY
        ldx #>(title_logo_attrs-80)
        stx rRY+1
        ; 6432 LDX #vram_3FA4
        ldx #<(vram_3FA4-80)
        stx rRX
        ldx #>(vram_3FA4-80)
        stx rRX+1
        ; 6435 LDA #$05
        lda #<($05)
        ; 6437 STA <tmp_50
        sta tmp_50
loc_6439:
        ; 6439 LDB #$1C
        ldx #<($1C)
        stx rB
loc_643B:
        ; 643B LDA ,Y+
        ldy #80
        lda (rRY),y
        inc rRY
        bne L4_
        inc rRY+1
L4_:
        ; 643D STA >-$400,X
        ldy #80
        jsr vput4X
        ; 6441 LDA ,U+
        ldy #80
        lda (rRU),y
        inc rRU
        bne L5_
        inc rRU+1
L5_:
        ; 6443 STA ,X
        ldy #80
        jsr vputX
        ; 6445 LEAX <-$20,X
        tax
        sec
        lda rRX
        sbc #32
        sta rRX
        bcs L6_
        dec rRX+1
L6_:
        txa
        ; 6448 DECB 
        dec rB
        ; 6449 BNE loc_643B
        bne loc_643B
        ; 644B LEAX >$381,X
        tax
        clc
        lda rRX
        adc #<(897)
        sta rRX
        lda rRX+1
        adc #>(897)
        sta rRX+1
        txa
        ; 644F DEC <tmp_50
        dec tmp_50
        ; 6451 BNE loc_6439
        bne loc_6439
        ; 6453 RTS 
        rts
title_prompt_coin:
        ; 6454 LDD #$0106
        ldx #<($0106)
        stx rB
        lda #>($0106)
        ; 6457 JSR post_task
        jsr post_task
        ; 645A LDA #$80
        lda #<($80)
        ; 645C STA <state_timer
        sta state_timer
        ; 645E INC <sub_state
        inc sub_state
        ; 6460 RTS 
        rts
title_wait_check_secret:
        ; 6461 LDA <in_system_old
        lda in_system_old
        ; 6463 COMA 
        eor #$FF
        ; 6464 ANDA <in_system
        and in_system
        ; 6466 CMPA #$08
        cmp #<($08)
        ; 6468 BNE loc_6492
        bne loc_6492
        ; 646A LDA <in_p1
        lda in_p1
        ; 646C CMPA #$04
        cmp #<($04)
        ; 646E BNE loc_6492
        bne loc_6492
        ; 6470 LDA <in_p2
        lda in_p2
        ; 6472 CMPA #$08
        cmp #<($08)
        ; 6474 BNE loc_6492
        bne loc_6492
        ; 6476 INC secret_combo_count
        inc secret_combo_count
        ; 6479 LDA secret_combo_count
        lda secret_combo_count
        ; 647C CMPA #$02
        cmp #<($02)
        ; 647E BNE loc_6492
        bne loc_6492
        ; 6480 LDU #msg_this_software
        ldx #<(msg_this_software-80)
        stx rRU
        ldx #>(msg_this_software-80)
        stx rRU+1
        ; 6483 JSR print_hidden_message
        jsr print_hidden_message
        ; 6486 LDU #msg_original_product
        ldx #<(msg_original_product-80)
        stx rRU
        ldx #>(msg_original_product-80)
        stx rRU+1
        ; 6489 JSR print_hidden_message
        jsr print_hidden_message
        ; 648C LDU #msg_of_konami
        ldx #<(msg_of_konami-80)
        stx rRU
        ldx #>(msg_of_konami-80)
        stx rRU+1
        ; 648F JSR print_hidden_message
        jsr print_hidden_message
loc_6492:
        ; 6492 DEC <state_timer
        dec state_timer
        ; 6494 BNE loc_649A
        bne loc_649A
        ; 6496 INC <attract_state
        inc attract_state
        ; 6498 CLR <sub_state
        stz sub_state
loc_649A:
        ; 649A LDA <state_timer
        lda state_timer
        ; 649C CMPA #$38
        cmp #<($38)
        ; 649E BCS loc_64A0
        bcc loc_64A0
loc_64A0:
        ; 64A0 RTS 
        rts
title_press_start:
        ; 64A1 DEC <state_timer
        dec state_timer
        ; 64A3 BEQ loc_64D9
        beq loc_64D9
        ; 64A5 LDD #$0200
        stz rB
        lda #>($0200)
        ; 64A8 JSR post_task
        jsr post_task
        ; 64AB LDD #$0103
        ldx #<($0103)
        stx rB
        lda #>($0103)
        ; 64AE JSR post_task
        jsr post_task
        ; 64B1 LDA <blink_count
        lda blink_count
        ; 64B3 INC <blink_count
        inc blink_count
        ; 64B5 ANDA #$3F
        and #<($3F)
        ; 64B7 BEQ loc_64C4
        beq loc_64C4
        ; 64B9 CMPA #$28
        cmp #<($28)
        ; 64BB BNE loc_64C3
        bne loc_64C3
        ; 64BD LDD #$0185
        ldx #<($0185)
        stx rB
        lda #>($0185)
        ; 64C0 JSR post_task
        jsr post_task
loc_64C3:
        ; 64C3 RTS 
        rts
loc_64C4:
        ; 64C4 LDA <credits
        lda credits
        ; 64C6 DECA 
        dec a
        ; 64C7 ORA <free_play
        ora free_play
        ; 64C9 BNE loc_64D2
        bne loc_64D2
        ; 64CB LDD #$0104
        ldx #<($0104)
        stx rB
        lda #>($0104)
        ; 64CE JSR post_task
        jsr post_task
        ; 64D1 RTS 
        rts
loc_64D2:
        ; 64D2 LDD #$0105
        ldx #<($0105)
        stx rB
        lda #>($0105)
        ; 64D5 JSR post_task
        jsr post_task
        ; 64D8 RTS 
        rts
loc_64D9:
        ; 64D9 INC <attract_state
        inc attract_state
        ; 64DB CLR <sub_state
        stz sub_state
        ; 64DD CLR <state_timer
        stz state_timer
        ; 64DF CLR <blink_count
        stz blink_count
        ; 64E1 RTS 
        rts
refresh_credits_on_change:
        ; 64E2 LDA <credits
        lda credits
        ; 64E4 CMPA <credits_prev
        cmp credits_prev
        ; 64E6 BEQ loc_64F8
        beq loc_64F8
        ; 64E8 LDA #$F0
        lda #<($F0)
        ; 64EA STA <state_timer
        sta state_timer
        ; 64EC LDD #$0300
        stz rB
        lda #>($0300)
        ; 64EF JSR post_task
        jsr post_task
        ; 64F2 LDD #$0A00
        stz rB
        lda #>($0A00)
        ; 64F5 JMP post_task
        jmp post_task
loc_64F8:
        ; 64F8 RTS 
        rts
restart_title:
        ; 64F9 CLR <blink_count
        stz blink_count
        ; 64FB CLR <sub_state
        stz sub_state
        ; 64FD CLR <sub_phase
        stz sub_phase
        ; 64FF CLR <sub_step
        stz sub_step
        ; 6501 LDA #$01
        lda #<($01)
        ; 6503 STA <attract_state
        sta attract_state
        ; 6505 LDA #$FF
        lda #<($FF)
        ; 6507 STA <state_timer
        sta state_timer
        ; 6509 RTS 
        rts
attract_demo:
        ; 650A LDA <credits_prev
        lda credits_prev
        ; 650C CMPA <credits
        cmp credits
        ; 650E BCS restart_title
        bcc restart_title
        ; 6510 LDA <sub_state
        lda sub_state
        ; 6512 LSLA 
        asl a
        ; 6513 LDY #demo_step_tbl
        ldx #<(demo_step_tbl-80)
        stx rRY
        ldx #>(demo_step_tbl-80)
        stx rRY+1
        ; 6517 JMP [A,Y]
        clc
        adc #80
        tay
        lda (rRY),y
        sta rJ+1
        iny
        lda (rRY),y
        sta rJ
        jmp (rJ+$2000)
demo_clear_screen:
        ; 6519 TST <screen_busy
        ldx screen_busy
        ; 651B BNE loc_652E
        bne loc_652E
        ; 651D INC <sub_state
        inc sub_state
        ; 651F JSR clear_work_ram
        jsr clear_work_ram
        ; 6522 CLR <stage_phase
        stz stage_phase
        ; 6524 CLR <boss_round
        stz boss_round
        ; 6526 INC <screen_busy
        inc screen_busy
        ; 6528 LDD #$0000
        stz rB
        lda #>($0000)
        ; 652B JMP post_task
        jmp post_task
loc_652E:
        ; 652E RTS 
        rts
demo_setup:
        ; 652F TST <screen_busy
        ldx screen_busy
        ; 6531 BNE loc_658E
        jne loc_658E
        ; 6533 LDX #demo_input_tbl
        ldx #<(demo_input_tbl-80)
        stx rRX
        ldx #>(demo_input_tbl-80)
        stx rRX+1
        ; 6536 STX <demo_input_ptr
        tax
        clc
        lda rRX
        adc #80
        sta demo_input_ptr+1
        lda rRX+1
        adc #0
        sta demo_input_ptr
        sax
        ; 6538 JSR update_flip_screen
        jsr update_flip_screen
        ; 653B LDD #$0000
        stz rB
        lda #>($0000)
        ; 653E STA <two_player_game
        sta two_player_game
        ; 6540 STA <cur_player
        sta cur_player
        ; 6542 STD <stage_in_loop
        sta stage_in_loop
        ldx rB
        stx stage_in_loop+1
        ; 6544 STA <stage_x2
        sta stage_x2
        ; 6546 STD <difficulty_level
        sta difficulty_level
        ldx rB
        stx difficulty_level+1
        ; 6548 LDD #$0038
        ldx #<($0038)
        stx rB
        lda #>($0038)
        ; 654B STD <camera_x
        sta camera_x
        ldx rB
        stx camera_x+1
        ; 654D LDD #$80FF
        ldx #<($80FF)
        stx rB
        lda #>($80FF)
        ; 6550 STA <camera_target_x
        sta camera_target_x
        ; 6552 STB IO_SCROLL
        ; 6555 STB <scroll_y
        ldx rB
        stx scroll_y
        ; 6557 LDX #hit_dir_unused
        ldx #<(hit_dir_unused-80)
        stx rRX
        ldx #>(hit_dir_unused-80)
        stx rRX+1
        ; 655A LDD #$0009
        ldx #<($0009)
        stx rB
        lda #>($0009)
loc_655D:
        ; 655D STA ,X+
        ldy #80
        sta (rRX),y
        inc rRX
        bne L8_
        inc rRX+1
L8_:
        ; 655F DECB 
        dec rB
        ; 6560 BNE loc_655D
        bne loc_655D
        ; 6562 LDA #$01
        lda #<($01)
        ; 6564 STA <demo_input_timer
        sta demo_input_timer
        ; 6566 LDA <start_lives
        lda start_lives
        ; 6568 STA <lives
        sta lives
        ; 656A LDD #$0B00
        stz rB
        lda #>($0B00)
        ; 656D JSR post_task
        jsr post_task
        ; 6570 LDX #stage_timer
        ldx #<(stage_timer-80)
        stx rRX
        ldx #>(stage_timer-80)
        stx rRX+1
        ; 6573 LDD #$0020
        ldx #<($0020)
        stx rB
        lda #>($0020)
loc_6576:
        ; 6576 STA ,X+
        ldy #80
        sta (rRX),y
        inc rRX
        bne L9_
        inc rRX+1
L9_:
        ; 6578 DECB 
        dec rB
        ; 6579 BNE loc_6576
        bne loc_6576
        ; 657B LDA #$01
        lda #<($01)
        ; 657D STA <stage_phase
        sta stage_phase
        ; 657F STA <boss_round
        sta boss_round
        ; 6581 LDA #$15
        lda #<($15)
        ; 6583 STA <enemies_left
        sta enemies_left
        ; 6585 LDD #$0101
        ldx #<($0101)
        stx rB
        lda #>($0101)
        ; 6588 STA <sub_phase
        sta sub_phase
        ; 658A STB <state_timer
        ldx rB
        stx state_timer
        ; 658C INC <sub_state
        inc sub_state
loc_658E:
        ; 658E RTS 
        rts
demo_end:
        ; 658F CLR <round_end_flag
        stz round_end_flag
        ; 6591 CLR <stage_phase
        stz stage_phase
        ; 6593 CLR <boss_round
        stz boss_round
        ; 6595 INC <attract_state
        inc attract_state
        ; 6597 CLR <sub_state
        stz sub_state
        ; 6599 CLR <sub_phase
        stz sub_phase
        ; 659B CLR <sub_step
        stz sub_step
        ; 659D RTS 
        rts
attract_ranking:
        ; 659E LDA <credits_prev
        lda credits_prev
        ; 65A0 CMPA <credits
        cmp credits
        ; 65A2 LBCS restart_title
        jcc restart_title
        ; 65A6 LDA <sub_state
        lda sub_state
        ; 65A8 LDY #ranking_step_tbl
        ldx #<(ranking_step_tbl-80)
        stx rRY
        ldx #>(ranking_step_tbl-80)
        stx rRY+1
        ; 65AC LSLA 
        asl a
        ; 65AD JSR [A,Y]
        clc
        adc #80
        tay
        lda (rRY),y
        sta rJ+1
        iny
        lda (rRY),y
        sta rJ
        jsr rcall_J
update_sprites:
        ; 65AF JSR get_sprite_flip
        jsr get_sprite_flip
        ; 65B2 JMP build_sprite_buffer
        jmp build_sprite_buffer
ranking_clear_screen:
        ; 65B5 TST <screen_busy
        ldx screen_busy
        ; 65B7 BNE loc_65C5
        bne loc_65C5
        ; 65B9 LDA #$01
        lda #<($01)
        ; 65BB STA <screen_busy
        sta screen_busy
        ; 65BD LDD #$0000
        stz rB
        lda #>($0000)
        ; 65C0 JSR post_task
        jsr post_task
        ; 65C3 INC <sub_state
        inc sub_state
loc_65C5:
        ; 65C5 RTS 
        rts
ranking_draw:
        ; 65C6 TST <screen_busy
        ldx screen_busy
        ; 65C8 BNE loc_65DB
        bne loc_65DB
        ; 65CA LDA #$05
        lda #<($05)
        ; 65CC STA IO_PALBANK
        sta pal_bank
        ; 65CF LDX #ranking_task_list
        ldx #<(ranking_task_list-80)
        stx rRX
        ldx #>(ranking_task_list-80)
        stx rRX+1
        ; 65D2 JSR post_task_list
        jsr post_task_list
        ; 65D5 LDA #$C0
        lda #<($C0)
        ; 65D7 STA <state_timer
        sta state_timer
        ; 65D9 INC <sub_state
        inc sub_state
loc_65DB:
        ; 65DB RTS 
        rts
ranking_wait:
        ; 65DC DEC <state_timer
        dec state_timer
        ; 65DE BNE loc_65E9
        bne loc_65E9
        ; 65E0 JSR clear_work_ram
        jsr clear_work_ram
        ; 65E3 CLR <sub_state
        stz sub_state
        ; 65E5 CLR <sub_phase
        stz sub_phase
        ; 65E7 CLR <attract_state
        stz attract_state
loc_65E9:
        ; 65E9 RTS 
        rts
state_game:
        ; 65EA LDA <sub_state
        lda sub_state
        ; 65EC LSLA 
        asl a
        ; 65ED LDX #game_step_tbl
        ldx #<(game_step_tbl-80)
        stx rRX
        ldx #>(game_step_tbl-80)
        stx rRX+1
        ; 65F0 JMP [A,X]
        clc
        adc #80
        tay
        lda (rRX),y
        sta rJ+1
        iny
        lda (rRX),y
        sta rJ
        jmp (rJ+$2000)
