* attract_mode.asm - $6328 부터

* ---- state_init: main_state 0. 화면 방향을 맞추고 단계 변수를 비운 뒤 대기 화면으로
state_init
        LDA    #$01                     ; 6328 8601
        LDB    IO_DSW3                  ; 632A f62403   DSW3 비트 0 = 화면 뒤집기
        ANDB   #$01                     ; 632D c401     비트 0만
        BNE    loc_6333                 ; 632F 2602     OFF(1)이면 1을 그대로 쓴다
        EORA   #$01                     ; 6331 8801     ON이면 반대로
loc_6333
        STA    IO_FLIP                  ; 6333 b72006   화면 방향 확정
        LDA    #$FC                     ; 6336 86fc
        STA    IO_2300                  ; 6338 b72300   $2300은 용도를 모르는 래치. 늘 $FC를 쓴다
        CLR    <game_state              ; 633B 0f08     모든 단계 번호를 처음으로
        CLR    <sub_state               ; 633D 0f0b
        CLR    <sub_state2              ; 633F 0f0e
        CLR    <game_active             ; 6341 0f20     대기 화면은 게임이 아니다
        INC    <main_state              ; 6343 0c02     main_state 1 = 대기 화면
        RTS                             ; 6345 39

* ---- state_attract: main_state 1. 대기 화면 한 단계를 실행한 뒤 START 버튼을 본다
state_attract
        LDA    <attract_state           ; 6346 9605     attract_state: 0 준비, 1 타이틀, 2 연출, 3 데모 게임, 4 순위표
        LSLA                            ; 6348 48
        LDX    #attract_state_tbl       ; 6349 8ed012   단계별 루틴 표
        JSR    [A,X]                    ; 634C ad96     현재 단계 실행
        LDB    <credits                 ; 634E d623     크레딧도 없고 무료 플레이도 아니면
        ORB    <free_play               ; 6350 da40
        BEQ    loc_6398                 ; 6352 2744     START를 받지 않는다
        LDA    <in_system               ; 6354 9631     START 버튼
        BITA   #$08                     ; 6356 8508     START1
        BEQ    loc_6369                 ; 6358 270f     아니면 START2를 본다
        LDD    #$0000                   ; 635A cc0000   cur_player = 0, two_players = 0
        TST    <free_play               ; 635D 0d40     무료면 크레딧을 줄이지 않는다
        BNE    start_game               ; 635F 261d     바로 시작
        TST    <credits                 ; 6361 0d23
        BEQ    loc_6398                 ; 6363 2733     유료인데 크레딧이 없다
        DEC    <credits                 ; 6365 0a23     1인용은 1크레딧
        BRA    start_game               ; 6367 2015
loc_6369
        BITA   #$10                     ; 6369 8510     START2
        BEQ    loc_6398                 ; 636B 272b
        TST    <free_play               ; 636D 0d40     무료면 크레딧을 보지 않는다
        BNE    loc_637B                 ; 636F 260a
        LDA    <credits                 ; 6371 9623     2인용은 2크레딧이 필요
        CMPA   #$02                     ; 6373 8102     모자라면 무시
        BCS    loc_6398                 ; 6375 2521     크레딧 부족
        SUBA   #$02                     ; 6377 8002     2크레딧 사용
        STA    <credits                 ; 6379 9723
loc_637B
        LDD    #$0001                   ; 637B cc0001   cur_player = 0, two_players = 1
start_game
        STD    <cur_player              ; 637E dd1e     두 변수를 한 번에 저장
        LDA    #$01                     ; 6380 8601
        STA    <game_active             ; 6382 9720     이제부터 점수와 소리가 유효하다
        LDD    #$0501                   ; 6384 cc0501   작업 5(점수 지우기), 인자 1 = 현재 플레이어
        JSR    post_task                ; 6387 bd665c   현재 플레이어 점수
        INCB                            ; 638A 5c       인자 2 = 다른 플레이어
        JSR    post_task                ; 638B bd665c   다른 플레이어 점수
        CLR    <attract_state           ; 638E 0f05     대기 화면 단계를 초기화
        CLR    <game_state              ; 6390 0f08     0 = 새 게임 준비부터
        CLR    <sub_state               ; 6392 0f0b
        CLR    <sub_state2              ; 6394 0f0e
        INC    <main_state              ; 6396 0c02     main_state 2 = 게임
loc_6398
        LDA    <credits                 ; 6398 9623     다음 프레임에 코인 투입을 알아채기 위해
        STA    <credits_old             ; 639A 9724     이전 크레딧으로 보관
        RTS                             ; 639C 39

* ---- attract_init: attract_state 0. 다음 단계의 타이틀을 준비한다
attract_init
        LDA    #$01                     ; 639D 8601
        STA    <visits_room0            ; 639F 978d     데모 게임의 방 0을 첫 방문(물건 있음)으로 만든다
        LDA    #$07                     ; 63A1 8607     로고용 팔레트
        STA    IO_PALBANK               ; 63A3 b72200   로고에 쓰는 팔레트 뱅크 7
        INC    <attract_state           ; 63A6 0c05     타이틀로
        RTS                             ; 63A8 39

* ---- attract_title: attract_state 1. 타이틀 로고. 크레딧이 있으면 START 안내로 넘어간다
attract_title
        LBSR   show_new_credit          ; 63A9 1700f0   크레딧 수가 바뀌면 다시 표시
        LDA    <credits                 ; 63AC 9623     크레딧이 정확히 1이고 유료일 때만 0이 된다
        DECA                            ; 63AE 4a
        ORA    <free_play               ; 63AF 9a40     무료 플레이도 제외
        BNE    loc_63C5                 ; 63B1 2612     그 밖에는 하던 단계를 계속
        LDA    <credits_old             ; 63B3 9624     크레딧이 막 늘어난 순간인지
        CMPA   <credits                 ; 63B5 9123     직전 프레임보다 많은가
        LBCC   loc_63C5                 ; 63B7 1024000a 늘지 않았으면 계속
        CLR    <wait_timer              ; 63BB 0f06     0에서 줄이므로 256프레임 대기가 된다
        LDA    <game_state              ; 63BD 9608
        CMPA   #$04                     ; 63BF 8104     이미 START 안내 중이면 그대로
        LBNE   restart_title            ; 63C1 102600ee 아니면 타이틀을 처음부터 다시 그린다
loc_63C5
        LDA    <game_state              ; 63C5 9608     타이틀의 세부 단계
        LSLA                            ; 63C7 48
        LDY    #title_tbl               ; 63C8 108ed01c 5단계 표
        JSR    [A,Y]                    ; 63CC adb6     세부 단계 실행
        JMP    render_objects           ; 63CE 7e654a   스프라이트 갱신

* ---- title_clear: 타이틀 0단계. 화면 지우기를 요청한다
title_clear
        TST    <task_busy               ; 63D1 0d6a     앞선 화면 지우기가 끝나기를 기다린다
        BNE    loc_63F7                 ; 63D3 2622     아직 지우는 중
        LDA    #$01                     ; 63D5 8601     화면 방향을 다시 맞춘다 (2P 차례에 뒤집혔을 수 있다)
        LDB    IO_DSW3                  ; 63D7 f62403
        ANDB   #$01                     ; 63DA c401
        BNE    loc_63E0                 ; 63DC 2602     DIP가 OFF면 그대로
        EORA   #$01                     ; 63DE 8801
loc_63E0
        STA    IO_FLIP                  ; 63E0 b72006   화면 방향 확정
        LDB    #$FC                     ; 63E3 c6fc     $2300에 늘 쓰는 값
        STB    IO_2300                  ; 63E5 f72300
        JSR    clear_objects            ; 63E8 bd6a62   객체를 모두 비운다
        LDA    #$01                     ; 63EB 8601
        STA    <task_busy               ; 63ED 976a     작업이 끝나면 0이 된다
        LDD    #$00C0                   ; 63EF cc00c0   작업 0(화면 지우기), 색 $C0
        JSR    post_task                ; 63F2 bd665c
        INC    <game_state              ; 63F5 0c08     다음 단계로
loc_63F7
        RTS                             ; 63F7 39

* ---- title_draw: 타이틀 1단계. 로고와 글자를 그린다
title_draw
        TST    <task_busy               ; 63F8 0d6a     화면을 다 지울 때까지 기다린다
        BNE    loc_6414                 ; 63FA 2618     아직 지우는 중
        BSR    clear_top_line           ; 63FC 8d1c     윗줄(점수 자리)을 비운다
        LDA    #$07                     ; 63FE 8607     로고용 팔레트
        STA    IO_PALBANK               ; 6400 b72200
        JSR    place_logo               ; 6403 bd657c   로고 배치
        LDX    #title_tasks             ; 6406 8ed026   보너스 안내, 로고 글자, 제작사, 크레딧
        JSR    post_task_list           ; 6409 bd666f   목록 전체를 요청
        LDA    <credits                 ; 640C 9623     이미 시작할 수 있으면
        ORA    <free_play               ; 640E 9a40     무료 플레이도 시작할 수 있다
        BNE    loc_6415                 ; 6410 2603     START 안내로 바로 간다
        INC    <game_state              ; 6412 0c08     아니면 코인 안내로
loc_6414
        RTS                             ; 6414 39
loc_6415
        LDA    #$04                     ; 6415 8604     4 = START 안내 단계
        STA    <game_state              ; 6417 9708
        RTS                             ; 6419 39

* ---- clear_top_line: 화면 맨 윗줄(1P 표시가 있는 줄) 28칸을 빈칸으로
clear_top_line
        LDU    #vram_label_1p           ; 641A ce3c5f   윗줄의 첫 칸
        LDD    #$1C10                   ; 641D cc1c10   A = 28칸, B = 빈칸 타일
loc_6420
        STB    ,U                       ; 6420 e7c4
        LEAU   <$20,U                   ; 6422 33c820   한 칸 옆은 $20 뒤
        DECA                            ; 6425 4a
        BNE    loc_6420                 ; 6426 26f8
        RTS                             ; 6428 39

* ---- title_ask_coin: 타이틀 2단계. "PLEASE DEPOSIT COIN"
title_ask_coin
        LDD    #$0106                   ; 6429 cc0106   작업 1, 메시지 6
        JSR    post_task                ; 642C bd665c
        LDA    #$80                     ; 642F 8680     128프레임 보여준다
        STA    <wait_timer              ; 6431 9706
        INC    <game_state              ; 6433 0c08
        RTS                             ; 6435 39

* ---- title_wait: 타이틀 3단계. 시간이 지나면 다음 대기 화면으로
title_wait
        DEC    <wait_timer              ; 6436 0a06     약 2초
        BNE    loc_643E                 ; 6438 2604     아직 기다리는 중
        INC    <attract_state           ; 643A 0c05     attract_state 2 = 연출 장면
        CLR    <game_state              ; 643C 0f08
loc_643E
        LDA    <wait_timer              ; 643E 9606     아래 비교는 결과가 없다. 분기 대상이 바로 다음 명령이라 지운 기능의 흔적으로 보인다
        CMPA   #$38                     ; 6440 8138
        BCS    loc_6444                 ; 6442 2500     어느 쪽이든 RTS
loc_6444
        RTS                             ; 6444 39

* ---- title_push_start: 타이틀 4단계. "PRESS START"와 가능한 인원을 깜박인다
title_push_start
        DEC    <wait_timer              ; 6445 0a06     시간이 다 되면 다음 대기 화면
        BEQ    title_done               ; 6447 2739     다음 화면으로
        BSR    check_konami_text        ; 6449 8d43     복제 방지 검사
        LDD    #$02C4                   ; 644B cc02c4   작업 2: 글자색 $C4
        JSR    post_task                ; 644E bd665c
        LDD    #$0103                   ; 6451 cc0103   작업 1: "PRESS START"
        JSR    post_task                ; 6454 bd665c
        LDA    <blink_timer             ; 6457 9607     64프레임 주기
        INC    <blink_timer             ; 6459 0c07     깜박임 박자
        ANDA   #$3F                     ; 645B 843f     64로 나눈 나머지
        BEQ    loc_646A                 ; 645D 270b     주기의 처음에 인원 안내를 쓴다
        CMPA   #$28                     ; 645F 8128     40프레임째에
        BNE    loc_6469                 ; 6461 2606     그 밖의 프레임에는 할 일 없음
        LDD    #$0185                   ; 6463 cc0185   메시지 5를 지운다 (비트 7 = 지우기)
        JSR    post_task                ; 6466 bd665c
loc_6469
        RTS                             ; 6469 39
loc_646A
        LDA    <credits                 ; 646A 9623     1크레딧 유료면 1인용만
        DECA                            ; 646C 4a
        ORA    <free_play               ; 646D 9a40
        BNE    loc_6478                 ; 646F 2607     2크레딧 이상이거나 무료
        LDD    #$0104                   ; 6471 cc0104   "ONE PLAYER ONLY"
        JSR    post_task                ; 6474 bd665c
        RTS                             ; 6477 39
loc_6478
        LDD    #$0105                   ; 6478 cc0105   "ONE OR TWO PLAYERS"
        JSR    post_task                ; 647B bd665c
        LBSR   check_konami_nam         ; 647E 1709eb   다른 복제 방지 검사(화면의 문자 합, $6E6C)도 여기서 실행된다
        RTS                             ; 6481 39
title_done
        JSR    clear_sprite_buf         ; 6482 bd6783   로고 스프라이트를 지운다
        INC    <attract_state           ; 6485 0c05     다음 대기 화면으로
        CLR    <game_state              ; 6487 0f08
        CLR    <wait_timer              ; 6489 0f06     대기 시간과 깜박임도 처음으로
        CLR    <blink_timer             ; 648B 0f07
        RTS                             ; 648D 39

* ---- check_konami_text: 복제 방지. 화면에 쓰인 "KONAMI"의 K와 O를 더해 본다
* 타일 $1B + $1F = $3A가 아니면 bad_copy_crash로 간다.
check_konami_text
        LDA    vram_konami_k            ; 648E b63d62   'K' 자리
        ADDA   vram_konami_o            ; 6491 bb3d82   'O' 자리
        CMPA   #$3A                     ; 6494 813a     정상 값
        BEQ    loc_649B                 ; 6496 2703     정상
        LBSR   bad_copy_crash           ; 6498 1701bc   글자가 바뀌었으면 폭주시킨다
loc_649B
        RTS                             ; 649B 39

* ---- show_new_credit: 크레딧 수가 바뀌었으면 다시 표시하고 대기 시간을 늘린다
show_new_credit
        LDA    <credits                 ; 649C 9623
        CMPA   <credits_old             ; 649E 9124     직전 프레임과 같으면 할 일 없음
        BEQ    loc_64B2                 ; 64A0 2710     바뀌지 않았다
        LDA    #$F0                     ; 64A2 86f0     240프레임
        STA    <wait_timer              ; 64A4 9706     안내를 다시 충분히 보여준다
        LDD    #$03C0                   ; 64A6 cc03c0   작업 3: 숫자색 $C0
        JSR    post_task                ; 64A9 bd665c
        LDD    #$0AC0                   ; 64AC cc0ac0   작업 $0A: 크레딧 표시
        JMP    post_task                ; 64AF 7e665c
loc_64B2
        RTS                             ; 64B2 39

* ---- restart_title: 코인이 들어오면 어떤 대기 화면에서든 타이틀로 돌아간다
restart_title
        JSR    clear_sprite_buf         ; 64B3 bd6783   보이던 스프라이트를 치운다
        CLR    <blink_timer             ; 64B6 0f07
        CLR    <game_state              ; 64B8 0f08     단계 번호를 모두 처음으로
        CLR    <sub_state               ; 64BA 0f0b
        CLR    <sub_state2              ; 64BC 0f0e
        LDA    #$01                     ; 64BE 8601     attract_state 1 = 타이틀
        STA    <attract_state           ; 64C0 9705     다음 프레임부터 타이틀
        LDA    #$FF                     ; 64C2 86ff     255프레임
        STA    <wait_timer              ; 64C4 9706
        RTS                             ; 64C6 39

* ---- attract_demo: attract_state 3. 저장된 입력으로 게임을 보여준다
* 2-6단계는 실제 게임과 같은 루틴이다. game_active = 0이므로 read_player_input이 demo_input을 읽는다.
attract_demo
        LDA    <credits_old             ; 64C7 9624     코인이 들어왔는가
        CMPA   <credits                 ; 64C9 9123
        BCS    restart_title            ; 64CB 25e6     들어왔으면 타이틀로
        LDA    <game_state              ; 64CD 9608     데모의 세부 단계
        LSLA                            ; 64CF 48
        LDY    #demo_tbl                ; 64D0 108ed035 데모 단계 표
        JMP    [A,Y]                    ; 64D4 6eb6     처리 루틴에서 바로 IRQ로 돌아간다

* ---- demo_clear: 데모 0단계. 상태를 비우고 화면 지우기를 요청한다
demo_clear
        TST    <task_busy               ; 64D6 0d6a
        BNE    loc_64EE                 ; 64D8 2614     아직 지우는 중
        INC    <game_state              ; 64DA 0c08
        CLR    <retry_flag              ; 64DC 0f82     방을 처음 시작하는 것으로
        JSR    clear_objects            ; 64DE bd6a62   이전 화면의 객체를 치운다
        CLR    <stage_ready             ; 64E1 0f85     방 시작 연출부터
        CLR    obj0_state               ; 64E3 7f2c01   주인공의 동작 상태
        INC    <task_busy               ; 64E6 0c6a
        LDD    #$00C0                   ; 64E8 cc00c0   작업 0: 화면 지우기
        JMP    post_task                ; 64EB 7e665c
loc_64EE
        RTS                             ; 64EE 39

* ---- demo_setup: 데모 1단계. 입력 데이터, 화면 방향, 잔기를 준비한다
demo_setup
        TST    <task_busy               ; 64EF 0d6a     화면을 다 지울 때까지
        BNE    loc_652A                 ; 64F1 2637     아직 지우는 중
        LDA    #$07                     ; 64F3 8607     팔레트 뱅크 7
        STA    IO_PALBANK               ; 64F5 b72200
        LDX    #demo_input              ; 64F8 8ed045   저장된 입력의 처음
        STX    <demo_ptr                ; 64FB 9f3c     read_player_input이 여기서부터 읽는다
        LDA    #$01                     ; 64FD 8601     화면 방향 맞추기
        LDB    IO_DSW3                  ; 64FF f62403
        ANDB   #$01                     ; 6502 c401
        BNE    loc_6508                 ; 6504 2602     DIP가 OFF면 그대로
        EORA   #$01                     ; 6506 8801
loc_6508
        STA    IO_FLIP                  ; 6508 b72006   화면 방향 확정
        CLRB                            ; 650B 5f       1인용, 1P 차례
        STB    <two_players             ; 650C d71f
        STB    <cur_player              ; 650E d71e
        LDA    #$01                     ; 6510 8601     첫 프레임에 바로 첫 항목을 읽게 한다
        STA    <demo_timer              ; 6512 973b
        JSR    clear_sprite_buf         ; 6514 bd6783
        LDA    #$03                     ; 6517 8603     데모의 잔기 3
        STA    <player_state            ; 6519 9770
        LDD    #$0B00                   ; 651B cc0b00   작업 $0B: 남은 잔기 표시
        JSR    post_task                ; 651E bd665c
        LDD    #$0101                   ; 6521 cc0101   A = B = 1
        STA    <sub_state               ; 6524 970b     START 표시 단계(0)를 건너뛴다
        STB    <wait_timer              ; 6526 d706     다음 프레임에 바로 진행
        INC    <game_state              ; 6528 0c08     방 불러오기로
loc_652A
        RTS                             ; 652A 39

* ---- demo_end: 데모 7단계. 주인공이 잡히면 데모를 끝내고 순위표로
demo_end
        JSR    clear_sprite_buf         ; 652B bd6783   게임 화면의 스프라이트를 치운다
        CLR    <player_caught           ; 652E 0fb2     잡힘 표시 해제
        INC    <attract_state           ; 6530 0c05     attract_state 4 = 순위표
        CLR    <game_state              ; 6532 0f08     단계 번호 초기화
        CLR    <sub_state               ; 6534 0f0b
        CLR    <sub_state2              ; 6536 0f0e
        RTS                             ; 6538 39

* ---- attract_ranking: attract_state 4. 로고와 순위표
attract_ranking
        LDA    <credits_old             ; 6539 9624     코인이 들어오면
        CMPA   <credits                 ; 653B 9123
        LBCS   restart_title            ; 653D 1025ff72 타이틀로
        LDA    <game_state              ; 6541 9608     0 지우기, 1 그리기, 2 대기
        LDY    #ranking_tbl             ; 6543 108ed0c1 순위표 단계 표
        LSLA                            ; 6547 48
        JSR    [A,Y]                    ; 6548 adb6

* ---- render_objects: 객체를 정렬해 스프라이트 버퍼에 쓴다 (타이틀과 순위표에서 공용)
render_objects
        JSR    calc_draw_flip           ; 654A bd98d8   화면 방향에 맞춘 뒤집기 값을 정한다
        JMP    build_sprites            ; 654D 7e98e8   객체 -> sprite_buf

* ---- ranking_clear: 순위표 0단계. 화면 지우기 요청
ranking_clear
        TST    <task_busy               ; 6550 0d6a     앞선 작업이 끝나기를 기다린다
        BNE    loc_6560                 ; 6552 260c     아직 지우는 중
        LDA    #$01                     ; 6554 8601     작업이 끝날 때까지 다음 단계는 멈춘다
        STA    <task_busy               ; 6556 976a
        LDD    #$00C0                   ; 6558 cc00c0   작업 0: 화면 지우기
        JSR    post_task                ; 655B bd665c
        INC    <game_state              ; 655E 0c08
loc_6560
        RTS                             ; 6560 39

* ---- ranking_draw: 순위표 1단계. 로고, 제작사, 순위표, 크레딧을 그린다
ranking_draw
        TST    <task_busy               ; 6561 0d6a     화면을 다 지울 때까지
        BNE    loc_657B                 ; 6563 2616     아직 지우는 중
        JSR    clear_top_line           ; 6565 bd641a   윗줄은 비워 둔다
        LDA    #$07                     ; 6568 8607     로고용 팔레트
        STA    IO_PALBANK               ; 656A b72200
        BSR    place_logo               ; 656D 8d0d     로고 배치
        LDX    #ranking_tasks           ; 656F 8ed165   이 화면에 쓸 작업 목록
        JSR    post_task_list           ; 6572 bd666f   글자와 순위표를 요청
        LDA    #$C0                     ; 6575 86c0     192프레임 보여준다
        STA    <wait_timer              ; 6577 9706
        INC    <game_state              ; 6579 0c08
loc_657B
        RTS                             ; 657B 39

* ---- place_logo: 스프라이트와 타일로 된 로고를 배치한다 (타이틀, 순위표, 이름 입력에서 사용)
* 타이틀 화면에 나오므로 로고로 추정한다. 그래픽은 확인하지 않았다.
place_logo
        BSR    place_logo_sprites       ; 657C 8d02     스프라이트 부분
        BRA    loc_65AE                 ; 657E 202e     이어서 마지막 한 개와 배경 타일

* ---- place_logo_sprites: 16픽셀 폭 두 개짜리 12개와 한 개짜리 9개를 놓는다
place_logo_sprites
        LDX    #obj0_on                 ; 6580 8e2c00   obj0부터 12개를 빌려 쓴다
        LDU    #logo_sprites            ; 6583 ced0c7   로고 스프라이트 표
        LDA    #$0C                     ; 6586 860c     두 개짜리 12개
        STA    <tmp_50                  ; 6588 9750
loc_658A
        BSR    place_logo_pair          ; 658A 8d36
        LEAX   <$38,X                   ; 658C 308838   다음 객체
        DEC    <tmp_50                  ; 658F 0a50
        BNE    loc_658A                 ; 6591 26f7
        LDA    #$09                     ; 6593 8609     한 개짜리 9개는 작은 객체에
        STA    <tmp_50                  ; 6595 9750
        LDX    #sub0_on                 ; 6597 8e2fb8   작은 객체의 처음
loc_659A
        LDD    ,U++                     ; 659A ecc1     X, Y
        STA    ,X                       ; 659C a784     X좌표를 사용 중 표시로도 쓴다 (0이 아니면 됨)
        STA    <<4,X                    ; 659E a704
        STB    <<6,X                    ; 65A0 e706
        LDD    ,U++                     ; 65A2 ecc1     타일, 속성
        STD    <<8,X                    ; 65A4 ed08     +8 타일, +9 속성
        LEAX   <$20,X                   ; 65A6 308820   다음 작은 객체
        DEC    <tmp_50                  ; 65A9 0a50
        BNE    loc_659A                 ; 65AB 26ed     9개 모두
        RTS                             ; 65AD 39
loc_65AE
        LDX    #obj13_on                ; 65AE 8e2ed8   마지막 한 개는 obj13에
        LDU    #logo_last_sprite        ; 65B1 ced11b   마지막 항목
        LDD    ,U++                     ; 65B4 ecc1     X, Y
        STA    ,X                       ; 65B6 a784
        STA    <<4,X                    ; 65B8 a704
        STB    <<6,X                    ; 65BA e706
        LDD    ,U++                     ; 65BC ecc1     타일, 속성
        STD    <<8,X                    ; 65BE ed08
        BRA    draw_logo_tiles          ; 65C0 2022     이어서 배경 타일

* ---- place_logo_pair: 표에서 4바이트를 읽어 나란한 스프라이트 두 개를 놓는다. X = 객체, U = 표
place_logo_pair
        LDD    ,U++                     ; 65C2 ecc1     X, Y
        STA    ,X                       ; 65C4 a784     두 스프라이트 모두 사용 중으로
        STA    <$28,X                   ; 65C6 a78828   +$28: 둘째 스프라이트 사용 중
        STA    <<4,X                    ; 65C9 a704
        ADDA   #$10                     ; 65CB 8b10     둘째는 X로 16픽셀 옆
        STA    <$2C,X                   ; 65CD a7882c   +$2C: 둘째 X
        STB    <<6,X                    ; 65D0 e706     Y는 같다
        STB    <$2E,X                   ; 65D2 e7882e
        LDD    ,U++                     ; 65D5 ecc1     두 타일 번호
        STA    <<8,X                    ; 65D7 a708     +8: 첫째 타일
        STB    <$30,X                   ; 65D9 e78830   +$30: 둘째 타일
        LDA    #$70                     ; 65DC 8670     색 0, 뒤집기 없음(비트 4 = 1), 타일 비트 7 = 1
        STA    <<9,X                    ; 65DE a709
        STA    <$31,X                   ; 65E0 a78831
        RTS                             ; 65E3 39

* ---- draw_logo_tiles: 로고 주변의 배경 타일을 직접 그린다
draw_logo_tiles
        LDX    #vram_logo_mid           ; 65E4 8e3f33
        LDY    #logo_mid_tiles          ; 65E7 108ed15b 2 x 5 타일
        LDA    #$05                     ; 65EB 8605     다섯 줄
loc_65ED
        LDU    ,Y++                     ; 65ED eea1     한 번에 두 칸
        STU    ,X                       ; 65EF ef84
        LEAX   <$20,X                   ; 65F1 308820   다음 줄
        DECA                            ; 65F4 4a
        BNE    loc_65ED                 ; 65F5 26f6
        LDX    #vram_logo_l             ; 65F7 8e3c77   한쪽 장식 3 x 5
        LDU    #logo_l_tiles            ; 65FA ced11f   타일 15개
        BSR    copy_block_3x5           ; 65FD 8d16
        LDX    #cram_logo_l             ; 65FF 8e3877   같은 자리의 색과 뒤집기
        LDU    #logo_l_colors           ; 6602 ced12e   색 15개
        BSR    copy_block_3x5           ; 6605 8d0e
        LDX    #vram_logo_r             ; 6607 8e3f37   다른 쪽 장식 3 x 5
        LDU    #logo_r_tiles            ; 660A ced13d   타일 15개
        BSR    copy_block_3x5           ; 660D 8d06
        LDX    #cram_logo_r             ; 660F 8e3b37   색은 아래 루틴으로 이어서 복사
        LDU    #logo_r_colors           ; 6612 ced14c   색 15개

* ---- copy_block_3x5: U의 15바이트를 화면의 3 x 5 칸에 복사한다. X = 화면 주소
copy_block_3x5
        LDA    #$05                     ; 6615 8605     다섯 줄
        STA    <tmp_50                  ; 6617 9750
loc_6619
        LDB    #$03                     ; 6619 c603     한 줄에 세 칸
loc_661B
        LDA    ,U+                      ; 661B a6c0
        STA    ,X+                      ; 661D a780
        DECB                            ; 661F 5a
        BNE    loc_661B                 ; 6620 26f9     세 칸
        LEAX   <$1D,X                   ; 6622 30881d   다음 줄의 처음 ($20 - 3)
        DEC    <tmp_50                  ; 6625 0a50
        BNE    loc_6619                 ; 6627 26f0     다섯 줄
        RTS                             ; 6629 39

* ---- ranking_wait: 순위표 2단계. 시간이 지나면 대기 화면을 처음부터 되풀이한다
ranking_wait
        DEC    <wait_timer              ; 662A 0a06     192프레임
        BNE    loc_6637                 ; 662C 2609
        JSR    clear_objects            ; 662E bd6a62   로고를 치운다
        CLR    <game_state              ; 6631 0f08
        CLR    <sub_state               ; 6633 0f0b
        CLR    <attract_state           ; 6635 0f05     attract_state 0으로
loc_6637
        RTS                             ; 6637 39

* ---- attract_story: attract_state 2. 연출 장면 (11단계, 처리 루틴은 $6D0C 이후)
attract_story
        LDA    <credits_old             ; 6638 9624     코인이 들어오면
        CMPA   <credits                 ; 663A 9123
        LBCS   restart_title            ; 663C 1025fe73 타이틀로
        LDA    <game_state              ; 6640 9608     연출의 세부 단계
        LDY    #story_tbl               ; 6642 108ed170 연출 단계 표
        LSLA                            ; 6646 48
        JSR    [A,Y]                    ; 6647 adb6
        JSR    calc_draw_flip           ; 6649 bd98d8   화면 방향에 맞춘 뒤집기 값
        JMP    build_sprites            ; 664C 7e98e8   객체 -> sprite_buf
