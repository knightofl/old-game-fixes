; CODE0: 아케이드 코드 D28B - D2C6 를 옮긴 것(원본: src/main/enemy_common.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 애니메이션을 시작한다. 입력: U = 뱅크 B의 목록, 스프라이트가 있는 부분마다 포인터 하나.
; 애니메이션: 속성, 색 바이트, 프레임, 코드. 프레임 + 코드 항목들. 그다음 0, 플래그, 선택적인 새 색 바이트(플래그 b6), 선택적인 속성(b5), 포인터.
enemy_anim_start:
        ; D28B STA <saved_a
        sta z:saved_a
        ; D28D LDA #$0B
        lda #$0B
        ; D28F STA IO_BANKSWITCH ; 애니메이션은 뱅크 B에 있다
        jsr setbank
        ; D292 LDA <saved_a
        lda z:saved_a
        ; D294 LDB <<5,X ; 슬롯 수
        ldy #5
        lda (rX),y
        sta z:rB
        ; D296 STX <tmpa8
        ldx z:rX
        stx z:tmpa8+1
        ldx z:rX+1
        stx z:tmpa8
        ; D298 STB <tmpa2
        ldx z:rB
        stx z:tmpa2
loc_D29A:
        ; D29A LDA <<-$10,X
        php
        tax
        clc
        lda z:rX
        adc #<(-16)
        sta z:rP
        lda z:rX+1
        adc #>(-16)
        sta z:rP+1
        txa
        lda (rP)
        plp
        ; D29C ANDA #$02 ; b1: 슬롯에 스프라이트가 있다
        and #$02
        ; D29E BEQ loc_D2C4
        bne *+5
        jmp loc_D2C4
        ; D2A0 LDY ,U++ ; 이 부분의 애니메이션
        lda (rU)
        sta z:rY+1
        ldy #1
        lda (rU),y
        sta z:rY
        inc z:rU
        bne L566_
        inc z:rU+1
L566_:
        inc z:rU
        bne L567_
        inc z:rU+1
L567_:
loc_D2A3:
        ; D2A3 LDA <<3,X ; y의 비트 8만 유지
        ldy #3
        lda (rX),y
        ; D2A5 ANDA #$01
        and #$01
        ; D2A7 ORA ,Y ; 크기, 뒤집기, 코드 상위 비트
        ora (rY)
        ; D2A9 STA <<3,X
        ldy #3
        sta (rX),y
        ; D2AB LDB <<1,Y ; 스프라이트 바이트 1: 색과 하위 타일
        ldy #1
        lda (rY),y
        sta z:rB
        ; D2AD LDA <<3,Y ; 스프라이트 바이트 0: 코드
        ldy #3
        lda (rY),y
        ; D2AF STD <<-8,X
        php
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
        lda z:rB
        ldy #1
        sta (rP),y
        plp
        ; D2B1 LDA <<2,Y ; 프레임 수
        ldy #2
        lda (rY),y
        ; D2B3 STA <<-4,X
        php
        tax
        clc
        lda z:rX
        adc #<(-4)
        sta z:rP
        lda z:rX+1
        adc #>(-4)
        sta z:rP+1
        txa
        sta (rP)
        plp
        ; D2B5 LEAY <<4,Y ; 첫 항목
        php
        tay
        clc
        lda z:rY
        adc #4
        sta z:rY
        bcc L568_
        inc z:rY+1
L568_:
        tya
        plp
        ; D2B7 STY <<-6,X
        php
        tax
        clc
        lda z:rX
        adc #<(-6)
        sta z:rP
        lda z:rX+1
        adc #>(-6)
        sta z:rP+1
        txa
        tax
        lda z:rY+1
        sta (rP)
        lda z:rY
        ldy #1
        sta (rP),y
        txa
        plp
loc_D2BA:
        ; D2BA LEAX <$18,X ; 다음 부분
        php
        tay
        clc
        lda z:rX
        adc #24
        sta z:rX
        bcc L569_
        inc z:rX+1
L569_:
        tya
        plp
        ; D2BD DEC <tmpa2
        dec z:tmpa2
        ; D2BF BNE loc_D29A
        beq *+5
        jmp loc_D29A
        ; D2C1 LDX <tmpa8 ; X는 유지
        ldx z:tmpa8+1
        stx z:rX
        ldx z:tmpa8
        stx z:rX+1
        ; D2C3 RTS
        rts
loc_D2C4:
        ; D2C4 CLR <<-4,X ; 스프라이트 없음: 애니메이션 없음
        tax
        clc
        lda z:rX
        adc #<(-4)
        sta z:rP
        lda z:rX+1
        adc #>(-4)
        sta z:rP+1
        txa
        tax
        cla
        sta (rP)
        clc
        sax
        ; D2C6 BRA loc_D2BA
        bra loc_D2BA
