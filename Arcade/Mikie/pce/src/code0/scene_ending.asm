; CODE0: 아케이드 코드 C089 - C0D1 를 옮긴 것(원본: src/main/scene_ending.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- demo_game_over_blink: 게임 중이 아니면(데모) GAME OVER를 16프레임마다 켰다 껐다 한다
; 방 0의 추적자 처리($A727)와 방 시작 연출($913D)에서 부른다.
demo_game_over_blink:
        ; C089 TST <game_active ; 실제 게임이면 하지 않는다
        ldx a:game_active
        ; C08B BNE loc_C0D1
        beq *+5
        jmp loc_C0D1
        ; C08D LDB <frame_lo ; 프레임 번호가
        ldx a:frame_lo
        stx z:rB
        ; C08F BITB #$0F
        lda z:rB
        and #$0F
        ; C091 BEQ loc_C0D1 ; 16의 배수일 때만 건너뛴다
        bne *+5
        jmp loc_C0D1
        ; C093 LDX #vram_demo_over ; 쓸 자리
        ldx #<(vram_demo_over)
        stx z:rX
        ldx #>(vram_demo_over)
        stx z:rX+1
        ; C096 LDA #$D0 ; 색 속성 (스프라이트보다 앞)
        lda #$D0
        ; C098 BITB #$10 ; 16프레임마다 번갈아
        tax
        lda z:rB
        and #$10
        sax
        ; C09A BEQ over_show ; 글자를 보일 차례
        beq over_show
        ; C09C LDB #$09 ; 빈칸 아홉 개
        ldx #$09
        stx z:rB
        ; C09E STB <tmp_50
        ldx z:rB
        stx a:tmp_50
        ; C0A0 LDB #$10 ; 빈칸 타일
        ldx #$10
        stx z:rB
over_erase:
        ; C0A2 STB ,X
        jsr vstB_X0
        ; C0A4 STA >-$400,X ; 색 RAM에 색
        ldx #$00
        ldy #$FC
        jsr vstA_X
        ; C0A8 LEAX <$20,X ; 다음 글자 자리
        tay
        clc
        lda z:rX
        adc #32
        sta z:rX
        bcc L586_
        inc z:rX+1
L586_:
        tya
        ; C0AB DEC <tmp_50
        dec a:tmp_50
        ; C0AD BNE over_erase
        bne over_erase
        ; C0AF RTS
        rts
over_show:
        ; C0B0 LDU #demo_over_tiles ; 글자 타일 목록
        ldx #<(demo_over_tiles)
        stx z:rU
        ldx #>(demo_over_tiles)
        stx z:rU+1
        ; C0B3 LDB #$02 ; 두 낱말
        ldx #$02
        stx z:rB
        ; C0B5 STB <tmp_50
        ldx z:rB
        stx a:tmp_50
over_word:
        ; C0B7 LDB #$04 ; 네 글자씩
        ldx #$04
        stx z:rB
        ; C0B9 STB <tmp_51
        ldx z:rB
        stx a:tmp_51
over_char:
        ; C0BB LDB ,U+ ; 다음 글자
        tax
        lda (rU)
        sta z:rB
        sax
        inc z:rU
        bne L587_
        inc z:rU+1
L587_:
        ; C0BD STB ,X ; 비디오 RAM에 글자
        jsr vstB_X0
        ; C0BF STA >-$400,X ; 색 RAM에 색
        ldx #$00
        ldy #$FC
        jsr vstA_X
        ; C0C3 LEAX <$20,X ; 다음 자리
        tay
        clc
        lda z:rX
        adc #32
        sta z:rX
        bcc L588_
        inc z:rX+1
L588_:
        tya
        ; C0C6 DEC <tmp_51
        dec a:tmp_51
        ; C0C8 BNE over_char
        bne over_char
        ; C0CA LEAX <$20,X ; 낱말 사이 한 칸
        tay
        clc
        lda z:rX
        adc #32
        sta z:rX
        bcc L589_
        inc z:rX+1
L589_:
        tya
        ; C0CD DEC <tmp_50
        dec a:tmp_50
        ; C0CF BNE over_word
        bne over_word
loc_C0D1:
        ; C0D1 RTS
        rts
JT_6899:
        jmp (T_6899,x)
JT_69A1:
        jmp (T_69A1,x)
JT_8308:
        jmp (T_8308,x)
JT_867B:
        jmp (T_867B,x)
JT_ADE1:
        jmp (T_ADE1,x)
JT_AF2D:
        jmp (T_AF2D,x)
JT_B3FF:
        jmp (T_B3FF,x)
JT_AF0A:
        jmp (T_AF0A,x)
JT_B45B:
        jmp (T_B45B,x)
JT_B5C4:
        jmp (T_B5C4,x)
JT_B6E1:
        jmp (T_B6E1,x)
JT_B81B:
        jmp (T_B81B,x)
JT_B871:
        jmp (T_B871,x)
