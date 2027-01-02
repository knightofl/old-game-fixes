; =============================================================================================
; 플레이 코드가 읽는 자료 표: 객체 특성, 모양, 판정 상자, 출현 배치
; game/main.s가 읽는 조각. 줄 끝 주석 = 원본 뱅크:주소, 원본 Z80 명령, 설명. 읽는 법은 README.md.
; =============================================================================================

.segment "ZDATA"

; 객체 A의 타입별 스프라이트 수. 색인 = 타입 번호(0번 항목은 쓰이지 않는다)
d_tbl_object_a_sprite_count:
    .byte $C9   ; 앞 루틴의 ret을 0번 항목으로 겸한다

; ---- 자료   원본 1:6F20-701Dh  (원본 파일 2F20h, 254바이트)
; 객체 A의 타입별 표 네 개. 타입이 1부터라서 각 표의 0번 자리가 앞 표의 마지막 바이트와 겹친다.
; 6F1Fh+t: 스프라이트 수, 6F58h+t: 체력(+12h의 초기값), 둘 다 t = 01h~39h.
; 6F91h+t: +16h의 초기값, t = 01h~1Ah. 6FAAh+2t: 색 목록 주소(워드), t = 01h~39h. 색 목록 표는 뱅크 3도 읽는다.
; 읽는 곳: object_a_alloc_with_param, obj_set_colors. 체력 80h는 맞아 죽지 않게 하는 큰 값으로 보인다(추정).
    .byte $02,$02,$02,$04,$02,$02,$02,$00           ; 1:6F20  스프라이트 수: 타입 01h~08h (08h는 0장)
    .byte $02,$02,$02,$02,$02,$02,$04,$02           ; 1:6F28  타입 09h~10h
    .byte $02,$02,$02,$02,$02,$02,$02,$04           ; 1:6F30  타입 11h~18h
    .byte $04,$04,$08,$08,$08,$00,$0C,$0C           ; 1:6F38  타입 19h~20h (1Eh는 0장, 1Fh와 20h는 12장)
    .byte $02,$02,$02,$04,$02,$01,$01,$01           ; 1:6F40  타입 21h~28h
    .byte $02,$01,$01,$02,$02,$02,$01,$01           ; 1:6F48  타입 29h~30h
    .byte $04,$02,$01,$00,$00,$00,$00,$00           ; 1:6F50  타입 31h~38h

; d_tbl_obj_a_health_base = 원본 1:6F58
d_tbl_obj_a_health_base:
    .byte $00                                       ; 1:6F58  타입 39h의 스프라이트 수이자 체력 표의 0번 자리
    .byte $01,$01,$01,$0A,$08,$01,$02,$80           ; 1:6F59  체력: 타입 01h부터 8개
    .byte $01,$01,$01,$01,$01,$01,$03,$03           ; 1:6F61  체력: 타입 09h부터
    .byte $03,$01,$01,$01,$03,$01,$01,$03           ; 1:6F69  체력: 타입 11h부터
    .byte $07,$07,$20,$1E,$1E,$14,$28,$3C           ; 1:6F71  체력: 타입 19h부터
    .byte $80,$08,$01,$06,$04,$10,$03,$03           ; 1:6F79  체력: 타입 21h부터
    .byte $06,$01,$02,$80,$80,$80,$80,$03           ; 1:6F81  체력: 타입 29h부터
    .byte $80,$80,$80,$80,$80,$80,$80,$80           ; 1:6F89  체력: 타입 31h부터

; d_tbl_obj_a_f16_base = 원본 1:6F91
d_tbl_obj_a_f16_base:
    .byte $80                                       ; 1:6F91  타입 39h의 체력이자 다음 표의 0번 자리
    .byte $00,$02,$00,$00,$00,$02,$01,$00           ; 1:6F92  +16h 초기값: 타입 01h부터
    .byte $01,$02,$02,$01,$02,$00,$01,$01           ; 1:6F9A  +16h 초기값: 타입 09h부터
    .byte $01,$00,$01,$01,$01,$01,$01,$01           ; 1:6FA2  +16h 초기값: 타입 11h부터

; d_tbl_obj_a_colors = 원본 1:6FAA
d_tbl_obj_a_colors:
    .byte $01,$01                                   ; 1:6FAA  +16h 초기값: 타입 19h, 1Ah. 색 목록 표의 0번 자리
    .word d_obj_colors_7028                         ; 1:6FAC  객체 A 01h(날개 달린 작은 괴물)의 색 목록
    .word d_obj_colors_7028                         ; 1:6FAE  객체 A 02h(괴물 얼굴)의 색 목록
    .word d_obj_colors_7028                         ; 1:6FB0  객체 A 03h(뿔 난 머리)의 색 목록
    .word d_obj_colors_701E                         ; 1:6FB2  객체 A 04h(붉은 뿔 악마)의 색 목록
    .word d_obj_colors_701E                         ; 1:6FB4  객체 A 05h(붉은 뿔 머리)의 색 목록
    .word d_obj_colors_7028                         ; 1:6FB6  객체 A 06h(웃는 둥근 머리)의 색 목록
    .word d_obj_colors_7028                         ; 1:6FB8  객체 A 07h(웅크린 괴물)의 색 목록
    .word d_obj_colors_7028                         ; 1:6FBA  객체 A 08h의 색 목록
    .word d_obj_colors_7028                         ; 1:6FBC  객체 A 09h(작은 도깨비)의 색 목록
    .word d_obj_colors_7022                         ; 1:6FBE  객체 A 0Ah(눈알 머리)의 색 목록
    .word d_obj_colors_7022                         ; 1:6FC0  객체 A 0Bh(눈알 몸통)의 색 목록
    .word d_obj_colors_7028                         ; 1:6FC2  객체 A 0Ch(이빨 난 네모 얼굴)의 색 목록
    .word d_obj_colors_7028                         ; 1:6FC4  객체 A 0Dh(납작한 것)의 색 목록
    .word d_obj_colors_7028                         ; 1:6FC6  객체 A 0Eh(방울 모양 괴물)의 색 목록
    .word d_obj_colors_7028                         ; 1:6FC8  객체 A 0Fh(큰 도약 괴물)의 색 목록
    .word d_obj_colors_7028                         ; 1:6FCA  객체 A 10h(땅속 머리)의 색 목록
    .word d_obj_colors_7028                         ; 1:6FCC  객체 A 11h(미로 배회형)의 색 목록
    .word d_obj_colors_7022                         ; 1:6FCE  객체 A 12h(날벌레)의 색 목록
    .word d_obj_colors_7028                         ; 1:6FD0  객체 A 13h(해골)의 색 목록
    .word d_obj_colors_7028                         ; 1:6FD2  객체 A 14h(세 갈래 회전체)의 색 목록
    .word d_obj_colors_7024                         ; 1:6FD4  객체 A 15h(회색 바위)의 색 목록
    .word d_obj_colors_7028                         ; 1:6FD6  객체 A 16h의 색 목록
    .word d_obj_colors_7026                         ; 1:6FD8  객체 A 17h(천을 쓴 형상)의 색 목록
    .word d_obj_colors_701E                         ; 1:6FDA  객체 A 18h(붉은 병사)의 색 목록
    .word d_obj_colors_7028                         ; 1:6FDC  객체 A 19h(해골 병사)의 색 목록
    .word d_obj_colors_7028                         ; 1:6FDE  객체 A 1Ah(마른 인간형)의 색 목록
    .word d_obj_colors_7028                         ; 1:6FE0  객체 A 1Bh(스테이지 1 보스)의 색 목록
    .word d_obj_colors_7034                         ; 1:6FE2  객체 A 1Ch(스테이지 3 보스)의 색 목록
    .word d_obj_colors_7028                         ; 1:6FE4  객체 A 1Dh(스테이지 2 보스)의 색 목록
    .word d_obj_colors_7046                         ; 1:6FE6  객체 A 1Eh(스테이지 4 보스)의 색 목록
    .word d_obj_colors_7028                         ; 1:6FE8  객체 A 1Fh(스테이지 5 보스)의 색 목록
    .word d_obj_colors_7028                         ; 1:6FEA  객체 A 20h(스테이지 6 보스)의 색 목록
    .word d_obj_colors_703D                         ; 1:6FEC  객체 A 21h(불꽃)의 색 목록
    .word d_obj_colors_7022                         ; 1:6FEE  객체 A 22h(단검)의 색 목록
    .word d_obj_colors_7028                         ; 1:6FF0  객체 A 23h(폭탄)의 색 목록
    .word d_obj_colors_703F                         ; 1:6FF2  객체 A 24h(불기둥)의 색 목록
    .word d_obj_colors_7022                         ; 1:6FF4  객체 A 25h(푸른 가시)의 색 목록
    .word d_obj_colors_7024                         ; 1:6FF6  객체 A 26h(회색 갈고리)의 색 목록
    .word d_obj_colors_7026                         ; 1:6FF8  객체 A 27h(푸른 수리검)의 색 목록
    .word d_obj_colors_7026                         ; 1:6FFA  객체 A 28h(푸른 수리검)의 색 목록
    .word d_obj_colors_703F                         ; 1:6FFC  객체 A 29h(붉은 소용돌이)의 색 목록
    .word d_obj_colors_7043                         ; 1:6FFE  객체 A 2Ah(지그재그 선)의 색 목록
    .word d_obj_colors_7043                         ; 1:7000  객체 A 2Bh(흰 점)의 색 목록
    .word d_obj_colors_703D                         ; 1:7002  객체 A 2Ch(폭발)의 색 목록
    .word d_obj_colors_703D                         ; 1:7004  객체 A 2Dh(깃털)의 색 목록
    .word d_obj_colors_703D                         ; 1:7006  객체 A 2Eh(깃털)의 색 목록
    .word d_obj_colors_7043                         ; 1:7008  객체 A 2Fh(점수 표시)의 색 목록
    .word d_obj_colors_7043                         ; 1:700A  객체 A 30h의 색 목록
    .word d_obj_colors_701E                         ; 1:700C  객체 A 31h의 색 목록
    .word d_obj_colors_7044                         ; 1:700E  객체 A 32h의 색 목록
    .word d_obj_colors_701E                         ; 1:7010  객체 A 33h의 색 목록
    .word d_obj_colors_7046                         ; 1:7012  객체 A 34h의 색 목록
    .word d_obj_colors_7046                         ; 1:7014  객체 A 35h의 색 목록
    .word d_obj_colors_7046                         ; 1:7016  객체 A 36h의 색 목록
    .word d_obj_colors_7046                         ; 1:7018  객체 A 37h의 색 목록
    .word d_obj_colors_7046                         ; 1:701A  객체 A 38h의 색 목록
    .word d_obj_colors_7046                         ; 1:701C  객체 A 39h의 색 목록

; ---- obj_colors_701E   원본 1:701E-7046h  (원본 파일 301Eh, 41바이트)
; 객체 A의 색 목록들. 스프라이트마다 한 바이트이고 tbl_obj_a_colors가 가리킨다.
; 하위 4비트 = 색 번호, bit6(40h) = CC(앞 스프라이트와 색을 OR). 두 장씩 겹쳐 세 가지 색을 낸다.
d_obj_colors_701E:
    .byte $0D,$4E,$0D,$4E                           ; 1:701E

; d_obj_colors_7022 = 원본 1:7022
d_obj_colors_7022:
    .byte $0B,$4C                                   ; 1:7022

; d_obj_colors_7024 = 원본 1:7024
d_obj_colors_7024:
    .byte $08,$4F                                   ; 1:7024

; d_obj_colors_7026 = 원본 1:7026
d_obj_colors_7026:
    .byte $07,$4C                                   ; 1:7026

; d_obj_colors_7028 = 원본 1:7028
d_obj_colors_7028:
    .byte $07,$4B,$07,$4B,$07,$4B,$07,$4B,$07,$4B,$07,$4B ; 1:7028

; d_obj_colors_7034 = 원본 1:7034
d_obj_colors_7034:
    .byte $07,$4B,$07,$4B,$07,$4B,$07,$4B,$0F       ; 1:7034

; d_obj_colors_703D = 원본 1:703D
d_obj_colors_703D:
    .byte $0A,$4C                                   ; 1:703D

; d_obj_colors_703F = 원본 1:703F
d_obj_colors_703F:
    .byte $0A,$4E,$0A,$4E                           ; 1:703F

; d_obj_colors_7043 = 원본 1:7043
d_obj_colors_7043:
    .byte $0C                                       ; 1:7043

; d_obj_colors_7044 = 원본 1:7044
d_obj_colors_7044:
    .byte $08,$05                                   ; 1:7044

; d_obj_colors_7046 = 원본 1:7046
d_obj_colors_7046:
    .byte $00                                       ; 1:7046

; ---- tbl_motion_30   원본 1:7905-7929h  (원본 파일 3905h, 37바이트)
; tbl_motion_30은 이동 템플릿 11바이트다. obj_load_motion_template이 IX+07h~11h에 복사한다.
; 순서: Y 속도, X 속도(각 8.8), 가속 켬(+0Bh), Y 가속도, X 가속도(각 8.8), 모양(+10h), +11h.
; 11번째 바이트는 tbl_shot_kind_base의 0번 항목과 겹친다.
; tbl_shot_kind_base[객체 타입] = 탄 종류(1~4). enemy_shot_spawn이 읽는다. 유효한 타입은 01h~1Ah이고 범위 검사는 없다.
d_tbl_motion_30:
    .byte $00,$05,$00,$00,$01,$00,$00,$10,$00,$3D   ; 1:7905  Y 속도 0500h, X 속도 0, 가속 켬, Y 가속도 0, X 가속도 0010h, 모양 3Dh

; d_tbl_shot_kind_base = 원본 1:790F
d_tbl_shot_kind_base:
    .byte $00                                       ; 1:790F  템플릿의 11번째 바이트(+11h = 0)이자 탄 종류 표의 0번
    .byte $02,$02,$02,$02,$02,$01,$02,$02           ; 1:7910  타입 01h~08h (06h만 종류 1, 나머지는 조준탄)
    .byte $02,$02,$02,$02,$02,$02,$02,$02           ; 1:7918  타입 09h~10h
    .byte $02,$02,$02,$02,$02,$02,$02,$04           ; 1:7920  타입 11h~18h (18h는 종류 4)
    .byte $04,$04                                   ; 1:7928  타입 19h, 1Ah (종류 4)

; ---- tbl_shot_power   원본 1:7FBB-7FC0h  (원본 파일 3FBBh, 6바이트)
; 사격 단계별 {동시 발사 수 g_shot_max, 탄 수명 g_shot_lifetime}. 단계 0~2의 세 항목뿐이다.
; 단계 3은 바로 뒤 7FC1h의 명령 바이트 06h, 00h를 읽는다. 발사 수 6, 수명 0이 되며, 수명은 첫 감소에서 FFh로 돌아
; 256틱이 된다. 단계 3은 아이템 04h(한도 3), 데모, 암호와 키워드로 될 수 있다.
; 자동 연사(g_cheat_autofire) 중에는 뱅크 2 8F5Ch가 단계를 4로 만들어 7FC3h의 B7h, C8h(발사 수 183, 수명 200)를
; 읽는다. 의도한 것인지는 알 수 없다.
d_tbl_shot_power:
    .byte $01,$12                                   ; 1:7FBB  단계 0: 1발, 수명 18틱
    .byte $03,$14                                   ; 1:7FBD  단계 1: 3발, 수명 20틱
    .byte $06,$16                                   ; 1:7FBF  단계 2: 6발, 수명 22틱
    .byte $06,$00,$B7,$C8   ; 원본이 표 밖에서 읽는 코드 바이트

; ---- tbl_objB_place   원본 2:827E-82BDh  (원본 파일 427Eh, 64바이트)
; 객체 B 종류 1~5의 배치 표. 32항목 x {16x16 그림 칸 번호, 객체 X}. 색인 = g_spawn_param (0부터).
; 배치 목록에서 확인한 쓰임: 00h~05h 종류 4, 06h~0Dh 종류 5, 0Eh~13h 종류 1, 14h~19h 종류 2,
; 1Ah, 1Bh, 1Dh~1Fh 종류 3. 1Ch는 배치 목록에 나오지 않는다. 읽는 루틴: object_b_place_by_param.
d_tbl_objB_place:
    .byte $0A,$A0                                   ; 2:827E
    .byte $09,$20                                   ; 2:8280
    .byte $0D,$C0                                   ; 2:8282
    .byte $08,$C0                                   ; 2:8284
    .byte $0B,$40                                   ; 2:8286
    .byte $0C,$A0                                   ; 2:8288
    .byte $09,$80                                   ; 2:828A
    .byte $0A,$80                                   ; 2:828C
    .byte $0B,$40                                   ; 2:828E
    .byte $0C,$80                                   ; 2:8290
    .byte $0D,$40                                   ; 2:8292
    .byte $08,$C0                                   ; 2:8294
    .byte $09,$C0                                   ; 2:8296
    .byte $0B,$80                                   ; 2:8298
    .byte $08,$60                                   ; 2:829A
    .byte $09,$60                                   ; 2:829C
    .byte $0A,$60                                   ; 2:829E
    .byte $0B,$60                                   ; 2:82A0
    .byte $0C,$60                                   ; 2:82A2
    .byte $0D,$60                                   ; 2:82A4
    .byte $12,$C0                                   ; 2:82A6
    .byte $11,$40                                   ; 2:82A8
    .byte $15,$80                                   ; 2:82AA
    .byte $10,$C0                                   ; 2:82AC
    .byte $13,$40                                   ; 2:82AE
    .byte $14,$40                                   ; 2:82B0
    .byte $18,$40                                   ; 2:82B2
    .byte $17,$20                                   ; 2:82B4
    .byte $1B,$60                                   ; 2:82B6
    .byte $16,$20                                   ; 2:82B8
    .byte $19,$A0                                   ; 2:82BA
    .byte $1A,$40                                   ; 2:82BC

; ---- objB_part_rec_82BE   원본 2:82BE-82C4h  (원본 파일 42BEh, 7바이트)
; 객체 B 부품 자료(7바이트): {종류, dy, dx, 높이, 폭, 원본 Y, 원본 X}. 종류 5의 부품 0.
; 종류 4 = 페이지 1에서 투명 복사. 원본 위치는 생성 때 배치 표의 값으로 바뀐다. 읽는 루틴: obj_b_load_part.
d_objB_part_rec_82BE:
    .byte $04,$BE,$08,$10,$10,$80,$B0               ; 2:82BE  dy = -42h, dx = 8, 16x16

; ---- objB_part_rec_82C5   원본 2:82C5-82CBh  (원본 파일 42C5h, 7바이트)
; 객체 B 부품 자료(7바이트, 형식은 위와 같음). 종류 1의 부품 0.
d_objB_part_rec_82C5:
    .byte $04,$F4,$18,$10,$10,$80,$B0               ; 2:82C5  dy = -0Ch, dx = 18h, 16x16

; ---- objB_part_rec_82CC   원본 2:82CC-82D2h  (원본 파일 42CCh, 7바이트)
; 객체 B 부품 자료(7바이트, 형식은 위와 같음). 종류 2, 3의 부품 0과 종류 4의 부품 0, 2.
d_objB_part_rec_82CC:
    .byte $04,$F2,$09,$10,$10,$80,$B0               ; 2:82CC  dy = -0Eh, dx = 9, 16x16

; ---- objB_part_rec_82D3   원본 2:82D3-82DAh  (원본 파일 42D3h, 8바이트)
; 객체 B 부품 자료(8바이트): {종류, dy, dx, 높이, 폭, 미사용, 색, 표시}. 부품 1, 문이 열릴 때의 틈.
; 종류 0Bh = 단색 채우기이며 원본 X 자리의 값(FFh)이 색이다. 읽는 루틴: obj_b_load_next_part.
; objB_init_05는 이 뒤를 한 번 더 읽어 82DBh~82E2h의 코드까지 부품 자료로 싣는다.
d_objB_part_rec_82D3:
    .byte $0B,$F0,$10,$13,$01,$FF,$FF,$00           ; 2:82D3  dy = -10h, dx = 10h, 높이 13h, 폭 1
    .byte $21,$D2,$62,$3E,$04,$CD,$69,$54   ; 원본이 표 밖에서 읽는 코드 바이트

; ---- tbl_player_frame_ptr   원본 2:8CC4-8CEBh  (원본 파일 4CC4h, 40바이트)
; 플레이어 프레임별 스프라이트 기록 포인터 20개. 색인 = g_player_anim_frame / 4.
; 0~8 걷기, 점프, 끌려감, 9~12 땅에서 사망, 13~15 수영, 16~19 물에서 사망.
; player_copy_frame_attr가 읽는다. 그림 자체는 뱅크 6의 tbl_player_pattern_ptr가 프레임마다 따로 정한다.
d_tbl_player_frame_ptr:
    .word d_player_frame_recs                       ; 2:8CC4  [0]
    .word d_player_frame_recs                       ; 2:8CC6  [1]
    .word d_player_frame_recs                       ; 2:8CC8  [2]
    .word d_player_frame_recs                       ; 2:8CCA  [3]
    .word d_player_frame_recs                       ; 2:8CCC  [4]
    .word d_player_frame_recs                       ; 2:8CCE  [5]
    .word d_player_frame_recs                       ; 2:8CD0  [6]
    .word d_player_frame_recs                       ; 2:8CD2  [7]
    .word d_player_frame_recs                       ; 2:8CD4  [8]
    .word d_player_frame_recs_death                 ; 2:8CD6  [9]
    .word d_player_frame_recs_death                 ; 2:8CD8  [10]
    .word d_player_frame_recs_death                 ; 2:8CDA  [11]
    .word d_player_frame_recs_death                 ; 2:8CDC  [12]
    .word d_player_frame_recs_swim                  ; 2:8CDE  [13]
    .word d_player_frame_recs_swim                  ; 2:8CE0  [14]
    .word d_player_frame_recs_swim                  ; 2:8CE2  [15]
    .word d_player_frame_recs_death_water_first     ; 2:8CE4  [16]
    .word d_player_frame_recs_death                 ; 2:8CE6  [17]
    .word d_player_frame_recs_death                 ; 2:8CE8  [18]
    .word d_player_frame_recs_death                 ; 2:8CEA  [19]

; ---- player_frame_recs   원본 2:8CEC-8D2Bh  (원본 파일 4CECh, 64바이트)
; 플레이어 스프라이트 기록. 하나가 16바이트로, 4장 x {상대 y, 상대 x, 패턴 번호, 색}이다.
; 위쪽 두 장(패턴 00h, 04h)과 아래쪽 두 장(08h, 0Ch)을 각각 겹쳐 그린다. 색의 bit6은 CC(색 겹침)이다.
; 차례로 보통, 수영, 사망, 물에서 사망의 첫 프레임용. 마지막 기록의 16번째 바이트는 8D2Bh의 00h이다.
; 8D2Bh는 무적 점멸용 색 기록의 시작이기도 하다.
d_player_frame_recs:
    .byte $E3,$F8,$00,$0D,$E3,$F8,$04,$4E,$F3,$F8,$08,$0D,$F3,$F8,$0C,$4E ; 2:8CEC  걷기, 점프, 끌려감: 위쪽 y -29, 아래쪽 y -13

; d_player_frame_recs_swim = 원본 2:8CFC
d_player_frame_recs_swim:
    .byte $EC,$F8,$00,$0D,$EC,$F8,$04,$4E,$FC,$F8,$08,$0C,$FC,$F8,$0C,$4F ; 2:8CFC  수영: 위쪽 y -20, 아래쪽 y -4

; d_player_frame_recs_death = 원본 2:8D0C
d_player_frame_recs_death:
    .byte $EC,$F8,$00,$0A,$EC,$F8,$04,$4C,$FC,$F8,$08,$0A,$FC,$F8,$0C,$4C ; 2:8D0C  사망

; d_player_frame_recs_death_water_first = 원본 2:8D1C
d_player_frame_recs_death_water_first:
    .byte $EC,$F8,$00,$0A,$EC,$F8,$04,$4C,$FC,$F8,$08,$00,$FC,$F8,$0C ; 2:8D1C  물에서 사망의 첫 프레임: 아래쪽 두 장은 색 0

; d_player_flash_colours_alt = 원본 2:8D2B
d_player_flash_colours_alt:
    .byte $00                                       ; 2:8D2B  위 기록의 마지막 색이자 무적 점멸 기록의 첫 바이트

; ---- player_flash_colours   원본 2:8D2C-8D3Bh  (원본 파일 4D2Ch, 16바이트)
; 점멸할 때의 색 기록. player_fill_sprite_colors가 시작 주소 +3부터 4바이트마다 색만 읽는다.
; 8D2Bh에서 시작하면 네 장 모두 색 0(무적), 8D2Ch에서 시작하면 네 장 모두 색 0Ah(몸통 공격)가 된다.
d_player_flash_colours:
    .byte $EC,$F8,$00,$0A,$EC,$F8,$00,$0A,$FC,$F8,$00,$0A,$FC,$F8,$00,$0A ; 2:8D2C  +2, +6, +10, +14가 00h이고 +3, +7, +11, +15가 0Ah

; ---- anim_swim   원본 2:8D3C-8D40h  (원본 파일 4D3Ch, 5바이트)
; 수영 애니메이션: {감기 값, 프레임 4개}. player_st4_swim이 프레임마다 5틱으로 쓴다.
d_anim_swim:
    .byte $05,$38,$3C,$34,$3C                       ; 2:8D3C  감기 값 5 = 색인 1~4를 돈다

; ---- anim_walk   원본 2:8D41-8D45h  (원본 파일 4D41h, 5바이트)
; 걷기 애니메이션: {감기 값, 프레임 4개}. player_st0_walk가 프레임마다 5틱으로 쓴다.
d_anim_walk:
    .byte $05,$00,$04,$08,$04                       ; 2:8D41  감기 값 5 = 색인 1~4를 돈다

; ---- anim_jump   원본 2:8D46-8D49h  (원본 파일 4D46h, 4바이트)
; 점프 애니메이션: {감기 값, 프레임 3개}. player_anim_jump가 쓴다.
d_anim_jump:
    .byte $04,$0C,$0C,$04                           ; 2:8D46  감기 값 4 = 색인 1~3

; ---- anim_jump_time   원본 2:8D4A-8D4Ch  (원본 파일 4D4Ah, 3바이트)
; 점프 프레임의 지속 틱. 색인이 1부터라 첫 바이트 02h는 읽히지 않는다.
; 색인 1이 FFh(255틱)이므로 첫 프레임 0Ch가 점프 내내 유지된다.
d_anim_jump_time:
    .byte $02,$FF,$FF                               ; 2:8D4A  0번은 읽히지 않음. 색인 1, 2 = FFh

; ---- anim_death_time   원본 2:8D4D-8D56h  (원본 파일 4D4Dh, 10바이트)
; 사망 프레임의 지속 틱(땅과 물 공용). 색인은 1부터이다.
; 색인 8이 FFh라서 거기서 사실상 멈춘다. 사망 연출 타이머(5Ah)가 먼저 끝난다.
d_anim_death_time:
    .byte $06,$06,$06,$06,$06,$06,$06,$06,$FF,$FF   ; 2:8D4D  색인 1~7은 6틱, 8~9는 FFh

; ---- anim_death_ground   원본 2:8D57-8D60h  (원본 파일 4D57h, 10바이트)
; 땅에서 사망하는 프레임 목록. 감기 값이 따로 없이 첫 바이트 24h가 감기 값으로 읽힌다.
; 그래서 프레임 24h는 표시되지 않고 28h부터 나온다. 지속 FFh에서 멈추므로 목록 밖까지 가지 않는다.
d_anim_death_ground:
    .byte $24,$28,$2C,$28,$2C,$28,$2C,$28,$30,$30   ; 2:8D57  첫 바이트는 감기 값으로 쓰임. 실제 표시는 28h부터

; ---- anim_death_water   원본 2:8D61-8D6Ah  (원본 파일 4D61h, 10바이트)
; 물에서 사망하는 프레임 목록. 구조는 위와 같고 첫 바이트 40h가 감기 값으로 읽힌다.
; 그래서 프레임 40h와 그 기록 player_frame_recs_death_water_first는 이 경로로는 표시되지 않는다.
d_anim_death_water:
    .byte $40,$44,$48,$44,$48,$44,$48,$44,$4C,$4C   ; 2:8D61  첫 바이트는 감기 값으로 쓰임. 실제 표시는 44h부터

; ---- anim_drawn_in   원본 2:8D6B-8D6Eh  (원본 파일 4D6Bh, 4바이트)
; 지형에 끌려가는 프레임 목록. 첫 바이트 14h는 감기 값으로 읽히고 18h, 1Ch, 20h가 나온다.
d_anim_drawn_in:
    .byte $14,$18,$1C,$20                           ; 2:8D6B  첫 바이트는 감기 값으로 쓰임

; ---- anim_drawn_in_time   원본 2:8D6F-8D73h  (원본 파일 4D6Fh, 5바이트)
; 끌려가는 프레임의 지속 틱. 색인은 1부터라 첫 바이트 02h는 읽히지 않는다. FFh에서 사실상 멈춘다.
d_anim_drawn_in_time:
    .byte $02,$05,$06,$FF,$FF                       ; 2:8D6F  색인 1 = 5틱, 2 = 6틱, 3과 4 = FFh

; ---- tbl_walk_speed_ptr   원본 2:8D74-8D7Fh  (원본 파일 4D74h, 12바이트)
; 이동 속도 단계(g_item_speed_lv)별 속도 표 포인터 6개. 단계 3~5는 같은 표를 가리킨다.
; 걷기와 수영(얕은 물)이 읽는다. 몸통 공격 타이머가 도는 동안에는 단계 대신 3을 쓴다.
d_tbl_walk_speed_ptr:
    .word d_tbl_speed_lv0                           ; 2:8D74  단계 0
    .word d_tbl_speed_lv1                           ; 2:8D76  단계 1
    .word d_tbl_speed_lv2                           ; 2:8D78  단계 2
    .word d_tbl_speed_lv3                           ; 2:8D7A  단계 3, 몸통 공격 중
    .word d_tbl_speed_lv3                           ; 2:8D7C  단계 4
    .word d_tbl_speed_lv3                           ; 2:8D7E  단계 5

; ---- tbl_speed_lv0   원본 2:8D80-8DA3h  (원본 파일 4D80h, 36바이트)
; 속도 단계 0: 방향 0~8마다 {vx, vy} (8.8, 부호 있음). 축마다 01A0h(1.625픽셀/틱).
; 깊은 물(속성 하위 4비트 8)에서는 단계와 관계없이 이 표를 쓴다.
; 대각선도 축마다 같은 속도라 실제로는 약 1.4배 빠르다.
d_tbl_speed_lv0:
    .byte $00,$00,$00,$00                           ; 2:8D80  정지: vx +0.00, vy +0.00
    .byte $A0,$01,$00,$00                           ; 2:8D84  오른쪽: vx +1.62, vy +0.00
    .byte $A0,$01,$60,$FE                           ; 2:8D88  오른쪽 위: vx +1.62, vy -1.62
    .byte $00,$00,$60,$FE                           ; 2:8D8C  위: vx +0.00, vy -1.62
    .byte $60,$FE,$60,$FE                           ; 2:8D90  왼쪽 위: vx -1.62, vy -1.62
    .byte $60,$FE,$00,$00                           ; 2:8D94  왼쪽: vx -1.62, vy +0.00
    .byte $60,$FE,$A0,$01                           ; 2:8D98  왼쪽 아래: vx -1.62, vy +1.62
    .byte $00,$00,$A0,$01                           ; 2:8D9C  아래: vx +0.00, vy +1.62
    .byte $A0,$01,$A0,$01                           ; 2:8DA0  오른쪽 아래: vx +1.62, vy +1.62

; ---- tbl_speed_lv1   원본 2:8DA4-8DC7h  (원본 파일 4DA4h, 36바이트)
; 속도 단계 1: 방향 0~8마다 {vx, vy}. 축마다 02C3h(약 2.76픽셀/틱).
d_tbl_speed_lv1:
    .byte $00,$00,$00,$00                           ; 2:8DA4  정지: vx +0.00, vy +0.00
    .byte $C3,$02,$00,$00                           ; 2:8DA8  오른쪽: vx +2.76, vy +0.00
    .byte $C3,$02,$3D,$FD                           ; 2:8DAC  오른쪽 위: vx +2.76, vy -2.76
    .byte $00,$00,$3D,$FD                           ; 2:8DB0  위: vx +0.00, vy -2.76
    .byte $3D,$FD,$3D,$FD                           ; 2:8DB4  왼쪽 위: vx -2.76, vy -2.76
    .byte $3D,$FD,$00,$00                           ; 2:8DB8  왼쪽: vx -2.76, vy +0.00
    .byte $3D,$FD,$C3,$02                           ; 2:8DBC  왼쪽 아래: vx -2.76, vy +2.76
    .byte $00,$00,$C3,$02                           ; 2:8DC0  아래: vx +0.00, vy +2.76
    .byte $C3,$02,$C3,$02                           ; 2:8DC4  오른쪽 아래: vx +2.76, vy +2.76

; ---- tbl_speed_lv2   원본 2:8DC8-8DEBh  (원본 파일 4DC8h, 36바이트)
; 속도 단계 2: 방향 0~8마다 {vx, vy}. 축마다 0340h(3.25픽셀/틱).
d_tbl_speed_lv2:
    .byte $00,$00,$00,$00                           ; 2:8DC8  정지: vx +0.00, vy +0.00
    .byte $40,$03,$00,$00                           ; 2:8DCC  오른쪽: vx +3.25, vy +0.00
    .byte $40,$03,$C0,$FC                           ; 2:8DD0  오른쪽 위: vx +3.25, vy -3.25
    .byte $00,$00,$C0,$FC                           ; 2:8DD4  위: vx +0.00, vy -3.25
    .byte $C0,$FC,$C0,$FC                           ; 2:8DD8  왼쪽 위: vx -3.25, vy -3.25
    .byte $C0,$FC,$00,$00                           ; 2:8DDC  왼쪽: vx -3.25, vy +0.00
    .byte $C0,$FC,$40,$03                           ; 2:8DE0  왼쪽 아래: vx -3.25, vy +3.25
    .byte $00,$00,$40,$03                           ; 2:8DE4  아래: vx +0.00, vy +3.25
    .byte $40,$03,$40,$03                           ; 2:8DE8  오른쪽 아래: vx +3.25, vy +3.25

; ---- tbl_speed_lv3   원본 2:8DEC-8E0Fh  (원본 파일 4DECh, 36바이트)
; 속도 단계 3 이상과 몸통 공격 중: 방향 0~8마다 {vx, vy}. 축마다 0393h(약 3.57픽셀/틱).
d_tbl_speed_lv3:
    .byte $00,$00,$00,$00                           ; 2:8DEC  정지: vx +0.00, vy +0.00
    .byte $93,$03,$00,$00                           ; 2:8DF0  오른쪽: vx +3.57, vy +0.00
    .byte $93,$03,$6D,$FC                           ; 2:8DF4  오른쪽 위: vx +3.57, vy -3.57
    .byte $00,$00,$6D,$FC                           ; 2:8DF8  위: vx +0.00, vy -3.57
    .byte $6D,$FC,$6D,$FC                           ; 2:8DFC  왼쪽 위: vx -3.57, vy -3.57
    .byte $6D,$FC,$00,$00                           ; 2:8E00  왼쪽: vx -3.57, vy +0.00
    .byte $6D,$FC,$93,$03                           ; 2:8E04  왼쪽 아래: vx -3.57, vy +3.57
    .byte $00,$00,$93,$03                           ; 2:8E08  아래: vx +0.00, vy +3.57
    .byte $93,$03,$93,$03                           ; 2:8E0C  오른쪽 아래: vx +3.57, vy +3.57

; ---- tbl_jump_velocity   원본 2:8E10-8E11h  (원본 파일 4E10h, 2바이트)
; 점프의 첫 높이 속도(8.8). player_load_jump_velocity가 읽고 바로 뒤의 방향별 표로 이어 간다.
d_tbl_jump_velocity:
    .word $0540                                     ; 2:8E10  5.25픽셀/틱. 매 틱 0.375씩 줄어든다

; ---- tbl_player_jump_dir_speed   원본 2:8E12-8E35h  (원본 파일 4E12h, 36바이트)
; 점프 중 수평 속도: 방향 0~8마다 {vx, vy} (8.8). 이륙할 때 한 번 정해진다.
; 한 축은 0249h(약 2.29). 대각선은 x만 절반인 0124h이다. 이동 속도 단계는 영향을 주지 않는다.
d_tbl_player_jump_dir_speed:
    .byte $00,$00,$00,$00                           ; 2:8E12  정지: vx +0.00, vy +0.00
    .byte $49,$02,$00,$00                           ; 2:8E16  오른쪽: vx +2.29, vy +0.00
    .byte $24,$01,$B7,$FD                           ; 2:8E1A  오른쪽 위: vx +1.14, vy -2.29
    .byte $00,$00,$B7,$FD                           ; 2:8E1E  위: vx +0.00, vy -2.29
    .byte $DC,$FE,$B7,$FD                           ; 2:8E22  왼쪽 위: vx -1.14, vy -2.29
    .byte $B7,$FD,$00,$00                           ; 2:8E26  왼쪽: vx -2.29, vy +0.00
    .byte $DC,$FE,$49,$02                           ; 2:8E2A  왼쪽 아래: vx -1.14, vy +2.29
    .byte $00,$00,$49,$02                           ; 2:8E2E  아래: vx +0.00, vy +2.29
    .byte $24,$01,$49,$02                           ; 2:8E32  오른쪽 아래: vx +1.14, vy +2.29

; ---- tbl_shot_orbit_offset   원본 2:9338-9347h  (원본 파일 5338h, 16바이트)
; 무기 4의 회전 탄이 도는 8자리 {상대 y, 상대 x}. 반지름 약 19h. 색인 = 카운터 & 7.
; player_shot_orbit_player가 읽는다. 위에서 시작해 시계 방향이다.
d_tbl_shot_orbit_offset:
    .byte $E7,$00                                   ; 2:9338  위
    .byte $EF,$11                                   ; 2:933A  오른쪽 위
    .byte $00,$19                                   ; 2:933C  오른쪽
    .byte $11,$11                                   ; 2:933E  오른쪽 아래
    .byte $19,$00                                   ; 2:9340  아래
    .byte $11,$EF                                   ; 2:9342  왼쪽 아래
    .byte $00,$E7                                   ; 2:9344  왼쪽
    .byte $EF,$EF                                   ; 2:9346  왼쪽 위

; ---- tbl_shot6_speed   원본 2:9348-9367h  (원본 파일 5348h, 32바이트)
; 무기 6(広)의 발사 순번별 속도 {vy, vx} (8.8). 색인 = g_weapon6_angle & 7.
; 순번은 발사 전에 1 늘어나므로 누른 뒤 첫 발은 [1]이다. player_shot15_init_then_move가 읽는다.
d_tbl_shot6_speed:
    .byte $00,$FD,$00,$FD                           ; 2:9348  [0] vy -3, vx -3
    .byte $00,$F9,$00,$00                           ; 2:934C  [1] vy -7, vx 0
    .byte $00,$F9,$00,$00                           ; 2:9350  [2] vy -7, vx 0
    .byte $00,$FA,$00,$01                           ; 2:9354  [3] vy -6, vx +1
    .byte $00,$FA,$00,$FF                           ; 2:9358  [4] vy -6, vx -1
    .byte $00,$FB,$00,$02                           ; 2:935C  [5] vy -5, vx +2
    .byte $00,$FB,$00,$FE                           ; 2:9360  [6] vy -5, vx -2
    .byte $00,$FD,$00,$03                           ; 2:9364  [7] vy -3, vx +3

; ---- objB_part_rec_95F0   원본 2:95F0-95F6h  (원본 파일 55F0h, 7바이트)
; 조각상의 부품 기록 7바이트. obj_b_load_part(뱅크 1 6160h)가 객체 +20h에 복사한다.
; 형식: {그리기 방식, dy, dx, 높이, 폭, 원본 Y, 원본 X}. 방식 4 = 투명색을 뺀 복사.
d_objB_part_rec_95F0:
    .byte $04,$E0,$00,$20,$10,$40,$40               ; 2:95F0  dy -20h, dx 0, 폭 10h x 높이 20h, 원본 (40h,40h)

; ---- objB_hitbox_rec_95F7   원본 2:95F7-95FCh  (원본 파일 55F7h, 6바이트)
; 조각상의 판정 상자 기록 6바이트. obj_b_load_hitbox(뱅크 1 6184h)가 객체 +50h에 복사한다.
; 형식: {표시, dy, dx, 높이, 폭, 판정 대상}. 앞 5바이트는 +50h~+54h, 마지막은 +56h에 들어간다(+55h는 판정 결과).
; 판정 대상: 0 = 플레이어와 탄, 1 = 플레이어만, 2 = 탄만, 3 = 없음(뱅크 1 7CD5h의 검사 순서로 확인).
d_objB_hitbox_rec_95F7:
    .byte $80,$E0,$00,$20,$10,$00                   ; 2:95F7  dy -20h, 높이 20h, 폭 10h, 플레이어와 탄 모두

; ---- objB_part_rec_9788   원본 2:9788-978Eh  (원본 파일 5788h, 7바이트)
; 얼굴의 부품 0. {방식, dy, dx, 높이, 폭, 원본 Y, 원본 X} 7바이트, obj_b_load_part가 객체 +20h에 복사한다.
; 방식 2 = 배경 저장. 저장하고 나면 방식 7(배경 복원)로 바뀌어 상태 2에서 배경을 되돌리는 데 쓰인다.
d_objB_part_rec_9788:
    .byte $02,$F0,$00,$10,$10,$40,$60               ; 2:9788  배경 저장, dy -10h, 16x16

; ---- objB_part_rec_978F   원본 2:978F-9795h  (원본 파일 578Fh, 7바이트)
; 얼굴의 부품 1(평소 그림). 7바이트 기록인데 obj_b_load_next_part는 8바이트를 객체 +28h에 복사한다.
; 여덟째 칸(+2Fh)에는 다음 기록의 첫 바이트가 들어간다. 아래 두 기록도 같다.
d_objB_part_rec_978F:
    .byte $04,$F0,$00,$10,$10,$40,$60               ; 2:978F  투명 복사, dy -10h, 16x16, 원본 X 60h, Y 40h

; ---- objB_part_rec_9796   원본 2:9796-979Ch  (원본 파일 5796h, 7바이트)
; 얼굴의 부품 2(발사 직전 그림). 객체 +30h에 복사된다.
d_objB_part_rec_9796:
    .byte $04,$F0,$00,$10,$10,$40,$50               ; 2:9796  투명 복사, dy -10h, 16x16, 원본 X 50h, Y 40h

; ---- objB_part_rec_979D   원본 2:979D-97A3h  (원본 파일 579Dh, 7바이트)
; 얼굴의 부품 3. 객체 +38h에 복사된다. 방식 0Ch = 그림 대신 지형 링 버퍼를 타일로 채운다(타일 번호 = 원본 Y 칸).
d_objB_part_rec_979D:
    .byte $0C,$F0,$00,$10,$10,$00,$00               ; 2:979D  타일 0으로 채우기, dy -10h, 16x16 (타일 2x2개)

; ---- objB_hitbox_rec_97A4   원본 2:97A4-97A9h  (원본 파일 57A4h, 6바이트)
; 얼굴의 판정 상자 기록 6바이트. {표시, dy, dx, 높이, 폭, 판정 대상}. obj_b_load_hitbox가 읽는다.
d_objB_hitbox_rec_97A4:
    .byte $80,$F0,$00,$10,$10,$00                   ; 2:97A4  dy -10h, 16x16, 플레이어와 탄 모두

; ---- objB_part_rec_990A   원본 2:990A-9910h  (원본 파일 590Ah, 7바이트)
; 가면의 부품 0(전체 그림). {방식, dy, dx, 높이, 폭, 원본 Y, 원본 X}. obj_b_load_part가 객체 +20h에 복사한다.
d_objB_part_rec_990A:
    .byte $04,$CE,$00,$20,$20,$48,$00               ; 2:990A  투명 복사, dy -32h, 32x32, 원본 X 00h, Y 48h

; ---- objB_part_rec_9911   원본 2:9911-9917h  (원본 파일 5911h, 7바이트)
; 가면의 부품 1(눈동자). 객체 +28h에 복사된다. 원본 X는 objB_mask_eyes_track이 00h, 10h, 20h로 바꾼다.
d_objB_part_rec_9911:
    .byte $04,$D6,$08,$08,$10,$40,$00               ; 2:9911  투명 복사, dy -2Ah, dx 8, 폭 16 x 높이 8, 원본 Y 40h

; ---- objB_part_rec_9918   원본 2:9918-991Eh  (원본 파일 5918h, 7바이트)
; 가면의 부품 2(부서진 그림). 객체 +30h에 복사된다.
d_objB_part_rec_9918:
    .byte $04,$CE,$00,$20,$20,$48,$20               ; 2:9918  투명 복사, dy -32h, 32x32, 원본 X 20h, Y 48h

; ---- objB_hitbox_rec_991F   원본 2:991F-9924h  (원본 파일 591Fh, 6바이트)
; 가면의 판정 상자 기록 6바이트. {표시, dy, dx, 높이, 폭, 판정 대상}. obj_b_load_hitbox가 읽는다.
d_objB_hitbox_rec_991F:
    .byte $80,$CD,$00,$20,$20,$00                   ; 2:991F  dy -33h, 32x32, 플레이어와 탄 모두

; ---- objB_part_rec_9994   원본 2:9994-999Ah  (원본 파일 5994h, 7바이트)
; 숨은 아이템의 부품 0. {방식, dy, dx, 높이, 폭, 원본 Y, 원본 X}. obj_b_load_part가 객체 +20h에 복사한다.
; 방식 0은 아무것도 그리지 않는다(종류 11). 종류 10, 16은 초기화에서 방식을 4로 바꿔 이 그림을 그린다.
d_objB_part_rec_9994:
    .byte $00,$E0,$FC,$20,$20,$50,$E0               ; 2:9994  dy -20h, dx -4, 32x32, 원본 X E0h, Y 50h

; ---- formation02_template   원본 2:9B79-9B7Eh  (원본 파일 5B79h, 6바이트)
; 편대 종류 2의 슬롯 템플릿 {남은 수, 타이머, 간격, 타입, Y, X}. copy6_to_ix가 읽는다.
d_formation02_template:
    .byte $01,$01,$01,$03,$00,$00                   ; 2:9B79  1마리, 1틱 뒤, 타입 03h, Y 0

; ---- formation03_template   원본 2:9C2D-9C32h  (원본 파일 5C2Dh, 6바이트)
; 편대 종류 3의 슬롯 템플릿 {남은 수, 타이머, 간격, 타입, Y, X}. copy6_to_ix가 읽는다.
d_formation03_template:
    .byte $01,$01,$00,$04,$00,$00                   ; 2:9C2D  1마리, 1틱 뒤, 타입 04h, Y 0

; ---- formation04_template   원본 2:9D4A-9D4Fh  (원본 파일 5D4Ah, 6바이트)
; 편대 종류 4의 슬롯 템플릿 {남은 수, 타이머, 간격, 타입, Y, X}. copy6_to_ix가 읽는다.
d_formation04_template:
    .byte $02,$01,$03,$06,$00,$00                   ; 2:9D4A  2마리, 1틱 뒤부터 3틱 간격, 타입 06h, Y 0

; ---- formation05_template   원본 2:9E01-9E06h  (원본 파일 5E01h, 6바이트)
; 편대 종류 5의 슬롯 템플릿 {남은 수, 타이머, 간격, 타입, Y, X}. copy6_to_ix가 읽는다.
d_formation05_template:
    .byte $01,$01,$00,$07,$00,$00                   ; 2:9E01  1마리, 1틱 뒤, 타입 07h, Y 0

; ---- formation06_template   원본 2:9FF1-9FF6h  (원본 파일 5FF1h, 6바이트)
; 편대 종류 6의 슬롯 템플릿 {남은 수, 타이머, 간격, 타입, Y, X}. copy6_to_ix가 읽는다.
d_formation06_template:
    .byte $01,$01,$00,$0A,$00,$00                   ; 2:9FF1  1마리, 1틱 뒤, 타입 0Ah, Y 0

; ---- formation_tpl_A112   원본 3:A112-A117h  (원본 파일 6112h, 6바이트)
; 편대 틀 6바이트. formation_init_common이 슬롯 +00h~+05h에 복사한다.
; 순서(이하 모든 편대 틀 공통): 남은 생성 수, 첫 생성까지 틱, 생성 간격, 객체 타입, Y, X(곧 배치 값으로 덮어씀).
d_formation_tpl_A112:
    .byte $01,$01,$00,$0C,$00,$00                   ; 3:A112  1개, 1틱 뒤, 타입 0Ch, Y 0

; ---- formation_tpl_A318   원본 3:A318-A31Dh  (원본 파일 6318h, 6바이트)
; 편대 틀(형식은 A112h와 같음).
d_formation_tpl_A318:
    .byte $01,$01,$00,$0D,$20,$00                   ; 3:A318  1개, 1틱 뒤, 타입 0Dh, Y 20h

; ---- formation_tpl_A451   원본 3:A451-A456h  (원본 파일 6451h, 6바이트)
; 편대 틀(형식은 A112h와 같음).
d_formation_tpl_A451:
    .byte $01,$01,$00,$0F,$00,$00                   ; 3:A451  1개, 1틱 뒤, 타입 0Fh, Y 0

; ---- formation_tpl_A6B2   원본 3:A6B2-A6B7h  (원본 파일 66B2h, 6바이트)
; 편대 틀(형식은 A112h와 같음).
d_formation_tpl_A6B2:
    .byte $01,$01,$00,$11,$00,$00                   ; 3:A6B2  1개, 1틱 뒤, 타입 11h, Y 0

; ---- formation_tpl_A91F   원본 3:A91F-A924h  (원본 파일 691Fh, 6바이트)
; 편대 틀(형식은 A112h와 같음).
d_formation_tpl_A91F:
    .byte $01,$01,$00,$15,$00,$00                   ; 3:A91F  1개, 1틱 뒤, 타입 15h, Y 0

; ---- formation_tpl_AA76   원본 3:AA76-AA7Bh  (원본 파일 6A76h, 6바이트)
; 편대 슬롯의 처음 6바이트: {남은 수, 타이머, 간격, 타입, Y, X}. copy6_to_ix로 복사한다.
d_formation_tpl_AA76:
    .byte $01,$01,$00,$19,$00,$00                   ; 3:AA76  1마리, 타이머 1틱, 타입 19h, Y = 0. X는 뒤에서 덮어씀

; ---- objA18_param   원본 3:AA9F-AAA9h  (원본 파일 6A9Fh, 11바이트)
; 타입 18h의 이동값 11바이트. obj_load_motion_template이 +07h~+11h에 복사한다.
; {Y 속도(2), X 속도(2), 가속 사용, Y 가속(2), X 가속(2), 그림, 타이머}. 속도와 가속은 8.8, 하위 바이트 먼저.
d_objA18_param:
    .byte $00,$00,$00,$00,$01,$40,$00,$00,$00,$56,$00 ; 3:AA9F  가속 사용, Y 가속 0040h(+0.25), 그림 56h

; ---- objA19_param   원본 3:AAD7-AAE1h  (원본 파일 6AD7h, 11바이트)
; 타입 19h의 이동값 11바이트 (형식은 AA9Fh와 같음).
d_objA19_param:
    .byte $00,$00,$00,$00,$01,$40,$00,$00,$00,$58,$00 ; 3:AAD7  가속 사용, Y 가속 0040h(+0.25), 그림 58h

; ---- objA18_box   원본 3:AAE2-AAE5h  (원본 파일 6AE2h, 4바이트)
; 타입 18h, 19h, 1Ah의 판정 상자 {dY, dX, 높이, 너비}.
d_objA18_box:
    .byte $DD,$F5,$28,$15                           ; 3:AAE2  객체 기준 Y -35~+4, X -11~+9

; ---- objA2F_param   원본 3:AC60-AC6Ah  (원본 파일 6C60h, 11바이트)
; 타입 2Fh의 이동값 11바이트. {Y 속도(2), X 속도(2), 가속 사용, Y 가속(2), X 가속(2), 그림, 타이머}.
d_objA2F_param:
    .byte $00,$FF,$00,$00,$00,$00,$00,$00,$00,$51,$08 ; 3:AC60  Y 속도 FF00h(-1), 그림 51h, 타이머 8틱

; ---- objA2F_box   원본 3:AC6B-AC6Eh  (원본 파일 6C6Bh, 4바이트)
; 타입 2Fh의 판정 상자 {dY, dX, 높이, 너비}.
d_objA2F_box:
    .byte $00,$00,$00,$00                           ; 3:AC6B  크기 0

; ---- objA2D_param   원본 3:ACC6-ACD0h  (원본 파일 6CC6h, 11바이트)
; 타입 2Dh/2Eh의 이동값 11바이트 (형식은 AC60h와 같음).
d_objA2D_param:
    .byte $80,$00,$FF,$05,$01,$00,$00,$40,$00,$4F,$01 ; 3:ACC6  Y 속도 +0.5, X 속도 05FFh(약 +6), 가속 사용, X 가속 0040h, 그림 4Fh

; ---- objA2D_box   원본 3:ACD1-ACD4h  (원본 파일 6CD1h, 4바이트)
; 타입 2Dh/2Eh의 판정 상자 {dY, dX, 높이, 너비}.
d_objA2D_box:
    .byte $F1,$F8,$10,$10                           ; 3:ACD1  객체 기준 Y -15~0, X -8~+7

; ---- objA2D_colour   원본 3:ACF0-ACF0h  (원본 파일 6CF0h, 1바이트)
; 큰 깃털이 깜박일 때의 색 (스프라이트 1개분). anim_colors가 읽는다.
d_objA2D_colour:
    .byte $0C                                       ; 3:ACF0  색 12
    .byte $3A   ; 원본이 표 밖에서 읽는 코드 바이트

; ---- objA3x_box_0   원본 3:AF44-AF47h  (원본 파일 6F44h, 4바이트)
; 타입 39h(보스 1)의 판정 상자 {dY, dX, 높이, 너비}.
d_objA3x_box_0:
    .byte $E1,$F0,$20,$20                           ; 3:AF44  Y -31~0, X -16~+15

; ---- objA3x_box_1   원본 3:AF48-AF4Bh  (원본 파일 6F48h, 4바이트)
; 타입 34h(보스 3)의 판정 상자 {dY, dX, 높이, 너비}.
d_objA3x_box_1:
    .byte $E1,$F7,$20,$13                           ; 3:AF48  Y -31~0, X -9~+9

; ---- objA3x_box_2   원본 3:AF4C-AF4Fh  (원본 파일 6F4Ch, 4바이트)
; 타입 35h(보스 2)의 판정 상자 {dY, dX, 높이, 너비}.
d_objA3x_box_2:
    .byte $E1,$F4,$20,$18                           ; 3:AF4C  Y -31~0, X -12~+11

; ---- objA3x_box_3   원본 3:AF50-AF53h  (원본 파일 6F50h, 4바이트)
; 타입 36h(보스 4)의 판정 상자 {dY, dX, 높이, 너비}.
d_objA3x_box_3:
    .byte $D1,$F4,$30,$1C                           ; 3:AF50  Y -47~0, X -12~+15

; ---- objA3x_box_4   원본 3:AF54-AF57h  (원본 파일 6F54h, 4바이트)
; 타입 37h(보스 5)의 판정 상자 {dY, dX, 높이, 너비}.
d_objA3x_box_4:
    .byte $D1,$F0,$30,$20                           ; 3:AF54  Y -47~0, X -16~+15

; ---- objA3x_box_5   원본 3:AF58-AF5Bh  (원본 파일 6F58h, 4바이트)
; 타입 38h(보스 6)의 판정 상자 {dY, dX, 높이, 너비}. 보스 5의 상자와 같은 값이다.
d_objA3x_box_5:
    .byte $D1,$F0,$30,$20                           ; 3:AF58  Y -47~0, X -16~+15

; ---- tbl_burst_8way   원본 3:B670-B68Fh  (원본 파일 7670h, 32바이트)
; 8방향 탄의 속도 8개. {vx, vy} 워드 두 개씩, 8.8 고정소수점. burst_8way가 읽는다.
; 순서: 아래, 위, 오른쪽, 왼쪽(속력 5.0), 오른쪽 아래, 오른쪽 위, 왼쪽 아래, 왼쪽 위(각 축 038Bh = 약 3.5).
d_tbl_burst_8way:
    .word $0000                                     ; 3:B670  아래: vx = 0
    .word $0500                                     ; 3:B672  vy = +5.0
    .word $0000                                     ; 3:B674  위: vx = 0
    .word $FB00                                     ; 3:B676  vy = -5.0
    .word $0500                                     ; 3:B678  오른쪽: vx = +5.0
    .word $0000                                     ; 3:B67A  vy = 0
    .word $FB00                                     ; 3:B67C  왼쪽: vx = -5.0
    .word $0000                                     ; 3:B67E  vy = 0
    .word $038B                                     ; 3:B680
    .word $038B                                     ; 3:B682
    .word $038B                                     ; 3:B684
    .word $FC75                                     ; 3:B686
    .word $FC75                                     ; 3:B688
    .word $038B                                     ; 3:B68A
    .word $FC75                                     ; 3:B68C
    .word $FC75                                     ; 3:B68E

; ---- objB06_part_rec   원본 3:BE36-BE3Ch  (원본 파일 7E36h, 7바이트)
; 순간이동 블록의 부품 자료 7바이트. {종류 4(투명 복사), dy, dx, 높이 10h, 폭 10h, 원본 Y B0h, 원본 X 70h}.
; obj_b_load_part는 7바이트를, obj_b_load_next_part는 8바이트를 복사한다.
; 따라서 부품 1~3의 여덟째 바이트에는 바로 뒤 BE3Dh의 80h가 들어간다 (이 종류의 그리기에서는 읽지 않음).
d_objB06_part_rec:
    .byte $04,$00,$00,$10,$10,$B0,$70               ; 3:BE36

; ---- objB06_hitbox_rec   원본 3:BE3D-BE42h  (원본 파일 7E3Dh, 6바이트)
; 순간이동 블록의 판정 상자 6바이트. {80h = 상자 하나뿐, dy, dx, 높이 10h, 폭 10h, 판정 종류 0}.
; 판정 종류 0은 탄과 플레이어 모두를 판정한다. obj_b_load_hitbox가 +50h~+54h와 +56h에 넣는다.
d_objB06_hitbox_rec:
    .byte $80,$00,$00,$10,$10,$00                   ; 3:BE3D

; ---- fill_bank3_end   원본 3:BE43-BFFFh  (원본 파일 7E43h, 445바이트)
; 뱅크 3 끝까지의 빈 공간 445바이트 (FFh). 읽는 코드를 찾지 못함.
d_fill_bank3_end:
    .res 445

; ---- tbl_spawn_object_b   원본 9:A130-A161h  (원본 파일 12130h, 50바이트)
; 구역별 객체 B 배치 목록의 주소 25개(색인 = g_area, 0부터).
; 뱅크 1 spawn_list_load가 읽어 g_spawn_list에 넣는다. 뱅크 9가 A000h 창에 있을 때만 유효하다.
; 목록 형식: {워드 = 스크롤 행(bit0-8) | 종류<<10, 매개변수 1바이트}, 행 오름차순. bit9는 읽지 않는다.
; 끝의 FFFFh는 따로 검사하지 않는다. 행 1FFh에는 닿지 않으므로 거기서 진행이 멈춘다.
d_tbl_spawn_object_b:
    .word d_spawn_b_area00                          ; 9:A130  [0] 구역 0(스테이지 1, 1열)
    .word d_spawn_b_area01                          ; 9:A132  [1] 구역 1(스테이지 1, 2열)
    .word d_spawn_b_area02                          ; 9:A134  [2] 구역 2(스테이지 1, 3열)
    .word d_spawn_b_area03                          ; 9:A136  [3] 구역 3(스테이지 2, 1열)
    .word d_spawn_b_area04                          ; 9:A138  [4] 구역 4(스테이지 2, 2열)
    .word d_spawn_b_area05                          ; 9:A13A  [5] 구역 5(스테이지 2, 3열)
    .word d_spawn_b_area06                          ; 9:A13C  [6] 구역 6(스테이지 3, 1열)
    .word d_spawn_b_area07                          ; 9:A13E  [7] 구역 7(스테이지 3, 2열)
    .word d_spawn_b_area08                          ; 9:A140  [8] 구역 8(스테이지 3, 3열)
    .word d_spawn_b_area09                          ; 9:A142  [9] 구역 9(스테이지 4, 1열)
    .word d_spawn_b_area10                          ; 9:A144  [10] 구역 10(스테이지 4, 2열)
    .word d_spawn_b_area11                          ; 9:A146  [11] 구역 11(스테이지 4, 3열)
    .word d_spawn_b_area12                          ; 9:A148  [12] 구역 12(스테이지 5, 1열)
    .word d_spawn_b_area13                          ; 9:A14A  [13] 구역 13(스테이지 5, 2열)
    .word d_spawn_b_area14                          ; 9:A14C  [14] 구역 14(스테이지 5, 3열)
    .word d_spawn_b_area15                          ; 9:A14E  [15] 구역 15(스테이지 6, 1열)
    .word d_spawn_b_area16                          ; 9:A150  [16] 구역 16(스테이지 6, 2열)
    .word d_spawn_b_area17                          ; 9:A152  [17] 구역 17(스테이지 6, 3열)
    .word d_spawn_b_area18                          ; 9:A154  [18] 구역 18(스테이지 1 보스 구역)
    .word d_spawn_b_area19                          ; 9:A156  [19] 구역 19(스테이지 2 보스 구역)
    .word d_spawn_b_area20                          ; 9:A158  [20] 구역 20(스테이지 3 보스 구역)
    .word d_spawn_b_area21                          ; 9:A15A  [21] 구역 21(스테이지 4 보스 구역)
    .word d_spawn_b_area22                          ; 9:A15C  [22] 구역 22(스테이지 5 보스 구역)
    .word d_spawn_b_area23                          ; 9:A15E  [23] 구역 23(스테이지 6 보스 구역)
    .word d_spawn_b_area24                          ; 9:A160  [24] 구역 24

; ---- tbl_formation_object_a   원본 9:A162-A185h  (원본 파일 12162h, 36바이트)
; 구역별 객체 A(적) 편대 목록의 주소 18개(색인 = g_area, 보스 구역은 없음).
; 뱅크 1 formation_list_step이 읽는다. 구역 12h 이상에서는 이 표를 보지 않고 돌아간다.
; 목록 형식: {워드 = 스크롤 행(bit0-8) | 종류<<9, 매개변수 1바이트}. 종류 0(2바이트)이 끝 표시다.
d_tbl_formation_object_a:
    .word d_spawn_a_area00                          ; 9:A162  [0] 구역 0(스테이지 1, 1열)
    .word d_spawn_a_area01                          ; 9:A164  [1] 구역 1(스테이지 1, 2열)
    .word d_spawn_a_area02                          ; 9:A166  [2] 구역 2(스테이지 1, 3열)
    .word d_spawn_a_area03                          ; 9:A168  [3] 구역 3(스테이지 2, 1열)
    .word d_spawn_a_area04                          ; 9:A16A  [4] 구역 4(스테이지 2, 2열)
    .word d_spawn_a_area05                          ; 9:A16C  [5] 구역 5(스테이지 2, 3열)
    .word d_spawn_a_area06                          ; 9:A16E  [6] 구역 6(스테이지 3, 1열)
    .word d_spawn_a_area07                          ; 9:A170  [7] 구역 7(스테이지 3, 2열)
    .word d_spawn_a_area08                          ; 9:A172  [8] 구역 8(스테이지 3, 3열)
    .word d_spawn_a_area09                          ; 9:A174  [9] 구역 9(스테이지 4, 1열)
    .word d_spawn_a_area10                          ; 9:A176  [10] 구역 10(스테이지 4, 2열)
    .word d_spawn_a_area11                          ; 9:A178  [11] 구역 11(스테이지 4, 3열)
    .word d_spawn_a_area12                          ; 9:A17A  [12] 구역 12(스테이지 5, 1열)
    .word d_spawn_a_area13                          ; 9:A17C  [13] 구역 13(스테이지 5, 2열)
    .word d_spawn_a_area14                          ; 9:A17E  [14] 구역 14(스테이지 5, 3열)
    .word d_spawn_a_area15                          ; 9:A180  [15] 구역 15(스테이지 6, 1열)
    .word d_spawn_a_area16                          ; 9:A182  [16] 구역 16(스테이지 6, 2열)
    .word d_spawn_a_area17                          ; 9:A184  [17] 구역 17(스테이지 6, 3열)

; ---- tbl_autospawn_mask   원본 9:A186-A1A9h  (원본 파일 12186h, 36바이트)
; 구역별 자동 출현 마스크의 주소 18개(색인 = g_area).
; 뱅크 1 autospawn_update가 읽는다. 마스크는 스크롤 위치 하위 바이트를 32로 나눈 번호로 1바이트를 고른다.
; 비트의 뜻: 0 = 타입 01h, 1 = 09h, 2 = 0Eh, 3 = 12h, 4 = 13h, 5 = 14h. 켜진 타입이 타이머에 맞춰 나온다.
d_tbl_autospawn_mask:
    .word d_spawn_m_area00                          ; 9:A186  [0] 구역 0(스테이지 1, 1열)
    .word d_spawn_m_area01                          ; 9:A188  [1] 구역 1(스테이지 1, 2열)
    .word d_spawn_m_area02                          ; 9:A18A  [2] 구역 2(스테이지 1, 3열)
    .word d_spawn_m_area03                          ; 9:A18C  [3] 구역 3(스테이지 2, 1열)
    .word d_spawn_m_area04                          ; 9:A18E  [4] 구역 4(스테이지 2, 2열)
    .word d_spawn_m_area05                          ; 9:A190  [5] 구역 5(스테이지 2, 3열)
    .word d_spawn_m_area06                          ; 9:A192  [6] 구역 6(스테이지 3, 1열)
    .word d_spawn_m_area07                          ; 9:A194  [7] 구역 7(스테이지 3, 2열)
    .word d_spawn_m_area08                          ; 9:A196  [8] 구역 8(스테이지 3, 3열)
    .word d_spawn_m_area09                          ; 9:A198  [9] 구역 9(스테이지 4, 1열)
    .word d_spawn_m_area10                          ; 9:A19A  [10] 구역 10(스테이지 4, 2열)
    .word d_spawn_m_area11                          ; 9:A19C  [11] 구역 11(스테이지 4, 3열)
    .word d_spawn_m_area12                          ; 9:A19E  [12] 구역 12(스테이지 5, 1열)
    .word d_spawn_m_area13                          ; 9:A1A0  [13] 구역 13(스테이지 5, 2열)
    .word d_spawn_m_area14                          ; 9:A1A2  [14] 구역 14(스테이지 5, 3열)
    .word d_spawn_m_area15                          ; 9:A1A4  [15] 구역 15(스테이지 6, 1열)
    .word d_spawn_m_area16                          ; 9:A1A6  [16] 구역 16(스테이지 6, 2열)
    .word d_spawn_m_area17                          ; 9:A1A8  [17] 구역 17(스테이지 6, 3열)

; ---- spawn_b_area00   원본 9:A1AA-A1D2h  (원본 파일 121AAh, 41바이트)
; 구역 0(스테이지 1, 1열)의 객체 B 배치 목록. {스크롤 행 | 종류<<10, 매개변수} 3바이트씩, FFFFh로 끝.
; 넷째 항목(행 1, 종류 0)은 행 순서가 어긋나 지나쳐 버린다. 앞의 세 항목 뒤에 있어 나오지 않는다.
d_spawn_b_area00:
    .byte $0A,$30,$C8                               ; 9:A1AA  행 10: 객체 B 12(입 벌린 얼굴), 매개변수 C8h
    .byte $14,$3C,$21                               ; 9:A1AD  행 20: 객체 B 15(새 조각상), 매개변수 21h
    .byte $26,$34,$96                               ; 9:A1B0  행 38: 객체 B 13(입 벌린 얼굴), 매개변수 96h
    .byte $01,$00,$D8                               ; 9:A1B3  행 1: 객체 B 0(?), 매개변수 D8h - 순서가 어긋나 나오지 않음
    .byte $3C,$30,$28                               ; 9:A1B6  행 60: 객체 B 12(입 벌린 얼굴), 매개변수 28h
    .byte $44,$30,$C8                               ; 9:A1B9  행 68: 객체 B 12(입 벌린 얼굴), 매개변수 C8h
    .byte $4C,$34,$29                               ; 9:A1BC  행 76: 객체 B 13(입 벌린 얼굴), 매개변수 29h
    .byte $4E,$30,$68                               ; 9:A1BF  행 78: 객체 B 12(입 벌린 얼굴), 매개변수 68h
    .byte $56,$34,$82                               ; 9:A1C2  행 86: 객체 B 13(입 벌린 얼굴), 매개변수 82h
    .byte $5C,$30,$D8                               ; 9:A1C5  행 92: 객체 B 12(입 벌린 얼굴), 매개변수 D8h
    .byte $68,$34,$2E                               ; 9:A1C8  행 104: 객체 B 13(입 벌린 얼굴), 매개변수 2Eh
    .byte $80,$3C,$B2                               ; 9:A1CB  행 128: 객체 B 15(새 조각상), 매개변수 B2h
    .byte $A0,$08,$17                               ; 9:A1CE  행 160: 객체 B 2(문(숨은 영목)), 매개변수 17h
    .byte $FF,$FF                                   ; 9:A1D1  끝

; ---- spawn_b_area01   원본 9:A1D3-A20Ah  (원본 파일 121D3h, 56바이트)
; 구역 1(스테이지 1, 2열)의 객체 B 배치 목록. {스크롤 행 | 종류<<10, 매개변수} 3바이트씩, FFFFh로 끝.
d_spawn_b_area01:
    .byte $14,$04,$0E                               ; 9:A1D3  행 20: 객체 B 1(스프라이트 가림막), 매개변수 0Eh
    .byte $26,$34,$91                               ; 9:A1D6  행 38: 객체 B 13(입 벌린 얼굴), 매개변수 91h
    .byte $36,$34,$29                               ; 9:A1D9  행 54: 객체 B 13(입 벌린 얼굴), 매개변수 29h
    .byte $40,$30,$C8                               ; 9:A1DC  행 64: 객체 B 12(입 벌린 얼굴), 매개변수 C8h
    .byte $50,$3C,$40                               ; 9:A1DF  행 80: 객체 B 15(새 조각상), 매개변수 40h
    .byte $52,$34,$A4                               ; 9:A1E2  행 82: 객체 B 13(입 벌린 얼굴), 매개변수 A4h
    .byte $5E,$28,$20                               ; 9:A1E5  행 94: 객체 B 10(숨은 아이템), 매개변수 20h
    .byte $63,$34,$6B                               ; 9:A1E8  행 99: 객체 B 13(입 벌린 얼굴), 매개변수 6Bh
    .byte $64,$10,$03                               ; 9:A1EB  행 100: 객체 B 4(보스 구역 입구 문), 매개변수 03h
    .byte $6C,$30,$28                               ; 9:A1EE  행 108: 객체 B 12(입 벌린 얼굴), 매개변수 28h
    .byte $6E,$30,$68                               ; 9:A1F1  행 110: 객체 B 12(입 벌린 얼굴), 매개변수 68h
    .byte $76,$34,$85                               ; 9:A1F4  행 118: 객체 B 13(입 벌린 얼굴), 매개변수 85h
    .byte $80,$34,$C9                               ; 9:A1F7  행 128: 객체 B 13(입 벌린 얼굴), 매개변수 C9h
    .byte $84,$0C,$1D                               ; 9:A1FA  행 132: 객체 B 3(문(보스의 영목)), 매개변수 1Dh
    .byte $94,$30,$C8                               ; 9:A1FD  행 148: 객체 B 12(입 벌린 얼굴), 매개변수 C8h
    .byte $AE,$34,$29                               ; 9:A200  행 174: 객체 B 13(입 벌린 얼굴), 매개변수 29h
    .byte $B2,$30,$48                               ; 9:A203  행 178: 객체 B 12(입 벌린 얼굴), 매개변수 48h
    .byte $B6,$28,$C6                               ; 9:A206  행 182: 객체 B 10(숨은 아이템), 매개변수 C6h
    .byte $FF,$FF                                   ; 9:A209  끝

; ---- spawn_b_area02   원본 9:A20B-A242h  (원본 파일 1220Bh, 56바이트)
; 구역 2(스테이지 1, 3열)의 객체 B 배치 목록. {스크롤 행 | 종류<<10, 매개변수} 3바이트씩, FFFFh로 끝.
d_spawn_b_area02:
    .byte $02,$30,$58                               ; 9:A20B  행 2: 객체 B 12(입 벌린 얼굴), 매개변수 58h
    .byte $04,$34,$56                               ; 9:A20E  행 4: 객체 B 13(입 벌린 얼굴), 매개변수 56h
    .byte $15,$40,$20                               ; 9:A211  행 21: 객체 B 16(숨은 아이템), 매개변수 20h
    .byte $28,$3C,$83                               ; 9:A214  행 40: 객체 B 15(새 조각상), 매개변수 83h
    .byte $3A,$34,$24                               ; 9:A217  행 58: 객체 B 13(입 벌린 얼굴), 매개변수 24h
    .byte $3A,$30,$D8                               ; 9:A21A  행 58: 객체 B 12(입 벌린 얼굴), 매개변수 D8h
    .byte $42,$34,$CA                               ; 9:A21D  행 66: 객체 B 13(입 벌린 얼굴), 매개변수 CAh
    .byte $44,$30,$28                               ; 9:A220  행 68: 객체 B 12(입 벌린 얼굴), 매개변수 28h
    .byte $46,$30,$58                               ; 9:A223  행 70: 객체 B 12(입 벌린 얼굴), 매개변수 58h
    .byte $4E,$34,$85                               ; 9:A226  행 78: 객체 B 13(입 벌린 얼굴), 매개변수 85h
    .byte $6A,$34,$8D                               ; 9:A229  행 106: 객체 B 13(입 벌린 얼굴), 매개변수 8Dh
    .byte $6A,$30,$D8                               ; 9:A22C  행 106: 객체 B 12(입 벌린 얼굴), 매개변수 D8h
    .byte $90,$30,$28                               ; 9:A22F  행 144: 객체 B 12(입 벌린 얼굴), 매개변수 28h
    .byte $92,$30,$88                               ; 9:A232  행 146: 객체 B 12(입 벌린 얼굴), 매개변수 88h
    .byte $9A,$30,$D8                               ; 9:A235  행 154: 객체 B 12(입 벌린 얼굴), 매개변수 D8h
    .byte $A2,$30,$28                               ; 9:A238  행 162: 객체 B 12(입 벌린 얼굴), 매개변수 28h
    .byte $B6,$30,$58                               ; 9:A23B  행 182: 객체 B 12(입 벌린 얼굴), 매개변수 58h
    .byte $B8,$30,$88                               ; 9:A23E  행 184: 객체 B 12(입 벌린 얼굴), 매개변수 88h
    .byte $FF,$FF                                   ; 9:A241  끝

; ---- spawn_b_area18   원본 9:A243-A247h  (원본 파일 12243h, 5바이트)
; 구역 18(스테이지 1 보스 구역)의 객체 B 배치 목록. {스크롤 행 | 종류<<10, 매개변수} 3바이트씩, FFFFh로 끝.
; 보스 구역의 출구만 있다. 매개변수는 tbl_gate_dest의 번호다.
d_spawn_b_area18:
    .byte $26,$14,$06                               ; 9:A243  행 38: 객체 B 5(보스 구역 출구), 매개변수 06h
    .byte $FF,$FF                                   ; 9:A246  끝

; ---- spawn_b_area19   원본 9:A248-A24Ch  (원본 파일 12248h, 5바이트)
; 구역 19(스테이지 2 보스 구역)의 객체 B 배치 목록. {스크롤 행 | 종류<<10, 매개변수} 3바이트씩, FFFFh로 끝.
; 보스 구역의 출구만 있다. 매개변수는 tbl_gate_dest의 번호다.
d_spawn_b_area19:
    .byte $26,$14,$07                               ; 9:A248  행 38: 객체 B 5(보스 구역 출구), 매개변수 07h
    .byte $FF,$FF                                   ; 9:A24B  끝

; ---- spawn_b_area20   원본 9:A24D-A254h  (원본 파일 1224Dh, 8바이트)
; 구역 20(스테이지 3 보스 구역)의 객체 B 배치 목록. {스크롤 행 | 종류<<10, 매개변수} 3바이트씩, FFFFh로 끝.
; 보스 구역의 출구만 있다. 매개변수는 tbl_gate_dest의 번호다.
d_spawn_b_area20:
    .byte $26,$14,$08                               ; 9:A24D  행 38: 객체 B 5(보스 구역 출구), 매개변수 08h
    .byte $26,$14,$0B                               ; 9:A250  행 38: 객체 B 5(보스 구역 출구), 매개변수 0Bh
    .byte $FF,$FF                                   ; 9:A253  끝

; ---- spawn_b_area21   원본 9:A255-A259h  (원본 파일 12255h, 5바이트)
; 구역 21(스테이지 4 보스 구역)의 객체 B 배치 목록. {스크롤 행 | 종류<<10, 매개변수} 3바이트씩, FFFFh로 끝.
; 보스 구역의 출구만 있다. 매개변수는 tbl_gate_dest의 번호다.
d_spawn_b_area21:
    .byte $26,$14,$09                               ; 9:A255  행 38: 객체 B 5(보스 구역 출구), 매개변수 09h
    .byte $FF,$FF                                   ; 9:A258  끝

; ---- spawn_b_area22   원본 9:A25A-A261h  (원본 파일 1225Ah, 8바이트)
; 구역 22(스테이지 5 보스 구역)의 객체 B 배치 목록. {스크롤 행 | 종류<<10, 매개변수} 3바이트씩, FFFFh로 끝.
; 보스 구역의 출구만 있다. 매개변수는 tbl_gate_dest의 번호다.
d_spawn_b_area22:
    .byte $26,$14,$0A                               ; 9:A25A  행 38: 객체 B 5(보스 구역 출구), 매개변수 0Ah
    .byte $26,$14,$0C                               ; 9:A25D  행 38: 객체 B 5(보스 구역 출구), 매개변수 0Ch
    .byte $FF,$FF                                   ; 9:A260  끝

; ---- spawn_b_area23   원본 9:A262-A266h  (원본 파일 12262h, 5바이트)
; 구역 23(스테이지 6 보스 구역)의 객체 B 배치 목록. {스크롤 행 | 종류<<10, 매개변수} 3바이트씩, FFFFh로 끝.
; 보스 구역의 출구만 있다. 매개변수는 tbl_gate_dest의 번호다.
d_spawn_b_area23:
    .byte $26,$14,$0D                               ; 9:A262  행 38: 객체 B 5(보스 구역 출구), 매개변수 0Dh
    .byte $FF,$FF                                   ; 9:A265  끝

; ---- spawn_b_area24   원본 9:A267-A268h  (원본 파일 12267h, 2바이트)
; 구역 24의 객체 B 배치 목록. {스크롤 행 | 종류<<10, 매개변수} 3바이트씩, FFFFh로 끝.
; 빈 목록이다. 이 구역은 tbl_gate_dest의 14~17번이 가리킨다.
d_spawn_b_area24:
    .byte $FF,$FF                                   ; 9:A267  끝

; ---- tbl_gate_dest   원본 9:A269-A2D4h  (원본 파일 12269h, 108바이트)
; 관문 목적지 18개. 6바이트씩: {구역, 스크롤 행(워드), y, x, 점프 높이}.
; 뱅크 1 gate_warp_by_index가 번호 x 6으로 찾아 g_restart_area부터 복사하고 g_restart_flag bit7을 켠다.
; 0~5번은 보스 구역 입구, 6~13번은 보스 구역 출구(스테이지 지도의 화살표)다. 14~17번은 빈 구역 24로 간다.
d_tbl_gate_dest:
    .byte $14,$1F,$00,$90,$80,$00                   ; 9:A269  [0] → 구역 20(스테이지 3 보스 구역), 스크롤 행 31, y 90h, x 80h, 높이 0
    .byte $13,$1F,$00,$90,$80,$00                   ; 9:A26F  [1] → 구역 19(스테이지 2 보스 구역), 스크롤 행 31, y 90h, x 80h, 높이 0
    .byte $17,$1F,$00,$90,$80,$00                   ; 9:A275  [2] → 구역 23(스테이지 6 보스 구역), 스크롤 행 31, y 90h, x 80h, 높이 0
    .byte $12,$1F,$00,$90,$80,$00                   ; 9:A27B  [3] → 구역 18(스테이지 1 보스 구역), 스크롤 행 31, y 90h, x 80h, 높이 0
    .byte $15,$1F,$00,$90,$80,$00                   ; 9:A281  [4] → 구역 21(스테이지 4 보스 구역), 스크롤 행 31, y 90h, x 80h, 높이 0
    .byte $16,$1F,$00,$90,$80,$00                   ; 9:A287  [5] → 구역 22(스테이지 5 보스 구역), 스크롤 행 31, y 90h, x 80h, 높이 0
    .byte $04,$1F,$00,$90,$80,$00                   ; 9:A28D  [6] → 구역 4(스테이지 2, 2열), 스크롤 행 31, y 90h, x 80h, 높이 0
    .byte $07,$1F,$00,$90,$80,$00                   ; 9:A293  [7] → 구역 7(스테이지 3, 2열), 스크롤 행 31, y 90h, x 80h, 높이 0
    .byte $0A,$1F,$00,$90,$80,$00                   ; 9:A299  [8] → 구역 10(스테이지 4, 2열), 스크롤 행 31, y 90h, x 80h, 높이 0
    .byte $0D,$1F,$00,$90,$80,$00                   ; 9:A29F  [9] → 구역 13(스테이지 5, 2열), 스크롤 행 31, y 90h, x 80h, 높이 0
    .byte $10,$1F,$00,$90,$80,$00                   ; 9:A2A5  [10] → 구역 16(스테이지 6, 2열), 스크롤 행 31, y 90h, x 80h, 높이 0
    .byte $01,$1F,$00,$90,$80,$00                   ; 9:A2AB  [11] → 구역 1(스테이지 1, 2열), 스크롤 행 31, y 90h, x 80h, 높이 0
    .byte $04,$1F,$00,$90,$80,$00                   ; 9:A2B1  [12] → 구역 4(스테이지 2, 2열), 스크롤 행 31, y 90h, x 80h, 높이 0
    .byte $0A,$1F,$00,$90,$80,$00                   ; 9:A2B7  [13] → 구역 10(스테이지 4, 2열), 스크롤 행 31, y 90h, x 80h, 높이 0
    .byte $18,$1F,$00,$90,$80,$00                   ; 9:A2BD  [14] → 구역 24, 스크롤 행 31, y 90h, x 80h, 높이 0
    .byte $18,$1F,$00,$90,$80,$00                   ; 9:A2C3  [15] → 구역 24, 스크롤 행 31, y 90h, x 80h, 높이 0
    .byte $18,$1F,$00,$90,$80,$00                   ; 9:A2C9  [16] → 구역 24, 스크롤 행 31, y 90h, x 80h, 높이 0
    .byte $18,$1F,$00,$90,$80,$00                   ; 9:A2CF  [17] → 구역 24, 스크롤 행 31, y 90h, x 80h, 높이 0

; ---- spawn_b_area03   원본 9:A2D5-A309h  (원본 파일 122D5h, 53바이트)
; 구역 3(스테이지 2, 1열)의 객체 B 배치 목록. {스크롤 행 | 종류<<10, 매개변수} 3바이트씩, FFFFh로 끝.
d_spawn_b_area03:
    .byte $0A,$30,$B8                               ; 9:A2D5  행 10: 객체 B 12(입 벌린 얼굴), 매개변수 B8h
    .byte $14,$34,$21                               ; 9:A2D8  행 20: 객체 B 13(입 벌린 얼굴), 매개변수 21h
    .byte $1C,$30,$D8                               ; 9:A2DB  행 28: 객체 B 12(입 벌린 얼굴), 매개변수 D8h
    .byte $2A,$30,$D8                               ; 9:A2DE  행 42: 객체 B 12(입 벌린 얼굴), 매개변수 D8h
    .byte $5A,$34,$21                               ; 9:A2E1  행 90: 객체 B 13(입 벌린 얼굴), 매개변수 21h
    .byte $5E,$34,$2B                               ; 9:A2E4  행 94: 객체 B 13(입 벌린 얼굴), 매개변수 2Bh
    .byte $74,$10,$01                               ; 9:A2E7  행 116: 객체 B 4(보스 구역 입구 문), 매개변수 01h
    .byte $77,$30,$D8                               ; 9:A2EA  행 119: 객체 B 12(입 벌린 얼굴), 매개변수 D8h
    .byte $84,$30,$B8                               ; 9:A2ED  행 132: 객체 B 12(입 벌린 얼굴), 매개변수 B8h
    .byte $87,$34,$34                               ; 9:A2F0  행 135: 객체 B 13(입 벌린 얼굴), 매개변수 34h
    .byte $8E,$30,$D8                               ; 9:A2F3  행 142: 객체 B 12(입 벌린 얼굴), 매개변수 D8h
    .byte $9A,$30,$28                               ; 9:A2F6  행 154: 객체 B 12(입 벌린 얼굴), 매개변수 28h
    .byte $9C,$34,$22                               ; 9:A2F9  행 156: 객체 B 13(입 벌린 얼굴), 매개변수 22h
    .byte $A8,$30,$28                               ; 9:A2FC  행 168: 객체 B 12(입 벌린 얼굴), 매개변수 28h
    .byte $B2,$30,$A8                               ; 9:A2FF  행 178: 객체 B 12(입 벌린 얼굴), 매개변수 A8h
    .byte $B8,$34,$D4                               ; 9:A302  행 184: 객체 B 13(입 벌린 얼굴), 매개변수 D4h
    .byte $BE,$30,$58                               ; 9:A305  행 190: 객체 B 12(입 벌린 얼굴), 매개변수 58h
    .byte $FF,$FF                                   ; 9:A308  끝

; ---- spawn_b_area04   원본 9:A30A-A33Bh  (원본 파일 1230Ah, 50바이트)
; 구역 4(스테이지 2, 2열)의 객체 B 배치 목록. {스크롤 행 | 종류<<10, 매개변수} 3바이트씩, FFFFh로 끝.
d_spawn_b_area04:
    .byte $14,$04,$0F                               ; 9:A30A  행 20: 객체 B 1(스프라이트 가림막), 매개변수 0Fh
    .byte $36,$34,$23                               ; 9:A30D  행 54: 객체 B 13(입 벌린 얼굴), 매개변수 23h
    .byte $44,$30,$48                               ; 9:A310  행 68: 객체 B 12(입 벌린 얼굴), 매개변수 48h
    .byte $58,$30,$98                               ; 9:A313  행 88: 객체 B 12(입 벌린 얼굴), 매개변수 98h
    .byte $5B,$34,$D1                               ; 9:A316  행 91: 객체 B 13(입 벌린 얼굴), 매개변수 D1h
    .byte $68,$30,$28                               ; 9:A319  행 104: 객체 B 12(입 벌린 얼굴), 매개변수 28h
    .byte $6C,$30,$B8                               ; 9:A31C  행 108: 객체 B 12(입 벌린 얼굴), 매개변수 B8h
    .byte $75,$34,$D6                               ; 9:A31F  행 117: 객체 B 13(입 벌린 얼굴), 매개변수 D6h
    .byte $9A,$28,$A7                               ; 9:A322  행 154: 객체 B 10(숨은 아이템), 매개변수 A7h
    .byte $9C,$30,$38                               ; 9:A325  행 156: 객체 B 12(입 벌린 얼굴), 매개변수 38h
    .byte $A2,$30,$98                               ; 9:A328  행 162: 객체 B 12(입 벌린 얼굴), 매개변수 98h
    .byte $AA,$30,$D8                               ; 9:A32B  행 170: 객체 B 12(입 벌린 얼굴), 매개변수 D8h
    .byte $AC,$30,$38                               ; 9:A32E  행 172: 객체 B 12(입 벌린 얼굴), 매개변수 38h
    .byte $AF,$30,$58                               ; 9:A331  행 175: 객체 B 12(입 벌린 얼굴), 매개변수 58h
    .byte $B7,$30,$A8                               ; 9:A334  행 183: 객체 B 12(입 벌린 얼굴), 매개변수 A8h
    .byte $BC,$34,$3E                               ; 9:A337  행 188: 객체 B 13(입 벌린 얼굴), 매개변수 3Eh
    .byte $FF,$FF                                   ; 9:A33A  끝

; ---- spawn_b_area05   원본 9:A33C-A361h  (원본 파일 1233Ch, 38바이트)
; 구역 5(스테이지 2, 3열)의 객체 B 배치 목록. {스크롤 행 | 종류<<10, 매개변수} 3바이트씩, FFFFh로 끝.
d_spawn_b_area05:
    .byte $2A,$28,$81                               ; 9:A33C  행 42: 객체 B 10(숨은 아이템), 매개변수 81h
    .byte $3C,$3C,$D1                               ; 9:A33F  행 60: 객체 B 15(새 조각상), 매개변수 D1h
    .byte $40,$34,$51                               ; 9:A342  행 64: 객체 B 13(입 벌린 얼굴), 매개변수 51h
    .byte $47,$30,$28                               ; 9:A345  행 71: 객체 B 12(입 벌린 얼굴), 매개변수 28h
    .byte $4E,$30,$D8                               ; 9:A348  행 78: 객체 B 12(입 벌린 얼굴), 매개변수 D8h
    .byte $50,$34,$D6                               ; 9:A34B  행 80: 객체 B 13(입 벌린 얼굴), 매개변수 D6h
    .byte $54,$3C,$20                               ; 9:A34E  행 84: 객체 B 15(새 조각상), 매개변수 20h
    .byte $60,$0C,$1B                               ; 9:A351  행 96: 객체 B 3(문(보스의 영목)), 매개변수 1Bh
    .byte $75,$40,$21                               ; 9:A354  행 117: 객체 B 16(숨은 아이템), 매개변수 21h
    .byte $93,$34,$D5                               ; 9:A357  행 147: 객체 B 13(입 벌린 얼굴), 매개변수 D5h
    .byte $AC,$08,$15                               ; 9:A35A  행 172: 객체 B 2(문(숨은 영목)), 매개변수 15h
    .byte $B0,$34,$89                               ; 9:A35D  행 176: 객체 B 13(입 벌린 얼굴), 매개변수 89h
    .byte $FF,$FF                                   ; 9:A360  끝

; ---- spawn_b_area06   원본 9:A362-A3A5h  (원본 파일 12362h, 68바이트)
; 구역 6(스테이지 3, 1열)의 객체 B 배치 목록. {스크롤 행 | 종류<<10, 매개변수} 3바이트씩, FFFFh로 끝.
d_spawn_b_area06:
    .byte $22,$34,$66                               ; 9:A362  행 34: 객체 B 13(입 벌린 얼굴), 매개변수 66h
    .byte $22,$30,$78                               ; 9:A365  행 34: 객체 B 12(입 벌린 얼굴), 매개변수 78h
    .byte $29,$30,$98                               ; 9:A368  행 41: 객체 B 12(입 벌린 얼굴), 매개변수 98h
    .byte $2E,$30,$58                               ; 9:A36B  행 46: 객체 B 12(입 벌린 얼굴), 매개변수 58h
    .byte $2E,$30,$88                               ; 9:A36E  행 46: 객체 B 12(입 벌린 얼굴), 매개변수 88h
    .byte $35,$30,$B8                               ; 9:A371  행 53: 객체 B 12(입 벌린 얼굴), 매개변수 B8h
    .byte $3A,$34,$D1                               ; 9:A374  행 58: 객체 B 13(입 벌린 얼굴), 매개변수 D1h
    .byte $3E,$30,$48                               ; 9:A377  행 62: 객체 B 12(입 벌린 얼굴), 매개변수 48h
    .byte $4E,$30,$28                               ; 9:A37A  행 78: 객체 B 12(입 벌린 얼굴), 매개변수 28h
    .byte $52,$34,$8D                               ; 9:A37D  행 82: 객체 B 13(입 벌린 얼굴), 매개변수 8Dh
    .byte $54,$10,$00                               ; 9:A380  행 84: 객체 B 4(보스 구역 입구 문), 매개변수 00h
    .byte $78,$30,$D8                               ; 9:A383  행 120: 객체 B 12(입 벌린 얼굴), 매개변수 D8h
    .byte $7A,$34,$D4                               ; 9:A386  행 122: 객체 B 13(입 벌린 얼굴), 매개변수 D4h
    .byte $7C,$34,$46                               ; 9:A389  행 124: 객체 B 13(입 벌린 얼굴), 매개변수 46h
    .byte $86,$30,$28                               ; 9:A38C  행 134: 객체 B 12(입 벌린 얼굴), 매개변수 28h
    .byte $88,$34,$3D                               ; 9:A38F  행 136: 객체 B 13(입 벌린 얼굴), 매개변수 3Dh
    .byte $9E,$34,$66                               ; 9:A392  행 158: 객체 B 13(입 벌린 얼굴), 매개변수 66h
    .byte $A0,$30,$D8                               ; 9:A395  행 160: 객체 B 12(입 벌린 얼굴), 매개변수 D8h
    .byte $A2,$30,$D8                               ; 9:A398  행 162: 객체 B 12(입 벌린 얼굴), 매개변수 D8h
    .byte $AA,$30,$28                               ; 9:A39B  행 170: 객체 B 12(입 벌린 얼굴), 매개변수 28h
    .byte $AC,$30,$68                               ; 9:A39E  행 172: 객체 B 12(입 벌린 얼굴), 매개변수 68h
    .byte $AE,$34,$65                               ; 9:A3A1  행 174: 객체 B 13(입 벌린 얼굴), 매개변수 65h
    .byte $FF,$FF                                   ; 9:A3A4  끝

; ---- spawn_b_area07   원본 9:A3A6-A3DDh  (원본 파일 123A6h, 56바이트)
; 구역 7(스테이지 3, 2열)의 객체 B 배치 목록. {스크롤 행 | 종류<<10, 매개변수} 3바이트씩, FFFFh로 끝.
d_spawn_b_area07:
    .byte $14,$04,$10                               ; 9:A3A6  행 20: 객체 B 1(스프라이트 가림막), 매개변수 10h
    .byte $2E,$30,$48                               ; 9:A3A9  행 46: 객체 B 12(입 벌린 얼굴), 매개변수 48h
    .byte $4A,$34,$86                               ; 9:A3AC  행 74: 객체 B 13(입 벌린 얼굴), 매개변수 86h
    .byte $4A,$30,$D8                               ; 9:A3AF  행 74: 객체 B 12(입 벌린 얼굴), 매개변수 D8h
    .byte $5E,$34,$2A                               ; 9:A3B2  행 94: 객체 B 13(입 벌린 얼굴), 매개변수 2Ah
    .byte $6C,$30,$D8                               ; 9:A3B5  행 108: 객체 B 12(입 벌린 얼굴), 매개변수 D8h
    .byte $6F,$34,$DB                               ; 9:A3B8  행 111: 객체 B 13(입 벌린 얼굴), 매개변수 DBh
    .byte $72,$34,$8D                               ; 9:A3BB  행 114: 객체 B 13(입 벌린 얼굴), 매개변수 8Dh
    .byte $7D,$34,$2E                               ; 9:A3BE  행 125: 객체 B 13(입 벌린 얼굴), 매개변수 2Eh
    .byte $7D,$34,$DD                               ; 9:A3C1  행 125: 객체 B 13(입 벌린 얼굴), 매개변수 DDh
    .byte $7F,$18,$71                               ; 9:A3C4  행 127: 객체 B 6(순간이동 블록), 매개변수 71h
    .byte $92,$28,$88                               ; 9:A3C7  행 146: 객체 B 10(숨은 아이템), 매개변수 88h
    .byte $95,$34,$3D                               ; 9:A3CA  행 149: 객체 B 13(입 벌린 얼굴), 매개변수 3Dh
    .byte $9C,$08,$14                               ; 9:A3CD  행 156: 객체 B 2(문(숨은 영목)), 매개변수 14h
    .byte $AA,$30,$48                               ; 9:A3D0  행 170: 객체 B 12(입 벌린 얼굴), 매개변수 48h
    .byte $B4,$28,$C2                               ; 9:A3D3  행 180: 객체 B 10(숨은 아이템), 매개변수 C2h
    .byte $B8,$30,$28                               ; 9:A3D6  행 184: 객체 B 12(입 벌린 얼굴), 매개변수 28h
    .byte $BE,$30,$B8                               ; 9:A3D9  행 190: 객체 B 12(입 벌린 얼굴), 매개변수 B8h
    .byte $FF,$FF                                   ; 9:A3DC  끝

; ---- spawn_b_area08   원본 9:A3DE-A41Bh  (원본 파일 123DEh, 62바이트)
; 구역 8(스테이지 3, 3열)의 객체 B 배치 목록. {스크롤 행 | 종류<<10, 매개변수} 3바이트씩, FFFFh로 끝.
d_spawn_b_area08:
    .byte $29,$30,$88                               ; 9:A3DE  행 41: 객체 B 12(입 벌린 얼굴), 매개변수 88h
    .byte $34,$30,$48                               ; 9:A3E1  행 52: 객체 B 12(입 벌린 얼굴), 매개변수 48h
    .byte $38,$30,$48                               ; 9:A3E4  행 56: 객체 B 12(입 벌린 얼굴), 매개변수 48h
    .byte $3A,$30,$58                               ; 9:A3E7  행 58: 객체 B 12(입 벌린 얼굴), 매개변수 58h
    .byte $44,$30,$D8                               ; 9:A3EA  행 68: 객체 B 12(입 벌린 얼굴), 매개변수 D8h
    .byte $48,$34,$D9                               ; 9:A3ED  행 72: 객체 B 13(입 벌린 얼굴), 매개변수 D9h
    .byte $5A,$30,$58                               ; 9:A3F0  행 90: 객체 B 12(입 벌린 얼굴), 매개변수 58h
    .byte $5A,$34,$8D                               ; 9:A3F3  행 90: 객체 B 13(입 벌린 얼굴), 매개변수 8Dh
    .byte $70,$3C,$20                               ; 9:A3F6  행 112: 객체 B 15(새 조각상), 매개변수 20h
    .byte $74,$0C,$1A                               ; 9:A3F9  행 116: 객체 B 3(문(보스의 영목)), 매개변수 1Ah
    .byte $7A,$30,$C8                               ; 9:A3FC  행 122: 객체 B 12(입 벌린 얼굴), 매개변수 C8h
    .byte $7D,$40,$22                               ; 9:A3FF  행 125: 객체 B 16(숨은 아이템), 매개변수 22h
    .byte $84,$30,$88                               ; 9:A402  행 132: 객체 B 12(입 벌린 얼굴), 매개변수 88h
    .byte $8C,$34,$21                               ; 9:A405  행 140: 객체 B 13(입 벌린 얼굴), 매개변수 21h
    .byte $9F,$30,$88                               ; 9:A408  행 159: 객체 B 12(입 벌린 얼굴), 매개변수 88h
    .byte $A4,$30,$28                               ; 9:A40B  행 164: 객체 B 12(입 벌린 얼굴), 매개변수 28h
    .byte $A6,$30,$28                               ; 9:A40E  행 166: 객체 B 12(입 벌린 얼굴), 매개변수 28h
    .byte $AA,$34,$D9                               ; 9:A411  행 170: 객체 B 13(입 벌린 얼굴), 매개변수 D9h
    .byte $BC,$34,$24                               ; 9:A414  행 188: 객체 B 13(입 벌린 얼굴), 매개변수 24h
    .byte $C2,$30,$B8                               ; 9:A417  행 194: 객체 B 12(입 벌린 얼굴), 매개변수 B8h
    .byte $FF,$FF                                   ; 9:A41A  끝

; ---- spawn_b_area09   원본 9:A41C-A459h  (원본 파일 1241Ch, 62바이트)
; 구역 9(스테이지 4, 1열)의 객체 B 배치 목록. {스크롤 행 | 종류<<10, 매개변수} 3바이트씩, FFFFh로 끝.
d_spawn_b_area09:
    .byte $1A,$34,$65                               ; 9:A41C  행 26: 객체 B 13(입 벌린 얼굴), 매개변수 65h
    .byte $21,$30,$B8                               ; 9:A41F  행 33: 객체 B 12(입 벌린 얼굴), 매개변수 B8h
    .byte $26,$30,$68                               ; 9:A422  행 38: 객체 B 12(입 벌린 얼굴), 매개변수 68h
    .byte $2C,$34,$D9                               ; 9:A425  행 44: 객체 B 13(입 벌린 얼굴), 매개변수 D9h
    .byte $49,$30,$A8                               ; 9:A428  행 73: 객체 B 12(입 벌린 얼굴), 매개변수 A8h
    .byte $4C,$30,$68                               ; 9:A42B  행 76: 객체 B 12(입 벌린 얼굴), 매개변수 68h
    .byte $4E,$30,$68                               ; 9:A42E  행 78: 객체 B 12(입 벌린 얼굴), 매개변수 68h
    .byte $50,$34,$2E                               ; 9:A431  행 80: 객체 B 13(입 벌린 얼굴), 매개변수 2Eh
    .byte $52,$30,$D8                               ; 9:A434  행 82: 객체 B 12(입 벌린 얼굴), 매개변수 D8h
    .byte $56,$30,$58                               ; 9:A437  행 86: 객체 B 12(입 벌린 얼굴), 매개변수 58h
    .byte $66,$34,$D9                               ; 9:A43A  행 102: 객체 B 13(입 벌린 얼굴), 매개변수 D9h
    .byte $76,$34,$31                               ; 9:A43D  행 118: 객체 B 13(입 벌린 얼굴), 매개변수 31h
    .byte $76,$28,$A9                               ; 9:A440  행 118: 객체 B 10(숨은 아이템), 매개변수 A9h
    .byte $92,$34,$BD                               ; 9:A443  행 146: 객체 B 13(입 벌린 얼굴), 매개변수 BDh
    .byte $94,$08,$18                               ; 9:A446  행 148: 객체 B 2(문(숨은 영목)), 매개변수 18h
    .byte $9E,$28,$63                               ; 9:A449  행 158: 객체 B 10(숨은 아이템), 매개변수 63h
    .byte $A8,$30,$28                               ; 9:A44C  행 168: 객체 B 12(입 벌린 얼굴), 매개변수 28h
    .byte $AA,$34,$D2                               ; 9:A44F  행 170: 객체 B 13(입 벌린 얼굴), 매개변수 D2h
    .byte $B0,$30,$A8                               ; 9:A452  행 176: 객체 B 12(입 벌린 얼굴), 매개변수 A8h
    .byte $BA,$30,$38                               ; 9:A455  행 186: 객체 B 12(입 벌린 얼굴), 매개변수 38h
    .byte $FF,$FF                                   ; 9:A458  끝

; ---- spawn_b_area10   원본 9:A45A-A48Bh  (원본 파일 1245Ah, 50바이트)
; 구역 10(스테이지 4, 2열)의 객체 B 배치 목록. {스크롤 행 | 종류<<10, 매개변수} 3바이트씩, FFFFh로 끝.
d_spawn_b_area10:
    .byte $14,$04,$11                               ; 9:A45A  행 20: 객체 B 1(스프라이트 가림막), 매개변수 11h
    .byte $26,$30,$68                               ; 9:A45D  행 38: 객체 B 12(입 벌린 얼굴), 매개변수 68h
    .byte $2E,$34,$21                               ; 9:A460  행 46: 객체 B 13(입 벌린 얼굴), 매개변수 21h
    .byte $30,$30,$B8                               ; 9:A463  행 48: 객체 B 12(입 벌린 얼굴), 매개변수 B8h
    .byte $36,$34,$B4                               ; 9:A466  행 54: 객체 B 13(입 벌린 얼굴), 매개변수 B4h
    .byte $40,$34,$81                               ; 9:A469  행 64: 객체 B 13(입 벌린 얼굴), 매개변수 81h
    .byte $4D,$40,$43                               ; 9:A46C  행 77: 객체 B 16(숨은 아이템), 매개변수 43h
    .byte $5C,$34,$81                               ; 9:A46F  행 92: 객체 B 13(입 벌린 얼굴), 매개변수 81h
    .byte $62,$30,$A8                               ; 9:A472  행 98: 객체 B 12(입 벌린 얼굴), 매개변수 A8h
    .byte $82,$30,$38                               ; 9:A475  행 130: 객체 B 12(입 벌린 얼굴), 매개변수 38h
    .byte $86,$34,$71                               ; 9:A478  행 134: 객체 B 13(입 벌린 얼굴), 매개변수 71h
    .byte $92,$34,$4D                               ; 9:A47B  행 146: 객체 B 13(입 벌린 얼굴), 매개변수 4Dh
    .byte $94,$30,$88                               ; 9:A47E  행 148: 객체 B 12(입 벌린 얼굴), 매개변수 88h
    .byte $99,$34,$25                               ; 9:A481  행 153: 객체 B 13(입 벌린 얼굴), 매개변수 25h
    .byte $AA,$34,$D9                               ; 9:A484  행 170: 객체 B 13(입 벌린 얼굴), 매개변수 D9h
    .byte $BA,$30,$68                               ; 9:A487  행 186: 객체 B 12(입 벌린 얼굴), 매개변수 68h
    .byte $FF,$FF                                   ; 9:A48A  끝

; ---- spawn_b_area11   원본 9:A48C-A4D8h  (원본 파일 1248Ch, 77바이트)
; 구역 11(스테이지 4, 3열)의 객체 B 배치 목록. {스크롤 행 | 종류<<10, 매개변수} 3바이트씩, FFFFh로 끝.
d_spawn_b_area11:
    .byte $00,$34,$65                               ; 9:A48C  행 0: 객체 B 13(입 벌린 얼굴), 매개변수 65h
    .byte $00,$30,$78                               ; 9:A48F  행 0: 객체 B 12(입 벌린 얼굴), 매개변수 78h
    .byte $10,$30,$28                               ; 9:A492  행 16: 객체 B 12(입 벌린 얼굴), 매개변수 28h
    .byte $1D,$34,$5D                               ; 9:A495  행 29: 객체 B 13(입 벌린 얼굴), 매개변수 5Dh
    .byte $24,$10,$04                               ; 9:A498  행 36: 객체 B 4(보스 구역 입구 문), 매개변수 04h
    .byte $30,$34,$29                               ; 9:A49B  행 48: 객체 B 13(입 벌린 얼굴), 매개변수 29h
    .byte $30,$30,$48                               ; 9:A49E  행 48: 객체 B 12(입 벌린 얼굴), 매개변수 48h
    .byte $44,$30,$58                               ; 9:A4A1  행 68: 객체 B 12(입 벌린 얼굴), 매개변수 58h
    .byte $54,$30,$98                               ; 9:A4A4  행 84: 객체 B 12(입 벌린 얼굴), 매개변수 98h
    .byte $54,$34,$D1                               ; 9:A4A7  행 84: 객체 B 13(입 벌린 얼굴), 매개변수 D1h
    .byte $56,$34,$D4                               ; 9:A4AA  행 86: 객체 B 13(입 벌린 얼굴), 매개변수 D4h
    .byte $5C,$34,$26                               ; 9:A4AD  행 92: 객체 B 13(입 벌린 얼굴), 매개변수 26h
    .byte $5D,$30,$D8                               ; 9:A4B0  행 93: 객체 B 12(입 벌린 얼굴), 매개변수 D8h
    .byte $74,$34,$21                               ; 9:A4B3  행 116: 객체 B 13(입 벌린 얼굴), 매개변수 21h
    .byte $76,$34,$AA                               ; 9:A4B6  행 118: 객체 B 13(입 벌린 얼굴), 매개변수 AAh
    .byte $82,$30,$58                               ; 9:A4B9  행 130: 객체 B 12(입 벌린 얼굴), 매개변수 58h
    .byte $89,$30,$68                               ; 9:A4BC  행 137: 객체 B 12(입 벌린 얼굴), 매개변수 68h
    .byte $8C,$30,$28                               ; 9:A4BF  행 140: 객체 B 12(입 벌린 얼굴), 매개변수 28h
    .byte $98,$30,$D8                               ; 9:A4C2  행 152: 객체 B 12(입 벌린 얼굴), 매개변수 D8h
    .byte $A2,$34,$25                               ; 9:A4C5  행 162: 객체 B 13(입 벌린 얼굴), 매개변수 25h
    .byte $AC,$34,$D1                               ; 9:A4C8  행 172: 객체 B 13(입 벌린 얼굴), 매개변수 D1h
    .byte $AE,$34,$DB                               ; 9:A4CB  행 174: 객체 B 13(입 벌린 얼굴), 매개변수 DBh
    .byte $B6,$3C,$D0                               ; 9:A4CE  행 182: 객체 B 15(새 조각상), 매개변수 D0h
    .byte $B8,$0C,$1E                               ; 9:A4D1  행 184: 객체 B 3(문(보스의 영목)), 매개변수 1Eh
    .byte $BD,$30,$D8                               ; 9:A4D4  행 189: 객체 B 12(입 벌린 얼굴), 매개변수 D8h
    .byte $FF,$FF                                   ; 9:A4D7  끝

; ---- spawn_b_area12   원본 9:A4D9-A51Ch  (원본 파일 124D9h, 68바이트)
; 구역 12(스테이지 5, 1열)의 객체 B 배치 목록. {스크롤 행 | 종류<<10, 매개변수} 3바이트씩, FFFFh로 끝.
d_spawn_b_area12:
    .byte $11,$34,$C9                               ; 9:A4D9  행 17: 객체 B 13(입 벌린 얼굴), 매개변수 C9h
    .byte $34,$30,$28                               ; 9:A4DC  행 52: 객체 B 12(입 벌린 얼굴), 매개변수 28h
    .byte $36,$34,$2D                               ; 9:A4DF  행 54: 객체 B 13(입 벌린 얼굴), 매개변수 2Dh
    .byte $40,$08,$19                               ; 9:A4E2  행 64: 객체 B 2(문(숨은 영목)), 매개변수 19h
    .byte $4E,$18,$81                               ; 9:A4E5  행 78: 객체 B 6(순간이동 블록), 매개변수 81h
    .byte $56,$18,$41                               ; 9:A4E8  행 86: 객체 B 6(순간이동 블록), 매개변수 41h
    .byte $66,$18,$82                               ; 9:A4EB  행 102: 객체 B 6(순간이동 블록), 매개변수 82h
    .byte $6E,$18,$21                               ; 9:A4EE  행 110: 객체 B 6(순간이동 블록), 매개변수 21h
    .byte $6E,$18,$82                               ; 9:A4F1  행 110: 객체 B 6(순간이동 블록), 매개변수 82h
    .byte $82,$30,$88                               ; 9:A4F4  행 130: 객체 B 12(입 벌린 얼굴), 매개변수 88h
    .byte $82,$34,$AD                               ; 9:A4F7  행 130: 객체 B 13(입 벌린 얼굴), 매개변수 ADh
    .byte $82,$18,$C1                               ; 9:A4FA  행 130: 객체 B 6(순간이동 블록), 매개변수 C1h
    .byte $8A,$28,$A4                               ; 9:A4FD  행 138: 객체 B 10(숨은 아이템), 매개변수 A4h
    .byte $8E,$34,$DD                               ; 9:A500  행 142: 객체 B 13(입 벌린 얼굴), 매개변수 DDh
    .byte $8E,$18,$81                               ; 9:A503  행 142: 객체 B 6(순간이동 블록), 매개변수 81h
    .byte $92,$30,$28                               ; 9:A506  행 146: 객체 B 12(입 벌린 얼굴), 매개변수 28h
    .byte $96,$34,$D1                               ; 9:A509  행 150: 객체 B 13(입 벌린 얼굴), 매개변수 D1h
    .byte $9E,$30,$48                               ; 9:A50C  행 158: 객체 B 12(입 벌린 얼굴), 매개변수 48h
    .byte $9E,$30,$B8                               ; 9:A50F  행 158: 객체 B 12(입 벌린 얼굴), 매개변수 B8h
    .byte $A8,$30,$38                               ; 9:A512  행 168: 객체 B 12(입 벌린 얼굴), 매개변수 38h
    .byte $A8,$30,$B8                               ; 9:A515  행 168: 객체 B 12(입 벌린 얼굴), 매개변수 B8h
    .byte $B2,$34,$DD                               ; 9:A518  행 178: 객체 B 13(입 벌린 얼굴), 매개변수 DDh
    .byte $FF,$FF                                   ; 9:A51B  끝

; ---- spawn_b_area13   원본 9:A51D-A563h  (원본 파일 1251Dh, 71바이트)
; 구역 13(스테이지 5, 2열)의 객체 B 배치 목록. {스크롤 행 | 종류<<10, 매개변수} 3바이트씩, FFFFh로 끝.
d_spawn_b_area13:
    .byte $14,$04,$12                               ; 9:A51D  행 20: 객체 B 1(스프라이트 가림막), 매개변수 12h
    .byte $28,$3C,$D1                               ; 9:A520  행 40: 객체 B 15(새 조각상), 매개변수 D1h
    .byte $38,$34,$22                               ; 9:A523  행 56: 객체 B 13(입 벌린 얼굴), 매개변수 22h
    .byte $46,$18,$21                               ; 9:A526  행 70: 객체 B 6(순간이동 블록), 매개변수 21h
    .byte $46,$18,$41                               ; 9:A529  행 70: 객체 B 6(순간이동 블록), 매개변수 41h
    .byte $46,$18,$61                               ; 9:A52C  행 70: 객체 B 6(순간이동 블록), 매개변수 61h
    .byte $46,$18,$81                               ; 9:A52F  행 70: 객체 B 6(순간이동 블록), 매개변수 81h
    .byte $46,$18,$A1                               ; 9:A532  행 70: 객체 B 6(순간이동 블록), 매개변수 A1h
    .byte $46,$18,$C1                               ; 9:A535  행 70: 객체 B 6(순간이동 블록), 매개변수 C1h
    .byte $52,$30,$28                               ; 9:A538  행 82: 객체 B 12(입 벌린 얼굴), 매개변수 28h
    .byte $57,$30,$D8                               ; 9:A53B  행 87: 객체 B 12(입 벌린 얼굴), 매개변수 D8h
    .byte $60,$34,$9A                               ; 9:A53E  행 96: 객체 B 13(입 벌린 얼굴), 매개변수 9Ah
    .byte $6E,$30,$28                               ; 9:A541  행 110: 객체 B 12(입 벌린 얼굴), 매개변수 28h
    .byte $7A,$30,$D8                               ; 9:A544  행 122: 객체 B 12(입 벌린 얼굴), 매개변수 D8h
    .byte $82,$34,$B9                               ; 9:A547  행 130: 객체 B 13(입 벌린 얼굴), 매개변수 B9h
    .byte $82,$18,$21                               ; 9:A54A  행 130: 객체 B 6(순간이동 블록), 매개변수 21h
    .byte $94,$30,$A8                               ; 9:A54D  행 148: 객체 B 12(입 벌린 얼굴), 매개변수 A8h
    .byte $A1,$34,$AD                               ; 9:A550  행 161: 객체 B 13(입 벌린 얼굴), 매개변수 ADh
    .byte $A2,$18,$22                               ; 9:A553  행 162: 객체 B 6(순간이동 블록), 매개변수 22h
    .byte $A6,$18,$A3                               ; 9:A556  행 166: 객체 B 6(순간이동 블록), 매개변수 A3h
    .byte $A8,$10,$05                               ; 9:A559  행 168: 객체 B 4(보스 구역 입구 문), 매개변수 05h
    .byte $AE,$28,$2A                               ; 9:A55C  행 174: 객체 B 10(숨은 아이템), 매개변수 2Ah
    .byte $B6,$30,$98                               ; 9:A55F  행 182: 객체 B 12(입 벌린 얼굴), 매개변수 98h
    .byte $FF,$FF                                   ; 9:A562  끝

; ---- spawn_b_area14   원본 9:A564-A598h  (원본 파일 12564h, 53바이트)
; 구역 14(스테이지 5, 3열)의 객체 B 배치 목록. {스크롤 행 | 종류<<10, 매개변수} 3바이트씩, FFFFh로 끝.
d_spawn_b_area14:
    .byte $4C,$30,$28                               ; 9:A564  행 76: 객체 B 12(입 벌린 얼굴), 매개변수 28h
    .byte $58,$30,$B8                               ; 9:A567  행 88: 객체 B 12(입 벌린 얼굴), 매개변수 B8h
    .byte $5A,$34,$B5                               ; 9:A56A  행 90: 객체 B 13(입 벌린 얼굴), 매개변수 B5h
    .byte $62,$30,$D8                               ; 9:A56D  행 98: 객체 B 12(입 벌린 얼굴), 매개변수 D8h
    .byte $76,$30,$D8                               ; 9:A570  행 118: 객체 B 12(입 벌린 얼굴), 매개변수 D8h
    .byte $78,$30,$D8                               ; 9:A573  행 120: 객체 B 12(입 벌린 얼굴), 매개변수 D8h
    .byte $80,$3C,$20                               ; 9:A576  행 128: 객체 B 15(새 조각상), 매개변수 20h
    .byte $8A,$18,$83                               ; 9:A579  행 138: 객체 B 6(순간이동 블록), 매개변수 83h
    .byte $8E,$18,$C3                               ; 9:A57C  행 142: 객체 B 6(순간이동 블록), 매개변수 C3h
    .byte $90,$0C,$1F                               ; 9:A57F  행 144: 객체 B 3(문(보스의 영목)), 매개변수 1Fh
    .byte $94,$30,$A8                               ; 9:A582  행 148: 객체 B 12(입 벌린 얼굴), 매개변수 A8h
    .byte $97,$40,$44                               ; 9:A585  행 151: 객체 B 16(숨은 아이템), 매개변수 44h
    .byte $9A,$18,$21                               ; 9:A588  행 154: 객체 B 6(순간이동 블록), 매개변수 21h
    .byte $A2,$34,$2D                               ; 9:A58B  행 162: 객체 B 13(입 벌린 얼굴), 매개변수 2Dh
    .byte $A6,$18,$41                               ; 9:A58E  행 166: 객체 B 6(순간이동 블록), 매개변수 41h
    .byte $AC,$34,$2E                               ; 9:A591  행 172: 객체 B 13(입 벌린 얼굴), 매개변수 2Eh
    .byte $AC,$30,$88                               ; 9:A594  행 172: 객체 B 12(입 벌린 얼굴), 매개변수 88h
    .byte $FF,$FF                                   ; 9:A597  끝

; ---- spawn_b_area15   원본 9:A599-A5E5h  (원본 파일 12599h, 77바이트)
; 구역 15(스테이지 6, 1열)의 객체 B 배치 목록. {스크롤 행 | 종류<<10, 매개변수} 3바이트씩, FFFFh로 끝.
d_spawn_b_area15:
    .byte $08,$30,$48                               ; 9:A599  행 8: 객체 B 12(입 벌린 얼굴), 매개변수 48h
    .byte $08,$30,$68                               ; 9:A59C  행 8: 객체 B 12(입 벌린 얼굴), 매개변수 68h
    .byte $10,$30,$D8                               ; 9:A59F  행 16: 객체 B 12(입 벌린 얼굴), 매개변수 D8h
    .byte $12,$30,$D8                               ; 9:A5A2  행 18: 객체 B 12(입 벌린 얼굴), 매개변수 D8h
    .byte $2A,$30,$38                               ; 9:A5A5  행 42: 객체 B 12(입 벌린 얼굴), 매개변수 38h
    .byte $2E,$30,$D8                               ; 9:A5A8  행 46: 객체 B 12(입 벌린 얼굴), 매개변수 D8h
    .byte $42,$20,$20                               ; 9:A5AB  행 66: 객체 B 8(거대한 가면), 매개변수 20h
    .byte $42,$20,$C0                               ; 9:A5AE  행 66: 객체 B 8(거대한 가면), 매개변수 C0h
    .byte $4E,$20,$20                               ; 9:A5B1  행 78: 객체 B 8(거대한 가면), 매개변수 20h
    .byte $4E,$20,$C0                               ; 9:A5B4  행 78: 객체 B 8(거대한 가면), 매개변수 C0h
    .byte $52,$20,$40                               ; 9:A5B7  행 82: 객체 B 8(거대한 가면), 매개변수 40h
    .byte $52,$20,$A0                               ; 9:A5BA  행 82: 객체 B 8(거대한 가면), 매개변수 A0h
    .byte $60,$20,$A0                               ; 9:A5BD  행 96: 객체 B 8(거대한 가면), 매개변수 A0h
    .byte $60,$20,$C0                               ; 9:A5C0  행 96: 객체 B 8(거대한 가면), 매개변수 C0h
    .byte $64,$20,$80                               ; 9:A5C3  행 100: 객체 B 8(거대한 가면), 매개변수 80h
    .byte $6C,$10,$02                               ; 9:A5C6  행 108: 객체 B 4(보스 구역 입구 문), 매개변수 02h
    .byte $70,$34,$2D                               ; 9:A5C9  행 112: 객체 B 13(입 벌린 얼굴), 매개변수 2Dh
    .byte $76,$18,$41                               ; 9:A5CC  행 118: 객체 B 6(순간이동 블록), 매개변수 41h
    .byte $88,$30,$B8                               ; 9:A5CF  행 136: 객체 B 12(입 벌린 얼굴), 매개변수 B8h
    .byte $94,$30,$48                               ; 9:A5D2  행 148: 객체 B 12(입 벌린 얼굴), 매개변수 48h
    .byte $A0,$30,$B8                               ; 9:A5D5  행 160: 객체 B 12(입 벌린 얼굴), 매개변수 B8h
    .byte $A6,$18,$C1                               ; 9:A5D8  행 166: 객체 B 6(순간이동 블록), 매개변수 C1h
    .byte $AC,$34,$D9                               ; 9:A5DB  행 172: 객체 B 13(입 벌린 얼굴), 매개변수 D9h
    .byte $B6,$30,$88                               ; 9:A5DE  행 182: 객체 B 12(입 벌린 얼굴), 매개변수 88h
    .byte $B8,$34,$31                               ; 9:A5E1  행 184: 객체 B 13(입 벌린 얼굴), 매개변수 31h
    .byte $FF,$FF                                   ; 9:A5E4  끝

; ---- spawn_b_area16   원본 9:A5E6-A629h  (원본 파일 125E6h, 68바이트)
; 구역 16(스테이지 6, 2열)의 객체 B 배치 목록. {스크롤 행 | 종류<<10, 매개변수} 3바이트씩, FFFFh로 끝.
d_spawn_b_area16:
    .byte $14,$04,$13                               ; 9:A5E6  행 20: 객체 B 1(스프라이트 가림막), 매개변수 13h
    .byte $28,$30,$58                               ; 9:A5E9  행 40: 객체 B 12(입 벌린 얼굴), 매개변수 58h
    .byte $2A,$34,$55                               ; 9:A5EC  행 42: 객체 B 13(입 벌린 얼굴), 매개변수 55h
    .byte $32,$30,$A8                               ; 9:A5EF  행 50: 객체 B 12(입 벌린 얼굴), 매개변수 A8h
    .byte $3A,$34,$31                               ; 9:A5F2  행 58: 객체 B 13(입 벌린 얼굴), 매개변수 31h
    .byte $3E,$30,$C8                               ; 9:A5F5  행 62: 객체 B 12(입 벌린 얼굴), 매개변수 C8h
    .byte $44,$30,$68                               ; 9:A5F8  행 68: 객체 B 12(입 벌린 얼굴), 매개변수 68h
    .byte $4A,$34,$91                               ; 9:A5FB  행 74: 객체 B 13(입 벌린 얼굴), 매개변수 91h
    .byte $52,$20,$C0                               ; 9:A5FE  행 82: 객체 B 8(거대한 가면), 매개변수 C0h
    .byte $56,$20,$20                               ; 9:A601  행 86: 객체 B 8(거대한 가면), 매개변수 20h
    .byte $5E,$20,$60                               ; 9:A604  행 94: 객체 B 8(거대한 가면), 매개변수 60h
    .byte $6C,$20,$60                               ; 9:A607  행 108: 객체 B 8(거대한 가면), 매개변수 60h
    .byte $6C,$20,$C0                               ; 9:A60A  행 108: 객체 B 8(거대한 가면), 매개변수 C0h
    .byte $70,$20,$20                               ; 9:A60D  행 112: 객체 B 8(거대한 가면), 매개변수 20h
    .byte $70,$20,$80                               ; 9:A610  행 112: 객체 B 8(거대한 가면), 매개변수 80h
    .byte $74,$20,$C0                               ; 9:A613  행 116: 객체 B 8(거대한 가면), 매개변수 C0h
    .byte $78,$20,$40                               ; 9:A616  행 120: 객체 B 8(거대한 가면), 매개변수 40h
    .byte $7C,$20,$80                               ; 9:A619  행 124: 객체 B 8(거대한 가면), 매개변수 80h
    .byte $9E,$18,$41                               ; 9:A61C  행 158: 객체 B 6(순간이동 블록), 매개변수 41h
    .byte $A0,$08,$16                               ; 9:A61F  행 160: 객체 B 2(문(숨은 영목)), 매개변수 16h
    .byte $AA,$34,$B5                               ; 9:A622  행 170: 객체 B 13(입 벌린 얼굴), 매개변수 B5h
    .byte $B8,$28,$A5                               ; 9:A625  행 184: 객체 B 10(숨은 아이템), 매개변수 A5h
    .byte $FF,$FF                                   ; 9:A628  끝

; ---- spawn_b_area17   원본 9:A62A-A679h  (원본 파일 1262Ah, 80바이트)
; 구역 17(스테이지 6, 3열)의 객체 B 배치 목록. {스크롤 행 | 종류<<10, 매개변수} 3바이트씩, FFFFh로 끝.
d_spawn_b_area17:
    .byte $04,$20,$40                               ; 9:A62A  행 4: 객체 B 8(거대한 가면), 매개변수 40h
    .byte $0A,$20,$C0                               ; 9:A62D  행 10: 객체 B 8(거대한 가면), 매개변수 C0h
    .byte $0E,$20,$20                               ; 9:A630  행 14: 객체 B 8(거대한 가면), 매개변수 20h
    .byte $0E,$20,$60                               ; 9:A633  행 14: 객체 B 8(거대한 가면), 매개변수 60h
    .byte $22,$28,$AB                               ; 9:A636  행 34: 객체 B 10(숨은 아이템), 매개변수 ABh
    .byte $2A,$18,$C1                               ; 9:A639  행 42: 객체 B 6(순간이동 블록), 매개변수 C1h
    .byte $32,$34,$3B                               ; 9:A63C  행 50: 객체 B 13(입 벌린 얼굴), 매개변수 3Bh
    .byte $36,$30,$C8                               ; 9:A63F  행 54: 객체 B 12(입 벌린 얼굴), 매개변수 C8h
    .byte $3C,$30,$58                               ; 9:A642  행 60: 객체 B 12(입 벌린 얼굴), 매개변수 58h
    .byte $42,$34,$A9                               ; 9:A645  행 66: 객체 B 13(입 벌린 얼굴), 매개변수 A9h
    .byte $56,$20,$60                               ; 9:A648  행 86: 객체 B 8(거대한 가면), 매개변수 60h
    .byte $5A,$20,$C0                               ; 9:A64B  행 90: 객체 B 8(거대한 가면), 매개변수 C0h
    .byte $5E,$20,$20                               ; 9:A64E  행 94: 객체 B 8(거대한 가면), 매개변수 20h
    .byte $62,$20,$A0                               ; 9:A651  행 98: 객체 B 8(거대한 가면), 매개변수 A0h
    .byte $66,$20,$80                               ; 9:A654  행 102: 객체 B 8(거대한 가면), 매개변수 80h
    .byte $6E,$20,$C0                               ; 9:A657  행 110: 객체 B 8(거대한 가면), 매개변수 C0h
    .byte $76,$20,$20                               ; 9:A65A  행 118: 객체 B 8(거대한 가면), 매개변수 20h
    .byte $8A,$20,$20                               ; 9:A65D  행 138: 객체 B 8(거대한 가면), 매개변수 20h
    .byte $8A,$20,$C0                               ; 9:A660  행 138: 객체 B 8(거대한 가면), 매개변수 C0h
    .byte $9A,$20,$60                               ; 9:A663  행 154: 객체 B 8(거대한 가면), 매개변수 60h
    .byte $9A,$20,$80                               ; 9:A666  행 154: 객체 B 8(거대한 가면), 매개변수 80h
    .byte $A2,$20,$40                               ; 9:A669  행 162: 객체 B 8(거대한 가면), 매개변수 40h
    .byte $A2,$20,$A0                               ; 9:A66C  행 162: 객체 B 8(거대한 가면), 매개변수 A0h
    .byte $B2,$20,$60                               ; 9:A66F  행 178: 객체 B 8(거대한 가면), 매개변수 60h
    .byte $B2,$20,$C0                               ; 9:A672  행 178: 객체 B 8(거대한 가면), 매개변수 C0h
    .byte $BA,$20,$A0                               ; 9:A675  행 186: 객체 B 8(거대한 가면), 매개변수 A0h
    .byte $FF,$FF                                   ; 9:A678  끝

; ---- spawn_a_area00   원본 9:A67A-A6FCh  (원본 파일 1267Ah, 131바이트)
; 구역 0(스테이지 1, 1열)의 객체 A 편대 목록. {스크롤 행 | 종류<<9, 매개변수} 3바이트씩, 종류 0으로 끝.
d_spawn_a_area00:
    .byte $00,$10,$20                               ; 9:A67A  행 0: 편대 8 = 객체 A 0Dh(납작한 것) 1마리, 매개변수 20h
    .byte $01,$10,$C0                               ; 9:A67D  행 1: 편대 8 = 객체 A 0Dh(납작한 것) 1마리, 매개변수 C0h
    .byte $03,$0E,$A0                               ; 9:A680  행 3: 편대 7 = 객체 A 0Ch(이빨 난 네모 얼굴) 1마리, 매개변수 A0h
    .byte $07,$0E,$60                               ; 9:A683  행 7: 편대 7 = 객체 A 0Ch(이빨 난 네모 얼굴) 1마리, 매개변수 60h
    .byte $09,$10,$80                               ; 9:A686  행 9: 편대 8 = 객체 A 0Dh(납작한 것) 1마리, 매개변수 80h
    .byte $09,$0E,$C0                               ; 9:A689  행 9: 편대 7 = 객체 A 0Ch(이빨 난 네모 얼굴) 1마리, 매개변수 C0h
    .byte $0B,$10,$40                               ; 9:A68C  행 11: 편대 8 = 객체 A 0Dh(납작한 것) 1마리, 매개변수 40h
    .byte $0F,$0E,$A0                               ; 9:A68F  행 15: 편대 7 = 객체 A 0Ch(이빨 난 네모 얼굴) 1마리, 매개변수 A0h
    .byte $47,$04,$40                               ; 9:A692  행 71: 편대 2 = 객체 A 03h(뿔 난 머리) 1마리, 매개변수 40h
    .byte $4B,$04,$C0                               ; 9:A695  행 75: 편대 2 = 객체 A 03h(뿔 난 머리) 1마리, 매개변수 C0h
    .byte $57,$18,$60                               ; 9:A698  행 87: 편대 12 = 객체 A 15h(회색 바위) 1마리, 매개변수 60h
    .byte $5D,$10,$C0                               ; 9:A69B  행 93: 편대 8 = 객체 A 0Dh(납작한 것) 1마리, 매개변수 C0h
    .byte $63,$18,$60                               ; 9:A69E  행 99: 편대 12 = 객체 A 15h(회색 바위) 1마리, 매개변수 60h
    .byte $63,$10,$80                               ; 9:A6A1  행 99: 편대 8 = 객체 A 0Dh(납작한 것) 1마리, 매개변수 80h
    .byte $67,$0E,$60                               ; 9:A6A4  행 103: 편대 7 = 객체 A 0Ch(이빨 난 네모 얼굴) 1마리, 매개변수 60h
    .byte $67,$10,$C0                               ; 9:A6A7  행 103: 편대 8 = 객체 A 0Dh(납작한 것) 1마리, 매개변수 C0h
    .byte $6F,$0E,$E0                               ; 9:A6AA  행 111: 편대 7 = 객체 A 0Ch(이빨 난 네모 얼굴) 1마리, 매개변수 E0h
    .byte $73,$0E,$20                               ; 9:A6AD  행 115: 편대 7 = 객체 A 0Ch(이빨 난 네모 얼굴) 1마리, 매개변수 20h
    .byte $77,$18,$10                               ; 9:A6B0  행 119: 편대 12 = 객체 A 15h(회색 바위) 1마리, 매개변수 10h
    .byte $83,$18,$10                               ; 9:A6B3  행 131: 편대 12 = 객체 A 15h(회색 바위) 1마리, 매개변수 10h
    .byte $83,$18,$80                               ; 9:A6B6  행 131: 편대 12 = 객체 A 15h(회색 바위) 1마리, 매개변수 80h
    .byte $87,$0A,$B0                               ; 9:A6B9  행 135: 편대 5 = 객체 A 07h(웅크린 괴물) 1마리, 매개변수 B0h
    .byte $8F,$18,$10                               ; 9:A6BC  행 143: 편대 12 = 객체 A 15h(회색 바위) 1마리, 매개변수 10h
    .byte $8F,$18,$80                               ; 9:A6BF  행 143: 편대 12 = 객체 A 15h(회색 바위) 1마리, 매개변수 80h
    .byte $8F,$0A,$B0                               ; 9:A6C2  행 143: 편대 5 = 객체 A 07h(웅크린 괴물) 1마리, 매개변수 B0h
    .byte $94,$0A,$D0                               ; 9:A6C5  행 148: 편대 5 = 객체 A 07h(웅크린 괴물) 1마리, 매개변수 D0h
    .byte $97,$18,$80                               ; 9:A6C8  행 151: 편대 12 = 객체 A 15h(회색 바위) 1마리, 매개변수 80h
    .byte $97,$18,$10                               ; 9:A6CB  행 151: 편대 12 = 객체 A 15h(회색 바위) 1마리, 매개변수 10h
    .byte $9B,$0A,$D0                               ; 9:A6CE  행 155: 편대 5 = 객체 A 07h(웅크린 괴물) 1마리, 매개변수 D0h
    .byte $A3,$0E,$80                               ; 9:A6D1  행 163: 편대 7 = 객체 A 0Ch(이빨 난 네모 얼굴) 1마리, 매개변수 80h
    .byte $A7,$0E,$20                               ; 9:A6D4  행 167: 편대 7 = 객체 A 0Ch(이빨 난 네모 얼굴) 1마리, 매개변수 20h
    .byte $AB,$0E,$60                               ; 9:A6D7  행 171: 편대 7 = 객체 A 0Ch(이빨 난 네모 얼굴) 1마리, 매개변수 60h
    .byte $AF,$0E,$90                               ; 9:A6DA  행 175: 편대 7 = 객체 A 0Ch(이빨 난 네모 얼굴) 1마리, 매개변수 90h
    .byte $B0,$0E,$30                               ; 9:A6DD  행 176: 편대 7 = 객체 A 0Ch(이빨 난 네모 얼굴) 1마리, 매개변수 30h
    .byte $B2,$10,$40                               ; 9:A6E0  행 178: 편대 8 = 객체 A 0Dh(납작한 것) 1마리, 매개변수 40h
    .byte $B2,$0E,$C0                               ; 9:A6E3  행 178: 편대 7 = 객체 A 0Ch(이빨 난 네모 얼굴) 1마리, 매개변수 C0h
    .byte $B4,$0E,$40                               ; 9:A6E6  행 180: 편대 7 = 객체 A 0Ch(이빨 난 네모 얼굴) 1마리, 매개변수 40h
    .byte $B5,$0E,$70                               ; 9:A6E9  행 181: 편대 7 = 객체 A 0Ch(이빨 난 네모 얼굴) 1마리, 매개변수 70h
    .byte $B9,$0E,$80                               ; 9:A6EC  행 185: 편대 7 = 객체 A 0Ch(이빨 난 네모 얼굴) 1마리, 매개변수 80h
    .byte $BB,$0E,$30                               ; 9:A6EF  행 187: 편대 7 = 객체 A 0Ch(이빨 난 네모 얼굴) 1마리, 매개변수 30h
    .byte $BB,$0E,$C0                               ; 9:A6F2  행 187: 편대 7 = 객체 A 0Ch(이빨 난 네모 얼굴) 1마리, 매개변수 C0h
    .byte $BE,$0E,$90                               ; 9:A6F5  행 190: 편대 7 = 객체 A 0Ch(이빨 난 네모 얼굴) 1마리, 매개변수 90h
    .byte $BF,$0E,$50                               ; 9:A6F8  행 191: 편대 7 = 객체 A 0Ch(이빨 난 네모 얼굴) 1마리, 매개변수 50h
    .byte $00,$00                                   ; 9:A6FB  끝

; ---- spawn_a_area01   원본 9:A6FD-A71Ch  (원본 파일 126FDh, 32바이트)
; 구역 1(스테이지 1, 2열)의 객체 A 편대 목록. {스크롤 행 | 종류<<9, 매개변수} 3바이트씩, 종류 0으로 끝.
d_spawn_a_area01:
    .byte $04,$18,$40                               ; 9:A6FD  행 4: 편대 12 = 객체 A 15h(회색 바위) 1마리, 매개변수 40h
    .byte $07,$18,$A0                               ; 9:A700  행 7: 편대 12 = 객체 A 15h(회색 바위) 1마리, 매개변수 A0h
    .byte $47,$0A,$80                               ; 9:A703  행 71: 편대 5 = 객체 A 07h(웅크린 괴물) 1마리, 매개변수 80h
    .byte $4F,$0A,$60                               ; 9:A706  행 79: 편대 5 = 객체 A 07h(웅크린 괴물) 1마리, 매개변수 60h
    .byte $51,$0A,$A0                               ; 9:A709  행 81: 편대 5 = 객체 A 07h(웅크린 괴물) 1마리, 매개변수 A0h
    .byte $67,$0A,$70                               ; 9:A70C  행 103: 편대 5 = 객체 A 07h(웅크린 괴물) 1마리, 매개변수 70h
    .byte $6F,$0A,$80                               ; 9:A70F  행 111: 편대 5 = 객체 A 07h(웅크린 괴물) 1마리, 매개변수 80h
    .byte $77,$0A,$70                               ; 9:A712  행 119: 편대 5 = 객체 A 07h(웅크린 괴물) 1마리, 매개변수 70h
    .byte $8B,$04,$80                               ; 9:A715  행 139: 편대 2 = 객체 A 03h(뿔 난 머리) 1마리, 매개변수 80h
    .byte $93,$04,$40                               ; 9:A718  행 147: 편대 2 = 객체 A 03h(뿔 난 머리) 1마리, 매개변수 40h
    .byte $00,$00                                   ; 9:A71B  끝

; ---- spawn_a_area02   원본 9:A71D-A76Fh  (원본 파일 1271Dh, 83바이트)
; 구역 2(스테이지 1, 3열)의 객체 A 편대 목록. {스크롤 행 | 종류<<9, 매개변수} 3바이트씩, 종류 0으로 끝.
d_spawn_a_area02:
    .byte $0B,$18,$60                               ; 9:A71D  행 11: 편대 12 = 객체 A 15h(회색 바위) 1마리, 매개변수 60h
    .byte $13,$18,$60                               ; 9:A720  행 19: 편대 12 = 객체 A 15h(회색 바위) 1마리, 매개변수 60h
    .byte $17,$18,$F0                               ; 9:A723  행 23: 편대 12 = 객체 A 15h(회색 바위) 1마리, 매개변수 F0h
    .byte $27,$04,$40                               ; 9:A726  행 39: 편대 2 = 객체 A 03h(뿔 난 머리) 1마리, 매개변수 40h
    .byte $2B,$04,$20                               ; 9:A729  행 43: 편대 2 = 객체 A 03h(뿔 난 머리) 1마리, 매개변수 20h
    .byte $33,$04,$40                               ; 9:A72C  행 51: 편대 2 = 객체 A 03h(뿔 난 머리) 1마리, 매개변수 40h
    .byte $3F,$04,$A0                               ; 9:A72F  행 63: 편대 2 = 객체 A 03h(뿔 난 머리) 1마리, 매개변수 A0h
    .byte $43,$04,$40                               ; 9:A732  행 67: 편대 2 = 객체 A 03h(뿔 난 머리) 1마리, 매개변수 40h
    .byte $53,$10,$60                               ; 9:A735  행 83: 편대 8 = 객체 A 0Dh(납작한 것) 1마리, 매개변수 60h
    .byte $5B,$10,$A0                               ; 9:A738  행 91: 편대 8 = 객체 A 0Dh(납작한 것) 1마리, 매개변수 A0h
    .byte $6B,$04,$50                               ; 9:A73B  행 107: 편대 2 = 객체 A 03h(뿔 난 머리) 1마리, 매개변수 50h
    .byte $6F,$04,$A0                               ; 9:A73E  행 111: 편대 2 = 객체 A 03h(뿔 난 머리) 1마리, 매개변수 A0h
    .byte $79,$04,$40                               ; 9:A741  행 121: 편대 2 = 객체 A 03h(뿔 난 머리) 1마리, 매개변수 40h
    .byte $7B,$04,$C0                               ; 9:A744  행 123: 편대 2 = 객체 A 03h(뿔 난 머리) 1마리, 매개변수 C0h
    .byte $7B,$10,$60                               ; 9:A747  행 123: 편대 8 = 객체 A 0Dh(납작한 것) 1마리, 매개변수 60h
    .byte $7F,$10,$A0                               ; 9:A74A  행 127: 편대 8 = 객체 A 0Dh(납작한 것) 1마리, 매개변수 A0h
    .byte $85,$10,$30                               ; 9:A74D  행 133: 편대 8 = 객체 A 0Dh(납작한 것) 1마리, 매개변수 30h
    .byte $86,$10,$C0                               ; 9:A750  행 134: 편대 8 = 객체 A 0Dh(납작한 것) 1마리, 매개변수 C0h
    .byte $87,$04,$60                               ; 9:A753  행 135: 편대 2 = 객체 A 03h(뿔 난 머리) 1마리, 매개변수 60h
    .byte $8B,$04,$C0                               ; 9:A756  행 139: 편대 2 = 객체 A 03h(뿔 난 머리) 1마리, 매개변수 C0h
    .byte $8F,$10,$A0                               ; 9:A759  행 143: 편대 8 = 객체 A 0Dh(납작한 것) 1마리, 매개변수 A0h
    .byte $A3,$18,$10                               ; 9:A75C  행 163: 편대 12 = 객체 A 15h(회색 바위) 1마리, 매개변수 10h
    .byte $AF,$06,$00                               ; 9:A75F  행 175: 편대 3 = 객체 A 04h(붉은 뿔 악마) 1마리, 매개변수 00h
    .byte $AF,$18,$70                               ; 9:A762  행 175: 편대 12 = 객체 A 15h(회색 바위) 1마리, 매개변수 70h
    .byte $AF,$18,$F0                               ; 9:A765  행 175: 편대 12 = 객체 A 15h(회색 바위) 1마리, 매개변수 F0h
    .byte $BB,$18,$70                               ; 9:A768  행 187: 편대 12 = 객체 A 15h(회색 바위) 1마리, 매개변수 70h
    .byte $BB,$18,$F0                               ; 9:A76B  행 187: 편대 12 = 객체 A 15h(회색 바위) 1마리, 매개변수 F0h
    .byte $00,$00                                   ; 9:A76E  끝

; ---- spawn_a_area03   원본 9:A770-A7A7h  (원본 파일 12770h, 56바이트)
; 구역 3(스테이지 2, 1열)의 객체 A 편대 목록. {스크롤 행 | 종류<<9, 매개변수} 3바이트씩, 종류 0으로 끝.
d_spawn_a_area03:
    .byte $06,$02,$00                               ; 9:A770  행 6: 편대 1 = 객체 A 02h(괴물 얼굴) 8마리, 매개변수 00h
    .byte $1E,$14,$60                               ; 9:A773  행 30: 편대 10 = 객체 A 10h(땅속 머리) 4마리, 매개변수 60h
    .byte $55,$16,$80                               ; 9:A776  행 85: 편대 11 = 객체 A 11h(미로 배회형) 1마리, 매개변수 80h
    .byte $59,$16,$50                               ; 9:A779  행 89: 편대 11 = 객체 A 11h(미로 배회형) 1마리, 매개변수 50h
    .byte $5B,$16,$40                               ; 9:A77C  행 91: 편대 11 = 객체 A 11h(미로 배회형) 1마리, 매개변수 40h
    .byte $5D,$16,$60                               ; 9:A77F  행 93: 편대 11 = 객체 A 11h(미로 배회형) 1마리, 매개변수 60h
    .byte $5D,$16,$90                               ; 9:A782  행 93: 편대 11 = 객체 A 11h(미로 배회형) 1마리, 매개변수 90h
    .byte $5D,$16,$B0                               ; 9:A785  행 93: 편대 11 = 객체 A 11h(미로 배회형) 1마리, 매개변수 B0h
    .byte $63,$16,$50                               ; 9:A788  행 99: 편대 11 = 객체 A 11h(미로 배회형) 1마리, 매개변수 50h
    .byte $63,$16,$70                               ; 9:A78B  행 99: 편대 11 = 객체 A 11h(미로 배회형) 1마리, 매개변수 70h
    .byte $63,$16,$C0                               ; 9:A78E  행 99: 편대 11 = 객체 A 11h(미로 배회형) 1마리, 매개변수 C0h
    .byte $65,$16,$B0                               ; 9:A791  행 101: 편대 11 = 객체 A 11h(미로 배회형) 1마리, 매개변수 B0h
    .byte $66,$16,$D0                               ; 9:A794  행 102: 편대 11 = 객체 A 11h(미로 배회형) 1마리, 매개변수 D0h
    .byte $69,$16,$50                               ; 9:A797  행 105: 편대 11 = 객체 A 11h(미로 배회형) 1마리, 매개변수 50h
    .byte $69,$16,$80                               ; 9:A79A  행 105: 편대 11 = 객체 A 11h(미로 배회형) 1마리, 매개변수 80h
    .byte $6B,$16,$B0                               ; 9:A79D  행 107: 편대 11 = 객체 A 11h(미로 배회형) 1마리, 매개변수 B0h
    .byte $AF,$02,$00                               ; 9:A7A0  행 175: 편대 1 = 객체 A 02h(괴물 얼굴) 8마리, 매개변수 00h
    .byte $CF,$02,$00                               ; 9:A7A3  행 207: 편대 1 = 객체 A 02h(괴물 얼굴) 8마리, 매개변수 00h
    .byte $00,$00                                   ; 9:A7A6  끝

; ---- spawn_a_area04   원본 9:A7A8-A803h  (원본 파일 127A8h, 92바이트)
; 구역 4(스테이지 2, 2열)의 객체 A 편대 목록. {스크롤 행 | 종류<<9, 매개변수} 3바이트씩, 종류 0으로 끝.
d_spawn_a_area04:
    .byte $2B,$0E,$60                               ; 9:A7A8  행 43: 편대 7 = 객체 A 0Ch(이빨 난 네모 얼굴) 1마리, 매개변수 60h
    .byte $2D,$0E,$B0                               ; 9:A7AB  행 45: 편대 7 = 객체 A 0Ch(이빨 난 네모 얼굴) 1마리, 매개변수 B0h
    .byte $34,$0E,$30                               ; 9:A7AE  행 52: 편대 7 = 객체 A 0Ch(이빨 난 네모 얼굴) 1마리, 매개변수 30h
    .byte $3A,$0E,$90                               ; 9:A7B1  행 58: 편대 7 = 객체 A 0Ch(이빨 난 네모 얼굴) 1마리, 매개변수 90h
    .byte $3F,$0E,$50                               ; 9:A7B4  행 63: 편대 7 = 객체 A 0Ch(이빨 난 네모 얼굴) 1마리, 매개변수 50h
    .byte $41,$0E,$A0                               ; 9:A7B7  행 65: 편대 7 = 객체 A 0Ch(이빨 난 네모 얼굴) 1마리, 매개변수 A0h
    .byte $43,$0E,$30                               ; 9:A7BA  행 67: 편대 7 = 객체 A 0Ch(이빨 난 네모 얼굴) 1마리, 매개변수 30h
    .byte $45,$0E,$90                               ; 9:A7BD  행 69: 편대 7 = 객체 A 0Ch(이빨 난 네모 얼굴) 1마리, 매개변수 90h
    .byte $47,$0E,$C0                               ; 9:A7C0  행 71: 편대 7 = 객체 A 0Ch(이빨 난 네모 얼굴) 1마리, 매개변수 C0h
    .byte $4D,$0E,$80                               ; 9:A7C3  행 77: 편대 7 = 객체 A 0Ch(이빨 난 네모 얼굴) 1마리, 매개변수 80h
    .byte $4D,$0E,$D0                               ; 9:A7C6  행 77: 편대 7 = 객체 A 0Ch(이빨 난 네모 얼굴) 1마리, 매개변수 D0h
    .byte $4F,$0E,$50                               ; 9:A7C9  행 79: 편대 7 = 객체 A 0Ch(이빨 난 네모 얼굴) 1마리, 매개변수 50h
    .byte $53,$0E,$90                               ; 9:A7CC  행 83: 편대 7 = 객체 A 0Ch(이빨 난 네모 얼굴) 1마리, 매개변수 90h
    .byte $5B,$0E,$D0                               ; 9:A7CF  행 91: 편대 7 = 객체 A 0Ch(이빨 난 네모 얼굴) 1마리, 매개변수 D0h
    .byte $63,$0E,$A0                               ; 9:A7D2  행 99: 편대 7 = 객체 A 0Ch(이빨 난 네모 얼굴) 1마리, 매개변수 A0h
    .byte $7F,$10,$D0                               ; 9:A7D5  행 127: 편대 8 = 객체 A 0Dh(납작한 것) 1마리, 매개변수 D0h
    .byte $87,$10,$A0                               ; 9:A7D8  행 135: 편대 8 = 객체 A 0Dh(납작한 것) 1마리, 매개변수 A0h
    .byte $89,$10,$50                               ; 9:A7DB  행 137: 편대 8 = 객체 A 0Dh(납작한 것) 1마리, 매개변수 50h
    .byte $89,$10,$30                               ; 9:A7DE  행 137: 편대 8 = 객체 A 0Dh(납작한 것) 1마리, 매개변수 30h
    .byte $8D,$10,$30                               ; 9:A7E1  행 141: 편대 8 = 객체 A 0Dh(납작한 것) 1마리, 매개변수 30h
    .byte $8F,$10,$70                               ; 9:A7E4  행 143: 편대 8 = 객체 A 0Dh(납작한 것) 1마리, 매개변수 70h
    .byte $90,$10,$C0                               ; 9:A7E7  행 144: 편대 8 = 객체 A 0Dh(납작한 것) 1마리, 매개변수 C0h
    .byte $91,$10,$A0                               ; 9:A7EA  행 145: 편대 8 = 객체 A 0Dh(납작한 것) 1마리, 매개변수 A0h
    .byte $92,$10,$D0                               ; 9:A7ED  행 146: 편대 8 = 객체 A 0Dh(납작한 것) 1마리, 매개변수 D0h
    .byte $A5,$0E,$D0                               ; 9:A7F0  행 165: 편대 7 = 객체 A 0Ch(이빨 난 네모 얼굴) 1마리, 매개변수 D0h
    .byte $A6,$0E,$70                               ; 9:A7F3  행 166: 편대 7 = 객체 A 0Ch(이빨 난 네모 얼굴) 1마리, 매개변수 70h
    .byte $AD,$0E,$30                               ; 9:A7F6  행 173: 편대 7 = 객체 A 0Ch(이빨 난 네모 얼굴) 1마리, 매개변수 30h
    .byte $AD,$0E,$A0                               ; 9:A7F9  행 173: 편대 7 = 객체 A 0Ch(이빨 난 네모 얼굴) 1마리, 매개변수 A0h
    .byte $B5,$0E,$D0                               ; 9:A7FC  행 181: 편대 7 = 객체 A 0Ch(이빨 난 네모 얼굴) 1마리, 매개변수 D0h
    .byte $B7,$0E,$50                               ; 9:A7FF  행 183: 편대 7 = 객체 A 0Ch(이빨 난 네모 얼굴) 1마리, 매개변수 50h
    .byte $00,$00                                   ; 9:A802  끝

; ---- spawn_a_area05   원본 9:A804-A853h  (원본 파일 12804h, 80바이트)
; 구역 5(스테이지 2, 3열)의 객체 A 편대 목록. {스크롤 행 | 종류<<9, 매개변수} 3바이트씩, 종류 0으로 끝.
d_spawn_a_area05:
    .byte $0F,$06,$00                               ; 9:A804  행 15: 편대 3 = 객체 A 04h(붉은 뿔 악마) 1마리, 매개변수 00h
    .byte $25,$06,$00                               ; 9:A807  행 37: 편대 3 = 객체 A 04h(붉은 뿔 악마) 1마리, 매개변수 00h
    .byte $4B,$14,$80                               ; 9:A80A  행 75: 편대 10 = 객체 A 10h(땅속 머리) 4마리, 매개변수 80h
    .byte $59,$14,$90                               ; 9:A80D  행 89: 편대 10 = 객체 A 10h(땅속 머리) 4마리, 매개변수 90h
    .byte $5D,$14,$30                               ; 9:A810  행 93: 편대 10 = 객체 A 10h(땅속 머리) 4마리, 매개변수 30h
    .byte $63,$18,$F0                               ; 9:A813  행 99: 편대 12 = 객체 A 15h(회색 바위) 1마리, 매개변수 F0h
    .byte $69,$10,$B0                               ; 9:A816  행 105: 편대 8 = 객체 A 0Dh(납작한 것) 1마리, 매개변수 B0h
    .byte $6B,$10,$60                               ; 9:A819  행 107: 편대 8 = 객체 A 0Dh(납작한 것) 1마리, 매개변수 60h
    .byte $6C,$10,$30                               ; 9:A81C  행 108: 편대 8 = 객체 A 0Dh(납작한 것) 1마리, 매개변수 30h
    .byte $6D,$10,$80                               ; 9:A81F  행 109: 편대 8 = 객체 A 0Dh(납작한 것) 1마리, 매개변수 80h
    .byte $71,$10,$C0                               ; 9:A822  행 113: 편대 8 = 객체 A 0Dh(납작한 것) 1마리, 매개변수 C0h
    .byte $7D,$10,$B0                               ; 9:A825  행 125: 편대 8 = 객체 A 0Dh(납작한 것) 1마리, 매개변수 B0h
    .byte $7F,$10,$60                               ; 9:A828  행 127: 편대 8 = 객체 A 0Dh(납작한 것) 1마리, 매개변수 60h
    .byte $80,$10,$30                               ; 9:A82B  행 128: 편대 8 = 객체 A 0Dh(납작한 것) 1마리, 매개변수 30h
    .byte $81,$10,$80                               ; 9:A82E  행 129: 편대 8 = 객체 A 0Dh(납작한 것) 1마리, 매개변수 80h
    .byte $83,$10,$C0                               ; 9:A831  행 131: 편대 8 = 객체 A 0Dh(납작한 것) 1마리, 매개변수 C0h
    .byte $85,$10,$70                               ; 9:A834  행 133: 편대 8 = 객체 A 0Dh(납작한 것) 1마리, 매개변수 70h
    .byte $89,$10,$B0                               ; 9:A837  행 137: 편대 8 = 객체 A 0Dh(납작한 것) 1마리, 매개변수 B0h
    .byte $8D,$10,$70                               ; 9:A83A  행 141: 편대 8 = 객체 A 0Dh(납작한 것) 1마리, 매개변수 70h
    .byte $91,$10,$90                               ; 9:A83D  행 145: 편대 8 = 객체 A 0Dh(납작한 것) 1마리, 매개변수 90h
    .byte $93,$10,$C0                               ; 9:A840  행 147: 편대 8 = 객체 A 0Dh(납작한 것) 1마리, 매개변수 C0h
    .byte $9B,$0C,$80                               ; 9:A843  행 155: 편대 6 = 객체 A 0Ah(눈알 머리) 1마리, 매개변수 80h
    .byte $A7,$0C,$80                               ; 9:A846  행 167: 편대 6 = 객체 A 0Ah(눈알 머리) 1마리, 매개변수 80h
    .byte $C0,$10,$90                               ; 9:A849  행 192: 편대 8 = 객체 A 0Dh(납작한 것) 1마리, 매개변수 90h
    .byte $C1,$10,$20                               ; 9:A84C  행 193: 편대 8 = 객체 A 0Dh(납작한 것) 1마리, 매개변수 20h
    .byte $C3,$10,$C0                               ; 9:A84F  행 195: 편대 8 = 객체 A 0Dh(납작한 것) 1마리, 매개변수 C0h
    .byte $00,$00                                   ; 9:A852  끝

; ---- spawn_a_area06   원본 9:A854-A87Fh  (원본 파일 12854h, 44바이트)
; 구역 6(스테이지 3, 1열)의 객체 A 편대 목록. {스크롤 행 | 종류<<9, 매개변수} 3바이트씩, 종류 0으로 끝.
d_spawn_a_area06:
    .byte $08,$14,$30                               ; 9:A854  행 8: 편대 10 = 객체 A 10h(땅속 머리) 4마리, 매개변수 30h
    .byte $1B,$14,$50                               ; 9:A857  행 27: 편대 10 = 객체 A 10h(땅속 머리) 4마리, 매개변수 50h
    .byte $23,$12,$30                               ; 9:A85A  행 35: 편대 9 = 객체 A 0Fh(큰 도약 괴물) 1마리, 매개변수 30h
    .byte $37,$12,$70                               ; 9:A85D  행 55: 편대 9 = 객체 A 0Fh(큰 도약 괴물) 1마리, 매개변수 70h
    .byte $44,$14,$40                               ; 9:A860  행 68: 편대 10 = 객체 A 10h(땅속 머리) 4마리, 매개변수 40h
    .byte $5F,$12,$90                               ; 9:A863  행 95: 편대 9 = 객체 A 0Fh(큰 도약 괴물) 1마리, 매개변수 90h
    .byte $72,$14,$60                               ; 9:A866  행 114: 편대 10 = 객체 A 10h(땅속 머리) 4마리, 매개변수 60h
    .byte $6F,$12,$B0                               ; 9:A869  행 111: 편대 9 = 객체 A 0Fh(큰 도약 괴물) 1마리, 매개변수 B0h - 순서가 어긋나 나오지 않음
    .byte $77,$12,$70                               ; 9:A86C  행 119: 편대 9 = 객체 A 0Fh(큰 도약 괴물) 1마리, 매개변수 70h
    .byte $83,$12,$30                               ; 9:A86F  행 131: 편대 9 = 객체 A 0Fh(큰 도약 괴물) 1마리, 매개변수 30h
    .byte $90,$14,$50                               ; 9:A872  행 144: 편대 10 = 객체 A 10h(땅속 머리) 4마리, 매개변수 50h
    .byte $9F,$12,$30                               ; 9:A875  행 159: 편대 9 = 객체 A 0Fh(큰 도약 괴물) 1마리, 매개변수 30h
    .byte $A8,$12,$B0                               ; 9:A878  행 168: 편대 9 = 객체 A 0Fh(큰 도약 괴물) 1마리, 매개변수 B0h
    .byte $B7,$12,$50                               ; 9:A87B  행 183: 편대 9 = 객체 A 0Fh(큰 도약 괴물) 1마리, 매개변수 50h
    .byte $00,$00                                   ; 9:A87E  끝

; ---- spawn_a_area07   원본 9:A880-A899h  (원본 파일 12880h, 26바이트)
; 구역 7(스테이지 3, 2열)의 객체 A 편대 목록. {스크롤 행 | 종류<<9, 매개변수} 3바이트씩, 종류 0으로 끝.
d_spawn_a_area07:
    .byte $34,$14,$70                               ; 9:A880  행 52: 편대 10 = 객체 A 10h(땅속 머리) 4마리, 매개변수 70h
    .byte $5F,$02,$00                               ; 9:A883  행 95: 편대 1 = 객체 A 02h(괴물 얼굴) 8마리, 매개변수 00h
    .byte $6F,$02,$00                               ; 9:A886  행 111: 편대 1 = 객체 A 02h(괴물 얼굴) 8마리, 매개변수 00h
    .byte $AC,$18,$F0                               ; 9:A889  행 172: 편대 12 = 객체 A 15h(회색 바위) 1마리, 매개변수 F0h
    .byte $AF,$02,$00                               ; 9:A88C  행 175: 편대 1 = 객체 A 02h(괴물 얼굴) 8마리, 매개변수 00h
    .byte $B0,$18,$10                               ; 9:A88F  행 176: 편대 12 = 객체 A 15h(회색 바위) 1마리, 매개변수 10h
    .byte $BC,$18,$F0                               ; 9:A892  행 188: 편대 12 = 객체 A 15h(회색 바위) 1마리, 매개변수 F0h
    .byte $BF,$02,$00                               ; 9:A895  행 191: 편대 1 = 객체 A 02h(괴물 얼굴) 8마리, 매개변수 00h
    .byte $00,$00                                   ; 9:A898  끝

; ---- spawn_a_area08   원본 9:A89A-A8C8h  (원본 파일 1289Ah, 47바이트)
; 구역 8(스테이지 3, 3열)의 객체 A 편대 목록. {스크롤 행 | 종류<<9, 매개변수} 3바이트씩, 종류 0으로 끝.
d_spawn_a_area08:
    .byte $0B,$02,$00                               ; 9:A89A  행 11: 편대 1 = 객체 A 02h(괴물 얼굴) 8마리, 매개변수 00h
    .byte $18,$18,$10                               ; 9:A89D  행 24: 편대 12 = 객체 A 15h(회색 바위) 1마리, 매개변수 10h
    .byte $1F,$02,$00                               ; 9:A8A0  행 31: 편대 1 = 객체 A 02h(괴물 얼굴) 8마리, 매개변수 00h
    .byte $20,$18,$F0                               ; 9:A8A3  행 32: 편대 12 = 객체 A 15h(회색 바위) 1마리, 매개변수 F0h
    .byte $3B,$02,$00                               ; 9:A8A6  행 59: 편대 1 = 객체 A 02h(괴물 얼굴) 8마리, 매개변수 00h
    .byte $4B,$08,$00                               ; 9:A8A9  행 75: 편대 4 = 객체 A 06h(웃는 둥근 머리) 2마리, 매개변수 00h
    .byte $50,$18,$F0                               ; 9:A8AC  행 80: 편대 12 = 객체 A 15h(회색 바위) 1마리, 매개변수 F0h
    .byte $53,$02,$00                               ; 9:A8AF  행 83: 편대 1 = 객체 A 02h(괴물 얼굴) 8마리, 매개변수 00h
    .byte $54,$18,$10                               ; 9:A8B2  행 84: 편대 12 = 객체 A 15h(회색 바위) 1마리, 매개변수 10h
    .byte $58,$18,$F0                               ; 9:A8B5  행 88: 편대 12 = 객체 A 15h(회색 바위) 1마리, 매개변수 F0h
    .byte $63,$08,$00                               ; 9:A8B8  행 99: 편대 4 = 객체 A 06h(웃는 둥근 머리) 2마리, 매개변수 00h
    .byte $67,$02,$00                               ; 9:A8BB  행 103: 편대 1 = 객체 A 02h(괴물 얼굴) 8마리, 매개변수 00h
    .byte $93,$02,$00                               ; 9:A8BE  행 147: 편대 1 = 객체 A 02h(괴물 얼굴) 8마리, 매개변수 00h
    .byte $9B,$02,$00                               ; 9:A8C1  행 155: 편대 1 = 객체 A 02h(괴물 얼굴) 8마리, 매개변수 00h
    .byte $BB,$02,$00                               ; 9:A8C4  행 187: 편대 1 = 객체 A 02h(괴물 얼굴) 8마리, 매개변수 00h
    .byte $00,$00                                   ; 9:A8C7  끝

; ---- spawn_a_area09   원본 9:A8C9-A915h  (원본 파일 128C9h, 77바이트)
; 구역 9(스테이지 4, 1열)의 객체 A 편대 목록. {스크롤 행 | 종류<<9, 매개변수} 3바이트씩, 종류 0으로 끝.
d_spawn_a_area09:
    .byte $0B,$10,$C0                               ; 9:A8C9  행 11: 편대 8 = 객체 A 0Dh(납작한 것) 1마리, 매개변수 C0h
    .byte $0F,$10,$30                               ; 9:A8CC  행 15: 편대 8 = 객체 A 0Dh(납작한 것) 1마리, 매개변수 30h
    .byte $19,$10,$B0                               ; 9:A8CF  행 25: 편대 8 = 객체 A 0Dh(납작한 것) 1마리, 매개변수 B0h
    .byte $1F,$18,$10                               ; 9:A8D2  행 31: 편대 12 = 객체 A 15h(회색 바위) 1마리, 매개변수 10h
    .byte $27,$18,$50                               ; 9:A8D5  행 39: 편대 12 = 객체 A 15h(회색 바위) 1마리, 매개변수 50h
    .byte $28,$18,$10                               ; 9:A8D8  행 40: 편대 12 = 객체 A 15h(회색 바위) 1마리, 매개변수 10h
    .byte $2B,$18,$10                               ; 9:A8DB  행 43: 편대 12 = 객체 A 15h(회색 바위) 1마리, 매개변수 10h
    .byte $2D,$18,$50                               ; 9:A8DE  행 45: 편대 12 = 객체 A 15h(회색 바위) 1마리, 매개변수 50h
    .byte $30,$18,$10                               ; 9:A8E1  행 48: 편대 12 = 객체 A 15h(회색 바위) 1마리, 매개변수 10h
    .byte $37,$1A,$80                               ; 9:A8E4  행 55: 편대 13 = 객체 A 17h(천을 쓴 형상) 1마리, 매개변수 80h
    .byte $38,$10,$C0                               ; 9:A8E7  행 56: 편대 8 = 객체 A 0Dh(납작한 것) 1마리, 매개변수 C0h
    .byte $3A,$1A,$60                               ; 9:A8EA  행 58: 편대 13 = 객체 A 17h(천을 쓴 형상) 1마리, 매개변수 60h
    .byte $3D,$10,$30                               ; 9:A8ED  행 61: 편대 8 = 객체 A 0Dh(납작한 것) 1마리, 매개변수 30h
    .byte $43,$0C,$20                               ; 9:A8F0  행 67: 편대 6 = 객체 A 0Ah(눈알 머리) 1마리, 매개변수 20h
    .byte $73,$08,$00                               ; 9:A8F3  행 115: 편대 4 = 객체 A 06h(웃는 둥근 머리) 2마리, 매개변수 00h
    .byte $77,$1A,$A0                               ; 9:A8F6  행 119: 편대 13 = 객체 A 17h(천을 쓴 형상) 1마리, 매개변수 A0h
    .byte $7A,$08,$00                               ; 9:A8F9  행 122: 편대 4 = 객체 A 06h(웃는 둥근 머리) 2마리, 매개변수 00h
    .byte $7F,$10,$D0                               ; 9:A8FC  행 127: 편대 8 = 객체 A 0Dh(납작한 것) 1마리, 매개변수 D0h
    .byte $82,$10,$20                               ; 9:A8FF  행 130: 편대 8 = 객체 A 0Dh(납작한 것) 1마리, 매개변수 20h
    .byte $83,$08,$00                               ; 9:A902  행 131: 편대 4 = 객체 A 06h(웃는 둥근 머리) 2마리, 매개변수 00h
    .byte $86,$10,$D0                               ; 9:A905  행 134: 편대 8 = 객체 A 0Dh(납작한 것) 1마리, 매개변수 D0h
    .byte $87,$1A,$70                               ; 9:A908  행 135: 편대 13 = 객체 A 17h(천을 쓴 형상) 1마리, 매개변수 70h
    .byte $8A,$1A,$40                               ; 9:A90B  행 138: 편대 13 = 객체 A 17h(천을 쓴 형상) 1마리, 매개변수 40h
    .byte $8C,$08,$00                               ; 9:A90E  행 140: 편대 4 = 객체 A 06h(웃는 둥근 머리) 2마리, 매개변수 00h
    .byte $93,$08,$00                               ; 9:A911  행 147: 편대 4 = 객체 A 06h(웃는 둥근 머리) 2마리, 매개변수 00h
    .byte $00,$00                                   ; 9:A914  끝

; ---- spawn_a_area10   원본 9:A916-A953h  (원본 파일 12916h, 62바이트)
; 구역 10(스테이지 4, 2열)의 객체 A 편대 목록. {스크롤 행 | 종류<<9, 매개변수} 3바이트씩, 종류 0으로 끝.
d_spawn_a_area10:
    .byte $01,$18,$10                               ; 9:A916  행 1: 편대 12 = 객체 A 15h(회색 바위) 1마리, 매개변수 10h
    .byte $01,$10,$30                               ; 9:A919  행 1: 편대 8 = 객체 A 0Dh(납작한 것) 1마리, 매개변수 30h
    .byte $01,$10,$C0                               ; 9:A91C  행 1: 편대 8 = 객체 A 0Dh(납작한 것) 1마리, 매개변수 C0h
    .byte $05,$18,$50                               ; 9:A91F  행 5: 편대 12 = 객체 A 15h(회색 바위) 1마리, 매개변수 50h
    .byte $05,$10,$90                               ; 9:A922  행 5: 편대 8 = 객체 A 0Dh(납작한 것) 1마리, 매개변수 90h
    .byte $91,$14,$60                               ; 9:A925  행 145: 편대 10 = 객체 A 10h(땅속 머리) 4마리, 매개변수 60h
    .byte $A3,$10,$D0                               ; 9:A928  행 163: 편대 8 = 객체 A 0Dh(납작한 것) 1마리, 매개변수 D0h
    .byte $A5,$10,$30                               ; 9:A92B  행 165: 편대 8 = 객체 A 0Dh(납작한 것) 1마리, 매개변수 30h
    .byte $A9,$10,$60                               ; 9:A92E  행 169: 편대 8 = 객체 A 0Dh(납작한 것) 1마리, 매개변수 60h
    .byte $AF,$10,$D0                               ; 9:A931  행 175: 편대 8 = 객체 A 0Dh(납작한 것) 1마리, 매개변수 D0h
    .byte $AF,$1A,$80                               ; 9:A934  행 175: 편대 13 = 객체 A 17h(천을 쓴 형상) 1마리, 매개변수 80h
    .byte $B1,$18,$10                               ; 9:A937  행 177: 편대 12 = 객체 A 15h(회색 바위) 1마리, 매개변수 10h
    .byte $B1,$1A,$A0                               ; 9:A93A  행 177: 편대 13 = 객체 A 17h(천을 쓴 형상) 1마리, 매개변수 A0h
    .byte $B3,$18,$50                               ; 9:A93D  행 179: 편대 12 = 객체 A 15h(회색 바위) 1마리, 매개변수 50h
    .byte $B5,$1A,$C0                               ; 9:A940  행 181: 편대 13 = 객체 A 17h(천을 쓴 형상) 1마리, 매개변수 C0h
    .byte $B6,$10,$D0                               ; 9:A943  행 182: 편대 8 = 객체 A 0Dh(납작한 것) 1마리, 매개변수 D0h
    .byte $B9,$18,$10                               ; 9:A946  행 185: 편대 12 = 객체 A 15h(회색 바위) 1마리, 매개변수 10h
    .byte $BA,$10,$60                               ; 9:A949  행 186: 편대 8 = 객체 A 0Dh(납작한 것) 1마리, 매개변수 60h
    .byte $BB,$18,$40                               ; 9:A94C  행 187: 편대 12 = 객체 A 15h(회색 바위) 1마리, 매개변수 40h
    .byte $BE,$18,$10                               ; 9:A94F  행 190: 편대 12 = 객체 A 15h(회색 바위) 1마리, 매개변수 10h
    .byte $00,$00                                   ; 9:A952  끝

; ---- spawn_a_area11   원본 9:A954-A985h  (원본 파일 12954h, 50바이트)
; 구역 11(스테이지 4, 3열)의 객체 A 편대 목록. {스크롤 행 | 종류<<9, 매개변수} 3바이트씩, 종류 0으로 끝.
d_spawn_a_area11:
    .byte $11,$02,$00                               ; 9:A954  행 17: 편대 1 = 객체 A 02h(괴물 얼굴) 8마리, 매개변수 00h
    .byte $23,$02,$00                               ; 9:A957  행 35: 편대 1 = 객체 A 02h(괴물 얼굴) 8마리, 매개변수 00h
    .byte $37,$14,$90                               ; 9:A95A  행 55: 편대 10 = 객체 A 10h(땅속 머리) 4마리, 매개변수 90h
    .byte $41,$14,$60                               ; 9:A95D  행 65: 편대 10 = 객체 A 10h(땅속 머리) 4마리, 매개변수 60h
    .byte $5F,$1E,$00                               ; 9:A960  행 95: 편대 15 = 객체 A 19h(해골 병사) 1마리, 매개변수 00h
    .byte $65,$1E,$00                               ; 9:A963  행 101: 편대 15 = 객체 A 19h(해골 병사) 1마리, 매개변수 00h
    .byte $67,$1E,$00                               ; 9:A966  행 103: 편대 15 = 객체 A 19h(해골 병사) 1마리, 매개변수 00h
    .byte $6F,$1E,$00                               ; 9:A969  행 111: 편대 15 = 객체 A 19h(해골 병사) 1마리, 매개변수 00h
    .byte $74,$1E,$00                               ; 9:A96C  행 116: 편대 15 = 객체 A 19h(해골 병사) 1마리, 매개변수 00h
    .byte $79,$1E,$00                               ; 9:A96F  행 121: 편대 15 = 객체 A 19h(해골 병사) 1마리, 매개변수 00h
    .byte $7D,$1E,$00                               ; 9:A972  행 125: 편대 15 = 객체 A 19h(해골 병사) 1마리, 매개변수 00h
    .byte $83,$1E,$00                               ; 9:A975  행 131: 편대 15 = 객체 A 19h(해골 병사) 1마리, 매개변수 00h
    .byte $97,$1A,$20                               ; 9:A978  행 151: 편대 13 = 객체 A 17h(천을 쓴 형상) 1마리, 매개변수 20h
    .byte $A3,$1A,$A0                               ; 9:A97B  행 163: 편대 13 = 객체 A 17h(천을 쓴 형상) 1마리, 매개변수 A0h
    .byte $A7,$1A,$80                               ; 9:A97E  행 167: 편대 13 = 객체 A 17h(천을 쓴 형상) 1마리, 매개변수 80h
    .byte $AF,$1A,$60                               ; 9:A981  행 175: 편대 13 = 객체 A 17h(천을 쓴 형상) 1마리, 매개변수 60h
    .byte $00,$00                                   ; 9:A984  끝

; ---- spawn_a_area12   원본 9:A986-A9F6h  (원본 파일 12986h, 113바이트)
; 구역 12(스테이지 5, 1열)의 객체 A 편대 목록. {스크롤 행 | 종류<<9, 매개변수} 3바이트씩, 종류 0으로 끝.
d_spawn_a_area12:
    .byte $01,$10,$C0                               ; 9:A986  행 1: 편대 8 = 객체 A 0Dh(납작한 것) 1마리, 매개변수 C0h
    .byte $05,$10,$20                               ; 9:A989  행 5: 편대 8 = 객체 A 0Dh(납작한 것) 1마리, 매개변수 20h
    .byte $05,$10,$A0                               ; 9:A98C  행 5: 편대 8 = 객체 A 0Dh(납작한 것) 1마리, 매개변수 A0h
    .byte $09,$10,$C0                               ; 9:A98F  행 9: 편대 8 = 객체 A 0Dh(납작한 것) 1마리, 매개변수 C0h
    .byte $0B,$10,$20                               ; 9:A992  행 11: 편대 8 = 객체 A 0Dh(납작한 것) 1마리, 매개변수 20h
    .byte $11,$10,$40                               ; 9:A995  행 17: 편대 8 = 객체 A 0Dh(납작한 것) 1마리, 매개변수 40h
    .byte $19,$10,$B0                               ; 9:A998  행 25: 편대 8 = 객체 A 0Dh(납작한 것) 1마리, 매개변수 B0h
    .byte $1F,$20,$00                               ; 9:A99B  행 31: 편대 16 = 객체 A 1Ah(마른 인간형) 1마리, 매개변수 00h
    .byte $25,$1A,$C0                               ; 9:A99E  행 37: 편대 13 = 객체 A 17h(천을 쓴 형상) 1마리, 매개변수 C0h
    .byte $29,$20,$00                               ; 9:A9A1  행 41: 편대 16 = 객체 A 1Ah(마른 인간형) 1마리, 매개변수 00h
    .byte $2B,$1A,$30                               ; 9:A9A4  행 43: 편대 13 = 객체 A 17h(천을 쓴 형상) 1마리, 매개변수 30h
    .byte $30,$1A,$A0                               ; 9:A9A7  행 48: 편대 13 = 객체 A 17h(천을 쓴 형상) 1마리, 매개변수 A0h
    .byte $33,$20,$00                               ; 9:A9AA  행 51: 편대 16 = 객체 A 1Ah(마른 인간형) 1마리, 매개변수 00h
    .byte $3B,$20,$00                               ; 9:A9AD  행 59: 편대 16 = 객체 A 1Ah(마른 인간형) 1마리, 매개변수 00h
    .byte $3B,$1A,$80                               ; 9:A9B0  행 59: 편대 13 = 객체 A 17h(천을 쓴 형상) 1마리, 매개변수 80h
    .byte $41,$20,$00                               ; 9:A9B3  행 65: 편대 16 = 객체 A 1Ah(마른 인간형) 1마리, 매개변수 00h
    .byte $4B,$18,$B0                               ; 9:A9B6  행 75: 편대 12 = 객체 A 15h(회색 바위) 1마리, 매개변수 B0h
    .byte $4D,$0A,$81                               ; 9:A9B9  행 77: 편대 5 = 객체 A 07h(웅크린 괴물) 1마리, 매개변수 81h
    .byte $4F,$0A,$D1                               ; 9:A9BC  행 79: 편대 5 = 객체 A 07h(웅크린 괴물) 1마리, 매개변수 D1h
    .byte $53,$0A,$C1                               ; 9:A9BF  행 83: 편대 5 = 객체 A 07h(웅크린 괴물) 1마리, 매개변수 C1h
    .byte $57,$0A,$61                               ; 9:A9C2  행 87: 편대 5 = 객체 A 07h(웅크린 괴물) 1마리, 매개변수 61h
    .byte $5B,$18,$B0                               ; 9:A9C5  행 91: 편대 12 = 객체 A 15h(회색 바위) 1마리, 매개변수 B0h
    .byte $5B,$0A,$D1                               ; 9:A9C8  행 91: 편대 5 = 객체 A 07h(웅크린 괴물) 1마리, 매개변수 D1h
    .byte $5F,$0A,$C1                               ; 9:A9CB  행 95: 편대 5 = 객체 A 07h(웅크린 괴물) 1마리, 매개변수 C1h
    .byte $60,$0A,$21                               ; 9:A9CE  행 96: 편대 5 = 객체 A 07h(웅크린 괴물) 1마리, 매개변수 21h
    .byte $63,$18,$70                               ; 9:A9D1  행 99: 편대 12 = 객체 A 15h(회색 바위) 1마리, 매개변수 70h
    .byte $64,$18,$B0                               ; 9:A9D4  행 100: 편대 12 = 객체 A 15h(회색 바위) 1마리, 매개변수 B0h
    .byte $65,$18,$10                               ; 9:A9D7  행 101: 편대 12 = 객체 A 15h(회색 바위) 1마리, 매개변수 10h
    .byte $67,$18,$70                               ; 9:A9DA  행 103: 편대 12 = 객체 A 15h(회색 바위) 1마리, 매개변수 70h
    .byte $69,$1C,$00                               ; 9:A9DD  행 105: 편대 14 = 객체 A 18h(붉은 병사) 1마리, 매개변수 00h
    .byte $6B,$0A,$31                               ; 9:A9E0  행 107: 편대 5 = 객체 A 07h(웅크린 괴물) 1마리, 매개변수 31h
    .byte $6D,$18,$A0                               ; 9:A9E3  행 109: 편대 12 = 객체 A 15h(회색 바위) 1마리, 매개변수 A0h
    .byte $72,$1C,$00                               ; 9:A9E6  행 114: 편대 14 = 객체 A 18h(붉은 병사) 1마리, 매개변수 00h
    .byte $7B,$1A,$B0                               ; 9:A9E9  행 123: 편대 13 = 객체 A 17h(천을 쓴 형상) 1마리, 매개변수 B0h
    .byte $7D,$1A,$C0                               ; 9:A9EC  행 125: 편대 13 = 객체 A 17h(천을 쓴 형상) 1마리, 매개변수 C0h
    .byte $7F,$1A,$80                               ; 9:A9EF  행 127: 편대 13 = 객체 A 17h(천을 쓴 형상) 1마리, 매개변수 80h
    .byte $83,$1A,$50                               ; 9:A9F2  행 131: 편대 13 = 객체 A 17h(천을 쓴 형상) 1마리, 매개변수 50h
    .byte $00,$00                                   ; 9:A9F5  끝

; ---- spawn_a_area13   원본 9:A9F7-AA2Eh  (원본 파일 129F7h, 56바이트)
; 구역 13(스테이지 5, 2열)의 객체 A 편대 목록. {스크롤 행 | 종류<<9, 매개변수} 3바이트씩, 종류 0으로 끝.
d_spawn_a_area13:
    .byte $2B,$0A,$21                               ; 9:A9F7  행 43: 편대 5 = 객체 A 07h(웅크린 괴물) 1마리, 매개변수 21h
    .byte $2B,$0A,$C1                               ; 9:A9FA  행 43: 편대 5 = 객체 A 07h(웅크린 괴물) 1마리, 매개변수 C1h
    .byte $33,$0A,$A1                               ; 9:A9FD  행 51: 편대 5 = 객체 A 07h(웅크린 괴물) 1마리, 매개변수 A1h
    .byte $39,$0A,$41                               ; 9:AA00  행 57: 편대 5 = 객체 A 07h(웅크린 괴물) 1마리, 매개변수 41h
    .byte $3B,$0A,$C1                               ; 9:AA03  행 59: 편대 5 = 객체 A 07h(웅크린 괴물) 1마리, 매개변수 C1h
    .byte $41,$0A,$31                               ; 9:AA06  행 65: 편대 5 = 객체 A 07h(웅크린 괴물) 1마리, 매개변수 31h
    .byte $43,$0A,$61                               ; 9:AA09  행 67: 편대 5 = 객체 A 07h(웅크린 괴물) 1마리, 매개변수 61h
    .byte $43,$0A,$B1                               ; 9:AA0C  행 67: 편대 5 = 객체 A 07h(웅크린 괴물) 1마리, 매개변수 B1h
    .byte $71,$20,$00                               ; 9:AA0F  행 113: 편대 16 = 객체 A 1Ah(마른 인간형) 1마리, 매개변수 00h
    .byte $79,$20,$00                               ; 9:AA12  행 121: 편대 16 = 객체 A 1Ah(마른 인간형) 1마리, 매개변수 00h
    .byte $7F,$20,$00                               ; 9:AA15  행 127: 편대 16 = 객체 A 1Ah(마른 인간형) 1마리, 매개변수 00h
    .byte $85,$20,$00                               ; 9:AA18  행 133: 편대 16 = 객체 A 1Ah(마른 인간형) 1마리, 매개변수 00h
    .byte $91,$18,$50                               ; 9:AA1B  행 145: 편대 12 = 객체 A 15h(회색 바위) 1마리, 매개변수 50h
    .byte $93,$18,$E0                               ; 9:AA1E  행 147: 편대 12 = 객체 A 15h(회색 바위) 1마리, 매개변수 E0h
    .byte $99,$18,$E0                               ; 9:AA21  행 153: 편대 12 = 객체 A 15h(회색 바위) 1마리, 매개변수 E0h
    .byte $9B,$18,$10                               ; 9:AA24  행 155: 편대 12 = 객체 A 15h(회색 바위) 1마리, 매개변수 10h
    .byte $A2,$18,$80                               ; 9:AA27  행 162: 편대 12 = 객체 A 15h(회색 바위) 1마리, 매개변수 80h
    .byte $A7,$1C,$00                               ; 9:AA2A  행 167: 편대 14 = 객체 A 18h(붉은 병사) 1마리, 매개변수 00h
    .byte $00,$00                                   ; 9:AA2D  끝

; ---- spawn_a_area14   원본 9:AA2F-AA84h  (원본 파일 12A2Fh, 86바이트)
; 구역 14(스테이지 5, 3열)의 객체 A 편대 목록. {스크롤 행 | 종류<<9, 매개변수} 3바이트씩, 종류 0으로 끝.
d_spawn_a_area14:
    .byte $07,$0A,$A1                               ; 9:AA2F  행 7: 편대 5 = 객체 A 07h(웅크린 괴물) 1마리, 매개변수 A1h
    .byte $07,$0A,$21                               ; 9:AA32  행 7: 편대 5 = 객체 A 07h(웅크린 괴물) 1마리, 매개변수 21h
    .byte $09,$0A,$71                               ; 9:AA35  행 9: 편대 5 = 객체 A 07h(웅크린 괴물) 1마리, 매개변수 71h
    .byte $27,$1C,$00                               ; 9:AA38  행 39: 편대 14 = 객체 A 18h(붉은 병사) 1마리, 매개변수 00h
    .byte $4F,$1E,$00                               ; 9:AA3B  행 79: 편대 15 = 객체 A 19h(해골 병사) 1마리, 매개변수 00h
    .byte $5B,$1E,$00                               ; 9:AA3E  행 91: 편대 15 = 객체 A 19h(해골 병사) 1마리, 매개변수 00h
    .byte $5F,$1E,$00                               ; 9:AA41  행 95: 편대 15 = 객체 A 19h(해골 병사) 1마리, 매개변수 00h
    .byte $63,$1E,$00                               ; 9:AA44  행 99: 편대 15 = 객체 A 19h(해골 병사) 1마리, 매개변수 00h
    .byte $67,$1E,$00                               ; 9:AA47  행 103: 편대 15 = 객체 A 19h(해골 병사) 1마리, 매개변수 00h
    .byte $6B,$16,$40                               ; 9:AA4A  행 107: 편대 11 = 객체 A 11h(미로 배회형) 1마리, 매개변수 40h
    .byte $6D,$16,$40                               ; 9:AA4D  행 109: 편대 11 = 객체 A 11h(미로 배회형) 1마리, 매개변수 40h
    .byte $6F,$16,$40                               ; 9:AA50  행 111: 편대 11 = 객체 A 11h(미로 배회형) 1마리, 매개변수 40h
    .byte $73,$1E,$00                               ; 9:AA53  행 115: 편대 15 = 객체 A 19h(해골 병사) 1마리, 매개변수 00h
    .byte $77,$16,$40                               ; 9:AA56  행 119: 편대 11 = 객체 A 11h(미로 배회형) 1마리, 매개변수 40h
    .byte $7B,$16,$40                               ; 9:AA59  행 123: 편대 11 = 객체 A 11h(미로 배회형) 1마리, 매개변수 40h
    .byte $7F,$16,$40                               ; 9:AA5C  행 127: 편대 11 = 객체 A 11h(미로 배회형) 1마리, 매개변수 40h
    .byte $83,$16,$40                               ; 9:AA5F  행 131: 편대 11 = 객체 A 11h(미로 배회형) 1마리, 매개변수 40h
    .byte $93,$18,$A0                               ; 9:AA62  행 147: 편대 12 = 객체 A 15h(회색 바위) 1마리, 매개변수 A0h
    .byte $93,$18,$E0                               ; 9:AA65  행 147: 편대 12 = 객체 A 15h(회색 바위) 1마리, 매개변수 E0h
    .byte $9E,$18,$80                               ; 9:AA68  행 158: 편대 12 = 객체 A 15h(회색 바위) 1마리, 매개변수 80h
    .byte $9E,$18,$E0                               ; 9:AA6B  행 158: 편대 12 = 객체 A 15h(회색 바위) 1마리, 매개변수 E0h
    .byte $A7,$18,$80                               ; 9:AA6E  행 167: 편대 12 = 객체 A 15h(회색 바위) 1마리, 매개변수 80h
    .byte $A7,$18,$E0                               ; 9:AA71  행 167: 편대 12 = 객체 A 15h(회색 바위) 1마리, 매개변수 E0h
    .byte $B3,$0A,$A1                               ; 9:AA74  행 179: 편대 5 = 객체 A 07h(웅크린 괴물) 1마리, 매개변수 A1h
    .byte $B9,$0A,$41                               ; 9:AA77  행 185: 편대 5 = 객체 A 07h(웅크린 괴물) 1마리, 매개변수 41h
    .byte $BB,$0A,$91                               ; 9:AA7A  행 187: 편대 5 = 객체 A 07h(웅크린 괴물) 1마리, 매개변수 91h
    .byte $BB,$0A,$21                               ; 9:AA7D  행 187: 편대 5 = 객체 A 07h(웅크린 괴물) 1마리, 매개변수 21h
    .byte $BF,$0A,$51                               ; 9:AA80  행 191: 편대 5 = 객체 A 07h(웅크린 괴물) 1마리, 매개변수 51h
    .byte $00,$00                                   ; 9:AA83  끝

; ---- spawn_a_area15   원본 9:AA85-AAE6h  (원본 파일 12A85h, 98바이트)
; 구역 15(스테이지 6, 1열)의 객체 A 편대 목록. {스크롤 행 | 종류<<9, 매개변수} 3바이트씩, 종류 0으로 끝.
d_spawn_a_area15:
    .byte $03,$04,$60                               ; 9:AA85  행 3: 편대 2 = 객체 A 03h(뿔 난 머리) 1마리, 매개변수 60h
    .byte $03,$0E,$80                               ; 9:AA88  행 3: 편대 7 = 객체 A 0Ch(이빨 난 네모 얼굴) 1마리, 매개변수 80h
    .byte $1F,$20,$00                               ; 9:AA8B  행 31: 편대 16 = 객체 A 1Ah(마른 인간형) 1마리, 매개변수 00h
    .byte $21,$0E,$B0                               ; 9:AA8E  행 33: 편대 7 = 객체 A 0Ch(이빨 난 네모 얼굴) 1마리, 매개변수 B0h
    .byte $29,$0E,$60                               ; 9:AA91  행 41: 편대 7 = 객체 A 0Ch(이빨 난 네모 얼굴) 1마리, 매개변수 60h
    .byte $2B,$0E,$A0                               ; 9:AA94  행 43: 편대 7 = 객체 A 0Ch(이빨 난 네모 얼굴) 1마리, 매개변수 A0h
    .byte $2D,$0E,$D0                               ; 9:AA97  행 45: 편대 7 = 객체 A 0Ch(이빨 난 네모 얼굴) 1마리, 매개변수 D0h
    .byte $33,$0E,$50                               ; 9:AA9A  행 51: 편대 7 = 객체 A 0Ch(이빨 난 네모 얼굴) 1마리, 매개변수 50h
    .byte $37,$20,$00                               ; 9:AA9D  행 55: 편대 16 = 객체 A 1Ah(마른 인간형) 1마리, 매개변수 00h
    .byte $37,$0E,$A0                               ; 9:AAA0  행 55: 편대 7 = 객체 A 0Ch(이빨 난 네모 얼굴) 1마리, 매개변수 A0h
    .byte $3D,$0E,$40                               ; 9:AAA3  행 61: 편대 7 = 객체 A 0Ch(이빨 난 네모 얼굴) 1마리, 매개변수 40h
    .byte $45,$0E,$A0                               ; 9:AAA6  행 69: 편대 7 = 객체 A 0Ch(이빨 난 네모 얼굴) 1마리, 매개변수 A0h
    .byte $4B,$0E,$60                               ; 9:AAA9  행 75: 편대 7 = 객체 A 0Ch(이빨 난 네모 얼굴) 1마리, 매개변수 60h
    .byte $4F,$0E,$A0                               ; 9:AAAC  행 79: 편대 7 = 객체 A 0Ch(이빨 난 네모 얼굴) 1마리, 매개변수 A0h
    .byte $64,$14,$60                               ; 9:AAAF  행 100: 편대 10 = 객체 A 10h(땅속 머리) 4마리, 매개변수 60h
    .byte $8F,$0C,$80                               ; 9:AAB2  행 143: 편대 6 = 객체 A 0Ah(눈알 머리) 1마리, 매개변수 80h
    .byte $93,$0E,$B0                               ; 9:AAB5  행 147: 편대 7 = 객체 A 0Ch(이빨 난 네모 얼굴) 1마리, 매개변수 B0h
    .byte $97,$0E,$90                               ; 9:AAB8  행 151: 편대 7 = 객체 A 0Ch(이빨 난 네모 얼굴) 1마리, 매개변수 90h
    .byte $9B,$0C,$80                               ; 9:AABB  행 155: 편대 6 = 객체 A 0Ah(눈알 머리) 1마리, 매개변수 80h
    .byte $9F,$0E,$30                               ; 9:AABE  행 159: 편대 7 = 객체 A 0Ch(이빨 난 네모 얼굴) 1마리, 매개변수 30h
    .byte $A3,$0E,$60                               ; 9:AAC1  행 163: 편대 7 = 객체 A 0Ch(이빨 난 네모 얼굴) 1마리, 매개변수 60h
    .byte $A3,$0E,$90                               ; 9:AAC4  행 163: 편대 7 = 객체 A 0Ch(이빨 난 네모 얼굴) 1마리, 매개변수 90h
    .byte $A7,$0C,$80                               ; 9:AAC7  행 167: 편대 6 = 객체 A 0Ah(눈알 머리) 1마리, 매개변수 80h
    .byte $A9,$0E,$A0                               ; 9:AACA  행 169: 편대 7 = 객체 A 0Ch(이빨 난 네모 얼굴) 1마리, 매개변수 A0h
    .byte $B1,$0E,$60                               ; 9:AACD  행 177: 편대 7 = 객체 A 0Ch(이빨 난 네모 얼굴) 1마리, 매개변수 60h
    .byte $B2,$04,$80                               ; 9:AAD0  행 178: 편대 2 = 객체 A 03h(뿔 난 머리) 1마리, 매개변수 80h
    .byte $B5,$0E,$30                               ; 9:AAD3  행 181: 편대 7 = 객체 A 0Ch(이빨 난 네모 얼굴) 1마리, 매개변수 30h
    .byte $B5,$0E,$80                               ; 9:AAD6  행 181: 편대 7 = 객체 A 0Ch(이빨 난 네모 얼굴) 1마리, 매개변수 80h
    .byte $B7,$04,$30                               ; 9:AAD9  행 183: 편대 2 = 객체 A 03h(뿔 난 머리) 1마리, 매개변수 30h
    .byte $BB,$0E,$50                               ; 9:AADC  행 187: 편대 7 = 객체 A 0Ch(이빨 난 네모 얼굴) 1마리, 매개변수 50h
    .byte $BD,$04,$90                               ; 9:AADF  행 189: 편대 2 = 객체 A 03h(뿔 난 머리) 1마리, 매개변수 90h
    .byte $BF,$0E,$40                               ; 9:AAE2  행 191: 편대 7 = 객체 A 0Ch(이빨 난 네모 얼굴) 1마리, 매개변수 40h
    .byte $00,$00                                   ; 9:AAE5  끝

; ---- spawn_a_area16   원본 9:AAE7-AB18h  (원본 파일 12AE7h, 50바이트)
; 구역 16(스테이지 6, 2열)의 객체 A 편대 목록. {스크롤 행 | 종류<<9, 매개변수} 3바이트씩, 종류 0으로 끝.
d_spawn_a_area16:
    .byte $03,$0A,$71                               ; 9:AAE7  행 3: 편대 5 = 객체 A 07h(웅크린 괴물) 1마리, 매개변수 71h
    .byte $97,$14,$60                               ; 9:AAEA  행 151: 편대 10 = 객체 A 10h(땅속 머리) 4마리, 매개변수 60h
    .byte $9F,$14,$60                               ; 9:AAED  행 159: 편대 10 = 객체 A 10h(땅속 머리) 4마리, 매개변수 60h
    .byte $AB,$0A,$81                               ; 9:AAF0  행 171: 편대 5 = 객체 A 07h(웅크린 괴물) 1마리, 매개변수 81h
    .byte $AD,$0A,$A1                               ; 9:AAF3  행 173: 편대 5 = 객체 A 07h(웅크린 괴물) 1마리, 매개변수 A1h
    .byte $AF,$0A,$C1                               ; 9:AAF6  행 175: 편대 5 = 객체 A 07h(웅크린 괴물) 1마리, 매개변수 C1h
    .byte $B3,$0A,$91                               ; 9:AAF9  행 179: 편대 5 = 객체 A 07h(웅크린 괴물) 1마리, 매개변수 91h
    .byte $B3,$0A,$B1                               ; 9:AAFC  행 179: 편대 5 = 객체 A 07h(웅크린 괴물) 1마리, 매개변수 B1h
    .byte $B5,$0A,$D1                               ; 9:AAFF  행 181: 편대 5 = 객체 A 07h(웅크린 괴물) 1마리, 매개변수 D1h
    .byte $B7,$0A,$61                               ; 9:AB02  행 183: 편대 5 = 객체 A 07h(웅크린 괴물) 1마리, 매개변수 61h
    .byte $BB,$0A,$81                               ; 9:AB05  행 187: 편대 5 = 객체 A 07h(웅크린 괴물) 1마리, 매개변수 81h
    .byte $BD,$0A,$51                               ; 9:AB08  행 189: 편대 5 = 객체 A 07h(웅크린 괴물) 1마리, 매개변수 51h
    .byte $BD,$0A,$B1                               ; 9:AB0B  행 189: 편대 5 = 객체 A 07h(웅크린 괴물) 1마리, 매개변수 B1h
    .byte $BF,$0A,$41                               ; 9:AB0E  행 191: 편대 5 = 객체 A 07h(웅크린 괴물) 1마리, 매개변수 41h
    .byte $BF,$0A,$71                               ; 9:AB11  행 191: 편대 5 = 객체 A 07h(웅크린 괴물) 1마리, 매개변수 71h
    .byte $BF,$0A,$C1                               ; 9:AB14  행 191: 편대 5 = 객체 A 07h(웅크린 괴물) 1마리, 매개변수 C1h
    .byte $00,$00                                   ; 9:AB17  끝

; ---- spawn_a_area17   원본 9:AB19-AB3Bh  (원본 파일 12B19h, 35바이트)
; 구역 17(스테이지 6, 3열)의 객체 A 편대 목록. {스크롤 행 | 종류<<9, 매개변수} 3바이트씩, 종류 0으로 끝.
d_spawn_a_area17:
    .byte $1B,$18,$50                               ; 9:AB19  행 27: 편대 12 = 객체 A 15h(회색 바위) 1마리, 매개변수 50h
    .byte $24,$18,$10                               ; 9:AB1C  행 36: 편대 12 = 객체 A 15h(회색 바위) 1마리, 매개변수 10h
    .byte $24,$18,$90                               ; 9:AB1F  행 36: 편대 12 = 객체 A 15h(회색 바위) 1마리, 매개변수 90h
    .byte $7F,$02,$00                               ; 9:AB22  행 127: 편대 1 = 객체 A 02h(괴물 얼굴) 8마리, 매개변수 00h
    .byte $9B,$02,$00                               ; 9:AB25  행 155: 편대 1 = 객체 A 02h(괴물 얼굴) 8마리, 매개변수 00h
    .byte $9D,$1A,$80                               ; 9:AB28  행 157: 편대 13 = 객체 A 17h(천을 쓴 형상) 1마리, 매개변수 80h
    .byte $A3,$1A,$80                               ; 9:AB2B  행 163: 편대 13 = 객체 A 17h(천을 쓴 형상) 1마리, 매개변수 80h
    .byte $A5,$1A,$B0                               ; 9:AB2E  행 165: 편대 13 = 객체 A 17h(천을 쓴 형상) 1마리, 매개변수 B0h
    .byte $AF,$1A,$60                               ; 9:AB31  행 175: 편대 13 = 객체 A 17h(천을 쓴 형상) 1마리, 매개변수 60h
    .byte $B3,$1A,$B0                               ; 9:AB34  행 179: 편대 13 = 객체 A 17h(천을 쓴 형상) 1마리, 매개변수 B0h
    .byte $BB,$1A,$50                               ; 9:AB37  행 187: 편대 13 = 객체 A 17h(천을 쓴 형상) 1마리, 매개변수 50h
    .byte $00,$00                                   ; 9:AB3A  끝

; ---- tbl_score_by_type   원본 1:6A18-6A4Dh  (원본 파일 2A18h, 54바이트)
; 격파 점수표. 워드 27개, 색인 = 타입(00h~1Ah). enemyA_on_hit가 읽어 add_score에 넘긴다.
; 이진값이다. 가장 큰 값은 1Ah의 15, 08h와 15h는 0점이다. 타입 1Bh 이상은 표를 쓰지 않는다.
d_tbl_score_by_type:
    .word $0000                                     ; 1:6A18  타입 00h (없음)
    .word $0001                                     ; 1:6A1A  객체 A 01h(날개 달린 작은 괴물): 100점
    .word $0001                                     ; 1:6A1C  객체 A 02h(괴물 얼굴): 100점
    .word $0002                                     ; 1:6A1E  객체 A 03h(뿔 난 머리): 200점
    .word $000A                                     ; 1:6A20  객체 A 04h(붉은 뿔 악마): 1000점
    .word $0002                                     ; 1:6A22  객체 A 05h(붉은 뿔 머리): 200점
    .word $0002                                     ; 1:6A24  객체 A 06h(웃는 둥근 머리): 200점
    .word $0001                                     ; 1:6A26  객체 A 07h(웅크린 괴물): 100점
    .word $0000                                     ; 1:6A28  객체 A 08h: 0점
    .word $0001                                     ; 1:6A2A  객체 A 09h(작은 도깨비): 100점
    .word $0002                                     ; 1:6A2C  객체 A 0Ah(눈알 머리): 200점
    .word $0002                                     ; 1:6A2E  객체 A 0Bh(눈알 몸통): 200점
    .word $0001                                     ; 1:6A30  객체 A 0Ch(이빨 난 네모 얼굴): 100점
    .word $0001                                     ; 1:6A32  객체 A 0Dh(납작한 것): 100점
    .word $0001                                     ; 1:6A34  객체 A 0Eh(방울 모양 괴물): 100점
    .word $000A                                     ; 1:6A36  객체 A 0Fh(큰 도약 괴물): 1000점
    .word $0002                                     ; 1:6A38  객체 A 10h(땅속 머리): 200점
    .word $0002                                     ; 1:6A3A  객체 A 11h(미로 배회형): 200점
    .word $0001                                     ; 1:6A3C  객체 A 12h(날벌레): 100점
    .word $0001                                     ; 1:6A3E  객체 A 13h(해골): 100점
    .word $0003                                     ; 1:6A40  객체 A 14h(세 갈래 회전체): 300점
    .word $0000                                     ; 1:6A42  객체 A 15h(회색 바위): 0점
    .word $0002                                     ; 1:6A44  객체 A 16h: 200점
    .word $0002                                     ; 1:6A46  객체 A 17h(천을 쓴 형상): 200점
    .word $0005                                     ; 1:6A48  객체 A 18h(붉은 병사): 500점
    .word $000A                                     ; 1:6A4A  객체 A 19h(해골 병사): 1000점
    .word $000F                                     ; 1:6A4C  객체 A 1Ah(마른 인간형): 1500점

; ---- tbl_colors_blink   원본 1:6AB5-6AC0h  (원본 파일 2AB5h, 12바이트)
; 숨길 때 쓰는 색 목록. 0이 12개로 스프라이트 최대 수(12장)와 같다. obj_update_colors가 읽는다.
d_tbl_colors_blink:
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 1:6AB5

; ---- tbl_sprite_shape_1   원본 2:9409-94BEh  (원본 파일 5409h, 182바이트)
; 객체 A와 적 탄의 모양 데이터 포인터 표. 91항목이고 색인은 모양 번호 1~91이다.
; 읽는 코드는 9407h + 2*모양 번호로 계산한다. 9407h는 앞 명령의 피연산자 자리이며 모양 0은 쓰지 않는다.
; 읽는 루틴: sprite_shape_apply(뱅크 1 6B34h). 객체 +10h가 모양 번호이고 bit7은 '적용 끝' 표시이다.
d_tbl_sprite_shape_1:
    .word d_shape_94C3                              ; 2:9409  [1]
    .word d_shape_94C6                              ; 2:940B  [2]
    .word d_shape_94C9                              ; 2:940D  [3]
    .word d_shape_94CC                              ; 2:940F  [4]
    .word d_shape_94C3                              ; 2:9411  [5]
    .word d_shape_94C3                              ; 2:9413  [6]
    .word d_shape_94C6                              ; 2:9415  [7]
    .word d_shape_94CF                              ; 2:9417  [8]
    .word d_shape_94D4                              ; 2:9419  [9]
    .word d_shape_94C3                              ; 2:941B  [10]
    .word d_shape_94C3                              ; 2:941D  [11]
    .word d_shape_94C3                              ; 2:941F  [12]
    .word d_shape_94C6                              ; 2:9421  [13]
    .word d_shape_94C3                              ; 2:9423  [14]
    .word d_shape_94C6                              ; 2:9425  [15]
    .word d_shape_94CF                              ; 2:9427  [16]
    .word d_shape_94D4                              ; 2:9429  [17]
    .word d_shape_94C3                              ; 2:942B  [18]
    .word d_shape_94C6                              ; 2:942D  [19]
    .word d_shape_94C3                              ; 2:942F  [20]
    .word d_shape_94C6                              ; 2:9431  [21]
    .word d_shape_94C3                              ; 2:9433  [22]
    .word d_shape_94C3                              ; 2:9435  [23]
    .word d_shape_94C6                              ; 2:9437  [24]
    .word d_shape_94C9                              ; 2:9439  [25]
    .word d_shape_94C3                              ; 2:943B  [26]
    .word d_shape_94C6                              ; 2:943D  [27]
    .word d_shape_94CF                              ; 2:943F  [28]
    .word d_shape_94D4                              ; 2:9441  [29]
    .word d_shape_94C3                              ; 2:9443  [30]
    .word d_shape_94C6                              ; 2:9445  [31]
    .word d_shape_94C9                              ; 2:9447  [32]
    .word d_shape_94CC                              ; 2:9449  [33]
    .word d_shape_94C3                              ; 2:944B  [34]
    .word d_shape_94C6                              ; 2:944D  [35]
    .word d_shape_94C3                              ; 2:944F  [36]
    .word d_shape_94C6                              ; 2:9451  [37]
    .word d_shape_94C3                              ; 2:9453  [38]
    .word d_shape_94C6                              ; 2:9455  [39]
    .word d_shape_94C3                              ; 2:9457  [40]
    .word d_shape_94C6                              ; 2:9459  [41]
    .word d_shape_94C3                              ; 2:945B  [42]
    .word d_shape_94C6                              ; 2:945D  [43]
    .word d_shape_94C3                              ; 2:945F  [44]
    .word d_shape_94C6                              ; 2:9461  [45]
    .word d_shape_94D9                              ; 2:9463  [46]
    .word d_shape_94E2                              ; 2:9465  [47]
    .word d_shape_94EB                              ; 2:9467  [48]
    .word d_shape_9517                              ; 2:9469  [49]
    .word d_shape_9533                              ; 2:946B  [50]
    .word d_shape_94D9                              ; 2:946D  [51]
    .word d_shape_94E2                              ; 2:946F  [52]
    .word d_shape_94EB                              ; 2:9471  [53]
    .word d_shape_94F4                              ; 2:9473  [54]
    .word d_shape_954F                              ; 2:9475  [55]
    .word d_shape_94FD                              ; 2:9477  [56]
    .word d_shape_950A                              ; 2:9479  [57]
    .word d_shape_94FD                              ; 2:947B  [58]
    .word d_shape_950A                              ; 2:947D  [59]
    .word d_shape_954F                              ; 2:947F  [60]
    .word d_shape_9553                              ; 2:9481  [61]
    .word d_shape_94CF                              ; 2:9483  [62]
    .word d_shape_94C3                              ; 2:9485  [63]
    .word d_shape_94C3                              ; 2:9487  [64]
    .word d_shape_94C3                              ; 2:9489  [65]
    .word d_shape_94C3                              ; 2:948B  [66]
    .word d_shape_94BF                              ; 2:948D  [67]
    .word d_shape_94C1                              ; 2:948F  [68]
    .word d_shape_94BF                              ; 2:9491  [69]
    .word d_shape_94C1                              ; 2:9493  [70]
    .word d_shape_9555                              ; 2:9495  [71]
    .word d_shape_9558                              ; 2:9497  [72]
    .word d_shape_955B                              ; 2:9499  [73]
    .word d_shape_955E                              ; 2:949B  [74]
    .word d_shape_94C3                              ; 2:949D  [75]
    .word d_shape_94C6                              ; 2:949F  [76]
    .word d_shape_94BF                              ; 2:94A1  [77]
    .word d_shape_94C1                              ; 2:94A3  [78]
    .word d_shape_9561                              ; 2:94A5  [79]
    .word d_shape_9564                              ; 2:94A7  [80]
    .word d_shape_9567                              ; 2:94A9  [81]
    .word d_shape_9569                              ; 2:94AB  [82]
    .word d_shape_956E                              ; 2:94AD  [83]
    .word d_shape_9575                              ; 2:94AF  [84]
    .word d_shape_94C3                              ; 2:94B1  [85]
    .word d_shape_94CF                              ; 2:94B3  [86]
    .word d_shape_94D4                              ; 2:94B5  [87]
    .word d_shape_94CF                              ; 2:94B7  [88]
    .word d_shape_94D4                              ; 2:94B9  [89]
    .word d_shape_94CF                              ; 2:94BB  [90]
    .word d_shape_94D4                              ; 2:94BD  [91]

; ---- shape_94BF   원본 2:94BF-9576h  (원본 파일 54BFh, 184바이트)
; 모양 데이터. 첫 바이트가 형식이고 뒤에 스프라이트마다의 내용이 온다. 읽는 루틴: sprite_shape_apply.
; 형식 80h = 16x32, 81h = 16x16, 82h = 32x32, 83h = 32x48: 미리 정한 배치를 쓰고 패턴 번호만 한 바이트씩 둔다.
; 그 밖의 값(여기서는 84h): 스프라이트마다 {dy, dx, 패턴} 3바이트를 둔다.
; 스프라이트 수는 객체 쪽(+20h)에서 온다. 자료에 길이가 없어 이웃 모양과 겹쳐 읽힐 수 있다.
d_shape_94BF:
    .byte $81,$00                                   ; 2:94BF

; d_shape_94C1 = 원본 2:94C1
d_shape_94C1:
    .byte $81,$04                                   ; 2:94C1

; d_shape_94C3 = 원본 2:94C3
d_shape_94C3:
    .byte $81,$00,$04                               ; 2:94C3

; d_shape_94C6 = 원본 2:94C6
d_shape_94C6:
    .byte $81,$08,$0C                               ; 2:94C6

; d_shape_94C9 = 원본 2:94C9
d_shape_94C9:
    .byte $81,$10,$14                               ; 2:94C9

; d_shape_94CC = 원본 2:94CC
d_shape_94CC:
    .byte $81,$18,$1C                               ; 2:94CC

; d_shape_94CF = 원본 2:94CF
d_shape_94CF:
    .byte $80,$00,$04,$08,$0C                       ; 2:94CF

; d_shape_94D4 = 원본 2:94D4
d_shape_94D4:
    .byte $80,$10,$14,$18,$1C                       ; 2:94D4

; d_shape_94D9 = 원본 2:94D9
d_shape_94D9:
    .byte $82,$00,$04,$08,$0C,$10,$14,$18,$1C       ; 2:94D9

; d_shape_94E2 = 원본 2:94E2
d_shape_94E2:
    .byte $82,$20,$24,$28,$2C,$30,$34,$38,$3C       ; 2:94E2

; d_shape_94EB = 원본 2:94EB
d_shape_94EB:
    .byte $82,$40,$44,$48,$4C,$50,$54,$58,$5C       ; 2:94EB

; d_shape_94F4 = 원본 2:94F4
d_shape_94F4:
    .byte $82,$60,$64,$68,$6C,$70,$74,$78,$7C       ; 2:94F4

; d_shape_94FD = 원본 2:94FD
d_shape_94FD:
    .byte $83,$00,$04,$08,$0C,$10,$14,$18,$1C       ; 2:94FD
    .byte $20,$24,$28,$2C                           ; 2:9506

; d_shape_950A = 원본 2:950A
d_shape_950A:
    .byte $83,$30,$34,$38,$3C,$40,$44,$48,$4C       ; 2:950A
    .byte $50,$54,$58,$5C                           ; 2:9513

; d_shape_9517 = 원본 2:9517
d_shape_9517:
    .byte $84,$E1,$F0,$00,$E1,$F0,$04,$F1,$F0       ; 2:9517
    .byte $08,$F1,$F0,$0C,$E1,$00,$10,$E1,$00       ; 2:9520
    .byte $14,$F1,$00,$18,$F1,$00,$1C,$00,$F8       ; 2:9529
    .byte $40                                       ; 2:9532

; d_shape_9533 = 원본 2:9533
d_shape_9533:
    .byte $84,$E1,$F0,$20,$E1,$F0,$24,$F1,$F0       ; 2:9533
    .byte $28,$F1,$F0,$2C,$E1,$00,$30,$E1,$00       ; 2:953C
    .byte $34,$F1,$00,$38,$F1,$00,$3C,$00,$F8       ; 2:9545
    .byte $40                                       ; 2:954E

; d_shape_954F = 원본 2:954F
d_shape_954F:
    .byte $84,$F8,$F8,$48                           ; 2:954F

; d_shape_9553 = 원본 2:9553
d_shape_9553:
    .byte $81,$FC                                   ; 2:9553

; d_shape_9555 = 원본 2:9555
d_shape_9555:
    .byte $81,$28,$2C                               ; 2:9555

; d_shape_9558 = 원본 2:9558
d_shape_9558:
    .byte $81,$30,$34                               ; 2:9558

; d_shape_955B = 원본 2:955B
d_shape_955B:
    .byte $81,$38,$3C                               ; 2:955B

; d_shape_955E = 원본 2:955E
d_shape_955E:
    .byte $81,$40,$44                               ; 2:955E

; d_shape_9561 = 원본 2:9561
d_shape_9561:
    .byte $81,$18,$1C                               ; 2:9561

; d_shape_9564 = 원본 2:9564
d_shape_9564:
    .byte $81,$20,$24                               ; 2:9564

; d_shape_9567 = 원본 2:9567
d_shape_9567:
    .byte $81,$4C                                   ; 2:9567

; d_shape_9569 = 원본 2:9569
d_shape_9569:
    .byte $80,$00,$04,$08,$0C                       ; 2:9569

; d_shape_956E = 원본 2:956E
d_shape_956E:
    .byte $84,$F1,$F8,$10,$E0,$B8,$10               ; 2:956E

; d_shape_9575 = 원본 2:9575
d_shape_9575:
    .byte $81,$14                                   ; 2:9575

; ---- spr_preset_80_16x32   원본 1:6B9D-6BD0h  (원본 파일 2B9Dh, 52바이트)
; 정해진 배치 네 가지의 {dy, dx} 표. sprite_shape_apply가 형식 80h~83h에서 읽는다.
; 16x16 스프라이트를 같은 자리에 두 장씩 겹쳐 색을 늘리므로 같은 쌍이 두 번씩 나온다.
; 80h: 4장(16x32), 81h: 2장(16x16), 82h: 8장(32x32), 83h: 12장(32x48). 기준점은 아래쪽 가운데이다.
d_spr_preset_80_16x32:
    .byte $E1,$F8,$E1,$F8,$F1,$F8,$F1,$F8           ; 1:6B9D

; d_spr_preset_81_16x16 = 원본 1:6BA5
d_spr_preset_81_16x16:
    .byte $F1,$F8,$F1,$F8                           ; 1:6BA5

; d_spr_preset_82_32x32 = 원본 1:6BA9
d_spr_preset_82_32x32:
    .byte $E1,$F0,$E1,$F0,$F1,$F0,$F1,$F0           ; 1:6BA9
    .byte $E1,$00,$E1,$00,$F1,$00,$F1,$00           ; 1:6BB1

; d_spr_preset_83_32x48 = 원본 1:6BB9
d_spr_preset_83_32x48:
    .byte $D1,$F0,$D1,$F0,$E1,$F0,$E1,$F0           ; 1:6BB9
    .byte $F1,$F0,$F1,$F0,$D1,$00,$D1,$00           ; 1:6BC1
    .byte $E1,$00,$E1,$00,$F1,$00,$F1,$00           ; 1:6BC9

; ---- tbl_rank_by_weapon   원본 1:7060-7067h  (원본 파일 3060h, 8바이트)
; 무기 번호별 랭크 가산값 8개. rank_update가 g_weapon(0~6)으로 읽는다. 마지막 항목은 무기 번호 범위 밖이다.
d_tbl_rank_by_weapon:
    .byte $00,$02,$03,$03,$04,$04,$04,$04           ; 1:7060

; ---- autospawn_rec_01   원본 1:72BD-72EAh  (원본 파일 32BDh, 46바이트)
; 자동 출현 기록 6개와 X 순환표. autospawn_tick_alloc_slot이 7바이트를 편대 슬롯(D500h)에 복사한다.
; 필드: 마릿수, 첫 타이머, 다음 마리까지의 간격, 객체 A 타입, Y, X, 인자(객체의 +15h).
; X와 인자가 0인 항목은 복사한 뒤 코드가 채우거나 객체의 초기화가 정한다. Y = DBh는 화면 아래쪽이다.
d_autospawn_rec_01:
    .byte $04,$01,$0A,$01,$00,$00,$00               ; 1:72BD  타입 01h: 4마리, 10틱 간격, Y = 0

; d_autospawn_rec_09 = 원본 1:72C4
d_autospawn_rec_09:
    .byte $04,$01,$08,$09,$00,$00,$00               ; 1:72C4  타입 09h: 4마리, 8틱 간격, Y = 0

; d_autospawn_rec_0E = 원본 1:72CB
d_autospawn_rec_0E:
    .byte $04,$01,$06,$0E,$DB,$00,$00               ; 1:72CB  타입 0Eh: 4마리, 6틱 간격, Y = DBh

; d_autospawn_rec_12 = 원본 1:72D2
d_autospawn_rec_12:
    .byte $05,$01,$04,$12,$00,$00,$00               ; 1:72D2  타입 12h: 5마리, 4틱 간격, Y = 0

; d_autospawn_rec_13 = 원본 1:72D9
d_autospawn_rec_13:
    .byte $05,$01,$04,$13,$00,$00,$00               ; 1:72D9  타입 13h: 5마리, 4틱 간격, Y = 0

; d_autospawn_rec_14 = 원본 1:72E0
d_autospawn_rec_14:
    .byte $04,$15,$04,$14,$DB,$00,$00               ; 1:72E0  타입 14h: 21틱 뒤부터 4마리, 4틱 간격, Y = DBh

; d_tbl_autospawn_x = 원본 1:72E7
d_tbl_autospawn_x:
    .byte $30,$D0,$50,$B0                           ; 1:72E7  출현 X 네 가지 (색인 0~3)

; ---- tbl_atan   원본 1:7A0F-7A8Eh  (원본 파일 3A0Fh, 128바이트)
; 각도 표와 사인 표.
; tbl_atan: 8×8. 색인 = (|dy|/32) × 8 + (|dx|/32), 값 = 1사분면 각도(0 수평 ~ 40h 수직, 20h = 45도).
;   calc_aim_angle_to_point가 읽는다.
; tbl_sine(7A4Fh): 4분의 1 바퀴를 64단계로 나눈 사인값(00h~FFh).
;   aim_velocity_from_angle과 뱅크 3 sine_quarter_lookup(A432h)이 읽는다.
d_tbl_atan:
    .byte $20,$08,$04,$03,$02,$02,$01,$01           ; 1:7A0F  |dy| 0~31, 왼쪽부터 |dx| 0~31, 32~63, ...
    .byte $38,$20,$15,$0F,$0C,$09,$08,$07           ; 1:7A17  |dy| 32~63
    .byte $3B,$2B,$20,$19,$14,$10,$0E,$0C           ; 1:7A1F  |dy| 64~95
    .byte $3D,$31,$27,$20,$1A,$16,$13,$11           ; 1:7A27  |dy| 96~127
    .byte $3D,$34,$2C,$25,$20,$1C,$18,$15           ; 1:7A2F  |dy| 128~159
    .byte $3E,$36,$2F,$29,$24,$20,$1C,$19           ; 1:7A37  |dy| 160~191
    .byte $3E,$38,$32,$2C,$28,$23,$20,$1D           ; 1:7A3F  |dy| 192~223
    .byte $3E,$39,$34,$2F,$2A,$26,$23,$20           ; 1:7A47  |dy| 224~255

; d_tbl_sine = 원본 1:7A4F
d_tbl_sine:
    .byte $00,$06,$0C,$12,$19,$1F,$26,$2C           ; 1:7A4F
    .byte $32,$38,$3E,$44,$4A,$50,$56,$5C           ; 1:7A57
    .byte $62,$68,$6D,$73,$79,$7E,$84,$89           ; 1:7A5F
    .byte $8E,$93,$99,$9E,$A2,$A7,$AC,$B1           ; 1:7A67
    .byte $B5,$B9,$BE,$C2,$C6,$CA,$CE,$D1           ; 1:7A6F
    .byte $D5,$D8,$DC,$DF,$E2,$E5,$E7,$EA           ; 1:7A77
    .byte $ED,$EF,$F1,$F3,$F5,$F7,$F8,$FA           ; 1:7A7F
    .byte $FB,$FC,$FD,$FE,$FE,$FF,$FF,$FF           ; 1:7A87

; ---- tbl_item_icon   원본 1:7B97-7BB0h  (원본 파일 3B97h, 26바이트)
; 아이템 번호 10h~29h의 한자 그림 번호 26개. 색인 = 번호 - 10h. 위 7B8Eh가 읽는다.
; 바탕은 나무판(영목) 또는 흰 구슬(こころのたま, 마음의 구슬)이다.
;   10h~15h 斬凶邪狂武怒: 보스 구역 입구            16h~1Bh 刃亡如月行死: 객체 B 종류 2의 문
;   1Ch~21h 天空水明充鬼: 보스가 주는 영목            24h~28h 天空水明充: 마음의 구슬(怒鬼와 싸우려면 모두 필요)
; 22h, 23h, 29h의 값은 0이다.
d_tbl_item_icon:
    .byte $08,$09,$0A,$0B,$0C,$0D,$10,$11,$12,$13,$14,$15,$16,$17,$18,$19 ; 1:7B97  번호 10h~1Fh
    .byte $1A,$1B,$00,$00,$16,$17,$18,$19,$1A,$00   ; 1:7BA7  번호 20h~29h

; ---- tbl_weapon_damage_flag   원본 1:7D6E-7D74h  (원본 파일 3D6Eh, 7바이트)
; 무기 번호(g_weapon 0~6)별 피해 플래그. probe_vs_box가 C'에 합친다.
; 01h = 피해 1, 02h = 피해 2, 08h = 피해 3(객체 A의 obj_apply_damage 기준). 04h는 플레이어 접촉에 쓴다.
d_tbl_weapon_damage_flag:
    .byte $01,$02,$02,$02,$02,$08,$02               ; 1:7D6E  무기 0은 1, 무기 5(六)는 3, 나머지는 2의 피해

; ---- tbl_item_limit   원본 1:7F79-7FA0h  (원본 파일 3F79h, 40바이트)
; 아이템 번호별 보유 한도 40바이트. 색인 = 번호(0번은 안 씀). item_check_limit이 읽는다.
; 01h 신발 3, 02h 붉은 잎 FFh, 03h 항아리 FFh, 04h 사격 단계 3, 05h 호리병 FFh, 06h 큰 깃털 C8h, 07h 미사용 3,
; 08h 깃털 C8h, 09h 장비 유지 5, 0Ah 지역 지도 6, 0Bh 스테이지 지도 6, 0Ch 미사용 1, 0Dh 모래시계 FFh, 0Eh 나침반 1.
; 0Fh~27h(영목, 마음의 구슬)는 모두 1이다.
; 표는 번호 27h에서 끝난다. 28h(마음의 구슬 充)는 표 밖, 곧 바로 뒤 item_fx_04_shot_power의 첫 바이트 CDh를
; 한도로 읽는다. 숨은 아이템은 보유 수가 0일 때만 나오므로 드러나는 차이는 없는 것으로 보인다(추정).
; 실제로 쓰이는 것이 확인된 가장 큰 번호는 28h다.
d_tbl_item_limit:
    .byte $01,$03,$FF,$FF,$03,$FF,$C8,$03,$C8,$05,$06,$06,$01,$FF,$01,$01 ; 1:7F79  번호 00h~0Fh
    .byte $01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01 ; 1:7F89  번호 10h~1Fh
    .byte $01,$01,$01,$01,$01,$01,$01,$01           ; 1:7F99  번호 20h~27h
    .byte $CD   ; 원본이 표 밖에서 읽는 코드 바이트

; ---- tbl_joy_to_dir   원본 2:8AEE-8AFDh  (원본 파일 4AEEh, 16바이트)
; 입력 비트(bit0 상, 1 하, 2 좌, 3 우)를 방향 번호로 바꾸는 16바이트 표.
; 방향: 0 정지, 1 오른쪽, 2 오른쪽 위, 3 위, 4 왼쪽 위, 5 왼쪽, 6 왼쪽 아래, 7 아래, 8 오른쪽 아래.
; 상하나 좌우를 함께 누르면 그 축은 상쇄된다. player_read_direction이 g_input_held & 0Fh로 읽는다.
d_tbl_joy_to_dir:
    .byte $00,$03,$07,$00,$05,$04,$06,$05,$01,$02,$08,$01,$00,$03,$07,$00 ; 2:8AEE  색인 = 입력 하위 4비트

; ---- tbl_weapon_sound   원본 2:8FD6-8FDCh  (원본 파일 4FD6h, 7바이트)
; 무기 번호(0~6)별 발사음 번호. weapon_fire_input이 읽는다.
d_tbl_weapon_sound:
    .byte $05,$06,$06,$07,$08,$09,$0A               ; 2:8FD6  무기 1과 2는 같은 소리

; ---- tbl_weapon_ptr   원본 2:906B-9078h  (원본 파일 506Bh, 14바이트)
; 무기 번호(0~6)별 기록 포인터. weapon_get_record가 읽는다.
; 무기: 0 기본, 1 炎, 2 双, 3 散, 4 円, 5 六, 6 広.
d_tbl_weapon_ptr:
    .word d_weapon_rec_0                            ; 2:906B  0 기본
    .word d_weapon_rec_1                            ; 2:906D  1 炎
    .word d_weapon_rec_2                            ; 2:906F  2 双
    .word d_weapon_rec_3                            ; 2:9071  3 散
    .word d_weapon_rec_4                            ; 2:9073  4 円
    .word d_weapon_rec_5                            ; 2:9075  5 六
    .word d_weapon_rec_6                            ; 2:9077  6 広

; ---- weapon_rec_0   원본 2:9079-907Ah  (원본 파일 5079h, 2바이트)
; 무기 0(기본)의 기록. 기록의 형식은 {탄 수 = 차지하는 칸 수, 탄 틀 번호(1부터)...}이다.
d_weapon_rec_0:
    .byte $01,$01                                   ; 2:9079  1발: 틀 1

; ---- weapon_rec_1   원본 2:907B-907Ch  (원본 파일 507Bh, 2바이트)
; 무기 1(炎)의 기록 {탄 수, 틀 번호}.
d_weapon_rec_1:
    .byte $01,$02                                   ; 2:907B  1발: 틀 2

; ---- weapon_rec_2   원본 2:907D-907Fh  (원본 파일 507Dh, 3바이트)
; 무기 2(双)의 기록 {탄 수, 틀 번호...}.
d_weapon_rec_2:
    .byte $02,$03,$04                               ; 2:907D  2발: 좌우로 나란한 틀 3, 4

; ---- weapon_rec_4   원본 2:9080-9082h  (원본 파일 5080h, 3바이트)
; 무기 4(円)의 기록 {탄 수, 틀 번호...}. 데이터에서는 무기 3보다 앞에 있다.
d_weapon_rec_4:
    .byte $02,$02,$05                               ; 2:9080  2발: 직진 틀 2 + 주위를 도는 틀 5

; ---- weapon_rec_3   원본 2:9083-9086h  (원본 파일 5083h, 4바이트)
; 무기 3(散)의 기록 {탄 수, 틀 번호...}.
d_weapon_rec_3:
    .byte $03,$02,$06,$07                           ; 2:9083  3발: 가운데 2, 왼쪽 6, 오른쪽 7

; ---- weapon_rec_5   원본 2:9087-908Dh  (원본 파일 5087h, 7바이트)
; 무기 5(六)의 기록 {탄 수, 틀 번호...}. 칸 6개를 모두 쓰므로 앞 탄이 다 사라져야 쏠 수 있다.
d_weapon_rec_5:
    .byte $06,$09,$0A,$0B,$0C,$0D,$0E               ; 2:9087  6방향: 틀 9~14

; ---- weapon_rec_6   원본 2:908E-908Fh  (원본 파일 508Eh, 2바이트)
; 무기 6(広)의 기록 {탄 수, 틀 번호}.
d_weapon_rec_6:
    .byte $01,$0F                                   ; 2:908E  1발: 틀 15. 속도는 첫 틱에 정한다

; ---- tbl_bullet_tmpl_ptr   원본 2:9090-90ADh  (원본 파일 5090h, 30바이트)
; 탄 틀 포인터 15개. weapon_spawn_bullets가 (틀 번호 - 1)로 읽는다.
; 틀 8을 쓰는 무기 기록은 없다.
d_tbl_bullet_tmpl_ptr:
    .word d_bullet_templates                        ; 2:9090  [1]
    .word d_bullet_tmpl_02                          ; 2:9092  [2]
    .word d_bullet_tmpl_03                          ; 2:9094  [3]
    .word d_bullet_tmpl_04                          ; 2:9096  [4]
    .word d_bullet_tmpl_05                          ; 2:9098  [5]
    .word d_bullet_tmpl_06                          ; 2:909A  [6]
    .word d_bullet_tmpl_07                          ; 2:909C  [7]
    .word d_bullet_tmpl_08                          ; 2:909E  [8]
    .word d_bullet_tmpl_09                          ; 2:90A0  [9]
    .word d_bullet_tmpl_0A                          ; 2:90A2  [10]
    .word d_bullet_tmpl_0B                          ; 2:90A4  [11]
    .word d_bullet_tmpl_0C                          ; 2:90A6  [12]
    .word d_bullet_tmpl_0D                          ; 2:90A8  [13]
    .word d_bullet_tmpl_0E                          ; 2:90AA  [14]
    .word d_bullet_tmpl_0F                          ; 2:90AC  [15]

; ---- bullet_templates   원본 2:90AE-9161h  (원본 파일 50AEh, 180바이트)
; 탄 틀 15개. 하나가 12바이트: {타입, +1 카운터, 상대 y, 상대 x, vy(워드), vx(워드), 관통 횟수,
; 패턴, 홀수 틱 색, 짝수 틱 색}. 타입은 틀 번호와 같고 이동 방식을 정한다. 속도는 8.8이다.
; player_shot_init_from_template는 13번째 바이트도 색으로 읽는다. 다음 틀의 첫 바이트이고,
; 마지막 틀에서는 9162h의 명령 바이트이다. 그 색은 곧 덮어써진다.
d_bullet_templates:
    .byte $01,$00,$FB,$00,$00,$F9,$00,$00,$00,$14,$0C,$0A ; 2:90AE  기본탄: 위로 7, 관통 0

; d_bullet_tmpl_02 = 원본 2:90BA
d_bullet_tmpl_02:
    .byte $02,$00,$FB,$00,$00,$F9,$00,$00,$02,$14,$0A,$0A ; 2:90BA  위로 7, 관통 2 (무기 1, 3, 4)

; d_bullet_tmpl_03 = 원본 2:90C6
d_bullet_tmpl_03:
    .byte $03,$00,$FB,$F8,$00,$FB,$00,$00,$02,$14,$0A,$0A ; 2:90C6  왼쪽 8픽셀에서 위로 5 (무기 2)

; d_bullet_tmpl_04 = 원본 2:90D2
d_bullet_tmpl_04:
    .byte $04,$00,$FB,$08,$00,$FB,$00,$00,$02,$14,$0A,$0A ; 2:90D2  오른쪽 8픽셀에서 위로 5 (무기 2)

; d_bullet_tmpl_05 = 원본 2:90DE
d_bullet_tmpl_05:
    .byte $05,$00,$F8,$F8,$00,$00,$00,$00,$02,$14,$0A,$0A ; 2:90DE  플레이어 주위를 도는 탄 (무기 4)

; d_bullet_tmpl_06 = 원본 2:90EA
d_bullet_tmpl_06:
    .byte $06,$00,$FB,$F8,$00,$F9,$00,$FA,$02,$14,$0A,$0A ; 2:90EA  왼쪽 위: vy -7, vx -6 (무기 3)

; d_bullet_tmpl_07 = 원본 2:90F6
d_bullet_tmpl_07:
    .byte $07,$00,$FB,$F8,$00,$F9,$00,$06,$02,$14,$0A,$0A ; 2:90F6  오른쪽 위: vy -7, vx +6 (무기 3)

; d_bullet_tmpl_08 = 원본 2:9102
d_bullet_tmpl_08:
    .byte $08,$00,$FB,$00,$00,$F9,$00,$00,$02,$14,$0A,$0A ; 2:9102  위로 7. 쓰는 무기 기록이 없음

; d_bullet_tmpl_09 = 원본 2:910E
d_bullet_tmpl_09:
    .byte $09,$00,$FB,$00,$00,$F5,$00,$00,$02,$14,$0A,$0A ; 2:910E

; d_bullet_tmpl_0A = 원본 2:911A
d_bullet_tmpl_0A:
    .byte $0A,$00,$FB,$00,$00,$F8,$00,$F8,$02,$14,$0A,$0A ; 2:911A

; d_bullet_tmpl_0B = 원본 2:9126
d_bullet_tmpl_0B:
    .byte $0B,$00,$FB,$00,$00,$08,$00,$F7,$02,$14,$0A,$0A ; 2:9126

; d_bullet_tmpl_0C = 원본 2:9132
d_bullet_tmpl_0C:
    .byte $0C,$00,$FB,$00,$00,$0B,$00,$00,$02,$14,$0A,$0A ; 2:9132

; d_bullet_tmpl_0D = 원본 2:913E
d_bullet_tmpl_0D:
    .byte $0D,$00,$FB,$00,$00,$08,$00,$09,$02,$14,$0A,$0A ; 2:913E

; d_bullet_tmpl_0E = 원본 2:914A
d_bullet_tmpl_0E:
    .byte $0E,$00,$FB,$00,$00,$F8,$00,$08,$02,$14,$0A,$0A ; 2:914A

; d_bullet_tmpl_0F = 원본 2:9156
d_bullet_tmpl_0F:
    .byte $0F,$00,$FB,$00,$00,$00,$00,$00,$02,$14,$0A,$0A ; 2:9156

; ---- formation01_template   원본 2:9AE8-9AECh  (원본 파일 5AE8h, 5바이트)
; 편대 종류 1의 슬롯 템플릿 {남은 수, 타이머, 간격, 타입, Y, X}. copy6_to_ix는 6바이트를 복사한다.
; 여섯째 바이트(X)는 다음 표의 첫 바이트를 함께 쓴다. 좌표는 곧 덮어쓰므로 값은 상관없다.
d_formation01_template:
    .byte $01,$01,$80,$02,$00                       ; 2:9AE8  1마리, 1틱 뒤, 간격 80h, 타입 02h, Y 0

; ---- tbl_formation01_x   원본 2:9AED-9AF5h  (원본 파일 5AEDh, 9바이트)
; 편대 종류 1의 위치 표. 상위 니블 = X/16, 하위 니블 = Y/16. 색인 1~8을 쓰고 0번은 앞 템플릿의 X를 겸한다.
d_tbl_formation01_x:
    .byte $00,$82,$E6,$8D,$26,$E2,$ED,$2D,$22       ; 2:9AED  차례로 (X,Y)/16 = 8,2  E,6  8,D  2,6  E,2  E,D  2,D  2,2

; ---- spawn_m_area00   원본 9:ACDC-ACE1h  (원본 파일 12CDCh, 6바이트)
; 구역 0(스테이지 1, 1열)의 자동 출현 마스크. 스크롤 32행 구간마다 1바이트, 비트의 뜻은 tbl_autospawn_mask 참고.
d_spawn_m_area00:
    .byte $00,$08,$00,$00,$00,$00                   ; 9:ACDC  행 32개 구간별: - | 12 | - | - | - | -

; ---- spawn_m_area01   원본 9:ACE2-ACE7h  (원본 파일 12CE2h, 6바이트)
; 구역 1(스테이지 1, 2열)의 자동 출현 마스크. 스크롤 32행 구간마다 1바이트, 비트의 뜻은 tbl_autospawn_mask 참고.
d_spawn_m_area01:
    .byte $00,$08,$00,$00,$00,$08                   ; 9:ACE2  행 32개 구간별: - | 12 | - | - | - | 12

; ---- spawn_m_area02   원본 9:ACE8-ACEDh  (원본 파일 12CE8h, 6바이트)
; 구역 2(스테이지 1, 3열)의 자동 출현 마스크. 스크롤 32행 구간마다 1바이트, 비트의 뜻은 tbl_autospawn_mask 참고.
d_spawn_m_area02:
    .byte $00,$08,$08,$01,$00,$00                   ; 9:ACE8  행 32개 구간별: - | 12 | 12 | 01 | - | -

; ---- spawn_m_area03   원본 9:ACEE-ACF3h  (원본 파일 12CEEh, 6바이트)
; 구역 3(스테이지 2, 1열)의 자동 출현 마스크. 스크롤 32행 구간마다 1바이트, 비트의 뜻은 tbl_autospawn_mask 참고.
d_spawn_m_area03:
    .byte $00,$10,$00,$00,$10,$00                   ; 9:ACEE  행 32개 구간별: - | 13 | - | - | 13 | -

; ---- spawn_m_area04   원본 9:ACF4-ACF9h  (원본 파일 12CF4h, 6바이트)
; 구역 4(스테이지 2, 2열)의 자동 출현 마스크. 스크롤 32행 구간마다 1바이트, 비트의 뜻은 tbl_autospawn_mask 참고.
d_spawn_m_area04:
    .byte $00,$04,$00,$04,$00,$04                   ; 9:ACF4  행 32개 구간별: - | 0E | - | 0E | - | 0E

; ---- spawn_m_area05   원본 9:ACFA-ACFFh  (원본 파일 12CFAh, 6바이트)
; 구역 5(스테이지 2, 3열)의 자동 출현 마스크. 스크롤 32행 구간마다 1바이트, 비트의 뜻은 tbl_autospawn_mask 참고.
d_spawn_m_area05:
    .byte $00,$00,$00,$00,$00,$00                   ; 9:ACFA  행 32개 구간별: - | - | - | - | - | -

; ---- spawn_m_area06   원본 9:AD00-AD05h  (원본 파일 12D00h, 6바이트)
; 구역 6(스테이지 3, 1열)의 자동 출현 마스크. 스크롤 32행 구간마다 1바이트, 비트의 뜻은 tbl_autospawn_mask 참고.
d_spawn_m_area06:
    .byte $00,$00,$00,$00,$00,$00                   ; 9:AD00  행 32개 구간별: - | - | - | - | - | -

; ---- spawn_m_area07   원본 9:AD06-AD0Bh  (원본 파일 12D06h, 6바이트)
; 구역 7(스테이지 3, 2열)의 자동 출현 마스크. 스크롤 32행 구간마다 1바이트, 비트의 뜻은 tbl_autospawn_mask 참고.
d_spawn_m_area07:
    .byte $00,$00,$00,$00,$00,$08                   ; 9:AD06  행 32개 구간별: - | - | - | - | - | 12

; ---- spawn_m_area08   원본 9:AD0C-AD11h  (원본 파일 12D0Ch, 6바이트)
; 구역 8(스테이지 3, 3열)의 자동 출현 마스크. 스크롤 32행 구간마다 1바이트, 비트의 뜻은 tbl_autospawn_mask 참고.
d_spawn_m_area08:
    .byte $00,$08,$00,$08,$00,$08                   ; 9:AD0C  행 32개 구간별: - | 12 | - | 12 | - | 12

; ---- spawn_m_area09   원본 9:AD12-AD17h  (원본 파일 12D12h, 6바이트)
; 구역 9(스테이지 4, 1열)의 자동 출현 마스크. 스크롤 32행 구간마다 1바이트, 비트의 뜻은 tbl_autospawn_mask 참고.
d_spawn_m_area09:
    .byte $28,$00,$00,$00,$00,$08                   ; 9:AD12  행 32개 구간별: 12+14 | - | - | - | - | 12

; ---- spawn_m_area10   원본 9:AD18-AD1Dh  (원본 파일 12D18h, 6바이트)
; 구역 10(스테이지 4, 2열)의 자동 출현 마스크. 스크롤 32행 구간마다 1바이트, 비트의 뜻은 tbl_autospawn_mask 참고.
d_spawn_m_area10:
    .byte $00,$02,$22,$22,$00,$00                   ; 9:AD18  행 32개 구간별: - | 09 | 09+14 | 09+14 | - | -

; ---- spawn_m_area11   원본 9:AD1E-AD23h  (원본 파일 12D1Eh, 6바이트)
; 구역 11(스테이지 4, 3열)의 자동 출현 마스크. 스크롤 32행 구간마다 1바이트, 비트의 뜻은 tbl_autospawn_mask 참고.
d_spawn_m_area11:
    .byte $20,$00,$00,$02,$00,$20                   ; 9:AD1E  행 32개 구간별: 14 | - | - | 09 | - | 14

; ---- spawn_m_area12   원본 9:AD24-AD29h  (원본 파일 12D24h, 6바이트)
; 구역 12(스테이지 5, 1열)의 자동 출현 마스크. 스크롤 32행 구간마다 1바이트, 비트의 뜻은 tbl_autospawn_mask 참고.
d_spawn_m_area12:
    .byte $20,$00,$00,$00,$00,$22                   ; 9:AD24  행 32개 구간별: 14 | - | - | - | - | 09+14

; ---- spawn_m_area13   원본 9:AD2A-AD2Fh  (원본 파일 12D2Ah, 6바이트)
; 구역 13(스테이지 5, 2열)의 자동 출현 마스크. 스크롤 32행 구간마다 1바이트, 비트의 뜻은 tbl_autospawn_mask 참고.
d_spawn_m_area13:
    .byte $00,$00,$10,$00,$00,$00                   ; 9:AD2A  행 32개 구간별: - | - | 13 | - | - | -

; ---- spawn_m_area14   원본 9:AD30-AD35h  (원본 파일 12D30h, 6바이트)
; 구역 14(스테이지 5, 3열)의 자동 출현 마스크. 스크롤 32행 구간마다 1바이트, 비트의 뜻은 tbl_autospawn_mask 참고.
d_spawn_m_area14:
    .byte $00,$30,$00,$00,$00,$00                   ; 9:AD30  행 32개 구간별: - | 13+14 | - | - | - | -

; ---- spawn_m_area15   원본 9:AD36-AD3Bh  (원본 파일 12D36h, 6바이트)
; 구역 15(스테이지 6, 1열)의 자동 출현 마스크. 스크롤 32행 구간마다 1바이트, 비트의 뜻은 tbl_autospawn_mask 참고.
d_spawn_m_area15:
    .byte $10,$00,$00,$00,$20,$00                   ; 9:AD36  행 32개 구간별: 13 | - | - | - | 14 | -

; ---- spawn_m_area16   원본 9:AD3C-AD41h  (원본 파일 12D3Ch, 6바이트)
; 구역 16(스테이지 6, 2열)의 자동 출현 마스크. 스크롤 32행 구간마다 1바이트, 비트의 뜻은 tbl_autospawn_mask 참고.
d_spawn_m_area16:
    .byte $00,$10,$04,$00,$00,$00                   ; 9:AD3C  행 32개 구간별: - | 13 | 0E | - | - | -

; ---- spawn_m_area17   원본 9:AD42-AD47h  (원본 파일 12D42h, 6바이트)
; 구역 17(스테이지 6, 3열)의 자동 출현 마스크. 스크롤 32행 구간마다 1바이트, 비트의 뜻은 tbl_autospawn_mask 참고.
d_spawn_m_area17:
    .byte $04,$10,$00,$10,$00,$00                   ; 9:AD42  행 32개 구간별: 0E | 13 | - | 13 | - | -
