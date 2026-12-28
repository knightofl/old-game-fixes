; CODE0: translated from the arcade code b5:68D0 - b5:6E55

; Remove enemy X in play (+0 b7 and b6) when its picture position Y+Z is more than $40 below the lower edge of the view (cam_y).
; Nothing happens while the stage end sequence runs. Called for every active enemy in every pass ($BA77). In: X. Changes D, Y.
enemy_remove_far:
        ; b5:68D0 LEAS <<-4,S ; word on the stack = Y+Z, height in the picture
        phx
        phx
        phx
        phx
        ; b5:68D2 LDA stage_end_phase ; stage end sequence runs: leave them alone
        lda a:stage_end_phase
        ; b5:68D5 BNE b5_loc_6942
        beq *+5
        jmp b5_loc_6942
        ; b5:68D7 LDA ,X ; only enemies in play
        lda (rX)
        ; b5:68D9 ANDA #$C0
        and #$C0
        ; b5:68DB CMPA #$C0
        cmp #$C0
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:68DD BNE b5_loc_6942
        beq *+5
        jmp b5_loc_6942
        ; b5:68DF LDD <<6,X ; depth + height = place in the picture, counted upwards
        ldy #7
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b5:68E1 ADDD <<8,X
        tax
        clc
        lda z:rB
        ldy #9
        adc (rX),y
        sta z:rB
        txa
        dey
        adc (rX),y
        ; b5:68E3 STD ,S
        tsx
        sta a:$2101+0,x
        ldy z:rB
        say
        sta a:$2101+1,x
        say
        ; b5:68E5 LDD <cam_y ; $80 above the upper edge of the view (256 lines)
        ldx z:cam_y+1
        stx z:rB
        lda z:cam_y
        ; b5:68E7 ADDD #$0180
        tax
        clc
        lda z:rB
        adc #$80
        sta z:rB
        txa
        adc #$01
        ; b5:68EA CMPD ,S
        tsx
        cmp a:$2101+0,x
        bne L654_
        tay
        lda z:rB
        cmp a:$2101+1,x
        say
L654_:
        rol a
        eor #1
        ror a
        ; b5:68ED BCS b5_loc_6905 ; higher than that: ends without any effect, see $6905
        bcs b5_loc_6905
        ; b5:68EF LDD ,S ; Y+Z + $40
        tsx
        ldy a:$2101+1,x
        sty z:rB
        lda a:$2101+0,x
        ; b5:68F1 ADDD #$0040
        tax
        clc
        lda z:rB
        adc #$40
        sta z:rB
        txa
        adc #$00
        ; b5:68F4 CMPA #$FF ; slightly negative: below the edge as well
        cmp #$FF
        ; b5:68F6 BEQ b5_loc_690E
        beq b5_loc_690E
        ; b5:68F8 CMPD <cam_y ; below cam_y - $40: remove
        cmp z:cam_y
        bne L655_
        ldx z:rB
        cpx z:cam_y+1
L655_:
        rol a
        eor #1
        ror a
        ; b5:68FB BCS b5_loc_690E
        bcs b5_loc_690E
        ; b5:68FD LDA ,X ; sets b6, which is set already
        lda (rX)
        ; b5:68FF ORA #$40
        ora #$40
        ; b5:6901 STA ,X
        sta (rX)
        ; b5:6903 BRA b5_loc_6942
        bra b5_loc_6942
b5_loc_6905:
        ; b5:6905 LDA <$15,X ; rare: far above the picture. Both branches leave: the test of b6 (in the air) has no effect
        ldy #21
        lda (rX),y
        ; b5:6908 BITA #$40
        bit #$40
        ; b5:690A BNE b5_loc_6942
        bne b5_loc_6942
        ; b5:690C BRA b5_loc_6942
        bra b5_loc_6942
b5_loc_690E:
        ; b5:690E CLR ,X ; free the record
        cla
        sta (rX)
        clc
        ; b5:6910 TST <$17,X ; b7 of +$17 = final enemy: report it in b7 of stage_flags
        ldy #23
        lda (rX),y
        ; b5:6913 BPL b5_loc_691D
        bpl b5_loc_691D

; Never run: the final enemies do not fall out of the picture this way
        ; b5:6915 LDA stage_flags
        lda a:stage_flags
        ; b5:6918 ORA #$80
        ora #$80
        ; b5:691A STA stage_flags
        sta a:stage_flags
b5_loc_691D:
        ; b5:691D DEC enemy_count ; one enemy less
        dec a:enemy_count
        ; b5:6920 LDA <$45,X ; counted for the zone limit as well (b0:60AA)
        ldy #69
        lda (rX),y
        ; b5:6923 BEQ b5_loc_6928
        beq b5_loc_6928
        ; b5:6925 DEC enemy_flag45_n
        dec a:enemy_flag45_n
b5_loc_6928:
        ; b5:6928 LDA <$21,X ; carries nothing
        ldy #33
        lda (rX),y
        ; b5:692B BEQ b5_loc_6942
        beq b5_loc_6942
        ; b5:692D LDY <$41,X ; Y = carried item; it goes with the enemy
        tax
        ldy #65
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        sax
        ; b5:6931 CLR ,Y ; free the item record; its kind is not counted off here, unlike $6EAB
        tax
        cla
        sta (rY)
        sax
        ; b5:6933 CLR <$16,Y
        ldy #22
        tax
        cla
        sta (rY),y
        sax
        ; b5:6936 CLR <$1F,Y ; no holder
        ldy #31
        tax
        cla
        sta (rY),y
        sax
        ; b5:6939 CLR <$20,Y
        ldy #32
        tax
        cla
        sta (rY),y
        sax
        ; b5:693C CLR <$21,X
        ldy #33
        tax
        cla
        sta (rX),y
        sax
        ; b5:693F CLR <$42,X ; clears only the low byte of the pointer +$41; harmless, +$21 is 0
        ldy #66
        tax
        cla
        sta (rX),y
        clc
        sax
b5_loc_6942:
        ; b5:6942 LEAS <<4,S
        plx
        plx
        plx
        plx
        ; b5:6944 RTS
        rts

; Enemy X that carries a knife or dynamite (item kind 6 or 5, +$21 = 1 or 4): start its throw attack when the target is in line,
; $30-$DF away and looks at the enemy. Not while another item of the kind lies around. After the state routine in every enemy update.
enemy_throw_item:
        ; b5:6945 LDA <$21,X ; code of the thing it carries
        ldy #33
        lda (rX),y
        ; b5:6948 CMPA #$01 ; 1 = knife
        cmp #$01
        ; b5:694A BNE b5_loc_6955
        bne b5_loc_6955
        ; b5:694C LDA item6_free_n ; only while no other item of this kind lies around
        lda a:item6_free_n
        ; b5:694F CMPA #$01
        cmp #$01
        rol a
        eor #1
        ror a
        ; b5:6951 BCC b5_loc_69BF
        bcs *+5
        jmp b5_loc_69BF
        ; b5:6953 BCS b5_loc_6960 ; always, the compare has set C
        bcs b5_loc_6960
b5_loc_6955:
        ; b5:6955 CMPA #$04 ; 4 = dynamite
        cmp #$04
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:6957 BNE b5_loc_69BF
        beq *+5
        jmp b5_loc_69BF
        ; b5:6959 LDA item5_free_n ; only while no other one lies around
        lda a:item5_free_n
        ; b5:695C CMPA #$01
        cmp #$01
        rol a
        eor #1
        ror a
        ; b5:695E BCC b5_loc_69BF
        bcs *+5
        jmp b5_loc_69BF
b5_loc_6960:
        ; b5:6960 LDA <$1B,X ; state
        ldy #27
        lda (rX),y
        ; b5:6963 ANDA #$3F
        and #$3F
        ; b5:6965 CMPA #$00 ; free to act
        cmp #$00
        ; b5:6967 BEQ b5_loc_6978
        beq b5_loc_6978
        ; b5:6969 CMPA #$10 ; $10 = waits at its entrance (b1:4B7B)
        cmp #$10
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:696B BNE b5_loc_69BF
        beq *+5
        jmp b5_loc_69BF
        ; b5:696D LDA <$4B,X ; entrances 4 and 6 only: it throws from up there
        ldy #75
        lda (rX),y
        ; b5:6970 CMPA #$04
        cmp #$04
        ; b5:6972 BEQ b5_loc_6978
        beq b5_loc_6978
        ; b5:6974 CMPA #$06
        cmp #$06
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:6976 BNE b5_loc_69BF
        beq *+5
        jmp b5_loc_69BF
b5_loc_6978:
        ; b5:6978 LDA target_dy ; distance in depth
        lda a:target_dy
        ; b5:697B CMPA #$08 ; not in the same depth
        cmp #$08
        rol a
        eor #1
        ror a
        ; b5:697D BCC b5_loc_69BF
        bcs *+5
        jmp b5_loc_69BF
        ; b5:697F LDA target_dx ; distance across
        lda a:target_dx
        ; b5:6982 CMPA #$E0 ; too far
        cmp #$E0
        rol a
        eor #1
        ror a
        ; b5:6984 BCC b5_loc_69BF
        bcc b5_loc_69BF
        ; b5:6986 CMPA #$30 ; too close for a throw
        cmp #$30
        ; b5:6988 BCS enemy_too_close_to_throw
        bcc enemy_too_close_to_throw
        ; b5:698A JSR far_target_faces_enemy ; Z = 1: the target looks at this enemy; it does not throw at a back
        php
        say
        pla
        eor #1
        pha
        say
        plp
        jsr far_target_faces_enemy
        ; b5:698D BNE b5_loc_69BF
        bne b5_loc_69BF
        ; b5:698F LDY #enemy_throw_attacks
        ldx #<(enemy_throw_attacks)
        stx z:rY
        ldx #>(enemy_throw_attacks)
        stx z:rY+1
        ; b5:6993 LDA <$1B,X ; always false: state 0 or $10 at this point
        ldy #27
        lda (rX),y
        ; b5:6996 ANDA #$3F
        and #$3F
        ; b5:6998 CMPA #$07
        cmp #$07
        ; b5:699A BEQ b5_loc_69A3
        beq b5_loc_69A3
        ; b5:699C LDA #$07 ; state 7 = attack
        lda #$07
        ; b5:699E STA <$1B,X
        ldy #27
        sta (rX),y
        ; b5:69A1 BRA b5_loc_69B2
        bra b5_loc_69B2
b5_loc_69A3:
        ; b5:69A3 LDA <$1E,X ; never run: the state is 0 or $10 here ($6960-$6976 left with all others). Running attack
        ldy #30
        lda (rX),y
        ; b5:69A6 LDB <<1,X
        tax
        ldy #1
        lda (rX),y
        sta z:rB
        sax
        ; b5:69A8 CMPB #$22 ; types $22 and up use entries 11 and up
        ldx z:rB
        cpx #$22
        ; b5:69AA BCS b5_loc_69AE ; $22 -> $0B, $23 -> $0C
        bcc b5_loc_69AE
        ; b5:69AC SUBB #$17
        tax
        lda z:rB
        sec
        sbc #$17
        sta z:rB
        sax
b5_loc_69AE:
        ; b5:69AE CMPA B,Y ; the throw is under way
        ldy z:rB
        cmp (rY),y
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:69B0 BEQ b5_loc_69BF ; leave it alone
        beq b5_loc_69BF
b5_loc_69B2:
        ; b5:69B2 LDA <<1,X ; attack number of the throw for this type
        ldy #1
        lda (rX),y
        ; b5:69B4 CMPA #$22
        cmp #$22
        rol a
        eor #1
        ror a
        ; b5:69B6 BCS b5_loc_69BA
        bcs b5_loc_69BA
        ; b5:69B8 SUBA #$17 ; as above
        sec
        sbc #$17
        rol a
        eor #1
        ror a
b5_loc_69BA:
        ; b5:69BA LDA A,Y
        tay
        lda (rY),y
        ; b5:69BC STA <$1E,X ; state 7 calls it with this number
        ldy #30
        sta (rX),y
b5_loc_69BF:
        ; b5:69BF RTS
        rts

; Target nearer than $30: an enemy that waits at entrance 4 or 6 leaps down instead (state $11, kind 3)
enemy_too_close_to_throw:
        ; b5:69C0 LDA <$4B,X ; entrance number; other enemies do nothing
        ldy #75
        lda (rX),y
        ; b5:69C3 CMPA #$04
        cmp #$04
        ; b5:69C5 BEQ b5_loc_69CB
        beq b5_loc_69CB
        ; b5:69C7 CMPA #$06
        cmp #$06
        ; b5:69C9 BNE b5_loc_69D5
        bne b5_loc_69D5
b5_loc_69CB:
        ; b5:69CB LDA #$11 ; state $11 = jump
        lda #$11
        ; b5:69CD STA <$1B,X
        ldy #27
        sta (rX),y
        ; b5:69D0 LDA #$03 ; +$4E = 3: scripted entrance
        lda #$03
        ; b5:69D2 STA <$4E,X
        ldy #78
        sta (rX),y
b5_loc_69D5:
        ; b5:69D5 RTS
        rol a
        eor #1
        ror a
        rts

; Remove item X when it is off the screen and outside the X range of the current area, and lower the counter of its kind. Items in the hand of
; an active enemy or player stay. Every item in every pass ($BC52), not after the final enemy is gone. Changes D, Y.
item_remove_offscreen:
        ; b5:6A1B LDA stage_flags
        lda a:stage_flags
        ; b5:6A1E LBMI b5_loc_6ABC ; final enemy gone: items stay for the stage end sequence
        bpl *+5
        jmp b5_loc_6ABC
        ; b5:6A22 LDD <<4,X ; more than $40 left of the camera
        ldy #5
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b5:6A24 ADDD #$0040
        tax
        clc
        lda z:rB
        adc #$40
        sta z:rB
        txa
        adc #$00
        ; b5:6A27 CMPD <cam_x
        cmp z:cam_x
        bne L656_
        ldx z:rB
        cpx z:cam_x+1
L656_:
        rol a
        eor #1
        ror a
        ; b5:6A2A BCS b5_loc_6A61 ; no range test, only the exceptions below
        bcc *+5
        jmp b5_loc_6A61
        ; b5:6A2C LDA <mission
        lda z:mission
        ; b5:6A2E LDY #item_keep_ranges ; table of the mission
        ldx #<(item_keep_ranges)
        stx z:rY
        ldx #>(item_keep_ranges)
        stx z:rY+1
        ; b5:6A32 LSLA
        asl a
        ; b5:6A33 LDY A,Y
        tay
        lda (rY),y
        sta z:rT
        iny
        lda (rY),y
        sta z:rY
        lda z:rT
        sta z:rY+1
        ; b5:6A36 LDA <area_no
        lda z:area_no
        ; b5:6A38 LSLA  ; 4 bytes per area
        asl a
        ; b5:6A39 LSLA
        asl a
        ; b5:6A3A LEAY A,Y
        clx
        tay
        bpl L657_
        dex
L657_:
        clc
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        ; b5:6A3C LDA <<4,X ; X just below 0: off the left edge of the world
        ldy #4
        lda (rX),y
        ; b5:6A3E CMPA #$FF
        cmp #$FF
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:6A40 BEQ b5_loc_6A61
        bne *+5
        jmp b5_loc_6A61
        ; b5:6A42 LDD <cam_x ; left of the camera: only the lower limit counts
        ldx z:cam_x+1
        stx z:rB
        lda z:cam_x
        ; b5:6A44 CMPD <<4,X
        ldy #4
        cmp (rX),y
        bne L658_
        tax
        lda z:rB
        iny
        cmp (rX),y
        sax
L658_:
        ; b5:6A47 BCC b5_loc_6A5A
        bcs b5_loc_6A5A
        ; b5:6A49 LDD ,Y ; right of the upper limit: remove
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        ; b5:6A4B CMPD <<4,X
        ldy #4
        cmp (rX),y
        bne L659_
        tax
        lda z:rB
        iny
        cmp (rX),y
        sax
L659_:
        rol a
        eor #1
        ror a
        ; b5:6A4E BCS b5_loc_6A61
        bcs b5_loc_6A61
        ; b5:6A50 LDD <cam_x
        ldx z:cam_x+1
        stx z:rB
        lda z:cam_x
        ; b5:6A52 ADDD #$0120 ; inside the picture: keep
        tax
        clc
        lda z:rB
        adc #$20
        sta z:rB
        txa
        adc #$01
        ; b5:6A55 CMPD <<4,X
        ldy #4
        cmp (rX),y
        bne L660_
        tax
        lda z:rB
        iny
        cmp (rX),y
        sax
L660_:
        rol a
        eor #1
        ror a
        ; b5:6A58 BCC b5_loc_6ABC
        bcs *+5
        jmp b5_loc_6ABC
b5_loc_6A5A:
        ; b5:6A5A LDD <<2,Y ; compare with the lower limit
        ldy #3
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        ; b5:6A5C CMPD <<4,X
        ldy #4
        cmp (rX),y
        bne L661_
        tax
        lda z:rB
        iny
        cmp (rX),y
        sax
L661_:
        rol a
        eor #1
        ror a
        ; b5:6A5F BCS b5_loc_6ABC ; no: keep
        bcc *+5
        jmp b5_loc_6ABC
b5_loc_6A61:
        ; b5:6A61 LDA <$16,X ; b7 = carried
        ldy #22
        lda (rX),y
        ; b5:6A64 BPL b5_loc_6A75
        bpl b5_loc_6A75
        ; b5:6A66 LDY <$1F,X ; Y = holder
        ldy #31
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; b5:6A6A LDA ,Y
        lda (rY)
        ; b5:6A6C BPL b5_loc_6A75 ; holder no longer active: remove the item too
        bpl b5_loc_6A75
        ; b5:6A6E LDA <$21,Y ; holder carries something: it is this item
        ldy #33
        lda (rY),y
        ; b5:6A71 BEQ b5_loc_6A75
        beq b5_loc_6A75
        ; b5:6A73 BRA b5_loc_6ABC
        jmp b5_loc_6ABC
b5_loc_6A75:
        ; b5:6A75 LDA <$1B,X ; state of the item
        ldy #27
        lda (rX),y
        ; b5:6A78 ANDA #$3F
        and #$3F
        ; b5:6A7A LDB <$17,X
        tax
        ldy #23
        lda (rX),y
        sta z:rB
        sax
        ; b5:6A7D CMPB #$05 ; kinds 5 and 6 are kept in the states that end by themselves
        ldx z:rB
        cpx #$05
        ; b5:6A7F BEQ b5_loc_6A8B
        beq b5_loc_6A8B
        ; b5:6A81 CMPB #$06 ; knife
        ldx z:rB
        cpx #$06
        ; b5:6A83 BNE b5_loc_6A93
        bne b5_loc_6A93
        ; b5:6A85 CMPA #$03 ; state 3: keep
        cmp #$03
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:6A87 BEQ b5_loc_6ABC
        bne *+5
        jmp b5_loc_6ABC
        ; b5:6A89 BNE b5_loc_6A93
        bne b5_loc_6A93
b5_loc_6A8B:
        ; b5:6A8B CMPA #$04 ; kind 5: state 4 = explosion
        cmp #$04
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:6A8D BEQ b5_loc_6ABC
        beq b5_loc_6ABC
        ; b5:6A8F CMPA #$10 ; state $10
        cmp #$10
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:6A91 BEQ b5_loc_6ABC
        beq b5_loc_6ABC
b5_loc_6A93:
        ; b5:6A93 LDD #$0000 ; free the record
        stz z:rB
        lda #$00
        ; b5:6A96 STA ,X
        sta (rX)
        ; b5:6A98 STD <$1F,X ; no holder
        ldy #31
        sta (rX),y
        tax
        lda z:rB
        iny
        sta (rX),y
        sax
        ; b5:6A9B STA <$16,X
        ldy #22
        sta (rX),y
        ; b5:6A9E LDA <$17,X ; counted kinds are 0 and 3-6
        ldy #23
        lda (rX),y
        ; b5:6AA1 CMPA #$07
        cmp #$07
        rol a
        eor #1
        ror a
        ; b5:6AA3 BCC b5_loc_6ABC
        bcc b5_loc_6ABC
        ; b5:6AA5 LDY #item_counter_index
        ldx #<(item_counter_index)
        stx z:rY
        ldx #>(item_counter_index)
        stx z:rY+1
        ; b5:6AA9 LDA A,Y
        tay
        lda (rY),y
        ; b5:6AAB CMPA #$FF ; kinds 1 and 2 have no counter
        cmp #$FF
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:6AAD BEQ b5_loc_6ABC
        beq b5_loc_6ABC
        ; b5:6AAF LDY #item_counter_ptrs
        ldx #<(item_counter_ptrs)
        stx z:rY
        ldx #>(item_counter_ptrs)
        stx z:rY+1
        ; b5:6AB3 LDY A,Y ; Y = counter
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
        ; b5:6AB6 TST ,Y ; never below 0
        tax
        lda (rY)
        sax
        ; b5:6AB8 BEQ b5_loc_6ABC
        beq b5_loc_6ABC
        ; b5:6ABA DEC ,Y ; one less, a new one may appear
        tax
        lda (rY)
        dec a
        sta (rY)
        sax
b5_loc_6ABC:
        ; b5:6ABC RTS
        rts

; Every pass, after the enemies ($BA99): when the final enemy is gone (stage_flags b7), remove all enemies that have not come into play and make
; the others drop what they carry. Not during the stage end sequence. Changes X, Y, D.
enemies_leave:
        ; b5:6B2B LEAS <<-1,S ; loop counter
        phx
        ; b5:6B2D LDA stage_flags
        lda a:stage_flags
        ; b5:6B30 BPL b5_loc_6B69
        bpl b5_loc_6B69
        ; b5:6B32 LDA stage_end_phase ; stage end sequence runs
        lda a:stage_end_phase
        ; b5:6B35 BNE b5_loc_6B69
        bne b5_loc_6B69
        ; b5:6B37 LDX #enemies ; X = enemy record
        ldx #<(enemies)
        stx z:rX
        ldx #>(enemies)
        stx z:rX+1
        ; b5:6B3A CLR ,S
        tsx
        stz a:$2101+0,x
b5_loc_6B3C:
        ; b5:6B3C LDA ,X ; active, but b6 (in play) clear: still waits for its entrance
        lda (rX)
        ; b5:6B3E ANDA #$C0
        and #$C0
        ; b5:6B40 CMPA #$80 ; active, b6 clear
        cmp #$80
        ; b5:6B42 BNE b5_loc_6B51
        bne b5_loc_6B51
        ; b5:6B44 CLR ,X ; enemies still waiting when the final enemy goes (seen when forced). Free the record; an item in its hand is dropped below
        cla
        sta (rX)
        ; b5:6B46 DEC enemy_count ; one enemy less
        dec a:enemy_count
        ; b5:6B49 LDA <$45,X ; counted for the zone limit as well
        ldy #69
        lda (rX),y
        ; b5:6B4C BEQ b5_loc_6B51
        beq b5_loc_6B51
        ; b5:6B4E DEC enemy_flag45_n ; rare: an enemy that was still waiting was camera relative
        dec a:enemy_flag45_n
b5_loc_6B51:
        ; b5:6B51 LDA <$21,X ; empty hands: next
        ldy #33
        lda (rX),y
        ; b5:6B54 BEQ b5_loc_6B5E
        beq b5_loc_6B5E
        ; b5:6B56 JSR drop_item ; rare: an enemy still has something in its hand when the final enemy goes. Y = item afterwards
        jsr far_s_drop_item
        ; b5:6B59 LDA #$01 ; item state 1: knocked loose, falls down
        lda #$01
        ; b5:6B5B STA <$1B,Y
        ldy #27
        sta (rY),y
b5_loc_6B5E:
        ; b5:6B5E LDB #$55 ; enemy records are $55 bytes long
        ldx #$55
        stx z:rB
        ; b5:6B60 ABX
        tax
        clc
        lda z:rX
        adc z:rB
        sta z:rX
        bcc L662_
        inc z:rX+1
L662_:
        txa
        ; b5:6B61 INC ,S
        tsx
        inc a:$2101+0,x
        ; b5:6B63 LDA ,S
        tsx
        lda a:$2101+0,x
        ; b5:6B65 CMPA #$09 ; nine enemies
        cmp #$09
        rol a
        eor #1
        ror a
        ; b5:6B67 BCS b5_loc_6B3C
        bcs b5_loc_6B3C
b5_loc_6B69:
        ; b5:6B69 LEAS <<1,S
        plx
        ; b5:6B6B RTS
        rts

; When the clock is at 0: player X dies (state 1, reaction 8, energy 0) as soon as he is not in the air and not knocked down already. On a ladder
; he falls off first. A held or holding partner is freed or dies too. Every second pass for each player ($8AB7), before the state routine.
player_time_over:
        ; b5:6DD0 PSHS Y
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ; b5:6DD2 LDD clock_hi
        ldx a:clock_hi+1
        stx z:rB
        lda a:clock_hi
        tax
        ora z:rB
        sax
        ; b5:6DD5 LBNE b5_loc_6E55 ; time left: nothing
        beq *+5
        jmp b5_loc_6E55
        ; b5:6DD9 LDA <$1B,X ; state without b7
        ldy #27
        lda (rX),y
        ; b5:6DDC ANDA #$7F
        and #$7F
        ; b5:6DDE CMPA #$01 ; already hit
        cmp #$01
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:6DE0 BEQ b5_loc_6E55
        bne *+5
        jmp b5_loc_6E55
        ; b5:6DE2 CMPA #$00 ; state 0 = walks, stands or climbs
        cmp #$00
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:6DE4 BNE b5_loc_6DF9
        bne b5_loc_6DF9
        ; b5:6DE6 LDA <$37,X ; +$37 = walking pictures 0/1, climbing phases from 2 on
        ldy #55
        lda (rX),y
        ; b5:6DE9 CMPA #$02 ; pose group 2 and up (on a ladder): fall off first
        cmp #$02
        rol a
        eor #1
        ror a
        ; b5:6DEB BCS b5_loc_6E40
        bcs b5_loc_6E40
        ; b5:6DED LDA #$01 ; climbs: knocked down with reaction 1; dies after that
        lda #$01
        ; b5:6DEF STA <$1B,X
        ldy #27
        sta (rX),y
        ; b5:6DF2 LDA #$01
        lda #$01
        ; b5:6DF4 STA <$22,X
        ldy #34
        sta (rX),y
        ; b5:6DF7 BRA b5_loc_6E55
        jmp b5_loc_6E55
b5_loc_6DF9:
        ; b5:6DF9 LDB <$15,X ; b6 = in the air
        tax
        ldy #21
        lda (rX),y
        sta z:rB
        sax
        ; b5:6DFC BITB #$40
        tax
        lda z:rB
        and #$40
        sax
        ; b5:6DFE BNE b5_loc_6E55 ; in the air: wait for the landing
        bne b5_loc_6E55
        ; b5:6E00 ANDA #$F7 ; A is still the state, so the status +$4C is overwritten by the state number; no effect, see analysis/bugs/b5b.md
        and #$F7
        ; b5:6E02 STA <$4C,X
        ldy #76
        sta (rX),y
        ; b5:6E05 LDA <$1B,X ; state
        ldy #27
        lda (rX),y
        ; b5:6E08 ANDA #$3F
        and #$3F
        ; b5:6E0A CMPA #$06 ; holds somebody from the front
        cmp #$06
        ; b5:6E0C BEQ b5_loc_6E1A
        beq b5_loc_6E1A
        ; b5:6E0E CMPA #$08 ; state 8: second attack state of a holder
        cmp #$08
        ; b5:6E10 BEQ b5_loc_6E1A
        beq b5_loc_6E1A
        ; b5:6E12 CMPA #$09 ; holds somebody from behind
        cmp #$09
        ; b5:6E14 BEQ b5_loc_6E1A
        beq b5_loc_6E1A
        ; b5:6E16 LDA #$0A ; the value is not used
        lda #$0A
        ; b5:6E18 BNE b5_loc_6E40 ; always branches
        bne b5_loc_6E40
b5_loc_6E1A:
        ; b5:6E1A LDY <$2D,X ; needs a hold at the moment the time runs out; forced with clock = 0: works as described. Y = partner
        ldy #45
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; b5:6E1E LDA <$16,Y
        ldy #22
        lda (rY),y
        ; b5:6E21 ANDA #$F9 ; b2 and b1 of +$16 = drawn as a pair
        and #$F9
        ; b5:6E23 STA <$16,Y
        ldy #22
        sta (rY),y
        ; b5:6E26 LDA <<1,Y ; type of the partner
        ldy #1
        lda (rY),y
        ; b5:6E28 CMPA #$02
        cmp #$02
        ; b5:6E2A BCC b5_loc_6E3B
        bcs b5_loc_6E3B
        ; b5:6E2C LDA #$01 ; the partner is a player: dies as well
        lda #$01
        ; b5:6E2E STA <$1B,Y
        ldy #27
        sta (rY),y
        ; b5:6E31 LDA #$08 ; reaction 8 = death
        lda #$08
        ; b5:6E33 STA <$22,Y
        ldy #34
        sta (rY),y
        ; b5:6E36 CLR <$1F,Y ; no energy left
        ldy #31
        cla
        sta (rY),y
        ; b5:6E39 BRA b5_loc_6E40
        bra b5_loc_6E40
b5_loc_6E3B:
        ; b5:6E3B LDA #$00 ; the partner is an enemy: free to act again
        lda #$00
        ; b5:6E3D STA <$1B,Y
        ldy #27
        sta (rY),y
b5_loc_6E40:
        ; b5:6E40 LDA #$01 ; state 1 with reaction 8 = death (b1:420B)
        lda #$01
        ; b5:6E42 STA <$1B,X
        ldy #27
        sta (rX),y
        ; b5:6E45 LDA #$08
        lda #$08
        ; b5:6E47 STA <$22,X ; 8 = death reaction
        ldy #34
        sta (rX),y
        ; b5:6E4A CLR <$1F,X ; the bar is empty
        ldy #31
        cla
        sta (rX),y
        clc
        ; b5:6E4D LDA <$16,X
        ldy #22
        lda (rX),y
        ; b5:6E50 ANDA #$F9 ; not part of a pair any more
        and #$F9
        ; b5:6E52 STA <$16,X
        ldy #22
        sta (rX),y
b5_loc_6E55:
        ; b5:6E55 PULS Y,PC
        plx
        stx z:rY+1
        plx
        stx z:rY
        rts
