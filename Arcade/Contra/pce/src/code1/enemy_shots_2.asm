; CODE1: 아케이드 코드 A169 - A178 를 옮긴 것(원본: src/main/enemy_shots.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 탄 종류 0: 총구에서 +5 프레임 기다린 뒤(상태 0) 직선으로 날아간다. 관찰: 병사의 작은 흰 예광탄; 종류 $0C 가 쏘면 불덩이
eshot0_straight:
        ; A169 LDA <<-$0E,X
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
        ; A16B LBNE obj_move ; 상태가 0이 아님: 속도만 더한다
        beq *+5
        jmp obj_move
        ; A16F JSR obj_animate
        jsr far_s_obj_animate
        ; A172 DEC <<5,X ; 총구에서 대기
        ldy #5
        lda (rX),y
        dec a
        sta (rX),y
        ; A174 BNE loc_A178
        bne loc_A178
        ; A176 INC <<-$0E,X ; 날기 시작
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
loc_A178:
        ; A178 RTS
        rts
