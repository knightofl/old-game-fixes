; CODE3: 아케이드 코드 EA16 - EDAA 를 옮긴 것(원본: src/main/enemy_types_4.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 종류 3A, 상태 0.
boss_3a_init:
        ; EA16 LDU #boss_3a_colors ; 공유 색 순환
        ldx #<(boss_3a_colors)
        stx z:rU
        ldx #>(boss_3a_colors)
        stx z:rU+1
        ; EA19 JSR enemy_color_start
        jsr far_s_enemy_color_start
        ; EA1C LDA #$FF
        lda #$FF
        ; EA1E STA <auto_scroll ; 자동 스크롤, 속도 -1, 보스를 화면으로 들여온다. 새 보병도 막는다
        sta z:auto_scroll
        ; EA20 LDA <<2,X
        ldy #2
        lda (rX),y
        ; EA22 ORA #$10 ; b4 = 장갑: 맞을 때 다른 소리
        ora #$10
        ; EA24 STA <<2,X
        ldy #2
        sta (rX),y
        ; EA26 LDU #boss_3a_sizes ; 크기 $00, $18, 내구력 32
        ldx #<(boss_3a_sizes)
        stx z:rU
        ldx #>(boss_3a_sizes)
        stx z:rU+1
        ; EA29 JSR set_sizes_hp
        jsr set_sizes_hp
        ; EA2C LDU #boss_3a_anims
        ldx #<(boss_3a_anims)
        stx z:rU
        ldx #>(boss_3a_anims)
        stx z:rU+1
        ; EA2F JSR enemy_anim_start
        jsr far_s_enemy_anim_start
        ; EA32 JMP boss_3a_pulse_speed ; 박동의 속도
        jmp far_s_boss_3a_pulse_speed

; 유형 3A, 상태 4: 폭발의 첫 표식에서 배경을 바꾸고 폭발 연쇄를 시작한다.
boss_3a_explode:
        ; EB02 JSR enemy_anim_step
        jsr far_s_enemy_anim_step
        ; EB05 LDA <script_event ; 표식에 도달했는가?
        lda z:script_event
        ; EB07 BEQ loc_EB1B
        beq loc_EB1B
        ; EB09 JSR map_replace_blocks ; 보스 아래의 배경 타일
        jsr map_replace_blocks
        ; EB0C LDU #boss_3a_chain_script ; 보스 둘레에 유형 21 폭발 14 개
        ldx #<(boss_3a_chain_script)
        stx z:rU
        ldx #>(boss_3a_chain_script)
        stx z:rU+1
        ; EB0F JSR spawn_script_start
        jsr spawn_script_start
        ; EB12 PSHS X
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ; EB14 JSR color_anim_stop_all ; 색 애니메이션을 모두 멈춘다
        jsr color_anim_stop_all
        ; EB17 PULS X
        plx
        stx z:rX+1
        plx
        stx z:rX
        ; EB19 INC <<-$0E,X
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
loc_EB1B:
        ; EB1B RTS
        rts

; 유형 3A, 상태 5: 스크립트가 끝날 때까지 폭발 연쇄.
boss_3a_chain:
        ; EB1C JSR enemy_anim_step
        jsr far_s_enemy_anim_step
        ; EB1F LDA <script_event
        lda z:script_event
        ; EB21 BEQ loc_EB29 ; 보스 자신의 폭발의 표식
        beq loc_EB29
        ; EB23 LDU #boss_3a_blank_list ; 4부분 모두 빈 그림
        ldx #<(boss_3a_blank_list)
        stx z:rU
        ldx #>(boss_3a_blank_list)
        stx z:rU+1
        ; EB26 JSR enemy_anim_start
        jsr far_s_enemy_anim_start
loc_EB29:
        ; EB29 JSR spawn_script_step
        jsr spawn_script_step
        ; EB2C LDA <script_event
        lda z:script_event
        ; EB2E BPL loc_EB37 ; 양수: 스크립트가 끝나지 않음
        bpl loc_EB37
        ; EB30 LDA #$80 ; 128 프레임 쉼
        lda #$80
        ; EB32 STA <$15,X
        ldy #21
        sta (rX),y
        ; EB35 INC <<-$0E,X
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
loc_EB37:
        ; EB37 RTS
        rts

; 유형 2F, 상태 0. 애니메이션은 고정 ROM에 있다.
hatch_2f_init:
        ; EB92 LDU #hatch_2f_anim_list
        ldx #<(hatch_2f_anim_list)
        stx z:rU
        ldx #>(hatch_2f_anim_list)
        stx z:rU+1
        ; EB95 JSR enemy_anim_start
        jsr far_s_enemy_anim_start
        ; EB98 LDU #hatch_2f_sizes ; 크기 $00, $0D, 내구력 4
        ldx #<(hatch_2f_sizes)
        stx z:rU
        ldx #>(hatch_2f_sizes)
        stx z:rU+1
        ; EB9B JSR set_sizes_hp
        jsr set_sizes_hp
        ; EB9E BSR hatch_2f_restart
        jsr hatch_2f_restart
        ; EBA0 LDA #$01 ; 1프레임 뒤에 처음 내보낸다
        lda #$01
        ; EBA2 STA <$1D,X
        ldy #29
        sta (rX),y
        ; EBA5 RTS
        rts

; 유형 2F, 상태 2: 생성 스크립트를 진행한다.
hatch_2f_run:
        ; EBAC JSR spawn_script_step
        jsr spawn_script_step
        ; EBAF LDA <script_event
        lda z:script_event
        ; EBB1 BEQ loc_EBC6 ; 0 = 아무것도 만들지 않았다
        beq loc_EBC6

; 무작위 지연으로 스크립트를 다시 시작한다. 애니메이션을 진행하고 처리기를 끝낸다.
hatch_2f_restart:
        ; EBB3 LDU #hatch_2f_script ; 유형 $40, 오프셋 8, 8
        ldx #<(hatch_2f_script)
        stx z:rU
        ldx #>(hatch_2f_script)
        stx z:rU+1
        ; EBB6 JSR spawn_script_start
        jsr spawn_script_start
        ; EBB9 LDU #hatch_2f_delays ; $60, $B2, $80 또는 $C4프레임
        ldx #<(hatch_2f_delays)
        stx z:rU
        ldx #>(hatch_2f_delays)
        stx z:rU+1
        ; EBBC JSR random
        jsr far_s_random
        ; EBBF ANDA #$03
        and #$03
        ; EBC1 LDB A,U
        tay
        tax
        lda (rU),y
        sta z:rB
        sax
        ; EBC3 STB <$1D,X ; 스크립트의 지연을 대신한다
        tax
        lda z:rB
        ldy #29
        sta (rX),y
        sax
loc_EBC6:
        ; EBC6 JSR enemy_anim_step
        jsr far_s_enemy_anim_step
        ; EBC9 JMP enemy_free_if_outside
        jmp far_s_enemy_free_if_outside

; 종류 38, 상태 0.
creature_38_init:
        ; EC92 LDU #creature_38_run_anims
        ldx #<(creature_38_run_anims)
        stx z:rU
        ldx #>(creature_38_run_anims)
        stx z:rU+1

; 입력: U = 애니메이션 목록. 유형 38 과 39 의 시작(39 는 그다음 F986 에서 y 값을 뒤집는다).
creature_init_common:
        ; EC95 JSR enemy_anim_start
        jsr far_s_enemy_anim_start
        ; EC98 LDA <<-$10,X
        php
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
        plp
        ; EC9A ORA #$40 ; 맞을 수 있고 해를 준다
        ora #$40
        ; EC9C STA <<-$10,X
        php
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
        plp
        ; EC9E LDU #creature_init_data ; 크기 $0E, $0A, 내구력 2
        ldx #<(creature_init_data)
        stx z:rU
        ldx #>(creature_init_data)
        stx z:rU+1
        ; ECA1 JSR set_sizes_hp
        jsr set_sizes_hp
        ; ECA4 LDD ,U++
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L707_
        inc z:rU+1
L707_:
        inc z:rU
        bne L708_
        inc z:rU+1
L708_:
        ; ECA6 STD <<-2,X ; x 속도 $C0/256: 왼쪽으로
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
        ; ECA8 LDD ,U++
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L709_
        inc z:rU+1
L709_:
        inc z:rU
        bne L710_
        inc z:rU+1
L710_:
        ; ECAA STD ,X ; y 속도 -3 픽셀
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        ; ECAC LDD ,U++
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L711_
        inc z:rU+1
L711_:
        inc z:rU
        bne L712_
        inc z:rU+1
L712_:
        ; ECAE STD <$12,X ; y 가속도 $20/256
        ldy #18
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; ECB1 LDA <<2,X
        ldy #2
        lda (rX),y
        ; ECB3 ORA #$10 ; b4 = 장갑: 맞을 때 다른 소리
        ora #$10
        ; ECB5 STA <<2,X
        ldy #2
        sta (rX),y
        ; ECB7 LDB #$0C ; 방향 12 = 왼쪽
        ldx #$0C
        stx z:rB
        ; ECB9 STB <<-3,X
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; ECBB LDA #$48 ; 뛰어드는 x 거리: 72 픽셀
        lda #$48
        ; ECBD STA <$15,X
        ldy #21
        sta (rX),y
        ; ECC0 RTS
        rts

; 종류 34, 상태 0.
boss_34_init:
        ; ED92 LDU #boss_34_anims
        ldx #<(boss_34_anims)
        stx z:rU
        ldx #>(boss_34_anims)
        stx z:rU+1
        ; ED95 JSR enemy_anim_start
        jsr far_s_enemy_anim_start
        ; ED98 LDU #boss_34_cycle_list ; 보통 때의 색 애니메이션
        ldx #<(boss_34_cycle_list)
        stx z:rU
        ldx #>(boss_34_cycle_list)
        stx z:rU+1
        ; ED9B LDB #$01
        ldx #$01
        stx z:rB
        ; ED9D JSR color_anim_start
        jsr color_anim_start
        ; EDA0 CLR <$15,X ; 멈춤 없음
        ldy #21
        cla
        sta (rX),y
        ; EDA3 LDA #$FF
        lda #$FF
        ; EDA5 STA <auto_scroll ; 자동 스크롤, 속도 -1, 보스를 화면으로 들여온다. 새 보병도 막는다
        sta z:auto_scroll
        ; EDA7 LDU #boss_34_sizes ; 크기 $20, $18, 내구력 40
        ldx #<(boss_34_sizes)
        stx z:rU
        ldx #>(boss_34_sizes)
        stx z:rU+1

; set_sizes_scaled_hp 로 점프, 유형 36 과 37 도 쓴다.
set_sizes_scaled_hp_2:
        ; EDAA JMP set_sizes_scaled_hp
        jmp far_s_set_sizes_scaled_hp
