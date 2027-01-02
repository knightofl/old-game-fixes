; CODE3: 아케이드 코드 C8AA - C8CE 를 옮긴 것(원본: src/main/room_events.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- find_student_narrow: 객체 X의 바로 위에 겹친 학생을 좁은 범위로 찾는다
; 좌우 8픽셀, 학생이 0-14픽셀 위. 찾으면 캐리 1, U = 학생.
find_student_narrow:
        ; C8AA LDU #obj2_on ; obj2부터
        ldx #<(obj2_on)
        stx z:rU
        ldx #>(obj2_on)
        stx z:rU+1
        ; C8AD LDB #$09 ; 아홉 명
        ldx #$09
        stx z:rB
find_narrow_loop:
        ; C8AF LDA ,U ; 쓰고 있는 자리인가
        lda (rU)
        ; C8B1 BEQ find_narrow_next
        beq find_narrow_next
        ; C8B3 LDA <<4,U ; X 거리
        ldy #4
        lda (rU),y
        ; C8B5 SUBA <<-$0C,X
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        sec
        sbc (rP)
        ; C8B7 ADDA #$08 ; 좌우 8픽셀 이내
        clc
        adc #$08
        ; C8B9 CMPA #$10
        cmp #$10
        ; C8BB BHI find_narrow_next ; X가 떨어져 있음
        beq L626_
        bcs find_narrow_next
L626_:
        ; C8BD LDA <<6,U ; Y 거리
        ldy #6
        lda (rU),y
        ; C8BF SUBA <<-$0A,X
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        sec
        sbc (rP)
        ; C8C1 CMPA #$0E ; 0-14픽셀
        cmp #$0E
        ; C8C3 BLS find_narrow_yes
        bcc find_narrow_yes
        beq find_narrow_yes
find_narrow_next:
        ; C8C5 LEAU <$38,U
        tay
        clc
        lda z:rU
        adc #56
        sta z:rU
        bcc L627_
        inc z:rU+1
L627_:
        tya
        ; C8C8 DECB
        dec z:rB
        ; C8C9 BNE find_narrow_loop
        bne find_narrow_loop
        ; C8CB CLRA  ; 캐리 0 = 없음
        cla
        clc
        ; C8CC RTS
        rts
find_narrow_yes:
        ; C8CD COMA  ; 캐리 1 = 찾음
        eor #$FF
        sec
        ; C8CE RTS
        rts
JT_91F8:
        jmp (T_91F8,x)
