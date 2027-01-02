* data_events.asm - $E230 부터

* ---- heart_objs_4a: 방 4 첫 회에 하트를 가진 객체 6개
* 방 4의 객체 검사($92F1), 하트 줍기, 하트 그리기가 함께 읽는다.
heart_objs_4a
        FDB    obj5_on                  ; E230
        FDB    obj6_on2                 ; E232
        FDB    obj7_on                  ; E234
        FDB    obj8_on                  ; E236
        FDB    obj8_on2                 ; E238
        FDB    obj14_on2                ; E23A

* ---- heart_objs_4b: 방 4의 2회째부터 하트를 가진 객체 8개
heart_objs_4b
        FDB    obj5_on                  ; E23C
        FDB    obj5_on2                 ; E23E
        FDB    obj6_on                  ; E240
        FDB    obj6_on2                 ; E242
        FDB    obj7_on                  ; E244
        FDB    obj8_on                  ; E246
        FDB    obj8_on2                 ; E248
        FDB    obj14_on2                ; E24A

* ---- heart_objs_5a: 방 5 첫 회에 하트를 숨긴 물건 1개
heart_objs_5a
        FDB    obj7_on                  ; E24C

* ---- heart_objs_5b: 방 5의 2회째부터 하트를 숨긴 물건 2개
heart_objs_5b
        FDB    obj7_on                  ; E24E
        FDB    obj7_on2                 ; E250

* ---- hall_items: 복도의 물건 3개를 그릴 작은 객체
hall_items
        FDB    sub0_on                  ; E252
        FDB    sub1_on                  ; E254
        FDB    sub2_on                  ; E256

* ---- heart_pos_tbl_a: 첫 회의 방별 하트 좌표 목록
* 항목은 방 1-6 순서다. 방 0은 방 1의 항목을 쓴다. 복도인 방 1, 3은 실제로 쓰지 않는다.
heart_pos_tbl_a
        FDB    heart_pos_0a             ; E258
        FDB    heart_pos_2a             ; E25A
        FDB    heart_pos_4a             ; E25C
        FDB    heart_pos_4a             ; E25E
        FDB    heart_pos_5a             ; E260
        FDB    heart_pos_6a             ; E262

* ---- heart_pos_tbl_b: 2회째부터의 방별 하트 좌표 목록 (항목 순서는 같다)
heart_pos_tbl_b
        FDB    heart_pos_0b             ; E264
        FDB    heart_pos_2b             ; E266
        FDB    heart_pos_4b             ; E268
        FDB    heart_pos_4b             ; E26A
        FDB    heart_pos_5b             ; E26C
        FDB    heart_pos_6b             ; E26E

* ---- 하트 좌표 목록: 자리마다 X, Y 1바이트씩, 0, 0은 빈자리
* 방 0 첫 회는 5개
heart_pos_0a
        FCB    $BC,$18,$84,$18,$00,$00,$84,$40 ; E270
        FCB    $00,$00,$4C,$68,$00,$00,$B4,$68 ; E278

* 방 2 첫 회는 8개
heart_pos_2a
        FCB    $64,$A0,$9C,$A0,$64,$68,$9C,$68 ; E280
        FCB    $64,$40,$9C,$40,$1C,$18,$E4,$18 ; E288

* 방 4 첫 회는 6개. 방 4는 하트를 객체에서 줍는다. 이 좌표는 보너스 표시($DC3F)가 옮겨 다닐 자리로 쓰인다
heart_pos_4a
        FCB    $50,$68,$B0,$68,$38,$38,$58,$38 ; E290
        FCB    $A8,$38,$C8,$38,$00,$00,$00,$00 ; E298

* 방 5 첫 회는 바닥 7개. 마지막 좌표는 물건 속의 하트로, 보너스 표시만 쓴다
heart_pos_5a
        FCB    $2C,$68,$1C,$18,$64,$98,$9C,$98 ; E2A0
        FCB    $D4,$68,$E4,$18,$7C,$08,$78,$64 ; E2A8

* 방 6 첫 회는 8개
heart_pos_6a
        FCB    $44,$80,$BC,$80,$34,$48,$8C,$48 ; E2B0
        FCB    $CC,$48,$84,$20,$34,$08,$CC,$08 ; E2B8

* 방 0의 2회째부터는 8개
heart_pos_0b
        FCB    $BC,$18,$84,$18,$48,$40,$84,$40 ; E2C0
        FCB    $B9,$40,$4C,$68,$84,$68,$B4,$68 ; E2C8

* 방 2의 2회째부터 (첫 회와 같다)
heart_pos_2b
        FCB    $64,$A0,$9C,$A0,$64,$68,$9C,$68 ; E2D0
        FCB    $64,$40,$9C,$40,$1C,$18,$E4,$18 ; E2D8

* 방 4의 2회째부터 8개. 보너스 표시용
heart_pos_4b
        FCB    $50,$68,$60,$68,$A0,$68,$B0,$68 ; E2E0
        FCB    $38,$38,$58,$38,$A8,$38,$C8,$38 ; E2E8

* 방 5의 2회째부터 바닥 6개. 마지막 두 좌표는 물건 속의 하트로, 보너스 표시만 쓴다
heart_pos_5b
        FCB    $2C,$68,$1C,$18,$64,$98,$9C,$98 ; E2F0
        FCB    $D4,$68,$E4,$18,$78,$64,$88,$64 ; E2F8

* 방 6의 2회째부터 (첫 회와 같다)
heart_pos_6b
        FCB    $44,$80,$BC,$80,$34,$48,$8C,$48 ; E300
        FCB    $CC,$48,$84,$20,$34,$08,$CC,$08 ; E308

* ---- hall1_item_pos: 방 1의 물건 3개 좌표 (X, Y)
hall1_item_pos
        FCB    $48,$99,$D8,$51,$D8,$09  ; E310

* ---- hall3_item_pos: 방 3의 물건 3개 좌표 (X, Y)
hall3_item_pos
        FCB    $28,$99,$A0,$51,$78,$09  ; E316

* ---- hall1_doors: 방 1에서 살필 문의 "열림" 바이트 주소 (문 4, 7, 9, $0A, $0C)
hall1_doors
        FDB    door04_state             ; E31C
        FDB    door07_state             ; E31E
        FDB    door09_state             ; E320
        FDB    door10_state             ; E322
        FDB    door12_state             ; E324

* ---- hall3_doors: 방 3에서 살필 문의 "열림" 바이트 주소 (문 $0D, $0F, $11, $12, $14, $15)
hall3_doors
        FDB    door13_state             ; E326
        FDB    door15_state             ; E328
        FDB    door17_state             ; E32A
        FDB    door18_state             ; E32C
        FDB    door20_state             ; E32E
        FDB    door21_state             ; E330

* ---- heart_fly_tbl: 하트를 날리기 전의 준비 단계별 루틴 (fly_step)
heart_fly_tbl
        FDB    fly_set_target           ; E332
        FDB    fly_ask_speed            ; E334
        FDB    fly_launch               ; E336
