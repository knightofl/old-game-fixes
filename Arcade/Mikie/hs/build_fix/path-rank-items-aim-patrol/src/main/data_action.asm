* data_action.asm - $D933 부터

* 던진 물건의 비행 단계별 루틴 (단계 0 날아감, 1 부딪힌 뒤 대기, 2 없애기). item_step이 읽는다.
item_fly_tbl
        FDB    shot_fly                 ; D933
        FDB    shot_linger              ; D935
        FDB    shot_remove              ; D937

* 물건 종류별 타일과 속성. 종류 바이트의 위 4비트가 색인이다. item_input이 읽는다.
* 종류 0-2는 방 4, 3-4는 방 5에서 쓴다.
item_gfx
        FCB    $39,$30                  ; D939          종류 0
        FCB    $3A,$30                  ; D93B          종류 1
        FCB    $A1,$70                  ; D93D          종류 2
        FCB    $A3,$70                  ; D93F          종류 3
        FCB    $AB,$70                  ; D941          종류 4

* 방 번호별 물건 자리 목록 포인터 (방 0-5). 방 0-3에는 물건이 없어 0이다. item_in_reach가 읽는다.
item_spots
        FDB    $0000                    ; D943          방 0
        FDB    $0000                    ; D945          방 1
        FDB    $0000                    ; D947          방 2
        FDB    $0000                    ; D949          방 3
        FDB    item_spots4              ; D94B          방 4
        FDB    item_spots5              ; D94D          방 5

* 방 4의 물건 자리: X, Y, 종류(위 4비트 그림, 아래 4비트 충돌음), 자리 번호. $FF = 끝
item_spots4
        FCB    $40,$64,$02,$00          ; D94F          자리 0
        FCB    $C1,$64,$12,$01          ; D953          자리 1
        FCB    $80,$55,$22,$02          ; D957          자리 2
        FCB    $FF                      ; D95B          끝

* 방 5의 물건 자리 (형식은 item_spots4와 같다)
item_spots5
        FCB    $40,$44,$34,$00          ; D95C          자리 0
        FCB    $C0,$44,$44,$01          ; D960          자리 1
        FCB    $B0,$7C,$34,$02          ; D964          자리 2
        FCB    $FF                      ; D968          끝

* 던지기 단계별 루틴 (0 버튼 대기, 1 조준 요청, 2 발사). item_input이 물건을 들고 있을 때 읽는다.
throw_step_tbl
        FDB    throw_wait_button        ; D969
        FDB    throw_aim                ; D96B
        FDB    throw_launch             ; D96D

* 방향별 던지는 자세 타일 (첫 번째, 두 번째 스프라이트). throw_wait_button이 읽는다.
throw_pose_tiles
        FCB    $3B,$32                  ; D96F          방향 0 오른쪽
        FCB    $2D,$25                  ; D971          방향 1 아래
        FCB    $3B,$32                  ; D973          방향 2 왼쪽
        FCB    $3D,$35                  ; D975          방향 3 위

* 방 4, 물건이 하나 남은 자리의 2x2 타일. 순서는 왼쪽 아래, 왼쪽 위, 오른쪽 아래, 오른쪽 위
item4_one_tiles
        FCB    $59,$49                  ; D977
        FCB    $59,$4A                  ; D979

* 방 4, 빈 자리의 2x2 타일
item4_empty_tiles
        FCB    $59,$5A                  ; D97B
        FCB    $59,$5A                  ; D97D

* 방 4, 하나 남은 자리의 색 속성 (오른쪽 줄의 $40은 좌우를 뒤집은 타일)
item4_one_attr
        FCB    $C0,$C0                  ; D97F
        FCB    $40,$C0                  ; D981

* 방 4, 빈 자리의 색 속성
item4_empty_attr
        FCB    $C0,$C0                  ; D983
        FCB    $40,$40                  ; D985

* 방 5, 물건이 하나 남은 자리의 2x2 타일
item5_one_tiles
        FCB    $3C,$4B                  ; D987
        FCB    $3C,$4B                  ; D989

* 방 5, 빈 자리의 2x2 타일
item5_empty_tiles
        FCB    $3C,$3B                  ; D98B
        FCB    $3C,$3B                  ; D98D

* 방 5, 하나 남은 자리의 색 속성
item5_one_attr
        FCB    $C0,$C0                  ; D98F
        FCB    $40,$40                  ; D991

* 방 5, 빈 자리의 색 속성
item5_empty_attr
        FCB    $C0,$C0                  ; D993
        FCB    $40,$40                  ; D995

* 방 4의 물건 자리 점멸 색 (기본). items_blink가 8프레임마다 다음 표와 번갈아 쓴다.
item4_blink_a
        FCB    $C0,$C0                  ; D997
        FCB    $40,$C0                  ; D999

* 방 4의 물건 자리 점멸 색 (밝은 쪽)
item4_blink_b
        FCB    $C1,$C1                  ; D99B
        FCB    $41,$C1                  ; D99D

* 방 5의 물건 자리 점멸 색 (기본)
item5_blink_a
        FCB    $C0,$C0                  ; D99F
        FCB    $40,$40                  ; D9A1

* 방 5의 물건 자리 점멸 색 (밝은 쪽)
item5_blink_b
        FCB    $C1,$C1                  ; D9A3
        FCB    $41,$41                  ; D9A5

* 방 0에서 하트를 지울 때 놓을 타일. 색인은 하트 배열의 뒤에서 센 번호(8-1)이고 0번은 쓰지 않는다.
room0_floor_tiles
        FCB    $00,$7B,$7F,$7F,$7F,$7F,$7B,$7F,$7B ; D9A7

* 하트 보너스(5000점) 때 표시판 아래에 나오는 그림 타일 8칸. 무슨 글자인지는 그래픽을 보지 않아 확인하지 못했다.
bonus_text_tiles
        FCB    $86,$87,$88,$89,$87,$8A,$8B,$9B ; D9B0

* 표시판 글자 데이터. 하트 하나마다 두 칸(이번 글자, 그 다음 칸)을 쓰고, 다음 하트는 한 칸 오른쪽에서 다시 두 칸을 쓴다.
* 타일 $10은 빈칸, $11-$2A는 A-Z, $0B는 !, $0C는 '. 낱말 사이의 빈칸도 이 방식으로 한 하트가 함께 처리한다.
* 방 0, 첫 바퀴: "OPEN!" (하트 5개)
letters0_first
        FCB    $1F,$10                  ; D9B8          O
        FCB    $20,$10                  ; D9BA          P
        FCB    $15,$10                  ; D9BC          E
        FCB    $1E,$10                  ; D9BE          N
        FCB    $0B,$10                  ; D9C0          !

* 방 4, 첫 바퀴: "GET ON!" (하트 6개)
letters4_first
        FCB    $17,$10                  ; D9C2          G
        FCB    $15,$10                  ; D9C4          E
        FCB    $24,$10                  ; D9C6          T
        FCB    $10,$1F                  ; D9C8          빈칸, O
        FCB    $1F,$1E                  ; D9CA          O, N
        FCB    $1E,$0B                  ; D9CC          N, !

* 방 5, 첫 바퀴: "HOLD ON!!" (하트 8개)
letters5_first
        FCB    $18,$10                  ; D9CE          H
        FCB    $1F,$10                  ; D9D0          O
        FCB    $1C,$10                  ; D9D2          L
        FCB    $14,$10                  ; D9D4          D
        FCB    $10,$1F                  ; D9D6          빈칸, O
        FCB    $1F,$1E                  ; D9D8          O, N
        FCB    $1E,$0B                  ; D9DA          N, !
        FCB    $0B,$0B                  ; D9DC          !, !

* 방 2, 첫 바퀴: "HURRY UP!" (하트 8개)
letters2_first
        FCB    $18,$10                  ; D9DE          H
        FCB    $25,$10                  ; D9E0          U
        FCB    $22,$10                  ; D9E2          R
        FCB    $22,$10                  ; D9E4          R
        FCB    $29,$10                  ; D9E6          Y
        FCB    $10,$25                  ; D9E8          빈칸, U
        FCB    $25,$20                  ; D9EA          U, P
        FCB    $20,$0B                  ; D9EC          P, !

* 방 6, 첫 바퀴: "LET'S GO!" (하트 8개)
letters6_first
        FCB    $1C,$10                  ; D9EE          L
        FCB    $15,$10                  ; D9F0          E
        FCB    $24,$10                  ; D9F2          T
        FCB    $0C,$10                  ; D9F4          '
        FCB    $23,$10                  ; D9F6          S
        FCB    $10,$17                  ; D9F8          빈칸, G
        FCB    $17,$1F                  ; D9FA          G, O
        FCB    $1F,$0B                  ; D9FC          O, !

* 방 0, 두 번째 바퀴부터: "DOOR OPEN" (하트 8개)
letters0_next
        FCB    $14,$10                  ; D9FE          D
        FCB    $1F,$10                  ; DA00          O
        FCB    $1F,$10                  ; DA02          O
        FCB    $22,$10                  ; DA04          R
        FCB    $10,$1F                  ; DA06          빈칸, O
        FCB    $1F,$20                  ; DA08          O, P
        FCB    $20,$15                  ; DA0A          P, E
        FCB    $15,$1E                  ; DA0C          E, N

* 방 4, 두 번째 바퀴부터: "I DIG YOU" (하트 8개)
letters4_next
        FCB    $19,$10                  ; DA0E          I
        FCB    $10,$14                  ; DA10          빈칸, D
        FCB    $14,$19                  ; DA12          D, I
        FCB    $19,$17                  ; DA14          I, G
        FCB    $17,$10                  ; DA16          G, 빈칸
        FCB    $10,$29                  ; DA18          빈칸, Y
        FCB    $29,$1F                  ; DA1A          Y, O
        FCB    $1F,$25                  ; DA1C          O, U

* 방 5, 두 번째 바퀴부터: "LOOK OUT!" (하트 8개)
letters5_next
        FCB    $1C,$10                  ; DA1E          L
        FCB    $1F,$10                  ; DA20          O
        FCB    $1F,$10                  ; DA22          O
        FCB    $1B,$10                  ; DA24          K
        FCB    $10,$1F                  ; DA26          빈칸, O
        FCB    $1F,$25                  ; DA28          O, U
        FCB    $25,$24                  ; DA2A          U, T
        FCB    $24,$0B                  ; DA2C          T, !

* 방 2, 두 번째 바퀴부터: "RIGHT ON!" (하트 8개)
letters2_next
        FCB    $22,$10                  ; DA2E          R
        FCB    $19,$10                  ; DA30          I
        FCB    $17,$10                  ; DA32          G
        FCB    $18,$10                  ; DA34          H
        FCB    $24,$10                  ; DA36          T
        FCB    $10,$1F                  ; DA38          빈칸, O
        FCB    $1F,$1E                  ; DA3A          O, N
        FCB    $1E,$0B                  ; DA3C          N, !

* 방 6, 두 번째 바퀴부터: "MY DEAR!!" (하트 8개)
letters6_next
        FCB    $1D,$10                  ; DA3E          M
        FCB    $29,$10                  ; DA40          Y
        FCB    $10,$14                  ; DA42          빈칸, D
        FCB    $14,$15                  ; DA44          D, E
        FCB    $15,$11                  ; DA46          E, A
        FCB    $11,$22                  ; DA48          A, R
        FCB    $22,$0B                  ; DA4A          R, !
        FCB    $0B,$0B                  ; DA4C          !, !

* 왼쪽 출구 위 표지의 타일. 세로줄마다 아래, 위 두 칸이고 왼쪽부터 세 줄이다. exit_sign_blink가 읽는다.
exit_left_tiles
        FCB    $4D,$3D                  ; DA4E
        FCB    $4E,$3E                  ; DA50
        FCB    $4F,$3F                  ; DA52

* 오른쪽 출구 위 표지의 타일 (형식은 같다). 아래 줄의 양 끝 칸만 다르다.
exit_right_tiles
        FCB    $5E,$3D                  ; DA54
        FCB    $4E,$3E                  ; DA56
        FCB    $5F,$3F                  ; DA58

* 방 3의 점멸 표시 색. 왼쪽부터 가로 세 칸과 셋째 칸의 아래 칸이다. 색 2인 칸이 밝은 칸으로 보인다. hall_arrow_blink가 읽는다.
arrow3_attr1
        FCB    $62,$60,$60,$60          ; DA5A          첫째 칸이 밝다
arrow3_attr2
        FCB    $60,$62,$60,$60          ; DA5E          둘째 칸이 밝다
arrow3_attr3
        FCB    $60,$60,$62,$60          ; DA62          셋째 칸이 밝다
arrow3_attr4
        FCB    $60,$60,$60,$62          ; DA66          아래 칸이 밝다

* 방 1의 점멸 표시 색. 왼쪽 아래, 왼쪽 위, 가운데 위, 오른쪽 위 칸 순서이고 오른쪽 끝부터 밝아진다.
arrow1_attr1
        FCB    $E0,$E0,$E0,$E2          ; DA6A          오른쪽 위 칸이 밝다
arrow1_attr2
        FCB    $E0,$E0,$E2,$E0          ; DA6E          가운데 위 칸이 밝다
arrow1_attr3
        FCB    $E0,$E2,$E0,$E0          ; DA72          왼쪽 위 칸이 밝다
arrow1_attr4
        FCB    $E2,$E0,$E0,$E0          ; DA76          왼쪽 아래 칸이 밝다
