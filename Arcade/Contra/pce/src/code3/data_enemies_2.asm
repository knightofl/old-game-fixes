; CODE3: 아케이드 코드 F980 - F99A 를 옮긴 것(원본: src/main/data_enemies_2.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 유형 39 의 상태 처리기는 표 사이에 있는 코드다. 유형 39 (스테이지 6; 관찰: 분홍색 생물, 긴 다리와 꼬리)는 유형 38 을 위아래로 뒤집은 것: 천장의 알에서 떨어져 천장을 따라 달리다 아래로 도약한다.
; 유형 39, 상태 0: 유형 38 과 같으나 세로 속도와 가속도가 반대.
creature_39_init:
        ; F980 LDU #creature_39_ceiling_anims ; 천장에 있는 그림
        ldx #<(creature_39_ceiling_anims)
        stx z:rU
        ldx #>(creature_39_ceiling_anims)
        stx z:rU+1
        ; F983 JSR creature_init_common ; 크기, 내구력 2, 속도는 유형 38 과 같음
        jsr creature_init_common
        ; F986 LDD ,X ; y 속도 -3이 +3으로: 아래로
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; F988 COMA
        eor #$FF
        ; F989 COMB
        tax
        lda z:rB
        eor #$FF
        sta z:rB
        sax
        ; F98A ADDD #$0001
        tax
        clc
        lda z:rB
        adc #$01
        sta z:rB
        txa
        adc #$00
        ; F98D STD ,X
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        ; F98F LDD <$12,X ; y 가속도가 음수로: 위로 당겨짐
        ldy #19
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; F992 COMA
        eor #$FF
        ; F993 COMB
        tax
        lda z:rB
        eor #$FF
        sta z:rB
        sax
        ; F994 ADDD #$0001
        tax
        clc
        lda z:rB
        adc #$01
        sta z:rB
        txa
        adc #$00
        ; F997 STD <$12,X
        ldy #18
        sta (rX),y
        tax
        lda z:rB
        iny
        sta (rX),y
        sax
        ; F99A RTS
        rts
JT_b0_7B76:
        jmp (T_b0_7B76,x)
JT_81E0:
        jmp (T_81E0,x)
JT_821D:
        jmp (T_821D,x)
JT_82F9:
        jmp (T_82F9,x)
JT_848C:
        jmp (T_848C,x)
JT_85C8:
        jmp (T_85C8,x)
JT_A849:
        jmp (T_A849,x)
