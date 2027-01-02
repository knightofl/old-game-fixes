; CODE0: 아케이드 코드 E0DF - E2FA 를 옮긴 것(원본: src/main/enemy_types_2.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 유형 25, 상태 2: 손상을 보여야 하므로 자체 명중 처리.
target_25_fight:
        ; E0DF LDA <<-$10,X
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
        ; E0E1 BITA #$20 ; b5 = 이 프레임에 맞음
        bit #$20
        ; E0E3 BEQ loc_E13B
        bne *+5
        jmp enemy_anim_step
        ; E0E5 BITA #$04 ; b2 = 이미 폭발 중
        bit #$04
        ; E0E7 BNE loc_E0FC
        bne loc_E0FC
        ; E0E9 LDB <$1A,X
        tax
        ldy #26
        lda (rX),y
        sta z:rB
        sax
        ; E0EC SUBB #$01 ; 탄마다 내구력 1. 수가 0 아래로 가면 죽는다: 내구력 + 1번 명중(유형 15, 26, 2D 도 같음)
        tax
        lda z:rB
        sec
        sbc #$01
        sta z:rB
        sax
        rol a
        eor #1
        ror a
        ; E0EE STB <$1A,X
        tax
        lda z:rB
        ldy #26
        sta (rX),y
        sax
        ; E0F1 BCC loc_E11D ; 아직 살아 있음
        bcc loc_E11D
        ; E0F3 PSHS PC,B ; enemy_damage 가 D0F0 에서 갖는 스택 프레임을 만든다(PC는 거기서 버려진다)
        clx
        phx
        phx
        ldx z:rB
        phx
        ; E0F5 LDY #death_normal ; 보통 죽음 기록
        ldx #<(death_normal)
        stx z:rY
        ldx #>(death_normal)
        stx z:rY+1
        ; E0F9 JMP enemy_die ; 소리, 점수, 폭발. 처리기를 호출한 쪽으로 돌아간다
        jmp enemy_die
loc_E0FC:
        ; E0FC JSR enemy_anim_step ; 폭발 중
        jsr enemy_anim_step
        ; E0FF LDA <script_event
        lda z:script_event
        ; E101 BNE loc_E104
        bne loc_E104
        ; E103 RTS
        rts
loc_E104:
        ; E104 BMI loc_E109 ; b7 = 폭발 끝남
        bmi loc_E109
        ; E106 JMP map_replace_blocks ; 표식: 그 아래의 배경 타일을 바꾼다
        jmp far_s_map_replace_blocks
loc_E109:
        ; E109 LDU #target_25_cycles_list ; 색 애니메이션 4개의 목록, 파괴된 표적마다 하나
        ldx #<(target_25_cycles_list)
        stx z:rU
        ldx #>(target_25_cycles_list)
        stx z:rU+1
        ; E10C LDB small_targets_dead
        ldx a:small_targets_dead
        stx z:rB
        ; E10F LSLB
        asl z:rB
        ; E110 LEAU B,U
        sta z:rT
        lda z:rB
        clx
        tay
        bpl L664_
        dex
L664_:
        clc
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        lda z:rT
        ; E112 INC small_targets_dead ; 파괴된 표적이 하나 늘었다
        inc a:small_targets_dead
        ; E115 LDB #$01
        ldx #$01
        stx z:rB
        ; E117 JSR color_anim_start ; 색 애니메이션 하나를 시작한다
        jsr far_s_color_anim_start
        ; E11A JMP enemy_free
        jmp enemy_free
loc_E11D:
        ; E11D ANDA #$DF ; 다시 판정되지 않으면 다음 프레임에는 맞지 않는다
        and #$DF
        ; E11F ORA #$40 ; 다시 맞을 수 있음
        ora #$40
        ; E121 STA <<-$10,X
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
        ; E123 LDB #$15 ; 명중 소리
        ldx #$15
        stx z:rB
        ; E125 JSR sound_request
        jsr far_s_sound_request
        ; E128 LDB <$1A,X
        tax
        ldy #26
        lda (rX),y
        sta z:rB
        sax
        ; E12B CMPB #$04 ; 남은 내구력 4 이하:
        ldx z:rB
        cpx #$04
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; E12D BLS loc_E135
        bcs loc_E135
        beq loc_E135
        ; E12F LDU #target_25_hit_anims ; 맞은 뒤의 그림
        ldx #<(target_25_hit_anims)
        stx z:rU
        ldx #>(target_25_hit_anims)
        stx z:rU+1
        ; E132 JMP enemy_anim_start
        jmp enemy_anim_start
loc_E135:
        ; E135 LDU #target_25_damaged_anims ; 손상된 그림
        ldx #<(target_25_damaged_anims)
        stx z:rU
        ldx #>(target_25_damaged_anims)
        stx z:rU+1
        ; E138 JMP enemy_anim_start
        jmp enemy_anim_start

; 유형 15, 상태 2: 자체 명중 처리, 이동과 투척.
boss_15_fight:
        ; E184 LDA <<-$10,X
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
        ; E186 BITA #$20 ; 이 프레임에 맞음
        bit #$20
        ; E188 BEQ loc_E1CD
        bne *+5
        jmp loc_E1CD
        ; E18A BITA #$04 ; 이미 폭발 중
        bit #$04
        ; E18C BNE loc_E1A6
        bne loc_E1A6
        ; E18E LDB <$1A,X
        tax
        ldy #26
        lda (rX),y
        sta z:rB
        sax
        ; E191 SUBB #$01 ; 탄마다 내구력 1
        tax
        lda z:rB
        sec
        sbc #$01
        sta z:rB
        sax
        ; E193 STB <$1A,X
        tax
        lda z:rB
        ldy #26
        sta (rX),y
        sax
        ; E196 BCC loc_E1AF
        bcs loc_E1AF
        ; E198 LDB #$80 ; 소리 명령 $80: 음악을 페이드아웃한다(사운드 CPU 810B). 여기서 한 번 요청
        ldx #$80
        stx z:rB
        ; E19A JSR sound_request
        rol a
        eor #1
        ror a
        jsr far_s_sound_request
        ; E19D PSHS PC,B ; enemy_damage 와 같은 스택 프레임
        clx
        phx
        phx
        ldx z:rB
        phx
        ; E19F LDY #death_boss ; 스테이지 보스의 죽음 기록: boss_dead 를 설정한다
        ldx #<(death_boss)
        stx z:rY
        ldx #>(death_boss)
        stx z:rY+1
        ; E1A3 JMP enemy_die ; 폭발의 시작
        jmp enemy_die
loc_E1A6:
        ; E1A6 PSHS PC,B ; 폭발 진행 중, D1B9 가 전투를 끝낸다
        clx
        phx
        phx
        ldx z:rB
        phx
        ; E1A8 LDY #death_boss
        ldx #<(death_boss)
        stx z:rY
        ldx #>(death_boss)
        stx z:rY+1
        ; E1AC JMP enemy_die_run
        jmp enemy_die_run
loc_E1AF:
        ; E1AF ANDA #$DF ; 다음 명중을 받을 준비
        and #$DF
        ; E1B1 ORA #$40
        ora #$40
        ; E1B3 STA <<-$10,X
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
        ; E1B5 LDB #$15 ; 명중 소리
        ldx #$15
        stx z:rB
        ; E1B7 JSR sound_request
        rol a
        eor #1
        ror a
        jsr far_s_sound_request
        ; E1BA LDB <$1A,X
        tax
        ldy #26
        lda (rX),y
        sta z:rB
        sax
        ; E1BD CMPB #$06 ; 내구력 6 이하:
        ldx z:rB
        cpx #$06
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; E1BF BLS loc_E1C7
        bcs loc_E1C7
        beq loc_E1C7
        ; E1C1 LDU #boss_15_hit_anims
        ldx #<(boss_15_hit_anims)
        stx z:rU
        ldx #>(boss_15_hit_anims)
        stx z:rU+1
        ; E1C4 JMP enemy_anim_start
        jmp enemy_anim_start
loc_E1C7:
        ; E1C7 LDU #boss_15_damaged_anims ; 손상된 그림
        ldx #<(boss_15_damaged_anims)
        stx z:rU
        ldx #>(boss_15_damaged_anims)
        stx z:rU+1
        ; E1CA JMP enemy_anim_start
        jmp enemy_anim_start
loc_E1CD:
        ; E1CD BSR boss_15_move
        jsr boss_15_move
        ; E1CF JSR target_nearest_player ; 가장 가까운 플레이어를 +$1E 에
        jsr target_nearest_player
        ; E1D2 BSR boss_15_throw
        jsr boss_15_throw
        ; E1D4 JMP enemy_anim_step
        jmp enemy_anim_step

; 유형 26, 상태 2: 비행. 그림이 바뀌지 않는 자체 명중 처리.
thrown_26_fly:
        ; E2C3 LDA <<-$10,X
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
        ; E2C5 BITA #$20 ; 이 프레임에 맞음
        bit #$20
        ; E2C7 BEQ loc_E2F4
        beq loc_E2F4
        ; E2C9 BITA #$04 ; 이미 폭발 중
        bit #$04
        ; E2CB BNE loc_E2E0
        bne loc_E2E0
        ; E2CD LDB <$1A,X
        tax
        ldy #26
        lda (rX),y
        sta z:rB
        sax
        ; E2D0 SUBB #$01 ; 탄마다 내구력 1
        tax
        lda z:rB
        sec
        sbc #$01
        sta z:rB
        sax
        rol a
        eor #1
        ror a
        ; E2D2 STB <$1A,X
        tax
        lda z:rB
        ldy #26
        sta (rX),y
        sax
        ; E2D5 BCC loc_E2E9
        bcc loc_E2E9
        ; E2D7 PSHS PC,B ; enemy_damage 와 같은 스택 프레임
        clx
        phx
        phx
        ldx z:rB
        phx
        ; E2D9 LDY #death_normal ; 보통 죽음 기록
        ldx #<(death_normal)
        stx z:rY
        ldx #>(death_normal)
        stx z:rY+1
        ; E2DD JMP enemy_die
        jmp enemy_die
loc_E2E0:
        ; E2E0 PSHS PC,B
        clx
        phx
        phx
        ldx z:rB
        phx
        ; E2E2 LDY #death_normal
        ldx #<(death_normal)
        stx z:rY
        ldx #>(death_normal)
        stx z:rY+1
        ; E2E6 JMP enemy_die_run ; 폭발 진행 중
        jmp enemy_die_run
loc_E2E9:
        ; E2E9 ANDA #$DF ; 살아남음: 다음 명중을 받을 준비
        and #$DF
        ; E2EB ORA #$40
        ora #$40
        ; E2ED STA <<-$10,X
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
        ; E2EF LDB #$15 ; 명중 소리
        ldx #$15
        stx z:rB
        ; E2F1 JSR sound_request
        jsr far_s_sound_request
loc_E2F4:
        ; E2F4 JSR enemy_move ; 계속 난다, 화면 밖이면 기록을 비운다
        jsr enemy_move
        ; E2F7 JSR enemy_anim_step
        jsr enemy_anim_step
        ; E2FA JMP enemy_free_if_outside
        jmp enemy_free_if_outside
