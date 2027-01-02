; CODE5: 아케이드 코드 ED36 - ED60 를 옮긴 것(원본: src/main/enemy_types_4.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 유형 38, 상태 3: 위쪽에서 지면을 만날 때까지 뛴다.
creature_38_leap:
        ; ED36 LDA <<-$0C,X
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
        ; ED38 ADDA #$10
        clc
        adc #$10
        ; ED3A LDB <<-$0A,X ; 위쪽 가장자리의 점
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
        ; ED3C JSR map_type_at
        jsr far_s_map_type_at
        ; ED3F CMPA #$03 ; 코드 3은 허공으로 침
        cmp #$03
        ; ED41 BEQ creature_leap_on
        beq creature_leap_on
        ; ED43 TSTA
        tax
        ; ED44 BNE loc_ED4F ; 지면을 만났다
        bne loc_ED4F
creature_leap_on:
        ; ED46 JSR enemy_anim_step ; 계속 난다
        jsr far_s_enemy_anim_step
        ; ED49 JSR enemy_move
        jsr far_s_enemy_move
        ; ED4C JMP enemy_free_if_outside
        jmp far_s_enemy_free_if_outside
loc_ED4F:
        ; ED4F LDU #creature_38_ceiling_anims ; 뒤집힌 그림: 이제 천장에 매달린다
        ldx #<(creature_38_ceiling_anims)
        stx z:rU
        ldx #>(creature_38_ceiling_anims)
        stx z:rU+1

; 입력: U = 애니메이션 목록. 만난 면을 따라 계속 달린다.
creature_land:
        ; ED52 JSR enemy_anim_start
        rol a
        eor #1
        ror a
        jsr far_s_enemy_anim_start
        ; ED55 INC <<-$0E,X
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
        ; ED57 LDD #$0180 ; 왼쪽으로 프레임당 1.5 픽셀
        ldx #$80
        stx z:rB
        lda #$01
        ; ED5A STD <<-2,X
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
        tax
        lda z:rB
        ldy #1
        sta (rP),y
        sax
        ; ED5C CLR ,X ; y 속도 0
        tax
        cla
        sta (rX)
        sax
        ; ED5E CLR <<1,X
        ldy #1
        tax
        cla
        sta (rX),y
        sax
        ; ED60 BRA creature_leap_on
        bra creature_leap_on
