; CODE4: 아케이드 코드 A894 - A9DC 를 옮긴 것(원본: src/main/teacher.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- teacher_scold: teacher_step 2. 주인공 옆에 서서 머리 위에 표시를 깜박인다
teacher_scold:
        ; A894 LDU #sub1_ix ; 머리 위 표시
        ldx #<(sub1_ix)
        stx z:rU
        ldx #>(sub1_ix)
        stx z:rU+1
        ; A897 DEC teacher_timer ; 남은 시간
        dec a:teacher_timer
        ; A89A BNE show_teacher_mark
        bne show_teacher_mark
        ; A89C CLR <<-$10,U ; 표시를 지운다
        tax
        clc
        lda z:rU
        adc #<(-16)
        sta z:rP
        lda z:rU+1
        adc #>(-16)
        sta z:rP+1
        txa
        cla
        sta (rP)
        ; A89E INC teacher_step ; 칠판으로 돌아가는 단계
        inc a:teacher_step
        ; A8A1 RTS
        rts

; ---- show_teacher_mark: 객체 X의 머리 위에 표시 U를 16프레임 간격으로 깜박인다
; 잔기 상실 화면($69F7)에서도 sub0을 표시로 써서 부른다.
show_teacher_mark:
        ; A8A2 LDA <frame_lo
        lda a:frame_lo
        ; A8A4 ANDA #$10 ; 16프레임 켜고 16프레임 끈다
        and #$10
        ; A8A6 STA <<-$10,U
        tax
        clc
        lda z:rU
        adc #<(-16)
        sta z:rP
        lda z:rU+1
        adc #>(-16)
        sta z:rP+1
        txa
        sta (rP)
        ; A8A8 LDD #$A270 ; 표시 타일 $A2, 속성 $70
        ldx #$70
        stx z:rB
        lda #$A2
        ; A8AB STD <<-8,U
        tax
        clc
        lda z:rU
        adc #<(-8)
        sta z:rP
        lda z:rU+1
        adc #>(-8)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
        ; A8AD LDA <<-$0C,X ; 선생님과 같은 X
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        lda (rP)
        ; A8AF STA <<-$0C,U
        tax
        clc
        lda z:rU
        adc #<(-12)
        sta z:rP
        lda z:rU+1
        adc #>(-12)
        sta z:rP+1
        txa
        sta (rP)
        ; A8B1 LDA <<-$0A,X
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        lda (rP)
        ; A8B3 ADDA #$1C ; 28픽셀 위
        clc
        adc #$1C
        ; A8B5 STA <<-$0A,U
        tax
        clc
        lda z:rU
        adc #<(-10)
        sta z:rP
        lda z:rU+1
        adc #>(-10)
        sta z:rP+1
        txa
        sta (rP)
        ; A8B7 RTS
        rts

; ---- throw_pose: 던지기 단계 0. 던지는 자세를 잡는다
throw_pose:
        ; A9C6 LDA #$18 ; 24프레임 동안 자세를 유지
        lda #$18
        ; A9C8 STA throw_wait
        sta a:throw_wait
        ; A9CB LDY #obj1_throw_tiles ; 방향별 자세 타일
        ldx #<(obj1_throw_tiles)
        stx z:rY
        ldx #>(obj1_throw_tiles)
        stx z:rY+1
        ; A9CF LDA <<-3,X ; 지금 방향
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        lda (rP)
        ; A9D1 LSLA
        asl a
        ; A9D2 LDD A,Y
        tay
        lda (rY),y
        tax
        iny
        lda (rY),y
        sta z:rB
        txa
        ; A9D4 STA <<-8,X ; 아래쪽 타일
        tax
        clc
        lda z:rX
        adc #<(-8)
        sta z:rP
        lda z:rX+1
        adc #>(-8)
        sta z:rP+1
        txa
        sta (rP)
        ; A9D6 STB <$20,X ; 위쪽 타일
        lda z:rB
        ldy #32
        sta (rX),y
        ; A9D9 INC throw_step ; 다음 단계
        inc a:throw_step
        ; A9DC RTS
        rts
