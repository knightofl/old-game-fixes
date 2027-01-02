; CODE6: 아케이드 코드 E5D6 - E9CE 를 옮긴 것(원본: src/main/enemy_types_3.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 유형 20: 여덟 번째 명중마다 색 순환을 한 단계 진행한다. B는 보존. 한 대가 죽을 때까지 7단계. 색 스크립트의 잘못된 마지막 항목(bB:7AE2)에는 한 대로는 이르지 않는다.
car_damage_color:
        ; E5D6 PSHS B
        ldx z:rB
        phx
        ; E5D8 LDA <$2E,X
        ldy #46
        lda (rX),y
        ; E5DB BITA #$20 ; enemy_damage 전의 상태 바이트: b5 = 맞음
        bit #$20
        ; E5DD BEQ loc_E5E9
        beq loc_E5E9
        ; E5DF LDA <$1A,X
        ldy #26
        lda (rX),y
        ; E5E2 BITA #$07 ; 내구력이 8의 배수
        bit #$07
        ; E5E4 BNE loc_E5E9
        bne loc_E5E9
        ; E5E6 JSR enemy_color_step
        jsr far_s_enemy_color_step
loc_E5E9:
        ; E5E9 PULS B,PC
        plx
        stx z:rB
        rts

; 종류 40, 상태 0.
homing_40_init:
        ; E7BC LDU #homing_40_anims
        ldx #<(homing_40_anims)
        stx z:rU
        ldx #>(homing_40_anims)
        stx z:rU+1
        ; E7BF BRA loc_E7D7
        jmp far_s_loc_E7D7

; 유형 2C, 21, 3B, 3C, 상태 0: 폭발 그림, 접촉 없음.
blast_4part_init:
        ; E88E LDU #blast_4part_anims
        ldx #<(blast_4part_anims)
        stx z:rU
        ldx #>(blast_4part_anims)
        stx z:rU+1
        ; E891 JSR enemy_anim_start
        jsr far_s_enemy_anim_start
        ; E894 CLR <<$0D,X ; 플레이어나 탄과 접촉 없음
        ldy #13
        cla
        sta (rX),y
        ; E896 CLR <<$0F,X
        ldy #15
        cla
        sta (rX),y
        clc
        ; E898 INC <<-$0E,X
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
        ; E89A LDB #$2E ; 폭발 소리
        ldx #$2E
        stx z:rB
        ; E89C JMP sound_request
        jmp far_s_sound_request

; 유형 30-33, 상태 0.
emitter_init:
        ; E902 LDA <<-$0F,X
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
        ; E904 SUBA #$30 ; 변형 0-3 = 탄의 방향
        sec
        sbc #$30
        ; E906 STA <<-3,X
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        sta (rP)
        ; E908 LDU #emitter_anims ; 변형마다 애니메이션 목록 하나(넷이 모두 같다)
        ldx #<(emitter_anims)
        stx z:rU
        ldx #>(emitter_anims)
        stx z:rU+1
        ; E90B LSLA
        asl a
        ; E90C LEAU A,U
        clx
        tay
        bpl L703_
        dex
L703_:
        clc
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        ; E90E JSR random
        jsr far_s_random
        ; E911 ANDA #$1F ; 첫 지연은 난수 0-31 (0은 256 으로 센다)
        and #$1F
        ; E913 STA <$17,X
        ldy #23
        sta (rX),y
        ; E916 INC <<-$0E,X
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
        ; E918 JMP enemy_anim_start
        jmp far_s_enemy_anim_start

; 탄 유형 7, 상태 3: 멈춰서 깜박이다가 기록을 비운다.
eshot7_stand:
        ; E9C5 JSR enemy_anim_step
        jsr far_s_enemy_anim_step
        ; E9C8 DEC <<7,X
        ldy #7
        lda (rX),y
        dec a
        sta (rX),y
        ; E9CA BNE loc_E9CE
        bne loc_E9CE
        ; E9CC CLR <<-$10,X ; 비어 있음
        tax
        clc
        lda z:rX
        adc #<(-16)
        sta z:rP
        lda z:rX+1
        adc #>(-16)
        sta z:rP+1
        txa
        cla
        sta (rP)
loc_E9CE:
        ; E9CE RTS
        rts
