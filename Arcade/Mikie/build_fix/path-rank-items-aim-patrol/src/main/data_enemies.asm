* data_enemies.asm - $EF68 부터

* 난이도별 값 표 (level_param이 읽는다). 앞은 항목별 포인터, 뒤는 난이도 0-15의 값 16개씩이다.
* 방 0 (방 6도 room_level_tbl에서 이 표를 가리킨다): 항목 0 = 쫓을 때 obj1 속도, 1 = 평소 obj1 속도, 2/3 = 던지는 간격(16프레임 단위)
level_tbl_room0
        FDB    lv_room0_chase_speed     ; EF68
        FDB    lv_room0_walk_speed      ; EF6A
        FDB    lv_room0_throw_gap       ; EF6C
        FDB    lv_room0_throw_gap       ; EF6E
lv_room0_chase_speed
        FCB    $03,$03,$03,$04,$04,$04,$05,$05,$05,$05,$06,$06,$06,$07,$08,$09 ; EF70
lv_room0_walk_speed
        FCB    $01,$02,$02,$02,$03,$03,$03,$04,$04,$04,$05,$05,$05,$06,$07,$07 ; EF80
lv_room0_throw_gap
        FCB    $36,$34,$32,$30,$2E,$2B,$29,$27,$23,$20,$1B,$18,$16,$14,$10,$0B ; EF90

* 방 1과 3(복도): 항목 0 = obj1 속도, 1 = obj13 속도, 2 = 위아래로 꺾기 전에 머뭇거리는 시간, 3 = 객체 2가 다시 나타날 때까지의 시간
level_tbl_corridor
        FDB    lv_corridor_obj1_speed   ; EFA0
        FDB    lv_corridor_obj13_speed  ; EFA2
        FDB    lv_corridor_pause        ; EFA4
        FDB    lv_corridor_thrower_gap  ; EFA6
lv_corridor_obj1_speed
        FCB    $00,$00,$02,$02,$03,$03,$04,$04,$05,$05,$06,$06,$07,$07,$09,$0A ; EFA8
lv_corridor_obj13_speed
        FCB    $02,$02,$03,$03,$04,$04,$05,$05,$06,$06,$07,$07,$07,$08,$09,$0A ; EFB8
lv_corridor_pause
        FCB    $40,$3C,$38,$34,$30,$2C,$28,$24,$20,$1D,$19,$16,$13,$10,$0C,$04 ; EFC8
lv_corridor_thrower_gap
        FCB    $C0,$A0,$98,$90,$88,$80,$78,$70,$68,$60,$58,$50,$48,$38,$28,$20 ; EFD8

* 방 2: 항목 0 = obj1 속도, 1 = obj13 속도, 2/3 = obj13이 추적을 시작하는 주인공 Y 경계,
* 4 = 춤추는 객체가 방향을 바꾸는 간격, 5 = 춤추는 객체가 주인공을 알아채는 거리
level_tbl_room2
        FDB    lv_room2_obj1_speed      ; EFE8
        FDB    lv_room2_obj13_speed     ; EFEA
        FDB    lv_room2_chase_y         ; EFEC
        FDB    lv_room2_chase_y         ; EFEE
        FDB    lv_room2_dance_turn      ; EFF0
        FDB    lv_room2_dance_range     ; EFF2
lv_room2_obj1_speed
        FCB    $01,$01,$02,$02,$03,$03,$03,$03,$04,$04,$04,$04,$04,$05,$05,$06 ; EFF4
lv_room2_obj13_speed
        FCB    $04,$04,$04,$04,$05,$05,$05,$05,$06,$06,$06,$06,$07,$07,$08,$09 ; F004

* ? 점점 줄어들다가 마지막 값만 $68로 다시 커진다.
lv_room2_chase_y
        FCB    $98,$94,$90,$8C,$88,$84,$80,$7C,$78,$74,$70,$6C,$68,$64,$60,$68 ; F014
lv_room2_dance_turn
        FCB    $06,$06,$06,$07,$07,$07,$08,$08,$08,$09,$09,$0A,$0A,$0B,$0B,$0B ; F024

* ? 순서로 보아 여덟째 값 $3C는 $2C의 잘못일 수 있다.
lv_room2_dance_range
        FCB    $20,$22,$24,$26,$28,$2A,$2B,$3C,$2D,$2E,$30,$32,$34,$36,$38,$3A ; F034

* 방 4: 항목 0 = obj1 속도(방 5에서도 매 프레임 이 값), 1 = obj13 속도, 2 = obj9 속도, 3 = 던지는 간격(16프레임 단위)
* 방 6의 초기화도 항목 2를 obj1, 항목 1을 obj2와 obj3의 속도로 쓴다.
level_tbl_room4
        FDB    lv_room4_obj1_speed      ; F044
        FDB    lv_room4_obj13_speed     ; F046
        FDB    lv_room4_obj9_speed      ; F048
        FDB    lv_room4_throw_gap       ; F04A
lv_room4_obj1_speed
        FCB    $03,$03,$03,$03,$04,$04,$05,$05,$06,$06,$07,$07,$08,$08,$09,$09 ; F04C
lv_room4_obj13_speed
        FCB    $02,$02,$02,$03,$03,$04,$04,$04,$03,$04,$04,$04,$05,$05,$05,$08 ; F05C
lv_room4_obj9_speed
        FCB    $01,$02,$04,$04,$04,$05,$05,$05,$05,$05,$05,$06,$06,$07,$08,$09 ; F06C
lv_room4_throw_gap
        FCB    $40,$36,$34,$32,$30,$2E,$2C,$2A,$28,$26,$24,$20,$24,$20,$1C,$18 ; F07C

* 방 5: 항목 0 = obj1 속도, 1 = obj13 속도, 2 = obj9 속도, 3 = 던지는 간격(16프레임 단위), 4 = obj10 속도, 5 = obj10이 던지는 간격(4프레임 단위)
* ? 항목 4가 $F0D8이 아니라 항목 2와 같은 $F0B8을 가리켜 $F0D8의 표는 쓰이지 않는다.
level_tbl_room5
        FDB    lv_room5_obj1_speed      ; F08C
        FDB    lv_room5_obj13_speed     ; F08E
        FDB    lv_room5_obj9_speed      ; F090
        FDB    lv_room5_throw_gap       ; F092
        FDB    lv_room5_obj9_speed      ; F094
        FDB    lv_room5_cook_gap        ; F096
lv_room5_obj1_speed
        FCB    $02,$02,$02,$03,$03,$04,$04,$04,$05,$05,$06,$06,$07,$07,$07,$09 ; F098
lv_room5_obj13_speed
        FCB    $02,$02,$02,$03,$03,$03,$04,$04,$04,$05,$05,$05,$06,$07,$07,$07 ; F0A8
lv_room5_obj9_speed
        FCB    $03,$03,$03,$04,$04,$04,$05,$05,$06,$06,$07,$07,$09,$09,$08,$08 ; F0B8
lv_room5_throw_gap
        FCB    $18,$17,$16,$15,$14,$13,$12,$11,$10,$0F,$0E,$0D,$0C,$0B,$0A,$09 ; F0C8

* 가리키는 포인터가 없는 16바이트 (항목 4의 표로 보인다)
lv_room5_unused
        FCB    $04,$04,$05,$05,$05,$06,$06,$06,$07,$07,$07,$08,$07,$09,$08,$09 ; F0D8
lv_room5_cook_gap
        FCB    $80,$78,$70,$68,$60,$5C,$58,$54,$50,$4C,$48,$44,$40,$38,$30,$20 ; F0E8

* 방 번호(0-6)별 적 처리 루틴. $A71C가 매 프레임 읽는다
room_enemies_tbl
        FDB    room0_enemies            ; F0F8
        FDB    room1_enemies            ; F0FA
        FDB    room2_enemies            ; F0FC
        FDB    room3_enemies            ; F0FE
        FDB    room4_enemies            ; F100
        FDB    room5_enemies            ; F102
        FDB    room6_enemies            ; F104

* 방 0의 obj1: enter_step별 루틴 (0 = 평상시, 1-4 = 문에서 등장)
room0_enter_tbl
        FDB    room0_teacher            ; F106
        FDB    enter_open_door          ; F108
        FDB    enter_spawn              ; F10A
        FDB    enter_wait               ; F10C
        FDB    enter_walk               ; F10E

* 방 0의 obj1이 하는 일 ($31D0): 0 평소 행동, 1 주인공 추적, 2 제자리로 돌아가기
room0_mode_tbl
        FDB    teacher_at_board         ; F110
        FDB    teacher_chase            ; F112
        FDB    teacher_return           ; F114

* 방 0의 obj1이 평소에 하는 일의 단계 ($31D1, $A779가 읽는다)
room0_idle_tbl
        FDB    teacher_write            ; F116
        FDB    teacher_approach         ; F118
        FDB    teacher_scold            ; F11A
        FDB    teacher_go_back          ; F11C

* 방 0의 obj1이 걸어가며 칠판에 쓰는 글자 두 벌 ($31D4 = 번호)
board_text_tbl
        FDB    board_text_0             ; F11E
        FDB    board_text_1             ; F120

* 칠판에 한 칸씩 쓰는 타일 번호. 두 줄 x 7바이트이고 끝 표시는 $FD 다음 줄, $FE 둘째 벌로, $FF 처음으로
board_text_0
        FCB    $85,$94,$95,$96,$97,$99,$FD ; F122
        FCB    $A6,$A7,$A8,$AA,$B6,$B7,$FE ; F129
board_text_1
        FCB    $A8,$A9,$E7,$E8,$F7,$60,$FD ; F130
        FCB    $F9,$BA,$BC,$BE,$CA,$DA,$FF ; F137

* 방 번호별 난이도 값 표. 문에서 나오는 추적자의 속도(항목 0)와 던지는 간격(항목 3)을 정할 때 쓴다
room_level_tbl
        FDB    level_tbl_room0          ; F13E
        FDB    level_tbl_corridor       ; F140
        FDB    level_tbl_room2          ; F142
        FDB    level_tbl_corridor       ; F144
        FDB    level_tbl_room4          ; F146
        FDB    level_tbl_room5          ; F148
        FDB    level_tbl_room0          ; F14A

* obj1이 던지는 단계 ($311D): 0 자세 잡기, 1 던지기
obj1_throw_tbl
        FDB    throw_pose               ; F14C
        FDB    throw_release            ; F14E

* 던지는 자세의 타일 (아래 스프라이트, 위 스프라이트), 방향 0-3 순서
obj1_throw_tiles
        FCB    $0E,$04                  ; F150
        FCB    $08,$00                  ; F152
        FCB    $0E,$04                  ; F154
        FCB    $1C,$14                  ; F156

* 방 번호(0-6)별 장애물 목록. 방 초기화($6807)에서 zone_ptr에 넣는다
zone_list_tbl
        FDB    zones_room0              ; F158
        FDB    zones_none               ; F15A
        FDB    zones_none               ; F15C
        FDB    zones_none               ; F15E
        FDB    zones_room4              ; F160
        FDB    zones_room5              ; F162
        FDB    zones_room6              ; F164

* 방 0의 장애물 {위 Y, 아래 Y, 왼쪽 X, 오른쪽 X}. 세 줄로 나뉘고 0은 목록 끝
zones_room0
        FCB    $87,$6A,$3E,$57          ; F166
        FCB    $87,$6A,$71,$8C          ; F16A
        FCB    $87,$6A,$A5,$C0          ; F16E
        FCB    $A7,$99,$6D,$99          ; F172
zones_room0_mid
        FCB    $5F,$42,$3A,$53          ; F176
        FCB    $5F,$42,$73,$8C          ; F17A
        FCB    $5F,$42,$AC,$C3          ; F17E
zones_room0_low
        FCB    $37,$1A,$36,$4F          ; F182
        FCB    $37,$1A,$73,$8C          ; F186
        FCB    $37,$1A,$B0,$C8          ; F18A
        FCB    $00                      ; F18E          목록 끝

* 방 1, 2, 3: 화면 맨 위의 의미 없는 항목 하나뿐
zones_none
        FCB    $FC,$F8,$70,$90          ; F18F
        FCB    $00                      ; F193          목록 끝

* 방 4의 장애물. loops_done가 0이 아니면 첫 항목을 건너뛴다($6819)
zones_room4
        FCB    $44,$36,$73,$8D          ; F194          첫 바퀴에만 있는 장애물
        FCB    $C0,$A7,$4B,$B5          ; F198
        FCB    $96,$88,$3C,$6C          ; F19C
        FCB    $96,$88,$94,$C4          ; F1A0
        FCB    $70,$5B,$33,$6D          ; F1A4
        FCB    $8E,$4E,$73,$8D          ; F1A8
        FCB    $70,$5B,$93,$CD          ; F1AC
        FCB    $40,$2B,$2B,$65          ; F1B0
        FCB    $40,$2B,$9B,$D5          ; F1B4
        FCB    $1E,$10,$64,$9C          ; F1B8
        FCB    $00                      ; F1BC          목록 끝

* 방 5의 장애물
zones_room5
        FCB    $20,$0C,$52,$AE          ; F1BD
        FCB    $58,$35,$2A,$57          ; F1C1
        FCB    $60,$3D,$6A,$97          ; F1C5
        FCB    $58,$35,$A9,$D6          ; F1C9
        FCB    $90,$6D,$3A,$65          ; F1CD
        FCB    $90,$6D,$9B,$C6          ; F1D1
        FCB    $C1,$9D,$5A,$A6          ; F1D5
        FCB    $00                      ; F1D9          목록 끝

* 방 6의 장애물 (좌우 대칭 여섯 개)
zones_room6
        FCB    $76,$66,$46,$69          ; F1DA
        FCB    $76,$66,$7E,$B1          ; F1DE
        FCB    $4E,$3E,$3E,$81          ; F1E2
        FCB    $4E,$3E,$96,$B9          ; F1E6
        FCB    $26,$17,$46,$71          ; F1EA
        FCB    $26,$17,$8E,$B9          ; F1EE
        FCB    $00                      ; F1F2          목록 끝

* 방 번호(0-6)별 장애물 검사 루틴. 방 초기화($681D)에서 zone_func에 넣는다
zone_func_tbl
        FDB    zone_check_room0         ; F1F3
        FDB    zone_check_room1         ; F1F5
        FDB    zone_check_room2         ; F1F7
        FDB    zone_check_room3         ; F1F9
        FDB    zone_check_list          ; F1FB
        FDB    zone_check_room56        ; F1FD
        FDB    zone_check_room56        ; F1FF

* 방 1의 obj1: enter_step별 루틴
room1_enter_tbl
        FDB    room1_obj1               ; F201
        FDB    enter_open_door          ; F203
        FDB    enter_spawn              ; F205
        FDB    enter_wait               ; F207
        FDB    enter_walk               ; F209

* 방 2의 obj1: enter_step별 루틴
room2_enter_tbl
        FDB    room2_obj1               ; F20B
        FDB    enter_open_door          ; F20D
        FDB    enter_spawn              ; F20F
        FDB    enter_wait               ; F211
        FDB    enter_walk               ; F213

* 방 3의 obj1: enter_step별 루틴
room3_enter_tbl
        FDB    room3_obj1               ; F215
        FDB    enter_open_door          ; F217
        FDB    enter_spawn              ; F219
        FDB    enter_wait               ; F21B
        FDB    enter_walk               ; F21D

* 방 4와 5의 obj1: enter_step별 루틴
room4_enter_tbl
        FDB    room4_obj1               ; F21F
        FDB    enter_open_door          ; F221
        FDB    enter_spawn              ; F223
        FDB    enter_wait               ; F225
        FDB    enter_walk               ; F227

* 방향 번호 0-3을 조이스틱 비트로 (2 오른쪽, 8 아래, 1 왼쪽, 4 위)
dir_to_pad
        FCB    $02,$08,$01,$04          ; F229

* 방 5의 obj10이 던지는 단계
cook_throw_tbl
        FDB    cook_wait                ; F22D
        FDB    cook_windup              ; F22F
        FDB    cook_release             ; F231

* 방 5의 obj10의 좌우 속도 (loops_done 0-3, 1/256픽셀 단위). 첫 바퀴에는 움직이지 않는다
cook_speed_tbl
        FDB    $0000,$0060,$0080,$00B0  ; F233

* 방향별로 6픽셀 앞의 (dx, dy)
ahead_offset
        FCB    $06,$00                  ; F23B
        FCB    $00,$FA                  ; F23D
        FCB    $FA,$00                  ; F23F
        FCB    $00,$06                  ; F241

* 던진 물건의 단계: 조준, 발사, 비행, 멈춤, 소멸
shot_tbl
        FDB    shot_aim                 ; F243
        FDB    shot_launch              ; F245
        FDB    shot_fly                 ; F247
        FDB    shot_linger              ; F249
        FDB    shot_remove              ; F24B

* 물건 종류(0, 2, 4)별 부딪히는 소리: $29, $0C, $10
shot_sound_tbl
        FDB    snd_thrown_hit0          ; F24D
        FDB    snd_thrown_hit2          ; F24F
        FDB    snd_thrown_hit4          ; F251

* 방 0 일제 투척의 단계
volley_tbl
        FDB    volley_wait              ; F253
        FDB    volley_aim               ; F255
        FDB    volley_next              ; F257
        FDB    volley_fly               ; F259

* 일제 투척 물건 하나의 단계: 비행, 멈춤, 소멸
volley_shot_tbl
        FDB    volley_shot_fly          ; F25B
        FDB    volley_shot_linger       ; F25D
        FDB    volley_shot_remove       ; F25F

* 방 1의 obj1: 구간 0-6별 방향 결정 루틴
corridor1_obj1_tbl
        FDB    corridor1_sec0           ; F261
        FDB    corridor1_sec1           ; F263
        FDB    corridor1_sec2           ; F265
        FDB    corridor1_sec3           ; F267
        FDB    corridor1_sec4           ; F269
        FDB    corridor1_sec5           ; F26B
        FDB    corridor1_sec6           ; F26D

* 방 3의 obj1: 구간 0-6별 방향 결정 루틴
corridor3_obj1_tbl
        FDB    corridor3_sec0           ; F26F
        FDB    corridor3_sec1           ; F271
        FDB    corridor3_sec2           ; F273
        FDB    corridor3_sec3           ; F275
        FDB    corridor3_sec4           ; F277
        FDB    corridor3_sec5           ; F279
        FDB    corridor3_sec6           ; F27B

* 방 1의 obj13: 구간 0-6별 방향 결정 루틴. 0, 5, 6만 obj1과 다르다
corridor1_obj13_tbl
        FDB    chaser2_r1_seg0          ; F27D
        FDB    corridor1_sec1           ; F27F
        FDB    corridor1_sec2           ; F281
        FDB    corridor1_sec3           ; F283
        FDB    corridor1_sec4           ; F285
        FDB    chaser2_r1_seg5          ; F287
        FDB    chaser2_r1_seg6          ; F289

* 방 1의 obj13이 쓰는 구간 0의 표 {윗줄 Y, 아랫줄 Y, 막힌 곳 왼쪽 X, 오른쪽 X, 지날 수 있는 줄}
corridor1_obj13_lanes
        FCB    $5C,$52,$18,$67,$5C      ; F28B

* 방 3의 obj13이 쓰는 구간 0의 표 (같은 형식)
corridor3_obj13_lanes
        FCB    $A4,$9A,$98,$EA,$A4      ; F290

* obj13이 주인공과 같은 구간에 있을 때 지금 방향별 루틴. 방향 비트 1, 2, 4, 8에서 비트 0을 지운 값(0, 2, 4, 8)이 바이트 위치다
obj13_roam_tbl
        FDB    patrol_left              ; F295
        FDB    patrol_right             ; F297
        FDB    patrol_up                ; F299
        FDB    $0000                    ; F29B          위치 6은 쓰이지 않는다
        FDB    patrol_vertical          ; F29D          위치 8: 아래로 가는 중

* obj13이 줄을 바꿔 볼 때까지 걷는 거리 (loops_done 0-3)
obj13_turn_dist
        FCB    $56,$48,$40,$32          ; F29F

* obj13의 2픽셀 앞 (dx, dy). 위치 0 왼쪽, 2 오른쪽, 4 위, 6 없음, 8 아래
obj13_probe_offset
        FCB    $FE,$00                  ; F2A3
        FCB    $02,$00                  ; F2A5
        FCB    $00,$02                  ; F2A7
        FCB    $00,$00                  ; F2A9
        FCB    $00,$FE                  ; F2AB

* 방 3의 obj13: 구간 0-6별 방향 결정 루틴. 0, 5, 6만 obj1과 다르다
corridor3_obj13_tbl
        FDB    chaser2_r3_seg0          ; F2AD
        FDB    corridor3_sec1           ; F2AF
        FDB    corridor3_sec2           ; F2B1
        FDB    corridor3_sec3           ; F2B3
        FDB    corridor3_sec4           ; F2B5
        FDB    chaser2_r3_seg5          ; F2B7
        FDB    chaser2_r3_seg6          ; F2B9

* 복도에서 나타나는 객체 2의 단계: 기다림, 나오기, 멈춤 뒤 던지기, 사라지기
corridor_thrower_tbl
        FDB    thrower_wait             ; F2BB
        FDB    thrower_enter            ; F2BD
        FDB    thrower_aim              ; F2BF
        FDB    thrower_leave            ; F2C1

* 객체 2가 던진 객체 3의 단계: 날아가기, 부딪힌 뒤 사라지기
corridor_missile_tbl
        FDB    thrown_fly               ; F2C3
        FDB    thrown_end               ; F2C5
