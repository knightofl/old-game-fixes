* data_setup.asm - $D5AF 부터

* 방 0을 시작할 때 $31D9에 넣는 첫 대기 시간. 색인 = 마친 바퀴 수(최대 2). $780A에서 읽는다.
* $31D9는 16프레임마다 1씩 줄고($A98E), 0이 되면 obj1이 $31D8을 켜고 던지기로 보이는 동작을 시작한다.
room0_throw_delay
        FCB    $FF,$80,$60              ; D5AF          DIP 난이도 비트 6이 OFF (쉬운 쪽)
room0_throw_delay_hard
        FCB    $40,$30,$20              ; D5B2          DIP 난이도 비트 6이 ON (어려운 쪽)

* 방 1, 3의 추격자(obj13)가 나타나는 x와 첫 방향 입력값. 색인 = 들어온 문의 y / 64. $78A5에서 읽는다.
stairs_chaser_start
        FCB    $E9,$01                  ; D5B5          y < $40 (아래층): 오른쪽 끝에서 왼쪽으로
        FCB    $1A,$02                  ; D5B7          y $40-$7F (가운데 층): 왼쪽 끝에서 오른쪽으로
        FCB    $D0,$01                  ; D5B9          y $80-$BF (위층): 오른쪽에서 왼쪽으로

* 방 5 고정 물체 5개의 (x, y). 앞의 넷은 obj5-obj8, 마지막은 obj14. $79E7에서 읽는다.
room5_props
        FCB    $48,$90                  ; D5BB          obj5
        FCB    $A8,$90                  ; D5BD          obj6
        FCB    $78,$60                  ; D5BF          obj7
        FCB    $38,$58                  ; D5C1          obj8
        FCB    $B8,$58                  ; D5C3          obj14

* 방 6 고정 물체 6개(obj4-obj9)의 (x, y). $7A1D에서 읽는다.
room6_props
        FCB    $50,$68                  ; D5C5          obj4
        FCB    $88,$68                  ; D5C7          obj5
        FCB    $98,$68                  ; D5C9          obj6
        FCB    $48,$40                  ; D5CB          obj7
        FCB    $68,$40                  ; D5CD          obj8
        FCB    $A0,$40                  ; D5CF          obj9

* 방 0의 학생 수치 포인터. 색인 = 마친 바퀴 수(최대 2). init_student_params가 읽는다.
* 묶음마다 4바이트 두 줄이다. 첫 줄은 2-8번 자리, 둘째 줄은 1번과 9번 자리에 쓴다.
* 4바이트 = 밀릴 때 한 프레임에 움직이는 양(8.8 두 바이트), +$1D 다시 밀칠 수 있게 될 때까지의 시간(8프레임 단위, $C7F5), +$1F 용도 미확인
student_param_tbl
        FDB    student_param_0          ; D5D1
        FDB    student_param_1          ; D5D3
        FDB    student_param_2          ; D5D5
student_param_0
        FCB    $01,$80,$C0,$50          ; D5D7          1.5픽셀
        FCB    $01,$00,$C0,$50          ; D5DB          1번, 9번 자리: 1.0픽셀
student_param_1
        FCB    $01,$80,$80,$40          ; D5DF          1.5픽셀
        FCB    $01,$00,$80,$40          ; D5E3          1번, 9번 자리: 1.0픽셀
student_param_2
        FCB    $01,$00,$60,$40          ; D5E7          1.0픽셀
        FCB    $00,$D0,$60,$40          ; D5EB          1번, 9번 자리: 0.8픽셀

* 방 0에서 쓰는 난이도 단계(chase_level). 색인 = 마친 바퀴 수(최대 5). $77C0에서 읽는다.
room0_level
        FCB    $00,$06,$0B,$0F,$13,$16  ; D5EF          DIP 난이도 비트 6이 OFF (쉬운 쪽)
room0_level_hard
        FCB    $05,$0A,$0F,$13,$16,$1A  ; D5F5          DIP 난이도 비트 6이 ON (어려운 쪽)

* 문 22개의 색 RAM 주소(+$400 = VRAM). 순서는 문 번호 1-22. init_door_table이 $3120 표의 +3에 넣는다.
door_color_addr
        FDB    $38D5,$3AD5,$3894,$3974  ; D5FB          문 1-4
        FDB    $3A54,$3B34,$396B,$3A4B  ; D603          문 5-8
        FDB    $3B2B,$3861,$3A42,$3B22  ; D60B          문 9-12
        FDB    $3854,$3934,$3A14,$384B  ; D613          문 13-16
        FDB    $392B,$3B0A,$3842,$3922  ; D61B          문 17-20
        FDB    $3A02,$3AE2              ; D623          문 21, 22

* 객체 견본 22바이트 (load_object이 복사). 이 아래 $D772까지 같은 모양이다.
* +0 사용 중, 상태, +2, +3 / x, y (8.8) / 타일, 속성 / 애니메이션 포인터 / 시간, 방향 / x속도, y속도 (8.8)
* 마지막 네 바이트는 둘째 스프라이트의 x, y, 타일, 속성으로 +$2C부터 들어간다.
player_template
        FCB    $01,$00,$00,$00          ; D627          주인공: 방 0의 7번 자리에 앉은 모습
        FDB    $4400,$1B00              ; D62B          x $44, y $1B
        FCB    $5A,$30                  ; D62F
        FDB    anim_player_seated       ; D631
        FCB    $0F,$10                  ; D633
        FDB    $0100,$0000              ; D635
        FCB    $44,$2B,$52,$30          ; D639

* 방 0을 시작할 때의 빈 의자(obj14): x, y, 타일, 속성. 7번 자리에 놓인다.
chair_template
        FCB    $44,$1B,$8A,$70          ; D63D

* 문 앞의 시작 위치 (y, x). 색인 = entry_pos의 하위 4비트. $7B28과 $C3AE에서 읽는다.
door_front_pos
        FCB    $AC,$48                  ; D641          0: 위쪽 벽의 왼쪽
        FCB    $AC,$B8                  ; D643          1: 위쪽 벽의 오른쪽
        FCB    $A4,$33                  ; D645          2: 계단 방 위층, 왼쪽
        FCB    $A4,$A3                  ; D647          3: 위층, 오른쪽
        FCB    $A4,$DB                  ; D649          4: 위층, 오른쪽 끝
        FCB    $A4,$5E                  ; D64B          5: 위층, 가운데
        FCB    $5C,$A3                  ; D64D          6: 가운데 층, 오른쪽
        FCB    $5A,$26                  ; D64F          7: 가운데 층, 왼쪽 끝
        FCB    $12,$A3                  ; D651          8: 아래층, 오른쪽
        FCB    $12,$26                  ; D653          9: 아래층, 왼쪽 끝
room0_chaser1
        FCB    $01,$00,$00,$02          ; D655          방 0의 추격자 obj1
        FDB    $6000,$A900              ; D659          x $60, y $A9
        FCB    $38,$30                  ; D65D
        FDB    anim_teacher_write       ; D65F
        FCB    $00,$00                  ; D661
        FDB    $0080,$0000              ; D663
        FCB    $60,$B9,$30,$30          ; D667
room4_chaser13
        FCB    $01,$00,$00,$02          ; D66B          방 4의 추격자 obj13
        FDB    $6800,$4800              ; D66F          x $68, y $48
        FCB    $AD,$30                  ; D673
        FDB    anim_actor3_down         ; D675
        FCB    $00,$01                  ; D677
        FDB    $0000,$0080              ; D679
        FCB    $68,$58,$A5,$30          ; D67D
room2_chaser13
        FCB    $01,$00,$01,$01          ; D681          방 2의 추격자 obj13
        FDB    $8000,$9A00              ; D685          x $80, y $9A
        FCB    $7B,$30                  ; D689
        FDB    anim_actor4_down         ; D68B
        FCB    $00,$01                  ; D68D
        FDB    $0000,$0060              ; D68F
        FCB    $80,$AA,$73,$30          ; D693
room5_chaser9
        FCB    $01,$01,$00,$05          ; D697          방 5의 추격자 obj9
        FDB    $8800,$9000              ; D69B          x $88, y $90
        FCB    $CD,$10                  ; D69F
        FDB    anim_actor2_down         ; D6A1
        FCB    $00,$01                  ; D6A3
        FDB    $0040,$0000              ; D6A5
        FCB    $88,$A0,$C5,$10          ; D6A9
room5_chaser10
        FCB    $01,$01,$00,$05          ; D6AD          방 5의 추격자 obj10
        FDB    $8000,$9D00              ; D6B1          x $80, y $9D
        FCB    $CD,$10                  ; D6B5
        FDB    anim_actor2_down         ; D6B7
        FCB    $00,$01                  ; D6B9
        FDB    $0000,$0060              ; D6BB
        FCB    $80,$AD,$C5,$10          ; D6BF
room5_chaser13
        FCB    $01,$01,$00,$05          ; D6C3          방 5의 추격자 obj13
        FDB    $8000,$6800              ; D6C7          x $80, y $68
        FCB    $CD,$10                  ; D6CB
        FDB    anim_actor2_down         ; D6CD
        FCB    $00,$01                  ; D6CF
        FDB    $0000,$0060              ; D6D1
        FCB    $80,$78,$C5,$10          ; D6D5
room4_chaser9
        FCB    $01,$01,$00,$05          ; D6D9          방 4의 추격자 obj9 (방 5의 obj9와 내용이 같다)
        FDB    $8800,$9000              ; D6DD          x $88, y $90
        FCB    $CD,$10                  ; D6E1
        FDB    anim_actor2_down         ; D6E3
        FCB    $00,$01                  ; D6E5
        FDB    $0040,$0000              ; D6E7
        FCB    $88,$A0,$C5,$10          ; D6EB
room6_chaser1
        FCB    $01,$01,$00,$05          ; D6EF          방 6의 추격자 obj1
        FDB    $5000,$5800              ; D6F3          x $50, y $58
        FCB    $DC,$50                  ; D6F7
        FDB    anim_actor5_right        ; D6F9
        FCB    $00,$01                  ; D6FB
        FDB    $FFC0,$0000              ; D6FD
        FCB    $50,$68,$D4,$50          ; D701
room6_chaser2
        FCB    $01,$01,$00,$05          ; D705          방 6의 추격자 obj2
        FDB    $8800,$3000              ; D709          x $88, y $30
        FCB    $DC,$50                  ; D70D
        FDB    anim_actor5_right        ; D70F
        FCB    $00,$01                  ; D711
        FDB    $0000,$FFC0              ; D713
        FCB    $88,$40,$D4,$50          ; D717
room6_chaser3
        FCB    $01,$01,$00,$05          ; D71B          방 6의 추격자 obj3
        FDB    $9800,$8000              ; D71F          x $98, y $80
        FCB    $DC,$50                  ; D723
        FDB    anim_actor5_right        ; D725
        FCB    $00,$01                  ; D727
        FDB    $0040,$0000              ; D729
        FCB    $98,$90,$D4,$50          ; D72D
room1_prop16
        FCB    $01,$00,$00,$00          ; D731          방 1의 고정 그림 obj16 (가운데 층 왼쪽 끝)
        FDB    $2B00,$5800              ; D735          x $2B, y $58
        FCB    $B0,$70                  ; D739
        FDB    $0000                    ; D73B
        FCB    $00,$00                  ; D73D
        FDB    $0040,$0000              ; D73F
        FCB    $3B,$58,$B1,$70          ; D743
room3_prop16
        FCB    $01,$00,$00,$00          ; D747          방 3의 고정 그림 obj16 (위층 오른쪽 끝)
        FDB    $D500,$A000              ; D74B          x $D5, y $A0
        FCB    $B0,$50                  ; D74F
        FDB    $0000                    ; D751
        FCB    $00,$00                  ; D753
        FDB    $0040,$0000              ; D755
        FCB    $C5,$A0,$B1,$50          ; D759
room0_prop16
        FCB    $01,$00,$00,$00          ; D75D          방 0의 고정 그림 obj16 (위쪽 벽 가운데)
        FDB    $7800,$A800              ; D761          x $78, y $A8
        FCB    $86,$70                  ; D765
        FDB    $0000                    ; D767
        FCB    $00,$00                  ; D769
        FDB    $0040,$0000              ; D76B
        FCB    $88,$A8,$86,$50          ; D76F

* 방 4의 고정 물체 5개. 한 줄 = 첫째 스프라이트 (x, y), 둘째 스프라이트 (x, y). $7921에서 읽는다.
room4_props
        FCB    $50,$68,$60,$68          ; D773          obj5
        FCB    $A0,$68,$B0,$68          ; D777          obj6
        FCB    $38,$38,$48,$38          ; D77B          obj7
        FCB    $58,$38,$A8,$38          ; D77F          obj8
        FCB    $B8,$38,$C8,$38          ; D783          obj14

* room4_props의 물체를 넣을 객체 칸(+$10 주소). $7928에서 읽는다.
room4_prop_objs
        FDB    obj5_ix                  ; D787
        FDB    obj6_ix                  ; D789
        FDB    obj7_ix                  ; D78B
        FDB    obj8_ix                  ; D78D
        FDB    obj14_ix                 ; D78F

* 방 0의 자리 9개(obj2-obj10)의 견본, 28바이트씩. load_class_students가 복사한다. $6D55(대기 화면)도 첫 항목을 쓴다.
* 앞의 24바이트는 +0부터 그대로, 뒤의 4바이트는 둘째 스프라이트의 x, y, 타일, 속성(+$2C부터).
* 셋째 묶음 12바이트: +$C 시간(자리마다 $10씩 달라 동작이 엇갈린다), 방향, x속도, y속도, +$12, +$13(미는 속도, 나중에 다시 정함), +$15 학생 모습(0, 1, 3), +$16, +$17
room0_seat_objs
        FCB    $01,$00,$00,$00          ; D791          1번 자리 (왼쪽 위)
        FDB    $4C00,$6A00              ; D795
        FCB    $CE,$70                  ; D799
        FDB    anim_student_c           ; D79B
        FCB    $08,$00,$00,$00,$00,$00,$00,$01,$80,$03,$01,$00 ; D79D
        FCB    $4C,$7A,$C6,$70          ; D7A9
        FCB    $01,$00,$00,$00          ; D7AD          2번 자리
        FDB    $8000,$6A00              ; D7B1
        FCB    $89,$70                  ; D7B5
        FDB    anim_student_b           ; D7B7
        FCB    $18,$00,$00,$00,$00,$00,$00,$01,$80,$00,$01,$00 ; D7B9
        FCB    $80,$7A,$81,$70          ; D7C5
        FCB    $01,$00,$00,$00          ; D7C9          3번 자리
        FDB    $B400,$6A00              ; D7CD
        FCB    $8C,$73                  ; D7D1
        FDB    anim_student_a           ; D7D3
        FCB    $28,$00,$00,$00,$00,$00,$00,$01,$80,$01,$01,$00 ; D7D5
        FCB    $B4,$7A,$84,$73          ; D7E1
        FCB    $01,$00,$00,$00          ; D7E5          4번 자리
        FDB    $4800,$4200              ; D7E9
        FCB    $89,$71                  ; D7ED
        FDB    anim_student_b           ; D7EF
        FCB    $38,$00,$00,$00,$00,$00,$00,$01,$80,$00,$01,$00 ; D7F1
        FCB    $48,$52,$81,$71          ; D7FD
        FCB    $01,$00,$00,$00          ; D801          5번 자리
        FDB    $8000,$4200              ; D805
        FCB    $8C,$72                  ; D809
        FDB    anim_student_a           ; D80B
        FCB    $48,$00,$00,$00,$00,$00,$00,$01,$80,$01,$01,$00 ; D80D
        FCB    $80,$52,$84,$72          ; D819
        FCB    $01,$00,$00,$00          ; D81D          6번 자리
        FDB    $B800,$4200              ; D821
        FCB    $89,$72                  ; D825
        FDB    anim_student_b           ; D827
        FCB    $58,$00,$00,$00,$00,$00,$00,$01,$80,$00,$01,$00 ; D829
        FCB    $B8,$52,$81,$72          ; D835
        FCB    $00,$00,$00,$00          ; D839          7번 자리: 비어 있음. 주인공이 앉는 자리
        FDB    $0000,$0000              ; D83D
        FCB    $00,$00                  ; D841
        FDB    anim_student_a           ; D843
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$01,$01,$00 ; D845
        FCB    $00,$00,$00,$00          ; D851
        FCB    $01,$00,$00,$00          ; D855          8번 자리
        FDB    $8000,$1A00              ; D859
        FCB    $89,$70                  ; D85D
        FDB    anim_student_b           ; D85F
        FCB    $68,$00,$00,$00,$00,$00,$00,$01,$80,$00,$01,$00 ; D861
        FCB    $80,$2A,$81,$70          ; D86D
        FCB    $01,$00,$00,$00          ; D871          9번 자리 (오른쪽 아래)
        FDB    $BC00,$1A00              ; D875
        FCB    $CE,$70                  ; D879
        FDB    anim_student_c           ; D87B
        FCB    $78,$00,$00,$00,$00,$00,$00,$01,$80,$03,$01,$00 ; D87D
        FCB    $BC,$2A,$C6,$70          ; D889

* 방 2의 객체 9개(obj3-obj11)의 견본, 28바이트씩. $78D1이 읽고 모양은 room0_seat_objs와 같다.
* +2 = 번호 1-9, +$C 시간이 4씩 달라 동작이 엇갈린다. +$12, +$13에는 처음 좌표가 한 번 더 들어 있다.
room2_objs
        FCB    $01,$00,$01,$00          ; D88D          1번 (왼쪽 위)
        FDB    $4E00,$7200              ; D891
        FCB    $08,$70                  ; D895
        FDB    anim_room2_sit           ; D897
        FCB    $00,$00,$00,$00,$00,$00,$4E,$72,$14,$05,$00,$00 ; D899
        FCB    $4E,$82,$00,$70          ; D8A5
        FCB    $01,$00,$02,$00          ; D8A9          2번
        FDB    $8000,$7200              ; D8AD
        FCB    $08,$70                  ; D8B1
        FDB    anim_room2_sit           ; D8B3
        FCB    $04,$02,$00,$00,$00,$00,$80,$72,$18,$00,$00,$00 ; D8B5
        FCB    $80,$82,$00,$70          ; D8C1
        FCB    $01,$00,$03,$00          ; D8C5          3번
        FDB    $B500,$7200              ; D8C9
        FCB    $08,$70                  ; D8CD
        FDB    anim_room2_sit           ; D8CF
        FCB    $08,$00,$00,$00,$00,$00,$B5,$72,$14,$00,$00,$00 ; D8D1
        FCB    $B5,$82,$00,$70          ; D8DD
        FCB    $01,$00,$04,$00          ; D8E1          4번
        FDB    $4200,$4800              ; D8E5
        FCB    $08,$70                  ; D8E9
        FDB    anim_room2_sit           ; D8EB
        FCB    $0C,$02,$00,$00,$00,$00,$42,$48,$18,$00,$00,$00 ; D8ED
        FCB    $42,$58,$00,$70          ; D8F9
        FCB    $01,$00,$05,$00          ; D8FD          5번
        FDB    $8000,$4800              ; D901
        FCB    $08,$70                  ; D905
        FDB    anim_room2_sit           ; D907
        FCB    $10,$00,$00,$00,$00,$00,$80,$48,$14,$00,$00,$00 ; D909
        FCB    $80,$58,$00,$70          ; D915
        FCB    $01,$00,$06,$00          ; D919          6번
        FDB    $BC00,$4800              ; D91D
        FCB    $08,$70                  ; D921
        FDB    anim_room2_sit           ; D923
        FCB    $14,$02,$00,$00,$00,$00,$BC,$48,$14,$05,$00,$00 ; D925
        FCB    $BC,$58,$00,$70          ; D931
        FCB    $01,$00,$07,$00          ; D935          7번
        FDB    $3D00,$1F00              ; D939
        FCB    $08,$70                  ; D93D
        FDB    anim_room2_sit           ; D93F
        FCB    $18,$00,$00,$00,$00,$00,$3D,$1F,$1A,$00,$00,$00 ; D941
        FCB    $3D,$2F,$00,$70          ; D94D
        FCB    $01,$00,$08,$00          ; D951          8번
        FDB    $8800,$1F00              ; D955
        FCB    $08,$70                  ; D959
        FDB    anim_room2_sit           ; D95B
        FCB    $1C,$02,$00,$00,$00,$00,$88,$1F,$1E,$00,$00,$00 ; D95D
        FCB    $88,$2F,$00,$70          ; D969
        FCB    $01,$00,$09,$00          ; D96D          9번 (오른쪽 아래)
        FDB    $BC00,$1F00              ; D971
        FCB    $08,$70                  ; D975
        FDB    anim_room2_sit           ; D977
        FCB    $20,$00,$00,$00,$00,$00,$BC,$1F,$12,$05,$00,$00 ; D979
        FCB    $BC,$2F,$00,$70          ; D985

* 대기 화면 그림 1: 4x4 타일. draw_pic_a가 읽는다.
pic_a_tiles
        FCB    $6A,$77,$67,$57          ; D989
        FCB    $7E,$78,$68,$58          ; D98D
        FCB    $7F,$79,$69,$59          ; D991
        FCB    $6A,$7A,$6B,$5A          ; D995

* 대기 화면 그림 2: 4x4 타일(같은 두 줄을 두 번). $7C18에서 읽는다.
pic_b_tiles
        FCB    $DF,$DE,$D5,$DC          ; D999
        FCB    $E1,$DD,$F7,$F6          ; D99D
        FCB    $DF,$DE,$D5,$DC          ; D9A1
        FCB    $E1,$DD,$F7,$F6          ; D9A5

* 주인공 상태(+1)별 루틴. player_update가 X = 주인공+$10, B = 방향 입력으로 뛰어든다.
player_state_tbl
        FDB    move_by_pad              ; D9A9          0 걷기
        FDB    player_seated            ; D9AB          1 자리 앞 / 앉음
        FDB    scene_dispatch           ; D9AD          2 특별 연출 ($2BF8 단계로 진행)
        FDB    player_seated            ; D9AF          3 자리 앞 / 앉음 (1과 같음)
        FDB    state_headbutt           ; D9B1          4 버튼 2 동작
        FDB    state_doorway            ; D9B3          5 문 드나들기
        FDB    state_knocked            ; D9B5          6 ? 부딪혀 멈춘 동작
        FDB    state_throwing           ; D9B7          7 $31F4가 0이 될 때까지 멈춤
        FDB    hip_bump                 ; D9B9          8 방 0의 학생 밀기

* 걷기 애니메이션 표의 목록. 색인 = 객체 +$27의 비트 5-7. set_walk_anim이 읽는다.
walk_anim_tbl
        FDB    anim_player              ; D9BB          0 주인공
        FDB    anim_teacher             ; D9BD          1 방 0의 추격자
        FDB    anim_actor2              ; D9BF          2 방 4의 obj9, 방 5의 추격자
        FDB    anim_actor3              ; D9C1          3 방 1, 3, 4의 obj13
        FDB    anim_actor4              ; D9C3          4 방 2의 추격자
        FDB    anim_actor5              ; D9C5          5 방 6의 추격자

* 방향별 속도 루틴. set_dir_velocity가 읽는다.
dir_velocity_tbl
        FDB    velocity_right           ; D9C7          0 오른쪽
        FDB    velocity_down            ; D9C9          1 아래
        FDB    velocity_left            ; D9CB          2 왼쪽
        FDB    velocity_up              ; D9CD          3 위

* 속도 배율 16단계의 (n1, n2). 색인 = 객체 +$27의 비트 0-3. scale_dx, scale_dy가 읽는다.
speed_ratio_tbl
        FCB    $01,$00                  ; D9CF          0: 1/2 배
        FCB    $02,$00                  ; D9D1          1: 3/4 배
        FCB    $03,$01                  ; D9D3          2: 13/16 배
        FCB    $03,$00                  ; D9D5          3: 7/8 배
        FCB    $04,$00                  ; D9D7          4: 15/16 배
        FCB    $00,$00                  ; D9D9          5: 1 배 (주인공의 기본 속도)
        FCB    $04,$00                  ; D9DB          6: 17/16 배
        FCB    $03,$00                  ; D9DD          7: 9/8 배
        FCB    $03,$01                  ; D9DF          8: 19/16 배
        FCB    $02,$00                  ; D9E1          9: 5/4 배
        FCB    $02,$02                  ; D9E3          10: 21/16 배
        FCB    $02,$01                  ; D9E5          11: 11/8 배
        FCB    $01,$00                  ; D9E7          12: 3/2 배
        FCB    $01,$03                  ; D9E9          13: 25/16 배
        FCB    $01,$02                  ; D9EB          14: 13/8 배
        FCB    $01,$01                  ; D9ED          15: 7/4 배

* 부딪힘 처리 루틴. 앞의 넷은 벽 한계 검사, 뒤의 넷은 가구에 막혔을 때의 되돌리기. resolve_block이 읽는다.
block_tbl
        FDB    limit_right              ; D9EF          오른쪽 벽
        FDB    limit_down               ; D9F1          아래쪽 벽
        FDB    limit_left               ; D9F3          왼쪽 벽
        FDB    limit_up                 ; D9F5          위쪽 벽
        FDB    undo_right               ; D9F7          오른쪽으로 가다 막힘
        FDB    undo_down                ; D9F9          아래로 가다 막힘
        FDB    undo_left                ; D9FB          왼쪽으로 가다 막힘
        FDB    undo_up                  ; D9FD          위로 가다 막힘

* 보통 방의 왼쪽 벽 x. 색인 = y / 8. 위로 갈수록 안쪽이다. 오른쪽 벽은 부호를 바꿔 쓴다.
* room_wall_index와 $8952, $AD52에서 읽는다.
left_wall_x
        FCB    $17,$17,$17,$18,$1A,$1B,$1D,$1F ; D9FF
        FCB    $20,$22,$23,$25,$27,$28,$2A,$2B ; DA07
        FCB    $2D,$2F,$30,$32,$33,$35,$37 ; DA0F

* 방 6의 왼쪽 벽 x. 벽이 더 안쪽에 있다. room_wall_index와 $AD5B에서 읽는다.
left_wall_x_room6
        FCB    $1F,$1F,$1F,$20,$22,$23,$25,$27 ; DA16
        FCB    $29,$2B,$2C,$2E,$30,$32,$33,$34 ; DA1E
        FCB    $37,$39,$3A,$3C,$3D,$3F,$41 ; DA26

* 방 1의 구간별 이동 루틴. 색인 = 객체의 +2. stairs_room1_move가 읽는다.
room1_segment_tbl
        FDB    r1_mid_floor             ; DA2D          0 가운데 층
        FDB    r1_stair_top             ; DA2F          1 층과 계단 사이의 세로 길
        FDB    r1_stairs_upper          ; DA31          2 위쪽 계단
        FDB    r1_landing               ; DA33          3 층계참
        FDB    r1_stairs_lower          ; DA35          4 아래쪽 계단
        FDB    r1_bottom_floor          ; DA37          5 아래층
        FDB    r1_top_floor             ; DA39          6 위층

* 방 3의 구간별 이동 루틴. 색인 = 객체의 +2. stairs_room3_move가 읽는다.
room3_segment_tbl
        FDB    r3_top_floor             ; DA3B          0 위층
        FDB    r3_stair_top             ; DA3D          1 층과 계단 사이의 세로 길
        FDB    r3_stairs_upper          ; DA3F          2 위쪽 계단
        FDB    path3_seg3               ; DA41          3 층계참
        FDB    path3_seg4               ; DA43          4 아래쪽 계단
        FDB    path3_seg5               ; DA45          5 가운데 층
        FDB    path3_seg6               ; DA47          6 아래층

* 층의 한계 5바이트 묶음 여섯 개: 위쪽 줄 y, 아래쪽 줄 y, 계단으로 끊긴 x 범위(왼쪽, 오른쪽; 0 = 없음),
* 그 범위에서 위아래로 움직이지 못하는 줄의 y. 층의 이동 루틴과 추격자 판단($B48A-$B857)이 읽는다.
r3_top_limits
        FCB    $A4,$9A,$98,$E0,$A4      ; DA49          방 3 위층
r3_mid_limits
        FCB    $5A,$52,$8B,$D1,$52      ; DA4E          방 3 가운데 층
r3_bottom_limits
        FCB    $12,$0A,$00,$00,$12      ; DA53          방 3 아래층 (끊긴 곳 없음)
r1_mid_limits
        FCB    $5C,$52,$1F,$67,$5C      ; DA58          방 1 가운데 층
r1_bottom_limits
        FCB    $12,$0A,$30,$74,$0A      ; DA5D          방 1 아래층
r1_top_limits
        FCB    $A4,$9A,$00,$00,$A4      ; DA62          방 1 위층 (끊긴 곳 없음)

* 방 0의 자리 9개의 (x, y). 색인 = 자리 번호 - 1.
* $783F가 학생 객체의 +$20(x), +$21(y - 1)에, $8636이 의자(obj14)의 좌표에 쓴다.
seat_pos
        FCB    $4C,$6B                  ; DA67          1번 자리
        FCB    $80,$6B                  ; DA69          2번 자리
        FCB    $B4,$6B                  ; DA6B          3번 자리
        FCB    $48,$43                  ; DA6D          4번 자리
        FCB    $80,$43                  ; DA6F          5번 자리
        FCB    $B8,$43                  ; DA71          6번 자리
        FCB    $44,$1B                  ; DA73          7번 자리 (주인공의 자리)
        FCB    $80,$1B                  ; DA75          8번 자리
        FCB    $BC,$1B                  ; DA77          9번 자리

* 방 0에서 밀린 학생이 미끄러지는 이동량 목록 (x, y), 한 프레임에 한 항목. 둘째 바이트가 $FF면 끝.
* $9629가 +$1B에 주소를 넣고 $C801이 읽는다. 왼쪽으로 밀리면 x 부호를 바꾼다.
student_slide_path
        FCB    $03,$00                  ; DA79          6프레임 동안 3픽셀씩
        FCB    $03,$00                  ; DA7B
        FCB    $03,$00                  ; DA7D
        FCB    $03,$00                  ; DA7F
        FCB    $03,$00                  ; DA81
        FCB    $03,$00                  ; DA83
        FCB    $00,$00                  ; DA85          그 뒤 21프레임은 제자리
        FCB    $00,$00                  ; DA87
        FCB    $00,$00                  ; DA89
        FCB    $00,$00                  ; DA8B
        FCB    $00,$00                  ; DA8D
        FCB    $00,$00                  ; DA8F
        FCB    $00,$00                  ; DA91
        FCB    $00,$00                  ; DA93
        FCB    $00,$00                  ; DA95
        FCB    $00,$00                  ; DA97
        FCB    $00,$00                  ; DA99
        FCB    $00,$00                  ; DA9B
        FCB    $00,$00                  ; DA9D
        FCB    $00,$00                  ; DA9F
        FCB    $00,$00                  ; DAA1
        FCB    $00,$00                  ; DAA3
        FCB    $00,$00                  ; DAA5
        FCB    $00,$00                  ; DAA7
        FCB    $00,$00                  ; DAA9
        FCB    $00,$00                  ; DAAB
        FCB    $00,$00                  ; DAAD
        FCB    $00,$FF                  ; DAAF          끝 표시
