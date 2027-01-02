; CODE0: 아케이드 코드 E637 - E6B1 를 옮긴 것(원본: src/main/enemy_types_3.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 유형 2D, 상태 2: 자체 명중 처리, 그다음 -3의 국면.
boss_2d_fight:
        ; E637 LDA <<-$10,X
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
        ; E639 BITA #$20 ; 이 프레임에 맞음
        bit #$20
        ; E63B BEQ loc_E6A0
        bne *+5
        jmp loc_E6A0
        ; E63D BITA #$04 ; 이미 폭발 중
        bit #$04
        ; E63F BNE loc_E669
        bne loc_E669
        ; E641 LDB <$1A,X
        tax
        ldy #26
        lda (rX),y
        sta z:rB
        sax
        ; E644 SUBB #$01 ; 탄마다 내구력 1
        tax
        lda z:rB
        sec
        sbc #$01
        sta z:rB
        sax
        ; E646 STB <$1A,X
        tax
        lda z:rB
        ldy #26
        sta (rX),y
        sax
        ; E649 BCC loc_E682
        bcs loc_E682
        ; E64B INC pair_dead ; 보스 하나가 파괴되었다
        inc a:pair_dead
        ; E64E LDA boss_rate
        lda a:boss_rate
        ; E651 CMPA #$0D ; 나머지 하나가 빨라진다: boss_rate + 3, 최대 13
        cmp #$0D
        rol a
        eor #1
        ror a
        ; E653 BCC loc_E660
        bcc loc_E660
        ; E655 ADDA #$03
        clc
        adc #$03
        ; E657 CMPA #$0E
        cmp #$0E
        rol a
        eor #1
        ror a
        ; E659 BCS loc_E65D
        bcs loc_E65D
        ; E65B LDA #$0D ; 지금까지 실행된 적 없음: 첫 죽음 때 비율이 11 또는 12 일 때만
        lda #$0D
loc_E65D:
        ; E65D STA boss_rate
        sta a:boss_rate
loc_E660:
        ; E660 PSHS PC,B ; enemy_damage 와 같은 스택 프레임
        clx
        phx
        phx
        ldx z:rB
        phx
        ; E662 LDY #death_boss ; 보스 죽음 기록
        ldx #<(death_boss)
        stx z:rY
        ldx #>(death_boss)
        stx z:rY+1
        ; E666 JMP enemy_die
        jmp enemy_die
loc_E669:
        ; E669 LDY #death_normal ; 스테이지를 끝내지 않는 죽음 기록
        ldx #<(death_normal)
        stx z:rY
        ldx #>(death_normal)
        stx z:rY+1
        ; E66D LDA pair_dead
        lda a:pair_dead
        ; E670 CMPA #$02 ; 둘 중 마지막인가?
        cmp #$02
        ; E672 BNE loc_E67D
        bne loc_E67D
        ; E674 LDB #$80 ; 버그(무해): $80 = 음악 페이드아웃을 마지막 폭발의 모든 프레임에서 요청한다(72 프레임 측정함). 유형 15 는 한 번만 한다(E198)
        ldx #$80
        stx z:rB
        ; E676 JSR sound_request
        rol a
        eor #1
        ror a
        jsr far_s_sound_request
        ; E679 LDY #death_boss ; boss_dead 를 설정하는 죽음 기록
        ldx #<(death_boss)
        stx z:rY
        ldx #>(death_boss)
        stx z:rY+1
loc_E67D:
        ; E67D PSHS PC,B
        clx
        phx
        phx
        ldx z:rB
        phx
        ; E67F JMP enemy_die_run ; 폭발 진행 중
        jmp enemy_die_run
loc_E682:
        ; E682 ANDA #$DF ; 살아남음: 다음 명중을 받을 준비
        and #$DF
        ; E684 ORA #$40
        ora #$40
        ; E686 STA <<-$10,X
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
        ; E688 LDB #$15 ; 명중 소리
        ldx #$15
        stx z:rB
        ; E68A JSR sound_request
        rol a
        eor #1
        ror a
        jsr far_s_sound_request
        ; E68D LDB <$1A,X
        tax
        ldy #26
        lda (rX),y
        sta z:rB
        sax
        ; E690 CMPB #$06 ; 내구력 6 이하:
        ldx z:rB
        cpx #$06
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; E692 BLS loc_E69A
        bcs loc_E69A
        beq loc_E69A
        ; E694 LDU #boss_2d_hit_anims
        ldx #<(boss_2d_hit_anims)
        stx z:rU
        ldx #>(boss_2d_hit_anims)
        stx z:rU+1
        ; E697 JMP enemy_anim_start
        jmp enemy_anim_start
loc_E69A:
        ; E69A LDU #boss_2d_damaged_anims ; 손상된 그림
        ldx #<(boss_2d_damaged_anims)
        stx z:rU
        ldx #>(boss_2d_damaged_anims)
        stx z:rU+1
        ; E69D JMP enemy_anim_start
        jmp enemy_anim_start
loc_E6A0:
        ; E6A0 LDB <<-3,X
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
        ; E6A2 LSLB  ; 국면 * 2
        asl z:rB
        ; E6A3 LDU #boss_2d_phases
        ldx #<(boss_2d_phases)
        stx z:rU
        ldx #>(boss_2d_phases)
        stx z:rU+1
        ; E6A6 JSR [B,U]
        ldx z:rB
        jsr JT_E6A6
        ; E6A8 JSR boss_2d_rate
        jsr boss_2d_rate
        ; E6AB JSR target_nearest_player ; 가장 가까운 플레이어를 +$1E 에
        jsr target_nearest_player
        ; E6AE JSR boss_2d_throw
        jsr boss_2d_throw
        ; E6B1 JMP enemy_anim_step
        jmp enemy_anim_step
