; CODE0: 아케이드 코드 EB66 - EBED 를 옮긴 것(원본: src/main/enemy_types_4.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 유형 3A: 애니메이션을 진행하고, 이벤트마다 박동의 속도를 설정한다. 출력: $10A1 = 이벤트.
boss_3a_pulse:
        ; EB66 JSR enemy_anim_step
        jsr enemy_anim_step
        ; EB69 LDA <script_event
        lda z:script_event
        ; EB6B BEQ loc_EB89 ; 0 = 이벤트 없음
        beq loc_EB89

; 네 부분 모두 현재 그림의 프레임 수를 내구력에 따라 넣는다.
boss_3a_pulse_speed:
        ; EB6D STA <saved_a
        sta z:saved_a
        ; EB6F LDA #$0B
        lda #$0B
        ; EB71 STA IO_BANKSWITCH
        jsr setbank
        ; EB74 LDA <saved_a
        lda z:saved_a
        ; EB76 LDU #boss_3a_pulse_frames ; 박동 표: 내구력 0에서 2프레임, 32 에서 42 프레임까지
        ldx #<(boss_3a_pulse_frames)
        stx z:rU
        ldx #>(boss_3a_pulse_frames)
        stx z:rU+1
        ; EB79 LDB <$1A,X ; 내구력
        ldy #26
        lda (rX),y
        sta z:rB
        ; EB7C LDA B,U
        ldy z:rB
        lda (rU),y
        ; EB7E STA <<-4,X ; 부분 1의 타이머
        php
        tax
        clc
        lda z:rX
        adc #<(-4)
        sta z:rP
        lda z:rX+1
        adc #>(-4)
        sta z:rP+1
        txa
        sta (rP)
        plp
        ; EB80 STA <$14,X ; 부분 2, 3, 4
        ldy #20
        sta (rX),y
        ; EB83 STA <$2C,X
        ldy #44
        sta (rX),y
        ; EB86 STA <$44,X
        ldy #68
        sta (rX),y
loc_EB89:
        ; EB89 RTS
        rts

; 유형 36, 상태 0. 유형 37 은 자체 그림을 가지고 EBD7 로 들어온다.
egg_36_init:
        ; EBD4 LDU #egg_36_anims
        ldx #<(egg_36_anims)
        stx z:rU
        ldx #>(egg_36_anims)
        stx z:rU+1
egg_init_common:
        ; EBD7 JSR enemy_anim_start
        jsr enemy_anim_start
        ; EBDA LDA <<2,X
        ldy #2
        lda (rX),y
        ; EBDC ORA #$10 ; b4 = 장갑: 맞을 때 다른 소리
        ora #$10
        ; EBDE STA <<2,X
        ldy #2
        sta (rX),y
        ; EBE0 JSR random
        jsr random
        ; EBE3 ANDA #$1F ; 열리기 전까지 난수 1-32 프레임
        and #$1F
        ; EBE5 ADDA #$01
        clc
        adc #$01
        ; EBE7 STA <$15,X
        ldy #21
        sta (rX),y
        ; EBEA LDU #egg_sizes ; 크기 $00, $0C, 내구력 16 + 2 * 난이도
        ldx #<(egg_sizes)
        stx z:rU
        ldx #>(egg_sizes)
        stx z:rU+1
        ; EBED JMP set_sizes_scaled_hp_2
        jmp set_sizes_scaled_hp
