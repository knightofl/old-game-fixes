; CODE5: translated from the arcade code b1:5D74 - b1:6525

; Carry set = no fall: X lies or flies after a knock-down (state 1) and the first probe point has solid floor (b7 of $0B4D).
floor_effect_blocked:
        ; b1:5D74 LDA <$1B,X
        ldy #27
        lda (rX),y
        ; b1:5D77 ANDA #$3F
        and #$3F
        ; b1:5D79 CMPA #$01 ; 1 = knocked down
        cmp #$01
        ; b1:5D7B BNE b1_loc_5D84
        bne b1_loc_5D84
        ; b1:5D7D LDA col_floor
        lda a:col_floor
        ; b1:5D80 BITA #$80 ; first probe point on solid floor
        tax
        and #$80
        sax
        ; b1:5D82 BNE b1_loc_5D87
        bne b1_loc_5D87
b1_loc_5D84:
        ; b1:5D84 ANDCC #$FE
        clc
        ; b1:5D86 RTS
        rts
b1_loc_5D87:
        ; b1:5D87 ORCC #$01 ; the body reaches over the edge: no fall
        sec
        ; b1:5D89 RTS
        rts

; A body lying across has its probe points beside its x. Before the fall x is moved to the first probe point (probe_records $914A-$9162), which is over the hole.
; Only right for facing left (pose b7 set). Facing right the STD is skipped and x grows by the word tmp0:tmp1 = pose * 256 + tmp1: the body jumps
; $0A00 pixels or more to the right, out of the picture (bug).
fall_adjust_x:
        ; b1:5D8A LDY #fall_poses
        ldx #<(fall_poses)
        stx z:rY
        ldx #>(fall_poses)
        stx z:rY+1
        ; b1:5D8E CLRB
        stz z:rB
        ; b1:5D8F LDA <<2,X ; pose without the facing
        ldy #2
        lda (rX),y
        ; b1:5D91 ANDA #$7F
        and #$7F
        ; b1:5D93 STA <tmp0
        sta z:tmp0
b1_loc_5D95:
        ; b1:5D95 LDA B,Y ; search the pose in the list
        ldy z:rB
        lda (rY),y
        ; b1:5D97 CMPA #$FF
        cmp #$FF
        ; b1:5D99 BEQ b1_loc_5DBC ; not a lying pose: x is right already
        beq b1_loc_5DBC
        ; b1:5D9B CMPA <tmp0
        cmp z:tmp0
        ; b1:5D9D BEQ b1_loc_5DA2
        beq b1_loc_5DA2
        ; b1:5D9F INCB
        inc z:rB
        ; b1:5DA0 BRA b1_loc_5D95
        bra b1_loc_5D95
b1_loc_5DA2:
        ; b1:5DA2 LDY #fall_shift_tbl ; offset of the first probe point for facing right
        ldx #<(fall_shift_tbl)
        stx z:rY
        ldx #>(fall_shift_tbl)
        stx z:rY+1
        ; b1:5DA6 LSLB
        asl z:rB
        ; b1:5DA7 LDD B,Y
        ldy z:rB
        lda (rY),y
        tax
        iny
        lda (rY),y
        sta z:rB
        txa
        ; b1:5DA9 TST <<2,X ; pose b7 clear: skips the STD below
        ldy #2
        tax
        lda (rX),y
        sax
        ; b1:5DAB BPL b1_loc_5DB6
        bpl b1_loc_5DB6
        ; b1:5DAD STD <tmp0
        sta z:tmp0
        ldx z:rB
        stx z:tmp0+1
        ; b1:5DAF LDD #$0000 ; facing left: mirrored
        stz z:rB
        lda #$00
        ; b1:5DB2 SUBD <tmp0
        tax
        sec
        lda z:rB
        sbc z:tmp0+1
        sta z:rB
        txa
        sbc z:tmp0
        ; b1:5DB4 STD <tmp0
        sta z:tmp0
        ldx z:rB
        stx z:tmp0+1
b1_loc_5DB6:
        ; b1:5DB6 LDD <tmp0 ; facing right: tmp0 still holds the pose here
        ldx z:tmp0+1
        stx z:rB
        lda z:tmp0
        ; b1:5DB8 ADDD <<4,X
        tax
        clc
        lda z:rB
        ldy #5
        adc (rX),y
        sta z:rB
        txa
        dey
        adc (rX),y
        ; b1:5DBA STD <<4,X
        ldy #4
        sta (rX),y
        tax
        lda z:rB
        iny
        sta (rX),y
        sax
        tax
        bne L336_
        ldx z:rB
        beq L336_
        ldx #1
L336_:
b1_loc_5DBC:
        ; b1:5DBC RTS
        rts

; Last area of mission 3 (area_no 1): create three guards of type 3 at z $160, one per call, while fewer than 4 enemies live.
; Called with every update of an enemy, so only while at least one is there (the waiting boss counts).
final_spawn:
        ; b1:6376 PSHS Y,X,B,A
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ldx z:rB
        phx
        pha
        ; b1:6378 LDA final_spawn_n
        lda a:final_spawn_n
        ; b1:637B CMPA #$03
        cmp #$03
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b1:637D BCC b1_loc_63DB ; all three sent
        bcs *+5
        jmp b1_loc_63DB
        ; b1:637F LDA <mission
        lda z:mission
        ; b1:6381 CMPA #$03
        cmp #$03
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b1:6383 BNE b1_loc_63DB ; last mission
        beq *+5
        jmp b1_loc_63DB
        ; b1:6385 LDA <area_no
        lda z:area_no
        ; b1:6387 CMPA #$01
        cmp #$01
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b1:6389 BNE b1_loc_63DB ; last area
        beq *+5
        jmp b1_loc_63DB
        ; b1:638B LDA enemy_count
        lda a:enemy_count
        ; b1:638E CMPA #$04
        cmp #$04
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b1:6390 BCC b1_loc_63DB ; enough enemies
        bcs *+5
        jmp b1_loc_63DB
        ; b1:6392 LDX #enemies ; look for a free record; B = number
        ldx #<(enemies)
        stx z:rX
        ldx #>(enemies)
        stx z:rX+1
        ; b1:6395 CLRB
        stz z:rB
        clc
b1_loc_6396:
        ; b1:6396 LDA ,X
        lda (rX)
        ; b1:6398 BMI b1_loc_63D3 ; used
        bpl *+5
        jmp b1_loc_63D3
        ; b1:639A LDA #$C1 ; active, in play, motion mode 1
        lda #$C1
        ; b1:639C STA ,X
        sta (rX)
        ; b1:639E LDA #$1A ; state $1A: walk to the edge, then jump
        lda #$1A
        ; b1:63A0 STA <$1B,X
        ldy #27
        sta (rX),y
        ; b1:63A3 LDD #$1BB0 ; start position (1BB0,88,160)
        ldx #$B0
        stx z:rB
        lda #$1B
        ; b1:63A6 STD <<4,X
        ldy #4
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b1:63A8 LDD #$0088 ; y = $88
        ldx #$88
        stx z:rB
        lda #$00
        ; b1:63AB STD <<6,X
        ldy #6
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b1:63AD LDD #$0160 ; z = $160: $60 above the floor
        ldx #$60
        stx z:rB
        lda #$01
        ; b1:63B0 STD <<8,X
        ldy #8
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b1:63B2 LDA #$03 ; type 3
        lda #$03
        ; b1:63B4 STA <<1,X
        ldy #1
        sta (rX),y
        ; b1:63B6 LDA #$80 ; facing left
        lda #$80
        ; b1:63B8 STA <<3,X
        ldy #3
        sta (rX),y
        ; b1:63BA LDA #$40 ; full energy
        lda #$40
        ; b1:63BC STA <$1F,X
        ldy #31
        sta (rX),y
        ; b1:63BF LDD #$0000
        stz z:rB
        lda #$00
        ; b1:63C2 STD <$41,X ; no item
        ldy #65
        sta (rX),y
        tax
        lda z:rB
        iny
        sta (rX),y
        sax
        ; b1:63C5 STD <$13,X ; +$13 to +$16: all flags off
        ldy #19
        sta (rX),y
        tax
        lda z:rB
        iny
        sta (rX),y
        sax
        ; b1:63C8 STD <$15,X
        ldy #21
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b1:63CB INC final_spawn_n ; intro_wait (b1:5525) waits for the count 3
        inc a:final_spawn_n
        ; b1:63CE INC enemy_count
        inc a:enemy_count
        ; b1:63D1 BRA b1_loc_63DB
        bra b1_loc_63DB
b1_loc_63D3:
        ; b1:63D3 LEAX <$55,X ; next record
        tay
        clc
        lda z:rX
        adc #85
        sta z:rX
        bcc L359_
        inc z:rX+1
L359_:
        tya
        ; b1:63D6 INCB
        inc z:rB
        ; b1:63D7 CMPB #$09 ; nine records
        ldx z:rB
        cpx #$09
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b1:63D9 BCS b1_loc_6396
        bcc *+5
        jmp b1_loc_6396
b1_loc_63DB:
        ; b1:63DB PULS A,B,X,Y,PC
        php
        ply
        sty z:rT
        pla
        plx
        stx z:rB
        plx
        stx z:rX+1
        plx
        stx z:rX
        ldy z:rT
        phy
        plp
        rts

; In: X player. Next pair of the recorded attract mode input: buttons to +$5A, number of extra passes to +$5C.
; Used by b0:4449 while in_game = 0.
demo_input_read:
        ; b1:6501 LDY #demo_input_p1 ; recording of player 1
        ldx #<(demo_input_p1)
        stx z:rY
        ldx #>(demo_input_p1)
        stx z:rY+1
        ; b1:6505 CMPX #$03A2
        ldx z:rX+1
        cpx #$03
        bne L374_
        ldx z:rX
        cpx #$A2
L374_:
        ; b1:6508 BEQ b1_loc_650E ; X = player 1
        beq b1_loc_650E
        ; b1:650A LDY #demo_input_p2 ; recording of player 2
        ldx #<(demo_input_p2)
        stx z:rY
        ldx #>(demo_input_p2)
        stx z:rY+1
b1_loc_650E:
        ; b1:650E LDB <$5D,X ; index = +$33:+$5D, doubled
        ldy #93
        lda (rX),y
        sta z:rB
        ; b1:6511 LDA <$33,X
        ldy #51
        lda (rX),y
        ; b1:6514 LSLB  ; word * 2
        asl z:rB
        ; b1:6515 ROLA
        rol a
        ; b1:6516 LEAY D,Y
        tax
        clc
        lda z:rB
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        ; b1:6518 LDA ,Y ; buttons as from b0:445E
        lda (rY)
        ; b1:651A STA <$5A,X
        ldy #90
        sta (rX),y
        ; b1:651D LDA <<1,Y ; extra passes with the same buttons
        ldy #1
        lda (rY),y
        ; b1:651F STA <$5C,X
        ldy #92
        sta (rX),y
        ; b1:6522 INC <$5D,X ; only 8 bits go on: after 256 pairs the recording would start again, but the demo ends after $458 passes, long before
        ldy #93
        lda (rX),y
        inc a
        sta (rX),y
        ; b1:6525 RTS
        rts
