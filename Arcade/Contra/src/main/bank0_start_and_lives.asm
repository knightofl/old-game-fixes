* bank0_start_and_lives - 시작 주소 $6D1D, 뱅크 0
* 시작 버튼, 크레디트, 남은 목숨 표시.

* 게임 밖에서의 시작 버튼: 누를 때마다 크레디트 하나(무료 플레이면 없음). join_request 와 pN_joined 를 설정; 누가 참가했으면 두 점수를
* 명령으로 지우고 main_mode 를 하나 올리며(1에서 2로) 모든 단계를 0으로 한다. $86E3 은 게임이 끝날 때 이것을 다시 호출하고 main_mode 를 직접 설정한다
start_buttons
        LDB    <credits                 ; 6D1D d61a  크레디트도 무료 플레이도 없음: 할 일 없음
        ORB    <free_play               ; 6D1F da49
        LBEQ   b0_loc_6D8F              ; 6D21 1027006a
        CLR    <tmp55                   ; 6D25 0f55  이번 호출에서 아직 참가자 없음
        LDB    <credits                 ; 6D27 d61a  같은 검사를 한 번 더
        ORB    <free_play               ; 6D29 da49
        LBEQ   b0_loc_6D8F              ; 6D2B 10270060
        LDA    <sys_input               ; 6D2F 962e
        BITA   #$08                     ; 6D31 8508  시작 1이 지금 눌림
        BEQ    b0_loc_6D51              ; 6D33 271c
        LDA    <sys_input_prev          ; 6D35 9632
        BITA   #$08                     ; 6D37 8508  그리고 지난 프레임에는 안 눌림
        BNE    b0_loc_6D51              ; 6D39 2616
        TST    <free_play               ; 6D3B 0d49  무료 플레이는 비용 없음
        BNE    b0_loc_6D45              ; 6D3D 2606
        TST    <credits                 ; 6D3F 0d1a
        BEQ    b0_loc_6D8F              ; 6D41 274c  남은 크레디트 없음
        DEC    <credits                 ; 6D43 0a1a  지불
b0_loc_6D45
        INC    <p1_joined               ; 6D45 0c9b  플레이어 1이 게임에 들어옴
        CLR    <p1_lives                ; 6D47 0f81  목숨은 나중에 준다, player_setup 참조
        LDA    <join_request            ; 6D49 9616
        ORA    #$01                     ; 6D4B 8a01  b0 = 플레이어 1
        STA    <join_request            ; 6D4D 9716
        STA    <tmp55                   ; 6D4F 9755  누군가 참가했다
b0_loc_6D51
        LDA    <sys_input               ; 6D51 962e
        BITA   #$10                     ; 6D53 8510  시작 2이 지금 눌림
        BEQ    b0_loc_6D73              ; 6D55 271c
        LDA    <sys_input_prev          ; 6D57 9632
        BITA   #$10                     ; 6D59 8510  그리고 지난 프레임에는 안 눌림
        BNE    b0_loc_6D73              ; 6D5B 2616
        TST    <free_play               ; 6D5D 0d49  무료 플레이
        BNE    b0_loc_6D67              ; 6D5F 2606
        TST    <credits                 ; 6D61 0d1a
        BEQ    b0_loc_6D73              ; 6D63 270e  마지막 크레디트를 플레이어 1이 썼을 수 있다
        DEC    <credits                 ; 6D65 0a1a  지불
b0_loc_6D67
        INC    <p2_joined               ; 6D67 0c9c  플레이어 2이 게임에 들어옴
        CLR    <p2_lives                ; 6D69 0f8d
        LDA    <join_request            ; 6D6B 9616
        ORA    #$02                     ; 6D6D 8a02  b1 = 플레이어 2
        STA    <join_request            ; 6D6F 9716
        STA    <tmp55                   ; 6D71 9755
b0_loc_6D73
        LDA    <tmp55                   ; 6D73 9655
        BEQ    b0_loc_6D8F              ; 6D75 2718  아무도 시작을 누르지 않음
        LDA    #$01                     ; 6D77 8601
        STA    <game_running            ; 6D79 9717  더는 어트랙트 모드가 아님
        LDD    #$0501                   ; 6D7B cc0501  명령 5: 플레이어 1의 점수를 지운다
        JSR    cmd_add_b0               ; 6D7E bd6d94
        INCB                            ; 6D81 5c  플레이어 2의 점수도
        JSR    cmd_add_b0               ; 6D82 bd6d94
        CLR    <attract_step            ; 6D85 0f03  모든 단계를 처음부터
        CLR    <game_step               ; 6D87 0f05
        CLR    <sub_step                ; 6D89 0f07
        CLR    <sub_step2               ; 6D8B 0f09
        INC    <main_mode               ; 6D8D 0c01  어트랙트 모드에서 게임 모드로
b0_loc_6D8F
        LDA    <credits                 ; 6D8F 961a
        STA    <credits_shown           ; 6D91 971b  새로 보일 것 없음
        RTS                             ; 6D93 39

* 그리기 명령 D(명령 * 256 + 매개변수)를 큐에 넣는다; $84A1 을 뱅크 0 안에 복사한 것. D는 보존
cmd_add_b0
        LDY    <cmd_q_write             ; 6D94 109e0c  다음 빈 워드
        STD    ,Y++                     ; 6D97 eda1
        CMPY   #$11AF                   ; 6D99 108c11af  큐의 끝
        BLS    b0_loc_6DA3              ; 6D9D 2304
        LDY    #cmd_queue               ; 6D9F 108e1170  되감기
b0_loc_6DA3
        STY    <cmd_q_write             ; 6DA3 109f0c
        RTS                             ; 6DA6 39

* 게임의 매 프레임 $8980 에서 호출: 플레이어마다 두 줄짜리 상태 글: REMAIN P, GAME OVER, PRESS START 또는 INSERT COIN
status_text_update
        LDY    #p1_lives                ; 6DA7 108e1081  플레이어 1
        LDU    #p1_joined               ; 6DAB ce109b
        LDX    #K1_TILE_B+$383          ; 6DAE 8e2f83  줄 3, 열 28
        BSR    status_text_select       ; 6DB1 8d10  글을 고른다
        BSR    status_text_draw         ; 6DB3 8d32  그린다
        LDY    #p2_lives                ; 6DB5 108e108d  플레이어 2
        LDU    #p2_joined               ; 6DB9 ce109c
        LDX    #K1_TILE_B+$123          ; 6DBC 8e2d23  줄 3, 열 9
        BSR    status_text_select       ; 6DBF 8d02
        BRA    status_text_draw         ; 6DC1 2024

* 상태 글을 고른다. 입력: Y = 목숨, U = pN_joined. 출력: U = 글, B = 1 고정, 0 깜박임
status_text_select
        CLRB                            ; 6DC3 5f  깜박임
        LDA    ,U                       ; 6DC4 a6c4  이 플레이어가 크레디트를 냈나?
        BNE    b0_loc_6DD6              ; 6DC6 260e
        LDA    <credits                 ; 6DC8 961a  크레디트 또는 무료 플레이
        ORA    <free_play               ; 6DCA 9a49
        BNE    b0_loc_6DD2              ; 6DCC 2604
        LDU    #txt_insert_coin         ; 6DCE ce6e1e  크레디트 없음: INSERT COIN
        RTS                             ; 6DD1 39
b0_loc_6DD2
        LDU    #txt_press_start2        ; 6DD2 ce6e2d  PRESS START
        RTS                             ; 6DD5 39
b0_loc_6DD6
        LDA    ,Y                       ; 6DD6 a6a4  목숨
        BNE    b0_loc_6DDE              ; 6DD8 2604
        LDU    #txt_game_over           ; 6DDA ce6e3c  남은 것 없음: GAME OVER
        RTS                             ; 6DDD 39
b0_loc_6DDE
        LDU    #txt_remain              ; 6DDE ce6e13  REMAIN P
        INCB                            ; 6DE1 5c  고정
b0_loc_6DE2
        RTS                             ; 6DE2 39
b0_loc_6DE3
        LEAX   <<1,Y                    ; 6DE3 3021  둘째 줄; Y를 옮기지 않으므로 줄바꿈은 한 번만 가능
        BRA    b0_loc_6DFA              ; 6DE5 2013

* 상태 글 U를 X에 색 0으로 그린다; $2F = 다음 줄, $3F = 끝. 깜박이는 글(B = 0)은 한 프레임 걸러 빈칸으로 바뀐다
status_text_draw
        LDA    <game_running            ; 6DE7 9617
        BEQ    b0_loc_6DF7              ; 6DE9 270c  어트랙트 모드: 깜박임 없음
        TSTB                            ; 6DEB 5d
        BNE    b0_loc_6DF7              ; 6DEC 2609  고정
        LDA    <frame_count             ; 6DEE 9618  짝수 프레임에만
        ANDA   #$01                     ; 6DF0 8401
        BNE    b0_loc_6DF7              ; 6DF2 2603
        LDU    #txt_blank_status        ; 6DF4 ce6e4b  빈칸
b0_loc_6DF7
        TFR    X,Y                      ; 6DF7 1f12  줄의 시작
        CLRA                            ; 6DF9 4f  색 0
b0_loc_6DFA
        LDB    ,U+                      ; 6DFA e6c0
        BEQ    b0_loc_6E11              ; 6DFC 2713  0: 건너뜀
        CMPB   #$3F                     ; 6DFE c13f  끝 표시
        BEQ    b0_loc_6DE2              ; 6E00 27e0
        CMPB   #$2F                     ; 6E02 c12f  다음 줄
        BEQ    b0_loc_6DE3              ; 6E04 27dd
        SUBB   #$30                     ; 6E06 c030  문자를 타일 코드로
        STA    >-$400,X                 ; 6E08 a789fc00  색 맵
        STB    ,X                       ; 6E0C e784
        LEAX   <-$20,X                  ; 6E0E 3088e0  오른쪽 다음 열
b0_loc_6E11
        BRA    b0_loc_6DFA              ; 6E11 20e7

* status_text_draw 용 문자열, 두 줄: "REMAIN"과 목숨 수 앞의 "P"
txt_remain
        FCC    /REMAIN/                 ; 6E13  "REMAIN"
        FCB    $2F                      ; 6E19  다음 줄
        FCC    /@P@?/                   ; 6E1A  " P ", ? = 끝

* status_text_draw 용 문자열, 두 줄: "INSERT COIN"
txt_insert_coin
        FCC    /INSERT/                 ; 6E1E  "INSERT"
        FCB    $2F                      ; 6E24  다음 줄
        FCC    /@COIN@@?/               ; 6E25  " COIN  ", ? = 끝

* status_text_draw 용 문자열, 두 줄: "PRESS START"
txt_press_start2
        FCC    /PRESS@/                 ; 6E2D  "PRESS "
        FCB    $2F                      ; 6E33  다음 줄
        FCC    /@@START?/               ; 6E34  "  START", ? = 끝

* status_text_draw 용 문자열, 두 줄: "GAME OVER"
txt_game_over
        FCC    /GAME@@/                 ; 6E3C  "GAME  "
        FCB    $2F                      ; 6E42  다음 줄
        FCC    /@@OVER@?/               ; 6E43  "  OVER ", ? = 끝

* status_text_draw 용 문자열, 두 줄: 빈칸, 깜박임의 꺼진 구간
txt_blank_status
        FCC    /@@@@@@/                 ; 6E4B  "      "
        FCB    $2F                      ; 6E51  다음 줄
        FCC    /@@@@@@@?/               ; 6E52  "       ", ? = 끝

* 활성 플레이어의 남은 목숨을 그린다
lives_draw_active
        LDA    <players_active          ; 6E5A 9615
        BITA   #$01                     ; 6E5C 8501  플레이어 1
        BEQ    b0_loc_6E67              ; 6E5E 2707
        LDX    #K1_TILE_B+$304          ; 6E60 8e2f04  줄 4, 열 24: P 뒤
        LDB    <p1_lives                ; 6E63 d681
        BSR    lives_draw_one           ; 6E65 8d0e
b0_loc_6E67
        LDA    <players_active          ; 6E67 9615
        BITA   #$02                     ; 6E69 8502  플레이어 2
        BEQ    b0_loc_6E74              ; 6E6B 2707
        LDX    #K1_TILE_B+$A4           ; 6E6D 8e2ca4  줄 4, 열 5
        LDB    <p2_lives                ; 6E70 d68d
        BSR    lives_draw_one           ; 6E72 8d01
b0_loc_6E74
        RTS                             ; 6E74 39

* B - 1(BCD, 플레이 중인 목숨은 세지 않는다)을 두 자리로 그린다. 입력: X = 일의 자리의 화면 주소, B = 목숨
lives_draw_one
        DECB                            ; 6E75 5a  이진 감소
        TFR    B,A                      ; 6E76 1f98
        ANDA   #$0F                     ; 6E78 840f
        CMPA   #$09                     ; 6E7A 8109  BCD 빌림: 낮은 자리가 $F 가 되었다
        BLS    b0_loc_6E82              ; 6E7C 2304
        ANDB   #$F0                     ; 6E7E c4f0
        ORB    #$09                     ; 6E80 ca09  9로 만든다
b0_loc_6E82
        TFR    B,A                      ; 6E82 1f98
        ANDB   #$0F                     ; 6E84 c40f  일의 자리
        STB    ,X                       ; 6E86 e784
        CLRB                            ; 6E88 5f  색 0
        STB    >-$400,X                 ; 6E89 e789fc00
        LSRA                            ; 6E8D 44  십의 자리
        LSRA                            ; 6E8E 44
        LSRA                            ; 6E8F 44
        LSRA                            ; 6E90 44
        STA    <$20,X                   ; 6E91 a78820  한 열 왼쪽
        CLRA                            ; 6E94 4f
        STA    >-$3E0,X                 ; 6E95 a789fc20
        LDA    #$10                     ; 6E99 8610  일의 자리 오른쪽에 빈칸 두 개
        STA    <-$20,X                  ; 6E9B a788e0
        STA    <-$40,X                  ; 6E9E a788c0
        RTS                             ; 6EA1 39

* continue_request 의 플레이어에게 새 목숨을 주고 요청을 지운다
continue_give_lives
        LDB    <continue_request        ; 6EA2 d69f
        BITB   #$01                     ; 6EA4 c501  플레이어 1
        BEQ    b0_loc_6EAE              ; 6EA6 2706
        LDX    #p1_score_rec            ; 6EA8 8e1078  점수 기록으로 플레이어를 고른다
        JSR    lives_add_and_draw       ; 6EAB bd6ebd
b0_loc_6EAE
        LDB    <continue_request        ; 6EAE d69f
        BITB   #$02                     ; 6EB0 c502  플레이어 2
        BEQ    b0_loc_6EBA              ; 6EB2 2706
        LDX    #p2_score_rec            ; 6EB4 8e1084
        JSR    lives_add_and_draw       ; 6EB7 bd6ebd
b0_loc_6EBA
        CLR    <continue_request        ; 6EBA 0f9f  끝
        RTS                             ; 6EBC 39

* 크레디트 하나분의 목숨을 주고 모든 활성 플레이어의 목숨을 그린다. 입력: X = p1_score_rec 또는 p2_score_rec. X는 보존
lives_add_and_draw
        BSR    lives_add                ; 6EBD 8d08  새 수도 그린다
        PSHS   X                        ; 6EBF 3410
        JSR    lives_draw_active        ; 6EC1 bd6e5a  모든 활성 플레이어
        PULS   X                        ; 6EC4 3510
        RTS                             ; 6EC6 39

* 플레이어의 목숨에 lives_per_credit 을 더하고(BCD) 그린다. 입력: X = pN_score_rec
lives_add
        CMPX   #$1084                   ; 6EC7 8c1084  플레이어 2?
        BEQ    b0_loc_6EDB              ; 6ECA 270f
        LDA    <lives_per_credit        ; 6ECC 9648  크레디트당 목숨
        ADDA   <p1_lives                ; 6ECE 9b81
        DAA                             ; 6ED0 19  BCD
        STA    <p1_lives                ; 6ED1 9781
        LDX    #K1_TILE_B+$304          ; 6ED3 8e2f04  줄 4, 열 24
        LDB    <p1_lives                ; 6ED6 d681
        JMP    lives_draw_one           ; 6ED8 7e6e75
b0_loc_6EDB
        LDA    <lives_per_credit        ; 6EDB 9648  플레이어 2도 같음
        ADDA   <p2_lives                ; 6EDD 9b8d
        DAA                             ; 6EDF 19  BCD
        STA    <p2_lives                ; 6EE0 978d
        LDX    #K1_TILE_B+$A4           ; 6EE2 8e2ca4  줄 4, 열 5
        LDB    <p2_lives                ; 6EE5 d68d
        JMP    lives_draw_one           ; 6EE7 7e6e75

* join_request 의 플레이어를 시작 또는 재시작시킨다: 활성으로 표시, 첫 스테이지가 시작될 때 목숨 지급, 플레이어 기록 작성. 요청은 지우지 않는다
player_setup
        LDA    <join_request            ; 6EEA 9616
        BEQ    b0_loc_6F29              ; 6EEC 273b  아무도 없음
        LDB    #$02                     ; 6EEE c602  플레이어 두 명
        STB    <tmp54                   ; 6EF0 d754
        LDU    #player_setup_table      ; 6EF2 ce6f2a
b0_loc_6EF5
        ANDA   ,U                       ; 6EF5 a4c4  이 플레이어의 비트
        BEQ    b0_loc_6F1F              ; 6EF7 2726
        LDA    <players_active          ; 6EF9 9615  이제 활성
        ORA    ,U                       ; 6EFB aac4
        STA    <players_active          ; 6EFD 9715
        LDX    <<4,U                    ; 6EFF ae44  점수 기록
        LDA    <game_step               ; 6F01 9605
        CMPA   #$03                     ; 6F03 8103  게임 단계 3 = 스테이지 시작; 목숨을 잃은 뒤 재시작(단계 4)에서는 목숨을 주지 않는다
        BNE    b0_loc_6F12              ; 6F05 260b
        LDA    <stage_palette           ; 6F07 9692  $1092 는 끝낸 스테이지를 센다: 목숨은 첫 스테이지에서만
        BNE    b0_loc_6F12              ; 6F09 2607
        PSHS   U                        ; 6F0B 3440  U = 표 항목
        JSR    lives_add_and_draw       ; 6F0D bd6ebd
        PULS   U                        ; 6F10 3540
b0_loc_6F12
        LDX    <<2,U                    ; 6F12 ae42  플레이어 기록
        LDA    <<1,U                    ; 6F14 a641  플레이어 번호
        STA    <<3,X                    ; 6F16 a703  +3 = 가운데 기준 -$0D: 플레이어 번호
        PSHS   U                        ; 6F18 3440
        JSR    player_record_init       ; 6F1A bd6f36
        PULS   U                        ; 6F1D 3540
b0_loc_6F1F
        LDA    <join_request            ; 6F1F 9616  다음 비트를 위해 다시 요청값
        BEQ    b0_loc_6F29              ; 6F21 2706
        LEAU   <<6,U                    ; 6F23 3346  다음 항목
        DEC    <tmp54                   ; 6F25 0a54
        BNE    b0_loc_6EF5              ; 6F27 26cc
b0_loc_6F29
        RTS                             ; 6F29 39

* 6바이트 항목 두 개: join_request 의 비트, 플레이어 번호, 플레이어 기록 주소, 점수 기록 주소
player_setup_table
        FCB    $01,$00,$12,$00,$10,$78  ; 6F2A  플레이어 1: $1200, $1078
        FCB    $02,$01,$12,$C0,$10,$84  ; 6F30  플레이어 2: $12C0, $1084

* 플레이어 기록의 처음 세 부분을 견본으로 채우고 스테이지 종류에 맞는 시작 위치를 설정한다.
* 입력: X = 기록 시작($1200 또는 $12C0), +3에 플레이어 번호
player_record_init
        PSHS   X                        ; 6F36 3410
        LDB    #$48                     ; 6F38 c648  $18 바이트짜리 3부분
        LDU    #player_template_table   ; 6F3A ce6f73
        LDA    <<3,X                    ; 6F3D a603  플레이어 번호
        LSLA                            ; 6F3F 48
        LDU    A,U                      ; 6F40 eec6  이 플레이어의 견본
b0_loc_6F42
        LDA    ,U+                      ; 6F42 a6c0  복사
        STA    ,X+                      ; 6F44 a780
        DECB                            ; 6F46 5a
        BNE    b0_loc_6F42              ; 6F47 26f9
        PULS   X                        ; 6F49 3510
        LDU    #start_pos_table         ; 6F4B ce7007  시작 위치, 스테이지 종류별 x와 y
        LDA    <<3,X                    ; 6F4E a603  플레이어 번호, 이제 견본에서 온 것
        LSLA                            ; 6F50 48
        LDU    A,U                      ; 6F51 eec6
        LDA    <stage_type              ; 6F53 96d4  스테이지 종류
        LSLA                            ; 6F55 48
        LDD    A,U                      ; 6F56 ecc6  A = x, B = y
        STA    <<4,X                    ; 6F58 a704  부분 1: x
        STA    <$16,X                   ; 6F5A a78816  가운데의 +6, +7 워드도 x, y를 보관한다
        STA    <$34,X                   ; 6F5D a78834  부분 3: x
        ADDA   #$10                     ; 6F60 8b10  16픽셀
        STA    <$1C,X                   ; 6F62 a7881c  부분 2: x + 16
        STB    <<6,X                    ; 6F65 e706  부분 1: y
        STB    <$17,X                   ; 6F67 e78817  가운데 +7: y
        SUBB   #$10                     ; 6F6A c010  16픽셀
        STB    <$1E,X                   ; 6F6C e7881e  부분 2: y - 16
        STB    <$36,X                   ; 6F6F e78836  부분 3: y - 16
        RTS                             ; 6F72 39

* 인덱스: 플레이어 번호
player_template_table
        FDB    player1_template         ; 6F73
        FDB    player2_template         ; 6F75

* 플레이어 1의 기록: $18 바이트짜리 3부분, 각 세 줄: 기록 오프셋 -$10 .. -9, -8 .. -1, 0 .. +7
player1_template
        FCB    $81,$01,$00,$00,$00,$00,$00,$00 ; 6F77  부분 1, -$10: 상태 바이트 $81, 종류 1, -$0D 에 플레이어 번호
        FCB    $40,$00,$00,$00,$05,$04,$00,$00 ; 6F7F  -8: 스프라이트 코드와 색; -4와 -3 = 5, 4
        FCB    $00,$00,$00,$88,$00,$00,$00,$00 ; 6F87  0: +3 = 스프라이트 플래그 $88
        FCB    $80,$00,$00,$00,$00,$00,$00,$00 ; 6F8F  부분 2
        FCB    $58,$00,$00,$00,$00,$00,$00,$00 ; 6F97
        FCB    $10,$00,$00,$80,$00,$00,$00,$00 ; 6F9F
        FCB    $80,$00,$00,$01,$00,$00,$00,$00 ; 6FA7  부분 3
        FCB    $59,$00,$00,$00,$00,$00,$00,$00 ; 6FAF
        FCB    $00,$00,$00,$80,$00,$01,$80,$00 ; 6FB7

* 플레이어 2의 기록, 같은 배치; 스프라이트 코드가 다르고 스프라이트 플래그의 b6이 켜져 있다
player2_template
        FCB    $81,$01,$00,$01,$00,$00,$00,$00 ; 6FBF  부분 1, 플레이어 번호 1
        FCB    $9C,$01,$00,$00,$05,$04,$00,$00 ; 6FC7
        FCB    $00,$00,$00,$C8,$00,$00,$00,$00 ; 6FCF
        FCB    $81,$00,$00,$00,$00,$00,$00,$00 ; 6FD7  부분 2
        FCB    $F5,$01,$00,$00,$00,$00,$00,$00 ; 6FDF
        FCB    $10,$00,$00,$C0,$00,$00,$00,$00 ; 6FE7
        FCB    $81,$00,$00,$01,$00,$00,$00,$00 ; 6FEF  부분 3
        FCB    $F6,$01,$00,$00,$00,$00,$00,$00 ; 6FF7
        FCB    $00,$00,$00,$C0,$00,$01,$80,$00 ; 6FFF
