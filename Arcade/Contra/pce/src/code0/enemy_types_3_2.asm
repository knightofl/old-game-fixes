; CODE0: 아케이드 코드 E5EB - E839 를 옮긴 것(원본: src/main/enemy_types_3.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 유형 2D: 스테이지 5의 두 보스(목록 FF9D). 관찰: 투구처럼 생긴 머리 둘. 흔들리는 두 상으로 갈라진 동안은 피격 불가. 유형 2E 를 던진다.
; 필드: -3 국면 0-4, +$12 흔들림 진폭(부호가 매 프레임 바뀜), +$13 최대 진폭, +$15 타이머. 내구력 14 + 2 * 난이도. (한 발 더 필요, E0EC 참고).
boss_2d_main:
        ; E5EB LDU #boss_2d_states
        ldx #<(boss_2d_states)
        stx z:rU
        ldx #>(boss_2d_states)
        stx z:rU+1
        ; E5EE JMP [B,U]
        ldx z:rB
        jmp (T_E5EE,x)

; 종류 2D, 상태 0.
boss_2d_init:
        ; E5F0 LDU #boss_2d_init_data ; 크기 $00, $08, 내구력 14
        ldx #<(boss_2d_init_data)
        stx z:rU
        ldx #>(boss_2d_init_data)
        stx z:rU+1
        ; E5F3 JSR set_sizes_scaled_hp
        jsr set_sizes_scaled_hp
        ; E5F6 LDD ,U++
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L697_
        inc z:rU+1
L697_:
        inc z:rU
        bne L698_
        inc z:rU+1
L698_:
        ; E5F8 STD <<-2,X ; $0040, 쓰이지 않음: 이 유형은 enemy_move 를 호출하지 않는다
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
        ; E5FA CLRA
        cla
        clc
        ; E5FB STA small_targets_dead ; 작은 표적이 하나도 파괴되지 않음
        sta a:small_targets_dead
        ; E5FE STA pair_dead
        sta a:pair_dead
        ; E601 STA <<-3,X
        php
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
        plp
        ; E603 LDA dip_difficulty_x2
        lda a:dip_difficulty_x2
        ; E606 STA boss_rate ; 시작 비율 = 2 * 난이도
        sta a:boss_rate
        ; E609 LDD #$0300 ; $0300 = 비율 한 단계마다 768 프레임
        stz z:rB
        lda #$03
        ; E60C STD boss_rate_timer
        sta a:boss_rate_timer
        ldx z:rB
        stx a:boss_rate_timer+1
        ; E60F LDU #boss_2d_anims
        ldx #<(boss_2d_anims)
        stx z:rU
        ldx #>(boss_2d_anims)
        stx z:rU+1
        ; E612 JMP enemy_anim_start
        jmp enemy_anim_start

; 유형 2D, 상태 1: 유형 25 넷이 모두 파괴될 때까지 숨어 있다.
boss_2d_wait:
        ; E615 LDA small_targets_dead
        lda a:small_targets_dead
        ; E618 CMPA #$04 ; 작은 표적 4개가 파괴되었는가?
        cmp #$04
        ; E61A BNE loc_E636
        bne loc_E636
        ; E61C JSR enemy_anim_step
        jsr enemy_anim_step
        ; E61F LDA <script_event
        lda z:script_event
        ; E621 BEQ loc_E636 ; 등장 그림의 끝
        beq loc_E636
        ; E623 LDA <<-$10,X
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
        ; E625 ORA #$40 ; 이제부터 맞을 수 있다
        ora #$40
        ; E627 STA <<-$10,X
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
        ; E629 INC spawning_off ; $3B62 값이 0이 아니면 새 보병 없음. 두 보스가 각각 1을 더하고, 다음 스테이지 시작 때 지워진다
        inc a:spawning_off
        ; E62C INC <<-$0E,X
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
        ; E62E LDU #boss_fight_colors_list ; 색 애니메이션 두 개(보스마다 시작시킨다)
        ldx #<(boss_fight_colors_list)
        stx z:rU
        ldx #>(boss_fight_colors_list)
        stx z:rU+1
        ; E631 LDB #$02
        ldx #$02
        stx z:rB
        ; E633 JMP color_anim_start
        jmp far_s_color_anim_start
loc_E636:
        ; E636 RTS
        rts

; 유형 2D, 국면 0: 상이 하나인 시간을 설정한다.
boss_2d_rest_start:
        ; E6B4 CLR <$12,X ; 진폭 0
        ldy #18
        cla
        sta (rX),y
        clc
        ; E6B7 LDA #$50 ; 최대 80 픽셀
        lda #$50
        ; E6B9 STA <$13,X
        ldy #19
        sta (rX),y
        ; E6BC LDA #$18 ; 효과 없음: A는 E6C4 에서 다시 읽는다
        lda #$18
        ; E6BE LDU #boss_2d_phase_times
        ldx #<(boss_2d_phase_times)
        stx z:rU
        ldx #>(boss_2d_phase_times)
        stx z:rU+1
        ; E6C1 LDB boss_rate
        ldx a:boss_rate
        stx z:rB
        ; E6C4 LDA B,U ; $20 에서 $11 프레임까지, 비율이 높을수록 짧다
        ldy z:rB
        lda (rU),y
        ; E6C6 STA <$15,X
        ldy #21
        sta (rX),y
        ; E6C9 INC <<-3,X
        php
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        lda (rP)
        inc a
        sta (rP)
        plp
        ; E6CB RTS
        rts

; 유형 2D, 국면 1: 상이 하나, 시간이 끝날 때까지 피격 가능.
boss_2d_rest:
        ; E6CC DEC <$15,X
        ldy #21
        lda (rX),y
        dec a
        sta (rX),y
        ; E6CF BNE loc_E6D9
        bne loc_E6D9
        ; E6D1 LDA <<-$10,X ; b6 끔: 갈라진 동안은 맞지 않는다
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
        ; E6D3 ANDA #$BF
        and #$BF
        ; E6D5 STA <<-$10,X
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
        ; E6D7 INC <<-3,X
        php
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        lda (rP)
        inc a
        sta (rP)
        plp
loc_E6D9:
        ; E6D9 RTS
        rts

; 유형 2D, 국면 2: 두 상이 벌어진다.
boss_2d_split:
        ; E6DA STA <saved_a
        sta z:saved_a
        ; E6DC LDA #$0B ; bB:7167 의 뱅크
        lda #$0B
        ; E6DE STA IO_BANKSWITCH
        jsr setbank
        ; E6E1 LDA <saved_a
        lda z:saved_a
        ; E6E3 JSR en_shake_grow ; 진폭 + 1, 반대쪽
        jsr en_shake_grow
        ; E6E6 LDA <script_event
        lda z:script_event
        ; E6E8 BEQ loc_E6FA ; 최대 진폭에 도달
        beq loc_E6FA
        ; E6EA LDU #boss_2d_phase_times
        ldx #<(boss_2d_phase_times)
        stx z:rU
        ldx #>(boss_2d_phase_times)
        stx z:rU+1
        ; E6ED LDB boss_rate
        ldx a:boss_rate
        stx z:rB
        ; E6F0 COMB  ; 표를 거꾸로 읽는다: 비율이 높을수록 길다
        lda z:rB
        eor #$FF
        sta z:rB
        sec
        ; E6F1 ANDB #$0F
        lda z:rB
        and #$0F
        sta z:rB
        ; E6F3 LDA B,U
        ldy z:rB
        lda (rU),y
        ; E6F5 STA <$15,X
        ldy #21
        sta (rX),y
        ; E6F8 INC <<-3,X
        php
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        lda (rP)
        inc a
        sta (rP)
        plp
loc_E6FA:
        ; E6FA RTS
        rts

; 유형 2D, 국면 3: 벌어진 채로 있는다.
boss_2d_apart:
        ; E6FB STA <saved_a
        sta z:saved_a
        ; E6FD LDA #$0B
        lda #$0B
        ; E6FF STA IO_BANKSWITCH
        jsr setbank
        ; E702 LDA <saved_a
        lda z:saved_a
        ; E704 JSR en_shake_grow ; 진폭은 그대로, 매 프레임 쪽을 바꾼다
        jsr en_shake_grow
        ; E707 DEC <$15,X
        ldy #21
        lda (rX),y
        dec a
        sta (rX),y
        ; E70A BNE loc_E70E
        bne loc_E70E
        ; E70C INC <<-3,X
        php
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        lda (rP)
        inc a
        sta (rP)
        plp
loc_E70E:
        ; E70E RTS
        rts

; 유형 2D, 국면 4: 두 상이 다시 합쳐진다.
boss_2d_join:
        ; E70F STA <saved_a
        sta z:saved_a
        ; E711 LDA #$0B
        lda #$0B
        ; E713 STA IO_BANKSWITCH
        jsr setbank
        ; E716 LDA <saved_a
        lda z:saved_a
        ; E718 JSR en_shake_shrink ; 진폭 - 1, 반대쪽
        jsr en_shake_shrink
        ; E71B LDA <script_event
        lda z:script_event
        ; E71D BEQ loc_E727 ; 진폭이 0인가?
        beq loc_E727
        ; E71F LDA <<-$10,X ; 다시 맞을 수 있음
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
        ; E721 ORA #$40
        ora #$40
        ; E723 STA <<-$10,X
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
        ; E725 CLR <<-3,X ; 국면 0
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        cla
        sta (rP)
        clc
loc_E727:
        ; E727 RTS
        rts

; 유형 2D: 시간에 따라 boss_rate 를 올린다. 플레이어가 죽은 뒤에는 최대 8. 두 보스가 다 호출하므로 둘일 때 타이머가 두 배로 빠르다. (호출 768 번 = 384 프레임).
boss_2d_rate:
        ; E728 LDA player_died ; 이 프레임에 플레이어가 죽었는가?
        lda a:player_died
        ; E72B BEQ loc_E739
        beq loc_E739
        ; E72D LDA boss_rate ; 비율을 8로 제한한다
        lda a:boss_rate
        ; E730 CMPA #$08
        cmp #$08
        rol a
        eor #1
        ror a
        ; E732 BCS loc_E739
        bcs loc_E739
        ; E734 LDA #$08
        lda #$08
        ; E736 STA boss_rate
        sta a:boss_rate
loc_E739:
        ; E739 LDY boss_rate_timer
        ldx a:boss_rate_timer+1
        stx z:rY
        ldx a:boss_rate_timer
        stx z:rY+1
        ; E73D LEAY <<-1,Y ; 다음 단계까지 한 프레임 줄인다
        ldx z:rY
        bne L699_
        dec z:rY+1
L699_:
        dec z:rY
        tay
        lda z:rY
        ora z:rY+1
        say
        ; E73F BNE loc_E754
        bne loc_E754
        ; E741 LDA boss_rate
        lda a:boss_rate
        ; E744 CMPA #$0F ; 15 = 최고 비율
        cmp #$0F
        ; E746 BCC loc_E749
        bcs loc_E749
        ; E748 INCA
        inc a
loc_E749:
        ; E749 STA boss_rate
        sta a:boss_rate
        ; E74C LDY #$0300 ; 호출 768 번 뒤에 다음 단계
        stz z:rY
        ldx #$03
        stx z:rY+1
        ; E750 CMPA #$0F ; 효과 없음: 분기가 바로 다음 명령으로 간다(E1FF 는 여기서 가속하지만 이 유형은 움직이지 않는다)
        cmp #$0F
        rol a
        eor #1
        ror a
        ; E752 BCC loc_E754
        bcc loc_E754
loc_E754:
        ; E754 STY boss_rate_timer
        ldx z:rY
        stx a:boss_rate_timer+1
        ldx z:rY+1
        stx a:boss_rate_timer
        ; E758 RTS
        rts

; 유형 2D: 지연이 끝나면 유형 2E 를 던진다. E22C 와 같은 방식.
boss_2d_throw:
        ; E759 DEC <$17,X
        ldy #23
        lda (rX),y
        dec a
        sta (rX),y
        ; E75C LDA <$17,X
        ldy #23
        lda (rX),y
        ; E75F CMPA #$08 ; 던지기 8프레임 전:
        cmp #$08
        ; E761 BNE loc_E76E
        bne loc_E76E
        ; E763 LDY <$1E,X
        ldy #30
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; E767 LDA <<-$10,Y ; 표적이 살아 있는가?
        tax
        clc
        lda z:rY
        adc #<(-16)
        sta z:rP
        lda z:rY+1
        adc #>(-16)
        sta z:rP+1
        txa
        lda (rP)
        ; E769 BITA #$40
        bit #$40
        ; E76B BEQ loc_E799 ; 아니오: 지연을 다시 시작한다
        bne *+5
        jmp loc_E799
        ; E76D RTS
        rts
loc_E76E:
        ; E76E LDA <$17,X
        ldy #23
        lda (rX),y
        ; E771 BEQ loc_E774 ; 지연이 끝나지 않음
        beq loc_E774
        ; E773 RTS
        rts
loc_E774:
        ; E774 LDY <$1E,X
        ldy #30
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; E778 LDA <<-$10,Y ; 표적을 다시 검사한다
        tax
        clc
        lda z:rY
        adc #<(-16)
        sta z:rP
        lda z:rY+1
        adc #>(-16)
        sta z:rP+1
        txa
        lda (rP)
        ; E77A BITA #$40
        bit #$40
        ; E77C BEQ loc_E799
        beq loc_E799
        ; E77E CLRA  ; 이 프레임에 보이는 상의 위치에서 시작한다
        cla
        ; E77F LDB <<-$0C,X
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sta z:rB
        sax
        ; E781 STD spawn_x
        sta a:spawn_x
        ldx z:rB
        stx a:spawn_x+1
        ; E784 LDB <<-$0A,X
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
        ; E786 STD spawn_y
        sta a:spawn_y
        ldx z:rB
        stx a:spawn_y+1
        ; E789 LDA #$2E ; 종류 $2E, 배치 0
        lda #$2E
        ; E78B LDB #$00
        stz z:rB
        ; E78D STD spawn_type
        sta a:spawn_type
        ldx z:rB
        stx a:spawn_type+1
        ; E790 STX <tmpa8
        ldx z:rX
        stx z:tmpa8+1
        ldx z:rX+1
        stx z:tmpa8
        ; E792 JSR enemy_spawn
        jsr far_s_enemy_spawn
        ; E795 LEAY ,X ; 새 물체의 기록, 쓰지 않음
        ldx z:rX
        stx z:rY
        ldx z:rX+1
        stx z:rY+1
        ; E797 LDX <tmpa8
        ldx z:tmpa8+1
        stx z:rX
        ldx z:tmpa8
        stx z:rX+1
loc_E799:
        ; E799 LDU #boss_2d_throw_times ; 비율에 따른 지연, $A0에서 8프레임까지 줄어든다
        ldx #<(boss_2d_throw_times)
        stx z:rU
        ldx #>(boss_2d_throw_times)
        stx z:rU+1
        ; E79C JSR random
        jsr random
        ; E79F LDB diff_level
        ldx a:diff_level
        stx z:rB
        ; E7A2 LSRB  ; 난이도 랭크 / 2 + boss_rate ...
        lsr z:rB
        ; E7A3 ADDB boss_rate
        tax
        lda z:rB
        clc
        adc a:boss_rate
        sta z:rB
        sax
        ; E7A6 CMPB #$0F ; ... 최대 15 로 제한
        ldx z:rB
        cpx #$0F
        ; E7A8 BCS loc_E7AC
        bcc loc_E7AC
        ; E7AA LDB #$0F
        ldx #$0F
        stx z:rB
loc_E7AC:
        ; E7AC ANDA #$0F ; 난수 0-15 를 더한다
        and #$0F
        ; E7AE ADDA B,U
        ldy z:rB
        clc
        adc (rU),y
        ; E7B0 STA <$17,X
        ldy #23
        sta (rX),y
        ; E7B3 RTS
        rts

; 유형 40, 상태 1: 시작 속도.
homing_40_aim:
        ; E7C1 JSR target_nearest_player
        jsr target_nearest_player
        ; E7C4 JSR aim_at_target ; 플레이어로 향하는 방향
        jsr aim_at_target
        ; E7C7 LDU #speeds_2_5px ; 2.5픽셀 속도, 아래에서 반으로 줄인다
        ldx #<(speeds_2_5px)
        stx z:rU
        ldx #>(speeds_2_5px)
        stx z:rU+1
        ; E7CA BRA homing_start
        jmp far_s_homing_start

; 유형 2E 와 40, 상태 2: 국면을 실행하고, 가속하고, 움직인다.
homing_fly:
        ; E82B LDU #homing_phases
        ldx #<(homing_phases)
        stx z:rU
        ldx #>(homing_phases)
        stx z:rU+1
        ; E82E LDB <<-3,X ; 국면 * 2
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        lda (rP)
        sta z:rB
        ; E830 LSLB
        asl z:rB
        ; E831 JSR [B,U]
        ldx z:rB
        jsr JT_E831
loc_E833:
        ; E833 JSR enemy_accel_xy_move ; 두 가속도를 더한 뒤 움직인다
        jsr enemy_accel_xy_move
        ; E836 JSR enemy_anim_step
        jsr enemy_anim_step
        ; E839 JMP enemy_free_if_outside
        jmp enemy_free_if_outside
