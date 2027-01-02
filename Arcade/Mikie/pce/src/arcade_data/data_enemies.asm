; 아케이드 ROM의 자료(원본: src/main/data_enemies.asm). 내용도 주소도 아케이드 그대로다. 워드는 상위 바이트가 먼저(.dbyt). -> 이름 = 가리키는 표나 루틴

        .segment "ARC_HIGH"

; data_enemies.asm - $EF68 부터

; 난이도별 값 표 (level_param이 읽는다). 앞은 항목별 포인터, 뒤는 난이도 0-15의 값 16개씩이다.
; 방 0 (방 6도 room_level_tbl에서 이 표를 가리킨다): 항목 0 = 쫓을 때 obj1 속도, 1 = 평소 obj1 속도, 2/3 = 던지는 간격(16프레임 단위)
level_tbl_room0:
        .dbyt $EF70                      ; EF68  -> lv_room0_chase_speed
        .dbyt $EF80                      ; EF6A  -> lv_room0_walk_speed
        .dbyt $EF90                      ; EF6C  -> lv_room0_throw_gap
        .dbyt $EF90                      ; EF6E  -> lv_room0_throw_gap
lv_room0_chase_speed:
        .byte $03,$03,$03,$04,$04,$04,$05,$05,$05,$05,$06,$06,$06,$07,$08,$09 ; EF70
lv_room0_walk_speed:
        .byte $01,$02,$02,$02,$03,$03,$03,$04,$04,$04,$05,$05,$05,$06,$07,$07 ; EF80
lv_room0_throw_gap:
        .byte $36,$34,$32,$30,$2E,$2B,$29,$27,$23,$20,$1B,$18,$16,$14,$10,$0B ; EF90

; 방 1과 3(복도): 항목 0 = obj1 속도, 1 = obj13 속도, 2 = 위아래로 꺾기 전에 머뭇거리는 시간, 3 = 객체 2가 다시 나타날 때까지의 시간
level_tbl_corridor:
        .dbyt $EFA8                      ; EFA0  -> lv_corridor_obj1_speed
        .dbyt $EFB8                      ; EFA2  -> lv_corridor_obj13_speed
        .dbyt $EFC8                      ; EFA4  -> lv_corridor_pause
        .dbyt $EFD8                      ; EFA6  -> lv_corridor_thrower_gap
lv_corridor_obj1_speed:
        .byte $00,$00,$02,$02,$03,$03,$04,$04,$05,$05,$06,$06,$07,$07,$09,$0A ; EFA8
lv_corridor_obj13_speed:
        .byte $02,$02,$03,$03,$04,$04,$05,$05,$06,$06,$07,$07,$07,$08,$09,$0A ; EFB8
lv_corridor_pause:
        .byte $40,$3C,$38,$34,$30,$2C,$28,$24,$20,$1D,$19,$16,$13,$10,$0C,$04 ; EFC8
lv_corridor_thrower_gap:
        .byte $C0,$A0,$98,$90,$88,$80,$78,$70,$68,$60,$58,$50,$48,$38,$28,$20 ; EFD8

; 방 2: 항목 0 = obj1 속도, 1 = obj13 속도, 2/3 = obj13이 추적을 시작하는 주인공 Y 경계,
; 4 = 춤추는 객체가 방향을 바꾸는 간격, 5 = 춤추는 객체가 주인공을 알아채는 거리
level_tbl_room2:
        .dbyt $EFF4                      ; EFE8  -> lv_room2_obj1_speed
        .dbyt $F004                      ; EFEA  -> lv_room2_obj13_speed
        .dbyt $F014                      ; EFEC  -> lv_room2_chase_y
        .dbyt $F014                      ; EFEE  -> lv_room2_chase_y
        .dbyt $F024                      ; EFF0  -> lv_room2_dance_turn
        .dbyt $F034                      ; EFF2  -> lv_room2_dance_range
lv_room2_obj1_speed:
        .byte $01,$01,$02,$02,$03,$03,$03,$03,$04,$04,$04,$04,$04,$05,$05,$06 ; EFF4
lv_room2_obj13_speed:
        .byte $04,$04,$04,$04,$05,$05,$05,$05,$06,$06,$06,$06,$07,$07,$08,$09 ; F004

; ? 점점 줄어들다가 마지막 값만 $68로 다시 커진다.
lv_room2_chase_y:
        .byte $98,$94,$90,$8C,$88,$84,$80,$7C,$78,$74,$70,$6C,$68,$64,$60,$68 ; F014
lv_room2_dance_turn:
        .byte $06,$06,$06,$07,$07,$07,$08,$08,$08,$09,$09,$0A,$0A,$0B,$0B,$0B ; F024

; ? 순서로 보아 여덟째 값 $3C는 $2C의 잘못일 수 있다.
lv_room2_dance_range:
        .byte $20,$22,$24,$26,$28,$2A,$2B,$3C,$2D,$2E,$30,$32,$34,$36,$38,$3A ; F034

; 방 4: 항목 0 = obj1 속도(방 5에서도 매 프레임 이 값), 1 = obj13 속도, 2 = obj9 속도, 3 = 던지는 간격(16프레임 단위)
; 방 6의 초기화도 항목 2를 obj1, 항목 1을 obj2와 obj3의 속도로 쓴다.
level_tbl_room4:
        .dbyt $F04C                      ; F044  -> lv_room4_obj1_speed
        .dbyt $F05C                      ; F046  -> lv_room4_obj13_speed
        .dbyt $F06C                      ; F048  -> lv_room4_obj9_speed
        .dbyt $F07C                      ; F04A  -> lv_room4_throw_gap
lv_room4_obj1_speed:
        .byte $03,$03,$03,$03,$04,$04,$05,$05,$06,$06,$07,$07,$08,$08,$09,$09 ; F04C
lv_room4_obj13_speed:
        .byte $02,$02,$02,$03,$03,$04,$04,$04,$03,$04,$04,$04,$05,$05,$05,$08 ; F05C
lv_room4_obj9_speed:
        .byte $01,$02,$04,$04,$04,$05,$05,$05,$05,$05,$05,$06,$06,$07,$08,$09 ; F06C
lv_room4_throw_gap:
        .byte $40,$36,$34,$32,$30,$2E,$2C,$2A,$28,$26,$24,$20,$24,$20,$1C,$18 ; F07C

; 방 5: 항목 0 = obj1 속도, 1 = obj13 속도, 2 = obj9 속도, 3 = 던지는 간격(16프레임 단위), 4 = obj10 속도, 5 = obj10이 던지는 간격(4프레임 단위)
; ? 항목 4가 $F0D8이 아니라 항목 2와 같은 $F0B8을 가리켜 $F0D8의 표는 쓰이지 않는다.
level_tbl_room5:
        .dbyt $F098                      ; F08C  -> lv_room5_obj1_speed
        .dbyt $F0A8                      ; F08E  -> lv_room5_obj13_speed
        .dbyt $F0B8                      ; F090  -> lv_room5_obj9_speed
        .dbyt $F0C8                      ; F092  -> lv_room5_throw_gap
        .dbyt $F0B8                      ; F094  -> lv_room5_obj9_speed
        .dbyt $F0E8                      ; F096  -> lv_room5_cook_gap
lv_room5_obj1_speed:
        .byte $02,$02,$02,$03,$03,$04,$04,$04,$05,$05,$06,$06,$07,$07,$07,$09 ; F098
lv_room5_obj13_speed:
        .byte $02,$02,$02,$03,$03,$03,$04,$04,$04,$05,$05,$05,$06,$07,$07,$07 ; F0A8
lv_room5_obj9_speed:
        .byte $03,$03,$03,$04,$04,$04,$05,$05,$06,$06,$07,$07,$09,$09,$08,$08 ; F0B8
lv_room5_throw_gap:
        .byte $18,$17,$16,$15,$14,$13,$12,$11,$10,$0F,$0E,$0D,$0C,$0B,$0A,$09 ; F0C8

; 가리키는 포인터가 없는 16바이트 (항목 4의 표로 보인다)
lv_room5_unused:
        .byte $04,$04,$05,$05,$05,$06,$06,$06,$07,$07,$07,$08,$07,$09,$08,$09 ; F0D8
lv_room5_cook_gap:
        .byte $80,$78,$70,$68,$60,$5C,$58,$54,$50,$4C,$48,$44,$40,$38,$30,$20 ; F0E8

; 방 번호(0-6)별 적 처리 루틴. $A71C가 매 프레임 읽는다
room_enemies_tbl:
        .dbyt $A727                      ; F0F8  -> room0_enemies
        .dbyt $ADD5                      ; F0FA  -> room1_enemies
        .dbyt $ADF4                      ; F0FC  -> room2_enemies
        .dbyt $AEFE                      ; F0FE  -> room3_enemies
        .dbyt $AF1C                      ; F100  -> room4_enemies
        .dbyt $B06E                      ; F102  -> room5_enemies
        .dbyt $B211                      ; F104  -> room6_enemies

; 방 0의 obj1: enter_step별 루틴 (0 = 평상시, 1-4 = 문에서 등장)
room0_enter_tbl:
        .dbyt $A738                      ; F106  -> room0_teacher
        .dbyt $AE2F                      ; F108  -> enter_open_door
        .dbyt $AE39                      ; F10A  -> enter_spawn
        .dbyt $AE44                      ; F10C  -> enter_wait
        .dbyt $AE4C                      ; F10E  -> enter_walk

; 방 0의 obj1이 하는 일 ($31D0): 0 평소 행동, 1 주인공 추적, 2 제자리로 돌아가기
room0_mode_tbl:
        .dbyt $A761                      ; F110  -> teacher_at_board
        .dbyt $A8C4                      ; F112  -> teacher_chase
        .dbyt $A8F5                      ; F114  -> teacher_return

; 방 0의 obj1이 평소에 하는 일의 단계 ($31D1, $A779가 읽는다)
room0_idle_tbl:
        .dbyt $A782                      ; F116  -> teacher_write
        .dbyt $A857                      ; F118  -> teacher_approach
        .dbyt $A894                      ; F11A  -> teacher_scold
        .dbyt $A8B8                      ; F11C  -> teacher_go_back

; 방 0의 obj1이 걸어가며 칠판에 쓰는 글자 두 벌 ($31D4 = 번호)
board_text_tbl:
        .dbyt $F122                      ; F11E  -> board_text_0
        .dbyt $F130                      ; F120  -> board_text_1

; 칠판에 한 칸씩 쓰는 타일 번호. 두 줄 x 7바이트이고 끝 표시는 $FD 다음 줄, $FE 둘째 벌로, $FF 처음으로
board_text_0:
        .byte $85,$94,$95,$96,$97,$99,$FD ; F122
        .byte $A6,$A7,$A8,$AA,$B6,$B7,$FE ; F129
board_text_1:
        .byte $A8,$A9,$E7,$E8,$F7,$60,$FD ; F130
        .byte $F9,$BA,$BC,$BE,$CA,$DA,$FF ; F137

; 방 번호별 난이도 값 표. 문에서 나오는 추적자의 속도(항목 0)와 던지는 간격(항목 3)을 정할 때 쓴다
room_level_tbl:
        .dbyt $EF68                      ; F13E  -> level_tbl_room0
        .dbyt $EFA0                      ; F140  -> level_tbl_corridor
        .dbyt $EFE8                      ; F142  -> level_tbl_room2
        .dbyt $EFA0                      ; F144  -> level_tbl_corridor
        .dbyt $F044                      ; F146  -> level_tbl_room4
        .dbyt $F08C                      ; F148  -> level_tbl_room5
        .dbyt $EF68                      ; F14A  -> level_tbl_room0

; obj1이 던지는 단계 ($311D): 0 자세 잡기, 1 던지기
obj1_throw_tbl:
        .dbyt $A9C6                      ; F14C  -> throw_pose
        .dbyt $A9DD                      ; F14E  -> throw_release

; 던지는 자세의 타일 (아래 스프라이트, 위 스프라이트), 방향 0-3 순서
obj1_throw_tiles:
        .byte $0E,$04                    ; F150
        .byte $08,$00                    ; F152
        .byte $0E,$04                    ; F154
        .byte $1C,$14                    ; F156

; 방 번호(0-6)별 장애물 목록. 방 초기화($6807)에서 zone_ptr에 넣는다
zone_list_tbl:
        .dbyt $F166                      ; F158  -> zones_room0
        .dbyt $F18F                      ; F15A  -> zones_none
        .dbyt $F18F                      ; F15C  -> zones_none
        .dbyt $F18F                      ; F15E  -> zones_none
        .dbyt $F194                      ; F160  -> zones_room4
        .dbyt $F1BD                      ; F162  -> zones_room5
        .dbyt $F1DA                      ; F164  -> zones_room6

; 방 0의 장애물 {위 Y, 아래 Y, 왼쪽 X, 오른쪽 X}. 세 줄로 나뉘고 0은 목록 끝
zones_room0:
        .byte $87,$6A,$3E,$57            ; F166
        .byte $87,$6A,$71,$8C            ; F16A
        .byte $87,$6A,$A5,$C0            ; F16E
        .byte $A7,$99,$6D,$99            ; F172
zones_room0_mid:
        .byte $5F,$42,$3A,$53            ; F176
        .byte $5F,$42,$73,$8C            ; F17A
        .byte $5F,$42,$AC,$C3            ; F17E
zones_room0_low:
        .byte $37,$1A,$36,$4F            ; F182
        .byte $37,$1A,$73,$8C            ; F186
        .byte $37,$1A,$B0,$C8            ; F18A
        .byte $00                        ; F18E  목록 끝

; 방 1, 2, 3: 화면 맨 위의 의미 없는 항목 하나뿐
zones_none:
        .byte $FC,$F8,$70,$90            ; F18F
        .byte $00                        ; F193  목록 끝

; 방 4의 장애물. loops_done가 0이 아니면 첫 항목을 건너뛴다($6819)
zones_room4:
        .byte $44,$36,$73,$8D            ; F194  첫 바퀴에만 있는 장애물
        .byte $C0,$A7,$4B,$B5            ; F198
        .byte $96,$88,$3C,$6C            ; F19C
        .byte $96,$88,$94,$C4            ; F1A0
        .byte $70,$5B,$33,$6D            ; F1A4
        .byte $8E,$4E,$73,$8D            ; F1A8
        .byte $70,$5B,$93,$CD            ; F1AC
        .byte $40,$2B,$2B,$65            ; F1B0
        .byte $40,$2B,$9B,$D5            ; F1B4
        .byte $1E,$10,$64,$9C            ; F1B8
        .byte $00                        ; F1BC  목록 끝

; 방 5의 장애물
zones_room5:
        .byte $20,$0C,$52,$AE            ; F1BD
        .byte $58,$35,$2A,$57            ; F1C1
        .byte $60,$3D,$6A,$97            ; F1C5
        .byte $58,$35,$A9,$D6            ; F1C9
        .byte $90,$6D,$3A,$65            ; F1CD
        .byte $90,$6D,$9B,$C6            ; F1D1
        .byte $C1,$9D,$5A,$A6            ; F1D5
        .byte $00                        ; F1D9  목록 끝

; 방 6의 장애물 (좌우 대칭 여섯 개)
zones_room6:
        .byte $76,$66,$46,$69            ; F1DA
        .byte $76,$66,$7E,$B1            ; F1DE
        .byte $4E,$3E,$3E,$81            ; F1E2
        .byte $4E,$3E,$96,$B9            ; F1E6
        .byte $26,$17,$46,$71            ; F1EA
        .byte $26,$17,$8E,$B9            ; F1EE
        .byte $00                        ; F1F2  목록 끝

; 방 번호(0-6)별 장애물 검사 루틴. 방 초기화($681D)에서 zone_func에 넣는다
zone_func_tbl:
        .dbyt $AD66                      ; F1F3  -> zone_check_room0
        .dbyt $AD97                      ; F1F5  -> zone_check_room1
        .dbyt $AD98                      ; F1F7  -> zone_check_room2
        .dbyt $AD9A                      ; F1F9  -> zone_check_room3
        .dbyt $AD9B                      ; F1FB  -> zone_check_list
        .dbyt $ADA2                      ; F1FD  -> zone_check_room56
        .dbyt $ADA2                      ; F1FF  -> zone_check_room56

; 방 1의 obj1: enter_step별 루틴
room1_enter_tbl:
        .dbyt $ADEB                      ; F201  -> room1_obj1
        .dbyt $AE2F                      ; F203  -> enter_open_door
        .dbyt $AE39                      ; F205  -> enter_spawn
        .dbyt $AE44                      ; F207  -> enter_wait
        .dbyt $AE4C                      ; F209  -> enter_walk

; 방 2의 obj1: enter_step별 루틴
room2_enter_tbl:
        .dbyt $AE03                      ; F20B  -> room2_obj1
        .dbyt $AE2F                      ; F20D  -> enter_open_door
        .dbyt $AE39                      ; F20F  -> enter_spawn
        .dbyt $AE44                      ; F211  -> enter_wait
        .dbyt $AE4C                      ; F213  -> enter_walk

; 방 3의 obj1: enter_step별 루틴
room3_enter_tbl:
        .dbyt $AF14                      ; F215  -> room3_obj1
        .dbyt $AE2F                      ; F217  -> enter_open_door
        .dbyt $AE39                      ; F219  -> enter_spawn
        .dbyt $AE44                      ; F21B  -> enter_wait
        .dbyt $AE4C                      ; F21D  -> enter_walk

; 방 4와 5의 obj1: enter_step별 루틴
room4_enter_tbl:
        .dbyt $AF3A                      ; F21F  -> room4_obj1
        .dbyt $AE2F                      ; F221  -> enter_open_door
        .dbyt $AE39                      ; F223  -> enter_spawn
        .dbyt $AE44                      ; F225  -> enter_wait
        .dbyt $AE4C                      ; F227  -> enter_walk

; 방향 번호 0-3을 조이스틱 비트로 (2 오른쪽, 8 아래, 1 왼쪽, 4 위)
dir_to_pad:
        .byte $02,$08,$01,$04            ; F229

; 방 5의 obj10이 던지는 단계
cook_throw_tbl:
        .dbyt $B0C7                      ; F22D  -> cook_wait
        .dbyt $B0EE                      ; F22F  -> cook_windup
        .dbyt $B101                      ; F231  -> cook_release

; 방 5의 obj10의 좌우 속도 (loops_done 0-3, 1/256픽셀 단위). 첫 바퀴에는 움직이지 않는다
cook_speed_tbl:
        .dbyt $0000,$0060,$0080,$00B0    ; F233

; 방향별로 6픽셀 앞의 (dx, dy)
ahead_offset:
        .byte $06,$00                    ; F23B
        .byte $00,$FA                    ; F23D
        .byte $FA,$00                    ; F23F
        .byte $00,$06                    ; F241

; 던진 물건의 단계: 조준, 발사, 비행, 멈춤, 소멸
shot_tbl:
        .dbyt $B25A                      ; F243  -> shot_aim
        .dbyt $B2A3                      ; F245  -> shot_launch
        .dbyt $B2B2                      ; F247  -> shot_fly
        .dbyt $B2CC                      ; F249  -> shot_linger
        .dbyt $B2D3                      ; F24B  -> shot_remove

; 물건 종류(0, 2, 4)별 부딪히는 소리: $29, $0C, $10
shot_sound_tbl:
        .dbyt $BDAF                      ; F24D  -> snd_thrown_hit0
        .dbyt $BD1E                      ; F24F  -> snd_thrown_hit2
        .dbyt $BD32                      ; F251  -> snd_thrown_hit4

; 방 0 일제 투척의 단계
volley_tbl:
        .dbyt $B2E6                      ; F253  -> volley_wait
        .dbyt $B349                      ; F255  -> volley_aim
        .dbyt $B362                      ; F257  -> volley_next
        .dbyt $B3E4                      ; F259  -> volley_fly

; 일제 투척 물건 하나의 단계: 비행, 멈춤, 소멸
volley_shot_tbl:
        .dbyt $B403                      ; F25B  -> volley_shot_fly
        .dbyt $B410                      ; F25D  -> volley_shot_linger
        .dbyt $B413                      ; F25F  -> volley_shot_remove

; 방 1의 obj1: 구간 0-6별 방향 결정 루틴
corridor1_obj1_tbl:
        .dbyt $B48A                      ; F261  -> corridor1_sec0
        .dbyt $B4B5                      ; F263  -> corridor1_sec1
        .dbyt $B4CE                      ; F265  -> corridor1_sec2
        .dbyt $B4DE                      ; F267  -> corridor1_sec3
        .dbyt $B550                      ; F269  -> corridor1_sec4
        .dbyt $B55B                      ; F26B  -> corridor1_sec5
        .dbyt $B587                      ; F26D  -> corridor1_sec6

; 방 3의 obj1: 구간 0-6별 방향 결정 루틴
corridor3_obj1_tbl:
        .dbyt $B5F6                      ; F26F  -> corridor3_sec0
        .dbyt $B624                      ; F271  -> corridor3_sec1
        .dbyt $B63D                      ; F273  -> corridor3_sec2
        .dbyt $B64D                      ; F275  -> corridor3_sec3
        .dbyt $B657                      ; F277  -> corridor3_sec4
        .dbyt $B65F                      ; F279  -> corridor3_sec5
        .dbyt $B68B                      ; F27B  -> corridor3_sec6

; 방 1의 obj13: 구간 0-6별 방향 결정 루틴. 0, 5, 6만 obj1과 다르다
corridor1_obj13_tbl:
        .dbyt $B703                      ; F27D  -> chaser2_r1_seg0
        .dbyt $B4B5                      ; F27F  -> corridor1_sec1
        .dbyt $B4CE                      ; F281  -> corridor1_sec2
        .dbyt $B4DE                      ; F283  -> corridor1_sec3
        .dbyt $B550                      ; F285  -> corridor1_sec4
        .dbyt $B70D                      ; F287  -> chaser2_r1_seg5
        .dbyt $B719                      ; F289  -> chaser2_r1_seg6

; 방 1의 obj13이 쓰는 구간 0의 표 {윗줄 Y, 아랫줄 Y, 막힌 곳 왼쪽 X, 오른쪽 X, 지날 수 있는 줄}
corridor1_obj13_lanes:
        .byte $5C,$52,$18,$67,$5C        ; F28B

; 방 3의 obj13이 쓰는 구간 0의 표 (같은 형식)
corridor3_obj13_lanes:
        .byte $A4,$9A,$98,$EA,$A4        ; F290

; obj13이 주인공과 같은 구간에 있을 때 지금 방향별 루틴. 방향 비트 1, 2, 4, 8에서 비트 0을 지운 값(0, 2, 4, 8)이 바이트 위치다
obj13_roam_tbl:
        .dbyt $B72E                      ; F295  -> patrol_left
        .dbyt $B7AE                      ; F297  -> patrol_right
        .dbyt $B7B7                      ; F299  -> patrol_up
        .dbyt $0000                      ; F29B  위치 6은 쓰이지 않는다
        .dbyt $B7B9                      ; F29D  -> patrol_vertical  위치 8: 아래로 가는 중

; obj13이 줄을 바꿔 볼 때까지 걷는 거리 (loops_done 0-3)
obj13_turn_dist:
        .byte $56,$48,$40,$32            ; F29F

; obj13의 2픽셀 앞 (dx, dy). 위치 0 왼쪽, 2 오른쪽, 4 위, 6 없음, 8 아래
obj13_probe_offset:
        .byte $FE,$00                    ; F2A3
        .byte $02,$00                    ; F2A5
        .byte $00,$02                    ; F2A7
        .byte $00,$00                    ; F2A9
        .byte $00,$FE                    ; F2AB

; 방 3의 obj13: 구간 0-6별 방향 결정 루틴. 0, 5, 6만 obj1과 다르다
corridor3_obj13_tbl:
        .dbyt $B83D                      ; F2AD  -> chaser2_r3_seg0
        .dbyt $B624                      ; F2AF  -> corridor3_sec1
        .dbyt $B63D                      ; F2B1  -> corridor3_sec2
        .dbyt $B64D                      ; F2B3  -> corridor3_sec3
        .dbyt $B657                      ; F2B5  -> corridor3_sec4
        .dbyt $B849                      ; F2B7  -> chaser2_r3_seg5
        .dbyt $B857                      ; F2B9  -> chaser2_r3_seg6

; 복도에서 나타나는 객체 2의 단계: 기다림, 나오기, 멈춤 뒤 던지기, 사라지기
corridor_thrower_tbl:
        .dbyt $B876                      ; F2BB  -> thrower_wait
        .dbyt $B975                      ; F2BD  -> thrower_enter
        .dbyt $B98E                      ; F2BF  -> thrower_aim
        .dbyt $B9A2                      ; F2C1  -> thrower_leave

; 객체 2가 던진 객체 3의 단계: 날아가기, 부딪힌 뒤 사라지기
corridor_missile_tbl:
        .dbyt $B9CA                      ; F2C3  -> thrown_fly
        .dbyt $BA2F                      ; F2C5  -> thrown_end
