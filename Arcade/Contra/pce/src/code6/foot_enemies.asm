; CODE6: 아케이드 코드 A520 - A94A 를 옮긴 것(원본: src/main/foot_enemies.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 부분 1, 2, 3 차례로. X는 변경됨
foe_init_y_bit8_parts:
        ; A520 BSR foe_init_y_bit8_b
        jsr foe_init_y_bit8_b
        ; A522 LEAX <$18,X
        tay
        clc
        lda z:rX
        adc #24
        sta z:rX
        bcc L350_
        inc z:rX+1
L350_:
        tya
        ; A525 BSR foe_init_y_bit8_a
        jsr foe_init_y_bit8_a
        ; A527 LEAX <$18,X
        tay
        clc
        lda z:rX
        adc #24
        sta z:rX
        bcc L351_
        inc z:rX+1
L351_:
        tya
foe_init_y_bit8_a:
        ; A52A LDB <<3,X
        ldy #3
        lda (rX),y
        sta z:rB
        ; A52C ANDB #$FE
        lda z:rB
        and #$FE
        sta z:rB
        ; A52E LDA <<-$0A,X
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
        ; A530 CMPA #$E0 ; 아래쪽 끝 = 화면보다 위
        cmp #$E0
        ; A532 BCS loc_A536
        bcc loc_A536
        ; A534 ORB #$01 ; y의 비트 8
        lda z:rB
        ora #$01
        sta z:rB
loc_A536:
        ; A536 STB <<3,X
        lda z:rB
        ldy #3
        sta (rX),y
        ; A538 RTS
        rts

; foe_init_y_bit8_a 와 같은 코드
foe_init_y_bit8_b:
        ; A539 LDB <<3,X
        ldy #3
        lda (rX),y
        sta z:rB
        ; A53B ANDB #$FE
        lda z:rB
        and #$FE
        sta z:rB
        ; A53D LDA <<-$0A,X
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
        ; A53F CMPA #$E0 ; 아래쪽 끝 = 화면보다 위
        cmp #$E0
        ; A541 BCS loc_A545
        bcc loc_A545
        ; A543 ORB #$01 ; y의 비트 8
        lda z:rB
        ora #$01
        sta z:rB
loc_A545:
        ; A545 STB <<3,X
        lda z:rB
        ldy #3
        sta (rX),y
        ; A547 RTS
        rts
foe1_start:
        ; A5C0 LDA #$40
        lda #$40
        ; A5C2 STA <<5,X
        ldy #5
        sta (rX),y
        ; A5C4 JMP foe_start_run
        jmp far_s_foe_start_run
foe2_start:
        ; A68B LDA #$40
        lda #$40
        ; A68D STA <<5,X
        ldy #5
        sta (rX),y
        ; A68F JMP foe_start_run
        jmp far_s_foe_start_run

; 종류 8의 상태 0: 표시되지만 맞지 않는다. 첫 발은 64 프레임 뒤
foe8_init:
        ; A937 LDD #$8040
        ldx #$40
        stx z:rB
        lda #$80
        ; A93A STA <<-$10,X
        tax
        clc
        lda z:rX
        adc #<(-16)
        sta z:rP
        lda z:rX+1
        adc #>(-16)
        sta z:rP+1
        txa
        sta (rP)
        ; A93C STB <<5,X ; 타이머
        lda z:rB
        ldy #5
        sta (rX),y
        ; A93E LDD #$1FD0 ; 스프라이트 코드
        ldx #$D0
        stx z:rB
        lda #$1F
        ; A941 STD <<-8,X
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
        ; A943 LDD #$860D ; 속성과 스크립트 유형 $0D (스프라이트 하나)
        ldx #$0D
        stx z:rB
        lda #$86
        ; A946 STD <<3,X
        ldy #3
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; A948 INC <<-$0E,X ; 상태 1
        tax
        clc
        lda z:rX
        adc #<(-14)
        sta z:rP
        lda z:rX+1
        adc #>(-14)
        sta z:rP+1
        txa
        lda (rP)
        inc a
        sta (rP)
        ; A94A RTS
        rts
