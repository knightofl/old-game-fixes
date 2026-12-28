; CODE3: translated from the arcade code b1:519C - b1:61CE

; Every 32 frames: for every free item in the picture send the first idle enemy that can use its kind to fetch it (AI mode 3).
enemies_seek_items:
        ; b1:519C PSHS U,Y,X,DP,B,A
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
        ; b1:519E LDX #items
        ldx #<(items)
        stx z:rX
        ldx #>(items)
        stx z:rX+1
        ; b1:51A1 CLR <tmp1 ; tmp1 = item counter
        stz z:tmp1
b1_loc_51A3:
        ; b1:51A3 LDA ,X
        lda (rX)
        ; b1:51A5 LBPL b1_loc_525D ; record not in use
        bmi *+5
        jmp b1_loc_525D
        ; b1:51A9 LDA <$17,X
        ldy #23
        lda (rX),y
        ; b1:51AC BEQ b1_loc_51BE ; kinds 0, $0E and 3-7
        beq b1_loc_51BE
        ; b1:51AE CMPA #$0E
        cmp #$0E
        ; b1:51B0 BEQ b1_loc_51BE
        beq b1_loc_51BE
        ; b1:51B2 CMPA #$03
        cmp #$03
        ; b1:51B4 LBCS b1_loc_525D ; kinds 1 and 2 are no weapons
        bcs *+5
        jmp b1_loc_525D
        ; b1:51B8 CMPA #$08
        cmp #$08
        ; b1:51BA LBCC b1_loc_525D ; kinds 8-$0D: effects and scenery
        bcc *+5
        jmp b1_loc_525D
b1_loc_51BE:
        ; b1:51BE LDA <$1B,X ; state of the item
        ldy #27
        lda (rX),y
        ; b1:51C1 ANDA #$3F
        and #$3F
        ; b1:51C3 CMPA #$05 ; 5 = lies still
        cmp #$05
        ; b1:51C5 LBNE b1_loc_525D
        beq *+5
        jmp b1_loc_525D
        ; b1:51C9 LDA <$16,X
        ldy #22
        lda (rX),y
        ; b1:51CC LBMI b1_loc_525D ; b7 = carried by somebody
        bpl *+5
        jmp b1_loc_525D
        ; b1:51D0 LDD <cam_x
        ldx z:cam_x+1
        stx z:rB
        lda z:cam_x
        ; b1:51D2 CMPD <<4,X ; inside the picture
        ldy #4
        cmp (rX),y
        bne L266_
        tax
        lda z:rB
        iny
        cmp (rX),y
        sax
L266_:
        ; b1:51D5 LBCC b1_loc_525D ; left of the picture
        bcc *+5
        jmp b1_loc_525D
        ; b1:51D9 ADDD #$0100 ; right edge
        tax
        clc
        lda z:rB
        adc #$00
        sta z:rB
        txa
        adc #$01
        ; b1:51DC CMPD <<4,X
        ldy #4
        cmp (rX),y
        bne L267_
        tax
        lda z:rB
        iny
        cmp (rX),y
        sax
L267_:
        ; b1:51DF BCS b1_loc_525D ; more than 256 pixels right of the left edge
        bcs *+5
        jmp b1_loc_525D
        ; b1:51E1 LDY #enemies ; look for an enemy, first record first, not the nearest
        ldx #<(enemies)
        stx z:rY
        ldx #>(enemies)
        stx z:rY+1
        ; b1:51E5 CLR <tmp0 ; tmp0 = enemy counter
        stz z:tmp0
b1_loc_51E7:
        ; b1:51E7 LDA <$17,Y
        ldy #23
        lda (rY),y
        ; b1:51EA BITA #$20 ; b5 = was created with a knife or dynamite (b0:63FD), b7 = boss: never fetch anything
        bit #$20
        ; b1:51EC BNE b1_loc_5252
        beq *+5
        jmp b1_loc_5252
        ; b1:51EE TSTA
        tax
        ; b1:51EF BMI b1_loc_5252
        bpl *+5
        jmp b1_loc_5252
        ; b1:51F1 LDA <$1B,Y ; state
        ldy #27
        lda (rY),y
        ; b1:51F4 ANDA #$3F
        and #$3F
        ; b1:51F6 CMPA #$00 ; only while it thinks
        cmp #$00
        ; b1:51F8 BNE b1_loc_5252
        beq *+5
        jmp b1_loc_5252
        ; b1:51FA LDA <$38,Y ; AI mode
        ldy #56
        lda (rY),y
        ; b1:51FD ANDA #$0F
        and #$0F
        ; b1:51FF CMPA #$03 ; already fetching something
        cmp #$03
        ; b1:5201 BEQ b1_loc_5252
        bne *+5
        jmp b1_loc_5252
        ; b1:5203 LDA <$37,Y
        ldy #55
        lda (rY),y
        ; b1:5206 CMPA #$02 ; on a ladder
        cmp #$02
        ; b1:5208 BCC b1_loc_5252
        bcc *+5
        jmp b1_loc_5252
        ; b1:520A LDA <$21,Y
        ldy #33
        lda (rY),y
        ; b1:520D BNE b1_loc_5252 ; carries an item
        beq *+5
        jmp b1_loc_5252
        ; b1:520F LDA ,Y
        lda (rY)
        ; b1:5211 ANDA #$C0 ; b7 and b6
        and #$C0
        ; b1:5213 CMPA #$C0
        cmp #$C0
        ; b1:5215 BNE b1_loc_5252
        beq *+5
        jmp b1_loc_5252
        ; b1:5217 LDA <<1,Y ; list of the kinds for the type
        ldy #1
        lda (rY),y
        ; b1:5219 CMPA #$22
        cmp #$22
        ; b1:521B BCS b1_loc_521F
        bcc b1_loc_521F
        ; b1:521D SUBA #$17 ; types $22 and up follow after type $0A
        sec
        sbc #$17
b1_loc_521F:
        ; b1:521F SUBA #$02
        sec
        sbc #$02
        ; b1:5221 LDU #item_kinds_tbl
        ldx #<(item_kinds_tbl)
        stx z:rU
        ldx #>(item_kinds_tbl)
        stx z:rU+1
        ; b1:5224 LSLA
        asl a
        ; b1:5225 LDU A,U
        tay
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
b1_loc_5227:
        ; b1:5227 LDA ,U ; next kind in the list
        lda (rU)
        ; b1:5229 CMPA #$FF ; end of the list: cannot use it
        cmp #$FF
        ; b1:522B BEQ b1_loc_5252 ; type cannot use it
        beq b1_loc_5252
        ; b1:522D LDA <$17,X ; kind of the item
        ldy #23
        lda (rX),y
        ; b1:5230 ANDA #$1F
        and #$1F
        ; b1:5232 CMPA ,U+
        cmp (rU)
        php
        inc z:rU
        bne L268_
        inc z:rU+1
L268_:
        plp
        ; b1:5234 BNE b1_loc_5227
        bne b1_loc_5227
        ; b1:5236 LDA <$1B,Y ; tested above already
        ldy #27
        lda (rY),y
        ; b1:5239 ANDA #$3F
        and #$3F
        ; b1:523B CMPA #$00
        cmp #$00
        ; b1:523D BNE b1_loc_5252
        bne b1_loc_5252
        ; b1:523F LDD <<8,Y
        ldy #9
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        ; b1:5241 CMPD <<8,X ; same height as the item
        ldy #8
        cmp (rX),y
        bne L269_
        tax
        lda z:rB
        iny
        cmp (rX),y
        sax
L269_:
        ; b1:5244 BNE b1_loc_5252
        bne b1_loc_5252
        ; b1:5246 LDA #$0D ; state $0D would pick up; not stored, mode 3 does that
        lda #$0D
        ; b1:5248 STX <$41,Y ; item to fetch
        lda z:rX+1
        ldy #65
        sta (rY),y
        lda z:rX
        iny
        sta (rY),y
        ; b1:524B LDA #$03 ; AI mode 3, b7 and b4 clear: starts with a new direction
        lda #$03
        ; b1:524D STA <$38,Y
        ldy #56
        sta (rY),y
        ; b1:5250 BRA b1_loc_525D ; this item is given away: next item
        bra b1_loc_525D
b1_loc_5252:
        ; b1:5252 LEAY <$55,Y ; size of an enemy record is $55
        tay
        clc
        lda z:rY
        adc #85
        sta z:rY
        bcc L270_
        inc z:rY+1
L270_:
        tya
        ; b1:5255 INC <tmp0
        inc z:tmp0
        ; b1:5257 LDA <tmp0
        lda z:tmp0
        ; b1:5259 CMPA #$09 ; 9 enemies
        cmp #$09
        ; b1:525B BCS b1_loc_51E7
        bcs *+5
        jmp b1_loc_51E7
b1_loc_525D:
        ; b1:525D LDB #$21
        ldx #$21
        stx z:rB
        ; b1:525F ABX
        tax
        clc
        lda z:rX
        adc z:rB
        sta z:rX
        bcc L271_
        inc z:rX+1
L271_:
        txa
        ; b1:5260 INC <tmp1
        inc z:tmp1
        ; b1:5262 LDA <tmp1 ; next item
        lda z:tmp1
        ; b1:5264 CMPA #$10 ; 16 items of $21 bytes
        cmp #$10
        ; b1:5266 LBCS b1_loc_51A3
        bcs *+5
        jmp b1_loc_51A3
        ; b1:526A PULS A,B,DP,X,Y,U,PC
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
        php
        say
        pla
        eor #1
        pha
        say
        plp
        rts

; Enemy X outside the picture (x below cam_x or above cam_x+$100): remove it when $40 pixels or more away, below that turn it back.
; Called before each step while the boss lives. In: X enemy or player in a fall (they are always inside).
enemy_offscreen:
        ; b1:6033 PSHS U
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; b1:6035 LEAS <<-$0F,S
        tay
        tsx
        txa
        sec
        sbc #15
        tax
        txs
        tya
        ; b1:6037 CLR ,S ; 0 = left of the screen, 1 = right
        tsx
        stz a:$2101+0,x
        ; b1:6039 LDA <<4,X ; x just left of the map (negative): send back
        ldy #4
        lda (rX),y
        ; b1:603B CMPA #$FF
        cmp #$FF
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b1:603D LBEQ enemy_send_back
        bne *+5
        jmp enemy_send_back
        ; b1:6041 LDD <cam_x ; left edge of the picture
        ldx z:cam_x+1
        stx z:rB
        lda z:cam_x
        ; b1:6043 CMPD <<4,X
        ldy #4
        cmp (rX),y
        bne L345_
        tax
        lda z:rB
        iny
        cmp (rX),y
        sax
L345_:
        ; b1:6046 BCC offscreen_distance
        bcs offscreen_distance
        ; b1:6048 INC ,S ; not left of the picture: test the right side
        tsx
        inc a:$2101+0,x
        ; b1:604A ADDD #$0100
        tax
        clc
        lda z:rB
        adc #$00
        sta z:rB
        txa
        adc #$01
        ; b1:604D CMPD <<4,X
        ldy #4
        cmp (rX),y
        bne L346_
        tax
        lda z:rB
        iny
        cmp (rX),y
        sax
L346_:
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b1:6050 LBCC offscreen_exit ; inside: nothing to do
        bcs *+5
        jmp offscreen_exit
offscreen_distance:
        ; b1:6054 LDD <cam_x
        ldx z:cam_x+1
        stx z:rB
        lda z:cam_x
        ; b1:6056 TST ,S ; S+0: 0 = left, 1 = right
        tsx
        tay
        lda a:$2101+0,x
        say
        ; b1:6058 BEQ b1_loc_605D
        beq b1_loc_605D
        ; b1:605A ADDD #$0100 ; right edge
        tax
        clc
        lda z:rB
        adc #$00
        sta z:rB
        txa
        adc #$01
b1_loc_605D:
        ; b1:605D SUBD <<4,X
        tax
        sec
        lda z:rB
        ldy #5
        sbc (rX),y
        sta z:rB
        txa
        dey
        sbc (rX),y
        tax
        ; b1:605F BPL offscreen_far_test ; distance from the edge as a positive number
        bpl offscreen_far_test
        ; b1:6061 STD <<1,S
        tsx
        sta a:$2101+1,x
        ldy z:rB
        say
        sta a:$2101+2,x
        say
        ; b1:6063 LDD #$0000
        stz z:rB
        lda #$00
        ; b1:6066 SUBD <<1,S
        tsx
        tay
        sec
        lda z:rB
        sbc a:$2101+2,x
        sta z:rB
        tya
        sbc a:$2101+1,x
offscreen_far_test:
        ; b1:6068 CMPD #$0040
        cmp #$00
        bne L347_
        ldx z:rB
        cpx #$40
L347_:
        rol a
        eor #1
        ror a
        ; b1:606C BCS enemy_send_back ; near: send back
        bcc *+5
        jmp enemy_send_back
enemy_remove_offscreen:
        ; b1:606E LDA <mission ; also entered from b1:61CE
        lda z:mission
        ; b1:6070 CMPA #$03 ; mission 3 with area_no: nobody is removed
        cmp #$03
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b1:6072 BNE b1_loc_6078
        bne b1_loc_6078
        ; b1:6074 TST <area_no
        ldx z:area_no
        ; b1:6076 BNE enemy_send_back ; last area of mission 3
        beq *+5
        jmp enemy_send_back
b1_loc_6078:
        ; b1:6078 CLR ,X ; not active any more
        cla
        sta (rX)
        ; b1:607A CLR <$13,X
        ldy #19
        cla
        sta (rX),y
        ; b1:607D CLR <$15,X
        ldy #21
        cla
        sta (rX),y
        clc
        ; b1:6080 DEC enemy_count ; one enemy less
        dec a:enemy_count
        ; b1:6083 LDA <$45,X ; +$45 not 0 = came from outside the picture, counted apart
        ldy #69
        lda (rX),y
        ; b1:6086 BEQ b1_loc_608B
        beq b1_loc_608B
        ; b1:6088 DEC enemy_flag45_n
        dec a:enemy_flag45_n
b1_loc_608B:
        ; b1:608B LDA <$17,X ; b7 of +$17: its removal sets b7 of $09F2
        ldy #23
        lda (rX),y
        ; b1:608E BPL b1_loc_6098
        bpl b1_loc_6098
        ; b1:6090 LDA stage_flags ; not reached: the boss does not get $40 pixels outside
        lda a:stage_flags
        ; b1:6093 ORA #$80
        ora #$80
        ; b1:6095 STA stage_flags
        sta a:stage_flags
b1_loc_6098:
        ; b1:6098 LDA <$21,X
        ldy #33
        lda (rX),y
        ; b1:609B BEQ offscreen_exit ; empty hands
        bne *+5
        jmp offscreen_exit
        ; b1:609D LDY <$41,X ; the held item goes too, the counter of its kind is reduced
        ldy #65
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; b1:60A1 LDD #$0000
        stz z:rB
        lda #$00
        ; b1:60A4 STA ,Y ; item: record free, not carried, no holder
        sta (rY)
        ; b1:60A6 STA <$21,X
        ldy #33
        sta (rX),y
        ; b1:60A9 STA <$16,Y
        ldy #22
        sta (rY),y
        ; b1:60AC STD <$1F,Y
        ldy #31
        sta (rY),y
        tax
        lda z:rB
        iny
        sta (rY),y
        sax
        ; b1:60AF STD <$41,X ; enemy: no item
        ldy #65
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b1:60B2 LDA <$17,Y ; kind of the item; kinds 0-6 are counted
        ldy #23
        lda (rY),y
        ; b1:60B5 CMPA #$07
        cmp #$07
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b1:60B7 BCC offscreen_exit
        bcs *+5
        jmp offscreen_exit
        ; b1:60B9 LDU #item_count_offsets
        ldx #<(item_count_offsets)
        stx z:rU
        ldx #>(item_count_offsets)
        stx z:rU+1
        ; b1:60BC LDA A,U ; $FF = kind 1 or 2, not counted
        tay
        lda (rU),y
        ; b1:60BE CMPA #$FF
        cmp #$FF
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b1:60C0 BEQ offscreen_exit
        beq offscreen_exit
        ; b1:60C2 LDU #item_count_ptrs ; list of the counters
        ldx #<(item_count_ptrs)
        stx z:rU
        ldx #>(item_count_ptrs)
        stx z:rU+1
        ; b1:60C5 LDU A,U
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
        ; b1:60C7 TST ,U
        tax
        lda (rU)
        sax
        ; b1:60C9 BEQ offscreen_exit ; already 0
        beq offscreen_exit
        ; b1:60CB DEC ,U ; not reached: no enemy with a counted item got far enough outside. One item of this kind less
        tax
        lda (rU)
        dec a
        sta (rU)
        sax
        ; b1:60CD BRA offscreen_exit
        bra offscreen_exit
enemy_send_back:
        ; b1:60CF LDA <$15,X ; in the air: cannot turn
        ldy #21
        lda (rX),y
        ; b1:60D2 BITA #$40
        tax
        and #$40
        sax
        ; b1:60D4 BNE offscreen_exit
        bne offscreen_exit
        ; b1:60D6 LDA ,X
        lda (rX)
        ; b1:60D8 ANDA #$0F ; only in movement mode 1 (direction and speed)
        and #$0F
        ; b1:60DA CMPA #$01
        cmp #$01
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b1:60DC BNE offscreen_exit
        bne offscreen_exit
        ; b1:60DE LDY #return_direction_tbl ; direction by side: $40 from the left, $C0 from the right
        ldx #<(return_direction_tbl)
        stx z:rY
        ldx #>(return_direction_tbl)
        stx z:rY+1
        ; b1:60E2 LDA ,S
        tsx
        lda a:$2101+0,x
        ; b1:60E4 LDA A,Y
        tay
        lda (rY),y
        ; b1:60E6 STA <<$0D,X
        ldy #13
        sta (rX),y
        ; b1:60E8 LDA #$00
        lda #$00
        ; b1:60EA STA <$38,X ; AI mode 0
        ldy #56
        sta (rX),y
        ; b1:60ED LDA <<$0E,X
        ldy #14
        lda (rX),y
        ; b1:60EF BNE offscreen_exit ; standing: give it speed $0E
        bne offscreen_exit
        ; b1:60F1 LDA #$0E ; not reached in play: an enemy that has just left the picture is walking
        lda #$0E
        ; b1:60F3 STA <<$0E,X
        ldy #14
        sta (rX),y
        tax
offscreen_exit:
        ; b1:60F5 LEAS <<$0F,S
        php
        ply
        sty z:rT
        tay
        tsx
        txa
        clc
        adc #15
        tax
        txs
        tya
        ldy z:rT
        phy
        plp
        ; b1:60F7 PULS U,PC
        php
        ply
        sty z:rT
        plx
        stx z:rU+1
        plx
        stx z:rU
        ldy z:rT
        phy
        plp
        rts

; Mission 3: once cam_x has reached $1906, remove an enemy that is still left of x $1906. In: X enemy.
; Does not work: cam_x gets there only in the last area, where the common part removes nobody but sends back, with a side byte S+0 that was never written (bug).
enemy_drop_behind:
        ; b1:61BA PSHS U
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; b1:61BC LEAS <<-$0F,S ; same stack frame as enemy_offscreen, whose code is used
        tay
        tsx
        txa
        sec
        sbc #15
        tax
        txs
        tya
        ; b1:61BE LDD <cam_x
        ldx z:cam_x+1
        stx z:rB
        lda z:cam_x
        ; b1:61C0 CMPD #$1906
        cmp #$19
        bne L348_
        ldx z:rB
        cpx #$06
L348_:
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b1:61C4 BCS b1_loc_61D1 ; view not that far yet
        bcs offscreen_exit
        ; b1:61C6 LDD <<4,X
        ldy #5
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b1:61C8 CMPD #$1906
        cmp #$19
        bne L349_
        ldx z:rB
        cpx #$06
L349_:
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b1:61CC BCC b1_loc_61D1 ; in front of the line: keep
        bcc offscreen_exit
        ; b1:61CE JMP enemy_remove_offscreen ; not reached in play: nobody is behind the line then
        jmp enemy_remove_offscreen
