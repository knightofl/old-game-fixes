; CODE5: 아케이드 코드 943A - 95A2 를 옮긴 것(원본: src/main/player_shots.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

dying_start:
        ; 943A INC <<-$0E,X
        php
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
        plp
        ; 943C LDB #$39 ; 소리: 플레이어 피격
        ldx #$39
        stx z:rB
        ; 943E JSR sound_request
        jsr far_s_sound_request
        ; 9441 LDD #$FD40 ; 위로 튕겨 오름, 프레임당 2.75 픽셀
        ldx #$40
        stx z:rB
        lda #$FD
        ; 9444 STD ,X
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        ; 9446 LDA <stage_type
        lda z:stage_type
        ; 9448 BEQ loc_945D ; 보스 방 또는 통로: 곧장 아래로
        beq loc_945D
        ; 944A CMPA #$05
        cmp #$05
        ; 944C BEQ loc_945D
        beq loc_945D
        ; 944E CLRA
        cla
        ; 944F LDB <<-3,X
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
        ; 9451 BPL loc_9454 ; 뒤로 날아감, 프레임당 반 픽셀
        bpl loc_9454
        ; 9453 DECA
        dec a
loc_9454:
        ; 9454 LDB #$80
        ldx #$80
        stx z:rB
        ; 9456 STD <<-2,X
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
        ; 9458 LDU #player_dying_side ; 옆에서 본 죽는 애니메이션
        ldx #<(player_dying_side)
        stx z:rU
        ldx #>(player_dying_side)
        stx z:rU+1
        ; 945B BRA loc_9464
        bra loc_9464
loc_945D:
        ; 945D CLRA
        cla
        ; 945E CLRB
        stz z:rB
        ; 945F STD <<-2,X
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
        ; 9461 LDU #player_dying_back ; 뒤에서 본 죽는 애니메이션
        ldx #<(player_dying_back)
        stx z:rU
        ldx #>(player_dying_back)
        stx z:rU+1
loc_9464:
        ; 9464 JSR script_set_body
        jsr far_s_script_set_body
        ; 9467 LDA <<-7,X
        tax
        clc
        lda z:rX
        adc #<(-7)
        sta z:rP
        lda z:rX+1
        adc #>(-7)
        sta z:rP+1
        txa
        lda (rP)
        ; 9469 ANDA #$0F
        and #$0F
        ; 946B ORA #$50 ; 몸의 모든 부분에 색 세트 5
        ora #$50
        ; 946D STA <<-7,X
        tax
        clc
        lda z:rX
        adc #<(-7)
        sta z:rP
        lda z:rX+1
        adc #>(-7)
        sta z:rP+1
        txa
        sta (rP)
        ; 946F STA <$11,X
        ldy #17
        sta (rX),y
        ; 9472 STA <$29,X
        ldy #41
        sta (rX),y
        ; 9475 STA <$41,X
        ldy #65
        sta (rX),y
        ; 9478 LDU #weapon_store
        ldx #<(weapon_store)
        stx z:rU
        ldx #>(weapon_store)
        stx z:rU+1
        ; 947B LDA <<-$0D,X ; 플레이어 1(둘째 플레이어)
        tax
        clc
        lda z:rX
        adc #<(-13)
        sta z:rP
        lda z:rX+1
        adc #>(-13)
        sta z:rP+1
        txa
        lda (rP)
        ; 947D BEQ loc_9481
        beq loc_9481
        ; 947F LEAU <<2,U
        inc z:rU
        bne L298_
        inc z:rU+1
L298_:
        inc z:rU
        bne L299_
        inc z:rU+1
L299_:
loc_9481:
        ; 9481 CLR ,U ; 무기와 배리어를 잃는다
        cla
        sta (rU)
        ; 9483 CLR <<1,U
        ldy #1
        cla
        sta (rU),y
        ; 9485 LDA <<-$0D,X
        tax
        clc
        lda z:rX
        adc #<(-13)
        sta z:rP
        lda z:rX+1
        adc #>(-13)
        sta z:rP+1
        txa
        lda (rP)
        ; 9487 INCA  ; 플레이어 번호 + 1, $BE90 에서 난이도를 낮춘다
        inc a
        ; 9488 STA player_died
        sta a:player_died
        ; 948B LDA <stage_time
        lda a:stage_time
        ; 948D CMPA #$2D ; 스테이지 시간이 $2D 이상($3E 중): $29 로 되돌려 다음 목숨에 시간을 준다
        cmp #$2D
        ; 948F BCS loc_9495
        bcc loc_9495
        ; 9491 LDB #$29 ; 다음 목숨에 다시 시간을 준다
        ldx #$29
        stx z:rB
        ; 9493 STB <stage_time
        ldx z:rB
        stx a:stage_time
loc_9495:
        ; 9495 RTS
        rts
dying_fly:
        ; 9496 JSR obj_animate
        jsr far_s_obj_animate
        ; 9499 LDD ,X ; 중력, 프레임당 1/8픽셀
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; 949B ADDD #$0020
        tax
        clc
        lda z:rB
        adc #$20
        sta z:rB
        txa
        adc #$00
        ; 949E CMPA #$08 ; 한계는 프레임당 8픽셀
        cmp #$08
        ; 94A0 BEQ loc_94A4
        beq loc_94A4
        ; 94A2 STD ,X
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
loc_94A4:
        ; 94A4 LDA <stage_type
        lda z:stage_type
        ; 94A6 LBEQ loc_954C ; 보스 방
        bne *+5
        jmp loc_954C
        ; 94AA CMPA #$05
        cmp #$05
        ; 94AC LBEQ loc_954C ; 통로
        bne *+5
        jmp loc_954C
        ; 94B0 LDD <<-$0A,X
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
        ; 94B2 SUBA <scroll_dx
        sec
        sbc z:scroll_dx
        ; 94B4 CMPA #$EF ; 그림 아래: 거기서 대기(단계 4)
        cmp #$EF
        ; 94B6 BHI loc_94FC
        beq L300_
        bcc *+5
        jmp loc_94FC
L300_:
        ; 94B8 ADDD ,X
        tax
        clc
        lda z:rB
        ldy #1
        adc (rX),y
        sta z:rB
        txa
        dey
        adc (rX),y
        ; 94BA STD <<-$0A,X
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
        ; 94BC LDD <<-$0C,X
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
        ; 94BE ADDD <<-2,X
        tax
        clc
        lda z:rX
        adc #<(-2)
        sta z:rP
        lda z:rX+1
        adc #>(-2)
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
        ; 94C0 SUBA <scroll_dy
        sec
        sbc z:scroll_dy
        ; 94C2 CMPA #$E0 ; 좌우 경계
        cmp #$E0
        ; 94C4 BLS loc_94CA
        bcc loc_94CA
        beq loc_94CA
        ; 94C6 LDA #$E0
        lda #$E0
        ; 94C8 BRA loc_94D0
        bra loc_94D0
loc_94CA:
        ; 94CA CMPA #$08
        cmp #$08
        ; 94CC BHI loc_94D0
        beq L301_
        bcs loc_94D0
L301_:
        ; 94CE LDA #$08
        lda #$08
loc_94D0:
        ; 94D0 STD <<-$0C,X
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
        ; 94D2 LDA <<-$0C,X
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
        ; 94D4 ADDA #$10 ; 몸의 중간
        clc
        adc #$10
        ; 94D6 LDB <<-$0A,X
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
        ; 94D8 ADDB #$20 ; 발
        tax
        lda z:rB
        clc
        adc #$20
        sta z:rB
        sax
        ; 94DA STD <tmp54
        sta z:tmp54
        ldx z:rB
        stx z:tmp54+1
        ; 94DC JSR map_type_at
        jsr far_s_map_type_at
        ; 94DF BNE loc_94E6 ; 맵 코드, 아니면 물체
        bne loc_94E6
        ; 94E1 LDD <tmp54
        ldx z:tmp54+1
        stx z:rB
        lda z:tmp54
        ; 94E3 JSR platform_find
        jsr far_s_platform_find
loc_94E6:
        ; 94E6 LSLA  ; 코드 x 2
        asl a
        ; 94E7 LDU #dying_floor_table
        ldx #<(dying_floor_table)
        stx z:rU
        ldx #>(dying_floor_table)
        stx z:rU+1
        ; 94EA JMP [A,U]
        tax
        jmp (T_94EA,x)
loc_94FC:
        ; 94FC CLRA  ; 몸의 나머지 부분을 숨긴다
        cla
        ; 94FD STA <$38,X
        ldy #56
        sta (rX),y
        ; 9500 STA <$50,X
        ldy #80
        sta (rX),y
        ; 9503 STA <$68,X
        ldy #104
        sta (rX),y
        ; 9506 STA >$80,X
        ldy #128
        sta (rX),y
        ; 950A INC <<-$0E,X ; 단계 3, 아래의 +1로 4가 된다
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
        ; 950C INC <<-$0E,X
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
        ; 950E BRA loc_953C
        jmp loc_953C
dying_wall:
        ; 9510 CLR <<-2,X ; 벽에서 멈춘다
        tax
        clc
        lda z:rX
        adc #<(-2)
        sta z:rP
        lda z:rX+1
        adc #>(-2)
        sta z:rP+1
        txa
        cla
        sta (rP)
        ; 9512 CLR <<-1,X
        tax
        clc
        lda z:rX
        adc #<(-1)
        sta z:rP
        lda z:rX+1
        adc #>(-1)
        sta z:rP+1
        txa
        cla
        sta (rP)
dying_nop:
        ; 9514 RTS
        rts
dying_floor:
        ; 9515 LDA ,X
        lda (rX)
        ; 9517 BMI dying_nop ; 아직 올라가는 중
        bmi dying_nop
loc_9519:
        ; 9519 LDB #$36 ; 소리: 몸이 쓰러짐
        ldx #$36
        stx z:rB
        ; 951B JSR sound_request
        jsr far_s_sound_request
        ; 951E BRA loc_953C
        jmp loc_953C
loc_954C:
        ; 954C LDD <<-$0A,X ; 수직 낙하
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
        ; 954E ADDD ,X
        tax
        clc
        lda z:rB
        ldy #1
        adc (rX),y
        sta z:rB
        txa
        dey
        adc (rX),y
        ; 9550 CMPA #$C8 ; 방의 바닥
        cmp #$C8
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; 9552 BHI loc_9519
        beq L302_
        bcc loc_9519
L302_:
        ; 9554 STD <<-$0A,X
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
        ; 9556 RTS
        rts
dying_water:
        ; 9520 LDB #$37 ; 소리: 물
        ldx #$37
        stx z:rB
        ; 9522 JSR sound_request
        jsr far_s_sound_request
        ; 9525 LDU #player_dying_water ; 가라앉는 애니메이션
        ldx #<(player_dying_water)
        stx z:rU
        ldx #>(player_dying_water)
        stx z:rU+1
        ; 9528 JSR script_set_body
        jsr far_s_script_set_body
        ; 952B LDA <<-7,X
        tax
        clc
        lda z:rX
        adc #<(-7)
        sta z:rP
        lda z:rX+1
        adc #>(-7)
        sta z:rP+1
        txa
        lda (rP)
        ; 952D ANDA #$0F ; 색 세트 5
        and #$0F
        ; 952F ORA #$50
        ora #$50
        ; 9531 STA <<-7,X
        tax
        clc
        lda z:rX
        adc #<(-7)
        sta z:rP
        lda z:rX+1
        adc #>(-7)
        sta z:rP+1
        txa
        sta (rP)
        ; 9533 STA <$11,X
        ldy #17
        sta (rX),y
        ; 9536 STA <$29,X
        ldy #41
        sta (rX),y
        ; 9539 STA <$41,X
        ldy #65
        sta (rX),y
loc_953C:
        ; 953C LDA #$40 ; 64프레임
        lda #$40
        ; 953E STA <$1E,X
        ldy #30
        sta (rX),y
        ; 9541 LDA boss_dead
        lda a:boss_dead
        ; 9544 BEQ loc_9549 ; 스테이지 끝에서는 그 절반
        beq loc_9549
        ; 9546 LSR <$1E,X ; 보스를 이미 이겼으면 시간의 절반
        ldy #30
        lda (rX),y
        lsr a
        sta (rX),y
loc_9549:
        ; 9549 INC <<-$0E,X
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
        ; 954B RTS
        rts

; 타이머가 끝날 때까지 바닥에 누워 스크롤과 움직이는 바닥을 따라간다.
dying_lie:
        ; 9557 DEC <$1E,X
        ldy #30
        lda (rX),y
        dec a
        sta (rX),y
        ; 955A BNE loc_956D
        bne loc_956D
        ; 955C CLRA
        cla
        ; 955D STA <$38,X ; 몸의 나머지 부분을 숨긴다
        ldy #56
        sta (rX),y
        ; 9560 STA <$50,X
        ldy #80
        sta (rX),y
        ; 9563 STA <$68,X
        ldy #104
        sta (rX),y
        ; 9566 STA >$80,X
        ldy #128
        sta (rX),y
        ; 956A INC <<-$0E,X ; 단계 3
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
        ; 956C RTS
        rts
loc_956D:
        ; 956D JSR obj_animate
        jsr far_s_obj_animate
        ; 9570 LDA <<-$0C,X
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
        ; 9572 ADDA #$10 ; 몸의 중간
        clc
        adc #$10
        ; 9574 LDB <<-$0A,X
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
        ; 9576 ADDB #$20 ; 발
        tax
        lda z:rB
        clc
        adc #$20
        sta z:rB
        sax
        ; 9578 JSR platform_find
        jsr far_s_platform_find
        ; 957B CMPA #$04
        cmp #$04
        ; 957D BEQ loc_9592 ; 움직이는 바닥 위
        beq loc_9592
        ; 957F LDA <<-$0C,X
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
        ; 9581 SUBA <scroll_dy ; 스크롤을 따라간다
        sec
        sbc z:scroll_dy
        ; 9583 CMPA #$E0 ; 왼쪽 경계
        cmp #$E0
        ; 9585 BLS loc_9589
        bcc loc_9589
        beq loc_9589
        ; 9587 LDA #$E0
        lda #$E0
loc_9589:
        ; 9589 STA <<-$0C,X
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        sta (rP)
        ; 958B LDA <<-$0A,X
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        lda (rP)
        ; 958D SUBA <scroll_dx
        sec
        sbc z:scroll_dx
        ; 958F STA <<-$0A,X
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        sta (rP)
        ; 9591 RTS
        rts
loc_9592:
        ; 9592 LDD <<-$0C,X
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
        ; 9594 ADDD <tmpa6 ; 바닥의 속도에서 스크롤을 뺀 값
        tax
        clc
        lda z:rB
        adc z:tmpa6+1
        sta z:rB
        txa
        adc z:tmpa6
        ; 9596 SUBA <scroll_dy
        sec
        sbc z:scroll_dy
        ; 9598 STD <<-$0C,X
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
        ; 959A LDD <<-$0A,X
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
        ; 959C ADDD <tmpa4
        tax
        clc
        lda z:rB
        adc z:tmpa4+1
        sta z:rB
        txa
        adc z:tmpa4
        ; 959E SUBA <scroll_dx
        sec
        sbc z:scroll_dx
        ; 95A0 STD <<-$0A,X
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
        ; 95A2 RTS
        rts
