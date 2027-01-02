* data_messages.asm - $D1FE 부터

* ---- plain_msg_table: 작업 1(task_print_msg)이 쓰는 메시지 13개의 포인터
* 메시지 형식: 화면 위치 2바이트, 글자들. 글자 - $30이 타일 번호이고 $40은 빈칸, 0은 건너뛰기, $2F는 새 위치, $3F는 끝.
* 대문자는 ASCII와 같다. 색은 메시지에 없고 작업 2로 정한 text_color를 쓴다.
plain_msg_table
        FDB    msg_player_one           ; D1FE
        FDB    msg_player_two           ; D200
        FDB    msg_game_over            ; D202
        FDB    msg_press_start          ; D204
        FDB    msg_one_only             ; D206
        FDB    msg_one_or_two           ; D208
        FDB    msg_deposit_coin         ; D20A
        FDB    msg_open_logo            ; D20C
        FDB    msg_ram_check            ; D20E
        FDB    msg_rom_check5           ; D210
        FDB    msg_copyright            ; D212
        FDB    msg_start                ; D214
        FDB    msg_rom_check3           ; D216
msg_player_one
        FDB    $3D70                    ; D218          화면 위치
        FCC    "PLAYER@ONE?"            ; D21A          글자: 'PLAYER ONE'
msg_player_two
        FDB    $3D70                    ; D225          화면 위치
        FCC    "PLAYER@TWO?"            ; D227          글자: 'PLAYER TWO'
msg_game_over
        FDB    $3D72                    ; D232          화면 위치
        FCC    "GAME@@OVER?"            ; D234          글자: 'GAME  OVER'
msg_press_start
        FDB    $3D71                    ; D23F          화면 위치
        FCC    "PRESS@START?"           ; D241          글자: 'PRESS START'
msg_one_only
        FDB    $3D2F                    ; D24D          화면 위치
        FCC    "ONE@PLAYER@ONLY?"       ; D24F          글자: 'ONE PLAYER ONLY'
msg_one_or_two
        FDB    $3D0F                    ; D25F          화면 위치
        FCC    "ONE@OR@TWO@PLAYERS?"    ; D261          글자: 'ONE OR TWO PLAYERS'
msg_deposit_coin
        FDB    $3D0E                    ; D274          화면 위치
        FCC    "PLEASE@DEPOSIT@COIN?"   ; D276          글자: 'PLEASE DEPOSIT COIN'

* 오프닝에서 쓰는 두 줄짜리 그림 글자 (타일 $56, $57, $84와 $66-$6D). 글자 모양은 미확인
msg_open_logo
        FDB    $3D85                    ; D28A          화면 위치
        FCB    $86,$87                  ; D28C          글자: '··    ·'
        FCC    "@@@@"                   ; D28E
        FCB    $B4                      ; D292
        FCC    "/"                      ; D293
        FDB    $3D84                    ; D294          화면 위치
        FCB    $96,$97,$98,$99,$9A,$9B,$9C,$9D ; D296          글자: '········'
        FCC    "?"                      ; D29E
msg_ram_check
        FDB    $3D76                    ; D29F          화면 위치
        FCC    "RAM@CHECK/"             ; D2A1          글자: 'RAM CHECK'
        FDB    $3D94                    ; D2AB          화면 위치
        FCC    "RAM1@OK/"               ; D2AD          글자: 'RAM1 OK'
        FDB    $3D92                    ; D2B5          화면 위치
        FCC    "RAM2@OK?"               ; D2B7          글자: 'RAM2 OK'
msg_rom_check5
        FDB    $3D76                    ; D2BF          화면 위치
        FCC    "ROM@CHECK/"             ; D2C1          글자: 'ROM CHECK'
        FDB    $3D94                    ; D2CB          화면 위치
        FCC    "11C@@OK/"               ; D2CD          글자: '11C  OK'
        FDB    $3D92                    ; D2D5          화면 위치
        FCC    "11D@@OK/"               ; D2D7          글자: '11D  OK'
        FDB    $3D90                    ; D2DF          화면 위치
        FCC    "12A@@OK/"               ; D2E1          글자: '12A  OK'
        FDB    $3D8E                    ; D2E9          화면 위치
        FCC    "12C@@OK/"               ; D2EB          글자: '12C  OK'
        FDB    $3D8C                    ; D2F3          화면 위치
        FCC    "12D@@OK?"               ; D2F5          글자: '12D  OK'

* 저작권 표시. ':'의 타일 $0A는 (C) 기호로 보인다. "KONAMI" 부분은 $6086과 $92BE가 직접 읽어 복제 방지 검사에 쓴다.
msg_copyright
        FDB    $3D22                    ; D2FD          화면 위치
        FCC    ":@KONAMI@1984?"         ; D2FF          글자: ': KONAMI 1984'
msg_start
        FDB    $3DB2                    ; D30D          화면 위치
        FCC    "START?"                 ; D30F          글자: 'START'

* ROM 세 개(11C, 12A, 12D)만 표시하는 판. $D2BF에는 다섯 개가 있다
msg_rom_check3
        FDB    $3D76                    ; D315          화면 위치
        FCC    "ROM@CHECK/"             ; D317          글자: 'ROM CHECK'
        FDB    $3D94                    ; D321          화면 위치
        FCC    "11C@@OK/"               ; D323          글자: '11C  OK'
        FDB    $3D92                    ; D32B          화면 위치
        FCC    "12A@@OK/"               ; D32D          글자: '12A  OK'
        FDB    $3D90                    ; D335          화면 위치
        FCC    "12D@@OK?"               ; D337          글자: '12D  OK'

* ---- score_ptrs: 작업 4의 점수값 포인터 12개. 각각 4바이트 BCD 값의 끝 바로 뒤를 가리킨다
* 0번만 RAM($29F4-$29F7의 값)이고, 나머지는 바로 아래 표의 값이다.
score_ptrs
        FDB    msg_score_ram            ; D33F          0: RAM에 만들어 둔 점수
        FDB    score_200_end            ; D341          1: 200점
        FDB    score_400_end            ; D343          2: 400점
        FDB    score_600_end            ; D345          3: 600점
        FDB    score_800_end            ; D347          4: 800점
        FDB    score_1000_end           ; D349          5: 1000점
        FDB    score_1200_end           ; D34B          6: 1200점
        FDB    score_1500_end           ; D34D          7: 1500점
        FDB    score_5000_end           ; D34F          8: 5000점
        FDB    score_2000_end           ; D351          9: 2000점
        FDB    score_3000_end           ; D353          $0A: 3000점
        FDB    clear_score_tbl          ; D355          $0B: 100점

* ---- score_values: 더할 점수, BCD 4바이트씩 11개
score_values
        FCB    $00,$00,$02,$00          ; D357          200점
score_200_end
        FCB    $00,$00,$04,$00          ; D35B          400점
score_400_end
        FCB    $00,$00,$06,$00          ; D35F          600점
score_600_end
        FCB    $00,$00,$08,$00          ; D363          800점
score_800_end
        FCB    $00,$00,$10,$00          ; D367          1000점
score_1000_end
        FCB    $00,$00,$12,$00          ; D36B          1200점
score_1200_end
        FCB    $00,$00,$15,$00          ; D36F          1500점
score_1500_end
        FCB    $00,$00,$50,$00          ; D373          5000점
score_5000_end
        FCB    $00,$00,$20,$00          ; D377          2000점
score_2000_end
        FCB    $00,$00,$30,$00          ; D37B          3000점
score_3000_end
        FCB    $00,$00,$01,$00          ; D37F          100점

* ---- clear_score_tbl: 작업 5의 인자(0-3)별 루틴
clear_score_tbl
        FDB    clear_all_scores         ; D383          0: 모두
        FDB    clear_score_1p           ; D385          1: 1P
        FDB    clear_score_2p           ; D387          2: 2P
        FDB    clear_hiscore            ; D389          3: 최고 점수

* ---- pow2_bcd: 2의 거듭제곱(1-32768)을 BCD 3바이트로 적은 표. add_bit_value가 비트 번호로 찾는다
pow2_bcd
        FCB    $00,$00,$01              ; D38B          1
        FCB    $00,$00,$02              ; D38E          2
        FCB    $00,$00,$04              ; D391          4
        FCB    $00,$00,$08              ; D394          8
        FCB    $00,$00,$16              ; D397          16
        FCB    $00,$00,$32              ; D39A          32
        FCB    $00,$00,$64              ; D39D          64
        FCB    $00,$01,$28              ; D3A0          128
        FCB    $00,$02,$56              ; D3A3          256
        FCB    $00,$05,$12              ; D3A6          512
        FCB    $00,$10,$24              ; D3A9          1024
        FCB    $00,$20,$48              ; D3AC          2048
        FCB    $00,$40,$96              ; D3AF          4096
        FCB    $00,$81,$92              ; D3B2          8192
        FCB    $01,$63,$84              ; D3B5          16384
        FCB    $03,$27,$68              ; D3B8          32768

* ---- color_msg_table: task_print_color_msg가 쓰는 색 있는 메시지 17개의 포인터
* 형식은 plain_msg_table과 같지만 화면 위치마다 색 속성 1바이트가 따라온다. $0A-$10은 방 번호 0-6의 이름이다.
* 3번은 순위 머리글(1번)의 셋째 줄 "3RD"부터를 가리킨다(쓰는 곳은 찾지 못함).
color_msg_table
        FDB    cmsg_credit              ; D3BB
        FDB    cmsg_rank_labels         ; D3BD
        FDB    cmsg_step                ; D3BF
        FDB    cmsg_rank_from3          ; D3C1
        FDB    cmsg_free_play           ; D3C3
        FDB    cmsg_ranking             ; D3C5
        FDB    cmsg_bonus_first         ; D3C7
        FDB    cmsg_bonus_every         ; D3C9
        FDB    cmsg_perfect             ; D3CB
        FDB    cmsg_bonus               ; D3CD
        FDB    cmsg_room0               ; D3CF
        FDB    cmsg_room1               ; D3D1
        FDB    cmsg_room2               ; D3D3
        FDB    cmsg_room3               ; D3D5
        FDB    cmsg_room4               ; D3D7
        FDB    cmsg_room5               ; D3D9
        FDB    cmsg_room6               ; D3DB
cmsg_credit
        FDB    $3E60                    ; D3DD          화면 위치
        FCB    $C1                      ; D3DF          색 속성
        FCC    "CREDIT?"                ; D3E0          글자: 'CREDIT'

* 순위 화면의 등수 다섯 줄과 "RANK NAME STEP SCORE"
cmsg_rank_labels
        FDB    $3CED                    ; D3E7          화면 위치
        FCB    $C7                      ; D3E9          색 속성
        FCC    "1ST/"                   ; D3EA          글자: '1ST'
        FDB    $3CEB                    ; D3EE          화면 위치
        FCB    $CD                      ; D3F0          색 속성
        FCC    "2ND/"                   ; D3F1          글자: '2ND'
cmsg_rank_from3
        FDB    $3CE9                    ; D3F5          화면 위치
        FCB    $CA                      ; D3F7          색 속성
        FCC    "3RD/"                   ; D3F8          글자: '3RD'
        FDB    $3CE7                    ; D3FC          화면 위치
        FCB    $C8                      ; D3FE          색 속성
        FCC    "4TH/"                   ; D3FF          글자: '4TH'
        FDB    $3CE5                    ; D403          화면 위치
        FCB    $C4                      ; D405          색 속성
        FCC    "5TH/"                   ; D406          글자: '5TH'
        FDB    $3CCF                    ; D40A          화면 위치
        FCB    $C6                      ; D40C          색 속성
        FCC    "RANK@NAME@@STEP@@SCORE@?" ; D40D          글자: 'RANK NAME  STEP  SCORE '
cmsg_step
        FDB    $3EDE                    ; D425          화면 위치
        FCB    $CF                      ; D427          색 속성
        FCC    "STEP?"                  ; D428          글자: 'STEP'
task7_invalid
        FCB    $3F                      ; D42D

* 작업 표($CFBD)의 7번이 이 메시지 바로 앞 바이트($D42D)를 가리킨다. 명령이 아니므로 작업 7은 쓸 수 없는 빈 번호로 보인다
cmsg_free_play
        FDB    $3E80                    ; D42E          화면 위치
        FCB    $C1                      ; D430          색 속성
        FCC    "FREE@PLAY?"             ; D431          글자: 'FREE PLAY'
cmsg_ranking
        FDB    $3D51                    ; D43B          화면 위치
        FCB    $CF                      ; D43D          색 속성
        FCC    "SCORE@@RANKING?"        ; D43E          글자: 'SCORE  RANKING'
cmsg_perfect
        FDB    $3D75                    ; D44D          화면 위치
        FCB    $02                      ; D44F          색 속성
        FCC    "PERFECT/"               ; D450          글자: 'PERFECT'
        FDB    $3D33                    ; D458          화면 위치
        FCB    $C4                      ; D45A          색 속성
        FCC    "BONUS@@@@@@@@PTS?"      ; D45B          글자: 'BONUS        PTS'
cmsg_bonus
        FDB    $3D73                    ; D46C          화면 위치
        FCB    $C2                      ; D46E          색 속성
        FCC    "BONUS?"                 ; D46F          글자: 'BONUS'

* 방 이름. 0번은 "CLASS"로 보이는 그림 글자와 "ROOM"이다
cmsg_room0
        FDB    $3EFD                    ; D475          화면 위치
        FCB    $CF                      ; D477          색 속성
        FCB    $B2,$B3,$C3,$E9,$04,$06  ; D478          글자: '······'
        FCC    "/"                      ; D47E
        FDB    $3F3C                    ; D47F          화면 위치
        FCB    $CF                      ; D481          색 속성
        FCC    "ROOM?"                  ; D482          글자: 'ROOM'
cmsg_room1
        FDB    $3EFD                    ; D487          화면 위치
        FCB    $CF                      ; D489          색 속성
        FCC    "HALL[/"                 ; D48A          글자: 'HALL·'
        FDB    $3F3C                    ; D490          화면 위치
        FCB    $CF                      ; D492          색 속성
        FCC    "WAY@1?"                 ; D493          글자: 'WAY 1'
cmsg_room2
        FDB    $3EFD                    ; D499          화면 위치
        FCB    $CF                      ; D49B          색 속성
        FCC    "DANCE/"                 ; D49C          글자: 'DANCE'
        FDB    $3F1C                    ; D4A2          화면 위치
        FCB    $CF                      ; D4A4          색 속성
        FCC    "STUDIO?"                ; D4A5          글자: 'STUDIO'
cmsg_room3
        FDB    $3EFD                    ; D4AC          화면 위치
        FCB    $CF                      ; D4AE          색 속성
        FCC    "HALL[/"                 ; D4AF          글자: 'HALL·'
        FDB    $3F3C                    ; D4B5          화면 위치
        FCB    $CF                      ; D4B7          색 속성
        FCC    "WAY@2?"                 ; D4B8          글자: 'WAY 2'
cmsg_room4
        FDB    $3EFD                    ; D4BE          화면 위치
        FCB    $CF                      ; D4C0          색 속성
        FCC    "LOCKER[/"               ; D4C1          글자: 'LOCKER·'
        FDB    $3F3C                    ; D4C9          화면 위치
        FCB    $CF                      ; D4CB          색 속성
        FCC    "ROOM?"                  ; D4CC          글자: 'ROOM'
cmsg_room5
        FDB    $3EFD                    ; D4D1          화면 위치
        FCB    $CF                      ; D4D3          색 속성
        FCC    "RESTAU[/"               ; D4D4          글자: 'RESTAU·'
        FDB    $3F3C                    ; D4DC          화면 위치
        FCB    $CF                      ; D4DE          색 속성
        FCC    "RANT?"                  ; D4DF          글자: 'RANT'
cmsg_room6
        FDB    $3EFD                    ; D4E4          화면 위치
        FCB    $CF                      ; D4E6          색 속성
        FCC    "GARDEN?"                ; D4E7          글자: 'GARDEN'

* ---- blk_frame_sides: draw_block_pair의 블록 설명. 아래 다섯 개가 같은 형식이다
* 세로 칸 수, 글자 열 수, 왼쪽 증분, 오른쪽 증분(부호 있음), 왼쪽 시작 VRAM(2), 오른쪽 시작 VRAM(2)
* 증분은 한 열을 쓴 뒤 다음 열 처음으로 가는 값이다: 왼쪽은 $20 - 세로 칸 수, 오른쪽은 -$20 - 세로 칸 수.
blk_frame_sides
        FCB    $1C,$04,$04,$C4,$3C,$40,$3F,$A0 ; D4EE          바깥 틀: 양쪽 끝 4열씩, 세로 28칸

* 바깥 틀의 위쪽: 그 안쪽 4열의 위 6칸
blk_frame_top
        FCB    $06,$04,$1A,$DA,$3C,$D6,$3F,$36 ; D4F6          세로 6칸 x 4열

* 방 안쪽의 옆부분: 틀 위쪽 바로 아래의 22칸
blk_inside_sides
        FCB    $16,$04,$0A,$CA,$3C,$C0,$3F,$20 ; D4FE          세로 22칸 x 4열

* 방 안쪽의 가운데: 양쪽 6열씩, 세로 28칸
blk_inside_mid
        FCB    $1C,$06,$04,$C4,$3D,$40,$3E,$A0 ; D506          세로 28칸 x 6열

* 복도: 왼쪽과 오른쪽이 같은 자리라서 화면 전체를 그대로 한 번 그리는 셈이다
blk_hallway
        FCB    $1C,$1C,$04,$04,$3C,$40,$3C,$40 ; D50E          세로 28칸 x 28열

* ---- class_board_tiles: 교실 앞쪽 판에 얹는 그림, 세로 2칸 x 6열 ($744B가 읽는다)
class_board_tiles
        FCB    $A6,$85                  ; D516
        FCB    $A7,$94                  ; D518
        FCB    $A8,$95                  ; D51A
        FCB    $AA,$96                  ; D51C
        FCB    $B6,$97                  ; D51E
        FCB    $B7,$99                  ; D520

* ---- locker_item_first: 사물함실 물건의 타일 2x2. 처음 방문
locker_item_first
        FCB    $59,$39                  ; D522          왼쪽 열 (아래, 위)
        FCB    $59,$3A                  ; D524          오른쪽 열

* 두 번째 방문부터 (좌우 대칭)
locker_item_later
        FCB    $59,$5A                  ; D526
        FCB    $59,$5A                  ; D528

* 사물함실 물건의 색 2x2. 처음 방문
locker_color_first
        FCB    $C0,$C0                  ; D52A
        FCB    $40,$C0                  ; D52C          아래 칸만 뒤집는다

* 두 번째 방문부터. 오른쪽 열은 왼쪽 열을 뒤집은 것
locker_color_later
        FCB    $C0,$C0                  ; D52E
        FCB    $40,$40                  ; D530

* ---- diner_item_first: 식당 물건의 타일 2x2. 처음 방문
diner_item_first
        FCB    $3C,$4C                  ; D532
        FCB    $3C,$4C                  ; D534

* 두 번째 방문부터
diner_item_later
        FCB    $3C,$3B                  ; D536
        FCB    $3C,$3B                  ; D538

* 식당 물건의 색 2x2. 오른쪽 열은 왼쪽 열을 뒤집은 것
diner_item_colors
        FCB    $C0,$C0                  ; D53A
        FCB    $40,$40                  ; D53C

* ---- room_data_ptrs: 방 번호별 안쪽 타일 데이터의 주소 ($7419, $753E)
room_data_ptrs
        FDB    room0_tiles              ; D53E          0 교실
        FDB    room1_tiles              ; D540          1 복도 1
        FDB    room2_tiles              ; D542          2 댄스 교실
        FDB    room3_tiles              ; D544          3 복도 2
        FDB    room4_tiles              ; D546          4 사물함실
        FDB    room5_tiles              ; D548          5 식당
        FDB    room6_tiles              ; D54A          6 정원

* ---- rank_rows: 순위표 다섯 줄. 순위 항목 주소(2), 이름을 쓸 화면 위치(2), 색(1)
rank_rows
        FCB    $2A,$00,$3D,$8D,$C7      ; D54C          1등: $2A00
        FCB    $2A,$09,$3D,$8B,$CD      ; D551          2등: $2A09
        FCB    $2A,$12,$3D,$89,$CA      ; D556          3등: $2A12
        FCB    $2A,$1B,$3D,$87,$C8      ; D55B          4등: $2A1B
        FCB    $2A,$24,$3D,$85,$C4      ; D560          5등: $2A24

* 추가 마이키 안내 (color_msg_table의 7번). $2F로 끝나서 아래 6번까지 이어서 표시된다
* 글자 0이 이어지는 여덟 칸은 숫자 자리다. $76DF는 맨 앞의 화면 위치도 읽어 쓴다.
cmsg_bonus_every
        FDB    $3C68                    ; D565          화면 위치
        FCB    $C8                      ; D567          색 속성
        FCC    "AND@BONUS@EVERY"        ; D568          글자: 'AND BONUS EVERY        PTS'
        FCB    $00,$00,$00,$00,$00,$00,$00,$00 ; D577
        FCC    "PTS/"                   ; D57F

* 첫 추가 마이키 안내 (color_msg_table의 6번). $76AB와 $76C8은 맨 앞의 화면 위치도 읽어 쓴다
cmsg_bonus_first
        FDB    $3C6B                    ; D583          화면 위치
        FCB    $CF                      ; D585          색 속성
        FCC    "1ST@BONUS@AFTER"        ; D586          글자: '1ST BONUS AFTER        PTS'
        FCB    $00,$00,$00,$00,$00,$00,$00,$00 ; D595
        FCC    "PTS?"                   ; D59D

* ---- room_init_tbl: 방 번호별 객체 배치 루틴 (init_room_objects가 읽는다)
room_init_tbl
        FDB    room0_init               ; D5A1          0 교실
        FDB    room1_init               ; D5A3          1 복도 1
        FDB    room2_init               ; D5A5          2 댄스 교실
        FDB    room3_init               ; D5A7          3 복도 2
        FDB    room4_init               ; D5A9          4 사물함실
        FDB    room5_init               ; D5AB          5 식당
        FDB    room6_init               ; D5AD          6 정원
