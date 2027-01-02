; CODE0: 아케이드 코드 D343 - D398 를 옮긴 것(원본: src/main/enemy_common.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; x 방향으로 왕복: 속도 += 가속도(+6). 한계(+$1E)에서 가속도가 반대로 바뀐다. 그다음 이동.
enemy_swing_x_move:
        ; D343 LDD <<6,X
        ldy #7
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; D345 ADDD <<-2,X ; x 속도
        tax
        clc
        lda z:rX
        adc #<(-2)
        sta z:rP
        lda z:rX+1
        adc #>(-2)
        sta z:rP+1
        txa
        tax
        clc
        lda z:rB
        ldy #1
        adc (rP),y
        sta z:rB
        txa
        dey
        adc (rP),y
        ; D347 STD <<-2,X
        tax
        clc
        lda z:rX
        adc #<(-2)
        sta z:rP
        lda z:rX+1
        adc #>(-2)
        sta z:rP+1
        txa
        sta (rP)
        tax
        lda z:rB
        ldy #1
        sta (rP),y
        sax
        tax
        ; D349 BPL loc_D350 ; 절댓값
        bpl loc_D350
        ; D34B COMA
        eor #$FF
        ; D34C COMB
        tax
        lda z:rB
        eor #$FF
        sta z:rB
        sax
        ; D34D ADDD #$0001
        tax
        clc
        lda z:rB
        adc #$01
        sta z:rB
        txa
        adc #$00
loc_D350:
        ; D350 CMPD <$1E,X ; 한계에 도달했는가?
        ldy #30
        cmp (rX),y
        bne L575_
        tax
        lda z:rB
        iny
        cmp (rX),y
        sax
L575_:
        ; D354 BCS enemy_move
        bcs *+5
        jmp enemy_move
        ; D356 LDD <<6,X ; 가속도를 뒤집는다
        ldy #7
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; D358 COMA
        eor #$FF
        ; D359 COMB
        tax
        lda z:rB
        eor #$FF
        sta z:rB
        sax
        ; D35A ADDD #$0001
        tax
        clc
        lda z:rB
        adc #$01
        sta z:rB
        txa
        adc #$00
        ; D35D STD <<6,X
        ldy #6
        sta (rX),y
        tax
        lda z:rB
        iny
        sta (rX),y
        sax
        ; D35F BRA enemy_move
        jmp enemy_move

; y 방향으로 왕복: y 속도와 가속도 +$12 로 같은 일을 한다.
enemy_swing_y_move:
        ; D361 LDD <$12,X
        ldy #19
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; D364 ADDD ,X ; y 속도
        tax
        clc
        lda z:rB
        ldy #1
        adc (rX),y
        sta z:rB
        txa
        dey
        adc (rX),y
        ; D366 STD ,X
        sta (rX)
        tax
        lda z:rB
        ldy #1
        sta (rX),y
        sax
        tax
        ; D368 BPL loc_D36F ; 절댓값
        bpl loc_D36F
        ; D36A COMA
        eor #$FF
        ; D36B COMB
        tax
        lda z:rB
        eor #$FF
        sta z:rB
        sax
        ; D36C ADDD #$0001
        tax
        clc
        lda z:rB
        adc #$01
        sta z:rB
        txa
        adc #$00
loc_D36F:
        ; D36F CMPD <$1E,X ; 한계에 도달했는가?
        ldy #30
        cmp (rX),y
        bne L576_
        tax
        lda z:rB
        iny
        cmp (rX),y
        sax
L576_:
        ; D373 BCS enemy_move
        bcs *+5
        jmp enemy_move
        ; D375 LDD <$12,X ; 가속도를 뒤집는다
        ldy #19
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; D378 COMA
        eor #$FF
        ; D379 COMB
        tax
        lda z:rB
        eor #$FF
        sta z:rB
        sax
        ; D37A ADDD #$0001
        tax
        clc
        lda z:rB
        adc #$01
        sta z:rB
        txa
        adc #$00
        ; D37D STD <$12,X
        ldy #18
        sta (rX),y
        tax
        lda z:rB
        iny
        sta (rX),y
        sax
        ; D380 BRA enemy_move
        bra enemy_move

; 가속도 +6(x)과 +$12 (y)를 속도에 더한 뒤 이동한다.
enemy_accel_xy_move:
        ; D382 LDD <<6,X
        ldy #7
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; D384 ADDD <<-2,X ; x 속도
        tax
        clc
        lda z:rX
        adc #<(-2)
        sta z:rP
        lda z:rX+1
        adc #>(-2)
        sta z:rP+1
        txa
        tax
        clc
        lda z:rB
        ldy #1
        adc (rP),y
        sta z:rB
        txa
        dey
        adc (rP),y
        ; D386 STD <<-2,X
        tax
        clc
        lda z:rX
        adc #<(-2)
        sta z:rP
        lda z:rX+1
        adc #>(-2)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y

; 가속도 +$12 를 y 속도에 더한 뒤(낙하) 이동한다.
enemy_accel_y_move:
        ; D388 LDD <$12,X
        ldy #19
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; D38B ADDD ,X ; y 속도
        tax
        clc
        lda z:rB
        ldy #1
        adc (rX),y
        sta z:rB
        txa
        dey
        adc (rX),y
        ; D38D STD ,X
        sta (rX)
        tax
        lda z:rB
        ldy #1
        sta (rX),y
        sax

; 속도를 위치에 더한다: x += 워드 -2, y += 워드 0, 프레임마다 8.8 픽셀.
enemy_move:
        ; D38F STA <saved_a
        sta z:saved_a
        ; D391 LDA #$0B
        lda #$0B
        ; D393 STA IO_BANKSWITCH
        jsr setbank
        ; D396 LDA <saved_a
        lda z:saved_a
        ; D398 JMP en_move ; 코드는 뱅크 B에 있다
        jmp en_move
