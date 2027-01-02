* screen_tasks.asm - $6FE8 부터

* ---- task_clear_screen: 작업 0. 놀이 화면(세로 32칸 x 가로 28칸)을 빈칸으로 채우고 점수 머리글을 다시 쓴다 (B = 색)
* 한 글자 열을 지울 때마다 인터럽트를 기다리므로 28프레임에 걸쳐 왼쪽에서 오른쪽으로 지워진다.
task_clear_screen
        LDX    #vram_visible            ; 6FE8 8e3c40   화면 왼쪽 끝 글자 열 ($3C40부터가 보이는 영역)
        LDA    #$1C                     ; 6FEB 861c     가로 28글자
        STA    <draw_cnt2               ; 6FED 976d
clear_column
        LDA    #$20                     ; 6FEF 8620     한 열은 세로 32칸
        STA    <draw_cnt1               ; 6FF1 976c
        LDA    #$10                     ; 6FF3 8610     빈칸 타일
clear_cell
        STB    >-$400,X                 ; 6FF5 e789fc00 색 RAM = VRAM - $400
        STA    ,X+                      ; 6FF9 a780     빈칸을 쓰고 위 칸으로
        DEC    <draw_cnt1               ; 6FFB 0a6c
        BNE    clear_cell               ; 6FFD 26f6     32칸 되풀이
        CWAI   #$EF                     ; 6FFF 3cef     인터럽트를 허용하고 다음 IRQ까지 쉰다
        DEC    <draw_cnt2               ; 7001 0a6d     다음 글자 열
        BNE    clear_column             ; 7003 26ea     28열을 다 지울 때까지
        LDA    <game_active             ; 7005 9620     게임 중이면 점수 머리글을 쓴다
        BNE    clear_draw_header        ; 7007 260a
        LDA    <attract_state           ; 7009 9605     대기 화면의 종류에 따라
        CMPA   #$01                     ; 700B 8101     1번(제목 화면)과
        BEQ    clear_done               ; 700D 2759
        CMPA   #$04                     ; 700F 8104     4번(순위 화면)에는 머리글이 없다
        BEQ    clear_done               ; 7011 2755
clear_draw_header
        LDB    #$C0                     ; 7013 c6c0     머리글 색
        LDY    #score_labels            ; 7015 108ed1f5 "1P", "HI", "2P" 글자가 이어져 있는 데이터
        LDX    #vram_label_1p           ; 7019 8e3c5f   맨 윗줄 왼쪽
        BSR    print_y_string           ; 701C 8d4d     "1P"
        LDB    #$C0                     ; 701E c6c0
        LDU    #score                   ; 7020 ce297c   1P 차례이면 현재 블록이 1P 점수
        TST    <cur_player              ; 7023 0d1e     지금 2P 차례이면
        BEQ    clear_draw_score1        ; 7025 2703
        LDU    #other_score             ; 7027 ce2acc   1P 점수는 다른 쪽 블록에 있다
clear_draw_score1
        LDX    #scr_score1              ; 702A 8e3c9f   1P 글자 오른쪽
        JSR    print_score6             ; 702D bd7148   1P 점수
        LDB    #$C0                     ; 7030 c6c0
        LDX    #scr_hi_label            ; 7032 8e3d9f   가운데
        BSR    print_y_string           ; 7035 8d34     "HI"
        LDB    #$C0                     ; 7037 c6c0
        LDU    #hiscore                 ; 7039 ce29f0   최고 점수
        LDX    #scr_hiscore             ; 703C 8e3ddf
        JSR    print_score6             ; 703F bd7148   숫자로 표시
        TST    <game_active             ; 7042 0d20     게임 중이면
        BEQ    clear_check_2p           ; 7044 2704
        LDA    <two_players             ; 7046 961f     1인용/2인용 여부를 기억해 둔다
        STA    <show_2p_score           ; 7048 976b     게임이 끝난 뒤의 대기 화면에서도 쓴다
clear_check_2p
        TST    <show_2p_score           ; 704A 0d6b     2인용이 아니면 2P 점수를 쓰지 않는다
        BEQ    clear_done               ; 704C 271a
        LDB    #$C0                     ; 704E c6c0
        LDX    #vram_label_2p           ; 7050 8e3edf   오른쪽
        JSR    print_y_string           ; 7053 bd706b   "2P"
        LDB    #$C0                     ; 7056 c6c0
        LDU    #score                   ; 7058 ce297c   2P 차례이면 현재 블록이 2P 점수
        TST    <cur_player              ; 705B 0d1e     지금 1P 차례이면
        BNE    clear_draw_score2        ; 705D 2603
        LDU    #other_score             ; 705F ce2acc   2P 점수는 다른 쪽 블록에 있다
clear_draw_score2
        LDX    #scr_score2              ; 7062 8e3f1f   2P 글자 오른쪽
        JSR    print_score6             ; 7065 bd7148   2P 점수
clear_done
        CLR    <task_busy               ; 7068 0f6a     기다리던 IRQ 쪽에 끝났음을 알린다
        RTS                             ; 706A 39

* ---- print_y_string: Y의 글자열을 X부터 오른쪽으로 쓴다 (B = 색, $3F에서 끝, Y는 다음 글자열을 가리키게 된다)
print_y_string
        LDA    ,Y+                      ; 706B a6a0     글자 하나
        CMPA   #$3F                     ; 706D 813f     '?' = 끝 표시
        BEQ    print_y_done             ; 706F 270d
        SUBA   #$30                     ; 7071 8030     글자 코드 - $30 = 타일 번호
        STA    ,X                       ; 7073 a784     타일
        STB    >-$400,X                 ; 7075 e789fc00 색
        LEAX   <$20,X                   ; 7079 308820   $20 뒤가 오른쪽 칸
        BRA    print_y_string           ; 707C 20ed
print_y_done
        RTS                             ; 707E 39

* ---- task_print_msg: 작업 1. 메시지 표($D1FE)의 B번을 text_color 색으로 쓴다
* B의 비트 7이 서 있으면 같은 자리를 빈칸으로 지운다($85 = 5번 지우기, 깜빡임에 사용).
* 비트 6이 서 있으면 위치와 포인터만 저장하고 끝난다(이 기능을 쓰는 곳은 찾지 못함).
* 글자 0은 그 칸을 건드리지 않고 건너뛰고, $2F는 새 화면 위치, $3F는 끝이다.
task_print_msg
        LSLB                            ; 707F 58       번호 x 2, 비트 7은 캐리로
        BCS    msg_erase                ; 7080 2526     비트 7: 지우기
        BMI    msg_save_only            ; 7082 2b47     원래의 비트 6: 저장만
        ANDB   #$7F                     ; 7084 c47f     이미 0이므로 바뀌는 것은 없다
        LDX    #plain_msg_table         ; 7086 8ed1fe   메시지 포인터 표
        LDU    B,X                      ; 7089 ee85     이 메시지의 시작
        LDA    <text_color              ; 708B 9660     작업 2로 정해 둔 색
msg_new_pos
        LDX    ,U++                     ; 708D aec1     화면 위치
msg_next_char
        LDB    ,U+                      ; 708F e6c0     글자 하나
        BEQ    msg_advance              ; 7091 2710     0 = 건너뛰기
        CMPB   #$3F                     ; 7093 c13f     '?' = 끝
        BEQ    msg_done                 ; 7095 2733
        CMPB   #$2F                     ; 7097 c12f     '/' = 새 화면 위치
        BEQ    msg_new_pos              ; 7099 27f2
        SUBB   #$30                     ; 709B c030     글자 코드 - $30 = 타일 번호
        STA    >-$400,X                 ; 709D a789fc00 색
        STB    ,X                       ; 70A1 e784     타일
msg_advance
        LEAX   <$20,X                   ; 70A3 308820   오른쪽 칸으로
        BRA    msg_next_char            ; 70A6 20e7
msg_erase
        LDX    #plain_msg_table         ; 70A8 8ed1fe   지울 메시지도 같은 표에서 찾는다
        LDU    B,X                      ; 70AB ee85
        LDA    <text_color              ; 70AD 9660     색은 쓸 때와 같게 넣는다
msg_erase_pos
        LDX    ,U++                     ; 70AF aec1     화면 위치
msg_erase_char
        LDB    ,U+                      ; 70B1 e6c0     글자 수를 세기 위해서만 읽는다
        BEQ    msg_erase_adv            ; 70B3 2710
        CMPB   #$3F                     ; 70B5 c13f     '?' = 끝
        BEQ    msg_done                 ; 70B7 2711
        CMPB   #$2F                     ; 70B9 c12f     '/' = 새 화면 위치
        BEQ    msg_erase_pos            ; 70BB 27f2
        LDB    #$10                     ; 70BD c610     빈칸 타일
        STB    ,X                       ; 70BF e784     글자 대신 빈칸
        STA    >-$400,X                 ; 70C1 a789fc00 색
msg_erase_adv
        LEAX   <$20,X                   ; 70C5 308820   오른쪽 칸으로
        BRA    msg_erase_char           ; 70C8 20e7
msg_done
        RTS                             ; 70CA 39
msg_save_only
        LDA    #$01                     ; 70CB 8601     저장했다는 표시
        STA    <msg_save_flag           ; 70CD 9769
        LDX    #plain_msg_table         ; 70CF 8ed1fe   같은 메시지 표
        ANDB   #$7F                     ; 70D2 c47f     비트 7을 떼어 색인으로
        LDU    B,X                      ; 70D4 ee85     메시지의 시작
        LDX    ,U++                     ; 70D6 aec1     첫 화면 위치
        STX    <msg_save_vram           ; 70D8 9f66     위치를 저장
        STU    <msg_save_ptr            ; 70DA df64     글자 포인터를 저장
        RTS                             ; 70DC 39

* ---- task_set_color: 작업 2. 메시지 색을 정한다 (B = 색 속성)
task_set_color
        STB    <text_color              ; 70DD d760     이후의 작업 1이 쓰는 색
        RTS                             ; 70DF 39

* ---- task_set_num_color: 작업 3. 숫자 색을 정한다 (B = 색 속성)
task_set_num_color
        STB    <num_color               ; 70E0 d761     이후의 숫자 출력이 쓰는 색
        RTS                             ; 70E2 39

* ---- task_add_score: 작업 4. 점수표의 B번 값을 현재 플레이어 점수에 더하고 최고 점수를 갱신한다
* 표의 포인터는 4바이트 BCD 값의 끝 바로 뒤를 가리키고, 낮은 자리부터 거꾸로 더한다.
task_add_score
        LDA    <game_active             ; 70E3 9620     데모에서는
        BEQ    score_no_add             ; 70E5 2760     점수를 올리지 않는다
        LSLB                            ; 70E7 58       포인터 표 색인
        LDY    #score_ptrs              ; 70E8 108ed33f 점수값 포인터 표
        LDX    #score_end               ; 70EC 8e2980   점수 끝 바로 뒤에서 시작
        LDY    B,Y                      ; 70EF 10aea5   더할 값의 끝 바로 뒤
        LDA    ,-X                      ; 70F2 a682     일과 십의 자리
        ADDA   ,-Y                      ; 70F4 aba2     캐리 없이 더한다
        DAA                             ; 70F6 19       십진 보정
        STA    ,X                       ; 70F7 a784     고친 값을 되쓴다
        LDA    ,-X                      ; 70F9 a682     백과 천의 자리
        ADCA   ,-Y                      ; 70FB a9a2     아래 자리에서 올라온 것까지
        DAA                             ; 70FD 19
        STA    ,X                       ; 70FE a784
        LDA    ,-X                      ; 7100 a682     만과 십만의 자리
        ADCA   ,-Y                      ; 7102 a9a2     올림 포함
        DAA                             ; 7104 19
        STA    ,X                       ; 7105 a784
        LDA    ,-X                      ; 7107 a682     백만과 천만의 자리
        ADCA   ,-Y                      ; 7109 a9a2     올림 포함
        DAA                             ; 710B 19
        STA    ,X                       ; 710C a784
        LDD    ,X                       ; 710E ec84     새 점수의 높은 네 자리
        CMPD   <hiscore                 ; 7110 1093f0   최고 점수의 높은 네 자리와 비교
        BHI    score_new_high           ; 7113 2209     크면 갱신
        BCS    score_draw_mine          ; 7115 251c     작으면 그대로
        LDD    <<2,X                    ; 7117 ec02     같으면 낮은 네 자리를
        CMPD   <hiscore_lo              ; 7119 1093f2   견준다
        BCS    score_draw_mine          ; 711C 2515     작으면 그대로
score_new_high
        LDU    #hiscore                 ; 711E ce29f0   최고 점수 자리
        LDD    ,X                       ; 7121 ec84     네 바이트를 옮긴다
        STD    ,U                       ; 7123 edc4
        LDD    <<2,X                    ; 7125 ec02
        STD    <<2,U                    ; 7127 ed42
        LDB    #$C0                     ; 7129 c6c0     표시 색
        LDU    #hiscore                 ; 712B ce29f0
        LDX    #scr_hiscore             ; 712E 8e3ddf
        BSR    print_score6             ; 7131 8d15     바뀐 최고 점수를 바로 표시
score_draw_mine
        LDX    #scr_score1              ; 7133 8e3c9f   1P 점수 자리
        LDU    #score                   ; 7136 ce297c   현재 플레이어 점수
        LDB    #$C0                     ; 7139 c6c0
        TST    <cur_player              ; 713B 0d1e     2P 차례이면
        BEQ    score_draw_go            ; 713D 2705
        LDX    #scr_score2              ; 713F 8e3f1f   2P 점수 자리
        LDB    #$C0                     ; 7142 c6c0
score_draw_go
        JMP    print_score6             ; 7144 7e7148
score_no_add
        RTS                             ; 7147 39

* ---- print_score6: U의 BCD 4바이트를 X부터 여섯 자리로 쓴다 (B = 색, 앞의 0은 빈칸)
* 100만 이상이면 위 두 자리는 표시하지 않고 아래 여섯 자리를 0까지 모두 쓴다.
print_score6
        TST    ,U                       ; 7148 6dc4     백만 자리 이상이 있나?
        BNE    put_d5                   ; 714A 2669     있으면 앞의 0을 지우지 않는다
        BRA    blank_from_d5            ; 714C 2019     십만 자리부터 0을 빈칸으로

* ---- print_score8: U의 BCD 4바이트를 X부터 여덟 자리로 쓴다 (B = 색, 앞의 0은 빈칸, 마지막 자리는 항상 표시)
* 앞쪽 절반은 0을 빈칸으로 바꾸는 길, 뒤쪽 절반(put_d7부터)은 0이 아닌 숫자가 나온 뒤의 길이다.
print_score8
        LDA    ,U                       ; 714E a6c4     천만 자리
        LSRA                            ; 7150 44       윗자리 네 비트를 꺼낸다
        LSRA                            ; 7151 44
        LSRA                            ; 7152 44
        LSRA                            ; 7153 44
        ANDA   #$0F                     ; 7154 840f
        BNE    put_d7                   ; 7156 264d     0이 아니면 여기서부터 모두 쓴다
        LDA    #$10                     ; 7158 8610     앞의 0은 빈칸
        LBSR   put_tile                 ; 715A 170086
        LDA    ,U                       ; 715D a6c4     백만 자리
        ANDA   #$0F                     ; 715F 840f
        BNE    put_d6                   ; 7161 264c     0이 아니면 나머지를 모두 쓴다
        LDA    #$10                     ; 7163 8610     빈칸
        BSR    put_tile                 ; 7165 8d7c
blank_from_d5
        LDA    <<1,U                    ; 7167 a641     십만 자리
        LSRA                            ; 7169 44       윗자리
        LSRA                            ; 716A 44
        LSRA                            ; 716B 44
        LSRA                            ; 716C 44
        ANDA   #$0F                     ; 716D 840f
        BNE    put_d5                   ; 716F 2644     0이 아니면 나머지를 모두 쓴다
        LDA    #$10                     ; 7171 8610     빈칸
        BSR    put_tile                 ; 7173 8d6e
        LDA    <<1,U                    ; 7175 a641     만 자리
        ANDA   #$0F                     ; 7177 840f
        BNE    put_d4                   ; 7179 2644     0이 아니면 나머지를 모두 쓴다
        LDA    #$10                     ; 717B 8610     빈칸
        BSR    put_tile                 ; 717D 8d64
        LDA    <<2,U                    ; 717F a642     천 자리
        LSRA                            ; 7181 44       윗자리
        LSRA                            ; 7182 44
        LSRA                            ; 7183 44
        LSRA                            ; 7184 44
        ANDA   #$0F                     ; 7185 840f
        BNE    put_d3                   ; 7187 263c     0이 아니면 나머지를 모두 쓴다
        LDA    #$10                     ; 7189 8610     빈칸
        BSR    put_tile                 ; 718B 8d56
        LDA    <<2,U                    ; 718D a642     백 자리
        ANDA   #$0F                     ; 718F 840f
        BNE    put_d2                   ; 7191 263c     0이 아니면 나머지를 모두 쓴다
        LDA    #$10                     ; 7193 8610     빈칸
        BSR    put_tile                 ; 7195 8d4c
        LDA    <<3,U                    ; 7197 a643     십 자리
        LSRA                            ; 7199 44       윗자리
        LSRA                            ; 719A 44
        LSRA                            ; 719B 44
        LSRA                            ; 719C 44
        ANDA   #$0F                     ; 719D 840f
        BNE    put_d1                   ; 719F 2634     0이 아니면 나머지를 모두 쓴다
        LDA    #$10                     ; 71A1 8610     십 자리도 0이면 빈칸을 쓰고 일 자리로
        BRA    put_d1_d0                ; 71A3 2038
put_d7  LDA    ,U                       ; 71A5 a6c4     천만 자리
        LSRA                            ; 71A7 44       윗자리
        LSRA                            ; 71A8 44
        LSRA                            ; 71A9 44
        LSRA                            ; 71AA 44
        ANDA   #$0F                     ; 71AB 840f
        BSR    put_tile                 ; 71AD 8d34     0도 숫자로 쓴다
put_d6  LDA    ,U                       ; 71AF a6c4     백만 자리
        ANDA   #$0F                     ; 71B1 840f
        BSR    put_tile                 ; 71B3 8d2e     숫자로 쓴다
put_d5  LDA    <<1,U                    ; 71B5 a641     십만 자리
        LSRA                            ; 71B7 44       윗자리
        LSRA                            ; 71B8 44
        LSRA                            ; 71B9 44
        LSRA                            ; 71BA 44
        ANDA   #$0F                     ; 71BB 840f
        BSR    put_tile                 ; 71BD 8d24     숫자로 쓴다
put_d4  LDA    <<1,U                    ; 71BF a641     만 자리
        ANDA   #$0F                     ; 71C1 840f
        BSR    put_tile                 ; 71C3 8d1e     숫자로 쓴다
put_d3  LDA    <<2,U                    ; 71C5 a642     천 자리
        LSRA                            ; 71C7 44       윗자리
        LSRA                            ; 71C8 44
        LSRA                            ; 71C9 44
        LSRA                            ; 71CA 44
        ANDA   #$0F                     ; 71CB 840f
        BSR    put_tile                 ; 71CD 8d14     숫자로 쓴다
put_d2  LDA    <<2,U                    ; 71CF a642     백 자리
        ANDA   #$0F                     ; 71D1 840f
        BSR    put_tile                 ; 71D3 8d0e     숫자로 쓴다
put_d1  LDA    <<3,U                    ; 71D5 a643     십 자리
        LSRA                            ; 71D7 44       윗자리
        LSRA                            ; 71D8 44
        LSRA                            ; 71D9 44
        LSRA                            ; 71DA 44
        ANDA   #$0F                     ; 71DB 840f
put_d1_d0
        BSR    put_tile                 ; 71DD 8d04     십 자리를 쓰고
        LDA    <<3,U                    ; 71DF a643     일 자리는 0이어도 쓴다
        ANDA   #$0F                     ; 71E1 840f     이어지는 put_tile이 마지막 자리를 쓴다

* ---- put_tile: 타일 A와 색 B를 X에 쓰고 오른쪽 칸으로 옮긴다
put_tile
        STB    >-$400,X                 ; 71E3 e789fc00 색 RAM
        STA    ,X                       ; 71E7 a784     숫자 타일 번호 = 숫자 값
        LEAX   <$20,X                   ; 71E9 308820   오른쪽 칸
        RTS                             ; 71EC 39

* ---- task_clear_score: 작업 5. 점수를 0으로 지운다 (B = 0 모두, 1 1P, 2 2P, 3 최고 점수)
task_clear_score
        LSLB                            ; 71ED 58       루틴 표 색인
        LDY    #clear_score_tbl         ; 71EE 108ed383 B별 루틴 표
        JMP    [B,Y]                    ; 71F2 6eb5     고른 루틴으로

* ---- clear_score_1p: 1P 점수를 지운다
clear_score_1p
        LDX    #score                   ; 71F4 8e297c   1P 차례이면 현재 블록
        TST    <cur_player              ; 71F7 0d1e     2P 차례이면
        BEQ    clear_1p_go              ; 71F9 2703
        LDX    #other_score             ; 71FB 8e2acc   1P 점수는 다른 쪽 블록
clear_1p_go
        BRA    clear_4_bytes            ; 71FE 2017

* ---- clear_score_2p: 2P 점수를 지운다
clear_score_2p
        LDX    #other_score             ; 7200 8e2acc   1P 차례이면 2P 점수는 다른 쪽 블록
        TST    <cur_player              ; 7203 0d1e     2P 차례이면
        BEQ    clear_2p_go              ; 7205 2703
        LDX    #score                   ; 7207 8e297c   현재 블록
clear_2p_go
        BRA    clear_4_bytes            ; 720A 200b

* ---- clear_hiscore: 최고 점수를 지운다
clear_hiscore
        LDX    #hiscore                 ; 720C 8e29f0
        BRA    clear_4_bytes            ; 720F 2006

* ---- clear_all_scores: 1P, 2P, 최고 점수를 모두 지운다
clear_all_scores
        BSR    clear_score_1p           ; 7211 8de1     1P
        BSR    clear_score_2p           ; 7213 8deb     2P
        BRA    clear_hiscore            ; 7215 20f5     최고 점수
clear_4_bytes
        CLR    ,X+                      ; 7217 6f80     BCD 4바이트를 0으로
        CLR    ,X+                      ; 7219 6f80
        CLR    ,X+                      ; 721B 6f80
        CLR    ,X                       ; 721D 6f84
        RTS                             ; 721F 39

* ---- task_show_score: 작업 6. 점수를 여덟 자리로 표시한다 (B = 0 모두, 1 1P, 2 2P, 3 이상 최고 점수)
* 색은 작업 3으로 정한 num_color를 쓴다.
task_show_score
        TSTB                            ; 7220 5d
        BEQ    show_all_scores          ; 7221 2708     0: 1P, 2P, 최고 점수 차례로
        CMPB   #$02                     ; 7223 c102
        BCS    show_score_1p            ; 7225 2532     1: 1P만
        BEQ    show_score_2p            ; 7227 2743     2: 2P만
        BRA    show_hiscore             ; 7229 2022     나머지: 최고 점수만
show_all_scores
        LDU    #score                   ; 722B ce297c   1P 점수가 있는 블록을 고른다
        TST    <cur_player              ; 722E 0d1e     2P 차례이면
        BEQ    show_all_1p              ; 7230 2703
        LDU    #other_score             ; 7232 ce2acc   다른 쪽 블록
show_all_1p
        LDX    #scr_score1              ; 7235 8e3c9f   1P 자리
        LDB    <num_color               ; 7238 d661
        LBSR   print_score8             ; 723A 17ff11   1P 점수
        LDU    #score                   ; 723D ce297c   2P 점수가 있는 블록을 고른다
        TST    <cur_player              ; 7240 0d1e     1P 차례이면
        BNE    show_all_2p              ; 7242 2603
        LDU    #other_score             ; 7244 ce2acc   다른 쪽 블록
show_all_2p
        LDX    #scr_score2              ; 7247 8e3f1f   2P 자리
        LBSR   print_score8             ; 724A 17ff01   2P 점수
show_hiscore
        LDU    #hiscore                 ; 724D ce29f0   최고 점수
        LDX    #scr_hiscore             ; 7250 8e3ddf   가운데 자리
        LDB    <num_color               ; 7253 d661
        JSR    print_score8             ; 7255 bd714e   여덟 자리로
        RTS                             ; 7258 39
show_score_1p
        LDU    #score                   ; 7259 ce297c   1P 점수가 있는 블록
        TST    <cur_player              ; 725C 0d1e     2P 차례이면
        BEQ    show_1p_go               ; 725E 2703
        LDU    #other_score             ; 7260 ce2acc   다른 쪽 블록
show_1p_go
        LDX    #scr_score1              ; 7263 8e3c9f   1P 자리
        LDB    <num_color               ; 7266 d661
        JSR    print_score8             ; 7268 bd714e   여덟 자리로
        RTS                             ; 726B 39
show_score_2p
        LDU    #score                   ; 726C ce297c   2P 점수가 있는 블록
        TST    <cur_player              ; 726F 0d1e     1P 차례이면
        BNE    show_2p_go               ; 7271 2603
        LDU    #other_score             ; 7273 ce2acc   다른 쪽 블록
show_2p_go
        LDX    #scr_score2              ; 7276 8e3f1f   2P 자리
        LDB    <num_color               ; 7279 d661
        JSR    print_score8             ; 727B bd714e   여덟 자리로
        RTS                             ; 727E 39

* ---- bin_to_digits: 16비트 D를 십진수로 바꿔 숫자 6개를 스택에 남기고 돌아간다
* 일반적인 호출과 다르다: 복귀 주소 자리까지 숫자로 덮어쓰고 JMP ,Y로 돌아가므로,
* 호출한 쪽이 S에서 6바이트(높은 자리부터)를 꺼내 써야 한다.
bin_to_digits
        PSHS   B,A                      ; 727F 3406     바꿀 값: 6,S와 7,S
        CLRA                            ; 7281 4f       합계를 0으로
        CLRB                            ; 7282 5f
        LEAS   <<-6,S                   ; 7283 327a     작업 공간: ,S = 비트 번호, 1-3,S = BCD 합계
        STD    ,S                       ; 7285 ede4     비트 번호와 합계 높은 자리
        STD    <<2,S                    ; 7287 ed62     합계 나머지
bin_bit_loop
        LSR    <<6,S                    ; 7289 6466     낮은 비트부터 하나씩 꺼낸다
        ROR    <<7,S                    ; 728B 6667
        BCC    bin_next_bit             ; 728D 2402     0인 비트는 건너뛴다
        BSR    add_bit_value            ; 728F 8d26     1이면 그 비트의 십진 값을 더한다
bin_next_bit
        INC    ,S                       ; 7291 6ce4     다음 비트
        LDB    ,S                       ; 7293 e6e4
        CMPB   #$0F                     ; 7295 c10f     비트 15까지
        BLS    bin_bit_loop             ; 7297 23f0
        LEAS   <<1,S                    ; 7299 3261     비트 번호를 버리면 S가 BCD 합계 3바이트를 가리킨다
        LDY    <<7,S                    ; 729B 10ae67   복귀 주소를 덮어쓰기 전에 꺼내 둔다
        LEAU   <<3,S                    ; 729E 3363     합계 바로 뒤에 숫자 6개를 쓴다
        LDB    #$03                     ; 72A0 c603     BCD 3바이트
bin_split
        LDA    ,S                       ; 72A2 a6e4     높은 자리
        LSRA                            ; 72A4 44
        LSRA                            ; 72A5 44
        LSRA                            ; 72A6 44
        LSRA                            ; 72A7 44
        ANDA   #$0F                     ; 72A8 840f     네 비트만
        STA    ,U+                      ; 72AA a7c0     숫자 하나
        LDA    ,S+                      ; 72AC a6e0     낮은 자리. 읽은 합계는 스택에서 버린다
        ANDA   #$0F                     ; 72AE 840f
        STA    ,U+                      ; 72B0 a7c0     숫자 하나
        DECB                            ; 72B2 5a
        BNE    bin_split                ; 72B3 26ed     S는 이제 숫자 6개의 처음
        JMP    ,Y                       ; 72B5 6ea4     저장해 둔 복귀 주소로 돌아간다

* ---- add_bit_value: 비트 번호에 해당하는 2의 거듭제곱(BCD 3바이트)을 합계에 더한다
add_bit_value
        LEAU   <<6,S                    ; 72B7 3366     합계의 끝 바로 뒤 (복귀 주소 2바이트만큼 밀림)
        LDB    <<2,S                    ; 72B9 e662     비트 번호
        LSLB                            ; 72BB 58       x 3 = 표 안의 위치
        ADDB   <<2,S                    ; 72BC eb62
        LEAY   >pow2_bcd,PCR            ; 72BE 318d60c9 2의 거듭제곱 표
        LEAY   B,Y                      ; 72C2 31a5
        LEAY   <<3,Y                    ; 72C4 3123     항목의 끝 바로 뒤
        LDB    #$03                     ; 72C6 c603     3바이트
        CLRA                            ; 72C8 4f       캐리도 0이 된다
add_bit_byte
        LDA    ,-Y                      ; 72C9 a6a2     낮은 자리부터
        ADCA   ,-U                      ; 72CB a9c2     합계에 더하고
        DAA                             ; 72CD 19       십진 보정
        STA    ,U                       ; 72CE a7c4
        DECB                            ; 72D0 5a
        BNE    add_bit_byte             ; 72D1 26f6     세 바이트 모두
        RTS                             ; 72D3 39

* ---- print_number: D의 값을 X부터 왼쪽 맞춤으로 쓴다 (색 = num_color, 여섯 칸을 먼저 비운다)
print_number
        JSR    bin_to_digits            ; 72D4 bd727f   숫자 6개가 스택에 남는다
        LDB    #$10                     ; 72D7 c610     빈칸 타일
        STB    ,X                       ; 72D9 e784     여섯 칸을 비운다
        STB    <$20,X                   ; 72DB e78820
        STB    <$40,X                   ; 72DE e78840   셋째 칸
        STB    <$60,X                   ; 72E1 e78860
        STB    >$80,X                   ; 72E4 e7890080 다섯째 칸
        STB    >$A0,X                   ; 72E8 e78900a0
        LDA    <num_color               ; 72EC 9661     작업 3으로 정한 색
        STA    >-$400,X                 ; 72EE a789fc00 여섯 칸을 칠한다
        STA    >-$3E0,X                 ; 72F2 a789fc20
        STA    >-$3C0,X                 ; 72F6 a789fc40 셋째 칸
        STA    >-$3A0,X                 ; 72FA a789fc60
        STA    >-$380,X                 ; 72FE a789fc80 다섯째 칸
        STA    >-$360,X                 ; 7302 a789fca0
        LDB    #$06                     ; 7306 c606     숫자 6개
num_skip_zero
        LDA    ,S                       ; 7308 a6e4     앞에 오는 0은
        BNE    num_put_digit            ; 730A 2608
        LEAS   <<1,S                    ; 730C 3261     버린다
        DECB                            ; 730E 5a
        BNE    num_skip_zero            ; 730F 26f7     0이 아닌 숫자가 나올 때까지
        STA    ,X                       ; 7311 a784     모두 0이면 0 하나만 쓴다
        RTS                             ; 7313 39
num_put_digit
        LDA    ,S+                      ; 7314 a6e0     남은 숫자는 0도 쓴다
        STA    ,X                       ; 7316 a784
        LEAX   <$20,X                   ; 7318 308820   오른쪽 칸
        DECB                            ; 731B 5a
        BNE    num_put_digit            ; 731C 26f6     여섯 번째 숫자까지
        RTS                             ; 731E 39

* ---- task_print_color_msg: 색이 든 메시지 표($D3BB)의 B번을 쓴다. 작업 $0A, $0C, $0D, $0F의 루틴들이 부른다
* 화면 위치 뒤에 그 줄의 색이 1바이트 들어 있다. 비트 7이 서 있으면 빈칸으로 지운다.
task_print_color_msg
        LDX    #color_msg_table         ; 731F 8ed3bb   색이 든 메시지 표
        LSLB                            ; 7322 58       번호 x 2, 비트 7은 캐리로
        BCS    cmsg_erase               ; 7323 2520     비트 7: 지우기
        LDU    B,X                      ; 7325 ee85     메시지의 시작
cmsg_new_pos
        LDX    ,U++                     ; 7327 aec1     화면 위치
        LDB    ,U+                      ; 7329 e6c0     이 줄의 색
cmsg_next_char
        LDA    ,U+                      ; 732B a6c0     글자 하나
        BEQ    cmsg_advance             ; 732D 2710     0 = 건너뛰기
        CMPA   #$3F                     ; 732F 813f     '?' = 끝
        BEQ    cmsg_done                ; 7331 2711
        CMPA   #$2F                     ; 7333 812f     '/' = 새 위치와 색
        BEQ    cmsg_new_pos             ; 7335 27f0
        SUBA   #$30                     ; 7337 8030     글자 코드 - $30 = 타일 번호
        STA    ,X                       ; 7339 a784     타일
        STB    >-$400,X                 ; 733B e789fc00 색
cmsg_advance
        LEAX   <$20,X                   ; 733F 308820   오른쪽 칸
        BRA    cmsg_next_char           ; 7342 20e7
cmsg_done
        RTS                             ; 7344 39
cmsg_erase
        LDU    B,X                      ; 7345 ee85     지울 메시지
cmsg_erase_pos
        LDX    ,U++                     ; 7347 aec1     화면 위치
        LDB    ,U+                      ; 7349 e6c0     색
cmsg_erase_char
        LDA    ,U+                      ; 734B a6c0     글자 수를 세기 위해서만 읽는다
        BEQ    cmsg_erase_adv           ; 734D 2710
        CMPA   #$3F                     ; 734F 813f     '?' = 끝
        BEQ    cmsg_done                ; 7351 27f1
        CMPA   #$2F                     ; 7353 812f     '/' = 새 위치와 색
        BEQ    cmsg_erase_pos           ; 7355 27f0
        LDA    #$10                     ; 7357 8610     빈칸 타일
        STA    ,X                       ; 7359 a784
        STB    >-$400,X                 ; 735B e789fc00 색
cmsg_erase_adv
        LEAX   <$20,X                   ; 735F 308820   오른쪽 칸
        BRA    cmsg_erase_char          ; 7362 20e7

* ---- task_draw_room: 작업 8. 현재 방(stage)의 배경 전체를 VRAM과 색 RAM에 그린다 (B는 쓰지 않음)
* stage: 0 교실, 1 복도 1, 2 댄스 교실, 3 복도 2, 4 사물함실, 5 식당, 6 정원 (이름은 $D3BB 표의 메시지에서 확인).
* 복도(1, 3)는 화면 전체를 그대로, 나머지는 왼쪽 절반만 저장하고 오른쪽은 뒤집어 그린다. 데이터 형식은 room_frame 앞의 설명 참고.
task_draw_room
        LDA    <stage                   ; 7364 9671     복도인가?
        CMPA   #$01                     ; 7366 8101     복도 1
        LBEQ   draw_hallway             ; 7368 102701c2 화면 전체를 그리는 길로
        CMPA   #$03                     ; 736C 8103     복도 2
        LBEQ   draw_hallway             ; 736E 102701bc
        BRA    draw_mirror_room         ; 7372 202a     나머지는 대칭으로 그리는 방

* ---- draw_status_box: 화면 위쪽 가운데에 가로 11칸 x 세로 3칸의 상자 테두리를 그린다 (타일 $B5, 색 $D0)
* 안쪽 한 줄은 얻은 하트가 편지 글자로 바뀌어 채워지는 칸으로 보인다($8DA6 참고).
draw_status_box
        LDU    #scr_box_top             ; 7374 ce3d7e   윗줄 왼쪽 끝
        LDD    #$B5D0                   ; 7377 ccb5d0   테두리 타일 $B5, 색 $D0 (스프라이트보다 앞)
        STA    <<-1,U                   ; 737A a75f     왼쪽 옆면 한 칸
        STA    scr_box_right            ; 737C b73ebd   오른쪽 옆면 한 칸
        STB    col_box_left             ; 737F f7397d   왼쪽 색
        STB    col_box_right            ; 7382 f73abd   오른쪽 색
        BSR    draw_box_row             ; 7385 8d03     윗줄 11칸
        LDU    #scr_box_bottom          ; 7387 ce3d7c   아랫줄. 이어지는 루틴이 그린다

* ---- draw_box_row: U부터 오른쪽으로 테두리 타일 11칸을 그린다 (B = 색)
draw_box_row
        LDA    #$0B                     ; 738A 860b     가로 11칸
        STA    <draw_cnt1               ; 738C 976c
        LDA    #$B5                     ; 738E 86b5     테두리 타일
box_row_cell
        STA    ,U                       ; 7390 a7c4     타일
        STB    >-$400,U                 ; 7392 e7c9fc00 색
        LEAU   <$20,U                   ; 7396 33c820   오른쪽 칸
        DEC    <draw_cnt1               ; 7399 0a6c
        BNE    box_row_cell             ; 739B 26f3
        RTS                             ; 739D 39
draw_mirror_room
        CLR    heart_fly                ; 739E 7f28d1   방마다 새로 시작하는 게임 상태들을 지운다
        CLR    item_taken               ; 73A1 7f28db
        CLR    heart_state              ; 73A4 7f2f30
        CLR    letter_req               ; 73A7 7f28e6
        LDB    #$64                     ; 73AA c664     얻은 하트가 날아갈 첫 글자 칸의 X좌표
        STB    letter_x                 ; 73AC f728cd
        CLR    unused_28CE              ; 73AF 7f28ce   읽는 곳이 없는 변수
        LDU    #garden_frame            ; 73B2 cee3c0   정원의 바깥 틀 데이터
        LDX    #$C040                   ; 73B5 8ec040   색 $C0(왼쪽)/$40(오른쪽): 타일 0-255
        LDA    <stage                   ; 73B8 9671     정원인가?
        CMPA   #$06                     ; 73BA 8106
        BEQ    draw_frame               ; 73BC 2706
        LDU    #room_frame              ; 73BE cee338   정원이 아니면 건물 안의 공통 틀
        LDX    #$E060                   ; 73C1 8ee060   색 $E0/$60: 타일 256-511
draw_frame
        STX    <draw_attr_l             ; 73C4 9f6e     왼쪽과 오른쪽의 색
        LDY    #blk_frame_sides         ; 73C6 108ed4ee 바깥 4열씩
        BSR    draw_block_pair          ; 73CA 8d08
        LDY    #blk_frame_top           ; 73CC 108ed4f6 위쪽 벽의 남은 부분
        BSR    draw_block_pair          ; 73D0 8d02     데이터 포인터 U는 이어진다
        BRA    draw_room_inside         ; 73D2 2036     이어서 방 안쪽을 그린다

* ---- draw_block_pair: U의 타일을 두 자리에 동시에 그린다 (Y = 8바이트 블록 설명)
* 설명: 세로 칸 수, 글자 열 수, 왼쪽 증분, 오른쪽 증분, 왼쪽 시작 VRAM, 오른쪽 시작 VRAM.
* 오른쪽 증분이 음수라서 오른쪽 그림은 화면 끝에서 가운데로 가며 그려져 거울상이 된다(색 비트 7로 타일도 뒤집음).
draw_block_pair
        LDX    #blk_width               ; 73D4 8e29d8   앞의 4바이트를 작업 변수로
        LDA    #$04                     ; 73D7 8604     크기와 증분
blk_load
        LDB    ,Y+                      ; 73D9 e6a0     한 바이트씩 옮긴다
        STB    ,X+                      ; 73DB e780
        DECA                            ; 73DD 4a
        BNE    blk_load                 ; 73DE 26f9
        LDX    ,Y++                     ; 73E0 aea1     왼쪽 시작 위치
        LDY    ,Y                       ; 73E2 10aea4   오른쪽 시작 위치
blk_column
        LDA    <blk_width               ; 73E5 96d8     이 열의 세로 칸 수
        STA    <draw_cnt1               ; 73E7 976c
blk_cell
        LDA    <draw_attr_l             ; 73E9 966e     왼쪽 색
        STA    >-$400,X                 ; 73EB a789fc00 왼쪽 칸에
        LDA    <draw_attr_r             ; 73EF 966f     오른쪽 색
        STA    >-$400,Y                 ; 73F1 a7a9fc00 오른쪽 칸에
        LDB    ,U+                      ; 73F5 e6c0     타일 하나를
        STB    ,X+                      ; 73F7 e780     왼쪽에 쓰고 위 칸으로
        STB    ,Y+                      ; 73F9 e7a0     오른쪽에도 쓴다
        DEC    <draw_cnt1               ; 73FB 0a6c
        BNE    blk_cell                 ; 73FD 26ea     한 열이 끝날 때까지
        LDD    <blk_skip                ; 73FF dcda     다음 열로 가는 증분
        LEAX   A,X                      ; 7401 3086     왼쪽은 오른쪽으로 한 열
        LEAY   B,Y                      ; 7403 31a5     오른쪽은 왼쪽으로 한 열
        DEC    <blk_columns             ; 7405 0ad9
        BNE    blk_column               ; 7407 26dc     열 수만큼
        RTS                             ; 7409 39
draw_room_inside
        LDA    <stage                   ; 740A 9671     정원에는 벽이 없다
        CMPA   #$06                     ; 740C 8106
        BEQ    room_pick_colors         ; 740E 2709     정원이면 건너뛴다
        LDD    #$3736                   ; 7410 cc3736   위쪽 벽 두 칸을 다른 타일로 바꿔 좌우 대칭을 깬다
        STA    scr_wall_fix1            ; 7413 b73ed7   오른쪽 벽의 한 칸
        STB    scr_wall_fix2            ; 7416 f73f17   두 칸 오른쪽
room_pick_colors
        LDU    #room_data_ptrs          ; 7419 ced53e   방별 안쪽 데이터 포인터 표
        LDA    <stage                   ; 741C 9671     교실과
        BEQ    room_high_tiles          ; 741E 2709
        CMPA   #$02                     ; 7420 8102     댄스 교실은 타일 256-511을 쓴다
        BEQ    room_high_tiles          ; 7422 2705
        LDX    #$C040                   ; 7424 8ec040   사물함실, 식당, 정원은 타일 0-255
        BRA    room_draw_blocks         ; 7427 2003
room_high_tiles
        LDX    #$E060                   ; 7429 8ee060   색 $E0/$60: 타일 256-511
room_draw_blocks
        STX    <draw_attr_l             ; 742C 9f6e     왼쪽과 오른쪽의 색
        LDA    <stage                   ; 742E 9671     방 번호로
        LSLA                            ; 7430 48
        LDU    A,U                      ; 7431 eec6     안쪽 데이터를 고른다
        LDY    #blk_inside_sides        ; 7433 108ed4fe 옆쪽 4열씩
        JSR    draw_block_pair          ; 7437 bd73d4
        LDY    #blk_inside_mid          ; 743A 108ed506 가운데 6열씩
        JSR    draw_block_pair          ; 743E bd73d4   두 블록의 데이터는 이어져 있다
        LDA    <stage                   ; 7441 9671     교실인가?
        BNE    room_check_locker        ; 7443 262b
        JSR    draw_status_box          ; 7445 bd7374   위쪽 표시 상자
        LDX    #scr_class_board         ; 7448 8e3db8   앞쪽 벽 가운데의 판
        LDU    #class_board_tiles       ; 744B ced516   그 위에 놓을 그림
        LDA    #$0C                     ; 744E 860c     타일 12개
        STA    <draw_cnt1               ; 7450 976c
board_column
        LDA    #$02                     ; 7452 8602     세로 2칸씩
        STA    <draw_cnt2               ; 7454 976d
board_cell
        LDB    #$C0                     ; 7456 c6c0     타일 0-255, 좌우를 바로 세우는 색 $C0
        STB    >-$400,X                 ; 7458 e789fc00 색
        LDA    ,U+                      ; 745C a6c0     타일
        STA    ,X+                      ; 745E a780
        DEC    <draw_cnt1               ; 7460 0a6c     12개를 다 썼으면 끝
        BEQ    board_done               ; 7462 2709
        DEC    <draw_cnt2               ; 7464 0a6d     이 열의 두 번째 칸
        BNE    board_cell               ; 7466 26ee
        LEAX   <$1E,X                   ; 7468 30881e   오른쪽 열로
        BRA    board_column             ; 746B 20e5
board_done
        CLR    <task_busy               ; 746D 0f6a     방 그리기 완료
        RTS                             ; 746F 39
room_check_locker
        LDA    <stage                   ; 7470 9671     사물함실인가?
        CMPA   #$04                     ; 7472 8104
        LBNE   room_check_diner         ; 7474 10260081
        JSR    draw_status_box          ; 7478 bd7374   위쪽 표시 상자
        LDU    #vram_item4_0            ; 747B ce3cec   왼쪽 물건
        BSR    draw_locker_item         ; 747E 8d0c
        LDU    #vram_item4_2            ; 7480 ce3dea   가운데 물건
        BSR    draw_locker_item         ; 7483 8d07
        LDU    #vram_item4_1            ; 7485 ce3eec   오른쪽 물건
        BSR    draw_locker_item         ; 7488 8d02
        BRA    locker_front_cells       ; 748A 2032     이어서 앞에 보일 칸을 정한다

* ---- draw_locker_item: 사물함실의 2x2 물건을 U에 그린다. 두 번째 방문부터 좌우 대칭인 그림으로 바뀐다
draw_locker_item
        LDX    #locker_item_later       ; 748C 8ed526   두 번째부터 쓰는 타일
        LDY    #locker_color_later      ; 748F 108ed52e 두 번째부터 쓰는 색
        LDA    <visits_stage4           ; 7493 968e     사물함실에 들어온 횟수
        CMPA   #$01                     ; 7495 8101     처음인가?
        BHI    draw_2x2                 ; 7497 2207
        LDX    #locker_item_first       ; 7499 8ed522   처음에 쓰는 타일
        LDY    #locker_color_first      ; 749C 108ed52a 처음에 쓰는 색

* ---- draw_2x2: 타일(X)과 색(Y)을 2x2칸으로 U에 그린다
draw_2x2
        LDA    #$02                     ; 74A0 8602     글자 열 2개
        STA    <draw_cnt1               ; 74A2 976c
d2x2_column
        LDA    #$02                     ; 74A4 8602     한 열은 세로 2칸
        STA    <draw_cnt2               ; 74A6 976d
d2x2_cell
        LDA    ,Y+                      ; 74A8 a6a0     색
        STA    >-$400,U                 ; 74AA a7c9fc00
        LDA    ,X+                      ; 74AE a680     타일
        STA    ,U+                      ; 74B0 a7c0
        DEC    <draw_cnt2               ; 74B2 0a6d
        BNE    d2x2_cell                ; 74B4 26f2
        LEAU   <$1E,U                   ; 74B6 33c81e   오른쪽 열의 아래 칸으로
        DEC    <draw_cnt1               ; 74B9 0a6c
        BNE    d2x2_column              ; 74BB 26e7     두 열 모두
        RTS                             ; 74BD 39
locker_front_cells
        LDU    #col_locker1             ; 74BE ce38c9   스프라이트가 뒤로 숨을 칸들을 정한다
        LDA    #$06                     ; 74C1 8606     가로 6칸
        BSR    set_front_row            ; 74C3 8d27
        LDU    #col_locker2             ; 74C5 ce3a89   오른쪽의 같은 높이
        LDA    #$06                     ; 74C8 8606     가로 6칸
        BSR    set_front_row            ; 74CA 8d20
        LDU    #col_locker3             ; 74CC ce392f   가운데 높이의 왼쪽
        LDA    #$04                     ; 74CF 8604     가로 4칸
        BSR    set_front_row            ; 74D1 8d19
        LDU    #col_locker4             ; 74D3 ce3a6f   가운데 높이의 오른쪽
        LDA    #$04                     ; 74D6 8604     가로 4칸
        BSR    set_front_row            ; 74D8 8d12
        LDA    <loops_done              ; 74DA 9683     첫 회인가?
        BEQ    locker_done              ; 74DC 270b     첫 회에는 가운데 물건을 남긴다
        LDX    #scr_locker_mid          ; 74DE 8e3de7   두 번째 회부터는
        LDD    #$EAEA                   ; 74E1 cceaea   바닥 타일 $EA로 덮어 없앤다
        STD    ,X                       ; 74E4 ed84
        STD    <$20,X                   ; 74E6 ed8820   오른쪽 두 칸도
locker_done
        CLR    <task_busy               ; 74E9 0f6a     방 그리기 완료
        RTS                             ; 74EB 39

* ---- set_front_row: U의 색 칸부터 오른쪽으로 A칸을 스프라이트보다 앞에 보이게 한다
* 첫 칸의 색을 읽어 비트 4를 세운 값을 모든 칸에 쓴다(같은 속성이라고 가정).
set_front_row
        LDB    ,U                       ; 74EC e6c4     첫 칸의 색 속성
        ORB    #$10                     ; 74EE ca10     비트 4 = 스프라이트보다 앞
front_row_cell
        STB    ,U                       ; 74F0 e7c4
        LEAU   <$20,U                   ; 74F2 33c820   오른쪽 칸
        DECA                            ; 74F5 4a
        BNE    front_row_cell           ; 74F6 26f8     A칸
        RTS                             ; 74F8 39
room_check_diner
        LDA    <stage                   ; 74F9 9671     식당인가?
        CMPA   #$05                     ; 74FB 8105
        BNE    room_plain_done          ; 74FD 2629
        JSR    draw_status_box          ; 74FF bd7374   위쪽 표시 상자
        LDU    #vram_item5_0            ; 7502 ce3ce9   왼쪽 식탁 위
        BSR    draw_diner_item          ; 7505 8d0d
        LDU    #vram_item5_2            ; 7507 ce3eb0   가운데 식탁 위
        BSR    draw_diner_item          ; 750A 8d08
        LDU    #vram_item5_1            ; 750C ce3ee9   오른쪽 식탁 위
        BSR    draw_diner_item          ; 750F 8d03
        CLR    <task_busy               ; 7511 0f6a     방 그리기 완료
        RTS                             ; 7513 39

* ---- draw_diner_item: 식당 식탁 위의 2x2 물건을 U에 그린다. 두 번째 방문부터 타일이 바뀐다
draw_diner_item
        LDX    #diner_item_later        ; 7514 8ed536   두 번째부터 쓰는 타일
        LDA    <visits_room5            ; 7517 968f     식당에 들어온 횟수
        CMPA   #$01                     ; 7519 8101     처음인가?
        BHI    diner_item_go            ; 751B 2203
        LDX    #diner_item_first        ; 751D 8ed532   처음에 쓰는 타일
diner_item_go
        LDY    #diner_item_colors       ; 7520 108ed53a 왼쪽 반과 오른쪽 반을 서로 뒤집는 색
        JSR    draw_2x2                 ; 7524 bd74a0   2x2칸으로 그린다
        RTS                             ; 7527 39
room_plain_done
        JSR    draw_status_box          ; 7528 bd7374   댄스 교실과 정원은 표시 상자만 더한다
        CLR    <task_busy               ; 752B 0f6a     방 그리기 완료
        RTS                             ; 752D 39
draw_hallway
        LDA    <stage                   ; 752E 9671     어느 복도인가?
        CMPA   #$01                     ; 7530 8101
        BNE    hall2_color              ; 7532 2604
        LDA    #$E0                     ; 7534 86e0     복도 1: 색 $E0
        BRA    hall_draw                ; 7536 2002
hall2_color
        LDA    #$60                     ; 7538 8660     복도 2: 색 $60. 비트 7이 달라 타일이 좌우로 뒤집힌다
hall_draw
        STA    <draw_attr_l             ; 753A 976e     화면 전체를 한 색으로
        STA    <draw_attr_r             ; 753C 976f     두 자리가 같으므로 양쪽에 같은 값
        LDU    #room_data_ptrs          ; 753E ced53e   방별 데이터 포인터 표
        LDA    <stage                   ; 7541 9671     방 번호로
        LSLA                            ; 7543 48
        LDU    A,U                      ; 7544 eec6     28 x 28칸 데이터
        LDY    #blk_hallway             ; 7546 108ed50e 왼쪽과 오른쪽 시작이 같은 블록 설명
        LBSR   draw_block_pair          ; 754A 17fe87   화면 전체를 그린다
        JSR    draw_status_box          ; 754D bd7374   위쪽 표시 상자
        LDA    <stage                   ; 7550 9671     스프라이트가 뒤로 숨을 칸
        CMPA   #$01                     ; 7552 8101     복도마다 자리가 다르다
        BNE    hall2_front              ; 7554 260a
        LDU    #col_hall1_front         ; 7556 ce390b   복도 1에서 앞에 보일 자리
hall_front_cells
        LDA    #$04                     ; 7559 8604     가로 4칸
        BSR    set_front_row            ; 755B 8d8f
        CLR    <task_busy               ; 755D 0f6a     방 그리기 완료
        RTS                             ; 755F 39
hall2_front
        LDU    #col_hall2_front         ; 7560 ce3a94   복도 2
        BRA    hall_front_cells         ; 7563 20f4

* ---- task_show_lives: 작업 9와 $0B. 남은 마이키 수를 점수 아래에 그린다
* 지금 쓰는 한 명을 뺀 수를 2x2 아이콘으로 네 개까지 그리고, 다섯부터는 아이콘 하나와 숫자로 쓴다.
task_show_lives
        LDX    #scr_lives               ; 7565 8e3c5d   표시 자리
        LDB    #$08                     ; 7568 c608     가로 8칸
        PSHS   B                        ; 756A 3404     횟수를 스택에 둔다
        LDD    #$1010                   ; 756C cc1010   빈칸 두 개
lives_clear
        STD    ,X                       ; 756F ed84     세로 두 칸을 비운다
        LEAX   <$20,X                   ; 7571 308820   오른쪽 열
        DEC    ,S                       ; 7574 6ae4
        BNE    lives_clear              ; 7576 26f7     8열
        LEAS   <<1,S                    ; 7578 3261     스택 정리
        LDB    <player_state            ; 757A d670     남은 수 (지금 쓰는 한 명 포함)
        CMPB   #$01                     ; 757C c101
        BLS    lives_done               ; 757E 232d     여분이 없으면 끝
        DECB                            ; 7580 5a       지금 쓰는 한 명을 뺀다
        CMPB   #$04                     ; 7581 c104     아이콘은 네 개까지
        BHI    lives_as_number          ; 7583 220d     그보다 많으면 숫자로
        PSHS   B                        ; 7585 3404     그릴 아이콘 수
        LDX    #scr_lives               ; 7587 8e3c5d
lives_icon_loop
        BSR    draw_life_icon           ; 758A 8d22     아이콘 하나 (X는 오른쪽으로 진행)
        DEC    ,S                       ; 758C 6ae4
        BNE    lives_icon_loop          ; 758E 26fa     남은 수만큼
        PULS   B,PC                     ; 7590 3584
lives_as_number
        LDX    #scr_lives               ; 7592 8e3c5d   아이콘은 하나만
        BSR    draw_life_icon           ; 7595 8d17
        LDA    <num_color               ; 7597 9661     숫자 색을 잠시 바꾼다
        PSHS   U,Y,A                    ; 7599 3462     원래 색과 레지스터 보관
        LDA    #$C0                     ; 759B 86c0     표시 색 $C0
        STA    <num_color               ; 759D 9761
        LDX    #scr_lives_num           ; 759F 8e3c9d   아이콘 오른쪽
        LDB    <player_state            ; 75A2 d670     남은 수에서
        DECB                            ; 75A4 5a       지금 쓰는 한 명을 뺀 수
        CLRA                            ; 75A5 4f
        JSR    print_number             ; 75A6 bd72d4   왼쪽 맞춤 숫자
        PULS   A,Y,U                    ; 75A9 3562     숫자 색을 되돌린다
        STA    <num_color               ; 75AB 9761
lives_done
        RTS                             ; 75AD 39

* ---- draw_life_icon: 2x2 아이콘 하나를 X에 그린다
draw_life_icon
        LDD    #$7464                   ; 75AE cc7464   왼쪽 열 타일
        BSR    put_tile_pair            ; 75B1 8d03
        LDD    #$7565                   ; 75B3 cc7565   오른쪽 열 타일. 이어지는 코드가 쓴다

* ---- put_tile_pair: 세로로 이웃한 두 칸에 A, B를 쓰고 오른쪽 열로 옮긴다
put_tile_pair
        STD    ,X                       ; 75B6 ed84     아래 칸 A, 위 칸 B
        LEAX   <$20,X                   ; 75B8 308820   오른쪽 열
        RTS                             ; 75BB 39

* ---- task_show_credit: 작업 $0A. "CREDIT n" 또는 "FREE PLAY"를 쓴다
task_show_credit
        LDB    #$04                     ; 75BC c604     메시지 4 = "FREE PLAY"
        LDA    <free_play               ; 75BE 9640     무료 플레이 설정이면
        LBNE   task_print_color_msg     ; 75C0 1026fd5b 그 글자만 쓰고 끝
        CLRB                            ; 75C4 5f       메시지 0 = "CREDIT"
        JSR    task_print_color_msg     ; 75C5 bd731f
        CLRA                            ; 75C8 4f
        LDB    <credits                 ; 75C9 d623     크레딧 수
        LDX    #scr_credit_num          ; 75CB 8e3f40   글자 오른쪽
        JMP    print_number             ; 75CE 7e72d4   왼쪽 맞춤 숫자로

* ---- task_show_step: 작업 $0C. "STEP n"과 방 이름을 쓴다 (n = loops_done + 1)
task_show_step
        LDB    #$02                     ; 75D1 c602     메시지 2 = "STEP"
        JSR    task_print_color_msg     ; 75D3 bd731f
        LDX    #scr_step_num            ; 75D6 8e3f5e   글자 오른쪽
        LDA    <num_color               ; 75D9 9661     숫자 색을 잠시 바꾼다
        STA    <draw_cnt1               ; 75DB 976c
        LDA    #$C0                     ; 75DD 86c0     표시 색 $C0
        STA    <num_color               ; 75DF 9761
        CLRA                            ; 75E1 4f
        LDB    <loops_done              ; 75E2 d683     끝낸 회차 수
        ADDD   #$0001                   ; 75E4 c30001   1부터 세어 보여 준다
        PSHS   U,Y                      ; 75E7 3460     숫자 출력이 레지스터를 바꾸므로 보관
        JSR    print_number             ; 75E9 bd72d4   왼쪽 맞춤 숫자
        PULS   Y,U                      ; 75EC 3560
        LDB    <stage                   ; 75EE d671     방 번호
        ADDB   #$0A                     ; 75F0 cb0a     메시지 $0A부터가 방 이름
        JSR    task_print_color_msg     ; 75F2 bd731f   방 이름
        LDA    <draw_cnt1               ; 75F5 966c     숫자 색을 되돌린다
        STA    <num_color               ; 75F7 9761
        RTS                             ; 75F9 39

* ---- task_show_ranking: 작업 $0D. 순위표 5항목(이름, STEP, 점수)을 모두 쓴다
task_show_ranking
        LDB    #$01                     ; 75FA c601     메시지 1 = 등수와 머리글
        JSR    task_print_color_msg     ; 75FC bd731f
        LDB    #$05                     ; 75FF c605     메시지 5 = "SCORE RANKING"
        JSR    task_print_color_msg     ; 7601 bd731f
        LDB    #$05                     ; 7604 c605     다섯 항목
        STB    <draw_cnt1               ; 7606 d76c
        CLR    <draw_cnt2               ; 7608 0f6d     항목 번호 0부터
rank_loop
        LDA    <draw_cnt2               ; 760A 966d     항목 번호 x 5
        LSLA                            ; 760C 48
        LSLA                            ; 760D 48
        ADDA   <draw_cnt2               ; 760E 9b6d     = 설명 표의 위치
        LDY    #rank_rows               ; 7610 108ed54c 항목별 설명 표
        LEAY   A,Y                      ; 7614 31a6
        LDU    ,Y++                     ; 7616 eea1     순위 항목의 주소
        LDX    ,Y++                     ; 7618 aea1     이름을 쓸 화면 위치
        LDB    ,Y                       ; 761A e6a4     이 줄의 색
        STB    >-$400,X                 ; 761C e789fc00 이름 세 칸을 칠한다
        STB    >-$3E0,X                 ; 7620 e789fc20
        STB    >-$3C0,X                 ; 7624 e789fc40
        LDA    ,U+                      ; 7628 a6c0     이름 첫 글자
        STA    ,X                       ; 762A a784
        LDA    ,U+                      ; 762C a6c0     둘째 글자
        STA    <$20,X                   ; 762E a78820
        LDA    ,U+                      ; 7631 a6c0     셋째 글자
        STA    <$40,X                   ; 7633 a78840
        LEAX   >$80,X                   ; 7636 30890080 이름에서 한 칸 띄운다
        BSR    print_rank_step          ; 763A 8d0d     STEP 숫자 네 자리
        LEAX   <$20,X                   ; 763C 308820   한 칸 띄우고
        JSR    print_score8             ; 763F bd714e   점수 여덟 자리
        INC    <draw_cnt2               ; 7642 0c6d     다음 항목
        DEC    <draw_cnt1               ; 7644 0a6c
        BNE    rank_loop                ; 7646 26c2     다섯 번
        RTS                             ; 7648 39

* ---- print_rank_step: 순위 항목의 STEP 값(2바이트)을 오른쪽 맞춤 네 자리로 쓴다 (U = 값, B = 색, U += 2)
* 낮은 바이트가 7 미만이면 값 + 1. 7 이상이면 (높은 바이트 x 5) + 낮은 바이트 - 5로 바꾸는데,
* 순위표에 저장되는 것은 0과 loops_done이므로($6B04) STEP 8이 2로 표시된다. 옛 번호 체계가 남은 원작 버그로 보인다.
* 낮은 바이트가 10 이상이면 높은 바이트를 하나 빼는데, 0에서 빼면 $FF가 되어 1280 같은 값이 나온다.
print_rank_step
        PSHS   U,Y,B                    ; 7649 3464     색은 나중에 스택에서 꺼내 쓴다
        CLRA                            ; 764B 4f
        LDB    <<1,U                    ; 764C e641     낮은 바이트
        CMPB   #$07                     ; 764E c107     7 미만이면 그대로 쓴다
        BCS    rank_step_print          ; 7650 2513
        LDA    ,U+                      ; 7652 a6c0     높은 바이트
        CMPB   #$0A                     ; 7654 c10a     낮은 바이트가 10 이상이면
        BCS    rank_step_mul            ; 7656 2501
        DECA                            ; 7658 4a       높은 바이트에서 하나 뺀다
rank_step_mul
        LDB    #$05                     ; 7659 c605     한 단위를 5로 센다
        MUL                             ; 765B 3d
        PSHS   B,A                      ; 765C 3406     곱한 값 보관
        LDB    ,U+                      ; 765E e6c0     낮은 바이트
        SUBB   #$06                     ; 7660 c006     6을 빼고
        CLRA                            ; 7662 4f
        ADDD   ,S++                     ; 7663 e3e1     곱한 값과 더한다
rank_step_print
        ADDD   #$0001                   ; 7665 c30001   1부터 센다
        JSR    bin_to_digits            ; 7668 bd727f   숫자 6개가 스택에 남는다
        LEAS   <<2,S                    ; 766B 3262     네 자리만 쓰므로 앞의 둘은 버린다
        LDB    <<4,S                    ; 766D e664     보관해 둔 색
        LEAU   ,S                       ; 766F 33e4     숫자들을 가리킨다
        PSHS   X                        ; 7671 3410     나중에 0을 지우려고 위치 보관
        LDB    #$04                     ; 7673 c604     네 자리
rank_step_digit
        LDA    ,U+                      ; 7675 a6c0     숫자
        STA    ,X                       ; 7677 a784
        LEAX   <$20,X                   ; 7679 308820   오른쪽 칸
        DECB                            ; 767C 5a
        BNE    rank_step_digit          ; 767D 26f6
        PULS   X                        ; 767F 3510     다시 첫 자리로
        LEAS   <<4,S                    ; 7681 3264     숫자 네 개를 스택에서 버린다
        LDB    #$04                     ; 7683 c604
rank_step_blank
        TST    ,X                       ; 7685 6d84     앞에 오는 0을
        BNE    rank_step_color          ; 7687 260a
        LDA    #$10                     ; 7689 8610     빈칸으로 바꾼다
        STA    ,X                       ; 768B a784
        LEAX   <$20,X                   ; 768D 308820   0인 자리는 색을 칠하지 않는다
        DECB                            ; 7690 5a
        BNE    rank_step_blank          ; 7691 26f2
rank_step_color
        LDA    ,S                       ; 7693 a6e4     스택에 둔 색
rank_color_loop
        TSTB                            ; 7695 5d       남은 자리만
        BEQ    rank_step_done           ; 7696 270a
        STA    >-$400,X                 ; 7698 a789fc00 칠한다
        LEAX   <$20,X                   ; 769C 308820   오른쪽 칸
        DECB                            ; 769F 5a
        BRA    rank_color_loop          ; 76A0 20f3
rank_step_done
        PULS   B,Y,U                    ; 76A2 3564     U는 STEP 값의 처음
        LEAU   <<2,U                    ; 76A4 3342     점수로 넘어간다
        RTS                             ; 76A6 39

* ---- task_show_bonus: 작업 $0F. 추가 마이키를 주는 점수를 안내한다 (제목 화면)
* dsw2의 보너스 설정에 따라 "1ST BONUS AFTER n PTS"와, 되풀이가 있으면 "AND BONUS EVERY n PTS"를 쓴다.
* 메시지의 글자 0 자리는 건너뛰므로 숫자를 먼저 써도 지워지지 않는다.
task_show_bonus
        TST    <bonus_repeat            ; 76A7 0d44     보너스가 되풀이되는 설정인가?
        BNE    bonus_show_both          ; 76A9 261d
        LDX    cmsg_bonus_first         ; 76AB bed583   메시지 6의 화면 위치
        LEAX   >$1C0,X                  ; 76AE 308901c0 14칸 오른쪽이 숫자 자리
        LDU    #draw_cnt1               ; 76B2 ce296c   임시 숫자 4바이트
        LDD    <extend_first            ; 76B5 dc48     첫 보너스 점수의 높은 네 자리
        STD    <draw_cnt1               ; 76B7 dd6c
        CLR    <draw_attr_l             ; 76B9 0f6e     낮은 네 자리는 0
        CLR    <draw_attr_r             ; 76BB 0f6f
        LDB    #$C0                     ; 76BD c6c0     숫자 색
        JSR    print_score8             ; 76BF bd714e   여덟 자리로
        LDB    #$06                     ; 76C2 c606     메시지 6 = "1ST BONUS AFTER ... PTS"
        JSR    task_print_color_msg     ; 76C4 bd731f
        RTS                             ; 76C7 39
bonus_show_both
        LDX    cmsg_bonus_first         ; 76C8 bed583   첫 보너스도 같은 자리에
        LEAX   >$1C0,X                  ; 76CB 308901c0 14칸 오른쪽
        LDU    #draw_cnt1               ; 76CF ce296c   임시 숫자 4바이트
        LDD    <extend_first            ; 76D2 dc48     첫 보너스 점수
        STD    <draw_cnt1               ; 76D4 dd6c
        CLR    <draw_attr_l             ; 76D6 0f6e     낮은 네 자리는 0
        CLR    <draw_attr_r             ; 76D8 0f6f
        LDB    #$C0                     ; 76DA c6c0     숫자 색
        JSR    print_score8             ; 76DC bd714e
        LDX    cmsg_bonus_every         ; 76DF bed565   메시지 7의 화면 위치
        LEAX   >$1C0,X                  ; 76E2 308901c0 14칸 오른쪽
        LDU    #draw_cnt1               ; 76E6 ce296c   임시 숫자 4바이트
        LDD    <extend_step             ; 76E9 dc45     보너스 간격의 높은 네 자리
        STD    <draw_cnt1               ; 76EB dd6c
        CLR    <draw_attr_l             ; 76ED 0f6e     낮은 네 자리는 0
        CLR    <draw_attr_r             ; 76EF 0f6f
        LDB    #$C0                     ; 76F1 c6c0     숫자 색
        JSR    print_score8             ; 76F3 bd714e   여덟 자리로
        LDB    #$07                     ; 76F6 c607     메시지 7은 끝 표시가 없어 메시지 6까지 이어서 쓴다
        JSR    task_print_color_msg     ; 76F8 bd731f
        RTS                             ; 76FB 39

* ---- task_calc_aim: 작업 $10. 물건을 목표로 날려 보낼 X, Y 속도를 구한다 (나눗셈이 느려서 IRQ 밖에서 계산)
* 입력: aim_from/aim_to 좌표와 거리, $3101 = 던져지는 객체(+$10). 결과는 객체의 X속도(+$0E)와 Y속도(+$10).
* 직선거리를 ((dx + dy)^2 - dx x dy) / (dx + dy)로 어림하고, 속도 = 거리 x 512 / 직선거리, 곧 한 프레임에 약 2픽셀이다.
task_calc_aim
        LDX    aim_shot                 ; 76FC be3101   속도를 받을 객체
        LDD    aim_dx                   ; 76FF fc310e   A = 가로 거리, B = 세로 거리
        ADDA   aim_dy                   ; 7702 bb310f   두 거리의 합
        STA    aim_sum                  ; 7705 b73110   나중에 제수로 쓴다
        LDA    aim_dx                   ; 7708 b6310e   가로 거리 x 세로 거리
        MUL                             ; 770B 3d
        STD    aim_product              ; 770C fd3111   곱을 보관
        LDA    aim_sum                  ; 770F b63110   합의 제곱
        LDB    aim_sum                  ; 7712 f63110
        MUL                             ; 7715 3d
        SUBD   aim_product              ; 7716 b33111   제곱에서 곱을 뺀다
        TFR    D,U                      ; 7719 1f03     피제수
        CLRA                            ; 771B 4f       제수 = 거리의 합
        LDB    aim_sum                  ; 771C f63110
        JSR    divide16                 ; 771F bd7768   직선거리의 근삿값
        STD    aim_length               ; 7722 fd3113   두 속도 계산에 함께 쓴다
        CLRB                            ; 7725 5f       가로 거리 x 512
        LDA    aim_dx                   ; 7726 b6310e
        LSLA                            ; 7729 48       256배한 값을 다시 2배
        TFR    D,U                      ; 772A 1f03     피제수
        LDD    aim_length               ; 772C fc3113   직선거리로 나눈다
        JSR    divide16                 ; 772F bd7768
        STD    <<-2,X                   ; 7732 ed1e     X속도(8.8 고정 소수점)의 크기
        CLRB                            ; 7734 5f       세로 거리 x 512
        LDA    aim_dy                   ; 7735 b6310f
        LSLA                            ; 7738 48       256배한 값을 다시 2배
        TFR    D,U                      ; 7739 1f03     피제수
        LDD    aim_length               ; 773B fc3113   직선거리로 나눈다
        JSR    divide16                 ; 773E bd7768
        STD    ,X                       ; 7741 ed84     Y속도의 크기
        LDA    aim_to_x                 ; 7743 b6310c   목표가 오른쪽에 있으면
        CMPA   aim_from_x               ; 7746 b1310a
        BHI    aim_fix_y                ; 7749 2209     양수 그대로
        LDD    <<-2,X                   ; 774B ec1e     왼쪽이면
        COMA                            ; 774D 43       부호를 바꾼다
        COMB                            ; 774E 53
        ADDD   #$0001                   ; 774F c30001
        STD    <<-2,X                   ; 7752 ed1e     왼쪽으로 가는 속도
aim_fix_y
        LDA    aim_to_y                 ; 7754 b6310d   목표가 위에 있으면
        CMPA   aim_from_y               ; 7757 b1310b
        BHI    aim_done                 ; 775A 2209     양수 그대로
        LDD    ,X                       ; 775C ec84     아래이면
        COMA                            ; 775E 43       부호를 바꾼다
        COMB                            ; 775F 53
        ADDD   #$0001                   ; 7760 c30001
        STD    ,X                       ; 7763 ed84     아래로 가는 속도
aim_done
        CLR    <task_busy               ; 7765 0f6a     기다리는 IRQ 쪽에 계산이 끝났음을 알린다
        RTS                             ; 7767 39

* ---- divide16: U를 D로 나눈 몫을 D로 돌려준다 (부호 없는 16비트, 제수가 0이면 0)
* 제수를 맨 위 비트까지 밀어 올린 뒤 한 자리씩 내리며 빼는 나눗셈이다.
divide16
        CMPD   #$0000                   ; 7768 10830000 0으로 나누기는
        BEQ    task_nothing             ; 776C 2739     0을 돌려주고 끝낸다
        CLR    div_bits                 ; 776E 7f3107   자리 수
        CLR    div_quot                 ; 7771 7f3108   몫의 높은 바이트
div_normalize
        INC    div_bits                 ; 7774 7c3107   제수를 밀어 올린 횟수
        LSLB                            ; 7777 58       16비트 왼쪽 밀기
        ROLA                            ; 7778 49
        BCC    div_normalize            ; 7779 24f9     맨 위 비트가 넘칠 때까지
        RORA                            ; 777B 46       넘친 비트를 한 칸 되돌린다
        RORB                            ; 777C 56
        STD    div_den                  ; 777D fd3105   맨 위로 맞춘 제수
        TFR    U,D                      ; 7780 1f30     피제수
        CLR    div_quot_lo              ; 7782 7f3109   몫의 낮은 바이트
div_step
        LSL    div_quot_lo              ; 7785 783109   몫을 한 자리 올린다
        ROL    div_quot                 ; 7788 793108   높은 바이트까지
        CMPD   div_den                  ; 778B 10b33105 뺄 수 있나?
        BCS    div_next                 ; 778F 2506     없으면 이 자리는 0
        SUBD   div_den                  ; 7791 b33105   나머지에서 뺀다
        INC    div_quot_lo              ; 7794 7c3109   이 자리는 1
div_next
        DEC    div_bits                 ; 7797 7a3107   남은 자리
        BEQ    div_result               ; 779A 2708
        LSR    div_den                  ; 779C 743105   제수를 한 자리 내린다
        ROR    div_den_lo               ; 779F 763106   낮은 바이트까지
        BRA    div_step                 ; 77A2 20e1
div_result
        LDD    div_quot                 ; 77A4 fc3108   몫

* ---- task_nothing: 작업 $0E. 아무 일도 하지 않는다 (나눗셈의 RTS를 함께 쓴다)
task_nothing
        RTS                             ; 77A7 39

* ---- init_room_objects: 방에 들어갈 때 방 번호에 맞는 배치 루틴을 실행한다
* 난이도 단계가 홀수이면 $31E0, $31E2, $31E4, $31E6에 1을 넣는다: 경과 시간의 시작값과 난이도 항목 보정값이 커진다.
init_room_objects
        LDX    #stage_timer             ; 77A8 8e31e0   방 경과 시간과 그 뒤의 보정값들
        LDA    <round_level             ; 77AB 9673     난이도 단계의
        LSRA                            ; 77AD 44       비트 0
        BCC    room_init_jump           ; 77AE 2408     짝수이면 0 그대로
        LDD    #$0104                   ; 77B0 cc0104   1을 네 군데에
odd_level_loop
        STA    ,X++                     ; 77B3 a781     한 바이트 걸러 쓴다
        DECB                            ; 77B5 5a
        BNE    odd_level_loop           ; 77B6 26fb     네 번
room_init_jump
        LDX    #room_init_tbl           ; 77B8 8ed5a1   방별 배치 루틴 표
        LDA    <stage                   ; 77BB 9671     방 번호로 고른다
        LSLA                            ; 77BD 48
        JMP    [A,X]                    ; 77BE 6e96     그 루틴으로

* ---- room0_init: 교실 배치. 선생님으로 보이는 추격자(obj1), 앉은 학생 9명(obj2-obj10), 객체 16을 놓는다
room0_init
        LDU    #room0_level             ; 77C0 ced5ef   쉬운 난이도의 시작 단계 표
        LDA    IO_DSW2                  ; 77C3 b62501   난이도 스위치를 직접 읽는다
        COMA                            ; 77C6 43       ON이 1이 되게 뒤집는다
        ANDA   #$40                     ; 77C7 8440     난이도 스위치의 위쪽 비트
        BEQ    room0_set_level          ; 77C9 2703
        LDU    #room0_level_hard        ; 77CB ced5f5   켜져 있으면 어려운 표
room0_set_level
        LDA    <loops_done              ; 77CE 9683     바퀴 수가 늘수록 어려워진다
        CMPA   #$06                     ; 77D0 8106     표는 6항목이므로
        BCS    room0_level_go           ; 77D2 2502
        LDA    #$05                     ; 77D4 8605     그 뒤로는 마지막 값을 쓴다
room0_level_go
        LDB    A,U                      ; 77D6 e6c6     이번 방의 시작 난이도
        STB    <chase_level             ; 77D8 d774     다른 방은 round_level을 그대로 쓴다
        TST    <retry_flag              ; 77DA 0d82     이 방을 다시 시작하는 것인가?
        BNE    room0_students           ; 77DC 2618     그렇다면 추격자는 새로 놓지 않는다
        CLR    <chase_delay             ; 77DE 0f89     ?추격자 관련 시간값을 0으로
        LDX    #obj1_on                 ; 77E0 8e2c38   추격자
        LDB    #$01                     ; 77E3 c601     항목 1 = 평소 속도
        LDY    #level_tbl_room0         ; 77E5 108eef68 교실의 난이도별 값 표
        JSR    level_param              ; 77E9 bdadbf   난이도에 맞는 속도 번호
        ORB    #$20                     ; 77EC ca20     비트 5-7 = 캐릭터 종류 1
        STB    <$27,X                   ; 77EE e78827   +$27에 종류와 속도를 함께 둔다
        LDU    #room0_chaser1           ; 77F1 ced655   추격자의 초기값
        BSR    load_object              ; 77F4 8d30     두 스프라이트까지 채운다
room0_students
        BSR    load_class_students      ; 77F6 8d47     학생 9명
        JSR    init_student_params      ; 77F8 bd7b54   학생이 가진 하트 등을 정한다
        LDU    #room0_prop16            ; 77FB ced75d   객체 16의 초기값
        LDX    #obj16_on                ; 77FE 8e2f80   앉은 자리 근처의 가구로 보임
        JSR    load_object              ; 7801 bd7826   두 스프라이트까지 채운다
        LDD    #$441A                   ; 7804 cc441a   주인공이 처음 앉는 자리의 좌표 (X $44, Y $1A)
        STD    end_step                 ; 7807 fd2c20   학생의 +$20/+$21과 같은 뜻으로 쓴다
        LDU    #room0_throw_delay       ; 780A ced5af   쉬운 난이도의 첫 던지기 대기 시간
        LDA    IO_DSW2                  ; 780D b62501   난이도 스위치
        COMA                            ; 7810 43
        ANDA   #$40                     ; 7811 8440     위쪽 비트
        BEQ    room0_throw_time         ; 7813 2703
        LDU    #room0_throw_delay_hard  ; 7815 ced5b2   켜져 있으면 짧은 표
room0_throw_time
        LDA    <loops_done              ; 7818 9683     바퀴 수로 고른다
        CMPA   #$03                     ; 781A 8103     표는 3항목이므로
        BCS    room0_throw_go           ; 781C 2502
        LDA    #$02                     ; 781E 8602     그 뒤로는 마지막 값
room0_throw_go
        LDB    A,U                      ; 7820 e6c6     16프레임 단위
        STB    enemy_throw_timer        ; 7822 f731d9   선생님이 처음 던지기까지의 시간
        RTS                             ; 7825 39

* ---- load_object: U의 22바이트로 객체 X를 채운다. +0부터 18바이트, 이어서 두 번째 스프라이트의 위치와 타일
load_object
        LDA    #$12                     ; 7826 8612     앞의 18바이트는
load_obj_byte
        LDB    ,U+                      ; 7828 e6c0     그대로 복사
        STB    ,X+                      ; 782A e780
        DECA                            ; 782C 4a
        BNE    load_obj_byte            ; 782D 26f9
        LEAX   <$16,X                   ; 782F 308816   두 번째 스프라이트(+$28)로
        INC    ,X                       ; 7832 6c84     사용 중으로

* ---- load_sprite: U의 (X, Y, 타일, 속성) 4바이트를 스프라이트 X에 넣는다
load_sprite
        LDD    ,U++                     ; 7834 ecc1     위치
        STA    <<4,X                    ; 7836 a704     X
        STB    <<6,X                    ; 7838 e706     Y
        LDD    ,U                       ; 783A ecc4     타일과 속성
        STD    <<8,X                    ; 783C ed08
        RTS                             ; 783E 39

* ---- load_class_students: 교실의 학생 9명을 놓는다
load_class_students
        LDY    #seat_pos                ; 783F 108eda67 학생 9명의 자리 좌표
        LDU    #room0_seat_objs         ; 7843 ced791   학생 9명의 초기값, 28바이트씩
        LDX    #obj2_on                 ; 7846 8e2c70   첫 학생

* ---- load_nine_objects: X부터 객체 9개를 채운다 (Y = 자리 좌표 표, U = 28바이트 초기값)
load_nine_objects
        LDA    #$09                     ; 7849 8609     아홉 명
        STA    <tmp_51                  ; 784B 9751
load_nine_loop
        BSR    load_seated_object       ; 784D 8d08     한 명
        LEAX   <$10,X                   ; 784F 308810   다음 객체로 (두 번째 스프라이트 +$28에서 $10 뒤)
        DEC    <tmp_51                  ; 7852 0a51
        BNE    load_nine_loop           ; 7854 26f7
        RTS                             ; 7856 39

* ---- load_seated_object: 객체 하나를 초기값 28바이트와 자리 좌표로 채운다. X는 두 번째 스프라이트에서 끝난다
load_seated_object
        LDD    ,Y++                     ; 7857 eca1     자리 좌표 (X, Y)
        DECB                            ; 7859 5a       저장할 때는 Y를 1 줄인다
        STD    <$20,X                   ; 785A ed8820   +$20/+$21에 자리 좌표
        LDA    #$0C                     ; 785D 860c     앞의 24바이트
        STA    <tmp_50                  ; 785F 9750
load_seat_copy
        LDD    ,U++                     ; 7861 ecc1     그대로 복사
        STD    ,X++                     ; 7863 ed81
        DEC    <tmp_50                  ; 7865 0a50
        BNE    load_seat_copy           ; 7867 26f8
        LEAX   <$10,X                   ; 7869 308810   두 번째 스프라이트(+$28)
        LDA    #$01                     ; 786C 8601     사용 중
        STA    ,X                       ; 786E a784
        LDD    ,U++                     ; 7870 ecc1     위치
        STA    <<4,X                    ; 7872 a704     X
        STB    <<6,X                    ; 7874 e706     Y
        LDD    ,U++                     ; 7876 ecc1     타일과 속성
        STD    <<8,X                    ; 7878 ed08
        RTS                             ; 787A 39

* ---- room1_init: 복도 1 배치. 객체 16과 추격자 obj13을 놓는다
room1_init
        LDU    #room1_prop16            ; 787B ced731   객체 16의 복도 1용 초기값
        LDX    #obj16_on                ; 787E 8e2f80   객체 16
        JSR    load_object              ; 7881 bd7826
        LDX    #obj13_ix                ; 7884 8e2ee8   추격자
        INC    <<-$10,X                 ; 7887 6c10     아래쪽 스프라이트 사용
        INC    <$18,X                   ; 7889 6c8818   위쪽 스프라이트 사용
        LDA    <entry_y                 ; 788C 9688     주인공이 들어온 높이를 기준으로
        SUBA   #$0C                     ; 788E 800c     12픽셀 아래에 세운다
        STA    <<-$0A,X                 ; 7890 a716
        ADDA   #$10                     ; 7892 8b10     위쪽 스프라이트는 16픽셀 위
        STA    <$1E,X                   ; 7894 a7881e

* ---- hall_chaser_init: 복도 추격자의 속도, 시작 X, 걷는 방향을 정한다 (X = obj13_ix)
hall_chaser_init
        LDB    #$01                     ; 7897 c601     항목 1 = 평소 속도
        LDY    #level_tbl_corridor      ; 7899 108eefa0 복도의 난이도별 값 표
        JSR    level_param              ; 789D bdadbf   난이도에 맞는 속도 번호
        ORB    #$60                     ; 78A0 ca60     비트 5-7 = 캐릭터 종류 3
        STB    <$17,X                   ; 78A2 e78817   +$27에 종류와 속도
        LDU    #stairs_chaser_start     ; 78A5 ced5b5   높이별 (시작 X, 방향) 표
        CLRA                            ; 78A8 4f       A와 캐리를 비운다
        LDB    <entry_y                 ; 78A9 d688     들어온 높이의
        ROLB                            ; 78AB 59       맨 위 두 비트를
        ROLA                            ; 78AC 49
        ROLB                            ; 78AD 59       A로 옮긴다 (0-3)
        ROLA                            ; 78AE 49
        LSLA                            ; 78AF 48       표 항목은 2바이트. entry_y는 최대 $B4($6921, $C3B8)라 값은 0-2뿐이다
        LDD    A,U                      ; 78B0 ecc6     시작 X와 방향
        STA    <<-$0C,X                 ; 78B2 a714     두 스프라이트의 X
        STA    <<$0B,X                  ; 78B4 a70b     ?시작 X를 +$1B에도 남긴다
        STA    <$1C,X                   ; 78B6 a7881c
        STB    <<7,X                    ; 78B9 e707     방향
        STB    <<8,X                    ; 78BB e708     같은 방향을 한 번 더
        LDU    #anim_actor3             ; 78BD cede73   이 캐릭터의 걷기 애니메이션 표
        BITB   #$01                     ; 78C0 c501     비트 0: 왼쪽인가?
        BEQ    hall_walk_right          ; 78C2 2704
        LDB    #$02                     ; 78C4 c602     왼쪽 걷기는 표의 2번
        BRA    hall_walk_go             ; 78C6 2001     바로 시작
hall_walk_right
        CLRB                            ; 78C8 5f       오른쪽 걷기는 0번
hall_walk_go
        JSR    anim_set                 ; 78C9 bd6679
        LDA    <entry_zone              ; 78CC 968a     들어온 문이 있는 층의 구간 번호
        STA    <<-$0E,X                 ; 78CE a712     추격자도 같은 층에서 시작한다
        RTS                             ; 78D0 39

* ---- room2_init: 댄스 교실 배치. 객체 9개(obj3-obj11)와 추격자 obj13을 놓는다
* Y에는 $677C에서 넣은 방 불러오기 단계 표의 주소가 남아 있어, 자리 좌표(+$20, +$21)에 엉뚱한 값이 들어간다(이 방에서 쓰는지는 미확인).
room2_init
        LDU    #room2_objs              ; 78D1 ced88d   댄스 교실의 초기값 28바이트 x 9
        LDX    #obj3_on                 ; 78D4 8e2ca8   obj3부터
        JSR    load_nine_objects        ; 78D7 bd7849   Y를 정하지 않고 부른다
        LDX    #obj13_on                ; 78DA 8e2ed8   추격자
        LDB    #$01                     ; 78DD c601     항목 1 = 평소 속도
        LDY    #level_tbl_room2         ; 78DF 108eefe8 댄스 교실의 난이도별 값 표
        JSR    level_param              ; 78E3 bdadbf   난이도에 맞는 속도 번호
        ORB    #$80                     ; 78E6 ca80     비트 5-7 = 캐릭터 종류 4
room2_chaser
        STB    <$27,X                   ; 78E8 e78827   +$27에 종류와 속도
        LDU    #room2_chaser13          ; 78EB ced681   추격자의 초기값
        JSR    load_object              ; 78EE bd7826   두 스프라이트까지 채운다
        TST    <retry_flag              ; 78F1 0d82     이 방을 다시 시작하는 것이 아니면
        BNE    room2_done               ; 78F3 2605
        LDA    #$03                     ; 78F5 8603     3 = 위쪽을 보는 방향
        STA    obj13_dir                ; 78F7 b72ee5
room2_done
        RTS                             ; 78FA 39
