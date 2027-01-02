; CODE5: 아케이드 코드 F99B - F9A7 를 옮긴 것(원본: src/main/data_enemies_2.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 유형 39, 상태 1: 알에서 떨어지고, 다시 위로 당겨지다가, 천장에 닿으면 달린다.
creature_39_rise:
        ; F99B LDA ,X ; y 속도의 상위 바이트
        lda (rX)
        ; F99D LBPL creature_fly ; 아직 내려가는 중: 천장 검사 없음
        bpl creature_fly
        ; F9A1 LDA <<-$0C,X ; 왼쪽으로 16 픽셀인 점 ...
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
        ; F9A3 LDB <<-$0A,X ; ... 위쪽 가장자리에서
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
        ; F9A5 ADDA #$10
        clc
        adc #$10
        ; F9A7 JMP creature_land_test ; 막힘: 다음 상태, 왼쪽으로 1.5픽셀
        jmp creature_land_test
