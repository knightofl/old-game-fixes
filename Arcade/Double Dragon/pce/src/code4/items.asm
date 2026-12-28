; CODE4: translated from the arcade code b0:78A2 - b0:7976

; Once per section, after section_spawn: create the items that lie there. Record: kind, x, y, z; $FF ends the list.
; item_place_tbl has no entry for mission 3: its lists are read through words of the data behind, at $FFFF (section 0) and $0004 (section 1),
; that is from the zero page, until a byte $FF turns up. Up to 5 items at senseless places, see the bugs file.
items_place:
        ; b0:78A2 LDA spawn_flags
        lda a:spawn_flags
        ; b0:78A5 BITA #$40 ; b6 = done for this section
        bit #$40
        ; b0:78A7 LBNE b0_loc_7931 ; done for this section
        beq *+5
        jmp b0_loc_7931
        ; b0:78AB LDY #item_place_tbl
        ldx #<(item_place_tbl)
        stx z:rY
        ldx #>(item_place_tbl)
        stx z:rY+1
        ; b0:78AF LDA spawn_mission
        lda a:spawn_mission
        ; b0:78B2 LSLA  ; 2 bytes per pointer
        asl a
        ; b0:78B3 LDY A,Y ; missions 0-2; 3 gives $7999, the first list itself; 4 gives $799A
        tay
        lda (rY),y
        sta z:rT
        iny
        lda (rY),y
        sta z:rY
        lda z:rT
        sta z:rY+1
        ; b0:78B6 LDB spawn_section
        ldx a:spawn_section
        stx z:rB
        ; b0:78B9 LSLB
        asl z:rB
        ; b0:78BA LDY B,Y ; Y = list
        ldx z:rB
        lda a:spawn_mission
        cmp #3
        bcc Qx078BA
        ldx #<items_m0_0
        stx z:rY
        ldx #>items_m0_0
        stx z:rY+1
        bra Qy078BA
Qx078BA:
        sxy
        lda (rY),y
        tax
        iny
        lda (rY),y
        stx z:rY+1
        sta z:rY
Qy078BA:
        ; b0:78BD LDX #items ; X = item record to try
        ldx #<(items)
        stx z:rX
        ldx #>(items)
        stx z:rX+1
b0_loc_78C0:
        ; b0:78C0 LDA ,Y
        lda (rY)
        ; b0:78C2 CMPA #$FF ; end of the list
        cmp #$FF
        ; b0:78C4 BEQ b0_loc_7929
        bne *+5
        jmp b0_loc_7929
b0_loc_78C6:
        ; b0:78C6 LDA ,X
        lda (rX)
        ; b0:78C8 BITA #$80 ; b7 = record in use
        bit #$80
        ; b0:78CA BNE b0_loc_7921 ; try the next record
        beq *+5
        jmp b0_loc_7921
        ; b0:78CC LDA ,Y
        lda (rY)
        ; b0:78CE STA <tmp0 ; tmp0 = kind
        sta z:tmp0
        ; b0:78D0 JSR item_limit ; limit for this kind
        jsr item_limit
        ; b0:78D3 BCC b0_loc_791B ; enough of this kind exist: leave it out
        bcs *+5
        jmp b0_loc_791B
        ; b0:78D5 JSR object_clear_bits
        jsr object_clear_bits
        ; b0:78D8 LDA #$80 ; active
        lda #$80
        ; b0:78DA STA ,X
        sta (rX)
        ; b0:78DC LDD #$FFFF ; overwritten below
        ldx #$FF
        stx z:rB
        lda #$FF
        ; b0:78DF STD <<4,X
        ldy #4
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b0:78E1 LDD #$0000
        stz z:rB
        lda #$00
        ; b0:78E4 STD <<6,X
        ldy #6
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b0:78E6 LDA <tmp0
        lda z:tmp0
        ; b0:78E8 STA <$17,X ; +$17 = kind
        ldy #23
        sta (rX),y
        ; b0:78EB PSHS Y
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ; b0:78ED LDY #item_place_types
        ldx #<(item_place_types)
        stx z:rY
        ldx #>(item_place_types)
        stx z:rY+1
        ; b0:78F1 ANDA #$1F
        and #$1F
        ; b0:78F3 LDA A,Y
        tay
        lda (rY),y
        ; b0:78F5 STA <<1,X ; +1 = type, the sprite set
        ldy #1
        sta (rX),y
        ; b0:78F7 PULS Y
        plx
        stx z:rY+1
        plx
        stx z:rY
        ; b0:78F9 CLR <<2,X ; pose 0
        ldy #2
        cla
        sta (rX),y
        ; b0:78FB LDD <<1,Y ; x
        ldy #2
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        ; b0:78FD STD <<4,X
        ldy #4
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b0:78FF CLR <<$0A,X
        ldy #10
        cla
        sta (rX),y
        ; b0:7901 LDD <<3,Y ; y
        ldy #4
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        ; b0:7903 STD <<6,X
        ldy #6
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b0:7905 CLR <<$0B,X
        ldy #11
        cla
        sta (rX),y
        ; b0:7907 LDD <<5,Y ; z
        ldy #6
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        ; b0:7909 STD <<8,X
        ldy #8
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b0:790B CLR <<$0C,X
        ldy #12
        cla
        sta (rX),y
        ; b0:790D LDA #$05 ; state 5 = lying
        lda #$05
        ; b0:790F STA <$1B,X
        ldy #27
        sta (rX),y
        ; b0:7912 CLR <$16,X ; not carried
        ldy #22
        cla
        sta (rX),y
        ; b0:7915 CLR <$1F,X ; no owner
        ldy #31
        cla
        sta (rX),y
        ; b0:7918 CLR <$20,X
        ldy #32
        cla
        sta (rX),y
b0_loc_791B:
        ; b0:791B LEAY >7,Y ; 7 bytes per entry; written with a 16 bit offset
        tay
        clc
        lda z:rY
        adc #7
        sta z:rY
        bcc L194_
        inc z:rY+1
L194_:
        tya
        ; b0:791F BRA b0_loc_78C0
        jmp b0_loc_78C0
b0_loc_7921:
        ; b0:7921 LEAX <$21,X
        tay
        clc
        lda z:rX
        adc #33
        sta z:rX
        bcc L195_
        inc z:rX+1
L195_:
        tya
        ; b0:7924 CMPX #$096B ; 16 item records; a full table ends the list
        ldx z:rX+1
        cpx #$09
        bne L196_
        ldx z:rX
        cpx #$6B
L196_:
        ; b0:7927 BNE b0_loc_78C6
        beq *+5
        jmp b0_loc_78C6
b0_loc_7929:
        ; b0:7929 LDA spawn_flags
        lda a:spawn_flags
        ; b0:792C ORA #$40 ; b6 = done
        ora #$40
        ; b0:792E STA spawn_flags
        sta a:spawn_flags
b0_loc_7931:
        ; b0:7931 RTS
        rts

; In: A item kind. Out: carry set = another one may be created, and it is counted. Kinds 0 (oil drum), 3 (rock) and 4 (box) only, 2 of each.
; The counters go down when the item is freed (b5:6AA5, b5:732A). Changes A.
item_limit:
        ; b0:7942 CMPA #$00
        cmp #$00
        ; b0:7944 BEQ b0_loc_7950 ; 0 = oil drum
        beq b0_loc_7950
        ; b0:7946 CMPA #$04
        cmp #$04
        ; b0:7948 BEQ b0_loc_795C ; 4 = box
        beq b0_loc_795C
        ; b0:794A CMPA #$03
        cmp #$03
        ; b0:794C BEQ b0_loc_7968 ; 3 = rock
        beq b0_loc_7968
        ; b0:794E BRA b0_loc_7978 ; all others are never placed
        bra b0_loc_7978
b0_loc_7950:
        ; b0:7950 LDA item0_n
        lda a:item0_n
        ; b0:7953 CMPA #$02 ; two at most
        cmp #$02
        ; b0:7955 BCC b0_loc_7978 ; both exist already
        bcs b0_loc_7978
        ; b0:7957 INC item0_n
        inc a:item0_n
        ; b0:795A BRA b0_loc_7974
        bra b0_loc_7974
b0_loc_795C:
        ; b0:795C LDA item4_n
        lda a:item4_n
        ; b0:795F CMPA #$02 ; two at most
        cmp #$02
        ; b0:7961 BCC b0_loc_7978
        bcs b0_loc_7978
        ; b0:7963 INC item4_n
        inc a:item4_n
        ; b0:7966 BRA b0_loc_7974
        bra b0_loc_7974
b0_loc_7968:
        ; b0:7968 LDA item3_n
        lda a:item3_n
        ; b0:796B CMPA #$02 ; two at most; mission 2 section 4 lists three rocks, so at least one of them is missing
        cmp #$02
        ; b0:796D BCC b0_loc_7978
        bcs b0_loc_7978
        ; b0:796F INC item3_n
        inc a:item3_n
        ; b0:7972 BRA b0_loc_7974
        bra b0_loc_7974
b0_loc_7978:
        ; b0:7978 ANDCC #$FE
        clc
b0_loc_797A:
        ; b0:797A RTS
        rts
b0_loc_7974:
        ; b0:7974 ORCC #$01
        sec
        ; b0:7976 BRA b0_loc_797A
        bra b0_loc_797A
