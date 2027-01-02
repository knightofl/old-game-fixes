; 아케이드 ROM의 자료(원본: src/main/data_setup.asm). 내용도 주소도 아케이드 그대로다. 워드는 상위 바이트가 먼저(.dbyt). -> 이름 = 가리키는 표나 루틴

        .segment "ARC_LOW"

; data_setup.asm - $D5AF 부터

; 방 0을 시작할 때 $31D9에 넣는 첫 대기 시간. 색인 = 마친 바퀴 수(최대 2). $780A에서 읽는다.
; $31D9는 16프레임마다 1씩 줄고($A98E), 0이 되면 obj1이 $31D8을 켜고 던지기로 보이는 동작을 시작한다.
room0_throw_delay:
        .byte $FF,$80,$60                ; D5AF  DIP 난이도 비트 6이 OFF (쉬운 쪽)
room0_throw_delay_hard:
        .byte $40,$30,$20                ; D5B2  DIP 난이도 비트 6이 ON (어려운 쪽)

; 방 1, 3의 추격자(obj13)가 나타나는 x와 첫 방향 입력값. 색인 = 들어온 문의 y / 64. $78A5에서 읽는다.
stairs_chaser_start:
        .byte $E9,$01                    ; D5B5  y < $40 (아래층): 오른쪽 끝에서 왼쪽으로
        .byte $1A,$02                    ; D5B7  y $40-$7F (가운데 층): 왼쪽 끝에서 오른쪽으로
        .byte $D0,$01                    ; D5B9  y $80-$BF (위층): 오른쪽에서 왼쪽으로

; 방 5 고정 물체 5개의 (x, y). 앞의 넷은 obj5-obj8, 마지막은 obj14. $79E7에서 읽는다.
room5_props:
        .byte $48,$90                    ; D5BB  obj5
        .byte $A8,$90                    ; D5BD  obj6
        .byte $78,$60                    ; D5BF  obj7
        .byte $38,$58                    ; D5C1  obj8
        .byte $B8,$58                    ; D5C3  obj14

; 방 6 고정 물체 6개(obj4-obj9)의 (x, y). $7A1D에서 읽는다.
room6_props:
        .byte $50,$68                    ; D5C5  obj4
        .byte $88,$68                    ; D5C7  obj5
        .byte $98,$68                    ; D5C9  obj6
        .byte $48,$40                    ; D5CB  obj7
        .byte $68,$40                    ; D5CD  obj8
        .byte $A0,$40                    ; D5CF  obj9

; 방 0의 학생 수치 포인터. 색인 = 마친 바퀴 수(최대 2). init_student_params가 읽는다.
; 묶음마다 4바이트 두 줄이다. 첫 줄은 2-8번 자리, 둘째 줄은 1번과 9번 자리에 쓴다.
; 4바이트 = 밀릴 때 한 프레임에 움직이는 양(8.8 두 바이트), +$1D 다시 밀칠 수 있게 될 때까지의 시간(8프레임 단위, $C7F5), +$1F 용도 미확인
student_param_tbl:
        .dbyt $D5D7                      ; D5D1  -> student_param_0
        .dbyt $D5DF                      ; D5D3  -> student_param_1
        .dbyt $D5E7                      ; D5D5  -> student_param_2
student_param_0:
        .byte $01,$80,$C0,$50            ; D5D7  1.5픽셀
        .byte $01,$00,$C0,$50            ; D5DB  1번, 9번 자리: 1.0픽셀
student_param_1:
        .byte $01,$80,$80,$40            ; D5DF  1.5픽셀
        .byte $01,$00,$80,$40            ; D5E3  1번, 9번 자리: 1.0픽셀
student_param_2:
        .byte $01,$00,$60,$40            ; D5E7  1.0픽셀
        .byte $00,$D0,$60,$40            ; D5EB  1번, 9번 자리: 0.8픽셀

; 방 0에서 쓰는 난이도 단계(chase_level). 색인 = 마친 바퀴 수(최대 5). $77C0에서 읽는다.
room0_level:
        .byte $00,$06,$0B,$0F,$13,$16    ; D5EF  DIP 난이도 비트 6이 OFF (쉬운 쪽)
room0_level_hard:
        .byte $05,$0A,$0F,$13,$16,$1A    ; D5F5  DIP 난이도 비트 6이 ON (어려운 쪽)

; 문 22개의 색 RAM 주소(+$400 = VRAM). 순서는 문 번호 1-22. init_door_table이 $3120 표의 +3에 넣는다.
door_color_addr:
        .dbyt $38D5,$3AD5,$3894,$3974    ; D5FB  문 1-4
        .dbyt $3A54,$3B34,$396B,$3A4B    ; D603  문 5-8
        .dbyt $3B2B,$3861,$3A42,$3B22    ; D60B  문 9-12
        .dbyt $3854,$3934,$3A14,$384B    ; D613  문 13-16
        .dbyt $392B,$3B0A,$3842,$3922    ; D61B  문 17-20
        .dbyt $3A02,$3AE2                ; D623  문 21, 22

; 객체 견본 22바이트 (load_object이 복사). 이 아래 $D772까지 같은 모양이다.
; +0 사용 중, 상태, +2, +3 / x, y (8.8) / 타일, 속성 / 애니메이션 포인터 / 시간, 방향 / x속도, y속도 (8.8)
; 마지막 네 바이트는 둘째 스프라이트의 x, y, 타일, 속성으로 +$2C부터 들어간다.
player_template:
        .byte $01,$00,$00,$00            ; D627  주인공: 방 0의 7번 자리에 앉은 모습
        .dbyt $4400,$1B00                ; D62B  x $44, y $1B
        .byte $5A,$30                    ; D62F
        .dbyt $DDCB                      ; D631  -> anim_player_seated
        .byte $0F,$10                    ; D633
        .dbyt $0100,$0000                ; D635
        .byte $44,$2B,$52,$30            ; D639

; 방 0을 시작할 때의 빈 의자(obj14): x, y, 타일, 속성. 7번 자리에 놓인다.
chair_template:
        .byte $44,$1B,$8A,$70            ; D63D

; 문 앞의 시작 위치 (y, x). 색인 = entry_pos의 하위 4비트. $7B28과 $C3AE에서 읽는다.
door_front_pos:
        .byte $AC,$48                    ; D641  0: 위쪽 벽의 왼쪽
        .byte $AC,$B8                    ; D643  1: 위쪽 벽의 오른쪽
        .byte $A4,$33                    ; D645  2: 계단 방 위층, 왼쪽
        .byte $A4,$A3                    ; D647  3: 위층, 오른쪽
        .byte $A4,$DB                    ; D649  4: 위층, 오른쪽 끝
        .byte $A4,$5E                    ; D64B  5: 위층, 가운데
        .byte $5C,$A3                    ; D64D  6: 가운데 층, 오른쪽
        .byte $5A,$26                    ; D64F  7: 가운데 층, 왼쪽 끝
        .byte $12,$A3                    ; D651  8: 아래층, 오른쪽
        .byte $12,$26                    ; D653  9: 아래층, 왼쪽 끝
room0_chaser1:
        .byte $01,$00,$00,$02            ; D655  방 0의 추격자 obj1
        .dbyt $6000,$A900                ; D659  x $60, y $A9
        .byte $38,$30                    ; D65D
        .dbyt $DF8F                      ; D65F  -> anim_teacher_write
        .byte $00,$00                    ; D661
        .dbyt $0080,$0000                ; D663
        .byte $60,$B9,$30,$30            ; D667
room4_chaser13:
        .byte $01,$00,$00,$02            ; D66B  방 4의 추격자 obj13
        .dbyt $6800,$4800                ; D66F  x $68, y $48
        .byte $AD,$30                    ; D673
        .dbyt $DE91                      ; D675  -> anim_actor3_down
        .byte $00,$01                    ; D677
        .dbyt $0000,$0080                ; D679
        .byte $68,$58,$A5,$30            ; D67D
room2_chaser13:
        .byte $01,$00,$01,$01            ; D681  방 2의 추격자 obj13
        .dbyt $8000,$9A00                ; D685  x $80, y $9A
        .byte $7B,$30                    ; D689
        .dbyt $DFB5                      ; D68B  -> anim_actor4_down
        .byte $00,$01                    ; D68D
        .dbyt $0000,$0060                ; D68F
        .byte $80,$AA,$73,$30            ; D693
room5_chaser9:
        .byte $01,$01,$00,$05            ; D697  방 5의 추격자 obj9
        .dbyt $8800,$9000                ; D69B  x $88, y $90
        .byte $CD,$10                    ; D69F
        .dbyt $E0C9                      ; D6A1  -> anim_actor2_down
        .byte $00,$01                    ; D6A3
        .dbyt $0040,$0000                ; D6A5
        .byte $88,$A0,$C5,$10            ; D6A9
room5_chaser10:
        .byte $01,$01,$00,$05            ; D6AD  방 5의 추격자 obj10
        .dbyt $8000,$9D00                ; D6B1  x $80, y $9D
        .byte $CD,$10                    ; D6B5
        .dbyt $E0C9                      ; D6B7  -> anim_actor2_down
        .byte $00,$01                    ; D6B9
        .dbyt $0000,$0060                ; D6BB
        .byte $80,$AD,$C5,$10            ; D6BF
room5_chaser13:
        .byte $01,$01,$00,$05            ; D6C3  방 5의 추격자 obj13
        .dbyt $8000,$6800                ; D6C7  x $80, y $68
        .byte $CD,$10                    ; D6CB
        .dbyt $E0C9                      ; D6CD  -> anim_actor2_down
        .byte $00,$01                    ; D6CF
        .dbyt $0000,$0060                ; D6D1
        .byte $80,$78,$C5,$10            ; D6D5
room4_chaser9:
        .byte $01,$01,$00,$05            ; D6D9  방 4의 추격자 obj9 (방 5의 obj9와 내용이 같다)
        .dbyt $8800,$9000                ; D6DD  x $88, y $90
        .byte $CD,$10                    ; D6E1
        .dbyt $E0C9                      ; D6E3  -> anim_actor2_down
        .byte $00,$01                    ; D6E5
        .dbyt $0040,$0000                ; D6E7
        .byte $88,$A0,$C5,$10            ; D6EB
room6_chaser1:
        .byte $01,$01,$00,$05            ; D6EF  방 6의 추격자 obj1
        .dbyt $5000,$5800                ; D6F3  x $50, y $58
        .byte $DC,$50                    ; D6F7
        .dbyt $E137                      ; D6F9  -> anim_actor5_right
        .byte $00,$01                    ; D6FB
        .dbyt $FFC0,$0000                ; D6FD
        .byte $50,$68,$D4,$50            ; D701
room6_chaser2:
        .byte $01,$01,$00,$05            ; D705  방 6의 추격자 obj2
        .dbyt $8800,$3000                ; D709  x $88, y $30
        .byte $DC,$50                    ; D70D
        .dbyt $E137                      ; D70F  -> anim_actor5_right
        .byte $00,$01                    ; D711
        .dbyt $0000,$FFC0                ; D713
        .byte $88,$40,$D4,$50            ; D717
room6_chaser3:
        .byte $01,$01,$00,$05            ; D71B  방 6의 추격자 obj3
        .dbyt $9800,$8000                ; D71F  x $98, y $80
        .byte $DC,$50                    ; D723
        .dbyt $E137                      ; D725  -> anim_actor5_right
        .byte $00,$01                    ; D727
        .dbyt $0040,$0000                ; D729
        .byte $98,$90,$D4,$50            ; D72D
room1_prop16:
        .byte $01,$00,$00,$00            ; D731  방 1의 고정 그림 obj16 (가운데 층 왼쪽 끝)
        .dbyt $2B00,$5800                ; D735  x $2B, y $58
        .byte $B0,$70                    ; D739
        .dbyt $0000                      ; D73B
        .byte $00,$00                    ; D73D
        .dbyt $0040,$0000                ; D73F
        .byte $3B,$58,$B1,$70            ; D743
room3_prop16:
        .byte $01,$00,$00,$00            ; D747  방 3의 고정 그림 obj16 (위층 오른쪽 끝)
        .dbyt $D500,$A000                ; D74B  x $D5, y $A0
        .byte $B0,$50                    ; D74F
        .dbyt $0000                      ; D751
        .byte $00,$00                    ; D753
        .dbyt $0040,$0000                ; D755
        .byte $C5,$A0,$B1,$50            ; D759
room0_prop16:
        .byte $01,$00,$00,$00            ; D75D  방 0의 고정 그림 obj16 (위쪽 벽 가운데)
        .dbyt $7800,$A800                ; D761  x $78, y $A8
        .byte $86,$70                    ; D765
        .dbyt $0000                      ; D767
        .byte $00,$00                    ; D769
        .dbyt $0040,$0000                ; D76B
        .byte $88,$A8,$86,$50            ; D76F

; 방 4의 고정 물체 5개. 한 줄 = 첫째 스프라이트 (x, y), 둘째 스프라이트 (x, y). $7921에서 읽는다.
room4_props:
        .byte $50,$68,$60,$68            ; D773  obj5
        .byte $A0,$68,$B0,$68            ; D777  obj6
        .byte $38,$38,$48,$38            ; D77B  obj7
        .byte $58,$38,$A8,$38            ; D77F  obj8
        .byte $B8,$38,$C8,$38            ; D783  obj14

; room4_props의 물체를 넣을 객체 칸(+$10 주소). $7928에서 읽는다.
room4_prop_objs:
        .dbyt $2D28                      ; D787  -> obj5_ix
        .dbyt $2D60                      ; D789  -> obj6_ix
        .dbyt $2D98                      ; D78B  -> obj7_ix
        .dbyt $2DD0                      ; D78D  -> obj8_ix
        .dbyt $2F20                      ; D78F  -> obj14_ix

; 방 0의 자리 9개(obj2-obj10)의 견본, 28바이트씩. load_class_students가 복사한다. $6D55(대기 화면)도 첫 항목을 쓴다.
; 앞의 24바이트는 +0부터 그대로, 뒤의 4바이트는 둘째 스프라이트의 x, y, 타일, 속성(+$2C부터).
; 셋째 묶음 12바이트: +$C 시간(자리마다 $10씩 달라 동작이 엇갈린다), 방향, x속도, y속도, +$12, +$13(미는 속도, 나중에 다시 정함), +$15 학생 모습(0, 1, 3), +$16, +$17
room0_seat_objs:
        .byte $01,$00,$00,$00            ; D791  1번 자리 (왼쪽 위)
        .dbyt $4C00,$6A00                ; D795
        .byte $CE,$70                    ; D799
        .dbyt $E09B                      ; D79B  -> anim_student_c
        .byte $08,$00,$00,$00,$00,$00,$00,$01,$80,$03,$01,$00 ; D79D
        .byte $4C,$7A,$C6,$70            ; D7A9
        .byte $01,$00,$00,$00            ; D7AD  2번 자리
        .dbyt $8000,$6A00                ; D7B1
        .byte $89,$70                    ; D7B5
        .dbyt $E08D                      ; D7B7  -> anim_student_b
        .byte $18,$00,$00,$00,$00,$00,$00,$01,$80,$00,$01,$00 ; D7B9
        .byte $80,$7A,$81,$70            ; D7C5
        .byte $01,$00,$00,$00            ; D7C9  3번 자리
        .dbyt $B400,$6A00                ; D7CD
        .byte $8C,$73                    ; D7D1
        .dbyt $E07F                      ; D7D3  -> anim_student_a
        .byte $28,$00,$00,$00,$00,$00,$00,$01,$80,$01,$01,$00 ; D7D5
        .byte $B4,$7A,$84,$73            ; D7E1
        .byte $01,$00,$00,$00            ; D7E5  4번 자리
        .dbyt $4800,$4200                ; D7E9
        .byte $89,$71                    ; D7ED
        .dbyt $E08D                      ; D7EF  -> anim_student_b
        .byte $38,$00,$00,$00,$00,$00,$00,$01,$80,$00,$01,$00 ; D7F1
        .byte $48,$52,$81,$71            ; D7FD
        .byte $01,$00,$00,$00            ; D801  5번 자리
        .dbyt $8000,$4200                ; D805
        .byte $8C,$72                    ; D809
        .dbyt $E07F                      ; D80B  -> anim_student_a
        .byte $48,$00,$00,$00,$00,$00,$00,$01,$80,$01,$01,$00 ; D80D
        .byte $80,$52,$84,$72            ; D819
        .byte $01,$00,$00,$00            ; D81D  6번 자리
        .dbyt $B800,$4200                ; D821
        .byte $89,$72                    ; D825
        .dbyt $E08D                      ; D827  -> anim_student_b
        .byte $58,$00,$00,$00,$00,$00,$00,$01,$80,$00,$01,$00 ; D829
        .byte $B8,$52,$81,$72            ; D835
        .byte $00,$00,$00,$00            ; D839  7번 자리: 비어 있음. 주인공이 앉는 자리
        .dbyt $0000,$0000                ; D83D
        .byte $00,$00                    ; D841
        .dbyt $E07F                      ; D843  -> anim_student_a
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$01,$01,$00 ; D845
        .byte $00,$00,$00,$00            ; D851
        .byte $01,$00,$00,$00            ; D855  8번 자리
        .dbyt $8000,$1A00                ; D859
        .byte $89,$70                    ; D85D
        .dbyt $E08D                      ; D85F  -> anim_student_b
        .byte $68,$00,$00,$00,$00,$00,$00,$01,$80,$00,$01,$00 ; D861
        .byte $80,$2A,$81,$70            ; D86D
        .byte $01,$00,$00,$00            ; D871  9번 자리 (오른쪽 아래)
        .dbyt $BC00,$1A00                ; D875
        .byte $CE,$70                    ; D879
        .dbyt $E09B                      ; D87B  -> anim_student_c
        .byte $78,$00,$00,$00,$00,$00,$00,$01,$80,$03,$01,$00 ; D87D
        .byte $BC,$2A,$C6,$70            ; D889

; 방 2의 객체 9개(obj3-obj11)의 견본, 28바이트씩. $78D1이 읽고 모양은 room0_seat_objs와 같다.
; +2 = 번호 1-9, +$C 시간이 4씩 달라 동작이 엇갈린다. +$12, +$13에는 처음 좌표가 한 번 더 들어 있다.
room2_objs:
        .byte $01,$00,$01,$00            ; D88D  1번 (왼쪽 위)
        .dbyt $4E00,$7200                ; D891
        .byte $08,$70                    ; D895
        .dbyt $E01D                      ; D897  -> anim_room2_sit
        .byte $00,$00,$00,$00,$00,$00,$4E,$72,$14,$05,$00,$00 ; D899
        .byte $4E,$82,$00,$70            ; D8A5
        .byte $01,$00,$02,$00            ; D8A9  2번
        .dbyt $8000,$7200                ; D8AD
        .byte $08,$70                    ; D8B1
        .dbyt $E01D                      ; D8B3  -> anim_room2_sit
        .byte $04,$02,$00,$00,$00,$00,$80,$72,$18,$00,$00,$00 ; D8B5
        .byte $80,$82,$00,$70            ; D8C1
        .byte $01,$00,$03,$00            ; D8C5  3번
        .dbyt $B500,$7200                ; D8C9
        .byte $08,$70                    ; D8CD
        .dbyt $E01D                      ; D8CF  -> anim_room2_sit
        .byte $08,$00,$00,$00,$00,$00,$B5,$72,$14,$00,$00,$00 ; D8D1
        .byte $B5,$82,$00,$70            ; D8DD
        .byte $01,$00,$04,$00            ; D8E1  4번
        .dbyt $4200,$4800                ; D8E5
        .byte $08,$70                    ; D8E9
        .dbyt $E01D                      ; D8EB  -> anim_room2_sit
        .byte $0C,$02,$00,$00,$00,$00,$42,$48,$18,$00,$00,$00 ; D8ED
        .byte $42,$58,$00,$70            ; D8F9
        .byte $01,$00,$05,$00            ; D8FD  5번
        .dbyt $8000,$4800                ; D901
        .byte $08,$70                    ; D905
        .dbyt $E01D                      ; D907  -> anim_room2_sit
        .byte $10,$00,$00,$00,$00,$00,$80,$48,$14,$00,$00,$00 ; D909
        .byte $80,$58,$00,$70            ; D915
        .byte $01,$00,$06,$00            ; D919  6번
        .dbyt $BC00,$4800                ; D91D
        .byte $08,$70                    ; D921
        .dbyt $E01D                      ; D923  -> anim_room2_sit
        .byte $14,$02,$00,$00,$00,$00,$BC,$48,$14,$05,$00,$00 ; D925
        .byte $BC,$58,$00,$70            ; D931
        .byte $01,$00,$07,$00            ; D935  7번
        .dbyt $3D00,$1F00                ; D939
        .byte $08,$70                    ; D93D
        .dbyt $E01D                      ; D93F  -> anim_room2_sit
        .byte $18,$00,$00,$00,$00,$00,$3D,$1F,$1A,$00,$00,$00 ; D941
        .byte $3D,$2F,$00,$70            ; D94D
        .byte $01,$00,$08,$00            ; D951  8번
        .dbyt $8800,$1F00                ; D955
        .byte $08,$70                    ; D959
        .dbyt $E01D                      ; D95B  -> anim_room2_sit
        .byte $1C,$02,$00,$00,$00,$00,$88,$1F,$1E,$00,$00,$00 ; D95D
        .byte $88,$2F,$00,$70            ; D969
        .byte $01,$00,$09,$00            ; D96D  9번 (오른쪽 아래)
        .dbyt $BC00,$1F00                ; D971
        .byte $08,$70                    ; D975
        .dbyt $E01D                      ; D977  -> anim_room2_sit
        .byte $20,$00,$00,$00,$00,$00,$BC,$1F,$12,$05,$00,$00 ; D979
        .byte $BC,$2F,$00,$70            ; D985

; 대기 화면 그림 1: 4x4 타일. draw_pic_a가 읽는다.
pic_a_tiles:
        .byte $6A,$77,$67,$57            ; D989
        .byte $7E,$78,$68,$58            ; D98D
        .byte $7F,$79,$69,$59            ; D991
        .byte $6A,$7A,$6B,$5A            ; D995

; 대기 화면 그림 2: 4x4 타일(같은 두 줄을 두 번). $7C18에서 읽는다.
pic_b_tiles:
        .byte $DF,$DE,$D5,$DC            ; D999
        .byte $E1,$DD,$F7,$F6            ; D99D
        .byte $DF,$DE,$D5,$DC            ; D9A1
        .byte $E1,$DD,$F7,$F6            ; D9A5

; 주인공 상태(+1)별 루틴. player_update가 X = 주인공+$10, B = 방향 입력으로 뛰어든다.
player_state_tbl:
        .dbyt $7D3C                      ; D9A9  -> move_by_pad  0 걷기
        .dbyt $7D1C                      ; D9AB  -> player_seated  1 자리 앞 / 앉음
        .dbyt $97BC                      ; D9AD  -> scene_dispatch  2 특별 연출 ($2BF8 단계로 진행)
        .dbyt $7D1C                      ; D9AF  -> player_seated  3 자리 앞 / 앉음 (1과 같음)
        .dbyt $9146                      ; D9B1  -> state_headbutt  4 버튼 2 동작
        .dbyt $864A                      ; D9B3  -> state_doorway  5 문 드나들기
        .dbyt $8929                      ; D9B5  -> state_knocked  6 ? 부딪혀 멈춘 동작
        .dbyt $871D                      ; D9B7  -> state_throwing  7 $31F4가 0이 될 때까지 멈춤
        .dbyt $957C                      ; D9B9  -> hip_bump  8 방 0의 학생 밀기

; 걷기 애니메이션 표의 목록. 색인 = 객체 +$27의 비트 5-7. set_walk_anim이 읽는다.
walk_anim_tbl:
        .dbyt $DD71                      ; D9BB  -> anim_player  0 주인공
        .dbyt $DEE7                      ; D9BD  -> anim_teacher  1 방 0의 추격자
        .dbyt $E0A9                      ; D9BF  -> anim_actor2  2 방 4의 obj9, 방 5의 추격자
        .dbyt $DE73                      ; D9C1  -> anim_actor3  3 방 1, 3, 4의 obj13
        .dbyt $DF99                      ; D9C3  -> anim_actor4  4 방 2의 추격자
        .dbyt $E12D                      ; D9C5  -> anim_actor5  5 방 6의 추격자

; 방향별 속도 루틴. set_dir_velocity가 읽는다.
dir_velocity_tbl:
        .dbyt $7E7F                      ; D9C7  -> velocity_right  0 오른쪽
        .dbyt $7EB5                      ; D9C9  -> velocity_down  1 아래
        .dbyt $7E8E                      ; D9CB  -> velocity_left  2 왼쪽
        .dbyt $7E98                      ; D9CD  -> velocity_up  3 위

; 속도 배율 16단계의 (n1, n2). 색인 = 객체 +$27의 비트 0-3. scale_dx, scale_dy가 읽는다.
speed_ratio_tbl:
        .byte $01,$00                    ; D9CF  0: 1/2 배
        .byte $02,$00                    ; D9D1  1: 3/4 배
        .byte $03,$01                    ; D9D3  2: 13/16 배
        .byte $03,$00                    ; D9D5  3: 7/8 배
        .byte $04,$00                    ; D9D7  4: 15/16 배
        .byte $00,$00                    ; D9D9  5: 1 배 (주인공의 기본 속도)
        .byte $04,$00                    ; D9DB  6: 17/16 배
        .byte $03,$00                    ; D9DD  7: 9/8 배
        .byte $03,$01                    ; D9DF  8: 19/16 배
        .byte $02,$00                    ; D9E1  9: 5/4 배
        .byte $02,$02                    ; D9E3  10: 21/16 배
        .byte $02,$01                    ; D9E5  11: 11/8 배
        .byte $01,$00                    ; D9E7  12: 3/2 배
        .byte $01,$03                    ; D9E9  13: 25/16 배
        .byte $01,$02                    ; D9EB  14: 13/8 배
        .byte $01,$01                    ; D9ED  15: 7/4 배

; 부딪힘 처리 루틴. 앞의 넷은 벽 한계 검사, 뒤의 넷은 가구에 막혔을 때의 되돌리기. resolve_block이 읽는다.
block_tbl:
        .dbyt $7F25                      ; D9EF  -> limit_right  오른쪽 벽
        .dbyt $7F54                      ; D9F1  -> limit_down  아래쪽 벽
        .dbyt $7FD1                      ; D9F3  -> limit_left  왼쪽 벽
        .dbyt $7F92                      ; D9F5  -> limit_up  위쪽 벽
        .dbyt $7F36                      ; D9F7  -> undo_right  오른쪽으로 가다 막힘
        .dbyt $7F71                      ; D9F9  -> undo_down  아래로 가다 막힘
        .dbyt $7FDE                      ; D9FB  -> undo_left  왼쪽으로 가다 막힘
        .dbyt $7FB0                      ; D9FD  -> undo_up  위로 가다 막힘

; 보통 방의 왼쪽 벽 x. 색인 = y / 8. 위로 갈수록 안쪽이다. 오른쪽 벽은 부호를 바꿔 쓴다.
; room_wall_index와 $8952, $AD52에서 읽는다.
left_wall_x:
        .byte $17,$17,$17,$18,$1A,$1B,$1D,$1F ; D9FF
        .byte $20,$22,$23,$25,$27,$28,$2A,$2B ; DA07
        .byte $2D,$2F,$30,$32,$33,$35,$37 ; DA0F

; 방 6의 왼쪽 벽 x. 벽이 더 안쪽에 있다. room_wall_index와 $AD5B에서 읽는다.
left_wall_x_room6:
        .byte $1F,$1F,$1F,$20,$22,$23,$25,$27 ; DA16
        .byte $29,$2B,$2C,$2E,$30,$32,$33,$34 ; DA1E
        .byte $37,$39,$3A,$3C,$3D,$3F,$41 ; DA26

; 방 1의 구간별 이동 루틴. 색인 = 객체의 +2. stairs_room1_move가 읽는다.
room1_segment_tbl:
        .dbyt $80B4                      ; DA2D  -> r1_mid_floor  0 가운데 층
        .dbyt $8117                      ; DA2F  -> r1_stair_top  1 층과 계단 사이의 세로 길
        .dbyt $816C                      ; DA31  -> r1_stairs_upper  2 위쪽 계단
        .dbyt $81C3                      ; DA33  -> r1_landing  3 층계참
        .dbyt $81FE                      ; DA35  -> r1_stairs_lower  4 아래쪽 계단
        .dbyt $8238                      ; DA37  -> r1_bottom_floor  5 아래층
        .dbyt $82B8                      ; DA39  -> r1_top_floor  6 위층

; 방 3의 구간별 이동 루틴. 색인 = 객체의 +2. stairs_room3_move가 읽는다.
room3_segment_tbl:
        .dbyt $836E                      ; DA3B  -> r3_top_floor  0 위층
        .dbyt $844F                      ; DA3D  -> r3_stair_top  1 층과 계단 사이의 세로 길
        .dbyt $84A2                      ; DA3F  -> r3_stairs_upper  2 위쪽 계단
        .dbyt $84FA                      ; DA41  -> path3_seg3  3 층계참
        .dbyt $8535                      ; DA43  -> path3_seg4  4 아래쪽 계단
        .dbyt $8570                      ; DA45  -> path3_seg5  5 가운데 층
        .dbyt $85F0                      ; DA47  -> path3_seg6  6 아래층

; 층의 한계 5바이트 묶음 여섯 개: 위쪽 줄 y, 아래쪽 줄 y, 계단으로 끊긴 x 범위(왼쪽, 오른쪽; 0 = 없음),
; 그 범위에서 위아래로 움직이지 못하는 줄의 y. 층의 이동 루틴과 추격자 판단($B48A-$B857)이 읽는다.
r3_top_limits:
        .byte $A4,$9A,$98,$E0,$A4        ; DA49  방 3 위층
r3_mid_limits:
        .byte $5A,$52,$8B,$D1,$52        ; DA4E  방 3 가운데 층
r3_bottom_limits:
        .byte $12,$0A,$00,$00,$12        ; DA53  방 3 아래층 (끊긴 곳 없음)
r1_mid_limits:
        .byte $5C,$52,$1F,$67,$5C        ; DA58  방 1 가운데 층
r1_bottom_limits:
        .byte $12,$0A,$30,$74,$0A        ; DA5D  방 1 아래층
r1_top_limits:
        .byte $A4,$9A,$00,$00,$A4        ; DA62  방 1 위층 (끊긴 곳 없음)

; 방 0의 자리 9개의 (x, y). 색인 = 자리 번호 - 1.
; $783F가 학생 객체의 +$20(x), +$21(y - 1)에, $8636이 의자(obj14)의 좌표에 쓴다.
seat_pos:
        .byte $4C,$6B                    ; DA67  1번 자리
        .byte $80,$6B                    ; DA69  2번 자리
        .byte $B4,$6B                    ; DA6B  3번 자리
        .byte $48,$43                    ; DA6D  4번 자리
        .byte $80,$43                    ; DA6F  5번 자리
        .byte $B8,$43                    ; DA71  6번 자리
        .byte $44,$1B                    ; DA73  7번 자리 (주인공의 자리)
        .byte $80,$1B                    ; DA75  8번 자리
        .byte $BC,$1B                    ; DA77  9번 자리

; 방 0에서 밀린 학생이 미끄러지는 이동량 목록 (x, y), 한 프레임에 한 항목. 둘째 바이트가 $FF면 끝.
; $9629가 +$1B에 주소를 넣고 $C801이 읽는다. 왼쪽으로 밀리면 x 부호를 바꾼다.
student_slide_path:
        .byte $03,$00                    ; DA79  6프레임 동안 3픽셀씩
        .byte $03,$00                    ; DA7B
        .byte $03,$00                    ; DA7D
        .byte $03,$00                    ; DA7F
        .byte $03,$00                    ; DA81
        .byte $03,$00                    ; DA83
        .byte $00,$00                    ; DA85  그 뒤 21프레임은 제자리
        .byte $00,$00                    ; DA87
        .byte $00,$00                    ; DA89
        .byte $00,$00                    ; DA8B
        .byte $00,$00                    ; DA8D
        .byte $00,$00                    ; DA8F
        .byte $00,$00                    ; DA91
        .byte $00,$00                    ; DA93
        .byte $00,$00                    ; DA95
        .byte $00,$00                    ; DA97
        .byte $00,$00                    ; DA99
        .byte $00,$00                    ; DA9B
        .byte $00,$00                    ; DA9D
        .byte $00,$00                    ; DA9F
        .byte $00,$00                    ; DAA1
        .byte $00,$00                    ; DAA3
        .byte $00,$00                    ; DAA5
        .byte $00,$00                    ; DAA7
        .byte $00,$00                    ; DAA9
        .byte $00,$00                    ; DAAB
        .byte $00,$00                    ; DAAD
        .byte $00,$FF                    ; DAAF  끝 표시
