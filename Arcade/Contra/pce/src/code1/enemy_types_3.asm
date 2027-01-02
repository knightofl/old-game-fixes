; CODE1: 아케이드 코드 E49F - E9DC 를 옮긴 것(원본: src/main/enemy_types_3.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 유형 20 (스테이지 6, 둘). 관찰: 포탑이 달린 갈색 바퀴식 장갑차. "car"라는 이름은 잘못이다. 6부분, 내구력 57.
; 필드: -3 포 방향 $0A-$0C (왼쪽 아래에서 왼쪽까지), +$15 다음 회전 단계까지의 프레임, +$1D / +6 흔들림 스크립트, +$2D 멈춤(4프레임 단위), +$2E 명중 판정 전의 상태 바이트, +$35 기준 y. 부분 3(X+$30)이 포다.
car_main:
        ; E49F LDA <<-$10,X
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
        ; E4A1 STA <$2E,X ; enemy_damage 뒤에는 명중 비트가 사라진다
        ldy #46
        sta (rX),y
        ; E4A4 JSR enemy_damage_type20 ; 죽었으면 돌아오지 않는다
        jsr far_s_enemy_damage_type20
        ; E4A7 JSR car_damage_color ; 손상에 따른 색
        jsr far_s_car_damage_color
        ; E4AA LDU #car_states
        ldx #<(car_states)
        stx z:rU
        ldx #>(car_states)
        stx z:rU+1
        ; E4AD JMP [B,U]
        ldx z:rB
        jmp (T_E4AD,x)

; 유형 40 (스테이지 6): 유형 2F 가 내보내는 유도 물체(스크립트 F911). 관찰: 분홍색 가시 포자. 유형 2E 와 같지만 자체 그림을 쓰고 시작 속도는 프레임당 1.25 픽셀.
homing_40_main:
        ; E7B4 JSR enemy_damage
        jsr far_s_enemy_damage
        ; E7B7 LDU #homing_40_states
        ldx #<(homing_40_states)
        stx z:rU
        ldx #>(homing_40_states)
        stx z:rU+1
        ; E7BA JMP [B,U]
        ldx z:rB
        jmp (T_E7BA,x)

; 유형 2E (스테이지 5): 유형 2D 가 던지는 유도 물체. 관찰: 플레이어를 따라다니는 공. 내구력 1. 플레이어 쪽으로 날다가 감속하고, 그다음 플레이어를 따라간다.
; 필드: -3 국면, +6 / +$12 가속도 x / y, +$15 첫 x 속도의 상위 바이트.
homing_2e_main:
        ; E7CC JSR enemy_damage
        jsr far_s_enemy_damage
        ; E7CF LDU #homing_2e_states
        ldx #<(homing_2e_states)
        stx z:rU
        ldx #>(homing_2e_states)
        stx z:rU+1
        ; E7D2 JMP [B,U]
        ldx z:rB
        jmp (T_E7D2,x)

; 종류 2E, 상태 0.
homing_2e_init:
        ; E7D4 LDU #homing_2e_anims
        ldx #<(homing_2e_anims)
        stx z:rU
        ldx #>(homing_2e_anims)
        stx z:rU+1
loc_E7D7:
        ; E7D7 JSR enemy_anim_start
        jsr far_s_enemy_anim_start
        ; E7DA LDU #homing_sizes ; 크기 $09, $06, 내구력 1
        ldx #<(homing_sizes)
        stx z:rU
        ldx #>(homing_sizes)
        stx z:rU+1
        ; E7DD JMP set_sizes_hp
        jmp far_s_set_sizes_hp

; 유형 2C (스테이지 3): 4부분짜리 폭발. 끝나면 스테이지 승리. 기지의 핵인 유형 18 의 끝(DA39)에서 만든다.
boss_blast_main:
        ; E889 LDU #boss_blast_states
        ldx #<(boss_blast_states)
        stx z:rU
        ldx #>(boss_blast_states)
        stx z:rU+1
        ; E88C JMP [B,U]
        ldx z:rB
        jmp (T_E88C,x)

; 유형 21 (스테이지 6): 다른 효과가 없는 4부분짜리 폭발. 유형 3A 의 스크립트 F8BB 가 심장 둘레에 만든다.
blast_21_main:
        ; E8B4 LDU #blast_21_states
        ldx #<(blast_21_states)
        stx z:rU
        ldx #>(blast_21_states)
        stx z:rU+1
        ; E8B7 JMP [B,U]
        ldx z:rB
        jmp (T_E8B7,x)

; 유형 3B 와 3C: 배경 타일도 바꾸는 폭발(표 FB36). 유형 34 가 죽을 때 만든다.
blast_3b_main:
        ; E8C6 LDU #blast_3b_states
        ldx #<(blast_3b_states)
        stx z:rU
        ldx #>(blast_3b_states)
        stx z:rU+1
        ; E8C9 JMP [B,U]
        ldx z:rB
        jmp (T_E8C9,x)

; 유형 41: 스테이지 인덱스 6의 적 목록에 있는 보이지 않는 스위치. 보병 생성을 끄거나 켜고($3B62) 스스로 사라진다. 놓인 거리: 1536 (끔, 장갑차 구간), 1920 (켬), 5120 (끔, 소굴).
switch_41_main:
        ; E8DD LDA spawning_off
        lda a:spawning_off
        ; E8E0 BEQ loc_E8E7
        beq loc_E8E7
        ; E8E2 CLR spawning_off ; 꺼져 있었음: 다시 켠다
        stz a:spawning_off
        ; E8E5 BRA loc_E8EA
        jmp far_s_enemy_free
loc_E8E7:
        ; E8E7 INC spawning_off ; 끔
        inc a:spawning_off
loc_E8EA:
        ; E8EA JMP enemy_free
        jmp far_s_enemy_free

; 유형 42: 유형 41 처럼 보이지 않는 스위치, homing_off 용. 5856 (끔)과 6088 (켬)에 놓인다. 두 플래그 다 스테이지 시작 때 0이므로(b0:7212) 스위치가 어긋날 수 없다.
switch_42_main:
        ; E8ED LDA homing_off
        lda a:homing_off
        ; E8F0 BEQ loc_E8F7
        beq loc_E8F7
        ; E8F2 CLR homing_off ; 유도 켬
        stz a:homing_off
        ; E8F5 BRA loc_E8FA
        jmp far_s_enemy_free
loc_E8F7:
        ; E8F7 INC homing_off ; 유도 끔
        inc a:homing_off
loc_E8FA:
        ; E8FA JMP enemy_free
        jmp far_s_enemy_free

; 유형 30-33 (스테이지 인덱스 6): 유형 7 탄 6개를 한 줄로 내보내는 발사구. 유형이 방향을 정한다: 30 아래, 31 위, 32 왼쪽, 33 오른쪽. 관찰: 불길을 뿜는 노즐.
emitter_main:
        ; E8FD LDU #emitter_states
        ldx #<(emitter_states)
        stx z:rU
        ldx #>(emitter_states)
        stx z:rU+1
        ; E900 JMP [B,U]
        ldx z:rB
        jmp (T_E900,x)

; 적 탄 유형 7 (탄 표 A151 의 항목 A15F, 기록은 X=$1540 부터): 유형 30-33 이 만드는 한 줄의 6조각 가운데 하나. 관찰: 모여서 세로나 가로로 뻗은 불길이 된다.
; 필드: -3 방향(0 아래, 1 위, 2 왼쪽, 3 오른쪽), +6 조각 번호 5-0, +7 타이머. 상태 0 시작, 1 대기, 2 뻗어 나감, 3 멈춰 있다가 사라짐.
; 대기 시간이 서로 달라서 조각들이 한 줄로 퍼지고 거의 함께 사라진다.
eshot7_main:
        ; E973 LDU #eshot7_states
        ldx #<(eshot7_states)
        stx z:rU
        ldx #>(eshot7_states)
        stx z:rU+1
        ; E976 LDB <<-$0E,X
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
        sta z:rB
        sax
        ; E978 LSLB
        asl z:rB
        ; E979 JMP [B,U]
        ldx z:rB
        jmp (T_E979,x)

; 유형 3D, 3E, 3F (스테이지 6). 관찰: 막대에 달려 위아래로 미끄러지는 가시 공. 닿으면 해롭고 탄은 통과한다. 경로만 서로 다르다.
; 유형 3D: path_3d, 느리고 고르다.
press_3d_main:
        ; E9CF LDU #press_3d_states
        ldx #<(press_3d_states)
        stx z:rU
        ldx #>(press_3d_states)
        stx z:rU+1
        ; E9D2 JMP [B,U]
        ldx z:rB
        jmp (T_E9D2,x)

; 유형 3E: path_3e, 24 프레임 아래로, 96 대기, 24 프레임 위로, 96 대기.
press_3e_main:
        ; E9D4 LDU #press_3e_states
        ldx #<(press_3e_states)
        stx z:rU
        ldx #>(press_3e_states)
        stx z:rU+1
        ; E9D7 JMP [B,U]
        ldx z:rB
        jmp (T_E9D7,x)

; 유형 3F: path_3f, 12 프레임 아래로, 128 대기, 12 프레임 위로, 128 대기.
press_3f_main:
        ; E9D9 LDU #press_3f_states
        ldx #<(press_3f_states)
        stx z:rU
        ldx #>(press_3f_states)
        stx z:rU+1
        ; E9DC JMP [B,U]
        ldx z:rB
        jmp (T_E9DC,x)
