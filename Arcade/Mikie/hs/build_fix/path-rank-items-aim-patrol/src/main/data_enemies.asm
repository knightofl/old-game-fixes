* data_enemies.asm - $EDAC 부터

* 난이도별 값 표 (level_param이 읽는다). 앞은 항목별 포인터, 뒤는 난이도 0-15의 값 16개씩이다.
* 방 0 (방 6도 room_level_tbl에서 이 표를 가리킨다): 항목 0 = 쫓을 때 obj1 속도, 1 = 평소 obj1 속도, 2/3 = 던지는 간격(16프레임 단위)
level_tbl_room0
        FDB    lv_room0_chase_speed     ; EDAC
        FDB    lv_room0_walk_speed      ; EDAE
        FDB    lv_room0_throw_gap       ; EDB0
        FDB    lv_room0_throw_gap       ; EDB2
lv_room0_chase_speed
        FCB    $01,$01,$02,$02,$02,$03,$03,$03,$04,$04,$04,$05,$06,$07,$08,$09 ; EDB4
lv_room0_walk_speed
        FCB    $01,$02,$02,$02,$03,$03,$03,$04,$04,$04,$05,$05,$05,$06,$07,$07 ; EDC4
lv_room0_throw_gap
        FCB    $36,$34,$32,$30,$2E,$2B,$29,$27,$23,$20,$1B,$18,$16,$14,$10,$0B ; EDD4

* 방 1과 3(복도): 항목 0 = obj1 속도, 1 = obj13 속도, 2 = 위아래로 꺾기 전에 머뭇거리는 시간, 3 = 객체 2가 다시 나타날 때까지의 시간
level_tbl_corridor
        FDB    lv_corridor_obj1_speed   ; EDE4
        FDB    lv_corridor_obj13_speed  ; EDE6
        FDB    lv_corridor_pause        ; EDE8
        FDB    lv_corridor_thrower_gap  ; EDEA
lv_corridor_obj1_speed
        FCB    $00,$00,$01,$01,$02,$02,$03,$03,$04,$04,$04,$04,$05,$05,$09,$0A ; EDEC
lv_corridor_obj13_speed
        FCB    $02,$02,$03,$03,$04,$04,$05,$05,$06,$06,$07,$07,$07,$08,$09,$0A ; EDFC
lv_corridor_pause
        FCB    $40,$3C,$38,$34,$30,$2C,$28,$24,$20,$1D,$19,$16,$13,$10,$0C,$04 ; EE0C
lv_corridor_thrower_gap
        FCB    $C0,$A0,$98,$90,$88,$80,$78,$70,$68,$60,$58,$50,$48,$38,$28,$20 ; EE1C

* 방 2: 항목 0 = obj1 속도, 1 = obj13 속도, 2/3 = obj13이 추적을 시작하는 주인공 Y 경계,
* 4 = 춤추는 객체가 방향을 바꾸는 간격, 5 = 춤추는 객체가 주인공을 알아채는 거리
level_tbl_room2
        FDB    lv_room2_obj1_speed      ; EE2C
        FDB    lv_room2_obj13_speed     ; EE2E
        FDB    lv_room2_chase_y         ; EE30
        FDB    lv_room2_chase_y         ; EE32
        FDB    lv_room2_dance_turn      ; EE34
        FDB    lv_room2_dance_range     ; EE36
lv_room2_obj1_speed
        FCB    $01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$02,$02,$02,$03 ; EE38
lv_room2_obj13_speed
        FCB    $04,$04,$04,$04,$05,$05,$05,$05,$06,$06,$06,$06,$06,$06,$07,$08 ; EE48

* ? 점점 줄어들다가 마지막 값만 $68로 다시 커진다.
lv_room2_chase_y
        FCB    $98,$94,$90,$8C,$88,$84,$80,$7C,$78,$74,$70,$6C,$68,$64,$60,$68 ; EE58
lv_room2_dance_turn
        FCB    $06,$06,$06,$07,$07,$07,$08,$08,$08,$09,$09,$0A,$0A,$0B,$0B,$0B ; EE68

* ? 순서로 보아 여덟째 값 $3C는 $2C의 잘못일 수 있다.
lv_room2_dance_range
        FCB    $20,$22,$24,$26,$28,$2A,$2B,$3C,$2D,$2E,$30,$32,$34,$36,$38,$3A ; EE78

* 방 4: 항목 0 = obj1 속도(방 5에서도 매 프레임 이 값), 1 = obj13 속도, 2 = obj9 속도, 3 = 던지는 간격(16프레임 단위)
* 방 6의 초기화도 항목 2를 obj1, 항목 1을 obj2와 obj3의 속도로 쓴다.
level_tbl_room4
        FDB    lv_room4_obj1_speed      ; EE88
        FDB    lv_room4_obj13_speed     ; EE8A
        FDB    lv_room4_obj9_speed      ; EE8C
        FDB    lv_room4_throw_gap       ; EE8E
lv_room4_obj1_speed
        FCB    $03,$03,$01,$01,$02,$03,$04,$04,$04,$04,$05,$05,$04,$05,$05,$07 ; EE90
lv_room4_obj13_speed
        FCB    $01,$01,$01,$03,$03,$04,$04,$05,$04,$05,$04,$04,$06,$06,$07,$08 ; EEA0
lv_room4_obj9_speed
        FCB    $01,$01,$01,$02,$02,$02,$03,$03,$03,$04,$04,$05,$06,$07,$08,$09 ; EEB0
lv_room4_throw_gap
        FCB    $40,$36,$34,$32,$30,$2E,$2C,$2A,$28,$26,$24,$20,$24,$20,$1C,$18 ; EEC0

* 방 5: 항목 0 = obj1 속도, 1 = obj13 속도, 2 = obj9 속도, 3 = 던지는 간격(16프레임 단위), 4 = obj10 속도, 5 = obj10이 던지는 간격(4프레임 단위)
* ? 항목 4가 $EF1C이 아니라 항목 2와 같은 $EEFC을 가리켜 $EF1C의 표는 쓰이지 않는다.
level_tbl_room5
        FDB    lv_room5_obj1_speed      ; EED0
        FDB    lv_room5_obj13_speed     ; EED2
        FDB    lv_room5_obj9_speed      ; EED4
        FDB    lv_room5_throw_gap       ; EED6
        FDB    lv_room5_obj9_speed      ; EED8
        FDB    lv_room5_cook_gap        ; EEDA
lv_room5_obj1_speed
        FCB    $00,$00,$01,$01,$02,$02,$03,$03,$03,$03,$03,$04,$04,$04,$05,$05 ; EEDC
lv_room5_obj13_speed
        FCB    $02,$02,$02,$03,$03,$03,$04,$04,$04,$05,$05,$05,$06,$07,$07,$07 ; EEEC
lv_room5_obj9_speed
        FCB    $03,$03,$03,$04,$04,$04,$05,$05,$06,$06,$07,$07,$09,$09,$08,$08 ; EEFC
lv_room5_throw_gap
        FCB    $18,$17,$16,$15,$14,$13,$12,$11,$10,$0F,$0E,$0D,$0C,$0B,$0A,$09 ; EF0C

* 가리키는 포인터가 없는 16바이트 (항목 4의 표로 보인다)
lv_room5_unused
        FCB    $04,$04,$05,$05,$05,$06,$06,$06,$07,$07,$07,$08,$07,$09,$08,$09 ; EF1C
lv_room5_cook_gap
        FCB    $80,$78,$70,$68,$60,$5C,$58,$54,$50,$4C,$48,$44,$40,$38,$30,$20 ; EF2C

* 방 번호(0-6)별 적 처리 루틴. $A721가 매 프레임 읽는다
room_enemies_tbl
        FDB    room0_enemies            ; EF3C
        FDB    room1_enemies            ; EF3E
        FDB    room2_enemies            ; EF40
        FDB    room3_enemies            ; EF42
        FDB    room4_enemies            ; EF44
        FDB    room5_enemies            ; EF46
        FDB    room6_enemies            ; EF48

* 방 0의 obj1: enter_step별 루틴 (0 = 평상시, 1-4 = 문에서 등장)
room0_enter_tbl
        FDB    room0_teacher            ; EF4A
        FDB    enter_open_door          ; EF4C
        FDB    enter_spawn              ; EF4E
        FDB    enter_wait               ; EF50
        FDB    enter_walk               ; EF52

* 방 0의 obj1이 하는 일 ($31D0): 0 평소 행동, 1 주인공 추적, 2 제자리로 돌아가기
room0_mode_tbl
        FDB    teacher_at_board         ; EF54
        FDB    teacher_chase            ; EF56
        FDB    teacher_return           ; EF58

* 방 0의 obj1이 평소에 하는 일의 단계 ($31D1, $A77C가 읽는다)
room0_idle_tbl
        FDB    teacher_write            ; EF5A
        FDB    teacher_approach         ; EF5C
        FDB    teacher_scold            ; EF5E
        FDB    teacher_go_back          ; EF60

* 방 0의 obj1이 걸어가며 칠판에 쓰는 글자 두 벌 ($31D4 = 번호)
board_text_tbl
        FDB    board_text_0             ; EF62
        FDB    board_text_1             ; EF64

* 칠판에 한 칸씩 쓰는 타일 번호. 두 줄 x 7바이트이고 끝 표시는 $FD 다음 줄, $FE 둘째 벌로, $FF 처음으로
board_text_0
        FCB    $A8,$A9,$E7,$E8,$F7,$60,$FD ; EF66
        FCB    $F9,$BA,$BC,$BE,$CA,$DA,$FE ; EF6D

* 둘째 벌은 모두 빈 칠판 타일 $1E로, 앞에 쓴 것을 지운다
board_text_1
        FCB    $1E,$1E,$1E,$1E,$1E,$1E,$FD ; EF74
        FCB    $1E,$1E,$1E,$1E,$1E,$1E,$FF ; EF7B

* 방 번호별 난이도 값 표. 문에서 나오는 추적자의 속도(항목 0)와 던지는 간격(항목 3)을 정할 때 쓴다
room_level_tbl
        FDB    level_tbl_room0          ; EF82
        FDB    level_tbl_corridor       ; EF84
        FDB    level_tbl_room2          ; EF86
        FDB    level_tbl_corridor       ; EF88
        FDB    level_tbl_room4          ; EF8A
        FDB    level_tbl_room5          ; EF8C
        FDB    level_tbl_room0          ; EF8E

* obj1이 던지는 단계 ($311D): 0 자세 잡기, 1 던지기
obj1_throw_tbl
        FDB    throw_pose               ; EF90
        FDB    throw_release            ; EF92

* 던지는 자세의 타일 (아래 스프라이트, 위 스프라이트), 방향 0-3 순서
obj1_throw_tiles
        FCB    $0E,$04                  ; EF94
        FCB    $08,$00                  ; EF96
        FCB    $0E,$04                  ; EF98
        FCB    $1C,$14                  ; EF9A

* 방 번호(0-6)별 장애물 목록. 방 초기화($67F0)에서 zone_ptr에 넣는다
zone_list_tbl
        FDB    zones_room0              ; EF9C
        FDB    zones_none               ; EF9E
        FDB    zones_none               ; EFA0
        FDB    zones_none               ; EFA2
        FDB    zones_room4              ; EFA4
        FDB    zones_room5              ; EFA6
        FDB    zones_room6              ; EFA8

* 방 0의 장애물 {위 Y, 아래 Y, 왼쪽 X, 오른쪽 X}. 세 줄로 나뉘고 0은 목록 끝
zones_room0
        FCB    $87,$6A,$3E,$57          ; EFAA
        FCB    $87,$6A,$71,$8C          ; EFAE
        FCB    $87,$6A,$A5,$C0          ; EFB2
        FCB    $A7,$99,$6D,$99          ; EFB6
zones_room0_mid
        FCB    $5F,$42,$3A,$53          ; EFBA
        FCB    $5F,$42,$73,$8C          ; EFBE
        FCB    $5F,$42,$AC,$C3          ; EFC2
zones_room0_low
        FCB    $37,$1A,$36,$4F          ; EFC6
        FCB    $37,$1A,$73,$8C          ; EFCA
        FCB    $37,$1A,$B0,$C8          ; EFCE
        FCB    $00                      ; EFD2          목록 끝

* 방 1, 2, 3: 화면 맨 위의 의미 없는 항목 하나뿐
zones_none
        FCB    $FC,$F8,$70,$90          ; EFD3
        FCB    $00                      ; EFD7          목록 끝

* 방 4의 장애물. loops_done가 0이 아니면 첫 항목을 건너뛴다($6802)
zones_room4
        FCB    $44,$36,$73,$8D          ; EFD8          첫 바퀴에만 있는 장애물
        FCB    $C0,$A7,$4B,$B5          ; EFDC
        FCB    $96,$88,$3C,$6C          ; EFE0
        FCB    $96,$88,$94,$C4          ; EFE4
        FCB    $70,$5B,$33,$6D          ; EFE8
        FCB    $8E,$4E,$73,$8D          ; EFEC
        FCB    $70,$5B,$93,$CD          ; EFF0
        FCB    $40,$2B,$2B,$65          ; EFF4
        FCB    $40,$2B,$9B,$D5          ; EFF8
        FCB    $1E,$10,$64,$9C          ; EFFC
        FCB    $00                      ; F000          목록 끝

* 방 5의 장애물
zones_room5
        FCB    $20,$0C,$52,$AE          ; F001
        FCB    $58,$35,$2A,$57          ; F005
        FCB    $60,$3D,$6A,$97          ; F009
        FCB    $58,$35,$A9,$D6          ; F00D
        FCB    $90,$6D,$3A,$65          ; F011
        FCB    $90,$6D,$9B,$C6          ; F015
        FCB    $C1,$9D,$5A,$A6          ; F019
        FCB    $00                      ; F01D          목록 끝

* 방 6의 장애물 (좌우 대칭 여섯 개)
zones_room6
        FCB    $76,$66,$46,$69          ; F01E
        FCB    $76,$66,$7E,$B1          ; F022
        FCB    $4E,$3E,$3E,$81          ; F026
        FCB    $4E,$3E,$96,$B9          ; F02A
        FCB    $26,$17,$46,$71          ; F02E
        FCB    $26,$17,$8E,$B9          ; F032
        FCB    $00                      ; F036          목록 끝

* 방 번호(0-6)별 장애물 검사 루틴. 방 초기화($6806)에서 zone_func에 넣는다
zone_func_tbl
        FDB    zone_check_room0         ; F037
        FDB    zone_check_room1         ; F039
        FDB    zone_check_room2         ; F03B
        FDB    zone_check_room3         ; F03D
        FDB    zone_check_list          ; F03F
        FDB    zone_check_room56        ; F041
        FDB    zone_check_room56        ; F043

* 방 1의 obj1: enter_step별 루틴
room1_enter_tbl
        FDB    room1_obj1               ; F045
        FDB    enter_open_door          ; F047
        FDB    enter_spawn              ; F049
        FDB    enter_wait               ; F04B
        FDB    enter_walk               ; F04D

* 방 2의 obj1: enter_step별 루틴
room2_enter_tbl
        FDB    room2_obj1               ; F04F
        FDB    enter_open_door          ; F051
        FDB    enter_spawn              ; F053
        FDB    enter_wait               ; F055
        FDB    enter_walk               ; F057

* 방 3의 obj1: enter_step별 루틴
room3_enter_tbl
        FDB    room3_obj1               ; F059
        FDB    enter_open_door          ; F05B
        FDB    enter_spawn              ; F05D
        FDB    enter_wait               ; F05F
        FDB    enter_walk               ; F061

* 방 4와 5의 obj1: enter_step별 루틴
room4_enter_tbl
        FDB    room4_obj1               ; F063
        FDB    enter_open_door          ; F065
        FDB    enter_spawn              ; F067
        FDB    enter_wait               ; F069
        FDB    enter_walk               ; F06B

* 방향 번호 0-3을 조이스틱 비트로 (2 오른쪽, 8 아래, 1 왼쪽, 4 위)
dir_to_pad
        FCB    $02,$08,$01,$04          ; F06D

* 방 5의 obj10이 던지는 단계
cook_throw_tbl
        FDB    cook_wait                ; F071
        FDB    cook_windup              ; F073
        FDB    cook_release             ; F075

* 방 5의 obj10의 좌우 속도 (loops_done 0-3, 1/256픽셀 단위). 첫 바퀴에는 움직이지 않는다
cook_speed_tbl
        FDB    $0000,$0060,$0080,$00B0  ; F077

* 방향별로 6픽셀 앞의 (dx, dy)
ahead_offset
        FCB    $06,$00                  ; F07F
        FCB    $00,$FA                  ; F081
        FCB    $FA,$00                  ; F083
        FCB    $00,$06                  ; F085

* 던진 물건의 단계: 조준, 발사, 비행, 멈춤, 소멸
shot_tbl
        FDB    shot_aim                 ; F087
        FDB    shot_launch              ; F089
        FDB    shot_fly                 ; F08B
        FDB    shot_linger              ; F08D
        FDB    shot_remove              ; F08F

* 물건 종류(0, 2, 4)별 부딪히는 소리: $29, $0C, $10
shot_sound_tbl
        FDB    snd_thrown_hit0          ; F091
        FDB    snd_thrown_hit2          ; F093
        FDB    snd_thrown_hit4          ; F095

* 방 0 일제 투척의 단계
volley_tbl
        FDB    volley_wait              ; F097
        FDB    volley_aim               ; F099
        FDB    volley_next              ; F09B
        FDB    volley_fly               ; F09D

* 일제 투척 물건 하나의 단계: 비행, 멈춤, 소멸
volley_shot_tbl
        FDB    volley_shot_fly          ; F09F
        FDB    volley_shot_linger       ; F0A1
        FDB    volley_shot_remove       ; F0A3

* 방 1의 obj1: 구간 0-6별 방향 결정 루틴
corridor1_obj1_tbl
        FDB    corridor1_sec0           ; F0A5
        FDB    corridor1_sec1           ; F0A7
        FDB    corridor1_sec2           ; F0A9
        FDB    corridor1_sec3           ; F0AB
        FDB    corridor1_sec4           ; F0AD
        FDB    corridor1_sec5           ; F0AF
        FDB    corridor1_sec6           ; F0B1

* 방 3의 obj1: 구간 0-6별 방향 결정 루틴
corridor3_obj1_tbl
        FDB    corridor3_sec0           ; F0B3
        FDB    corridor3_sec1           ; F0B5
        FDB    corridor3_sec2           ; F0B7
        FDB    corridor3_sec3           ; F0B9
        FDB    corridor3_sec4           ; F0BB
        FDB    corridor3_sec5           ; F0BD
        FDB    corridor3_sec6           ; F0BF

* 방 1의 obj13: 구간 0-6별 방향 결정 루틴. 0, 5, 6만 obj1과 다르다
corridor1_obj13_tbl
        FDB    chaser2_r1_seg0          ; F0C1
        FDB    corridor1_sec1           ; F0C3
        FDB    corridor1_sec2           ; F0C5
        FDB    corridor1_sec3           ; F0C7
        FDB    corridor1_sec4           ; F0C9
        FDB    chaser2_r1_seg5          ; F0CB
        FDB    chaser2_r1_seg6          ; F0CD

* 방 1의 obj13이 쓰는 구간 0의 표 {윗줄 Y, 아랫줄 Y, 막힌 곳 왼쪽 X, 오른쪽 X, 지날 수 있는 줄}
corridor1_obj13_lanes
        FCB    $5C,$52,$18,$67,$5C      ; F0CF

* 방 3의 obj13이 쓰는 구간 0의 표 (같은 형식)
corridor3_obj13_lanes
        FCB    $A4,$9A,$98,$EA,$A4      ; F0D4

* obj13이 주인공과 같은 구간에 있을 때 지금 방향별 루틴. 방향 비트 1, 2, 4, 8에서 비트 0을 지운 값(0, 2, 4, 8)이 바이트 위치다
obj13_roam_tbl
        FDB    patrol_left              ; F0D9
        FDB    patrol_right             ; F0DB
        FDB    patrol_up                ; F0DD
        FDB    $0000                    ; F0DF          위치 6은 쓰이지 않는다
        FDB    patrol_vertical          ; F0E1          위치 8: 아래로 가는 중

* obj13이 줄을 바꿔 볼 때까지 걷는 거리 (loops_done 0-3)
obj13_turn_dist
        FCB    $56,$48,$40,$32          ; F0E3

* obj13의 2픽셀 앞 (dx, dy). 위치 0 왼쪽, 2 오른쪽, 4 위, 6 없음, 8 아래
obj13_probe_offset
        FCB    $FE,$00                  ; F0E7
        FCB    $02,$00                  ; F0E9
        FCB    $00,$02                  ; F0EB
        FCB    $00,$00                  ; F0ED
        FCB    $00,$FE                  ; F0EF

* 방 3의 obj13: 구간 0-6별 방향 결정 루틴. 0, 5, 6만 obj1과 다르다
corridor3_obj13_tbl
        FDB    chaser2_r3_seg0          ; F0F1
        FDB    corridor3_sec1           ; F0F3
        FDB    corridor3_sec2           ; F0F5
        FDB    corridor3_sec3           ; F0F7
        FDB    corridor3_sec4           ; F0F9
        FDB    chaser2_r3_seg5          ; F0FB
        FDB    chaser2_r3_seg6          ; F0FD

* 복도에서 나타나는 객체 2의 단계: 기다림, 나오기, 멈춤 뒤 던지기, 사라지기
corridor_thrower_tbl
        FDB    thrower_wait             ; F0FF
        FDB    thrower_enter            ; F101
        FDB    thrower_aim              ; F103
        FDB    thrower_leave            ; F105

* 객체 2가 던진 객체 3의 단계: 날아가기, 부딪힌 뒤 사라지기
corridor_missile_tbl
        FDB    thrown_fly               ; F107
        FDB    thrown_end               ; F109
