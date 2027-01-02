; CODE5: 아케이드 코드 F9AA - F9C9 를 옮긴 것(원본: src/main/data_enemies_2.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 유형 39, 상태 2: 천장을 따라 달린다; 플레이어가 앞쪽으로 최대 +$15 = 72 픽셀, 아래에 있으면 도약.
creature_39_run:
        ; F9AA JSR target_nearest_player ; Y = 가장 가까운 플레이어
        jsr far_s_target_nearest_player
        ; F9AD LDA <<-$0C,Y ; 플레이어 x - 자기 x
        tax
        clc
        lda z:rY
        adc #<(-12)
        sta z:rP
        lda z:rY+1
        adc #>(-12)
        sta z:rP+1
        txa
        lda (rP)
        ; F9AF SUBA <<-$0C,X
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
        ; F9B1 CMPA <$15,X ; 뒤에 있는 플레이어는 빌림이 생겨 큰 수가 됨
        ldy #21
        cmp (rX),y
        ; F9B4 BHI creature_39_run_on ; 너무 멀거나 뒤: 계속 달림
        beq L729_
        bcs creature_move
L729_:
        ; F9B6 JSR aim_at_target ; 플레이어 쪽 방향을 +$18 에
        jsr far_s_aim_at_target
        ; F9B9 LDB <$18,X
        tax
        ldy #24
        lda (rX),y
        sta z:rB
        sax
        ; F9BC CMPB #$08 ; 8 = 똑바로 아래, 또는 오른쪽 방향
        ldx z:rB
        cpx #$08
        ; F9BE BLS creature_39_run_on
        bcc creature_move
        beq creature_move
        ; F9C0 CMPB #$0C ; 12 이상: 플레이어가 더 낮지 않음
        ldx z:rB
        cpx #$0C
        ; F9C2 BCC creature_39_run_on
        bcs creature_move
        ; F9C4 STB <<-3,X ; 도약 방향 9-11: 왼쪽 아래로
        php
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        tax
        lda z:rB
        sta (rP)
        sax
        plp
        ; F9C6 LDU #creature_39_leap_anims ; 도약하는 그림
        ldx #<(creature_39_leap_anims)
        stx z:rU
        ldx #>(creature_39_leap_anims)
        stx z:rU+1
        ; F9C9 JMP creature_leap ; 프레임당 2.5픽셀, 다음 상태
        jmp creature_leap
