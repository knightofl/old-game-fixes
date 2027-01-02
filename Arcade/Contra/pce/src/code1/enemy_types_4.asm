; CODE1: 아케이드 코드 EA11 - EE5D 를 옮긴 것(원본: src/main/enemy_types_4.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 유형 3A (스테이지 6): 마지막 보스, 관찰: 외계인의 심장. 4부분, 난이도와 상관없이 내구력 32. 남은 내구력이 적을수록 빨리 뛴다. 끝나면 팔레트를 검정으로 페이드한다.
; 상태: 0 시작, 1 대기, 2 내구력 8 초과, 3 마지막 내구력 8, 4 폭발, 5 유형 21 연쇄, 6 멈춤, 7 페이드.
boss_3a_main:
        ; EA11 LDU #boss_3a_states
        ldx #<(boss_3a_states)
        stx z:rU
        ldx #>(boss_3a_states)
        stx z:rU+1
        ; EA14 JMP [B,U]
        ldx z:rB
        jmp (T_EA14,x)

; 유형 2F (스테이지 6): 관찰: 천장이나 바닥의 송곳니 난 입. 96-196 프레임마다 유도 물체 유형 40 을 내보낸다. 내구력 4.
hatch_2f_main:
        ; EB8A JSR enemy_damage
        jsr far_s_enemy_damage
        ; EB8D LDU #hatch_2f_states
        ldx #<(hatch_2f_states)
        stx z:rU
        ldx #>(hatch_2f_states)
        stx z:rU+1
        ; EB90 JMP [B,U]
        ldx z:rB
        jmp (T_EB90,x)

; 유형 36 (스테이지 6): 관찰: 바닥에 있는 골 진 알. 열리고 닫히며 유형 38 을 내보낸다. 내구력 16 + 2 * 난이도.
egg_36_main:
        ; EBCC JSR enemy_damage
        jsr far_s_enemy_damage
        ; EBCF LDU #egg_36_states
        ldx #<(egg_36_states)
        stx z:rU
        ldx #>(egg_36_states)
        stx z:rU+1
        ; EBD2 JMP [B,U]
        ldx z:rB
        jmp (T_EBD2,x)

; 유형 37 (스테이지 6): 천장의 알, 유형 36 과 같고 유형 39 를 내보낸다. 내구력 16 + 2 * 난이도.
egg_37_main:
        ; EC70 JSR enemy_damage
        jsr far_s_enemy_damage
        ; EC73 LDU #egg_37_states
        ldx #<(egg_37_states)
        stx z:rU
        ldx #>(egg_37_states)
        stx z:rU+1
        ; EC76 JMP [B,U]
        ldx z:rB
        jmp (T_EC76,x)

; 유형 38 (스테이지 6): 바닥의 알에서 나오는 생물, 따로 놓이기도 한다. 관찰: 분홍색, 긴 다리와 꼬리. 튀어 올랐다가 떨어지고, 왼쪽으로 달리다가 가까운 플레이어에게 뛰어든다. 내구력 2.
creature_38_main:
        ; EC8A JSR enemy_damage
        jsr far_s_enemy_damage
        ; EC8D LDU #creature_38_states
        ldx #<(creature_38_states)
        stx z:rU
        ldx #>(creature_38_states)
        stx z:rU+1
        ; EC90 JMP [B,U]
        ldx z:rB
        jmp (T_EC90,x)

; 유형 39: 천장의 알에서 나오는 생물. 상태 처리기는 F980-F9E8 에 있다.
creature_39_main:
        ; ED65 JSR enemy_damage
        jsr far_s_enemy_damage
        ; ED68 LDU #creature_39_states
        ldx #<(creature_39_states)
        stx z:rU
        ldx #>(creature_39_states)
        stx z:rU+1
        ; ED6B JMP [B,U]
        ldx z:rB
        jmp (T_ED6B,x)

; 유형 34 (스테이지 6): 관찰: 뿔 달린 거대한 외계인 머리. 소굴 입구의 4부분짜리 보스, 유형 35 무리를 내보낸다. 내구력 40 + 2 * 난이도. 죽은 뒤에도 스테이지는 계속된다.
; 필드: +$15 멈춤, +$2D 보여 준 그림의 수.
boss_34_main:
        ; ED6D LDA <<-$10,X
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
        ; ED6F BITA #$04 ; b2 = 죽는 중
        bit #$04
        ; ED71 BEQ loc_ED78
        beq loc_ED78
        ; ED73 LDA #$01
        lda #$01
        ; ED75 STA type34_dying ; 유형 35 도 모두 죽는다(D0A2)
        sta a:type34_dying
loc_ED78:
        ; ED78 LDA <<-$10,X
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
        ; ED7A ANDA #$20 ; 이 프레임에 맞음
        and #$20
        ; ED7C BEQ loc_ED8A
        beq loc_ED8A
        ; ED7E PSHS B
        ldx z:rB
        phx
        ; ED80 LDU #boss_34_hit_cycle_list ; 명중 색 애니메이션
        ldx #<(boss_34_hit_cycle_list)
        stx z:rU
        ldx #>(boss_34_hit_cycle_list)
        stx z:rU+1
        ; ED83 LDB #$01
        ldx #$01
        stx z:rB
        ; ED85 JSR color_anim_start
        jsr far_s_color_anim_start
        ; ED88 PULS B
        plx
        stx z:rB
loc_ED8A:
        ; ED8A JSR enemy_damage_split ; 죽을 때 D15D 가 유형 3B 와 3C 를 만든다
        jsr far_s_enemy_damage_split
        ; ED8D LDU #boss_34_states
        ldx #<(boss_34_states)
        stx z:rU
        ldx #>(boss_34_states)
        stx z:rU+1
        ; ED90 JMP [B,U]
        ldx z:rB
        jmp (T_ED90,x)

; 유형 35 (스테이지 6): 관찰: 웅크린 분홍색 애벌레. 무작위로 돌며 날아다니고 플레이어를 따라간다. 내구력 2. 유형 34 나 스테이지 목록에서 나온다(목록의 것은 모두 유형 34 보다 앞에 온다).
; 필드: -3 방향(짝수만), +$15 다음 회전까지의 프레임.
flyer_35_main:
        ; EE57 JSR enemy_damage
        jsr far_s_enemy_damage
        ; EE5A LDU #flyer_35_states
        ldx #<(flyer_35_states)
        stx z:rU
        ldx #>(flyer_35_states)
        stx z:rU+1
        ; EE5D JMP [B,U]
        ldx z:rB
        jmp (T_EE5D,x)
JT_b6_6697:
        jmp (T_b6_6697,x)
JT_A132:
        jmp (T_A132,x)
JT_A3D3:
        jmp (T_A3D3,x)
JT_A966:
        jmp (T_A966,x)
JT_AA20:
        jmp (T_AA20,x)
JT_AC82:
        jmp (T_AC82,x)
JT_AD9E:
        jmp (T_AD9E,x)
JT_B039:
        jmp (T_B039,x)
JT_B059:
        jmp (T_B059,x)
JT_B129:
        jmp (T_B129,x)
JT_CD12:
        jmp (T_CD12,x)
JT_CD31:
        jmp (T_CD31,x)
JT_E300:
        jmp (T_E300,x)
JT_E30B:
        jmp (T_E30B,x)
