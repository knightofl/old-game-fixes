* data_enemies_2 - 시작 주소 $F6BC
* 배치형 적의 데이터 2.

* 유형 28의 상태 처리기. 인덱스: 상태(-$0E)
burst_28_states
        FDB    burst_28_init            ; F6BC  상태 0
        FDB    burst_28_wait            ; F6BE  상태 1
        FDB    burst_open               ; F6C0  상태 2
        FDB    burst_28_fire            ; F6C2  상태 3
        FDB    burst_after_fire         ; F6C4  상태 4
        FDB    burst_close              ; F6C6  상태 5

* 유형 28: 접촉 판정 반폭(+$0D), 피격 판정 반폭(+$0F), 내구력(+$1A) + 2 * 난이도
burst_28_sizes
        FCB    $00,$1E,$0E              ; F6C8

* 유형 28의 창, 경계 포함, in_window 용
burst_28_window
        FDB    $0020,$00C0              ; F6CB  x(워드 -$0D), 스테이지 유형 3-5에서 읽음
        FDB    $0000,$00C0              ; F6CF  y(+3 b0, -$0A), 스테이지 유형 0-2에서 읽음

* 유형 28: 탄의 부호 있는 x, y 오프셋. 인덱스: 탄 번호 0-4
burst_28_offsets
        FCB    $04,$10                  ; F6D3
        FCB    $10,$10                  ; F6D5
        FCB    $1C,$10                  ; F6D7
        FCB    $28,$10                  ; F6D9
        FCB    $34,$10                  ; F6DB

* 유형 28: 탄의 방향 0-15. 인덱스: 탄 번호
burst_28_dirs
        FCB    $06,$07,$08,$09,$0A      ; F6DD

* 유형 25의 상태 처리기. 인덱스: 상태(-$0E)
target_25_states
        FDB    target_25_init           ; F6E2  상태 0
        FDB    target_25_appear         ; F6E4  상태 1
        FDB    target_25_fight          ; F6E6  상태 2

* 유형 25: 접촉 판정 반폭(+$0D), 피격 판정 반폭(+$0F), 내구력(+$1A) + 2 * 난이도
target_25_sizes
        FCB    $00,$0C,$06              ; F6E8

* 유형 15의 상태 처리기. 인덱스: 상태(-$0E)
boss_15_states
        FDB    boss_15_init             ; F6EB  상태 0
        FDB    boss_15_wait             ; F6ED  상태 1
        FDB    boss_15_fight            ; F6EF  상태 2

* 유형 15: 접촉 판정 반폭, 피격 판정 반폭, 내구력 + 2 * 난이도; 워드 x 속도(왼쪽으로 1픽셀)
boss_15_init_data
        FCB    $00,$0A,$20              ; F6F1
        FDB    $0100                    ; F6F4

* 유형 15: 두 번 던지는 사이의 프레임 수, 무작위 0-15을 더함. 인덱스: diff_level / 2 + boss_rate, 최대 15
boss_15_throw_times
        FCB    $C0,$B8,$B0,$A0,$90,$80,$70,$60,$50,$40,$30,$20,$18,$14,$10,$0D ; F6F6

* 유형 26의 상태 처리기. 인덱스: 상태(-$0E)
thrown_26_states
        FDB    thrown_26_init           ; F706  상태 0
        FDB    thrown_26_aim            ; F708  상태 1
        FDB    thrown_26_fly            ; F70A  상태 2

* 유형 26: 접촉 판정 반폭(+$0D), 피격 판정 반폭(+$0F), 내구력(+$1A) + 2 * 난이도
thrown_26_sizes
        FCB    $0E,$0C,$02              ; F70C

* 유형 22의 상태 처리기. 인덱스: 상태(-$0E)
lift_right_states
        FDB    lift_right_init          ; F70F  상태 0
        FDB    lift_right_wait          ; F711  상태 1
        FDB    lift_rise                ; F713  상태 2
        FDB    lift_end_stage           ; F715  상태 3

* 유형 23의 상태 처리기. 인덱스: 상태(-$0E)
lift_left_states
        FDB    lift_left_init           ; F717  상태 0
        FDB    lift_left_wait           ; F719  상태 1
        FDB    lift_rise                ; F71B  상태 2
        FDB    lift_end_stage           ; F71D  상태 3

* 유형 22, 23: 길이 절반, 높이 절반, 바닥 종류(+$1A)
lift_sizes
        FCB    $10,$04,$04              ; F71F

* 유형 1B의 상태 처리기. 인덱스: 상태(-$0E)
sway_1b_states
        FDB    sway_1b_init             ; F722  상태 0
        FDB    sway_1b_move             ; F724  상태 1

* 유형 1B: 접촉 판정 반폭(+$0D), 피격 판정 반폭(+$0F), 내구력(+$1A)
sway_1b_sizes
        FCB    $10,$10,$01              ; F726

* 유형 1B의 이동 스크립트(motion_script_start): 프레임 수, 워드 x 속도, 워드 y 속도(8.8); 끝 00, 플래그, 이어 갈 단계의 포인터
path_1b FCB    $10,$00,$40,$01,$00      ; F729  16프레임, x +0.25, y +1
        FCB    $08,$FF,$80,$01,$00      ; F72E  8프레임, x -0.5, y +1
        FCB    $04,$00,$10,$01,$00      ; F733  4프레임, x +0.062, y +1
        FCB    $04,$FF,$F0,$01,$00      ; F738  4프레임, x -0.062, y +1
        FCB    $03,$01,$00,$00,$40      ; F73D  3프레임, x +1, y +0.25
        FCB    $0C,$FF,$C0,$01,$00      ; F742  12프레임, x -0.25, y +1
        FCB    $00,$00                  ; F747  끝, 플래그 00
        FDB    path_1b                  ; F749

* 유형 1B의 창, 경계 포함, in_window 용
sway_1b_window
        FDB    $0000,$0000              ; F74B  x(워드 -$0D), 스테이지 유형 3-5에서 읽음
        FDB    $0000,$00C8              ; F74F  y(+3 b0, -$0A), 스테이지 유형 0-2에서 읽음

* 유형 1A의 상태 처리기. 인덱스: 상태(-$0E)
dropper_1a_states
        FDB    dropper_1a_init          ; F753  상태 0
        FDB    dropper_1a_run           ; F755  상태 1

* 유형 1A: 접촉 판정 반폭(+$0D), 피격 판정 반폭(+$0F), 내구력(+$1A)
dropper_1a_sizes
        FCB    $00,$00,$FF              ; F757

* 유형 1A의 창, 경계 포함, in_window 용
dropper_1a_window
        FDB    $0000,$0000              ; F75A  x(워드 -$0D), 스테이지 유형 3-5에서 읽음
        FDB    $0000,$00D0              ; F75E  y(+3 b0, -$0A), 스테이지 유형 0-2에서 읽음

* 유형 1A 의 생성 스크립트, 지연은 dropper_delay_table 값으로 바뀜(spawn_script_start): 지연 프레임 수, 적 유형, 부호 있는 x, y 오프셋; 끝 00
dropper_1a_script
        FCB    $01,$1F,$00,$00          ; F762  1 뒤 유형 1F, 위치 +0, +0
        FCB    $00                      ; F766  끝

* 유형 1A: 다음 유형 1F 까지의 프레임 수, 무작위 0-31 을 더함. 인덱스: diff_level 0-15
dropper_delay_table
        FCB    $E0,$DE,$DC,$DA,$D8,$D4,$D0,$CC,$C8,$C4,$C0,$BC,$B8,$B4,$B0,$70 ; F767

* 유형 1F의 상태 처리기. 인덱스: 상태(-$0E)
bouncer_1f_states
        FDB    bouncer_1f_init          ; F777  상태 0
        FDB    bouncer_1f_hang          ; F779  상태 1
        FDB    bouncer_1f_fall          ; F77B  상태 2
        FDB    bouncer_1f_rise          ; F77D  상태 3

* 유형 1F: 접촉 판정 반폭, 피격 판정 반폭, 내구력; 워드: x 속도, y 가속도
bouncer_1f_init_data
        FCB    $0E,$0E,$08              ; F77F
        FDB    $0020,$0010              ; F782

* 유형 20의 상태 처리기. 인덱스: 상태(-$0E)
* eshot_type_table (A15D)의 항목 6도 이 주소를 담고 있지만, 탄 처리기는 직접 호출된다. 적 탄 유형 6을 만드는 코드는 없다: 써 넣는 유형은 0-5, 7-0B, FF
car_states
        FDB    car_init                 ; F786  상태 0
        FDB    car_wait                 ; F788  상태 1
        FDB    car_drive                ; F78A  상태 2
        FDB    car_fight                ; F78C  상태 3

* 유형 20: 접촉 판정 반폭, 피격 판정 반폭, 내구력; 워드 x 속도; 탄 종류
car_init_data
        FCB    $20,$1A,$39              ; F78E
        FDB    $00C0                    ; F791
        FCB    $05                      ; F793

* 유형 20: 프레임 수, 기준 높이에서의 부호 있는 y 오프셋; 끝 00, 그 뒤 처음부터
car_bobbing
        FCB    $0C,$FE                  ; F794
        FCB    $10,$00                  ; F796
        FCB    $04,$FF                  ; F798
        FCB    $18,$00                  ; F79A
        FCB    $08,$FF                  ; F79C
        FCB    $02,$FE                  ; F79E
        FCB    $04,$FF                  ; F7A0
        FCB    $04,$00                  ; F7A2
        FCB    $00                      ; F7A4  끝

* 유형 20 의 창(스테이지 유형 3, y 쌍은 0), 경계 포함, in_window 용
car_window
        FDB    $0000,$00BF              ; F7A5  x(워드 -$0D), 스테이지 유형 3-5에서 읽음
        FDB    $0000,$0000              ; F7A9  y(+3 b0, -$0A), 스테이지 유형 0-2에서 읽음

* 유형 2D의 상태 처리기. 인덱스: 상태(-$0E)
boss_2d_states
        FDB    boss_2d_init             ; F7AD  상태 0
        FDB    boss_2d_wait             ; F7AF  상태 1
        FDB    boss_2d_fight            ; F7B1  상태 2

* 싸우는 동안 유형 2D 의 국면. 인덱스: 국면(-3)
boss_2d_phases
        FDB    boss_2d_rest_start       ; F7B3  국면 0
        FDB    boss_2d_rest             ; F7B5  국면 1
        FDB    boss_2d_split            ; F7B7  국면 2
        FDB    boss_2d_apart            ; F7B9  국면 3
        FDB    boss_2d_join             ; F7BB  국면 4

* 유형 2D: 접촉 판정 반폭, 피격 판정 반폭, 내구력 + 2 * 난이도; x 속도용 워드, 이 유형은 전혀 쓰지 않음
boss_2d_init_data
        FCB    $00,$08,$0E              ; F7BD
        FDB    $0040                    ; F7C0

* 유형 2D: 한 국면의 프레임 수. 인덱스: 그림이 하나일 때 boss_rate 0-15 (E6BE), 분신들이 떨어져 있을 때 15 - boss_rate (E6EA)
boss_2d_phase_times
        FCB    $20,$1F,$1E,$1D,$1C,$1B,$1A,$19,$18,$17,$16,$15,$14,$13,$12,$11 ; F7C2

* 유형 2D: 두 번 던지는 사이의 프레임 수, 무작위 0-15을 더함. 인덱스: diff_level / 2 + boss_rate, 최대 15
boss_2d_throw_times
        FCB    $A0,$9C,$98,$90,$88,$84,$80,$78,$70,$68,$60,$58,$50,$30,$20,$08 ; F7D2

* 유형 40의 상태 처리기. 인덱스: 상태(-$0E)
homing_40_states
        FDB    homing_40_init           ; F7E2  상태 0
        FDB    homing_40_aim            ; F7E4  상태 1
        FDB    homing_fly               ; F7E6  상태 2

* 유형 2E의 상태 처리기. 인덱스: 상태(-$0E)
homing_2e_states
        FDB    homing_2e_init           ; F7E8  상태 0
        FDB    homing_2e_aim            ; F7EA  상태 1
        FDB    homing_fly               ; F7EC  상태 2

* 비행 중인 유형 2E, 40. 인덱스: 국면(-3)
homing_phases
        FDB    homing_brake             ; F7EE  국면 0
        FDB    homing_follow            ; F7F0  국면 1

* 유형 2E, 40: 접촉 판정 반폭(+$0D), 피격 판정 반폭(+$0F), 내구력(+$1A)
homing_sizes
        FCB    $09,$06,$01              ; F7F2

* 유형 2C의 상태 처리기. 인덱스: 상태(-$0E)
boss_blast_states
        FDB    blast_4part_init         ; F7F5  상태 0
        FDB    boss_blast_run           ; F7F7  상태 1

* 유형 21의 상태 처리기. 인덱스: 상태(-$0E)
blast_21_states
        FDB    blast_4part_init         ; F7F9  상태 0
        FDB    blast_21_run             ; F7FB  상태 1

* 유형 3B, 3C 의 상태 처리기. 인덱스: 상태(-$0E)
blast_3b_states
        FDB    blast_4part_init         ; F7FD  상태 0
        FDB    blast_3b_run             ; F7FF  상태 1

* 유형 30-33 의 상태 처리기. 인덱스: 상태(-$0E)
emitter_states
        FDB    emitter_init             ; F801  상태 0
        FDB    emitter_run              ; F803  상태 1

* 유형 30, 31의 창, 경계 포함, in_window 용
emitter_30_window
        FDB    $0020,$00D8              ; F805  x(워드 -$0D), 스테이지 유형 3-5에서 읽음; y 쌍은 생략됨

* 유형 32의 창, 경계 포함, in_window 용
emitter_32_window
        FDB    $0020,$0080              ; F809  x(워드 -$0D), 스테이지 유형 3-5에서 읽음; y 쌍은 생략됨

* 유형 33의 창, 경계 포함, in_window 용
emitter_33_window
        FDB    $0080,$00D8              ; F80D  x(워드 -$0D), 스테이지 유형 3-5에서 읽음; y 쌍은 생략됨

* 유형 30-33: 다음 탄 줄까지의 프레임 수. 인덱스: 무작위 0-7
emitter_delays
        FCB    $80,$90,$A0,$B0,$C0,$D0,$E0,$F0 ; F811

* 적 탄 유형 7의 상태 처리기. 인덱스: 상태(-$0E)
eshot7_states
        FDB    eshot7_init              ; F819  상태 0
        FDB    eshot7_wait              ; F81B  상태 1
        FDB    eshot7_move              ; F81D  상태 2
        FDB    eshot7_stand             ; F81F  상태 3

* 적 탄 유형 7: 워드 x 속도, y 속도. 인덱스: 방향(-3)
eshot7_speeds
        FDB    $0000,$0400              ; F821  아래
        FDB    $0000,$FC00              ; F825  위
        FDB    $0400,$0000              ; F829  왼쪽
        FDB    $FC00,$0000              ; F82D  오른쪽

* 적 탄 유형 7. 인덱스: 조각 번호 0-5 (+6)
eshot7_time_ptrs
        FDB    eshot7_times_0           ; F831  조각 0
        FDB    eshot7_times_1           ; F833  조각 1
        FDB    eshot7_times_2           ; F835  조각 2
        FDB    eshot7_times_3           ; F837  조각 3
        FDB    eshot7_times_4           ; F839  조각 4
        FDB    eshot7_times_5           ; F83B  조각 5

* 한 조각의 상태 1(기다림), 2(나감), 3(서 있음)의 프레임 수
eshot7_times_0
        FCB    $01,$14,$19              ; F83D
eshot7_times_1
        FCB    $04,$10,$18              ; F840
eshot7_times_2
        FCB    $08,$0C,$17              ; F843
eshot7_times_3
        FCB    $0C,$08,$16              ; F846
eshot7_times_4
        FCB    $10,$04,$15              ; F849
eshot7_times_5
        FCB    $14,$01,$14              ; F84C

* 유형 3D의 상태 처리기. 인덱스: 상태(-$0E)
press_3d_states
        FDB    press_3d_init            ; F84F  상태 0
        FDB    press_move               ; F851  상태 1

* 유형 3E의 상태 처리기. 인덱스: 상태(-$0E)
press_3e_states
        FDB    press_3e_init            ; F853  상태 0
        FDB    press_move               ; F855  상태 1

* 유형 3F의 상태 처리기. 인덱스: 상태(-$0E)
press_3f_states
        FDB    press_3f_init            ; F857  상태 0
        FDB    press_move               ; F859  상태 1

* 유형 3D-3F: 접촉 판정 반폭(+$0D), 피격 판정 반폭(+$0F), 내구력(+$1A)
press_sizes
        FCB    $07,$00,$04              ; F85B

* 유형 3D-3F 의 창, 경계 포함, in_window 용
press_window
        FDB    $0000,$00E0              ; F85E  x(워드 -$0D), 스테이지 유형 3-5에서 읽음; y 쌍은 생략됨

* 유형 3D의 이동 스크립트(motion_script_start): 프레임 수, 워드 x 속도, 워드 y 속도(8.8); 끝 00, 플래그, 이어 갈 단계의 포인터
path_3d FCB    $60,$00,$00,$00,$40      ; F862  96프레임, x +0, y +0.25
        FCB    $60,$00,$00,$FF,$C0      ; F867  96 프레임, x +0, y -0.25
        FCB    $00,$01                  ; F86C  끝, 플래그 01
        FDB    path_3d                  ; F86E

* 유형 3E의 이동 스크립트(motion_script_start): 프레임 수, 워드 x 속도, 워드 y 속도(8.8); 끝 00, 플래그, 이어 갈 단계의 포인터
path_3e FCB    $18,$00,$00,$01,$00      ; F870  24프레임, x +0, y +1
        FCB    $60,$00,$00,$00,$00      ; F875  96프레임, x +0, y +0
        FCB    $18,$00,$00,$FF,$00      ; F87A  24프레임, x +0, y -1
        FCB    $60,$00,$00,$00,$00      ; F87F  96프레임, x +0, y +0
        FCB    $00,$01                  ; F884  끝, 플래그 01
        FDB    path_3e                  ; F886

* 유형 3F의 이동 스크립트(motion_script_start): 프레임 수, 워드 x 속도, 워드 y 속도(8.8); 끝 00, 플래그, 이어 갈 단계의 포인터
path_3f FCB    $0C,$00,$00,$02,$00      ; F888  12프레임, x +0, y +2
        FCB    $80,$00,$00,$00,$00      ; F88D  128프레임, x +0, y +0
        FCB    $0C,$00,$00,$FE,$00      ; F892  12프레임, x +0, y -2
        FCB    $80,$00,$00,$00,$00      ; F897  128프레임, x +0, y +0
        FCB    $00,$01                  ; F89C  끝, 플래그 01
        FDB    path_3f                  ; F89E

* 유형 3A의 상태 처리기. 인덱스: 상태(-$0E)
boss_3a_states
        FDB    boss_3a_init             ; F8A0  상태 0
        FDB    boss_3a_wait             ; F8A2  상태 1
        FDB    boss_3a_full             ; F8A4  상태 2
        FDB    boss_3a_weak             ; F8A6  상태 3
        FDB    boss_3a_explode          ; F8A8  상태 4
        FDB    boss_3a_chain            ; F8AA  상태 5
        FDB    boss_3a_pause            ; F8AC  상태 6
        FDB    boss_3a_fade             ; F8AE  상태 7

* 유형 3A: 접촉 판정 반폭(+$0D), 피격 판정 반폭(+$0F), 내구력(+$1A)
boss_3a_sizes
        FCB    $00,$18,$20              ; F8B0

* 유형 3A의 창, 경계 포함, in_window 용
boss_3a_window
        FDB    $0000,$00A0              ; F8B3  x(워드 -$0D), 스테이지 유형 3-5에서 읽음
        FDB    $0000,$00B0              ; F8B7  y(+3 b0, -$0A), 스테이지 유형 0-2에서 읽음

* 유형 3A 의 생성 스크립트: 보스 둘레의 폭발(spawn_script_start): 지연 프레임 수, 적 유형, 부호 있는 x, y 오프셋; 끝 00
boss_3a_chain_script
        FCB    $08,$21,$E0,$E0          ; F8BB  8 뒤 유형 21, 위치 -32, -32
        FCB    $10,$21,$10,$20          ; F8BF  16 뒤 유형 21, 위치 +16, +32
        FCB    $10,$21,$20,$F0          ; F8C3  16 뒤 유형 21, 위치 +32, -16
        FCB    $18,$21,$F0,$10          ; F8C7  24 뒤 유형 21, 위치 -16, +16
        FCB    $10,$21,$00,$D0          ; F8CB  16 뒤 유형 21, 위치 +0, -48
        FCB    $10,$21,$40,$C0          ; F8CF  16 뒤 유형 21, 위치 +64, -64
        FCB    $10,$21,$38,$28          ; F8D3  16 뒤 유형 21, 위치 +56, +40
        FCB    $10,$21,$10,$40          ; F8D7  16 뒤 유형 21, 위치 +16, +64
        FCB    $10,$21,$60,$00          ; F8DB  16 뒤 유형 21, 위치 +96, +0
        FCB    $10,$21,$F0,$B0          ; F8DF  16 뒤 유형 21, 위치 -16, -80
        FCB    $10,$21,$40,$60          ; F8E3  16 뒤 유형 21, 위치 +64, +96
        FCB    $10,$21,$00,$70          ; F8E7  16 뒤 유형 21, 위치 +0, +112
        FCB    $10,$21,$E0,$40          ; F8EB  16 뒤 유형 21, 위치 -32, +64
        FCB    $10,$21,$10,$40          ; F8EF  16 뒤 유형 21, 위치 +16, +64
        FCB    $00                      ; F8F3  끝

* 폭발 뒤의 유형 3A: 네 부분 모두 같은 정지 그림
boss_3a_blank_list
        FDB    boss_3a_blank_anim       ; F8F4
        FDB    boss_3a_blank_anim       ; F8F6
        FDB    boss_3a_blank_anim       ; F8F8
        FDB    boss_3a_blank_anim       ; F8FA

* 애니메이션 머리: 속성, 색 바이트, 프레임 수(0 = 정지), 코드
boss_3a_blank_anim
        FCB    $86,$01,$00,$A0          ; F8FC

* 유형 2F의 상태 처리기. 인덱스: 상태(-$0E)
hatch_2f_states
        FDB    hatch_2f_init            ; F900  상태 0
        FDB    hatch_2f_wait            ; F902  상태 1
        FDB    hatch_2f_run             ; F904  상태 2

* 유형 2F: 접촉 판정 반폭(+$0D), 피격 판정 반폭(+$0F), 내구력(+$1A)
hatch_2f_sizes
        FCB    $00,$0D,$04              ; F906

* 유형 2F의 창, 경계 포함, in_window 용
hatch_2f_window
        FDB    $0010,$00D8              ; F909  x(워드 -$0D), 스테이지 유형 3-5에서 읽음; y 쌍은 생략됨

* 유형 2F: 다음 유형 40 까지의 프레임 수. 인덱스: 무작위 0-3
hatch_2f_delays
        FCB    $60,$B2,$80,$C4          ; F90D

* 유형 2F 의 생성 스크립트, 지연은 hatch_2f_delays 값으로 바뀜(spawn_script_start): 지연 프레임 수, 적 유형, 부호 있는 x, y 오프셋; 끝 00
hatch_2f_script
        FCB    $01,$40,$08,$08          ; F911  1 뒤 유형 40, 위치 +8, +8
        FCB    $00                      ; F915  끝

* 유형 2F: 한 부분짜리 애니메이션 목록
hatch_2f_anim_list
        FDB    hatch_2f_anim            ; F916

* 애니메이션: 속성, 색 바이트, 이어서 프레임 수와 코드로 된 항목들; 끝 00, 플래그, 포인터
hatch_2f_anim
        FCB    $08,$03                  ; F918
hatch_2f_anim_loop
        FCB    $08,$40                  ; F91A
        FCB    $08,$44                  ; F91C
        FCB    $08,$48                  ; F91E
        FCB    $08,$4C                  ; F920
        FCB    $08,$48                  ; F922
        FCB    $08,$44                  ; F924
        FCB    $00,$00                  ; F926  끝
        FDB    hatch_2f_anim_loop       ; F928

* 유형 36의 상태 처리기. 인덱스: 상태(-$0E)
egg_36_states
        FDB    egg_36_init              ; F92A  상태 0
        FDB    egg_wait                 ; F92C  상태 1
        FDB    egg_delay                ; F92E  상태 2
        FDB    egg_36_open              ; F930  상태 3
        FDB    egg_36_run               ; F932  상태 4

* 유형 36, 37: 접촉 판정 반폭(+$0D), 피격 판정 반폭(+$0F), 내구력(+$1A) + 2 * 난이도
egg_sizes
        FCB    $00,$0C,$10              ; F934

* 유형 36, 37의 창, 경계 포함, in_window 용
egg_window
        FDB    $0000,$00D8              ; F937  x(워드 -$0D), 스테이지 유형 3-5에서 읽음; y 쌍은 생략됨

* 유형 36: 닫힌 그림의 프레임 수. 인덱스: 무작위 0-3, 게임 중인 플레이어가 없으면 + 4; 두 절반은 같다
egg_36_closed_times
        FCB    $22,$10,$14,$80          ; F93B
        FCB    $22,$10,$14,$80          ; F93F

* 유형 37: 닫힌 그림의 프레임 수. 인덱스: 무작위 0-3, 게임 중인 플레이어가 없으면 + 4; 두 절반은 같다
egg_37_closed_times
        FCB    $E2,$C0,$EC,$F8          ; F943
        FCB    $E2,$C0,$EC,$F8          ; F947

* 유형 36, 37: 표시점에서 다음 그림의 프레임 수. 인덱스: 무작위 0-3
egg_pulse_times
        FCB    $04,$08,$0A,$02          ; F94B

* 유형 36의 생성 스크립트(spawn_script_start): 지연 프레임 수, 적 유형, 부호 있는 x, y 오프셋; 끝 00
egg_36_script
        FCB    $01,$38,$00,$00          ; F94F  1 뒤 유형 38, 위치 +0, +0
        FCB    $00                      ; F953  끝

* 유형 37의 생성 스크립트(spawn_script_start): 지연 프레임 수, 적 유형, 부호 있는 x, y 오프셋; 끝 00
egg_37_script
        FCB    $01,$39,$00,$00          ; F954  1 뒤 유형 39, 위치 +0, +0
        FCB    $00                      ; F958  끝

* 유형 37의 상태 처리기. 인덱스: 상태(-$0E)
egg_37_states
        FDB    egg_37_init              ; F959  상태 0
        FDB    egg_wait                 ; F95B  상태 1
        FDB    egg_delay                ; F95D  상태 2
        FDB    egg_37_open              ; F95F  상태 3
        FDB    egg_37_run               ; F961  상태 4

* 유형 38의 상태 처리기. 인덱스: 상태(-$0E)
creature_38_states
        FDB    creature_38_init         ; F963  상태 0
        FDB    creature_38_fall         ; F965  상태 1
        FDB    creature_38_run          ; F967  상태 2
        FDB    creature_38_leap         ; F969  상태 3
        FDB    creature_38_run_on       ; F96B  상태 4

* 유형 38, 39: 접촉 판정 반폭, 피격 판정 반폭, 내구력; 워드: x 속도, y 속도, y 가속도(유형 39 는 y 값의 부호를 뒤집음)
creature_init_data
        FCB    $0E,$0A,$02              ; F96D
        FDB    $00C0,$FD00,$0020        ; F970

* 유형 39의 상태 처리기. 인덱스: 상태(-$0E)
creature_39_states
        FDB    creature_39_init         ; F976  상태 0
        FDB    creature_39_rise         ; F978  상태 1
        FDB    creature_39_run          ; F97A  상태 2
        FDB    creature_39_leap         ; F97C  상태 3
        FDB    creature_39_run_on       ; F97E  상태 4

* 유형 39 의 상태 처리기는 표 사이에 있는 코드다. 유형 39 (스테이지 6; 관찰: 분홍색 생물, 긴 다리와 꼬리)는 유형 38 을 위아래로 뒤집은 것: 천장의 알에서 떨어져 천장을 따라 달리다 아래로 도약한다.
* 유형 39, 상태 0: 유형 38 과 같으나 세로 속도와 가속도가 반대.
creature_39_init
        LDU    #creature_39_ceiling_anims ; F980 ce6e56  천장에 있는 그림
        JSR    creature_init_common     ; F983 bdec95  크기, 내구력 2, 속도는 유형 38 과 같음
        LDD    ,X                       ; F986 ec84  y 속도 -3이 +3으로: 아래로
        COMA                            ; F988 43
        COMB                            ; F989 53
        ADDD   #$0001                   ; F98A c30001
        STD    ,X                       ; F98D ed84
        LDD    <$12,X                   ; F98F ec8812  y 가속도가 음수로: 위로 당겨짐
        COMA                            ; F992 43
        COMB                            ; F993 53
        ADDD   #$0001                   ; F994 c30001
        STD    <$12,X                   ; F997 ed8812
        RTS                             ; F99A 39

* 유형 39, 상태 1: 알에서 떨어지고, 다시 위로 당겨지다가, 천장에 닿으면 달린다.
creature_39_rise
        LDA    ,X                       ; F99B a684  y 속도의 상위 바이트
        LBPL   creature_fly             ; F99D 102af344  아직 내려가는 중: 천장 검사 없음
        LDA    <<-$0C,X                 ; F9A1 a614  왼쪽으로 16 픽셀인 점 ...
        LDB    <<-$0A,X                 ; F9A3 e616  ... 위쪽 가장자리에서
        ADDA   #$10                     ; F9A5 8b10
        JMP    creature_land_test       ; F9A7 7eeccd  막힘: 다음 상태, 왼쪽으로 1.5픽셀

* 유형 39, 상태 2: 천장을 따라 달린다; 플레이어가 앞쪽으로 최대 +$15 = 72 픽셀, 아래에 있으면 도약.
creature_39_run
        JSR    target_nearest_player    ; F9AA bdd3ba  Y = 가장 가까운 플레이어
        LDA    <<-$0C,Y                 ; F9AD a634  플레이어 x - 자기 x
        SUBA   <<-$0C,X                 ; F9AF a014
        CMPA   <$15,X                   ; F9B1 a18815  뒤에 있는 플레이어는 빌림이 생겨 큰 수가 됨
        BHI    creature_39_run_on       ; F9B4 2216  너무 멀거나 뒤: 계속 달림
        JSR    aim_at_target            ; F9B6 bdd417  플레이어 쪽 방향을 +$18 에
        LDB    <$18,X                   ; F9B9 e68818
        CMPB   #$08                     ; F9BC c108  8 = 똑바로 아래, 또는 오른쪽 방향
        BLS    creature_39_run_on       ; F9BE 230c
        CMPB   #$0C                     ; F9C0 c10c  12 이상: 플레이어가 더 낮지 않음
        BCC    creature_39_run_on       ; F9C2 2408
        STB    <<-3,X                   ; F9C4 e71d  도약 방향 9-11: 왼쪽 아래로
        LDU    #creature_39_leap_anims  ; F9C6 ce6e70  도약하는 그림
        JMP    creature_leap            ; F9C9 7eed0e  프레임당 2.5픽셀, 다음 상태

* 유형 39, 상태 4: 바닥을 따라 계속 달린다. 도약하지 않은 상태 2의 끝이기도 하다.
creature_39_run_on
        JMP    creature_move            ; F9CC 7eed2d

* 유형 39, 상태 3: 바닥에 닿을 때까지 도약.
creature_39_leap
        LDA    <<-$0C,X                 ; F9CF a614  발 위치의 점: 왼쪽으로 16 픽셀, 아래로 32 픽셀
        ADDA   #$10                     ; F9D1 8b10
        LDB    <<-$0A,X                 ; F9D3 e616
        ADDB   #$20                     ; F9D5 cb20
        JSR    map_type_at              ; F9D7 bdc5a5
        TSTA                            ; F9DA 4d
        LBEQ   creature_leap_on         ; F9DB 1027f367  맵 코드 0 = 허공
        CMPA   #$03                     ; F9DF 8103  코드 3은 허공으로 침
        LBEQ   creature_leap_on         ; F9E1 1027f361
        LDU    #creature_39_floor_anims ; F9E5 ce6e7e  바닥에 있는 그림
        JMP    creature_land            ; F9E8 7eed52  왼쪽으로 1.5픽셀, 다음 상태

* 유형 34의 상태 처리기. 인덱스: 상태(-$0E)
boss_34_states
        FDB    boss_34_init             ; F9EB  상태 0
        FDB    boss_34_wait             ; F9ED  상태 1
        FDB    boss_34_idle             ; F9EF  상태 2
        FDB    boss_34_open             ; F9F1  상태 3
        FDB    boss_34_release          ; F9F3  상태 4
        FDB    boss_34_close            ; F9F5  상태 5

* 유형 34: 접촉 판정 반폭(+$0D), 피격 판정 반폭(+$0F), 내구력(+$1A) + 2 * 난이도
boss_34_sizes
        FCB    $20,$18,$28              ; F9F7

* 유형 34의 창, 경계 포함, in_window 용
boss_34_window
        FDB    $0000,$00D8              ; F9FA  x(워드 -$0D), 스테이지 유형 3-5에서 읽음; y 쌍은 생략됨

* 유형 34: 한 그림의 프레임 수. 인덱스: 무작위 0-3
boss_34_picture_times
        FCB    $14,$1E,$10,$24          ; F9FE

* 유형 34: 첫 무기를 가진 플레이어 한 명일 때의 멈춤 프레임 수. 인덱스: 난이도 DIP 설정 0-3
boss_34_pauses_easy
        FCB    $80,$60,$40,$10          ; FA02

* 두 명이거나 다른 무기를 가진 플레이어일 때의 같은 표
boss_34_pauses_hard
        FCB    $30,$20,$10,$08          ; FA06

* 유형 34 의 생성 스크립트, 첫 무기를 가진 플레이어 한 명: 물체 6개(spawn_script_start): 지연 프레임 수, 적 유형, 부호 있는 x, y 오프셋; 끝 00
boss_34_group_easy
        FCB    $04,$35,$18,$08          ; FA0A  4 뒤 유형 35, 위치 +24, +8
        FCB    $40,$35,$18,$08          ; FA0E  64 뒤 유형 35, 위치 +24, +8
        FCB    $3C,$35,$18,$08          ; FA12  60 뒤 유형 35, 위치 +24, +8
        FCB    $24,$35,$18,$08          ; FA16  36 뒤 유형 35, 위치 +24, +8
        FCB    $20,$35,$18,$08          ; FA1A  32 뒤 유형 35, 위치 +24, +8
        FCB    $1E,$35,$18,$08          ; FA1E  30 뒤 유형 35, 위치 +24, +8
        FCB    $00                      ; FA22  끝

* 유형 34 의 생성 스크립트, 두 명이거나 다른 무기: 물체 8개(spawn_script_start): 지연 프레임 수, 적 유형, 부호 있는 x, y 오프셋; 끝 00
boss_34_group_hard
        FCB    $04,$35,$18,$08          ; FA23  4 뒤 유형 35, 위치 +24, +8
        FCB    $30,$35,$18,$08          ; FA27  48 뒤 유형 35, 위치 +24, +8
        FCB    $0C,$35,$18,$08          ; FA2B  12 뒤 유형 35, 위치 +24, +8
        FCB    $22,$35,$18,$08          ; FA2F  34 뒤 유형 35, 위치 +24, +8
        FCB    $0E,$35,$18,$08          ; FA33  14 뒤 유형 35, 위치 +24, +8
        FCB    $1E,$35,$18,$08          ; FA37  30 뒤 유형 35, 위치 +24, +8
        FCB    $10,$35,$18,$08          ; FA3B  16 뒤 유형 35, 위치 +24, +8
        FCB    $0B,$35,$18,$08          ; FA3F  11 뒤 유형 35, 위치 +24, +8
        FCB    $00                      ; FA43  끝

* 유형 35의 상태 처리기. 인덱스: 상태(-$0E)
flyer_35_states
        FDB    flyer_35_init            ; FA44  상태 0
        FDB    flyer_35_start           ; FA46  상태 1
        FDB    flyer_35_fly             ; FA48  상태 2

* 유형 35: 접촉 판정 반폭(+$0D), 피격 판정 반폭(+$0F), 내구력(+$1A)
flyer_35_sizes
        FCB    $0D,$0C,$02              ; FA4A

* 유형 35: 한 그림의 프레임 수. 인덱스: 무작위 0-3
flyer_35_picture_times
        FCB    $03,$06,$02,$0A          ; FA4D

* 유형 35: 두 회전 사이의 프레임 수, 난이도 0-1. 인덱스: 무작위 0-3
flyer_35_turns_easy
        FCB    $10,$16,$18,$1E          ; FA51

* 난이도 2-3의 같은 표
flyer_35_turns_hard
        FCB    $0B,$10,$12,$14          ; FA55

* 플레이어를 향하지 않는 동안의 유형 35: 뱅크 B의 속도 표(2.5, 2.5, 2.25 또는 3.5픽셀, 읽는 쪽이 반으로 줄임). 인덱스: 무작위 0-3
flyer_35_speed_ptrs
        FDB    speeds_2_5px             ; FA59
        FDB    speeds_2_5px             ; FA5B
        FDB    speeds_2_25px            ; FA5D
        FDB    speeds_3_5px             ; FA5F

* 적 탄의 소리. 인덱스: 탄 종류 0-5
eshoot_sound_ptrs
        FDB    eshoot_sound_09          ; FA61  종류 0
        FDB    eshoot_sound_09          ; FA63  종류 1
        FDB    eshoot_sound_0c          ; FA65  종류 2
        FDB    eshoot_sound_0c          ; FA67  종류 3
        FDB    eshoot_sound_09          ; FA69  종류 4
        FDB    eshoot_sound_09          ; FA6B  종류 5
