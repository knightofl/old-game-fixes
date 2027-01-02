* bankB_enemy_anims2 - 시작 주소 $6696, 뱅크 B
* 배치형 적의 애니메이션 스크립트 2.

* 유형 $1B (E3BC)
sway_1b_anims
        FDB    sway_1b_anim             ; 6696  한 부분
sway_1b_anim
        FCB    $C8,$01                  ; 6698  속성, 스프라이트 둘째 바이트
sway_1b_anim_loop
        FCB    $10,$68,$10,$6C,$10,$70,$10,$6C ; 669A
        FCB    $00,$00                  ; 66A2  끝 기록
        FDB    sway_1b_anim_loop        ; 66A4

* 유형 $1A (E3E7)
dropper_1a_anims
        FDB    dropper_1a_anim          ; 66A6  한 부분
dropper_1a_anim
        FCB    $88,$02                  ; 66A8  속성, 스프라이트 둘째 바이트
        FCB    $00,$BC                  ; 66AA  바뀌지 않음

* 유형 $1F, 매달림(E434)
bouncer_1f_hang_anims
        FDB    bouncer_1f_hang_anim     ; 66AC  한 부분
bouncer_1f_hang_anim
        FCB    $88,$01                  ; 66AE  속성, 스프라이트 둘째 바이트
bouncer_1f_hang_anim_loop
        FCB    $08,$F8,$08,$FC          ; 66B0
        FCB    $00,$00                  ; 66B4  끝 기록
        FDB    bouncer_1f_hang_anim_loop ; 66B6

* 유형 $1F, 구름(E463)
bouncer_1f_roll_anims
        FDB    bouncer_1f_roll_anim     ; 66B8  한 부분
bouncer_1f_roll_anim
        FCB    $C8,$00                  ; 66BA  속성, 스프라이트 둘째 바이트
bouncer_1f_roll_anim_loop
        FCB    $04,$20,$04,$24,$04,$28,$04,$2C ; 66BC
        FCB    $00,$00                  ; 66C4  끝 기록
        FDB    bouncer_1f_roll_anim_loop ; 66C6

* 유형 $2E (E7D4)
homing_2e_anims
        FDB    homing_2e_anim           ; 66C8  한 부분
homing_2e_anim
        FCB    $80,$01                  ; 66CA  속성, 스프라이트 둘째 바이트
homing_2e_anim_loop
        FCB    $04,$42,$04,$4C,$04,$4D,$04,$4E ; 66CC
        FCB    $04,$4F,$04,$7E,$04,$7F,$04,$C0 ; 66D4
        FCB    $04,$C1,$04,$C2,$04,$C3,$04,$D4 ; 66DC
        FCB    $00,$00                  ; 66E4  끝 기록
        FDB    homing_2e_anim_loop      ; 66E6

* 유형 $2E, 따라감(E857)
homing_2e_fast_anims
        FDB    homing_2e_fast_anim      ; 66E8  한 부분
homing_2e_fast_anim
        FCB    $80,$01                  ; 66EA  속성, 스프라이트 둘째 바이트
homing_2e_fast_anim_loop
        FCB    $02,$42,$02,$4D,$02,$4E,$02,$7E ; 66EC
        FCB    $02,$7F,$02,$C1,$02,$C2,$02,$D4 ; 66F4
        FCB    $00,$00                  ; 66FC  끝 기록
        FDB    homing_2e_fast_anim_loop ; 66FE

* 유형 $40 (E7BC)
homing_40_anims
        FDB    homing_40_anim           ; 6700  한 부분
homing_40_anim
        FCB    $80,$01                  ; 6702  속성, 스프라이트 둘째 바이트
        FCB    $08,$DA,$08,$D9,$08,$D8,$08,$D7 ; 6704
        FCB    $08,$D6                  ; 670C
homing_40_anim_step5
        FCB    $08,$D5,$08,$D6,$08,$D7,$08,$D8 ; 670E
        FCB    $08,$D7,$08,$D6          ; 6716
        FCB    $00,$00                  ; 671A  끝 기록
        FDB    homing_40_anim_step5     ; 671C

* 유형 $40, 따라감(E860)
homing_40_fast_anims
        FDB    homing_40_fast_anim      ; 671E  한 부분
homing_40_fast_anim
        FCB    $80,$01                  ; 6720  속성, 스프라이트 둘째 바이트
homing_40_fast_anim_loop
        FCB    $04,$D5,$04,$D6,$04,$D7,$04,$D8 ; 6722
        FCB    $04,$D7,$04,$D6          ; 672A
        FCB    $00,$00                  ; 672E  끝 기록
        FDB    homing_40_fast_anim_loop ; 6730

* 유형 $30-$33 (E908). 인덱스: 유형 - $30
emitter_anims
        FDB    emitter_anim_0           ; 6732  유형 30
        FDB    emitter_anim_0           ; 6734  유형 31
        FDB    emitter_anim_0           ; 6736  유형 32
        FDB    emitter_anim_0           ; 6738  유형 33
emitter_anim_0
        FCB    $C0,$02                  ; 673A  속성, 스프라이트 둘째 바이트
emitter_anim_0_loop
        FCB    $06,$C4,$06,$C5,$06,$C6,$06,$C7 ; 673C
        FCB    $06,$C8,$06,$C9          ; 6744
        FCB    $00,$00                  ; 6748  끝 기록
        FDB    emitter_anim_0_loop      ; 674A

* 유형 $3D-$3F, 정지한 두 부분(E9EE)
press_3d_anims
        FDB    press_3d_anim_0          ; 674C  부분 0
        FDB    press_3d_anim_1          ; 674E  부분 1
press_3d_anim_0
        FCB    $80,$00                  ; 6750  속성, 스프라이트 둘째 바이트
        FCB    $00,$8E                  ; 6752  바뀌지 않음
press_3d_anim_1
        FCB    $80,$00                  ; 6754  속성, 스프라이트 둘째 바이트
        FCB    $00,$8F                  ; 6756  바뀌지 않음

* 유형 $3A, 네 부분으로 된 보스(EA2C)
boss_3a_anims
        FDB    boss_3a_anim_0           ; 6758  부분 0
        FDB    boss_3a_anim_1           ; 675A  부분 1
        FDB    boss_3a_anim_2           ; 675C  부분 2
        FDB    boss_3a_anim_3           ; 675E  부분 3
boss_3a_anim_0
        FCB    $C8,$03                  ; 6760  속성, 스프라이트 둘째 바이트
boss_3a_anim_0_loop
        FCB    $01,$90                  ; 6762
        FCB    $00,$01                  ; 6764  끝 기록: 이벤트 01
        FDB    boss_3a_anim_0_part2     ; 6766
boss_3a_anim_0_part2
        FCB    $01,$A0                  ; 6768
        FCB    $00,$01                  ; 676A  끝 기록: 이벤트 01
        FDB    boss_3a_anim_0_loop      ; 676C
boss_3a_anim_1
        FCB    $C8,$03                  ; 676E  속성, 스프라이트 둘째 바이트
boss_3a_anim_1_loop
        FCB    $01,$98,$01,$A8          ; 6770
        FCB    $00,$00                  ; 6774  끝 기록
        FDB    boss_3a_anim_1_loop      ; 6776
boss_3a_anim_2
        FCB    $C8,$03                  ; 6778  속성, 스프라이트 둘째 바이트
boss_3a_anim_2_loop
        FCB    $01,$94,$01,$A4          ; 677A
        FCB    $00,$00                  ; 677E  끝 기록
        FDB    boss_3a_anim_2_loop      ; 6780
boss_3a_anim_3
        FCB    $C8,$03                  ; 6782  속성, 스프라이트 둘째 바이트
boss_3a_anim_3_loop
        FCB    $01,$9C,$01,$AC          ; 6784
        FCB    $00,$00                  ; 6788  끝 기록
        FDB    boss_3a_anim_3_loop      ; 678A

* 유형 $34, 네 부분으로 된 보스(ED92)
boss_34_anims
        FDB    boss_34_anim_0           ; 678C  부분 0
        FDB    boss_34_anim_1           ; 678E  부분 1
        FDB    boss_34_anim_2           ; 6790  부분 2
        FDB    boss_34_anim_3           ; 6792  부분 3
boss_34_anim_0
        FCB    $C8,$03                  ; 6794  속성, 스프라이트 둘째 바이트
boss_34_anim_0_loop
        FCB    $01,$6C                  ; 6796
        FCB    $00,$01                  ; 6798  끝 기록: 이벤트 01
        FDB    boss_34_anim_0_part2     ; 679A
boss_34_anim_0_part2
        FCB    $01,$80                  ; 679C
        FCB    $00,$01                  ; 679E  끝 기록: 이벤트 01
        FDB    boss_34_anim_0_loop      ; 67A0
boss_34_anim_1
        FCB    $C8,$03                  ; 67A2  속성, 스프라이트 둘째 바이트
boss_34_anim_1_loop
        FCB    $01,$74                  ; 67A4
        FCB    $00,$00                  ; 67A6  끝 기록
        FDB    boss_34_anim_1_part2     ; 67A8
boss_34_anim_1_part2
        FCB    $01,$88                  ; 67AA
        FCB    $00,$00                  ; 67AC  끝 기록
        FDB    boss_34_anim_1_loop      ; 67AE
boss_34_anim_2
        FCB    $C8,$03                  ; 67B0  속성, 스프라이트 둘째 바이트
boss_34_anim_2_loop
        FCB    $01,$70                  ; 67B2
        FCB    $00,$00                  ; 67B4  끝 기록
        FDB    boss_34_anim_2_part2     ; 67B6
boss_34_anim_2_part2
        FCB    $01,$84                  ; 67B8
        FCB    $00,$00                  ; 67BA  끝 기록
        FDB    boss_34_anim_2_loop      ; 67BC
boss_34_anim_3
        FCB    $C8,$03                  ; 67BE  속성, 스프라이트 둘째 바이트
boss_34_anim_3_loop
        FCB    $01,$78                  ; 67C0
        FCB    $00,$00                  ; 67C2  끝 기록
        FDB    boss_34_anim_3_part2     ; 67C4
boss_34_anim_3_part2
        FCB    $01,$8C                  ; 67C6
        FCB    $00,$00                  ; 67C8  끝 기록
        FDB    boss_34_anim_3_loop      ; 67CA

* 유형 $2D, 보스(E60F)
boss_2d_anims
        FDB    boss_2d_anim             ; 67CC  한 부분
boss_2d_anim
        FCB    $88,$01                  ; 67CE  속성, 스프라이트 둘째 바이트
        FCB    $30,$A0                  ; 67D0
        FCB    $00,$60,$03,$C8          ; 67D2  끝 기록: 코드 바이트 03, 속성 C8
        FDB    boss_2d_anim_part2       ; 67D6
boss_2d_anim_part2
        FCB    $0E,$F4,$0E,$F0,$0E,$EC,$0E,$E0 ; 67D8
        FCB    $00,$01                  ; 67E0  끝 기록: 이벤트 01
        FDB    boss_2d_hit_anim_part2   ; 67E2
boss_2d_hit_anim_part2
        FCB    $08,$E0,$08,$E4,$08,$E8,$08,$E4 ; 67E4
        FCB    $00,$00                  ; 67EC  끝 기록
        FDB    boss_2d_hit_anim_part2   ; 67EE

* 유형 $2D이 맞음(E694)
boss_2d_hit_anims
        FDB    boss_2d_hit_anim         ; 67F0  한 부분
boss_2d_hit_anim
        FCB    $C8,$03                  ; 67F2  속성, 스프라이트 둘째 바이트
        FCB    $04,$D0,$04,$D4,$04,$D8,$08,$DC ; 67F4
        FCB    $04,$D8,$04,$D4,$04,$D0,$04,$D4 ; 67FC
        FCB    $04,$D8,$08,$DC,$04,$D8,$04,$D4 ; 6804
        FCB    $04,$D0                  ; 680C
        FCB    $00,$00                  ; 680E  끝 기록
        FDB    boss_2d_hit_anim_part2   ; 6810

* 유형 $2D, 손상됨(E69A)
boss_2d_damaged_anims
        FDB    boss_2d_damaged_anim     ; 6812  한 부분
boss_2d_damaged_anim
        FCB    $C8,$03                  ; 6814  속성, 스프라이트 둘째 바이트
boss_2d_damaged_anim_loop
        FCB    $06,$D0,$06,$D4,$06,$D8,$06,$DC ; 6816
        FCB    $06,$D8,$06,$D4          ; 681E
        FCB    $00,$00                  ; 6822  끝 기록
        FDB    boss_2d_damaged_anim_loop ; 6824

* 무기 아이템, 유형 $24, 나타난 뒤 구르는 스크립트로 이어짐(D749). 인덱스: 변형 +$16
item24_appear_anims
        FDB    item24_appear_anim_0     ; 6826  변형 0
        FDB    item24_appear_anim_1     ; 6828  변형 1
        FDB    item24_appear_anim_2     ; 682A  변형 2
        FDB    item24_appear_anim_3     ; 682C  변형 3
        FDB    item24_appear_anim_4     ; 682E  변형 4
        FDB    item24_appear_anim_5     ; 6830  변형 5

* 무기 아이템, 유형 7(D66E)과 바닥에 놓인 유형 $24 (D75D). 인덱스: 변형 +$16
item_tumble_anims
        FDB    item_tumble_anim_0       ; 6832  변형 0
        FDB    item_tumble_anim_1       ; 6834  변형 1
        FDB    item_tumble_anim_2       ; 6836  변형 2
        FDB    item_tumble_anim_3       ; 6838  변형 3
        FDB    item_tumble_anim_4       ; 683A  변형 4
        FDB    item_tumble_anim_5       ; 683C  변형 5
item24_appear_anim_0
        FCB    $88,$03                  ; 683E  속성, 스프라이트 둘째 바이트
        FCB    $06,$B0,$06,$B4,$06,$B8,$06,$BC ; 6840
        FCB    $00,$20,$48              ; 6848  끝 기록: 속성 48
        FDB    item_tumble_anim_0_loop  ; 684B
item_tumble_anim_0
        FCB    $48,$03                  ; 684D  속성, 스프라이트 둘째 바이트
item_tumble_anim_0_loop
        FCB    $03,$30,$03,$34,$03,$38,$03,$3C ; 684F
        FCB    $00,$20,$78              ; 6857  끝 기록: 속성 78
        FDB    item_tumble_anim_0_part2 ; 685A
item_tumble_anim_0_part2
        FCB    $03,$30,$03,$34,$03,$38,$03,$3C ; 685C
        FCB    $00,$20,$48              ; 6864  끝 기록: 속성 48
        FDB    item_tumble_anim_0_loop  ; 6867
item24_appear_anim_1
        FCB    $88,$03                  ; 6869  속성, 스프라이트 둘째 바이트
        FCB    $06,$B0,$06,$B4,$06,$B8,$06,$BC ; 686B
        FCB    $00,$00                  ; 6873  끝 기록
        FDB    item_tumble_anim_1_loop  ; 6875
item_tumble_anim_1
        FCB    $88,$03                  ; 6877  속성, 스프라이트 둘째 바이트
item_tumble_anim_1_loop
        FCB    $03,$D0,$03,$D4,$03,$D8,$03,$DC ; 6879
        FCB    $00,$20,$B8              ; 6881  끝 기록: 속성 B8
        FDB    item_tumble_anim_1_part2 ; 6884
item_tumble_anim_1_part2
        FCB    $03,$D0,$03,$D4,$03,$D8,$03,$DC ; 6886
        FCB    $00,$20,$88              ; 688E  끝 기록: 속성 88
        FDB    item_tumble_anim_1_loop  ; 6891
item24_appear_anim_2
        FCB    $88,$03                  ; 6893  속성, 스프라이트 둘째 바이트
        FCB    $06,$B0,$06,$B4,$06,$B8,$06,$BC ; 6895
        FCB    $00,$00                  ; 689D  끝 기록
        FDB    item_tumble_anim_2_loop  ; 689F
item_tumble_anim_2
        FCB    $88,$03                  ; 68A1  속성, 스프라이트 둘째 바이트
item_tumble_anim_2_loop
        FCB    $03,$C0,$03,$C4,$03,$C8,$03,$CC ; 68A3
        FCB    $00,$20,$B8              ; 68AB  끝 기록: 속성 B8
        FDB    item_tumble_anim_2_part2 ; 68AE
item_tumble_anim_2_part2
        FCB    $03,$C0,$03,$C4,$03,$C8,$03,$CC ; 68B0
        FCB    $00,$20,$88              ; 68B8  끝 기록: 속성 88
        FDB    item_tumble_anim_2_loop  ; 68BB
item24_appear_anim_3
        FCB    $88,$03                  ; 68BD  속성, 스프라이트 둘째 바이트
        FCB    $06,$B0,$06,$B4,$06,$B8,$06,$BC ; 68BF
        FCB    $00,$20,$48              ; 68C7  끝 기록: 속성 48
        FDB    item_tumble_anim_3_loop  ; 68CA
item_tumble_anim_3
        FCB    $48,$03                  ; 68CC  속성, 스프라이트 둘째 바이트
item_tumble_anim_3_loop
        FCB    $03,$00,$03,$04,$03,$08,$03,$0C ; 68CE
        FCB    $00,$20,$78              ; 68D6  끝 기록: 속성 78
        FDB    item_tumble_anim_3_part2 ; 68D9
item_tumble_anim_3_part2
        FCB    $03,$00,$03,$04,$03,$08,$03,$0C ; 68DB
        FCB    $00,$20,$48              ; 68E3  끝 기록: 속성 48
        FDB    item_tumble_anim_3_loop  ; 68E6
item24_appear_anim_4
        FCB    $88,$03                  ; 68E8  속성, 스프라이트 둘째 바이트
        FCB    $06,$B0,$06,$B4,$06,$B8,$06,$BC ; 68EA
        FCB    $00,$20,$48              ; 68F2  끝 기록: 속성 48
        FDB    item_tumble_anim_4_loop  ; 68F5
item_tumble_anim_4
        FCB    $48,$03                  ; 68F7  속성, 스프라이트 둘째 바이트
item_tumble_anim_4_loop
        FCB    $03,$10,$03,$14,$03,$18,$03,$1C ; 68F9
        FCB    $00,$20,$78              ; 6901  끝 기록: 속성 78
        FDB    item_tumble_anim_4_part2 ; 6904
item_tumble_anim_4_part2
        FCB    $03,$10,$03,$14,$03,$18,$03,$1C ; 6906
        FCB    $00,$20,$48              ; 690E  끝 기록: 속성 48
        FDB    item_tumble_anim_4_loop  ; 6911
item24_appear_anim_5
        FCB    $88,$03                  ; 6913  속성, 스프라이트 둘째 바이트
        FCB    $06,$B0,$06,$B4,$06,$B8,$06,$BC ; 6915
        FCB    $00,$20,$48              ; 691D  끝 기록: 속성 48
        FDB    item_tumble_anim_5_loop  ; 6920
item_tumble_anim_5
        FCB    $48,$03                  ; 6922  속성, 스프라이트 둘째 바이트
item_tumble_anim_5_loop
        FCB    $03,$20,$03,$24,$03,$28,$03,$2C ; 6924
        FCB    $00,$20,$78              ; 692C  끝 기록: 속성 78
        FDB    item_tumble_anim_5_part2 ; 692F
item_tumble_anim_5_part2
        FCB    $03,$20,$03,$24,$03,$28,$03,$2C ; 6931
        FCB    $00,$20,$48              ; 6939  끝 기록: 속성 48
        FDB    item_tumble_anim_5_loop  ; 693C

* 유형 0 (D5AD)
flyer_00_anims
        FDB    flyer_00_anim            ; 693E  한 부분
flyer_00_anim
        FCB    $48,$02                  ; 6940  속성, 스프라이트 둘째 바이트
flyer_00_anim_loop
        FCB    $08,$F0,$08,$F4          ; 6942
        FCB    $00,$00                  ; 6946  끝 기록
        FDB    flyer_00_anim_loop       ; 6948

* 유형 $19, 정지한 두 부분(D7A5)
platform_19_anims
        FDB    platform_19_anim_0       ; 694A  부분 0
        FDB    platform_19_anim_1       ; 694C  부분 1
platform_19_anim_0
        FCB    $C8,$01                  ; 694E  속성, 스프라이트 둘째 바이트
        FCB    $00,$C4                  ; 6950  바뀌지 않음
platform_19_anim_1
        FCB    $C8,$01                  ; 6952  속성, 스프라이트 둘째 바이트
        FCB    $00,$C0                  ; 6954  바뀌지 않음

* 유형 $16 (D7E7)
loop16_anims
        FDB    loop16_anim              ; 6956  한 부분
loop16_anim
        FCB    $88,$01                  ; 6958  속성, 스프라이트 둘째 바이트
        FCB    $01,$A0                  ; 695A
        FCB    $00,$20,$C8              ; 695C  끝 기록: 속성 C8
        FDB    loop16_anim_part2        ; 695F
loop16_anim_part2
        FCB    $08,$D0,$08,$DC,$08,$E8,$08,$DC ; 6961
        FCB    $00,$00                  ; 6969  끝 기록
        FDB    loop16_anim_part2        ; 696B

* 유형 $2A (D7E2)
loop2a_anims
        FDB    loop2a_anim              ; 696D  한 부분
loop2a_anim
        FCB    $88,$01                  ; 696F  속성, 스프라이트 둘째 바이트
        FCB    $01,$A0                  ; 6971
        FCB    $00,$20,$C8              ; 6973  끝 기록: 속성 C8
        FDB    loop2a_anim_part2        ; 6976
loop2a_anim_part2
        FCB    $08,$D4,$08,$E0,$08,$EC,$08,$E0 ; 6978
        FCB    $00,$00                  ; 6980  끝 기록
        FDB    loop2a_anim_part2        ; 6982

* 유형 $2B (D7DD)
loop2b_anims
        FDB    loop2b_anim              ; 6984  한 부분
loop2b_anim
        FCB    $88,$01                  ; 6986  속성, 스프라이트 둘째 바이트
        FCB    $01,$A0                  ; 6988
        FCB    $00,$20,$C8              ; 698A  끝 기록: 속성 C8
        FDB    loop2b_anim_part2        ; 698D
loop2b_anim_part2
        FCB    $08,$D8,$08,$E4,$08,$F0,$08,$E4 ; 698F
        FCB    $00,$00                  ; 6997  끝 기록
        FDB    loop2b_anim_part2        ; 6999

* 유형 $17 (D833)
mover17_anims
        FDB    mover17_anim             ; 699B  한 부분
mover17_anim
        FCB    $88,$01                  ; 699D  속성, 스프라이트 둘째 바이트
        FCB    $01,$A0                  ; 699F
        FCB    $00,$20,$C8              ; 69A1  끝 기록: 속성 C8
        FDB    mover17_anim_part2       ; 69A4
mover17_anim_part2
        FCB    $04,$D4,$04,$E0,$04,$EC  ; 69A6
        FCB    $00,$01                  ; 69AC  끝 기록: 이벤트 01
        FDB    mover17_anim_part3       ; 69AE
mover17_anim_part3
        FCB    $04,$F4,$04,$F8,$04,$FC,$04,$F8 ; 69B0
        FCB    $00,$00                  ; 69B8  끝 기록
        FDB    mover17_anim_part3       ; 69BA

* 유형 $18 (D95F); 끝 기록 없는 지속 시간 FF, 그만큼 오래 진행되는 일은 없음
core18_anims
        FDB    core18_anim              ; 69BC  한 부분
core18_anim
        FCB    $C8,$01                  ; 69BE  속성, 스프라이트 둘째 바이트
        FCB    $FF,$78                  ; 69C0

* 유형 $12, 거듭해서 나타남(DB73)
after_blast_12_anims
        FDB    after_blast_12_anim      ; 69C2  한 부분
after_blast_12_anim
        FCB    $88,$01                  ; 69C4  속성, 스프라이트 둘째 바이트
        FCB    $10,$A0                  ; 69C6
        FCB    $00,$40,$03              ; 69C8  끝 기록: 코드 바이트 03
        FDB    after_blast_12_anim_part2 ; 69CB
after_blast_12_anim_part2
        FCB    $08,$20,$08,$24,$08,$28,$08,$2C ; 69CD
        FCB    $08,$30,$08,$34,$08,$38,$08,$3C ; 69D5
        FCB    $00,$40,$01              ; 69DD  끝 기록: 코드 바이트 01
        FDB    after_blast_12_anim_part3 ; 69E0
after_blast_12_anim_part3
        FCB    $10,$A0                  ; 69E2
        FCB    $00,$40,$03              ; 69E4  끝 기록: 코드 바이트 03
        FDB    after_blast_12_anim_part2 ; 69E7

* 포 유형 $13, 반동(DD75)
gun_13_anims
        FDB    gun_13_anim_0            ; 69E9  부분 0
        FDB    gun_13_anim_1            ; 69EB  부분 1
gun_13_anim_0
        FCB    $C8,$00                  ; 69ED  속성, 스프라이트 둘째 바이트
gun_13_anim_0_loop
        FCB    $01,$40,$03,$44,$03,$48,$03,$4C ; 69EF
        FCB    $03,$50                  ; 69F7
        FCB    $00,$01                  ; 69F9  끝 기록: 이벤트 01
        FDB    gun_13_anim_0_loop       ; 69FB
gun_13_anim_1
        FCB    $86,$01                  ; 69FD  속성, 스프라이트 둘째 바이트
        FCB    $00,$A0                  ; 69FF  바뀌지 않음

* 포 유형 $14 (DDB8)
gun_14_anims
        FDB    gun_14_anim              ; 6A01  한 부분
gun_14_anim
        FCB    $C8,$00                  ; 6A03  속성, 스프라이트 둘째 바이트
gun_14_anim_loop
        FCB    $01,$54,$03,$58,$03,$5C,$03,$60 ; 6A05
        FCB    $03,$64                  ; 6A0D
        FCB    $00,$01                  ; 6A0F  끝 기록: 이벤트 01
        FDB    gun_14_anim_loop         ; 6A11

* 유형 $1E, 손상 정도마다 한 단계(DDD2)
target_1e_anims
        FDB    target_1e_anim           ; 6A13  한 부분
target_1e_anim
        FCB    $48,$02                  ; 6A15  속성, 스프라이트 둘째 바이트
        FCB    $01,$14,$01,$18,$FF,$1C  ; 6A17
target_1e_anim_end
        FCB    $00,$00                  ; 6A1D  끝 기록: 여기서 멈춤
        FDB    target_1e_anim_end       ; 6A1F

* 포 유형 $1D, 168 프레임 뒤에 나타남(DE1E)
gun_1d_appear_anims
        FDB    gun_1d_appear_anim       ; 6A21  한 부분
gun_1d_appear_anim
        FCB    $88,$02                  ; 6A23  속성, 스프라이트 둘째 바이트
        FCB    $A8,$58,$08,$5C,$08,$60,$08,$64 ; 6A25
        FCB    $00,$61,$00,$C8          ; 6A2D  끝 기록: 코드 바이트 00, 속성 C8, 이벤트 01
        FDB    gun_1d_recoil_anim_part2 ; 6A31
gun_1d_recoil_anim_part2
        FCB    $08,$BC,$08,$C0          ; 6A33
        FCB    $00,$00                  ; 6A37  끝 기록
        FDB    gun_1d_recoil_anim_part2 ; 6A39

* 포 유형 $1D, 반동(DE43)
gun_1d_recoil_anims
        FDB    gun_1d_recoil_anim       ; 6A3B  한 부분
gun_1d_recoil_anim
        FCB    $C8,$00                  ; 6A3D  속성, 스프라이트 둘째 바이트
        FCB    $02,$A8,$02,$AC,$03,$B0,$02,$AC ; 6A3F
        FCB    $02,$A8                  ; 6A47
        FCB    $00,$80                  ; 6A49  끝 기록: 이벤트: 끝남
        FDB    gun_1d_recoil_anim_part2 ; 6A4B

* 유형 $10 나타남(DE65)
target_10_appear_anims
        FDB    target_10_appear_anim    ; 6A4D  한 부분
target_10_appear_anim
        FCB    $C8,$01                  ; 6A4F  속성, 스프라이트 둘째 바이트
        FCB    $A8,$B8,$08,$BC,$08,$C8,$08,$CC ; 6A51
        FCB    $00,$61,$03,$88          ; 6A59  끝 기록: 코드 바이트 03, 속성 88, 이벤트 01
        FDB    target_10_appear_anim_part2 ; 6A5D
target_10_appear_anim_part2
        FCB    $08,$F0,$08,$F4,$08,$E4,$08,$F4 ; 6A5F
        FCB    $00,$00                  ; 6A67  끝 기록
        FDB    target_10_appear_anim_part2 ; 6A69

* 유형 $10, 다음 손상 정도(DE81)
target_10_level1_anims
        FDB    target_10_level1_anim    ; 6A6B  한 부분
target_10_level1_anim
        FCB    $88,$03                  ; 6A6D  속성, 스프라이트 둘째 바이트
target_10_level1_anim_loop
        FCB    $06,$E8,$06,$EC,$06,$E4,$06,$EC ; 6A6F
        FCB    $00,$00                  ; 6A77  끝 기록
        FDB    target_10_level1_anim_loop ; 6A79

* 유형 $10, 마지막 정도(DE88)
target_10_level2_anims
        FDB    target_10_level2_anim    ; 6A7B  한 부분
target_10_level2_anim
        FCB    $88,$03                  ; 6A7D  속성, 스프라이트 둘째 바이트
target_10_level2_anim_loop
        FCB    $04,$DC,$04,$E0,$04,$E4,$04,$E0 ; 6A7F
        FCB    $00,$00                  ; 6A87  끝 기록
        FDB    target_10_level2_anim_loop ; 6A89

* 유형 $11 나타남(DEBD)
target_11_appear_anims
        FDB    target_11_appear_anim    ; 6A8B  한 부분
target_11_appear_anim
        FCB    $C8,$00                  ; 6A8D  속성, 스프라이트 둘째 바이트
        FCB    $C0,$24,$06,$28,$06,$2C,$06,$30 ; 6A8F
        FCB    $06,$88,$06,$8C,$06,$90,$06,$94 ; 6A97
        FCB    $06,$98                  ; 6A9F
        FCB    $00,$01                  ; 6AA1  끝 기록: 이벤트 01
        FDB    target_11_hit_anim_part2 ; 6AA3
target_11_hit_anim_part2
        FCB    $08,$B4,$08,$98,$08,$B8,$08,$98 ; 6AA5
        FCB    $00,$00                  ; 6AAD  끝 기록
        FDB    target_11_hit_anim_part2 ; 6AAF

* 유형 $11 이 맞은 뒤 계속함(DEF9)
target_11_hit_anims
        FDB    target_11_hit_anim       ; 6AB1  한 부분
target_11_hit_anim
        FCB    $C8,$00                  ; 6AB3  속성, 스프라이트 둘째 바이트
        FCB    $04,$98,$04,$9C,$04,$98,$04,$9C ; 6AB5
        FCB    $04,$98                  ; 6ABD
        FCB    $00,$00                  ; 6ABF  끝 기록
        FDB    target_11_hit_anim_part2 ; 6AC1

* 내구력이 4 남은 유형 $11 (DEFF)
target_11_weak_anims
        FDB    target_11_weak_anim      ; 6AC3  한 부분
target_11_weak_anim
        FCB    $C8,$00                  ; 6AC5  속성, 스프라이트 둘째 바이트
target_11_weak_anim_loop
        FCB    $06,$98,$06,$9C,$06,$A0,$06,$A4 ; 6AC7
        FCB    $06,$A0,$06,$9C          ; 6ACF
        FCB    $00,$00                  ; 6AD3  끝 기록
        FDB    target_11_weak_anim_loop ; 6AD5

* 유형 $27, 모든 상태에 스크립트 하나; 이벤트로 나뉜다(DF1B)
burst_27_anims
        FDB    burst_27_anim            ; 6AD7  한 부분
burst_27_anim
        FCB    $88,$01                  ; 6AD9  속성, 스프라이트 둘째 바이트
        FCB    $80,$A0                  ; 6ADB
        FCB    $00,$21,$C8              ; 6ADD  끝 기록: 속성 C8, 이벤트 01
        FDB    burst_27_anim_part2      ; 6AE0
burst_27_anim_part2
        FCB    $06,$48,$06,$4C,$06,$50,$06,$54 ; 6AE2
        FCB    $06,$58                  ; 6AEA
        FCB    $00,$01                  ; 6AEC  끝 기록: 이벤트 01
        FDB    burst_27_anim_part3      ; 6AEE
burst_27_anim_part3
        FCB    $01,$5C,$0A,$60          ; 6AF0
        FCB    $00,$01                  ; 6AF4  끝 기록: 이벤트 01
        FDB    burst_27_anim_part4      ; 6AF6
burst_27_anim_part4
        FCB    $06,$5C,$06,$58,$06,$54,$06,$50 ; 6AF8
        FCB    $06,$4C                  ; 6B00
        FCB    $00,$01                  ; 6B02  끝 기록: 이벤트 01
        FDB    burst_27_anim_part2      ; 6B04

* 유형 $28, 두 부분(E06F)
burst_28_anims
        FDB    burst_28_anim_0          ; 6B06  부분 0
        FDB    burst_28_anim_1          ; 6B08  부분 1
burst_28_anim_0
        FCB    $C8,$01                  ; 6B0A  속성, 스프라이트 둘째 바이트
burst_28_anim_0_loop
        FCB    $04,$84,$04,$84,$04,$84,$04,$94 ; 6B0C
        FCB    $04,$9C,$04,$A4,$04,$A8  ; 6B14
        FCB    $00,$01                  ; 6B1A  끝 기록: 이벤트 01
        FDB    burst_28_anim_0_part2    ; 6B1C
burst_28_anim_0_part2
        FCB    $01,$AC,$09,$B4          ; 6B1E
        FCB    $00,$01                  ; 6B22  끝 기록: 이벤트 01
        FDB    burst_28_anim_0_part3    ; 6B24
burst_28_anim_0_part3
        FCB    $04,$AC,$04,$A8,$04,$A4,$04,$9C ; 6B26
        FCB    $04,$94,$04,$84,$04,$84  ; 6B2E
        FCB    $00,$01                  ; 6B34  끝 기록: 이벤트 01
        FDB    burst_28_anim_0_loop     ; 6B36
burst_28_anim_1
        FCB    $C8,$01                  ; 6B38  속성, 스프라이트 둘째 바이트
burst_28_anim_1_loop
        FCB    $04,$80,$04,$88,$04,$8C,$04,$90 ; 6B3A
        FCB    $04,$98,$04,$A0,$04,$A0  ; 6B42
        FCB    $00,$00                  ; 6B48  끝 기록
        FDB    burst_28_anim_1_part2    ; 6B4A
burst_28_anim_1_part2
        FCB    $01,$A0,$09,$B0          ; 6B4C
        FCB    $00,$00                  ; 6B50  끝 기록
        FDB    burst_28_anim_1_part3    ; 6B52
burst_28_anim_1_part3
        FCB    $04,$A0,$04,$A0,$04,$A0,$04,$98 ; 6B54
        FCB    $04,$90,$04,$8C,$04,$88  ; 6B5C
        FCB    $00,$00                  ; 6B62  끝 기록
        FDB    burst_28_anim_1_loop     ; 6B64

* 유형 $25 (E0B2)
target_25_anims
        FDB    target_25_anim           ; 6B66  한 부분
target_25_anim
        FCB    $88,$01                  ; 6B68  속성, 스프라이트 둘째 바이트
        FCB    $80,$A0                  ; 6B6A
        FCB    $00,$21,$C8              ; 6B6C  끝 기록: 속성 C8, 이벤트 01
        FDB    target_25_anim_part2     ; 6B6F
target_25_anim_part2
        FCB    $08,$64,$08,$00,$08,$04,$08,$08 ; 6B71
        FCB    $08,$0C                  ; 6B79
target_25_hit_anim_part2
        FCB    $FF,$10                  ; 6B7B
        FCB    $00,$00                  ; 6B7D  끝 기록
        FDB    target_25_hit_anim_part2 ; 6B7F

* 유형 $25이 맞음(E12F)
target_25_hit_anims
        FDB    target_25_hit_anim       ; 6B81  한 부분
target_25_hit_anim
        FCB    $C8,$01                  ; 6B83  속성, 스프라이트 둘째 바이트
        FCB    $08,$14                  ; 6B85
        FCB    $00,$00                  ; 6B87  끝 기록
        FDB    target_25_hit_anim_part2 ; 6B89

* 유형 $25, 손상됨(E135)
target_25_damaged_anims
        FDB    target_25_damaged_anim   ; 6B8B  한 부분
target_25_damaged_anim
        FCB    $C8,$01                  ; 6B8D  속성, 스프라이트 둘째 바이트
target_25_damaged_anim_loop
        FCB    $FF,$14                  ; 6B8F
        FCB    $00,$00                  ; 6B91  끝 기록
        FDB    target_25_damaged_anim_loop ; 6B93

* 유형 $15, 보스(E15F)
boss_15_anims
        FDB    boss_15_anim             ; 6B95  한 부분
boss_15_anim
        FCB    $88,$01                  ; 6B97  속성, 스프라이트 둘째 바이트
        FCB    $30,$A0                  ; 6B99
        FCB    $00,$20,$C8              ; 6B9B  끝 기록: 속성 C8
        FDB    boss_15_anim_part2       ; 6B9E
boss_15_anim_part2
        FCB    $0E,$18,$0E,$1C,$0E,$20,$0E,$24 ; 6BA0
        FCB    $00,$01                  ; 6BA8  끝 기록: 이벤트 01
        FDB    boss_15_hit_anim_part2   ; 6BAA
boss_15_hit_anim_part2
        FCB    $08,$28,$08,$2C,$08,$30,$08,$2C ; 6BAC
        FCB    $00,$00                  ; 6BB4  끝 기록
        FDB    boss_15_hit_anim_part2   ; 6BB6

* 유형 $15이 맞음(E1C1)
boss_15_hit_anims
        FDB    boss_15_hit_anim         ; 6BB8  한 부분
boss_15_hit_anim
        FCB    $C8,$01                  ; 6BBA  속성, 스프라이트 둘째 바이트
        FCB    $04,$34,$04,$38,$04,$3C,$08,$40 ; 6BBC
        FCB    $04,$3C,$04,$38,$04,$34,$04,$38 ; 6BC4
        FCB    $04,$3C,$08,$40,$04,$3C,$04,$38 ; 6BCC
        FCB    $04,$34                  ; 6BD4
        FCB    $00,$00                  ; 6BD6  끝 기록
        FDB    boss_15_hit_anim_part2   ; 6BD8

* 유형 $15, 손상됨(E1C7)
boss_15_damaged_anims
        FDB    boss_15_damaged_anim     ; 6BDA  한 부분
boss_15_damaged_anim
        FCB    $C8,$01                  ; 6BDC  속성, 스프라이트 둘째 바이트
boss_15_damaged_anim_loop
        FCB    $06,$34,$06,$38,$06,$3C,$06,$40 ; 6BDE
        FCB    $06,$3C,$06,$38          ; 6BE6
        FCB    $00,$00                  ; 6BEA  끝 기록
        FDB    boss_15_damaged_anim_loop ; 6BEC

* 유형 $26, 던져진 물체(E28C)
thrown_26_anims
        FDB    thrown_26_anim           ; 6BEE  한 부분
thrown_26_anim
        FCB    $C8,$00                  ; 6BF0  속성, 스프라이트 둘째 바이트
        FCB    $06,$30,$06,$34,$06,$38,$06,$3C ; 6BF2
thrown_26_anim_step4
        FCB    $02,$40,$02,$44,$02,$48,$02,$4C ; 6BFA
        FCB    $00,$00                  ; 6C02  끝 기록
        FDB    thrown_26_anim_step4     ; 6C04

* 유형 $22, $23, 승강기, 정지 그림 하나(E313 E32A)
lift_anims
        FDB    lift_anim                ; 6C06  한 부분
lift_anim
        FCB    $C8,$01                  ; 6C08  속성, 스프라이트 둘째 바이트
        FCB    $00,$74                  ; 6C0A  바뀌지 않음

* 기지 카운트다운의 숫자, 유형 $29 (CC4E). 인덱스: 숫자
digit_anims
        FDB    digit_anim_0             ; 6C0C  0번째 자리
        FDB    digit_anim_1             ; 6C0E  1번째 자리
        FDB    digit_anim_2             ; 6C10  2번째 자리
        FDB    digit_anim_3             ; 6C12  3번째 자리
        FDB    digit_anim_4             ; 6C14  4번째 자리
        FDB    digit_anim_5             ; 6C16  5번째 자리
        FDB    digit_anim_6             ; 6C18  6번째 자리
        FDB    digit_anim_7             ; 6C1A  7번째 자리
        FDB    digit_anim_8             ; 6C1C  8번째 자리
        FDB    digit_anim_9             ; 6C1E  9번째 자리
digit_anim_0
        FCB    $80,$03                  ; 6C20  속성, 스프라이트 둘째 바이트
digit_anim_0_loop
        FCB    $30,$FB                  ; 6C22
        FCB    $00,$40,$00              ; 6C24  끝 기록: 코드 바이트 00
        FDB    digit_anim_0_part2       ; 6C27
digit_anim_0_part2
        FCB    $0D,$1F                  ; 6C29
        FCB    $00,$40,$03              ; 6C2B  끝 기록: 코드 바이트 03
        FDB    digit_anim_0_loop        ; 6C2E
digit_anim_1
        FCB    $80,$03                  ; 6C30  속성, 스프라이트 둘째 바이트
digit_anim_1_loop
        FCB    $30,$F2                  ; 6C32
        FCB    $00,$40,$00              ; 6C34  끝 기록: 코드 바이트 00
        FDB    digit_anim_1_part2       ; 6C37
digit_anim_1_part2
        FCB    $0D,$1F                  ; 6C39
        FCB    $00,$40,$03              ; 6C3B  끝 기록: 코드 바이트 03
        FDB    digit_anim_1_loop        ; 6C3E
digit_anim_2
        FCB    $80,$03                  ; 6C40  속성, 스프라이트 둘째 바이트
digit_anim_2_loop
        FCB    $30,$F3                  ; 6C42
        FCB    $00,$40,$00              ; 6C44  끝 기록: 코드 바이트 00
        FDB    digit_anim_2_part2       ; 6C47
digit_anim_2_part2
        FCB    $0D,$1F                  ; 6C49
        FCB    $00,$40,$03              ; 6C4B  끝 기록: 코드 바이트 03
        FDB    digit_anim_2_loop        ; 6C4E
digit_anim_3
        FCB    $80,$03                  ; 6C50  속성, 스프라이트 둘째 바이트
digit_anim_3_loop
        FCB    $30,$F4                  ; 6C52
        FCB    $00,$40,$00              ; 6C54  끝 기록: 코드 바이트 00
        FDB    digit_anim_3_part2       ; 6C57
digit_anim_3_part2
        FCB    $0D,$1F                  ; 6C59
        FCB    $00,$40,$03              ; 6C5B  끝 기록: 코드 바이트 03
        FDB    digit_anim_3_loop        ; 6C5E
digit_anim_4
        FCB    $80,$03                  ; 6C60  속성, 스프라이트 둘째 바이트
digit_anim_4_loop
        FCB    $30,$F5                  ; 6C62
        FCB    $00,$40,$00              ; 6C64  끝 기록: 코드 바이트 00
        FDB    digit_anim_4_part2       ; 6C67
digit_anim_4_part2
        FCB    $0D,$1F                  ; 6C69
        FCB    $00,$40,$03              ; 6C6B  끝 기록: 코드 바이트 03
        FDB    digit_anim_4_loop        ; 6C6E
digit_anim_5
        FCB    $80,$03                  ; 6C70  속성, 스프라이트 둘째 바이트
digit_anim_5_loop
        FCB    $30,$F6                  ; 6C72
        FCB    $00,$40,$00              ; 6C74  끝 기록: 코드 바이트 00
        FDB    digit_anim_5_part2       ; 6C77
digit_anim_5_part2
        FCB    $0D,$1F                  ; 6C79
        FCB    $00,$40,$03              ; 6C7B  끝 기록: 코드 바이트 03
        FDB    digit_anim_5_loop        ; 6C7E
digit_anim_6
        FCB    $80,$03                  ; 6C80  속성, 스프라이트 둘째 바이트
digit_anim_6_loop
        FCB    $30,$F7                  ; 6C82
        FCB    $00,$40,$00              ; 6C84  끝 기록: 코드 바이트 00
        FDB    digit_anim_6_part2       ; 6C87
digit_anim_6_part2
        FCB    $0D,$1F                  ; 6C89
        FCB    $00,$40,$03              ; 6C8B  끝 기록: 코드 바이트 03
        FDB    digit_anim_6_loop        ; 6C8E
digit_anim_7
        FCB    $80,$03                  ; 6C90  속성, 스프라이트 둘째 바이트
digit_anim_7_loop
        FCB    $30,$F8                  ; 6C92
        FCB    $00,$40,$00              ; 6C94  끝 기록: 코드 바이트 00
        FDB    digit_anim_7_part2       ; 6C97
digit_anim_7_part2
        FCB    $0D,$1F                  ; 6C99
        FCB    $00,$40,$03              ; 6C9B  끝 기록: 코드 바이트 03
        FDB    digit_anim_7_loop        ; 6C9E
digit_anim_8
        FCB    $80,$03                  ; 6CA0  속성, 스프라이트 둘째 바이트
digit_anim_8_loop
        FCB    $30,$F9                  ; 6CA2
        FCB    $00,$40,$00              ; 6CA4  끝 기록: 코드 바이트 00
        FDB    digit_anim_8_part2       ; 6CA7
digit_anim_8_part2
        FCB    $0D,$1F                  ; 6CA9
        FCB    $00,$40,$03              ; 6CAB  끝 기록: 코드 바이트 03
        FDB    digit_anim_8_loop        ; 6CAE
digit_anim_9
        FCB    $80,$03                  ; 6CB0  속성, 스프라이트 둘째 바이트
digit_anim_9_loop
        FCB    $30,$FA                  ; 6CB2
        FCB    $00,$40,$00              ; 6CB4  끝 기록: 코드 바이트 00
        FDB    digit_anim_9_part2       ; 6CB7
digit_anim_9_part2
        FCB    $0D,$1F                  ; 6CB9
        FCB    $00,$40,$03              ; 6CBB  끝 기록: 코드 바이트 03
        FDB    digit_anim_9_loop        ; 6CBE

* 적 탄 유형 7, 여섯 조각(eshot7_init, E984). 인덱스: 조각 +6, 이어서 방향 -3
eshot7_by_piece
        FDB    eshot7_first_anims       ; 6CC0  조각 0
        FDB    eshot7_middle_anims      ; 6CC2  조각 1
        FDB    eshot7_middle_anims      ; 6CC4  조각 2
        FDB    eshot7_middle_anims      ; 6CC6  조각 3
        FDB    eshot7_middle_anims      ; 6CC8  조각 4
        FDB    eshot7_last_anims        ; 6CCA  조각 5
eshot7_first_anims
        FDB    eshot7_first_anim_0      ; 6CCC  방향 0
        FDB    eshot7_first_anim_1      ; 6CCE  방향 1
        FDB    eshot7_first_anim_2      ; 6CD0  방향 2
        FDB    eshot7_first_anim_3      ; 6CD2  방향 3
eshot7_first_anim_0
        FCB    $50,$02                  ; 6CD4  속성, 스프라이트 둘째 바이트
eshot7_first_anim_0_loop
        FCB    $08,$09,$06,$0C,$FF,$0F  ; 6CD6
        FCB    $00,$00                  ; 6CDC  끝 기록
        FDB    eshot7_first_anim_0_loop ; 6CDE
eshot7_first_anim_1
        FCB    $40,$02                  ; 6CE0  속성, 스프라이트 둘째 바이트
eshot7_first_anim_1_loop
        FCB    $08,$09,$06,$0C,$FF,$0F  ; 6CE2
        FCB    $00,$00                  ; 6CE8  끝 기록
        FDB    eshot7_first_anim_1_loop ; 6CEA
eshot7_first_anim_2
        FCB    $40,$02                  ; 6CEC  속성, 스프라이트 둘째 바이트
eshot7_first_anim_2_loop
        FCB    $08,$00,$06,$03,$FF,$06  ; 6CEE
        FCB    $00,$00                  ; 6CF4  끝 기록
        FDB    eshot7_first_anim_2_loop ; 6CF6
eshot7_first_anim_3
        FCB    $60,$02                  ; 6CF8  속성, 스프라이트 둘째 바이트
eshot7_first_anim_3_loop
        FCB    $08,$00,$06,$03,$FF,$06  ; 6CFA
        FCB    $00,$00                  ; 6D00  끝 기록
        FDB    eshot7_first_anim_3_loop ; 6D02
eshot7_middle_anims
        FDB    eshot7_middle_anim_0     ; 6D04  방향 0
        FDB    eshot7_middle_anim_1     ; 6D06  방향 1
        FDB    eshot7_middle_anim_2     ; 6D08  방향 2
        FDB    eshot7_middle_anim_3     ; 6D0A  방향 3
eshot7_middle_anim_0
        FCB    $50,$02                  ; 6D0C  속성, 스프라이트 둘째 바이트
eshot7_middle_anim_0_loop
        FCB    $08,$0A,$06,$0D,$FF,$10  ; 6D0E
        FCB    $00,$00                  ; 6D14  끝 기록
        FDB    eshot7_middle_anim_0_loop ; 6D16
eshot7_middle_anim_1
        FCB    $40,$02                  ; 6D18  속성, 스프라이트 둘째 바이트
eshot7_middle_anim_1_loop
        FCB    $08,$0A,$06,$0D,$FF,$10  ; 6D1A
        FCB    $00,$00                  ; 6D20  끝 기록
        FDB    eshot7_middle_anim_1_loop ; 6D22
eshot7_middle_anim_2
        FCB    $40,$02                  ; 6D24  속성, 스프라이트 둘째 바이트
eshot7_middle_anim_2_loop
        FCB    $08,$01,$06,$04,$FF,$07  ; 6D26
        FCB    $00,$00                  ; 6D2C  끝 기록
        FDB    eshot7_middle_anim_2_loop ; 6D2E
eshot7_middle_anim_3
        FCB    $60,$02                  ; 6D30  속성, 스프라이트 둘째 바이트
eshot7_middle_anim_3_loop
        FCB    $08,$01,$06,$04,$FF,$07  ; 6D32
        FCB    $00,$00                  ; 6D38  끝 기록
        FDB    eshot7_middle_anim_3_loop ; 6D3A
eshot7_last_anims
        FDB    eshot7_last_anim_0       ; 6D3C  방향 0
        FDB    eshot7_last_anim_1       ; 6D3E  방향 1
        FDB    eshot7_last_anim_2       ; 6D40  방향 2
        FDB    eshot7_last_anim_3       ; 6D42  방향 3
eshot7_last_anim_0
        FCB    $50,$02                  ; 6D44  속성, 스프라이트 둘째 바이트
eshot7_last_anim_0_loop
        FCB    $08,$0B,$06,$0E,$FF,$11  ; 6D46
        FCB    $00,$00                  ; 6D4C  끝 기록
        FDB    eshot7_last_anim_0_loop  ; 6D4E
eshot7_last_anim_1
        FCB    $40,$02                  ; 6D50  속성, 스프라이트 둘째 바이트
eshot7_last_anim_1_loop
        FCB    $08,$0B,$06,$0E,$FF,$11  ; 6D52
        FCB    $00,$00                  ; 6D58  끝 기록
        FDB    eshot7_last_anim_1_loop  ; 6D5A
eshot7_last_anim_2
        FCB    $40,$02                  ; 6D5C  속성, 스프라이트 둘째 바이트
eshot7_last_anim_2_loop
        FCB    $08,$02,$06,$05,$FF,$08  ; 6D5E
        FCB    $00,$00                  ; 6D64  끝 기록
        FDB    eshot7_last_anim_2_loop  ; 6D66
eshot7_last_anim_3
        FCB    $60,$02                  ; 6D68  속성, 스프라이트 둘째 바이트
eshot7_last_anim_3_loop
        FCB    $08,$02,$06,$05,$FF,$08  ; 6D6A
        FCB    $00,$00                  ; 6D70  끝 기록
        FDB    eshot7_last_anim_3_loop  ; 6D72

* 유형 $20, 여섯 부분(E4D9)
car_20_anims
        FDB    car_20_anim_0            ; 6D74  부분 0
        FDB    car_20_anim_1            ; 6D76  부분 1
        FDB    car_20_anim_2            ; 6D78  부분 2
        FDB    car_20_anim_3            ; 6D7A  부분 3
        FDB    car_20_anim_4            ; 6D7C  부분 4
        FDB    car_20_anim_5            ; 6D7E  부분 5
car_20_anim_0
        FCB    $C8,$02                  ; 6D80  속성, 스프라이트 둘째 바이트
        FCB    $00,$D8                  ; 6D82  바뀌지 않음
car_20_anim_1
        FCB    $C8,$02                  ; 6D84  속성, 스프라이트 둘째 바이트
        FCB    $00,$E0                  ; 6D86  바뀌지 않음
car_20_anim_3
        FCB    $C8,$02                  ; 6D88  속성, 스프라이트 둘째 바이트
car_20_anim_3_loop
        FCB    $04,$DC,$04,$F8          ; 6D8A
        FCB    $00,$00                  ; 6D8E  끝 기록
        FDB    car_20_anim_3_loop       ; 6D90
car_20_anim_4
        FCB    $C8,$02                  ; 6D92  속성, 스프라이트 둘째 바이트
car_20_anim_4_loop
        FCB    $04,$E4,$04,$FC          ; 6D94
        FCB    $00,$00                  ; 6D98  끝 기록
        FDB    car_20_anim_4_loop       ; 6D9A
car_20_anim_5
        FCB    $C8,$02                  ; 6D9C  속성, 스프라이트 둘째 바이트
        FCB    $00,$EC                  ; 6D9E  바뀌지 않음

* 차의 포, 유형 $20 (E557; 한 부분에만 시작). 인덱스: 방향 - $0A
car_gun_anims
        FDB    car_gun_anim_0           ; 6DA0  방향 A
        FDB    car_gun_anim_1           ; 6DA2  방향 B
        FDB    car_20_anim_2            ; 6DA4  방향 C
car_gun_anim_0
        FCB    $C8,$02                  ; 6DA6  속성, 스프라이트 둘째 바이트
car_gun_anim_0_loop
        FCB    $FF,$F4                  ; 6DA8
car_gun_anim_0_end
        FCB    $00,$00                  ; 6DAA  끝 기록: 여기서 멈춤
        FDB    car_gun_anim_0_end       ; 6DAC
car_gun_anim_1
        FCB    $C8,$02                  ; 6DAE  속성, 스프라이트 둘째 바이트
car_gun_anim_1_loop
        FCB    $FF,$F0                  ; 6DB0
car_gun_anim_1_end
        FCB    $00,$00                  ; 6DB2  끝 기록: 여기서 멈춤
        FDB    car_gun_anim_1_end       ; 6DB4
car_20_anim_2
        FCB    $C8,$02                  ; 6DB6  속성, 스프라이트 둘째 바이트
car_20_anim_2_loop
        FCB    $FF,$E8                  ; 6DB8
car_20_anim_2_end
        FCB    $00,$00                  ; 6DBA  끝 기록: 여기서 멈춤
        FDB    car_20_anim_2_end        ; 6DBC

* 같은 것, 반동 있음(E571)
car_gun_recoil_anims
        FDB    car_gun_recoil_anim_0    ; 6DBE  방향 A
        FDB    car_gun_recoil_anim_1    ; 6DC0  방향 B
        FDB    car_gun_recoil_anim_2    ; 6DC2  방향 C
car_gun_recoil_anim_0
        FCB    $C8,$02                  ; 6DC4  속성, 스프라이트 둘째 바이트
        FCB    $04,$F4                  ; 6DC6
        FCB    $00,$00                  ; 6DC8  끝 기록
        FDB    car_gun_anim_0_loop      ; 6DCA
car_gun_recoil_anim_1
        FCB    $C8,$02                  ; 6DCC  속성, 스프라이트 둘째 바이트
        FCB    $04,$F0                  ; 6DCE
        FCB    $00,$00                  ; 6DD0  끝 기록
        FDB    car_gun_anim_1_loop      ; 6DD2
car_gun_recoil_anim_2
        FCB    $C8,$02                  ; 6DD4  속성, 스프라이트 둘째 바이트
        FCB    $04,$E8                  ; 6DD6
        FCB    $00,$00                  ; 6DD8  끝 기록
        FDB    car_20_anim_2_loop       ; 6DDA

* 유형 $36 (EBD4)
egg_36_anims
        FDB    egg_36_anim              ; 6DDC  한 부분
egg_36_anim
        FCB    $48,$02                  ; 6DDE  속성, 스프라이트 둘째 바이트
        FCB    $10,$40,$0E,$44,$0C,$48,$0A,$4C ; 6DE0
        FCB    $08,$50                  ; 6DE8
        FCB    $00,$01                  ; 6DEA  끝 기록: 이벤트 01
        FDB    egg_37_anim_part2        ; 6DEC
egg_37_anim_part2
        FCB    $01,$50                  ; 6DEE
        FCB    $00,$01                  ; 6DF0  끝 기록: 이벤트 01
        FDB    egg_37_anim_part3        ; 6DF2
egg_37_anim_part3
        FCB    $01,$54                  ; 6DF4
        FCB    $00,$01                  ; 6DF6  끝 기록: 이벤트 01
        FDB    egg_37_anim_part4        ; 6DF8
egg_37_anim_part4
        FCB    $01,$50                  ; 6DFA
        FCB    $00,$01                  ; 6DFC  끝 기록: 이벤트 01
        FDB    egg_37_anim_part5        ; 6DFE
egg_37_anim_part5
        FCB    $01,$54                  ; 6E00
        FCB    $00,$01                  ; 6E02  끝 기록: 이벤트 01
        FDB    egg_37_anim_part6        ; 6E04
egg_37_anim_part6
        FCB    $01,$50                  ; 6E06
        FCB    $00,$01                  ; 6E08  끝 기록: 이벤트 01
        FDB    egg_37_anim_part7        ; 6E0A
egg_37_anim_part7
        FCB    $01,$54                  ; 6E0C
        FCB    $00,$80                  ; 6E0E  끝 기록: 이벤트: 끝남
        FDB    egg_37_anim_part2        ; 6E10

* 유형 $37, 유형 $36 의 스크립트로 합류(EC78)
egg_37_anims
        FDB    egg_37_anim              ; 6E12  한 부분
egg_37_anim
        FCB    $58,$02                  ; 6E14  속성, 스프라이트 둘째 바이트
        FCB    $10,$40,$0E,$44,$0C,$48,$0A,$4C ; 6E16
        FCB    $08,$50                  ; 6E1E
        FCB    $00,$01                  ; 6E20  끝 기록: 이벤트 01
        FDB    egg_37_anim_part2        ; 6E22

* 유형 $38, 바닥에서(EC92)
creature_38_run_anims
        FDB    creature_38_run_anim     ; 6E24  한 부분
creature_38_run_anim
        FCB    $C8,$03                  ; 6E26  속성, 스프라이트 둘째 바이트
        FCB    $1C,$20,$08,$24,$08,$28  ; 6E28
creature_38_run_anim_step3
        FCB    $03,$00,$03,$04,$03,$08,$03,$0C ; 6E2E
        FCB    $03,$10,$03,$14          ; 6E36
        FCB    $00,$00                  ; 6E3A  끝 기록
        FDB    creature_38_run_anim_step3 ; 6E3C

* 유형 $38 도약(ED0B)
creature_38_leap_anims
        FDB    creature_38_leap_anim    ; 6E3E  한 부분
creature_38_leap_anim
        FCB    $C8,$03                  ; 6E40  속성, 스프라이트 둘째 바이트
        FCB    $06,$00,$06,$18,$FF,$1C  ; 6E42
creature_38_leap_anim_end
        FCB    $00,$00                  ; 6E48  끝 기록: 여기서 멈춤
        FDB    creature_38_leap_anim_end ; 6E4A

* 유형 $38, 천장에서, 뒤집힘(ED4F)
creature_38_ceiling_anims
        FDB    creature_38_ceiling_anim ; 6E4C  한 부분
creature_38_ceiling_anim
        FCB    $D8,$03                  ; 6E4E  속성, 스프라이트 둘째 바이트
        FCB    $08,$28                  ; 6E50
        FCB    $00,$00                  ; 6E52  끝 기록
        FDB    creature_39_ceiling_anim_step3 ; 6E54

* 유형 $39, 천장에서(F980)
creature_39_ceiling_anims
        FDB    creature_39_ceiling_anim ; 6E56  한 부분
creature_39_ceiling_anim
        FCB    $D8,$03                  ; 6E58  속성, 스프라이트 둘째 바이트
        FCB    $1C,$20,$08,$24,$08,$28  ; 6E5A
creature_39_ceiling_anim_step3
        FCB    $03,$00,$03,$04,$03,$08,$03,$0C ; 6E60
        FCB    $03,$10,$03,$14          ; 6E68
        FCB    $00,$00                  ; 6E6C  끝 기록
        FDB    creature_39_ceiling_anim_step3 ; 6E6E

* 유형 $39, 아래로 도약(F9C6)
creature_39_leap_anims
        FDB    creature_39_leap_anim    ; 6E70  한 부분
creature_39_leap_anim
        FCB    $D8,$03                  ; 6E72  속성, 스프라이트 둘째 바이트
        FCB    $06,$00,$06,$18,$FF,$1C  ; 6E74
creature_39_leap_anim_end
        FCB    $00,$00                  ; 6E7A  끝 기록: 여기서 멈춤
        FDB    creature_39_leap_anim_end ; 6E7C

* 유형 $39, 바닥에서(F9E5)
creature_39_floor_anims
        FDB    creature_39_floor_anim   ; 6E7E  한 부분
creature_39_floor_anim
        FCB    $C8,$03                  ; 6E80  속성, 스프라이트 둘째 바이트
        FCB    $08,$28                  ; 6E82
        FCB    $00,$00                  ; 6E84  끝 기록
        FDB    creature_38_run_anim_step3 ; 6E86

* 유형 $35 (EEE8). 인덱스: 방향 -3 & $0E, 그래서 짝수 항목만 쓰인다; 마지막 포인터는 코드를 가리킨다
flyer_35_anims
        FDB    flyer_35_anim_0          ; 6E88  방향 0
        FDB    flyer_35_anim_1          ; 6E8A  방향 1, 선택되지 않음
        FDB    flyer_35_anim_1          ; 6E8C  방향 2
        FDB    flyer_35_anim_3          ; 6E8E  방향 3, 선택되지 않음
        FDB    flyer_35_anim_3          ; 6E90  방향 4
        FDB    flyer_35_anim_5          ; 6E92  방향 5, 선택되지 않음
        FDB    flyer_35_anim_5          ; 6E94  방향 6
        FDB    flyer_35_anim_7          ; 6E96  방향 7, 선택되지 않음
        FDB    flyer_35_anim_7          ; 6E98  방향 8
        FDB    flyer_35_anim_9          ; 6E9A  방향 9, 선택되지 않음
        FDB    flyer_35_anim_9          ; 6E9C  방향 A
        FDB    flyer_35_anim_11         ; 6E9E  방향 B, 선택되지 않음
        FDB    flyer_35_anim_11         ; 6EA0  방향 C
        FDB    flyer_35_anim_13         ; 6EA2  방향 D, 선택되지 않음
        FDB    flyer_35_anim_13         ; 6EA4  방향 E
        FDB    en_in_range              ; 6EA6  방향 F, 선택되지 않음
flyer_35_anim_0
        FCB    $C8,$03                  ; 6EA8  속성, 스프라이트 둘째 바이트
flyer_35_anim_0_loop
        FCB    $01,$44                  ; 6EAA
        FCB    $00,$01                  ; 6EAC  끝 기록: 이벤트 01
        FDB    flyer_35_anim_0_part2    ; 6EAE
flyer_35_anim_0_part2
        FCB    $01,$64                  ; 6EB0
        FCB    $00,$01                  ; 6EB2  끝 기록: 이벤트 01
        FDB    flyer_35_anim_0_loop     ; 6EB4
flyer_35_anim_1
        FCB    $C8,$03                  ; 6EB6  속성, 스프라이트 둘째 바이트
flyer_35_anim_1_loop
        FCB    $01,$40                  ; 6EB8
        FCB    $00,$01                  ; 6EBA  끝 기록: 이벤트 01
        FDB    flyer_35_anim_1_part2    ; 6EBC
flyer_35_anim_1_part2
        FCB    $01,$60                  ; 6EBE
        FCB    $00,$01                  ; 6EC0  끝 기록: 이벤트 01
        FDB    flyer_35_anim_1_loop     ; 6EC2
flyer_35_anim_3
        FCB    $C8,$03                  ; 6EC4  속성, 스프라이트 둘째 바이트
flyer_35_anim_3_loop
        FCB    $01,$3C                  ; 6EC6
        FCB    $00,$01                  ; 6EC8  끝 기록: 이벤트 01
        FDB    flyer_35_anim_3_part2    ; 6ECA
flyer_35_anim_3_part2
        FCB    $01,$5C                  ; 6ECC
        FCB    $00,$01                  ; 6ECE  끝 기록: 이벤트 01
        FDB    flyer_35_anim_3_loop     ; 6ED0
flyer_35_anim_5
        FCB    $C8,$03                  ; 6ED2  속성, 스프라이트 둘째 바이트
flyer_35_anim_5_loop
        FCB    $01,$38                  ; 6ED4
        FCB    $00,$01                  ; 6ED6  끝 기록: 이벤트 01
        FDB    flyer_35_anim_5_part2    ; 6ED8
flyer_35_anim_5_part2
        FCB    $01,$58                  ; 6EDA
        FCB    $00,$01                  ; 6EDC  끝 기록: 이벤트 01
        FDB    flyer_35_anim_5_loop     ; 6EDE
flyer_35_anim_7
        FCB    $C8,$03                  ; 6EE0  속성, 스프라이트 둘째 바이트
flyer_35_anim_7_loop
        FCB    $01,$34                  ; 6EE2
        FCB    $00,$01                  ; 6EE4  끝 기록: 이벤트 01
        FDB    flyer_35_anim_7_part2    ; 6EE6
flyer_35_anim_7_part2
        FCB    $01,$54                  ; 6EE8
        FCB    $00,$01                  ; 6EEA  끝 기록: 이벤트 01
        FDB    flyer_35_anim_7_loop     ; 6EEC
flyer_35_anim_9
        FCB    $C8,$03                  ; 6EEE  속성, 스프라이트 둘째 바이트
flyer_35_anim_9_loop
        FCB    $01,$30                  ; 6EF0
        FCB    $00,$01                  ; 6EF2  끝 기록: 이벤트 01
        FDB    flyer_35_anim_9_part2    ; 6EF4
flyer_35_anim_9_part2
        FCB    $01,$50                  ; 6EF6
        FCB    $00,$01                  ; 6EF8  끝 기록: 이벤트 01
        FDB    flyer_35_anim_9_loop     ; 6EFA
flyer_35_anim_11
        FCB    $C8,$03                  ; 6EFC  속성, 스프라이트 둘째 바이트
flyer_35_anim_11_loop
        FCB    $01,$2C                  ; 6EFE
        FCB    $00,$01                  ; 6F00  끝 기록: 이벤트 01
        FDB    flyer_35_anim_11_part2   ; 6F02
flyer_35_anim_11_part2
        FCB    $01,$4C                  ; 6F04
        FCB    $00,$01                  ; 6F06  끝 기록: 이벤트 01
        FDB    flyer_35_anim_11_loop    ; 6F08
flyer_35_anim_13
        FCB    $C8,$03                  ; 6F0A  속성, 스프라이트 둘째 바이트
flyer_35_anim_13_loop
        FCB    $01,$48                  ; 6F0C
        FCB    $00,$01                  ; 6F0E  끝 기록: 이벤트 01
        FDB    flyer_35_anim_13_part2   ; 6F10
flyer_35_anim_13_part2
        FCB    $01,$68                  ; 6F12
        FCB    $00,$01                  ; 6F14  끝 기록: 이벤트 01
        FDB    flyer_35_anim_13_loop    ; 6F16
