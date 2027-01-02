; CODE5: 아케이드 코드 ECEE - ED33 를 옮긴 것(원본: src/main/enemy_types_4.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 유형 38, 상태 2: 달린다. 플레이어가 앞(왼쪽) 72 픽셀 이내면 뛰어든다.
creature_38_run:
        ; ECEE JSR target_nearest_player
        jsr far_s_target_nearest_player
        ; ECF1 LDA <<-$0C,Y ; 플레이어 x - 자기 x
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
        ; ECF3 SUBA <<-$0C,X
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
        ; ECF5 BCS creature_move ; 플레이어가 뒤(오른쪽)에 있다
        bcs *+5
        jmp creature_move
        ; ECF7 CMPA <$15,X
        ldy #21
        cmp (rX),y
        ; ECFA BHI creature_move ; 너무 멂
        beq L713_
        bcc *+5
        jmp creature_move
L713_:
        ; ECFC JSR aim_at_target ; 플레이어로 향하는 방향
        jsr far_s_aim_at_target
        ; ECFF LDB <$18,X
        tax
        ldy #24
        lda (rX),y
        sta z:rB
        sax
        ; ED02 CMPB #$0C ; 12 미만: 플레이어가 더 아래나 오른쪽에 있다
        ldx z:rB
        cpx #$0C
        ; ED04 BCS creature_move
        bcs *+5
        jmp creature_move
        ; ED06 BNE loc_ED09 ; 정확히 왼쪽이면 ...
        bne loc_ED09
        ; ED08 INCB  ; ... 한 단계 위로 바꾼다
        inc z:rB
loc_ED09:
        ; ED09 STB <<-3,X ; 뛰어드는 방향 13-15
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
        ; ED0B LDU #creature_38_leap_anims
        ldx #<(creature_38_leap_anims)
        stx z:rU
        ldx #>(creature_38_leap_anims)
        stx z:rU+1

; 입력: U = 애니메이션 목록, -3 = 방향. 프레임당 2.5 픽셀로 뛰어들고 다음 상태로.
creature_leap:
        ; ED0E JSR enemy_anim_start
        rol a
        eor #1
        ror a
        jsr far_s_enemy_anim_start
        ; ED11 LDB <<-3,X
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
        lda (rP)
        sta z:rB
        sax
        ; ED13 LSLB  ; 방향당 4바이트
        asl z:rB
        ; ED14 LSLB
        asl z:rB
        ; ED15 STA <saved_a
        sta z:saved_a
        ; ED17 LDA #$0B
        lda #$0B
        ; ED19 STA IO_BANKSWITCH
        jsr setbank
        ; ED1C LDA <saved_a
        lda z:saved_a
        ; ED1E LDU #speeds_2_5px
        ldx #<(speeds_2_5px)
        stx z:rU
        ldx #>(speeds_2_5px)
        stx z:rU+1
        ; ED21 LEAU B,U
        lda z:rB
        clx
        tay
        bpl L714_
        dex
L714_:
        clc
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        ; ED23 LDD ,U
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; ED25 STD <<-2,X ; x 속도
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
        ; ED27 LDD <<2,U
        ldy #3
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; ED29 STD ,X ; y 속도
        sta (rX)
        tax
        lda z:rB
        ldy #1
        sta (rX),y
        sax
        ; ED2B INC <<-$0E,X
        tax
        clc
        lda z:rX
        adc #<(-14)
        sta z:rP
        lda z:rX+1
        adc #>(-14)
        sta z:rP+1
        txa
        tax
        lda (rP)
        inc a
        sta (rP)
        sax

; 애니메이션하고, 움직이고, 화면 밖이면 기록을 비운다.
creature_move:
        ; ED2D JSR enemy_anim_step
        jsr far_s_enemy_anim_step
        ; ED30 JSR enemy_move
        jsr far_s_enemy_move
        ; ED33 JMP enemy_free_if_outside
        jmp far_s_enemy_free_if_outside
