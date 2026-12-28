; CODE0: translated from the arcade code b3:700C - b3:758E

; Once per frame in mission 4: moves and animates the bullets, then the muzzle flash
bullets_update:
        ; b3:700C PSHS U,Y,X,DP,B,A
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ldx z:rB
        phx
        pha
        ; b3:700E LDX #items ; 16 item records
        ldx #<(items)
        stx z:rX
        ldx #>(items)
        stx z:rX+1
        ; b3:7011 LDB #$0F
        ldx #$0F
        stx z:rB
b3_loc_7013:
        ; b3:7013 LDA ,X
        lda (rX)
        ; b3:7015 BPL b3_loc_7027 ; not in use
        bpl b3_loc_7027
        ; b3:7017 LDA <$17,X ; choose by kind
        ldy #23
        lda (rX),y
        ; b3:701A CMPA #$0F ; item kind
        cmp #$0F
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b3:701C BNE b3_loc_7027
        bne b3_loc_7027
        ; b3:701E LBSR bullet_nop ; empty routine
        jsr bullet_nop
        ; b3:7021 LBSR bullet_move ; fly, stop at walls
        jsr far_s_bullet_move
        ; b3:7024 LBSR bullet_animate ; picture, end of the bullet
        jsr far_s_bullet_animate
b3_loc_7027:
        ; b3:7027 LEAX <$21,X
        php
        tay
        clc
        lda z:rX
        adc #33
        sta z:rX
        bcc L393_
        inc z:rX+1
L393_:
        tya
        plp
        ; b3:702A DECB
        dec z:rB
        ; b3:702B BPL b3_loc_7013
        bpl b3_loc_7013
        ; b3:702D LBSR muzzle_flash_update ; record 17, on its own
        jsr muzzle_flash_update
        ; b3:7030 PULS A,B,DP,X,Y,U,PC
        pla
        plx
        stx z:rB
        plx
        stx z:rX+1
        plx
        stx z:rX
        rts

; Empty
bullet_nop:
        ; b3:7032 RTS
        rts

; Muzzle flash: pictures 3-6, 2 frames each, then the record is free
muzzle_flash_update:
        ; b3:712A LDX #aux_effect
        ldx #<(aux_effect)
        stx z:rX
        ldx #>(aux_effect)
        stx z:rX+1
        ; b3:712D LDA ,X
        lda (rX)
        ; b3:712F BPL b3_loc_715D ; not in use
        bpl b3_loc_715D
        ; b3:7131 LDA #$03 ; picture 3 + step
        lda #$03
        ; b3:7133 ADDA <$18,X
        clc
        ldy #24
        adc (rX),y
        ; b3:7136 LDB <<3,X
        tax
        ldy #3
        lda (rX),y
        sta z:rB
        sax
        ; b3:7138 BMI b3_loc_713C ; left
        bmi b3_loc_713C
        ; b3:713A ORA #$80
        ora #$80
b3_loc_713C:
        ; b3:713C STA <<2,X
        ldy #2
        sta (rX),y
        ; b3:713E LBSR far_draw_list_add ; b1:4000, adds the object to the sprite list
        jsr far_draw_list_add
        ; b3:7141 INC <$19,X ; frame counter
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; b3:7144 LDA <$19,X
        ldy #25
        lda (rX),y
        ; b3:7147 CMPA #$02 ; 2 frames per picture
        cmp #$02
        rol a
        eor #1
        ror a
        ; b3:7149 BCS b3_loc_715D
        bcs b3_loc_715D
        ; b3:714B CLR <$19,X
        ldy #25
        cla
        sta (rX),y
        ; b3:714E INC <$18,X ; next picture
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; b3:7151 LDA <$18,X
        ldy #24
        lda (rX),y
        ; b3:7154 CMPA #$04 ; 4 pictures
        cmp #$04
        rol a
        eor #1
        ror a
        ; b3:7156 BCS b3_loc_715D
        bcs b3_loc_715D
        ; b3:7158 CLR <$18,X
        ldy #24
        cla
        sta (rX),y
        ; b3:715B CLR ,X ; record free
        cla
        sta (rX)
        clc
b3_loc_715D:
        ; b3:715D RTS
        rts

; Updates and draws the woman of the ending (record 16) until ending_flags b6 (fade finished).
end_npc_update:
        ; b3:71ED LDX #end_npc
        ldx #<(end_npc)
        stx z:rX
        ldx #>(end_npc)
        stx z:rX+1
        ; b3:71F0 LDA ending_flags
        lda a:ending_flags
        ; b3:71F3 BITA #$40
        bit #$40
        ; b3:71F5 BNE b3_loc_7208 ; screen is black
        bne b3_loc_7208
        ; b3:71F7 ANDA #$80 ; $0B03 b7: scene over, only draw
        and #$80
        ; b3:71F9 BNE b3_loc_7205 ; end of the scene: the last picture stays
        bne b3_loc_7205
        ; b3:71FB LDA ,X
        lda (rX)
        ; b3:71FD BPL b3_loc_7205 ; not created yet
        bpl b3_loc_7205
        ; b3:71FF LBSR end_npc_state_begin
        jsr far_s_end_npc_state_begin
        ; b3:7202 LBSR end_npc_move ; movement for the states 1 and 3
        jsr far_s_end_npc_move
b3_loc_7205:
        ; b3:7205 LBSR end_npc_act
        jsr end_npc_act
b3_loc_7208:
        ; b3:7208 RTS
        rts

; Action of the state in +$1B, then the figure is drawn as object type $1F
end_npc_act:
        ; b3:7279 LDA <$1B,X ; state number
        ldy #27
        lda (rX),y
        ; b3:727C ANDA #$7F
        and #$7F
        ; b3:727E LSLA
        asl a
        ; b3:727F LDY #end_npc_act_tbl
        ldx #<(end_npc_act_tbl)
        stx z:rY
        ldx #>(end_npc_act_tbl)
        stx z:rY+1
        ; b3:7283 JSR [A,Y] ; X = record
        tax
        jsr JT_b3_7283
        ; b3:7285 LDA #$1F ; picture set of the ending
        lda z:rX+1
        cmp #$20
        bcc Qx37285
        rts
Qx37285:
        lda #$1F
        ; b3:7287 STA <<1,X ; b3:73A6 has destroyed X once: writes $2001
        ldy #1
        sta (rX),y
        ; b3:7289 CLR <$16,X ; not held by anybody; $2016 in that frame
        ldy #22
        tax
        cla
        sta (rX),y
        clc
        sax
        ; b3:728C LBSR far_draw_list_add ; list of things to draw; the woman is missing for that one frame
        jsr far_draw_list_add
        ; b3:728F RTS
        rts

; Once per frame while mission 4 is played: the woman at the wall, long before the ending
end_npc_ingame:
        ; b3:74E7 LDA <mission
        lda z:mission
        ; b3:74E9 CMPA #$03
        cmp #$03
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b3:74EB BNE b3_loc_74F3 ; other missions
        bne b3_loc_74F3
        ; b3:74ED LBSR end_npc_appear
        jsr end_npc_appear
        ; b3:74F0 LBSR end_npc_update ; state 0: only draws her
        jsr end_npc_update
b3_loc_74F3:
        ; b3:74F3 RTS
        rts

; Creates her at X $1A38, Y $0078, Z $0130 when cam_x reaches $1900
end_npc_appear:
        ; b3:74F4 LDA ending_flags
        lda a:ending_flags
        ; b3:74F7 ANDA #$C0
        and #$C0
        ; b3:74F9 BNE b3_loc_752A ; scene over
        bne b3_loc_752A
        ; b3:74FB LDX #end_npc
        ldx #<(end_npc)
        stx z:rX
        ldx #>(end_npc)
        stx z:rX+1
        ; b3:74FE LDA ,X
        lda (rX)
        ; b3:7500 BMI b3_loc_752A ; already there
        bmi b3_loc_752A
        ; b3:7502 LDA <mission
        lda z:mission
        ; b3:7504 CMPA #$03
        cmp #$03
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b3:7506 BNE b3_loc_752A ; tested by the caller as well
        bne b3_loc_752A
        ; b3:7508 LDD <cam_x
        ldx z:cam_x+1
        stx z:rB
        lda z:cam_x
        ; b3:750A CMPD #$1900 ; throne room comes into the view
        cmp #$19
        bne L409_
        ldx z:rB
        cpx #$00
L409_:
        rol a
        eor #1
        ror a
        ; b3:750E BCS b3_loc_752A
        bcs b3_loc_752A
        ; b3:7510 LDA ,X
        lda (rX)
        ; b3:7512 ORA #$80 ; active
        ora #$80
        ; b3:7514 STA ,X
        sta (rX)
        ; b3:7516 LDD #$1A38 ; X
        ldx #$38
        stx z:rB
        lda #$1A
        ; b3:7519 STD <<4,X
        ldy #4
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b3:751B LDD #$0078 ; depth
        ldx #$78
        stx z:rB
        lda #$00
        ; b3:751E STD <<6,X
        ldy #6
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b3:7520 LDD #$0130 ; 48 pixels above the floor
        ldx #$30
        stx z:rB
        lda #$01
        ; b3:7523 STD <<8,X
        ldy #8
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b3:7525 LDA #$00 ; state 0: hangs
        lda #$00
        ; b3:7527 STA <$1B,X
        ldy #27
        sta (rX),y
b3_loc_752A:
        ; b3:752A RTS
        rts

; Markers 1P and 2P above the players (records 18 and 19). They are switched on when a player enters (b5:541B)
player_markers_update:
        ; b3:752B LDX #p1_marker
        ldx #<(p1_marker)
        stx z:rX
        ldx #>(p1_marker)
        stx z:rX+1
        ; b3:752E LDY #player1 ; X = marker, Y = player
        ldx #<(player1)
        stx z:rY
        ldx #>(player1)
        stx z:rY+1
        ; b3:7532 LDB #$01 ; B = 1: player 1, 0: player 2
        ldx #$01
        stx z:rB
b3_loc_7534:
        ; b3:7534 LDA ,X
        lda (rX)
        ; b3:7536 BPL b3_loc_753B ; off
        bpl b3_loc_753B
        ; b3:7538 LBSR player_marker_draw ; follow the player and blink
        jsr player_marker_draw
b3_loc_753B:
        ; b3:753B LEAX <$21,X ; record sizes of items and players
        php
        tay
        clc
        lda z:rX
        adc #33
        sta z:rX
        bcc L410_
        inc z:rX+1
L410_:
        tya
        plp
        ; b3:753E LEAY <$5E,Y
        php
        tay
        clc
        lda z:rY
        adc #94
        sta z:rY
        bcc L411_
        inc z:rY+1
L411_:
        tya
        plp
        ; b3:7541 DECB
        dec z:rB
        ; b3:7542 BPL b3_loc_7534
        bpl b3_loc_7534
        ; b3:7544 RTS
        rts

; Marker "1P" (picture $18) or "2P" ($19), 72 pixels above the player; blinks 8 times, 4 frames on and 4 off, and frees itself.
; In: X = marker record, Y = player, B = 1 for player 1
player_marker_draw:
        ; b3:7545 PSHS U,Y,X,DP,B,A
        ldx z:rB
        phx
        ; b3:7547 LDA #$18
        lda #$18
        ; b3:7549 CMPB #$01 ; B = 1: first record
        ldx z:rB
        cpx #$01
        ; b3:754B BEQ b3_loc_754F
        beq b3_loc_754F
        ; b3:754D ADDA #$01 ; player 2
        clc
        adc #$01
b3_loc_754F:
        ; b3:754F STA <<2,X
        ldy #2
        sta (rX),y
        ; b3:7551 LDA <$18,X ; odd steps: dark
        ldy #24
        lda (rX),y
        ; b3:7554 ANDA #$01
        and #$01
        ; b3:7556 BEQ b3_loc_755C
        beq b3_loc_755C
        ; b3:7558 LDA #$7F ; no picture
        lda #$7F
        ; b3:755A STA <<2,X
        ldy #2
        sta (rX),y
b3_loc_755C:
        ; b3:755C LDA #$1F ; picture set of the ending, holds the markers as well
        lda #$1F
        ; b3:755E STA <<1,X
        ldy #1
        sta (rX),y
        ; b3:7560 LDD <<4,Y ; follows the player
        ldy #5
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        ; b3:7562 STD <<4,X
        ldy #4
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b3:7564 LDD <<6,Y
        ldy #7
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        ; b3:7566 STD <<6,X
        ldy #6
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b3:7568 LDD <<8,Y ; $48 above his feet
        ldy #9
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        ; b3:756A ADDD #$0048
        tax
        clc
        lda z:rB
        adc #$48
        sta z:rB
        txa
        adc #$00
        ; b3:756D STD <<8,X
        ldy #8
        sta (rX),y
        tax
        lda z:rB
        iny
        sta (rX),y
        sax
        ; b3:756F LBSR far_draw_list_add
        jsr far_draw_list_add
        ; b3:7572 INC <$19,X ; frame counter
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; b3:7575 LDA <$19,X
        ldy #25
        lda (rX),y
        ; b3:7578 CMPA #$04 ; 4 frames per step
        cmp #$04
        rol a
        eor #1
        ror a
        ; b3:757A BCS b3_loc_758E
        bcs b3_loc_758E
        ; b3:757C CLR <$19,X
        ldy #25
        cla
        sta (rX),y
        ; b3:757F INC <$18,X ; next step
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; b3:7582 LDA <$18,X
        ldy #24
        lda (rX),y
        ; b3:7585 CMPA #$10 ; 16 steps
        cmp #$10
        rol a
        eor #1
        ror a
        ; b3:7587 BCS b3_loc_758E
        bcs b3_loc_758E
        ; b3:7589 CLR <$18,X
        ldy #24
        cla
        sta (rX),y
        ; b3:758C CLR ,X ; marker off
        cla
        sta (rX)
        clc
b3_loc_758E:
        ; b3:758E PULS A,B,DP,X,Y,U,PC
        plx
        stx z:rB
        rts
