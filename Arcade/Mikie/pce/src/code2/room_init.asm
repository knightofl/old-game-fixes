; CODE2: 아케이드 코드 7BC1 - 7C49 를 옮긴 것(원본: src/main/room_init.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- draw_attract_pics: 대기 화면에서 가운데를 지우고 4x4 그림 두 개를 그린다
draw_attract_pics:
        ; 7BC1 JSR clear_play_area ; 가운데를 빈칸으로
        jsr clear_play_area
        ; 7BC4 BSR draw_pic_a ; 그림 1
        jsr draw_pic_a
        ; 7BC6 JMP loc_7C13 ; 그림 2
        jmp loc_7C13

; ---- draw_pic_a: 타일 4x4 그림 1을 VRAM에 그린다
draw_pic_a:
        ; 7BC9 LDX #vram_pic_a ; 그림 1의 위치
        ldx #<(vram_pic_a)
        stx z:rX
        ldx #>(vram_pic_a)
        stx z:rX+1
        ; 7BCC STX <tmp_51 ; 색칠할 때 쓰도록 위치를 남긴다
        ldx z:rX
        stx a:tmp_51+1
        ldx z:rX+1
        stx a:tmp_51
        ; 7BCE LDU #pic_a_tiles ; 그림 1의 타일
        ldx #<(pic_a_tiles)
        stx z:rU
        ldx #>(pic_a_tiles)
        stx z:rU+1

; ---- draw_4x4: U의 타일 16개를 X부터 4칸씩 4줄 그린다 (한 줄 간격 $20)
draw_4x4:
        ; 7BD1 LDA #$04 ; 네 줄
        lda #$04
        ; 7BD3 STA <tmp_50
        sta a:tmp_50
loc_7BD5:
        ; 7BD5 LDD ,U++ ; 한 줄의 앞 두 칸
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L234_
        inc z:rU+1
L234_:
        inc z:rU
        bne L235_
        inc z:rU+1
L235_:
        ; 7BD7 STD ,X++
        jsr vstD_X0
        inc z:rX
        bne L236_
        inc z:rX+1
L236_:
        inc z:rX
        bne L237_
        inc z:rX+1
L237_:
        ; 7BD9 LDD ,U++ ; 뒤 두 칸
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L238_
        inc z:rU+1
L238_:
        inc z:rU
        bne L239_
        inc z:rU+1
L239_:
        ; 7BDB STD ,X
        jsr vstD_X0
        ; 7BDD LEAX <$1E,X ; 다음 줄의 첫 칸으로
        tay
        clc
        lda z:rX
        adc #30
        sta z:rX
        bcc L240_
        inc z:rX+1
L240_:
        tya
        ; 7BE0 DEC <tmp_50
        dec a:tmp_50
        ; 7BE2 BNE loc_7BD5
        bne loc_7BD5
        ; 7BE4 RTS
        rts
loc_7BE7:
        ; 7BE7 LDX <tmp_51 ; 그림의 VRAM 주소에서
        ldx a:tmp_51+1
        stx z:rX
        ldx a:tmp_51
        stx z:rX+1
        ; 7BE9 LEAX >-$440,X ; $400을 빼면 색 RAM, $40을 더 빼면 두 줄 앞
        tay
        clc
        lda z:rX
        adc #<(-1088)
        sta z:rX
        lda z:rX+1
        adc #>(-1088)
        sta z:rX+1
        tya
        ; 7BED LDA #$08 ; 여백까지 여덟 줄
        lda #$08
        ; 7BEF BRA loc_7C02
        bra loc_7C02

; ---- fill_pic_margin: 그림 위아래의 두 줄씩을 B 타일로 채운다
fill_pic_margin:
        ; 7BF3 LDX <tmp_51
        ldx a:tmp_51+1
        stx z:rX
        ldx a:tmp_51
        stx z:rX+1
        ; 7BF5 LEAX <-$40,X ; 그림보다 두 줄 앞
        tay
        sec
        lda z:rX
        sbc #64
        sta z:rX
        bcs L241_
        dec z:rX+1
L241_:
        tya
        ; 7BF8 BSR fill_rows4
        jsr fill_rows4
        ; 7BFA LDX <tmp_51
        ldx a:tmp_51+1
        stx z:rX
        ldx a:tmp_51
        stx z:rX+1
        ; 7BFC LEAX >$80,X ; 그림이 끝난 다음 줄
        tay
        clc
        lda z:rX
        adc #128
        sta z:rX
        bcc L242_
        inc z:rX+1
L242_:
        tya

; ---- fill_rows4: 4칸짜리 줄을 B로 채운다 (X = 시작, $7C00은 두 줄, loc_7C02는 A줄)
fill_rows4:
        ; 7C00 LDA #$02 ; 두 줄
        lda #$02
loc_7C02:
        ; 7C02 STA <tmp_50
        sta a:tmp_50
loc_7C04:
        ; 7C04 LDA #$04 ; 한 줄에 네 칸
        lda #$04
loc_7C06:
        ; 7C06 STB ,X+ ; 한 칸 채우기
        jsr vstB_X0
        inc z:rX
        bne L243_
        inc z:rX+1
L243_:
        ; 7C08 DECA
        dec a
        ; 7C09 BNE loc_7C06
        bne loc_7C06
        ; 7C0B LEAX <$1C,X ; 다음 줄로
        tay
        clc
        lda z:rX
        adc #28
        sta z:rX
        bcc L244_
        inc z:rX+1
L244_:
        tya
        ; 7C0E DEC <tmp_50
        dec a:tmp_50
        ; 7C10 BNE loc_7C04
        bne loc_7C04
        ; 7C12 RTS
        rts
loc_7C13:
        ; 7C13 LDX #vram_pic_b ; 그림 2의 위치
        ldx #<(vram_pic_b)
        stx z:rX
        ldx #>(vram_pic_b)
        stx z:rX+1
        ; 7C16 STX <tmp_51 ; 색칠할 때 쓰도록 남긴다
        ldx z:rX
        stx a:tmp_51+1
        ldx z:rX+1
        stx a:tmp_51
        ; 7C18 LDU #pic_b_tiles ; 그림 2의 타일
        ldx #<(pic_b_tiles)
        stx z:rU
        ldx #>(pic_b_tiles)
        stx z:rU+1
        ; 7C1B BSR draw_4x4
        jsr draw_4x4
        ; 7C1D LDB #$EA ; 여백 타일 $EA
        ldx #$EA
        stx z:rB
        ; 7C1F BSR fill_pic_margin
        jsr fill_pic_margin
        ; 7C21 LDB #$C0 ; 색 $C0
        ldx #$C0
        stx z:rB
        ; 7C23 BRA loc_7BE7 ; 여백까지 여덟 줄을 칠한다
        jmp loc_7BE7

; ---- clear_play_area: 화면 가운데 13칸 x 28줄을 빈칸 타일과 색 $E0으로 채운다
clear_play_area:
        ; 7C25 LDX #vram_play_area
        ldx #<(vram_play_area)
        stx z:rX
        ldx #>(vram_play_area)
        stx z:rX+1
        ; 7C28 LEAU >-$400,X ; U = 같은 자리의 색 RAM
        clc
        lda z:rX
        adc #<(-1024)
        sta z:rU
        lda z:rX+1
        adc #>(-1024)
        sta z:rU+1
        ; 7C2C LDA #$1C ; 28줄
        lda #$1C
        ; 7C2E STA <tmp_51
        sta a:tmp_51
loc_7C30:
        ; 7C30 LDA #$0D ; 한 줄에 13칸
        lda #$0D
        ; 7C32 STA <tmp_50
        sta a:tmp_50
        ; 7C34 LDD #$6AE0 ; A = 빈칸 타일 $6A, B = 색 $E0
        ldx #$E0
        stx z:rB
        lda #$6A
loc_7C37:
        ; 7C37 STA ,X+
        jsr vstA_X0
        inc z:rX
        bne L245_
        inc z:rX+1
L245_:
        ; 7C39 STB ,U+
        jsr vstB_U0
        inc z:rU
        bne L246_
        inc z:rU+1
L246_:
        ; 7C3B DEC <tmp_50
        dec a:tmp_50
        ; 7C3D BNE loc_7C37 ; 13칸을 다 채울 때까지
        bne loc_7C37
        ; 7C3F LEAX <$13,X ; 다음 줄의 첫 칸
        tay
        clc
        lda z:rX
        adc #19
        sta z:rX
        bcc L247_
        inc z:rX+1
L247_:
        tya
        ; 7C42 LEAU <$13,U
        tay
        clc
        lda z:rU
        adc #19
        sta z:rU
        bcc L248_
        inc z:rU+1
L248_:
        tya
        ; 7C45 DEC <tmp_51 ; 줄 수만큼 되풀이
        dec a:tmp_51
        ; 7C47 BNE loc_7C30
        bne loc_7C30
        ; 7C49 RTS
        rts
