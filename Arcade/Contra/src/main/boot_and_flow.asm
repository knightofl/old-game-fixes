* boot_and_flow - 시작 주소 $8000
* 전원 켜기, 수직 귀선 인터럽트(게임 전체가 이 안에서 돈다), 그리기 명령 대기열, 어트랙트 모드와 게임 단계의 큰 흐름.

* RESET 진입점. 뱅크 0을 골라 그곳의 RAM 검사를 돌린다(DP = 0); 검사는 boot_check_roms 로 돌아온다.
        SETDP  $00
boot_reset
        CLRA                            ; 8000 4f
        STA    >K1_CTRL7                ; 8001 b70007  비디오 칩의 인터럽트를 모두 끔
        STA    <$00F0                   ; 8004 97f0  shadow_ctrl7, DP = 0으로 접근
        STA    IO_BANKSWITCH            ; 8006 b77000  뱅크 0
        JMP    reset_hw_ram_test        ; 8009 7e6111  RAM 검사, 그 뒤 boot_check_roms

* RAM 검사 뒤: 두 프로그램 ROM의 체크섬, 이어서 화면에 결과 목록. 실패하면 기계를 다시 시작한다.
        SETDP  $10
boot_check_roms
        LDU    #rom_checksums           ; 800C ce80e6
        LDD    #$0000                   ; 800F cc0000  합은 0에서 시작
        STD    <tmp5c                   ; 8012 dd5c
        LDD    #$0008                   ; 8014 cc0008  첫 뱅크 0, 뱅크 8개: 17A 의 칩
        STD    <tmp5e                   ; 8017 dd5e
boot_sum_17a
        JSR    boot_sum_bank            ; 8019 bd80d3
        INC    <tmp5e                   ; 801C 0c5e  다음 뱅크
        DEC    <tmp5f                   ; 801E 0a5f
        BNE    boot_sum_17a             ; 8020 26f7
        CMPD   ,U++                     ; 8022 10a3c1  기대하는 합 E686
        BEQ    loc_802D                 ; 8025 2706
        LDA    <tmp58                   ; 8027 9658  ROM이 불량일 때만
        ORA    #$80                     ; 8029 8a80
        STA    <tmp58                   ; 802B 9758
loc_802D
        LDX    #$8000                   ; 802D 8e8000  $8000 바이트, FFFF에서 끝남: 18A 칩의 고정된 절반
        LDY    #$0000                   ; 8030 108e0000
        JSR    sum_bytes_down           ; 8034 bd80c5
        STD    <tmp5c                   ; 8037 dd5c  뱅크 8-B를 고정 ROM의 합에 더함
        LDD    #$0804                   ; 8039 cc0804  첫 뱅크 8, 뱅크 4개: 18A 의 나머지 절반
        STD    <tmp5e                   ; 803C dd5e
boot_sum_18a
        JSR    boot_sum_bank            ; 803E bd80d3
        INC    <tmp5e                   ; 8041 0c5e
        DEC    <tmp5f                   ; 8043 0a5f
        BNE    boot_sum_18a             ; 8045 26f7
        CMPD   ,U++                     ; 8047 10a3c1  기대하는 합 5106
        BEQ    loc_8052                 ; 804A 2706
        LDA    <tmp59                   ; 804C 9659  ROM이 불량일 때만
        ORA    #$80                     ; 804E 8a80
        STA    <tmp59                   ; 8050 9759
loc_8052
        CLRA                            ; 8052 4f
        STA    IO_BANKSWITCH            ; 8053 b77000  뱅크 0
        JSR    video_ram_clear          ; 8056 bd630e  비디오 RAM을 모두 지움
        LDA    #$00                     ; 8059 8600  글은 색 0
        STA    <text_attr               ; 805B 9764
        LDB    #$08                     ; 805D c608  메시지 8: RAM과 ROM의 이름과 위치
        JSR    cmd_text                 ; 805F bd65eb
        LDD    #$0600                   ; 8062 cc0600  6줄, 오류 수 0
        STD    <tmp5a                   ; 8065 dd5a
        LDY    #tmp54                   ; 8067 108e1054  플래그 6개 tmp54-tmp59: b7 불량, b0-6 = 0, 2 ... 0A (그 줄의 화면 오프셋)
boot_result_line
        LDX    #K1_TILE_A+$1A9          ; 806B 8e25a9  줄 0의 소자 이름 오른쪽
        LDU    #boot_tiles_ok           ; 806E ce80bf  "O K"
        LDA    ,Y                       ; 8071 a6a4
        BPL    loc_807A                 ; 8073 2a05  b7 꺼짐: 소자 정상
        INC    <tmp5b                   ; 8075 0c5b  검사에 실패한 뒤에만; 오류를 셈
        LDU    #boot_tiles_bad          ; 8077 ce80c2  "BAD"
loc_807A
        ANDA   #$7F                     ; 807A 847f  화면 오프셋을 보관
        LEAX   A,X                      ; 807C 3086
        BSR    boot_print_result        ; 807E 8d24
        LEAY   <<1,Y                    ; 8080 3121  다음 소자
        DEC    <tmp5a                   ; 8082 0a5a
        BNE    boot_result_line         ; 8084 26e5
        LDA    #$01                     ; 8086 8601  아래에서 워치독에 씀, 아무 값이나 됨
boot_wait
        LDB    #$05                     ; 8088 c605  $8000 번 도는 루프 5회: 목록을 읽을 시간
loc_808A
        LDX    #$8000                   ; 808A 8e8000
loc_808D
        STA    >IO_WATCHDOG             ; 808D b7001e  워치독을 달랜다
        LEAX   <<-1,X                   ; 8090 301f
        BNE    loc_808D                 ; 8092 26f9
        DECB                            ; 8094 5a
        BNE    loc_808A                 ; 8095 26f3
        LDA    <tmp5b                   ; 8097 965b  오류가 있나?
        LBNE   boot_reset               ; 8099 1026ff63  예: 처음부터 다시
        CLRA                            ; 809D 4f  뱅크 0
        STA    IO_BANKSWITCH            ; 809E b77000
        JMP    screen_test_init         ; 80A1 7e63e7  작업 RAM을 지우고 DIP 스위치를 읽은 뒤 main_start 에서 끝남

* 글자 3개를 찍는다. 입력: U = 타일 코드 3개, X = 타일 주소. 오른쪽으로 한 글자 = 주소 - $20 (돌아간 화면).
boot_print_result
        LDD    ,U                       ; 80A4 ecc4
        STA    ,X                       ; 80A6 a784
        STB    <-$20,X                  ; 80A8 e788e0  둘째 글자
        LDA    <<2,U                    ; 80AB a642  셋째 글자
        STA    <-$40,X                  ; 80AD a788c0
        CLRA                            ; 80B0 4f  세 칸에 색 0(색 RAM = 타일 RAM - $400)
        CLRB                            ; 80B1 5f
        STA    >-$400,X                 ; 80B2 a789fc00
        STA    >-$420,X                 ; 80B6 a789fbe0
        STA    >-$440,X                 ; 80BA a789fbc0
        RTS                             ; 80BE 39

* 타일 코드는 ASCII - $30: "O", 빈칸, "K"
boot_tiles_ok
        FCB    $1F,$10,$1B              ; 80BF

* "B", "A", "D"
boot_tiles_bad
        FCB    $12,$11,$14              ; 80C2

* 출력: D = 주소 Y 앞에 있는 X바이트의 16 비트 합.
sum_bytes_down
        CLRA                            ; 80C5 4f
        CLRB                            ; 80C6 5f
loc_80C7
        STA    >IO_WATCHDOG             ; 80C7 b7001e  워치독을 달랜다
        ADDB   ,-Y                      ; 80CA eba2  Y-1부터 아래로 감
        ADCA   #$00                     ; 80CC 8900  상위 바이트로 캐리
        LEAX   <<-1,X                   ; 80CE 301f
        BNE    loc_80C7                 ; 80D0 26f5
        RTS                             ; 80D2 39

* 뱅크 tmp5e의 바이트들을 tmp5c의 합에 더한다. 출력: D = 새 합.
boot_sum_bank
        LDA    <tmp5e                   ; 80D3 965e
        STA    IO_BANKSWITCH            ; 80D5 b77000  뱅크 선택
        LDX    #$2000                   ; 80D8 8e2000  $2000바이트
        LDY    #boot_reset              ; 80DB 108e8000  뱅크 창 6000-7FFF 의 끝
        BSR    sum_bytes_down           ; 80DF 8de4
        ADDD   <tmp5c                   ; 80E1 d35c
        STD    <tmp5c                   ; 80E3 dd5c
        RTS                             ; 80E5 39

* 기대하는 합: ROM 17A (뱅크 0-7), ROM 18A (뱅크 8-B와 고정 ROM), 셋째 워드는 읽지 않음. 앞의 둘은 ROM 이미지를 더한 합과 일치한다.
rom_checksums
        FDB    $E686                    ; 80E6
        FDB    $5106                    ; 80E8
        FDB    $868A                    ; 80EA

* 전원 투입 초기화의 끝(뱅크 0에서 들어옴): 사운드 CPU에 모노/스테레오를 알리고, 팔레트를 넣고, 인터럽트를 허용하고, 명령 루프로 들어간다.
main_start
        LDB    #$70                     ; 80EC c670  소리 70 = 스테레오
        LDA    <dsw3_inv                ; 80EE 962d
        BITA   #$08                     ; 80F0 8508  DSW3 b3, 반전: 섬 = 모노
        BEQ    loc_80F6                 ; 80F2 2702
        LDB    #$71                     ; 80F4 c671  소리 71 = 모노
loc_80F6
        JSR    sound_request            ; 80F6 bd89a3
        BSR    palette_load_stage       ; 80F9 8d5a  여기서 stage_palette 는 0: 첫 스테이지의 세트
        LDA    <shadow_ctrl7            ; 80FB 96f0
        ORA    #$12                     ; 80FD 8a12  b1 = 수직 귀선 인터럽트; b4는 참고 자료에 의미가 없음
        STA    <shadow_ctrl7            ; 80FF 97f0
        STA    >K1_CTRL7                ; 8101 b70007
        ANDCC  #$EF                     ; 8104 1cef  여기부터 CPU가 IRQ를 받음
        BRA    cmd_loop                 ; 8106 201e

* 명령 큐에서 항목 하나를 꺼내 처리기를 호출한다. A = 명령 * 2(캐리 꺼짐), B = 매개변수.
cmd_run ANDA   #$7F                     ; 8108 847f
        LDU    #$FFFF                   ; 810A ceffff  항목을 빈 것으로 표시(FFFF)
        STU    ,X++                     ; 810D ef81
        CMPX   #$11AF                   ; 810F 8c11af  큐의 마지막 워드는 11AE 에 있음
        BLS    loc_8117                 ; 8112 2303
        LDX    #cmd_queue               ; 8114 8e1170  처음으로 돌아감
loc_8117
        STX    <cmd_q_read              ; 8117 9f0e  명령이 도는 동안 인터럽트가 큐를 다시 채울 수 있음
        LDX    #cmd_table               ; 8119 8e812f
        STB    <cmd_tmp                 ; 811C d770  매개변수를 보관
        CLRB                            ; 811E 5f
        STB    IO_BANKSWITCH            ; 811F f77000  거의 모든 처리기는 뱅크 0에 있음
        LDB    <cmd_tmp                 ; 8122 d670
        JSR    [A,X]                    ; 8124 ad96  처리기, B = 매개변수

* 인터럽트 밖의 대기 루프: 명령의 b7이 꺼진 항목을 기다린다.
cmd_loop
        LDX    <cmd_q_read              ; 8126 9e0e
        LDD    ,X                       ; 8128 ec84
        LSLA                            ; 812A 48  b7을 캐리로, 표에 쓸 명령 * 2
        BCC    cmd_run                  ; 812B 24db
        BRA    cmd_loop                 ; 812D 20f7  비어 있음(FF)

* 그리기 명령의 처리기, 인덱스 = 명령: 0 화면 지우기(B = 색), 1 메시지 B(b7 지우기, b6 한 글자씩), 2 글자 색,
* 3 숫자 색, 4 점수 더하기(b7 플레이어 2), 5 점수 지우기, 6 점수 찍기, 7 낡은 항목, 8 9 B C F 없음, A 크레디트 줄,
* D 순위, E 보너스 목숨 글, 10 점수 열의 테두리(b0, b1 = 플레이어).
cmd_table
        FDB    cmd_clear_screen         ; 812F
        FDB    cmd_text                 ; 8131
        FDB    cmd_set_text_attr        ; 8133
        FDB    cmd_set_digit_attr       ; 8135
        FDB    cmd_add_score            ; 8137
        FDB    cmd_clear_score          ; 8139
        FDB    cmd_draw_score           ; 813B
        FDB    txt_free_play            ; 813D  루틴이 아니라 글 FREE PLAY. 무해: 명령 7을 요청하는 코드 없음
        FDB    cmd_nop                  ; 813F
        FDB    cmd_nop                  ; 8141
        FDB    cmd_draw_credits         ; 8143
        FDB    cmd_nop                  ; 8145
        FDB    cmd_nop                  ; 8147
        FDB    cmd_draw_ranking         ; 8149
        FDB    cmd_draw_bonus_info      ; 814B
        FDB    cmd_nop_0f               ; 814D
        FDB    cmd_draw_top_line        ; 814F

* 쓰이지 않음: 다음 명령들이 덮어쓸 값을 Y에 넣는다; 호출한 쪽을 찾지 못함
        LDY    palette_load             ; 8151 10be815b  $8157 에서 덮어쓴다

* 현재 스테이지의 팔레트 세트를 불러온다.
palette_load_stage
        LDA    <stage_palette           ; 8155 9692

* 스테이지 목록의 팔레트 세트 A를 불러온다. 입력: A = 번호.
palette_load_nr
        LDY    #palette_sets_stage      ; 8157 108e6da2  스테이지 세트 목록, 뱅크 9

* 128 색을 모두 불러온다. 입력: Y = 뱅크 9의 팔레트 세트 목록, A = 인덱스. 한 세트는 16 색을 가리키는 포인터 8개. 끝나면 뱅크 9가 선택된 채로 남는다.
palette_load
        STA    <saved_a                 ; 815B 97e7
        LDA    #$09                     ; 815D 8609  뱅크 9
        STA    IO_BANKSWITCH            ; 815F b77000
        LDA    <saved_a                 ; 8162 96e7
        LDX    #PALETTE                 ; 8164 8e0c00
        LDB    #$08                     ; 8167 c608  팔레트 8개
        STB    <tmp55                   ; 8169 d755
        LSLA                            ; 816B 48
        LDY    A,Y                      ; 816C 10aea6  세트
loc_816F
        LDU    ,Y                       ; 816F eea4  팔레트
        LDA    #$10                     ; 8171 8610  색 16개
        STA    <tmp54                   ; 8173 9754
loc_8175
        LDD    ,U++                     ; 8175 ecc1  색, ROM에는 상위 바이트가 먼저
        STB    ,X+                      ; 8177 e780  팔레트 RAM은 하위 바이트가 먼저 와야 한다
        STA    ,X+                      ; 8179 a780
        DEC    <tmp54                   ; 817B 0a54
        BNE    loc_8175                 ; 817D 26f6
        LEAY   <<2,Y                    ; 817F 3122  세트의 다음 포인터
        DEC    <tmp55                   ; 8181 0a55
        BNE    loc_816F                 ; 8183 26ea
        RTS                             ; 8185 39

* 수직 귀선 인터럽트: 한 프레임의 게임 로직 전체. 지난번에 채운 스프라이트 버퍼를 표시하고, 스크롤 레지스터를 쓰고, 소리 하나를 보내고, 입력을 읽고, 현재 모드를 실행한다.
irq_handler
        LDA    <shadow_ctrl7            ; 8186 96f0
        ANDA   #$FD                     ; 8188 84fd  b1 끔: 인터럽트 확인, 더는 걸리지 않게 한다
        STA    <shadow_ctrl7            ; 818A 97f0
        STA    >K1_CTRL7                ; 818C b70007
        STA    >K2_CTRL7                ; 818F b70067
        STA    >IO_WATCHDOG             ; 8192 b7001e  정기적인 워치독 리셋은 여기뿐
        LDA    <shadow_ctrl3            ; 8195 96f1
        EORA   #$08                     ; 8197 8808  b3 = 스프라이트 버퍼: 지난 프레임에 채운 쪽을 표시
        STA    <shadow_ctrl3            ; 8199 97f1
        STA    >K1_CTRL3                ; 819B b70003
        STA    >K2_CTRL3                ; 819E b70063
        LDA    <k1_scroll_x             ; 81A1 96be  첫째 칩의 스크롤
        STA    >K1_CTRL0                ; 81A3 b70000
        LDA    <k1_scroll_y             ; 81A6 96c0
        STA    >K1_CTRL2                ; 81A8 b70002
        LDA    k2_scroll_x              ; 81AB b63b3e  둘째 칩의 스크롤
        STA    >K2_CTRL0                ; 81AE b70060
        LDA    k2_scroll_y              ; 81B1 b63b40
        STA    >K2_CTRL2                ; 81B4 b70062
        JSR    sound_send_next          ; 81B7 bd89c1  프레임당 소리는 많아야 하나
        INC    <frame_count             ; 81BA 0c18
        LDA    #$06                     ; 81BC 8606  뱅크 6
        STA    IO_BANKSWITCH            ; 81BE b77000
        JSR    input_players            ; 81C1 bd60cf  두 조이스틱을 읽는다
        JSR    input_system             ; 81C4 bd6000  코인을 읽고 크레디트를 센다
        LDA    <game_running            ; 81C7 9617
        BNE    loc_81D6                 ; 81C9 260b  게임 중에는 코인 소리 없음
        LDA    <coin_edges              ; 81CB 96f5  이 프레임에 코인이나 서비스 스위치가 닫혔나?
        BEQ    loc_81D6                 ; 81CD 2707
        CLR    <coin_edges              ; 81CF 0ff5
        LDB    #$3B                     ; 81D1 c63b  코인 소리; 큐에 직접 넣으므로 데모 소리가 꺼져 있어도 난다
        JSR    sound_enqueue            ; 81D3 bd89b1
loc_81D6
        CLRA                            ; 81D6 4f  모드 처리 루틴은 뱅크 0에서 시작
        STA    IO_BANKSWITCH            ; 81D7 b77000
        LDA    <main_mode               ; 81DA 9601
        LSLA                            ; 81DC 48
        LDX    #main_mode_table         ; 81DD 8e81f0
        JSR    [A,X]                    ; 81E0 ad96  전원 투입, 어트랙트, 게임 또는 서비스 모드
        LDA    <shadow_ctrl7            ; 81E2 96f0
        ORA    #$02                     ; 81E4 8a02  인터럽트를 다시 켠다
        STA    <shadow_ctrl7            ; 81E6 97f0
        STA    >K1_CTRL7                ; 81E8 b70007
        CLRA                            ; 81EB 4f
        STA    IO_BANKSWITCH            ; 81EC b77000  명령 루프는 뱅크 0을 전제로 한다
        RTI                             ; 81EF 3b

* main_mode 처리 루틴: 0 전원 투입 초기화, 1 어트랙트, 2 게임, 3 서비스 모드
main_mode_table
        FDB    main_mode_init           ; 81F0
        FDB    mode_attract             ; 81F2
        FDB    mode_game                ; 81F4
        FDB    mode_service             ; 81F6

* 모드 3: 서비스 모드, 전부 뱅크 2에 있다.
mode_service
        LDA    #$02                     ; 81F8 8602  뱅크 2
        STA    IO_BANKSWITCH            ; 81FA b77000
        JSR    svc_run                  ; 81FD bd6002
        CLRA                            ; 8200 4f  뱅크 0으로 복귀
        STA    IO_BANKSWITCH            ; 8201 b77000
        RTS                             ; 8204 39

* 화면 뒤집기 스위치(DSW3 b0)를 제어 레지스터에 복사한다.
flip_screen_set
        LDB    <shadow_ctrl7            ; 8205 d6f0
        ANDB   #$F7                     ; 8207 c4f7  b3 = 화면 뒤집기
        LDA    <dsw3_inv                ; 8209 962d  스위치는 반전: 1 = 뒤집기 켬
        ANDA   #$01                     ; 820B 8401
        BEQ    loc_8211                 ; 820D 2702
        EORB   #$08                     ; 820F c808
loc_8211
        STB    <shadow_ctrl7            ; 8211 d7f0  첫째 칩에만 쓴다
        STB    >K1_CTRL7                ; 8213 f70007
        RTS                             ; 8216 39

* 모드 1: 어트랙트 단계를 실행하고, 스프라이트 목록을 만든 뒤, 시작 버튼을 본다(game_poll_start 로 이어짐).
mode_attract
        LDA    <attract_step            ; 8217 9603
        LSLA                            ; 8219 48  워드 인덱스
        LDX    #attract_step_table      ; 821A 8e8241
        JSR    [A,X]                    ; 821D ad96
        JSR    sprites_build            ; 821F bdbe49  이 프레임의 스프라이트 목록

* 게임 중이 아닐 때의 시작 버튼. 시작하면 크레디트 하나를 쓰고 game_running 및 main_mode 2를 설정한다(b0:6D1D 에서). 출력: join_request, 아무도 시작하지 않으면 그대로.
game_poll_start
        LDA    <join_request            ; 8222 9616
        PSHS   A                        ; 8224 3402  이전 값을 보관
        CLR    <join_request            ; 8226 0f16
        JSR    start_buttons            ; 8228 bd6d1d
        PULS   A                        ; 822B 3502
        LDB    <join_request            ; 822D d616  누가 시작했나?
        BNE    loc_8234                 ; 822F 2603
        STA    <join_request            ; 8231 9716  아니오: 이전 값으로 되돌린다
loc_8233
        RTS                             ; 8233 39
loc_8234
        BITB   #$01                     ; 8234 c501  새 게임: 시작을 누르지 않은 쪽은 목숨이 없다
        BNE    loc_823A                 ; 8236 2602
        CLR    <p1_lives                ; 8238 0f81  플레이어 1 불참
loc_823A
        BITB   #$02                     ; 823A c502
        BNE    loc_8233                 ; 823C 26f5
        CLR    <p2_lives                ; 823E 0f8d  플레이어 2 불참
        RTS                             ; 8240 39

* attract_step 처리 루틴: 0 초기화, 1 타이틀, 2 그림, 3 데모 게임, 4 순위
attract_step_table
        FDB    attract_init             ; 8241
        FDB    attract_title            ; 8243
        FDB    attract_picture          ; 8245
        FDB    attract_demo             ; 8247
        FDB    attract_ranking          ; 8249

* 어트랙트 단계 1: 타이틀 화면. 첫 크레디트가 들어오면 문구가 맞도록 다시 시작한다.
attract_title
        LBSR   credits_show_change      ; 824B 170074  숫자가 바뀌었으면 크레디트 줄
        LDA    <credits                 ; 824E 961a
        DECA                            ; 8250 4a  크레디트가 정확히 하나일 때만 0
        ORA    <free_play               ; 8251 9a49  무료 플레이: 다시 시작하지 않음
        BNE    loc_8265                 ; 8253 2610
        LDA    <credit_event            ; 8255 96f7  지난번 확인 뒤 크레디트가 늘었나?
        BEQ    loc_8265                 ; 8257 270c
        CLR    <credit_event            ; 8259 0ff7
        CLR    <step_timer              ; 825B 0f04
        LDA    <sub_step                ; 825D 9607
        CMPA   #$04                     ; 825F 8104  이미 마지막 단계: 거기서 계속
        LBNE   attract_restart_title    ; 8261 10260074  다른 단계: 처음부터
loc_8265
        LDA    <sub_step                ; 8265 9607
        LSLA                            ; 8267 48
        LDY    #title_step_table        ; 8268 108e826e  sub_step 처리 루틴
        JMP    [A,Y]                    ; 826C 6eb6

* 타이틀의 sub_step 처리 루틴: 0 화면 지우기, 1 그리기, 2 메시지 6, 3 기다렸다가 그림으로, 4 "press start" 문구 깜박임
title_step_table
        FDB    title_init               ; 826E
        FDB    title_draw               ; 8270
        FDB    title_no_credit          ; 8272
        FDB    title_no_credit_wait     ; 8274
        FDB    title_credit             ; 8276

* 타이틀, sub_step 1: 지우기 명령을 기다린 뒤 문구들을 큐에 넣는다.
title_draw
        TST    <clear_busy              ; 8278 0d6e  화면 지우기가 아직 큐에 있거나 실행 중
        BNE    loc_82A0                 ; 827A 2624
        BSR    palette_load_attract     ; 827C 8d2c
        JSR    objects_clear            ; 827E bd8692
        LDX    #title_cmd_list          ; 8281 8e82b7  보너스 목숨 문구, 크레디트 줄
        JSR    cmd_add_list             ; 8284 bd84b4
        LDB    #$00                     ; 8287 c600  소리 0: 무음
        JSR    sound_request            ; 8289 bd89a3
        LDD    #$0200                   ; 828C cc0200  글자 색 0
        JSR    cmd_add                  ; 828F bd84a1
        LDD    #$010A                   ; 8292 cc010a  메시지 0A: KONAMI 로고와 (C) KONAMI 1987
        JSR    cmd_add                  ; 8295 bd84a1
        LDA    <credits                 ; 8298 961a  크레디트 또는 무료 플레이?
        ORA    <free_play               ; 829A 9a49
        BNE    loc_82A1                 ; 829C 2603
        INC    <sub_step                ; 829E 0c07  아니오: 다음 문구
loc_82A0
        RTS                             ; 82A0 39
loc_82A1
        LDA    #$60                     ; 82A1 8660  예: 곧바로 "press start" 문구, $60 프레임 동안
        STA    <step_timer              ; 82A3 9704
        LDA    #$04                     ; 82A5 8604  sub_step 4
        STA    <sub_step                ; 82A7 9707
        RTS                             ; 82A9 39

* 타이틀, 데모 끝, 순위, 이름 입력에 쓰는 팔레트 세트를 불러온다.
palette_load_attract
        LDY    #palette_set_title       ; 82AA 108e6db2  뱅크 9 목록의 항목 8

* 목록 Y(뱅크 9)의 첫 팔레트 세트를 불러온 뒤 뱅크 0을 선택한다.
palette_load_first
        CLRA                            ; 82AE 4f
        JSR    palette_load             ; 82AF bd815b
        CLRA                            ; 82B2 4f  뱅크 0
        STA    IO_BANKSWITCH            ; 82B3 b77000
        RTS                             ; 82B6 39

* 타이틀용 명령: 명령, 매개변수; 끝 FF. 숫자 색 0, 보너스 목숨 문구, 글자 색 0, 숫자 색 0, 크레디트 줄.
title_cmd_list
        FCB    $03,$00                  ; 82B7
        FCB    $0E,$00                  ; 82B9
        FCB    $02,$00                  ; 82BB
        FCB    $03,$00                  ; 82BD
        FCB    $0A,$00                  ; 82BF
        FCB    $FF                      ; 82C1

* 크레디트 수가 바뀌면 크레디트 줄을 다시 그린다.
credits_show_change
        LDA    <credits                 ; 82C2 961a
        CMPA   <credits_shown           ; 82C4 911b  지난 프레임 뒤로 바뀌었나?
        BEQ    loc_82D8                 ; 82C6 2710
        LDA    #$3C                     ; 82C8 863c  실행 중인 타이틀 단계에 지금부터 $3C 프레임을 준다
        STA    <step_timer              ; 82CA 9704
        LDD    #$0300                   ; 82CC cc0300  숫자 색 0
        JSR    cmd_add                  ; 82CF bd84a1
        LDD    #$0A00                   ; 82D2 cc0a00  크레디트 줄
        JMP    cmd_add                  ; 82D5 7e84a1
loc_82D8
        RTS                             ; 82D8 39

* 어트랙트 모드 중 코인: 타이틀로 돌아간다.
attract_restart_title
        CLR    <title_blink_count       ; 82D9 0f06
        CLR    <game_step               ; 82DB 0f05
        CLR    <sub_step                ; 82DD 0f07
        CLR    <sub_step2               ; 82DF 0f09
        LDA    #$01                     ; 82E1 8601  attract_step 1 = 타이틀
        STA    <attract_step            ; 82E3 9703
        LDA    #$40                     ; 82E5 8640  효과 없음: 타이틀은 타이머를 쓰기 전에 설정한다
        STA    <step_timer              ; 82E7 9704
        RTS                             ; 82E9 39

* 어트랙트 단계 3: 데모 게임, 입력 스크립트로 진행. 실제 게임의 처리 루틴을 쓴다.
attract_demo
        LDA    <credit_event            ; 82EA 96f7  크레디트가 들어오면 데모 종료
        BEQ    loc_82F2                 ; 82EC 2704
        CLR    <credit_event            ; 82EE 0ff7
        BRA    attract_restart_title    ; 82F0 20e7  코인은 credit_event 만 설정한다; 서비스 스위치는 attract_step 도 1로 설정한다(b6:6095)
loc_82F2
        LDA    <game_step               ; 82F2 9605
        LSLA                            ; 82F4 48  game_step 처리 루틴
        LDY    #demo_step_table         ; 82F5 108e82fc
        JSR    [A,Y]                    ; 82F9 adb6
        RTS                             ; 82FB 39

* 데모의 game_step 처리 루틴: 0 화면 지우기, 1 준비, 2 스테이지 도입, 3 레벨 시작, 4 플레이, 5 끝
demo_step_table
        FDB    demo_init                ; 82FC
        FDB    demo_setup               ; 82FE
        FDB    stage_intro              ; 8300
        FDB    game_level_start         ; 8302
        FDB    demo_play                ; 8304
        FDB    demo_end                 ; 8306

* 데모, 단계 1: 스크립트, 보통 게임과 같은 스위치, 첫 스테이지 불러오기(game_load_stage 가 단계 2로 넘긴다).
demo_setup
        TST    <clear_busy              ; 8308 0d6e  화면이 아직 지워지지 않음
        BNE    loc_8346                 ; 830A 263a
        LDA    #$06                     ; 830C 8606  뱅크 6
        STA    IO_BANKSWITCH            ; 830E b77000
        LDX    #demo_input_p1           ; 8311 8e76bf  플레이어 1의 입력 스크립트, 뱅크 6
        STX    <demo_p1_script          ; 8314 9f3b
        LDX    #demo_input_p2           ; 8316 8e78bd  플레이어 2의 입력 스크립트
        STX    <demo_p2_script          ; 8319 9f27
        JSR    game_vars_clear          ; 831B bd86bc  랭크, 컨티뉴 횟수, 시작 플래그를 0으로
        JSR    flip_screen_set          ; 831E bd8205
        LDD    #$0101                   ; 8321 cc0101  플레이어 1만, 기록은 아직 준비 전
        STD    <players_active          ; 8324 dd15
        LDD    #$0201                   ; 8326 cc0201  DIP 스위치가 아닌 고정값: 난이도 2, 목숨 1
        STA    <difficulty              ; 8329 974c
        STB    <lives_per_credit        ; 832B d748
        STA    <rank_at_start           ; 832D 9791  랭크 2
        STA    <rank                    ; 832F 9790
        CLR    <p1_lives                ; 8331 0f81  남은 목숨 없음
        LDA    #$01                     ; 8333 8601  두 스크립트 모두 다음 프레임에 시작
        STA    <demo_p1_timer           ; 8335 973a
        STA    <demo_p2_timer           ; 8337 9726
        JSR    game_load_stage          ; 8339 bd84e2  항상 스테이지 0: 스테이지 번호는 지난 데모나 게임이 끝날 때 지워졌다
        JSR    difficulty_init          ; 833C bdbe50
        LDD    #$0001                   ; 833F cc0001  sub_step 0, step_timer 1
        STA    <sub_step                ; 8342 9707
        STB    <step_timer              ; 8344 d704
loc_8346
        CLR    <frame_count             ; 8346 0f18  그래서 데모는 항상 프레임 0에서 시작한다
        RTS                             ; 8348 39

* 데모, 단계 4: 한 프레임을 플레이하고, GAME OVER를 깜박이고, 두 플레이어가 모두 죽으면 끝낸다.
demo_play
        BSR    demo_blink_game_over     ; 8349 8d1f
        JSR    game_play                ; 834B bd8574  게임과 같은 프레임 루틴
        LDA    <all_players_out         ; 834E 9694  데모 끝?
        BEQ    loc_8369                 ; 8350 2717
        BSR    demo_erase_game_over     ; 8352 8d1f  GAME OVER를 지운다
        JSR    objects_clear            ; 8354 bd8692
        JSR    game_vars_clear          ; 8357 bd86bc
        JSR    stage_vars_clear         ; 835A bd86d0
        INC    <clear_busy              ; 835D 0c6e  화면 지우기
        LDD    #$0000                   ; 835F cc0000
        JSR    cmd_add                  ; 8362 bd84a1
        LDA    #$05                     ; 8365 8605  단계 5
        STA    <game_step               ; 8367 9705
loc_8369
        RTS                             ; 8369 39

* 16 프레임마다 문구를 표시하거나 지운다.
demo_blink_game_over
        LDU    #str_demo_game_over      ; 836A ce8380
        LDA    <frame_count             ; 836D 9618
        ANDA   #$10                     ; 836F 8410  프레임 카운트의 b4
        BEQ    loc_8376                 ; 8371 2703

* GAME OVER 위에 공백을 쓴다.
demo_erase_game_over
        LDU    #str_demo_blank          ; 8373 ce838b
loc_8376
        LDX    #K1_TILE_B+$284          ; 8376 8e2e84  점수 열의 화면 위치
        CLRA                            ; 8379 4f
        STA    IO_BANKSWITCH            ; 837A b77000
        JMP    text_draw_rom            ; 837D 7e74d5  문자열 복사

* 색, 그다음 글자: ASCII, 40 = 공백, 끝 3F. "GAME OVER"
str_demo_game_over
        FCB    $00,$47,$41,$4D,$45,$40,$4F,$56,$45,$52,$3F ; 8380

* 같은 길이의 공백
str_demo_blank
        FCB    $00,$40,$40,$40,$40,$40,$40,$40,$40,$40,$3F ; 838B

* 데모, 단계 5: 팔레트와 스크롤을 되돌리고 순위로 넘어간다.
demo_end
        TST    <clear_busy              ; 8396 0d6e  지우기 명령을 기다린다
        BNE    loc_8369                 ; 8398 26cf
        JSR    palette_load_attract     ; 839A bd82aa
        JSR    scroll_reset             ; 839D bd83b1
        LDA    >IO_DSW2                 ; 83A0 b60015  DIP 스위치를 여기서 다시 읽는다
        COMA                            ; 83A3 43
        STA    <dsw2_inv                ; 83A4 972c
        CLR    <all_players_out         ; 83A6 0f94  게임 오버 처리가 끝났다
        INC    <attract_step            ; 83A8 0c03  attract_step 4
        CLR    <game_step               ; 83AA 0f05
        CLR    <sub_step                ; 83AC 0f07
        CLR    <sub_step2               ; 83AE 0f09
        RTS                             ; 83B0 39

* 두 칩을 스크롤 위치 0으로, 칩 1의 사본도 함께.
scroll_reset
        CLRA                            ; 83B1 4f
        STA    >K1_CTRL0                ; 83B2 b70000
        STA    >K2_CTRL0                ; 83B5 b70060
        STA    >K1_CTRL2                ; 83B8 b70002
        STA    >K2_CTRL2                ; 83BB b70062
        STA    <k1_scroll_x             ; 83BE 97be  인터럽트가 매 프레임 이 값을 복사한다
        STA    <k1_scroll_y             ; 83C0 97c0
        RTS                             ; 83C2 39

* 어트랙트 단계 4: 순위 목록.
attract_ranking
        LDA    <credit_event            ; 83C3 96f7  크레디트가 들어오면 타이틀로 돌아간다
        BEQ    loc_83CC                 ; 83C5 2705
        CLR    <credit_event            ; 83C7 0ff7
        JMP    attract_restart_title    ; 83C9 7e82d9
loc_83CC
        LDA    <game_step               ; 83CC 9605  game_step 처리 루틴
        LDY    #ranking_step_table      ; 83CE 108e83d5
        LSLA                            ; 83D2 48
        JMP    [A,Y]                    ; 83D3 6eb6

* 순위의 game_step 처리 루틴: 0 화면 지우기, 1 그리기, 2 기다렸다가 어트랙트 모드를 다시 시작
ranking_step_table
        FDB    ranking_init             ; 83D5
        FDB    ranking_draw             ; 83D7
        FDB    ranking_wait             ; 83D9

* 순위, 단계 1.
ranking_draw
        TST    <clear_busy              ; 83DB 0d6e  지우기 명령을 기다린다
        BNE    loc_8400                 ; 83DD 2621
        JSR    palette_load_attract     ; 83DF bd82aa
        LDX    #ranking_cmd_list        ; 83E2 8e8401  순위 목록, 크레디트 줄, 메시지 7
        JSR    cmd_add_list             ; 83E5 bd84b4
        LDD    #$1003                   ; 83E8 cc1003  점수 열의 테두리, 두 플레이어 모두
        JSR    cmd_add                  ; 83EB bd84a1
        LDD    #$0200                   ; 83EE cc0200  글자 색 0
        JSR    cmd_add                  ; 83F1 bd84a1
        LDD    #$010A                   ; 83F4 cc010a  메시지 0A: KONAMI 로고와 저작권 줄
        JSR    cmd_add                  ; 83F7 bd84a1
        LDA    #$60                     ; 83FA 8660  $60 프레임 동안 표시
        STA    <step_timer              ; 83FC 9704
        INC    <game_step               ; 83FE 0c05
loc_8400
        RTS                             ; 8400 39

* 명령: 숫자 색 0, 크레디트 줄, 글자 색 0, 메시지 7, 순위; 끝 FF
ranking_cmd_list
        FCB    $03,$00                  ; 8401
        FCB    $0A,$00                  ; 8403
        FCB    $02,$00                  ; 8405
        FCB    $01,$07                  ; 8407
        FCB    $0D,$00                  ; 8409
        FCB    $FF                      ; 840B

* 어트랙트 단계 2: 색이 순환하는 전체 화면 그림.
attract_picture
        LDA    <credit_event            ; 840C 96f7  크레디트가 들어오면 타이틀로 돌아간다
        BEQ    loc_8415                 ; 840E 2705
        CLR    <credit_event            ; 8410 0ff7
        JMP    attract_restart_title    ; 8412 7e82d9
loc_8415
        LDA    <game_step               ; 8415 9605  game_step 처리 루틴
        LDY    #picture_step_table      ; 8417 108e841e
        LSLA                            ; 841B 48
        JMP    [A,Y]                    ; 841C 6eb6

* 그림의 game_step 처리 루틴: 0 화면 지우기, 1 그리기, 2 표시
picture_step_table
        FDB    picture_clear            ; 841E
        FDB    picture_draw             ; 8420
        FDB    picture_show             ; 8422

* 그림, 단계 0: 화면을 지운다.
picture_clear
        LDA    #$01                     ; 8424 8601
        STA    <clear_busy              ; 8426 976e  먼저 설정하고, 명령이 되돌린다
        LDD    #$0000                   ; 8428 cc0000
        JSR    cmd_add                  ; 842B bd84a1
        INC    <game_step               ; 842E 0c05
        RTS                             ; 8430 39

* 그림, 단계 1: 음악, 팔레트, 색 순환, 타일.
picture_draw
        TST    <clear_busy              ; 8431 0d6e  지우기 명령을 기다린다
        BNE    loc_8472                 ; 8433 263d
        LDB    #$4D                     ; 8435 c64d  사운드 4D
        JSR    sound_request            ; 8437 bd89a3
        LDY    #palette_set_picture     ; 843A 108e6dc0  그림의 팔레트 세트, 뱅크 9
        JSR    palette_load_first       ; 843E bd82ae
        LDA    #$01                     ; 8441 8601
        STA    <step_timer              ; 8443 9704
        JSR    color_anim_stop_all      ; 8445 bdca63  색 순환을 모두 멈춘다
        LDU    #attract_picture_cycles_list ; 8448 ce7c78  색 순환 5개의 목록, 뱅크 B
        LDB    #$05                     ; 844B c605
        JSR    color_anim_start         ; 844D bdc9ac
        LDD    #$0200                   ; 8450 cc0200  글자 색 0
        JSR    cmd_add                  ; 8453 bd84a1
        LDD    #$010A                   ; 8456 cc010a  메시지 0A: KONAMI 로고와 저작권 줄. 그림 자체는 LANCE와 BILL이 있는 CONTRA 로고
        JSR    cmd_add                  ; 8459 bd84a1
        LDA    #$00                     ; 845C 8600
        STA    <step_timer              ; 845E 9704
        LDA    #$06                     ; 8460 8606  뱅크 6
        STA    IO_BANKSWITCH            ; 8462 b77000
        JSR    title_draw_tiles         ; 8465 bd713f  그림을 두 칩에 복사
        CLRA                            ; 8468 4f
        STA    IO_BANKSWITCH            ; 8469 b77000
        LDA    #$C0                     ; 846C 86c0  C0 카운트, 두 프레임마다 하나
        STA    <step_timer              ; 846E 9704
        INC    <game_step               ; 8470 0c05
loc_8472
        RTS                             ; 8472 39

* 그림, 단계 2: 색 순환을 180 (16진) 프레임 동안 돌린 뒤 데모로.
picture_show
        LDA    <frame_count             ; 8473 9618
        LSRA                            ; 8475 44  캐리 = 홀수 프레임
        BCC    loc_8483                 ; 8476 240b
        DEC    <step_timer              ; 8478 0a04
        BNE    loc_8483                 ; 847A 2607  시간이 안 지남
        CLR    <game_step               ; 847C 0f05
        CLR    <sub_step                ; 847E 0f07
        INC    <attract_step            ; 8480 0c03  attract_step 3 = 데모
        RTS                             ; 8482 39
loc_8483
        JMP    color_anim_step          ; 8483 7eca00  색 순환 한 단계

* 모드 2: 게임 단계를 실행한 뒤 스프라이트 목록을 만든다.
mode_game
        LDA    <game_step               ; 8486 9605
        LSLA                            ; 8488 48
        LDX    #game_step_table         ; 8489 8e8491
        JSR    [A,X]                    ; 848C ad96
        JMP    sprites_build            ; 848E 7ebe49  이 프레임의 스프라이트 목록

* game_step 처리 루틴: 0 새 게임, 1 스테이지 불러오기, 2 스테이지 도입, 3 레벨 시작, 4 플레이, 5 스테이지 클리어, 6 컨티뉴 화면, 7 이름 입력
game_step_table
        FDB    game_new                 ; 8491
        FDB    game_load_stage          ; 8493
        FDB    stage_intro              ; 8495
        FDB    game_level_start         ; 8497
        FDB    game_play                ; 8499
        FDB    game_stage_clear         ; 849B
        FDB    game_continue            ; 849D
        FDB    game_name_entry          ; 849F

* 메인 루프에 명령을 추가한다. 입력: A = 명령, B = 매개변수. Y 변경. 큐(항목 32 개)가 가득 찼는지는 검사하지 않는다.
cmd_add LDY    <cmd_q_write             ; 84A1 109e0c
        STD    ,Y++                     ; 84A4 eda1
        CMPY   #$11AF                   ; 84A6 108c11af  마지막 워드는 11AE 에 있다
        BLS    loc_84B0                 ; 84AA 2304
        LDY    #cmd_queue               ; 84AC 108e1170  처음으로 돌아감
loc_84B0
        STY    <cmd_q_write             ; 84B0 109f0c
loc_84B3
        RTS                             ; 84B3 39

* 명령 목록을 추가한다. 입력: X = 명령, 매개변수 쌍; 끝 FF.
cmd_add_list
        LDD    ,X++                     ; 84B4 ec81
        CMPA   #$FF                     ; 84B6 81ff  명령 자리에 있는 끝 표시
        BEQ    loc_84B3                 ; 84B8 27f9
        BSR    cmd_add                  ; 84BA 8de5
        BRA    cmd_add_list             ; 84BC 20f6

* 게임 단계 0: 새 게임 시작.
game_new
        LDA    <sub_step                ; 84BE 9607
        LSLA                            ; 84C0 48
        LDY    #game_new_table          ; 84C1 108e84c7
        JMP    [A,Y]                    ; 84C5 6eb6

* sub_step 처리 루틴: 0 변수 초기화, 1 화면 지우기, 2 기다렸다가 다음으로
game_new_table
        FDB    game_new_reset           ; 84C7
        FDB    game_init_clear          ; 84C9
        FDB    game_init_end            ; 84CB

* 새 게임, sub_step 0.
game_new_reset
        JSR    objects_clear            ; 84CD bd8692  모든 물체 기록과 빈 스프라이트 RAM
        JSR    read_difficulty_switch   ; 84D0 bd6536  DSW2 의 난이도
        JSR    stage_vars_clear         ; 84D3 bd86d0  스테이지 변수, 따라서 스테이지 0
        JSR    difficulty_init          ; 84D6 bdbe50  3FC0-3FCD 의 난이도 카운터
        CLRA                            ; 84D9 4f
        STA    <stage_time              ; 84DA 9719
        STA    IO_BANKSWITCH            ; 84DC b77000
        JMP    game_init_rank           ; 84DF 7e7138  DIP 스위치에서 랭크와 목숨, 보너스 점수, 활성 플레이어는 아직 없음

* 게임 단계 1(데모 준비 겸용): 팔레트, 화면 뒤집기, 물체 지우기; 뱅크 0 쪽이 game_step 2로 넘긴다.
game_load_stage
        JSR    palette_banks_0_1        ; 84E2 bdcaf4  두 칩의 팔레트 뱅크를 원래대로
        JSR    palette_load_stage       ; 84E5 bd8155  스테이지의 색
        CLRA                            ; 84E8 4f
        STA    IO_BANKSWITCH            ; 84E9 b77000
        JMP    stage_init_end           ; 84EC 7e717d

* 게임 단계 2(데모 겸용): 스테이지 앞의 그림과 스테이지 첫 화면.
stage_intro
        LDA    <sub_step                ; 84EF 9607
        LDY    #stage_intro_table       ; 84F1 108e84f8
        LSLA                            ; 84F5 48
        JMP    [A,Y]                    ; 84F6 6eb6

* sub_step 처리 루틴: 0 메시지 0B, 1 기다렸다가 화면 지우기, 2 스테이지 그리기, 3 all_players_out 초기화, 4 적과 음악
stage_intro_table
        FDB    stage_intro_text         ; 84F8
        FDB    stage_intro_wait         ; 84FA
        FDB    stage_intro_draw         ; 84FC
        FDB    stage_intro_clear        ; 84FE
        FDB    stage_intro_end          ; 8500

* 스테이지 도입, sub_step 2: 스테이지 변수를 설정하고 첫 화면을 그린다.
stage_intro_draw
        TST    <clear_busy              ; 8502 0d6e  지우기 명령을 기다린다
        BNE    loc_850F                 ; 8504 2609
        JSR    stage_start              ; 8506 bdbf73  스테이지 유형, 변형, 맵
        LDA    <rank_at_start           ; 8509 9691  새 스테이지는 기본 랭크로 시작한다
        STA    <rank                    ; 850B 9790
        INC    <sub_step                ; 850D 0c07
loc_850F
        RTS                             ; 850F 39

* 스테이지 도입, sub_step 4: 적 목록, 생성기, 음악.
stage_intro_end
        JSR    stage_enemy_list_init    ; 8510 bd8874
        BSR    stage_music              ; 8513 8d05
        INC    <game_step               ; 8515 0c05  game_step 3 = 레벨 시작
        CLR    <sub_step                ; 8517 0f07
loc_8519
        RTS                             ; 8519 39

* 현재 스테이지의 음악을 요청한다. 데모에서는 무음.
stage_music
        LDB    <game_running            ; 851A d617
        BEQ    loc_8519                 ; 851C 27fb  데모: 음악 없음
        LDU    #stage_music_table       ; 851E ce852c
        LDA    <stage_type              ; 8521 96d4
        CMPA   #$03                     ; 8523 8103  유형 3은 스테이지 0과 스테이지 6에 나온다
        BEQ    loc_8532                 ; 8525 270b
stage_music_from
        LDB    A,U                      ; 8527 e6c6
        JMP    sound_request            ; 8529 7e89a3

* 음악의 소리 번호, 인덱스 = stage_type
stage_music_table
        FCB    $47,$42,$47,$40,$40,$44  ; 852C  인덱스 = stage_type
loc_8532
        TST    <stage_variant           ; 8532 0de4
        BEQ    stage_music_from         ; 8534 27f1  변형 0: 보통 표
        LDA    stage6_section           ; 8536 b63b63  스테이지의 구간, $CA92 의 스크롤 스크립트가 올린다
        LDU    #stage_music_type3_second ; 8539 ce853e
        BRA    stage_music_from         ; 853C 20e9

* 유형 3의 둘째 스테이지 음악의 소리 번호, 인덱스 = 구간 0-3
stage_music_type3_second
        FCB    $46,$43,$43,$48          ; 853E

* 게임 단계 3(데모 겸용): 플레이어를 스테이지에 넣고 목숨과 점수 열을 출력한다.
game_level_start
        JSR    join_players             ; 8542 bd8856  참가하는 플레이어의 기록을 준비
        CLRA                            ; 8545 4f
        STA    IO_BANKSWITCH            ; 8546 b77000
        JSR    lives_draw_active        ; 8549 bd6e5a  목숨을 출력
        LDD    #$1003                   ; 854C cc1003  명령 10: 점수 열, 데모에서는 두 플레이어 모두
        TST    <game_running            ; 854F 0d17
        BEQ    loc_8557                 ; 8551 2704
        LDA    #$10                     ; 8553 8610
        LDB    <players_active          ; 8555 d615  게임에서는 활성 플레이어만
loc_8557
        JSR    cmd_add                  ; 8557 bd84a1  명령 10, B = 플레이어
        LDU    #k2_ram_4C02             ; 855A ce4c02  $3F0 바이트 4C02-4FF1 을 0으로: 숨은 글자 열 뒤에 있는 칩 2의 빈 RAM; 주소로 읽는 코드는 없다
        LDX    #$03F0                   ; 855D 8e03f0
        CLRA                            ; 8560 4f
loc_8561
        STA    ,U+                      ; 8561 a7c0
        LEAX   <<-1,X                   ; 8563 301f
        BNE    loc_8561                 ; 8565 26fa
        LDD    #$012E                   ; 8567 cc012e  플레이어 2는 $12E 프레임 뒤에 데모에 참가
        STD    demo_p2_delay            ; 856A fd5b0e
        CLR    <frame_count             ; 856D 0f18  모든 레벨은 프레임 0에서 시작
        INC    <game_step               ; 856F 0c05  game_step 4 = 플레이
        CLR    <sub_step                ; 8571 0f07
        RTS                             ; 8573 39

* 게임 단계 4(데모 겸용): 플레이 한 프레임.
game_play
        JSR    stage_frame              ; 8574 bdbfcd  스크롤, 맵, 스테이지 목록의 적
        JSR    play_objects             ; 8577 bd897c  플레이어, 탄, 적
        JSR    play_collisions          ; 857A bd8a54  충돌
        JSR    play_bookkeeping         ; 857D bd89e3  시간, 랭크, 추가 목숨, 게임 오버
        RTS                             ; 8580 39

* 게임 단계 5: 스테이지를 깼다.
game_stage_clear
        CLRA                            ; 8581 4f
        STA    IO_BANKSWITCH            ; 8582 b77000
        LDA    <sub_step                ; 8585 9607
        LSLA                            ; 8587 48
        LDY    #stage_clear_table       ; 8588 108e858e
        JMP    [A,Y]                    ; 858C 6eb6

* sub_step 처리 루틴: 0 지우기, 1 다음 스테이지, 2 엔딩
stage_clear_table
        FDB    stage_end_init           ; 858E
        FDB    stage_clear_next         ; 8590
        FDB    stage_clear_ending       ; 8592

* 스테이지 클리어, sub_step 1: 스테이지를 하나 올리고, 불러오거나 엔딩을 보여 준다.
stage_clear_next
        TST    <clear_busy              ; 8594 0d6e  지우기 명령을 기다린다
        BNE    loc_85B4                 ; 8596 261c
        CLR    <unread_109d             ; 8598 0f9d
        INC    <stage_palette           ; 859A 0c92  다음 팔레트 세트
        JSR    color_anim_stop_all      ; 859C bdca63  색 순환을 멈춘다
        JSR    scroll_distance_reset    ; 859F bdc274  스크롤 위치 0
        INC    <stage                   ; 85A2 0cc6
        LDA    ending_step              ; 85A4 b63fe0  마지막 스테이지가 설정한다($EB5D)
        BEQ    loc_85AC                 ; 85A7 2703  엔딩 없음
        INC    <sub_step                ; 85A9 0c07  sub_step 2 = 엔딩
        RTS                             ; 85AB 39
loc_85AC
        LDA    #$01                     ; 85AC 8601  game_step 1 = 다음 스테이지 불러오기
        STA    <game_step               ; 85AE 9705
        CLR    <sub_step                ; 85B0 0f07
        CLR    <sub_step2               ; 85B2 0f09
loc_85B4
        RTS                             ; 85B4 39

* 스테이지 클리어, sub_step 2: 엔딩 진행, 단계는 $F344 에 있다. game_step 6으로 끝나며 컨티뉴는 없다.
stage_clear_ending
        JSR    finale_run               ; 85B5 bdcca9
        CLRA                            ; 85B8 4f
        STA    IO_BANKSWITCH            ; 85B9 b77000
        RTS                             ; 85BC 39

* 게임 단계 6: 물체로 그린 GAME OVER, 초읽기, 컨티뉴.
game_continue
        CLRA                            ; 85BD 4f
        STA    IO_BANKSWITCH            ; 85BE b77000
        LDA    <sub_step                ; 85C1 9607
        LSLA                            ; 85C3 48
        LDY    #continue_table          ; 85C4 108e85cd
        JSR    [A,Y]                    ; 85C8 adb6
        JMP    sprites_build            ; 85CA 7ebe49  스프라이트 목록. 필요 없지만 해는 없다: mode_game 이 같은 프레임에 같은 목록을 한 번 더 만든다

* sub_step 처리 루틴: 0 준비, 1 초읽기, 2 게임 오버 표시, 3 기다렸다가 지우기, 4 기다렸다가 game_step 7로
continue_table
        FDB    continue_setup           ; 85CD
        FDB    continue_wait_start      ; 85CF
        FDB    the_end_init             ; 85D1
        FDB    the_end_wait             ; 85D3
        FDB    the_end_clear            ; 85D5

* 컨티뉴 화면, sub_step 0.
continue_setup
        LDB    #$00                     ; 85D7 c600  소리 0: 무음
        JSR    sound_request            ; 85D9 bd89a3
        LDB    #$4A                     ; 85DC c64a  사운드 4A
        JSR    sound_request            ; 85DE bd89a3
        CLR    <stage_time              ; 85E1 0f19
        LDU    #soldiers                ; 85E3 ce1660  1660 부터 기록 30 개 모두: 적을 비운다
        LDA    #$1E                     ; 85E6 861e
        JSR    objs_clear               ; 85E8 bdad8f
        BSR    shots_clear              ; 85EB 8d03  탄도 비운다
        JMP    continue_init            ; 85ED 7e732c  물체로 그린 글자와 초읽기 숫자

* 플레이어 탄의 기록을 비운다.
shots_clear
        LDU    #p1_shots                ; 85F0 ce1390
        LDA    #$1A                     ; 85F3 861a  크기 $18 인 기록 1A 개. 탄 18 개는 1540 에서 끝나므로 그 뒤 기록 12 개 중 8개도 지워진다
        JSR    objs_clear               ; 85F5 bdad8f
        RTS                             ; 85F8 39

* 쓰이지 않음: 물체 기록 1200-1F7F 를 모두 지운다, $8692 의 첫 부분과 같다; 호출한 쪽을 찾지 못함
        LDX    #p1_obj                  ; 85F9 8e1200
        LDU    #$0000                   ; 85FC ce0000
loc_85FF
        STU    ,X++                     ; 85FF ef81
        CMPX   #$1F80                   ; 8601 8c1f80  물체 기록의 끝
        BCS    loc_85FF                 ; 8604 25f9
        RTS                             ; 8606 39

* 컨티뉴 화면, sub_step 1: 시작을 누를 때까지 초읽기.
continue_wait_start
        LDA    <continue_count          ; 8607 969a
        CMPA   #$03                     ; 8609 8103  컨티뉴를 세 번 썼다(또는 엔딩이 나왔다): 더는 없음
        BCS    loc_8610                 ; 860B 2503
        INC    <sub_step                ; 860D 0c07  게임 오버
        RTS                             ; 860F 39
loc_8610
        JSR    continue_poll            ; 8610 bd861f
        LDA    <game_step               ; 8613 9605  4 = 누군가 컨티뉴한다
        CMPA   #$04                     ; 8615 8104
        BNE    loc_861C                 ; 8617 2603
        JSR    stage_music              ; 8619 bd851a  스테이지 음악을 다시
loc_861C
        JMP    continue_countdown_step  ; 861C 7e73ac  초읽기를 한 단계 줄이거나 화면을 떠난다

* 크레디트가 있는 플레이어가 시작을 눌렀나? 그렇다면 양쪽 모두 새로 시작하게 하고 game_step 4로 돌아간다.
continue_poll
        JSR    game_poll_join           ; 861F bd8a86  시작 버튼과 크레디트
        LDA    <continue_request        ; 8622 969f
        BEQ    loc_8669                 ; 8624 2743  아무도 없음
        STA    <players_active          ; 8626 9715  이 플레이어들만 계속한다
        CLRA                            ; 8628 4f
        STA    IO_BANKSWITCH            ; 8629 b77000
        JSR    continue_give_lives      ; 862C bd6ea2  목숨을 더하고 출력
        JSR    join_players             ; 862F bd8856  플레이어 기록을 준비
        LDX    #p2_score_rec            ; 8632 8e1084  점수를 0으로, 이전 점수는 보관
        BSR    score_to_old             ; 8635 8d41
        LDX    #p1_score_rec            ; 8637 8e1078
        BSR    score_to_old             ; 863A 8d3c
        LDA    <players_active          ; 863C 9615
        BITA   #$01                     ; 863E 8501
        BEQ    loc_864A                 ; 8640 2708  플레이어 1 참가
        LDX    #p1_score_rec            ; 8642 8e1078
        BSR    score_to_old             ; 8645 8d31  두 번째: 보관한 점수도 0이 된다
        CLRB                            ; 8647 5f  플레이어 1
        BSR    score_print              ; 8648 8d3d
loc_864A
        LDA    <players_active          ; 864A 9615
        BITA   #$02                     ; 864C 8502
        BEQ    loc_8659                 ; 864E 2709  플레이어 2 참가
        LDX    #p2_score_rec            ; 8650 8e1084
        BSR    score_to_old             ; 8653 8d23
        LDB    #$80                     ; 8655 c680  b7 = 플레이어 2
        BSR    score_print              ; 8657 8d2e
loc_8659
        LDU    #p1_next_bonus           ; 8659 ce1079  첫 추가 목숨은 다시 첫 보너스 점수에서
        BSR    bonus_score_reset        ; 865C 8d0c
        LDU    #p2_next_bonus           ; 865E ce1085
        BSR    bonus_score_reset        ; 8661 8d07
        LDA    #$04                     ; 8663 8604  플레이로 복귀
        STA    <game_step               ; 8665 9705
        CLR    <sub_step                ; 8667 0f07
loc_8669
        RTS                             ; 8669 39

* 다음 추가 목숨의 점수를 첫 보너스 점수로 설정한다. 입력: U = p1_next_bonus 또는 p2_next_bonus.
bonus_score_reset
        LDX    #first_bonus             ; 866A 8e1051
        LDD    ,X++                     ; 866D ec81  3바이트
        STD    ,U++                     ; 866F edc1
        LDB    ,X                       ; 8671 e684
        STB    ,U                       ; 8673 e7c4

* DIP 설정이 "추가 목숨 한 번만"이면 이미 받은 플레이어는 컨티뉴 뒤에 다시 받지 못한다(관찰: 점수 40500, 목숨 없음).
        CLR    <<7,U                    ; 8675 6f47  버그: U가 2만큼 움직였으므로 1082 / 108E 를 지우는데, 이곳은 읽는 곳 없음. "보너스 지급됨" 플래그는 1080 / 108C 에 있다(b0:715B 는 오프셋 5로 지운다),
        RTS                             ; 8677 39

* 점수를 이전 점수로 옮기고 점수를 지운다. 입력: X = p1_score_rec 또는 p2_score_rec.
score_to_old
        LDD    <<4,X                    ; 8678 ec04  BCD 4바이트
        STD    ,X                       ; 867A ed84
        LDD    <<6,X                    ; 867C ec06
        STD    <<2,X                    ; 867E ed02
        CLRA                            ; 8680 4f
        CLRB                            ; 8681 5f
        STD    <<4,X                    ; 8682 ed04
        STD    <<6,X                    ; 8684 ed06
        RTS                             ; 8686 39

* 점수표의 값 0을 더해 점수를 출력한다. 입력: B = 0 플레이어 1, 80 플레이어 2.
score_print
        STB    <tmp55                   ; 8687 d755
        LDD    #$0400                   ; 8689 cc0400  명령 4
        ORB    <tmp55                   ; 868C da55
        JSR    cmd_add                  ; 868E bd84a1
        RTS                             ; 8691 39

* 모든 물체 기록과 스프라이트 버퍼의 빈 부분을 지운다, 3FC0-3FFF 및 5B00-5FFF 는 제외.
objects_clear
        LDX    #p1_obj                  ; 8692 8e1200
        LDU    #$0000                   ; 8695 ce0000
loc_8698
        STU    ,X++                     ; 8698 ef81
        CMPX   #$1F80                   ; 869A 8c1f80  물체 기록의 끝
        BCS    loc_8698                 ; 869D 25f9
        LDY    #hs_p1_colour            ; 869F 108e3300  3300-37FF
        BSR    words_fill_500           ; 86A3 8d0d
        LDX    #$0260                   ; 86A5 8e0260  3B00-3FBF; 그 뒤의 난이도 카운터는 남는다
        LDY    #spawn_list_pos          ; 86A8 108e3b00
        BSR    words_fill               ; 86AC 8d07
        LDY    #K2_SPRITES0+$300        ; 86AE 108e5300  5300-57FF

* Y부터 $500 바이트를 U로 채운다.
words_fill_500
        LDX    #$0280                   ; 86B2 8e0280

* Y부터 X개 워드를 U로 채운다.
words_fill
        STU    ,Y++                     ; 86B5 efa1
        LEAX   <<-1,X                   ; 86B7 301f
        BNE    words_fill               ; 86B9 26fa
        RTS                             ; 86BB 39

* 게임 변수 1090-109F 와 빈 스프라이트 RAM 5B00-5FFF 를 지운다.
game_vars_clear
        LDX    #rank                    ; 86BC 8e1090
        LDD    #$0010                   ; 86BF cc0010  A = 0, 10 바이트
loc_86C2
        STA    ,X+                      ; 86C2 a780
        DECB                            ; 86C4 5a
        BNE    loc_86C2                 ; 86C5 26fb
        LDU    #$0000                   ; 86C7 ce0000
        LDY    #weapon_store            ; 86CA 108e5b00  5B00-5FFF
        BRA    words_fill_500           ; 86CE 20e2

* 스테이지 변수 10A0-10EF (스테이지 번호, 스크롤)를 지운다.
stage_vars_clear
        LDX    #tmpa0                   ; 86D0 8e10a0
        LDD    #$0050                   ; 86D3 cc0050  A = 0, 50 바이트
loc_86D6
        STA    ,X+                      ; 86D6 a780
        DECB                            ; 86D8 5a
        BNE    loc_86D6                 ; 86D9 26fb
        RTS                             ; 86DB 39

* 게임 단계 7: 이름 입력; 시작 버튼을 누르면 바로 새 게임이 시작된다.
game_name_entry
        LDD    #$0000                   ; 86DC cc0000
        STA    <join_request            ; 86DF 9716  아직 아무도 참가하지 않음
        STD    <p1_joined               ; 86E1 dd9b  둘 다 다시 시작할 수 있다
        JSR    game_poll_start          ; 86E3 bd8222  누가 시작하면 game_step 을 지운다
        LDA    <game_step               ; 86E6 9605
        BNE    loc_870C                 ; 86E8 2622  아무도 없음
        LDD    <p1_joined               ; 86EA dc9b  초기화하는 동안 누가 시작했는지 보관
        PSHS   B,A                      ; 86EC 3406
        LDA    <join_request            ; 86EE 9616
        PSHS   A                        ; 86F0 3402
        JSR    game_to_attract          ; 86F2 bd874e  모두 지우고 어트랙트 모드를 선택한다
        PULS   A                        ; 86F5 3502
        STA    <join_request            ; 86F7 9716
        PULS   A,B                      ; 86F9 3506
        STD    <p1_joined               ; 86FB dd9b
        LDA    #$01                     ; 86FD 8601  크레디트를 쓴 게임
        STA    <game_running            ; 86FF 9717
        LDD    #$0200                   ; 8701 cc0200  main_mode 2 = 게임
        STA    <main_mode               ; 8704 9701
        CLRA                            ; 8706 4f
        STD    <attract_step            ; 8707 dd03  attract_step 및 game_step
        STD    <sub_step                ; 8709 dd07  sub_step 및 sub_step2, 모두 0
        RTS                             ; 870B 39
loc_870C
        CLRA                            ; 870C 4f  이름 입력을 계속한다
        STA    IO_BANKSWITCH            ; 870D b77000
        LDA    <sub_step                ; 8710 9607
        LSLA                            ; 8712 48
        LDY    #name_entry_table        ; 8713 108e8719
        JMP    [A,Y]                    ; 8717 6eb6

* sub_step 처리 루틴: 0 기다리기, 1 화면 지우기, 2 순위에서 자리 찾기, 3 이름 입력, 4 새 항목 깜박임, 5 어트랙트 모드로 복귀
name_entry_table
        FDB    name_entry_begin         ; 8719
        FDB    name_entry_clear         ; 871B
        FDB    name_entry_init          ; 871D
        FDB    name_entry               ; 871F
        FDB    name_entry_end           ; 8721
        FDB    game_to_attract          ; 8723

* 이름 입력, sub_step 0.
name_entry_begin
        LDA    K1_SPRITES0+$399         ; 8725 b63399  항상 0이라 기다리는 일이 없다: 3399 는 첫 적 생성기의 필드(33A0 - 7)이며 지우기 루프만 쓴다
        BNE    loc_8734                 ; 8728 260a
        JSR    palette_load_attract     ; 872A bd82aa  순위의 팔레트
        JSR    objects_clear            ; 872D bd8692
        INC    <sub_step                ; 8730 0c07
        CLR    <sub_step2               ; 8732 0f09
loc_8734
        RTS                             ; 8734 39

* 이름 입력, sub_step 1: 자신의 변수 3300-331E 와 화면을 지운다.
name_entry_clear
        LDY    #hs_p1_colour            ; 8735 108e3300
        LDD    #$001F                   ; 8739 cc001f  A = 0, 1F 바이트
loc_873C
        STA    ,Y+                      ; 873C a7a0
        DECB                            ; 873E 5a
        BNE    loc_873C                 ; 873F 26fb
        INC    <clear_busy              ; 8741 0c6e
        INC    <sub_step                ; 8743 0c07
        JSR    scroll_distance_reset    ; 8745 bdc274  스크롤 위치 0
        LDD    #$0000                   ; 8748 cc0000  명령 0: 화면 지우기, 색 0
        JMP    cmd_add                  ; 874B 7e84a1

* 게임 끝: 무음, 모두 지우기, 어트랙트 모드의 타이틀로.
game_to_attract
        LDB    #$00                     ; 874E c600  소리 0: 무음
        JSR    sound_request            ; 8750 bd89a3
        JSR    objects_clear            ; 8753 bd8692
        JSR    stage_vars_clear         ; 8756 bd86d0
        JSR    game_vars_clear          ; 8759 bd86bc
        CLR    <game_running            ; 875C 0f17  더는 크레디트를 쓴 게임이 아님
        CLR    <players_active          ; 875E 0f15
        CLR    <join_request            ; 8760 0f16
        LDA    <shadow_coin             ; 8762 96f3
        ORA    #$40                     ; 8764 8a40  코인 출력의 b6: 게임 끝부터 attract_init 까지 켜짐. 이 기판에서는 효과 없음: 래치 9D 는 b0-b5만 받는다(회로도; b2 = 커넥터 핀 END, 설정되는 일 없음). references/schematic_facts.md 참고
        STA    <shadow_coin             ; 8766 97f3
        STA    >IO_COIN_COUNTER         ; 8768 b70018
        LDA    #$01                     ; 876B 8601  main_mode 1, attract_step 1 = 타이틀
        STA    <main_mode               ; 876D 9701
        STA    <attract_step            ; 876F 9703
        CLR    <game_step               ; 8771 0f05
        CLR    <sub_step                ; 8773 0f07
        CLR    <sub_step2               ; 8775 0f09
        RTS                             ; 8777 39
