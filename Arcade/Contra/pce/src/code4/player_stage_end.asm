; CODE4: 아케이드 코드 9BEA - 9C16 를 옮긴 것(원본: src/main/player_stage_end.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 스테이지 1과 4(통로): 먼 벽의 한 점으로 걷는다.
stage_end_walk_away:
        ; 9BEA CLR walk_away_step
        stz a:walk_away_step
        ; 9BED CLRA
        cla
        ; 9BEE STA IO_BANKSWITCH
        jsr setbank
        ; 9BF1 LDA <<-$0C,X ; 플레이어의 가운데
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
        ; 9BF3 ADDA #$10
        clc
        adc #$10
        ; 9BF5 LDB <<-$0A,X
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
        ; 9BF7 ADDB #$10
        tax
        lda z:rB
        clc
        adc #$10
        sta z:rB
        sax
        ; 9BF9 LDU #$8088 ; 목표점: 좌우 $80, 높이 $88 (주소가 아니라 숫자)
        ldx #$88
        stx z:rU
        ldx #$80
        stx z:rU+1
        ; 9BFC JSR aim_velocity ; 그쪽으로 향하는 속도
        jsr aim_velocity
        ; 9BFF LDD aim_speed_y
        ldx a:aim_speed_y+1
        stx z:rB
        lda a:aim_speed_y
        ; 9C02 ASRA  ; 절반 속도
        cmp #$80
        ror a
        ; 9C03 RORB
        ror z:rB
        ; 9C04 STD <<-2,X
        tax
        clc
        lda z:rX
        adc #<(-2)
        sta z:rP
        lda z:rX+1
        adc #>(-2)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
        ; 9C06 LDD aim_speed_x
        ldx a:aim_speed_x+1
        stx z:rB
        lda a:aim_speed_x
        ; 9C09 ASRA
        cmp #$80
        ror a
        ; 9C0A RORB
        ror z:rB
        ; 9C0B STD ,X
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        ; 9C0D LDU #stage_end_body_walk_away ; 멀어지며 걷기, 몸통
        ldx #<(stage_end_body_walk_away)
        stx z:rU
        ldx #>(stage_end_body_walk_away)
        stx z:rU+1
        ; 9C10 JSR script_set_body
        jsr far_s_script_set_body
        ; 9C13 LDU #stage_end_legs_walk_away ; 멀어지며 걷기, 다리
        ldx #<(stage_end_legs_walk_away)
        stx z:rU
        ldx #>(stage_end_legs_walk_away)
        stx z:rU+1
        ; 9C16 JMP script_set_upper
        jmp far_s_script_set_upper
