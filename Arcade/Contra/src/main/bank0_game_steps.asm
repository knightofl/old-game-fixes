* bank0_game_steps - 시작 주소 $7007, 뱅크 0
* 뱅크 0에 있는 게임 단계 처리: 스테이지 소개, 컨티뉴, 게임 오버.

* 플레이어의 시작 위치, b0:6F4B 에서 읽는다. 인덱스 1: 플레이어 번호(기록 시작 +3); 각각 stage_type (0-5)을 인덱스로 하는 표를 가리킨다.
start_pos_table
        FDB    start_pos_p1             ; 7007  플레이어 1, 플레이어 2
        FDB    start_pos_p2             ; 7009

* stage_type 마다 한 행: 기록 -$0C (칩 y = 모니터의 가로, 왼쪽으로 커진다), 기록 -$0A (칩 x = 세로, 아래로 커진다).
start_pos_p1
        FCB    $90,$BF                  ; 700B  스테이지 종류 0
        FCB    $98,$30                  ; 700D  스테이지 종류 1
        FCB    $00,$00                  ; 700F  스테이지 종류 2: 0,0
        FCB    $98,$30                  ; 7011  스테이지 종류 3
        FCB    $00,$00                  ; 7013  스테이지 종류 4: 0,0
        FCB    $90,$A0                  ; 7015  스테이지 종류 5

* 플레이어 2도 같음.
start_pos_p2
        FCB    $50,$BF                  ; 7017  스테이지 종류 0
        FCB    $48,$30                  ; 7019  스테이지 종류 1
        FCB    $00,$00                  ; 701B  스테이지 종류 2: 0,0
        FCB    $B0,$30                  ; 701D  스테이지 종류 3
        FCB    $00,$00                  ; 701F  스테이지 종류 4: 0,0
        FCB    $50,$A0                  ; 7021  스테이지 종류 5

* 플레이 단계의 매 프레임: 마지막 플레이어가 마지막 목숨을 잃으면(플래그 $1094) 게임 단계 6, 컨티뉴 화면으로 간다.
game_over_check
        LDB    <all_players_out         ; 7023 d694  목숨이 남은 사람이 없으면 95C6 에서 설정
        BEQ    b0_loc_7034              ; 7025 270d
        LDA    #$06                     ; 7027 8606  게임 단계 6: 컨티뉴 화면
        STA    <game_step               ; 7029 9705
        CLR    <sub_step                ; 702B 0f07
        CLR    <sub_step2               ; 702D 0f09
        LDD    #$2030                   ; 702F cc2030  상위 바이트만 쓴다: step_timer = $20 프레임
        STA    <step_timer              ; 7032 9704
b0_loc_7034
        RTS                             ; 7034 39

* 게임 중 참가: 시작 버튼 1 또는 2에 크레디트(또는 무료 플레이)가 있으면 그 플레이어가 게임에 들어온다.
* 출력: $1016 (만들 기록)과 $109F (더할 목숨), 각각 b0 플레이어 1, b1 플레이어 2.
join_check
        LDA    <game_running            ; 7035 9617
        BEQ    b0_loc_7034              ; 7037 27fb  어트랙트 모드: 여기서는 참가 불가
        CLR    <join_request            ; 7039 0f16  아직 만들어야 할 플레이어 없음
        LDB    <credits                 ; 703B d61a  크레디트 또는 무료 플레이?
        ORB    <free_play               ; 703D da49
        LBEQ   b0_loc_70C5              ; 703F 10270082  둘 다 없음: 할 일 없음
        LDA    <p1_joined               ; 7043 969b  0이 아님: 플레이어 1은 이미 이 게임에 크레디트를 냈다
        BNE    b0_loc_7085              ; 7045 263e
        LDA    <sys_input               ; 7047 962e
        BITA   #$08                     ; 7049 8508  시작 1이 지금 눌리고 ...
        BEQ    b0_loc_7085              ; 704B 2738
        LDA    <sys_input_prev          ; 704D 9632
        BITA   #$08                     ; 704F 8508  ... 이전 프레임에는 안 눌림
        BNE    b0_loc_7085              ; 7051 2632
        TST    <free_play               ; 7053 0d49  무료 플레이: 크레디트를 빼지 않는다
        BNE    b0_loc_705F              ; 7055 2608
        TST    <credits                 ; 7057 0d1a  크레디트 하나로 지불
        LBEQ   b0_loc_70C5              ; 7059 10270068

* 플레이어가 아직 활성인지 7067 에서 검사하기 전에 크레디트를 빼고 $109F 를 설정한다. 버그가 아니다: 활성 플레이어는 항상 $109B / $109C 가 설정되어 있고, 이는 컨티뉴 화면에서만 지워지며 거기서는 706B 가 들여보낸다.
        DEC    <credits                 ; 705D 0a1a
b0_loc_705F
        LDA    <continue_request        ; 705F 969f  플레이어 1의 새 목숨을 요청
        ORA    #$01                     ; 7061 8a01
        STA    <continue_request        ; 7063 979f
        LDA    <players_active          ; 7065 9615
        BITA   #$01                     ; 7067 8501  플레이어 1이 아직 게임에 있나?
        BEQ    b0_loc_7071              ; 7069 2706
        LDA    <game_step               ; 706B 9605  실행된 적 없음: 활성 플레이어는 이미 참가했음, 705D 참고
        CMPA   #$06                     ; 706D 8106  컨티뉴 화면에서는 언제나 참가할 수 있다
        BNE    b0_loc_7085              ; 706F 2614
b0_loc_7071
        INC    <p1_joined               ; 7071 0c9b  플레이어 1을 참가로 표시
        LDA    <join_request            ; 7073 9616
        ORA    #$01                     ; 7075 8a01  플레이어 1의 기록을 만든다
        STA    <join_request            ; 7077 9716
        LDD    #$0501                   ; 7079 cc0501  명령 5: 플레이어 1의 점수를 지운다
        JSR    cmd_add_b0               ; 707C bd6d94
        LDD    #$0601                   ; 707F cc0601  명령 6: 그린다
        JSR    cmd_add_b0               ; 7082 bd6d94
b0_loc_7085
        LDA    <p2_joined               ; 7085 969c  플레이어 2도 같음
        BNE    b0_loc_70C5              ; 7087 263c
        LDA    <sys_input               ; 7089 962e
        BITA   #$10                     ; 708B 8510  시작 2이 지금 눌리고 ...
        BEQ    b0_loc_70C5              ; 708D 2736
        LDA    <sys_input_prev          ; 708F 9632
        BITA   #$10                     ; 7091 8510  ... 이전 프레임에는 안 눌림
        BNE    b0_loc_70C5              ; 7093 2630
        TST    <free_play               ; 7095 0d49  무료 플레이
        BNE    b0_loc_709F              ; 7097 2606
        TST    <credits                 ; 7099 0d1a  남은 크레디트 없음
        BEQ    b0_loc_70C5              ; 709B 2728
        DEC    <credits                 ; 709D 0a1a  크레디트 하나로 지불
b0_loc_709F
        LDA    <continue_request        ; 709F 969f
        ORA    #$02                     ; 70A1 8a02  플레이어 2의 새 목숨을 요청
        STA    <continue_request        ; 70A3 979f
        LDA    <players_active          ; 70A5 9615
        BITA   #$02                     ; 70A7 8502  플레이어 2이 아직 게임에 있나?
        BEQ    b0_loc_70B1              ; 70A9 2706
        LDA    <game_step               ; 70AB 9605
        CMPA   #$06                     ; 70AD 8106  컨티뉴 화면
        BNE    b0_loc_70C5              ; 70AF 2614
b0_loc_70B1
        INC    <p2_joined               ; 70B1 0c9c  플레이어 2을 참가로 표시
        LDA    <join_request            ; 70B3 9616
        ORA    #$02                     ; 70B5 8a02  플레이어 2의 기록을 만든다
        STA    <join_request            ; 70B7 9716
        LDD    #$0502                   ; 70B9 cc0502  플레이어 2의 점수를 지운다
        JSR    cmd_add_b0               ; 70BC bd6d94
        LDD    #$0602                   ; 70BF cc0602  그린다
        JSR    cmd_add_b0               ; 70C2 bd6d94
b0_loc_70C5
        LDA    <credits                 ; 70C5 961a  마지막으로 본 크레디트 수: 타이틀은 차이가 나면 반응한다
        STA    <credits_shown           ; 70C7 971b
        RTS                             ; 70C9 39

* 점수가 기준점을 넘으면 추가 목숨을 준다. 출력: tmp54 = 준 목숨 수(0이 아니면 호출한 쪽이 사운드 3을 낸다).
extra_life_check
        LDA    <game_running            ; 70CA 9617  어트랙트 모드에서는 안 함
        BEQ    b0_loc_7125              ; 70CC 2757
        LDX    #p1_score                ; 70CE 8e107c  플레이어 1
        LDA    <players_active          ; 70D1 9615
        LSRA                            ; 70D3 44  b0: 플레이어 1 활성
        BCC    b0_loc_70D8              ; 70D4 2402
        BSR    extra_life_player        ; 70D6 8d09
b0_loc_70D8
        LDA    <players_active          ; 70D8 9615
        BITA   #$02                     ; 70DA 8502  플레이어 2 활성?
        BEQ    b0_loc_7125              ; 70DC 2747
        LDX    #p2_score                ; 70DE 8e1088  플레이어 2용 루틴으로 이어짐

* X = 플레이어의 점수: -3 다음 기준점 워드, 0-3 BCD 점수, +4 첫 추가 목숨 지급됨, +5 목숨(BCD).
extra_life_player
        LDD    ,X                       ; 70E1 ec84  점수의 상위 두 바이트
        CMPD   <<-3,X                   ; 70E3 10a31d
        BCS    b0_loc_7125              ; 70E6 253d  기준점 미만
        LDA    <bonus_repeat            ; 70E8 964d  0이 아님: 추가 목숨 반복
        BNE    b0_loc_70F0              ; 70EA 2604
        LDA    <<4,X                    ; 70EC a604  추가 목숨은 하나뿐, 이미 줬나?
        BNE    b0_loc_7125              ; 70EE 2635
b0_loc_70F0
        LDA    #$01                     ; 70F0 8601  지급했음을 기억
        STA    <<4,X                    ; 70F2 a704
        INC    <tmp54                   ; 70F4 0c54  호출한 쪽에 소리를 내라고 알린다
        LDA    <<5,X                    ; 70F6 a605
        ADDA   #$01                     ; 70F8 8b01  목숨 하나 더, BCD
        DAA                             ; 70FA 19
        STA    <<5,X                    ; 70FB a705
        TFR    A,B                      ; 70FD 1f89
        PSHS   X                        ; 70FF 3410  표시 루틴용으로 B에 목숨
        CMPX   #$107C                   ; 7101 8c107c  플레이어 1 또는 2: 목숨 표시 위치
        BEQ    b0_loc_710B              ; 7104 2705
        LDX    #K1_TILE_B+$A4           ; 7106 8e2ca4  플레이어 2: 모니터 오른쪽
        BRA    b0_loc_710E              ; 7109 2003
b0_loc_710B
        LDX    #K1_TILE_B+$304          ; 710B 8e2f04  플레이어 1: 왼쪽
b0_loc_710E
        JSR    lives_draw_one           ; 710E bd6e75  남은 목숨 수를 그린다
        PULS   X                        ; 7111 3510
        LDA    <bonus_repeat            ; 7113 964d  반복 없음: 기준점 그대로
        BEQ    b0_loc_7125              ; 7115 270e
        LDA    <<-2,X                   ; 7117 a61e  다음 기준점 = 이전 값 + 반복 간격(BCD)
        ADDA   <bonus_interval_mid      ; 7119 9b4f
        DAA                             ; 711B 19
        STA    <<-2,X                   ; 711C a71e
        LDA    <<-3,X                   ; 711E a61d  상위 바이트, 캐리 포함
        ADCA   <bonus_interval          ; 7120 994e
        DAA                             ; 7122 19
        STA    <<-3,X                   ; 7123 a71d
b0_loc_7125
        RTS                             ; 7125 39

* 쓰이지 않음: 호출하는 곳을 찾지 못함. X = 플레이어 기록; 그 플레이어의 목숨을 표시, 고정 ROM의 95F8 과 같다.
unused_show_lives
        LDA    <<-$0D,X                 ; 7126 a613  플레이어 번호
        LDX    #K1_TILE_B+$A4           ; 7128 8e2ca4  플레이어 2의 위치
        LDB    <p2_lives                ; 712B d68d
        TSTA                            ; 712D 4d
        BNE    b0_loc_7135              ; 712E 2605
        LDX    #K1_TILE_B+$304          ; 7130 8e2f04  플레이어 1의 위치
        LDB    <p1_lives                ; 7133 d681
b0_loc_7135
        JMP    lives_draw_one           ; 7135 7e6e75

* 게임 단계 0, 하위 단계 0의 끝(84DF 에서 점프): 난이도 스위치에 따른 랭크, 게임당 목숨, 첫 추가 목숨 기준점.
game_init_rank
        LDA    <difficulty              ; 7138 964c  DSW2 의 난이도
        TFR    A,B                      ; 713A 1f89
        STD    <rank                    ; 713C dd90  랭크와 기본 랭크는 난이도에서 시작
        JSR    read_lives_switch        ; 713E bd652a  DSW2 의 크레디트당 목숨
        LDU    #p1_next_bonus           ; 7141 ce1079  플레이어 1의 기준점
        BSR    set_first_bonus          ; 7144 8d0a
        LDU    #p2_next_bonus           ; 7146 ce1085  플레이어 2의 기준점
        BSR    set_first_bonus          ; 7149 8d05
        CLR    <players_active          ; 714B 0f15  기록을 만들 때 다시 설정(6EEA)
        INC    <sub_step                ; 714D 0c07
        RTS                             ; 714F 39

* U = 플레이어의 기준점: 3바이트짜리 첫 기준점을 복사하고 "추가 목숨 지급됨" 플래그(+7)를 지운다.
set_first_bonus
        LDX    #first_bonus             ; 7150 8e1051
        LDD    ,X++                     ; 7153 ec81
        STD    ,U++                     ; 7155 edc1
        LDB    ,X                       ; 7157 e684  셋째 바이트, 비교하는 곳 없음
        STB    ,U                       ; 7159 e7c4
        CLR    <<5,U                    ; 715B 6f45  U가 2만큼 나아갔다: 여기는 점수 +4
        RTS                             ; 715D 39

* 게임 단계 0, 하위 단계 1: 화면 지우기를 요청한다.
game_init_clear
        INC    <clear_busy              ; 715E 0c6e  화면이 지워지면 명령 0이 되돌린다
        INC    <sub_step                ; 7160 0c07
        LDD    #$0000                   ; 7162 cc0000  명령 0: 화면 지우기
        JMP    cmd_add_b0               ; 7165 7e6d94

* 게임 단계 0, 하위 단계 2: 화면 지우기를 기다린 뒤 게임 단계 1.
game_init_end
        TST    <clear_busy              ; 7168 0d6e
        BNE    b0_loc_717C              ; 716A 2610  메인 루프가 아직 지우는 중
        JSR    scroll_reset_b0          ; 716C bd7200  스크롤 레지스터를 0으로
        LDA    <shadow_coin             ; 716F 96f3
        ANDA   #$F8                     ; 7171 84f8  코인 카운터 둘 다 끔, b2 끔
        STA    <shadow_coin             ; 7173 97f3
        STA    >IO_COIN_COUNTER         ; 7175 b70018
        INC    <game_step               ; 7178 0c05  다음: 게임 단계 1, 스테이지 준비
        CLR    <sub_step                ; 717A 0f07
b0_loc_717C
        RTS                             ; 717C 39

* 게임 단계 1의 끝(84EC 에서 점프): 화면 반전, 스테이지 타이머 0, 팔레트 뱅크, 물체 RAM 모두 지우기; 다음 게임 단계.
stage_init_end
        LDB    <shadow_ctrl7            ; 717D d6f0
        ANDB   #$F7                     ; 717F c4f7  반전 비트 끔, 필요하면 71F2 가 다시 켠다
        JSR    set_screen_flip_b0_in_b  ; 7181 bd71f2
        CLR    <end_wait_timer          ; 7184 0f08
        CLR    <stage_time              ; 7186 0f19  스테이지 시간은 0에서 시작
        LDD    #$0010                   ; 7188 cc0010  칩 1은 팔레트 뱅크 0, 칩 2는 1
        STA    <shadow_k1_ctrl6         ; 718B 97fc
        STB    <shadow_k2_ctrl6         ; 718D d7fd
        JSR    clear_object_ram_b0      ; 718F bd7212  물체 기록을 모두 지운다
        INC    <game_step               ; 7192 0c05
        CLR    <sub_step                ; 7194 0f07
        CLR    <sub_step2               ; 7196 0f09
        RTS                             ; 7198 39

* 게임 단계 2, 하위 단계 0: "START"를 $20 프레임 동안 표시한다.
stage_intro_text
        INC    <sub_step                ; 7199 0c07
        LDD    #$0200                   ; 719B cc0200  명령 2: 글자 색 0
        JSR    cmd_add_b0               ; 719E bd6d94
        LDD    #$010B                   ; 71A1 cc010b  명령 1: 메시지 $0B "START"
        JSR    cmd_add_b0               ; 71A4 bd6d94
        LDA    #$20                     ; 71A7 8620  $20프레임
        STA    <step_timer              ; 71A9 9704
b0_loc_71AB
        RTS                             ; 71AB 39

* 게임 단계 2, 하위 단계 1: 기다린 뒤 화면 지우기를 요청한다.
stage_intro_wait
        DEC    <step_timer              ; 71AC 0a04
        BNE    b0_loc_71AB              ; 71AE 26fb  시간이 안 지남
        INC    <clear_busy              ; 71B0 0c6e
        LDD    #$0000                   ; 71B2 cc0000  명령 0: 화면 지우기
        JSR    cmd_add_b0               ; 71B5 bd6d94
        INC    <sub_step                ; 71B8 0c07
        RTS                             ; 71BA 39

* 게임 단계 2, 하위 단계 3: 화면 지우기를 기다린다. 명령 $0B 와 8은 cmd_table 에서 둘 다 RTS(쓰이지 않는 기능)다.
stage_intro_clear
        TST    <clear_busy              ; 71BB 0d6e  아직 지우는 중
        BNE    b0_loc_71AB              ; 71BD 26ec
        CLR    <all_players_out         ; 71BF 0f94  다시 살아 있는 사람이 있다
        LDA    #$01                     ; 71C1 8601  이것을 되돌리는 명령은 없다; 다음 화면 지우기가 되돌린다
        STA    <clear_busy              ; 71C3 976e
        LDD    #$0B00                   ; 71C5 cc0b00  명령 $0B: 아무 일도 안 함
        JSR    cmd_add_b0               ; 71C8 bd6d94
        LDD    #$0810                   ; 71CB cc0810  명령 8: 아무 일도 안 함
        JSR    cmd_add_b0               ; 71CE bd6d94
        INC    <sub_step                ; 71D1 0c07
        RTS                             ; 71D3 39

* 메인 모드 0, 리셋 뒤 한 번 실행: 반전, 스크롤 0, 모든 단계 카운터 0, 이어서 어트랙트 모드.
main_mode_init
        JSR    set_screen_flip_b0       ; 71D4 bd71ee
        LDA    <shadow_coin             ; 71D7 96f3
        ANDA   #$BF                     ; 71D9 84bf  b6 끔(게임이 끝날 때 8764 에서 다시 켠다)
        STA    <shadow_coin             ; 71DB 97f3
        STA    >IO_COIN_COUNTER         ; 71DD b70018
        JSR    scroll_reset_b0          ; 71E0 bd7200
        CLR    <game_step               ; 71E3 0f05  모든 단계 카운터를 0으로
        CLR    <sub_step                ; 71E5 0f07
        CLR    <sub_step2               ; 71E7 0f09
        CLR    <game_running            ; 71E9 0f17  크레디트를 넣은 게임 아님
        INC    <main_mode               ; 71EB 0c01  메인 모드 1: 어트랙트
        RTS                             ; 71ED 39

* DSW3 에 따라 칩 1의 반전 비트(CTRL7 의 b3)를 설정한다. 진입점 71F2: CTRL7 을 B로 받아 같은 처리.
set_screen_flip_b0
        LDB    <shadow_ctrl7            ; 71EE d6f0
        ANDB   #$F7                     ; 71F0 c4f7

set_screen_flip_b0_in_b
        LDA    <dsw3_inv                ; 71F2 962d
        ANDA   #$01                     ; 71F4 8401  DSW3 b0: 화면 반전
        BEQ    b0_loc_71FA              ; 71F6 2702
        EORB   #$08                     ; 71F8 c808  b3: 반전
b0_loc_71FA
        STB    <shadow_ctrl7            ; 71FA d7f0
        STB    >K1_CTRL7                ; 71FC f70007
        RTS                             ; 71FF 39

* 두 칩의 스크롤 레지스터와 칩 1용 인터럽트 사본을 0으로 한다.
scroll_reset_b0
        CLRA                            ; 7200 4f
        STA    >K1_CTRL0                ; 7201 b70000  레지스터 자체
        STA    >K2_CTRL0                ; 7204 b70060
        STA    >K1_CTRL2                ; 7207 b70002
        STA    >K2_CTRL2                ; 720A b70062
        STA    <k1_scroll_x             ; 720D 97be  인터럽트가 쓰는 사본
        STA    <k1_scroll_y             ; 720F 97c0
        RTS                             ; 7211 39

* 물체 기록 1200-1F7F 와 스프라이트 버퍼 빈 부분 3300-37FF, 3B00-3FBF, 5300-57FF 의 변수를 지운다. 8692 와 같다.
clear_object_ram_b0
        LDX    #p1_obj                  ; 7212 8e1200  물체 기록
        LDU    #$0000                   ; 7215 ce0000
b0_loc_7218
        STU    ,X++                     ; 7218 ef81
        CMPX   #$1F80                   ; 721A 8c1f80
        BCS    b0_loc_7218              ; 721D 25f9
        LDY    #hs_p1_colour            ; 721F 108e3300  칩 1 스프라이트 버퍼 0 뒤의 변수
        BSR    clear_1280_b0            ; 7223 8d0d
        LDX    #$0260                   ; 7225 8e0260  $260 워드: 3FBF 에서 멈추므로 3FC0-3FFF 는 남는다
        LDY    #spawn_list_pos          ; 7228 108e3b00
        BSR    clear_words_b0           ; 722C 8d07
        LDY    #K2_SPRITES0+$300        ; 722E 108e5300  루틴으로 한 번 더 이어짐

* Y부터 $500 바이트를 지운다. clear_words_b0: X 워드. U는 0이어야 한다.
clear_1280_b0
        LDX    #$0280                   ; 7232 8e0280  $280워드

clear_words_b0
        STU    ,Y++                     ; 7235 efa1
        LEAX   <<-1,X                   ; 7237 301f
        BNE    clear_words_b0           ; 7239 26fa
        RTS                             ; 723B 39

* 어트랙트 단계 1(타이틀), 하위 단계 0: 스크롤 0, 반전, 화면 지우기 요청.
title_init
        JSR    scroll_reset_b0          ; 723C bd7200
        JSR    set_screen_flip_b0       ; 723F bd71ee
        LDA    #$01                     ; 7242 8601
        STA    <clear_busy              ; 7244 976e
        LDD    #$0000                   ; 7246 cc0000  명령 0: 화면 지우기
        JSR    cmd_add_b0               ; 7249 bd6d94
        INC    <sub_step                ; 724C 0c07
        RTS                             ; 724E 39

* 게임 단계 5(스테이지 완료), 하위 단계 0: 종류 0 스테이지 뒤에 랭크를 올리고, 모든 플레이어를 다시 만들게 하고, 물체와 화면을 지운다.
stage_end_init
        CLR    <stage_time              ; 724F 0f19  스테이지 시간 0
        LDA    <stage_type              ; 7251 96d4
        BNE    b0_loc_7263              ; 7253 260e  스테이지 종류 0만
        LDB    <rank_at_start           ; 7255 d691  기본 랭크 + 3, 최대 $0C
        ADDB   #$03                     ; 7257 cb03
        CMPB   #$0C                     ; 7259 c10c
        BLS    b0_loc_725F              ; 725B 2302
        LDB    #$0C                     ; 725D c60c  필요한 적 없음: 스위치는 최대 6, 유형 0 스테이지 두 개가 3씩 더해 $0C
b0_loc_725F
        STB    <rank_at_start           ; 725F d791
        STB    <rank                    ; 7261 d790  진행 중인 랭크는 여기서 다시 시작
b0_loc_7263
        LDA    <players_active          ; 7263 9615  아직 플레이 중인 사람은 모두 새 기록을 받는다
        STA    <join_request            ; 7265 9716
        JSR    clear_object_ram_b0      ; 7267 bd7212
        INC    <sub_step                ; 726A 0c07
        INC    <clear_busy              ; 726C 0c6e
        LDD    #$0000                   ; 726E cc0000  명령 0: 화면 지우기
        JMP    cmd_add_b0               ; 7271 7e6d94

* 게임 단계 6, 하위 단계 3: "THE END"를 $FF 프레임 유지한 뒤 물체와 화면을 지운다.
the_end_wait
        DEC    <step_timer              ; 7274 0a04
        BNE    b0_loc_7289              ; 7276 2611  시간이 안 지남
        JSR    clear_object_ram_b0      ; 7278 bd7212
        INC    <clear_busy              ; 727B 0c6e
        LDD    #$0000                   ; 727D cc0000  명령 0: 화면 지우기
        JSR    cmd_add_b0               ; 7280 bd6d94
        INC    <sub_step                ; 7283 0c07
        LDA    #$50                     ; 7285 8650  다음 단계까지 $50 프레임
        STA    <end_wait_timer          ; 7287 9708
b0_loc_7289
        RTS                             ; 7289 39

* 어트랙트 단계 0: 코인 카운터 포트 비트 0-2와 6 끔; 다음 어트랙트 단계.
attract_init
        LDA    <shadow_coin             ; 728A 96f3
        ANDA   #$B8                     ; 728C 84b8
        ORA    #$00                     ; 728E 8a00  효과 없음
        STA    <shadow_coin             ; 7290 97f3
        STA    >IO_COIN_COUNTER         ; 7292 b70018
        INC    <attract_step            ; 7295 0c03  어트랙트 단계 1: 타이틀
        CLR    <game_step               ; 7297 0f05
        CLR    <sub_step                ; 7299 0f07
        RTS                             ; 729B 39

* 타이틀, 하위 단계 2, 크레디트 없음: "PLEASE DEPOSIT COIN"을 $60 프레임 표시한다.
title_no_credit
        LDD    #$0106                   ; 729C cc0106  명령 1: 메시지 6
        JSR    cmd_add_b0               ; 729F bd6d94
        LDA    #$60                     ; 72A2 8660  $60프레임
        STA    <step_timer              ; 72A4 9704
        INC    <sub_step                ; 72A6 0c07
        CLR    <sub_step2               ; 72A8 0f09
        CLR    p1_obj                   ; 72AA 7f1200  플레이어 1의 상태 바이트 끔
        CLR    p1_state                 ; 72AD 7f1201
        RTS                             ; 72B0 39

* 타이틀, 하위 단계 3: 시간이 지나면 다음 어트랙트 단계로 간다.
title_no_credit_wait
        DEC    <step_timer              ; 72B1 0a04
        BNE    b0_loc_72BF              ; 72B3 260a
        INC    <attract_step            ; 72B5 0c03  어트랙트 단계 2
        CLR    <sub_step                ; 72B7 0f07
        CLR    <sub_step2               ; 72B9 0f09
        LDA    #$20                     ; 72BB 8620  $20프레임
        STA    <step_timer              ; 72BD 9704
b0_loc_72BF
        RTS                             ; 72BF 39

* 타이틀, 하위 단계 4, 크레디트 있음: "PRESS START"와 몇 명이 할 수 있는지 알리는 깜박이는 줄, $60 프레임.
title_credit
        DEC    <step_timer              ; 72C0 0a04
        BEQ    b0_loc_72F7              ; 72C2 2733  시간 지남
        LDD    #$0200                   ; 72C4 cc0200  명령 2: 글자 색 0
        JSR    cmd_add_b0               ; 72C7 bd6d94
        LDD    #$0103                   ; 72CA cc0103  메시지 3 "PRESS START"
        JSR    cmd_add_b0               ; 72CD bd6d94
        LDA    <title_blink_count       ; 72D0 9606
        INC    <title_blink_count       ; 72D2 0c06
        ANDA   #$1F                     ; 72D4 841f  깜박임 주기 $20 프레임
        BEQ    b0_loc_72E3              ; 72D6 270b  주기 시작: 줄을 표시
        CMPA   #$14                     ; 72D8 8114  $14 프레임 뒤 ...
        BNE    b0_loc_72E2              ; 72DA 2606
        LDD    #$0185                   ; 72DC cc0185  ... 지운다(메시지 5, b7 = 지우기)
        JSR    cmd_add_b0               ; 72DF bd6d94
b0_loc_72E2
        RTS                             ; 72E2 39
b0_loc_72E3
        LDA    <credits                 ; 72E3 961a  크레디트가 정확히 하나일 때만 0
        DECA                            ; 72E5 4a
        ORA    <free_play               ; 72E6 9a49  무료 플레이는 두 명분으로 친다
        BNE    b0_loc_72F1              ; 72E8 2607
        LDD    #$0104                   ; 72EA cc0104  메시지 4 "ONE PLAYER ONLY"
        JSR    cmd_add_b0               ; 72ED bd6d94
        RTS                             ; 72F0 39
b0_loc_72F1
        LDD    #$0105                   ; 72F1 cc0105  메시지 5 "ONE OR TWO PLAYERS"
        JMP    cmd_add_b0               ; 72F4 7e6d94
b0_loc_72F7
        INC    <attract_step            ; 72F7 0c03  어트랙트 단계 2
        CLR    <game_step               ; 72F9 0f05
        CLR    <sub_step                ; 72FB 0f07
        CLR    <step_timer              ; 72FD 0f04
        CLR    <title_blink_count       ; 72FF 0f06  깜박임 카운터
        RTS                             ; 7301 39

* 어트랙트 단계 3(데모 게임), 단계 0: 앞선 화면 지우기를 기다린 뒤 새로 요청한다.
demo_init
        TST    <clear_busy              ; 7302 0d6e
        BNE    b0_loc_7310              ; 7304 260a  아직 지우는 중
        INC    <game_step               ; 7306 0c05
        INC    <clear_busy              ; 7308 0c6e
        LDD    #$0000                   ; 730A cc0000  명령 0: 화면 지우기
        JMP    cmd_add_b0               ; 730D 7e6d94
b0_loc_7310
        RTS                             ; 7310 39  필요한 적 없음: 그림의 화면 지우기는 오래전에 끝남

* 어트랙트 단계 4(순위표), 단계 0: 화면 지우기를 요청한다.
ranking_init
        TST    <clear_busy              ; 7311 0d6e
        BNE    b0_loc_732B              ; 7313 2616  아직 지우는 중
        LDA    #$01                     ; 7315 8601
        STA    <clear_busy              ; 7317 976e
        INC    <game_step               ; 7319 0c05
        LDD    #$0000                   ; 731B cc0000  명령 0: 화면 지우기
        JMP    cmd_add_b0               ; 731E 7e6d94

* 어트랙트 단계 4, 단계 2: 순위표를 유지한 뒤 어트랙트 단계 0부터 다시 시작한다.
ranking_wait
        DEC    <step_timer              ; 7321 0a04
        BNE    b0_loc_732B              ; 7323 2606  시간이 안 지남
        CLR    <attract_step            ; 7325 0f03  타이틀로 돌아감
        CLR    <game_step               ; 7327 0f05
        CLR    <sub_step                ; 7329 0f07
b0_loc_732B
        RTS                             ; 732B 39

* 게임 단계 6, 하위 단계 0의 끝(85ED 에서 점프): 스프라이트로 컨티뉴 화면을 만든다: "CONTINUE"와 점으로 된 숫자, 10 부터 시작.
* 컨티뉴를 세 번 했거나 게임을 끝냈으면 표시하지 않는다(CCFC 가 continue_count 를 3으로 설정).
continue_init
        LDA    <continue_count          ; 732C 969a
        CMPA   #$03                     ; 732E 8103  컨티뉴는 최대 3번
        BCC    b0_loc_733A              ; 7330 2408
        LDU    #word_continue           ; 7332 ce7432  "CONTINUE"
        JSR    word_init                ; 7335 bd7381
        BSR    dots_init                ; 7338 8d1a  점 30 개 전부
b0_loc_733A
        LDD    #$0000                   ; 733A cc0000  8의 가로대인 점 8을 지우고 ...
        STA    p2_obj                   ; 733D b712c0
        STA    continue_dot11           ; 7340 b71308  ... 점 11 도 지운다: 숫자가 10 으로 읽힌다
        STD    <p1_joined               ; 7343 dd9b  두 플레이어 모두 다시 크레디트를 낼 수 있다
        LDA    #$0A                     ; 7345 860a  10 부터 센다
        STA    continue_digit           ; 7347 b73391
        LDB    #$80                     ; 734A c680  10 은 $80 프레임 머문다
        STB    continue_digit_timer     ; 734C f73392
        INC    <sub_step                ; 734F 0c07
        CLR    <all_players_out         ; 7351 0f94  이벤트 처리됨
        RTS                             ; 7353 39

* X = $1210 부터의 기록에 점 스프라이트 30 개를 넣는다(두 플레이어를 모두 덮어쓴다).
dots_init
        LDX    #p1_rec                  ; 7354 8e1210
        LDA    #$1E                     ; 7357 861e  점 30 개
        STA    <tmp54                   ; 7359 9754
        LDD    #$7070                   ; 735B cc7070  숫자의 모서리
        STD    <tmp55                   ; 735E dd55
        LDU    #dot_offsets             ; 7360 ce7452
dots_init_loop
        LDD    #$8106                   ; 7363 cc8106  상태 바이트: 보임; 속성 6: 8x8 픽셀
        STA    <<-$10,X                 ; 7366 a710
        STB    <<3,X                    ; 7368 e703
        LDD    #$0200                   ; 736A cc0200  스프라이트 코드 2, 색 0
        STD    <<-8,X                   ; 736D ed18
        LDD    ,U++                     ; 736F ecc1  이 점의 오프셋
        ADDA   <tmp55                   ; 7371 9b55
        STA    <<-$0C,X                 ; 7373 a714
        ADDB   <tmp56                   ; 7375 db56  모니터의 세로
        STB    <<-$0A,X                 ; 7377 e716
        LEAX   <$18,X                   ; 7379 308818  다음 기록
        DEC    <tmp54                   ; 737C 0a54
        BNE    dots_init_loop           ; 737E 26e3
        RTS                             ; 7380 39

* 단어의 글자 8개를 X = $1660 부터의 기록에 넣는다. U = 워드 8개: 스프라이트 코드, 하위 타일.
word_init
        LDX    #soldiers                ; 7381 8e1660
        LDA    #$08                     ; 7384 8608  글자 8개
        STA    <tmp54                   ; 7386 9754
        LDD    #$9850                   ; 7388 cc9850  첫 글자의 위치
        STD    <tmp55                   ; 738B dd55
b0_loc_738D
        LDD    #$8106                   ; 738D cc8106  보임, 8x8 픽셀
        STA    <<-$10,X                 ; 7390 a710
        STB    <<3,X                    ; 7392 e703
        LDD    <tmp55                   ; 7394 dc55
        STA    <<-$0C,X                 ; 7396 a714
        STB    <<-$0A,X                 ; 7398 e716
        LDD    ,U++                     ; 739A ecc1  글자의 코드와 하위 타일
        STD    <<-8,X                   ; 739C ed18
        LDA    <tmp55                   ; 739E 9655
        SUBA   #$08                     ; 73A0 8008  다음 글자는 8픽셀 오른쪽
        STA    <tmp55                   ; 73A2 9755
        LEAX   <$18,X                   ; 73A4 308818
        DEC    <tmp54                   ; 73A7 0a54
        BNE    b0_loc_738D              ; 73A9 26e2
        RTS                             ; 73AB 39

* 게임 단계 6, 하위 단계 1의 끝(861C 에서 점프): 10 에서 0까지 센다; 플레이어가 참가하면(게임 단계가 이미 4) 화면이 끝난다.
continue_countdown_step
        LDA    <game_step               ; 73AC 9605
        CMPA   #$04                     ; 73AE 8104  861F 가 시작 버튼을 찾았다: 플레이 계속
        BEQ    b0_loc_73CD              ; 73B0 271b
        DEC    continue_digit_timer     ; 73B2 7a3392  이 숫자의 남은 프레임
        BNE    b0_loc_73CC              ; 73B5 2615
        LDA    #$40                     ; 73B7 8640  숫자당 $40 프레임
        STA    continue_digit_timer     ; 73B9 b73392
        DEC    continue_digit           ; 73BC 7a3391
        BPL    countdown_draw           ; 73BF 2a38  다음 숫자
        CLR    <continue_count          ; 73C1 0f9a  0 미만: 아무도 컨티뉴하지 않음

* 숫자를 지우고(패턴 10 은 비어 있다) 다음 하위 단계로 간다.
continue_blank
        LDA    #$0A                     ; 73C3 860a  패턴 10: 점 없음
        STA    continue_digit           ; 73C5 b73391
        BSR    countdown_draw           ; 73C8 8d2f
        INC    <sub_step                ; 73CA 0c07
b0_loc_73CC
        RTS                             ; 73CC 39
b0_loc_73CD
        INC    <continue_count          ; 73CD 0c9a  이 스테이지의 컨티뉴를 센다
        BSR    continue_blank           ; 73CF 8df2  숫자 끔
        LDU    #soldiers                ; 73D1 ce1660  단어를 지운다: 기록 30 개의 상태 바이트 0
        LDA    #$1E                     ; 73D4 861e
        CLRB                            ; 73D6 5f
b0_loc_73D7
        STB    <<-$10,U                 ; 73D7 e750
        LEAU   <$18,U                   ; 73D9 33c818
        DECA                            ; 73DC 4a
        BNE    b0_loc_73D7              ; 73DD 26f8
        LDA    #$83                     ; 73DF 8683  다시 시작하는 플레이어의 상태 바이트
        LDX    #p1_rec                  ; 73E1 8e1210  점이 플레이어 기록을 썼으므로 복원
        LDB    <players_active          ; 73E4 d615
        LSRB                            ; 73E6 54  플레이어 1 활성?
        BCC    b0_loc_73EB              ; 73E7 2402
        BSR    set_player_status        ; 73E9 8d06
b0_loc_73EB
        LSRB                            ; 73EB 54  플레이어 2 활성?
        BCC    b0_loc_73CC              ; 73EC 24de
        LDX    #p2_rec                  ; 73EE 8e12d0

set_player_status
        STA    <<-$10,X                 ; 73F1 a710  첫째 스프라이트 부분
        STA    <<8,X                    ; 73F3 a708  둘째 부분
        STA    <$20,X                   ; 73F5 a78820  셋째 부분
        RTS                             ; 73F8 39

* continue_digit 을 표시한다: 처음 점 24 개는 24 비트 패턴에 따라 보이거나 숨고, 마지막 6개("10"의 1 일부)는 끈다.
countdown_draw
        LDX    #p1_rec                  ; 73F9 8e1210
        LDU    #digit_patterns          ; 73FC ce748e
        LDA    #$03                     ; 73FF 8603  숫자당 3바이트
        LDB    continue_digit           ; 7401 f63391
        MUL                             ; 7404 3d
        LEAU   B,U                      ; 7405 33c5
        LEAU   <<3,U                    ; 7407 3343  항목 끝에서 거꾸로 읽는다
        LDA    #$03                     ; 7409 8603
        STA    <tmp54                   ; 740B 9754
b0_loc_740D
        LDA    ,-U                      ; 740D a6c2  바이트당 점 8개, b0 먼저
        LDB    #$08                     ; 740F c608
        STB    <tmp55                   ; 7411 d755
b0_loc_7413
        LDB    #$81                     ; 7413 c681  보임
        LSRA                            ; 7415 44
        BCS    b0_loc_7419              ; 7416 2501  비트 켜짐: 점 켬
        CLRB                            ; 7418 5f
b0_loc_7419
        STB    <<-$10,X                 ; 7419 e710
        LEAX   <$18,X                   ; 741B 308818
        DEC    <tmp55                   ; 741E 0a55
        BNE    b0_loc_7413              ; 7420 26f1
        DEC    <tmp54                   ; 7422 0a54
        BNE    b0_loc_740D              ; 7424 26e7
        LDD    #$0006                   ; 7426 cc0006  나머지 점 6개 끔
b0_loc_7429
        STA    <<-$10,X                 ; 7429 a710
        LEAX   <$18,X                   ; 742B 308818
        DECB                            ; 742E 5a
        BNE    b0_loc_7429              ; 742F 26f8
        RTS                             ; 7431 39

* "CONTINUE": 상위 바이트는 스프라이트 코드, 하위 바이트의 b3-2는 하위 타일. 코드 4-9에 알파벳이 순서대로 4글자씩 들어 있다(코드 순서에서 유도).
word_continue
        FDB    $048C,$078C,$0788,$0980,$0684,$0788,$0984,$0584 ; 7432  C O N T I N U E

* "THE END ", 같은 형식.
word_the_end
        FDB    $0980,$0680,$0584,$0480,$0584,$0788,$0580,$0480 ; 7442  T H E 빈칸 E N D 빈칸

* 점 30 개의 오프셋: -$0C (왼쪽으로)와 -$0A (아래로)에 더한다, 8픽셀 격자. 점 0-19 는 숫자 8 모양, 20-29 는 그 왼쪽의 숫자 1.
dot_offsets
        FCB    $00,$00,$00,$08,$00,$10,$00,$18 ; 7452  8의 오른쪽
        FCB    $00,$20,$00,$28,$00,$30,$08,$00 ; 745A  7의 왼쪽 끝, 이어서 가운데 열들
        FCB    $08,$18,$08,$30,$10,$00,$10,$18 ; 7462  점 8은 가운데 가로대의 일부
        FCB    $10,$30,$18,$00,$18,$08,$18,$10 ; 746A  점 13: 8의 왼쪽 시작
        FCB    $18,$18,$18,$20,$18,$28,$18,$30 ; 7472  8의 왼쪽
        FCB    $28,$30,$30,$00,$30,$08,$30,$10 ; 747A  점 20: 1의 밑동
        FCB    $30,$18,$30,$20,$30,$28,$30,$30 ; 7482  1의 세로대
        FCB    $38,$08,$38,$30          ; 748A  1의 꼭대기와 왼쪽 밑동

* 숫자 0-10 마다 점 비트 24 개. 마지막 바이트 = 점 0-7, 첫 바이트 = 점 16-23, b0 = 가장 낮은 점.
digit_patterns
        FCB    $0F,$F6,$FF              ; 748E  0
        FCB    $00,$00,$7F              ; 7491  1
        FCB    $0F,$3F,$CF              ; 7494  2
        FCB    $09,$3F,$FF              ; 7497  3
        FCB    $01,$E9,$7E              ; 749A  4
        FCB    $09,$FF,$F9              ; 749D  5
        FCB    $0F,$FF,$F9              ; 74A0  6
        FCB    $00,$24,$FF              ; 74A3  7
        FCB    $0F,$FF,$FF              ; 74A6  8
        FCB    $09,$FF,$FF              ; 74A9  9
        FCB    $00,$00,$00              ; 74AC  10: 비어 있음

* 게임 단계 6, 하위 단계 2: 아무도 컨티뉴하지 않음, "THE END"를 $FF 프레임 표시한다.
the_end_init
        LDU    #word_the_end            ; 74AF ce7442
        JSR    word_init                ; 74B2 bd7381
        LDA    #$FF                     ; 74B5 86ff  $FF프레임
        STA    <step_timer              ; 74B7 9704
        INC    <sub_step                ; 74B9 0c07
b0_loc_74BB
        RTS                             ; 74BB 39

* 게임 단계 6, 하위 단계 4: 화면 지우기와 $50 프레임을 더 기다린 뒤 게임 단계 7, 이름 입력.
the_end_clear
        TST    <clear_busy              ; 74BC 0d6e
        BNE    b0_loc_74D4              ; 74BE 2614  아직 지우는 중
        LDA    <shadow_k1_ctrl6         ; 74C0 96fc
        ANDA   #$CF                     ; 74C2 84cf  팔레트 뱅크 0
        STA    >K1_CTRL6                ; 74C4 b70006
        STA    <shadow_k1_ctrl6         ; 74C7 97fc
        DEC    >end_wait_timer          ; 74C9 7a1008  $50 프레임, 7285 에서
        BNE    b0_loc_74D4              ; 74CC 2606
        INC    <game_step               ; 74CE 0c05  게임 단계 7
        CLR    <sub_step                ; 74D0 0f07
        CLR    <sub_step2               ; 74D2 0f09
b0_loc_74D4
        RTS                             ; 74D4 39

* 글을 바로 그린다(837D 에서 점프). U = 색 바이트, 문자들(+$30), 끝 $3F; X = 칩 1 텍스트 열의 타일 주소.
text_draw_rom
        LDA    ,U+                      ; 74D5 a6c0  첫 바이트: 색
        STA    <tmp56                   ; 74D7 9756
b0_loc_74D9
        LDB    ,U+                      ; 74D9 e6c0
        CMPB   #$3F                     ; 74DB c13f  끝 표시
        BEQ    b0_loc_74BB              ; 74DD 27dc
        SUBB   #$30                     ; 74DF c030  문자는 ASCII로 저장되어 있고 타일은 "0"에서 시작
        LDA    <tmp56                   ; 74E1 9656
        STA    >-$400,X                 ; 74E3 a789fc00  색 RAM은 타일보다 $400 아래
        STB    ,X                       ; 74E7 e784
        LEAX   <-$20,X                  ; 74E9 3088e0  다음 문자: 한 행 위 = 모니터에서 오른쪽
        CMPX   #$2400                   ; 74EC 8c2400  주소를 타일 RAM 안에 둔다
        BCC    b0_loc_74F5              ; 74EF 2404
        LEAX   >$0400,X                 ; 74F1 30890400  필요한 적 없음: 데모의 두 문자열은 범위 안에 있음
b0_loc_74F5
        BRA    b0_loc_74D9              ; 74F5 20e2
