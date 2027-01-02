* data_flow.asm - $CF59 부터

        SETDP  $29
* ---- dsw_lives_tbl: DSW2 비트 0-1(반전값)별 잔기 수. $6141에서 읽는다
dsw_lives_tbl
        FCB    $03,$04,$05,$07          ; CF59

* ---- dsw_extend_tbl: DSW2 비트 3-4(반전값)별 보너스 설정, 7바이트 x 4. $6162에서 읽는다
* 형식: 반복 여부, 첫 보너스 점수(BCD 3바이트), 그 뒤의 간격(BCD 3바이트). 점수 8자리 중 상위 자리다.
dsw_extend_tbl
        FCB    $01,$00,$02,$00,$00,$05,$00 ; CF5D          20000점, 그 뒤 50000점마다
        FCB    $01,$00,$03,$00,$00,$06,$00 ; CF64          30000점, 그 뒤 60000점마다
        FCB    $00,$00,$03,$00,$00,$00,$00 ; CF6B          30000점에 한 번만
        FCB    $00,$00,$04,$00,$00,$00,$00 ; CF72          40000점에 한 번만

* ---- coin1_rate_tbl: DSW1 하위 4비트(반전값)별 (필요 코인 수, 지급 크레딧). $6128에서 읽는다
coin1_rate_tbl
        FCB    $01,$01                  ; CF79          1코인 1크레딧
        FCB    $01,$02                  ; CF7B
        FCB    $01,$03                  ; CF7D
        FCB    $01,$04                  ; CF7F
        FCB    $01,$05                  ; CF81
        FCB    $01,$06                  ; CF83
        FCB    $01,$07                  ; CF85
        FCB    $02,$01                  ; CF87          2코인 1크레딧
        FCB    $02,$03                  ; CF89
        FCB    $02,$05                  ; CF8B
        FCB    $03,$01                  ; CF8D          3코인 1크레딧
        FCB    $03,$02                  ; CF8F
        FCB    $03,$04                  ; CF91
        FCB    $04,$01                  ; CF93          4코인 1크레딧
        FCB    $04,$03                  ; CF95
        FCB    $01,$FF                  ; CF97          무료 플레이일 때의 값

* ---- coin2_rate_tbl: DSW1 상위 4비트(반전값)별 (필요 코인 수, 지급 크레딧). $6136에서 읽는다
coin2_rate_tbl
        FCB    $01,$01                  ; CF99          1코인 1크레딧
        FCB    $01,$02                  ; CF9B
        FCB    $01,$03                  ; CF9D
        FCB    $01,$04                  ; CF9F
        FCB    $01,$05                  ; CFA1
        FCB    $01,$06                  ; CFA3
        FCB    $01,$07                  ; CFA5
        FCB    $02,$01                  ; CFA7          2코인 1크레딧
        FCB    $02,$03                  ; CFA9
        FCB    $02,$05                  ; CFAB
        FCB    $03,$01                  ; CFAD          3코인 1크레딧
        FCB    $03,$02                  ; CFAF
        FCB    $03,$04                  ; CFB1
        FCB    $04,$01                  ; CFB3          4코인 1크레딧
        FCB    $04,$03                  ; CFB5
        FCB    $FF,$00                  ; CFB7          코인 2 사용 안 함 (255코인에 0크레딧)

* ---- dsw_difficulty_tbl: DSW2 비트 5-6(반전값)별 시작 난이도. $6184에서 읽는다
dsw_difficulty_tbl
        FCB    $00,$04,$06,$0A          ; CFB9

* ---- task_table: 작업 번호별 처리 루틴 17개. task_loop가 부른다
* 7번 항목은 $D42D(메시지 글자의 끝부분)를 가리킨다. 코드가 아니며 작업 7을 요청하는 곳도 찾지 못했다. 쓰지 않는 칸으로 보인다.
task_table
        FDB    task_clear_screen        ; CFBD          0 화면 지우기
        FDB    task_print_msg           ; CFBF          1 메시지 출력
        FDB    task_set_color           ; CFC1          2 글자색
        FDB    task_set_num_color       ; CFC3          3 숫자색
        FDB    task_add_score           ; CFC5          4 점수 더하기
        FDB    task_clear_score         ; CFC7          5 점수 지우기
        FDB    task_show_score          ; CFC9          6 점수 표시
        FDB    task7_invalid            ; CFCB          7 사용하지 않음 (코드 주소가 아님)
        FDB    task_draw_room           ; CFCD          8 방 배경 그리기
        FDB    task_show_lives          ; CFCF          9 남은 잔기 표시 ($0B와 같음)
        FDB    task_show_credit         ; CFD1          $0A 크레딧 표시
        FDB    task_show_lives          ; CFD3          $0B 남은 잔기 표시
        FDB    task_show_step           ; CFD5          $0C STEP(바퀴) 번호 표시
        FDB    task_show_ranking        ; CFD7          $0D 순위표 그리기
        FDB    task_nothing             ; CFD9          $0E 아무 일도 하지 않음 (RTS)
        FDB    task_show_bonus          ; CFDB          $0F 보너스 점수 안내
        FDB    task_calc_aim            ; CFDD          $10 두 점 사이의 속도 계산

* ---- ranking_default: 순위표 초기값, 9바이트 x 5. main_start가 ranking으로 복사한다
* 형식: 이름 3글자(타일 번호 = ASCII - $30), 마친 바퀴 수 2바이트, 점수 BCD 4바이트.
ranking_default
        FCB    $1D,$2C,$1F,$00,$01,$00,$07,$58,$00 ; CFDF          "M.O" 2바퀴째 75800점
        FCB    $23,$2C,$1F,$00,$00,$00,$05,$52,$00 ; CFE8          "S.O" 1바퀴째 55200점
        FCB    $1D,$2C,$1E,$00,$00,$00,$03,$95,$00 ; CFF1          "M.N" 1바퀴째 39500점
        FCB    $23,$2C,$24,$00,$00,$00,$02,$38,$00 ; CFFA          "S.T" 1바퀴째 23800점
        FCB    $1E,$2C,$29,$00,$00,$00,$01,$43,$00 ; D003          "N.Y" 1바퀴째 14300점

* ---- main_state_tbl: main_state 0-2의 처리 루틴. 3(테스트 모드)은 irq_handler가 따로 부른다
main_state_tbl
        FDB    state_init               ; D00C          0 초기화
        FDB    state_attract            ; D00E          1 대기 화면
        FDB    state_game               ; D010          2 게임

* ---- attract_state_tbl: 대기 화면 단계(attract_state)별 루틴. state_attract가 부른다
attract_state_tbl
        FDB    attract_init             ; D012          0 준비
        FDB    attract_title            ; D014          1 타이틀
        FDB    attract_story            ; D016          2 연출 장면
        FDB    attract_demo             ; D018          3 데모 게임
        FDB    attract_ranking          ; D01A          4 순위표

* ---- title_tbl: 타이틀의 세부 단계(game_state)별 루틴. attract_title이 부른다
title_tbl
        FDB    title_clear              ; D01C          0 화면 지우기
        FDB    title_draw               ; D01E          1 그리기
        FDB    title_ask_coin           ; D020          2 코인 안내
        FDB    title_wait               ; D022          3 대기
        FDB    title_push_start         ; D024          4 START 안내 (크레딧이 있을 때)

* ---- title_tasks: 타이틀에서 요청할 작업 (번호, 인자). $FF가 없으므로 바로 뒤의 story_tasks까지 이어서 실행된다
title_tasks
        FCB    $03,$C0                  ; D026          숫자색 $C0
        FCB    $0F,$00                  ; D028          보너스 점수 안내

* ---- story_tasks: 연출 장면($6D2B)과 타이틀이 함께 쓰는 작업 목록
story_tasks
        FCB    $02,$C0                  ; D02A          글자색 $C0
        FCB    $01,$07                  ; D02C          메시지 7 (타일로 된 그림 글자)
        FCB    $01,$0A                  ; D02E          메시지 $0A: 제작사와 연도
        FCB    $03,$C0                  ; D030          숫자색 $C0
        FCB    $0A,$C0                  ; D032          크레딧 표시
        FCB    $FF                      ; D034          목록의 끝

* ---- demo_tbl: 데모 게임의 세부 단계(game_state)별 루틴. 2-6은 game_state_tbl과 같다
demo_tbl
        FDB    demo_clear               ; D035          0 화면 지우기
        FDB    demo_setup               ; D037          1 준비
        FDB    gs_load_room             ; D039          2 방 불러오기
        FDB    gs_place_player          ; D03B          3 주인공 배치
        FDB    gs_play                  ; D03D          4 플레이
        FDB    gs_change_room           ; D03F          5 방 이동
        FDB    gs_caught                ; D041          6 잡힘
        FDB    demo_end                 ; D043          7 데모 끝

* ---- demo_input: 데모의 조이스틱 입력. (입력 비트, 프레임 수) 쌍 62개. demo_setup이 처음을 정하고 read_player_input이 읽는다
* 비트 0-5 = 왼쪽, 오른쪽, 위, 아래, 버튼 1, 버튼 2. 마지막 쌍 뒤의 끝 표시는 없다(그 전에 데모가 끝나는 것으로 보인다).
demo_input
        FCB    $00,$23,$02,$35,$00,$0A,$02,$08 ; D045
        FCB    $00,$08,$02,$08,$00,$07,$02,$09 ; D04D
        FCB    $00,$13,$02,$10,$00,$08,$02,$1D ; D055
        FCB    $00,$01,$08,$10,$00,$3E,$04,$0E ; D05D
        FCB    $02,$18,$00,$01,$04,$28,$00,$01 ; D065
        FCB    $01,$0D,$00,$06,$01,$08,$00,$09 ; D06D
        FCB    $01,$03,$00,$01,$04,$06,$00,$01 ; D075
        FCB    $02,$13,$00,$01,$04,$1C,$00,$01 ; D07D
        FCB    $02,$3E,$00,$1C,$01,$1B,$21,$12 ; D085
        FCB    $01,$1F,$00,$01,$08,$1C,$01,$17 ; D08D
        FCB    $00,$0B,$01,$09,$00,$0F,$01,$0A ; D095
        FCB    $00,$0B,$01,$06,$08,$10,$00,$1D ; D09D
        FCB    $04,$0E,$00,$01,$01,$26,$00,$01 ; D0A5
        FCB    $04,$27,$00,$01,$01,$0E,$00,$0C ; D0AD
        FCB    $01,$0C,$00,$0D,$01,$14,$00,$1A ; D0B5
        FCB    $01,$17,$00,$FF          ; D0BD

* ---- ranking_tbl: 순위표 화면의 세부 단계(game_state)별 루틴. attract_ranking이 부른다
ranking_tbl
        FDB    ranking_clear            ; D0C1          0 화면 지우기
        FDB    ranking_draw             ; D0C3          1 그리기
        FDB    ranking_wait             ; D0C5          2 대기

* ---- logo_sprites: 로고 스프라이트 21항목. place_logo_sprites가 읽는다
* 앞의 12항목은 X, Y, 타일1, 타일2(X + 16에 놓음). 뒤의 9항목($D0F7부터)은 X, Y, 타일, 속성.
logo_sprites
        FCB    $4D,$DB,$60,$61          ; D0C7
        FCB    $4D,$CB,$68,$69          ; D0CB
        FCB    $4D,$BB,$70,$71          ; D0CF
        FCB    $4D,$AB,$78,$79          ; D0D3
        FCB    $6D,$DB,$62,$63          ; D0D7
        FCB    $6D,$CB,$6A,$6B          ; D0DB
        FCB    $6D,$BB,$72,$73          ; D0DF
        FCB    $6D,$AB,$7A,$7B          ; D0E3
        FCB    $8D,$DB,$64,$65          ; D0E7
        FCB    $8D,$CB,$6C,$6D          ; D0EB
        FCB    $8D,$BB,$74,$75          ; D0EF
        FCB    $8D,$AB,$7C,$7D          ; D0F3
        FCB    $AD,$DB,$66,$70          ; D0F7          여기부터 한 개짜리 9항목
        FCB    $AD,$CB,$6E,$70          ; D0FB
        FCB    $AD,$BB,$76,$70          ; D0FF
        FCB    $AD,$AB,$7E,$70          ; D103
        FCB    $BD,$CB,$6F,$70          ; D107
        FCB    $BD,$BB,$77,$70          ; D10B
        FCB    $BD,$AB,$7F,$70          ; D10F
        FCB    $3D,$CB,$57,$70          ; D113
        FCB    $3D,$BB,$5F,$70          ; D117

* ---- logo_last_sprite: 로고의 마지막 스프라이트 (X, Y, 타일, 속성), obj13에 놓는다
logo_last_sprite
        FCB    $85,$9B,$67,$70          ; D11B

* ---- logo_l_tiles: vram_logo_l에 그리는 타일 3 x 5
logo_l_tiles
        FCB    $10,$10,$80              ; D11F
        FCB    $10,$80,$81              ; D122
        FCB    $80,$81,$81              ; D125
        FCB    $81,$81,$81              ; D128
        FCB    $80,$80,$80              ; D12B

* ---- logo_l_colors: 같은 자리의 색 RAM 값 3 x 5 (비트 7 = 상하, 비트 6 = 좌우 뒤집기)
logo_l_colors
        FCB    $C0,$C0,$C0              ; D12E
        FCB    $C0,$C0,$C0              ; D131
        FCB    $C0,$C0,$C0              ; D134
        FCB    $C0,$C0,$C0              ; D137
        FCB    $40,$40,$40              ; D13A

* ---- logo_r_tiles: vram_logo_r에 그리는 타일 3 x 5
logo_r_tiles
        FCB    $80,$80,$80              ; D13D
        FCB    $81,$81,$81              ; D140
        FCB    $80,$81,$81              ; D143
        FCB    $10,$80,$81              ; D146
        FCB    $10,$10,$80              ; D149

* ---- logo_r_colors: 같은 자리의 색 RAM 값 3 x 5
logo_r_colors
        FCB    $C0,$C0,$C0              ; D14C
        FCB    $C0,$C0,$C0              ; D14F
        FCB    $40,$C0,$C0              ; D152
        FCB    $C0,$40,$C0              ; D155
        FCB    $C0,$C0,$40              ; D158

* ---- logo_mid_tiles: vram_logo_mid에 그리는 타일 2 x 5 ($10 = 빈칸)
logo_mid_tiles
        FCB    $A0,$90                  ; D15B
        FCB    $A1,$91                  ; D15D
        FCB    $A2,$92                  ; D15F
        FCB    $A3,$10                  ; D161
        FCB    $A4,$10                  ; D163

* ---- ranking_tasks: 순위표 화면에서 요청할 작업 (번호, 인자). ranking_draw가 쓴다
ranking_tasks
        FCB    $02,$C0                  ; D165          글자색 $C0
        FCB    $01,$0A                  ; D167          메시지 $0A: 제작사와 연도
        FCB    $0D,$00                  ; D169          순위표
        FCB    $03,$C0                  ; D16B          숫자색 $C0
        FCB    $0A,$C0                  ; D16D          크레딧 표시
        FCB    $FF                      ; D16F          목록의 끝

* ---- story_tbl: 연출 장면의 세부 단계(game_state)별 루틴 11개. attract_story가 부른다
story_tbl
        FDB    open_clear               ; D170          0 화면 지우기
        FDB    open_setup               ; D172          1 배치
        FDB    open_walk_in             ; D174
        FDB    open_push                ; D176
        FDB    open_walk_to_chair       ; D178
        FDB    open_heart_rise          ; D17A
        FDB    open_sit                 ; D17C
        FDB    open_walk_right          ; D17E
        FDB    open_shout               ; D180
        FDB    open_heart_rise          ; D182
        FDB    open_finish              ; D184          10 끝내고 다음 대기 화면으로

* ---- game_state_tbl: 게임의 단계(game_state)별 루틴. state_game이 부른다
game_state_tbl
        FDB    gs_new_game              ; D186          0 새 게임
        FDB    gs_turn_start            ; D188          1 차례 시작
        FDB    gs_load_room             ; D18A          2 방 불러오기
        FDB    gs_place_player          ; D18C          3 주인공 배치
        FDB    gs_play                  ; D18E          4 플레이
        FDB    gs_change_room           ; D190          5 방 이동
        FDB    gs_caught                ; D192          6 잡힘
        FDB    gs_turn_end              ; D194          7 게임 오버, 차례 바꾸기

* ---- new_game_tbl: gs_new_game의 sub_state별 루틴
new_game_tbl
        FDB    new_game_init            ; D196
        FDB    new_game_clear           ; D198
        FDB    new_game_wait            ; D19A

* ---- turn_start_tbl: gs_turn_start의 sub_state별 루틴
turn_start_tbl
        FDB    turn_clear               ; D19C
        FDB    turn_set_flip            ; D19E
        FDB    turn_go                  ; D1A0

* ---- load_room_tbl: gs_load_room의 sub_state별 루틴
load_room_tbl
        FDB    room_show_start          ; D1A2          0 START 표시
        FDB    room_wait_music          ; D1A4          1 대기와 음악
        FDB    room_load_objects        ; D1A6          2 객체 배치
        FDB    room_draw                ; D1A8          3 배경
        FDB    room_finish              ; D1AA          4 마무리

* ---- room_start_tasks: 방을 시작할 때 요청할 작업. room_show_start가 쓴다
room_start_tasks
        FCB    $0B,$00                  ; D1AC          남은 잔기
        FCB    $02,$C0                  ; D1AE          글자색 $C0
        FCB    $FF                      ; D1B0          목록의 끝

* ---- room_music_tbl: 방 0-6의 음악 요청 루틴. play_room_music이 부른다. 방 1과 3은 같은 음악이다
room_music_tbl
        FDB    snd_bgm_room0            ; D1B1          방 0: 사운드 2
        FDB    snd_bgm_hall             ; D1B3          방 1: 사운드 9
        FDB    snd_bgm_room2            ; D1B5          방 2: 사운드 $0F
        FDB    snd_bgm_hall             ; D1B7          방 3: 사운드 9
        FDB    snd_bgm_room4            ; D1B9          방 4: 사운드 $0A
        FDB    snd_bgm_room5            ; D1BB          방 5: 사운드 $0B
        FDB    snd_bgm_room6            ; D1BD          방 6: 사운드 $28

* ---- room_draw_tasks: 방 배경을 그릴 때 요청할 작업. room_draw가 쓴다
room_draw_tasks
        FCB    $08,$10                  ; D1BF          방 배경 (인자 $10은 쓰지 않음)
        FCB    $0B,$00                  ; D1C1          남은 잔기
        FCB    $0C,$00                  ; D1C3          STEP 번호
        FCB    $FF                      ; D1C5          목록의 끝

* ---- room_palette_tbl: 방 0-6의 팔레트 뱅크. room_draw가 읽는다. 방 1, 3, 6은 같은 색을 쓴다
room_palette_tbl
        FCB    $00,$01,$02,$01,$04,$05,$01 ; D1C6

* ---- change_room_tbl: gs_change_room의 sub_state별 루틴
change_room_tbl
        FDB    change_begin             ; D1CD          0 정리와 난이도
        FDB    change_enter             ; D1CF          1 방문 기록 또는 마지막 연출
        FDB    change_wait              ; D1D1          2 화면 지우기 대기
        FDB    change_go                ; D1D3          3 새 방으로

* ---- ending_tbl: 방 7 연출의 sub_state2별 루틴. change_enter가 부른다
ending_tbl
        FDB    ending_play              ; D1D5
        FDB    ending_wait              ; D1D7
        FDB    ending_skip              ; D1D9
        FDB    ending_next_lap          ; D1DB

* ---- lap_first_room_tbl: 다음 바퀴의 첫 방. 색인 = (방금 마친 바퀴 번호) & 3. ending_next_lap이 읽는다
lap_first_room_tbl
        FCB    $04,$05,$05,$00          ; D1DD

* ---- caught_tbl: gs_caught의 sub_state별 루틴
caught_tbl
        FDB    caught_anim              ; D1E1          0 잡힌 동작
        FDB    caught_skip              ; D1E3          1 통과
        FDB    caught_lose_life         ; D1E5          2 잔기 줄이기
        FDB    caught_wait              ; D1E7          3 대기

* ---- turn_end_tbl: gs_turn_end의 sub_state별 루틴
turn_end_tbl
        FDB    turn_end_check           ; D1E9          0 잔기 확인
        FDB    rank_clear               ; D1EB          1 화면 지우기
        FDB    rank_check               ; D1ED          2 순위 확인
        FDB    name_entry               ; D1EF          3 이름 입력
        FDB    name_show_result         ; D1F1          4 결과 표시
        FDB    next_turn                ; D1F3          5 다음 차례

* ---- score_labels: 점수 위의 표시 "1P", "HI", "2P" (ASCII, $3F = 끝). 화면 지우기 작업($7015)이 차례로 읽는다
score_labels
        FCB    $31,$50,$3F              ; D1F5          "1P"
        FCB    $48,$49,$3F              ; D1F8          "HI"
        FCB    $32,$50,$3F              ; D1FB          "2P"
