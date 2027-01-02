* data_messages.asm - $D04C 부터

* ---- plain_msg_table: 작업 1(task_print_msg)이 쓰는 메시지 14개의 포인터
* 메시지 형식: 화면 위치 2바이트, 글자들. 글자 - $30이 타일 번호이고 $40은 빈칸, 0은 건너뛰기, $2F는 새 위치, $3F는 끝.
* 대문자는 ASCII와 같다. 색은 메시지에 없고 작업 2로 정한 text_color를 쓴다.
plain_msg_table
        FDB    msg_player_one           ; D04C
        FDB    msg_player_two           ; D04E
        FDB    msg_game_over            ; D050
        FDB    msg_press_start          ; D052
        FDB    msg_one_only             ; D054
        FDB    msg_one_or_two           ; D056
        FDB    msg_deposit_coin         ; D058
        FDB    msg_open_logo            ; D05A
        FDB    msg_ram_check            ; D05C
        FDB    msg_rom_check5           ; D05E
        FDB    msg_copyright            ; D060
        FDB    msg_start                ; D062
        FDB    msg_rom_check3           ; D064
        FDB    msg_all_star             ; D066
msg_player_one
        FDB    $3D70                    ; D068          화면 위치
        FCC    "PLAYER@ONE?"            ; D06A          글자: 'PLAYER ONE'
msg_player_two
        FDB    $3D70                    ; D075          화면 위치
        FCC    "PLAYER@TWO?"            ; D077          글자: 'PLAYER TWO'
msg_game_over
        FDB    $3D72                    ; D082          화면 위치
        FCC    "GAME@@OVER?"            ; D084          글자: 'GAME  OVER'
msg_press_start
        FDB    $3D71                    ; D08F          화면 위치
        FCC    "PRESS@START?"           ; D091          글자: 'PRESS START'
msg_one_only
        FDB    $3D2F                    ; D09D          화면 위치
        FCC    "ONE@PLAYER@ONLY?"       ; D09F          글자: 'ONE PLAYER ONLY'
msg_one_or_two
        FDB    $3D0F                    ; D0AF          화면 위치
        FCC    "ONE@OR@TWO@PLAYERS?"    ; D0B1          글자: 'ONE OR TWO PLAYERS'
msg_deposit_coin
        FDB    $3D0E                    ; D0C4          화면 위치
        FCC    "PLEASE@DEPOSIT@COIN?"   ; D0C6          글자: 'PLEASE DEPOSIT COIN'

* 오프닝에서 쓰는 두 줄짜리 그림 글자 (타일 $56, $57, $84와 $66-$6D). 글자 모양은 미확인
msg_open_logo
        FDB    $3D85                    ; D0DA          화면 위치
        FCB    $86,$87                  ; D0DC          글자: '··    ·'
        FCC    "@@@@"                   ; D0DE
        FCB    $B4                      ; D0E2
        FCC    "/"                      ; D0E3
        FDB    $3D84                    ; D0E4          화면 위치
        FCB    $96,$97,$98,$99,$9A,$9B,$9C,$9D ; D0E6          글자: '········'
        FCC    "?"                      ; D0EE
msg_ram_check
        FDB    $3D76                    ; D0EF          화면 위치
        FCC    "RAM@CHECK/"             ; D0F1          글자: 'RAM CHECK'
        FDB    $3D94                    ; D0FB          화면 위치
        FCC    "RAM1@OK/"               ; D0FD          글자: 'RAM1 OK'
        FDB    $3D92                    ; D105          화면 위치
        FCC    "RAM2@OK?"               ; D107          글자: 'RAM2 OK'
msg_rom_check5
        FDB    $3D76                    ; D10F          화면 위치
        FCC    "ROM@CHECK/"             ; D111          글자: 'ROM CHECK'
        FDB    $3D94                    ; D11B          화면 위치
        FCC    "11C@@OK/"               ; D11D          글자: '11C  OK'
        FDB    $3D92                    ; D125          화면 위치
        FCC    "11D@@OK/"               ; D127          글자: '11D  OK'
        FDB    $3D90                    ; D12F          화면 위치
        FCC    "12A@@OK/"               ; D131          글자: '12A  OK'
        FDB    $3D8E                    ; D139          화면 위치
        FCC    "12C@@OK/"               ; D13B          글자: '12C  OK'
        FDB    $3D8C                    ; D143          화면 위치
        FCC    "12D@@OK?"               ; D145          글자: '12D  OK'

* 저작권 표시. ':'의 타일 $0A는 (C) 기호로 보인다. "KONAMI" 부분은 $6086과 $92D2가 직접 읽어 복제 방지 검사에 쓴다.
msg_copyright
        FDB    $3D22                    ; D14D          화면 위치
        FCC    ":@KONAMI@1984?"         ; D14F          글자: ': KONAMI 1984'
msg_start
        FDB    $3DB2                    ; D15D          화면 위치
        FCC    "START?"                 ; D15F          글자: 'START'

* ROM 세 개(11C, 12A, 12D)만 표시하는 판. $D10F에는 다섯 개가 있다
msg_rom_check3
        FDB    $3D76                    ; D165          화면 위치
        FCC    "ROM@CHECK/"             ; D167          글자: 'ROM CHECK'
        FDB    $3D94                    ; D171          화면 위치
        FCC    "11C@@OK/"               ; D173          글자: '11C  OK'
        FDB    $3D92                    ; D17B          화면 위치
        FCC    "12A@@OK/"               ; D17D          글자: '12A  OK'
        FDB    $3D90                    ; D185          화면 위치
        FCC    "12D@@OK?"               ; D187          글자: '12D  OK'

* "-AN ALL-STAR CAST"로 보이는 문구. 번호 $0D로 요청하는 곳을 찾지 못했다. mikie에는 없다
msg_all_star
        FDB    $3D16                    ; D18F          화면 위치
        FCC    "AN@ALL[STAR@CAST?"      ; D191          글자: 'AN ALL·STAR CAST'

* ---- score_ptrs: 작업 4의 점수값 포인터 12개. 각각 4바이트 BCD 값의 끝 바로 뒤를 가리킨다
* 0번만 RAM($29F4-$29F7의 값)이고, 나머지는 바로 아래 표의 값이다.
score_ptrs
        FDB    msg_score_ram            ; D1A2          0: RAM에 만들어 둔 점수
        FDB    score_200_end            ; D1A4          1: 200점
        FDB    score_400_end            ; D1A6          2: 400점
        FDB    score_600_end            ; D1A8          3: 600점
        FDB    score_800_end            ; D1AA          4: 800점
        FDB    score_1000_end           ; D1AC          5: 1000점
        FDB    score_1200_end           ; D1AE          6: 1200점
        FDB    score_1500_end           ; D1B0          7: 1500점
        FDB    score_5000_end           ; D1B2          8: 5000점
        FDB    score_2000_end           ; D1B4          9: 2000점
        FDB    score_3000_end           ; D1B6          $0A: 3000점
        FDB    clear_score_tbl          ; D1B8          $0B: 100점

* ---- score_values: 더할 점수, BCD 4바이트씩 11개
score_values
        FCB    $00,$00,$02,$00          ; D1BA          200점
score_200_end
        FCB    $00,$00,$04,$00          ; D1BE          400점
score_400_end
        FCB    $00,$00,$06,$00          ; D1C2          600점
score_600_end
        FCB    $00,$00,$08,$00          ; D1C6          800점
score_800_end
        FCB    $00,$00,$10,$00          ; D1CA          1000점
score_1000_end
        FCB    $00,$00,$12,$00          ; D1CE          1200점
score_1200_end
        FCB    $00,$00,$15,$00          ; D1D2          1500점
score_1500_end
        FCB    $00,$00,$50,$00          ; D1D6          5000점
score_5000_end
        FCB    $00,$00,$20,$00          ; D1DA          2000점
score_2000_end
        FCB    $00,$00,$30,$00          ; D1DE          3000점
score_3000_end
        FCB    $00,$00,$01,$00          ; D1E2          100점

* ---- clear_score_tbl: 작업 5의 인자(0-3)별 루틴
clear_score_tbl
        FDB    clear_all_scores         ; D1E6          0: 모두
        FDB    clear_score_1p           ; D1E8          1: 1P
        FDB    clear_score_2p           ; D1EA          2: 2P
        FDB    clear_hiscore            ; D1EC          3: 최고 점수

* ---- pow2_bcd: 2의 거듭제곱(1-32768)을 BCD 3바이트로 적은 표. add_bit_value가 비트 번호로 찾는다
pow2_bcd
        FCB    $00,$00,$01              ; D1EE          1
        FCB    $00,$00,$02              ; D1F1          2
        FCB    $00,$00,$04              ; D1F4          4
        FCB    $00,$00,$08              ; D1F7          8
        FCB    $00,$00,$16              ; D1FA          16
        FCB    $00,$00,$32              ; D1FD          32
        FCB    $00,$00,$64              ; D200          64
        FCB    $00,$01,$28              ; D203          128
        FCB    $00,$02,$56              ; D206          256
        FCB    $00,$05,$12              ; D209          512
        FCB    $00,$10,$24              ; D20C          1024
        FCB    $00,$20,$48              ; D20F          2048
        FCB    $00,$40,$96              ; D212          4096
        FCB    $00,$81,$92              ; D215          8192
        FCB    $01,$63,$84              ; D218          16384
        FCB    $03,$27,$68              ; D21B          32768

* ---- color_msg_table: task_print_color_msg가 쓰는 색 있는 메시지 18개의 포인터
* 형식은 plain_msg_table과 같지만 화면 위치마다 색 속성 1바이트가 따라온다. $0A-$10은 방 번호 0-6의 이름, $11은 부제이다.
* 3번은 순위 머리글(1번)의 셋째 줄 "3RD"부터를 가리킨다(쓰는 곳은 찾지 못함).
color_msg_table
        FDB    cmsg_credit              ; D21E
        FDB    cmsg_rank_labels         ; D220
        FDB    cmsg_step                ; D222
        FDB    cmsg_rank_from3          ; D224
        FDB    cmsg_free_play           ; D226
        FDB    cmsg_ranking             ; D228
        FDB    cmsg_bonus_first         ; D22A
        FDB    cmsg_bonus_every         ; D22C
        FDB    cmsg_perfect             ; D22E
        FDB    cmsg_bonus               ; D230
        FDB    cmsg_room0               ; D232
        FDB    cmsg_room1               ; D234
        FDB    cmsg_room2               ; D236
        FDB    cmsg_room3               ; D238
        FDB    cmsg_room4               ; D23A
        FDB    cmsg_room5               ; D23C
        FDB    cmsg_room6               ; D23E
        FDB    cmsg_subtitle            ; D240
cmsg_credit
        FDB    $3E60                    ; D242          화면 위치
        FCB    $C1                      ; D244          색 속성
        FCC    "CREDIT?"                ; D245          글자: 'CREDIT'

* 순위 화면의 등수 다섯 줄과 "RANK NAME STEP SCORE"
cmsg_rank_labels
        FDB    $3CED                    ; D24C          화면 위치
        FCB    $C7                      ; D24E          색 속성
        FCC    "1ST/"                   ; D24F          글자: '1ST'
        FDB    $3CEB                    ; D253          화면 위치
        FCB    $CD                      ; D255          색 속성
        FCC    "2ND/"                   ; D256          글자: '2ND'
cmsg_rank_from3
        FDB    $3CE9                    ; D25A          화면 위치
        FCB    $CA                      ; D25C          색 속성
        FCC    "3RD/"                   ; D25D          글자: '3RD'
        FDB    $3CE7                    ; D261          화면 위치
        FCB    $C8                      ; D263          색 속성
        FCC    "4TH/"                   ; D264          글자: '4TH'
        FDB    $3CE5                    ; D268          화면 위치
        FCB    $C4                      ; D26A          색 속성
        FCC    "5TH/"                   ; D26B          글자: '5TH'
        FDB    $3CCF                    ; D26F          화면 위치
        FCB    $C6                      ; D271          색 속성
        FCC    "RANK@NAME@@STEP@@SCORE@?" ; D272          글자: 'RANK NAME  STEP  SCORE '
cmsg_step
        FDB    $3EDE                    ; D28A          화면 위치
        FCB    $CF                      ; D28C          색 속성
        FCC    "STEP?"                  ; D28D          글자: 'STEP'
task7_invalid
        FCB    $3F                      ; D292

* 작업 표($CE6B)의 7번이 이 메시지 바로 앞 바이트($D292)를 가리킨다. 명령이 아니므로 작업 7은 쓸 수 없는 빈 번호로 보인다
cmsg_free_play
        FDB    $3E80                    ; D293          화면 위치
        FCB    $C1                      ; D295          색 속성
        FCC    "FREE@PLAY?"             ; D296          글자: 'FREE PLAY'
cmsg_ranking
        FDB    $3D51                    ; D2A0          화면 위치
        FCB    $CF                      ; D2A2          색 속성
        FCC    "SCORE@@RANKING?"        ; D2A3          글자: 'SCORE  RANKING'
cmsg_perfect
        FDB    $3D75                    ; D2B2          화면 위치
        FCB    $02                      ; D2B4          색 속성
        FCC    "PERFECT/"               ; D2B5          글자: 'PERFECT'
        FDB    $3D33                    ; D2BD          화면 위치
        FCB    $C4                      ; D2BF          색 속성
        FCC    "BONUS@@@@@@@@PTS?"      ; D2C0          글자: 'BONUS        PTS'
cmsg_bonus
        FDB    $3D73                    ; D2D1          화면 위치
        FCB    $C2                      ; D2D3          색 속성
        FCC    "BONUS?"                 ; D2D4          글자: 'BONUS'

* 방 이름. mikie와 다른 것은 2번 GYM(DANCE STUDIO), 5번 CANTEEN(RESTAURANT), 6번 SCHOOL YARD(GARDEN)이다
cmsg_room0
        FDB    $3EFD                    ; D2DA          화면 위치
        FCB    $CF                      ; D2DC          색 속성
        FCC    "CLASS[/"                ; D2DD          글자: 'CLASS·'
        FDB    $3F3C                    ; D2E4          화면 위치
        FCB    $CF                      ; D2E6          색 속성
        FCC    "ROOM?"                  ; D2E7          글자: 'ROOM'
cmsg_room1
        FDB    $3EFD                    ; D2EC          화면 위치
        FCB    $CF                      ; D2EE          색 속성
        FCC    "HALL[/"                 ; D2EF          글자: 'HALL·'
        FDB    $3F3C                    ; D2F5          화면 위치
        FCB    $CF                      ; D2F7          색 속성
        FCC    "WAY@1?"                 ; D2F8          글자: 'WAY 1'
cmsg_room2
        FDB    $3EFD                    ; D2FE          화면 위치
        FCB    $CF                      ; D300          색 속성
        FCC    "GYM?"                   ; D301          글자: 'GYM'
cmsg_room3
        FDB    $3EFD                    ; D305          화면 위치
        FCB    $CF                      ; D307          색 속성
        FCC    "HALL[/"                 ; D308          글자: 'HALL·'
        FDB    $3F3C                    ; D30E          화면 위치
        FCB    $CF                      ; D310          색 속성
        FCC    "WAY@2?"                 ; D311          글자: 'WAY 2'
cmsg_room4
        FDB    $3EFD                    ; D317          화면 위치
        FCB    $CF                      ; D319          색 속성
        FCC    "LOCKER[/"               ; D31A          글자: 'LOCKER·'
        FDB    $3F3C                    ; D322          화면 위치
        FCB    $CF                      ; D324          색 속성
        FCC    "ROOM?"                  ; D325          글자: 'ROOM'
cmsg_room5
        FDB    $3EFD                    ; D32A          화면 위치
        FCB    $CF                      ; D32C          색 속성
        FCC    "CANTEEN?"               ; D32D          글자: 'CANTEEN'
cmsg_room6
        FDB    $3EFD                    ; D335          화면 위치
        FCB    $CF                      ; D337          색 속성
        FCC    "SCHOOL[/"               ; D338          글자: 'SCHOOL·'
        FDB    $3F3C                    ; D340          화면 위치
        FCB    $CF                      ; D342          색 속성
        FCC    "YARD?"                  ; D343          글자: 'YARD'

* 타이틀과 순위표에 나오는 부제
cmsg_subtitle
        FDB    $3CDE                    ; D348          화면 위치
        FCB    $CF                      ; D34A          색 속성
        FCC    "HIGHSCHOOL@GRAFFITI/"   ; D34B          글자: 'HIGHSCHOOL GRAFFITI'
        FDB    $3D33                    ; D35F          화면 위치
        FCB    $CF                      ; D361          색 속성
        FCC    "[[[[MIKIE[[[[?"         ; D362          글자: '····MIKIE····'

* ---- blk_frame_sides: draw_block_pair의 블록 설명. 아래 다섯 개가 같은 형식이다
* 세로 칸 수, 글자 열 수, 왼쪽 증분, 오른쪽 증분(부호 있음), 왼쪽 시작 VRAM(2), 오른쪽 시작 VRAM(2)
* 증분은 한 열을 쓴 뒤 다음 열 처음으로 가는 값이다: 왼쪽은 $20 - 세로 칸 수, 오른쪽은 -$20 - 세로 칸 수.
blk_frame_sides
        FCB    $1C,$04,$04,$C4,$3C,$40,$3F,$A0 ; D370          바깥 틀: 양쪽 끝 4열씩, 세로 28칸

* 바깥 틀의 위쪽: 그 안쪽 4열의 위 6칸
blk_frame_top
        FCB    $06,$04,$1A,$DA,$3C,$D6,$3F,$36 ; D378          세로 6칸 x 4열

* 방 안쪽의 옆부분: 틀 위쪽 바로 아래의 22칸
blk_inside_sides
        FCB    $16,$04,$0A,$CA,$3C,$C0,$3F,$20 ; D380          세로 22칸 x 4열

* 방 안쪽의 가운데: 양쪽 6열씩, 세로 28칸
blk_inside_mid
        FCB    $1C,$06,$04,$C4,$3D,$40,$3E,$A0 ; D388          세로 28칸 x 6열

* 복도: 왼쪽과 오른쪽이 같은 자리라서 화면 전체를 그대로 한 번 그리는 셈이다
blk_hallway
        FCB    $1C,$1C,$04,$04,$3C,$40,$3C,$40 ; D390          세로 28칸 x 28열

* ---- class_board_tiles: 교실 앞쪽 판에 얹는 그림, 세로 2칸 x 6열 ($7436가 읽는다)
class_board_tiles
        FCB    $F9,$A8                  ; D398
        FCB    $BA,$A9                  ; D39A
        FCB    $BC,$E7                  ; D39C
        FCB    $BE,$E8                  ; D39E
        FCB    $CA,$F7                  ; D3A0
        FCB    $DA,$60                  ; D3A2

* ---- locker_item_first: 사물함실 물건의 타일 2x2. 처음 방문
locker_item_first
        FCB    $59,$39                  ; D3A4          왼쪽 열 (아래, 위)
        FCB    $59,$3A                  ; D3A6          오른쪽 열

* 두 번째 방문부터 (좌우 대칭)
locker_item_later
        FCB    $59,$5A                  ; D3A8
        FCB    $59,$5A                  ; D3AA

* 사물함실 물건의 색 2x2. 처음 방문
locker_color_first
        FCB    $C0,$C0                  ; D3AC
        FCB    $40,$C0                  ; D3AE          아래 칸만 뒤집는다

* 두 번째 방문부터. 오른쪽 열은 왼쪽 열을 뒤집은 것
locker_color_later
        FCB    $C0,$C0                  ; D3B0
        FCB    $40,$40                  ; D3B2

* ---- diner_item_first: 식당 물건의 타일 2x2. 처음 방문
diner_item_first
        FCB    $3C,$4C                  ; D3B4
        FCB    $3C,$4C                  ; D3B6

* 두 번째 방문부터
diner_item_later
        FCB    $3C,$3B                  ; D3B8
        FCB    $3C,$3B                  ; D3BA

* 식당 물건의 색 2x2. 오른쪽 열은 왼쪽 열을 뒤집은 것
diner_item_colors
        FCB    $C0,$C0                  ; D3BC
        FCB    $40,$40                  ; D3BE

* ---- room_data_ptrs: 방 번호별 안쪽 타일 데이터의 주소 ($7404, $7529)
room_data_ptrs
        FDB    room0_tiles              ; D3C0          0 교실
        FDB    room1_tiles              ; D3C2          1 복도 1
        FDB    room2_tiles              ; D3C4          2 체육관
        FDB    room3_tiles              ; D3C6          3 복도 2
        FDB    room4_tiles              ; D3C8          4 사물함실
        FDB    room5_tiles              ; D3CA          5 식당
        FDB    room6_tiles              ; D3CC          6 교정

* ---- rank_rows: 순위표 다섯 줄. 순위 항목 주소(2), 이름을 쓸 화면 위치(2), 색(1)
rank_rows
        FCB    $2A,$00,$3D,$8D,$C7      ; D3CE          1등: $2A00
        FCB    $2A,$09,$3D,$8B,$CD      ; D3D3          2등: $2A09
        FCB    $2A,$12,$3D,$89,$CA      ; D3D8          3등: $2A12
        FCB    $2A,$1B,$3D,$87,$C8      ; D3DD          4등: $2A1B
        FCB    $2A,$24,$3D,$85,$C4      ; D3E2          5등: $2A24

* 추가 마이키 안내 (color_msg_table의 7번). $2F로 끝나서 아래 6번까지 이어서 표시된다
* 글자 0이 이어지는 여덟 칸은 숫자 자리다. $76CA는 맨 앞의 화면 위치도 읽어 쓴다.
cmsg_bonus_every
        FDB    $3C68                    ; D3E7          화면 위치
        FCB    $C8                      ; D3E9          색 속성
        FCC    "AND@BONUS@EVERY"        ; D3EA          글자: 'AND BONUS EVERY        PTS'
        FCB    $00,$00,$00,$00,$00,$00,$00,$00 ; D3F9
        FCC    "PTS/"                   ; D401

* 첫 추가 마이키 안내 (color_msg_table의 6번). $7696와 $76B3은 맨 앞의 화면 위치도 읽어 쓴다
cmsg_bonus_first
        FDB    $3C6B                    ; D405          화면 위치
        FCB    $CF                      ; D407          색 속성
        FCC    "1ST@BONUS@AFTER"        ; D408          글자: '1ST BONUS AFTER        PTS'
        FCB    $00,$00,$00,$00,$00,$00,$00,$00 ; D417
        FCC    "PTS?"                   ; D41F

* ---- room_init_tbl: 방 번호별 객체 배치 루틴 (init_room_objects가 읽는다)
room_init_tbl
        FDB    room0_init               ; D423          0 교실
        FDB    room1_init               ; D425          1 복도 1
        FDB    room2_init               ; D427          2 체육관
        FDB    room3_init               ; D429          3 복도 2
        FDB    room4_init               ; D42B          4 사물함실
        FDB    room5_init               ; D42D          5 식당
        FDB    room6_init               ; D42F          6 교정
