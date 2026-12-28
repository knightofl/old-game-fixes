; CODE5: translated from the arcade code b5:6B6C - b5:6ED0

; Object X lets go of the item in +$41. The item gets state 2 (flying), the facing of X, no holder and the thrower bits in +$34. Out: Y = item.
; X, A, B kept. Same job as b1:5C32, which is used for all other cases. Only called at $6B56.
drop_item:
        ; b5:6B6C PSHS X,B,A ; not executed: needs an enemy that carries something when the final enemy goes
        ; b5:6B6E LDY <$41,X ; Y = item
        ldy #65
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; b5:6B72 LDD #$0000
        stz z:rB
        lda #$00
        ; b5:6B75 STD <$41,X ; hand empty; the next line clears +$40, not +$21
        ldy #65
        sta (rX),y
        tax
        lda z:rB
        iny
        sta (rX),y
        sax
        ; b5:6B78 STA <$40,X
        ldy #64
        sta (rX),y
        ; b5:6B7B STD <$1F,Y ; no holder
        ldy #31
        sta (rY),y
        tax
        lda z:rB
        iny
        sta (rY),y
        sax
        ; b5:6B7E STA <$16,Y ; not carried
        ldy #22
        sta (rY),y
        ; b5:6B81 CLR <$21,X ; item code 0 = empty hands
        ldy #33
        cla
        sta (rX),y
        ; b5:6B84 LDA #$02 ; state 2 = flies
        lda #$02
        ; b5:6B86 STA <$1B,Y
        ldy #27
        sta (rY),y
        ; b5:6B89 LDA <<3,X ; looks the same way
        ldy #3
        lda (rX),y
        ; b5:6B8B STA <<3,Y
        ldy #3
        sta (rY),y
        ; b5:6B8D LDA <$34,Y ; forget b6, b5, b3 and b2: who threw it last
        ldy #52
        lda (rY),y
        ; b5:6B90 ANDA #$93
        and #$93
        ; b5:6B92 STA <$34,Y
        ldy #52
        sta (rY),y
        ; b5:6B95 LDA <<1,X ; 0/1 = player; the only caller has enemies, so $6B9B is never reached
        ldy #1
        lda (rX),y
        ; b5:6B97 CMPA #$02
        cmp #$02
        ; b5:6B99 BCC b5_loc_6BAA
        bcs b5_loc_6BAA
        ; b5:6B9B LDB #$44 ; player 1: b6, and b2 = thrown by a player
        ldx #$44
        stx z:rB
        ; b5:6B9D TSTA
        tax
        ; b5:6B9E BEQ b5_loc_6BA2
        beq b5_loc_6BA2
        ; b5:6BA0 LDB #$24 ; player 2: b5 and b2
        ldx #$24
        stx z:rB
b5_loc_6BA2:
        ; b5:6BA2 ORA <$34,Y
        ldy #52
        ora (rY),y
        ; b5:6BA5 STA <$34,Y
        ldy #52
        sta (rY),y
        ; b5:6BA8 BRA b5_loc_6BDF
        bra b5_loc_6BDF
b5_loc_6BAA:
        ; b5:6BAA LDA <$34,Y
        ldy #52
        lda (rY),y
        ; b5:6BAD ORA #$08 ; b3 = thrown by an enemy: does not hurt enemies
        ora #$08
        ; b5:6BAF STA <$34,Y
        ldy #52
        sta (rY),y
        ; b5:6BB2 LDA <$17,Y ; kind
        ldy #23
        lda (rY),y
        ; b5:6BB5 ANDA #$1F
        and #$1F
        ; b5:6BB7 CMPA #$05 ; dynamite
        cmp #$05
        ; b5:6BB9 BEQ b5_loc_6BD0
        beq b5_loc_6BD0
        ; b5:6BBB CMPA #$06 ; knife
        cmp #$06
        ; b5:6BBD BNE b5_loc_6BDF
        bne b5_loc_6BDF
        ; b5:6BBF INC item6_free_n ; at most one free item of kind 6 and of kind 5; a second one disappears
        inc a:item6_free_n
        ; b5:6BC2 LDA item6_free_n
        lda a:item6_free_n
        ; b5:6BC5 CMPA #$02
        cmp #$02
        ; b5:6BC7 BCS b5_loc_6BDF
        bcc b5_loc_6BDF
        ; b5:6BC9 DEC item6_free_n
        dec a:item6_free_n
        ; b5:6BCC CLR ,Y ; a second knife disappears
        cla
        sta (rY)
        ; b5:6BCE BRA b5_loc_6BDF
        bra b5_loc_6BDF
b5_loc_6BD0:
        ; b5:6BD0 INC item5_free_n ; the same for dynamite
        inc a:item5_free_n
        ; b5:6BD3 LDA item5_free_n
        lda a:item5_free_n
        ; b5:6BD6 CMPA #$02
        cmp #$02
        ; b5:6BD8 BCS b5_loc_6BDF
        bcc b5_loc_6BDF
        ; b5:6BDA DEC item5_free_n
        dec a:item5_free_n
        ; b5:6BDD CLR ,Y ; a second one disappears
        cla
        sta (rY)
b5_loc_6BDF:
        ; b5:6BDF PULS A,B,X,PC
        rts

; Mission 1: once cam_x has reached $618, remove enemy X when it stands left of $600 (X at most $600), with its item. After the lift the way back
; is closed. Before the state routine ($BA31). Changes D, Y.
enemy_remove_mission1:
        ; b5:6D61 PSHS U
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; b5:6D63 LDA <mission
        lda z:mission
        ; b5:6D65 CMPA #$01
        cmp #$01
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:6D67 BNE b5_loc_6DCE
        beq *+5
        jmp b5_loc_6DCE
        ; b5:6D69 LDD <cam_x
        ldx z:cam_x+1
        stx z:rB
        lda z:cam_x
        ; b5:6D6B CMPD #$0618
        cmp #$06
        bne L675_
        ldx z:rB
        cpx #$18
L675_:
        rol a
        eor #1
        ror a
        ; b5:6D6F BCS b5_loc_6DCE ; camera not far enough
        bcc *+5
        jmp b5_loc_6DCE
        ; b5:6D71 LDD #$0600
        stz z:rB
        lda #$06
        ; b5:6D74 CMPD <<4,X
        ldy #4
        cmp (rX),y
        bne L676_
        tax
        lda z:rB
        iny
        cmp (rX),y
        sax
L676_:
        rol a
        eor #1
        ror a
        ; b5:6D77 BCS b5_loc_6DCE ; enemy is further right: keep
        bcc *+5
        jmp b5_loc_6DCE
        ; b5:6D79 CLR ,X ; free the record, forget side and hit flags
        cla
        sta (rX)
        ; b5:6D7B CLR <$13,X
        ldy #19
        cla
        sta (rX),y
        ; b5:6D7E CLR <$15,X
        ldy #21
        cla
        sta (rX),y
        clc
        ; b5:6D81 DEC enemy_count ; one enemy less
        dec a:enemy_count
        ; b5:6D84 LDA <$45,X ; counted for the zone limit as well
        ldy #69
        lda (rX),y
        ; b5:6D87 BEQ b5_loc_6D8C
        beq b5_loc_6D8C
        ; b5:6D89 DEC enemy_flag45_n ; no enemy left behind the lift was camera relative in the recorded play
        dec a:enemy_flag45_n
b5_loc_6D8C:
        ; b5:6D8C LDA <$17,X
        ldy #23
        lda (rX),y
        ; b5:6D8F BPL b5_loc_6D99 ; b7 of +$17 = boss of the mission: report his end
        bpl b5_loc_6D99

; Never run: the boss does not come back this far
        ; b5:6D91 LDA stage_flags
        lda a:stage_flags
        ; b5:6D94 ORA #$80
        ora #$80
        ; b5:6D96 STA stage_flags
        sta a:stage_flags
b5_loc_6D99:
        ; b5:6D99 LDA <$21,X ; carries nothing
        ldy #33
        lda (rX),y
        ; b5:6D9C BEQ b5_loc_6DCE
        bne *+5
        jmp b5_loc_6DCE
        ; b5:6D9E LDY <$41,X ; Y = item
        ldy #65
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; b5:6DA2 LDD #$0000
        stz z:rB
        lda #$00
        ; b5:6DA5 STA ,Y ; the item disappears too
        sta (rY)
        ; b5:6DA7 STA <$21,X
        ldy #33
        sta (rX),y
        ; b5:6DAA STD <$41,X ; hand empty
        ldy #65
        sta (rX),y
        tax
        lda z:rB
        iny
        sta (rX),y
        sax
        ; b5:6DAD STD <$1F,Y ; no holder
        ldy #31
        sta (rY),y
        tax
        lda z:rB
        iny
        sta (rY),y
        sax
        ; b5:6DB0 STA <$16,Y
        ldy #22
        sta (rY),y
        ; b5:6DB3 LDA <$17,Y ; counted kinds are 0 and 3-6
        ldy #23
        lda (rY),y
        ; b5:6DB6 CMPA #$07
        cmp #$07
        rol a
        eor #1
        ror a
        ; b5:6DB8 BCC b5_loc_6DCE
        bcc b5_loc_6DCE
        ; b5:6DBA LDU #item_counter_index
        ldx #<(item_counter_index)
        stx z:rU
        ldx #>(item_counter_index)
        stx z:rU+1
        ; b5:6DBD LDA A,U
        tay
        lda (rU),y
        ; b5:6DBF CMPA #$FF ; kind without a counter
        cmp #$FF
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:6DC1 BEQ b5_loc_6DCE
        beq b5_loc_6DCE
        ; b5:6DC3 LDU #item_counter_ptrs
        ldx #<(item_counter_ptrs)
        stx z:rU
        ldx #>(item_counter_ptrs)
        stx z:rU+1
        ; b5:6DC6 LDU A,U
        tay
        tax
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        sax
        ; b5:6DC8 TST ,U ; never below 0
        tax
        lda (rU)
        sax
        ; b5:6DCA BEQ b5_loc_6DCE
        beq b5_loc_6DCE
        ; b5:6DCC DEC ,U
        tax
        lda (rU)
        dec a
        sta (rU)
        sax
b5_loc_6DCE:
        ; b5:6DCE PULS U,PC
        plx
        stx z:rU+1
        plx
        stx z:rU
        rts

; Mission 2: remove enemy X when it is left behind. Section 0: X above $1120, that is beyond the end of the section. Section 1, once cam_y
; has reached $170: more than $10 below the picture. Runs into enemy_remove. Before the state routine ($BA46). Changes D, Y.
enemy_remove_mission2:
        ; b5:6E57 PSHS U
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; b5:6E59 TST <section
        ldx z:section
        ; b5:6E5B BEQ b5_loc_6EC8 ; section 0
        bne *+5
        jmp b5_loc_6EC8
        ; b5:6E5D LDD <cam_y ; rarely reached: section 1 of mission 2. Only from cam_y $0170 on
        ldx z:cam_y+1
        stx z:rB
        lda z:cam_y
        ; b5:6E5F CMPD #$0170
        cmp #$01
        bne L677_
        ldx z:rB
        cpx #$70
L677_:
        rol a
        eor #1
        ror a
        ; b5:6E63 BCS b5_loc_6EC6
        bcc *+5
        jmp b5_loc_6EC6
        ; b5:6E65 LDD <<8,X ; height + depth = place in the picture
        ldy #9
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b5:6E67 ADDD <<6,X
        tax
        clc
        lda z:rB
        ldy #7
        adc (rX),y
        sta z:rB
        txa
        dey
        adc (rX),y
        ; b5:6E69 ADDD #$0010
        tax
        clc
        lda z:rB
        adc #$10
        sta z:rB
        txa
        adc #$00
        ; b5:6E6C CMPD <cam_y
        cmp z:cam_y
        bne L678_
        ldx z:rB
        cpx z:cam_y+1
L678_:
        rol a
        eor #1
        ror a
        ; b5:6E6F BCC b5_loc_6EC6 ; still in sight
        bcs *+5
        jmp b5_loc_6EC6

; Remove enemy X and the item it carries, and correct all counters. Expects U on the stack (entered by a jump), returns for the caller.
enemy_remove:
        ; b5:6E71 CLR ,X ; rare, not executed: an enemy left behind in mission 2. Free the record, forget side and hit flags
        cla
        sta (rX)
        ; b5:6E73 CLR <$13,X
        ldy #19
        cla
        sta (rX),y
        ; b5:6E76 CLR <$15,X
        ldy #21
        cla
        sta (rX),y
        clc
        ; b5:6E79 DEC enemy_count ; one enemy less
        dec a:enemy_count
        ; b5:6E7C LDA <$45,X ; counted for the zone limit as well
        ldy #69
        lda (rX),y
        ; b5:6E7F BEQ b5_loc_6E84
        beq b5_loc_6E84
        ; b5:6E81 DEC enemy_flag45_n
        dec a:enemy_flag45_n
b5_loc_6E84:
        ; b5:6E84 LDA <$17,X
        ldy #23
        lda (rX),y
        ; b5:6E87 BPL b5_loc_6E91 ; b7 of +$17 = boss of the mission: report his end
        bpl b5_loc_6E91
        ; b5:6E89 LDA stage_flags
        lda a:stage_flags
        ; b5:6E8C ORA #$80
        ora #$80
        ; b5:6E8E STA stage_flags
        sta a:stage_flags
b5_loc_6E91:
        ; b5:6E91 LDA <$21,X ; carries nothing
        ldy #33
        lda (rX),y
        ; b5:6E94 BEQ b5_loc_6EC6
        bne *+5
        jmp b5_loc_6EC6
        ; b5:6E96 LDY <$41,X ; Y = item, it disappears
        ldy #65
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; b5:6E9A LDD #$0000
        stz z:rB
        lda #$00
        ; b5:6E9D STA ,Y
        sta (rY)
        ; b5:6E9F STA <$21,X
        ldy #33
        sta (rX),y
        ; b5:6EA2 STA <$16,Y ; not carried
        ldy #22
        sta (rY),y
        ; b5:6EA5 STD <$41,X ; hand empty
        ldy #65
        sta (rX),y
        tax
        lda z:rB
        iny
        sta (rX),y
        sax
        ; b5:6EA8 STD <$1F,Y ; no holder
        ldy #31
        sta (rY),y
        lda z:rB
        iny
        sta (rY),y
        ; b5:6EAB LDA <$17,Y
        ldy #23
        lda (rY),y
        ; b5:6EAE CMPA #$07 ; counted kinds are 0 and 3-6
        cmp #$07
        rol a
        eor #1
        ror a
        ; b5:6EB0 BCC b5_loc_6EC6
        bcc b5_loc_6EC6
        ; b5:6EB2 LDU #item_counter_index
        ldx #<(item_counter_index)
        stx z:rU
        ldx #>(item_counter_index)
        stx z:rU+1
        ; b5:6EB5 LDA A,U
        tay
        lda (rU),y
        ; b5:6EB7 CMPA #$FF ; kind without a counter
        cmp #$FF
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:6EB9 BEQ b5_loc_6EC6
        beq b5_loc_6EC6
        ; b5:6EBB LDU #item_counter_ptrs
        ldx #<(item_counter_ptrs)
        stx z:rU
        ldx #>(item_counter_ptrs)
        stx z:rU+1
        ; b5:6EBE LDU A,U
        tay
        tax
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        sax
        ; b5:6EC0 TST ,U ; never below 0
        tax
        lda (rU)
        sax
        ; b5:6EC2 BEQ b5_loc_6EC6
        beq b5_loc_6EC6
        ; b5:6EC4 DEC ,U
        tax
        lda (rU)
        dec a
        sta (rU)
        sax
b5_loc_6EC6:
        ; b5:6EC6 PULS U,PC
        plx
        stx z:rU+1
        plx
        stx z:rU
        rts
b5_loc_6EC8:
        ; b5:6EC8 LDD #$1120 ; section 0: beyond X $1120
        ldx #$20
        stx z:rB
        lda #$11
        ; b5:6ECB CMPD <<4,X
        ldy #4
        cmp (rX),y
        bne L679_
        tax
        lda z:rB
        iny
        cmp (rX),y
        sax
L679_:
        rol a
        eor #1
        ror a
        ; b5:6ECE BCC b5_loc_6EC6
        bcc b5_loc_6EC6
        ; b5:6ED0 JMP enemy_remove ; rare, not executed: yes, remove
        jmp enemy_remove
