; CODE1: 아케이드 코드 E067 - E432 를 옮긴 것(원본: src/main/enemy_types_2.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 유형 28 (스테이지 3): 유형 27 과 비슷한 두 부분짜리 해치, 연발당 5발. 내구력 14 + 2 * 난이도. 관찰: 마지막 기지 벽의 넓은 덧문, 검은 공 5개를 부채꼴로 떨어뜨린다.
burst_28_main:
        ; E067 JSR enemy_damage ; 죽었으면 돌아오지 않는다
        jsr far_s_enemy_damage
        ; E06A LDU #burst_28_states
        ldx #<(burst_28_states)
        stx z:rU
        ldx #>(burst_28_states)
        stx z:rU+1
        ; E06D JMP [B,U]
        ldx z:rB
        jmp (T_E06D,x)

; 유형 15: 스테이지 2의 보스(목록 FF81 의 첫 항목). 관찰: 위쪽 창 뒤에서 미끄러지는 둥근 기계 눈. 유형 25 넷이 끝나기를 기다렸다가 좌우로 오가며 유형 26 을 던진다.
; 내구력 32 + 2 * 난이도. 측정함: 그보다 한 발 더 필요하다($22 -> 35 번째 명중에서 죽음), E0EC 참고.
boss_15_main:
        ; E13E LDU #boss_15_states
        ldx #<(boss_15_states)
        stx z:rU
        ldx #>(boss_15_states)
        stx z:rU+1
        ; E141 JMP [B,U]
        ldx z:rB
        jmp (T_E141,x)

; 종류 15, 상태 0.
boss_15_init:
        ; E143 LDU #boss_15_init_data ; 크기 $00, $0A, 내구력 32
        ldx #<(boss_15_init_data)
        stx z:rU
        ldx #>(boss_15_init_data)
        stx z:rU+1
        ; E146 JSR set_sizes_scaled_hp
        jsr far_s_set_sizes_scaled_hp
        ; E149 LDD ,U++
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L665_
        inc z:rU+1
L665_:
        inc z:rU
        bne L666_
        inc z:rU+1
L666_:
        ; E14B STD <<-2,X ; x 속도: 왼쪽으로 1픽셀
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
        ; E14D CLRA
        cla
        clc
        ; E14E STA small_targets_dead
        sta a:small_targets_dead
        ; E151 STA boss_rate
        sta a:boss_rate
        ; E154 LDD #$00C0 ; $00C0 = 첫 가속까지 192 프레임
        ldx #$C0
        stx z:rB
        lda #$00
        ; E157 STD boss_rate_timer
        sta a:boss_rate_timer
        ldx z:rB
        stx a:boss_rate_timer+1
        ; E15A LDA #$04 ; 4프레임 뒤 첫 투척
        lda #$04
        ; E15C STA <$17,X
        ldy #23
        sta (rX),y
        ; E15F LDU #boss_15_anims
        ldx #<(boss_15_anims)
        stx z:rU
        ldx #>(boss_15_anims)
        stx z:rU+1
        ; E162 JMP enemy_anim_start
        jmp far_s_enemy_anim_start

; 유형 15, 상태 1: 표적 넷이 모두 파괴될 때까지 숨어 있다.
boss_15_wait:
        ; E165 LDA small_targets_dead
        lda a:small_targets_dead
        ; E168 CMPA #$04 ; 작은 표적 4개가 파괴되었는가?
        cmp #$04
        ; E16A BNE loc_E183
        bne loc_E183
        ; E16C JSR enemy_anim_step
        jsr far_s_enemy_anim_step
        ; E16F LDA <script_event ; 등장 그림의 끝
        lda z:script_event
        ; E171 BEQ loc_E183
        beq loc_E183
        ; E173 LDA <<-$10,X ; 이제부터 맞을 수 있다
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
        ; E175 ORA #$40
        ora #$40
        ; E177 STA <<-$10,X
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
        ; E179 INC <<-$0E,X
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
        ; E17B LDU #boss_fight_colors_list ; 색 애니메이션 두 개
        ldx #<(boss_fight_colors_list)
        stx z:rU
        ldx #>(boss_fight_colors_list)
        stx z:rU+1
        ; E17E LDB #$02
        ldx #$02
        stx z:rB
        ; E180 JMP color_anim_start
        jmp far_s_color_anim_start
loc_E183:
        ; E183 RTS
        rts

; 유형 26: 유형 15 가 플레이어에게 던진다. 관찰: 돌면서 고리가 되는 주황색 초승달. 쏘아 맞힐 수 있다(내구력 2 + 2 * 난이도, 한 발 더 필요). kill_all_enemies 를 무시하지만, 보스가 죽은 뒤에는 플레이어가 맞지 않는다(상태 바이트 $81).
thrown_26_main:
        ; E287 LDU #thrown_26_states
        ldx #<(thrown_26_states)
        stx z:rU
        ldx #>(thrown_26_states)
        stx z:rU+1
        ; E28A JMP [B,U]
        ldx z:rB
        jmp (T_E28A,x)

; 유형 22 와 23: 스테이지 인덱스 2의 끝에서 플레이어를 실어 가는 두 승강기. 유형 22 = 오른쪽(x = $18), 유형 23 = 왼쪽(x = $C8). 관찰: 좌우 기둥에 달린 작은 발판.
; y 속도는 위에 탄 플레이어를 위해 lift_right_speed / lift_left_speed 에 복사된다.
lift_right_main:
        ; E2FD LDU #lift_right_states
        ldx #<(lift_right_states)
        stx z:rU
        ldx #>(lift_right_states)
        stx z:rU+1
        ; E300 JSR [B,U]
        ldx z:rB
        jsr JT_E300
        ; E302 LDD ,X
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; E304 STD lift_right_speed ; 플레이어 코드가 이 속도로 움직인다
        sta a:lift_right_speed
        ldx z:rB
        stx a:lift_right_speed+1
        ; E307 RTS
        rts

; 유형 23: 왼쪽 승강기.
lift_left_main:
        ; E308 LDU #lift_left_states
        ldx #<(lift_left_states)
        stx z:rU
        ldx #>(lift_left_states)
        stx z:rU+1
        ; E30B JSR [B,U]
        ldx z:rB
        jsr JT_E30B
        ; E30D LDD ,X
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; E30F STD lift_left_speed ; 위와 같음, 왼쪽 승강기용
        sta a:lift_left_speed
        ldx z:rB
        stx a:lift_left_speed+1
        ; E312 RTS
        rts

; 유형 23, 상태 0: 같은 그림, 좌우 반전.
lift_left_init:
        ; E313 LDU #lift_anims
        ldx #<(lift_anims)
        stx z:rU
        ldx #>(lift_anims)
        stx z:rU+1
        ; E316 JSR enemy_anim_start
        jsr far_s_enemy_anim_start
        ; E319 LDA <<3,X
        ldy #3
        lda (rX),y
        ; E31B EORA #$20 ; b5 = 칩의 y 뒤집기 = 모니터에서는 좌우
        eor #$20
        ; E31D STA <<3,X
        ldy #3
        sta (rX),y
        ; E31F BRA loc_E330
        bra loc_E330

; 유형 22, 상태 0. 두 승강기의 변수도 초기화한다.
lift_right_init:
        ; E321 CLR lift_right_go ; 아무도 올라타지 않음
        stz a:lift_right_go
        ; E324 CLR lift_left_go
        stz a:lift_left_go
        ; E327 CLR lifts_done
        stz a:lifts_done
        clc
        ; E32A LDU #lift_anims
        ldx #<(lift_anims)
        stx z:rU
        ldx #>(lift_anims)
        stx z:rU+1
        ; E32D JSR enemy_anim_start
        jsr far_s_enemy_anim_start
loc_E330:
        ; E330 LDU #lift_sizes ; 크기 $10, $04, 4 (CF90 용 발판 종류)
        ldx #<(lift_sizes)
        stx z:rU
        ldx #>(lift_sizes)
        stx z:rU+1
        ; E333 LDD ,U++
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L669_
        inc z:rU+1
L669_:
        inc z:rU
        bne L670_
        inc z:rU+1
L670_:
        ; E335 STA <<$0D,X
        ldy #13
        sta (rX),y
        ; E337 STB <<$0F,X
        lda z:rB
        ldy #15
        sta (rX),y
        ; E339 LDA ,U+
        lda (rU)
        inc z:rU
        bne L671_
        inc z:rU+1
L671_:
        ; E33B STA <$1A,X ; b3 이 켜져 있으면 내구력 값이 아니다
        ldy #26
        sta (rX),y
        ; E33E CLRA
        cla
        ; E33F CLRB
        stz z:rB
        ; E340 STD <<-2,X ; 움직이지 않음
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
        ; E342 STD ,X
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        ; E344 LDA <<-$10,X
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
        ; E346 ORA #$08 ; b3 = 올라설 수 있음
        ora #$08
        ; E348 STA <<-$10,X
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
        ; E34A INC <<-$0E,X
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
        ; E34C RTS
        rts

; 유형 23, 상태 1: 플레이어를 기다린다.
lift_left_wait:
        ; E34D LDA lift_left_go
        lda a:lift_left_go
        ; E350 BRA loc_E355
        bra loc_E355

; 유형 22, 상태 1: 플레이어를 기다린다.
lift_right_wait:
        ; E352 LDA lift_right_go
        lda a:lift_right_go
loc_E355:
        ; E355 BEQ loc_E36B ; 0 = 아무도 올라타지 않음(9D03 에서 설정)
        beq loc_E36B
        ; E357 LDD #$FF00 ; y 속도 -1: 프레임당 1픽셀 위로
        stz z:rB
        lda #$FF
        ; E35A STD ,X
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        ; E35C LDA lift_sound_on
        lda a:lift_sound_on
        ; E35F BNE loc_E369 ; 첫 승강기만 소리를 요청한다
        bne loc_E369
        ; E361 INC lift_sound_on
        inc a:lift_sound_on
        ; E364 LDB #$4B ; 승강기 소리
        ldx #$4B
        stx z:rB
        ; E366 JSR sound_request
        jsr far_s_sound_request
loc_E369:
        ; E369 INC <<-$0E,X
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
loc_E36B:
        ; E36B RTS
        rts

; 유형 22 와 23, 상태 3: 스테이지의 끝, 플레이어가 둘이면 두 승강기가 다 도착한 뒤에만.
lift_end_stage:
        ; E38B LDA <players_active
        lda a:players_active
        ; E38D ANDA #$03
        and #$03
        ; E38F CMPA #$03 ; 두 플레이어가 다 게임 중인가?
        cmp #$03
        ; E391 BNE loc_E39B ; 아니오: 승강기 하나면 된다
        bne loc_E39B
        ; E393 LDA lifts_done
        lda a:lifts_done
        ; E396 CMPA #$02 ; 두 승강기가 다 올라갔는가?
        cmp #$02
        ; E398 BEQ loc_E39B
        beq loc_E39B
        ; E39A RTS
        rts
loc_E39B:
        ; E39B INC <stage_clear ; $10D9 값이 0이 아니면 스테이지가 끝났다
        inc z:stage_clear
        ; E39D RTS
        rts

; 유형 1B, 실행되지 않음: 쓰이지 않는 유형. 어느 적 목록과 생성 스크립트에도 없고 만드는 코드도 없다. 실행된다면 좌우로 흔들리며 내려온다(path_1b), 닿으면 해롭고 내구력 1.
sway_1b_main:
        ; E39E JSR enemy_damage
        jsr far_s_enemy_damage
        ; E3A1 LDU #sway_1b_states
        ldx #<(sway_1b_states)
        stx z:rU
        ldx #>(sway_1b_states)
        stx z:rU+1
        ; E3A4 JMP [B,U]
        ldx z:rB
        jmp (T_E3A4,x)

; 유형 1A (스테이지 3): 이따금 유형 1F 를 떨어뜨리는 고정 위치. 관찰: 절벽의 구멍.
dropper_1a_main:
        ; E3E2 LDU #dropper_1a_states
        ldx #<(dropper_1a_states)
        stx z:rU
        ldx #>(dropper_1a_states)
        stx z:rU+1
        ; E3E5 JMP [B,U]
        ldx z:rB
        jmp (T_E3E5,x)

; 유형 1F (스테이지 3), 유형 1A 가 떨어뜨린다. 관찰: 바위. 128 프레임 동안 구멍에 걸려 있다가 떨어지며 턱에서 턱으로 튄다. 내구력 8.
bouncer_1f_main:
        ; E42C JSR enemy_damage
        jsr far_s_enemy_damage
        ; E42F LDU #bouncer_1f_states
        ldx #<(bouncer_1f_states)
        stx z:rU
        ldx #>(bouncer_1f_states)
        stx z:rU+1
        ; E432 JMP [B,U]
        ldx z:rB
        jmp (T_E432,x)
