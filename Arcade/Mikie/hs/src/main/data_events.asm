* data_events.asm - $E074 부터

* ---- heart_objs_4a: 방 4 첫 회에 하트를 가진 객체 6개
* 방 4의 객체 검사($9305), 하트 줍기, 하트 그리기가 함께 읽는다.
heart_objs_4a
        FDB    obj5_on                  ; E074
        FDB    obj6_on2                 ; E076
        FDB    obj7_on                  ; E078
        FDB    obj8_on                  ; E07A
        FDB    obj8_on2                 ; E07C
        FDB    obj14_on2                ; E07E

* ---- heart_objs_4b: 방 4의 2회째부터 하트를 가진 객체 8개
heart_objs_4b
        FDB    obj5_on                  ; E080
        FDB    obj5_on2                 ; E082
        FDB    obj6_on                  ; E084
        FDB    obj6_on2                 ; E086
        FDB    obj7_on                  ; E088
        FDB    obj8_on                  ; E08A
        FDB    obj8_on2                 ; E08C
        FDB    obj14_on2                ; E08E

* ---- heart_objs_5a: 방 5 첫 회에 하트를 숨긴 물건 1개
heart_objs_5a
        FDB    obj7_on                  ; E090

* ---- heart_objs_5b: 방 5의 2회째부터 하트를 숨긴 물건 2개
heart_objs_5b
        FDB    obj7_on                  ; E092
        FDB    obj7_on2                 ; E094

* ---- hall_items: 복도의 물건 3개를 그릴 작은 객체
hall_items
        FDB    sub0_on                  ; E096
        FDB    sub1_on                  ; E098
        FDB    sub2_on                  ; E09A

* ---- heart_pos_tbl_a: 첫 회의 방별 하트 좌표 목록
* 항목은 방 1-6 순서다. 방 0은 방 1의 항목을 쓴다. 복도인 방 1, 3은 실제로 쓰지 않는다.
heart_pos_tbl_a
        FDB    heart_pos_0a             ; E09C
        FDB    heart_pos_2a             ; E09E
        FDB    heart_pos_4a             ; E0A0
        FDB    heart_pos_4a             ; E0A2
        FDB    heart_pos_5a             ; E0A4
        FDB    heart_pos_6a             ; E0A6

* ---- heart_pos_tbl_b: 2회째부터의 방별 하트 좌표 목록 (항목 순서는 같다)
heart_pos_tbl_b
        FDB    heart_pos_0b             ; E0A8
        FDB    heart_pos_2b             ; E0AA
        FDB    heart_pos_4b             ; E0AC
        FDB    heart_pos_4b             ; E0AE
        FDB    heart_pos_5b             ; E0B0
        FDB    heart_pos_6b             ; E0B2

* ---- 하트 좌표 목록: 자리마다 X, Y 1바이트씩, 0, 0은 빈자리
* 방 0 첫 회는 5개
heart_pos_0a
        FCB    $BC,$18,$84,$18,$00,$00,$84,$40 ; E0B4
        FCB    $00,$00,$4C,$68,$00,$00,$B4,$68 ; E0BC

* 방 2 첫 회는 8개
heart_pos_2a
        FCB    $64,$A0,$9C,$A0,$64,$68,$9C,$68 ; E0C4
        FCB    $64,$40,$9C,$40,$1C,$18,$E4,$18 ; E0CC

* 방 4 첫 회는 6개. 방 4는 하트를 객체에서 줍는다. 이 좌표는 보너스 표시($DAAB)가 옮겨 다닐 자리로 쓰인다
heart_pos_4a
        FCB    $50,$68,$B0,$68,$38,$38,$58,$38 ; E0D4
        FCB    $A8,$38,$C8,$38,$00,$00,$00,$00 ; E0DC

* 방 5 첫 회는 바닥 7개. 마지막 좌표는 물건 속의 하트로, 보너스 표시만 쓴다
heart_pos_5a
        FCB    $2C,$68,$1C,$18,$64,$98,$9C,$98 ; E0E4
        FCB    $D4,$68,$E4,$18,$7C,$08,$78,$64 ; E0EC

* 방 6 첫 회는 8개
heart_pos_6a
        FCB    $44,$80,$BC,$80,$34,$48,$8C,$48 ; E0F4
        FCB    $CC,$48,$84,$20,$34,$08,$CC,$08 ; E0FC

* 방 0의 2회째부터는 8개
heart_pos_0b
        FCB    $BC,$18,$84,$18,$48,$40,$84,$40 ; E104
        FCB    $B9,$40,$4C,$68,$84,$68,$B4,$68 ; E10C

* 방 2의 2회째부터 (첫 회와 같다)
heart_pos_2b
        FCB    $64,$A0,$9C,$A0,$64,$68,$9C,$68 ; E114
        FCB    $64,$40,$9C,$40,$1C,$18,$E4,$18 ; E11C

* 방 4의 2회째부터 8개. 보너스 표시용
heart_pos_4b
        FCB    $50,$68,$60,$68,$A0,$68,$B0,$68 ; E124
        FCB    $38,$38,$58,$38,$A8,$38,$C8,$38 ; E12C

* 방 5의 2회째부터 바닥 6개. 마지막 두 좌표는 물건 속의 하트로, 보너스 표시만 쓴다
heart_pos_5b
        FCB    $2C,$68,$1C,$18,$64,$98,$9C,$98 ; E134
        FCB    $D4,$68,$E4,$18,$78,$64,$88,$64 ; E13C

* 방 6의 2회째부터 (첫 회와 같다)
heart_pos_6b
        FCB    $44,$80,$BC,$80,$34,$48,$8C,$48 ; E144
        FCB    $CC,$48,$84,$20,$34,$08,$CC,$08 ; E14C

* ---- hall1_item_pos: 방 1의 물건 3개 좌표 (X, Y)
hall1_item_pos
        FCB    $48,$99,$D8,$51,$D8,$09  ; E154

* ---- hall3_item_pos: 방 3의 물건 3개 좌표 (X, Y)
hall3_item_pos
        FCB    $28,$99,$A0,$51,$78,$09  ; E15A

* ---- hall1_doors: 방 1에서 살필 문의 "열림" 바이트 주소 (문 4, 7, 9, $0A, $0C)
hall1_doors
        FDB    door04_state             ; E160
        FDB    door07_state             ; E162
        FDB    door09_state             ; E164
        FDB    door10_state             ; E166
        FDB    door12_state             ; E168

* ---- hall3_doors: 방 3에서 살필 문의 "열림" 바이트 주소 (문 $0D, $0F, $11, $12, $14, $15)
hall3_doors
        FDB    door13_state             ; E16A
        FDB    door15_state             ; E16C
        FDB    door17_state             ; E16E
        FDB    door18_state             ; E170
        FDB    door20_state             ; E172
        FDB    door21_state             ; E174

* ---- heart_fly_tbl: 하트를 날리기 전의 준비 단계별 루틴 (fly_step)
heart_fly_tbl
        FDB    fly_set_target           ; E176
        FDB    fly_ask_speed            ; E178
        FDB    fly_launch               ; E17A
