; tools/z80to6280.py가 만든 파일이므로 직접 고치지 말 것.
.setcpu "huc6280"
.include "zregs.inc"
.export z_player_update
.export z_weapon_update
.export z_enemy_shot_apply_shapes
.export z_enemy_shot_sprites_to_sat
.export z_enemyA_apply_shapes
.export z_enemyA_sprites_to_sat
.export z_collision_all
.export z_rank_update
.export z_spawn_update
.export z_boss_update
.export z_enemyA_update_all
.export z_enemy_shot_update_all
.export z_enemyB_update_all
.export z_enemyB_draw_all
.export z_item_update_all
.export z_column_wrap_check
.export z_player_shots_update_motion
.export z_player_shots_release_and_draw
.export z_enemyA_update_slots
.export z_play_latch_destroy_freeze_requests
.export z_area_info_lookup
.export z_area_info_store
.export z_autospawn_timers_reset
.export z_reset_d413_d439
.export z_clear_item_timers
.export z_clear_sat_buffer
.export z_set_default_scroll_speed
.export z_player_init_at_current_pos
.export z_player_init_from_restart_point
.export z_area_objects_reset
.export z_stage_spawn_init
.export z_reset_spawn_indices
.segment "ZCODE"
z_add_hl_a:
; 0:40A4 add  a,l
    clc
    adc zL0
; 0:40A5 ld   l,a
    sta zL0
; 0:40A6 ret  nc
    bcs r1
    clc
    rts
r1:
; 0:40A7 inc  h
    inc zH0
; 0:40A8 ret
    sec
    rts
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
    rts
z_terrain_solid_at:
; 0:48FB call screen_to_ring_addr
    jsr z_screen_to_ring_addr
; 0:48FE ld   e,(hl)
    lda (zHL0)
    sta zE0
; 0:48FF ld d,hi(0C900h)
    ldx #>$2700
    stx zD0
; 0:4901 ld   a,(de)
    lda (zDE0)
; 0:4902 ld   d,a
    sta zD0
; 0:4903 rrca
    lsr a
; 0:4904 ld   a,e
    lda zE0
; 0:4905 ret
    rts
z_objA_upd_34:
; 1:68EA ld   a,(g_boss_appearing)
    lda $3D09
; 1:68ED and  a
; 1:68EE ld   b,002h
    php
    ldx #$02
    stx zB0
    plp
; 1:68F0 jr   z,L_68F3
    beq z_L_68F3
; 1:68F2 inc  b
    inc zB0
z_L_68F3:
; 1:68F3 ld   (ix+074h),b
    ldy #$74
    lda zB0
    sta (zIX),y
; 1:68F6 ret
    rts
z_objA_init_2C:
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
    bne r3
    jsr sound_request
r3:
; 1:69F2 ret
    rts
z_objA_upd_2C:
; 1:6A4E dec  (ix+011h)
    ldy #$11
    lda (zIX),y
    dec a
    sta (zIX),y
; 1:6A51 ret  nz
    beq r4
    rts
r4:
; 1:6A52 ld   a,(ix+001h)
    ldy #$01
    lda (zIX),y
; 1:6A55 cp   003h
    cmp #$03
; 1:6A57 jp   nc,obj_free
    bcs z_obj_free
; 1:6A5A res  7,(ix+010h)
    ldy #$10
    lda (zIX),y
    and #$7F
    sta (zIX),y
; 1:6A5E inc  (ix+010h)
    lda (zIX),y
    inc a
    sta (zIX),y
; 1:6A61 ld   a,(g_D400)
    lda $3D00
; 1:6A64 and  a
; 1:6A65 ld   a,003h
    php
    lda #$03
    plp
; 1:6A67 jr   z,L_6A6B
    beq z_L_6A6B
; 1:6A69 ld   a,00ch
    lda #$0C
z_L_6A6B:
; 1:6A6B ld   (ix+011h),a
    ldy #$11
    sta (zIX),y
; 1:6A6E inc  (ix+001h)
    ldy #$01
    lda (zIX),y
    inc a
    sta (zIX),y
; 1:6A71 ret
    rts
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
z_obj_free_hl:
; 1:6A86 ld   (hl),000h
    cla
    sta (zHL0)
; 1:6A88 set  5,l
    smb5 zL0
; 1:6A8A ld   a,(hl)
    lda (zHL0)
; 1:6A8B and  a
; 1:6A8C ret  z
    bne r5
    rts
r5:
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
z_objA_upd_3A:
; 1:6B0D dec  (ix+011h)
    ldy #$11
    lda (zIX),y
    dec a
    sta (zIX),y
; 1:6B10 ret  nz
    beq r6
    rts
r6:
; 1:6B11 ld   (ix+062h),001h
    ldy #$62
    lda #$01
    sta (zIX),y
; 1:6B15 jp   obj_turn_into_explosion
    jmp z_obj_turn_into_explosion
z_object_a_alloc:
; 1:6D62 xor  a
    cla
; 1:6D63 ld   b,a
    sta zB0
z_object_a_alloc_with_param:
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
    bne r7
    rts
r7:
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
    sax
    lda #$E0
    sta (zHL0)
    sax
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
    tax
    lda t_1_6E7E_b,x
    sax
    asl a
    tay
    lda t_1_6E7E,y
    sta zFar
    lda t_1_6E7E+1,y
    sta zFar+1
    sax
    jmp far_call
z_obj_load_motion_template:
; 1:7071 ld   bc,0000bh
    ldx #<($000B)
    stx zC0
    stz zB0
; 1:7074 push ix
    ldx zIX+1
    phx
    ldx zIX
    phx
; 1:7076 pop  de
    plx
    stx zE0
    plx
    stx zD0
; 1:7077 ld   a,e
    lda zE0
; 1:7078 add  a,007h
    clc
    adc #$07
; 1:707A ld   e,a
    sta zE0
; 1:707B ldir
    sax
    jsr n_ldir0
    sax
; 1:707D ret
    rts
z_neg_vx:
; 1:7097 ld   a,00ah
    lda #$0A
; 1:7099 jr   L_70A1
    bra z_L_70A1
z_neg_ay:
; 1:709B ld   a,00dh
    lda #$0D
; 1:709D jr   L_70A1
    bra z_L_70A1
z_neg_ax:
; 1:709F ld   a,00fh
    lda #$0F
z_L_70A1:
; 1:70A1 push ix
    ldx zIX+1
    phx
    ldx zIX
    phx
; 1:70A3 pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 1:70A4 call add_hl_a
    jsr z_add_hl_a
; 1:70A7 ld   d,(hl)
    lda (zHL0)
    sta zD0
; 1:70A8 dec  hl
    ldx zL0
    bne m8
    dec zH0
m8:
    dec zL0
; 1:70A9 ld   e,(hl)
    lda (zHL0)
    sta zE0
; 1:70AA call neg_de
    jsr z_neg_de
; 1:70AD ld   (hl),e
    sax
    lda zE0
    sta (zHL0)
    sax
; 1:70AE inc  hl
    inc zL0
    bne m9
    inc zH0
m9:
; 1:70AF ld   (hl),d
    sax
    lda zD0
    sta (zHL0)
    sax
; 1:70B0 ret
    rts
z_anim_two_frames:
; 1:70EF inc  (ix+060h)
    ldy #$60
    lda (zIX),y
    inc a
    sta (zIX),y
; 1:70F2 ld   a,(ix+060h)
    lda (zIX),y
; 1:70F5 and  c
    and zC0
; 1:70F6 jr   z,L_70F9
    bne j10
    clc
    bra z_L_70F9
j10:
; 1:70F8 inc  b
    inc zB0
    clc
z_L_70F9:
; 1:70F9 ld   (ix+010h),b
    ldy #$10
    sax
    lda zB0
    sta (zIX),y
    sax
; 1:70FC ret
    rts
z_scroll_follow_y:
; 1:710D ld   a,(g_scroll_delta)
    lda $2488
; 1:7110 add  a,(ix+003h)
    ldy #$03
    clc
    adc (zIX),y
; 1:7113 ld   (ix+003h),a
    sta (zIX),y
; 1:7116 ret
    rts
z_free_if_near_after_column_change:
; 1:7117 ld   a,(g_column_change_timer)
    lda $25C8
; 1:711A dec  a
    dec a
; 1:711B cp   020h
    cmp #$20
; 1:711D ret  nc
    bcc r11
    rts
r11:
; 1:711E ld   bc,04020h
    ldx #<($4020)
    stx zC0
    ldx #>($4020)
    stx zB0
z_free_if_within_bc:
; 1:7121 call abs_dy_player
    jsr z_abs_dy_player
; 1:7124 cp   b
    cmp zB0
; 1:7125 ret  nc
    bcc r12
    rts
r12:
; 1:7126 call abs_dx_player
    jsr z_abs_dx_player
; 1:7129 cp   c
    cmp zC0
; 1:712A ret  nc
    bcc r13
    rts
r13:
; 1:712B jp   obj_free
    jmp z_obj_free
z_aim_velocity_at_point:
; 1:7169 ld   (g_scratch),a
    sta $3F00
; 1:716C ld   a,b
    lda zB0
; 1:716D ld   (0e80bh),a
    sta $3F0B
; 1:7170 ld   a,c
    lda zC0
; 1:7171 ld   (0e80ah),a
    sta $3F0A
; 1:7174 ld   d,(ix+005h)
    ldy #$05
    lda (zIX),y
    sta zD0
; 1:7177 ld   e,(ix+003h)
    ldy #$03
    lda (zIX),y
    sta zE0
; 1:717A call calc_aim_angle_to_point
    jsr z_calc_aim_angle_to_point
; 1:717D call aim_velocity_from_angle
    jsr z_aim_velocity_from_angle
; 1:7180 call set_vx
    jsr z_set_vx
; 1:7183 ex   de,hl
    ldx zL0
    ldy zE0
    stx zE0
    sty zL0
    ldx zH0
    ldy zD0
    stx zD0
    sty zH0
; 1:7184 jp   set_vy
    jmp z_set_vy
z_aim_velocity_at_player:
; 1:7187 call calc_aimed_velocity_with_speed
    jsr z_calc_aimed_velocity_with_speed
; 1:718A call set_vx
    jsr z_set_vx
; 1:718D ex   de,hl
    ldx zL0
    ldy zE0
    stx zE0
    sty zL0
    ldx zH0
    ldy zD0
    stx zD0
    sty zH0
; 1:718E jp   set_vy
    jmp z_set_vy
z_spawn_obj_b_kind_none:
; 1:73BC ret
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
    stx zB0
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
z_obj_b_upd_none:
; 1:75A6 ret
    rts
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
z_L_75D1:
; 1:75D1 dec  l
    dec zL0
; 1:75D2 dec  l
    dec zL0
; 1:75D3 dec  l
    dec zL0
z_L_75D4:
; 1:75D4 ld   (hl),000h
    sax
    cla
    sta (zHL0)
    sax
; 1:75D6 set  5,l
; 1:75D8 ret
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
    jsr vdp_copy_rect_wrap_sy_x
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
    jmp vdp_copy_rect_wrap_dy_x
z_obj_b_part_copy_page1_transparent:
; 1:7699 exx
; 1:769A call obj_b_part_read_copy_params
    jsr z_obj_b_part_read_copy_params_x
; 1:769D ld   a,048h
    lda #$48
; 1:769F jp   vdp_copy_logical_wrap_dy
    smb0 zXP
    jmp vdp_copy_logical_wrap_dy_x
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
    jsr vdp_copy_rect_wrap_dy_x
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
    jmp vdp_fill_rect_wrap_dy_x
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
    bcc r14
    rmb0 zXP
    rts
r14:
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
z_enemy_fire_at_obj:
; 1:7807 ld   c,(ix+003h)
    ldy #$03
    lda (zIX),y
    sta zC0
; 1:780A ld   b,(ix+005h)
    ldy #$05
    lda (zIX),y
    sta zB0
; 1:780D ld   a,(ix+000h)
    lda (zIX)
; 1:7810 ld   (0e80fh),a
    sta $3F0F
; 1:7813 push af
    pha
    php
; 1:7814 xor  a
    cla
; 1:7815 jr   L_7818
    bra z_L_7818
z_enemy_fire_params:
; 1:7817 push af
    pha
    php
z_L_7818:
; 1:7818 ld   (g_scratch),a
    sta $3F00
; 1:781B pop  af
    ply
    pla
; 1:781C ld   (0e801h),bc
    ldx zC0
    stx $3F01
    ldx zB0
    stx $3F01+1
; 1:7820 ld   (0e805h),hl
    ldx zL0
    stx $3F05
    ldx zH0
    stx $3F05+1
; 1:7823 ld   (0e807h),de
    ldx zE0
    stx $3F07
    ldx zD0
    stx $3F07+1
; 1:7827 ld   h,a
    sta zH0
; 1:7828 ld   a,(g_shot_near_ok)
    lda $3D1A
; 1:782B and  a
; 1:782C jr   nz,L_783D
    bne z_L_783D
; 1:782E ld   d,b
    ldx zB0
    stx zD0
; 1:782F ld   e,c
    ldx zC0
    stx zE0
; 1:7830 call player_manhattan_distance
    jsr z_player_manhattan_distance
; 1:7833 ld   a,d
    lda zD0
; 1:7834 cp   030h
    cmp #$30
; 1:7836 jp   nc,L_783D
    bcs z_L_783D
; 1:7839 ld   a,e
    lda zE0
; 1:783A cp   030h
    cmp #$30
; 1:783C ret  c
    bcs r15
    rts
r15:
z_L_783D:
; 1:783D push ix
    ldx zIX+1
    phx
    ldx zIX
    phx
; 1:783F call enemy_shot_spawn
    jsr z_enemy_shot_spawn
; 1:7842 pop  ix
    plx
    stx zIX
    plx
    stx zIX+1
; 1:7844 ret
    rts
z_shot1_setup_given_velocity:
; 1:78D5 ret
    rts
z_shot2_setup_aimed:
; 1:78D6 call calc_aimed_velocity
    jsr z_calc_aimed_velocity
; 1:78D9 call set_vx
    jsr z_set_vx
; 1:78DC ex   de,hl
    ldx zL0
    ldy zE0
    stx zE0
    sty zL0
    ldx zH0
    ldy zD0
    stx zD0
    sty zH0
; 1:78DD jp   set_vy
    bra z_set_vy
z_shot3_setup_wall_pass_area13:
; 1:78E0 ld   a,(g_area)
    lda $2580
; 1:78E3 cp   013h
    cmp #$13
; 1:78E5 ret  nz
    beq r16
    rts
r16:
; 1:78E6 ld   (ix+011h),001h
    ldy #$11
    lda #$01
    sta (zIX),y
; 1:78EA ret
    rts
z_objA_30_init_motion:
; 1:78EB ld   hl,tbl_motion_30
    ldx #<(d_tbl_motion_30)
    stx zL0
    ldx #>(d_tbl_motion_30)
    stx zH0
; 1:78EE call obj_load_motion_template
    jsr z_obj_load_motion_template
; 1:78F1 call cmp_player_x
    jsr z_cmp_player_x
; 1:78F4 jr   nc,L_78FD
    bcc z_L_78FD
; 1:78F6 neg
    eor #$FF
    inc a
; 1:78F8 ex   af,af'
    sta zA2
; 1:78F9 call neg_ax
    jsr z_neg_ax
; 1:78FC ex   af,af'
    ldx zA2
    sta zA2
    txa
z_L_78FD:
; 1:78FD cp   010h
    cmp #$10
; 1:78FF ret  nc
    bcc r17
    rts
r17:
; 1:7900 ld   (ix+00bh),000h
    ldy #$0B
    sax
    cla
    sta (zIX),y
    sax
; 1:7904 ret
    rts
z_set_vy:
; 1:792A ld   (ix+007h),e
    ldy #$07
    sax
    lda zE0
    sta (zIX),y
    sax
; 1:792D ld   (ix+008h),d
    ldy #$08
    sax
    lda zD0
    sta (zIX),y
    sax
; 1:7930 ret
    rts
z_set_vx:
; 1:7931 ld   (ix+009h),e
    ldy #$09
    sax
    lda zE0
    sta (zIX),y
    sax
; 1:7934 ld   (ix+00ah),d
    ldy #$0A
    sax
    lda zD0
    sta (zIX),y
    sax
; 1:7937 ret
    rts
z_item_fx_02_screen_clear:
; 1:7F04 ld   a,001h
    lda #$01
; 1:7F06 ld   (g_mass_destroy_req),a
    sta $24B8
; 1:7F09 ret
    rts
z_item_fx_0D_scroll_stop:
; 1:7F0A call item_count_inc
    jsr z_item_count_inc
; 1:7F0D ld   (hl),05ah
    lda #$5A
    sta (zHL0)
; 1:7F0F ld   a,(g_snd_save_lock)
    lda $22F2
; 1:7F12 or   a
; 1:7F13 ret  nz
    beq r18
    rts
r18:
; 1:7F14 ld   a,04ch
    lda #$4C
; 1:7F16 jp   sound_request_filtered
    jmp sound_request_filtered
z_item_fx_03_invincible:
; 1:7F19 xor  a
    cla
; 1:7F1A ld   (g_ram_timer),a
    sta $2660
; 1:7F1D jr   item_fx_set_timer_13
    bra z_item_fx_set_timer_13
z_item_fx_05_ram_invincible:
; 1:7F1F xor  a
    cla
; 1:7F20 ld   (g_invincible_timer),a
    sta $2658
z_item_fx_set_timer_13:
; 1:7F23 call item_count_inc
    jsr z_item_count_inc
; 1:7F26 ld   (hl),00dh
    lda #$0D
    sta (zHL0)
; 1:7F28 ld   a,018h
    lda #$18
; 1:7F2A jp   sound_request_filtered
    jmp sound_request_filtered
z_item_fx_counter_01_0C:
; 1:7F2D call item_count_inc
    jsr z_item_count_inc
; 1:7F30 call c,noop_hook_item_counter
    bcc r19
    jsr z_noop_hook_item_counter
r19:
; 1:7F33 ld   a,018h
    lda #$18
; 1:7F35 jp   sound_request_filtered
    jmp sound_request_filtered
z_item_fx_0A_0B_map:
; 1:7F38 call item_count_inc
    jsr z_item_count_inc
; 1:7F3B ret  nc
    bcs r20
    rts
r20:
; 1:7F3C inc  hl
    inc zL0
    bne m21
    inc zH0
m21:
; 1:7F3D ld   a,(g_stage)
    lda $2581
; 1:7F40 ld   b,a
    sta zB0
; 1:7F41 call bit_mask_from_index
    jsr z_bit_mask_from_index
; 1:7F44 or   (hl)
    ora (zHL0)
; 1:7F45 ld   (hl),a
    sta (zHL0)
; 1:7F46 ld   a,018h
    lda #$18
; 1:7F48 jp   sound_request_filtered
    jmp sound_request_filtered
z_item_fx_0E_warp_ticket:
; 1:7F4B call item_count_inc
    jsr z_item_count_inc
; 1:7F4E ld   a,018h
    lda #$18
; 1:7F50 jp   sound_request_filtered
    jmp sound_request_filtered
z_item_fx_count_only:
; 1:7F53 call item_count_inc
    jsr z_item_count_inc
; 1:7F56 ld   a,018h
    lda #$18
; 1:7F58 jp   sound_request_filtered
    jmp sound_request_filtered
z_item_fx_04_shot_power:
; 1:7FA1 call item_count_inc
    jsr z_item_count_inc
; 1:7FA4 ld   a,018h
    lda #$18
; 1:7FA6 call sound_request_filtered
    jsr sound_request_filtered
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
z_objB_upd_01:
; 2:801B call objB_flush_pending_parts
    jsr z_objB_flush_pending_parts
; 2:801E ret  c
    bcc r22
    rts
r22:
; 2:801F ld   bc,04038h
    ldx #<($4038)
    stx zC0
    ldx #>($4038)
    stx zB0
; 2:8022 jp   objB_mask_sprites_in_rect
    jmp z_objB_mask_sprites_in_rect
z_objB_upd_03:
; 2:8025 call objB_flush_pending_parts
    jsr z_objB_flush_pending_parts
; 2:8028 ret  c
    bcc r23
    rts
r23:
; 2:8029 ld   a,(ix+001h)
    ldy #$01
    lda (zIX),y
; 2:802C call jump_inline_table
    asl a
    tax
    jmp (t_2_802C,x)
z_objB_upd_02:
; 2:8037 call objB_flush_pending_parts
    jsr z_objB_flush_pending_parts
; 2:803A ret  c
    bcc r24
    rts
r24:
; 2:803B ld   a,(ix+001h)
    ldy #$01
    lda (zIX),y
; 2:803E call jump_inline_table
    asl a
    tax
    jmp (t_2_803E,x)
z_objB_door_key_boss_room:
; 2:8049 ld   hl,g_item_boss_door_keys
    ldx #<($268C)
    stx zL0
    ldx #>($268C)
    stx zH0
; 2:804C jr   objB_door_wait_item
    bra z_objB_door_wait_item
z_objB_door_key_c8bc:
; 2:804E ld   hl,g_item_door3_keys
    ldx #<($26BC)
    stx zL0
    ldx #>($26BC)
    stx zH0
; 2:8051 jr   objB_door_wait_item
    bra z_objB_door_wait_item
z_objB_door_key_c8a4:
; 2:8053 ld   hl,g_item_door2_keys
    ldx #<($26A4)
    stx zL0
    ldx #>($26A4)
    stx zH0
z_objB_door_wait_item:
; 2:8056 ld   a,(g_stage)
    lda $2581
; 2:8059 dec  a
    dec a
; 2:805A add  a,a
    asl a
; 2:805B add  a,a
    asl a
; 2:805C call add_hl_a
    jsr z_add_hl_a
; 2:805F ld   a,(hl)
    lda (zHL0)
; 2:8060 or   a
; 2:8061 ret  z
    bne r25
    rts
r25:
; 2:8062 jr   L_809E
    bra z_L_809E
z_objB_door_open_anim:
; 2:8064 ld   a,(ix+046h)
    ldy #$46
    lda (zIX),y
; 2:8067 or   a
; 2:8068 ret  nz
    beq r26
    rts
r26:
; 2:8069 ld   (ix+046h),040h
    lda #$40
    sta (zIX),y
; 2:806D ld   (ix+028h),00bh
    ldy #$28
    lda #$0B
    sta (zIX),y
; 2:8071 inc  (ix+02ch)
    ldy #$2C
    lda (zIX),y
    inc a
    sta (zIX),y
; 2:8074 inc  (ix+02ch)
    lda (zIX),y
    inc a
    sta (zIX),y
; 2:8077 dec  (ix+02ah)
    ldy #$2A
    lda (zIX),y
    dec a
    sta (zIX),y
; 2:807A ld   a,(ix+02ah)
    lda (zIX),y
; 2:807D cp   004h
    cmp #$04
; 2:807F jr   z,L_809E
    beq z_L_809E
; 2:8081 ld   a,(ix+02ch)
    ldy #$2C
    lda (zIX),y
; 2:8084 cp   003h
    cmp #$03
; 2:8086 ret  nz
    beq r27
    rts
r27:
; 2:8087 ld   a,023h
    lda #$23
; 2:8089 jp   sound_request_filtered
    jmp sound_request_filtered
z_objB_door_clear_terrain:
; 2:808C ld   bc,00205h
    ldx #<($0205)
    stx zC0
    ldx #>($0205)
    stx zB0
; 2:808F call obj_b_get_pos_de
    jsr z_obj_b_get_pos_de
; 2:8092 ld   a,d
    lda zD0
; 2:8093 add  a,008h
    clc
    adc #$08
; 2:8095 ld   d,a
    sta zD0
; 2:8096 ld   a,e
    lda zE0
; 2:8097 add  a,0e0h
    clc
    adc #$E0
; 2:8099 ld   e,a
    sta zE0
; 2:809A xor  a
    cla
; 2:809B call ring_fill_tile_rect
    jsr z_ring_fill_tile_rect
z_L_809E:
; 2:809E inc  (ix+001h)
    ldy #$01
    lda (zIX),y
    inc a
    sta (zIX),y
; 2:80A1 ret
    rts
z_objB_door_st3_mask_sprites:
; 2:80A2 ld   bc,02020h
    ldx #<($2020)
    stx zC0
    ldx #>($2020)
    stx zB0
; 2:80A5 jr   objB_mask_sprites_in_rect
    jmp z_objB_mask_sprites_in_rect
z_objB_upd_04:
; 2:80A7 call objB_flush_pending_parts
    jsr z_objB_flush_pending_parts
; 2:80AA ret  c
    bcc r28
    rts
r28:
; 2:80AB ld   a,(ix+001h)
    ldy #$01
    lda (zIX),y
; 2:80AE call jump_inline_table
    asl a
    tax
    jmp (t_2_80AE,x)
z_objB_boss_door_st3_enter:
; 2:80B9 ld   bc,02020h
    ldx #<($2020)
    stx zC0
    ldx #>($2020)
    stx zB0
; 2:80BC call objB_mask_sprites_in_rect
    jsr z_objB_mask_sprites_in_rect
; 2:80BF ld   a,(g_player_state)
    lda $2600
; 2:80C2 cp   002h
    cmp #$02
; 2:80C4 ret  z
    bne r29
    rts
r29:
; 2:80C5 ld   de,0ffe0h
    ldx #<($FFE0)
    stx zE0
    ldx #>($FFE0)
    stx zD0
; 2:80C8 call player_in_rect_of_obj
    jsr z_player_in_rect_of_obj
; 2:80CB ret  nc
    bcs r30
    rts
r30:
; 2:80CC call gate_warp
    jsr z_gate_warp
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
z_objB_upd_05:
; 2:80F3 call objB_flush_pending_parts
    jsr z_objB_flush_pending_parts
; 2:80F6 ld   a,(ix+001h)
    ldy #$01
    lda (zIX),y
; 2:80F9 or   a
; 2:80FA jr   nz,L_8115
    bne z_L_8115
; 2:80FC ld   de,0ffd8h
    ldx #<($FFD8)
    stx zE0
    ldx #>($FFD8)
    stx zD0
; 2:80FF call player_in_rect_of_obj
    jsr z_player_in_rect_of_obj
; 2:8102 ret  nc
    bcs r31
    rts
r31:
; 2:8103 inc  (ix+001h)
    ldy #$01
    lda (zIX),y
    inc a
    sta (zIX),y
; 2:8106 ld   (ix+006h),03ch
    ldy #$06
    lda #$3C
    sta (zIX),y
; 2:810A call screen_disable
    jsr screen_disable
; 2:810D call clear_timed_item_effects
    jsr z_clear_timed_item_effects
; 2:8110 ld   a,055h
    lda #$55
; 2:8112 jp   sound_request_filtered
    jmp sound_request_filtered
z_L_8115:
; 2:8115 dec  (ix+006h)
    ldy #$06
    lda (zIX),y
    dec a
    sta (zIX),y
; 2:8118 ret  nz
    beq r32
    rts
r32:
; 2:8119 jp   gate_warp
    jmp z_gate_warp
z_objB_mask_sprites_in_rect:
; 2:811C call obj_b_get_pos_de
    jsr z_obj_b_get_pos_de
; 2:811F ld   a,e
    lda zE0
; 2:8120 sub  030h
    sec
    sbc #$30
; 2:8122 ld   e,a
    sta zE0
; 2:8123 jp   L_812D
    bra z_L_812D
z_L_812D:
; 2:812D ld   a,020h
    lda #$20
; 2:812F add  a,e
    clc
    adc zE0
; 2:8130 ld   e,a
    sta zE0
; 2:8131 ld   a,002h
    lda #$02
; 2:8133 ld   (g_sprite_mask_timer),a
    sta $25BE
; 2:8136 ld   hl,g_sprite_attrs
    ldx #<($3E00)
    stx zL0
    ldx #>($3E00)
    stx zH0
z_L_8139:
; 2:8139 call mask_sprite_lines_in_rect
    jsr z_mask_sprite_lines_in_rect
; 2:813C inc  l
    inc zL0
; 2:813D inc  l
    inc zL0
; 2:813E inc  l
    inc zL0
; 2:813F inc  l
    inc zL0
; 2:8140 ld   a,l
    lda zL0
; 2:8141 and  07fh
    and #$7F
; 2:8143 jr   nz,L_8139
    bne z_L_8139
; 2:8145 ret
    rts
z_objB_init_05:
; 2:81AA call obj_b_init_slot
    jsr z_obj_b_init_slot
; 2:81AD ld   (ix+046h),080h
    ldy #$46
    lda #$80
    sta (zIX),y
; 2:81B1 ld   de,objB_part_rec_82BE
    ldx #<(d_objB_part_rec_82BE)
    stx zE0
    ldx #>(d_objB_part_rec_82BE)
    stx zD0
; 2:81B4 call obj_b_load_part
    jsr z_obj_b_load_part
; 2:81B7 ld   de,objB_part_rec_82D3
    ldx #<(d_objB_part_rec_82D3)
    stx zE0
    ldx #>(d_objB_part_rec_82D3)
    stx zD0
; 2:81BA call obj_b_load_next_part
    jsr z_obj_b_load_next_part
; 2:81BD call obj_b_load_next_part
    jsr z_obj_b_load_next_part
; 2:81C0 call obj_b_list_terminate
    jsr z_obj_b_list_terminate
; 2:81C3 ld   hl,tbl_objB_place
    ldx #<(d_tbl_objB_place)
    stx zL0
    ldx #>(d_tbl_objB_place)
    stx zH0
; 2:81C6 call object_b_place_by_param
    jsr z_object_b_place_by_param
; 2:81C9 ld   a,(g_spawn_param)
    lda $2906
; 2:81CC ld   (ix+014h),a
    ldy #$14
    sta (zIX),y
; 2:81CF ld   a,(ix+005h)
    ldy #$05
    lda (zIX),y
; 2:81D2 sub  010h
    sec
    sbc #$10
; 2:81D4 ld   (ix+005h),a
    sta (zIX),y
; 2:81D7 ld   a,(ix+003h)
    ldy #$03
    lda (zIX),y
; 2:81DA add  a,024h
    clc
    adc #$24
; 2:81DC ld   (ix+003h),a
    sta (zIX),y
; 2:81DF ld   (ix+016h),040h
    ldy #$16
    lda #$40
    sta (zIX),y
; 2:81E3 ld   (ix+015h),010h
    ldy #$15
    lda #$10
    sta (zIX),y
; 2:81E7 ret
    rts
z_objB_init_04:
; 2:81E8 call obj_b_init_slot
    jsr z_obj_b_init_slot
; 2:81EB ld   de,objB_part_rec_82CC
    ldx #<(d_objB_part_rec_82CC)
    stx zE0
    ldx #>(d_objB_part_rec_82CC)
    stx zD0
; 2:81EE call obj_b_load_part
    jsr z_obj_b_load_part
; 2:81F1 ld   de,objB_part_rec_82D3
    ldx #<(d_objB_part_rec_82D3)
    stx zE0
    ldx #>(d_objB_part_rec_82D3)
    stx zD0
; 2:81F4 call obj_b_load_next_part
    jsr z_obj_b_load_next_part
; 2:81F7 ld   de,objB_part_rec_82CC
    ldx #<(d_objB_part_rec_82CC)
    stx zE0
    ldx #>(d_objB_part_rec_82CC)
    stx zD0
; 2:81FA call obj_b_load_next_part
    jsr z_obj_b_load_next_part
; 2:81FD call obj_b_list_terminate
    jsr z_obj_b_list_terminate
; 2:8200 ld   a,(ix+022h)
    ldy #$22
    lda (zIX),y
; 2:8203 sub  007h
    sec
    sbc #$07
; 2:8205 ld   (ix+022h),a
    sta (zIX),y
; 2:8208 ld   hl,tbl_objB_place
    ldx #<(d_tbl_objB_place)
    stx zL0
    ldx #>(d_tbl_objB_place)
    stx zH0
; 2:820B call object_b_place_by_param
    jsr z_object_b_place_by_param
; 2:820E ld   a,(ix+032h)
    ldy #$32
    lda (zIX),y
; 2:8211 add  a,005h
    clc
    adc #$05
; 2:8213 ld   (ix+032h),a
    sta (zIX),y
; 2:8216 ld   (ix+036h),0b0h
    ldy #$36
    lda #$B0
    sta (zIX),y
; 2:821A ld   (ix+035h),0a0h
    ldy #$35
    lda #$A0
    sta (zIX),y
; 2:821E ld   (ix+046h),0a0h
    ldy #$46
    lda #$A0
    sta (zIX),y
; 2:8222 ld   a,(g_spawn_param)
    lda $2906
; 2:8225 ld   (ix+014h),a
    ldy #$14
    sta (zIX),y
; 2:8228 ld   (ix+016h),040h
    ldy #$16
    lda #$40
    sta (zIX),y
; 2:822C ld   (ix+015h),020h
    ldy #$15
    lda #$20
    sta (zIX),y
; 2:8230 ret
    rts
z_objB_init_01:
; 2:8231 call obj_b_init_slot
    jsr z_obj_b_init_slot
; 2:8234 ld   (ix+046h),080h
    ldy #$46
    lda #$80
    sta (zIX),y
; 2:8238 ld   de,objB_part_rec_82C5
    ldx #<(d_objB_part_rec_82C5)
    stx zE0
    ldx #>(d_objB_part_rec_82C5)
    stx zD0
; 2:823B call obj_b_load_part
    jsr z_obj_b_load_part
; 2:823E call obj_b_list_terminate
    jsr z_obj_b_list_terminate
; 2:8241 ld   hl,tbl_objB_place
    ldx #<(d_tbl_objB_place)
    stx zL0
    ldx #>(d_tbl_objB_place)
    stx zH0
; 2:8244 jp   object_b_place_by_param
    bra z_object_b_place_by_param
z_objB_init_02:
; 2:8247 call obj_b_init_slot
    jsr z_obj_b_init_slot
; 2:824A ld   (ix+046h),080h
    ldy #$46
    lda #$80
    sta (zIX),y
; 2:824E ld   de,objB_part_rec_82CC
    ldx #<(d_objB_part_rec_82CC)
    stx zE0
    ldx #>(d_objB_part_rec_82CC)
    stx zD0
; 2:8251 call obj_b_load_part
    jsr z_obj_b_load_part
; 2:8254 ld   de,objB_part_rec_82D3
    ldx #<(d_objB_part_rec_82D3)
    stx zE0
    ldx #>(d_objB_part_rec_82D3)
    stx zD0
; 2:8257 call obj_b_load_next_part
    jsr z_obj_b_load_next_part
; 2:825A call obj_b_list_terminate
    jsr z_obj_b_list_terminate
; 2:825D ld   hl,tbl_objB_place
    ldx #<(d_tbl_objB_place)
    stx zL0
    ldx #>(d_tbl_objB_place)
    stx zH0
; 2:8260 jr   object_b_place_by_param
    bra z_object_b_place_by_param
z_object_b_place_by_param:
; 2:8262 ld   a,(g_spawn_param)
    lda $2906
; 2:8265 add  a,a
    asl a
; 2:8266 ld   e,a
    sta zE0
; 2:8267 ld   d,000h
    stz zD0
; 2:8269 add  hl,de
    clc
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
; 2:826A ld   a,(hl)
    lda (zHL0)
; 2:826B inc  hl
    inc zL0
    bne m33
    inc zH0
m33:
; 2:826C ld   b,(hl)
    sax
    lda (zHL0)
    sta zB0
    sax
; 2:826D ld   (ix+005h),b
    ldy #$05
    sax
    lda zB0
    sta (zIX),y
    sax
; 2:8270 call tile16_index_to_sheet_xy
    jsr z_tile16_index_to_sheet_xy
; 2:8273 ld   (ix+026h),d
    ldy #$26
    lda zD0
    sta (zIX),y
; 2:8276 ld   (ix+025h),e
    ldy #$25
    lda zE0
    sta (zIX),y
; 2:8279 ld   (ix+02eh),0ffh
    ldy #$2E
    lda #$FF
    sta (zIX),y
; 2:827D ret
    rts
z_player_st5_reset:
; 2:869A xor  a
    cla
; 2:869B ld   (g_player_state),a
    sta $2600
; 2:869E ret
    rts
z_player_st0_walk:
; 2:86A5 ld   a,(g_input_pressed)
    lda $2306
; 2:86A8 and  020h
    and #$20
; 2:86AA jr   z,L_86B5
    beq z_L_86B5
; 2:86AC ld   hl,00001h
    ldx #<($0001)
    stx zL0
    stz zH0
; 2:86AF call player_set_state
    jsr z_player_set_state
; 2:86B2 jp   player_jump_st0_takeoff
    jmp z_player_jump_st0_takeoff
z_L_86B5:
; 2:86B5 call player_read_direction
    jsr z_player_read_direction
; 2:86B8 ld   hl,tbl_walk_speed_ptr
    ldx #<(d_tbl_walk_speed_ptr)
    stx zL0
    ldx #>(d_tbl_walk_speed_ptr)
    stx zH0
; 2:86BB ld   a,(g_ram_timer)
    lda $2660
; 2:86BE or   a
; 2:86BF ld   a,003h
    php
    lda #$03
    plp
; 2:86C1 jr   nz,L_86C6
    bne z_L_86C6
; 2:86C3 ld   a,(g_item_speed_lv)
    lda $2650
z_L_86C6:
; 2:86C6 call read_word_table_hl
    jsr z_read_word_table_hl
; 2:86C9 call player_set_velocity_from_dir
    jsr z_player_set_velocity_from_dir
; 2:86CC call player_integrate_position
    jsr z_player_integrate_position
; 2:86CF call player_terrain_collide
    jsr z_player_terrain_collide
; 2:86D2 call cond_player_drawn_in
    jsr z_cond_player_drawn_in
; 2:86D5 jp   z,player_enter_drawn_in
    bne *+5
    jmp z_player_enter_drawn_in
; 2:86D8 ld   a,(g_scroll_freeze)
    lda $2384
; 2:86DB or   a
; 2:86DC jr   z,L_86EF
    beq z_L_86EF
; 2:86DE ld   a,(g_player_dir)
    lda $2604
; 2:86E1 or   a
; 2:86E2 jr   nz,L_86EF
    bne z_L_86EF
; 2:86E4 ld   a,004h
    lda #$04
; 2:86E6 ld   (g_player_anim_frame),a
    sta $261C
; 2:86E9 ld   a,002h
    lda #$02
; 2:86EB ld   (g_player_anim_timer),a
    sta $2618
; 2:86EE ret
    rts
z_L_86EF:
; 2:86EF ld   hl,anim_walk
    ldx #<(d_anim_walk)
    stx zL0
    ldx #>(d_anim_walk)
    stx zH0
; 2:86F2 ld   c,005h
    ldx #$05
    stx zC0
; 2:86F4 call player_anim_tick
    jsr z_player_anim_tick
; 2:86F7 ld   a,(g_player_terrain)
    lda $262E
; 2:86FA and  0f0h
    and #$F0
; 2:86FC cp   028h
    cmp #$28
; 2:86FE jr   z,L_8703
    beq z_L_8703
; 2:8700 cp   020h
    cmp #$20
; 2:8702 ret  nz
    beq r34
    rts
r34:
z_L_8703:
; 2:8703 ld   hl,00004h
    ldx #<($0004)
    stx zL0
    stz zH0
; 2:8706 jp   player_set_state
    jmp z_player_set_state
z_player_st4_swim:
; 2:8709 ld   a,(g_input_pressed)
    lda $2306
; 2:870C and  020h
    and #$20
; 2:870E jr   z,L_8720
    beq z_L_8720
; 2:8710 ld   a,(g_player_terrain)
    lda $262E
; 2:8713 cp   028h
    cmp #$28
; 2:8715 jr   z,L_8720
    beq z_L_8720
; 2:8717 ld   hl,00001h
    ldx #<($0001)
    stx zL0
    stz zH0
; 2:871A call player_set_state
    jsr z_player_set_state
; 2:871D jp   player_jump_st0_takeoff
    bra z_player_jump_st0_takeoff
z_L_8720:
; 2:8720 call player_read_direction
    jsr z_player_read_direction
; 2:8723 ld   hl,tbl_speed_lv0
    ldx #<(d_tbl_speed_lv0)
    stx zL0
    ldx #>(d_tbl_speed_lv0)
    stx zH0
; 2:8726 ld   a,(g_player_terrain)
    lda $262E
; 2:8729 and  00fh
    and #$0F
; 2:872B cp   008h
    cmp #$08
; 2:872D jr   z,L_8740
    beq z_L_8740
; 2:872F ld   hl,tbl_walk_speed_ptr
    ldx #<(d_tbl_walk_speed_ptr)
    stx zL0
    ldx #>(d_tbl_walk_speed_ptr)
    stx zH0
; 2:8732 ld   a,(g_ram_timer)
    lda $2660
; 2:8735 or   a
; 2:8736 ld   a,003h
    php
    lda #$03
    plp
; 2:8738 jr   nz,L_873D
    bne z_L_873D
; 2:873A ld   a,(g_item_speed_lv)
    lda $2650
z_L_873D:
; 2:873D call read_word_table_hl
    jsr z_read_word_table_hl
z_L_8740:
; 2:8740 call player_set_velocity_from_dir
    jsr z_player_set_velocity_from_dir
; 2:8743 call player_integrate_position
    jsr z_player_integrate_position
; 2:8746 call player_terrain_collide
    jsr z_player_terrain_collide
; 2:8749 ld   hl,anim_swim
    ldx #<(d_anim_swim)
    stx zL0
    ldx #>(d_anim_swim)
    stx zH0
; 2:874C ld   c,005h
    ldx #$05
    stx zC0
; 2:874E call player_anim_tick
    jsr z_player_anim_tick
; 2:8751 ld   a,(g_player_terrain)
    lda $262E
; 2:8754 xor  028h
    eor #$28
; 2:8756 and  0f0h
    and #$F0
; 2:8758 ret  z
    bne r35
    rts
r35:
; 2:8759 ld   hl,00000h
    stz zL0
    stz zH0
; 2:875C jp   player_set_state
    jmp z_player_set_state
z_player_st1_jump:
; 2:875F ld   a,(g_player_step)
    lda $2601
; 2:8762 call jump_inline_table
    asl a
    tax
    jmp (t_2_8762,x)
z_player_jump_st0_takeoff:
; 2:876D call player_jump_cancel_on_attr_bit1
    jsr z_player_jump_cancel_on_attr_bit1
; 2:8770 ld   a,00bh
    lda #$0B
; 2:8772 call sound_request
    jsr sound_request
; 2:8775 call player_read_direction
    jsr z_player_read_direction
; 2:8778 ld   hl,tbl_jump_velocity
    ldx #<(d_tbl_jump_velocity)
    stx zL0
    ldx #>(d_tbl_jump_velocity)
    stx zH0
; 2:877B call player_load_jump_velocity
    jsr z_player_load_jump_velocity
; 2:877E ld   a,004h
    lda #$04
; 2:8780 ld   (g_player_anim_frame),a
    sta $261C
; 2:8783 xor  a
    cla
; 2:8784 ld   (g_player_anim_index),a
    sta $261A
; 2:8787 inc  a
    inc a
; 2:8788 ld   (g_player_anim_timer),a
    sta $2618
; 2:878B call player_next_substate
    jsr z_player_next_substate
z_player_jump_st1_airborne:
; 2:878E call player_add_scroll_to_y
    jsr z_player_add_scroll_to_y
; 2:8791 call player_anim_jump
    jsr z_player_anim_jump
; 2:8794 call player_apply_jump_gravity
    jsr z_player_apply_jump_gravity
; 2:8797 call player_terrain_collide
    jsr z_player_terrain_collide
; 2:879A ld   a,(g_player_height)
    lda $260D
; 2:879D or   a
; 2:879E ret  p
    bmi r36
    rts
r36:
; 2:879F call cond_player_drawn_in
    jsr z_cond_player_drawn_in
; 2:87A2 jp   z,player_enter_drawn_in
    bne *+5
    jmp z_player_enter_drawn_in
; 2:87A5 call player_clear_jump_height
    jsr z_player_clear_jump_height
; 2:87A8 jr   player_next_substate
    bra z_player_next_substate
z_player_jump_st2_touchdown:
; 2:87AA call player_add_scroll_to_y
    jsr z_player_add_scroll_to_y
; 2:87AD ld   a,001h
    lda #$01
; 2:87AF ld   (g_player_delay),a
    sta $2603
; 2:87B2 call player_integrate_position
    jsr z_player_integrate_position
; 2:87B5 call player_terrain_collide
    jsr z_player_terrain_collide
; 2:87B8 jr   player_next_substate
    bra z_player_next_substate
z_player_jump_st3_land_result:
; 2:87BA call player_add_scroll_to_y
    jsr z_player_add_scroll_to_y
; 2:87BD ld   a,001h
    lda #$01
; 2:87BF ld   (g_player_anim_timer),a
    sta $2618
; 2:87C2 ld   a,001h
    lda #$01
; 2:87C4 ld   (g_player_anim_index),a
    sta $261A
; 2:87C7 call player_integrate_position
    jsr z_player_integrate_position
; 2:87CA call player_terrain_collide
    jsr z_player_terrain_collide
; 2:87CD ld   a,(g_player_stuck)
    lda $264B
; 2:87D0 or   a
; 2:87D1 jr   nz,L_87F4
    bne z_L_87F4
; 2:87D3 ld   a,(g_player_terrain)
    lda $262E
; 2:87D6 cp   028h
    cmp #$28
; 2:87D8 jr   z,L_87E9
    beq z_L_87E9
; 2:87DA cp   020h
    cmp #$20
; 2:87DC jr   z,L_87E9
    beq z_L_87E9
; 2:87DE ld   a,00dh
    lda #$0D
; 2:87E0 call sound_request
    jsr sound_request
; 2:87E3 ld   hl,00000h
    stz zL0
    stz zH0
; 2:87E6 jp   player_set_state
    bra z_player_set_state
z_L_87E9:
; 2:87E9 ld   a,00ch
    lda #$0C
; 2:87EB call sound_request
    jsr sound_request
; 2:87EE ld   hl,00004h
    ldx #<($0004)
    stx zL0
    stz zH0
; 2:87F1 jp   player_set_state
    bra z_player_set_state
z_L_87F4:
; 2:87F4 ld   hl,00002h
    ldx #<($0002)
    stx zL0
    stz zH0
; 2:87F7 jp   player_set_state
    bra z_player_set_state
z_player_next_substate:
; 2:87FA ld   hl,g_player_step
    ldx #<($2601)
    stx zL0
    ldx #>($2601)
    stx zH0
; 2:87FD inc  (hl)
    lda (zHL0)
    inc a
    sta (zHL0)
; 2:87FE ret
    rts
z_player_set_state:
; 2:87FF ld   (g_player_state),hl
    ldx zL0
    stx $2600
    ldx zH0
    stx $2600+1
; 2:8802 ret
    rts
z_player_st2_death:
; 2:8803 ld   a,(g_player_step)
    lda $2601
; 2:8806 dec  a
    dec a
; 2:8807 jp   z,player_death_wait
    beq z_player_death_wait
; 2:880A xor  a
    cla
; 2:880B ld   (g_player_stuck),a
    sta $264B
; 2:880E call player_set_restart_after_death
    jsr z_player_set_restart_after_death
; 2:8811 xor  a
    cla
; 2:8812 ld   (g_snd_resume_req),a
    sta $22F1
; 2:8815 ld   (g_snd_save_lock),a
    sta $22F2
; 2:8818 ld   (g_player_anim_index),a
    sta $261A
; 2:881B inc  a
    inc a
; 2:881C ld   (g_player_anim_timer),a
    sta $2618
; 2:881F ld   a,05ah
    lda #$5A
; 2:8821 ld   (g_player_death_timer),a
    sta $2636
; 2:8824 call player_next_substate
    jsr z_player_next_substate
; 2:8827 ld   a,06ah
    lda #$6A
; 2:8829 jp   sound_request_filtered
    jmp sound_request_filtered
z_player_death_wait:
; 2:889E call player_anim_death
    jsr z_player_anim_death
; 2:88A1 ld   hl,g_player_death_timer
    ldx #<($2636)
    stx zL0
    ldx #>($2636)
    stx zH0
; 2:88A4 dec  (hl)
    lda (zHL0)
    dec a
    sta (zHL0)
; 2:88A5 ret  nz
    beq r37
    rts
r37:
; 2:88A6 xor  a
    cla
; 2:88A7 ld   (g_play_active),a
    sta $2363
; 2:88AA ret
    rts
z_player_enter_drawn_in:
; 2:88AD ld   a,001h
    lda #$01
; 2:88AF ld   (g_player_delay),a
    sta $2603
; 2:88B2 ld   (g_weapon_flag_c841),a
    sta $2641
; 2:88B5 ld   hl,00000h
    stz zL0
    stz zH0
; 2:88B8 ld   (g_player_vx),hl
    ldx zL0
    stx $2610
    ldx zH0
    stx $2610+1
; 2:88BB ld   l,003h
    ldx #$03
    stx zL0
; 2:88BD xor  a
    cla
; 2:88BE ld   (g_player_anim_index),a
    sta $261A
; 2:88C1 inc  a
    inc a
; 2:88C2 ld   (g_player_anim_timer),a
    sta $2618
; 2:88C5 call player_set_state
    jsr z_player_set_state
; 2:88C8 ret
    rts
z_player_st3_drawn_in:
; 2:88C9 ld   a,(g_player_step)
    lda $2601
; 2:88CC dec  a
    dec a
; 2:88CD jr   z,L_8906
    beq z_L_8906
; 2:88CF jp   p,L_894C
    bmi *+5
    jmp z_L_894C
; 2:88D2 call player_anim_drawn_in
    jsr z_player_anim_drawn_in
; 2:88D5 ld   hl,(g_player_vz)
    ldx $2614
    stx zL0
    ldx $2614+1
    stx zH0
; 2:88D8 ld   de,0fac0h
    ldx #<($FAC0)
    stx zE0
    ldx #>($FAC0)
    stx zD0
; 2:88DB call cp_hl_de
    jsr z_cp_hl_de
; 2:88DE jr   nc,L_88E1
    bcc z_L_88E1
; 2:88E0 ex   de,hl
    ldx zE0
    stx zL0
    ldx zD0
    stx zH0
z_L_88E1:
; 2:88E1 ld   (g_player_vz),hl
    ldx zL0
    stx $2614
    ldx zH0
    stx $2614+1
; 2:88E4 call player_apply_jump_gravity
    jsr z_player_apply_jump_gravity
; 2:88E7 call player_update_screen_pos
    jsr z_player_update_screen_pos
; 2:88EA ld   a,(g_player_draw_x)
    lda $2620
; 2:88ED ld   d,a
    sta zD0
; 2:88EE ld   a,(g_player_draw_y)
    lda $2621
; 2:88F1 ld   (g_player_drag_y),a
    sta $2622
; 2:88F4 cp   0f1h
    cmp #$F1
; 2:88F6 jp   nc,player_next_substate
    bcc *+5
    jmp z_player_next_substate
; 2:88F9 add  a,008h
    clc
    adc #$08
; 2:88FB ld   e,a
    sta zE0
; 2:88FC call terrain_solid_at
    jsr z_terrain_solid_at
; 2:88FF ld   a,d
    lda zD0
; 2:8900 cp   040h
    cmp #$40
; 2:8902 ret  z
    bne r38
    rts
r38:
; 2:8903 jp   player_next_substate
    jmp z_player_next_substate
z_L_8906:
; 2:8906 call player_apply_jump_gravity
    jsr z_player_apply_jump_gravity
; 2:8909 call player_update_screen_pos
    jsr z_player_update_screen_pos
; 2:890C ld   a,(g_player_drag_y)
    lda $2622
; 2:890F ld   d,a
    sta zD0
; 2:8910 ld   a,(g_player_draw_y)
    lda $2621
; 2:8913 sub  d
    sec
    sbc zD0
; 2:8914 cp   005h
    cmp #$05
; 2:8916 jr   nc,L_891C
    bcs z_L_891C
; 2:8918 ld   c,014h
    ldx #$14
    stx zC0
; 2:891A jr   L_893C
    bra z_L_893C
z_L_891C:
; 2:891C cp   00ah
    cmp #$0A
; 2:891E jr   nc,L_8924
    bcs z_L_8924
; 2:8920 ld   c,018h
    ldx #$18
    stx zC0
; 2:8922 jr   L_893C
    bra z_L_893C
z_L_8924:
; 2:8924 cp   00fh
    cmp #$0F
; 2:8926 jr   nc,L_892C
    bcs z_L_892C
; 2:8928 ld   c,01ch
    ldx #$1C
    stx zC0
; 2:892A jr   L_893C
    bra z_L_893C
z_L_892C:
; 2:892C ld   a,0f0h
    lda #$F0
; 2:892E ld   (g_player_draw_y),a
    sta $2621
; 2:8931 ld   a,002h
    lda #$02
; 2:8933 ld   (g_player_step),a
    sta $2601
; 2:8936 ld   a,00ah
    lda #$0A
; 2:8938 ld   (g_player_delay),a
    sta $2603
; 2:893B ret
    rts
z_L_893C:
; 2:893C ld   a,d
    lda zD0
; 2:893D ld   (g_player_draw_y),a
    sta $2621
; 2:8940 ld   a,(g_player_anim_frame)
    lda $261C
; 2:8943 and  07eh
    and #$7E
; 2:8945 cp   c
    cmp zC0
; 2:8946 ret  nc
    bcc r39
    rts
r39:
; 2:8947 ld   a,c
    lda zC0
; 2:8948 ld   (g_player_anim_frame),a
    sta $261C
; 2:894B ret
    rts
z_L_894C:
; 2:894C call player_delay_tick
    jsr z_player_delay_tick
; 2:894F ret  nz
    beq r40
    rts
r40:
; 2:8950 call player_save_return_record
    jsr z_player_save_return_record
; 2:8953 ld   a,000h
    cla
; 2:8955 call gate_warp_by_index
    jsr z_gate_warp_by_index
; 2:8958 ld   a,(g_stage)
    lda $2581
; 2:895B cp   008h
    cmp #$08
; 2:895D ld   hl,00000h
    stz zL0
    stz zH0
; 2:8960 jr   nz,L_8964
    bne z_L_8964
; 2:8962 inc  l
    inc zL0
; 2:8963 inc  l
    inc zL0
z_L_8964:
; 2:8964 jp   player_set_state
    jmp z_player_set_state
z_player_shot15_init_then_move:
; 2:91C2 ld   a,(ix+001h)
    ldy #$01
    lda (zIX),y
; 2:91C5 or   a
; 2:91C6 jr   nz,player_shot_move_xy
    bne z_player_shot_move_xy
; 2:91C8 ld   a,(g_weapon6_angle)
    lda $2648
; 2:91CB and  007h
    and #$07
; 2:91CD add  a,a
    asl a
; 2:91CE ld   de,tbl_shot6_speed
    ldx #<(d_tbl_shot6_speed)
    stx zE0
    ldx #>(d_tbl_shot6_speed)
    stx zD0
; 2:91D1 call read_word_table_de
    jsr z_read_word_table_de
; 2:91D4 ld   (ix+006h),e
    ldy #$06
    lda zE0
    sta (zIX),y
; 2:91D7 ld   (ix+007h),d
    ldy #$07
    lda zD0
    sta (zIX),y
; 2:91DA inc  hl
    inc zL0
    bne m41
    inc zH0
m41:
; 2:91DB ld   e,(hl)
    lda (zHL0)
    sta zE0
; 2:91DC inc  hl
    inc zL0
    bne m42
    inc zH0
m42:
; 2:91DD ld   d,(hl)
    lda (zHL0)
    sta zD0
; 2:91DE ld   (ix+008h),e
    ldy #$08
    lda zE0
    sta (zIX),y
; 2:91E1 ld   (ix+009h),d
    ldy #$09
    lda zD0
    sta (zIX),y
; 2:91E4 inc  (ix+001h)
    ldy #$01
    lda (zIX),y
    inc a
    sta (zIX),y
; 2:91E7 ret
    rmb0 zXP
    rts
z_player_shot_move_stop_vx_at_wall:
; 2:91E8 call player_shot_move_xy
    jsr z_player_shot_move_xy
; 2:91EB jr   L_921E
    jmp z_L_921E_x
z_player_shot_move_xy:
; 2:91ED exx
; 2:91EE push hl
    ldx zH1
    phx
    ldx zL1
    phx
; 2:91EF call player_shot_terrain_interact
    jsr z_player_shot_terrain_interact_x
; 2:91F2 pop  hl
    plx
    stx zL1
    plx
    stx zH1
; 2:91F3 inc  l
    inc zL1
; 2:91F4 inc  l
    inc zL1
; 2:91F5 inc  l
    inc zL1
; 2:91F6 inc  l
    inc zL1
; 2:91F7 ld   e,(hl)
    lda (zHL1)
    sta zE1
; 2:91F8 inc  l
    inc zL1
; 2:91F9 ld   d,(hl)
    lda (zHL1)
    sta zD1
; 2:91FA inc  l
    inc zL1
; 2:91FB inc  l
    inc zL1
; 2:91FC inc  l
    inc zL1
; 2:91FD ld   (0e804h),hl
    ldx zL1
    stx $3F04
    ldx zH1
    stx $3F04+1
; 2:9200 ld   (0e806h),de
    ldx zE1
    stx $3F06
    ldx zD1
    stx $3F06+1
; 2:9204 ld   c,(hl)
    lda (zHL1)
    sta zC1
; 2:9205 inc  l
    inc zL1
; 2:9206 ld   b,(hl)
    lda (zHL1)
    sta zB1
; 2:9207 ex   de,hl
    ldx zL1
    ldy zE1
    stx zE1
    sty zL1
    ldx zH1
    ldy zD1
    stx zD1
    sty zH1
; 2:9208 add  hl,bc
    clc
    lda zL1
    adc zC1
    sta zL1
    lda zH1
    adc zB1
    sta zH1
; 2:9209 ex   de,hl
    ldx zL1
    ldy zE1
    stx zE1
    sty zL1
    ldx zH1
    ldy zD1
    stx zD1
    sty zH1
; 2:920A dec  l
    dec zL1
; 2:920B dec  l
    dec zL1
; 2:920C dec  l
    dec zL1
; 2:920D dec  l
    dec zL1
; 2:920E ld   (hl),d
    lda zD1
    sta (zHL1)
; 2:920F dec  l
    dec zL1
; 2:9210 ld   (hl),e
    lda zE1
    sta (zHL1)
; 2:9211 dec  l
    dec zL1
; 2:9212 dec  l
    dec zL1
; 2:9213 ld   (g_scratch),de
    ldx zE1
    stx $3F00
    ldx zD1
    stx $3F00+1
; 2:9217 ld   (0e802h),bc
    ldx zC1
    stx $3F02
    ldx zB1
    stx $3F02+1
; 2:921B jp   player_shot_add_y_velocity
    bra z_player_shot_add_y_velocity_x
z_L_921E_x:
; 2:921E ld   h,b
    ldx zB1
    stx zH1
; 2:921F ld   l,c
    ldx zC1
    stx zL1
; 2:9220 add  hl,hl
    asl zL1
    rol zH1
; 2:9221 add  hl,de
    clc
    lda zL1
    adc zE1
    lda zH1
    adc zD1
    sta zH1
; 2:9222 ld   a,h
    lda zH1
; 2:9223 add  a,008h
    clc
    adc #$08
; 2:9225 ld   de,(g_scratch)
    ldx $3F00
    stx zE1
    ldx $3F00+1
    stx zD1
; 2:9229 ld   hl,(0e802h)
    ldx $3F02
    stx zL1
    ldx $3F02+1
    stx zH1
; 2:922C add  hl,hl
    asl zL1
    rol zH1
; 2:922D add  hl,de
    clc
    sax
    lda zL1
    adc zE1
    lda zH1
    adc zD1
    sta zH1
    sax
; 2:922E ld   d,h
    ldx zH1
    stx zD1
; 2:922F ld   e,a
    sta zE1
; 2:9230 call terrain_shot_block_at
    jsr z_terrain_shot_block_at_x
; 2:9233 ret  nc
    bcs r43
    smb0 zXP
    rts
r43:
; 2:9234 ld   hl,(0e804h)
    ldx $3F04
    stx zL1
    ldx $3F04+1
    stx zH1
; 2:9237 xor  a
    cla
; 2:9238 ld   (hl),a
    sta (zHL1)
; 2:9239 inc  l
    inc zL1
; 2:923A ld   (hl),a
    sta (zHL1)
; 2:923B ret
    smb0 zXP
    rts
z_player_shot_move_vertical:
; 2:923C exx
; 2:923D inc  l
    inc zL1
; 2:923E inc  l
    inc zL1
; 2:923F call player_shot_add_y_velocity
    jsr z_player_shot_add_y_velocity_x
; 2:9242 jr   L_927E
    jmp z_L_927E_x
z_player_shot_add_y_velocity_x:
; 2:9244 ld   e,(hl)
    lda (zHL1)
    sta zE1
; 2:9245 inc  l
    inc zL1
; 2:9246 ld   d,(hl)
    lda (zHL1)
    sta zD1
; 2:9247 inc  l
    inc zL1
; 2:9248 inc  l
    inc zL1
; 2:9249 inc  l
    inc zL1
; 2:924A ld   c,(hl)
    lda (zHL1)
    sta zC1
; 2:924B inc  l
    inc zL1
; 2:924C ld   b,(hl)
    lda (zHL1)
    sta zB1
; 2:924D ex   de,hl
    ldx zL1
    ldy zE1
    stx zE1
    sty zL1
    ldx zH1
    ldy zD1
    stx zD1
    sty zH1
; 2:924E add  hl,bc
    clc
    lda zL1
    adc zC1
    sta zL1
    lda zH1
    adc zB1
    sta zH1
; 2:924F ex   de,hl
    ldx zL1
    ldy zE1
    stx zE1
    sty zL1
    ldx zH1
    ldy zD1
    stx zD1
    sty zH1
; 2:9250 dec  l
    dec zL1
; 2:9251 dec  l
    dec zL1
; 2:9252 dec  l
    dec zL1
; 2:9253 dec  l
    dec zL1
; 2:9254 ld   (hl),d
    lda zD1
    sta (zHL1)
; 2:9255 dec  l
    dec zL1
; 2:9256 ld   (hl),e
    lda zE1
    sta (zHL1)
; 2:9257 ret
    smb0 zXP
    rts
z_player_shot_orbit_player:
; 2:9258 exx
; 2:9259 inc  l
    inc zL1
; 2:925A inc  (hl)
    lda (zHL1)
    inc a
    sta (zHL1)
; 2:925B ld   a,(hl)
    lda (zHL1)
; 2:925C cp   080h
    cmp #$80
; 2:925E jp   z,L_928D
    beq z_L_928D_x
; 2:9261 and  007h
    and #$07
; 2:9263 push hl
    ldx zH1
    phx
    ldx zL1
    phx
; 2:9264 ld   de,tbl_shot_orbit_offset
    ldx #<(d_tbl_shot_orbit_offset)
    stx zE1
    ldx #>(d_tbl_shot_orbit_offset)
    stx zD1
; 2:9267 call read_word_table_de
    jsr z_read_word_table_de_x
; 2:926A pop  hl
    plx
    stx zL1
    plx
    stx zH1
; 2:926B inc  l
    inc zL1
; 2:926C inc  l
    inc zL1
; 2:926D ld   a,(g_player_draw_y)
    lda $2621
; 2:9270 add  a,e
    clc
    adc zE1
; 2:9271 add  a,0fch
    clc
    adc #$FC
; 2:9273 ld   (hl),a
    sta (zHL1)
; 2:9274 ld   e,a
; 2:9275 inc  l
    inc zL1
; 2:9276 inc  l
    inc zL1
; 2:9277 ld   a,(g_player_draw_x)
    lda $2620
; 2:927A add  a,d
    clc
    adc zD1
; 2:927B ld   (hl),a
    sta (zHL1)
; 2:927C ld   d,a
; 2:927D ret
    smb0 zXP
    rts
z_L_927E_x:
; 2:927E bit  6,(ix+000h)
    lda (zIX)
    and #$40
; 2:9282 ret  nz
    beq r44
    smb0 zXP
    rts
r44:
; 2:9283 ld   d,(ix+005h)
    ldy #$05
    lda (zIX),y
    sta zD1
; 2:9286 ld   e,(ix+003h)
    ldy #$03
    lda (zIX),y
    sta zE1
; 2:9289 call terrain_shot_block_at
    jsr z_terrain_shot_block_at_x
; 2:928C ret  nc
    bcs r45
    smb0 zXP
    rts
r45:
z_L_928D_x:
; 2:928D ld   (ix+000h),0ffh
    lda #$FF
    sta (zIX)
; 2:9291 ret
    smb0 zXP
    rts
z_player_shot_move_vert_break_tiles:
; 2:9292 call player_shot_move_vertical
    jsr z_player_shot_move_vertical
z_player_shot_terrain_interact_x:
; 2:9295 ld   a,(ix+003h)
    ldy #$03
    lda (zIX),y
; 2:9298 ld   e,a
    sta zE1
; 2:9299 ld   a,(ix+005h)
    ldy #$05
    lda (zIX),y
; 2:929C ld   d,a
    sta zD1
; 2:929D ld   (0e830h),de
    ldx zE1
    stx $3F30
    ldx zD1
    stx $3F30+1
; 2:92A1 call screen_to_ring_addr
    jsr z_screen_to_ring_addr_x
; 2:92A4 ld   e,(hl)
    lda (zHL1)
    sta zE1
; 2:92A5 ld d,hi(0C900h)
    ldx #>$2700
    stx zD1
; 2:92A7 ld   a,(de)
    lda (zDE1)
; 2:92A8 ld   d,a
    sta zD1
; 2:92A9 ld   (0e812h),de
    ldx zE1
    stx $3F12
    ldx zD1
    stx $3F12+1
; 2:92AD ld   de,00020h
    ldx #<($0020)
    stx zE1
    stz zD1
; 2:92B0 add  hl,de
    clc
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
; 2:92B1 res  2,h
    rmb2 zH1
; 2:92B3 ld   e,(hl)
    lda (zHL1)
    sta zE1
; 2:92B4 ld d,hi(0C900h)
    ldx #>$2700
    stx zD1
; 2:92B6 ld   a,(de)
    lda (zDE1)
; 2:92B7 ld   d,a
    sta zD1
; 2:92B8 ld   (0e814h),de
    ldx zE1
    stx $3F14
    ldx zD1
    stx $3F14+1
; 2:92BC ld   a,d
    lda zD1
; 2:92BD cp   050h
    cmp #$50
; 2:92BF jr   nz,L_92E6
    bne z_L_92E6_x
; 2:92C1 ld   de,(0e830h)
    ldx $3F30
    stx zE1
    ldx $3F30+1
    stx zD1
; 2:92C5 ld   a,e
    lda zE1
; 2:92C6 add  a,008h
    clc
    adc #$08
; 2:92C8 ld   e,a
    sta zE1
; 2:92C9 push de
    ldx zD1
    phx
    ldx zE1
    phx
; 2:92CA ld   a,(g_break_tile_50)
    lda $2542
; 2:92CD call ring_set_tile
    jsr z_ring_set_tile_x
; 2:92D0 pop  de
    plx
    stx zE1
    plx
    stx zD1
; 2:92D1 ld   hl,000b8h
    ldx #<($00B8)
    stx zL1
    stz zH1
; 2:92D4 ld   a,r
    jsr r_reg
; 2:92D6 rrca
    lsr a
; 2:92D7 jr   c,L_92DB
    bcs z_L_92DB_x
; 2:92D9 set  3,h
    smb3 zH1
z_L_92DB_x:
; 2:92DB call screen_pos_align8_scrolled
    jsr z_screen_pos_align8_scrolled_x
; 2:92DE ld   a,001h
    lda #$01
; 2:92E0 ld   bc,00808h
    ldx #<($0808)
    stx zC1
    ldx #>($0808)
    stx zB1
; 2:92E3 call vdp_copy_rect_wrap_dy
    jsr vdp_copy_rect_wrap_dy_x
z_L_92E6_x:
; 2:92E6 ld   a,(0e813h)
    lda $3F13
; 2:92E9 cp   061h
    cmp #$61
; 2:92EB jr   z,L_92F1
    beq z_L_92F1_x
; 2:92ED cp   051h
    cmp #$51
; 2:92EF jr   nz,L_9314
    bne z_L_9314_x
z_L_92F1_x:
; 2:92F1 dec  (ix+00ah)
    ldy #$0A
    lda (zIX),y
    dec a
    sta (zIX),y
; 2:92F4 call player_shot_expire_if_negative_0a
    jsr z_player_shot_expire_if_negative_0a_x
; 2:92F7 ld   a,(g_break_tile_51)
    lda $2540
; 2:92FA ld   de,(0e830h)
    ldx $3F30
    stx zE1
    ldx $3F30+1
    stx zD1
; 2:92FE call ring_set_tile
    jsr z_ring_set_tile_x
; 2:9301 ld   de,(0e830h)
    ldx $3F30
    stx zE1
    ldx $3F30+1
    stx zD1
; 2:9305 ld   hl,018b8h
    ldx #<($18B8)
    stx zL1
    ldx #>($18B8)
    stx zH1
; 2:9308 call screen_pos_align8_scrolled
    jsr z_screen_pos_align8_scrolled_x
; 2:930B ld   a,001h
    lda #$01
; 2:930D ld   bc,00808h
    ldx #<($0808)
    stx zC1
    ldx #>($0808)
    stx zB1
; 2:9310 call vdp_copy_rect_wrap_dy
    jsr vdp_copy_rect_wrap_dy_x
; 2:9313 ret
    smb0 zXP
    rts
z_L_9314_x:
; 2:9314 bit  6,(ix+000h)
    lda (zIX)
    and #$40
; 2:9318 ret  nz
    beq r47
    smb0 zXP
    rts
r47:
; 2:9319 ld   a,(0e813h)
    lda $3F13
; 2:931C rrca
    lsr a
    bcc m48
    ora #$80
m48:
; 2:931D rrca
    lsr a
    bcc m49
    ora #$80
m49:
; 2:931E rrca
    lsr a
; 2:931F ret  nc
    bcs r51
    smb0 zXP
    rts
r51:
; 2:9320 jr   L_9333
    bra z_L_9333_x
z_L_9333_x:
; 2:9333 ld   (ix+000h),0ffh
    lda #$FF
    sta (zIX)
; 2:9337 ret
    smb0 zXP
    rts
z_objB_upd_15:
; 2:9577 call objB_flush_pending_parts
    jsr z_objB_flush_pending_parts
; 2:957A ret  c
    bcc r52
    rts
r52:
; 2:957B ld   a,(ix+001h)
    ldy #$01
    lda (zIX),y
; 2:957E call jump_inline_table
    asl a
    tax
    jmp (t_2_957E,x)
z_objB_statue_st0_wait_touch:
; 2:9587 bit  2,(ix+055h)
    ldy #$55
    lda (zIX),y
    and #$04
; 2:958B ret  z
    bne r53
    rts
r53:
z_L_958C:
; 2:958C inc  (ix+001h)
    ldy #$01
    lda (zIX),y
    inc a
    sta (zIX),y
; 2:958F ret
    rts
z_objB_statue_st1_show_message:
; 2:9590 ld   a,(g_player_state)
    lda $2600
; 2:9593 cp   002h
    cmp #$02
; 2:9595 ret  z
    bne r54
    rts
r54:
; 2:9596 ld   a,(ix+041h)
    ldy #$41
    lda (zIX),y
; 2:9599 ld   c,a
    sta zC0
; 2:959A ld   a,(g_stage)
    lda $2581
; 2:959D dec  a
    dec a
; 2:959E add  a,a
    asl a
; 2:959F add  a,a
    asl a
; 2:95A0 add  a,a
    asl a
; 2:95A1 add  a,c
    clc
    adc zC0
; 2:95A2 ld   hl,g_ending_step
    ldx #<($2B20)
    stx zL0
    ldx #>($2B20)
    stx zH0
; 2:95A5 push af
    pha
    php
; 2:95A6 call add_hl_a
    jsr z_add_hl_a
; 2:95A9 pop  af
    ply
    pla
; 2:95AA bit  0,(hl)
    sax
    lda (zHL0)
    bit #$01
    sax
; 2:95AC jp   nz,obj_b_free
    beq *+5
    jmp z_obj_b_free
; 2:95AF ld   (hl),001h
    sax
    lda #$01
    sta (zHL0)
    sax
; 2:95B1 ld   (g_message_no),a
    sta $25BD
; 2:95B4 ld   b,012h
    ldx #$12
    stx zB0
; 2:95B6 call set_state_from_b
    jsr z_set_state_from_b
; 2:95B9 ld   hl,g_ram_timer
    ldx #<($2660)
    stx zL0
    ldx #>($2660)
    stx zH0
; 2:95BC ld   a,(hl)
    lda (zHL0)
; 2:95BD or   a
; 2:95BE jr   nz,L_95C2
    bne z_L_95C2
; 2:95C0 ld   (hl),001h
    lda #$01
    sta (zHL0)
z_L_95C2:
; 2:95C2 jr   L_958C
    bra z_L_958C
z_objB_statue_st2_remove_kill_enemies:
; 2:95C4 call obj_b_free
    jsr z_obj_b_free
; 2:95C7 jp   kill_small_enemies
    jmp z_kill_small_enemies
z_objB_init_15:
; 2:95CA call obj_b_init_slot
    jsr z_obj_b_init_slot
; 2:95CD ld   a,(g_spawn_param)
    lda $2906
; 2:95D0 ld   c,a
    sta zC0
; 2:95D1 and  0f8h
    and #$F8
; 2:95D3 ld   (ix+005h),a
    ldy #$05
    sta (zIX),y
; 2:95D6 xor  c
    eor zC0
; 2:95D7 ld   (ix+041h),a
    ldy #$41
    sta (zIX),y
; 2:95DA ld   (ix+046h),080h
    ldy #$46
    lda #$80
    sta (zIX),y
; 2:95DE ld   de,objB_part_rec_95F0
    ldx #<(d_objB_part_rec_95F0)
    stx zE0
    ldx #>(d_objB_part_rec_95F0)
    stx zD0
; 2:95E1 call obj_b_load_part
    jsr z_obj_b_load_part
; 2:95E4 call obj_b_list_terminate
    jsr z_obj_b_list_terminate
; 2:95E7 ld   de,objB_hitbox_rec_95F7
    ldx #<(d_objB_hitbox_rec_95F7)
    stx zE0
    ldx #>(d_objB_hitbox_rec_95F7)
    stx zD0
; 2:95EA call obj_b_load_hitbox
    jsr z_obj_b_load_hitbox
; 2:95ED jp   obj_b_list_terminate
    jmp z_obj_b_list_terminate
z_objB_upd_12:
; 2:95FD ld   a,(g_area_start_timer)
    lda $25D0
; 2:9600 or   a
; 2:9601 call nz,objB_face_despawn_if_near_at_start
    beq r55
    jsr z_objB_face_despawn_if_near_at_start
r55:
; 2:9604 call objB_flush_pending_parts
    jsr z_objB_flush_pending_parts
; 2:9607 ret  c
    bcc r56
    rts
r56:
; 2:9608 ld   a,(ix+001h)
    ldy #$01
    lda (zIX),y
; 2:960B call jump_inline_table
    asl a
    tax
    jmp (t_2_960B,x)
z_objB_face_st0_wait_onscreen:
; 2:9616 ld   a,(ix+003h)
    ldy #$03
    lda (zIX),y
; 2:9619 sub  008h
    sec
    sbc #$08
; 2:961B cp   0c0h
    cmp #$C0
; 2:961D ret  nc
    bcc r57
    rts
r57:
; 2:961E set  7,(ix+038h)
    ldy #$38
    lda (zIX),y
    ora #$80
    sta (zIX),y
; 2:9622 jr   L_96A0
    jmp z_L_96A0
z_objB_face_st1_attack_cycle:
; 2:962D call obj_b_face_take_damage
    jsr z_obj_b_face_take_damage
; 2:9630 ld   a,(ix+009h)
    ldy #$09
    lda (zIX),y
; 2:9633 dec  a
    dec a
; 2:9634 jr   z,L_964E
    beq z_L_964E
; 2:9636 jp   p,L_965E
    bpl z_L_965E
; 2:9639 call obj_b_face_player_within_80
    jsr z_obj_b_face_player_within_80
; 2:963C ret  nc
    bcs r58
    rts
r58:
; 2:963D call rnd
    jsr z_rnd
; 2:9640 rrca
    lsr a
; 2:9641 rrca
    lsr a
; 2:9642 rrca
    lsr a
; 2:9643 and  01fh
    and #$1F
; 2:9645 add  a,020h
    clc
    adc #$20
; 2:9647 ld   (ix+006h),a
    ldy #$06
    sta (zIX),y
; 2:964A inc  (ix+009h)
    ldy #$09
    lda (zIX),y
    inc a
    sta (zIX),y
; 2:964D ret
    rts
z_L_964E:
; 2:964E dec  (ix+006h)
    ldy #$06
    lda (zIX),y
    dec a
    sta (zIX),y
; 2:9651 ret  nz
    beq r59
    rts
r59:
; 2:9652 ld   (ix+006h),007h
    lda #$07
    sta (zIX),y
; 2:9656 inc  (ix+009h)
    ldy #$09
    lda (zIX),y
    inc a
    sta (zIX),y
; 2:9659 set  5,(ix+046h)
    ldy #$46
    lda (zIX),y
    ora #$20
    sta (zIX),y
; 2:965D ret
    rts
z_L_965E:
; 2:965E dec  (ix+006h)
    ldy #$06
    lda (zIX),y
    dec a
    sta (zIX),y
; 2:9661 ret  nz
    beq r60
    rts
r60:
; 2:9662 ld   (ix+009h),000h
    ldy #$09
    cla
    sta (zIX),y
; 2:9666 set  6,(ix+046h)
    ldy #$46
    lda (zIX),y
    ora #$40
    sta (zIX),y
; 2:966A ld   c,02bh
    ldx #$2B
    stx zC0
; 2:966C call obj_b_get_pos_de
    jsr z_obj_b_get_pos_de
; 2:966F ld   a,d
    lda zD0
; 2:9670 add  a,008h
    clc
    adc #$08
; 2:9672 ld   d,a
    sta zD0
; 2:9673 ld   a,e
    lda zE0
; 2:9674 sub  008h
    sec
    sbc #$08
; 2:9676 ld   e,a
    sta zE0
; 2:9677 jp   object_a_alloc
    jmp z_object_a_alloc
z_objB_face_st2_wait_redraw:
; 2:9697 ld   a,(ix+046h)
    ldy #$46
    lda (zIX),y
; 2:969A or   a
; 2:969B ret  nz
    beq r61
    rts
r61:
; 2:969C set  7,(ix+020h)
    ldy #$20
    lda (zIX),y
    ora #$80
    sta (zIX),y
z_L_96A0:
; 2:96A0 inc  (ix+001h)
    ldy #$01
    lda (zIX),y
    inc a
    sta (zIX),y
; 2:96A3 ret
    rts
z_objB_face_st3_explode_reward:
; 2:96A4 ld   c,02ch
    ldx #$2C
    stx zC0
; 2:96A6 ld   b,000h
; 2:96A8 call obj_b_get_pos_de
    jsr z_obj_b_get_pos_de
; 2:96AB ld   a,d
    lda zD0
; 2:96AC add  a,008h
    clc
    adc #$08
; 2:96AE ld   d,a
    sta zD0
; 2:96AF push ix
    ldx zIX+1
    phx
    ldx zIX
    phx
; 2:96B1 call object_a_alloc
    jsr z_object_a_alloc
; 2:96B4 pop  ix
    plx
    stx zIX
    plx
    stx zIX+1
; 2:96B6 ld   a,(ix+00bh)
    ldy #$0B
    lda (zIX),y
; 2:96B9 or   a
; 2:96BA jr   z,L_96C5
    beq z_L_96C5
; 2:96BC dec  a
    dec a
; 2:96BD ld   (ix+00bh),a
    sta (zIX),y
; 2:96C0 ld   a,(g_alloc_ok)
    lda $3D11
; 2:96C3 or   a
; 2:96C4 ret  z
    bne r62
    rts
r62:
z_L_96C5:
; 2:96C5 ld   a,(ix+041h)
    ldy #$41
    lda (zIX),y
; 2:96C8 or   a
; 2:96C9 jr   z,L_9706
    beq z_L_9706
; 2:96CB ex   af,af'
    sta zA2
; 2:96CC ld   a,(ix+005h)
    ldy #$05
    lda (zIX),y
; 2:96CF add  a,000h
    clc
    adc #$00
; 2:96D1 ld   d,a
    sta zD0
; 2:96D2 ld   a,(ix+003h)
    ldy #$03
    lda (zIX),y
; 2:96D5 add  a,0f0h
    clc
    adc #$F0
; 2:96D7 ld   e,a
    sta zE0
; 2:96D8 ex   af,af'
    ldx zA2
    sta zA2
    txa
; 2:96D9 cp   00bh
    cmp #$0B
; 2:96DB jr   z,L_970E
    beq z_L_970E
; 2:96DD ld   c,a
    sta zC0
; 2:96DE push de
    ldx zD0
    phx
    ldx zE0
    phx
; 2:96DF push bc
    ldx zB0
    phx
    ldx zC0
    phx
; 2:96E0 push ix
    ldx zIX+1
    phx
    ldx zIX
    phx
; 2:96E2 call item_check_limit
    jsr z_item_check_limit
; 2:96E5 pop  ix
    plx
    stx zIX
    plx
    stx zIX+1
; 2:96E7 pop  bc
    plx
    stx zC0
    plx
    stx zB0
; 2:96E8 pop  de
    plx
    stx zE0
    plx
    stx zD0
; 2:96E9 ld   a,c
    lda zC0
; 2:96EA jr   nc,L_9701
    bcc z_L_9701
z_L_96EC:
; 2:96EC push ix
    ldx zIX+1
    phx
    ldx zIX
    phx
; 2:96EE call item_spawn
    jsr z_item_spawn
; 2:96F1 pop  ix
    plx
    stx zIX
    plx
    stx zIX+1
z_L_96F3:
; 2:96F3 ld   a,017h
    lda #$17
; 2:96F5 call sound_request_filtered
    jsr sound_request_filtered
; 2:96F8 call obj_b_free
    jsr z_obj_b_free
; 2:96FB ld   hl,00002h
    ldx #<($0002)
    stx zL0
    stz zH0
; 2:96FE jp   add_score
    jmp z_add_score
z_L_9701:
; 2:9701 call spawn_score_popup
    jsr z_spawn_score_popup
; 2:9704 jr   L_96F3
    bra z_L_96F3
z_L_9706:
; 2:9706 ld   a,012h
    lda #$12
; 2:9708 call sound_request_filtered
    jsr sound_request_filtered
; 2:970B jp   obj_b_free
    jmp z_obj_b_free
z_L_970E:
; 2:970E ld   hl,g_stage_map_bits
    ldx #<($2679)
    stx zL0
    ldx #>($2679)
    stx zH0
; 2:9711 call test_bit_by_stage_number
    jsr z_test_bit_by_stage_number
; 2:9714 ld   a,00bh
; 2:9716 jr   c,L_9701
    bcs z_L_9701
; 2:9718 ld   a,00bh
    lda #$0B
; 2:971A jr   L_96EC
    bra z_L_96EC
z_objB_init_12:
; 2:9731 call obj_b_init_slot
    jsr z_obj_b_init_slot
; 2:9734 ld   a,(g_spawn_param)
    lda $2906
; 2:9737 ld   c,a
    sta zC0
; 2:9738 and  0f0h
    and #$F0
; 2:973A ld   (ix+005h),a
    ldy #$05
    sta (zIX),y
; 2:973D xor  c
    eor zC0
; 2:973E ld   (ix+041h),a
    ldy #$41
    sta (zIX),y
; 2:9741 ld   (ix+043h),003h
    ldy #$43
    lda #$03
    sta (zIX),y
; 2:9745 ld   (ix+00bh),004h
    ldy #$0B
    lda #$04
    sta (zIX),y
; 2:9749 ld   (ix+046h),0c0h
    ldy #$46
    lda #$C0
    sta (zIX),y
; 2:974D ld   de,objB_part_rec_9788
    ldx #<(d_objB_part_rec_9788)
    stx zE0
    ldx #>(d_objB_part_rec_9788)
    stx zD0
; 2:9750 call obj_b_load_part
    jsr z_obj_b_load_part
; 2:9753 ld   de,objB_part_rec_978F
    ldx #<(d_objB_part_rec_978F)
    stx zE0
    ldx #>(d_objB_part_rec_978F)
    stx zD0
; 2:9756 call obj_b_load_next_part
    jsr z_obj_b_load_next_part
; 2:9759 ld   de,objB_part_rec_9796
    ldx #<(d_objB_part_rec_9796)
    stx zE0
    ldx #>(d_objB_part_rec_9796)
    stx zD0
; 2:975C call obj_b_load_next_part
    jsr z_obj_b_load_next_part
; 2:975F ld   de,objB_part_rec_979D
    ldx #<(d_objB_part_rec_979D)
    stx zE0
    ldx #>(d_objB_part_rec_979D)
    stx zD0
; 2:9762 call obj_b_load_next_part
    jsr z_obj_b_load_next_part
; 2:9765 call obj_b_list_terminate
    jsr z_obj_b_list_terminate
; 2:9768 ld   de,objB_hitbox_rec_97A4
    ldx #<(d_objB_hitbox_rec_97A4)
    stx zE0
    ldx #>(d_objB_hitbox_rec_97A4)
    stx zD0
; 2:976B call obj_b_load_hitbox
    jsr z_obj_b_load_hitbox
; 2:976E call obj_b_list_terminate
    jsr z_obj_b_list_terminate
; 2:9771 ld   a,(ix+000h)
    lda (zIX)
; 2:9774 cp   00ch
    cmp #$0C
; 2:9776 ret  z
    bne r63
    rts
r63:
; 2:9777 ld   a,(ix+02eh)
    ldy #$2E
    lda (zIX),y
; 2:977A add  a,030h
    clc
    adc #$30
; 2:977C ld   (ix+02eh),a
    sta (zIX),y
; 2:977F ld   a,(ix+036h)
    ldy #$36
    lda (zIX),y
; 2:9782 add  a,030h
    clc
    adc #$30
; 2:9784 ld   (ix+036h),a
    sta (zIX),y
; 2:9787 ret
    rts
z_objB_upd_08:
; 2:97AA ld   a,(g_area_start_timer)
    lda $25D0
; 2:97AD or   a
; 2:97AE call nz,objB_despawn_if_near_at_start
    beq r64
    jsr z_objB_despawn_if_near_at_start
r64:
; 2:97B1 call objB_flush_pending_parts
    jsr z_objB_flush_pending_parts
; 2:97B4 ret  c
    bcc r65
    rts
r65:
; 2:97B5 ld   a,(ix+001h)
    ldy #$01
    lda (zIX),y
; 2:97B8 call jump_inline_table
    asl a
    tax
    jmp (t_2_97B8,x)
z_objB_mask_st0_track_and_fire:
; 2:97CD call obj_b_mask_take_damage
    jsr z_obj_b_mask_take_damage
; 2:97D0 call objB_mask_eyes_track
    jsr z_objB_mask_eyes_track
; 2:97D3 call obj_b_mask_player_within_60
    jsr z_obj_b_mask_player_within_60
; 2:97D6 jr   nc,L_97DA
    bcc z_L_97DA
; 2:97D8 jr   L_9836
    bra z_L_9836
z_L_97DA:
; 2:97DA ld   a,(ix+017h)
    ldy #$17
    lda (zIX),y
; 2:97DD and  a
; 2:97DE jr   nz,L_9836
    bne z_L_9836
; 2:97E0 ld   (ix+009h),000h
    ldy #$09
    cla
    sta (zIX),y
; 2:97E4 call rnd
    jsr z_rnd
; 2:97E7 and  01fh
    and #$1F
; 2:97E9 ld   b,000h
    stz zB0
; 2:97EB jr   nz,L_97EE
    bne z_L_97EE
; 2:97ED inc  b
    inc zB0
z_L_97EE:
; 2:97EE ld   (ix+017h),b
    ldy #$17
    lda zB0
    sta (zIX),y
; 2:97F1 ret
    rts
z_L_9836:
; 2:9836 ld   a,(ix+009h)
    ldy #$09
    lda (zIX),y
; 2:9839 dec  a
    dec a
; 2:983A jr   z,L_984C
    beq z_L_984C
; 2:983C dec  a
    dec a
; 2:983D jr   z,L_9858
    beq z_L_9858
; 2:983F ret  p
    bmi r66
    rts
r66:
; 2:9840 call rnd
    jsr z_rnd
; 2:9843 and  01fh
    and #$1F
; 2:9845 ld   (ix+006h),a
    ldy #$06
    sta (zIX),y
; 2:9848 inc  (ix+009h)
    ldy #$09
    lda (zIX),y
    inc a
    sta (zIX),y
; 2:984B ret
    rts
z_L_984C:
; 2:984C dec  (ix+006h)
    ldy #$06
    lda (zIX),y
    dec a
    sta (zIX),y
; 2:984F ret  nz
    beq r67
    rts
r67:
; 2:9850 ld   (ix+006h),01fh
    lda #$1F
    sta (zIX),y
; 2:9854 inc  (ix+009h)
    ldy #$09
    lda (zIX),y
    inc a
    sta (zIX),y
; 2:9857 ret
    rts
z_L_9858:
; 2:9858 ld   a,(ix+006h)
    ldy #$06
    lda (zIX),y
; 2:985B and  007h
    and #$07
; 2:985D jr   nz,L_9873
    bne z_L_9873
; 2:985F ld   c,02ah
    ldx #$2A
    stx zC0
; 2:9861 call obj_b_get_pos_de
    jsr z_obj_b_get_pos_de
; 2:9864 ld   a,e
    lda zE0
; 2:9865 sub  028h
    sec
    sbc #$28
; 2:9867 ld   e,a
    sta zE0
; 2:9868 ld   a,d
    lda zD0
; 2:9869 add  a,010h
    clc
    adc #$10
; 2:986B ld   d,a
    sta zD0
; 2:986C push ix
    ldx zIX+1
    phx
    ldx zIX
    phx
; 2:986E call object_a_alloc
    jsr z_object_a_alloc
; 2:9871 pop  ix
    plx
    stx zIX
    plx
    stx zIX+1
z_L_9873:
; 2:9873 dec  (ix+006h)
    ldy #$06
    lda (zIX),y
    dec a
    sta (zIX),y
; 2:9876 ret  nz
    beq r68
    rts
r68:
; 2:9877 inc  (ix+009h)
    ldy #$09
    lda (zIX),y
    inc a
    sta (zIX),y
; 2:987A ld   (ix+017h),000h
    ldy #$17
    cla
    sta (zIX),y
; 2:987E ret
    rts
z_objB_mask_st1_break:
; 2:98C2 set  7,(ix+030h)
    ldy #$30
    lda (zIX),y
    ora #$80
    sta (zIX),y
; 2:98C6 inc  (ix+001h)
    ldy #$01
    lda (zIX),y
    inc a
    sta (zIX),y
; 2:98C9 ld   a,01ah
    lda #$1A
; 2:98CB call sound_request_filtered
    jsr sound_request_filtered
; 2:98CE ld   hl,00014h
    ldx #<($0014)
    stx zL0
    stz zH0
; 2:98D1 jp   add_score
    jmp z_add_score
z_objB_init_08:
; 2:98D4 call obj_b_init_slot
    jsr z_obj_b_init_slot
; 2:98D7 ld   a,(g_spawn_param)
    lda $2906
; 2:98DA ld   c,a
    sta zC0
; 2:98DB and  0f0h
    and #$F0
; 2:98DD ld   (ix+005h),a
    ldy #$05
    sta (zIX),y
; 2:98E0 xor  c
    eor zC0
; 2:98E1 ld   (ix+041h),a
    ldy #$41
    sta (zIX),y
; 2:98E4 ld   (ix+043h),008h
    ldy #$43
    lda #$08
    sta (zIX),y
; 2:98E8 ld   (ix+046h),080h
    ldy #$46
    lda #$80
    sta (zIX),y
; 2:98EC ld   de,objB_part_rec_990A
    ldx #<(d_objB_part_rec_990A)
    stx zE0
    ldx #>(d_objB_part_rec_990A)
    stx zD0
; 2:98EF call obj_b_load_part
    jsr z_obj_b_load_part
; 2:98F2 ld   de,objB_part_rec_9911
    ldx #<(d_objB_part_rec_9911)
    stx zE0
    ldx #>(d_objB_part_rec_9911)
    stx zD0
; 2:98F5 call obj_b_load_next_part
    jsr z_obj_b_load_next_part
; 2:98F8 ld   de,objB_part_rec_9918
    ldx #<(d_objB_part_rec_9918)
    stx zE0
    ldx #>(d_objB_part_rec_9918)
    stx zD0
; 2:98FB call obj_b_load_next_part
    jsr z_obj_b_load_next_part
; 2:98FE call obj_b_list_terminate
    jsr z_obj_b_list_terminate
; 2:9901 ld   de,objB_hitbox_rec_991F
    ldx #<(d_objB_hitbox_rec_991F)
    stx zE0
    ldx #>(d_objB_hitbox_rec_991F)
    stx zD0
; 2:9904 call obj_b_load_hitbox
    jsr z_obj_b_load_hitbox
; 2:9907 jp   obj_b_list_terminate
    jmp z_obj_b_list_terminate
z_objB_upd_10:
; 2:9925 ld   a,(ix+041h)
    ldy #$41
    lda (zIX),y
; 2:9928 dec  a
    dec a
; 2:9929 ld   hl,g_item_speed_lv
    ldx #<($2650)
    stx zL0
    ldx #>($2650)
    stx zH0
; 2:992C add  a,a
    asl a
; 2:992D add  a,a
    asl a
; 2:992E call add_hl_a
    jsr z_add_hl_a
; 2:9931 ld   a,(hl)
    lda (zHL0)
; 2:9932 or   a
; 2:9933 ret  nz
    beq r69
    rts
r69:
z_objB_upd_11:
; 2:9934 call objB_flush_pending_parts
    jsr z_objB_flush_pending_parts
; 2:9937 ret  c
    bcc r70
    rts
r70:
; 2:9938 ld   a,(ix+001h)
    ldy #$01
    lda (zIX),y
; 2:993B dec  a
    dec a
; 2:993C jr   z,L_9942
    beq z_L_9942
; 2:993E inc  (ix+001h)
    lda (zIX),y
    inc a
    sta (zIX),y
; 2:9941 ret
    rts
z_L_9942:
; 2:9942 ld   a,(ix+005h)
    ldy #$05
    lda (zIX),y
; 2:9945 add  a,008h
    clc
    adc #$08
; 2:9947 ld   d,a
    sta zD0
; 2:9948 ld   a,(ix+003h)
    ldy #$03
    lda (zIX),y
; 2:994B add  a,0e0h
    clc
    adc #$E0
; 2:994D ld   e,a
    sta zE0
; 2:994E ld   a,(ix+041h)
    ldy #$41
    lda (zIX),y
; 2:9951 call item_spawn
    jsr z_item_spawn
; 2:9954 jp   obj_b_free
    jmp z_obj_b_free
z_objB_init_16:
; 2:9957 call objB_init_11
    jsr z_objB_init_11
; 2:995A ld   a,(ix+041h)
    ldy #$41
    lda (zIX),y
; 2:995D add  a,024h
    clc
    adc #$24
; 2:995F ld   (ix+041h),a
    sta (zIX),y
; 2:9962 ld   (ix+020h),004h
    ldy #$20
    lda #$04
    sta (zIX),y
; 2:9966 ret
    rts
z_objB_init_10:
; 2:9967 call objB_init_11
    jsr z_objB_init_11
; 2:996A ld   a,(ix+041h)
    ldy #$41
    lda (zIX),y
; 2:996D add  a,010h
    clc
    adc #$10
; 2:996F ld   (ix+041h),a
    sta (zIX),y
; 2:9972 ld   (ix+020h),004h
    ldy #$20
    lda #$04
    sta (zIX),y
; 2:9976 ret
    rts
z_objB_init_11:
; 2:9977 call obj_b_init_slot
    jsr z_obj_b_init_slot
; 2:997A ld   a,(g_spawn_param)
    lda $2906
; 2:997D ld   c,a
    sta zC0
; 2:997E and  0f0h
    and #$F0
; 2:9980 ld   (ix+005h),a
    ldy #$05
    sta (zIX),y
; 2:9983 xor  c
    eor zC0
; 2:9984 ld   (ix+041h),a
    ldy #$41
    sta (zIX),y
; 2:9987 ld   (ix+046h),080h
    ldy #$46
    lda #$80
    sta (zIX),y
; 2:998B ld   de,objB_part_rec_9994
    ldx #<(d_objB_part_rec_9994)
    stx zE0
    ldx #>(d_objB_part_rec_9994)
    stx zD0
; 2:998E call obj_b_load_part
    jsr z_obj_b_load_part
; 2:9991 jp   obj_b_list_terminate
    jmp z_obj_b_list_terminate
z_formation01_init_8_slots:
; 2:9AB7 ld   b,008h
    ldx #$08
    stx zB0
z_L_9AB9:
; 2:9AB9 push bc
    ldx zB0
    phx
    ldx zC0
    phx
; 2:9ABA call formation01_init_slot
    jsr z_formation01_init_slot
; 2:9ABD call formation_find_free_slot
    jsr z_formation_find_free_slot
; 2:9AC0 pop  bc
    php
    ply
    plx
    stx zC0
    plx
    stx zB0
    phy
    plp
; 2:9AC1 ret  nz
    beq r71
    rts
r71:
; 2:9AC2 push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 2:9AC3 pop  ix
    plx
    stx zIX
    plx
    stx zIX+1
; 2:9AC5 djnz L_9AB9
    dec zB0
    bne z_L_9AB9
; 2:9AC7 ret
    rts
z_formation02_init:
; 2:9B73 ld   hl,formation02_template
    ldx #<(d_formation02_template)
    stx zL0
    ldx #>(d_formation02_template)
    stx zH0
; 2:9B76 jp   formation_init_common
    bra z_formation_init_common
z_formation03_init_at_player_x:
; 2:9C20 ld   hl,formation03_template
    ldx #<(d_formation03_template)
    stx zL0
    ldx #>(d_formation03_template)
    stx zH0
; 2:9C23 call copy6_to_ix
    jsr z_copy6_to_ix
; 2:9C26 ld   a,(g_player_x)
    lda $2609
; 2:9C29 ld   (ix+005h),a
    ldy #$05
    sta (zIX),y
; 2:9C2C ret
    rts
z_formation04_init:
; 2:9D44 ld   hl,formation04_template
    ldx #<(d_formation04_template)
    stx zL0
    ldx #>(d_formation04_template)
    stx zH0
; 2:9D47 jp   copy6_to_ix
    jmp z_copy6_to_ix
z_formation05_init:
; 2:9DE9 ld   hl,formation05_template
    ldx #<(d_formation05_template)
    stx zL0
    ldx #>(d_formation05_template)
    stx zH0
z_formation_init_common:
; 2:9DEC call copy6_to_ix
    jsr z_copy6_to_ix
; 2:9DEF ld   a,(ix+006h)
    ldy #$06
    lda (zIX),y
; 2:9DF2 ld   b,a
    sta zB0
; 2:9DF3 and  0f0h
    and #$F0
; 2:9DF5 add  a,008h
    clc
    adc #$08
; 2:9DF7 ld   (ix+005h),a
    ldy #$05
    sta (zIX),y
; 2:9DFA ld   a,b
    lda zB0
; 2:9DFB and  00fh
    and #$0F
; 2:9DFD ld   (ix+006h),a
    ldy #$06
    sta (zIX),y
; 2:9E00 ret
    rts
z_formation06_init:
; 2:9FEB ld   hl,formation06_template
    ldx #<(d_formation06_template)
    stx zL0
    ldx #>(d_formation06_template)
    stx zH0
; 2:9FEE jp   formation_init_common
    bra z_formation_init_common
z_formation07_init_objA0C:
; 3:A10C ld   hl,formation_tpl_A112
    ldx #<(d_formation_tpl_A112)
    stx zL0
    ldx #>(d_formation_tpl_A112)
    stx zH0
; 3:A10F jp   formation_init_common
    bra z_formation_init_common
z_formation08_init_objA0D:
; 3:A312 ld   hl,formation_tpl_A318
    ldx #<(d_formation_tpl_A318)
    stx zL0
    ldx #>(d_formation_tpl_A318)
    stx zH0
; 3:A315 jp   formation_init_common
    bra z_formation_init_common
z_formation09_init_objA0F:
; 3:A44B ld   hl,formation_tpl_A451
    ldx #<(d_formation_tpl_A451)
    stx zL0
    ldx #>(d_formation_tpl_A451)
    stx zH0
; 3:A44E jp   formation_init_common
    bra z_formation_init_common
z_formation10_init_objA10_x4:
; 3:A5E1 ld   a,(ix+006h)
    ldy #$06
    lda (zIX),y
; 3:A5E4 ld   d,a
    sta zD0
; 3:A5E5 ld   e,000h
    stz zE0
; 3:A5E7 ld   b,004h
    ldx #$04
    stx zB0
z_L_A5E9:
; 3:A5E9 push bc
    ldx zB0
    phx
    ldx zC0
    phx
; 3:A5EA push de
    ldx zD0
    phx
    ldx zE0
    phx
; 3:A5EB ld   c,010h
    ldx #$10
    stx zC0
; 3:A5ED call object_a_alloc
    jsr z_object_a_alloc
; 3:A5F0 pop  de
    plx
    stx zE0
    plx
    stx zD0
; 3:A5F1 ld   a,d
    lda zD0
; 3:A5F2 add  a,010h
    clc
    adc #$10
; 3:A5F4 ld   d,a
    sta zD0
; 3:A5F5 pop  bc
    plx
    stx zC0
    plx
    stx zB0
; 3:A5F6 djnz L_A5E9
    dec zB0
    bne z_L_A5E9
; 3:A5F8 ret
    rts
z_objA_init_08:
; 3:A5F9 ret
    rts
z_objA_init_08_x:
; 3:A5F9 ret
    rts
z_objA_upd_08:
; 3:A5FA ret
    rts
z_formation11_init_objA11:
; 3:A6AC ld   hl,formation_tpl_A6B2
    ldx #<(d_formation_tpl_A6B2)
    stx zL0
    ldx #>(d_formation_tpl_A6B2)
    stx zH0
; 3:A6AF jp   formation_init_common
    jmp z_formation_init_common
z_formation12_init_objA15:
; 3:A919 ld   hl,formation_tpl_A91F
    ldx #<(d_formation_tpl_A91F)
    stx zL0
    ldx #>(d_formation_tpl_A91F)
    stx zH0
; 3:A91C jp   formation_init_common
    jmp z_formation_init_common
z_formation13_init_objA17:
; 3:A9E4 call formation07_init_objA0C
    jsr z_formation07_init_objA0C
; 3:A9E7 ld   (ix+003h),017h
    ldy #$03
    lda #$17
    sta (zIX),y
; 3:A9EB ret
    rts
z_formation14_init_objA18:
; 3:AA59 call formation03_init_at_player_x
    jsr z_formation03_init_at_player_x
; 3:AA5C ld   (ix+003h),018h
    ldy #$03
    lda #$18
    sta (zIX),y
; 3:AA60 ret
    rts
z_formation15_init_objA19:
; 3:AA61 ld   hl,formation_tpl_AA76
    ldx #<(d_formation_tpl_AA76)
    stx zL0
    ldx #>(d_formation_tpl_AA76)
    stx zH0
; 3:AA64 call copy6_to_ix
    jsr z_copy6_to_ix
; 3:AA67 ld   a,(g_player_x)
    lda $2609
; 3:AA6A cp   080h
    cmp #$80
; 3:AA6C ld   b,040h
    ldx #$40
    stx zB0
; 3:AA6E jr   nc,L_AA72
    bcs z_L_AA72
; 3:AA70 ld   b,0c0h
    ldx #$C0
    stx zB0
z_L_AA72:
; 3:AA72 ld   (ix+005h),b
    ldy #$05
    lda zB0
    sta (zIX),y
; 3:AA75 ret
    rts
z_formation16_init_objA1A:
; 3:AA7C call formation15_init_objA19
    jsr z_formation15_init_objA19
; 3:AA7F ld   (ix+003h),01ah
    ldy #$03
    lda #$1A
    sta (zIX),y
; 3:AA83 ret
    rts
z_objA_init_18:
; 3:AA84 call free_if_near_after_column_change
    jsr z_free_if_near_after_column_change
; 3:AA87 ld   (ix+01ah),000h
    ldy #$1A
    cla
    sta (zIX),y
; 3:AA8B ld   hl,objA18_param
    ldx #<(d_objA18_param)
    stx zL0
    ldx #>(d_objA18_param)
    stx zH0
; 3:AA8E call obj_a18_init_common
    jsr z_obj_a18_init_common
; 3:AA91 ld   a,(g_rank)
    lda $25AA
; 3:AA94 ld   b,a
    sta zB0
; 3:AA95 ld   a,015h
    lda #$15
; 3:AA97 sub  b
    sec
    sbc zB0
; 3:AA98 ld   (ix+01bh),a
    ldy #$1B
    sta (zIX),y
; 3:AA9B ld   (ix+019h),a
    ldy #$19
    sta (zIX),y
; 3:AA9E ret
    rts
z_objA_init_19:
; 3:AAAA ld   (ix+01ah),001h
    ldy #$1A
    lda #$01
    sta (zIX),y
; 3:AAAE ld   hl,objA19_param
    ldx #<(d_objA19_param)
    stx zL0
    ldx #>(d_objA19_param)
    stx zH0
z_obj_a18_init_common:
; 3:AAB1 call obj_load_motion_template
    jsr z_obj_load_motion_template
; 3:AAB4 ld   hl,objA18_box
    ldx #<(d_objA18_box)
    stx zL0
    ldx #>(d_objA18_box)
    stx zH0
; 3:AAB7 call obj_set_hitbox
    jsr z_obj_set_hitbox
; 3:AABA ld   a,(g_rank)
    lda $25AA
; 3:AABD ld   b,a
    sta zB0
; 3:AABE ld   a,01ah
    lda #$1A
; 3:AAC0 sub  b
    sec
    sbc zB0
; 3:AAC1 ld   (ix+01bh),a
    ldy #$1B
    sta (zIX),y
; 3:AAC4 ld   (ix+019h),a
    ldy #$19
    sta (zIX),y
; 3:AAC7 ld   a,b
    lda zB0
; 3:AAC8 srl  a
    lsr a
; 3:AACA srl  a
    lsr a
; 3:AACC ld   b,a
    sta zB0
; 3:AACD ld   a,009h
    lda #$09
; 3:AACF sub  b
    sec
    sbc zB0
; 3:AAD0 ld   (ix+018h),a
    ldy #$18
    sta (zIX),y
; 3:AAD3 ld   (ix+017h),a
    ldy #$17
    sta (zIX),y
; 3:AAD6 ret
    rts
z_objA_upd_18:
; 3:AB03 call walker_wall_chase
    jsr z_walker_wall_chase
; 3:AB06 call obj_a_follow_scroll_get_state
    jsr z_obj_a_follow_scroll_get_state
; 3:AB09 call jump_inline_table
    asl a
    tax
    jmp (t_3_AB09,x)
z_walker_st0_accel_down:
; 3:AB12 call walker_anim
    jsr z_walker_anim
; 3:AB15 dec  (ix+017h)
    ldy #$17
    lda (zIX),y
    dec a
    sta (zIX),y
; 3:AB18 ret  nz
    beq r72
    rts
r72:
; 3:AB19 call neg_ay
    jsr z_neg_ay
; 3:AB1C ld   a,(ix+018h)
    ldy #$18
    lda (zIX),y
; 3:AB1F ld   (ix+017h),a
    ldy #$17
    sta (zIX),y
; 3:AB22 jr   L_AB81
    bra z_L_AB81
z_walker_st1_decel_then_stop:
; 3:AB24 call walker_anim
    jsr z_walker_anim
; 3:AB27 dec  (ix+017h)
    ldy #$17
    lda (zIX),y
    dec a
    sta (zIX),y
; 3:AB2A ret  nz
    beq r73
    rts
r73:
; 3:AB2B ld   (ix+017h),030h
    lda #$30
    sta (zIX),y
; 3:AB2F xor  a
    cla
; 3:AB30 ld   (ix+006h),a
    ldy #$06
    sta (zIX),y
; 3:AB33 ld   (ix+00bh),a
    ldy #$0B
    sta (zIX),y
; 3:AB36 call neg_ay
    jsr z_neg_ay
; 3:AB39 jr   L_AB81
    bra z_L_AB81
z_walker_st2_stand_attack:
; 3:AB3B call walker_attack_timer
    jsr z_walker_attack_timer
; 3:AB3E dec  (ix+017h)
    ldy #$17
    lda (zIX),y
    dec a
    sta (zIX),y
; 3:AB41 ret  nz
    beq r74
    rts
r74:
; 3:AB42 ld   a,001h
    lda #$01
; 3:AB44 ld   (ix+006h),a
    ldy #$06
    sta (zIX),y
; 3:AB47 ld   (ix+00bh),a
    ldy #$0B
    sta (zIX),y
; 3:AB4A ld   a,(ix+018h)
    ldy #$18
    lda (zIX),y
; 3:AB4D ld   (ix+017h),a
    ldy #$17
    sta (zIX),y
; 3:AB50 call obj_a19_rush_toward_player_x
    jsr z_obj_a19_rush_toward_player_x
; 3:AB53 ld   (ix+001h),000h
    ldy #$01
    cla
    sta (zIX),y
; 3:AB57 ret
    rts
z_L_AB81:
; 3:AB81 inc  (ix+001h)
    ldy #$01
    lda (zIX),y
    inc a
    sta (zIX),y
; 3:AB84 ret
    rts
z_objA_init_2F:
; 3:AC4E ld   hl,objA2F_box
    ldx #<(d_objA2F_box)
    stx zL0
    ldx #>(d_objA2F_box)
    stx zH0
; 3:AC51 call obj_set_hitbox
    jsr z_obj_set_hitbox
; 3:AC54 ld   hl,objA2F_param
    ldx #<(d_objA2F_param)
    stx zL0
    ldx #>(d_objA2F_param)
    stx zH0
; 3:AC57 call obj_load_motion_template
    jsr z_obj_load_motion_template
; 3:AC5A ld   hl,0000ah
    ldx #<($000A)
    stx zL0
    stz zH0
; 3:AC5D jp   add_score
    jmp z_add_score
z_objA_upd_2F:
; 3:AC6F ld   a,(ix+001h)
    ldy #$01
    lda (zIX),y
; 3:AC72 dec  a
    dec a
; 3:AC73 jr   z,L_AC85
    beq z_L_AC85
; 3:AC75 dec  (ix+011h)
    ldy #$11
    lda (zIX),y
    dec a
    sta (zIX),y
; 3:AC78 ret  nz
    beq r75
    rts
r75:
; 3:AC79 inc  (ix+001h)
    ldy #$01
    lda (zIX),y
    inc a
    sta (zIX),y
; 3:AC7C ld   (ix+006h),000h
    ldy #$06
    cla
    sta (zIX),y
; 3:AC80 ld   (ix+011h),018h
    ldy #$11
    lda #$18
    sta (zIX),y
; 3:AC84 ret
    rts
z_L_AC85:
; 3:AC85 call scroll_follow_y
    jsr z_scroll_follow_y
; 3:AC88 dec  (ix+011h)
    ldy #$11
    lda (zIX),y
    dec a
    sta (zIX),y
; 3:AC8B ret  nz
    beq r76
    rts
r76:
; 3:AC8C jp   obj_free
    jmp z_obj_free
z_objA_init_2D:
; 3:AC8F ld   a,(g_cheat_big_pickups)
    lda $25E3
; 3:AC92 or   a
; 3:AC93 jr   z,L_AC99
    beq z_L_AC99
; 3:AC95 ld   (ix+000h),02dh
    lda #$2D
    sta (zIX)
z_L_AC99:
; 3:AC99 ld   hl,objA2D_box
    ldx #<(d_objA2D_box)
    stx zL0
    ldx #>(d_objA2D_box)
    stx zH0
; 3:AC9C call obj_set_hitbox
    jsr z_obj_set_hitbox
; 3:AC9F ld   (ix+017h),000h
    ldy #$17
    cla
    sta (zIX),y
; 3:ACA3 ld   (ix+074h),001h
    ldy #$74
    lda #$01
    sta (zIX),y
; 3:ACA7 ld   a,(ix+000h)
    lda (zIX)
; 3:ACAA cp   02dh
    cmp #$2D
; 3:ACAC ld   hl,0000ah
    php
    ldx #<($000A)
    stx zL0
    stz zH0
    plp
; 3:ACAF jr   z,L_ACB4
    beq z_L_ACB4
; 3:ACB1 ld   hl,00001h
    ldx #<($0001)
    stx zL0
    stz zH0
z_L_ACB4:
; 3:ACB4 call add_score
    jsr z_add_score
; 3:ACB7 ld   hl,objA2D_param
    ldx #<(d_objA2D_param)
    stx zL0
    ldx #>(d_objA2D_param)
    stx zH0
; 3:ACBA call obj_load_motion_template
    jsr z_obj_load_motion_template
; 3:ACBD ld   a,(ix+005h)
    ldy #$05
    lda (zIX),y
; 3:ACC0 cp   080h
    cmp #$80
; 3:ACC2 ret  c
    bcs r77
    rts
r77:
; 3:ACC3 jp   neg_vx
    jmp z_neg_vx
z_objA_upd_2D:
; 3:ACD5 ld   a,(ix+000h)
    lda (zIX)
; 3:ACD8 cp   02dh
    cmp #$2D
; 3:ACDA ld   b,004h
    php
    ldx #$04
    stx zB0
    plp
; 3:ACDC ld   de,objA2D_colour
    php
    ldx #<(d_objA2D_colour)
    stx zE0
    ldx #>(d_objA2D_colour)
    stx zD0
    plp
; 3:ACDF call z,anim_colors
    bne r78
    jsr z_anim_colors
r78:
; 3:ACE2 call obj_a2d_count_fire_presses
    jsr z_obj_a2d_count_fire_presses
; 3:ACE5 call obj_a2d_oscillate_x
    jsr z_obj_a2d_oscillate_x
; 3:ACE8 ld   a,(g_player_state)
    lda $2600
; 3:ACEB cp   002h
    cmp #$02
; 3:ACED ret  z
    bne r79
    rts
r79:
; 3:ACEE jr   L_ACFB
    bra z_L_ACFB
z_L_ACFB:
; 3:ACFB ld   a,(g_player_draw_x)
    lda $2620
; 3:ACFE sub  (ix+005h)
    ldy #$05
    sec
    sbc (zIX),y
; 3:AD01 add  a,00ch
    clc
    adc #$0C
; 3:AD03 cp   018h
    cmp #$18
; 3:AD05 ret  nc
    bcc r80
    rts
r80:
; 3:AD06 ld   a,(g_player_draw_y)
    lda $2621
; 3:AD09 add  a,008h
    clc
    adc #$08
; 3:AD0B sub  (ix+003h)
    ldy #$03
    sec
    sbc (zIX),y
; 3:AD0E cp   020h
    cmp #$20
; 3:AD10 ret  nc
    bcc r81
    rts
r81:
; 3:AD11 ld   a,(ix+000h)
    lda (zIX)
; 3:AD14 cp   02dh
    cmp #$2D
; 3:AD16 ld   a,001h
    php
    lda #$01
    plp
; 3:AD18 jr   nz,L_AD1C
    bne z_L_AD1C
; 3:AD1A ld   a,00ah
    lda #$0A
z_L_AD1C:
; 3:AD1C ld   hl,g_powerup_currency
    ldx #<($2645)
    stx zL0
    ldx #>($2645)
    stx zH0
; 3:AD1F add  a,(hl)
    clc
    adc (zHL0)
; 3:AD20 ld   d,0c8h
    ldx #$C8
    stx zD0
; 3:AD22 cp   d
    cmp zD0
; 3:AD23 jr   c,L_AD26
    bcc z_L_AD26
; 3:AD25 ld   a,d
    lda zD0
z_L_AD26:
; 3:AD26 ld   (hl),a
    sta (zHL0)
; 3:AD27 ld   a,(ix+000h)
    lda (zIX)
; 3:AD2A cp   02dh
    cmp #$2D
; 3:AD2C ld   a,020h
    php
    lda #$20
    plp
; 3:AD2E jr   z,L_AD32
    beq z_L_AD32
; 3:AD30 ld   a,01fh
    lda #$1F
z_L_AD32:
; 3:AD32 call sound_request_filtered
    jsr sound_request_filtered
; 3:AD35 jp   obj_free
    jmp z_obj_free
z_objA_init_34:
; 3:AF1D ld   hl,objA3x_box_1
    ldx #<(d_objA3x_box_1)
    stx zL0
    ldx #>(d_objA3x_box_1)
    stx zH0
; 3:AF20 jr   L_AF39
    bra z_L_AF39
z_objA_init_35:
; 3:AF22 ld   hl,objA3x_box_2
    ldx #<(d_objA3x_box_2)
    stx zL0
    ldx #>(d_objA3x_box_2)
    stx zH0
; 3:AF25 jr   L_AF39
    bra z_L_AF39
z_objA_init_36:
; 3:AF27 ld   hl,objA3x_box_3
    ldx #<(d_objA3x_box_3)
    stx zL0
    ldx #>(d_objA3x_box_3)
    stx zH0
; 3:AF2A jr   L_AF39
    bra z_L_AF39
z_objA_init_37:
; 3:AF2C ld   hl,objA3x_box_4
    ldx #<(d_objA3x_box_4)
    stx zL0
    ldx #>(d_objA3x_box_4)
    stx zH0
; 3:AF2F jr   L_AF39
    bra z_L_AF39
z_objA_init_38:
; 3:AF31 ld   hl,objA3x_box_5
    ldx #<(d_objA3x_box_5)
    stx zL0
    ldx #>(d_objA3x_box_5)
    stx zH0
; 3:AF34 jr   L_AF39
    bra z_L_AF39
z_objA_init_39:
; 3:AF36 ld   hl,objA3x_box_0
    ldx #<(d_objA3x_box_0)
    stx zL0
    ldx #>(d_objA3x_box_0)
    stx zH0
z_L_AF39:
; 3:AF39 ld   (ix+006h),000h
    ldy #$06
    cla
    sta (zIX),y
; 3:AF3D ld   (ix+010h),037h
    ldy #$10
    lda #$37
    sta (zIX),y
; 3:AF41 jp   obj_set_hitbox_kind3
    jmp z_obj_set_hitbox_kind3
z_kill_small_enemies:
; 3:AF5C ld   hl,g_enemyA
    ldx #<($3400)
    stx zL0
    ldx #>($3400)
    stx zH0
; 3:AF5F ld   b,00ah
    ldx #$0A
    stx zB0
z_L_AF61:
; 3:AF61 ld   a,(hl)
    lda (zHL0)
; 3:AF62 and  a
; 3:AF63 jr   z,L_AF73
    beq z_L_AF73
; 3:AF65 cp   01bh
    cmp #$1B
; 3:AF67 jr   nc,L_AF73
    bcs z_L_AF73
; 3:AF69 push bc
    ldx zB0
    phx
    ldx zC0
    phx
; 3:AF6A push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 3:AF6B push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 3:AF6C pop  ix
    plx
    stx zIX
    plx
    stx zIX+1
; 3:AF6E call obj_turn_into_explosion
    jsr z_obj_turn_into_explosion
; 3:AF71 pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 3:AF72 pop  bc
    plx
    stx zC0
    plx
    stx zB0
z_L_AF73:
; 3:AF73 ld   de,00080h
    ldx #<($0080)
    stx zE0
    stz zD0
; 3:AF76 add  hl,de
    clc
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
; 3:AF77 djnz L_AF61
    dec zB0
    bne z_L_AF61
; 3:AF79 ret
    rts
z_burst_8way:
; 3:B625 ld   hl,g_enemy_shots
    ldx #<($3900)
    stx zL0
    ldx #>($3900)
    stx zH0
; 3:B628 ld   de,00080h
    ldx #<($0080)
    stx zE0
    stz zD0
; 3:B62B ld   bc,00804h
    ldx #<($0804)
    stx zC0
    ldx #>($0804)
    stx zB0
; 3:B62E xor  a
    cla
z_L_B62F:
; 3:B62F cp   (hl)
    cmp (zHL0)
; 3:B630 jr   nz,L_B635
    bne z_L_B635
; 3:B632 dec  c
    dec zC0
; 3:B633 jr   z,L_B639
    beq z_L_B639
z_L_B635:
; 3:B635 add  hl,de
    clc
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
; 3:B636 djnz L_B62F
    dec zB0
    bne z_L_B62F
; 3:B638 ret
    rts
z_L_B639:
; 3:B639 ld   a,001h
    lda #$01
; 3:B63B ld   (g_shot_near_ok),a
    sta $3D1A
; 3:B63E call obj_free
    jsr z_obj_free
; 3:B641 ld   b,008h
    ldx #$08
    stx zB0
; 3:B643 ld   hl,tbl_burst_8way
    ldx #<(d_tbl_burst_8way)
    stx zL0
    ldx #>(d_tbl_burst_8way)
    stx zH0
z_L_B646:
; 3:B646 push bc
    ldx zB0
    phx
    ldx zC0
    phx
; 3:B647 ld   a,c
; 3:B648 ld   e,(hl)
    lda (zHL0)
    sta zE0
; 3:B649 inc  hl
    inc zL0
    bne m82
    inc zH0
m82:
; 3:B64A ld   d,(hl)
    lda (zHL0)
    sta zD0
; 3:B64B inc  hl
    inc zL0
    bne m83
    inc zH0
m83:
; 3:B64C ld   c,(hl)
    lda (zHL0)
    sta zC0
; 3:B64D inc  hl
    inc zL0
    bne m84
    inc zH0
m84:
; 3:B64E ld   b,(hl)
    lda (zHL0)
    sta zB0
; 3:B64F push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 3:B650 ld   h,b
    ldx zB0
    stx zH0
; 3:B651 ld   l,c
    ldx zC0
    stx zL0
; 3:B652 ld   b,(ix+005h)
    ldy #$05
    lda (zIX),y
    sta zB0
; 3:B655 ld   c,(ix+003h)
    ldy #$03
    lda (zIX),y
    sta zC0
; 3:B658 ld   a,003h
    lda #$03
; 3:B65A call enemy_fire_params
    jsr z_enemy_fire_params
; 3:B65D pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 3:B65E pop  bc
    plx
    stx zC0
    plx
    stx zB0
; 3:B65F inc  hl
    inc zL0
    bne m85
    inc zH0
m85:
; 3:B660 djnz L_B646
    dec zB0
    bne z_L_B646
; 3:B662 xor  a
    cla
; 3:B663 ld   (g_shot_near_ok),a
    sta $3D1A
; 3:B666 ld   a,(g_snd_ch0_id)
    lda $2212
; 3:B669 or   a
; 3:B66A ret  z
    bne r86
    rts
r86:
; 3:B66B ld   a,01eh
    lda #$1E
; 3:B66D jp   sound_request_filtered
    jmp sound_request_filtered
z_objB_upd_06:
; 3:BD08 call objB_flush_pending_parts
    jsr z_objB_flush_pending_parts
; 3:BD0B ld   a,(ix+001h)
    ldy #$01
    lda (zIX),y
; 3:BD0E dec  a
    dec a
; 3:BD0F jr   z,L_BD40
    beq z_L_BD40
; 3:BD11 jp   p,L_BD78
    bmi *+5
    jmp z_L_BD78
; 3:BD14 ld   de,00101h
    ldx #<($0101)
    stx zE0
    ldx #>($0101)
    stx zD0
; 3:BD17 ld   hl,00001h
    ldx #<($0001)
    stx zL0
    stz zH0
; 3:BD1A ld   a,(ix+055h)
    ldy #$55
    lda (zIX),y
; 3:BD1D call objB_hit_damage_lookup
    jsr z_objB_hit_damage_lookup
; 3:BD20 neg
    eor #$FF
    inc a
; 3:BD22 add  a,(ix+043h)
    ldy #$43
    clc
    adc (zIX),y
; 3:BD25 ld   (ix+043h),a
    sta (zIX),y
; 3:BD28 ret  nc
    bcs r87
    rts
r87:
; 3:BD29 ld   (ix+046h),0a0h
    ldy #$46
    lda #$A0
    sta (zIX),y
; 3:BD2D ld   (ix+001h),001h
    ldy #$01
    lda #$01
    sta (zIX),y
; 3:BD31 ld   (ix+056h),001h
    ldy #$56
    lda #$01
    sta (zIX),y
; 3:BD35 ld   a,013h
    lda #$13
; 3:BD37 call sound_request_filtered
    jsr sound_request_filtered
; 3:BD3A ld   hl,0000ah
    ldx #<($000A)
    stx zL0
    stz zH0
; 3:BD3D jp   add_score
    jmp z_add_score
z_L_BD40:
; 3:BD40 ld   a,(ix+029h)
    ldy #$29
    lda (zIX),y
; 3:BD43 or   a
; 3:BD44 ld   a,(ix+003h)
    php
    ldy #$03
    lda (zIX),y
    plp
; 3:BD47 jr   z,L_BD59
    beq z_L_BD59
; 3:BD49 jp   p,L_BD53
    bpl z_L_BD53
; 3:BD4C sub  040h
    sec
    sbc #$40
; 3:BD4E cp   098h
    cmp #$98
; 3:BD50 ret  nc
    bcc r88
    rts
r88:
; 3:BD51 jr   L_BD5C
    bra z_L_BD5C
z_L_BD53:
; 3:BD53 dec  a
    dec a
; 3:BD54 cp   0d8h
    cmp #$D8
; 3:BD56 ret  nc
    bcc r89
    rts
r89:
; 3:BD57 jr   L_BD5C
    bra z_L_BD5C
z_L_BD59:
; 3:BD59 cp   0d8h
    cmp #$D8
; 3:BD5B ret  nc
    bcc r90
    rts
r90:
z_L_BD5C:
; 3:BD5C ld   a,(ix+003h)
    ldy #$03
    lda (zIX),y
; 3:BD5F add  a,(ix+029h)
    ldy #$29
    clc
    adc (zIX),y
; 3:BD62 add  a,018h
    clc
    adc #$18
; 3:BD64 cp   0c0h
    cmp #$C0
; 3:BD66 ret  nc
    bcc r91
    rts
r91:
; 3:BD67 set  7,(ix+028h)
    ldy #$28
    lda (zIX),y
    ora #$80
    sta (zIX),y
; 3:BD6B set  7,(ix+038h)
    ldy #$38
    lda (zIX),y
    ora #$80
    sta (zIX),y
; 3:BD6F ld   (ix+001h),002h
    ldy #$01
    lda #$02
    sta (zIX),y
; 3:BD73 set  0,(ix+05eh)
    ldy #$5E
    lda (zIX),y
    ora #$01
    sta (zIX),y
; 3:BD77 ret
    rts
z_L_BD78:
; 3:BD78 ld   a,(ix+055h)
    ldy #$55
    lda (zIX),y
; 3:BD7B and  004h
    and #$04
; 3:BD7D ret  z
    bne r92
    rts
r92:
; 3:BD7E ld   a,(g_player_state)
    lda $2600
; 3:BD81 cp   001h
    cmp #$01
; 3:BD83 ret  z
    bne r93
    rts
r93:
; 3:BD84 cp   002h
    cmp #$02
; 3:BD86 ret  z
    bne r94
    rts
r94:
; 3:BD87 ld   a,(ix+003h)
    ldy #$03
    lda (zIX),y
; 3:BD8A add  a,(ix+029h)
    ldy #$29
    clc
    adc (zIX),y
; 3:BD8D ld   c,a
    sta zC0
; 3:BD8E sub  020h
    sec
    sbc #$20
; 3:BD90 cp   0a0h
    cmp #$A0
; 3:BD92 ret  nc
    bcc r95
    rts
r95:
; 3:BD93 ld   a,(ix+005h)
    ldy #$05
    lda (zIX),y
; 3:BD96 add  a,(ix+02ah)
    ldy #$2A
    clc
    adc (zIX),y
; 3:BD99 add  a,008h
    clc
    adc #$08
; 3:BD9B ld   (g_player_x),a
    sta $2609
; 3:BD9E ld   a,c
    lda zC0
; 3:BD9F add  a,008h
    clc
    adc #$08
; 3:BDA1 ld   (g_player_y),a
    sta $260B
; 3:BDA4 ld   (ix+055h),000h
    ldy #$55
    cla
    sta (zIX),y
; 3:BDA8 ld   a,002h
    lda #$02
; 3:BDAA ld   (g_ram_timer),a
    sta $2660
; 3:BDAD ld   a,027h
    lda #$27
; 3:BDAF call sound_request_filtered
    jsr sound_request_filtered
; 3:BDB2 jp   obj_b_free
    jmp z_obj_b_free
z_objB_init_06:
; 3:BDB5 call obj_b_init_slot
    jsr z_obj_b_init_slot
; 3:BDB8 ld   (ix+043h),001h
    ldy #$43
    lda #$01
    sta (zIX),y
; 3:BDBC ld   de,objB06_part_rec
    ldx #<(d_objB06_part_rec)
    stx zE0
    ldx #>(d_objB06_part_rec)
    stx zD0
; 3:BDBF call obj_b_load_part
    jsr z_obj_b_load_part
; 3:BDC2 ld   de,objB06_part_rec
    ldx #<(d_objB06_part_rec)
    stx zE0
    ldx #>(d_objB06_part_rec)
    stx zD0
; 3:BDC5 call obj_b_load_next_part
    jsr z_obj_b_load_next_part
; 3:BDC8 ld   de,objB06_part_rec
    ldx #<(d_objB06_part_rec)
    stx zE0
    ldx #>(d_objB06_part_rec)
    stx zD0
; 3:BDCB call obj_b_load_next_part
    jsr z_obj_b_load_next_part
; 3:BDCE ld   de,objB06_part_rec
    ldx #<(d_objB06_part_rec)
    stx zE0
    ldx #>(d_objB06_part_rec)
    stx zD0
; 3:BDD1 call obj_b_load_next_part
    jsr z_obj_b_load_next_part
; 3:BDD4 ld   (ix+036h),060h
    ldy #$36
    lda #$60
    sta (zIX),y
; 3:BDD8 ld   (ix+035h),090h
    ldy #$35
    lda #$90
    sta (zIX),y
; 3:BDDC ld   (ix+03eh),070h
    ldy #$3E
    lda #$70
    sta (zIX),y
; 3:BDE0 ld   (ix+03dh),090h
    ldy #$3D
    lda #$90
    sta (zIX),y
; 3:BDE4 call obj_b_list_terminate
    jsr z_obj_b_list_terminate
; 3:BDE7 ld   de,objB06_hitbox_rec
    ldx #<(d_objB06_hitbox_rec)
    stx zE0
    ldx #>(d_objB06_hitbox_rec)
    stx zD0
; 3:BDEA call obj_b_load_hitbox
    jsr z_obj_b_load_hitbox
; 3:BDED call obj_b_list_terminate
    jsr z_obj_b_list_terminate
; 3:BDF0 ld   a,(g_spawn_param)
    lda $2906
; 3:BDF3 ld   c,a
    sta zC0
; 3:BDF4 and  0f8h
    and #$F8
; 3:BDF6 ld   (ix+005h),a
    ldy #$05
    sta (zIX),y
; 3:BDF9 xor  c
    eor zC0
; 3:BDFA and  003h
    and #$03
; 3:BDFC xor  001h
    eor #$01
; 3:BDFE ld   c,a
    sta zC0
; 3:BDFF ld   a,040h
    lda #$40
; 3:BE01 rr   c
    lsr zC0
; 3:BE03 jr c,P_BE07
    bcc j96
    sec
    bra z_P_BE07
j96:
; 3:BE05 neg
    eor #$FF
    clc
    adc #$01
    bcs n97a
    sec
    bra n97b
n97a: clc
n97b:
z_P_BE07:
; 3:BE07 rr c
    ror zC0
; 3:BE09 jr   c,L_BE13
    bcs z_L_BE13
; 3:BE0B add  a,(ix+029h)
    ldy #$29
    clc
    adc (zIX),y
; 3:BE0E ld   (ix+029h),a
    sta (zIX),y
; 3:BE11 jr   L_BE19
    bra z_L_BE19
z_L_BE13:
; 3:BE13 add  a,(ix+02ah)
    ldy #$2A
    clc
    adc (zIX),y
; 3:BE16 ld   (ix+02ah),a
    sta (zIX),y
z_L_BE19:
; 3:BE19 ld   a,(ix+02ah)
    ldy #$2A
    lda (zIX),y
; 3:BE1C ld   (ix+03ah),a
    ldy #$3A
    sta (zIX),y
; 3:BE1F ld   a,(ix+029h)
    ldy #$29
    lda (zIX),y
; 3:BE22 ld   (ix+039h),a
    ldy #$39
    sta (zIX),y
; 3:BE25 ld   (ix+036h),060h
    ldy #$36
    lda #$60
    sta (zIX),y
; 3:BE29 ld   (ix+035h),090h
    ldy #$35
    lda #$90
    sta (zIX),y
; 3:BE2D ld   (ix+03eh),070h
    ldy #$3E
    lda #$70
    sta (zIX),y
; 3:BE31 ld   (ix+03dh),090h
    ldy #$3D
    lda #$90
    sta (zIX),y
; 3:BE35 ret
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
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
; 0:4843 ld   (g_score),hl
    ldx zL0
    stx $2358
    ldx zH0
    stx $2358+1
; 0:4846 ret  nc
    bcs r98
    rts
r98:
; 0:4847 ld   a,(g_score_hi)
    lda $235A
; 0:484A inc  a
    inc a
; 0:484B ld   (g_score_hi),a
    sta $235A
; 0:484E ret
    rts
z_gate_warp:
; 1:6077 ld   a,(ix+014h)
    ldy #$14
    lda (zIX),y
z_gate_warp_by_index:
; 1:607A push af
    pha
    php
; 1:607B ld   a,009h
; 1:607D call set_bank_A000
; 1:6080 pop  af
    ply
    pla
; 1:6081 ld   de,tbl_gate_dest
    ldx #<(d_tbl_gate_dest)
    stx zE0
    ldx #>(d_tbl_gate_dest)
    stx zD0
; 1:6084 ld   l,a
    sta zL0
; 1:6085 ld   h,000h
    stz zH0
; 1:6087 add  hl,hl
    asl zL0
    rol zH0
; 1:6088 ld   b,h
    ldx zH0
    stx zB0
; 1:6089 ld   c,l
    ldx zL0
    stx zC0
; 1:608A add  hl,hl
    asl zL0
    rol zH0
; 1:608B add  hl,bc
    clc
    lda zL0
    adc zC0
    sta zL0
    lda zH0
    adc zB0
    sta zH0
; 1:608C add  hl,de
    clc
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
; 1:608D ld   de,g_restart_flag
    ldx #<($2585)
    stx zE0
    ldx #>($2585)
    stx zD0
; 1:6090 ex   de,hl
    ldx zL0
    ldy zE0
    stx zE0
    sty zL0
    ldx zH0
    ldy zD0
    stx zD0
    sty zH0
; 1:6091 set  7,(hl)
    lda (zHL0)
    ora #$80
    sta (zHL0)
; 1:6093 ex   de,hl
    ldx zL0
    ldy zE0
    stx zE0
    sty zL0
    ldx zH0
    ldy zD0
    stx zD0
    sty zH0
; 1:6094 inc  de
    inc zE0
    bne m99
    inc zD0
m99:
; 1:6095 ldi
    lda (zHL0)
    sta (zDE0)
    inc zL0
    bne m100l
    inc zH0
m100l:
    inc zE0
    bne m100e
    inc zD0
m100e:
    ldx zC0
    bne m100c
    dec zB0
m100c:
    dec zC0
; 1:6097 ldi
    lda (zHL0)
    sta (zDE0)
    inc zL0
    bne m101l
    inc zH0
m101l:
    inc zE0
    bne m101e
    inc zD0
m101e:
    ldx zC0
    bne m101c
    dec zB0
m101c:
    dec zC0
; 1:6099 ldi
    lda (zHL0)
    sta (zDE0)
    inc zL0
    bne m102l
    inc zH0
m102l:
    inc zE0
    bne m102e
    inc zD0
m102e:
    ldx zC0
    bne m102c
    dec zB0
m102c:
    dec zC0
; 1:609B ldi
    lda (zHL0)
    sta (zDE0)
    inc zL0
    bne m103l
    inc zH0
m103l:
    inc zE0
    bne m103e
    inc zD0
m103e:
    ldx zC0
    bne m103c
    dec zB0
m103c:
    dec zC0
; 1:609D ldi
    lda (zHL0)
    sta (zDE0)
    inc zL0
    bne m104l
    inc zH0
m104l:
    inc zE0
    bne m104e
    inc zD0
m104e:
    ldx zC0
    bne m104c
    dec zB0
m104c:
    dec zC0
; 1:609F ldi
    lda (zHL0)
    sta (zDE0)
    dec zC0
; 1:60A1 ld   a,003h
; 1:60A3 jp   set_bank_A000
    rts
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
    bne m106
    inc zH1
m106:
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
    jmp z_objA_init_2C
z_objA_init_2C_x:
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
    stx zB1
    plp
; 1:69E2 jr   z,L_69EA
    beq z_L_69EA_x
; 1:69E4 ld   b,022h
    ldx #$22
    stx zB1
; 1:69E6 ld   (ix+062h),000h
    cla
    sta (zIX),y
z_L_69EA_x:
; 1:69EA ld   a,(g_D400)
    lda $3D00
; 1:69ED and  a
; 1:69EE ld   a,b
    php
    lda zB1
    plp
; 1:69EF call z,sound_request
    bne r107
    jsr sound_request
r107:
; 1:69F2 ret
    rts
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
    bne r108
    rts
r108:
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
    tax
    lda t_1_6E7E_x_b,x
    sax
    asl a
    tay
    lda t_1_6E7E_x,y
    sta zFar
    lda t_1_6E7E_x+1,y
    sta zFar+1
    sax
    jmp far_call
z_copy6_to_ix:
; 1:7068 ld   bc,00006h
    ldx #<($0006)
    stx zC0
    stz zB0
; 1:706B push ix
    ldx zIX+1
    phx
    ldx zIX
    phx
; 1:706D pop  de
    plx
    stx zE0
    plx
    stx zD0
; 1:706E ldir
    sax
    jsr n_ldir0
    sax
; 1:7070 ret
    rts
z_obj_load_motion_template_x:
; 1:7071 ld   bc,0000bh
    ldx #<($000B)
    stx zC1
    stz zB1
; 1:7074 push ix
    ldx zIX+1
    phx
    ldx zIX
    phx
; 1:7076 pop  de
    plx
    stx zE1
    plx
    stx zD1
; 1:7077 ld   a,e
    lda zE1
; 1:7078 add  a,007h
    clc
    adc #$07
; 1:707A ld   e,a
    sta zE1
; 1:707B ldir
    sax
    jsr n_ldir1
    sax
; 1:707D ret
    rts
z_obj_set_hitbox_kind3:
; 1:707E ld   a,003h
    lda #$03
; 1:7080 jr   L_7083
    bra z_L_7083
z_L_7083:
; 1:7083 ex   af,af'
    sta zA2
; 1:7084 push ix
    ldx zIX+1
    phx
    ldx zIX
    phx
; 1:7086 pop  de
    plx
    stx zE0
    plx
    stx zD0
; 1:7087 ld   a,070h
    lda #$70
; 1:7089 add  a,e
    clc
    adc zE0
; 1:708A ld   e,a
    sta zE0
; 1:708B ld   bc,00004h
    ldx #<($0004)
    stx zC0
    stz zB0
; 1:708E ldir
    sax
    jsr n_ldir0
    sax
; 1:7090 ex   af,af'
    ldx zA2
    sta zA2
    txa
; 1:7091 ld   (de),a
    sta (zDE0)
; 1:7092 ret
    rts
z_neg_vx_x:
; 1:7097 ld   a,00ah
    lda #$0A
; 1:7099 jr   L_70A1
    bra z_L_70A1_x
z_L_70A1_x:
; 1:70A1 push ix
    ldx zIX+1
    phx
    ldx zIX
    phx
; 1:70A3 pop  hl
    plx
    stx zL1
    plx
    stx zH1
; 1:70A4 call add_hl_a
    jsr z_add_hl_a_x
; 1:70A7 ld   d,(hl)
    lda (zHL1)
    sta zD1
; 1:70A8 dec  hl
    ldx zL1
    bne m109
    dec zH1
m109:
    dec zL1
; 1:70A9 ld   e,(hl)
    lda (zHL1)
    sta zE1
; 1:70AA call neg_de
    jsr z_neg_de_x
; 1:70AD ld   (hl),e
    sax
    lda zE1
    sta (zHL1)
    sax
; 1:70AE inc  hl
    inc zL1
    bne m110
    inc zH1
m110:
; 1:70AF ld   (hl),d
    sax
    lda zD1
    sta (zHL1)
    sax
; 1:70B0 ret
    rts
z_free_if_near_after_column_change_x:
; 1:7117 ld   a,(g_column_change_timer)
    lda $25C8
; 1:711A dec  a
    dec a
; 1:711B cp   020h
    cmp #$20
; 1:711D ret  nc
    bcc r111
    rts
r111:
; 1:711E ld   bc,04020h
    ldx #<($4020)
    stx zC1
    ldx #>($4020)
    stx zB1
z_free_if_within_bc_x:
; 1:7121 call abs_dy_player
    jsr z_abs_dy_player_x
; 1:7124 cp   b
    cmp zB1
; 1:7125 ret  nc
    bcc r112
    rts
r112:
; 1:7126 call abs_dx_player
    jsr z_abs_dx_player_x
; 1:7129 cp   c
    cmp zC1
; 1:712A ret  nc
    bcc r113
    rts
r113:
; 1:712B jp   obj_free
    jmp z_obj_free_x
z_aim_velocity_at_point_x:
; 1:7169 ld   (g_scratch),a
    sta $3F00
; 1:716C ld   a,b
    lda zB1
; 1:716D ld   (0e80bh),a
    sta $3F0B
; 1:7170 ld   a,c
    lda zC1
; 1:7171 ld   (0e80ah),a
    sta $3F0A
; 1:7174 ld   d,(ix+005h)
    ldy #$05
    lda (zIX),y
    sta zD1
; 1:7177 ld   e,(ix+003h)
    ldy #$03
    lda (zIX),y
    sta zE1
; 1:717A call calc_aim_angle_to_point
    jsr z_calc_aim_angle_to_point_x
; 1:717D call aim_velocity_from_angle
    jsr z_aim_velocity_from_angle_x
; 1:7180 call set_vx
    jsr z_set_vx_x
; 1:7183 ex   de,hl
    ldx zL1
    ldy zE1
    stx zE1
    sty zL1
    ldx zH1
    ldy zD1
    stx zD1
    sty zH1
; 1:7184 jp   set_vy
    jmp z_set_vy_x
z_aim_velocity_at_player_x:
; 1:7187 call calc_aimed_velocity_with_speed
    jsr z_calc_aimed_velocity_with_speed_x
; 1:718A call set_vx
    jsr z_set_vx_x
; 1:718D ex   de,hl
    ldx zL1
    ldy zE1
    stx zE1
    sty zL1
    ldx zH1
    ldy zD1
    stx zD1
    sty zH1
; 1:718E jp   set_vy
    jmp z_set_vy_x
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
    jsr vdp_copy_rect_wrap_sy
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
    jmp vdp_copy_rect_wrap_dy
z_obj_b_part_copy_page1_transparent_x:
; 1:7699 exx
; 1:769A call obj_b_part_read_copy_params
    jsr z_obj_b_part_read_copy_params
; 1:769D ld   a,048h
    lda #$48
; 1:769F jp   vdp_copy_logical_wrap_dy
    rmb0 zXP
    jmp vdp_copy_logical_wrap_dy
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
    jsr vdp_copy_rect_wrap_dy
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
    jmp vdp_fill_rect_wrap_dy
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
    bcc r114
    smb0 zXP
    rts
r114:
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
z_set_vy_x:
; 1:792A ld   (ix+007h),e
    ldy #$07
    lda zE1
    sta (zIX),y
; 1:792D ld   (ix+008h),d
    ldy #$08
    lda zD1
    sta (zIX),y
; 1:7930 ret
    rts
z_set_vx_x:
; 1:7931 ld   (ix+009h),e
    ldy #$09
    lda zE1
    sta (zIX),y
; 1:7934 ld   (ix+00ah),d
    ldy #$0A
    lda zD1
    sta (zIX),y
; 1:7937 ret
    rts
z_item_fx_02_screen_clear_x:
; 1:7F04 ld   a,001h
    lda #$01
; 1:7F06 ld   (g_mass_destroy_req),a
    sta $24B8
; 1:7F09 ret
    rts
z_item_fx_0D_scroll_stop_x:
; 1:7F0A call item_count_inc
    jsr z_item_count_inc_x
; 1:7F0D ld   (hl),05ah
    lda #$5A
    sta (zHL1)
; 1:7F0F ld   a,(g_snd_save_lock)
    lda $22F2
; 1:7F12 or   a
; 1:7F13 ret  nz
    beq r115
    rts
r115:
; 1:7F14 ld   a,04ch
    lda #$4C
; 1:7F16 jp   sound_request_filtered
    jmp sound_request_filtered
z_item_fx_03_invincible_x:
; 1:7F19 xor  a
    cla
; 1:7F1A ld   (g_ram_timer),a
    sta $2660
; 1:7F1D jr   item_fx_set_timer_13
    bra z_item_fx_set_timer_13_x
z_item_fx_05_ram_invincible_x:
; 1:7F1F xor  a
    cla
; 1:7F20 ld   (g_invincible_timer),a
    sta $2658
z_item_fx_set_timer_13_x:
; 1:7F23 call item_count_inc
    jsr z_item_count_inc_x
; 1:7F26 ld   (hl),00dh
    lda #$0D
    sta (zHL1)
; 1:7F28 ld   a,018h
    lda #$18
; 1:7F2A jp   sound_request_filtered
    jmp sound_request_filtered
z_item_fx_counter_01_0C_x:
; 1:7F2D call item_count_inc
    jsr z_item_count_inc_x
; 1:7F30 call c,noop_hook_item_counter
    bcc r116
    jsr z_noop_hook_item_counter_x
r116:
; 1:7F33 ld   a,018h
    lda #$18
; 1:7F35 jp   sound_request_filtered
    jmp sound_request_filtered
z_item_fx_0A_0B_map_x:
; 1:7F38 call item_count_inc
    jsr z_item_count_inc_x
; 1:7F3B ret  nc
    bcs r117
    rts
r117:
; 1:7F3C inc  hl
    inc zL1
    bne m118
    inc zH1
m118:
; 1:7F3D ld   a,(g_stage)
    lda $2581
; 1:7F40 ld   b,a
    sta zB1
; 1:7F41 call bit_mask_from_index
    jsr z_bit_mask_from_index_x
; 1:7F44 or   (hl)
    ora (zHL1)
; 1:7F45 ld   (hl),a
    sta (zHL1)
; 1:7F46 ld   a,018h
    lda #$18
; 1:7F48 jp   sound_request_filtered
    jmp sound_request_filtered
z_item_fx_0E_warp_ticket_x:
; 1:7F4B call item_count_inc
    jsr z_item_count_inc_x
; 1:7F4E ld   a,018h
    lda #$18
; 1:7F50 jp   sound_request_filtered
    jmp sound_request_filtered
z_item_fx_count_only_x:
; 1:7F53 call item_count_inc
    jsr z_item_count_inc_x
; 1:7F56 ld   a,018h
    lda #$18
; 1:7F58 jp   sound_request_filtered
    jmp sound_request_filtered
z_item_fx_04_shot_power_x:
; 1:7FA1 call item_count_inc
    jsr z_item_count_inc_x
; 1:7FA4 ld   a,018h
    lda #$18
; 1:7FA6 call sound_request_filtered
    jsr sound_request_filtered
; 1:7FA9 ld   a,(g_shot_power)
    lda $265C
; 1:7FAC ld   de,tbl_shot_power
    ldx #<(d_tbl_shot_power)
    stx zE1
    ldx #>(d_tbl_shot_power)
    stx zD1
; 1:7FAF call read_word_table_de
    jsr z_read_word_table_de_x
; 1:7FB2 ld   a,e
    lda zE1
; 1:7FB3 ld   (g_shot_max),a
    sta $264A
; 1:7FB6 ld   a,d
    lda zD1
; 1:7FB7 ld   (g_shot_lifetime),a
    sta $2642
; 1:7FBA ret
    rts
z_player_shot15_init_then_move_x:
; 2:91C2 ld   a,(ix+001h)
    ldy #$01
    lda (zIX),y
; 2:91C5 or   a
; 2:91C6 jr   nz,player_shot_move_xy
    bne z_player_shot_move_xy_x
; 2:91C8 ld   a,(g_weapon6_angle)
    lda $2648
; 2:91CB and  007h
    and #$07
; 2:91CD add  a,a
    asl a
; 2:91CE ld   de,tbl_shot6_speed
    ldx #<(d_tbl_shot6_speed)
    stx zE1
    ldx #>(d_tbl_shot6_speed)
    stx zD1
; 2:91D1 call read_word_table_de
    jsr z_read_word_table_de_x
; 2:91D4 ld   (ix+006h),e
    ldy #$06
    lda zE1
    sta (zIX),y
; 2:91D7 ld   (ix+007h),d
    ldy #$07
    lda zD1
    sta (zIX),y
; 2:91DA inc  hl
    inc zL1
    bne m119
    inc zH1
m119:
; 2:91DB ld   e,(hl)
    lda (zHL1)
    sta zE1
; 2:91DC inc  hl
    inc zL1
    bne m120
    inc zH1
m120:
; 2:91DD ld   d,(hl)
    lda (zHL1)
    sta zD1
; 2:91DE ld   (ix+008h),e
    ldy #$08
    lda zE1
    sta (zIX),y
; 2:91E1 ld   (ix+009h),d
    ldy #$09
    lda zD1
    sta (zIX),y
; 2:91E4 inc  (ix+001h)
    ldy #$01
    lda (zIX),y
    inc a
    sta (zIX),y
; 2:91E7 ret
    smb0 zXP
    rts
z_player_shot_move_stop_vx_at_wall_x:
; 2:91E8 call player_shot_move_xy
    jsr z_player_shot_move_xy_x
; 2:91EB jr   L_921E
    jmp z_L_921E
z_player_shot_move_xy_x:
; 2:91ED exx
; 2:91EE push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 2:91EF call player_shot_terrain_interact
    jsr z_player_shot_terrain_interact
; 2:91F2 pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 2:91F3 inc  l
    inc zL0
; 2:91F4 inc  l
    inc zL0
; 2:91F5 inc  l
    inc zL0
; 2:91F6 inc  l
    inc zL0
; 2:91F7 ld   e,(hl)
    lda (zHL0)
    sta zE0
; 2:91F8 inc  l
    inc zL0
; 2:91F9 ld   d,(hl)
    lda (zHL0)
    sta zD0
; 2:91FA inc  l
    inc zL0
; 2:91FB inc  l
    inc zL0
; 2:91FC inc  l
    inc zL0
; 2:91FD ld   (0e804h),hl
    ldx zL0
    stx $3F04
    ldx zH0
    stx $3F04+1
; 2:9200 ld   (0e806h),de
    ldx zE0
    stx $3F06
    ldx zD0
    stx $3F06+1
; 2:9204 ld   c,(hl)
    lda (zHL0)
    sta zC0
; 2:9205 inc  l
    inc zL0
; 2:9206 ld   b,(hl)
    lda (zHL0)
    sta zB0
; 2:9207 ex   de,hl
    ldx zL0
    ldy zE0
    stx zE0
    sty zL0
    ldx zH0
    ldy zD0
    stx zD0
    sty zH0
; 2:9208 add  hl,bc
    clc
    lda zL0
    adc zC0
    sta zL0
    lda zH0
    adc zB0
    sta zH0
; 2:9209 ex   de,hl
    ldx zL0
    ldy zE0
    stx zE0
    sty zL0
    ldx zH0
    ldy zD0
    stx zD0
    sty zH0
; 2:920A dec  l
    dec zL0
; 2:920B dec  l
    dec zL0
; 2:920C dec  l
    dec zL0
; 2:920D dec  l
    dec zL0
; 2:920E ld   (hl),d
    lda zD0
    sta (zHL0)
; 2:920F dec  l
    dec zL0
; 2:9210 ld   (hl),e
    lda zE0
    sta (zHL0)
; 2:9211 dec  l
    dec zL0
; 2:9212 dec  l
    dec zL0
; 2:9213 ld   (g_scratch),de
    ldx zE0
    stx $3F00
    ldx zD0
    stx $3F00+1
; 2:9217 ld   (0e802h),bc
    ldx zC0
    stx $3F02
    ldx zB0
    stx $3F02+1
; 2:921B jp   player_shot_add_y_velocity
    bra z_player_shot_add_y_velocity
z_L_921E:
; 2:921E ld   h,b
    ldx zB0
    stx zH0
; 2:921F ld   l,c
    ldx zC0
    stx zL0
; 2:9220 add  hl,hl
    asl zL0
    rol zH0
; 2:9221 add  hl,de
    clc
    lda zL0
    adc zE0
    lda zH0
    adc zD0
    sta zH0
; 2:9222 ld   a,h
    lda zH0
; 2:9223 add  a,008h
    clc
    adc #$08
; 2:9225 ld   de,(g_scratch)
    ldx $3F00
    stx zE0
    ldx $3F00+1
    stx zD0
; 2:9229 ld   hl,(0e802h)
    ldx $3F02
    stx zL0
    ldx $3F02+1
    stx zH0
; 2:922C add  hl,hl
    asl zL0
    rol zH0
; 2:922D add  hl,de
    clc
    sax
    lda zL0
    adc zE0
    lda zH0
    adc zD0
    sta zH0
    sax
; 2:922E ld   d,h
    ldx zH0
    stx zD0
; 2:922F ld   e,a
    sta zE0
; 2:9230 call terrain_shot_block_at
    jsr z_terrain_shot_block_at
; 2:9233 ret  nc
    bcs r121
    rmb0 zXP
    rts
r121:
; 2:9234 ld   hl,(0e804h)
    ldx $3F04
    stx zL0
    ldx $3F04+1
    stx zH0
; 2:9237 xor  a
    cla
; 2:9238 ld   (hl),a
    sta (zHL0)
; 2:9239 inc  l
    inc zL0
; 2:923A ld   (hl),a
    sta (zHL0)
; 2:923B ret
    rmb0 zXP
    rts
z_player_shot_move_vertical_x:
; 2:923C exx
; 2:923D inc  l
    inc zL0
; 2:923E inc  l
    inc zL0
; 2:923F call player_shot_add_y_velocity
    jsr z_player_shot_add_y_velocity
; 2:9242 jr   L_927E
    jmp z_L_927E
z_player_shot_add_y_velocity:
; 2:9244 ld   e,(hl)
    lda (zHL0)
    sta zE0
; 2:9245 inc  l
    inc zL0
; 2:9246 ld   d,(hl)
    lda (zHL0)
    sta zD0
; 2:9247 inc  l
    inc zL0
; 2:9248 inc  l
    inc zL0
; 2:9249 inc  l
    inc zL0
; 2:924A ld   c,(hl)
    lda (zHL0)
    sta zC0
; 2:924B inc  l
    inc zL0
; 2:924C ld   b,(hl)
    lda (zHL0)
    sta zB0
; 2:924D ex   de,hl
    ldx zL0
    ldy zE0
    stx zE0
    sty zL0
    ldx zH0
    ldy zD0
    stx zD0
    sty zH0
; 2:924E add  hl,bc
    clc
    lda zL0
    adc zC0
    sta zL0
    lda zH0
    adc zB0
    sta zH0
; 2:924F ex   de,hl
    ldx zL0
    ldy zE0
    stx zE0
    sty zL0
    ldx zH0
    ldy zD0
    stx zD0
    sty zH0
; 2:9250 dec  l
    dec zL0
; 2:9251 dec  l
    dec zL0
; 2:9252 dec  l
    dec zL0
; 2:9253 dec  l
    dec zL0
; 2:9254 ld   (hl),d
    lda zD0
    sta (zHL0)
; 2:9255 dec  l
    dec zL0
; 2:9256 ld   (hl),e
    lda zE0
    sta (zHL0)
; 2:9257 ret
    rmb0 zXP
    rts
z_player_shot_orbit_player_x:
; 2:9258 exx
; 2:9259 inc  l
    inc zL0
; 2:925A inc  (hl)
    lda (zHL0)
    inc a
    sta (zHL0)
; 2:925B ld   a,(hl)
    lda (zHL0)
; 2:925C cp   080h
    cmp #$80
; 2:925E jp   z,L_928D
    beq z_L_928D
; 2:9261 and  007h
    and #$07
; 2:9263 push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 2:9264 ld   de,tbl_shot_orbit_offset
    ldx #<(d_tbl_shot_orbit_offset)
    stx zE0
    ldx #>(d_tbl_shot_orbit_offset)
    stx zD0
; 2:9267 call read_word_table_de
    jsr z_read_word_table_de
; 2:926A pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 2:926B inc  l
    inc zL0
; 2:926C inc  l
    inc zL0
; 2:926D ld   a,(g_player_draw_y)
    lda $2621
; 2:9270 add  a,e
    clc
    adc zE0
; 2:9271 add  a,0fch
    clc
    adc #$FC
; 2:9273 ld   (hl),a
    sta (zHL0)
; 2:9274 ld   e,a
; 2:9275 inc  l
    inc zL0
; 2:9276 inc  l
    inc zL0
; 2:9277 ld   a,(g_player_draw_x)
    lda $2620
; 2:927A add  a,d
    clc
    adc zD0
; 2:927B ld   (hl),a
    sta (zHL0)
; 2:927C ld   d,a
; 2:927D ret
    rmb0 zXP
    rts
z_L_927E:
; 2:927E bit  6,(ix+000h)
    lda (zIX)
    and #$40
; 2:9282 ret  nz
    beq r122
    rmb0 zXP
    rts
r122:
; 2:9283 ld   d,(ix+005h)
    ldy #$05
    lda (zIX),y
    sta zD0
; 2:9286 ld   e,(ix+003h)
    ldy #$03
    lda (zIX),y
    sta zE0
; 2:9289 call terrain_shot_block_at
    jsr z_terrain_shot_block_at
; 2:928C ret  nc
    bcs r123
    rmb0 zXP
    rts
r123:
z_L_928D:
; 2:928D ld   (ix+000h),0ffh
    lda #$FF
    sta (zIX)
; 2:9291 ret
    rmb0 zXP
    rts
z_player_shot_move_vert_break_tiles_x:
; 2:9292 call player_shot_move_vertical
    jsr z_player_shot_move_vertical_x
z_player_shot_terrain_interact:
; 2:9295 ld   a,(ix+003h)
    ldy #$03
    lda (zIX),y
; 2:9298 ld   e,a
    sta zE0
; 2:9299 ld   a,(ix+005h)
    ldy #$05
    lda (zIX),y
; 2:929C ld   d,a
    sta zD0
; 2:929D ld   (0e830h),de
    ldx zE0
    stx $3F30
    ldx zD0
    stx $3F30+1
; 2:92A1 call screen_to_ring_addr
    jsr z_screen_to_ring_addr
; 2:92A4 ld   e,(hl)
    lda (zHL0)
    sta zE0
; 2:92A5 ld d,hi(0C900h)
    ldx #>$2700
    stx zD0
; 2:92A7 ld   a,(de)
    lda (zDE0)
; 2:92A8 ld   d,a
    sta zD0
; 2:92A9 ld   (0e812h),de
    ldx zE0
    stx $3F12
    ldx zD0
    stx $3F12+1
; 2:92AD ld   de,00020h
    ldx #<($0020)
    stx zE0
    stz zD0
; 2:92B0 add  hl,de
    clc
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
; 2:92B1 res  2,h
    rmb2 zH0
; 2:92B3 ld   e,(hl)
    lda (zHL0)
    sta zE0
; 2:92B4 ld d,hi(0C900h)
    ldx #>$2700
    stx zD0
; 2:92B6 ld   a,(de)
    lda (zDE0)
; 2:92B7 ld   d,a
    sta zD0
; 2:92B8 ld   (0e814h),de
    ldx zE0
    stx $3F14
    ldx zD0
    stx $3F14+1
; 2:92BC ld   a,d
    lda zD0
; 2:92BD cp   050h
    cmp #$50
; 2:92BF jr   nz,L_92E6
    bne z_L_92E6
; 2:92C1 ld   de,(0e830h)
    ldx $3F30
    stx zE0
    ldx $3F30+1
    stx zD0
; 2:92C5 ld   a,e
    lda zE0
; 2:92C6 add  a,008h
    clc
    adc #$08
; 2:92C8 ld   e,a
    sta zE0
; 2:92C9 push de
    ldx zD0
    phx
    ldx zE0
    phx
; 2:92CA ld   a,(g_break_tile_50)
    lda $2542
; 2:92CD call ring_set_tile
    jsr z_ring_set_tile
; 2:92D0 pop  de
    plx
    stx zE0
    plx
    stx zD0
; 2:92D1 ld   hl,000b8h
    ldx #<($00B8)
    stx zL0
    stz zH0
; 2:92D4 ld   a,r
    jsr r_reg
; 2:92D6 rrca
    lsr a
; 2:92D7 jr   c,L_92DB
    bcs z_L_92DB
; 2:92D9 set  3,h
    smb3 zH0
z_L_92DB:
; 2:92DB call screen_pos_align8_scrolled
    jsr z_screen_pos_align8_scrolled
; 2:92DE ld   a,001h
    lda #$01
; 2:92E0 ld   bc,00808h
    ldx #<($0808)
    stx zC0
    ldx #>($0808)
    stx zB0
; 2:92E3 call vdp_copy_rect_wrap_dy
    jsr vdp_copy_rect_wrap_dy
z_L_92E6:
; 2:92E6 ld   a,(0e813h)
    lda $3F13
; 2:92E9 cp   061h
    cmp #$61
; 2:92EB jr   z,L_92F1
    beq z_L_92F1
; 2:92ED cp   051h
    cmp #$51
; 2:92EF jr   nz,L_9314
    bne z_L_9314
z_L_92F1:
; 2:92F1 dec  (ix+00ah)
    ldy #$0A
    lda (zIX),y
    dec a
    sta (zIX),y
; 2:92F4 call player_shot_expire_if_negative_0a
    jsr z_player_shot_expire_if_negative_0a
; 2:92F7 ld   a,(g_break_tile_51)
    lda $2540
; 2:92FA ld   de,(0e830h)
    ldx $3F30
    stx zE0
    ldx $3F30+1
    stx zD0
; 2:92FE call ring_set_tile
    jsr z_ring_set_tile
; 2:9301 ld   de,(0e830h)
    ldx $3F30
    stx zE0
    ldx $3F30+1
    stx zD0
; 2:9305 ld   hl,018b8h
    ldx #<($18B8)
    stx zL0
    ldx #>($18B8)
    stx zH0
; 2:9308 call screen_pos_align8_scrolled
    jsr z_screen_pos_align8_scrolled
; 2:930B ld   a,001h
    lda #$01
; 2:930D ld   bc,00808h
    ldx #<($0808)
    stx zC0
    ldx #>($0808)
    stx zB0
; 2:9310 call vdp_copy_rect_wrap_dy
    jsr vdp_copy_rect_wrap_dy
; 2:9313 ret
    rmb0 zXP
    rts
z_L_9314:
; 2:9314 bit  6,(ix+000h)
    lda (zIX)
    and #$40
; 2:9318 ret  nz
    beq r125
    rmb0 zXP
    rts
r125:
; 2:9319 ld   a,(0e813h)
    lda $3F13
; 2:931C rrca
    lsr a
    bcc m126
    ora #$80
m126:
; 2:931D rrca
    lsr a
    bcc m127
    ora #$80
m127:
; 2:931E rrca
    lsr a
; 2:931F ret  nc
    bcs r129
    rmb0 zXP
    rts
r129:
; 2:9320 jr   L_9333
    bra z_L_9333
z_L_9333:
; 2:9333 ld   (ix+000h),0ffh
    lda #$FF
    sta (zIX)
; 2:9337 ret
    rmb0 zXP
    rts
z_objA_init_18_x:
; 3:AA84 call free_if_near_after_column_change
    jsr z_free_if_near_after_column_change_x
; 3:AA87 ld   (ix+01ah),000h
    ldy #$1A
    cla
    sta (zIX),y
; 3:AA8B ld   hl,objA18_param
    ldx #<(d_objA18_param)
    stx zL1
    ldx #>(d_objA18_param)
    stx zH1
; 3:AA8E call obj_a18_init_common
    jsr z_obj_a18_init_common_x
; 3:AA91 ld   a,(g_rank)
    lda $25AA
; 3:AA94 ld   b,a
    sta zB1
; 3:AA95 ld   a,015h
    lda #$15
; 3:AA97 sub  b
    sec
    sbc zB1
; 3:AA98 ld   (ix+01bh),a
    ldy #$1B
    sta (zIX),y
; 3:AA9B ld   (ix+019h),a
    ldy #$19
    sta (zIX),y
; 3:AA9E ret
    rts
z_objA_init_19_x:
; 3:AAAA ld   (ix+01ah),001h
    ldy #$1A
    lda #$01
    sta (zIX),y
; 3:AAAE ld   hl,objA19_param
    ldx #<(d_objA19_param)
    stx zL1
    ldx #>(d_objA19_param)
    stx zH1
z_obj_a18_init_common_x:
; 3:AAB1 call obj_load_motion_template
    jsr z_obj_load_motion_template_x
; 3:AAB4 ld   hl,objA18_box
    ldx #<(d_objA18_box)
    stx zL1
    ldx #>(d_objA18_box)
    stx zH1
; 3:AAB7 call obj_set_hitbox
    jsr z_obj_set_hitbox_x
; 3:AABA ld   a,(g_rank)
    lda $25AA
; 3:AABD ld   b,a
    sta zB1
; 3:AABE ld   a,01ah
    lda #$1A
; 3:AAC0 sub  b
    sec
    sbc zB1
; 3:AAC1 ld   (ix+01bh),a
    ldy #$1B
    sta (zIX),y
; 3:AAC4 ld   (ix+019h),a
    ldy #$19
    sta (zIX),y
; 3:AAC7 ld   a,b
    lda zB1
; 3:AAC8 srl  a
    lsr a
; 3:AACA srl  a
    lsr a
; 3:AACC ld   b,a
    sta zB1
; 3:AACD ld   a,009h
    lda #$09
; 3:AACF sub  b
    sec
    sbc zB1
; 3:AAD0 ld   (ix+018h),a
    ldy #$18
    sta (zIX),y
; 3:AAD3 ld   (ix+017h),a
    ldy #$17
    sta (zIX),y
; 3:AAD6 ret
    rts
z_objA_init_2F_x:
; 3:AC4E ld   hl,objA2F_box
    ldx #<(d_objA2F_box)
    stx zL1
    ldx #>(d_objA2F_box)
    stx zH1
; 3:AC51 call obj_set_hitbox
    jsr z_obj_set_hitbox_x
; 3:AC54 ld   hl,objA2F_param
    ldx #<(d_objA2F_param)
    stx zL1
    ldx #>(d_objA2F_param)
    stx zH1
; 3:AC57 call obj_load_motion_template
    jsr z_obj_load_motion_template_x
; 3:AC5A ld   hl,0000ah
    ldx #<($000A)
    stx zL1
    stz zH1
; 3:AC5D jp   add_score
    jmp z_add_score_x
z_objA_init_2D_x:
; 3:AC8F ld   a,(g_cheat_big_pickups)
    lda $25E3
; 3:AC92 or   a
; 3:AC93 jr   z,L_AC99
    beq z_L_AC99_x
; 3:AC95 ld   (ix+000h),02dh
    lda #$2D
    sta (zIX)
z_L_AC99_x:
; 3:AC99 ld   hl,objA2D_box
    ldx #<(d_objA2D_box)
    stx zL1
    ldx #>(d_objA2D_box)
    stx zH1
; 3:AC9C call obj_set_hitbox
    jsr z_obj_set_hitbox_x
; 3:AC9F ld   (ix+017h),000h
    ldy #$17
    cla
    sta (zIX),y
; 3:ACA3 ld   (ix+074h),001h
    ldy #$74
    lda #$01
    sta (zIX),y
; 3:ACA7 ld   a,(ix+000h)
    lda (zIX)
; 3:ACAA cp   02dh
    cmp #$2D
; 3:ACAC ld   hl,0000ah
    php
    ldx #<($000A)
    stx zL1
    stz zH1
    plp
; 3:ACAF jr   z,L_ACB4
    beq z_L_ACB4_x
; 3:ACB1 ld   hl,00001h
    ldx #<($0001)
    stx zL1
    stz zH1
z_L_ACB4_x:
; 3:ACB4 call add_score
    jsr z_add_score_x
; 3:ACB7 ld   hl,objA2D_param
    ldx #<(d_objA2D_param)
    stx zL1
    ldx #>(d_objA2D_param)
    stx zH1
; 3:ACBA call obj_load_motion_template
    jsr z_obj_load_motion_template_x
; 3:ACBD ld   a,(ix+005h)
    ldy #$05
    lda (zIX),y
; 3:ACC0 cp   080h
    cmp #$80
; 3:ACC2 ret  c
    bcs r130
    rts
r130:
; 3:ACC3 jp   neg_vx
    jmp z_neg_vx_x
z_objA_init_34_x:
; 3:AF1D ld   hl,objA3x_box_1
    ldx #<(d_objA3x_box_1)
    stx zL1
    ldx #>(d_objA3x_box_1)
    stx zH1
; 3:AF20 jr   L_AF39
    bra z_L_AF39_x
z_objA_init_35_x:
; 3:AF22 ld   hl,objA3x_box_2
    ldx #<(d_objA3x_box_2)
    stx zL1
    ldx #>(d_objA3x_box_2)
    stx zH1
; 3:AF25 jr   L_AF39
    bra z_L_AF39_x
z_objA_init_36_x:
; 3:AF27 ld   hl,objA3x_box_3
    ldx #<(d_objA3x_box_3)
    stx zL1
    ldx #>(d_objA3x_box_3)
    stx zH1
; 3:AF2A jr   L_AF39
    bra z_L_AF39_x
z_objA_init_37_x:
; 3:AF2C ld   hl,objA3x_box_4
    ldx #<(d_objA3x_box_4)
    stx zL1
    ldx #>(d_objA3x_box_4)
    stx zH1
; 3:AF2F jr   L_AF39
    bra z_L_AF39_x
z_objA_init_38_x:
; 3:AF31 ld   hl,objA3x_box_5
    ldx #<(d_objA3x_box_5)
    stx zL1
    ldx #>(d_objA3x_box_5)
    stx zH1
; 3:AF34 jr   L_AF39
    bra z_L_AF39_x
z_objA_init_39_x:
; 3:AF36 ld   hl,objA3x_box_0
    ldx #<(d_objA3x_box_0)
    stx zL1
    ldx #>(d_objA3x_box_0)
    stx zH1
z_L_AF39_x:
; 3:AF39 ld   (ix+006h),000h
    ldy #$06
    cla
    sta (zIX),y
; 3:AF3D ld   (ix+010h),037h
    ldy #$10
    lda #$37
    sta (zIX),y
; 3:AF41 jp   obj_set_hitbox_kind3
    jmp z_obj_set_hitbox_kind3_x
z_add_score_x:
; 0:4815 push hl
    ldx zH1
    phx
    ldx zL1
    phx
; 0:4816 ld   de,(g_extend_counter)
    ldx $235B
    stx zE1
    ldx $235B+1
    stx zD1
; 0:481A add  hl,de
    clc
    sax
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
    sax
; 0:481B ld   (g_extend_counter),hl
    ldx zL1
    stx $235B
    ldx zH1
    stx $235B+1
; 0:481E ld   de,003e8h
    ldx #<($03E8)
    stx zE1
    ldx #>($03E8)
    stx zD1
; 0:4821 or   a
; 0:4822 sbc  hl,de
    sec
    sax
    lda zL1
    sbc zE1
    sta zL1
    lda zH1
    sbc zD1
    sta zH1
    sax
; 0:4824 jr   c,L_483B
    bcc z_L_483B_x
; 0:4826 ld   (g_extend_counter),hl
    ldx zL1
    stx $235B
    ldx zH1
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
    bne z_L_4833_x
; 0:4831 ld   a,099h
    lda #$99
z_L_4833_x:
; 0:4833 ld   (g_rest_bcd),a
    sta $2360
; 0:4836 ld   a,036h
    lda #$36
; 0:4838 call sound_request_filtered
    jsr sound_request_filtered
z_L_483B_x:
; 0:483B pop  hl
    plx
    stx zL1
    plx
    stx zH1
; 0:483C or   a
; 0:483D ld   de,(g_score)
    ldx $2358
    stx zE1
    ldx $2358+1
    stx zD1
; 0:4841 adc  hl,de
    clc
    sax
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
    sax
; 0:4843 ld   (g_score),hl
    ldx zL1
    stx $2358
    ldx zH1
    stx $2358+1
; 0:4846 ret  nc
    bcs r131
    rts
r131:
; 0:4847 ld   a,(g_score_hi)
    lda $235A
; 0:484A inc  a
    inc a
; 0:484B ld   (g_score_hi),a
    sta $235A
; 0:484E ret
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
    bne m132
    inc zH0
m132:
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
z_obj_free_x:
; 1:6A83 push ix
    ldx zIX+1
    phx
    ldx zIX
    phx
; 1:6A85 pop  hl
    plx
    stx zL1
    plx
    stx zH1
; 1:6A86 ld   (hl),000h
    cla
    sta (zHL1)
; 1:6A88 set  5,l
    smb5 zL1
; 1:6A8A ld   a,(hl)
    lda (zHL1)
; 1:6A8B and  a
; 1:6A8C ret  z
    bne r133
    rts
r133:
; 1:6A8D ld   b,a
    sta zB1
; 1:6A8E inc  l
    inc zL1
z_L_6A8F_x:
; 1:6A8F ld   a,(hl)
    lda (zHL1)
; 1:6A90 ld   de,g_sprite_attrs_enemyA
    ldx #<($3E28)
    stx zE1
    ldx #>($3E28)
    stx zD1
; 1:6A93 add  a,e
    clc
    adc zE1
; 1:6A94 ld   e,a
    sta zE1
; 1:6A95 ld   a,0e0h
    lda #$E0
; 1:6A97 ld   (de),a
    sta (zDE1)
; 1:6A98 ld   a,l
    lda zL1
; 1:6A99 add  a,005h
    clc
    adc #$05
; 1:6A9B ld   l,a
    sta zL1
; 1:6A9C djnz L_6A8F
    dec zB1
    bne z_L_6A8F_x
; 1:6A9E ret
    rts
z_obj_set_hitbox_kind3_x:
; 1:707E ld   a,003h
    lda #$03
; 1:7080 jr   L_7083
    bra z_L_7083_x
z_L_7083_x:
; 1:7083 ex   af,af'
    sta zA2
; 1:7084 push ix
    ldx zIX+1
    phx
    ldx zIX
    phx
; 1:7086 pop  de
    plx
    stx zE1
    plx
    stx zD1
; 1:7087 ld   a,070h
    lda #$70
; 1:7089 add  a,e
    clc
    adc zE1
; 1:708A ld   e,a
    sta zE1
; 1:708B ld   bc,00004h
    ldx #<($0004)
    stx zC1
    stz zB1
; 1:708E ldir
    sax
    jsr n_ldir1
    sax
; 1:7090 ex   af,af'
    ldx zA2
    sta zA2
    txa
; 1:7091 ld   (de),a
    sta (zDE1)
; 1:7092 ret
    rts
z_add_hl_a_x:
; 0:40A4 add  a,l
    clc
    adc zL1
; 0:40A5 ld   l,a
    sta zL1
; 0:40A6 ret  nc
    bcs r134
    rts
r134:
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
    bcs r135
    clc
    rts
r135:
; 0:40AC inc  d
    inc zD0
; 0:40AD ret
    sec
    rts
z_set_state_from_b:
; 0:43ED ld   a,b
    lda zB0
; 0:43EE jp   set_state
    jmp z_set_state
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
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
; 0:4871 ld   e,(hl)
    sax
    lda (zHL0)
    sta zE0
    sax
; 0:4872 inc  hl
    inc zL0
    bne m136
    inc zH0
m136:
; 0:4873 ld   d,(hl)
    sax
    lda (zHL0)
    sta zD0
    sax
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
    bne m137
    inc zH1
m137:
; 0:4873 ld   d,(hl)
    lda (zHL1)
    sta zD1
; 0:4874 ret
    rts
z_read_word_table_hl:
; 0:4875 add  a,a
    asl a
; 0:4876 call add_hl_a
    jsr z_add_hl_a
; 0:4879 ld   a,(hl)
    lda (zHL0)
; 0:487A inc  hl
    inc zL0
    bne m138
    inc zH0
m138:
; 0:487B ld   h,(hl)
    sax
    lda (zHL0)
    sta zH0
    sax
; 0:487C ld   l,a
    sta zL0
; 0:487D ret
    rts
z_screen_to_ring_addr:
; 0:48BF ld   a,(g_vscroll_px)
    lda $2485
; 0:48C2 add  a,e
    clc
    adc zE0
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
z_terrain_shot_block_at:
; 0:4906 call screen_to_ring_addr
    jsr z_screen_to_ring_addr
; 0:4909 ld   e,(hl)
    lda (zHL0)
    sta zE0
; 0:490A ld d,hi(0C900h)
    ldx #>$2700
    stx zD0
; 0:490C ld   a,(de)
    lda (zDE0)
; 0:490D ld   d,a
; 0:490E rrca
    lsr a
    bcc m139
    ora #$80
m139:
; 0:490F rrca
    lsr a
    bcc m140
    ora #$80
m140:
; 0:4910 rrca
    lsr a
; 0:4911 ld   a,e
; 0:4912 ret
    rts
z_terrain_shot_block_at_x:
; 0:4906 call screen_to_ring_addr
    jsr z_screen_to_ring_addr_x
; 0:4909 ld   e,(hl)
    lda (zHL1)
    sta zE1
; 0:490A ld d,hi(0C900h)
    ldx #>$2700
    stx zD1
; 0:490C ld   a,(de)
    lda (zDE1)
; 0:490D ld   d,a
; 0:490E rrca
    lsr a
    bcc m142
    ora #$80
m142:
; 0:490F rrca
    lsr a
    bcc m143
    ora #$80
m143:
; 0:4910 rrca
    lsr a
; 0:4911 ld   a,e
; 0:4912 ret
    rts
z_terrain_attr_at:
; 0:4913 call screen_to_ring_addr
    jsr z_screen_to_ring_addr
; 0:4916 ld   e,(hl)
    lda (zHL0)
    sta zE0
; 0:4917 ld d,hi(0C900h)
    ldx #>$2700
    stx zD0
; 0:4919 ld   a,(de)
    lda (zDE0)
; 0:491A ret
    rts
z_cp_hl_de:
; 0:4921 ld   a,h
    lda zH0
; 0:4922 cp   d
    cmp zD0
; 0:4923 ret  nz
    beq r145
    bcs n146a
    sec
    bra n146b
n146a: clc
n146b:
    rts
r145:
; 0:4924 ld   a,l
    lda zL0
; 0:4925 cp   e
    cmp zE0
; 0:4926 ret
    bcs n147a
    sec
    bra n147b
n147a: clc
n147b:
    rts
z_collision_all:
; 0:5CE1 call probe_add_player
    jsr z_probe_add_player
; 0:5CE4 call probe_add_shots
    jsr z_probe_add_shots
; 0:5CE7 call collide_enemyB
    jsr z_collide_enemyB_x
; 0:5CEA call collide_enemyA
    jsr z_collide_enemyA_x
    bbs0 zXP,z_i0_5CED_3927_x
; 0:5CED call collide_enemy_shots
    jsr z_collide_enemy_shots
    bbs0 zXP,z_i0_5CF0_3928_x
z_i0_5CF0_3928:
; 0:5CF0 call collide_items
    jsr z_collide_items
    bbs0 zXP,z_i0_5CF3_3929_x
z_i0_5CF3_3929:
; 0:5CF3 call player_shots_mark_hit
    jsr z_player_shots_mark_hit
; 0:5CF6 ret
    smb0 zXP
    rts
z_i0_5CED_3927_x:
; 0:5CED call collide_enemy_shots
    jsr z_collide_enemy_shots_x
    bbs0 zXP,z_i0_5CF0_3928_x
    bra z_i0_5CF0_3928
z_i0_5CF0_3928_x:
; 0:5CF0 call collide_items
    jsr z_collide_items_x
    bbs0 zXP,z_i0_5CF3_3929_x
    bra z_i0_5CF3_3929
z_i0_5CF3_3929_x:
; 0:5CF3 call player_shots_mark_hit
    jsr z_player_shots_mark_hit_x
; 0:5CF6 ret
    rmb0 zXP
    rts
z_player_in_rect_of_obj:
; 1:610C ld   a,(g_player_draw_x)
    lda $2620
; 1:610F sub  (ix+005h)
    ldy #$05
    sec
    sbc (zIX),y
; 1:6112 sub  d
    sec
    sbc zD0
; 1:6113 cp   (ix+016h)
    ldy #$16
    cmp (zIX),y
; 1:6116 ret  nc
    bcc r148
    clc
    rts
r148:
; 1:6117 ld   a,(g_player_draw_y)
    lda $2621
; 1:611A sub  (ix+003h)
    ldy #$03
    sec
    sbc (zIX),y
; 1:611D sub  e
    sec
    sbc zE0
; 1:611E cp   (ix+015h)
    ldy #$15
    cmp (zIX),y
; 1:6121 ret
    bcs n149a
    sec
    bra n149b
n149a: clc
n149b:
    rts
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
; 1:6168 ldi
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
; 1:616A ldi
    lda (zHL0)
    sta (zDE0)
    inc zL0
    bne m152l
    inc zH0
m152l:
    inc zE0
    bne m152e
    inc zD0
m152e:
    ldx zC0
    bne m152c
    dec zB0
m152c:
    dec zC0
; 1:616C ldi
    lda (zHL0)
    sta (zDE0)
    inc zL0
    bne m153l
    inc zH0
m153l:
    inc zE0
    bne m153e
    inc zD0
m153e:
    ldx zC0
    bne m153c
    dec zB0
m153c:
    dec zC0
; 1:616E ldi
    lda (zHL0)
    sta (zDE0)
    inc zL0
    bne m154l
    inc zH0
m154l:
    inc zE0
    bne m154e
    inc zD0
m154e:
    ldx zC0
    bne m154c
    dec zB0
m154c:
    dec zC0
; 1:6170 ldi
    lda (zHL0)
    sta (zDE0)
    inc zL0
    bne m155l
    inc zH0
m155l:
    inc zE0
    bne m155e
    inc zD0
m155e:
    ldx zC0
    bne m155c
    dec zB0
m155c:
    dec zC0
; 1:6172 ldi
    lda (zHL0)
    sta (zDE0)
    inc zL0
    bne m156l
    inc zH0
m156l:
    inc zE0
    bne m156e
    inc zD0
m156e:
    ldx zC0
    bne m156c
    dec zB0
m156c:
    dec zC0
; 1:6174 xor  a
    cla
; 1:6175 ld   (de),a
    sta (zDE0)
; 1:6176 inc  hl
    inc zL0
    bne m157
    inc zH0
m157:
; 1:6177 inc  e
    inc zE0
; 1:6178 ex   de,hl
    ldx zE0
    stx zL0
    ldx zD0
    stx zH0
; 1:6179 ret
    rts
z_obj_b_load_hitbox:
; 1:6184 push ix
    ldx zIX+1
    phx
    ldx zIX
    phx
; 1:6186 pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 1:6187 set  6,l
    smb6 zL0
; 1:6189 set  4,l
    smb4 zL0
; 1:618B ex   de,hl
    ldx zL0
    ldy zE0
    stx zE0
    sty zL0
    ldx zH0
    ldy zD0
    stx zD0
    sty zH0
; 1:618C ldi
    lda (zHL0)
    sta (zDE0)
    inc zL0
    bne m158l
    inc zH0
m158l:
    inc zE0
    bne m158e
    inc zD0
m158e:
    ldx zC0
    bne m158c
    dec zB0
m158c:
    dec zC0
; 1:618E ldi
    lda (zHL0)
    sta (zDE0)
    inc zL0
    bne m159l
    inc zH0
m159l:
    inc zE0
    bne m159e
    inc zD0
m159e:
    ldx zC0
    bne m159c
    dec zB0
m159c:
    dec zC0
; 1:6190 ldi
    lda (zHL0)
    sta (zDE0)
    inc zL0
    bne m160l
    inc zH0
m160l:
    inc zE0
    bne m160e
    inc zD0
m160e:
    ldx zC0
    bne m160c
    dec zB0
m160c:
    dec zC0
; 1:6192 ldi
    lda (zHL0)
    sta (zDE0)
    inc zL0
    bne m161l
    inc zH0
m161l:
    inc zE0
    bne m161e
    inc zD0
m161e:
    ldx zC0
    bne m161c
    dec zB0
m161c:
    dec zC0
; 1:6194 ldi
    lda (zHL0)
    sta (zDE0)
    inc zL0
    bne m162l
    inc zH0
m162l:
    inc zE0
    bne m162e
    inc zD0
m162e:
    ldx zC0
    bne m162c
    dec zB0
m162c:
    dec zC0
; 1:6196 inc  de
    inc zE0
    bne m163
    inc zD0
m163:
; 1:6197 ldi
    lda (zHL0)
    sta (zDE0)
    inc zL0
    bne m164l
    inc zH0
m164l:
    inc zE0
    bne m164e
    inc zD0
m164e:
    ldx zC0
    bne m164c
    dec zB0
m164c:
    dec zC0
; 1:6199 xor  a
    cla
; 1:619A ld   (de),a
    sta (zDE0)
; 1:619B inc  e
    inc zE0
; 1:619C ld   (de),a
    sta (zDE0)
; 1:619D inc  e
    inc zE0
; 1:619E inc  hl
    inc zL0
    bne m165
    inc zH0
m165:
; 1:619F inc  hl
    inc zL0
    bne m166
    inc zH0
m166:
; 1:61A0 inc  hl
    inc zL0
    bne m167
    inc zH0
m167:
; 1:61A1 ex   de,hl
    ldx zE0
    stx zL0
    ldx zD0
    stx zH0
; 1:61A2 ret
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
    bne m168l
    inc zH0
m168l:
    inc zE0
    bne m168e
    inc zD0
m168e:
    ldx zC0
    bne m168c
    dec zB0
m168c:
    dec zC0
; 1:61A6 ldi
    lda (zHL0)
    sta (zDE0)
    inc zL0
    bne m169l
    inc zH0
m169l:
    inc zE0
    bne m169e
    inc zD0
m169e:
    ldx zC0
    bne m169c
    dec zB0
m169c:
    dec zC0
; 1:61A8 ldi
    lda (zHL0)
    sta (zDE0)
    inc zL0
    bne m170l
    inc zH0
m170l:
    inc zE0
    bne m170e
    inc zD0
m170e:
    ldx zC0
    bne m170c
    dec zB0
m170c:
    dec zC0
; 1:61AA ldi
    lda (zHL0)
    sta (zDE0)
    inc zL0
    bne m171l
    inc zH0
m171l:
    inc zE0
    bne m171e
    inc zD0
m171e:
    ldx zC0
    bne m171c
    dec zB0
m171c:
    dec zC0
; 1:61AC ldi
    lda (zHL0)
    sta (zDE0)
    inc zL0
    bne m172l
    inc zH0
m172l:
    inc zE0
    bne m172e
    inc zD0
m172e:
    ldx zC0
    bne m172c
    dec zB0
m172c:
    dec zC0
; 1:61AE ldi
    lda (zHL0)
    sta (zDE0)
    inc zL0
    bne m173l
    inc zH0
m173l:
    inc zE0
    bne m173e
    inc zD0
m173e:
    ldx zC0
    bne m173c
    dec zB0
m173c:
    dec zC0
; 1:61B0 ldi
    lda (zHL0)
    sta (zDE0)
    inc zL0
    bne m174l
    inc zH0
m174l:
    inc zE0
    bne m174e
    inc zD0
m174e:
    ldx zC0
    bne m174c
    dec zB0
m174c:
    dec zC0
; 1:61B2 ldi
    lda (zHL0)
    sta (zDE0)
    inc zL0
    bne m175l
    inc zH0
m175l:
    inc zE0
    bne m175e
    inc zD0
m175e:
    ldx zC0
    bne m175c
    dec zB0
m175c:
    dec zC0
; 1:61B4 ex   de,hl
    ldx zL0
    ldy zE0
    stx zE0
    sty zL0
    ldx zH0
    ldy zD0
    stx zD0
    sty zH0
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
    bne r176
    clc
    rts
r176:
; 1:6242 bit  7,c
    tst #$80,zC0
; 1:6244 call nz,objB_part0_flush_if_visible
    beq r177
    jsr z_objB_part0_flush_if_visible
r177:
; 1:6247 bit  6,c
    tst #$40,zC0
; 1:6249 call nz,objB_part1_flush_if_visible
    beq r178
    jsr z_objB_part1_flush_if_visible
r178:
; 1:624C bit  5,c
    tst #$20,zC0
; 1:624E call nz,objB_part2_flush_if_visible
    beq r179
    jsr z_objB_part2_flush_if_visible
r179:
; 1:6251 bit  4,c
    tst #$10,zC0
; 1:6253 call nz,objB_part3_flush_if_visible
    beq r180
    jsr z_objB_part3_flush_if_visible
r180:
; 1:6256 scf
; 1:6257 ret
    sec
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
    bcc r181
    rts
r181:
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
    bcc r182
    rts
r182:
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
    bcc r183
    rts
r183:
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
    bcc r184
    rts
r184:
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
    bcc r185
    rts
r185:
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
    bcc r186
    rts
r186:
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
    bcc r187
    rts
r187:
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
    bcc r188
    rts
r188:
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
z_objB_touch_damage_player:
; 1:62D4 ld   l,a
    sta zL0
; 1:62D5 call objB_hit_damage_lookup
    jsr z_objB_hit_damage_lookup
; 1:62D8 bit  2,l
    tst #$04,zL0
; 1:62DA ret  z
    bne r189
    rts
r189:
; 1:62DB ld   hl,g_player_hp
    ldx #<($2634)
    stx zL0
    ldx #>($2634)
    stx zH0
; 1:62DE dec  (hl)
    sax
    lda (zHL0)
    dec a
    sta (zHL0)
    sax
; 1:62DF ret
    rts
z_objB_hit_damage_lookup:
; 1:62E0 or   a
    ora #$00
; 1:62E1 ret  z
    bne r190
    rts
r190:
; 1:62E2 ld   (ix+055h),000h
    ldy #$55
    sax
    cla
    sta (zIX),y
    sax
; 1:62E6 ld   (ix+05dh),000h
    ldy #$5D
    sax
    cla
    sta (zIX),y
    sax
; 1:62EA ld   (ix+065h),000h
    ldy #$65
    sax
    cla
    sta (zIX),y
    sax
; 1:62EE ld   (ix+06dh),000h
    ldy #$6D
    sax
    cla
    sta (zIX),y
    sax
; 1:62F2 ld   (ix+075h),000h
    ldy #$75
    sax
    cla
    sta (zIX),y
    sax
; 1:62F6 rrca
    lsr a
    bcc m191
    ora #$80
m191:
; 1:62F7 jr   c,L_6303
    bcs z_L_6303
; 1:62F9 rrca
    lsr a
    bcc m192
    ora #$80
m192:
; 1:62FA jr   c,L_6305
    bcs z_L_6305
; 1:62FC rrca
    lsr a
    bcc m193
    ora #$80
m193:
; 1:62FD jr   c,L_6307
    bcs z_L_6307
; 1:62FF rrca
    lsr a
    bcc m194
    ora #$80
m194:
; 1:6300 jr   c,L_6309
    bcs z_L_6309
; 1:6302 ret
    rts
z_L_6303:
; 1:6303 ld   a,d
    lda zD0
; 1:6304 ret
    rts
z_L_6305:
; 1:6305 ld   a,e
    lda zE0
; 1:6306 ret
    rts
z_L_6307:
; 1:6307 ld   a,h
    lda zH0
; 1:6308 ret
    rts
z_L_6309:
; 1:6309 ld   a,l
    lda zL0
; 1:630A ret
    rts
z_ring_set_tile:
; 1:630B ex   af,af'
    sta zA2
; 1:630C call screen_to_ring_addr
    jsr z_screen_to_ring_addr
; 1:630F ex   af,af'
    ldx zA2
    sta zA2
    txa
; 1:6310 ld   (hl),a
    sta (zHL0)
; 1:6311 ret
    rts
z_ring_set_tile_x:
; 1:630B ex   af,af'
    sta zA2
; 1:630C call screen_to_ring_addr
    jsr z_screen_to_ring_addr_x
; 1:630F ex   af,af'
    ldx zA2
    sta zA2
    txa
; 1:6310 ld   (hl),a
    sta (zHL1)
; 1:6311 ret
    rts
z_column_wrap_check:
; 1:6506 ld   a,(g_restart_mark)
    lda $25C9
; 1:6509 or   a
; 1:650A call nz,restart_record_mark_clear
    beq r195
    jsr z_restart_record_mark_clear
r195:
; 1:650D ld   a,(g_player_state)
    lda $2600
; 1:6510 cp   002h
    cmp #$02
; 1:6512 ret  z
    bne r196
    rts
r196:
; 1:6513 ld   a,(g_player_stuck)
    lda $264B
; 1:6516 or   a
; 1:6517 ret  nz
    beq r197
    rts
r197:
; 1:6518 ld   hl,g_column_change_timer
    ldx #<($25C8)
    stx zL0
    ldx #>($25C8)
    stx zH0
; 1:651B ld   a,(hl)
    lda (zHL0)
; 1:651C or   a
; 1:651D jr   z,L_6520
    beq z_L_6520
; 1:651F inc  (hl)
    lda (zHL0)
    inc a
    sta (zHL0)
z_L_6520:
; 1:6520 ld   a,(g_player_x)
    lda $2609
; 1:6523 cp   0f5h
    cmp #$F5
; 1:6525 jr   nc,L_6532
    bcs z_L_6532
; 1:6527 cp   00ch
    cmp #$0C
; 1:6529 ret  nc
    bcc r198
    rts
r198:
; 1:652A ld   d,0f2h
    ldx #$F2
    stx zD0
; 1:652C ld   a,(g_column)
    lda $2583
; 1:652F dec  a
    dec a
; 1:6530 jr   L_6538
    bra z_L_6538
z_L_6532:
; 1:6532 ld   d,00eh
    ldx #$0E
    stx zD0
; 1:6534 ld   a,(g_column)
    lda $2583
; 1:6537 inc  a
    inc a
z_L_6538:
; 1:6538 cp   003h
    cmp #$03
; 1:653A jr   c,L_653E
    bcc z_L_653E
; 1:653C ld   a,002h
    php
    lda #$02
    plp
z_L_653E:
; 1:653E jr   nz,L_6541
    bne z_L_6541
; 1:6540 xor  a
    cla
z_L_6541:
; 1:6541 ld   (g_column),a
    sta $2583
; 1:6544 call area_from_stage_column
    jsr z_area_from_stage_column
; 1:6547 ld   (g_restart_area),a
    sta $2586
; 1:654A ld   hl,(g_scroll_pos)
    ldx $2402
    stx zL0
    ldx $2402+1
    stx zH0
; 1:654D ld   (g_restart_pos),hl
    ldx zL0
    stx $2587
    ldx zH0
    stx $2587+1
; 1:6550 ld   a,d
    lda zD0
; 1:6551 ld   (g_restart_x),a
    sta $258A
; 1:6554 ld   a,080h
    lda #$80
; 1:6556 ld   (g_restart_flag),a
    sta $2585
; 1:6559 ld   hl,g_restart_mark
    ldx #<($25C9)
    stx zL0
    ldx #>($25C9)
    stx zH0
; 1:655C ld   (hl),001h
    lda #$01
    sta (zHL0)
; 1:655E ld   a,(g_player_height)
    lda $260D
; 1:6561 ld   (g_restart_height),a
    sta $258B
; 1:6564 ld   a,(g_vscroll_px)
    lda $2485
; 1:6567 and  007h
    and #$07
; 1:6569 ld   c,a
    sta zC0
; 1:656A ld   a,(g_player_y)
    lda $260B
; 1:656D add  a,c
    clc
    adc zC0
; 1:656E inc  a
    inc a
; 1:656F ld   (g_restart_y),a
    sta $2589
; 1:6572 ld   a,(g_player_y)
    lda $260B
; 1:6575 cp   0c0h
    cmp #$C0
; 1:6577 ret  c
    bcs r199
    rts
r199:
; 1:6578 ld   a,(g_restart_y)
    lda $2589
; 1:657B sub  008h
    sec
    sbc #$08
; 1:657D ld   (g_restart_y),a
    sta $2589
; 1:6580 ld   hl,(g_scroll_pos)
    ldx $2402
    stx zL0
    ldx $2402+1
    stx zH0
; 1:6583 dec  hl
    ldx zL0
    bne m200
    dec zH0
m200:
    dec zL0
; 1:6584 ld   (g_restart_pos),hl
    ldx zL0
    stx $2587
    ldx zH0
    stx $2587+1
; 1:6587 ret
    rts
z_restart_record_mark_clear:
; 1:6588 call noop_hook_restart_mark
    jsr z_noop_hook_restart_mark
; 1:658B ld   hl,g_restart_mark
    ldx #<($25C9)
    stx zL0
    ldx #>($25C9)
    stx zH0
; 1:658E ld   (hl),000h
    cla
    sta (zHL0)
; 1:6590 ret
    rts
z_noop_hook_restart_mark:
; 1:6591 ret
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
z_enemyA_update_all:
; 1:6819 call object_a_spawners
    jsr z_object_a_spawners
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
    beq r201
    jsr z_obj_screen_clear_convert
r201:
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
    beq r202
    jsr z_obj_apply_accel
r202:
; 1:683E bit  0,(ix+006h)
    ldy #$06
    lda (zIX),y
    and #$01
; 1:6842 call nz,obj_apply_velocity
    beq r203
    jsr z_obj_apply_velocity
r203:
; 1:6845 call obj_update_colors
    jsr z_obj_update_colors
; 1:6848 bit  0,(ix+068h)
    ldy #$68
    lda (zIX),y
    and #$01
; 1:684C call nz,obj_copy_pos_to_prev_slot
    beq r204
    jsr z_obj_copy_pos_to_prev_slot
r204:
; 1:684F ld   a,(ix+013h)
    ldy #$13
    lda (zIX),y
; 1:6852 and  a
; 1:6853 call nz,enemyA_on_hit
    beq r205
    jsr z_enemyA_on_hit
r205:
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
    tax
    lda t_1_6873_b,x
    sax
    asl a
    tay
    lda t_1_6873,y
    sta zFar
    lda t_1_6873+1,y
    sta zFar+1
    sax
    jmp far_call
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
z_obj_add_de_to_x:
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
    bcs r206
    rts
r206:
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
    bne m207
    inc zH0
m207:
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
    beq *+5
    jmp z_obj_turn_into_explosion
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
    beq *+5
    jmp z_obj_turn_into_explosion
; 1:6987 dec  (hl)
    lda (zHL0)
    dec a
    sta (zHL0)
; 1:6988 jr   nz,obj_turn_into_explosion
    beq *+5
    jmp z_obj_turn_into_explosion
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
    bne *+5
    jmp z_obj_turn_into_explosion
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
    jmp z_obj_turn_into_explosion
z_enemyA_on_hit_x:
; 1:6945 call obj_apply_damage
    jsr z_obj_apply_damage_x
; 1:6948 ret  nc
    bcs r208
    rts
r208:
; 1:6949 ld   a,(ix+000h)
    lda (zIX)
; 1:694C cp   01bh
    cmp #$1B
; 1:694E jr   nc,L_695E
    bcs z_L_695E_x
; 1:6950 add  a,a
    asl a
; 1:6951 ld   hl,tbl_score_by_type
    ldx #<(d_tbl_score_by_type)
    stx zL1
    ldx #>(d_tbl_score_by_type)
    stx zH1
; 1:6954 call add_hl_a
    jsr z_add_hl_a_x
; 1:6957 ld   e,(hl)
    sax
    lda (zHL1)
    sta zE1
    sax
; 1:6958 inc  hl
    inc zL1
    bne m209
    inc zH1
m209:
; 1:6959 ld   d,(hl)
    sax
    lda (zHL1)
    sta zD1
    sax
; 1:695A ex   de,hl
    ldx zE1
    stx zL1
    ldx zD1
    stx zH1
; 1:695B call add_score
    jsr z_add_score_x
z_L_695E_x:
; 1:695E ld   a,(ix+000h)
    lda (zIX)
; 1:6961 cp   001h
    cmp #$01
; 1:6963 ld   b,001h
    php
    ldx #$01
    stx zB1
    plp
; 1:6965 jr   z,L_697E
    beq z_L_697E_x
; 1:6967 cp   00eh
    cmp #$0E
; 1:6969 ld   b,004h
    php
    ldx #$04
    stx zB1
    plp
; 1:696B jr   z,L_697E
    beq z_L_697E_x
; 1:696D cp   01ah
    cmp #$1A
; 1:696F jr   nz,L_698D
    bne z_L_698D_x
; 1:6971 ld   hl,g_type1a_kill_count
    ldx #<($3D54)
    stx zL1
    ldx #>($3D54)
    stx zH1
; 1:6974 inc  (hl)
    lda (zHL1)
    inc a
    sta (zHL1)
; 1:6975 ld   a,(hl)
    lda (zHL1)
; 1:6976 and  003h
    and #$03
; 1:6978 jr   nz,obj_turn_into_explosion
    bne z_obj_turn_into_explosion_x
; 1:697A ld   a,001h
    lda #$01
; 1:697C jr   L_6994
    bra z_L_6994_x
z_L_697E_x:
; 1:697E ld   hl,g_group_left
    ldx #<($3D50)
    stx zL1
    ldx #>($3D50)
    stx zH1
; 1:6981 ld   a,(ix+015h)
    ldy #$15
    lda (zIX),y
; 1:6984 and  a
; 1:6985 jr   nz,obj_turn_into_explosion
    bne z_obj_turn_into_explosion_x
; 1:6987 dec  (hl)
    lda (zHL1)
    dec a
    sta (zHL1)
; 1:6988 jr   nz,obj_turn_into_explosion
    bne z_obj_turn_into_explosion_x
; 1:698A ld   a,b
    lda zB1
; 1:698B jr   L_6994
    bra z_L_6994_x
z_L_698D_x:
; 1:698D ld   a,(ix+015h)
    ldy #$15
    lda (zIX),y
; 1:6990 and  00fh
    and #$0F
; 1:6992 jr   z,obj_turn_into_explosion
    beq z_obj_turn_into_explosion_x
z_L_6994_x:
; 1:6994 ld   d,(ix+005h)
    ldy #$05
    sax
    lda (zIX),y
    sta zD1
    sax
; 1:6997 ld   e,(ix+003h)
    ldy #$03
    sax
    lda (zIX),y
    sta zE1
    sax
; 1:699A call item_spawn
    jsr z_item_spawn_x
z_obj_turn_into_explosion_x:
; 1:699D call obj_free
    jsr z_obj_free_x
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
    stx zL1
    plx
    stx zH1
; 1:69B7 ld   a,l
    lda zL1
; 1:69B8 add  a,021h
    clc
    adc #$21
; 1:69BA ld   l,a
    sta zL1
; 1:69BB ld   b,002h
    ldx #$02
    stx zB1
z_L_69BD_x:
; 1:69BD ld   a,(hl)
    lda (zHL1)
; 1:69BE ld   de,g_sprite_attrs_enemyA
    ldx #<($3E28)
    stx zE1
    ldx #>($3E28)
    stx zD1
; 1:69C1 add  a,e
    clc
    adc zE1
; 1:69C2 ld   e,a
    sta zE1
; 1:69C3 ld   a,0e1h
    lda #$E1
; 1:69C5 ld   (de),a
    sta (zDE1)
; 1:69C6 ld   a,l
    lda zL1
; 1:69C7 add  a,005h
    clc
    adc #$05
; 1:69C9 ld   l,a
    sta zL1
; 1:69CA djnz L_69BD
    dec zB1
    bne z_L_69BD_x
    jmp z_objA_init_2C_x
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
    bcs n210a
    sec
    bra n210b
n210a: clc
n210b:
    rts
z_obj_apply_damage_x:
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
    sta zB1
    sax
; 1:69FD bit  0,a
    bit #$01
; 1:69FF jr   z,L_6A02
    beq z_L_6A02_x
; 1:6A01 dec  b
    dec zB1
z_L_6A02_x:
; 1:6A02 bit  1,a
    bit #$02
; 1:6A04 jr   z,L_6A08
    beq z_L_6A08_x
; 1:6A06 dec  b
    dec zB1
; 1:6A07 dec  b
    dec zB1
z_L_6A08_x:
; 1:6A08 bit  3,a
    bit #$08
; 1:6A0A jr   z,L_6A0F
    beq z_L_6A0F_x
; 1:6A0C dec  b
    dec zB1
; 1:6A0D dec  b
    dec zB1
; 1:6A0E dec  b
    dec zB1
z_L_6A0F_x:
; 1:6A0F ld   (ix+012h),b
    ldy #$12
    lda zB1
    sta (zIX),y
; 1:6A12 ld   a,b
    lda zB1
; 1:6A13 inc  a
    inc a
; 1:6A14 inc  a
    inc a
; 1:6A15 cp   003h
    cmp #$03
; 1:6A17 ret
    bcs n211a
    sec
    bra n211b
n211a: clc
n211b:
    rts
z_obj_free_if_offscreen:
; 1:6A72 ld   a,(ix+003h)
    ldy #$03
    lda (zIX),y
; 1:6A75 cp   0e3h
    cmp #$E3
; 1:6A77 jr   nc,obj_free
    bcc *+5
    jmp z_obj_free
; 1:6A79 ld   a,(ix+005h)
    ldy #$05
    lda (zIX),y
; 1:6A7C cp   0f8h
    cmp #$F8
; 1:6A7E jr   nc,obj_free
    bcc *+5
    jmp z_obj_free
; 1:6A80 cp   007h
    cmp #$07
; 1:6A82 ret  nc
    bcc r212
    rts
r212:
    jmp z_obj_free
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
    beq z_obj_write_sprite_colors
; 1:6AA9 ld   a,(ix+025h)
    ldy #$25
    lda (zIX),y
; 1:6AAC and  07fh
    and #$7F
; 1:6AAE ret  nz
    beq r213
    rts
r213:
; 1:6AAF ld   de,tbl_obj_a_colors
    ldx #<(d_tbl_obj_a_colors)
    stx zE0
    ldx #>(d_tbl_obj_a_colors)
    stx zD0
; 1:6AB2 jp   obj_set_colors
    bra z_obj_set_colors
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
    bne r214
    rts
r214:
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
    bne m215
    inc zD0
m215:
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
z_obj_screen_clear_convert:
; 1:6AC1 ld   a,(g_D400)
    lda $3D00
; 1:6AC4 and  a
; 1:6AC5 ret  nz
    beq r216
    rts
r216:
; 1:6AC6 ld   a,(ix+000h)
    lda (zIX)
; 1:6AC9 cp   01bh
    cmp #$1B
; 1:6ACB ret  nc
    bcc r217
    rts
r217:
; 1:6ACC ld   a,(ix+014h)
    ldy #$14
    lda (zIX),y
; 1:6ACF and  a
; 1:6AD0 ret  z
    bne r218
    rts
r218:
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
    jmp z_set_vy
z_enemy_shot_apply_shapes:
; 1:6B18 ld   hl,g_enemy_shots
    ldx #<($3900)
    stx zL0
    ldx #>($3900)
    stx zH0
; 1:6B1B ld   b,008h
    ldx #$08
    stx zB0
; 1:6B1D jr   L_6B24
    bra z_L_6B24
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
    beq r219
    jsr z_sprite_shape_apply
r219:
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
z_enemyA_apply_shapes:
; 1:6B1F ld   hl,g_enemyA
    ldx #<($3400)
    stx zL0
    ldx #>($3400)
    stx zH0
; 1:6B22 ld   b,00ah
    ldx #$0A
    stx zB0
    bra z_L_6B24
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
    beq r220
    rts
r220:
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
    bne r221
    rts
r221:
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
    bne m222
    inc zD0
m222:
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
    bne m223l
    inc zH0
m223l:
    inc zE0
    bne m223e
    inc zD0
m223e:
    ldx zC0
    bne m223c
    dec zB0
m223c:
    dec zC0
; 1:6B67 ldi
    lda (zHL0)
    sta (zDE0)
    inc zL0
    bne m224l
    inc zH0
m224l:
    inc zE0
    bne m224e
    inc zD0
m224e:
    ldx zC0
    bne m224c
    dec zB0
m224c:
    dec zC0
; 1:6B69 ldi
    lda (zHL0)
    sta (zDE0)
    inc zL0
    bne m225l
    inc zH0
m225l:
    inc zE0
    bne m225e
    inc zD0
m225e:
    ldx zC0
    bne m225c
    dec zB0
m225c:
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
    bne m226
    inc zH1
m226:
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
    bne m227
    inc zH1
m227:
; 1:6B91 exx
; 1:6B92 ld   (hl),a
    sta (zHL0)
; 1:6B93 inc  l
    inc zL0
; 1:6B94 inc  de
    inc zE0
    bne m228
    inc zD0
m228:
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
z_enemy_shot_sprites_to_sat:
; 1:6BD1 ld   hl,g_enemy_shots
    ldx #<($3900)
    stx zL0
    ldx #>($3900)
    stx zH0
; 1:6BD4 ld   b,008h
    ldx #$08
    stx zB0
; 1:6BD6 ld   c,000h
    stz zC0
; 1:6BD8 jr   L_6BE1
    bra z_L_6BE1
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
    beq r229
    jsr z_obj_sprites_to_sat
r229:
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
    bra z_L_6BE1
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
    bne r230
    rts
r230:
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
    bne m231
    inc zD0
m231:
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
    bne m232
    inc zD0
m232:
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
    bne m233
    inc zD0
m233:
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
z_object_a_alloc_deferred:
; 1:6C65 ld   a,(g_objA_request_type)
    lda $25C2
; 1:6C68 or   a
; 1:6C69 ret  z
    bne r234
    rts
r234:
; 1:6C6A ld   c,a
    sta zC0
; 1:6C6B ld   de,(g_objA_request_yx)
    ldx $25C3
    stx zE0
    ldx $25C3+1
    stx zD0
; 1:6C6F ld   a,(g_objA_request_param)
    lda $25C5
; 1:6C72 ld   b,a
    sta zB0
; 1:6C73 ld   hl,00000h
    stz zL0
    stz zH0
; 1:6C76 ld   (g_objA_request_type),hl
    ldx zL0
    stx $25C2
    ldx zH0
    stx $25C2+1
; 1:6C79 ld   (g_objA_request_x),hl
    ldx zL0
    stx $25C4
    ldx zH0
    stx $25C4+1
; 1:6C7C jp   object_a_alloc_with_param
    jmp z_object_a_alloc_with_param
z_object_a_spawners:
; 1:6C7F call object_a_alloc_deferred
    jsr z_object_a_alloc_deferred
; 1:6C82 call autospawn_update
    jsr z_autospawn_update
; 1:6C85 call formation_list_step
    jsr z_formation_list_step
; 1:6C88 ld   a,(g_formation_off)
    lda $3D10
; 1:6C8B and  a
; 1:6C8C ret  nz
    beq r235
    rts
r235:
; 1:6C8D ld   hl,g_formation_slots
    ldx #<($3D60)
    stx zL0
    ldx #>($3D60)
    stx zH0
; 1:6C90 ld   b,00ah
    ldx #$0A
    stx zB0
z_L_6C92:
; 1:6C92 push bc
    ldx zB0
    phx
    ldx zC0
    phx
; 1:6C93 push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 1:6C94 call formation_slot_tick
    jsr z_formation_slot_tick
; 1:6C97 pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 1:6C98 pop  bc
    plx
    stx zC0
    plx
    stx zB0
; 1:6C99 ld   de,00010h
    ldx #<($0010)
    stx zE0
    stz zD0
; 1:6C9C add  hl,de
    clc
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
; 1:6C9D djnz L_6C92
    dec zB0
    bne z_L_6C92
; 1:6C9F ret
    rts
z_formation_list_step:
; 1:6CA0 ld   a,(g_new_row_flag)
    lda $2489
; 1:6CA3 dec  a
    dec a
; 1:6CA4 ret  nz
    beq r236
    rts
r236:
; 1:6CA5 ld   a,(g_area)
    lda $2580
; 1:6CA8 cp   012h
    cmp #$12
; 1:6CAA ret  nc
    bcc r237
    rts
r237:
; 1:6CAB ex   af,af'
    sta zA2
; 1:6CAC ld   a,009h
    lda #$09
; 1:6CAE call set_bank_A000
; 1:6CB1 ex   af,af'
    ldx zA2
    sta zA2
    txa
; 1:6CB2 ld   de,tbl_formation_object_a
    ldx #<(d_tbl_formation_object_a)
    stx zE0
    ldx #>(d_tbl_formation_object_a)
    stx zD0
; 1:6CB5 call read_word_table_de
    jsr z_read_word_table_de
; 1:6CB8 ld   a,003h
; 1:6CBA call set_bank_A000
; 1:6CBD ld   a,(g_formation_index)
    lda $3D12
; 1:6CC0 ld   c,a
    sta zC0
; 1:6CC1 add  a,a
    asl a
; 1:6CC2 add  a,c
    clc
    adc zC0
; 1:6CC3 call add_de_a
    jsr z_add_de_a
z_L_6CC6:
; 1:6CC6 ld   a,009h
; 1:6CC8 call set_bank_A000
; 1:6CCB call formation_read_entry
    jsr z_formation_read_entry
; 1:6CCE exx
; 1:6CCF ld   a,003h
; 1:6CD1 call set_bank_A000
; 1:6CD4 exx
; 1:6CD5 ret  z
    bne r238
    rts
r238:
; 1:6CD6 ld   bc,(g_scroll_pos)
    ldx $2402
    stx zC0
    ldx $2402+1
    stx zB0
; 1:6CDA sbc  hl,bc
    bcs n239a
    sec
    bra n239b
n239a: clc
n239b:
    lda zL0
    sbc zC0
    sta zL0
    lda zH0
    sbc zB0
    ora zL0
; 1:6CDC jr   c,L_6CF3
    bcc z_L_6CF3
; 1:6CDE ret  nz
    beq r240
    rts
r240:
; 1:6CDF push de
    ldx zD0
    phx
    ldx zE0
    phx
; 1:6CE0 call formation_find_free_slot
    jsr z_formation_find_free_slot
; 1:6CE3 pop  de
    php
    ply
    plx
    stx zE0
    plx
    stx zD0
    phy
    plp
; 1:6CE4 ret  nz
    beq r241
    rts
r241:
; 1:6CE5 push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 1:6CE6 pop  ix
    plx
    stx zIX
    plx
    stx zIX+1
; 1:6CE8 ld   a,(0e801h)
    lda $3F01
; 1:6CEB ld   (ix+006h),a
    ldy #$06
    sta (zIX),y
; 1:6CEE push de
    ldx zD0
    phx
    ldx zE0
    phx
; 1:6CEF call formation_init_dispatch
    jsr z_formation_init_dispatch
; 1:6CF2 pop  de
    plx
    stx zE0
    plx
    stx zD0
z_L_6CF3:
; 1:6CF3 ld   hl,g_formation_index
    ldx #<($3D12)
    stx zL0
    ldx #>($3D12)
    stx zH0
; 1:6CF6 inc  (hl)
    lda (zHL0)
    inc a
    sta (zHL0)
; 1:6CF7 inc  de
    inc zE0
    bne m242
    inc zD0
m242:
; 1:6CF8 jr   L_6CC6
    bra z_L_6CC6
z_formation_read_entry:
; 1:6CFA ld   a,(de)
    lda (zDE0)
; 1:6CFB ld   l,a
    sta zL0
; 1:6CFC inc  de
    inc zE0
    bne m243
    inc zD0
m243:
; 1:6CFD ld   a,(de)
    lda (zDE0)
; 1:6CFE srl  a
    lsr a
; 1:6D00 ret  z
    bne r244
    rts
r244:
; 1:6D01 ld   (g_scratch),a
    sta $3F00
; 1:6D04 ld   a,(de)
    lda (zDE0)
; 1:6D05 and  001h
    and #$01
; 1:6D07 ld   h,a
    sta zH0
; 1:6D08 inc  de
    inc zE0
    bne m245
    inc zD0
m245:
; 1:6D09 ld   a,(de)
    lda (zDE0)
; 1:6D0A ld   (0e801h),a
    sta $3F01
; 1:6D0D scf
; 1:6D0E sbc  a,a
    clc
    lda #$00
    sbc #$00
; 1:6D0F ret
    bcs n246a
    sec
    bra n246b
n246a: clc
n246b:
    rts
z_formation_find_free_slot:
; 1:6D10 ld   hl,g_formation_slots
    ldx #<($3D60)
    stx zL0
    ldx #>($3D60)
    stx zH0
; 1:6D13 ld   de,00010h
    ldx #<($0010)
    stx zE0
    stz zD0
; 1:6D16 ld   b,00ah
    ldx #$0A
    stx zB0
; 1:6D18 xor  a
    cla
z_L_6D19:
; 1:6D19 cp   (hl)
    cmp (zHL0)
; 1:6D1A ret  z
    bne r247
    rts
r247:
; 1:6D1B add  hl,de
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
; 1:6D1C djnz L_6D19
    php
    dec zB0
    beq j248
    plp
    bra z_L_6D19
j248:
    plp
; 1:6D1E ret
    rts
z_formation_init_dispatch:
; 1:6D1F ld   a,(g_scratch)
    lda $3F00
; 1:6D22 dec  a
    dec a
; 1:6D23 call jump_inline_table
    asl a
    tax
    jmp (t_1_6D23,x)
z_formation_slot_tick:
; 1:6D46 ld   a,(hl)
    lda (zHL0)
; 1:6D47 and  a
; 1:6D48 ret  z
    bne r249
    rts
r249:
; 1:6D49 inc  l
    inc zL0
; 1:6D4A dec  (hl)
    lda (zHL0)
    dec a
    sta (zHL0)
; 1:6D4B ret  nz
    beq r250
    rts
r250:
; 1:6D4C dec  l
    dec zL0
; 1:6D4D dec  (hl)
    lda (zHL0)
    dec a
    sta (zHL0)
; 1:6D4E inc  l
    inc zL0
; 1:6D4F inc  l
    inc zL0
; 1:6D50 ld   a,(hl)
    lda (zHL0)
; 1:6D51 dec  l
    dec zL0
; 1:6D52 ld   (hl),a
    sta (zHL0)
; 1:6D53 inc  l
    inc zL0
; 1:6D54 inc  l
    inc zL0
; 1:6D55 ld   c,(hl)
    lda (zHL0)
    sta zC0
; 1:6D56 inc  l
    inc zL0
; 1:6D57 ld   e,(hl)
    lda (zHL0)
    sta zE0
; 1:6D58 inc  l
    inc zL0
; 1:6D59 ld   d,(hl)
    lda (zHL0)
    sta zD0
; 1:6D5A inc  l
    inc zL0
; 1:6D5B ld   b,(hl)
    lda (zHL0)
    sta zB0
; 1:6D5C ld   a,b
    lda zB0
; 1:6D5D and  a
; 1:6D5E jr   z,object_a_alloc
    bne *+5
    jmp z_object_a_alloc
; 1:6D60 jr   object_a_alloc_with_param
    jmp z_object_a_alloc_with_param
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
    bne r251
    rts
r251:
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
    bne m252
    inc zD1
m252:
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
z_rank_update:
; 1:7047 ld   a,(g_stage_change_count)
    lda $2372
; 1:704A ld   c,a
    sta zC0
; 1:704B ld   a,(g_weapon)
    lda $2640
; 1:704E ld   hl,tbl_rank_by_weapon
    ldx #<(d_tbl_rank_by_weapon)
    stx zL0
    ldx #>(d_tbl_rank_by_weapon)
    stx zH0
; 1:7051 call add_hl_a
    jsr z_add_hl_a
; 1:7054 ld   a,(hl)
    lda (zHL0)
; 1:7055 add  a,c
    clc
    adc zC0
; 1:7056 cp   00fh
    cmp #$0F
; 1:7058 jr   c,L_705C
    bcc z_L_705C
; 1:705A ld   a,00fh
    lda #$0F
z_L_705C:
; 1:705C ld   (g_rank),a
    sta $25AA
; 1:705F ret
    rts
z_obj_set_hitbox:
; 1:7082 xor  a
    cla
    jmp z_L_7083
z_obj_set_hitbox_x:
; 1:7082 xor  a
    cla
    jmp z_L_7083_x
z_neg_vy:
; 1:7093 ld   a,008h
    lda #$08
; 1:7095 jr   L_70A1
    jmp z_L_70A1
z_abs_dy_player:
; 1:70B1 ld   a,(g_player_y)
    lda $260B
; 1:70B4 sub  (ix+003h)
    ldy #$03
    sec
    sbc (zIX),y
; 1:70B7 ret  nc
    bcc r253
    rts
r253:
; 1:70B8 neg
    eor #$FF
    inc a
; 1:70BA ret
    rts
z_abs_dy_player_x:
; 1:70B1 ld   a,(g_player_y)
    lda $260B
; 1:70B4 sub  (ix+003h)
    ldy #$03
    sec
    sbc (zIX),y
; 1:70B7 ret  nc
    bcc r254
    rts
r254:
; 1:70B8 neg
    eor #$FF
    inc a
; 1:70BA ret
    rts
z_abs_dx_player:
; 1:70BB ld   a,(g_player_x)
    lda $2609
; 1:70BE sub  (ix+005h)
    ldy #$05
    sec
    sbc (zIX),y
; 1:70C1 ret  nc
    bcc r255
    rts
r255:
; 1:70C2 neg
    eor #$FF
    inc a
; 1:70C4 ret
    rts
z_abs_dx_player_x:
; 1:70BB ld   a,(g_player_x)
    lda $2609
; 1:70BE sub  (ix+005h)
    ldy #$05
    sec
    sbc (zIX),y
; 1:70C1 ret  nc
    bcc r256
    rts
r256:
; 1:70C2 neg
    eor #$FF
    inc a
; 1:70C4 ret
    rts
z_cmp_player_y:
; 1:70CD ld   a,(g_player_y)
    lda $260B
; 1:70D0 cp   (ix+003h)
    ldy #$03
    cmp (zIX),y
; 1:70D3 ret
    bcs n257a
    sec
    bra n257b
n257a: clc
n257b:
    rts
z_cmp_player_x:
; 1:70D4 ld   a,(g_player_x)
    lda $2609
; 1:70D7 cp   (ix+005h)
    ldy #$05
    cmp (zIX),y
; 1:70DA ret
    bcs n258a
    sec
    bra n258b
n258a: clc
n258b:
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
z_bounce_x_between:
; 1:7191 ld   a,(ix+005h)
    ldy #$05
    lda (zIX),y
; 1:7194 cp   b
    cmp zB0
; 1:7195 jr   nc,L_719C
    bcc j259
    clc
    bra z_L_719C
j259:
; 1:7197 cp   c
    cmp zC0
; 1:7198 ret  nc
    bcc r260
    rts
r260:
; 1:7199 jp   set_vx
    sec
    jmp z_set_vx
z_L_719C:
; 1:719C call neg_de
    jsr z_neg_de
; 1:719F jp   set_vx
    jmp z_set_vx
z_autospawn_update:
; 1:71AD ld   hl,g_autospawn_delay
    ldx #<($3D3B)
    stx zL0
    ldx #>($3D3B)
    stx zH0
; 1:71B0 ld   a,(hl)
    lda (zHL0)
; 1:71B1 and  a
; 1:71B2 jr   z,L_71B6
    beq z_L_71B6
; 1:71B4 dec  (hl)
    lda (zHL0)
    dec a
    sta (zHL0)
; 1:71B5 ret
    rts
z_L_71B6:
; 1:71B6 ld   hl,g_unused_d43c
    ldx #<($3D3C)
    stx zL0
    ldx #>($3D3C)
    stx zH0
; 1:71B9 ld   a,(hl)
    lda (zHL0)
; 1:71BA and  a
; 1:71BB jr   z,L_71BE
    beq z_L_71BE
; 1:71BD dec  (hl)
    lda (zHL0)
    dec a
    sta (zHL0)
z_L_71BE:
; 1:71BE ld   a,(g_area)
    lda $2580
; 1:71C1 cp   012h
    cmp #$12
; 1:71C3 ret  nc
    bcc r261
    rts
r261:
; 1:71C4 call autospawn_timers_reset_on_section
    jsr z_autospawn_timers_reset_on_section
; 1:71C7 ld   a,009h
; 1:71C9 call set_bank_A000
; 1:71CC ld   a,(g_area)
    lda $2580
; 1:71CF ld   de,tbl_autospawn_mask
    ldx #<(d_tbl_autospawn_mask)
    stx zE0
    ldx #>(d_tbl_autospawn_mask)
    stx zD0
; 1:71D2 call read_word_table_de
    jsr z_read_word_table_de
; 1:71D5 ld   a,(g_scroll_pos)
    lda $2402
; 1:71D8 rlca
    cmp #$80
    rol a
; 1:71D9 rlca
    cmp #$80
    rol a
; 1:71DA rlca
    cmp #$80
    rol a
; 1:71DB and  007h
    and #$07
; 1:71DD call add_de_a
    jsr z_add_de_a
; 1:71E0 ld   a,(de)
    lda (zDE0)
; 1:71E1 ld   c,a
    sta zC0
; 1:71E2 ld   a,003h
; 1:71E4 call set_bank_A000
; 1:71E7 ld   a,c
    lda zC0
; 1:71E8 rra
    ror a
; 1:71E9 push af
    pha
    php
; 1:71EA call c,autospawn_type01
    bcc r262
    jsr z_autospawn_type01
r262:
; 1:71ED pop  af
    ply
    pla
    phy
    plp
; 1:71EE rra
    ror a
; 1:71EF push af
    pha
    php
; 1:71F0 call c,autospawn_type09
    bcc r263
    jsr z_autospawn_type09
r263:
; 1:71F3 pop  af
    ply
    pla
    phy
    plp
; 1:71F4 rra
    ror a
; 1:71F5 push af
    pha
    php
; 1:71F6 call c,autospawn_type0E
    bcc r264
    jsr z_autospawn_type0E
r264:
; 1:71F9 pop  af
    ply
    pla
    phy
    plp
; 1:71FA rra
    ror a
; 1:71FB push af
    pha
    php
; 1:71FC call c,autospawn_type12
    bcc r265
    jsr z_autospawn_type12
r265:
; 1:71FF pop  af
    ply
    pla
    phy
    plp
; 1:7200 rra
    ror a
; 1:7201 push af
    pha
    php
; 1:7202 call c,autospawn_type13
    bcc r266
    jsr z_autospawn_type13
r266:
; 1:7205 pop  af
    ply
    pla
    phy
    plp
; 1:7206 rra
    ror a
; 1:7207 jr   c,L_727C
    bcs z_L_727C
; 1:7209 ret
    rts
z_L_727C:
; 1:727C ld   hl,g_autospawn_timer5
    ldx #<($3D35)
    stx zL0
    ldx #>($3D35)
    stx zH0
; 1:727F ld   de,autospawn_rec_14
    ldx #<(d_autospawn_rec_14)
    stx zE0
    ldx #>(d_autospawn_rec_14)
    stx zD0
; 1:7282 ld   c,040h
    ldx #$40
    stx zC0
; 1:7284 call autospawn_tick_alloc_slot
    jsr z_autospawn_tick_alloc_slot
; 1:7287 ret  nz
    beq r267
    rts
r267:
; 1:7288 ld   a,019h
    lda #$19
; 1:728A jp   sound_request_filtered
    jmp sound_request_filtered
z_autospawn_type01:
; 1:720A ld   hl,g_autospawn_timer0
    ldx #<($3D30)
    stx zL0
    ldx #>($3D30)
    stx zH0
; 1:720D ld   de,autospawn_rec_01
    ldx #<(d_autospawn_rec_01)
    stx zE0
    ldx #>(d_autospawn_rec_01)
    stx zD0
z_L_7210:
; 1:7210 ld   (g_scratch),de
    ldx zE0
    stx $3F00
    ldx zD0
    stx $3F00+1
; 1:7214 ld   c,064h
    ldx #$64
    stx zC0
; 1:7216 call autospawn_tick_alloc_slot
    jsr z_autospawn_tick_alloc_slot
; 1:7219 ret  nz
    beq r268
    rts
r268:
; 1:721A ld   a,(g_player_x)
    lda $2609
; 1:721D cp   080h
    cmp #$80
; 1:721F ld   a,030h
    lda #$30
; 1:7221 jr   nc,L_7225
    bcs z_L_7225
; 1:7223 ld   a,0d0h
    lda #$D0
z_L_7225:
; 1:7225 ld   (de),a
    sta (zDE0)
; 1:7226 ld   hl,g_group_no
    ldx #<($3D39)
    stx zL0
    ldx #>($3D39)
    stx zH0
; 1:7229 ld   a,(hl)
    lda (zHL0)
; 1:722A inc  (hl)
    sax
    lda (zHL0)
    inc a
    sta (zHL0)
    sax
; 1:722B and  003h
    and #$03
; 1:722D inc  de
    inc zE0
    bne m269
    inc zD0
m269:
; 1:722E ld   (de),a
    sta (zDE0)
; 1:722F ld   hl,g_group_left
    ldx #<($3D50)
    stx zL0
    ldx #>($3D50)
    stx zH0
; 1:7232 call add_hl_a
    jsr z_add_hl_a
; 1:7235 ld   de,(g_scratch)
    ldx $3F00
    stx zE0
    ldx $3F00+1
    stx zD0
; 1:7239 ld   a,(de)
    lda (zDE0)
; 1:723A ld   (hl),a
    sta (zHL0)
; 1:723B ret
    rts
z_autospawn_type09:
; 1:723C ld   hl,g_autospawn_timer1
    ldx #<($3D31)
    stx zL0
    ldx #>($3D31)
    stx zH0
; 1:723F ld   de,autospawn_rec_09
    ldx #<(d_autospawn_rec_09)
    stx zE0
    ldx #>(d_autospawn_rec_09)
    stx zD0
; 1:7242 ld   c,0f0h
    ldx #$F0
    stx zC0
; 1:7244 call autospawn_tick_alloc_slot
    jsr z_autospawn_tick_alloc_slot
; 1:7247 ret  nz
    beq r270
    rts
r270:
; 1:7248 ld   hl,g_autospawn_x_idx1
    ldx #<($3D36)
    stx zL0
    ldx #>($3D36)
    stx zH0
z_L_724B:
; 1:724B inc  (hl)
    lda (zHL0)
    inc a
    sta (zHL0)
; 1:724C ld   a,(hl)
    lda (zHL0)
; 1:724D and  003h
    and #$03
; 1:724F ld   hl,tbl_autospawn_x
    ldx #<(d_tbl_autospawn_x)
    stx zL0
    ldx #>(d_tbl_autospawn_x)
    stx zH0
; 1:7252 call add_hl_a
    jsr z_add_hl_a
; 1:7255 ld   a,(hl)
    lda (zHL0)
; 1:7256 ld   (de),a
    sta (zDE0)
; 1:7257 ret
    rts
z_autospawn_type0E:
; 1:7258 ld   hl,g_autospawn_timer2
    ldx #<($3D32)
    stx zL0
    ldx #>($3D32)
    stx zH0
; 1:725B ld   de,autospawn_rec_0E
    ldx #<(d_autospawn_rec_0E)
    stx zE0
    ldx #>(d_autospawn_rec_0E)
    stx zD0
; 1:725E jr   L_7210
    jmp z_L_7210
z_autospawn_type12:
; 1:7260 ld   hl,g_autospawn_timer3
    ldx #<($3D33)
    stx zL0
    ldx #>($3D33)
    stx zH0
; 1:7263 ld   de,autospawn_rec_12
    ldx #<(d_autospawn_rec_12)
    stx zE0
    ldx #>(d_autospawn_rec_12)
    stx zD0
; 1:7266 ld   c,040h
    ldx #$40
    stx zC0
; 1:7268 jr   autospawn_tick_alloc_slot
    bra z_autospawn_tick_alloc_slot
z_autospawn_tick_alloc_slot:
; 1:728D dec  (hl)
    lda (zHL0)
    dec a
    sta (zHL0)
; 1:728E ret  nz
    beq r271
    rts
r271:
; 1:728F ld   a,(g_rank)
    lda $25AA
; 1:7292 add  a,a
    asl a
; 1:7293 sub  c
    sec
    sbc zC0
; 1:7294 neg
    eor #$FF
    inc a
; 1:7296 ld   (hl),a
    sta (zHL0)
; 1:7297 push de
    ldx zD0
    phx
    ldx zE0
    phx
; 1:7298 call formation_find_free_slot
    jsr z_formation_find_free_slot
; 1:729B pop  de
    php
    ply
    plx
    stx zE0
    plx
    stx zD0
    phy
    plp
; 1:729C ret  nz
    beq r272
    rts
r272:
; 1:729D ex   de,hl
    ldx zL0
    ldy zE0
    stx zE0
    sty zL0
    ldx zH0
    ldy zD0
    stx zD0
    sty zH0
; 1:729E ld   bc,00007h
    ldx #<($0007)
    stx zC0
    stz zB0
; 1:72A1 ldir
    jsr n_ldir0
; 1:72A3 dec  de
    ldx zE0
    bne m273
    dec zD0
m273:
    dec zE0
; 1:72A4 dec  de
    ldx zE0
    bne m274
    dec zD0
m274:
    dec zE0
; 1:72A5 xor  a
    lda #$00
; 1:72A6 ret
    rts
z_autospawn_type13:
; 1:726A ld   hl,g_autospawn_timer4
    ldx #<($3D34)
    stx zL0
    ldx #>($3D34)
    stx zH0
; 1:726D ld   de,autospawn_rec_13
    ldx #<(d_autospawn_rec_13)
    stx zE0
    ldx #>(d_autospawn_rec_13)
    stx zD0
; 1:7270 ld   c,040h
    ldx #$40
    stx zC0
; 1:7272 call autospawn_tick_alloc_slot
    jsr z_autospawn_tick_alloc_slot
; 1:7275 ret  nz
    beq r275
    rts
r275:
; 1:7276 ld   hl,g_autospawn_x_idx2
    ldx #<($3D37)
    stx zL0
    ldx #>($3D37)
    stx zH0
; 1:7279 jp   L_724B
    jmp z_L_724B
z_autospawn_timers_reset_on_section:
; 1:72A7 ld   a,(g_new_row_flag)
    lda $2489
; 1:72AA dec  a
    dec a
; 1:72AB ret  nz
    beq r276
    rts
r276:
; 1:72AC ld   a,(g_scroll_pos)
    lda $2402
; 1:72AF and  01fh
    and #$1F
; 1:72B1 ret  nz
    beq r277
    rts
r277:
z_autospawn_timers_reset:
; 1:72B2 ld   hl,g_autospawn_timer0
    ldx #<($3D30)
    stx zL0
    ldx #>($3D30)
    stx zH0
; 1:72B5 ld   b,006h
    ldx #$06
    stx zB0
z_L_72B7:
; 1:72B7 ld   (hl),020h
    lda #$20
    sta (zHL0)
; 1:72B9 inc  hl
    inc zL0
    bne m278
    inc zH0
m278:
; 1:72BA djnz L_72B7
    dec zB0
    bne z_L_72B7
; 1:72BC ret
    rts
z_spawn_update:
; 1:72EB ld   a,(g_objB_request_kind)
    lda $2940
; 1:72EE or   a
; 1:72EF jr   z,spawn_check_new_row
    beq z_spawn_check_new_row
; 1:72F1 ld   (g_spawn_kind),a
    sta $2904
; 1:72F4 ld   a,(g_objB_request_param)
    lda $2941
; 1:72F7 ld   (g_spawn_param),a
    sta $2906
; 1:72FA ld   hl,00000h
    stz zL0
    stz zH0
; 1:72FD ld   (g_objB_request_kind),hl
    ldx zL0
    stx $2940
    ldx zH0
    stx $2940+1
; 1:7300 ld   a,(g_spawn_kind)
    lda $2904
; 1:7303 jp   spawn_obj_b_by_kind
    jmp z_spawn_obj_b_by_kind
z_spawn_check_new_row:
; 1:7306 ld   a,(g_new_row_flag)
    lda $2489
; 1:7309 or   a
; 1:730A ret  z
    bne r279
    rts
r279:
; 1:730B call debug_draw_scroll_pos
; 1:730E ld   bc,(g_scroll_pos)
    ldx $2402
    stx zC0
    ldx $2402+1
    stx zB0
; 1:7312 ld   a,(g_spawn_index)
    lda $2900
; 1:7315 ld   l,a
    sta zL0
; 1:7316 ld   h,000h
    stz zH0
; 1:7318 ld   e,a
    sta zE0
; 1:7319 ld   d,h
    ldx zH0
    stx zD0
; 1:731A add  hl,hl
    asl zL0
    rol zH0
; 1:731B add  hl,de
    clc
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
; 1:731C ld   de,(g_spawn_list)
    ldx $2902
    stx zE0
    ldx $2902+1
    stx zD0
; 1:7320 add  hl,de
    clc
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
z_spawn_replay_at_pos:
; 1:7321 ld   a,009h
; 1:7323 call set_bank_A000
; 1:7326 ld   e,(hl)
    lda (zHL0)
    sta zE0
; 1:7327 inc  hl
    inc zL0
    bne m280
    inc zH0
m280:
; 1:7328 ld   d,(hl)
    lda (zHL0)
    sta zD0
; 1:7329 inc  hl
    inc zL0
    bne m281
    inc zH0
m281:
; 1:732A ld   a,(hl)
    lda (zHL0)
; 1:732B ld   (g_spawn_param),a
    sta $2906
; 1:732E inc  hl
    inc zL0
    bne m282
    inc zH0
m282:
; 1:732F ld   a,003h
; 1:7331 call set_bank_A000
; 1:7334 call spawn_entry_compare_pos
    jsr z_spawn_entry_compare_pos
; 1:7337 jr   c,L_7341
    bcs z_L_7341
; 1:7339 ret  nz
    beq r283
    rts
r283:
; 1:733A push bc
    ldx zB0
    phx
    ldx zC0
    phx
; 1:733B push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 1:733C call spawn_object
    jsr z_spawn_object
; 1:733F pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 1:7340 pop  bc
    plx
    stx zC0
    plx
    stx zB0
z_L_7341:
; 1:7341 exx
; 1:7342 ld   hl,g_spawn_index
    ldx #<($2900)
    stx zL1
    ldx #>($2900)
    stx zH1
; 1:7345 inc  (hl)
    lda (zHL1)
    inc a
    sta (zHL1)
; 1:7346 exx
; 1:7347 jr   spawn_replay_at_pos
    bra z_spawn_replay_at_pos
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
    beq r284
    rts
r284:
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
    beq r285
    rts
r285:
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
z_spawn_object:
; 1:7350 ld   a,(g_spawn_index)
    lda $2900
; 1:7353 ld   (g_unused_cb4c),a
    sta $294C
; 1:7356 dec  hl
; 1:7357 ld   a,d
    lda zD0
; 1:7358 rrca
    lsr a
; 1:7359 rrca
    lsr a
; 1:735A and  03fh
    and #$3F
; 1:735C ld   (g_spawn_kind),a
    sta $2904
    bra z_spawn_obj_b_by_kind
z_item_spawn_x:
; 1:73E1 ld   c,a
    sta zC1
; 1:73E2 push de
    ldx zD1
    phx
    ldx zE1
    phx
; 1:73E3 push bc
    ldx zB1
    phx
    ldx zC1
    phx
; 1:73E4 call item_check_limit
    jsr z_item_check_limit_x
; 1:73E7 pop  bc
    plx
    stx zC1
    plx
; 1:73E8 pop  de
    plx
    stx zE1
    plx
    stx zD1
; 1:73E9 ld   a,c
    lda zC1
; 1:73EA jr   nc,spawn_score_popup
    bcc z_spawn_score_popup_x
; 1:73EC push ix
    ldx zIX+1
    phx
    ldx zIX
    phx
; 1:73EE call item_spawn_kind
    jsr z_item_spawn_kind_x
; 1:73F1 pop  ix
    plx
    stx zIX
    plx
    stx zIX+1
; 1:73F3 ret
    rts
z_spawn_score_popup_x:
; 1:73F4 ld   c,02fh
    ldx #$2F
    stx zC1
; 1:73F6 push ix
    ldx zIX+1
    phx
    ldx zIX
    phx
; 1:73F8 call object_a_alloc
    jsr z_object_a_alloc_x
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
    bne r286
    rts
r286:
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
    stx zC0
    plx
    stx zB0
    phy
    plp
; 1:741D ret  nz
    beq r287
    rts
r287:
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
z_item_spawn_kind_x:
; 1:73FE cp   006h
    cmp #$06
; 1:7400 jr   nz,L_7407
    bne z_L_7407_x
; 1:7402 ld   c,02dh
    ldx #$2D
    stx zC1
; 1:7404 jp   object_a_alloc
    jmp z_object_a_alloc_x
z_L_7407_x:
; 1:7407 cp   008h
    cmp #$08
; 1:7409 ld   c,02eh
    php
    ldx #$2E
    stx zC1
    plp
; 1:740B jp   z,object_a_alloc
    bne *+5
    jmp z_object_a_alloc_x
; 1:740E push de
    ldx zD1
    phx
    ldx zE1
    phx
; 1:740F push af
    pha
    php
; 1:7410 call item_spawn_tile_check
    jsr z_item_spawn_tile_check_x
; 1:7413 pop  bc
    php
    ply
    plx
    stx zC1
    plx
    stx zB1
    phy
    plp
; 1:7414 pop  de
    php
    ply
    plx
    stx zE1
    plx
    stx zD1
    phy
    plp
; 1:7415 ret  z
    bne r288
    rts
r288:
; 1:7416 push bc
    ldx zB1
    phx
    ldx zC1
    phx
; 1:7417 push de
    ldx zD1
    phx
    ldx zE1
    phx
; 1:7418 call item_find_free_slot
    jsr z_item_find_free_slot_x
; 1:741B pop  de
    php
    ply
    plx
    stx zE1
    plx
    stx zD1
    phy
    plp
; 1:741C pop  bc
    php
    ply
    plx
    plx
    stx zB1
    phy
    plp
; 1:741D ret  nz
    beq r289
    rts
r289:
; 1:741E ld   (hl),001h
    lda #$01
    sta (zHL1)
; 1:7420 inc  l
    inc zL1
; 1:7421 ld   (hl),b
    lda zB1
    sta (zHL1)
; 1:7422 inc  l
    inc zL1
; 1:7423 ld   a,(g_vscroll_px)
    lda $2485
; 1:7426 and  00fh
    and #$0F
; 1:7428 ld   c,a
    sta zC1
; 1:7429 add  a,e
    clc
    adc zE1
; 1:742A and  0f8h
    and #$F8
; 1:742C sub  c
    sec
    sbc zC1
; 1:742D ld   (hl),a
    sta (zHL1)
; 1:742E inc  l
    inc zL1
; 1:742F ld   a,d
    lda zD1
; 1:7430 and  0f8h
    and #$F8
; 1:7432 ld   (hl),a
    sta (zHL1)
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
    bcs r290
    rts
r290:
; 1:743C call screen_to_ring_addr
    jsr z_screen_to_ring_addr
; 1:743F xor  a
    cla
; 1:7440 cp   (hl)
    cmp (zHL0)
; 1:7441 ret  z
    bne r291
    rts
r291:
; 1:7442 inc  hl
    inc zL0
    bne m292
    inc zH0
m292:
; 1:7443 cp   (hl)
    cmp (zHL0)
; 1:7444 ret  z
    bne r293
    rts
r293:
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
    bne r294
    rts
r294:
; 1:744D dec  hl
    ldx zL0
    bne m295
    dec zH0
m295:
    dec zL0
; 1:744E cp   (hl)
    cmp (zHL0)
; 1:744F ret
    rts
z_item_spawn_tile_check_x:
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
    bcs r296
    rts
r296:
; 1:743C call screen_to_ring_addr
    jsr z_screen_to_ring_addr_x
; 1:743F xor  a
    cla
; 1:7440 cp   (hl)
    cmp (zHL1)
; 1:7441 ret  z
    bne r297
    rts
r297:
; 1:7442 inc  hl
    inc zL1
    bne m298
    inc zH1
m298:
; 1:7443 cp   (hl)
    cmp (zHL1)
; 1:7444 ret  z
    bne r299
    rts
r299:
; 1:7445 ld   de,00020h
    ldx #<($0020)
    stx zE1
    stz zD1
; 1:7448 add  hl,de
    clc
    sax
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
    sax
; 1:7449 res  2,h
    rmb2 zH1
; 1:744B cp   (hl)
    cmp (zHL1)
; 1:744C ret  z
    bne r300
    rts
r300:
; 1:744D dec  hl
    ldx zL1
    bne m301
    dec zH1
m301:
    dec zL1
; 1:744E cp   (hl)
    cmp (zHL1)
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
    bne r302
    rts
r302:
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
    beq j303
    plp
    bra z_L_74A6
j303:
    plp
; 1:74AB ret
    rts
z_item_find_free_slot_x:
; 1:749D ld   hl,g_items
    ldx #<($2A00)
    stx zL1
    ldx #>($2A00)
    stx zH1
; 1:74A0 ld   de,00010h
    ldx #<($0010)
    stx zE1
    stz zD1
; 1:74A3 ld   b,010h
    ldx #$10
    stx zB1
; 1:74A5 xor  a
    cla
z_L_74A6_x:
; 1:74A6 cp   (hl)
    cmp (zHL1)
; 1:74A7 ret  z
    bne r304
    rts
r304:
; 1:74A8 add  hl,de
    php
    clc
    sax
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
    sax
    plp
; 1:74A9 djnz L_74A6
    php
    dec zB1
    beq j305
    plp
    bra z_L_74A6_x
j305:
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
    bne r306
    rts
r306:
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
    beq j307
    plp
    bra z_L_74BC
j307:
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
z_spawn_entry_compare_pos:
; 1:752F ld   a,d
    lda zD0
; 1:7530 and  001h
    and #$01
; 1:7532 cp   b
    cmp zB0
; 1:7533 ret  nz
    beq r308
    bcs n309a
    sec
    bra n309b
n309a: clc
n309b:
    rts
r308:
; 1:7534 ld   a,e
    lda zE0
; 1:7535 cp   c
    cmp zC0
; 1:7536 ret
    bcs n310a
    sec
    bra n310b
n310a: clc
n310b:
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
    bcs *+5
    jmp z_L_75D1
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
    bbs0 zXP,z_i1_760F_7093_x
z_i1_760F_7093:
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
z_i1_760F_7093_x:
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
    bbs0 zXP,z_i1_760F_7093_x
    bra z_i1_760F_7093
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
    stx $3EC0
    ldx zD0
    stx $3EC0+1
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
    bne r311
    rmb0 zXP
    rts
r311:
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
    bbs0 zXP,z_i1_7637_7119_x
z_i1_7637_7119:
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
z_i1_7637_7119_x:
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
    bne r312
    smb0 zXP
    rts
r312:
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
    bbs0 zXP,z_i1_7637_7119_x
    bra z_i1_7637_7119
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
    stx $3EC0
    ldx zD1
    stx $3EC0+1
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
    bne r313
    rmb0 zXP
    rts
r313:
; 1:7642 ld   (hl),a
    sta (zHL0)
; 1:7643 inc  hl
    inc zL0
    bne m314
    inc zH0
m314:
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
    bne r315
    smb0 zXP
    rts
r315:
; 1:7642 ld   (hl),a
    sta (zHL1)
; 1:7643 inc  hl
    inc zL1
    bne m316
    inc zH1
m316:
; 1:7644 dec  a
    dec a
; 1:7645 exx
; 1:7646 call jump_inline_table
    asl a
    tax
    jmp (t_1_7646,x)
z_bg_save_alloc_vram_pos:
; 1:7701 call bg_save_slot_alloc
    jsr z_bg_save_slot_alloc
; 1:7704 ret  nz
    beq r317
    rts
r317:
; 1:7705 jr   L_770B
    bra z_L_770B
z_L_770B:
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
    lda #$00
; 1:771B ret
    rts
z_bg_save_vram_pos_from_ix40:
; 1:7707 ld   a,(ix+040h)
    ldy #$40
    lda (zIX),y
; 1:770A ld   l,a
    sta zL0
    bra z_L_770B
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
z_bg_save_slot_alloc:
; 1:771C ld   hl,g_bg_save_slots_last
    ldx #<($2997)
    stx zL0
    ldx #>($2997)
    stx zH0
; 1:771F ld   b,018h
    ldx #$18
    stx zB0
; 1:7721 xor  a
    cla
z_L_7722:
; 1:7722 cp   (hl)
    cmp (zHL0)
; 1:7723 jr   z,L_7729
    beq z_L_7729
; 1:7725 dec  hl
    php
    ldx zL0
    bne m318
    dec zH0
m318:
    dec zL0
    plp
; 1:7726 djnz L_7722
    php
    dec zB0
    beq j319
    plp
    bra z_L_7722
j319:
    plp
; 1:7728 ret
    rts
z_L_7729:
; 1:7729 ld   (hl),001h
    php
    lda #$01
    sta (zHL0)
    plp
; 1:772B ret
    rts
z_obj_b_part_read_copy_params:
; 1:7739 ld   a,(g_password_print_pos)
    lda $3EC0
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
    lda $3EC1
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
    lda $3EC0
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
    lda $3EC1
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
z_enemy_shot_update_all:
; 1:7755 ld   ix,g_enemy_shots
    ldx #<($3900)
    stx zIX
    ldx #>($3900)
    stx zIX+1
; 1:7759 ld   b,008h
    ldx #$08
    stx zB0
z_L_775B:
; 1:775B ld   a,(ix+000h)
    lda (zIX)
; 1:775E and  a
; 1:775F jp   z,L_77F9
    bne *+5
    jmp z_L_77F9
; 1:7762 push bc
    ldx zB0
    phx
    ldx zC0
    phx
; 1:7763 bit  0,(ix+00bh)
    ldy #$0B
    lda (zIX),y
    and #$01
; 1:7767 jr   z,L_778F
    beq z_L_778F
; 1:7769 ld   e,(ix+00ch)
    ldy #$0C
    lda (zIX),y
    sta zE0
; 1:776C ld   d,(ix+00dh)
    ldy #$0D
    lda (zIX),y
    sta zD0
; 1:776F ld   l,(ix+007h)
    ldy #$07
    lda (zIX),y
    sta zL0
; 1:7772 ld   h,(ix+008h)
    ldy #$08
    lda (zIX),y
    sta zH0
; 1:7775 add  hl,de
    clc
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
; 1:7776 ld   (ix+007h),l
    ldy #$07
    lda zL0
    sta (zIX),y
; 1:7779 ld   (ix+008h),h
    ldy #$08
    lda zH0
    sta (zIX),y
; 1:777C ld   e,(ix+00eh)
    ldy #$0E
    lda (zIX),y
    sta zE0
; 1:777F ld   d,(ix+00fh)
    ldy #$0F
    lda (zIX),y
    sta zD0
; 1:7782 ld   l,(ix+009h)
    ldy #$09
    lda (zIX),y
    sta zL0
; 1:7785 ld   h,(ix+00ah)
    ldy #$0A
    lda (zIX),y
    sta zH0
; 1:7788 add  hl,de
    clc
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
; 1:7789 ld   (ix+009h),l
    ldy #$09
    lda zL0
    sta (zIX),y
; 1:778C ld   (ix+00ah),h
    ldy #$0A
    lda zH0
    sta (zIX),y
z_L_778F:
; 1:778F bit  0,(ix+006h)
    ldy #$06
    lda (zIX),y
    and #$01
; 1:7793 jr   z,L_77BB
    beq z_L_77BB
; 1:7795 ld   e,(ix+007h)
    ldy #$07
    lda (zIX),y
    sta zE0
; 1:7798 ld   d,(ix+008h)
    ldy #$08
    lda (zIX),y
    sta zD0
; 1:779B ld   l,(ix+002h)
    ldy #$02
    lda (zIX),y
    sta zL0
; 1:779E ld   h,(ix+003h)
    ldy #$03
    lda (zIX),y
    sta zH0
; 1:77A1 add  hl,de
    clc
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
; 1:77A2 ld   (ix+002h),l
    ldy #$02
    lda zL0
    sta (zIX),y
; 1:77A5 ld   (ix+003h),h
    ldy #$03
    lda zH0
    sta (zIX),y
; 1:77A8 ld   e,(ix+009h)
    ldy #$09
    lda (zIX),y
    sta zE0
; 1:77AB ld   d,(ix+00ah)
    ldy #$0A
    lda (zIX),y
    sta zD0
; 1:77AE ld   l,(ix+004h)
    ldy #$04
    lda (zIX),y
    sta zL0
; 1:77B1 ld   h,(ix+005h)
    ldy #$05
    lda (zIX),y
    sta zH0
; 1:77B4 add  hl,de
    clc
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
; 1:77B5 ld   (ix+004h),l
    ldy #$04
    lda zL0
    sta (zIX),y
; 1:77B8 ld   (ix+005h),h
    ldy #$05
    lda zH0
    sta (zIX),y
z_L_77BB:
; 1:77BB bit  0,(ix+011h)
    ldy #$11
    lda (zIX),y
    and #$01
; 1:77BF jr   nz,L_77CC
    bne z_L_77CC
; 1:77C1 ld   e,(ix+003h)
    ldy #$03
    lda (zIX),y
    sta zE0
; 1:77C4 ld   d,(ix+005h)
    ldy #$05
    lda (zIX),y
    sta zD0
; 1:77C7 call terrain_shot_block_at
    jsr z_terrain_shot_block_at
; 1:77CA jr   c,L_77DE
    bcs z_L_77DE
z_L_77CC:
; 1:77CC ld   a,(ix+003h)
    ldy #$03
    lda (zIX),y
; 1:77CF cp   0dfh
    cmp #$DF
; 1:77D1 jr   nc,L_77DE
    bcs z_L_77DE
; 1:77D3 ld   a,(ix+005h)
    ldy #$05
    lda (zIX),y
; 1:77D6 cp   0f8h
    cmp #$F8
; 1:77D8 jr   nc,L_77DE
    bcs z_L_77DE
; 1:77DA cp   007h
    cmp #$07
; 1:77DC jr   nc,L_77F8
    bcs z_L_77F8
z_L_77DE:
; 1:77DE xor  a
    cla
; 1:77DF ld   (ix+000h),a
    sta (zIX)
; 1:77E2 push ix
    ldx zIX+1
    phx
    ldx zIX
    phx
; 1:77E4 pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 1:77E5 set  5,l
    smb5 zL0
; 1:77E7 ld   b,(hl)
    lda (zHL0)
    sta zB0
; 1:77E8 inc  l
    inc zL0
z_L_77E9:
; 1:77E9 ld   a,(hl)
    lda (zHL0)
; 1:77EA ld   de,g_sprite_attrs_enemyA
    ldx #<($3E28)
    stx zE0
    ldx #>($3E28)
    stx zD0
; 1:77ED add  a,e
    clc
    adc zE0
; 1:77EE ld   e,a
    sta zE0
; 1:77EF ld   a,0e0h
    lda #$E0
; 1:77F1 ld   (de),a
    sta (zDE0)
; 1:77F2 ld   a,l
    lda zL0
; 1:77F3 add  a,005h
    clc
    adc #$05
; 1:77F5 ld   l,a
    sta zL0
; 1:77F6 djnz L_77E9
    dec zB0
    bne z_L_77E9
z_L_77F8:
; 1:77F8 pop  bc
    plx
    stx zC0
    plx
    stx zB0
z_L_77F9:
; 1:77F9 ld   de,00080h
    ldx #<($0080)
    stx zE0
    stz zD0
; 1:77FC add  ix,de
    clc
    lda zIX
    adc zE0
    sta zIX
    lda zIX+1
    adc zD0
    sta zIX+1
; 1:77FE dec  b
    dec zB0
; 1:77FF jp   nz,L_775B
    beq *+5
    jmp z_L_775B
; 1:7802 ret
    rts
z_enemy_shot_spawn:
; 1:7845 ld   a,(g_scratch)
    lda $3F00
; 1:7848 and  a
; 1:7849 jr   nz,L_7856
    bne z_L_7856
; 1:784B ld   a,h
    lda zH0
; 1:784C ld   hl,tbl_shot_kind_base
    ldx #<(d_tbl_shot_kind_base)
    stx zL0
    ldx #>(d_tbl_shot_kind_base)
    stx zH0
; 1:784F call add_hl_a
    jsr z_add_hl_a
; 1:7852 ld   a,(hl)
    lda (zHL0)
; 1:7853 ld   (g_scratch),a
    sta $3F00
z_L_7856:
; 1:7856 ld   hl,g_enemy_shots
    ldx #<($3900)
    stx zL0
    ldx #>($3900)
    stx zH0
; 1:7859 ld   de,00080h
    ldx #<($0080)
    stx zE0
    stz zD0
; 1:785C ld   b,008h
    ldx #$08
    stx zB0
; 1:785E xor  a
    cla
z_L_785F:
; 1:785F cp   (hl)
    cmp (zHL0)
; 1:7860 jr   z,L_7866
    beq z_L_7866
; 1:7862 add  hl,de
    clc
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
; 1:7863 djnz L_785F
    dec zB0
    bne z_L_785F
; 1:7865 ret
    rts
z_L_7866:
; 1:7866 push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 1:7867 pop  ix
    plx
    stx zIX
    plx
    stx zIX+1
; 1:7869 ld   (0e803h),hl
    ldx zL0
    stx $3F03
    ldx zH0
    stx $3F03+1
; 1:786C ld   de,05000h
    stz zE0
    ldx #>($5000)
    stx zD0
; 1:786F ld   hl,g_sprite_attrs_shotE
    ldx #<($3E78)
    stx zL0
    ldx #>($3E78)
    stx zH0
; 1:7872 ld   a,(g_enemy_shot_sat_count)
    lda $25A9
; 1:7875 ld   b,a
    sta zB0
z_L_7876:
; 1:7876 ld   a,(hl)
    lda (zHL0)
; 1:7877 cp   0e0h
    cmp #$E0
; 1:7879 jr   z,L_7886
    beq z_L_7886
; 1:787B dec  d
    dec zD0
; 1:787C dec  d
    dec zD0
; 1:787D dec  d
    dec zD0
; 1:787E dec  d
    dec zD0
; 1:787F dec  l
    dec zL0
; 1:7880 dec  l
    dec zL0
; 1:7881 dec  l
    dec zL0
; 1:7882 dec  l
    dec zL0
; 1:7883 djnz L_7876
    dec zB0
    bne z_L_7876
; 1:7885 ret
    rts
z_L_7886:
; 1:7886 ld   (hl),0e1h
    lda #$E1
    sta (zHL0)
; 1:7888 call obj_set_sprite_sat_slot
    jsr z_obj_set_sprite_sat_slot
; 1:788B ld   hl,(0e803h)
    ldx $3F03
    stx zL0
    ldx $3F03+1
    stx zH0
; 1:788E ld   a,(g_scratch)
    lda $3F00
; 1:7891 ld   (hl),a
    sta (zHL0)
; 1:7892 xor  a
    cla
; 1:7893 inc  l
    inc zL0
; 1:7894 ld   (hl),a
    sta (zHL0)
; 1:7895 ld   de,(0e801h)
    ldx $3F01
    stx zE0
    ldx $3F01+1
    stx zD0
; 1:7899 inc  l
    inc zL0
; 1:789A ld   (hl),a
    sta (zHL0)
; 1:789B inc  l
    inc zL0
; 1:789C ld   (hl),e
    sax
    lda zE0
    sta (zHL0)
    sax
; 1:789D inc  l
    inc zL0
; 1:789E ld   (hl),a
    sta (zHL0)
; 1:789F inc  l
    inc zL0
; 1:78A0 ld   (hl),d
    sax
    lda zD0
    sta (zHL0)
    sax
; 1:78A1 inc  l
    inc zL0
; 1:78A2 ld   (hl),001h
    sax
    lda #$01
    sta (zHL0)
    sax
; 1:78A4 inc  l
    inc zL0
; 1:78A5 ld   de,(0e805h)
    ldx $3F05
    stx zE0
    ldx $3F05+1
    stx zD0
; 1:78A9 ld   (hl),e
    sax
    lda zE0
    sta (zHL0)
    sax
; 1:78AA inc  l
    inc zL0
; 1:78AB ld   (hl),d
    sax
    lda zD0
    sta (zHL0)
    sax
; 1:78AC ld   de,(0e807h)
    ldx $3F07
    stx zE0
    ldx $3F07+1
    stx zD0
; 1:78B0 inc  l
    inc zL0
; 1:78B1 ld   (hl),e
    sax
    lda zE0
    sta (zHL0)
    sax
; 1:78B2 inc  l
    inc zL0
; 1:78B3 ld   (hl),d
    sax
    lda zD0
    sta (zHL0)
    sax
; 1:78B4 ld   (ix+00bh),a
    ldy #$0B
    sta (zIX),y
; 1:78B7 ld   (ix+010h),03ch
    ldy #$10
    sax
    lda #$3C
    sta (zIX),y
    sax
; 1:78BB ld   (ix+011h),a
    ldy #$11
    sta (zIX),y
; 1:78BE ld   (ix+020h),001h
    ldy #$20
    lda #$01
    sta (zIX),y
; 1:78C2 ld   (ix+025h),00ah
    ldy #$25
    lda #$0A
    sta (zIX),y
; 1:78C6 ld   a,(ix+000h)
    lda (zIX)
; 1:78C9 dec  a
    dec a
; 1:78CA call jump_inline_table
    asl a
    tax
    jmp (t_1_78CA,x)
z_calc_aimed_velocity:
; 1:7946 ld   a,058h
    lda #$58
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
z_aim_velocity_from_angle:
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
    beq r320
    jsr z_neg_de
r320:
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
    beq r321
    jsr z_neg_de
    bra r322
r321:
    clc
r322:
; 1:7991 ld   hl,(0e803h)
    ldx $3F03
    stx zL0
    ldx $3F03+1
    stx zH0
; 1:7994 ret
    rts
z_calc_aimed_velocity_with_speed_x:
; 1:7948 ld   e,(ix+003h)
    ldy #$03
    sax
    lda (zIX),y
    sta zE1
    sax
; 1:794B ld   d,(ix+005h)
    ldy #$05
    sax
    lda (zIX),y
    sta zD1
    sax
; 1:794E cp   0f0h
    cmp #$F0
; 1:7950 jr   nc,L_7956
    bcs z_L_7956_x
; 1:7952 ld   hl,g_rank
    ldx #<($25AA)
    stx zL1
    ldx #>($25AA)
    stx zH1
; 1:7955 add  a,(hl)
    clc
    adc (zHL1)
z_L_7956_x:
; 1:7956 ld   (g_scratch),a
    sta $3F00
; 1:7959 call calc_aim_angle_to_player
    jsr z_calc_aim_angle_to_player_x
z_aim_velocity_from_angle_x:
; 1:795C ld   a,(0e808h)
    lda $3F08
; 1:795F ld   e,a
    sta zE1
; 1:7960 ld   d,000h
    stz zD1
; 1:7962 ld   a,e
    lda zE1
; 1:7963 sub  03fh
    sec
    sbc #$3F
; 1:7965 neg
    eor #$FF
    inc a
; 1:7967 ld   hl,tbl_sine
    ldx #<(d_tbl_sine)
    stx zL1
    ldx #>(d_tbl_sine)
    stx zH1
; 1:796A push hl
    ldx zH1
    phx
    ldx zL1
    phx
; 1:796B add  hl,de
    clc
    sax
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
    sax
; 1:796C ld   c,(hl)
    sax
    lda (zHL1)
    sta zC1
    sax
; 1:796D pop  hl
    plx
    stx zL1
    plx
    stx zH1
; 1:796E ld   e,a
    sta zE1
; 1:796F add  hl,de
    clc
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
; 1:7970 ld   a,(hl)
    lda (zHL1)
; 1:7971 ld   (0e807h),a
    sta $3F07
; 1:7974 ld   e,c
    ldx zC1
    stx zE1
; 1:7975 call scale_speed_by_sine
    jsr z_scale_speed_by_sine_x
; 1:7978 ld   a,(0e801h)
    lda $3F01
; 1:797B and  a
; 1:797C call nz,neg_de
    beq r323
    jsr z_neg_de_x
r323:
; 1:797F ld   (0e803h),de
    ldx zE1
    stx $3F03
    ldx zD1
    stx $3F03+1
; 1:7983 ld   a,(0e807h)
    lda $3F07
; 1:7986 ld   e,a
    sta zE1
; 1:7987 call scale_speed_by_sine
    jsr z_scale_speed_by_sine_x
; 1:798A ld   a,(0e802h)
    lda $3F02
; 1:798D and  a
; 1:798E call nz,neg_de
    beq r324
    jsr z_neg_de_x
r324:
; 1:7991 ld   hl,(0e803h)
    ldx $3F03
    stx zL1
    ldx $3F03+1
    stx zH1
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
z_calc_aim_angle_to_point:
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
    bcc j325
    clc
    bra z_L_79AF
j325:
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
    bcs n326a
    sec
    bra n326b
n326a: clc
n326b:
z_L_79AF:
; 1:79AF inc  hl
    inc zL0
    bne m327
    inc zH0
m327:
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
    bcc j328
    clc
    bra z_L_79C0
j328:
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
    bcs n329a
    sec
    bra n329b
n329a: clc
n329b:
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
z_calc_aim_angle_to_player_x:
; 1:7995 ld   a,(g_player_y)
    lda $260B
; 1:7998 ld   (0e80ah),a
    sta $3F0A
; 1:799B ld   a,(g_player_x)
    lda $2609
; 1:799E ld   (0e80bh),a
    sta $3F0B
z_calc_aim_angle_to_point_x:
; 1:79A1 ld   hl,0e801h
    ldx #<($3F01)
    stx zL1
    ldx #>($3F01)
    stx zH1
; 1:79A4 ld   (hl),000h
    cla
    sta (zHL1)
; 1:79A6 ld   a,(0e80ah)
    lda $3F0A
; 1:79A9 sub  e
    sec
    sbc zE1
; 1:79AA jr   nc,L_79AF
    bcc j330
    clc
    bra z_L_79AF_x
j330:
; 1:79AC neg
    eor #$FF
    clc
    adc #$01
; 1:79AE inc  (hl)
    sax
    lda (zHL1)
    inc a
    sta (zHL1)
    sax
    bcs n331a
    sec
    bra n331b
n331a: clc
n331b:
z_L_79AF_x:
; 1:79AF inc  hl
    inc zL1
    bne m332
    inc zH1
m332:
; 1:79B0 ld   (hl),000h
    sax
    cla
    sta (zHL1)
    sax
; 1:79B2 rra
    ror a
; 1:79B3 rra
    ror a
; 1:79B4 and  038h
    and #$38
; 1:79B6 ld   e,a
    sta zE1
; 1:79B7 ld   a,(0e80bh)
    lda $3F0B
; 1:79BA sub  d
    sec
    sbc zD1
; 1:79BB jr   nc,L_79C0
    bcc j333
    clc
    bra z_L_79C0_x
j333:
; 1:79BD neg
    eor #$FF
    clc
    adc #$01
; 1:79BF inc  (hl)
    sax
    lda (zHL1)
    inc a
    sta (zHL1)
    sax
    bcs n334a
    sec
    bra n334b
n334a: clc
n334b:
z_L_79C0_x:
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
    adc zE1
; 1:79C8 ld   hl,tbl_atan
    ldx #<(d_tbl_atan)
    stx zL1
    ldx #>(d_tbl_atan)
    stx zH1
; 1:79CB call add_hl_a
    jsr z_add_hl_a_x
; 1:79CE ld   a,(hl)
    lda (zHL1)
; 1:79CF ld   (0e808h),a
    sta $3F08
; 1:79D2 ld   c,a
    sta zC1
; 1:79D3 ld   hl,(0e801h)
    ldx $3F01
    stx zL1
    ldx $3F01+1
    stx zH1
; 1:79D6 ld   a,h
    lda zH1
; 1:79D7 ld   b,000h
    stz zB1
; 1:79D9 and  a
; 1:79DA jr   z,L_79DE
    beq z_L_79DE_x
; 1:79DC ld   b,080h
    ldx #$80
    stx zB1
z_L_79DE_x:
; 1:79DE cp   l
    cmp zL1
; 1:79DF ld   a,c
    php
    lda zC1
    plp
; 1:79E0 jr   z,L_79E4
    beq z_L_79E4_x
; 1:79E2 neg
    eor #$FF
    inc a
z_L_79E4_x:
; 1:79E4 add  a,b
    clc
    adc zB1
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
    bne m335
    inc zD0
m335:
; 1:79F0 ret
    rts
z_neg_de_x:
; 1:79E9 ld   a,d
    lda zD1
; 1:79EA cpl
    eor #$FF
; 1:79EB ld   d,a
    sta zD1
; 1:79EC ld   a,e
    lda zE1
; 1:79ED cpl
    eor #$FF
; 1:79EE ld   e,a
    sta zE1
; 1:79EF inc  de
    inc zE1
    bne m336
    inc zD1
m336:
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
z_scale_speed_by_sine_x:
; 1:79F1 ld   a,(g_scratch)
    lda $3F00
; 1:79F4 ld   h,a
    sta zH1
; 1:79F5 call mul8_h_by_e
    jsr z_mul8_h_by_e_x
; 1:79F8 xor  a
    cla
; 1:79F9 add  hl,hl
    asl zL1
    rol zH1
; 1:79FA adc  a,a
    rol a
; 1:79FB add  hl,hl
    asl zL1
    rol zH1
; 1:79FC adc  a,a
    rol a
; 1:79FD add  hl,hl
    asl zL1
    rol zH1
; 1:79FE adc  a,a
    rol a
; 1:79FF ld   l,h
    ldx zH1
    stx zL1
; 1:7A00 ld   h,a
    sta zH1
; 1:7A01 ex   de,hl
    ldx zL1
    stx zE1
    ldx zH1
    stx zD1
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
z_mul8_h_by_e_x:
; 1:7A03 ld   b,008h
    ldx #$08
    stx zB1
; 1:7A05 ld   l,000h
    stz zL1
; 1:7A07 ld   d,l
    ldx zL1
    stx zD1
z_L_7A08_x:
; 1:7A08 add  hl,hl
    asl zL1
    rol zH1
; 1:7A09 jr   nc,L_7A0C
    bcc z_L_7A0C_x
; 1:7A0B add  hl,de
    clc
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
z_L_7A0C_x:
; 1:7A0C djnz L_7A08
    dec zB1
    bne z_L_7A08_x
; 1:7A0E ret
    rts
z_item_update_all:
; 1:7B13 ld   hl,g_items
    ldx #<($2A00)
    stx zL0
    ldx #>($2A00)
    stx zH0
; 1:7B16 ld   de,00010h
    ldx #<($0010)
    stx zE0
    stz zD0
; 1:7B19 ld   b,010h
    ldx #$10
    stx zB0
z_L_7B1B:
; 1:7B1B ld   a,(hl)
    lda (zHL0)
; 1:7B1C or   a
; 1:7B1D jr   z,L_7B2D
    beq z_L_7B2D
; 1:7B1F ld   c,a
    sta zC0
; 1:7B20 push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 1:7B21 push bc
    ldx zB0
    phx
    ldx zC0
    phx
; 1:7B22 call item_scroll_or_despawn
    jsr z_item_scroll_or_despawn
; 1:7B25 call c,item_state_step
    bcc r337
    jsr z_item_state_step
r337:
; 1:7B28 pop  bc
    plx
    plx
    stx zB0
; 1:7B29 pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 1:7B2A ld   de,00010h
    ldx #<($0010)
    stx zE0
    stz zD0
z_L_7B2D:
; 1:7B2D add  hl,de
    clc
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
; 1:7B2E djnz L_7B1B
    dec zB0
    bne z_L_7B1B
; 1:7B30 ret
    rts
z_item_state_step:
; 1:7B31 ld   a,c
    lda zC0
; 1:7B32 dec  a
    dec a
; 1:7B33 dec  a
    dec a
; 1:7B34 jr   z,item_state2_show_icon
    beq z_item_state2_show_icon
; 1:7B36 dec  a
    dec a
; 1:7B37 jp   z,L_7BB1
    bne *+5
    jmp z_L_7BB1
; 1:7B3A jp   p,L_7BB2
    bmi *+5
    jmp z_L_7BB2
; 1:7B3D push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 1:7B3E call bg_save_alloc_vram_pos
    jsr z_bg_save_alloc_vram_pos
; 1:7B41 jp   nz,L_7BDA
    beq *+5
    jmp z_L_7BDA
; 1:7B44 ld   a,l
    lda zL0
; 1:7B45 pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 1:7B46 ld   (hl),002h
    sax
    lda #$02
    sta (zHL0)
    sax
; 1:7B48 push de
    ldx zD0
    phx
    ldx zE0
    phx
; 1:7B49 set  2,l
    smb2 zL0
; 1:7B4B ld   (hl),a
    sta (zHL0)
; 1:7B4C dec  l
    dec zL0
; 1:7B4D ld   d,(hl)
    lda (zHL0)
    sta zD0
; 1:7B4E dec  l
    dec zL0
; 1:7B4F ld   a,(g_vscroll_px)
    lda $2485
; 1:7B52 add  a,(hl)
    clc
    adc (zHL0)
; 1:7B53 ld   e,a
    sta zE0
; 1:7B54 ex   de,hl
    ldx zE0
    stx zL0
    ldx zD0
    stx zH0
; 1:7B55 pop  de
    plx
    stx zE0
    plx
    stx zD0
; 1:7B56 ld   a,004h
    lda #$04
; 1:7B58 ld   bc,01010h
    ldx #<($1010)
    stx zC0
    ldx #>($1010)
    stx zB0
; 1:7B5B jp   vdp_copy_rect_wrap_sy
    jmp vdp_copy_rect_wrap_sy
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
    jmp vdp_copy_logical_wrap_dy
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
    bra z_L_7B68
z_L_7BB1:
; 1:7BB1 ret
    rts
z_L_7BB2:
; 1:7BB2 ld   (hl),000h
    cla
    sta (zHL0)
; 1:7BB4 inc  l
    inc zL0
; 1:7BB5 inc  l
    inc zL0
; 1:7BB6 ld   a,(g_vscroll_px)
    lda $2485
; 1:7BB9 add  a,(hl)
    clc
    adc (zHL0)
; 1:7BBA ld   e,a
    sta zE0
; 1:7BBB inc  l
    inc zL0
; 1:7BBC ld   d,(hl)
    lda (zHL0)
    sta zD0
; 1:7BBD inc  l
    inc zL0
; 1:7BBE ld   l,(hl)
    lda (zHL0)
    sta zL0
; 1:7BBF ld h,hi(0CB00h)
    ldx #>$2900
    stx zH0
; 1:7BC1 ld   (hl),000h
    cla
    sta (zHL0)
; 1:7BC3 ld   a,l
    lda zL0
; 1:7BC4 add  a,a
    asl a
; 1:7BC5 add  a,a
    asl a
; 1:7BC6 add  a,a
    asl a
; 1:7BC7 ld   c,a
    sta zC0
; 1:7BC8 and  0f0h
    and #$F0
; 1:7BCA ld   h,a
    sta zH0
; 1:7BCB ld   a,c
    lda zC0
; 1:7BCC and  008h
    and #$08
; 1:7BCE add  a,a
    asl a
; 1:7BCF add  a,0c0h
    clc
    adc #$C0
; 1:7BD1 ld   l,a
    sta zL0
; 1:7BD2 ld   a,001h
    lda #$01
; 1:7BD4 ld   bc,01010h
    ldx #<($1010)
    stx zC0
    ldx #>($1010)
    stx zB0
; 1:7BD7 jp   vdp_copy_rect_wrap_dy
    jmp vdp_copy_rect_wrap_dy
z_L_7BDA:
; 1:7BDA pop  hl
    plx
    plx
; 1:7BDB ret
    rts
z_item_scroll_or_despawn:
; 1:7BDC ld   a,(g_scroll_delta)
    lda $2488
; 1:7BDF or   a
; 1:7BE0 scf
; 1:7BE1 ret  z
    bne r338
    sec
    rts
r338:
; 1:7BE2 inc  l
    inc zL0
; 1:7BE3 inc  l
    inc zL0
; 1:7BE4 ld   a,(hl)
    lda (zHL0)
; 1:7BE5 inc  a
    inc a
; 1:7BE6 ld   (hl),a
    sta (zHL0)
; 1:7BE7 sub  0d0h
    sec
    sbc #$D0
; 1:7BE9 cp   008h
    cmp #$08
; 1:7BEB dec  l
    dec zL0
; 1:7BEC dec  l
    dec zL0
; 1:7BED ccf
; 1:7BEE ret  c
    bcc r339
    sec
    rts
r339:
; 1:7BEF ld   (hl),000h
    cla
    sta (zHL0)
; 1:7BF1 set  2,l
    smb2 zL0
; 1:7BF3 ld   e,(hl)
    lda (zHL0)
    sta zE0
; 1:7BF4 ld d,hi(0CB00h)
    ldx #>$2900
    stx zD0
; 1:7BF6 xor  a
    cla
; 1:7BF7 ld   (de),a
    sta (zDE0)
; 1:7BF8 ret
    clc
    rts
z_probe_add_player:
; 1:7BFC ld   hl,g_probes
    ldx #<($2B00)
    stx zL0
    ldx #>($2B00)
    stx zH0
; 1:7BFF ld   de,g_probes_1
    ldx #<($2B01)
    stx zE0
    ldx #>($2B01)
    stx zD0
; 1:7C02 ld   bc,0001bh
    ldx #<($001B)
    stx zC0
    stz zB0
; 1:7C05 ldir
    jsr n_ldir0
; 1:7C07 ld   a,(g_player_x)
    lda $2609
; 1:7C0A ld   d,a
    sta zD0
; 1:7C0B ld   a,(g_player_y)
    lda $260B
; 1:7C0E ld   e,a
    sta zE0
; 1:7C0F ld   hl,g_probes
    ldx #<($2B00)
    stx zL0
    ldx #>($2B00)
    stx zH0
; 1:7C12 ld   (hl),000h
    sax
    cla
    sta (zHL0)
    sax
; 1:7C14 inc  l
    inc zL0
; 1:7C15 add  a,0fch
    clc
    adc #$FC
; 1:7C17 ld   (hl),a
    sta (zHL0)
; 1:7C18 inc  l
    inc zL0
; 1:7C19 ld   (hl),d
    lda zD0
    sta (zHL0)
; 1:7C1A inc  l
    inc zL0
; 1:7C1B ld   a,0f9h
    lda #$F9
; 1:7C1D add  a,e
    clc
    adc zE0
; 1:7C1E ld   e,a
    sta zE0
; 1:7C1F ld   a,002h
    lda #$02
; 1:7C21 add  a,d
    clc
    adc zD0
; 1:7C22 ld   (hl),000h
    sax
    cla
    sta (zHL0)
    sax
; 1:7C24 inc  l
    inc zL0
; 1:7C25 ld   (hl),e
    sax
    lda zE0
    sta (zHL0)
    sax
; 1:7C26 inc  l
    inc zL0
; 1:7C27 ld   (hl),a
    sta (zHL0)
; 1:7C28 inc  l
    inc zL0
; 1:7C29 ld   a,0feh
    lda #$FE
; 1:7C2B add  a,d
    clc
    adc zD0
; 1:7C2C ld   (hl),000h
    sax
    cla
    sta (zHL0)
    sax
; 1:7C2E inc  l
    inc zL0
; 1:7C2F ld   (hl),e
    sax
    lda zE0
    sta (zHL0)
    sax
; 1:7C30 inc  l
    inc zL0
; 1:7C31 ld   (hl),a
    sta (zHL0)
; 1:7C32 ret
    rts
z_probe_add_shots:
; 1:7C33 ld   hl,0ea09h
    ldx #<($2B09)
    stx zL0
    ldx #>($2B09)
    stx zH0
; 1:7C36 exx
; 1:7C37 ld   hl,g_player_shots
    ldx #<($2800)
    stx zL1
    ldx #>($2800)
    stx zH1
; 1:7C3A ld   b,006h
    ldx #$06
    stx zB1
z_L_7C3C_x:
; 1:7C3C ld   a,(hl)
    lda (zHL1)
; 1:7C3D or   a
; 1:7C3E jr   z,L_7C52
    beq z_L_7C52_x
; 1:7C40 push hl
    ldx zH1
    phx
    ldx zL1
    phx
; 1:7C41 pop  ix
    plx
    stx zIX
    plx
    stx zIX+1
; 1:7C43 exx
; 1:7C44 ld   (hl),000h
    cla
    sta (zHL0)
; 1:7C46 inc  l
    inc zL0
; 1:7C47 ld   a,(ix+003h)
    ldy #$03
    lda (zIX),y
; 1:7C4A ld   (hl),a
    sta (zHL0)
; 1:7C4B inc  l
    inc zL0
; 1:7C4C ld   a,(ix+005h)
    ldy #$05
    lda (zIX),y
; 1:7C4F ld   (hl),a
    sta (zHL0)
; 1:7C50 inc  l
    inc zL0
; 1:7C51 exx
z_L_7C52_x:
; 1:7C52 ld   de,00020h
    ldx #<($0020)
    stx zE1
    stz zD1
; 1:7C55 add  hl,de
    clc
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
; 1:7C56 djnz L_7C3C
    dec zB1
    bne z_L_7C3C_x
; 1:7C58 exx
; 1:7C59 ld   (hl),0ffh
    lda #$FF
    sta (zHL0)
; 1:7C5B exx
; 1:7C5C ret
    rts
z_collide_enemyB_x:
; 1:7C5D ld   hl,g_enemyB
    ldx #<($2C00)
    stx zL1
    ldx #>($2C00)
    stx zH1
; 1:7C60 ld   b,008h
    ldx #$08
    stx zB1
z_L_7C62_x:
; 1:7C62 ld   a,(hl)
    lda (zHL1)
; 1:7C63 or   a
; 1:7C64 jr   z,L_7C6D
    beq z_L_7C6D_x
; 1:7C66 push hl
    ldx zH1
    phx
    ldx zL1
    phx
; 1:7C67 push bc
    ldx zB1
    phx
    ldx zC1
    phx
; 1:7C68 call objB_vs_probes
    jsr z_objB_vs_probes_x
; 1:7C6B pop  bc
    plx
    stx zC1
    plx
    stx zB1
; 1:7C6C pop  hl
    plx
    stx zL1
    plx
    stx zH1
z_L_7C6D_x:
; 1:7C6D ld   de,00080h
    ldx #<($0080)
    stx zE1
    stz zD1
; 1:7C70 add  hl,de
    clc
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
; 1:7C71 djnz L_7C62
    dec zB1
    bne z_L_7C62_x
; 1:7C73 ret
    rts
z_objB_vs_probes_x:
; 1:7C74 inc  l
    inc zL1
; 1:7C75 inc  l
    inc zL1
; 1:7C76 inc  l
    inc zL1
; 1:7C77 ld   a,(hl)
    lda (zHL1)
; 1:7C78 ld   e,a
    sta zE1
; 1:7C79 cp   0f0h
    cmp #$F0
; 1:7C7B ret  nc
    bcc r340
    rts
r340:
; 1:7C7C inc  l
    inc zL1
; 1:7C7D inc  l
    inc zL1
; 1:7C7E ld   d,(hl)
    lda (zHL1)
    sta zD1
; 1:7C7F push de
    ldx zD1
    phx
    ldx zE1
    phx
; 1:7C80 pop  iy
    plx
    stx zIY
    plx
    stx zIY+1
; 1:7C82 ld   de,0004bh
    ldx #<($004B)
    stx zE1
    stz zD1
; 1:7C85 add  hl,de
    clc
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
; 1:7C86 ld   a,(hl)
    lda (zHL1)
; 1:7C87 or   a
; 1:7C88 ret  z
    bne r341
    rts
r341:
; 1:7C89 rlca
    cmp #$80
    rol a
; 1:7C8A jp   c,L_7CC1
    bcc *+5
    jmp z_L_7CC1_x
; 1:7C8D rlca
    asl a
; 1:7C8E jp   c,L_7CBD
    bcs z_L_7CBD_x
; 1:7C91 push hl
    ldx zH1
    phx
    ldx zL1
    phx
; 1:7C92 call probes_vs_objB_box
    jsr z_probes_vs_objB_box_x
; 1:7C95 exx
; 1:7C96 ld   a,c
    lda zC0
; 1:7C97 exx
; 1:7C98 or   a
; 1:7C99 pop  hl
    php
    ply
    plx
    stx zL1
    plx
    stx zH1
    phy
    plp
; 1:7C9A ret  z
    bne r342
    rts
r342:
; 1:7C9B push hl
    ldx zH1
    phx
    ldx zL1
    phx
; 1:7C9C call objB_store_hit_flags
    jsr z_objB_store_hit_flags_x
; 1:7C9F pop  hl
    plx
    stx zL1
    plx
    stx zH1
; 1:7CA0 ld   de,00008h
    ldx #<($0008)
    stx zE1
    stz zD1
; 1:7CA3 ld   b,004h
    ldx #$04
    stx zB1
z_L_7CA5_x:
; 1:7CA5 add  hl,de
    clc
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
z_L_7CA6_x:
; 1:7CA6 ld   a,(hl)
    lda (zHL1)
; 1:7CA7 or   a
; 1:7CA8 ret  z
    bne r343
    rts
r343:
; 1:7CA9 push hl
    ldx zH1
    phx
    ldx zL1
    phx
; 1:7CAA push bc
    ldx zB1
    phx
    ldx zC1
    phx
; 1:7CAB call probes_vs_objB_box
    jsr z_probes_vs_objB_box_x
; 1:7CAE exx
; 1:7CAF ld   a,c
    lda zC0
; 1:7CB0 exx
; 1:7CB1 or   a
; 1:7CB2 pop  bc
    php
    ply
    plx
    stx zC1
    plx
    stx zB1
    phy
    plp
; 1:7CB3 pop  hl
    php
    ply
    plx
    stx zL1
    plx
    stx zH1
    phy
    plp
; 1:7CB4 call nz,objB_store_hit_flags
    beq r344
    jsr z_objB_store_hit_flags_x
r344:
; 1:7CB7 ld   de,00008h
    ldx #<($0008)
    stx zE1
    stz zD1
; 1:7CBA djnz L_7CA5
    dec zB1
    bne z_L_7CA5_x
; 1:7CBC ret
    rts
z_L_7CBD_x:
; 1:7CBD ld   b,005h
    ldx #$05
    stx zB1
; 1:7CBF jr   L_7CA6
    bra z_L_7CA6_x
z_L_7CC1_x:
; 1:7CC1 push hl
    ldx zH1
    phx
    ldx zL1
    phx
; 1:7CC2 call probes_vs_objB_box
    jsr z_probes_vs_objB_box_x
; 1:7CC5 pop  hl
    plx
    stx zL1
    plx
    stx zH1
; 1:7CC6 exx
; 1:7CC7 ld   a,c
    lda zC0
; 1:7CC8 exx
; 1:7CC9 or   a
; 1:7CCA ret  z
    bne r345
    rts
r345:
; 1:7CCB jp   objB_store_hit_flags
    bra z_objB_store_hit_flags_x
z_objB_store_hit_flags_x:
; 1:7D64 set  2,l
    smb2 zL1
; 1:7D66 inc  l
    inc zL1
; 1:7D67 cp   004h
; 1:7D69 exx
; 1:7D6A ld   a,c
    lda zC0
; 1:7D6B exx
; 1:7D6C ld   (hl),a
    sta (zHL1)
; 1:7D6D ret
    rts
z_probes_vs_objB_box_x:
; 1:7CCE exx
; 1:7CCF ld   c,000h
    stz zC0
; 1:7CD1 exx
; 1:7CD2 push iy
    ldx zIY+1
    phx
    ldx zIY
    phx
; 1:7CD4 pop  de
    plx
    stx zE1
    plx
    stx zD1
; 1:7CD5 inc  l
    inc zL1
; 1:7CD6 ld   a,(hl)
    lda (zHL1)
; 1:7CD7 add  a,e
    clc
    adc zE1
; 1:7CD8 ld   e,a
    sta zE1
; 1:7CD9 inc  l
    inc zL1
; 1:7CDA ld   a,(hl)
    lda (zHL1)
; 1:7CDB add  a,d
    clc
    adc zD1
; 1:7CDC ld   d,a
    sta zD1
; 1:7CDD inc  l
    inc zL1
; 1:7CDE ld   c,(hl)
    lda (zHL1)
    sta zC1
; 1:7CDF inc  l
    inc zL1
; 1:7CE0 ld   b,(hl)
    lda (zHL1)
    sta zB1
; 1:7CE1 inc  l
    inc zL1
; 1:7CE2 inc  l
    inc zL1
; 1:7CE3 ld   a,(hl)
    lda (zHL1)
; 1:7CE4 rrca
    lsr a
    bcc m346
    ora #$80
m346:
; 1:7CE5 jr   c,L_7D13
    bcs z_L_7D13_x
; 1:7CE7 rrca
    lsr a
; 1:7CE8 jr   c,L_7D0E
    bcs z_L_7D0E_x
; 1:7CEA ld   hl,0eaffh
    ldx #<($2BFF)
    stx zL1
    ldx #>($2BFF)
    stx zH1
; 1:7CED call probe_vs_box
    jsr z_probe_vs_box_x
; 1:7CF0 call probe_vs_box
    jsr z_probe_vs_box_x
; 1:7CF3 call probe_vs_box
    jsr z_probe_vs_box_x
z_L_7CF6_x:
; 1:7CF6 call probe_vs_box
    jsr z_probe_vs_box_x
; 1:7CF9 ret  c
    bcc r348
    rts
r348:
; 1:7CFA call probe_vs_box
    jsr z_probe_vs_box_x
; 1:7CFD ret  c
    bcc r349
    rts
r349:
; 1:7CFE call probe_vs_box
    jsr z_probe_vs_box_x
; 1:7D01 ret  c
    bcc r350
    rts
r350:
; 1:7D02 call probe_vs_box
    jsr z_probe_vs_box_x
; 1:7D05 ret  c
    bcc r351
    rts
r351:
; 1:7D06 call probe_vs_box
    jsr z_probe_vs_box_x
; 1:7D09 ret  c
    bcc r352
    rts
r352:
; 1:7D0A call probe_vs_box
    jsr z_probe_vs_box_x
; 1:7D0D ret
    rts
z_L_7D0E_x:
; 1:7D0E ld   hl,0ea08h
    ldx #<($2B08)
    stx zL1
    ldx #>($2B08)
    stx zH1
; 1:7D11 jr   L_7CF6
    bra z_L_7CF6_x
z_L_7D13_x:
; 1:7D13 rrca
    lsr a
; 1:7D14 ret  c
    bcc r354
    rts
r354:
; 1:7D15 ld   hl,0eaffh
    ldx #<($2BFF)
    stx zL1
    ldx #>($2BFF)
    stx zH1
; 1:7D18 call probe_vs_box
    jsr z_probe_vs_box_x
; 1:7D1B call probe_vs_box
    jsr z_probe_vs_box_x
; 1:7D1E jp   probe_vs_box
    bra z_probe_vs_box_x
z_probe_vs_box_x:
; 1:7D21 inc  l
    inc zL1
; 1:7D22 ld   a,(hl)
    lda (zHL1)
; 1:7D23 rlca
    asl a
; 1:7D24 ret  c
    bcc r355
    sec
    rts
r355:
; 1:7D25 inc  l
    inc zL1
; 1:7D26 ld   a,e
    lda zE1
; 1:7D27 sub  (hl)
    sec
    sbc (zHL1)
; 1:7D28 add  a,c
    clc
    adc zC1
; 1:7D29 inc  l
    inc zL1
; 1:7D2A ret  nc
    bcs r356
    clc
    rts
r356:
; 1:7D2B ld   a,d
    lda zD1
; 1:7D2C sub  (hl)
    sec
    sbc (zHL1)
; 1:7D2D add  a,b
    clc
    adc zB1
; 1:7D2E ret  nc
    bcs r357
    clc
    rts
r357:
; 1:7D2F dec  l
    dec zL1
; 1:7D30 dec  l
    dec zL1
; 1:7D31 ld   (hl),001h
    lda #$01
    sta (zHL1)
; 1:7D33 inc  l
    inc zL1
; 1:7D34 inc  l
    inc zL1
; 1:7D35 ld   a,l
    lda zL1
; 1:7D36 cp   00ah
    cmp #$0A
; 1:7D38 jr   c,L_7D4A
    bcc z_L_7D4A_x
; 1:7D3A exx
; 1:7D3B ld   a,(g_weapon)
    lda $2640
; 1:7D3E ld   e,a
    sta zE0
; 1:7D3F ld   d,000h
    stz zD0
; 1:7D41 ld   hl,tbl_weapon_damage_flag
    ldx #<(d_tbl_weapon_damage_flag)
    stx zL0
    ldx #>(d_tbl_weapon_damage_flag)
    stx zH0
; 1:7D44 add  hl,de
    clc
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
; 1:7D45 ld   a,(hl)
    lda (zHL0)
; 1:7D46 or   c
    ora zC0
; 1:7D47 ld   c,a
    sta zC0
; 1:7D48 exx
; 1:7D49 ret
    clc
    rts
z_L_7D4A_x:
; 1:7D4A ld   a,(g_player_height)
    lda $260D
; 1:7D4D cp   002h
    cmp #$02
; 1:7D4F ret  nc
    bcc r358
    clc
    rts
r358:
; 1:7D50 ld   a,(g_invincible_timer)
    lda $2658
; 1:7D53 or   a
; 1:7D54 ret  nz
    beq r359
    clc
    rts
r359:
; 1:7D55 exx
; 1:7D56 ld   a,004h
    lda #$04
; 1:7D58 or   c
    ora zC0
; 1:7D59 ld   c,a
    sta zC0
; 1:7D5A exx
; 1:7D5B scf
; 1:7D5C ret
    sec
    rts
z_probe_vs_box:
; 1:7D21 inc  l
    inc zL0
; 1:7D22 ld   a,(hl)
    lda (zHL0)
; 1:7D23 rlca
    asl a
; 1:7D24 ret  c
    bcc r360
    sec
    rts
r360:
; 1:7D25 inc  l
    inc zL0
; 1:7D26 ld   a,e
    lda zE0
; 1:7D27 sub  (hl)
    sec
    sbc (zHL0)
; 1:7D28 add  a,c
    clc
    adc zC0
; 1:7D29 inc  l
    inc zL0
; 1:7D2A ret  nc
    bcs r361
    clc
    rts
r361:
; 1:7D2B ld   a,d
    lda zD0
; 1:7D2C sub  (hl)
    sec
    sbc (zHL0)
; 1:7D2D add  a,b
    clc
    adc zB0
; 1:7D2E ret  nc
    bcs r362
    clc
    rts
r362:
; 1:7D2F dec  l
    dec zL0
; 1:7D30 dec  l
    dec zL0
; 1:7D31 ld   (hl),001h
    lda #$01
    sta (zHL0)
; 1:7D33 inc  l
    inc zL0
; 1:7D34 inc  l
    inc zL0
; 1:7D35 ld   a,l
    lda zL0
; 1:7D36 cp   00ah
    cmp #$0A
; 1:7D38 jr   c,L_7D4A
    bcc z_L_7D4A
; 1:7D3A exx
; 1:7D3B ld   a,(g_weapon)
    lda $2640
; 1:7D3E ld   e,a
    sta zE1
; 1:7D3F ld   d,000h
    stz zD1
; 1:7D41 ld   hl,tbl_weapon_damage_flag
    ldx #<(d_tbl_weapon_damage_flag)
    stx zL1
    ldx #>(d_tbl_weapon_damage_flag)
    stx zH1
; 1:7D44 add  hl,de
    clc
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
; 1:7D45 ld   a,(hl)
    lda (zHL1)
; 1:7D46 or   c
    ora zC1
; 1:7D47 ld   c,a
    sta zC1
; 1:7D48 exx
; 1:7D49 ret
    clc
    rts
z_L_7D4A:
; 1:7D4A ld   a,(g_player_height)
    lda $260D
; 1:7D4D cp   002h
    cmp #$02
; 1:7D4F ret  nc
    bcc r363
    clc
    rts
r363:
; 1:7D50 ld   a,(g_invincible_timer)
    lda $2658
; 1:7D53 or   a
; 1:7D54 ret  nz
    beq r364
    clc
    rts
r364:
; 1:7D55 exx
; 1:7D56 ld   a,004h
    lda #$04
; 1:7D58 or   c
    ora zC1
; 1:7D59 ld   c,a
    sta zC1
; 1:7D5A exx
; 1:7D5B scf
; 1:7D5C ret
    sec
    rts
z_player_hit_allowance_dec:
; 1:7D5D exx
; 1:7D5E ld   hl,g_player_hp
    ldx #<($2634)
    stx zL1
    ldx #>($2634)
    stx zH1
; 1:7D61 dec  (hl)
    lda (zHL1)
    dec a
    sta (zHL1)
; 1:7D62 exx
; 1:7D63 ret
    rts
z_player_hit_allowance_dec_x:
; 1:7D5D exx
; 1:7D5E ld   hl,g_player_hp
    ldx #<($2634)
    stx zL0
    ldx #>($2634)
    stx zH0
; 1:7D61 dec  (hl)
    lda (zHL0)
    dec a
    sta (zHL0)
; 1:7D62 exx
; 1:7D63 ret
    rts
z_player_shots_mark_hit:
; 1:7D75 ld   hl,0ea09h
    ldx #<($2B09)
    stx zL0
    ldx #>($2B09)
    stx zH0
; 1:7D78 exx
; 1:7D79 ld   hl,g_player_shots
    ldx #<($2800)
    stx zL1
    ldx #>($2800)
    stx zH1
; 1:7D7C ld   b,006h
    ldx #$06
    stx zB1
z_L_7D7E_x:
; 1:7D7E ld   a,(hl)
    lda (zHL1)
; 1:7D7F or   a
; 1:7D80 jr   z,L_7D8D
    beq z_L_7D8D_x
; 1:7D82 exx
; 1:7D83 ld   a,(hl)
    lda (zHL0)
; 1:7D84 inc  l
    inc zL0
; 1:7D85 inc  l
    inc zL0
; 1:7D86 inc  l
    inc zL0
; 1:7D87 dec  a
    dec a
; 1:7D88 exx
; 1:7D89 jr   nz,L_7D8D
    bne z_L_7D8D_x
; 1:7D8B ld   (hl),0ffh
    lda #$FF
    sta (zHL1)
z_L_7D8D_x:
; 1:7D8D ld   de,00020h
    ldx #<($0020)
    stx zE1
    stz zD1
; 1:7D90 add  hl,de
    clc
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
; 1:7D91 djnz L_7D7E
    dec zB1
    bne z_L_7D7E_x
; 1:7D93 ret
    rts
z_player_shots_mark_hit_x:
; 1:7D75 ld   hl,0ea09h
    ldx #<($2B09)
    stx zL1
    ldx #>($2B09)
    stx zH1
; 1:7D78 exx
; 1:7D79 ld   hl,g_player_shots
    ldx #<($2800)
    stx zL0
    ldx #>($2800)
    stx zH0
; 1:7D7C ld   b,006h
    ldx #$06
    stx zB0
z_L_7D7E:
; 1:7D7E ld   a,(hl)
    lda (zHL0)
; 1:7D7F or   a
; 1:7D80 jr   z,L_7D8D
    beq z_L_7D8D
; 1:7D82 exx
; 1:7D83 ld   a,(hl)
    lda (zHL1)
; 1:7D84 inc  l
    inc zL1
; 1:7D85 inc  l
    inc zL1
; 1:7D86 inc  l
    inc zL1
; 1:7D87 dec  a
    dec a
; 1:7D88 exx
; 1:7D89 jr   nz,L_7D8D
    bne z_L_7D8D
; 1:7D8B ld   (hl),0ffh
    lda #$FF
    sta (zHL0)
z_L_7D8D:
; 1:7D8D ld   de,00020h
    ldx #<($0020)
    stx zE0
    stz zD0
; 1:7D90 add  hl,de
    clc
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
; 1:7D91 djnz L_7D7E
    dec zB0
    bne z_L_7D7E
; 1:7D93 ret
    rts
z_collide_enemyA_x:
; 1:7D94 ld   hl,g_enemyA
    ldx #<($3400)
    stx zL1
    ldx #>($3400)
    stx zH1
; 1:7D97 ld   b,00ah
    ldx #$0A
    stx zB1
z_L_7D99_x:
; 1:7D99 ld   a,(hl)
    lda (zHL1)
; 1:7D9A or   a
; 1:7D9B jr   z,L_7DAA
    beq z_L_7DAA_x
; 1:7D9D push hl
    ldx zH1
    phx
    ldx zL1
    phx
; 1:7D9E push bc
    ldx zB1
    phx
    ldx zC1
    phx
; 1:7D9F call objA_vs_probes
    jsr z_objA_vs_probes_x
; 1:7DA2 exx
; 1:7DA3 ld   a,c
    lda zC0
; 1:7DA4 or   a
; 1:7DA5 call nz,objA_apply_hit_flags
    beq r365
    jsr z_objA_apply_hit_flags
r365:
; 1:7DA8 pop  bc
    plx
    stx zC0
    plx
    stx zB0
; 1:7DA9 pop  hl
    plx
    stx zL0
    plx
    stx zH0
z_L_7DAA:
; 1:7DAA ld   de,00080h
    ldx #<($0080)
    stx zE0
    stz zD0
; 1:7DAD add  hl,de
    clc
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
; 1:7DAE djnz L_7D99
    dec zB0
    bne z_L_7D99
; 1:7DB0 ret
    rmb0 zXP
    rts
z_L_7D99:
; 1:7D99 ld   a,(hl)
    lda (zHL0)
; 1:7D9A or   a
; 1:7D9B jr   z,L_7DAA
    beq z_L_7DAA
; 1:7D9D push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 1:7D9E push bc
    ldx zB0
    phx
    ldx zC0
    phx
; 1:7D9F call objA_vs_probes
    jsr z_objA_vs_probes
; 1:7DA2 exx
; 1:7DA3 ld   a,c
    lda zC1
; 1:7DA4 or   a
; 1:7DA5 call nz,objA_apply_hit_flags
    beq r366
    jsr z_objA_apply_hit_flags_x
r366:
; 1:7DA8 pop  bc
    plx
    stx zC1
    plx
    stx zB1
; 1:7DA9 pop  hl
    plx
    stx zL1
    plx
    stx zH1
z_L_7DAA_x:
; 1:7DAA ld   de,00080h
    ldx #<($0080)
    stx zE1
    stz zD1
; 1:7DAD add  hl,de
    clc
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
; 1:7DAE djnz L_7D99
    dec zB1
    bne z_L_7D99_x
; 1:7DB0 ret
    smb0 zXP
    rts
z_objA_vs_probes:
; 1:7DB1 exx
; 1:7DB2 ld   c,000h
    stz zC1
; 1:7DB4 exx
; 1:7DB5 push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 1:7DB6 pop  ix
    plx
    stx zIX
    plx
    stx zIX+1
; 1:7DB8 inc  l
    inc zL0
; 1:7DB9 inc  l
    inc zL0
; 1:7DBA inc  l
    inc zL0
; 1:7DBB ld   e,(hl)
    lda (zHL0)
    sta zE0
; 1:7DBC inc  l
    inc zL0
; 1:7DBD inc  l
    inc zL0
; 1:7DBE ld   d,(hl)
    lda (zHL0)
    sta zD0
; 1:7DBF ld   a,l
    lda zL0
; 1:7DC0 add  a,06bh
    clc
    adc #$6B
; 1:7DC2 ld   l,a
    sta zL0
; 1:7DC3 ld   a,(hl)
    lda (zHL0)
; 1:7DC4 add  a,e
    clc
    adc zE0
; 1:7DC5 ld   e,a
    sta zE0
; 1:7DC6 inc  l
    inc zL0
; 1:7DC7 ld   a,(hl)
    lda (zHL0)
; 1:7DC8 add  a,d
    clc
    adc zD0
; 1:7DC9 ld   d,a
    sta zD0
; 1:7DCA inc  l
    inc zL0
; 1:7DCB ld   c,(hl)
    lda (zHL0)
    sta zC0
; 1:7DCC inc  l
    inc zL0
; 1:7DCD ld   b,(hl)
    lda (zHL0)
    sta zB0
; 1:7DCE inc  l
    inc zL0
; 1:7DCF ld   a,(hl)
    lda (zHL0)
; 1:7DD0 dec  a
    dec a
; 1:7DD1 jr   z,L_7E05
    beq z_L_7E05
; 1:7DD3 dec  a
    dec a
; 1:7DD4 jr   z,L_7E0A
    beq z_L_7E0A
; 1:7DD6 dec  a
    dec a
; 1:7DD7 ret  z
    bne r367
    rts
r367:
; 1:7DD8 ld   hl,0eaffh
    ldx #<($2BFF)
    stx zL0
    ldx #>($2BFF)
    stx zH0
; 1:7DDB call probe_vs_box
    jsr z_probe_vs_box
; 1:7DDE call c,player_hit_allowance_dec
    bcc r368
    jsr z_player_hit_allowance_dec
r368:
; 1:7DE1 call probe_vs_box
    jsr z_probe_vs_box
; 1:7DE4 call c,player_hit_allowance_dec
    bcc r369
    jsr z_player_hit_allowance_dec
r369:
; 1:7DE7 call probe_vs_box
    jsr z_probe_vs_box
; 1:7DEA call c,player_hit_allowance_dec
    bcc r370
    jsr z_player_hit_allowance_dec
r370:
z_L_7DED:
; 1:7DED call probe_vs_box
    jsr z_probe_vs_box
; 1:7DF0 ret  c
    bcc r371
    rts
r371:
; 1:7DF1 call probe_vs_box
    jsr z_probe_vs_box
; 1:7DF4 ret  c
    bcc r372
    rts
r372:
; 1:7DF5 call probe_vs_box
    jsr z_probe_vs_box
; 1:7DF8 ret  c
    bcc r373
    rts
r373:
; 1:7DF9 call probe_vs_box
    jsr z_probe_vs_box
; 1:7DFC ret  c
    bcc r374
    rts
r374:
; 1:7DFD call probe_vs_box
    jsr z_probe_vs_box
; 1:7E00 ret  c
    bcc r375
    rts
r375:
; 1:7E01 call probe_vs_box
    jsr z_probe_vs_box
; 1:7E04 ret
    rts
z_L_7E05:
; 1:7E05 ld   hl,0ea08h
    ldx #<($2B08)
    stx zL0
    ldx #>($2B08)
    stx zH0
; 1:7E08 jr   L_7DED
    bra z_L_7DED
z_L_7E0A:
; 1:7E0A ld   hl,0eaffh
    ldx #<($2BFF)
    stx zL0
    ldx #>($2BFF)
    stx zH0
; 1:7E0D call probe_vs_box
    jsr z_probe_vs_box
; 1:7E10 call c,player_hit_allowance_dec
    bcc r376
    jsr z_player_hit_allowance_dec
r376:
; 1:7E13 call probe_vs_box
    jsr z_probe_vs_box
; 1:7E16 call c,player_hit_allowance_dec
    bcc r377
    jsr z_player_hit_allowance_dec
r377:
; 1:7E19 call probe_vs_box
    jsr z_probe_vs_box
; 1:7E1C call c,player_hit_allowance_dec
    bcc r378
    jsr z_player_hit_allowance_dec
r378:
; 1:7E1F ret
    rts
z_objA_vs_probes_x:
; 1:7DB1 exx
; 1:7DB2 ld   c,000h
    stz zC0
; 1:7DB4 exx
; 1:7DB5 push hl
    ldx zH1
    phx
    ldx zL1
    phx
; 1:7DB6 pop  ix
    plx
    stx zIX
    plx
    stx zIX+1
; 1:7DB8 inc  l
    inc zL1
; 1:7DB9 inc  l
    inc zL1
; 1:7DBA inc  l
    inc zL1
; 1:7DBB ld   e,(hl)
    lda (zHL1)
    sta zE1
; 1:7DBC inc  l
    inc zL1
; 1:7DBD inc  l
    inc zL1
; 1:7DBE ld   d,(hl)
    lda (zHL1)
    sta zD1
; 1:7DBF ld   a,l
    lda zL1
; 1:7DC0 add  a,06bh
    clc
    adc #$6B
; 1:7DC2 ld   l,a
    sta zL1
; 1:7DC3 ld   a,(hl)
    lda (zHL1)
; 1:7DC4 add  a,e
    clc
    adc zE1
; 1:7DC5 ld   e,a
    sta zE1
; 1:7DC6 inc  l
    inc zL1
; 1:7DC7 ld   a,(hl)
    lda (zHL1)
; 1:7DC8 add  a,d
    clc
    adc zD1
; 1:7DC9 ld   d,a
    sta zD1
; 1:7DCA inc  l
    inc zL1
; 1:7DCB ld   c,(hl)
    lda (zHL1)
    sta zC1
; 1:7DCC inc  l
    inc zL1
; 1:7DCD ld   b,(hl)
    lda (zHL1)
    sta zB1
; 1:7DCE inc  l
    inc zL1
; 1:7DCF ld   a,(hl)
    lda (zHL1)
; 1:7DD0 dec  a
    dec a
; 1:7DD1 jr   z,L_7E05
    beq z_L_7E05_x
; 1:7DD3 dec  a
    dec a
; 1:7DD4 jr   z,L_7E0A
    beq z_L_7E0A_x
; 1:7DD6 dec  a
    dec a
; 1:7DD7 ret  z
    bne r379
    rts
r379:
; 1:7DD8 ld   hl,0eaffh
    ldx #<($2BFF)
    stx zL1
    ldx #>($2BFF)
    stx zH1
; 1:7DDB call probe_vs_box
    jsr z_probe_vs_box_x
; 1:7DDE call c,player_hit_allowance_dec
    bcc r380
    jsr z_player_hit_allowance_dec_x
r380:
; 1:7DE1 call probe_vs_box
    jsr z_probe_vs_box_x
; 1:7DE4 call c,player_hit_allowance_dec
    bcc r381
    jsr z_player_hit_allowance_dec_x
r381:
; 1:7DE7 call probe_vs_box
    jsr z_probe_vs_box_x
; 1:7DEA call c,player_hit_allowance_dec
    bcc r382
    jsr z_player_hit_allowance_dec_x
r382:
z_L_7DED_x:
; 1:7DED call probe_vs_box
    jsr z_probe_vs_box_x
; 1:7DF0 ret  c
    bcc r383
    rts
r383:
; 1:7DF1 call probe_vs_box
    jsr z_probe_vs_box_x
; 1:7DF4 ret  c
    bcc r384
    rts
r384:
; 1:7DF5 call probe_vs_box
    jsr z_probe_vs_box_x
; 1:7DF8 ret  c
    bcc r385
    rts
r385:
; 1:7DF9 call probe_vs_box
    jsr z_probe_vs_box_x
; 1:7DFC ret  c
    bcc r386
    rts
r386:
; 1:7DFD call probe_vs_box
    jsr z_probe_vs_box_x
; 1:7E00 ret  c
    bcc r387
    rts
r387:
; 1:7E01 call probe_vs_box
    jsr z_probe_vs_box_x
; 1:7E04 ret
    rts
z_L_7E05_x:
; 1:7E05 ld   hl,0ea08h
    ldx #<($2B08)
    stx zL1
    ldx #>($2B08)
    stx zH1
; 1:7E08 jr   L_7DED
    bra z_L_7DED_x
z_L_7E0A_x:
; 1:7E0A ld   hl,0eaffh
    ldx #<($2BFF)
    stx zL1
    ldx #>($2BFF)
    stx zH1
; 1:7E0D call probe_vs_box
    jsr z_probe_vs_box_x
; 1:7E10 call c,player_hit_allowance_dec
    bcc r388
    jsr z_player_hit_allowance_dec_x
r388:
; 1:7E13 call probe_vs_box
    jsr z_probe_vs_box_x
; 1:7E16 call c,player_hit_allowance_dec
    bcc r389
    jsr z_player_hit_allowance_dec_x
r389:
; 1:7E19 call probe_vs_box
    jsr z_probe_vs_box_x
; 1:7E1C call c,player_hit_allowance_dec
    bcc r390
    jsr z_player_hit_allowance_dec_x
r390:
; 1:7E1F ret
    rts
z_objA_apply_hit_flags:
; 1:7E20 ld   a,(ix+000h)
    lda (zIX)
; 1:7E23 ld   (g_unused_hit_obj_type),a
    sta $25C7
; 1:7E26 cp   00ah
    cmp #$0A
; 1:7E28 jp   z,L_7E47
    beq z_L_7E47
; 1:7E2B cp   00bh
    cmp #$0B
; 1:7E2D jp   z,L_7E59
    beq z_L_7E59
; 1:7E30 ld   a,(g_ram_timer)
    lda $2660
; 1:7E33 or   a
; 1:7E34 jr   z,L_7E3A
    beq z_L_7E3A
; 1:7E36 bit  2,c
    tst #$04,zC0
; 1:7E38 jr   nz,L_7E3E
    bne z_L_7E3E
z_L_7E3A:
; 1:7E3A ld   (ix+013h),c
    ldy #$13
    lda zC0
    sta (zIX),y
; 1:7E3D ret
    rts
z_L_7E3E:
; 1:7E3E ld   (ix+012h),001h
    ldy #$12
    lda #$01
    sta (zIX),y
; 1:7E42 ld   (ix+013h),002h
    ldy #$13
    lda #$02
    sta (zIX),y
; 1:7E46 ret
    rts
z_L_7E47:
; 1:7E47 ld   a,(g_ram_timer)
    lda $2660
; 1:7E4A or   a
; 1:7E4B jr   z,L_7E52
    beq z_L_7E52
; 1:7E4D bit  2,c
    tst #$04,zC0
; 1:7E4F jp   nz,snake_redirect_hit_keep_ix
    bne z_snake_redirect_hit_keep_ix
z_L_7E52:
; 1:7E52 ld   a,c
    lda zC0
; 1:7E53 and  00bh
    and #$0B
; 1:7E55 ret  z
    bne r391
    rts
r391:
; 1:7E56 jp   snake_redirect_hit_keep_ix
    bra z_snake_redirect_hit_keep_ix
z_L_7E59:
; 1:7E59 ld   a,(g_ram_timer)
    lda $2660
; 1:7E5C or   a
; 1:7E5D ret  z
    bne r392
    rts
r392:
; 1:7E5E push ix
    ldx zIX+1
    phx
    ldx zIX
    phx
; 1:7E60 ld   l,(ix+01ah)
    ldy #$1A
    lda (zIX),y
    sta zL0
; 1:7E63 ld   h,(ix+01bh)
    ldy #$1B
    lda (zIX),y
    sta zH0
; 1:7E66 push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 1:7E67 pop  ix
    plx
    stx zIX
    plx
    stx zIX+1
; 1:7E69 call snake_redirect_hit_keep_ix
    jsr z_snake_redirect_hit_keep_ix
; 1:7E6C pop  ix
    plx
    plx
; 1:7E6E ret
    rts
z_snake_redirect_hit_keep_ix:
; 2:9F9F push ix
    ldx zIX+1
    phx
    ldx zIX
    phx
; 2:9FA1 call snake_redirect_hit
    jsr z_snake_redirect_hit
; 2:9FA4 pop  ix
    plx
    plx
; 2:9FA6 ret
    rts
z_objA_apply_hit_flags_x:
; 1:7E20 ld   a,(ix+000h)
    lda (zIX)
; 1:7E23 ld   (g_unused_hit_obj_type),a
    sta $25C7
; 1:7E26 cp   00ah
    cmp #$0A
; 1:7E28 jp   z,L_7E47
    beq z_L_7E47_x
; 1:7E2B cp   00bh
    cmp #$0B
; 1:7E2D jp   z,L_7E59
    beq z_L_7E59_x
; 1:7E30 ld   a,(g_ram_timer)
    lda $2660
; 1:7E33 or   a
; 1:7E34 jr   z,L_7E3A
    beq z_L_7E3A_x
; 1:7E36 bit  2,c
    tst #$04,zC1
; 1:7E38 jr   nz,L_7E3E
    bne z_L_7E3E_x
z_L_7E3A_x:
; 1:7E3A ld   (ix+013h),c
    ldy #$13
    lda zC1
    sta (zIX),y
; 1:7E3D ret
    rts
z_L_7E3E_x:
; 1:7E3E ld   (ix+012h),001h
    ldy #$12
    lda #$01
    sta (zIX),y
; 1:7E42 ld   (ix+013h),002h
    ldy #$13
    lda #$02
    sta (zIX),y
; 1:7E46 ret
    rts
z_L_7E47_x:
; 1:7E47 ld   a,(g_ram_timer)
    lda $2660
; 1:7E4A or   a
; 1:7E4B jr   z,L_7E52
    beq z_L_7E52_x
; 1:7E4D bit  2,c
    tst #$04,zC1
; 1:7E4F jp   nz,snake_redirect_hit_keep_ix
    bne z_snake_redirect_hit_keep_ix_x
z_L_7E52_x:
; 1:7E52 ld   a,c
    lda zC1
; 1:7E53 and  00bh
    and #$0B
; 1:7E55 ret  z
    bne r393
    rts
r393:
; 1:7E56 jp   snake_redirect_hit_keep_ix
    bra z_snake_redirect_hit_keep_ix_x
z_L_7E59_x:
; 1:7E59 ld   a,(g_ram_timer)
    lda $2660
; 1:7E5C or   a
; 1:7E5D ret  z
    bne r394
    rts
r394:
; 1:7E5E push ix
    ldx zIX+1
    phx
    ldx zIX
    phx
; 1:7E60 ld   l,(ix+01ah)
    ldy #$1A
    lda (zIX),y
    sta zL1
; 1:7E63 ld   h,(ix+01bh)
    ldy #$1B
    lda (zIX),y
    sta zH1
; 1:7E66 push hl
    ldx zH1
    phx
    ldx zL1
    phx
; 1:7E67 pop  ix
    plx
    stx zIX
    plx
    stx zIX+1
; 1:7E69 call snake_redirect_hit_keep_ix
    jsr z_snake_redirect_hit_keep_ix_x
; 1:7E6C pop  ix
    plx
    plx
; 1:7E6E ret
    rts
z_snake_redirect_hit_keep_ix_x:
; 2:9F9F push ix
    ldx zIX+1
    phx
    ldx zIX
    phx
; 2:9FA1 call snake_redirect_hit
    jsr z_snake_redirect_hit_x
; 2:9FA4 pop  ix
    plx
    plx
; 2:9FA6 ret
    rts
z_collide_items:
; 1:7E6F ld   a,(g_player_state)
    lda $2600
; 1:7E72 cp   002h
    cmp #$02
; 1:7E74 ret  z
    bne r395
    rmb0 zXP
    rts
r395:
; 1:7E75 ld   a,(g_player_draw_y)
    lda $2621
; 1:7E78 sub  002h
    sec
    sbc #$02
; 1:7E7A ld   e,a
    sta zE0
; 1:7E7B ld   a,(g_player_draw_x)
    lda $2620
; 1:7E7E sub  002h
    sec
    sbc #$02
; 1:7E80 ld   d,a
    sta zD0
; 1:7E81 exx
; 1:7E82 ld   hl,g_items
    ldx #<($2A00)
    stx zL1
    ldx #>($2A00)
    stx zH1
; 1:7E85 ld   b,010h
    ldx #$10
    stx zB1
z_L_7E87_x:
; 1:7E87 ld   a,(hl)
    lda (zHL1)
; 1:7E88 cp   003h
    cmp #$03
; 1:7E8A jr   nz,L_7E94
    bne z_L_7E94_x
; 1:7E8C push hl
    ldx zH1
    phx
    ldx zL1
    phx
; 1:7E8D push bc
    ldx zB1
    phx
    ldx zC1
    phx
; 1:7E8E call item_check_pickup
    jsr z_item_check_pickup_x
    bbs0 zXP,z_i1_7E91_8267_x
z_i1_7E91_8267:
; 1:7E91 exx
; 1:7E92 pop  bc
    plx
    stx zC1
    plx
    stx zB1
; 1:7E93 pop  hl
    plx
    stx zL1
    plx
    stx zH1
z_L_7E94_x:
; 1:7E94 ld   de,00010h
    ldx #<($0010)
    stx zE1
    stz zD1
; 1:7E97 add  hl,de
    clc
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
; 1:7E98 djnz L_7E87
    dec zB1
    bne z_L_7E87_x
; 1:7E9A ret
    smb0 zXP
    rts
z_i1_7E91_8267_x:
; 1:7E91 exx
; 1:7E92 pop  bc
    plx
    stx zC0
    plx
    stx zB0
; 1:7E93 pop  hl
    plx
    stx zL0
    plx
    stx zH0
z_L_7E94:
; 1:7E94 ld   de,00010h
    ldx #<($0010)
    stx zE0
    stz zD0
; 1:7E97 add  hl,de
    clc
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
; 1:7E98 djnz L_7E87
    dec zB0
    bne z_L_7E87
; 1:7E9A ret
    rmb0 zXP
    rts
z_L_7E87:
; 1:7E87 ld   a,(hl)
    lda (zHL0)
; 1:7E88 cp   003h
    cmp #$03
; 1:7E8A jr   nz,L_7E94
    bne z_L_7E94
; 1:7E8C push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 1:7E8D push bc
    ldx zB0
    phx
    ldx zC0
    phx
; 1:7E8E call item_check_pickup
    jsr z_item_check_pickup
    bbs0 zXP,z_i1_7E91_8267_x
    bra z_i1_7E91_8267
z_collide_items_x:
; 1:7E6F ld   a,(g_player_state)
    lda $2600
; 1:7E72 cp   002h
    cmp #$02
; 1:7E74 ret  z
    bne r396
    smb0 zXP
    rts
r396:
; 1:7E75 ld   a,(g_player_draw_y)
    lda $2621
; 1:7E78 sub  002h
    sec
    sbc #$02
; 1:7E7A ld   e,a
    sta zE1
; 1:7E7B ld   a,(g_player_draw_x)
    lda $2620
; 1:7E7E sub  002h
    sec
    sbc #$02
; 1:7E80 ld   d,a
    sta zD1
; 1:7E81 exx
; 1:7E82 ld   hl,g_items
    ldx #<($2A00)
    stx zL0
    ldx #>($2A00)
    stx zH0
; 1:7E85 ld   b,010h
    ldx #$10
    stx zB0
    bra z_L_7E87
z_item_check_pickup:
; 1:7E9B inc  l
    inc zL0
; 1:7E9C inc  l
    inc zL0
; 1:7E9D ld   a,(hl)
    lda (zHL0)
; 1:7E9E ex   af,af'
    sta zA2
; 1:7E9F inc  l
    inc zL0
; 1:7EA0 ld   a,(hl)
    lda (zHL0)
; 1:7EA1 exx
; 1:7EA2 sub  d
    sec
    sbc zD1
; 1:7EA3 add  a,014h
    clc
    adc #$14
; 1:7EA5 ret  nc
    bcs r397
    smb0 zXP
    rts
r397:
; 1:7EA6 ex   af,af'
    ldx zA2
    sta zA2
    txa
; 1:7EA7 sub  e
    sec
    sbc zE1
; 1:7EA8 add  a,014h
    clc
    adc #$14
; 1:7EAA ret  nc
    bcs r398
    smb0 zXP
    rts
r398:
; 1:7EAB exx
; 1:7EAC push af
    pha
    php
; 1:7EAD push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 1:7EAE push de
    ldx zD0
    phx
    ldx zE0
    phx
; 1:7EAF push bc
    ldx zB0
    phx
    ldx zC0
    phx
; 1:7EB0 call item_pickup
    jsr z_item_pickup
; 1:7EB3 ld   hl,00001h
    ldx #<($0001)
    stx zL0
    stz zH0
; 1:7EB6 call add_score
    jsr z_add_score
; 1:7EB9 pop  bc
    plx
    plx
; 1:7EBA pop  de
    plx
    stx zE0
    plx
    stx zD0
; 1:7EBB pop  hl
    plx
    plx
; 1:7EBC pop  af
    ply
    pla
; 1:7EBD ret
    rmb0 zXP
    rts
z_item_check_pickup_x:
; 1:7E9B inc  l
    inc zL1
; 1:7E9C inc  l
    inc zL1
; 1:7E9D ld   a,(hl)
    lda (zHL1)
; 1:7E9E ex   af,af'
    sta zA2
; 1:7E9F inc  l
    inc zL1
; 1:7EA0 ld   a,(hl)
    lda (zHL1)
; 1:7EA1 exx
; 1:7EA2 sub  d
    sec
    sbc zD0
; 1:7EA3 add  a,014h
    clc
    adc #$14
; 1:7EA5 ret  nc
    bcs r399
    rmb0 zXP
    rts
r399:
; 1:7EA6 ex   af,af'
    ldx zA2
    sta zA2
    txa
; 1:7EA7 sub  e
    sec
    sbc zE0
; 1:7EA8 add  a,014h
    clc
    adc #$14
; 1:7EAA ret  nc
    bcs r400
    rmb0 zXP
    rts
r400:
; 1:7EAB exx
; 1:7EAC push af
    pha
    php
; 1:7EAD push hl
    ldx zH1
    phx
    ldx zL1
    phx
; 1:7EAE push de
    ldx zD1
    phx
    ldx zE1
    phx
; 1:7EAF push bc
    ldx zB1
    phx
    ldx zC1
    phx
; 1:7EB0 call item_pickup
    jsr z_item_pickup_x
; 1:7EB3 ld   hl,00001h
    ldx #<($0001)
    stx zL1
    stz zH1
; 1:7EB6 call add_score
    jsr z_add_score_x
; 1:7EB9 pop  bc
    plx
    plx
; 1:7EBA pop  de
    plx
    stx zE1
    plx
    stx zD1
; 1:7EBB pop  hl
    plx
    plx
; 1:7EBC pop  af
    ply
    pla
; 1:7EBD ret
    smb0 zXP
    rts
z_item_pickup:
; 1:7EBE dec  l
    dec zL0
; 1:7EBF dec  l
    dec zL0
; 1:7EC0 ld   a,(hl)
    lda (zHL0)
; 1:7EC1 ld   c,a
    sta zC0
; 1:7EC2 dec  l
    dec zL0
; 1:7EC3 ld   (hl),004h
    sax
    lda #$04
    sta (zHL0)
    sax
; 1:7EC5 cp   00fh
    cmp #$0F
; 1:7EC7 jr   nc,L_7EF1
    bcs z_L_7EF1
; 1:7EC9 push af
    pha
    php
; 1:7ECA ld   hl,00005h
    ldx #<($0005)
    stx zL0
    stz zH0
; 1:7ECD call add_score
    jsr z_add_score
; 1:7ED0 pop  af
    ply
    pla
; 1:7ED1 dec  a
    dec a
; 1:7ED2 call jump_inline_table
    asl a
    tax
    jmp (t_1_7ED2,x)
z_L_7EF1:
; 1:7EF1 cp   02ah
    cmp #$2A
; 1:7EF3 jp   nc,L_7BF9
    bcs z_L_7BF9
; 1:7EF6 call item_count_inc
    jsr z_item_count_inc
; 1:7EF9 ld   a,028h
    lda #$28
; 1:7EFB call sound_request_filtered
    jsr sound_request_filtered
; 1:7EFE ld   hl,0000ah
    ldx #<($000A)
    stx zL0
    stz zH0
; 1:7F01 jp   add_score
    jmp z_add_score
z_L_7BF9:
; 1:7BF9 ld   a,003h
    lda #$03
; 1:7BFB ret
    rts
z_item_pickup_x:
; 1:7EBE dec  l
    dec zL1
; 1:7EBF dec  l
    dec zL1
; 1:7EC0 ld   a,(hl)
    lda (zHL1)
; 1:7EC1 ld   c,a
    sta zC1
; 1:7EC2 dec  l
    dec zL1
; 1:7EC3 ld   (hl),004h
    sax
    lda #$04
    sta (zHL1)
    sax
; 1:7EC5 cp   00fh
    cmp #$0F
; 1:7EC7 jr   nc,L_7EF1
    bcs z_L_7EF1_x
; 1:7EC9 push af
    pha
    php
; 1:7ECA ld   hl,00005h
    ldx #<($0005)
    stx zL1
    stz zH1
; 1:7ECD call add_score
    jsr z_add_score_x
; 1:7ED0 pop  af
    ply
    pla
; 1:7ED1 dec  a
    dec a
; 1:7ED2 call jump_inline_table
    asl a
    tax
    jmp (t_1_7ED2_x,x)
z_L_7EF1_x:
; 1:7EF1 cp   02ah
    cmp #$2A
; 1:7EF3 jp   nc,L_7BF9
    bcs z_L_7BF9_x
; 1:7EF6 call item_count_inc
    jsr z_item_count_inc_x
; 1:7EF9 ld   a,028h
    lda #$28
; 1:7EFB call sound_request_filtered
    jsr sound_request_filtered
; 1:7EFE ld   hl,0000ah
    ldx #<($000A)
    stx zL1
    stz zH1
; 1:7F01 jp   add_score
    jmp z_add_score_x
z_L_7BF9_x:
; 1:7BF9 ld   a,003h
    lda #$03
; 1:7BFB ret
    rts
z_item_count_inc:
; 1:7F5B call item_check_limit
    jsr z_item_check_limit
; 1:7F5E ret  nc
    bcs r401
    clc
    rts
r401:
; 1:7F5F inc  (hl)
    sax
    lda (zHL0)
    inc a
    sta (zHL0)
    sax
; 1:7F60 scf
; 1:7F61 ret
    sec
    rts
z_item_count_inc_x:
; 1:7F5B call item_check_limit
    jsr z_item_check_limit_x
; 1:7F5E ret  nc
    bcs r402
    clc
    rts
r402:
; 1:7F5F inc  (hl)
    sax
    lda (zHL1)
    inc a
    sta (zHL1)
    sax
; 1:7F60 scf
; 1:7F61 ret
    sec
    rts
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
    ldx zE0
    stx zL0
    ldx zD0
    stx zH0
; 1:7F77 ret
    bcs n403a
    sec
    bra n403b
n403a: clc
n403b:
    rts
z_item_check_limit_x:
; 1:7F62 ld   a,c
    lda zC1
; 1:7F63 dec  a
    dec a
; 1:7F64 add  a,a
    asl a
; 1:7F65 add  a,a
    asl a
; 1:7F66 ld   l,a
    sta zL1
; 1:7F67 ld   h,000h
    stz zH1
; 1:7F69 ld   de,g_item_speed_lv
    ldx #<($2650)
    stx zE1
    ldx #>($2650)
    stx zD1
; 1:7F6C add  hl,de
    clc
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
; 1:7F6D ld   a,(hl)
    lda (zHL1)
; 1:7F6E ex   de,hl
    ldx zL1
    stx zE1
    ldx zH1
    stx zD1
; 1:7F6F ld   b,000h
    stz zB1
; 1:7F71 ld   hl,tbl_item_limit
    ldx #<(d_tbl_item_limit)
    stx zL1
    ldx #>(d_tbl_item_limit)
    stx zH1
; 1:7F74 add  hl,bc
    clc
    sax
    lda zL1
    adc zC1
    sta zL1
    lda zH1
    adc zB1
    sta zH1
    sax
; 1:7F75 cp   (hl)
    cmp (zHL1)
; 1:7F76 ex   de,hl
    ldx zE1
    stx zL1
    ldx zD1
    stx zH1
; 1:7F77 ret
    bcs n404a
    sec
    bra n404b
n404a: clc
n404b:
    rts
z_noop_hook_item_counter:
; 1:7F78 ret
    rts
z_noop_hook_item_counter_x:
; 1:7F78 ret
    rts
z_bit_mask_from_index:
; 1:7FCA ld   a,080h
    lda #$80
z_L_7FCC:
; 1:7FCC rlca
    cmp #$80
    rol a
; 1:7FCD djnz L_7FCC
    dec zB0
    bne z_L_7FCC
; 1:7FCF ret
    rts
z_bit_mask_from_index_x:
; 1:7FCA ld   a,080h
    lda #$80
z_L_7FCC_x:
; 1:7FCC rlca
    cmp #$80
    rol a
; 1:7FCD djnz L_7FCC
    dec zB1
    bne z_L_7FCC_x
; 1:7FCF ret
    rts
z_collide_enemy_shots:
; 1:7FD0 ld   a,(g_player_height)
    lda $260D
; 1:7FD3 cp   003h
    cmp #$03
; 1:7FD5 ret  nc
    bcc r405
    rmb0 zXP
    rts
r405:
; 1:7FD6 ld   a,(g_invincible_timer)
    lda $2658
; 1:7FD9 or   a
; 1:7FDA ret  nz
    beq r406
    rmb0 zXP
    rts
r406:
; 1:7FDB ld   a,(g_player_y)
    lda $260B
; 1:7FDE sub  010h
    sec
    sbc #$10
; 1:7FE0 ld   e,a
    sta zE0
; 1:7FE1 ld   a,(g_player_x)
    lda $2609
; 1:7FE4 sub  006h
    sec
    sbc #$06
; 1:7FE6 ld   d,a
    sta zD0
; 1:7FE7 exx
; 1:7FE8 ld   ix,g_enemy_shots
    ldx #<($3900)
    stx zIX
    ldx #>($3900)
    stx zIX+1
; 1:7FEC ld   b,008h
    ldx #$08
    stx zB1
z_L_7FEE_x:
; 1:7FEE ld   a,(ix+000h)
    lda (zIX)
; 1:7FF1 or   a
; 1:7FF2 jr   z,L_7FFA
    beq z_L_7FFA_x
; 1:7FF4 push bc
    ldx zB1
    phx
    ldx zC1
    phx
; 1:7FF5 call enemy_shot_hit_player_check
    jsr z_enemy_shot_hit_player_check_x
; 1:7FF8 exx
; 1:7FF9 pop  bc
    plx
    stx zC1
    plx
    stx zB1
z_L_7FFA_x:
; 1:7FFA ld   de,00080h
    ldx #<($0080)
    stx zE1
    stz zD1
; 1:7FFD add  ix,de
    clc
    lda zIX
    adc zE1
    sta zIX
    lda zIX+1
    adc zD1
    sta zIX+1
; 1:7FFF djnz L_7FEE
    dec zB1
    bne z_L_7FEE_x
; 1:7FFF ret
    smb0 zXP
    rts
z_collide_enemy_shots_x:
; 1:7FD0 ld   a,(g_player_height)
    lda $260D
; 1:7FD3 cp   003h
    cmp #$03
; 1:7FD5 ret  nc
    bcc r407
    smb0 zXP
    rts
r407:
; 1:7FD6 ld   a,(g_invincible_timer)
    lda $2658
; 1:7FD9 or   a
; 1:7FDA ret  nz
    beq r408
    smb0 zXP
    rts
r408:
; 1:7FDB ld   a,(g_player_y)
    lda $260B
; 1:7FDE sub  010h
    sec
    sbc #$10
; 1:7FE0 ld   e,a
    sta zE1
; 1:7FE1 ld   a,(g_player_x)
    lda $2609
; 1:7FE4 sub  006h
    sec
    sbc #$06
; 1:7FE6 ld   d,a
    sta zD1
; 1:7FE7 exx
; 1:7FE8 ld   ix,g_enemy_shots
    ldx #<($3900)
    stx zIX
    ldx #>($3900)
    stx zIX+1
; 1:7FEC ld   b,008h
    ldx #$08
    stx zB0
z_L_7FEE:
; 1:7FEE ld   a,(ix+000h)
    lda (zIX)
; 1:7FF1 or   a
; 1:7FF2 jr   z,L_7FFA
    beq z_L_7FFA
; 1:7FF4 push bc
    ldx zB0
    phx
    ldx zC0
    phx
; 1:7FF5 call enemy_shot_hit_player_check
    jsr z_enemy_shot_hit_player_check
; 1:7FF8 exx
; 1:7FF9 pop  bc
    plx
    stx zC0
    plx
    stx zB0
z_L_7FFA:
; 1:7FFA ld   de,00080h
    ldx #<($0080)
    stx zE0
    stz zD0
; 1:7FFD add  ix,de
    clc
    lda zIX
    adc zE0
    sta zIX
    lda zIX+1
    adc zD0
    sta zIX+1
; 1:7FFF djnz L_7FEE
    dec zB0
    bne z_L_7FEE
; 1:7FFF ret
    rmb0 zXP
    rts
z_enemy_shot_hit_player_check:
; 2:8002 exx
; 2:8003 ld   a,(ix+003h)
    ldy #$03
    lda (zIX),y
; 2:8006 sub  e
    sec
    sbc zE1
; 2:8007 cp   010h
    cmp #$10
; 2:8009 ret  nc
    bcc r409
    rts
r409:
; 2:800A ld   a,(ix+005h)
    ldy #$05
    lda (zIX),y
; 2:800D sub  d
    sec
    sbc zD1
; 2:800E cp   00ch
    cmp #$0C
; 2:8010 ret  nc
    bcc r410
    rts
r410:
; 2:8011 push de
    ldx zD1
    phx
    ldx zE1
    phx
; 2:8012 call obj_free
    jsr z_obj_free_x
; 2:8015 pop  de
    plx
    stx zE1
    plx
    stx zD1
; 2:8016 ld   hl,g_player_hp
    ldx #<($2634)
    stx zL1
    ldx #>($2634)
    stx zH1
; 2:8019 dec  (hl)
    lda (zHL1)
    dec a
    sta (zHL1)
; 2:801A ret
    rts
z_enemy_shot_hit_player_check_x:
; 2:8002 exx
; 2:8003 ld   a,(ix+003h)
    ldy #$03
    lda (zIX),y
; 2:8006 sub  e
    sec
    sbc zE0
; 2:8007 cp   010h
    cmp #$10
; 2:8009 ret  nc
    bcc r411
    rts
r411:
; 2:800A ld   a,(ix+005h)
    ldy #$05
    lda (zIX),y
; 2:800D sub  d
    sec
    sbc zD0
; 2:800E cp   00ch
    cmp #$0C
; 2:8010 ret  nc
    bcc r412
    rts
r412:
; 2:8011 push de
    ldx zD0
    phx
    ldx zE0
    phx
; 2:8012 call obj_free
    jsr z_obj_free
; 2:8015 pop  de
    plx
    stx zE0
    plx
    stx zD0
; 2:8016 ld   hl,g_player_hp
    ldx #<($2634)
    stx zL0
    ldx #>($2634)
    stx zH0
; 2:8019 dec  (hl)
    lda (zHL0)
    dec a
    sta (zHL0)
; 2:801A ret
    rts
z_obj_b_get_pos_de:
; 2:8126 ld   d,(ix+005h)
    ldy #$05
    lda (zIX),y
    sta zD0
; 2:8129 ld   e,(ix+003h)
    ldy #$03
    lda (zIX),y
    sta zE0
; 2:812C ret
    rts
z_mask_sprite_lines_in_rect:
; 2:8146 inc  l
    inc zL0
; 2:8147 ld   a,(hl)
    lda (zHL0)
; 2:8148 dec  l
    dec zL0
; 2:8149 sub  d
    sec
    sbc zD0
; 2:814A cp   b
    cmp zB0
; 2:814B ret  nc
    bcc r413
    rts
r413:
; 2:814C ld   a,(hl)
    lda (zHL0)
; 2:814D add  a,020h
    clc
    adc #$20
; 2:814F sub  e
    sec
    sbc zE0
; 2:8150 ret  c
    bcs r414
    rts
r414:
; 2:8151 cp   010h
    cmp #$10
; 2:8153 jr   z,L_8157
    beq z_L_8157
; 2:8155 jr   c,L_8163
    bcc z_L_8163
z_L_8157:
; 2:8157 sub  c
    sec
    sbc zC0
; 2:8158 ret  nc
    bcc r415
    rts
r415:
; 2:8159 neg
    eor #$FF
    inc a
; 2:815B cp   010h
    cmp #$10
; 2:815D jr   z,L_8161
    beq z_L_8161
; 2:815F jr   c,L_817A
    bcc z_L_8171
z_L_8161:
; 2:8161 ld   a,010h
    lda #$10
z_L_8163:
; 2:8163 or   a
    ora #$00
; 2:8164 ret  z
    bne r416
    rts
r416:
; 2:8165 push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 2:8165 push bc
    ldx zB0
    phx
    ldx zC0
    phx
; 2:8165 ld b,a
    sta zB0
; 2:8165 ld a,l
    lda zL0
; 2:8165 rrca
    lsr a
; 2:8165 rrca
    lsr a
; 2:8165 and 03fh
    and #$3F
; 2:8165 add a,0a0h
    clc
    adc #$A0
; 2:8165 ld l,a
    sta zL0
; 2:8165 ld h,hi(0E600h)
    ldx #>$3E00
    stx zH0
; 2:8165 ld (hl),b
    lda zB0
    sta (zHL0)
; 2:8165 pop bc
    plx
    stx zC0
    plx
    stx zB0
; 2:8165 pop hl
    plx
    stx zL0
    plx
    stx zH0
; 2:8165 ret
    rts
z_L_8171:
; 2:817A push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 2:817A push bc
    ldx zB0
    phx
    ldx zC0
    phx
; 2:817A or 080h
    ora #$80
; 2:817A ld b,a
    sta zB0
; 2:817A ld a,l
    lda zL0
; 2:817A rrca
    lsr a
; 2:817A rrca
    lsr a
; 2:817A and 03fh
    and #$3F
; 2:817A add a,0a0h
    clc
    adc #$A0
; 2:817A ld l,a
    sta zL0
; 2:817A ld h,hi(0E600h)
    ldx #>$3E00
    stx zH0
; 2:817A ld (hl),b
    lda zB0
    sta (zHL0)
; 2:817A pop bc
    plx
    stx zC0
    plx
    stx zB0
; 2:817A pop hl
    plx
    stx zL0
    plx
    stx zH0
; 2:817A ret
    rts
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
z_player_update:
; 2:8600 ld   a,(g_cheat_invincible)
    lda $25E2
; 2:8603 ld   c,a
    sta zC0
; 2:8604 ld   a,(g_cheat_C4D1)
    lda $25D1
; 2:8607 or   c
    ora zC0
; 2:8608 jr   z,L_860F
    beq z_L_860F
; 2:860A ld   a,07fh
    lda #$7F
; 2:860C ld   (g_player_hp),a
    sta $2634
z_L_860F:
; 2:860F call player_scroll_adjust_prev_y
    jsr z_player_scroll_adjust_prev_y
; 2:8612 call player_state_dispatch
    jsr z_player_state_dispatch
; 2:8615 call player_timers_and_death_check
    jsr z_player_timers_and_death_check
; 2:8618 call player_save_prev_pos
    jsr z_player_save_prev_pos
; 2:861B ld   a,(g_player_state)
    lda $2600
; 2:861E cp   003h
    cmp #$03
; 2:8620 call nz,player_update_screen_pos
    beq r417
    jsr z_player_update_screen_pos
r417:
; 2:8623 call player_build_sprites
    jsr z_player_build_sprites
; 2:8626 ld   a,(g_new_row_flag)
    lda $2489
; 2:8629 or   a
; 2:862A ret  z
    bne r418
    rts
r418:
; 2:862B ld   a,(g_player_x)
    lda $2609
; 2:862E ld   d,a
    sta zD0
; 2:862F ld   a,(g_player_y)
    lda $260B
; 2:8632 ld   e,a
    sta zE0
; 2:8633 call terrain_attr_at
    jsr z_terrain_attr_at
; 2:8636 dec  e
    dec zE0
; 2:8637 inc  e
    inc zE0
; 2:8638 ret  z
    bne r419
    rts
r419:
; 2:8639 cp   000h
    cmp #$00
; 2:863B jr   z,L_8644
    beq z_L_8644
; 2:863D cp   028h
    cmp #$28
; 2:863F jr   z,L_8644
    beq z_L_8644
; 2:8641 cp   020h
    cmp #$20
; 2:8643 ret  nz
    beq r420
    rts
r420:
z_L_8644:
; 2:8644 ld   a,(g_player_x)
    lda $2609
; 2:8647 sub  00dh
    sec
    sbc #$0D
; 2:8649 cp   0e6h
    cmp #$E6
; 2:864B ret  nc
    bcc r421
    rts
r421:
; 2:864C ld   a,(g_vscroll_px)
    lda $2485
; 2:864F and  007h
    and #$07
; 2:8651 ld   c,a
    sta zC0
; 2:8652 ld   a,(g_player_x)
    lda $2609
; 2:8655 ld   (g_safe_x),a
    sta $259F
; 2:8658 ld   a,(g_player_y)
    lda $260B
; 2:865B add  a,c
    clc
    adc zC0
; 2:865C ld   (g_safe_y),a
    sta $25A0
; 2:865F ld   hl,(g_scroll_pos)
    ldx $2402
    stx zL0
    ldx $2402+1
    stx zH0
; 2:8662 ld   (g_safe_pos),hl
    ldx zL0
    stx $25A1
    ldx zH0
    stx $25A1+1
; 2:8665 ld   a,(g_scroll_fine)
    lda $2484
; 2:8668 ld   (g_safe_fine),a
    sta $25A3
; 2:866B ld   a,(g_area)
    lda $2580
; 2:866E ld   (g_safe_area),a
    sta $25A4
; 2:8671 ret
    rts
z_player_state_dispatch:
; 2:8672 ld   a,(g_player_x)
    lda $2609
; 2:8675 ld   d,a
    sta zD0
; 2:8676 ld   a,(g_player_y)
    lda $260B
; 2:8679 ld   e,a
    sta zE0
; 2:867A call terrain_attr_at
    jsr z_terrain_attr_at
; 2:867D ld   (g_player_terrain),a
    sta $262E
; 2:8680 ld   a,(g_player_state)
    lda $2600
; 2:8683 cp   001h
    cmp #$01
; 2:8685 call nz,player_clear_jump_height
    beq r422
    jsr z_player_clear_jump_height
r422:
; 2:8688 ld   a,(g_player_state)
    lda $2600
; 2:868B call jump_inline_table
    asl a
    tax
    jmp (t_2_868B,x)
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
    bcc r423
    rts
r423:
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
    bcc r424
    rts
r424:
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
z_player_timers_and_death_check:
; 2:8967 ld   a,(g_boss_dead)
    lda $3D02
; 2:896A or   a
; 2:896B ret  nz
    beq r425
    rts
r425:
; 2:896C ld   a,(g_player_state)
    lda $2600
; 2:896F cp   002h
    cmp #$02
; 2:8971 ret  z
    bne r426
    rts
r426:
; 2:8972 ld   hl,g_invincible_timer
    ldx #<($2658)
    stx zL0
    ldx #>($2658)
    stx zH0
; 2:8975 ld   a,(hl)
    lda (zHL0)
; 2:8976 or   a
; 2:8977 jr   nz,L_898B
    bne z_L_898B
; 2:8979 ld   hl,g_ram_timer
    ldx #<($2660)
    stx zL0
    ldx #>($2660)
    stx zH0
; 2:897C ld   a,(hl)
    lda (zHL0)
; 2:897D or   a
; 2:897E jr   nz,L_89A4
    bne z_L_89A4
; 2:8980 ld   a,(g_player_hp)
    lda $2634
; 2:8983 or   a
; 2:8984 ret  p
    bmi r427
    rts
r427:
; 2:8985 ld   hl,00002h
    ldx #<($0002)
    stx zL0
    stz zH0
; 2:8988 jp   player_set_state
    jmp z_player_set_state
z_L_898B:
; 2:898B ld   a,(g_play_frame_counter)
    lda $25B0
; 2:898E and  002h
    and #$02
; 2:8990 ld   (g_player_blink_inv),a
    sta $262C
; 2:8993 ld   a,(g_play_frame_counter)
    lda $25B0
; 2:8996 and  01fh
    and #$1F
; 2:8998 ret  nz
    beq r428
    rts
r428:
; 2:8999 dec  (hl)
    lda (zHL0)
    dec a
    sta (zHL0)
; 2:899A ld   a,(hl)
    lda (zHL0)
; 2:899B cp   005h
    cmp #$05
; 2:899D jr   c,L_89C1
    bcc z_L_89C1
; 2:899F ld   a,015h
    lda #$15
; 2:89A1 jp   sound_request_filtered
    jmp sound_request_filtered
z_L_89A4:
; 2:89A4 ld   a,(g_play_frame_counter)
    lda $25B0
; 2:89A7 and  002h
    and #$02
; 2:89A9 ld   (g_player_blink_ram),a
    sta $2649
; 2:89AC ld   a,(g_play_frame_counter)
    lda $25B0
; 2:89AF and  01fh
    and #$1F
; 2:89B1 ret  nz
    beq r429
    rts
r429:
; 2:89B2 dec  (hl)
    lda (zHL0)
    dec a
    sta (zHL0)
; 2:89B3 xor  a
    cla
; 2:89B4 ld   (g_player_hp),a
    sta $2634
; 2:89B7 ld   a,(hl)
    lda (zHL0)
; 2:89B8 cp   005h
    cmp #$05
; 2:89BA jr   c,L_89C1
    bcc z_L_89C1
; 2:89BC ld   a,014h
    lda #$14
; 2:89BE jp   sound_request_filtered
    jmp sound_request_filtered
z_L_89C1:
; 2:89C1 or   a
    ora #$00
; 2:89C2 ret  z
    bne r430
    rts
r430:
; 2:89C3 ld   a,025h
    lda #$25
; 2:89C5 jp   sound_request_filtered
    jmp sound_request_filtered
z_player_save_return_record:
; 2:89C8 ld   hl,(g_scroll_pos)
    ldx $2402
    stx zL0
    ldx $2402+1
    stx zH0
; 2:89CB ld   (g_return_pos),hl
    ldx zL0
    stx $259A
    ldx zH0
    stx $259A+1
; 2:89CE ld   a,(g_area)
    lda $2580
; 2:89D1 ld   (g_return_area),a
    sta $2599
; 2:89D4 ld   a,(g_player_x)
    lda $2609
; 2:89D7 ld   (g_return_x),a
    sta $259D
; 2:89DA ld   a,(g_player_y)
    lda $260B
; 2:89DD ld   (g_return_y),a
    sta $259C
; 2:89E0 xor  a
    cla
; 2:89E1 ld   (g_return_height),a
    sta $259E
; 2:89E4 ld   a,080h
    lda #$80
; 2:89E6 ld   (g_return_rec),a
    sta $2598
; 2:89E9 ret
    rts
z_player_add_scroll_to_y:
; 2:89EA ld   a,(g_scroll_delta)
    lda $2488
; 2:89ED or   a
; 2:89EE ret  z
    bne r431
    rts
r431:
; 2:89EF ld   a,(g_player_y)
    lda $260B
; 2:89F2 inc  a
    inc a
; 2:89F3 ld   (g_player_y),a
    sta $260B
; 2:89F6 ret
    rts
z_cond_player_drawn_in:
; 2:89F7 ld   a,(0e810h)
    lda $3F10
; 2:89FA cp   040h
    cmp #$40
; 2:89FC ret
    rts
z_player_jump_cancel_on_attr_bit1:
; 2:89FD ld   a,(g_player_terrain)
    lda $262E
; 2:8A00 and  002h
    and #$02
; 2:8A02 ret  z
    bne r432
    rts
r432:
; 2:8A03 ld   hl,00000h
    stz zL0
    stz zH0
; 2:8A06 jp   player_set_state
    jmp z_player_set_state
z_player_save_prev_pos:
; 2:8A10 ld   hl,(g_player_x16)
    ldx $2608
    stx zL0
    ldx $2608+1
    stx zH0
; 2:8A13 ld   (g_player_prev_x16),hl
    ldx zL0
    stx $2628
    ldx zH0
    stx $2628+1
; 2:8A16 ld   hl,(g_player_y16)
    ldx $260A
    stx zL0
    ldx $260A+1
    stx zH0
; 2:8A19 ld   (g_player_prev_y16),hl
    ldx zL0
    stx $2626
    ldx zH0
    stx $2626+1
; 2:8A1C ret
    rts
z_player_scroll_adjust_prev_y:
; 2:8A1D ld   a,(g_scroll_delta)
    lda $2488
; 2:8A20 or   a
; 2:8A21 ret  z
    bne r433
    rts
r433:
; 2:8A22 ld   hl,(g_player_prev_y16)
    ldx $2626
    stx zL0
    ldx $2626+1
    stx zH0
; 2:8A25 inc  h
    inc zH0
; 2:8A26 ld   (g_player_prev_y16),hl
    ldx zL0
    stx $2626
    ldx zH0
    stx $2626+1
; 2:8A29 ret
    rts
z_player_terrain_collide:
; 2:8A2A ld   a,(g_player_in_wall)
    lda $2637
; 2:8A2D or   a
; 2:8A2E call z,player_resolve_wall_collision
    bne r434
    jsr z_player_resolve_wall_collision
r434:
; 2:8A31 ld   a,(g_player_x)
    lda $2609
; 2:8A34 ld   d,a
    sta zD0
; 2:8A35 ld   a,(g_player_y)
    lda $260B
; 2:8A38 ld   e,a
    sta zE0
; 2:8A39 call terrain_attr_at
    jsr z_terrain_attr_at
; 2:8A3C ld   (g_player_terrain),a
    sta $262E
; 2:8A3F rrca
    lsr a
; 2:8A40 ret  c
    bcc r436
    rts
r436:
; 2:8A41 xor  a
    cla
; 2:8A42 ld   (g_player_in_wall),a
    sta $2637
; 2:8A45 ret
    rts
z_player_resolve_wall_collision:
; 2:8A46 ld   a,(g_player_y)
    lda $260B
; 2:8A49 cp   0d0h
    cmp #$D0
; 2:8A4B call nc,player_clamp_y_bottom
    bcc r437
    jsr z_player_clamp_y_bottom
r437:
; 2:8A4E cp   020h
    cmp #$20
; 2:8A50 call c,player_clamp_y_top
    bcs r438
    jsr z_player_clamp_y_top
r438:
; 2:8A53 ld   a,(g_player_x)
    lda $2609
; 2:8A56 ld   d,a
    sta zD0
; 2:8A57 ld   a,(g_player_y)
    lda $260B
; 2:8A5A ld   e,a
    sta zE0
; 2:8A5B call terrain_solid_at
    jsr z_terrain_solid_at
; 2:8A5E ret  nc
    bcs r439
    rts
r439:
; 2:8A5F ld   a,(g_player_x)
    lda $2609
; 2:8A62 ld   d,a
    sta zD0
; 2:8A63 ld   a,(g_player_prev_y)
    lda $2627
; 2:8A66 ld   e,a
    sta zE0
; 2:8A67 call terrain_solid_at
    jsr z_terrain_solid_at
; 2:8A6A jr   nc,L_8ABB
    bcc z_L_8ABB
; 2:8A6C ld   a,(g_player_prev_x)
    lda $2629
; 2:8A6F ld   d,a
    sta zD0
; 2:8A70 ld   a,(g_player_y)
    lda $260B
; 2:8A73 ld   e,a
    sta zE0
; 2:8A74 call terrain_solid_at
    jsr z_terrain_solid_at
; 2:8A77 jr   nc,player_restore_prev_x
    bcc z_player_restore_prev_x
; 2:8A79 ld   a,(g_player_prev_x)
    lda $2629
; 2:8A7C ld   d,a
    sta zD0
; 2:8A7D ld   a,(g_player_prev_y)
    lda $2627
; 2:8A80 ld   e,a
    sta zE0
; 2:8A81 call player_restore_prev_pos
    jsr z_player_restore_prev_pos
; 2:8A84 call terrain_solid_at
    jsr z_terrain_solid_at
; 2:8A87 ret  nc
    bcs r440
    rts
r440:
; 2:8A88 ld   a,(g_player_state)
    lda $2600
; 2:8A8B cp   001h
    cmp #$01
; 2:8A8D jr   z,L_8A96
    beq z_L_8A96
; 2:8A8F ld   hl,00002h
    ldx #<($0002)
    stx zL0
    stz zH0
; 2:8A92 jp   player_set_state
    jmp z_player_set_state
z_L_8A96:
; 2:8A96 ld   a,001h
    lda #$01
; 2:8A98 ld   (g_player_stuck),a
    sta $264B
; 2:8A9B ld   hl,g_scroll_freeze_req
    ldx #<($24B9)
    stx zL0
    ldx #>($24B9)
    stx zH0
; 2:8A9E set  7,(hl)
    lda (zHL0)
    ora #$80
    sta (zHL0)
; 2:8AA0 ret
    rts
z_L_8ABB:
; 2:8ABB ld   a,(g_player_prev_y)
    lda $2627
; 2:8ABE ld   (g_player_y),a
    sta $260B
; 2:8AC1 ret
    rts
z_player_restore_prev_x:
; 2:8AC2 ld   a,(g_player_prev_x)
    lda $2629
; 2:8AC5 ld   (g_player_x),a
    sta $2609
; 2:8AC8 ret
    rts
z_player_clamp_y_bottom:
; 2:8AA1 ld   a,0d0h
    lda #$D0
; 2:8AA3 ld   (g_player_y),a
    sta $260B
; 2:8AA6 ld   a,(g_player_prev_y)
    lda $2627
; 2:8AA9 cp   0d0h
    cmp #$D0
; 2:8AAB ret  c
    bcs r441
    rts
r441:
; 2:8AAC ld   a,0d0h
    lda #$D0
; 2:8AAE ld   (g_player_prev_y),a
    sta $2627
; 2:8AB1 ret
    rts
z_player_clamp_y_top:
; 2:8AB2 ld   a,020h
    lda #$20
; 2:8AB4 ld   (g_player_y),a
    sta $260B
; 2:8AB7 ret
    rts
z_player_restore_prev_pos:
; 2:8AB8 call player_restore_prev_x
    jsr z_player_restore_prev_x
    bra z_L_8ABB
z_player_delay_tick:
; 2:8AD3 ld   a,(g_player_delay)
    lda $2603
; 2:8AD6 or   a
; 2:8AD7 ret  z
    bne r442
    rts
r442:
; 2:8AD8 dec  a
    dec a
; 2:8AD9 ld   (g_player_delay),a
    sta $2603
; 2:8ADC ret
    rts
z_player_read_direction:
; 2:8ADD ld   a,(g_input_held)
    lda $2307
; 2:8AE0 and  00fh
    and #$0F
; 2:8AE2 ld   hl,tbl_joy_to_dir
    ldx #<(d_tbl_joy_to_dir)
    stx zL0
    ldx #>(d_tbl_joy_to_dir)
    stx zH0
; 2:8AE5 ld   e,a
    sta zE0
; 2:8AE6 ld   d,000h
    stz zD0
; 2:8AE8 add  hl,de
    clc
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
; 2:8AE9 ld   a,(hl)
    lda (zHL0)
; 2:8AEA ld   (g_player_dir),a
    sta $2604
; 2:8AED ret
    rts
z_player_set_velocity_from_dir:
; 2:8AFE ld   a,(g_player_dir)
    lda $2604
; 2:8B01 add  a,a
    asl a
; 2:8B02 add  a,a
    asl a
; 2:8B03 ld   e,a
    sta zE0
; 2:8B04 ld   d,000h
    stz zD0
; 2:8B06 add  hl,de
    clc
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
; 2:8B07 ld   e,(hl)
    lda (zHL0)
    sta zE0
; 2:8B08 inc  hl
    inc zL0
    bne m443
    inc zH0
m443:
; 2:8B09 ld   d,(hl)
    lda (zHL0)
    sta zD0
; 2:8B0A inc  hl
    inc zL0
    bne m444
    inc zH0
m444:
; 2:8B0B ld   c,(hl)
    lda (zHL0)
    sta zC0
; 2:8B0C inc  hl
    inc zL0
    bne m445
    inc zH0
m445:
; 2:8B0D ld   b,(hl)
    lda (zHL0)
    sta zB0
; 2:8B0E ld   (g_player_vx),de
    ldx zE0
    stx $2610
    ldx zD0
    stx $2610+1
; 2:8B12 ld   (g_player_vy),bc
    ldx zC0
    stx $2612
    ldx zB0
    stx $2612+1
; 2:8B16 ret
    rts
z_player_load_jump_velocity:
; 2:8B17 ld   e,(hl)
    lda (zHL0)
    sta zE0
; 2:8B18 inc  hl
    inc zL0
    bne m446
    inc zH0
m446:
; 2:8B19 ld   d,(hl)
    lda (zHL0)
    sta zD0
; 2:8B1A inc  hl
    inc zL0
    bne m447
    inc zH0
m447:
; 2:8B1B ld   (g_player_vz),de
    ldx zE0
    stx $2614
    ldx zD0
    stx $2614+1
; 2:8B1F jp   player_set_velocity_from_dir
    bra z_player_set_velocity_from_dir
z_player_apply_jump_gravity:
; 2:8B35 ld   hl,0ffa0h
    ldx #<($FFA0)
    stx zL0
    ldx #>($FFA0)
    stx zH0
; 2:8B38 ld   de,(g_player_vz)
    ldx $2614
    stx zE0
    ldx $2614+1
    stx zD0
; 2:8B3C add  hl,de
    clc
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
; 2:8B3D ld   (g_player_vz),hl
    ldx zL0
    stx $2614
    ldx zH0
    stx $2614+1
; 2:8B40 ld   hl,(g_player_height16)
    ldx $260C
    stx zL0
    ldx $260C+1
    stx zH0
; 2:8B43 ld   de,(g_player_vz)
    ldx $2614
    stx zE0
    ldx $2614+1
    stx zD0
; 2:8B47 add  hl,de
    clc
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
; 2:8B48 ld   (g_player_height16),hl
    ldx zL0
    stx $260C
    ldx zH0
    stx $260C+1
z_player_integrate_position:
; 2:8B4B ld   hl,(g_player_x16)
    ldx $2608
    stx zL0
    ldx $2608+1
    stx zH0
; 2:8B4E ld   de,(g_player_vx)
    ldx $2610
    stx zE0
    ldx $2610+1
    stx zD0
; 2:8B52 add  hl,de
    clc
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
; 2:8B53 ld   de,(g_player_push_x)
    ldx $2630
    stx zE0
    ldx $2630+1
    stx zD0
; 2:8B57 add  hl,de
    clc
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
; 2:8B58 ld   (g_player_x16),hl
    ldx zL0
    stx $2608
    ldx zH0
    stx $2608+1
; 2:8B5B ld   hl,(g_player_y16)
    ldx $260A
    stx zL0
    ldx $260A+1
    stx zH0
; 2:8B5E ld   de,(g_player_vy)
    ldx $2612
    stx zE0
    ldx $2612+1
    stx zD0
; 2:8B62 add  hl,de
    clc
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
; 2:8B63 ld   de,(g_player_push_y)
    ldx $2632
    stx zE0
    ldx $2632+1
    stx zD0
; 2:8B67 add  hl,de
    clc
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
; 2:8B68 ld   (g_player_y16),hl
    ldx zL0
    stx $260A
    ldx zH0
    stx $260A+1
; 2:8B6B ld   hl,00000h
    stz zL0
    stz zH0
; 2:8B6E ld   (g_player_push_x),hl
    ldx zL0
    stx $2630
    ldx zH0
    stx $2630+1
; 2:8B71 ld   (g_player_push_y),hl
    ldx zL0
    stx $2632
    ldx zH0
    stx $2632+1
; 2:8B74 ret
    rts
z_player_anim_tick:
; 2:8B75 ld   a,(g_player_anim_timer)
    lda $2618
; 2:8B78 dec  a
    dec a
; 2:8B79 ld   (g_player_anim_timer),a
    sta $2618
; 2:8B7C ret  nz
    beq r448
    rts
r448:
; 2:8B7D ld   a,c
    lda zC0
; 2:8B7E ld   (g_player_anim_timer),a
    sta $2618
; 2:8B81 ld   a,(g_player_anim_index)
    lda $261A
; 2:8B84 inc  a
    inc a
; 2:8B85 cp   (hl)
    cmp (zHL0)
; 2:8B86 jr   c,L_8B8A
    bcc z_L_8B8A
; 2:8B88 ld   a,001h
    lda #$01
z_L_8B8A:
; 2:8B8A ld   (g_player_anim_index),a
    sta $261A
; 2:8B8D ld   e,a
    sta zE0
; 2:8B8E ld   d,000h
    stz zD0
; 2:8B90 add  hl,de
    clc
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
; 2:8B91 ld   a,(hl)
    lda (zHL0)
; 2:8B92 ld   (g_player_anim_frame),a
    sta $261C
; 2:8B95 xor  a
    lda #$00
; 2:8B96 ret
    rts
z_player_anim_death:
; 2:8B97 ld   hl,anim_death_ground
    ldx #<(d_anim_death_ground)
    stx zL0
    ldx #>(d_anim_death_ground)
    stx zH0
; 2:8B9A ld   a,(g_player_terrain)
    lda $262E
; 2:8B9D xor  028h
    eor #$28
; 2:8B9F and  0f0h
    and #$F0
; 2:8BA1 jr   nz,L_8BA6
    bne z_L_8BA6
; 2:8BA3 ld   hl,anim_death_water
    ldx #<(d_anim_death_water)
    stx zL0
    ldx #>(d_anim_death_water)
    stx zH0
z_L_8BA6:
; 2:8BA6 call player_anim_tick
    jsr z_player_anim_tick
; 2:8BA9 ret  nz
    beq r449
    rts
r449:
; 2:8BAA ld   hl,anim_death_time
    ldx #<(d_anim_death_time)
    stx zL0
    ldx #>(d_anim_death_time)
    stx zH0
; 2:8BAD jp   L_8BCA
    bra z_L_8BCA
z_L_8BCA:
; 2:8BCA ld   a,(g_player_anim_index)
    lda $261A
; 2:8BCD ld   e,a
    sta zE0
; 2:8BCE ld   d,000h
    stz zD0
; 2:8BD0 add  hl,de
    clc
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
; 2:8BD1 ld   a,(hl)
    lda (zHL0)
; 2:8BD2 ld   (g_player_anim_timer),a
    sta $2618
; 2:8BD5 ret
    rts
z_player_anim_drawn_in:
; 2:8BB0 ld   hl,anim_drawn_in
    ldx #<(d_anim_drawn_in)
    stx zL0
    ldx #>(d_anim_drawn_in)
    stx zH0
; 2:8BB3 call player_anim_tick
    jsr z_player_anim_tick
; 2:8BB6 ret  nz
    beq r450
    rts
r450:
; 2:8BB7 ld   hl,anim_drawn_in_time
    ldx #<(d_anim_drawn_in_time)
    stx zL0
    ldx #>(d_anim_drawn_in_time)
    stx zH0
; 2:8BBA jp   L_8BCA
    bra z_L_8BCA
z_player_anim_jump:
; 2:8BBD ld   hl,anim_jump
    ldx #<(d_anim_jump)
    stx zL0
    ldx #>(d_anim_jump)
    stx zH0
; 2:8BC0 call player_anim_tick
    jsr z_player_anim_tick
; 2:8BC3 ret  nz
    beq r451
    rts
r451:
; 2:8BC4 ld   hl,anim_jump_time
    ldx #<(d_anim_jump_time)
    stx zL0
    ldx #>(d_anim_jump_time)
    stx zH0
; 2:8BC7 jp   L_8BCA
    bra z_L_8BCA
z_player_clear_jump_height:
; 2:8BD6 ld   hl,00000h
    stz zL0
    stz zH0
; 2:8BD9 ld   (g_player_height16),hl
    ldx zL0
    stx $260C
    ldx zH0
    stx $260C+1
; 2:8BDC ld   (g_player_vz),hl
    ldx zL0
    stx $2614
    ldx zH0
    stx $2614+1
; 2:8BDF ret
    rts
z_player_update_screen_pos:
; 2:8BE0 call player_calc_draw_pos
    jsr z_player_calc_draw_pos
; 2:8BE3 ld   a,(g_player_state)
    lda $2600
; 2:8BE6 cp   001h
    cmp #$01
; 2:8BE8 call z,player_calc_shadow_pos
    bne r452
    jsr z_player_calc_shadow_pos
r452:
; 2:8BEB ret
    rts
z_player_calc_draw_pos:
; 2:8BEC ld   hl,g_player_x
    ldx #<($2609)
    stx zL0
    ldx #>($2609)
    stx zH0
; 2:8BEF ld   a,(hl)
    lda (zHL0)
; 2:8BF0 ld   (g_player_draw_x),a
    sta $2620
; 2:8BF3 inc  hl
    inc zL0
    bne m453
    inc zH0
m453:
; 2:8BF4 inc  hl
    inc zL0
    bne m454
    inc zH0
m454:
; 2:8BF5 ld   a,(hl)
    lda (zHL0)
; 2:8BF6 inc  hl
    inc zL0
    bne m455
    inc zH0
m455:
; 2:8BF7 inc  hl
    inc zL0
    bne m456
    inc zH0
m456:
; 2:8BF8 sub  (hl)
    sec
    sbc (zHL0)
; 2:8BF9 ld   (g_player_draw_y),a
    sta $2621
; 2:8BFC rra
    bcs n457a
    sec
    bra n457b
n457a: clc
n457b:
    ror a
; 2:8BFD xor  (hl)
    eor (zHL0)
; 2:8BFE ret  p
    bmi r458
    rts
r458:
; 2:8BFF ld   a,0f1h
    lda #$F1
; 2:8C01 ld   (g_player_draw_y),a
    sta $2621
; 2:8C04 ret
    rts
z_player_calc_shadow_pos:
; 2:8C05 ld   hl,g_player_x
    ldx #<($2609)
    stx zL0
    ldx #>($2609)
    stx zH0
; 2:8C08 ld   a,(hl)
    lda (zHL0)
; 2:8C09 ld   (g_player_shadow_x),a
    sta $2624
; 2:8C0C inc  hl
    inc zL0
    bne m459
    inc zH0
m459:
; 2:8C0D inc  hl
    inc zL0
    bne m460
    inc zH0
m460:
; 2:8C0E ld   a,(hl)
    lda (zHL0)
; 2:8C0F ld   hl,g_player_draw_x
; 2:8C12 ld   (g_player_shadow_y),a
    sta $2625
; 2:8C15 ret
    rts
z_player_build_sprites:
; 2:8C16 ld   hl,tbl_player_frame_ptr
    ldx #<(d_tbl_player_frame_ptr)
    stx zL0
    ldx #>(d_tbl_player_frame_ptr)
    stx zH0
; 2:8C19 call player_copy_frame_attr
    jsr z_player_copy_frame_attr
; 2:8C1C ld   a,(g_player_state)
    lda $2600
; 2:8C1F cp   002h
    cmp #$02
; 2:8C21 jr   z,L_8C2F
    beq z_L_8C2F
; 2:8C23 ld   a,(g_player_blink_inv)
    lda $262C
; 2:8C26 or   a
; 2:8C27 jr   nz,L_8C34
    bne z_L_8C34
; 2:8C29 ld   a,(g_player_blink_ram)
    lda $2649
; 2:8C2C or   a
; 2:8C2D jr   nz,L_8C39
    bne z_L_8C39
z_L_8C2F:
; 2:8C2F call player_fill_sprite_colors
    jsr z_player_fill_sprite_colors
; 2:8C32 jr   L_8C3F
    bra z_L_8C3F
z_L_8C34:
; 2:8C34 ld   hl,player_flash_colours_alt
    ldx #<(d_player_flash_colours_alt)
    stx zL0
    ldx #>(d_player_flash_colours_alt)
    stx zH0
; 2:8C37 jr   L_8C3C
    bra z_L_8C3C
z_L_8C39:
; 2:8C39 ld   hl,player_flash_colours
    ldx #<(d_player_flash_colours)
    stx zL0
    ldx #>(d_player_flash_colours)
    stx zH0
z_L_8C3C:
; 2:8C3C call player_fill_sprite_colors
    jsr z_player_fill_sprite_colors
z_L_8C3F:
; 2:8C3F call player_fill_shadow_color
    jsr z_player_fill_shadow_color
; 2:8C42 call player_offset_sprites_by_pos
    jsr z_player_offset_sprites_by_pos
; 2:8C45 ld   a,(g_player_state)
    lda $2600
; 2:8C48 cp   001h
    cmp #$01
; 2:8C4A jp   z,L_8C65
    beq z_L_8C65
; 2:8C4D jp   L_8C7B
    bra z_L_8C7B
z_L_8C65:
; 2:8C65 ld   a,(g_player_shadow_x)
    lda $2624
; 2:8C68 add  a,0f8h
    clc
    adc #$F8
; 2:8C6A ld   (g_sprite_attrs_31_x),a
    sta $3E7D
; 2:8C6D ld   a,(g_player_shadow_y)
    lda $2625
; 2:8C70 add  a,0f1h
    clc
    adc #$F1
; 2:8C72 ld   (g_sprite_attrs_31),a
    sta $3E7C
; 2:8C75 ld   a,010h
    lda #$10
; 2:8C77 ld   (g_sprite_attrs_31_pat),a
    sta $3E7E
; 2:8C7A ret
    rts
z_L_8C7B:
; 2:8C7B ld   a,0e0h
    lda #$E0
; 2:8C7D ld   (g_sprite_attrs_31_x),a
    sta $3E7D
; 2:8C80 ld   (g_sprite_attrs_31),a
    sta $3E7C
; 2:8C83 ret
    rts
z_player_copy_frame_attr:
; 2:8C50 ld   a,(g_player_anim_frame)
    lda $261C
; 2:8C53 rrca
    lsr a
; 2:8C54 rrca
    lsr a
; 2:8C55 and  03fh
    and #$3F
; 2:8C57 call read_word_table_hl
    jsr z_read_word_table_hl
; 2:8C5A push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 2:8C5B ld   bc,00010h
    ldx #<($0010)
    stx zC0
    stz zB0
; 2:8C5E ld   de,g_sprite_attrs_player
    ldx #<($3E18)
    stx zE0
    ldx #>($3E18)
    stx zD0
; 2:8C61 ldir
    jsr n_ldir0
; 2:8C63 pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 2:8C64 ret
    rts
z_player_fill_sprite_colors:
; 2:8C84 inc  hl
    inc zL0
    bne m461
    inc zH0
m461:
; 2:8C85 inc  hl
    inc zL0
    bne m462
    inc zH0
m462:
; 2:8C86 inc  hl
    inc zL0
    bne m463
    inc zH0
m463:
; 2:8C87 ld de,00004h
    ldx #<($0004)
    stx zE0
    stz zD0
; 2:8C87 ld b,004h
    ldx #$04
    stx zB0
; 2:8C87 exx
; 2:8C87 ld hl,0e686h
    ldx #<($3E86)
    stx zL1
    ldx #>($3E86)
    stx zH1
; 2:8C87 exx
z_P_8C91:
; 2:8C87 ld a,(hl)
    lda (zHL0)
; 2:8C87 exx
; 2:8C87 ld (hl),a
    sta (zHL1)
; 2:8C87 inc l
    inc zL1
; 2:8C87 exx
; 2:8C87 add hl,de
    clc
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
; 2:8C87 djnz P_8C91
    dec zB0
    bne z_P_8C91
; 2:8C9D ret
    rts
z_player_fill_shadow_color:
; 2:8C9E ld a,00fh
    lda #$0F
; 2:8C9E ld (0e69fh),a
    sta $3E9F
; 2:8CA9 ret
    rts
z_player_offset_sprites_by_pos:
; 2:8CAA ld   hl,g_sprite_attrs_player
    ldx #<($3E18)
    stx zL0
    ldx #>($3E18)
    stx zH0
; 2:8CAD ld   a,(g_player_draw_y)
    lda $2621
; 2:8CB0 ld   e,a
    sta zE0
; 2:8CB1 ld   a,(g_player_draw_x)
    lda $2620
; 2:8CB4 ld   d,a
    sta zD0
; 2:8CB5 ld   b,004h
    ldx #$04
    stx zB0
z_L_8CB7:
; 2:8CB7 ld   a,e
    lda zE0
; 2:8CB8 add  a,(hl)
    clc
    adc (zHL0)
; 2:8CB9 ld   (hl),a
    sta (zHL0)
; 2:8CBA inc  l
    inc zL0
; 2:8CBB ld   a,d
    lda zD0
; 2:8CBC add  a,(hl)
    clc
    adc (zHL0)
; 2:8CBD ld   (hl),a
    sta (zHL0)
; 2:8CBE inc  l
    inc zL0
; 2:8CBF inc  l
    inc zL0
; 2:8CC0 inc  l
    inc zL0
; 2:8CC1 djnz L_8CB7
    dec zB0
    bne z_L_8CB7
; 2:8CC3 ret
    rts
z_weapon_update:
; 2:8F46 call weapon_fire_input
    jsr z_weapon_fire_input
; 2:8F49 call player_shots_update_motion
    jsr z_player_shots_update_motion
    bbs0 zXP,z_i2_8F4C_10165_x
; 2:8F4C jp   player_shots_release_and_draw
    bra z_player_shots_release_and_draw
z_i2_8F4C_10165_x:
; 2:8F4C jp   player_shots_release_and_draw
    bra z_player_shots_release_and_draw_x
z_player_shots_release_and_draw:
; 2:9368 ld   hl,g_player_shots
    ldx #<($2800)
    stx zL0
    ldx #>($2800)
    stx zH0
; 2:936B ld   de,00020h
    ldx #<($0020)
    stx zE0
    stz zD0
; 2:936E ld   b,006h
    ldx #$06
    stx zB0
z_L_9370:
; 2:9370 ld   a,(hl)
    lda (zHL0)
; 2:9371 or   a
; 2:9372 jr   z,L_937E
    beq z_L_937E
; 2:9374 push hl
    php
    ply
    ldx zH0
    phx
    ldx zL0
    phx
    phy
    plp
; 2:9375 exx
; 2:9376 pop  hl
    php
    ply
    plx
    stx zL1
    plx
    stx zH1
    phy
    plp
; 2:9377 call m,player_shot_release
    bpl r464
    jsr z_player_shot_release_x
r464:
; 2:937A call player_shot_draw_sprite
    jsr z_player_shot_draw_sprite_x
; 2:937D exx
z_L_937E:
; 2:937E add  hl,de
    clc
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
; 2:937F djnz L_9370
    dec zB0
    bne z_L_9370
; 2:9381 ret
    rmb0 zXP
    rts
z_player_shots_release_and_draw_x:
; 2:9368 ld   hl,g_player_shots
    ldx #<($2800)
    stx zL1
    ldx #>($2800)
    stx zH1
; 2:936B ld   de,00020h
    ldx #<($0020)
    stx zE1
    stz zD1
; 2:936E ld   b,006h
    ldx #$06
    stx zB1
z_L_9370_x:
; 2:9370 ld   a,(hl)
    lda (zHL1)
; 2:9371 or   a
; 2:9372 jr   z,L_937E
    beq z_L_937E_x
; 2:9374 push hl
    php
    ply
    ldx zH1
    phx
    ldx zL1
    phx
    phy
    plp
; 2:9375 exx
; 2:9376 pop  hl
    php
    ply
    plx
    stx zL0
    plx
    stx zH0
    phy
    plp
; 2:9377 call m,player_shot_release
    bpl r465
    jsr z_player_shot_release
r465:
; 2:937A call player_shot_draw_sprite
    jsr z_player_shot_draw_sprite
; 2:937D exx
z_L_937E_x:
; 2:937E add  hl,de
    clc
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
; 2:937F djnz L_9370
    dec zB1
    bne z_L_9370_x
; 2:9381 ret
    smb0 zXP
    rts
z_weapon_fire_input:
; 2:8F4F ld   a,(g_weapon)
    lda $2640
; 2:8F52 cp   006h
    cmp #$06
; 2:8F54 jr   z,L_8FAC
    beq z_L_8FAC
; 2:8F56 ld   a,(g_cheat_autofire)
    lda $25E1
; 2:8F59 or   a
; 2:8F5A jr   z,L_8F73
    beq z_L_8F73
; 2:8F5C ld   a,004h
    lda #$04
; 2:8F5E ld   (g_shot_power),a
    sta $265C
; 2:8F61 call shot_power_apply
    jsr z_shot_power_apply
; 2:8F64 ld   a,(g_play_frame_counter)
    lda $25B0
; 2:8F67 and  007h
    and #$07
; 2:8F69 jr   nz,L_8F73
    bne z_L_8F73
; 2:8F6B ld   a,(g_input_held)
    lda $2307
; 2:8F6E and  010h
    and #$10
; 2:8F70 ret  z
    bne r466
    rts
r466:
; 2:8F71 jr   L_8F79
    bra z_L_8F79
z_L_8F73:
; 2:8F73 ld   a,(g_input_pressed)
    lda $2306
; 2:8F76 and  010h
    and #$10
; 2:8F78 ret  z
    bne r467
    rts
r467:
z_L_8F79:
; 2:8F79 ld   a,(g_weapon)
    lda $2640
; 2:8F7C cp   006h
    cmp #$06
; 2:8F7E jr   z,L_8F8D
    beq z_L_8F8D
; 2:8F80 ld   a,(g_bullet_slots_free)
    lda $28D0
; 2:8F83 neg
    eor #$FF
    inc a
; 2:8F85 add  a,006h
    clc
    adc #$06
; 2:8F87 ld   c,a
    sta zC0
; 2:8F88 ld   a,(g_shot_max)
    lda $264A
; 2:8F8B cp   c
    cmp zC0
; 2:8F8C ret  c
    bcs r468
    rts
r468:
z_L_8F8D:
; 2:8F8D call weapon_get_record
    jsr z_weapon_get_record
; 2:8F90 ex   de,hl
    ldx zE0
    stx zL0
    ldx zD0
    stx zH0
; 2:8F91 ld   a,(g_bullet_slots_free)
    lda $28D0
; 2:8F94 sub  (hl)
    sec
    sbc (zHL0)
; 2:8F95 ret  c
    bcs r469
    rts
r469:
; 2:8F96 ld   (g_bullet_slots_free),a
    sta $28D0
; 2:8F99 call weapon_spawn_bullets
    jsr z_weapon_spawn_bullets
; 2:8F9C ld   a,(g_weapon)
    lda $2640
; 2:8F9F ld   hl,tbl_weapon_sound
    ldx #<(d_tbl_weapon_sound)
    stx zL0
    ldx #>(d_tbl_weapon_sound)
    stx zH0
; 2:8FA2 ld   e,a
    sta zE0
; 2:8FA3 ld   d,000h
    stz zD0
; 2:8FA5 add  hl,de
    clc
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
; 2:8FA6 ld   a,(hl)
    lda (zHL0)
; 2:8FA7 call sound_request_filtered
    jsr sound_request_filtered
; 2:8FAA xor  a
; 2:8FAB ret
    rts
z_L_8FAC:
; 2:8FAC ld   a,(g_input_held)
    lda $2307
; 2:8FAF and  010h
    and #$10
; 2:8FB1 ret  z
    bne r470
    rts
r470:
; 2:8FB2 ld   a,(g_input_pressed)
    lda $2306
; 2:8FB5 and  010h
    and #$10
; 2:8FB7 call nz,weapon6_reset_repeat_counter
    beq r471
    jsr z_weapon6_reset_repeat_counter
r471:
; 2:8FBA ld   a,(g_weapon6_interval)
    lda $2644
; 2:8FBD or   a
; 2:8FBE jr   z,L_8FCB
    beq z_L_8FCB
; 2:8FC0 dec  a
    dec a
; 2:8FC1 ld   (g_weapon6_interval),a
    sta $2644
; 2:8FC4 ret
    rts
z_L_8FCB:
; 2:8FCB ld   a,002h
    lda #$02
; 2:8FCD ld   (g_weapon6_interval),a
    sta $2644
; 2:8FD0 ld   hl,g_weapon6_angle
    ldx #<($2648)
    stx zL0
    ldx #>($2648)
    stx zH0
; 2:8FD3 inc  (hl)
    lda (zHL0)
    inc a
    sta (zHL0)
; 2:8FD4 jr   L_8F79
    jmp z_L_8F79
z_weapon6_reset_repeat_counter:
; 2:8FC5 ld   hl,g_weapon6_angle
    ldx #<($2648)
    stx zL0
    ldx #>($2648)
    stx zH0
; 2:8FC8 ld   (hl),000h
    cla
    sta (zHL0)
; 2:8FCA ret
    rts
z_weapon_get_record:
; 2:8FDD ld   a,(g_weapon)
    lda $2640
; 2:8FE0 ld   de,tbl_weapon_ptr
    ldx #<(d_tbl_weapon_ptr)
    stx zE0
    ldx #>(d_tbl_weapon_ptr)
    stx zD0
; 2:8FE3 jp   read_word_table_de
    jmp z_read_word_table_de
z_find_free_player_shot_x:
; 2:8FE6 ld   hl,g_player_shots
    ldx #<($2800)
    stx zL1
    ldx #>($2800)
    stx zH1
; 2:8FE9 ld   de,00020h
    ldx #<($0020)
    stx zE1
    stz zD1
; 2:8FEC ld   b,006h
    ldx #$06
    stx zB1
; 2:8FEE xor  a
    cla
z_L_8FEF_x:
; 2:8FEF cp   (hl)
    cmp (zHL1)
; 2:8FF0 ret  z
    bne r472
    rts
r472:
; 2:8FF1 add  hl,de
    clc
    sax
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
    sax
; 2:8FF2 djnz L_8FEF
    dec zB1
    bne z_L_8FEF_x
; 2:8FF4 ret
    rts
z_weapon_spawn_bullets:
; 2:8FF5 ld   b,(hl)
    lda (zHL0)
    sta zB0
z_L_8FF6:
; 2:8FF6 inc  hl
    inc zL0
    bne m473
    inc zH0
m473:
; 2:8FF7 ld   a,(hl)
    lda (zHL0)
; 2:8FF8 dec  a
    dec a
; 2:8FF9 exx
; 2:8FFA ld   de,tbl_bullet_tmpl_ptr
    ldx #<(d_tbl_bullet_tmpl_ptr)
    stx zE1
    ldx #>(d_tbl_bullet_tmpl_ptr)
    stx zD1
; 2:8FFD call read_word_table_de
    jsr z_read_word_table_de_x
; 2:9000 push de
    ldx zD1
    phx
    ldx zE1
    phx
; 2:9001 call find_free_player_shot
    jsr z_find_free_player_shot_x
; 2:9004 ex   de,hl
    ldx zL1
    stx zE1
    ldx zH1
    stx zD1
; 2:9005 pop  hl
    plx
    stx zL1
    plx
    stx zH1
; 2:9006 call player_shot_init_from_template
    jsr z_player_shot_init_from_template_x
; 2:9009 exx
; 2:900A djnz L_8FF6
    dec zB0
    bne z_L_8FF6
; 2:900C ret
    rts
z_player_shot_init_from_template_x:
; 2:900D ld   a,b
    lda zB1
; 2:900E ex   af,af'
    sta zA2
; 2:900F ldi
    lda (zHL1)
    sta (zDE1)
    inc zL1
    bne m474l
    inc zH1
m474l:
    inc zE1
    bne m474e
    inc zD1
m474e:
    ldx zC1
    bne m474c
    dec zB1
m474c:
    dec zC1
; 2:9011 ld   a,(g_player_height)
    lda $260D
; 2:9014 cp   007h
    cmp #$07
; 2:9016 jr   c,L_901E
    bcc z_L_901E_x
; 2:9018 dec  e
    dec zE1
; 2:9019 ex   de,hl
    ldx zL1
    ldy zE1
    stx zE1
    sty zL1
    ldx zH1
    ldy zD1
    stx zD1
    sty zH1
; 2:901A set  6,(hl)
    lda (zHL1)
    ora #$40
    sta (zHL1)
; 2:901C ex   de,hl
    ldx zL1
    ldy zE1
    stx zE1
    sty zL1
    ldx zH1
    ldy zD1
    stx zD1
    sty zH1
; 2:901D inc  e
    inc zE1
z_L_901E_x:
; 2:901E ldi
    lda (zHL1)
    sta (zDE1)
    inc zL1
    bne m475l
    inc zH1
m475l:
    inc zE1
    bne m475e
    inc zD1
m475e:
; 2:9020 inc  e
    inc zE1
; 2:9021 ld   a,(g_player_draw_y)
    lda $2621
; 2:9024 add  a,(hl)
    clc
    adc (zHL1)
; 2:9025 ld   (de),a
    sta (zDE1)
; 2:9026 inc  hl
    inc zL1
    bne m476
    inc zH1
m476:
; 2:9027 inc  e
    inc zE1
; 2:9028 inc  e
    inc zE1
; 2:9029 ld   a,(g_player_draw_x)
    lda $2620
; 2:902C add  a,(hl)
    clc
    adc (zHL1)
; 2:902D ld   (de),a
    sta (zDE1)
; 2:902E inc  hl
    inc zL1
    bne m477
    inc zH1
m477:
; 2:902F inc  e
    inc zE1
; 2:9030 ld   bc,00005h
    ldx #<($0005)
    stx zC1
    stz zB1
; 2:9033 ldir
    jsr n_ldir1
; 2:9035 ld   a,(g_weapon)
    lda $2640
; 2:9038 cp   005h
    cmp #$05
; 2:903A ld   a,(g_shot_lifetime)
    php
    lda $2642
    plp
; 2:903D jr   nz,L_9048
    bne z_L_9048_x
; 2:903F rrca
    lsr a
; 2:9040 rrca
    lsr a
; 2:9041 and  03fh
    and #$3F
; 2:9043 ld   b,a
    sta zB1
; 2:9044 rrca
    lsr a
; 2:9045 and  07fh
    and #$7F
; 2:9047 add  a,b
    clc
    adc zB1
z_L_9048_x:
; 2:9048 ld   (de),a
    sta (zDE1)
; 2:9049 inc  e
    inc zE1
; 2:904A inc  e
    inc zE1
; 2:904B inc  e
    inc zE1
; 2:904C inc  e
    inc zE1
; 2:904D inc  e
    inc zE1
; 2:904E ex   af,af'
    ldx zA2
    sta zA2
    txa
; 2:904F dec  a
    dec a
; 2:9050 add  a,a
    asl a
; 2:9051 add  a,a
    asl a
; 2:9052 ld   (de),a
    sta (zDE1)
; 2:9053 inc  e
    inc zE1
; 2:9054 ldi
    lda (zHL1)
    sta (zDE1)
    inc zL1
    bne m478l
    inc zH1
m478l:
    inc zE1
    bne m478e
    inc zD1
m478e:
    ldx zC1
    bne m478c
    dec zB1
m478c:
    dec zC1
; 2:9056 ldi
    lda (zHL1)
    sta (zDE1)
    inc zL1
    bne m479l
    inc zH1
m479l:
    inc zE1
    bne m479e
    inc zD1
m479e:
    ldx zC1
    bne m479c
    dec zB1
m479c:
    dec zC1
; 2:9058 ldi
    lda (zHL1)
    sta (zDE1)
    dec zC1
; 2:905A nop
; 2:906A ret
    rts
z_player_shots_update_motion:
; 2:9162 ld   hl,g_player_shots
    ldx #<($2800)
    stx zL0
    ldx #>($2800)
    stx zH0
; 2:9165 ld   b,006h
    ldx #$06
    stx zB0
z_L_9167:
; 2:9167 ld   a,(hl)
    lda (zHL0)
; 2:9168 and  03fh
    and #$3F
; 2:916A jr   z,L_9179
    beq z_L_9179
; 2:916C push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 2:916D push bc
    ldx zB0
    phx
    ldx zC0
    phx
; 2:916E push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 2:916F pop  ix
    plx
    stx zIX
    plx
    stx zIX+1
; 2:9171 call player_shot_update_one
    jsr z_player_shot_update_one
    bbs0 zXP,z_i2_9174_10367_x
z_i2_9174_10367:
; 2:9174 pop  bc
    plx
    stx zC0
    plx
    stx zB0
; 2:9175 pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 2:9176 call player_shot_mark_offscreen
    jsr z_player_shot_mark_offscreen
z_L_9179:
; 2:9179 ld   de,00020h
    ldx #<($0020)
    stx zE0
    stz zD0
; 2:917C add  hl,de
    clc
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
; 2:917D djnz L_9167
    dec zB0
    bne z_L_9167
; 2:917F ret
    rmb0 zXP
    rts
z_i2_9174_10367_x:
; 2:9174 pop  bc
    plx
    stx zC1
    plx
    stx zB1
; 2:9175 pop  hl
    plx
    stx zL1
    plx
    stx zH1
; 2:9176 call player_shot_mark_offscreen
    jsr z_player_shot_mark_offscreen_x
z_L_9179_x:
; 2:9179 ld   de,00020h
    ldx #<($0020)
    stx zE1
    stz zD1
; 2:917C add  hl,de
    clc
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
; 2:917D djnz L_9167
    dec zB1
    bne z_L_9167_x
; 2:917F ret
    smb0 zXP
    rts
z_L_9167_x:
; 2:9167 ld   a,(hl)
    lda (zHL1)
; 2:9168 and  03fh
    and #$3F
; 2:916A jr   z,L_9179
    beq z_L_9179_x
; 2:916C push hl
    ldx zH1
    phx
    ldx zL1
    phx
; 2:916D push bc
    ldx zB1
    phx
    ldx zC1
    phx
; 2:916E push hl
    ldx zH1
    phx
    ldx zL1
    phx
; 2:916F pop  ix
    plx
    stx zIX
    plx
    stx zIX+1
; 2:9171 call player_shot_update_one
    jsr z_player_shot_update_one_x
    bbs0 zXP,z_i2_9174_10367_x
    bra z_i2_9174_10367
z_player_shot_mark_offscreen:
; 2:9180 ld   d,h
    ldx zH0
    stx zD0
; 2:9181 ld   e,l
    ldx zL0
    stx zE0
; 2:9182 inc  e
    inc zE0
; 2:9183 inc  e
    inc zE0
; 2:9184 inc  e
    inc zE0
; 2:9185 ld   a,(de)
    lda (zDE0)
; 2:9186 cp   0e0h
    cmp #$E0
; 2:9188 jr   nc,L_9192
    bcs z_L_9192
; 2:918A inc  e
    inc zE0
; 2:918B inc  e
    inc zE0
; 2:918C ld   a,(de)
    lda (zDE0)
; 2:918D add  a,008h
    clc
    adc #$08
; 2:918F cp   0f0h
    cmp #$F0
; 2:9191 ret  c
    bcs r481
    rts
r481:
z_L_9192:
; 2:9192 ld   a,0ffh
    lda #$FF
; 2:9194 ld   (hl),a
    sta (zHL0)
; 2:9195 ret
    rts
z_player_shot_mark_offscreen_x:
; 2:9180 ld   d,h
    ldx zH1
    stx zD1
; 2:9181 ld   e,l
    ldx zL1
    stx zE1
; 2:9182 inc  e
    inc zE1
; 2:9183 inc  e
    inc zE1
; 2:9184 inc  e
    inc zE1
; 2:9185 ld   a,(de)
    lda (zDE1)
; 2:9186 cp   0e0h
    cmp #$E0
; 2:9188 jr   nc,L_9192
    bcs z_L_9192_x
; 2:918A inc  e
    inc zE1
; 2:918B inc  e
    inc zE1
; 2:918C ld   a,(de)
    lda (zDE1)
; 2:918D add  a,008h
    clc
    adc #$08
; 2:918F cp   0f0h
    cmp #$F0
; 2:9191 ret  c
    bcs r482
    rts
r482:
z_L_9192_x:
; 2:9192 ld   a,0ffh
    lda #$FF
; 2:9194 ld   (hl),a
    sta (zHL1)
; 2:9195 ret
    rts
z_player_shot_update_one:
; 2:9196 exx
; 2:9197 dec  (ix+00bh)
    ldy #$0B
    sax
    lda (zIX),y
    dec a
    sta (zIX),y
    sax
; 2:919A jp   z,L_9333
    bne *+5
    jmp z_L_9333_x
; 2:919D cp   01eh
    cmp #$1E
; 2:919F ret  nc
    bcc r483
    smb0 zXP
    rts
r483:
; 2:91A0 dec  a
    dec a
; 2:91A1 call jump_inline_table
    asl a
    tax
    jmp (t_2_91A1_x,x)
z_player_shot_update_one_x:
; 2:9196 exx
; 2:9197 dec  (ix+00bh)
    ldy #$0B
    sax
    lda (zIX),y
    dec a
    sta (zIX),y
    sax
; 2:919A jp   z,L_9333
    bne *+5
    jmp z_L_9333
; 2:919D cp   01eh
    cmp #$1E
; 2:919F ret  nc
    bcc r484
    rmb0 zXP
    rts
r484:
; 2:91A0 dec  a
    dec a
; 2:91A1 call jump_inline_table
    asl a
    tax
    jmp (t_2_91A1,x)
z_screen_pos_align8_scrolled:
; 2:9322 ld   a,(g_vscroll_px)
    lda $2485
; 2:9325 add  a,e
    clc
    adc zE0
; 2:9326 and  0f8h
    and #$F8
; 2:9328 ld   e,a
    sta zE0
; 2:9329 ld   a,d
    lda zD0
; 2:932A and  0f8h
    and #$F8
; 2:932C ld   d,a
    sta zD0
; 2:932D ret
    rts
z_screen_pos_align8_scrolled_x:
; 2:9322 ld   a,(g_vscroll_px)
    lda $2485
; 2:9325 add  a,e
    clc
    adc zE1
; 2:9326 and  0f8h
    and #$F8
; 2:9328 ld   e,a
    sta zE1
; 2:9329 ld   a,d
    lda zD1
; 2:932A and  0f8h
    and #$F8
; 2:932C ld   d,a
    sta zD1
; 2:932D ret
    rts
z_player_shot_expire_if_negative_0a:
; 2:932E ld   a,(ix+00ah)
    ldy #$0A
    lda (zIX),y
; 2:9331 or   a
; 2:9332 ret  p
    bmi r485
    rts
r485:
    jmp z_L_9333
z_player_shot_expire_if_negative_0a_x:
; 2:932E ld   a,(ix+00ah)
    ldy #$0A
    lda (zIX),y
; 2:9331 or   a
; 2:9332 ret  p
    bmi r486
    rts
r486:
    jmp z_L_9333_x
z_player_shot_draw_sprite:
; 2:9382 set  4,l
    smb4 zL0
; 2:9384 push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 2:9385 ld   c,(hl)
    lda (zHL0)
    sta zC0
; 2:9386 ld   b,000h
    stz zB0
; 2:9388 ld   de,g_sprite_attrs
    ldx #<($3E00)
    stx zE0
    ldx #>($3E00)
    stx zD0
; 2:938B ex   de,hl
    ldx zL0
    ldy zE0
    stx zE0
    sty zL0
    ldx zH0
    ldy zD0
    stx zD0
    sty zH0
; 2:938C add  hl,bc
    clc
    lda zL0
    adc zC0
    sta zL0
    lda zH0
    adc zB0
    sta zH0
; 2:938D ex   de,hl
    ldx zL0
    ldy zE0
    stx zE0
    sty zL0
    ldx zH0
    ldy zD0
    stx zD0
    sty zH0
; 2:938E inc  l
    inc zL0
; 2:938F ld   a,(hl)
    lda (zHL0)
; 2:9390 res  4,l
    rmb4 zL0
; 2:9392 inc  l
    inc zL0
; 2:9393 inc  l
    inc zL0
; 2:9394 ex   af,af'
    sta zA2
; 2:9395 ld   a,(hl)
    lda (zHL0)
; 2:9396 add  a,0f8h
    clc
    adc #$F8
; 2:9398 ld   c,a
    sta zC0
; 2:9399 inc  l
    inc zL0
; 2:939A inc  l
    inc zL0
; 2:939B ld   a,(hl)
    lda (zHL0)
; 2:939C add  a,0f8h
    clc
    adc #$F8
; 2:939E ld   b,a
    sta zB0
; 2:939F ex   af,af'
    ldx zA2
    sta zA2
    txa
; 2:93A0 ex   de,hl
    ldx zE0
    stx zL0
    ldx zD0
    stx zH0
; 2:93A1 ld   (hl),c
    sax
    lda zC0
    sta (zHL0)
    sax
; 2:93A2 inc  l
    inc zL0
; 2:93A3 ld   (hl),b
    sax
    lda zB0
    sta (zHL0)
    sax
; 2:93A4 inc  l
    inc zL0
; 2:93A5 ld   (hl),a
    sta (zHL0)
; 2:93A6 pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 2:93A7 ld   b,(hl)
    lda (zHL0)
    sta zB0
; 2:93A8 inc  l
    inc zL0
; 2:93A9 inc  l
    inc zL0
; 2:93AA ld   a,(g_play_frame_counter)
    lda $25B0
; 2:93AD rrca
    lsr a
; 2:93AE jr   c,L_93B1
    bcs z_L_93B1
; 2:93B0 inc  l
    inc zL0
z_L_93B1:
; 2:93B1 ld   c,(hl)
    lda (zHL0)
    sta zC0
; 2:93B2 ld a,b
    lda zB0
; 2:93B2 rrca
    lsr a
; 2:93B2 rrca
    lsr a
; 2:93B2 and 03fh
    and #$3F
; 2:93B2 or 080h
    ora #$80
; 2:93B2 ld l,a
    sta zL0
; 2:93B2 ld h,hi(0E600h)
    ldx #>$3E00
    stx zH0
; 2:93B2 ld (hl),c
    lda zC0
    sta (zHL0)
; 2:93C2 ret
    rts
z_player_shot_draw_sprite_x:
; 2:9382 set  4,l
    smb4 zL1
; 2:9384 push hl
    ldx zH1
    phx
    ldx zL1
    phx
; 2:9385 ld   c,(hl)
    lda (zHL1)
    sta zC1
; 2:9386 ld   b,000h
    stz zB1
; 2:9388 ld   de,g_sprite_attrs
    ldx #<($3E00)
    stx zE1
    ldx #>($3E00)
    stx zD1
; 2:938B ex   de,hl
    ldx zL1
    ldy zE1
    stx zE1
    sty zL1
    ldx zH1
    ldy zD1
    stx zD1
    sty zH1
; 2:938C add  hl,bc
    clc
    lda zL1
    adc zC1
    sta zL1
    lda zH1
    adc zB1
    sta zH1
; 2:938D ex   de,hl
    ldx zL1
    ldy zE1
    stx zE1
    sty zL1
    ldx zH1
    ldy zD1
    stx zD1
    sty zH1
; 2:938E inc  l
    inc zL1
; 2:938F ld   a,(hl)
    lda (zHL1)
; 2:9390 res  4,l
    rmb4 zL1
; 2:9392 inc  l
    inc zL1
; 2:9393 inc  l
    inc zL1
; 2:9394 ex   af,af'
    sta zA2
; 2:9395 ld   a,(hl)
    lda (zHL1)
; 2:9396 add  a,0f8h
    clc
    adc #$F8
; 2:9398 ld   c,a
    sta zC1
; 2:9399 inc  l
    inc zL1
; 2:939A inc  l
    inc zL1
; 2:939B ld   a,(hl)
    lda (zHL1)
; 2:939C add  a,0f8h
    clc
    adc #$F8
; 2:939E ld   b,a
    sta zB1
; 2:939F ex   af,af'
    ldx zA2
    sta zA2
    txa
; 2:93A0 ex   de,hl
    ldx zE1
    stx zL1
    ldx zD1
    stx zH1
; 2:93A1 ld   (hl),c
    sax
    lda zC1
    sta (zHL1)
    sax
; 2:93A2 inc  l
    inc zL1
; 2:93A3 ld   (hl),b
    sax
    lda zB1
    sta (zHL1)
    sax
; 2:93A4 inc  l
    inc zL1
; 2:93A5 ld   (hl),a
    sta (zHL1)
; 2:93A6 pop  hl
    plx
    stx zL1
    plx
    stx zH1
; 2:93A7 ld   b,(hl)
    lda (zHL1)
    sta zB1
; 2:93A8 inc  l
    inc zL1
; 2:93A9 inc  l
    inc zL1
; 2:93AA ld   a,(g_play_frame_counter)
    lda $25B0
; 2:93AD rrca
    lsr a
; 2:93AE jr   c,L_93B1
    bcs z_L_93B1_x
; 2:93B0 inc  l
    inc zL1
z_L_93B1_x:
; 2:93B1 ld   c,(hl)
    lda (zHL1)
    sta zC1
; 2:93B2 ld a,b
    lda zB1
; 2:93B2 rrca
    lsr a
; 2:93B2 rrca
    lsr a
; 2:93B2 and 03fh
    and #$3F
; 2:93B2 or 080h
    ora #$80
; 2:93B2 ld l,a
    sta zL1
; 2:93B2 ld h,hi(0E600h)
    ldx #>$3E00
    stx zH1
; 2:93B2 ld (hl),c
    lda zC1
    sta (zHL1)
; 2:93C2 ret
    rts
z_player_shot_release:
; 2:93C3 ld   a,(g_bullet_slots_free)
    lda $28D0
; 2:93C6 inc  a
    inc a
; 2:93C7 ld   (g_bullet_slots_free),a
    sta $28D0
; 2:93CA xor  a
    cla
; 2:93CB ld   (hl),a
    sta (zHL0)
; 2:93CC inc  l
    inc zL0
; 2:93CD inc  l
    inc zL0
; 2:93CE inc  l
    inc zL0
; 2:93CF ld   a,0e5h
    lda #$E5
; 2:93D1 ld   (hl),a
    sta (zHL0)
; 2:93D2 dec  l
    dec zL0
; 2:93D3 dec  l
    dec zL0
; 2:93D4 dec  l
    dec zL0
; 2:93D5 ret
    rts
z_player_shot_release_x:
; 2:93C3 ld   a,(g_bullet_slots_free)
    lda $28D0
; 2:93C6 inc  a
    inc a
; 2:93C7 ld   (g_bullet_slots_free),a
    sta $28D0
; 2:93CA xor  a
    cla
; 2:93CB ld   (hl),a
    sta (zHL1)
; 2:93CC inc  l
    inc zL1
; 2:93CD inc  l
    inc zL1
; 2:93CE inc  l
    inc zL1
; 2:93CF ld   a,0e5h
    lda #$E5
; 2:93D1 ld   (hl),a
    sta (zHL1)
; 2:93D2 dec  l
    dec zL1
; 2:93D3 dec  l
    dec zL1
; 2:93D4 dec  l
    dec zL1
; 2:93D5 ret
    rts
z_obj_b_face_player_within_80:
; 2:9624 call obj_b_get_pos_de
    jsr z_obj_b_get_pos_de
; 2:9627 call player_manhattan_distance
    jsr z_player_manhattan_distance
; 2:962A cp   080h
    cmp #$80
; 2:962C ret
    bcs n489a
    sec
    bra n489b
n489a: clc
n489b:
    rts
z_obj_b_face_take_damage:
; 2:967A ld   de,00101h
    ldx #<($0101)
    stx zE0
    ldx #>($0101)
    stx zD0
; 2:967D ld   hl,00001h
    stz zH0
; 2:9680 ld   a,(ix+055h)
    ldy #$55
    lda (zIX),y
; 2:9683 call objB_touch_damage_player
    jsr z_objB_touch_damage_player
; 2:9686 neg
    eor #$FF
    inc a
; 2:9688 add  a,(ix+043h)
    ldy #$43
    clc
    adc (zIX),y
; 2:968B ld   (ix+043h),a
    sta (zIX),y
; 2:968E ret  p
    bmi r490
    rts
r490:
; 2:968F inc  (ix+001h)
    ldy #$01
    lda (zIX),y
    inc a
    sta (zIX),y
; 2:9692 ld   (ix+046h),010h
    ldy #$46
    lda #$10
    sta (zIX),y
; 2:9696 ret
    rts
z_test_bit_by_stage_number:
; 2:971C ld   a,(g_stage)
    lda $2581
; 2:971F ld   b,a
    sta zB0
; 2:9720 ld   a,(hl)
    lda (zHL0)
z_L_9721:
; 2:9721 rrca
    lsr a
    bcc m491
    ora #$80
m491:
; 2:9722 djnz L_9721
    dec zB0
    bne z_L_9721
; 2:9724 ret
    rts
z_objB_face_despawn_if_near_at_start:
; 2:9725 call obj_b_get_pos_de
    jsr z_obj_b_get_pos_de
; 2:9728 call player_manhattan_distance
    jsr z_player_manhattan_distance
; 2:972B cp   030h
    cmp #$30
; 2:972D ret  nc
    bcc r492
    rts
r492:
; 2:972E jp   obj_b_free
    jmp z_obj_b_free
z_objB_despawn_if_near_at_start:
; 2:97C1 call obj_b_get_pos_de
    jsr z_obj_b_get_pos_de
; 2:97C4 call player_manhattan_distance
    jsr z_player_manhattan_distance
; 2:97C7 cp   040h
    cmp #$40
; 2:97C9 ret  nc
    bcc r493
    rts
r493:
; 2:97CA jp   obj_b_free
    jmp z_obj_b_free
z_obj_b_mask_player_within_60:
; 2:97F2 call obj_b_get_pos_de
    jsr z_obj_b_get_pos_de
; 2:97F5 call player_manhattan_distance
    jsr z_player_manhattan_distance
; 2:97F8 cp   060h
    cmp #$60
; 2:97FA ret
    bcs n494a
    sec
    bra n494b
n494a: clc
n494b:
    rts
z_objB_mask_eyes_track:
; 2:97FB ld   a,(g_play_frame_counter)
    lda $25B0
; 2:97FE and  00fh
    and #$0F
; 2:9800 cp   (ix+040h)
    ldy #$40
    cmp (zIX),y
; 2:9803 ret  nz
    beq r495
    bcs n496a
    sec
    bra n496b
n496a: clc
n496b:
    rts
r495:
; 2:9804 set  7,(ix+028h)
    ldy #$28
    lda (zIX),y
    ora #$80
    sta (zIX),y
; 2:9808 call obj_b_get_pos_de
    jsr z_obj_b_get_pos_de
; 2:980B call player_manhattan_distance
    jsr z_player_manhattan_distance
; 2:980E cp   060h
    cmp #$60
; 2:9810 jr   c,L_9824
    bcc z_L_9824
; 2:9812 ld   a,(g_player_x)
    lda $2609
; 2:9815 sub  (ix+005h)
    ldy #$05
    sec
    sbc (zIX),y
; 2:9818 jr   c,L_981F
    bcs j497
    sec
    bra z_L_981F
j497:
    clc
z_L_981A:
; 2:981A ld   (ix+02eh),020h
    ldy #$2E
    lda #$20
    sta (zIX),y
; 2:981E ret
    rts
z_L_981F:
; 2:981F ld   (ix+02eh),010h
    ldy #$2E
    lda #$10
    sta (zIX),y
; 2:9823 ret
    rts
z_L_9824:
; 2:9824 ld   (ix+02eh),000h
    ldy #$2E
    cla
    sta (zIX),y
; 2:9828 ld   a,d
    lda zD0
; 2:9829 add  a,e
    clc
    adc zE0
; 2:982A cp   028h
    cmp #$28
; 2:982C ret  nc
    bcc r498
    clc
    rts
r498:
; 2:982D ld   a,r
    jsr r_reg
; 2:982F rrca
    lsr a
    bcc m499
    ora #$80
m499:
; 2:9830 ret  c
    bcc r500
    sec
    rts
r500:
; 2:9831 rrca
    lsr a
; 2:9832 jr   c,L_981F
    bcc j502
    sec
    bra z_L_981F
j502:
; 2:9834 jr   L_981A
    clc
    bra z_L_981A
z_rnd:
; 2:987F ld   hl,(g_rnd_counter)
    ldx $25C0
    stx zL0
    ldx $25C0+1
    stx zH0
; 2:9882 inc  hl
    inc zL0
    bne m503
    inc zH0
m503:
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
z_player_manhattan_distance:
; 2:9893 ld   a,(g_player_x)
    lda $2609
; 2:9896 sub  d
    sec
    sbc zD0
; 2:9897 jr   nc,L_989B
    bcs z_L_989B
; 2:9899 neg
    eor #$FF
    inc a
z_L_989B:
; 2:989B ld   d,a
    sta zD0
; 2:989C ld   a,(g_player_y)
    lda $260B
; 2:989F sub  e
    sec
    sbc zE0
; 2:98A0 jr   nc,L_98A4
    bcs z_L_98A4
; 2:98A2 neg
    eor #$FF
    inc a
z_L_98A4:
; 2:98A4 ld   e,a
    sta zE0
; 2:98A5 add  a,d
    clc
    adc zD0
; 2:98A6 ret  nc
    bcs r504
    rts
r504:
; 2:98A7 sbc  a,a
    clc
    lda #$00
    sbc #$00
; 2:98A8 ret
    rts
z_obj_b_mask_take_damage:
; 2:98A9 ld   de,00101h
    ldx #<($0101)
    stx zE0
    ldx #>($0101)
    stx zD0
; 2:98AC ld   hl,00001h
    stz zH0
; 2:98AF ld   a,(ix+055h)
    ldy #$55
    lda (zIX),y
; 2:98B2 call objB_touch_damage_player
    jsr z_objB_touch_damage_player
; 2:98B5 neg
    eor #$FF
    inc a
; 2:98B7 add  a,(ix+043h)
    ldy #$43
    clc
    adc (zIX),y
; 2:98BA ld   (ix+043h),a
    sta (zIX),y
; 2:98BD ret  p
    bmi r505
    rts
r505:
; 2:98BE inc  (ix+001h)
    ldy #$01
    lda (zIX),y
    inc a
    sta (zIX),y
; 2:98C1 ret
    rts
z_formation01_init_slot:
; 2:9AC8 ld   a,b
    lda zB0
; 2:9AC9 ld   hl,formation01_template
    ldx #<(d_formation01_template)
    stx zL0
    ldx #>(d_formation01_template)
    stx zH0
; 2:9ACC call copy6_to_ix
    jsr z_copy6_to_ix
; 2:9ACF ld   hl,tbl_formation01_x
    ldx #<(d_tbl_formation01_x)
    stx zL0
    ldx #>(d_tbl_formation01_x)
    stx zH0
; 2:9AD2 call add_hl_a
    jsr z_add_hl_a
; 2:9AD5 ld   a,(hl)
    lda (zHL0)
; 2:9AD6 ld   b,a
    sta zB0
; 2:9AD7 and  0f0h
    and #$F0
; 2:9AD9 ld   (ix+005h),a
    ldy #$05
    sta (zIX),y
; 2:9ADC sla  b
    asl zB0
; 2:9ADE sla  b
    asl zB0
; 2:9AE0 sla  b
    asl zB0
; 2:9AE2 sla  b
    asl zB0
; 2:9AE4 ld   (ix+004h),b
    ldy #$04
    lda zB0
    sta (zIX),y
; 2:9AE7 ret
    rts
z_snake_redirect_hit:
; 2:9FA7 push ix
    ldx zIX+1
    phx
    ldx zIX
    phx
; 2:9FA9 pop  iy
    plx
    stx zIY
    plx
    stx zIY+1
; 2:9FAB ld   l,(ix+017h)
    ldy #$17
    lda (zIX),y
    sta zL0
; 2:9FAE ld   h,(ix+018h)
    ldy #$18
    lda (zIX),y
    sta zH0
; 2:9FB1 push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 2:9FB2 pop  ix
    plx
    stx zIX
    plx
    stx zIX+1
; 2:9FB4 ld   (ix+013h),001h
    ldy #$13
    lda #$01
    sta (zIX),y
; 2:9FB8 ld   a,(ix+000h)
    lda (zIX)
; 2:9FBB cp   00ah
    cmp #$0A
; 2:9FBD jp   z,enemyA_on_hit
    bne *+5
    jmp z_enemyA_on_hit
; 2:9FC0 ld   l,(ix+017h)
    ldy #$17
    lda (zIX),y
    sta zL0
; 2:9FC3 ld   h,(ix+018h)
    ldy #$18
    lda (zIX),y
    sta zH0
; 2:9FC6 ld   (g_snake_link_tmp),hl
    ldx zL0
    stx $3D18
    ldx zH0
    stx $3D18+1
; 2:9FC9 call enemyA_on_hit
    jsr z_enemyA_on_hit
; 2:9FCC push iy
    ldx zIY+1
    phx
    ldx zIY
    phx
; 2:9FCE pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 2:9FCF ld   a,056h
    lda #$56
; 2:9FD1 call add_hl_a
    jsr z_add_hl_a
; 2:9FD4 ld   b,004h
    ldx #$04
    stx zB0
z_L_9FD6:
; 2:9FD6 ld   a,(hl)
    lda (zHL0)
; 2:9FD7 inc  a
    inc a
; 2:9FD8 jr   nz,L_9FDF
    bne z_L_9FDF
; 2:9FDA dec  hl
    ldx zL0
    bne m506
    dec zH0
m506:
    dec zL0
; 2:9FDB dec  hl
    ldx zL0
    bne m507
    dec zH0
m507:
    dec zL0
; 2:9FDC djnz L_9FD6
    dec zB0
    bne z_L_9FD6
; 2:9FDE ret
    rts
z_L_9FDF:
; 2:9FDF ld   (hl),0ffh
    lda #$FF
    sta (zHL0)
; 2:9FE1 ld   hl,(g_snake_link_tmp)
    ldx $3D18
    stx zL0
    ldx $3D18+1
    stx zH0
; 2:9FE4 ld   (iy+017h),l
    ldy #$17
    lda zL0
    sta (zIY),y
; 2:9FE7 ld   (iy+018h),h
    ldy #$18
    lda zH0
    sta (zIY),y
; 2:9FEA ret
    rts
z_snake_redirect_hit_x:
; 2:9FA7 push ix
    ldx zIX+1
    phx
    ldx zIX
    phx
; 2:9FA9 pop  iy
    plx
    stx zIY
    plx
    stx zIY+1
; 2:9FAB ld   l,(ix+017h)
    ldy #$17
    lda (zIX),y
    sta zL1
; 2:9FAE ld   h,(ix+018h)
    ldy #$18
    lda (zIX),y
    sta zH1
; 2:9FB1 push hl
    ldx zH1
    phx
    ldx zL1
    phx
; 2:9FB2 pop  ix
    plx
    stx zIX
    plx
    stx zIX+1
; 2:9FB4 ld   (ix+013h),001h
    ldy #$13
    lda #$01
    sta (zIX),y
; 2:9FB8 ld   a,(ix+000h)
    lda (zIX)
; 2:9FBB cp   00ah
    cmp #$0A
; 2:9FBD jp   z,enemyA_on_hit
    bne *+5
    jmp z_enemyA_on_hit_x
; 2:9FC0 ld   l,(ix+017h)
    ldy #$17
    lda (zIX),y
    sta zL1
; 2:9FC3 ld   h,(ix+018h)
    ldy #$18
    lda (zIX),y
    sta zH1
; 2:9FC6 ld   (g_snake_link_tmp),hl
    ldx zL1
    stx $3D18
    ldx zH1
    stx $3D18+1
; 2:9FC9 call enemyA_on_hit
    jsr z_enemyA_on_hit_x
; 2:9FCC push iy
    ldx zIY+1
    phx
    ldx zIY
    phx
; 2:9FCE pop  hl
    plx
    stx zL1
    plx
    stx zH1
; 2:9FCF ld   a,056h
    lda #$56
; 2:9FD1 call add_hl_a
    jsr z_add_hl_a_x
; 2:9FD4 ld   b,004h
    ldx #$04
    stx zB1
z_L_9FD6_x:
; 2:9FD6 ld   a,(hl)
    lda (zHL1)
; 2:9FD7 inc  a
    inc a
; 2:9FD8 jr   nz,L_9FDF
    bne z_L_9FDF_x
; 2:9FDA dec  hl
    ldx zL1
    bne m508
    dec zH1
m508:
    dec zL1
; 2:9FDB dec  hl
    ldx zL1
    bne m509
    dec zH1
m509:
    dec zL1
; 2:9FDC djnz L_9FD6
    dec zB1
    bne z_L_9FD6_x
; 2:9FDE ret
    rts
z_L_9FDF_x:
; 2:9FDF ld   (hl),0ffh
    lda #$FF
    sta (zHL1)
; 2:9FE1 ld   hl,(g_snake_link_tmp)
    ldx $3D18
    stx zL1
    ldx $3D18+1
    stx zH1
; 2:9FE4 ld   (iy+017h),l
    ldy #$17
    lda zL1
    sta (zIY),y
; 2:9FE7 ld   (iy+018h),h
    ldy #$18
    lda zH1
    sta (zIY),y
; 2:9FEA ret
    rts
z_walker_anim:
; 3:ABBF ld   a,(ix+01ah)
    ldy #$1A
    lda (zIX),y
; 3:ABC2 and  a
; 3:ABC3 ld   b,056h
    php
    ldx #$56
    stx zB0
    plp
; 3:ABC5 jr   z,L_ABC9
    beq z_L_ABC9
; 3:ABC7 ld   b,058h
    ldx #$58
    stx zB0
z_L_ABC9:
; 3:ABC9 ld   c,008h
    ldx #$08
    stx zC0
; 3:ABCB jp   anim_two_frames
    jmp z_anim_two_frames
z_obj_a_follow_scroll_get_state:
; 3:ABCE call scroll_follow_y
    jsr z_scroll_follow_y
; 3:ABD1 ld   a,(ix+001h)
    ldy #$01
    lda (zIX),y
; 3:ABD4 ret
    rts
z_walker_attack_timer:
; 3:ABD5 dec  (ix+019h)
    ldy #$19
    lda (zIX),y
    dec a
    sta (zIX),y
; 3:ABD8 ret  nz
    beq r510
    rts
r510:
; 3:ABD9 ld   a,(ix+01bh)
    ldy #$1B
    lda (zIX),y
; 3:ABDC ld   (ix+019h),a
    ldy #$19
    sta (zIX),y
; 3:ABDF ld   a,(ix+01ah)
    ldy #$1A
    lda (zIX),y
; 3:ABE2 and  a
; 3:ABE3 jp   nz,enemy_fire_at_obj
    beq *+5
    jmp z_enemy_fire_at_obj
; 3:ABE6 ld   d,(ix+005h)
    ldy #$05
    lda (zIX),y
    sta zD0
; 3:ABE9 ld   e,(ix+003h)
    ldy #$03
    lda (zIX),y
    sta zE0
; 3:ABEC ld   c,030h
    ldx #$30
    stx zC0
; 3:ABEE push ix
    ldx zIX+1
    phx
    ldx zIX
    phx
; 3:ABF0 call object_a_alloc
    jsr z_object_a_alloc
; 3:ABF3 pop  ix
    plx
    stx zIX
    plx
    stx zIX+1
; 3:ABF5 ret
    rts
z_obj_a19_rush_toward_player_x:
; 3:ABF6 ld   a,(ix+01ah)
    ldy #$1A
    lda (zIX),y
; 3:ABF9 or   a
; 3:ABFA ret  z
    bne r511
    rts
r511:
; 3:ABFB call cmp_player_y
    jsr z_cmp_player_y
; 3:ABFE ret  c
    bcc r512
    rts
r512:
; 3:ABFF ld   de,00400h
    stz zE0
    ldx #>($0400)
    stx zD0
z_L_AC02:
; 3:AC02 call cmp_player_x
    jsr z_cmp_player_x
; 3:AC05 call c,neg_de
    bcc r513
    jsr z_neg_de
    bra r514
r513:
    clc
r514:
; 3:AC08 jp   set_vx
    jmp z_set_vx
z_walker_wall_chase:
; 3:AC0B call walker_probe_wall_ahead
    jsr z_walker_probe_wall_ahead
; 3:AC0E call c,neg_vx
    bcc r515
    jsr z_neg_vx
r515:
; 3:AC11 ld   a,(ix+01ah)
    ldy #$1A
    lda (zIX),y
; 3:AC14 and  a
; 3:AC15 ret  nz
    beq r516
    rts
r516:
; 3:AC16 call abs_dx_player
    jsr z_abs_dx_player
; 3:AC19 and  a
    ora #$00
; 3:AC1A ld   de,00000h
    stz zE0
    stz zD0
; 3:AC1D jr   z,L_AC02
    beq z_L_AC02
; 3:AC1F call walker_probe_wall_ahead
    jsr z_walker_probe_wall_ahead
; 3:AC22 ld   de,00000h
    stz zE0
    stz zD0
; 3:AC25 jr   c,L_AC02
    bcs z_L_AC02
; 3:AC27 ld   de,00100h
    stz zE0
    ldx #>($0100)
    stx zD0
; 3:AC2A jr   L_AC02
    bra z_L_AC02
z_walker_probe_wall_ahead:
; 3:AC2C bit  7,(ix+00ah)
    ldy #$0A
    lda (zIX),y
    and #$80
; 3:AC30 ld   a,008h
    php
    lda #$08
    plp
; 3:AC32 jr   z,L_AC36
    beq z_L_AC36
; 3:AC34 neg
    eor #$FF
    inc a
z_L_AC36:
; 3:AC36 add  a,(ix+005h)
    ldy #$05
    clc
    adc (zIX),y
; 3:AC39 ld   d,a
    sta zD0
; 3:AC3A ld   e,(ix+003h)
    ldy #$03
    lda (zIX),y
    sta zE0
; 3:AC3D call terrain_solid_at
    jsr z_terrain_solid_at
; 3:AC40 ret
    rts
z_obj_a2d_count_fire_presses:
; 3:ACF1 ld   a,(g_input_pressed)
    lda $2306
; 3:ACF4 and  010h
    and #$10
; 3:ACF6 ret  z
    bne r517
    rts
r517:
; 3:ACF7 inc  (ix+017h)
    ldy #$17
    lda (zIX),y
    inc a
    sta (zIX),y
; 3:ACFA ret
    rts
z_obj_a2d_oscillate_x:
; 3:AD38 call obj_a2d_ease_x_to_center
    jsr z_obj_a2d_ease_x_to_center
; 3:AD3B ld   a,(ix+005h)
    ldy #$05
    lda (zIX),y
; 3:AD3E ld   (ix+078h),a
    ldy #$78
    sta (zIX),y
; 3:AD41 ld   c,(ix+009h)
    ldy #$09
    lda (zIX),y
    sta zC0
; 3:AD44 ld   b,(ix+00ah)
    ldy #$0A
    lda (zIX),y
    sta zB0
; 3:AD47 ld   a,b
    lda zB0
; 3:AD48 or   a
; 3:AD49 jp   p,L_AD53
    bmi j518
    clc
    bra z_L_AD53
j518:
; 3:AD4C ld   a,c
    lda zC0
; 3:AD4D cpl
    eor #$FF
; 3:AD4E ld   c,a
    sta zC0
; 3:AD4F ld   a,b
    lda zB0
; 3:AD50 cpl
    eor #$FF
; 3:AD51 ld   b,a
    sta zB0
; 3:AD52 inc  bc
    inc zC0
    bne m519
    inc zB0
m519:
    clc
z_L_AD53:
; 3:AD53 ld   hl,00600h
    stz zL0
    ldx #>($0600)
    stx zH0
; 3:AD56 sbc  hl,bc
    bcs n520a
    sec
    bra n520b
n520a: clc
n520b:
    lda zL0
    sbc zC0
    sta zL0
    lda zH0
    sbc zB0
    sta zH0
; 3:AD58 ret  nc
    bcc r521
    rts
r521:
; 3:AD59 jp   neg_ax
    jmp z_neg_ax
z_obj_a2d_ease_x_to_center:
; 3:AD5C ld   a,080h
    lda #$80
; 3:AD5E sub  (ix+005h)
    ldy #$05
    sec
    sbc (zIX),y
; 3:AD61 ld   l,a
    sta zL0
; 3:AD62 rlca
    asl a
; 3:AD63 sbc  a,a
    lda #$00
    adc #$FF
    eor #$FF
; 3:AD64 ld   h,a
    sta zH0
; 3:AD65 ld   d,(ix+005h)
    lda (zIX),y
    sta zD0
; 3:AD68 ld   e,(ix+004h)
    ldy #$04
    lda (zIX),y
    sta zE0
; 3:AD6B add  hl,hl
    asl zL0
    rol zH0
; 3:AD6C add  hl,hl
    asl zL0
    rol zH0
; 3:AD6D add  hl,hl
    asl zL0
    rol zH0
; 3:AD6E add  hl,hl
    asl zL0
    rol zH0
; 3:AD6F add  hl,de
    clc
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
; 3:AD70 ld   (ix+005h),h
    ldy #$05
    lda zH0
    sta (zIX),y
; 3:AD73 ld   (ix+004h),l
    ldy #$04
    lda zL0
    sta (zIX),y
; 3:AD76 ret
    rts
z_boss_update:
; 3:ADE5 call boss_trigger
    jsr z_boss_trigger
; 3:ADE8 ld   a,(g_D400)
    lda $3D00
; 3:ADEB dec  a
    dec a
; 3:ADEC ret  m
    bpl r522
    rts
r522:
; 3:ADED call jump_inline_table
    tax
    lda t_3_ADED_b,x
    sax
    asl a
    tay
    lda t_3_ADED,y
    sta zFar
    lda t_3_ADED+1,y
    sta zFar+1
    sax
    jmp far_call
z_boss_trigger:
; 3:B02D ld   a,(g_D400)
    lda $3D00
; 3:B030 and  a
; 3:B031 ret  nz
    beq r523
    rts
r523:
; 3:B032 ld   a,(g_area)
    lda $2580
; 3:B035 sub  012h
    sec
    sbc #$12
; 3:B037 ret  c
    bcs r524
    rts
r524:
; 3:B038 ld   hl,00023h
    ldx #<($0023)
    stx zL0
    stz zH0
; 3:B03B ld   bc,(g_scroll_pos)
    ldx $2402
    stx zC0
    ldx $2402+1
    stx zB0
; 3:B03F and  a
; 3:B040 sbc  hl,bc
    sec
    lda zL0
    sbc zC0
    sta zL0
    lda zH0
    sbc zB0
    ora zL0
; 3:B042 ret  nz
    beq r525
    rts
r525:
; 3:B043 ld   a,(g_boss_dead)
    lda $3D02
; 3:B046 and  a
; 3:B047 ret  nz
    beq r526
    rts
r526:
; 3:B048 ld   a,(g_stage)
    lda $2581
; 3:B04B cp   006h
    cmp #$06
; 3:B04D jr   nz,L_B060
    bne z_L_B060
; 3:B04F ld   hl,g_item_hearts
    ldx #<($26DC)
    stx zL0
    ldx #>($26DC)
    stx zH0
; 3:B052 ld   b,005h
    ldx #$05
    stx zB0
; 3:B054 xor  a
    cla
z_L_B055:
; 3:B055 cp   (hl)
    cmp (zHL0)
; 3:B056 jr   z,L_B070
    beq z_L_B070
; 3:B058 ld   de,00004h
    ldx #<($0004)
    stx zE0
    stz zD0
; 3:B05B add  hl,de
    clc
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
; 3:B05C djnz L_B055
    dec zB0
    bne z_L_B055
; 3:B05E ld   a,006h
    lda #$06
z_L_B060:
; 3:B060 ld   hl,g_scroll_freeze_req
    ldx #<($24B9)
    stx zL0
    ldx #>($24B9)
    stx zH0
; 3:B063 set  0,(hl)
    sax
    lda (zHL0)
    ora #$01
    sta (zHL0)
    sax
; 3:B065 ld   l,a
    sta zL0
; 3:B066 ld   h,000h
    stz zH0
; 3:B068 ld   (g_D400),hl
    ldx zL0
    stx $3D00
    ldx zH0
    stx $3D00+1
; 3:B06B xor  a
    cla
; 3:B06C ld   (g_boss_dead),a
    sta $3D02
; 3:B06F ret
    rts
z_L_B070:
; 3:B070 ld   a,001h
    lda #$01
; 3:B072 ld   (g_boss_dead),a
    sta $3D02
; 3:B075 ld   a,028h
    lda #$28
; 3:B077 ld   (g_message_no),a
    sta $25BD
; 3:B07A ld   a,012h
    lda #$12
; 3:B07C jp   set_state
    jmp z_set_state
.segment "OV_SYS"
z_reset_spawn_indices:
; 0:581B xor  a
    cla
; 0:581C ld   hl,g_formation_index
    ldx #<($3D12)
    stx zL0
    ldx #>($3D12)
    stx zH0
; 0:581F ld   (hl),a
    sta (zHL0)
; 0:5820 ld   hl,g_spawn_index
    ldx #<($2900)
    stx zL0
    ldx #>($2900)
    stx zH0
; 0:5823 ld   (hl),a
    sta (zHL0)
; 0:5824 ret
    rts
z_clear_item_timers:
; 0:5D94 xor  a
    cla
; 0:5D95 ld   (g_scroll_stop_timer),a
    sta $2680
; 0:5D98 ld   (g_invincible_timer),a
    sta $2658
; 0:5D9B ld   (g_ram_timer),a
    sta $2660
; 0:5D9E ret
    rts
z_set_default_scroll_speed:
; 0:5DE2 ld   hl,0ff00h
    ldx #<($FF00)
    stx zL0
    ldx #>($FF00)
    stx zH0
; 0:5DE5 ld   (g_scroll_speed),hl
    ldx zL0
    stx $2482
    ldx zH0
    stx $2482+1
; 0:5DE8 ret
    rts
z_clear_sat_buffer:
; 0:5DF1 ld   hl,g_sprite_attrs
    ldx #<($3E00)
    stx zL0
    ldx #>($3E00)
    stx zH0
; 0:5DF4 ld   de,g_sprite_attrs_x
    ldx #<($3E01)
    stx zE0
    ldx #>($3E01)
    stx zD0
; 0:5DF7 ld   (hl),0e0h
    lda #$E0
    sta (zHL0)
; 0:5DF9 ld   bc,00080h
    ldx #<($0080)
    stx zC0
    stz zB0
; 0:5DFC ldir
    jsr n_ldir0
; 0:5DFE ret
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
    bne m527
    inc zH0
m527:
; 1:65C9 ld   e,(hl)
    lda (zHL0)
    sta zE0
; 1:65CA inc  hl
    inc zL0
    bne m528
    inc zH0
m528:
; 1:65CB ld   a,(hl)
    lda (zHL0)
; 1:65CC ret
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
    beq r529
    jsr z_area_start_timer_dec
r529:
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
    bne r530
    rts
r530:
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
    bne r531
    rts
r531:
; 1:6684 ld   (g_scroll_freeze),a
    sta $2384
; 1:6687 xor  a
    cla
; 1:6688 ld   (g_scroll_delta),a
    sta $2488
; 1:668B ret
    rts
z_spawn_restore_window:
; 1:746E ld   bc,(g_scroll_pos)
    ldx $2402
    stx zC0
    ldx $2402+1
    stx zB0
; 1:7472 ld   hl,0ffdfh
    ldx #<($FFDF)
    stx zL0
    ldx #>($FFDF)
    stx zH0
; 1:7475 add  hl,bc
    clc
    lda zL0
    adc zC0
    sta zL0
    lda zH0
    adc zB0
    sta zH0
; 1:7476 call mod_192
    jsr z_mod_192
; 1:7479 ld   b,h
    ldx zH0
    stx zB0
; 1:747A ld   c,l
    ldx zL0
    stx zC0
; 1:747B ld   a,022h
    lda #$22
z_L_747D:
; 1:747D or   a
; 1:747E ld   hl,000bfh
    ldx #<($00BF)
    stx zL0
    stz zH0
; 1:7481 sbc  hl,bc
    sec
    sax
    lda zL0
    sbc zC0
    lda zH0
    sbc zB0
    sax
; 1:7483 jr   nc,L_748B
    bcs z_L_748B
; 1:7485 ld   hl,0ff40h
    ldx #<($FF40)
    stx zL0
    ldx #>($FF40)
    stx zH0
; 1:7488 add  hl,bc
    clc
    sax
    lda zL0
    adc zC0
    sta zL0
    lda zH0
    adc zB0
    sta zH0
    sax
; 1:7489 ld   b,h
    ldx zH0
    stx zB0
; 1:748A ld   c,l
    ldx zL0
    stx zC0
z_L_748B:
; 1:748B push bc
    ldx zB0
    phx
    ldx zC0
    phx
; 1:748C push af
    pha
    php
; 1:748D ld   hl,(g_spawn_list)
    ldx $2902
    stx zL0
    ldx $2902+1
    stx zH0
; 1:7490 call spawn_replay_at_pos
    jsr z_spawn_replay_at_pos
; 1:7493 call obj_b_replay_scroll_all
    jsr z_obj_b_replay_scroll_all
; 1:7496 pop  af
    ply
    pla
; 1:7497 pop  bc
    plx
    stx zC0
    plx
    stx zB0
; 1:7498 inc  bc
    inc zC0
    bne m532
    inc zB0
m532:
; 1:7499 dec  a
    dec a
; 1:749A jr   nz,L_747D
    bne z_L_747D
; 1:749C ret
    rts
z_stage_spawn_init:
; 1:74C2 call spawn_list_load
    jsr z_spawn_list_load
; 1:74C5 call spawn_state_clear
    jsr z_spawn_state_clear
; 1:74C8 call spawn_restore_window
    jsr z_spawn_restore_window
; 1:74CB ld   hl,g_spawn_index
    ldx #<($2900)
    stx zL0
    ldx #>($2900)
    stx zH0
; 1:74CE ld   (hl),000h
    cla
    sta (zHL0)
; 1:74D0 ret
    rts
z_spawn_list_load:
; 1:74D1 ld   a,009h
; 1:74D3 call set_bank_A000
; 1:74D6 ld   hl,tbl_spawn_object_b
    ldx #<(d_tbl_spawn_object_b)
    stx zL0
    ldx #>(d_tbl_spawn_object_b)
    stx zH0
; 1:74D9 ld   a,(g_area)
    lda $2580
; 1:74DC call read_word_table_hl
    jsr z_read_word_table_hl
; 1:74DF ld   (g_spawn_list),hl
    ldx zL0
    stx $2902
    ldx zH0
    stx $2902+1
; 1:74E2 ld   a,003h
; 1:74E4 jp   set_bank_A000
    rts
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
    bra z_mem_clear_bc_plus_1
z_mem_clear_bc_plus_1:
; 0:5DE9 ld   e,l
    ldx zL0
    stx zE0
; 0:5DEA ld   d,h
    ldx zH0
    stx zD0
; 0:5DEB inc  de
    inc zE0
    bne m533
    inc zD0
m533:
; 0:5DEC ld   (hl),000h
    cla
    sta (zHL0)
; 0:5DEE ldir
    jsr n_ldir0
; 0:5DF0 ret
    rts
z_obj_b_replay_scroll_all:
; 1:75A7 ld   hl,g_enemyB
    ldx #<($2C00)
    stx zL0
    ldx #>($2C00)
    stx zH0
; 1:75AA ld   b,008h
    ldx #$08
    stx zB0
z_L_75AC:
; 1:75AC ld   a,(hl)
    lda (zHL0)
; 1:75AD or   a
; 1:75AE jr   z,L_75B7
    beq z_L_75B7
; 1:75B0 push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 1:75B1 push bc
    ldx zB0
    phx
    ldx zC0
    phx
; 1:75B2 call obj_b_replay_scroll_8px
    jsr z_obj_b_replay_scroll_8px
; 1:75B5 pop  bc
    plx
    stx zC0
    plx
    stx zB0
; 1:75B6 pop  hl
    plx
    stx zL0
    plx
    stx zH0
z_L_75B7:
; 1:75B7 ld   de,00080h
    ldx #<($0080)
    stx zE0
    stz zD0
; 1:75BA add  hl,de
    clc
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
; 1:75BB djnz L_75AC
    dec zB0
    bne z_L_75AC
; 1:75BD ret
    rts
z_obj_b_replay_scroll_8px:
; 1:75BE ld   a,008h
    lda #$08
; 1:75C0 inc  l
    inc zL0
; 1:75C1 inc  l
    inc zL0
; 1:75C2 inc  l
    inc zL0
; 1:75C3 add  a,(hl)
    clc
    adc (zHL0)
; 1:75C4 ld   (hl),a
    sta (zHL0)
; 1:75C5 sub  0f0h
    sec
    sbc #$F0
; 1:75C7 cp   009h
    cmp #$09
; 1:75C9 jr   c,L_75D1
    bcs *+5
    jmp z_L_75D1
; 1:75CB ret
    rts
z_area_objects_reset:
; 1:7AD3 xor  a
    cla
; 1:7AD4 ld   (g_formation_index),a
    sta $3D12
; 1:7AD7 ld   (g_D400),a
    sta $3D00
; 1:7ADA ld   (g_boss_dead),a
    sta $3D02
; 1:7ADD ld   (g_type1a_kill_count),a
    sta $3D54
; 1:7AE0 call formation_slots_clear
    jsr z_formation_slots_clear
; 1:7AE3 call enemyA_array_clear
    jsr z_enemyA_array_clear
; 1:7AE6 call enemy_shot_array_clear
    jsr z_enemy_shot_array_clear
; 1:7AE9 jr   set_sat_split_by_area
    bra z_set_sat_split_by_area
z_set_sat_split_by_area:
; 1:7A8F ld   a,(g_area)
    lda $2580
; 1:7A92 add  a,a
    asl a
; 1:7A93 ld   hl,tbl_sat_split_by_area
    ldx #<(d_tbl_sat_split_by_area)
    stx zL0
    ldx #>(d_tbl_sat_split_by_area)
    stx zH0
; 1:7A96 call add_hl_a
    jsr z_add_hl_a
; 1:7A99 ld   a,(hl)
    lda (zHL0)
; 1:7A9A ld   (g_enemyA_sat_count),a
    sta $25A8
; 1:7A9D inc  hl
    inc zL0
    bne m534
    inc zH0
m534:
; 1:7A9E ld   a,(hl)
    lda (zHL0)
; 1:7A9F ld   (g_enemy_shot_sat_count),a
    sta $25A9
; 1:7AA2 ret
    rts
z_reset_d413_d439:
; 1:7AEB ld   a,008h
    lda #$08
; 1:7AED ld   hl,g_unused_d413
    ldx #<($3D13)
    stx zL0
    ldx #>($3D13)
    stx zH0
; 1:7AF0 ld   (hl),a
    sta (zHL0)
; 1:7AF1 inc  hl
    inc zL0
    bne m535
    inc zH0
m535:
; 1:7AF2 ld   (hl),a
    sta (zHL0)
; 1:7AF3 xor  a
    cla
; 1:7AF4 ld   (g_group_no),a
    sta $3D39
; 1:7AF7 ret
    rts
z_formation_slots_clear:
; 1:7AF8 ld   hl,g_formation_slots
    ldx #<($3D60)
    stx zL0
    ldx #>($3D60)
    stx zH0
; 1:7AFB ld   bc,0009fh
    ldx #<($009F)
    stx zC0
    stz zB0
; 1:7AFE jp   mem_clear_bc_plus_1
    jmp z_mem_clear_bc_plus_1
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
z_enemy_shot_array_clear:
; 1:7B0A ld   hl,g_enemy_shots
    ldx #<($3900)
    stx zL0
    ldx #>($3900)
    stx zH0
; 1:7B0D ld   bc,003ffh
    ldx #<($03FF)
    stx zC0
    ldx #>($03FF)
    stx zB0
; 1:7B10 jp   mem_clear_bc_plus_1
    jmp z_mem_clear_bc_plus_1
z_player_init_at_current_pos:
; 2:8E36 xor  a
    cla
; 2:8E37 ld   (g_restart_height),a
    sta $258B
; 2:8E3A ld   (g_player_height16),a
    sta $260C
; 2:8E3D call player_nudge_out_of_solid
    jsr z_player_nudge_out_of_solid
; 2:8E40 call player_save_prev_pos
    jsr z_player_save_prev_pos
; 2:8E43 ld   a,(g_player_y)
    lda $260B
; 2:8E46 ld   e,a
    sta zE0
; 2:8E47 ld   a,(g_player_x)
    lda $2609
; 2:8E4A ld   d,a
    sta zD0
; 2:8E4B call terrain_attr_at
    jsr z_terrain_attr_at
; 2:8E4E ld   (g_player_terrain),a
    sta $262E
; 2:8E51 and  0f0h
    and #$F0
; 2:8E53 cp   020h
    cmp #$20
; 2:8E55 ld   a,004h
    php
    lda #$04
    plp
; 2:8E57 ld   c,000h
    stz zC0
; 2:8E59 jr   nz,L_8E5F
    bne z_L_8E5F
; 2:8E5B ld   a,03ch
    lda #$3C
; 2:8E5D ld   c,004h
    ldx #$04
    stx zC0
z_L_8E5F:
; 2:8E5F ld   (g_player_anim_frame),a
    sta $261C
; 2:8E62 ld   a,c
    lda zC0
; 2:8E63 ld   (g_player_state),a
    sta $2600
; 2:8E66 ret
    rts
z_player_init_from_restart_point:
; 2:8E67 ld   a,001h
    lda #$01
; 2:8E69 ld   (g_player_anim_timer),a
    sta $2618
; 2:8E6C ld   a,(g_restart_y)
    lda $2589
; 2:8E6F ld   (g_player_y),a
    sta $260B
; 2:8E72 ld   e,a
; 2:8E73 ld   a,(g_restart_x)
    lda $258A
; 2:8E76 ld   (g_player_x),a
    sta $2609
; 2:8E79 ld   l,a
; 2:8E7A call player_nudge_out_of_solid
    jsr z_player_nudge_out_of_solid
; 2:8E7D call player_save_prev_pos
    jsr z_player_save_prev_pos
; 2:8E80 ld   a,000h
    cla
; 2:8E82 ld   (g_player_hp),a
    sta $2634
; 2:8E85 xor  a
    cla
; 2:8E86 ld   (g_player_blink_inv),a
    sta $262C
; 2:8E89 ld   (g_player_blink_ram),a
    sta $2649
; 2:8E8C ld   (g_player_anim_index),a
    sta $261A
; 2:8E8F ld   (g_weapon_flag_c841),a
    sta $2641
; 2:8E92 ld   a,006h
    lda #$06
; 2:8E94 ld   (g_bullet_slots_free),a
    sta $28D0
; 2:8E97 ld   hl,g_player_shots
    ldx #<($2800)
    stx zL0
    ldx #>($2800)
    stx zH0
; 2:8E9A ld   de,00020h
    ldx #<($0020)
    stx zE0
    stz zD0
; 2:8E9D ld   b,006h
    ldx #$06
    stx zB0
; 2:8E9F jp   fill_zero_stride
    jmp z_fill_zero_stride
z_player_nudge_out_of_solid:
; 2:8EBE xor  a
    cla
; 2:8EBF ld   (g_player_in_wall),a
    sta $2637
; 2:8EC2 ld   a,(g_player_x)
    lda $2609
; 2:8EC5 ld   d,a
    sta zD0
; 2:8EC6 ld   a,(g_player_y)
    lda $260B
; 2:8EC9 ld   e,a
    sta zE0
; 2:8ECA call terrain_attr_at
    jsr z_terrain_attr_at
; 2:8ECD call attr_is_passable
    jsr z_attr_is_passable
; 2:8ED0 ret  z
    bne r536
    rts
r536:
; 2:8ED1 ld   a,(g_player_x)
    lda $2609
; 2:8ED4 ld   d,a
    sta zD0
; 2:8ED5 ld   a,(g_player_y)
    lda $260B
; 2:8ED8 add  a,008h
    clc
    adc #$08
; 2:8EDA ld   e,a
    sta zE0
; 2:8EDB call terrain_solid_at
    jsr z_terrain_solid_at
; 2:8EDE call attr_is_passable
    jsr z_attr_is_passable
; 2:8EE1 jr   z,L_8F19
    beq z_L_8F19
; 2:8EE3 ld   a,(g_player_x)
    lda $2609
; 2:8EE6 ld   d,a
    sta zD0
; 2:8EE7 ld   a,(g_player_y)
    lda $260B
; 2:8EEA add  a,010h
    clc
    adc #$10
; 2:8EEC ld   e,a
    sta zE0
; 2:8EED call terrain_solid_at
    jsr z_terrain_solid_at
; 2:8EF0 call attr_is_passable
    jsr z_attr_is_passable
; 2:8EF3 jr   z,L_8F10
    beq z_L_8F10
; 2:8EF5 ld   a,(g_player_y)
    lda $260B
; 2:8EF8 sub  008h
    sec
    sbc #$08
; 2:8EFA ld   (g_player_y),a
    sta $260B
; 2:8EFD ld   e,a
    sta zE0
; 2:8EFE ld   a,(g_player_x)
    lda $2609
; 2:8F01 ld   d,a
    sta zD0
; 2:8F02 call terrain_attr_at
    jsr z_terrain_attr_at
; 2:8F05 ld   (g_player_terrain),a
    sta $262E
; 2:8F08 rra
    ror a
; 2:8F09 ret  nc
    bcs r537
    rts
r537:
; 2:8F0A ld   a,001h
    lda #$01
; 2:8F0C ld   (g_player_in_wall),a
    sta $2637
; 2:8F0F ret
    rts
z_L_8F10:
; 2:8F10 ld   a,(g_player_y)
    lda $260B
; 2:8F13 add  a,010h
    clc
    adc #$10
; 2:8F15 ld   (g_player_y),a
    sta $260B
; 2:8F18 ret
    rts
z_L_8F19:
; 2:8F19 ld   a,(g_player_y)
    lda $260B
; 2:8F1C add  a,008h
    clc
    adc #$08
; 2:8F1E ld   (g_player_y),a
    sta $260B
; 2:8F21 ret
    rts
z_attr_is_passable:
; 2:8F22 cp   028h
    cmp #$28
; 2:8F24 ret  z
    bne r538
    rts
r538:
; 2:8F25 cp   020h
    cmp #$20
; 2:8F27 ret  z
    bne r539
    rts
r539:
; 2:8F28 cp   000h
    cmp #$00
; 2:8F2A ret
    rts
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
d_tbl_sat_split_by_area:
m_1_7AA3:
    .byte $10,$08
m_1_7AA5:
    .byte $10,$08
m_1_7AA7:
    .byte $10,$08
m_1_7AA9:
    .byte $10,$08
m_1_7AAB:
    .byte $10,$08
m_1_7AAD:
    .byte $10,$08
m_1_7AAF:
    .byte $10,$08
m_1_7AB1:
    .byte $10,$08
m_1_7AB3:
    .byte $10,$08
m_1_7AB5:
    .byte $10,$08
m_1_7AB7:
    .byte $10,$08
m_1_7AB9:
    .byte $10,$08
m_1_7ABB:
    .byte $10,$08
m_1_7ABD:
    .byte $10,$08
m_1_7ABF:
    .byte $10,$08
m_1_7AC1:
    .byte $10,$08
m_1_7AC3:
    .byte $10,$08
m_1_7AC5:
    .byte $10,$08
m_1_7AC7:
    .byte $14,$01
m_1_7AC9:
    .byte $0E,$08
m_1_7ACB:
    .byte $14,$01
m_1_7ACD:
    .byte $14,$01
m_1_7ACF:
    .byte $14,$01
m_1_7AD1:
    .byte $14,$01
.segment "OV_ENEMY"
z_objA_init_01:
; 2:999B ld   hl,objA01_box
    ldx #<(d_objA01_box)
    stx zL0
    ldx #>(d_objA01_box)
    stx zH0
; 2:999E call obj_set_hitbox
    jsr z_obj_set_hitbox
; 2:99A1 ld   a,(g_rank)
    lda $25AA
; 2:99A4 ld   hl,objA01_param_0
    ldx #<(d_objA01_param_0)
    stx zL0
    ldx #>(d_objA01_param_0)
    stx zH0
; 2:99A7 cp   005h
    cmp #$05
; 2:99A9 jr   c,L_99B5
    bcc z_L_99B5
; 2:99AB ld   hl,objA01_param_1
    ldx #<(d_objA01_param_1)
    stx zL0
    ldx #>(d_objA01_param_1)
    stx zH0
; 2:99AE cp   00ah
    cmp #$0A
; 2:99B0 jr   c,L_99B5
    bcc z_L_99B5
; 2:99B2 ld   hl,objA01_param_2
    ldx #<(d_objA01_param_2)
    stx zL0
    ldx #>(d_objA01_param_2)
    stx zH0
z_L_99B5:
; 2:99B5 call obj_load_motion_template
    jsr z_obj_load_motion_template
; 2:99B8 bit  7,(ix+005h)
    ldy #$05
    lda (zIX),y
    and #$80
; 2:99BC ld   a,000h
    cla
; 2:99BE jr   z,L_99C1
    beq z_L_99C1
; 2:99C0 inc  a
    inc a
z_L_99C1:
; 2:99C1 ld   (ix+018h),a
    ldy #$18
    sta (zIX),y
; 2:99C4 ld   (ix+060h),000h
    ldy #$60
    cla
    sta (zIX),y
; 2:99C8 ld   b,030h
    ldx #$30
    stx zB0
; 2:99CA jp   fire_timer_reload
    jmp z_fire_timer_reload
z_objA_upd_01:
; 2:99F2 call obj_a01_animate_shape
    jsr z_obj_a01_animate_shape
; 2:99F5 ld   a,(g_rank)
    lda $25AA
; 2:99F8 cp   005h
    cmp #$05
; 2:99FA ld   b,030h
    ldx #$30
    stx zB0
; 2:99FC call nc,fire_timer_tick
    bcc r540
    jsr z_fire_timer_tick
r540:
; 2:99FF ld   a,(ix+001h)
    ldy #$01
    lda (zIX),y
; 2:9A02 call jump_inline_table
    asl a
    tax
    jmp (t_2_9A02,x)
z_objA01_st0_straight_end:
; 2:9A1F dec  (ix+011h)
    ldy #$11
    lda (zIX),y
    dec a
    sta (zIX),y
; 2:9A22 ret  nz
    beq r541
    rts
r541:
; 2:9A23 inc  (ix+001h)
    ldy #$01
    lda (zIX),y
    inc a
    sta (zIX),y
; 2:9A26 ld   (ix+00bh),001h
    ldy #$0B
    lda #$01
    sta (zIX),y
; 2:9A2A ld   (ix+011h),00ah
    ldy #$11
    lda #$0A
    sta (zIX),y
; 2:9A2E bit  0,(ix+018h)
    ldy #$18
    lda (zIX),y
    and #$01
; 2:9A32 ret  z
    bne r542
    rts
r542:
; 2:9A33 jp   neg_ax
    jmp z_neg_ax
z_objA01_turn_end_go_straight:
; 2:9A36 dec  (ix+011h)
    ldy #$11
    lda (zIX),y
    dec a
    sta (zIX),y
; 2:9A39 ret  nz
    beq r543
    rts
r543:
; 2:9A3A inc  (ix+001h)
    ldy #$01
    lda (zIX),y
    inc a
    sta (zIX),y
; 2:9A3D ld   (ix+00bh),000h
    ldy #$0B
    cla
    sta (zIX),y
; 2:9A41 ld   a,(g_rank)
    lda $25AA
; 2:9A44 ld   b,008h
    ldx #$08
    stx zB0
; 2:9A46 cp   005h
    cmp #$05
; 2:9A48 jr   c,L_9A52
    bcc z_L_9A52
; 2:9A4A ld   b,004h
    ldx #$04
    stx zB0
; 2:9A4C cp   00ah
    cmp #$0A
; 2:9A4E jr   c,L_9A52
    bcc z_L_9A52
; 2:9A50 ld   b,002h
    ldx #$02
    stx zB0
z_L_9A52:
; 2:9A52 ld   (ix+011h),b
    ldy #$11
    lda zB0
    sta (zIX),y
; 2:9A55 ret
    rts
z_objA01_straight_end_turn_neg_xy:
; 2:9A56 dec  (ix+011h)
    ldy #$11
    lda (zIX),y
    dec a
    sta (zIX),y
; 2:9A59 ret  nz
    beq r544
    rts
r544:
; 2:9A5A inc  (ix+001h)
    ldy #$01
    lda (zIX),y
    inc a
    sta (zIX),y
; 2:9A5D ld   (ix+00bh),001h
    ldy #$0B
    lda #$01
    sta (zIX),y
; 2:9A61 ld   (ix+011h),00ah
    ldy #$11
    lda #$0A
    sta (zIX),y
; 2:9A65 call neg_ay
    jsr z_neg_ay
; 2:9A68 jp   neg_ax
    jmp z_neg_ax
z_objA01_turn_end_go_straight_long:
; 2:9A6B dec  (ix+011h)
    ldy #$11
    lda (zIX),y
    dec a
    sta (zIX),y
; 2:9A6E ret  nz
    beq r545
    rts
r545:
; 2:9A6F inc  (ix+001h)
    ldy #$01
    lda (zIX),y
    inc a
    sta (zIX),y
; 2:9A72 ld   (ix+00bh),000h
    ldy #$0B
    cla
    sta (zIX),y
; 2:9A76 ld   a,(g_rank)
    lda $25AA
; 2:9A79 ld   b,00ch
    ldx #$0C
    stx zB0
; 2:9A7B cp   005h
    cmp #$05
; 2:9A7D jr   c,L_9A87
    bcc z_L_9A87
; 2:9A7F ld   b,008h
    ldx #$08
    stx zB0
; 2:9A81 cp   00ah
    cmp #$0A
; 2:9A83 jr   c,L_9A87
    bcc z_L_9A87
; 2:9A85 ld   b,006h
    ldx #$06
    stx zB0
z_L_9A87:
; 2:9A87 ld   (ix+011h),b
    ldy #$11
    lda zB0
    sta (zIX),y
; 2:9A8A ret
    rts
z_objA01_st6_turn_neg_x:
; 2:9A8B dec  (ix+011h)
    ldy #$11
    lda (zIX),y
    dec a
    sta (zIX),y
; 2:9A8E ret  nz
    beq r546
    rts
r546:
; 2:9A8F inc  (ix+001h)
    ldy #$01
    lda (zIX),y
    inc a
    sta (zIX),y
; 2:9A92 ld   (ix+00bh),001h
    ldy #$0B
    lda #$01
    sta (zIX),y
; 2:9A96 ld   (ix+011h),00ah
    ldy #$11
    lda #$0A
    sta (zIX),y
; 2:9A9A jp   neg_ax
    jmp z_neg_ax
z_objA01_st12_fly_off:
; 2:9A9D ret
    rts
z_objA_init_02:
; 2:9AF6 ld   bc,02020h
    ldx #<($2020)
    stx zC0
    ldx #>($2020)
    stx zB0
; 2:9AF9 call free_if_within_bc
    jsr z_free_if_within_bc
; 2:9AFC ld   hl,objA02_box
    ldx #<(d_objA02_box)
    stx zL0
    ldx #>(d_objA02_box)
    stx zH0
; 2:9AFF call obj_set_hitbox
    jsr z_obj_set_hitbox
; 2:9B02 ld   (ix+006h),000h
    ldy #$06
    sax
    cla
    sta (zIX),y
    sax
; 2:9B06 ld   (ix+010h),005h
    ldy #$10
    sax
    lda #$05
    sta (zIX),y
    sax
; 2:9B0A ld   (ix+011h),03ch
    ldy #$11
    sax
    lda #$3C
    sta (zIX),y
    sax
; 2:9B0E ld   (ix+074h),003h
    ldy #$74
    sax
    lda #$03
    sta (zIX),y
    sax
; 2:9B12 ret
    rts
z_objA_upd_02:
; 2:9B17 ld   a,(ix+001h)
    ldy #$01
    lda (zIX),y
; 2:9B1A dec  a
    dec a
; 2:9B1B jr   z,L_9B44
    beq z_L_9B44
; 2:9B1D jp   p,L_9B58
    bpl z_L_9B58
; 2:9B20 call appear_blink_tick
    jsr z_appear_blink_tick
; 2:9B23 ret  nz
    beq r547
    rts
r547:
; 2:9B24 inc  (ix+001h)
    ldy #$01
    lda (zIX),y
    inc a
    sta (zIX),y
; 2:9B27 ld   (ix+006h),001h
    ldy #$06
    lda #$01
    sta (zIX),y
; 2:9B2B ld   a,(g_player_y)
    lda $260B
; 2:9B2E ld   (ix+017h),a
    ldy #$17
    sta (zIX),y
; 2:9B31 ld   a,(g_player_x)
    lda $2609
; 2:9B34 ld   (ix+018h),a
    ldy #$18
    sta (zIX),y
; 2:9B37 ld   (ix+074h),000h
    ldy #$74
    cla
    sta (zIX),y
; 2:9B3B ld   a,(g_rank)
    lda $25AA
; 2:9B3E add  a,a
    asl a
; 2:9B3F add  a,080h
    clc
    adc #$80
; 2:9B41 jp   aim_velocity_at_player
    jmp z_aim_velocity_at_player
z_L_9B44:
; 2:9B44 call abs_dy_snapshot
    jsr z_abs_dy_snapshot
; 2:9B47 cp   020h
    cmp #$20
; 2:9B49 ret  nc
    bcc r548
    rts
r548:
; 2:9B4A call abs_dx_snapshot
    jsr z_abs_dx_snapshot
; 2:9B4D cp   020h
    cmp #$20
; 2:9B4F ret  nc
    bcc r549
    rts
r549:
; 2:9B50 inc  (ix+001h)
    ldy #$01
    lda (zIX),y
    inc a
    sta (zIX),y
; 2:9B53 ld   (ix+011h),010h
    ldy #$11
    lda #$10
    sta (zIX),y
; 2:9B57 ret
    rts
z_L_9B58:
; 2:9B58 dec  (ix+011h)
    ldy #$11
    lda (zIX),y
    dec a
    sta (zIX),y
; 2:9B5B ret  nz
    beq r550
    rts
r550:
; 2:9B5C jp   obj_free
    jmp z_obj_free
z_objA_init_03:
; 2:9B9C ld   bc,02020h
    ldx #<($2020)
    stx zC0
    ldx #>($2020)
    stx zB0
; 2:9B9F call free_if_within_bc
    jsr z_free_if_within_bc
; 2:9BA2 ld   hl,objA03_box
    ldx #<(d_objA03_box)
    stx zL0
    ldx #>(d_objA03_box)
    stx zH0
; 2:9BA5 call obj_set_hitbox
    jsr z_obj_set_hitbox
; 2:9BA8 xor  a
    cla
; 2:9BA9 ld   (ix+006h),a
    ldy #$06
    sta (zIX),y
; 2:9BAC ld   (ix+014h),a
    ldy #$14
    sta (zIX),y
; 2:9BAF ld   (ix+010h),006h
    ldy #$10
    lda #$06
    sta (zIX),y
; 2:9BB3 ld   a,r
    jsr r_reg
; 2:9BB5 and  01fh
    and #$1F
; 2:9BB7 add  a,010h
    clc
    adc #$10
; 2:9BB9 ld   (ix+011h),a
    ldy #$11
    sta (zIX),y
; 2:9BBC ld   (ix+074h),003h
    ldy #$74
    lda #$03
    sta (zIX),y
; 2:9BC0 ld   a,(g_type03_quick)
    lda $3D1B
; 2:9BC3 and  a
; 2:9BC4 ret  z
    bne r551
    rts
r551:
; 2:9BC5 xor  a
    cla
; 2:9BC6 ld   (g_type03_quick),a
    sta $3D1B
; 2:9BC9 ld   (ix+011h),001h
    ldy #$11
    sax
    lda #$01
    sta (zIX),y
    sax
; 2:9BCD ret
    rts
z_objA_upd_03:
; 2:9BD2 call scroll_follow_y
    jsr z_scroll_follow_y
; 2:9BD5 ld   a,(ix+001h)
    ldy #$01
    lda (zIX),y
; 2:9BD8 dec  a
    dec a
; 2:9BD9 jr   z,L_9BEA
    beq z_L_9BEA
; 2:9BDB dec  a
    dec a
; 2:9BDC jr   z,L_9BFA
    beq z_L_9BFA
; 2:9BDE dec  (ix+011h)
    ldy #$11
    lda (zIX),y
    dec a
    sta (zIX),y
; 2:9BE1 ret  nz
    beq r552
    rts
r552:
; 2:9BE2 ld   (ix+011h),010h
    lda #$10
    sta (zIX),y
; 2:9BE6 inc  (ix+001h)
    ldy #$01
    lda (zIX),y
    inc a
    sta (zIX),y
; 2:9BE9 ret
    rts
z_L_9BEA:
; 2:9BEA call appear_blink_tick
    jsr z_appear_blink_tick
; 2:9BED ret  nz
    beq r553
    rts
r553:
; 2:9BEE inc  (ix+001h)
    ldy #$01
    lda (zIX),y
    inc a
    sta (zIX),y
; 2:9BF1 ld   (ix+074h),000h
    ldy #$74
    cla
    sta (zIX),y
; 2:9BF5 ld   (ix+011h),01fh
    ldy #$11
    lda #$1F
    sta (zIX),y
; 2:9BF9 ret
    rts
z_L_9BFA:
; 2:9BFA ld   a,(ix+011h)
    ldy #$11
    lda (zIX),y
; 2:9BFD and  007h
    and #$07
; 2:9BFF jr   nz,L_9C08
    bne z_L_9C08
; 2:9C01 ld   (ix+010h),007h
    ldy #$10
    lda #$07
    sta (zIX),y
; 2:9C05 call enemy_fire_at_obj
    jsr z_enemy_fire_at_obj
z_L_9C08:
; 2:9C08 dec  (ix+011h)
    ldy #$11
    lda (zIX),y
    dec a
    sta (zIX),y
; 2:9C0B ret  nz
    beq r554
    rts
r554:
; 2:9C0C xor  a
    cla
; 2:9C0D ld   (ix+001h),a
    ldy #$01
    sta (zIX),y
; 2:9C10 ld   (ix+010h),006h
    ldy #$10
    sax
    lda #$06
    sta (zIX),y
    sax
; 2:9C14 ld   (ix+011h),018h
    ldy #$11
    sax
    lda #$18
    sta (zIX),y
    sax
; 2:9C18 ld   (ix+014h),a
    ldy #$14
    sta (zIX),y
; 2:9C1B ld   (ix+074h),003h
    ldy #$74
    lda #$03
    sta (zIX),y
; 2:9C1F ret
    rts
z_objA_init_04:
; 2:9C33 call free_if_near_after_column_change
    jsr z_free_if_near_after_column_change
; 2:9C36 ld   hl,objA04_box
    ldx #<(d_objA04_box)
    stx zL0
    ldx #>(d_objA04_box)
    stx zH0
; 2:9C39 call obj_set_hitbox
    jsr z_obj_set_hitbox
; 2:9C3C ld   (ix+015h),009h
    ldy #$15
    lda #$09
    sta (zIX),y
; 2:9C40 ld   hl,objA04_param
    ldx #<(d_objA04_param)
    stx zL0
    ldx #>(d_objA04_param)
    stx zH0
; 2:9C43 jp   obj_load_motion_template
    jmp z_obj_load_motion_template
z_objA_upd_04:
; 2:9C55 call hit_sound
    jsr z_hit_sound
; 2:9C58 ld   a,(ix+001h)
    ldy #$01
    lda (zIX),y
; 2:9C5B dec  a
    dec a
; 2:9C5C jr   z,L_9C88
    beq z_L_9C88
; 2:9C5E jp   p,L_9CEC
    bmi *+5
    jmp z_L_9CEC
; 2:9C61 ld   bc,00808h
    ldx #<($0808)
    stx zC0
    ldx #>($0808)
    stx zB0
; 2:9C64 call anim_two_frames
    jsr z_anim_two_frames
; 2:9C67 dec  (ix+011h)
    ldy #$11
    lda (zIX),y
    dec a
    sta (zIX),y
; 2:9C6A ret  nz
    beq r555
    rts
r555:
; 2:9C6B inc  (ix+001h)
    ldy #$01
    lda (zIX),y
    inc a
    sta (zIX),y
; 2:9C6E ld   (ix+011h),078h
    ldy #$11
    lda #$78
    sta (zIX),y
; 2:9C72 ld   (ix+017h),00ch
    ldy #$17
    lda #$0C
    sta (zIX),y
; 2:9C76 ld   de,00000h
    stz zE0
    stz zD0
; 2:9C79 ld   (ix+018h),d
    ldy #$18
    lda zD0
    sta (zIX),y
; 2:9C7C call set_vy
    jsr z_set_vy
; 2:9C7F ld   de,00200h
    stz zE0
    ldx #>($0200)
    stx zD0
; 2:9C82 call set_vx
    jsr z_set_vx
; 2:9C85 jp   obj_a_bounce_vx_on_wall
    jmp z_obj_a_bounce_vx_on_wall
z_L_9C88:
; 2:9C88 ld   bc,00808h
    ldx #<($0808)
    stx zC0
    ldx #>($0808)
    stx zB0
; 2:9C8B call anim_two_frames
    jsr z_anim_two_frames
; 2:9C8E call obj_a_bounce_vx_on_wall
    jsr z_obj_a_bounce_vx_on_wall
; 2:9C91 ld   bc,0d828h
    ldx #<($D828)
    stx zC0
    ldx #>($D828)
    stx zB0
; 2:9C94 ld   de,00200h
    stz zE0
    ldx #>($0200)
    stx zD0
; 2:9C97 call bounce_x_between
    jsr z_bounce_x_between
; 2:9C9A ld   d,(ix+005h)
    ldy #$05
    lda (zIX),y
    sta zD0
; 2:9C9D ld   a,0f0h
    lda #$F0
; 2:9C9F add  a,(ix+003h)
    ldy #$03
    clc
    adc (zIX),y
; 2:9CA2 ld   e,a
    sta zE0
; 2:9CA3 call terrain_solid_at
    jsr z_terrain_solid_at
; 2:9CA6 jr   nc,L_9CAF
    bcc z_L_9CAF
; 2:9CA8 call scroll_follow_y
    jsr z_scroll_follow_y
; 2:9CAB ld   (ix+018h),001h
    ldy #$18
    lda #$01
    sta (zIX),y
z_L_9CAF:
; 2:9CAF ld   a,(ix+018h)
    ldy #$18
    lda (zIX),y
; 2:9CB2 dec  a
    dec a
; 2:9CB3 jr   z,L_9CD7
    beq z_L_9CD7
; 2:9CB5 ld   a,(g_play_frame_counter)
    lda $25B0
; 2:9CB8 and  001h
    and #$01
; 2:9CBA ret  z
    bne r556
    rts
r556:
; 2:9CBB dec  (ix+011h)
    ldy #$11
    lda (zIX),y
    dec a
    sta (zIX),y
; 2:9CBE jr   z,L_9CD3
    beq z_L_9CD3
; 2:9CC0 dec  (ix+017h)
    ldy #$17
    lda (zIX),y
    dec a
    sta (zIX),y
; 2:9CC3 ret  nz
    beq r557
    rts
r557:
; 2:9CC4 ld   (ix+017h),00ch
    lda #$0C
    sta (zIX),y
; 2:9CC8 ld   c,005h
    ldx #$05
    stx zC0
; 2:9CCA ld   d,(ix+005h)
    ldy #$05
    lda (zIX),y
    sta zD0
; 2:9CCD ld   e,(ix+003h)
    ldy #$03
    lda (zIX),y
    sta zE0
; 2:9CD0 jp   object_a_alloc
    jmp z_object_a_alloc
z_L_9CD3:
; 2:9CD3 inc  (ix+018h)
    ldy #$18
    lda (zIX),y
    inc a
    sta (zIX),y
; 2:9CD6 ret
    rts
z_L_9CD7:
; 2:9CD7 call abs_dx_player
    jsr z_abs_dx_player
; 2:9CDA cp   002h
    cmp #$02
; 2:9CDC ret  nc
    bcc r558
    rts
r558:
; 2:9CDD inc  (ix+001h)
    ldy #$01
    sax
    lda (zIX),y
    inc a
    sta (zIX),y
    sax
; 2:9CE0 ld   de,00500h
    stz zE0
    ldx #>($0500)
    stx zD0
; 2:9CE3 call set_vy
    jsr z_set_vy
; 2:9CE6 ld   de,00000h
    stz zE0
    stz zD0
; 2:9CE9 jp   set_vx
    jmp z_set_vx
z_L_9CEC:
; 2:9CEC ld   bc,00804h
    ldx #<($0804)
    stx zC0
    ldx #>($0804)
    stx zB0
; 2:9CEF jp   anim_two_frames
    jmp z_anim_two_frames
z_obj_a_bounce_vx_on_wall:
; 2:9CF2 ld   a,008h
    lda #$08
; 2:9CF4 bit  7,(ix+00ah)
    ldy #$0A
    sax
    lda (zIX),y
    bit #$80
    sax
; 2:9CF8 jr   z,L_9CFC
    beq z_L_9CFC
; 2:9CFA ld   a,0f7h
    lda #$F7
z_L_9CFC:
; 2:9CFC add  a,(ix+005h)
    ldy #$05
    clc
    adc (zIX),y
; 2:9CFF ld   d,a
    sta zD0
; 2:9D00 ld   e,(ix+003h)
    ldy #$03
    lda (zIX),y
    sta zE0
; 2:9D03 call terrain_solid_at
    jsr z_terrain_solid_at
; 2:9D06 ret  nc
    bcs r559
    rts
r559:
; 2:9D07 jp   neg_vx
    jmp z_neg_vx
z_objA_init_05:
; 2:9D0A ld   hl,objA05_box
    ldx #<(d_objA05_box)
    stx zL0
    ldx #>(d_objA05_box)
    stx zH0
; 2:9D0D call obj_set_hitbox
    jsr z_obj_set_hitbox
; 2:9D10 ld   hl,objA05_param
    ldx #<(d_objA05_param)
    stx zL0
    ldx #>(d_objA05_param)
    stx zH0
; 2:9D13 jp   obj_load_motion_template
    jmp z_obj_load_motion_template
z_objA_upd_05:
; 2:9D25 call hit_sound
    jsr z_hit_sound
; 2:9D28 ld   b,008h
    ldx #$08
    stx zB0
; 2:9D2A ld   de,objA05_colours
    ldx #<(d_objA05_colours)
    stx zE0
    ldx #>(d_objA05_colours)
    stx zD0
; 2:9D2D call anim_colors
    jsr z_anim_colors
; 2:9D30 ld   a,(ix+001h)
    ldy #$01
    lda (zIX),y
; 2:9D33 dec  a
    dec a
; 2:9D34 jp   z,scroll_follow_y
    bne *+5
    jmp z_scroll_follow_y
; 2:9D37 dec  (ix+011h)
    ldy #$11
    lda (zIX),y
    dec a
    sta (zIX),y
; 2:9D3A ret  nz
    beq r560
    rts
r560:
; 2:9D3B inc  (ix+001h)
    ldy #$01
    lda (zIX),y
    inc a
    sta (zIX),y
; 2:9D3E dec  (ix+006h)
    ldy #$06
    lda (zIX),y
    dec a
    sta (zIX),y
; 2:9D41 ret
    rts
z_objA_init_06:
; 2:9D50 call objA_set_column_x
    jsr z_objA_set_column_x
; 2:9D53 ld   hl,objA06_box
    ldx #<(d_objA06_box)
    stx zL0
    ldx #>(d_objA06_box)
    stx zH0
; 2:9D56 call obj_set_hitbox
    jsr z_obj_set_hitbox
; 2:9D59 ld   hl,objA06_param
    ldx #<(d_objA06_param)
    stx zL0
    ldx #>(d_objA06_param)
    stx zH0
; 2:9D5C jp   obj_load_motion_template
    jmp z_obj_load_motion_template
z_objA_upd_06:
; 2:9D6E ld   bc,00c04h
    ldx #<($0C04)
    stx zC0
    ldx #>($0C04)
    stx zB0
; 2:9D71 call anim_two_frames
    jsr z_anim_two_frames
; 2:9D74 ld   a,(ix+001h)
    ldy #$01
    lda (zIX),y
; 2:9D77 dec  a
    dec a
; 2:9D78 jr   z,L_9D86
    beq z_L_9D86
; 2:9D7A dec  (ix+011h)
    ldy #$11
    lda (zIX),y
    dec a
    sta (zIX),y
; 2:9D7D ret  nz
    beq r561
    rts
r561:
; 2:9D7E inc  (ix+001h)
    ldy #$01
    lda (zIX),y
    inc a
    sta (zIX),y
; 2:9D81 ld   (ix+017h),000h
    ldy #$17
    cla
    sta (zIX),y
; 2:9D85 ret
    rts
z_L_9D86:
; 2:9D86 inc  (ix+011h)
    ldy #$11
    lda (zIX),y
    inc a
    sta (zIX),y
; 2:9D89 ld   a,(ix+011h)
    lda (zIX),y
; 2:9D8C cp   009h
    cmp #$09
; 2:9D8E jr   nc,L_9DC1
    bcs z_L_9DC1
; 2:9D90 and  001h
    and #$01
; 2:9D92 ret  nz
    beq r562
    rts
r562:
; 2:9D93 call rnd
    jsr z_rnd
; 2:9D96 and  001h
    and #$01
; 2:9D98 ld   hl,tbl_objA06_shot_speed_0
    php
    ldx #<(d_tbl_objA06_shot_speed_0)
    stx zL0
    ldx #>(d_tbl_objA06_shot_speed_0)
    stx zH0
    plp
; 2:9D9B jr   z,L_9DA0
    beq z_L_9DA0
; 2:9D9D ld   hl,tbl_objA06_shot_speed_1
    ldx #<(d_tbl_objA06_shot_speed_1)
    stx zL0
    ldx #>(d_tbl_objA06_shot_speed_1)
    stx zH0
z_L_9DA0:
; 2:9DA0 inc  (ix+017h)
    ldy #$17
    lda (zIX),y
    inc a
    sta (zIX),y
; 2:9DA3 ld   a,(ix+017h)
    lda (zIX),y
; 2:9DA6 and  003h
    and #$03
; 2:9DA8 add  a,a
    asl a
; 2:9DA9 add  a,a
    asl a
; 2:9DAA call add_hl_a
    jsr z_add_hl_a
; 2:9DAD ld   e,(hl)
    lda (zHL0)
    sta zE0
; 2:9DAE inc  hl
    inc zL0
    bne m563
    inc zH0
m563:
; 2:9DAF ld   d,(hl)
    lda (zHL0)
    sta zD0
; 2:9DB0 inc  hl
    inc zL0
    bne m564
    inc zH0
m564:
; 2:9DB1 ld   c,(hl)
    lda (zHL0)
    sta zC0
; 2:9DB2 inc  hl
    inc zL0
    bne m565
    inc zH0
m565:
; 2:9DB3 ld   b,(hl)
    lda (zHL0)
    sta zB0
; 2:9DB4 ld   h,b
    ldx zB0
    stx zH0
; 2:9DB5 ld   l,c
    ldx zC0
    stx zL0
; 2:9DB6 ld   a,001h
    lda #$01
; 2:9DB8 ld   b,(ix+005h)
    ldy #$05
    sax
    lda (zIX),y
    sta zB0
    sax
; 2:9DBB ld   c,(ix+003h)
    ldy #$03
    sax
    lda (zIX),y
    sta zC0
    sax
; 2:9DBE jp   enemy_fire_params
    jmp z_enemy_fire_params
z_L_9DC1:
; 2:9DC1 dec  (ix+001h)
    ldy #$01
    lda (zIX),y
    dec a
    sta (zIX),y
; 2:9DC4 ld   (ix+011h),00eh
    ldy #$11
    lda #$0E
    sta (zIX),y
; 2:9DC8 ret
    rts
z_objA_init_07:
; 2:9E07 call free_if_near_after_column_change
    jsr z_free_if_near_after_column_change
; 2:9E0A ld   hl,objA07_box
    ldx #<(d_objA07_box)
    stx zL0
    ldx #>(d_objA07_box)
    stx zH0
; 2:9E0D call obj_set_hitbox
    jsr z_obj_set_hitbox
; 2:9E10 ld   a,(ix+015h)
    ldy #$15
    lda (zIX),y
; 2:9E13 ld   (ix+017h),a
    ldy #$17
    sta (zIX),y
; 2:9E16 ld   (ix+015h),000h
    ldy #$15
    sax
    cla
    sta (zIX),y
    sax
; 2:9E1A and  a
    ora #$00
; 2:9E1B jr   z,L_9E21
    beq z_L_9E21
; 2:9E1D ld   (ix+012h),005h
    ldy #$12
    lda #$05
    sta (zIX),y
z_L_9E21:
; 2:9E21 ld   b,040h
    ldx #$40
    stx zB0
; 2:9E23 call fire_timer_reload
    jsr z_fire_timer_reload
; 2:9E26 ld   hl,objA07_param
    ldx #<(d_objA07_param)
    stx zL0
    ldx #>(d_objA07_param)
    stx zH0
; 2:9E29 jp   obj_load_motion_template
    jmp z_obj_load_motion_template
z_objA_upd_07:
; 2:9E3B ld   a,(ix+001h)
    ldy #$01
    lda (zIX),y
; 2:9E3E dec  a
    dec a
; 2:9E3F jr   z,L_9E9D
    bne *+5
    jmp z_L_9E9D
; 2:9E41 jp   p,L_9E9D
    bmi *+5
    jmp z_L_9E9D
; 2:9E44 ld   bc,00e10h
    ldx #<($0E10)
    stx zC0
    ldx #>($0E10)
    stx zB0
; 2:9E47 call anim_two_frames
    jsr z_anim_two_frames
; 2:9E4A call cmp_player_y
    jsr z_cmp_player_y
; 2:9E4D ld   b,040h
    ldx #$40
    stx zB0
; 2:9E4F call nc,fire_timer_tick
    bcs r566
    jsr z_fire_timer_tick
r566:
; 2:9E52 call abs_dx_player
    jsr z_abs_dx_player
; 2:9E55 and  a
    ora #$00
; 2:9E56 ld   de,00000h
    stz zE0
    stz zD0
; 2:9E59 jr   z,L_9E6E
    beq z_L_9E6E
; 2:9E5B call walker07_wall_ahead
    jsr z_walker07_wall_ahead
; 2:9E5E ld   de,00000h
    stz zE0
    stz zD0
; 2:9E61 jr   c,L_9E6E
    bcs z_L_9E6E
; 2:9E63 call cmp_player_x
    jsr z_cmp_player_x
; 2:9E66 ld   de,00050h
    ldx #<($0050)
    stx zE0
    stz zD0
; 2:9E69 jr nc,L_9E6E
    bcc z_L_9E6E
; 2:9E6B ld   de,0ffb0h
    ldx #<($FFB0)
    stx zE0
    ldx #>($FFB0)
    stx zD0
z_L_9E6E:
; 2:9E6E call set_vx
    jsr z_set_vx
; 2:9E71 call walker07_gravity
    jsr z_walker07_gravity
; 2:9E74 dec  (ix+011h)
    ldy #$11
    lda (zIX),y
    dec a
    sta (zIX),y
; 2:9E77 ret  nz
    beq r567
    rts
r567:
; 2:9E78 inc  (ix+001h)
    ldy #$01
    lda (zIX),y
    inc a
    sta (zIX),y
; 2:9E7B dec  (ix+006h)
    ldy #$06
    lda (zIX),y
    dec a
    sta (zIX),y
; 2:9E7E ld   (ix+011h),010h
    ldy #$11
    lda #$10
    sta (zIX),y
; 2:9E82 bit  0,(ix+017h)
    ldy #$17
    lda (zIX),y
    and #$01
; 2:9E86 ret  z
    bne r568
    rts
r568:
; 2:9E87 ld   a,(ix+003h)
    ldy #$03
    lda (zIX),y
; 2:9E8A cp   040h
    cmp #$40
; 2:9E8C ret  c
    bcs r569
    rts
r569:
; 2:9E8D inc  (ix+001h)
    ldy #$01
    lda (zIX),y
    inc a
    sta (zIX),y
; 2:9E90 ld   (ix+011h),018h
    ldy #$11
    lda #$18
    sta (zIX),y
; 2:9E94 ld   (ix+025h),00eh
    ldy #$25
    lda #$0E
    sta (zIX),y
; 2:9E98 ld   (ix+02ah),04dh
    ldy #$2A
    lda #$4D
    sta (zIX),y
; 2:9E9C ret
    rts
z_L_9E9D:
; 2:9E9D call scroll_follow_y
    jsr z_scroll_follow_y
; 2:9EA0 dec  (ix+011h)
    ldy #$11
    lda (zIX),y
    dec a
    sta (zIX),y
; 2:9EA3 ret  nz
    beq r570
    rts
r570:
; 2:9EA4 bit  1,(ix+001h)
    ldy #$01
    lda (zIX),y
    and #$02
; 2:9EA8 call nz,burst_8way
    beq r571
    jsr z_burst_8way
r571:
; 2:9EAB dec  (ix+001h)
    ldy #$01
    lda (zIX),y
    dec a
    sta (zIX),y
; 2:9EAE inc  (ix+006h)
    ldy #$06
    lda (zIX),y
    inc a
    sta (zIX),y
; 2:9EB1 call walker07_reset_anim_counter
    jsr z_walker07_reset_anim_counter
; 2:9EB4 call rnd
    jsr z_rnd
; 2:9EB7 add  a,(ix+005h)
    ldy #$05
    clc
    adc (zIX),y
; 2:9EBA and  00fh
    and #$0F
; 2:9EBC add  a,020h
    clc
    adc #$20
; 2:9EBE ld   (ix+011h),a
    ldy #$11
    sta (zIX),y
; 2:9EC1 ret
    rts
z_objA_init_09:
; 2:9EFB call objA_set_column_x
    jsr z_objA_set_column_x
; 2:9EFE ld   hl,objA09_box
    ldx #<(d_objA09_box)
    stx zL0
    ldx #>(d_objA09_box)
    stx zH0
; 2:9F01 call obj_set_hitbox
    jsr z_obj_set_hitbox
; 2:9F04 ld   hl,objA09_param
    ldx #<(d_objA09_param)
    stx zL0
    ldx #>(d_objA09_param)
    stx zH0
; 2:9F07 call obj_load_motion_template
    jsr z_obj_load_motion_template
; 2:9F0A ld   b,030h
    ldx #$30
    stx zB0
; 2:9F0C jp   fire_timer_reload
    jmp z_fire_timer_reload
z_objA_upd_09:
; 2:9F1F call scroll_follow_y
    jsr z_scroll_follow_y
; 2:9F22 ld   b,030h
    ldx #$30
    stx zB0
; 2:9F24 call fire_timer_tick
    jsr z_fire_timer_tick
; 2:9F27 ld   a,(ix+001h)
    ldy #$01
    lda (zIX),y
; 2:9F2A dec  a
    dec a
; 2:9F2B jr   z,L_9F5D
    beq z_L_9F5D
; 2:9F2D dec  a
    dec a
; 2:9F2E jp   z,L_9F70
    beq z_L_9F70
; 2:9F31 jp   p,L_9F8B
    bmi *+5
    jmp z_L_9F8B
; 2:9F34 dec  (ix+011h)
    ldy #$11
    lda (zIX),y
    dec a
    sta (zIX),y
; 2:9F37 ret  nz
    beq r572
    rts
r572:
; 2:9F38 inc  (ix+001h)
    ldy #$01
    lda (zIX),y
    inc a
    sta (zIX),y
; 2:9F3B ld   (ix+006h),001h
    ldy #$06
    lda #$01
    sta (zIX),y
; 2:9F3F ld   hl,objA09_turn_param
    ldx #<(d_objA09_turn_param)
    stx zL0
    ldx #>(d_objA09_turn_param)
    stx zH0
; 2:9F42 call obj_load_motion_template
    jsr z_obj_load_motion_template
; 2:9F45 call cmp_player_x
    jsr z_cmp_player_x
; 2:9F48 ret  c
    bcc r573
    rts
r573:
; 2:9F49 ld   a,002h
    lda #$02
z_L_9F4B:
; 2:9F4B add  a,(ix+00ah)
    ldy #$0A
    clc
    adc (zIX),y
; 2:9F4E ld   (ix+00ah),a
    sta (zIX),y
; 2:9F51 ret
    rts
z_L_9F5D:
; 2:9F5D dec  (ix+011h)
    ldy #$11
    lda (zIX),y
    dec a
    sta (zIX),y
; 2:9F60 ret  nz
    beq r574
    rts
r574:
; 2:9F61 inc  (ix+001h)
    ldy #$01
    lda (zIX),y
    inc a
    sta (zIX),y
; 2:9F64 dec  (ix+006h)
    ldy #$06
    lda (zIX),y
    dec a
    sta (zIX),y
; 2:9F67 ld   (ix+010h),012h
    ldy #$10
    lda #$12
    sta (zIX),y
; 2:9F6B ld   (ix+011h),005h
    ldy #$11
    lda #$05
    sta (zIX),y
; 2:9F6F ret
    rts
z_L_9F70:
; 2:9F70 dec  (ix+011h)
    ldy #$11
    lda (zIX),y
    dec a
    sta (zIX),y
; 2:9F73 ret  nz
    beq r575
    rts
r575:
; 2:9F74 inc  (ix+001h)
    ldy #$01
    lda (zIX),y
    inc a
    sta (zIX),y
; 2:9F77 inc  (ix+006h)
    ldy #$06
    lda (zIX),y
    inc a
    sta (zIX),y
; 2:9F7A ld   hl,objA09_turn_param
    ldx #<(d_objA09_turn_param)
    stx zL0
    ldx #>(d_objA09_turn_param)
    stx zH0
; 2:9F7D call obj_load_motion_template
    jsr z_obj_load_motion_template
; 2:9F80 call neg_vx
    jsr z_neg_vx
; 2:9F83 call cmp_player_x
    jsr z_cmp_player_x
; 2:9F86 ret  nc
    bcs r576
    rts
r576:
; 2:9F87 ld   a,0feh
    lda #$FE
; 2:9F89 jr   L_9F4B
    bra z_L_9F4B
z_L_9F8B:
; 2:9F8B dec  (ix+011h)
    ldy #$11
    lda (zIX),y
    dec a
    sta (zIX),y
; 2:9F8E ret  nz
    beq r577
    rts
r577:
; 2:9F8F ld   (ix+001h),000h
    ldy #$01
    cla
    sta (zIX),y
; 2:9F93 dec  (ix+006h)
    ldy #$06
    lda (zIX),y
    dec a
    sta (zIX),y
; 2:9F96 ld   (ix+010h),012h
    ldy #$10
    lda #$12
    sta (zIX),y
; 2:9F9A ld   (ix+011h),005h
    ldy #$11
    lda #$05
    sta (zIX),y
; 2:9F9E ret
    rts
z_objA_init_0A:
; 2:9FF7 call free_if_near_after_column_change
    jsr z_free_if_near_after_column_change
; 2:9FFA ld   hl,objA_box_A05A
    ldx #<(d_objA_box_A05A)
    stx zL0
    ldx #>(d_objA_box_A05A)
    stx zH0
; 2:9FFD call obj_set_hitbox
    jsr z_obj_set_hitbox
; 3:A000 ld   hl,objA_param_A04F
    ldx #<(d_objA_param_A04F)
    stx zL0
    ldx #>(d_objA_param_A04F)
    stx zH0
; 3:A003 call obj_load_motion_template
    jsr z_obj_load_motion_template
; 3:A006 push ix
    ldx zIX+1
    phx
    ldx zIX
    phx
; 3:A008 pop  iy
    plx
    stx zIY
    plx
    stx zIY+1
; 3:A00A ld   (ix+019h),010h
    ldy #$19
    lda #$10
    sta (zIX),y
; 3:A00E ld   (ix+01ah),080h
    ldy #$1A
    lda #$80
    sta (zIX),y
; 3:A012 push ix
    ldx zIX+1
    phx
    ldx zIX
    phx
; 3:A014 pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 3:A015 ld   (g_snake_prev_node),hl
    ldx zL0
    stx $3D17
    ldx zH0
    stx $3D17+1
; 3:A018 ld   (0e810h),hl
    ldx zL0
    stx $3F10
    ldx zH0
    stx $3F10+1
; 3:A01B ld   de,00050h
    ldx #<($0050)
    stx zE0
    stz zD0
; 3:A01E add  hl,de
    clc
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
; 3:A01F ld   b,004h
    ldx #$04
    stx zB0
z_L_A021:
; 3:A021 push bc
    ldx zB0
    phx
    ldx zC0
    phx
; 3:A022 push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 3:A023 ld   e,(iy+003h)
    ldy #$03
    lda (zIY),y
    sta zE0
; 3:A026 ld   d,(iy+005h)
    ldy #$05
    lda (zIY),y
    sta zD0
; 3:A029 ld   c,00bh
    ldx #$0B
    stx zC0
; 3:A02B call object_a_alloc
    jsr z_object_a_alloc
; 3:A02E pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 3:A02F pop  bc
    plx
    stx zC0
    plx
    stx zB0
; 3:A030 ld   a,(g_alloc_ok)
    lda $3D11
; 3:A033 and  a
; 3:A034 jr   z,L_A043
    beq z_L_A043
; 3:A036 push ix
    ldx zIX+1
    phx
    ldx zIX
    phx
; 3:A038 pop  de
    plx
    stx zE0
    plx
    stx zD0
; 3:A039 ld   (hl),e
    sax
    lda zE0
    sta (zHL0)
    sax
; 3:A03A inc  l
    inc zL0
; 3:A03B ld   (hl),d
    sax
    lda zD0
    sta (zHL0)
    sax
; 3:A03C inc  l
    inc zL0
; 3:A03D ld   (g_snake_prev_node),de
    ldx zE0
    stx $3D17
    ldx zD0
    stx $3D17+1
; 3:A041 djnz L_A021
    dec zB0
    bne z_L_A021
z_L_A043:
; 3:A043 ld   (hl),0ffh
    sax
    lda #$FF
    sta (zHL0)
    sax
; 3:A045 ld   hl,(g_snake_prev_node)
    ldx $3D17
    stx zL0
    ldx $3D17+1
    stx zH0
; 3:A048 ld   (iy+017h),l
    ldy #$17
    sax
    lda zL0
    sta (zIY),y
    sax
; 3:A04B ld   (iy+018h),h
    ldy #$18
    sax
    lda zH0
    sta (zIY),y
    sax
; 3:A04E ret
    rts
z_objA_upd_0A:
; 3:A05E call snake_fire_timer_tick
    jsr z_snake_fire_timer_tick
; 3:A061 ld   a,(ix+019h)
    ldy #$19
    lda (zIX),y
; 3:A064 sub  (ix+003h)
    ldy #$03
    sec
    sbc (zIX),y
; 3:A067 ld   h,000h
    stz zH0
; 3:A069 jr   nc,L_A06C
    bcs z_L_A06C
; 3:A06B dec  h
    dec zH0
z_L_A06C:
; 3:A06C ld   l,a
    sta zL0
; 3:A06D add  hl,hl
    asl zL0
    rol zH0
; 3:A06E add  hl,hl
    asl zL0
    rol zH0
; 3:A06F add  hl,hl
    asl zL0
    rol zH0
; 3:A070 add  hl,hl
    asl zL0
    rol zH0
; 3:A071 ld   (ix+00ch),l
    ldy #$0C
    lda zL0
    sta (zIX),y
; 3:A074 ld   (ix+00dh),h
    ldy #$0D
    lda zH0
    sta (zIX),y
; 3:A077 ld   a,(ix+01ah)
    ldy #$1A
    lda (zIX),y
; 3:A07A sub  (ix+005h)
    ldy #$05
    sec
    sbc (zIX),y
; 3:A07D ld   h,000h
    stz zH0
; 3:A07F jr   nc,L_A082
    bcs z_L_A082
; 3:A081 dec  h
    dec zH0
z_L_A082:
; 3:A082 ld   l,a
    sta zL0
; 3:A083 ld   (ix+00eh),l
    ldy #$0E
    lda zL0
    sta (zIX),y
; 3:A086 ld   (ix+00fh),h
    ldy #$0F
    lda zH0
    sta (zIX),y
; 3:A089 ld   a,(g_scroll_delta)
    lda $2488
; 3:A08C and  a
; 3:A08D ret  z
    bne r578
    rts
r578:
; 3:A08E inc  (ix+003h)
    ldy #$03
    lda (zIX),y
    inc a
    sta (zIX),y
; 3:A091 inc  (ix+019h)
    ldy #$19
    lda (zIX),y
    inc a
    sta (zIX),y
; 3:A094 ret
    rts
z_objA_init_0B:
; 3:A095 ld   hl,objA_box_A05A
    ldx #<(d_objA_box_A05A)
    stx zL0
    ldx #>(d_objA_box_A05A)
    stx zH0
; 3:A098 call obj_set_hitbox
    jsr z_obj_set_hitbox
; 3:A09B ld   hl,(g_snake_prev_node)
    ldx $3D17
    stx zL0
    ldx $3D17+1
    stx zH0
; 3:A09E ld   (ix+017h),l
    ldy #$17
    lda zL0
    sta (zIX),y
; 3:A0A1 ld   (ix+018h),h
    ldy #$18
    lda zH0
    sta (zIX),y
; 3:A0A4 xor  a
    cla
; 3:A0A5 ld   (ix+019h),a
    ldy #$19
    sta (zIX),y
; 3:A0A8 ld   (ix+006h),a
    ldy #$06
    sta (zIX),y
; 3:A0AB ld   (ix+010h),014h
    ldy #$10
    sax
    lda #$14
    sta (zIX),y
    sax
; 3:A0AF ld   (ix+011h),040h
    ldy #$11
    sax
    lda #$40
    sta (zIX),y
    sax
; 3:A0B3 ld   hl,(0e810h)
    ldx $3F10
    stx zL0
    ldx $3F10+1
    stx zH0
; 3:A0B6 ld   (ix+01ah),l
    ldy #$1A
    sax
    lda zL0
    sta (zIX),y
    sax
; 3:A0B9 ld   (ix+01bh),h
    ldy #$1B
    sax
    lda zH0
    sta (zIX),y
    sax
; 3:A0BC push ix
    ldx zIX+1
    phx
    ldx zIX
    phx
; 3:A0BE pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 3:A0BF ld   de,00040h
    ldx #<($0040)
    stx zE0
    stz zD0
; 3:A0C2 add  hl,de
    clc
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
; 3:A0C3 ld   e,(ix+003h)
    ldy #$03
    sax
    lda (zIX),y
    sta zE0
    sax
; 3:A0C6 ld   d,(ix+005h)
    ldy #$05
    sax
    lda (zIX),y
    sta zD0
    sax
; 3:A0C9 ld   b,008h
    ldx #$08
    stx zB0
z_L_A0CB:
; 3:A0CB ld   (hl),e
    sax
    lda zE0
    sta (zHL0)
    sax
; 3:A0CC inc  l
    inc zL0
; 3:A0CD ld   (hl),d
    sax
    lda zD0
    sta (zHL0)
    sax
; 3:A0CE inc  l
    inc zL0
; 3:A0CF djnz L_A0CB
    dec zB0
    bne z_L_A0CB
; 3:A0D1 ret
    rts
z_objA_upd_0B:
; 3:A0D2 call snake_fire_timer_tick
    jsr z_snake_fire_timer_tick
; 3:A0D5 ld   l,(ix+017h)
    ldy #$17
    lda (zIX),y
    sta zL0
; 3:A0D8 ld   h,(ix+018h)
    ldy #$18
    lda (zIX),y
    sta zH0
; 3:A0DB inc  l
    inc zL0
; 3:A0DC inc  l
    inc zL0
; 3:A0DD inc  l
    inc zL0
; 3:A0DE ld   e,(hl)
    lda (zHL0)
    sta zE0
; 3:A0DF inc  l
    inc zL0
; 3:A0E0 inc  l
    inc zL0
; 3:A0E1 ld   d,(hl)
    lda (zHL0)
    sta zD0
; 3:A0E2 push ix
    ldx zIX+1
    phx
    ldx zIX
    phx
; 3:A0E4 pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 3:A0E5 ld   bc,00040h
    ldx #<($0040)
    stx zC0
    stz zB0
; 3:A0E8 add  hl,bc
    clc
    lda zL0
    adc zC0
    sta zL0
    lda zH0
    adc zB0
    sta zH0
; 3:A0E9 ld   a,(ix+019h)
    ldy #$19
    lda (zIX),y
; 3:A0EC inc  (ix+019h)
    sax
    lda (zIX),y
    inc a
    sta (zIX),y
    sax
; 3:A0EF and  007h
    and #$07
; 3:A0F1 add  a,a
    asl a
; 3:A0F2 call add_hl_a
    jsr z_add_hl_a
; 3:A0F5 ld   a,(hl)
    lda (zHL0)
; 3:A0F6 ld   (ix+003h),a
    ldy #$03
    sta (zIX),y
; 3:A0F9 ld   (hl),e
    lda zE0
    sta (zHL0)
; 3:A0FA inc  l
    inc zL0
; 3:A0FB ld   a,(hl)
    lda (zHL0)
; 3:A0FC ld   (ix+005h),a
    ldy #$05
    sta (zIX),y
; 3:A0FF ld   (hl),d
    lda zD0
    sta (zHL0)
; 3:A100 ret
    rts
z_objA_init_0C:
; 3:A118 call free_if_near_after_column_change
    jsr z_free_if_near_after_column_change
; 3:A11B ld   hl,objA0C_box
    ldx #<(d_objA0C_box)
    stx zL0
    ldx #>(d_objA0C_box)
    stx zH0
; 3:A11E call obj_set_hitbox
    jsr z_obj_set_hitbox
; 3:A121 ld   (ix+006h),000h
    ldy #$06
    cla
    sta (zIX),y
; 3:A125 ld   hl,objA0C_param
    ldx #<(d_objA0C_param)
    stx zL0
    ldx #>(d_objA0C_param)
    stx zH0
; 3:A128 jp   obj_load_motion_template
    jmp z_obj_load_motion_template
z_objA_upd_0C:
; 3:A13A call scroll_follow_y
    jsr z_scroll_follow_y
; 3:A13D ld   a,(ix+001h)
    ldy #$01
    lda (zIX),y
; 3:A140 call jump_inline_table
    asl a
    tax
    jmp (t_3_A140,x)
z_jumper_st6_rechoose_jump:
; 3:A151 dec  (ix+011h)
    ldy #$11
    lda (zIX),y
    dec a
    sta (zIX),y
; 3:A154 jp   m,L_A158
    bmi z_L_A158
; 3:A157 ret  nz
    beq r579
    rts
r579:
z_L_A158:
; 3:A158 ld   a,(g_player_y)
    lda $260B
; 3:A15B sub  (ix+003h)
    ldy #$03
    sec
    sbc (zIX),y
; 3:A15E jr   nc,L_A162
    bcs z_L_A162
; 3:A160 neg
    eor #$FF
    inc a
z_L_A162:
; 3:A162 ld   c,a
    sta zC0
; 3:A163 ld   a,(g_player_x)
    lda $2609
; 3:A166 sub  (ix+005h)
    ldy #$05
    sec
    sbc (zIX),y
; 3:A169 jr   nc,L_A16D
    bcs z_L_A16D
; 3:A16B neg
    eor #$FF
    inc a
z_L_A16D:
; 3:A16D cp   c
    cmp zC0
; 3:A16E jr   nc,L_A191
    bcs z_L_A191
; 3:A170 jr   L_A1AF
    bra z_L_A1AF
z_jumper_st0_wait:
; 3:A172 dec  (ix+011h)
    ldy #$11
    lda (zIX),y
    dec a
    sta (zIX),y
; 3:A175 ret  nz
    beq r580
    rts
r580:
; 3:A176 inc  (ix+001h)
    ldy #$01
    lda (zIX),y
    inc a
    sta (zIX),y
; 3:A179 ret
    rts
z_jumper_choose_dir:
; 3:A17A ld   a,(g_player_x)
    lda $2609
; 3:A17D sub  (ix+005h)
    ldy #$05
    sec
    sbc (zIX),y
; 3:A180 add  a,010h
    clc
    adc #$10
; 3:A182 cp   020h
    cmp #$20
; 3:A184 jr   c,L_A1AF
    bcc z_L_A1AF
; 3:A186 ld   a,(g_player_y)
    lda $260B
; 3:A189 sub  (ix+003h)
    ldy #$03
    sec
    sbc (zIX),y
; 3:A18C add  a,010h
    clc
    adc #$10
; 3:A18E cp   020h
    cmp #$20
; 3:A190 ret  nc
    bcc r581
    rts
r581:
z_L_A191:
; 3:A191 ld   a,(g_player_x)
    lda $2609
; 3:A194 sub  (ix+005h)
    ldy #$05
    sec
    sbc (zIX),y
; 3:A197 jr   c,L_A1A4
    bcc z_L_A1A4
; 3:A199 ld   hl,02000h
    stz zL0
    ldx #>($2000)
    stx zH0
; 3:A19C call jumper_probe_landing
    jsr z_jumper_probe_landing
; 3:A19F ret  c
    bcc r582
    rts
r582:
; 3:A1A0 ld   c,005h
    ldx #$05
    stx zC0
; 3:A1A2 jr   jumper_set_state
    bra z_jumper_set_state
z_L_A1A4:
; 3:A1A4 ld   hl,0e000h
    ldx #<($E000)
    stx zL0
    ldx #>($E000)
    stx zH0
; 3:A1A7 call jumper_probe_landing
    jsr z_jumper_probe_landing
; 3:A1AA ret  c
    bcc r583
    rts
r583:
; 3:A1AB ld   c,004h
    ldx #$04
    stx zC0
; 3:A1AD jr   jumper_set_state
    bra z_jumper_set_state
z_L_A1AF:
; 3:A1AF ld   a,(g_player_y)
    lda $260B
; 3:A1B2 sub  (ix+003h)
    ldy #$03
    sec
    sbc (zIX),y
; 3:A1B5 jr   c,L_A1C2
    bcc z_L_A1C2
; 3:A1B7 ld   hl,00020h
    ldx #<($0020)
    stx zL0
    stz zH0
; 3:A1BA call jumper_probe_landing
    jsr z_jumper_probe_landing
; 3:A1BD ret  c
    bcc r584
    rts
r584:
; 3:A1BE ld   c,003h
    ldx #$03
    stx zC0
; 3:A1C0 jr   jumper_set_state
    bra z_jumper_set_state
z_L_A1C2:
; 3:A1C2 ld   hl,000e0h
    ldx #<($00E0)
    stx zL0
    stz zH0
; 3:A1C5 call jumper_probe_landing
    jsr z_jumper_probe_landing
; 3:A1C8 ret  c
    bcc r585
    rts
r585:
; 3:A1C9 ld   c,002h
    ldx #$02
    stx zC0
z_jumper_set_state:
; 3:A1CB ld   (ix+001h),c
    ldy #$01
    lda zC0
    sta (zIX),y
; 3:A1CE xor  a
    cla
; 3:A1CF ld   (ix+011h),a
    ldy #$11
    sta (zIX),y
; 3:A1D2 ld   (ix+017h),a
    ldy #$17
    sta (zIX),y
; 3:A1D5 ld   (ix+018h),a
    ldy #$18
    sta (zIX),y
; 3:A1D8 ret
    rts
z_hopper_short_jump_down:
; 3:A1EE ld   hl,tbl_jump_arc_8c
    ldx #<(d_tbl_jump_arc_8c)
    stx zL0
    ldx #>(d_tbl_jump_arc_8c)
    stx zH0
; 3:A1F1 jr   L_A1F6
    bra z_L_A1F6
z_hopper_short_jump_up:
; 3:A1F3 ld   hl,tbl_jump_arc_8b
    ldx #<(d_tbl_jump_arc_8b)
    stx zL0
    ldx #>(d_tbl_jump_arc_8b)
    stx zH0
z_L_A1F6:
; 3:A1F6 ld   c,001h
    ldx #$01
    stx zC0
; 3:A1F8 ld   a,(ix+017h)
    ldy #$17
    lda (zIX),y
; 3:A1FB cp   008h
    cmp #$08
; 3:A1FD jr   z,L_A241
    beq z_L_A241
; 3:A1FF jr   L_A22E
    bra z_L_A22E
z_hopper_long_jump_up:
; 3:A201 ld   hl,tbl_jump_arc_32b
    ldx #<(d_tbl_jump_arc_32b)
    stx zL0
    ldx #>(d_tbl_jump_arc_32b)
    stx zH0
; 3:A204 ld   b,020h
    ldx #$20
    stx zB0
; 3:A206 jr   L_A20D
    bra z_L_A20D
z_jumper_jump_up:
; 3:A208 ld   hl,tbl_jump_arc_22b
    ldx #<(d_tbl_jump_arc_22b)
    stx zL0
    ldx #>(d_tbl_jump_arc_22b)
    stx zH0
; 3:A20B ld   b,016h
    ldx #$16
    stx zB0
z_L_A20D:
; 3:A20D ld   c,001h
    ldx #$01
    stx zC0
; 3:A20F ld   a,(ix+017h)
    ldy #$17
    lda (zIX),y
; 3:A212 cp   b
    cmp zB0
; 3:A213 jr   z,L_A241
    beq z_L_A241
; 3:A215 jr   L_A22E
    bra z_L_A22E
z_hopper_long_jump_down:
; 3:A217 ld   hl,tbl_jump_arc_32b
    ldx #<(d_tbl_jump_arc_32b)
    stx zL0
    ldx #>(d_tbl_jump_arc_32b)
    stx zH0
; 3:A21A ld   b,020h
    ldx #$20
    stx zB0
; 3:A21C jr   L_A223
    bra z_L_A223
z_jumper_jump_down:
; 3:A21E ld   hl,tbl_jump_arc_22b
    ldx #<(d_tbl_jump_arc_22b)
    stx zL0
    ldx #>(d_tbl_jump_arc_22b)
    stx zH0
; 3:A221 ld   b,016h
    ldx #$16
    stx zB0
z_L_A223:
; 3:A223 ld   c,000h
    stz zC0
; 3:A225 ld   a,(ix+017h)
    ldy #$17
    lda (zIX),y
; 3:A228 cp   b
    cmp zB0
; 3:A229 jr   z,L_A241
    beq z_L_A241
; 3:A22B sub  b
    sec
    sbc zB0
; 3:A22C neg
    eor #$FF
    inc a
z_L_A22E:
; 3:A22E inc  (ix+017h)
    ldy #$17
    sax
    lda (zIX),y
    inc a
    sta (zIX),y
    sax
; 3:A231 call add_hl_a
    jsr z_add_hl_a
; 3:A234 ld   a,(hl)
    lda (zHL0)
; 3:A235 dec  c
    dec zC0
; 3:A236 jr   z,L_A23A
    beq z_L_A23A
; 3:A238 neg
    eor #$FF
    inc a
z_L_A23A:
; 3:A23A add  a,(ix+003h)
    ldy #$03
    clc
    adc (zIX),y
; 3:A23D ld   (ix+003h),a
    sta (zIX),y
; 3:A240 ret
    rts
z_L_A241:
; 3:A241 ld   (ix+001h),006h
    ldy #$01
    lda #$06
    sta (zIX),y
; 3:A245 ld   (ix+018h),001h
    ldy #$18
    lda #$01
    sta (zIX),y
; 3:A249 ld   (ix+011h),004h
    ldy #$11
    lda #$04
    sta (zIX),y
; 3:A24D ret
    rts
z_hopper_long_jump_left:
; 3:A24E ld   de,0fd00h
    ldx #<($FD00)
    stx zE0
    ldx #>($FD00)
    stx zD0
z_L_A251:
; 3:A251 call obj_add_de_to_x
    jsr z_obj_add_de_to_x
; 3:A254 ld   c,020h
    ldx #$20
    stx zC0
; 3:A256 ld   hl,tbl_jump_arc_32
    ldx #<(d_tbl_jump_arc_32)
    stx zL0
    ldx #>(d_tbl_jump_arc_32)
    stx zH0
; 3:A259 jr   L_A266
    bra z_L_A266
z_jumper_jump_left:
; 3:A25B ld   de,0fd80h
    ldx #<($FD80)
    stx zE0
    ldx #>($FD80)
    stx zD0
z_L_A25E:
; 3:A25E call obj_add_de_to_x
    jsr z_obj_add_de_to_x
; 3:A261 ld   c,016h
    ldx #$16
    stx zC0
; 3:A263 ld   hl,tbl_jump_arc_22
    ldx #<(d_tbl_jump_arc_22)
    stx zL0
    ldx #>(d_tbl_jump_arc_22)
    stx zH0
z_L_A266:
; 3:A266 ld   a,(ix+017h)
    ldy #$17
    lda (zIX),y
; 3:A269 inc  (ix+017h)
    sax
    lda (zIX),y
    inc a
    sta (zIX),y
    sax
; 3:A26C cp   c
    cmp zC0
; 3:A26D jr   z,L_A241
    beq z_L_A241
; 3:A26F call add_hl_a
    jsr z_add_hl_a
; 3:A272 ld   a,(hl)
    lda (zHL0)
; 3:A273 jr   L_A23A
    bra z_L_A23A
z_hopper_short_jump_left:
; 3:A275 dec  (ix+005h)
    ldy #$05
    lda (zIX),y
    dec a
    sta (zIX),y
z_L_A278:
; 3:A278 ld   c,008h
    ldx #$08
    stx zC0
; 3:A27A ld   hl,tbl_jump_arc_8
    ldx #<(d_tbl_jump_arc_8)
    stx zL0
    ldx #>(d_tbl_jump_arc_8)
    stx zH0
; 3:A27D jr   L_A266
    bra z_L_A266
z_hopper_short_jump_right:
; 3:A27F inc  (ix+005h)
    ldy #$05
    lda (zIX),y
    inc a
    sta (zIX),y
; 3:A282 jr   L_A278
    bra z_L_A278
z_hopper_long_jump_right:
; 3:A284 ld   de,00300h
    stz zE0
    ldx #>($0300)
    stx zD0
; 3:A287 jr   L_A251
    bra z_L_A251
z_jumper_jump_right:
; 3:A289 ld   de,00280h
    ldx #<($0280)
    stx zE0
    ldx #>($0280)
    stx zD0
; 3:A28C jr   L_A25E
    bra z_L_A25E
z_objA_init_0D:
; 3:A31E ld   bc,02020h
    ldx #<($2020)
    stx zC0
    ldx #>($2020)
    stx zB0
; 3:A321 call free_if_within_bc
    jsr z_free_if_within_bc
; 3:A324 ld   hl,objA0D_box
    ldx #<(d_objA0D_box)
    stx zL0
    ldx #>(d_objA0D_box)
    stx zH0
; 3:A327 call obj_set_hitbox
    jsr z_obj_set_hitbox
; 3:A32A ld   (ix+010h),019h
    ldy #$10
    sax
    lda #$19
    sta (zIX),y
    sax
; 3:A32E ld   (ix+011h),008h
    ldy #$11
    sax
    lda #$08
    sta (zIX),y
    sax
; 3:A332 ld   de,00000h
    stz zE0
    stz zD0
; 3:A335 ld   (ix+017h),d
    ldy #$17
    sax
    lda zD0
    sta (zIX),y
    sax
; 3:A338 call set_vy
    jsr z_set_vy
; 3:A33B jp   set_vx
    jmp z_set_vx
z_objA_upd_0D:
; 3:A342 ld   a,(ix+001h)
    ldy #$01
    lda (zIX),y
; 3:A345 dec  a
    dec a
; 3:A346 jr   z,L_A36F
    beq z_L_A36F
; 3:A348 ret  p
    bmi r586
    rts
r586:
; 3:A349 ld   (ix+074h),003h
    ldy #$74
    lda #$03
    sta (zIX),y
; 3:A34D call scroll_follow_y
    jsr z_scroll_follow_y
; 3:A350 dec  (ix+011h)
    ldy #$11
    lda (zIX),y
    dec a
    sta (zIX),y
; 3:A353 ret  nz
    beq r587
    rts
r587:
; 3:A354 bit  0,(ix+017h)
    ldy #$17
    lda (zIX),y
    and #$01
; 3:A358 jr   nz,L_A362
    bne z_L_A362
; 3:A35A inc  (ix+017h)
    lda (zIX),y
    inc a
    sta (zIX),y
; 3:A35D ld   bc,01808h
    ldx #<($1808)
    stx zC0
    ldx #>($1808)
    stx zB0
; 3:A360 jr   L_A368
    bra z_L_A368
z_L_A362:
; 3:A362 inc  (ix+001h)
    ldy #$01
    lda (zIX),y
    inc a
    sta (zIX),y
; 3:A365 ld   bc,01710h
    ldx #<($1710)
    stx zC0
    ldx #>($1710)
    stx zB0
z_L_A368:
; 3:A368 ld   (ix+010h),b
    ldy #$10
    lda zB0
    sta (zIX),y
; 3:A36B ld   (ix+011h),c
    ldy #$11
    lda zC0
    sta (zIX),y
; 3:A36E ret
    rts
z_L_A36F:
; 3:A36F ld   (ix+074h),000h
    ldy #$74
    cla
    sta (zIX),y
; 3:A373 call scroll_follow_y
    jsr z_scroll_follow_y
; 3:A376 dec  (ix+011h)
    ldy #$11
    lda (zIX),y
    dec a
    sta (zIX),y
; 3:A379 ret  nz
    beq r588
    rts
r588:
; 3:A37A inc  (ix+001h)
    ldy #$01
    lda (zIX),y
    inc a
    sta (zIX),y
; 3:A37D ld   a,0a0h
    lda #$A0
; 3:A37F jp   aim_velocity_at_player
    jmp z_aim_velocity_at_player
z_objA_init_0E:
; 3:A382 ld   hl,objA0E_box
    ldx #<(d_objA0E_box)
    stx zL0
    ldx #>(d_objA0E_box)
    stx zH0
; 3:A385 call obj_set_hitbox
    jsr z_obj_set_hitbox
; 3:A388 bit  7,(ix+005h)
    ldy #$05
    lda (zIX),y
    and #$80
; 3:A38C ld   a,000h
    cla
; 3:A38E jr   z,L_A391
    beq z_L_A391
; 3:A390 inc  a
    inc a
z_L_A391:
; 3:A391 ld   (ix+017h),a
    ldy #$17
    sta (zIX),y
; 3:A394 ld   b,030h
    ldx #$30
    stx zB0
; 3:A396 call fire_timer_reload
    jsr z_fire_timer_reload
; 3:A399 ld   hl,objA0E_param
    ldx #<(d_objA0E_param)
    stx zL0
    ldx #>(d_objA0E_param)
    stx zH0
; 3:A39C jp   obj_load_motion_template
    jmp z_obj_load_motion_template
z_objA_upd_0E:
; 3:A3AE ld   bc,01a08h
    ldx #<($1A08)
    stx zC0
    ldx #>($1A08)
    stx zB0
; 3:A3B1 call anim_two_frames
    jsr z_anim_two_frames
; 3:A3B4 ld   b,030h
    ldx #$30
    stx zB0
; 3:A3B6 call fire_timer_tick
    jsr z_fire_timer_tick
; 3:A3B9 ld   a,(ix+001h)
    ldy #$01
    lda (zIX),y
; 3:A3BC dec  a
    dec a
; 3:A3BD jr   z,L_A3EA
    beq z_L_A3EA
; 3:A3BF ret  p
    bmi r589
    rts
r589:
; 3:A3C0 dec  (ix+011h)
    ldy #$11
    lda (zIX),y
    dec a
    sta (zIX),y
; 3:A3C3 ret  nz
    beq r590
    rts
r590:
; 3:A3C4 inc  (ix+001h)
    ldy #$01
    lda (zIX),y
    inc a
    sta (zIX),y
; 3:A3C7 ld   (ix+006h),000h
    ldy #$06
    cla
    sta (zIX),y
; 3:A3CB ld   (ix+011h),030h
    ldy #$11
    lda #$30
    sta (zIX),y
; 3:A3CF ld   (ix+018h),080h
    ldy #$18
    lda #$80
    sta (zIX),y
; 3:A3D3 ld   a,(ix+003h)
    ldy #$03
    lda (zIX),y
; 3:A3D6 ld   (ix+01ah),a
    ldy #$1A
    sta (zIX),y
; 3:A3D9 bit  0,(ix+017h)
    ldy #$17
    lda (zIX),y
    and #$01
; 3:A3DD ld   a,040h
    php
    lda #$40
    plp
; 3:A3DF jr   z,L_A3E3
    beq z_L_A3E3
; 3:A3E1 ld   a,0c0h
    lda #$C0
z_L_A3E3:
; 3:A3E3 add  a,(ix+005h)
    ldy #$05
    clc
    adc (zIX),y
; 3:A3E6 ld   (ix+01bh),a
    ldy #$1B
    sta (zIX),y
; 3:A3E9 ret
    rts
z_L_A3EA:
; 3:A3EA call orbit_position
    jsr z_orbit_position
; 3:A3ED ld   a,(g_play_frame_counter)
    lda $25B0
; 3:A3F0 and  003h
    and #$03
; 3:A3F2 ret  nz
    beq r591
    rts
r591:
; 3:A3F3 dec  (ix+011h)
    ldy #$11
    sax
    lda (zIX),y
    dec a
    sta (zIX),y
    sax
; 3:A3F6 ret  nz
    beq r592
    rts
r592:
; 3:A3F7 inc  (ix+001h)
    ldy #$01
    sax
    lda (zIX),y
    inc a
    sta (zIX),y
    sax
; 3:A3FA ld   (ix+006h),001h
    ldy #$06
    sax
    lda #$01
    sta (zIX),y
    sax
; 3:A3FE ld   de,00000h
    stz zE0
    stz zD0
; 3:A401 call set_vx
    jsr z_set_vx
; 3:A404 ld   de,0fc00h
    ldx #<($FC00)
    stx zE0
    ldx #>($FC00)
    stx zD0
; 3:A407 jp   set_vy
    jmp z_set_vy
z_objA_init_0F:
; 3:A457 call free_if_near_after_column_change
    jsr z_free_if_near_after_column_change
; 3:A45A ld   hl,objA0F_box
    ldx #<(d_objA0F_box)
    stx zL0
    ldx #>(d_objA0F_box)
    stx zH0
; 3:A45D call obj_set_hitbox
    jsr z_obj_set_hitbox
; 3:A460 call obj_a0f_reload_fire_timer
    jsr z_obj_a0f_reload_fire_timer
; 3:A463 ld   hl,objA0F_param
    ldx #<(d_objA0F_param)
    stx zL0
    ldx #>(d_objA0F_param)
    stx zH0
; 3:A466 jp   obj_load_motion_template
    jmp z_obj_load_motion_template
z_objA_upd_0F:
; 3:A485 call obj_a0f_fire_tick
    jsr z_obj_a0f_fire_tick
; 3:A488 call obj_a0f_set_shape_by_state
    jsr z_obj_a0f_set_shape_by_state
; 3:A48B call obj_a0f_update_hitbox_kind
    jsr z_obj_a0f_update_hitbox_kind
; 3:A48E ld a,(ix+001h)
    ldy #$01
    lda (zIX),y
; 3:A48E cp 002h
    cmp #$02
; 3:A48E jr c,P_A499
    bcc z_P_A499
; 3:A48E call P_A499
    jsr z_P_A499
; 3:A48E jp hopper_land_reset_state
    bra z_hopper_land_reset_state
z_P_A499:
; 3:A48E nop
; 3:A499 call jump_inline_table
    asl a
    tax
    jmp (t_3_A499,x)
z_hopper_land_reset_state:
; 3:A4ED ld   a,(ix+018h)
    ldy #$18
    lda (zIX),y
; 3:A4F0 and  a
; 3:A4F1 ret  z
    bne r593
    rts
r593:
; 3:A4F2 ld   (ix+001h),000h
    ldy #$01
    cla
    sta (zIX),y
; 3:A4F6 ld   (ix+011h),004h
    ldy #$11
    lda #$04
    sta (zIX),y
; 3:A4FA ret
    rts
z_hopper_choose_dir:
; 3:A4FB ld   bc,00000h
; 3:A4FE ld   a,(g_player_y)
    lda $260B
; 3:A501 sub  (ix+003h)
    ldy #$03
    sec
    sbc (zIX),y
; 3:A504 jr   nc,L_A508
    bcs z_L_A508
; 3:A506 neg
    eor #$FF
    inc a
z_L_A508:
; 3:A508 ld   e,a
    sta zE0
; 3:A509 ld   a,(g_player_x)
    lda $2609
; 3:A50C sub  (ix+005h)
    ldy #$05
    sec
    sbc (zIX),y
; 3:A50F jr   nc,L_A513
    bcs z_L_A513
; 3:A511 neg
    eor #$FF
    inc a
z_L_A513:
; 3:A513 cp   e
    cmp zE0
; 3:A514 jr   c,L_A520
    bcc z_L_A520
; 3:A516 call hopper_try_horizontal
    jsr z_hopper_try_horizontal
; 3:A519 ret  nc
    bcs r594
    rts
r594:
; 3:A51A call hopper_try_vertical_toward_player
    jsr z_hopper_try_vertical_toward_player
; 3:A51D ret  nc
    bcs r595
    rts
r595:
; 3:A51E jr   L_A566
    bra z_L_A566
z_L_A520:
; 3:A520 call hopper_try_vertical_toward_player
    jsr z_hopper_try_vertical_toward_player
; 3:A523 ret  nc
    bcs r596
    rts
r596:
; 3:A524 call hopper_try_horizontal
    jsr z_hopper_try_horizontal
; 3:A527 ret  nc
    bcs r597
    rts
r597:
; 3:A528 jr   L_A566
    bra z_L_A566
z_L_A566:
; 3:A566 ld   a,r
    jsr r_reg
; 3:A568 and  00ch
    and #$0C
; 3:A56A ld   hl,tbl_hopper_dir_order
    ldx #<(d_tbl_hopper_dir_order)
    stx zL0
    ldx #>(d_tbl_hopper_dir_order)
    stx zH0
; 3:A56D call add_hl_a
    jsr z_add_hl_a
; 3:A570 ld   b,004h
    ldx #$04
    stx zB0
z_L_A572:
; 3:A572 push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 3:A573 push bc
    ldx zB0
    phx
    ldx zC0
    phx
; 3:A574 ld   a,(hl)
    lda (zHL0)
; 3:A575 call hopper_try_dir
    jsr z_hopper_try_dir
; 3:A578 pop  bc
    plx
    stx zC0
    plx
    stx zB0
; 3:A579 pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 3:A57A jr   nc,L_A588
    bcc z_L_A588
; 3:A57C inc  hl
    inc zL0
    bne m598
    inc zH0
m598:
; 3:A57D djnz L_A572
    dec zB0
    bne z_L_A572
; 3:A57F ld   (ix+001h),000h
    ldy #$01
    cla
    sta (zIX),y
; 3:A583 ld   (ix+011h),008h
    ldy #$11
    lda #$08
    sta (zIX),y
; 3:A587 ret
    rts
z_L_A588:
; 3:A588 ld   c,(hl)
    sax
    lda (zHL0)
    sta zC0
    sax
; 3:A589 inc  c
    inc zC0
; 3:A58A inc  c
    inc zC0
; 3:A58B jr   L_A55F
    jmp z_L_A55F
z_objA_init_10:
; 3:A5FB ld   hl,objA10_box
    ldx #<(d_objA10_box)
    stx zL0
    ldx #>(d_objA10_box)
    stx zH0
; 3:A5FE call obj_set_hitbox_kind3
    jsr z_obj_set_hitbox_kind3
; 3:A601 ld   (ix+006h),000h
    ldy #$06
    cla
    sta (zIX),y
; 3:A605 ld   a,(ix+015h)
; 3:A608 ld   (ix+015h),000h
    ldy #$15
    cla
    sta (zIX),y
z_turret10_enter_hidden:
; 3:A60C xor  a
    cla
; 3:A60D ld   (ix+010h),021h
    ldy #$10
    sax
    lda #$21
    sta (zIX),y
    sax
; 3:A611 ld   (ix+014h),a
    ldy #$14
    sta (zIX),y
; 3:A614 ld   (ix+017h),001h
    ldy #$17
    sax
    lda #$01
    sta (zIX),y
    sax
; 3:A618 ld   (ix+025h),a
    ldy #$25
    sta (zIX),y
; 3:A61B ld   (ix+02ah),a
    ldy #$2A
    sta (zIX),y
; 3:A61E ld   (ix+074h),003h
    ldy #$74
    sax
    lda #$03
    sta (zIX),y
    sax
; 3:A622 ld   (ix+011h),01eh
    ldy #$11
    sax
    lda #$1E
    sta (zIX),y
    sax
; 3:A626 ret
    rts
z_objA_upd_10:
; 3:A62B call scroll_follow_y
    jsr z_scroll_follow_y
; 3:A62E ld   a,(ix+001h)
    ldy #$01
    lda (zIX),y
; 3:A631 dec  a
    dec a
; 3:A632 jr   z,L_A64D
    beq z_L_A64D
; 3:A634 dec  a
    dec a
; 3:A635 jr   z,L_A665
    beq z_L_A665
; 3:A637 dec  a
    dec a
; 3:A638 jr   z,L_A677
    beq z_L_A677
; 3:A63A jp   p,L_A68A
    bmi *+5
    jmp z_L_A68A
; 3:A63D dec  (ix+011h)
    ldy #$11
    lda (zIX),y
    dec a
    sta (zIX),y
; 3:A640 ret  nz
    beq r599
    rts
r599:
; 3:A641 ld   (ix+014h),001h
    ldy #$14
    lda #$01
    sta (zIX),y
; 3:A645 ld   (ix+011h),004h
    ldy #$11
    lda #$04
    sta (zIX),y
; 3:A649 inc  (ix+001h)
    ldy #$01
    lda (zIX),y
    inc a
    sta (zIX),y
; 3:A64C ret
    rts
z_L_A64D:
; 3:A64D dec  (ix+011h)
    ldy #$11
    lda (zIX),y
    dec a
    sta (zIX),y
; 3:A650 ret  nz
    beq r600
    rts
r600:
; 3:A651 ld   (ix+074h),000h
    ldy #$74
    cla
    sta (zIX),y
; 3:A655 call turret10_set_step_shape
    jsr z_turret10_set_step_shape
; 3:A658 inc  (ix+017h)
    ldy #$17
    lda (zIX),y
    inc a
    sta (zIX),y
; 3:A65B ld   a,(ix+017h)
    lda (zIX),y
; 3:A65E cp   004h
    cmp #$04
; 3:A660 ret  c
    bcs r601
    rts
r601:
; 3:A661 inc  (ix+001h)
    ldy #$01
    lda (zIX),y
    inc a
    sta (zIX),y
; 3:A664 ret
    rts
z_L_A665:
; 3:A665 dec  (ix+011h)
    ldy #$11
    lda (zIX),y
    dec a
    sta (zIX),y
; 3:A668 ret  nz
    beq r602
    rts
r602:
; 3:A669 inc  (ix+001h)
    ldy #$01
    lda (zIX),y
    inc a
    sta (zIX),y
; 3:A66C ld   (ix+011h),008h
    ldy #$11
    lda #$08
    sta (zIX),y
; 3:A670 ld   (ix+017h),002h
    ldy #$17
    lda #$02
    sta (zIX),y
; 3:A674 jp   enemy_fire_at_obj
    jmp z_enemy_fire_at_obj
z_L_A677:
; 3:A677 dec  (ix+011h)
    ldy #$11
    lda (zIX),y
    dec a
    sta (zIX),y
; 3:A67A ret  nz
    beq r603
    rts
r603:
; 3:A67B call turret10_set_step_shape
    jsr z_turret10_set_step_shape
; 3:A67E dec  (ix+017h)
    ldy #$17
    lda (zIX),y
    dec a
    sta (zIX),y
; 3:A681 ret  p
    bmi r604
    rts
r604:
; 3:A682 ld   (ix+074h),003h
    ldy #$74
    lda #$03
    sta (zIX),y
; 3:A686 inc  (ix+001h)
    ldy #$01
    lda (zIX),y
    inc a
    sta (zIX),y
; 3:A689 ret
    rts
z_L_A68A:
; 3:A68A dec  (ix+011h)
    ldy #$11
    lda (zIX),y
    dec a
    sta (zIX),y
; 3:A68D ret  nz
    beq r605
    rts
r605:
; 3:A68E call turret10_enter_hidden
    jsr z_turret10_enter_hidden
; 3:A691 ld   (ix+001h),000h
    ldy #$01
    cla
    sta (zIX),y
; 3:A695 ret
    rts
z_objA_init_11:
; 3:A6B8 call free_if_near_after_column_change
    jsr z_free_if_near_after_column_change
; 3:A6BB ld   hl,objA11_box
    ldx #<(d_objA11_box)
    stx zL0
    ldx #>(d_objA11_box)
    stx zH0
; 3:A6BE call obj_set_hitbox
    jsr z_obj_set_hitbox
; 3:A6C1 ld   hl,objA11_param
    ldx #<(d_objA11_param)
    stx zL0
    ldx #>(d_objA11_param)
    stx zH0
; 3:A6C4 call obj_load_motion_template
    jsr z_obj_load_motion_template
; 3:A6C7 ld   (ix+006h),001h
    ldy #$06
    lda #$01
    sta (zIX),y
; 3:A6CB ld   b,020h
    ldx #$20
    stx zB0
; 3:A6CD jp   fire_timer_reload
    jmp z_fire_timer_reload
z_objA_upd_11:
; 3:A6DF ld   bc,02208h
    ldx #<($2208)
    stx zC0
    ldx #>($2208)
    stx zB0
; 3:A6E2 call anim_two_frames
    jsr z_anim_two_frames
; 3:A6E5 call obj_a11_fire_tick
    jsr z_obj_a11_fire_tick
; 3:A6E8 xor  a
    cla
; 3:A6E9 cp   (ix+006h)
    ldy #$06
    cmp (zIX),y
; 3:A6EC jr   z,L_A6F3
    beq z_L_A6F3
; 3:A6EE cp   (ix+008h)
    ldy #$08
    cmp (zIX),y
; 3:A6F1 jr   nz,L_A6F6
    bne z_L_A6F6
z_L_A6F3:
; 3:A6F3 call scroll_follow_y
    jsr z_scroll_follow_y
z_L_A6F6:
; 3:A6F6 ld   a,(ix+001h)
    ldy #$01
    lda (zIX),y
; 3:A6F9 call jump_inline_table
    asl a
    tax
    jmp (t_3_A6F9,x)
z_wander_st0_initial_wait:
; 3:A702 dec  (ix+011h)
    ldy #$11
    lda (zIX),y
    dec a
    sta (zIX),y
; 3:A705 ret  nz
    beq r606
    rts
r606:
; 3:A706 ld   (ix+011h),020h
    lda #$20
    sta (zIX),y
; 3:A70A ld   (ix+07bh),000h
    ldy #$7B
    cla
    sta (zIX),y
; 3:A70E jr   L_A71D
    bra z_L_A71D
z_wander_st1_choose_dir:
; 3:A710 ld   (ix+006h),000h
    ldy #$06
    cla
    sta (zIX),y
; 3:A714 ld   (ix+011h),020h
    ldy #$11
    lda #$20
    sta (zIX),y
; 3:A718 call wander_choose_dir
    jsr z_wander_choose_dir
; 3:A71B jr   L_A71D
    bra z_L_A71D
z_L_A71D:
; 3:A71D inc  (ix+001h)
    ldy #$01
    lda (zIX),y
    inc a
    sta (zIX),y
; 3:A720 ret
    rts
z_wander_st2_move:
; 3:A740 call wander_step_check_wall
    jsr z_wander_step_check_wall
; 3:A743 jr   c,L_A721
    bcc *+5
    jmp z_L_A721
; 3:A745 dec  (ix+011h)
    ldy #$11
    lda (zIX),y
    dec a
    sta (zIX),y
; 3:A748 jr   z,L_A721
    bne *+5
    jmp z_L_A721
; 3:A74A ret
    rts
z_wander_turn_toward_player_x:
; 3:A75E call cmp_player_x
    jsr z_cmp_player_x
; 3:A761 ret  z
    bne r607
    rts
r607:
; 3:A762 jr   nc,L_A76A
    bcc z_L_A76A
; 3:A764 call wander_set_velocity_left
    jsr z_wander_set_velocity_left
; 3:A767 or   001h
    ora #$01
; 3:A769 ret
    rts
z_L_A76A:
; 3:A76A call wander_set_velocity_right
    jsr z_wander_set_velocity_right
; 3:A76D or   001h
    ora #$01
; 3:A76F ret
    rts
z_wander_turn_toward_player_y:
; 3:A770 call cmp_player_y
    jsr z_cmp_player_y
; 3:A773 ret  z
    bne r608
    rts
r608:
; 3:A774 jr   nc,L_A77C
    bcc z_L_A77C
; 3:A776 call wander_set_velocity_up
    jsr z_wander_set_velocity_up
; 3:A779 or   001h
    ora #$01
; 3:A77B ret
    rts
z_L_A77C:
; 3:A77C call wander_set_velocity_down
    jsr z_wander_set_velocity_down
; 3:A77F or   001h
    ora #$01
; 3:A781 ret
    rts
z_wander_set_velocity_up:
; 3:A79A ld   hl,tbl_wander_velocity
    ldx #<(d_tbl_wander_velocity)
    stx zL0
    ldx #>(d_tbl_wander_velocity)
    stx zH0
; 3:A79D jr   L_A7AC
    bra z_L_A7AC
z_wander_set_velocity_down:
; 3:A79F ld   hl,tbl_wander_velocity_1
    ldx #<(d_tbl_wander_velocity_1)
    stx zL0
    ldx #>(d_tbl_wander_velocity_1)
    stx zH0
; 3:A7A2 jr   L_A7AC
    bra z_L_A7AC
z_wander_set_velocity_right:
; 3:A7A4 ld   hl,tbl_wander_velocity_2
    ldx #<(d_tbl_wander_velocity_2)
    stx zL0
    ldx #>(d_tbl_wander_velocity_2)
    stx zH0
; 3:A7A7 jr   L_A7AC
    bra z_L_A7AC
z_wander_set_velocity_left:
; 3:A7A9 ld   hl,tbl_wander_velocity_3
    ldx #<(d_tbl_wander_velocity_3)
    stx zL0
    ldx #>(d_tbl_wander_velocity_3)
    stx zH0
z_L_A7AC:
; 3:A7AC ld   e,(hl)
    sax
    lda (zHL0)
    sta zE0
    sax
; 3:A7AD inc  hl
    inc zL0
    bne m609
    inc zH0
m609:
; 3:A7AE ld   d,(hl)
    sax
    lda (zHL0)
    sta zD0
    sax
; 3:A7AF inc  hl
    inc zL0
    bne m610
    inc zH0
m610:
; 3:A7B0 push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 3:A7B1 call set_vx
    jsr z_set_vx
; 3:A7B4 pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 3:A7B5 ld   e,(hl)
    sax
    lda (zHL0)
    sta zE0
    sax
; 3:A7B6 inc  hl
    inc zL0
    bne m611
    inc zH0
m611:
; 3:A7B7 ld   d,(hl)
    sax
    lda (zHL0)
    sta zD0
    sax
; 3:A7B8 jp   set_vy
    jmp z_set_vy
z_objA_init_12:
; 3:A802 call obj_a12_init_common
    jsr z_obj_a12_init_common
; 3:A805 ld   a,080h
    lda #$80
; 3:A807 call aim_velocity_at_player
    jsr z_aim_velocity_at_player
; 3:A80A ld   (ix+00bh),000h
    ldy #$0B
    sax
    cla
    sta (zIX),y
    sax
; 3:A80E ld   (ix+010h),024h
    ldy #$10
    sax
    lda #$24
    sta (zIX),y
    sax
; 3:A812 ret
    rts
z_objA_upd_12:
; 3:A813 ld   bc,02404h
    ldx #<($2404)
    stx zC0
    ldx #>($2404)
    stx zB0
; 3:A816 call anim_two_frames
    jsr z_anim_two_frames
; 3:A819 jp   obj_a_high_rank_fire_tick
    bra z_obj_a_high_rank_fire_tick
z_objA_init_14:
; 3:A81C ld   hl,objA14_param
    ldx #<(d_objA14_param)
    stx zL0
    ldx #>(d_objA14_param)
    stx zH0
; 3:A81F call objA_load_tpl_and_column
    jsr z_objA_load_tpl_and_column
; 3:A822 ld   a,(ix+005h)
    ldy #$05
    lda (zIX),y
; 3:A825 sra  a
    cmp #$80
    ror a
; 3:A827 ld   (ix+005h),a
    sta (zIX),y
; 3:A82A cp   080h
    cmp #$80
; 3:A82C ld   de,00220h
    ldx #<($0220)
    stx zE0
    ldx #>($0220)
    stx zD0
; 3:A82F jr   nc,L_A834
    bcc j612
    clc
    bra z_L_A834
j612:
; 3:A831 ld   de,0fde0h
    ldx #<($FDE0)
    stx zE0
    ldx #>($FDE0)
    stx zD0
    sec
z_L_A834:
; 3:A834 jp   set_vx
    jmp z_set_vx
z_objA_upd_14:
; 3:A842 ld   a,(g_snd_ch0_id)
    lda $2212
; 3:A845 or   a
; 3:A846 jr   z,L_A852
    beq z_L_A852
; 3:A848 ld   a,(g_snd_ch3_id)
    lda $2272
; 3:A84B ld   b,a
    sta zB0
; 3:A84C ld   a,00fh
    lda #$0F
; 3:A84E cp   b
    cmp zB0
; 3:A84F call nz,sound_request_filtered
    beq r613
    jsr sound_request_filtered
r613:
z_L_A852:
; 3:A852 ld   bc,02804h
    ldx #<($2804)
    stx zC0
    ldx #>($2804)
    stx zB0
; 3:A855 call anim_two_frames
    jsr z_anim_two_frames
; 3:A858 call obj_a_high_rank_fire_tick
    jsr z_obj_a_high_rank_fire_tick
; 3:A85B call obj_a14_reached_side_edge
    jsr z_obj_a14_reached_side_edge
; 3:A85E ret  nc
    bcs r614
    rts
r614:
; 3:A85F ld   e,(ix+009h)
    ldy #$09
    lda (zIX),y
    sta zE0
; 3:A862 ld   d,(ix+00ah)
    ldy #$0A
    lda (zIX),y
    sta zD0
; 3:A865 call neg_de
    jsr z_neg_de
; 3:A868 jp   set_vx
    jmp z_set_vx
z_obj_a_high_rank_fire_tick:
; 3:A87B ld   a,(g_rank)
    lda $25AA
; 3:A87E cp   00ch
    cmp #$0C
; 3:A880 ret  c
    bcs r615
    rts
r615:
; 3:A881 dec  (ix+017h)
    ldy #$17
    lda (zIX),y
    dec a
    sta (zIX),y
; 3:A884 ret  nz
    beq r616
    rts
r616:
; 3:A885 call obj_a_reload_fire_delay_30
    jsr z_obj_a_reload_fire_delay_30
; 3:A888 jp   enemy_fire_at_obj_not_near
    jmp z_enemy_fire_at_obj_not_near
z_objA_init_13:
; 3:A8D0 call free_if_near_after_column_change
    jsr z_free_if_near_after_column_change
; 3:A8D3 ld   hl,objA13_box
    ldx #<(d_objA13_box)
    stx zL0
    ldx #>(d_objA13_box)
    stx zH0
; 3:A8D6 call obj_set_hitbox
    jsr z_obj_set_hitbox
; 3:A8D9 ld   (ix+010h),026h
    ldy #$10
    lda #$26
    sta (zIX),y
; 3:A8DD ld   hl,g_autospawn_x_idx2
    ldx #<($3D37)
    stx zL0
    ldx #>($3D37)
    stx zH0
; 3:A8E0 inc  (hl)
    lda (zHL0)
    inc a
    sta (zHL0)
; 3:A8E1 ld   a,(hl)
    lda (zHL0)
; 3:A8E2 and  003h
    and #$03
; 3:A8E4 add  a,a
    asl a
; 3:A8E5 ld   hl,tbl_objA13_variant
    ldx #<(d_tbl_objA13_variant)
    stx zL0
    ldx #>(d_tbl_objA13_variant)
    stx zH0
; 3:A8E8 call add_hl_a
    jsr z_add_hl_a
; 3:A8EB ld   a,(hl)
    lda (zHL0)
; 3:A8EC ld   (ix+011h),a
    ldy #$11
    sta (zIX),y
; 3:A8EF inc  hl
    inc zL0
    bne m617
    inc zH0
m617:
; 3:A8F0 ld   c,(hl)
    lda (zHL0)
    sta zC0
; 3:A8F1 inc  hl
    inc zL0
    bne m618
    inc zH0
m618:
; 3:A8F2 ld   b,(hl)
    lda (zHL0)
    sta zB0
; 3:A8F3 ld   a,090h
    lda #$90
; 3:A8F5 jp   aim_velocity_at_point
    jmp z_aim_velocity_at_point
z_objA_upd_13:
; 3:A908 ld   a,(ix+001h)
    ldy #$01
    lda (zIX),y
; 3:A90B dec  a
    dec a
; 3:A90C ret  z
    bne r619
    rts
r619:
; 3:A90D dec  (ix+011h)
    ldy #$11
    lda (zIX),y
    dec a
    sta (zIX),y
; 3:A910 ret  nz
    beq r620
    rts
r620:
; 3:A911 inc  (ix+001h)
    ldy #$01
    lda (zIX),y
    inc a
    sta (zIX),y
; 3:A914 ld   a,090h
    lda #$90
; 3:A916 jp   aim_velocity_at_player
    jmp z_aim_velocity_at_player
z_objA_init_15:
; 3:A925 ld   hl,objA15_box
    ldx #<(d_objA15_box)
    stx zL0
    ldx #>(d_objA15_box)
    stx zH0
; 3:A928 call obj_set_hitbox
    jsr z_obj_set_hitbox
; 3:A92B ld   (ix+006h),000h
    ldy #$06
    cla
    sta (zIX),y
; 3:A92F ld   hl,objA15_param
    ldx #<(d_objA15_param)
    stx zL0
    ldx #>(d_objA15_param)
    stx zH0
; 3:A932 jp   obj_load_motion_template
    jmp z_obj_load_motion_template
z_objA_upd_15:
; 3:A944 call hit_sound
    jsr z_hit_sound
; 3:A947 call scroll_follow_y
    jsr z_scroll_follow_y
; 3:A94A ld   a,(ix+001h)
    ldy #$01
    lda (zIX),y
; 3:A94D dec  a
    dec a
; 3:A94E jr   z,L_A962
    beq z_L_A962
; 3:A950 dec  a
    dec a
; 3:A951 jr   z,L_A97E
    beq z_L_A97E
; 3:A953 ret  p
    bmi r621
    rts
r621:
; 3:A954 call abs_dy_player
    jsr z_abs_dy_player
; 3:A957 cp   030h
    cmp #$30
; 3:A959 ret  nc
    bcc r622
    rts
r622:
; 3:A95A inc  (ix+001h)
    ldy #$01
    lda (zIX),y
    inc a
    sta (zIX),y
; 3:A95D ld   (ix+011h),010h
    ldy #$11
    lda #$10
    sta (zIX),y
; 3:A961 ret
    rts
z_L_A962:
; 3:A962 call obj_a15_shake_x
    jsr z_obj_a15_shake_x
; 3:A965 call abs_dy_player
    jsr z_abs_dy_player
; 3:A968 cp   010h
    cmp #$10
; 3:A96A ret  nc
    bcc r623
    rts
r623:
; 3:A96B call abs_dx_player
    jsr z_abs_dx_player
; 3:A96E cp   040h
    cmp #$40
; 3:A970 ret  nc
    bcc r624
    rts
r624:
; 3:A971 inc  (ix+001h)
    ldy #$01
    lda (zIX),y
    inc a
    sta (zIX),y
; 3:A974 inc  (ix+006h)
    ldy #$06
    lda (zIX),y
    inc a
    sta (zIX),y
; 3:A977 call cmp_player_x
    jsr z_cmp_player_x
; 3:A97A ret  nc
    bcs r625
    rts
r625:
; 3:A97B jp   neg_vx
    jmp z_neg_vx
z_L_A97E:
; 3:A97E ld   bc,02a04h
    ldx #<($2A04)
    stx zC0
    ldx #>($2A04)
    stx zB0
; 3:A981 call anim_two_frames
    jsr z_anim_two_frames
; 3:A984 dec  (ix+011h)
    ldy #$11
    lda (zIX),y
    dec a
    sta (zIX),y
; 3:A987 ret  nz
    beq r626
    rts
r626:
; 3:A988 inc  (ix+001h)
    ldy #$01
    lda (zIX),y
    inc a
    sta (zIX),y
; 3:A98B dec  (ix+006h)
    ldy #$06
    lda (zIX),y
    dec a
    sta (zIX),y
; 3:A98E ret
    rts
z_objA_init_16:
; 3:A9CB ld   hl,objA16_box
    ldx #<(d_objA16_box)
    stx zL0
    ldx #>(d_objA16_box)
    stx zH0
; 3:A9CE call obj_set_hitbox
    jsr z_obj_set_hitbox
; 3:A9D1 ld   (ix+010h),02ch
    ldy #$10
    lda #$2C
    sta (zIX),y
; 3:A9D5 ld   a,090h
    lda #$90
; 3:A9D7 jp   aim_velocity_at_player
    jmp z_aim_velocity_at_player
z_objA_upd_16:
; 3:A9DE ld   bc,02c04h
    ldx #<($2C04)
    stx zC0
    ldx #>($2C04)
    stx zB0
; 3:A9E1 jp   anim_two_frames
    jmp z_anim_two_frames
z_objA_init_17:
; 3:A9EC xor  a
    cla
; 3:A9ED ld   (ix+014h),a
    ldy #$14
    sta (zIX),y
; 3:A9F0 ld   (ix+01ah),a
    ldy #$1A
    sta (zIX),y
; 3:A9F3 ld   (ix+01dh),a
    ldy #$1D
    sta (zIX),y
; 3:A9F6 call objA_init_0C
    jsr z_objA_init_0C
; 3:A9F9 ld   (ix+074h),003h
    ldy #$74
    sax
    lda #$03
    sta (zIX),y
    sax
; 3:A9FD ret
    rts
z_objA_upd_17:
; 3:A9FE call scroll_follow_y
    jsr z_scroll_follow_y
; 3:AA01 ld   a,(ix+001h)
    ldy #$01
    lda (zIX),y
; 3:AA04 call jump_inline_table
    asl a
    tax
    jmp (t_3_AA04,x)
z_objA17_st1_blink_before_jump:
; 3:AA15 ld   a,(ix+01ah)
    ldy #$1A
    lda (zIX),y
; 3:AA18 and  a
; 3:AA19 jr   nz,L_AA3E
    bne z_L_AA3E
; 3:AA1B call jumper_choose_dir
    jsr z_jumper_choose_dir
; 3:AA1E ld   a,(ix+001h)
    ldy #$01
    lda (zIX),y
; 3:AA21 cp   001h
    cmp #$01
; 3:AA23 ret  z
    bne r627
    rts
r627:
; 3:AA24 ld   a,(ix+01dh)
    ldy #$1D
    lda (zIX),y
; 3:AA27 and  a
; 3:AA28 ret  nz
    beq r628
    rts
r628:
; 3:AA29 ld   a,(ix+001h)
    ldy #$01
    lda (zIX),y
; 3:AA2C ld   (ix+01bh),a
    ldy #$1B
    sta (zIX),y
; 3:AA2F ld   (ix+001h),001h
    ldy #$01
    lda #$01
    sta (zIX),y
; 3:AA33 inc  (ix+01ah)
    ldy #$1A
    lda (zIX),y
    inc a
    sta (zIX),y
; 3:AA36 ld   (ix+01ch),010h
    ldy #$1C
    lda #$10
    sta (zIX),y
; 3:AA3A inc  (ix+01dh)
    ldy #$1D
    lda (zIX),y
    inc a
    sta (zIX),y
; 3:AA3D ret
    rts
z_L_AA3E:
; 3:AA3E ld   a,(g_play_frame_counter)
    lda $25B0
; 3:AA41 and  001h
    and #$01
; 3:AA43 ld   (ix+014h),a
    ldy #$14
    sta (zIX),y
; 3:AA46 dec  (ix+01ch)
    ldy #$1C
    lda (zIX),y
    dec a
    sta (zIX),y
; 3:AA49 ret  nz
    beq r629
    rts
r629:
; 3:AA4A ld   (ix+014h),001h
    ldy #$14
    lda #$01
    sta (zIX),y
; 3:AA4E ld   (ix+074h),000h
    ldy #$74
    cla
    sta (zIX),y
; 3:AA52 ld   a,(ix+01bh)
    ldy #$1B
    lda (zIX),y
; 3:AA55 ld   (ix+001h),a
    ldy #$01
    sta (zIX),y
; 3:AA58 ret
    rts
z_objA_init_1A:
; 3:AAE6 ld   (ix+01ah),002h
    ldy #$1A
    lda #$02
    sta (zIX),y
; 3:AAEA ld   hl,objA1A_param
    ldx #<(d_objA1A_param)
    stx zL0
    ldx #>(d_objA1A_param)
    stx zH0
; 3:AAED call obj_a18_init_common
    jsr z_obj_a18_init_common
; 3:AAF0 bit  7,(ix+005h)
    ldy #$05
    sax
    lda (zIX),y
    bit #$80
    sax
; 3:AAF4 ret  z
    bne r630
    rts
r630:
; 3:AAF5 jp   neg_vx
    jmp z_neg_vx
z_objA_upd_1A:
; 3:AB58 call walker_wall_chase
    jsr z_walker_wall_chase
; 3:AB5B call obj_a_follow_scroll_get_state
    jsr z_obj_a_follow_scroll_get_state
; 3:AB5E call jump_inline_table
    asl a
    tax
    jmp (t_3_AB5E,x)
z_objA1A_st0_fly_until_over_player:
; 3:AB69 ld   bc,05a08h
    ldx #<($5A08)
    stx zC0
    ldx #>($5A08)
    stx zB0
; 3:AB6C call anim_two_frames
    jsr z_anim_two_frames
; 3:AB6F call cmp_player_y
    jsr z_cmp_player_y
; 3:AB72 ret  c
    bcc r631
    rts
r631:
; 3:AB73 call abs_dx_player
    jsr z_abs_dx_player
; 3:AB76 cp   008h
    cmp #$08
; 3:AB78 ret  nc
    bcc r632
    rts
r632:
; 3:AB79 ld   (ix+006h),000h
    ldy #$06
    cla
    sta (zIX),y
; 3:AB7D ld   (ix+017h),030h
    ldy #$17
    lda #$30
    sta (zIX),y
    jmp z_L_AB81
z_objA1A_st1_hover_attack:
; 3:AB85 call walker_attack_timer
    jsr z_walker_attack_timer
; 3:AB88 dec  (ix+017h)
    ldy #$17
    lda (zIX),y
    dec a
    sta (zIX),y
; 3:AB8B ret  nz
    beq r633
    rts
r633:
; 3:AB8C call neg_vy
    jsr z_neg_vy
; 3:AB8F ld   (ix+006h),001h
    ldy #$06
    lda #$01
    sta (zIX),y
; 3:AB93 jr   L_AB81
    jmp z_L_AB81
z_objA1A_st2_rise_to_ceiling:
; 3:AB95 ld   bc,05a08h
    ldx #<($5A08)
    stx zC0
    ldx #>($5A08)
    stx zB0
; 3:AB98 call anim_two_frames
    jsr z_anim_two_frames
; 3:AB9B call obj_a_probe_solid_16px_above
    jsr z_obj_a_probe_solid_16px_above
; 3:AB9E ret  nc
    bcs r634
    rts
r634:
; 3:AB9F call cmp_player_y
    jsr z_cmp_player_y
; 3:ABA2 jr   nc,L_ABB2
    bcc z_L_ABB2
; 3:ABA4 ld   de,00000h
    stz zE0
    stz zD0
; 3:ABA7 call set_vx
    jsr z_set_vx
; 3:ABAA ld   de,00300h
    stz zE0
    ldx #>($0300)
    stx zD0
; 3:ABAD call set_vy
    jsr z_set_vy
; 3:ABB0 jr   L_AB81
    jmp z_L_AB81
z_L_ABB2:
; 3:ABB2 ld   a,080h
    lda #$80
; 3:ABB4 call aim_velocity_at_player
    jsr z_aim_velocity_at_player
; 3:ABB7 jr   L_AB81
    jmp z_L_AB81
z_objA1A_st3_leave_anim:
; 3:ABB9 ld   bc,05a08h
    ldx #<($5A08)
    stx zC0
    ldx #>($5A08)
    stx zB0
; 3:ABBC jp   anim_two_frames
    jmp z_anim_two_frames
z_fire_timer_reload:
; 1:713D ld   a,(g_rank)
    lda $25AA
; 1:7140 add  a,a
    asl a
; 1:7141 ld   d,a
    sta zD0
; 1:7142 call rnd
    jsr z_rnd
; 1:7145 and  00fh
    and #$0F
; 1:7147 add  a,b
    clc
    adc zB0
; 1:7148 sub  d
    sec
    sbc zD0
; 1:7149 cp   006h
    cmp #$06
; 1:714B jr   nc,L_714F
    bcs z_L_714F
; 1:714D ld   a,006h
    lda #$06
z_L_714F:
; 1:714F ld   (ix+061h),a
    ldy #$61
    sta (zIX),y
; 1:7152 ret
    rts
z_enemy_fire_at_obj_not_near:
; 1:7803 xor  a
    cla
; 1:7804 ld   (g_shot_near_ok),a
    sta $3D1A
    jmp z_enemy_fire_at_obj
z_objA_init_01_x:
; 2:999B ld   hl,objA01_box
    ldx #<(d_objA01_box)
    stx zL1
    ldx #>(d_objA01_box)
    stx zH1
; 2:999E call obj_set_hitbox
    jsr z_obj_set_hitbox_x
; 2:99A1 ld   a,(g_rank)
    lda $25AA
; 2:99A4 ld   hl,objA01_param_0
    ldx #<(d_objA01_param_0)
    stx zL1
    ldx #>(d_objA01_param_0)
    stx zH1
; 2:99A7 cp   005h
    cmp #$05
; 2:99A9 jr   c,L_99B5
    bcc z_L_99B5_x
; 2:99AB ld   hl,objA01_param_1
    ldx #<(d_objA01_param_1)
    stx zL1
    ldx #>(d_objA01_param_1)
    stx zH1
; 2:99AE cp   00ah
    cmp #$0A
; 2:99B0 jr   c,L_99B5
    bcc z_L_99B5_x
; 2:99B2 ld   hl,objA01_param_2
    ldx #<(d_objA01_param_2)
    stx zL1
    ldx #>(d_objA01_param_2)
    stx zH1
z_L_99B5_x:
; 2:99B5 call obj_load_motion_template
    jsr z_obj_load_motion_template_x
; 2:99B8 bit  7,(ix+005h)
    ldy #$05
    lda (zIX),y
    and #$80
; 2:99BC ld   a,000h
    cla
; 2:99BE jr   z,L_99C1
    beq z_L_99C1_x
; 2:99C0 inc  a
    inc a
z_L_99C1_x:
; 2:99C1 ld   (ix+018h),a
    ldy #$18
    sta (zIX),y
; 2:99C4 ld   (ix+060h),000h
    ldy #$60
    cla
    sta (zIX),y
; 2:99C8 ld   b,030h
    ldx #$30
    stx zB1
; 2:99CA jp   fire_timer_reload
    jmp z_fire_timer_reload_x
z_objA_init_02_x:
; 2:9AF6 ld   bc,02020h
    ldx #<($2020)
    stx zC1
    ldx #>($2020)
    stx zB1
; 2:9AF9 call free_if_within_bc
    jsr z_free_if_within_bc_x
; 2:9AFC ld   hl,objA02_box
    ldx #<(d_objA02_box)
    stx zL1
    ldx #>(d_objA02_box)
    stx zH1
; 2:9AFF call obj_set_hitbox
    jsr z_obj_set_hitbox_x
; 2:9B02 ld   (ix+006h),000h
    ldy #$06
    cla
    sta (zIX),y
; 2:9B06 ld   (ix+010h),005h
    ldy #$10
    lda #$05
    sta (zIX),y
; 2:9B0A ld   (ix+011h),03ch
    ldy #$11
    lda #$3C
    sta (zIX),y
; 2:9B0E ld   (ix+074h),003h
    ldy #$74
    lda #$03
    sta (zIX),y
; 2:9B12 ret
    rts
z_objA_init_03_x:
; 2:9B9C ld   bc,02020h
    ldx #<($2020)
    stx zC1
    ldx #>($2020)
    stx zB1
; 2:9B9F call free_if_within_bc
    jsr z_free_if_within_bc_x
; 2:9BA2 ld   hl,objA03_box
    ldx #<(d_objA03_box)
    stx zL1
    ldx #>(d_objA03_box)
    stx zH1
; 2:9BA5 call obj_set_hitbox
    jsr z_obj_set_hitbox_x
; 2:9BA8 xor  a
    cla
; 2:9BA9 ld   (ix+006h),a
    ldy #$06
    sta (zIX),y
; 2:9BAC ld   (ix+014h),a
    ldy #$14
    sta (zIX),y
; 2:9BAF ld   (ix+010h),006h
    ldy #$10
    lda #$06
    sta (zIX),y
; 2:9BB3 ld   a,r
    jsr r_reg
; 2:9BB5 and  01fh
    and #$1F
; 2:9BB7 add  a,010h
    clc
    adc #$10
; 2:9BB9 ld   (ix+011h),a
    ldy #$11
    sta (zIX),y
; 2:9BBC ld   (ix+074h),003h
    ldy #$74
    lda #$03
    sta (zIX),y
; 2:9BC0 ld   a,(g_type03_quick)
    lda $3D1B
; 2:9BC3 and  a
; 2:9BC4 ret  z
    bne r635
    rts
r635:
; 2:9BC5 xor  a
    cla
; 2:9BC6 ld   (g_type03_quick),a
    sta $3D1B
; 2:9BC9 ld   (ix+011h),001h
    ldy #$11
    lda #$01
    sta (zIX),y
; 2:9BCD ret
    rts
z_objA_init_04_x:
; 2:9C33 call free_if_near_after_column_change
    jsr z_free_if_near_after_column_change_x
; 2:9C36 ld   hl,objA04_box
    ldx #<(d_objA04_box)
    stx zL1
    ldx #>(d_objA04_box)
    stx zH1
; 2:9C39 call obj_set_hitbox
    jsr z_obj_set_hitbox_x
; 2:9C3C ld   (ix+015h),009h
    ldy #$15
    lda #$09
    sta (zIX),y
; 2:9C40 ld   hl,objA04_param
    ldx #<(d_objA04_param)
    stx zL1
    ldx #>(d_objA04_param)
    stx zH1
; 2:9C43 jp   obj_load_motion_template
    jmp z_obj_load_motion_template_x
z_objA_init_05_x:
; 2:9D0A ld   hl,objA05_box
    ldx #<(d_objA05_box)
    stx zL1
    ldx #>(d_objA05_box)
    stx zH1
; 2:9D0D call obj_set_hitbox
    jsr z_obj_set_hitbox_x
; 2:9D10 ld   hl,objA05_param
    ldx #<(d_objA05_param)
    stx zL1
    ldx #>(d_objA05_param)
    stx zH1
; 2:9D13 jp   obj_load_motion_template
    jmp z_obj_load_motion_template_x
z_objA_init_06_x:
; 2:9D50 call objA_set_column_x
    jsr z_objA_set_column_x_x
; 2:9D53 ld   hl,objA06_box
    ldx #<(d_objA06_box)
    stx zL1
    ldx #>(d_objA06_box)
    stx zH1
; 2:9D56 call obj_set_hitbox
    jsr z_obj_set_hitbox_x
; 2:9D59 ld   hl,objA06_param
    ldx #<(d_objA06_param)
    stx zL1
    ldx #>(d_objA06_param)
    stx zH1
; 2:9D5C jp   obj_load_motion_template
    jmp z_obj_load_motion_template_x
z_objA_init_07_x:
; 2:9E07 call free_if_near_after_column_change
    jsr z_free_if_near_after_column_change_x
; 2:9E0A ld   hl,objA07_box
    ldx #<(d_objA07_box)
    stx zL1
    ldx #>(d_objA07_box)
    stx zH1
; 2:9E0D call obj_set_hitbox
    jsr z_obj_set_hitbox_x
; 2:9E10 ld   a,(ix+015h)
    ldy #$15
    lda (zIX),y
; 2:9E13 ld   (ix+017h),a
    ldy #$17
    sta (zIX),y
; 2:9E16 ld   (ix+015h),000h
    ldy #$15
    sax
    cla
    sta (zIX),y
    sax
; 2:9E1A and  a
    ora #$00
; 2:9E1B jr   z,L_9E21
    beq z_L_9E21_x
; 2:9E1D ld   (ix+012h),005h
    ldy #$12
    lda #$05
    sta (zIX),y
z_L_9E21_x:
; 2:9E21 ld   b,040h
    ldx #$40
    stx zB1
; 2:9E23 call fire_timer_reload
    jsr z_fire_timer_reload_x
; 2:9E26 ld   hl,objA07_param
    ldx #<(d_objA07_param)
    stx zL1
    ldx #>(d_objA07_param)
    stx zH1
; 2:9E29 jp   obj_load_motion_template
    jmp z_obj_load_motion_template_x
z_objA_init_09_x:
; 2:9EFB call objA_set_column_x
    jsr z_objA_set_column_x_x
; 2:9EFE ld   hl,objA09_box
    ldx #<(d_objA09_box)
    stx zL1
    ldx #>(d_objA09_box)
    stx zH1
; 2:9F01 call obj_set_hitbox
    jsr z_obj_set_hitbox_x
; 2:9F04 ld   hl,objA09_param
    ldx #<(d_objA09_param)
    stx zL1
    ldx #>(d_objA09_param)
    stx zH1
; 2:9F07 call obj_load_motion_template
    jsr z_obj_load_motion_template_x
; 2:9F0A ld   b,030h
    ldx #$30
    stx zB1
; 2:9F0C jp   fire_timer_reload
    jmp z_fire_timer_reload_x
z_objA_init_0A_x:
; 2:9FF7 call free_if_near_after_column_change
    jsr z_free_if_near_after_column_change_x
; 2:9FFA ld   hl,objA_box_A05A
    ldx #<(d_objA_box_A05A)
    stx zL1
    ldx #>(d_objA_box_A05A)
    stx zH1
; 2:9FFD call obj_set_hitbox
    jsr z_obj_set_hitbox_x
; 3:A000 ld   hl,objA_param_A04F
    ldx #<(d_objA_param_A04F)
    stx zL1
    ldx #>(d_objA_param_A04F)
    stx zH1
; 3:A003 call obj_load_motion_template
    jsr z_obj_load_motion_template_x
; 3:A006 push ix
    ldx zIX+1
    phx
    ldx zIX
    phx
; 3:A008 pop  iy
    plx
    stx zIY
    plx
    stx zIY+1
; 3:A00A ld   (ix+019h),010h
    ldy #$19
    lda #$10
    sta (zIX),y
; 3:A00E ld   (ix+01ah),080h
    ldy #$1A
    lda #$80
    sta (zIX),y
; 3:A012 push ix
    ldx zIX+1
    phx
    ldx zIX
    phx
; 3:A014 pop  hl
    plx
    stx zL1
    plx
    stx zH1
; 3:A015 ld   (g_snake_prev_node),hl
    ldx zL1
    stx $3D17
    ldx zH1
    stx $3D17+1
; 3:A018 ld   (0e810h),hl
    ldx zL1
    stx $3F10
    ldx zH1
    stx $3F10+1
; 3:A01B ld   de,00050h
    ldx #<($0050)
    stx zE1
    stz zD1
; 3:A01E add  hl,de
    clc
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
; 3:A01F ld   b,004h
    ldx #$04
    stx zB1
z_L_A021_x:
; 3:A021 push bc
    ldx zB1
    phx
    ldx zC1
    phx
; 3:A022 push hl
    ldx zH1
    phx
    ldx zL1
    phx
; 3:A023 ld   e,(iy+003h)
    ldy #$03
    lda (zIY),y
    sta zE1
; 3:A026 ld   d,(iy+005h)
    ldy #$05
    lda (zIY),y
    sta zD1
; 3:A029 ld   c,00bh
    ldx #$0B
    stx zC1
; 3:A02B call object_a_alloc
    jsr z_object_a_alloc_x
; 3:A02E pop  hl
    plx
    stx zL1
    plx
    stx zH1
; 3:A02F pop  bc
    plx
    stx zC1
    plx
    stx zB1
; 3:A030 ld   a,(g_alloc_ok)
    lda $3D11
; 3:A033 and  a
; 3:A034 jr   z,L_A043
    beq z_L_A043_x
; 3:A036 push ix
    ldx zIX+1
    phx
    ldx zIX
    phx
; 3:A038 pop  de
    plx
    stx zE1
    plx
    stx zD1
; 3:A039 ld   (hl),e
    lda zE1
    sta (zHL1)
; 3:A03A inc  l
    inc zL1
; 3:A03B ld   (hl),d
    lda zD1
    sta (zHL1)
; 3:A03C inc  l
    inc zL1
; 3:A03D ld   (g_snake_prev_node),de
    ldx zE1
    stx $3D17
    ldx zD1
    stx $3D17+1
; 3:A041 djnz L_A021
    dec zB1
    bne z_L_A021_x
z_L_A043_x:
; 3:A043 ld   (hl),0ffh
    lda #$FF
    sta (zHL1)
; 3:A045 ld   hl,(g_snake_prev_node)
    ldx $3D17
    stx zL1
    ldx $3D17+1
    stx zH1
; 3:A048 ld   (iy+017h),l
    ldy #$17
    lda zL1
    sta (zIY),y
; 3:A04B ld   (iy+018h),h
    ldy #$18
    lda zH1
    sta (zIY),y
; 3:A04E ret
    rts
z_objA_init_0B_x:
; 3:A095 ld   hl,objA_box_A05A
    ldx #<(d_objA_box_A05A)
    stx zL1
    ldx #>(d_objA_box_A05A)
    stx zH1
; 3:A098 call obj_set_hitbox
    jsr z_obj_set_hitbox_x
; 3:A09B ld   hl,(g_snake_prev_node)
    ldx $3D17
    stx zL1
    ldx $3D17+1
    stx zH1
; 3:A09E ld   (ix+017h),l
    ldy #$17
    lda zL1
    sta (zIX),y
; 3:A0A1 ld   (ix+018h),h
    ldy #$18
    lda zH1
    sta (zIX),y
; 3:A0A4 xor  a
    cla
; 3:A0A5 ld   (ix+019h),a
    ldy #$19
    sta (zIX),y
; 3:A0A8 ld   (ix+006h),a
    ldy #$06
    sta (zIX),y
; 3:A0AB ld   (ix+010h),014h
    ldy #$10
    lda #$14
    sta (zIX),y
; 3:A0AF ld   (ix+011h),040h
    ldy #$11
    lda #$40
    sta (zIX),y
; 3:A0B3 ld   hl,(0e810h)
    ldx $3F10
    stx zL1
    ldx $3F10+1
    stx zH1
; 3:A0B6 ld   (ix+01ah),l
    ldy #$1A
    lda zL1
    sta (zIX),y
; 3:A0B9 ld   (ix+01bh),h
    ldy #$1B
    lda zH1
    sta (zIX),y
; 3:A0BC push ix
    ldx zIX+1
    phx
    ldx zIX
    phx
; 3:A0BE pop  hl
    plx
    stx zL1
    plx
    stx zH1
; 3:A0BF ld   de,00040h
    ldx #<($0040)
    stx zE1
    stz zD1
; 3:A0C2 add  hl,de
    clc
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
; 3:A0C3 ld   e,(ix+003h)
    ldy #$03
    lda (zIX),y
    sta zE1
; 3:A0C6 ld   d,(ix+005h)
    ldy #$05
    lda (zIX),y
    sta zD1
; 3:A0C9 ld   b,008h
    ldx #$08
    stx zB1
z_L_A0CB_x:
; 3:A0CB ld   (hl),e
    lda zE1
    sta (zHL1)
; 3:A0CC inc  l
    inc zL1
; 3:A0CD ld   (hl),d
    lda zD1
    sta (zHL1)
; 3:A0CE inc  l
    inc zL1
; 3:A0CF djnz L_A0CB
    dec zB1
    bne z_L_A0CB_x
; 3:A0D1 ret
    rts
z_objA_init_0C_x:
; 3:A118 call free_if_near_after_column_change
    jsr z_free_if_near_after_column_change_x
; 3:A11B ld   hl,objA0C_box
    ldx #<(d_objA0C_box)
    stx zL1
    ldx #>(d_objA0C_box)
    stx zH1
; 3:A11E call obj_set_hitbox
    jsr z_obj_set_hitbox_x
; 3:A121 ld   (ix+006h),000h
    ldy #$06
    cla
    sta (zIX),y
; 3:A125 ld   hl,objA0C_param
    ldx #<(d_objA0C_param)
    stx zL1
    ldx #>(d_objA0C_param)
    stx zH1
; 3:A128 jp   obj_load_motion_template
    jmp z_obj_load_motion_template_x
z_objA_init_0D_x:
; 3:A31E ld   bc,02020h
    ldx #<($2020)
    stx zC1
    ldx #>($2020)
    stx zB1
; 3:A321 call free_if_within_bc
    jsr z_free_if_within_bc_x
; 3:A324 ld   hl,objA0D_box
    ldx #<(d_objA0D_box)
    stx zL1
    ldx #>(d_objA0D_box)
    stx zH1
; 3:A327 call obj_set_hitbox
    jsr z_obj_set_hitbox_x
; 3:A32A ld   (ix+010h),019h
    ldy #$10
    lda #$19
    sta (zIX),y
; 3:A32E ld   (ix+011h),008h
    ldy #$11
    lda #$08
    sta (zIX),y
; 3:A332 ld   de,00000h
    stz zE1
    stz zD1
; 3:A335 ld   (ix+017h),d
    ldy #$17
    lda zD1
    sta (zIX),y
; 3:A338 call set_vy
    jsr z_set_vy_x
; 3:A33B jp   set_vx
    jmp z_set_vx_x
z_objA_init_0E_x:
; 3:A382 ld   hl,objA0E_box
    ldx #<(d_objA0E_box)
    stx zL1
    ldx #>(d_objA0E_box)
    stx zH1
; 3:A385 call obj_set_hitbox
    jsr z_obj_set_hitbox_x
; 3:A388 bit  7,(ix+005h)
    ldy #$05
    lda (zIX),y
    and #$80
; 3:A38C ld   a,000h
    cla
; 3:A38E jr   z,L_A391
    beq z_L_A391_x
; 3:A390 inc  a
    inc a
z_L_A391_x:
; 3:A391 ld   (ix+017h),a
    ldy #$17
    sta (zIX),y
; 3:A394 ld   b,030h
    ldx #$30
    stx zB1
; 3:A396 call fire_timer_reload
    jsr z_fire_timer_reload_x
; 3:A399 ld   hl,objA0E_param
    ldx #<(d_objA0E_param)
    stx zL1
    ldx #>(d_objA0E_param)
    stx zH1
; 3:A39C jp   obj_load_motion_template
    jmp z_obj_load_motion_template_x
z_objA_init_0F_x:
; 3:A457 call free_if_near_after_column_change
    jsr z_free_if_near_after_column_change_x
; 3:A45A ld   hl,objA0F_box
    ldx #<(d_objA0F_box)
    stx zL1
    ldx #>(d_objA0F_box)
    stx zH1
; 3:A45D call obj_set_hitbox
    jsr z_obj_set_hitbox_x
; 3:A460 call obj_a0f_reload_fire_timer
    jsr z_obj_a0f_reload_fire_timer_x
; 3:A463 ld   hl,objA0F_param
    ldx #<(d_objA0F_param)
    stx zL1
    ldx #>(d_objA0F_param)
    stx zH1
; 3:A466 jp   obj_load_motion_template
    jmp z_obj_load_motion_template_x
z_L_A55F:
; 3:A55F add  a,c
    clc
    adc zC0
; 3:A560 ld   c,a
    sta zC0
; 3:A561 call jumper_set_state
    jsr z_jumper_set_state
; 3:A564 xor  a
; 3:A565 ret
    clc
    rts
z_objA_init_10_x:
; 3:A5FB ld   hl,objA10_box
    ldx #<(d_objA10_box)
    stx zL1
    ldx #>(d_objA10_box)
    stx zH1
; 3:A5FE call obj_set_hitbox_kind3
    jsr z_obj_set_hitbox_kind3_x
; 3:A601 ld   (ix+006h),000h
    ldy #$06
    cla
    sta (zIX),y
; 3:A605 ld   a,(ix+015h)
; 3:A608 ld   (ix+015h),000h
    ldy #$15
    cla
    sta (zIX),y
; 3:A60C xor  a
    cla
; 3:A60D ld   (ix+010h),021h
    ldy #$10
    sax
    lda #$21
    sta (zIX),y
    sax
; 3:A611 ld   (ix+014h),a
    ldy #$14
    sta (zIX),y
; 3:A614 ld   (ix+017h),001h
    ldy #$17
    sax
    lda #$01
    sta (zIX),y
    sax
; 3:A618 ld   (ix+025h),a
    ldy #$25
    sta (zIX),y
; 3:A61B ld   (ix+02ah),a
    ldy #$2A
    sta (zIX),y
; 3:A61E ld   (ix+074h),003h
    ldy #$74
    lda #$03
    sta (zIX),y
; 3:A622 ld   (ix+011h),01eh
    ldy #$11
    lda #$1E
    sta (zIX),y
; 3:A626 ret
    rts
z_objA_init_11_x:
; 3:A6B8 call free_if_near_after_column_change
    jsr z_free_if_near_after_column_change_x
; 3:A6BB ld   hl,objA11_box
    ldx #<(d_objA11_box)
    stx zL1
    ldx #>(d_objA11_box)
    stx zH1
; 3:A6BE call obj_set_hitbox
    jsr z_obj_set_hitbox_x
; 3:A6C1 ld   hl,objA11_param
    ldx #<(d_objA11_param)
    stx zL1
    ldx #>(d_objA11_param)
    stx zH1
; 3:A6C4 call obj_load_motion_template
    jsr z_obj_load_motion_template_x
; 3:A6C7 ld   (ix+006h),001h
    ldy #$06
    lda #$01
    sta (zIX),y
; 3:A6CB ld   b,020h
    ldx #$20
    stx zB1
; 3:A6CD jp   fire_timer_reload
    jmp z_fire_timer_reload_x
z_L_A721:
; 3:A721 dec  (ix+001h)
    ldy #$01
    lda (zIX),y
    dec a
    sta (zIX),y
; 3:A724 ret
    rts
z_objA_init_12_x:
; 3:A802 call obj_a12_init_common
    jsr z_obj_a12_init_common_x
; 3:A805 ld   a,080h
    lda #$80
; 3:A807 call aim_velocity_at_player
    jsr z_aim_velocity_at_player_x
; 3:A80A ld   (ix+00bh),000h
    ldy #$0B
    cla
    sta (zIX),y
; 3:A80E ld   (ix+010h),024h
    ldy #$10
    lda #$24
    sta (zIX),y
; 3:A812 ret
    rts
z_objA_init_14_x:
; 3:A81C ld   hl,objA14_param
    ldx #<(d_objA14_param)
    stx zL1
    ldx #>(d_objA14_param)
    stx zH1
; 3:A81F call objA_load_tpl_and_column
    jsr z_objA_load_tpl_and_column_x
; 3:A822 ld   a,(ix+005h)
    ldy #$05
    lda (zIX),y
; 3:A825 sra  a
    cmp #$80
    ror a
; 3:A827 ld   (ix+005h),a
    sta (zIX),y
; 3:A82A cp   080h
    cmp #$80
; 3:A82C ld   de,00220h
    ldx #<($0220)
    stx zE1
    ldx #>($0220)
    stx zD1
; 3:A82F jr   nc,L_A834
    bcs z_L_A834_x
; 3:A831 ld   de,0fde0h
    ldx #<($FDE0)
    stx zE1
    ldx #>($FDE0)
    stx zD1
z_L_A834_x:
; 3:A834 jp   set_vx
    jmp z_set_vx_x
z_objA_init_13_x:
; 3:A8D0 call free_if_near_after_column_change
    jsr z_free_if_near_after_column_change_x
; 3:A8D3 ld   hl,objA13_box
    ldx #<(d_objA13_box)
    stx zL1
    ldx #>(d_objA13_box)
    stx zH1
; 3:A8D6 call obj_set_hitbox
    jsr z_obj_set_hitbox_x
; 3:A8D9 ld   (ix+010h),026h
    ldy #$10
    lda #$26
    sta (zIX),y
; 3:A8DD ld   hl,g_autospawn_x_idx2
    ldx #<($3D37)
    stx zL1
    ldx #>($3D37)
    stx zH1
; 3:A8E0 inc  (hl)
    lda (zHL1)
    inc a
    sta (zHL1)
; 3:A8E1 ld   a,(hl)
    lda (zHL1)
; 3:A8E2 and  003h
    and #$03
; 3:A8E4 add  a,a
    asl a
; 3:A8E5 ld   hl,tbl_objA13_variant
    ldx #<(d_tbl_objA13_variant)
    stx zL1
    ldx #>(d_tbl_objA13_variant)
    stx zH1
; 3:A8E8 call add_hl_a
    jsr z_add_hl_a_x
; 3:A8EB ld   a,(hl)
    lda (zHL1)
; 3:A8EC ld   (ix+011h),a
    ldy #$11
    sta (zIX),y
; 3:A8EF inc  hl
    inc zL1
    bne m636
    inc zH1
m636:
; 3:A8F0 ld   c,(hl)
    lda (zHL1)
    sta zC1
; 3:A8F1 inc  hl
    inc zL1
    bne m637
    inc zH1
m637:
; 3:A8F2 ld   b,(hl)
    lda (zHL1)
    sta zB1
; 3:A8F3 ld   a,090h
    lda #$90
; 3:A8F5 jp   aim_velocity_at_point
    jmp z_aim_velocity_at_point_x
z_objA_init_15_x:
; 3:A925 ld   hl,objA15_box
    ldx #<(d_objA15_box)
    stx zL1
    ldx #>(d_objA15_box)
    stx zH1
; 3:A928 call obj_set_hitbox
    jsr z_obj_set_hitbox_x
; 3:A92B ld   (ix+006h),000h
    ldy #$06
    cla
    sta (zIX),y
; 3:A92F ld   hl,objA15_param
    ldx #<(d_objA15_param)
    stx zL1
    ldx #>(d_objA15_param)
    stx zH1
; 3:A932 jp   obj_load_motion_template
    jmp z_obj_load_motion_template_x
z_objA_init_16_x:
; 3:A9CB ld   hl,objA16_box
    ldx #<(d_objA16_box)
    stx zL1
    ldx #>(d_objA16_box)
    stx zH1
; 3:A9CE call obj_set_hitbox
    jsr z_obj_set_hitbox_x
; 3:A9D1 ld   (ix+010h),02ch
    ldy #$10
    lda #$2C
    sta (zIX),y
; 3:A9D5 ld   a,090h
    lda #$90
; 3:A9D7 jp   aim_velocity_at_player
    jmp z_aim_velocity_at_player_x
z_objA_init_17_x:
; 3:A9EC xor  a
    cla
; 3:A9ED ld   (ix+014h),a
    ldy #$14
    sta (zIX),y
; 3:A9F0 ld   (ix+01ah),a
    ldy #$1A
    sta (zIX),y
; 3:A9F3 ld   (ix+01dh),a
    ldy #$1D
    sta (zIX),y
; 3:A9F6 call objA_init_0C
    jsr z_objA_init_0C_x
; 3:A9F9 ld   (ix+074h),003h
    ldy #$74
    lda #$03
    sta (zIX),y
; 3:A9FD ret
    rts
z_objA_init_1A_x:
; 3:AAE6 ld   (ix+01ah),002h
    ldy #$1A
    lda #$02
    sta (zIX),y
; 3:AAEA ld   hl,objA1A_param
    ldx #<(d_objA1A_param)
    stx zL1
    ldx #>(d_objA1A_param)
    stx zH1
; 3:AAED call obj_a18_init_common
    jsr z_obj_a18_init_common_x
; 3:AAF0 bit  7,(ix+005h)
    ldy #$05
    lda (zIX),y
    and #$80
; 3:AAF4 ret  z
    bne r638
    rts
r638:
; 3:AAF5 jp   neg_vx
    jmp z_neg_vx_x
z_fire_timer_reload_x:
; 1:713D ld   a,(g_rank)
    lda $25AA
; 1:7140 add  a,a
    asl a
; 1:7141 ld   d,a
    sta zD1
; 1:7142 call rnd
    jsr z_rnd_x
; 1:7145 and  00fh
    and #$0F
; 1:7147 add  a,b
    clc
    adc zB1
; 1:7148 sub  d
    sec
    sbc zD1
; 1:7149 cp   006h
    cmp #$06
; 1:714B jr   nc,L_714F
    bcs z_L_714F_x
; 1:714D ld   a,006h
    lda #$06
z_L_714F_x:
; 1:714F ld   (ix+061h),a
    ldy #$61
    sta (zIX),y
; 1:7152 ret
    rts
z_fire_timer_tick:
; 1:712E ld   a,(g_rank)
    lda $25AA
; 1:7131 and  a
; 1:7132 ret  z
    bne r639
    rts
r639:
; 1:7133 dec  (ix+061h)
    ldy #$61
    lda (zIX),y
    dec a
    sta (zIX),y
; 1:7136 ret  nz
    beq r640
    rts
r640:
; 1:7137 call fire_timer_reload
    jsr z_fire_timer_reload
; 1:713A jp   enemy_fire_at_obj
    jmp z_enemy_fire_at_obj
z_appear_blink_tick:
; 1:7153 ld   a,(g_play_frame_counter)
    lda $25B0
; 1:7156 and  002h
    and #$02
; 1:7158 ld   b,000h
    stz zB0
; 1:715A jr   z,L_715D
    beq z_L_715D
; 1:715C inc  b
    inc zB0
z_L_715D:
; 1:715D ld   (ix+014h),b
    ldy #$14
    lda zB0
    sta (zIX),y
; 1:7160 dec  (ix+011h)
    ldy #$11
    lda (zIX),y
    dec a
    sta (zIX),y
; 1:7163 ret  nz
    beq r641
    rts
r641:
; 1:7164 ld   (ix+014h),001h
    php
    ldy #$14
    lda #$01
    sta (zIX),y
    plp
; 1:7168 ret
    rts
z_hit_sound:
; 1:71A2 ld   a,(ix+013h)
    ldy #$13
    lda (zIX),y
; 1:71A5 and  00bh
    and #$0B
; 1:71A7 ld   a,010h
    php
    lda #$10
    plp
; 1:71A9 jp   nz,sound_request_filtered
    beq r642
    jmp sound_request_filtered
r642:
; 1:71AC ret
    rts
z_rnd_x:
; 2:987F ld   hl,(g_rnd_counter)
    ldx $25C0
    stx zL1
    ldx $25C0+1
    stx zH1
; 2:9882 inc  hl
    inc zL1
    bne m643
    inc zH1
m643:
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
z_obj_a01_animate_shape:
; 2:9A9E ld   hl,tbl_objA01_anim
    ldx #<(d_tbl_objA01_anim)
    stx zL0
    ldx #>(d_tbl_objA01_anim)
    stx zH0
; 2:9AA1 inc  (ix+060h)
    ldy #$60
    lda (zIX),y
    inc a
    sta (zIX),y
; 2:9AA4 ld   a,(ix+060h)
    lda (zIX),y
; 2:9AA7 rra
    ror a
; 2:9AA8 rra
    ror a
; 2:9AA9 and  003h
    and #$03
; 2:9AAB call add_hl_a
    jsr z_add_hl_a
; 2:9AAE ld   a,(hl)
    lda (zHL0)
; 2:9AAF ld   (ix+010h),a
    ldy #$10
    sta (zIX),y
; 2:9AB2 ret
    rts
z_abs_dy_snapshot:
; 2:9B5F ld   a,(ix+017h)
    ldy #$17
    lda (zIX),y
; 2:9B62 sub  (ix+003h)
    ldy #$03
    sec
    sbc (zIX),y
; 2:9B65 ret  nc
    bcc r644
    rts
r644:
; 2:9B66 neg
    eor #$FF
    inc a
; 2:9B68 ret
    rts
z_abs_dx_snapshot:
; 2:9B69 ld   a,(ix+018h)
    ldy #$18
    lda (zIX),y
; 2:9B6C sub  (ix+005h)
    ldy #$05
    sec
    sbc (zIX),y
; 2:9B6F ret  nc
    bcc r645
    rts
r645:
; 2:9B70 neg
    eor #$FF
    inc a
; 2:9B72 ret
    rts
z_walker07_wall_ahead:
; 2:9EC2 call cmp_player_x
    jsr z_cmp_player_x
; 2:9EC5 ld   a,008h
    lda #$08
; 2:9EC7 jr   nc,L_9ECB
    bcc z_L_9ECB
; 2:9EC9 neg
    eor #$FF
    inc a
z_L_9ECB:
; 2:9ECB add  a,(ix+005h)
    ldy #$05
    clc
    adc (zIX),y
; 2:9ECE ld   d,a
    sta zD0
; 2:9ECF ld   e,(ix+003h)
    ldy #$03
    lda (zIX),y
    sta zE0
; 2:9ED2 jp   terrain_solid_at
    jmp z_terrain_solid_at
z_walker07_gravity:
; 2:9ED5 ld   d,(ix+005h)
    ldy #$05
    lda (zIX),y
    sta zD0
; 2:9ED8 ld   e,(ix+003h)
    ldy #$03
    lda (zIX),y
    sta zE0
; 2:9EDB call terrain_solid_at
    jsr z_terrain_solid_at
; 2:9EDE ld   de,00180h
    ldx #<($0180)
    stx zE0
    ldx #>($0180)
    stx zD0
; 2:9EE1 jr   nc,L_9EE6
    bcs j646
    clc
    bra z_L_9EE6
j646:
; 2:9EE3 ld   de,00000h
    stz zE0
    stz zD0
    sec
z_L_9EE6:
; 2:9EE6 call set_vy
    jsr z_set_vy
; 2:9EE9 ret  nc
    bcs r647
    rts
r647:
; 2:9EEA jp   scroll_follow_y
    jmp z_scroll_follow_y
z_walker07_reset_anim_counter:
; 2:9EED ld   a,(ix+010h)
    ldy #$10
    lda (zIX),y
; 2:9EF0 cp   00eh
    cmp #$0E
; 2:9EF2 ld   a,010h
    php
    lda #$10
    plp
; 2:9EF4 jr   z,L_9EF7
    beq z_L_9EF7
; 2:9EF6 xor  a
    cla
z_L_9EF7:
; 2:9EF7 ld   (ix+060h),a
    ldy #$60
    sta (zIX),y
; 2:9EFA ret
    rts
z_snake_fire_timer_tick:
; 3:A101 dec  (ix+011h)
    ldy #$11
    lda (zIX),y
    dec a
    sta (zIX),y
; 3:A104 ret  nz
    beq r648
    rts
r648:
; 3:A105 ld   (ix+011h),040h
    lda #$40
    sta (zIX),y
; 3:A109 jp   enemy_fire_at_obj
    jmp z_enemy_fire_at_obj
z_jumper_probe_landing:
; 3:A1D9 ld   a,(ix+003h)
    ldy #$03
    lda (zIX),y
; 3:A1DC add  a,l
    clc
    adc zL0
; 3:A1DD ld   e,a
    sta zE0
; 3:A1DE ld   a,(ix+005h)
    ldy #$05
    lda (zIX),y
; 3:A1E1 add  a,h
    clc
    adc zH0
; 3:A1E2 ld   d,a
    sta zD0
; 3:A1E3 call terrain_attr_at
    jsr z_terrain_attr_at
; 3:A1E6 cp   000h
    cmp #$00
; 3:A1E8 ret  z
    bne r649
    bcs n650a
    sec
    bra n650b
n650a: clc
n650b:
    rts
r649:
; 3:A1E9 cp   020h
    cmp #$20
; 3:A1EB ret  z
    bne r651
    bcs n652a
    sec
    bra n652b
n652a: clc
n652b:
    rts
r651:
; 3:A1EC scf
; 3:A1ED ret
    sec
    rts
z_orbit_position:
; 3:A40A ld   a,004h
    lda #$04
; 3:A40C add  a,(ix+018h)
    ldy #$18
    clc
    adc (zIX),y
; 3:A40F ld   (ix+018h),a
    sta (zIX),y
; 3:A412 call sine_quarter_lookup
    jsr z_sine_quarter_lookup
; 3:A415 add  a,(ix+01ah)
    ldy #$1A
    clc
    adc (zIX),y
; 3:A418 ld   (ix+003h),a
    ldy #$03
    sta (zIX),y
; 3:A41B bit  0,(ix+017h)
    ldy #$17
    lda (zIX),y
    and #$01
; 3:A41F ld   a,040h
    php
    lda #$40
    plp
; 3:A421 jr   z,L_A425
    beq z_L_A425
; 3:A423 ld   a,0c0h
    lda #$C0
z_L_A425:
; 3:A425 add  a,(ix+018h)
    ldy #$18
    clc
    adc (zIX),y
; 3:A428 call sine_quarter_lookup
    jsr z_sine_quarter_lookup
; 3:A42B add  a,(ix+01bh)
    ldy #$1B
    clc
    adc (zIX),y
; 3:A42E ld   (ix+005h),a
    ldy #$05
    sta (zIX),y
; 3:A431 ret
    rts
z_sine_quarter_lookup:
; 3:A432 ld   c,a
    sta zC0
; 3:A433 bit  6,a
    bit #$40
; 3:A435 jr   z,L_A438
    beq z_L_A438
; 3:A437 cpl
    eor #$FF
z_L_A438:
; 3:A438 and  03fh
    and #$3F
; 3:A43A ld   hl,tbl_sine
    ldx #<(d_tbl_sine)
    stx zL0
    ldx #>(d_tbl_sine)
    stx zH0
; 3:A43D call add_hl_a
    jsr z_add_hl_a
; 3:A440 ld   a,(hl)
    lda (zHL0)
; 3:A441 srl  a
    lsr a
; 3:A443 srl  a
    lsr a
; 3:A445 bit  7,c
    tst #$80,zC0
; 3:A447 ret  z
    bne r653
    rts
r653:
; 3:A448 neg
    eor #$FF
    inc a
; 3:A44A ret
    rts
z_obj_a0f_reload_fire_timer:
; 3:A469 ld   a,(g_rank)
    lda $25AA
; 3:A46C srl  a
    lsr a
; 3:A46E sub  017h
    sec
    sbc #$17
; 3:A470 neg
    eor #$FF
    inc a
; 3:A472 ld   (ix+01fh),a
    ldy #$1F
    sta (zIX),y
; 3:A475 ret
    rts
z_obj_a0f_reload_fire_timer_x:
; 3:A469 ld   a,(g_rank)
    lda $25AA
; 3:A46C srl  a
    lsr a
; 3:A46E sub  017h
    sec
    sbc #$17
; 3:A470 neg
    eor #$FF
    inc a
; 3:A472 ld   (ix+01fh),a
    ldy #$1F
    sta (zIX),y
; 3:A475 ret
    rts
z_obj_a0f_update_hitbox_kind:
; 3:A4B0 ld   a,(ix+001h)
    ldy #$01
    lda (zIX),y
; 3:A4B3 sub  002h
    sec
    sbc #$02
; 3:A4B5 cp   004h
    cmp #$04
; 3:A4B7 jr   nc,L_A4C7
    bcs z_L_A4C7
; 3:A4B9 ld   a,(ix+017h)
    ldy #$17
    lda (zIX),y
; 3:A4BC sub  004h
    sec
    sbc #$04
; 3:A4BE cp   018h
    cmp #$18
; 3:A4C0 jr   nc,L_A4C7
    bcs z_L_A4C7
; 3:A4C2 set  0,(ix+074h)
    ldy #$74
    lda (zIX),y
    ora #$01
    sta (zIX),y
; 3:A4C6 ret
    rts
z_L_A4C7:
; 3:A4C7 xor  a
    cla
; 3:A4C8 ld   (ix+074h),a
    ldy #$74
    sta (zIX),y
; 3:A4CB ret
    rts
z_obj_a0f_set_shape_by_state:
; 3:A4CC ld   c,01ch
    ldx #$1C
    stx zC0
; 3:A4CE ld   a,(ix+001h)
    ldy #$01
    lda (zIX),y
; 3:A4D1 cp   002h
    cmp #$02
; 3:A4D3 jr   c,L_A4D7
    bcc z_L_A4D7
; 3:A4D5 ld   c,01dh
    ldx #$1D
    stx zC0
z_L_A4D7:
; 3:A4D7 ld   (ix+010h),c
    ldy #$10
    lda zC0
    sta (zIX),y
; 3:A4DA ret
    rts
z_obj_a0f_fire_tick:
; 3:A4DB ld   a,(ix+001h)
; 3:A4DE ret  z
    bne r654
    rts
r654:
; 3:A4DF dec  (ix+01fh)
    ldy #$1F
    lda (zIX),y
    dec a
    sta (zIX),y
; 3:A4E2 ret  nz
    beq r655
    rts
r655:
; 3:A4E3 push ix
    ldx zIX+1
    phx
    ldx zIX
    phx
; 3:A4E5 call enemy_fire_at_obj_not_near
    jsr z_enemy_fire_at_obj_not_near
; 3:A4E8 pop  ix
    plx
    stx zIX
    plx
    stx zIX+1
; 3:A4EA jp   obj_a0f_reload_fire_timer
    bra z_obj_a0f_reload_fire_timer
z_hopper_try_horizontal:
; 3:A52A ld   a,(g_player_x)
    lda $2609
; 3:A52D cp   (ix+003h)
    ldy #$03
    cmp (zIX),y
; 3:A530 jr   c,L_A53C
    bcc z_L_A53C
; 3:A532 ld   a,003h
    lda #$03
; 3:A534 call hopper_try_dir
    jsr z_hopper_try_dir
; 3:A537 ret  c
    bcc r656
    sec
    rts
r656:
; 3:A538 ld   c,005h
    ldx #$05
    stx zC0
; 3:A53A jr   L_A55F
    jmp z_L_A55F
z_L_A53C:
; 3:A53C ld   a,002h
    lda #$02
; 3:A53E call hopper_try_dir
    jsr z_hopper_try_dir
; 3:A541 ret  c
    bcc r657
    sec
    rts
r657:
; 3:A542 ld   c,004h
    ldx #$04
    stx zC0
; 3:A544 jr   L_A55F
    jmp z_L_A55F
z_hopper_try_vertical_toward_player:
; 3:A546 ld   a,(g_player_y)
    lda $260B
; 3:A549 cp   (ix+003h)
    ldy #$03
    cmp (zIX),y
; 3:A54C jr   c,L_A558
    bcc z_L_A558
; 3:A54E ld   a,001h
    lda #$01
; 3:A550 call hopper_try_dir
    jsr z_hopper_try_dir
; 3:A553 ret  c
    bcc r658
    sec
    rts
r658:
; 3:A554 ld   c,003h
    ldx #$03
    stx zC0
; 3:A556 jr   L_A55F
    jmp z_L_A55F
z_L_A558:
; 3:A558 xor  a
    cla
; 3:A559 call hopper_try_dir
    jsr z_hopper_try_dir
; 3:A55C ret  c
    bcc r659
    sec
    rts
r659:
; 3:A55D ld   c,002h
    ldx #$02
    stx zC0
    jmp z_L_A55F
z_hopper_try_dir:
; 3:A59D ld   (g_scratch),a
    sta $3F00
; 3:A5A0 ld   c,060h
    ldx #$60
    stx zC0
; 3:A5A2 call hopper_probe_spot_attr28
    jsr z_hopper_probe_spot_attr28
; 3:A5A5 ld   a,000h
    cla
; 3:A5A7 ret  nc
    bcs r660
    clc
    rts
r660:
; 3:A5A8 ld   a,(g_scratch)
    lda $3F00
; 3:A5AB ld   c,010h
    ldx #$10
    stx zC0
; 3:A5AD call hopper_probe_spot_attr28
    jsr z_hopper_probe_spot_attr28
; 3:A5B0 ld   a,004h
    lda #$04
; 3:A5B2 ret
    rts
z_hopper_probe_spot_attr28:
; 3:A5B3 call hopper_calc_probe_point
    jsr z_hopper_calc_probe_point
; 3:A5B6 ret  c
    bcc r661
    sec
    rts
r661:
; 3:A5B7 call terrain_attr_at
    jsr z_terrain_attr_at
; 3:A5BA cp   028h
    cmp #$28
; 3:A5BC ret  z
    bne r662
    bcs n663a
    sec
    bra n663b
n663a: clc
n663b:
    rts
r662:
; 3:A5BD scf
; 3:A5BE ret
    sec
    rts
z_hopper_calc_probe_point:
; 3:A5BF ld   e,(ix+003h)
    ldy #$03
    sax
    lda (zIX),y
    sta zE0
    sax
; 3:A5C2 ld   d,(ix+005h)
    ldy #$05
    sax
    lda (zIX),y
    sta zD0
    sax
; 3:A5C5 dec  a
    dec a
; 3:A5C6 jr   z,L_A5D2
    beq z_L_A5D2
; 3:A5C8 dec  a
    dec a
; 3:A5C9 jr   z,L_A5D9
    beq z_L_A5D9
; 3:A5CB dec  a
    dec a
; 3:A5CC jr   z,L_A5DD
    beq z_L_A5DD
; 3:A5CE ld   a,e
    lda zE0
; 3:A5CF sub  c
    sec
    sbc zC0
; 3:A5D0 ld   e,a
    sta zE0
; 3:A5D1 ret
    bcs n664a
    sec
    bra n664b
n664a: clc
n664b:
    rts
z_L_A5D2:
; 3:A5D2 ld   a,e
    lda zE0
; 3:A5D3 add  a,c
    clc
    adc zC0
; 3:A5D4 ld   e,a
    sta zE0
; 3:A5D5 cp   0d0h
    cmp #$D0
; 3:A5D7 ccf
; 3:A5D8 ret
    rts
z_L_A5D9:
; 3:A5D9 ld   a,d
    lda zD0
; 3:A5DA sub  c
    sec
    sbc zC0
; 3:A5DB ld   d,a
    sta zD0
; 3:A5DC ret
    bcs n665a
    sec
    bra n665b
n665a: clc
n665b:
    rts
z_L_A5DD:
; 3:A5DD ld   a,d
    lda zD0
; 3:A5DE add  a,c
    clc
    adc zC0
; 3:A5DF ld   d,a
    sta zD0
; 3:A5E0 ret
    rts
z_turret10_set_step_shape:
; 3:A696 ld   hl,tbl_objA10_shape_step
    ldx #<(d_tbl_objA10_shape_step)
    stx zL0
    ldx #>(d_tbl_objA10_shape_step)
    stx zH0
; 3:A699 ld   a,(ix+017h)
    ldy #$17
    lda (zIX),y
; 3:A69C call add_hl_a
    jsr z_add_hl_a
; 3:A69F ld   a,(hl)
    lda (zHL0)
; 3:A6A0 ld   (ix+010h),a
    ldy #$10
    sta (zIX),y
; 3:A6A3 ld   (ix+011h),004h
    ldy #$11
    lda #$04
    sta (zIX),y
; 3:A6A7 ret
    rts
z_wander_advance_choice_counter:
; 3:A72A ld   a,(ix+07bh)
    ldy #$7B
    lda (zIX),y
; 3:A72D inc  a
    inc a
; 3:A72E and  003h
    and #$03
; 3:A730 ld   (ix+07bh),a
    sta (zIX),y
; 3:A733 ret
    rts
z_obj_a11_fire_tick:
; 3:A734 dec  (ix+061h)
    ldy #$61
    lda (zIX),y
    dec a
    sta (zIX),y
; 3:A737 ret  nz
    beq r666
    rts
r666:
; 3:A738 ld   b,030h
    ldx #$30
    stx zB0
; 3:A73A call fire_timer_reload
    jsr z_fire_timer_reload
; 3:A73D jp   enemy_fire_at_obj
    jmp z_enemy_fire_at_obj
z_wander_choose_dir:
; 3:A74B call wander_advance_choice_counter
    jsr z_wander_advance_choice_counter
; 3:A74E ld   a,(ix+07bh)
    ldy #$7B
    lda (zIX),y
; 3:A751 or   a
; 3:A752 jr   nz,L_A782
    bne z_L_A782
; 3:A754 call wander_turn_toward_player_x
    jsr z_wander_turn_toward_player_x
; 3:A757 ret  nz
    beq r667
    rts
r667:
; 3:A758 call wander_turn_toward_player_y
    jsr z_wander_turn_toward_player_y
; 3:A75B ret  nz
    beq r668
    rts
r668:
; 3:A75C jr   wander_turn_toward_player_x
    jmp z_wander_turn_toward_player_x
z_L_A782:
; 3:A782 call rnd
    jsr z_rnd
; 3:A785 and  007h
    and #$07
; 3:A787 call jump_inline_table
    asl a
    tax
    jmp (t_3_A787,x)
z_wander_step_check_wall:
; 3:A7CB ld   (ix+006h),001h
    ldy #$06
    lda #$01
    sta (zIX),y
; 3:A7CF ld   b,008h
    ldx #$08
    stx zB0
; 3:A7D1 ld   a,(ix+008h)
    ldy #$08
    lda (zIX),y
; 3:A7D4 add  a,b
    clc
    adc zB0
; 3:A7D5 ld   l,a
    sta zL0
; 3:A7D6 ld   a,(ix+00ah)
    ldy #$0A
    lda (zIX),y
; 3:A7D9 add  a,b
    clc
    adc zB0
; 3:A7DA ld   h,a
    sta zH0
; 3:A7DB ld   e,(ix+003h)
    ldy #$03
    lda (zIX),y
    sta zE0
; 3:A7DE ld   d,(ix+005h)
    ldy #$05
    lda (zIX),y
    sta zD0
; 3:A7E1 add  hl,de
    clc
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
; 3:A7E2 push de
    ldx zD0
    phx
    ldx zE0
    phx
; 3:A7E3 ex   de,hl
    ldx zL0
    stx zE0
    ldx zH0
    stx zD0
; 3:A7E4 call terrain_solid_at
    jsr z_terrain_solid_at
; 3:A7E7 pop  de
    plx
    stx zE0
    plx
    stx zD0
; 3:A7E8 jr   c,L_A7FC
    bcs z_L_A7FC
; 3:A7EA ld   b,0f8h
    ldx #$F8
    stx zB0
; 3:A7EC ld   a,(ix+008h)
    ldy #$08
    lda (zIX),y
; 3:A7EF add  a,b
    clc
    adc zB0
; 3:A7F0 ld   l,a
    sta zL0
; 3:A7F1 ld   a,(ix+00ah)
    ldy #$0A
    lda (zIX),y
; 3:A7F4 add  a,b
    clc
    adc zB0
; 3:A7F5 ld   h,a
    sta zH0
; 3:A7F6 add  hl,de
    clc
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
; 3:A7F7 ex   de,hl
    ldx zL0
    stx zE0
    ldx zH0
    stx zD0
; 3:A7F8 call terrain_solid_at
    jsr z_terrain_solid_at
; 3:A7FB ret  nc
    bcs r669
    clc
    rts
r669:
z_L_A7FC:
; 3:A7FC xor  a
    cla
; 3:A7FD ld   (ix+006h),a
    ldy #$06
    sta (zIX),y
; 3:A800 scf
; 3:A801 ret
    sec
    rts
z_obj_a14_reached_side_edge:
; 3:A86B ld   a,(ix+005h)
    ldy #$05
    lda (zIX),y
; 3:A86E bit  7,(ix+00ah)
    ldy #$0A
    sax
    lda (zIX),y
    bit #$80
    sax
; 3:A872 jr   z,L_A877
    beq z_L_A877
; 3:A874 cp   020h
    cmp #$20
; 3:A876 ret
    bcs n670a
    sec
    bra n670b
n670a: clc
n670b:
    rts
z_L_A877:
; 3:A877 cp   0e0h
    cmp #$E0
; 3:A879 ccf
; 3:A87A ret
    rts
z_obj_a_reload_fire_delay_30:
; 3:A88B ld   c,030h
    ldx #$30
    stx zC0
z_obj_a_set_random_fire_delay:
; 3:A88D ld   a,r
    jsr r_reg
; 3:A88F and  007h
    and #$07
; 3:A891 add  a,c
    clc
    adc zC0
; 3:A892 ld   c,a
    sta zC0
; 3:A893 ld   a,(g_rank)
    lda $25AA
; 3:A896 add  a,a
    asl a
; 3:A897 sub  c
    sec
    sbc zC0
; 3:A898 neg
    eor #$FF
    inc a
; 3:A89A ld   c,a
    sta zC0
; 3:A89B cp   006h
    cmp #$06
; 3:A89D jp   p,L_A8A2
    bpl z_L_A8A2
; 3:A8A0 ld   c,006h
    ldx #$06
    stx zC0
z_L_A8A2:
; 3:A8A2 ld   (ix+017h),c
    ldy #$17
    lda zC0
    sta (zIX),y
; 3:A8A5 ret
    rts
z_obj_a_set_random_fire_delay_x:
; 3:A88D ld   a,r
    jsr r_reg
; 3:A88F and  007h
    and #$07
; 3:A891 add  a,c
    clc
    adc zC1
; 3:A892 ld   c,a
    sta zC1
; 3:A893 ld   a,(g_rank)
    lda $25AA
; 3:A896 add  a,a
    asl a
; 3:A897 sub  c
    sec
    sbc zC1
; 3:A898 neg
    eor #$FF
    inc a
; 3:A89A ld   c,a
    sta zC1
; 3:A89B cp   006h
    cmp #$06
; 3:A89D jp   p,L_A8A2
    bpl z_L_A8A2_x
; 3:A8A0 ld   c,006h
    ldx #$06
    stx zC1
z_L_A8A2_x:
; 3:A8A2 ld   (ix+017h),c
    ldy #$17
    lda zC1
    sta (zIX),y
; 3:A8A5 ret
    rts
z_objA_load_tpl_and_column:
; 3:A8A6 call obj_load_motion_template
    jsr z_obj_load_motion_template
z_obj_a12_init_common:
; 3:A8A9 ld   c,010h
    ldx #$10
    stx zC0
; 3:A8AB call obj_a_set_random_fire_delay
    jsr z_obj_a_set_random_fire_delay
; 3:A8AE ld   hl,objA12_box
    ldx #<(d_objA12_box)
    stx zL0
    ldx #>(d_objA12_box)
    stx zH0
; 3:A8B1 call obj_set_hitbox
    jsr z_obj_set_hitbox
z_objA_set_column_x:
; 3:A8B4 ld   hl,g_objA12_x_idx
    ldx #<($3D38)
    stx zL0
    ldx #>($3D38)
    stx zH0
; 3:A8B7 inc  (hl)
    lda (zHL0)
    inc a
    sta (zHL0)
; 3:A8B8 ld   a,(hl)
    lda (zHL0)
; 3:A8B9 and  003h
    and #$03
; 3:A8BB ld   hl,tbl_objA_column_x
    ldx #<(d_tbl_objA_column_x)
    stx zL0
    ldx #>(d_tbl_objA_column_x)
    stx zH0
; 3:A8BE call add_hl_a
    jsr z_add_hl_a
; 3:A8C1 ld   a,(hl)
    lda (zHL0)
; 3:A8C2 ld   (ix+005h),a
    ldy #$05
    sta (zIX),y
; 3:A8C5 jp   free_if_near_after_column_change
    jmp z_free_if_near_after_column_change
z_objA_load_tpl_and_column_x:
; 3:A8A6 call obj_load_motion_template
    jsr z_obj_load_motion_template_x
z_obj_a12_init_common_x:
; 3:A8A9 ld   c,010h
    ldx #$10
    stx zC1
; 3:A8AB call obj_a_set_random_fire_delay
    jsr z_obj_a_set_random_fire_delay_x
; 3:A8AE ld   hl,objA12_box
    ldx #<(d_objA12_box)
    stx zL1
    ldx #>(d_objA12_box)
    stx zH1
; 3:A8B1 call obj_set_hitbox
    jsr z_obj_set_hitbox_x
z_objA_set_column_x_x:
; 3:A8B4 ld   hl,g_objA12_x_idx
    ldx #<($3D38)
    stx zL1
    ldx #>($3D38)
    stx zH1
; 3:A8B7 inc  (hl)
    lda (zHL1)
    inc a
    sta (zHL1)
; 3:A8B8 ld   a,(hl)
    lda (zHL1)
; 3:A8B9 and  003h
    and #$03
; 3:A8BB ld   hl,tbl_objA_column_x
    ldx #<(d_tbl_objA_column_x)
    stx zL1
    ldx #>(d_tbl_objA_column_x)
    stx zH1
; 3:A8BE call add_hl_a
    jsr z_add_hl_a_x
; 3:A8C1 ld   a,(hl)
    lda (zHL1)
; 3:A8C2 ld   (ix+005h),a
    ldy #$05
    sta (zIX),y
; 3:A8C5 jp   free_if_near_after_column_change
    jmp z_free_if_near_after_column_change_x
z_obj_a15_shake_x:
; 3:A98F ld   a,(g_play_frame_counter)
    lda $25B0
; 3:A992 and  002h
    and #$02
; 3:A994 ld   a,001h
    php
    lda #$01
    plp
; 3:A996 jr   z,L_A99A
    beq z_L_A99A
; 3:A998 neg
    eor #$FF
    inc a
z_L_A99A:
; 3:A99A add  a,(ix+005h)
    ldy #$05
    clc
    adc (zIX),y
; 3:A99D ld   (ix+005h),a
    sta (zIX),y
; 3:A9A0 ret
    rts
z_obj_a_probe_solid_16px_above:
; 3:AC41 ld   d,(ix+005h)
    ldy #$05
    lda (zIX),y
    sta zD0
; 3:AC44 ld   a,0f0h
    lda #$F0
; 3:AC46 add  a,(ix+003h)
    ldy #$03
    clc
    adc (zIX),y
; 3:AC49 ld   e,a
    sta zE0
; 3:AC4A call terrain_solid_at
    jsr z_terrain_solid_at
; 3:AC4D ret
    rts
d_objA01_param_0:
m_2_99CD:
    .byte $52,$03,$00,$00,$00,$AB,$FF,$55,$00,$01,$10
d_objA01_param_1:
m_2_99D8:
    .byte $6A,$04,$00,$00,$00,$8F,$FF,$71,$00,$01,$0C
d_objA01_param_2:
m_2_99E3:
    .byte $8C,$05,$00,$00,$00,$72,$FF,$8E,$00,$01,$0A
d_objA01_box:
m_2_99EE:
    .byte $ED,$F5,$18,$15
d_objA02_box:
m_2_9B13:
    .byte $ED,$F5,$18,$15
d_objA03_box:
m_2_9BCE:
    .byte $ED,$F5,$18,$15
d_objA04_param:
m_2_9C46:
    .byte $00,$02,$00,$00,$00,$00,$00,$00,$00,$08,$20
d_objA04_box:
m_2_9C51:
    .byte $DD,$F5,$28,$15
d_objA05_param:
m_2_9D16:
    .byte $00,$02,$00,$00,$00,$00,$00,$00,$00,$0A,$08
d_objA05_box:
m_2_9D21:
    .byte $ED,$F5,$18,$15
d_objA05_colours:
m_2_9D42:
    .byte $0A,$4D
d_objA06_param:
m_2_9D5F:
    .byte $00,$06,$00,$00,$00,$00,$00,$00,$00,$22,$04
d_objA06_box:
m_2_9D6A:
    .byte $ED,$F5,$18,$15
d_tbl_objA06_shot_speed_0:
m_2_9DC9:
    .byte $00,$00,$00,$02
m_2_9DCD:
    .byte $6B,$01,$6B,$01
m_2_9DD1:
    .byte $95,$FE,$6B,$01
m_2_9DD5:
    .byte $00,$02,$00,$00
d_tbl_objA06_shot_speed_1:
m_2_9DD9:
    .byte $00,$00,$00,$FE
m_2_9DDD:
    .byte $6B,$01,$95,$FE
m_2_9DE1:
    .byte $95,$FE,$95,$FE
m_2_9DE5:
    .byte $00,$FE,$00,$00
d_objA07_param:
m_2_9E2C:
    .byte $80,$01,$00,$00,$00,$00,$00,$00,$00,$0E,$20
d_objA07_box:
m_2_9E37:
    .byte $ED,$F5,$18,$15
d_objA09_param:
m_2_9F0F:
    .byte $00,$02,$00,$00,$00,$00,$00,$00,$00,$12,$0A
d_unused_9F1A:
m_2_9F1A:
    .byte $00
d_objA09_box:
m_2_9F1B:
    .byte $ED,$F5,$18,$15
d_objA09_turn_param:
m_2_9F52:
    .byte $00,$FE,$00,$01,$01,$38,$00,$00,$00,$13,$14
d_objA_param_A04F:
m_3_A04F:
    .byte $00,$00,$80,$04,$01,$00,$00,$00,$00,$14,$40
d_objA_box_A05A:
m_3_A05A:
    .byte $ED,$F5,$18,$15
d_objA0C_param:
m_3_A12B:
    .byte $00,$01,$00,$00,$00,$00,$00,$00,$00,$16,$10
d_objA0C_box:
m_3_A136:
    .byte $ED,$F5,$18,$15
d_tbl_jump_arc_22:
m_3_A28E:
    .byte $F7,$FB,$FC,$FC,$FE,$FE,$FE,$FE,$FF,$FF,$00,$00,$01,$01,$02,$02
m_3_A29E:
    .byte $02,$02,$04,$04,$05,$09
d_tbl_jump_arc_32:
m_3_A2A4:
    .byte $FA,$FC,$FD,$FD,$FE,$FD,$FE,$FE,$FE,$FF,$FF,$FF,$FF,$00,$FF,$00
m_3_A2B4:
    .byte $00,$01,$00,$01,$01,$01,$01,$02,$02,$02,$03,$02,$03,$03,$04,$06
d_tbl_jump_arc_22b:
m_3_A2C4:
    .byte $F8,$FA,$FB,$FC,$FE,$FE,$FE,$FE,$FE,$FE,$FE,$FE,$FF,$FF,$FF,$FF
m_3_A2D4:
    .byte $FF,$00,$01,$02,$02,$02
d_tbl_jump_arc_32b:
m_3_A2DA:
    .byte $F8,$F9,$F9,$FA,$FA,$FA,$FB,$FB,$FB,$FB,$FB,$FB,$FC,$FC,$FC,$FC
m_3_A2EA:
    .byte $FC,$FD,$FD,$FD,$FD,$FD,$FD,$FE,$FF,$00,$01,$02,$02,$03,$03,$04
d_tbl_jump_arc_8:
m_3_A2FA:
    .byte $FC,$FE,$FF,$00,$00,$01,$02,$04
d_tbl_jump_arc_8b:
m_3_A302:
    .byte $FA,$FB,$FB,$FD,$FE,$00,$03,$03
d_tbl_jump_arc_8c:
m_3_A30A:
    .byte $FD,$FD,$00,$02,$03,$05,$05,$06
d_objA0D_box:
m_3_A33E:
    .byte $ED,$F5,$18,$15
d_objA0E_param:
m_3_A39F:
    .byte $00,$FC,$00,$00,$00,$00,$00,$00,$00,$1A,$20
d_objA0E_box:
m_3_A3AA:
    .byte $ED,$F5,$18,$15
d_objA0F_param:
m_3_A476:
    .byte $00,$01,$00,$00,$00,$00,$00,$00,$00,$1C,$14
d_objA0F_box:
m_3_A481:
    .byte $DD,$F5,$28,$15
d_tbl_hopper_dir_order:
m_3_A58D:
    .byte $00,$01,$02,$03
m_3_A591:
    .byte $03,$01,$02,$00
m_3_A595:
    .byte $01,$03,$00,$02
m_3_A599:
    .byte $02,$00,$03,$01
d_objA10_box:
m_3_A627:
    .byte $ED,$F5,$18,$15
d_objA11_param:
m_3_A6D0:
    .byte $80,$01,$00,$00,$00,$00,$00,$00,$00,$22,$10
d_objA11_box:
m_3_A6DB:
    .byte $ED,$F5,$18,$15
d_tbl_wander_velocity:
m_3_A7BB:
    .word $0000
m_3_A7BD:
    .word $FE00
d_tbl_wander_velocity_1:
m_3_A7BF:
    .word $0000
m_3_A7C1:
    .word $0200
d_tbl_wander_velocity_2:
m_3_A7C3:
    .word $0200
m_3_A7C5:
    .word $0000
d_tbl_wander_velocity_3:
m_3_A7C7:
    .word $FE00
m_3_A7C9:
    .word $0000
d_objA14_param:
m_3_A837:
    .byte $80,$FE,$00,$00,$00,$00,$00,$00,$00,$28,$00
d_tbl_objA13_variant:
m_3_A8F8:
    .byte $18,$50,$30
m_3_A8FB:
    .byte $28,$70,$D0
m_3_A8FE:
    .byte $18,$50,$D0
m_3_A901:
    .byte $28,$70,$30
d_objA13_box:
m_3_A904:
    .byte $ED,$F5,$18,$15
d_objA15_param:
m_3_A935:
    .byte $00,$00,$00,$04,$00,$00,$00,$00,$00,$2A,$10
d_objA15_box:
m_3_A940:
    .byte $F1,$F8,$10,$10
d_objA16_box:
m_3_A9DA:
    .byte $ED,$F5,$18,$15
d_objA1A_param:
m_3_AAF8:
    .byte $00,$03,$00,$04,$00,$00,$00,$00,$00,$5A,$00
d_tbl_objA01_anim:
m_2_9AB3:
    .byte $01,$02,$03,$04
d_tbl_objA10_shape_step:
m_3_A6A8:
    .byte $21,$20,$1F,$1E
d_objA12_box:
m_3_A8C8:
    .byte $ED,$F5,$18,$15
d_tbl_objA_column_x:
m_3_A8CC:
    .byte $30,$50,$B0,$D0
.segment "OV_BOSS"
z_objA_init_2A:
; 3:AD77 ld   hl,objA2A_box
    ldx #<(d_objA2A_box)
    stx zL0
    ldx #>(d_objA2A_box)
    stx zH0
; 3:AD7A call obj_set_hitbox
    jsr z_obj_set_hitbox
; 3:AD7D ld   (ix+006h),000h
    ldy #$06
    sax
    cla
    sta (zIX),y
    sax
; 3:AD81 ld   (ix+010h),04dh
    ldy #$10
    sax
    lda #$4D
    sta (zIX),y
    sax
; 3:AD85 ld   (ix+011h),008h
    ldy #$11
    sax
    lda #$08
    sta (zIX),y
    sax
; 3:AD89 ret
    rts
z_objA_upd_2A:
; 3:AD8E call objA_shootable_no_score
    jsr z_objA_shootable_no_score
; 3:AD91 ld   bc,04d01h
    ldx #<($4D01)
    stx zC0
    ldx #>($4D01)
    stx zB0
; 3:AD94 call anim_two_frames
    jsr z_anim_two_frames
; 3:AD97 ld   a,(ix+001h)
    ldy #$01
    lda (zIX),y
; 3:AD9A dec  a
    dec a
; 3:AD9B ret  z
    bne r671
    rts
r671:
; 3:AD9C call scroll_follow_y
    jsr z_scroll_follow_y
; 3:AD9F dec  (ix+011h)
    ldy #$11
    lda (zIX),y
    dec a
    sta (zIX),y
; 3:ADA2 ret  nz
    beq r672
    rts
r672:
; 3:ADA3 inc  (ix+001h)
    ldy #$01
    lda (zIX),y
    inc a
    sta (zIX),y
; 3:ADA6 inc  (ix+006h)
    ldy #$06
    lda (zIX),y
    inc a
    sta (zIX),y
; 3:ADA9 ld   a,060h
    lda #$60
; 3:ADAB jp   aim_velocity_at_player
    jmp z_aim_velocity_at_player
z_objA_init_2B:
; 3:ADAE ld   hl,objA2B_box
    ldx #<(d_objA2B_box)
    stx zL0
    ldx #>(d_objA2B_box)
    stx zH0
; 3:ADB1 call obj_set_hitbox
    jsr z_obj_set_hitbox
; 3:ADB4 ld   (ix+010h),03ch
    ldy #$10
    lda #$3C
    sta (zIX),y
; 3:ADB8 ld   a,058h
    lda #$58
; 3:ADBA jp   aim_velocity_at_player
    jmp z_aim_velocity_at_player
z_objA_upd_2B:
; 3:ADC1 jp   objA_shootable_no_score
    bra z_objA_shootable_no_score
z_objA_init_30:
; 3:ADC4 ld   bc,02810h
    ldx #<($2810)
    stx zC0
    ldx #>($2810)
    stx zB0
; 3:ADC7 call free_if_within_bc
    jsr z_free_if_within_bc
; 3:ADCA ld   hl,objA30_box
    ldx #<(d_objA30_box)
    stx zL0
    ldx #>(d_objA30_box)
    stx zH0
; 3:ADCD call obj_set_hitbox
    jsr z_obj_set_hitbox
; 3:ADD0 ld   a,(g_stage)
    lda $2581
; 3:ADD3 cp   005h
    cmp #$05
; 3:ADD5 jr   nz,L_ADDB
    bne z_L_ADDB
; 3:ADD7 ld   (ix+025h),00fh
    ldy #$25
    lda #$0F
    sta (zIX),y
z_L_ADDB:
; 3:ADDB jp   objA_30_init_motion
    jmp z_objA_30_init_motion
z_objA_upd_30:
; 3:ADE2 jp   objA_shootable_no_score
    bra z_objA_shootable_no_score
z_objA_shootable_no_score:
; 3:AE55 ld   a,(ix+013h)
    ldy #$13
    lda (zIX),y
; 3:AE58 and  a
; 3:AE59 ret  z
    bne r673
    rts
r673:
; 3:AE5A call obj_apply_damage
    jsr z_obj_apply_damage
; 3:AE5D ret  nc
    bcs r674
    rts
r674:
; 3:AE5E ld   a,011h
    lda #$11
; 3:AE60 call sound_request_filtered
    jsr sound_request_filtered
; 3:AE63 jp   obj_free
    jmp z_obj_free
z_objA_init_21:
; 3:AFA8 ld   hl,objA21_param
    ldx #<(d_objA21_param)
    stx zL0
    ldx #>(d_objA21_param)
    stx zH0
; 3:AFAB call obj_load_motion_template
    jsr z_obj_load_motion_template
; 3:AFAE xor  a
    cla
; 3:AFAF ld   (ix+016h),a
    ldy #$16
    sta (zIX),y
; 3:AFB2 bit  7,(ix+005h)
    ldy #$05
    sax
    lda (zIX),y
    bit #$80
    sax
; 3:AFB6 ret  z
    bne r675
    rts
r675:
; 3:AFB7 ld   (ix+016h),006h
    ldy #$16
    lda #$06
    sta (zIX),y
; 3:AFBB call neg_vy
    jsr z_neg_vy
; 3:AFBE call neg_vx
    jsr z_neg_vx
; 3:AFC1 jp   neg_ay
    jmp z_neg_ay
z_objA_upd_21:
; 3:AFCF ld   bc,04b04h
    ldx #<($4B04)
    stx zC0
    ldx #>($4B04)
    stx zB0
; 3:AFD2 call anim_two_frames
    jsr z_anim_two_frames
; 3:AFD5 ld   b,(ix+001h)
    ldy #$01
    lda (zIX),y
    sta zB0
; 3:AFD8 djnz L_B002
    dec zB0
    bne z_L_B002
; 3:AFDA dec  (ix+011h)
    ldy #$11
    lda (zIX),y
    dec a
    sta (zIX),y
; 3:AFDD jr   nz,L_AFE2
    bne z_L_AFE2
; 3:AFDF jp   obj_free
    jmp z_obj_free
z_L_AFE2:
; 3:AFE2 ld   a,(ix+016h)
    ldy #$16
    lda (zIX),y
; 3:AFE5 add  a,a
    asl a
; 3:AFE6 ld   hl,tbl_objA21_orbit
    ldx #<(d_tbl_objA21_orbit)
    stx zL0
    ldx #>(d_tbl_objA21_orbit)
    stx zH0
; 3:AFE9 call add_hl_a
    jsr z_add_hl_a
; 3:AFEC ld   a,(ix+016h)
    ldy #$16
    lda (zIX),y
; 3:AFEF inc  a
    inc a
; 3:AFF0 cp   00ch
    cmp #$0C
; 3:AFF2 jr   c,L_AFF5
    bcc z_L_AFF5
; 3:AFF4 xor  a
    cla
z_L_AFF5:
; 3:AFF5 ld   (ix+016h),a
    ldy #$16
    sta (zIX),y
; 3:AFF8 ld   a,(hl)
    lda (zHL0)
; 3:AFF9 ld   (ix+003h),a
    ldy #$03
    sta (zIX),y
; 3:AFFC inc  hl
    inc zL0
    bne m676
    inc zH0
m676:
; 3:AFFD ld   a,(hl)
    lda (zHL0)
; 3:AFFE ld   (ix+005h),a
    ldy #$05
    sta (zIX),y
; 3:B001 ret
    rts
z_L_B002:
; 3:B002 dec  (ix+011h)
    ldy #$11
    lda (zIX),y
    dec a
    sta (zIX),y
; 3:B005 ret  nz
    beq r677
    rts
r677:
; 3:B006 xor  a
    cla
; 3:B007 ld   (ix+006h),a
    ldy #$06
    sta (zIX),y
; 3:B00A ld   (ix+00bh),a
    ldy #$0B
    sta (zIX),y
; 3:B00D ld   (ix+011h),038h
    ldy #$11
    lda #$38
    sta (zIX),y
; 3:B011 inc  (ix+001h)
    ldy #$01
    lda (zIX),y
    inc a
    sta (zIX),y
; 3:B014 ret
    rts
z_boss1_control:
; 3:B07F ld   a,(g_boss_step)
    lda $3D01
; 3:B082 dec  a
    dec a
; 3:B083 jr   z,L_B09D
    beq z_L_B09D
; 3:B085 jp   p,boss_end_wait
    bmi *+5
    jmp z_boss_end_wait
; 3:B088 ld   c,039h
    ldx #$39
    stx zC0
; 3:B08A ld   de,08030h
    ldx #<($8030)
    stx zE0
    ldx #>($8030)
    stx zD0
; 3:B08D call object_a_alloc
    jsr z_object_a_alloc
; 3:B090 ld   c,01bh
    ldx #$1B
    stx zC0
; 3:B092 ld   de,08030h
    ldx #<($8030)
    stx zE0
    ldx #>($8030)
    stx zD0
; 3:B095 call object_a_alloc
    jsr z_object_a_alloc
z_L_B098:
; 3:B098 ld   hl,g_boss_step
    ldx #<($3D01)
    stx zL0
    ldx #>($3D01)
    stx zH0
; 3:B09B inc  (hl)
    lda (zHL0)
    inc a
    sta (zHL0)
; 3:B09C ret
    rts
z_L_B09D:
; 3:B09D ld   a,(g_boss_dead)
    lda $3D02
; 3:B0A0 and  a
; 3:B0A1 ret  z
    bne r678
    rts
r678:
; 3:B0A2 call boss_drop_item
    jsr z_boss_drop_item
; 3:B0A5 ld   hl,g_boss_defeated_bits
    ldx #<($3D07)
    stx zL0
    ldx #>($3D07)
    stx zH0
; 3:B0A8 set  0,(hl)
    sax
    lda (zHL0)
    ora #$01
    sta (zHL0)
    sax
; 3:B0AA ld   hl,00064h
    ldx #<($0064)
    stx zL0
    stz zH0
; 3:B0AD call add_score
    jsr z_add_score
; 3:B0B0 ld   a,04fh
    lda #$4F
; 3:B0B2 call sound_request_filtered
    jsr sound_request_filtered
; 3:B0B5 ld   b,006h
    ldx #$06
    stx zB0
; 3:B0B7 ld   hl,tbl_boss1_explosions
    ldx #<(d_tbl_boss1_explosions)
    stx zL0
    ldx #>(d_tbl_boss1_explosions)
    stx zH0
; 3:B0BA call boss_explode_at
    jsr z_boss_explode_at
; 3:B0BD jr   L_B098
    bra z_L_B098
z_objA_init_1B:
; 3:B0CB ld   hl,objA1B_box
    ldx #<(d_objA1B_box)
    stx zL0
    ldx #>(d_objA1B_box)
    stx zH0
; 3:B0CE call obj_set_hitbox_kind3
    jsr z_obj_set_hitbox_kind3
; 3:B0D1 ld   hl,objA1B_param
    ldx #<(d_objA1B_param)
    stx zL0
    ldx #>(d_objA1B_param)
    stx zH0
; 3:B0D4 call obj_load_motion_template
    jsr z_obj_load_motion_template
; 3:B0D7 call boss_hp_carry_apply
    jsr z_boss_hp_carry_apply
; 3:B0DA xor  a
    cla
; 3:B0DB ld   (ix+016h),a
    ldy #$16
    sta (zIX),y
; 3:B0DE ld   (ix+019h),a
    ldy #$19
    sta (zIX),y
; 3:B0E1 ld   (ix+068h),001h
    ldy #$68
    lda #$01
    sta (zIX),y
; 3:B0E5 jp   boss_spawn_intro_pair
    jmp z_boss_spawn_intro_pair
z_objA_upd_1B:
; 3:B0F7 call boss_body_damage
    jsr z_boss_body_damage
; 3:B0FA ld   a,(g_boss_dead)
    lda $3D02
; 3:B0FD and  a
; 3:B0FE ret  nz
    beq r679
    rts
r679:
; 3:B0FF call boss_hp_carry_publish
    jsr z_boss_hp_carry_publish
; 3:B102 ld   a,(ix+001h)
    ldy #$01
    lda (zIX),y
; 3:B105 call jump_inline_table
    asl a
    tax
    jmp (t_3_B105,x)
z_boss1_st0_appear:
; 3:B112 call boss_appear_blink
    jsr z_boss_appear_blink
; 3:B115 ret  z
    bne r680
    rts
r680:
; 3:B116 ld   (ix+006h),001h
    ldy #$06
    lda #$01
    sta (zIX),y
; 3:B11A ld   (ix+011h),009h
    ldy #$11
    lda #$09
    sta (zIX),y
; 3:B11E ld   (ix+074h),000h
    ldy #$74
    cla
    sta (zIX),y
; 3:B122 ret
    rts
z_boss1_st1_move:
; 3:B123 ld   bc,02e08h
    ldx #<($2E08)
    stx zC0
    ldx #>($2E08)
    stx zB0
; 3:B126 call anim_two_frames
    jsr z_anim_two_frames
; 3:B129 ld   a,(ix+00ah)
    ldy #$0A
    lda (zIX),y
; 3:B12C and  a
; 3:B12D jr   z,L_B14E
    beq z_L_B14E
; 3:B12F bit  0,(ix+019h)
    ldy #$19
    lda (zIX),y
    and #$01
; 3:B133 jr   nz,L_B14E
    bne z_L_B14E
; 3:B135 ld   a,(g_player_x)
    lda $2609
; 3:B138 sub  (ix+005h)
    ldy #$05
    sec
    sbc (zIX),y
; 3:B13B add  a,004h
    clc
    adc #$04
; 3:B13D cp   008h
    cmp #$08
; 3:B13F jr   c,L_B187
    bcc z_L_B187
; 3:B141 ld   a,(ix+005h)
    lda (zIX),y
; 3:B144 add  a,034h
    clc
    adc #$34
; 3:B146 cp   068h
    cmp #$68
; 3:B148 jr   nc,L_B14E
    bcs z_L_B14E
; 3:B14A ld   (ix+011h),001h
    ldy #$11
    lda #$01
    sta (zIX),y
z_L_B14E:
; 3:B14E dec  (ix+011h)
    ldy #$11
    lda (zIX),y
    dec a
    sta (zIX),y
; 3:B151 ret  nz
    beq r681
    rts
r681:
; 3:B152 ld   a,(ix+003h)
    ldy #$03
    lda (zIX),y
; 3:B155 cp   048h
    cmp #$48
; 3:B157 ld   c,001h
    ldx #$01
    stx zC0
; 3:B159 jr   c,L_B15D
    bcc z_L_B15D
; 3:B15B ld   c,002h
    ldx #$02
    stx zC0
z_L_B15D:
; 3:B15D ld   a,(ix+005h)
    ldy #$05
    lda (zIX),y
; 3:B160 cp   060h
    cmp #$60
; 3:B162 jr   c,L_B166
    bcc z_L_B166
; 3:B164 set  3,c
    smb3 zC0
z_L_B166:
; 3:B166 cp   0a0h
    cmp #$A0
; 3:B168 jr   nc,L_B16C
    bcs z_L_B16C
; 3:B16A set  2,c
    smb2 zC0
z_L_B16C:
; 3:B16C ld   (ix+016h),c
    ldy #$16
    lda zC0
    sta (zIX),y
; 3:B16F call rnd
    jsr z_rnd
; 3:B172 and  003h
    and #$03
; 3:B174 jp   z,L_B1DC
    bne *+5
    jmp z_L_B1DC
; 3:B177 ld   (ix+00ah),000h
    ldy #$0A
    cla
    sta (zIX),y
; 3:B17B ld   (ix+008h),000h
    ldy #$08
    cla
    sta (zIX),y
z_L_B17F:
; 3:B17F ld   (ix+018h),008h
    ldy #$18
    lda #$08
    sta (zIX),y
; 3:B183 inc  (ix+001h)
    ldy #$01
    lda (zIX),y
    inc a
    sta (zIX),y
; 3:B186 ret
    rts
z_L_B187:
; 3:B187 ld   (ix+001h),003h
    ldy #$01
    lda #$03
    sta (zIX),y
; 3:B18B ld   (ix+006h),000h
    ldy #$06
    cla
    sta (zIX),y
; 3:B18F jr   L_B17F
    bra z_L_B17F
z_boss1_st2_stop_and_fire:
; 3:B191 dec  (ix+018h)
    ldy #$18
    lda (zIX),y
    dec a
    sta (zIX),y
; 3:B194 ld   a,(ix+018h)
    lda (zIX),y
; 3:B197 cp   006h
    cmp #$06
; 3:B199 jr   z,L_B1A6
    beq z_L_B1A6
; 3:B19B ret  nc
    bcc r682
    rts
r682:
; 3:B19C and  a
    ora #$00
; 3:B19D ret  nz
    beq r683
    rts
r683:
; 3:B19E ld   (ix+011h),002h
    ldy #$11
    lda #$02
    sta (zIX),y
; 3:B1A2 inc  (ix+001h)
    ldy #$01
    lda (zIX),y
    inc a
    sta (zIX),y
; 3:B1A5 ret
    rts
z_L_B1A6:
; 3:B1A6 ld   (ix+010h),030h
    ldy #$10
    lda #$30
    sta (zIX),y
; 3:B1AA ld   a,(g_snd_ch0_id)
    lda $2212
; 3:B1AD or   a
; 3:B1AE jr   z,L_B1B5
    beq z_L_B1B5
; 3:B1B0 ld   a,029h
    lda #$29
; 3:B1B2 call sound_request_filtered
    jsr sound_request_filtered
z_L_B1B5:
; 3:B1B5 ld   c,024h
    ldx #$24
    stx zC0
; 3:B1B7 ld   e,(ix+003h)
    ldy #$03
    lda (zIX),y
    sta zE0
; 3:B1BA ld   d,(ix+005h)
    ldy #$05
    lda (zIX),y
    sta zD0
; 3:B1BD jp   object_a_alloc
    jmp z_object_a_alloc
z_boss1_st3_shake_choose_move:
; 3:B1C0 ld   bc,02e08h
    ldx #<($2E08)
    stx zC0
    ldx #>($2E08)
    stx zB0
; 3:B1C3 call anim_two_frames
    jsr z_anim_two_frames
; 3:B1C6 ld   a,(ix+011h)
    ldy #$11
    lda (zIX),y
; 3:B1C9 cp   01ah
    cmp #$1A
; 3:B1CB jr   nc,L_B1DC
    bcs z_L_B1DC
; 3:B1CD bit  2,a
    bit #$04
; 3:B1CF ld   a,004h
    php
    lda #$04
    plp
; 3:B1D1 jr   nz,L_B1D5
    bne z_L_B1D5
; 3:B1D3 neg
    eor #$FF
    inc a
z_L_B1D5:
; 3:B1D5 ld   (ix+00ah),a
    ldy #$0A
    sta (zIX),y
; 3:B1D8 inc  (ix+011h)
    ldy #$11
    lda (zIX),y
    inc a
    sta (zIX),y
; 3:B1DB ret
    rts
z_L_B1DC:
; 3:B1DC ld   (ix+019h),000h
    ldy #$19
    cla
    sta (zIX),y
; 3:B1E0 call rnd
    jsr z_rnd
; 3:B1E3 and  001h
    and #$01
; 3:B1E5 jr   z,L_B209
    beq z_L_B209
; 3:B1E7 call rnd
    jsr z_rnd
; 3:B1EA ld   c,003h
    ldx #$03
    stx zC0
; 3:B1EC and  001h
    and #$01
; 3:B1EE jr   z,L_B1F2
    beq z_L_B1F2
; 3:B1F0 ld   c,00ch
    ldx #$0C
    stx zC0
z_L_B1F2:
; 3:B1F2 ld   a,(ix+016h)
    ldy #$16
    lda (zIX),y
; 3:B1F5 and  c
    and zC0
; 3:B1F6 cp   00ch
    cmp #$0C
; 3:B1F8 jr   c,L_B222
    bcc z_L_B222
; 3:B1FA push af
    pha
    php
; 3:B1FB call rnd
    jsr z_rnd
; 3:B1FE and  001h
    and #$01
; 3:B200 ld   c,008h
    php
    ldx #$08
    stx zC0
    plp
; 3:B202 jr   z,L_B206
    beq z_L_B206
; 3:B204 ld   c,004h
    ldx #$04
    stx zC0
z_L_B206:
; 3:B206 pop  af
    ply
    pla
; 3:B207 jr   L_B219
    bra z_L_B219
z_L_B209:
; 3:B209 ld   a,(g_player_x)
    lda $2609
; 3:B20C ld   c,(ix+005h)
    ldy #$05
    sax
    lda (zIX),y
    sta zC0
    sax
; 3:B20F cp   c
    cmp zC0
; 3:B210 ld   c,004h
    ldx #$04
    stx zC0
; 3:B212 jr   nc,L_B216
    bcs z_L_B216
; 3:B214 ld   c,008h
    ldx #$08
    stx zC0
z_L_B216:
; 3:B216 ld   a,(ix+016h)
    ldy #$16
    lda (zIX),y
z_L_B219:
; 3:B219 and  c
    and zC0
; 3:B21A and  a
; 3:B21B jr   nz,L_B222
    bne z_L_B222
; 3:B21D ld   a,(ix+016h)
    ldy #$16
    lda (zIX),y
; 3:B220 and  003h
    and #$03
z_L_B222:
; 3:B222 bit  0,a
    bit #$01
; 3:B224 ld   hl,rec_boss1_move_0
    php
    ldx #<(d_rec_boss1_move_0)
    stx zL0
    ldx #>(d_rec_boss1_move_0)
    stx zH0
    plp
; 3:B227 jr   nz,L_B23A
    bne z_L_B23A
; 3:B229 bit  1,a
    bit #$02
; 3:B22B ld   hl,rec_boss1_move_1
    php
    ldx #<(d_rec_boss1_move_1)
    stx zL0
    ldx #>(d_rec_boss1_move_1)
    stx zH0
    plp
; 3:B22E jr   nz,L_B23A
    bne z_L_B23A
; 3:B230 bit  2,a
    bit #$04
; 3:B232 ld   hl,rec_boss1_move_2
    php
    ldx #<(d_rec_boss1_move_2)
    stx zL0
    ldx #>(d_rec_boss1_move_2)
    stx zH0
    plp
; 3:B235 jr   nz,L_B23A
    bne z_L_B23A
; 3:B237 ld   hl,rec_boss1_move_3
    ldx #<(d_rec_boss1_move_3)
    stx zL0
    ldx #>(d_rec_boss1_move_3)
    stx zH0
z_L_B23A:
; 3:B23A ld   a,(hl)
    lda (zHL0)
; 3:B23B ld   (ix+008h),a
    ldy #$08
    sta (zIX),y
; 3:B23E inc  hl
    inc zL0
    bne m684
    inc zH0
m684:
; 3:B23F ld   a,(hl)
    lda (zHL0)
; 3:B240 ld   (ix+00ah),a
    ldy #$0A
    sta (zIX),y
; 3:B243 inc  hl
    inc zL0
    bne m685
    inc zH0
m685:
; 3:B244 ld   a,(hl)
    lda (zHL0)
; 3:B245 ld   (ix+011h),a
    ldy #$11
    sta (zIX),y
; 3:B248 ld   (ix+001h),001h
    ldy #$01
    lda #$01
    sta (zIX),y
; 3:B24C ret
    rts
z_boss1_st4_fire_in_line:
; 3:B259 dec  (ix+018h)
    ldy #$18
    lda (zIX),y
    dec a
    sta (zIX),y
; 3:B25C ld   a,(ix+018h)
    lda (zIX),y
; 3:B25F cp   006h
    cmp #$06
; 3:B261 jp   z,L_B1A6
    bne *+5
    jmp z_L_B1A6
; 3:B264 ret  nc
    bcc r686
    rts
r686:
; 3:B265 and  a
    ora #$00
; 3:B266 ret  nz
    beq r687
    rts
r687:
; 3:B267 inc  (ix+019h)
    ldy #$19
    lda (zIX),y
    inc a
    sta (zIX),y
; 3:B26A inc  (ix+006h)
    ldy #$06
    lda (zIX),y
    inc a
    sta (zIX),y
; 3:B26D ld   (ix+001h),001h
    ldy #$01
    lda #$01
    sta (zIX),y
; 3:B271 ret
    rts
z_objA_init_24:
; 3:B272 ld   hl,objA24_box
    ldx #<(d_objA24_box)
    stx zL0
    ldx #>(d_objA24_box)
    stx zH0
; 3:B275 call obj_set_hitbox
    jsr z_obj_set_hitbox
; 3:B278 ld   hl,objA24_param
    ldx #<(d_objA24_param)
    stx zL0
    ldx #>(d_objA24_param)
    stx zH0
; 3:B27B call obj_load_motion_template
    jsr z_obj_load_motion_template
; 3:B27E ld   a,(g_player_x)
    lda $2609
; 3:B281 ld   c,(ix+005h)
    ldy #$05
    sax
    lda (zIX),y
    sta zC0
    sax
; 3:B284 sub  c
    sec
    sbc zC0
; 3:B285 ld   b,000h
    stz zB0
; 3:B287 jr   nc,L_B28C
    bcs z_L_B28C
; 3:B289 neg
    eor #$FF
    inc a
; 3:B28B inc  b
    inc zB0
z_L_B28C:
; 3:B28C cp   020h
    cmp #$20
; 3:B28E jr   c,L_B292
    bcc z_L_B292
; 3:B290 ld   a,020h
    lda #$20
z_L_B292:
; 3:B292 ld   (ix+00eh),a
    ldy #$0E
    sta (zIX),y
; 3:B295 bit  0,b
    tst #$01,zB0
; 3:B297 ret  z
    bne r688
    rts
r688:
; 3:B298 jp   neg_ax
    jmp z_neg_ax
z_objA_upd_24:
; 3:B2AA jp   objA_shootable_no_score
    jmp z_objA_shootable_no_score
z_boss3_control:
; 3:B2AD ld   a,(g_boss_step)
    lda $3D01
; 3:B2B0 dec  a
    dec a
; 3:B2B1 jr   z,L_B2C9
    beq z_L_B2C9
; 3:B2B3 jp   p,boss_end_wait
    bmi *+5
    jmp z_boss_end_wait
; 3:B2B6 ld   c,034h
    ldx #$34
    stx zC0
; 3:B2B8 ld   de,08030h
    ldx #<($8030)
    stx zE0
    ldx #>($8030)
    stx zD0
; 3:B2BB call object_a_alloc
    jsr z_object_a_alloc
; 3:B2BE ld   c,01ch
    ldx #$1C
    stx zC0
; 3:B2C0 ld   de,08030h
    ldx #<($8030)
    stx zE0
    ldx #>($8030)
    stx zD0
; 3:B2C3 call object_a_alloc
    jsr z_object_a_alloc
; 3:B2C6 jp   L_B098
    jmp z_L_B098
z_L_B2C9:
; 3:B2C9 ld   a,(g_boss_dead)
    lda $3D02
; 3:B2CC and  a
; 3:B2CD ret  z
    bne r689
    rts
r689:
; 3:B2CE call boss_drop_item
    jsr z_boss_drop_item
; 3:B2D1 ld   hl,g_boss_defeated_bits
    ldx #<($3D07)
    stx zL0
    ldx #>($3D07)
    stx zH0
; 3:B2D4 set  2,(hl)
    sax
    lda (zHL0)
    ora #$04
    sta (zHL0)
    sax
; 3:B2D6 ld   hl,00064h
    ldx #<($0064)
    stx zL0
    stz zH0
; 3:B2D9 call add_score
    jsr z_add_score
; 3:B2DC ld   a,04fh
    lda #$4F
; 3:B2DE call sound_request_filtered
    jsr sound_request_filtered
; 3:B2E1 ld   b,006h
    ldx #$06
    stx zB0
; 3:B2E3 ld   hl,tbl_boss3_explosions
    ldx #<(d_tbl_boss3_explosions)
    stx zL0
    ldx #>(d_tbl_boss3_explosions)
    stx zH0
; 3:B2E6 call boss_explode_at
    jsr z_boss_explode_at
; 3:B2E9 jp   L_B098
    jmp z_L_B098
z_objA_init_1C:
; 3:B2F8 ld   hl,objA1C_box
    ldx #<(d_objA1C_box)
    stx zL0
    ldx #>(d_objA1C_box)
    stx zH0
; 3:B2FB call obj_set_hitbox_kind3
    jsr z_obj_set_hitbox_kind3
; 3:B2FE ld   hl,objA1C_param
    ldx #<(d_objA1C_param)
    stx zL0
    ldx #>(d_objA1C_param)
    stx zH0
; 3:B301 call obj_load_motion_template
    jsr z_obj_load_motion_template
; 3:B304 call boss_hp_carry_apply
    jsr z_boss_hp_carry_apply
; 3:B307 ld   (ix+017h),000h
    ldy #$17
    cla
    sta (zIX),y
; 3:B30B ld   (ix+016h),034h
    ldy #$16
    lda #$34
    sta (zIX),y
; 3:B30F ld   (ix+068h),001h
    ldy #$68
    lda #$01
    sta (zIX),y
; 3:B313 jp   boss_spawn_intro_pair
    jmp z_boss_spawn_intro_pair
z_objA_upd_1C:
; 3:B325 call boss_body_damage
    jsr z_boss_body_damage
; 3:B328 ld   a,(g_boss_dead)
    lda $3D02
; 3:B32B and  a
; 3:B32C ret  nz
    beq r690
    rts
r690:
; 3:B32D call boss_hp_carry_publish
    jsr z_boss_hp_carry_publish
; 3:B330 ld   b,(ix+001h)
    ldy #$01
    lda (zIX),y
    sta zB0
; 3:B333 djnz L_B39E
    dec zB0
    beq *+5
    jmp z_L_B39E
; 3:B335 dec  (ix+016h)
    ldy #$16
    lda (zIX),y
    dec a
    sta (zIX),y
; 3:B338 jr   z,L_B384
    bne *+5
    jmp z_L_B384
; 3:B33A ld   a,(ix+017h)
    ldy #$17
    lda (zIX),y
; 3:B33D bit  0,a
    bit #$01
; 3:B33F ld   a,(ix+011h)
    php
    ldy #$11
    lda (zIX),y
    plp
; 3:B342 ld   e,a
    sta zE0
; 3:B343 ld   d,000h
    stz zD0
; 3:B345 jr   nz,L_B34D
    bne z_L_B34D
; 3:B347 ld   hl,tbl_boss3_wave_dy
    ldx #<(d_tbl_boss3_wave_dy)
    stx zL0
    ldx #>(d_tbl_boss3_wave_dy)
    stx zH0
; 3:B34A add  hl,de
    clc
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
; 3:B34B jr   L_B352
    bra z_L_B352
z_L_B34D:
; 3:B34D ld   hl,tbl_boss3_wave_dy_last
    ldx #<(d_tbl_boss3_wave_dy_last)
    stx zL0
    ldx #>(d_tbl_boss3_wave_dy_last)
    stx zH0
; 3:B350 sbc  hl,de
    bcs n691a
    sec
    bra n691b
n691a: clc
n691b:
    lda zL0
    sbc zE0
    sta zL0
    lda zH0
    sbc zD0
    sta zH0
z_L_B352:
; 3:B352 ld   a,(hl)
    lda (zHL0)
; 3:B353 add  a,030h
    clc
    adc #$30
; 3:B355 ld   (ix+003h),a
    ldy #$03
    sta (zIX),y
; 3:B358 ld   a,(ix+005h)
    ldy #$05
    lda (zIX),y
; 3:B35B add  a,02bh
    clc
    adc #$2B
; 3:B35D cp   056h
    cmp #$56
; 3:B35F jr   nc,L_B36F
    bcs z_L_B36F
; 3:B361 ld   a,(ix+018h)
    ldy #$18
    lda (zIX),y
; 3:B364 and  a
; 3:B365 jr   nz,L_B373
    bne z_L_B373
; 3:B367 inc  (ix+018h)
    lda (zIX),y
    inc a
    sta (zIX),y
; 3:B36A call neg_vx
    jsr z_neg_vx
; 3:B36D jr   L_B373
    bra z_L_B373
z_L_B36F:
; 3:B36F ld   (ix+018h),000h
    ldy #$18
    cla
    sta (zIX),y
z_L_B373:
; 3:B373 inc  (ix+011h)
    ldy #$11
    lda (zIX),y
    inc a
    sta (zIX),y
; 3:B376 ld   a,(ix+011h)
    lda (zIX),y
; 3:B379 cp   00eh
    cmp #$0E
; 3:B37B ret  c
    bcs r692
    rts
r692:
; 3:B37C ld   (ix+011h),000h
    cla
    sta (zIX),y
; 3:B380 inc  (ix+017h)
    ldy #$17
    lda (zIX),y
    inc a
    sta (zIX),y
; 3:B383 ret
    rts
z_L_B384:
; 3:B384 xor  a
    cla
; 3:B385 inc  (ix+001h)
    ldy #$01
    sax
    lda (zIX),y
    inc a
    sta (zIX),y
    sax
; 3:B388 ld   (ix+006h),a
    ldy #$06
    sta (zIX),y
; 3:B38B ld   (ix+010h),032h
    ldy #$10
    lda #$32
    sta (zIX),y
; 3:B38F ret
    rts
z_L_B39E:
; 3:B39E djnz L_B3CD
    dec zB0
    bne z_L_B3CD
; 3:B3A0 ld   a,(ix+016h)
    ldy #$16
    lda (zIX),y
; 3:B3A3 and  00fh
    and #$0F
; 3:B3A5 ld   d,(ix+005h)
    php
    ldy #$05
    lda (zIX),y
    sta zD0
    plp
; 3:B3A8 ld   e,(ix+003h)
    php
    ldy #$03
    lda (zIX),y
    sta zE0
    plp
; 3:B3AB ld   c,029h
    php
    ldx #$29
    stx zC0
    plp
; 3:B3AD push ix
    php
    ply
    ldx zIX+1
    phx
    ldx zIX
    phx
    phy
    plp
; 3:B3AF call z,object_a_alloc
    bne r693
    jsr z_object_a_alloc
r693:
; 3:B3B2 pop  ix
    plx
    stx zIX
    plx
    stx zIX+1
; 3:B3B4 inc  (ix+016h)
    ldy #$16
    lda (zIX),y
    inc a
    sta (zIX),y
; 3:B3B7 ld   a,(ix+016h)
    lda (zIX),y
; 3:B3BA cp   040h
    cmp #$40
; 3:B3BC ret  c
    bcs r694
    rts
r694:
; 3:B3BD dec  (ix+001h)
    ldy #$01
    lda (zIX),y
    dec a
    sta (zIX),y
; 3:B3C0 ld   (ix+006h),001h
    ldy #$06
    lda #$01
    sta (zIX),y
; 3:B3C4 ld   (ix+010h),031h
    ldy #$10
    lda #$31
    sta (zIX),y
; 3:B3C8 ld   (ix+016h),034h
    ldy #$16
    lda #$34
    sta (zIX),y
; 3:B3CC ret
    rts
z_L_B3CD:
; 3:B3CD call boss_appear_blink
    jsr z_boss_appear_blink
; 3:B3D0 ret  z
    bne r695
    rts
r695:
; 3:B3D1 ld   (ix+074h),000h
    ldy #$74
    cla
    sta (zIX),y
; 3:B3D5 ld   (ix+006h),001h
    ldy #$06
    lda #$01
    sta (zIX),y
; 3:B3D9 ret
    rts
z_objA_init_29:
; 3:B3DA ld   a,(g_snd_ch0_id)
    lda $2212
; 3:B3DD or   a
; 3:B3DE jr   z,L_B3E5
    beq z_L_B3E5
; 3:B3E0 ld   a,02ah
    lda #$2A
; 3:B3E2 call sound_request_filtered
    jsr sound_request_filtered
z_L_B3E5:
; 3:B3E5 ld   hl,objA29_box
    ldx #<(d_objA29_box)
    stx zL0
    ldx #>(d_objA29_box)
    stx zH0
; 3:B3E8 call obj_set_hitbox
    jsr z_obj_set_hitbox
; 3:B3EB ld   hl,objA29_param
    ldx #<(d_objA29_param)
    stx zL0
    ldx #>(d_objA29_param)
    stx zH0
; 3:B3EE call obj_load_motion_template
    jsr z_obj_load_motion_template
; 3:B3F1 ld   a,(g_player_x)
    lda $2609
; 3:B3F4 ld   c,(ix+005h)
    ldy #$05
    sax
    lda (zIX),y
    sta zC0
    sax
; 3:B3F7 cp   c
    cmp zC0
; 3:B3F8 ld   (ix+016h),000h
    ldy #$16
    sax
    cla
    sta (zIX),y
    sax
; 3:B3FC ret  c
    bcs r696
    rts
r696:
; 3:B3FD ld   (ix+016h),001h
    lda #$01
    sta (zIX),y
; 3:B401 call neg_vx
    jsr z_neg_vx
; 3:B404 jp   neg_ax
    jmp z_neg_ax
z_objA_upd_29:
; 3:B416 call objA_shootable_no_score
    jsr z_objA_shootable_no_score
; 3:B419 dec  (ix+011h)
    ldy #$11
    lda (zIX),y
    dec a
    sta (zIX),y
; 3:B41C ret  nz
    beq r697
    rts
r697:
; 3:B41D ld   a,(ix+016h)
    ldy #$16
    lda (zIX),y
; 3:B420 and  a
; 3:B421 ld   a,(g_player_x)
    php
    lda $2609
    plp
; 3:B424 ld   c,(ix+005h)
    php
    ldy #$05
    sax
    lda (zIX),y
    sta zC0
    sax
    plp
; 3:B427 jr   z,L_B435
    beq z_L_B435
; 3:B429 cp   c
    cmp zC0
; 3:B42A ld   a,015h
    lda #$15
; 3:B42C jr   c,L_B430
    bcc z_L_B430
; 3:B42E ld   a,019h
    lda #$19
z_L_B430:
; 3:B430 ld   (ix+011h),a
    ldy #$11
    sta (zIX),y
; 3:B433 jr   L_B43F
    bra z_L_B43F
z_L_B435:
; 3:B435 cp   c
    cmp zC0
; 3:B436 ld   a,019h
    lda #$19
; 3:B438 jr   c,L_B43C
    bcc z_L_B43C
; 3:B43A ld   a,015h
    lda #$15
z_L_B43C:
; 3:B43C ld   (ix+011h),a
    ldy #$11
    sta (zIX),y
z_L_B43F:
; 3:B43F call obj_apply_accel
    jsr z_obj_apply_accel
; 3:B442 jp   neg_ax
    jmp z_neg_ax
z_boss2_control:
; 3:B445 ld   a,(g_boss_step)
    lda $3D01
; 3:B448 dec  a
    dec a
; 3:B449 jr   z,L_B461
    beq z_L_B461
; 3:B44B jp   p,boss_end_wait
    bmi *+5
    jmp z_boss_end_wait
; 3:B44E ld   c,035h
    ldx #$35
    stx zC0
; 3:B450 ld   de,08030h
    ldx #<($8030)
    stx zE0
    ldx #>($8030)
    stx zD0
; 3:B453 call object_a_alloc
    jsr z_object_a_alloc
; 3:B456 ld   c,01dh
    ldx #$1D
    stx zC0
; 3:B458 ld   de,08030h
    ldx #<($8030)
    stx zE0
    ldx #>($8030)
    stx zD0
; 3:B45B call object_a_alloc
    jsr z_object_a_alloc
; 3:B45E jp   L_B098
    jmp z_L_B098
z_L_B461:
; 3:B461 ld   a,(g_boss_dead)
    lda $3D02
; 3:B464 and  a
; 3:B465 ret  z
    bne r698
    rts
r698:
; 3:B466 call boss_drop_item
    jsr z_boss_drop_item
; 3:B469 ld   hl,g_boss_defeated_bits
    ldx #<($3D07)
    stx zL0
    ldx #>($3D07)
    stx zH0
; 3:B46C set  1,(hl)
    sax
    lda (zHL0)
    ora #$02
    sta (zHL0)
    sax
; 3:B46E ld   hl,00064h
    ldx #<($0064)
    stx zL0
    stz zH0
; 3:B471 call add_score
    jsr z_add_score
; 3:B474 ld   a,04fh
    lda #$4F
; 3:B476 call sound_request_filtered
    jsr sound_request_filtered
; 3:B479 ld   hl,tbl_boss2_explosions
    ldx #<(d_tbl_boss2_explosions)
    stx zL0
    ldx #>(d_tbl_boss2_explosions)
    stx zH0
; 3:B47C ld   b,006h
    ldx #$06
    stx zB0
; 3:B47E call boss_explode_at
    jsr z_boss_explode_at
; 3:B481 jp   L_B098
    jmp z_L_B098
z_objA_init_1D:
; 3:B490 ld   hl,objA1D_box
    ldx #<(d_objA1D_box)
    stx zL0
    ldx #>(d_objA1D_box)
    stx zH0
; 3:B493 call obj_set_hitbox_kind3
    jsr z_obj_set_hitbox_kind3
; 3:B496 call boss_hp_carry_apply
    jsr z_boss_hp_carry_apply
; 3:B499 ld   (ix+011h),040h
    ldy #$11
    lda #$40
    sta (zIX),y
; 3:B49D ld   (ix+010h),034h
    ldy #$10
    lda #$34
    sta (zIX),y
; 3:B4A1 ld   (ix+068h),001h
    ldy #$68
    lda #$01
    sta (zIX),y
; 3:B4A5 ld   a,(g_player_x)
    lda $2609
; 3:B4A8 sub  (ix+005h)
    ldy #$05
    sec
    sbc (zIX),y
; 3:B4AB ld   de,00300h
    stz zE0
    ldx #>($0300)
    stx zD0
; 3:B4AE jr   nc,L_B4B3
    bcs z_L_B4B3
; 3:B4B0 ld   de,0fd00h
    ldx #<($FD00)
    stx zE0
    ldx #>($FD00)
    stx zD0
z_L_B4B3:
; 3:B4B3 call set_vx
    jsr z_set_vx
; 3:B4B6 ld   de,00000h
    stz zE0
    stz zD0
; 3:B4B9 call set_vy
    jsr z_set_vy
; 3:B4BC jp   boss_spawn_intro_pair
    jmp z_boss_spawn_intro_pair
z_objA_upd_1D:
; 3:B4C3 call boss_body_damage
    jsr z_boss_body_damage
; 3:B4C6 ld   a,(g_boss_dead)
    lda $3D02
; 3:B4C9 and  a
; 3:B4CA ret  nz
    beq r699
    rts
r699:
; 3:B4CB call boss_hp_carry_publish
    jsr z_boss_hp_carry_publish
; 3:B4CE ld   a,(ix+001h)
    ldy #$01
    lda (zIX),y
; 3:B4D1 dec  a
    dec a
; 3:B4D2 jr   z,L_B4EF
    beq z_L_B4EF
; 3:B4D4 jp   p,L_B515
    bpl z_L_B515
; 3:B4D7 call boss_appear_blink
    jsr z_boss_appear_blink
; 3:B4DA ret  z
    bne r700
    rts
r700:
; 3:B4DB ld   (ix+006h),001h
    ldy #$06
    lda #$01
    sta (zIX),y
; 3:B4DF ld   (ix+011h),040h
    ldy #$11
    lda #$40
    sta (zIX),y
; 3:B4E3 xor  a
    cla
; 3:B4E4 ld   (ix+016h),a
    ldy #$16
    sta (zIX),y
; 3:B4E7 ld   (ix+017h),020h
    ldy #$17
    sax
    lda #$20
    sta (zIX),y
    sax
; 3:B4EB ld   (ix+074h),a
    ldy #$74
    sta (zIX),y
; 3:B4EE ret
    rts
z_L_B4EF:
; 3:B4EF ld   bc,03308h
    ldx #<($3308)
    stx zC0
    ldx #>($3308)
    stx zB0
; 3:B4F2 call anim_two_frames
    jsr z_anim_two_frames
; 3:B4F5 call boss2_attack_substate
    jsr z_boss2_attack_substate
; 3:B4F8 dec  (ix+011h)
    ldy #$11
    lda (zIX),y
    dec a
    sta (zIX),y
; 3:B4FB jr   nz,L_B50B
    bne z_L_B50B
; 3:B4FD call neg_vx
    jsr z_neg_vx
; 3:B500 call rnd
    jsr z_rnd
; 3:B503 and  00fh
    and #$0F
; 3:B505 add  a,a
    asl a
; 3:B506 add  a,040h
    clc
    adc #$40
; 3:B508 ld   (ix+011h),a
    ldy #$11
    sta (zIX),y
z_L_B50B:
; 3:B50B ld   bc,0da26h
    ldx #<($DA26)
    stx zC0
    ldx #>($DA26)
    stx zB0
; 3:B50E ld   de,00300h
    stz zE0
    ldx #>($0300)
    stx zD0
; 3:B511 call bounce_x_between
    jsr z_bounce_x_between
; 3:B514 ret
    rts
z_L_B515:
; 3:B515 dec  (ix+011h)
    ldy #$11
    lda (zIX),y
    dec a
    sta (zIX),y
; 3:B518 ret  nz
    beq r701
    rts
r701:
; 3:B519 dec  (ix+001h)
    ldy #$01
    lda (zIX),y
    dec a
    sta (zIX),y
; 3:B51C ld   (ix+006h),001h
    ldy #$06
    lda #$01
    sta (zIX),y
; 3:B520 ld   (ix+011h),040h
    ldy #$11
    lda #$40
    sta (zIX),y
; 3:B524 ld   (ix+016h),000h
    ldy #$16
    cla
    sta (zIX),y
; 3:B528 call rnd
    jsr z_rnd
; 3:B52B and  00fh
    and #$0F
; 3:B52D add  a,a
    asl a
; 3:B52E add  a,020h
    clc
    adc #$20
; 3:B530 ld   (ix+017h),a
    ldy #$17
    sta (zIX),y
; 3:B533 ret
    rts
z_objA_init_22:
; 3:B5AC ld   hl,objA22_box
    ldx #<(d_objA22_box)
    stx zL0
    ldx #>(d_objA22_box)
    stx zH0
; 3:B5AF call obj_set_hitbox
    jsr z_obj_set_hitbox
; 3:B5B2 ld   (ix+010h),03fh
    ldy #$10
    sax
    lda #$3F
    sta (zIX),y
    sax
; 3:B5B6 ld   de,00500h
    stz zE0
    ldx #>($0500)
    stx zD0
; 3:B5B9 call set_vy
    jsr z_set_vy
; 3:B5BC ld   de,00000h
    stz zE0
    stz zD0
; 3:B5BF jp   set_vx
    jmp z_set_vx
z_objA_init_23:
; 3:B5C6 ld   hl,objA23_box
    ldx #<(d_objA23_box)
    stx zL0
    ldx #>(d_objA23_box)
    stx zH0
; 3:B5C9 call obj_set_hitbox
    jsr z_obj_set_hitbox
; 3:B5CC ld   hl,objA23_param
    ldx #<(d_objA23_param)
    stx zL0
    ldx #>(d_objA23_param)
    stx zH0
; 3:B5CF call obj_load_motion_template
    jsr z_obj_load_motion_template
; 3:B5D2 call cmp_player_x
    jsr z_cmp_player_x
; 3:B5D5 ld   a,(ix+005h)
    ldy #$05
    lda (zIX),y
; 3:B5D8 ld   b,010h
    ldx #$10
    stx zB0
; 3:B5DA jr   nc,L_B5DE
    bcc z_L_B5DE
; 3:B5DC ld   b,0f0h
    ldx #$F0
    stx zB0
z_L_B5DE:
; 3:B5DE add  a,b
    clc
    adc zB0
; 3:B5DF ld   (ix+005h),a
    ldy #$05
    sta (zIX),y
; 3:B5E2 bit  7,b
    tst #$80,zB0
; 3:B5E4 ret  z
    bne r702
    rts
r702:
; 3:B5E5 call neg_vx
    jsr z_neg_vx
; 3:B5E8 jp   neg_ax
    jmp z_neg_ax
z_objA_upd_22:
; 3:B5FA jp   objA_shootable_no_score
    jmp z_objA_shootable_no_score
z_objA_upd_23:
; 3:B5FD ld   a,(ix+013h)
    ldy #$13
    lda (zIX),y
; 3:B600 and  a
; 3:B601 ld   (ix+013h),000h
    cla
    sta (zIX),y
; 3:B605 jr   nz,burst_8way
    beq *+5
    jmp z_burst_8way
; 3:B607 ld   a,(ix+001h)
    ldy #$01
    lda (zIX),y
; 3:B60A dec  a
    dec a
; 3:B60B jr   z,L_B61D
    beq z_L_B61D
; 3:B60D dec  (ix+011h)
    ldy #$11
    lda (zIX),y
    dec a
    sta (zIX),y
; 3:B610 ret  nz
    beq r703
    rts
r703:
; 3:B611 inc  (ix+001h)
    ldy #$01
    lda (zIX),y
    inc a
    sta (zIX),y
; 3:B614 ld   (ix+006h),000h
    ldy #$06
    cla
    sta (zIX),y
; 3:B618 ld   (ix+011h),03ch
    ldy #$11
    lda #$3C
    sta (zIX),y
; 3:B61C ret
    rts
z_L_B61D:
; 3:B61D dec  (ix+011h)
    ldy #$11
    lda (zIX),y
    dec a
    sta (zIX),y
; 3:B620 ret  nz
    beq r704
    rts
r704:
; 3:B621 ld   (ix+011h),00ah
    lda #$0A
    sta (zIX),y
    jmp z_burst_8way
z_boss4_control:
; 3:B690 ld   a,(g_boss_step)
    lda $3D01
; 3:B693 dec  a
    dec a
; 3:B694 jr   z,L_B6AC
    beq z_L_B6AC
; 3:B696 jp   p,boss_end_wait
    bmi *+5
    jmp z_boss_end_wait
; 3:B699 ld   c,036h
    ldx #$36
    stx zC0
; 3:B69B ld   de,08046h
    ldx #<($8046)
    stx zE0
    ldx #>($8046)
    stx zD0
; 3:B69E call object_a_alloc
    jsr z_object_a_alloc
; 3:B6A1 ld   c,01eh
    ldx #$1E
    stx zC0
; 3:B6A3 ld   de,08046h
    ldx #<($8046)
    stx zE0
    ldx #>($8046)
    stx zD0
; 3:B6A6 call object_a_alloc
    jsr z_object_a_alloc
; 3:B6A9 jp   L_B098
    jmp z_L_B098
z_L_B6AC:
; 3:B6AC ld   a,(g_boss_dead)
    lda $3D02
; 3:B6AF and  a
; 3:B6B0 ret  z
    bne r705
    rts
r705:
; 3:B6B1 call boss_drop_item
    jsr z_boss_drop_item
; 3:B6B4 ld   hl,g_boss_defeated_bits
    ldx #<($3D07)
    stx zL0
    ldx #>($3D07)
    stx zH0
; 3:B6B7 set  3,(hl)
    sax
    lda (zHL0)
    ora #$08
    sta (zHL0)
    sax
; 3:B6B9 ld   hl,00064h
    ldx #<($0064)
    stx zL0
    stz zH0
; 3:B6BC call add_score
    jsr z_add_score
; 3:B6BF ld   a,04fh
    lda #$4F
; 3:B6C1 call sound_request_filtered
    jsr sound_request_filtered
; 3:B6C4 ld   hl,tbl_boss45_explosions
    ldx #<(d_tbl_boss45_explosions)
    stx zL0
    ldx #>(d_tbl_boss45_explosions)
    stx zH0
; 3:B6C7 ld   b,008h
    ldx #$08
    stx zB0
; 3:B6C9 call boss_explode_at
    jsr z_boss_explode_at
; 3:B6CC ld   a,008h
    lda #$08
; 3:B6CE ld   de,04404h
    ldx #<($4404)
    stx zE0
    ldx #>($4404)
    stx zD0
; 3:B6D1 call palette_set
    jsr palette_set
; 3:B6D4 jp   L_B098
    jmp z_L_B098
z_objA_init_1E:
; 3:B6E7 ld   hl,objA1E_box
    ldx #<(d_objA1E_box)
    stx zL0
    ldx #>(d_objA1E_box)
    stx zH0
; 3:B6EA call obj_set_hitbox_kind3
    jsr z_obj_set_hitbox_kind3
; 3:B6ED call boss_hp_carry_apply
    jsr z_boss_hp_carry_apply
; 3:B6F0 xor  a
    cla
; 3:B6F1 ld   (ix+006h),a
    ldy #$06
    sta (zIX),y
; 3:B6F4 ld   (ix+010h),037h
    ldy #$10
    sax
    lda #$37
    sta (zIX),y
    sax
; 3:B6F8 ld   (ix+011h),040h
    ldy #$11
    sax
    lda #$40
    sta (zIX),y
    sax
; 3:B6FC ld   (ix+016h),a
    ldy #$16
    sta (zIX),y
; 3:B6FF inc  a
    inc a
; 3:B700 ld   (ix+068h),a
    ldy #$68
    sta (zIX),y
; 3:B703 ld   (g_boss_appearing),a
    sta $3D09
; 3:B706 call boss4_save_bg
    jsr z_boss4_save_bg
; 3:B709 jp   boss_spawn_intro_pair
    jmp z_boss_spawn_intro_pair
z_objA_upd_1E:
; 3:B710 call boss4_palette_flash
    jsr z_boss4_palette_flash
; 3:B713 call boss_body_damage
    jsr z_boss_body_damage
; 3:B716 ld   a,(g_boss_dead)
    lda $3D02
; 3:B719 and  a
; 3:B71A jr   z,L_B71F
    beq z_L_B71F
; 3:B71C call boss4_restore_bg
    jsr z_boss4_restore_bg
z_L_B71F:
; 3:B71F call boss_hp_carry_publish
    jsr z_boss_hp_carry_publish
; 3:B722 ld   a,(ix+001h)
    ldy #$01
    lda (zIX),y
; 3:B725 call jump_inline_table
    asl a
    tax
    jmp (t_3_B725,x)
z_boss4_st0_blink_in:
; 3:B732 dec  (ix+011h)
    ldy #$11
    lda (zIX),y
    dec a
    sta (zIX),y
; 3:B735 jr   z,L_B741
    beq z_L_B741
; 3:B737 bit  1,(ix+011h)
    lda (zIX),y
    and #$02
; 3:B73B jp   nz,boss4_restore_bg
    beq *+5
    jmp z_boss4_restore_bg
; 3:B73E jp   boss4_draw_body
    jmp z_boss4_draw_body
z_L_B741:
; 3:B741 inc  (ix+001h)
    ldy #$01
    lda (zIX),y
    inc a
    sta (zIX),y
; 3:B744 ld   (ix+011h),018h
    ldy #$11
    lda #$18
    sta (zIX),y
; 3:B748 xor  a
    cla
; 3:B749 ld   (ix+074h),a
    ldy #$74
    sta (zIX),y
; 3:B74C ld   (g_boss_appearing),a
    sta $3D09
; 3:B74F jp   boss4_draw_body
    jmp z_boss4_draw_body
z_boss4_st1_wait_then_fire:
; 3:B752 dec  (ix+011h)
    ldy #$11
    lda (zIX),y
    dec a
    sta (zIX),y
; 3:B755 ret  nz
    beq r706
    rts
r706:
; 3:B756 inc  (ix+001h)
    ldy #$01
    lda (zIX),y
    inc a
    sta (zIX),y
; 3:B759 ld   (ix+011h),018h
    ldy #$11
    lda #$18
    sta (zIX),y
; 3:B75D jp   boss4_fire_spread
    jmp z_boss4_fire_spread
z_boss4_st2_wait_then_vanish:
; 3:B760 dec  (ix+011h)
    ldy #$11
    lda (zIX),y
    dec a
    sta (zIX),y
; 3:B763 ret  nz
    beq r707
    rts
r707:
; 3:B764 inc  (ix+001h)
    ldy #$01
    lda (zIX),y
    inc a
    sta (zIX),y
; 3:B767 ld   (ix+011h),030h
    ldy #$11
    lda #$30
    sta (zIX),y
; 3:B76B ld   (ix+074h),003h
    ldy #$74
    lda #$03
    sta (zIX),y
; 3:B76F ld   a,001h
    lda #$01
; 3:B771 ld   (g_boss_appearing),a
    sta $3D09
; 3:B774 jr   boss4_restore_bg
    jmp z_boss4_restore_bg
z_boss4_st3_relocate:
; 3:B776 dec  (ix+011h)
    ldy #$11
    lda (zIX),y
    dec a
    sta (zIX),y
; 3:B779 ret  nz
    beq r708
    rts
r708:
; 3:B77A inc  (ix+001h)
    ldy #$01
    lda (zIX),y
    inc a
    sta (zIX),y
; 3:B77D inc  (ix+016h)
    ldy #$16
    lda (zIX),y
    inc a
    sta (zIX),y
; 3:B780 ld   a,(ix+016h)
    lda (zIX),y
; 3:B783 cp   009h
    cmp #$09
; 3:B785 jr   c,L_B78B
    bcc z_L_B78B
; 3:B787 ld   (ix+016h),000h
    sax
    cla
    sta (zIX),y
    sax
z_L_B78B:
; 3:B78B add  a,a
    asl a
; 3:B78C ld hl,P_B79E-2
    ldx #<(d_P_B79E-2)
    stx zL0
    ldx #>(d_P_B79E-2)
    stx zH0
; 3:B78F call add_hl_a
    jsr z_add_hl_a
; 3:B792 ld   a,(hl)
    lda (zHL0)
; 3:B793 ld   (ix+005h),a
    ldy #$05
    sta (zIX),y
; 3:B796 inc  hl
    inc zL0
    bne m709
    inc zH0
m709:
; 3:B797 ld   a,(hl)
    lda (zHL0)
; 3:B798 ld   (ix+003h),a
    ldy #$03
    sta (zIX),y
; 3:B79B jp   boss4_save_bg
    bra z_boss4_save_bg
z_boss4_st4_reappear:
; 3:B7B0 ld   (ix+001h),001h
    ldy #$01
    lda #$01
    sta (zIX),y
; 3:B7B4 ld   (ix+011h),018h
    ldy #$11
    lda #$18
    sta (zIX),y
; 3:B7B8 xor  a
    cla
; 3:B7B9 ld   (ix+074h),a
    ldy #$74
    sta (zIX),y
; 3:B7BC ld   (g_boss_appearing),a
    sta $3D09
; 3:B7BF jr   boss4_draw_body
    bra z_boss4_draw_body
z_boss4_save_bg:
; 3:B7C1 ld   a,(ix+005h)
    ldy #$05
    lda (zIX),y
; 3:B7C4 sub  010h
    sec
    sbc #$10
; 3:B7C6 ld   h,a
    sta zH0
; 3:B7C7 ld   a,(g_vscroll_px)
    lda $2485
; 3:B7CA add  a,(ix+003h)
    ldy #$03
    clc
    adc (zIX),y
; 3:B7CD sub  02fh
    sec
    sbc #$2F
; 3:B7CF ld   l,a
    sta zL0
; 3:B7D0 ld   de,0e040h
    ldx #<($E040)
    stx zE0
    ldx #>($E040)
    stx zD0
; 3:B7D3 ld   bc,02030h
    ldx #<($2030)
    stx zC0
    ldx #>($2030)
    stx zB0
; 3:B7D6 ld   a,004h
    lda #$04
; 3:B7D8 jp   vdp_copy_rect_wrap_sy
    jmp vdp_copy_rect_wrap_sy
z_boss4_restore_bg:
; 3:B7DB ld   a,(ix+005h)
    ldy #$05
    lda (zIX),y
; 3:B7DE sub  010h
    sec
    sbc #$10
; 3:B7E0 ld   d,a
    sta zD0
; 3:B7E1 ld   a,(g_vscroll_px)
    lda $2485
; 3:B7E4 add  a,(ix+003h)
    ldy #$03
    clc
    adc (zIX),y
; 3:B7E7 sub  02fh
    sec
    sbc #$2F
; 3:B7E9 ld   e,a
    sta zE0
; 3:B7EA ld   hl,0e040h
    ldx #<($E040)
    stx zL0
    ldx #>($E040)
    stx zH0
; 3:B7ED ld   bc,02030h
    ldx #<($2030)
    stx zC0
    ldx #>($2030)
    stx zB0
; 3:B7F0 ld   a,001h
    lda #$01
; 3:B7F2 jp   vdp_copy_rect_wrap_dy
    jmp vdp_copy_rect_wrap_dy
z_boss4_draw_body:
; 3:B7F5 ld   a,(ix+005h)
    ldy #$05
    lda (zIX),y
; 3:B7F8 sub  010h
    sec
    sbc #$10
; 3:B7FA ld   d,a
    sta zD0
; 3:B7FB ld   a,(g_vscroll_px)
    lda $2485
; 3:B7FE add  a,(ix+003h)
    ldy #$03
    clc
    adc (zIX),y
; 3:B801 sub  02fh
    sec
    sbc #$2F
; 3:B803 ld   e,a
    sta zE0
; 3:B804 ld   hl,0e0b0h
    ldx #<($E0B0)
    stx zL0
    ldx #>($E0B0)
    stx zH0
; 3:B807 ld   bc,02030h
    ldx #<($2030)
    stx zC0
    ldx #>($2030)
    stx zB0
; 3:B80A ld   a,048h
    lda #$48
; 3:B80C jp   vdp_copy_logical_wrap_dy
    jmp vdp_copy_logical_wrap_dy
z_boss4_fire_spread:
; 3:B80F ld   bc,00725h
    ldx #<($0725)
    stx zC0
    ldx #>($0725)
    stx zB0
; 3:B812 ld   d,(ix+005h)
    ldy #$05
    lda (zIX),y
    sta zD0
; 3:B815 ld   e,(ix+003h)
    ldy #$03
    lda (zIX),y
    sta zE0
z_L_B818:
; 3:B818 ld   a,b
    lda zB0
; 3:B819 ld   (g_boss_shot_no),a
    sta $3D08
; 3:B81C push bc
    ldx zB0
    phx
    ldx zC0
    phx
; 3:B81D push de
    ldx zD0
    phx
    ldx zE0
    phx
; 3:B81E push ix
    ldx zIX+1
    phx
    ldx zIX
    phx
; 3:B820 call object_a_alloc
    jsr z_object_a_alloc
; 3:B823 pop  ix
    plx
    stx zIX
    plx
    stx zIX+1
; 3:B825 pop  de
    plx
    stx zE0
    plx
    stx zD0
; 3:B826 pop  bc
    plx
    stx zC0
    plx
    stx zB0
; 3:B827 djnz L_B818
    dec zB0
    bne z_L_B818
; 3:B829 ld   a,(g_snd_ch0_id)
    lda $2212
; 3:B82C or   a
; 3:B82D ret  z
    bne r710
    rts
r710:
; 3:B82E ld   a,01dh
    lda #$1D
; 3:B830 jp   sound_request_filtered
    jmp sound_request_filtered
z_objA_init_25:
; 3:B85D ld   hl,objA25_box
    ldx #<(d_objA25_box)
    stx zL0
    ldx #>(d_objA25_box)
    stx zH0
; 3:B860 call obj_set_hitbox
    jsr z_obj_set_hitbox
; 3:B863 ld   (ix+010h),042h
    ldy #$10
    lda #$42
    sta (zIX),y
; 3:B867 ld hl,tbl_objA25_velocity-4
    ldx #<(d_tbl_objA25_velocity-4)
    stx zL0
    ldx #>(d_tbl_objA25_velocity-4)
    stx zH0
; 3:B86A ld   a,(g_boss_shot_no)
    lda $3D08
; 3:B86D add  a,a
    asl a
; 3:B86E add  a,a
    asl a
; 3:B86F call add_hl_a
    jsr z_add_hl_a
; 3:B872 ld   e,(hl)
    lda (zHL0)
    sta zE0
; 3:B873 inc  hl
    inc zL0
    bne m711
    inc zH0
m711:
; 3:B874 ld   d,(hl)
    lda (zHL0)
    sta zD0
; 3:B875 call set_vx
    jsr z_set_vx
; 3:B878 inc  hl
    inc zL0
    bne m712
    inc zH0
m712:
; 3:B879 ld   e,(hl)
    lda (zHL0)
    sta zE0
; 3:B87A inc  hl
    inc zL0
    bne m713
    inc zH0
m713:
; 3:B87B ld   d,(hl)
    lda (zHL0)
    sta zD0
; 3:B87C call cmp_player_y
    jsr z_cmp_player_y
; 3:B87F call c,neg_de
    bcc r714
    jsr z_neg_de
    bra r715
r714:
    clc
r715:
; 3:B882 jp   set_vy
    jmp z_set_vy
z_objA_upd_25:
; 3:B8A5 jp   objA_shootable_no_score
    jmp z_objA_shootable_no_score
z_boss5_control:
; 3:B8A8 ld   a,(g_boss_step)
    lda $3D01
; 3:B8AB dec  a
    dec a
; 3:B8AC jr   z,L_B8C4
    beq z_L_B8C4
; 3:B8AE jp   p,boss_end_wait
    bmi *+5
    jmp z_boss_end_wait
; 3:B8B1 ld   c,037h
    ldx #$37
    stx zC0
; 3:B8B3 ld   de,08046h
    ldx #<($8046)
    stx zE0
    ldx #>($8046)
    stx zD0
; 3:B8B6 call object_a_alloc
    jsr z_object_a_alloc
; 3:B8B9 ld   c,01fh
    ldx #$1F
    stx zC0
; 3:B8BB ld   de,08046h
    ldx #<($8046)
    stx zE0
    ldx #>($8046)
    stx zD0
; 3:B8BE call object_a_alloc
    jsr z_object_a_alloc
; 3:B8C1 jp   L_B098
    jmp z_L_B098
z_L_B8C4:
; 3:B8C4 ld   a,(g_boss_dead)
    lda $3D02
; 3:B8C7 and  a
; 3:B8C8 ret  z
    bne r716
    rts
r716:
; 3:B8C9 call boss_drop_item
    jsr z_boss_drop_item
; 3:B8CC ld   hl,g_boss_defeated_bits
    ldx #<($3D07)
    stx zL0
    ldx #>($3D07)
    stx zH0
; 3:B8CF set  4,(hl)
    sax
    lda (zHL0)
    ora #$10
    sta (zHL0)
    sax
; 3:B8D1 ld   hl,00064h
    ldx #<($0064)
    stx zL0
    stz zH0
; 3:B8D4 call add_score
    jsr z_add_score
; 3:B8D7 ld   a,04fh
    lda #$4F
; 3:B8D9 call sound_request_filtered
    jsr sound_request_filtered
; 3:B8DC ld   b,008h
    ldx #$08
    stx zB0
; 3:B8DE ld   hl,tbl_boss45_explosions
    ldx #<(d_tbl_boss45_explosions)
    stx zL0
    ldx #>(d_tbl_boss45_explosions)
    stx zH0
; 3:B8E1 call boss_explode_at
    jsr z_boss_explode_at
; 3:B8E4 jp   L_B098
    jmp z_L_B098
z_objA_init_1F:
; 3:B8E7 ld   hl,objA1F_box
    ldx #<(d_objA1F_box)
    stx zL0
    ldx #>(d_objA1F_box)
    stx zH0
; 3:B8EA call obj_set_hitbox_kind3
    jsr z_obj_set_hitbox_kind3
; 3:B8ED call boss_hp_carry_apply
    jsr z_boss_hp_carry_apply
; 3:B8F0 ld   (ix+010h),038h
    ldy #$10
    lda #$38
    sta (zIX),y
; 3:B8F4 ld   (ix+011h),040h
    ldy #$11
    lda #$40
    sta (zIX),y
; 3:B8F8 ld   (ix+018h),005h
    ldy #$18
    lda #$05
    sta (zIX),y
; 3:B8FC ld   (ix+068h),001h
    ldy #$68
    lda #$01
    sta (zIX),y
; 3:B900 jp   boss_spawn_intro_pair
    jmp z_boss_spawn_intro_pair
z_objA_upd_1F:
; 3:B907 call boss_body_damage
    jsr z_boss_body_damage
; 3:B90A ld   a,(g_boss_dead)
    lda $3D02
; 3:B90D and  a
; 3:B90E ret  nz
    beq r717
    rts
r717:
; 3:B90F call boss_hp_carry_publish
    jsr z_boss_hp_carry_publish
; 3:B912 ld   bc,03810h
    ldx #<($3810)
    stx zC0
    ldx #>($3810)
    stx zB0
; 3:B915 call anim_two_frames
    jsr z_anim_two_frames
; 3:B918 ld   a,(ix+001h)
    ldy #$01
    lda (zIX),y
; 3:B91B call jump_inline_table
    asl a
    tax
    jmp (t_3_B91B,x)
z_boss5_st0_appear:
; 3:B92C call boss_appear_blink
    jsr z_boss_appear_blink
; 3:B92F ret  z
    bne r718
    rts
r718:
; 3:B930 xor  a
    cla
; 3:B931 ld   (ix+074h),a
    ldy #$74
    sta (zIX),y
; 3:B934 inc  a
    inc a
; 3:B935 ld   (ix+006h),a
    ldy #$06
    sta (zIX),y
; 3:B938 ld   (ix+011h),a
    ldy #$11
    sta (zIX),y
; 3:B93B ld   (ix+017h),a
    ldy #$17
    sta (zIX),y
; 3:B93E ret
    rts
z_boss5_st1_pos1_choose_move:
; 3:B93F dec  (ix+011h)
    ldy #$11
    lda (zIX),y
    dec a
    sta (zIX),y
; 3:B942 ret  nz
    beq r719
    rts
r719:
; 3:B943 ld   a,(ix+018h)
    ldy #$18
    lda (zIX),y
; 3:B946 and  a
; 3:B947 ld   a,001h
    php
    lda #$01
    plp
; 3:B949 ld   (ix+011h),004h
    php
    ldy #$11
    sax
    lda #$04
    sta (zIX),y
    sax
    plp
; 3:B94D jp   z,L_BA14
    bne *+5
    jmp z_L_BA14
; 3:B950 call abs_dx_player
    jsr z_abs_dx_player
; 3:B953 cp   010h
    cmp #$10
; 3:B955 jr   c,L_B965
    bcc z_L_B965
; 3:B957 call abs_dy_player
    jsr z_abs_dy_player
; 3:B95A cp   050h
    cmp #$50
; 3:B95C ld   a,001h
    lda #$01
; 3:B95E ld   (ix+011h),004h
    ldy #$11
    sax
    lda #$04
    sta (zIX),y
    sax
; 3:B962 jp   nc,L_BA14
    bcc *+5
    jmp z_L_BA14
z_L_B965:
; 3:B965 call cmp_player_x
    jsr z_cmp_player_x
; 3:B968 ld   a,002h
    lda #$02
; 3:B96A jr   c,L_B96D
    bcs z_L_B96D
; 3:B96C inc  a
    inc a
z_L_B96D:
; 3:B96D jp   L_BA10
    jmp z_L_BA10
z_boss5_st2_pos2_choose_move:
; 3:B970 dec  (ix+011h)
    ldy #$11
    lda (zIX),y
    dec a
    sta (zIX),y
; 3:B973 ret  nz
    beq r720
    rts
r720:
; 3:B974 ld   a,(ix+018h)
    ldy #$18
    lda (zIX),y
; 3:B977 and  a
; 3:B978 ld   a,006h
    php
    lda #$06
    plp
; 3:B97A jp   z,L_BA10
    bne *+5
    jmp z_L_BA10
; 3:B97D call abs_dy_player
    jsr z_abs_dy_player
; 3:B980 cp   050h
    cmp #$50
; 3:B982 ld   a,004h
    lda #$04
; 3:B984 jp   nc,L_BA10
    bcc *+5
    jmp z_L_BA10
; 3:B987 cp   030h
    cmp #$30
; 3:B989 ld   a,005h
    lda #$05
; 3:B98B jr   c,L_B98E
    bcc z_L_B98E
; 3:B98D inc  a
    inc a
z_L_B98E:
; 3:B98E jp   L_BA10
    jmp z_L_BA10
z_boss5_st3_pos3_choose_move:
; 3:B991 dec  (ix+011h)
    ldy #$11
    lda (zIX),y
    dec a
    sta (zIX),y
; 3:B994 ret  nz
    beq r721
    rts
r721:
; 3:B995 ld   a,(ix+018h)
    ldy #$18
    lda (zIX),y
; 3:B998 and  a
; 3:B999 ld   a,009h
    php
    lda #$09
    plp
; 3:B99B jp   z,L_BA10
    bne *+5
    jmp z_L_BA10
; 3:B99E call abs_dx_player
    jsr z_abs_dx_player
; 3:B9A1 cp   010h
    cmp #$10
; 3:B9A3 jr   c,L_B9BC
    bcc z_L_B9BC
; 3:B9A5 call abs_dy_player
    jsr z_abs_dy_player
; 3:B9A8 cp   050h
    cmp #$50
; 3:B9AA ld   a,007h
    lda #$07
; 3:B9AC ld   (ix+011h),004h
    ldy #$11
    sax
    lda #$04
    sta (zIX),y
    sax
; 3:B9B0 jr   nc,L_BA14
    bcc *+5
    jmp z_L_BA14
; 3:B9B2 cp   030h
    cmp #$30
; 3:B9B4 ld   a,008h
    lda #$08
; 3:B9B6 ld   (ix+011h),004h
    sax
    lda #$04
    sta (zIX),y
    sax
; 3:B9BA jr   nc,L_BA14
    bcs z_L_BA14
z_L_B9BC:
; 3:B9BC call cmp_player_x
    jsr z_cmp_player_x
; 3:B9BF ld   a,009h
    lda #$09
; 3:B9C1 jr   c,L_B9C4
    bcs z_L_B9C4
; 3:B9C3 inc  a
    inc a
z_L_B9C4:
; 3:B9C4 jr   L_BA10
    bra z_L_BA10
z_boss5_st4_pos4_choose_move:
; 3:B9C6 dec  (ix+011h)
    ldy #$11
    lda (zIX),y
    dec a
    sta (zIX),y
; 3:B9C9 ret  nz
    beq r722
    rts
r722:
; 3:B9CA ld   a,(ix+018h)
    ldy #$18
    lda (zIX),y
; 3:B9CD and  a
; 3:B9CE ld   a,00dh
    php
    lda #$0D
    plp
; 3:B9D0 jr   z,L_BA10
    beq z_L_BA10
; 3:B9D2 call abs_dy_player
    jsr z_abs_dy_player
; 3:B9D5 cp   050h
    cmp #$50
; 3:B9D7 ld   a,00bh
    lda #$0B
; 3:B9D9 jr   nc,L_BA10
    bcs z_L_BA10
; 3:B9DB cp   030h
    cmp #$30
; 3:B9DD ld   a,00ch
    lda #$0C
; 3:B9DF jr   c,L_B9E2
    bcc z_L_B9E2
; 3:B9E1 inc  a
    inc a
z_L_B9E2:
; 3:B9E2 jr   L_BA10
    bra z_L_BA10
z_boss5_st5_pos5_choose_move:
; 3:B9E4 dec  (ix+011h)
    ldy #$11
    lda (zIX),y
    dec a
    sta (zIX),y
; 3:B9E7 ret  nz
    beq r723
    rts
r723:
; 3:B9E8 ld   a,(ix+018h)
    ldy #$18
    lda (zIX),y
; 3:B9EB and  a
; 3:B9EC ld   a,00eh
    php
    lda #$0E
    plp
; 3:B9EE ld   (ix+011h),004h
    php
    ldy #$11
    sax
    lda #$04
    sta (zIX),y
    sax
    plp
; 3:B9F2 jr   z,L_BA14
    beq z_L_BA14
; 3:B9F4 call abs_dx_player
    jsr z_abs_dx_player
; 3:B9F7 cp   010h
    cmp #$10
; 3:B9F9 jr   c,L_BA08
    bcc z_L_BA08
; 3:B9FB call abs_dy_player
    jsr z_abs_dy_player
; 3:B9FE cp   030h
    cmp #$30
; 3:BA00 ld   a,00eh
    lda #$0E
; 3:BA02 ld   (ix+011h),004h
    ldy #$11
    sax
    lda #$04
    sta (zIX),y
    sax
; 3:BA06 jr   nc,L_BA14
    bcs z_L_BA14
z_L_BA08:
; 3:BA08 call cmp_player_x
    jsr z_cmp_player_x
; 3:BA0B ld   a,00fh
    lda #$0F
; 3:BA0D jr   c,L_BA10
    bcs z_L_BA10
; 3:BA0F inc  a
    inc a
z_L_BA10:
; 3:BA10 ld   (ix+011h),00ch
    ldy #$11
    sax
    lda #$0C
    sta (zIX),y
    sax
z_L_BA14:
; 3:BA14 ld   (ix+001h),006h
    ldy #$01
    sax
    lda #$06
    sta (zIX),y
    sax
; 3:BA18 ld   (ix+006h),001h
    ldy #$06
    sax
    lda #$01
    sta (zIX),y
    sax
; 3:BA1C jr   boss5_start_move
    bra z_boss5_start_move
z_boss5_st6_moving:
; 3:BA1E dec  (ix+011h)
    ldy #$11
    lda (zIX),y
    dec a
    sta (zIX),y
; 3:BA21 ret  nz
    beq r724
    rts
r724:
; 3:BA22 ld   a,(ix+018h)
    ldy #$18
    lda (zIX),y
; 3:BA25 and  a
; 3:BA26 jr   nz,L_BA2C
    bne z_L_BA2C
; 3:BA28 ld   (ix+018h),006h
    lda #$06
    sta (zIX),y
z_L_BA2C:
; 3:BA2C dec  (ix+018h)
    ldy #$18
    lda (zIX),y
    dec a
    sta (zIX),y
; 3:BA2F ld   (ix+006h),000h
    ldy #$06
    cla
    sta (zIX),y
; 3:BA33 ld   (ix+011h),00ah
    ldy #$11
    lda #$0A
    sta (zIX),y
; 3:BA37 ld   a,(ix+016h)
    ldy #$16
    lda (zIX),y
; 3:BA3A ld   (ix+001h),a
    ldy #$01
    sta (zIX),y
; 3:BA3D dec  (ix+017h)
    ldy #$17
    lda (zIX),y
    dec a
    sta (zIX),y
; 3:BA40 ret  nz
    beq r725
    rts
r725:
; 3:BA41 ld   (ix+017h),005h
    lda #$05
    sta (zIX),y
; 3:BA45 jp   boss5_fire_spread
    bra z_boss5_fire_spread
z_boss5_start_move:
; 3:BA48 add  a,a
    asl a
; 3:BA49 ld hl,P_BA6A-2
    ldx #<(d_P_BA6A-2)
    stx zL0
    ldx #>(d_P_BA6A-2)
    stx zH0
; 3:BA4C call add_hl_a
    jsr z_add_hl_a
; 3:BA4F ld   a,(hl)
    lda (zHL0)
; 3:BA50 ld   (ix+016h),a
    ldy #$16
    sta (zIX),y
; 3:BA53 inc  hl
    inc zL0
    bne m726
    inc zH0
m726:
; 3:BA54 ld   a,(hl)
    lda (zHL0)
; 3:BA55 add  a,a
    asl a
; 3:BA56 add  a,a
    asl a
; 3:BA57 ld   hl,tbl_boss5_velocity
    ldx #<(d_tbl_boss5_velocity)
    stx zL0
    ldx #>(d_tbl_boss5_velocity)
    stx zH0
; 3:BA5A call add_hl_a
    jsr z_add_hl_a
; 3:BA5D ld   e,(hl)
    sax
    lda (zHL0)
    sta zE0
    sax
; 3:BA5E inc  hl
    inc zL0
    bne m727
    inc zH0
m727:
; 3:BA5F ld   d,(hl)
    sax
    lda (zHL0)
    sta zD0
    sax
; 3:BA60 call set_vx
    jsr z_set_vx
; 3:BA63 inc  hl
    inc zL0
    bne m728
    inc zH0
m728:
; 3:BA64 ld   e,(hl)
    sax
    lda (zHL0)
    sta zE0
    sax
; 3:BA65 inc  hl
    inc zL0
    bne m729
    inc zH0
m729:
; 3:BA66 ld   d,(hl)
    sax
    lda (zHL0)
    sta zD0
    sax
; 3:BA67 jp   set_vy
    jmp z_set_vy
z_boss5_fire_spread:
; 3:BAAA ld   bc,00526h
    ldx #<($0526)
    stx zC0
    ldx #>($0526)
    stx zB0
; 3:BAAD ld   d,(ix+005h)
    ldy #$05
    lda (zIX),y
    sta zD0
; 3:BAB0 ld   e,(ix+003h)
    ldy #$03
    lda (zIX),y
    sta zE0
z_L_BAB3:
; 3:BAB3 ld   a,b
    lda zB0
; 3:BAB4 ld   (g_boss_shot_no),a
    sta $3D08
; 3:BAB7 push bc
    ldx zB0
    phx
    ldx zC0
    phx
; 3:BAB8 push de
    ldx zD0
    phx
    ldx zE0
    phx
; 3:BAB9 call object_a_alloc
    jsr z_object_a_alloc
; 3:BABC pop  de
    plx
    stx zE0
    plx
    stx zD0
; 3:BABD pop  bc
    plx
    stx zC0
    plx
    stx zB0
; 3:BABE djnz L_BAB3
    dec zB0
    bne z_L_BAB3
; 3:BAC0 ld   a,(g_snd_ch0_id)
    lda $2212
; 3:BAC3 or   a
; 3:BAC4 ret  z
    bne r730
    rts
r730:
; 3:BAC5 ld   a,01dh
    lda #$1D
; 3:BAC7 jp   sound_request_filtered
    jmp sound_request_filtered
z_objA_init_26:
; 3:BACA ld   hl,objA26_box
    ldx #<(d_objA26_box)
    stx zL0
    ldx #>(d_objA26_box)
    stx zH0
; 3:BACD call obj_set_hitbox
    jsr z_obj_set_hitbox
; 3:BAD0 ld   (ix+010h),043h
    ldy #$10
    lda #$43
    sta (zIX),y
; 3:BAD4 ld   a,(g_boss_shot_no)
    lda $3D08
; 3:BAD7 ld   de,tbl_objA26_vx_base
    ldx #<(d_tbl_objA26_vx_base)
    stx zE0
    ldx #>(d_tbl_objA26_vx_base)
    stx zD0
; 3:BADA call read_word_table_de
    jsr z_read_word_table_de
; 3:BADD call set_vx
    jsr z_set_vx
; 3:BAE0 ld   de,00400h
    stz zE0
    ldx #>($0400)
    stx zD0
; 3:BAE3 jp   set_vy
    jmp z_set_vy
z_objA_upd_26:
; 3:BAF4 call objA_shootable_no_score
    jsr z_objA_shootable_no_score
; 3:BAF7 ld   bc,04304h
    ldx #<($4304)
    stx zC0
    ldx #>($4304)
    stx zB0
; 3:BAFA call anim_two_frames
    jsr z_anim_two_frames
; 3:BAFD ld   a,(ix+060h)
    ldy #$60
    lda (zIX),y
; 3:BB00 and  003h
    and #$03
; 3:BB02 jr   nz,L_BB14
    bne z_L_BB14
; 3:BB04 ld   a,(g_snd_ch0_id)
    lda $2212
; 3:BB07 or   a
; 3:BB08 jr   z,L_BB14
    beq z_L_BB14
; 3:BB0A ld   a,(g_snd_ch3_id)
    lda $2272
; 3:BB0D ld   b,a
    sta zB0
; 3:BB0E ld   a,02bh
    lda #$2B
; 3:BB10 cp   b
    cmp zB0
; 3:BB11 call nz,sound_request_filtered
    beq r731
    jsr sound_request_filtered
r731:
z_L_BB14:
; 3:BB14 ld   a,(ix+001h)
    ldy #$01
    lda (zIX),y
; 3:BB17 dec  a
    dec a
; 3:BB18 ret  z
    bne r732
    rts
r732:
; 3:BB19 ld   a,(ix+003h)
    ldy #$03
    lda (zIX),y
; 3:BB1C cp   0cfh
    cmp #$CF
; 3:BB1E ret  c
    bcs r733
    rts
r733:
; 3:BB1F inc  (ix+001h)
    ldy #$01
    sax
    lda (zIX),y
    inc a
    sta (zIX),y
    sax
; 3:BB22 ld   de,00000h
    stz zE0
    stz zD0
; 3:BB25 call set_vx
    jsr z_set_vx
; 3:BB28 ld   de,0fc00h
    ldx #<($FC00)
    stx zE0
    ldx #>($FC00)
    stx zD0
; 3:BB2B jp   set_vy
    jmp z_set_vy
z_boss6_control:
; 3:BB2E ld   a,(g_boss_step)
    lda $3D01
; 3:BB31 dec  a
    dec a
; 3:BB32 jr   z,L_BB4A
    beq z_L_BB4A
; 3:BB34 jp   p,boss6_end_wait
    bpl z_boss6_end_wait
; 3:BB37 ld   c,038h
    ldx #$38
    stx zC0
; 3:BB39 ld   de,08046h
    ldx #<($8046)
    stx zE0
    ldx #>($8046)
    stx zD0
; 3:BB3C call object_a_alloc
    jsr z_object_a_alloc
; 3:BB3F ld   c,020h
    ldx #$20
    stx zC0
; 3:BB41 ld   de,08046h
    ldx #<($8046)
    stx zE0
    ldx #>($8046)
    stx zD0
; 3:BB44 call object_a_alloc
    jsr z_object_a_alloc
; 3:BB47 jp   L_B098
    jmp z_L_B098
z_L_BB4A:
; 3:BB4A ld   a,(g_boss_dead)
    lda $3D02
; 3:BB4D and  a
; 3:BB4E ret  z
    bne r734
    rts
r734:
; 3:BB4F ld   hl,00064h
    ldx #<($0064)
    stx zL0
    stz zH0
; 3:BB52 call add_score
    jsr z_add_score
; 3:BB55 ld   a,052h
    lda #$52
; 3:BB57 call sound_request_filtered
    jsr sound_request_filtered
; 3:BB5A ld   hl,tbl_boss6_explosions
    ldx #<(d_tbl_boss6_explosions)
    stx zL0
    ldx #>(d_tbl_boss6_explosions)
    stx zH0
; 3:BB5D ld   b,00ah
    ldx #$0A
    stx zB0
; 3:BB5F call boss_explode_at
    jsr z_boss_explode_at
; 3:BB62 jp   L_B098
    jmp z_L_B098
z_boss6_end_wait:
; 3:BB79 ld   hl,g_boss_end_timer
    ldx #<($3D03)
    stx zL0
    ldx #>($3D03)
    stx zH0
; 3:BB7C dec  (hl)
    lda (zHL0)
    dec a
    sta (zHL0)
; 3:BB7D ret  nz
    beq r735
    rts
r735:
; 3:BB7E xor  a
    cla
; 3:BB7F ld   (g_D400),a
    sta $3D00
; 3:BB82 ld   a,00ch
    lda #$0C
; 3:BB84 jp   set_state
    jmp z_set_state
z_objA_init_20:
; 3:BB87 ld   hl,objA20_box
    ldx #<(d_objA20_box)
    stx zL0
    ldx #>(d_objA20_box)
    stx zH0
; 3:BB8A call obj_set_hitbox_kind3
    jsr z_obj_set_hitbox_kind3
; 3:BB8D ld   hl,objA20_param
    ldx #<(d_objA20_param)
    stx zL0
    ldx #>(d_objA20_param)
    stx zH0
; 3:BB90 call obj_load_motion_template
    jsr z_obj_load_motion_template
; 3:BB93 call boss_hp_carry_apply
    jsr z_boss_hp_carry_apply
; 3:BB96 ld   (ix+016h),050h
    ldy #$16
    lda #$50
    sta (zIX),y
; 3:BB9A ld   (ix+017h),020h
    ldy #$17
    lda #$20
    sta (zIX),y
; 3:BB9E ld   (ix+068h),001h
    ldy #$68
    lda #$01
    sta (zIX),y
; 3:BBA2 jp   boss_spawn_intro_pair
    jmp z_boss_spawn_intro_pair
z_objA_upd_20:
; 3:BBB4 call boss_body_damage
    jsr z_boss_body_damage
; 3:BBB7 ld   a,(g_boss_dead)
    lda $3D02
; 3:BBBA and  a
; 3:BBBB ret  nz
    beq r736
    rts
r736:
; 3:BBBC call boss_hp_carry_publish
    jsr z_boss_hp_carry_publish
; 3:BBBF ld   a,(ix+001h)
    ldy #$01
    lda (zIX),y
; 3:BBC2 dec  a
    dec a
; 3:BBC3 jr   z,L_BBDD
    beq z_L_BBDD
; 3:BBC5 dec  a
    dec a
; 3:BBC6 jp   z,L_BC18
    bne *+5
    jmp z_L_BC18
; 3:BBC9 jp   p,L_BC32
    bmi *+5
    jmp z_L_BC32
; 3:BBCC call boss_appear_blink
    jsr z_boss_appear_blink
; 3:BBCF ret  z
    bne r737
    rts
r737:
; 3:BBD0 ld   (ix+006h),001h
    ldy #$06
    lda #$01
    sta (zIX),y
; 3:BBD4 ld   (ix+011h),070h
    ldy #$11
    lda #$70
    sta (zIX),y
; 3:BBD8 ld   (ix+074h),000h
    ldy #$74
    cla
    sta (zIX),y
; 3:BBDC ret
    rts
z_L_BBDD:
; 3:BBDD ld   bc,03a08h
    ldx #<($3A08)
    stx zC0
    ldx #>($3A08)
    stx zB0
; 3:BBE0 call anim_two_frames
    jsr z_anim_two_frames
; 3:BBE3 ld   bc,0d030h
    ldx #<($D030)
    stx zC0
    ldx #>($D030)
    stx zB0
; 3:BBE6 ld   de,00300h
    stz zE0
    ldx #>($0300)
    stx zD0
; 3:BBE9 call bounce_x_between
    jsr z_bounce_x_between
; 3:BBEC call boss6_drop_projectiles
    jsr z_boss6_drop_projectiles
; 3:BBEF ld   a,(g_play_frame_counter)
    lda $25B0
; 3:BBF2 and  001h
    and #$01
; 3:BBF4 ret  nz
    beq r738
    rts
r738:
; 3:BBF5 dec  (ix+016h)
    ldy #$16
    sax
    lda (zIX),y
    dec a
    sta (zIX),y
    sax
; 3:BBF8 jr   nz,L_BC01
    beq j739
    clc
    bra z_L_BC01
j739:
; 3:BBFA ld   (ix+016h),050h
    lda #$50
    sta (zIX),y
; 3:BBFE jp   neg_vx
    jmp z_neg_vx
z_L_BC01:
; 3:BC01 dec  (ix+011h)
    ldy #$11
    sax
    lda (zIX),y
    dec a
    sta (zIX),y
    sax
; 3:BC04 ret  nz
    beq r740
    rts
r740:
; 3:BC05 inc  (ix+001h)
    ldy #$01
    sax
    lda (zIX),y
    inc a
    sta (zIX),y
    sax
; 3:BC08 ld   (ix+011h),028h
    ldy #$11
    sax
    lda #$28
    sta (zIX),y
    sax
; 3:BC0C ld   de,00000h
    stz zE0
    stz zD0
; 3:BC0F call set_vx
    jsr z_set_vx
; 3:BC12 ld   de,00300h
    stz zE0
    ldx #>($0300)
    stx zD0
; 3:BC15 jp   set_vy
    jmp z_set_vy
z_L_BC18:
; 3:BC18 ld   bc,03a08h
    ldx #<($3A08)
    stx zC0
    ldx #>($3A08)
    stx zB0
; 3:BC1B call anim_two_frames
    jsr z_anim_two_frames
; 3:BC1E call boss6_drop_projectiles
    jsr z_boss6_drop_projectiles
; 3:BC21 dec  (ix+011h)
    ldy #$11
    sax
    lda (zIX),y
    dec a
    sta (zIX),y
    sax
; 3:BC24 ret  nz
    beq r741
    rts
r741:
; 3:BC25 inc  (ix+001h)
    ldy #$01
    sax
    lda (zIX),y
    inc a
    sta (zIX),y
    sax
; 3:BC28 ld   (ix+011h),028h
    ldy #$11
    sax
    lda #$28
    sta (zIX),y
    sax
; 3:BC2C ld   de,0fd00h
    ldx #<($FD00)
    stx zE0
    ldx #>($FD00)
    stx zD0
; 3:BC2F jp   set_vy
    jmp z_set_vy
z_L_BC32:
; 3:BC32 ld   bc,03a08h
    ldx #<($3A08)
    stx zC0
    ldx #>($3A08)
    stx zB0
; 3:BC35 call anim_two_frames
    jsr z_anim_two_frames
; 3:BC38 call boss6_drop_projectiles
    jsr z_boss6_drop_projectiles
; 3:BC3B dec  (ix+011h)
    ldy #$11
    lda (zIX),y
    dec a
    sta (zIX),y
; 3:BC3E ret  nz
    beq r742
    rts
r742:
; 3:BC3F ld   (ix+001h),001h
    ldy #$01
    lda #$01
    sta (zIX),y
; 3:BC43 call rnd
    jsr z_rnd
; 3:BC46 and  01fh
    and #$1F
; 3:BC48 add  a,070h
    clc
    adc #$70
; 3:BC4A ld   (ix+011h),a
    ldy #$11
    sta (zIX),y
; 3:BC4D ld   (ix+016h),050h
    ldy #$16
    sax
    lda #$50
    sta (zIX),y
    sax
; 3:BC51 ld   de,00300h
    stz zE0
    ldx #>($0300)
    stx zD0
; 3:BC54 call set_vx
    jsr z_set_vx
; 3:BC57 ld   de,00000h
    stz zE0
    stz zD0
; 3:BC5A jp   set_vy
    jmp z_set_vy
z_objA_init_27:
; 3:BC8C ld   hl,objA27_box
    ldx #<(d_objA27_box)
    stx zL0
    ldx #>(d_objA27_box)
    stx zH0
; 3:BC8F call obj_set_hitbox
    jsr z_obj_set_hitbox
; 3:BC92 ld   (ix+010h),045h
    ldy #$10
    sax
    lda #$45
    sta (zIX),y
    sax
; 3:BC96 ld   de,00000h
    stz zE0
    stz zD0
; 3:BC99 call set_vx
    jsr z_set_vx
; 3:BC9C ld   de,00400h
    stz zE0
    ldx #>($0400)
    stx zD0
; 3:BC9F jp   set_vy
    jmp z_set_vy
z_objA_upd_27:
; 3:BCA6 call objA_shootable_no_score
    jsr z_objA_shootable_no_score
; 3:BCA9 ld   bc,04504h
    ldx #<($4504)
    stx zC0
    ldx #>($4504)
    stx zB0
; 3:BCAC jp   anim_two_frames
    jmp z_anim_two_frames
z_objA_init_28:
; 3:BCAF ld   hl,objA27_box
    ldx #<(d_objA27_box)
    stx zL0
    ldx #>(d_objA27_box)
    stx zH0
; 3:BCB2 call obj_set_hitbox
    jsr z_obj_set_hitbox
; 3:BCB5 ld   (ix+010h),045h
    ldy #$10
    lda #$45
    sta (zIX),y
; 3:BCB9 ld   hl,tbl_objA28_variant
    ldx #<(d_tbl_objA28_variant)
    stx zL0
    ldx #>(d_tbl_objA28_variant)
    stx zH0
; 3:BCBC ld   a,(g_boss_shot_no)
    lda $3D08
; 3:BCBF and  003h
    and #$03
; 3:BCC1 add  a,a
    asl a
; 3:BCC2 add  a,a
    asl a
; 3:BCC3 call add_hl_a
    jsr z_add_hl_a
; 3:BCC6 ld   a,(hl)
    lda (zHL0)
; 3:BCC7 ld   (ix+011h),a
    ldy #$11
    sta (zIX),y
; 3:BCCA inc  hl
    inc zL0
    bne m743
    inc zH0
m743:
; 3:BCCB ld   c,(hl)
    lda (zHL0)
    sta zC0
; 3:BCCC bit  0,(ix+015h)
    ldy #$15
    lda (zIX),y
    and #$01
; 3:BCD0 ld   (ix+015h),000h
    cla
    sta (zIX),y
; 3:BCD4 inc  hl
    php
    inc zL0
    bne m744
    inc zH0
m744:
    plp
; 3:BCD5 jr   z,L_BCD8
    beq z_L_BCD8
; 3:BCD7 inc  hl
    inc zL0
    bne m745
    inc zH0
m745:
z_L_BCD8:
; 3:BCD8 ld   b,(hl)
    lda (zHL0)
    sta zB0
; 3:BCD9 ld   a,0b0h
    lda #$B0
; 3:BCDB jp   aim_velocity_at_point
    jmp z_aim_velocity_at_point
z_objA_upd_28:
; 3:BCEE call objA_shootable_no_score
    jsr z_objA_shootable_no_score
; 3:BCF1 ld   bc,04504h
    ldx #<($4504)
    stx zC0
    ldx #>($4504)
    stx zB0
; 3:BCF4 call anim_two_frames
    jsr z_anim_two_frames
; 3:BCF7 ld   a,(ix+001h)
    ldy #$01
    lda (zIX),y
; 3:BCFA dec  a
    dec a
; 3:BCFB ret  z
    bne r746
    rts
r746:
; 3:BCFC dec  (ix+011h)
    ldy #$11
    lda (zIX),y
    dec a
    sta (zIX),y
; 3:BCFF ret  nz
    beq r747
    rts
r747:
; 3:BD00 inc  (ix+001h)
    ldy #$01
    lda (zIX),y
    inc a
    sta (zIX),y
; 3:BD03 ld   a,0b0h
    lda #$B0
; 3:BD05 jp   aim_velocity_at_player
    jmp z_aim_velocity_at_player
z_objA_init_2A_x:
; 3:AD77 ld   hl,objA2A_box
    ldx #<(d_objA2A_box)
    stx zL1
    ldx #>(d_objA2A_box)
    stx zH1
; 3:AD7A call obj_set_hitbox
    jsr z_obj_set_hitbox_x
; 3:AD7D ld   (ix+006h),000h
    ldy #$06
    cla
    sta (zIX),y
; 3:AD81 ld   (ix+010h),04dh
    ldy #$10
    lda #$4D
    sta (zIX),y
; 3:AD85 ld   (ix+011h),008h
    ldy #$11
    lda #$08
    sta (zIX),y
; 3:AD89 ret
    rts
z_objA_init_2B_x:
; 3:ADAE ld   hl,objA2B_box
    ldx #<(d_objA2B_box)
    stx zL1
    ldx #>(d_objA2B_box)
    stx zH1
; 3:ADB1 call obj_set_hitbox
    jsr z_obj_set_hitbox_x
; 3:ADB4 ld   (ix+010h),03ch
    ldy #$10
    lda #$3C
    sta (zIX),y
; 3:ADB8 ld   a,058h
    lda #$58
; 3:ADBA jp   aim_velocity_at_player
    jmp z_aim_velocity_at_player_x
z_objA_init_30_x:
; 3:ADC4 ld   bc,02810h
    ldx #<($2810)
    stx zC1
    ldx #>($2810)
    stx zB1
; 3:ADC7 call free_if_within_bc
    jsr z_free_if_within_bc_x
; 3:ADCA ld   hl,objA30_box
    ldx #<(d_objA30_box)
    stx zL1
    ldx #>(d_objA30_box)
    stx zH1
; 3:ADCD call obj_set_hitbox
    jsr z_obj_set_hitbox_x
; 3:ADD0 ld   a,(g_stage)
    lda $2581
; 3:ADD3 cp   005h
    cmp #$05
; 3:ADD5 jr   nz,L_ADDB
    bne z_L_ADDB_x
; 3:ADD7 ld   (ix+025h),00fh
    ldy #$25
    lda #$0F
    sta (zIX),y
z_L_ADDB_x:
; 3:ADDB jp   objA_30_init_motion
    jmp z_objA_30_init_motion_x
z_boss_end_wait:
; 3:AE66 ld   hl,g_boss_end_timer
    ldx #<($3D03)
    stx zL0
    ldx #>($3D03)
    stx zH0
; 3:AE69 dec  (hl)
    lda (zHL0)
    dec a
    sta (zHL0)
; 3:AE6A ret  nz
    beq r748
    rts
r748:
; 3:AE6B xor  a
    cla
; 3:AE6C ld   (g_D400),a
    sta $3D00
; 3:AE6F ld   (g_boss_hp_now),a
    sta $3D0A
; 3:AE72 ld   (g_boss_hp_carry),a
    sta $3D0B
; 3:AE75 ld   hl,g_scroll_freeze_req
    ldx #<($24B9)
    stx zL0
    ldx #>($24B9)
    stx zH0
; 3:AE78 res  0,(hl)
    lda (zHL0)
    and #$FE
    sta (zHL0)
; 3:AE7A ld   a,043h
    lda #$43
; 3:AE7C jp   sound_request_filtered
    jmp sound_request_filtered
z_boss_spawn_intro_pair:
; 3:AF91 ld   hl,rec_boss_intro_a
    ldx #<(d_rec_boss_intro_a)
    stx zL0
    ldx #>(d_rec_boss_intro_a)
    stx zH0
; 3:AF94 call obj_a_alloc_from_3byte_record
    jsr z_obj_a_alloc_from_3byte_record
; 3:AF97 ld   hl,rec_boss_intro_b
    ldx #<(d_rec_boss_intro_b)
    stx zL0
    ldx #>(d_rec_boss_intro_b)
    stx zH0
z_obj_a_alloc_from_3byte_record:
; 3:AF9A ld   c,(hl)
    lda (zHL0)
    sta zC0
; 3:AF9B inc  hl
    inc zL0
    bne m749
    inc zH0
m749:
; 3:AF9C ld   d,(hl)
    lda (zHL0)
    sta zD0
; 3:AF9D inc  hl
    inc zL0
    bne m750
    inc zH0
m750:
; 3:AF9E ld   e,(hl)
    lda (zHL0)
    sta zE0
; 3:AF9F jp   object_a_alloc
    jmp z_object_a_alloc
z_objA_init_21_x:
; 3:AFA8 ld   hl,objA21_param
    ldx #<(d_objA21_param)
    stx zL1
    ldx #>(d_objA21_param)
    stx zH1
; 3:AFAB call obj_load_motion_template
    jsr z_obj_load_motion_template_x
; 3:AFAE xor  a
    cla
; 3:AFAF ld   (ix+016h),a
    ldy #$16
    sta (zIX),y
; 3:AFB2 bit  7,(ix+005h)
    ldy #$05
    lda (zIX),y
    and #$80
; 3:AFB6 ret  z
    bne r751
    rts
r751:
; 3:AFB7 ld   (ix+016h),006h
    ldy #$16
    lda #$06
    sta (zIX),y
; 3:AFBB call neg_vy
    jsr z_neg_vy_x
; 3:AFBE call neg_vx
    jsr z_neg_vx_x
; 3:AFC1 jp   neg_ay
    jmp z_neg_ay_x
z_objA_init_1B_x:
; 3:B0CB ld   hl,objA1B_box
    ldx #<(d_objA1B_box)
    stx zL1
    ldx #>(d_objA1B_box)
    stx zH1
; 3:B0CE call obj_set_hitbox_kind3
    jsr z_obj_set_hitbox_kind3_x
; 3:B0D1 ld   hl,objA1B_param
    ldx #<(d_objA1B_param)
    stx zL1
    ldx #>(d_objA1B_param)
    stx zH1
; 3:B0D4 call obj_load_motion_template
    jsr z_obj_load_motion_template_x
; 3:B0D7 call boss_hp_carry_apply
    jsr z_boss_hp_carry_apply_x
; 3:B0DA xor  a
    cla
; 3:B0DB ld   (ix+016h),a
    ldy #$16
    sta (zIX),y
; 3:B0DE ld   (ix+019h),a
    ldy #$19
    sta (zIX),y
; 3:B0E1 ld   (ix+068h),001h
    ldy #$68
    lda #$01
    sta (zIX),y
; 3:B0E5 jp   boss_spawn_intro_pair
    jmp z_boss_spawn_intro_pair_x
z_objA_init_24_x:
; 3:B272 ld   hl,objA24_box
    ldx #<(d_objA24_box)
    stx zL1
    ldx #>(d_objA24_box)
    stx zH1
; 3:B275 call obj_set_hitbox
    jsr z_obj_set_hitbox_x
; 3:B278 ld   hl,objA24_param
    ldx #<(d_objA24_param)
    stx zL1
    ldx #>(d_objA24_param)
    stx zH1
; 3:B27B call obj_load_motion_template
    jsr z_obj_load_motion_template_x
; 3:B27E ld   a,(g_player_x)
    lda $2609
; 3:B281 ld   c,(ix+005h)
    ldy #$05
    sax
    lda (zIX),y
    sta zC1
    sax
; 3:B284 sub  c
    sec
    sbc zC1
; 3:B285 ld   b,000h
    stz zB1
; 3:B287 jr   nc,L_B28C
    bcs z_L_B28C_x
; 3:B289 neg
    eor #$FF
    inc a
; 3:B28B inc  b
    inc zB1
z_L_B28C_x:
; 3:B28C cp   020h
    cmp #$20
; 3:B28E jr   c,L_B292
    bcc z_L_B292_x
; 3:B290 ld   a,020h
    lda #$20
z_L_B292_x:
; 3:B292 ld   (ix+00eh),a
    ldy #$0E
    sta (zIX),y
; 3:B295 bit  0,b
    tst #$01,zB1
; 3:B297 ret  z
    bne r752
    rts
r752:
; 3:B298 jp   neg_ax
    jmp z_neg_ax_x
z_objA_init_1C_x:
; 3:B2F8 ld   hl,objA1C_box
    ldx #<(d_objA1C_box)
    stx zL1
    ldx #>(d_objA1C_box)
    stx zH1
; 3:B2FB call obj_set_hitbox_kind3
    jsr z_obj_set_hitbox_kind3_x
; 3:B2FE ld   hl,objA1C_param
    ldx #<(d_objA1C_param)
    stx zL1
    ldx #>(d_objA1C_param)
    stx zH1
; 3:B301 call obj_load_motion_template
    jsr z_obj_load_motion_template_x
; 3:B304 call boss_hp_carry_apply
    jsr z_boss_hp_carry_apply_x
; 3:B307 ld   (ix+017h),000h
    ldy #$17
    cla
    sta (zIX),y
; 3:B30B ld   (ix+016h),034h
    ldy #$16
    lda #$34
    sta (zIX),y
; 3:B30F ld   (ix+068h),001h
    ldy #$68
    lda #$01
    sta (zIX),y
; 3:B313 jp   boss_spawn_intro_pair
    jmp z_boss_spawn_intro_pair_x
z_objA_init_29_x:
; 3:B3DA ld   a,(g_snd_ch0_id)
    lda $2212
; 3:B3DD or   a
; 3:B3DE jr   z,L_B3E5
    beq z_L_B3E5_x
; 3:B3E0 ld   a,02ah
    lda #$2A
; 3:B3E2 call sound_request_filtered
    jsr sound_request_filtered
z_L_B3E5_x:
; 3:B3E5 ld   hl,objA29_box
    ldx #<(d_objA29_box)
    stx zL1
    ldx #>(d_objA29_box)
    stx zH1
; 3:B3E8 call obj_set_hitbox
    jsr z_obj_set_hitbox_x
; 3:B3EB ld   hl,objA29_param
    ldx #<(d_objA29_param)
    stx zL1
    ldx #>(d_objA29_param)
    stx zH1
; 3:B3EE call obj_load_motion_template
    jsr z_obj_load_motion_template_x
; 3:B3F1 ld   a,(g_player_x)
    lda $2609
; 3:B3F4 ld   c,(ix+005h)
    ldy #$05
    sax
    lda (zIX),y
    sta zC1
    sax
; 3:B3F7 cp   c
    cmp zC1
; 3:B3F8 ld   (ix+016h),000h
    ldy #$16
    cla
    sta (zIX),y
; 3:B3FC ret  c
    bcs r753
    rts
r753:
; 3:B3FD ld   (ix+016h),001h
    lda #$01
    sta (zIX),y
; 3:B401 call neg_vx
    jsr z_neg_vx_x
; 3:B404 jp   neg_ax
    jmp z_neg_ax_x
z_objA_init_1D_x:
; 3:B490 ld   hl,objA1D_box
    ldx #<(d_objA1D_box)
    stx zL1
    ldx #>(d_objA1D_box)
    stx zH1
; 3:B493 call obj_set_hitbox_kind3
    jsr z_obj_set_hitbox_kind3_x
; 3:B496 call boss_hp_carry_apply
    jsr z_boss_hp_carry_apply_x
; 3:B499 ld   (ix+011h),040h
    ldy #$11
    lda #$40
    sta (zIX),y
; 3:B49D ld   (ix+010h),034h
    ldy #$10
    lda #$34
    sta (zIX),y
; 3:B4A1 ld   (ix+068h),001h
    ldy #$68
    lda #$01
    sta (zIX),y
; 3:B4A5 ld   a,(g_player_x)
    lda $2609
; 3:B4A8 sub  (ix+005h)
    ldy #$05
    sec
    sbc (zIX),y
; 3:B4AB ld   de,00300h
    stz zE1
    ldx #>($0300)
    stx zD1
; 3:B4AE jr   nc,L_B4B3
    bcs z_L_B4B3_x
; 3:B4B0 ld   de,0fd00h
    ldx #<($FD00)
    stx zE1
    ldx #>($FD00)
    stx zD1
z_L_B4B3_x:
; 3:B4B3 call set_vx
    jsr z_set_vx_x
; 3:B4B6 ld   de,00000h
    stz zE1
    stz zD1
; 3:B4B9 call set_vy
    jsr z_set_vy_x
; 3:B4BC jp   boss_spawn_intro_pair
    jmp z_boss_spawn_intro_pair_x
z_objA_init_22_x:
; 3:B5AC ld   hl,objA22_box
    ldx #<(d_objA22_box)
    stx zL1
    ldx #>(d_objA22_box)
    stx zH1
; 3:B5AF call obj_set_hitbox
    jsr z_obj_set_hitbox_x
; 3:B5B2 ld   (ix+010h),03fh
    ldy #$10
    lda #$3F
    sta (zIX),y
; 3:B5B6 ld   de,00500h
    stz zE1
    ldx #>($0500)
    stx zD1
; 3:B5B9 call set_vy
    jsr z_set_vy_x
; 3:B5BC ld   de,00000h
    stz zE1
    stz zD1
; 3:B5BF jp   set_vx
    jmp z_set_vx_x
z_objA_init_23_x:
; 3:B5C6 ld   hl,objA23_box
    ldx #<(d_objA23_box)
    stx zL1
    ldx #>(d_objA23_box)
    stx zH1
; 3:B5C9 call obj_set_hitbox
    jsr z_obj_set_hitbox_x
; 3:B5CC ld   hl,objA23_param
    ldx #<(d_objA23_param)
    stx zL1
    ldx #>(d_objA23_param)
    stx zH1
; 3:B5CF call obj_load_motion_template
    jsr z_obj_load_motion_template_x
; 3:B5D2 call cmp_player_x
    jsr z_cmp_player_x_x
; 3:B5D5 ld   a,(ix+005h)
    ldy #$05
    lda (zIX),y
; 3:B5D8 ld   b,010h
    ldx #$10
    stx zB1
; 3:B5DA jr   nc,L_B5DE
    bcc z_L_B5DE_x
; 3:B5DC ld   b,0f0h
    ldx #$F0
    stx zB1
z_L_B5DE_x:
; 3:B5DE add  a,b
    clc
    adc zB1
; 3:B5DF ld   (ix+005h),a
    ldy #$05
    sta (zIX),y
; 3:B5E2 bit  7,b
    tst #$80,zB1
; 3:B5E4 ret  z
    bne r754
    rts
r754:
; 3:B5E5 call neg_vx
    jsr z_neg_vx_x
; 3:B5E8 jp   neg_ax
    jmp z_neg_ax_x
z_objA_init_1E_x:
; 3:B6E7 ld   hl,objA1E_box
    ldx #<(d_objA1E_box)
    stx zL1
    ldx #>(d_objA1E_box)
    stx zH1
; 3:B6EA call obj_set_hitbox_kind3
    jsr z_obj_set_hitbox_kind3_x
; 3:B6ED call boss_hp_carry_apply
    jsr z_boss_hp_carry_apply_x
; 3:B6F0 xor  a
    cla
; 3:B6F1 ld   (ix+006h),a
    ldy #$06
    sta (zIX),y
; 3:B6F4 ld   (ix+010h),037h
    ldy #$10
    sax
    lda #$37
    sta (zIX),y
    sax
; 3:B6F8 ld   (ix+011h),040h
    ldy #$11
    sax
    lda #$40
    sta (zIX),y
    sax
; 3:B6FC ld   (ix+016h),a
    ldy #$16
    sta (zIX),y
; 3:B6FF inc  a
    inc a
; 3:B700 ld   (ix+068h),a
    ldy #$68
    sta (zIX),y
; 3:B703 ld   (g_boss_appearing),a
    sta $3D09
; 3:B706 call boss4_save_bg
    jsr z_boss4_save_bg_x
; 3:B709 jp   boss_spawn_intro_pair
    jmp z_boss_spawn_intro_pair_x
z_objA_init_25_x:
; 3:B85D ld   hl,objA25_box
    ldx #<(d_objA25_box)
    stx zL1
    ldx #>(d_objA25_box)
    stx zH1
; 3:B860 call obj_set_hitbox
    jsr z_obj_set_hitbox_x
; 3:B863 ld   (ix+010h),042h
    ldy #$10
    lda #$42
    sta (zIX),y
; 3:B867 ld hl,tbl_objA25_velocity-4
    ldx #<(d_tbl_objA25_velocity-4)
    stx zL1
    ldx #>(d_tbl_objA25_velocity-4)
    stx zH1
; 3:B86A ld   a,(g_boss_shot_no)
    lda $3D08
; 3:B86D add  a,a
    asl a
; 3:B86E add  a,a
    asl a
; 3:B86F call add_hl_a
    jsr z_add_hl_a_x
; 3:B872 ld   e,(hl)
    lda (zHL1)
    sta zE1
; 3:B873 inc  hl
    inc zL1
    bne m755
    inc zH1
m755:
; 3:B874 ld   d,(hl)
    lda (zHL1)
    sta zD1
; 3:B875 call set_vx
    jsr z_set_vx_x
; 3:B878 inc  hl
    inc zL1
    bne m756
    inc zH1
m756:
; 3:B879 ld   e,(hl)
    lda (zHL1)
    sta zE1
; 3:B87A inc  hl
    inc zL1
    bne m757
    inc zH1
m757:
; 3:B87B ld   d,(hl)
    lda (zHL1)
    sta zD1
; 3:B87C call cmp_player_y
    jsr z_cmp_player_y_x
; 3:B87F call c,neg_de
    bcc r758
    jsr z_neg_de_x
r758:
; 3:B882 jp   set_vy
    jmp z_set_vy_x
z_objA_init_1F_x:
; 3:B8E7 ld   hl,objA1F_box
    ldx #<(d_objA1F_box)
    stx zL1
    ldx #>(d_objA1F_box)
    stx zH1
; 3:B8EA call obj_set_hitbox_kind3
    jsr z_obj_set_hitbox_kind3_x
; 3:B8ED call boss_hp_carry_apply
    jsr z_boss_hp_carry_apply_x
; 3:B8F0 ld   (ix+010h),038h
    ldy #$10
    lda #$38
    sta (zIX),y
; 3:B8F4 ld   (ix+011h),040h
    ldy #$11
    lda #$40
    sta (zIX),y
; 3:B8F8 ld   (ix+018h),005h
    ldy #$18
    lda #$05
    sta (zIX),y
; 3:B8FC ld   (ix+068h),001h
    ldy #$68
    lda #$01
    sta (zIX),y
; 3:B900 jp   boss_spawn_intro_pair
    jmp z_boss_spawn_intro_pair_x
z_objA_init_26_x:
; 3:BACA ld   hl,objA26_box
    ldx #<(d_objA26_box)
    stx zL1
    ldx #>(d_objA26_box)
    stx zH1
; 3:BACD call obj_set_hitbox
    jsr z_obj_set_hitbox_x
; 3:BAD0 ld   (ix+010h),043h
    ldy #$10
    lda #$43
    sta (zIX),y
; 3:BAD4 ld   a,(g_boss_shot_no)
    lda $3D08
; 3:BAD7 ld   de,tbl_objA26_vx_base
    ldx #<(d_tbl_objA26_vx_base)
    stx zE1
    ldx #>(d_tbl_objA26_vx_base)
    stx zD1
; 3:BADA call read_word_table_de
    jsr z_read_word_table_de_x
; 3:BADD call set_vx
    jsr z_set_vx_x
; 3:BAE0 ld   de,00400h
    stz zE1
    ldx #>($0400)
    stx zD1
; 3:BAE3 jp   set_vy
    jmp z_set_vy_x
z_objA_init_20_x:
; 3:BB87 ld   hl,objA20_box
    ldx #<(d_objA20_box)
    stx zL1
    ldx #>(d_objA20_box)
    stx zH1
; 3:BB8A call obj_set_hitbox_kind3
    jsr z_obj_set_hitbox_kind3_x
; 3:BB8D ld   hl,objA20_param
    ldx #<(d_objA20_param)
    stx zL1
    ldx #>(d_objA20_param)
    stx zH1
; 3:BB90 call obj_load_motion_template
    jsr z_obj_load_motion_template_x
; 3:BB93 call boss_hp_carry_apply
    jsr z_boss_hp_carry_apply_x
; 3:BB96 ld   (ix+016h),050h
    ldy #$16
    lda #$50
    sta (zIX),y
; 3:BB9A ld   (ix+017h),020h
    ldy #$17
    lda #$20
    sta (zIX),y
; 3:BB9E ld   (ix+068h),001h
    ldy #$68
    lda #$01
    sta (zIX),y
; 3:BBA2 jp   boss_spawn_intro_pair
    jmp z_boss_spawn_intro_pair_x
z_objA_init_27_x:
; 3:BC8C ld   hl,objA27_box
    ldx #<(d_objA27_box)
    stx zL1
    ldx #>(d_objA27_box)
    stx zH1
; 3:BC8F call obj_set_hitbox
    jsr z_obj_set_hitbox_x
; 3:BC92 ld   (ix+010h),045h
    ldy #$10
    lda #$45
    sta (zIX),y
; 3:BC96 ld   de,00000h
    stz zE1
    stz zD1
; 3:BC99 call set_vx
    jsr z_set_vx_x
; 3:BC9C ld   de,00400h
    stz zE1
    ldx #>($0400)
    stx zD1
; 3:BC9F jp   set_vy
    jmp z_set_vy_x
z_objA_init_28_x:
; 3:BCAF ld   hl,objA27_box
    ldx #<(d_objA27_box)
    stx zL1
    ldx #>(d_objA27_box)
    stx zH1
; 3:BCB2 call obj_set_hitbox
    jsr z_obj_set_hitbox_x
; 3:BCB5 ld   (ix+010h),045h
    ldy #$10
    lda #$45
    sta (zIX),y
; 3:BCB9 ld   hl,tbl_objA28_variant
    ldx #<(d_tbl_objA28_variant)
    stx zL1
    ldx #>(d_tbl_objA28_variant)
    stx zH1
; 3:BCBC ld   a,(g_boss_shot_no)
    lda $3D08
; 3:BCBF and  003h
    and #$03
; 3:BCC1 add  a,a
    asl a
; 3:BCC2 add  a,a
    asl a
; 3:BCC3 call add_hl_a
    jsr z_add_hl_a_x
; 3:BCC6 ld   a,(hl)
    lda (zHL1)
; 3:BCC7 ld   (ix+011h),a
    ldy #$11
    sta (zIX),y
; 3:BCCA inc  hl
    inc zL1
    bne m759
    inc zH1
m759:
; 3:BCCB ld   c,(hl)
    lda (zHL1)
    sta zC1
; 3:BCCC bit  0,(ix+015h)
    ldy #$15
    lda (zIX),y
    and #$01
; 3:BCD0 ld   (ix+015h),000h
    cla
    sta (zIX),y
; 3:BCD4 inc  hl
    php
    inc zL1
    bne m760
    inc zH1
m760:
    plp
; 3:BCD5 jr   z,L_BCD8
    beq z_L_BCD8_x
; 3:BCD7 inc  hl
    inc zL1
    bne m761
    inc zH1
m761:
z_L_BCD8_x:
; 3:BCD8 ld   b,(hl)
    lda (zHL1)
    sta zB1
; 3:BCD9 ld   a,0b0h
    lda #$B0
; 3:BCDB jp   aim_velocity_at_point
    jmp z_aim_velocity_at_point_x
z_neg_ay_x:
; 1:709B ld   a,00dh
    lda #$0D
; 1:709D jr   L_70A1
    jmp z_L_70A1_x
z_neg_ax_x:
; 1:709F ld   a,00fh
    lda #$0F
    jmp z_L_70A1_x
z_objA_30_init_motion_x:
; 1:78EB ld   hl,tbl_motion_30
    ldx #<(d_tbl_motion_30)
    stx zL1
    ldx #>(d_tbl_motion_30)
    stx zH1
; 1:78EE call obj_load_motion_template
    jsr z_obj_load_motion_template_x
; 1:78F1 call cmp_player_x
    jsr z_cmp_player_x_x
; 1:78F4 jr   nc,L_78FD
    bcc z_L_78FD_x
; 1:78F6 neg
    eor #$FF
    inc a
; 1:78F8 ex   af,af'
    sta zA2
; 1:78F9 call neg_ax
    jsr z_neg_ax_x
; 1:78FC ex   af,af'
    ldx zA2
    sta zA2
    txa
z_L_78FD_x:
; 1:78FD cp   010h
    cmp #$10
; 1:78FF ret  nc
    bcc r762
    rts
r762:
; 1:7900 ld   (ix+00bh),000h
    ldy #$0B
    cla
    sta (zIX),y
; 1:7904 ret
    rts
z_boss_spawn_intro_pair_x:
; 3:AF91 ld   hl,rec_boss_intro_a
    ldx #<(d_rec_boss_intro_a)
    stx zL1
    ldx #>(d_rec_boss_intro_a)
    stx zH1
; 3:AF94 call obj_a_alloc_from_3byte_record
    jsr z_obj_a_alloc_from_3byte_record_x
; 3:AF97 ld   hl,rec_boss_intro_b
    ldx #<(d_rec_boss_intro_b)
    stx zL1
    ldx #>(d_rec_boss_intro_b)
    stx zH1
z_obj_a_alloc_from_3byte_record_x:
; 3:AF9A ld   c,(hl)
    lda (zHL1)
    sta zC1
; 3:AF9B inc  hl
    inc zL1
    bne m763
    inc zH1
m763:
; 3:AF9C ld   d,(hl)
    lda (zHL1)
    sta zD1
; 3:AF9D inc  hl
    inc zL1
    bne m764
    inc zH1
m764:
; 3:AF9E ld   e,(hl)
    lda (zHL1)
    sta zE1
; 3:AF9F jp   object_a_alloc
    jmp z_object_a_alloc_x
z_neg_vy_x:
; 1:7093 ld   a,008h
    lda #$08
; 1:7095 jr   L_70A1
    jmp z_L_70A1_x
z_cmp_player_y_x:
; 1:70CD ld   a,(g_player_y)
    lda $260B
; 1:70D0 cp   (ix+003h)
    ldy #$03
    cmp (zIX),y
; 1:70D3 ret
    bcs n765a
    sec
    bra n765b
n765a: clc
n765b:
    rts
z_cmp_player_x_x:
; 1:70D4 ld   a,(g_player_x)
    lda $2609
; 1:70D7 cp   (ix+005h)
    ldy #$05
    cmp (zIX),y
; 1:70DA ret
    bcs n766a
    sec
    bra n766b
n766a: clc
n766b:
    rts
z_boss_body_damage:
; 3:ADFC ld   a,(ix+025h)
    ldy #$25
    lda (zIX),y
; 3:ADFF cp   08ch
    cmp #$8C
; 3:AE01 ld   de,tbl_obj_a_colors
    php
    ldx #<(d_tbl_obj_a_colors)
    stx zE0
    ldx #>(d_tbl_obj_a_colors)
    stx zD0
    plp
; 3:AE04 call z,obj_set_colors
    bne r767
    jsr z_obj_set_colors
r767:
; 3:AE07 ld   a,(g_player_state)
    lda $2600
; 3:AE0A cp   002h
    cmp #$02
; 3:AE0C jr   nz,L_AE12
    bne z_L_AE12
; 3:AE0E ld   (ix+013h),000h
    ldy #$13
    cla
    sta (zIX),y
z_L_AE12:
; 3:AE12 ld   a,(ix+013h)
    ldy #$13
    lda (zIX),y
; 3:AE15 and  00bh
    and #$0B
; 3:AE17 ret  z
    bne r768
    rts
r768:
; 3:AE18 ld   a,(g_area)
    lda $2580
; 3:AE1B cp   017h
    cmp #$17
; 3:AE1D ld   a,030h
    php
    lda #$30
    plp
; 3:AE1F jr   nz,L_AE23
    bne z_L_AE23
; 3:AE21 ld   a,031h
    lda #$31
z_L_AE23:
; 3:AE23 call sound_request_filtered
    jsr sound_request_filtered
; 3:AE26 ld   de,tbl_colors_boss_hit
    ldx #<(d_tbl_colors_boss_hit)
    stx zE0
    ldx #>(d_tbl_colors_boss_hit)
    stx zD0
; 3:AE29 call obj_write_sprite_colors
    jsr z_obj_write_sprite_colors
; 3:AE2C call obj_apply_damage
    jsr z_obj_apply_damage
; 3:AE2F ret  nc
    bcs r769
    rts
r769:
; 3:AE30 ld   l,(ix+003h)
    ldy #$03
    lda (zIX),y
    sta zL0
; 3:AE33 ld   h,(ix+005h)
    ldy #$05
    lda (zIX),y
    sta zH0
; 3:AE36 ld   (g_boss_dead_yx),hl
    ldx zL0
    stx $3D05
    ldx zH0
    stx $3D05+1
; 3:AE39 xor  a
    cla
; 3:AE3A ld   (ix+068h),a
    ldy #$68
    sta (zIX),y
; 3:AE3D inc  a
    inc a
; 3:AE3E ld   (g_boss_dead),a
    sta $3D02
; 3:AE41 ld   a,(g_boss_kill_count)
    lda $25AB
; 3:AE44 inc  a
    inc a
; 3:AE45 ld   (g_boss_kill_count),a
    sta $25AB
; 3:AE48 ret
    rts
z_boss_drop_item:
; 3:AE7F ld   a,(g_stage)
    lda $2581
; 3:AE82 ld hl,tbl_boss_item_by_stage-1
    ldx #<(d_tbl_boss_item_by_stage-1)
    stx zL0
    ldx #>(d_tbl_boss_item_by_stage-1)
    stx zH0
; 3:AE85 call add_hl_a
    jsr z_add_hl_a
; 3:AE88 ld   a,(hl)
    lda (zHL0)
; 3:AE89 ld   b,a
    sta zB0
; 3:AE8A add  a,a
    asl a
; 3:AE8B add  a,a
    asl a
; 3:AE8C ld   hl,g_item_door2_keys_6
    ldx #<($26B8)
    stx zL0
    ldx #>($26B8)
    stx zH0
; 3:AE8F call add_hl_a
    jsr z_add_hl_a
; 3:AE92 ld   a,(hl)
    lda (zHL0)
; 3:AE93 and  a
; 3:AE94 ret  nz
    beq r770
    rts
r770:
; 3:AE95 ld   a,01bh
    lda #$1B
; 3:AE97 add  a,b
    clc
    adc zB0
; 3:AE98 ld   de,(g_boss_dead_yx)
    ldx $3D05
    stx zE0
    ldx $3D05+1
    stx zD0
; 3:AE9C jp   item_spawn
    jmp z_item_spawn
z_boss_appear_blink:
; 3:AEA4 ld   (ix+006h),000h
    ldy #$06
    cla
    sta (zIX),y
; 3:AEA8 dec  (ix+011h)
    ldy #$11
    lda (zIX),y
    dec a
    sta (zIX),y
; 3:AEAB jr   z,L_AEC7
    beq z_L_AEC7
; 3:AEAD ld   a,(ix+011h)
    lda (zIX),y
; 3:AEB0 cp   038h
    cmp #$38
; 3:AEB2 jr   nc,L_AEC2
    bcs z_L_AEC2
; 3:AEB4 ld   a,(g_play_frame_counter)
    lda $25B0
; 3:AEB7 and  002h
    and #$02
; 3:AEB9 ld   c,000h
    stz zC0
; 3:AEBB jr   z,L_AEBE
    beq z_L_AEBE
; 3:AEBD inc  c
    inc zC0
z_L_AEBE:
; 3:AEBE ld   a,001h
    lda #$01
; 3:AEC0 jr   L_AECD
    bra z_L_AECD
z_L_AEC2:
; 3:AEC2 ld   a,001h
    lda #$01
; 3:AEC4 ld   c,a
    sta zC0
; 3:AEC5 jr   L_AECD
    bra z_L_AECD
z_L_AEC7:
; 3:AEC7 inc  (ix+001h)
    ldy #$01
    lda (zIX),y
    inc a
    sta (zIX),y
; 3:AECA xor  a
    cla
; 3:AECB ld   c,001h
    ldx #$01
    stx zC0
z_L_AECD:
; 3:AECD ld   (ix+014h),c
    ldy #$14
    sax
    lda zC0
    sta (zIX),y
    sax
; 3:AED0 ld   (g_boss_appearing),a
    sta $3D09
; 3:AED3 xor  001h
    eor #$01
; 3:AED5 ret
    rts
z_boss_hp_carry_apply:
; 3:AED6 ld   a,(g_boss_hp_now)
    lda $3D0A
; 3:AED9 and  a
; 3:AEDA ret  z
    bne r771
    rts
r771:
; 3:AEDB ld   b,a
    sta zB0
; 3:AEDC ld   a,(g_boss_hp_carry)
    lda $3D0B
; 3:AEDF and  a
; 3:AEE0 jr   nz,L_AEE5
    bne z_L_AEE5
; 3:AEE2 ld   a,(ix+012h)
    ldy #$12
    lda (zIX),y
z_L_AEE5:
; 3:AEE5 add  a,b
    clc
    adc zB0
; 3:AEE6 srl  a
    lsr a
; 3:AEE8 ld   (ix+012h),a
    ldy #$12
    sta (zIX),y
; 3:AEEB ld   a,b
    lda zB0
; 3:AEEC ld   (g_boss_hp_carry),a
    sta $3D0B
; 3:AEEF ret
    rts
z_boss_hp_carry_apply_x:
; 3:AED6 ld   a,(g_boss_hp_now)
    lda $3D0A
; 3:AED9 and  a
; 3:AEDA ret  z
    bne r772
    rts
r772:
; 3:AEDB ld   b,a
    sta zB1
; 3:AEDC ld   a,(g_boss_hp_carry)
    lda $3D0B
; 3:AEDF and  a
; 3:AEE0 jr   nz,L_AEE5
    bne z_L_AEE5_x
; 3:AEE2 ld   a,(ix+012h)
    ldy #$12
    lda (zIX),y
z_L_AEE5_x:
; 3:AEE5 add  a,b
    clc
    adc zB1
; 3:AEE6 srl  a
    lsr a
; 3:AEE8 ld   (ix+012h),a
    ldy #$12
    sta (zIX),y
; 3:AEEB ld   a,b
    lda zB1
; 3:AEEC ld   (g_boss_hp_carry),a
    sta $3D0B
; 3:AEEF ret
    rts
z_boss_hp_carry_publish:
; 3:AEF0 ld   a,(ix+012h)
    ldy #$12
    lda (zIX),y
; 3:AEF3 ld   (g_boss_hp_now),a
    sta $3D0A
; 3:AEF6 ret
    rts
z_boss_explode_at:
; 3:AEF7 push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 3:AEF8 push bc
    ldx zB0
    phx
    ldx zC0
    phx
; 3:AEF9 call objA_free_all
    jsr z_objA_free_all
; 3:AEFC pop  bc
    plx
    plx
    stx zB0
; 3:AEFD pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 3:AEFE ld   c,02ch
    ldx #$2C
    stx zC0
z_L_AF00:
; 3:AF00 ld   a,(g_boss_dead_yx)
    lda $3D05
; 3:AF03 ld   e,(hl)
    sax
    lda (zHL0)
    sta zE0
    sax
; 3:AF04 inc  hl
    inc zL0
    bne m773
    inc zH0
m773:
; 3:AF05 add  a,e
    clc
    adc zE0
; 3:AF06 ld   e,a
    sta zE0
; 3:AF07 ld   a,(g_boss_dead_x)
    lda $3D06
; 3:AF0A ld   d,(hl)
    sax
    lda (zHL0)
    sta zD0
    sax
; 3:AF0B inc  hl
    inc zL0
    bne m774
    inc zH0
m774:
; 3:AF0C add  a,d
    clc
    adc zD0
; 3:AF0D ld   d,a
    sta zD0
; 3:AF0E push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 3:AF0F push bc
    ldx zB0
    phx
    ldx zC0
    phx
; 3:AF10 call object_a_alloc
    jsr z_object_a_alloc
; 3:AF13 pop  bc
    plx
    stx zC0
    plx
    stx zB0
; 3:AF14 pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 3:AF15 djnz L_AF00
    dec zB0
    bne z_L_AF00
; 3:AF17 ld   a,03ch
    lda #$3C
; 3:AF19 ld   (g_boss_end_timer),a
    sta $3D03
; 3:AF1C ret
    rts
z_objA_free_all:
; 3:AF7A ld   hl,g_enemyA
    ldx #<($3400)
    stx zL0
    ldx #>($3400)
    stx zH0
; 3:AF7D ld   b,00ah
    ldx #$0A
    stx zB0
z_L_AF7F:
; 3:AF7F ld   a,(hl)
    lda (zHL0)
; 3:AF80 and  a
; 3:AF81 jr   z,L_AF8A
    beq z_L_AF8A
; 3:AF83 push bc
    ldx zB0
    phx
    ldx zC0
    phx
; 3:AF84 push hl
    ldx zH0
    phx
    ldx zL0
    phx
; 3:AF85 call obj_free_hl
    jsr z_obj_free_hl
; 3:AF88 pop  hl
    plx
    stx zL0
    plx
    stx zH0
; 3:AF89 pop  bc
    plx
    stx zC0
    plx
    stx zB0
z_L_AF8A:
; 3:AF8A ld   de,00080h
    ldx #<($0080)
    stx zE0
    stz zD0
; 3:AF8D add  hl,de
    clc
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
; 3:AF8E djnz L_AF7F
    dec zB0
    bne z_L_AF7F
; 3:AF90 ret
    rts
z_boss2_attack_substate:
; 3:B534 ld   a,(ix+016h)
    ldy #$16
    lda (zIX),y
; 3:B537 dec  a
    dec a
; 3:B538 jr   z,L_B549
    beq z_L_B549
; 3:B53A jp   p,L_B56C
    bpl z_L_B56C
; 3:B53D dec  (ix+017h)
    ldy #$17
    lda (zIX),y
    dec a
    sta (zIX),y
; 3:B540 ret  nz
    beq r775
    rts
r775:
; 3:B541 ld   (ix+017h),01fh
    lda #$1F
    sta (zIX),y
z_L_B545:
; 3:B545 inc  (ix+016h)
    ldy #$16
    lda (zIX),y
    inc a
    sta (zIX),y
; 3:B548 ret
    rts
z_L_B549:
; 3:B549 ld   a,(ix+017h)
    ldy #$17
    lda (zIX),y
; 3:B54C and  007h
    and #$07
; 3:B54E jr   nz,L_B562
    bne z_L_B562
; 3:B550 ld   c,022h
    ldx #$22
    stx zC0
; 3:B552 call alloc_child_at_self
    jsr z_alloc_child_at_self
; 3:B555 jr   z,L_B562
    beq z_L_B562
; 3:B557 ld   a,(g_snd_ch0_id)
    lda $2212
; 3:B55A or   a
; 3:B55B jr   z,L_B562
    beq z_L_B562
; 3:B55D ld   a,01ch
    lda #$1C
; 3:B55F call sound_request_filtered
    jsr sound_request_filtered
z_L_B562:
; 3:B562 dec  (ix+017h)
    ldy #$17
    lda (zIX),y
    dec a
    sta (zIX),y
; 3:B565 ret  nz
    beq r776
    rts
r776:
; 3:B566 ld   (ix+017h),020h
    lda #$20
    sta (zIX),y
; 3:B56A jr   L_B545
    bra z_L_B545
z_L_B56C:
; 3:B56C dec  (ix+017h)
    ldy #$17
    lda (zIX),y
    dec a
    sta (zIX),y
; 3:B56F ret  nz
    beq r777
    rts
r777:
; 3:B570 inc  (ix+001h)
    ldy #$01
    lda (zIX),y
    inc a
    sta (zIX),y
; 3:B573 ld   (ix+006h),000h
    ldy #$06
    cla
    sta (zIX),y
; 3:B577 ld   (ix+011h),008h
    ldy #$11
    lda #$08
    sta (zIX),y
; 3:B57B call boss2_set_facing_shape
    jsr z_boss2_set_facing_shape
; 3:B57E ld   c,023h
    ldx #$23
    stx zC0
; 3:B580 call alloc_child_at_self
    jsr z_alloc_child_at_self
; 3:B583 ret  z
    bne r778
    rts
r778:
; 3:B584 ld   a,(g_snd_ch0_id)
    lda $2212
; 3:B587 or   a
; 3:B588 ret  z
    bne r779
    rts
r779:
; 3:B589 ld   a,01dh
    lda #$1D
; 3:B58B jp   sound_request_filtered
    jmp sound_request_filtered
z_alloc_child_at_self:
; 3:B58E ld   d,(ix+005h)
    ldy #$05
    lda (zIX),y
    sta zD0
; 3:B591 ld   e,(ix+003h)
    ldy #$03
    lda (zIX),y
    sta zE0
; 3:B594 push ix
    ldx zIX+1
    phx
    ldx zIX
    phx
; 3:B596 call object_a_alloc
    jsr z_object_a_alloc
; 3:B599 pop  ix
    plx
    stx zIX
    plx
    stx zIX+1
; 3:B59B ld   a,(g_alloc_ok)
    lda $3D11
; 3:B59E and  a
; 3:B59F ret
    rts
z_boss2_set_facing_shape:
; 3:B5A0 call cmp_player_x
    jsr z_cmp_player_x
; 3:B5A3 ld   b,035h
    ldx #$35
    stx zB0
; 3:B5A5 jr   nc,L_B5A8
    bcc z_L_B5A8
; 3:B5A7 inc  b
    inc zB0
z_L_B5A8:
; 3:B5A8 ld   (ix+010h),b
    ldy #$10
    lda zB0
    sta (zIX),y
; 3:B5AB ret
    rts
z_boss4_save_bg_x:
; 3:B7C1 ld   a,(ix+005h)
    ldy #$05
    lda (zIX),y
; 3:B7C4 sub  010h
    sec
    sbc #$10
; 3:B7C6 ld   h,a
    sta zH1
; 3:B7C7 ld   a,(g_vscroll_px)
    lda $2485
; 3:B7CA add  a,(ix+003h)
    ldy #$03
    clc
    adc (zIX),y
; 3:B7CD sub  02fh
    sec
    sbc #$2F
; 3:B7CF ld   l,a
    sta zL1
; 3:B7D0 ld   de,0e040h
    ldx #<($E040)
    stx zE1
    ldx #>($E040)
    stx zD1
; 3:B7D3 ld   bc,02030h
    ldx #<($2030)
    stx zC1
    ldx #>($2030)
    stx zB1
; 3:B7D6 ld   a,004h
    lda #$04
; 3:B7D8 jp   vdp_copy_rect_wrap_sy
    jmp vdp_copy_rect_wrap_sy_x
z_boss4_palette_flash:
; 3:B833 ld   a,(ix+013h)
    ldy #$13
    lda (zIX),y
; 3:B836 and  00bh
    and #$0B
; 3:B838 ld   hl,palette_boss4_normal
    php
    ldx #<(d_palette_boss4_normal)
    stx zL0
    ldx #>(d_palette_boss4_normal)
    stx zH0
    plp
; 3:B83B jr   z,L_B840
    beq z_L_B840
; 3:B83D ld   hl,palette_boss4_hit
    ldx #<(d_palette_boss4_hit)
    stx zL0
    ldx #>(d_palette_boss4_hit)
    stx zH0
z_L_B840:
; 3:B840 jp   palette_load_list
    jmp palette_load_list
z_boss6_drop_projectiles:
; 3:BC5D dec  (ix+017h)
    ldy #$17
    sax
    lda (zIX),y
    dec a
    sta (zIX),y
    sax
; 3:BC60 ret  nz
    beq r780
    rts
r780:
; 3:BC61 ld   (ix+017h),020h
    lda #$20
    sta (zIX),y
; 3:BC65 ld   d,(ix+005h)
    ldy #$05
    lda (zIX),y
    sta zD0
; 3:BC68 ld   e,(ix+003h)
    ldy #$03
    lda (zIX),y
    sta zE0
; 3:BC6B ld   c,027h
    ldx #$27
    stx zC0
; 3:BC6D push de
    ldx zD0
    phx
    ldx zE0
    phx
; 3:BC6E call object_a_alloc
    jsr z_object_a_alloc
; 3:BC71 pop  de
    plx
    stx zE0
    plx
    stx zD0
; 3:BC72 ld   bc,00228h
    ldx #<($0228)
    stx zC0
    ldx #>($0228)
    stx zB0
z_L_BC75:
; 3:BC75 push de
    ldx zD0
    phx
    ldx zE0
    phx
; 3:BC76 push bc
    ldx zB0
    phx
    ldx zC0
    phx
; 3:BC77 call object_a_alloc_with_param
    jsr z_object_a_alloc_with_param
; 3:BC7A pop  bc
    plx
    stx zC0
    plx
    stx zB0
; 3:BC7B pop  de
    plx
    stx zE0
    plx
    stx zD0
; 3:BC7C djnz L_BC75
    dec zB0
    bne z_L_BC75
; 3:BC7E ld   hl,g_boss_shot_no
    ldx #<($3D08)
    stx zL0
    ldx #>($3D08)
    stx zH0
; 3:BC81 inc  (hl)
    lda (zHL0)
    inc a
    sta (zHL0)
; 3:BC82 ld   a,(g_snd_ch0_id)
    lda $2212
; 3:BC85 or   a
; 3:BC86 ret  z
    bne r781
    clc
    rts
r781:
; 3:BC87 ld   a,019h
    lda #$19
; 3:BC89 jp   sound_request_filtered
    jmp sound_request_filtered
d_objA2A_box:
m_3_AD8A:
    .byte $F1,$F8,$10,$10
d_objA2B_box:
m_3_ADBD:
    .byte $F6,$FD,$07,$07
d_objA30_box:
m_3_ADDE:
    .byte $F1,$F8,$10,$10
d_objA21_param:
m_3_AFC4:
    .byte $00,$F0,$00,$F0,$01,$C8,$00,$00,$00,$4B,$07
d_tbl_objA21_orbit:
m_3_B015:
    .byte $11,$77
m_3_B017:
    .byte $19,$69
m_3_B019:
    .byte $27,$61
m_3_B01B:
    .byte $37,$61
m_3_B01D:
    .byte $46,$69
m_3_B01F:
    .byte $4E,$77
m_3_B021:
    .byte $4E,$88
m_3_B023:
    .byte $49,$97
m_3_B025:
    .byte $37,$9F
m_3_B027:
    .byte $27,$9F
m_3_B029:
    .byte $19,$97
m_3_B02B:
    .byte $11,$88
d_tbl_boss1_explosions:
m_3_B0BF:
    .byte $00,$00
m_3_B0C1:
    .byte $F7,$F5
m_3_B0C3:
    .byte $F6,$01
m_3_B0C5:
    .byte $F8,$0B
m_3_B0C7:
    .byte $F0,$FB
m_3_B0C9:
    .byte $EE,$05
d_objA1B_param:
m_3_B0E8:
    .byte $00,$00,$00,$08,$00,$00,$00,$00,$00,$2E,$40
d_objA1B_box:
m_3_B0F3:
    .byte $E1,$F6,$20,$19
d_rec_boss1_move_0:
m_3_B24D:
    .byte $06,$00,$09
d_rec_boss1_move_1:
m_3_B250:
    .byte $FA,$00,$09
d_rec_boss1_move_2:
m_3_B253:
    .byte $00,$08,$09
d_rec_boss1_move_3:
m_3_B256:
    .byte $00,$F8,$09
d_objA24_param:
m_3_B29B:
    .byte $00,$05,$00,$00,$01,$00,$00,$00,$00,$3E,$00
d_objA24_box:
m_3_B2A6:
    .byte $E6,$F8,$1A,$10
d_tbl_boss3_explosions:
m_3_B2EC:
    .byte $01,$FD
m_3_B2EE:
    .byte $FD,$05
m_3_B2F0:
    .byte $F9,$FA
m_3_B2F2:
    .byte $F7,$00
m_3_B2F4:
    .byte $F5,$06
m_3_B2F6:
    .byte $EF,$FF
d_objA1C_param:
m_3_B316:
    .byte $00,$00,$00,$04,$00,$00,$00,$00,$00,$31,$40
d_objA1C_box:
m_3_B321:
    .byte $F8,$F8,$07,$11
d_tbl_boss3_wave_dy:
m_3_B390:
    .byte $F9,$FB,$FE,$02,$07,$0D,$14,$1B,$21,$26,$2A,$2D,$2F
d_tbl_boss3_wave_dy_last:
m_3_B39D:
    .byte $30
d_objA29_param:
m_3_B407:
    .byte $00,$01,$00,$FC,$01,$00,$00,$50,$00,$41,$17
d_objA29_box:
m_3_B412:
    .byte $F1,$F8,$10,$10
d_tbl_boss2_explosions:
m_3_B484:
    .byte $00,$FA
m_3_B486:
    .byte $FE,$06
m_3_B488:
    .byte $F6,$FF
m_3_B48A:
    .byte $F0,$F5
m_3_B48C:
    .byte $F1,$0A
m_3_B48E:
    .byte $ED,$02
d_objA1D_box:
m_3_B4BF:
    .byte $EC,$F7,$0B,$12
d_objA22_box:
m_3_B5C2:
    .byte $F1,$F8,$10,$10
d_objA23_param:
m_3_B5EB:
    .byte $00,$02,$99,$01,$01,$00,$00,$ED,$FF,$40,$28
d_objA23_box:
m_3_B5F6:
    .byte $F1,$F8,$10,$10
d_tbl_boss45_explosions:
m_3_B6D7:
    .byte $02,$03
m_3_B6D9:
    .byte $FB,$F8
m_3_B6DB:
    .byte $F5,$FF
m_3_B6DD:
    .byte $EF,$09
m_3_B6DF:
    .byte $E9,$F7
m_3_B6E1:
    .byte $EB,$01
m_3_B6E3:
    .byte $E2,$04
m_3_B6E5:
    .byte $DE,$F9
d_objA1E_box:
m_3_B70C:
    .byte $D3,$F9,$0C,$12
d_tbl_boss4_positions:
d_P_B79E:
m_3_B79E:
    .byte $C0,$42
m_3_B7A0:
    .byte $90,$59
m_3_B7A2:
    .byte $40,$4F
m_3_B7A4:
    .byte $60,$3C
m_3_B7A6:
    .byte $B0,$50
m_3_B7A8:
    .byte $70,$38
m_3_B7AA:
    .byte $A0,$45
m_3_B7AC:
    .byte $50,$5D
m_3_B7AE:
    .byte $80,$46
d_tbl_objA25_velocity:
m_3_B885:
    .word $0500
m_3_B887:
    .word $0000
m_3_B889:
    .word $0453
m_3_B88B:
    .word $0280
m_3_B88D:
    .word $0280
m_3_B88F:
    .word $0453
m_3_B891:
    .word $0000
m_3_B893:
    .word $0500
m_3_B895:
    .word $FD80
m_3_B897:
    .word $0453
m_3_B899:
    .word $FBAD
m_3_B89B:
    .word $0280
m_3_B89D:
    .word $FB00
m_3_B89F:
    .word $0000
d_objA25_box:
m_3_B8A1:
    .byte $F1,$F8,$10,$10
d_objA1F_box:
m_3_B903:
    .byte $D4,$F7,$0F,$12
d_tbl_boss5_moves:
d_P_BA6A:
m_3_BA6A:
    .byte $03,$04
m_3_BA6C:
    .byte $02,$05
m_3_BA6E:
    .byte $04,$03
m_3_BA70:
    .byte $05,$03
m_3_BA72:
    .byte $01,$01
m_3_BA74:
    .byte $03,$02
m_3_BA76:
    .byte $05,$04
m_3_BA78:
    .byte $01,$00
m_3_BA7A:
    .byte $02,$06
m_3_BA7C:
    .byte $04,$02
m_3_BA7E:
    .byte $05,$05
m_3_BA80:
    .byte $01,$07
m_3_BA82:
    .byte $03,$06
m_3_BA84:
    .byte $03,$00
m_3_BA86:
    .byte $02,$07
m_3_BA88:
    .byte $04,$01
d_tbl_boss5_velocity:
m_3_BA8A:
    .word $0000
m_3_BA8C:
    .word $FA00
m_3_BA8E:
    .word $0600
m_3_BA90:
    .word $FE00
m_3_BA92:
    .word $0600
m_3_BA94:
    .word $0000
m_3_BA96:
    .word $0600
m_3_BA98:
    .word $0200
m_3_BA9A:
    .word $0000
m_3_BA9C:
    .word $0600
m_3_BA9E:
    .word $FA00
m_3_BAA0:
    .word $0200
m_3_BAA2:
    .word $FA00
m_3_BAA4:
    .word $0000
m_3_BAA6:
    .word $FA00
m_3_BAA8:
    .word $FE00
d_objA26_box:
m_3_BAE6:
    .byte $F1,$F8
d_tbl_objA26_vx_base:
m_3_BAE8:
    .byte $10,$10
d_tbl_objA26_vx:
m_3_BAEA:
    .word $01B6
m_3_BAEC:
    .word $FE4A
m_3_BAEE:
    .word $FC94
m_3_BAF0:
    .word $0000
m_3_BAF2:
    .word $036C
d_tbl_boss6_explosions:
m_3_BB65:
    .byte $01,$F8
m_3_BB67:
    .byte $FF,$0A
m_3_BB69:
    .byte $FC,$02
m_3_BB6B:
    .byte $F6,$FB
m_3_BB6D:
    .byte $F1,$08
m_3_BB6F:
    .byte $ED,$F9
m_3_BB71:
    .byte $EC,$02
m_3_BB73:
    .byte $E3,$00
m_3_BB75:
    .byte $E1,$09
m_3_BB77:
    .byte $DF,$F7
d_objA20_param:
m_3_BBA5:
    .byte $00,$00,$00,$03,$00,$00,$00,$00,$00,$3A,$40
d_objA20_box:
m_3_BBB0:
    .byte $D5,$FA,$0E,$0B
d_objA27_box:
m_3_BCA2:
    .byte $F1,$F8,$10,$10
d_tbl_objA28_variant:
m_3_BCDE:
    .byte $10,$50,$30,$D0
m_3_BCE2:
    .byte $10,$70,$30,$D0
m_3_BCE6:
    .byte $20,$C0,$30,$D0
m_3_BCEA:
    .byte $20,$B0,$30,$D0
d_rec_boss_intro_a:
m_3_AFA2:
    .byte $21,$06,$5D
d_rec_boss_intro_b:
m_3_AFA5:
    .byte $21,$FA,$03
d_tbl_colors_boss_hit:
m_3_AE49:
    .byte $0C,$0C,$0C,$0C,$0C,$0C,$0C,$0C,$0C,$0C,$0C,$0C
d_tbl_boss_item_by_stage:
m_3_AE9F:
    .byte $05,$01,$02,$03,$04
d_palette_boss4_normal:
m_3_B843:
    .byte $06,$63,$05
m_3_B846:
    .byte $07,$31,$02
m_3_B849:
    .byte $08,$42,$02
m_3_B84C:
    .byte $09,$42,$03
m_3_B84F:
    .byte $FF
d_palette_boss4_hit:
m_3_B850:
    .byte $06,$77,$07
m_3_B853:
    .byte $07,$77,$07
m_3_B856:
    .byte $08,$77,$07
m_3_B859:
    .byte $09,$77,$07
m_3_B85C:
    .byte $FF
.segment "ZTAB"
t_1_6E7E:
    .addr z_objA_init_01
    .addr z_objA_init_02
    .addr z_objA_init_03
    .addr z_objA_init_04
    .addr z_objA_init_05
    .addr z_objA_init_06
    .addr z_objA_init_07
    .addr z_objA_init_08
    .addr z_objA_init_09
    .addr z_objA_init_0A
    .addr z_objA_init_0B
    .addr z_objA_init_0C
    .addr z_objA_init_0D
    .addr z_objA_init_0E
    .addr z_objA_init_0F
    .addr z_objA_init_10
    .addr z_objA_init_11
    .addr z_objA_init_12
    .addr z_objA_init_13
    .addr z_objA_init_14
    .addr z_objA_init_15
    .addr z_objA_init_16
    .addr z_objA_init_17
    .addr z_objA_init_18
    .addr z_objA_init_19
    .addr z_objA_init_1A
    .addr z_objA_init_1B
    .addr z_objA_init_1C
    .addr z_objA_init_1D
    .addr z_objA_init_1E
    .addr z_objA_init_1F
    .addr z_objA_init_20
    .addr z_objA_init_21
    .addr z_objA_init_22
    .addr z_objA_init_23
    .addr z_objA_init_24
    .addr z_objA_init_25
    .addr z_objA_init_26
    .addr z_objA_init_27
    .addr z_objA_init_28
    .addr z_objA_init_29
    .addr z_objA_init_2A
    .addr z_objA_init_2B
    .addr z_objA_init_2C
    .addr z_objA_init_2D
    .addr z_objA_init_2D
    .addr z_objA_init_2F
    .addr z_objA_init_30
    .addr z_objA_init_08
    .addr z_objA_init_08
    .addr z_objA_init_08
    .addr z_objA_init_34
    .addr z_objA_init_35
    .addr z_objA_init_36
    .addr z_objA_init_37
    .addr z_objA_init_38
    .addr z_objA_init_39
t_2_802C:
    .addr z_objB_door_key_c8bc
    .addr z_objB_door_open_anim
    .addr z_objB_door_clear_terrain
    .addr z_objB_door_st3_mask_sprites
t_2_803E:
    .addr z_objB_door_key_c8a4
    .addr z_objB_door_open_anim
    .addr z_objB_door_clear_terrain
    .addr z_objB_door_st3_mask_sprites
t_2_80AE:
    .addr z_objB_door_key_boss_room
    .addr z_objB_door_open_anim
    .addr z_objB_door_clear_terrain
    .addr z_objB_boss_door_st3_enter
t_2_8762:
    .addr z_player_jump_st0_takeoff
    .addr z_player_jump_st1_airborne
    .addr z_player_jump_st2_touchdown
    .addr z_player_jump_st3_land_result
t_2_957E:
    .addr z_objB_statue_st0_wait_touch
    .addr z_objB_statue_st1_show_message
    .addr z_objB_statue_st2_remove_kill_enemies
t_2_960B:
    .addr z_objB_face_st0_wait_onscreen
    .addr z_objB_face_st1_attack_cycle
    .addr z_objB_face_st2_wait_redraw
    .addr z_objB_face_st3_explode_reward
t_2_97B8:
    .addr z_objB_mask_st0_track_and_fire
    .addr z_objB_mask_st1_break
    .addr z_obj_b_free
t_3_AB09:
    .addr z_walker_st0_accel_down
    .addr z_walker_st1_decel_then_stop
    .addr z_walker_st2_stand_attack
t_1_6E7E_x:
    .addr z_objA_init_01_x
    .addr z_objA_init_02_x
    .addr z_objA_init_03_x
    .addr z_objA_init_04_x
    .addr z_objA_init_05_x
    .addr z_objA_init_06_x
    .addr z_objA_init_07_x
    .addr z_objA_init_08_x
    .addr z_objA_init_09_x
    .addr z_objA_init_0A_x
    .addr z_objA_init_0B_x
    .addr z_objA_init_0C_x
    .addr z_objA_init_0D_x
    .addr z_objA_init_0E_x
    .addr z_objA_init_0F_x
    .addr z_objA_init_10_x
    .addr z_objA_init_11_x
    .addr z_objA_init_12_x
    .addr z_objA_init_13_x
    .addr z_objA_init_14_x
    .addr z_objA_init_15_x
    .addr z_objA_init_16_x
    .addr z_objA_init_17_x
    .addr z_objA_init_18_x
    .addr z_objA_init_19_x
    .addr z_objA_init_1A_x
    .addr z_objA_init_1B_x
    .addr z_objA_init_1C_x
    .addr z_objA_init_1D_x
    .addr z_objA_init_1E_x
    .addr z_objA_init_1F_x
    .addr z_objA_init_20_x
    .addr z_objA_init_21_x
    .addr z_objA_init_22_x
    .addr z_objA_init_23_x
    .addr z_objA_init_24_x
    .addr z_objA_init_25_x
    .addr z_objA_init_26_x
    .addr z_objA_init_27_x
    .addr z_objA_init_28_x
    .addr z_objA_init_29_x
    .addr z_objA_init_2A_x
    .addr z_objA_init_2B_x
    .addr z_objA_init_2C_x
    .addr z_objA_init_2D_x
    .addr z_objA_init_2D_x
    .addr z_objA_init_2F_x
    .addr z_objA_init_30_x
    .addr z_objA_init_08_x
    .addr z_objA_init_08_x
    .addr z_objA_init_08_x
    .addr z_objA_init_34_x
    .addr z_objA_init_35_x
    .addr z_objA_init_36_x
    .addr z_objA_init_37_x
    .addr z_objA_init_38_x
    .addr z_objA_init_39_x
t_1_6873:
    .addr z_objA_upd_01
    .addr z_objA_upd_02
    .addr z_objA_upd_03
    .addr z_objA_upd_04
    .addr z_objA_upd_05
    .addr z_objA_upd_06
    .addr z_objA_upd_07
    .addr z_objA_upd_08
    .addr z_objA_upd_09
    .addr z_objA_upd_0A
    .addr z_objA_upd_0B
    .addr z_objA_upd_0C
    .addr z_objA_upd_0D
    .addr z_objA_upd_0E
    .addr z_objA_upd_0F
    .addr z_objA_upd_10
    .addr z_objA_upd_11
    .addr z_objA_upd_12
    .addr z_objA_upd_13
    .addr z_objA_upd_14
    .addr z_objA_upd_15
    .addr z_objA_upd_16
    .addr z_objA_upd_17
    .addr z_objA_upd_18
    .addr z_objA_upd_18
    .addr z_objA_upd_1A
    .addr z_objA_upd_1B
    .addr z_objA_upd_1C
    .addr z_objA_upd_1D
    .addr z_objA_upd_1E
    .addr z_objA_upd_1F
    .addr z_objA_upd_20
    .addr z_objA_upd_21
    .addr z_objA_upd_22
    .addr z_objA_upd_23
    .addr z_objA_upd_24
    .addr z_objA_upd_25
    .addr z_objA_upd_26
    .addr z_objA_upd_27
    .addr z_objA_upd_28
    .addr z_objA_upd_29
    .addr z_objA_upd_2A
    .addr z_objA_upd_2B
    .addr z_objA_upd_2C
    .addr z_objA_upd_2D
    .addr z_objA_upd_2D
    .addr z_objA_upd_2F
    .addr z_objA_upd_30
    .addr z_objA_init_08
    .addr z_objA_init_08
    .addr z_objA_init_08
    .addr z_objA_upd_34
    .addr z_objA_upd_34
    .addr z_objA_upd_34
    .addr z_objA_upd_34
    .addr z_objA_upd_34
    .addr z_objA_upd_34
    .addr z_objA_upd_3A
t_1_6D23:
    .addr z_formation01_init_8_slots
    .addr z_formation02_init
    .addr z_formation03_init_at_player_x
    .addr z_formation04_init
    .addr z_formation05_init
    .addr z_formation06_init
    .addr z_formation07_init_objA0C
    .addr z_formation08_init_objA0D
    .addr z_formation09_init_objA0F
    .addr z_formation10_init_objA10_x4
    .addr z_formation11_init_objA11
    .addr z_formation12_init_objA15
    .addr z_formation13_init_objA17
    .addr z_formation14_init_objA18
    .addr z_formation15_init_objA19
    .addr z_formation16_init_objA1A
t_1_737B:
    .addr z_objB_init_01
    .addr z_objB_init_02
    .addr z_objB_init_02
    .addr z_objB_init_04
    .addr z_objB_init_05
    .addr z_objB_init_06
    .addr z_spawn_obj_b_kind_none
    .addr z_objB_init_08
    .addr z_objA_init_08
    .addr z_objB_init_10
    .addr z_objB_init_11
    .addr z_objB_init_12
    .addr z_objB_init_12
    .addr z_objB_init_12
    .addr z_objB_init_15
    .addr z_objB_init_16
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
t_1_7565:
    .addr z_objB_upd_01
    .addr z_objB_upd_02
    .addr z_objB_upd_03
    .addr z_objB_upd_04
    .addr z_objB_upd_05
    .addr z_objB_upd_06
    .addr z_obj_b_upd_none
    .addr z_objB_upd_08
    .addr z_objA_init_08
    .addr z_objB_upd_10
    .addr z_objB_upd_11
    .addr z_objB_upd_12
    .addr z_objB_upd_12
    .addr z_objB_upd_12
    .addr z_objB_upd_15
    .addr z_objB_upd_10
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
t_1_78CA:
    .addr z_shot1_setup_given_velocity
    .addr z_shot2_setup_aimed
    .addr z_shot3_setup_wall_pass_area13
    .addr z_objA_30_init_motion
t_1_7ED2:
    .addr z_item_fx_counter_01_0C
    .addr z_item_fx_02_screen_clear
    .addr z_item_fx_03_invincible
    .addr z_item_fx_04_shot_power
    .addr z_item_fx_05_ram_invincible
    .addr z_item_fx_count_only
    .addr z_item_fx_set_timer_13
    .addr z_item_fx_count_only
    .addr z_item_fx_count_only
    .addr z_item_fx_0A_0B_map
    .addr z_item_fx_0A_0B_map
    .addr z_item_fx_counter_01_0C
    .addr z_item_fx_0D_scroll_stop
    .addr z_item_fx_0E_warp_ticket
t_1_7ED2_x:
    .addr z_item_fx_counter_01_0C_x
    .addr z_item_fx_02_screen_clear_x
    .addr z_item_fx_03_invincible_x
    .addr z_item_fx_04_shot_power_x
    .addr z_item_fx_05_ram_invincible_x
    .addr z_item_fx_count_only_x
    .addr z_item_fx_set_timer_13_x
    .addr z_item_fx_count_only_x
    .addr z_item_fx_count_only_x
    .addr z_item_fx_0A_0B_map_x
    .addr z_item_fx_0A_0B_map_x
    .addr z_item_fx_counter_01_0C_x
    .addr z_item_fx_0D_scroll_stop_x
    .addr z_item_fx_0E_warp_ticket_x
t_2_868B:
    .addr z_player_st0_walk
    .addr z_player_st1_jump
    .addr z_player_st2_death
    .addr z_player_st3_drawn_in
    .addr z_player_st4_swim
    .addr z_player_st5_reset
t_2_91A1_x:
    .addr z_player_shot_move_vertical_x
    .addr z_player_shot_move_vert_break_tiles_x
    .addr z_player_shot_move_vert_break_tiles_x
    .addr z_player_shot_move_vert_break_tiles_x
    .addr z_player_shot_orbit_player_x
    .addr z_player_shot_move_stop_vx_at_wall_x
    .addr z_player_shot_move_stop_vx_at_wall_x
    .addr z_player_shot_move_vert_break_tiles_x
    .addr z_player_shot_move_xy_x
    .addr z_player_shot_move_xy_x
    .addr z_player_shot_move_xy_x
    .addr z_player_shot_move_xy_x
    .addr z_player_shot_move_xy_x
    .addr z_player_shot_move_xy_x
    .addr z_player_shot15_init_then_move_x
t_2_91A1:
    .addr z_player_shot_move_vertical
    .addr z_player_shot_move_vert_break_tiles
    .addr z_player_shot_move_vert_break_tiles
    .addr z_player_shot_move_vert_break_tiles
    .addr z_player_shot_orbit_player
    .addr z_player_shot_move_stop_vx_at_wall
    .addr z_player_shot_move_stop_vx_at_wall
    .addr z_player_shot_move_vert_break_tiles
    .addr z_player_shot_move_xy
    .addr z_player_shot_move_xy
    .addr z_player_shot_move_xy
    .addr z_player_shot_move_xy
    .addr z_player_shot_move_xy
    .addr z_player_shot_move_xy
    .addr z_player_shot15_init_then_move
t_3_ADED:
    .addr z_boss1_control
    .addr z_boss2_control
    .addr z_boss3_control
    .addr z_boss4_control
    .addr z_boss5_control
    .addr z_boss6_control
t_2_9A02:
    .addr z_objA01_st0_straight_end
    .addr z_objA01_turn_end_go_straight
    .addr z_objA01_straight_end_turn_neg_xy
    .addr z_objA01_turn_end_go_straight_long
    .addr z_objA01_straight_end_turn_neg_xy
    .addr z_objA01_turn_end_go_straight
    .addr z_objA01_st6_turn_neg_x
    .addr z_objA01_turn_end_go_straight_long
    .addr z_objA01_straight_end_turn_neg_xy
    .addr z_objA01_turn_end_go_straight
    .addr z_objA01_straight_end_turn_neg_xy
    .addr z_objA01_turn_end_go_straight_long
    .addr z_objA01_st12_fly_off
t_3_A140:
    .addr z_jumper_st0_wait
    .addr z_jumper_choose_dir
    .addr z_jumper_jump_up
    .addr z_jumper_jump_down
    .addr z_jumper_jump_left
    .addr z_jumper_jump_right
    .addr z_jumper_st6_rechoose_jump
t_3_A499:
    .addr z_jumper_st0_wait
    .addr z_hopper_choose_dir
    .addr z_hopper_long_jump_up
    .addr z_hopper_long_jump_down
    .addr z_hopper_long_jump_left
    .addr z_hopper_long_jump_right
    .addr z_hopper_short_jump_up
    .addr z_hopper_short_jump_down
    .addr z_hopper_short_jump_left
    .addr z_hopper_short_jump_right
t_3_A6F9:
    .addr z_wander_st0_initial_wait
    .addr z_wander_st1_choose_dir
    .addr z_wander_st2_move
t_3_AA04:
    .addr z_jumper_st0_wait
    .addr z_objA17_st1_blink_before_jump
    .addr z_jumper_jump_up
    .addr z_jumper_jump_down
    .addr z_jumper_jump_left
    .addr z_jumper_jump_right
    .addr z_jumper_st6_rechoose_jump
t_3_AB5E:
    .addr z_objA1A_st0_fly_until_over_player
    .addr z_objA1A_st1_hover_attack
    .addr z_objA1A_st2_rise_to_ceiling
    .addr z_objA1A_st3_leave_anim
t_3_A787:
    .addr z_wander_set_velocity_right
    .addr z_wander_set_velocity_right
    .addr z_wander_set_velocity_left
    .addr z_wander_set_velocity_left
    .addr z_wander_set_velocity_down
    .addr z_wander_set_velocity_up
    .addr z_wander_turn_toward_player_y
    .addr z_wander_turn_toward_player_x
t_3_B105:
    .addr z_boss1_st0_appear
    .addr z_boss1_st1_move
    .addr z_boss1_st2_stop_and_fire
    .addr z_boss1_st3_shake_choose_move
    .addr z_boss1_st4_fire_in_line
t_3_B725:
    .addr z_boss4_st0_blink_in
    .addr z_boss4_st1_wait_then_fire
    .addr z_boss4_st2_wait_then_vanish
    .addr z_boss4_st3_relocate
    .addr z_boss4_st4_reappear
t_3_B91B:
    .addr z_boss5_st0_appear
    .addr z_boss5_st1_pos1_choose_move
    .addr z_boss5_st2_pos2_choose_move
    .addr z_boss5_st3_pos3_choose_move
    .addr z_boss5_st4_pos4_choose_move
    .addr z_boss5_st5_pos5_choose_move
    .addr z_boss5_st6_moving
t_1_6E7E_b:
    .byte 6,6,6,6,6,6,6,0,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,0,0,6,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,0,0,0,0,5,0,0,0,0,0,0,0,0,0
t_1_6E7E_x_b:
    .byte 6,6,6,6,6,6,6,0,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,0,0,6,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,0,0,0,0,5,0,0,0,0,0,0,0,0,0
t_1_6873_b:
    .byte 6,6,6,6,6,6,6,0,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,0,0,6,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,0,0,0,0,5,0,0,0,0,0,0,0,0,0,0
t_3_ADED_b:
    .byte 5,5,5,5,5,5
.segment "ZDATA"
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
d_tbl_motion_30:
m_1_7905:
    .byte $00,$05,$00,$00,$01,$00,$00,$10,$00,$3D
d_tbl_shot_kind_base:
m_1_790F:
    .byte $00
m_1_7910:
    .byte $02,$02,$02,$02,$02,$01,$02,$02
m_1_7918:
    .byte $02,$02,$02,$02,$02,$02,$02,$02
m_1_7920:
    .byte $02,$02,$02,$02,$02,$02,$02,$04
m_1_7928:
    .byte $04,$04
d_tbl_shot_power:
m_1_7FBB:
    .byte $01,$12
m_1_7FBD:
    .byte $03,$14
m_1_7FBF:
    .byte $06,$16
    .byte $06,$00,$B7,$C8   ; 원본이 표 밖에서 읽는 코드 바이트
d_tbl_objB_place:
m_2_827E:
    .byte $0A,$A0
m_2_8280:
    .byte $09,$20
m_2_8282:
    .byte $0D,$C0
m_2_8284:
    .byte $08,$C0
m_2_8286:
    .byte $0B,$40
m_2_8288:
    .byte $0C,$A0
m_2_828A:
    .byte $09,$80
m_2_828C:
    .byte $0A,$80
m_2_828E:
    .byte $0B,$40
m_2_8290:
    .byte $0C,$80
m_2_8292:
    .byte $0D,$40
m_2_8294:
    .byte $08,$C0
m_2_8296:
    .byte $09,$C0
m_2_8298:
    .byte $0B,$80
m_2_829A:
    .byte $08,$60
m_2_829C:
    .byte $09,$60
m_2_829E:
    .byte $0A,$60
m_2_82A0:
    .byte $0B,$60
m_2_82A2:
    .byte $0C,$60
m_2_82A4:
    .byte $0D,$60
m_2_82A6:
    .byte $12,$C0
m_2_82A8:
    .byte $11,$40
m_2_82AA:
    .byte $15,$80
m_2_82AC:
    .byte $10,$C0
m_2_82AE:
    .byte $13,$40
m_2_82B0:
    .byte $14,$40
m_2_82B2:
    .byte $18,$40
m_2_82B4:
    .byte $17,$20
m_2_82B6:
    .byte $1B,$60
m_2_82B8:
    .byte $16,$20
m_2_82BA:
    .byte $19,$A0
m_2_82BC:
    .byte $1A,$40
d_objB_part_rec_82BE:
m_2_82BE:
    .byte $04,$BE,$08,$10,$10,$80,$B0
d_objB_part_rec_82C5:
m_2_82C5:
    .byte $04,$F4,$18,$10,$10,$80,$B0
d_objB_part_rec_82CC:
m_2_82CC:
    .byte $04,$F2,$09,$10,$10,$80,$B0
d_objB_part_rec_82D3:
m_2_82D3:
    .byte $0B,$F0,$10,$13,$01,$FF,$FF,$00
    .byte $21,$D2,$62,$3E,$04,$CD,$69,$54   ; 원본이 표 밖에서 읽는 코드 바이트
d_tbl_player_frame_ptr:
m_2_8CC4:
    .word d_player_frame_recs
m_2_8CC6:
    .word d_player_frame_recs
m_2_8CC8:
    .word d_player_frame_recs
m_2_8CCA:
    .word d_player_frame_recs
m_2_8CCC:
    .word d_player_frame_recs
m_2_8CCE:
    .word d_player_frame_recs
m_2_8CD0:
    .word d_player_frame_recs
m_2_8CD2:
    .word d_player_frame_recs
m_2_8CD4:
    .word d_player_frame_recs
m_2_8CD6:
    .word d_player_frame_recs_death
m_2_8CD8:
    .word d_player_frame_recs_death
m_2_8CDA:
    .word d_player_frame_recs_death
m_2_8CDC:
    .word d_player_frame_recs_death
m_2_8CDE:
    .word d_player_frame_recs_swim
m_2_8CE0:
    .word d_player_frame_recs_swim
m_2_8CE2:
    .word d_player_frame_recs_swim
m_2_8CE4:
    .word d_player_frame_recs_death_water_first
m_2_8CE6:
    .word d_player_frame_recs_death
m_2_8CE8:
    .word d_player_frame_recs_death
m_2_8CEA:
    .word d_player_frame_recs_death
d_player_frame_recs:
m_2_8CEC:
    .byte $E3,$F8,$00,$0D,$E3,$F8,$04,$4E,$F3,$F8,$08,$0D,$F3,$F8,$0C,$4E
d_player_frame_recs_swim:
m_2_8CFC:
    .byte $EC,$F8,$00,$0D,$EC,$F8,$04,$4E,$FC,$F8,$08,$0C,$FC,$F8,$0C,$4F
d_player_frame_recs_death:
m_2_8D0C:
    .byte $EC,$F8,$00,$0A,$EC,$F8,$04,$4C,$FC,$F8,$08,$0A,$FC,$F8,$0C,$4C
d_player_frame_recs_death_water_first:
m_2_8D1C:
    .byte $EC,$F8,$00,$0A,$EC,$F8,$04,$4C,$FC,$F8,$08,$00,$FC,$F8,$0C
d_player_flash_colours_alt:
m_2_8D2B:
    .byte $00
d_player_flash_colours:
m_2_8D2C:
    .byte $EC,$F8,$00,$0A,$EC,$F8,$00,$0A,$FC,$F8,$00,$0A,$FC,$F8,$00,$0A
d_anim_swim:
m_2_8D3C:
    .byte $05,$38,$3C,$34,$3C
d_anim_walk:
m_2_8D41:
    .byte $05,$00,$04,$08,$04
d_anim_jump:
m_2_8D46:
    .byte $04,$0C,$0C,$04
d_anim_jump_time:
m_2_8D4A:
    .byte $02,$FF,$FF
d_anim_death_time:
m_2_8D4D:
    .byte $06,$06,$06,$06,$06,$06,$06,$06,$FF,$FF
d_anim_death_ground:
m_2_8D57:
    .byte $24,$28,$2C,$28,$2C,$28,$2C,$28,$30,$30
d_anim_death_water:
m_2_8D61:
    .byte $40,$44,$48,$44,$48,$44,$48,$44,$4C,$4C
d_anim_drawn_in:
m_2_8D6B:
    .byte $14,$18,$1C,$20
d_anim_drawn_in_time:
m_2_8D6F:
    .byte $02,$05,$06,$FF,$FF
d_tbl_walk_speed_ptr:
m_2_8D74:
    .word d_tbl_speed_lv0
m_2_8D76:
    .word d_tbl_speed_lv1
m_2_8D78:
    .word d_tbl_speed_lv2
m_2_8D7A:
    .word d_tbl_speed_lv3
m_2_8D7C:
    .word d_tbl_speed_lv3
m_2_8D7E:
    .word d_tbl_speed_lv3
d_tbl_speed_lv0:
m_2_8D80:
    .byte $00,$00,$00,$00
m_2_8D84:
    .byte $A0,$01,$00,$00
m_2_8D88:
    .byte $A0,$01,$60,$FE
m_2_8D8C:
    .byte $00,$00,$60,$FE
m_2_8D90:
    .byte $60,$FE,$60,$FE
m_2_8D94:
    .byte $60,$FE,$00,$00
m_2_8D98:
    .byte $60,$FE,$A0,$01
m_2_8D9C:
    .byte $00,$00,$A0,$01
m_2_8DA0:
    .byte $A0,$01,$A0,$01
d_tbl_speed_lv1:
m_2_8DA4:
    .byte $00,$00,$00,$00
m_2_8DA8:
    .byte $C3,$02,$00,$00
m_2_8DAC:
    .byte $C3,$02,$3D,$FD
m_2_8DB0:
    .byte $00,$00,$3D,$FD
m_2_8DB4:
    .byte $3D,$FD,$3D,$FD
m_2_8DB8:
    .byte $3D,$FD,$00,$00
m_2_8DBC:
    .byte $3D,$FD,$C3,$02
m_2_8DC0:
    .byte $00,$00,$C3,$02
m_2_8DC4:
    .byte $C3,$02,$C3,$02
d_tbl_speed_lv2:
m_2_8DC8:
    .byte $00,$00,$00,$00
m_2_8DCC:
    .byte $40,$03,$00,$00
m_2_8DD0:
    .byte $40,$03,$C0,$FC
m_2_8DD4:
    .byte $00,$00,$C0,$FC
m_2_8DD8:
    .byte $C0,$FC,$C0,$FC
m_2_8DDC:
    .byte $C0,$FC,$00,$00
m_2_8DE0:
    .byte $C0,$FC,$40,$03
m_2_8DE4:
    .byte $00,$00,$40,$03
m_2_8DE8:
    .byte $40,$03,$40,$03
d_tbl_speed_lv3:
m_2_8DEC:
    .byte $00,$00,$00,$00
m_2_8DF0:
    .byte $93,$03,$00,$00
m_2_8DF4:
    .byte $93,$03,$6D,$FC
m_2_8DF8:
    .byte $00,$00,$6D,$FC
m_2_8DFC:
    .byte $6D,$FC,$6D,$FC
m_2_8E00:
    .byte $6D,$FC,$00,$00
m_2_8E04:
    .byte $6D,$FC,$93,$03
m_2_8E08:
    .byte $00,$00,$93,$03
m_2_8E0C:
    .byte $93,$03,$93,$03
d_tbl_jump_velocity:
m_2_8E10:
    .word $0540
d_tbl_player_jump_dir_speed:
m_2_8E12:
    .byte $00,$00,$00,$00
m_2_8E16:
    .byte $49,$02,$00,$00
m_2_8E1A:
    .byte $24,$01,$B7,$FD
m_2_8E1E:
    .byte $00,$00,$B7,$FD
m_2_8E22:
    .byte $DC,$FE,$B7,$FD
m_2_8E26:
    .byte $B7,$FD,$00,$00
m_2_8E2A:
    .byte $DC,$FE,$49,$02
m_2_8E2E:
    .byte $00,$00,$49,$02
m_2_8E32:
    .byte $24,$01,$49,$02
d_tbl_shot_orbit_offset:
m_2_9338:
    .byte $E7,$00
m_2_933A:
    .byte $EF,$11
m_2_933C:
    .byte $00,$19
m_2_933E:
    .byte $11,$11
m_2_9340:
    .byte $19,$00
m_2_9342:
    .byte $11,$EF
m_2_9344:
    .byte $00,$E7
m_2_9346:
    .byte $EF,$EF
d_tbl_shot6_speed:
m_2_9348:
    .byte $00,$FD,$00,$FD
m_2_934C:
    .byte $00,$F9,$00,$00
m_2_9350:
    .byte $00,$F9,$00,$00
m_2_9354:
    .byte $00,$FA,$00,$01
m_2_9358:
    .byte $00,$FA,$00,$FF
m_2_935C:
    .byte $00,$FB,$00,$02
m_2_9360:
    .byte $00,$FB,$00,$FE
m_2_9364:
    .byte $00,$FD,$00,$03
d_objB_part_rec_95F0:
m_2_95F0:
    .byte $04,$E0,$00,$20,$10,$40,$40
d_objB_hitbox_rec_95F7:
m_2_95F7:
    .byte $80,$E0,$00,$20,$10,$00
d_objB_part_rec_9788:
m_2_9788:
    .byte $02,$F0,$00,$10,$10,$40,$60
d_objB_part_rec_978F:
m_2_978F:
    .byte $04,$F0,$00,$10,$10,$40,$60
d_objB_part_rec_9796:
m_2_9796:
    .byte $04,$F0,$00,$10,$10,$40,$50
d_objB_part_rec_979D:
m_2_979D:
    .byte $0C,$F0,$00,$10,$10,$00,$00
d_objB_hitbox_rec_97A4:
m_2_97A4:
    .byte $80,$F0,$00,$10,$10,$00
d_objB_part_rec_990A:
m_2_990A:
    .byte $04,$CE,$00,$20,$20,$48,$00
d_objB_part_rec_9911:
m_2_9911:
    .byte $04,$D6,$08,$08,$10,$40,$00
d_objB_part_rec_9918:
m_2_9918:
    .byte $04,$CE,$00,$20,$20,$48,$20
d_objB_hitbox_rec_991F:
m_2_991F:
    .byte $80,$CD,$00,$20,$20,$00
d_objB_part_rec_9994:
m_2_9994:
    .byte $00,$E0,$FC,$20,$20,$50,$E0
d_formation02_template:
m_2_9B79:
    .byte $01,$01,$01,$03,$00,$00
d_formation03_template:
m_2_9C2D:
    .byte $01,$01,$00,$04,$00,$00
d_formation04_template:
m_2_9D4A:
    .byte $02,$01,$03,$06,$00,$00
d_formation05_template:
m_2_9E01:
    .byte $01,$01,$00,$07,$00,$00
d_formation06_template:
m_2_9FF1:
    .byte $01,$01,$00,$0A,$00,$00
d_formation_tpl_A112:
m_3_A112:
    .byte $01,$01,$00,$0C,$00,$00
d_formation_tpl_A318:
m_3_A318:
    .byte $01,$01,$00,$0D,$20,$00
d_formation_tpl_A451:
m_3_A451:
    .byte $01,$01,$00,$0F,$00,$00
d_formation_tpl_A6B2:
m_3_A6B2:
    .byte $01,$01,$00,$11,$00,$00
d_formation_tpl_A91F:
m_3_A91F:
    .byte $01,$01,$00,$15,$00,$00
d_formation_tpl_AA76:
m_3_AA76:
    .byte $01,$01,$00,$19,$00,$00
d_objA18_param:
m_3_AA9F:
    .byte $00,$00,$00,$00,$01,$40,$00,$00,$00,$56,$00
d_objA19_param:
m_3_AAD7:
    .byte $00,$00,$00,$00,$01,$40,$00,$00,$00,$58,$00
d_objA18_box:
m_3_AAE2:
    .byte $DD,$F5,$28,$15
d_objA2F_param:
m_3_AC60:
    .byte $00,$FF,$00,$00,$00,$00,$00,$00,$00,$51,$08
d_objA2F_box:
m_3_AC6B:
    .byte $00,$00,$00,$00
d_objA2D_param:
m_3_ACC6:
    .byte $80,$00,$FF,$05,$01,$00,$00,$40,$00,$4F,$01
d_objA2D_box:
m_3_ACD1:
    .byte $F1,$F8,$10,$10
d_objA2D_colour:
m_3_ACF0:
    .byte $0C
    .byte $3A   ; 원본이 표 밖에서 읽는 코드 바이트
d_objA3x_box_0:
m_3_AF44:
    .byte $E1,$F0,$20,$20
d_objA3x_box_1:
m_3_AF48:
    .byte $E1,$F7,$20,$13
d_objA3x_box_2:
m_3_AF4C:
    .byte $E1,$F4,$20,$18
d_objA3x_box_3:
m_3_AF50:
    .byte $D1,$F4,$30,$1C
d_objA3x_box_4:
m_3_AF54:
    .byte $D1,$F0,$30,$20
d_objA3x_box_5:
m_3_AF58:
    .byte $D1,$F0,$30,$20
d_tbl_burst_8way:
m_3_B670:
    .word $0000
m_3_B672:
    .word $0500
m_3_B674:
    .word $0000
m_3_B676:
    .word $FB00
m_3_B678:
    .word $0500
m_3_B67A:
    .word $0000
m_3_B67C:
    .word $FB00
m_3_B67E:
    .word $0000
m_3_B680:
    .word $038B
m_3_B682:
    .word $038B
m_3_B684:
    .word $038B
m_3_B686:
    .word $FC75
m_3_B688:
    .word $FC75
m_3_B68A:
    .word $038B
m_3_B68C:
    .word $FC75
m_3_B68E:
    .word $FC75
d_objB06_part_rec:
m_3_BE36:
    .byte $04,$00,$00,$10,$10,$B0,$70
d_objB06_hitbox_rec:
m_3_BE3D:
    .byte $80,$00,$00,$10,$10,$00
d_fill_bank3_end:
m_3_BE43:
    .res 445
d_tbl_spawn_object_b:
m_9_A130:
    .word d_spawn_b_area00
m_9_A132:
    .word d_spawn_b_area01
m_9_A134:
    .word d_spawn_b_area02
m_9_A136:
    .word d_spawn_b_area03
m_9_A138:
    .word d_spawn_b_area04
m_9_A13A:
    .word d_spawn_b_area05
m_9_A13C:
    .word d_spawn_b_area06
m_9_A13E:
    .word d_spawn_b_area07
m_9_A140:
    .word d_spawn_b_area08
m_9_A142:
    .word d_spawn_b_area09
m_9_A144:
    .word d_spawn_b_area10
m_9_A146:
    .word d_spawn_b_area11
m_9_A148:
    .word d_spawn_b_area12
m_9_A14A:
    .word d_spawn_b_area13
m_9_A14C:
    .word d_spawn_b_area14
m_9_A14E:
    .word d_spawn_b_area15
m_9_A150:
    .word d_spawn_b_area16
m_9_A152:
    .word d_spawn_b_area17
m_9_A154:
    .word d_spawn_b_area18
m_9_A156:
    .word d_spawn_b_area19
m_9_A158:
    .word d_spawn_b_area20
m_9_A15A:
    .word d_spawn_b_area21
m_9_A15C:
    .word d_spawn_b_area22
m_9_A15E:
    .word d_spawn_b_area23
m_9_A160:
    .word d_spawn_b_area24
d_tbl_formation_object_a:
m_9_A162:
    .word d_spawn_a_area00
m_9_A164:
    .word d_spawn_a_area01
m_9_A166:
    .word d_spawn_a_area02
m_9_A168:
    .word d_spawn_a_area03
m_9_A16A:
    .word d_spawn_a_area04
m_9_A16C:
    .word d_spawn_a_area05
m_9_A16E:
    .word d_spawn_a_area06
m_9_A170:
    .word d_spawn_a_area07
m_9_A172:
    .word d_spawn_a_area08
m_9_A174:
    .word d_spawn_a_area09
m_9_A176:
    .word d_spawn_a_area10
m_9_A178:
    .word d_spawn_a_area11
m_9_A17A:
    .word d_spawn_a_area12
m_9_A17C:
    .word d_spawn_a_area13
m_9_A17E:
    .word d_spawn_a_area14
m_9_A180:
    .word d_spawn_a_area15
m_9_A182:
    .word d_spawn_a_area16
m_9_A184:
    .word d_spawn_a_area17
d_tbl_autospawn_mask:
m_9_A186:
    .word d_spawn_m_area00
m_9_A188:
    .word d_spawn_m_area01
m_9_A18A:
    .word d_spawn_m_area02
m_9_A18C:
    .word d_spawn_m_area03
m_9_A18E:
    .word d_spawn_m_area04
m_9_A190:
    .word d_spawn_m_area05
m_9_A192:
    .word d_spawn_m_area06
m_9_A194:
    .word d_spawn_m_area07
m_9_A196:
    .word d_spawn_m_area08
m_9_A198:
    .word d_spawn_m_area09
m_9_A19A:
    .word d_spawn_m_area10
m_9_A19C:
    .word d_spawn_m_area11
m_9_A19E:
    .word d_spawn_m_area12
m_9_A1A0:
    .word d_spawn_m_area13
m_9_A1A2:
    .word d_spawn_m_area14
m_9_A1A4:
    .word d_spawn_m_area15
m_9_A1A6:
    .word d_spawn_m_area16
m_9_A1A8:
    .word d_spawn_m_area17
d_spawn_b_area00:
m_9_A1AA:
    .byte $0A,$30,$C8
m_9_A1AD:
    .byte $14,$3C,$21
m_9_A1B0:
    .byte $26,$34,$96
m_9_A1B3:
    .byte $01,$00,$D8
m_9_A1B6:
    .byte $3C,$30,$28
m_9_A1B9:
    .byte $44,$30,$C8
m_9_A1BC:
    .byte $4C,$34,$29
m_9_A1BF:
    .byte $4E,$30,$68
m_9_A1C2:
    .byte $56,$34,$82
m_9_A1C5:
    .byte $5C,$30,$D8
m_9_A1C8:
    .byte $68,$34,$2E
m_9_A1CB:
    .byte $80,$3C,$B2
m_9_A1CE:
    .byte $A0,$08,$17
m_9_A1D1:
    .byte $FF,$FF
d_spawn_b_area01:
m_9_A1D3:
    .byte $14,$04,$0E
m_9_A1D6:
    .byte $26,$34,$91
m_9_A1D9:
    .byte $36,$34,$29
m_9_A1DC:
    .byte $40,$30,$C8
m_9_A1DF:
    .byte $50,$3C,$40
m_9_A1E2:
    .byte $52,$34,$A4
m_9_A1E5:
    .byte $5E,$28,$20
m_9_A1E8:
    .byte $63,$34,$6B
m_9_A1EB:
    .byte $64,$10,$03
m_9_A1EE:
    .byte $6C,$30,$28
m_9_A1F1:
    .byte $6E,$30,$68
m_9_A1F4:
    .byte $76,$34,$85
m_9_A1F7:
    .byte $80,$34,$C9
m_9_A1FA:
    .byte $84,$0C,$1D
m_9_A1FD:
    .byte $94,$30,$C8
m_9_A200:
    .byte $AE,$34,$29
m_9_A203:
    .byte $B2,$30,$48
m_9_A206:
    .byte $B6,$28,$C6
m_9_A209:
    .byte $FF,$FF
d_spawn_b_area02:
m_9_A20B:
    .byte $02,$30,$58
m_9_A20E:
    .byte $04,$34,$56
m_9_A211:
    .byte $15,$40,$20
m_9_A214:
    .byte $28,$3C,$83
m_9_A217:
    .byte $3A,$34,$24
m_9_A21A:
    .byte $3A,$30,$D8
m_9_A21D:
    .byte $42,$34,$CA
m_9_A220:
    .byte $44,$30,$28
m_9_A223:
    .byte $46,$30,$58
m_9_A226:
    .byte $4E,$34,$85
m_9_A229:
    .byte $6A,$34,$8D
m_9_A22C:
    .byte $6A,$30,$D8
m_9_A22F:
    .byte $90,$30,$28
m_9_A232:
    .byte $92,$30,$88
m_9_A235:
    .byte $9A,$30,$D8
m_9_A238:
    .byte $A2,$30,$28
m_9_A23B:
    .byte $B6,$30,$58
m_9_A23E:
    .byte $B8,$30,$88
m_9_A241:
    .byte $FF,$FF
d_spawn_b_area18:
m_9_A243:
    .byte $26,$14,$06
m_9_A246:
    .byte $FF,$FF
d_spawn_b_area19:
m_9_A248:
    .byte $26,$14,$07
m_9_A24B:
    .byte $FF,$FF
d_spawn_b_area20:
m_9_A24D:
    .byte $26,$14,$08
m_9_A250:
    .byte $26,$14,$0B
m_9_A253:
    .byte $FF,$FF
d_spawn_b_area21:
m_9_A255:
    .byte $26,$14,$09
m_9_A258:
    .byte $FF,$FF
d_spawn_b_area22:
m_9_A25A:
    .byte $26,$14,$0A
m_9_A25D:
    .byte $26,$14,$0C
m_9_A260:
    .byte $FF,$FF
d_spawn_b_area23:
m_9_A262:
    .byte $26,$14,$0D
m_9_A265:
    .byte $FF,$FF
d_spawn_b_area24:
m_9_A267:
    .byte $FF,$FF
d_tbl_gate_dest:
m_9_A269:
    .byte $14,$1F,$00,$90,$80,$00
m_9_A26F:
    .byte $13,$1F,$00,$90,$80,$00
m_9_A275:
    .byte $17,$1F,$00,$90,$80,$00
m_9_A27B:
    .byte $12,$1F,$00,$90,$80,$00
m_9_A281:
    .byte $15,$1F,$00,$90,$80,$00
m_9_A287:
    .byte $16,$1F,$00,$90,$80,$00
m_9_A28D:
    .byte $04,$1F,$00,$90,$80,$00
m_9_A293:
    .byte $07,$1F,$00,$90,$80,$00
m_9_A299:
    .byte $0A,$1F,$00,$90,$80,$00
m_9_A29F:
    .byte $0D,$1F,$00,$90,$80,$00
m_9_A2A5:
    .byte $10,$1F,$00,$90,$80,$00
m_9_A2AB:
    .byte $01,$1F,$00,$90,$80,$00
m_9_A2B1:
    .byte $04,$1F,$00,$90,$80,$00
m_9_A2B7:
    .byte $0A,$1F,$00,$90,$80,$00
m_9_A2BD:
    .byte $18,$1F,$00,$90,$80,$00
m_9_A2C3:
    .byte $18,$1F,$00,$90,$80,$00
m_9_A2C9:
    .byte $18,$1F,$00,$90,$80,$00
m_9_A2CF:
    .byte $18,$1F,$00,$90,$80,$00
d_spawn_b_area03:
m_9_A2D5:
    .byte $0A,$30,$B8
m_9_A2D8:
    .byte $14,$34,$21
m_9_A2DB:
    .byte $1C,$30,$D8
m_9_A2DE:
    .byte $2A,$30,$D8
m_9_A2E1:
    .byte $5A,$34,$21
m_9_A2E4:
    .byte $5E,$34,$2B
m_9_A2E7:
    .byte $74,$10,$01
m_9_A2EA:
    .byte $77,$30,$D8
m_9_A2ED:
    .byte $84,$30,$B8
m_9_A2F0:
    .byte $87,$34,$34
m_9_A2F3:
    .byte $8E,$30,$D8
m_9_A2F6:
    .byte $9A,$30,$28
m_9_A2F9:
    .byte $9C,$34,$22
m_9_A2FC:
    .byte $A8,$30,$28
m_9_A2FF:
    .byte $B2,$30,$A8
m_9_A302:
    .byte $B8,$34,$D4
m_9_A305:
    .byte $BE,$30,$58
m_9_A308:
    .byte $FF,$FF
d_spawn_b_area04:
m_9_A30A:
    .byte $14,$04,$0F
m_9_A30D:
    .byte $36,$34,$23
m_9_A310:
    .byte $44,$30,$48
m_9_A313:
    .byte $58,$30,$98
m_9_A316:
    .byte $5B,$34,$D1
m_9_A319:
    .byte $68,$30,$28
m_9_A31C:
    .byte $6C,$30,$B8
m_9_A31F:
    .byte $75,$34,$D6
m_9_A322:
    .byte $9A,$28,$A7
m_9_A325:
    .byte $9C,$30,$38
m_9_A328:
    .byte $A2,$30,$98
m_9_A32B:
    .byte $AA,$30,$D8
m_9_A32E:
    .byte $AC,$30,$38
m_9_A331:
    .byte $AF,$30,$58
m_9_A334:
    .byte $B7,$30,$A8
m_9_A337:
    .byte $BC,$34,$3E
m_9_A33A:
    .byte $FF,$FF
d_spawn_b_area05:
m_9_A33C:
    .byte $2A,$28,$81
m_9_A33F:
    .byte $3C,$3C,$D1
m_9_A342:
    .byte $40,$34,$51
m_9_A345:
    .byte $47,$30,$28
m_9_A348:
    .byte $4E,$30,$D8
m_9_A34B:
    .byte $50,$34,$D6
m_9_A34E:
    .byte $54,$3C,$20
m_9_A351:
    .byte $60,$0C,$1B
m_9_A354:
    .byte $75,$40,$21
m_9_A357:
    .byte $93,$34,$D5
m_9_A35A:
    .byte $AC,$08,$15
m_9_A35D:
    .byte $B0,$34,$89
m_9_A360:
    .byte $FF,$FF
d_spawn_b_area06:
m_9_A362:
    .byte $22,$34,$66
m_9_A365:
    .byte $22,$30,$78
m_9_A368:
    .byte $29,$30,$98
m_9_A36B:
    .byte $2E,$30,$58
m_9_A36E:
    .byte $2E,$30,$88
m_9_A371:
    .byte $35,$30,$B8
m_9_A374:
    .byte $3A,$34,$D1
m_9_A377:
    .byte $3E,$30,$48
m_9_A37A:
    .byte $4E,$30,$28
m_9_A37D:
    .byte $52,$34,$8D
m_9_A380:
    .byte $54,$10,$00
m_9_A383:
    .byte $78,$30,$D8
m_9_A386:
    .byte $7A,$34,$D4
m_9_A389:
    .byte $7C,$34,$46
m_9_A38C:
    .byte $86,$30,$28
m_9_A38F:
    .byte $88,$34,$3D
m_9_A392:
    .byte $9E,$34,$66
m_9_A395:
    .byte $A0,$30,$D8
m_9_A398:
    .byte $A2,$30,$D8
m_9_A39B:
    .byte $AA,$30,$28
m_9_A39E:
    .byte $AC,$30,$68
m_9_A3A1:
    .byte $AE,$34,$65
m_9_A3A4:
    .byte $FF,$FF
d_spawn_b_area07:
m_9_A3A6:
    .byte $14,$04,$10
m_9_A3A9:
    .byte $2E,$30,$48
m_9_A3AC:
    .byte $4A,$34,$86
m_9_A3AF:
    .byte $4A,$30,$D8
m_9_A3B2:
    .byte $5E,$34,$2A
m_9_A3B5:
    .byte $6C,$30,$D8
m_9_A3B8:
    .byte $6F,$34,$DB
m_9_A3BB:
    .byte $72,$34,$8D
m_9_A3BE:
    .byte $7D,$34,$2E
m_9_A3C1:
    .byte $7D,$34,$DD
m_9_A3C4:
    .byte $7F,$18,$71
m_9_A3C7:
    .byte $92,$28,$88
m_9_A3CA:
    .byte $95,$34,$3D
m_9_A3CD:
    .byte $9C,$08,$14
m_9_A3D0:
    .byte $AA,$30,$48
m_9_A3D3:
    .byte $B4,$28,$C2
m_9_A3D6:
    .byte $B8,$30,$28
m_9_A3D9:
    .byte $BE,$30,$B8
m_9_A3DC:
    .byte $FF,$FF
d_spawn_b_area08:
m_9_A3DE:
    .byte $29,$30,$88
m_9_A3E1:
    .byte $34,$30,$48
m_9_A3E4:
    .byte $38,$30,$48
m_9_A3E7:
    .byte $3A,$30,$58
m_9_A3EA:
    .byte $44,$30,$D8
m_9_A3ED:
    .byte $48,$34,$D9
m_9_A3F0:
    .byte $5A,$30,$58
m_9_A3F3:
    .byte $5A,$34,$8D
m_9_A3F6:
    .byte $70,$3C,$20
m_9_A3F9:
    .byte $74,$0C,$1A
m_9_A3FC:
    .byte $7A,$30,$C8
m_9_A3FF:
    .byte $7D,$40,$22
m_9_A402:
    .byte $84,$30,$88
m_9_A405:
    .byte $8C,$34,$21
m_9_A408:
    .byte $9F,$30,$88
m_9_A40B:
    .byte $A4,$30,$28
m_9_A40E:
    .byte $A6,$30,$28
m_9_A411:
    .byte $AA,$34,$D9
m_9_A414:
    .byte $BC,$34,$24
m_9_A417:
    .byte $C2,$30,$B8
m_9_A41A:
    .byte $FF,$FF
d_spawn_b_area09:
m_9_A41C:
    .byte $1A,$34,$65
m_9_A41F:
    .byte $21,$30,$B8
m_9_A422:
    .byte $26,$30,$68
m_9_A425:
    .byte $2C,$34,$D9
m_9_A428:
    .byte $49,$30,$A8
m_9_A42B:
    .byte $4C,$30,$68
m_9_A42E:
    .byte $4E,$30,$68
m_9_A431:
    .byte $50,$34,$2E
m_9_A434:
    .byte $52,$30,$D8
m_9_A437:
    .byte $56,$30,$58
m_9_A43A:
    .byte $66,$34,$D9
m_9_A43D:
    .byte $76,$34,$31
m_9_A440:
    .byte $76,$28,$A9
m_9_A443:
    .byte $92,$34,$BD
m_9_A446:
    .byte $94,$08,$18
m_9_A449:
    .byte $9E,$28,$63
m_9_A44C:
    .byte $A8,$30,$28
m_9_A44F:
    .byte $AA,$34,$D2
m_9_A452:
    .byte $B0,$30,$A8
m_9_A455:
    .byte $BA,$30,$38
m_9_A458:
    .byte $FF,$FF
d_spawn_b_area10:
m_9_A45A:
    .byte $14,$04,$11
m_9_A45D:
    .byte $26,$30,$68
m_9_A460:
    .byte $2E,$34,$21
m_9_A463:
    .byte $30,$30,$B8
m_9_A466:
    .byte $36,$34,$B4
m_9_A469:
    .byte $40,$34,$81
m_9_A46C:
    .byte $4D,$40,$43
m_9_A46F:
    .byte $5C,$34,$81
m_9_A472:
    .byte $62,$30,$A8
m_9_A475:
    .byte $82,$30,$38
m_9_A478:
    .byte $86,$34,$71
m_9_A47B:
    .byte $92,$34,$4D
m_9_A47E:
    .byte $94,$30,$88
m_9_A481:
    .byte $99,$34,$25
m_9_A484:
    .byte $AA,$34,$D9
m_9_A487:
    .byte $BA,$30,$68
m_9_A48A:
    .byte $FF,$FF
d_spawn_b_area11:
m_9_A48C:
    .byte $00,$34,$65
m_9_A48F:
    .byte $00,$30,$78
m_9_A492:
    .byte $10,$30,$28
m_9_A495:
    .byte $1D,$34,$5D
m_9_A498:
    .byte $24,$10,$04
m_9_A49B:
    .byte $30,$34,$29
m_9_A49E:
    .byte $30,$30,$48
m_9_A4A1:
    .byte $44,$30,$58
m_9_A4A4:
    .byte $54,$30,$98
m_9_A4A7:
    .byte $54,$34,$D1
m_9_A4AA:
    .byte $56,$34,$D4
m_9_A4AD:
    .byte $5C,$34,$26
m_9_A4B0:
    .byte $5D,$30,$D8
m_9_A4B3:
    .byte $74,$34,$21
m_9_A4B6:
    .byte $76,$34,$AA
m_9_A4B9:
    .byte $82,$30,$58
m_9_A4BC:
    .byte $89,$30,$68
m_9_A4BF:
    .byte $8C,$30,$28
m_9_A4C2:
    .byte $98,$30,$D8
m_9_A4C5:
    .byte $A2,$34,$25
m_9_A4C8:
    .byte $AC,$34,$D1
m_9_A4CB:
    .byte $AE,$34,$DB
m_9_A4CE:
    .byte $B6,$3C,$D0
m_9_A4D1:
    .byte $B8,$0C,$1E
m_9_A4D4:
    .byte $BD,$30,$D8
m_9_A4D7:
    .byte $FF,$FF
d_spawn_b_area12:
m_9_A4D9:
    .byte $11,$34,$C9
m_9_A4DC:
    .byte $34,$30,$28
m_9_A4DF:
    .byte $36,$34,$2D
m_9_A4E2:
    .byte $40,$08,$19
m_9_A4E5:
    .byte $4E,$18,$81
m_9_A4E8:
    .byte $56,$18,$41
m_9_A4EB:
    .byte $66,$18,$82
m_9_A4EE:
    .byte $6E,$18,$21
m_9_A4F1:
    .byte $6E,$18,$82
m_9_A4F4:
    .byte $82,$30,$88
m_9_A4F7:
    .byte $82,$34,$AD
m_9_A4FA:
    .byte $82,$18,$C1
m_9_A4FD:
    .byte $8A,$28,$A4
m_9_A500:
    .byte $8E,$34,$DD
m_9_A503:
    .byte $8E,$18,$81
m_9_A506:
    .byte $92,$30,$28
m_9_A509:
    .byte $96,$34,$D1
m_9_A50C:
    .byte $9E,$30,$48
m_9_A50F:
    .byte $9E,$30,$B8
m_9_A512:
    .byte $A8,$30,$38
m_9_A515:
    .byte $A8,$30,$B8
m_9_A518:
    .byte $B2,$34,$DD
m_9_A51B:
    .byte $FF,$FF
d_spawn_b_area13:
m_9_A51D:
    .byte $14,$04,$12
m_9_A520:
    .byte $28,$3C,$D1
m_9_A523:
    .byte $38,$34,$22
m_9_A526:
    .byte $46,$18,$21
m_9_A529:
    .byte $46,$18,$41
m_9_A52C:
    .byte $46,$18,$61
m_9_A52F:
    .byte $46,$18,$81
m_9_A532:
    .byte $46,$18,$A1
m_9_A535:
    .byte $46,$18,$C1
m_9_A538:
    .byte $52,$30,$28
m_9_A53B:
    .byte $57,$30,$D8
m_9_A53E:
    .byte $60,$34,$9A
m_9_A541:
    .byte $6E,$30,$28
m_9_A544:
    .byte $7A,$30,$D8
m_9_A547:
    .byte $82,$34,$B9
m_9_A54A:
    .byte $82,$18,$21
m_9_A54D:
    .byte $94,$30,$A8
m_9_A550:
    .byte $A1,$34,$AD
m_9_A553:
    .byte $A2,$18,$22
m_9_A556:
    .byte $A6,$18,$A3
m_9_A559:
    .byte $A8,$10,$05
m_9_A55C:
    .byte $AE,$28,$2A
m_9_A55F:
    .byte $B6,$30,$98
m_9_A562:
    .byte $FF,$FF
d_spawn_b_area14:
m_9_A564:
    .byte $4C,$30,$28
m_9_A567:
    .byte $58,$30,$B8
m_9_A56A:
    .byte $5A,$34,$B5
m_9_A56D:
    .byte $62,$30,$D8
m_9_A570:
    .byte $76,$30,$D8
m_9_A573:
    .byte $78,$30,$D8
m_9_A576:
    .byte $80,$3C,$20
m_9_A579:
    .byte $8A,$18,$83
m_9_A57C:
    .byte $8E,$18,$C3
m_9_A57F:
    .byte $90,$0C,$1F
m_9_A582:
    .byte $94,$30,$A8
m_9_A585:
    .byte $97,$40,$44
m_9_A588:
    .byte $9A,$18,$21
m_9_A58B:
    .byte $A2,$34,$2D
m_9_A58E:
    .byte $A6,$18,$41
m_9_A591:
    .byte $AC,$34,$2E
m_9_A594:
    .byte $AC,$30,$88
m_9_A597:
    .byte $FF,$FF
d_spawn_b_area15:
m_9_A599:
    .byte $08,$30,$48
m_9_A59C:
    .byte $08,$30,$68
m_9_A59F:
    .byte $10,$30,$D8
m_9_A5A2:
    .byte $12,$30,$D8
m_9_A5A5:
    .byte $2A,$30,$38
m_9_A5A8:
    .byte $2E,$30,$D8
m_9_A5AB:
    .byte $42,$20,$20
m_9_A5AE:
    .byte $42,$20,$C0
m_9_A5B1:
    .byte $4E,$20,$20
m_9_A5B4:
    .byte $4E,$20,$C0
m_9_A5B7:
    .byte $52,$20,$40
m_9_A5BA:
    .byte $52,$20,$A0
m_9_A5BD:
    .byte $60,$20,$A0
m_9_A5C0:
    .byte $60,$20,$C0
m_9_A5C3:
    .byte $64,$20,$80
m_9_A5C6:
    .byte $6C,$10,$02
m_9_A5C9:
    .byte $70,$34,$2D
m_9_A5CC:
    .byte $76,$18,$41
m_9_A5CF:
    .byte $88,$30,$B8
m_9_A5D2:
    .byte $94,$30,$48
m_9_A5D5:
    .byte $A0,$30,$B8
m_9_A5D8:
    .byte $A6,$18,$C1
m_9_A5DB:
    .byte $AC,$34,$D9
m_9_A5DE:
    .byte $B6,$30,$88
m_9_A5E1:
    .byte $B8,$34,$31
m_9_A5E4:
    .byte $FF,$FF
d_spawn_b_area16:
m_9_A5E6:
    .byte $14,$04,$13
m_9_A5E9:
    .byte $28,$30,$58
m_9_A5EC:
    .byte $2A,$34,$55
m_9_A5EF:
    .byte $32,$30,$A8
m_9_A5F2:
    .byte $3A,$34,$31
m_9_A5F5:
    .byte $3E,$30,$C8
m_9_A5F8:
    .byte $44,$30,$68
m_9_A5FB:
    .byte $4A,$34,$91
m_9_A5FE:
    .byte $52,$20,$C0
m_9_A601:
    .byte $56,$20,$20
m_9_A604:
    .byte $5E,$20,$60
m_9_A607:
    .byte $6C,$20,$60
m_9_A60A:
    .byte $6C,$20,$C0
m_9_A60D:
    .byte $70,$20,$20
m_9_A610:
    .byte $70,$20,$80
m_9_A613:
    .byte $74,$20,$C0
m_9_A616:
    .byte $78,$20,$40
m_9_A619:
    .byte $7C,$20,$80
m_9_A61C:
    .byte $9E,$18,$41
m_9_A61F:
    .byte $A0,$08,$16
m_9_A622:
    .byte $AA,$34,$B5
m_9_A625:
    .byte $B8,$28,$A5
m_9_A628:
    .byte $FF,$FF
d_spawn_b_area17:
m_9_A62A:
    .byte $04,$20,$40
m_9_A62D:
    .byte $0A,$20,$C0
m_9_A630:
    .byte $0E,$20,$20
m_9_A633:
    .byte $0E,$20,$60
m_9_A636:
    .byte $22,$28,$AB
m_9_A639:
    .byte $2A,$18,$C1
m_9_A63C:
    .byte $32,$34,$3B
m_9_A63F:
    .byte $36,$30,$C8
m_9_A642:
    .byte $3C,$30,$58
m_9_A645:
    .byte $42,$34,$A9
m_9_A648:
    .byte $56,$20,$60
m_9_A64B:
    .byte $5A,$20,$C0
m_9_A64E:
    .byte $5E,$20,$20
m_9_A651:
    .byte $62,$20,$A0
m_9_A654:
    .byte $66,$20,$80
m_9_A657:
    .byte $6E,$20,$C0
m_9_A65A:
    .byte $76,$20,$20
m_9_A65D:
    .byte $8A,$20,$20
m_9_A660:
    .byte $8A,$20,$C0
m_9_A663:
    .byte $9A,$20,$60
m_9_A666:
    .byte $9A,$20,$80
m_9_A669:
    .byte $A2,$20,$40
m_9_A66C:
    .byte $A2,$20,$A0
m_9_A66F:
    .byte $B2,$20,$60
m_9_A672:
    .byte $B2,$20,$C0
m_9_A675:
    .byte $BA,$20,$A0
m_9_A678:
    .byte $FF,$FF
d_spawn_a_area00:
m_9_A67A:
    .byte $00,$10,$20
m_9_A67D:
    .byte $01,$10,$C0
m_9_A680:
    .byte $03,$0E,$A0
m_9_A683:
    .byte $07,$0E,$60
m_9_A686:
    .byte $09,$10,$80
m_9_A689:
    .byte $09,$0E,$C0
m_9_A68C:
    .byte $0B,$10,$40
m_9_A68F:
    .byte $0F,$0E,$A0
m_9_A692:
    .byte $47,$04,$40
m_9_A695:
    .byte $4B,$04,$C0
m_9_A698:
    .byte $57,$18,$60
m_9_A69B:
    .byte $5D,$10,$C0
m_9_A69E:
    .byte $63,$18,$60
m_9_A6A1:
    .byte $63,$10,$80
m_9_A6A4:
    .byte $67,$0E,$60
m_9_A6A7:
    .byte $67,$10,$C0
m_9_A6AA:
    .byte $6F,$0E,$E0
m_9_A6AD:
    .byte $73,$0E,$20
m_9_A6B0:
    .byte $77,$18,$10
m_9_A6B3:
    .byte $83,$18,$10
m_9_A6B6:
    .byte $83,$18,$80
m_9_A6B9:
    .byte $87,$0A,$B0
m_9_A6BC:
    .byte $8F,$18,$10
m_9_A6BF:
    .byte $8F,$18,$80
m_9_A6C2:
    .byte $8F,$0A,$B0
m_9_A6C5:
    .byte $94,$0A,$D0
m_9_A6C8:
    .byte $97,$18,$80
m_9_A6CB:
    .byte $97,$18,$10
m_9_A6CE:
    .byte $9B,$0A,$D0
m_9_A6D1:
    .byte $A3,$0E,$80
m_9_A6D4:
    .byte $A7,$0E,$20
m_9_A6D7:
    .byte $AB,$0E,$60
m_9_A6DA:
    .byte $AF,$0E,$90
m_9_A6DD:
    .byte $B0,$0E,$30
m_9_A6E0:
    .byte $B2,$10,$40
m_9_A6E3:
    .byte $B2,$0E,$C0
m_9_A6E6:
    .byte $B4,$0E,$40
m_9_A6E9:
    .byte $B5,$0E,$70
m_9_A6EC:
    .byte $B9,$0E,$80
m_9_A6EF:
    .byte $BB,$0E,$30
m_9_A6F2:
    .byte $BB,$0E,$C0
m_9_A6F5:
    .byte $BE,$0E,$90
m_9_A6F8:
    .byte $BF,$0E,$50
m_9_A6FB:
    .byte $00,$00
d_spawn_a_area01:
m_9_A6FD:
    .byte $04,$18,$40
m_9_A700:
    .byte $07,$18,$A0
m_9_A703:
    .byte $47,$0A,$80
m_9_A706:
    .byte $4F,$0A,$60
m_9_A709:
    .byte $51,$0A,$A0
m_9_A70C:
    .byte $67,$0A,$70
m_9_A70F:
    .byte $6F,$0A,$80
m_9_A712:
    .byte $77,$0A,$70
m_9_A715:
    .byte $8B,$04,$80
m_9_A718:
    .byte $93,$04,$40
m_9_A71B:
    .byte $00,$00
d_spawn_a_area02:
m_9_A71D:
    .byte $0B,$18,$60
m_9_A720:
    .byte $13,$18,$60
m_9_A723:
    .byte $17,$18,$F0
m_9_A726:
    .byte $27,$04,$40
m_9_A729:
    .byte $2B,$04,$20
m_9_A72C:
    .byte $33,$04,$40
m_9_A72F:
    .byte $3F,$04,$A0
m_9_A732:
    .byte $43,$04,$40
m_9_A735:
    .byte $53,$10,$60
m_9_A738:
    .byte $5B,$10,$A0
m_9_A73B:
    .byte $6B,$04,$50
m_9_A73E:
    .byte $6F,$04,$A0
m_9_A741:
    .byte $79,$04,$40
m_9_A744:
    .byte $7B,$04,$C0
m_9_A747:
    .byte $7B,$10,$60
m_9_A74A:
    .byte $7F,$10,$A0
m_9_A74D:
    .byte $85,$10,$30
m_9_A750:
    .byte $86,$10,$C0
m_9_A753:
    .byte $87,$04,$60
m_9_A756:
    .byte $8B,$04,$C0
m_9_A759:
    .byte $8F,$10,$A0
m_9_A75C:
    .byte $A3,$18,$10
m_9_A75F:
    .byte $AF,$06,$00
m_9_A762:
    .byte $AF,$18,$70
m_9_A765:
    .byte $AF,$18,$F0
m_9_A768:
    .byte $BB,$18,$70
m_9_A76B:
    .byte $BB,$18,$F0
m_9_A76E:
    .byte $00,$00
d_spawn_a_area03:
m_9_A770:
    .byte $06,$02,$00
m_9_A773:
    .byte $1E,$14,$60
m_9_A776:
    .byte $55,$16,$80
m_9_A779:
    .byte $59,$16,$50
m_9_A77C:
    .byte $5B,$16,$40
m_9_A77F:
    .byte $5D,$16,$60
m_9_A782:
    .byte $5D,$16,$90
m_9_A785:
    .byte $5D,$16,$B0
m_9_A788:
    .byte $63,$16,$50
m_9_A78B:
    .byte $63,$16,$70
m_9_A78E:
    .byte $63,$16,$C0
m_9_A791:
    .byte $65,$16,$B0
m_9_A794:
    .byte $66,$16,$D0
m_9_A797:
    .byte $69,$16,$50
m_9_A79A:
    .byte $69,$16,$80
m_9_A79D:
    .byte $6B,$16,$B0
m_9_A7A0:
    .byte $AF,$02,$00
m_9_A7A3:
    .byte $CF,$02,$00
m_9_A7A6:
    .byte $00,$00
d_spawn_a_area04:
m_9_A7A8:
    .byte $2B,$0E,$60
m_9_A7AB:
    .byte $2D,$0E,$B0
m_9_A7AE:
    .byte $34,$0E,$30
m_9_A7B1:
    .byte $3A,$0E,$90
m_9_A7B4:
    .byte $3F,$0E,$50
m_9_A7B7:
    .byte $41,$0E,$A0
m_9_A7BA:
    .byte $43,$0E,$30
m_9_A7BD:
    .byte $45,$0E,$90
m_9_A7C0:
    .byte $47,$0E,$C0
m_9_A7C3:
    .byte $4D,$0E,$80
m_9_A7C6:
    .byte $4D,$0E,$D0
m_9_A7C9:
    .byte $4F,$0E,$50
m_9_A7CC:
    .byte $53,$0E,$90
m_9_A7CF:
    .byte $5B,$0E,$D0
m_9_A7D2:
    .byte $63,$0E,$A0
m_9_A7D5:
    .byte $7F,$10,$D0
m_9_A7D8:
    .byte $87,$10,$A0
m_9_A7DB:
    .byte $89,$10,$50
m_9_A7DE:
    .byte $89,$10,$30
m_9_A7E1:
    .byte $8D,$10,$30
m_9_A7E4:
    .byte $8F,$10,$70
m_9_A7E7:
    .byte $90,$10,$C0
m_9_A7EA:
    .byte $91,$10,$A0
m_9_A7ED:
    .byte $92,$10,$D0
m_9_A7F0:
    .byte $A5,$0E,$D0
m_9_A7F3:
    .byte $A6,$0E,$70
m_9_A7F6:
    .byte $AD,$0E,$30
m_9_A7F9:
    .byte $AD,$0E,$A0
m_9_A7FC:
    .byte $B5,$0E,$D0
m_9_A7FF:
    .byte $B7,$0E,$50
m_9_A802:
    .byte $00,$00
d_spawn_a_area05:
m_9_A804:
    .byte $0F,$06,$00
m_9_A807:
    .byte $25,$06,$00
m_9_A80A:
    .byte $4B,$14,$80
m_9_A80D:
    .byte $59,$14,$90
m_9_A810:
    .byte $5D,$14,$30
m_9_A813:
    .byte $63,$18,$F0
m_9_A816:
    .byte $69,$10,$B0
m_9_A819:
    .byte $6B,$10,$60
m_9_A81C:
    .byte $6C,$10,$30
m_9_A81F:
    .byte $6D,$10,$80
m_9_A822:
    .byte $71,$10,$C0
m_9_A825:
    .byte $7D,$10,$B0
m_9_A828:
    .byte $7F,$10,$60
m_9_A82B:
    .byte $80,$10,$30
m_9_A82E:
    .byte $81,$10,$80
m_9_A831:
    .byte $83,$10,$C0
m_9_A834:
    .byte $85,$10,$70
m_9_A837:
    .byte $89,$10,$B0
m_9_A83A:
    .byte $8D,$10,$70
m_9_A83D:
    .byte $91,$10,$90
m_9_A840:
    .byte $93,$10,$C0
m_9_A843:
    .byte $9B,$0C,$80
m_9_A846:
    .byte $A7,$0C,$80
m_9_A849:
    .byte $C0,$10,$90
m_9_A84C:
    .byte $C1,$10,$20
m_9_A84F:
    .byte $C3,$10,$C0
m_9_A852:
    .byte $00,$00
d_spawn_a_area06:
m_9_A854:
    .byte $08,$14,$30
m_9_A857:
    .byte $1B,$14,$50
m_9_A85A:
    .byte $23,$12,$30
m_9_A85D:
    .byte $37,$12,$70
m_9_A860:
    .byte $44,$14,$40
m_9_A863:
    .byte $5F,$12,$90
m_9_A866:
    .byte $72,$14,$60
m_9_A869:
    .byte $6F,$12,$B0
m_9_A86C:
    .byte $77,$12,$70
m_9_A86F:
    .byte $83,$12,$30
m_9_A872:
    .byte $90,$14,$50
m_9_A875:
    .byte $9F,$12,$30
m_9_A878:
    .byte $A8,$12,$B0
m_9_A87B:
    .byte $B7,$12,$50
m_9_A87E:
    .byte $00,$00
d_spawn_a_area07:
m_9_A880:
    .byte $34,$14,$70
m_9_A883:
    .byte $5F,$02,$00
m_9_A886:
    .byte $6F,$02,$00
m_9_A889:
    .byte $AC,$18,$F0
m_9_A88C:
    .byte $AF,$02,$00
m_9_A88F:
    .byte $B0,$18,$10
m_9_A892:
    .byte $BC,$18,$F0
m_9_A895:
    .byte $BF,$02,$00
m_9_A898:
    .byte $00,$00
d_spawn_a_area08:
m_9_A89A:
    .byte $0B,$02,$00
m_9_A89D:
    .byte $18,$18,$10
m_9_A8A0:
    .byte $1F,$02,$00
m_9_A8A3:
    .byte $20,$18,$F0
m_9_A8A6:
    .byte $3B,$02,$00
m_9_A8A9:
    .byte $4B,$08,$00
m_9_A8AC:
    .byte $50,$18,$F0
m_9_A8AF:
    .byte $53,$02,$00
m_9_A8B2:
    .byte $54,$18,$10
m_9_A8B5:
    .byte $58,$18,$F0
m_9_A8B8:
    .byte $63,$08,$00
m_9_A8BB:
    .byte $67,$02,$00
m_9_A8BE:
    .byte $93,$02,$00
m_9_A8C1:
    .byte $9B,$02,$00
m_9_A8C4:
    .byte $BB,$02,$00
m_9_A8C7:
    .byte $00,$00
d_spawn_a_area09:
m_9_A8C9:
    .byte $0B,$10,$C0
m_9_A8CC:
    .byte $0F,$10,$30
m_9_A8CF:
    .byte $19,$10,$B0
m_9_A8D2:
    .byte $1F,$18,$10
m_9_A8D5:
    .byte $27,$18,$50
m_9_A8D8:
    .byte $28,$18,$10
m_9_A8DB:
    .byte $2B,$18,$10
m_9_A8DE:
    .byte $2D,$18,$50
m_9_A8E1:
    .byte $30,$18,$10
m_9_A8E4:
    .byte $37,$1A,$80
m_9_A8E7:
    .byte $38,$10,$C0
m_9_A8EA:
    .byte $3A,$1A,$60
m_9_A8ED:
    .byte $3D,$10,$30
m_9_A8F0:
    .byte $43,$0C,$20
m_9_A8F3:
    .byte $73,$08,$00
m_9_A8F6:
    .byte $77,$1A,$A0
m_9_A8F9:
    .byte $7A,$08,$00
m_9_A8FC:
    .byte $7F,$10,$D0
m_9_A8FF:
    .byte $82,$10,$20
m_9_A902:
    .byte $83,$08,$00
m_9_A905:
    .byte $86,$10,$D0
m_9_A908:
    .byte $87,$1A,$70
m_9_A90B:
    .byte $8A,$1A,$40
m_9_A90E:
    .byte $8C,$08,$00
m_9_A911:
    .byte $93,$08,$00
m_9_A914:
    .byte $00,$00
d_spawn_a_area10:
m_9_A916:
    .byte $01,$18,$10
m_9_A919:
    .byte $01,$10,$30
m_9_A91C:
    .byte $01,$10,$C0
m_9_A91F:
    .byte $05,$18,$50
m_9_A922:
    .byte $05,$10,$90
m_9_A925:
    .byte $91,$14,$60
m_9_A928:
    .byte $A3,$10,$D0
m_9_A92B:
    .byte $A5,$10,$30
m_9_A92E:
    .byte $A9,$10,$60
m_9_A931:
    .byte $AF,$10,$D0
m_9_A934:
    .byte $AF,$1A,$80
m_9_A937:
    .byte $B1,$18,$10
m_9_A93A:
    .byte $B1,$1A,$A0
m_9_A93D:
    .byte $B3,$18,$50
m_9_A940:
    .byte $B5,$1A,$C0
m_9_A943:
    .byte $B6,$10,$D0
m_9_A946:
    .byte $B9,$18,$10
m_9_A949:
    .byte $BA,$10,$60
m_9_A94C:
    .byte $BB,$18,$40
m_9_A94F:
    .byte $BE,$18,$10
m_9_A952:
    .byte $00,$00
d_spawn_a_area11:
m_9_A954:
    .byte $11,$02,$00
m_9_A957:
    .byte $23,$02,$00
m_9_A95A:
    .byte $37,$14,$90
m_9_A95D:
    .byte $41,$14,$60
m_9_A960:
    .byte $5F,$1E,$00
m_9_A963:
    .byte $65,$1E,$00
m_9_A966:
    .byte $67,$1E,$00
m_9_A969:
    .byte $6F,$1E,$00
m_9_A96C:
    .byte $74,$1E,$00
m_9_A96F:
    .byte $79,$1E,$00
m_9_A972:
    .byte $7D,$1E,$00
m_9_A975:
    .byte $83,$1E,$00
m_9_A978:
    .byte $97,$1A,$20
m_9_A97B:
    .byte $A3,$1A,$A0
m_9_A97E:
    .byte $A7,$1A,$80
m_9_A981:
    .byte $AF,$1A,$60
m_9_A984:
    .byte $00,$00
d_spawn_a_area12:
m_9_A986:
    .byte $01,$10,$C0
m_9_A989:
    .byte $05,$10,$20
m_9_A98C:
    .byte $05,$10,$A0
m_9_A98F:
    .byte $09,$10,$C0
m_9_A992:
    .byte $0B,$10,$20
m_9_A995:
    .byte $11,$10,$40
m_9_A998:
    .byte $19,$10,$B0
m_9_A99B:
    .byte $1F,$20,$00
m_9_A99E:
    .byte $25,$1A,$C0
m_9_A9A1:
    .byte $29,$20,$00
m_9_A9A4:
    .byte $2B,$1A,$30
m_9_A9A7:
    .byte $30,$1A,$A0
m_9_A9AA:
    .byte $33,$20,$00
m_9_A9AD:
    .byte $3B,$20,$00
m_9_A9B0:
    .byte $3B,$1A,$80
m_9_A9B3:
    .byte $41,$20,$00
m_9_A9B6:
    .byte $4B,$18,$B0
m_9_A9B9:
    .byte $4D,$0A,$81
m_9_A9BC:
    .byte $4F,$0A,$D1
m_9_A9BF:
    .byte $53,$0A,$C1
m_9_A9C2:
    .byte $57,$0A,$61
m_9_A9C5:
    .byte $5B,$18,$B0
m_9_A9C8:
    .byte $5B,$0A,$D1
m_9_A9CB:
    .byte $5F,$0A,$C1
m_9_A9CE:
    .byte $60,$0A,$21
m_9_A9D1:
    .byte $63,$18,$70
m_9_A9D4:
    .byte $64,$18,$B0
m_9_A9D7:
    .byte $65,$18,$10
m_9_A9DA:
    .byte $67,$18,$70
m_9_A9DD:
    .byte $69,$1C,$00
m_9_A9E0:
    .byte $6B,$0A,$31
m_9_A9E3:
    .byte $6D,$18,$A0
m_9_A9E6:
    .byte $72,$1C,$00
m_9_A9E9:
    .byte $7B,$1A,$B0
m_9_A9EC:
    .byte $7D,$1A,$C0
m_9_A9EF:
    .byte $7F,$1A,$80
m_9_A9F2:
    .byte $83,$1A,$50
m_9_A9F5:
    .byte $00,$00
d_spawn_a_area13:
m_9_A9F7:
    .byte $2B,$0A,$21
m_9_A9FA:
    .byte $2B,$0A,$C1
m_9_A9FD:
    .byte $33,$0A,$A1
m_9_AA00:
    .byte $39,$0A,$41
m_9_AA03:
    .byte $3B,$0A,$C1
m_9_AA06:
    .byte $41,$0A,$31
m_9_AA09:
    .byte $43,$0A,$61
m_9_AA0C:
    .byte $43,$0A,$B1
m_9_AA0F:
    .byte $71,$20,$00
m_9_AA12:
    .byte $79,$20,$00
m_9_AA15:
    .byte $7F,$20,$00
m_9_AA18:
    .byte $85,$20,$00
m_9_AA1B:
    .byte $91,$18,$50
m_9_AA1E:
    .byte $93,$18,$E0
m_9_AA21:
    .byte $99,$18,$E0
m_9_AA24:
    .byte $9B,$18,$10
m_9_AA27:
    .byte $A2,$18,$80
m_9_AA2A:
    .byte $A7,$1C,$00
m_9_AA2D:
    .byte $00,$00
d_spawn_a_area14:
m_9_AA2F:
    .byte $07,$0A,$A1
m_9_AA32:
    .byte $07,$0A,$21
m_9_AA35:
    .byte $09,$0A,$71
m_9_AA38:
    .byte $27,$1C,$00
m_9_AA3B:
    .byte $4F,$1E,$00
m_9_AA3E:
    .byte $5B,$1E,$00
m_9_AA41:
    .byte $5F,$1E,$00
m_9_AA44:
    .byte $63,$1E,$00
m_9_AA47:
    .byte $67,$1E,$00
m_9_AA4A:
    .byte $6B,$16,$40
m_9_AA4D:
    .byte $6D,$16,$40
m_9_AA50:
    .byte $6F,$16,$40
m_9_AA53:
    .byte $73,$1E,$00
m_9_AA56:
    .byte $77,$16,$40
m_9_AA59:
    .byte $7B,$16,$40
m_9_AA5C:
    .byte $7F,$16,$40
m_9_AA5F:
    .byte $83,$16,$40
m_9_AA62:
    .byte $93,$18,$A0
m_9_AA65:
    .byte $93,$18,$E0
m_9_AA68:
    .byte $9E,$18,$80
m_9_AA6B:
    .byte $9E,$18,$E0
m_9_AA6E:
    .byte $A7,$18,$80
m_9_AA71:
    .byte $A7,$18,$E0
m_9_AA74:
    .byte $B3,$0A,$A1
m_9_AA77:
    .byte $B9,$0A,$41
m_9_AA7A:
    .byte $BB,$0A,$91
m_9_AA7D:
    .byte $BB,$0A,$21
m_9_AA80:
    .byte $BF,$0A,$51
m_9_AA83:
    .byte $00,$00
d_spawn_a_area15:
m_9_AA85:
    .byte $03,$04,$60
m_9_AA88:
    .byte $03,$0E,$80
m_9_AA8B:
    .byte $1F,$20,$00
m_9_AA8E:
    .byte $21,$0E,$B0
m_9_AA91:
    .byte $29,$0E,$60
m_9_AA94:
    .byte $2B,$0E,$A0
m_9_AA97:
    .byte $2D,$0E,$D0
m_9_AA9A:
    .byte $33,$0E,$50
m_9_AA9D:
    .byte $37,$20,$00
m_9_AAA0:
    .byte $37,$0E,$A0
m_9_AAA3:
    .byte $3D,$0E,$40
m_9_AAA6:
    .byte $45,$0E,$A0
m_9_AAA9:
    .byte $4B,$0E,$60
m_9_AAAC:
    .byte $4F,$0E,$A0
m_9_AAAF:
    .byte $64,$14,$60
m_9_AAB2:
    .byte $8F,$0C,$80
m_9_AAB5:
    .byte $93,$0E,$B0
m_9_AAB8:
    .byte $97,$0E,$90
m_9_AABB:
    .byte $9B,$0C,$80
m_9_AABE:
    .byte $9F,$0E,$30
m_9_AAC1:
    .byte $A3,$0E,$60
m_9_AAC4:
    .byte $A3,$0E,$90
m_9_AAC7:
    .byte $A7,$0C,$80
m_9_AACA:
    .byte $A9,$0E,$A0
m_9_AACD:
    .byte $B1,$0E,$60
m_9_AAD0:
    .byte $B2,$04,$80
m_9_AAD3:
    .byte $B5,$0E,$30
m_9_AAD6:
    .byte $B5,$0E,$80
m_9_AAD9:
    .byte $B7,$04,$30
m_9_AADC:
    .byte $BB,$0E,$50
m_9_AADF:
    .byte $BD,$04,$90
m_9_AAE2:
    .byte $BF,$0E,$40
m_9_AAE5:
    .byte $00,$00
d_spawn_a_area16:
m_9_AAE7:
    .byte $03,$0A,$71
m_9_AAEA:
    .byte $97,$14,$60
m_9_AAED:
    .byte $9F,$14,$60
m_9_AAF0:
    .byte $AB,$0A,$81
m_9_AAF3:
    .byte $AD,$0A,$A1
m_9_AAF6:
    .byte $AF,$0A,$C1
m_9_AAF9:
    .byte $B3,$0A,$91
m_9_AAFC:
    .byte $B3,$0A,$B1
m_9_AAFF:
    .byte $B5,$0A,$D1
m_9_AB02:
    .byte $B7,$0A,$61
m_9_AB05:
    .byte $BB,$0A,$81
m_9_AB08:
    .byte $BD,$0A,$51
m_9_AB0B:
    .byte $BD,$0A,$B1
m_9_AB0E:
    .byte $BF,$0A,$41
m_9_AB11:
    .byte $BF,$0A,$71
m_9_AB14:
    .byte $BF,$0A,$C1
m_9_AB17:
    .byte $00,$00
d_spawn_a_area17:
m_9_AB19:
    .byte $1B,$18,$50
m_9_AB1C:
    .byte $24,$18,$10
m_9_AB1F:
    .byte $24,$18,$90
m_9_AB22:
    .byte $7F,$02,$00
m_9_AB25:
    .byte $9B,$02,$00
m_9_AB28:
    .byte $9D,$1A,$80
m_9_AB2B:
    .byte $A3,$1A,$80
m_9_AB2E:
    .byte $A5,$1A,$B0
m_9_AB31:
    .byte $AF,$1A,$60
m_9_AB34:
    .byte $B3,$1A,$B0
m_9_AB37:
    .byte $BB,$1A,$50
m_9_AB3A:
    .byte $00,$00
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
d_tbl_rank_by_weapon:
m_1_7060:
    .byte $00,$02,$03,$03,$04,$04,$04,$04
d_autospawn_rec_01:
m_1_72BD:
    .byte $04,$01,$0A,$01,$00,$00,$00
d_autospawn_rec_09:
m_1_72C4:
    .byte $04,$01,$08,$09,$00,$00,$00
d_autospawn_rec_0E:
m_1_72CB:
    .byte $04,$01,$06,$0E,$DB,$00,$00
d_autospawn_rec_12:
m_1_72D2:
    .byte $05,$01,$04,$12,$00,$00,$00
d_autospawn_rec_13:
m_1_72D9:
    .byte $05,$01,$04,$13,$00,$00,$00
d_autospawn_rec_14:
m_1_72E0:
    .byte $04,$15,$04,$14,$DB,$00,$00
d_tbl_autospawn_x:
m_1_72E7:
    .byte $30,$D0,$50,$B0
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
d_tbl_item_icon:
m_1_7B97:
    .byte $08,$09,$0A,$0B,$0C,$0D,$10,$11,$12,$13,$14,$15,$16,$17,$18,$19
m_1_7BA7:
    .byte $1A,$1B,$00,$00,$16,$17,$18,$19,$1A,$00
d_tbl_weapon_damage_flag:
m_1_7D6E:
    .byte $01,$02,$02,$02,$02,$08,$02
d_tbl_item_limit:
m_1_7F79:
    .byte $01,$03,$FF,$FF,$03,$FF,$C8,$03,$C8,$05,$06,$06,$01,$FF,$01,$01
m_1_7F89:
    .byte $01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01
m_1_7F99:
    .byte $01,$01,$01,$01,$01,$01,$01,$01
    .byte $CD   ; 원본이 표 밖에서 읽는 코드 바이트
d_tbl_joy_to_dir:
m_2_8AEE:
    .byte $00,$03,$07,$00,$05,$04,$06,$05,$01,$02,$08,$01,$00,$03,$07,$00
d_tbl_weapon_sound:
m_2_8FD6:
    .byte $05,$06,$06,$07,$08,$09,$0A
d_tbl_weapon_ptr:
m_2_906B:
    .word d_weapon_rec_0
m_2_906D:
    .word d_weapon_rec_1
m_2_906F:
    .word d_weapon_rec_2
m_2_9071:
    .word d_weapon_rec_3
m_2_9073:
    .word d_weapon_rec_4
m_2_9075:
    .word d_weapon_rec_5
m_2_9077:
    .word d_weapon_rec_6
d_weapon_rec_0:
m_2_9079:
    .byte $01,$01
d_weapon_rec_1:
m_2_907B:
    .byte $01,$02
d_weapon_rec_2:
m_2_907D:
    .byte $02,$03,$04
d_weapon_rec_4:
m_2_9080:
    .byte $02,$02,$05
d_weapon_rec_3:
m_2_9083:
    .byte $03,$02,$06,$07
d_weapon_rec_5:
m_2_9087:
    .byte $06,$09,$0A,$0B,$0C,$0D,$0E
d_weapon_rec_6:
m_2_908E:
    .byte $01,$0F
d_tbl_bullet_tmpl_ptr:
m_2_9090:
    .word d_bullet_templates
m_2_9092:
    .word d_bullet_tmpl_02
m_2_9094:
    .word d_bullet_tmpl_03
m_2_9096:
    .word d_bullet_tmpl_04
m_2_9098:
    .word d_bullet_tmpl_05
m_2_909A:
    .word d_bullet_tmpl_06
m_2_909C:
    .word d_bullet_tmpl_07
m_2_909E:
    .word d_bullet_tmpl_08
m_2_90A0:
    .word d_bullet_tmpl_09
m_2_90A2:
    .word d_bullet_tmpl_0A
m_2_90A4:
    .word d_bullet_tmpl_0B
m_2_90A6:
    .word d_bullet_tmpl_0C
m_2_90A8:
    .word d_bullet_tmpl_0D
m_2_90AA:
    .word d_bullet_tmpl_0E
m_2_90AC:
    .word d_bullet_tmpl_0F
d_bullet_templates:
m_2_90AE:
    .byte $01,$00,$FB,$00,$00,$F9,$00,$00,$00,$14,$0C,$0A
d_bullet_tmpl_02:
m_2_90BA:
    .byte $02,$00,$FB,$00,$00,$F9,$00,$00,$02,$14,$0A,$0A
d_bullet_tmpl_03:
m_2_90C6:
    .byte $03,$00,$FB,$F8,$00,$FB,$00,$00,$02,$14,$0A,$0A
d_bullet_tmpl_04:
m_2_90D2:
    .byte $04,$00,$FB,$08,$00,$FB,$00,$00,$02,$14,$0A,$0A
d_bullet_tmpl_05:
m_2_90DE:
    .byte $05,$00,$F8,$F8,$00,$00,$00,$00,$02,$14,$0A,$0A
d_bullet_tmpl_06:
m_2_90EA:
    .byte $06,$00,$FB,$F8,$00,$F9,$00,$FA,$02,$14,$0A,$0A
d_bullet_tmpl_07:
m_2_90F6:
    .byte $07,$00,$FB,$F8,$00,$F9,$00,$06,$02,$14,$0A,$0A
d_bullet_tmpl_08:
m_2_9102:
    .byte $08,$00,$FB,$00,$00,$F9,$00,$00,$02,$14,$0A,$0A
d_bullet_tmpl_09:
m_2_910E:
    .byte $09,$00,$FB,$00,$00,$F5,$00,$00,$02,$14,$0A,$0A
d_bullet_tmpl_0A:
m_2_911A:
    .byte $0A,$00,$FB,$00,$00,$F8,$00,$F8,$02,$14,$0A,$0A
d_bullet_tmpl_0B:
m_2_9126:
    .byte $0B,$00,$FB,$00,$00,$08,$00,$F7,$02,$14,$0A,$0A
d_bullet_tmpl_0C:
m_2_9132:
    .byte $0C,$00,$FB,$00,$00,$0B,$00,$00,$02,$14,$0A,$0A
d_bullet_tmpl_0D:
m_2_913E:
    .byte $0D,$00,$FB,$00,$00,$08,$00,$09,$02,$14,$0A,$0A
d_bullet_tmpl_0E:
m_2_914A:
    .byte $0E,$00,$FB,$00,$00,$F8,$00,$08,$02,$14,$0A,$0A
d_bullet_tmpl_0F:
m_2_9156:
    .byte $0F,$00,$FB,$00,$00,$00,$00,$00,$02,$14,$0A,$0A
d_formation01_template:
m_2_9AE8:
    .byte $01,$01,$80,$02,$00
d_tbl_formation01_x:
m_2_9AED:
    .byte $00,$82,$E6,$8D,$26,$E2,$ED,$2D,$22
d_spawn_m_area00:
m_9_ACDC:
    .byte $00,$08,$00,$00,$00,$00
d_spawn_m_area01:
m_9_ACE2:
    .byte $00,$08,$00,$00,$00,$08
d_spawn_m_area02:
m_9_ACE8:
    .byte $00,$08,$08,$01,$00,$00
d_spawn_m_area03:
m_9_ACEE:
    .byte $00,$10,$00,$00,$10,$00
d_spawn_m_area04:
m_9_ACF4:
    .byte $00,$04,$00,$04,$00,$04
d_spawn_m_area05:
m_9_ACFA:
    .byte $00,$00,$00,$00,$00,$00
d_spawn_m_area06:
m_9_AD00:
    .byte $00,$00,$00,$00,$00,$00
d_spawn_m_area07:
m_9_AD06:
    .byte $00,$00,$00,$00,$00,$08
d_spawn_m_area08:
m_9_AD0C:
    .byte $00,$08,$00,$08,$00,$08
d_spawn_m_area09:
m_9_AD12:
    .byte $28,$00,$00,$00,$00,$08
d_spawn_m_area10:
m_9_AD18:
    .byte $00,$02,$22,$22,$00,$00
d_spawn_m_area11:
m_9_AD1E:
    .byte $20,$00,$00,$02,$00,$20
d_spawn_m_area12:
m_9_AD24:
    .byte $20,$00,$00,$00,$00,$22
d_spawn_m_area13:
m_9_AD2A:
    .byte $00,$00,$10,$00,$00,$00
d_spawn_m_area14:
m_9_AD30:
    .byte $00,$30,$00,$00,$00,$00
d_spawn_m_area15:
m_9_AD36:
    .byte $10,$00,$00,$00,$20,$00
d_spawn_m_area16:
m_9_AD3C:
    .byte $00,$10,$04,$00,$00,$00
d_spawn_m_area17:
m_9_AD42:
    .byte $04,$10,$00,$10,$00,$00
