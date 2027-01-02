* data_setup.asm - $D431 부터

* 방 0을 시작할 때 $31D9에 넣는 첫 대기 시간. 색인 = 마친 바퀴 수(최대 2). $77F5에서 읽는다.
* $31D9는 16프레임마다 1씩 줄고($A988), 0이 되면 obj1이 $31D8을 켜고 던지기로 보이는 동작을 시작한다.
room0_throw_delay
        FCB    $FF,$80,$60              ; D431          DIP 난이도 비트 6이 OFF (쉬운 쪽)
room0_throw_delay_hard
        FCB    $40,$30,$20              ; D434          DIP 난이도 비트 6이 ON (어려운 쪽)

* 방 1, 3의 추격자(obj13)가 나타나는 x와 첫 방향 입력값. 색인 = 들어온 문의 y / 64. $7890에서 읽는다.
stairs_chaser_start
        FCB    $E9,$01                  ; D437          y < $40 (아래층): 오른쪽 끝에서 왼쪽으로
        FCB    $1A,$02                  ; D439          y $40-$7F (가운데 층): 왼쪽 끝에서 오른쪽으로
        FCB    $D0,$01                  ; D43B          y $80-$BF (위층): 오른쪽에서 왼쪽으로

* 방 5 고정 물체 5개의 (x, y). 앞의 넷은 obj5-obj8, 마지막은 obj14. $79D2에서 읽는다.
room5_props
        FCB    $48,$90                  ; D43D          obj5
        FCB    $A8,$90                  ; D43F          obj6
        FCB    $78,$60                  ; D441          obj7
        FCB    $38,$58                  ; D443          obj8
        FCB    $B8,$58                  ; D445          obj14

* 방 6 고정 물체 6개(obj4-obj9)의 (x, y). $7A08에서 읽는다.
room6_props
        FCB    $50,$68                  ; D447          obj4
        FCB    $88,$68                  ; D449          obj5
        FCB    $98,$68                  ; D44B          obj6
        FCB    $48,$40                  ; D44D          obj7
        FCB    $68,$40                  ; D44F          obj8
        FCB    $A0,$40                  ; D451          obj9

* 방 0의 학생 수치 포인터. 색인 = 마친 바퀴 수(최대 2). init_student_params가 읽는다.
* 묶음마다 4바이트 두 줄이다. 첫 줄은 2-8번 자리, 둘째 줄은 1번과 9번 자리에 쓴다.
* 4바이트 = 밀릴 때 한 프레임에 움직이는 양(8.8 두 바이트), +$1D 다시 밀칠 수 있게 될 때까지의 시간(8프레임 단위, $C6C9), +$1F 용도 미확인
student_param_tbl
        FDB    student_param_0          ; D453
        FDB    student_param_1          ; D455
        FDB    student_param_2          ; D457
student_param_0
        FCB    $01,$80,$C0,$50          ; D459          1.5픽셀
        FCB    $01,$00,$C0,$50          ; D45D          1번, 9번 자리: 1.0픽셀
student_param_1
        FCB    $01,$80,$80,$40          ; D461          1.5픽셀
        FCB    $01,$00,$80,$40          ; D465          1번, 9번 자리: 1.0픽셀
student_param_2
        FCB    $01,$00,$60,$40          ; D469          1.0픽셀
        FCB    $00,$D0,$60,$40          ; D46D          1번, 9번 자리: 0.8픽셀

* 방 0에서 쓰는 난이도 단계(chase_level). 색인 = 마친 바퀴 수(최대 5). $77AB에서 읽는다.
room0_level
        FCB    $00,$03,$04,$05,$06,$08  ; D471          DIP 난이도 비트 6이 OFF (쉬운 쪽)
room0_level_hard
        FCB    $03,$05,$07,$08,$09,$0A  ; D477          DIP 난이도 비트 6이 ON (어려운 쪽)

* 문 22개의 색 RAM 주소(+$400 = VRAM). 순서는 문 번호 1-22. init_door_table이 $3120 표의 +3에 넣는다.
door_color_addr
        FDB    $38D5,$3AD5,$3894,$3974  ; D47D          문 1-4
        FDB    $3A54,$3B34,$396B,$3A4B  ; D485          문 5-8
        FDB    $3B2B,$3861,$3A42,$3B22  ; D48D          문 9-12
        FDB    $3854,$3934,$3A14,$384B  ; D495          문 13-16
        FDB    $392B,$3B0A,$3842,$3922  ; D49D          문 17-20
        FDB    $3A02,$3AE2              ; D4A5          문 21, 22

* 객체 견본 22바이트 (load_object이 복사). 이 아래 $D5F4까지 같은 모양이다.
* +0 사용 중, 상태, +2, +3 / x, y (8.8) / 타일, 속성 / 애니메이션 포인터 / 시간, 방향 / x속도, y속도 (8.8)
* 마지막 네 바이트는 둘째 스프라이트의 x, y, 타일, 속성으로 +$2C부터 들어간다.
player_template
        FCB    $01,$00,$00,$00          ; D4A9          주인공: 방 0의 7번 자리에 앉은 모습
        FDB    $4400,$1B00              ; D4AD          x $44, y $1B
        FCB    $5A,$30                  ; D4B1
        FDB    anim_player_seated       ; D4B3
        FCB    $0F,$10                  ; D4B5
        FDB    $0100,$0000              ; D4B7
        FCB    $44,$2B,$52,$30          ; D4BB

* 방 0을 시작할 때의 빈 의자(obj14): x, y, 타일, 속성. 7번 자리에 놓인다.
chair_template
        FCB    $44,$1B,$8A,$70          ; D4BF

* 문 앞의 시작 위치 (y, x). 색인 = entry_pos의 하위 4비트. $7B13과 $C2A7에서 읽는다.
door_front_pos
        FCB    $AC,$48                  ; D4C3          0: 위쪽 벽의 왼쪽
        FCB    $AC,$B8                  ; D4C5          1: 위쪽 벽의 오른쪽
        FCB    $A4,$33                  ; D4C7          2: 계단 방 위층, 왼쪽
        FCB    $A4,$A3                  ; D4C9          3: 위층, 오른쪽
        FCB    $A4,$DB                  ; D4CB          4: 위층, 오른쪽 끝
        FCB    $A4,$5E                  ; D4CD          5: 위층, 가운데
        FCB    $5C,$A3                  ; D4CF          6: 가운데 층, 오른쪽
        FCB    $5A,$26                  ; D4D1          7: 가운데 층, 왼쪽 끝
        FCB    $12,$A3                  ; D4D3          8: 아래층, 오른쪽
        FCB    $12,$26                  ; D4D5          9: 아래층, 왼쪽 끝
room0_chaser1
        FCB    $01,$00,$00,$02          ; D4D7          방 0의 추격자 obj1
        FDB    $6000,$A900              ; D4DB          x $60, y $A9
        FCB    $38,$30                  ; D4DF
        FDB    anim_teacher_write       ; D4E1
        FCB    $00,$00                  ; D4E3
        FDB    $0080,$0000              ; D4E5
        FCB    $60,$B9,$30,$30          ; D4E9
room4_chaser13
        FCB    $01,$00,$00,$02          ; D4ED          방 4의 추격자 obj13
        FDB    $6800,$4800              ; D4F1          x $68, y $48
        FCB    $AD,$30                  ; D4F5
        FDB    anim_actor3_down         ; D4F7
        FCB    $00,$01                  ; D4F9
        FDB    $0000,$0080              ; D4FB
        FCB    $68,$58,$A5,$30          ; D4FF
room2_chaser13
        FCB    $01,$00,$01,$01          ; D503          방 2의 추격자 obj13
        FDB    $8000,$9A00              ; D507          x $80, y $9A
        FCB    $7B,$30                  ; D50B
        FDB    anim_actor4_down         ; D50D
        FCB    $00,$01                  ; D50F
        FDB    $0000,$0060              ; D511
        FCB    $80,$AA,$73,$30          ; D515
room5_chaser9
        FCB    $01,$01,$00,$05          ; D519          방 5의 추격자 obj9
        FDB    $8800,$9000              ; D51D          x $88, y $90
        FCB    $CD,$10                  ; D521
        FDB    anim_actor2_down         ; D523
        FCB    $00,$01                  ; D525
        FDB    $0040,$0000              ; D527
        FCB    $88,$A0,$C5,$10          ; D52B
room5_chaser10
        FCB    $01,$01,$00,$05          ; D52F          방 5의 추격자 obj10
        FDB    $8000,$9D00              ; D533          x $80, y $9D
        FCB    $CD,$10                  ; D537
        FDB    anim_actor2_down         ; D539
        FCB    $00,$01                  ; D53B
        FDB    $0000,$0060              ; D53D
        FCB    $80,$AD,$C5,$10          ; D541
room5_chaser13
        FCB    $01,$01,$00,$05          ; D545          방 5의 추격자 obj13
        FDB    $8000,$6800              ; D549          x $80, y $68
        FCB    $CD,$10                  ; D54D
        FDB    anim_actor2_down         ; D54F
        FCB    $00,$01                  ; D551
        FDB    $0000,$0060              ; D553
        FCB    $80,$78,$C5,$10          ; D557
room4_chaser9
        FCB    $01,$01,$00,$05          ; D55B          방 4의 추격자 obj9 (방 5의 obj9와 내용이 같다)
        FDB    $8800,$9000              ; D55F          x $88, y $90
        FCB    $CD,$10                  ; D563
        FDB    anim_actor2_down         ; D565
        FCB    $00,$01                  ; D567
        FDB    $0040,$0000              ; D569
        FCB    $88,$A0,$C5,$10          ; D56D
room6_chaser1
        FCB    $01,$01,$00,$05          ; D571          방 6의 추격자 obj1
        FDB    $5000,$5800              ; D575          x $50, y $58
        FCB    $DC,$50                  ; D579
        FDB    anim_actor5_right        ; D57B
        FCB    $00,$01                  ; D57D
        FDB    $FFC0,$0000              ; D57F
        FCB    $50,$68,$D4,$50          ; D583
room6_chaser2
        FCB    $01,$01,$00,$05          ; D587          방 6의 추격자 obj2
        FDB    $8800,$3000              ; D58B          x $88, y $30
        FCB    $DC,$50                  ; D58F
        FDB    anim_actor5_right        ; D591
        FCB    $00,$01                  ; D593
        FDB    $0000,$FFC0              ; D595
        FCB    $88,$40,$D4,$50          ; D599
room6_chaser3
        FCB    $01,$01,$00,$05          ; D59D          방 6의 추격자 obj3
        FDB    $9800,$8000              ; D5A1          x $98, y $80
        FCB    $DC,$50                  ; D5A5
        FDB    anim_actor5_right        ; D5A7
        FCB    $00,$01                  ; D5A9
        FDB    $0040,$0000              ; D5AB
        FCB    $98,$90,$D4,$50          ; D5AF
room1_prop16
        FCB    $01,$00,$00,$00          ; D5B3          방 1의 고정 그림 obj16 (가운데 층 왼쪽 끝)
        FDB    $2B00,$5800              ; D5B7          x $2B, y $58
        FCB    $B0,$70                  ; D5BB
        FDB    $0000                    ; D5BD
        FCB    $00,$00                  ; D5BF
        FDB    $0040,$0000              ; D5C1
        FCB    $3B,$58,$B1,$70          ; D5C5
room3_prop16
        FCB    $01,$00,$00,$00          ; D5C9          방 3의 고정 그림 obj16 (위층 오른쪽 끝)
        FDB    $D500,$A000              ; D5CD          x $D5, y $A0
        FCB    $B0,$50                  ; D5D1
        FDB    $0000                    ; D5D3
        FCB    $00,$00                  ; D5D5
        FDB    $0040,$0000              ; D5D7
        FCB    $C5,$A0,$B1,$50          ; D5DB
room0_prop16
        FCB    $01,$00,$00,$00          ; D5DF          방 0의 고정 그림 obj16 (위쪽 벽 가운데)
        FDB    $7800,$A800              ; D5E3          x $78, y $A8
        FCB    $86,$70                  ; D5E7
        FDB    $0000                    ; D5E9
        FCB    $00,$00                  ; D5EB
        FDB    $0040,$0000              ; D5ED
        FCB    $88,$A8,$86,$50          ; D5F1

* 방 4의 고정 물체 5개. 한 줄 = 첫째 스프라이트 (x, y), 둘째 스프라이트 (x, y). $790C에서 읽는다.
room4_props
        FCB    $50,$68,$60,$68          ; D5F5          obj5
        FCB    $A0,$68,$B0,$68          ; D5F9          obj6
        FCB    $38,$38,$48,$38          ; D5FD          obj7
        FCB    $58,$38,$A8,$38          ; D601          obj8
        FCB    $B8,$38,$C8,$38          ; D605          obj14

* room4_props의 물체를 넣을 객체 칸(+$10 주소). $7913에서 읽는다.
room4_prop_objs
        FDB    obj5_ix                  ; D609
        FDB    obj6_ix                  ; D60B
        FDB    obj7_ix                  ; D60D
        FDB    obj8_ix                  ; D60F
        FDB    obj14_ix                 ; D611

* 방 0의 자리 9개(obj2-obj10)의 견본, 28바이트씩. load_class_students가 복사한다. $6D40(대기 화면)도 첫 항목을 쓴다.
* 앞의 24바이트는 +0부터 그대로, 뒤의 4바이트는 둘째 스프라이트의 x, y, 타일, 속성(+$2C부터).
* 셋째 묶음 12바이트: +$C 시간(자리마다 $10씩 달라 동작이 엇갈린다), 방향, x속도, y속도, +$12, +$13(미는 속도, 나중에 다시 정함), +$15 학생 모습(0, 1, 3), +$16, +$17
room0_seat_objs
        FCB    $01,$00,$00,$00          ; D613          1번 자리 (왼쪽 위)
        FDB    $4C00,$6A00              ; D617
        FCB    $CE,$70                  ; D61B
        FDB    anim_student_c           ; D61D
        FCB    $08,$00,$00,$00,$00,$00,$00,$01,$80,$03,$01,$00 ; D61F
        FCB    $4C,$7A,$C6,$70          ; D62B
        FCB    $01,$00,$00,$00          ; D62F          2번 자리
        FDB    $8000,$6A00              ; D633
        FCB    $89,$70                  ; D637
        FDB    anim_student_b           ; D639
        FCB    $18,$00,$00,$00,$00,$00,$00,$01,$80,$00,$01,$00 ; D63B
        FCB    $80,$7A,$81,$70          ; D647
        FCB    $01,$00,$00,$00          ; D64B          3번 자리
        FDB    $B400,$6A00              ; D64F
        FCB    $8C,$73                  ; D653
        FDB    anim_student_a           ; D655
        FCB    $28,$00,$00,$00,$00,$00,$00,$01,$80,$01,$01,$00 ; D657
        FCB    $B4,$7A,$84,$73          ; D663
        FCB    $01,$00,$00,$00          ; D667          4번 자리
        FDB    $4800,$4200              ; D66B
        FCB    $89,$71                  ; D66F
        FDB    anim_student_b           ; D671
        FCB    $38,$00,$00,$00,$00,$00,$00,$01,$80,$00,$01,$00 ; D673
        FCB    $48,$52,$81,$71          ; D67F
        FCB    $01,$00,$00,$00          ; D683          5번 자리
        FDB    $8000,$4200              ; D687
        FCB    $8C,$72                  ; D68B
        FDB    anim_student_a           ; D68D
        FCB    $48,$00,$00,$00,$00,$00,$00,$01,$80,$01,$01,$00 ; D68F
        FCB    $80,$52,$84,$72          ; D69B
        FCB    $01,$00,$00,$00          ; D69F          6번 자리
        FDB    $B800,$4200              ; D6A3
        FCB    $89,$72                  ; D6A7
        FDB    anim_student_b           ; D6A9
        FCB    $58,$00,$00,$00,$00,$00,$00,$01,$80,$00,$01,$00 ; D6AB
        FCB    $B8,$52,$81,$72          ; D6B7
        FCB    $00,$00,$00,$00          ; D6BB          7번 자리: 비어 있음. 주인공이 앉는 자리
        FDB    $0000,$0000              ; D6BF
        FCB    $00,$00                  ; D6C3
        FDB    anim_student_a           ; D6C5
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$01,$01,$00 ; D6C7
        FCB    $00,$00,$00,$00          ; D6D3
        FCB    $01,$00,$00,$00          ; D6D7          8번 자리
        FDB    $8000,$1A00              ; D6DB
        FCB    $89,$70                  ; D6DF
        FDB    anim_student_b           ; D6E1
        FCB    $68,$00,$00,$00,$00,$00,$00,$01,$80,$00,$01,$00 ; D6E3
        FCB    $80,$2A,$81,$70          ; D6EF
        FCB    $01,$00,$00,$00          ; D6F3          9번 자리 (오른쪽 아래)
        FDB    $BC00,$1A00              ; D6F7
        FCB    $CE,$70                  ; D6FB
        FDB    anim_student_c           ; D6FD
        FCB    $78,$00,$00,$00,$00,$00,$00,$01,$80,$03,$01,$00 ; D6FF
        FCB    $BC,$2A,$C6,$70          ; D70B

* 방 2의 객체 9개(obj3-obj11)의 견본, 28바이트씩. $78BC이 읽고 모양은 room0_seat_objs와 같다.
* +2 = 번호 1-9, +$C 시간이 4씩 달라 동작이 엇갈린다. +$12, +$13에는 처음 좌표가 한 번 더 들어 있다.
room2_objs
        FCB    $01,$00,$01,$00          ; D70F          1번 (왼쪽 위)
        FDB    $4E00,$7200              ; D713
        FCB    $08,$77                  ; D717
        FDB    anim_room2_sit           ; D719
        FCB    $00,$00,$00,$00,$00,$00,$4E,$72,$14,$05,$00,$00 ; D71B
        FCB    $4E,$82,$00,$77          ; D727
        FCB    $01,$00,$02,$00          ; D72B          2번
        FDB    $8000,$7200              ; D72F
        FCB    $08,$77                  ; D733
        FDB    anim_room2_sit           ; D735
        FCB    $04,$02,$00,$00,$00,$00,$80,$72,$18,$00,$00,$00 ; D737
        FCB    $80,$82,$00,$77          ; D743
        FCB    $01,$00,$03,$00          ; D747          3번
        FDB    $B500,$7200              ; D74B
        FCB    $08,$77                  ; D74F
        FDB    anim_room2_sit           ; D751
        FCB    $08,$00,$00,$00,$00,$00,$B5,$72,$14,$00,$00,$00 ; D753
        FCB    $B5,$82,$00,$77          ; D75F
        FCB    $01,$00,$04,$00          ; D763          4번
        FDB    $4200,$4800              ; D767
        FCB    $08,$77                  ; D76B
        FDB    anim_room2_sit           ; D76D
        FCB    $0C,$02,$00,$00,$00,$00,$42,$48,$18,$00,$00,$00 ; D76F
        FCB    $42,$58,$00,$77          ; D77B
        FCB    $01,$00,$05,$00          ; D77F          5번
        FDB    $8000,$4800              ; D783
        FCB    $08,$77                  ; D787
        FDB    anim_room2_sit           ; D789
        FCB    $10,$00,$00,$00,$00,$00,$80,$48,$14,$00,$00,$00 ; D78B
        FCB    $80,$58,$00,$77          ; D797
        FCB    $01,$00,$06,$00          ; D79B          6번
        FDB    $BC00,$4800              ; D79F
        FCB    $08,$77                  ; D7A3
        FDB    anim_room2_sit           ; D7A5
        FCB    $14,$02,$00,$00,$00,$00,$BC,$48,$14,$05,$00,$00 ; D7A7
        FCB    $BC,$58,$00,$77          ; D7B3
        FCB    $01,$00,$07,$00          ; D7B7          7번
        FDB    $3D00,$1F00              ; D7BB
        FCB    $08,$77                  ; D7BF
        FDB    anim_room2_sit           ; D7C1
        FCB    $18,$00,$00,$00,$00,$00,$3D,$1F,$1A,$00,$00,$00 ; D7C3
        FCB    $3D,$2F,$00,$77          ; D7CF
        FCB    $01,$00,$08,$00          ; D7D3          8번
        FDB    $8800,$1F00              ; D7D7
        FCB    $08,$77                  ; D7DB
        FDB    anim_room2_sit           ; D7DD
        FCB    $1C,$02,$00,$00,$00,$00,$88,$1F,$1E,$00,$00,$00 ; D7DF
        FCB    $88,$2F,$00,$77          ; D7EB
        FCB    $01,$00,$09,$00          ; D7EF          9번 (오른쪽 아래)
        FDB    $BC00,$1F00              ; D7F3
        FCB    $08,$77                  ; D7F7
        FDB    anim_room2_sit           ; D7F9
        FCB    $20,$00,$00,$00,$00,$00,$BC,$1F,$12,$05,$00,$00 ; D7FB
        FCB    $BC,$2F,$00,$77          ; D807

* 대기 화면 그림 1: 4x4 타일. draw_pic_a가 읽는다.
pic_a_tiles
        FCB    $6A,$77,$67,$57          ; D80B
        FCB    $7E,$78,$68,$58          ; D80F
        FCB    $7F,$79,$69,$59          ; D813
        FCB    $6A,$7A,$6B,$5A          ; D817

* 대기 화면 그림 2: 4x4 타일(같은 두 줄을 두 번). $7C03에서 읽는다.
pic_b_tiles
        FCB    $DF,$DE,$D5,$DC          ; D81B
        FCB    $E1,$DD,$F7,$F6          ; D81F
        FCB    $DF,$DE,$D5,$DC          ; D823
        FCB    $E1,$DD,$F7,$F6          ; D827

* 주인공 상태(+1)별 루틴. player_update가 X = 주인공+$10, B = 방향 입력으로 뛰어든다.
player_state_tbl
        FDB    move_by_pad              ; D82B          0 걷기
        FDB    player_seated            ; D82D          1 자리 앞 / 앉음
        FDB    scene_dispatch           ; D82F          2 특별 연출 ($2BF8 단계로 진행)
        FDB    player_seated            ; D831          3 자리 앞 / 앉음 (1과 같음)
        FDB    state_shout              ; D833          4 버튼 2 동작
        FDB    state_doorway            ; D835          5 문 드나들기
        FDB    state_knocked            ; D837          6 ? 부딪혀 멈춘 동작
        FDB    state_throwing           ; D839          7 $31F4가 0이 될 때까지 멈춤
        FDB    hip_bump                 ; D83B          8 방 0의 학생 밀기

* 걷기 애니메이션 표의 목록. 색인 = 객체 +$27의 비트 5-7. set_walk_anim이 읽는다.
walk_anim_tbl
        FDB    anim_player              ; D83D          0 주인공
        FDB    anim_teacher             ; D83F          1 방 0의 추격자
        FDB    anim_actor2              ; D841          2 방 4의 obj9, 방 5의 추격자
        FDB    anim_actor3              ; D843          3 방 1, 3, 4의 obj13
        FDB    anim_actor4              ; D845          4 방 2의 추격자
        FDB    anim_actor5              ; D847          5 방 6의 추격자

* 방향별 속도 루틴. set_dir_velocity가 읽는다.
dir_velocity_tbl
        FDB    velocity_right           ; D849          0 오른쪽
        FDB    velocity_down            ; D84B          1 아래
        FDB    velocity_left            ; D84D          2 왼쪽
        FDB    velocity_up              ; D84F          3 위

* 속도 배율 16단계의 (n1, n2). 색인 = 객체 +$27의 비트 0-3. scale_dx, scale_dy가 읽는다.
speed_ratio_tbl
        FCB    $01,$00                  ; D851          0: 1/2 배
        FCB    $02,$00                  ; D853          1: 3/4 배
        FCB    $03,$01                  ; D855          2: 13/16 배
        FCB    $03,$00                  ; D857          3: 7/8 배
        FCB    $04,$00                  ; D859          4: 15/16 배
        FCB    $00,$00                  ; D85B          5: 1 배 (주인공의 기본 속도)
        FCB    $04,$00                  ; D85D          6: 17/16 배
        FCB    $03,$00                  ; D85F          7: 9/8 배
        FCB    $03,$01                  ; D861          8: 19/16 배
        FCB    $02,$00                  ; D863          9: 5/4 배
        FCB    $02,$02                  ; D865          10: 21/16 배
        FCB    $02,$01                  ; D867          11: 11/8 배
        FCB    $01,$00                  ; D869          12: 3/2 배
        FCB    $01,$03                  ; D86B          13: 25/16 배
        FCB    $01,$02                  ; D86D          14: 13/8 배
        FCB    $01,$01                  ; D86F          15: 7/4 배

* 부딪힘 처리 루틴. 앞의 넷은 벽 한계 검사, 뒤의 넷은 가구에 막혔을 때의 되돌리기. resolve_block이 읽는다.
block_tbl
        FDB    limit_right              ; D871          오른쪽 벽
        FDB    limit_down               ; D873          아래쪽 벽
        FDB    limit_left               ; D875          왼쪽 벽
        FDB    limit_up                 ; D877          위쪽 벽
        FDB    undo_right               ; D879          오른쪽으로 가다 막힘
        FDB    undo_down                ; D87B          아래로 가다 막힘
        FDB    undo_left                ; D87D          왼쪽으로 가다 막힘
        FDB    undo_up                  ; D87F          위로 가다 막힘

* 보통 방의 왼쪽 벽 x. 색인 = y / 8. 위로 갈수록 안쪽이다. 오른쪽 벽은 부호를 바꿔 쓴다.
* room_wall_index와 $894B, $AD4C에서 읽는다.
left_wall_x
        FCB    $17,$17,$17,$18,$1A,$1B,$1D,$1F ; D881
        FCB    $20,$22,$23,$25,$27,$28,$2A,$2B ; D889
        FCB    $2D,$2F,$30,$32,$33,$35,$37 ; D891

* 방 6의 왼쪽 벽 x. 벽이 더 안쪽에 있다. room_wall_index와 $AD55에서 읽는다.
left_wall_x_room6
        FCB    $1F,$1F,$1F,$20,$22,$23,$25,$27 ; D898
        FCB    $29,$2B,$2C,$2E,$30,$32,$33,$34 ; D8A0
        FCB    $37,$39,$3A,$3C,$3D,$3F,$41 ; D8A8

* 방 1의 구간별 이동 루틴. 색인 = 객체의 +2. stairs_room1_move가 읽는다.
room1_segment_tbl
        FDB    r1_mid_floor             ; D8AF          0 가운데 층
        FDB    r1_stair_top             ; D8B1          1 층과 계단 사이의 세로 길
        FDB    r1_stairs_upper          ; D8B3          2 위쪽 계단
        FDB    r1_landing               ; D8B5          3 층계참
        FDB    r1_stairs_lower          ; D8B7          4 아래쪽 계단
        FDB    r1_bottom_floor          ; D8B9          5 아래층
        FDB    r1_top_floor             ; D8BB          6 위층

* 방 3의 구간별 이동 루틴. 색인 = 객체의 +2. stairs_room3_move가 읽는다.
room3_segment_tbl
        FDB    r3_top_floor             ; D8BD          0 위층
        FDB    r3_stair_top             ; D8BF          1 층과 계단 사이의 세로 길
        FDB    r3_stairs_upper          ; D8C1          2 위쪽 계단
        FDB    path3_seg3               ; D8C3          3 층계참
        FDB    path3_seg4               ; D8C5          4 아래쪽 계단
        FDB    path3_seg5               ; D8C7          5 가운데 층
        FDB    path3_seg6               ; D8C9          6 아래층

* 층의 한계 5바이트 묶음 여섯 개: 위쪽 줄 y, 아래쪽 줄 y, 계단으로 끊긴 x 범위(왼쪽, 오른쪽; 0 = 없음),
* 그 범위에서 위아래로 움직이지 못하는 줄의 y. 층의 이동 루틴과 추격자 판단($B464-$B831)이 읽는다.
r3_top_limits
        FCB    $A4,$9A,$98,$E0,$A4      ; D8CB          방 3 위층
r3_mid_limits
        FCB    $5A,$52,$8B,$D1,$52      ; D8D0          방 3 가운데 층
r3_bottom_limits
        FCB    $12,$0A,$00,$00,$12      ; D8D5          방 3 아래층 (끊긴 곳 없음)
r1_mid_limits
        FCB    $5C,$52,$1F,$67,$5C      ; D8DA          방 1 가운데 층
r1_bottom_limits
        FCB    $12,$0A,$30,$74,$0A      ; D8DF          방 1 아래층
r1_top_limits
        FCB    $A4,$9A,$00,$00,$A4      ; D8E4          방 1 위층 (끊긴 곳 없음)

* 방 0의 자리 9개의 (x, y). 색인 = 자리 번호 - 1.
* $782A가 학생 객체의 +$20(x), +$21(y - 1)에, $8621이 의자(obj14)의 좌표에 쓴다.
seat_pos
        FCB    $4C,$6B                  ; D8E9          1번 자리
        FCB    $80,$6B                  ; D8EB          2번 자리
        FCB    $B4,$6B                  ; D8ED          3번 자리
        FCB    $48,$43                  ; D8EF          4번 자리
        FCB    $80,$43                  ; D8F1          5번 자리
        FCB    $B8,$43                  ; D8F3          6번 자리
        FCB    $44,$1B                  ; D8F5          7번 자리 (주인공의 자리)
        FCB    $80,$1B                  ; D8F7          8번 자리
        FCB    $BC,$1B                  ; D8F9          9번 자리

* 방 0에서 밀린 학생이 미끄러지는 이동량 목록 (x, y), 한 프레임에 한 항목. 둘째 바이트가 $FF면 끝.
* $963B가 +$1B에 주소를 넣고 $C6D5이 읽는다. 왼쪽으로 밀리면 x 부호를 바꾼다.
student_slide_path
        FCB    $03,$00                  ; D8FB          6프레임 동안 3픽셀씩
        FCB    $03,$00                  ; D8FD
        FCB    $03,$00                  ; D8FF
        FCB    $03,$00                  ; D901
        FCB    $03,$00                  ; D903
        FCB    $03,$00                  ; D905
        FCB    $00,$00                  ; D907          그 뒤 21프레임은 제자리
        FCB    $00,$00                  ; D909
        FCB    $00,$00                  ; D90B
        FCB    $00,$00                  ; D90D
        FCB    $00,$00                  ; D90F
        FCB    $00,$00                  ; D911
        FCB    $00,$00                  ; D913
        FCB    $00,$00                  ; D915
        FCB    $00,$00                  ; D917
        FCB    $00,$00                  ; D919
        FCB    $00,$00                  ; D91B
        FCB    $00,$00                  ; D91D
        FCB    $00,$00                  ; D91F
        FCB    $00,$00                  ; D921
        FCB    $00,$00                  ; D923
        FCB    $00,$00                  ; D925
        FCB    $00,$00                  ; D927
        FCB    $00,$00                  ; D929
        FCB    $00,$00                  ; D92B
        FCB    $00,$00                  ; D92D
        FCB    $00,$00                  ; D92F
        FCB    $00,$FF                  ; D931          끝 표시
