; CODE1: 아케이드 코드 A962 - ADB2 를 옮긴 것(원본: src/main/foot_enemies2.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 종류 7: 자리 고정. 열리고, 로켓(탄 종류 3)을 수직으로 쏘고, 닫히고, 192 프레임 기다린다. 관찰: 땅 구멍 속의 고글 쓴 사람, 스테이지 6
foe7_lobber:
        ; A962 LDU #foe7_states
        ldx #<(foe7_states)
        stx z:rU
        ldx #>(foe7_states)
        stx z:rU+1
        ; A965 LSLB
        asl z:rB
        ; A966 JSR [B,U]
        ldx z:rB
        inx
        inx
        inx
        inx
        jsr JT_A966
        ; A968 CLR <<8,X ; 스프라이트 하나: 부분 2와 3은 숨긴다
        ldy #8
        cla
        sta (rX),y
        ; A96A CLR <$20,X
        ldy #32
        cla
        sta (rX),y
        ; A96D RTS
        rts

; 종류 $11: 종류 7과 같지만 맞지 않고, y = $BC-$C4 에 있을 때마다 열린다. 관찰: 스테이지 3
foe11_lobber_once:
        ; AA1C LDU #foe11_states
        ldx #<(foe11_states)
        stx z:rU
        ldx #>(foe11_states)
        stx z:rU+1
        ; AA1F LSLB
        asl z:rB
        ; AA20 JSR [B,U]
        ldx z:rB
        inx
        inx
        inx
        inx
        jsr JT_AA20
        ; AA22 CLR <<8,X ; 스프라이트 하나: 부분 2와 3은 숨긴다
        ldy #8
        cla
        sta (rX),y
        ; AA24 CLR <$20,X
        ldy #32
        cla
        sta (rX),y
        ; AA27 RTS
        rts
foe11_start:
        ; AA36 JSR foe7_start
        jsr far_s_foe7_start
        ; AA39 LDA #$81 ; b6 이 0: 맞지 않음
        lda #$81
        ; AA3B JSR foe_set_status
        jsr foe_set_status
        ; AA3E JSR foe_init_y_bit8 ; y의 비트 8
        jsr foe_init_y_bit8
        ; AA41 RTS
        rts

; 종류 8: 난이도로 정한 간격마다 떨어지는 탄(종류 8)을 쏜다. 상태 -1, -2 없음. 관찰: 스테이지 6 시작. 자신은 그림이 없고 포탄만 보인다
foe8_dropper:
        ; AA52 LDU #foe8_states
        ldx #<(foe8_states)
        stx z:rU
        ldx #>(foe8_states)
        stx z:rU+1
        ; AA55 LSLB
        asl z:rB
        ; AA56 JMP [B,U]
        ldx z:rB
        jmp (T_AA56,x)
foe8_launch:
        ; AA5F DEC <<5,X
        ldy #5
        lda (rX),y
        dec a
        sta (rX),y
        ; AA61 BNE loc_AA7C ; 아직 아님
        bne loc_AA7C
        ; AA63 LDU #foe8_interval_table
        ldx #<(foe8_interval_table)
        stx z:rU
        ldx #>(foe8_interval_table)
        stx z:rU+1
        ; AA66 LDA <difficulty ; 난이도 0-7
        lda z:difficulty
        ; AA68 LSRA
        lsr a
        ; AA69 LDA A,U ; 프레임 단위 간격
        tay
        lda (rU),y
        ; AA6B STA <<5,X
        ldy #5
        sta (rX),y
        ; AA6D JSR eshot_fire
        jsr far_s_eshot_fire
        ; AA70 BCC loc_AA7C ; 쏠 수 없음
        bcc loc_AA7C
        ; AA72 LDD #$0800 ; 탄 종류 8, 상태 0
        stz z:rB
        lda #$08
        ; AA75 STD <<-$0F,Y
        php
        tax
        clc
        lda z:rY
        adc #<(-15)
        sta z:rP
        lda z:rY+1
        adc #>(-15)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
        plp
        ; AA77 LDB #$17 ; 발사 소리
        ldx #$17
        stx z:rB
        ; AA79 JSR sound_request
        jsr far_s_sound_request
loc_AA7C:
        ; AA7C RTS
        rts

; 종류 9: 빈 핸들러, 실행되지 않는다. 만드는 코드가 없다
foe9_none:
        ; AA81 RTS
        rts

; 종류 $0B: 40 프레임 달리고 멈춰 막대 수류탄 4개(탄 종류 2, 조준)를 던지고 계속 달린다. 관찰: 스테이지 6
foeB_thrower:
        ; AA82 LDU #foeB_states
        ldx #<(foeB_states)
        stx z:rU
        ldx #>(foeB_states)
        stx z:rU+1
        ; AA85 LSLB
        asl z:rB
        ; AA86 JMP [B,U]
        ldx z:rB
        inx
        inx
        inx
        inx
        jmp (T_AA86,x)

; 대부분 종류의 상태 -1: 내구력을 다 잃음. 종류별 스크립트, 위로 튕김; 상태 -2
foe_die_start:
        ; AC05 LDA <<-$0F,X
        tax
        clc
        lda z:rX
        adc #<(-15)
        sta z:rP
        lda z:rX+1
        adc #>(-15)
        sta z:rP+1
        txa
        lda (rP)
        ; AC07 CMPA #$04 ; 유형 4
        cmp #$04
        ; AC09 BEQ loc_AC1C
        beq loc_AC1C
        ; AC0B CMPA #$14
        cmp #$14
        ; AC0D BEQ loc_AC21 ; 종류 $14 와 $15
        beq loc_AC21
        ; AC0F CMPA #$15
        cmp #$15
        ; AC11 BEQ loc_AC21
        beq loc_AC21
        ; AC13 CMPA #$20 ; 종류 $20, $21: 스프라이트 하나
        cmp #$20
        ; AC15 BCC loc_AC39
        bcs loc_AC39
        ; AC17 LDU #foe_die_script ; 나머지 모두
        ldx #<(foe_die_script)
        stx z:rU
        ldx #>(foe_die_script)
        stx z:rU+1
        ; AC1A BRA foe_die_with
        bra foe_die_with
loc_AC1C:
        ; AC1C LDU #foe4_die_script ; 유형 4
        ldx #<(foe4_die_script)
        stx z:rU
        ldx #>(foe4_die_script)
        stx z:rU+1
        ; AC1F BRA foe_die_with
        bra foe_die_with
loc_AC21:
        ; AC21 LDU #foe14_die_script ; 종류 $14, $15
        ldx #<(foe14_die_script)
        stx z:rU
        ldx #>(foe14_die_script)
        stx z:rU+1
foe_die_with:
        ; AC24 JSR script_set
        jsr far_s_script_set
        ; AC27 LDD #$FDC0 ; 위로 튕김, 프레임당 -2.25 픽셀
        ldx #$C0
        stx z:rB
        lda #$FD
        ; AC2A STD ,X
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        ; AC2C LDD #$FFC0 ; 그리고 천천히 왼쪽으로, -0.25
        ldx #$C0
        stx z:rB
        lda #$FF
        ; AC2F STD <<-2,X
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
        ; AC31 LDD #$3020 ; +5: 48 프레임 뒤 사라짐, +6: 32 프레임 동안 떨어짐
        ldx #$20
        stx z:rB
        lda #$30
        ; AC34 STD <<5,X
        ldy #5
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; AC36 DEC <<-$0E,X ; 상태 -2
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
        dec a
        sta (rP)
        ; AC38 RTS
        rts
loc_AC39:
        ; AC39 CLR <<8,X ; 부분 2와 3을 숨긴다
        ldy #8
        cla
        sta (rX),y
        ; AC3B CLR <$20,X
        ldy #32
        cla
        sta (rX),y
        ; AC3E LDU #foe_explosion_script ; 폭발 스크립트
        ldx #<(foe_explosion_script)
        stx z:rU
        ldx #>(foe_explosion_script)
        stx z:rU+1
        ; AC41 BRA foe_die_with
        bra foe_die_with

; 종류 $0C: 60 프레임마다 직선탄을 쏜다. 플레이어의 탄은 앞면에서 튕기고 x + 15, y + 15 인 점만 맞는다. 관찰: 강철 방패 뒤에 무릎 꿇은 사수, 스테이지 6. 점수를 주지 않는다
; 명중 검사를 직접 하므로 상태 바이트 b6 은 0으로 남는다. +$0D = 첫 발까지 1, +$0F = 방패에 맞은 횟수
; 버그: 명중 검사가 상태 -1과 -2에서도 돈다. 죽는 중에 다시 맞으면 죽음을 처음부터 다시 시작한다(플레이에서 45 번 명중 중 41 번; 48 프레임이 아니라 56-126 프레임 뒤 사라짐)
foeC_shielded:
        ; AC7E LDU #foeC_states
        ldx #<(foeC_states)
        stx z:rU
        ldx #>(foeC_states)
        stx z:rU+1
        ; AC81 LSLB
        asl z:rB
        ; AC82 JSR [B,U]
        ldx z:rB
        inx
        inx
        inx
        inx
        jsr JT_AC82
        ; AC84 BRA foeC_hit_test ; 다음은 명중 검사
        jmp far_s_foeC_hit_test

; 종류 6: 빈 핸들러, 실행되지 않는다. 만드는 코드가 없다(통로 밖에서는)
foe6_none:
        ; AD89 RTS
        rts

; 루틴이 없는 종류의 빈 핸들러
foe_none:
        ; AD99 RTS
        rts

; 종류 $0A 와 $0E: 숨은 사수. 열고, 쏘고, 다시 숨는다. +$30/+$31 = 원래 위치, +7 = 돌아온 횟수. 스테이지 0에서 관찰: $0A 벽 뒤에서 일어서는 저격수, $0E 풀밭에 엎드린 저격수
; 종류 $0A 는 8방향으로 겨누고 종류 $0E 는 수평으로 쏜다. 죽어도 난이도 / 4 번까지 돌아온다.
foeA_popup:
        ; AD9A LDU #foeA_states
        ldx #<(foeA_states)
        stx z:rU
        ldx #>(foeA_states)
        stx z:rU+1
        ; AD9D LSLB
        asl z:rB
        ; AD9E JSR [B,U] ; 상태 핸들러
        ldx z:rB
        inx
        inx
        inx
        inx
        jsr JT_AD9E
        ; ADA0 LDA <scroll_dy ; 원래 위치는 x로 스크롤을 따라가고,
        lda z:scroll_dy
        ; ADA2 NEGA
        eor #$FF
        inc a
        ; ADA3 ADDA <$30,X
        clc
        ldy #48
        adc (rX),y
        ; ADA6 STA <$30,X
        ldy #48
        sta (rX),y
        ; ADA9 LDA <scroll_dx ; y로도 따라간다
        lda z:scroll_dx
        ; ADAB NEGA
        eor #$FF
        inc a
        ; ADAC ADDA <$31,X
        clc
        ldy #49
        adc (rX),y
        ; ADAF STA <$31,X
        ldy #49
        sta (rX),y
        ; ADB2 RTS
        rts
