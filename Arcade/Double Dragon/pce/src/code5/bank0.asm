; CODE5: translated from the arcade code b0:42D3 - b0:540A

; Add points. In: A = index into score_tbl, X = player. Adds the BCD points, gives an extra life when the limit is passed, keeps the high score and
; prints all of it. Nothing happens in attract mode. All registers kept. Callers: hits, throws, items, the bonus at the end of a mission.
score_add:
        ; b0:42D3 PSHS U,Y,X,B,A,CC
        php
        ply
        sty z:rT
        ldx z:rU
        phx
        ldx z:rU+1
        phx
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
        ldy z:rT
        phy
        ; b0:42D5 LDB <in_game ; attract mode: no score
        ldx z:in_game
        stx z:rB
        ; b0:42D7 LBEQ b0_loc_43B1
        bne *+5
        jmp b0_loc_43B1
        ; b0:42DB LDB #$03 ; 3 BCD bytes per entry
        ldx #$03
        stx z:rB
        ; b0:42DD MUL
        jsr mul8
        ; b0:42DE LDY #score_tbl
        ldx #<(score_tbl)
        stx z:rY
        ldx #>(score_tbl)
        stx z:rY+1
        ; b0:42E2 LEAY D,Y ; Y = entry
        tax
        clc
        lda z:rB
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        ; b0:42E4 LDA <<2,Y ; add the lowest two digits
        ldy #2
        lda (rY),y
        ; b0:42E6 ADDA <$4B,X
        sed
        clc
        ldy #75
        adc (rX),y
        cld
        ; b0:42E9 DAA  ; every byte is corrected to BCD
        ; b0:42EA STA <$4B,X
        ldy #75
        sta (rX),y
        ; b0:42ED LDA <<1,Y ; middle digits
        ldy #1
        lda (rY),y
        ; b0:42EF ADCA <$4A,X ; plus carry
        sed
        ldy #74
        adc (rX),y
        cld
        ; b0:42F2 DAA
        ; b0:42F3 STA <$4A,X
        ldy #74
        sta (rX),y
        ; b0:42F6 LDA ,Y ; highest digits
        lda (rY)
        ; b0:42F8 ADCA <$49,X ; plus carry
        sed
        ldy #73
        adc (rX),y
        cld
        ; b0:42FB DAA
        ; b0:42FC STA <$49,X
        ldy #73
        sta (rX),y
        ; b0:42FF BCC b0_loc_430E ; carry = more than 999999
        bcc b0_loc_430E
        ; b0:4301 LDA #$99 ; stop at 999990. Not reached in play; works when the score is forced to 999800
        lda #$99
        ; b0:4303 STA <$49,X
        ldy #73
        sta (rX),y
        ; b0:4306 STA <$4A,X ; the lower digits too
        ldy #74
        sta (rX),y
        ; b0:4309 LDA #$90
        lda #$90
        ; b0:430B STA <$4B,X
        ldy #75
        sta (rX),y
b0_loc_430E:
        ; b0:430E LDA <in_game ; always true here, tested at $42D5 already
        lda z:in_game
        ; b0:4310 LBEQ b0_loc_43B1
        bne *+5
        jmp b0_loc_43B1
        ; b0:4314 CLRA
        cla
        clc
        ; b0:4315 JSR far_print_number_fc78 ; number field 0 = score of player 1 (b5:64C7); both scores are printed whoever scored
        jsr far_s_far_print_number_fc78
        ; b0:4318 LDA #$05
        lda #$05
        ; b0:431A JSR far_print_number_fc78 ; number field 5 = score of player 2
        jsr far_s_far_print_number_fc78
        ; b0:431D LDA IO_DSW1 ; bonus life setting 0-3 = DSW1 b5/b4 inverted
        lda a:io_dsw1
        ; b0:4320 COMA
        eor #$FF
        ; b0:4321 ANDA #$30 ; two bits of the switch
        and #$30
        ; b0:4323 LSRA  ; to b1-b0
        lsr a
        ; b0:4324 LSRA
        lsr a
        ; b0:4325 LSRA
        lsr a
        ; b0:4326 LSRA
        lsr a
        ; b0:4327 TST <$4D,X ; +$4D = extra lives given so far
        ldy #77
        tax
        lda (rX),y
        sax
        ; b0:432A BNE b0_loc_4335 ; at least one was given already
        bne b0_loc_4335
        ; b0:432C LSLA  ; no extra life yet: limit = entry of bonus_first_tbl
        asl a
        ; b0:432D LDY #bonus_first_tbl
        ldx #<(bonus_first_tbl)
        stx z:rY
        ldx #>(bonus_first_tbl)
        stx z:rY+1
        ; b0:4331 LDD A,Y ; falls to the comparison with D = limit
        tay
        lda (rY),y
        tax
        iny
        lda (rY),y
        sta z:rB
        txa
        ; b0:4333 BRA b0_loc_436B ; D = upper two BCD bytes of the limit
        jmp b0_loc_436B
b0_loc_4335:
        ; b0:4335 TFR A,B ; second and later extra lives (a score above 90000 or 120000)
        sta z:rB
        ; b0:4337 BITB #$02 ; settings 2 and 3 give one extra life only
        tax
        lda z:rB
        and #$02
        sax
        ; b0:4339 BEQ b0_loc_4342 ; settings 0 and 1 go on without end
        beq b0_loc_4342
        ; b0:433B LDA <$4D,X ; settings 2 and 3 only (not the delivered switches, so not executed in the recorded play)
        ldy #77
        lda (rX),y
        ; b0:433E CMPA #$01 ; one was given: done
        cmp #$01
        ; b0:4340 BCC b0_loc_4391 ; no further life
        bcc *+5
        jmp b0_loc_4391
b0_loc_4342:
        ; b0:4342 LDY #bonus_step_tbl ; Y = step for the setting
        ldx #<(bonus_step_tbl)
        stx z:rY
        ldx #>(bonus_step_tbl)
        stx z:rY+1
        ; b0:4346 LEAY A,Y
        clx
        tay
        bpl L1_
        dex
L1_:
        clc
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        ; b0:4348 LEAS <<-3,S ; work area: 0 = counter, 1-2 = limit
        phx
        phx
        phx
        ; b0:434A LDA <$4D,X
        ldy #77
        lda (rX),y
        ; b0:434D STA ,S ; counter = lives given
        tsx
        sta a:$2101+0,x
        ; b0:434F LSLB  ; word index for the first limit
        asl z:rB
        ; b0:4350 PSHS Y
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ; b0:4352 LDY #bonus_first_tbl
        ldx #<(bonus_first_tbl)
        stx z:rY
        ldx #>(bonus_first_tbl)
        stx z:rY+1
        ; b0:4356 LDD B,Y ; D = first limit
        ldy z:rB
        lda (rY),y
        tax
        iny
        lda (rY),y
        sta z:rB
        txa
        ; b0:4358 PULS Y
        plx
        stx z:rY+1
        plx
        stx z:rY
        ; b0:435A STD <<1,S
        tsx
        sta a:$2101+1,x
        ldy z:rB
        say
        sta a:$2101+2,x
        say
b0_loc_435C:
        ; b0:435C LDA <<1,S ; next limit = first limit + step * lives given; the carry of the top byte is lost, so from 990000 points on (setting 1: 920000) every score gives a life (original bug)
        tsx
        lda a:$2101+1,x
        ; b0:435E ADDA ,Y ; only the top byte grows
        sed
        clc
        adc (rY)
        cld
        ; b0:4360 DAA
        ; b0:4361 STA <<1,S
        tsx
        sta a:$2101+1,x
        ; b0:4363 DEC ,S ; once per life given
        tsx
        dec a:$2101+0,x
        ; b0:4365 BNE b0_loc_435C ; next step
        bne b0_loc_435C
        ; b0:4367 LDD <<1,S ; D = limit
        tsx
        ldy a:$2101+2,x
        sty z:rB
        lda a:$2101+1,x
        ; b0:4369 LEAS <<3,S
        plx
        plx
        plx
b0_loc_436B:
        ; b0:436B LEAS <<-2,S
        phx
        phx
        ; b0:436D STD ,S
        tsx
        sta a:$2101+0,x
        ldy z:rB
        say
        sta a:$2101+1,x
        say
        ; b0:436F LDD <$49,X ; upper four digits of the score
        ldy #74
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b0:4372 CMPD ,S ; score against limit, without the lowest two digits
        tsx
        cmp a:$2101+0,x
        bne L2_
        tay
        lda z:rB
        cmp a:$2101+1,x
        say
L2_:
        ; b0:4375 LEAS <<2,S
        plx
        plx
        ; b0:4377 BCS b0_loc_4391 ; limit not reached
        bcc b0_loc_4391
        ; b0:4379 LDA <$48,X ; +$48 = spare lives, BCD
        ldy #72
        lda (rX),y
        ; b0:437C ADDA #$01
        sed
        clc
        adc #$01
        cld
        ; b0:437E DAA  ; BCD
        ; b0:437F BCC b0_loc_4383
        bcc b0_loc_4383
        ; b0:4381 LDA #$99 ; at most 99 lives; also keeps the setting "endless" ($99) as it is
        lda #$99
b0_loc_4383:
        ; b0:4383 STA <$48,X
        ldy #72
        sta (rX),y
        ; b0:4386 INC <$4D,X ; one more extra life given (reset at the start of a game, $8233)
        ldy #77
        lda (rX),y
        inc a
        sta (rX),y
        ; b0:4389 LDA #$04 ; sound 4: extra life
        lda #$04
        ; b0:438B JSR sound_play
        jsr sound_play
        ; b0:438E JSR far_hud_draw_lives ; redraw the lives
        jsr far_hud_draw_lives
b0_loc_4391:
        ; b0:4391 LDA <hiscore_low ; compare with the high score, 3 bytes, lowest first
        lda z:hiscore_low
        ; b0:4393 SUBA <$4B,X
        sec
        ldy #75
        sbc (rX),y
        ; b0:4396 LDA <hiscore_mid ; borrow goes on
        lda z:hiscore_mid
        ; b0:4398 SBCA <$4A,X
        ldy #74
        sbc (rX),y
        ; b0:439B LDA <hiscore
        lda z:hiscore
        ; b0:439D SBCA <$49,X ; carry set = the score is higher
        ldy #73
        sbc (rX),y
        ; b0:43A0 BCC b0_loc_43B1 ; not better
        bcs b0_loc_43B1
        ; b0:43A2 LDD <$49,X ; new high score
        ldy #74
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b0:43A5 STD <hiscore
        sta z:hiscore
        ldx z:rB
        stx z:hiscore+1
        ; b0:43A7 LDA <$4B,X
        ldy #75
        lda (rX),y
        ; b0:43AA STA <hiscore_low
        sta z:hiscore_low
        ; b0:43AC LDA #$01
        lda #$01
        ; b0:43AE JSR far_print_number_fc78 ; number field 1 = high score
        rol a
        eor #1
        ror a
        jsr far_s_far_print_number_fc78
b0_loc_43B1:
        ; b0:43B1 PULS CC,A,B,X,Y,U,PC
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
        plx
        stx z:rU+1
        plx
        stx z:rU
        ldy z:rT
        phy
        plp
        rts

; Title picture of the attract mode: draw it, fade the letters in, let one colour flash. Returns when both steps are done, after about 132 frames.
; $0AF5 b7 = step initialised, title_step_n = step, $0AF7 = frame counter, $0AF8 = palette or colour number. Mission 1 uses the same bytes otherwise.
title_sequence:
        ; b0:49A0 CLR lift_enemies ; step not initialised
        stz a:lift_enemies
        ; b0:49A3 CLR title_step_n
        stz a:title_step_n
        ; b0:49A6 JSR title_draw_dark ; picture without letters
        jsr title_draw_dark
        ; b0:49A9 LDA #$20 ; 32 frames with the picture alone
        lda #$20
        ; b0:49AB JSR far_delay_frames
        jsr delay_frames
b0_loc_49AE:
        ; b0:49AE JSR title_step ; one step call per frame
        jsr title_step
        ; b0:49B1 LDA title_step_n
        lda a:title_step_n
        ; b0:49B4 CMPA #$02 ; both steps done
        cmp #$02
        ; b0:49B6 BEQ b0_loc_49BF
        beq b0_loc_49BF
        ; b0:49B8 LDA #$01
        lda #$01
        ; b0:49BA JSR far_delay_frames ; wait for the next frame
        jsr delay_frames
        ; b0:49BD BRA b0_loc_49AE
        bra b0_loc_49AE
b0_loc_49BF:
        ; b0:49BF RTS
        rol a
        eor #1
        ror a
        rts

; Run the current step of the title animation.
title_step:
        ; b0:49C0 LDX #title_step_tbl
        ldx #<(title_step_tbl)
        stx z:rX
        ldx #>(title_step_tbl)
        stx z:rX+1
        ; b0:49C3 LDB title_step_n
        ldx a:title_step_n
        stx z:rB
        ; b0:49C6 LSLB  ; word index
        asl z:rB
        ; b0:49C7 JSR [B,X]
        ldx z:rB
        jsr JT_b0_49C7
        ; b0:49C9 RTS
        rts

; Step 0: draw the letters in black, then load the next brighter of 6 letter palettes every 12 frames.
title_step_fade_in:
        ; b0:49CE LDA lift_enemies
        lda a:lift_enemies
        ; b0:49D1 BMI title_fade_wait ; initialised already
        bmi title_fade_wait
        ; b0:49D3 CLR title_timer
        stz a:title_timer
        ; b0:49D6 CLR trap_door_flags ; palette number 0 = darkest
        stz a:trap_door_flags
        ; b0:49D9 JSR title_letters_draw ; invisible as long as their palette is black
        jsr far_n_title_letters_draw
        ; b0:49DC JSR far_intro_palette_load ; loads palette number $0AF8
        jsr far_intro_palette_load
        ; b0:49DF LDA lift_enemies ; b7 = initialised
        lda a:lift_enemies
        ; b0:49E2 ORA #$80
        ora #$80
        ; b0:49E4 STA lift_enemies
        sta a:lift_enemies
title_fade_wait:
        ; b0:49E7 INC title_timer ; count frames
        inc a:title_timer
        ; b0:49EA LDA title_timer
        lda a:title_timer
        ; b0:49ED CMPA #$0C ; 12 frames per palette
        cmp #$0C
        ; b0:49EF BNE b0_loc_4A07 ; not yet
        bne b0_loc_4A07
        ; b0:49F1 CLR title_timer
        stz a:title_timer
        ; b0:49F4 INC trap_door_flags ; next brighter palette
        inc a:trap_door_flags
        ; b0:49F7 JSR far_intro_palette_load ; load it
        jsr far_intro_palette_load
        ; b0:49FA LDA trap_door_flags
        lda a:trap_door_flags
        ; b0:49FD CMPA #$05 ; number 5 = full brightness, last one
        cmp #$05
        ; b0:49FF BNE b0_loc_4A07 ; more to come
        bne b0_loc_4A07
        ; b0:4A01 INC title_step_n ; go on with step 1
        inc a:title_step_n
        ; b0:4A04 CLR lift_enemies ; step 1 has to initialise itself
        stz a:lift_enemies
b0_loc_4A07:
        ; b0:4A07 RTS
        rts

; Step 1: change the flash colour every 4 frames, 10 times; ends with black (number 10 is even).
title_step_flash:
        ; b0:4A08 LDA lift_enemies
        lda a:lift_enemies
        ; b0:4A0B BMI title_flash_wait ; initialised already
        bmi title_flash_wait
        ; b0:4A0D CLR title_timer
        stz a:title_timer
        ; b0:4A10 CLR trap_door_flags ; colour number
        stz a:trap_door_flags
        ; b0:4A13 LDA lift_enemies ; b7 = initialised
        lda a:lift_enemies
        ; b0:4A16 ORA #$80
        ora #$80
        ; b0:4A18 STA lift_enemies
        sta a:lift_enemies
title_flash_wait:
        ; b0:4A1B INC title_timer ; count frames
        inc a:title_timer
        ; b0:4A1E LDA title_timer
        lda a:title_timer
        ; b0:4A21 CMPA #$04 ; 4 frames per colour
        cmp #$04
        ; b0:4A23 BNE b0_loc_4A3B ; not yet
        bne b0_loc_4A3B
        ; b0:4A25 CLR title_timer
        stz a:title_timer
        ; b0:4A28 INC trap_door_flags ; the other colour
        inc a:trap_door_flags
        ; b0:4A2B JSR title_flash_colour ; write the colour
        jsr title_flash_colour
        ; b0:4A2E LDA trap_door_flags
        lda a:trap_door_flags
        ; b0:4A31 CMPA #$0A ; 10 changes
        cmp #$0A
        ; b0:4A33 BNE b0_loc_4A07
        bne b0_loc_4A07
        ; b0:4A35 INC title_step_n ; step 2 = finished
        inc a:title_step_n
        ; b0:4A38 CLR lift_enemies
        stz a:lift_enemies
b0_loc_4A3B:
        ; b0:4A3B RTS
        rts

; Write one of two colours, by b0 of $0AF8, into colour 12 of the first background row and of the first sprite row.
title_flash_colour:
        ; b0:4A3C LDX #title_flash_tbl
        ldx #<(title_flash_tbl)
        stx z:rX
        ldx #>(title_flash_tbl)
        stx z:rX+1
        ; b0:4A3F LDB trap_door_flags
        ldx a:trap_door_flags
        stx z:rB
        ; b0:4A42 ANDB #$01 ; even = black, odd = yellow
        lda z:rB
        and #$01
        sta z:rB
        ; b0:4A44 LSLB  ; 2 bytes per colour
        asl z:rB
        ; b0:4A45 LDD B,X
        ldy z:rB
        lda (rX),y
        tax
        iny
        lda (rX),y
        sta z:rB
        txa
        ; b0:4A47 STA palette_lo+$10C ; background row 0, colour 12
        sta a:palette_lo+$10C
        ; b0:4A4A STB palette_hi+$10C ; second plane
        ldx z:rB
        stx a:palette_hi+$10C
        ; b0:4A4D STA palette_lo+$8C ; sprite row 0, colour 12
        sta a:palette_lo+$8C
        ; b0:4A50 STB palette_hi+$8C
        ldx z:rB
        stx a:palette_hi+$8C
        ; b0:4A53 RTS
        rts

; Draw the title picture with the letter palettes black, letters still missing.
title_draw_dark:
        ; b0:4A58 JSR title_bg_blank ; same parts as title_draw, but no letters and their palette black
        jsr far_n_title_bg_blank
        ; b0:4A5B JSR scroll_home
        jsr scroll_home
        ; b0:4A5E JSR title_palettes
        jsr title_palettes
        ; b0:4A61 JSR title_letters_black ; text palette rows 1 and 7 to black
        jsr title_letters_black
        ; b0:4A64 JSR title_bg_draw
        jsr far_n_title_bg_draw
        ; b0:4A67 JSR title_sprites_draw
        jsr title_sprites_draw
        ; b0:4A6A RTS
        rts

; Draw the complete title picture at once.
title_draw:
        ; b0:4A6B JSR title_bg_blank ; for the start page after a coin, without animation
        jsr far_n_title_bg_blank
        ; b0:4A6E JSR scroll_home ; view at 0,0
        jsr scroll_home
        ; b0:4A71 JSR title_palettes
        jsr title_palettes
        ; b0:4A74 JSR title_bg_draw
        jsr far_n_title_bg_draw
        ; b0:4A77 JSR title_sprites_draw
        jsr title_sprites_draw
        ; b0:4A7A JSR title_letters_draw ; letters in the colours loaded by title_palettes
        jsr far_n_title_letters_draw
        ; b0:4A7D RTS
        rts

; Clear the text palette rows 1 and 7 used by the letters.
title_letters_black:
        ; b0:4A7E LDX #palette_lo+$10
        ldx #<(palette_lo+$10)
        stx z:rX
        ldx #>(palette_lo+$10)
        stx z:rX+1
        ; b0:4A81 LDY #palette_lo+$70 ; $1070 = text row 7
        ldx #<(palette_lo+$70)
        stx z:rY
        ldx #>(palette_lo+$70)
        stx z:rY+1
b0_loc_4A85:
        ; b0:4A85 CLR >pal_offset,X ; blue plane, then green and red plane
        tax
        clc
        lda z:rX
        adc #<(pal_offset)
        sta z:rP
        lda z:rX+1
        adc #>(pal_offset)
        sta z:rP+1
        txa
        tax
        cla
        sta (rP)
        sax
        jsr pal_touchX
        ; b0:4A89 CLR ,X+
        tax
        cla
        sta (rX)
        inc z:rX
        bne L27_
        inc z:rX+1
L27_:
        sax
        ; b0:4A8B CLR >pal_offset,Y
        tax
        clc
        lda z:rY
        adc #<(pal_offset)
        sta z:rP
        lda z:rY+1
        adc #>(pal_offset)
        sta z:rP+1
        txa
        tax
        cla
        sta (rP)
        sax
        jsr pal_touchY
        ; b0:4A8F CLR ,Y+
        tax
        cla
        sta (rY)
        inc z:rY
        bne L28_
        inc z:rY+1
L28_:
        sax
        ; b0:4A91 CMPX #$1020 ; 16 colours
        ldx z:rX+1
        cpx #$10
        bne L29_
        ldx z:rX
        cpx #$20
L29_:
        ; b0:4A94 BNE b0_loc_4A85
        bne b0_loc_4A85
        ; b0:4A96 RTS
        rts

; Select and load the palette sets of the title picture: sprites 4, text 0, background 10.
title_palettes:
        ; b0:4AB7 LDA #$04 ; sprite palette set 4
        lda #$04
        ; b0:4AB9 STA <pal_set_spr
        sta z:pal_set_spr
        ; b0:4ABB LDA #$00 ; text palette set 0
        lda #$00
        ; b0:4ABD STA <pal_set_fg
        sta z:pal_set_fg
        ; b0:4ABF LDA #$0A ; background palette set 10
        lda #$0A
        ; b0:4AC1 STA <pal_set_bg
        sta z:pal_set_bg
        ; b0:4AC3 JSR far_palette_sets_load_fe36 ; loads the sets that changed
        jsr far_n_palette_sets_load
        ; b0:4AC6 RTS
        rts

; Area ends when cam_x reaches $00D4.
area_trig_cam_00D4:
        ; b0:50CE LDD <cam_x
        ldx z:cam_x+1
        stx z:rB
        lda z:cam_x
        ; b0:50D0 CMPD #$00D4
        cmp #$00
        bne L46_
        ldx z:rB
        cpx #$D4
L46_:
        rol a
        eor #1
        ror a
        ; b0:50D4 BCS b0_loc_50D9 ; not there yet
        bcs b0_loc_50D9
        ; b0:50D6 COM area_done ; COM of 0 = $FF: area finished
        lda a:area_done
        eor #$FF
        sta a:area_done
        sec
b0_loc_50D9:
        ; b0:50D9 RTS
        rts

; Area ends when cam_x reaches $01CE.
area_trig_cam_01CE:
        ; b0:50E8 LDD <cam_x
        ldx z:cam_x+1
        stx z:rB
        lda z:cam_x
        ; b0:50EA CMPD #$01CE
        cmp #$01
        bne L47_
        ldx z:rB
        cpx #$CE
L47_:
        rol a
        eor #1
        ror a
        ; b0:50EE BCS b0_loc_50F3
        bcs b0_loc_50F3
        ; b0:50F0 COM area_done
        lda a:area_done
        eor #$FF
        sta a:area_done
        sec
b0_loc_50F3:
        ; b0:50F3 RTS
        rts

; Area ends when cam_x reaches $0380.
area_trig_cam_0380:
        ; b0:50F4 LDD <cam_x
        ldx z:cam_x+1
        stx z:rB
        lda z:cam_x
        ; b0:50F6 CMPD #$0380
        cmp #$03
        bne L48_
        ldx z:rB
        cpx #$80
L48_:
        rol a
        eor #1
        ror a
        ; b0:50FA BCS b0_loc_50FF
        bcs b0_loc_50FF
        ; b0:50FC COM area_done
        lda a:area_done
        eor #$FF
        sta a:area_done
        sec
b0_loc_50FF:
        ; b0:50FF RTS
        rts

; Area ends when view_x reaches $0750.
area_trig_view_0750:
        ; b0:510D LDD view_x
        ldx a:view_x+1
        stx z:rB
        lda a:view_x
        ; b0:5110 CMPD #$0750
        cmp #$07
        bne L50_
        ldx z:rB
        cpx #$50
L50_:
        rol a
        eor #1
        ror a
        ; b0:5114 BCS b0_loc_5119
        bcs b0_loc_5119
        ; b0:5116 COM area_done
        lda a:area_done
        eor #$FF
        sta a:area_done
        sec
b0_loc_5119:
        ; b0:5119 RTS
        rts

; Area ends when view_x reaches $0909.
area_trig_view_0909:
        ; b0:511A LDD view_x
        ldx a:view_x+1
        stx z:rB
        lda a:view_x
        ; b0:511D CMPD #$0909
        cmp #$09
        bne L51_
        ldx z:rB
        cpx #$09
L51_:
        rol a
        eor #1
        ror a
        ; b0:5121 BCS b0_loc_5126
        bcs b0_loc_5126
        ; b0:5123 COM area_done
        lda a:area_done
        eor #$FF
        sta a:area_done
        sec
b0_loc_5126:
        ; b0:5126 RTS
        rts

; Area ends when cam_x reaches $0B10.
area_trig_cam_0B10:
        ; b0:5127 LDD <cam_x
        ldx z:cam_x+1
        stx z:rB
        lda z:cam_x
        ; b0:5129 CMPD #$0B10
        cmp #$0B
        bne L52_
        ldx z:rB
        cpx #$10
L52_:
        rol a
        eor #1
        ror a
        ; b0:512D BCS b0_loc_5132
        bcs b0_loc_5132
        ; b0:512F COM area_done
        lda a:area_done
        eor #$FF
        sta a:area_done
        sec
b0_loc_5132:
        ; b0:5132 RTS
        rts

; Area ends when cam_x reaches $0DE6.
area_trig_cam_0DE6:
        ; b0:5133 LDD <cam_x
        ldx z:cam_x+1
        stx z:rB
        lda z:cam_x
        ; b0:5135 CMPD #$0DE6
        cmp #$0D
        bne L53_
        ldx z:rB
        cpx #$E6
L53_:
        rol a
        eor #1
        ror a
        ; b0:5139 BCS b0_loc_5132
        bcs b0_loc_5132
        ; b0:513B COM area_done
        lda a:area_done
        eor #$FF
        sta a:area_done
        sec
        ; b0:513E RTS
        rts

; Area ends when cam_x reaches $1000.
area_trig_cam_1000:
        ; b0:513F LDD <cam_x
        ldx z:cam_x+1
        stx z:rB
        lda z:cam_x
        ; b0:5141 CMPD #$1000
        cmp #$10
        bne L54_
        ldx z:rB
        cpx #$00
L54_:
        rol a
        eor #1
        ror a
        ; b0:5145 BCS b0_loc_5132
        bcs b0_loc_5132
        ; b0:5147 COM area_done
        lda a:area_done
        eor #$FF
        sta a:area_done
        sec
        ; b0:514A RTS
        rts

; Mission 2, area 7: when the enemies are dead start the next wave once and set b7 of stage_flags, which starts the stage end sequence of the first part.
; The area itself is ended by that sequence at $AF44.
area_trig_m2_wave_end:
        ; b0:514B TST enemy_count
        ldx a:enemy_count
        ; b0:514E BNE b0_loc_5160 ; somebody is still alive
        bne b0_loc_5160
        ; b0:5150 TST stage_flags
        ldx a:stage_flags
        ; b0:5153 BMI b0_loc_5160 ; done already
        bmi b0_loc_5160
        ; b0:5155 JSR wave_next ; area_no 3 to 4
        jsr far_s_wave_next
        ; b0:5158 LDA stage_flags
        lda a:stage_flags
        ; b0:515B ORA #$80 ; b7 = the part is won
        ora #$80
        ; b0:515D STA stage_flags
        sta a:stage_flags
b0_loc_5160:
        ; b0:5160 RTS
        rts

; Area ends when cam_x reaches $1200.
area_trig_cam_1200:
        ; b0:5161 LDD <cam_x
        ldx z:cam_x+1
        stx z:rB
        lda z:cam_x
        ; b0:5163 CMPD #$1200
        cmp #$12
        bne L55_
        ldx z:rB
        cpx #$00
L55_:
        rol a
        eor #1
        ror a
        ; b0:5167 BCS b0_loc_516C
        bcs b0_loc_516C
        ; b0:5169 COM area_done
        lda a:area_done
        eor #$FF
        sta a:area_done
        sec
b0_loc_516C:
        ; b0:516C RTS
        rts

; Area ends when cam_x reaches $1241.
area_trig_cam_1241:
        ; b0:516D LDD <cam_x
        ldx z:cam_x+1
        stx z:rB
        lda z:cam_x
        ; b0:516F CMPD #$1241
        cmp #$12
        bne L56_
        ldx z:rB
        cpx #$41
L56_:
        rol a
        eor #1
        ror a
        ; b0:5173 BCS b0_loc_5178
        bcs b0_loc_5178
        ; b0:5175 COM area_done
        lda a:area_done
        eor #$FF
        sta a:area_done
        sec
b0_loc_5178:
        ; b0:5178 RTS
        rts

; Area ends when cam_x reaches $1308.
area_trig_cam_1308:
        ; b0:5179 LDD <cam_x
        ldx z:cam_x+1
        stx z:rB
        lda z:cam_x
        ; b0:517B CMPD #$1308
        cmp #$13
        bne L57_
        ldx z:rB
        cpx #$08
L57_:
        rol a
        eor #1
        ror a
        ; b0:517F BCS b0_loc_5184
        bcs b0_loc_5184
        ; b0:5181 COM area_done
        lda a:area_done
        eor #$FF
        sta a:area_done
        sec
b0_loc_5184:
        ; b0:5184 RTS
        rts

; Area ends when no enemy is left; area_no is not counted, there is no further wave.
area_trig_enemies_dead_same_wave:
        ; b0:5185 LDA enemy_count
        lda a:enemy_count
        ; b0:5188 BNE b0_loc_5190 ; somebody is still alive
        bne b0_loc_5190
        ; b0:518A COM area_done ; next scroll area
        lda a:area_done
        eor #$FF
        sta a:area_done
        ; b0:518D CLR go_sign_shown ; allows the go sign again; the pair 2/4 never shows it
        stz a:go_sign_shown
        clc
b0_loc_5190:
        ; b0:5190 RTS
        rts

; Area ends when view_x reaches $18DE.
area_trig_view_18DE:
        ; b0:5191 LDD view_x
        ldx a:view_x+1
        stx z:rB
        lda a:view_x
        ; b0:5194 CMPD #$18DE
        cmp #$18
        bne L58_
        ldx z:rB
        cpx #$DE
L58_:
        rol a
        eor #1
        ror a
        ; b0:5198 BCS b0_loc_519D
        bcs b0_loc_519D
        ; b0:519A COM area_done
        lda a:area_done
        eor #$FF
        sta a:area_done
        sec
b0_loc_519D:
        ; b0:519D RTS
        rts

; Area ends when view_x reaches $1A05.
area_trig_view_1A05:
        ; b0:519E LDD view_x
        ldx a:view_x+1
        stx z:rB
        lda a:view_x
        ; b0:51A1 CMPD #$1A05
        cmp #$1A
        bne L59_
        ldx z:rB
        cpx #$05
L59_:
        rol a
        eor #1
        ror a
        ; b0:51A5 BCS b0_loc_51AA
        bcs b0_loc_51AA
        ; b0:51A7 COM area_done
        lda a:area_done
        eor #$FF
        sta a:area_done
        sec
b0_loc_51AA:
        ; b0:51AA RTS
        rts

; Reset the door variables.
door_spawn_init:
        ; b0:5211 CLR door_step
        stz a:door_step
        ; b0:5214 CLR door_timer
        stz a:door_timer
        ; b0:5217 CLR door_enemy_n
        stz a:door_enemy_n
        ; b0:521A CLR door_released_n
        stz a:door_released_n
        ; b0:521D LDA #$80 ; initialised, not finished
        lda #$80
        ; b0:521F STA door_flags
        sta a:door_flags
        ; b0:5222 RTS
        rts

; Every 4 frames write the 3 x 5 tiles of the door into the background map: closed in the steps 0 and 4, open in between.
; The repetition repairs the door after the scrolling code has drawn over it.
door_tiles_draw:
        ; b0:53B0 LEAS <<-7,S
        tay
        tsx
        txa
        sec
        sbc #7
        tax
        txs
        tya
        ; b0:53B2 LDA <frame_count ; 0,S left X, 2,S bottom Y, 4,S map address, 6,S tile number
        lda z:frame_count
        ; b0:53B4 ANDA #$03 ; every fourth frame
        and #$03
        ; b0:53B6 BNE b0_loc_5408 ; not this frame
        beq *+5
        jmp b0_loc_5408
        ; b0:53B8 LDX #door_place_tbl
        ldx #<(door_place_tbl)
        stx z:rX
        ldx #>(door_place_tbl)
        stx z:rX+1
        ; b0:53BB LDA <mission
        lda z:mission
        ; b0:53BD LSLA
        asl a
        ; b0:53BE LDX A,X ; X = door record
        tay
        lda (rX),y
        sta z:rT
        iny
        lda (rX),y
        sta z:rX
        lda z:rT
        sta z:rX+1
        ; b0:53C0 LDD ,X ; left edge of the door
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b0:53C2 STD ,S
        tsx
        sta a:$2101+0,x
        ldy z:rB
        say
        sta a:$2101+1,x
        say
        ; b0:53C4 LDD <<4,X ; bottom edge
        ldy #5
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b0:53C6 STD <<2,S
        tsx
        sta a:$2101+2,x
        ldy z:rB
        say
        sta a:$2101+3,x
        say
        ; b0:53C8 CLR <<6,S
        tsx
        stz a:$2101+6,x
b0_loc_53CA:
        ; b0:53CA LDA <<6,S ; loop over the tiles
        tsx
        lda a:$2101+6,x
        ; b0:53CC LSLA
        asl a
        ; b0:53CD LDY #door_cell_tbl
        ldx #<(door_cell_tbl)
        stx z:rY
        ldx #>(door_cell_tbl)
        stx z:rY+1
        ; b0:53D1 LEAY A,Y ; Y = offsets of the tile
        clx
        tay
        bpl L77_
        dex
L77_:
        clc
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        ; b0:53D3 CLRA
        cla
        ; b0:53D4 LDB ,Y+ ; X offset
        tax
        lda (rY)
        sta z:rB
        sax
        inc z:rY
        bne L78_
        inc z:rY+1
L78_:
        ; b0:53D6 ADDD ,S
        tsx
        tay
        clc
        lda z:rB
        adc a:$2101+1,x
        sta z:rB
        tya
        adc a:$2101+0,x
        ; b0:53D8 TFR D,X
        ldx z:rB
        stx z:rX
        sta z:rX+1
        ; b0:53DA CLRA
        cla
        ; b0:53DB LDB ,Y+ ; Y offset
        tax
        lda (rY)
        sta z:rB
        sax
        inc z:rY
        bne L79_
        inc z:rY+1
L79_:
        ; b0:53DD ADDD <<2,S
        tsx
        tay
        clc
        lda z:rB
        adc a:$2101+3,x
        sta z:rB
        tya
        adc a:$2101+2,x
        ; b0:53DF TFR D,Y
        ldx z:rB
        stx z:rY
        sta z:rY+1
        ; b0:53E1 JSR far_bg_vram_address ; world position X, Y to background map address
        jsr bg_vram_address
        ; b0:53E4 STD <<4,S
        tsx
        sta a:$2101+4,x
        ldy z:rB
        say
        sta a:$2101+5,x
        say
        ; b0:53E6 LDY #door_tiles_tbl ; tile list by mission and step
        ldx #<(door_tiles_tbl)
        stx z:rY
        ldx #>(door_tiles_tbl)
        stx z:rY+1
        ; b0:53EA LDA <mission
        lda z:mission
        ; b0:53EC LSLA
        asl a
        ; b0:53ED LDY A,Y ; list of the mission
        tay
        lda (rY),y
        sta z:rT
        iny
        lda (rY),y
        sta z:rY
        lda z:rT
        sta z:rY+1
        ; b0:53F0 LDA door_step
        lda a:door_step
        ; b0:53F3 LSLA
        asl a
        ; b0:53F4 LDY A,Y ; tiles of the step
        tay
        lda (rY),y
        sta z:rT
        iny
        lda (rY),y
        sta z:rY
        lda z:rT
        sta z:rY+1
        ; b0:53F7 LDA <<6,S ; tile of this cell
        tsx
        lda a:$2101+6,x
        ; b0:53F9 LSLA
        asl a
        ; b0:53FA LDD A,Y
        tay
        lda (rY),y
        tax
        iny
        lda (rY),y
        sta z:rB
        txa
        ; b0:53FC LDX <<4,S
        tsx
        ldy a:$2101+5,x
        sty z:rX
        ldy a:$2101+4,x
        sty z:rX+1
        ; b0:53FE STD ,X ; put it into the map
        jsr bg_putX
        ; b0:5400 INC <<6,S ; next tile
        tsx
        inc a:$2101+6,x
        ; b0:5402 LDA <<6,S
        tsx
        lda a:$2101+6,x
        ; b0:5404 CMPA #$0F ; 15 tiles
        cmp #$0F
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b0:5406 BNE b0_loc_53CA
        beq *+5
        jmp b0_loc_53CA
b0_loc_5408:
        ; b0:5408 LEAS <<7,S
        php
        ply
        sty z:rT
        tay
        tsx
        txa
        clc
        adc #7
        tax
        txs
        tya
        ldy z:rT
        phy
        plp
        ; b0:540A RTS
        rts
