; CODE4: translated from the arcade code b5:729B - b5:734A

; Remove the items the scrolling has left behind. Runs once per pass of the stage end sequence, which walks the players to the next mission ($AEE7).
items_remove_behind:
        ; b5:729B LDA <mission
        lda z:mission
        ; b5:729D LSLA
        asl a
        ; b5:729E LDY #items_remove_tbl ; routine by mission
        ldx #<(items_remove_tbl)
        stx z:rY
        ldx #>(items_remove_tbl)
        stx z:rY+1
        ; b5:72A2 JMP [A,Y]
        tax
        jmp (T_b5_72A2,x)

; Missions 0, 2, 3: remove items more than $10 left of the camera, except those in the hand of an active object. Counters are lowered
; without a test for 0. Changes all registers.
items_remove_left:
        ; b5:72AD LEAS <<-1,S
        phx
        ; b5:72AF LDX #items ; X = item record, local = its number
        ldx #<(items)
        stx z:rX
        ldx #>(items)
        stx z:rX+1
        ; b5:72B2 CLR ,S
        tsx
        stz a:$2101+0,x
b5_loc_72B4:
        ; b5:72B4 LDA ,X ; not in use
        lda (rX)
        ; b5:72B6 BPL b5_loc_72EB
        bpl b5_loc_72EB
        ; b5:72B8 LDA <$16,X ; b7 = carried
        ldy #22
        lda (rX),y
        ; b5:72BB BPL b5_loc_72C5
        bpl b5_loc_72C5
        ; b5:72BD LDY <$1F,X ; held by an active object: keep
        ldy #31
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; b5:72C1 LDA ,Y ; holder is active: keep
        lda (rY)
        ; b5:72C3 BMI b5_loc_72EB
        bmi b5_loc_72EB
b5_loc_72C5:
        ; b5:72C5 LDD <<4,X
        ldy #5
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b5:72C7 ADDD #$0010 ; 16 pixels left of the camera
        tax
        clc
        lda z:rB
        adc #$10
        sta z:rB
        txa
        adc #$00
        ; b5:72CA CMPD <cam_x
        cmp z:cam_x
        bne L702_
        ldx z:rB
        cpx z:cam_x+1
L702_:
        ; b5:72CD BCC b5_loc_72EB ; not that far
        bcs b5_loc_72EB
        ; b5:72CF CLR ,X ; free the record
        cla
        sta (rX)
        ; b5:72D1 LDA <$17,X
        ldy #23
        lda (rX),y
        ; b5:72D4 CMPA #$07 ; counted kinds are 0 and 3-6
        cmp #$07
        ; b5:72D6 BCC b5_loc_72EB
        bcs b5_loc_72EB
        ; b5:72D8 LDY #item_counter_index
        ldx #<(item_counter_index)
        stx z:rY
        ldx #>(item_counter_index)
        stx z:rY+1
        ; b5:72DC LDA A,Y
        tay
        lda (rY),y
        ; b5:72DE CMPA #$FF ; kind without a counter
        cmp #$FF
        ; b5:72E0 BEQ b5_loc_72EB
        beq b5_loc_72EB
        ; b5:72E2 LDY #item_counter_ptrs
        ldx #<(item_counter_ptrs)
        stx z:rY
        ldx #>(item_counter_ptrs)
        stx z:rY+1
        ; b5:72E6 LDY A,Y
        tay
        lda (rY),y
        sta z:rT
        iny
        lda (rY),y
        sta z:rY
        lda z:rT
        sta z:rY+1
        ; b5:72E9 DEC ,Y ; no test for 0, unlike $6AB6
        lda (rY)
        dec a
        sta (rY)
b5_loc_72EB:
        ; b5:72EB LDB #$21 ; next record
        ldx #$21
        stx z:rB
        ; b5:72ED ABX
        tax
        clc
        lda z:rX
        adc z:rB
        sta z:rX
        bcc L703_
        inc z:rX+1
L703_:
        txa
        ; b5:72EE INC ,S
        tsx
        inc a:$2101+0,x
        ; b5:72F0 LDA ,S
        tsx
        lda a:$2101+0,x
        ; b5:72F2 CMPA #$10 ; 16 records
        cmp #$10
        ; b5:72F4 BCS b5_loc_72B4
        bcs *+5
        jmp b5_loc_72B4
        ; b5:72F6 LEAS <<1,S
        plx
        ; b5:72F8 RTS
        rol a
        eor #1
        ror a
        rts

; Mission 1: remove items whose place in the picture (Y+Z) is more than $110 above cam_y, just above the upper edge. Otherwise as above.
items_remove_above:
        ; b5:72F9 LEAS <<-4,S
        phx
        phx
        phx
        phx
        ; b5:72FB LDX #items ; X = item record
        ldx #<(items)
        stx z:rX
        ldx #>(items)
        stx z:rX+1
        ; b5:72FE CLR ,S
        tsx
        stz a:$2101+0,x
b5_loc_7300:
        ; b5:7300 LDA ,X ; not in use
        lda (rX)
        ; b5:7302 BPL b5_loc_733D
        bmi *+5
        jmp b5_loc_733D
        ; b5:7304 LDA <$16,X ; b7 = carried
        ldy #22
        lda (rX),y
        ; b5:7307 BPL b5_loc_7311
        bpl b5_loc_7311
        ; b5:7309 LDY <$1F,X
        ldy #31
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; b5:730D LDA ,Y ; holder is active: keep
        lda (rY)
        ; b5:730F BMI b5_loc_733D
        bpl *+5
        jmp b5_loc_733D
b5_loc_7311:
        ; b5:7311 LDD <<8,X ; height + depth
        ldy #9
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b5:7313 ADDD <<6,X
        tax
        clc
        lda z:rB
        ldy #7
        adc (rX),y
        sta z:rB
        txa
        dey
        adc (rX),y
        ; b5:7315 STD <<1,S
        tsx
        sta a:$2101+1,x
        ldy z:rB
        say
        sta a:$2101+2,x
        say
        ; b5:7317 LDD <cam_y ; upper edge of the picture + 16
        ldx z:cam_y+1
        stx z:rB
        lda z:cam_y
        ; b5:7319 ADDD #$0110
        tax
        clc
        lda z:rB
        adc #$10
        sta z:rB
        txa
        adc #$01
        ; b5:731C CMPD <<1,S
        tsx
        cmp a:$2101+1,x
        bne L704_
        tay
        lda z:rB
        cmp a:$2101+2,x
        say
L704_:
        ; b5:731F BCC b5_loc_733D ; lower than that: keep
        bcs b5_loc_733D
        ; b5:7321 CLR ,X ; free the record
        cla
        sta (rX)
        ; b5:7323 LDA <$17,X
        ldy #23
        lda (rX),y
        ; b5:7326 CMPA #$07 ; counted kinds are 0 and 3-6
        cmp #$07
        ; b5:7328 BCC b5_loc_733D
        bcs b5_loc_733D
        ; b5:732A LDY #item_counter_index
        ldx #<(item_counter_index)
        stx z:rY
        ldx #>(item_counter_index)
        stx z:rY+1
        ; b5:732E LDA A,Y
        tay
        lda (rY),y
        ; b5:7330 CMPA #$FF ; kind without a counter; the only items left here are kinds 1, 2 and $0D
        cmp #$FF
        ; b5:7332 BEQ b5_loc_733D
        beq b5_loc_733D
        ; b5:7334 LDY #item_counter_ptrs ; rare: a counted item lies above the picture at the end of mission 1
        ldx #<(item_counter_ptrs)
        stx z:rY
        ldx #>(item_counter_ptrs)
        stx z:rY+1
        ; b5:7338 LDY A,Y
        tay
        lda (rY),y
        sta z:rT
        iny
        lda (rY),y
        sta z:rY
        lda z:rT
        sta z:rY+1
        ; b5:733B DEC ,Y
        lda (rY)
        dec a
        sta (rY)
b5_loc_733D:
        ; b5:733D LDB #$21 ; next record
        ldx #$21
        stx z:rB
        ; b5:733F ABX
        tax
        clc
        lda z:rX
        adc z:rB
        sta z:rX
        bcc L705_
        inc z:rX+1
L705_:
        txa
        ; b5:7340 INC ,S
        tsx
        inc a:$2101+0,x
        ; b5:7342 LDA ,S
        tsx
        lda a:$2101+0,x
        ; b5:7344 CMPA #$10 ; 16 records
        cmp #$10
        ; b5:7346 BCS b5_loc_7300
        bcs *+5
        jmp b5_loc_7300
        ; b5:7348 LEAS <<4,S
        plx
        plx
        plx
        plx
        ; b5:734A RTS
        rol a
        eor #1
        ror a
        rts
