; CODE3: 아케이드 코드 b0:652A - b0:6546 를 옮긴 것(원본: src/main/power_on.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; DSW2 b0-1에서 lives_per_credit
read_lives_switch:
        ; b0:652A LDA <dsw2_inv
        lda z:dsw2_inv
        ; b0:652C ANDA #$03 ; 목숨 스위치
        and #$03
        ; b0:652E LDX #lives_table
        ldx #<(lives_table)
        stx z:rX
        ldx #>(lives_table)
        stx z:rX+1
        ; b0:6531 LDA A,X ; 2, 3, 5 또는 7
        tay
        lda (rX),y
        ; b0:6533 STA <lives_per_credit
        sta z:lives_per_credit
        ; b0:6535 RTS
        rts

; DSW2 b5-6에서 difficulty
read_difficulty_switch:
        ; b0:6536 LDA <dsw2_inv
        lda z:dsw2_inv
        ; b0:6538 ANDA #$60 ; 난이도 스위치
        and #$60
        ; b0:653A LSRA  ; b5-6을 b0-1로 옮긴다
        lsr a
        ; b0:653B LSRA
        lsr a
        ; b0:653C LSRA
        lsr a
        ; b0:653D LSRA
        lsr a
        ; b0:653E LSRA
        lsr a
        ; b0:653F LDX #difficulty_table
        ldx #<(difficulty_table)
        stx z:rX
        ldx #>(difficulty_table)
        stx z:rX+1
        ; b0:6542 LDA A,X ; 0, 2, 4 또는 6
        tay
        lda (rX),y
        ; b0:6544 STA <difficulty
        sta z:difficulty
        ; b0:6546 RTS
        rts
