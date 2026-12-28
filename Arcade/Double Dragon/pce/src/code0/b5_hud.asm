; CODE0: translated from the arcade code b5:6447 - b5:66C9

; Print BCD number A of number_fields. Work area U: +8 colour, +9 not 0 = skip the first nibble, +$0A leading zeros still to blank,
; +$0B bytes, +$0E byte index; +2 and +$0C cleared for text_put_char
print_number:
        ; b5:6447 PSHS U,Y,X,DP,B,A,CC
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
        phx
        ldx z:rB
        phx
        pha
        ldy z:rT
        phy
        ; b5:6449 LEAS <<-$0F,S ; work area as in text_print, U points at it
        tay
        tsx
        txa
        sec
        sbc #15
        tax
        txs
        tya
        ; b5:644B TFR S,U
        tsx
        inx
        stx z:rU
        ldx #$21
        stx z:rU+1
        ; b5:644D STA <<7,U ; no erase: A is below $80
        ldy #7
        sta (rU),y
        ; b5:644F CLR <<2,U ; no delay, no tile offset
        ldy #2
        tax
        cla
        sta (rU),y
        sax
        ; b5:6451 CLR <<$0C,U
        ldy #12
        tax
        cla
        sta (rU),y
        sax
        ; b5:6453 CLR <<$0D,U
        ldy #13
        tax
        cla
        sta (rU),y
        sax
        ; b5:6455 LDB #$06 ; 6 bytes per field
        ldx #$06
        stx z:rB
        ; b5:6457 MUL
        jsr mul8
        ; b5:6458 ADDD #number_fields
        tax
        clc
        lda z:rB
        adc #<(number_fields)
        sta z:rB
        txa
        adc #>(number_fields)
        ; b5:645B TFR D,Y
        ldx z:rB
        stx z:rY
        sta z:rY+1
        ; b5:645D LDX ,Y++ ; X = VRAM address
        lda (rY)
        sta z:rX+1
        ldy #1
        lda (rY),y
        sta z:rX
        inc z:rY
        bne L626_
        inc z:rY+1
L626_:
        inc z:rY
        bne L627_
        inc z:rY+1
L627_:
        ; b5:645F LDA ,Y+ ; number of digits
        lda (rY)
        inc z:rY
        bne L628_
        inc z:rY+1
L628_:
        ; b5:6461 STA <<$0A,U
        ldy #10
        sta (rU),y
        ; b5:6463 DEC <<$0A,U ; blank zeros in front, but not the last digit
        ldy #10
        tax
        lda (rU),y
        dec a
        sta (rU),y
        sax
        ; b5:6465 LSRA  ; an odd digit count starts with the low nibble
        lsr a
        ; b5:6466 PSHS CC ; C = odd number of digits
        php
        ; b5:6468 ADCA #$00 ; bytes = (digits + 1) / 2
        adc #$00
        ; b5:646A STA <<$0B,U
        ldy #11
        sta (rU),y
        ; b5:646C CLR <<$0E,U
        ldy #14
        cla
        sta (rU),y
        clc
        ; b5:646E PSHS X
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ; b5:6470 LDX ,Y++ ; address of the number
        lda (rY)
        sta z:rX+1
        ldy #1
        lda (rY),y
        sta z:rX
        inc z:rY
        bne L629_
        inc z:rY+1
L629_:
        inc z:rY
        bne L630_
        inc z:rY+1
L630_:
        ; b5:6472 LDA ,Y ; only b2-0 are used
        lda (rY)
        ; b5:6474 ANDA #$07
        and #$07
        ; b5:6476 STA ,U ; written, never read
        sta (rU)
        ; b5:6478 RORA  ; colour to b7-5, as in text_print
        ror a
        ; b5:6479 RORA
        ror a
        ; b5:647A RORA
        ror a
        ; b5:647B RORA
        ror a
        ; b5:647C ANDA #$E0
        and #$E0
        ; b5:647E STA <<8,U
        ldy #8
        sta (rU),y
        ; b5:6480 TFR X,Y ; Y = number, X = VRAM address again
        ldx z:rX
        stx z:rY
        ldx z:rX+1
        stx z:rY+1
        ; b5:6482 PULS X
        plx
        stx z:rX+1
        plx
        stx z:rX
        ; b5:6484 CLRA  ; A = 0: start with the high nibble
        cla
        ; b5:6485 PULS CC
        plp
        ; b5:6487 BCC b5_loc_648A
        bcc b5_loc_648A
        ; b5:6489 COMA  ; $FF: start with the low nibble; only the unused one digit fields 7 and 8 need it
        eor #$FF
b5_loc_648A:
        ; b5:648A STA <<9,U
        ldy #9
        sta (rU),y
b5_loc_648C:
        ; b5:648C LDA <<$0E,U ; next byte of the number
        ldy #14
        lda (rU),y
        ; b5:648E LDB A,Y
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; b5:6490 TST <<9,U ; b7: high nibble is not part of the number
        ldy #9
        tax
        lda (rU),y
        sax
        ; b5:6492 BMI b5_loc_649E
        bmi b5_loc_649E
        ; b5:6494 TFR B,A ; keep the byte for the low nibble
        lda z:rB
        ; b5:6496 LSRB
        lsr z:rB
        ; b5:6497 LSRB
        lsr z:rB
        ; b5:6498 LSRB
        lsr z:rB
        ; b5:6499 LSRB
        lsr z:rB
        ; b5:649A BSR print_digit ; high nibble
        jsr print_digit
        ; b5:649C TFR A,B
        sta z:rB
b5_loc_649E:
        ; b5:649E BSR print_digit ; low nibble
        jsr print_digit
        ; b5:64A0 CLR <<9,U ; only the first byte can be halved
        ldy #9
        cla
        sta (rU),y
        ; b5:64A2 INC <<$0E,U
        ldy #14
        lda (rU),y
        inc a
        sta (rU),y
        ; b5:64A4 LDA <<$0E,U
        ldy #14
        lda (rU),y
        ; b5:64A6 CMPA <<$0B,U ; count the bytes
        ldy #11
        cmp (rU),y
        ; b5:64A8 BCS b5_loc_648C
        bcc b5_loc_648C
        ; b5:64AA LEAS <<$0F,S
        tay
        tsx
        txa
        clc
        adc #15
        tax
        txs
        tya
        ; b5:64AC PULS CC,A,B,DP,X,Y,U,PC
        ply
        sty z:rT
        pla
        plx
        stx z:rB
        plx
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

; Print the low nibble of B, or a space while only leading zeros were seen; the last digit is always printed
print_digit:
        ; b5:64AE PSHS A
        pha
        ; b5:64B0 ANDB #$0F
        lda z:rB
        and #$0F
        sta z:rB
        ; b5:64B2 ADDB #$30 ; character 0-9
        lda z:rB
        clc
        adc #$30
        sta z:rB
        ; b5:64B4 CMPB #$30
        ldx z:rB
        cpx #$30
        ; b5:64B6 BEQ b5_loc_64BA
        beq b5_loc_64BA
        ; b5:64B8 CLR <<$0A,U ; a digit other than 0: no more blanking
        ldy #10
        cla
        sta (rU),y
b5_loc_64BA:
        ; b5:64BA LDA <<$0A,U ; zeros left to blank
        ldy #10
        lda (rU),y
        ; b5:64BC BEQ b5_loc_64C2
        beq b5_loc_64C2
        ; b5:64BE DEC <<$0A,U ; one leading zero less to blank
        ldy #10
        lda (rU),y
        dec a
        sta (rU),y
        ; b5:64C0 LDB #$20 ; leading zero: print a space
        ldx #$20
        stx z:rB
b5_loc_64C2:
        ; b5:64C2 JSR text_put_char
        jsr text_put_char
        ; b5:64C5 PULS A,PC
        pla
        rts

; Run the clock, once per pass from $8397. Stops when b7 of stage_flags is set (final enemy gone) or the time is over; prints TIME OVER at zero.
; The players are killed by player_time_over, which looks at clock_hi and clock_lo itself.
clock_update:
        ; b5:6568 LDA stage_flags
        lda a:stage_flags
        ; b5:656B BMI b5_loc_65C8 ; final enemy gone
        bpl *+5
        jmp b5_loc_65C8
        ; b5:656D LDA clock_flags ; b7: TIME OVER is shown, nothing more to do
        lda a:clock_flags
        ; b5:6570 BMI b5_loc_65C8
        bpl *+5
        jmp b5_loc_65C8
        ; b5:6572 JSR clock_tick ; C = 1: no time left
        jsr clock_tick
        ; b5:6575 BCC b5_loc_6584
        bcc b5_loc_6584
        ; b5:6577 LDA clock_flags ; say it once
        lda a:clock_flags
        ; b5:657A ORA #$80
        ora #$80
        ; b5:657C STA clock_flags
        sta a:clock_flags
        ; b5:657F LDA #$1F ; TIME OVER
        lda #$1F
        ; b5:6581 JSR text_print
        jsr text_print
b5_loc_6584:
        ; b5:6584 LDA clock_ticks ; redraw only when the value has just changed
        lda a:clock_ticks
        ; b5:6587 LBNE b5_loc_65C8 ; ticks are 0 only when a count has just ended (or in the pass after clock_init)
        beq *+5
        jmp b5_loc_65C8

; Draw the two clock digits in row 4, columns 17 and 18, with tiles two rows high
clock_draw:
        ; b5:658B LDA clock_lo
        lda a:clock_lo
        ; b5:658E TFR A,B ; split the BCD byte: A tens, B units
        sta z:rB
        ; b5:6590 LSRA
        lsr a
        ; b5:6591 LSRA
        lsr a
        ; b5:6592 LSRA
        lsr a
        ; b5:6593 LSRA
        lsr a
        ; b5:6594 ANDA #$0F
        and #$0F
        ; b5:6596 STA clock_tens ; kept for the number fields 7 and 8, which nobody prints
        sta a:clock_tens
        ; b5:6599 ANDB #$0F
        lda z:rB
        and #$0F
        sta z:rB
        ; b5:659B STB clock_units
        ldx z:rB
        stx a:clock_units
        ; b5:659E LDA clock_tens ; tens
        lda a:clock_tens
        ; b5:65A1 LDX #tall_digits
        ldx #<(tall_digits)
        stx z:rX
        ldx #>(tall_digits)
        stx z:rX+1
        ; b5:65A4 LSLA  ; two tiles per digit
        asl a
        ; b5:65A5 LEAX A,X
        clx
        tay
        bpl L637_
        dex
L637_:
        clc
        adc z:rX
        sta z:rX
        txa
        adc z:rX+1
        sta z:rX+1
        ; b5:65A7 LDA #$00 ; colour 0
        lda #$00
        ; b5:65A9 LDB ,X+ ; upper half: row 4, column 17
        tax
        lda (rX)
        sta z:rB
        sax
        inc z:rX
        bne L638_
        inc z:rX+1
L638_:
        ; b5:65AB STD fg_vram+$122
        sta a:fg_vram+$122
        ldx z:rB
        stx a:fg_vram+$122+1
        ; b5:65AE LDB ,X+ ; lower half: row 5
        tax
        lda (rX)
        sta z:rB
        sax
        inc z:rX
        bne L639_
        inc z:rX+1
L639_:
        ; b5:65B0 STD fg_vram+$162
        sta a:fg_vram+$162
        ldx z:rB
        stx a:fg_vram+$162+1
        ; b5:65B3 LDA clock_units ; units
        lda a:clock_units
        ; b5:65B6 LSLA
        asl a
        ; b5:65B7 LDX #tall_digits
        ldx #<(tall_digits)
        stx z:rX
        ldx #>(tall_digits)
        stx z:rX+1
        ; b5:65BA LEAX A,X
        php
        clx
        tay
        bpl L640_
        dex
L640_:
        clc
        adc z:rX
        sta z:rX
        txa
        adc z:rX+1
        sta z:rX+1
        plp
        ; b5:65BC LDA #$00
        lda #$00
        ; b5:65BE LDB ,X+ ; upper half: row 4, column 18
        tax
        lda (rX)
        sta z:rB
        sax
        inc z:rX
        bne L641_
        inc z:rX+1
L641_:
        ; b5:65C0 STD fg_vram+$124
        sta a:fg_vram+$124
        ldx z:rB
        stx a:fg_vram+$124+1
        ; b5:65C3 LDB ,X+ ; lower half: row 5
        tax
        lda (rX)
        sta z:rB
        sax
        inc z:rX
        bne L642_
        inc z:rX+1
L642_:
        ; b5:65C5 STD fg_vram+$164
        sta a:fg_vram+$164
        ldx z:rB
        stx a:fg_vram+$164+1
b5_loc_65C8:
        ; b5:65C8 RTS
        rts

; Count down on every second pass. Out: C = 1 when no time is left. clock_ticks = 0 when the value has changed
clock_tick:
        ; b5:65C9 LDA <frame_count
        lda z:frame_count
        ; b5:65CB ANDA #$01
        and #$01
        ; b5:65CD BEQ b5_loc_6605 ; even pass: C = 0
        beq b5_loc_6605
        ; b5:65CF INC clock_ticks ; passes / 2 since the last count
        inc a:clock_ticks
        ; b5:65D2 LDA <difficulty
        lda z:difficulty
        ; b5:65D4 LDY #clock_rates
        ldx #<(clock_rates)
        stx z:rY
        ldx #>(clock_rates)
        stx z:rY+1
        ; b5:65D8 LDB A,Y ; ticks per count, fewer with a higher difficulty index
        tay
        lda (rY),y
        sta z:rB
        ; b5:65DA CMPB clock_ticks ; not reached yet
        ldx z:rB
        cpx a:clock_ticks
        ; b5:65DD BCC b5_loc_65FD
        bcs b5_loc_65FD
        ; b5:65DF CLR clock_ticks ; one count is over: 322, 290, 242 or 194 passes
        stz a:clock_ticks
        ; b5:65E2 LDA clock_lo
        lda a:clock_lo
        ; b5:65E5 ADDA #$99 ; BCD minus 1
        sed
        clc
        adc #$99
        cld
        ; b5:65E7 DAA
        ; b5:65E8 STA clock_lo
        sta a:clock_lo
        ; b5:65EB CMPA #$99 ; borrow from the high byte, 59 follows 00
        cmp #$99
        ; b5:65ED BNE b5_loc_65FD
        bne b5_loc_65FD
        ; b5:65EF LDA #$59 ; never run: clock_hi is always 0, the clock ends before a borrow
        lda #$59
        ; b5:65F1 STA clock_lo
        sta a:clock_lo
        ; b5:65F4 LDA clock_hi
        lda a:clock_hi
        ; b5:65F7 ADDA #$99 ; BCD minus 1
        sed
        clc
        adc #$99
        cld
        ; b5:65F9 DAA
        ; b5:65FA STA clock_hi
        sta a:clock_hi
b5_loc_65FD:
        ; b5:65FD LDD clock_hi ; both bytes 0: time over
        ldx a:clock_hi+1
        stx z:rB
        lda a:clock_hi
        tax
        ora z:rB
        sax
        ; b5:6600 BNE b5_loc_6605
        bne b5_loc_6605
        ; b5:6602 ORCC #$01
        sec
        ; b5:6604 RTS
        rts
b5_loc_6605:
        ; b5:6605 ANDCC #$FE ; time left: C = 0
        clc
        ; b5:6607 RTS
        rts

; Draw the energy bars of both players
hud_draw_energy:
        ; b5:6664 LDA p1_energy ; player 1
        lda a:p1_energy
        ; b5:6667 STA <tmp0
        sta z:tmp0
        ; b5:6669 LDA #$C0 ; colour 6
        lda #$C0
        ; b5:666B STA <tmp3
        sta z:tmp3
        ; b5:666D LDD #$1F4A ; row 29, column 5
        ldx #$4A
        stx z:rB
        lda #$1F
        ; b5:6670 STD <tmp1
        sta z:tmp1
        ldx z:rB
        stx z:tmp1+1
        ; b5:6672 JSR energy_bar_draw
        jsr energy_bar_draw
        ; b5:6675 LDA p2_energy ; player 2
        lda a:p2_energy
        ; b5:6678 STA <tmp0
        sta z:tmp0
        ; b5:667A LDA #$00 ; colour 0
        lda #$00
        ; b5:667C STA <tmp3
        sta z:tmp3
        ; b5:667E LDD #$1F72 ; row 29, column 25
        ldx #$72
        stx z:rB
        lda #$1F
        ; b5:6681 STD <tmp1
        sta z:tmp1
        ldx z:rB
        stx z:tmp1+1
        ; b5:6683 JSR energy_bar_draw
        jsr energy_bar_draw
        ; b5:6686 RTS
        rts

; Draw one energy bar of 5 tiles. In: tmp0 = energy, tmp1/2 = VRAM address, tmp3 = colour byte. X and U kept
energy_bar_draw:
        ; b5:6687 PSHS U,X
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; b5:6689 LEAS <<-2,S
        phx
        phx
        ; b5:668B LDA <tmp0
        lda z:tmp0
        ; b5:668D JSR energy_to_segments
        jsr energy_to_segments
        ; b5:6690 STB ,S ; full tiles still to draw
        tsx
        lda z:rB
        sta a:$2101+0,x
        ; b5:6692 LDU <tmp1
        ldx z:tmp1+1
        stx z:rU
        ldx z:tmp1
        stx z:rU+1
        ; b5:6694 LDA #$05 ; tiles still to draw
        lda #$05
        ; b5:6696 STA <<1,S
        tsx
        sta a:$2101+1,x
        ; b5:6698 LDA <tmp3
        lda z:tmp3
        ; b5:669A TST ,S ; no energy: 5 empty tiles
        tsx
        tay
        lda a:$2101+0,x
        say
        ; b5:669C BEQ b5_loc_66AC
        beq b5_loc_66AC
        ; b5:669E LDB #$61 ; full tile
        ldx #$61
        stx z:rB
b5_loc_66A0:
        ; b5:66A0 STD ,U++
        sta (rU)
        tax
        lda z:rB
        ldy #1
        sta (rU),y
        sax
        inc z:rU
        bne L649_
        inc z:rU+1
L649_:
        inc z:rU
        bne L650_
        inc z:rU+1
L650_:
        ; b5:66A2 DEC <<1,S
        tsx
        dec a:$2101+1,x
        ; b5:66A4 DEC ,S
        tsx
        dec a:$2101+0,x
        ; b5:66A6 BNE b5_loc_66A0
        bne b5_loc_66A0
        ; b5:66A8 TST <<1,S ; no empty tiles
        tsx
        tay
        lda a:$2101+1,x
        say
        ; b5:66AA BEQ b5_loc_66B4
        beq b5_loc_66B4
b5_loc_66AC:
        ; b5:66AC LDB #$60 ; empty tile
        ldx #$60
        stx z:rB
b5_loc_66AE:
        ; b5:66AE STD ,U++
        sta (rU)
        tax
        lda z:rB
        ldy #1
        sta (rU),y
        sax
        inc z:rU
        bne L651_
        inc z:rU+1
L651_:
        inc z:rU
        bne L652_
        inc z:rU+1
L652_:
        ; b5:66B0 DEC <<1,S
        tsx
        dec a:$2101+1,x
        ; b5:66B2 BNE b5_loc_66AE
        bne b5_loc_66AE
b5_loc_66B4:
        ; b5:66B4 LEAS <<2,S
        plx
        plx
        ; b5:66B6 PULS X,U,PC
        plx
        stx z:rU+1
        plx
        stx z:rU
        rts

; B = energy A / 10 + 1, 5 at most; 0 only when A is 0. The start value $35 fills the bar.
energy_to_segments:
        ; b5:66B8 CLRB
        stz z:rB
        clc
        ; b5:66B9 TSTA  ; dead: nothing lit
        tax
        ; b5:66BA BEQ b5_loc_66C9
        beq b5_loc_66C9
b5_loc_66BC:
        ; b5:66BC INCB
        inc z:rB
        ; b5:66BD CMPB #$05
        ldx z:rB
        cpx #$05
        rol a
        eor #1
        ror a
        ; b5:66BF BCS b5_loc_66C5
        bcs b5_loc_66C5
        ; b5:66C1 LDB #$05 ; limit of the bar
        ldx #$05
        stx z:rB
        ; b5:66C3 BRA b5_loc_66C9
        bra b5_loc_66C9
b5_loc_66C5:
        ; b5:66C5 SUBA #$0A ; next 10 units
        sec
        sbc #$0A
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:66C7 BPL b5_loc_66BC ; signed test, fine because the energy never exceeds $40
        bpl b5_loc_66BC
b5_loc_66C9:
        ; b5:66C9 RTS
        rts
