; CODE1: 아케이드 코드 bB:706B - bB:7091 를 옮긴 것(원본: src/main/enemy_helpers.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 물체를 배경과 함께 옮긴다, 두 축 모두 9비트
en_follow_scroll:
        ; bB:706B LDA <<3,X
        ldy #3
        lda (rX),y
        ; bB:706D ANDA #$FE ; 속성의 다른 비트
        and #$FE
        ; bB:706F STA <tmpa0
        sta z:tmpa0
        ; bB:7071 LDA <<3,X ; 9비트 좌표: +3의 b0, -$0A
        ldy #3
        lda (rX),y
        ; bB:7073 ANDA #$01
        and #$01
        ; bB:7075 LDB <<-$0A,X
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sta z:rB
        sax
        ; bB:7077 STD <tmpa4
        sta z:tmpa4
        ldx z:rB
        stx z:tmpa4+1
        ; bB:7079 LDB <scroll_dx
        ldx z:scroll_dx
        stx z:rB
        ; bB:707B NEGB  ; 이번 프레임의 스크롤 양을 뺀다
        lda z:rB
        eor #$FF
        inc a
        sta z:rB
        ; bB:707C SEX
        cla
        ldx z:rB
        bpl L239_
        lda #$FF
L239_:
        ; bB:707D ADDD <tmpa4
        tax
        clc
        lda z:rB
        adc z:tmpa4+1
        sta z:rB
        txa
        adc z:tmpa4
        ; bB:707F ANDA #$01 ; 512 에서 처음으로 돌아감
        and #$01
        ; bB:7081 ORA <tmpa0
        ora z:tmpa0
        ; bB:7083 STA <<3,X
        ldy #3
        sta (rX),y
        ; bB:7085 STB <<-$0A,X
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; bB:7087 LDB <scroll_dy ; 다른 축도 똑같이
        ldx z:scroll_dy
        stx z:rB
        ; bB:7089 NEGB
        lda z:rB
        eor #$FF
        inc a
        sta z:rB
        ; bB:708A SEX
        cla
        ldx z:rB
        bpl L240_
        lda #$FF
L240_:
        ; bB:708B ADDD <<-$0D,X
        tax
        clc
        lda z:rX
        adc #<(-13)
        sta z:rP
        lda z:rX+1
        adc #>(-13)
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
        ; bB:708D ANDA #$01 ; 512 에서 처음으로 돌아감
        and #$01
        ; bB:708F STD <<-$0D,X
        tax
        clc
        lda z:rX
        adc #<(-13)
        sta z:rP
        lda z:rX+1
        adc #>(-13)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
        ; bB:7091 RTS
        rts
