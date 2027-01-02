* data_flow.asm - $CE07 부터

        SETDP  $29
* ---- dsw_lives_tbl: DSW2 비트 0-1(반전값)별 잔기 수. $6141에서 읽는다
dsw_lives_tbl
        FCB    $03,$04,$05,$07          ; CE07

* ---- dsw_extend_tbl: DSW2 비트 3-4(반전값)별 보너스 설정, 7바이트 x 4. $6162에서 읽는다
* 형식: 반복 여부, 첫 보너스 점수(BCD 3바이트), 그 뒤의 간격(BCD 3바이트). 점수 8자리 중 상위 자리다.
dsw_extend_tbl
        FCB    $01,$00,$02,$00,$00,$05,$00 ; CE0B          20000점, 그 뒤 50000점마다
        FCB    $01,$00,$03,$00,$00,$06,$00 ; CE12          30000점, 그 뒤 60000점마다
        FCB    $00,$00,$03,$00,$00,$00,$00 ; CE19          30000점에 한 번만
        FCB    $00,$00,$04,$00,$00,$00,$00 ; CE20          40000점에 한 번만

* ---- coin1_rate_tbl: DSW1 하위 4비트(반전값)별 (필요 코인 수, 지급 크레딧). $6128에서 읽는다
coin1_rate_tbl
        FCB    $01,$01                  ; CE27          1코인 1크레딧
        FCB    $01,$02                  ; CE29
        FCB    $01,$03                  ; CE2B
        FCB    $01,$04                  ; CE2D
        FCB    $01,$05                  ; CE2F
        FCB    $01,$06                  ; CE31
        FCB    $01,$07                  ; CE33
        FCB    $02,$01                  ; CE35          2코인 1크레딧
        FCB    $02,$03                  ; CE37
        FCB    $02,$05                  ; CE39
        FCB    $03,$01                  ; CE3B          3코인 1크레딧
        FCB    $03,$02                  ; CE3D
        FCB    $03,$04                  ; CE3F
        FCB    $04,$01                  ; CE41          4코인 1크레딧
        FCB    $04,$03                  ; CE43
        FCB    $01,$FF                  ; CE45          무료 플레이일 때의 값

* ---- coin2_rate_tbl: DSW1 상위 4비트(반전값)별 (필요 코인 수, 지급 크레딧). $6136에서 읽는다
coin2_rate_tbl
        FCB    $01,$01                  ; CE47          1코인 1크레딧
        FCB    $01,$02                  ; CE49
        FCB    $01,$03                  ; CE4B
        FCB    $01,$04                  ; CE4D
        FCB    $01,$05                  ; CE4F
        FCB    $01,$06                  ; CE51
        FCB    $01,$07                  ; CE53
        FCB    $02,$01                  ; CE55          2코인 1크레딧
        FCB    $02,$03                  ; CE57
        FCB    $02,$05                  ; CE59
        FCB    $03,$01                  ; CE5B          3코인 1크레딧
        FCB    $03,$02                  ; CE5D
        FCB    $03,$04                  ; CE5F
        FCB    $04,$01                  ; CE61          4코인 1크레딧
        FCB    $04,$03                  ; CE63
        FCB    $FF,$00                  ; CE65          코인 2 사용 안 함 (255코인에 0크레딧)

* ---- dsw_difficulty_tbl: DSW2 비트 5-6(반전값)별 시작 난이도. $6184에서 읽는다
dsw_difficulty_tbl
        FCB    $00,$04,$06,$0A          ; CE67

* ---- task_table: 작업 번호별 처리 루틴 17개. task_loop가 부른다
* 7번 항목은 $D292(메시지 글자의 끝부분)를 가리킨다. 코드가 아니며 작업 7을 요청하는 곳도 찾지 못했다. 쓰지 않는 칸으로 보인다.
task_table
        FDB    task_clear_screen        ; CE6B          0 화면 지우기
        FDB    task_print_msg           ; CE6D          1 메시지 출력
        FDB    task_set_color           ; CE6F          2 글자색
        FDB    task_set_num_color       ; CE71          3 숫자색
        FDB    task_add_score           ; CE73          4 점수 더하기
        FDB    task_clear_score         ; CE75          5 점수 지우기
        FDB    task_show_score          ; CE77          6 점수 표시
        FDB    task7_invalid            ; CE79          7 사용하지 않음 (코드 주소가 아님)
        FDB    task_draw_room           ; CE7B          8 방 배경 그리기
        FDB    task_show_lives          ; CE7D          9 남은 잔기 표시 ($0B와 같음)
        FDB    task_show_credit         ; CE7F          $0A 크레딧 표시
        FDB    task_show_lives          ; CE81          $0B 남은 잔기 표시
        FDB    task_show_step           ; CE83          $0C STEP(바퀴) 번호 표시
        FDB    task_show_ranking        ; CE85          $0D 순위표 그리기
        FDB    task_nothing             ; CE87          $0E 아무 일도 하지 않음 (RTS)
        FDB    task_show_bonus          ; CE89          $0F 보너스 점수 안내
        FDB    task_calc_aim            ; CE8B          $10 두 점 사이의 속도 계산

* ---- ranking_default: 순위표 초기값, 9바이트 x 5. main_start가 ranking으로 복사한다
* 형식: 이름 3글자(타일 번호 = ASCII - $30), 마친 바퀴 수 2바이트, 점수 BCD 4바이트.
ranking_default
        FCB    $1D,$2C,$1F,$00,$01,$00,$07,$58,$00 ; CE8D          "M.O" 2바퀴째 75800점
        FCB    $23,$2C,$1F,$00,$00,$00,$05,$52,$00 ; CE96          "S.O" 1바퀴째 55200점
        FCB    $1D,$2C,$1E,$00,$00,$00,$03,$95,$00 ; CE9F          "M.N" 1바퀴째 39500점
        FCB    $23,$2C,$24,$00,$00,$00,$02,$38,$00 ; CEA8          "S.T" 1바퀴째 23800점
        FCB    $1E,$2C,$29,$00,$00,$00,$01,$43,$00 ; CEB1          "N.Y" 1바퀴째 14300점

* ---- main_state_tbl: main_state 0-2의 처리 루틴. 3(테스트 모드)은 irq_handler가 따로 부른다
main_state_tbl
        FDB    state_init               ; CEBA          0 초기화
        FDB    state_attract            ; CEBC          1 대기 화면
        FDB    state_game               ; CEBE          2 게임

* ---- attract_state_tbl: 대기 화면 단계(attract_state)별 루틴. state_attract가 부른다
attract_state_tbl
        FDB    attract_init             ; CEC0          0 준비
        FDB    attract_title            ; CEC2          1 타이틀
        FDB    attract_story            ; CEC4          2 연출 장면
        FDB    attract_demo             ; CEC6          3 데모 게임
        FDB    attract_ranking          ; CEC8          4 순위표

* ---- title_tbl: 타이틀의 세부 단계(game_state)별 루틴. attract_title이 부른다
title_tbl
        FDB    title_clear              ; CECA          0 화면 지우기
        FDB    title_draw               ; CECC          1 그리기
        FDB    title_ask_coin           ; CECE          2 코인 안내
        FDB    title_wait               ; CED0          3 대기
        FDB    title_push_start         ; CED2          4 START 안내 (크레딧이 있을 때)

* ---- title_tasks: 타이틀에서 요청할 작업 (번호, 인자). $FF가 없으므로 바로 뒤의 story_tasks까지 이어서 실행된다
title_tasks
        FCB    $03,$C0                  ; CED4          숫자색 $C0
        FCB    $0F,$00                  ; CED6          보너스 점수 안내

* ---- story_tasks: 연출 장면($6D16)과 타이틀이 함께 쓰는 작업 목록
story_tasks
        FCB    $02,$C0                  ; CED8          글자색 $C0
        FCB    $01,$07                  ; CEDA          메시지 7 (타일로 된 그림 글자)
        FCB    $01,$0A                  ; CEDC          메시지 $0A: 제작사와 연도
        FCB    $03,$C0                  ; CEDE          숫자색 $C0
        FCB    $0A,$C0                  ; CEE0          크레딧 표시
        FCB    $FF                      ; CEE2          목록의 끝

* ---- demo_tbl: 데모 게임의 세부 단계(game_state)별 루틴. 2-6은 game_state_tbl과 같다
demo_tbl
        FDB    demo_clear               ; CEE3          0 화면 지우기
        FDB    demo_setup               ; CEE5          1 준비
        FDB    gs_load_room             ; CEE7          2 방 불러오기
        FDB    gs_place_player          ; CEE9          3 주인공 배치
        FDB    gs_play                  ; CEEB          4 플레이
        FDB    gs_change_room           ; CEED          5 방 이동
        FDB    gs_caught                ; CEEF          6 잡힘
        FDB    demo_end                 ; CEF1          7 데모 끝

* ---- demo_input: 데모의 조이스틱 입력. (입력 비트, 프레임 수) 쌍 34개. demo_setup이 처음을 정하고 read_player_input이 읽는다
* 비트 0-5 = 왼쪽, 오른쪽, 위, 아래, 버튼 1, 버튼 2. 마지막 쌍 뒤의 끝 표시는 없다(그 전에 데모가 끝나는 것으로 보인다).
demo_input
        FCB    $00,$28,$02,$36,$00,$07,$02,$09 ; CEF3
        FCB    $00,$08,$02,$07,$00,$05,$02,$07 ; CEFB
        FCB    $00,$05,$02,$07,$00,$06,$02,$17 ; CF03
        FCB    $00,$01,$08,$12,$00,$32,$04,$10 ; CF0B
        FCB    $02,$31,$00,$0E,$02,$09,$00,$0D ; CF13
        FCB    $02,$08,$00,$08,$02,$08,$00,$08 ; CF1B
        FCB    $02,$09,$00,$0A,$02,$0B,$00,$03 ; CF23
        FCB    $01,$09,$08,$17,$00,$01,$02,$32 ; CF2B
        FCB    $00,$03,$01,$FF          ; CF33

* ---- ranking_tbl: 순위표 화면의 세부 단계(game_state)별 루틴. attract_ranking이 부른다
ranking_tbl
        FDB    ranking_clear            ; CF37          0 화면 지우기
        FDB    ranking_draw             ; CF39          1 그리기
        FDB    ranking_wait             ; CF3B          2 대기

* ---- logo_sprites: 로고 스프라이트 21항목. place_logo_sprites가 읽는다
* 앞의 12항목은 X, Y, 타일1, 타일2(X + 16에 놓음). 뒤의 9항목($CF6D부터)은 X, Y, 타일, 속성.
logo_sprites
        FCB    $50,$DB,$60,$61          ; CF3D
        FCB    $50,$CB,$68,$69          ; CF41
        FCB    $50,$BB,$70,$71          ; CF45
        FCB    $50,$AB,$78,$79          ; CF49
        FCB    $70,$DB,$62,$63          ; CF4D
        FCB    $70,$CB,$6A,$6B          ; CF51
        FCB    $70,$BB,$72,$73          ; CF55
        FCB    $70,$AB,$7A,$7B          ; CF59
        FCB    $90,$DB,$64,$65          ; CF5D
        FCB    $90,$CB,$6C,$6D          ; CF61
        FCB    $90,$BB,$74,$75          ; CF65
        FCB    $90,$AB,$7C,$7D          ; CF69
        FCB    $B0,$DB,$66,$70          ; CF6D          여기부터 한 개짜리 9항목
        FCB    $B0,$CB,$6E,$70          ; CF71
        FCB    $B0,$BB,$76,$70          ; CF75
        FCB    $B0,$AB,$7E,$70          ; CF79
        FCB    $C0,$CB,$6F,$70          ; CF7D
        FCB    $C0,$BB,$77,$70          ; CF81
        FCB    $C0,$AB,$7F,$70          ; CF85
        FCB    $40,$CB,$57,$70          ; CF89
        FCB    $40,$BB,$5F,$70          ; CF8D

* ---- logo_last_sprite: 로고의 마지막 스프라이트 (X, Y, 타일, 속성), obj13에 놓는다
logo_last_sprite
        FCB    $88,$9B,$67,$70          ; CF91

* ---- logo_l_tiles: vram_logo_l에 그리는 타일 3 x 5
logo_l_tiles
        FCB    $10,$10,$80              ; CF95
        FCB    $10,$90,$81              ; CF98
        FCB    $A0,$91,$81              ; CF9B
        FCB    $A1,$91,$81              ; CF9E
        FCB    $A2,$92,$82              ; CFA1

* ---- logo_r_tiles: vram_logo_r에 그리는 타일 3 x 5
logo_r_tiles
        FCB    $A3,$90,$80              ; CFA4
        FCB    $A1,$91,$81              ; CFA7
        FCB    $A4,$91,$81              ; CFAA
        FCB    $10,$93,$81              ; CFAD          색은 따로 쓰지 않는다 (mikie는 색 표도 있다)
        FCB    $10,$10,$83              ; CFB0

* ---- ranking_tasks: 순위표 화면에서 요청할 작업 (번호, 인자). ranking_draw가 쓴다
ranking_tasks
        FCB    $02,$C0                  ; CFB3          글자색 $C0
        FCB    $01,$0A                  ; CFB5          메시지 $0A: 제작사와 연도
        FCB    $0D,$00                  ; CFB7          순위표
        FCB    $03,$C0                  ; CFB9          숫자색 $C0
        FCB    $0A,$C0                  ; CFBB          크레딧 표시
        FCB    $FF                      ; CFBD          목록의 끝

* ---- story_tbl: 연출 장면의 세부 단계(game_state)별 루틴 11개. attract_story가 부른다
story_tbl
        FDB    open_clear               ; CFBE          0 화면 지우기
        FDB    open_setup               ; CFC0          1 배치
        FDB    open_walk_in             ; CFC2
        FDB    open_push                ; CFC4
        FDB    open_walk_to_chair       ; CFC6
        FDB    open_heart_rise          ; CFC8
        FDB    open_sit                 ; CFCA
        FDB    open_walk_right          ; CFCC
        FDB    open_shout               ; CFCE
        FDB    open_heart_rise          ; CFD0
        FDB    open_finish              ; CFD2          10 끝내고 다음 대기 화면으로

* ---- game_state_tbl: 게임의 단계(game_state)별 루틴. state_game이 부른다
game_state_tbl
        FDB    gs_new_game              ; CFD4          0 새 게임
        FDB    gs_turn_start            ; CFD6          1 차례 시작
        FDB    gs_load_room             ; CFD8          2 방 불러오기
        FDB    gs_place_player          ; CFDA          3 주인공 배치
        FDB    gs_play                  ; CFDC          4 플레이
        FDB    gs_change_room           ; CFDE          5 방 이동
        FDB    gs_caught                ; CFE0          6 잡힘
        FDB    gs_turn_end              ; CFE2          7 게임 오버, 차례 바꾸기

* ---- new_game_tbl: gs_new_game의 sub_state별 루틴
new_game_tbl
        FDB    new_game_init            ; CFE4
        FDB    new_game_clear           ; CFE6
        FDB    new_game_wait            ; CFE8

* ---- turn_start_tbl: gs_turn_start의 sub_state별 루틴
turn_start_tbl
        FDB    turn_clear               ; CFEA
        FDB    turn_set_flip            ; CFEC
        FDB    turn_go                  ; CFEE

* ---- load_room_tbl: gs_load_room의 sub_state별 루틴
load_room_tbl
        FDB    room_show_start          ; CFF0          0 START 표시
        FDB    room_wait_music          ; CFF2          1 대기와 음악
        FDB    room_load_objects        ; CFF4          2 객체 배치
        FDB    room_draw                ; CFF6          3 배경
        FDB    room_finish              ; CFF8          4 마무리

* ---- room_start_tasks: 방을 시작할 때 요청할 작업. room_show_start가 쓴다
room_start_tasks
        FCB    $0B,$00                  ; CFFA          남은 잔기
        FCB    $02,$C0                  ; CFFC          글자색 $C0
        FCB    $FF                      ; CFFE          목록의 끝

* ---- room_music_tbl: 방 0-6의 음악 요청 루틴. play_room_music이 부른다. 방 1과 3은 같은 음악이다
room_music_tbl
        FDB    snd_bgm_room0            ; CFFF          방 0: 사운드 2
        FDB    snd_bgm_hall             ; D001          방 1: 사운드 9
        FDB    snd_bgm_room2            ; D003          방 2: 사운드 $0F
        FDB    snd_bgm_hall             ; D005          방 3: 사운드 9
        FDB    snd_bgm_room4            ; D007          방 4: 사운드 $0A
        FDB    snd_bgm_room5            ; D009          방 5: 사운드 $0B
        FDB    snd_bgm_room6            ; D00B          방 6: 사운드 $28

* ---- room_draw_tasks: 방 배경을 그릴 때 요청할 작업. room_draw가 쓴다
room_draw_tasks
        FCB    $08,$10                  ; D00D          방 배경 (인자 $10은 쓰지 않음)
        FCB    $0B,$00                  ; D00F          남은 잔기
        FCB    $0C,$00                  ; D011          STEP 번호
        FCB    $FF                      ; D013          목록의 끝

* ---- room_palette_tbl: 방 0-6의 팔레트 뱅크. room_draw가 읽는다. 방 1, 3, 6은 같은 색을 쓴다
room_palette_tbl
        FCB    $00,$01,$02,$01,$04,$05,$01 ; D014

* ---- change_room_tbl: gs_change_room의 sub_state별 루틴
change_room_tbl
        FDB    change_begin             ; D01B          0 정리와 난이도
        FDB    change_enter             ; D01D          1 방문 기록 또는 마지막 연출
        FDB    change_wait              ; D01F          2 화면 지우기 대기
        FDB    change_go                ; D021          3 새 방으로

* ---- ending_tbl: 방 7 연출의 sub_state2별 루틴. change_enter가 부른다
ending_tbl
        FDB    ending_play              ; D023
        FDB    ending_wait              ; D025
        FDB    ending_skip              ; D027
        FDB    ending_next_lap          ; D029

* ---- lap_first_room_tbl: 다음 바퀴의 첫 방. 색인 = (방금 마친 바퀴 번호) & 3. ending_next_lap이 읽는다
lap_first_room_tbl
        FCB    $04,$05,$05,$00          ; D02B

* ---- caught_tbl: gs_caught의 sub_state별 루틴
caught_tbl
        FDB    caught_anim              ; D02F          0 잡힌 동작
        FDB    caught_skip              ; D031          1 통과
        FDB    caught_lose_life         ; D033          2 잔기 줄이기
        FDB    caught_wait              ; D035          3 대기

* ---- turn_end_tbl: gs_turn_end의 sub_state별 루틴
turn_end_tbl
        FDB    turn_end_check           ; D037          0 잔기 확인
        FDB    rank_clear               ; D039          1 화면 지우기
        FDB    rank_check               ; D03B          2 순위 확인
        FDB    name_entry               ; D03D          3 이름 입력
        FDB    name_show_result         ; D03F          4 결과 표시
        FDB    next_turn                ; D041          5 다음 차례

* ---- score_labels: 점수 위의 표시 "1P", "HI", "2P" (ASCII, $3F = 끝). 화면 지우기 작업($7000)이 차례로 읽는다
score_labels
        FCB    $31,$50,$3F              ; D043          "1P"
        FCB    $48,$49,$3F              ; D046          "HI"
        FCB    $32,$50,$3F              ; D049          "2P"
