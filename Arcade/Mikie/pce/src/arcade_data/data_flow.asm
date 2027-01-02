; 아케이드 ROM의 자료(원본: src/main/data_flow.asm). 내용도 주소도 아케이드 그대로다. 워드는 상위 바이트가 먼저(.dbyt). -> 이름 = 가리키는 표나 루틴

        .segment "ARC_LOW"

; data_flow.asm - $CF59 부터

; ---- dsw_lives_tbl: DSW2 비트 0-1(반전값)별 잔기 수. $6141에서 읽는다
dsw_lives_tbl:
        .byte $03,$04,$05,$07            ; CF59

; ---- dsw_extend_tbl: DSW2 비트 3-4(반전값)별 보너스 설정, 7바이트 x 4. $6162에서 읽는다
; 형식: 반복 여부, 첫 보너스 점수(BCD 3바이트), 그 뒤의 간격(BCD 3바이트). 점수 8자리 중 상위 자리다.
dsw_extend_tbl:
        .byte $01,$00,$02,$00,$00,$05,$00 ; CF5D  20000점, 그 뒤 50000점마다
        .byte $01,$00,$03,$00,$00,$06,$00 ; CF64  30000점, 그 뒤 60000점마다
        .byte $00,$00,$03,$00,$00,$00,$00 ; CF6B  30000점에 한 번만
        .byte $00,$00,$04,$00,$00,$00,$00 ; CF72  40000점에 한 번만

; ---- coin1_rate_tbl: DSW1 하위 4비트(반전값)별 (필요 코인 수, 지급 크레딧). $6128에서 읽는다
coin1_rate_tbl:
        .byte $01,$01                    ; CF79  1코인 1크레딧
        .byte $01,$02                    ; CF7B
        .byte $01,$03                    ; CF7D
        .byte $01,$04                    ; CF7F
        .byte $01,$05                    ; CF81
        .byte $01,$06                    ; CF83
        .byte $01,$07                    ; CF85
        .byte $02,$01                    ; CF87  2코인 1크레딧
        .byte $02,$03                    ; CF89
        .byte $02,$05                    ; CF8B
        .byte $03,$01                    ; CF8D  3코인 1크레딧
        .byte $03,$02                    ; CF8F
        .byte $03,$04                    ; CF91
        .byte $04,$01                    ; CF93  4코인 1크레딧
        .byte $04,$03                    ; CF95
        .byte $01,$FF                    ; CF97  무료 플레이일 때의 값

; ---- coin2_rate_tbl: DSW1 상위 4비트(반전값)별 (필요 코인 수, 지급 크레딧). $6136에서 읽는다
coin2_rate_tbl:
        .byte $01,$01                    ; CF99  1코인 1크레딧
        .byte $01,$02                    ; CF9B
        .byte $01,$03                    ; CF9D
        .byte $01,$04                    ; CF9F
        .byte $01,$05                    ; CFA1
        .byte $01,$06                    ; CFA3
        .byte $01,$07                    ; CFA5
        .byte $02,$01                    ; CFA7  2코인 1크레딧
        .byte $02,$03                    ; CFA9
        .byte $02,$05                    ; CFAB
        .byte $03,$01                    ; CFAD  3코인 1크레딧
        .byte $03,$02                    ; CFAF
        .byte $03,$04                    ; CFB1
        .byte $04,$01                    ; CFB3  4코인 1크레딧
        .byte $04,$03                    ; CFB5
        .byte $FF,$00                    ; CFB7  코인 2 사용 안 함 (255코인에 0크레딧)

; ---- dsw_difficulty_tbl: DSW2 비트 5-6(반전값)별 시작 난이도. $6184에서 읽는다
dsw_difficulty_tbl:
        .byte $00,$04,$06,$0A            ; CFB9

; ---- task_table: 작업 번호별 처리 루틴 17개. task_loop가 부른다
; 7번 항목은 $D42D(메시지 글자의 끝부분)를 가리킨다. 코드가 아니며 작업 7을 요청하는 곳도 찾지 못했다. 쓰지 않는 칸으로 보인다.
task_table:
        .dbyt $6FE8                      ; CFBD  -> task_clear_screen  0 화면 지우기
        .dbyt $707F                      ; CFBF  -> task_print_msg  1 메시지 출력
        .dbyt $70DD                      ; CFC1  -> task_set_color  2 글자색
        .dbyt $70E0                      ; CFC3  -> task_set_num_color  3 숫자색
        .dbyt $70E3                      ; CFC5  -> task_add_score  4 점수 더하기
        .dbyt $71ED                      ; CFC7  -> task_clear_score  5 점수 지우기
        .dbyt $7220                      ; CFC9  -> task_show_score  6 점수 표시
        .dbyt $D42D                      ; CFCB  -> task7_invalid  7 사용하지 않음 (코드 주소가 아님)
        .dbyt $7364                      ; CFCD  -> task_draw_room  8 방 배경 그리기
        .dbyt $7565                      ; CFCF  -> task_show_lives  9 남은 잔기 표시 ($0B와 같음)
        .dbyt $75BC                      ; CFD1  -> task_show_credit  $0A 크레딧 표시
        .dbyt $7565                      ; CFD3  -> task_show_lives  $0B 남은 잔기 표시
        .dbyt $75D1                      ; CFD5  -> task_show_step  $0C STEP(바퀴) 번호 표시
        .dbyt $75FA                      ; CFD7  -> task_show_ranking  $0D 순위표 그리기
        .dbyt $77A7                      ; CFD9  -> task_nothing  $0E 아무 일도 하지 않음 (RTS)
        .dbyt $76A7                      ; CFDB  -> task_show_bonus  $0F 보너스 점수 안내
        .dbyt $76FC                      ; CFDD  -> task_calc_aim  $10 두 점 사이의 속도 계산

; ---- ranking_default: 순위표 초기값, 9바이트 x 5. main_start가 ranking으로 복사한다
; 형식: 이름 3글자(타일 번호 = ASCII - $30), 마친 바퀴 수 2바이트, 점수 BCD 4바이트.
ranking_default:
        .byte $1D,$2C,$1F,$00,$01,$00,$07,$58,$00 ; CFDF  "M.O" 2바퀴째 75800점
        .byte $23,$2C,$1F,$00,$00,$00,$05,$52,$00 ; CFE8  "S.O" 1바퀴째 55200점
        .byte $1D,$2C,$1E,$00,$00,$00,$03,$95,$00 ; CFF1  "M.N" 1바퀴째 39500점
        .byte $23,$2C,$24,$00,$00,$00,$02,$38,$00 ; CFFA  "S.T" 1바퀴째 23800점
        .byte $1E,$2C,$29,$00,$00,$00,$01,$43,$00 ; D003  "N.Y" 1바퀴째 14300점

; ---- main_state_tbl: main_state 0-2의 처리 루틴. 3(테스트 모드)은 irq_handler가 따로 부른다
main_state_tbl:
        .dbyt $6328                      ; D00C  -> state_init  0 초기화
        .dbyt $6346                      ; D00E  -> state_attract  1 대기 화면
        .dbyt $664F                      ; D010  -> state_game  2 게임

; ---- attract_state_tbl: 대기 화면 단계(attract_state)별 루틴. state_attract가 부른다
attract_state_tbl:
        .dbyt $639D                      ; D012  -> attract_init  0 준비
        .dbyt $63A9                      ; D014  -> attract_title  1 타이틀
        .dbyt $6638                      ; D016  -> attract_story  2 연출 장면
        .dbyt $64C7                      ; D018  -> attract_demo  3 데모 게임
        .dbyt $6539                      ; D01A  -> attract_ranking  4 순위표

; ---- title_tbl: 타이틀의 세부 단계(game_state)별 루틴. attract_title이 부른다
title_tbl:
        .dbyt $63D1                      ; D01C  -> title_clear  0 화면 지우기
        .dbyt $63F8                      ; D01E  -> title_draw  1 그리기
        .dbyt $6429                      ; D020  -> title_ask_coin  2 코인 안내
        .dbyt $6436                      ; D022  -> title_wait  3 대기
        .dbyt $6445                      ; D024  -> title_push_start  4 START 안내 (크레딧이 있을 때)

; ---- title_tasks: 타이틀에서 요청할 작업 (번호, 인자). $FF가 없으므로 바로 뒤의 story_tasks까지 이어서 실행된다
title_tasks:
        .byte $03,$C0                    ; D026  숫자색 $C0
        .byte $0F,$00                    ; D028  보너스 점수 안내

; ---- story_tasks: 연출 장면($6D2B)과 타이틀이 함께 쓰는 작업 목록
story_tasks:
        .byte $02,$C0                    ; D02A  글자색 $C0
        .byte $01,$07                    ; D02C  메시지 7 (타일로 된 그림 글자)
        .byte $01,$0A                    ; D02E  메시지 $0A: 제작사와 연도
        .byte $03,$C0                    ; D030  숫자색 $C0
        .byte $0A,$C0                    ; D032  크레딧 표시
        .byte $FF                        ; D034  목록의 끝

; ---- demo_tbl: 데모 게임의 세부 단계(game_state)별 루틴. 2-6은 game_state_tbl과 같다
demo_tbl:
        .dbyt $64D6                      ; D035  -> demo_clear  0 화면 지우기
        .dbyt $64EF                      ; D037  -> demo_setup  1 준비
        .dbyt $677A                      ; D039  -> gs_load_room  2 방 불러오기
        .dbyt $6829                      ; D03B  -> gs_place_player  3 주인공 배치
        .dbyt $6857                      ; D03D  -> gs_play  4 플레이
        .dbyt $6892                      ; D03F  -> gs_change_room  5 방 이동
        .dbyt $699A                      ; D041  -> gs_caught  6 잡힘
        .dbyt $652B                      ; D043  -> demo_end  7 데모 끝

; ---- demo_input: 데모의 조이스틱 입력. (입력 비트, 프레임 수) 쌍 62개. demo_setup이 처음을 정하고 read_player_input이 읽는다
; 비트 0-5 = 왼쪽, 오른쪽, 위, 아래, 버튼 1, 버튼 2. 마지막 쌍 뒤의 끝 표시는 없다(그 전에 데모가 끝나는 것으로 보인다).
demo_input:
        .byte $00,$23,$02,$35,$00,$0A,$02,$08 ; D045
        .byte $00,$08,$02,$08,$00,$07,$02,$09 ; D04D
        .byte $00,$13,$02,$10,$00,$08,$02,$1D ; D055
        .byte $00,$01,$08,$10,$00,$3E,$04,$0E ; D05D
        .byte $02,$18,$00,$01,$04,$28,$00,$01 ; D065
        .byte $01,$0D,$00,$06,$01,$08,$00,$09 ; D06D
        .byte $01,$03,$00,$01,$04,$06,$00,$01 ; D075
        .byte $02,$13,$00,$01,$04,$1C,$00,$01 ; D07D
        .byte $02,$3E,$00,$1C,$01,$1B,$21,$12 ; D085
        .byte $01,$1F,$00,$01,$08,$1C,$01,$17 ; D08D
        .byte $00,$0B,$01,$09,$00,$0F,$01,$0A ; D095
        .byte $00,$0B,$01,$06,$08,$10,$00,$1D ; D09D
        .byte $04,$0E,$00,$01,$01,$26,$00,$01 ; D0A5
        .byte $04,$27,$00,$01,$01,$0E,$00,$0C ; D0AD
        .byte $01,$0C,$00,$0D,$01,$14,$00,$1A ; D0B5
        .byte $01,$17,$00,$FF            ; D0BD

; ---- ranking_tbl: 순위표 화면의 세부 단계(game_state)별 루틴. attract_ranking이 부른다
ranking_tbl:
        .dbyt $6550                      ; D0C1  -> ranking_clear  0 화면 지우기
        .dbyt $6561                      ; D0C3  -> ranking_draw  1 그리기
        .dbyt $662A                      ; D0C5  -> ranking_wait  2 대기

; ---- logo_sprites: 로고 스프라이트 21항목. place_logo_sprites가 읽는다
; 앞의 12항목은 X, Y, 타일1, 타일2(X + 16에 놓음). 뒤의 9항목($D0F7부터)은 X, Y, 타일, 속성.
logo_sprites:
        .byte $4D,$DB,$60,$61            ; D0C7
        .byte $4D,$CB,$68,$69            ; D0CB
        .byte $4D,$BB,$70,$71            ; D0CF
        .byte $4D,$AB,$78,$79            ; D0D3
        .byte $6D,$DB,$62,$63            ; D0D7
        .byte $6D,$CB,$6A,$6B            ; D0DB
        .byte $6D,$BB,$72,$73            ; D0DF
        .byte $6D,$AB,$7A,$7B            ; D0E3
        .byte $8D,$DB,$64,$65            ; D0E7
        .byte $8D,$CB,$6C,$6D            ; D0EB
        .byte $8D,$BB,$74,$75            ; D0EF
        .byte $8D,$AB,$7C,$7D            ; D0F3
        .byte $AD,$DB,$66,$70            ; D0F7  여기부터 한 개짜리 9항목
        .byte $AD,$CB,$6E,$70            ; D0FB
        .byte $AD,$BB,$76,$70            ; D0FF
        .byte $AD,$AB,$7E,$70            ; D103
        .byte $BD,$CB,$6F,$70            ; D107
        .byte $BD,$BB,$77,$70            ; D10B
        .byte $BD,$AB,$7F,$70            ; D10F
        .byte $3D,$CB,$57,$70            ; D113
        .byte $3D,$BB,$5F,$70            ; D117

; ---- logo_last_sprite: 로고의 마지막 스프라이트 (X, Y, 타일, 속성), obj13에 놓는다
logo_last_sprite:
        .byte $85,$9B,$67,$70            ; D11B

; ---- logo_l_tiles: vram_logo_l에 그리는 타일 3 x 5
logo_l_tiles:
        .byte $10,$10,$80                ; D11F
        .byte $10,$80,$81                ; D122
        .byte $80,$81,$81                ; D125
        .byte $81,$81,$81                ; D128
        .byte $80,$80,$80                ; D12B

; ---- logo_l_colors: 같은 자리의 색 RAM 값 3 x 5 (비트 7 = 상하, 비트 6 = 좌우 뒤집기)
logo_l_colors:
        .byte $C0,$C0,$C0                ; D12E
        .byte $C0,$C0,$C0                ; D131
        .byte $C0,$C0,$C0                ; D134
        .byte $C0,$C0,$C0                ; D137
        .byte $40,$40,$40                ; D13A

; ---- logo_r_tiles: vram_logo_r에 그리는 타일 3 x 5
logo_r_tiles:
        .byte $80,$80,$80                ; D13D
        .byte $81,$81,$81                ; D140
        .byte $80,$81,$81                ; D143
        .byte $10,$80,$81                ; D146
        .byte $10,$10,$80                ; D149

; ---- logo_r_colors: 같은 자리의 색 RAM 값 3 x 5
logo_r_colors:
        .byte $C0,$C0,$C0                ; D14C
        .byte $C0,$C0,$C0                ; D14F
        .byte $40,$C0,$C0                ; D152
        .byte $C0,$40,$C0                ; D155
        .byte $C0,$C0,$40                ; D158

; ---- logo_mid_tiles: vram_logo_mid에 그리는 타일 2 x 5 ($10 = 빈칸)
logo_mid_tiles:
        .byte $A0,$90                    ; D15B
        .byte $A1,$91                    ; D15D
        .byte $A2,$92                    ; D15F
        .byte $A3,$10                    ; D161
        .byte $A4,$10                    ; D163

; ---- ranking_tasks: 순위표 화면에서 요청할 작업 (번호, 인자). ranking_draw가 쓴다
ranking_tasks:
        .byte $02,$C0                    ; D165  글자색 $C0
        .byte $01,$0A                    ; D167  메시지 $0A: 제작사와 연도
        .byte $0D,$00                    ; D169  순위표
        .byte $03,$C0                    ; D16B  숫자색 $C0
        .byte $0A,$C0                    ; D16D  크레딧 표시
        .byte $FF                        ; D16F  목록의 끝

; ---- story_tbl: 연출 장면의 세부 단계(game_state)별 루틴 11개. attract_story가 부른다
story_tbl:
        .dbyt $6D0C                      ; D170  -> open_clear  0 화면 지우기
        .dbyt $6D1E                      ; D172  -> open_setup  1 배치
        .dbyt $6DCB                      ; D174  -> open_walk_in
        .dbyt $6DEC                      ; D176  -> open_push
        .dbyt $6E84                      ; D178  -> open_walk_to_chair
        .dbyt $6FBC                      ; D17A  -> open_heart_rise
        .dbyt $6EA5                      ; D17C  -> open_sit
        .dbyt $6F1D                      ; D17E  -> open_walk_right
        .dbyt $6F6C                      ; D180  -> open_shout
        .dbyt $6FBC                      ; D182  -> open_heart_rise
        .dbyt $6FD2                      ; D184  -> open_finish  10 끝내고 다음 대기 화면으로

; ---- game_state_tbl: 게임의 단계(game_state)별 루틴. state_game이 부른다
game_state_tbl:
        .dbyt $66AE                      ; D186  -> gs_new_game  0 새 게임
        .dbyt $673A                      ; D188  -> gs_turn_start  1 차례 시작
        .dbyt $677A                      ; D18A  -> gs_load_room  2 방 불러오기
        .dbyt $6829                      ; D18C  -> gs_place_player  3 주인공 배치
        .dbyt $6857                      ; D18E  -> gs_play  4 플레이
        .dbyt $6892                      ; D190  -> gs_change_room  5 방 이동
        .dbyt $699A                      ; D192  -> gs_caught  6 잡힘
        .dbyt $6A72                      ; D194  -> gs_turn_end  7 게임 오버, 차례 바꾸기

; ---- new_game_tbl: gs_new_game의 sub_state별 루틴
new_game_tbl:
        .dbyt $66B7                      ; D196  -> new_game_init
        .dbyt $671D                      ; D198  -> new_game_clear
        .dbyt $6728                      ; D19A  -> new_game_wait

; ---- turn_start_tbl: gs_turn_start의 sub_state별 루틴
turn_start_tbl:
        .dbyt $6743                      ; D19C  -> turn_clear
        .dbyt $6750                      ; D19E  -> turn_set_flip
        .dbyt $6773                      ; D1A0  -> turn_go

; ---- load_room_tbl: gs_load_room의 sub_state별 루틴
load_room_tbl:
        .dbyt $6795                      ; D1A2  -> room_show_start  0 START 표시
        .dbyt $67C5                      ; D1A4  -> room_wait_music  1 대기와 음악
        .dbyt $67DB                      ; D1A6  -> room_load_objects  2 객체 배치
        .dbyt $67E9                      ; D1A8  -> room_draw  3 배경
        .dbyt $6800                      ; D1AA  -> room_finish  4 마무리

; ---- room_start_tasks: 방을 시작할 때 요청할 작업. room_show_start가 쓴다
room_start_tasks:
        .byte $0B,$00                    ; D1AC  남은 잔기
        .byte $02,$C0                    ; D1AE  글자색 $C0
        .byte $FF                        ; D1B0  목록의 끝

; ---- room_music_tbl: 방 0-6의 음악 요청 루틴. play_room_music이 부른다. 방 1과 3은 같은 음악이다
room_music_tbl:
        .dbyt $BCE7                      ; D1B1  -> snd_bgm_room0  방 0: 사운드 2
        .dbyt $BD0F                      ; D1B3  -> snd_bgm_hall  방 1: 사운드 9
        .dbyt $BD2D                      ; D1B5  -> snd_bgm_room2  방 2: 사운드 $0F
        .dbyt $BD0F                      ; D1B7  -> snd_bgm_hall  방 3: 사운드 9
        .dbyt $BD14                      ; D1B9  -> snd_bgm_room4  방 4: 사운드 $0A
        .dbyt $BD19                      ; D1BB  -> snd_bgm_room5  방 5: 사운드 $0B
        .dbyt $BDAA                      ; D1BD  -> snd_bgm_room6  방 6: 사운드 $28

; ---- room_draw_tasks: 방 배경을 그릴 때 요청할 작업. room_draw가 쓴다
room_draw_tasks:
        .byte $08,$10                    ; D1BF  방 배경 (인자 $10은 쓰지 않음)
        .byte $0B,$00                    ; D1C1  남은 잔기
        .byte $0C,$00                    ; D1C3  STEP 번호
        .byte $FF                        ; D1C5  목록의 끝

; ---- room_palette_tbl: 방 0-6의 팔레트 뱅크. room_draw가 읽는다. 방 1, 3, 6은 같은 색을 쓴다
room_palette_tbl:
        .byte $00,$01,$02,$01,$04,$05,$01 ; D1C6

; ---- change_room_tbl: gs_change_room의 sub_state별 루틴
change_room_tbl:
        .dbyt $68A1                      ; D1CD  -> change_begin  0 정리와 난이도
        .dbyt $68E6                      ; D1CF  -> change_enter  1 방문 기록 또는 마지막 연출
        .dbyt $698A                      ; D1D1  -> change_wait  2 화면 지우기 대기
        .dbyt $6991                      ; D1D3  -> change_go  3 새 방으로

; ---- ending_tbl: 방 7 연출의 sub_state2별 루틴. change_enter가 부른다
ending_tbl:
        .dbyt $690E                      ; D1D5  -> ending_play
        .dbyt $693E                      ; D1D7  -> ending_wait
        .dbyt $6945                      ; D1D9  -> ending_skip
        .dbyt $6948                      ; D1DB  -> ending_next_lap

; ---- lap_first_room_tbl: 다음 바퀴의 첫 방. 색인 = (방금 마친 바퀴 번호) & 3. ending_next_lap이 읽는다
lap_first_room_tbl:
        .byte $04,$05,$05,$00            ; D1DD

; ---- caught_tbl: gs_caught의 sub_state별 루틴
caught_tbl:
        .dbyt $69A9                      ; D1E1  -> caught_anim  0 잡힌 동작
        .dbyt $6A14                      ; D1E3  -> caught_skip  1 통과
        .dbyt $6A17                      ; D1E5  -> caught_lose_life  2 잔기 줄이기
        .dbyt $6A55                      ; D1E7  -> caught_wait  3 대기

; ---- turn_end_tbl: gs_turn_end의 sub_state별 루틴
turn_end_tbl:
        .dbyt $6A7B                      ; D1E9  -> turn_end_check  0 잔기 확인
        .dbyt $6A9A                      ; D1EB  -> rank_clear  1 화면 지우기
        .dbyt $6AA4                      ; D1ED  -> rank_check  2 순위 확인
        .dbyt $6B22                      ; D1EF  -> name_entry  3 이름 입력
        .dbyt $6C12                      ; D1F1  -> name_show_result  4 결과 표시
        .dbyt $6C3E                      ; D1F3  -> next_turn  5 다음 차례

; ---- score_labels: 점수 위의 표시 "1P", "HI", "2P" (ASCII, $3F = 끝). 화면 지우기 작업($7015)이 차례로 읽는다
score_labels:
        .byte $31,$50,$3F                ; D1F5  "1P"
        .byte $48,$49,$3F                ; D1F8  "HI"
        .byte $32,$50,$3F                ; D1FB  "2P"
