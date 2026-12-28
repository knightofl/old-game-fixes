; CODE5: translated from the arcade code 8048 - 8EF5

cf_8048:
        ; 8048 JSR bank3_or ; bank 3 holds the high score code
        jsr bank3_or
        ; 804B JSR b3_hiscore_init ; copy the default high score table to $0E73 and set the high score
        jsr hiscore_init
        ; 804E JSR bank0_select
        jsr far_s_bank0_select
        ; 8051 ANDCC #$AF ; enable IRQ and FIRQ
        ; 8053 JMP attract_start
        bra attract_start

; Attract mode, entered after reset, after the demo and after the end of a game without credits. Shows the title page with a blinking
; INSERT COIN, then falls into game_start with in_game = 0: the demo. Left only by the coin interrupt (coin_poll).
attract_start:
        ; 80BA LDA #$FF ; sound command $FF: stop the music
        lda #$FF
        ; 80BC STA IO_SOUNDLATCH
        jsr snd_cmd
        ; 80BF LDB #$FF
        ldx #$FF
        stx z:rB
loc_80C1:
        ; 80C1 DECB  ; short delay between the two sound commands
        dec z:rB
        ; 80C2 BNE loc_80C1
        bne loc_80C1
        ; 80C4 LDA #$FE ; sound command $FE: stop the effects; the latch holds one command, so give the sound CPU time in between
        lda #$FE
        ; 80C6 STA IO_SOUNDLATCH
        jsr snd_cmd
        ; 80C9 LDX <hiscore ; keep the high score and the bank shadow over the RAM clear
        ldx z:hiscore+1
        stx z:rX
        ldx z:hiscore
        stx z:rX+1
        ; 80CB LDA <hiscore_low ; third byte of the high score
        lda z:hiscore_low
        ; 80CD LDB <bank_shadow
        ldx z:bank_shadow
        stx z:rB
        ; 80CF PSHS X,B,A
        ; 80D1 JSR far_clear_zp_tail ; all variables 0; the high score table at $0E73 is kept
        jsr far_n_clear_zp_tail
        ; 80D4 PULS A,B,X
        ; 80D6 STX <hiscore
        ldx z:rX
        stx z:hiscore+1
        ldx z:rX+1
        stx z:hiscore
        ; 80D8 STA <hiscore_low
        sta z:hiscore_low
        ; 80DA STB <bank_shadow
        ldx z:rB
        stx z:bank_shadow
        ; 80DC LDA #$01 ; sound 1 = the music of title and demo
        lda #$01
        ; 80DE JSR far_sound_play ; sound 1 (silent in attract mode when the demo sound switch is off)
        jsr sound_play
        ; 80E1 CLR <in_game ; 0 = attract mode: demo input, no score, no name entry
        stz z:in_game
        ; 80E3 CLR <player_mask
        stz z:player_mask
        ; 80E5 CLR p1_status ; status 0: both players in the game
        stz a:p1_status
        ; 80E8 CLR p2_status
        stz a:p2_status
        clc
        ; 80EB JSR far_flip_screen_set
        jsr flip_screen_set
        ; 80EE JSR far_clear_bg_vram
        jsr far_n_clear_bg_vram
        ; 80F1 JSR far_clear_sprites
        jsr far_n_clear_sprites
        ; 80F4 JSR far_clear_fg_vram
        jsr far_n_clear_fg_vram
        ; 80F7 CLR <mission ; the title uses the palettes of mission 1
        stz z:mission
        ; 80F9 CLR <area_no
        stz z:area_no
        ; 80FB CLR <section
        stz z:section
        clc
        ; 80FD JSR far_palette_sets_init
        jsr far_n_palette_sets_init
        ; 8100 JSR far_palette_sets_load
        jsr far_n_palette_sets_load
        ; 8103 JSR far_title_sequence ; title logo animation
        jsr title_sequence
        ; 8106 LDA #$06 ; message 6: copyright line
        lda #$06
        ; 8108 JSR far_text_print_feb0 ; message 6: 1987 TAITO CORPORATION
        jsr far_s_far_text_print
        ; 810B LDA #$0A ; blink 10 times
        lda #$0A
        ; 810D STA stage_end_phase
        sta a:stage_end_phase
loc_8110:
        ; 8110 LDA #$07 ; one blink = $18 + 8 frames
        lda #$07
        ; 8112 JSR far_text_print_feb0 ; message 7: INSERT COIN
        jsr far_s_far_text_print
        ; 8115 LDA #$18
        lda #$18
        ; 8117 JSR delay_frames
        jsr delay_frames
        ; 811A LDA #$87 ; $80 + message = print spaces over it
        lda #$87
        ; 811C JSR far_text_print_feb0 ; erase message 7
        jsr far_s_far_text_print
        ; 811F LDA #$08
        lda #$08
        ; 8121 JSR delay_frames ; the text is off for 8 frames
        jsr delay_frames
        ; 8124 DEC stage_end_phase
        dec a:stage_end_phase
        ; 8127 BNE loc_8110
        bne loc_8110
        ; 8129 LDA #$FF ; keep the page for 288 more frames
        lda #$FF
        ; 812B JSR delay_frames
        jsr delay_frames
        ; 812E LDA #$20
        lda #$20
        ; 8130 JSR delay_frames
        jsr delay_frames
        ; 8133 JSR far_clear_bg_vram
        jsr far_n_clear_bg_vram
        ; 8136 JSR far_clear_fg_vram
        jsr far_n_clear_fg_vram
        ; 8139 JSR far_clear_sprites
        jsr far_n_clear_sprites
        ; 813C LDA #$01 ; one frame for the empty page
        lda #$01
        ; 813E JSR delay_frames
        jsr delay_frames
        ; 8141 LBRA game_start ; start the demo game
        jmp far_s_game_start

; Read the number of spare lives from DSW1 b7-b6. In: tmp0 = 0 player 1, 1 player 2, 2 both.
; Out: tmp0 = lives of player 1, tmp1 = lives of player 2, only the wanted ones; A = the value; X kept.
lives_from_dsw:
        ; 825B LDB IO_DSW1
        ldx a:io_dsw1
        stx z:rB
        ; 825E COMB  ; switches are active low; the two top bits go through the carry to b1-b0
        lda z:rB
        eor #$FF
        sta z:rB
        ; 825F LSLB
        asl z:rB
        ; 8260 ROLB
        rol z:rB
        ; 8261 ROLB
        rol z:rB
        ; 8262 ANDB #$03
        lda z:rB
        and #$03
        sta z:rB
        ; 8264 PSHS X
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ; 8266 LDX #lives_tbl
        ldx #<(lives_tbl)
        stx z:rX
        ldx #>(lives_tbl)
        stx z:rX+1
        ; 8269 LDA B,X
        ldy z:rB
        lda (rX),y
        ; 826B LDB <tmp0
        ldx z:tmp0
        stx z:rB
        ; 826D BITB #$01 ; 1: only the second result
        tax
        lda z:rB
        and #$01
        sax
        ; 826F BNE loc_8277
        bne loc_8277
        ; 8271 STA <tmp0 ; player 1
        sta z:tmp0
        ; 8273 BITB #$02 ; 2: store it for player 2 as well
        tax
        lda z:rB
        and #$02
        sax
        ; 8275 BEQ loc_8279
        beq loc_8279
loc_8277:
        ; 8277 STA <tmp1 ; player 2
        sta z:tmp1
loc_8279:
        ; 8279 PULS X,PC
        plx
        stx z:rX+1
        plx
        stx z:rX
        rts

; Mission 4 with one player left: high score name entry during the ending, for the player whose status has b5 (set by final_duel_check).
ending_name_entry:
        ; 86D8 LDA <mission
        lda z:mission
        ; 86DA CMPA #$03
        cmp #$03
        ; 86DC BNE loc_8704
        bne loc_8704
        ; 86DE LDA <player_mask ; two players left: the duel comes first
        lda z:player_mask
        ; 86E0 ANDA #$03
        and #$03
        ; 86E2 CMPA #$03
        cmp #$03
        ; 86E4 BEQ loc_8704
        beq loc_8704
        ; 86E6 LDX #player1
        ldx #<(player1)
        stx z:rX
        ldx #>(player1)
        stx z:rX+1
        ; 86E9 CLR <cur_player ; the entry reads the controls of cur_player
        stz z:cur_player
        clc
        ; 86EB LDA <$4C,X
        ldy #76
        lda (rX),y
        ; 86EE BITA #$20 ; status b5 = name entry pending
        bit #$20
        ; 86F0 BEQ loc_86F5
        beq loc_86F5
        ; 86F2 JSR far_name_entry_update ; the winner may enter his name if his score is good enough
        jsr far_s_far_name_entry_update
loc_86F5:
        ; 86F5 LEAX <$5E,X ; the same for player 2
        php
        tay
        clc
        lda z:rX
        adc #94
        sta z:rX
        bcc L719_
        inc z:rX+1
L719_:
        tya
        plp
        ; 86F8 INC <cur_player
        inc z:cur_player
        ; 86FA LDA <$4C,X
        ldy #76
        lda (rX),y
        ; 86FD BITA #$20
        bit #$20
        ; 86FF BEQ loc_8704
        beq loc_8704
        ; 8701 JSR far_name_entry_update ; the same for player 2
        jsr far_s_far_name_entry_update
loc_8704:
        ; 8704 RTS
        rts

; Blink CONTINUE (messages $21 and $22 at the scores of players 1 and 2) and show the credits. Called once per frame.
continue_blink:
        ; 8933 LEAS <<-2,S
        phx
        phx
        ; 8935 INC start_blink_timer
        inc a:start_blink_timer
        ; 8938 LDA start_blink_timer
        lda a:start_blink_timer
        ; 893B LDY #blink_time_tbl
        ldx #<(blink_time_tbl)
        stx z:rY
        ldx #>(blink_time_tbl)
        stx z:rY+1
        ; 893F LDB start_blink_phase ; b0: 0 = text on
        ldx a:start_blink_phase
        stx z:rB
        ; 8942 ANDB #$01
        tax
        lda z:rB
        and #$01
        sta z:rB
        sax
        ; 8944 CMPA B,Y
        ldy z:rB
        cmp (rY),y
        rol a
        eor #1
        ror a
        ; 8946 BCS loc_8974 ; phase not over
        bcs loc_8974
        ; 8948 LDA #$21 ; text was off: print
        lda #$21
        ; 894A STA ,S
        tsx
        sta a:$2101+0,x
        ; 894C LDA #$22
        lda #$22
        ; 894E STA <<1,S
        tsx
        sta a:$2101+1,x
        ; 8950 TSTB  ; 1 = the text was off
        ldx z:rB
        ; 8951 BNE loc_895B
        bne loc_895B
        ; 8953 LDA #$A1 ; text was on: erase ($80 + message)
        lda #$A1
        ; 8955 STA ,S
        tsx
        sta a:$2101+0,x
        ; 8957 LDA #$A2
        lda #$A2
        ; 8959 STA <<1,S
        tsx
        sta a:$2101+1,x
loc_895B:
        ; 895B CLR start_blink_timer
        stz a:start_blink_timer
        clc
        ; 895E LDA start_blink_phase ; other phase
        lda a:start_blink_phase
        ; 8961 EORA #$01
        eor #$01
        ; 8963 STA start_blink_phase
        sta a:start_blink_phase
        ; 8966 LDA ,S ; S+0 = message for player 1
        tsx
        lda a:$2101+0,x
        ; 8968 JSR far_text_print_feb0
        jsr far_s_far_text_print
        ; 896B TST <player_mask ; two player game
        ldx z:player_mask
        ; 896D BPL loc_8974
        bpl loc_8974
        ; 896F LDA <<1,S ; S+1 = message for player 2
        tsx
        lda a:$2101+1,x
        ; 8971 JSR far_text_print_feb0
        jsr far_s_far_text_print
loc_8974:
        ; 8974 LDA #$04 ; number field 4 = credits
        lda #$04
        ; 8976 JSR far_print_number_feb3
        jsr far_s_far_print_number_fc78
        ; 8979 LEAS <<2,S
        plx
        plx
        ; 897B RTS
        rts

; After a step: fall when there is no ground, or start to climb when a ladder, wall or fence was touched. In: X, collision result.
walk_check_edge:
        ; 8D79 LDA col_floor ; low nibble = touches something to climb, high nibble = stands on ground
        lda a:col_floor
        ; 8D7C BITA #$0F ; nothing to climb
        bit #$0F
        ; 8D7E BNE loc_8D92
        bne loc_8D92
        ; 8D80 ANDA #$F0
        and #$F0
        ; 8D82 BNE loc_8DF4 ; ground
        beq *+5
        jmp loc_8DF4
        ; 8D84 LDA col_floor2
        lda a:col_floor2
        ; 8D87 ANDA #$F0
        and #$F0
        ; 8D89 BNE loc_8DF4
        beq *+5
        jmp loc_8DF4
        ; 8D8B LDA #$11 ; state $11: falls
        lda #$11
        ; 8D8D STA <$1B,X
        ldy #27
        sta (rX),y
        ; 8D90 BRA loc_8DF4
        jmp loc_8DF4
loc_8D92:
        ; 8D92 LDD <cam_x
        ldx z:cam_x+1
        stx z:rB
        lda z:cam_x
        ; 8D94 ADDD #$00C0 ; not at the right border
        tax
        clc
        lda z:rB
        adc #$C0
        sta z:rB
        txa
        adc #$00
        ; 8D97 CMPD col_out_x
        cmp a:col_out_x
        bne L732_
        ldx z:rB
        cpx a:col_out_x+1
L732_:
        rol a
        eor #1
        ror a
        ; 8D9B BCS loc_8DF4
        bcc *+5
        jmp loc_8DF4
        ; 8D9D LDA <$21,X ; both hands must be free enough: nothing, knife, bat, dynamite, whip; not drum, box, rock
        ldy #33
        lda (rX),y
        ; 8DA0 CMPA #$03
        cmp #$03
        ; 8DA2 BCS loc_8DAC
        bcc loc_8DAC
        ; 8DA4 CMPA #$04
        cmp #$04
        ; 8DA6 BEQ loc_8DAC ; dynamite
        beq loc_8DAC
        ; 8DA8 CMPA #$07
        cmp #$07
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; 8DAA BNE loc_8DF4 ; whip = 7, all others are too heavy
        beq *+5
        jmp loc_8DF4
loc_8DAC:
        ; 8DAC LDA <$32,X
        ldy #50
        lda (rX),y
        ; 8DAF ANDA #$BF ; b6 off: not surface $0F
        and #$BF
        ; 8DB1 STA <$32,X
        ldy #50
        sta (rX),y
        ; 8DB4 LDA <$31,X
        ldy #49
        lda (rX),y
        ; 8DB7 ANDA #$FB ; clears b2, which nobody uses; b3 may be left from a fall off a ladder and forbids sideways climbing then (see bugs/f80.md)
        and #$FB
        ; 8DB9 ORA #$10 ; $31 b4 = climbing
        ora #$10
        ; 8DBB LDB col_surface ; kind of the climbable cell: 1 and $0F are ladders, 2 and 3 fences
        ldx a:col_surface
        stx z:rB
        ; 8DBE CMPB #$01
        ldx z:rB
        cpx #$01
        ; 8DC0 BEQ loc_8DCE
        beq loc_8DCE
        ; 8DC2 CMPB #$0F
        ldx z:rB
        cpx #$0F
        ; 8DC4 BNE loc_8DD0
        bne loc_8DD0
        ; 8DC6 LDB <$32,X
        tax
        ldy #50
        lda (rX),y
        sta z:rB
        sax
        ; 8DC9 ORB #$40 ; $32 b6 marks surface $0F
        tax
        lda z:rB
        ora #$40
        sta z:rB
        sax
        ; 8DCB STB <$32,X
        tax
        lda z:rB
        ldy #50
        sta (rX),y
        sax
loc_8DCE:
        ; 8DCE ORA #$08 ; b3 = ladder: up and down only
        ora #$08
loc_8DD0:
        ; 8DD0 STA <$31,X
        ldy #49
        sta (rX),y
        ; 8DD3 LDA #$02 ; substate 2: climb up
        lda #$02
        ; 8DD5 STA <$37,X
        ldy #55
        sta (rX),y
        ; 8DD8 LDA <$50,X
        ldy #80
        lda (rX),y
        ; 8DDB CMPA #$04 ; directions 4-6 = down
        cmp #$04
        rol a
        eor #1
        ror a
        ; 8DDD BCS loc_8DF4
        bcs loc_8DF4
        ; 8DDF CMPA #$07
        cmp #$07
        rol a
        eor #1
        ror a
        ; 8DE1 BCC loc_8DF4
        bcc loc_8DF4
        ; 8DE3 LDD <<8,X ; he walks towards the viewer over the upper end of the ladder
        ldy #9
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; 8DE5 ADDD #$FFE8 ; step down by $18
        tax
        clc
        lda z:rB
        adc #$E8
        sta z:rB
        txa
        adc #$FF
        ; 8DE8 STD <<8,X
        ldy #8
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; 8DEA LDA #$04 ; climbing pose set
        lda #$04
        ; 8DEC STA <$18,X
        ldy #24
        sta (rX),y
        ; 8DEF LDA #$03 ; substate 3: climb down
        lda #$03
        ; 8DF1 STA <$37,X
        ldy #55
        sta (rX),y
loc_8DF4:
        ; 8DF4 RTS
        rts

; Collect button presses for 3 passes, so that two buttons need not be exact, then choose the attack by buttons, weapon, target and
; direction. In: X. Out: state 7 with attack number +$1E and variant +$1D, or nothing. A press shorter than the 3 passes is lost.
attack_buttons:
        ; 8E60 PSHS U,Y,X,DP,B,A
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; 8E62 LEAS <<-1,S
        phx
        ; 8E64 LDA <$40,X
        ldy #64
        lda (rX),y
        ; 8E67 ORA <$51,X ; $51 = buttons pressed so far
        ldy #81
        ora (rX),y
        ; 8E6A STA <$51,X
        ldy #81
        sta (rX),y
        ; 8E6D INC <$53,X ; passes since the last decision; runs without a press too
        ldy #83
        lda (rX),y
        inc a
        sta (rX),y
        ; 8E70 LDA <$53,X
        ldy #83
        lda (rX),y
        ; 8E73 CMPA #$03 ; $53 = calls
        cmp #$03
        ; 8E75 LBCS loc_8ED9
        bcs *+5
        jmp loc_8ED9
        ; 8E79 CLR <$53,X ; decide now, start a new period
        ldy #83
        cla
        sta (rX),y
        ; 8E7C LDA <$51,X ; nothing pressed
        ldy #81
        lda (rX),y
        ; 8E7F LBEQ loc_8ED3
        bne *+5
        jmp loc_8ED3
        ; 8E83 CMPA #$07 ; all three buttons together do nothing
        cmp #$07
        ; 8E85 LBEQ loc_8ED3
        bne *+5
        jmp loc_8ED3
        ; 8E89 TFR A,B
        sta z:rB
        ; 8E8B LSLA  ; from b2-b0 to the places of +$43
        asl a
        ; 8E8C LSLA
        asl a
        ; 8E8D LSLA
        asl a
        ; 8E8E LSLA
        asl a
        ; 8E8F CMPA <$43,X ; all of them still held, and no other
        ldy #67
        cmp (rX),y
        ; 8E92 LBNE loc_8ED3
        beq *+5
        jmp loc_8ED3
        ; 8E96 DECB  ; combination 1-6 to 0-5
        dec z:rB
        ; 8E97 LDY #attack_tbls
        ldx #<(attack_tbls)
        stx z:rY
        ldx #>(attack_tbls)
        stx z:rY+1
        ; 8E9B LDA <$21,X ; table by weapon code (0-7, there is no range check)
        ldy #33
        lda (rX),y
        ; 8E9E LSLA
        asl a
        ; 8E9F LDY A,Y ; table of the weapon
        tay
        lda (rY),y
        sta z:rT
        iny
        lda (rY),y
        sta z:rY
        lda z:rT
        sta z:rY+1
        ; 8EA2 LSLB  ; 4 bytes per combination
        asl z:rB
        ; 8EA3 LSLB
        asl z:rB
        ; 8EA4 LEAY B,Y
        lda z:rB
        clx
        tay
        bpl L733_
        dex
L733_:
        clc
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        ; 8EA6 JSR attack_target_offset ; + $18 for a stunned target
        jsr attack_target_offset
        ; 8EA9 LEAY B,Y ; second half of the table
        lda z:rB
        clx
        tay
        bpl L734_
        dex
L734_:
        clc
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        ; 8EAB LDA <$50,X ; no direction, up and down use the first column, the others the second
        ldy #80
        lda (rX),y
        ; 8EAE BEQ loc_8EBA ; no direction
        beq loc_8EBA
        ; 8EB0 CMPA #$01
        cmp #$01
        ; 8EB2 BEQ loc_8EBA ; up
        beq loc_8EBA
        ; 8EB4 CMPA #$05
        cmp #$05
        ; 8EB6 BEQ loc_8EBA ; down
        beq loc_8EBA
        ; 8EB8 LEAY <<1,Y ; sideways: second column
        inc z:rY
        bne L735_
        inc z:rY+1
L735_:
loc_8EBA:
        ; 8EBA LDA ,Y
        lda (rY)
        ; 8EBC STA <$1E,X ; attack number
        ldy #30
        sta (rX),y
        ; 8EBF LDB <<2,Y ; attack variant
        tax
        ldy #2
        lda (rY),y
        sta z:rB
        sax
        ; 8EC1 STB <$1D,X
        tax
        lda z:rB
        ldy #29
        sta (rX),y
        sax
        ; 8EC4 CMPA #$FF ; no attack for this combination
        cmp #$FF
        ; 8EC6 BEQ loc_8ED3
        beq loc_8ED3
        ; 8EC8 LDA #$07 ; state 7: attack
        lda #$07
        ; 8ECA STA <$1B,X
        ldy #27
        sta (rX),y
        ; 8ECD CLR <$19,X
        ldy #25
        cla
        sta (rX),y
        ; 8ED0 CLR <$18,X
        ldy #24
        cla
        sta (rX),y
loc_8ED3:
        ; 8ED3 CLR <$51,X ; forget the presses
        ldy #81
        cla
        sta (rX),y
        ; 8ED6 CLR <$53,X
        ldy #83
        cla
        sta (rX),y
loc_8ED9:
        ; 8ED9 LEAS <<1,S
        plx
        ; 8EDB PULS A,B,DP,X,Y,U,PC
        plx
        stx z:rU+1
        plx
        stx z:rU
        rts

; Offset into the attack table. In: X. Out: B = $18 when the nearest enemy (+$3C) is dazed (state 3), else 0. U = that enemy. No test of the distance.
attack_target_offset:
        ; 8EDD PSHS Y
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ; 8EDF CLRB
        stz z:rB
        ; 8EE0 LDU <$3C,X
        ldy #60
        lda (rX),y
        sta z:rU+1
        iny
        lda (rX),y
        sta z:rU
        tay
        lda z:rU
        ora z:rU+1
        say
        ; 8EE3 BEQ loc_8EF5 ; no target
        beq loc_8EF5
        ; 8EE5 LDA <$1B,U
        ldy #27
        lda (rU),y
        ; 8EE8 ANDA #$3F
        and #$3F
        ; 8EEA CMPA #$04 ; states above 3 count as 0
        cmp #$04
        ; 8EEC BCS loc_8EEF ; states 0-3 are looked up
        bcc loc_8EEF
        ; 8EEE CLRA
        cla
loc_8EEF:
        ; 8EEF LDY #attack_offset_tbl
        ldx #<(attack_offset_tbl)
        stx z:rY
        ldx #>(attack_offset_tbl)
        stx z:rY+1
        ; 8EF3 LDB A,Y
        tay
        lda (rY),y
        sta z:rB
loc_8EF5:
        ; 8EF5 PULS Y,PC
        plx
        stx z:rY+1
        plx
        stx z:rY
        rts
