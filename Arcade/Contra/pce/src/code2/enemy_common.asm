; CODE2: 아케이드 코드 CF90 - CFC8 를 옮긴 것(원본: src/main/enemy_common.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 한 점 아래에서 밟고 설 수 있는 적(상태 b3과 b7)을 찾는다. 입력: A = x, B = y.
; 출력: A = 그 종류(바이트 +$1A), 0 = 없음. Y = 기록, tmpa6 = 그 x 속도, tmpa4 = 그 y 속도, 둘 다 8.8.
platform_find:
        ; CF90 STD <tmpa4 ; 그 점
        sta z:tmpa4
        ldx z:rB
        stx z:tmpa4+1
        ; CF92 LDY #enemies
        ldx #<(enemies)
        stx z:rY
        ldx #>(enemies)
        stx z:rY+1
loc_CF96:
        ; CF96 LDA <<-$10,Y
        tax
        clc
        lda z:rY
        adc #<(-16)
        sta z:rP
        lda z:rY+1
        adc #>(-16)
        sta z:rP+1
        txa
        lda (rP)
        ; CF98 ANDA #$88 ; 화면 안이고 단단함
        and #$88
        ; CF9A CMPA #$88
        cmp #$88
        ; CF9C BCS loc_CFBE
        bcc loc_CFBE
        ; CF9E LDD <tmpa4
        ldx z:tmpa4+1
        stx z:rB
        lda z:tmpa4
        ; CFA0 SUBB <<$0A,Y ; y 거리
        tax
        lda z:rB
        sec
        ldy #10
        sbc (rY),y
        sta z:rB
        sax
        ; CFA2 BHI loc_CFA5
        beq L553_
        bcs loc_CFA5
L553_:
        ; CFA4 NEGB
        tax
        lda z:rB
        eor #$FF
        inc a
        sta z:rB
        sax
loc_CFA5:
        ; CFA5 CMPB <<$0F,Y ; 높이의 절반
        tax
        lda z:rB
        ldy #15
        cmp (rY),y
        sax
        ; CFA7 BHI loc_CFBE
        beq L554_
        bcs loc_CFBE
L554_:
        ; CFA9 SUBA <<9,Y ; x 거리
        sec
        ldy #9
        sbc (rY),y
        ; CFAB BHI loc_CFAE
        beq L555_
        bcs loc_CFAE
L555_:
        ; CFAD NEGA
        eor #$FF
        inc a
loc_CFAE:
        ; CFAE CMPA <<$0D,Y ; 폭의 절반
        ldy #13
        cmp (rY),y
        ; CFB0 BHI loc_CFBE
        beq L556_
        bcs loc_CFBE
L556_:
        ; CFB2 LDD <<-2,Y ; x 속도, 플레이어가 함께 실려 간다
        tax
        clc
        lda z:rY
        adc #<(-2)
        sta z:rP
        lda z:rY+1
        adc #>(-2)
        sta z:rP+1
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
        ; CFB4 STD <tmpa6
        sta z:tmpa6
        ldx z:rB
        stx z:tmpa6+1
        ; CFB6 LDD ,Y ; y 속도
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        ; CFB8 STD <tmpa4
        sta z:tmpa4
        ldx z:rB
        stx z:tmpa4+1
        ; CFBA LDA <$1A,Y ; 바닥의 종류, 배경과 같은 번호($C5A5)
        ldy #26
        lda (rY),y
        ; CFBD RTS
        rts
loc_CFBE:
        ; CFBE LEAY <$18,Y
        tay
        clc
        lda z:rY
        adc #24
        sta z:rY
        bcc L557_
        inc z:rY+1
L557_:
        tya
        ; CFC1 CMPY #$1D50
        ldx z:rY+1
        cpx #$1D
        bne L558_
        ldx z:rY
        cpx #$50
L558_:
        ; CFC5 BNE loc_CF96
        beq *+5
        jmp loc_CF96
        ; CFC7 CLRA  ; 아무것도 찾지 못함
        lda #0
        ; CFC8 RTS
        rts
JT_bA_72DB:
        jmp (T_bA_72DB,x)
JT_bA_72F8:
        jmp (T_bA_72F8,x)
JT_bA_73B9:
        jmp (T_bA_73B9,x)
