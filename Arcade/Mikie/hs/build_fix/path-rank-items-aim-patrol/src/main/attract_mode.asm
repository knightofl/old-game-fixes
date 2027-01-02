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
        LDX    #attract_state_tbl       ; 6349 8ecec0   단계별 루틴 표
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
        JSR    post_task                ; 6387 bd6643   현재 플레이어 점수
        INCB                            ; 638A 5c       인자 2 = 다른 플레이어
        JSR    post_task                ; 638B bd6643   다른 플레이어 점수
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
        LBSR   show_new_credit          ; 63A9 1700f5   크레딧 수가 바뀌면 다시 표시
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
        LBNE   restart_title            ; 63C1 102600f3 아니면 타이틀을 처음부터 다시 그린다
loc_63C5
        LDA    <game_state              ; 63C5 9608     타이틀의 세부 단계
        LSLA                            ; 63C7 48
        LDY    #title_tbl               ; 63C8 108ececa 5단계 표
        JSR    [A,Y]                    ; 63CC adb6     세부 단계 실행
        JMP    render_objects           ; 63CE 7e654f   스프라이트 갱신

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
        JSR    clear_objects            ; 63E8 bd6a4d   객체를 모두 비운다
        LDA    #$01                     ; 63EB 8601
        STA    <task_busy               ; 63ED 976a     작업이 끝나면 0이 된다
        LDD    #$00C0                   ; 63EF cc00c0   작업 0(화면 지우기), 색 $C0
        JSR    post_task                ; 63F2 bd6643
        INC    <game_state              ; 63F5 0c08     다음 단계로
loc_63F7
        RTS                             ; 63F7 39

* ---- title_draw: 타이틀 1단계. 로고와 글자를 그린다
title_draw
        TST    <task_busy               ; 63F8 0d6a     화면을 다 지울 때까지 기다린다
        BNE    loc_6419                 ; 63FA 261d     아직 지우는 중
        BSR    clear_top_line           ; 63FC 8d21     윗줄(점수 자리)을 비운다
        LDA    #$07                     ; 63FE 8607     로고용 팔레트
        STA    IO_PALBANK               ; 6400 b72200
        JSR    place_logo               ; 6403 bd6586   로고 배치
        LDB    #$11                     ; 6406 c611     색 메시지 $11 = "HIGHSCHOOL GRAFFITI / MIKIE" 부제
        JSR    task_print_color_msg     ; 6408 bd730a   바로 그린다 (mikie에는 없는 부분)
        LDX    #title_tasks             ; 640B 8eced4   보너스 안내, 로고 글자, 제작사, 크레딧
        JSR    post_task_list           ; 640E bd6656   목록 전체를 요청
        LDA    <credits                 ; 6411 9623     이미 시작할 수 있으면
        ORA    <free_play               ; 6413 9a40     무료 플레이도 시작할 수 있다
        BNE    loc_641A                 ; 6415 2603     START 안내로 바로 간다
        INC    <game_state              ; 6417 0c08     아니면 코인 안내로
loc_6419
        RTS                             ; 6419 39
loc_641A
        LDA    #$04                     ; 641A 8604     4 = START 안내 단계
        STA    <game_state              ; 641C 9708
        RTS                             ; 641E 39

* ---- clear_top_line: 화면 맨 윗줄(1P 표시가 있는 줄) 28칸을 빈칸으로
clear_top_line
        LDU    #vram_label_1p           ; 641F ce3c5f   윗줄의 첫 칸
        LDD    #$1C10                   ; 6422 cc1c10   A = 28칸, B = 빈칸 타일
loc_6425
        STB    ,U                       ; 6425 e7c4
        LEAU   <$20,U                   ; 6427 33c820   한 칸 옆은 $20 뒤
        DECA                            ; 642A 4a
        BNE    loc_6425                 ; 642B 26f8
        RTS                             ; 642D 39

* ---- title_ask_coin: 타이틀 2단계. "PLEASE DEPOSIT COIN"
title_ask_coin
        LDD    #$0106                   ; 642E cc0106   작업 1, 메시지 6
        JSR    post_task                ; 6431 bd6643
        LDA    #$80                     ; 6434 8680     128프레임 보여준다
        STA    <wait_timer              ; 6436 9706
        INC    <game_state              ; 6438 0c08
        RTS                             ; 643A 39

* ---- title_wait: 타이틀 3단계. 시간이 지나면 다음 대기 화면으로
title_wait
        DEC    <wait_timer              ; 643B 0a06     약 2초
        BNE    loc_6443                 ; 643D 2604     아직 기다리는 중
        INC    <attract_state           ; 643F 0c05     attract_state 2 = 연출 장면
        CLR    <game_state              ; 6441 0f08
loc_6443
        LDA    <wait_timer              ; 6443 9606     아래 비교는 결과가 없다. 분기 대상이 바로 다음 명령이라 지운 기능의 흔적으로 보인다
        CMPA   #$38                     ; 6445 8138
        BCS    loc_6449                 ; 6447 2500     어느 쪽이든 RTS
loc_6449
        RTS                             ; 6449 39

* ---- title_push_start: 타이틀 4단계. "PRESS START"와 가능한 인원을 깜박인다
title_push_start
        DEC    <wait_timer              ; 644A 0a06     시간이 다 되면 다음 대기 화면
        BEQ    title_done               ; 644C 2739     다음 화면으로
        BSR    check_konami_text        ; 644E 8d43     복제 방지 검사
        LDD    #$02C4                   ; 6450 cc02c4   작업 2: 글자색 $C4
        JSR    post_task                ; 6453 bd6643
        LDD    #$0103                   ; 6456 cc0103   작업 1: "PRESS START"
        JSR    post_task                ; 6459 bd6643
        LDA    <blink_timer             ; 645C 9607     64프레임 주기
        INC    <blink_timer             ; 645E 0c07     깜박임 박자
        ANDA   #$3F                     ; 6460 843f     64로 나눈 나머지
        BEQ    loc_646F                 ; 6462 270b     주기의 처음에 인원 안내를 쓴다
        CMPA   #$28                     ; 6464 8128     40프레임째에
        BNE    loc_646E                 ; 6466 2606     그 밖의 프레임에는 할 일 없음
        LDD    #$0185                   ; 6468 cc0185   메시지 5를 지운다 (비트 7 = 지우기)
        JSR    post_task                ; 646B bd6643
loc_646E
        RTS                             ; 646E 39
loc_646F
        LDA    <credits                 ; 646F 9623     1크레딧 유료면 1인용만
        DECA                            ; 6471 4a
        ORA    <free_play               ; 6472 9a40
        BNE    loc_647D                 ; 6474 2607     2크레딧 이상이거나 무료
        LDD    #$0104                   ; 6476 cc0104   "ONE PLAYER ONLY"
        JSR    post_task                ; 6479 bd6643
        RTS                             ; 647C 39
loc_647D
        LDD    #$0105                   ; 647D cc0105   "ONE OR TWO PLAYERS"
        JSR    post_task                ; 6480 bd6643
        LBSR   check_konami_nam         ; 6483 1709d1   다른 복제 방지 검사(화면의 문자 합, $6E57)도 여기서 실행된다
        RTS                             ; 6486 39
title_done
        JSR    clear_sprite_buf         ; 6487 bd676c   로고 스프라이트를 지운다
        INC    <attract_state           ; 648A 0c05     다음 대기 화면으로
        CLR    <game_state              ; 648C 0f08
        CLR    <wait_timer              ; 648E 0f06     대기 시간과 깜박임도 처음으로
        CLR    <blink_timer             ; 6490 0f07
        RTS                             ; 6492 39

* ---- check_konami_text: 복제 방지. 화면에 쓰인 "KONAMI"의 K와 O를 더해 본다
* 타일 $1B + $1F = $3A가 아니면 bad_copy_crash로 간다.
check_konami_text
        LDA    vram_konami_k            ; 6493 b63d62   'K' 자리
        ADDA   vram_konami_o            ; 6496 bb3d82   'O' 자리
        CMPA   #$3A                     ; 6499 813a     정상 값
        BEQ    loc_64A0                 ; 649B 2703     정상
        LBSR   bad_copy_crash           ; 649D 17019e   글자가 바뀌었으면 폭주시킨다
loc_64A0
        RTS                             ; 64A0 39

* ---- show_new_credit: 크레딧 수가 바뀌었으면 다시 표시하고 대기 시간을 늘린다
show_new_credit
        LDA    <credits                 ; 64A1 9623
        CMPA   <credits_old             ; 64A3 9124     직전 프레임과 같으면 할 일 없음
        BEQ    loc_64B7                 ; 64A5 2710     바뀌지 않았다
        LDA    #$F0                     ; 64A7 86f0     240프레임
        STA    <wait_timer              ; 64A9 9706     안내를 다시 충분히 보여준다
        LDD    #$03C0                   ; 64AB cc03c0   작업 3: 숫자색 $C0
        JSR    post_task                ; 64AE bd6643
        LDD    #$0AC0                   ; 64B1 cc0ac0   작업 $0A: 크레딧 표시
        JMP    post_task                ; 64B4 7e6643
loc_64B7
        RTS                             ; 64B7 39

* ---- restart_title: 코인이 들어오면 어떤 대기 화면에서든 타이틀로 돌아간다
restart_title
        JSR    clear_sprite_buf         ; 64B8 bd676c   보이던 스프라이트를 치운다
        CLR    <blink_timer             ; 64BB 0f07
        CLR    <game_state              ; 64BD 0f08     단계 번호를 모두 처음으로
        CLR    <sub_state               ; 64BF 0f0b
        CLR    <sub_state2              ; 64C1 0f0e
        LDA    #$01                     ; 64C3 8601     attract_state 1 = 타이틀
        STA    <attract_state           ; 64C5 9705     다음 프레임부터 타이틀
        LDA    #$FF                     ; 64C7 86ff     255프레임
        STA    <wait_timer              ; 64C9 9706
        RTS                             ; 64CB 39

* ---- attract_demo: attract_state 3. 저장된 입력으로 게임을 보여준다
* 2-6단계는 실제 게임과 같은 루틴이다. game_active = 0이므로 read_player_input이 demo_input을 읽는다.
attract_demo
        LDA    <credits_old             ; 64CC 9624     코인이 들어왔는가
        CMPA   <credits                 ; 64CE 9123
        BCS    restart_title            ; 64D0 25e6     들어왔으면 타이틀로
        LDA    <game_state              ; 64D2 9608     데모의 세부 단계
        LSLA                            ; 64D4 48
        LDY    #demo_tbl                ; 64D5 108ecee3 데모 단계 표
        JMP    [A,Y]                    ; 64D9 6eb6     처리 루틴에서 바로 IRQ로 돌아간다

* ---- demo_clear: 데모 0단계. 상태를 비우고 화면 지우기를 요청한다
demo_clear
        TST    <task_busy               ; 64DB 0d6a
        BNE    loc_64F3                 ; 64DD 2614     아직 지우는 중
        INC    <game_state              ; 64DF 0c08
        CLR    <retry_flag              ; 64E1 0f82     방을 처음 시작하는 것으로
        JSR    clear_objects            ; 64E3 bd6a4d   이전 화면의 객체를 치운다
        CLR    <stage_ready             ; 64E6 0f85     방 시작 연출부터
        CLR    obj0_state               ; 64E8 7f2c01   주인공의 동작 상태
        INC    <task_busy               ; 64EB 0c6a
        LDD    #$00C0                   ; 64ED cc00c0   작업 0: 화면 지우기
        JMP    post_task                ; 64F0 7e6643
loc_64F3
        RTS                             ; 64F3 39

* ---- demo_setup: 데모 1단계. 입력 데이터, 화면 방향, 잔기를 준비한다
demo_setup
        TST    <task_busy               ; 64F4 0d6a     화면을 다 지울 때까지
        BNE    loc_652F                 ; 64F6 2637     아직 지우는 중
        LDA    #$07                     ; 64F8 8607     팔레트 뱅크 7
        STA    IO_PALBANK               ; 64FA b72200
        LDX    #demo_input              ; 64FD 8ecef3   저장된 입력의 처음
        STX    <demo_ptr                ; 6500 9f3c     read_player_input이 여기서부터 읽는다
        LDA    #$01                     ; 6502 8601     화면 방향 맞추기
        LDB    IO_DSW3                  ; 6504 f62403
        ANDB   #$01                     ; 6507 c401
        BNE    loc_650D                 ; 6509 2602     DIP가 OFF면 그대로
        EORA   #$01                     ; 650B 8801
loc_650D
        STA    IO_FLIP                  ; 650D b72006   화면 방향 확정
        CLRB                            ; 6510 5f       1인용, 1P 차례
        STB    <two_players             ; 6511 d71f
        STB    <cur_player              ; 6513 d71e
        LDA    #$01                     ; 6515 8601     첫 프레임에 바로 첫 항목을 읽게 한다
        STA    <demo_timer              ; 6517 973b
        JSR    clear_sprite_buf         ; 6519 bd676c
        LDA    #$03                     ; 651C 8603     데모의 잔기 3
        STA    <player_state            ; 651E 9770
        LDD    #$0B00                   ; 6520 cc0b00   작업 $0B: 남은 잔기 표시
        JSR    post_task                ; 6523 bd6643
        LDD    #$0101                   ; 6526 cc0101   A = B = 1
        STA    <sub_state               ; 6529 970b     START 표시 단계(0)를 건너뛴다
        STB    <wait_timer              ; 652B d706     다음 프레임에 바로 진행
        INC    <game_state              ; 652D 0c08     방 불러오기로
loc_652F
        RTS                             ; 652F 39

* ---- demo_end: 데모 7단계. 주인공이 잡히면 데모를 끝내고 순위표로
demo_end
        JSR    clear_sprite_buf         ; 6530 bd676c   게임 화면의 스프라이트를 치운다
        CLR    <player_caught           ; 6533 0fb2     잡힘 표시 해제
        INC    <attract_state           ; 6535 0c05     attract_state 4 = 순위표
        CLR    <game_state              ; 6537 0f08     단계 번호 초기화
        CLR    <sub_state               ; 6539 0f0b
        CLR    <sub_state2              ; 653B 0f0e
        RTS                             ; 653D 39

* ---- attract_ranking: attract_state 4. 로고와 순위표
attract_ranking
        LDA    <credits_old             ; 653E 9624     코인이 들어오면
        CMPA   <credits                 ; 6540 9123
        LBCS   restart_title            ; 6542 1025ff72 타이틀로
        LDA    <game_state              ; 6546 9608     0 지우기, 1 그리기, 2 대기
        LDY    #ranking_tbl             ; 6548 108ecf37 순위표 단계 표
        LSLA                            ; 654C 48
        JSR    [A,Y]                    ; 654D adb6

* ---- render_objects: 객체를 정렬해 스프라이트 버퍼에 쓴다 (타이틀과 순위표에서 공용)
render_objects
        JSR    calc_draw_flip           ; 654F bd98ea   화면 방향에 맞춘 뒤집기 값을 정한다
        JMP    build_sprites            ; 6552 7e98fa   객체 -> sprite_buf

* ---- ranking_clear: 순위표 0단계. 화면 지우기 요청
ranking_clear
        TST    <task_busy               ; 6555 0d6a     앞선 작업이 끝나기를 기다린다
        BNE    loc_6565                 ; 6557 260c     아직 지우는 중
        LDA    #$01                     ; 6559 8601     작업이 끝날 때까지 다음 단계는 멈춘다
        STA    <task_busy               ; 655B 976a
        LDD    #$00C0                   ; 655D cc00c0   작업 0: 화면 지우기
        JSR    post_task                ; 6560 bd6643
        INC    <game_state              ; 6563 0c08
loc_6565
        RTS                             ; 6565 39

* ---- ranking_draw: 순위표 1단계. 로고, 제작사, 순위표, 크레딧을 그린다
ranking_draw
        TST    <task_busy               ; 6566 0d6a     화면을 다 지울 때까지
        BNE    loc_6585                 ; 6568 261b     아직 지우는 중
        JSR    clear_top_line           ; 656A bd641f   윗줄은 비워 둔다
        LDA    #$07                     ; 656D 8607     로고용 팔레트
        STA    IO_PALBANK               ; 656F b72200
        BSR    place_logo               ; 6572 8d12     로고 배치
        LDB    #$11                     ; 6574 c611     색 메시지 $11 = 부제
        JSR    task_print_color_msg     ; 6576 bd730a   타이틀과 같은 부제를 그린다
        LDX    #ranking_tasks           ; 6579 8ecfb3   이 화면에 쓸 작업 목록
        JSR    post_task_list           ; 657C bd6656   글자와 순위표를 요청
        LDA    #$C0                     ; 657F 86c0     192프레임 보여준다
        STA    <wait_timer              ; 6581 9706
        INC    <game_state              ; 6583 0c08
loc_6585
        RTS                             ; 6585 39

* ---- place_logo: 스프라이트와 타일로 된 로고를 배치한다 (타이틀, 순위표, 이름 입력에서 사용)
* 타이틀 화면에 나오므로 로고로 추정한다. 그래픽은 확인하지 않았다.
place_logo
        BSR    place_logo_sprites       ; 6586 8d02     스프라이트 부분
        BRA    loc_65B8                 ; 6588 202e     이어서 마지막 한 개와 배경 타일

* ---- place_logo_sprites: 16픽셀 폭 두 개짜리 12개와 한 개짜리 9개를 놓는다
place_logo_sprites
        LDX    #obj0_on                 ; 658A 8e2c00   obj0부터 12개를 빌려 쓴다
        LDU    #logo_sprites            ; 658D cecf3d   로고 스프라이트 표
        LDA    #$0C                     ; 6590 860c     두 개짜리 12개
        STA    <tmp_50                  ; 6592 9750
loc_6594
        BSR    place_logo_pair          ; 6594 8d36
        LEAX   <$38,X                   ; 6596 308838   다음 객체
        DEC    <tmp_50                  ; 6599 0a50
        BNE    loc_6594                 ; 659B 26f7
        LDA    #$09                     ; 659D 8609     한 개짜리 9개는 작은 객체에
        STA    <tmp_50                  ; 659F 9750
        LDX    #sub0_on                 ; 65A1 8e2fb8   작은 객체의 처음
loc_65A4
        LDD    ,U++                     ; 65A4 ecc1     X, Y
        STA    ,X                       ; 65A6 a784     X좌표를 사용 중 표시로도 쓴다 (0이 아니면 됨)
        STA    <<4,X                    ; 65A8 a704
        STB    <<6,X                    ; 65AA e706
        LDD    ,U++                     ; 65AC ecc1     타일, 속성
        STD    <<8,X                    ; 65AE ed08     +8 타일, +9 속성
        LEAX   <$20,X                   ; 65B0 308820   다음 작은 객체
        DEC    <tmp_50                  ; 65B3 0a50
        BNE    loc_65A4                 ; 65B5 26ed     9개 모두
        RTS                             ; 65B7 39
loc_65B8
        LDX    #obj13_on                ; 65B8 8e2ed8   마지막 한 개는 obj13에
        LDU    #logo_last_sprite        ; 65BB cecf91   마지막 항목
        LDD    ,U++                     ; 65BE ecc1     X, Y
        STA    ,X                       ; 65C0 a784
        STA    <<4,X                    ; 65C2 a704
        STB    <<6,X                    ; 65C4 e706
        LDD    ,U++                     ; 65C6 ecc1     타일, 속성
        STD    <<8,X                    ; 65C8 ed08
        BRA    loc_65EE                 ; 65CA 2022     이어서 배경 타일

* ---- place_logo_pair: 표에서 4바이트를 읽어 나란한 스프라이트 두 개를 놓는다. X = 객체, U = 표
place_logo_pair
        LDD    ,U++                     ; 65CC ecc1     X, Y
        STA    ,X                       ; 65CE a784     두 스프라이트 모두 사용 중으로
        STA    <$28,X                   ; 65D0 a78828   +$28: 둘째 스프라이트 사용 중
        STA    <<4,X                    ; 65D3 a704
        ADDA   #$10                     ; 65D5 8b10     둘째는 X로 16픽셀 옆
        STA    <$2C,X                   ; 65D7 a7882c   +$2C: 둘째 X
        STB    <<6,X                    ; 65DA e706     Y는 같다
        STB    <$2E,X                   ; 65DC e7882e
        LDD    ,U++                     ; 65DF ecc1     두 타일 번호
        STA    <<8,X                    ; 65E1 a708     +8: 첫째 타일
        STB    <$30,X                   ; 65E3 e78830   +$30: 둘째 타일
        LDA    #$70                     ; 65E6 8670     색 0, 뒤집기 없음(비트 4 = 1), 타일 비트 7 = 1
        STA    <<9,X                    ; 65E8 a709
        STA    <$31,X                   ; 65EA a78831
        RTS                             ; 65ED 39
loc_65EE
        LDX    #vram_logo_l             ; 65EE 8e3c77   한쪽 장식 3 x 5
        LDU    #logo_l_tiles            ; 65F1 cecf95   타일 15개
        BSR    copy_block_3x5           ; 65F4 8d06
        LDX    #vram_logo_r             ; 65F6 8e3f37
        LDU    #logo_r_tiles            ; 65F9 cecfa4   색 15개

* ---- copy_block_3x5: U의 15바이트를 화면의 3 x 5 칸에 복사한다. X = 화면 주소
copy_block_3x5
        LDA    #$05                     ; 65FC 8605     다섯 줄
        STA    <tmp_50                  ; 65FE 9750
loc_6600
        LDB    #$03                     ; 6600 c603     한 줄에 세 칸
loc_6602
        LDA    ,U+                      ; 6602 a6c0
        STA    ,X+                      ; 6604 a780
        DECB                            ; 6606 5a
        BNE    loc_6602                 ; 6607 26f9     세 칸
        LEAX   <$1D,X                   ; 6609 30881d   다음 줄의 처음 ($20 - 3)
        DEC    <tmp_50                  ; 660C 0a50
        BNE    loc_6600                 ; 660E 26f0     다섯 줄
        RTS                             ; 6610 39

* ---- ranking_wait: 순위표 2단계. 시간이 지나면 대기 화면을 처음부터 되풀이한다
ranking_wait
        DEC    <wait_timer              ; 6611 0a06     192프레임
        BNE    loc_661E                 ; 6613 2609
        JSR    clear_objects            ; 6615 bd6a4d   로고를 치운다
        CLR    <game_state              ; 6618 0f08
        CLR    <sub_state               ; 661A 0f0b
        CLR    <attract_state           ; 661C 0f05     attract_state 0으로
loc_661E
        RTS                             ; 661E 39

* ---- attract_story: attract_state 2. 연출 장면 (11단계, 처리 루틴은 $6CF7 이후)
attract_story
        LDA    <credits_old             ; 661F 9624     코인이 들어오면
        CMPA   <credits                 ; 6621 9123
        LBCS   restart_title            ; 6623 1025fe91 타이틀로
        LDA    <game_state              ; 6627 9608     연출의 세부 단계
        LDY    #story_tbl               ; 6629 108ecfbe 연출 단계 표
        LSLA                            ; 662D 48
        JSR    [A,Y]                    ; 662E adb6
        JSR    calc_draw_flip           ; 6630 bd98ea   화면 방향에 맞춘 뒤집기 값
        JMP    build_sprites            ; 6633 7e98fa   객체 -> sprite_buf
