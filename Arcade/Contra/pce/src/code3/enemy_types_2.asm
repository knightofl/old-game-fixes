; CODE3: 아케이드 코드 E3A6 - E452 를 옮긴 것(원본: src/main/enemy_types_2.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 종류 1B, 상태 0.
sway_1b_init:
        ; E3A6 LDU #path_1b
        ldx #<(path_1b)
        stx z:rU
        ldx #>(path_1b)
        stx z:rU+1
        ; E3A9 JSR motion_script_start ; 경로: 프레임, x 속도, y 속도
        jsr motion_script_start
        ; E3AC LDU #sway_1b_sizes ; 크기 $10, $10, 내구력 1
        ldx #<(sway_1b_sizes)
        stx z:rU
        ldx #>(sway_1b_sizes)
        stx z:rU+1
        ; E3AF LDD ,U++
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L675_
        inc z:rU+1
L675_:
        inc z:rU
        bne L676_
        inc z:rU+1
L676_:
        ; E3B1 STA <<$0D,X
        ldy #13
        sta (rX),y
        ; E3B3 STB <<$0F,X
        lda z:rB
        ldy #15
        sta (rX),y
        ; E3B5 LDA ,U+
        lda (rU)
        inc z:rU
        bne L677_
        inc z:rU+1
L677_:
        ; E3B7 STA <$1A,X
        ldy #26
        sta (rX),y
        ; E3BA INC <<-$0E,X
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
        tax
        lda (rP)
        inc a
        sta (rP)
        sax
        plp
        ; E3BC LDU #sway_1b_anims
        ldx #<(sway_1b_anims)
        stx z:rU
        ldx #>(sway_1b_anims)
        stx z:rU+1
        ; E3BF JMP enemy_anim_start
        jmp far_s_enemy_anim_start

; 종류 1A, 상태 0.
dropper_1a_init:
        ; E3E7 LDU #dropper_1a_anims
        ldx #<(dropper_1a_anims)
        stx z:rU
        ldx #>(dropper_1a_anims)
        stx z:rU+1
        ; E3EA JSR enemy_anim_start
        jsr far_s_enemy_anim_start
        ; E3ED JSR dropper_1a_restart ; 첫 지연
        jsr dropper_1a_restart
        ; E3F0 LDU #dropper_1a_sizes ; 크기 0과 0: 닿지도 맞지도 않는다
        ldx #<(dropper_1a_sizes)
        stx z:rU
        ldx #>(dropper_1a_sizes)
        stx z:rU+1

; 입력: U -> 접촉 판정 반폭, 피격 판정 반폭, 내구력. 다음 상태로. 출력: U는 3바이트 뒤. 여러 유형이 쓴다.
set_sizes_hp:
        ; E3F3 LDD ,U++
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L678_
        inc z:rU+1
L678_:
        inc z:rU
        bne L679_
        inc z:rU+1
L679_:
        ; E3F5 STA <<$0D,X ; 플레이어와의 접촉
        ldy #13
        sta (rX),y
        ; E3F7 STB <<$0F,X ; 플레이어 탄
        lda z:rB
        ldy #15
        sta (rX),y
        ; E3F9 LDA ,U+
        lda (rU)
        inc z:rU
        bne L680_
        inc z:rU+1
L680_:
        ; E3FB STA <$1A,X ; 내구력(난이도 가산 없음, E0BE 참고)
        ldy #26
        sta (rX),y
        ; E3FE INC <<-$0E,X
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
        tax
        lda (rP)
        inc a
        sta (rP)
        sax
        plp
        ; E400 RTS
        rts

; 생성 스크립트를 진행한다. 생성한 뒤에는 새 지연으로 다시 시작한다.
dropper_1a_step:
        ; E40E JSR spawn_script_step
        jsr spawn_script_step
        ; E411 LDA <script_event ; 0 = 아무것도 만들지 않았다
        lda z:script_event
        ; E413 BEQ loc_E42B
        beq loc_E42B

; 스크립트(같은 자리에 유형 1F 하나)를 dropper_delay_table (랭크) + 난수 0-31 의 지연으로 시작한다.
dropper_1a_restart:
        ; E415 LDU #dropper_1a_script ; 스크립트: 1프레임, 유형 $1F, 오프셋 없음
        ldx #<(dropper_1a_script)
        stx z:rU
        ldx #>(dropper_1a_script)
        stx z:rU+1
        ; E418 JSR spawn_script_start
        jsr spawn_script_start
        ; E41B LDU #dropper_delay_table ; $E0 에서 $70 프레임까지 줄어든다
        ldx #<(dropper_delay_table)
        stx z:rU
        ldx #>(dropper_delay_table)
        stx z:rU+1
        ; E41E LDB diff_level
        ldx a:diff_level
        stx z:rB
        ; E421 JSR random
        jsr far_s_random
        ; E424 ANDA #$1F ; 난수 0-31
        and #$1F
        ; E426 ADDA B,U
        ldy z:rB
        clc
        adc (rU),y
        ; E428 STA <$1D,X ; 스크립트의 지연을 대신한다
        ldy #29
        sta (rX),y
loc_E42B:
        ; E42B RTS
        rts

; 종류 1F, 상태 0.
bouncer_1f_init:
        ; E434 LDU #bouncer_1f_hang_anims
        ldx #<(bouncer_1f_hang_anims)
        stx z:rU
        ldx #>(bouncer_1f_hang_anims)
        stx z:rU+1
        ; E437 JSR enemy_anim_start
        jsr far_s_enemy_anim_start
        ; E43A LDA #$80 ; 떨어질 때까지 128 프레임
        lda #$80
        ; E43C STA <$15,X
        ldy #21
        sta (rX),y
        ; E43F LDU #bouncer_1f_init_data ; 크기 $0E, $0E, 내구력 8
        ldx #<(bouncer_1f_init_data)
        stx z:rU
        ldx #>(bouncer_1f_init_data)
        stx z:rU+1
        ; E442 JSR set_sizes_hp
        jsr set_sizes_hp
        ; E445 LDD ,U++
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L681_
        inc z:rU+1
L681_:
        inc z:rU
        bne L682_
        inc z:rU+1
L682_:
        ; E447 STD <<-2,X ; x 속도 $20/256: 천천히 왼쪽으로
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
        ; E449 CLR ,X ; y 속도 0
        cla
        sta (rX)
        ; E44B CLR <<1,X
        ldy #1
        cla
        sta (rX),y
        ; E44D LDD ,U++
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L683_
        inc z:rU+1
L683_:
        inc z:rU
        bne L684_
        inc z:rU+1
L684_:
        ; E44F STD <$12,X ; y 가속도 $10/256
        ldy #18
        sta (rX),y
        tax
        lda z:rB
        iny
        sta (rX),y
        sax
        ; E452 RTS
        rts
