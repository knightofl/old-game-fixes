* data_enemies_1 - 시작 주소 $F35F
* 배치형 적의 데이터 1.

* 대부분의 적이 쓰는 죽음 기록: x >= $80 일 때 소리, x < $80 일 때 소리, 점수 표, 폭발 부류 표, 죽음 시작, 죽음 진행
death_normal
        FDB    snd_die_28               ; F35F
        FDB    snd_die_29               ; F361
        FDB    enemy_scores             ; F363
        FDB    enemy_explosions         ; F365
        FDB    die_start                ; F367
        FDB    dying                    ; F369

* 유형 1D, 1E, 27 의 죽음 기록(enemy_damage_snd1f): x >= $80 일 때 소리, x < $80 일 때 소리, 점수 표, 폭발 부류 표, 죽음 시작, 죽음 진행
death_snd1f
        FDB    snd_die_1f               ; F36B
        FDB    snd_die_29b              ; F36D
        FDB    enemy_scores             ; F36F
        FDB    enemy_explosions         ; F371
        FDB    die_start                ; F373
        FDB    dying                    ; F375

* 유형 10, 11 의 죽음 기록: x >= $80 일 때 소리, x < $80 일 때 소리, 점수 표, 폭발 부류 표, 죽음 시작, 죽음 진행
death_core
        FDB    snd_die_22               ; F377
        FDB    snd_die_23               ; F379
        FDB    enemy_scores             ; F37B
        FDB    enemy_explosions         ; F37D
        FDB    die_start                ; F37F
        FDB    dying_boss               ; F381

* 유형 15 (E19F)와 2D (E662, E679)의 죽음 기록; D079 의 로더는 쓰이지 않음: x >= $80 일 때 소리, x < $80 일 때 소리, 점수 표, 폭발 부류 표, 죽음 시작, 죽음 진행
death_boss
        FDB    snd_die_22               ; F383
        FDB    snd_die_23               ; F385
        FDB    enemy_scores             ; F387
        FDB    enemy_explosions         ; F389
        FDB    die_start                ; F38B
        FDB    dying_stage_boss         ; F38D

* 유형 20의 죽음 기록: x >= $80일 때 소리, x < $80일 때 소리, 점수 표, 폭발 부류 표, 죽음 시작, 죽음 진행
death_car
        FDB    snd_die_2d               ; F38F
        FDB    snd_die_2d               ; F391
        FDB    enemy_scores             ; F393
        FDB    enemy_explosions         ; F395
        FDB    die_start                ; F397
        FDB    dying                    ; F399

* 유형 34의 죽음 기록: x >= $80일 때 소리, x < $80일 때 소리, 점수 표, 폭발 부류 표, 죽음 시작, 죽음 진행
death_split
        FDB    snd_die_2d               ; F39B
        FDB    snd_die_2d               ; F39D
        FDB    enemy_scores             ; F39F
        FDB    enemy_explosions         ; F3A1
        FDB    die_split                ; F3A3
        FDB    dying_split              ; F3A5

* 유형 0-6의 죽음 기록: 무기 아이템이 나타남: x >= $80 일 때 소리, x < $80 일 때 소리, 점수 표, 폭발 부류 표, 죽음 시작, 죽음 진행
death_drop_item
        FDB    snd_die_28               ; F3A7
        FDB    snd_die_29               ; F3A9
        FDB    enemy_scores             ; F3AB
        FDB    enemy_explosions         ; F3AD
        FDB    die_drop_item            ; F3AF
        FDB    dying                    ; F3B1

* die_drop_item 의 생성 스크립트: 유형 7, 바로 만듦(spawn_script_start): 지연 프레임 수, 적 유형, 부호 있는 x, y 오프셋; 끝 00
item_drop_script
        FCB    $00,$07,$00,$00          ; F3B3  0 뒤 유형 07, 위치 +0, +0
        FCB    $00                      ; F3B7  끝

* die_split 의 생성 스크립트, 유형 34 (spawn_script_start): 지연 프레임 수, 적 유형, 부호 있는 x, y 오프셋; 끝 00
split_script
        FCB    $01,$3B,$10,$E0          ; F3B8  1 뒤 유형 3B, 위치 +16, -32
        FCB    $04,$3C,$30,$48          ; F3BC  4 뒤 유형 3C, 위치 +48, +72
        FCB    $00                      ; F3C0  끝

* 폭발 부류(explosion_anims). 인덱스: 적 유형; 00-42 만 유형이고 나머지는 0
enemy_explosions
        FCB    $0B,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$01,$02,$00 ; F3C1  유형 00-0F
        FCB    $04,$03,$00,$05,$00,$0A,$00,$00,$00,$00,$00,$00,$01,$03,$0B,$0B ; F3D1  유형 10-1F
        FCB    $08,$00,$00,$00,$00,$09,$0B,$09,$00,$00,$00,$00,$00,$0A,$0B,$00 ; F3E1  유형 20-2F
        FCB    $00,$00,$00,$00,$06,$00,$0B,$0B,$00,$00,$00,$00,$00,$00,$00,$00 ; F3F1  유형 30-3F
        FCB    $0B,$00,$00,$00,$00,$00,$0B,$0B,$00,$00,$00,$00,$00,$00,$00,$00 ; F401  유형 40-4F

* 명령 4(b0:6790)에 줄 점수 번호: 1 = 300, 2 = 500, 3 = 700, 4 = 1000, 5 = 2000, 6 = 5000, 7 = 7000, 8 = 10000, 9 = 1000000. 인덱스: 적 유형; 00-42 만 유형
enemy_scores
        FCB    $01,$04,$04,$04,$04,$04,$04,$04,$01,$01,$01,$01,$08,$05,$05,$01 ; F411  유형 00-0F
        FCB    $05,$07,$01,$05,$05,$08,$01,$01,$08,$01,$01,$01,$05,$05,$02,$01 ; F421  유형 10-1F
        FCB    $06,$01,$01,$01,$04,$04,$01,$05,$05,$01,$01,$01,$01,$08,$01,$05 ; F431  유형 20-2F
        FCB    $01,$01,$01,$01,$08,$02,$05,$05,$02,$02,$09,$01,$01,$01,$01,$01 ; F441  유형 30-3F
        FCB    $01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01 ; F451  유형 40-4F

* 뱅크 B의 애니메이션 목록(부류 3은 고정 ROM). 인덱스: 폭발 부류; 부류 7은 없음
explosion_anims
        FDB    enemy_death_0_anims      ; F461  부류 0
        FDB    enemy_death_1_anims      ; F463  부류 1
        FDB    enemy_death_2_anims      ; F465  부류 2
        FDB    explosion_3_list         ; F467  부류 3
        FDB    enemy_death_4_anims      ; F469  부류 4
        FDB    enemy_death_5_anims      ; F46B  부류 5
        FDB    enemy_death_6_anims      ; F46D  부류 6
        FDB    $0000                    ; F46F  부류 7
        FDB    enemy_death_8_anims      ; F471  부류 8
        FDB    enemy_death_9_anims      ; F473  부류 9
        FDB    enemy_death_10_anims     ; F475  부류 0A
        FDB    enemy_death_11_anims     ; F477  부류 0B

* 폭발 부류 3: 부분마다 애니메이션 포인터 하나
explosion_3_list
        FDB    explosion_3_anim         ; F479
        FDB    explosion_3_anim         ; F47B

* 애니메이션: 속성, 색 바이트, 프레임 수, 코드; 프레임 수와 코드로 된 항목들; 끝 00, 플래그(b7 = 끝남), 포인터
explosion_3_anim
        FCB    $C8,$00,$06,$00          ; F47D
        FCB    $06,$04                  ; F481
        FCB    $06,$08                  ; F483
        FCB    $06,$0C                  ; F485
        FCB    $06,$10                  ; F487
        FCB    $06,$D0                  ; F489
        FCB    $06,$D4                  ; F48B
        FCB    $06,$D8                  ; F48D
        FCB    $06,$D4                  ; F48F
        FCB    $06,$D0                  ; F491
        FCB    $06,$10                  ; F493
        FCB    $06,$0C                  ; F495
        FCB    $06,$08                  ; F497
        FCB    $06,$04                  ; F499
        FCB    $06,$00                  ; F49B

* 끝 기록이 자기 자신을 가리킨다: 첫 바이트가 0이므로 애니메이션은 멈춘 채로 있다
explosion_3_end
        FCB    $00,$80                  ; F49D
        FDB    explosion_3_end          ; F49F

* 칩 1의 팔레트 블록 4개의 팔레트 RAM. 인덱스: shadow_k1_ctrl6 의 비트 4-5
enemy_color_palettes
        FDB    PALETTE                  ; F4A1
        FDB    PALETTE+$40              ; F4A3
        FDB    PALETTE+$80              ; F4A5
        FDB    PALETTE+$C0              ; F4A7

* 유형 1-6의 상태 처리기. 인덱스: 상태(-$0E)
weapon_box_states
        FDB    weapon_box_init          ; F4A9  상태 0
        FDB    weapon_box_closed        ; F4AB  상태 1
        FDB    weapon_box_opening       ; F4AD  상태 2
        FDB    weapon_box_open          ; F4AF  상태 3
        FDB    weapon_box_closing       ; F4B1  상태 4

* 유형 1-6: 접촉 판정 반폭(+$0D), 피격 판정 반폭(+$0F), 내구력(+$1A)
weapon_box_sizes
        FCB    $00,$0C,$FF              ; F4B3

* in_window_middle 의 창, 경계 포함, in_window 용
middle_window
        FDB    $0020,$00E0              ; F4B6  x(워드 -$0D), 스테이지 유형 3-5에서 읽음
        FDB    $0010,$00E0              ; F4BA  y(+3 b0, -$0A), 스테이지 유형 0-2에서 읽음

* 유형 0의 상태 처리기. 인덱스: 상태(-$0E)
flyer_states
        FDB    flyer_init               ; F4BE  상태 0
        FDB    flyer_fly                ; F4C0  상태 1

* 유형 0: 접촉 판정 반폭, 피격 판정 반폭, 내구력; 이어서 워드: 비행 방향의 속도, 흔들리는 축의 가속도, 그 속도 한계
flyer_init_data
        FCB    $00,$0C,$01              ; F4C2
        FDB    $FE80,$0026,$0300        ; F4C5

* 유형 0의 창, 경계 포함, in_window 용
flyer_window
        FDB    $0000,$00F0              ; F4CB  x(워드 -$0D), 스테이지 유형 3-5에서 읽음
        FDB    $0000,$00F0              ; F4CF  y(+3 b0, -$0A), 스테이지 유형 0-2에서 읽음

* 유형 7의 상태 처리기. 인덱스: 상태(-$0E)
item_states
        FDB    item_init                ; F4D3  상태 0
        FDB    item_fall                ; F4D5  상태 1

* 유형 7, 스테이지 유형이 1이 아닐 때: 접촉 판정 반폭, 피격 판정 반폭(0 = 탄이 통과); 워드: x 속도, y 속도(위로), y 가속도
item_init_other
        FCB    $1A,$00                  ; F4D7
        FDB    $FF00,$FD00,$0010        ; F4D9

* 유형 7, 스테이지 유형 1: 접촉 판정 반폭, 피격 판정 반폭(0 = 탄이 통과); 워드: x 속도, y 속도(위로), y 가속도
item_init_type1
        FCB    $1A,$00                  ; F4DF
        FDB    $FF80,$FD00,$0010        ; F4E1

* 아이템을 집은 플레이어의 +$22 에 넣을 값. 인덱스: 아이템 변형 0-5 (+$16)
item_pickup_codes
        FCB    $20,$02,$04,$0A,$14,$80  ; F4E7

* 유형 24의 상태 처리기. 인덱스: 상태(-$0E)
item24_states
        FDB    item24_init              ; F4ED  상태 0
        FDB    item24_fall              ; F4EF  상태 1
        FDB    item24_wait              ; F4F1  상태 2

* 유형 24: 접촉 판정 반폭, 피격 판정 반폭(0 = 탄이 통과); 워드: x 속도, y 속도(위로), y 가속도
item24_init_data
        FCB    $1A,$00                  ; F4F3
        FDB    $FFE0,$FE40,$0010        ; F4F5

* 유형 19의 상태 처리기. 인덱스: 상태(-$0E)
platform_states
        FDB    platform_init            ; F4FB  상태 0
        FDB    platform_move            ; F4FD  상태 1

* 유형 19: 길이 절반, 높이 절반, 바닥 종류(+$1A, platform_find 가 돌려줌)
platform_sizes
        FCB    $20,$04,$04              ; F4FF

* 유형 19의 이동 스크립트(motion_script_start): 프레임 수, 워드 x 속도, 워드 y 속도(8.8); 끝 00, 플래그, 이어 갈 단계의 포인터
platform_path
        FCB    $40,$00,$80,$00,$00      ; F502  64프레임, x +0.5, y +0
platform_path_loop
        FCB    $80,$FF,$80,$00,$00      ; F507  128프레임, x -0.5, y +0
        FCB    $80,$00,$80,$00,$00      ; F50C  128프레임, x +0.5, y +0
        FCB    $00,$00                  ; F511  끝, 플래그 00
        FDB    platform_path_loop       ; F513

* 유형 19의 창, 경계 포함, in_window 용
platform_window
        FDB    $0000,$0000              ; F515  x(워드 -$0D), 스테이지 유형 3-5에서 읽음
        FDB    $0000,$00F8              ; F519  y(+3 b0, -$0A), 스테이지 유형 0-2에서 읽음

* 유형 16의 상태 처리기. 인덱스: 상태(-$0E)
loop16_states
        FDB    loop16_init              ; F51D  상태 0
        FDB    loop_wait_window         ; F51F  상태 1
        FDB    loop_delay               ; F521  상태 2
        FDB    loop_run                 ; F523  상태 3

* 유형 2A의 상태 처리기. 인덱스: 상태(-$0E)
loop2a_states
        FDB    loop2a_init              ; F525  상태 0
        FDB    loop_wait_window         ; F527  상태 1
        FDB    loop_delay               ; F529  상태 2
        FDB    loop_run                 ; F52B  상태 3

* 유형 2B의 상태 처리기. 인덱스: 상태(-$0E)
loop2b_states
        FDB    loop2b_init              ; F52D  상태 0
        FDB    loop_wait_window         ; F52F  상태 1
        FDB    loop_delay               ; F531  상태 2
        FDB    loop_run                 ; F533  상태 3

* 유형 16, 2A, 2B: 접촉 판정 반폭(+$0D), 피격 판정 반폭(+$0F), 내구력(+$1A)
loop_sizes
        FCB    $00,$00,$FF              ; F535

* 유형 16, 17, 2A, 2B 의 창, 경계 포함, in_window 용
loop_window
        FDB    $0010,$00D0              ; F538  x(워드 -$0D), 스테이지 유형 3-5에서 읽음
        FDB    $0000,$00D0              ; F53C  y(+3 b0, -$0A), 스테이지 유형 0-2에서 읽음

* 유형 17의 상태 처리기. 인덱스: 상태(-$0E)
mover17_states
        FDB    mover17_init             ; F540  상태 0
        FDB    mover17_wait_window      ; F542  상태 1
        FDB    mover17_delay            ; F544  상태 2
        FDB    mover17_run              ; F546  상태 3

* 유형 17: 접촉 판정 반폭(+$0D), 피격 판정 반폭(+$0F), 내구력(+$1A)
mover17_sizes
        FCB    $10,$00,$FF              ; F548

* 유형 17의 이동 스크립트(motion_script_start): 프레임 수, 워드 x 속도, 워드 y 속도(8.8); 끝 00, 플래그, 이어 갈 단계의 포인터
mover17_path
        FCB    $40,$00,$80,$00,$00      ; F54B  64프레임, x +0.5, y +0
mover17_path_loop
        FCB    $80,$FF,$80,$00,$00      ; F550  128프레임, x -0.5, y +0
        FCB    $80,$00,$80,$00,$00      ; F555  128프레임, x +0.5, y +0
        FCB    $00,$00                  ; F55A  끝, 플래그 00
        FDB    mover17_path_loop        ; F55C

* 유형 8, 9, A의 상태 처리기. 인덱스: 상태(-$0E)
blast_states
        FDB    blast_init               ; F55E  상태 0
        FDB    blast_wait_window        ; F560  상태 1
        FDB    blast_delay              ; F562  상태 2
        FDB    blast_replace            ; F564  상태 3
        FDB    blast_step_1             ; F566  상태 4
        FDB    blast_wait_other         ; F568  상태 5, 유형 9는 여기서 시작
        FDB    blast_delay              ; F56A  상태 6
        FDB    blast_replace            ; F56C  상태 7
        FDB    blast_step_2             ; F56E  상태 8
        FDB    blast_last               ; F570  상태 9, 유형 A는 여기서 시작

* 유형 8, B: 접촉 판정 반폭, 피격 판정 반폭; 워드: 폭발마다 x 이동량(-64 픽셀), y 이동량
blast_init_data
        FCB    $0C,$00                  ; F572
        FDB    $C000,$0000              ; F574

* 유형 8의 창, 경계 포함, in_window 용
blast_window
        FDB    $0050,$00A0              ; F578  x(워드 -$0D), 스테이지 유형 3-5에서 읽음
        FDB    $0050,$00A0              ; F57C  y(+3 b0, -$0A), 스테이지 유형 0-2에서 읽음

* 유형 B의 상태 처리기. 인덱스: 상태(-$0E)
blast_b_states
        FDB    blast_init_common        ; F580  상태 0
        FDB    blast_b_wait             ; F582  상태 1
        FDB    blast_delay              ; F584  상태 2
        FDB    blast_replace            ; F586  상태 3
        FDB    blast_last               ; F588  상태 4

* 유형 18의 상태 처리기. 인덱스: 상태(-$0E)
core18_states
        FDB    core18_init              ; F58A  상태 0
        FDB    core18_wait              ; F58C  상태 1
        FDB    core18_full              ; F58E  상태 2
        FDB    core18_weak              ; F590  상태 3
        FDB    core18_explode           ; F592  상태 4
        FDB    core18_end               ; F594  상태 5

* 유형 18: 접촉 판정 반폭(+$0D), 피격 판정 반폭(+$0F), 내구력(+$1A)
core18_sizes
        FCB    $00,$0C,$16              ; F596

* 유형 18의 창, 경계 포함, in_window 용
core18_window
        FDB    $0020,$00A0              ; F599  x(워드 -$0D), 스테이지 유형 3-5에서 읽음
        FDB    $0000,$00B0              ; F59D  y(+3 b0, -$0A), 스테이지 유형 0-2에서 읽음

* 유형 18 의 폭발이 끝날 때의 생성 스크립트(spawn_script_start): 지연 프레임 수, 적 유형, 부호 있는 x, y 오프셋; 끝 00
core18_blast_script
        FCB    $00,$2C,$F0,$78          ; F5A1  0 뒤 유형 2C, 위치 -16, +120
        FCB    $00                      ; F5A5  끝

* 유형 0C의 상태 처리기. 인덱스: 상태(-$0E)
core0c_states
        FDB    core0c_init              ; F5A6  상태 0
        FDB    core0c_wait              ; F5A8  상태 1
        FDB    core0c_wait_scroll       ; F5AA  상태 2
        FDB    core0c_full              ; F5AC  상태 3
        FDB    core0c_weak              ; F5AE  상태 4
        FDB    core0c_explode           ; F5B0  상태 5
        FDB    core0c_end               ; F5B2  상태 6

* 유형 0C: 접촉 판정 반폭(+$0D), 피격 판정 반폭(+$0F), 내구력(+$1A)
core0c_sizes
        FCB    $00,$0A,$14              ; F5B4

* 유형 3 스테이지에만 있는 유형 0C 의 창, 경계 포함, in_window 용
core0c_window
        FDB    $0010,$00A0              ; F5B7  x(워드 -$0D), 스테이지 유형 3-5에서 읽음; y 쌍은 생략됨

* 유형 12의 상태 처리기. 인덱스: 상태(-$0E)
after_blast_states
        FDB    after_blast_init         ; F5BB  상태 0
        FDB    after_blast_wait         ; F5BD  상태 1
        FDB    after_blast_delay        ; F5BF  상태 2
        FDB    after_blast_run          ; F5C1  상태 3

* 유형 12: 접촉 판정 반폭(+$0D), 피격 판정 반폭(+$0F), 내구력(+$1A)
after_blast_sizes
        FCB    $00,$00,$00              ; F5C3

* 유형 0D의 상태 처리기. 인덱스: 상태(-$0E)
gun_d_states
        FDB    gun_d_init               ; F5C6  상태 0
        FDB    gun_wait_window          ; F5C8  상태 1
        FDB    gun_open                 ; F5CA  상태 2
        FDB    gun_raise                ; F5CC  상태 3
        FDB    gun_d_aim                ; F5CE  상태 4
        FDB    gun_recoil               ; F5D0  상태 5
        FDB    gun_turn_back            ; F5D2  상태 6
        FDB    gun_close                ; F5D4  상태 7
        FDB    gun_rest                 ; F5D6  상태 8

* 유형 0D: 접촉 판정 반폭(+$0D), 피격 판정 반폭(+$0F), 내구력 + 난이도, 탄 종류(eshoot_init)
gun_d_sizes
        FCB    $00,$0C,$05,$00          ; F5D8

* 유형 0D, 1C의 창, 경계 포함, in_window 용
gun_d_window
        FDB    $0010,$00D0              ; F5DC  x(워드 -$0D), 스테이지 유형 3-5에서 읽음
        FDB    $0008,$00C0              ; F5E0  y(+3 b0, -$0A), 스테이지 유형 0-2에서 읽음

* 유형 0D, 1C: 두 회전 단계 사이의 프레임 수. 인덱스: diff_level 0-15
gun_d_turn_times
        FCB    $20,$1E,$1A,$18,$16,$14,$12,$10,$0E,$0C,$0A,$09,$08,$07,$06,$04 ; F5E4

* 유형 1C의 상태 처리기. 인덱스: 상태(-$0E)
gun_1c_states
        FDB    gun_1c_init              ; F5F4  상태 0
        FDB    gun_wait_window          ; F5F6  상태 1
        FDB    gun_open                 ; F5F8  상태 2
        FDB    gun_raise                ; F5FA  상태 3
        FDB    gun_1c_aim               ; F5FC  상태 4
        FDB    gun_recoil               ; F5FE  상태 5
        FDB    gun_turn_back            ; F600  상태 6
        FDB    gun_close                ; F602  상태 7
        FDB    gun_rest                 ; F604  상태 8

* 유형 1C: 접촉 판정 반폭(+$0D), 피격 판정 반폭(+$0F), 내구력 + 난이도, 탄 종류(eshoot_init)
gun_1c_sizes
        FCB    $00,$0C,$09,$00          ; F606

* 유형 0E의 상태 처리기. 인덱스: 상태(-$0E)
gun_e_states
        FDB    gun_e_init               ; F60A  상태 0
        FDB    gun_e_wait               ; F60C  상태 1
        FDB    gun_e_open               ; F60E  상태 2
        FDB    gun_e_aim                ; F610  상태 3
        FDB    gun_recoil               ; F612  상태 4
        FDB    gun_e_turn_back          ; F614  상태 5
        FDB    gun_close                ; F616  상태 6
        FDB    gun_rest                 ; F618  상태 7

* 유형 0E: 접촉 판정 반폭(+$0D), 피격 판정 반폭(+$0F), 내구력 + 난이도, 탄 종류(eshoot_init)
gun_e_sizes
        FCB    $00,$0F,$07,$01          ; F61A

* 유형 0E의 창, 경계 포함, in_window 용
gun_e_window
        FDB    $0020,$00A0              ; F61E  x(워드 -$0D), 스테이지 유형 3-5에서 읽음
        FDB    $0040,$00C0              ; F622  y(+3 b0, -$0A), 스테이지 유형 0-2에서 읽음

* 유형 0E: 두 회전 단계 사이의 프레임 수. 인덱스: diff_level 0-15
gun_e_turn_times
        FCB    $10,$10,$0F,$0E,$0D,$0C,$0B,$0A,$08,$06,$06,$04,$04,$04,$04,$04 ; F626

* 유형 13의 상태 처리기. 인덱스: 상태(-$0E)
gun_13_states
        FDB    gun_13_init              ; F636  상태 0
        FDB    gun_fixed_wait           ; F638  상태 1
        FDB    gun_fixed_shoot          ; F63A  상태 2
        FDB    gun_fixed_recoil         ; F63C  상태 3

* 유형 13: 접촉 판정 반폭(+$0D), 피격 판정 반폭(+$0F), 내구력 + 난이도, 탄 종류(eshoot_init)
gun_13_sizes
        FCB    $00,$08,$0F,$02          ; F63E

* 유형 13, 14의 창, 경계 포함, in_window 용
gun_fixed_window
        FDB    $0009,$00D0              ; F642  x(워드 -$0D), 스테이지 유형 3-5에서 읽음
        FDB    $0000,$00D0              ; F646  y(+3 b0, -$0A), 스테이지 유형 0-2에서 읽음

* 유형 14의 상태 처리기. 인덱스: 상태(-$0E)
gun_14_states
        FDB    gun_14_init              ; F64A  상태 0
        FDB    gun_fixed_wait           ; F64C  상태 1
        FDB    gun_fixed_shoot          ; F64E  상태 2
        FDB    gun_fixed_recoil         ; F650  상태 3

* 유형 14: 접촉 판정 반폭(+$0D), 피격 판정 반폭(+$0F), 내구력 + 난이도, 탄 종류(eshoot_init)
gun_14_sizes
        FCB    $00,$06,$0F,$03          ; F652

* 유형 1E의 상태 처리기. 인덱스: 상태(-$0E)
target_1e_states
        FDB    target_1e_init           ; F656  상태 0
        FDB    target_1e_delay          ; F658  상태 1
        FDB    target_1e_hit            ; F65A  상태 2

* 유형 1E: 접촉 판정 반폭(+$0D), 피격 판정 반폭(+$0F), 내구력(+$1A)
target_1e_sizes
        FCB    $00,$0C,$FF              ; F65C

* 유형 1D의 상태 처리기. 인덱스: 상태(-$0E)
gun_1d_states
        FDB    gun_1d_init              ; F65F  상태 0
        FDB    gun_1d_appear            ; F661  상태 1
        FDB    gun_1d_shoot             ; F663  상태 2
        FDB    gun_1d_recoil            ; F665  상태 3

* 유형 1D: 접촉 판정 반폭(+$0D), 피격 판정 반폭(+$0F), 내구력, 탄 종류(eshoot_init)
gun_1d_sizes
        FCB    $00,$07,$06,$04          ; F667

* 유형 10의 상태 처리기. 인덱스: 상태(-$0E)
target_10_states
        FDB    target_10_init           ; F66B  상태 0
        FDB    target_10_appear         ; F66D  상태 1
        FDB    target_10_level1         ; F66F  상태 2
        FDB    target_10_level2         ; F671  상태 3
        FDB    target_10_level3         ; F673  상태 4

* 유형 10: 접촉 판정 반폭(+$0D), 피격 판정 반폭(+$0F), 내구력(+$1A)
target_10_sizes
        FCB    $00,$07,$FF              ; F675

* 유형 11의 상태 처리기. 인덱스: 상태(-$0E)
target_11_states
        FDB    target_11_init           ; F678  상태 0
        FDB    target_11_appear         ; F67A  상태 1
        FDB    target_11_fight          ; F67C  상태 2

* 유형 11: 접촉 판정 반폭(+$0D), 피격 판정 반폭(+$0F), 내구력(+$1A)
target_11_sizes
        FCB    $00,$08,$FF              ; F67E

* 유형 27의 상태 처리기. 인덱스: 상태(-$0E)
burst_27_states
        FDB    burst_27_init            ; F681  상태 0
        FDB    burst_27_appear          ; F683  상태 1
        FDB    burst_open               ; F685  상태 2
        FDB    burst_27_fire            ; F687  상태 3
        FDB    burst_after_fire         ; F689  상태 4
        FDB    burst_close              ; F68B  상태 5

* 유형 27: 접촉 판정 반폭(+$0D), 피격 판정 반폭(+$0F), 내구력(+$1A) + 2 * 난이도
burst_27_sizes
        FCB    $00,$0C,$06              ; F68D

* 유형 27, 28: 탄 유형, 상태 바이트, 탄의 +2 플래그
burst_shot_record
        FCB    $00,$C1,$00              ; F690

* 유형 27, 28: 연발 뒤 해치가 열려 있는 프레임 수. 인덱스: diff_level 0-15
burst_open_times
        FCB    $C0,$B8,$B0,$A8,$A0,$98,$90,$88,$80,$78,$70,$68,$50,$40,$30,$20 ; F693

* 유형 27, 28: 해치가 다시 열릴 때까지의 프레임 수, 무작위 0-127 을 더함. 인덱스: diff_level 0-15
burst_delay_table
        FCB    $70,$6E,$6C,$6A,$68,$60,$50,$40,$30,$2C,$2A,$28,$26,$24,$22,$20 ; F6A3

* 유형 27: 탄의 부호 있는 x, y 오프셋. 인덱스: 탄 번호 0-2
burst_27_offsets
        FCB    $14,$0C                  ; F6B3
        FCB    $08,$0C                  ; F6B5
        FCB    $FC,$0C                  ; F6B7

* 유형 27: 탄의 방향 0-15. 인덱스: 탄 번호
burst_27_dirs
        FCB    $09,$08,$07              ; F6B9
