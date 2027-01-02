; tools/z80to6280.py가 만든 파일이므로 직접 고치지 말 것.
.setcpu "huc6280"
.include "zregs.inc"
.export s_state00_boot_seq := z_state00_boot_seq
.export s_state01_title := z_state01_title
.export s_state02_demo := z_state02_demo
.export s_state03_play_start := z_state03_play_start
.export s_state04_stage_setup := z_state04_stage_setup
.export s_state05_play := z_state05_play
.export s_state06_rest_check := z_state06_rest_check
.export s_state07_game_over := z_state07_game_over
.export s_state08_rest_inc := z_state08_rest_inc
.export s_state10_pause := z_state10_pause
.export s_state12_ending := z_state12_ending
.export s_state13_key_F2 := z_state13_key_F2
.export s_state14_key_F4 := z_state14_key_F4
.export s_state15_key_F5 := z_state15_key_F5
.export s_state17_key_F3 := z_state17_key_F3
.export s_state18_message := z_state18_message
.export s_state_post := z_state_post
.export s_demo_input_step := z_demo_input_step
.export s_input_update_from_a := z_input_update_from_a
.export s_password_check := z_password_check
.export s_password_init_input_buffer := z_password_init_input_buffer
.export s_draw_text_list_scrolled := z_draw_text_list_scrolled
.export s_fill_rect_scrolled := z_fill_rect_scrolled
.export s_draw_text_run_scrolled := z_draw_text_run_scrolled
.export s_draw_char_scrolled := z_draw_char_scrolled
.import q_SNSMAT,q_WRTVDP,q_area_load_keep_tiles,q_area_load_tiles_and_bgm,q_boot_logo_draw,q_clear_page0_color_00,q_clear_page0_color_ff,q_demo_caption,q_hide_all_sprites,q_load_tiles_at_block,q_load_tiles_at_row,q_palette_fade_begin,q_password_keyboard,q_pause_menu,q_play_area_setup,q_play_update,q_ram_clear,q_read_joy_and_keys,q_screen_disable,q_screen_enable,q_sprite_script_run_banked,q_sprite_upload,q_vdp_copy_logical_scrolled,q_vdp_copy_logical_wrap_dy,q_vdp_copy_rect,q_vdp_copy_rect_logical,q_vdp_copy_rect_wrap_dy,q_vdp_copy_rect_wrap_sy,q_vdp_fill_rect,q_vdp_fill_rect_wrap_dy,q_win_restore,q_win_save
.import q_vdp_copy_logical_scrolled_x,q_vdp_copy_logical_wrap_dy_x,q_vdp_copy_rect_logical_x,q_vdp_copy_rect_wrap_dy_x,q_vdp_copy_rect_wrap_sy_x,q_vdp_copy_rect_x,q_vdp_fill_rect_wrap_dy_x,q_vdp_fill_rect_x
.segment "SCRCODE"
z_add_hl_a:
; 0:40A4 add  a,l
    clc
    adc zL0
; 0:40A5 ld   l,a
    sta zL0
; 0:40A6 ret  nc
    bcs r1
    rts
r1:
; 0:40A7 inc  h
    inc zH0
; 0:40A8 ret
    rts
z_state16_nop:
; 0:427D ret
    rts
z_state16_nop_x:
; 0:427D ret
    rts
z_return_to_boot_seq:
; 0:4447 ld   hl,g_flags
    ldx #<($2302)
    stx zL0
    ldx #>($2302)
    stx zH0
; 0:444A ld   a,(hl)
    lda (zHL0)
; 0:444B and  0bfh
    and #$BF
; 0:444D ld   (hl),a
    sta (zHL0)
; 0:444E jp   L_432D
    jmp z_L_432D
z_spawn_obj_b_kind_none:
; 1:73BC ret
    rts
z_obj_b_upd_none:
; 1:75A6 ret
    rts
z_obj_b_part_draw_none:
; 1:7661 ret
    rmb0 zXP
    rts
z_obj_b_part_draw_none_x:
; 1:7661 ret
    smb0 zXP
    rts
z_obj_b_part_save_bg:
; 1:7662 exx
; 1:7663 push hl
    ldx zH1
    phx
    ldx zL1
    phx
; 1:7664 exx
; 1:7665 call bg_save_vram_pos_from_ix40
    jsr z_bg_save_vram_pos_from_ix40
; 1:7668 exx
; 1:7669 pop  hl
    plx
    stx zL1
    plx
    stx zH1
; 1:766A push hl
    ldx zH1
    phx
    ldx zL1
    phx
; 1:766B exx
; 1:766C push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 1:766D push de
    ldx zD0
    phx
    ldx zE0
    phx
; 1:766E exx
; 1:766F call obj_b_part_read_copy_params
    jsr z_obj_b_part_read_copy_params_x
; 1:7672 ld   a,004h
    lda #$04
; 1:7674 ex   de,hl
    ldx zE1
    stx zL1
    ldx zD1
    stx zH1
; 1:7675 pop  de
    plx
    stx zE1
    plx
    stx zD1
; 1:7676 push de
    ldx zD1
    phx
    ldx zE1
    phx
; 1:7677 push hl
    ldx zH1
    phx
    ldx zL1
    phx
; 1:7678 call vdp_copy_rect_wrap_sy
    jsr q_vdp_copy_rect_wrap_sy_x
; 1:767B pop  bc
    plx
    stx zC1
    plx
    stx zB1
; 1:767C pop  de
    plx
    stx zE1
    plx
    stx zD1
; 1:767D pop  hl
    plx
    stx zL1
    plx
; 1:767E ld   a,l
    lda zL1
; 1:767F pop  hl
    plx
    stx zL1
    plx
    stx zH1
; 1:7680 dec  l
    dec zL1
; 1:7681 ld   (hl),047h
    sax
    lda #$47
    sta (zHL1)
    sax
; 1:7683 inc  l
    inc zL1
; 1:7684 ld   (hl),c
    sax
    lda zC1
    sta (zHL1)
    sax
; 1:7685 inc  l
    inc zL1
; 1:7686 ld   (hl),b
    sax
    lda zB1
    sta (zHL1)
    sax
; 1:7687 inc  l
    inc zL1
; 1:7688 inc  l
    inc zL1
; 1:7689 inc  l
    inc zL1
; 1:768A ld   (hl),e
    sax
    lda zE1
    sta (zHL1)
    sax
; 1:768B inc  l
    inc zL1
; 1:768C ld   (hl),d
    sax
    lda zD1
    sta (zHL1)
    sax
; 1:768D inc  l
    inc zL1
; 1:768E ld   (hl),a
    sta (zHL1)
; 1:768F ret
    smb0 zXP
    rts
z_obj_b_part_copy_page1:
; 1:7690 exx
; 1:7691 call obj_b_part_read_copy_params
    jsr z_obj_b_part_read_copy_params_x
; 1:7694 ld   a,001h
    lda #$01
; 1:7696 jp   vdp_copy_rect_wrap_dy
    smb0 zXP
    jmp q_vdp_copy_rect_wrap_dy_x
z_obj_b_part_copy_page1_transparent:
; 1:7699 exx
; 1:769A call obj_b_part_read_copy_params
    jsr z_obj_b_part_read_copy_params_x
; 1:769D ld   a,048h
    lda #$48
; 1:769F jp   vdp_copy_logical_wrap_dy
    smb0 zXP
    jmp q_vdp_copy_logical_wrap_dy_x
z_obj_b_part_draw_scan_only:
; 1:76A2 jr   L_76F8
    jmp z_L_76F8
z_obj_b_part_draw_scan_only_x:
; 1:76A2 jr   L_76F8
    jmp z_L_76F8_x
z_obj_b_part_restore_bg:
; 1:76A4 exx
; 1:76A5 ld   e,(hl)
    lda (zHL1)
    sta zE1
; 1:76A6 inc  l
    inc zL1
; 1:76A7 ld   d,(hl)
    lda (zHL1)
    sta zD1
; 1:76A8 inc  l
    inc zL1
; 1:76A9 ld   c,(hl)
    lda (zHL1)
    sta zC1
; 1:76AA inc  l
    inc zL1
; 1:76AB ld   b,(hl)
    lda (zHL1)
    sta zB1
; 1:76AC inc  l
    inc zL1
; 1:76AD push de
    ldx zD1
    phx
    ldx zE1
    phx
; 1:76AE ld   e,(hl)
    lda (zHL1)
    sta zE1
; 1:76AF inc  l
    inc zL1
; 1:76B0 ld   d,(hl)
    lda (zHL1)
    sta zD1
; 1:76B1 inc  l
    inc zL1
; 1:76B2 ld   a,(hl)
    lda (zHL1)
; 1:76B3 ex   de,hl
    ldx zE1
    stx zL1
    ldx zD1
    stx zH1
; 1:76B4 pop  de
    plx
    stx zE1
    plx
    stx zD1
; 1:76B5 push af
    pha
    php
; 1:76B6 ld   a,001h
    lda #$01
; 1:76B8 call vdp_copy_rect_wrap_dy
    jsr q_vdp_copy_rect_wrap_dy_x
; 1:76BB pop  af
    ply
    pla
; 1:76BC or   080h
    ora #$80
; 1:76BE ld   l,a
    sta zL1
; 1:76BF ld h,hi(0CB00h)
    ldx #>$2900
    stx zH1
; 1:76C1 ld   (hl),000h
    cla
    sta (zHL1)
; 1:76C3 ret
    smb0 zXP
    rts
z_obj_b_part_draw_none_kind9:
; 1:76C4 ret
    rmb0 zXP
    rts
z_obj_b_part_draw_none_kind9_x:
; 1:76C4 ret
    smb0 zXP
    rts
z_obj_b_part_draw_none_kind10:
; 1:76C5 ret
    rmb0 zXP
    rts
z_obj_b_part_draw_none_kind10_x:
; 1:76C5 ret
    smb0 zXP
    rts
z_obj_b_part_fill_rect:
; 1:76D0 exx
; 1:76D1 call obj_b_part_read_copy_params
    jsr z_obj_b_part_read_copy_params_x
; 1:76D4 ex   de,hl
    ldx zL1
    ldy zE1
    stx zE1
    sty zL1
    ldx zH1
    ldy zD1
    stx zD1
    sty zH1
; 1:76D5 ld   a,d
    lda zD1
; 1:76D6 ld   d,000h
    stz zD1
; 1:76D8 jp   vdp_fill_rect_wrap_dy
    smb0 zXP
    jmp q_vdp_fill_rect_wrap_dy_x
z_obj_b_part_fill_ring:
; 1:76DB exx
; 1:76DC call obj_b_part_read_copy_params
    jsr z_obj_b_part_read_copy_params_x
; 1:76DF ld   a,(g_vscroll_px)
    lda $2485
; 1:76E2 neg
    eor #$FF
    inc a
; 1:76E4 add  a,e
    clc
    adc zE1
; 1:76E5 ld   e,a
    sta zE1
; 1:76E6 ld   a,b
    lda zB1
; 1:76E7 rrca
    lsr a
; 1:76E8 rrca
    lsr a
; 1:76E9 rrca
    lsr a
; 1:76EA and  01fh
    and #$1F
; 1:76EC ld   b,a
    sta zB1
; 1:76ED ld   a,c
    lda zC1
; 1:76EE rrca
    lsr a
; 1:76EF rrca
    lsr a
; 1:76F0 rrca
    lsr a
; 1:76F1 and  01fh
    and #$1F
; 1:76F3 ld   c,a
    sta zC1
; 1:76F4 ld   a,l
    lda zL1
; 1:76F5 jp   ring_fill_tile_rect
    jmp z_ring_fill_tile_rect_x
z_L_76F8:
; 1:76F8 ld   de,00004h
    ldx #<($0004)
    stx zE0
    stz zD0
z_L_76FB:
; 1:76FB cp   (hl)
    cmp (zHL0)
; 1:76FC ret  nc
    bcc r2
    rmb0 zXP
    rts
r2:
; 1:76FD add  hl,de
    clc
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
; 1:76FE djnz L_76FB
    dec zB0
    bne z_L_76FB
; 1:7700 ret
    rmb0 zXP
    rts
z_ending_st0_setup_scene1:
; 6:AD2E call ending_transition
    jsr z_ending_transition
; 6:AD31 ld   a,(g_ending_fade_done)
    lda $2BA1
; 6:AD34 or   a
; 6:AD35 ret  z
    bne r3
    rmb0 zXP
    rts
r3:
; 6:AD36 call map_setup
; 6:AD39 call screen_clear_and_enable
    jsr z_screen_clear_and_enable
; 6:AD3C ld   bc,00f07h
    ldx #<($0F07)
    stx zC0
    ldx #>($0F07)
    stx zB0
; 6:AD3F call WRTVDP
    jsr q_WRTVDP
; 6:AD42 call load_ending_tiles_picture1
    jsr z_load_ending_tiles_picture1
; 6:AD45 ld   a,005h
    lda #$05
; 6:AD47 ld   (g_vdp_copy_page),a
    sta $2338
; 6:AD4A ld   hl,tilemap_ending_phoenix
    ldx #<(d_tilemap_ending_phoenix)
    stx zL0
    ldx #>(d_tilemap_ending_phoenix)
    stx zH0
; 6:AD4D ld   bc,01808h
    ldx #<($1808)
    stx zC0
    ldx #>($1808)
    stx zB0
; 6:AD50 ld   de,00090h
    ldx #<($0090)
    stx zE0
    stz zD0
; 6:AD53 call draw_map_tile_rect
    jsr z_draw_map_tile_rect
; 6:AD56 call ending_clear_map_ring
    jsr z_ending_clear_map_ring
; 6:AD59 call ending_put_tile_strip_32x3
    jsr z_ending_put_tile_strip_32x3
; 6:AD5C call blit_ring_to_screen
    jsr z_blit_ring_to_screen
; 6:AD5F ld   a,01eh
    lda #$1E
; 6:AD61 jr   b06_L_ADAE
    bra z_b06_L_ADAE
z_ending_st1_init_flight_objects:
; 6:AD63 ld   hl,g_countdown
    ldx #<($230E)
    stx zL0
    ldx #>($230E)
    stx zH0
; 6:AD66 dec  (hl)
    lda (zHL0)
    dec a
    sta (zHL0)
; 6:AD67 ret  nz
    beq r4
    rmb0 zXP
    rts
r4:
; 6:AD68 ld   hl,spritescript_b07_604C
    ldx #<($0000)
    stx zL0
    ldx #>($0000)
    stx zH0
; 6:AD6B call sprite_script_run_banked
    jsr q_sprite_script_run_banked
; 6:AD6E call ending_clear_type31_33_sprite_base
    jsr z_ending_clear_type31_33_sprite_base
; 6:AD71 call ending_init_objects
    jsr z_ending_init_objects
; 6:AD74 jr   ending_next_step
    bra z_ending_next_step
z_ending_st2_fade_in:
; 6:AD76 call ending_update_objects
    jsr z_ending_update_objects
    bbr0 zXP,*+4
    jmp z_i6_AD79_15510_x
; 6:AD79 ld   hl,palette_ending_B0A0
    ldx #<(d_palette_ending_B0A0)
    stx zL0
    ldx #>(d_palette_ending_B0A0)
    stx zH0
; 6:AD7C call ending_transition_with_flag_cd83
    jsr z_ending_transition_with_flag_cd83
; 6:AD7F ld   a,(g_ending_fade_done)
    lda $2BA1
; 6:AD82 or   a
; 6:AD83 ret  z
    bne r5
    rmb0 zXP
    rts
r5:
; 6:AD84 jr   ending_next_step
    bra z_ending_next_step
z_ending_st3_flight:
; 6:AD86 call ending_flight_update
    jsr z_ending_flight_update
; 6:AD89 jp   ending_update_objects
    jmp z_ending_update_objects
z_ending_st4_setup_scene2:
; 6:AD8C call ending_update_objects
    jsr z_ending_update_objects
    bbr0 zXP,*+4
    jmp z_i6_AD8F_15519_x
; 6:AD8F call ending_transition
    jsr z_ending_transition
; 6:AD92 ld   a,(g_ending_fade_done)
    lda $2BA1
; 6:AD95 or   a
; 6:AD96 ret  z
    bne r6
    rmb0 zXP
    rts
r6:
; 6:AD97 call map_setup
; 6:AD9A call screen_clear_and_enable
    jsr z_screen_clear_and_enable
; 6:AD9D call load_ending_tiles_picture2
    jsr z_load_ending_tiles_picture2
; 6:ADA0 call ending_clear_map_ring
    jsr z_ending_clear_map_ring
; 6:ADA3 call ending_put_tile_block_16x14
    jsr z_ending_put_tile_block_16x14
; 6:ADA6 call blit_ring_to_screen
    jsr z_blit_ring_to_screen
; 6:ADA9 call ending_spawn_sparkles
    jsr z_ending_spawn_sparkles
; 6:ADAC ld   a,00fh
    lda #$0F
z_b06_L_ADAE:
; 6:ADAE ld   (g_countdown),a
    sta $230E
z_ending_next_step:
; 6:ADB1 ld   hl,g_ending_step
    ldx #<($2B20)
    stx zL0
    ldx #>($2B20)
    stx zH0
; 6:ADB4 inc  (hl)
    lda (zHL0)
    inc a
    sta (zHL0)
; 6:ADB5 ret
    rmb0 zXP
    rts
z_ending_st_wait_countdown:
; 6:ADB6 ld   hl,g_countdown
    ldx #<($230E)
    stx zL0
    ldx #>($230E)
    stx zH0
; 6:ADB9 dec  (hl)
    lda (zHL0)
    dec a
    sta (zHL0)
; 6:ADBA ret  nz
    beq r7
    rmb0 zXP
    rts
r7:
; 6:ADBB jr   ending_next_step
    bra z_ending_next_step
z_ending_st6_fade_in_text1:
; 6:ADBD call ending_update_objects
    jsr z_ending_update_objects
    bbr0 zXP,*+4
    jmp z_i6_ADC0_15540_x
; 6:ADC0 ld   hl,palette_ending_B0C0
    ldx #<(d_palette_ending_B0C0)
    stx zL0
    ldx #>(d_palette_ending_B0C0)
    stx zH0
; 6:ADC3 call ending_transition_with_flag_cd83
    jsr z_ending_transition_with_flag_cd83
; 6:ADC6 ld   a,(g_ending_fade_done)
    lda $2BA1
; 6:ADC9 or   a
; 6:ADCA ret  z
    bne r8
    rmb0 zXP
    rts
r8:
; 6:ADCB ld   hl,text_b06_A9D1
    ldx #<(d_text_b06_A9D1)
    stx zL0
    ldx #>(d_text_b06_A9D1)
    stx zH0
; 6:ADCE call draw_text_list_scrolled
    jsr z_draw_text_list_scrolled
; 6:ADD1 xor  a
    cla
; 6:ADD2 jr   b06_L_ADAE
    bra z_b06_L_ADAE
z_ending_st7_page_text:
; 6:ADD4 call ending_update_objects
    jsr z_ending_update_objects
    bbr0 zXP,*+4
    jmp z_i6_ADD7_15550_x
; 6:ADD7 ld   a,(g_ending_substep)
    lda $2B21
; 6:ADDA dec  a
    dec a
; 6:ADDB jr   z,b06_L_ADFC
    beq z_b06_L_ADFC
; 6:ADDD jp   p,b06_L_AE1B
    bpl z_b06_L_AE1B
; 6:ADE0 ld   a,(g_ending_page)
    lda $2BA5
; 6:ADE3 cp   002h
    cmp #$02
; 6:ADE5 jr   z,ending_next_step
    beq z_ending_next_step
; 6:ADE7 ld   hl,g_countdown
    ldx #<($230E)
    stx zL0
    ldx #>($230E)
    stx zH0
; 6:ADEA dec  (hl)
    lda (zHL0)
    dec a
    sta (zHL0)
; 6:ADEB ret  nz
    beq r9
    rmb0 zXP
    rts
r9:
; 6:ADEC ld   hl,g_ending_color12
    ldx #<($2BA7)
    stx zL0
    ldx #>($2BA7)
    stx zH0
; 6:ADEF ld   (hl),077h
    lda #$77
    sta (zHL0)
; 6:ADF1 inc  hl
    inc zL0
    bne m10
    inc zH0
m10:
; 6:ADF2 ld   (hl),007h
    lda #$07
    sta (zHL0)
z_b06_L_ADF4:
; 6:ADF4 ld   a,007h
    lda #$07
; 6:ADF6 ld   (g_ending_color_count),a
    sta $2BA9
; 6:ADF9 jp   b06_L_AEE3
    jmp z_b06_L_AEE3
z_b06_L_ADFC:
; 6:ADFC call ending_fade_out_color12
    jsr z_ending_fade_out_color12
; 6:ADFF ret  nz
    beq r11
    rmb0 zXP
    rts
r11:
; 6:AE00 ld   hl,00090h
    ldx #<($0090)
    stx zL0
    stz zH0
; 6:AE03 ld   bc,00040h
    ldx #<($0040)
    stx zC0
    stz zB0
; 6:AE06 ld   a,000h
    cla
; 6:AE08 call fill_rect_scrolled
    jsr z_fill_rect_scrolled
; 6:AE0B ld   hl,g_ending_page
    ldx #<($2BA5)
    stx zL0
    ldx #>($2BA5)
    stx zH0
; 6:AE0E inc  (hl)
    lda (zHL0)
    inc a
    sta (zHL0)
; 6:AE0F ld   a,(hl)
    lda (zHL0)
; 6:AE10 ld   hl,tbl_text_ptr_b06_A9CB
    ldx #<(d_tbl_text_ptr_b06_A9CB)
    stx zL0
    ldx #>(d_tbl_text_ptr_b06_A9CB)
    stx zH0
; 6:AE13 call read_word_table_hl
    jsr z_read_word_table_hl
; 6:AE16 call draw_text_list_scrolled
    jsr z_draw_text_list_scrolled
; 6:AE19 jr   b06_L_ADF4
    bra z_b06_L_ADF4
z_b06_L_AE1B:
; 6:AE1B call ending_fade_in_color12
    jsr z_ending_fade_in_color12
; 6:AE1E ret  nz
    beq r12
    rmb0 zXP
    rts
r12:
; 6:AE1F xor  a
    cla
; 6:AE20 ld   (g_countdown),a
    sta $230E
; 6:AE23 ld   (g_ending_substep),a
    sta $2B21
; 6:AE26 ret
    rmb0 zXP
    rts
z_ending_st8_wait_hidden_key:
; 6:AE27 call ending_update_objects
    jsr z_ending_update_objects
    bbr0 zXP,*+4
    jmp z_i6_AE2A_15587_x
; 6:AE2A ld   a,(g_ending_secret_shown)
    lda $2BA6
; 6:AE2D and  a
; 6:AE2E call z,ending_hidden_message
    bne r13
    jsr z_ending_hidden_message
r13:
; 6:AE31 jp   ending_st_wait_countdown
    jmp z_ending_st_wait_countdown
z_ending_st9_setup_scene3:
; 6:AE5B call ending_transition
    jsr z_ending_transition
; 6:AE5E ld   a,(g_ending_fade_done)
    lda $2BA1
; 6:AE61 or   a
; 6:AE62 ret  z
    bne r14
    rmb0 zXP
    rts
r14:
; 6:AE63 call map_setup
; 6:AE66 call screen_clear_and_enable
    jsr z_screen_clear_and_enable
; 6:AE69 ld   hl,tilescript_title_logo
    ldx #<($0006)
    stx zL0
    ldx #>($0006)
    stx zH0
; 6:AE6C ld   a,004h
; 6:AE6E call load_tiles_at_block
    jsr q_load_tiles_at_block
; 6:AE71 ld   de,05020h
    ldx #<($5020)
    stx zE0
    ldx #>($5020)
    stx zD0
; 6:AE74 ld   hl,06050h
    ldx #<($6050)
    stx zL0
    ldx #>($6050)
    stx zH0
; 6:AE77 call draw_title_logo
    jsr z_draw_title_logo
; 6:AE7A ld   a,01eh
    lda #$1E
; 6:AE7C jp   b06_L_ADAE
    jmp z_b06_L_ADAE
z_ending_st11_fade_in_draw_block:
; 6:AE7F ld   hl,palette_ending_B0C0
    ldx #<(d_palette_ending_B0C0)
    stx zL0
    ldx #>(d_palette_ending_B0C0)
    stx zH0
; 6:AE82 call ending_transition_with_flag_cd83
    jsr z_ending_transition_with_flag_cd83
; 6:AE85 ld   a,(g_ending_fade_done)
    lda $2BA1
; 6:AE88 or   a
; 6:AE89 ret  z
    bne r15
    rmb0 zXP
    rts
r15:
; 6:AE8A call ending_copy_32x32_block_to_screen
    jsr z_ending_copy_32x32_block_to_screen
; 6:AE8D xor  a
    cla
; 6:AE8E jp   b06_L_ADAE
    jmp z_b06_L_ADAE
z_ending_st12_wait_queue_song67:
; 6:AE91 ld   hl,g_countdown
    ldx #<($230E)
    stx zL0
    ldx #>($230E)
    stx zH0
; 6:AE94 dec  (hl)
    lda (zHL0)
    dec a
    sta (zHL0)
; 6:AE95 jr   z,b06_L_AEA1
    beq z_b06_L_AEA1
; 6:AE97 ld   a,(hl)
    lda (zHL0)
; 6:AE98 cp   05ah
    cmp #$5A
; 6:AE9A ret  nz
    beq r16
    rmb0 zXP
    rts
r16:
; 6:AE9B ld   a,067h
    lda #$67
; 6:AE9D ld   (g_snd_fade_next_id),a
    sta $22F4
; 6:AEA0 ret
    rmb0 zXP
    rts
z_b06_L_AEA1:
; 6:AEA1 xor  a
    cla
; 6:AEA2 ld   (g_ending_substep),a
    sta $2B21
; 6:AEA5 ld   a,008h
    lda #$08
; 6:AEA7 jp   b06_L_ADAE
    jmp z_b06_L_ADAE
z_ending_st13_scroll_credits:
; 6:AEAA ld   hl,(g_scroll_fine)
    ldx $2484
    stx zL0
    ldx $2484+1
    stx zH0
; 6:AEAD ld   de,00080h
    ldx #<($0080)
    stx zE0
    stz zD0
; 6:AEB0 add  hl,de
    clc
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
; 6:AEB1 ld   (g_scroll_fine),hl
    ldx zL0
    stx $2484
    ldx zH0
    stx $2484+1
; 6:AEB4 call vdp_apply_vscroll
; 6:AEB7 call sprite_table_flip
; 6:AEBA call sprite_upload
    jsr q_sprite_upload
; 6:AEBD ld   a,(g_play_frame_counter)
    lda $25B0
; 6:AEC0 and  01fh
    and #$1F
; 6:AEC2 ret  nz
    beq r17
    rmb0 zXP
    rts
r17:
; 6:AEC3 ld   hl,000f0h
    ldx #<($00F0)
    stx zL0
    stz zH0
; 6:AEC6 ld   bc,00010h
    ldx #<($0010)
    stx zC0
    stz zB0
; 6:AEC9 ld   a,000h
    cla
; 6:AECB call fill_rect_scrolled
    jsr z_fill_rect_scrolled
; 6:AECE ld   a,(g_ending_substep)
    lda $2B21
; 6:AED1 call jump_inline_table
    asl a
    tax
    jmp (t_6_AED1,x)
z_ending_credits_sub0_wait:
; 6:AEDE ld   hl,g_countdown
    ldx #<($230E)
    stx zL0
    ldx #>($230E)
    stx zH0
; 6:AEE1 dec  (hl)
    lda (zHL0)
    dec a
    sta (zHL0)
; 6:AEE2 ret  nz
    beq r18
    rmb0 zXP
    rts
r18:
z_b06_L_AEE3:
; 6:AEE3 ld   hl,g_ending_substep
    ldx #<($2B21)
    stx zL0
    ldx #>($2B21)
    stx zH0
; 6:AEE6 inc  (hl)
    lda (zHL0)
    inc a
    sta (zHL0)
; 6:AEE7 ret
    rmb0 zXP
    rts
z_ending_credits_sub1_print_list1:
; 6:AEE8 ld   hl,tbl_credit_list1_base
    ldx #<(d_tbl_credit_list1_base)
    stx zL0
    ldx #>(d_tbl_credit_list1_base)
    stx zH0
z_ending_print_next_credit_line:
; 6:AEEB ld   a,(g_credit_line)
    lda $2BA0
; 6:AEEE inc  a
    inc a
; 6:AEEF ld   (g_credit_line),a
    sta $2BA0
; 6:AEF2 call read_word_table_hl
    jsr z_read_word_table_hl
; 6:AEF5 ld   a,h
    lda zH0
; 6:AEF6 inc  a
    inc a
; 6:AEF7 ld   a,009h
    php
    lda #$09
    plp
; 6:AEF9 ld   (g_countdown),a
    sta $230E
; 6:AEFC jr   z,b06_L_AEE3
    beq z_b06_L_AEE3
; 6:AEFE ld   d,(hl)
    lda (zHL0)
    sta zD0
; 6:AEFF inc  hl
    inc zL0
    bne m19
    inc zH0
m19:
; 6:AF00 ld   e,0d8h
    ldx #$D8
    stx zE0
; 6:AF02 ld   c,0ffh
    ldx #$FF
    stx zC0
; 6:AF04 jp   draw_text_run_scrolled
    jmp z_draw_text_run_scrolled
z_ending_credits_sub2_wait_reset:
; 6:AF07 ld   hl,g_countdown
    ldx #<($230E)
    stx zL0
    ldx #>($230E)
    stx zH0
; 6:AF0A dec  (hl)
    lda (zHL0)
    dec a
    sta (zHL0)
; 6:AF0B ret  nz
    beq r20
    rmb0 zXP
    rts
r20:
; 6:AF0C xor  a
    cla
; 6:AF0D ld   (g_credit_line),a
    sta $2BA0
; 6:AF10 jr   b06_L_AEE3
    bra z_b06_L_AEE3
z_ending_credits_sub3_print_list2:
; 6:AF12 ld   hl,tbl_credit_list2_ptr
    ldx #<(d_tbl_credit_list2_ptr)
    stx zL0
    ldx #>(d_tbl_credit_list2_ptr)
    stx zH0
; 6:AF15 call ending_print_next_credit_line
    jsr z_ending_print_next_credit_line
; 6:AF18 ld   a,005h
    lda #$05
; 6:AF1A ld   (g_countdown),a
    sta $230E
; 6:AF1D ret
    rmb0 zXP
    rts
z_ending_credits_sub4_wait_done:
; 6:AF1E ld   hl,g_countdown
    ldx #<($230E)
    stx zL0
    ldx #>($230E)
    stx zH0
; 6:AF21 dec  (hl)
    lda (zHL0)
    dec a
    sta (zHL0)
; 6:AF22 ret  nz
    beq r21
    rmb0 zXP
    rts
r21:
; 6:AF23 ld   a,078h
    lda #$78
; 6:AF25 jp   b06_L_ADAE
    jmp z_b06_L_ADAE
z_ending_st15_queue_song74:
; 6:AF28 ld   a,074h
    lda #$74
; 6:AF2A ld   (g_snd_fade_next_id),a
    sta $22F4
; 6:AF2D ld   a,05ah
    lda #$5A
; 6:AF2F jp   b06_L_ADAE
    jmp z_b06_L_ADAE
z_ending_st14_wait_after_credits:
; 6:AF32 ld   hl,g_countdown
    ldx #<($230E)
    stx zL0
    ldx #>($230E)
    stx zH0
; 6:AF35 dec  (hl)
    lda (zHL0)
    dec a
    sta (zHL0)
; 6:AF36 ret  nz
    beq r22
    rmb0 zXP
    rts
r22:
; 6:AF37 ld   a,00ah
    lda #$0A
; 6:AF39 jp   b06_L_ADAE
    jmp z_b06_L_ADAE
z_ending_update_objects:
; 6:AF7A call vdp_apply_vscroll
; 6:AF7D call sprite_table_flip
; 6:AF80 call play_latch_destroy_freeze_requests
    jsr z_play_latch_destroy_freeze_requests
; 6:AF83 call enemyA_update_slots
    jsr z_enemyA_update_slots
; 6:AF86 call enemyA_apply_shapes
    jsr z_enemyA_apply_shapes
; 6:AF89 call enemyA_sprites_to_sat
    jsr z_enemyA_sprites_to_sat
; 6:AF8C call enemyB_update_all
    jsr z_enemyB_update_all
; 6:AF8F call enemyB_draw_all
    jsr z_enemyB_draw_all
    bbr0 zXP,*+4
    jmp z_i6_AF92_15749_x
; 6:AF92 call sprite_upload
    jsr q_sprite_upload
; 6:AF95 ret
    rmb0 zXP
    rts
z_ending_flight_spawn_objB09:
; 6:AFEB ld   b,009h
    ldx #$09
    stx zB0
; 6:AFED jp   spawn_obj_b_kind_from_b
    jmp z_spawn_obj_b_kind_from_b
z_ending_flight_inc_objB09_state:
; 6:AFF0 ld   hl,g_enemyB_state
    ldx #<($2C01)
    stx zL0
    ldx #>($2C01)
    stx zH0
; 6:AFF3 inc  (hl)
    lda (zHL0)
    inc a
    sta (zHL0)
; 6:AFF4 ret
    rts
z_objA_upd_31:
; 6:B125 ld   hl,g_ending_obj0
    ldx #<($3900)
    stx zL0
    ldx #>($3900)
    stx zH0
; 6:B128 ld   de,00017h
    ldx #<($0017)
    stx zE0
    stz zD0
; 6:B12B add  hl,de
    clc
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
; 6:B12C ld   e,(hl)
    sax
    lda (zHL0)
    sta zE0
    sax
; 6:B12D inc  hl
    inc zL0
    bne m23
    inc zH0
m23:
; 6:B12E ld   d,(hl)
    sax
    lda (zHL0)
    sta zD0
    sax
; 6:B12F inc  hl
    inc zL0
    bne m24
    inc zH0
m24:
; 6:B130 ld   c,(hl)
    sax
    lda (zHL0)
    sta zC0
    sax
; 6:B131 exx
; 6:B132 ld   hl,g_ending_obj1
    ldx #<($3980)
    stx zL1
    ldx #>($3980)
    stx zH1
; 6:B135 ld   de,00017h
    ldx #<($0017)
    stx zE1
    stz zD1
; 6:B138 add  hl,de
    clc
    sax
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
    sax
; 6:B139 ld   e,(hl)
    sax
    lda (zHL1)
    sta zE1
    sax
; 6:B13A inc  hl
    inc zL1
    bne m25
    inc zH1
m25:
; 6:B13B ld   d,(hl)
    sax
    lda (zHL1)
    sta zD1
    sax
; 6:B13C inc  hl
    inc zL1
    bne m26
    inc zH1
m26:
; 6:B13D ld   c,(hl)
    sax
    lda (zHL1)
    sta zC1
    sax
; 6:B13E exx
; 6:B13F call sub24_c_de_minus_shadow
    jsr z_sub24_c_de_minus_shadow
; 6:B142 push bc
    ldx zB0
    phx
    ldx zC0
    phx
; 6:B143 push de
    ldx zD0
    phx
    ldx zE0
    phx
; 6:B144 exx
; 6:B145 pop  de
    plx
    stx zE1
    plx
    stx zD1
; 6:B146 pop  bc
    plx
    stx zC1
    plx
    stx zB1
; 6:B147 exx
; 6:B148 ld   hl,000cch
    ldx #<($00CC)
    stx zL0
    stz zH0
; 6:B14B ld   e,000h
    stz zE0
; 6:B14D ld   d,l
    ldx zL0
    stx zD0
; 6:B14E ld   c,h
    ldx zH0
    stx zC0
; 6:B14F call sub24_c_de_minus_shadow
    jsr z_sub24_c_de_minus_shadow
; 6:B152 ld   (ix+002h),e
    ldy #$02
    lda zE0
    sta (zIX),y
; 6:B155 ld   (ix+003h),d
    ldy #$03
    lda zD0
    sta (zIX),y
; 6:B158 ld   a,(ix+011h)
    ldy #$11
    lda (zIX),y
; 6:B15B dec  a
    dec a
; 6:B15C ld   (ix+011h),a
    sta (zIX),y
; 6:B15F ret  nz
    beq r27
    rts
r27:
; 6:B160 ld   (ix+011h),008h
    lda #$08
    sta (zIX),y
; 6:B164 ret
    rts
z_objA_upd_32:
; 6:B174 ld   b,008h
    ldx #$08
    stx zB0
; 6:B176 ld   de,tbl_objA32_colors
    ldx #<(d_tbl_objA32_colors)
    stx zE0
    ldx #>(d_tbl_objA32_colors)
    stx zD0
; 6:B179 call anim_colors
    jsr z_anim_colors
; 6:B17C ld   hl,g_ending_obj1
    ldx #<($3980)
    stx zL0
    ldx #>($3980)
    stx zH0
; 6:B17F ld   de,00007h
    ldx #<($0007)
    stx zE0
    stz zD0
; 6:B182 add  hl,de
    clc
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
; 6:B183 ld   e,(hl)
    lda (zHL0)
    sta zE0
; 6:B184 inc  hl
    inc zL0
    bne m28
    inc zH0
m28:
; 6:B185 ld   d,(hl)
    lda (zHL0)
    sta zD0
; 6:B186 call scale_de_by_7_8_per_object_slot
    jsr z_scale_de_by_7_8_per_object_slot
; 6:B189 call set_vy
    jsr z_set_vy
; 6:B18C ld   a,(ix+003h)
    ldy #$03
    lda (zIX),y
; 6:B18F cp   0d4h
    cmp #$D4
; 6:B191 ret  c
    bcs r29
    rts
r29:
; 6:B192 xor  a
    cla
; 6:B193 ld   (ix+003h),a
    sta (zIX),y
; 6:B196 ret
    rts
z_objA_init_32:
; 6:B1B6 ld   (ix+010h),053h
    ldy #$10
    lda #$53
    sta (zIX),y
; 6:B1BA jp   b06_L_B392
    jmp z_b06_L_B392
z_objA_init_31:
; 6:B1BD xor  a
    cla
; 6:B1BE ld   (ix+006h),a
    ldy #$06
    sta (zIX),y
; 6:B1C1 ld   (ix+011h),008h
    ldy #$11
    lda #$08
    sta (zIX),y
; 6:B1C5 ld   (ix+010h),052h
    ldy #$10
    lda #$52
    sta (zIX),y
; 6:B1C9 ld   (ix+003h),0cch
    ldy #$03
    lda #$CC
    sta (zIX),y
; 6:B1CD ret
    rts
z_ending_flight_start_accel_obj1:
; 6:B256 ld   ix,g_ending_obj0
    ldx #<($3900)
    stx zIX
    ldx #>($3900)
    stx zIX+1
; 6:B25A jr   b06_L_B260
    bra z_b06_L_B260
z_ending_flight_start_accel_obj2:
; 6:B25C ld   ix,g_ending_obj1
    ldx #<($3980)
    stx zIX
    ldx #>($3980)
    stx zIX+1
z_b06_L_B260:
; 6:B260 push ix
    ldx zIX+1
    phx
    ldx zIX
    phx
; 6:B262 pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 6:B263 ld   a,006h
    lda #$06
; 6:B265 add  a,l
    clc
    adc zL0
; 6:B266 ld   l,a
    sta zL0
; 6:B267 ld   (hl),001h
    lda #$01
    sta (zHL0)
; 6:B269 ld   a,005h
    lda #$05
; 6:B26B add  a,l
    clc
    adc zL0
; 6:B26C ld   l,a
    sta zL0
; 6:B26D ld   (hl),001h
    lda #$01
    sta (zHL0)
; 6:B26F ret
    rts
z_objB_upd_09:
; 6:B270 call objB_flush_pending_parts
    jsr z_objB_flush_pending_parts
; 6:B273 ld   a,(ix+001h)
    ldy #$01
    lda (zIX),y
; 6:B276 call jump_inline_table
    asl a
    tax
    jmp (t_6_B276,x)
z_objB09_st0_blink:
; 6:B27F call objB09_animate_4frames
    jsr z_objB09_animate_4frames
; 6:B282 ld   a,(g_play_frame_counter)
    lda $25B0
; 6:B285 rrca
    lsr a
    bcc m30
    ora #$80
m30:
; 6:B286 rrca
    lsr a
; 6:B287 jr   c,b06_L_B293
    bcs z_b06_L_B293
; 6:B289 ld   a,001h
    lda #$01
; 6:B28B ld   (g_enemyA0_f14),a
    sta $3414
; 6:B28E ld   (ix+046h),0c0h
    ldy #$46
    lda #$C0
    sta (zIX),y
; 6:B292 ret
    rts
z_b06_L_B293:
; 6:B293 xor  a
    cla
; 6:B294 ld   (g_enemyA0_f14),a
    sta $3414
; 6:B297 ld   (ix+046h),030h
    ldy #$46
    lda #$30
    sta (zIX),y
; 6:B29B ret
    rts
z_objB09_st1_show:
; 6:B29C xor  a
    cla
; 6:B29D ld   (g_enemyA0_f14),a
    sta $3414
; 6:B2A0 call objB09_animate_4frames
    jsr z_objB09_animate_4frames
; 6:B2A3 ld   (ix+046h),0c0h
    ldy #$46
    lda #$C0
    sta (zIX),y
; 6:B2A7 ret
    rts
z_objB09_st2_leave_up:
; 6:B2A8 xor  a
    cla
; 6:B2A9 ld   (g_enemyA0_f14),a
    sta $3414
; 6:B2AC bit  7,(ix+046h)
    ldy #$46
    lda (zIX),y
    and #$80
; 6:B2B0 call nz,objB09_erase_all
    beq r32
    jsr z_objB09_erase_all
r32:
; 6:B2B3 bit  6,(ix+046h)
    ldy #$46
    lda (zIX),y
    and #$40
; 6:B2B7 jr   nz,b06_L_B2E7
    bne z_b06_L_B2E7
; 6:B2B9 ld   a,(ix+046h)
    lda (zIX),y
; 6:B2BC xor  0c0h
    eor #$C0
; 6:B2BE jp   z,obj_b_free
    bne *+5
    jmp z_obj_b_free
; 6:B2C1 call objB09_animate_4frames
    jsr z_objB09_animate_4frames
; 6:B2C4 ld   (ix+046h),0c0h
    ldy #$46
    sax
    lda #$C0
    sta (zIX),y
    sax
; 6:B2C8 ld   hl,(g_scroll_fine)
    ldx $2484
    stx zL0
    ldx $2484+1
    stx zH0
; 6:B2CB ld   de,00100h
    stz zE0
    ldx #>($0100)
    stx zD0
; 6:B2CE add  hl,de
    clc
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
; 6:B2CF ld   (g_scroll_fine),hl
    ldx zL0
    stx $2484
    ldx zH0
    stx $2484+1
; 6:B2D2 ld   h,(ix+003h)
    ldy #$03
    sax
    lda (zIX),y
    sta zH0
    sax
; 6:B2D5 ld   l,(ix+002h)
    ldy #$02
    sax
    lda (zIX),y
    sta zL0
    sax
; 6:B2D8 or   a
; 6:B2D9 sbc  hl,de
    sec
    lda zL0
    sbc zE0
    sta zL0
    lda zH0
    sbc zD0
    sta zH0
; 6:B2DB ld   (ix+003h),h
    ldy #$03
    lda zH0
    sta (zIX),y
; 6:B2DE ld   (ix+002h),l
    ldy #$02
    lda zL0
    sta (zIX),y
; 6:B2E1 ret
    rts
z_b06_L_B2E7:
; 6:B2E7 set  6,(ix+038h)
    ldy #$38
    lda (zIX),y
    ora #$40
    sta (zIX),y
; 6:B2EB ret
    rts
z_objB_init_09:
; 6:B315 call obj_b_init_slot
    jsr z_obj_b_init_slot
; 6:B318 ld   (ix+005h),060h
    ldy #$05
    lda #$60
    sta (zIX),y
; 6:B31C ld   (ix+003h),060h
    ldy #$03
    lda #$60
    sta (zIX),y
; 6:B320 ld   (ix+006h),001h
    ldy #$06
    lda #$01
    sta (zIX),y
; 6:B324 ld   de,objB09_part_rec_0
    ldx #<(d_objB09_part_rec_0)
    stx zE0
    ldx #>(d_objB09_part_rec_0)
    stx zD0
; 6:B327 call obj_b_load_part
    jsr z_obj_b_load_part
; 6:B32A ld   de,objB09_part_rec_1
    ldx #<(d_objB09_part_rec_1)
    stx zE0
    ldx #>(d_objB09_part_rec_1)
    stx zD0
; 6:B32D call obj_b_load_next_part
    jsr z_obj_b_load_next_part
; 6:B330 ld   de,objB09_part_rec_2
    ldx #<(d_objB09_part_rec_2)
    stx zE0
    ldx #>(d_objB09_part_rec_2)
    stx zD0
; 6:B333 call obj_b_load_next_part
    jsr z_obj_b_load_next_part
; 6:B336 ld   de,objB09_part_rec_3
    ldx #<(d_objB09_part_rec_3)
    stx zE0
    ldx #>(d_objB09_part_rec_3)
    stx zD0
; 6:B339 call obj_b_load_next_part
    jsr z_obj_b_load_next_part
; 6:B33C jp   obj_b_list_terminate
    jmp z_obj_b_list_terminate
z_objA_init_33:
; 6:B38A ld   (ix+006h),000h
    ldy #$06
    cla
    sta (zIX),y
; 6:B38E ld   (ix+010h),054h
    ldy #$10
    lda #$54
    sta (zIX),y
z_b06_L_B392:
; 6:B392 call rnd
    jsr z_rnd
; 6:B395 add  a,(ix+003h)
    ldy #$03
    clc
    adc (zIX),y
; 6:B398 adc  a,(ix+005h)
    ldy #$05
    adc (zIX),y
; 6:B39B ld   (ix+060h),a
    ldy #$60
    sta (zIX),y
; 6:B39E ret
    rts
z_objA_upd_33:
; 6:B39F ld   b,008h
    ldx #$08
    stx zB0
; 6:B3A1 ld   de,tbl_objA33_colors
    ldx #<(d_tbl_objA33_colors)
    stx zE0
    ldx #>(d_tbl_objA33_colors)
    stx zD0
; 6:B3A4 jp   anim_colors
    jmp z_anim_colors
z_P_KW16:
; 6:B8CC ld   hl,g_item_hearts
    ldx #<($26DC)
    stx zL0
    ldx #>($26DC)
    stx zH0
; 6:B8CF ld   bc,00013h
    ldx #<($0013)
    stx zC0
    stz zB0
; 6:B8D2 jr   b06_L_B8EA
    bra z_b06_L_B8EA
z_P_KW0:
; 6:B8E4 ld   hl,g_item_boss_door_keys
    ldx #<($268C)
    stx zL0
    ldx #>($268C)
    stx zH0
; 6:B8E7 ld   bc,00047h
    ldx #<($0047)
    stx zC0
    stz zB0
z_b06_L_B8EA:
; 6:B8EA ld   a,001h
    lda #$01
z_b06_L_B8EC:
; 6:B8EC ld   d,h
    ldx zH0
    stx zD0
; 6:B8ED ld   e,l
    ldx zL0
    stx zE0
; 6:B8EE inc  de
    inc zE0
    bne m33
    inc zD0
m33:
; 6:B8EF ld   (hl),a
    sta (zHL0)
; 6:B8F0 ldir
    jsr n_ldir0
; 6:B8F2 ret
    rts
z_P_KW1:
; 6:B902 ld   a,001h
    lda #$01
; 6:B904 ld   (g_cheat_big_pickups),a
    sta $25E3
; 6:B907 ret
    rts
z_P_KW2:
; 6:B911 ld   a,009h
    lda #$09
; 6:B913 ld   (g_keep_equip_stock),a
    sta $2670
; 6:B916 ret
    rts
z_P_KW3:
; 6:B91D ld   a,003h
    lda #$03
; 6:B91F ld   (g_item_speed_lv),a
    sta $2650
; 6:B922 ret
    rts
z_P_KW4:
; 6:B92E ld   a,0c8h
    lda #$C8
; 6:B930 ld   (g_powerup_currency),a
    sta $2645
; 6:B933 ret
    rts
z_P_KW5:
; 6:B943 ld   a,009h
    lda #$09
; 6:B945 ld   (g_warp_tickets),a
    sta $2684
; 6:B948 ret
    rts
z_P_KW6:
; 6:B958 ld   hl,g_item_speed_lv
    ldx #<($2650)
    stx zL0
    ldx #>($2650)
    stx zH0
; 6:B95B ld   bc,0003bh
    ldx #<($003B)
    stx zC0
    stz zB0
; 6:B95E jr   b06_L_B8EA
    bra z_b06_L_B8EA
z_P_KW7:
; 6:B96E ld   a,(g_rest_bcd)
    lda $2360
; 6:B971 add  a,010h
    sed
    clc
    adc #$10
    cld
; 6:B973 daa
; 6:B974 ret  c
    bcc r34
    rts
r34:
; 6:B975 ld   (g_rest_bcd),a
    sta $2360
; 6:B978 ret
    rts
z_P_KW8:
; 6:B98A ld   hl,0000ch
    ldx #<($000C)
    stx zL0
    stz zH0
; 6:B98D ld   (g_next_state),hl
    ldx zL0
    stx $25DA
    ldx zH0
    stx $25DA+1
; 6:B990 xor  a
    cla
; 6:B991 ld   (g_scroll_delta),a
    sta $2488
; 6:B994 ld   (g_snd_save_lock),a
    sta $22F2
; 6:B997 ld   (g_snd_saved0_id),a
    sta $2292
; 6:B99A ld   (g_snd_saved1_id),a
    sta $22B2
; 6:B99D ld   (g_snd_saved2_id),a
    sta $22D2
; 6:B9A0 ld   a,014h
    lda #$14
; 6:B9A2 ld   (g_enemyA_sat_count),a
    sta $25A8
; 6:B9A5 ret
    rts
z_P_KW9:
; 6:B9AC ld   a,001h
    lda #$01
; 6:B9AE ld   (g_cheat_C4D1),a
    sta $25D1
; 6:B9B1 ld   hl,g_item_speed_lv
    ldx #<($2650)
    stx zL0
    ldx #>($2650)
    stx zH0
; 6:B9B4 ld   bc,000a7h
    ldx #<($00A7)
    stx zC0
    stz zB0
; 6:B9B7 ld   a,003h
    lda #$03
; 6:B9B9 jp   b06_L_B8EC
    jmp z_b06_L_B8EC
z_P_KW10:
; 6:B9C7 ld   a,006h
    lda #$06
; 6:B9C9 ld   (g_area_map_uses),a
    sta $2674
; 6:B9CC ld   a,03fh
    lda #$3F
; 6:B9CE ld   (g_area_map_bits),a
    sta $2675
; 6:B9D1 ret
    rts
z_P_KW11:
; 6:B9E2 ld   a,001h
    lda #$01
; 6:B9E4 ld   (g_cheat_inf_rest),a
    sta $25E0
; 6:B9E7 ret
    rts
z_P_KW12:
; 6:B9F1 ld   a,003h
    lda #$03
; 6:B9F3 ld   (g_shot_power),a
    sta $265C
; 6:B9F6 ld   (g_cheat_autofire),a
    sta $25E1
; 6:B9F9 jp   shot_power_apply
    jmp z_shot_power_apply
z_P_KW13:
; 6:BA0A ld   a,001h
    lda #$01
; 6:BA0C ld   (g_cheat_invincible),a
    sta $25E2
; 6:BA0F ret
    rts
z_P_KW14:
; 6:BA1C ld   a,006h
    lda #$06
; 6:BA1E ld   (g_stage_map_count),a
    sta $2678
; 6:BA21 ld   a,03fh
    lda #$3F
; 6:BA23 ld   (g_stage_map_bits),a
    sta $2679
; 6:BA26 ret
    rts
z_P_KW15:
; 6:BA2E ld   a,003h
    lda #$03
; 6:BA30 ld   (g_shot_power),a
    sta $265C
; 6:BA33 jp   shot_power_apply
    jmp z_shot_power_apply
z_L_432D:
; 0:432D xor  a
    cla
z_set_state:
; 0:432E ld   (g_state),a
    sta $2300
; 0:4331 ld   a,020h
    lda #$20
; 0:4333 ld   (g_state_timer),a
    sta $2304
; 0:4336 jp   L_4399
    bra z_L_4399
z_L_4399:
; 0:4399 xor  a
    cla
; 0:439A ld   (g_substate),a
    sta $2301
; 0:439D ret
    rmb0 zXP
    rts
z_draw_text_run_scrolled:
; 0:4FC8 ld   a,(hl)
    lda (zHL0)
; 0:4FC9 inc  hl
    inc zL0
    bne m35
    inc zH0
m35:
; 0:4FCA ld   b,a
    sta zB0
; 0:4FCB inc  b
    inc zB0
; 0:4FCC ret  z
    bne r36
    rmb0 zXP
    rts
r36:
; 0:4FCD inc  b
    inc zB0
; 0:4FCE jr   z,draw_text_list_scrolled
    bne *+5
    jmp z_draw_text_list_scrolled
; 0:4FD0 inc  b
    inc zB0
; 0:4FD1 jr   z,L_4FDD
    beq z_L_4FDD
; 0:4FD3 and  c
    and zC0
; 0:4FD4 call draw_char_scrolled
    jsr z_draw_char_scrolled
; 0:4FD7 ld   a,d
    lda zD0
; 0:4FD8 add  a,008h
    clc
    adc #$08
; 0:4FDA ld   d,a
    sta zD0
; 0:4FDB jr   draw_text_run_scrolled
    bra z_draw_text_run_scrolled
z_L_4FDD:
; 0:4FDD ld   a,(hl)
    lda (zHL0)
; 0:4FDE add  a,d
    clc
    adc zD0
; 0:4FDF ld   d,a
    sta zD0
; 0:4FE0 inc  hl
    inc zL0
    bne m37
    inc zH0
m37:
; 0:4FE1 ld   a,(hl)
    lda (zHL0)
; 0:4FE2 add  a,e
    clc
    adc zE0
; 0:4FE3 ld   e,a
    sta zE0
; 0:4FE4 inc  hl
    inc zL0
    bne m38
    inc zH0
m38:
; 0:4FE5 jr   draw_text_run_scrolled
    bra z_draw_text_run_scrolled
z_obj_b_list_terminate:
; 1:61CD xor  a
    cla
; 1:61CE ld   (hl),a
    sta (zHL0)
; 1:61CF ret
    rts
z_ring_fill_tile_rect_x:
; 1:631A ex   af,af'
    sta zA2
; 1:631B call screen_to_ring_addr
    jsr z_screen_to_ring_addr_x
; 1:631E ld   a,b
    lda zB1
; 1:631F ex   af,af'
    ldx zA2
    sta zA2
    txa
z_L_6320_x:
; 1:6320 ex   af,af'
    ldx zA2
    sta zA2
    txa
; 1:6321 ld   b,a
    sta zB1
; 1:6322 ex   af,af'
    ldx zA2
    sta zA2
    txa
; 1:6323 push hl
    ldx zH1
    phx
    ldx zL1
    phx
z_L_6324_x:
; 1:6324 ld   (hl),a
    sta (zHL1)
; 1:6325 inc  hl
    inc zL1
    bne m39
    inc zH1
m39:
; 1:6326 djnz L_6324
    dec zB1
    bne z_L_6324_x
; 1:6328 pop  hl
    plx
    stx zL1
    plx
    stx zH1
; 1:6329 ld   de,00020h
    ldx #<($0020)
    stx zE1
    stz zD1
; 1:632C add  hl,de
    clc
    sax
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
    sax
; 1:632D res  2,h
    rmb2 zH1
; 1:632F dec  c
    dec zC1
; 1:6330 jr   nz,L_6320
    bne z_L_6320_x
; 1:6332 ret
    smb0 zXP
    rts
z_anim_colors:
; 1:70FD inc  (ix+060h)
    ldy #$60
    lda (zIX),y
    inc a
    sta (zIX),y
; 1:7100 ld   a,(ix+060h)
    lda (zIX),y
; 1:7103 and  b
    and zB0
; 1:7104 jp   z,obj_write_sprite_colors
    bne *+5
    jmp z_obj_write_sprite_colors
; 1:7107 ld   de,tbl_obj_a_colors
    ldx #<(d_tbl_obj_a_colors)
    stx zE0
    ldx #>(d_tbl_obj_a_colors)
    stx zD0
; 1:710A jp   obj_set_colors
    jmp z_obj_set_colors
z_spawn_obj_b_kind_from_b:
; 1:7349 ld   a,c
; 1:734A ld   a,b
    lda zB0
; 1:734B ld   (g_spawn_kind),a
    sta $2904
; 1:734E jr   spawn_obj_b_by_kind
    bra z_spawn_obj_b_by_kind
z_spawn_obj_b_by_kind:
; 1:735F cp   020h
    cmp #$20
; 1:7361 jp   nc,L_73BD
    bcs z_L_73BD
; 1:7364 cp   006h
    cmp #$06
; 1:7366 jp   c,L_7450
    bcc z_L_7450
; 1:7369 call obj_b_find_free_slot
    jsr z_obj_b_find_free_slot
; 1:736C ret  nz
    beq r40
    rts
r40:
; 1:736D push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 1:736E pop  ix
    plx
    stx zIX
    plx
    stx zIX+1
; 1:7370 ld   (ix+040h),b
    ldy #$40
    lda zB0
    sta (zIX),y
z_L_7373:
; 1:7373 set  5,l
    smb5 zL0
; 1:7375 xor  a
    cla
; 1:7376 ld   (hl),a
    sta (zHL0)
; 1:7377 ld   a,(g_spawn_kind)
    lda $2904
; 1:737A dec  a
    dec a
; 1:737B call jump_inline_table
    asl a
    tax
    jmp (t_1_737B,x)
z_L_73BD:
; 1:73BD call obj_b_find_free_slot
    jsr z_obj_b_find_free_slot
; 1:73C0 jp   obj_b_init_slot
    jmp z_obj_b_init_slot
z_L_7450:
; 1:7450 call obj_b_find_free_slot_d300
    jsr z_obj_b_find_free_slot_d300
; 1:7453 ret  nz
    beq r41
    rts
r41:
; 1:7454 push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 1:7455 pop  ix
    plx
    stx zIX
    plx
    stx zIX+1
; 1:7457 ld   (ix+040h),b
    ldy #$40
    lda zB0
    sta (zIX),y
; 1:745A jp   L_7373
    bra z_L_7373
z_obj_b_free:
; 1:75CC push ix
    ldx zIX+1
    phx
    ldx zIX
    phx
; 1:75CE pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 1:75CF jr   L_75D4
    bra z_L_75D4
z_L_75D4:
; 1:75D4 ld   (hl),000h
    cla
    sta (zHL0)
; 1:75D6 set  5,l
; 1:75D8 ret
    rts
z_obj_b_part_save_bg_x:
; 1:7662 exx
; 1:7663 push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 1:7664 exx
; 1:7665 call bg_save_vram_pos_from_ix40
    jsr z_bg_save_vram_pos_from_ix40_x
; 1:7668 exx
; 1:7669 pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 1:766A push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 1:766B exx
; 1:766C push hl
    ldx zH1
    phx
    ldx zL1
    phx
; 1:766D push de
    ldx zD1
    phx
    ldx zE1
    phx
; 1:766E exx
; 1:766F call obj_b_part_read_copy_params
    jsr z_obj_b_part_read_copy_params
; 1:7672 ld   a,004h
    lda #$04
; 1:7674 ex   de,hl
    ldx zE0
    stx zL0
    ldx zD0
    stx zH0
; 1:7675 pop  de
    plx
    stx zE0
    plx
    stx zD0
; 1:7676 push de
    ldx zD0
    phx
    ldx zE0
    phx
; 1:7677 push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 1:7678 call vdp_copy_rect_wrap_sy
    jsr q_vdp_copy_rect_wrap_sy
; 1:767B pop  bc
    plx
    stx zC0
    plx
    stx zB0
; 1:767C pop  de
    plx
    stx zE0
    plx
    stx zD0
; 1:767D pop  hl
    plx
    stx zL0
    plx
; 1:767E ld   a,l
    lda zL0
; 1:767F pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 1:7680 dec  l
    dec zL0
; 1:7681 ld   (hl),047h
    sax
    lda #$47
    sta (zHL0)
    sax
; 1:7683 inc  l
    inc zL0
; 1:7684 ld   (hl),c
    sax
    lda zC0
    sta (zHL0)
    sax
; 1:7685 inc  l
    inc zL0
; 1:7686 ld   (hl),b
    sax
    lda zB0
    sta (zHL0)
    sax
; 1:7687 inc  l
    inc zL0
; 1:7688 inc  l
    inc zL0
; 1:7689 inc  l
    inc zL0
; 1:768A ld   (hl),e
    sax
    lda zE0
    sta (zHL0)
    sax
; 1:768B inc  l
    inc zL0
; 1:768C ld   (hl),d
    sax
    lda zD0
    sta (zHL0)
    sax
; 1:768D inc  l
    inc zL0
; 1:768E ld   (hl),a
    sta (zHL0)
; 1:768F ret
    rmb0 zXP
    rts
z_obj_b_part_copy_page1_x:
; 1:7690 exx
; 1:7691 call obj_b_part_read_copy_params
    jsr z_obj_b_part_read_copy_params
; 1:7694 ld   a,001h
    lda #$01
; 1:7696 jp   vdp_copy_rect_wrap_dy
    rmb0 zXP
    jmp q_vdp_copy_rect_wrap_dy
z_obj_b_part_copy_page1_transparent_x:
; 1:7699 exx
; 1:769A call obj_b_part_read_copy_params
    jsr z_obj_b_part_read_copy_params
; 1:769D ld   a,048h
    lda #$48
; 1:769F jp   vdp_copy_logical_wrap_dy
    rmb0 zXP
    jmp q_vdp_copy_logical_wrap_dy
z_obj_b_part_restore_bg_x:
; 1:76A4 exx
; 1:76A5 ld   e,(hl)
    lda (zHL0)
    sta zE0
; 1:76A6 inc  l
    inc zL0
; 1:76A7 ld   d,(hl)
    lda (zHL0)
    sta zD0
; 1:76A8 inc  l
    inc zL0
; 1:76A9 ld   c,(hl)
    lda (zHL0)
    sta zC0
; 1:76AA inc  l
    inc zL0
; 1:76AB ld   b,(hl)
    lda (zHL0)
    sta zB0
; 1:76AC inc  l
    inc zL0
; 1:76AD push de
    ldx zD0
    phx
    ldx zE0
    phx
; 1:76AE ld   e,(hl)
    lda (zHL0)
    sta zE0
; 1:76AF inc  l
    inc zL0
; 1:76B0 ld   d,(hl)
    lda (zHL0)
    sta zD0
; 1:76B1 inc  l
    inc zL0
; 1:76B2 ld   a,(hl)
    lda (zHL0)
; 1:76B3 ex   de,hl
    ldx zE0
    stx zL0
    ldx zD0
    stx zH0
; 1:76B4 pop  de
    plx
    stx zE0
    plx
    stx zD0
; 1:76B5 push af
    pha
    php
; 1:76B6 ld   a,001h
    lda #$01
; 1:76B8 call vdp_copy_rect_wrap_dy
    jsr q_vdp_copy_rect_wrap_dy
; 1:76BB pop  af
    ply
    pla
; 1:76BC or   080h
    ora #$80
; 1:76BE ld   l,a
    sta zL0
; 1:76BF ld h,hi(0CB00h)
    ldx #>$2900
    stx zH0
; 1:76C1 ld   (hl),000h
    cla
    sta (zHL0)
; 1:76C3 ret
    rmb0 zXP
    rts
z_obj_b_part_fill_rect_x:
; 1:76D0 exx
; 1:76D1 call obj_b_part_read_copy_params
    jsr z_obj_b_part_read_copy_params
; 1:76D4 ex   de,hl
    ldx zL0
    ldy zE0
    stx zE0
    sty zL0
    ldx zH0
    ldy zD0
    stx zD0
    sty zH0
; 1:76D5 ld   a,d
    lda zD0
; 1:76D6 ld   d,000h
    stz zD0
; 1:76D8 jp   vdp_fill_rect_wrap_dy
    rmb0 zXP
    jmp q_vdp_fill_rect_wrap_dy
z_obj_b_part_fill_ring_x:
; 1:76DB exx
; 1:76DC call obj_b_part_read_copy_params
    jsr z_obj_b_part_read_copy_params
; 1:76DF ld   a,(g_vscroll_px)
    lda $2485
; 1:76E2 neg
    eor #$FF
    inc a
; 1:76E4 add  a,e
    clc
    adc zE0
; 1:76E5 ld   e,a
    sta zE0
; 1:76E6 ld   a,b
    lda zB0
; 1:76E7 rrca
    lsr a
; 1:76E8 rrca
    lsr a
; 1:76E9 rrca
    lsr a
; 1:76EA and  01fh
    and #$1F
; 1:76EC ld   b,a
    sta zB0
; 1:76ED ld   a,c
    lda zC0
; 1:76EE rrca
    lsr a
; 1:76EF rrca
    lsr a
; 1:76F0 rrca
    lsr a
; 1:76F1 and  01fh
    and #$1F
; 1:76F3 ld   c,a
    sta zC0
; 1:76F4 ld   a,l
    lda zL0
; 1:76F5 jp   ring_fill_tile_rect
    jmp z_ring_fill_tile_rect
z_L_76F8_x:
; 1:76F8 ld   de,00004h
    ldx #<($0004)
    stx zE1
    stz zD1
z_L_76FB_x:
; 1:76FB cp   (hl)
    cmp (zHL1)
; 1:76FC ret  nc
    bcc r42
    smb0 zXP
    rts
r42:
; 1:76FD add  hl,de
    clc
    sax
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
    sax
; 1:76FE djnz L_76FB
    dec zB1
    bne z_L_76FB_x
; 1:7700 ret
    smb0 zXP
    rts
z_shot_power_apply:
; 1:7FA9 ld   a,(g_shot_power)
    lda $265C
; 1:7FAC ld   de,tbl_shot_power
    ldx #<(d_tbl_shot_power)
    stx zE0
    ldx #>(d_tbl_shot_power)
    stx zD0
; 1:7FAF call read_word_table_de
    jsr z_read_word_table_de
; 1:7FB2 ld   a,e
    lda zE0
; 1:7FB3 ld   (g_shot_max),a
    sta $264A
; 1:7FB6 ld   a,d
    lda zD0
; 1:7FB7 ld   (g_shot_lifetime),a
    sta $2642
; 1:7FBA ret
    rts
z_i6_AD79_15510_x:
; 6:AD79 ld   hl,palette_ending_B0A0
    ldx #<(d_palette_ending_B0A0)
    stx zL1
    ldx #>(d_palette_ending_B0A0)
    stx zH1
; 6:AD7C call ending_transition_with_flag_cd83
    jsr z_ending_transition_with_flag_cd83_x
; 6:AD7F ld   a,(g_ending_fade_done)
    lda $2BA1
; 6:AD82 or   a
; 6:AD83 ret  z
    bne r43
    smb0 zXP
    rts
r43:
; 6:AD84 jr   ending_next_step
    bra z_ending_next_step_x
z_i6_AD8F_15519_x:
; 6:AD8F call ending_transition
    jsr z_ending_transition_x
; 6:AD92 ld   a,(g_ending_fade_done)
    lda $2BA1
; 6:AD95 or   a
; 6:AD96 ret  z
    bne r44
    smb0 zXP
    rts
r44:
; 6:AD97 call map_setup
; 6:AD9A call screen_clear_and_enable
    jsr z_screen_clear_and_enable_x
; 6:AD9D call load_ending_tiles_picture2
    jsr z_load_ending_tiles_picture2_x
; 6:ADA0 call ending_clear_map_ring
    jsr z_ending_clear_map_ring_x
; 6:ADA3 call ending_put_tile_block_16x14
    jsr z_ending_put_tile_block_16x14_x
; 6:ADA6 call blit_ring_to_screen
    jsr z_blit_ring_to_screen_x
; 6:ADA9 call ending_spawn_sparkles
    jsr z_ending_spawn_sparkles_x
; 6:ADAC ld   a,00fh
    lda #$0F
z_b06_L_ADAE_x:
; 6:ADAE ld   (g_countdown),a
    sta $230E
z_ending_next_step_x:
; 6:ADB1 ld   hl,g_ending_step
    ldx #<($2B20)
    stx zL1
    ldx #>($2B20)
    stx zH1
; 6:ADB4 inc  (hl)
    lda (zHL1)
    inc a
    sta (zHL1)
; 6:ADB5 ret
    smb0 zXP
    rts
z_i6_ADC0_15540_x:
; 6:ADC0 ld   hl,palette_ending_B0C0
    ldx #<(d_palette_ending_B0C0)
    stx zL1
    ldx #>(d_palette_ending_B0C0)
    stx zH1
; 6:ADC3 call ending_transition_with_flag_cd83
    jsr z_ending_transition_with_flag_cd83_x
; 6:ADC6 ld   a,(g_ending_fade_done)
    lda $2BA1
; 6:ADC9 or   a
; 6:ADCA ret  z
    bne r45
    smb0 zXP
    rts
r45:
; 6:ADCB ld   hl,text_b06_A9D1
    ldx #<(d_text_b06_A9D1)
    stx zL1
    ldx #>(d_text_b06_A9D1)
    stx zH1
; 6:ADCE call draw_text_list_scrolled
    jsr z_draw_text_list_scrolled_x
; 6:ADD1 xor  a
    cla
; 6:ADD2 jr   b06_L_ADAE
    bra z_b06_L_ADAE_x
z_i6_ADD7_15550_x:
; 6:ADD7 ld   a,(g_ending_substep)
    lda $2B21
; 6:ADDA dec  a
    dec a
; 6:ADDB jr   z,b06_L_ADFC
    beq z_b06_L_ADFC_x
; 6:ADDD jp   p,b06_L_AE1B
    bpl z_b06_L_AE1B_x
; 6:ADE0 ld   a,(g_ending_page)
    lda $2BA5
; 6:ADE3 cp   002h
    cmp #$02
; 6:ADE5 jr   z,ending_next_step
    beq z_ending_next_step_x
; 6:ADE7 ld   hl,g_countdown
    ldx #<($230E)
    stx zL1
    ldx #>($230E)
    stx zH1
; 6:ADEA dec  (hl)
    lda (zHL1)
    dec a
    sta (zHL1)
; 6:ADEB ret  nz
    beq r46
    smb0 zXP
    rts
r46:
; 6:ADEC ld   hl,g_ending_color12
    ldx #<($2BA7)
    stx zL1
    ldx #>($2BA7)
    stx zH1
; 6:ADEF ld   (hl),077h
    lda #$77
    sta (zHL1)
; 6:ADF1 inc  hl
    inc zL1
    bne m47
    inc zH1
m47:
; 6:ADF2 ld   (hl),007h
    lda #$07
    sta (zHL1)
z_b06_L_ADF4_x:
; 6:ADF4 ld   a,007h
    lda #$07
; 6:ADF6 ld   (g_ending_color_count),a
    sta $2BA9
; 6:ADF9 jp   b06_L_AEE3
    bra z_b06_L_AEE3_x
z_b06_L_ADFC_x:
; 6:ADFC call ending_fade_out_color12
    jsr z_ending_fade_out_color12_x
; 6:ADFF ret  nz
    beq r48
    smb0 zXP
    rts
r48:
; 6:AE00 ld   hl,00090h
    ldx #<($0090)
    stx zL1
    stz zH1
; 6:AE03 ld   bc,00040h
    ldx #<($0040)
    stx zC1
    stz zB1
; 6:AE06 ld   a,000h
    cla
; 6:AE08 call fill_rect_scrolled
    jsr z_fill_rect_scrolled_x
; 6:AE0B ld   hl,g_ending_page
    ldx #<($2BA5)
    stx zL1
    ldx #>($2BA5)
    stx zH1
; 6:AE0E inc  (hl)
    lda (zHL1)
    inc a
    sta (zHL1)
; 6:AE0F ld   a,(hl)
    lda (zHL1)
; 6:AE10 ld   hl,tbl_text_ptr_b06_A9CB
    ldx #<(d_tbl_text_ptr_b06_A9CB)
    stx zL1
    ldx #>(d_tbl_text_ptr_b06_A9CB)
    stx zH1
; 6:AE13 call read_word_table_hl
    jsr z_read_word_table_hl_x
; 6:AE16 call draw_text_list_scrolled
    jsr z_draw_text_list_scrolled_x
; 6:AE19 jr   b06_L_ADF4
    bra z_b06_L_ADF4_x
z_b06_L_AE1B_x:
; 6:AE1B call ending_fade_in_color12
    jsr z_ending_fade_in_color12_x
; 6:AE1E ret  nz
    beq r49
    smb0 zXP
    rts
r49:
; 6:AE1F xor  a
    cla
; 6:AE20 ld   (g_countdown),a
    sta $230E
; 6:AE23 ld   (g_ending_substep),a
    sta $2B21
; 6:AE26 ret
    smb0 zXP
    rts
z_i6_AE2A_15587_x:
; 6:AE2A ld   a,(g_ending_secret_shown)
    lda $2BA6
; 6:AE2D and  a
; 6:AE2E call z,ending_hidden_message
    bne r50
    jsr z_ending_hidden_message_x
r50:
; 6:AE31 jp   ending_st_wait_countdown
    jmp z_ending_st_wait_countdown_x
z_b06_L_AEE3_x:
; 6:AEE3 ld   hl,g_ending_substep
    ldx #<($2B21)
    stx zL1
    ldx #>($2B21)
    stx zH1
; 6:AEE6 inc  (hl)
    lda (zHL1)
    inc a
    sta (zHL1)
; 6:AEE7 ret
    smb0 zXP
    rts
z_i6_AF92_15749_x:
; 6:AF92 call sprite_upload
    jsr q_sprite_upload
; 6:AF95 ret
    smb0 zXP
    rts
z_objA_init_32_x:
; 6:B1B6 ld   (ix+010h),053h
    ldy #$10
    lda #$53
    sta (zIX),y
; 6:B1BA jp   b06_L_B392
    bra z_b06_L_B392_x
z_objA_init_31_x:
; 6:B1BD xor  a
    cla
; 6:B1BE ld   (ix+006h),a
    ldy #$06
    sta (zIX),y
; 6:B1C1 ld   (ix+011h),008h
    ldy #$11
    lda #$08
    sta (zIX),y
; 6:B1C5 ld   (ix+010h),052h
    ldy #$10
    lda #$52
    sta (zIX),y
; 6:B1C9 ld   (ix+003h),0cch
    ldy #$03
    lda #$CC
    sta (zIX),y
; 6:B1CD ret
    rts
z_objA_init_33_x:
; 6:B38A ld   (ix+006h),000h
    ldy #$06
    cla
    sta (zIX),y
; 6:B38E ld   (ix+010h),054h
    ldy #$10
    lda #$54
    sta (zIX),y
z_b06_L_B392_x:
; 6:B392 call rnd
    jsr z_rnd_x
; 6:B395 add  a,(ix+003h)
    ldy #$03
    clc
    adc (zIX),y
; 6:B398 adc  a,(ix+005h)
    ldy #$05
    adc (zIX),y
; 6:B39B ld   (ix+060h),a
    ldy #$60
    sta (zIX),y
; 6:B39E ret
    rts
z_draw_text_list_scrolled:
; 0:4FBE ld   c,0ffh
    ldx #$FF
    stx zC0
; 0:4FC0 jr   L_4FC4
    bra z_L_4FC4
z_L_4FC4:
; 0:4FC4 ld   d,(hl)
    lda (zHL0)
    sta zD0
; 0:4FC5 inc  hl
    inc zL0
    bne m51
    inc zH0
m51:
; 0:4FC6 ld   e,(hl)
    lda (zHL0)
    sta zE0
; 0:4FC7 inc  hl
    inc zL0
    bne m52
    inc zH0
m52:
    jmp z_draw_text_run_scrolled
z_obj_b_init_slot:
; 1:6134 push ix
    ldx zIX+1
    phx
    ldx zIX
    phx
; 1:6136 pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 1:6137 ld   a,(g_spawn_kind)
    lda $2904
; 1:613A ld   (hl),a
    sta (zHL0)
; 1:613B xor  a
    cla
; 1:613C inc  l
    inc zL0
; 1:613D ld   (hl),a
    sta (zHL0)
; 1:613E inc  l
    inc zL0
; 1:613F ld   (hl),a
    sta (zHL0)
; 1:6140 inc  l
    inc zL0
; 1:6141 ld   (hl),0f8h
    sax
    lda #$F8
    sta (zHL0)
    sax
; 1:6143 ld   b,01fh
    ldx #$1F
    stx zB0
z_L_6145:
; 1:6145 inc  l
    inc zL0
; 1:6146 ld   (hl),a
    sta (zHL0)
; 1:6147 inc  l
    inc zL0
; 1:6148 ld   (hl),a
    sta (zHL0)
; 1:6149 inc  l
    inc zL0
; 1:614A ld   (hl),a
    sta (zHL0)
; 1:614B inc  l
    inc zL0
; 1:614C ld   (hl),a
    sta (zHL0)
; 1:614D djnz L_6145
    dec zB0
    bne z_L_6145
; 1:614F ret
    rts
z_ring_fill_tile_rect:
; 1:631A ex   af,af'
    sta zA2
; 1:631B call screen_to_ring_addr
    jsr z_screen_to_ring_addr
; 1:631E ld   a,b
    lda zB0
; 1:631F ex   af,af'
    ldx zA2
    sta zA2
    txa
z_L_6320:
; 1:6320 ex   af,af'
    ldx zA2
    sta zA2
    txa
; 1:6321 ld   b,a
    sta zB0
; 1:6322 ex   af,af'
    ldx zA2
    sta zA2
    txa
; 1:6323 push hl
    ldx zH0
    phx
    ldx zL0
    phx
z_L_6324:
; 1:6324 ld   (hl),a
    sta (zHL0)
; 1:6325 inc  hl
    inc zL0
    bne m53
    inc zH0
m53:
; 1:6326 djnz L_6324
    dec zB0
    bne z_L_6324
; 1:6328 pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 1:6329 ld   de,00020h
    ldx #<($0020)
    stx zE0
    stz zD0
; 1:632C add  hl,de
    clc
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
; 1:632D res  2,h
    rmb2 zH0
; 1:632F dec  c
    dec zC0
; 1:6330 jr   nz,L_6320
    bne z_L_6320
; 1:6332 ret
    rmb0 zXP
    rts
z_obj_set_colors:
; 1:6EF3 ld   a,(ix+000h)
    lda (zIX)
; 1:6EF6 call read_word_table_de
    jsr z_read_word_table_de
z_obj_write_sprite_colors:
; 1:6EF9 ld   b,(ix+020h)
    ldy #$20
    lda (zIX),y
    sta zB0
; 1:6EFC ld   a,b
    lda zB0
; 1:6EFD and  a
; 1:6EFE ret  z
    bne r54
    rts
r54:
; 1:6EFF push ix
    ldx zIX+1
    phx
    ldx zIX
    phx
; 1:6F01 pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 1:6F02 ld   a,l
    lda zL0
; 1:6F03 add  a,025h
    clc
    adc #$25
; 1:6F05 ld   l,a
    sta zL0
z_L_6F06:
; 1:6F06 ld   a,(de)
    lda (zDE0)
; 1:6F07 ld   (hl),a
    sta (zHL0)
; 1:6F08 inc  de
    inc zE0
    bne m55
    inc zD0
m55:
; 1:6F09 ld   a,l
    lda zL0
; 1:6F0A add  a,005h
    clc
    adc #$05
; 1:6F0C ld   l,a
    sta zL0
; 1:6F0D djnz L_6F06
    dec zB0
    bne z_L_6F06
; 1:6F0F ret
    rts
z_ending_st_wait_countdown_x:
; 6:ADB6 ld   hl,g_countdown
    ldx #<($230E)
    stx zL1
    ldx #>($230E)
    stx zH1
; 6:ADB9 dec  (hl)
    lda (zHL1)
    dec a
    sta (zHL1)
; 6:ADBA ret  nz
    beq r56
    smb0 zXP
    rts
r56:
; 6:ADBB jr   ending_next_step
    jmp z_ending_next_step_x
z_add_hl_a_x:
; 0:40A4 add  a,l
    clc
    adc zL1
; 0:40A5 ld   l,a
    sta zL1
; 0:40A6 ret  nc
    bcs r57
    rts
r57:
; 0:40A7 inc  h
    inc zH1
; 0:40A8 ret
    rts
z_add_de_a:
; 0:40A9 add  a,e
    clc
    adc zE0
; 0:40AA ld   e,a
    sta zE0
; 0:40AB ret  nc
    bcs r58
    rts
r58:
; 0:40AC inc  d
    inc zD0
; 0:40AD ret
    rts
z_state00_boot_seq:
; 0:427E djnz L_4290
    dec zB0
    bne z_L_4290
; 0:4280 call sprites_disable
; 0:4283 call boot_logo_reveal_step
    jsr z_boot_logo_reveal_step
; 0:4286 ld   a,(g_boot_logo_done)
    lda $2382
; 0:4289 or   a
; 0:428A ret  z
    bne r59
    rts
r59:
; 0:428B ld   a,068h
    lda #$68
; 0:428D jp   set_timer_next_substate
    bra z_set_timer_next_substate
z_L_4290:
; 0:4290 djnz L_429D
    dec zB0
    bne z_L_429D
; 0:4292 ld   hl,g_state_timer
    ldx #<($2304)
    stx zL0
    ldx #>($2304)
    stx zH0
; 0:4295 dec  (hl)
    lda (zHL0)
    dec a
    sta (zHL0)
; 0:4296 ret  nz
    beq r60
    rts
r60:
; 0:4297 call palette_fade_begin
    jsr q_palette_fade_begin
; 0:429A jp   next_substate
    bra z_next_substate
z_L_429D:
; 0:429D djnz L_42AC
    dec zB0
    bne z_L_42AC
; 0:429F call palette_fade_out_2_entries
    jsr z_palette_fade_out_2_entries
; 0:42A2 call palette_fade_out_2_entries
    jsr z_palette_fade_out_2_entries
; 0:42A5 call palette_fade_out_2_entries
    jsr z_palette_fade_out_2_entries
; 0:42A8 ret  nz
    beq r61
    rts
r61:
; 0:42A9 jp   next_substate
    bra z_next_substate
z_L_42AC:
; 0:42AC djnz L_42B7
    dec zB0
    bne z_L_42B7
; 0:42AE call title_screen_blank_setup
    jsr z_title_screen_blank_setup
; 0:42B1 call title_screen_build
    jsr z_title_screen_build
; 0:42B4 jp   next_state
    bra z_next_state
z_L_42B7:
; 0:42B7 call vdp_reset_vscroll
; 0:42BA call screen_clear_and_enable
    jsr z_screen_clear_and_enable
; 0:42BD call boot_logo_setup
    jsr z_boot_logo_setup
; 0:42C0 jp   next_substate
    bra z_next_substate
z_set_timer_next_substate:
; 0:4345 ld   (g_state_timer),a
    sta $2304
z_next_substate:
; 0:4348 ld   hl,g_substate
    ldx #<($2301)
    stx zL0
    ldx #>($2301)
    stx zH0
; 0:434B inc  (hl)
    lda (zHL0)
    inc a
    sta (zHL0)
; 0:434C ret
    rmb0 zXP
    rts
z_next_state:
; 0:4390 ld   a,020h
    lda #$20
; 0:4392 ld   (g_state_timer),a
    sta $2304
; 0:4395 ld   hl,g_state
    ldx #<($2300)
    stx zL0
    ldx #>($2300)
    stx zH0
; 0:4398 inc  (hl)
    lda (zHL0)
    inc a
    sta (zHL0)
    jmp z_L_4399
z_state01_title:
; 0:42C3 djnz L_42D5
    dec zB0
    bne z_L_42D5
; 0:42C5 ld   a,(g_frame_counter)
    lda $2303
; 0:42C8 and  007h
    and #$07
; 0:42CA ret  nz
    beq r62
    rts
r62:
; 0:42CB ld   hl,g_state_timer
    ldx #<($2304)
    stx zL0
    ldx #>($2304)
    stx zH0
; 0:42CE dec  (hl)
    lda (zHL0)
    dec a
    sta (zHL0)
; 0:42CF ret  nz
    beq r63
    rts
r63:
; 0:42D0 call palette_fade_begin
    jsr q_palette_fade_begin
; 0:42D3 jr   next_substate
    bra z_next_substate
z_L_42D5:
; 0:42D5 djnz L_42DE
    dec zB0
    bne z_L_42DE
; 0:42D7 call palette_fade_out_2_entries
    jsr z_palette_fade_out_2_entries
; 0:42DA ret  nz
    beq r64
    rts
r64:
; 0:42DB jp   next_state
    bra z_next_state
z_L_42DE:
; 0:42DE call palette_fade_in_2_entries
    jsr z_palette_fade_in_2_entries
; 0:42E1 ret  nz
    beq r65
    rts
r65:
; 0:42E2 ld   a,061h
    lda #$61
; 0:42E4 call sound_request
    jsr sound_request
; 0:42E7 ld   a,01ch
    lda #$1C
; 0:42E9 jr   set_timer_next_substate
    bra z_set_timer_next_substate
z_state02_demo:
; 0:42EB djnz L_4339
    dec zB0
    bne z_L_4339
; 0:42ED call demo_play_update
    jsr z_demo_play_update
; 0:42F0 ld   a,(g_play_active)
    lda $2363
; 0:42F3 or   a
; 0:42F4 jr   z,L_4323
    beq z_L_4323
; 0:42F6 ld   a,(g_fkey123_pressed)
    lda $2308
; 0:42F9 rra
    lsr a
; 0:42FA ld   b,00ah
    ldx #$0A
    stx zB0
; 0:42FC jp   c,set_state_from_b
    bcs z_set_state_from_b
; 0:42FF rra
    lsr a
; 0:4300 ld   b,00dh
    ldx #$0D
    stx zB0
; 0:4302 jp   c,set_state_from_b
    bcs z_set_state_from_b
; 0:4305 rra
    lsr a
; 0:4306 ld   b,011h
    ldx #$11
    stx zB0
; 0:4308 jp   c,set_state_from_b
    bcs z_set_state_from_b
; 0:430B ld   hl,g_restart_flag
    ldx #<($2585)
    stx zL0
    ldx #>($2585)
    stx zH0
; 0:430E bit  7,(hl)
    lda (zHL0)
    and #$80
; 0:4310 call nz,area_change
    beq r66
    jsr z_area_change
r66:
; 0:4313 ld   a,(g_row7_pressed)
    lda $2324
; 0:4316 ld   b,00eh
    ldx #$0E
    stx zB0
; 0:4318 rrca
    lsr a
    bcc m67
    ora #$80
m67:
; 0:4319 jp   c,set_state_from_b
    bcs z_set_state_from_b
; 0:431C ld   b,00fh
    ldx #$0F
    stx zB0
; 0:431E rrca
    lsr a
; 0:431F ret  nc
    bcs r69
    rts
r69:
; 0:4320 jp   set_state_from_b
    bra z_set_state_from_b
z_L_4323:
; 0:4323 ld   a,074h
    lda #$74
; 0:4325 ld   (g_snd_fade_next_id),a
    sta $22F4
; 0:4328 ld   hl,g_flags
    ldx #<($2302)
    stx zL0
    ldx #>($2302)
    stx zH0
; 0:432B res  0,(hl)
    lda (zHL0)
    and #$FE
    sta (zHL0)
    jmp z_L_432D
z_L_4339:
; 0:4339 call screen_clear_and_enable
    jsr z_screen_clear_and_enable
; 0:433C xor  a
    cla
; 0:433D ld   (g_demo_end_wait),a
    sta $233B
; 0:4340 call demo_start
    jsr z_demo_start
; 0:4343 ld   a,020h
    lda #$20
    jmp z_set_timer_next_substate
z_set_state_from_b:
; 0:43ED ld   a,b
    lda zB0
; 0:43EE jp   set_state
    jmp z_set_state
z_state03_play_start:
; 0:434D djnz L_4360
    dec zB0
    bne z_L_4360
; 0:434F ld   hl,g_state_timer
    ldx #<($2304)
    stx zL0
    ldx #>($2304)
    stx zH0
; 0:4352 dec  (hl)
    lda (zHL0)
    dec a
    sta (zHL0)
; 0:4353 jr   z,next_substate
    bne *+5
    jmp z_next_substate
; 0:4355 bit  1,(hl)
    lda (zHL0)
    and #$02
; 0:4357 ld   hl,txt_play_start
    php
    ldx #<(d_txt_play_start)
    stx zL0
    ldx #>(d_txt_play_start)
    stx zH0
    plp
; 0:435A jp   z,draw_text_list
    beq z_draw_text_list
; 0:435D jp   erase_text_list
    bra z_erase_text_list
z_L_4360:
; 0:4360 djnz L_4371
    dec zB0
    bne z_L_4371
; 0:4362 call play_screen_init
    jsr z_play_screen_init
; 0:4365 call vdp_wait_command_end
; 0:4368 call init_new_game_vars
    jsr z_init_new_game_vars
; 0:436B call apply_companion_menu_choices
; 0:436E jp   next_state
    jmp z_next_state
z_L_4371:
; 0:4371 ld   a,074h
    lda #$74
; 0:4373 call sound_request_filtered
    jsr sound_request_filtered
; 0:4376 call vdp_wait_command_end
; 0:4379 ld   a,064h
    lda #$64
; 0:437B call sound_request
    jsr sound_request
; 0:437E ld   a,014h
    lda #$14
; 0:4380 jp   set_timer_next_substate
    jmp z_set_timer_next_substate
z_draw_text_list:
; 0:4F87 ld   c,0ffh
    ldx #$FF
    stx zC0
; 0:4F89 jr   L_4F8D
    bra z_L_4F8D
z_erase_text_list:
; 0:4F8B ld   c,000h
    stz zC0
z_L_4F8D:
; 0:4F8D ld   d,(hl)
    lda (zHL0)
    sta zD0
; 0:4F8E inc  hl
    inc zL0
    bne m70
    inc zH0
m70:
; 0:4F8F ld   e,(hl)
    lda (zHL0)
    sta zE0
; 0:4F90 inc  hl
    inc zL0
    bne m71
    inc zH0
m71:
z_L_4F91:
; 0:4F91 ld   a,(hl)
    lda (zHL0)
; 0:4F92 inc  hl
    inc zL0
    bne m72
    inc zH0
m72:
; 0:4F93 ld   b,a
    sta zB0
; 0:4F94 inc  b
    inc zB0
; 0:4F95 ret  z
    bne r73
    rts
r73:
; 0:4F96 inc  b
    inc zB0
; 0:4F97 jr   z,draw_text_list
    beq z_draw_text_list
; 0:4F99 and  c
    and zC0
; 0:4F9A call draw_char
    jsr z_draw_char
; 0:4F9D ld   a,d
    lda zD0
; 0:4F9E add  a,008h
    clc
    adc #$08
; 0:4FA0 ld   d,a
    sta zD0
; 0:4FA1 jr   L_4F91
    bra z_L_4F91
z_state04_stage_setup:
; 0:4383 djnz L_439E
    dec zB0
    bne z_L_439E
; 0:4385 call play_area_setup
    jsr q_play_area_setup
; 0:4388 ld   hl,g_play_active
    ldx #<($2363)
    stx zL0
    ldx #>($2363)
    stx zH0
; 0:438B ld   (hl),001h
    lda #$01
    sta (zHL0)
; 0:438D call sprites_enable
    jmp z_next_state
z_L_439E:
; 0:439E call vdp_apply_vscroll
; 0:43A1 ld   hl,g_rest_bcd
    ldx #<($2360)
    stx zL0
    ldx #>($2360)
    stx zH0
; 0:43A4 ld   a,(hl)
    lda (zHL0)
; 0:43A5 or   a
; 0:43A6 jr   z,L_43AC
    beq z_L_43AC
; 0:43A8 add  a,099h
    sed
    clc
    adc #$99
    cld
; 0:43AA daa
; 0:43AB ld   (hl),a
    sta (zHL0)
z_L_43AC:
; 0:43AC call screen_disable
    jsr q_screen_disable
; 0:43AF call sprites_disable
; 0:43B2 jp   next_substate
    jmp z_next_substate
z_state05_play:
; 0:43B5 ld   hl,g_restart_flag
    ldx #<($2585)
    stx zL0
    ldx #>($2585)
    stx zH0
; 0:43B8 bit  7,(hl)
    lda (zHL0)
    and #$80
; 0:43BA call nz,area_change
    beq r74
    jsr z_area_change
r74:
; 0:43BD call play_update
    jsr q_play_update
; 0:43C0 ld   a,(g_play_active)
    lda $2363
; 0:43C3 or   a
; 0:43C4 jp   z,next_state
    bne *+5
    jmp z_next_state
; 0:43C7 ld   a,(g_player_state)
    lda $2600
; 0:43CA cp   002h
    cmp #$02
; 0:43CC ret  z
    bne r75
    rts
r75:
; 0:43CD ld   a,(g_fkey123_pressed)
    lda $2308
; 0:43D0 rra
    bcs n76a
    sec
    bra n76b
n76a: clc
n76b:
    ror a
; 0:43D1 ld   b,00ah
    ldx #$0A
    stx zB0
; 0:43D3 jr   c,set_state_from_b
    bcc *+5
    jmp z_set_state_from_b
; 0:43D5 rra
    lsr a
; 0:43D6 ld   b,00dh
    ldx #$0D
    stx zB0
; 0:43D8 jr   c,set_state_from_b
    bcc *+5
    jmp z_set_state_from_b
; 0:43DA rra
    lsr a
; 0:43DB ld   b,011h
    ldx #$11
    stx zB0
; 0:43DD jr   c,set_state_from_b
    bcc *+5
    jmp z_set_state_from_b
; 0:43DF ld   a,(g_row7_pressed)
    lda $2324
; 0:43E2 ld   b,00eh
    ldx #$0E
    stx zB0
; 0:43E4 rrca
    lsr a
    bcc m77
    ora #$80
m77:
; 0:43E5 jr   c,set_state_from_b
    bcc *+5
    jmp z_set_state_from_b
; 0:43E7 ld   b,00fh
    ldx #$0F
    stx zB0
; 0:43E9 rrca
    lsr a
; 0:43EA jr   c,set_state_from_b
    bcc *+5
    jmp z_set_state_from_b
; 0:43EC ret
    rts
z_state06_rest_check:
; 0:4411 ld   hl,00000h
    stz zL0
    stz zH0
; 0:4414 ld   (g_unused_c170),hl
    ldx zL0
    stx $2370
    ldx zH0
    stx $2370+1
; 0:4417 ld   hl,g_rest_bcd
    ldx #<($2360)
    stx zL0
    ldx #>($2360)
    stx zH0
; 0:441A ld   a,(g_cheat_inf_rest)
    lda $25E0
; 0:441D or   a
; 0:441E ld   a,(hl)
    php
    lda (zHL0)
    plp
; 0:441F jr   z,L_4427
    beq z_L_4427
; 0:4421 add  a,001h
    sed
    clc
    adc #$01
    cld
; 0:4423 daa
; 0:4424 jr   z,L_4427
    beq z_L_4427
; 0:4426 ld   (hl),a
    sta (zHL0)
z_L_4427:
; 0:4427 or   a
    ora #$00
; 0:4428 jr   nz,L_442C
    bne z_L_442C
; 0:442A jr   L_4431
    bra z_L_4431
z_L_442C:
; 0:442C ld   a,004h
    lda #$04
; 0:442E jp   set_state
    jmp z_set_state
z_L_4431:
; 0:4431 ld   a,06dh
    lda #$6D
; 0:4433 call sound_request_filtered
    jsr sound_request_filtered
; 0:4436 jp   next_state
    jmp z_next_state
z_state07_game_over:
; 0:4439 djnz L_4480
    dec zB0
    bne z_L_4480
; 0:443B ld   a,(g_row7_pressed)
    lda $2324
; 0:443E and  002h
    and #$02
; 0:4440 jr   nz,L_4451
    bne z_L_4451
; 0:4442 ld   a,(g_snd_ch0_id)
    lda $2212
; 0:4445 or   a
; 0:4446 ret  nz
    beq r79
    rts
r79:
    jmp z_return_to_boot_seq
z_L_4451:
; 0:4451 ld   a,003h
    lda #$03
; 0:4453 ld   (g_rest_bcd),a
    sta $2360
; 0:4456 xor  a
    cla
; 0:4457 ld   h,a
    sta zH0
; 0:4458 ld   l,a
    sta zL0
; 0:4459 ld   (g_extend_counter),hl
    ldx zL0
    stx $235B
    ldx zH0
    stx $235B+1
; 0:445C ld   (g_score),hl
    ldx zL0
    stx $2358
    ldx zH0
    stx $2358+1
; 0:445F ld   (g_score_hi),a
    sta $235A
; 0:4462 ld   hl,02020h
    ldx #<($2020)
    stx zL0
    ldx #>($2020)
    stx zH0
; 0:4465 ld   bc,0a080h
    ldx #<($A080)
    stx zC0
    ldx #>($A080)
    stx zB0
; 0:4468 ld   d,000h
    stz zD0
; 0:446A ld   a,0ffh
    lda #$FF
; 0:446C call vdp_fill_rect
    jsr q_vdp_fill_rect
; 0:446F ld   hl,0c0a0h
    ldx #<($C0A0)
    stx zL0
    ldx #>($C0A0)
    stx zH0
; 0:4472 ld   de,07060h
    ldx #<($7060)
    stx zE0
    ldx #>($7060)
    stx zD0
; 0:4475 ld   a,048h
    lda #$48
; 0:4477 ld   bc,02010h
    ldx #<($2010)
    stx zC0
    ldx #>($2010)
    stx zB0
; 0:447A call vdp_copy_logical_wrap_dy
    jsr q_vdp_copy_logical_wrap_dy
; 0:447D jp   next_substate
    jmp z_next_substate
z_L_4480:
; 0:4480 djnz L_448C
    dec zB0
    bne z_L_448C
; 0:4482 ld   a,(g_snd_ch0_id)
    lda $2212
; 0:4485 or   a
; 0:4486 ret  nz
    beq r80
    rts
r80:
; 0:4487 call equip_reset_on_continue
    jsr z_equip_reset_on_continue
; 0:448A jr   L_442C
    jmp z_L_442C
z_L_448C:
; 0:448C call screen_clear_and_enable
    jsr z_screen_clear_and_enable
; 0:448F ld   hl,txt_game_over
    ldx #<(d_txt_game_over)
    stx zL0
    ldx #>(d_txt_game_over)
    stx zH0
; 0:4492 call draw_text_list_scrolled
    jsr z_draw_text_list_scrolled
; 0:4495 call draw_continue_prompt
    jsr z_draw_continue_prompt
; 0:4498 call nop_game_over_hook
; 0:449B ld   a,078h
    lda #$78
; 0:449D jp   set_timer_next_substate
    jmp z_set_timer_next_substate
z_state08_rest_inc:
; 0:44A0 ld   hl,g_rest_bcd
    ldx #<($2360)
    stx zL0
    ldx #>($2360)
    stx zH0
; 0:44A3 ld   a,(hl)
    lda (zHL0)
; 0:44A4 add  a,001h
    sed
    clc
    adc #$01
    cld
; 0:44A6 daa
; 0:44A7 ld   (hl),a
    sta (zHL0)
; 0:44A8 ld   a,004h
    lda #$04
; 0:44AA jp   set_state
    jmp z_set_state
z_state10_pause:
; 0:44AD ld   a,(g_play_block_flag)
    lda $2385
; 0:44B0 or   a
; 0:44B1 ld   a,005h
    php
    lda #$05
    plp
; 0:44B3 jp   nz,set_state
    beq *+5
    jmp z_set_state
; 0:44B6 ld   a,b
    lda zB0
; 0:44B7 dec  a
    dec a
; 0:44B8 jp   z,L_4552
    bne *+5
    jmp z_L_4552
; 0:44BB dec  a
    dec a
; 0:44BC jp   z,L_4579
    bne *+5
    jmp z_L_4579
; 0:44BF jp   p,L_459F
    bmi *+5
    jmp z_L_459F
; 0:44C2 call sprites_disable
; 0:44C5 ld   hl,03820h
    ldx #<($3820)
    stx zL0
    ldx #>($3820)
    stx zH0
; 0:44C8 ld   a,0cch
    lda #$CC
; 0:44CA ld bc,09088h
    ldx #<($9088)
    stx zC0
    ldx #>($9088)
    stx zB0
; 0:44CD call popup_window_open
    jsr z_popup_window_open
; 0:44D0 ld   hl,03a22h
    ldx #<($3A22)
    stx zL0
    ldx #>($3A22)
    stx zH0
; 0:44D3 ld   a,(g_vscroll_px)
    lda $2485
; 0:44D6 add  a,l
    clc
    adc zL0
; 0:44D7 ld   l,a
    sta zL0
; 0:44D8 ld   a,0ffh
    lda #$FF
; 0:44DA ld   d,000h
    stz zD0
; 0:44DC ld bc,08c84h
    ldx #<($8C84)
    stx zC0
    ldx #>($8C84)
    stx zB0
; 0:44DF call vdp_fill_rect_wrap_dy
    jsr q_vdp_fill_rect_wrap_dy
; 0:44E2 ld   hl,txt_pause_screen
    ldx #<(d_txt_pause_screen)
    stx zL0
    ldx #>(d_txt_pause_screen)
    stx zH0
; 0:44E5 call draw_text_list_scrolled
    jsr z_draw_text_list_scrolled
; 0:44E8 ld   hl,(g_score)
    ldx $2358
    stx zL0
    ldx $2358+1
    stx zH0
; 0:44EB ld   a,(g_score_hi)
    lda $235A
; 0:44EE ld   b,a
    sta zB0
; 0:44EF call bin24_to_bcd
    jsr z_bin24_to_bcd
; 0:44F2 ld   hl,g_newgame_clear_start
    ldx #<($2355)
    stx zL0
    ldx #>($2355)
    stx zH0
; 0:44F5 ld   (hl),e
    lda zE0
    sta (zHL0)
; 0:44F6 inc  hl
    inc zL0
    bne m81
    inc zH0
m81:
; 0:44F7 ld   (hl),d
    lda zD0
    sta (zHL0)
; 0:44F8 inc  hl
    inc zL0
    bne m82
    inc zH0
m82:
; 0:44F9 ld   (hl),c
    lda zC0
    sta (zHL0)
; 0:44FA ld   de,08050h
    ldx #<($8050)
    stx zE0
    ldx #>($8050)
    stx zD0
; 0:44FD ld   b,003h
    ldx #$03
    stx zB0
; 0:44FF call draw_bcd_digits
    jsr z_draw_bcd_digits
; 0:4502 ld   hl,g_rest_bcd
    ldx #<($2360)
    stx zL0
    ldx #>($2360)
    stx zH0
; 0:4505 ld   de,09044h
    ldx #<($9044)
    stx zE0
    ldx #>($9044)
    stx zD0
; 0:4508 ld   b,001h
    ldx #$01
    stx zB0
; 0:450A call draw_bcd_digits
    jsr z_draw_bcd_digits
; 0:450D ld   a,(g_stage)
    lda $2581
; 0:4510 dec  a
    dec a
; 0:4511 ld   hl,tbl_pause_icon_by_stage
    ldx #<(d_tbl_pause_icon_by_stage)
    stx zL0
    ldx #>(d_tbl_pause_icon_by_stage)
    stx zH0
; 0:4514 call read_word_at_hl_plus_a
    jsr z_read_word_at_hl_plus_a
; 0:4517 ld   hl,09034h
    ldx #<($9034)
    stx zL0
    ldx #>($9034)
    stx zH0
; 0:451A call draw_tile16_icon_on_screen
    jsr z_L_8186
; 0:451D call next_substate
    jsr z_next_substate
; 0:4520 ld   a,070h
    lda #$70
; 0:4522 jp   sound_request_filtered
    jmp sound_request_filtered
z_L_4552:
; 0:4552 call pause_menu
    jsr q_pause_menu
; 0:4552 or a
    ora #$00
; 0:4552 ret z
    bne r83
    rts
r83:
; 0:4552 dec a
    dec a
; 0:4552 jp z,next_substate
    bne *+5
    jmp z_next_substate
; 0:4563 ld   hl,03820h
    ldx #<($3820)
    stx zL0
    ldx #>($3820)
    stx zH0
; 0:4566 ld   bc,09040h
; 0:4569 call popup_window_close
    jsr z_popup_window_close
; 0:456C call reload_area_tile_graphics
; 0:456F xor  a
    cla
; 0:4570 ld   (g_password_step),a
    sta $2337
; 0:4573 ld   hl,g_substate
    ldx #<($2301)
    stx zL0
    ldx #>($2301)
    stx zH0
; 0:4576 ld   (hl),003h
    lda #$03
    sta (zHL0)
; 0:4578 ret
    rts
z_L_4579:
; 0:4579 ld   a,(g_snd_save_lock)
    lda $22F2
; 0:457C or   a
; 0:457D ld   a,001h
    php
    lda #$01
    plp
; 0:457F jp   z,L_4588
    beq z_L_4588
; 0:4582 ld   a,04ch
    lda #$4C
; 0:4584 call sound_request_filtered
    jsr sound_request_filtered
; 0:4587 xor  a
    cla
z_L_4588:
; 0:4588 ld   (g_snd_resume_req),a
    sta $22F1
; 0:458B ld   hl,03820h
    ldx #<($3820)
    stx zL0
    ldx #>($3820)
    stx zH0
; 0:458E ld   bc,09040h
; 0:4591 call popup_window_close
    jsr z_popup_window_close
; 0:4594 call sprites_enable
; 0:4597 call reload_area_tile_graphics
; 0:459A ld   b,005h
    ldx #$05
    stx zB0
; 0:459C jp   set_state_from_b
    jmp z_set_state_from_b
z_L_459F:
; 0:459F ld   a,006h
    lda #$06
; 0:45A1 ld   (g_bank_A000),a
    sta $230C
; 0:45A4 call set_bank_A000
; 0:45A7 call password_screen
    jsr z_password_screen
; 0:45AA ld   a,003h
    lda #$03
; 0:45AC ld   (g_bank_A000),a
    sta $230C
; 0:45AF call set_bank_A000
; 0:45B2 ld   a,(g_password_step)
    lda $2337
; 0:45B5 cp   005h
    cmp #$05
; 0:45B7 ret  nz
    beq r84
    rts
r84:
; 0:45B8 ld   a,(g_next_state)
    lda $25DA
; 0:45BB ld   b,a
    sta zB0
; 0:45BC cp   005h
    cmp #$05
; 0:45BE call z,consume_snd_save_lock
    bne r85
    jsr z_consume_snd_save_lock
r85:
; 0:45C1 ld   a,b
    lda zB0
; 0:45C2 or   a
; 0:45C3 jr   nz,L_45D3
    bne z_L_45D3
; 0:45C5 ld   a,(g_snd_save_lock)
    lda $22F2
; 0:45C8 or   a
; 0:45C9 ld   a,001h
    php
    lda #$01
    plp
; 0:45CB jp   z,L_45D4
    beq z_L_45D4
; 0:45CE ld   a,04ch
    lda #$4C
; 0:45D0 call sound_request_filtered
    jsr sound_request_filtered
z_L_45D3:
; 0:45D3 xor  a
    cla
z_L_45D4:
; 0:45D4 ld   (g_snd_resume_req),a
    sta $22F1
; 0:45D7 call sprites_enable
; 0:45DA ld   a,(g_next_state)
    lda $25DA
; 0:45DD or   a
; 0:45DE ld   b,005h
    php
    ldx #$05
    stx zB0
    plp
; 0:45E0 jp   z,set_state_from_b
    bne *+5
    jmp z_set_state_from_b
; 0:45E3 ld   hl,(g_next_state)
    ldx $25DA
    stx zL0
    ldx $25DA+1
    stx zH0
; 0:45E6 ld   (g_state),hl
    ldx zL0
    stx $2300
    ldx zH0
    stx $2300+1
; 0:45E9 ld   hl,00000h
    stz zL0
    stz zH0
; 0:45EC ld   (g_next_state),hl
    ldx zL0
    stx $25DA
    ldx zH0
    stx $25DA+1
; 0:45EF ret
    rts
z_consume_snd_save_lock:
; 0:45F0 ld   c,000h
    stz zC0
; 0:45F2 ld   hl,g_snd_save_lock
    ldx #<($22F2)
    stx zL0
    ldx #>($22F2)
    stx zH0
; 0:45F5 ld   a,(hl)
    lda (zHL0)
; 0:45F6 ld   (hl),c
    sax
    lda zC0
    sta (zHL0)
    sax
; 0:45F7 or   a
    ora #$00
; 0:45F8 ret  z
    bne r86
    rts
r86:
; 0:45F9 ld   b,000h
    stz zB0
; 0:45FB ret
    rts
z_state12_ending:
; 0:4603 djnz L_4621
    dec zB0
    bne z_L_4621
; 0:4605 ld   hl,g_tick_count
    ldx #<($2330)
    stx zL0
    ldx #>($2330)
    stx zH0
; 0:4608 ld   a,(hl)
    lda (zHL0)
; 0:4609 cp   001h
    cmp #$01
; 0:460B ret  z
    bne r87
    rmb0 zXP
    rts
r87:
; 0:460C ld   (hl),000h
    cla
    sta (zHL0)
; 0:460E ld   a,006h
    lda #$06
; 0:4610 ld   (g_bank_A000),a
    sta $230C
; 0:4613 call set_bank_A000
; 0:4616 call ending_update
    jsr z_ending_update
    bbs0 zXP,z_i0_4619_702_x
; 0:4619 ld   a,003h
    lda #$03
; 0:461B ld   (g_bank_A000),a
    sta $230C
; 0:461E jp   set_bank_A000
    rmb0 zXP
    rts
z_L_4621:
; 0:4621 call load_font_tiles
; 0:4624 call load_font_tiles_extra
; 0:4627 call load_common_tiles
; 0:462A ld hl,g_ending_step
    ldx #<($2B20)
    stx zL0
    ldx #>($2B20)
    stx zH0
; 0:462A ld bc,0008fh
    ldx #<($008F)
    stx zC0
    stz zB0
; 0:462A call mem_clear_bc_plus_1
    jsr z_mem_clear_bc_plus_1
; 0:462A ld hl,g_ending_obj0
    ldx #<($3900)
    stx zL0
    ldx #>($3900)
    stx zH0
; 0:462A ld bc,000ffh
    ldx #<($00FF)
    stx zC0
    stz zB0
; 0:462A call mem_clear_bc_plus_1
    jsr z_mem_clear_bc_plus_1
; 0:4633 ld   a,020h
    lda #$20
; 0:4635 ld   (g_enemyA_sat_count),a
    sta $25A8
; 0:4638 xor  a
    cla
; 0:4639 ld   (g_enemy_shot_sat_count),a
    sta $25A9
; 0:463C ld   (g_scroll_delta),a
    sta $2488
; 0:463F ld   a,046h
    lda #$46
; 0:4641 call sound_request_filtered
    jsr sound_request_filtered
; 0:4644 jp   next_substate
    jmp z_next_substate
z_i0_4619_702_x:
; 0:4619 ld   a,003h
    lda #$03
; 0:461B ld   (g_bank_A000),a
    sta $230C
; 0:461E jp   set_bank_A000
    smb0 zXP
    rts
z_state13_key_F2:
; 0:4647 ld   a,009h
    lda #$09
; 0:4649 ld   (g_bank_A000),a
    sta $230C
; 0:464C call map_banks_1_2_C10C
; 0:464F call powerup_menu_update
    jsr z_powerup_menu_update
; 0:4652 ld   a,003h
    lda #$03
; 0:4654 ld   (g_bank_A000),a
    sta $230C
; 0:4657 jp   map_banks_1_2_C10C
    rts
z_state17_key_F3:
; 0:465A ld   a,006h
    lda #$06
; 0:465C ld   (g_bank_A000),a
    sta $230C
; 0:465F call map_banks_1_2_C10C
; 0:4662 call item_info_screen_update
    jsr z_item_info_screen_update
; 0:4665 ld   a,003h
    lda #$03
; 0:4667 ld   (g_bank_A000),a
    sta $230C
; 0:466A jp   map_banks_1_2_C10C
    rts
z_state18_message:
; 0:466D ld   a,006h
    lda #$06
; 0:466F ld   (g_bank_A000),a
    sta $230C
; 0:4672 call map_banks_1_2_C10C
; 0:4675 call message_screen_update
    jsr z_message_screen_update
; 0:4678 ld   a,003h
    lda #$03
; 0:467A ld   (g_bank_A000),a
    sta $230C
; 0:467D jp   map_banks_1_2_C10C
    rts
z_state_post:
; 0:4680 ld   a,007h
    lda #$07
; 0:4682 call SNSMAT
    jsr q_SNSMAT
; 0:4685 bit  7,a
    bit #$80
; 0:4687 call z,mute_attract_sound
    bne r88
    jsr z_mute_attract_sound
r88:
; 0:468A call read_joy_and_keys
    jsr q_read_joy_and_keys
; 0:468D ld   hl,g_attract_input_held
    ldx #<($2351)
    stx zL0
    ldx #>($2351)
    stx zH0
; 0:4690 call update_edge_held
    jsr z_update_edge_held
; 0:4693 or   a
    ora #$00
; 0:4694 ret  z
    bne r89
    rts
r89:
; 0:4695 ld   hl,g_state_timer
    ldx #<($2304)
    stx zL0
    ldx #>($2304)
    stx zH0
; 0:4698 ld   (hl),00ah
    sax
    lda #$0A
    sta (zHL0)
    sax
; 0:469A ld   hl,g_state
    ldx #<($2300)
    stx zL0
    ldx #>($2300)
    stx zH0
; 0:469D ld   b,(hl)
    sax
    lda (zHL0)
    sta zB0
    sax
; 0:469E djnz L_46B9
    dec zB0
    bne z_L_46B9
; 0:46A0 and  030h
    and #$30
; 0:46A2 ret  z
    bne r90
    rts
r90:
; 0:46A3 ld   a,040h
    lda #$40
; 0:46A5 ld   (g_flags),a
    sta $2302
; 0:46A8 push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 0:46A9 call palette_apply_title
    jsr z_palette_apply_title
; 0:46AC pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 0:46B3 ld   (hl),003h
    lda #$03
    sta (zHL0)
; 0:46B5 inc  hl
    inc zL0
    bne m91
    inc zH0
m91:
; 0:46B6 ld   (hl),000h
    cla
    sta (zHL0)
; 0:46B8 ret
    rts
z_L_46B9:
; 0:46B9 push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 0:46BA ld   hl,g_flags
    ldx #<($2302)
    stx zL0
    ldx #>($2302)
    stx zH0
; 0:46BD bit  0,(hl)
    lda (zHL0)
    and #$01
; 0:46BF jr   z,L_46C6
    beq z_L_46C6
; 0:46C1 ld   a,074h
    lda #$74
; 0:46C3 ld   (g_snd_fade_next_id),a
    sta $22F4
z_L_46C6:
; 0:46C6 res  0,(hl)
    lda (zHL0)
    and #$FE
    sta (zHL0)
; 0:46C8 pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 0:46C9 ld   (hl),001h
    lda #$01
    sta (zHL0)
; 0:46CB inc  hl
    inc zL0
    bne m92
    inc zH0
m92:
; 0:46CC ld   (hl),001h
    lda #$01
    sta (zHL0)
; 0:46CE ld   hl,g_flags
    ldx #<($2302)
    stx zL0
    ldx #>($2302)
    stx zH0
; 0:46D1 bit  0,(hl)
    lda (zHL0)
    and #$01
; 0:46D3 ld   a,074h
    php
    lda #$74
    plp
; 0:46D5 call nz,sound_request_filtered
    beq r93
    jsr sound_request_filtered
r93:
; 0:46D8 jp   L_5A3B
    bra z_L_5A3B
z_L_5A3B:
; 0:5A3B call screen_disable
    jsr q_screen_disable
; 0:5A3E call title_screen_blank_setup
    jsr z_title_screen_blank_setup
; 0:5A41 call title_screen_build
    jsr z_title_screen_build
; 0:5A44 call vdp_wait_command_end
; 0:5A47 call palette_apply_title
    jsr z_palette_apply_title
; 0:5A4A jp   screen_enable
    jmp q_screen_enable
z_mute_attract_sound:
; 0:46DB ld   a,001h
    lda #$01
; 0:46DD ld   (g_snd_filter_flags),a
    sta $233A
; 0:46E0 ld   a,(g_snd_ch0_id)
    lda $2212
; 0:46E3 cp   061h
    cmp #$61
; 0:46E5 ret  z
    bne r94
    rts
r94:
; 0:46E6 xor  a
    cla
; 0:46E7 ld   (g_snd_ch0_id),a
    sta $2212
; 0:46EA ld   (g_snd_ch1_id),a
    sta $2232
; 0:46ED ld   (g_snd_ch2_id),a
    sta $2252
; 0:46F0 ld   (g_snd_saved0_id),a
    sta $2292
; 0:46F3 ld   (g_snd_saved1_id),a
    sta $22B2
; 0:46F6 ld   (g_snd_saved2_id),a
    sta $22D2
; 0:46F9 ret
    rts
z_draw_continue_prompt:
; 0:471B ld   hl,txt_continue_prompt
    ldx #<(d_txt_continue_prompt)
    stx zL0
    ldx #>(d_txt_continue_prompt)
    stx zH0
; 0:471E jp   draw_text_list_scrolled
    jmp z_draw_text_list_scrolled
z_init_new_game_vars:
; 0:47B6 call ram_clear
    jsr q_ram_clear
; 0:47C3 ld   hl,tbl_new_game_rest
    ldx #<(d_tbl_new_game_rest)
    stx zL0
    ldx #>(d_tbl_new_game_rest)
    stx zH0
; 0:47C6 ld   de,g_rest_bcd
    ldx #<($2360)
    stx zE0
    ldx #>($2360)
    stx zD0
; 0:47C9 ld   bc,00003h
    ldx #<($0003)
    stx zC0
    stz zB0
; 0:47CC ldir
    jsr n_ldir0
; 0:47CE xor  a
    cla
; 0:47CF ld   (g_weapon),a
    sta $2640
; 0:47D2 ld   (g_powerup_currency),a
    sta $2645
; 0:47D5 ld   a,007h
    lda #$07
; 0:47D7 ld   (g_unused_c843),a
    sta $2643
; 0:47DA ld   a,010h
    lda #$10
; 0:47DC ld   (g_shot_lifetime),a
    sta $2642
; 0:47DF ld   hl,0ffb4h
    ldx #<($FFB4)
    stx zL0
    ldx #>($FFB4)
    stx zH0
; 0:47E2 ld   (g_autospawn_delay),hl
    ldx zL0
    stx $3D3B
    ldx zH0
    stx $3D3B+1
; 0:47E5 ld   a,001h
    lda #$01
; 0:47E7 ld   (g_shot_max),a
    sta $264A
; 0:47EA ld   (g_area),a
    sta $2580
; 0:47ED ld   (g_restart_area),a
    sta $2586
; 0:47F0 call area_info_lookup
    jsr z_area_info_lookup
; 0:47F3 call area_info_store
    jsr z_area_info_store
; 0:47F6 ld   a,080h
    lda #$80
; 0:47F8 ld   (g_restart_x),a
    sta $258A
; 0:47FB ld   (g_restart_y),a
    sta $2589
; 0:47FE ld   (g_safe_x),a
    sta $259F
; 0:4801 ld   (g_safe_y),a
    sta $25A0
; 0:4804 xor  a
    cla
; 0:4805 ld   (g_safe_fine),a
    sta $25A3
; 0:4808 ld   hl,0001fh
    ldx #<($001F)
    stx zL0
    stz zH0
; 0:480B ld   (g_restart_pos),hl
    ldx zL0
    stx $2587
    ldx zH0
    stx $2587+1
; 0:480E ld   (g_safe_pos),hl
    ldx zL0
    stx $25A1
    ldx zH0
    stx $25A1+1
; 0:4811 ret
    rts
z_add_score:
; 0:4815 push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 0:4816 ld   de,(g_extend_counter)
    ldx $235B
    stx zE0
    ldx $235B+1
    stx zD0
; 0:481A add  hl,de
    clc
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
; 0:481B ld   (g_extend_counter),hl
    ldx zL0
    stx $235B
    ldx zH0
    stx $235B+1
; 0:481E ld   de,003e8h
    ldx #<($03E8)
    stx zE0
    ldx #>($03E8)
    stx zD0
; 0:4821 or   a
; 0:4822 sbc  hl,de
    sec
    sax
    lda zL0
    sbc zE0
    sta zL0
    lda zH0
    sbc zD0
    sta zH0
    sax
; 0:4824 jr   c,L_483B
    bcc z_L_483B
; 0:4826 ld   (g_extend_counter),hl
    ldx zL0
    stx $235B
    ldx zH0
    stx $235B+1
; 0:4829 ld   a,(g_rest_bcd)
    lda $2360
; 0:482C add  a,001h
    sed
    clc
    adc #$01
    cld
; 0:482E daa
; 0:482F jr   nz,L_4833
    bne z_L_4833
; 0:4831 ld   a,099h
    lda #$99
z_L_4833:
; 0:4833 ld   (g_rest_bcd),a
    sta $2360
; 0:4836 ld   a,036h
    lda #$36
; 0:4838 call sound_request_filtered
    jsr sound_request_filtered
z_L_483B:
; 0:483B pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 0:483C or   a
; 0:483D ld   de,(g_score)
    ldx $2358
    stx zE0
    ldx $2358+1
    stx zD0
; 0:4841 adc  hl,de
    clc
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
; 0:4843 ld   (g_score),hl
    ldx zL0
    stx $2358
    ldx zH0
    stx $2358+1
; 0:4846 ret  nc
    bcs r95
    rts
r95:
; 0:4847 ld   a,(g_score_hi)
    lda $235A
; 0:484A inc  a
    inc a
; 0:484B ld   (g_score_hi),a
    sta $235A
; 0:484E ret
    rts
z_draw_bcd_digits:
; 0:4850 ld   a,(hl)
    lda (zHL0)
; 0:4851 rra
    ror a
; 0:4852 rra
    ror a
; 0:4853 rra
    ror a
; 0:4854 rra
    ror a
; 0:4855 call draw_digit_advance
    jsr z_draw_digit_advance
; 0:4858 ld   a,(hl)
    lda (zHL0)
; 0:4859 call draw_digit_advance
    jsr z_draw_digit_advance
; 0:485C dec  hl
    ldx zL0
    bne m96
    dec zH0
m96:
    dec zL0
; 0:485D djnz draw_bcd_digits
    dec zB0
    bne z_draw_bcd_digits
; 0:485F ret
    rts
z_draw_digit_advance:
; 0:4860 and  00fh
    and #$0F
; 0:4862 add  a,030h
    clc
    adc #$30
; 0:4864 call draw_char_scrolled
    jsr z_draw_char_scrolled
; 0:4867 ld   a,d
    lda zD0
; 0:4868 add  a,008h
    clc
    adc #$08
; 0:486A ld   d,a
    sta zD0
; 0:486B ret
    rts
z_read_word_table_de:
; 0:486C ld   l,a
    sta zL0
; 0:486D ld   h,000h
    stz zH0
; 0:486F add  hl,hl
    asl zL0
    rol zH0
; 0:4870 add  hl,de
    clc
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
; 0:4871 ld   e,(hl)
    lda (zHL0)
    sta zE0
; 0:4872 inc  hl
    inc zL0
    bne m97
    inc zH0
m97:
; 0:4873 ld   d,(hl)
    lda (zHL0)
    sta zD0
; 0:4874 ret
    rts
z_read_word_table_de_x:
; 0:486C ld   l,a
    sta zL1
; 0:486D ld   h,000h
    stz zH1
; 0:486F add  hl,hl
    asl zL1
    rol zH1
; 0:4870 add  hl,de
    clc
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
; 0:4871 ld   e,(hl)
    lda (zHL1)
    sta zE1
; 0:4872 inc  hl
    inc zL1
    bne m98
    inc zH1
m98:
; 0:4873 ld   d,(hl)
    lda (zHL1)
    sta zD1
; 0:4874 ret
    rts
z_read_word_table_hl:
; 0:4875 add  a,a
    asl a
z_read_word_at_hl_plus_a:
; 0:4876 call add_hl_a
    jsr z_add_hl_a
; 0:4879 ld   a,(hl)
    lda (zHL0)
; 0:487A inc  hl
    inc zL0
    bne m99
    inc zH0
m99:
; 0:487B ld   h,(hl)
    sax
    lda (zHL0)
    sta zH0
    sax
; 0:487C ld   l,a
    sta zL0
; 0:487D ret
    rts
z_read_word_table_hl_x:
; 0:4875 add  a,a
    asl a
; 0:4876 call add_hl_a
    jsr z_add_hl_a_x
; 0:4879 ld   a,(hl)
    lda (zHL1)
; 0:487A inc  hl
    inc zL1
    bne m100
    inc zH1
m100:
; 0:487B ld   h,(hl)
    sax
    lda (zHL1)
    sta zH1
    sax
; 0:487C ld   l,a
    sta zL1
; 0:487D ret
    rts
z_bin16_to_bcd:
; 0:4893 ld   b,000h
    stz zB0
z_bin24_to_bcd:
; 0:4895 exx
; 0:4896 ld   b,018h
    ldx #$18
    stx zB1
; 0:4898 exx
; 0:4899 ld   de,00000h
    stz zE0
    stz zD0
; 0:489C ld   c,d
    ldx zD0
    stx zC0
z_L_489D:
; 0:489D add  hl,hl
    asl zL0
    rol zH0
; 0:489E ld   a,b
    lda zB0
; 0:489F adc  a,a
    rol a
; 0:48A0 ld   b,a
    sta zB0
; 0:48A1 ld   a,e
    lda zE0
; 0:48A2 adc  a,a
    sta zR
    sed
    adc zR
    cld
; 0:48A3 daa
; 0:48A4 ld   e,a
    sta zE0
; 0:48A5 ld   a,d
    lda zD0
; 0:48A6 adc  a,a
    sta zR
    sed
    adc zR
    cld
; 0:48A7 daa
; 0:48A8 ld   d,a
    sta zD0
; 0:48A9 ld   a,c
    lda zC0
; 0:48AA adc  a,a
    sta zR
    sed
    adc zR
    cld
; 0:48AB daa
; 0:48AC ld   c,a
    sta zC0
; 0:48AD exx
; 0:48AE dec  b
    dec zB1
; 0:48AF exx
; 0:48B0 jr   nz,L_489D
    bne z_L_489D
; 0:48B2 ret
    rts
z_add_tile_offset_from_xy:
; 0:48B3 push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 0:48B4 ld   a,e
    lda zE0
; 0:48B5 call ring_addr_from_xy
    jsr z_ring_addr_from_xy
; 0:48B8 ld de,0d000h
    ldx #<($D000)
    stx zE0
    ldx #>($D000)
    stx zD0
; 0:48BB add  hl,de
    clc
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
; 0:48BC pop  de
    plx
    stx zE0
    plx
    stx zD0
; 0:48BD add  hl,de
    clc
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
; 0:48BE ret
    rts
z_screen_to_ring_addr:
; 0:48BF ld   a,(g_vscroll_px)
    lda $2485
; 0:48C2 add  a,e
    clc
    adc zE0
z_ring_addr_from_xy:
; 0:48C3 rrca
    lsr a
; 0:48C4 rrca
    lsr a
; 0:48C5 rrca
    lsr a
; 0:48C6 and  01fh
    and #$1F
; 0:48C8 ld   h,a
    sta zH0
; 0:48C9 ld   a,d
    lda zD0
; 0:48CA srl  h
    lsr zH0
; 0:48CC rra
    ror a
; 0:48CD srl  h
    lsr zH0
; 0:48CF rra
    ror a
; 0:48D0 srl  h
    lsr zH0
; 0:48D2 rra
    ror a
; 0:48D3 ld   l,a
    sta zL0
; 0:48D4 ld   de,g_map_ring
    ldx #<($3000)
    stx zE0
    ldx #>($3000)
    stx zD0
; 0:48D7 add  hl,de
    clc
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
; 0:48D8 ret
    rts
z_screen_to_ring_addr_x:
; 0:48BF ld   a,(g_vscroll_px)
    lda $2485
; 0:48C2 add  a,e
    clc
    adc zE1
; 0:48C3 rrca
    lsr a
; 0:48C4 rrca
    lsr a
; 0:48C5 rrca
    lsr a
; 0:48C6 and  01fh
    and #$1F
; 0:48C8 ld   h,a
    sta zH1
; 0:48C9 ld   a,d
    lda zD1
; 0:48CA srl  h
    lsr zH1
; 0:48CC rra
    ror a
; 0:48CD srl  h
    lsr zH1
; 0:48CF rra
    ror a
; 0:48D0 srl  h
    lsr zH1
; 0:48D2 rra
    ror a
; 0:48D3 ld   l,a
    sta zL1
; 0:48D4 ld   de,g_map_ring
    ldx #<($3000)
    stx zE1
    ldx #>($3000)
    stx zD1
; 0:48D7 add  hl,de
    clc
    sax
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
    sax
; 0:48D8 ret
    rts
z_cp_hl_bc:
; 0:491B ld   a,h
    lda zH0
; 0:491C cp   b
    cmp zB0
; 0:491D ret  nz
    beq r101
    bcs n102a
    sec
    bra n102b
n102a: clc
n102b:
    rts
r101:
; 0:491E ld   a,l
    lda zL0
; 0:491F cp   c
    cmp zC0
; 0:4920 ret
    bcs n103a
    sec
    bra n103b
n103a: clc
n103b:
    rts
z_draw_tile_transparent_scrolled:
; 0:4937 ex   af,af'
    sta zA2
; 0:4938 ld   a,(g_vscroll_px)
    lda $2485
; 0:493B add  a,e
    clc
    adc zE0
; 0:493C ld   e,a
    sta zE0
; 0:493D ex   af,af'
    ldx zA2
    sta zA2
    txa
; 0:493E jp   L_5037
    bra z_L_5037
z_L_5037:
; 0:5037 push bc
    ldx zB0
    phx
    ldx zC0
    phx
; 0:5038 push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 0:5039 push de
    ldx zD0
    phx
    ldx zE0
    phx
; 0:503A call tile_index_to_sheet_xy
    jsr z_tile_index_to_sheet_xy
; 0:503D ld   bc,00808h
    ldx #<($0808)
    stx zC0
    ldx #>($0808)
    stx zB0
; 0:5040 ld   a,048h
    lda #$48
; 0:5042 call vdp_copy_logical_wrap_dy
    jsr q_vdp_copy_logical_wrap_dy
; 0:5045 pop  de
    plx
    plx
; 0:5046 pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 0:5047 pop  bc
    plx
    stx zC0
    plx
    stx zB0
; 0:5048 ret
    rts
z_popup_window_open:
; 0:4941 ld   de,01000h
    stz zE0
z_popup_window_open_at_de:
; 0:4944 push af
    pha
    php
; 0:4945 ld   a,(g_scroll_freeze)
    lda $2384
; 0:4948 set  1,a
    ora #$02
; 0:494A ld   (g_scroll_freeze),a
    sta $2384
; 0:494D ld   a,(g_vscroll_px)
    lda $2485
; 0:4950 add  a,l
    clc
    adc zL0
; 0:4951 ld   l,a
    sta zL0
; 0:4952 push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 0:4953 push bc
    ldx zB0
    phx
    ldx zC0
    phx
; 0:4954 ld   a,004h
; 0:4956 call win_save
    jsr q_win_save
; 0:4959 pop  bc
    plx
    stx zC0
    plx
    stx zB0
; 0:495A pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 0:495B ld   d,000h
    stz zD0
; 0:495D pop  af
    ply
    pla
; 0:495E jp   vdp_fill_rect_wrap_dy
    jmp q_vdp_fill_rect_wrap_dy
z_fill_rect_scrolled:
; 0:4961 push af
    pha
    php
; 0:4962 ld   a,(g_vscroll_px)
    lda $2485
; 0:4965 add  a,l
    clc
    adc zL0
; 0:4966 ld   l,a
    sta zL0
; 0:4967 ld   d,000h
    stz zD0
; 0:4969 pop  af
    ply
    pla
; 0:496A jp   vdp_fill_rect_wrap_dy
    jmp q_vdp_fill_rect_wrap_dy
z_fill_rect_scrolled_x:
; 0:4961 push af
    pha
    php
; 0:4962 ld   a,(g_vscroll_px)
    lda $2485
; 0:4965 add  a,l
    clc
    adc zL1
; 0:4966 ld   l,a
    sta zL1
; 0:4967 ld   d,000h
    stz zD1
; 0:4969 pop  af
    ply
    pla
; 0:496A jp   vdp_fill_rect_wrap_dy
    jmp q_vdp_fill_rect_wrap_dy_x
z_popup_window_close:
; 0:496D ld   de,01000h
    stz zE0
    ldx #>($1000)
    stx zD0
; 0:4970 jr   popup_window_close_from_de
    bra z_popup_window_close_from_de
z_popup_window_close_from_de:
; 0:497B ex   de,hl
    ldx zL0
    stx zE0
    ldx zH0
    stx zD0
; 0:497C ld   a,(g_vscroll_px)
    lda $2485
; 0:497F add  a,e
    clc
    adc zE0
; 0:4980 ld   e,a
    sta zE0
; 0:4981 ld   a,001h
    lda #$01
; 0:4983 call win_restore
    jsr q_win_restore
; 0:4986 ld   hl,g_scroll_freeze_req
    ldx #<($24B9)
    stx zL0
    ldx #>($24B9)
    stx zH0
; 0:4989 res  1,(hl)
    sax
    lda (zHL0)
    and #$FD
    sta (zHL0)
    sax
; 0:498B jp   vdp_wait_command_end
    rts
z_popup_window_close_reload_tiles:
; 0:4972 ld   de,01000h
    stz zE0
    ldx #>($1000)
    stx zD0
; 0:4975 call popup_window_close_from_de
    jsr z_popup_window_close_from_de
; 0:4978 jp   reload_all_tile_graphics
    rts
z_play_screen_init:
; 0:4C78 call screen_disable
    jsr q_screen_disable
; 0:4C7B call hide_all_sprites
    jsr q_hide_all_sprites
; 0:4C7E call clear_page0_color_ff
    jsr q_clear_page0_color_ff
; 0:4C81 ld   bc,00f07h
    ldx #<($0F07)
    stx zC0
    ldx #>($0F07)
    stx zB0
; 0:4C84 call WRTVDP
    jsr q_WRTVDP
; 0:4C87 call palette_load_default_list
    jsr z_palette_load_default_list
; 0:4C8A jp   screen_enable
    jmp q_screen_enable
z_screen_clear_and_enable:
; 0:4C8D call hide_all_sprites
    jsr q_hide_all_sprites
; 0:4C8D call screen_disable
    jsr q_screen_disable
; 0:4C8D call clear_page0_color_ff
    jsr q_clear_page0_color_ff
; 0:4C8D jp screen_enable
    jmp q_screen_enable
z_screen_clear_and_enable_x:
; 0:4C8D call hide_all_sprites
    jsr q_hide_all_sprites
; 0:4C8D call screen_disable
    jsr q_screen_disable
; 0:4C8D call clear_page0_color_ff
    jsr q_clear_page0_color_ff
; 0:4C8D jp screen_enable
    jmp q_screen_enable
z_palette_load_default_list:
; 0:4D2D ld   hl,palette_default_list
    ldx #<(d_palette_default_list)
    stx zL0
    ldx #>(d_palette_default_list)
    stx zH0
; 0:4D30 jr   palette_load_list
    jmp palette_load_list
z_draw_char:
; 0:4FA3 push bc
    ldx zB0
    phx
    ldx zC0
    phx
; 0:4FA4 push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 0:4FA5 push de
    ldx zD0
    phx
    ldx zE0
    phx
; 0:4FA6 or   a
    ora #$00
; 0:4FA7 ld   h,a
    sta zH0
; 0:4FA8 jr   z,L_4FB1
    beq z_L_4FB1
; 0:4FAA add  a,010h
    clc
    adc #$10
; 0:4FAC call tile_index_to_sheet_xy
    jsr z_tile_index_to_sheet_xy
; 0:4FAF add  a,060h
    clc
    adc #$60
z_L_4FB1:
; 0:4FB1 ld   l,a
    sta zL0
; 0:4FB2 ld   bc,00808h
    ldx #<($0808)
    stx zC0
    ldx #>($0808)
    stx zB0
; 0:4FB5 ld   a,001h
    lda #$01
; 0:4FB7 call vdp_copy_rect
    jsr q_vdp_copy_rect
; 0:4FBA pop  de
    plx
    stx zE0
    plx
    stx zD0
; 0:4FBB pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 0:4FBC pop  bc
    plx
    stx zC0
    plx
; 0:4FBD ret
    rts
z_draw_text_list_scrolled_x:
; 0:4FBE ld   c,0ffh
    ldx #$FF
    stx zC1
; 0:4FC0 jr   L_4FC4
    bra z_L_4FC4_x
z_L_4FC4_x:
; 0:4FC4 ld   d,(hl)
    lda (zHL1)
    sta zD1
; 0:4FC5 inc  hl
    inc zL1
    bne m104
    inc zH1
m104:
; 0:4FC6 ld   e,(hl)
    lda (zHL1)
    sta zE1
; 0:4FC7 inc  hl
    inc zL1
    bne m105
    inc zH1
m105:
z_draw_text_run_scrolled_x:
; 0:4FC8 ld   a,(hl)
    lda (zHL1)
; 0:4FC9 inc  hl
    inc zL1
    bne m106
    inc zH1
m106:
; 0:4FCA ld   b,a
    sta zB1
; 0:4FCB inc  b
    inc zB1
; 0:4FCC ret  z
    bne r107
    rts
r107:
; 0:4FCD inc  b
    inc zB1
; 0:4FCE jr   z,draw_text_list_scrolled
    beq z_draw_text_list_scrolled_x
; 0:4FD0 inc  b
    inc zB1
; 0:4FD1 jr   z,L_4FDD
    beq z_L_4FDD_x
; 0:4FD3 and  c
    and zC1
; 0:4FD4 call draw_char_scrolled
    jsr z_draw_char_scrolled_x
; 0:4FD7 ld   a,d
    lda zD1
; 0:4FD8 add  a,008h
    clc
    adc #$08
; 0:4FDA ld   d,a
    sta zD1
; 0:4FDB jr   draw_text_run_scrolled
    bra z_draw_text_run_scrolled_x
z_L_4FDD_x:
; 0:4FDD ld   a,(hl)
    lda (zHL1)
; 0:4FDE add  a,d
    clc
    adc zD1
; 0:4FDF ld   d,a
    sta zD1
; 0:4FE0 inc  hl
    inc zL1
    bne m108
    inc zH1
m108:
; 0:4FE1 ld   a,(hl)
    lda (zHL1)
; 0:4FE2 add  a,e
    clc
    adc zE1
; 0:4FE3 ld   e,a
    sta zE1
; 0:4FE4 inc  hl
    inc zL1
    bne m109
    inc zH1
m109:
; 0:4FE5 jr   draw_text_run_scrolled
    bra z_draw_text_run_scrolled_x
z_erase_text_list_scrolled:
; 0:4FC2 ld   c,000h
    stz zC0
    jmp z_L_4FC4
z_draw_char_scrolled:
; 0:4FE7 push bc
    ldx zB0
    phx
    ldx zC0
    phx
; 0:4FE8 push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 0:4FE9 push de
    ldx zD0
    phx
    ldx zE0
    phx
; 0:4FEA or   a
    ora #$00
; 0:4FEB ld   h,a
    sta zH0
; 0:4FEC jr   z,L_5005
    beq z_L_5005
; 0:4FEE add  a,010h
    clc
    adc #$10
; 0:4FF0 call tile_index_to_sheet_xy
    jsr z_tile_index_to_sheet_xy
; 0:4FF3 add  a,060h
    clc
    adc #$60
; 0:4FF5 ld   l,a
    sta zL0
; 0:4FF6 ld   bc,00808h
    ldx #<($0808)
    stx zC0
    ldx #>($0808)
    stx zB0
; 0:4FF9 ld   a,(g_vscroll_px)
    lda $2485
; 0:4FFC add  a,e
    clc
    adc zE0
; 0:4FFD ld   e,a
    sta zE0
; 0:4FFE ld   a,048h
    lda #$48
; 0:5000 call vdp_copy_logical_wrap_dy
    jsr q_vdp_copy_logical_wrap_dy
; 0:5003 jr   L_5015
    bra z_L_5015
z_L_5005:
; 0:5005 ld   a,(g_vscroll_px)
    lda $2485
; 0:5008 add  a,e
    clc
    adc zE0
; 0:5009 ld   e,a
    sta zE0
; 0:500A ex   de,hl
    ldx zL0
    ldy zE0
    stx zE0
    sty zL0
    ldx zD0
    stx zH0
; 0:500B ld   a,0ffh
    lda #$FF
; 0:500D ld   d,000h
    stz zD0
; 0:500F ld   bc,00808h
    ldx #<($0808)
    stx zC0
    ldx #>($0808)
    stx zB0
; 0:5012 call vdp_fill_rect_wrap_dy
    jsr q_vdp_fill_rect_wrap_dy
z_L_5015:
; 0:5015 pop  de
    plx
    stx zE0
    plx
    stx zD0
; 0:5016 pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 0:5017 pop  bc
    plx
    stx zC0
    plx
    stx zB0
; 0:5018 ret
    rts
z_draw_char_scrolled_x:
; 0:4FE7 push bc
    ldx zB1
    phx
    ldx zC1
    phx
; 0:4FE8 push hl
    ldx zH1
    phx
    ldx zL1
    phx
; 0:4FE9 push de
    ldx zD1
    phx
    ldx zE1
    phx
; 0:4FEA or   a
    ora #$00
; 0:4FEB ld   h,a
    sta zH1
; 0:4FEC jr   z,L_5005
    beq z_L_5005_x
; 0:4FEE add  a,010h
    clc
    adc #$10
; 0:4FF0 call tile_index_to_sheet_xy
    jsr z_tile_index_to_sheet_xy_x
; 0:4FF3 add  a,060h
    clc
    adc #$60
; 0:4FF5 ld   l,a
    sta zL1
; 0:4FF6 ld   bc,00808h
    ldx #<($0808)
    stx zC1
    ldx #>($0808)
    stx zB1
; 0:4FF9 ld   a,(g_vscroll_px)
    lda $2485
; 0:4FFC add  a,e
    clc
    adc zE1
; 0:4FFD ld   e,a
    sta zE1
; 0:4FFE ld   a,048h
    lda #$48
; 0:5000 call vdp_copy_logical_wrap_dy
    jsr q_vdp_copy_logical_wrap_dy_x
; 0:5003 jr   L_5015
    bra z_L_5015_x
z_L_5005_x:
; 0:5005 ld   a,(g_vscroll_px)
    lda $2485
; 0:5008 add  a,e
    clc
    adc zE1
; 0:5009 ld   e,a
    sta zE1
; 0:500A ex   de,hl
    ldx zL1
    ldy zE1
    stx zE1
    sty zL1
    ldx zD1
    stx zH1
; 0:500B ld   a,0ffh
    lda #$FF
; 0:500D ld   d,000h
    stz zD1
; 0:500F ld   bc,00808h
    ldx #<($0808)
    stx zC1
    ldx #>($0808)
    stx zB1
; 0:5012 call vdp_fill_rect_wrap_dy
    jsr q_vdp_fill_rect_wrap_dy_x
z_L_5015_x:
; 0:5015 pop  de
    plx
    stx zE1
    plx
    stx zD1
; 0:5016 pop  hl
    plx
    stx zL1
    plx
    stx zH1
; 0:5017 pop  bc
    plx
    stx zC1
    plx
; 0:5018 ret
    rts
z_tile_index_to_sheet_xy:
; 0:507B ld   b,a
    sta zB0
; 0:507C and  01fh
    and #$1F
; 0:507E add  a,a
    asl a
; 0:507F add  a,a
    asl a
; 0:5080 add  a,a
    asl a
; 0:5081 ld   h,a
    sta zH0
; 0:5082 ld   a,b
    lda zB0
; 0:5083 and  0e0h
    and #$E0
; 0:5085 rrca
    lsr a
    bcc m110
    ora #$80
m110:
; 0:5086 rrca
    lsr a
    bcc m111
    ora #$80
m111:
; 0:5087 ld   l,a
    sta zL0
; 0:5088 nop
; 0:5093 ld   a,l
    lda zL0
; 0:5094 ret
    rts
z_tile_index_to_sheet_xy_x:
; 0:507B ld   b,a
    sta zB1
; 0:507C and  01fh
    and #$1F
; 0:507E add  a,a
    asl a
; 0:507F add  a,a
    asl a
; 0:5080 add  a,a
    asl a
; 0:5081 ld   h,a
    sta zH1
; 0:5082 ld   a,b
    lda zB1
; 0:5083 and  0e0h
    and #$E0
; 0:5085 rrca
    lsr a
    bcc m112
    ora #$80
m112:
; 0:5086 rrca
    lsr a
    bcc m113
    ora #$80
m113:
; 0:5087 ld   l,a
    sta zL1
; 0:5088 nop
; 0:5093 ld   a,l
    lda zL1
; 0:5094 ret
    rts
z_advance_tile_cursor:
; 0:5095 ld   a,d
    lda zD0
; 0:5096 add  a,008h
    clc
    adc #$08
; 0:5098 ld   d,a
    sta zD0
; 0:5099 ret  nz
    beq r114
    rts
r114:
; 0:509A ld   a,e
    lda zE0
; 0:509B add  a,008h
    clc
    adc #$08
; 0:509D ld   e,a
    sta zE0
; 0:509E ret
    rts
z_advance_tile_cursor_x:
; 0:5095 ld   a,d
    lda zD1
; 0:5096 add  a,008h
    clc
    adc #$08
; 0:5098 ld   d,a
    sta zD1
; 0:5099 ret  nz
    beq r115
    rts
r115:
; 0:509A ld   a,e
    lda zE1
; 0:509B add  a,008h
    clc
    adc #$08
; 0:509D ld   e,a
    sta zE1
; 0:509E ret
    rts
z_copy_tile_rect_to_buffer_ea00:
; 0:51C8 push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 0:51C9 ld   hl,g_probes
    ldx #<($3000)
    stx zL0
    ldx #>($3000)
    stx zH0
; 0:51CC call add_tile_offset_from_xy
    jsr z_add_tile_offset_from_xy
z_L_51CF:
; 0:51CF pop  de
    plx
    stx zE0
    plx
    stx zD0
; 0:51D0 ex   af,af'
    sta zA2
; 0:51D1 ld   a,b
    lda zB0
; 0:51D2 ex   af,af'
    ldx zA2
    sta zA2
    txa
z_L_51D3:
; 0:51D3 ex   af,af'
    ldx zA2
    sta zA2
    txa
; 0:51D4 ld   b,a
    sta zB0
; 0:51D5 ex   af,af'
    sta zA2
; 0:51D6 push hl
    ldx zH0
    phx
    ldx zL0
    phx
z_L_51D7:
; 0:51D7 ld   a,(de)
    lda (zDE0)
; 0:51D8 ld   (hl),a
    sta (zHL0)
; 0:51D9 inc  hl
    inc zL0
    bne m116
    inc zH0
m116:
; 0:51DA inc  de
    inc zE0
    bne m117
    inc zD0
m117:
; 0:51DB djnz L_51D7
    dec zB0
    bne z_L_51D7
; 0:51DD pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 0:51DE push de
    ldx zD0
    phx
    ldx zE0
    phx
; 0:51DF ld   de,00020h
    ldx #<($0020)
    stx zE0
    stz zD0
; 0:51E2 add  hl,de
    clc
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
; 0:51E3 pop  de
    plx
    stx zE0
    plx
    stx zD0
; 0:51E4 res  2,h
    rmb2 zH0
; 0:51E6 dec  c
    dec zC0
; 0:51E7 jr   nz,L_51D3
    bne z_L_51D3
; 0:51E9 ret
    rts
z_input_update_from_a:
; 0:533B ld   hl,g_input_held
    ldx #<($2307)
    stx zL0
    ldx #>($2307)
    stx zH0
z_update_edge_held:
; 0:533E ld   c,(hl)
    sax
    lda (zHL0)
    sta zC0
    sax
; 0:533F ld   (hl),a
    sta (zHL0)
; 0:5340 xor  c
    eor zC0
; 0:5341 and  (hl)
    and (zHL0)
; 0:5342 dec  hl
    ldx zL0
    bne m118
    dec zH0
m118:
    dec zL0
; 0:5343 ld   (hl),a
    sta (zHL0)
; 0:5344 ret
    rts
z_load_message_window_tiles:
; 0:558A ld   hl,tilescript_message_window
    ldx #<($0003)
    stx zL0
    ldx #>($0003)
    stx zH0
; 0:558D ld   a,004h
; 0:558F jp   load_tiles_at_block
    jmp q_load_tiles_at_block
z_load_ending_tiles_picture1:
; 0:5592 ld   a,004h
; 0:5594 ld   hl,tilescript_ending_picture1
    ldx #<($0008)
    stx zL0
    ldx #>($0008)
    stx zH0
; 0:5597 jp   load_tiles_at_block
    jmp q_load_tiles_at_block
z_load_ending_tiles_picture2:
; 0:559A ld   a,004h
; 0:559C ld   hl,tilescript_ending_picture2
    ldx #<($0009)
    stx zL0
    ldx #>($0009)
    stx zH0
; 0:559F jp   load_tiles_at_block
    jmp q_load_tiles_at_block
z_load_ending_tiles_picture2_x:
; 0:559A ld   a,004h
; 0:559C ld   hl,tilescript_ending_picture2
    ldx #<($0009)
    stx zL1
    ldx #>($0009)
    stx zH1
; 0:559F jp   load_tiles_at_block
    jmp q_load_tiles_at_block
z_load_area_palettes:
; 0:55A2 call map_banks_4_5_6
; 0:55A5 ld   hl,palette_base
    ldx #<(d_palette_base)
    stx zL0
    ldx #>(d_palette_base)
    stx zH0
; 0:55A8 call palette_load_list
    jsr palette_load_list
; 0:55AB ld   a,(g_area_group)
    lda $2582
; 0:55AE ld   hl,tbl_palette_group_ptr
    ldx #<(d_tbl_palette_group_ptr)
    stx zL0
    ldx #>(d_tbl_palette_group_ptr)
    stx zH0
; 0:55B1 call read_word_table_hl
    jsr z_read_word_table_hl
; 0:55B4 call palette_load_list
    jsr palette_load_list
; 0:55B7 ld   a,(g_area)
    lda $2580
; 0:55BA ld   hl,tbl_palette_area_ptr
    ldx #<(d_tbl_palette_area_ptr)
    stx zL0
    ldx #>(d_tbl_palette_area_ptr)
    stx zH0
; 0:55BD call read_word_table_hl
    jsr z_read_word_table_hl
; 0:55C0 call palette_load_list
    jsr palette_load_list
; 0:55C3 jp   map_banks_1_2_C10C
    rts
z_palette_load_list_banked4:
; 0:55C6 push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 0:55C7 call map_banks_4_5_6
; 0:55CA pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 0:55CB call palette_load_list
    jsr palette_load_list
; 0:55CE jp   map_banks_1_2_C10C
    rts
z_draw_map_tile:
; 0:5879 push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 0:587A ld   hl,g_map_wide_tile_flag
    ldx #<($2492)
    stx zL0
    ldx #>($2492)
    stx zH0
; 0:587D bit  0,(hl)
    sax
    lda (zHL0)
    bit #$01
    sax
; 0:587F pop  hl
    php
    ply
    plx
    stx zL0
    plx
    stx zH0
    phy
    plp
; 0:5880 jp   z,L_5024
    beq z_L_5024
; 0:5883 cp   0d0h
    cmp #$D0
; 0:5885 jr   nc,L_588A
    bcs z_L_588A
; 0:5887 jp   L_5024
    bra z_L_5024
z_L_588A:
; 0:588A ex   af,af'
    sta zA2
; 0:588B ld   a,d
    lda zD0
; 0:588C and  01fh
    and #$1F
; 0:588E ret  nz
    beq r119
    rts
r119:
; 0:588F ex   af,af'
    ldx zA2
    sta zA2
    txa
; 0:5890 jp   L_505B
    bra z_L_505B
z_L_5024:
; 0:5024 push bc
    ldx zB0
    phx
    ldx zC0
    phx
; 0:5025 push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 0:5026 push de
    ldx zD0
    phx
    ldx zE0
    phx
; 0:5027 call tile_index_to_sheet_xy
    jsr z_tile_index_to_sheet_xy
; 0:502A ld   bc,00808h
    ldx #<($0808)
    stx zC0
    ldx #>($0808)
    stx zB0
; 0:502D ld   a,(g_vdp_copy_page)
    lda $2338
; 0:5030 call vdp_copy_rect
    jsr q_vdp_copy_rect
; 0:5033 pop  de
    plx
    stx zE0
    plx
    stx zD0
; 0:5034 pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 0:5035 pop  bc
    plx
    stx zC0
    plx
    stx zB0
; 0:5036 ret
    rts
z_L_505B:
; 0:505B push bc
    ldx zB0
    phx
    ldx zC0
    phx
; 0:505C push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 0:505D push de
    ldx zD0
    phx
    ldx zE0
    phx
; 0:505E sub  0cch
    sec
    sbc #$CC
; 0:5060 ld   h,a
    sta zH0
; 0:5061 and  0f8h
    and #$F8
; 0:5063 add  a,030h
    clc
    adc #$30
; 0:5065 ld   l,a
    sta zL0
; 0:5066 ld   a,h
    lda zH0
; 0:5067 and  007h
    and #$07
; 0:5069 add  a,a
    asl a
; 0:506A add  a,a
    asl a
; 0:506B add  a,a
    asl a
; 0:506C add  a,a
    asl a
; 0:506D add  a,a
    asl a
; 0:506E ld   h,a
    sta zH0
; 0:506F ld   bc,02008h
    ldx #<($2008)
    stx zC0
    ldx #>($2008)
    stx zB0
; 0:5072 ld   a,001h
    lda #$01
; 0:5074 call vdp_copy_rect
    jsr q_vdp_copy_rect
; 0:5077 pop  de
    plx
    stx zE0
    plx
    stx zD0
; 0:5078 pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 0:5079 pop  bc
    plx
    stx zC0
    plx
    stx zB0
; 0:507A ret
    rts
z_draw_map_tile_x:
; 0:5879 push hl
    ldx zH1
    phx
    ldx zL1
    phx
; 0:587A ld   hl,g_map_wide_tile_flag
    ldx #<($2492)
    stx zL1
    ldx #>($2492)
    stx zH1
; 0:587D bit  0,(hl)
    sax
    lda (zHL1)
    bit #$01
    sax
; 0:587F pop  hl
    php
    ply
    plx
    stx zL1
    plx
    stx zH1
    phy
    plp
; 0:5880 jp   z,L_5024
    beq z_L_5024_x
; 0:5883 cp   0d0h
    cmp #$D0
; 0:5885 jr   nc,L_588A
    bcs z_L_588A_x
; 0:5887 jp   L_5024
    bra z_L_5024_x
z_L_588A_x:
; 0:588A ex   af,af'
    sta zA2
; 0:588B ld   a,d
    lda zD1
; 0:588C and  01fh
    and #$1F
; 0:588E ret  nz
    beq r120
    rts
r120:
; 0:588F ex   af,af'
    ldx zA2
    sta zA2
    txa
; 0:5890 jp   L_505B
    bra z_L_505B_x
z_L_5024_x:
; 0:5024 push bc
    ldx zB1
    phx
    ldx zC1
    phx
; 0:5025 push hl
    ldx zH1
    phx
    ldx zL1
    phx
; 0:5026 push de
    ldx zD1
    phx
    ldx zE1
    phx
; 0:5027 call tile_index_to_sheet_xy
    jsr z_tile_index_to_sheet_xy_x
; 0:502A ld   bc,00808h
    ldx #<($0808)
    stx zC1
    ldx #>($0808)
    stx zB1
; 0:502D ld   a,(g_vdp_copy_page)
    lda $2338
; 0:5030 call vdp_copy_rect
    jsr q_vdp_copy_rect_x
; 0:5033 pop  de
    plx
    stx zE1
    plx
    stx zD1
; 0:5034 pop  hl
    plx
    stx zL1
    plx
    stx zH1
; 0:5035 pop  bc
    plx
    stx zC1
    plx
    stx zB1
; 0:5036 ret
    rts
z_L_505B_x:
; 0:505B push bc
    ldx zB1
    phx
    ldx zC1
    phx
; 0:505C push hl
    ldx zH1
    phx
    ldx zL1
    phx
; 0:505D push de
    ldx zD1
    phx
    ldx zE1
    phx
; 0:505E sub  0cch
    sec
    sbc #$CC
; 0:5060 ld   h,a
    sta zH1
; 0:5061 and  0f8h
    and #$F8
; 0:5063 add  a,030h
    clc
    adc #$30
; 0:5065 ld   l,a
    sta zL1
; 0:5066 ld   a,h
    lda zH1
; 0:5067 and  007h
    and #$07
; 0:5069 add  a,a
    asl a
; 0:506A add  a,a
    asl a
; 0:506B add  a,a
    asl a
; 0:506C add  a,a
    asl a
; 0:506D add  a,a
    asl a
; 0:506E ld   h,a
    sta zH1
; 0:506F ld   bc,02008h
    ldx #<($2008)
    stx zC1
    ldx #>($2008)
    stx zB1
; 0:5072 ld   a,001h
    lda #$01
; 0:5074 call vdp_copy_rect
    jsr q_vdp_copy_rect_x
; 0:5077 pop  de
    plx
    stx zE1
    plx
    stx zD1
; 0:5078 pop  hl
    plx
    stx zL1
    plx
    stx zH1
; 0:5079 pop  bc
    plx
    stx zC1
    plx
    stx zB1
; 0:507A ret
    rts
z_blit_ring_to_screen:
; 0:589F ld   a,001h
    lda #$01
; 0:58A1 ld   (g_vdp_copy_page),a
    sta $2338
; 0:58A4 ld   hl,g_map_ring
    ldx #<($3000)
    stx zL0
    ldx #>($3000)
    stx zH0
; 0:58A7 ld   bc,02020h
    ldx #<($2020)
    stx zC0
    ldx #>($2020)
    stx zB0
; 0:58AA ld   de,00000h
    stz zE0
    stz zD0
z_draw_map_tile_rect:
; 0:58AD push bc
    ldx zB0
    phx
    ldx zC0
    phx
; 0:58AE push de
    ldx zD0
    phx
    ldx zE0
    phx
z_L_58AF:
; 0:58AF ld   a,(hl)
    lda (zHL0)
; 0:58B0 inc  hl
    inc zL0
    bne m121
    inc zH0
m121:
; 0:58B1 call draw_map_tile
    jsr z_draw_map_tile
; 0:58B4 call advance_tile_cursor
    jsr z_advance_tile_cursor
; 0:58B7 djnz L_58AF
    dec zB0
    bne z_L_58AF
; 0:58B9 pop  de
    plx
    stx zE0
    plx
    stx zD0
; 0:58BA ld   a,e
    lda zE0
; 0:58BB add  a,008h
    clc
    adc #$08
; 0:58BD ld   e,a
    sta zE0
; 0:58BE pop  bc
    plx
    stx zC0
    plx
    stx zB0
; 0:58BF dec  c
    dec zC0
; 0:58C0 jr   nz,draw_map_tile_rect
    bne z_draw_map_tile_rect
; 0:58C2 ret
    rts
z_blit_ring_to_screen_x:
; 0:589F ld   a,001h
    lda #$01
; 0:58A1 ld   (g_vdp_copy_page),a
    sta $2338
; 0:58A4 ld   hl,g_map_ring
    ldx #<($3000)
    stx zL1
    ldx #>($3000)
    stx zH1
; 0:58A7 ld   bc,02020h
    ldx #<($2020)
    stx zC1
    ldx #>($2020)
    stx zB1
; 0:58AA ld   de,00000h
    stz zE1
    stz zD1
z_draw_map_tile_rect_x:
; 0:58AD push bc
    ldx zB1
    phx
    ldx zC1
    phx
; 0:58AE push de
    ldx zD1
    phx
    ldx zE1
    phx
z_L_58AF_x:
; 0:58AF ld   a,(hl)
    lda (zHL1)
; 0:58B0 inc  hl
    inc zL1
    bne m122
    inc zH1
m122:
; 0:58B1 call draw_map_tile
    jsr z_draw_map_tile_x
; 0:58B4 call advance_tile_cursor
    jsr z_advance_tile_cursor_x
; 0:58B7 djnz L_58AF
    dec zB1
    bne z_L_58AF_x
; 0:58B9 pop  de
    plx
    stx zE1
    plx
    stx zD1
; 0:58BA ld   a,e
    lda zE1
; 0:58BB add  a,008h
    clc
    adc #$08
; 0:58BD ld   e,a
    sta zE1
; 0:58BE pop  bc
    plx
    stx zC1
    plx
    stx zB1
; 0:58BF dec  c
    dec zC1
; 0:58C0 jr   nz,draw_map_tile_rect
    bne z_draw_map_tile_rect_x
; 0:58C2 ret
    rts
z_draw_tilemap:
; 0:58C3 push bc
    ldx zB0
    phx
    ldx zC0
    phx
; 0:58C4 push de
    ldx zD0
    phx
    ldx zE0
    phx
z_L_58C5:
; 0:58C5 ld   a,(hl)
    lda (zHL0)
; 0:58C6 or   a
; 0:58C7 inc  hl
    php
    inc zL0
    bne m123
    inc zH0
m123:
    plp
; 0:58C8 jr   z,L_58CD
    beq z_L_58CD
; 0:58CA call draw_map_tile
    jsr z_draw_map_tile
z_L_58CD:
; 0:58CD call advance_tile_cursor
    jsr z_advance_tile_cursor
; 0:58D0 djnz L_58C5
    dec zB0
    bne z_L_58C5
; 0:58D2 pop  de
    plx
    stx zE0
    plx
    stx zD0
; 0:58D3 ld   a,e
    lda zE0
; 0:58D4 add  a,008h
    clc
    adc #$08
; 0:58D6 ld   e,a
    sta zE0
; 0:58D7 pop  bc
    plx
    stx zC0
    plx
    stx zB0
; 0:58D8 dec  c
    dec zC0
; 0:58D9 jr   nz,draw_tilemap
    bne z_draw_tilemap
; 0:58DB ret
    rts
z_draw_buffer_ea00_screen:
; 0:58DC ld   hl,g_probes
    ldx #<($3000)
    stx zL0
    ldx #>($3000)
    stx zH0
; 0:58DF ld   bc,02020h
    ldx #<($2020)
    stx zC0
    ldx #>($2020)
    stx zB0
; 0:58E2 ld   de,00000h
    stz zE0
    stz zD0
z_draw_tile_rect_scrolled:
; 0:58E5 push bc
    ldx zB0
    phx
    ldx zC0
    phx
; 0:58E6 push de
    ldx zD0
    phx
    ldx zE0
    phx
z_L_58E7:
; 0:58E7 ld   a,(hl)
    lda (zHL0)
; 0:58E8 inc  hl
    inc zL0
    bne m124
    inc zH0
m124:
; 0:58E9 or   a
    ora #$00
; 0:58EA jr   z,L_58F1
    beq z_L_58F1
; 0:58EC push de
    ldx zD0
    phx
    ldx zE0
    phx
; 0:58ED call draw_tile_transparent_scrolled
    jsr z_draw_tile_transparent_scrolled
; 0:58F0 pop  de
    plx
    stx zE0
    plx
    stx zD0
z_L_58F1:
; 0:58F1 call advance_tile_cursor
    jsr z_advance_tile_cursor
; 0:58F4 djnz L_58E7
    dec zB0
    bne z_L_58E7
; 0:58F6 pop  de
    plx
    stx zE0
    plx
    stx zD0
; 0:58F7 ld   a,e
    lda zE0
; 0:58F8 add  a,008h
    clc
    adc #$08
; 0:58FA ld   e,a
    sta zE0
; 0:58FB pop  bc
    plx
    stx zC0
    plx
    stx zB0
; 0:58FC dec  c
    dec zC0
; 0:58FD jr   nz,draw_tile_rect_scrolled
    bne z_draw_tile_rect_scrolled
; 0:58FF ret
    rts
z_palette_apply_title:
; 0:5A4D ld   hl,palette_title_target
    ldx #<(d_palette_title_target)
    stx zL0
    ldx #>(d_palette_title_target)
    stx zH0
; 0:5A50 ld   b,010h
    ldx #$10
    stx zB0
; 0:5A52 ld   c,000h
    stz zC0
z_L_5A54:
; 0:5A54 ld   d,(hl)
    lda (zHL0)
    sta zD0
; 0:5A55 inc  hl
    inc zL0
    bne m125
    inc zH0
m125:
; 0:5A56 ld   e,(hl)
    lda (zHL0)
    sta zE0
; 0:5A57 inc  hl
    inc zL0
    bne m126
    inc zH0
m126:
; 0:5A58 ld   a,c
    lda zC0
; 0:5A59 inc  c
    inc zC0
; 0:5A5A call palette_set
    jsr palette_set
; 0:5A5D djnz L_5A54
    dec zB0
    bne z_L_5A54
; 0:5A5F ret
    rts
z_title_screen_blank_setup:
; 0:5A60 xor  a
    cla
; 0:5A61 ld   (g_vscroll_px),a
    sta $2485
; 0:5A64 call sprites_disable
; 0:5A67 call hide_all_sprites
    jsr q_hide_all_sprites
; 0:5A6A call clear_page0_color_00
    jsr q_clear_page0_color_00
; 0:5A6D call load_font_tiles
; 0:5A70 xor  a
    cla
; 0:5A71 ld   d,a
    sta zD0
; 0:5A72 ld   e,a
    sta zE0
; 0:5A73 ld   b,010h
    ldx #$10
    stx zB0
z_L_5A75:
; 0:5A75 inc  a
    inc a
; 0:5A76 push af
    pha
    php
; 0:5A77 call palette_set
    jsr palette_set
; 0:5A7A pop  af
    ply
    pla
; 0:5A7B djnz L_5A75
    dec zB0
    bne z_L_5A75
; 0:5A7D ld   b,000h
    stz zB0
; 0:5A7F ld   c,007h
    ldx #$07
    stx zC0
; 0:5A81 call WRTVDP
    jsr q_WRTVDP
z_draw_title_screen:
; 0:5A84 ld   hl,tilescript_title_a
    ldx #<($0004)
    stx zL0
    ldx #>($0004)
    stx zH0
; 0:5A87 ld   a,004h
; 0:5A89 call load_tiles_at_block
    jsr q_load_tiles_at_block
; 0:5A8C call map_banks_13_14_15
; 0:5A8F ld   hl,tilemap_title_a
    ldx #<(d_tilemap_title_a)
    stx zL0
    ldx #>(d_tilemap_title_a)
    stx zH0
; 0:5A92 ld   bc,02012h
    ldx #<($2012)
    stx zC0
    ldx #>($2012)
    stx zB0
; 0:5A95 ld   de,00028h
    ldx #<($0028)
    stx zE0
    stz zD0
; 0:5A98 call draw_tilemap
    jsr z_draw_tilemap
; 0:5A9B ld   hl,tilescript_title_b
    ldx #<($0005)
    stx zL0
    ldx #>($0005)
    stx zH0
; 0:5A9E ld   a,004h
; 0:5AA0 call load_tiles_at_block
    jsr q_load_tiles_at_block
; 0:5AA3 call map_banks_13_14_15
; 0:5AA6 ld   hl,tilemap_title_b
    ldx #<(d_tilemap_title_b)
    stx zL0
    ldx #>(d_tilemap_title_b)
    stx zH0
; 0:5AA9 ld   bc,02012h
    ldx #<($2012)
    stx zC0
    ldx #>($2012)
    stx zB0
; 0:5AAC ld   de,00028h
    ldx #<($0028)
    stx zE0
    stz zD0
; 0:5AAF call draw_tilemap
    jsr z_draw_tilemap
; 0:5AB2 ld   hl,tilescript_title_logo
    ldx #<($0006)
    stx zL0
    ldx #>($0006)
    stx zH0
; 0:5AB5 ld   a,004h
; 0:5AB7 call load_tiles_at_block
    jsr q_load_tiles_at_block
; 0:5ABA ld   de,02008h
    ldx #<($2008)
    stx zE0
    ldx #>($2008)
    stx zD0
; 0:5ABD ld   hl,08810h
    ldx #<($8810)
    stx zL0
    ldx #>($8810)
    stx zH0
z_draw_title_logo:
; 0:5AC0 push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 0:5AC1 call map_banks_13_14_15
; 0:5AC4 ld   hl,tilemap_logo_hinotori
    ldx #<(d_tilemap_logo_hinotori)
    stx zL0
    ldx #>(d_tilemap_logo_hinotori)
    stx zH0
; 0:5AC7 ld   bc,00c04h
    ldx #<($0C04)
    stx zC0
    ldx #>($0C04)
    stx zB0
; 0:5ACA call draw_tile_rect_scrolled
    jsr z_draw_tile_rect_scrolled
; 0:5ACD ld   hl,tilemap_logo_houou_hen
    ldx #<(d_tilemap_logo_houou_hen)
    stx zL0
    ldx #>(d_tilemap_logo_houou_hen)
    stx zH0
; 0:5AD0 ld   bc,00903h
    ldx #<($0903)
    stx zC0
    ldx #>($0903)
    stx zB0
; 0:5AD3 pop  de
    plx
    stx zE0
    plx
    stx zD0
; 0:5AD4 call draw_tile_rect_scrolled
    jsr z_draw_tile_rect_scrolled
; 0:5AD7 call map_banks_1_2_C10C
; 0:5ADA jp   screen_enable
    jmp q_screen_enable
z_title_screen_build:
; 0:5B07 call map_banks_13_14_15
; 0:5B0A call draw_title_screen
    jsr z_draw_title_screen
; 0:5B0D call map_banks_1_2_C10C
; 0:5B10 ld   hl,txt_title_credits
    ldx #<(d_txt_title_credits)
    stx zL0
    ldx #>(d_txt_title_credits)
    stx zH0
; 0:5B13 call draw_text_list
    jsr z_draw_text_list
; 0:5B16 ld   hl,txt_title_konami
    ldx #<(d_txt_title_konami)
    stx zL0
    ldx #>(d_txt_title_konami)
    stx zH0
; 0:5B19 call draw_text_list
    jsr z_draw_text_list
; 0:5B1C call palette_fade_begin
    jsr q_palette_fade_begin
; 0:5B1F ld   hl,palette_title_target
    ldx #<(d_palette_title_target)
    stx zL0
    ldx #>(d_palette_title_target)
    stx zH0
; 0:5B22 jp   palette_fade_set_target
    bra z_palette_fade_set_target
z_palette_fade_set_target:
; 0:5B70 ld   de,g_fade_palette_target
    ldx #<($2520)
    stx zE0
    ldx #>($2520)
    stx zD0
; 0:5B73 ld   bc,00020h
    ldx #<($0020)
    stx zC0
    stz zB0
; 0:5B76 ldir
    jsr n_ldir0
; 0:5B78 ret
    rts
z_palette_fade_in_2_entries:
; 0:5B25 call palette_fade_next_entry
    jsr z_palette_fade_next_entry
; 0:5B28 call palette_fade_in_entry
    jsr z_palette_fade_in_entry
; 0:5B2B call palette_fade_next_entry
    jsr z_palette_fade_next_entry
; 0:5B2E jp   palette_fade_in_entry
    bra z_palette_fade_in_entry
z_palette_fade_in_entry:
; 0:5BAC ld   a,c
    lda zC0
; 0:5BAD exx
; 0:5BAE add  a,a
    asl a
; 0:5BAF ld   hl,g_fade_palette_target
    ldx #<($2520)
    stx zL1
    ldx #>($2520)
    stx zH1
; 0:5BB2 call add_hl_a
    jsr z_add_hl_a_x
; 0:5BB5 exx
; 0:5BB6 ld   a,(hl)
    lda (zHL0)
; 0:5BB7 and  0f0h
    and #$F0
; 0:5BB9 push af
    pha
    php
; 0:5BBA exx
; 0:5BBB ld   a,(hl)
    lda (zHL1)
; 0:5BBC and  0f0h
    and #$F0
; 0:5BBE exx
; 0:5BBF ld   b,a
    sta zB0
; 0:5BC0 pop  af
    ply
    pla
; 0:5BC1 cp   b
    cmp zB0
; 0:5BC2 jr   z,L_5BC6
    beq z_L_5BC6
; 0:5BC4 add  a,010h
    clc
    adc #$10
z_L_5BC6:
; 0:5BC6 ld   d,a
    sta zD0
; 0:5BC7 ld   a,(hl)
    lda (zHL0)
; 0:5BC8 and  00fh
    and #$0F
; 0:5BCA push af
    pha
    php
; 0:5BCB exx
; 0:5BCC ld   a,(hl)
    lda (zHL1)
; 0:5BCD and  00fh
    and #$0F
; 0:5BCF inc  hl
    inc zL1
    bne m127
    inc zH1
m127:
; 0:5BD0 exx
; 0:5BD1 ld   b,a
    sta zB0
; 0:5BD2 pop  af
    ply
    pla
; 0:5BD3 cp   b
    cmp zB0
; 0:5BD4 jr   z,L_5BD7
    beq z_L_5BD7
; 0:5BD6 inc  a
    inc a
z_L_5BD7:
; 0:5BD7 or   d
    ora zD0
; 0:5BD8 ld   (hl),a
    sta (zHL0)
; 0:5BD9 ld   d,a
    sta zD0
; 0:5BDA inc  hl
    inc zL0
    bne m128
    inc zH0
m128:
; 0:5BDB ld   a,(hl)
    lda (zHL0)
; 0:5BDC and  a
; 0:5BDD push af
    pha
    php
; 0:5BDE exx
; 0:5BDF ld   a,(hl)
    lda (zHL1)
; 0:5BE0 exx
; 0:5BE1 ld   b,a
    sta zB0
; 0:5BE2 pop  af
    ply
    pla
; 0:5BE3 cp   b
    cmp zB0
; 0:5BE4 jr   z,L_5BE7
    beq z_L_5BE7
; 0:5BE6 inc  a
    inc a
z_L_5BE7:
; 0:5BE7 jr   L_5BA0
    bra z_L_5BA0
z_L_5BA0:
; 0:5BA0 ld   (hl),a
    sta (zHL0)
; 0:5BA1 inc  hl
    inc zL0
    bne m129
    inc zH0
m129:
; 0:5BA2 ld   e,a
    sta zE0
; 0:5BA3 ld   a,c
    lda zC0
; 0:5BA4 call palette_set
    jsr palette_set
; 0:5BA7 ld   a,(g_fade_counter)
    lda $24B0
; 0:5BAA and  a
; 0:5BAB ret
    rts
z_palette_fade_in_2_entries_x:
; 0:5B25 call palette_fade_next_entry
    jsr z_palette_fade_next_entry_x
; 0:5B28 call palette_fade_in_entry
    jsr z_palette_fade_in_entry_x
; 0:5B2B call palette_fade_next_entry
    jsr z_palette_fade_next_entry_x
; 0:5B2E jp   palette_fade_in_entry
    bra z_palette_fade_in_entry_x
z_palette_fade_in_entry_x:
; 0:5BAC ld   a,c
    lda zC1
; 0:5BAD exx
; 0:5BAE add  a,a
    asl a
; 0:5BAF ld   hl,g_fade_palette_target
    ldx #<($2520)
    stx zL0
    ldx #>($2520)
    stx zH0
; 0:5BB2 call add_hl_a
    jsr z_add_hl_a
; 0:5BB5 exx
; 0:5BB6 ld   a,(hl)
    lda (zHL1)
; 0:5BB7 and  0f0h
    and #$F0
; 0:5BB9 push af
    pha
    php
; 0:5BBA exx
; 0:5BBB ld   a,(hl)
    lda (zHL0)
; 0:5BBC and  0f0h
    and #$F0
; 0:5BBE exx
; 0:5BBF ld   b,a
    sta zB1
; 0:5BC0 pop  af
    ply
    pla
; 0:5BC1 cp   b
    cmp zB1
; 0:5BC2 jr   z,L_5BC6
    beq z_L_5BC6_x
; 0:5BC4 add  a,010h
    clc
    adc #$10
z_L_5BC6_x:
; 0:5BC6 ld   d,a
    sta zD1
; 0:5BC7 ld   a,(hl)
    lda (zHL1)
; 0:5BC8 and  00fh
    and #$0F
; 0:5BCA push af
    pha
    php
; 0:5BCB exx
; 0:5BCC ld   a,(hl)
    lda (zHL0)
; 0:5BCD and  00fh
    and #$0F
; 0:5BCF inc  hl
    inc zL0
    bne m130
    inc zH0
m130:
; 0:5BD0 exx
; 0:5BD1 ld   b,a
    sta zB1
; 0:5BD2 pop  af
    ply
    pla
; 0:5BD3 cp   b
    cmp zB1
; 0:5BD4 jr   z,L_5BD7
    beq z_L_5BD7_x
; 0:5BD6 inc  a
    inc a
z_L_5BD7_x:
; 0:5BD7 or   d
    ora zD1
; 0:5BD8 ld   (hl),a
    sta (zHL1)
; 0:5BD9 ld   d,a
    sta zD1
; 0:5BDA inc  hl
    inc zL1
    bne m131
    inc zH1
m131:
; 0:5BDB ld   a,(hl)
    lda (zHL1)
; 0:5BDC and  a
; 0:5BDD push af
    pha
    php
; 0:5BDE exx
; 0:5BDF ld   a,(hl)
    lda (zHL0)
; 0:5BE0 exx
; 0:5BE1 ld   b,a
    sta zB1
; 0:5BE2 pop  af
    ply
    pla
; 0:5BE3 cp   b
    cmp zB1
; 0:5BE4 jr   z,L_5BE7
    beq z_L_5BE7_x
; 0:5BE6 inc  a
    inc a
z_L_5BE7_x:
; 0:5BE7 jr   L_5BA0
    bra z_L_5BA0_x
z_L_5BA0_x:
; 0:5BA0 ld   (hl),a
    sta (zHL1)
; 0:5BA1 inc  hl
    inc zL1
    bne m132
    inc zH1
m132:
; 0:5BA2 ld   e,a
    sta zE1
; 0:5BA3 ld   a,c
    lda zC1
; 0:5BA4 call palette_set
    jsr palette_set
; 0:5BA7 ld   a,(g_fade_counter)
    lda $24B0
; 0:5BAA and  a
; 0:5BAB ret
    rts
z_palette_fade_out_2_entries:
; 0:5B31 call palette_fade_next_entry
    jsr z_palette_fade_next_entry
; 0:5B34 call palette_fade_out_entry
    jsr z_palette_fade_out_entry
; 0:5B37 call palette_fade_next_entry
    jsr z_palette_fade_next_entry
; 0:5B3A jp   palette_fade_out_entry
    bra z_palette_fade_out_entry
z_palette_fade_out_entry:
; 0:5B88 ld   a,(hl)
    lda (zHL0)
; 0:5B89 and  0f0h
    and #$F0
; 0:5B8B jr   z,L_5B8F
    beq z_L_5B8F
; 0:5B8D sub  010h
    sec
    sbc #$10
z_L_5B8F:
; 0:5B8F ld   d,a
    sta zD0
; 0:5B90 ld   a,(hl)
    lda (zHL0)
; 0:5B91 and  00fh
    and #$0F
; 0:5B93 jr   z,L_5B96
    beq z_L_5B96
; 0:5B95 dec  a
    dec a
z_L_5B96:
; 0:5B96 or   d
    ora zD0
; 0:5B97 ld   (hl),a
    sta (zHL0)
; 0:5B98 ld   d,a
    sta zD0
; 0:5B99 inc  hl
    inc zL0
    bne m133
    inc zH0
m133:
; 0:5B9A ld   a,(hl)
    lda (zHL0)
; 0:5B9B and  00fh
    and #$0F
; 0:5B9D jr   z,L_5BA0
    bne *+5
    jmp z_L_5BA0
; 0:5B9F dec  a
    dec a
    jmp z_L_5BA0
z_palette_fade_out_2_entries_x:
; 0:5B31 call palette_fade_next_entry
    jsr z_palette_fade_next_entry_x
; 0:5B34 call palette_fade_out_entry
    jsr z_palette_fade_out_entry_x
; 0:5B37 call palette_fade_next_entry
    jsr z_palette_fade_next_entry_x
; 0:5B3A jp   palette_fade_out_entry
    bra z_palette_fade_out_entry_x
z_palette_fade_out_entry_x:
; 0:5B88 ld   a,(hl)
    lda (zHL1)
; 0:5B89 and  0f0h
    and #$F0
; 0:5B8B jr   z,L_5B8F
    beq z_L_5B8F_x
; 0:5B8D sub  010h
    sec
    sbc #$10
z_L_5B8F_x:
; 0:5B8F ld   d,a
    sta zD1
; 0:5B90 ld   a,(hl)
    lda (zHL1)
; 0:5B91 and  00fh
    and #$0F
; 0:5B93 jr   z,L_5B96
    beq z_L_5B96_x
; 0:5B95 dec  a
    dec a
z_L_5B96_x:
; 0:5B96 or   d
    ora zD1
; 0:5B97 ld   (hl),a
    sta (zHL1)
; 0:5B98 ld   d,a
    sta zD1
; 0:5B99 inc  hl
    inc zL1
    bne m134
    inc zH1
m134:
; 0:5B9A ld   a,(hl)
    lda (zHL1)
; 0:5B9B and  00fh
    and #$0F
; 0:5B9D jr   z,L_5BA0
    beq z_L_5BA0_x
; 0:5B9F dec  a
    dec a
    bra z_L_5BA0_x
z_palette_fade_set_target_x:
; 0:5B70 ld   de,g_fade_palette_target
    ldx #<($2520)
    stx zE1
    ldx #>($2520)
    stx zD1
; 0:5B73 ld   bc,00020h
    ldx #<($0020)
    stx zC1
    stz zB1
; 0:5B76 ldir
    jsr n_ldir1
; 0:5B78 ret
    rts
z_palette_fade_next_entry:
; 0:5B79 ld   hl,g_fade_counter
    ldx #<($24B0)
    stx zL0
    ldx #>($24B0)
    stx zH0
; 0:5B7C dec  (hl)
    lda (zHL0)
    dec a
    sta (zHL0)
; 0:5B7D ld   a,(hl)
    lda (zHL0)
; 0:5B7E and  00fh
    and #$0F
; 0:5B80 ld   c,a
    sta zC0
; 0:5B81 add  a,a
    asl a
; 0:5B82 ld   hl,g_fade_palette_now
    ldx #<($2500)
    stx zL0
    ldx #>($2500)
    stx zH0
; 0:5B85 jp   add_hl_a
    jmp z_add_hl_a
z_palette_fade_next_entry_x:
; 0:5B79 ld   hl,g_fade_counter
    ldx #<($24B0)
    stx zL1
    ldx #>($24B0)
    stx zH1
; 0:5B7C dec  (hl)
    lda (zHL1)
    dec a
    sta (zHL1)
; 0:5B7D ld   a,(hl)
    lda (zHL1)
; 0:5B7E and  00fh
    and #$0F
; 0:5B80 ld   c,a
    sta zC1
; 0:5B81 add  a,a
    asl a
; 0:5B82 ld   hl,g_fade_palette_now
    ldx #<($2500)
    stx zL1
    ldx #>($2500)
    stx zH1
; 0:5B85 jp   add_hl_a
    jmp z_add_hl_a_x
z_mem_clear_bc_plus_1:
; 0:5DE9 ld   e,l
    ldx zL0
    stx zE0
; 0:5DEA ld   d,h
    ldx zH0
    stx zD0
; 0:5DEB inc  de
    inc zE0
    bne m135
    inc zD0
m135:
; 0:5DEC ld   (hl),000h
    cla
    sta (zHL0)
; 0:5DEE ldir
    jsr n_ldir0
; 0:5DF0 ret
    rts
z_fill_zero_stride:
; 1:6150 xor  a
    cla
z_L_6151:
; 1:6151 ld   (hl),a
    sta (zHL0)
; 1:6152 add  hl,de
    clc
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
; 1:6153 djnz L_6151
    dec zB0
    bne z_L_6151
; 1:6155 ret
    rts
z_fill_zero_stride_x:
; 1:6150 xor  a
    cla
z_L_6151_x:
; 1:6151 ld   (hl),a
    sta (zHL1)
; 1:6152 add  hl,de
    clc
    sax
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
    sax
; 1:6153 djnz L_6151
    dec zB1
    bne z_L_6151_x
; 1:6155 ret
    rts
z_obj_b_load_part:
; 1:6160 push ix
    ldx zIX+1
    phx
    ldx zIX
    phx
; 1:6162 pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 1:6163 set  5,l
    smb5 zL0
; 1:6165 ex   de,hl
    ldx zL0
    ldy zE0
    stx zE0
    sty zL0
    ldx zH0
    ldy zD0
    stx zD0
    sty zH0
; 1:6166 ldi
    lda (zHL0)
    sta (zDE0)
    inc zL0
    bne m136l
    inc zH0
m136l:
    inc zE0
    bne m136e
    inc zD0
m136e:
    ldx zC0
    bne m136c
    dec zB0
m136c:
    dec zC0
; 1:6168 ldi
    lda (zHL0)
    sta (zDE0)
    inc zL0
    bne m137l
    inc zH0
m137l:
    inc zE0
    bne m137e
    inc zD0
m137e:
    ldx zC0
    bne m137c
    dec zB0
m137c:
    dec zC0
; 1:616A ldi
    lda (zHL0)
    sta (zDE0)
    inc zL0
    bne m138l
    inc zH0
m138l:
    inc zE0
    bne m138e
    inc zD0
m138e:
    ldx zC0
    bne m138c
    dec zB0
m138c:
    dec zC0
; 1:616C ldi
    lda (zHL0)
    sta (zDE0)
    inc zL0
    bne m139l
    inc zH0
m139l:
    inc zE0
    bne m139e
    inc zD0
m139e:
    ldx zC0
    bne m139c
    dec zB0
m139c:
    dec zC0
; 1:616E ldi
    lda (zHL0)
    sta (zDE0)
    inc zL0
    bne m140l
    inc zH0
m140l:
    inc zE0
    bne m140e
    inc zD0
m140e:
    ldx zC0
    bne m140c
    dec zB0
m140c:
    dec zC0
; 1:6170 ldi
    lda (zHL0)
    sta (zDE0)
    inc zL0
    bne m141l
    inc zH0
m141l:
    inc zE0
    bne m141e
    inc zD0
m141e:
    ldx zC0
    bne m141c
    dec zB0
m141c:
    dec zC0
; 1:6172 ldi
    lda (zHL0)
    sta (zDE0)
    inc zL0
    bne m142l
    inc zH0
m142l:
    inc zE0
    bne m142e
    inc zD0
m142e:
    ldx zC0
    bne m142c
    dec zB0
m142c:
    dec zC0
; 1:6174 xor  a
    cla
; 1:6175 ld   (de),a
    sta (zDE0)
; 1:6176 inc  hl
    inc zL0
    bne m143
    inc zH0
m143:
; 1:6177 inc  e
    inc zE0
; 1:6178 ex   de,hl
    ldx zE0
    stx zL0
    ldx zD0
    stx zH0
; 1:6179 ret
    rts
z_obj_b_load_next_part:
; 1:61A3 ex   de,hl
    ldx zL0
    ldy zE0
    stx zE0
    sty zL0
    ldx zH0
    ldy zD0
    stx zD0
    sty zH0
; 1:61A4 ldi
    lda (zHL0)
    sta (zDE0)
    inc zL0
    bne m144l
    inc zH0
m144l:
    inc zE0
    bne m144e
    inc zD0
m144e:
    ldx zC0
    bne m144c
    dec zB0
m144c:
    dec zC0
; 1:61A6 ldi
    lda (zHL0)
    sta (zDE0)
    inc zL0
    bne m145l
    inc zH0
m145l:
    inc zE0
    bne m145e
    inc zD0
m145e:
    ldx zC0
    bne m145c
    dec zB0
m145c:
    dec zC0
; 1:61A8 ldi
    lda (zHL0)
    sta (zDE0)
    inc zL0
    bne m146l
    inc zH0
m146l:
    inc zE0
    bne m146e
    inc zD0
m146e:
    ldx zC0
    bne m146c
    dec zB0
m146c:
    dec zC0
; 1:61AA ldi
    lda (zHL0)
    sta (zDE0)
    inc zL0
    bne m147l
    inc zH0
m147l:
    inc zE0
    bne m147e
    inc zD0
m147e:
    ldx zC0
    bne m147c
    dec zB0
m147c:
    dec zC0
; 1:61AC ldi
    lda (zHL0)
    sta (zDE0)
    inc zL0
    bne m148l
    inc zH0
m148l:
    inc zE0
    bne m148e
    inc zD0
m148e:
    ldx zC0
    bne m148c
    dec zB0
m148c:
    dec zC0
; 1:61AE ldi
    lda (zHL0)
    sta (zDE0)
    inc zL0
    bne m149l
    inc zH0
m149l:
    inc zE0
    bne m149e
    inc zD0
m149e:
    ldx zC0
    bne m149c
    dec zB0
m149c:
    dec zC0
; 1:61B0 ldi
    lda (zHL0)
    sta (zDE0)
    inc zL0
    bne m150l
    inc zH0
m150l:
    inc zE0
    bne m150e
    inc zD0
m150e:
    ldx zC0
    bne m150c
    dec zB0
m150c:
    dec zC0
; 1:61B2 ldi
    lda (zHL0)
    sta (zDE0)
    inc zL0
    bne m151l
    inc zH0
m151l:
    inc zE0
    bne m151e
    inc zD0
m151e:
    ldx zC0
    bne m151c
    dec zB0
m151c:
    dec zC0
; 1:61B4 ex   de,hl
    ldx zE0
    stx zL0
    ldx zD0
    stx zH0
; 1:61B5 ret
    rts
z_objB_flush_pending_parts:
; 1:623C ld   c,(ix+046h)
    ldy #$46
    lda (zIX),y
    sta zC0
; 1:623F ld   a,c
    lda zC0
; 1:6240 or   a
; 1:6241 ret  z
    bne r152
    rts
r152:
; 1:6242 bit  7,c
    tst #$80,zC0
; 1:6244 call nz,objB_part0_flush_if_visible
    beq r153
    jsr z_objB_part0_flush_if_visible
r153:
; 1:6247 bit  6,c
    tst #$40,zC0
; 1:6249 call nz,objB_part1_flush_if_visible
    beq r154
    jsr z_objB_part1_flush_if_visible
r154:
; 1:624C bit  5,c
    tst #$20,zC0
; 1:624E call nz,objB_part2_flush_if_visible
    beq r155
    jsr z_objB_part2_flush_if_visible
r155:
; 1:6251 bit  4,c
    tst #$10,zC0
; 1:6253 call nz,objB_part3_flush_if_visible
    beq r156
    jsr z_objB_part3_flush_if_visible
r156:
; 1:6256 scf
; 1:6257 ret
    rts
z_objB_part0_flush_if_visible:
; 1:6258 ld   a,(ix+003h)
    ldy #$03
    lda (zIX),y
; 1:625B add  a,(ix+021h)
    ldy #$21
    clc
    adc (zIX),y
; 1:625E add  a,(ix+023h)
    ldy #$23
    clc
    adc (zIX),y
; 1:6261 cp   0d0h
    cmp #$D0
; 1:6263 ccf
; 1:6264 ret  c
    bcc r157
    rts
r157:
; 1:6265 sub  (ix+023h)
    sec
    sbc (zIX),y
; 1:6268 add  a,020h
    clc
    adc #$20
; 1:626A cp   0e8h
    cmp #$E8
; 1:626C ccf
; 1:626D ret  c
    bcc r158
    rts
r158:
; 1:626E set  7,(ix+020h)
    ldy #$20
    lda (zIX),y
    ora #$80
    sta (zIX),y
; 1:6272 res  7,(ix+046h)
    ldy #$46
    lda (zIX),y
    and #$7F
    sta (zIX),y
; 1:6276 ret
    rts
z_objB_part1_flush_if_visible:
; 1:6277 ld   a,(ix+003h)
    ldy #$03
    lda (zIX),y
; 1:627A add  a,(ix+029h)
    ldy #$29
    clc
    adc (zIX),y
; 1:627D add  a,(ix+02bh)
    ldy #$2B
    clc
    adc (zIX),y
; 1:6280 cp   0d0h
    cmp #$D0
; 1:6282 ccf
; 1:6283 ret  c
    bcc r159
    rts
r159:
; 1:6284 sub  (ix+02bh)
    sec
    sbc (zIX),y
; 1:6287 add  a,020h
    clc
    adc #$20
; 1:6289 cp   0e8h
    cmp #$E8
; 1:628B ccf
; 1:628C ret  c
    bcc r160
    rts
r160:
; 1:628D set  7,(ix+028h)
    ldy #$28
    lda (zIX),y
    ora #$80
    sta (zIX),y
; 1:6291 res  6,(ix+046h)
    ldy #$46
    lda (zIX),y
    and #$BF
    sta (zIX),y
; 1:6295 ret
    rts
z_objB_part2_flush_if_visible:
; 1:6296 ld   a,(ix+003h)
    ldy #$03
    lda (zIX),y
; 1:6299 add  a,(ix+031h)
    ldy #$31
    clc
    adc (zIX),y
; 1:629C add  a,(ix+033h)
    ldy #$33
    clc
    adc (zIX),y
; 1:629F cp   0d0h
    cmp #$D0
; 1:62A1 ccf
; 1:62A2 ret  c
    bcc r161
    rts
r161:
; 1:62A3 sub  (ix+033h)
    sec
    sbc (zIX),y
; 1:62A6 add  a,020h
    clc
    adc #$20
; 1:62A8 cp   0e8h
    cmp #$E8
; 1:62AA ccf
; 1:62AB ret  c
    bcc r162
    rts
r162:
; 1:62AC set  7,(ix+030h)
    ldy #$30
    lda (zIX),y
    ora #$80
    sta (zIX),y
; 1:62B0 res  5,(ix+046h)
    ldy #$46
    lda (zIX),y
    and #$DF
    sta (zIX),y
; 1:62B4 ret
    rts
z_objB_part3_flush_if_visible:
; 1:62B5 ld   a,(ix+003h)
    ldy #$03
    lda (zIX),y
; 1:62B8 add  a,(ix+039h)
    ldy #$39
    clc
    adc (zIX),y
; 1:62BB add  a,(ix+03bh)
    ldy #$3B
    clc
    adc (zIX),y
; 1:62BE cp   0d0h
    cmp #$D0
; 1:62C0 ccf
; 1:62C1 ret  c
    bcc r163
    rts
r163:
; 1:62C2 sub  (ix+03bh)
    sec
    sbc (zIX),y
; 1:62C5 add  a,020h
    clc
    adc #$20
; 1:62C7 cp   0e8h
    cmp #$E8
; 1:62C9 ccf
; 1:62CA ret  c
    bcc r164
    rts
r164:
; 1:62CB set  7,(ix+038h)
    ldy #$38
    lda (zIX),y
    ora #$80
    sta (zIX),y
; 1:62CF res  4,(ix+046h)
    ldy #$46
    lda (zIX),y
    and #$EF
    sta (zIX),y
; 1:62D3 ret
    rts
z_demo_start:
; 1:6333 ld   hl,g_flags
    ldx #<($2302)
    stx zL0
    ldx #>($2302)
    stx zH0
; 1:6336 set  0,(hl)
    lda (zHL0)
    ora #$01
    sta (zHL0)
; 1:6338 xor  a
    cla
; 1:6339 ld   (g_demo_caption_flag),a
    sta $233C
; 1:633C call init_new_game_vars
    jsr z_init_new_game_vars
; 1:633F ld   hl,g_demo_index
    ldx #<($230B)
    stx zL0
    ldx #>($230B)
    stx zH0
; 1:6342 ld   a,(hl)
    lda (zHL0)
; 1:6343 inc  (hl)
    sax
    lda (zHL0)
    inc a
    sta (zHL0)
    sax
; 1:6344 cp   002h
    cmp #$02
; 1:6346 jr   c,L_634A
    bcc z_L_634A
; 1:6348 ld   (hl),000h
    sax
    cla
    sta (zHL0)
    sax
z_L_634A:
; 1:634A ld   b,a
    sta zB0
; 1:634B add  a,a
    asl a
; 1:634C add  a,a
    asl a
; 1:634D add  a,b
    clc
    adc zB0
; 1:634E ld   hl,tbl_demo_start_records
    ldx #<(d_tbl_demo_start_records)
    stx zL0
    ldx #>(d_tbl_demo_start_records)
    stx zH0
; 1:6351 call add_hl_a
    jsr z_add_hl_a
; 1:6354 ld   a,(hl)
    lda (zHL0)
; 1:6355 ld   (g_restart_area),a
    sta $2586
; 1:6358 ld   (g_area),a
    sta $2580
; 1:635B push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 1:635C call area_info_lookup
    jsr z_area_info_lookup
; 1:635F call area_info_store
    jsr z_area_info_store
; 1:6362 pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 1:6363 inc  hl
    inc zL0
    bne m165
    inc zH0
m165:
; 1:6364 ld   e,(hl)
    lda (zHL0)
    sta zE0
; 1:6365 ld   d,000h
    stz zD0
; 1:6367 ld   (g_restart_pos),de
    ldx zE0
    stx $2587
    ldx zD0
    stx $2587+1
; 1:636B inc  hl
    inc zL0
    bne m166
    inc zH0
m166:
; 1:636C ld   a,(hl)
    lda (zHL0)
; 1:636D ld   (g_weapon),a
    sta $2640
; 1:6370 ld   a,(g_demo_index)
    lda $230B
; 1:6373 and  a
; 1:6374 jr   z,L_6382
    beq z_L_6382
; 1:6376 inc  hl
    inc zL0
    bne m167
    inc zH0
m167:
; 1:6377 ld   a,(hl)
    lda (zHL0)
; 1:6378 ld   (g_item_speed_lv),a
    sta $2650
; 1:637B inc  hl
    inc zL0
    bne m168
    inc zH0
m168:
; 1:637C ld   a,(hl)
    lda (zHL0)
; 1:637D ld   (g_area_map_uses),a
    sta $2674
; 1:6380 jr   L_638F
    bra z_L_638F
z_L_6382:
; 1:6382 ld   hl,g_item_speed_lv
    ldx #<($2650)
    stx zL0
    ldx #>($2650)
    stx zH0
; 1:6385 ld   de,g_item_speed_lv_1
    ldx #<($2651)
    stx zE0
    ldx #>($2651)
    stx zD0
; 1:6388 ld   (hl),001h
    lda #$01
    sta (zHL0)
; 1:638A ld   bc,0009fh
    ldx #<($009F)
    stx zC0
    stz zB0
; 1:638D ldir
    jsr n_ldir0
z_L_638F:
; 1:638F call demo_give_full_shot_power
    jsr z_demo_give_full_shot_power
; 1:6392 call play_area_setup
    jsr q_play_area_setup
; 1:6395 ld   hl,00100h
    stz zL0
    ldx #>($0100)
    stx zH0
; 1:6398 ld   (g_demo_record_no),hl
    ldx zL0
    stx $230D
    ldx zH0
    stx $230D+1
; 1:639B xor  a
    cla
; 1:639C ld   (g_demo_caption_index),a
    sta $25DB
; 1:639F ld   hl,00000h
    stz zL0
    stz zH0
; 1:63A2 ld   (g_rnd_counter),hl
    ldx zL0
    stx $25C0
    ldx zH0
    stx $25C0+1
; 1:63A5 xor  a
    cla
; 1:63A6 ld   (g_rnd_value),a
    sta $25BF
; 1:63A9 inc  a
    inc a
; 1:63AA ld   (g_play_active),a
    sta $2363
; 1:63AD ret
    rts
z_demo_give_full_shot_power:
; 1:63BB ld   a,028h
    lda #$28
; 1:63BD ld   (g_powerup_currency),a
    sta $2645
; 1:63C0 ld   a,003h
    lda #$03
; 1:63C2 ld   (g_shot_power),a
    sta $265C
; 1:63C5 ld   (g_cheat_autofire),a
    sta $25E1
; 1:63C8 jp   shot_power_apply
    jmp z_shot_power_apply
z_demo_play_update:
; 1:63CB ld   a,(g_demo_end_wait)
    lda $233B
; 1:63CE or   a
; 1:63CF ret  nz
    beq r169
    rts
r169:
; 1:63D0 ld   a,07fh
    lda #$7F
; 1:63D2 ld   (g_player_hp),a
    sta $2634
; 1:63D5 call play_update
    jsr q_play_update
; 1:63D8 ret
    rts
z_demo_input_step:
; 1:63D9 ld   hl,g_demo_end_wait
    ldx #<($233B)
    stx zL0
    ldx #>($233B)
    stx zH0
; 1:63DC ld   a,(hl)
    lda (zHL0)
; 1:63DD or   a
; 1:63DE jr   z,L_63EB
    beq z_L_63EB
; 1:63E0 dec  (hl)
    lda (zHL0)
    dec a
    sta (zHL0)
; 1:63E1 jr   z,L_6422
    beq z_L_6422
; 1:63E3 xor  a
    cla
; 1:63E4 ld   (g_fkey123_pressed),a
    sta $2308
; 1:63E7 ld   (g_row7_pressed),a
    sta $2324
; 1:63EA ret
    rts
z_L_63EB:
; 1:63EB ld   a,00eh
; 1:63ED call set_bank_8000
; 1:63F0 call demo_input_read
    jsr z_demo_input_read
; 1:63F3 jp   map_banks_1_2_C10C
    rts
z_L_6422:
; 1:6422 xor  a
    cla
; 1:6423 ld   (g_play_active),a
    sta $2363
; 1:6426 ld   hl,g_flags
    ldx #<($2302)
    stx zL0
    ldx #>($2302)
    stx zH0
; 1:6429 res  0,(hl)
    lda (zHL0)
    and #$FE
    sta (zHL0)
; 1:642B ret
    rts
z_demo_input_read:
; 1:63F6 xor  a
    cla
; 1:63F7 ld   (g_fkey123_pressed),a
    sta $2308
; 1:63FA ld   (g_row7_pressed),a
    sta $2324
; 1:63FD ld   hl,g_countdown
    ldx #<($230E)
    stx zL0
    ldx #>($230E)
    stx zH0
; 1:6400 dec  (hl)
    lda (zHL0)
    dec a
    sta (zHL0)
; 1:6401 jr   nz,L_640A
    bne z_L_640A
; 1:6403 dec  hl
    ldx zL0
    bne m170
    dec zH0
m170:
    dec zL0
; 1:6404 inc  (hl)
    lda (zHL0)
    inc a
    sta (zHL0)
; 1:6405 call demo_stream_get_record
    jsr z_demo_stream_get_record
; 1:6408 inc  hl
    inc zL0
    bne m171
    inc zH0
m171:
; 1:6409 ld   (hl),d
    lda zD0
    sta (zHL0)
z_L_640A:
; 1:640A dec  hl
    ldx zL0
    bne m172
    dec zH0
m172:
    dec zL0
; 1:640B call demo_stream_get_record
    jsr z_demo_stream_get_record
; 1:640E ld   a,e
    lda zE0
; 1:640F bit  7,a
    bit #$80
; 1:6411 jp   z,input_update_from_a
    bne *+5
    jmp z_input_update_from_a
; 1:6414 cp   0feh
    cmp #$FE
; 1:6416 jr   c,L_6443
    bcc z_L_6443
; 1:6418 cp   0ffh
    cmp #$FF
; 1:641A jr   nz,L_6454
    bne z_L_6454
; 1:641C ld   a,00fh
    lda #$0F
; 1:641E ld   (g_demo_end_wait),a
    sta $233B
; 1:6421 ret
    rts
z_L_6443:
; 1:6443 res  7,a
    and #$7F
; 1:6445 ld   b,a
    sta zB0
; 1:6446 and  01ch
    and #$1C
; 1:6448 rrca
    lsr a
    bcc m173
    ora #$80
m173:
; 1:6449 rrca
    lsr a
    bcc m174
    ora #$80
m174:
; 1:644A ld   (g_fkey123_pressed),a
    sta $2308
; 1:644D ld   a,b
    lda zB0
; 1:644E and  003h
    and #$03
; 1:6450 ld   (g_row7_pressed),a
    sta $2324
; 1:6453 ret
    rts
z_L_6454:
; 1:6454 ld   a,02eh
    lda #$2E
; 1:6456 call sound_request
    jsr sound_request
; 1:6459 ld   a,(g_demo_index)
    lda $230B
; 1:645C ld   de,tbl_demo_caption_pos_ptr
    ldx #<(d_tbl_demo_caption_pos_ptr)
    stx zE0
    ldx #>(d_tbl_demo_caption_pos_ptr)
    stx zD0
; 1:645F call read_word_table_de
    jsr z_read_word_table_de
; 1:6462 ld   hl,g_demo_caption_index
    ldx #<($25DB)
    stx zL0
    ldx #>($25DB)
    stx zH0
; 1:6465 ld   a,(hl)
    lda (zHL0)
; 1:6466 inc  (hl)
    sax
    lda (zHL0)
    inc a
    sta (zHL0)
    sax
; 1:6467 ld   b,a
    sta zB0
; 1:6468 add  a,a
    asl a
; 1:6469 add  a,b
    clc
    adc zB0
; 1:646A call add_de_a
    jsr z_add_de_a
; 1:646D ex   de,hl
    ldx zE0
    stx zL0
    ldx zD0
    stx zH0
; 1:646E ld   a,(hl)
    lda (zHL0)
; 1:646F inc  hl
    inc zL0
    bne m175
    inc zH0
m175:
; 1:6470 ld   d,(hl)
    sax
    lda (zHL0)
    sta zD0
    sax
; 1:6471 inc  hl
    inc zL0
    bne m176
    inc zH0
m176:
; 1:6472 ld   e,(hl)
    sax
    lda (zHL0)
    sta zE0
    sax
; 1:6473 call demo_show_caption
    jsr z_demo_show_caption
; 1:6476 jp   load_group_tile_sets
    rts
z_demo_stream_get_record:
; 1:6432 ld   b,(hl)
    lda (zHL0)
    sta zB0
; 1:6433 push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 1:6434 ld   a,(g_demo_index)
    lda $230B
; 1:6437 ld de,demo_ptrs
    ldx #<(d_demo_ptrs)
    stx zE0
    ldx #>(d_demo_ptrs)
    stx zD0
; 1:643A call read_word_table_de
    jsr z_read_word_table_de
; 1:643D ld   a,b
    lda zB0
; 1:643E call read_word_table_de
    jsr z_read_word_table_de
; 1:6441 pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 1:6442 ret
    rts
z_demo_show_caption:
; 1:6479 push de
    ldx zD0
    phx
    ldx zE0
    phx
; 1:6479 ld hl,tbl_demo_caption_ptr
    ldx #<(d_tbl_demo_caption_ptr)
    stx zL0
    ldx #>(d_tbl_demo_caption_ptr)
    stx zH0
; 1:6479 call read_word_table_hl
    jsr z_read_word_table_hl
; 1:6479 pop de
    plx
    stx zE0
    plx
    stx zD0
; 1:6479 jp demo_caption
    jmp q_demo_caption
z_area_change:
; 1:64CB ld   hl,g_restart_flag
    ldx #<($2585)
    stx zL0
    ldx #>($2585)
    stx zH0
; 1:64CE res  7,(hl)
    lda (zHL0)
    and #$7F
    sta (zHL0)
; 1:64D0 ld   a,(g_restart_area)
    lda $2586
; 1:64D3 ld   (g_area),a
    sta $2580
; 1:64D6 call area_info_lookup
    jsr z_area_info_lookup
; 1:64D9 ex   af,af'
    sta zA2
; 1:64DA ld   a,(g_stage)
    lda $2581
; 1:64DD cp   d
    cmp zD0
; 1:64DE jr   nz,L_64F4
    bne z_L_64F4
; 1:64E0 ld   a,(g_area_group)
    lda $2582
; 1:64E3 cp   e
    cmp zE0
; 1:64E4 jr   nz,L_64ED
    bne z_L_64ED
; 1:64E6 ex   af,af'
    lda zA2
; 1:64E7 call area_info_store
    jsr z_area_info_store
; 1:64EA jp   area_load_keep_tiles
    jmp q_area_load_keep_tiles
z_L_64ED:
; 1:64ED ex   af,af'
    lda zA2
; 1:64EE call area_info_store
    jsr z_area_info_store
; 1:64F1 jp   area_load_tiles_and_bgm
    jmp q_area_load_tiles_and_bgm
z_L_64F4:
; 1:64F4 ex   af,af'
    lda zA2
; 1:64F5 call area_info_store
    jsr z_area_info_store
; 1:64F8 ld   hl,g_stage_change_count
    ldx #<($2372)
    stx zL0
    ldx #>($2372)
    stx zH0
; 1:64FB ld   a,(hl)
    lda (zHL0)
; 1:64FC cp   00ah
    cmp #$0A
; 1:64FE jr   nc,L_6501
    bcs z_L_6501
; 1:6500 inc  (hl)
    lda (zHL0)
    inc a
    sta (zHL0)
z_L_6501:
; 1:6501 ld   a,008h
    lda #$08
; 1:6503 jp   set_state
    jmp z_set_state
z_area_info_store:
; 1:65AE ld   (g_column),a
    sta $2583
; 1:65B1 ld   a,d
    lda zD0
; 1:65B2 ld   (g_stage),a
    sta $2581
; 1:65B5 ld   (g_stage_copy),a
    sta $2361
; 1:65B8 ld   a,e
    lda zE0
; 1:65B9 ld   (g_area_group),a
    sta $2582
; 1:65BC ret
    rts
z_area_info_lookup:
; 1:65BD ld   de,tbl_area_info
    ldx #<(d_tbl_area_info)
    stx zE0
    ldx #>(d_tbl_area_info)
    stx zD0
; 1:65C0 ld   l,a
    sta zL0
; 1:65C1 add  a,a
    asl a
; 1:65C2 add  a,l
    clc
    adc zL0
; 1:65C3 ld   l,a
    sta zL0
; 1:65C4 ld   h,000h
    stz zH0
; 1:65C6 add  hl,de
    clc
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
; 1:65C7 ld   d,(hl)
    lda (zHL0)
    sta zD0
; 1:65C8 inc  hl
    inc zL0
    bne m177
    inc zH0
m177:
; 1:65C9 ld   e,(hl)
    lda (zHL0)
    sta zE0
; 1:65CA inc  hl
    inc zL0
    bne m178
    inc zH0
m178:
; 1:65CB ld   a,(hl)
    lda (zHL0)
; 1:65CC ret
    rts
z_restart_set_stage_start:
; 1:65CD ld   (g_stage),a
    sta $2581
; 1:65D0 ld   a,001h
    lda #$01
; 1:65D2 ld   (g_column),a
    sta $2583
; 1:65D5 call area_from_stage_column
    jsr z_area_from_stage_column
; 1:65D8 ld   (g_restart_area),a
    sta $2586
; 1:65DB ld   a,080h
    lda #$80
; 1:65DD ld   (g_restart_x),a
    sta $258A
; 1:65E0 ld   (g_restart_flag),a
    sta $2585
; 1:65E3 ld   a,090h
    lda #$90
; 1:65E5 ld   (g_restart_y),a
    sta $2589
; 1:65E8 xor  a
    cla
; 1:65E9 ld   (g_restart_height),a
    sta $258B
; 1:65EC ld   hl,0001fh
    ldx #<($001F)
    stx zL0
    stz zH0
; 1:65EF ld   (g_restart_pos),hl
    ldx zL0
    stx $2587
    ldx zH0
    stx $2587+1
; 1:65F2 ret
    rts
z_area_from_stage_column:
; 1:65F3 ld   a,(g_column)
    lda $2583
; 1:65F6 cp   003h
    cmp #$03
; 1:65F8 jr   c,L_65FC
    bcc z_L_65FC
; 1:65FA ld   a,002h
    php
    lda #$02
    plp
z_L_65FC:
; 1:65FC jr   nz,L_65FF
    bne z_L_65FF
; 1:65FE xor  a
    cla
z_L_65FF:
; 1:65FF ld   c,a
    sta zC0
; 1:6600 ld   a,(g_stage)
    lda $2581
; 1:6603 dec  a
    dec a
; 1:6604 ld   b,a
    sta zB0
; 1:6605 add  a,a
    asl a
; 1:6606 add  a,b
    clc
    adc zB0
; 1:6607 add  a,c
    clc
    adc zC0
; 1:6608 ret
    rts
z_play_latch_destroy_freeze_requests:
; 1:6654 ld   hl,g_area_start_timer
    ldx #<($25D0)
    stx zL0
    ldx #>($25D0)
    stx zH0
; 1:6657 ld   a,(hl)
    lda (zHL0)
; 1:6658 or   a
; 1:6659 call nz,area_start_timer_dec
    beq r179
    jsr z_area_start_timer_dec
r179:
; 1:665C xor  a
    cla
; 1:665D ld   (g_screen_clear_now),a
    sta $2657
; 1:6660 ld   (g_scroll_freeze),a
    sta $2384
; 1:6663 call mass_destroy_latch
    jsr z_mass_destroy_latch
; 1:6666 call scroll_freeze_latch
    jsr z_scroll_freeze_latch
; 1:6669 ret
    rts
z_area_start_timer_dec:
; 1:666A cp   001h
; 1:666C dec  (hl)
    lda (zHL0)
    dec a
    sta (zHL0)
; 1:666D ret
    rts
z_mass_destroy_latch:
; 1:666E ld   a,(g_mass_destroy_req)
    lda $24B8
; 1:6671 or   a
; 1:6672 ret  z
    bne r180
    rts
r180:
; 1:6673 ld   (g_screen_clear_now),a
    sta $2657
; 1:6676 xor  a
    cla
; 1:6677 ld   (g_mass_destroy_req),a
    sta $24B8
; 1:667A ld   a,021h
    lda #$21
; 1:667C jp   sound_request_filtered
    jmp sound_request_filtered
z_scroll_freeze_latch:
; 1:667F ld   a,(g_scroll_freeze_req)
    lda $24B9
; 1:6682 or   a
; 1:6683 ret  z
    bne r181
    rts
r181:
; 1:6684 ld   (g_scroll_freeze),a
    sta $2384
; 1:6687 xor  a
    cla
; 1:6688 ld   (g_scroll_delta),a
    sta $2488
; 1:668B ret
    rts
z_boot_logo_setup:
; 1:668C call screen_disable
    jsr q_screen_disable
; 1:668F call sprites_disable
; 1:6692 call hide_all_sprites
    jsr q_hide_all_sprites
; 1:6695 call palette_load_default_list
    jsr z_palette_load_default_list
; 1:6698 ld   hl,palette_boot_logo
    ldx #<(d_palette_boot_logo)
    stx zL0
    ldx #>(d_palette_boot_logo)
    stx zH0
; 1:669B call palette_load_list
    jsr palette_load_list
; 1:669E ld   bc,00007h
    ldx #<($0007)
    stx zC0
    stz zB0
; 1:66A1 call WRTVDP
    jsr q_WRTVDP
; 1:66A4 ld   b,00fh
    ldx #$0F
    stx zB0
; 1:66A6 ld   c,007h
    ldx #$07
    stx zC0
; 1:66A8 call WRTVDP
    jsr q_WRTVDP
; 1:66AB ld   hl,02840h
    ldx #<($2840)
    stx zL0
    ldx #>($2840)
    stx zH0
; 1:66AE ld   bc,0a848h
    ldx #<($A848)
    stx zC0
    ldx #>($A848)
    stx zB0
; 1:66B1 ld   a,0ffh
    lda #$FF
; 1:66B3 ld   d,001h
    ldx #$01
    stx zD0
; 1:66B5 call vdp_fill_rect
    jsr q_vdp_fill_rect
; 1:66B8 xor  a
    cla
; 1:66B9 ld   h,a
    sta zH0
; 1:66BA ld   l,a
    sta zL0
; 1:66BB ld   d,a
    sta zD0
; 1:66BC ld   b,a
    sta zB0
; 1:66BD ld   c,a
    sta zC0
; 1:66BE dec  a
    dec a
; 1:66BF call vdp_fill_rect
    jsr q_vdp_fill_rect
; 1:66C2 ld   a,009h
; 1:66C4 call set_bank_A000
; 1:66C7 call boot_logo_draw
    jsr q_boot_logo_draw
; 1:66CA ld   a,003h
; 1:66CC call set_bank_A000
; 1:66CF call screen_enable
    jsr q_screen_enable
; 1:66D2 ld   hl,g_boot_logo_timer
    ldx #<($2380)
    stx zL0
    ldx #>($2380)
    stx zH0
; 1:66D5 ld   (hl),03ch
    lda #$3C
    sta (zHL0)
; 1:66D7 inc  hl
    inc zL0
    bne m182
    inc zH0
m182:
; 1:66D8 ld   (hl),031h
    lda #$31
    sta (zHL0)
; 1:66DA inc  hl
    inc zL0
    bne m183
    inc zH0
m183:
; 1:66DB ld   (hl),000h
    cla
    sta (zHL0)
; 1:66DD ret
    rts
z_boot_logo_reveal_step:
; 1:66EE ld   hl,g_boot_logo_timer
    ldx #<($2380)
    stx zL0
    ldx #>($2380)
    stx zH0
; 1:66F1 dec  (hl)
    lda (zHL0)
    dec a
    sta (zHL0)
; 1:66F2 ld   a,(hl)
; 1:66F3 inc  hl
    inc zL0
    bne m184
    inc zH0
m184:
; 1:66F4 dec  (hl)
    lda (zHL0)
    dec a
    sta (zHL0)
; 1:66F5 jr   nz,L_66FD
    bne z_L_66FD
; 1:66F7 ld   a,001h
    lda #$01
; 1:66F9 ld   (g_boot_logo_done),a
    sta $2382
; 1:66FC ret
    rts
z_L_66FD:
; 1:66FD ld   a,031h
    lda #$31
; 1:66FF sub  (hl)
    sec
    sbc (zHL0)
; 1:6700 ld   c,a
    sta zC0
; 1:6701 ld   b,0a8h
    ldx #$A8
    stx zB0
; 1:6703 ld   hl,02840h
    ldx #<($2840)
    stx zL0
    ldx #>($2840)
    stx zH0
; 1:6706 ld   de,02840h
    ldx #<($2840)
    stx zE0
    ldx #>($2840)
    stx zD0
; 1:6709 ld   a,001h
    lda #$01
; 1:670B jp   vdp_copy_rect
    jmp q_vdp_copy_rect
z_enemyA_update_slots:
; 1:681C ld   ix,g_enemyA
    ldx #<($3400)
    stx zIX
    ldx #>($3400)
    stx zIX+1
; 1:6820 ld   b,00ah
    ldx #$0A
    stx zB0
z_L_6822:
; 1:6822 ld   a,(ix+000h)
    lda (zIX)
; 1:6825 and  a
; 1:6826 jr   z,L_685A
    beq z_L_685A
; 1:6828 push bc
    ldx zB0
    phx
    ldx zC0
    phx
; 1:6829 ld   a,(g_screen_clear_now)
    lda $2657
; 1:682C and  a
; 1:682D call nz,obj_screen_clear_convert
    beq r185
    jsr z_obj_screen_clear_convert
r185:
; 1:6830 push ix
    ldx zIX+1
    phx
    ldx zIX
    phx
; 1:6832 call enemyA_dispatch
    jsr z_enemyA_dispatch
; 1:6835 pop  ix
    plx
    stx zIX
    plx
    stx zIX+1
; 1:6837 bit  0,(ix+00bh)
    ldy #$0B
    lda (zIX),y
    and #$01
; 1:683B call nz,obj_apply_accel
    beq r186
    jsr z_obj_apply_accel
r186:
; 1:683E bit  0,(ix+006h)
    ldy #$06
    lda (zIX),y
    and #$01
; 1:6842 call nz,obj_apply_velocity
    beq r187
    jsr z_obj_apply_velocity
r187:
; 1:6845 call obj_update_colors
    jsr z_obj_update_colors
; 1:6848 bit  0,(ix+068h)
    ldy #$68
    lda (zIX),y
    and #$01
; 1:684C call nz,obj_copy_pos_to_prev_slot
    beq r188
    jsr z_obj_copy_pos_to_prev_slot
r188:
; 1:684F ld   a,(ix+013h)
    ldy #$13
    lda (zIX),y
; 1:6852 and  a
; 1:6853 call nz,enemyA_on_hit
    beq r189
    jsr z_enemyA_on_hit
r189:
; 1:6856 call obj_free_if_offscreen
    jsr z_obj_free_if_offscreen
; 1:6859 pop  bc
    plx
    stx zC0
    plx
    stx zB0
z_L_685A:
; 1:685A ld   de,00080h
    ldx #<($0080)
    stx zE0
    stz zD0
; 1:685D add  ix,de
    clc
    lda zIX
    adc zE0
    sta zIX
    lda zIX+1
    adc zD0
    sta zIX+1
; 1:685F djnz L_6822
    dec zB0
    bne z_L_6822
; 1:6861 ret
    rts
z_obj_copy_pos_to_prev_slot:
; 1:6862 push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 1:6862 push de
    ldx zD0
    phx
    ldx zE0
    phx
; 1:6862 push ix
    ldx zIX+1
    phx
    ldx zIX
    phx
; 1:6862 pop hl
    plx
    stx zL0
    plx
    stx zH0
; 1:6862 ld de,0ff83h
    ldx #<($FF83)
    stx zE0
    ldx #>($FF83)
    stx zD0
; 1:6862 add hl,de
    clc
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
; 1:6862 ld a,(ix+003h)
    ldy #$03
    lda (zIX),y
; 1:6862 ld (hl),a
    sta (zHL0)
; 1:6862 inc l
    inc zL0
; 1:6862 inc l
    inc zL0
; 1:6862 ld a,(ix+005h)
    ldy #$05
    lda (zIX),y
; 1:6862 ld (hl),a
    sta (zHL0)
; 1:6862 pop de
    plx
    plx
; 1:6862 pop hl
    plx
    plx
; 1:6862 ret
    rts
z_enemyA_dispatch:
; 1:686F ld   a,(ix+000h)
    lda (zIX)
; 1:6872 dec  a
    dec a
; 1:6873 call jump_inline_table
    asl a
    tax
    jmp (t_1_6873,x)
z_obj_apply_accel:
; 1:68F7 ld   e,(ix+00ch)
    ldy #$0C
    lda (zIX),y
    sta zE0
; 1:68FA ld   d,(ix+00dh)
    ldy #$0D
    lda (zIX),y
    sta zD0
; 1:68FD ld   l,(ix+007h)
    ldy #$07
    lda (zIX),y
    sta zL0
; 1:6900 ld   h,(ix+008h)
    ldy #$08
    lda (zIX),y
    sta zH0
; 1:6903 add  hl,de
    clc
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
; 1:6904 ld   (ix+007h),l
    ldy #$07
    lda zL0
    sta (zIX),y
; 1:6907 ld   (ix+008h),h
    ldy #$08
    lda zH0
    sta (zIX),y
; 1:690A ld   e,(ix+00eh)
    ldy #$0E
    lda (zIX),y
    sta zE0
; 1:690D ld   d,(ix+00fh)
    ldy #$0F
    lda (zIX),y
    sta zD0
; 1:6910 ld   l,(ix+009h)
    ldy #$09
    lda (zIX),y
    sta zL0
; 1:6913 ld   h,(ix+00ah)
    ldy #$0A
    lda (zIX),y
    sta zH0
; 1:6916 add  hl,de
    clc
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
; 1:6917 ld   (ix+009h),l
    ldy #$09
    lda zL0
    sta (zIX),y
; 1:691A ld   (ix+00ah),h
    ldy #$0A
    lda zH0
    sta (zIX),y
; 1:691D ret
    rts
z_obj_apply_velocity:
; 1:691E ld   e,(ix+007h)
    ldy #$07
    lda (zIX),y
    sta zE0
; 1:6921 ld   d,(ix+008h)
    ldy #$08
    lda (zIX),y
    sta zD0
; 1:6924 ld   l,(ix+002h)
    ldy #$02
    lda (zIX),y
    sta zL0
; 1:6927 ld   h,(ix+003h)
    ldy #$03
    lda (zIX),y
    sta zH0
; 1:692A add  hl,de
    clc
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
; 1:692B ld   (ix+002h),l
    ldy #$02
    lda zL0
    sta (zIX),y
; 1:692E ld   (ix+003h),h
    ldy #$03
    lda zH0
    sta (zIX),y
; 1:6931 ld   e,(ix+009h)
    ldy #$09
    lda (zIX),y
    sta zE0
; 1:6934 ld   d,(ix+00ah)
    ldy #$0A
    lda (zIX),y
    sta zD0
; 1:6937 ld   l,(ix+004h)
    ldy #$04
    lda (zIX),y
    sta zL0
; 1:693A ld   h,(ix+005h)
    ldy #$05
    lda (zIX),y
    sta zH0
; 1:693D add  hl,de
    clc
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
; 1:693E ld   (ix+004h),l
    ldy #$04
    lda zL0
    sta (zIX),y
; 1:6941 ld   (ix+005h),h
    ldy #$05
    lda zH0
    sta (zIX),y
; 1:6944 ret
    rts
z_enemyA_on_hit:
; 1:6945 call obj_apply_damage
    jsr z_obj_apply_damage
; 1:6948 ret  nc
    bcs r190
    rts
r190:
; 1:6949 ld   a,(ix+000h)
    lda (zIX)
; 1:694C cp   01bh
    cmp #$1B
; 1:694E jr   nc,L_695E
    bcs z_L_695E
; 1:6950 add  a,a
    asl a
; 1:6951 ld   hl,tbl_score_by_type
    ldx #<(d_tbl_score_by_type)
    stx zL0
    ldx #>(d_tbl_score_by_type)
    stx zH0
; 1:6954 call add_hl_a
    jsr z_add_hl_a
; 1:6957 ld   e,(hl)
    sax
    lda (zHL0)
    sta zE0
    sax
; 1:6958 inc  hl
    inc zL0
    bne m191
    inc zH0
m191:
; 1:6959 ld   d,(hl)
    sax
    lda (zHL0)
    sta zD0
    sax
; 1:695A ex   de,hl
    ldx zE0
    stx zL0
    ldx zD0
    stx zH0
; 1:695B call add_score
    jsr z_add_score
z_L_695E:
; 1:695E ld   a,(ix+000h)
    lda (zIX)
; 1:6961 cp   001h
    cmp #$01
; 1:6963 ld   b,001h
    php
    ldx #$01
    stx zB0
    plp
; 1:6965 jr   z,L_697E
    beq z_L_697E
; 1:6967 cp   00eh
    cmp #$0E
; 1:6969 ld   b,004h
    php
    ldx #$04
    stx zB0
    plp
; 1:696B jr   z,L_697E
    beq z_L_697E
; 1:696D cp   01ah
    cmp #$1A
; 1:696F jr   nz,L_698D
    bne z_L_698D
; 1:6971 ld   hl,g_type1a_kill_count
    ldx #<($3D54)
    stx zL0
    ldx #>($3D54)
    stx zH0
; 1:6974 inc  (hl)
    lda (zHL0)
    inc a
    sta (zHL0)
; 1:6975 ld   a,(hl)
    lda (zHL0)
; 1:6976 and  003h
    and #$03
; 1:6978 jr   nz,obj_turn_into_explosion
    bne z_obj_turn_into_explosion
; 1:697A ld   a,001h
    lda #$01
; 1:697C jr   L_6994
    bra z_L_6994
z_L_697E:
; 1:697E ld   hl,g_group_left
    ldx #<($3D50)
    stx zL0
    ldx #>($3D50)
    stx zH0
; 1:6981 ld   a,(ix+015h)
    ldy #$15
    lda (zIX),y
; 1:6984 and  a
; 1:6985 jr   nz,obj_turn_into_explosion
    bne z_obj_turn_into_explosion
; 1:6987 dec  (hl)
    lda (zHL0)
    dec a
    sta (zHL0)
; 1:6988 jr   nz,obj_turn_into_explosion
    bne z_obj_turn_into_explosion
; 1:698A ld   a,b
    lda zB0
; 1:698B jr   L_6994
    bra z_L_6994
z_L_698D:
; 1:698D ld   a,(ix+015h)
    ldy #$15
    lda (zIX),y
; 1:6990 and  00fh
    and #$0F
; 1:6992 jr   z,obj_turn_into_explosion
    beq z_obj_turn_into_explosion
z_L_6994:
; 1:6994 ld   d,(ix+005h)
    ldy #$05
    sax
    lda (zIX),y
    sta zD0
    sax
; 1:6997 ld   e,(ix+003h)
    ldy #$03
    sax
    lda (zIX),y
    sta zE0
    sax
; 1:699A call item_spawn
    jsr z_item_spawn
z_obj_turn_into_explosion:
; 1:699D call obj_free
    jsr z_obj_free
; 1:69A0 ld   (ix+000h),02ch
    lda #$2C
    sta (zIX)
; 1:69A4 ld   (ix+001h),000h
    ldy #$01
    cla
    sta (zIX),y
; 1:69A8 ld   (ix+020h),002h
    ldy #$20
    lda #$02
    sta (zIX),y
; 1:69AC ld   (ix+025h),00ah
    ldy #$25
    lda #$0A
    sta (zIX),y
; 1:69B0 ld   (ix+02ah),04ch
    ldy #$2A
    lda #$4C
    sta (zIX),y
; 1:69B4 push ix
    ldx zIX+1
    phx
    ldx zIX
    phx
; 1:69B6 pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 1:69B7 ld   a,l
    lda zL0
; 1:69B8 add  a,021h
    clc
    adc #$21
; 1:69BA ld   l,a
    sta zL0
; 1:69BB ld   b,002h
    ldx #$02
    stx zB0
z_L_69BD:
; 1:69BD ld   a,(hl)
    lda (zHL0)
; 1:69BE ld   de,g_sprite_attrs_enemyA
    ldx #<($3E28)
    stx zE0
    ldx #>($3E28)
    stx zD0
; 1:69C1 add  a,e
    clc
    adc zE0
; 1:69C2 ld   e,a
    sta zE0
; 1:69C3 ld   a,0e1h
    lda #$E1
; 1:69C5 ld   (de),a
    sta (zDE0)
; 1:69C6 ld   a,l
    lda zL0
; 1:69C7 add  a,005h
    clc
    adc #$05
; 1:69C9 ld   l,a
    sta zL0
; 1:69CA djnz L_69BD
    dec zB0
    bne z_L_69BD
; 1:69CC ld   (ix+006h),000h
    ldy #$06
    cla
    sta (zIX),y
; 1:69D0 ld   (ix+010h),047h
    ldy #$10
    lda #$47
    sta (zIX),y
; 1:69D4 ld   (ix+011h),003h
    ldy #$11
    lda #$03
    sta (zIX),y
; 1:69D8 ld   (ix+074h),003h
    ldy #$74
    lda #$03
    sta (zIX),y
; 1:69DC ld   a,(ix+062h)
    ldy #$62
    lda (zIX),y
; 1:69DF and  a
; 1:69E0 ld   b,012h
    php
    ldx #$12
    stx zB0
    plp
; 1:69E2 jr   z,L_69EA
    beq z_L_69EA
; 1:69E4 ld   b,022h
    ldx #$22
    stx zB0
; 1:69E6 ld   (ix+062h),000h
    cla
    sta (zIX),y
z_L_69EA:
; 1:69EA ld   a,(g_D400)
    lda $3D00
; 1:69ED and  a
; 1:69EE ld   a,b
    php
    lda zB0
    plp
; 1:69EF call z,sound_request
    bne r192
    jsr sound_request
r192:
; 1:69F2 ret
    rts
z_obj_apply_damage:
; 1:69F3 ld   a,(ix+013h)
    ldy #$13
    lda (zIX),y
; 1:69F6 ld   (ix+013h),000h
    sax
    cla
    sta (zIX),y
    sax
; 1:69FA ld   b,(ix+012h)
    ldy #$12
    sax
    lda (zIX),y
    sta zB0
    sax
; 1:69FD bit  0,a
    bit #$01
; 1:69FF jr   z,L_6A02
    beq z_L_6A02
; 1:6A01 dec  b
    dec zB0
z_L_6A02:
; 1:6A02 bit  1,a
    bit #$02
; 1:6A04 jr   z,L_6A08
    beq z_L_6A08
; 1:6A06 dec  b
    dec zB0
; 1:6A07 dec  b
    dec zB0
z_L_6A08:
; 1:6A08 bit  3,a
    bit #$08
; 1:6A0A jr   z,L_6A0F
    beq z_L_6A0F
; 1:6A0C dec  b
    dec zB0
; 1:6A0D dec  b
    dec zB0
; 1:6A0E dec  b
    dec zB0
z_L_6A0F:
; 1:6A0F ld   (ix+012h),b
    ldy #$12
    lda zB0
    sta (zIX),y
; 1:6A12 ld   a,b
    lda zB0
; 1:6A13 inc  a
    inc a
; 1:6A14 inc  a
    inc a
; 1:6A15 cp   003h
    cmp #$03
; 1:6A17 ret
    bcs n193a
    sec
    bra n193b
n193a: clc
n193b:
    rts
z_obj_free_if_offscreen:
; 1:6A72 ld   a,(ix+003h)
    ldy #$03
    lda (zIX),y
; 1:6A75 cp   0e3h
    cmp #$E3
; 1:6A77 jr   nc,obj_free
    bcs z_obj_free
; 1:6A79 ld   a,(ix+005h)
    ldy #$05
    lda (zIX),y
; 1:6A7C cp   0f8h
    cmp #$F8
; 1:6A7E jr   nc,obj_free
    bcs z_obj_free
; 1:6A80 cp   007h
    cmp #$07
; 1:6A82 ret  nc
    bcc r194
    rts
r194:
z_obj_free:
; 1:6A83 push ix
    ldx zIX+1
    phx
    ldx zIX
    phx
; 1:6A85 pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 1:6A86 ld   (hl),000h
    cla
    sta (zHL0)
; 1:6A88 set  5,l
    smb5 zL0
; 1:6A8A ld   a,(hl)
    lda (zHL0)
; 1:6A8B and  a
; 1:6A8C ret  z
    bne r195
    rts
r195:
; 1:6A8D ld   b,a
    sta zB0
; 1:6A8E inc  l
    inc zL0
z_L_6A8F:
; 1:6A8F ld   a,(hl)
    lda (zHL0)
; 1:6A90 ld   de,g_sprite_attrs_enemyA
    ldx #<($3E28)
    stx zE0
    ldx #>($3E28)
    stx zD0
; 1:6A93 add  a,e
    clc
    adc zE0
; 1:6A94 ld   e,a
    sta zE0
; 1:6A95 ld   a,0e0h
    lda #$E0
; 1:6A97 ld   (de),a
    sta (zDE0)
; 1:6A98 ld   a,l
    lda zL0
; 1:6A99 add  a,005h
    clc
    adc #$05
; 1:6A9B ld   l,a
    sta zL0
; 1:6A9C djnz L_6A8F
    dec zB0
    bne z_L_6A8F
; 1:6A9E ret
    rts
z_obj_update_colors:
; 1:6A9F ld   a,(ix+014h)
    ldy #$14
    lda (zIX),y
; 1:6AA2 and  a
; 1:6AA3 ld   de,tbl_colors_blink
    php
    ldx #<(d_tbl_colors_blink)
    stx zE0
    ldx #>(d_tbl_colors_blink)
    stx zD0
    plp
; 1:6AA6 jp   z,obj_write_sprite_colors
    bne *+5
    jmp z_obj_write_sprite_colors
; 1:6AA9 ld   a,(ix+025h)
    ldy #$25
    lda (zIX),y
; 1:6AAC and  07fh
    and #$7F
; 1:6AAE ret  nz
    beq r196
    rts
r196:
; 1:6AAF ld   de,tbl_obj_a_colors
    ldx #<(d_tbl_obj_a_colors)
    stx zE0
    ldx #>(d_tbl_obj_a_colors)
    stx zD0
; 1:6AB2 jp   obj_set_colors
    jmp z_obj_set_colors
z_obj_screen_clear_convert:
; 1:6AC1 ld   a,(g_D400)
    lda $3D00
; 1:6AC4 and  a
; 1:6AC5 ret  nz
    beq r197
    rts
r197:
; 1:6AC6 ld   a,(ix+000h)
    lda (zIX)
; 1:6AC9 cp   01bh
    cmp #$1B
; 1:6ACB ret  nc
    bcc r198
    rts
r198:
; 1:6ACC ld   a,(ix+014h)
    ldy #$14
    lda (zIX),y
; 1:6ACF and  a
; 1:6AD0 ret  z
    bne r199
    rts
r199:
; 1:6AD1 push ix
    ldx zIX+1
    phx
    ldx zIX
    phx
; 1:6AD3 pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 1:6AD4 ld   a,l
    lda zL0
; 1:6AD5 add  a,024h
    clc
    adc #$24
; 1:6AD7 ld   l,a
    sta zL0
; 1:6AD8 ld a,(ix+000h)
    lda (zIX)
; 1:6AD8 add a,0b0h
    clc
    adc #$B0
; 1:6AD8 ld e,a
    sta zE0
; 1:6AD8 ld d,hi(0CF00h)
    ldx #>$29B0
    stx zD0
; 1:6ADD ld   a,(de)
    lda (zDE0)
; 1:6ADE ld   b,(ix+020h)
    ldy #$20
    sax
    lda (zIX),y
    sta zB0
    sax
z_L_6AE1:
; 1:6AE1 push af
    pha
    php
; 1:6AE2 add  a,(hl)
    clc
    adc (zHL0)
; 1:6AE3 ld   (hl),a
    sta (zHL0)
; 1:6AE4 pop  af
    ply
    pla
; 1:6AE5 ld   de,00005h
    ldx #<($0005)
    stx zE0
    stz zD0
; 1:6AE8 add  hl,de
    clc
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
; 1:6AE9 djnz L_6AE1
    dec zB0
    bne z_L_6AE1
; 1:6AEB ld   (ix+000h),03ah
    lda #$3A
    sta (zIX)
; 1:6AEF ld   (ix+006h),001h
    ldy #$06
    lda #$01
    sta (zIX),y
; 1:6AF3 ld   (ix+00bh),000h
    ldy #$0B
    cla
    sta (zIX),y
; 1:6AF7 ld   (ix+011h),00ah
    ldy #$11
    lda #$0A
    sta (zIX),y
; 1:6AFB ld   a,0f0h
    lda #$F0
; 1:6AFD call calc_aimed_velocity_with_speed
    jsr z_calc_aimed_velocity_with_speed
; 1:6B00 call neg_de
    jsr z_neg_de
; 1:6B03 call set_vx
    jsr z_set_vx
; 1:6B06 ex   de,hl
    ldx zL0
    ldy zE0
    stx zE0
    sty zL0
    ldx zH0
    ldy zD0
    stx zD0
    sty zH0
; 1:6B07 call neg_de
    jsr z_neg_de
; 1:6B0A jp   set_vy
    bra z_set_vy
z_set_vy:
; 1:792A ld   (ix+007h),e
    ldy #$07
    lda zE0
    sta (zIX),y
; 1:792D ld   (ix+008h),d
    ldy #$08
    lda zD0
    sta (zIX),y
; 1:7930 ret
    rts
z_enemyA_apply_shapes:
; 1:6B1F ld   hl,g_enemyA
    ldx #<($3400)
    stx zL0
    ldx #>($3400)
    stx zH0
; 1:6B22 ld   b,00ah
    ldx #$0A
    stx zB0
z_L_6B24:
; 1:6B24 push bc
    ldx zB0
    phx
    ldx zC0
    phx
; 1:6B25 push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 1:6B26 ld   a,(hl)
    lda (zHL0)
; 1:6B27 and  a
; 1:6B28 call nz,sprite_shape_apply
    beq r200
    jsr z_sprite_shape_apply
r200:
; 1:6B2B pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 1:6B2C pop  bc
    plx
    stx zC0
    plx
    stx zB0
; 1:6B2D ld   de,00080h
    ldx #<($0080)
    stx zE0
    stz zD0
; 1:6B30 add  hl,de
    clc
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
; 1:6B31 djnz L_6B24
    dec zB0
    bne z_L_6B24
; 1:6B33 ret
    rts
z_sprite_shape_apply:
; 1:6B34 ld   a,l
    lda zL0
; 1:6B35 add  a,010h
    clc
    adc #$10
; 1:6B37 ld   l,a
    sta zL0
; 1:6B38 ld   a,(hl)
    lda (zHL0)
; 1:6B39 bit  7,a
    bit #$80
; 1:6B3B ret  nz
    beq r201
    rts
r201:
; 1:6B3C set  7,(hl)
    sax
    lda (zHL0)
    ora #$80
    sta (zHL0)
    sax
; 1:6B3E ld   de,b02_data_9407
    ldx #<(d_tbl_sprite_shape_1-2)
    stx zE0
    ldx #>(d_tbl_sprite_shape_1-2)
    stx zD0
; 1:6B41 push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 1:6B42 call read_word_table_de
    jsr z_read_word_table_de
; 1:6B45 pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 1:6B46 ld   a,l
    lda zL0
; 1:6B47 add  a,010h
    clc
    adc #$10
; 1:6B49 ld   l,a
    sta zL0
; 1:6B4A ld   b,(hl)
    lda (zHL0)
    sta zB0
; 1:6B4B ld   a,b
    lda zB0
; 1:6B4C and  a
; 1:6B4D ret  z
    bne r202
    rts
r202:
; 1:6B4E inc  l
    inc zL0
; 1:6B4F inc  l
    inc zL0
; 1:6B50 ld   a,(de)
    lda (zDE0)
; 1:6B51 cp   080h
    cmp #$80
; 1:6B53 jr   z,L_6B83
    bne *+5
    jmp z_L_6B83
; 1:6B55 cp   081h
    cmp #$81
; 1:6B57 jr   z,L_6B7D
    bne *+5
    jmp z_L_6B7D
; 1:6B59 cp   082h
    cmp #$82
; 1:6B5B jr   z,L_6B77
    bne *+5
    jmp z_L_6B77
; 1:6B5D cp   083h
    cmp #$83
; 1:6B5F jr   z,L_6B71
    beq z_L_6B71
; 1:6B61 ld   c,0ffh
    ldx #$FF
    stx zC0
; 1:6B63 inc  de
    inc zE0
    bne m203
    inc zD0
m203:
z_L_6B64:
; 1:6B64 ex   de,hl
    ldx zL0
    ldy zE0
    stx zE0
    sty zL0
    ldx zH0
    ldy zD0
    stx zD0
    sty zH0
; 1:6B65 ldi
    lda (zHL0)
    sta (zDE0)
    inc zL0
    bne m204l
    inc zH0
m204l:
    inc zE0
    bne m204e
    inc zD0
m204e:
    ldx zC0
    bne m204c
    dec zB0
m204c:
    dec zC0
; 1:6B67 ldi
    lda (zHL0)
    sta (zDE0)
    inc zL0
    bne m205l
    inc zH0
m205l:
    inc zE0
    bne m205e
    inc zD0
m205e:
    ldx zC0
    bne m205c
    dec zB0
m205c:
    dec zC0
; 1:6B69 ldi
    lda (zHL0)
    sta (zDE0)
    inc zL0
    bne m206l
    inc zH0
m206l:
    inc zE0
    bne m206e
    inc zD0
m206e:
    ldx zC0
    bne m206c
    dec zB0
m206c:
    dec zC0
; 1:6B6B ex   de,hl
    ldx zL0
    ldy zE0
    stx zE0
    sty zL0
    ldx zH0
    ldy zD0
    stx zD0
    sty zH0
; 1:6B6C inc  l
    inc zL0
; 1:6B6D inc  l
    inc zL0
; 1:6B6E djnz L_6B64
    dec zB0
    bne z_L_6B64
; 1:6B70 ret
    rts
z_L_6B71:
; 1:6B71 exx
; 1:6B72 ld   hl,spr_preset_83_32x48
    ldx #<(d_spr_preset_83_32x48)
    stx zL1
    ldx #>(d_spr_preset_83_32x48)
    stx zH1
; 1:6B75 jr   L_6B87
    bra z_L_6B87_x
z_L_6B77:
; 1:6B77 exx
; 1:6B78 ld   hl,spr_preset_82_32x32
    ldx #<(d_spr_preset_82_32x32)
    stx zL1
    ldx #>(d_spr_preset_82_32x32)
    stx zH1
; 1:6B7B jr   L_6B87
    bra z_L_6B87_x
z_L_6B7D:
; 1:6B7D exx
; 1:6B7E ld   hl,spr_preset_81_16x16
    ldx #<(d_spr_preset_81_16x16)
    stx zL1
    ldx #>(d_spr_preset_81_16x16)
    stx zH1
; 1:6B81 jr   L_6B87
    bra z_L_6B87_x
z_L_6B83:
; 1:6B83 exx
; 1:6B84 ld   hl,spr_preset_80_16x32
    ldx #<(d_spr_preset_80_16x32)
    stx zL1
    ldx #>(d_spr_preset_80_16x32)
    stx zH1
z_L_6B87_x:
; 1:6B87 exx
z_L_6B88:
; 1:6B88 exx
; 1:6B89 ld   a,(hl)
    lda (zHL1)
; 1:6B8A inc  hl
    inc zL1
    bne m207
    inc zH1
m207:
; 1:6B8B exx
; 1:6B8C ld   (hl),a
    sta (zHL0)
; 1:6B8D inc  l
    inc zL0
; 1:6B8E exx
; 1:6B8F ld   a,(hl)
    lda (zHL1)
; 1:6B90 inc  hl
    inc zL1
    bne m208
    inc zH1
m208:
; 1:6B91 exx
; 1:6B92 ld   (hl),a
    sta (zHL0)
; 1:6B93 inc  l
    inc zL0
; 1:6B94 inc  de
    inc zE0
    bne m209
    inc zD0
m209:
; 1:6B95 ld   a,(de)
    lda (zDE0)
; 1:6B96 ld   (hl),a
    sta (zHL0)
; 1:6B97 inc  l
    inc zL0
; 1:6B98 inc  l
    inc zL0
; 1:6B99 inc  l
    inc zL0
; 1:6B9A djnz L_6B88
    dec zB0
    bne z_L_6B88
; 1:6B9C ret
    rts
z_enemyA_sprites_to_sat:
; 1:6BDA ld   hl,g_enemyA
    ldx #<($3400)
    stx zL0
    ldx #>($3400)
    stx zH0
; 1:6BDD ld   b,00ah
    ldx #$0A
    stx zB0
; 1:6BDF ld   c,001h
    ldx #$01
    stx zC0
z_L_6BE1:
; 1:6BE1 push bc
    ldx zB0
    phx
    ldx zC0
    phx
; 1:6BE2 push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 1:6BE3 ld   a,(hl)
    lda (zHL0)
; 1:6BE4 and  a
; 1:6BE5 call nz,obj_sprites_to_sat
    beq r210
    jsr z_obj_sprites_to_sat
r210:
; 1:6BE8 pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 1:6BE9 pop  bc
    plx
    stx zC0
    plx
    stx zB0
; 1:6BEA ld   de,00080h
    ldx #<($0080)
    stx zE0
    stz zD0
; 1:6BED add  hl,de
    clc
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
; 1:6BEE djnz L_6BE1
    dec zB0
    bne z_L_6BE1
; 1:6BF0 ret
    rts
z_obj_sprites_to_sat:
; 1:6BF1 ld   a,c
    lda zC0
; 1:6BF2 and  a
; 1:6BF3 jr   z,L_6BFD
    beq z_L_6BFD
; 1:6BF5 ld   a,(hl)
    lda (zHL0)
; 1:6BF6 ld   de,g_type_sprite_base
    ldx #<($29B0)
    stx zE0
    ldx #>($29B0)
    stx zD0
; 1:6BF9 call add_de_a
    jsr z_add_de_a
; 1:6BFC ld   a,(de)
    lda (zDE0)
z_L_6BFD:
; 1:6BFD ld   (g_scratch),a
    sta $3F00
; 1:6C00 push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 1:6C01 exx
; 1:6C02 pop  hl
    plx
    stx zL1
    plx
    stx zH1
; 1:6C03 inc  l
    inc zL1
; 1:6C04 inc  l
    inc zL1
; 1:6C05 inc  l
    inc zL1
; 1:6C06 exx
; 1:6C07 set  5,l
    smb5 zL0
; 1:6C09 ld   b,(hl)
    lda (zHL0)
    sta zB0
; 1:6C0A ld   a,b
    lda zB0
; 1:6C0B and  a
; 1:6C0C ret  z
    bne r211
    rts
r211:
; 1:6C0D inc  l
    inc zL0
z_L_6C0E:
; 1:6C0E push bc
    ldx zB0
    phx
    ldx zC0
    phx
; 1:6C0F ld   a,(hl)
    lda (zHL0)
; 1:6C10 ld   b,a
    sta zB0
; 1:6C11 inc  l
    inc zL0
; 1:6C12 ld   de,g_sprite_attrs_enemyA
    ldx #<($3E28)
    stx zE0
    ldx #>($3E28)
    stx zD0
; 1:6C15 add  a,e
    clc
    adc zE0
; 1:6C16 ld   e,a
    sta zE0
; 1:6C17 ld   c,0ffh
; 1:6C19 exx
; 1:6C1A ld   a,(hl)
    lda (zHL1)
; 1:6C1B exx
; 1:6C1C add  a,(hl)
    clc
    adc (zHL0)
; 1:6C1D ld   (de),a
    sta (zDE0)
; 1:6C1E inc  l
    inc zL0
; 1:6C1F inc  de
    inc zE0
    bne m212
    inc zD0
m212:
; 1:6C20 exx
; 1:6C21 inc  l
    inc zL1
; 1:6C22 inc  l
    inc zL1
; 1:6C23 ld   a,(hl)
    lda (zHL1)
; 1:6C24 dec  l
    dec zL1
; 1:6C25 dec  l
    dec zL1
; 1:6C26 exx
; 1:6C27 add  a,(hl)
    clc
    adc (zHL0)
; 1:6C28 ld   (de),a
    sta (zDE0)
; 1:6C29 inc  l
    inc zL0
; 1:6C2A inc  de
    inc zE0
    bne m213
    inc zD0
m213:
; 1:6C2B ld   a,(g_scratch)
    lda $3F00
; 1:6C2E add  a,(hl)
    clc
    adc (zHL0)
; 1:6C2F ld   (de),a
    sta (zDE0)
; 1:6C30 inc  l
    inc zL0
; 1:6C31 inc  de
    inc zE0
    bne m214
    inc zD0
m214:
; 1:6C32 ld   a,(hl)
    lda (zHL0)
; 1:6C33 and  a
; 1:6C34 jr   nz,L_6C3F
    bne z_L_6C3F
; 1:6C36 dec  e
    dec zE0
; 1:6C37 dec  e
    dec zE0
; 1:6C38 dec  e
    dec zE0
; 1:6C39 ld   a,0e1h
    lda #$E1
; 1:6C3B ld   (de),a
    sta (zDE0)
; 1:6C3C inc  e
    inc zE0
; 1:6C3D inc  e
    inc zE0
; 1:6C3E inc  e
    inc zE0
z_L_6C3F:
; 1:6C3F ld   a,(g_sprite_mask_timer)
    lda $25BE
; 1:6C42 and  a
; 1:6C43 jr   z,L_6C47
    beq z_L_6C47
; 1:6C45 res  7,(hl)
    lda (zHL0)
    and #$7F
    sta (zHL0)
z_L_6C47:
; 1:6C47 bit  7,(hl)
    lda (zHL0)
    and #$80
; 1:6C49 jr   nz,L_6C60
    bne z_L_6C5C
; 1:6C4B ex   de,hl
    ldx zL0
    stx zE0
    ldx zH0
    stx zD0
; 1:6C4C ld a,b
    lda zB0
; 1:6C4C rrca
    lsr a
; 1:6C4C rrca
    lsr a
; 1:6C4C and 03fh
    and #$3F
; 1:6C4C add a,08ah
    clc
    adc #$8A
; 1:6C4C ld l,a
    sta zL0
; 1:6C4C ld h,hi(0E600h)
    ldx #>$3E00
    stx zH0
; 1:6C56 ex   de,hl
    ldx zL0
    ldy zE0
    stx zE0
    sty zL0
    ldx zH0
    ldy zD0
    stx zD0
    sty zH0
; 1:6C57 ld   a,(hl)
    lda (zHL0)
; 1:6C58 set  7,(hl)
    sax
    lda (zHL0)
    ora #$80
    sta (zHL0)
    sax
; 1:6C5A ld (de),a
    sta (zDE0)
z_L_6C5C:
; 1:6C60 pop  bc
    plx
    stx zC0
    plx
    stx zB0
; 1:6C61 inc  l
    inc zL0
; 1:6C62 djnz L_6C0E
    dec zB0
    beq *+5
    jmp z_L_6C0E
; 1:6C64 ret
    rts
z_object_a_alloc:
; 1:6D62 xor  a
    cla
; 1:6D63 ld   b,a
    sta zB0
; 1:6D64 ld   a,b
    lda zB0
; 1:6D65 ld   (0e805h),a
    sta $3F05
; 1:6D68 xor  a
    cla
; 1:6D69 ld   (g_alloc_ok),a
    sta $3D11
; 1:6D6C ld   a,c
    lda zC0
; 1:6D6D ld   (g_scratch),a
    sta $3F00
; 1:6D70 ld   (0e801h),de
    ldx zE0
    stx $3F01
    ldx zD0
    stx $3F01+1
; 1:6D74 ld   hl,g_enemyA
    ldx #<($3400)
    stx zL0
    ldx #>($3400)
    stx zH0
; 1:6D77 ld   de,00080h
    ldx #<($0080)
    stx zE0
    stz zD0
; 1:6D7A ld   b,00ah
    ldx #$0A
    stx zB0
; 1:6D7C xor  a
    cla
z_L_6D7D:
; 1:6D7D cp   (hl)
    cmp (zHL0)
; 1:6D7E jr   z,L_6D84
    beq z_L_6D84
; 1:6D80 add  hl,de
    clc
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
; 1:6D81 djnz L_6D7D
    dec zB0
    bne z_L_6D7D
; 1:6D83 ret
    rts
z_L_6D84:
; 1:6D84 push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 1:6D85 pop  ix
    plx
    stx zIX
    plx
    stx zIX+1
; 1:6D87 ld   (0e803h),hl
    ldx zL0
    stx $3F03
    ldx zH0
    stx $3F03+1
; 1:6D8A ld   a,(g_scratch)
    lda $3F00
; 1:6D8D ld   hl,tbl_object_a_sprite_count
    ldx #<(d_tbl_object_a_sprite_count)
    stx zL0
    ldx #>(d_tbl_object_a_sprite_count)
    stx zH0
; 1:6D90 call add_hl_a
    jsr z_add_hl_a
; 1:6D93 ld   a,(hl)
    lda (zHL0)
; 1:6D94 ld   (ix+020h),a
    ldy #$20
    sta (zIX),y
; 1:6D97 ld   c,a
    sta zC0
; 1:6D98 and  a
    ora #$00
; 1:6D99 jp   z,L_6E25
    bne *+5
    jmp z_L_6E25
; 1:6D9C dec  a
    dec a
; 1:6D9D jr   z,L_6E06
    bne *+5
    jmp z_L_6E06
; 1:6D9F ld   de,00000h
    stz zE0
    stz zD0
; 1:6DA2 ld   hl,g_sprite_attrs_enemyA
    ldx #<($3E28)
    stx zL0
    ldx #>($3E28)
    stx zH0
; 1:6DA5 ld   a,(g_enemyA_sat_count)
    lda $25A8
; 1:6DA8 ld   b,a
    sta zB0
z_L_6DA9:
; 1:6DA9 ld   a,(hl)
    lda (zHL0)
; 1:6DAA cp   0e0h
    cmp #$E0
; 1:6DAC jr   nz,L_6DDC
    bne z_L_6DDC
; 1:6DAE ld   (hl),0e1h
    lda #$E1
    sta (zHL0)
; 1:6DB0 call obj_set_sprite_sat_slot
    jsr z_obj_set_sprite_sat_slot
; 1:6DB3 dec  c
    dec zC0
; 1:6DB4 jr   z,L_6E25
    bne *+5
    jmp z_L_6E25
; 1:6DB6 inc  c
    inc zC0
; 1:6DB7 push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 1:6DB8 inc  l
    inc zL0
; 1:6DB9 inc  l
    inc zL0
; 1:6DBA inc  l
    inc zL0
; 1:6DBB inc  l
    inc zL0
; 1:6DBC ld   a,(hl)
    lda (zHL0)
; 1:6DBD cp   0e0h
    cmp #$E0
; 1:6DBF pop  hl
    php
    ply
    plx
    stx zL0
    plx
    stx zH0
    phy
    plp
; 1:6DC0 jr   nz,L_6DDC
    bne z_L_6DDC
; 1:6DC2 push bc
    ldx zB0
    phx
    ldx zC0
    phx
; 1:6DC3 ld   b,002h
    ldx #$02
    stx zB0
z_L_6DC5:
; 1:6DC5 ld   (hl),0e1h
    lda #$E1
    sta (zHL0)
; 1:6DC7 call obj_set_sprite_sat_slot
    jsr z_obj_set_sprite_sat_slot
; 1:6DCA inc  e
    inc zE0
; 1:6DCB inc  d
    inc zD0
; 1:6DCC inc  d
    inc zD0
; 1:6DCD inc  d
    inc zD0
; 1:6DCE inc  d
    inc zD0
; 1:6DCF inc  l
    inc zL0
; 1:6DD0 inc  l
    inc zL0
; 1:6DD1 inc  l
    inc zL0
; 1:6DD2 inc  l
    inc zL0
; 1:6DD3 djnz L_6DC5
    dec zB0
    bne z_L_6DC5
; 1:6DD5 pop  bc
    plx
    stx zC0
    plx
    stx zB0
; 1:6DD6 dec  c
    dec zC0
; 1:6DD7 dec  c
    dec zC0
; 1:6DD8 jr   z,L_6E25
    bne *+5
    jmp z_L_6E25
; 1:6DDA jr   L_6DE4
    bra z_L_6DE4
z_L_6DDC:
; 1:6DDC ld   a,008h
    lda #$08
; 1:6DDE add  a,l
    clc
    adc zL0
; 1:6DDF ld   l,a
    sta zL0
; 1:6DE0 ld   a,008h
    lda #$08
; 1:6DE2 add  a,d
    clc
    adc zD0
; 1:6DE3 ld   d,a
    sta zD0
z_L_6DE4:
; 1:6DE4 dec  b
    dec zB0
; 1:6DE5 djnz L_6DA9
    dec zB0
    bne z_L_6DA9
; 1:6DE7 ld   a,(ix+020h)
    ldy #$20
    lda (zIX),y
; 1:6DEA sub  c
    sec
    sbc zC0
; 1:6DEB ret  z
    bne r215
    rts
r215:
; 1:6DEC ld   b,a
    sta zB0
; 1:6DED ld   de,(0e803h)
    ldx $3F03
    stx zE0
    ldx $3F03+1
    stx zD0
; 1:6DF1 ld   a,e
    lda zE0
; 1:6DF2 add  a,021h
    clc
    adc #$21
; 1:6DF4 ld   e,a
    sta zE0
z_L_6DF5:
; 1:6DF5 ld   hl,g_sprite_attrs_enemyA
    ldx #<($3E28)
    stx zL0
    ldx #>($3E28)
    stx zH0
; 1:6DF8 ld   a,(de)
    lda (zDE0)
; 1:6DF9 call add_hl_a
    jsr z_add_hl_a
; 1:6DFC ld   (hl),0e0h
    lda #$E0
    sta (zHL0)
; 1:6DFE inc  e
    inc zE0
; 1:6DFF inc  e
    inc zE0
; 1:6E00 inc  e
    inc zE0
; 1:6E01 inc  e
    inc zE0
; 1:6E02 inc  e
    inc zE0
; 1:6E03 djnz L_6DF5
    dec zB0
    bne z_L_6DF5
; 1:6E05 ret
    rts
z_L_6E06:
; 1:6E06 ld   de,00000h
    stz zE0
    stz zD0
; 1:6E09 ld   hl,g_sprite_attrs_enemyA
    ldx #<($3E28)
    stx zL0
    ldx #>($3E28)
    stx zH0
; 1:6E0C ld   a,(g_enemyA_sat_count)
    lda $25A8
; 1:6E0F ld   b,a
    sta zB0
z_L_6E10:
; 1:6E10 ld   a,(hl)
    lda (zHL0)
; 1:6E11 cp   0e0h
    cmp #$E0
; 1:6E13 jr   z,L_6E20
    beq z_L_6E20
; 1:6E15 inc  d
    inc zD0
; 1:6E16 inc  d
    inc zD0
; 1:6E17 inc  d
    inc zD0
; 1:6E18 inc  d
    inc zD0
; 1:6E19 inc  l
    inc zL0
; 1:6E1A inc  l
    inc zL0
; 1:6E1B inc  l
    inc zL0
; 1:6E1C inc  l
    inc zL0
; 1:6E1D djnz L_6E10
    dec zB0
    bne z_L_6E10
; 1:6E1F ret
    rts
z_L_6E20:
; 1:6E20 ld   (hl),0e1h
    lda #$E1
    sta (zHL0)
; 1:6E22 call obj_set_sprite_sat_slot
    jsr z_obj_set_sprite_sat_slot
z_L_6E25:
; 1:6E25 ld   a,001h
    lda #$01
; 1:6E27 ld   (g_alloc_ok),a
    sta $3D11
; 1:6E2A ld   hl,(0e803h)
    ldx $3F03
    stx zL0
    ldx $3F03+1
    stx zH0
; 1:6E2D ld   a,(g_scratch)
    lda $3F00
; 1:6E30 ld   (hl),a
    sta (zHL0)
; 1:6E31 xor  a
    cla
; 1:6E32 inc  l
    inc zL0
; 1:6E33 ld   (hl),a
    sta (zHL0)
; 1:6E34 ld   de,(0e801h)
    ldx $3F01
    stx zE0
    ldx $3F01+1
    stx zD0
; 1:6E38 inc  l
    inc zL0
; 1:6E39 ld   (hl),a
    sta (zHL0)
; 1:6E3A inc  l
    inc zL0
; 1:6E3B ld   (hl),e
    sax
    lda zE0
    sta (zHL0)
    sax
; 1:6E3C inc  l
    inc zL0
; 1:6E3D ld   (hl),a
    sta (zHL0)
; 1:6E3E inc  l
    inc zL0
; 1:6E3F ld   (hl),d
    sax
    lda zD0
    sta (zHL0)
    sax
; 1:6E40 inc  l
    inc zL0
; 1:6E41 ld   (hl),001h
    sax
    lda #$01
    sta (zHL0)
    sax
; 1:6E43 ld   (ix+00bh),a
    ldy #$0B
    sta (zIX),y
; 1:6E46 ld   a,(g_scratch)
    lda $3F00
; 1:6E49 ld   hl,tbl_obj_a_health_base
    ldx #<(d_tbl_obj_a_health_base)
    stx zL0
    ldx #>(d_tbl_obj_a_health_base)
    stx zH0
; 1:6E4C call add_hl_a
    jsr z_add_hl_a
; 1:6E4F ld   a,(hl)
    lda (zHL0)
; 1:6E50 ld   (ix+012h),a
    ldy #$12
    sta (zIX),y
; 1:6E53 ld   (ix+013h),000h
    ldy #$13
    cla
    sta (zIX),y
; 1:6E57 ld   (ix+014h),001h
    ldy #$14
    lda #$01
    sta (zIX),y
; 1:6E5B ld   a,(0e805h)
    lda $3F05
; 1:6E5E ld   (ix+015h),a
    ldy #$15
    sta (zIX),y
; 1:6E61 ld   a,(g_scratch)
    lda $3F00
; 1:6E64 ld   b,000h
    stz zB0
; 1:6E66 cp   01bh
    cmp #$1B
; 1:6E68 jr   nc,L_6E71
    bcs z_L_6E71
; 1:6E6A ld   hl,tbl_obj_a_f16_base
    ldx #<(d_tbl_obj_a_f16_base)
    stx zL0
    ldx #>(d_tbl_obj_a_f16_base)
    stx zH0
; 1:6E6D call add_hl_a
    jsr z_add_hl_a
; 1:6E70 ld   b,(hl)
    lda (zHL0)
    sta zB0
z_L_6E71:
; 1:6E71 ld   (ix+016h),b
    ldy #$16
    lda zB0
    sta (zIX),y
; 1:6E74 ld   de,tbl_obj_a_colors
    ldx #<(d_tbl_obj_a_colors)
    stx zE0
    ldx #>(d_tbl_obj_a_colors)
    stx zD0
; 1:6E77 call obj_set_colors
    jsr z_obj_set_colors
; 1:6E7A ld   a,(ix+000h)
    lda (zIX)
; 1:6E7D dec  a
    dec a
; 1:6E7E call jump_inline_table
    asl a
    tax
    jmp (t_1_6E7E,x)
z_object_a_alloc_x:
; 1:6D62 xor  a
    cla
; 1:6D63 ld   b,a
    sta zB1
; 1:6D64 ld   a,b
    lda zB1
; 1:6D65 ld   (0e805h),a
    sta $3F05
; 1:6D68 xor  a
    cla
; 1:6D69 ld   (g_alloc_ok),a
    sta $3D11
; 1:6D6C ld   a,c
    lda zC1
; 1:6D6D ld   (g_scratch),a
    sta $3F00
; 1:6D70 ld   (0e801h),de
    ldx zE1
    stx $3F01
    ldx zD1
    stx $3F01+1
; 1:6D74 ld   hl,g_enemyA
    ldx #<($3400)
    stx zL1
    ldx #>($3400)
    stx zH1
; 1:6D77 ld   de,00080h
    ldx #<($0080)
    stx zE1
    stz zD1
; 1:6D7A ld   b,00ah
    ldx #$0A
    stx zB1
; 1:6D7C xor  a
    cla
z_L_6D7D_x:
; 1:6D7D cp   (hl)
    cmp (zHL1)
; 1:6D7E jr   z,L_6D84
    beq z_L_6D84_x
; 1:6D80 add  hl,de
    clc
    sax
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
    sax
; 1:6D81 djnz L_6D7D
    dec zB1
    bne z_L_6D7D_x
; 1:6D83 ret
    rts
z_L_6D84_x:
; 1:6D84 push hl
    ldx zH1
    phx
    ldx zL1
    phx
; 1:6D85 pop  ix
    plx
    stx zIX
    plx
    stx zIX+1
; 1:6D87 ld   (0e803h),hl
    ldx zL1
    stx $3F03
    ldx zH1
    stx $3F03+1
; 1:6D8A ld   a,(g_scratch)
    lda $3F00
; 1:6D8D ld   hl,tbl_object_a_sprite_count
    ldx #<(d_tbl_object_a_sprite_count)
    stx zL1
    ldx #>(d_tbl_object_a_sprite_count)
    stx zH1
; 1:6D90 call add_hl_a
    jsr z_add_hl_a_x
; 1:6D93 ld   a,(hl)
    lda (zHL1)
; 1:6D94 ld   (ix+020h),a
    ldy #$20
    sta (zIX),y
; 1:6D97 ld   c,a
    sta zC1
; 1:6D98 and  a
    ora #$00
; 1:6D99 jp   z,L_6E25
    bne *+5
    jmp z_L_6E25_x
; 1:6D9C dec  a
    dec a
; 1:6D9D jr   z,L_6E06
    bne *+5
    jmp z_L_6E06_x
; 1:6D9F ld   de,00000h
    stz zE1
    stz zD1
; 1:6DA2 ld   hl,g_sprite_attrs_enemyA
    ldx #<($3E28)
    stx zL1
    ldx #>($3E28)
    stx zH1
; 1:6DA5 ld   a,(g_enemyA_sat_count)
    lda $25A8
; 1:6DA8 ld   b,a
    sta zB1
z_L_6DA9_x:
; 1:6DA9 ld   a,(hl)
    lda (zHL1)
; 1:6DAA cp   0e0h
    cmp #$E0
; 1:6DAC jr   nz,L_6DDC
    bne z_L_6DDC_x
; 1:6DAE ld   (hl),0e1h
    lda #$E1
    sta (zHL1)
; 1:6DB0 call obj_set_sprite_sat_slot
    jsr z_obj_set_sprite_sat_slot_x
; 1:6DB3 dec  c
    dec zC1
; 1:6DB4 jr   z,L_6E25
    bne *+5
    jmp z_L_6E25_x
; 1:6DB6 inc  c
    inc zC1
; 1:6DB7 push hl
    ldx zH1
    phx
    ldx zL1
    phx
; 1:6DB8 inc  l
    inc zL1
; 1:6DB9 inc  l
    inc zL1
; 1:6DBA inc  l
    inc zL1
; 1:6DBB inc  l
    inc zL1
; 1:6DBC ld   a,(hl)
    lda (zHL1)
; 1:6DBD cp   0e0h
    cmp #$E0
; 1:6DBF pop  hl
    php
    ply
    plx
    stx zL1
    plx
    stx zH1
    phy
    plp
; 1:6DC0 jr   nz,L_6DDC
    bne z_L_6DDC_x
; 1:6DC2 push bc
    ldx zB1
    phx
    ldx zC1
    phx
; 1:6DC3 ld   b,002h
    ldx #$02
    stx zB1
z_L_6DC5_x:
; 1:6DC5 ld   (hl),0e1h
    lda #$E1
    sta (zHL1)
; 1:6DC7 call obj_set_sprite_sat_slot
    jsr z_obj_set_sprite_sat_slot_x
; 1:6DCA inc  e
    inc zE1
; 1:6DCB inc  d
    inc zD1
; 1:6DCC inc  d
    inc zD1
; 1:6DCD inc  d
    inc zD1
; 1:6DCE inc  d
    inc zD1
; 1:6DCF inc  l
    inc zL1
; 1:6DD0 inc  l
    inc zL1
; 1:6DD1 inc  l
    inc zL1
; 1:6DD2 inc  l
    inc zL1
; 1:6DD3 djnz L_6DC5
    dec zB1
    bne z_L_6DC5_x
; 1:6DD5 pop  bc
    plx
    stx zC1
    plx
    stx zB1
; 1:6DD6 dec  c
    dec zC1
; 1:6DD7 dec  c
    dec zC1
; 1:6DD8 jr   z,L_6E25
    bne *+5
    jmp z_L_6E25_x
; 1:6DDA jr   L_6DE4
    bra z_L_6DE4_x
z_L_6DDC_x:
; 1:6DDC ld   a,008h
    lda #$08
; 1:6DDE add  a,l
    clc
    adc zL1
; 1:6DDF ld   l,a
    sta zL1
; 1:6DE0 ld   a,008h
    lda #$08
; 1:6DE2 add  a,d
    clc
    adc zD1
; 1:6DE3 ld   d,a
    sta zD1
z_L_6DE4_x:
; 1:6DE4 dec  b
    dec zB1
; 1:6DE5 djnz L_6DA9
    dec zB1
    bne z_L_6DA9_x
; 1:6DE7 ld   a,(ix+020h)
    ldy #$20
    lda (zIX),y
; 1:6DEA sub  c
    sec
    sbc zC1
; 1:6DEB ret  z
    bne r216
    rts
r216:
; 1:6DEC ld   b,a
    sta zB1
; 1:6DED ld   de,(0e803h)
    ldx $3F03
    stx zE1
    ldx $3F03+1
    stx zD1
; 1:6DF1 ld   a,e
    lda zE1
; 1:6DF2 add  a,021h
    clc
    adc #$21
; 1:6DF4 ld   e,a
    sta zE1
z_L_6DF5_x:
; 1:6DF5 ld   hl,g_sprite_attrs_enemyA
    ldx #<($3E28)
    stx zL1
    ldx #>($3E28)
    stx zH1
; 1:6DF8 ld   a,(de)
    lda (zDE1)
; 1:6DF9 call add_hl_a
    jsr z_add_hl_a_x
; 1:6DFC ld   (hl),0e0h
    lda #$E0
    sta (zHL1)
; 1:6DFE inc  e
    inc zE1
; 1:6DFF inc  e
    inc zE1
; 1:6E00 inc  e
    inc zE1
; 1:6E01 inc  e
    inc zE1
; 1:6E02 inc  e
    inc zE1
; 1:6E03 djnz L_6DF5
    dec zB1
    bne z_L_6DF5_x
; 1:6E05 ret
    rts
z_L_6E06_x:
; 1:6E06 ld   de,00000h
    stz zE1
    stz zD1
; 1:6E09 ld   hl,g_sprite_attrs_enemyA
    ldx #<($3E28)
    stx zL1
    ldx #>($3E28)
    stx zH1
; 1:6E0C ld   a,(g_enemyA_sat_count)
    lda $25A8
; 1:6E0F ld   b,a
    sta zB1
z_L_6E10_x:
; 1:6E10 ld   a,(hl)
    lda (zHL1)
; 1:6E11 cp   0e0h
    cmp #$E0
; 1:6E13 jr   z,L_6E20
    beq z_L_6E20_x
; 1:6E15 inc  d
    inc zD1
; 1:6E16 inc  d
    inc zD1
; 1:6E17 inc  d
    inc zD1
; 1:6E18 inc  d
    inc zD1
; 1:6E19 inc  l
    inc zL1
; 1:6E1A inc  l
    inc zL1
; 1:6E1B inc  l
    inc zL1
; 1:6E1C inc  l
    inc zL1
; 1:6E1D djnz L_6E10
    dec zB1
    bne z_L_6E10_x
; 1:6E1F ret
    rts
z_L_6E20_x:
; 1:6E20 ld   (hl),0e1h
    lda #$E1
    sta (zHL1)
; 1:6E22 call obj_set_sprite_sat_slot
    jsr z_obj_set_sprite_sat_slot_x
z_L_6E25_x:
; 1:6E25 ld   a,001h
    lda #$01
; 1:6E27 ld   (g_alloc_ok),a
    sta $3D11
; 1:6E2A ld   hl,(0e803h)
    ldx $3F03
    stx zL1
    ldx $3F03+1
    stx zH1
; 1:6E2D ld   a,(g_scratch)
    lda $3F00
; 1:6E30 ld   (hl),a
    sta (zHL1)
; 1:6E31 xor  a
    cla
; 1:6E32 inc  l
    inc zL1
; 1:6E33 ld   (hl),a
    sta (zHL1)
; 1:6E34 ld   de,(0e801h)
    ldx $3F01
    stx zE1
    ldx $3F01+1
    stx zD1
; 1:6E38 inc  l
    inc zL1
; 1:6E39 ld   (hl),a
    sta (zHL1)
; 1:6E3A inc  l
    inc zL1
; 1:6E3B ld   (hl),e
    sax
    lda zE1
    sta (zHL1)
    sax
; 1:6E3C inc  l
    inc zL1
; 1:6E3D ld   (hl),a
    sta (zHL1)
; 1:6E3E inc  l
    inc zL1
; 1:6E3F ld   (hl),d
    sax
    lda zD1
    sta (zHL1)
    sax
; 1:6E40 inc  l
    inc zL1
; 1:6E41 ld   (hl),001h
    sax
    lda #$01
    sta (zHL1)
    sax
; 1:6E43 ld   (ix+00bh),a
    ldy #$0B
    sta (zIX),y
; 1:6E46 ld   a,(g_scratch)
    lda $3F00
; 1:6E49 ld   hl,tbl_obj_a_health_base
    ldx #<(d_tbl_obj_a_health_base)
    stx zL1
    ldx #>(d_tbl_obj_a_health_base)
    stx zH1
; 1:6E4C call add_hl_a
    jsr z_add_hl_a_x
; 1:6E4F ld   a,(hl)
    lda (zHL1)
; 1:6E50 ld   (ix+012h),a
    ldy #$12
    sta (zIX),y
; 1:6E53 ld   (ix+013h),000h
    ldy #$13
    cla
    sta (zIX),y
; 1:6E57 ld   (ix+014h),001h
    ldy #$14
    lda #$01
    sta (zIX),y
; 1:6E5B ld   a,(0e805h)
    lda $3F05
; 1:6E5E ld   (ix+015h),a
    ldy #$15
    sta (zIX),y
; 1:6E61 ld   a,(g_scratch)
    lda $3F00
; 1:6E64 ld   b,000h
    stz zB1
; 1:6E66 cp   01bh
    cmp #$1B
; 1:6E68 jr   nc,L_6E71
    bcs z_L_6E71_x
; 1:6E6A ld   hl,tbl_obj_a_f16_base
    ldx #<(d_tbl_obj_a_f16_base)
    stx zL1
    ldx #>(d_tbl_obj_a_f16_base)
    stx zH1
; 1:6E6D call add_hl_a
    jsr z_add_hl_a_x
; 1:6E70 ld   b,(hl)
    lda (zHL1)
    sta zB1
z_L_6E71_x:
; 1:6E71 ld   (ix+016h),b
    ldy #$16
    lda zB1
    sta (zIX),y
; 1:6E74 ld   de,tbl_obj_a_colors
    ldx #<(d_tbl_obj_a_colors)
    stx zE1
    ldx #>(d_tbl_obj_a_colors)
    stx zD1
; 1:6E77 call obj_set_colors
    jsr z_obj_set_colors_x
; 1:6E7A ld   a,(ix+000h)
    lda (zIX)
; 1:6E7D dec  a
    dec a
; 1:6E7E call jump_inline_table
    asl a
    tax
    jmp (t_1_6E7E_x,x)
z_obj_set_colors_x:
; 1:6EF3 ld   a,(ix+000h)
    lda (zIX)
; 1:6EF6 call read_word_table_de
    jsr z_read_word_table_de_x
; 1:6EF9 ld   b,(ix+020h)
    ldy #$20
    lda (zIX),y
    sta zB1
; 1:6EFC ld   a,b
    lda zB1
; 1:6EFD and  a
; 1:6EFE ret  z
    bne r217
    rts
r217:
; 1:6EFF push ix
    ldx zIX+1
    phx
    ldx zIX
    phx
; 1:6F01 pop  hl
    plx
    stx zL1
    plx
    stx zH1
; 1:6F02 ld   a,l
    lda zL1
; 1:6F03 add  a,025h
    clc
    adc #$25
; 1:6F05 ld   l,a
    sta zL1
z_L_6F06_x:
; 1:6F06 ld   a,(de)
    lda (zDE1)
; 1:6F07 ld   (hl),a
    sta (zHL1)
; 1:6F08 inc  de
    inc zE1
    bne m218
    inc zD1
m218:
; 1:6F09 ld   a,l
    lda zL1
; 1:6F0A add  a,005h
    clc
    adc #$05
; 1:6F0C ld   l,a
    sta zL1
; 1:6F0D djnz L_6F06
    dec zB1
    bne z_L_6F06_x
; 1:6F0F ret
    rts
z_obj_set_sprite_sat_slot:
; 1:6F10 push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 1:6F11 ld   hl,(0e803h)
    ldx $3F03
    stx zL0
    ldx $3F03+1
    stx zH0
; 1:6F14 ld   a,e
    lda zE0
; 1:6F15 add  a,a
    asl a
; 1:6F16 add  a,a
    asl a
; 1:6F17 add  a,e
    clc
    adc zE0
; 1:6F18 add  a,021h
    clc
    adc #$21
; 1:6F1A call add_hl_a
    jsr z_add_hl_a
; 1:6F1D ld   (hl),d
    lda zD0
    sta (zHL0)
; 1:6F1E pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 1:6F1F ret
    rts
z_obj_set_sprite_sat_slot_x:
; 1:6F10 push hl
    ldx zH1
    phx
    ldx zL1
    phx
; 1:6F11 ld   hl,(0e803h)
    ldx $3F03
    stx zL1
    ldx $3F03+1
    stx zH1
; 1:6F14 ld   a,e
    lda zE1
; 1:6F15 add  a,a
    asl a
; 1:6F16 add  a,a
    asl a
; 1:6F17 add  a,e
    clc
    adc zE1
; 1:6F18 add  a,021h
    clc
    adc #$21
; 1:6F1A call add_hl_a
    jsr z_add_hl_a_x
; 1:6F1D ld   (hl),d
    lda zD1
    sta (zHL1)
; 1:6F1E pop  hl
    plx
    stx zL1
    plx
    stx zH1
; 1:6F1F ret
    rts
z_item_spawn:
; 1:73E1 ld   c,a
    sta zC0
; 1:73E2 push de
    ldx zD0
    phx
    ldx zE0
    phx
; 1:73E3 push bc
    ldx zB0
    phx
    ldx zC0
    phx
; 1:73E4 call item_check_limit
    jsr z_item_check_limit
; 1:73E7 pop  bc
    plx
    stx zC0
    plx
; 1:73E8 pop  de
    plx
    stx zE0
    plx
    stx zD0
; 1:73E9 ld   a,c
    lda zC0
; 1:73EA jr   nc,spawn_score_popup
    bcc z_spawn_score_popup
; 1:73EC push ix
    ldx zIX+1
    phx
    ldx zIX
    phx
; 1:73EE call item_spawn_kind
    jsr z_item_spawn_kind
; 1:73F1 pop  ix
    plx
    stx zIX
    plx
    stx zIX+1
; 1:73F3 ret
    rts
z_spawn_score_popup:
; 1:73F4 ld   c,02fh
    ldx #$2F
    stx zC0
; 1:73F6 push ix
    ldx zIX+1
    phx
    ldx zIX
    phx
; 1:73F8 call object_a_alloc
    jsr z_object_a_alloc
; 1:73FB pop  ix
    plx
    stx zIX
    plx
    stx zIX+1
; 1:73FD ret
    rts
z_item_spawn_kind:
; 1:73FE cp   006h
    cmp #$06
; 1:7400 jr   nz,L_7407
    bne z_L_7407
; 1:7402 ld   c,02dh
    ldx #$2D
    stx zC0
; 1:7404 jp   object_a_alloc
    jmp z_object_a_alloc
z_L_7407:
; 1:7407 cp   008h
    cmp #$08
; 1:7409 ld   c,02eh
    php
    ldx #$2E
    stx zC0
    plp
; 1:740B jp   z,object_a_alloc
    bne *+5
    jmp z_object_a_alloc
; 1:740E push de
    ldx zD0
    phx
    ldx zE0
    phx
; 1:740F push af
    pha
    php
; 1:7410 call item_spawn_tile_check
    jsr z_item_spawn_tile_check
; 1:7413 pop  bc
    php
    ply
    plx
    stx zC0
    plx
    stx zB0
    phy
    plp
; 1:7414 pop  de
    php
    ply
    plx
    stx zE0
    plx
    stx zD0
    phy
    plp
; 1:7415 ret  z
    bne r219
    rts
r219:
; 1:7416 push bc
    ldx zB0
    phx
    ldx zC0
    phx
; 1:7417 push de
    ldx zD0
    phx
    ldx zE0
    phx
; 1:7418 call item_find_free_slot
    jsr z_item_find_free_slot
; 1:741B pop  de
    php
    ply
    plx
    stx zE0
    plx
    stx zD0
    phy
    plp
; 1:741C pop  bc
    php
    ply
    plx
    plx
    stx zB0
    phy
    plp
; 1:741D ret  nz
    beq r220
    rts
r220:
; 1:741E ld   (hl),001h
    lda #$01
    sta (zHL0)
; 1:7420 inc  l
    inc zL0
; 1:7421 ld   (hl),b
    lda zB0
    sta (zHL0)
; 1:7422 inc  l
    inc zL0
; 1:7423 ld   a,(g_vscroll_px)
    lda $2485
; 1:7426 and  00fh
    and #$0F
; 1:7428 ld   c,a
    sta zC0
; 1:7429 add  a,e
    clc
    adc zE0
; 1:742A and  0f8h
    and #$F8
; 1:742C sub  c
    sec
    sbc zC0
; 1:742D ld   (hl),a
    sta (zHL0)
; 1:742E inc  l
    inc zL0
; 1:742F ld   a,d
    lda zD0
; 1:7430 and  0f8h
    and #$F8
; 1:7432 ld   (hl),a
    sta (zHL0)
; 1:7433 ret
    rts
z_item_spawn_tile_check:
; 1:7434 push ix
    ldx zIX+1
    phx
    ldx zIX
    phx
; 1:7436 pop  af
    ply
    pla
; 1:7437 sub hi(0D000h)
    sec
    sbc #>$2C00
; 1:7439 cp   004h
    cmp #$04
; 1:743B ret  c
    bcs r221
    rts
r221:
; 1:743C call screen_to_ring_addr
    jsr z_screen_to_ring_addr
; 1:743F xor  a
    cla
; 1:7440 cp   (hl)
    cmp (zHL0)
; 1:7441 ret  z
    bne r222
    rts
r222:
; 1:7442 inc  hl
    inc zL0
    bne m223
    inc zH0
m223:
; 1:7443 cp   (hl)
    cmp (zHL0)
; 1:7444 ret  z
    bne r224
    rts
r224:
; 1:7445 ld   de,00020h
    ldx #<($0020)
    stx zE0
    stz zD0
; 1:7448 add  hl,de
    clc
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
; 1:7449 res  2,h
    rmb2 zH0
; 1:744B cp   (hl)
    cmp (zHL0)
; 1:744C ret  z
    bne r225
    rts
r225:
; 1:744D dec  hl
    ldx zL0
    bne m226
    dec zH0
m226:
    dec zL0
; 1:744E cp   (hl)
    cmp (zHL0)
; 1:744F ret
    rts
z_item_find_free_slot:
; 1:749D ld   hl,g_items
    ldx #<($2A00)
    stx zL0
    ldx #>($2A00)
    stx zH0
; 1:74A0 ld   de,00010h
    ldx #<($0010)
    stx zE0
    stz zD0
; 1:74A3 ld   b,010h
    ldx #$10
    stx zB0
; 1:74A5 xor  a
    cla
z_L_74A6:
; 1:74A6 cp   (hl)
    cmp (zHL0)
; 1:74A7 ret  z
    bne r227
    rts
r227:
; 1:74A8 add  hl,de
    php
    clc
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
    plp
; 1:74A9 djnz L_74A6
    php
    dec zB0
    beq j228
    plp
    bra z_L_74A6
j228:
    plp
; 1:74AB ret
    rts
z_obj_b_find_free_slot_d300:
; 1:74AC ld   hl,g_enemyB_slot6
    ldx #<($2F00)
    stx zL0
    ldx #>($2F00)
    stx zH0
; 1:74AF ld   b,002h
    ldx #$02
    stx zB0
; 1:74B1 jr   L_74B8
    bra z_L_74B8
z_L_74B8:
; 1:74B8 ld   de,00080h
    ldx #<($0080)
    stx zE0
    stz zD0
; 1:74BB xor  a
    cla
z_L_74BC:
; 1:74BC cp   (hl)
    cmp (zHL0)
; 1:74BD ret  z
    bne r229
    rts
r229:
; 1:74BE add  hl,de
    php
    clc
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
    plp
; 1:74BF djnz L_74BC
    php
    dec zB0
    beq j230
    plp
    bra z_L_74BC
j230:
    plp
; 1:74C1 ret
    rts
z_obj_b_find_free_slot:
; 1:74B3 ld   b,006h
    ldx #$06
    stx zB0
; 1:74B5 ld   hl,g_enemyB
    ldx #<($2C00)
    stx zL0
    ldx #>($2C00)
    stx zH0
    bra z_L_74B8
z_spawn_state_clear:
; 1:74E7 xor  a
    cla
; 1:74E8 ld   (g_spawn_index),a
    sta $2900
; 1:74EB ld   hl,g_enemyB
    ldx #<($2C00)
    stx zL0
    ldx #>($2C00)
    stx zH0
; 1:74EE ld   de,00080h
    ldx #<($0080)
    stx zE0
    stz zD0
; 1:74F1 ld   b,008h
    ldx #$08
    stx zB0
; 1:74F3 call fill_zero_stride
    jsr z_fill_zero_stride
; 1:74F6 ld   hl,g_items
    ldx #<($2A00)
    stx zL0
    ldx #>($2A00)
    stx zH0
; 1:74F9 ld   de,00010h
    ldx #<($0010)
    stx zE0
    stz zD0
; 1:74FC ld   b,010h
    ldx #$10
    stx zB0
; 1:74FE call fill_zero_stride
    jsr z_fill_zero_stride
; 1:7501 ld   hl,g_bg_save_slots
    ldx #<($2980)
    stx zL0
    ldx #>($2980)
    stx zH0
; 1:7504 ld   bc,00017h
    ldx #<($0017)
    stx zC0
    stz zB0
; 1:7507 jp   mem_clear_bc_plus_1
    jmp z_mem_clear_bc_plus_1
z_spawn_state_clear_x:
; 1:74E7 xor  a
    cla
; 1:74E8 ld   (g_spawn_index),a
    sta $2900
; 1:74EB ld   hl,g_enemyB
    ldx #<($2C00)
    stx zL1
    ldx #>($2C00)
    stx zH1
; 1:74EE ld   de,00080h
    ldx #<($0080)
    stx zE1
    stz zD1
; 1:74F1 ld   b,008h
    ldx #$08
    stx zB1
; 1:74F3 call fill_zero_stride
    jsr z_fill_zero_stride_x
; 1:74F6 ld   hl,g_items
    ldx #<($2A00)
    stx zL1
    ldx #>($2A00)
    stx zH1
; 1:74F9 ld   de,00010h
    ldx #<($0010)
    stx zE1
    stz zD1
; 1:74FC ld   b,010h
    ldx #$10
    stx zB1
; 1:74FE call fill_zero_stride
    jsr z_fill_zero_stride_x
; 1:7501 ld   hl,g_bg_save_slots
    ldx #<($2980)
    stx zL1
    ldx #>($2980)
    stx zH1
; 1:7504 ld   bc,00017h
    ldx #<($0017)
    stx zC1
    stz zB1
; 1:7507 jp   mem_clear_bc_plus_1
    bra z_mem_clear_bc_plus_1_x
z_mem_clear_bc_plus_1_x:
; 0:5DE9 ld   e,l
    ldx zL1
    stx zE1
; 0:5DEA ld   d,h
    ldx zH1
    stx zD1
; 0:5DEB inc  de
    inc zE1
    bne m231
    inc zD1
m231:
; 0:5DEC ld   (hl),000h
    cla
    sta (zHL1)
; 0:5DEE ldir
    jsr n_ldir1
; 0:5DF0 ret
    rts
z_enemyB_update_all:
; 1:7537 ld   hl,g_enemyB
    ldx #<($2C00)
    stx zL0
    ldx #>($2C00)
    stx zH0
; 1:753A ld   b,008h
    ldx #$08
    stx zB0
z_L_753C:
; 1:753C ld   a,(hl)
    lda (zHL0)
; 1:753D or   a
; 1:753E jr   z,L_7547
    beq z_L_7547
; 1:7540 push bc
    ldx zB0
    phx
    ldx zC0
    phx
; 1:7541 push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 1:7542 call enemyB_update
    jsr z_enemyB_update
; 1:7545 pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 1:7546 pop  bc
    plx
    stx zC0
    plx
    stx zB0
z_L_7547:
; 1:7547 ld   de,00080h
    ldx #<($0080)
    stx zE0
    stz zD0
; 1:754A add  hl,de
    clc
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
; 1:754B djnz L_753C
    dec zB0
    bne z_L_753C
; 1:754D ret
    rts
z_enemyB_update:
; 1:754E push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 1:754F pop  ix
    plx
    stx zIX
    plx
    stx zIX+1
; 1:7551 ld   (ix+040h),b
    ldy #$40
    sax
    lda zB0
    sta (zIX),y
    sax
; 1:7554 ex   af,af'
    sta zA2
; 1:7555 ld   a,(g_scroll_delta)
    lda $2488
; 1:7558 inc  l
    inc zL0
; 1:7559 inc  l
    inc zL0
; 1:755A inc  l
    inc zL0
; 1:755B add  a,(hl)
    clc
    adc (zHL0)
; 1:755C ld   (hl),a
    sta (zHL0)
; 1:755D sub  0f0h
    sec
    sbc #$F0
; 1:755F cp   004h
    cmp #$04
; 1:7561 jr   c,L_75D1
    bcc z_L_75D1
; 1:7563 ex   af,af'
    ldx zA2
    sta zA2
    txa
; 1:7564 dec  a
    dec a
; 1:7565 call jump_inline_table
    asl a
    tax
    jmp (t_1_7565,x)
z_L_75D1:
; 1:75D1 dec  l
    dec zL0
; 1:75D2 dec  l
    dec zL0
; 1:75D3 dec  l
    dec zL0
    jmp z_L_75D4
z_enemyB_draw_all:
; 1:7601 ld   hl,g_enemyB
    ldx #<($2C00)
    stx zL0
    ldx #>($2C00)
    stx zH0
; 1:7604 ld   b,008h
    ldx #$08
    stx zB0
z_L_7606:
; 1:7606 ld   a,(hl)
    lda (zHL0)
; 1:7607 or   a
; 1:7608 jr   z,L_7611
    beq z_L_7611
; 1:760A push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 1:760B push bc
    ldx zB0
    phx
    ldx zC0
    phx
; 1:760C call obj_b_draw_parts
    jsr z_obj_b_draw_parts
    bbs0 zXP,z_i1_760F_7048_x
z_i1_760F_7048:
; 1:760F pop  bc
    plx
    stx zC0
    plx
    stx zB0
; 1:7610 pop  hl
    plx
    stx zL0
    plx
    stx zH0
z_L_7611:
; 1:7611 ld   de,00080h
    ldx #<($0080)
    stx zE0
    stz zD0
; 1:7614 add  hl,de
    clc
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
; 1:7615 djnz L_7606
    dec zB0
    bne z_L_7606
; 1:7617 ret
    rmb0 zXP
    rts
z_i1_760F_7048_x:
; 1:760F pop  bc
    plx
    stx zC1
    plx
    stx zB1
; 1:7610 pop  hl
    plx
    stx zL1
    plx
    stx zH1
z_L_7611_x:
; 1:7611 ld   de,00080h
    ldx #<($0080)
    stx zE1
    stz zD1
; 1:7614 add  hl,de
    clc
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
; 1:7615 djnz L_7606
    dec zB1
    bne z_L_7606_x
; 1:7617 ret
    smb0 zXP
    rts
z_L_7606_x:
; 1:7606 ld   a,(hl)
    lda (zHL1)
; 1:7607 or   a
; 1:7608 jr   z,L_7611
    beq z_L_7611_x
; 1:760A push hl
    ldx zH1
    phx
    ldx zL1
    phx
; 1:760B push bc
    ldx zB1
    phx
    ldx zC1
    phx
; 1:760C call obj_b_draw_parts
    jsr z_obj_b_draw_parts_x
    bbs0 zXP,z_i1_760F_7048_x
    bra z_i1_760F_7048
z_obj_b_draw_parts:
; 1:7618 push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 1:7619 pop  ix
    plx
    stx zIX
    plx
    stx zIX+1
; 1:761B inc  l
    inc zL0
; 1:761C inc  l
    inc zL0
; 1:761D inc  l
    inc zL0
; 1:761E ld   e,(hl)
    lda (zHL0)
    sta zE0
; 1:761F inc  l
    inc zL0
; 1:7620 inc  l
    inc zL0
; 1:7621 ld   d,(hl)
    lda (zHL0)
    sta zD0
; 1:7622 ld   (g_password_print_pos),de
    ldx zE0
    stx $3500
    ldx zD0
    stx $3500+1
; 1:7626 ld   de,0001bh
    ldx #<($001B)
    stx zE0
    stz zD0
; 1:7629 ld   b,004h
    ldx #$04
    stx zB0
z_L_762B:
; 1:762B add  hl,de
    clc
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
; 1:762C ld   a,(hl)
    lda (zHL0)
; 1:762D or   a
; 1:762E ret  z
    bne r232
    rmb0 zXP
    rts
r232:
; 1:762F jp   p,L_7639
    bpl z_L_7639
; 1:7632 push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 1:7633 push bc
    ldx zB0
    phx
    ldx zC0
    phx
; 1:7634 call obj_b_part_draw_dispatch
    jsr z_obj_b_part_draw_dispatch
    bbs0 zXP,z_i1_7637_7074_x
z_i1_7637_7074:
; 1:7637 pop  bc
    plx
    stx zC0
    plx
    stx zB0
; 1:7638 pop  hl
    plx
    stx zL0
    plx
    stx zH0
z_L_7639:
; 1:7639 ld   de,00008h
    ldx #<($0008)
    stx zE0
    stz zD0
; 1:763C djnz L_762B
    dec zB0
    bne z_L_762B
; 1:763E ret
    rmb0 zXP
    rts
z_i1_7637_7074_x:
; 1:7637 pop  bc
    plx
    stx zC1
    plx
    stx zB1
; 1:7638 pop  hl
    plx
    stx zL1
    plx
    stx zH1
z_L_7639_x:
; 1:7639 ld   de,00008h
    ldx #<($0008)
    stx zE1
    stz zD1
; 1:763C djnz L_762B
    dec zB1
    bne z_L_762B_x
; 1:763E ret
    smb0 zXP
    rts
z_L_762B_x:
; 1:762B add  hl,de
    clc
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
; 1:762C ld   a,(hl)
    lda (zHL1)
; 1:762D or   a
; 1:762E ret  z
    bne r233
    smb0 zXP
    rts
r233:
; 1:762F jp   p,L_7639
    bpl z_L_7639_x
; 1:7632 push hl
    ldx zH1
    phx
    ldx zL1
    phx
; 1:7633 push bc
    ldx zB1
    phx
    ldx zC1
    phx
; 1:7634 call obj_b_part_draw_dispatch
    jsr z_obj_b_part_draw_dispatch_x
    bbs0 zXP,z_i1_7637_7074_x
    bra z_i1_7637_7074
z_obj_b_draw_parts_x:
; 1:7618 push hl
    ldx zH1
    phx
    ldx zL1
    phx
; 1:7619 pop  ix
    plx
    stx zIX
    plx
    stx zIX+1
; 1:761B inc  l
    inc zL1
; 1:761C inc  l
    inc zL1
; 1:761D inc  l
    inc zL1
; 1:761E ld   e,(hl)
    lda (zHL1)
    sta zE1
; 1:761F inc  l
    inc zL1
; 1:7620 inc  l
    inc zL1
; 1:7621 ld   d,(hl)
    lda (zHL1)
    sta zD1
; 1:7622 ld   (g_password_print_pos),de
    ldx zE1
    stx $3500
    ldx zD1
    stx $3500+1
; 1:7626 ld   de,0001bh
    ldx #<($001B)
    stx zE1
    stz zD1
; 1:7629 ld   b,004h
    ldx #$04
    stx zB1
    bra z_L_762B_x
z_obj_b_part_draw_dispatch:
; 1:763F and  00fh
    and #$0F
; 1:7641 ret  z
    bne r234
    rmb0 zXP
    rts
r234:
; 1:7642 ld   (hl),a
    sta (zHL0)
; 1:7643 inc  hl
    inc zL0
    bne m235
    inc zH0
m235:
; 1:7644 dec  a
    dec a
; 1:7645 exx
; 1:7646 call jump_inline_table
    asl a
    tax
    jmp (t_1_7646_x,x)
z_obj_b_part_draw_dispatch_x:
; 1:763F and  00fh
    and #$0F
; 1:7641 ret  z
    bne r236
    smb0 zXP
    rts
r236:
; 1:7642 ld   (hl),a
    sta (zHL1)
; 1:7643 inc  hl
    inc zL1
    bne m237
    inc zH1
m237:
; 1:7644 dec  a
    dec a
; 1:7645 exx
; 1:7646 call jump_inline_table
    asl a
    tax
    jmp (t_1_7646,x)
z_bg_save_vram_pos_from_ix40:
; 1:7707 ld   a,(ix+040h)
    ldy #$40
    lda (zIX),y
; 1:770A ld   l,a
    sta zL0
; 1:770B ld   a,l
    lda zL0
; 1:770C add  a,a
    asl a
; 1:770D add  a,a
    asl a
; 1:770E add  a,a
    asl a
; 1:770F ld   c,a
    sta zC0
; 1:7710 and  0f0h
    and #$F0
; 1:7712 ld   d,a
    sta zD0
; 1:7713 ld   a,c
    lda zC0
; 1:7714 and  008h
    and #$08
; 1:7716 add  a,a
    asl a
; 1:7717 add  a,0c0h
    clc
    adc #$C0
; 1:7719 ld   e,a
    sta zE0
; 1:771A xor  a
; 1:771B ret
    rts
z_bg_save_vram_pos_from_ix40_x:
; 1:7707 ld   a,(ix+040h)
    ldy #$40
    lda (zIX),y
; 1:770A ld   l,a
    sta zL1
; 1:770B ld   a,l
    lda zL1
; 1:770C add  a,a
    asl a
; 1:770D add  a,a
    asl a
; 1:770E add  a,a
    asl a
; 1:770F ld   c,a
    sta zC1
; 1:7710 and  0f0h
    and #$F0
; 1:7712 ld   d,a
    sta zD1
; 1:7713 ld   a,c
    lda zC1
; 1:7714 and  008h
    and #$08
; 1:7716 add  a,a
    asl a
; 1:7717 add  a,0c0h
    clc
    adc #$C0
; 1:7719 ld   e,a
    sta zE1
; 1:771A xor  a
; 1:771B ret
    rts
z_obj_b_part_read_copy_params:
; 1:7739 ld   a,(g_password_print_pos)
    lda $3500
; 1:773C add  a,(hl)
    clc
    adc (zHL0)
; 1:773D ld   e,a
    sta zE0
; 1:773E ld   a,(g_vscroll_px)
    lda $2485
; 1:7741 add  a,e
    clc
    adc zE0
; 1:7742 ld   e,a
    sta zE0
; 1:7743 inc  l
    inc zL0
; 1:7744 ld   a,(0e901h)
    lda $3501
; 1:7747 add  a,(hl)
    clc
    adc (zHL0)
; 1:7748 ld   d,a
    sta zD0
; 1:7749 inc  l
    inc zL0
; 1:774A ld   c,(hl)
    lda (zHL0)
    sta zC0
; 1:774B inc  l
    inc zL0
; 1:774C ld   b,(hl)
    lda (zHL0)
    sta zB0
; 1:774D inc  l
    inc zL0
; 1:774E push de
    ldx zD0
    phx
    ldx zE0
    phx
; 1:774F ld   e,(hl)
    lda (zHL0)
    sta zE0
; 1:7750 inc  l
    inc zL0
; 1:7751 ld   d,(hl)
    lda (zHL0)
    sta zD0
; 1:7752 ex   de,hl
    ldx zE0
    stx zL0
    ldx zD0
    stx zH0
; 1:7753 pop  de
    plx
    stx zE0
    plx
    stx zD0
; 1:7754 ret
    rts
z_obj_b_part_read_copy_params_x:
; 1:7739 ld   a,(g_password_print_pos)
    lda $3500
; 1:773C add  a,(hl)
    clc
    adc (zHL1)
; 1:773D ld   e,a
    sta zE1
; 1:773E ld   a,(g_vscroll_px)
    lda $2485
; 1:7741 add  a,e
    clc
    adc zE1
; 1:7742 ld   e,a
    sta zE1
; 1:7743 inc  l
    inc zL1
; 1:7744 ld   a,(0e901h)
    lda $3501
; 1:7747 add  a,(hl)
    clc
    adc (zHL1)
; 1:7748 ld   d,a
    sta zD1
; 1:7749 inc  l
    inc zL1
; 1:774A ld   c,(hl)
    lda (zHL1)
    sta zC1
; 1:774B inc  l
    inc zL1
; 1:774C ld   b,(hl)
    lda (zHL1)
    sta zB1
; 1:774D inc  l
    inc zL1
; 1:774E push de
    ldx zD1
    phx
    ldx zE1
    phx
; 1:774F ld   e,(hl)
    lda (zHL1)
    sta zE1
; 1:7750 inc  l
    inc zL1
; 1:7751 ld   d,(hl)
    lda (zHL1)
    sta zD1
; 1:7752 ex   de,hl
    ldx zE1
    stx zL1
    ldx zD1
    stx zH1
; 1:7753 pop  de
    plx
    stx zE1
    plx
    stx zD1
; 1:7754 ret
    rts
z_set_vx:
; 1:7931 ld   (ix+009h),e
    ldy #$09
    lda zE0
    sta (zIX),y
; 1:7934 ld   (ix+00ah),d
    ldy #$0A
    lda zD0
    sta (zIX),y
; 1:7937 ret
    rts
z_calc_aimed_velocity_with_speed:
; 1:7948 ld   e,(ix+003h)
    ldy #$03
    sax
    lda (zIX),y
    sta zE0
    sax
; 1:794B ld   d,(ix+005h)
    ldy #$05
    sax
    lda (zIX),y
    sta zD0
    sax
; 1:794E cp   0f0h
    cmp #$F0
; 1:7950 jr   nc,L_7956
    bcs z_L_7956
; 1:7952 ld   hl,g_rank
    ldx #<($25AA)
    stx zL0
    ldx #>($25AA)
    stx zH0
; 1:7955 add  a,(hl)
    clc
    adc (zHL0)
z_L_7956:
; 1:7956 ld   (g_scratch),a
    sta $3F00
; 1:7959 call calc_aim_angle_to_player
    jsr z_calc_aim_angle_to_player
; 1:795C ld   a,(0e808h)
    lda $3F08
; 1:795F ld   e,a
    sta zE0
; 1:7960 ld   d,000h
    stz zD0
; 1:7962 ld   a,e
    lda zE0
; 1:7963 sub  03fh
    sec
    sbc #$3F
; 1:7965 neg
    eor #$FF
    inc a
; 1:7967 ld   hl,tbl_sine
    ldx #<(d_tbl_sine)
    stx zL0
    ldx #>(d_tbl_sine)
    stx zH0
; 1:796A push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 1:796B add  hl,de
    clc
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
; 1:796C ld   c,(hl)
    sax
    lda (zHL0)
    sta zC0
    sax
; 1:796D pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 1:796E ld   e,a
    sta zE0
; 1:796F add  hl,de
    clc
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
; 1:7970 ld   a,(hl)
    lda (zHL0)
; 1:7971 ld   (0e807h),a
    sta $3F07
; 1:7974 ld   e,c
    ldx zC0
    stx zE0
; 1:7975 call scale_speed_by_sine
    jsr z_scale_speed_by_sine
; 1:7978 ld   a,(0e801h)
    lda $3F01
; 1:797B and  a
; 1:797C call nz,neg_de
    beq r238
    jsr z_neg_de
r238:
; 1:797F ld   (0e803h),de
    ldx zE0
    stx $3F03
    ldx zD0
    stx $3F03+1
; 1:7983 ld   a,(0e807h)
    lda $3F07
; 1:7986 ld   e,a
    sta zE0
; 1:7987 call scale_speed_by_sine
    jsr z_scale_speed_by_sine
; 1:798A ld   a,(0e802h)
    lda $3F02
; 1:798D and  a
; 1:798E call nz,neg_de
    beq r239
    jsr z_neg_de
r239:
; 1:7991 ld   hl,(0e803h)
    ldx $3F03
    stx zL0
    ldx $3F03+1
    stx zH0
; 1:7994 ret
    rts
z_calc_aim_angle_to_player:
; 1:7995 ld   a,(g_player_y)
    lda $260B
; 1:7998 ld   (0e80ah),a
    sta $3F0A
; 1:799B ld   a,(g_player_x)
    lda $2609
; 1:799E ld   (0e80bh),a
    sta $3F0B
; 1:79A1 ld   hl,0e801h
    ldx #<($3F01)
    stx zL0
    ldx #>($3F01)
    stx zH0
; 1:79A4 ld   (hl),000h
    cla
    sta (zHL0)
; 1:79A6 ld   a,(0e80ah)
    lda $3F0A
; 1:79A9 sub  e
    sec
    sbc zE0
; 1:79AA jr   nc,L_79AF
    bcc j240
    clc
    bra z_L_79AF
j240:
; 1:79AC neg
    eor #$FF
    clc
    adc #$01
; 1:79AE inc  (hl)
    sax
    lda (zHL0)
    inc a
    sta (zHL0)
    sax
    bcs n241a
    sec
    bra n241b
n241a: clc
n241b:
z_L_79AF:
; 1:79AF inc  hl
    inc zL0
    bne m242
    inc zH0
m242:
; 1:79B0 ld   (hl),000h
    sax
    cla
    sta (zHL0)
    sax
; 1:79B2 rra
    ror a
; 1:79B3 rra
    ror a
; 1:79B4 and  038h
    and #$38
; 1:79B6 ld   e,a
    sta zE0
; 1:79B7 ld   a,(0e80bh)
    lda $3F0B
; 1:79BA sub  d
    sec
    sbc zD0
; 1:79BB jr   nc,L_79C0
    bcc j243
    clc
    bra z_L_79C0
j243:
; 1:79BD neg
    eor #$FF
    clc
    adc #$01
; 1:79BF inc  (hl)
    sax
    lda (zHL0)
    inc a
    sta (zHL0)
    sax
    bcs n244a
    sec
    bra n244b
n244a: clc
n244b:
z_L_79C0:
; 1:79C0 rra
    ror a
; 1:79C1 rra
    ror a
; 1:79C2 rra
    ror a
; 1:79C3 rra
    ror a
; 1:79C4 rra
    ror a
; 1:79C5 and  007h
    and #$07
; 1:79C7 add  a,e
    clc
    adc zE0
; 1:79C8 ld   hl,tbl_atan
    ldx #<(d_tbl_atan)
    stx zL0
    ldx #>(d_tbl_atan)
    stx zH0
; 1:79CB call add_hl_a
    jsr z_add_hl_a
; 1:79CE ld   a,(hl)
    lda (zHL0)
; 1:79CF ld   (0e808h),a
    sta $3F08
; 1:79D2 ld   c,a
    sta zC0
; 1:79D3 ld   hl,(0e801h)
    ldx $3F01
    stx zL0
    ldx $3F01+1
    stx zH0
; 1:79D6 ld   a,h
    lda zH0
; 1:79D7 ld   b,000h
    stz zB0
; 1:79D9 and  a
; 1:79DA jr   z,L_79DE
    beq z_L_79DE
; 1:79DC ld   b,080h
    ldx #$80
    stx zB0
z_L_79DE:
; 1:79DE cp   l
    cmp zL0
; 1:79DF ld   a,c
    php
    lda zC0
    plp
; 1:79E0 jr   z,L_79E4
    beq z_L_79E4
; 1:79E2 neg
    eor #$FF
    inc a
z_L_79E4:
; 1:79E4 add  a,b
    clc
    adc zB0
; 1:79E5 ld   (0e809h),a
    sta $3F09
; 1:79E8 ret
    rts
z_neg_de:
; 1:79E9 ld   a,d
    lda zD0
; 1:79EA cpl
    eor #$FF
; 1:79EB ld   d,a
    sta zD0
; 1:79EC ld   a,e
    lda zE0
; 1:79ED cpl
    eor #$FF
; 1:79EE ld   e,a
    sta zE0
; 1:79EF inc  de
    inc zE0
    bne m245
    inc zD0
m245:
; 1:79F0 ret
    rts
z_scale_speed_by_sine:
; 1:79F1 ld   a,(g_scratch)
    lda $3F00
; 1:79F4 ld   h,a
    sta zH0
; 1:79F5 call mul8_h_by_e
    jsr z_mul8_h_by_e
; 1:79F8 xor  a
    cla
; 1:79F9 add  hl,hl
    asl zL0
    rol zH0
; 1:79FA adc  a,a
    rol a
; 1:79FB add  hl,hl
    asl zL0
    rol zH0
; 1:79FC adc  a,a
    rol a
; 1:79FD add  hl,hl
    asl zL0
    rol zH0
; 1:79FE adc  a,a
    rol a
; 1:79FF ld   l,h
    ldx zH0
    stx zL0
; 1:7A00 ld   h,a
    sta zH0
; 1:7A01 ex   de,hl
    ldx zL0
    stx zE0
    ldx zH0
    stx zD0
; 1:7A02 ret
    rts
z_mul8_h_by_e:
; 1:7A03 ld   b,008h
    ldx #$08
    stx zB0
; 1:7A05 ld   l,000h
    stz zL0
; 1:7A07 ld   d,l
    ldx zL0
    stx zD0
z_L_7A08:
; 1:7A08 add  hl,hl
    asl zL0
    rol zH0
; 1:7A09 jr   nc,L_7A0C
    bcc z_L_7A0C
; 1:7A0B add  hl,de
    clc
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
z_L_7A0C:
; 1:7A0C djnz L_7A08
    dec zB0
    bne z_L_7A08
; 1:7A0E ret
    rts
z_enemyA_array_clear:
; 1:7B01 ld   hl,g_enemyA
    ldx #<($3400)
    stx zL0
    ldx #>($3400)
    stx zH0
; 1:7B04 ld   bc,004ffh
    ldx #<($04FF)
    stx zC0
    ldx #>($04FF)
    stx zB0
; 1:7B07 jp   mem_clear_bc_plus_1
    jmp z_mem_clear_bc_plus_1
z_enemyA_array_clear_x:
; 1:7B01 ld   hl,g_enemyA
    ldx #<($3400)
    stx zL1
    ldx #>($3400)
    stx zH1
; 1:7B04 ld   bc,004ffh
    ldx #<($04FF)
    stx zC1
    ldx #>($04FF)
    stx zB1
; 1:7B07 jp   mem_clear_bc_plus_1
    jmp z_mem_clear_bc_plus_1_x
z_item_draw_icon:
; 1:7B66 add  a,01fh
    clc
    adc #$1F
z_L_7B68:
; 1:7B68 call tile16_index_to_sheet_xy
    jsr z_tile16_index_to_sheet_xy
; 1:7B6B push de
    ldx zD0
    phx
    ldx zE0
    phx
; 1:7B6C inc  l
    inc zL0
; 1:7B6D ld   a,(g_vscroll_px)
    lda $2485
; 1:7B70 add  a,(hl)
    clc
    adc (zHL0)
; 1:7B71 inc  l
    inc zL0
; 1:7B72 ld   d,(hl)
    sax
    lda (zHL0)
    sta zD0
    sax
; 1:7B73 ld   e,a
    sta zE0
; 1:7B74 pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 1:7B75 ld   bc,01010h
    ldx #<($1010)
    stx zC0
    ldx #>($1010)
    stx zB0
; 1:7B78 ld   a,048h
    lda #$48
; 1:7B7A jp   vdp_copy_logical_wrap_dy
    jmp q_vdp_copy_logical_wrap_dy
z_item_check_limit:
; 1:7F62 ld   a,c
    lda zC0
; 1:7F63 dec  a
    dec a
; 1:7F64 add  a,a
    asl a
; 1:7F65 add  a,a
    asl a
; 1:7F66 ld   l,a
    sta zL0
; 1:7F67 ld   h,000h
    stz zH0
; 1:7F69 ld   de,g_item_speed_lv
    ldx #<($2650)
    stx zE0
    ldx #>($2650)
    stx zD0
; 1:7F6C add  hl,de
    clc
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
; 1:7F6D ld   a,(hl)
    lda (zHL0)
; 1:7F6E ex   de,hl
    ldx zL0
    stx zE0
    ldx zH0
    stx zD0
; 1:7F6F ld   b,000h
    stz zB0
; 1:7F71 ld   hl,tbl_item_limit
    ldx #<(d_tbl_item_limit)
    stx zL0
    ldx #>(d_tbl_item_limit)
    stx zH0
; 1:7F74 add  hl,bc
    clc
    sax
    lda zL0
    adc zC0
    sta zL0
    lda zH0
    adc zB0
    sta zH0
    sax
; 1:7F75 cp   (hl)
    cmp (zHL0)
; 1:7F76 ex   de,hl
; 1:7F77 ret
    bcs n246a
    sec
    bra n246b
n246a: clc
n246b:
    rts
z_clear_timed_item_effects:
; 2:80CF ld   a,(g_scroll_stop_timer)
    lda $2680
; 2:80D2 ld   b,a
    sta zB0
; 2:80D3 xor  a
    cla
; 2:80D4 ld   (g_invincible_timer),a
    sta $2658
; 2:80D7 ld   (g_ram_timer),a
    sta $2660
; 2:80DA ld   (g_item_0c),a
    sta $267C
; 2:80DD ld   (g_scroll_stop_timer),a
    sta $2680
; 2:80E0 ld   a,b
    lda zB0
; 2:80E1 or   a
; 2:80E2 ld   a,000h
    cla
; 2:80E4 jr   nz,L_80E9
    bne z_L_80E9
; 2:80E6 ld   (g_snd_save_lock),a
    sta $22F2
z_L_80E9:
; 2:80E9 ld   (g_snd_saved0_id),a
    sta $2292
; 2:80EC ld   (g_snd_saved1_id),a
    sta $22B2
; 2:80EF ld   (g_snd_saved2_id),a
    sta $22D2
; 2:80F2 ret
    rts
z_L_8186:
; 2:818F call tile16_index_to_sheet_xy
    jsr z_tile16_index_to_sheet_xy
; 2:8192 ex   de,hl
    ldx zL0
    ldy zE0
    stx zE0
    sty zL0
    ldx zH0
    ldy zD0
    stx zD0
    sty zH0
; 2:8193 ld   bc,01010h
    ldx #<($1010)
    stx zC0
    ldx #>($1010)
    stx zB0
; 2:8196 ld   a,048h
    lda #$48
; 2:8198 jp   vdp_copy_logical_scrolled
    jmp q_vdp_copy_logical_scrolled
z_tile16_index_to_sheet_xy:
; 2:819B ld   c,a
    sta zC0
; 2:819C and  00fh
    and #$0F
; 2:819E add  a,a
    asl a
; 2:819F add  a,a
    asl a
; 2:81A0 add  a,a
    asl a
; 2:81A1 add  a,a
    asl a
; 2:81A2 ld   d,a
    sta zD0
; 2:81A3 ld   a,c
    lda zC0
; 2:81A4 and  0f0h
    and #$F0
; 2:81A6 add  a,090h
    clc
    adc #$90
; 2:81A8 ld   e,a
    sta zE0
; 2:81A9 ret
    rts
z_area_map_draw_layout:
; 2:82DB ld   hl,tilescript_area_map
    ldx #<($0001)
    stx zL0
    ldx #>($0001)
    stx zH0
; 2:82DE ld   a,004h
; 2:82E0 call load_tiles_at_block
    jsr q_load_tiles_at_block
; 2:82E3 ld   hl,03816h
    ldx #<($3816)
    stx zL0
    ldx #>($3816)
    stx zH0
; 2:82E6 ld   bc,03264h
    ldx #<($3264)
    stx zC0
    ldx #>($3264)
    stx zB0
; 2:82E9 ld   a,(g_vscroll_px)
    lda $2485
; 2:82EC add  a,l
    clc
    adc zL0
; 2:82ED ld   l,a
    sta zL0
; 2:82EE ld   a,0ffh
    lda #$FF
; 2:82F0 ld   d,000h
    stz zD0
; 2:82F2 call vdp_fill_rect_wrap_dy
    jsr q_vdp_fill_rect_wrap_dy
; 2:82F5 ld   a,009h
; 2:82F7 call set_bank_A000
; 2:82FA ld   a,(g_stage)
    lda $2581
; 2:82FD dec  a
    dec a
; 2:82FE ld   hl,tbl_area_map_layout_ptr
    ldx #<(d_tbl_area_map_layout_ptr)
    stx zL0
    ldx #>(d_tbl_area_map_layout_ptr)
    stx zH0
; 2:8301 call read_word_table_hl
    jsr z_read_word_table_hl
; 2:8304 ld   de,03818h
    ldx #<($3818)
    stx zE0
    ldx #>($3818)
    stx zD0
; 2:8307 ld   bc,0070ch
    ldx #<($070C)
    stx zC0
    ldx #>($070C)
    stx zB0
; 2:830A call draw_tile_rect_scrolled
    jsr z_draw_tile_rect_scrolled
; 2:830D ld   a,003h
; 2:830F jp   set_bank_A000
    rts
z_area_map_blink_player_marker:
; 2:831E ld   a,(g_player_x)
    lda $2609
; 2:8321 srl  a
    lsr a
; 2:8323 srl  a
    lsr a
; 2:8325 srl  a
    lsr a
; 2:8327 srl  a
    lsr a
; 2:8329 ld   c,a
    sta zC0
; 2:832A ld   a,(g_column)
    lda $2583
; 2:832D ld   b,a
    sta zB0
; 2:832E add  a,a
    asl a
; 2:832F add  a,a
    asl a
; 2:8330 add  a,a
    asl a
; 2:8331 add  a,a
    asl a
; 2:8332 add  a,b
    clc
    adc zB0
; 2:8333 add  a,c
    clc
    adc zC0
; 2:8334 add  a,038h
    clc
    adc #$38
; 2:8336 ld   d,a
    sta zD0
; 2:8337 ld   a,(g_scroll_pos)
    lda $2402
; 2:833A neg
    eor #$FF
    inc a
; 2:833C add  a,0c0h
    clc
    adc #$C0
; 2:833E ld   l,a
    sta zL0
; 2:833F ld   h,000h
    stz zH0
; 2:8341 ld   a,(g_player_y)
    lda $260B
; 2:8344 rrca
    lsr a
; 2:8345 rrca
    lsr a
; 2:8346 rrca
    lsr a
; 2:8347 and  01fh
    and #$1F
; 2:8349 ld   c,a
    sta zC0
; 2:834A ld   b,000h
    stz zB0
; 2:834C add  hl,bc
    clc
    lda zL0
    adc zC0
    sta zL0
    lda zH0
    adc zB0
    sta zH0
; 2:834D ld   bc,000c0h
    ldx #<($00C0)
    stx zC0
    stz zB0
; 2:8350 add  hl,bc
    clc
    lda zL0
    adc zC0
    sta zL0
    lda zH0
    adc zB0
    sta zH0
; 2:8351 call hl_mod_bc
    jsr z_hl_mod_bc
; 2:8354 ld   a,l
    lda zL0
; 2:8355 or   a
; 2:8356 rra
    lsr a
; 2:8357 add  a,018h
    clc
    adc #$18
; 2:8359 ld   e,a
    sta zE0
; 2:835A ld   a,(g_vscroll_px)
    lda $2485
; 2:835D add  a,e
    clc
    adc zE0
; 2:835E ld   e,a
    sta zE0
; 2:835F ex   de,hl
    ldx zL0
    ldy zE0
    stx zE0
    sty zL0
    ldx zD0
    stx zH0
; 2:8360 ld   a,(g_frame_counter)
    lda $2303
; 2:8363 and  004h
    and #$04
; 2:8365 ld   a,0ffh
    php
    lda #$FF
    plp
; 2:8367 jr   z,L_836B
    beq z_L_836B
; 2:8369 ld   a,0cch
    lda #$CC
z_L_836B:
; 2:836B ld   bc,00202h
    ldx #<($0202)
    stx zC0
    ldx #>($0202)
    stx zB0
; 2:836E ld   d,000h
    stz zD0
; 2:8370 jp   vdp_fill_rect_wrap_dy
    jmp q_vdp_fill_rect_wrap_dy
z_hl_mod_bc:
; 2:8373 call cp_hl_bc
    jsr z_cp_hl_bc
; 2:8376 ret  c
    bcc r247
    rts
r247:
; 2:8377 or   a
; 2:8378 sbc  hl,bc
    sec
    lda zL0
    sbc zC0
    sta zL0
    lda zH0
    sbc zB0
    sta zH0
; 2:837A jr   hl_mod_bc
    bra z_hl_mod_bc
z_stage_map_draw_nodes:
; 2:837C call stage_map_make_cursor_block
    jsr z_stage_map_make_cursor_block
; 2:837F ld   hl,palette_stage_map
    ldx #<(d_palette_stage_map)
    stx zL0
    ldx #>(d_palette_stage_map)
    stx zH0
; 2:8382 call palette_load_list_banked4
    jsr z_palette_load_list_banked4
; 2:8385 ld   hl,g_probes
    ldx #<($3000)
    stx zL0
    ldx #>($3000)
    stx zH0
; 2:8388 ld   bc,003ffh
    ldx #<($03FF)
    stx zC0
    ldx #>($03FF)
    stx zB0
; 2:838B call mem_clear_bc_plus_1
    jsr z_mem_clear_bc_plus_1
; 2:838E ld   a,(g_warp_tickets)
    lda $2684
; 2:8391 or   a
; 2:8392 ld   a,006h
    php
    lda #$06
    plp
; 2:8394 jr   nz,L_8399
    bne z_L_8399
; 2:8396 ld   a,(g_stage_map_count)
    lda $2678
z_L_8399:
; 2:8399 or   a
    ora #$00
; 2:839A ret  z
    bne r248
    rts
r248:
; 2:839B cp   006h
    cmp #$06
; 2:839D jr   c,L_83A1
    bcc z_L_83A1
; 2:839F ld   a,006h
    lda #$06
z_L_83A1:
; 2:83A1 ld   b,a
    sta zB0
; 2:83A2 ld   c,000h
    stz zC0
z_L_83A4:
; 2:83A4 ld   a,c
    lda zC0
; 2:83A5 inc  c
    inc zC0
; 2:83A6 ld   hl,tbl_stage_map_node_ptr
    ldx #<(d_tbl_stage_map_node_ptr)
    stx zL0
    ldx #>(d_tbl_stage_map_node_ptr)
    stx zH0
; 2:83A9 call read_word_table_hl
    jsr z_read_word_table_hl
; 2:83AC push bc
    ldx zB0
    phx
    ldx zC0
    phx
; 2:83AD call stage_map_draw_node_tiles
    jsr z_stage_map_draw_node_tiles
; 2:83B0 pop  bc
    plx
    stx zC0
    plx
    stx zB0
; 2:83B1 djnz L_83A4
    dec zB0
    bne z_L_83A4
; 2:83B3 ret
    rts
z_stage_map_draw_node_tiles:
; 2:83D1 call stage_map_read_node_record
    jsr z_stage_map_read_node_record
; 2:83D4 ld   h,b
    ldx zB0
    stx zH0
; 2:83D5 ld   l,c
    ldx zC0
    stx zL0
; 2:83D6 ld   bc,00606h
    ldx #<($0606)
    stx zC0
    ldx #>($0606)
    stx zB0
; 2:83D9 ex   de,hl
    ldx zL0
    ldy zE0
    stx zE0
    sty zL0
    ldx zH0
    ldy zD0
    stx zD0
    sty zH0
; 2:83DA push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 2:83DB ld   a,009h
; 2:83DD call set_bank_A000
; 2:83E0 pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 2:83E1 call copy_tile_rect_to_buffer_ea00
    jsr z_copy_tile_rect_to_buffer_ea00
; 2:83E4 ld   a,003h
; 2:83E6 jp   set_bank_A000
    rts
z_stage_map_read_node_record:
; 2:83FF ld   de,04020h
    ldx #<($4020)
    stx zE0
    ldx #>($4020)
    stx zD0
; 2:8402 ld   a,(hl)
    lda (zHL0)
; 2:8403 inc  hl
    inc zL0
    bne m249
    inc zH0
m249:
; 2:8404 add  a,e
    clc
    adc zE0
; 2:8405 ld   c,a
    sta zC0
; 2:8406 ld   a,(hl)
    lda (zHL0)
; 2:8407 inc  hl
    inc zL0
    bne m250
    inc zH0
m250:
; 2:8408 add  a,d
    clc
    adc zD0
; 2:8409 ld   b,a
    sta zB0
; 2:840A ld   e,(hl)
    lda (zHL0)
    sta zE0
; 2:840B inc  hl
    inc zL0
    bne m251
    inc zH0
m251:
; 2:840C ld   d,(hl)
    lda (zHL0)
    sta zD0
; 2:840D inc  hl
; 2:840E ld   a,(hl)
; 2:840F ret
    rts
z_stage_map_make_cursor_block:
; 2:8410 ld   hl,0c0b0h
    ldx #<($C0B0)
    stx zL0
    ldx #>($C0B0)
    stx zH0
; 2:8413 ld   bc,01010h
    ldx #<($1010)
    stx zC0
    ldx #>($1010)
    stx zB0
; 2:8416 ld   d,001h
    ldx #$01
    stx zD0
; 2:8418 ld   a,077h
    lda #$77
; 2:841A call vdp_fill_rect_wrap_dy
    jsr q_vdp_fill_rect_wrap_dy
; 2:841D ret
    rts
z_load_stage_map_tiles:
; 2:8449 ld   hl,tilescript_stage_map
    ldx #<($0002)
    stx zL0
    ldx #>($0002)
    stx zH0
; 2:844C ld   a,004h
; 2:844E jp   load_tiles_at_block
    jmp q_load_tiles_at_block
z_map_screen_save_window:
; 2:8451 ld   a,(g_vscroll_px)
    lda $2485
; 2:8454 add  a,l
; 2:8455 ld   l,a
; 2:8456 ld   de,00030h
; 2:8459 ld   a,004h
; 2:845B call win_save
    jsr q_win_save
; 2:845E ld   a,(g_scroll_freeze)
    lda $2384
; 2:8461 set  1,a
    ora #$02
; 2:8463 ld   (g_scroll_freeze),a
    sta $2384
; 2:8466 jp   vdp_wait_command_end
    rts
z_map_screen_restore_window:
; 2:8469 ld   a,(g_vscroll_px)
    lda $2485
; 2:846C add  a,e
    clc
    adc zE0
; 2:846D ld   e,a
    sta zE0
; 2:846E ld   hl,00030h
; 2:8471 ld   a,001h
; 2:8473 call win_restore
    jsr q_win_restore
; 2:8476 ld   a,(g_scroll_freeze_req)
    lda $24B9
; 2:8479 res  1,a
    and #$FD
; 2:847B ld   (g_scroll_freeze_req),a
    sta $24B9
; 2:847E jp   vdp_wait_command_end
    rts
z_stage_map_init_cursor:
; 2:8481 ld   a,(g_warp_tickets)
    lda $2684
; 2:8484 or   a
; 2:8485 ret  z
    bne r252
    rts
r252:
; 2:8486 ld   a,(g_stage)
    lda $2581
; 2:8489 ld   (g_stage_map_cursor),a
    sta $2687
; 2:848C call stage_map_toggle_cursor
    jsr z_stage_map_toggle_cursor
; 2:848F ret
    rts
z_stage_map_move_cursor:
; 2:8490 ld   a,(g_stage_map_cursor)
    lda $2687
; 2:8493 call stage_map_wrap_stage_number
    jsr z_stage_map_wrap_stage_number
; 2:8496 ld   a,(g_input_pressed)
    lda $2306
; 2:8499 and  00fh
    and #$0F
; 2:849B ret  z
    bne r253
    rts
r253:
; 2:849C cp   008h
    cmp #$08
; 2:849E jr   nz,L_84A1
    bne z_L_84A1
; 2:84A0 inc  c
    inc zC0
z_L_84A1:
; 2:84A1 cp   004h
    cmp #$04
; 2:84A3 jr   nz,L_84A6
    bne z_L_84A6
; 2:84A5 dec  c
    dec zC0
z_L_84A6:
; 2:84A6 ld   a,b
    lda zB0
; 2:84A7 push bc
    ldx zB0
    phx
    ldx zC0
    phx
; 2:84A8 call stage_map_toggle_cursor
    jsr z_stage_map_toggle_cursor
; 2:84AB pop  bc
    plx
    stx zC0
    plx
; 2:84AC ld   a,(g_stage_map_cursor)
    lda $2687
; 2:84AF push af
    pha
    php
; 2:84B0 ld   a,c
    lda zC0
; 2:84B1 call stage_map_wrap_stage_number
    jsr z_stage_map_wrap_stage_number
; 2:84B4 ld   (g_stage_map_cursor),a
    sta $2687
; 2:84B7 push af
    pha
    php
; 2:84B8 call stage_map_toggle_cursor
    jsr z_stage_map_toggle_cursor
; 2:84BB pop  af
    ply
    pla
; 2:84BC pop  bc
    plx
    plx
    stx zB0
; 2:84BD cp   b
    cmp zB0
; 2:84BE ret  z
    bne r254
    rts
r254:
; 2:84BF ld   a,(g_stage_map_cursor)
; 2:84C2 ld   a,002h
    lda #$02
; 2:84C4 call sound_request
    jsr sound_request
z_stage_map_wrap_stage_number:
; 2:84C7 or   a
    ora #$00
; 2:84C8 jr   nz,L_84CC
    bne z_L_84CC
; 2:84CA ld   a,006h
    lda #$06
z_L_84CC:
; 2:84CC cp   007h
    cmp #$07
; 2:84CE jr   c,L_84D2
    bcc z_L_84D2
; 2:84D0 ld   a,001h
    lda #$01
z_L_84D2:
; 2:84D2 ld   b,a
    sta zB0
; 2:84D3 ld   c,a
    sta zC0
; 2:84D4 ret
    rts
z_stage_map_toggle_cursor:
; 2:84D5 dec  a
    dec a
; 2:84D6 ld   hl,tbl_stage_map_node_ptr
    ldx #<(d_tbl_stage_map_node_ptr)
    stx zL0
    ldx #>(d_tbl_stage_map_node_ptr)
    stx zH0
; 2:84D9 call read_word_table_hl
    jsr z_read_word_table_hl
; 2:84DC call stage_map_read_node_record
    jsr z_stage_map_read_node_record
; 2:84DF ld   hl,01008h
    ldx #<($1008)
    stx zL0
    ldx #>($1008)
    stx zH0
; 2:84E2 add  hl,bc
    clc
    lda zL0
    adc zC0
    sta zL0
    lda zH0
    adc zB0
    sta zH0
; 2:84E3 ex   de,hl
    ldx zL0
    stx zE0
    ldx zH0
    stx zD0
; 2:84E4 ld   hl,0c0b0h
    ldx #<($C0B0)
    stx zL0
    ldx #>($C0B0)
    stx zH0
; 2:84E7 ld   bc,01010h
    ldx #<($1010)
    stx zC0
    ldx #>($1010)
    stx zB0
; 2:84EA ld   a,(g_stage_map_cursor)
    lda $2687
; 2:84ED cp   004h
    cmp #$04
; 2:84EF jr   nc,L_84F5
    bcs z_L_84F5
; 2:84F1 ld   a,e
    lda zE0
; 2:84F2 add  a,010h
    clc
    adc #$10
; 2:84F4 ld   e,a
    sta zE0
z_L_84F5:
; 2:84F5 ld   a,043h
    lda #$43
; 2:84F7 jp   vdp_copy_logical_scrolled
    jmp q_vdp_copy_logical_scrolled
z_state14_key_F4:
; 2:84FA djnz L_8508
    dec zB0
    bne z_L_8508
; 2:84FC call sprites_disable
; 2:84FF call area_map_draw_layout
    jsr z_area_map_draw_layout
; 2:8502 call area_map_blink_player_marker
    jsr z_area_map_blink_player_marker
; 2:8505 jp   next_substate
    jmp z_next_substate
z_L_8508:
; 2:8508 djnz L_8515
    dec zB0
    bne z_L_8515
; 2:850A call area_map_blink_player_marker
    jsr z_area_map_blink_player_marker
; 2:850D ld   a,(g_input_pressed)
    lda $2306
; 2:8510 or   a
; 2:8511 ret  z
    bne r255
    rts
r255:
; 2:8512 jp   next_substate
    jmp z_next_substate
z_L_8515:
; 2:8515 djnz L_852B
    dec zB0
    bne z_L_852B
; 2:8517 ld   de,03814h
    ldx #<($3814)
    stx zE0
; 2:851A ld   bc,04c7ch
; 2:851D call map_screen_restore_window
    jsr z_map_screen_restore_window
; 2:8520 call sprites_enable
; 2:8523 call reload_all_tile_graphics
z_L_8526:
; 2:8526 ld   a,005h
    lda #$05
; 2:8528 jp   set_state
    jmp z_set_state
z_L_852B:
; 2:852B ld   a,(g_column)
    lda $2583
; 2:852E cp   003h
    cmp #$03
; 2:8530 jr   nc,L_8526
    bcs z_L_8526
; 2:8532 ld   hl,g_area_map_uses
    ldx #<($2674)
    stx zL0
    ldx #>($2674)
    stx zH0
; 2:8535 ld   a,(hl)
    lda (zHL0)
; 2:8536 or   a
; 2:8537 jr   z,L_8526
    beq z_L_8526
; 2:8539 dec  (hl)
    lda (zHL0)
    dec a
    sta (zHL0)
; 2:853A push bc
    ldx zB0
    phx
    ldx zC0
    phx
; 2:853B ld   a,(g_flags)
    lda $2302
; 2:853E and  001h
    and #$01
; 2:8540 call nz,demo_input_step
    beq r256
    jsr z_demo_input_step
r256:
; 2:8543 pop  bc
    plx
    plx
; 2:8544 ld   hl,03814h
    ldx #<($3814)
    stx zL0
; 2:8547 ld   bc,04c7ch
; 2:854A call map_screen_save_window
    jsr z_map_screen_save_window
; 2:854D ld   a,02fh
    lda #$2F
; 2:854F call sound_request
    jsr sound_request
; 2:8552 jp   next_substate
    jmp z_next_substate
z_state15_key_F5:
; 2:8555 djnz L_857A
    dec zB0
    bne z_L_857A
; 2:8557 push bc
    ldx zB0
    phx
    ldx zC0
    phx
; 2:8558 ld   a,(g_flags)
    lda $2302
; 2:855B and  001h
    and #$01
; 2:855D call nz,demo_input_step
    beq r257
    jsr z_demo_input_step
r257:
; 2:8560 pop  bc
    plx
    plx
; 2:8561 call stage_map_draw_nodes
    jsr z_stage_map_draw_nodes
; 2:8564 call sprites_disable
; 2:8567 call draw_buffer_ea00_screen
    jsr z_draw_buffer_ea00_screen
; 2:856A call stage_map_walk_nodes_nodraw
; 2:856D call stage_map_empty_hook
; 2:8570 ld   a,(g_warp_tickets)
    lda $2684
; 2:8573 or   a
; 2:8574 call nz,stage_map_init_cursor
    beq r258
    jsr z_stage_map_init_cursor
r258:
; 2:8577 jp   next_substate
    jmp z_next_substate
z_L_857A:
; 2:857A djnz L_85B1
    dec zB0
    bne z_L_85B1
; 2:857C ld   a,(g_warp_tickets)
    lda $2684
; 2:857F or   a
; 2:8580 call nz,stage_map_move_cursor
    beq r259
    jsr z_stage_map_move_cursor
r259:
; 2:8583 ld   a,(g_input_pressed)
    lda $2306
; 2:8586 and  030h
    and #$30
; 2:8588 ret  z
    bne r260
    rts
r260:
; 2:8589 ld   a,(g_warp_tickets)
    lda $2684
; 2:858C or   a
; 2:858D jp   z,next_substate
    bne *+5
    jmp z_next_substate
; 2:8590 ld   a,(g_stage_map_cursor)
    lda $2687
; 2:8593 ld   hl,g_stage
    ldx #<($2581)
    stx zL0
    ldx #>($2581)
    stx zH0
; 2:8596 cp   (hl)
    cmp (zHL0)
; 2:8597 jp   z,next_substate
    bne *+5
    jmp z_next_substate
; 2:859A ld   a,058h
    lda #$58
; 2:859C call sound_request
    jsr sound_request
; 2:859F ld   hl,g_warp_tickets
    ldx #<($2684)
    stx zL0
    ldx #>($2684)
    stx zH0
; 2:85A2 dec  (hl)
    lda (zHL0)
    dec a
    sta (zHL0)
; 2:85A3 ld   a,03ch
    lda #$3C
; 2:85A5 ld   (g_state_timer),a
    sta $2304
; 2:85A8 ld   a,004h
    lda #$04
; 2:85AA ld   (g_substate),a
    sta $2301
; 2:85AD call screen_disable
    jsr q_screen_disable
; 2:85B0 ret
    rts
z_L_85B1:
; 2:85B1 djnz L_85CA
    dec zB0
    bne z_L_85CA
; 2:85B3 ld   de,04020h
    ldx #<($4020)
    stx zE0
    ldx #>($4020)
    stx zD0
; 2:85B6 ld   bc,0f860h
    ldx #<($F860)
    stx zC0
    ldx #>($F860)
    stx zB0
; 2:85B9 call map_screen_restore_window
    jsr z_map_screen_restore_window
; 2:85BC call load_area_palettes
    jsr z_load_area_palettes
; 2:85BF call sprites_enable
; 2:85C2 call reload_all_tile_graphics
z_L_85C5:
; 2:85C5 ld   a,005h
    lda #$05
; 2:85C7 jp   set_state
    jmp z_set_state
z_L_85CA:
; 2:85CA djnz L_85E6
    dec zB0
    bne z_L_85E6
; 2:85CC ld   hl,g_state_timer
    ldx #<($2304)
    stx zL0
    ldx #>($2304)
    stx zH0
; 2:85CF dec  (hl)
    lda (zHL0)
    dec a
    sta (zHL0)
; 2:85D0 ret  nz
    beq r261
    rts
r261:
; 2:85D1 call clear_timed_item_effects
    jsr z_clear_timed_item_effects
; 2:85D4 xor  a
    cla
; 2:85D5 ld   (g_snd_save_lock),a
    sta $22F2
; 2:85D8 ld   a,(g_stage_map_cursor)
    lda $2687
; 2:85DB call restart_set_stage_start
    jsr z_restart_set_stage_start
; 2:85DE call area_change
    jsr z_area_change
; 2:85E1 ld   a,005h
    lda #$05
; 2:85E3 jp   set_state
    jmp z_set_state
z_L_85E6:
; 2:85E6 ld   a,(g_stage_map_count)
    lda $2678
; 2:85E9 or   a
; 2:85EA jr   z,L_85C5
    beq z_L_85C5
; 2:85EC call load_stage_map_tiles
    jsr z_load_stage_map_tiles
; 2:85EF ld   hl,04020h
    ldx #<($4020)
    stx zL0
; 2:85F2 ld   bc,0f860h
; 2:85F5 call map_screen_save_window
    jsr z_map_screen_save_window
; 2:85F8 ld   a,02fh
    lda #$2F
; 2:85FA call sound_request
    jsr sound_request
; 2:85FD jp   next_substate
    jmp z_next_substate
z_player_set_restart_after_death:
; 2:882C ld   a,(g_column)
    lda $2583
; 2:882F cp   003h
    cmp #$03
; 2:8831 jr   nc,L_8845
    bcs z_L_8845
; 2:8833 ld   a,(g_stage)
    lda $2581
; 2:8836 cp   005h
; 2:8838 jr   L_8854
    bra z_L_8854
z_L_8845:
; 2:8845 ld   a,080h
    lda #$80
; 2:8847 ld   (g_restart_x),a
    sta $258A
; 2:884A ld   (g_restart_y),a
    sta $2589
; 2:884D ld   hl,0001fh
    ldx #<($001F)
    stx zL0
    stz zH0
; 2:8850 ld   (g_restart_pos),hl
    ldx zL0
    stx $2587
    ldx zH0
    stx $2587+1
; 2:8853 ret
    rts
z_L_8854:
; 2:8854 ld   a,050h
    lda #$50
; 2:8856 ld   (g_restart_y),a
    sta $2589
; 2:8859 ld   a,(g_safe_x)
    lda $259F
; 2:885C ld   (g_restart_x),a
    sta $258A
; 2:885F ld   a,(g_safe_y)
    lda $25A0
; 2:8862 rrca
    lsr a
; 2:8863 rrca
    lsr a
; 2:8864 rrca
    lsr a
; 2:8865 and  01fh
    and #$1F
; 2:8867 sub  00ah
    sec
    sbc #$0A
; 2:8869 neg
    eor #$FF
    inc a
; 2:886B ld   e,a
    sta zE0
; 2:886C rlca
    asl a
; 2:886D sbc  a,a
    lda #$00
    adc #$FF
    eor #$FF
; 2:886E ld   d,a
    sta zD0
; 2:886F ld   hl,(g_safe_pos)
    ldx $25A1
    stx zL0
    ldx $25A1+1
    stx zH0
; 2:8872 add  hl,de
    clc
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
; 2:8873 call mod_192
    jsr z_mod_192
; 2:8876 ld   (g_restart_pos),hl
    ldx zL0
    stx $2587
    ldx zH0
    stx $2587+1
; 2:8879 xor  a
    cla
; 2:887A ld   (g_restart_height),a
    sta $258B
; 2:887D ld   a,(g_safe_area)
    lda $25A4
; 2:8880 ld   (g_restart_area),a
    sta $2586
; 2:8883 ret
    rts
z_mod_192:
; 2:8884 ld   a,h
    lda zH0
; 2:8885 or   a
; 2:8886 ld   de,000c0h
    php
    ldx #<($00C0)
    stx zE0
    stz zD0
    plp
; 2:8889 jp   m,L_8896
    bmi z_L_8896
z_L_888C:
; 2:888C or   a
; 2:888D sbc  hl,de
    sec
    sax
    lda zL0
    sbc zE0
    sta zL0
    lda zH0
    sbc zD0
    sta zH0
    sax
; 2:888F add  hl,de
    clc
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
; 2:8890 ret  c
    bcc r262
    rts
r262:
; 2:8891 or   a
; 2:8892 sbc  hl,de
    sec
    sax
    lda zL0
    sbc zE0
    sta zL0
    lda zH0
    sbc zD0
    sta zH0
    sax
; 2:8894 jr   L_888C
    bra z_L_888C
z_L_8896:
; 2:8896 or   a
; 2:8897 sbc  hl,de
    sec
    sax
    lda zL0
    sbc zE0
    sta zL0
    lda zH0
    sbc zD0
    sta zH0
    sax
; 2:8899 add  hl,de
    clc
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
; 2:889A ret  c
    bcc r263
    rts
r263:
; 2:889B add  hl,de
    clc
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
; 2:889C jr   L_8896
    bra z_L_8896
z_equip_reset_on_continue:
; 2:8EB4 ld   hl,g_keep_equip_stock
    ldx #<($2670)
    stx zL0
    ldx #>($2670)
    stx zH0
; 2:8EB7 ld   a,(hl)
    lda (zHL0)
; 2:8EB8 or   a
; 2:8EB9 jp   z,L_8F2B
    beq z_L_8F2B
; 2:8EBC dec  (hl)
    lda (zHL0)
    dec a
    sta (zHL0)
; 2:8EBD ret
    rts
z_L_8F2B:
; 2:8F2B xor  a
    cla
; 2:8F2C ld   (g_weapon_flag_c847),a
    sta $2647
; 2:8F2F ld   (g_weapon),a
    sta $2640
; 2:8F32 ld   (g_powerup_currency),a
    sta $2645
; 2:8F35 ld   (g_shot_lifetime),a
    sta $2642
; 2:8F38 inc  a
    inc a
; 2:8F39 ld   (g_shot_max),a
    sta $264A
; 2:8F3C ld   hl,g_item_speed_lv
    ldx #<($2650)
    stx zL0
    ldx #>($2650)
    stx zH0
; 2:8F3F ld   bc,00037h
    ldx #<($0037)
    stx zC0
    stz zB0
; 2:8F42 call mem_clear_bc_plus_1
    jsr z_mem_clear_bc_plus_1
; 2:8F45 ret
    rts
z_rnd:
; 2:987F ld   hl,(g_rnd_counter)
    ldx $25C0
    stx zL0
    ldx $25C0+1
    stx zH0
; 2:9882 inc  hl
    inc zL0
    bne m264
    inc zH0
m264:
; 2:9883 ld   (g_rnd_counter),hl
    ldx zL0
    stx $25C0
    ldx zH0
    stx $25C0+1
; 2:9886 ld   a,h
    lda zH0
; 2:9887 and  00fh
    and #$0F
; 2:9889 or   050h
; 2:988B ld   a,(g_rnd_value)
    lda $25BF
; 2:988E call rnd_xor
    jsr rnd_xor
; 2:988F ld   (g_rnd_value),a
    sta $25BF
; 2:9892 ret
    rts
z_rnd_x:
; 2:987F ld   hl,(g_rnd_counter)
    ldx $25C0
    stx zL1
    ldx $25C0+1
    stx zH1
; 2:9882 inc  hl
    inc zL1
    bne m265
    inc zH1
m265:
; 2:9883 ld   (g_rnd_counter),hl
    ldx zL1
    stx $25C0
    ldx zH1
    stx $25C0+1
; 2:9886 ld   a,h
    lda zH1
; 2:9887 and  00fh
    and #$0F
; 2:9889 or   050h
; 2:988B ld   a,(g_rnd_value)
    lda $25BF
; 2:988E call rnd_xor
    jsr rnd_xor
; 2:988F ld   (g_rnd_value),a
    sta $25BF
; 2:9892 ret
    rts
z_ending_update:
; 6:AD00 ld   hl,g_play_frame_counter
    ldx #<($25B0)
    stx zL0
    ldx #>($25B0)
    stx zH0
; 6:AD03 inc  (hl)
    lda (zHL0)
    inc a
    sta (zHL0)
; 6:AD04 ld   a,(g_ending_step)
    lda $2B20
; 6:AD07 call jump_inline_table
    asl a
    tax
    jmp (t_6_AD07,x)
z_ending_hidden_message:
; 6:AE34 ld   a,008h
    lda #$08
; 6:AE36 call SNSMAT
    jsr q_SNSMAT
; 6:AE39 bit  1,a
    bit #$02
; 6:AE3B ret  nz
    beq r266
    rts
r266:
; 6:AE3C ld   hl,00090h
    ldx #<($0090)
    stx zL0
    stz zH0
; 6:AE3F ld   bc,00040h
    ldx #<($0040)
    stx zC0
    stz zB0
; 6:AE42 ld   a,000h
    cla
; 6:AE44 call fill_rect_scrolled
    jsr z_fill_rect_scrolled
; 6:AE47 ld   a,034h
    lda #$34
; 6:AE49 call sound_request_filtered
    jsr sound_request_filtered
; 6:AE4C ld   hl,text_b06_AAB1
    ldx #<(d_text_b06_AAB1)
    stx zL0
    ldx #>(d_text_b06_AAB1)
    stx zH0
; 6:AE4F call draw_text_list_scrolled
    jsr z_draw_text_list_scrolled
; 6:AE52 xor  a
    cla
; 6:AE53 ld   (g_countdown),a
    sta $230E
; 6:AE56 inc  a
    inc a
; 6:AE57 ld   (g_ending_secret_shown),a
    sta $2BA6
; 6:AE5A ret
    rts
z_ending_hidden_message_x:
; 6:AE34 ld   a,008h
    lda #$08
; 6:AE36 call SNSMAT
    jsr q_SNSMAT
; 6:AE39 bit  1,a
    bit #$02
; 6:AE3B ret  nz
    beq r267
    rts
r267:
; 6:AE3C ld   hl,00090h
    ldx #<($0090)
    stx zL1
    stz zH1
; 6:AE3F ld   bc,00040h
    ldx #<($0040)
    stx zC1
    stz zB1
; 6:AE42 ld   a,000h
    cla
; 6:AE44 call fill_rect_scrolled
    jsr z_fill_rect_scrolled_x
; 6:AE47 ld   a,034h
    lda #$34
; 6:AE49 call sound_request_filtered
    jsr sound_request_filtered
; 6:AE4C ld   hl,text_b06_AAB1
    ldx #<(d_text_b06_AAB1)
    stx zL1
    ldx #>(d_text_b06_AAB1)
    stx zH1
; 6:AE4F call draw_text_list_scrolled
    jsr z_draw_text_list_scrolled_x
; 6:AE52 xor  a
    cla
; 6:AE53 ld   (g_countdown),a
    sta $230E
; 6:AE56 inc  a
    inc a
; 6:AE57 ld   (g_ending_secret_shown),a
    sta $2BA6
; 6:AE5A ret
    rts
z_ending_transition_with_flag_cd83:
; 6:AF3C ld   a,001h
    lda #$01
; 6:AF3E ld   (g_ending_fade_in),a
    sta $2BA3
z_ending_transition:
; 6:AF41 ld   a,(g_ending_fade_step)
    lda $2BA2
; 6:AF44 dec  a
    dec a
; 6:AF45 jr   z,b06_L_AF5E
    beq z_b06_L_AF5E
; 6:AF47 push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 6:AF48 call palette_fade_begin
    jsr q_palette_fade_begin
; 6:AF4B pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 6:AF4C ld   a,(g_ending_fade_in)
    lda $2BA3
; 6:AF4F and  a
; 6:AF50 jr   z,b06_L_AF55
    beq z_b06_L_AF55
; 6:AF52 call palette_fade_set_target
    jsr z_palette_fade_set_target
z_b06_L_AF55:
; 6:AF55 xor  a
    cla
; 6:AF56 ld   (g_ending_fade_done),a
    sta $2BA1
; 6:AF59 ld   hl,g_ending_fade_step
    ldx #<($2BA2)
    stx zL0
    ldx #>($2BA2)
    stx zH0
; 6:AF5C inc  (hl)
    lda (zHL0)
    inc a
    sta (zHL0)
; 6:AF5D ret
    rts
z_b06_L_AF5E:
; 6:AF5E ld   a,(g_ending_fade_in)
    lda $2BA3
; 6:AF61 and  a
; 6:AF62 jr   nz,b06_L_AF74
    bne z_b06_L_AF74
; 6:AF64 call palette_fade_out_2_entries
    jsr z_palette_fade_out_2_entries
; 6:AF67 ret  nz
    beq r268
    rts
r268:
z_b06_L_AF68:
; 6:AF68 xor  a
    cla
; 6:AF69 ld   (g_ending_fade_in),a
    sta $2BA3
; 6:AF6C ld   (g_ending_fade_step),a
    sta $2BA2
; 6:AF6F inc  a
    inc a
; 6:AF70 ld   (g_ending_fade_done),a
    sta $2BA1
; 6:AF73 ret
    rts
z_b06_L_AF74:
; 6:AF74 call palette_fade_in_2_entries
    jsr z_palette_fade_in_2_entries
; 6:AF77 ret  nz
    beq r269
    rts
r269:
; 6:AF78 jr   b06_L_AF68
    bra z_b06_L_AF68
z_ending_transition_with_flag_cd83_x:
; 6:AF3C ld   a,001h
    lda #$01
; 6:AF3E ld   (g_ending_fade_in),a
    sta $2BA3
z_ending_transition_x:
; 6:AF41 ld   a,(g_ending_fade_step)
    lda $2BA2
; 6:AF44 dec  a
    dec a
; 6:AF45 jr   z,b06_L_AF5E
    beq z_b06_L_AF5E_x
; 6:AF47 push hl
    ldx zH1
    phx
    ldx zL1
    phx
; 6:AF48 call palette_fade_begin
    jsr q_palette_fade_begin
; 6:AF4B pop  hl
    plx
    stx zL1
    plx
    stx zH1
; 6:AF4C ld   a,(g_ending_fade_in)
    lda $2BA3
; 6:AF4F and  a
; 6:AF50 jr   z,b06_L_AF55
    beq z_b06_L_AF55_x
; 6:AF52 call palette_fade_set_target
    jsr z_palette_fade_set_target_x
z_b06_L_AF55_x:
; 6:AF55 xor  a
    cla
; 6:AF56 ld   (g_ending_fade_done),a
    sta $2BA1
; 6:AF59 ld   hl,g_ending_fade_step
    ldx #<($2BA2)
    stx zL1
    ldx #>($2BA2)
    stx zH1
; 6:AF5C inc  (hl)
    lda (zHL1)
    inc a
    sta (zHL1)
; 6:AF5D ret
    rts
z_b06_L_AF5E_x:
; 6:AF5E ld   a,(g_ending_fade_in)
    lda $2BA3
; 6:AF61 and  a
; 6:AF62 jr   nz,b06_L_AF74
    bne z_b06_L_AF74_x
; 6:AF64 call palette_fade_out_2_entries
    jsr z_palette_fade_out_2_entries_x
; 6:AF67 ret  nz
    beq r270
    rts
r270:
z_b06_L_AF68_x:
; 6:AF68 xor  a
    cla
; 6:AF69 ld   (g_ending_fade_in),a
    sta $2BA3
; 6:AF6C ld   (g_ending_fade_step),a
    sta $2BA2
; 6:AF6F inc  a
    inc a
; 6:AF70 ld   (g_ending_fade_done),a
    sta $2BA1
; 6:AF73 ret
    rts
z_b06_L_AF74_x:
; 6:AF74 call palette_fade_in_2_entries
    jsr z_palette_fade_in_2_entries_x
; 6:AF77 ret  nz
    beq r271
    rts
r271:
; 6:AF78 jr   b06_L_AF68
    bra z_b06_L_AF68_x
z_ending_clear_type31_33_sprite_base:
; 6:AF96 ld   a,031h
    lda #$31
; 6:AF98 ld   hl,g_type_sprite_base
    ldx #<($29B0)
    stx zL0
    ldx #>($29B0)
    stx zH0
; 6:AF9B call add_hl_a
    jsr z_add_hl_a
; 6:AF9E ld   b,003h
    ldx #$03
    stx zB0
; 6:AFA0 xor  a
    cla
z_b06_L_AFA1:
; 6:AFA1 ld   (hl),a
    sta (zHL0)
; 6:AFA2 inc  hl
    inc zL0
    bne m272
    inc zH0
m272:
; 6:AFA3 djnz b06_L_AFA1
    dec zB0
    bne z_b06_L_AFA1
; 6:AFA5 ret
    rts
z_ending_clear_map_ring:
; 6:AFA6 ld   hl,g_map_ring
    ldx #<($3000)
    stx zL0
    ldx #>($3000)
    stx zH0
; 6:AFA9 ld   bc,003ffh
    ldx #<($03FF)
    stx zC0
    ldx #>($03FF)
    stx zB0
; 6:AFAC jp   mem_clear_bc_plus_1
    jmp z_mem_clear_bc_plus_1
z_ending_clear_map_ring_x:
; 6:AFA6 ld   hl,g_map_ring
    ldx #<($3000)
    stx zL1
    ldx #>($3000)
    stx zH1
; 6:AFA9 ld   bc,003ffh
    ldx #<($03FF)
    stx zC1
    ldx #>($03FF)
    stx zB1
; 6:AFAC jp   mem_clear_bc_plus_1
    jmp z_mem_clear_bc_plus_1_x
z_ending_put_tile_strip_32x3:
; 6:AFAF ld   hl,tilemap_ending_A96B
    ldx #<(d_tilemap_ending_A96B)
    stx zL0
    ldx #>(d_tilemap_ending_A96B)
    stx zH0
; 6:AFB2 ld   bc,02003h
    ldx #<($2003)
    stx zC0
    ldx #>($2003)
    stx zB0
; 6:AFB5 ld   de,000bch
    ldx #<($00BC)
    stx zE0
    stz zD0
; 6:AFB8 jr   b06_L_AFC3
    bra z_b06_L_AFC3
z_b06_L_AFC3:
; 6:AFC3 jp   copy_tile_rect_to_ring
    bra z_copy_tile_rect_to_ring
z_copy_tile_rect_to_ring:
; 0:51C2 push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 0:51C3 call screen_to_ring_addr
    jsr z_screen_to_ring_addr
; 0:51C6 jr   L_51CF
    jmp z_L_51CF
z_ending_put_tile_block_16x14:
; 6:AFBA ld   hl,tilemap_ending_A88B
    ldx #<(d_tilemap_ending_A88B)
    stx zL0
    ldx #>(d_tilemap_ending_A88B)
    stx zH0
; 6:AFBD ld   bc,0100eh
    ldx #<($100E)
    stx zC0
    ldx #>($100E)
    stx zB0
; 6:AFC0 ld   de,04010h
    ldx #<($4010)
    stx zE0
    ldx #>($4010)
    stx zD0
    bra z_b06_L_AFC3
z_ending_put_tile_block_16x14_x:
; 6:AFBA ld   hl,tilemap_ending_A88B
    ldx #<(d_tilemap_ending_A88B)
    stx zL1
    ldx #>(d_tilemap_ending_A88B)
    stx zH1
; 6:AFBD ld   bc,0100eh
    ldx #<($100E)
    stx zC1
    ldx #>($100E)
    stx zB1
; 6:AFC0 ld   de,04010h
    ldx #<($4010)
    stx zE1
    ldx #>($4010)
    stx zD1
; 6:AFC3 jp   copy_tile_rect_to_ring
    bra z_copy_tile_rect_to_ring_x
z_copy_tile_rect_to_ring_x:
; 0:51C2 push hl
    ldx zH1
    phx
    ldx zL1
    phx
; 0:51C3 call screen_to_ring_addr
    jsr z_screen_to_ring_addr_x
; 0:51C6 jr   L_51CF
    bra z_L_51CF_x
z_L_51CF_x:
; 0:51CF pop  de
    plx
    stx zE1
    plx
    stx zD1
; 0:51D0 ex   af,af'
    sta zA2
; 0:51D1 ld   a,b
    lda zB1
; 0:51D2 ex   af,af'
    ldx zA2
    sta zA2
    txa
z_L_51D3_x:
; 0:51D3 ex   af,af'
    ldx zA2
    sta zA2
    txa
; 0:51D4 ld   b,a
    sta zB1
; 0:51D5 ex   af,af'
    sta zA2
; 0:51D6 push hl
    ldx zH1
    phx
    ldx zL1
    phx
z_L_51D7_x:
; 0:51D7 ld   a,(de)
    lda (zDE1)
; 0:51D8 ld   (hl),a
    sta (zHL1)
; 0:51D9 inc  hl
    inc zL1
    bne m273
    inc zH1
m273:
; 0:51DA inc  de
    inc zE1
    bne m274
    inc zD1
m274:
; 0:51DB djnz L_51D7
    dec zB1
    bne z_L_51D7_x
; 0:51DD pop  hl
    plx
    stx zL1
    plx
    stx zH1
; 0:51DE push de
    ldx zD1
    phx
    ldx zE1
    phx
; 0:51DF ld   de,00020h
    ldx #<($0020)
    stx zE1
    stz zD1
; 0:51E2 add  hl,de
    clc
    sax
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
    sax
; 0:51E3 pop  de
    plx
    stx zE1
    plx
    stx zD1
; 0:51E4 res  2,h
    rmb2 zH1
; 0:51E6 dec  c
    dec zC1
; 0:51E7 jr   nz,L_51D3
    bne z_L_51D3_x
; 0:51E9 ret
    rts
z_script_timer_step_next_entry:
; 6:AFC6 ex   af,af'
    sta zA2
; 6:AFC7 dec  hl
    ldx zL0
    bne m275
    dec zH0
m275:
    dec zL0
; 6:AFC8 ld   a,h
    lda zH0
; 6:AFC9 or   l
    ora zL0
; 6:AFCA ret  nz
    beq r276
    rts
r276:
; 6:AFCB ex   af,af'
    ldx zA2
    sta zA2
    txa
; 6:AFCC add  a,a
    asl a
; 6:AFCD add  a,a
    asl a
; 6:AFCE ld   l,a
    sta zL0
; 6:AFCF ld   h,000h
    stz zH0
; 6:AFD1 add  hl,de
    clc
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
; 6:AFD2 ld   a,(hl)
    lda (zHL0)
; 6:AFD3 inc  hl
    inc zL0
    bne m277
    inc zH0
m277:
; 6:AFD4 ld   b,(hl)
; 6:AFD5 inc  hl
    inc zL0
    bne m278
    inc zH0
m278:
; 6:AFD6 ld   e,(hl)
    sax
    lda (zHL0)
    sta zE0
    sax
; 6:AFD7 inc  hl
    inc zL0
    bne m279
    inc zH0
m279:
; 6:AFD8 ld   d,(hl)
    sax
    lda (zHL0)
    sta zD0
    sax
; 6:AFD9 ex   de,hl
    ldx zE0
    stx zL0
    ldx zD0
    stx zH0
; 6:AFDA push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 6:AFDA ld h,a
    sta zH0
; 6:AFDA xor a
    lda #$00
; 6:AFDA ld a,h
    php
    lda zH0
    plp
; 6:AFDA pop hl
    php
    ply
    plx
    stx zL0
    plx
    stx zH0
    phy
    plp
; 6:AFDB ret
    rts
z_ending_copy_32x32_block_to_screen:
; 6:AFF6 ld   de,07090h
    ldx #<($7090)
    stx zE0
    ldx #>($7090)
    stx zD0
; 6:AFF9 ld   hl,0e090h
    ldx #<($E090)
    stx zL0
    ldx #>($E090)
    stx zH0
; 6:AFFC ld   bc,02020h
    ldx #<($2020)
    stx zC0
    ldx #>($2020)
    stx zB0
; 6:AFFF ld   a,001h
    lda #$01
; 6:B001 jp   vdp_copy_rect
    jmp q_vdp_copy_rect
z_ending_scroll_by_object_speed:
; 6:B004 ld   a,(g_flight_scroll_stop)
    lda $2BA4
; 6:B007 and  a
; 6:B008 ret  nz
    beq r280
    rts
r280:
; 6:B009 ld   hl,(g_scroll_fine)
    ldx $2484
    stx zL0
    ldx $2484+1
    stx zH0
; 6:B00C ld   de,(0ce87h)
    ldx $3987
    stx zE0
    ldx $3987+1
    stx zD0
; 6:B010 and  a
; 6:B011 sbc  hl,de
    sec
    lda zL0
    sbc zE0
    sta zL0
    lda zH0
    sbc zD0
    sta zH0
; 6:B013 ld   (g_scroll_fine),hl
    ldx zL0
    stx $2484
    ldx zH0
    stx $2484+1
; 6:B016 ld   a,(0ce98h)
    lda $3998
; 6:B019 sub  020h
    sec
    sbc #$20
; 6:B01B jr   c,b06_L_B022
    bcc z_b06_L_B022
; 6:B01D ld   a,001h
    lda #$01
; 6:B01F ld   (g_flight_scroll_stop),a
    sta $2BA4
z_b06_L_B022:
; 6:B022 ld   hl,000d5h
    ldx #<($00D5)
    stx zL0
    stz zH0
; 6:B025 ld   bc,00002h
    ldx #<($0002)
    stx zC0
    stz zB0
; 6:B028 ld   a,000h
    cla
; 6:B02A jp   fill_rect_scrolled
    jmp z_fill_rect_scrolled
z_ending_fade_out_color12:
; 6:B02D ld   a,(g_play_frame_counter)
    lda $25B0
; 6:B030 and  001h
    and #$01
; 6:B032 ret  nz
    beq r281
    rts
r281:
; 6:B033 ld   hl,g_ending_color12
    ldx #<($2BA7)
    stx zL0
    ldx #>($2BA7)
    stx zH0
; 6:B036 ld   c,00ch
    ldx #$0C
    stx zC0
; 6:B038 call palette_color_step_darker
    jsr z_palette_color_step_darker
; 6:B03B ld   hl,g_ending_color_count
    ldx #<($2BA9)
    stx zL0
    ldx #>($2BA9)
    stx zH0
; 6:B03E dec  (hl)
    lda (zHL0)
    dec a
    sta (zHL0)
; 6:B03F ret
    rts
z_ending_fade_out_color12_x:
; 6:B02D ld   a,(g_play_frame_counter)
    lda $25B0
; 6:B030 and  001h
    and #$01
; 6:B032 ret  nz
    beq r282
    rts
r282:
; 6:B033 ld   hl,g_ending_color12
    ldx #<($2BA7)
    stx zL1
    ldx #>($2BA7)
    stx zH1
; 6:B036 ld   c,00ch
    ldx #$0C
    stx zC1
; 6:B038 call palette_color_step_darker
    jsr z_palette_color_step_darker_x
; 6:B03B ld   hl,g_ending_color_count
    ldx #<($2BA9)
    stx zL1
    ldx #>($2BA9)
    stx zH1
; 6:B03E dec  (hl)
    lda (zHL1)
    dec a
    sta (zHL1)
; 6:B03F ret
    rts
z_palette_color_step_darker:
; 6:B040 ld   a,(hl)
    lda (zHL0)
; 6:B041 and  0f0h
    and #$F0
; 6:B043 jr   z,b06_L_B047
    beq z_b06_L_B047
; 6:B045 sub  010h
    sec
    sbc #$10
z_b06_L_B047:
; 6:B047 ld   d,a
    sta zD0
; 6:B048 ld   a,(hl)
    lda (zHL0)
; 6:B049 and  00fh
    and #$0F
; 6:B04B jr   z,b06_L_B04E
    beq z_b06_L_B04E
; 6:B04D dec  a
    dec a
z_b06_L_B04E:
; 6:B04E or   d
    ora zD0
; 6:B04F ld   (hl),a
    sta (zHL0)
; 6:B050 ld   d,a
    sta zD0
; 6:B051 inc  hl
    inc zL0
    bne m283
    inc zH0
m283:
; 6:B052 ld   a,(hl)
    lda (zHL0)
; 6:B053 and  00fh
    and #$0F
; 6:B055 jr   z,b06_L_B058
    beq z_b06_L_B058
; 6:B057 dec  a
    dec a
z_b06_L_B058:
; 6:B058 ld   (hl),a
    sta (zHL0)
; 6:B059 ld   e,a
    sta zE0
; 6:B05A ld   a,c
    lda zC0
; 6:B05B jp   palette_set
    jmp palette_set
z_palette_color_step_darker_x:
; 6:B040 ld   a,(hl)
    lda (zHL1)
; 6:B041 and  0f0h
    and #$F0
; 6:B043 jr   z,b06_L_B047
    beq z_b06_L_B047_x
; 6:B045 sub  010h
    sec
    sbc #$10
z_b06_L_B047_x:
; 6:B047 ld   d,a
    sta zD1
; 6:B048 ld   a,(hl)
    lda (zHL1)
; 6:B049 and  00fh
    and #$0F
; 6:B04B jr   z,b06_L_B04E
    beq z_b06_L_B04E_x
; 6:B04D dec  a
    dec a
z_b06_L_B04E_x:
; 6:B04E or   d
    ora zD1
; 6:B04F ld   (hl),a
    sta (zHL1)
; 6:B050 ld   d,a
    sta zD1
; 6:B051 inc  hl
    inc zL1
    bne m284
    inc zH1
m284:
; 6:B052 ld   a,(hl)
    lda (zHL1)
; 6:B053 and  00fh
    and #$0F
; 6:B055 jr   z,b06_L_B058
    beq z_b06_L_B058_x
; 6:B057 dec  a
    dec a
z_b06_L_B058_x:
; 6:B058 ld   (hl),a
    sta (zHL1)
; 6:B059 ld   e,a
    sta zE1
; 6:B05A ld   a,c
    lda zC1
; 6:B05B jp   palette_set
    jmp palette_set
z_ending_fade_in_color12:
; 6:B05E ld   a,(g_play_frame_counter)
    lda $25B0
; 6:B061 and  001h
    and #$01
; 6:B063 ret  nz
    beq r285
    rts
r285:
; 6:B064 ld   hl,g_ending_color12
    ldx #<($2BA7)
    stx zL0
    ldx #>($2BA7)
    stx zH0
; 6:B067 ld   bc,0070ch
    ldx #<($070C)
    stx zC0
    ldx #>($070C)
    stx zB0
; 6:B06A exx
; 6:B06B ld   bc,00707h
    ldx #<($0707)
    stx zC1
    ldx #>($0707)
    stx zB1
; 6:B06E exx
; 6:B06F call palette_color_step_brighter
    jsr z_palette_color_step_brighter
; 6:B072 ld   hl,g_ending_color_count
    ldx #<($2BA9)
    stx zL0
    ldx #>($2BA9)
    stx zH0
; 6:B075 dec  (hl)
    lda (zHL0)
    dec a
    sta (zHL0)
; 6:B076 ret
    rts
z_ending_fade_in_color12_x:
; 6:B05E ld   a,(g_play_frame_counter)
    lda $25B0
; 6:B061 and  001h
    and #$01
; 6:B063 ret  nz
    beq r286
    rts
r286:
; 6:B064 ld   hl,g_ending_color12
    ldx #<($2BA7)
    stx zL1
    ldx #>($2BA7)
    stx zH1
; 6:B067 ld   bc,0070ch
    ldx #<($070C)
    stx zC1
    ldx #>($070C)
    stx zB1
; 6:B06A exx
; 6:B06B ld   bc,00707h
    ldx #<($0707)
    stx zC0
    ldx #>($0707)
    stx zB0
; 6:B06E exx
; 6:B06F call palette_color_step_brighter
    jsr z_palette_color_step_brighter_x
; 6:B072 ld   hl,g_ending_color_count
    ldx #<($2BA9)
    stx zL1
    ldx #>($2BA9)
    stx zH1
; 6:B075 dec  (hl)
    lda (zHL1)
    dec a
    sta (zHL1)
; 6:B076 ret
    rts
z_palette_color_step_brighter:
; 6:B077 ld   a,(hl)
    lda (zHL0)
; 6:B078 and  0f0h
    and #$F0
; 6:B07A cp   b
    cmp zB0
; 6:B07B jr   z,b06_L_B07F
    beq z_b06_L_B07F
; 6:B07D add  a,010h
    clc
    adc #$10
z_b06_L_B07F:
; 6:B07F ld   d,a
    sta zD0
; 6:B080 exx
; 6:B081 ld   a,b
    lda zB1
; 6:B082 exx
; 6:B083 ld   b,a
    sta zB0
; 6:B084 ld   a,(hl)
    lda (zHL0)
; 6:B085 and  00fh
    and #$0F
; 6:B087 cp   b
    cmp zB0
; 6:B088 jr   z,b06_L_B08B
    beq z_b06_L_B08B
; 6:B08A inc  a
    inc a
z_b06_L_B08B:
; 6:B08B or   d
    ora zD0
; 6:B08C ld   (hl),a
    sta (zHL0)
; 6:B08D ld   d,a
    sta zD0
; 6:B08E exx
; 6:B08F ld   a,c
    lda zC1
; 6:B090 exx
; 6:B091 ld   b,a
    sta zB0
; 6:B092 inc  hl
    inc zL0
    bne m287
    inc zH0
m287:
; 6:B093 ld   a,(hl)
    lda (zHL0)
; 6:B094 and  00fh
    and #$0F
; 6:B096 cp   b
    cmp zB0
; 6:B097 jr   z,b06_L_B09A
    beq z_b06_L_B09A
; 6:B099 inc  a
    inc a
z_b06_L_B09A:
; 6:B09A ld   (hl),a
    sta (zHL0)
; 6:B09B ld   e,a
    sta zE0
; 6:B09C ld   a,c
    lda zC0
; 6:B09D jp   palette_set
    jmp palette_set
z_palette_color_step_brighter_x:
; 6:B077 ld   a,(hl)
    lda (zHL1)
; 6:B078 and  0f0h
    and #$F0
; 6:B07A cp   b
    cmp zB1
; 6:B07B jr   z,b06_L_B07F
    beq z_b06_L_B07F_x
; 6:B07D add  a,010h
    clc
    adc #$10
z_b06_L_B07F_x:
; 6:B07F ld   d,a
    sta zD1
; 6:B080 exx
; 6:B081 ld   a,b
    lda zB0
; 6:B082 exx
; 6:B083 ld   b,a
    sta zB1
; 6:B084 ld   a,(hl)
    lda (zHL1)
; 6:B085 and  00fh
    and #$0F
; 6:B087 cp   b
    cmp zB1
; 6:B088 jr   z,b06_L_B08B
    beq z_b06_L_B08B_x
; 6:B08A inc  a
    inc a
z_b06_L_B08B_x:
; 6:B08B or   d
    ora zD1
; 6:B08C ld   (hl),a
    sta (zHL1)
; 6:B08D ld   d,a
    sta zD1
; 6:B08E exx
; 6:B08F ld   a,c
    lda zC0
; 6:B090 exx
; 6:B091 ld   b,a
    sta zB1
; 6:B092 inc  hl
    inc zL1
    bne m288
    inc zH1
m288:
; 6:B093 ld   a,(hl)
    lda (zHL1)
; 6:B094 and  00fh
    and #$0F
; 6:B096 cp   b
    cmp zB1
; 6:B097 jr   z,b06_L_B09A
    beq z_b06_L_B09A_x
; 6:B099 inc  a
    inc a
z_b06_L_B09A_x:
; 6:B09A ld   (hl),a
    sta (zHL1)
; 6:B09B ld   e,a
    sta zE1
; 6:B09C ld   a,c
    lda zC1
; 6:B09D jp   palette_set
    jmp palette_set
z_ending_spawn_hero:
; 6:B0F8 ld   de,080dch
    ldx #<($80DC)
    stx zE0
    ldx #>($80DC)
    stx zD0
; 6:B0FB ld   c,031h
    ldx #$31
    stx zC0
; 6:B0FD jp   object_a_alloc
    jmp z_object_a_alloc
z_ending_spawn_stars:
; 6:B100 ld   b,008h
    ldx #$08
    stx zB0
; 6:B102 ld   c,032h
    ldx #$32
    stx zC0
; 6:B104 ld   hl,tbl_ending_star_init
    ldx #<(d_tbl_ending_star_init)
    stx zL0
    ldx #>(d_tbl_ending_star_init)
    stx zH0
z_b06_L_B107:
; 6:B107 ld   e,(hl)
    lda (zHL0)
    sta zE0
; 6:B108 inc  hl
    inc zL0
    bne m289
    inc zH0
m289:
; 6:B109 ld   d,(hl)
    lda (zHL0)
    sta zD0
; 6:B10A inc  hl
    inc zL0
    bne m290
    inc zH0
m290:
; 6:B10B push bc
    ldx zB0
    phx
    ldx zC0
    phx
; 6:B10C push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 6:B10D call object_a_alloc
    jsr z_object_a_alloc
; 6:B110 pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 6:B111 pop  bc
    plx
    stx zC0
    plx
    stx zB0
; 6:B112 djnz b06_L_B107
    dec zB0
    bne z_b06_L_B107
; 6:B114 ret
    rts
z_sub24_c_de_minus_shadow:
; 6:B165 ex   de,hl
    ldx zE0
    stx zL0
    ldx zD0
    stx zH0
; 6:B166 exx
; 6:B167 push de
    ldx zD1
    phx
    ldx zE1
    phx
; 6:B168 exx
; 6:B169 pop  de
    plx
    stx zE0
    plx
    stx zD0
; 6:B16A and  a
; 6:B16B sbc  hl,de
    sec
    lda zL0
    sbc zE0
    sta zL0
    lda zH0
    sbc zD0
    sta zH0
; 6:B16D ld   a,c
    lda zC0
; 6:B16E exx
; 6:B16F sbc  a,c
    sbc zC1
; 6:B170 exx
; 6:B171 ex   de,hl
    ldx zL0
    ldy zE0
    stx zE0
    sty zL0
    ldx zH0
    ldy zD0
    stx zD0
    sty zH0
; 6:B172 ld   c,a
    sta zC0
; 6:B173 ret
    rts
z_scale_de_by_7_8_per_object_slot:
; 6:B199 push ix
    ldx zIX+1
    phx
    ldx zIX
    phx
; 6:B19B pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 6:B19C add  hl,hl
    asl zL0
    rol zH0
; 6:B19D ld   a,h
    lda zH0
; 6:B19E and  003h
    and #$03
; 6:B1A0 inc  a
    inc a
z_b06_L_B1A1:
; 6:B1A1 dec  a
    dec a
; 6:B1A2 ret  z
    bne r291
    rts
r291:
; 6:B1A3 push de
    ldx zD0
    phx
    ldx zE0
    phx
; 6:B1A4 sra  d
    sax
    lda zD0
    asl a
    sax
    ror zD0
; 6:B1A6 rr   e
    ror zE0
; 6:B1A8 sra  d
    sax
    lda zD0
    asl a
    sax
    ror zD0
; 6:B1AA rr   e
    ror zE0
; 6:B1AC sra  d
    sax
    lda zD0
    asl a
    sax
    ror zD0
; 6:B1AE rr   e
    ror zE0
; 6:B1B0 pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 6:B1B1 sbc  hl,de
    bcs n292a
    sec
    bra n292b
n292a: clc
n292b:
    sax
    lda zL0
    sbc zE0
    sta zL0
    lda zH0
    sbc zD0
    sta zH0
    sax
; 6:B1B3 ex   de,hl
    ldx zL0
    ldy zE0
    stx zE0
    sty zL0
    ldx zH0
    ldy zD0
    stx zD0
    sty zH0
; 6:B1B4 jr   b06_L_B1A1
    bra z_b06_L_B1A1
z_ending_init_objects:
; 6:B1CE xor  a
    cla
; 6:B1CF ld   (g_flight_index),a
    sta $2B32
; 6:B1D2 ld   h,a
    sta zH0
; 6:B1D3 ld   l,03ch
    ldx #$3C
    stx zL0
; 6:B1D5 ld   (g_flight_timer),hl
    ldx zL0
    stx $2B30
    ldx zH0
    stx $2B30+1
; 6:B1D8 ld   hl,g_ending_obj0
    ldx #<($3900)
    stx zL0
    ldx #>($3900)
    stx zH0
; 6:B1DB call ending_set_obj_field0c_first
    jsr z_ending_set_obj_field0c_first
; 6:B1DE ld   hl,g_ending_obj1
    ldx #<($3980)
    stx zL0
    ldx #>($3980)
    stx zH0
; 6:B1E1 call ending_set_obj_field0c_second
    jsr z_ending_set_obj_field0c_second
; 6:B1E4 call enemyA_array_clear
    jsr z_enemyA_array_clear
; 6:B1E7 call spawn_state_clear
    jsr z_spawn_state_clear
; 6:B1EA call ending_spawn_hero
    jsr z_ending_spawn_hero
; 6:B1ED call ending_spawn_stars
    jsr z_ending_spawn_stars
; 6:B1F0 ret
    rts
z_ending_set_obj_field0c_first:
; 6:B1F1 ld   de,00010h
    ldx #<($0010)
    stx zE0
    stz zD0
; 6:B1F4 jr   b06_L_B1F9
    bra z_b06_L_B1F9
z_b06_L_B1F9:
; 6:B1F9 ld   a,00ch
    lda #$0C
; 6:B1FB add  a,l
    clc
    adc zL0
; 6:B1FC ld   l,a
    sta zL0
; 6:B1FD ld   (hl),e
    lda zE0
    sta (zHL0)
; 6:B1FE inc  hl
    inc zL0
    bne m293
    inc zH0
m293:
; 6:B1FF ld   (hl),d
    lda zD0
    sta (zHL0)
; 6:B200 ret
    rts
z_ending_set_obj_field0c_second:
; 6:B1F6 ld   de,00010h
    ldx #<($0010)
    stx zE0
    stz zD0
    bra z_b06_L_B1F9
z_ending_flight_update:
; 6:B201 call ending_move_two_objects
    jsr z_ending_move_two_objects
; 6:B204 call ending_scroll_by_object_speed
    jsr z_ending_scroll_by_object_speed
; 6:B207 ld   hl,(g_flight_timer)
    ldx $2B30
    stx zL0
    ldx $2B30+1
    stx zH0
; 6:B20A ld   a,(g_flight_index)
    lda $2B32
; 6:B20D ld   de,tbl_ending_flight_script
    ldx #<(d_tbl_ending_flight_script)
    stx zE0
    ldx #>(d_tbl_ending_flight_script)
    stx zD0
; 6:B210 call script_timer_step_next_entry
    jsr z_script_timer_step_next_entry
; 6:B213 ld   (g_flight_timer),hl
    php
    ldx zL0
    stx $2B30
    ldx zH0
    stx $2B30+1
    plp
; 6:B216 ret  nz
    beq r294
    rts
r294:
; 6:B217 ld   hl,g_flight_index
    ldx #<($2B32)
    stx zL0
    ldx #>($2B32)
    stx zH0
; 6:B21A inc  (hl)
    sax
    lda (zHL0)
    inc a
    sta (zHL0)
    sax
; 6:B21B jp   b06_L_AFDC
    bra z_b06_L_AFDC
z_b06_L_AFDC:
; 6:AFDC call jump_inline_table
    asl a
    tax
    jmp (t_6_AFDC,x)
z_ending_move_two_objects:
; 6:B21E ld   ix,g_ending_obj0
    ldx #<($3900)
    stx zIX
    ldx #>($3900)
    stx zIX+1
; 6:B222 call ending_obj_move_capped_accel
    jsr z_ending_obj_move_capped_accel
; 6:B225 ld   ix,g_ending_obj1
    ldx #<($3980)
    stx zIX
    ldx #>($3980)
    stx zIX+1
z_ending_obj_move_capped_accel:
; 6:B229 ld   a,(ix+00bh)
    ldy #$0B
    lda (zIX),y
; 6:B22C or   a
; 6:B22D call nz,obj_apply_accel
    beq r295
    jsr z_obj_apply_accel
r295:
; 6:B230 ld   h,(ix+018h)
    ldy #$18
    lda (zIX),y
    sta zH0
; 6:B233 ld   l,(ix+017h)
    ldy #$17
    lda (zIX),y
    sta zL0
; 6:B236 ld   d,(ix+008h)
    ldy #$08
    lda (zIX),y
    sta zD0
; 6:B239 ld   e,(ix+007h)
    ldy #$07
    lda (zIX),y
    sta zE0
; 6:B23C xor  a
    cla
; 6:B23D add  hl,de
    clc
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
; 6:B23E adc  a,(ix+019h)
    ldy #$19
    adc (zIX),y
; 6:B241 ld   (ix+019h),a
    sta (zIX),y
; 6:B244 ld   (ix+018h),h
    ldy #$18
    sax
    lda zH0
    sta (zIX),y
    sax
; 6:B247 ld   (ix+017h),l
    ldy #$17
    sax
    lda zL0
    sta (zIX),y
    sax
; 6:B24A ld   hl,01000h
    stz zL0
    ldx #>($1000)
    stx zH0
; 6:B24D or   a
; 6:B24E sbc  hl,de
    sec
    lda zL0
    sbc zE0
    lda zH0
    sbc zD0
; 6:B250 ret  nc
    bcc r296
    rts
r296:
; 6:B251 ld   (ix+00bh),000h
    ldy #$0B
    cla
    sta (zIX),y
; 6:B255 ret
    rts
z_objB09_erase_all:
; 6:B2E2 set  7,(ix+030h)
    ldy #$30
    lda (zIX),y
    ora #$80
    sta (zIX),y
; 6:B2E6 ret
    rts
z_objB09_animate_4frames:
; 6:B2EC dec  (ix+006h)
    ldy #$06
    sax
    lda (zIX),y
    dec a
    sta (zIX),y
    sax
; 6:B2EF ret  nz
    beq r297
    rts
r297:
; 6:B2F0 ld   (ix+006h),008h
    lda #$08
    sta (zIX),y
; 6:B2F4 ld   a,(ix+048h)
    ldy #$48
    lda (zIX),y
; 6:B2F7 dec  a
    dec a
; 6:B2F8 jp   p,b06_L_B2FD
    bpl z_b06_L_B2FD
; 6:B2FB ld   a,003h
    lda #$03
z_b06_L_B2FD:
; 6:B2FD ld   (ix+048h),a
    ldy #$48
    sta (zIX),y
; 6:B300 ld   hl,tbl_objB09_pattern
    ldx #<(d_tbl_objB09_pattern)
    stx zL0
    ldx #>(d_tbl_objB09_pattern)
    stx zH0
; 6:B303 call read_word_table_hl
    jsr z_read_word_table_hl
; 6:B306 ld   (ix+026h),h
    ldy #$26
    sax
    lda zH0
    sta (zIX),y
    sax
; 6:B309 ld   (ix+02eh),l
    ldy #$2E
    sax
    lda zL0
    sta (zIX),y
    sax
; 6:B30C ret
    rts
z_ending_spawn_sparkles:
; 6:B35B call spawn_state_clear
    jsr z_spawn_state_clear
; 6:B35E call enemyA_array_clear
    jsr z_enemyA_array_clear
; 6:B361 ld   b,00ah
    ldx #$0A
    stx zB0
; 6:B363 ld   c,033h
    ldx #$33
    stx zC0
; 6:B365 ld   hl,tbl_ending_twinkle_init
    ldx #<(d_tbl_ending_twinkle_init)
    stx zL0
    ldx #>(d_tbl_ending_twinkle_init)
    stx zH0
z_b06_L_B368:
; 6:B368 ld   e,(hl)
    lda (zHL0)
    sta zE0
; 6:B369 inc  hl
    inc zL0
    bne m298
    inc zH0
m298:
; 6:B36A ld   d,(hl)
    lda (zHL0)
    sta zD0
; 6:B36B inc  hl
    inc zL0
    bne m299
    inc zH0
m299:
; 6:B36C push bc
    ldx zB0
    phx
    ldx zC0
    phx
; 6:B36D push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 6:B36E call object_a_alloc
    jsr z_object_a_alloc
; 6:B371 pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 6:B372 pop  bc
    plx
    stx zC0
    plx
    stx zB0
; 6:B373 djnz b06_L_B368
    dec zB0
    bne z_b06_L_B368
; 6:B375 ret
    rts
z_ending_spawn_sparkles_x:
; 6:B35B call spawn_state_clear
    jsr z_spawn_state_clear_x
; 6:B35E call enemyA_array_clear
    jsr z_enemyA_array_clear_x
; 6:B361 ld   b,00ah
    ldx #$0A
    stx zB1
; 6:B363 ld   c,033h
    ldx #$33
    stx zC1
; 6:B365 ld   hl,tbl_ending_twinkle_init
    ldx #<(d_tbl_ending_twinkle_init)
    stx zL1
    ldx #>(d_tbl_ending_twinkle_init)
    stx zH1
z_b06_L_B368_x:
; 6:B368 ld   e,(hl)
    lda (zHL1)
    sta zE1
; 6:B369 inc  hl
    inc zL1
    bne m300
    inc zH1
m300:
; 6:B36A ld   d,(hl)
    lda (zHL1)
    sta zD1
; 6:B36B inc  hl
    inc zL1
    bne m301
    inc zH1
m301:
; 6:B36C push bc
    ldx zB1
    phx
    ldx zC1
    phx
; 6:B36D push hl
    ldx zH1
    phx
    ldx zL1
    phx
; 6:B36E call object_a_alloc
    jsr z_object_a_alloc_x
; 6:B371 pop  hl
    plx
    stx zL1
    plx
    stx zH1
; 6:B372 pop  bc
    plx
    stx zC1
    plx
    stx zB1
; 6:B373 djnz b06_L_B368
    dec zB1
    bne z_b06_L_B368_x
; 6:B375 ret
    rts
z_password_screen:
; 6:B3A8 ld   a,(g_password_step)
    lda $2337
; 6:B3AB dec  a
    dec a
; 6:B3AC jr   z,b06_L_B40F
    beq z_b06_L_B40F
; 6:B3AE dec  a
    dec a
; 6:B3AF jp   z,b06_L_B78C
    bne *+5
    jmp z_b06_L_B78C
; 6:B3B2 dec  a
    dec a
; 6:B3B3 jp   z,password_check
    bne *+5
    jmp z_password_check
; 6:B3B6 dec  a
    dec a
; 6:B3B7 jp   z,b06_L_BA36
    bne *+5
    jmp z_b06_L_BA36
; 6:B3BA jp   p,b06_L_BA4A
    bmi *+5
    jmp z_b06_L_BA4A
; 6:B3BD ld   hl,01720h
    ldx #<($1720)
    stx zL0
    ldx #>($1720)
    stx zH0
; 6:B3C0 ld   a,0cch
    lda #$CC
; 6:B3C2 ld   bc,0d040h
    ldx #<($D040)
    stx zC0
    ldx #>($D040)
    stx zB0
; 6:B3C5 call popup_window_open
    jsr z_popup_window_open
; 6:B3C8 ld   a,0ffh
    lda #$FF
; 6:B3CA ld   hl,01923h
    ldx #<($1923)
    stx zL0
    ldx #>($1923)
    stx zH0
; 6:B3CD ld   bc,0ca3ah
    ldx #<($CA3A)
    stx zC0
    ldx #>($CA3A)
    stx zB0
; 6:B3D0 call fill_rect_scrolled
    jsr z_fill_rect_scrolled
; 6:B3D3 ld   hl,text_b06_B3EC
    ldx #<(d_text_b06_B3EC)
    stx zL0
    ldx #>(d_text_b06_B3EC)
    stx zH0
; 6:B3D6 call draw_text_list_scrolled
    jsr z_draw_text_list_scrolled
; 6:B3D9 ld   hl,text_b06_B3F7
    ldx #<(d_text_b06_B3F7)
    stx zL0
    ldx #>(d_text_b06_B3F7)
    stx zH0
; 6:B3DC call draw_text_list_scrolled
    jsr z_draw_text_list_scrolled
; 6:B3DF call password_show_current_code
    jsr z_password_show_current_code
; 6:B3E2 ld   a,049h
    lda #$49
; 6:B3E4 call sound_request_filtered
    jsr sound_request_filtered
z_b06_L_B3E7:
; 6:B3E7 ld   hl,g_password_step
    ldx #<($2337)
    stx zL0
    ldx #>($2337)
    stx zH0
; 6:B3EA inc  (hl)
    lda (zHL0)
    inc a
    sta (zHL0)
; 6:B3EB ret
    rts
z_b06_L_B40F:
; 6:B40F ld   a,008h
    lda #$08
; 6:B411 call SNSMAT
    jsr q_SNSMAT
; 6:B414 bit  1,a
    bit #$02
; 6:B416 jr   z,b06_L_B42B
    beq z_b06_L_B42B
; 6:B418 ld   a,(g_input_pressed)
    lda $2306
; 6:B41B and  010h
    and #$10
; 6:B41D ret  z
    bne r302
    rts
r302:
; 6:B41E ld   a,05bh
    lda #$5B
; 6:B420 ld   (g_snd_fade_next_id),a
    sta $22F4
; 6:B423 ld   a,004h
    lda #$04
; 6:B425 ld   (g_password_step),a
    sta $2337
; 6:B428 jp   b06_L_BA36
    jmp z_b06_L_BA36
z_b06_L_B42B:
; 6:B42B ld   hl,text_b06_B3F7
    ldx #<(d_text_b06_B3F7)
    stx zL0
    ldx #>(d_text_b06_B3F7)
    stx zH0
; 6:B42E call erase_text_list_scrolled
    jsr z_erase_text_list_scrolled
; 6:B431 ld   de,03038h
    ldx #<($3038)
    stx zE0
    ldx #>($3038)
    stx zD0
; 6:B434 ld   c,000h
    stz zC0
; 6:B436 ld   hl,text_b06_B3F9
    ldx #<(d_text_b06_B3F9)
    stx zL0
    ldx #>(d_text_b06_B3F9)
    stx zH0
; 6:B439 call draw_text_run_scrolled
    jsr z_draw_text_run_scrolled
; 6:B43C jr   b06_L_B3E7
    bra z_b06_L_B3E7
z_b06_L_B78C:
; 6:B78C jp password_keyboard
    jmp q_password_keyboard
z_password_check:
; 6:B7FA call password_match_keywords
    jsr z_password_match_keywords
; 6:B7FD jr   nz,b06_L_B822
    bne z_b06_L_B822
; 6:B7FF ld   hl,g_password_input
    ldx #<($3582)
    stx zL0
    ldx #>($3582)
    stx zH0
; 6:B802 call password_chars_to_values
    jsr z_password_chars_to_values
; 6:B805 ld   hl,g_password_input
    ldx #<($3582)
    stx zL0
    ldx #>($3582)
    stx zH0
; 6:B808 call password_xor
    jsr z_password_xor
; 6:B80B call password_xor_check
    jsr z_password_xor_check
; 6:B80E or   a
    ora #$00
; 6:B80F jr   nz,b06_L_B827
    bne z_b06_L_B827
; 6:B811 call password_decode_fields
    jsr z_password_decode_fields
; 6:B814 ld   a,(g_restart_flag)
    lda $2585
; 6:B817 cp   080h
    cmp #$80
; 6:B819 jr   nz,b06_L_B827
    bne z_b06_L_B827
; 6:B81B ld   a,(g_password_out)
    lda $3502
; 6:B81E cp   0ffh
    cmp #$FF
; 6:B820 jr   z,b06_L_B827
    beq z_b06_L_B827
z_b06_L_B822:
; 6:B822 call password_show_correct
    jsr z_password_show_correct
; 6:B825 jr   b06_L_B833
    bra z_b06_L_B833
z_b06_L_B827:
; 6:B827 ld   hl,text_b06_B3EC
    ldx #<(d_text_b06_B3EC)
    stx zL0
    ldx #>(d_text_b06_B3EC)
    stx zH0
; 6:B82A call erase_text_list_scrolled
    jsr z_erase_text_list_scrolled
; 6:B82D ld   hl,text_b06_B84A
    ldx #<(d_text_b06_B84A)
    stx zL0
    ldx #>(d_text_b06_B84A)
    stx zH0
; 6:B830 call draw_text_list_scrolled
    jsr z_draw_text_list_scrolled
z_b06_L_B833:
; 6:B833 ld   a,01eh
    lda #$1E
; 6:B835 ld   (g_state_timer),a
    sta $2304
; 6:B838 ld   a,05bh
    lda #$5B
; 6:B83A ld   (g_snd_fade_next_id),a
    sta $22F4
; 6:B83D jp   b06_L_B3E7
    jmp z_b06_L_B3E7
z_b06_L_BA36:
; 6:BA36 ld   a,(g_snd_ch0_id)
    lda $2212
; 6:BA39 or   a
; 6:BA3A ret  nz
    beq r303
    rts
r303:
; 6:BA3B ld   hl,01720h
    ldx #<($1720)
    stx zL0
    ldx #>($1720)
    stx zH0
; 6:BA3E ld   bc,0d040h
; 6:BA41 call popup_window_close_reload_tiles
    jsr z_popup_window_close_reload_tiles
; 6:BA44 call sprites_enable
; 6:BA47 jp   b06_L_B3E7
    jmp z_b06_L_B3E7
z_b06_L_BA4A:
; 6:BA4A ret
    rts
z_password_show_current_code:
; 6:B43E call password_encode
    jsr z_password_encode
; 6:B441 ld   hl,g_password_out
    ldx #<($3502)
    stx zL0
    ldx #>($3502)
    stx zH0
; 6:B444 call password_xor
    jsr z_password_xor
; 6:B447 ld   hl,g_password_out
    ldx #<($3502)
    stx zL0
    ldx #>($3502)
    stx zH0
; 6:B44A call password_values_to_chars
    jsr z_password_values_to_chars
; 6:B44D ld   hl,g_password_print_pos
    ldx #<($3500)
    stx zL0
    ldx #>($3500)
    stx zH0
; 6:B450 call draw_text_list_scrolled
    jsr z_draw_text_list_scrolled
; 6:B453 call password_init_input_buffer
    jsr z_password_init_input_buffer
; 6:B456 ret
    rts
z_password_init_input_buffer:
; 6:B457 ld   hl,04830h
    ldx #<($4830)
    stx zL0
    ldx #>($4830)
    stx zH0
; 6:B45A ld   (g_password_input_pos),hl
    ldx zL0
    stx $3580
    ldx zH0
    stx $3580+1
; 6:B45D ld   hl,g_password_input
    ldx #<($3582)
    stx zL0
    ldx #>($3582)
    stx zH0
; 6:B460 ld   (g_password_cursor),hl
    ldx zL0
    stx $25B4
    ldx zH0
    stx $25B4+1
; 6:B463 ld   de,0e983h
    ldx #<($3583)
    stx zE0
    ldx #>($3583)
    stx zD0
; 6:B466 ld   bc,0007fh
    ldx #<($007F)
    stx zC0
    stz zB0
; 6:B469 ld   (hl),0ffh
    lda #$FF
    sta (zHL0)
; 6:B46B ldir
    jsr n_ldir0
; 6:B46D ret
    rts
z_password_xor:
; 6:B46E ld   a,(hl)
    lda (zHL0)
; 6:B46F ld   e,a
    sta zE0
; 6:B470 ex   de,hl
    ldx zL0
    ldy zE0
    stx zE0
    sty zL0
    ldx zH0
    stx zD0
; 6:B471 ld h,000h
    stz zH0
; 6:B471 push de
    ldx zD0
    phx
    ldx zE0
    phx
; 6:B471 ld de,pw_key
    ldx #<(d_pw_key)
    stx zE0
    ldx #>(d_pw_key)
    stx zD0
; 6:B471 add hl,de
    clc
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
; 6:B471 pop de
    plx
    stx zE0
    plx
    stx zD0
; 6:B473 inc  de
    inc zE0
    bne m304
    inc zD0
m304:
z_b06_L_B474:
; 6:B474 ld   a,(de)
    lda (zDE0)
; 6:B475 cp   0ffh
    cmp #$FF
; 6:B477 ret  z
    bne r305
    rts
r305:
; 6:B478 xor  (hl)
    eor (zHL0)
; 6:B479 and  01fh
    and #$1F
; 6:B47B ld   (de),a
    sta (zDE0)
; 6:B47C inc  de
    inc zE0
    bne m306
    inc zD0
m306:
; 6:B47D inc  hl
    inc zL0
    bne m307
    inc zH0
m307:
; 6:B47E jr   b06_L_B474
    bra z_b06_L_B474
z_password_put_value_and_xor:
; 6:B480 cp   01fh
    cmp #$1F
; 6:B482 jr   c,b06_L_B486
    bcc z_b06_L_B486
; 6:B484 ld   a,01fh
    lda #$1F
z_b06_L_B486:
; 6:B486 ld   (bc),a
    sta (zBC0)
; 6:B487 inc  bc
    inc zC0
    bne m308
    inc zB0
m308:
; 6:B488 xor  d
    eor zD0
; 6:B489 ld   d,a
    sta zD0
; 6:B48A ret
    clc
    rts
z_password_encode:
; 6:B48B call player_set_restart_after_death
    jsr z_player_set_restart_after_death
; 6:B48E ld   d,000h
    stz zD0
; 6:B490 ld   bc,03830h
    ldx #<($3830)
    stx zC0
    ldx #>($3830)
    stx zB0
; 6:B493 ld   (g_password_print_pos),bc
    ldx zC0
    stx $3500
    ldx zB0
    stx $3500+1
; 6:B497 ld   bc,g_password_out
    ldx #<($3502)
    stx zC0
    ldx #>($3502)
    stx zB0
; 6:B49A ld   a,r
    jsr r_reg
; 6:B49C rrca
    lsr a
; 6:B49D rrca
    lsr a
; 6:B49E and  01fh
    and #$1F
; 6:B4A0 call password_put_value_and_xor
    jsr z_password_put_value_and_xor
; 6:B4A3 ld   a,(g_restart_area)
    lda $2586
; 6:B4A6 call password_put_value_and_xor
    jsr z_password_put_value_and_xor
; 6:B4A9 ld   a,(g_column)
    lda $2583
; 6:B4AC cp   003h
    cmp #$03
; 6:B4AE ld   a,(g_restart_pos)
    php
    lda $2587
    plp
; 6:B4B1 jr   nz,b06_L_B4B5
    bne z_b06_L_B4B5
; 6:B4B3 ld   a,01fh
    lda #$1F
z_b06_L_B4B5:
; 6:B4B5 ld   h,a
    sta zH0
; 6:B4B6 and  00fh
    and #$0F
; 6:B4B8 call password_put_value_and_xor
    jsr z_password_put_value_and_xor
; 6:B4BB ld   a,h
    lda zH0
; 6:B4BC rrca
    lsr a
; 6:B4BD rrca
    lsr a
; 6:B4BE rrca
    lsr a
; 6:B4BF rrca
    lsr a
; 6:B4C0 and  00fh
    and #$0F
; 6:B4C2 call password_put_value_and_xor
    jsr z_password_put_value_and_xor
; 6:B4C5 ld   a,(g_rest_bcd)
    lda $2360
; 6:B4C8 ld   l,a
    sta zL0
; 6:B4C9 and  00fh
    and #$0F
; 6:B4CB ld   h,a
    sta zH0
; 6:B4CC xor  l
    eor zL0
; 6:B4CD rrca
    lsr a
    bcc m309
    ora #$80
m309:
; 6:B4CE rrca
    lsr a
    bcc m310
    ora #$80
m310:
; 6:B4CF rrca
    lsr a
    bcc m311
    ora #$80
m311:
; 6:B4D0 rrca
    lsr a
    bcc m312
    ora #$80
m312:
; 6:B4D1 add  a,a
    asl a
; 6:B4D2 ld   l,a
    sta zL0
; 6:B4D3 add  a,a
    asl a
; 6:B4D4 add  a,a
    asl a
; 6:B4D5 add  a,l
    clc
    adc zL0
; 6:B4D6 add  a,h
    clc
    adc zH0
; 6:B4D7 call password_put_value_and_xor
    jsr z_password_put_value_and_xor
; 6:B4DA ld   a,(g_restart_x)
    lda $258A
; 6:B4DD rrca
    lsr a
; 6:B4DE rrca
    lsr a
; 6:B4DF rrca
    lsr a
; 6:B4E0 and  01fh
    and #$1F
; 6:B4E2 call password_put_value_and_xor
    jsr z_password_put_value_and_xor
; 6:B4E5 ld   a,(g_restart_y)
    lda $2589
; 6:B4E8 rrca
    lsr a
; 6:B4E9 rrca
    lsr a
; 6:B4EA rrca
    lsr a
; 6:B4EB and  01fh
    and #$1F
; 6:B4ED call password_put_value_and_xor
    jsr z_password_put_value_and_xor
; 6:B4F0 ld   a,(g_item_boss_door_keys_6)
    lda $26A0
; 6:B4F3 and  001h
    and #$01
; 6:B4F5 rlca
    cmp #$80
    rol a
; 6:B4F6 ld   l,a
    sta zL0
; 6:B4F7 ld   a,(g_item_door2_keys_6)
    lda $26B8
; 6:B4FA and  001h
    and #$01
; 6:B4FC or   l
    ora zL0
; 6:B4FD rlca
    cmp #$80
    rol a
; 6:B4FE rlca
    cmp #$80
    rol a
; 6:B4FF ld   l,a
    sta zL0
; 6:B500 ld   a,(g_area_map_bits)
    lda $2675
; 6:B503 and  020h
    and #$20
; 6:B505 rrca
    lsr a
    bcc m313
    ora #$80
m313:
; 6:B506 or   l
    ora zL0
; 6:B507 ld   l,a
    sta zL0
; 6:B508 ld   a,(g_item_speed_lv)
    lda $2650
; 6:B50B and  003h
    and #$03
; 6:B50D or   l
    ora zL0
; 6:B50E call password_put_value_and_xor
    jsr z_password_put_value_and_xor
; 6:B511 ld   hl,g_item_boss_door_keys
    ldx #<($268C)
    stx zL0
    ldx #>($268C)
    stx zH0
; 6:B514 call password_pack5
    jsr z_password_pack5
; 6:B517 call password_put_value_and_xor
    jsr z_password_put_value_and_xor
; 6:B51A ld   hl,g_item_door2_keys
    ldx #<($26A4)
    stx zL0
    ldx #>($26A4)
    stx zH0
; 6:B51D call password_pack5
    jsr z_password_pack5
; 6:B520 call password_put_value_and_xor
    jsr z_password_put_value_and_xor
; 6:B523 ld   a,(g_warp_tickets)
    lda $2684
; 6:B526 or   a
; 6:B527 ld   l,000h
    stz zL0
; 6:B529 jr   z,b06_L_B52D
    beq z_b06_L_B52D
; 6:B52B ld   l,010h
    ldx #$10
    stx zL0
z_b06_L_B52D:
; 6:B52D ld   a,(g_stage_map_bits)
    lda $2679
; 6:B530 and  020h
    and #$20
; 6:B532 or   l
    ora zL0
; 6:B533 rrca
    lsr a
    bcc m314
    ora #$80
m314:
; 6:B534 ld   l,a
    sta zL0
; 6:B535 ld   a,(g_shot_power)
    lda $265C
; 6:B538 and  007h
    and #$07
; 6:B53A or   l
    ora zL0
; 6:B53B call password_put_value_and_xor
    jsr z_password_put_value_and_xor
; 6:B53E ld   hl,g_item_door3_keys
    ldx #<($26BC)
    stx zL0
    ldx #>($26BC)
    stx zH0
; 6:B541 call password_pack5
    jsr z_password_pack5
; 6:B544 call password_put_value_and_xor
    jsr z_password_put_value_and_xor
; 6:B547 ld   a,(g_powerup_currency)
    lda $2645
; 6:B54A rrca
    lsr a
; 6:B54B rrca
    lsr a
; 6:B54C and  03fh
    and #$3F
; 6:B54E call password_put_value_and_xor
    jsr z_password_put_value_and_xor
; 6:B551 ld   a,(g_keep_equip_stock)
    lda $2670
; 6:B554 call password_put_value_and_xor
    jsr z_password_put_value_and_xor
; 6:B557 ld   a,(g_area_map_uses)
    lda $2674
; 6:B55A and  01fh
    and #$1F
; 6:B55C call password_put_value_and_xor
    jsr z_password_put_value_and_xor
; 6:B55F ld   a,(g_stage_map_bits)
    lda $2679
; 6:B562 and  01fh
    and #$1F
; 6:B564 call password_put_value_and_xor
    jsr z_password_put_value_and_xor
; 6:B567 ld   a,(0e907h)
    lda $3507
; 6:B56A ld   h,a
    sta zH0
; 6:B56B ld   a,(0e908h)
    lda $3508
; 6:B56E add  a,h
    clc
    adc zH0
; 6:B56F and  01fh
    and #$1F
; 6:B571 call password_put_value_and_xor
    jsr z_password_put_value_and_xor
; 6:B574 ld   hl,g_item_hearts
    ldx #<($26DC)
    stx zL0
    ldx #>($26DC)
    stx zH0
; 6:B577 call password_pack5
    jsr z_password_pack5
; 6:B57A call password_put_value_and_xor
    jsr z_password_put_value_and_xor
; 6:B57D ld   a,(g_weapon)
    lda $2640
; 6:B580 call password_put_value_and_xor
    jsr z_password_put_value_and_xor
; 6:B583 ld   a,(g_rank)
    lda $25AA
; 6:B586 call password_put_value_and_xor
    jsr z_password_put_value_and_xor
; 6:B589 ld   a,d
    lda zD0
; 6:B58A and  01fh
    and #$1F
; 6:B58C call password_put_value_and_xor
    jsr z_password_put_value_and_xor
; 6:B58F ld   a,0ffh
    lda #$FF
; 6:B591 ld   (bc),a
    sta (zBC0)
; 6:B592 ret
    rts
z_password_char_swap_dec:
; 6:B593 cp   05ah
    cmp #$5A
; 6:B595 jr   nz,b06_L_B599
    bne z_b06_L_B599
; 6:B597 ld   a,030h
    lda #$30
z_b06_L_B599:
; 6:B599 cp   059h
    cmp #$59
; 6:B59B ret  nz
    beq r315
    rts
r315:
; 6:B59C ld   a,04fh
    lda #$4F
; 6:B59E ret
    rts
z_password_char_swap_enc:
; 6:B59F cp   030h
    cmp #$30
; 6:B5A1 jr   nz,b06_L_B5A5
    bne z_b06_L_B5A5
; 6:B5A3 ld   a,05ah
    lda #$5A
z_b06_L_B5A5:
; 6:B5A5 cp   04fh
    cmp #$4F
; 6:B5A7 ret  nz
    beq r316
    rts
r316:
; 6:B5A8 ld   a,059h
    lda #$59
; 6:B5AA ret
    rts
z_password_pack5:
; 6:B5B4 push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 6:B5B5 exx
; 6:B5B6 pop  hl
    plx
    stx zL1
    plx
    stx zH1
; 6:B5B7 ld   e,000h
    stz zE1
; 6:B5B9 ld   bc,00004h
    ldx #<($0004)
    stx zC1
    stz zB1
; 6:B5BC ld   a,(hl)
    lda (zHL1)
; 6:B5BD rra
    ror a
; 6:B5BE rl   e
    rol zE1
; 6:B5C0 add  hl,bc
    clc
    lda zL1
    adc zC1
    sta zL1
    lda zH1
    adc zB1
    sta zH1
; 6:B5C1 ld   a,(hl)
    lda (zHL1)
; 6:B5C2 rra
    ror a
; 6:B5C3 rl   e
    rol zE1
; 6:B5C5 add  hl,bc
    clc
    lda zL1
    adc zC1
    sta zL1
    lda zH1
    adc zB1
    sta zH1
; 6:B5C6 ld   a,(hl)
    lda (zHL1)
; 6:B5C7 rra
    ror a
; 6:B5C8 rl   e
    rol zE1
; 6:B5CA add  hl,bc
    clc
    lda zL1
    adc zC1
    sta zL1
    lda zH1
    adc zB1
    sta zH1
; 6:B5CB ld   a,(hl)
    lda (zHL1)
; 6:B5CC rra
    ror a
; 6:B5CD rl   e
    rol zE1
; 6:B5CF add  hl,bc
    clc
    lda zL1
    adc zC1
    sta zL1
    lda zH1
    adc zB1
    sta zH1
; 6:B5D0 ld   a,(hl)
    lda (zHL1)
; 6:B5D1 rra
    ror a
; 6:B5D2 rl   e
    rol zE1
; 6:B5D4 ld   a,e
    lda zE1
; 6:B5D5 and  01fh
    and #$1F
; 6:B5D7 exx
; 6:B5D8 ret
    rts
z_password_unpack5:
; 6:B5D9 push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 6:B5DA exx
; 6:B5DB pop  hl
    plx
    stx zL1
    plx
    stx zH1
; 6:B5DC ld   bc,00004h
    ldx #<($0004)
    stx zC1
    stz zB1
; 6:B5DF rlca
    cmp #$80
    rol a
; 6:B5E0 rlca
    cmp #$80
    rol a
; 6:B5E1 rlca
    cmp #$80
    rol a
; 6:B5E2 rl   a
    rol a
; 6:B5E4 rl   (hl)
    sax
    lda (zHL1)
    rol a
    sta (zHL1)
    sax
; 6:B5E6 add  hl,bc
    clc
    sax
    lda zL1
    adc zC1
    sta zL1
    lda zH1
    adc zB1
    sta zH1
    sax
; 6:B5E7 rl   a
    rol a
; 6:B5E9 rl   (hl)
    sax
    lda (zHL1)
    rol a
    sta (zHL1)
    sax
; 6:B5EB add  hl,bc
    clc
    sax
    lda zL1
    adc zC1
    sta zL1
    lda zH1
    adc zB1
    sta zH1
    sax
; 6:B5EC rl   a
    rol a
; 6:B5EE rl   (hl)
    sax
    lda (zHL1)
    rol a
    sta (zHL1)
    sax
; 6:B5F0 add  hl,bc
    clc
    sax
    lda zL1
    adc zC1
    sta zL1
    lda zH1
    adc zB1
    sta zH1
    sax
; 6:B5F1 rl   a
    rol a
; 6:B5F3 rl   (hl)
    sax
    lda (zHL1)
    rol a
    sta (zHL1)
    sax
; 6:B5F5 add  hl,bc
    clc
    sax
    lda zL1
    adc zC1
    sta zL1
    lda zH1
    adc zB1
    sta zH1
    sax
; 6:B5F6 rl   a
    rol a
; 6:B5F8 rl   (hl)
    sax
    lda (zHL1)
    rol a
    sta (zHL1)
    sax
; 6:B5FA and  01fh
; 6:B5FC exx
; 6:B5FD ret
    rts
z_password_decode_fields:
; 6:B5FE ld   bc,0e983h
    ldx #<($3583)
    stx zC0
    ldx #>($3583)
    stx zB0
; 6:B601 ld   a,(bc)
    lda (zBC0)
; 6:B602 inc  bc
    inc zC0
    bne m317
    inc zB0
m317:
; 6:B603 ld   (0ec0ah),a
    sta $320A
; 6:B606 ld   a,(bc)
    lda (zBC0)
; 6:B607 inc  bc
    inc zC0
    bne m318
    inc zB0
m318:
; 6:B608 ld   h,a
    sta zH0
; 6:B609 ld   a,(bc)
    lda (zBC0)
; 6:B60A inc  bc
    inc zC0
    bne m319
    inc zB0
m319:
; 6:B60B add  a,a
    asl a
; 6:B60C add  a,a
    asl a
; 6:B60D add  a,a
    asl a
; 6:B60E add  a,a
    asl a
; 6:B60F or   h
    ora zH0
; 6:B610 ld   l,a
    sta zL0
; 6:B611 ld   h,000h
    stz zH0
; 6:B613 ld   (0ec10h),hl
    ldx zL0
    stx $3210
    ldx zH0
    stx $3210+1
; 6:B616 ld   a,(bc)
    lda (zBC0)
; 6:B617 inc  bc
    inc zC0
    bne m320
    inc zB0
m320:
; 6:B618 ld   (0ec12h),a
    sta $3212
; 6:B61B ld   a,(bc)
    lda (zBC0)
; 6:B61C add  a,a
    asl a
; 6:B61D add  a,a
    asl a
; 6:B61E add  a,a
    asl a
; 6:B61F inc  bc
    inc zC0
    bne m321
    inc zB0
m321:
; 6:B620 ld   (0ec13h),a
    sta $3213
; 6:B623 ld   a,(bc)
    lda (zBC0)
; 6:B624 add  a,a
    asl a
; 6:B625 add  a,a
    asl a
; 6:B626 add  a,a
    asl a
; 6:B627 inc  bc
    inc zC0
    bne m322
    inc zB0
m322:
; 6:B628 ld   (0ec14h),a
    sta $3214
; 6:B62B ld   a,(bc)
    lda (zBC0)
; 6:B62C inc  bc
    inc zC0
    bne m323
    inc zB0
m323:
; 6:B62D ld   (g_password_values),a
    sta $3200
; 6:B630 ld   a,(bc)
    lda (zBC0)
; 6:B631 inc  bc
    inc zC0
    bne m324
    inc zB0
m324:
; 6:B632 ld   (0ec01h),a
    sta $3201
; 6:B635 ld   a,(bc)
    lda (zBC0)
; 6:B636 inc  bc
    inc zC0
    bne m325
    inc zB0
m325:
; 6:B637 ld   (0ec02h),a
    sta $3202
; 6:B63A ld   a,(bc)
    lda (zBC0)
; 6:B63B inc  bc
    inc zC0
    bne m326
    inc zB0
m326:
; 6:B63C ld   (0ec03h),a
    sta $3203
; 6:B63F ld   a,(bc)
    lda (zBC0)
; 6:B640 inc  bc
    inc zC0
    bne m327
    inc zB0
m327:
; 6:B641 ld   (0ec04h),a
    sta $3204
; 6:B644 ld   a,(bc)
    lda (zBC0)
; 6:B645 inc  bc
    inc zC0
    bne m328
    inc zB0
m328:
; 6:B646 ld   (0ec05h),a
    sta $3205
; 6:B649 ld   a,(bc)
    lda (zBC0)
; 6:B64A inc  bc
    inc zC0
    bne m329
    inc zB0
m329:
; 6:B64B ld   (0ec06h),a
    sta $3206
; 6:B64E ld   a,(bc)
    lda (zBC0)
; 6:B64F inc  bc
    inc zC0
    bne m330
    inc zB0
m330:
; 6:B650 ld   (0ec07h),a
    sta $3207
; 6:B653 ld   a,(bc)
    lda (zBC0)
; 6:B654 inc  bc
    inc zC0
    bne m331
    inc zB0
m331:
; 6:B655 ld   (0ec08h),a
    sta $3208
; 6:B658 ld   a,(0e987h)
    lda $3587
; 6:B65B ld   h,a
    sta zH0
; 6:B65C ld   a,(0e988h)
    lda $3588
; 6:B65F add  a,h
    clc
    adc zH0
; 6:B660 and  01fh
    and #$1F
; 6:B662 ld   h,a
    sta zH0
; 6:B663 ld   a,(bc)
    lda (zBC0)
; 6:B664 inc  bc
    inc zC0
    bne m332
    inc zB0
m332:
; 6:B665 sub  h
    sec
    sbc zH0
; 6:B666 ret  nz
    beq r333
    rts
r333:
; 6:B667 push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 6:B668 push de
    ldx zD0
    phx
    ldx zE0
    phx
; 6:B669 push bc
    ldx zB0
    phx
    ldx zC0
    phx
; 6:B66A ld   hl,g_item_speed_lv
    ldx #<($2650)
    stx zL0
    ldx #>($2650)
    stx zH0
; 6:B66D ld   bc,000afh
    ldx #<($00AF)
    stx zC0
    stz zB0
; 6:B670 call mem_clear_bc_plus_1
    jsr z_mem_clear_bc_plus_1
; 6:B673 pop  bc
    plx
    stx zC0
    plx
    stx zB0
; 6:B674 pop  de
    plx
    plx
; 6:B675 pop  hl
    plx
    plx
; 6:B676 ld   a,(bc)
    lda (zBC0)
; 6:B677 inc  bc
    inc zC0
    bne m334
    inc zB0
m334:
; 6:B678 ld   (0ec09h),a
    sta $3209
; 6:B67B ld   a,(bc)
    lda (zBC0)
; 6:B67C inc  bc
    inc zC0
    bne m335
    inc zB0
m335:
; 6:B67D ld   (g_weapon),a
    sta $2640
; 6:B680 ld   a,(bc)
    lda (zBC0)
; 6:B681 ld   (g_rank),a
    sta $25AA
; 6:B684 ld   a,(0ec0ah)
    lda $320A
; 6:B687 ld   (g_restart_area),a
    sta $2586
; 6:B68A ld   hl,(0ec10h)
    ldx $3210
    stx zL0
    ldx $3210+1
    stx zH0
; 6:B68D ld   (g_restart_pos),hl
    ldx zL0
    stx $2587
    ldx zH0
    stx $2587+1
; 6:B690 ld   a,(0ec12h)
    lda $3212
; 6:B693 ld   l,a
    sta zL0
; 6:B694 ld   h,000h
    stz zH0
; 6:B696 call bin16_to_bcd
    jsr z_bin16_to_bcd
; 6:B699 ld   a,e
    lda zE0
; 6:B69A ld   (g_rest_bcd),a
    sta $2360
; 6:B69D ld   a,(0ec13h)
    lda $3213
; 6:B6A0 ld   (g_restart_x),a
    sta $258A
; 6:B6A3 ld   a,(0ec14h)
    lda $3214
; 6:B6A6 ld   (g_restart_y),a
    sta $2589
; 6:B6A9 ld   a,(g_password_values)
    lda $3200
; 6:B6AC and  003h
    and #$03
; 6:B6AE ld   (g_item_speed_lv),a
    sta $2650
; 6:B6B1 ld   a,(0ec03h)
    lda $3203
; 6:B6B4 and  007h
    and #$07
; 6:B6B6 ld   (g_shot_power),a
    sta $265C
; 6:B6B9 ld   a,(0ec05h)
    lda $3205
; 6:B6BC add  a,a
    asl a
; 6:B6BD add  a,a
    asl a
; 6:B6BE ld   (g_powerup_currency),a
    sta $2645
; 6:B6C1 ld   a,(0ec06h)
    lda $3206
; 6:B6C4 ld   (g_keep_equip_stock),a
    sta $2670
; 6:B6C7 ld   a,(0ec07h)
    lda $3207
; 6:B6CA ld   (g_area_map_uses),a
    sta $2674
; 6:B6CD ld   a,(0ec03h)
    lda $3203
; 6:B6D0 and  010h
    and #$10
; 6:B6D2 rlca
    cmp #$80
    rol a
; 6:B6D3 ld   l,a
    sta zL0
; 6:B6D4 ld   a,(0ec08h)
    lda $3208
; 6:B6D7 or   l
    ora zL0
; 6:B6D8 ld   (g_stage_map_bits),a
    sta $2679
; 6:B6DB call count_set_bits_a
    clc
    jsr z_count_set_bits_a
; 6:B6DE ld   (g_stage_map_count),a
    sta $2678
; 6:B6E1 ld   a,(0ec03h)
    lda $3203
; 6:B6E4 and  008h
    and #$08
; 6:B6E6 jr   z,b06_L_B6ED
    beq z_b06_L_B6ED
; 6:B6E8 ld   a,001h
    lda #$01
; 6:B6EA ld   (g_warp_tickets),a
    sta $2684
z_b06_L_B6ED:
; 6:B6ED ld   a,(g_password_values)
    lda $3200
; 6:B6F0 and  004h
    and #$04
; 6:B6F2 rrca
    lsr a
    bcc m336
    ora #$80
m336:
; 6:B6F3 rrca
    lsr a
    bcc m337
    ora #$80
m337:
; 6:B6F4 ld   (g_item_door2_keys_6),a
    sta $26B8
; 6:B6F7 ld   a,(0ec01h)
    lda $3201
; 6:B6FA ld   hl,g_item_boss_door_keys
    ldx #<($268C)
    stx zL0
    ldx #>($268C)
    stx zH0
; 6:B6FD call password_unpack5
    jsr z_password_unpack5
; 6:B700 ld   a,(0ec02h)
    lda $3202
; 6:B703 ld   hl,g_item_door2_keys
    ldx #<($26A4)
    stx zL0
    ldx #>($26A4)
    stx zH0
; 6:B706 call password_unpack5
    jsr z_password_unpack5
; 6:B709 ld   a,(g_password_values)
    lda $3200
; 6:B70C and  008h
    and #$08
; 6:B70E rrca
    lsr a
    bcc m338
    ora #$80
m338:
; 6:B70F rrca
    lsr a
    bcc m339
    ora #$80
m339:
; 6:B710 rrca
    lsr a
    bcc m340
    ora #$80
m340:
; 6:B711 ld   (g_item_boss_door_keys_6),a
    sta $26A0
; 6:B714 ld   a,(0ec04h)
    lda $3204
; 6:B717 ld   hl,g_item_door3_keys
    ldx #<($26BC)
    stx zL0
    ldx #>($26BC)
    stx zH0
; 6:B71A call password_unpack5
    jsr z_password_unpack5
; 6:B71D ld   a,(0ec09h)
    lda $3209
; 6:B720 ld   hl,g_item_hearts
    ldx #<($26DC)
    stx zL0
    ldx #>($26DC)
    stx zH0
; 6:B723 call password_unpack5
    jsr z_password_unpack5
; 6:B726 ld   hl,g_score
    ldx #<($2358)
    stx zL0
    ldx #>($2358)
    stx zH0
; 6:B729 ld   bc,00002h
    ldx #<($0002)
    stx zC0
    stz zB0
; 6:B72C call mem_clear_bc_plus_1
    jsr z_mem_clear_bc_plus_1
; 6:B72F ld   a,080h
    lda #$80
; 6:B731 ld   (g_stage),a
    sta $2581
; 6:B734 ld   (g_restart_flag),a
    sta $2585
; 6:B737 call shot_power_apply
    jsr z_shot_power_apply
; 6:B73A call load_weapon_sprite_pattern
; 6:B73D call clear_timed_item_effects
    jsr z_clear_timed_item_effects
; 6:B740 ld   a,005h
    lda #$05
; 6:B742 ld   (g_next_state),a
    sta $25DA
; 6:B745 ld   a,058h
    lda #$58
; 6:B747 call sound_request_filtered
    jsr sound_request_filtered
; 6:B74A jp   screen_disable
    jmp q_screen_disable
z_count_set_bits_a:
; 6:B74D ld   bc,00800h
    stz zC0
    ldx #>($0800)
    stx zB0
z_b06_L_B750:
; 6:B750 rra
    ror a
; 6:B751 jr   nc,b06_L_B754
    bcs j341
    clc
    bra z_b06_L_B754
j341:
; 6:B753 inc  c
    inc zC0
    sec
z_b06_L_B754:
; 6:B754 djnz b06_L_B750
    dec zB0
    bne z_b06_L_B750
; 6:B756 ld   a,c
    lda zC0
; 6:B757 ret
    rts
z_password_values_to_chars:
; 6:B758 ld   a,(hl)
    lda (zHL0)
; 6:B759 cp   0ffh
    cmp #$FF
; 6:B75B ret  z
    bne r342
    rts
r342:
; 6:B75C call password_value_to_char
    jsr z_password_value_to_char
; 6:B75F call password_char_swap_enc
    jsr z_password_char_swap_enc
; 6:B762 ld   (hl),a
    sta (zHL0)
; 6:B763 inc  hl
    inc zL0
    bne m343
    inc zH0
m343:
; 6:B764 jr   password_values_to_chars
    bra z_password_values_to_chars
z_password_value_to_char:
; 6:B766 cp   00ah
    cmp #$0A
; 6:B768 ld   c,030h
    ldx #$30
    stx zC0
; 6:B76A jr   c,b06_L_B76E
    bcc z_b06_L_B76E
; 6:B76C ld   c,037h
    ldx #$37
    stx zC0
z_b06_L_B76E:
; 6:B76E add  a,c
    clc
    adc zC0
; 6:B76F ret
    rts
z_password_chars_to_values:
; 6:B770 ld   a,(hl)
    lda (zHL0)
; 6:B771 cp   0ffh
    cmp #$FF
; 6:B773 ret  z
    bne r344
    rts
r344:
; 6:B774 call password_char_swap_dec
    jsr z_password_char_swap_dec
; 6:B777 call password_char_to_value
    jsr z_password_char_to_value
; 6:B77A ld   (hl),a
    sta (zHL0)
; 6:B77B inc  hl
    inc zL0
    bne m345
    inc zH0
m345:
; 6:B77C jr   password_chars_to_values
    bra z_password_chars_to_values
z_password_char_to_value:
; 6:B77E sub  030h
    sec
    sbc #$30
; 6:B780 ret  c
    bcs r346
    rts
r346:
; 6:B781 cp   00ah
    cmp #$0A
; 6:B783 ccf
; 6:B784 ret  nc
    bcs r347
    rts
r347:
; 6:B785 sub  007h
    sec
    sbc #$07
; 6:B787 ret  c
    bcs r348
    rts
r348:
; 6:B788 cp   023h
    cmp #$23
; 6:B78A ccf
; 6:B78B ret
    rts
z_password_xor_check:
; 6:B7EE xor  a
    cla
; 6:B7EF ld   hl,g_password_input
    ldx #<($3582)
    stx zL0
    ldx #>($3582)
    stx zH0
z_b06_L_B7F2:
; 6:B7F2 ld   d,(hl)
    sax
    lda (zHL0)
    sta zD0
    sax
; 6:B7F3 inc  hl
    inc zL0
    bne m349
    inc zH0
m349:
; 6:B7F4 inc  d
    inc zD0
; 6:B7F5 ret  z
    bne r350
    rts
r350:
; 6:B7F6 dec  d
    dec zD0
; 6:B7F7 xor  d
    eor zD0
; 6:B7F8 jr   b06_L_B7F2
    bra z_b06_L_B7F2
z_password_show_correct:
; 6:B852 ld   hl,text_b06_B3EC
    ldx #<(d_text_b06_B3EC)
    stx zL0
    ldx #>(d_text_b06_B3EC)
    stx zH0
; 6:B855 call erase_text_list_scrolled
    jsr z_erase_text_list_scrolled
; 6:B858 ld   hl,text_b06_B840
    ldx #<(d_text_b06_B840)
    stx zL0
    ldx #>(d_text_b06_B840)
    stx zH0
; 6:B85B jp   draw_text_list_scrolled
    jmp z_draw_text_list_scrolled
z_password_match_keywords:
; 6:B85E xor  a
    cla
; 6:B85F ld   (g_password_keyword_matched),a
    sta $25DC
; 6:B862 ld   hl,00000h
    stz zL0
    stz zH0
; 6:B865 ld   (g_next_state),hl
    ldx zL0
    stx $25DA
    ldx zH0
    stx $25DA+1
; 6:B868 ld   b,011h
    ldx #$11
    stx zB0
z_b06_L_B86A:
; 6:B86A push bc
    ldx zB0
    phx
    ldx zC0
    phx
; 6:B86B call password_try_keyword
    jsr z_password_try_keyword
; 6:B86E pop  bc
    plx
    stx zC0
    plx
    stx zB0
; 6:B86F djnz b06_L_B86A
    dec zB0
    bne z_b06_L_B86A
; 6:B871 ld   a,(g_password_keyword_matched)
    lda $25DC
; 6:B874 or   a
; 6:B875 ret
    rts
z_password_try_keyword:
; 6:B876 ld   de,password_keyword_ptrs
    ldx #<(d_password_keyword_ptrs)
    stx zE0
    ldx #>(d_password_keyword_ptrs)
    stx zD0
; 6:B879 ld   a,b
    lda zB0
; 6:B87A dec  a
    dec a
; 6:B87B call read_word_table_de
    jsr z_read_word_table_de
; 6:B87E ld   hl,g_password_input
    ldx #<($3582)
    stx zL0
    ldx #>($3582)
    stx zH0
z_b06_L_B881:
; 6:B881 ld   a,(de)
    lda (zDE0)
; 6:B882 inc  de
    inc zE0
    bne m351
    inc zD0
m351:
; 6:B883 or   a
    ora #$00
; 6:B884 jr   nz,b06_L_B89B
    bne z_b06_L_B89B
; 6:B886 inc  hl
    inc zL0
    bne m352
    inc zH0
m352:
; 6:B887 ld   a,(hl)
    lda (zHL0)
; 6:B888 inc  a
    inc a
; 6:B889 ret  nz
    beq r353
    rts
r353:
; 6:B88A ld   hl,g_keyword_used
    ldx #<($24C0)
    stx zL0
    ldx #>($24C0)
    stx zH0
; 6:B88D ld   a,b
    lda zB0
; 6:B88E call add_hl_a
    jsr z_add_hl_a
; 6:B891 ld   a,(hl)
    lda (zHL0)
; 6:B892 or   a
; 6:B893 ret  nz
    beq r354
    rts
r354:
; 6:B894 inc  a
    inc a
; 6:B895 ld   (g_password_keyword_matched),a
    sta $25DC
; 6:B898 ld   (hl),a
    sta (zHL0)
; 6:B899 ld a,b
    lda zB0
; 6:B899 dec a
    dec a
; 6:B899 call jump_inline_table
    asl a
    tax
    jmp (t_6_B899,x)
z_b06_L_B89B:
; 6:B89B cp   (hl)
    cmp (zHL0)
; 6:B89C inc  hl
    php
    inc zL0
    bne m355
    inc zH0
m355:
    plp
; 6:B89D ret  nz
    beq r356
    rts
r356:
; 6:B89E jr   b06_L_B881
    bra z_b06_L_B881
z_item_info_screen_update:
; 6:BA4B ld   a,b
    lda zB0
; 6:BA4C dec  a
    dec a
; 6:BA4D jp   z,b06_L_BA9A
    beq z_b06_L_BA9A
; 6:BA50 dec  a
    dec a
; 6:BA51 jp   z,b06_L_BAA0
    beq z_b06_L_BAA0
; 6:BA54 jp   p,b06_L_BAA8
    bpl z_b06_L_BAA8
; 6:BA57 ld   hl,01720h
    ldx #<($1720)
    stx zL0
    ldx #>($1720)
    stx zH0
; 6:BA5A ld   de,01018h
    ldx #<($1018)
    stx zE0
; 6:BA5D ld   a,0cch
    lda #$CC
; 6:BA5F ld   bc,0d058h
    ldx #<($D058)
    stx zC0
    ldx #>($D058)
    stx zB0
; 6:BA62 call popup_window_open_at_de
    jsr z_popup_window_open_at_de
; 6:BA65 ld   a,0ffh
    lda #$FF
; 6:BA67 ld   hl,01923h
    ldx #<($1923)
    stx zL0
    ldx #>($1923)
    stx zH0
; 6:BA6A ld   bc,0ca52h
    ldx #<($CA52)
    stx zC0
    ldx #>($CA52)
    stx zB0
; 6:BA6D call fill_rect_scrolled
    jsr z_fill_rect_scrolled
; 6:BA70 ld   hl,text_b06_BA87
    ldx #<(d_text_b06_BA87)
    stx zL0
    ldx #>(d_text_b06_BA87)
    stx zH0
; 6:BA73 call draw_text_list_scrolled
    jsr z_draw_text_list_scrolled
; 6:BA76 call next_substate
    jsr z_next_substate
; 6:BA79 ld   de,06810h
; 6:BA7C ld   bc,0e068h
; 6:BA7F call sprites_disable
; 6:BA82 ld   a,034h
    lda #$34
; 6:BA84 jp   sound_request_filtered
    jmp sound_request_filtered
z_b06_L_BA9A:
; 6:BA9A call item_info_draw_owned_items
    jsr z_item_info_draw_owned_items
; 6:BA9D jp   next_substate
    jmp z_next_substate
z_b06_L_BAA0:
; 6:BAA0 ld   a,(g_input_pressed)
    lda $2306
; 6:BAA3 or   a
; 6:BAA4 ret  z
    bne r357
    rts
r357:
; 6:BAA5 jp   next_substate
    jmp z_next_substate
z_b06_L_BAA8:
; 6:BAA8 ld   hl,01720h
    ldx #<($1720)
    stx zL0
    ldx #>($1720)
    stx zH0
; 6:BAAB ld   de,01018h
    ldx #<($1018)
    stx zE0
    ldx #>($1018)
    stx zD0
; 6:BAAE ld   bc,0d058h
    ldx #<($D058)
    stx zC0
    ldx #>($D058)
    stx zB0
; 6:BAB1 call popup_window_close_from_de
    jsr z_popup_window_close_from_de
; 6:BAB4 call load_area_palettes
    jsr z_load_area_palettes
; 6:BAB7 call sprites_enable
; 6:BABA call reload_area_tile_graphics
; 6:BABD ld   b,005h
    ldx #$05
    stx zB0
; 6:BABF jp   set_state_from_b
    jmp z_set_state_from_b
z_item_info_draw_owned_items:
; 6:BAC2 ld   hl,g_item_speed_lv
    ldx #<($2650)
    stx zL0
    ldx #>($2650)
    stx zH0
; 6:BAC5 ld   de,00004h
    ldx #<($0004)
    stx zE0
    stz zD0
; 6:BAC8 ld   b,029h
    ldx #$29
    stx zB0
z_b06_L_BACA:
; 6:BACA ld   a,(hl)
    lda (zHL0)
; 6:BACB or   a
; 6:BACC push hl
    php
    ply
    ldx zH0
    phx
    ldx zL0
    phx
    phy
    plp
; 6:BACD push de
    php
    ply
    ldx zD0
    phx
    ldx zE0
    phx
    phy
    plp
; 6:BACE push bc
    php
    ply
    ldx zB0
    phx
    ldx zC0
    phx
    phy
    plp
; 6:BACF call nz,item_info_draw_one_item
    beq r358
    jsr z_item_info_draw_one_item
r358:
; 6:BAD2 pop  bc
    plx
    stx zC0
    plx
    stx zB0
; 6:BAD3 pop  de
    plx
    stx zE0
    plx
    stx zD0
; 6:BAD4 pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 6:BAD5 add  hl,de
    clc
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
; 6:BAD6 djnz b06_L_BACA
    dec zB0
    bne z_b06_L_BACA
; 6:BAD8 ret
    rts
z_item_info_draw_one_item:
; 6:BAD9 ld   (g_item_count_tmp),a
    sta $3F80
; 6:BADC ld   a,02ah
    lda #$2A
; 6:BADE sub  b
    sec
    sbc zB0
; 6:BADF ld   (0e801h),a
    sta $3F01
; 6:BAE2 ld   de,tbl_item_info_pos
    ldx #<(d_tbl_item_info_pos)
    stx zE0
    ldx #>(d_tbl_item_info_pos)
    stx zD0
; 6:BAE5 dec  a
    dec a
; 6:BAE6 call read_word_table_de
    jsr z_read_word_table_de
; 6:BAE9 ld   a,d
    lda zD0
; 6:BAEA or   a
; 6:BAEB ret  z
    bne r359
    rts
r359:
; 6:BAEC res  0,d
    rmb0 zD0
; 6:BAEE rrca
    lsr a
; 6:BAEF jr   c,b06_L_BB03
    bcs z_b06_L_BB03
; 6:BAF1 push de
    ldx zD0
    phx
    ldx zE0
    phx
; 6:BAF2 ld   hl,g_item_count_tmp
    ldx #<($3F80)
    stx zL0
    ldx #>($3F80)
    stx zH0
; 6:BAF5 ld   b,001h
    ldx #$01
    stx zB0
; 6:BAF7 ld   a,d
    lda zD0
; 6:BAF8 add  a,010h
    clc
    adc #$10
; 6:BAFA ld   d,a
    sta zD0
; 6:BAFB ld   a,e
    lda zE0
; 6:BAFC add  a,004h
    clc
    adc #$04
; 6:BAFE ld   e,a
    sta zE0
; 6:BAFF call draw_bcd_digits
    jsr z_draw_bcd_digits
; 6:BB02 pop  de
    plx
    stx zE0
    plx
    stx zD0
z_b06_L_BB03:
; 6:BB03 ld   hl,g_scratch
    ldx #<($3F00)
    stx zL0
    ldx #>($3F00)
    stx zH0
; 6:BB06 ld   a,e
    lda zE0
; 6:BB07 ld   (0e802h),a
    sta $3F02
; 6:BB0A ld   a,d
    lda zD0
; 6:BB0B ld   (0e803h),a
    sta $3F03
; 6:BB0E jp   item_state2_show_icon
    bra z_item_state2_show_icon
z_item_state2_show_icon:
; 1:7B5E ld   (hl),003h
    lda #$03
    sta (zHL0)
; 1:7B60 inc  l
    inc zL0
; 1:7B61 ld   a,(hl)
    lda (zHL0)
; 1:7B62 cp   010h
    cmp #$10
; 1:7B64 jr   nc,L_7B7D
    bcs z_L_7B7D
    jmp z_item_draw_icon
z_L_7B7D:
; 1:7B7D push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 1:7B7E push af
    pha
    php
; 1:7B7F cp   024h
    cmp #$24
; 1:7B81 ld   a,00ch
    lda #$0C
; 1:7B83 jr   nc,L_7B87
    bcs z_L_7B87
; 1:7B85 ld   a,006h
    lda #$06
z_L_7B87:
; 1:7B87 call item_draw_icon
    jsr z_item_draw_icon
; 1:7B8A pop  af
    ply
    pla
; 1:7B8B pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 1:7B8C sub  010h
    sec
    sbc #$10
; 1:7B8E ld   de,tbl_item_icon
    ldx #<(d_tbl_item_icon)
    stx zE0
    ldx #>(d_tbl_item_icon)
    stx zD0
; 1:7B91 call add_de_a
    jsr z_add_de_a
; 1:7B94 ld   a,(de)
    lda (zDE0)
; 1:7B95 jr   L_7B68
    jmp z_L_7B68
z_message_screen_update:
; 6:BB69 ld   a,b
    lda zB0
; 6:BB6A dec  a
    dec a
; 6:BB6B jp   z,b06_L_BBBF
    bne *+5
    jmp z_b06_L_BBBF
; 6:BB6E jp   p,b06_L_BD0C
    bmi *+5
    jmp z_b06_L_BD0C
; 6:BB71 call load_message_window_tiles
    jsr z_load_message_window_tiles
; 6:BB74 ld   hl,01720h
    ldx #<($1720)
    stx zL0
    ldx #>($1720)
    stx zH0
; 6:BB77 ld   de,01018h
    ldx #<($1018)
    stx zE0
; 6:BB7A ld   a,0cch
    lda #$CC
; 6:BB7C ld   bc,0d060h
    ldx #<($D060)
    stx zC0
    ldx #>($D060)
    stx zB0
; 6:BB7F call popup_window_open_at_de
    jsr z_popup_window_open_at_de
; 6:BB82 ld   a,0ffh
    lda #$FF
; 6:BB84 ld   hl,01923h
    ldx #<($1923)
    stx zL0
    ldx #>($1923)
    stx zH0
; 6:BB87 ld   bc,0ca5ah
    ldx #<($CA5A)
    stx zC0
    ldx #>($CA5A)
    stx zB0
; 6:BB8A call fill_rect_scrolled
    jsr z_fill_rect_scrolled
; 6:BB8D call message_box_init
    jsr z_message_box_init
; 6:BB90 call next_substate
    jsr z_next_substate
; 6:BB93 call sprites_disable
; 6:BB96 ld   hl,g_probes
    ldx #<($3000)
    stx zL0
    ldx #>($3000)
    stx zH0
; 6:BB99 ld   bc,003ffh
    ldx #<($03FF)
    stx zC0
    ldx #>($03FF)
    stx zB0
; 6:BB9C call mem_clear_bc_plus_1
    jsr z_mem_clear_bc_plus_1
; 6:BB9F ld   hl,tilemap_message_window
    ldx #<(d_tilemap_message_window)
    stx zL0
    ldx #>(d_tilemap_message_window)
    stx zH0
; 6:BBA2 ld   de,04728h
    ldx #<($4728)
    stx zE0
    ldx #>($4728)
    stx zD0
; 6:BBA5 ld   bc,01006h
    ldx #<($1006)
    stx zC0
    ldx #>($1006)
    stx zB0
; 6:BBA8 call copy_tile_rect_to_buffer_ea00
    jsr z_copy_tile_rect_to_buffer_ea00
; 6:BBAB ld   de,00808h
    ldx #<($0808)
    stx zE0
    ldx #>($0808)
    stx zD0
; 6:BBAE ld   bc,01006h
    ldx #<($1006)
    stx zC0
    ldx #>($1006)
    stx zB0
; 6:BBB1 ld   hl,palette_b05_9E18
    ldx #<(d_palette_b05_9E18)
    stx zL0
    ldx #>(d_palette_b05_9E18)
    stx zH0
; 6:BBB4 call palette_load_list_banked4
    jsr z_palette_load_list_banked4
; 6:BBB7 call draw_buffer_ea00_screen
    jsr z_draw_buffer_ea00_screen
; 6:BBBA ld   a,034h
    lda #$34
; 6:BBBC jp   sound_request
    jmp sound_request
z_b06_L_BBBF:
; 6:BBBF ld   a,078h
    lda #$78
; 6:BBC1 ld   (g_state_timer),a
    sta $2304
; 6:BBC4 ld   a,(g_message_no)
    lda $25BD
; 6:BBC7 ld   hl,tbl_message_ptr
    ldx #<(d_tbl_message_ptr)
    stx zL0
    ldx #>(d_tbl_message_ptr)
    stx zH0
; 6:BBCA call read_word_table_hl
    jsr z_read_word_table_hl
; 6:BBCD call text_expand_to_e800
    jsr z_text_expand_to_e800
; 6:BBD0 jr   b06_L_BC13
    bra z_b06_L_BC13
z_b06_L_BC13:
; 6:BC13 call message_box_set_window
    jsr z_message_box_set_window
; 6:BC16 ld   bc,00000h
    stz zC0
    stz zB0
; 6:BC19 ld   a,(g_msg_win_left)
    lda $25B6
; 6:BC1C dec  a
    dec a
; 6:BC1D ld   d,a
    sta zD0
; 6:BC1E ld   a,(g_msg_win_top)
    lda $25B8
; 6:BC21 ld   e,a
    sta zE0
; 6:BC22 ld   hl,g_scratch
    ldx #<($3F00)
    stx zL0
    ldx #>($3F00)
    stx zH0
z_b06_L_BC25:
; 6:BC25 push bc
    ldx zB0
    phx
    ldx zC0
    phx
; 6:BC26 call message_next_char
    jsr z_message_next_char
; 6:BC29 pop  bc
    plx
    stx zC0
    plx
    stx zB0
; 6:BC2A jp c,next_substate
    bcc *+5
    jmp z_next_substate
; 6:BC2D inc  bc
    inc zC0
    bne m361
    inc zB0
m361:
; 6:BC2E or   a
; 6:BC2F push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 6:BC30 ld   hl,(g_msg_char_count)
    ldx $25BB
    stx zL0
    ldx $25BB+1
    stx zH0
; 6:BC33 sbc  hl,bc
    sec
    sax
    lda zL0
    sbc zC0
    sta zL0
    lda zH0
    sbc zB0
    ora zL0
    sax
; 6:BC35 pop  hl
    php
    ply
    plx
    stx zL0
    plx
    stx zH0
    phy
    plp
; 6:BC36 jr   nz,b06_L_BC25
    bne z_b06_L_BC25
; 6:BC38 inc  bc
    inc zC0
    bne m362
    inc zB0
m362:
; 6:BC39 ld   (g_msg_char_count),bc
    ldx zC0
    stx $25BB
    ldx zB0
    stx $25BB+1
; 6:BC3D cp   07eh
    cmp #$7E
; 6:BC3F jr   z,b06_L_BC86
    beq z_b06_L_BC86
; 6:BC41 ld   a,(g_msg_win_top)
    lda $25B8
; 6:BC44 sub  e
    sec
    sbc zE0
; 6:BC45 neg
    eor #$FF
    inc a
; 6:BC47 add  a,a
    asl a
; 6:BC48 add  a,a
    asl a
; 6:BC49 ld   c,a
    sta zC0
; 6:BC4A add  a,a
    asl a
; 6:BC4B add  a,c
    clc
    adc zC0
; 6:BC4C ld   e,a
    sta zE0
; 6:BC4D ld   a,(g_msg_win_top)
    lda $25B8
; 6:BC50 add  a,a
    asl a
; 6:BC51 add  a,a
    asl a
; 6:BC52 add  a,a
    asl a
; 6:BC53 add  a,e
    clc
    adc zE0
; 6:BC54 ld   e,a
    sta zE0
; 6:BC55 ld   a,d
    lda zD0
; 6:BC56 add  a,a
    asl a
; 6:BC57 add  a,a
    asl a
; 6:BC58 add  a,a
    asl a
; 6:BC59 ld   d,a
    sta zD0
; 6:BC5A dec  hl
    ldx zL0
    bne m363
    dec zH0
m363:
    dec zL0
; 6:BC5B ld   a,(hl)
    lda (zHL0)
; 6:BC5C cp   080h
    cmp #$80
; 6:BC5E jr   nc,b06_L_BC65
    bcs z_b06_L_BC65
; 6:BC60 add  a,030h
    clc
    adc #$30
; 6:BC62 jp   draw_char_scrolled
    jmp z_draw_char_scrolled
z_b06_L_BC65:
; 6:BC65 sub  080h
    sec
    sbc #$80
; 6:BC67 push de
    ldx zD0
    phx
    ldx zE0
    phx
; 6:BC68 call tile16_index_to_sheet_xy
    jsr z_tile16_index_to_sheet_xy
; 6:BC6B ex   de,hl
    ldx zE0
    stx zL0
    ldx zD0
    stx zH0
; 6:BC6C pop  de
    plx
    stx zE0
    plx
    stx zD0
; 6:BC6D ld   a,d
    lda zD0
; 6:BC6E sub  008h
    sec
    sbc #$08
; 6:BC70 ld   d,a
    sta zD0
; 6:BC71 ld   a,e
    lda zE0
; 6:BC72 sub  004h
    sec
    sbc #$04
; 6:BC74 ld   e,a
    sta zE0
; 6:BC75 ld   a,048h
    lda #$48
; 6:BC77 ld   bc,01010h
    ldx #<($1010)
    stx zC0
    ldx #>($1010)
    stx zB0
; 6:BC7A jp   vdp_copy_logical_scrolled
    jmp q_vdp_copy_logical_scrolled
z_b06_L_BC86:
; 6:BC86 ld   a,(g_msg_win_left)
    lda $25B6
; 6:BC89 add  a,a
    asl a
; 6:BC8A add  a,a
    asl a
; 6:BC8B add  a,a
    asl a
; 6:BC8C ld   h,a
    sta zH0
; 6:BC8D ld   a,(g_msg_win_top)
    lda $25B8
; 6:BC90 add  a,a
    asl a
; 6:BC91 add  a,a
    asl a
; 6:BC92 add  a,a
    asl a
; 6:BC93 ld   l,a
    sta zL0
; 6:BC94 ld   a,(g_msg_win_width)
    lda $25B7
; 6:BC97 add  a,a
    asl a
; 6:BC98 add  a,a
    asl a
; 6:BC99 add  a,a
    asl a
; 6:BC9A ld   b,a
    sta zB0
; 6:BC9B ld   a,(g_msg_win_height)
    lda $25B9
; 6:BC9E add  a,a
    asl a
; 6:BC9F add  a,a
    asl a
; 6:BCA0 add  a,a
    asl a
; 6:BCA1 ld   c,a
    sta zC0
; 6:BCA2 ld   d,000h
    stz zD0
; 6:BCA4 jp   vdp_fill_rect
    jmp q_vdp_fill_rect
z_b06_L_BD0C:
; 6:BD0C ld   a,(g_state_timer)
    lda $2304
; 6:BD0F or   a
; 6:BD10 jr   nz,b06_L_BD19
    bne z_b06_L_BD19
; 6:BD12 ld   a,(g_flags)
    lda $2302
; 6:BD15 and  001h
    and #$01
; 6:BD17 jr   nz,b06_L_BD1E
    bne z_b06_L_BD1E
z_b06_L_BD19:
; 6:BD19 ld   a,(g_input_pressed)
    lda $2306
; 6:BD1C or   a
; 6:BD1D ret  z
    bne r364
    rts
r364:
z_b06_L_BD1E:
; 6:BD1E ld   hl,01720h
    ldx #<($1720)
    stx zL0
    ldx #>($1720)
    stx zH0
; 6:BD21 ld   de,01018h
    ldx #<($1018)
    stx zE0
    ldx #>($1018)
    stx zD0
; 6:BD24 ld   bc,0d060h
    ldx #<($D060)
    stx zC0
    ldx #>($D060)
    stx zB0
; 6:BD27 call popup_window_close_from_de
    jsr z_popup_window_close_from_de
; 6:BD2A call load_area_palettes
    jsr z_load_area_palettes
; 6:BD2D call sprites_enable
; 6:BD30 call reload_font_and_area_tiles
; 6:BD33 xor  a
    cla
; 6:BD34 ld   (g_message_no),a
    sta $25BD
; 6:BD37 ld   hl,00005h
    ldx #<($0005)
    stx zL0
    stz zH0
; 6:BD3A ld   (g_state),hl
    ldx zL0
    stx $2300
    ldx zH0
    stx $2300+1
; 6:BD3D ret
    rts
z_text_expand_to_e800:
; 6:BBD2 ld   de,g_scratch
    ldx #<($3F00)
    stx zE0
    ldx #>($3F00)
    stx zD0
; 6:BBD5 call text_expand_tokens
    jsr z_text_expand_tokens
; 6:BBD8 ld   a,0ffh
    lda #$FF
; 6:BBDA ld   (de),a
    sta (zDE0)
; 6:BBDB ret
    rts
z_text_expand_tokens:
; 6:BBDC ld   a,(hl)
    lda (zHL0)
; 6:BBDD cp   0ffh
    cmp #$FF
; 6:BBDF ret  z
    bne r365
    rts
r365:
; 6:BBE0 inc  hl
    inc zL0
    bne m366
    inc zH0
m366:
; 6:BBE1 cp   0c0h
    cmp #$C0
; 6:BBE3 call nc,text_expand_dictionary_word
    bcc r367
    jsr z_text_expand_dictionary_word
    bra r368
r367:
    sec
r368:
; 6:BBE6 jr   nc,text_expand_tokens
    bcc z_text_expand_tokens
; 6:BBE8 ld   (de),a
    sta (zDE0)
; 6:BBE9 inc  de
    inc zE0
    bne m369
    inc zD0
m369:
; 6:BBEA jr   text_expand_tokens
    bra z_text_expand_tokens
z_text_expand_dictionary_word:
; 6:BBEC push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 6:BBED push de
    ldx zD0
    phx
    ldx zE0
    phx
; 6:BBEE sub  0c0h
    sec
    sbc #$C0
; 6:BBF0 ld   hl,tbl_dictionary_ptr
    ldx #<(d_tbl_dictionary_ptr)
    stx zL0
    ldx #>(d_tbl_dictionary_ptr)
    stx zH0
; 6:BBF3 call read_word_table_hl
    jsr z_read_word_table_hl
; 6:BBF6 pop  de
    plx
    stx zE0
    plx
    stx zD0
; 6:BBF7 call text_expand_tokens
    jsr z_text_expand_tokens
; 6:BBFA pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 6:BBFB or   a
; 6:BBFC ret
    clc
    rts
z_message_box_init:
; 6:BBFD ld   bc,00001h
    ldx #<($0001)
    stx zC0
    stz zB0
; 6:BC00 ld   (g_msg_char_count),bc
    ldx zC0
    stx $25BB
    ldx zB0
    stx $25BB+1
z_message_box_set_window:
; 6:BC04 ld   bc,01605h
    ldx #<($1605)
    stx zC0
    ldx #>($1605)
    stx zB0
; 6:BC07 ld   (g_msg_win_left),bc
    ldx zC0
    stx $25B6
    ldx zB0
    stx $25B6+1
; 6:BC0B ld   bc,0040bh
    ldx #<($040B)
    stx zC0
    ldx #>($040B)
    stx zB0
; 6:BC0E ld   (g_msg_win_top),bc
    ldx zC0
    stx $25B8
    ldx zB0
    stx $25B8+1
; 6:BC12 ret
    rts
z_message_next_char:
; 6:BCA7 ld   a,(hl)
    lda (zHL0)
; 6:BCA8 inc  hl
    inc zL0
    bne m370
    inc zH0
m370:
; 6:BCA9 cp   07eh
    cmp #$7E
; 6:BCAB jr   z,b06_L_BCDF
    bne j371
    bcs n372a
    sec
    bra n372b
n372a: clc
n372b:
    bra z_b06_L_BCDF
j371:
; 6:BCAD cp   07fh
    cmp #$7F
; 6:BCAF jr   z,b06_L_BCD4
    beq z_b06_L_BCD4
; 6:BCB1 cp   0ffh
    cmp #$FF
; 6:BCB3 jr   z,b06_L_BCD1
    beq z_b06_L_BCD1
; 6:BCB5 cp   080h
    cmp #$80
; 6:BCB7 jr   nc,b06_L_BCC5
    bcs z_b06_L_BCC5
; 6:BCB9 cp   020h
    cmp #$20
; 6:BCBB jr   nz,message_advance_cursor_check_full
    bne z_message_advance_cursor_check_full
; 6:BCBD ld   a,(g_msg_win_left)
    lda $25B6
; 6:BCC0 cp   d
    cmp zD0
; 6:BCC1 jr   nz,message_advance_cursor_check_full
    bne z_message_advance_cursor_check_full
; 6:BCC3 jr   message_next_char
    bra z_message_next_char
z_b06_L_BCC5:
; 6:BCC5 call message_advance_cursor_check_full
    jsr z_message_advance_cursor_check_full
z_message_advance_cursor_check_full:
; 6:BCC8 push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 6:BCC9 call message_cursor_advance
    jsr z_message_cursor_advance
; 6:BCCC pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 6:BCCD ret  nc
    bcs r373
    clc
    rts
r373:
; 6:BCCE ld   a,001h
    lda #$01
; 6:BCD0 ret
    sec
    rts
z_b06_L_BCD1:
; 6:BCD1 xor  a
    cla
; 6:BCD2 scf
; 6:BCD3 ret
    sec
    rts
z_b06_L_BCD4:
; 6:BCD4 push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 6:BCD5 ld   hl,g_msg_win_left
    ldx #<($25B6)
    stx zL0
    ldx #>($25B6)
    stx zH0
; 6:BCD8 ld   a,(hl)
    lda (zHL0)
; 6:BCD9 inc  hl
    inc zL0
    bne m374
    inc zH0
m374:
; 6:BCDA add  a,(hl)
    clc
    adc (zHL0)
; 6:BCDB ld   d,a
    sta zD0
; 6:BCDC pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 6:BCDD jr   message_next_char
    bra z_message_next_char
z_b06_L_BCDF:
; 6:BCDF call message_box_set_window
    jsr z_message_box_set_window
; 6:BCE2 ld   bc,00000h
; 6:BCE5 ld   a,(g_msg_win_left)
    lda $25B6
; 6:BCE8 dec  a
    dec a
; 6:BCE9 ld   d,a
    sta zD0
; 6:BCEA ld   a,(g_msg_win_top)
    lda $25B8
; 6:BCED ld   e,a
    sta zE0
; 6:BCEE ret
    rts
z_message_cursor_advance:
; 6:BCEF inc  d
    inc zD0
; 6:BCF0 ld   a,d
    lda zD0
; 6:BCF1 ld   hl,g_msg_win_left
    ldx #<($25B6)
    stx zL0
    ldx #>($25B6)
    stx zH0
; 6:BCF4 sub  (hl)
    sec
    sbc (zHL0)
; 6:BCF5 inc  hl
    inc zL0
    bne m375
    inc zH0
m375:
; 6:BCF6 cp   (hl)
    cmp (zHL0)
; 6:BCF7 ccf
; 6:BCF8 ret  nc
    bcs r376
    clc
    rts
r376:
; 6:BCF9 ld   a,(g_msg_win_left)
    lda $25B6
; 6:BCFC ld   d,a
    sta zD0
; 6:BCFD inc  e
    inc zE0
; 6:BCFE ld   a,e
    lda zE0
; 6:BCFF inc  hl
    inc zL0
    bne m377
    inc zH0
m377:
; 6:BD00 sub  (hl)
    sec
    sbc (zHL0)
; 6:BD01 inc  hl
    inc zL0
    bne m378
    inc zH0
m378:
; 6:BD02 cp   (hl)
    cmp (zHL0)
; 6:BD03 ccf
; 6:BD04 ret  nc
    bcs r379
    clc
    rts
r379:
; 6:BD05 dec  hl
    ldx zL0
    bne m380
    dec zH0
m380:
    dec zL0
; 6:BD06 ld   e,(hl)
    sax
    lda (zHL0)
    sta zE0
    sax
; 6:BD07 dec  hl
    ldx zL0
    bne m381
    dec zH0
m381:
    dec zL0
; 6:BD08 dec  hl
    ldx zL0
    bne m382
    dec zH0
m382:
    dec zL0
; 6:BD09 ld   d,(hl)
    sax
    lda (zHL0)
    sta zD0
    sax
; 6:BD0A scf
; 6:BD0B ret
    sec
    rts
z_powerup_menu_update:
; 9:BD38 ld   a,(g_play_block_flag)
    lda $2385
; 9:BD3B or   a
; 9:BD3C ld   a,005h
    php
    lda #$05
    plp
; 9:BD3E jp   nz,set_state
    beq *+5
    jmp z_set_state
; 9:BD41 ld   a,b
    lda zB0
; 9:BD42 dec  a
    dec a
; 9:BD43 jp   z,b09_L_BE98
    bne *+5
    jmp z_b09_L_BE98
; 9:BD46 jp   p,b09_L_BF3B
    bmi *+5
    jmp z_b09_L_BF3B
; 9:BD49 ld   a,02fh
    lda #$2F
; 9:BD4B call sound_request
    jsr sound_request
; 9:BD4E call powerup_fill_cursor_source_rect
    jsr z_powerup_fill_cursor_source_rect
; 9:BD51 ld   hl,01720h
    ldx #<($1720)
    stx zL0
    ldx #>($1720)
    stx zH0
; 9:BD54 ld   a,0cch
    lda #$CC
; 9:BD56 ld   bc,0d040h
    ldx #<($D040)
    stx zC0
    ldx #>($D040)
    stx zB0
; 9:BD59 call popup_window_open
    jsr z_popup_window_open
; 9:BD5C call sprites_disable
; 9:BD5F ld   a,0ffh
    lda #$FF
; 9:BD61 ld   hl,01923h
    ldx #<($1923)
    stx zL0
    ldx #>($1923)
    stx zH0
; 9:BD64 ld   bc,0ca3ah
    ldx #<($CA3A)
    stx zC0
    ldx #>($CA3A)
    stx zB0
; 9:BD67 call fill_rect_scrolled
    jsr z_fill_rect_scrolled
; 9:BD6A ld   hl,text_b09_BD9D
    ldx #<(d_text_b09_BD9D)
    stx zL0
    ldx #>(d_text_b09_BD9D)
    stx zH0
; 9:BD6D call draw_text_list_scrolled
    jsr z_draw_text_list_scrolled
; 9:BD70 call powerup_draw_menu
    jsr z_powerup_draw_menu
; 9:BD73 call powerup_print_currency
    jsr z_powerup_print_currency
; 9:BD76 ld   hl,0d0c0h
    ldx #<($D0C0)
    stx zL0
    ldx #>($D0C0)
    stx zH0
; 9:BD79 ld   de,0a828h
    ldx #<($A828)
    stx zE0
    ldx #>($A828)
    stx zD0
; 9:BD7C ld   a,048h
    lda #$48
; 9:BD7E ld   bc,01010h
    ldx #<($1010)
    stx zC0
    ldx #>($1010)
    stx zB0
; 9:BD81 call vdp_copy_logical_scrolled
    jsr q_vdp_copy_logical_scrolled
; 9:BD84 ld   de,0b82ch
    ldx #<($B82C)
    stx zE0
    ldx #>($B82C)
    stx zD0
; 9:BD87 ld   hl,text_b09_BDA8
    ldx #<(d_text_b09_BDA8)
    stx zL0
    ldx #>(d_text_b09_BDA8)
    stx zH0
; 9:BD8A ld   c,000h
    stz zC0
; 9:BD8C call draw_text_run_scrolled
    jsr z_draw_text_run_scrolled
; 9:BD8F ld   de,0b82ch
    ldx #<($B82C)
    stx zE0
    ldx #>($B82C)
    stx zD0
; 9:BD92 ld   hl,text_b09_BDA8
    ldx #<(d_text_b09_BDA8)
    stx zL0
    ldx #>(d_text_b09_BDA8)
    stx zH0
; 9:BD95 ld   c,0ffh
    ldx #$FF
    stx zC0
; 9:BD97 call draw_text_run_scrolled
    jsr z_draw_text_run_scrolled
; 9:BD9A jp   next_substate
    jmp z_next_substate
z_b09_L_BE98:
; 9:BE98 ld   a,001h
    lda #$01
; 9:BE9A ld   (g_state_timer),a
    sta $2304
; 9:BE9D ld   a,(g_input_pressed)
    lda $2306
; 9:BEA0 ld   c,a
    sta zC0
; 9:BEA1 and  008h
    and #$08
; 9:BEA3 jr   nz,b09_L_BF24
    beq *+5
    jmp z_b09_L_BF24
; 9:BEA5 ld   a,c
    lda zC0
; 9:BEA6 and  004h
    and #$04
; 9:BEA8 jr   nz,b09_L_BF1B
    beq *+5
    jmp z_b09_L_BF1B
; 9:BEAA ld   a,c
    lda zC0
; 9:BEAB and  010h
    and #$10
; 9:BEAD jr   nz,b09_L_BEB8
    bne z_b09_L_BEB8
; 9:BEAF ld   a,(g_fkey123_pressed)
    lda $2308
; 9:BEB2 rra
    lsr a
; 9:BEB3 rra
    ror a
; 9:BEB4 ret  nc
    bcs r383
    rts
r383:
; 9:BEB5 jp   next_substate
    jmp z_next_substate
z_b09_L_BEB8:
; 9:BEB8 ld   a,(g_powerup_cursor)
    lda $25D2
; 9:BEBB ld   hl,g_weapon
    ldx #<($2640)
    stx zL0
    ldx #>($2640)
    stx zH0
; 9:BEBE cp   (hl)
    cmp (zHL0)
; 9:BEBF jp   z,next_substate
    bne *+5
    jmp z_next_substate
; 9:BEC2 ld   hl,tbl_powerup_price
    ldx #<(d_tbl_powerup_price)
    stx zL0
    ldx #>(d_tbl_powerup_price)
    stx zH0
; 9:BEC5 call add_hl_a
    jsr z_add_hl_a
; 9:BEC8 ld   a,(g_powerup_currency)
    lda $2645
; 9:BECB sub  (hl)
    sec
    sbc (zHL0)
; 9:BECC jr   c,b09_L_BF13
    bcc z_b09_L_BF13
; 9:BECE ld   (g_powerup_currency),a
    sta $2645
; 9:BED1 ld   a,(g_powerup_cursor)
    lda $25D2
; 9:BED4 cp   007h
    cmp #$07
; 9:BED6 jr   nz,b09_L_BEEA
    bne z_b09_L_BEEA
; 9:BED8 ld   a,(g_rest_bcd)
    lda $2360
; 9:BEDB add  a,001h
    sed
    clc
    adc #$01
    cld
; 9:BEDD daa
; 9:BEDE jr   z,b09_L_BEF2
    beq z_b09_L_BEF2
; 9:BEE0 ld   (g_rest_bcd),a
    sta $2360
; 9:BEE3 ld   a,036h
    lda #$36
; 9:BEE5 call sound_request
    jsr sound_request
; 9:BEE8 jr   b09_L_BEF2
    bra z_b09_L_BEF2
z_b09_L_BEEA:
; 9:BEEA ld   (g_weapon),a
    sta $2640
; 9:BEED ld   a,033h
    lda #$33
; 9:BEEF call sound_request
    jsr sound_request
z_b09_L_BEF2:
; 9:BEF2 ld   a,01eh
    lda #$1E
; 9:BEF4 ld   (g_state_timer),a
    sta $2304
; 9:BEF7 call powerup_print_currency
    jsr z_powerup_print_currency
; 9:BEFA ld   de,0b82ch
    ldx #<($B82C)
    stx zE0
    ldx #>($B82C)
    stx zD0
; 9:BEFD ld   hl,text_b09_BDA8
    ldx #<(d_text_b09_BDA8)
    stx zL0
    ldx #>(d_text_b09_BDA8)
    stx zH0
; 9:BF00 ld   c,000h
    stz zC0
; 9:BF02 call draw_text_run_scrolled
    jsr z_draw_text_run_scrolled
; 9:BF05 ld   de,0b82ch
    ldx #<($B82C)
    stx zE0
    ldx #>($B82C)
    stx zD0
; 9:BF08 ld   hl,text_b09_BDA8
    ldx #<(d_text_b09_BDA8)
    stx zL0
    ldx #>(d_text_b09_BDA8)
    stx zH0
; 9:BF0B ld   c,0ffh
    ldx #$FF
    stx zC0
; 9:BF0D call draw_text_run_scrolled
    jsr z_draw_text_run_scrolled
; 9:BF10 jp   next_substate
    jmp z_next_substate
z_b09_L_BF13:
; 9:BF13 ld   a,004h
    lda #$04
; 9:BF15 call sound_request
    jsr sound_request
; 9:BF18 jp   next_substate
    jmp z_next_substate
z_b09_L_BF1B:
; 9:BF1B ld   a,(g_powerup_cursor)
    lda $25D2
; 9:BF1E cp   002h
    cmp #$02
; 9:BF20 ret  c
    bcs r384
    rts
r384:
; 9:BF21 dec  a
    dec a
; 9:BF22 jr   b09_L_BF2B
    bra z_b09_L_BF2B
z_b09_L_BF24:
; 9:BF24 ld   a,(g_powerup_cursor)
    lda $25D2
; 9:BF27 cp   007h
    cmp #$07
; 9:BF29 ret  nc
    bcc r385
    rts
r385:
; 9:BF2A inc  a
    inc a
z_b09_L_BF2B:
; 9:BF2B push af
    pha
    php
; 9:BF2C call powerup_toggle_cursor
    jsr z_powerup_toggle_cursor
; 9:BF2F pop  af
    ply
    pla
; 9:BF30 ld   (g_powerup_cursor),a
    sta $25D2
; 9:BF33 call powerup_toggle_cursor
    jsr z_powerup_toggle_cursor
; 9:BF36 ld   a,002h
    php
    lda #$02
    plp
; 9:BF38 jp   nz,sound_request
    beq r386
    jmp sound_request
r386:
z_b09_L_BF3B:
; 9:BF3B ld   a,(g_frame_counter)
    lda $2303
; 9:BF3E and  001h
    and #$01
; 9:BF40 call z,powerup_toggle_cursor
    bne r387
    jsr z_powerup_toggle_cursor
r387:
; 9:BF43 ld   hl,g_state_timer
    ldx #<($2304)
    stx zL0
    ldx #>($2304)
    stx zH0
; 9:BF46 dec  (hl)
    lda (zHL0)
    dec a
    sta (zHL0)
; 9:BF47 ret  nz
    beq r388
    rts
r388:
; 9:BF48 ld   hl,01720h
    ldx #<($1720)
    stx zL0
    ldx #>($1720)
    stx zH0
; 9:BF4B ld   bc,0d040h
; 9:BF4E call popup_window_close
    jsr z_popup_window_close
; 9:BF51 call sprites_enable
; 9:BF54 call reload_area_tile_graphics
; 9:BF57 ld   b,005h
    ldx #$05
    stx zB0
; 9:BF59 call set_state_from_b
    jsr z_set_state_from_b
; 9:BF5C jp   load_weapon_sprite_pattern
    rts
z_powerup_fill_cursor_source_rect:
; 9:BDAA ld   hl,g_map_ring
    ldx #<($3000)
    stx zL0
    ldx #>($3000)
    stx zH0
; 9:BDAD ld   bc,01414h
    ldx #<($1414)
    stx zC0
    ldx #>($1414)
    stx zB0
; 9:BDB0 ld   d,001h
    ldx #$01
    stx zD0
; 9:BDB2 ld   a,077h
    lda #$77
; 9:BDB4 call vdp_fill_rect_wrap_dy
    jsr q_vdp_fill_rect_wrap_dy
; 9:BDB7 ret
    rts
z_powerup_print_currency:
; 9:BDB8 ld   de,02cb8h
    ldx #<($2CB8)
    stx zE0
    ldx #>($2CB8)
    stx zD0
; 9:BDBB ld   (g_scratch),de
    ldx zE0
    stx $3F00
    ldx zD0
    stx $3F00+1
; 9:BDBF ld   (0e802h),de
    ldx zE0
    stx $3F02
    ldx zD0
    stx $3F02+1
; 9:BDC3 ld   (0e804h),de
    ldx zE0
    stx $3F04
    ldx zD0
    stx $3F04+1
; 9:BDC7 ld   a,0ffh
    lda #$FF
; 9:BDC9 ld   (0e806h),a
    sta $3F06
; 9:BDCC ld   hl,g_scratch
    ldx #<($3F00)
    stx zL0
    ldx #>($3F00)
    stx zH0
; 9:BDCF call erase_text_list_scrolled
    jsr z_erase_text_list_scrolled
; 9:BDD2 ld   a,(g_powerup_currency)
    lda $2645
; 9:BDD5 ld   l,a
    sta zL0
; 9:BDD6 ld   h,000h
    stz zH0
; 9:BDD8 ld   de,0b82ch
    ldx #<($B82C)
    stx zE0
    ldx #>($B82C)
    stx zD0
; 9:BDDB push de
    ldx zD0
    phx
    ldx zE0
    phx
; 9:BDDC call bin16_to_bcd
    jsr z_bin16_to_bcd
; 9:BDDF ld   (0e802h),de
    ldx zE0
    stx $3F02
    ldx zD0
    stx $3F02+1
; 9:BDE3 ld   hl,0e803h
    ldx #<($3F03)
    stx zL0
    ldx #>($3F03)
    stx zH0
; 9:BDE6 pop  de
    plx
    stx zE0
    plx
    stx zD0
; 9:BDE7 ld   b,002h
    ldx #$02
    stx zB0
; 9:BDE9 jp   draw_bcd_digits
    jmp z_draw_bcd_digits
z_powerup_draw_menu:
; 9:BDFD ld   a,(g_weapon)
    lda $2640
; 9:BE00 or   a
; 9:BE01 jr   nz,b09_L_BE04
    bne z_b09_L_BE04
; 9:BE03 inc  a
    inc a
z_b09_L_BE04:
; 9:BE04 ld   (g_powerup_cursor),a
    sta $25D2
; 9:BE07 ld   b,006h
    ldx #$06
    stx zB0
; 9:BE09 call powerup_draw_item_list
    jsr z_powerup_draw_item_list
; 9:BE0C jp   powerup_toggle_cursor
    bra z_powerup_toggle_cursor
z_powerup_toggle_cursor:
; 9:BE0F nop
; 9:BE12 ld   a,(g_powerup_cursor)
    lda $25D2
; 9:BE15 dec  a
    dec a
; 9:BE16 add  a,a
    asl a
; 9:BE17 ld   b,a
    sta zB0
; 9:BE18 add  a,a
    asl a
; 9:BE19 add  a,a
    asl a
; 9:BE1A ld   c,a
    sta zC0
; 9:BE1B add  a,a
    asl a
; 9:BE1C add  a,c
    clc
    adc zC0
; 9:BE1D add  a,b
    clc
    adc zB0
; 9:BE1E ld   de,0253ch
    ldx #<($253C)
    stx zE0
    ldx #>($253C)
    stx zD0
; 9:BE21 add  a,d
    clc
    adc zD0
; 9:BE22 ld   d,a
    sta zD0
; 9:BE23 ld h,0e0h
    php
    ldx #$E0
    stx zH0
    plp
; 9:BE23 ld l,000h
    stz zL0
; 9:BE26 ld   bc,01414h
    php
    ldx #<($1414)
    stx zC0
    ldx #>($1414)
    stx zB0
    plp
; 9:BE29 ld a,043h
    php
    lda #$43
    plp
; 9:BE2A jp   vdp_copy_logical_scrolled
    jmp q_vdp_copy_logical_scrolled
z_powerup_draw_item_list:
; 9:BE2D ld   hl,00090h
    ldx #<($0090)
    stx zL0
    stz zH0
; 9:BE30 ld   de,0273eh
    ldx #<($273E)
    stx zE0
    ldx #>($273E)
    stx zD0
; 9:BE33 ld   a,b
    lda zB0
; 9:BE34 or   a
; 9:BE35 ret  z
    bne r389
    rts
r389:
z_b09_L_BE36:
; 9:BE36 push bc
    ldx zB0
    phx
    ldx zC0
    phx
; 9:BE37 push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 9:BE38 push de
    ldx zD0
    phx
    ldx zE0
    phx
; 9:BE39 call powerup_draw_icon_and_price
    jsr z_powerup_draw_icon_and_price
; 9:BE3C pop  de
    plx
    stx zE0
    plx
    stx zD0
; 9:BE3D pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 9:BE3E pop  bc
    plx
    stx zC0
    plx
    stx zB0
; 9:BE3F ld   a,h
    lda zH0
; 9:BE40 add  a,010h
    clc
    adc #$10
; 9:BE42 ld   h,a
    sta zH0
; 9:BE43 ld   a,d
    lda zD0
; 9:BE44 add  a,01ah
    clc
    adc #$1A
; 9:BE46 ld   d,a
    sta zD0
; 9:BE47 djnz b09_L_BE36
    dec zB0
    bne z_b09_L_BE36
; 9:BE49 push de
    ldx zD0
    phx
    ldx zE0
    phx
; 9:BE4A ld   a,d
    lda zD0
; 9:BE4B add  a,004h
    clc
    adc #$04
; 9:BE4D ld   d,a
    sta zD0
; 9:BE4E ld   hl,text_b09_BE6A
    ldx #<(d_text_b09_BE6A)
    stx zL0
    ldx #>(d_text_b09_BE6A)
    stx zH0
; 9:BE51 ld   c,0ffh
    ldx #$FF
    stx zC0
; 9:BE53 call draw_text_run_scrolled
    jsr z_draw_text_run_scrolled
; 9:BE56 pop  de
    plx
    stx zE0
    plx
    stx zD0
; 9:BE57 push de
    ldx zD0
    phx
    ldx zE0
    phx
; 9:BE58 ld   a,e
    lda zE0
; 9:BE59 add  a,008h
    clc
    adc #$08
; 9:BE5B ld   e,a
    sta zE0
; 9:BE5C ld   hl,text_b09_BE6C
    ldx #<(d_text_b09_BE6C)
    stx zL0
    ldx #>(d_text_b09_BE6C)
    stx zH0
; 9:BE5F ld   c,0ffh
    ldx #$FF
    stx zC0
; 9:BE61 call draw_text_run_scrolled
    jsr z_draw_text_run_scrolled
; 9:BE64 pop  de
    plx
    stx zE0
    plx
    stx zD0
; 9:BE65 ld   hl,00024h
    ldx #<($0024)
    stx zL0
    stz zH0
; 9:BE68 jr   b09_L_BE87
    bra z_b09_L_BE87
z_b09_L_BE87:
; 9:BE87 ld   a,e
    lda zE0
; 9:BE88 add  a,012h
    clc
    adc #$12
; 9:BE8A ld   e,a
    sta zE0
; 9:BE8B ld   b,001h
; 9:BE8D jp   b09_L_BDEC
    bra z_b09_L_BDEC
z_b09_L_BDEC:
; 9:BDEC push de
    ldx zD0
    phx
    ldx zE0
    phx
; 9:BDED call bin16_to_bcd
    jsr z_bin16_to_bcd
; 9:BDF0 ld   (0e802h),de
    ldx zE0
    stx $3F02
    ldx zD0
    stx $3F02+1
; 9:BDF4 ld   hl,0e802h
    ldx #<($3F02)
    stx zL0
    ldx #>($3F02)
    stx zH0
; 9:BDF7 pop  de
    plx
    stx zE0
    plx
    stx zD0
; 9:BDF8 ld   b,001h
    ldx #$01
    stx zB0
; 9:BDFA jp   draw_bcd_digits
    jmp z_draw_bcd_digits
z_powerup_draw_icon_and_price:
; 9:BE6F push de
    ldx zD0
    phx
    ldx zE0
    phx
; 9:BE70 push bc
    ldx zB0
    phx
    ldx zC0
    phx
; 9:BE71 ld   a,048h
    lda #$48
; 9:BE73 ld   bc,01010h
    ldx #<($1010)
    stx zC0
    ldx #>($1010)
    stx zB0
; 9:BE76 call vdp_copy_logical_scrolled
    jsr q_vdp_copy_logical_scrolled
; 9:BE79 pop  bc
    plx
    plx
    stx zB0
; 9:BE7A ld   a,007h
    lda #$07
; 9:BE7C sub  b
    sec
    sbc zB0
; 9:BE7D ld   hl,tbl_powerup_price
    ldx #<(d_tbl_powerup_price)
    stx zL0
    ldx #>(d_tbl_powerup_price)
    stx zH0
; 9:BE80 call add_hl_a
    jsr z_add_hl_a
; 9:BE83 ld   l,(hl)
    lda (zHL0)
    sta zL0
; 9:BE84 ld   h,000h
    stz zH0
; 9:BE86 pop  de
    plx
    stx zE0
    plx
    stx zD0
    bra z_b09_L_BE87
.segment "SCRDATA"
t_6_AED1:
    .addr z_ending_credits_sub0_wait
    .addr z_ending_credits_sub1_print_list1
    .addr z_ending_credits_sub2_wait_reset
    .addr z_ending_credits_sub3_print_list2
    .addr z_ending_credits_sub4_wait_done
t_6_B276:
    .addr z_objB09_st0_blink
    .addr z_objB09_st1_show
    .addr z_objB09_st2_leave_up
t_1_737B:
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_spawn_obj_b_kind_none
    .addr z_state16_nop
    .addr z_objB_init_09
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_spawn_obj_b_kind_none
    .addr z_spawn_obj_b_kind_none
    .addr z_spawn_obj_b_kind_none
    .addr z_spawn_obj_b_kind_none
    .addr z_spawn_obj_b_kind_none
    .addr z_spawn_obj_b_kind_none
    .addr z_spawn_obj_b_kind_none
    .addr z_spawn_obj_b_kind_none
    .addr z_spawn_obj_b_kind_none
    .addr z_spawn_obj_b_kind_none
    .addr z_spawn_obj_b_kind_none
    .addr z_spawn_obj_b_kind_none
    .addr z_spawn_obj_b_kind_none
    .addr z_spawn_obj_b_kind_none
    .addr z_spawn_obj_b_kind_none
t_1_6873:
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_objA_upd_31
    .addr z_objA_upd_32
    .addr z_objA_upd_33
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
t_1_6E7E:
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_objA_init_31
    .addr z_objA_init_32
    .addr z_objA_init_33
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
t_1_6E7E_x:
    .addr z_state16_nop_x
    .addr z_state16_nop_x
    .addr z_state16_nop_x
    .addr z_state16_nop_x
    .addr z_state16_nop_x
    .addr z_state16_nop_x
    .addr z_state16_nop_x
    .addr z_state16_nop_x
    .addr z_state16_nop_x
    .addr z_state16_nop_x
    .addr z_state16_nop_x
    .addr z_state16_nop_x
    .addr z_state16_nop_x
    .addr z_state16_nop_x
    .addr z_state16_nop_x
    .addr z_state16_nop_x
    .addr z_state16_nop_x
    .addr z_state16_nop_x
    .addr z_state16_nop_x
    .addr z_state16_nop_x
    .addr z_state16_nop_x
    .addr z_state16_nop_x
    .addr z_state16_nop_x
    .addr z_state16_nop_x
    .addr z_state16_nop_x
    .addr z_state16_nop_x
    .addr z_state16_nop_x
    .addr z_state16_nop_x
    .addr z_state16_nop_x
    .addr z_state16_nop_x
    .addr z_state16_nop_x
    .addr z_state16_nop_x
    .addr z_state16_nop_x
    .addr z_state16_nop_x
    .addr z_state16_nop_x
    .addr z_state16_nop_x
    .addr z_state16_nop_x
    .addr z_state16_nop_x
    .addr z_state16_nop_x
    .addr z_state16_nop_x
    .addr z_state16_nop_x
    .addr z_state16_nop_x
    .addr z_state16_nop_x
    .addr z_state16_nop_x
    .addr z_state16_nop_x
    .addr z_state16_nop_x
    .addr z_state16_nop_x
    .addr z_state16_nop_x
    .addr z_objA_init_31_x
    .addr z_objA_init_32_x
    .addr z_objA_init_33_x
    .addr z_state16_nop_x
    .addr z_state16_nop_x
    .addr z_state16_nop_x
    .addr z_state16_nop_x
    .addr z_state16_nop_x
    .addr z_state16_nop_x
t_1_7565:
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_obj_b_upd_none
    .addr z_state16_nop
    .addr z_objB_upd_09
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_state16_nop
    .addr z_obj_b_upd_none
    .addr z_obj_b_upd_none
    .addr z_obj_b_upd_none
    .addr z_obj_b_upd_none
    .addr z_obj_b_upd_none
    .addr z_obj_b_upd_none
    .addr z_obj_b_upd_none
    .addr z_obj_b_upd_none
    .addr z_obj_b_upd_none
    .addr z_obj_b_upd_none
    .addr z_obj_b_upd_none
    .addr z_obj_b_upd_none
    .addr z_obj_b_upd_none
    .addr z_obj_b_upd_none
    .addr z_obj_b_upd_none
t_1_7646_x:
    .addr z_obj_b_part_draw_none_x
    .addr z_obj_b_part_save_bg_x
    .addr z_obj_b_part_copy_page1_x
    .addr z_obj_b_part_copy_page1_transparent_x
    .addr z_obj_b_part_draw_scan_only_x
    .addr z_obj_b_part_draw_scan_only_x
    .addr z_obj_b_part_restore_bg_x
    .addr z_obj_b_part_copy_page1_x
    .addr z_obj_b_part_draw_none_kind9_x
    .addr z_obj_b_part_draw_none_kind10_x
    .addr z_obj_b_part_fill_rect_x
    .addr z_obj_b_part_fill_ring_x
t_1_7646:
    .addr z_obj_b_part_draw_none
    .addr z_obj_b_part_save_bg
    .addr z_obj_b_part_copy_page1
    .addr z_obj_b_part_copy_page1_transparent
    .addr z_obj_b_part_draw_scan_only
    .addr z_obj_b_part_draw_scan_only
    .addr z_obj_b_part_restore_bg
    .addr z_obj_b_part_copy_page1
    .addr z_obj_b_part_draw_none_kind9
    .addr z_obj_b_part_draw_none_kind10
    .addr z_obj_b_part_fill_rect
    .addr z_obj_b_part_fill_ring
t_6_AD07:
    .addr z_ending_st0_setup_scene1
    .addr z_ending_st1_init_flight_objects
    .addr z_ending_st2_fade_in
    .addr z_ending_st3_flight
    .addr z_ending_st4_setup_scene2
    .addr z_ending_st_wait_countdown
    .addr z_ending_st6_fade_in_text1
    .addr z_ending_st7_page_text
    .addr z_ending_st8_wait_hidden_key
    .addr z_ending_st9_setup_scene3
    .addr z_ending_st_wait_countdown
    .addr z_ending_st11_fade_in_draw_block
    .addr z_ending_st12_wait_queue_song67
    .addr z_ending_st13_scroll_credits
    .addr z_ending_st14_wait_after_credits
    .addr z_ending_st15_queue_song74
    .addr z_ending_st_wait_countdown
    .addr z_return_to_boot_seq
t_6_AFDC:
    .addr z_ending_flight_start_accel_obj1
    .addr z_ending_flight_start_accel_obj2
    .addr z_ending_flight_spawn_objB09
    .addr z_ending_flight_inc_objB09_state
    .addr z_ending_flight_inc_objB09_state
    .addr z_ending_next_step
t_6_B899:
    .addr z_P_KW0
    .addr z_P_KW1
    .addr z_P_KW2
    .addr z_P_KW3
    .addr z_P_KW4
    .addr z_P_KW5
    .addr z_P_KW6
    .addr z_P_KW7
    .addr z_P_KW8
    .addr z_P_KW9
    .addr z_P_KW10
    .addr z_P_KW11
    .addr z_P_KW12
    .addr z_P_KW13
    .addr z_P_KW14
    .addr z_P_KW15
    .addr z_P_KW16
.segment "SCRDATA"
d_tilemap_ending_phoenix:
m_6_A7CB:
    .byte $54,$55,$3A,$5A,$5B,$39,$5F,$60,$00,$00,$00,$68,$69,$00,$00,$00,$00,$00,$00,$7C,$7D,$00,$00,$00
m_6_A7E3:
    .byte $17,$56,$58,$5C,$5D,$5E,$61,$1E,$00,$00,$00,$6A,$6B,$00,$00,$00,$00,$00,$00,$7E,$4F,$00,$00,$00
m_6_A7FB:
    .byte $18,$46,$57,$59,$62,$63,$21,$1D,$35,$42,$6C,$6D,$6E,$6F,$43,$36,$00,$00,$3C,$7F,$80,$38,$00,$00
m_6_A813:
    .byte $00,$19,$1A,$64,$65,$20,$1C,$00,$70,$71,$72,$73,$74,$75,$76,$77,$00,$00,$81,$82,$83,$84,$00,$00
m_6_A82B:
    .byte $00,$00,$1F,$66,$47,$1B,$00,$00,$2D,$78,$48,$49,$4A,$4B,$2E,$2F,$00,$00,$85,$86,$87,$88,$00,$00
m_6_A843:
    .byte $00,$00,$3E,$67,$40,$34,$00,$00,$00,$33,$4C,$79,$29,$2B,$00,$00,$00,$3D,$89,$50,$52,$8A,$37,$00
m_6_A85B:
    .byte $00,$00,$8D,$27,$26,$25,$3F,$00,$00,$00,$7A,$4D,$2A,$00,$00,$00,$00,$44,$30,$53,$8B,$8C,$3B,$00
m_6_A873:
    .byte $00,$00,$00,$28,$24,$23,$22,$00,$00,$00,$7B,$45,$2C,$00,$00,$00,$00,$00,$32,$31,$51,$00,$00,$00
d_tilemap_ending_A88B:
m_6_A88B:
    .byte $00,$40,$41,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$66,$6A,$6B
m_6_A89B:
    .byte $42,$43,$44,$45,$00,$00,$00,$00,$00,$00,$00,$66,$67,$68,$6C,$6D
m_6_A8AB:
    .byte $47,$22,$20,$46,$00,$00,$00,$60,$61,$62,$64,$65,$1F,$25,$28,$6E
m_6_A8BB:
    .byte $48,$23,$21,$0F,$4C,$4D,$0E,$29,$07,$63,$18,$1A,$1B,$26,$6F,$50
m_6_A8CB:
    .byte $49,$4A,$24,$4B,$4E,$0D,$09,$08,$06,$15,$16,$19,$1C,$27,$51,$00
m_6_A8DB:
    .byte $00,$30,$31,$4F,$32,$0C,$0A,$05,$11,$13,$17,$1D,$1E,$52,$00,$00
m_6_A8EB:
    .byte $00,$00,$80,$8F,$33,$34,$01,$01,$12,$14,$53,$54,$55,$56,$00,$57
m_6_A8FB:
    .byte $00,$00,$81,$35,$36,$37,$0B,$2A,$10,$04,$90,$91,$5B,$5A,$59,$58
m_6_A90B:
    .byte $00,$00,$9B,$A1,$A3,$A2,$38,$02,$03,$3B,$3C,$92,$7A,$00,$00,$00
m_6_A91B:
    .byte $70,$71,$72,$9C,$8E,$82,$98,$39,$3A,$3D,$3E,$94,$00,$79,$00,$00
m_6_A92B:
    .byte $00,$00,$00,$77,$2B,$9D,$9E,$9A,$5C,$3F,$95,$93,$00,$7E,$00,$00
m_6_A93B:
    .byte $73,$74,$75,$76,$85,$86,$7B,$9F,$5D,$96,$A0,$A5,$69,$7D,$00,$00
m_6_A94B:
    .byte $00,$00,$83,$84,$87,$00,$89,$8A,$8B,$8C,$97,$7C,$7F,$99,$5E,$5F
m_6_A95B:
    .byte $00,$00,$88,$00,$00,$00,$00,$00,$00,$8D,$78,$A4,$2C,$2D,$2E,$2F
d_tilemap_ending_A96B:
m_6_A96B:
    .byte $07,$05,$10,$06,$0D,$04,$0E,$0F,$0D,$04,$0E,$0F,$07,$05,$10,$06,$07,$05,$10,$06,$0D,$04,$0E,$0F,$0D,$04,$0E,$0F,$07,$05,$10,$06
m_6_A98B:
    .byte $13,$14,$15,$16,$11,$12,$08,$0B,$11,$12,$08,$09,$13,$14,$15,$16,$11,$12,$15,$16,$11,$12,$08,$0B,$11,$12,$08,$09,$13,$14,$15,$16
m_6_A9AB:
    .byte $00,$00,$00,$02,$0C,$0A,$03,$01,$02,$0A,$03,$01,$01,$00,$01,$02,$03,$01,$03,$02,$0C,$0A,$03,$01,$02,$0A,$03,$01,$01,$00,$00,$00
d_tbl_text_ptr_b06_A9CB:
m_6_A9CB:
    .word d_text_b06_A9D1
m_6_A9CD:
    .word d_text_b06_AA26
m_6_A9CF:
    .word d_text_b06_AA7A
d_text_b06_A9D1:
m_6_A9D1:
    .byte $48,$90
m_6_A9D3:
    .byte $65,$92,$64,$62,$85,$94,$71,$61,$75,$60,$74,$6F,$79
m_6_A9E0:
    .byte $FE,$30,$A0
m_6_A9E3:
    .byte $6F,$6F,$92,$6B,$61,$69,$69,$8A,$8C,$82,$91,$6F,$A9,$75,$8D,$68
m_6_A9F3:
    .byte $92,$8D,$75
m_6_A9F6:
    .byte $FE,$38,$B0
m_6_A9F9:
    .byte $62,$7E,$89,$65,$8B,$88,$69,$73,$65,$92,$72,$92,$66,$7E,$6B,$6F
m_6_AA09:
    .byte $95
m_6_AA0A:
    .byte $FE,$20,$C0
m_6_AA0D:
    .byte $60,$74,$6F,$6B,$92,$6B,$8D,$73,$78,$A9,$6F,$6F,$65,$61,$75,$A9
m_6_AA1D:
    .byte $65,$91,$6F,$78,$72,$92,$6C,$95
m_6_AA25:
    .byte $FF
d_text_b06_AA26:
m_6_AA26:
    .byte $28,$90
m_6_AA28:
    .byte $6B,$65,$6B,$94,$69,$89,$72,$92,$60,$8D,$6B,$8D,$6B,$72,$79,$A9
m_6_AA38:
    .byte $61,$68,$7E,$6D,$8D,$95
m_6_AA3E:
    .byte $FE,$50,$A0
m_6_AA41:
    .byte $60,$67,$87,$90,$62,$6F,$70,$79,$A9,$61,$71,$82
m_6_AA4D:
    .byte $FE,$30,$B0
m_6_AA50:
    .byte $75,$8D,$68,$92,$8D,$78,$69,$69,$8A,$78,$74,$65,$75,$A9,$79,$61
m_6_AA60:
    .byte $87,$69,$82,$62,$73
m_6_AA65:
    .byte $FE,$40,$C0
m_6_AA68:
    .byte $6C,$66,$8C,$A9,$62,$65,$65,$92,$91,$72,$61,$88,$78,$72,$92,$6C
m_6_AA78:
    .byte $95
m_6_AA79:
    .byte $FF
d_text_b06_AA7A:
m_6_AA7A:
    .byte $40,$90
m_6_AA7C:
    .byte $65,$92,$64,$62,$85,$94,$6A,$60,$A9,$64,$84,$66,$74,$6A,$61,$95
m_6_AA8C:
    .byte $FE,$48,$A0
m_6_AA8F:
    .byte $60,$6F,$86,$6B,$61,$A9,$60,$74,$6F,$78,$7F,$70,$8C,$94
m_6_AA9D:
    .byte $FE,$40,$B0
m_6_AAA0:
    .byte $69,$78,$85,$75,$A9,$60,$61,$78,$A9,$60,$88,$65,$66,$92,$87,$95
m_6_AAB0:
    .byte $FF
d_text_b06_AAB1:
m_6_AAB1:
    .byte $68,$90
m_6_AAB3:
    .byte $64,$81,$72,$92,$73,$62,$95
m_6_AABA:
    .byte $FE,$58,$A0
m_6_AABD:
    .byte $64,$71,$65,$89,$6A,$7E,$72,$92,$6B,$6F,$95
m_6_AAC8:
    .byte $FE,$48,$B0
m_6_AACB:
    .byte $60,$68,$7F,$65,$86,$78,$A9,$60,$61,$78,$A9,$69,$73,$79,$92,$79
m_6_AADB:
    .byte $94
m_6_AADC:
    .byte $FE,$48,$C0
m_6_AADF:
    .byte $46,$55,$4C,$4C,$49,$54,$45,$4D,$44,$41,$59,$4F,$4F,$4E,$A9,$85
d_tbl_credit_list1_base:
m_6_AAEF:
    .byte $95
m_6_AAF0:
    .byte $FF
d_tbl_credit_line_ptr:
m_6_AAF1:
    .word d_text_b06_AB33
m_6_AAF3:
    .word d_text_b06_AB31
m_6_AAF5:
    .word d_text_b06_AB3A
m_6_AAF7:
    .word d_text_b06_AB57
m_6_AAF9:
    .word d_text_b06_AB61
m_6_AAFB:
    .word d_text_b06_AB71
m_6_AAFD:
    .word d_text_b06_AB31
m_6_AAFF:
    .word d_text_b06_AB83
m_6_AB01:
    .word d_text_b06_AB31
m_6_AB03:
    .word d_text_b06_AB91
m_6_AB05:
    .word d_text_b06_ABAA
m_6_AB07:
    .word d_text_b06_ABB7
m_6_AB09:
    .word d_text_b06_AB31
m_6_AB0B:
    .word d_text_b06_ABC7
m_6_AB0D:
    .word d_text_b06_AB31
m_6_AB0F:
    .word d_text_b06_ABD9
m_6_AB11:
    .word d_text_b06_ABF2
m_6_AB13:
    .word d_text_b06_AB31
m_6_AB15:
    .word d_text_b06_AB31
m_6_AB17:
    .word d_text_b06_ABFF
m_6_AB19:
    .word d_text_b06_AB31
m_6_AB1B:
    .word d_text_b06_AC12
m_6_AB1D:
    .word d_text_b06_AC1F
m_6_AB1F:
    .word d_text_b06_AB31
m_6_AB21:
    .word d_text_b06_AC2A
d_tbl_credit_list2_ptr:
m_6_AB23:
    .word $FFFF
m_6_AB25:
    .word d_text_b06_AC33
m_6_AB27:
    .word d_text_b06_AC3E
m_6_AB29:
    .word d_text_b06_AC42
m_6_AB2B:
    .word d_text_b06_AB31
m_6_AB2D:
    .word d_text_b06_AC4A
m_6_AB2F:
    .word $FFFF
d_text_b06_AB31:
m_6_AB31:
    .byte $00
m_6_AB32:
    .byte $FF
d_text_b06_AB33:
m_6_AB33:
    .byte $68
m_6_AB34:
    .byte $53,$54,$41,$46,$46
m_6_AB39:
    .byte $FF
d_text_b06_AB3A:
m_6_AB3A:
    .byte $10
m_6_AB3B:
    .byte $50,$52,$4F,$47,$52,$41,$4D,$4D,$45,$52,$A9,$A9,$55,$4C,$54,$52
m_6_AB4B:
    .byte $41,$4D,$41,$4E,$A9,$41,$44,$41,$43,$48,$49
m_6_AB56:
    .byte $FF
d_text_b06_AB57:
m_6_AB57:
    .byte $70
m_6_AB58:
    .byte $41,$44,$44,$45,$A9,$45,$44,$41
m_6_AB60:
    .byte $FF
d_text_b06_AB61:
m_6_AB61:
    .byte $70
m_6_AB62:
    .byte $59,$4F,$53,$48,$49,$4D,$4F,$54,$4F,$A9,$4F,$48,$54,$41
m_6_AB70:
    .byte $FF
d_text_b06_AB71:
m_6_AB71:
    .byte $70
m_6_AB72:
    .byte $44,$41,$52,$45,$4E,$41,$4E,$44,$41,$A9,$53,$55,$5A,$55,$4B,$49
m_6_AB82:
    .byte $FF
d_text_b06_AB83:
m_6_AB83:
    .byte $70
m_6_AB84:
    .byte $32,$37,$49,$4E,$43,$48,$A9,$4E,$41,$47,$41,$45
m_6_AB90:
    .byte $FF
d_text_b06_AB91:
m_6_AB91:
    .byte $10
m_6_AB92:
    .byte $44,$45,$53,$49,$47,$4E,$45,$52,$A9,$A9,$A9,$A9,$53,$48,$55,$A9
m_6_ABA2:
    .byte $49,$57,$41,$4D,$4F,$54,$4F
m_6_ABA9:
    .byte $FF
d_text_b06_ABAA:
m_6_ABAA:
    .byte $70
m_6_ABAB:
    .byte $4B,$49,$A9,$4D,$49,$5A,$55,$54,$41,$4E,$49
m_6_ABB6:
    .byte $FF
d_text_b06_ABB7:
m_6_ABB7:
    .byte $70
m_6_ABB8:
    .byte $48,$41,$41,$41,$41,$A9,$4D,$41,$4B,$49,$54,$41,$4E,$49
m_6_ABC6:
    .byte $FF
d_text_b06_ABC7:
m_6_ABC7:
    .byte $70
m_6_ABC8:
    .byte $4D,$45,$54,$41,$4C,$53,$4C,$41,$56,$45,$A9,$4E,$41,$4F,$4B,$49
m_6_ABD8:
    .byte $FF
d_text_b06_ABD9:
m_6_ABD9:
    .byte $10
m_6_ABDA:
    .byte $53,$4F,$55,$4E,$44,$A9,$A9,$A9,$A9,$A9,$A9,$A9,$4D,$4F,$41,$49
m_6_ABEA:
    .byte $A9,$53,$41,$53,$41,$4B,$49
m_6_ABF1:
    .byte $FF
d_text_b06_ABF2:
m_6_ABF2:
    .byte $70
m_6_ABF3:
    .byte $53,$47,$A9,$46,$55,$52,$55,$4B,$41,$57,$41
m_6_ABFE:
    .byte $FF
d_text_b06_ABFF:
m_6_ABFF:
    .byte $38
m_6_AC00:
    .byte $53,$50,$45,$43,$49,$41,$4C,$A9,$54,$48,$41,$4E,$4B,$53,$A9,$54
m_6_AC10:
    .byte $4F
m_6_AC11:
    .byte $FF
d_text_b06_AC12:
m_6_AC12:
    .byte $50
m_6_AC13:
    .byte $41,$4B,$45,$4D,$49,$A9,$4B,$41,$4D,$49,$4F
m_6_AC1E:
    .byte $FF
d_text_b06_AC1F:
m_6_AC1F:
    .byte $58
m_6_AC20:
    .byte $52,$4F,$4F,$4D,$A9,$31,$30,$31,$33
m_6_AC29:
    .byte $FF
d_text_b06_AC2A:
m_6_AC2A:
    .byte $60
m_6_AC2B:
    .byte $41,$4E,$44,$A9,$59,$4F,$55
m_6_AC32:
    .byte $FF
d_text_b06_AC33:
m_6_AC33:
    .byte $58
m_6_AC34:
    .byte $50,$52,$45,$53,$45,$4E,$54,$45,$44
m_6_AC3D:
    .byte $FF
d_text_b06_AC3E:
m_6_AC3E:
    .byte $78
m_6_AC3F:
    .byte $42,$59
m_6_AC41:
    .byte $FF
d_text_b06_AC42:
m_6_AC42:
    .byte $68
m_6_AC43:
    .byte $4B,$4F,$4E,$41,$4D,$49
m_6_AC49:
    .byte $FF
d_text_b06_AC4A:
m_6_AC4A:
    .byte $50
m_6_AC4B:
    .byte $3A,$4B,$4F,$4E,$41,$4D,$49,$A9,$31,$39,$38,$37
m_6_AC57:
    .byte $FF
m_6_AC58:
    .res 168
d_palette_ending_B0A0:
m_6_B0A0:
    .byte $00,$00,$53,$04,$61,$02,$71,$00
m_6_B0A8:
    .byte $24,$03,$77,$07,$00,$00,$00,$00
m_6_B0B0:
    .byte $24,$02,$00,$00,$00,$00,$00,$00
m_6_B0B8:
    .byte $12,$01,$51,$01,$74,$05,$00,$00
d_palette_ending_B0C0:
m_6_B0C0:
    .byte $00,$00,$00,$00,$00,$00,$00,$00
m_6_B0C8:
    .byte $00,$00,$00,$00,$57,$05,$00,$00
m_6_B0D0:
    .byte $00,$00,$00,$00,$70,$00,$00,$00
m_6_B0D8:
    .byte $77,$07,$77,$07,$72,$03,$00,$00
d_tbl_ending_flight_script:
m_6_B0E0:
    .byte $00,$00,$08,$00
m_6_B0E4:
    .byte $01,$00,$F0,$00
m_6_B0E8:
    .byte $02,$00,$5A,$00
m_6_B0EC:
    .byte $03,$00,$5A,$00
m_6_B0F0:
    .byte $04,$00,$78,$00
m_6_B0F4:
    .byte $05,$00,$00,$00
d_tbl_objA32_colors:
m_6_B197:
    .byte $05,$0F
d_objB09_part_rec_0:
m_6_B33F:
    .byte $03,$C0,$00,$20,$40,$90,$00
d_objB09_part_rec_1:
m_6_B346:
    .byte $03,$E0,$00,$20,$40,$B0,$00
d_objB09_part_rec_2:
m_6_B34D:
    .byte $0B,$C0,$00,$40,$40,$00,$FF
d_objB09_part_rec_3:
m_6_B354:
    .byte $0B,$E0,$00,$20,$40,$00,$FF
d_tbl_objA33_colors:
m_6_B3A7:
    .byte $0F
d_tbl_object_a_sprite_count:
    .byte $C9   ; 앞 루틴의 ret을 0번 항목으로 겸한다
m_1_6F20:
    .byte $02,$02,$02,$04,$02,$02,$02,$00
m_1_6F28:
    .byte $02,$02,$02,$02,$02,$02,$04,$02
m_1_6F30:
    .byte $02,$02,$02,$02,$02,$02,$02,$04
m_1_6F38:
    .byte $04,$04,$08,$08,$08,$00,$0C,$0C
m_1_6F40:
    .byte $02,$02,$02,$04,$02,$01,$01,$01
m_1_6F48:
    .byte $02,$01,$01,$02,$02,$02,$01,$01
m_1_6F50:
    .byte $04,$02,$01,$00,$00,$00,$00,$00
d_tbl_obj_a_health_base:
m_1_6F58:
    .byte $00
m_1_6F59:
    .byte $01,$01,$01,$0A,$08,$01,$02,$80
m_1_6F61:
    .byte $01,$01,$01,$01,$01,$01,$03,$03
m_1_6F69:
    .byte $03,$01,$01,$01,$03,$01,$01,$03
m_1_6F71:
    .byte $07,$07,$20,$1E,$1E,$14,$28,$3C
m_1_6F79:
    .byte $80,$08,$01,$06,$04,$10,$03,$03
m_1_6F81:
    .byte $06,$01,$02,$80,$80,$80,$80,$03
m_1_6F89:
    .byte $80,$80,$80,$80,$80,$80,$80,$80
d_tbl_obj_a_f16_base:
m_1_6F91:
    .byte $80
m_1_6F92:
    .byte $00,$02,$00,$00,$00,$02,$01,$00
m_1_6F9A:
    .byte $01,$02,$02,$01,$02,$00,$01,$01
m_1_6FA2:
    .byte $01,$00,$01,$01,$01,$01,$01,$01
d_tbl_obj_a_colors:
m_1_6FAA:
    .byte $01,$01
m_1_6FAC:
    .word d_obj_colors_7028
m_1_6FAE:
    .word d_obj_colors_7028
m_1_6FB0:
    .word d_obj_colors_7028
m_1_6FB2:
    .word d_obj_colors_701E
m_1_6FB4:
    .word d_obj_colors_701E
m_1_6FB6:
    .word d_obj_colors_7028
m_1_6FB8:
    .word d_obj_colors_7028
m_1_6FBA:
    .word d_obj_colors_7028
m_1_6FBC:
    .word d_obj_colors_7028
m_1_6FBE:
    .word d_obj_colors_7022
m_1_6FC0:
    .word d_obj_colors_7022
m_1_6FC2:
    .word d_obj_colors_7028
m_1_6FC4:
    .word d_obj_colors_7028
m_1_6FC6:
    .word d_obj_colors_7028
m_1_6FC8:
    .word d_obj_colors_7028
m_1_6FCA:
    .word d_obj_colors_7028
m_1_6FCC:
    .word d_obj_colors_7028
m_1_6FCE:
    .word d_obj_colors_7022
m_1_6FD0:
    .word d_obj_colors_7028
m_1_6FD2:
    .word d_obj_colors_7028
m_1_6FD4:
    .word d_obj_colors_7024
m_1_6FD6:
    .word d_obj_colors_7028
m_1_6FD8:
    .word d_obj_colors_7026
m_1_6FDA:
    .word d_obj_colors_701E
m_1_6FDC:
    .word d_obj_colors_7028
m_1_6FDE:
    .word d_obj_colors_7028
m_1_6FE0:
    .word d_obj_colors_7028
m_1_6FE2:
    .word d_obj_colors_7034
m_1_6FE4:
    .word d_obj_colors_7028
m_1_6FE6:
    .word d_obj_colors_7046
m_1_6FE8:
    .word d_obj_colors_7028
m_1_6FEA:
    .word d_obj_colors_7028
m_1_6FEC:
    .word d_obj_colors_703D
m_1_6FEE:
    .word d_obj_colors_7022
m_1_6FF0:
    .word d_obj_colors_7028
m_1_6FF2:
    .word d_obj_colors_703F
m_1_6FF4:
    .word d_obj_colors_7022
m_1_6FF6:
    .word d_obj_colors_7024
m_1_6FF8:
    .word d_obj_colors_7026
m_1_6FFA:
    .word d_obj_colors_7026
m_1_6FFC:
    .word d_obj_colors_703F
m_1_6FFE:
    .word d_obj_colors_7043
m_1_7000:
    .word d_obj_colors_7043
m_1_7002:
    .word d_obj_colors_703D
m_1_7004:
    .word d_obj_colors_703D
m_1_7006:
    .word d_obj_colors_703D
m_1_7008:
    .word d_obj_colors_7043
m_1_700A:
    .word d_obj_colors_7043
m_1_700C:
    .word d_obj_colors_701E
m_1_700E:
    .word d_obj_colors_7044
m_1_7010:
    .word d_obj_colors_701E
m_1_7012:
    .word d_obj_colors_7046
m_1_7014:
    .word d_obj_colors_7046
m_1_7016:
    .word d_obj_colors_7046
m_1_7018:
    .word d_obj_colors_7046
m_1_701A:
    .word d_obj_colors_7046
m_1_701C:
    .word d_obj_colors_7046
d_obj_colors_701E:
m_1_701E:
    .byte $0D,$4E,$0D,$4E
d_obj_colors_7022:
m_1_7022:
    .byte $0B,$4C
d_obj_colors_7024:
m_1_7024:
    .byte $08,$4F
d_obj_colors_7026:
m_1_7026:
    .byte $07,$4C
d_obj_colors_7028:
m_1_7028:
    .byte $07,$4B,$07,$4B,$07,$4B,$07,$4B,$07,$4B,$07,$4B
d_obj_colors_7034:
m_1_7034:
    .byte $07,$4B,$07,$4B,$07,$4B,$07,$4B,$0F
d_obj_colors_703D:
m_1_703D:
    .byte $0A,$4C
d_obj_colors_703F:
m_1_703F:
    .byte $0A,$4E,$0A,$4E
d_obj_colors_7043:
m_1_7043:
    .byte $0C
d_obj_colors_7044:
m_1_7044:
    .byte $08,$05
d_obj_colors_7046:
m_1_7046:
    .byte $00
d_tbl_shot_power:
m_1_7FBB:
    .byte $01,$12
m_1_7FBD:
    .byte $03,$14
m_1_7FBF:
    .byte $06,$16
    .byte $06,$00,$B7,$C8   ; 원본이 표 밖에서 읽는 코드 바이트
d_txt_unref_5382:
m_0_5382:
    .byte $70,$00
m_0_5384:
    .byte $48,$49,$40,$FE
m_0_5388:
    .byte $08,$00
m_0_538A:
    .byte $53,$43,$4F,$52,$45,$40,$FE
m_0_5391:
    .byte $D4,$00
m_0_5393:
    .byte $50,$40,$FE
m_0_5396:
    .byte $6C,$00
m_0_5398:
    .byte $53,$54,$41,$47,$45,$40,$FF
d_txt_unref_539F:
m_0_539F:
    .byte $60,$38
m_0_53A1:
    .byte $53,$54,$41,$47,$45,$00,$00,$00,$FF
d_txt_title_konami:
m_0_53AA:
    .byte $48,$B0
m_0_53AC:
    .byte $3A,$00,$4B,$4F,$4E,$41,$4D,$49,$00,$31,$39,$38,$37,$FE
m_0_53BA:
    .byte $08,$98,$00,$50,$55,$53,$48,$00,$52,$55,$4E,$00,$4B,$45,$59,$00,$FF
d_txt_play_start:
m_0_53CB:
    .byte $08,$98
m_0_53CD:
    .byte $00,$00,$50,$4C,$41,$59,$00,$53,$54,$41,$52,$54,$00,$00,$FF
d_txt_game_over:
m_0_53DC:
    .byte $58,$58
m_0_53DE:
    .byte $47,$41,$4D,$45,$00,$00,$4F,$56,$45,$52,$FF
d_txt_pause_screen:
m_0_4525:
    .byte $68,$28
m_0_4527:
    .byte $50,$41,$55,$53,$45,$FE
m_0_452D:
    .byte $58,$38
m_0_452F:
    .byte $53,$54,$41,$47,$45,$FE
m_0_4535:
    .byte $58,$44
m_0_4537:
    .byte $52,$45,$53,$54,$FE
m_0_453C:
    .byte $48,$50
m_0_453E:
    .byte $53,$43,$4F,$52,$45,$FE
m_0_4544:
    .byte $B0,$50
m_0_4546:
    .byte $30,$30,$FF
d_tbl_pause_icon_by_stage:
m_0_4549:
    .byte $08,$09,$0A,$0B,$0C,$0D,$1B,$1B,$01
d_txt_continue_prompt:
m_0_4721:
    .byte $48,$68,$52,$55,$4E,$FE,$64,$68,$3E,$FE,$70,$68,$43,$4F,$4E,$54,$49,$4E,$55,$45,$FF
d_tbl_new_game_rest:
m_0_4812:
    .byte $03,$00,$01
d_palette_default_list:
m_0_4D32:
    .byte $0F,$00,$00
m_0_4D35:
    .byte $0E,$74,$04
m_0_4D38:
    .byte $0D,$61,$01
m_0_4D3B:
    .byte $0C,$77,$07
m_0_4D3E:
    .byte $FF
d_palette_base:
m_5_9D58:
    .byte $06,$63,$05
m_5_9D5B:
    .byte $07,$74,$06
m_5_9D5E:
    .byte $0B,$62,$04
m_5_9D61:
    .byte $08,$44,$04
m_5_9D64:
    .byte $09,$42,$03
m_5_9D67:
    .byte $0A,$71,$02
m_5_9D6A:
    .byte $0D,$50,$01
m_5_9D6D:
    .byte $0E,$74,$05
m_5_9D70:
    .byte $0C,$77,$07
m_5_9D73:
    .byte $0F,$00,$00
m_5_9D76:
    .byte $FF
d_tbl_palette_group_ptr:
m_5_9D77:
    .word d_palette_b05_9D87
m_5_9D79:
    .word d_palette_b05_9D97
m_5_9D7B:
    .word d_palette_b05_9DAD
m_5_9D7D:
    .word d_palette_b05_9DBD
m_5_9D7F:
    .word d_palette_b05_9DCD
m_5_9D81:
    .word d_palette_b05_9DEF
m_5_9D83:
    .word d_palette_b05_9E05
m_5_9D85:
    .word d_palette_b05_9E05
d_palette_b05_9D87:
m_5_9D87:
    .byte $01,$31,$02
m_5_9D8A:
    .byte $02,$53,$04
m_5_9D8D:
    .byte $03,$01,$02
m_5_9D90:
    .byte $04,$01,$04
m_5_9D93:
    .byte $05,$43,$06
m_5_9D96:
    .byte $FF
d_palette_b05_9D97:
m_5_9D97:
    .byte $01,$14,$04
m_5_9D9A:
    .byte $02,$13,$03
m_5_9D9D:
    .byte $03,$34,$06
m_5_9DA0:
    .byte $04,$11,$03
m_5_9DA3:
    .byte $05,$10,$01
m_5_9DA6:
    .byte $06,$53,$04
m_5_9DA9:
    .byte $09,$31,$02
m_5_9DAC:
    .byte $FF
d_palette_b05_9DAD:
m_5_9DAD:
    .byte $01,$75,$05
m_5_9DB0:
    .byte $02,$43,$03
m_5_9DB3:
    .byte $03,$31,$02
m_5_9DB6:
    .byte $04,$10,$01
m_5_9DB9:
    .byte $05,$21,$01
m_5_9DBC:
    .byte $FF
d_palette_b05_9DBD:
m_5_9DBD:
    .byte $01,$20,$01
m_5_9DC0:
    .byte $02,$10,$00
m_5_9DC3:
    .byte $03,$21,$01
m_5_9DC6:
    .byte $04,$30,$02
m_5_9DC9:
    .byte $05,$42,$03
m_5_9DCC:
    .byte $FF
d_palette_b05_9DCD:
m_5_9DCD:
    .byte $01,$00,$03
m_5_9DD0:
    .byte $02,$30,$05
m_5_9DD3:
    .byte $03,$30,$02
m_5_9DD6:
    .byte $04,$35,$04
m_5_9DD9:
    .byte $05,$56,$05
m_5_9DDC:
    .byte $08,$55,$05
m_5_9DDF:
    .byte $0A,$70,$00
m_5_9DE2:
    .byte $0C,$77,$07
m_5_9DE5:
    .byte $0D,$61,$01
m_5_9DE8:
    .byte $0E,$74,$05
m_5_9DEB:
    .byte $0F,$00,$00
m_5_9DEE:
    .byte $FF
d_palette_b05_9DEF:
m_5_9DEF:
    .byte $01,$64,$06
m_5_9DF2:
    .byte $02,$43,$04
m_5_9DF5:
    .byte $03,$20,$02
m_5_9DF8:
    .byte $04,$32,$03
m_5_9DFB:
    .byte $05,$70,$05
m_5_9DFE:
    .byte $06,$63,$04
m_5_9E01:
    .byte $09,$42,$03
m_5_9E04:
    .byte $FF
d_palette_b05_9E05:
m_5_9E05:
    .byte $00,$42,$03
m_5_9E08:
    .byte $01,$53,$04
m_5_9E0B:
    .byte $02,$11,$01
m_5_9E0E:
    .byte $03,$21,$01
m_5_9E11:
    .byte $04,$22,$02
m_5_9E14:
    .byte $05,$32,$02
m_5_9E17:
    .byte $FF
d_palette_b05_9E18:
m_5_9E18:
    .byte $07,$07,$04
m_5_9E1B:
    .byte $0B,$55,$05
m_5_9E1E:
    .byte $0C,$77,$07
m_5_9E21:
    .byte $FF
d_palette_stage_map:
m_5_9E22:
    .byte $07,$42,$03
m_5_9E25:
    .byte $0B,$31,$02
m_5_9E28:
    .byte $0E,$64,$05
m_5_9E2B:
    .byte $FF
d_tbl_palette_area_ptr:
m_5_9E2C:
    .word d_palette_b05_9E5C
m_5_9E2E:
    .word d_palette_b05_9E5D
m_5_9E30:
    .word d_palette_b05_9E5E
m_5_9E32:
    .word d_palette_b05_9E5F
m_5_9E34:
    .word d_palette_b05_9E60
m_5_9E36:
    .word d_palette_b05_9E61
m_5_9E38:
    .word d_palette_b05_9E62
m_5_9E3A:
    .word d_palette_b05_9E63
m_5_9E3C:
    .word d_palette_b05_9E64
m_5_9E3E:
    .word d_palette_b05_9E65
m_5_9E40:
    .word d_palette_b05_9E66
m_5_9E42:
    .word d_palette_b05_9E67
m_5_9E44:
    .word d_palette_b05_9E68
m_5_9E46:
    .word d_palette_b05_9E69
m_5_9E48:
    .word d_palette_b05_9E6A
m_5_9E4A:
    .word d_palette_b05_9E6B
m_5_9E4C:
    .word d_palette_b05_9E6C
m_5_9E4E:
    .word d_palette_b05_9E6D
m_5_9E50:
    .word d_palette_b05_9E6E
m_5_9E52:
    .word d_palette_b05_9E75
m_5_9E54:
    .word d_palette_b05_9E7C
m_5_9E56:
    .word d_palette_b05_9E83
m_5_9E58:
    .word d_palette_b05_9E8D
m_5_9E5A:
    .word d_palette_b05_9E94
d_palette_b05_9E5C:
m_5_9E5C:
    .byte $FF
d_palette_b05_9E5D:
m_5_9E5D:
    .byte $FF
d_palette_b05_9E5E:
m_5_9E5E:
    .byte $FF
d_palette_b05_9E5F:
m_5_9E5F:
    .byte $FF
d_palette_b05_9E60:
m_5_9E60:
    .byte $FF
d_palette_b05_9E61:
m_5_9E61:
    .byte $FF
d_palette_b05_9E62:
m_5_9E62:
    .byte $FF
d_palette_b05_9E63:
m_5_9E63:
    .byte $FF
d_palette_b05_9E64:
m_5_9E64:
    .byte $FF
d_palette_b05_9E65:
m_5_9E65:
    .byte $FF
d_palette_b05_9E66:
m_5_9E66:
    .byte $FF
d_palette_b05_9E67:
m_5_9E67:
    .byte $FF
d_palette_b05_9E68:
m_5_9E68:
    .byte $FF
d_palette_b05_9E69:
m_5_9E69:
    .byte $FF
d_palette_b05_9E6A:
m_5_9E6A:
    .byte $FF
d_palette_b05_9E6B:
m_5_9E6B:
    .byte $FF
d_palette_b05_9E6C:
m_5_9E6C:
    .byte $FF
d_palette_b05_9E6D:
m_5_9E6D:
    .byte $FF
d_palette_b05_9E6E:
m_5_9E6E:
    .byte $07,$25,$03
m_5_9E71:
    .byte $0B,$47,$05
m_5_9E74:
    .byte $FF
d_palette_b05_9E75:
m_5_9E75:
    .byte $07,$50,$02
m_5_9E78:
    .byte $0B,$43,$04
m_5_9E7B:
    .byte $FF
d_palette_b05_9E7C:
m_5_9E7C:
    .byte $07,$41,$02
m_5_9E7F:
    .byte $0B,$63,$04
m_5_9E82:
    .byte $FF
d_palette_b05_9E83:
m_5_9E83:
    .byte $07,$31,$02
m_5_9E86:
    .byte $08,$42,$02
m_5_9E89:
    .byte $0B,$26,$04
m_5_9E8C:
    .byte $FF
d_palette_b05_9E8D:
m_5_9E8D:
    .byte $07,$51,$03
m_5_9E90:
    .byte $0B,$62,$05
m_5_9E93:
    .byte $FF
d_palette_b05_9E94:
m_5_9E94:
    .byte $07,$37,$05
m_5_9E97:
    .byte $0B,$15,$03
m_5_9E9A:
    .byte $FF
d_palette_title_target:
m_0_5BE9:
    .byte $70,$00
m_0_5BEB:
    .byte $76,$06
m_0_5BED:
    .byte $75,$05
m_0_5BEF:
    .byte $74,$04
m_0_5BF1:
    .byte $73,$03
m_0_5BF3:
    .byte $60,$00
m_0_5BF5:
    .byte $50,$00
m_0_5BF7:
    .byte $40,$00
m_0_5BF9:
    .byte $30,$00
m_0_5BFB:
    .byte $20,$00
m_0_5BFD:
    .byte $70,$00
m_0_5BFF:
    .byte $10,$00
m_0_5C01:
    .byte $77,$07
m_0_5C03:
    .byte $00,$00
m_0_5C05:
    .byte $00,$00
m_0_5C07:
    .byte $00,$00
d_data_unknown_5C09:
m_0_5C09:
    .byte $0C,$0F,$0C,$0F
d_palette_list_unref_5C0D:
m_0_5C0D:
    .byte $00,$70,$00
m_0_5C10:
    .byte $01,$76,$06
m_0_5C13:
    .byte $02,$75,$05
m_0_5C16:
    .byte $03,$74,$04
m_0_5C19:
    .byte $04,$73,$03
m_0_5C1C:
    .byte $05,$60,$00
m_0_5C1F:
    .byte $06,$50,$00
m_0_5C22:
    .byte $07,$40,$00
m_0_5C25:
    .byte $08,$30,$00
m_0_5C28:
    .byte $09,$20,$00
m_0_5C2B:
    .byte $0A,$70,$00
m_0_5C2E:
    .byte $0B,$10,$00
m_0_5C31:
    .byte $0C,$77,$07
m_0_5C34:
    .byte $0F,$00,$00
m_0_5C37:
    .byte $FF
m_13_7600:
    .res 64
d_tilemap_title_a:
m_13_7640:
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$41,$42,$43,$44,$45,$46,$47,$00,$00,$00,$48,$49,$4A,$4B,$00
m_13_7660:
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$4C,$4D,$4E,$4F,$50,$51,$52,$53,$54,$55,$56,$57,$58,$59,$5A
m_13_7680:
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$01,$02,$03,$04,$05,$5B,$5C,$5D,$00,$5E,$5F,$60,$61,$62,$63,$64,$65,$66,$67,$68,$69
m_13_76A0:
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$06,$07,$08,$09,$0A,$6A,$6B,$00,$00,$6C,$49,$6D,$6E,$6F,$70,$71,$72,$73,$74,$75,$76
m_13_76C0:
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$0B,$0C,$0D,$0E,$0F,$77,$00,$00,$00,$56,$57,$58,$59,$5A,$78,$79,$7A,$7B,$7C,$7D,$7E
m_13_76E0:
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$10,$11,$12,$13,$14,$15,$16,$00,$00,$00,$7F,$65,$66,$67,$68,$69,$80,$81,$82,$83,$84,$85,$86
m_13_7700:
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$17,$18,$19,$1A,$1B,$1C,$00,$00,$00,$00,$71,$72,$73,$74,$75,$41,$42,$43,$44,$45,$46,$47,$2F
m_13_7720:
    .byte $00,$00,$00,$00,$00,$1D,$1E,$1F,$00,$20,$21,$22,$23,$00,$00,$00,$00,$00,$78,$79,$7A,$7B,$7C,$7D,$4C,$4D,$4E,$4F,$50,$51,$52,$53
m_13_7740:
    .byte $00,$00,$00,$00,$00,$00,$24,$25,$26,$00,$00,$27,$28,$00,$00,$00,$00,$00,$87,$88,$89,$7B,$8A,$5B,$5C,$00,$00,$00,$8B,$60,$61,$00
m_13_7760:
    .byte $00,$00,$00,$00,$00,$29,$2A,$2B,$2C,$00,$00,$00,$00,$00,$00,$00,$00,$8C,$8D,$8E,$8F,$90,$91,$92,$00,$00,$93,$00,$00,$94,$95,$96
m_13_7780:
    .byte $00,$00,$00,$00,$00,$2D,$2E,$00,$2F,$30,$31,$32,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$97,$98,$99
m_13_77A0:
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$17,$33,$34,$35,$B5,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$B6
m_13_77C0:
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$36,$37,$38,$39,$3A,$3B,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
m_13_77E0:
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$3C,$3D,$3E,$3F,$40,$30,$00,$00,$00,$9A,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$9B,$9C
m_13_7800:
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$17,$33,$9D,$00,$9E,$9F,$A0,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
m_13_7820:
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$36,$37,$38,$A1,$A2,$A3,$A4,$A5,$A6,$A7,$A8,$A9,$00,$00,$00,$00,$AA
m_13_7840:
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$3C,$3D,$00,$00,$00,$AB,$AC,$AD,$AE,$AF,$B0,$B1,$AC,$B2,$B3,$B4
m_13_7860:
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
m_13_7880:
    .res 288
d_tilemap_title_b:
m_13_79A0:
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
m_13_79C0:
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
m_13_79E0:
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$16,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
m_13_7A00:
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$17,$18,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
m_13_7A20:
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$19,$1A,$1B,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
m_13_7A40:
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$1C,$1D,$1E,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
m_13_7A60:
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$01,$1F,$20,$21,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
m_13_7A80:
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$02,$03,$04,$22,$23,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
m_13_7AA0:
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$05,$06,$00,$00,$07,$08,$09,$24,$25,$00,$00,$00,$00,$00,$00,$00,$2F,$30,$31,$00,$00,$00,$00
m_13_7AC0:
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$0A,$0B,$0C,$0D,$0E,$0F,$10,$26,$00,$00,$00,$00,$00,$00,$00,$32,$33,$00,$34,$35,$00,$00,$00
m_13_7AE0:
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$11,$12,$6F,$70,$27,$28,$29,$2A,$2B,$2C,$2D,$2E,$36,$37,$38,$39,$3A,$00,$00,$00
m_13_7B00:
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$13,$14,$3B,$3C,$3D,$3E,$3F,$40,$41,$42,$43,$44,$45,$71,$46,$47,$48,$00
m_13_7B20:
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$15,$49,$4A,$4B,$4C,$4D,$4E,$4F,$50,$51,$2C,$2D,$2E,$52,$53,$54,$55
m_13_7B40:
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$56,$57,$58,$00,$59,$5A,$5B,$5C,$5D,$40,$41,$42,$5E,$5F,$00,$00
m_13_7B60:
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$60,$00,$00,$00,$61,$62,$63,$64,$65,$66,$67,$68,$69,$6A
m_13_7B80:
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$6B,$6C,$6D,$6E,$00
m_13_7BA0:
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
m_13_7BC0:
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
m_13_7BE0:
    .res 288
d_tilemap_logo_hinotori:
m_13_7D00:
    .byte $01,$02,$03,$04,$05,$06,$07,$08,$09,$0A,$0B,$0C
m_13_7D0C:
    .byte $0D,$0E,$0F,$10,$11,$12,$13,$14,$15,$16,$17,$18
m_13_7D18:
    .byte $19,$1A,$1B,$1C,$1D,$1E,$1F,$20,$21,$22,$23,$24
m_13_7D24:
    .byte $25,$26,$27,$28,$29,$2A,$2B,$2C,$2D,$2E,$2F,$30
d_tilemap_logo_houou_hen:
m_13_7D30:
    .byte $31,$32,$33,$34,$35,$36,$37,$38,$39
m_13_7D39:
    .byte $3A,$3B,$3C,$3D,$3E,$3F,$40,$41,$42
m_13_7D42:
    .byte $43,$44,$45,$46,$47,$48,$49,$4A,$4B
d_txt_title_credits:
m_0_5ADD:
    .byte $38,$B8
m_0_5ADF:
    .byte $3A,$00,$4B,$41,$44,$4F,$4B,$41,$57,$41,$00,$53,$48,$4F,$54,$45,$4E,$FE
m_0_5AF1:
    .byte $38,$C0
m_0_5AF3:
    .byte $3A,$00,$54,$45,$5A,$55,$4B,$41,$00,$50,$52,$4F,$44,$55,$43,$54,$49,$4F,$4E,$FF
d_tbl_demo_start_records:
m_1_63AE:
    .byte $01,$1F,$00,$00,$00
m_1_63B3:
    .byte $07,$1F,$03,$01,$01
m_1_63B8:
    .byte $10,$60,$02
d_tbl_demo_caption_ptr:
m_14_8D4B:
    .word d_demo_caption_text_0
m_14_8D4D:
    .word d_demo_caption_text_1
m_14_8D4F:
    .word d_demo_caption_text_2
m_14_8D51:
    .word d_demo_caption_text_3
m_14_8D53:
    .word d_demo_caption_text_4
d_demo_caption_text_0:
m_14_8D55:
    .byte $4A,$55,$4D,$50
m_14_8D59:
    .byte $FD,$08,$00
m_14_8D5C:
    .byte $3E,$49
m_14_8D62:
    .byte $FD,$08,$00
m_14_8D65:
    .byte $4B,$45,$59
m_14_8D68:
    .byte $FF
d_demo_caption_text_1:
m_14_8D69:
    .byte $49,$49,$49
m_14_8D6B:
    .byte $FD,$08,$00
m_14_8D6E:
    .byte $3E,$53,$48,$4F,$54
m_14_8D73:
    .byte $FD,$08,$00
m_14_8D76:
    .byte $43,$48,$41,$4E,$47,$45
m_14_8D7C:
    .byte $FF
d_demo_caption_text_2:
m_14_8D7D:
    .byte $49,$56
m_14_8D7F:
    .byte $FD,$08,$00
m_14_8D82:
    .byte $3E,$49,$54,$45,$4D
m_14_8D87:
    .byte $FD,$08,$00
m_14_8D8A:
    .byte $44,$49,$53,$50
m_14_8D8E:
    .byte $FF
d_demo_caption_text_3:
m_14_8D8F:
    .byte $56
m_14_8D91:
    .byte $FD,$08,$00
m_14_8D94:
    .byte $3E,$41,$52,$45,$41
m_14_8D99:
    .byte $FD,$08,$00
m_14_8D9C:
    .byte $4D,$41,$50
m_14_8D9F:
    .byte $FF
d_demo_caption_text_4:
m_14_8DA0:
    .byte $56,$49
m_14_8DA2:
    .byte $FD,$08,$00
m_14_8DA5:
    .byte $3E,$53,$54,$41,$47,$45
m_14_8DAB:
    .byte $FD,$08,$00
m_14_8DAE:
    .byte $4D,$41,$50
m_14_8DB1:
    .byte $FF
d_tbl_demo_caption_pos_ptr:
m_14_8DB2:
    .word d_demo_caption_pos_0
m_14_8DB4:
    .word d_demo_caption_pos_1
m_14_8DB6:
    .word d_demo_caption_pos_2
d_demo_caption_pos_1:
m_14_8DB8:
    .byte $00,$50,$60
d_demo_caption_pos_2:
m_14_8DBB:
    .byte $00,$50,$50
m_14_8DBE:
    .byte $01,$50,$70
m_14_8DC1:
    .byte $03,$50,$7C
d_demo_caption_pos_0:
m_14_8DC4:
    .byte $00,$50,$78
m_14_8DC7:
    .byte $02,$50,$70
m_14_8DCA:
    .byte $04,$50,$70
d_demo_input_stream_1:
m_14_8DCD:
    .byte $FF,$01,$10,$47,$18,$0E,$10,$32,$11,$12,$10,$0B,$14,$09,$16,$04
m_14_8DDD:
    .byte $12,$0C,$14,$14,$10,$0E,$1A,$08,$18,$0B,$10,$11,$14,$11,$15,$08
m_14_8DED:
    .byte $10,$18,$12,$0C,$10,$19,$11,$05,$18,$1B,$10,$30,$18,$0F,$10,$0E
m_14_8DFD:
    .byte $14,$10,$15,$05,$11,$05,$19,$01,$18,$17,$10,$0B,$12,$0E,$10,$0C
m_14_8E0D:
    .byte $12,$06,$18,$04,$10,$03,$12,$02,$10,$01,$14,$26,$10,$0C,$00,$B5
m_14_8E1D:
    .byte $10,$01,$18,$0F,$19,$02,$11,$07,$14,$0C,$10,$21,$11,$12,$10,$03
m_14_8E2D:
    .byte $18,$04,$10,$0B,$18,$04,$10,$11,$18,$07,$10,$1E,$12,$14,$10,$1C
m_14_8E3D:
    .byte $11,$15,$10,$15,$14,$30,$10,$5B,$11,$0D,$10,$0E,$14,$07,$10,$0C
m_14_8E4D:
    .byte $12,$02,$10,$05,$12,$0C,$10,$0D,$18,$28,$10,$19,$18,$0C,$10,$23
m_14_8E5D:
    .byte $14,$12,$10,$10,$14,$07,$10,$11,$12,$0E,$10,$01,$12,$0E,$10,$1C
m_14_8E6D:
    .byte $18,$08,$10,$12,$14,$0A,$10,$07,$18,$3C,$10,$17,$14,$1D,$10,$0C
m_14_8E7D:
    .byte $11,$09,$FE,$01,$31,$08,$11,$0F,$10,$5B,$14,$06,$10,$2D,$18,$0F
m_14_8E8D:
    .byte $10,$49,$14,$1E,$10,$28,$14,$02,$10,$12,$14,$03,$10,$12,$18,$03
m_14_8E9D:
    .byte $10,$10,$18,$1C,$10,$35,$14,$0D,$10,$08,$12,$0F,$10,$0D,$18,$07
m_14_8EAD:
    .byte $10,$10,$11,$12,$10,$07,$18,$10,$10,$01,$12,$0B,$10,$15,$12,$0A
m_14_8EBD:
    .byte $10,$0C,$14,$11,$10,$65,$18,$04,$10,$4D,$18,$02,$10,$47,$11,$10
m_14_8ECD:
    .byte $10,$0A,$14,$01,$10,$07,$14,$2C,$10,$26,$11,$1D,$10,$07,$14,$08
m_14_8EDD:
    .byte $10,$03,$12,$0B,$10,$03,$18,$08,$10,$09,$11,$0C,$10,$09,$11,$0A
m_14_8EED:
    .byte $10,$19,$14,$11,$16,$02,$12,$12,$10,$02,$14,$0B,$10,$12,$14,$0B
m_14_8EFD:
    .byte $10,$1D,$12,$14,$18,$19,$10,$1E,$14,$05,$10,$2E,$14,$12,$10,$0D
m_14_8F0D:
    .byte $14,$05,$15,$02,$11,$0C,$10,$10,$11,$0F,$10,$11
m_14_8F19:
    .byte $FF
d_demo_input_stream_2:
m_14_8F1A:
    .byte $FF,$01,$10,$4A,$11,$17,$FE,$01,$31,$09,$11,$04,$10,$23,$12,$08
m_14_8F2A:
    .byte $10,$08,$12,$09,$10,$1D,$18,$06,$1A,$06,$12,$0E,$10,$0A,$18,$04
m_14_8F3A:
    .byte $19,$04,$39,$02,$31,$02,$11,$04,$10,$26,$14,$04,$15,$02,$35,$05
m_14_8F4A:
    .byte $15,$04,$14,$06,$16,$01,$12,$16,$10,$0D,$12,$04,$10,$02,$14,$04
m_14_8F5A:
    .byte $16,$01,$12,$05,$10,$07,$14,$05,$10,$0A,$12,$0E,$10,$04,$11,$04
m_14_8F6A:
    .byte $31,$08,$11,$10,$10,$03,$12,$0C,$10,$03,$12,$02,$10,$03,$11,$01
m_14_8F7A:
    .byte $31,$05,$11,$06,$10,$03,$12,$17,$10,$06,$14,$01,$34,$05,$14,$09
m_14_8F8A:
    .byte $10,$19,$12,$03,$1A,$04,$12,$01,$10,$11,$12,$04,$32,$04,$12,$06
m_14_8F9A:
    .byte $10,$10,$11,$07,$31,$06,$11,$12,$15,$0F,$14,$05,$18,$10,$38,$04
m_14_8FAA:
    .byte $18,$0B,$10,$13,$11,$02,$31,$04,$11,$1D,$15,$01,$14,$03,$10,$06
m_14_8FBA:
    .byte $14,$05,$10,$02,$12,$20,$16,$06,$12,$10,$10,$02,$14,$08,$15,$03
m_14_8FCA:
    .byte $11,$07,$15,$02,$14,$09,$10,$09,$11,$01,$15,$01,$11,$04,$19,$01
m_14_8FDA:
    .byte $18,$05,$1A,$0C,$12,$02,$16,$0A,$12,$02,$1A,$04,$12,$04,$10,$03
m_14_8FEA:
    .byte $11,$02,$31,$03,$30,$02,$10,$1B,$14,$35,$15,$02,$35,$04,$15,$02
m_14_8FFA:
    .byte $14,$18,$16,$09,$14,$04,$16,$06,$14,$04,$16,$02,$10,$07,$00,$07
m_14_900A:
    .byte $FE,$01,$88,$01,$00,$25,$08,$04,$00,$0A,$08,$03,$00,$0F,$08,$03
m_14_901A:
    .byte $00,$26,$10,$15,$14,$23,$10,$0E,$12,$06,$10,$05,$12,$03,$10,$0E
m_14_902A:
    .byte $14,$07,$15,$03,$11,$07,$19,$01,$18,$04,$1A,$01,$12,$0B,$1A,$05
m_14_903A:
    .byte $18,$05,$38,$06,$18,$1C,$39,$05,$19,$17,$18,$0D,$1A,$07,$18,$02
m_14_904A:
    .byte $1A,$04,$18,$09,$1A,$03,$10,$0D,$12,$08,$10,$05,$11,$09,$10,$01
m_14_905A:
    .byte $18,$02,$38,$05,$18,$2B,$1C,$01,$14,$04,$34,$04,$14,$23,$16,$0E
m_14_906A:
    .byte $14,$12,$15,$04,$35,$04,$15,$03,$11,$03,$10,$02,$18,$1E,$1A,$04
m_14_907A:
    .byte $12,$08,$16,$02,$14,$02,$10,$01,$11,$02,$15,$01,$35,$06,$15,$0A
m_14_908A:
    .byte $11,$08,$10,$02,$18,$02,$10,$04,$19,$07,$39,$03,$19,$04,$18,$06
m_14_909A:
    .byte $10,$13,$11,$02,$15,$06,$11,$05,$15,$02,$14,$08,$16,$02,$36,$03
m_14_90AA:
    .byte $16,$01,$12,$15,$18,$03,$10,$07,$18,$04,$1A,$03,$12,$0E,$1A,$03
m_14_90BA:
    .byte $18,$03,$19,$02,$39,$01,$31,$02,$11,$12,$10,$18,$FE,$01,$81,$01
m_14_90CA:
    .byte $10,$02,$00,$8F,$10,$02,$14,$0A,$15,$02,$35,$06,$15,$0C,$11,$03
m_14_90DA:
    .byte $10,$04,$18,$18,$1B,$01,$1A,$33,$12,$03,$02,$01
m_14_90E6:
    .byte $FF
d_demo_input_stream_0:
m_14_90E7:
    .byte $FF,$01,$10,$0D,$14,$07,$10,$01,$11,$04,$10,$01,$00,$02,$10,$03
m_14_90F7:
    .byte $00,$02,$10,$02,$00,$01,$02,$01,$12,$03,$02,$02,$12,$03,$02,$01
m_14_9107:
    .byte $12,$03,$02,$02,$12,$02,$00,$03,$10,$02,$00,$02,$10,$03,$00,$02
m_14_9117:
    .byte $10,$02,$00,$03,$10,$02,$02,$02,$12,$03,$02,$02,$12,$03,$02,$02
m_14_9127:
    .byte $12,$03,$02,$02,$12,$03,$02,$02,$12,$03,$00,$02,$10,$02,$11,$12
m_14_9137:
    .byte $10,$01,$00,$02,$12,$01,$10,$02,$00,$02,$10,$03,$01,$02,$11,$09
m_14_9147:
    .byte $19,$02,$18,$01,$10,$07,$11,$01,$01,$03,$11,$03,$10,$04,$12,$02
m_14_9157:
    .byte $02,$01,$12,$04,$02,$01,$12,$04,$02,$01,$12,$03,$02,$02,$12,$03
m_14_9167:
    .byte $02,$02,$12,$03,$02,$02,$12,$03,$02,$02,$12,$07,$02,$02,$12,$03
m_14_9177:
    .byte $02,$02,$12,$07,$02,$01,$12,$05,$10,$04,$00,$01,$10,$05,$14,$0F
m_14_9187:
    .byte $10,$0B,$18,$06,$10,$05,$18,$17,$10,$02,$11,$05,$10,$01,$14,$03
m_14_9197:
    .byte $10,$02,$11,$04,$10,$04,$11,$01,$FE,$01,$31,$05,$11,$33,$15,$06
m_14_91A7:
    .byte $14,$04,$10,$06,$12,$06,$10,$01,$18,$08,$1A,$06,$12,$06,$16,$04
m_14_91B7:
    .byte $14,$03,$10,$0A,$14,$0C,$10,$1F,$FE,$01,$90,$01,$10,$31,$00,$8C
m_14_91C7:
    .byte $10,$02,$1A,$0D,$12,$02,$10,$12,$14,$02,$10,$25,$14,$0E,$10,$13
m_14_91D7:
    .byte $18,$06,$10,$0E,$1A,$01,$18,$06,$1A,$04,$12,$05,$10,$12,$11,$10
m_14_91E7:
    .byte $10,$1D,$18,$11,$10,$08,$30,$01,$20,$02,$00,$01,$10,$03,$00,$01
m_14_91F7:
    .byte $10,$02,$00,$02,$10,$01,$00,$02,$10,$01,$02,$02,$12,$02,$1A,$03
m_14_9207:
    .byte $12,$06,$00,$03,$10,$01,$12,$01,$10,$06,$11,$02,$01,$05,$04,$03
m_14_9217:
    .byte $14,$05,$15,$04,$01,$08,$11,$03,$15,$02,$14,$06,$16,$03,$12,$07
m_14_9227:
    .byte $10,$01,$14,$19,$16,$0B,$14,$0B,$15,$01,$11,$12,$10,$17,$11,$07
m_14_9237:
    .byte $10,$02,$14,$13,$10,$01,$11,$03,$10,$09,$18,$02,$10,$0B,$12,$09
m_14_9247:
    .byte $10,$01,$18,$02,$1A,$02,$12,$07,$16,$03,$14,$05,$10,$09,$14,$03
m_14_9257:
    .byte $15,$01,$11,$08,$15,$02,$14,$03,$10,$03,$12,$01,$1A,$05,$12,$0A
m_14_9267:
    .byte $1A,$02,$18,$01,$1A,$06,$12,$01,$10,$06,$14,$04,$15,$03,$11,$11
m_14_9277:
    .byte $14,$04,$10,$04,$14,$06,$10,$02,$12,$0F,$1A,$01,$18,$07,$10,$0A
m_14_9287:
    .byte $14,$01,$10,$01,$11,$08,$10,$02,$18,$04,$10,$01,$12,$08,$10,$07
m_14_9297:
    .byte $12,$04,$10,$02,$14,$0A,$15,$01,$11,$05,$10,$03,$18,$05,$1A,$04
m_14_92A7:
    .byte $18,$0C,$1A,$06,$12,$05,$10,$03,$14,$02,$10,$03,$14,$02,$10,$07
m_14_92B7:
    .byte $14,$0A,$11,$02,$10,$04,$18,$05,$10,$12,$12,$01,$16,$03,$14,$12
m_14_92C7:
    .byte $10,$01,$18,$0D,$10,$1C,$FE,$01,$82,$01,$10,$08,$00,$61,$10,$02
m_14_92D7:
    .byte $11,$0F,$19,$04,$18,$06,$19,$04,$18,$06,$10,$0E,$14,$11,$16,$07
m_14_92E7:
    .byte $12,$0C,$10,$05
m_14_92EB:
    .byte $FF
m_14_92EC:
    .res 276
d_demo_data_ptrs_bank14:
d_demo_ptrs:
m_1_642C:
    .word d_demo_input_stream_0,d_demo_input_stream_1,d_demo_input_stream_2
d_tbl_area_info:
m_1_6609:
    .byte $01,$00,$00
m_1_660C:
    .byte $01,$00,$01
m_1_660F:
    .byte $01,$00,$02
m_1_6612:
    .byte $02,$01,$00
m_1_6615:
    .byte $02,$01,$01
m_1_6618:
    .byte $02,$01,$02
m_1_661B:
    .byte $03,$02,$00
m_1_661E:
    .byte $03,$02,$01
m_1_6621:
    .byte $03,$02,$02
m_1_6624:
    .byte $04,$03,$00
m_1_6627:
    .byte $04,$03,$01
m_1_662A:
    .byte $04,$03,$02
m_1_662D:
    .byte $05,$04,$00
m_1_6630:
    .byte $05,$04,$01
m_1_6633:
    .byte $05,$04,$02
m_1_6636:
    .byte $06,$05,$00
m_1_6639:
    .byte $06,$05,$01
m_1_663C:
    .byte $06,$05,$02
m_1_663F:
    .byte $01,$06,$03
m_1_6642:
    .byte $02,$06,$03
m_1_6645:
    .byte $03,$06,$03
m_1_6648:
    .byte $04,$06,$03
m_1_664B:
    .byte $05,$06,$03
m_1_664E:
    .byte $06,$07,$03
m_1_6651:
    .byte $00,$00,$00
d_palette_boot_logo:
m_1_66DE:
    .byte $00,$77,$07
m_1_66E1:
    .byte $01,$70,$03
m_1_66E4:
    .byte $02,$60,$01
m_1_66E7:
    .byte $03,$44,$04
m_1_66EA:
    .byte $0F,$77,$07
m_1_66ED:
    .byte $FF
d_tbl_score_by_type:
m_1_6A18:
    .word $0000
m_1_6A1A:
    .word $0001
m_1_6A1C:
    .word $0001
m_1_6A1E:
    .word $0002
m_1_6A20:
    .word $000A
m_1_6A22:
    .word $0002
m_1_6A24:
    .word $0002
m_1_6A26:
    .word $0001
m_1_6A28:
    .word $0000
m_1_6A2A:
    .word $0001
m_1_6A2C:
    .word $0002
m_1_6A2E:
    .word $0002
m_1_6A30:
    .word $0001
m_1_6A32:
    .word $0001
m_1_6A34:
    .word $0001
m_1_6A36:
    .word $000A
m_1_6A38:
    .word $0002
m_1_6A3A:
    .word $0002
m_1_6A3C:
    .word $0001
m_1_6A3E:
    .word $0001
m_1_6A40:
    .word $0003
m_1_6A42:
    .word $0000
m_1_6A44:
    .word $0002
m_1_6A46:
    .word $0002
m_1_6A48:
    .word $0005
m_1_6A4A:
    .word $000A
m_1_6A4C:
    .word $000F
d_tbl_colors_blink:
m_1_6AB5:
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
d_tbl_sprite_shape_1:
m_2_9409:
    .word d_shape_94C3
m_2_940B:
    .word d_shape_94C6
m_2_940D:
    .word d_shape_94C9
m_2_940F:
    .word d_shape_94CC
m_2_9411:
    .word d_shape_94C3
m_2_9413:
    .word d_shape_94C3
m_2_9415:
    .word d_shape_94C6
m_2_9417:
    .word d_shape_94CF
m_2_9419:
    .word d_shape_94D4
m_2_941B:
    .word d_shape_94C3
m_2_941D:
    .word d_shape_94C3
m_2_941F:
    .word d_shape_94C3
m_2_9421:
    .word d_shape_94C6
m_2_9423:
    .word d_shape_94C3
m_2_9425:
    .word d_shape_94C6
m_2_9427:
    .word d_shape_94CF
m_2_9429:
    .word d_shape_94D4
m_2_942B:
    .word d_shape_94C3
m_2_942D:
    .word d_shape_94C6
m_2_942F:
    .word d_shape_94C3
m_2_9431:
    .word d_shape_94C6
m_2_9433:
    .word d_shape_94C3
m_2_9435:
    .word d_shape_94C3
m_2_9437:
    .word d_shape_94C6
m_2_9439:
    .word d_shape_94C9
m_2_943B:
    .word d_shape_94C3
m_2_943D:
    .word d_shape_94C6
m_2_943F:
    .word d_shape_94CF
m_2_9441:
    .word d_shape_94D4
m_2_9443:
    .word d_shape_94C3
m_2_9445:
    .word d_shape_94C6
m_2_9447:
    .word d_shape_94C9
m_2_9449:
    .word d_shape_94CC
m_2_944B:
    .word d_shape_94C3
m_2_944D:
    .word d_shape_94C6
m_2_944F:
    .word d_shape_94C3
m_2_9451:
    .word d_shape_94C6
m_2_9453:
    .word d_shape_94C3
m_2_9455:
    .word d_shape_94C6
m_2_9457:
    .word d_shape_94C3
m_2_9459:
    .word d_shape_94C6
m_2_945B:
    .word d_shape_94C3
m_2_945D:
    .word d_shape_94C6
m_2_945F:
    .word d_shape_94C3
m_2_9461:
    .word d_shape_94C6
m_2_9463:
    .word d_shape_94D9
m_2_9465:
    .word d_shape_94E2
m_2_9467:
    .word d_shape_94EB
m_2_9469:
    .word d_shape_9517
m_2_946B:
    .word d_shape_9533
m_2_946D:
    .word d_shape_94D9
m_2_946F:
    .word d_shape_94E2
m_2_9471:
    .word d_shape_94EB
m_2_9473:
    .word d_shape_94F4
m_2_9475:
    .word d_shape_954F
m_2_9477:
    .word d_shape_94FD
m_2_9479:
    .word d_shape_950A
m_2_947B:
    .word d_shape_94FD
m_2_947D:
    .word d_shape_950A
m_2_947F:
    .word d_shape_954F
m_2_9481:
    .word d_shape_9553
m_2_9483:
    .word d_shape_94CF
m_2_9485:
    .word d_shape_94C3
m_2_9487:
    .word d_shape_94C3
m_2_9489:
    .word d_shape_94C3
m_2_948B:
    .word d_shape_94C3
m_2_948D:
    .word d_shape_94BF
m_2_948F:
    .word d_shape_94C1
m_2_9491:
    .word d_shape_94BF
m_2_9493:
    .word d_shape_94C1
m_2_9495:
    .word d_shape_9555
m_2_9497:
    .word d_shape_9558
m_2_9499:
    .word d_shape_955B
m_2_949B:
    .word d_shape_955E
m_2_949D:
    .word d_shape_94C3
m_2_949F:
    .word d_shape_94C6
m_2_94A1:
    .word d_shape_94BF
m_2_94A3:
    .word d_shape_94C1
m_2_94A5:
    .word d_shape_9561
m_2_94A7:
    .word d_shape_9564
m_2_94A9:
    .word d_shape_9567
m_2_94AB:
    .word d_shape_9569
m_2_94AD:
    .word d_shape_956E
m_2_94AF:
    .word d_shape_9575
m_2_94B1:
    .word d_shape_94C3
m_2_94B3:
    .word d_shape_94CF
m_2_94B5:
    .word d_shape_94D4
m_2_94B7:
    .word d_shape_94CF
m_2_94B9:
    .word d_shape_94D4
m_2_94BB:
    .word d_shape_94CF
m_2_94BD:
    .word d_shape_94D4
d_shape_94BF:
m_2_94BF:
    .byte $81,$00
d_shape_94C1:
m_2_94C1:
    .byte $81,$04
d_shape_94C3:
m_2_94C3:
    .byte $81,$00,$04
d_shape_94C6:
m_2_94C6:
    .byte $81,$08,$0C
d_shape_94C9:
m_2_94C9:
    .byte $81,$10,$14
d_shape_94CC:
m_2_94CC:
    .byte $81,$18,$1C
d_shape_94CF:
m_2_94CF:
    .byte $80,$00,$04,$08,$0C
d_shape_94D4:
m_2_94D4:
    .byte $80,$10,$14,$18,$1C
d_shape_94D9:
m_2_94D9:
    .byte $82,$00,$04,$08,$0C,$10,$14,$18,$1C
d_shape_94E2:
m_2_94E2:
    .byte $82,$20,$24,$28,$2C,$30,$34,$38,$3C
d_shape_94EB:
m_2_94EB:
    .byte $82,$40,$44,$48,$4C,$50,$54,$58,$5C
d_shape_94F4:
m_2_94F4:
    .byte $82,$60,$64,$68,$6C,$70,$74,$78,$7C
d_shape_94FD:
m_2_94FD:
    .byte $83,$00,$04,$08,$0C,$10,$14,$18,$1C
m_2_9506:
    .byte $20,$24,$28,$2C
d_shape_950A:
m_2_950A:
    .byte $83,$30,$34,$38,$3C,$40,$44,$48,$4C
m_2_9513:
    .byte $50,$54,$58,$5C
d_shape_9517:
m_2_9517:
    .byte $84,$E1,$F0,$00,$E1,$F0,$04,$F1,$F0
m_2_9520:
    .byte $08,$F1,$F0,$0C,$E1,$00,$10,$E1,$00
m_2_9529:
    .byte $14,$F1,$00,$18,$F1,$00,$1C,$00,$F8
m_2_9532:
    .byte $40
d_shape_9533:
m_2_9533:
    .byte $84,$E1,$F0,$20,$E1,$F0,$24,$F1,$F0
m_2_953C:
    .byte $28,$F1,$F0,$2C,$E1,$00,$30,$E1,$00
m_2_9545:
    .byte $34,$F1,$00,$38,$F1,$00,$3C,$00,$F8
m_2_954E:
    .byte $40
d_shape_954F:
m_2_954F:
    .byte $84,$F8,$F8,$48
d_shape_9553:
m_2_9553:
    .byte $81,$FC
d_shape_9555:
m_2_9555:
    .byte $81,$28,$2C
d_shape_9558:
m_2_9558:
    .byte $81,$30,$34
d_shape_955B:
m_2_955B:
    .byte $81,$38,$3C
d_shape_955E:
m_2_955E:
    .byte $81,$40,$44
d_shape_9561:
m_2_9561:
    .byte $81,$18,$1C
d_shape_9564:
m_2_9564:
    .byte $81,$20,$24
d_shape_9567:
m_2_9567:
    .byte $81,$4C
d_shape_9569:
m_2_9569:
    .byte $80,$00,$04,$08,$0C
d_shape_956E:
m_2_956E:
    .byte $84,$F1,$F8,$10,$E0,$B8,$10
d_shape_9575:
m_2_9575:
    .byte $81,$14
d_spr_preset_80_16x32:
m_1_6B9D:
    .byte $E1,$F8,$E1,$F8,$F1,$F8,$F1,$F8
d_spr_preset_81_16x16:
m_1_6BA5:
    .byte $F1,$F8,$F1,$F8
d_spr_preset_82_32x32:
m_1_6BA9:
    .byte $E1,$F0,$E1,$F0,$F1,$F0,$F1,$F0
m_1_6BB1:
    .byte $E1,$00,$E1,$00,$F1,$00,$F1,$00
d_spr_preset_83_32x48:
m_1_6BB9:
    .byte $D1,$F0,$D1,$F0,$E1,$F0,$E1,$F0
m_1_6BC1:
    .byte $F1,$F0,$F1,$F0,$D1,$00,$D1,$00
m_1_6BC9:
    .byte $E1,$00,$E1,$00,$F1,$00,$F1,$00
d_tbl_atan:
m_1_7A0F:
    .byte $20,$08,$04,$03,$02,$02,$01,$01
m_1_7A17:
    .byte $38,$20,$15,$0F,$0C,$09,$08,$07
m_1_7A1F:
    .byte $3B,$2B,$20,$19,$14,$10,$0E,$0C
m_1_7A27:
    .byte $3D,$31,$27,$20,$1A,$16,$13,$11
m_1_7A2F:
    .byte $3D,$34,$2C,$25,$20,$1C,$18,$15
m_1_7A37:
    .byte $3E,$36,$2F,$29,$24,$20,$1C,$19
m_1_7A3F:
    .byte $3E,$38,$32,$2C,$28,$23,$20,$1D
m_1_7A47:
    .byte $3E,$39,$34,$2F,$2A,$26,$23,$20
d_tbl_sine:
m_1_7A4F:
    .byte $00,$06,$0C,$12,$19,$1F,$26,$2C
m_1_7A57:
    .byte $32,$38,$3E,$44,$4A,$50,$56,$5C
m_1_7A5F:
    .byte $62,$68,$6D,$73,$79,$7E,$84,$89
m_1_7A67:
    .byte $8E,$93,$99,$9E,$A2,$A7,$AC,$B1
m_1_7A6F:
    .byte $B5,$B9,$BE,$C2,$C6,$CA,$CE,$D1
m_1_7A77:
    .byte $D5,$D8,$DC,$DF,$E2,$E5,$E7,$EA
m_1_7A7F:
    .byte $ED,$EF,$F1,$F3,$F5,$F7,$F8,$FA
m_1_7A87:
    .byte $FB,$FC,$FD,$FE,$FE,$FF,$FF,$FF
d_tbl_item_limit:
m_1_7F79:
    .byte $01,$03,$FF,$FF,$03,$FF,$C8,$03,$C8,$05,$06,$06,$01,$FF,$01,$01
m_1_7F89:
    .byte $01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01
m_1_7F99:
    .byte $01,$01,$01,$01,$01,$01,$01,$01
    .byte $CD   ; 원본이 표 밖에서 읽는 코드 바이트
d_tbl_area_map_layout_ptr:
m_2_8312:
    .word d_tilemap_area_map_1
m_2_8314:
    .word d_tilemap_area_map_2
m_2_8316:
    .word d_tilemap_area_map_3
m_2_8318:
    .word d_tilemap_area_map_4
m_2_831A:
    .word d_tilemap_area_map_5
m_2_831C:
    .word d_tilemap_area_map_6
d_tbl_stage_map_node_ptr:
m_2_841E:
    .word d_stage_map_node_1
m_2_8420:
    .word d_stage_map_node_2
m_2_8422:
    .word d_stage_map_node_3
m_2_8424:
    .word d_stage_map_node_4
m_2_8426:
    .word d_stage_map_node_5
m_2_8428:
    .word d_stage_map_node_6
d_stage_map_node_1:
m_2_842A:
    .byte $00,$00
m_2_842C:
    .word d_tilemap_stage_node_1
m_2_842E:
    .byte $08
d_stage_map_node_2:
m_2_842F:
    .byte $00,$30
m_2_8431:
    .word d_tilemap_stage_node_2
m_2_8433:
    .byte $09
d_stage_map_node_3:
m_2_8434:
    .byte $00,$60
m_2_8436:
    .word d_tilemap_stage_node_3
m_2_8438:
    .byte $0A
d_stage_map_node_4:
m_2_8439:
    .byte $30,$60
m_2_843B:
    .word d_tilemap_stage_node_4
m_2_843D:
    .byte $0D
d_stage_map_node_5:
m_2_843E:
    .byte $30,$30
m_2_8440:
    .word d_tilemap_stage_node_5
m_2_8442:
    .byte $0C
d_stage_map_node_6:
m_2_8443:
    .byte $30,$00
m_2_8445:
    .word d_tilemap_stage_node_6
m_2_8447:
    .byte $0B
d_tbl_ending_star_init:
m_6_B115:
    .byte $20,$80,$40,$50
m_6_B119:
    .byte $50,$B0,$60,$A0
m_6_B11D:
    .byte $70,$60,$90,$C0
m_6_B121:
    .byte $A0,$C0,$B0,$40
d_tbl_objB09_pattern:
m_6_B30D:
    .word $0000
m_6_B30F:
    .word $4040
m_6_B311:
    .word $8080
m_6_B313:
    .word $4040
d_tbl_ending_twinkle_init:
m_6_B376:
    .byte $60,$20,$40,$28
m_6_B37A:
    .byte $20,$30,$70,$34
m_6_B37E:
    .byte $10,$50,$20,$70
m_6_B382:
    .byte $10,$A0,$30,$C8
m_6_B386:
    .byte $50,$D8,$78,$D0
d_text_b06_B3EC:
m_6_B3EC:
    .byte $50,$28
m_6_B3EE:
    .byte $50,$41,$53,$53,$57,$4F,$52,$44
m_6_B3F6:
    .byte $FF
d_text_b06_B3F7:
m_6_B3F7:
    .byte $38,$48
d_text_b06_B3F9:
m_6_B3F9:
    .byte $45,$4E,$54,$52,$59,$3E,$50,$55,$53,$48,$00,$53,$45,$4C,$45,$43,$54,$00,$4B,$45,$59,$FF
d_text_b06_B840:
m_6_B840:
    .byte $50,$28
m_6_B842:
    .byte $43,$4F,$52,$52,$45,$43,$54
m_6_B849:
    .byte $FF
d_text_b06_B84A:
m_6_B84A:
    .byte $50,$28
m_6_B84C:
    .byte $57,$52,$4F,$4E,$47
m_6_B851:
    .byte $FF
d_pw_key:
m_99_15195:
    .byte $CD,$F2,$51,$18,$10,$3A,$85,$C3,$83,$5F,$EB,$3E,$FF,$16,$00,$01,$08,$08,$CD,$7E,$52,$D1,$E1,$C1,$C9,$F5,$CD,$A3,$4F,$CD,$95,$50,$F1,$10,$F6,$C9,$C5,$E5,$D5,$CD,$7B,$50,$01,$08,$08,$3A,$38,$C1,$CD,$47,$4E,$D1
d_password_keyword_ptrs:
m_6_B8A0:
    .word d_keyword_00
m_6_B8A2:
    .word d_keyword_01
m_6_B8A4:
    .word d_keyword_02
m_6_B8A6:
    .word d_keyword_03
m_6_B8A8:
    .word d_keyword_04
m_6_B8AA:
    .word d_keyword_05
m_6_B8AC:
    .word d_keyword_06
m_6_B8AE:
    .word d_keyword_07
m_6_B8B0:
    .word d_keyword_08
m_6_B8B2:
    .word d_keyword_09
m_6_B8B4:
    .word d_keyword_10
m_6_B8B6:
    .word d_keyword_11
m_6_B8B8:
    .word d_keyword_12
m_6_B8BA:
    .word d_keyword_13
m_6_B8BC:
    .word d_keyword_14
m_6_B8BE:
    .word d_keyword_15
m_6_B8C0:
    .word d_keyword_16
d_keyword_16:
m_6_B8C2:
    .byte $53,$55,$50,$45,$52,$42,$41,$4C,$4C,$00
d_text_b06_BA87:
m_6_BA87:
    .byte $40,$28
m_6_BA89:
    .byte $49,$54,$45,$4D,$40,$49,$4E,$46,$4F,$52,$4D,$41,$54,$49,$4F,$4E
m_6_BA99:
    .byte $FF
d_tbl_item_info_pos:
m_6_BB11:
    .byte $38,$1A,$38,$00,$23,$00,$38,$5A
m_6_BB19:
    .byte $23,$00,$38,$00,$38,$00,$38,$00
m_6_BB21:
    .byte $4D,$1A,$4D,$42,$4D,$6A,$4D,$00
m_6_BB29:
    .byte $38,$00,$38,$43,$23,$00,$38,$83
m_6_BB31:
    .byte $38,$93,$38,$A3,$38,$B3,$38,$C3
m_6_BB39:
    .byte $38,$D3,$62,$83,$62,$93,$62,$A3
m_6_BB41:
    .byte $62,$B3,$62,$C3,$62,$D3,$4D,$93
m_6_BB49:
    .byte $4D,$A3,$4D,$B3,$4D,$C3,$4D,$D3
m_6_BB51:
    .byte $4D,$00,$4D,$00,$4D,$00,$62,$23
m_6_BB59:
    .byte $62,$33,$62,$43,$62,$53,$62,$63
m_6_BB61:
    .byte $62,$00,$62,$00,$62,$00,$62,$00
d_tbl_item_icon:
m_1_7B97:
    .byte $08,$09,$0A,$0B,$0C,$0D,$10,$11,$12,$13,$14,$15,$16,$17,$18,$19
m_1_7BA7:
    .byte $1A,$1B,$00,$00,$16,$17,$18,$19,$1A,$00
d_tilemap_message_window:
m_6_BD3E:
    .byte $00,$00,$00,$00,$00,$00,$00,$01,$02,$03,$04,$05,$06,$07,$08,$09
m_6_BD4E:
    .byte $0A,$0B,$00,$00,$00,$00,$0C,$0D,$0E,$0F,$10,$11,$12,$00,$13,$14
m_6_BD5E:
    .byte $15,$16,$17,$18,$00,$19,$1A,$1B,$1C,$1D,$1E,$1F,$20,$21,$22,$23
m_6_BD6E:
    .byte $00,$45,$24,$25,$26,$27,$28,$29,$2A,$2B,$2C,$2D,$2E,$2F,$30,$00
m_6_BD7E:
    .byte $00,$46,$31,$32,$33,$34,$35,$36,$37,$38,$39,$3A,$3B,$3C,$3D,$00
m_6_BD8E:
    .byte $00,$00,$00,$00,$00,$00,$00,$3E,$3F,$40,$41,$42,$43,$44,$00,$00
d_tbl_dictionary_ptr:
m_6_BD9E:
    .word d_dictionary_text_00
m_6_BDA0:
    .word d_dictionary_text_01
m_6_BDA2:
    .word d_dictionary_text_02
m_6_BDA4:
    .word d_dictionary_text_03
m_6_BDA6:
    .word d_dictionary_text_04
m_6_BDA8:
    .word d_dictionary_text_05
m_6_BDAA:
    .word d_dictionary_text_06
m_6_BDAC:
    .word d_dictionary_text_07
m_6_BDAE:
    .word d_dictionary_text_08
m_6_BDB0:
    .word d_dictionary_text_09
m_6_BDB2:
    .word d_dictionary_text_10
m_6_BDB4:
    .word d_dictionary_text_11
m_6_BDB6:
    .word d_dictionary_text_12
m_6_BDB8:
    .word d_dictionary_text_13
m_6_BDBA:
    .word d_dictionary_text_14
m_6_BDBC:
    .word d_dictionary_text_15
m_6_BDBE:
    .word d_dictionary_text_16
m_6_BDC0:
    .word d_dictionary_text_17
m_6_BDC2:
    .word d_dictionary_text_18
d_dictionary_text_00:
m_6_BDC4:
    .byte $35,$62,$34,$32,$55,$64
m_6_BDCA:
    .byte $FF
d_dictionary_text_01:
m_6_BDCB:
    .byte $52,$5D
m_6_BDCD:
    .byte $FF
d_dictionary_text_02:
m_6_BDCE:
    .byte $59,$31,$4D,$62,$37
m_6_BDD3:
    .byte $FF
d_dictionary_text_03:
m_6_BDD4:
    .byte $48,$C1,$5C,$43,$34,$58,$CC,$64
m_6_BDDC:
    .byte $FF
d_dictionary_text_04:
m_6_BDDD:
    .byte $5C,$3F,$34,$3B,$64
m_6_BDE2:
    .byte $FF
d_dictionary_text_05:
m_6_BDE3:
    .byte $48,$C2,$5C,$42,$45
m_6_BDE8:
    .byte $FF
d_dictionary_text_06:
m_6_BDE9:
    .byte $31,$59,$44,$38,$59,$49,$62,$44,$57,$4E,$3D,$5D,$65
m_6_BDF6:
    .byte $FF
d_dictionary_text_07:
m_6_BDF7:
    .byte $3A,$30,$64,$34,$54,$36,$44,$3A,$31,$65
m_6_BE01:
    .byte $FF
d_dictionary_text_08:
m_6_BE02:
    .byte $45,$4E,$5B,$57,$39,$4F,$44,$3A,$31,$65
m_6_BE0C:
    .byte $FF
d_dictionary_text_09:
m_6_BE0D:
    .byte $43,$39,$5A,$42,$62
m_6_BE12:
    .byte $FF
d_dictionary_text_10:
m_6_BE13:
    .byte $4A,$3F,$62,$57
m_6_BE17:
    .byte $FF
d_dictionary_text_11:
m_6_BE18:
    .byte $46,$4E
m_6_BE1A:
    .byte $FF
d_dictionary_text_12:
m_6_BE1B:
    .byte $3F,$51,$45,$49
m_6_BE1F:
    .byte $FF
d_dictionary_text_13:
m_6_BE20:
    .byte $48,$C2,$5C,$52,$41,$42,$31,$58
m_6_BE28:
    .byte $FF
d_dictionary_text_14:
m_6_BE29:
    .byte $44,$56,$64
m_6_BE2C:
    .byte $FF
d_dictionary_text_15:
m_6_BE2D:
    .byte $C1,$5C,$43,$34,$58,$CC,$64
m_6_BE34:
    .byte $FF
d_dictionary_text_16:
m_6_BE35:
    .byte $39,$48,$3A,$36
m_6_BE39:
    .byte $FF
d_dictionary_text_17:
m_6_BE3A:
    .byte $4F,$36,$62
m_6_BE3D:
    .byte $FF
d_dictionary_text_18:
m_6_BE3E:
    .byte $4A,$41,$55,$32
m_6_BE42:
    .byte $FF
d_tbl_message_ptr:
m_6_BE43:
    .word d_message_text_00
m_6_BE45:
    .word d_message_text_01
m_6_BE47:
    .word d_message_text_02
m_6_BE49:
    .word d_message_text_03
m_6_BE4B:
    .word $0000
m_6_BE4D:
    .word $0000
m_6_BE4F:
    .word $0000
m_6_BE51:
    .word $0000
m_6_BE53:
    .word d_message_text_08
m_6_BE55:
    .word d_message_text_09
m_6_BE57:
    .word $0000
m_6_BE59:
    .word $0000
m_6_BE5B:
    .word $0000
m_6_BE5D:
    .word $0000
m_6_BE5F:
    .word $0000
m_6_BE61:
    .word $0000
m_6_BE63:
    .word d_message_text_16
m_6_BE65:
    .word $0000
m_6_BE67:
    .word $0000
m_6_BE69:
    .word $0000
m_6_BE6B:
    .word $0000
m_6_BE6D:
    .word $0000
m_6_BE6F:
    .word $0000
m_6_BE71:
    .word $0000
m_6_BE73:
    .word d_message_text_24
m_6_BE75:
    .word $0000
m_6_BE77:
    .word $0000
m_6_BE79:
    .word $0000
m_6_BE7B:
    .word $0000
m_6_BE7D:
    .word $0000
m_6_BE7F:
    .word $0000
m_6_BE81:
    .word $0000
m_6_BE83:
    .word d_message_text_32
m_6_BE85:
    .word d_message_text_33
m_6_BE87:
    .word $0000
m_6_BE89:
    .word $0000
m_6_BE8B:
    .word $0000
m_6_BE8D:
    .word $0000
m_6_BE8F:
    .word $0000
m_6_BE91:
    .word $0000
m_6_BE93:
    .word d_message_text_40
m_6_BE95:
    .word $0000
m_6_BE97:
    .word $0000
m_6_BE99:
    .word $0000
m_6_BE9B:
    .word $0000
m_6_BE9D:
    .word $0000
m_6_BE9F:
    .word $0000
m_6_BEA1:
    .word $0000
d_message_text_00:
m_6_BEA3:
    .byte $C0,$96,$C3,$7F,$89,$9B,$C4,$96,$C5,$7F,$C6
m_6_BEAE:
    .byte $FF
d_message_text_08:
m_6_BEAF:
    .byte $C0,$97,$C3,$7F,$8A,$9B,$C4,$97,$C5,$7F,$C6
m_6_BEBA:
    .byte $FF
d_message_text_16:
m_6_BEBB:
    .byte $C0,$98,$C3,$7F,$8B,$9B,$C4,$98,$C5,$7F,$C6
m_6_BEC6:
    .byte $FF
d_message_text_24:
m_6_BEC7:
    .byte $C0,$99,$C3,$7F,$8C,$9B,$C4,$99,$C5,$7F,$C6
m_6_BED2:
    .byte $FF
d_message_text_32:
m_6_BED3:
    .byte $C0,$9A,$C3,$7F,$8A,$9B,$C4,$9A,$C5,$7F,$C6
m_6_BEDE:
    .byte $FF
d_message_text_40:
m_6_BEDF:
    .byte $C0,$8D,$9B,$43,$3F,$3F,$35,$32,$3F,$51,$45,$49,$64,$7F,$39,$39
m_6_BEEF:
    .byte $5A,$48,$3F,$4E,$35,$62,$31,$41,$41,$D2,$42,$62,$3C,$65,$7F,$C7
m_6_BEFF:
    .byte $FF
d_message_text_01:
m_6_BF00:
    .byte $C0,$88,$CD,$7F,$CE,$39,$48,$CB,$5C,$39,$33,$3F,$43,$39,$5A,$42
m_6_BF10:
    .byte $62,$CA,$7F,$C8
m_6_BF14:
    .byte $FF
d_message_text_02:
m_6_BF15:
    .byte $C0,$CF,$C1,$48,$7F,$44,$4E,$33,$43,$34,$44,$3B,$62,$C2,$35,$62
m_6_BF25:
    .byte $D2,$45,$7F,$44,$57,$4E,$3C,$65,$C7
m_6_BF2E:
    .byte $FF
d_message_text_03:
m_6_BF2F:
    .byte $C0,$88,$CD,$7F,$CE,$D0,$48,$CB,$48,$43,$39,$5A,$42,$62,$CA,$7F
m_6_BF3F:
    .byte $C8
m_6_BF40:
    .byte $FF
d_message_text_09:
m_6_BF41:
    .byte $C0,$89,$CD,$7F,$CE,$D0,$5C,$D1,$45,$4E,$35,$62,$57,$44,$3A,$31
m_6_BF51:
    .byte $65,$7F,$9B,$48,$C1,$35,$62,$30,$58,$49,$3C,$62,$42,$62,$3C,$65
m_6_BF61:
    .byte $FF
d_message_text_33:
m_6_BF62:
    .byte $C0,$8C,$48,$3D,$35,$31,$35,$56,$3A,$36,$49,$64,$86,$7F,$43,$87
m_6_BF72:
    .byte $5C,$32,$4E,$37,$41,$35,$31,$39,$44,$3A,$44,$38,$59,$49,$62,$3C
m_6_BF82:
    .byte $3C,$7F,$51,$4E,$3D,$5D,$65,$C7
m_6_BF8A:
    .byte $FF
m_6_BF8B:
    .res 117
d_text_b09_BD9D:
m_9_BD9D:
    .byte $28,$28
m_9_BD9F:
    .byte $50,$4F,$57,$45,$52,$40,$55,$50
m_9_BDA7:
    .byte $FF
d_text_b09_BDA8:
m_9_BDA8:
    .byte $3C
m_9_BDA9:
    .byte $FF
d_tbl_powerup_price:
m_9_BE90:
    .byte $00,$08,$10,$18,$20,$20,$28,$24
d_text_b09_BE6A:
m_9_BE6A:
    .byte $31
m_9_BE6B:
    .byte $FF
d_text_b09_BE6C:
m_9_BE6C:
    .byte $55,$50
m_9_BE6E:
    .byte $FF
d_tilemap_area_map_1:
m_9_B658:
    .byte $02,$80,$66,$67,$7A,$02,$A8
m_9_B65F:
    .byte $02,$80,$68,$69,$7A,$02,$A8
m_9_B666:
    .byte $02,$A4,$6A,$6B,$7A,$02,$A8
m_9_B66D:
    .byte $02,$6C,$A0,$6D,$7B,$81,$A8
m_9_B674:
    .byte $02,$6E,$6F,$70,$7C,$01,$A8
m_9_B67B:
    .byte $02,$89,$71,$98,$7A,$01,$A8
m_9_B682:
    .byte $72,$03,$73,$74,$7D,$88,$AB
m_9_B689:
    .byte $75,$80,$76,$77,$7A,$01,$A8
m_9_B690:
    .byte $02,$80,$68,$69,$7A,$01,$A8
m_9_B697:
    .byte $02,$80,$68,$69,$7A,$02,$A8
m_9_B69E:
    .byte $02,$80,$95,$96,$7A,$02,$A8
m_9_B6A5:
    .byte $02,$80,$78,$79,$7A,$02,$A8
d_tilemap_area_map_2:
m_9_B6AC:
    .byte $02,$80,$5A,$5B,$7A,$02,$A8
m_9_B6B3:
    .byte $02,$80,$68,$69,$A7,$81,$A8
m_9_B6BA:
    .byte $02,$03,$5C,$69,$7A,$01,$A8
m_9_B6C1:
    .byte $02,$80,$5D,$5E,$62,$01,$A8
m_9_B6C8:
    .byte $9C,$80,$68,$69,$63,$01,$A8
m_9_B6CF:
    .byte $5F,$80,$68,$69,$63,$01,$A9
m_9_B6D6:
    .byte $02,$80,$68,$69,$9F,$01,$A8
m_9_B6DD:
    .byte $60,$80,$68,$69,$7A,$01,$A8
m_9_B6E4:
    .byte $61,$80,$68,$69,$7A,$01,$AA
m_9_B6EB:
    .byte $72,$80,$68,$69,$64,$65,$AB
m_9_B6F2:
    .byte $0B,$80,$95,$96,$7A,$02,$A9
m_9_B6F9:
    .byte $02,$80,$78,$79,$7A,$02,$A8
d_tilemap_area_map_3:
m_9_B700:
    .byte $02,$80,$5A,$5B,$7A,$01,$A8
m_9_B707:
    .byte $02,$80,$68,$69,$7A,$01,$A8
m_9_B70E:
    .byte $02,$87,$4C,$A2,$56,$01,$A8
m_9_B715:
    .byte $02,$0A,$4D,$79,$7A,$01,$A8
m_9_B71C:
    .byte $02,$80,$4E,$65,$A1,$02,$A8
m_9_B723:
    .byte $84,$89,$4F,$69,$7A,$01,$AB
m_9_B72A:
    .byte $50,$9B,$68,$69,$64,$57,$AB
m_9_B731:
    .byte $51,$87,$52,$53,$7A,$01,$A8
m_9_B738:
    .byte $02,$0A,$54,$55,$7A,$01,$A8
m_9_B73F:
    .byte $02,$80,$68,$69,$7A,$01,$A8
m_9_B746:
    .byte $02,$80,$95,$96,$58,$59,$A8
m_9_B74D:
    .byte $02,$80,$78,$79,$7A,$01,$A8
d_tilemap_area_map_4:
m_9_B754:
    .byte $02,$80,$2F,$30,$43,$9D,$A8
m_9_B75B:
    .byte $02,$80,$2F,$69,$7A,$01,$A8
m_9_B762:
    .byte $A3,$05,$31,$32,$56,$01,$A8
m_9_B769:
    .byte $08,$89,$33,$34,$44,$45,$AB
m_9_B770:
    .byte $02,$80,$68,$35,$46,$01,$A8
m_9_B777:
    .byte $02,$80,$68,$36,$47,$01,$A8
m_9_B77E:
    .byte $37,$38,$39,$35,$46,$01,$A8
m_9_B785:
    .byte $3A,$3B,$3C,$3D,$48,$49,$AA
m_9_B78C:
    .byte $02,$86,$3C,$3E,$46,$4A,$A8
m_9_B793:
    .byte $3F,$87,$40,$41,$9A,$88,$A8
m_9_B79A:
    .byte $85,$42,$90,$91,$4B,$09,$A8
m_9_B7A1:
    .byte $02,$80,$2F,$79,$7A,$01,$A8
d_tilemap_area_map_5:
m_9_B7A8:
    .byte $02,$06,$1F,$79,$7A,$01,$A8
m_9_B7AF:
    .byte $02,$87,$20,$99,$21,$22,$A8
m_9_B7B6:
    .byte $02,$0A,$23,$24,$25,$26,$A8
m_9_B7BD:
    .byte $6C,$65,$27,$28,$9E,$29,$A8
m_9_B7C4:
    .byte $02,$80,$68,$69,$7A,$01,$A8
m_9_B7CB:
    .byte $82,$2A,$68,$69,$7A,$01,$AB
m_9_B7D2:
    .byte $2B,$2C,$68,$69,$7A,$01,$A8
m_9_B7D9:
    .byte $75,$2A,$2D,$2E,$7A,$01,$A8
m_9_B7E0:
    .byte $A5,$07,$68,$69,$7A,$01,$A8
m_9_B7E7:
    .byte $02,$80,$68,$36,$21,$0B,$A8
m_9_B7EE:
    .byte $02,$80,$95,$94,$46,$02,$A8
m_9_B7F5:
    .byte $02,$80,$78,$79,$7A,$01,$A8
d_tilemap_area_map_6:
m_9_B7FC:
    .byte $0B,$0C,$0D,$5B,$7A,$01,$A9
m_9_B803:
    .byte $0E,$0F,$10,$11,$7A,$01,$A8
m_9_B80A:
    .byte $02,$12,$5D,$A6,$7A,$01,$A8
m_9_B811:
    .byte $04,$72,$13,$14,$47,$01,$A8
m_9_B818:
    .byte $15,$16,$17,$18,$46,$01,$A8
m_9_B81F:
    .byte $19,$97,$68,$69,$7A,$01,$A8
m_9_B826:
    .byte $02,$80,$68,$69,$7A,$01,$A8
m_9_B82D:
    .byte $02,$80,$68,$69,$7A,$01,$A8
m_9_B834:
    .byte $02,$80,$68,$69,$7A,$01,$A8
m_9_B83B:
    .byte $02,$80,$68,$1A,$1C,$1D,$A8
m_9_B842:
    .byte $02,$80,$92,$93,$63,$1E,$A8
m_9_B849:
    .byte $83,$1B,$78,$79,$7A,$01,$A8
m_9_B850:
    .res 48
d_tilemap_stage_node_1:
m_9_B018:
    .byte $08,$01,$02,$03,$02,$04
m_9_B01E:
    .byte $09,$16,$2B,$20,$20,$21
m_9_B024:
    .byte $0A,$16,$37,$2D,$16,$27
m_9_B02A:
    .byte $0B,$16,$40,$41,$29,$2A
m_9_B030:
    .byte $09,$16,$50,$51,$18,$19
m_9_B036:
    .byte $0C,$1A,$1B,$1B,$1A,$1C
d_tilemap_stage_node_2:
m_9_B03C:
    .byte $02,$01,$03,$01,$02,$04
m_9_B042:
    .byte $20,$20,$20,$20,$20,$21
m_9_B048:
    .byte $28,$16,$16,$16,$16,$27
m_9_B04E:
    .byte $29,$30,$42,$43,$29,$2A
m_9_B054:
    .byte $18,$2F,$52,$53,$18,$19
m_9_B05A:
    .byte $1A,$1B,$2E,$38,$1B,$1C
d_tilemap_stage_node_3:
m_9_B060:
    .byte $01,$01,$02,$03,$01,$0F
m_9_B066:
    .byte $20,$20,$20,$35,$16,$12
m_9_B06C:
    .byte $16,$16,$31,$3B,$16,$10
m_9_B072:
    .byte $29,$30,$44,$45,$16,$13
m_9_B078:
    .byte $18,$2F,$54,$55,$16,$12
m_9_B07E:
    .byte $1A,$1B,$1D,$1E,$1A,$13
d_tilemap_stage_node_6:
m_9_B084:
    .byte $0B,$17,$26,$17,$17,$1F
m_9_B08A:
    .byte $09,$16,$4A,$4B,$3A,$2A
m_9_B090:
    .byte $0A,$16,$5A,$5B,$39,$19
m_9_B096:
    .byte $0C,$16,$31,$3B,$16,$24
m_9_B09C:
    .byte $0B,$16,$33,$23,$23,$25
m_9_B0A2:
    .byte $0D,$05,$06,$07,$05,$15
d_tilemap_stage_node_5:
m_9_B0A8:
    .byte $26,$17,$36,$2C,$26,$1F
m_9_B0AE:
    .byte $29,$29,$48,$49,$3A,$2A
m_9_B0B4:
    .byte $18,$18,$58,$59,$39,$19
m_9_B0BA:
    .byte $28,$16,$16,$16,$16,$24
m_9_B0C0:
    .byte $23,$23,$23,$23,$23,$25
m_9_B0C6:
    .byte $0E,$05,$06,$05,$07,$15
d_tilemap_stage_node_4:
m_9_B0CC:
    .byte $17,$26,$34,$3E,$26,$12
m_9_B0D2:
    .byte $29,$29,$46,$47,$16,$12
m_9_B0D8:
    .byte $18,$18,$56,$57,$16,$10
m_9_B0DE:
    .byte $16,$16,$32,$3C,$16,$11
m_9_B0E4:
    .byte $23,$23,$23,$3D,$16,$12
m_9_B0EA:
    .byte $0E,$06,$07,$05,$06,$14
d_keyword_00:
m_6_B8D4:
    .byte $4B,$49,$4E,$4F,$4F,$4F,$49,$48,$49,$54,$4F,$44,$41,$4E,$45,$00
d_keyword_01:
m_6_B8F3:
    .byte $48,$41,$4E,$45,$59,$4F,$4B,$41,$47,$41,$59,$41,$4B,$45,$00
d_keyword_02:
m_6_B908:
    .byte $55,$4C,$54,$52,$41,$42,$4F,$58,$00
d_keyword_03:
m_6_B917:
    .byte $54,$55,$52,$42,$4F,$00
d_keyword_04:
m_6_B923:
    .byte $4D,$45,$54,$41,$4C,$53,$4C,$41,$56,$45,$00
d_keyword_05:
m_6_B934:
    .byte $48,$4F,$49,$48,$4F,$49,$48,$4F,$49,$4E,$4F,$48,$4F,$49,$00
d_keyword_06:
m_6_B949:
    .byte $46,$55,$4C,$4C,$49,$54,$45,$4D,$44,$41,$59,$4F,$4F,$4E,$00
d_keyword_07:
m_6_B960:
    .byte $47,$41,$4F,$4F,$4F,$4F,$4F,$4F,$4F,$4F,$4F,$4F,$48,$00
d_keyword_08:
m_6_B979:
    .byte $45,$4E,$44,$44,$45,$4D,$4F,$47,$41,$4D,$49,$54,$41,$49,$4E,$41
m_6_B989:
    .byte $00
d_keyword_09:
m_6_B9A6:
    .byte $61,$61,$61,$61,$61,$00
d_keyword_10:
m_6_B9BC:
    .byte $4B,$4F,$4B,$4F,$57,$41,$44,$4F,$4B,$4F,$00
d_keyword_11:
m_6_B9D2:
    .byte $4E,$41,$4E,$44,$41,$4E,$41,$4E,$44,$41,$4E,$41,$4E,$44,$41,$00
d_keyword_12:
m_6_B9E8:
    .byte $41,$55,$54,$4F,$53,$48,$4F,$54,$00
d_keyword_13:
m_6_B9FC:
    .byte $49,$4C,$4F,$56,$45,$48,$49,$4E,$4F,$54,$4F,$52,$49,$00
d_keyword_14:
m_6_BA10:
    .byte $44,$4F,$4B,$4F,$44,$45,$4D,$4F,$4D,$41,$50,$00
d_keyword_15:
m_6_BA27:
    .byte $48,$41,$59,$41,$4D,$45,$00
