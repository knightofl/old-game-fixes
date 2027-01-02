; 아케이드 ROM의 자료(원본: src/main/data_events.asm). 내용도 주소도 아케이드 그대로다. 워드는 상위 바이트가 먼저(.dbyt). -> 이름 = 가리키는 표나 루틴

        .segment "ARC_HIGH"

; data_events.asm - $E230 부터

; ---- heart_objs_4a: 방 4 첫 회에 하트를 가진 객체 6개
; 방 4의 객체 검사($92F1), 하트 줍기, 하트 그리기가 함께 읽는다.
heart_objs_4a:
        .dbyt $2D18                      ; E230  -> obj5_on
        .dbyt $2D78                      ; E232  -> obj6_on2
        .dbyt $2D88                      ; E234  -> obj7_on
        .dbyt $2DC0                      ; E236  -> obj8_on
        .dbyt $2DE8                      ; E238  -> obj8_on2
        .dbyt $2F38                      ; E23A  -> obj14_on2

; ---- heart_objs_4b: 방 4의 2회째부터 하트를 가진 객체 8개
heart_objs_4b:
        .dbyt $2D18                      ; E23C  -> obj5_on
        .dbyt $2D40                      ; E23E  -> obj5_on2
        .dbyt $2D50                      ; E240  -> obj6_on
        .dbyt $2D78                      ; E242  -> obj6_on2
        .dbyt $2D88                      ; E244  -> obj7_on
        .dbyt $2DC0                      ; E246  -> obj8_on
        .dbyt $2DE8                      ; E248  -> obj8_on2
        .dbyt $2F38                      ; E24A  -> obj14_on2

; ---- heart_objs_5a: 방 5 첫 회에 하트를 숨긴 물건 1개
heart_objs_5a:
        .dbyt $2D88                      ; E24C  -> obj7_on

; ---- heart_objs_5b: 방 5의 2회째부터 하트를 숨긴 물건 2개
heart_objs_5b:
        .dbyt $2D88                      ; E24E  -> obj7_on
        .dbyt $2DB0                      ; E250  -> obj7_on2

; ---- hall_items: 복도의 물건 3개를 그릴 작은 객체
hall_items:
        .dbyt $2FB8                      ; E252  -> sub0_on
        .dbyt $2FD8                      ; E254  -> sub1_on
        .dbyt $2FF8                      ; E256  -> sub2_on

; ---- heart_pos_tbl_a: 첫 회의 방별 하트 좌표 목록
; 항목은 방 1-6 순서다. 방 0은 방 1의 항목을 쓴다. 복도인 방 1, 3은 실제로 쓰지 않는다.
heart_pos_tbl_a:
        .dbyt $E270                      ; E258  -> heart_pos_0a
        .dbyt $E280                      ; E25A  -> heart_pos_2a
        .dbyt $E290                      ; E25C  -> heart_pos_4a
        .dbyt $E290                      ; E25E  -> heart_pos_4a
        .dbyt $E2A0                      ; E260  -> heart_pos_5a
        .dbyt $E2B0                      ; E262  -> heart_pos_6a

; ---- heart_pos_tbl_b: 2회째부터의 방별 하트 좌표 목록 (항목 순서는 같다)
heart_pos_tbl_b:
        .dbyt $E2C0                      ; E264  -> heart_pos_0b
        .dbyt $E2D0                      ; E266  -> heart_pos_2b
        .dbyt $E2E0                      ; E268  -> heart_pos_4b
        .dbyt $E2E0                      ; E26A  -> heart_pos_4b
        .dbyt $E2F0                      ; E26C  -> heart_pos_5b
        .dbyt $E300                      ; E26E  -> heart_pos_6b

; ---- 하트 좌표 목록: 자리마다 X, Y 1바이트씩, 0, 0은 빈자리
; 방 0 첫 회는 5개
heart_pos_0a:
        .byte $BC,$18,$84,$18,$00,$00,$84,$40 ; E270
        .byte $00,$00,$4C,$68,$00,$00,$B4,$68 ; E278

; 방 2 첫 회는 8개
heart_pos_2a:
        .byte $64,$A0,$9C,$A0,$64,$68,$9C,$68 ; E280
        .byte $64,$40,$9C,$40,$1C,$18,$E4,$18 ; E288

; 방 4 첫 회는 6개. 방 4는 하트를 객체에서 줍는다. 이 좌표는 보너스 표시($DC3F)가 옮겨 다닐 자리로 쓰인다
heart_pos_4a:
        .byte $50,$68,$B0,$68,$38,$38,$58,$38 ; E290
        .byte $A8,$38,$C8,$38,$00,$00,$00,$00 ; E298

; 방 5 첫 회는 바닥 7개. 마지막 좌표는 물건 속의 하트로, 보너스 표시만 쓴다
heart_pos_5a:
        .byte $2C,$68,$1C,$18,$64,$98,$9C,$98 ; E2A0
        .byte $D4,$68,$E4,$18,$7C,$08,$78,$64 ; E2A8

; 방 6 첫 회는 8개
heart_pos_6a:
        .byte $44,$80,$BC,$80,$34,$48,$8C,$48 ; E2B0
        .byte $CC,$48,$84,$20,$34,$08,$CC,$08 ; E2B8

; 방 0의 2회째부터는 8개
heart_pos_0b:
        .byte $BC,$18,$84,$18,$48,$40,$84,$40 ; E2C0
        .byte $B9,$40,$4C,$68,$84,$68,$B4,$68 ; E2C8

; 방 2의 2회째부터 (첫 회와 같다)
heart_pos_2b:
        .byte $64,$A0,$9C,$A0,$64,$68,$9C,$68 ; E2D0
        .byte $64,$40,$9C,$40,$1C,$18,$E4,$18 ; E2D8

; 방 4의 2회째부터 8개. 보너스 표시용
heart_pos_4b:
        .byte $50,$68,$60,$68,$A0,$68,$B0,$68 ; E2E0
        .byte $38,$38,$58,$38,$A8,$38,$C8,$38 ; E2E8

; 방 5의 2회째부터 바닥 6개. 마지막 두 좌표는 물건 속의 하트로, 보너스 표시만 쓴다
heart_pos_5b:
        .byte $2C,$68,$1C,$18,$64,$98,$9C,$98 ; E2F0
        .byte $D4,$68,$E4,$18,$78,$64,$88,$64 ; E2F8

; 방 6의 2회째부터 (첫 회와 같다)
heart_pos_6b:
        .byte $44,$80,$BC,$80,$34,$48,$8C,$48 ; E300
        .byte $CC,$48,$84,$20,$34,$08,$CC,$08 ; E308

; ---- hall1_item_pos: 방 1의 물건 3개 좌표 (X, Y)
hall1_item_pos:
        .byte $48,$99,$D8,$51,$D8,$09    ; E310

; ---- hall3_item_pos: 방 3의 물건 3개 좌표 (X, Y)
hall3_item_pos:
        .byte $28,$99,$A0,$51,$78,$09    ; E316

; ---- hall1_doors: 방 1에서 살필 문의 "열림" 바이트 주소 (문 4, 7, 9, $0A, $0C)
hall1_doors:
        .dbyt $3139                      ; E31C  -> door04_state
        .dbyt $3151                      ; E31E  -> door07_state
        .dbyt $3161                      ; E320  -> door09_state
        .dbyt $3169                      ; E322  -> door10_state
        .dbyt $3179                      ; E324  -> door12_state

; ---- hall3_doors: 방 3에서 살필 문의 "열림" 바이트 주소 (문 $0D, $0F, $11, $12, $14, $15)
hall3_doors:
        .dbyt $3181                      ; E326  -> door13_state
        .dbyt $3191                      ; E328  -> door15_state
        .dbyt $31A1                      ; E32A  -> door17_state
        .dbyt $31A9                      ; E32C  -> door18_state
        .dbyt $31B9                      ; E32E  -> door20_state
        .dbyt $31C1                      ; E330  -> door21_state

; ---- heart_fly_tbl: 하트를 날리기 전의 준비 단계별 루틴 (fly_step)
heart_fly_tbl:
        .dbyt $A695                      ; E332  -> fly_set_target
        .dbyt $A6C1                      ; E334  -> fly_ask_speed
        .dbyt $A6DA                      ; E336  -> fly_launch
