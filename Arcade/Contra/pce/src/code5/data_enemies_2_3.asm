; CODE5: 아케이드 코드 F9CF - F9E8 를 옮긴 것(원본: src/main/data_enemies_2.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 유형 39, 상태 3: 바닥에 닿을 때까지 도약.
creature_39_leap:
        ; F9CF LDA <<-$0C,X ; 발 위치의 점: 왼쪽으로 16 픽셀, 아래로 32 픽셀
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
        ; F9D1 ADDA #$10
        clc
        adc #$10
        ; F9D3 LDB <<-$0A,X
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
        ; F9D5 ADDB #$20
        tax
        lda z:rB
        clc
        adc #$20
        sta z:rB
        sax
        ; F9D7 JSR map_type_at
        jsr far_s_map_type_at
        ; F9DA TSTA
        tax
        ; F9DB LBEQ creature_leap_on ; 맵 코드 0 = 허공
        bne *+5
        jmp creature_leap_on
        ; F9DF CMPA #$03 ; 코드 3은 허공으로 침
        cmp #$03
        ; F9E1 LBEQ creature_leap_on
        bne *+5
        jmp creature_leap_on
        ; F9E5 LDU #creature_39_floor_anims ; 바닥에 있는 그림
        ldx #<(creature_39_floor_anims)
        stx z:rU
        ldx #>(creature_39_floor_anims)
        stx z:rU+1
        ; F9E8 JMP creature_land ; 왼쪽으로 1.5픽셀, 다음 상태
        jmp creature_land
JT_b6_68A0:
        jmp (T_b6_68A0,x)
JT_b6_6C2C:
        jmp (T_b6_6C2C,x)
JT_b6_6D6A:
        jmp (T_b6_6D6A,x)
JT_b6_6DD1:
        jmp (T_b6_6DD1,x)
