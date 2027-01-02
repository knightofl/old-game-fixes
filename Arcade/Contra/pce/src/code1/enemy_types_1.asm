; CODE1: 아케이드 코드 D599 - DEBB 를 옮긴 것(원본: src/main/enemy_types_1.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ===== 적 종류 0, 7, 8-E, 10-14, 16-19, 1C-1E, 24, 27, 28, 2A, 2B =====
; 모든 처리기: X = 기록, B = 상태 * 2(-$0E 에서), CD1A 의 루프가 매 프레임 부른다.
; 좌표: x = 워드 -$0D (모니터 가로, 0 = 오른쪽 끝), y = +3 의 b0과 -$0A (모니터 세로, 0 = 맨 위).
; 반폭: +$0D 는 플레이어 접촉용, +$0F 는 플레이어 탄용. +$1A = 내구력. 상태 b6 설정 = 맞을 수 있음, b5 = 맞았음, b2 = 죽는 중.
; tmp $10A1 = 애니메이션 / 팔레트 / 경로 스크립트의 이벤트 비트: b0 = 표시에 도달, b7 = 스크립트의 끝.
; 종류 0: 구불구불 나는 비행체. 죽으면 같은 변형(+$16)의 아이템(종류 7)을 남긴다. 관찰: 붉은 십자가 있는 회색 캡슐, 스테이지 0, 3, 6.
flyer_main:
        ; D599 JSR enemy_damage_drop_item ; 피해와 죽음. 죽는 동안은 여기로 복귀하지 않는다
        jsr far_s_enemy_damage_drop_item
        ; D59C LDU #flyer_states
        ldx #<(flyer_states)
        stx z:rU
        ldx #>(flyer_states)
        stx z:rU+1
        ; D59F JMP [B,U] ; 상태 0 초기화, 1 비행
        ldx z:rB
        jmp (T_D59F,x)

; 종류 7: 아이템. 튀어나와 떨어진 뒤, 플레이어가 건드리거나 스크롤로 사라질 때까지 바닥에 놓여 있다. 관찰: 글자 R, S, F, B가 있는 붉은 매 휘장(변형 0, 3, 4, 5) 또는 휘장 없는 총(1 레이저, 2 기관총).
item_main:
        ; D62A LDU #item_states
        ldx #<(item_states)
        stx z:rU
        ldx #>(item_states)
        stx z:rU+1
        ; D62D JMP [B,U] ; 상태 0 초기화, 1 낙하 / 놓임
        ldx z:rB
        jmp (T_D62D,x)

; 종류 24: 기지 스테이지에서 보병이 떨어뜨리는 아이템(8AE0 에서 호출, 핵이 있는 방마다 최대 하나). y = $D0 까지 떨어진 뒤 플레이어를 기다린다. 그림은 종류 7과 같고 변형은 1-4.
item24_main:
        ; D70B JSR room_change_remove ; 방이 바뀌면 아이템을 제거하고, 그때는 여기로 복귀하지 않는다
        jsr far_s_room_change_remove
        ; D70E LDU #item24_states
        ldx #<(item24_states)
        stx z:rU
        ldx #>(item24_states)
        stx z:rU+1
        ; D711 JMP [B,U] ; 상태 0 초기화, 1 낙하, 2 바닥에 있음
        ldx z:rB
        jmp (T_D711,x)

; 종류 8, 9, A: 배경 한 줄을 한 단계에 64 픽셀씩 파괴하는 연쇄 폭발. 한 물체가 종류 8로 시작해 9와 A로 바뀐다. 관찰: 스테이지 0의 다리가 왼쪽에서 오른쪽으로 폭파된다.
; blast_step ($3B09)이 조각을 세어 이 물체와 둘째 물체(종류 B)가 번갈아 진행하게 한다. 영역 $3B00-$3FBF 는 86A8 에서 지워진다.
blast_main:
        ; D86F LDU #blast_states
        ldx #<(blast_states)
        stx z:rU
        ldx #>(blast_states)
        stx z:rU+1
        ; D872 JMP [B,U] ; 상태 0 초기화 ... 9 마지막 폭발. 종류 9는 상태 5, 종류 A는 상태 9로 들어온다
        ldx z:rB
        jmp (T_D872,x)

; 종류 18: 스테이지 인덱스 3의 보스 핵(목록 FE8A 의 끝에 한 번 배치). 내구력 22, 색 8로 나타낸다. 관찰: 외계 관문 한가운데의 심장 모양 문장, 파랑이다가 나중에 빨강과 노랑.
core18_main:
        ; D94C LDU #core18_states
        ldx #<(core18_states)
        stx z:rU
        ldx #>(core18_states)
        stx z:rU+1
        ; D94F JMP [B,U] ; 상태 0 초기화, 1 대기, 2 온전함, 3 약해짐, 4 폭발, 5 끝
        ldx z:rB
        jmp (T_D94F,x)

; 유형 C: 스테이지 인덱스 0의 보스 핵(목록 FD02). 4부분, 내구력 20. 죽음 처리는 자체 코드. 관찰: 요새 벽 아래쪽의 둥근 핵, 파란색이고 약해지면 빨간색. 벽에 구멍이 남는다.
core0c_main:
        ; DA4C LDU #core0c_states
        ldx #<(core0c_states)
        stx z:rU
        ldx #>(core0c_states)
        stx z:rU+1
        ; DA4F JMP [B,U] ; 상태 0 초기화, 1 대기, 2 스크롤이 끝나기를 대기, 3 온전함, 4 약해짐, 5 폭발, 6 끝
        ldx z:rB
        jmp (T_DA4F,x)

; 유형 12: 보스가 죽은 뒤($3B2D) 무작위 시점에 시작해 되풀이되는 폭발. 관찰: 핵이 부서진 뒤 스테이지 0의 벽에 다섯 개.
after_blast_main:
        ; DB5E LDU #after_blast_states
        ldx #<(after_blast_states)
        stx z:rU
        ldx #>(after_blast_states)
        stx z:rU+1
        ; DB61 JMP [B,U] ; 상태 0 초기화, 1 대기, 2 지연, 3 실행
        ldx z:rB
        jmp (T_DB61,x)

; 유형 1C: 유형 D와 같지만 아무 방향으로나 쏘고, 방향이 맞기를 기다리지 않으며, 내구력이 9다. 관찰: 같은 둥근 포, 스테이지 3의 외계인 문 왼쪽과 오른쪽.
gun_1c_main:
        ; DC8D JSR enemy_damage ; 피해와 죽음
        jsr far_s_enemy_damage
        ; DC90 LDU #gun_1c_states
        ldx #<(gun_1c_states)
        stx z:rU
        ldx #>(gun_1c_states)
        stx z:rU+1
        ; DC93 JMP [B,U] ; 상태는 유형 D와 같다
        ldx z:rB
        jmp (T_DC93,x)

; 유형 E: 왼쪽과 그 위 두 단계 사이(방향 $0C-$0E)에서만 도는 포. 탄 종류 1, 내구력 7. 관찰: 땅에서 솟아오르는 흰색과 금색 대포, 스테이지 0과 3.
gun_e_main:
        ; DCB1 JSR enemy_damage ; 피해와 죽음
        jsr far_s_enemy_damage
        ; DCB4 LDU #gun_e_states
        ldx #<(gun_e_states)
        stx z:rU
        ldx #>(gun_e_states)
        stx z:rU+1
        ; DCB7 JMP [B,U] ; 상태 0 초기화, 1 대기, 2 열기, 3 조준, 4 반동, 5 되돌리기, 6 닫기, 7 휴지
        ldx z:rB
        jmp (T_DCB7,x)

; 유형 13: 두 부분으로 된 고정포, 내구력 15, 탄 종류 2. 관찰: 스테이지 0 요새 벽의 오른쪽 대포.
gun_13_main:
        ; DD6D JSR enemy_damage ; 피해와 죽음
        jsr far_s_enemy_damage
        ; DD70 LDU #gun_13_states
        ldx #<(gun_13_states)
        stx z:rU
        ldx #>(gun_13_states)
        stx z:rU+1
        ; DD73 JMP [B,U] ; 상태 0 초기화, 1 대기, 2 발사, 3 반동
        ldx z:rB
        jmp (T_DD73,x)

; 유형 14: 유형 13 과 같고 한 부분, 피격 판정 반폭 6, 탄 종류 3. 관찰: 같은 벽의 왼쪽 대포, 포구만 내밀고 있다.
gun_14_main:
        ; DDB0 JSR enemy_damage ; 피해와 죽음
        jsr far_s_enemy_damage
        ; DDB3 LDU #gun_14_states
        ldx #<(gun_14_states)
        stx z:rU
        ldx #>(gun_14_states)
        stx z:rU+1
        ; DDB6 JMP [B,U] ; 상태는 유형 13 과 같다
        ldx z:rB
        jmp (T_DDB6,x)

; 유형 1E: 내구력 12, 손상 그림 세 장의 표적. 움직이거나 쏘지 않고, 화면을 벗어나도 기록이 비워지지 않는다. 관찰: 기지 방의 벽 앞에 서 있다가 금이 가는 장갑판(스테이지 1과 4).
target_1e_main:
        ; DDC5 LDA <<-$10,X ; 명중 비트를 보관한다, 피해 루틴이 지우기 때문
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
        ; DDC7 STA <$1D,X
        ldy #29
        sta (rX),y
        ; DDCA JSR enemy_damage_snd1f ; 피해와 죽음
        jsr far_s_enemy_damage_snd1f
        ; DDCD LDU #target_1e_states
        ldx #<(target_1e_states)
        stx z:rU
        ldx #>(target_1e_states)
        stx z:rU+1
        ; DDD0 JMP [B,U] ; 상태 0 초기화, 1 지연, 2 명중 대기
        ldx z:rB
        jmp (T_DDD0,x)

; 유형 1D: 192 프레임 뒤에 나타나는 고정포. 내구력 6, 탄 종류 4. 관찰: 붉은 매가 그려진 벽판이 열려 포가 된다, 스테이지 1과 4의 기지 방.
gun_1d_main:
        ; DE01 JSR enemy_damage_snd1f ; 피해와 죽음
        jsr far_s_enemy_damage_snd1f
        ; DE04 LDU #gun_1d_states
        ldx #<(gun_1d_states)
        stx z:rU
        ldx #>(gun_1d_states)
        stx z:rU+1
        ; DE07 JMP [B,U] ; 상태 0 초기화, 1 등장, 2 발사, 3 반동
        ldx z:rB
        jmp (T_DE07,x)

; 유형 10: 벽의 주 표적(D07F: 죽으면 D18E 에서 전투가 끝난다). 내구력 8, 손상 세 단계. 관찰: 붉은 매가 그려진 작은 둥근 판, 그다음 빛나는 고리. 도중의 기지 방(스테이지 1과 4).
target_10_main:
        ; DE5A JSR enemy_damage_boss ; 피해와 죽음
        jsr enemy_damage_boss
        ; DE5D LDU #target_10_states
        ldx #<(target_10_states)
        stx z:rU
        ldx #>(target_10_states)
        stx z:rU+1
        ; DE60 LDA <$1A,X ; 상태 처리기는 A로 내구력을 받는다
        ldy #26
        lda (rX),y
        ; DE63 JMP [B,U] ; 상태 0 초기화, 1 등장, 2-4 손상 단계
        ldx z:rB
        jmp (T_DE63,x)

; 유형 11: 주 표적, 내구력 16. 죽으면 $3B62 와 $3B2D 도 설정한다(D199). 관찰: 붉은 매가 그려진 큰 팔각 방패가 열려 노란 핵이 나온다, 스테이지 1과 4의 마지막 방.
target_11_main:
        ; DEB0 LDA <<-$10,X ; 명중 비트를 보관한다, 피해 루틴이 지우기 때문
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
        ; DEB2 STA <$1D,X
        ldy #29
        sta (rX),y
        ; DEB5 JSR enemy_damage_boss ; 피해와 죽음
        jsr enemy_damage_boss
        ; DEB8 LDU #target_11_states
        ldx #<(target_11_states)
        stx z:rU
        ldx #>(target_11_states)
        stx z:rU+1
        ; DEBB JMP [B,U] ; 상태 0 초기화, 1 등장, 2 전투
        ldx z:rB
        jmp (T_DEBB,x)
