; CODE3: 아케이드 코드 E4AF - E9F7 를 옮긴 것(원본: src/main/enemy_types_3.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 종류 20, 상태 0.
car_init:
        ; E4AF LDU #car_init_data ; 크기 $20, $1A, 내구력 57
        ldx #<(car_init_data)
        stx z:rU
        ldx #>(car_init_data)
        stx z:rU+1
        ; E4B2 JSR set_sizes_hp
        jsr set_sizes_hp
        ; E4B5 LDD ,U++
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L685_
        inc z:rU+1
L685_:
        inc z:rU
        bne L686_
        inc z:rU+1
L686_:
        ; E4B7 STD <<-2,X ; 왼쪽으로 x 속도 $C0/256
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
        ; E4B9 CLRA
        cla
        ; E4BA CLRB
        stz z:rB
        ; E4BB STD ,X ; y 속도 0
        sta (rX)
        tax
        lda z:rB
        ldy #1
        sta (rX),y
        sax
        ; E4BD LDB ,U+
        tax
        lda (rU)
        sta z:rB
        sax
        inc z:rU
        bne L687_
        inc z:rU+1
L687_:
        ; E4BF JSR eshoot_init ; 탄 종류 5, 첫 발사 지연을 설정한다
        jsr far_s_eshoot_init
        ; E4C2 LDA #$01
        lda #$01
        ; E4C4 STA <$15,X
        ldy #21
        sta (rX),y
        ; E4C7 LDA <<-$0A,X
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
        ; E4C9 STA <$35,X ; 흔들림을 뺀 y
        ldy #53
        sta (rX),y
        ; E4CC LDA #$01 ; 흔들림은 다음 프레임에 시작한다
        lda #$01
        ; E4CE STA <$1D,X
        ldy #29
        sta (rX),y
        ; E4D1 LDU #car_bobbing
        ldx #<(car_bobbing)
        stx z:rU
        ldx #>(car_bobbing)
        stx z:rU+1
        ; E4D4 STU <<6,X
        tax
        lda z:rU+1
        ldy #6
        sta (rX),y
        lda z:rU
        iny
        sta (rX),y
        txa
        ; E4D6 CLR <$2D,X ; 멈춤 없음
        ldy #45
        tax
        cla
        sta (rX),y
        clc
        sax
        ; E4D9 LDU #car_20_anims
        ldx #<(car_20_anims)
        stx z:rU
        ldx #>(car_20_anims)
        stx z:rU+1
        ; E4DC JSR enemy_anim_start
        jsr far_s_enemy_anim_start
        ; E4DF LDU #car_colors ; 공유 색 순환, 명중이 진행시킨다
        ldx #<(car_colors)
        stx z:rU
        ldx #>(car_colors)
        stx z:rU+1
        ; E4E2 JMP enemy_color_start
        jmp far_s_enemy_color_start

; 종류 3E, 상태 0.
press_3e_init:
        ; E9DE LDU #path_3e
        ldx #<(path_3e)
        stx z:rU
        ldx #>(path_3e)
        stx z:rU+1
        ; E9E1 BRA loc_E9EB
        bra loc_E9EB

; 종류 3F, 상태 0.
press_3f_init:
        ; E9E3 LDU #path_3f
        ldx #<(path_3f)
        stx z:rU
        ldx #>(path_3f)
        stx z:rU+1
        ; E9E6 BRA loc_E9EB
        bra loc_E9EB

; 유형 3D, 상태 0. 공통 부분은 U = 경로로 E9EB 에서 시작한다.
press_3d_init:
        ; E9E8 LDU #path_3d
        ldx #<(path_3d)
        stx z:rU
        ldx #>(path_3d)
        stx z:rU+1
loc_E9EB:
        ; E9EB JSR motion_script_start ; 프레임, x 속도, y 속도
        jsr motion_script_start
        ; E9EE LDU #press_3d_anims
        ldx #<(press_3d_anims)
        stx z:rU
        ldx #>(press_3d_anims)
        stx z:rU+1
        ; E9F1 JSR enemy_anim_start
        jsr far_s_enemy_anim_start
        ; E9F4 LDU #press_sizes ; 크기 $07, $00: 탄은 통과한다
        ldx #<(press_sizes)
        stx z:rU
        ldx #>(press_sizes)
        stx z:rU+1
        ; E9F7 JMP set_sizes_hp
        jmp set_sizes_hp
