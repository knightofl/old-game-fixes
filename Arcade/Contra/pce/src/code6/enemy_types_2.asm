; CODE6: 아케이드 코드 E06F - E49D 를 옮긴 것(원본: src/main/enemy_types_2.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 종류 28, 상태 0.
burst_28_init:
        ; E06F LDU #burst_28_anims
        ldx #<(burst_28_anims)
        stx z:rU
        ldx #>(burst_28_anims)
        stx z:rU+1
        ; E072 JSR enemy_anim_start
        jsr far_s_enemy_anim_start
        ; E075 LDU #burst_28_sizes ; 크기 $00, $1E, 내구력 14
        ldx #<(burst_28_sizes)
        stx z:rU
        ldx #>(burst_28_sizes)
        stx z:rU+1
        ; E078 JMP burst_init_sizes
        jmp far_s_burst_init_sizes

; 유형 26, 상태 1: 가장 가까운 플레이어 쪽으로 속도 설정, 프레임당 2.25 픽셀.
thrown_26_aim:
        ; E298 JSR target_nearest_player
        jsr far_s_target_nearest_player
        ; E29B JSR aim_at_target ; 방향 0-15 를 +$18 에
        jsr far_s_aim_at_target
        ; E29E STA <saved_a
        sta z:saved_a
        ; E2A0 LDA #$0B ; 속도 표의 뱅크
        lda #$0B
        ; E2A2 STA IO_BANKSWITCH
        jsr setbank
        ; E2A5 LDA <saved_a
        lda z:saved_a
        ; E2A7 LDU #speeds_2_25px
        ldx #<(speeds_2_25px)
        stx z:rU
        ldx #>(speeds_2_25px)
        stx z:rU+1
        ; E2AA LDB <$18,X
        ldy #24
        lda (rX),y
        sta z:rB
        ; E2AD LSLB  ; 방향당 4바이트
        asl z:rB
        ; E2AE LSLB
        asl z:rB
        ; E2AF LEAU B,U
        lda z:rB
        clx
        tay
        bpl L668_
        dex
L668_:
        clc
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        ; E2B1 LDD ,U ; x 속도
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; E2B3 STD <<-2,X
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
        ; E2B5 LDD <<2,U ; y 속도
        ldy #3
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; E2B7 STD ,X
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        ; E2B9 LDA <<-$10,X
        tax
        clc
        lda z:rX
        adc #<(-16)
        sta z:rP
        lda z:rX+1
        adc #>(-16)
        sta z:rP+1
        txa
        lda (rP)
        ; E2BB ORA #$40 ; 맞을 수 있고 해를 준다
        ora #$40
        ; E2BD STA <<-$10,X
        tax
        clc
        lda z:rX
        adc #<(-16)
        sta z:rP
        lda z:rX+1
        adc #>(-16)
        sta z:rP+1
        txa
        sta (rP)
        ; E2BF INC <<-$0E,X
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
        ; E2C1 BRA loc_E2F4
        jmp far_s_loc_E2F4

; 유형 1F, 상태 2: 낙하. 공기가 아닌 것(물 포함)에 닿으면 y 속도를 뒤집어 4분의 1로 한다.
bouncer_1f_fall:
        ; E46C LDA <<-$0C,X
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
        ; E46E LDB <<-$0A,X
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
        ; E470 ADDA #$10 ; 물체 가운데의 아래쪽 점
        clc
        adc #$10
        ; E472 ADDB #$20
        tax
        lda z:rB
        clc
        adc #$20
        sta z:rB
        sax
        ; E474 JSR map_type_at ; 그곳의 배경 코드, 0 = 공기
        jsr far_s_map_type_at
        ; E477 BEQ loc_E48D
        beq loc_E48D
        ; E479 INC <<-$0E,X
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
        ; E47B LDA #$20 ; 32 프레임 동안 지면 검사 없음, 그래서 이 턱을 뚫고 떨어진다
        lda #$20
        ; E47D STA <$15,X
        ldy #21
        sta (rX),y
        ; E480 LDD ,X
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; E482 ASRA  ; 속도 / 4 ...
        cmp #$80
        ror a
        ; E483 RORB
        ror z:rB
        ; E484 ASRA
        cmp #$80
        ror a
        ; E485 RORB
        ror z:rB
        ; E486 COMA  ; ... 위쪽으로
        eor #$FF
        ; E487 COMB
        tax
        lda z:rB
        eor #$FF
        sta z:rB
        sax
        ; E488 ADDD #$0001
        tax
        clc
        lda z:rB
        adc #$01
        sta z:rB
        txa
        adc #$00
        ; E48B STD ,X
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
loc_E48D:
        ; E48D JSR enemy_accel_y_move ; 중력과 이동
        jsr far_s_enemy_accel_y_move
        ; E490 JSR enemy_anim_step
        jsr far_s_enemy_anim_step
        ; E493 JMP enemy_free_if_outside
        jmp far_s_enemy_free_if_outside

; 유형 1F, 상태 3: 상태 2와 같고 지면 검사가 없다.
bouncer_1f_rise:
        ; E496 DEC <$15,X
        ldy #21
        lda (rX),y
        dec a
        sta (rX),y
        ; E499 BNE loc_E48D
        bne loc_E48D
        ; E49B DEC <<-$0E,X ; 상태 2 로 복귀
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
        ; E49D BRA loc_E48D
        bra loc_E48D
