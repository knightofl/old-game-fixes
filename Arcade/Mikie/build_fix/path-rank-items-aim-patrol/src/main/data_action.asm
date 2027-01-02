* data_action.asm - $DAB1 부터

* 던진 물건의 비행 단계별 루틴 (단계 0 날아감, 1 부딪힌 뒤 대기, 2 없애기). item_step이 읽는다.
item_fly_tbl
        FDB    shot_fly                 ; DAB1
        FDB    shot_linger              ; DAB3
        FDB    shot_remove              ; DAB5

* 물건 종류별 타일과 속성. 종류 바이트의 위 4비트가 색인이다. item_input이 읽는다.
* 종류 0-2는 방 4, 3-4는 방 5에서 쓴다.
item_gfx
        FCB    $39,$30                  ; DAB7          종류 0
        FCB    $3A,$30                  ; DAB9          종류 1
        FCB    $A1,$70                  ; DABB          종류 2
        FCB    $A3,$70                  ; DABD          종류 3
        FCB    $AB,$70                  ; DABF          종류 4

* 방 번호별 물건 자리 목록 포인터 (방 0-5). 방 0-3에는 물건이 없어 0이다. item_in_reach가 읽는다.
item_spots
        FDB    $0000                    ; DAC1          방 0
        FDB    $0000                    ; DAC3          방 1
        FDB    $0000                    ; DAC5          방 2
        FDB    $0000                    ; DAC7          방 3
        FDB    item_spots4              ; DAC9          방 4
        FDB    item_spots5              ; DACB          방 5

* 방 4의 물건 자리: X, Y, 종류(위 4비트 그림, 아래 4비트 충돌음), 자리 번호. $FF = 끝
item_spots4
        FCB    $40,$64,$02,$00          ; DACD          자리 0
        FCB    $C1,$64,$12,$01          ; DAD1          자리 1
        FCB    $80,$55,$22,$02          ; DAD5          자리 2
        FCB    $FF                      ; DAD9          끝

* 방 5의 물건 자리 (형식은 item_spots4와 같다)
item_spots5
        FCB    $40,$44,$34,$00          ; DADA          자리 0
        FCB    $C0,$44,$44,$01          ; DADE          자리 1
        FCB    $B0,$7C,$34,$02          ; DAE2          자리 2
        FCB    $FF                      ; DAE6          끝

* 던지기 단계별 루틴 (0 버튼 대기, 1 조준 요청, 2 발사). item_input이 물건을 들고 있을 때 읽는다.
throw_step_tbl
        FDB    throw_wait_button        ; DAE7
        FDB    throw_aim                ; DAE9
        FDB    throw_launch             ; DAEB

* 방향별 던지는 자세 타일 (첫 번째, 두 번째 스프라이트). throw_wait_button이 읽는다.
throw_pose_tiles
        FCB    $3B,$32                  ; DAED          방향 0 오른쪽
        FCB    $2D,$25                  ; DAEF          방향 1 아래
        FCB    $3B,$32                  ; DAF1          방향 2 왼쪽
        FCB    $3D,$35                  ; DAF3          방향 3 위

* 방 4, 물건이 하나 남은 자리의 2x2 타일. 순서는 왼쪽 아래, 왼쪽 위, 오른쪽 아래, 오른쪽 위
item4_one_tiles
        FCB    $59,$49                  ; DAF5
        FCB    $59,$4A                  ; DAF7

* 방 4, 빈 자리의 2x2 타일
item4_empty_tiles
        FCB    $59,$5A                  ; DAF9
        FCB    $59,$5A                  ; DAFB

* 방 4, 하나 남은 자리의 색 속성 (오른쪽 줄의 $40은 좌우를 뒤집은 타일)
item4_one_attr
        FCB    $C0,$C0                  ; DAFD
        FCB    $40,$C0                  ; DAFF

* 방 4, 빈 자리의 색 속성
item4_empty_attr
        FCB    $C0,$C0                  ; DB01
        FCB    $40,$40                  ; DB03

* 방 5, 물건이 하나 남은 자리의 2x2 타일
item5_one_tiles
        FCB    $3C,$4B                  ; DB05
        FCB    $3C,$4B                  ; DB07

* 방 5, 빈 자리의 2x2 타일
item5_empty_tiles
        FCB    $3C,$3B                  ; DB09
        FCB    $3C,$3B                  ; DB0B

* 방 5, 하나 남은 자리의 색 속성
item5_one_attr
        FCB    $C0,$C0                  ; DB0D
        FCB    $40,$40                  ; DB0F

* 방 5, 빈 자리의 색 속성
item5_empty_attr
        FCB    $C0,$C0                  ; DB11
        FCB    $40,$40                  ; DB13

* 방 4의 물건 자리 점멸 색 (기본). items_blink가 8프레임마다 다음 표와 번갈아 쓴다.
item4_blink_a
        FCB    $C0,$C0                  ; DB15
        FCB    $40,$C0                  ; DB17

* 방 4의 물건 자리 점멸 색 (밝은 쪽)
item4_blink_b
        FCB    $C1,$C1                  ; DB19
        FCB    $41,$C1                  ; DB1B

* 방 5의 물건 자리 점멸 색 (기본)
item5_blink_a
        FCB    $C0,$C0                  ; DB1D
        FCB    $40,$40                  ; DB1F

* 방 5의 물건 자리 점멸 색 (밝은 쪽)
item5_blink_b
        FCB    $C1,$C1                  ; DB21
        FCB    $41,$41                  ; DB23

* 방 0에서 하트를 지울 때 놓을 타일. 색인은 하트 배열의 뒤에서 센 번호(8-1)이고 0번은 쓰지 않는다.
room0_floor_tiles
        FCB    $00,$7B,$7F,$7F,$7F,$7F,$7B,$7F,$7B ; DB25

* 하트 보너스(5000점) 때 표시판 아래에 나오는 그림 타일 8칸. 무슨 글자인지는 그래픽을 보지 않아 확인하지 못했다.
bonus_text_tiles
        FCB    $86,$87,$88,$89,$87,$8A,$8B,$9B ; DB2E

* 표시판 글자 데이터. 하트 하나마다 두 칸(이번 글자, 그 다음 칸)을 쓰고, 다음 하트는 한 칸 오른쪽에서 다시 두 칸을 쓴다.
* 타일 $10은 빈칸, $11-$2A는 A-Z, $0B는 !, $0C는 '. 낱말 사이의 빈칸도 이 방식으로 한 하트가 함께 처리한다.
* 방 0, 첫 바퀴: "OPEN!" (하트 5개)
letters0_first
        FCB    $1F,$10                  ; DB36          O
        FCB    $20,$10                  ; DB38          P
        FCB    $15,$10                  ; DB3A          E
        FCB    $1E,$10                  ; DB3C          N
        FCB    $0B,$10                  ; DB3E          !

* 방 4, 첫 바퀴: "GET ON!" (하트 6개)
letters4_first
        FCB    $17,$10                  ; DB40          G
        FCB    $15,$10                  ; DB42          E
        FCB    $24,$10                  ; DB44          T
        FCB    $10,$1F                  ; DB46          빈칸, O
        FCB    $1F,$1E                  ; DB48          O, N
        FCB    $1E,$0B                  ; DB4A          N, !

* 방 5, 첫 바퀴: "HOLD ON!!" (하트 8개)
letters5_first
        FCB    $18,$10                  ; DB4C          H
        FCB    $1F,$10                  ; DB4E          O
        FCB    $1C,$10                  ; DB50          L
        FCB    $14,$10                  ; DB52          D
        FCB    $10,$1F                  ; DB54          빈칸, O
        FCB    $1F,$1E                  ; DB56          O, N
        FCB    $1E,$0B                  ; DB58          N, !
        FCB    $0B,$0B                  ; DB5A          !, !

* 방 2, 첫 바퀴: "HURRY UP!" (하트 8개)
letters2_first
        FCB    $18,$10                  ; DB5C          H
        FCB    $25,$10                  ; DB5E          U
        FCB    $22,$10                  ; DB60          R
        FCB    $22,$10                  ; DB62          R
        FCB    $29,$10                  ; DB64          Y
        FCB    $10,$25                  ; DB66          빈칸, U
        FCB    $25,$20                  ; DB68          U, P
        FCB    $20,$0B                  ; DB6A          P, !

* 방 6, 첫 바퀴: "LET'S GO!" (하트 8개)
letters6_first
        FCB    $1C,$10                  ; DB6C          L
        FCB    $15,$10                  ; DB6E          E
        FCB    $24,$10                  ; DB70          T
        FCB    $0C,$10                  ; DB72          '
        FCB    $23,$10                  ; DB74          S
        FCB    $10,$17                  ; DB76          빈칸, G
        FCB    $17,$1F                  ; DB78          G, O
        FCB    $1F,$0B                  ; DB7A          O, !

* 방 0, 두 번째 바퀴부터: "DOOR OPEN" (하트 8개)
letters0_next
        FCB    $14,$10                  ; DB7C          D
        FCB    $1F,$10                  ; DB7E          O
        FCB    $1F,$10                  ; DB80          O
        FCB    $22,$10                  ; DB82          R
        FCB    $10,$1F                  ; DB84          빈칸, O
        FCB    $1F,$20                  ; DB86          O, P
        FCB    $20,$15                  ; DB88          P, E
        FCB    $15,$1E                  ; DB8A          E, N

* 방 4, 두 번째 바퀴부터: "I DIG YOU" (하트 8개)
letters4_next
        FCB    $19,$10                  ; DB8C          I
        FCB    $10,$14                  ; DB8E          빈칸, D
        FCB    $14,$19                  ; DB90          D, I
        FCB    $19,$17                  ; DB92          I, G
        FCB    $17,$10                  ; DB94          G, 빈칸
        FCB    $10,$29                  ; DB96          빈칸, Y
        FCB    $29,$1F                  ; DB98          Y, O
        FCB    $1F,$25                  ; DB9A          O, U

* 방 5, 두 번째 바퀴부터: "LOOK OUT!" (하트 8개)
letters5_next
        FCB    $1C,$10                  ; DB9C          L
        FCB    $1F,$10                  ; DB9E          O
        FCB    $1F,$10                  ; DBA0          O
        FCB    $1B,$10                  ; DBA2          K
        FCB    $10,$1F                  ; DBA4          빈칸, O
        FCB    $1F,$25                  ; DBA6          O, U
        FCB    $25,$24                  ; DBA8          U, T
        FCB    $24,$0B                  ; DBAA          T, !

* 방 2, 두 번째 바퀴부터: "RIGHT ON!" (하트 8개)
letters2_next
        FCB    $22,$10                  ; DBAC          R
        FCB    $19,$10                  ; DBAE          I
        FCB    $17,$10                  ; DBB0          G
        FCB    $18,$10                  ; DBB2          H
        FCB    $24,$10                  ; DBB4          T
        FCB    $10,$1F                  ; DBB6          빈칸, O
        FCB    $1F,$1E                  ; DBB8          O, N
        FCB    $1E,$0B                  ; DBBA          N, !

* 방 6, 두 번째 바퀴부터: "MY DEAR!!" (하트 8개)
letters6_next
        FCB    $1D,$10                  ; DBBC          M
        FCB    $29,$10                  ; DBBE          Y
        FCB    $10,$14                  ; DBC0          빈칸, D
        FCB    $14,$15                  ; DBC2          D, E
        FCB    $15,$11                  ; DBC4          E, A
        FCB    $11,$22                  ; DBC6          A, R
        FCB    $22,$0B                  ; DBC8          R, !
        FCB    $0B,$0B                  ; DBCA          !, !

* 왼쪽 출구 위 표지의 타일. 세로줄마다 아래, 위 두 칸이고 왼쪽부터 세 줄이다. exit_sign_blink가 읽는다.
exit_left_tiles
        FCB    $4D,$3D                  ; DBCC
        FCB    $4E,$3E                  ; DBCE
        FCB    $4F,$3F                  ; DBD0

* 오른쪽 출구 위 표지의 타일 (형식은 같다). 아래 줄의 양 끝 칸만 다르다.
exit_right_tiles
        FCB    $5E,$3D                  ; DBD2
        FCB    $4E,$3E                  ; DBD4
        FCB    $5F,$3F                  ; DBD6

* 방 3의 점멸 표시 색. 왼쪽부터 가로 세 칸과 셋째 칸의 아래 칸이다. 색 2인 칸이 밝은 칸으로 보인다. hall_arrow_blink가 읽는다.
arrow3_attr1
        FCB    $62,$60,$60,$60          ; DBD8          첫째 칸이 밝다
arrow3_attr2
        FCB    $60,$62,$60,$60          ; DBDC          둘째 칸이 밝다
arrow3_attr3
        FCB    $60,$60,$62,$60          ; DBE0          셋째 칸이 밝다
arrow3_attr4
        FCB    $60,$60,$60,$62          ; DBE4          아래 칸이 밝다

* 방 1의 점멸 표시 색. 왼쪽 아래, 왼쪽 위, 가운데 위, 오른쪽 위 칸 순서이고 오른쪽 끝부터 밝아진다.
arrow1_attr1
        FCB    $E0,$E0,$E0,$E2          ; DBE8          오른쪽 위 칸이 밝다
arrow1_attr2
        FCB    $E0,$E0,$E2,$E0          ; DBEC          가운데 위 칸이 밝다
arrow1_attr3
        FCB    $E0,$E2,$E0,$E0          ; DBF0          왼쪽 위 칸이 밝다
arrow1_attr4
        FCB    $E2,$E0,$E0,$E0          ; DBF4          왼쪽 아래 칸이 밝다

* 방 시작 안내판 10칸. (타일, 색 속성) 쌍이다. stage_intro_step이 읽는다. 그림 글자의 뜻은 확인하지 못했다.
intro_panel_tiles
        FCB    $C2,$CD                  ; DBF8          그림 타일 9칸의 시작
        FCB    $C3,$CD                  ; DBFA
        FCB    $C4,$CD                  ; DBFC
        FCB    $C5,$CD                  ; DBFE
        FCB    $C6,$CD                  ; DC00
        FCB    $C7,$CD                  ; DC02
        FCB    $D1,$CD                  ; DC04
        FCB    $D2,$CD                  ; DC06
        FCB    $D3,$CD                  ; DC08
        FCB    $6A,$E0                  ; DC0A          마지막 칸은 빈 바닥
