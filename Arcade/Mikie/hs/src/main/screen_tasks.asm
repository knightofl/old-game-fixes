* screen_tasks.asm - $6FD3 부터

* ---- task_clear_screen: 작업 0. 놀이 화면(세로 32칸 x 가로 28칸)을 빈칸으로 채우고 점수 머리글을 다시 쓴다 (B = 색)
* 한 글자 열을 지울 때마다 인터럽트를 기다리므로 28프레임에 걸쳐 왼쪽에서 오른쪽으로 지워진다.
task_clear_screen
        LDX    #vram_visible            ; 6FD3 8e3c40   화면 왼쪽 끝 글자 열 ($3C40부터가 보이는 영역)
        LDA    #$1C                     ; 6FD6 861c     가로 28글자
        STA    <draw_cnt2               ; 6FD8 976d
clear_column
        LDA    #$20                     ; 6FDA 8620     한 열은 세로 32칸
        STA    <draw_cnt1               ; 6FDC 976c
        LDA    #$10                     ; 6FDE 8610     빈칸 타일
clear_cell
        STB    >-$400,X                 ; 6FE0 e789fc00 색 RAM = VRAM - $400
        STA    ,X+                      ; 6FE4 a780     빈칸을 쓰고 위 칸으로
        DEC    <draw_cnt1               ; 6FE6 0a6c
        BNE    clear_cell               ; 6FE8 26f6     32칸 되풀이
        CWAI   #$EF                     ; 6FEA 3cef     인터럽트를 허용하고 다음 IRQ까지 쉰다
        DEC    <draw_cnt2               ; 6FEC 0a6d     다음 글자 열
        BNE    clear_column             ; 6FEE 26ea     28열을 다 지울 때까지
        LDA    <game_active             ; 6FF0 9620     게임 중이면 점수 머리글을 쓴다
        BNE    clear_draw_header        ; 6FF2 260a
        LDA    <attract_state           ; 6FF4 9605     대기 화면의 종류에 따라
        CMPA   #$01                     ; 6FF6 8101     1번(제목 화면)과
        BEQ    clear_done               ; 6FF8 2759
        CMPA   #$04                     ; 6FFA 8104     4번(순위 화면)에는 머리글이 없다
        BEQ    clear_done               ; 6FFC 2755
clear_draw_header
        LDB    #$C0                     ; 6FFE c6c0     머리글 색
        LDY    #score_labels            ; 7000 108ed043 "1P", "HI", "2P" 글자가 이어져 있는 데이터
        LDX    #vram_label_1p           ; 7004 8e3c5f   맨 윗줄 왼쪽
        BSR    print_y_string           ; 7007 8d4d     "1P"
        LDB    #$C0                     ; 7009 c6c0
        LDU    #score                   ; 700B ce297c   1P 차례이면 현재 블록이 1P 점수
        TST    <cur_player              ; 700E 0d1e     지금 2P 차례이면
        BEQ    clear_draw_score1        ; 7010 2703
        LDU    #other_score             ; 7012 ce2acc   1P 점수는 다른 쪽 블록에 있다
clear_draw_score1
        LDX    #scr_score1              ; 7015 8e3c9f   1P 글자 오른쪽
        JSR    print_score6             ; 7018 bd7133   1P 점수
        LDB    #$C0                     ; 701B c6c0
        LDX    #scr_hi_label            ; 701D 8e3d9f   가운데
        BSR    print_y_string           ; 7020 8d34     "HI"
        LDB    #$C0                     ; 7022 c6c0
        LDU    #hiscore                 ; 7024 ce29f0   최고 점수
        LDX    #scr_hiscore             ; 7027 8e3ddf
        JSR    print_score6             ; 702A bd7133   숫자로 표시
        TST    <game_active             ; 702D 0d20     게임 중이면
        BEQ    clear_check_2p           ; 702F 2704
        LDA    <two_players             ; 7031 961f     1인용/2인용 여부를 기억해 둔다
        STA    <show_2p_score           ; 7033 976b     게임이 끝난 뒤의 대기 화면에서도 쓴다
clear_check_2p
        TST    <show_2p_score           ; 7035 0d6b     2인용이 아니면 2P 점수를 쓰지 않는다
        BEQ    clear_done               ; 7037 271a
        LDB    #$C0                     ; 7039 c6c0
        LDX    #vram_label_2p           ; 703B 8e3edf   오른쪽
        JSR    print_y_string           ; 703E bd7056   "2P"
        LDB    #$C0                     ; 7041 c6c0
        LDU    #score                   ; 7043 ce297c   2P 차례이면 현재 블록이 2P 점수
        TST    <cur_player              ; 7046 0d1e     지금 1P 차례이면
        BNE    clear_draw_score2        ; 7048 2603
        LDU    #other_score             ; 704A ce2acc   2P 점수는 다른 쪽 블록에 있다
clear_draw_score2
        LDX    #scr_score2              ; 704D 8e3f1f   2P 글자 오른쪽
        JSR    print_score6             ; 7050 bd7133   2P 점수
clear_done
        CLR    <task_busy               ; 7053 0f6a     기다리던 IRQ 쪽에 끝났음을 알린다
        RTS                             ; 7055 39

* ---- print_y_string: Y의 글자열을 X부터 오른쪽으로 쓴다 (B = 색, $3F에서 끝, Y는 다음 글자열을 가리키게 된다)
print_y_string
        LDA    ,Y+                      ; 7056 a6a0     글자 하나
        CMPA   #$3F                     ; 7058 813f     '?' = 끝 표시
        BEQ    print_y_done             ; 705A 270d
        SUBA   #$30                     ; 705C 8030     글자 코드 - $30 = 타일 번호
        STA    ,X                       ; 705E a784     타일
        STB    >-$400,X                 ; 7060 e789fc00 색
        LEAX   <$20,X                   ; 7064 308820   $20 뒤가 오른쪽 칸
        BRA    print_y_string           ; 7067 20ed
print_y_done
        RTS                             ; 7069 39

* ---- task_print_msg: 작업 1. 메시지 표($D04C)의 B번을 text_color 색으로 쓴다
* B의 비트 7이 서 있으면 같은 자리를 빈칸으로 지운다($85 = 5번 지우기, 깜빡임에 사용).
* 비트 6이 서 있으면 위치와 포인터만 저장하고 끝난다(이 기능을 쓰는 곳은 찾지 못함).
* 글자 0은 그 칸을 건드리지 않고 건너뛰고, $2F는 새 화면 위치, $3F는 끝이다.
task_print_msg
        LSLB                            ; 706A 58       번호 x 2, 비트 7은 캐리로
        BCS    msg_erase                ; 706B 2526     비트 7: 지우기
        BMI    msg_save_only            ; 706D 2b47     원래의 비트 6: 저장만
        ANDB   #$7F                     ; 706F c47f     이미 0이므로 바뀌는 것은 없다
        LDX    #plain_msg_table         ; 7071 8ed04c   메시지 포인터 표
        LDU    B,X                      ; 7074 ee85     이 메시지의 시작
        LDA    <text_color              ; 7076 9660     작업 2로 정해 둔 색
msg_new_pos
        LDX    ,U++                     ; 7078 aec1     화면 위치
msg_next_char
        LDB    ,U+                      ; 707A e6c0     글자 하나
        BEQ    msg_advance              ; 707C 2710     0 = 건너뛰기
        CMPB   #$3F                     ; 707E c13f     '?' = 끝
        BEQ    msg_done                 ; 7080 2733
        CMPB   #$2F                     ; 7082 c12f     '/' = 새 화면 위치
        BEQ    msg_new_pos              ; 7084 27f2
        SUBB   #$30                     ; 7086 c030     글자 코드 - $30 = 타일 번호
        STA    >-$400,X                 ; 7088 a789fc00 색
        STB    ,X                       ; 708C e784     타일
msg_advance
        LEAX   <$20,X                   ; 708E 308820   오른쪽 칸으로
        BRA    msg_next_char            ; 7091 20e7
msg_erase
        LDX    #plain_msg_table         ; 7093 8ed04c   지울 메시지도 같은 표에서 찾는다
        LDU    B,X                      ; 7096 ee85
        LDA    <text_color              ; 7098 9660     색은 쓸 때와 같게 넣는다
msg_erase_pos
        LDX    ,U++                     ; 709A aec1     화면 위치
msg_erase_char
        LDB    ,U+                      ; 709C e6c0     글자 수를 세기 위해서만 읽는다
        BEQ    msg_erase_adv            ; 709E 2710
        CMPB   #$3F                     ; 70A0 c13f     '?' = 끝
        BEQ    msg_done                 ; 70A2 2711
        CMPB   #$2F                     ; 70A4 c12f     '/' = 새 화면 위치
        BEQ    msg_erase_pos            ; 70A6 27f2
        LDB    #$10                     ; 70A8 c610     빈칸 타일
        STB    ,X                       ; 70AA e784     글자 대신 빈칸
        STA    >-$400,X                 ; 70AC a789fc00 색
msg_erase_adv
        LEAX   <$20,X                   ; 70B0 308820   오른쪽 칸으로
        BRA    msg_erase_char           ; 70B3 20e7
msg_done
        RTS                             ; 70B5 39
msg_save_only
        LDA    #$01                     ; 70B6 8601     저장했다는 표시
        STA    <msg_save_flag           ; 70B8 9769
        LDX    #plain_msg_table         ; 70BA 8ed04c   같은 메시지 표
        ANDB   #$7F                     ; 70BD c47f     비트 7을 떼어 색인으로
        LDU    B,X                      ; 70BF ee85     메시지의 시작
        LDX    ,U++                     ; 70C1 aec1     첫 화면 위치
        STX    <msg_save_vram           ; 70C3 9f66     위치를 저장
        STU    <msg_save_ptr            ; 70C5 df64     글자 포인터를 저장
        RTS                             ; 70C7 39

* ---- task_set_color: 작업 2. 메시지 색을 정한다 (B = 색 속성)
task_set_color
        STB    <text_color              ; 70C8 d760     이후의 작업 1이 쓰는 색
        RTS                             ; 70CA 39

* ---- task_set_num_color: 작업 3. 숫자 색을 정한다 (B = 색 속성)
task_set_num_color
        STB    <num_color               ; 70CB d761     이후의 숫자 출력이 쓰는 색
        RTS                             ; 70CD 39

* ---- task_add_score: 작업 4. 점수표의 B번 값을 현재 플레이어 점수에 더하고 최고 점수를 갱신한다
* 표의 포인터는 4바이트 BCD 값의 끝 바로 뒤를 가리키고, 낮은 자리부터 거꾸로 더한다.
task_add_score
        LDA    <game_active             ; 70CE 9620     데모에서는
        BEQ    score_no_add             ; 70D0 2760     점수를 올리지 않는다
        LSLB                            ; 70D2 58       포인터 표 색인
        LDY    #score_ptrs              ; 70D3 108ed1a2 점수값 포인터 표
        LDX    #score_end               ; 70D7 8e2980   점수 끝 바로 뒤에서 시작
        LDY    B,Y                      ; 70DA 10aea5   더할 값의 끝 바로 뒤
        LDA    ,-X                      ; 70DD a682     일과 십의 자리
        ADDA   ,-Y                      ; 70DF aba2     캐리 없이 더한다
        DAA                             ; 70E1 19       십진 보정
        STA    ,X                       ; 70E2 a784     고친 값을 되쓴다
        LDA    ,-X                      ; 70E4 a682     백과 천의 자리
        ADCA   ,-Y                      ; 70E6 a9a2     아래 자리에서 올라온 것까지
        DAA                             ; 70E8 19
        STA    ,X                       ; 70E9 a784
        LDA    ,-X                      ; 70EB a682     만과 십만의 자리
        ADCA   ,-Y                      ; 70ED a9a2     올림 포함
        DAA                             ; 70EF 19
        STA    ,X                       ; 70F0 a784
        LDA    ,-X                      ; 70F2 a682     백만과 천만의 자리
        ADCA   ,-Y                      ; 70F4 a9a2     올림 포함
        DAA                             ; 70F6 19
        STA    ,X                       ; 70F7 a784
        LDD    ,X                       ; 70F9 ec84     새 점수의 높은 네 자리
        CMPD   <hiscore                 ; 70FB 1093f0   최고 점수의 높은 네 자리와 비교
        BHI    score_new_high           ; 70FE 2209     크면 갱신
        BCS    score_draw_mine          ; 7100 251c     작으면 그대로
        LDD    <<2,X                    ; 7102 ec02     같으면 낮은 네 자리를
        CMPD   <hiscore_lo              ; 7104 1093f2   견준다
        BCS    score_draw_mine          ; 7107 2515     작으면 그대로
score_new_high
        LDU    #hiscore                 ; 7109 ce29f0   최고 점수 자리
        LDD    ,X                       ; 710C ec84     네 바이트를 옮긴다
        STD    ,U                       ; 710E edc4
        LDD    <<2,X                    ; 7110 ec02
        STD    <<2,U                    ; 7112 ed42
        LDB    #$C0                     ; 7114 c6c0     표시 색
        LDU    #hiscore                 ; 7116 ce29f0
        LDX    #scr_hiscore             ; 7119 8e3ddf
        BSR    print_score6             ; 711C 8d15     바뀐 최고 점수를 바로 표시
score_draw_mine
        LDX    #scr_score1              ; 711E 8e3c9f   1P 점수 자리
        LDU    #score                   ; 7121 ce297c   현재 플레이어 점수
        LDB    #$C0                     ; 7124 c6c0
        TST    <cur_player              ; 7126 0d1e     2P 차례이면
        BEQ    score_draw_go            ; 7128 2705
        LDX    #scr_score2              ; 712A 8e3f1f   2P 점수 자리
        LDB    #$C0                     ; 712D c6c0
score_draw_go
        JMP    print_score6             ; 712F 7e7133
score_no_add
        RTS                             ; 7132 39

* ---- print_score6: U의 BCD 4바이트를 X부터 여섯 자리로 쓴다 (B = 색, 앞의 0은 빈칸)
* 100만 이상이면 위 두 자리는 표시하지 않고 아래 여섯 자리를 0까지 모두 쓴다.
print_score6
        TST    ,U                       ; 7133 6dc4     백만 자리 이상이 있나?
        BNE    put_d5                   ; 7135 2669     있으면 앞의 0을 지우지 않는다
        BRA    blank_from_d5            ; 7137 2019     십만 자리부터 0을 빈칸으로

* ---- print_score8: U의 BCD 4바이트를 X부터 여덟 자리로 쓴다 (B = 색, 앞의 0은 빈칸, 마지막 자리는 항상 표시)
* 앞쪽 절반은 0을 빈칸으로 바꾸는 길, 뒤쪽 절반(put_d7부터)은 0이 아닌 숫자가 나온 뒤의 길이다.
print_score8
        LDA    ,U                       ; 7139 a6c4     천만 자리
        LSRA                            ; 713B 44       윗자리 네 비트를 꺼낸다
        LSRA                            ; 713C 44
        LSRA                            ; 713D 44
        LSRA                            ; 713E 44
        ANDA   #$0F                     ; 713F 840f
        BNE    put_d7                   ; 7141 264d     0이 아니면 여기서부터 모두 쓴다
        LDA    #$10                     ; 7143 8610     앞의 0은 빈칸
        LBSR   put_tile                 ; 7145 170086
        LDA    ,U                       ; 7148 a6c4     백만 자리
        ANDA   #$0F                     ; 714A 840f
        BNE    put_d6                   ; 714C 264c     0이 아니면 나머지를 모두 쓴다
        LDA    #$10                     ; 714E 8610     빈칸
        BSR    put_tile                 ; 7150 8d7c
blank_from_d5
        LDA    <<1,U                    ; 7152 a641     십만 자리
        LSRA                            ; 7154 44       윗자리
        LSRA                            ; 7155 44
        LSRA                            ; 7156 44
        LSRA                            ; 7157 44
        ANDA   #$0F                     ; 7158 840f
        BNE    put_d5                   ; 715A 2644     0이 아니면 나머지를 모두 쓴다
        LDA    #$10                     ; 715C 8610     빈칸
        BSR    put_tile                 ; 715E 8d6e
        LDA    <<1,U                    ; 7160 a641     만 자리
        ANDA   #$0F                     ; 7162 840f
        BNE    put_d4                   ; 7164 2644     0이 아니면 나머지를 모두 쓴다
        LDA    #$10                     ; 7166 8610     빈칸
        BSR    put_tile                 ; 7168 8d64
        LDA    <<2,U                    ; 716A a642     천 자리
        LSRA                            ; 716C 44       윗자리
        LSRA                            ; 716D 44
        LSRA                            ; 716E 44
        LSRA                            ; 716F 44
        ANDA   #$0F                     ; 7170 840f
        BNE    put_d3                   ; 7172 263c     0이 아니면 나머지를 모두 쓴다
        LDA    #$10                     ; 7174 8610     빈칸
        BSR    put_tile                 ; 7176 8d56
        LDA    <<2,U                    ; 7178 a642     백 자리
        ANDA   #$0F                     ; 717A 840f
        BNE    put_d2                   ; 717C 263c     0이 아니면 나머지를 모두 쓴다
        LDA    #$10                     ; 717E 8610     빈칸
        BSR    put_tile                 ; 7180 8d4c
        LDA    <<3,U                    ; 7182 a643     십 자리
        LSRA                            ; 7184 44       윗자리
        LSRA                            ; 7185 44
        LSRA                            ; 7186 44
        LSRA                            ; 7187 44
        ANDA   #$0F                     ; 7188 840f
        BNE    put_d1                   ; 718A 2634     0이 아니면 나머지를 모두 쓴다
        LDA    #$10                     ; 718C 8610     십 자리도 0이면 빈칸을 쓰고 일 자리로
        BRA    put_d1_d0                ; 718E 2038
put_d7  LDA    ,U                       ; 7190 a6c4     천만 자리
        LSRA                            ; 7192 44       윗자리
        LSRA                            ; 7193 44
        LSRA                            ; 7194 44
        LSRA                            ; 7195 44
        ANDA   #$0F                     ; 7196 840f
        BSR    put_tile                 ; 7198 8d34     0도 숫자로 쓴다
put_d6  LDA    ,U                       ; 719A a6c4     백만 자리
        ANDA   #$0F                     ; 719C 840f
        BSR    put_tile                 ; 719E 8d2e     숫자로 쓴다
put_d5  LDA    <<1,U                    ; 71A0 a641     십만 자리
        LSRA                            ; 71A2 44       윗자리
        LSRA                            ; 71A3 44
        LSRA                            ; 71A4 44
        LSRA                            ; 71A5 44
        ANDA   #$0F                     ; 71A6 840f
        BSR    put_tile                 ; 71A8 8d24     숫자로 쓴다
put_d4  LDA    <<1,U                    ; 71AA a641     만 자리
        ANDA   #$0F                     ; 71AC 840f
        BSR    put_tile                 ; 71AE 8d1e     숫자로 쓴다
put_d3  LDA    <<2,U                    ; 71B0 a642     천 자리
        LSRA                            ; 71B2 44       윗자리
        LSRA                            ; 71B3 44
        LSRA                            ; 71B4 44
        LSRA                            ; 71B5 44
        ANDA   #$0F                     ; 71B6 840f
        BSR    put_tile                 ; 71B8 8d14     숫자로 쓴다
put_d2  LDA    <<2,U                    ; 71BA a642     백 자리
        ANDA   #$0F                     ; 71BC 840f
        BSR    put_tile                 ; 71BE 8d0e     숫자로 쓴다
put_d1  LDA    <<3,U                    ; 71C0 a643     십 자리
        LSRA                            ; 71C2 44       윗자리
        LSRA                            ; 71C3 44
        LSRA                            ; 71C4 44
        LSRA                            ; 71C5 44
        ANDA   #$0F                     ; 71C6 840f
put_d1_d0
        BSR    put_tile                 ; 71C8 8d04     십 자리를 쓰고
        LDA    <<3,U                    ; 71CA a643     일 자리는 0이어도 쓴다
        ANDA   #$0F                     ; 71CC 840f     이어지는 put_tile이 마지막 자리를 쓴다

* ---- put_tile: 타일 A와 색 B를 X에 쓰고 오른쪽 칸으로 옮긴다
put_tile
        STB    >-$400,X                 ; 71CE e789fc00 색 RAM
        STA    ,X                       ; 71D2 a784     숫자 타일 번호 = 숫자 값
        LEAX   <$20,X                   ; 71D4 308820   오른쪽 칸
        RTS                             ; 71D7 39

* ---- task_clear_score: 작업 5. 점수를 0으로 지운다 (B = 0 모두, 1 1P, 2 2P, 3 최고 점수)
task_clear_score
        LSLB                            ; 71D8 58       루틴 표 색인
        LDY    #clear_score_tbl         ; 71D9 108ed1e6 B별 루틴 표
        JMP    [B,Y]                    ; 71DD 6eb5     고른 루틴으로

* ---- clear_score_1p: 1P 점수를 지운다
clear_score_1p
        LDX    #score                   ; 71DF 8e297c   1P 차례이면 현재 블록
        TST    <cur_player              ; 71E2 0d1e     2P 차례이면
        BEQ    clear_1p_go              ; 71E4 2703
        LDX    #other_score             ; 71E6 8e2acc   1P 점수는 다른 쪽 블록
clear_1p_go
        BRA    clear_4_bytes            ; 71E9 2017

* ---- clear_score_2p: 2P 점수를 지운다
clear_score_2p
        LDX    #other_score             ; 71EB 8e2acc   1P 차례이면 2P 점수는 다른 쪽 블록
        TST    <cur_player              ; 71EE 0d1e     2P 차례이면
        BEQ    clear_2p_go              ; 71F0 2703
        LDX    #score                   ; 71F2 8e297c   현재 블록
clear_2p_go
        BRA    clear_4_bytes            ; 71F5 200b

* ---- clear_hiscore: 최고 점수를 지운다
clear_hiscore
        LDX    #hiscore                 ; 71F7 8e29f0
        BRA    clear_4_bytes            ; 71FA 2006

* ---- clear_all_scores: 1P, 2P, 최고 점수를 모두 지운다
clear_all_scores
        BSR    clear_score_1p           ; 71FC 8de1     1P
        BSR    clear_score_2p           ; 71FE 8deb     2P
        BRA    clear_hiscore            ; 7200 20f5     최고 점수
clear_4_bytes
        CLR    ,X+                      ; 7202 6f80     BCD 4바이트를 0으로
        CLR    ,X+                      ; 7204 6f80
        CLR    ,X+                      ; 7206 6f80
        CLR    ,X                       ; 7208 6f84
        RTS                             ; 720A 39

* ---- task_show_score: 작업 6. 점수를 여덟 자리로 표시한다 (B = 0 모두, 1 1P, 2 2P, 3 이상 최고 점수)
* 색은 작업 3으로 정한 num_color를 쓴다.
task_show_score
        TSTB                            ; 720B 5d
        BEQ    show_all_scores          ; 720C 2708     0: 1P, 2P, 최고 점수 차례로
        CMPB   #$02                     ; 720E c102
        BCS    show_score_1p            ; 7210 2532     1: 1P만
        BEQ    show_score_2p            ; 7212 2743     2: 2P만
        BRA    show_hiscore             ; 7214 2022     나머지: 최고 점수만
show_all_scores
        LDU    #score                   ; 7216 ce297c   1P 점수가 있는 블록을 고른다
        TST    <cur_player              ; 7219 0d1e     2P 차례이면
        BEQ    show_all_1p              ; 721B 2703
        LDU    #other_score             ; 721D ce2acc   다른 쪽 블록
show_all_1p
        LDX    #scr_score1              ; 7220 8e3c9f   1P 자리
        LDB    <num_color               ; 7223 d661
        LBSR   print_score8             ; 7225 17ff11   1P 점수
        LDU    #score                   ; 7228 ce297c   2P 점수가 있는 블록을 고른다
        TST    <cur_player              ; 722B 0d1e     1P 차례이면
        BNE    show_all_2p              ; 722D 2603
        LDU    #other_score             ; 722F ce2acc   다른 쪽 블록
show_all_2p
        LDX    #scr_score2              ; 7232 8e3f1f   2P 자리
        LBSR   print_score8             ; 7235 17ff01   2P 점수
show_hiscore
        LDU    #hiscore                 ; 7238 ce29f0   최고 점수
        LDX    #scr_hiscore             ; 723B 8e3ddf   가운데 자리
        LDB    <num_color               ; 723E d661
        JSR    print_score8             ; 7240 bd7139   여덟 자리로
        RTS                             ; 7243 39
show_score_1p
        LDU    #score                   ; 7244 ce297c   1P 점수가 있는 블록
        TST    <cur_player              ; 7247 0d1e     2P 차례이면
        BEQ    show_1p_go               ; 7249 2703
        LDU    #other_score             ; 724B ce2acc   다른 쪽 블록
show_1p_go
        LDX    #scr_score1              ; 724E 8e3c9f   1P 자리
        LDB    <num_color               ; 7251 d661
        JSR    print_score8             ; 7253 bd7139   여덟 자리로
        RTS                             ; 7256 39
show_score_2p
        LDU    #score                   ; 7257 ce297c   2P 점수가 있는 블록
        TST    <cur_player              ; 725A 0d1e     1P 차례이면
        BNE    show_2p_go               ; 725C 2603
        LDU    #other_score             ; 725E ce2acc   다른 쪽 블록
show_2p_go
        LDX    #scr_score2              ; 7261 8e3f1f   2P 자리
        LDB    <num_color               ; 7264 d661
        JSR    print_score8             ; 7266 bd7139   여덟 자리로
        RTS                             ; 7269 39

* ---- bin_to_digits: 16비트 D를 십진수로 바꿔 숫자 6개를 스택에 남기고 돌아간다
* 일반적인 호출과 다르다: 복귀 주소 자리까지 숫자로 덮어쓰고 JMP ,Y로 돌아가므로,
* 호출한 쪽이 S에서 6바이트(높은 자리부터)를 꺼내 써야 한다.
bin_to_digits
        PSHS   B,A                      ; 726A 3406     바꿀 값: 6,S와 7,S
        CLRA                            ; 726C 4f       합계를 0으로
        CLRB                            ; 726D 5f
        LEAS   <<-6,S                   ; 726E 327a     작업 공간: ,S = 비트 번호, 1-3,S = BCD 합계
        STD    ,S                       ; 7270 ede4     비트 번호와 합계 높은 자리
        STD    <<2,S                    ; 7272 ed62     합계 나머지
bin_bit_loop
        LSR    <<6,S                    ; 7274 6466     낮은 비트부터 하나씩 꺼낸다
        ROR    <<7,S                    ; 7276 6667
        BCC    bin_next_bit             ; 7278 2402     0인 비트는 건너뛴다
        BSR    add_bit_value            ; 727A 8d26     1이면 그 비트의 십진 값을 더한다
bin_next_bit
        INC    ,S                       ; 727C 6ce4     다음 비트
        LDB    ,S                       ; 727E e6e4
        CMPB   #$0F                     ; 7280 c10f     비트 15까지
        BLS    bin_bit_loop             ; 7282 23f0
        LEAS   <<1,S                    ; 7284 3261     비트 번호를 버리면 S가 BCD 합계 3바이트를 가리킨다
        LDY    <<7,S                    ; 7286 10ae67   복귀 주소를 덮어쓰기 전에 꺼내 둔다
        LEAU   <<3,S                    ; 7289 3363     합계 바로 뒤에 숫자 6개를 쓴다
        LDB    #$03                     ; 728B c603     BCD 3바이트
bin_split
        LDA    ,S                       ; 728D a6e4     높은 자리
        LSRA                            ; 728F 44
        LSRA                            ; 7290 44
        LSRA                            ; 7291 44
        LSRA                            ; 7292 44
        ANDA   #$0F                     ; 7293 840f     네 비트만
        STA    ,U+                      ; 7295 a7c0     숫자 하나
        LDA    ,S+                      ; 7297 a6e0     낮은 자리. 읽은 합계는 스택에서 버린다
        ANDA   #$0F                     ; 7299 840f
        STA    ,U+                      ; 729B a7c0     숫자 하나
        DECB                            ; 729D 5a
        BNE    bin_split                ; 729E 26ed     S는 이제 숫자 6개의 처음
        JMP    ,Y                       ; 72A0 6ea4     저장해 둔 복귀 주소로 돌아간다

* ---- add_bit_value: 비트 번호에 해당하는 2의 거듭제곱(BCD 3바이트)을 합계에 더한다
add_bit_value
        LEAU   <<6,S                    ; 72A2 3366     합계의 끝 바로 뒤 (복귀 주소 2바이트만큼 밀림)
        LDB    <<2,S                    ; 72A4 e662     비트 번호
        LSLB                            ; 72A6 58       x 3 = 표 안의 위치
        ADDB   <<2,S                    ; 72A7 eb62
        LEAY   >pow2_bcd,PCR            ; 72A9 318d5f41 2의 거듭제곱 표
        LEAY   B,Y                      ; 72AD 31a5
        LEAY   <<3,Y                    ; 72AF 3123     항목의 끝 바로 뒤
        LDB    #$03                     ; 72B1 c603     3바이트
        CLRA                            ; 72B3 4f       캐리도 0이 된다
add_bit_byte
        LDA    ,-Y                      ; 72B4 a6a2     낮은 자리부터
        ADCA   ,-U                      ; 72B6 a9c2     합계에 더하고
        DAA                             ; 72B8 19       십진 보정
        STA    ,U                       ; 72B9 a7c4
        DECB                            ; 72BB 5a
        BNE    add_bit_byte             ; 72BC 26f6     세 바이트 모두
        RTS                             ; 72BE 39

* ---- print_number: D의 값을 X부터 왼쪽 맞춤으로 쓴다 (색 = num_color, 여섯 칸을 먼저 비운다)
print_number
        JSR    bin_to_digits            ; 72BF bd726a   숫자 6개가 스택에 남는다
        LDB    #$10                     ; 72C2 c610     빈칸 타일
        STB    ,X                       ; 72C4 e784     여섯 칸을 비운다
        STB    <$20,X                   ; 72C6 e78820
        STB    <$40,X                   ; 72C9 e78840   셋째 칸
        STB    <$60,X                   ; 72CC e78860
        STB    >$80,X                   ; 72CF e7890080 다섯째 칸
        STB    >$A0,X                   ; 72D3 e78900a0
        LDA    <num_color               ; 72D7 9661     작업 3으로 정한 색
        STA    >-$400,X                 ; 72D9 a789fc00 여섯 칸을 칠한다
        STA    >-$3E0,X                 ; 72DD a789fc20
        STA    >-$3C0,X                 ; 72E1 a789fc40 셋째 칸
        STA    >-$3A0,X                 ; 72E5 a789fc60
        STA    >-$380,X                 ; 72E9 a789fc80 다섯째 칸
        STA    >-$360,X                 ; 72ED a789fca0
        LDB    #$06                     ; 72F1 c606     숫자 6개
num_skip_zero
        LDA    ,S                       ; 72F3 a6e4     앞에 오는 0은
        BNE    num_put_digit            ; 72F5 2608
        LEAS   <<1,S                    ; 72F7 3261     버린다
        DECB                            ; 72F9 5a
        BNE    num_skip_zero            ; 72FA 26f7     0이 아닌 숫자가 나올 때까지
        STA    ,X                       ; 72FC a784     모두 0이면 0 하나만 쓴다
        RTS                             ; 72FE 39
num_put_digit
        LDA    ,S+                      ; 72FF a6e0     남은 숫자는 0도 쓴다
        STA    ,X                       ; 7301 a784
        LEAX   <$20,X                   ; 7303 308820   오른쪽 칸
        DECB                            ; 7306 5a
        BNE    num_put_digit            ; 7307 26f6     여섯 번째 숫자까지
        RTS                             ; 7309 39

* ---- task_print_color_msg: 색이 든 메시지 표($D21E)의 B번을 쓴다. 작업 $0A, $0C, $0D, $0F의 루틴들이 부른다
* 화면 위치 뒤에 그 줄의 색이 1바이트 들어 있다. 비트 7이 서 있으면 빈칸으로 지운다.
task_print_color_msg
        LDX    #color_msg_table         ; 730A 8ed21e   색이 든 메시지 표
        LSLB                            ; 730D 58       번호 x 2, 비트 7은 캐리로
        BCS    cmsg_erase               ; 730E 2520     비트 7: 지우기
        LDU    B,X                      ; 7310 ee85     메시지의 시작
cmsg_new_pos
        LDX    ,U++                     ; 7312 aec1     화면 위치
        LDB    ,U+                      ; 7314 e6c0     이 줄의 색
cmsg_next_char
        LDA    ,U+                      ; 7316 a6c0     글자 하나
        BEQ    cmsg_advance             ; 7318 2710     0 = 건너뛰기
        CMPA   #$3F                     ; 731A 813f     '?' = 끝
        BEQ    cmsg_done                ; 731C 2711
        CMPA   #$2F                     ; 731E 812f     '/' = 새 위치와 색
        BEQ    cmsg_new_pos             ; 7320 27f0
        SUBA   #$30                     ; 7322 8030     글자 코드 - $30 = 타일 번호
        STA    ,X                       ; 7324 a784     타일
        STB    >-$400,X                 ; 7326 e789fc00 색
cmsg_advance
        LEAX   <$20,X                   ; 732A 308820   오른쪽 칸
        BRA    cmsg_next_char           ; 732D 20e7
cmsg_done
        RTS                             ; 732F 39
cmsg_erase
        LDU    B,X                      ; 7330 ee85     지울 메시지
cmsg_erase_pos
        LDX    ,U++                     ; 7332 aec1     화면 위치
        LDB    ,U+                      ; 7334 e6c0     색
cmsg_erase_char
        LDA    ,U+                      ; 7336 a6c0     글자 수를 세기 위해서만 읽는다
        BEQ    cmsg_erase_adv           ; 7338 2710
        CMPA   #$3F                     ; 733A 813f     '?' = 끝
        BEQ    cmsg_done                ; 733C 27f1
        CMPA   #$2F                     ; 733E 812f     '/' = 새 위치와 색
        BEQ    cmsg_erase_pos           ; 7340 27f0
        LDA    #$10                     ; 7342 8610     빈칸 타일
        STA    ,X                       ; 7344 a784
        STB    >-$400,X                 ; 7346 e789fc00 색
cmsg_erase_adv
        LEAX   <$20,X                   ; 734A 308820   오른쪽 칸
        BRA    cmsg_erase_char          ; 734D 20e7

* ---- task_draw_room: 작업 8. 현재 방(stage)의 배경 전체를 VRAM과 색 RAM에 그린다 (B는 쓰지 않음)
* stage: 0 교실, 1 복도 1, 2 체육관, 3 복도 2, 4 사물함실, 5 식당, 6 교정 (이름은 $D21E 표의 메시지에서 확인).
* 복도(1, 3)는 화면 전체를 그대로, 나머지는 왼쪽 절반만 저장하고 오른쪽은 뒤집어 그린다. 데이터 형식은 room_frame 앞의 설명 참고.
task_draw_room
        LDA    <stage                   ; 734F 9671     복도인가?
        CMPA   #$01                     ; 7351 8101     복도 1
        LBEQ   draw_hallway             ; 7353 102701c2 화면 전체를 그리는 길로
        CMPA   #$03                     ; 7357 8103     복도 2
        LBEQ   draw_hallway             ; 7359 102701bc
        BRA    draw_mirror_room         ; 735D 202a     나머지는 대칭으로 그리는 방

* ---- draw_status_box: 화면 위쪽 가운데에 가로 11칸 x 세로 3칸의 상자 테두리를 그린다 (타일 $B5, 색 $D0)
* 안쪽 한 줄은 얻은 하트가 편지 글자로 바뀌어 채워지는 칸으로 보인다($8D9D 참고).
draw_status_box
        LDU    #scr_box_top             ; 735F ce3d7e   윗줄 왼쪽 끝
        LDD    #$B5D0                   ; 7362 ccb5d0   테두리 타일 $B5, 색 $D0 (스프라이트보다 앞)
        STA    <<-1,U                   ; 7365 a75f     왼쪽 옆면 한 칸
        STA    scr_box_right            ; 7367 b73ebd   오른쪽 옆면 한 칸
        STB    col_box_left             ; 736A f7397d   왼쪽 색
        STB    col_box_right            ; 736D f73abd   오른쪽 색
        BSR    draw_box_row             ; 7370 8d03     윗줄 11칸
        LDU    #scr_box_bottom          ; 7372 ce3d7c   아랫줄. 이어지는 루틴이 그린다

* ---- draw_box_row: U부터 오른쪽으로 테두리 타일 11칸을 그린다 (B = 색)
draw_box_row
        LDA    #$0B                     ; 7375 860b     가로 11칸
        STA    <draw_cnt1               ; 7377 976c
        LDA    #$B5                     ; 7379 86b5     테두리 타일
box_row_cell
        STA    ,U                       ; 737B a7c4     타일
        STB    >-$400,U                 ; 737D e7c9fc00 색
        LEAU   <$20,U                   ; 7381 33c820   오른쪽 칸
        DEC    <draw_cnt1               ; 7384 0a6c
        BNE    box_row_cell             ; 7386 26f3
        RTS                             ; 7388 39
draw_mirror_room
        CLR    heart_fly                ; 7389 7f28d1   방마다 새로 시작하는 게임 상태들을 지운다
        CLR    item_taken               ; 738C 7f28db
        CLR    heart_state              ; 738F 7f2f30
        CLR    letter_req               ; 7392 7f28e6
        LDB    #$64                     ; 7395 c664     얻은 하트가 날아갈 첫 글자 칸의 X좌표
        STB    letter_x                 ; 7397 f728cd
        CLR    unused_28CE              ; 739A 7f28ce   읽는 곳이 없는 변수
        LDU    #garden_frame            ; 739D cee204   교정의 바깥 틀 데이터
        LDX    #$C040                   ; 73A0 8ec040   색 $C0(왼쪽)/$40(오른쪽): 타일 0-255
        LDA    <stage                   ; 73A3 9671     교정인가?
        CMPA   #$06                     ; 73A5 8106
        BEQ    draw_frame               ; 73A7 2706
        LDU    #room_frame              ; 73A9 cee17c   교정이 아니면 건물 안의 공통 틀
        LDX    #$E060                   ; 73AC 8ee060   색 $E0/$60: 타일 256-511
draw_frame
        STX    <draw_attr_l             ; 73AF 9f6e     왼쪽과 오른쪽의 색
        LDY    #blk_frame_sides         ; 73B1 108ed370 바깥 4열씩
        BSR    draw_block_pair          ; 73B5 8d08
        LDY    #blk_frame_top           ; 73B7 108ed378 위쪽 벽의 남은 부분
        BSR    draw_block_pair          ; 73BB 8d02     데이터 포인터 U는 이어진다
        BRA    draw_room_inside         ; 73BD 2036     이어서 방 안쪽을 그린다

* ---- draw_block_pair: U의 타일을 두 자리에 동시에 그린다 (Y = 8바이트 블록 설명)
* 설명: 세로 칸 수, 글자 열 수, 왼쪽 증분, 오른쪽 증분, 왼쪽 시작 VRAM, 오른쪽 시작 VRAM.
* 오른쪽 증분이 음수라서 오른쪽 그림은 화면 끝에서 가운데로 가며 그려져 거울상이 된다(색 비트 7로 타일도 뒤집음).
draw_block_pair
        LDX    #blk_width               ; 73BF 8e29d8   앞의 4바이트를 작업 변수로
        LDA    #$04                     ; 73C2 8604     크기와 증분
blk_load
        LDB    ,Y+                      ; 73C4 e6a0     한 바이트씩 옮긴다
        STB    ,X+                      ; 73C6 e780
        DECA                            ; 73C8 4a
        BNE    blk_load                 ; 73C9 26f9
        LDX    ,Y++                     ; 73CB aea1     왼쪽 시작 위치
        LDY    ,Y                       ; 73CD 10aea4   오른쪽 시작 위치
blk_column
        LDA    <blk_width               ; 73D0 96d8     이 열의 세로 칸 수
        STA    <draw_cnt1               ; 73D2 976c
blk_cell
        LDA    <draw_attr_l             ; 73D4 966e     왼쪽 색
        STA    >-$400,X                 ; 73D6 a789fc00 왼쪽 칸에
        LDA    <draw_attr_r             ; 73DA 966f     오른쪽 색
        STA    >-$400,Y                 ; 73DC a7a9fc00 오른쪽 칸에
        LDB    ,U+                      ; 73E0 e6c0     타일 하나를
        STB    ,X+                      ; 73E2 e780     왼쪽에 쓰고 위 칸으로
        STB    ,Y+                      ; 73E4 e7a0     오른쪽에도 쓴다
        DEC    <draw_cnt1               ; 73E6 0a6c
        BNE    blk_cell                 ; 73E8 26ea     한 열이 끝날 때까지
        LDD    <blk_skip                ; 73EA dcda     다음 열로 가는 증분
        LEAX   A,X                      ; 73EC 3086     왼쪽은 오른쪽으로 한 열
        LEAY   B,Y                      ; 73EE 31a5     오른쪽은 왼쪽으로 한 열
        DEC    <blk_columns             ; 73F0 0ad9
        BNE    blk_column               ; 73F2 26dc     열 수만큼
        RTS                             ; 73F4 39
draw_room_inside
        LDA    <stage                   ; 73F5 9671     교정에는 벽이 없다
        CMPA   #$06                     ; 73F7 8106
        BEQ    room_pick_colors         ; 73F9 2709     교정이면 건너뛴다
        LDD    #$3736                   ; 73FB cc3736   위쪽 벽 두 칸을 다른 타일로 바꿔 좌우 대칭을 깬다
        STA    scr_wall_fix1            ; 73FE b73ed7   오른쪽 벽의 한 칸
        STB    scr_wall_fix2            ; 7401 f73f17   두 칸 오른쪽
room_pick_colors
        LDU    #room_data_ptrs          ; 7404 ced3c0   방별 안쪽 데이터 포인터 표
        LDA    <stage                   ; 7407 9671     교실과
        BEQ    room_high_tiles          ; 7409 2709
        CMPA   #$02                     ; 740B 8102     체육관은 타일 256-511을 쓴다
        BEQ    room_high_tiles          ; 740D 2705
        LDX    #$C040                   ; 740F 8ec040   사물함실, 식당, 교정은 타일 0-255
        BRA    room_draw_blocks         ; 7412 2003
room_high_tiles
        LDX    #$E060                   ; 7414 8ee060   색 $E0/$60: 타일 256-511
room_draw_blocks
        STX    <draw_attr_l             ; 7417 9f6e     왼쪽과 오른쪽의 색
        LDA    <stage                   ; 7419 9671     방 번호로
        LSLA                            ; 741B 48
        LDU    A,U                      ; 741C eec6     안쪽 데이터를 고른다
        LDY    #blk_inside_sides        ; 741E 108ed380 옆쪽 4열씩
        JSR    draw_block_pair          ; 7422 bd73bf
        LDY    #blk_inside_mid          ; 7425 108ed388 가운데 6열씩
        JSR    draw_block_pair          ; 7429 bd73bf   두 블록의 데이터는 이어져 있다
        LDA    <stage                   ; 742C 9671     교실인가?
        BNE    room_check_locker        ; 742E 262b
        JSR    draw_status_box          ; 7430 bd735f   위쪽 표시 상자
        LDX    #scr_class_board         ; 7433 8e3db8   앞쪽 벽 가운데의 판
        LDU    #class_board_tiles       ; 7436 ced398   그 위에 놓을 그림
        LDA    #$0C                     ; 7439 860c     타일 12개
        STA    <draw_cnt1               ; 743B 976c
board_column
        LDA    #$02                     ; 743D 8602     세로 2칸씩
        STA    <draw_cnt2               ; 743F 976d
board_cell
        LDB    #$E0                     ; 7441 c6e0     타일 256-511을 쓰고 좌우를 바로 세우는 색 $E0 (mikie는 $C0)
        STB    >-$400,X                 ; 7443 e789fc00 색
        LDA    ,U+                      ; 7447 a6c0     타일
        STA    ,X+                      ; 7449 a780
        DEC    <draw_cnt1               ; 744B 0a6c     12개를 다 썼으면 끝
        BEQ    board_done               ; 744D 2709
        DEC    <draw_cnt2               ; 744F 0a6d     이 열의 두 번째 칸
        BNE    board_cell               ; 7451 26ee
        LEAX   <$1E,X                   ; 7453 30881e   오른쪽 열로
        BRA    board_column             ; 7456 20e5
board_done
        CLR    <task_busy               ; 7458 0f6a     방 그리기 완료
        RTS                             ; 745A 39
room_check_locker
        LDA    <stage                   ; 745B 9671     사물함실인가?
        CMPA   #$04                     ; 745D 8104
        LBNE   room_check_diner         ; 745F 10260081
        JSR    draw_status_box          ; 7463 bd735f   위쪽 표시 상자
        LDU    #vram_item4_0            ; 7466 ce3cec   왼쪽 물건
        BSR    draw_locker_item         ; 7469 8d0c
        LDU    #vram_item4_2            ; 746B ce3dea   가운데 물건
        BSR    draw_locker_item         ; 746E 8d07
        LDU    #vram_item4_1            ; 7470 ce3eec   오른쪽 물건
        BSR    draw_locker_item         ; 7473 8d02
        BRA    locker_front_cells       ; 7475 2032     이어서 앞에 보일 칸을 정한다

* ---- draw_locker_item: 사물함실의 2x2 물건을 U에 그린다. 두 번째 방문부터 좌우 대칭인 그림으로 바뀐다
draw_locker_item
        LDX    #locker_item_later       ; 7477 8ed3a8   두 번째부터 쓰는 타일
        LDY    #locker_color_later      ; 747A 108ed3b0 두 번째부터 쓰는 색
        LDA    <visits_stage4           ; 747E 968e     사물함실에 들어온 횟수
        CMPA   #$01                     ; 7480 8101     처음인가?
        BHI    draw_2x2                 ; 7482 2207
        LDX    #locker_item_first       ; 7484 8ed3a4   처음에 쓰는 타일
        LDY    #locker_color_first      ; 7487 108ed3ac 처음에 쓰는 색

* ---- draw_2x2: 타일(X)과 색(Y)을 2x2칸으로 U에 그린다
draw_2x2
        LDA    #$02                     ; 748B 8602     글자 열 2개
        STA    <draw_cnt1               ; 748D 976c
d2x2_column
        LDA    #$02                     ; 748F 8602     한 열은 세로 2칸
        STA    <draw_cnt2               ; 7491 976d
d2x2_cell
        LDA    ,Y+                      ; 7493 a6a0     색
        STA    >-$400,U                 ; 7495 a7c9fc00
        LDA    ,X+                      ; 7499 a680     타일
        STA    ,U+                      ; 749B a7c0
        DEC    <draw_cnt2               ; 749D 0a6d
        BNE    d2x2_cell                ; 749F 26f2
        LEAU   <$1E,U                   ; 74A1 33c81e   오른쪽 열의 아래 칸으로
        DEC    <draw_cnt1               ; 74A4 0a6c
        BNE    d2x2_column              ; 74A6 26e7     두 열 모두
        RTS                             ; 74A8 39
locker_front_cells
        LDU    #col_locker1             ; 74A9 ce38c9   스프라이트가 뒤로 숨을 칸들을 정한다
        LDA    #$06                     ; 74AC 8606     가로 6칸
        BSR    set_front_row            ; 74AE 8d27
        LDU    #col_locker2             ; 74B0 ce3a89   오른쪽의 같은 높이
        LDA    #$06                     ; 74B3 8606     가로 6칸
        BSR    set_front_row            ; 74B5 8d20
        LDU    #col_locker3             ; 74B7 ce392f   가운데 높이의 왼쪽
        LDA    #$04                     ; 74BA 8604     가로 4칸
        BSR    set_front_row            ; 74BC 8d19
        LDU    #col_locker4             ; 74BE ce3a6f   가운데 높이의 오른쪽
        LDA    #$04                     ; 74C1 8604     가로 4칸
        BSR    set_front_row            ; 74C3 8d12
        LDA    <loops_done              ; 74C5 9683     첫 회인가?
        BEQ    locker_done              ; 74C7 270b     첫 회에는 가운데 물건을 남긴다
        LDX    #scr_locker_mid          ; 74C9 8e3de7   두 번째 회부터는
        LDD    #$EAEA                   ; 74CC cceaea   바닥 타일 $EA로 덮어 없앤다
        STD    ,X                       ; 74CF ed84
        STD    <$20,X                   ; 74D1 ed8820   오른쪽 두 칸도
locker_done
        CLR    <task_busy               ; 74D4 0f6a     방 그리기 완료
        RTS                             ; 74D6 39

* ---- set_front_row: U의 색 칸부터 오른쪽으로 A칸을 스프라이트보다 앞에 보이게 한다
* 첫 칸의 색을 읽어 비트 4를 세운 값을 모든 칸에 쓴다(같은 속성이라고 가정).
set_front_row
        LDB    ,U                       ; 74D7 e6c4     첫 칸의 색 속성
        ORB    #$10                     ; 74D9 ca10     비트 4 = 스프라이트보다 앞
front_row_cell
        STB    ,U                       ; 74DB e7c4
        LEAU   <$20,U                   ; 74DD 33c820   오른쪽 칸
        DECA                            ; 74E0 4a
        BNE    front_row_cell           ; 74E1 26f8     A칸
        RTS                             ; 74E3 39
room_check_diner
        LDA    <stage                   ; 74E4 9671     식당인가?
        CMPA   #$05                     ; 74E6 8105
        BNE    room_plain_done          ; 74E8 2629
        JSR    draw_status_box          ; 74EA bd735f   위쪽 표시 상자
        LDU    #vram_item5_0            ; 74ED ce3ce9   왼쪽 식탁 위
        BSR    draw_diner_item          ; 74F0 8d0d
        LDU    #vram_item5_2            ; 74F2 ce3eb0   가운데 식탁 위
        BSR    draw_diner_item          ; 74F5 8d08
        LDU    #vram_item5_1            ; 74F7 ce3ee9   오른쪽 식탁 위
        BSR    draw_diner_item          ; 74FA 8d03
        CLR    <task_busy               ; 74FC 0f6a     방 그리기 완료
        RTS                             ; 74FE 39

* ---- draw_diner_item: 식당 식탁 위의 2x2 물건을 U에 그린다. 두 번째 방문부터 타일이 바뀐다
draw_diner_item
        LDX    #diner_item_later        ; 74FF 8ed3b8   두 번째부터 쓰는 타일
        LDA    <visits_room5            ; 7502 968f     식당에 들어온 횟수
        CMPA   #$01                     ; 7504 8101     처음인가?
        BHI    diner_item_go            ; 7506 2203
        LDX    #diner_item_first        ; 7508 8ed3b4   처음에 쓰는 타일
diner_item_go
        LDY    #diner_item_colors       ; 750B 108ed3bc 왼쪽 반과 오른쪽 반을 서로 뒤집는 색
        JSR    draw_2x2                 ; 750F bd748b   2x2칸으로 그린다
        RTS                             ; 7512 39
room_plain_done
        JSR    draw_status_box          ; 7513 bd735f   체육관과 교정은 표시 상자만 더한다
        CLR    <task_busy               ; 7516 0f6a     방 그리기 완료
        RTS                             ; 7518 39
draw_hallway
        LDA    <stage                   ; 7519 9671     어느 복도인가?
        CMPA   #$01                     ; 751B 8101
        BNE    hall2_color              ; 751D 2604
        LDA    #$E0                     ; 751F 86e0     복도 1: 색 $E0
        BRA    hall_draw                ; 7521 2002
hall2_color
        LDA    #$60                     ; 7523 8660     복도 2: 색 $60. 비트 7이 달라 타일이 좌우로 뒤집힌다
hall_draw
        STA    <draw_attr_l             ; 7525 976e     화면 전체를 한 색으로
        STA    <draw_attr_r             ; 7527 976f     두 자리가 같으므로 양쪽에 같은 값
        LDU    #room_data_ptrs          ; 7529 ced3c0   방별 데이터 포인터 표
        LDA    <stage                   ; 752C 9671     방 번호로
        LSLA                            ; 752E 48
        LDU    A,U                      ; 752F eec6     28 x 28칸 데이터
        LDY    #blk_hallway             ; 7531 108ed390 왼쪽과 오른쪽 시작이 같은 블록 설명
        LBSR   draw_block_pair          ; 7535 17fe87   화면 전체를 그린다
        JSR    draw_status_box          ; 7538 bd735f   위쪽 표시 상자
        LDA    <stage                   ; 753B 9671     스프라이트가 뒤로 숨을 칸
        CMPA   #$01                     ; 753D 8101     복도마다 자리가 다르다
        BNE    hall2_front              ; 753F 260a
        LDU    #col_hall1_front         ; 7541 ce390b   복도 1에서 앞에 보일 자리
hall_front_cells
        LDA    #$04                     ; 7544 8604     가로 4칸
        BSR    set_front_row            ; 7546 8d8f
        CLR    <task_busy               ; 7548 0f6a     방 그리기 완료
        RTS                             ; 754A 39
hall2_front
        LDU    #col_hall2_front         ; 754B ce3a94   복도 2
        BRA    hall_front_cells         ; 754E 20f4

* ---- task_show_lives: 작업 9와 $0B. 남은 마이키 수를 점수 아래에 그린다
* 지금 쓰는 한 명을 뺀 수를 2x2 아이콘으로 네 개까지 그리고, 다섯부터는 아이콘 하나와 숫자로 쓴다.
task_show_lives
        LDX    #scr_lives               ; 7550 8e3c5d   표시 자리
        LDB    #$08                     ; 7553 c608     가로 8칸
        PSHS   B                        ; 7555 3404     횟수를 스택에 둔다
        LDD    #$1010                   ; 7557 cc1010   빈칸 두 개
lives_clear
        STD    ,X                       ; 755A ed84     세로 두 칸을 비운다
        LEAX   <$20,X                   ; 755C 308820   오른쪽 열
        DEC    ,S                       ; 755F 6ae4
        BNE    lives_clear              ; 7561 26f7     8열
        LEAS   <<1,S                    ; 7563 3261     스택 정리
        LDB    <player_state            ; 7565 d670     남은 수 (지금 쓰는 한 명 포함)
        CMPB   #$01                     ; 7567 c101
        BLS    lives_done               ; 7569 232d     여분이 없으면 끝
        DECB                            ; 756B 5a       지금 쓰는 한 명을 뺀다
        CMPB   #$04                     ; 756C c104     아이콘은 네 개까지
        BHI    lives_as_number          ; 756E 220d     그보다 많으면 숫자로
        PSHS   B                        ; 7570 3404     그릴 아이콘 수
        LDX    #scr_lives               ; 7572 8e3c5d
lives_icon_loop
        BSR    draw_life_icon           ; 7575 8d22     아이콘 하나 (X는 오른쪽으로 진행)
        DEC    ,S                       ; 7577 6ae4
        BNE    lives_icon_loop          ; 7579 26fa     남은 수만큼
        PULS   B,PC                     ; 757B 3584
lives_as_number
        LDX    #scr_lives               ; 757D 8e3c5d   아이콘은 하나만
        BSR    draw_life_icon           ; 7580 8d17
        LDA    <num_color               ; 7582 9661     숫자 색을 잠시 바꾼다
        PSHS   U,Y,A                    ; 7584 3462     원래 색과 레지스터 보관
        LDA    #$C0                     ; 7586 86c0     표시 색 $C0
        STA    <num_color               ; 7588 9761
        LDX    #scr_lives_num           ; 758A 8e3c9d   아이콘 오른쪽
        LDB    <player_state            ; 758D d670     남은 수에서
        DECB                            ; 758F 5a       지금 쓰는 한 명을 뺀 수
        CLRA                            ; 7590 4f
        JSR    print_number             ; 7591 bd72bf   왼쪽 맞춤 숫자
        PULS   A,Y,U                    ; 7594 3562     숫자 색을 되돌린다
        STA    <num_color               ; 7596 9761
lives_done
        RTS                             ; 7598 39

* ---- draw_life_icon: 2x2 아이콘 하나를 X에 그린다
draw_life_icon
        LDD    #$7464                   ; 7599 cc7464   왼쪽 열 타일
        BSR    put_tile_pair            ; 759C 8d03
        LDD    #$7565                   ; 759E cc7565   오른쪽 열 타일. 이어지는 코드가 쓴다

* ---- put_tile_pair: 세로로 이웃한 두 칸에 A, B를 쓰고 오른쪽 열로 옮긴다
put_tile_pair
        STD    ,X                       ; 75A1 ed84     아래 칸 A, 위 칸 B
        LEAX   <$20,X                   ; 75A3 308820   오른쪽 열
        RTS                             ; 75A6 39

* ---- task_show_credit: 작업 $0A. "CREDIT n" 또는 "FREE PLAY"를 쓴다
task_show_credit
        LDB    #$04                     ; 75A7 c604     메시지 4 = "FREE PLAY"
        LDA    <free_play               ; 75A9 9640     무료 플레이 설정이면
        LBNE   task_print_color_msg     ; 75AB 1026fd5b 그 글자만 쓰고 끝
        CLRB                            ; 75AF 5f       메시지 0 = "CREDIT"
        JSR    task_print_color_msg     ; 75B0 bd730a
        CLRA                            ; 75B3 4f
        LDB    <credits                 ; 75B4 d623     크레딧 수
        LDX    #scr_credit_num          ; 75B6 8e3f40   글자 오른쪽
        JMP    print_number             ; 75B9 7e72bf   왼쪽 맞춤 숫자로

* ---- task_show_step: 작업 $0C. "STEP n"과 방 이름을 쓴다 (n = loops_done + 1)
task_show_step
        LDB    #$02                     ; 75BC c602     메시지 2 = "STEP"
        JSR    task_print_color_msg     ; 75BE bd730a
        LDX    #scr_step_num            ; 75C1 8e3f5e   글자 오른쪽
        LDA    <num_color               ; 75C4 9661     숫자 색을 잠시 바꾼다
        STA    <draw_cnt1               ; 75C6 976c
        LDA    #$C0                     ; 75C8 86c0     표시 색 $C0
        STA    <num_color               ; 75CA 9761
        CLRA                            ; 75CC 4f
        LDB    <loops_done              ; 75CD d683     끝낸 회차 수
        ADDD   #$0001                   ; 75CF c30001   1부터 세어 보여 준다
        PSHS   U,Y                      ; 75D2 3460     숫자 출력이 레지스터를 바꾸므로 보관
        JSR    print_number             ; 75D4 bd72bf   왼쪽 맞춤 숫자
        PULS   Y,U                      ; 75D7 3560
        LDB    <stage                   ; 75D9 d671     방 번호
        ADDB   #$0A                     ; 75DB cb0a     메시지 $0A부터가 방 이름
        JSR    task_print_color_msg     ; 75DD bd730a   방 이름
        LDA    <draw_cnt1               ; 75E0 966c     숫자 색을 되돌린다
        STA    <num_color               ; 75E2 9761
        RTS                             ; 75E4 39

* ---- task_show_ranking: 작업 $0D. 순위표 5항목(이름, STEP, 점수)을 모두 쓴다
task_show_ranking
        LDB    #$01                     ; 75E5 c601     메시지 1 = 등수와 머리글
        JSR    task_print_color_msg     ; 75E7 bd730a
        LDB    #$05                     ; 75EA c605     메시지 5 = "SCORE RANKING"
        JSR    task_print_color_msg     ; 75EC bd730a
        LDB    #$05                     ; 75EF c605     다섯 항목
        STB    <draw_cnt1               ; 75F1 d76c
        CLR    <draw_cnt2               ; 75F3 0f6d     항목 번호 0부터
rank_loop
        LDA    <draw_cnt2               ; 75F5 966d     항목 번호 x 5
        LSLA                            ; 75F7 48
        LSLA                            ; 75F8 48
        ADDA   <draw_cnt2               ; 75F9 9b6d     = 설명 표의 위치
        LDY    #rank_rows               ; 75FB 108ed3ce 항목별 설명 표
        LEAY   A,Y                      ; 75FF 31a6
        LDU    ,Y++                     ; 7601 eea1     순위 항목의 주소
        LDX    ,Y++                     ; 7603 aea1     이름을 쓸 화면 위치
        LDB    ,Y                       ; 7605 e6a4     이 줄의 색
        STB    >-$400,X                 ; 7607 e789fc00 이름 세 칸을 칠한다
        STB    >-$3E0,X                 ; 760B e789fc20
        STB    >-$3C0,X                 ; 760F e789fc40
        LDA    ,U+                      ; 7613 a6c0     이름 첫 글자
        STA    ,X                       ; 7615 a784
        LDA    ,U+                      ; 7617 a6c0     둘째 글자
        STA    <$20,X                   ; 7619 a78820
        LDA    ,U+                      ; 761C a6c0     셋째 글자
        STA    <$40,X                   ; 761E a78840
        LEAX   >$80,X                   ; 7621 30890080 이름에서 한 칸 띄운다
        BSR    print_rank_step          ; 7625 8d0d     STEP 숫자 네 자리
        LEAX   <$20,X                   ; 7627 308820   한 칸 띄우고
        JSR    print_score8             ; 762A bd7139   점수 여덟 자리
        INC    <draw_cnt2               ; 762D 0c6d     다음 항목
        DEC    <draw_cnt1               ; 762F 0a6c
        BNE    rank_loop                ; 7631 26c2     다섯 번
        RTS                             ; 7633 39

* ---- print_rank_step: 순위 항목의 STEP 값(2바이트)을 오른쪽 맞춤 네 자리로 쓴다 (U = 값, B = 색, U += 2)
* 낮은 바이트가 7 미만이면 값 + 1. 7 이상이면 (높은 바이트 x 5) + 낮은 바이트 - 5로 바꾸는데,
* 순위표에 저장되는 것은 0과 loops_done이므로($6AEF) STEP 8이 2로 표시된다. 옛 번호 체계가 남은 원작 버그로 보인다.
* 낮은 바이트가 10 이상이면 높은 바이트를 하나 빼는데, 0에서 빼면 $FF가 되어 1280 같은 값이 나온다.
print_rank_step
        PSHS   U,Y,B                    ; 7634 3464     색은 나중에 스택에서 꺼내 쓴다
        CLRA                            ; 7636 4f
        LDB    <<1,U                    ; 7637 e641     낮은 바이트
        CMPB   #$07                     ; 7639 c107     7 미만이면 그대로 쓴다
        BCS    rank_step_print          ; 763B 2513
        LDA    ,U+                      ; 763D a6c0     높은 바이트
        CMPB   #$0A                     ; 763F c10a     낮은 바이트가 10 이상이면
        BCS    rank_step_mul            ; 7641 2501
        DECA                            ; 7643 4a       높은 바이트에서 하나 뺀다
rank_step_mul
        LDB    #$05                     ; 7644 c605     한 단위를 5로 센다
        MUL                             ; 7646 3d
        PSHS   B,A                      ; 7647 3406     곱한 값 보관
        LDB    ,U+                      ; 7649 e6c0     낮은 바이트
        SUBB   #$06                     ; 764B c006     6을 빼고
        CLRA                            ; 764D 4f
        ADDD   ,S++                     ; 764E e3e1     곱한 값과 더한다
rank_step_print
        ADDD   #$0001                   ; 7650 c30001   1부터 센다
        JSR    bin_to_digits            ; 7653 bd726a   숫자 6개가 스택에 남는다
        LEAS   <<2,S                    ; 7656 3262     네 자리만 쓰므로 앞의 둘은 버린다
        LDB    <<4,S                    ; 7658 e664     보관해 둔 색
        LEAU   ,S                       ; 765A 33e4     숫자들을 가리킨다
        PSHS   X                        ; 765C 3410     나중에 0을 지우려고 위치 보관
        LDB    #$04                     ; 765E c604     네 자리
rank_step_digit
        LDA    ,U+                      ; 7660 a6c0     숫자
        STA    ,X                       ; 7662 a784
        LEAX   <$20,X                   ; 7664 308820   오른쪽 칸
        DECB                            ; 7667 5a
        BNE    rank_step_digit          ; 7668 26f6
        PULS   X                        ; 766A 3510     다시 첫 자리로
        LEAS   <<4,S                    ; 766C 3264     숫자 네 개를 스택에서 버린다
        LDB    #$04                     ; 766E c604
rank_step_blank
        TST    ,X                       ; 7670 6d84     앞에 오는 0을
        BNE    rank_step_color          ; 7672 260a
        LDA    #$10                     ; 7674 8610     빈칸으로 바꾼다
        STA    ,X                       ; 7676 a784
        LEAX   <$20,X                   ; 7678 308820   0인 자리는 색을 칠하지 않는다
        DECB                            ; 767B 5a
        BNE    rank_step_blank          ; 767C 26f2
rank_step_color
        LDA    ,S                       ; 767E a6e4     스택에 둔 색
rank_color_loop
        TSTB                            ; 7680 5d       남은 자리만
        BEQ    rank_step_done           ; 7681 270a
        STA    >-$400,X                 ; 7683 a789fc00 칠한다
        LEAX   <$20,X                   ; 7687 308820   오른쪽 칸
        DECB                            ; 768A 5a
        BRA    rank_color_loop          ; 768B 20f3
rank_step_done
        PULS   B,Y,U                    ; 768D 3564     U는 STEP 값의 처음
        LEAU   <<2,U                    ; 768F 3342     점수로 넘어간다
        RTS                             ; 7691 39

* ---- task_show_bonus: 작업 $0F. 추가 마이키를 주는 점수를 안내한다 (제목 화면)
* dsw2의 보너스 설정에 따라 "1ST BONUS AFTER n PTS"와, 되풀이가 있으면 "AND BONUS EVERY n PTS"를 쓴다.
* 메시지의 글자 0 자리는 건너뛰므로 숫자를 먼저 써도 지워지지 않는다.
task_show_bonus
        TST    <bonus_repeat            ; 7692 0d44     보너스가 되풀이되는 설정인가?
        BNE    bonus_show_both          ; 7694 261d
        LDX    cmsg_bonus_first         ; 7696 bed405   메시지 6의 화면 위치
        LEAX   >$1C0,X                  ; 7699 308901c0 14칸 오른쪽이 숫자 자리
        LDU    #draw_cnt1               ; 769D ce296c   임시 숫자 4바이트
        LDD    <extend_first            ; 76A0 dc48     첫 보너스 점수의 높은 네 자리
        STD    <draw_cnt1               ; 76A2 dd6c
        CLR    <draw_attr_l             ; 76A4 0f6e     낮은 네 자리는 0
        CLR    <draw_attr_r             ; 76A6 0f6f
        LDB    #$C0                     ; 76A8 c6c0     숫자 색
        JSR    print_score8             ; 76AA bd7139   여덟 자리로
        LDB    #$06                     ; 76AD c606     메시지 6 = "1ST BONUS AFTER ... PTS"
        JSR    task_print_color_msg     ; 76AF bd730a
        RTS                             ; 76B2 39
bonus_show_both
        LDX    cmsg_bonus_first         ; 76B3 bed405   첫 보너스도 같은 자리에
        LEAX   >$1C0,X                  ; 76B6 308901c0 14칸 오른쪽
        LDU    #draw_cnt1               ; 76BA ce296c   임시 숫자 4바이트
        LDD    <extend_first            ; 76BD dc48     첫 보너스 점수
        STD    <draw_cnt1               ; 76BF dd6c
        CLR    <draw_attr_l             ; 76C1 0f6e     낮은 네 자리는 0
        CLR    <draw_attr_r             ; 76C3 0f6f
        LDB    #$C0                     ; 76C5 c6c0     숫자 색
        JSR    print_score8             ; 76C7 bd7139
        LDX    cmsg_bonus_every         ; 76CA bed3e7   메시지 7의 화면 위치
        LEAX   >$1C0,X                  ; 76CD 308901c0 14칸 오른쪽
        LDU    #draw_cnt1               ; 76D1 ce296c   임시 숫자 4바이트
        LDD    <extend_step             ; 76D4 dc45     보너스 간격의 높은 네 자리
        STD    <draw_cnt1               ; 76D6 dd6c
        CLR    <draw_attr_l             ; 76D8 0f6e     낮은 네 자리는 0
        CLR    <draw_attr_r             ; 76DA 0f6f
        LDB    #$C0                     ; 76DC c6c0     숫자 색
        JSR    print_score8             ; 76DE bd7139   여덟 자리로
        LDB    #$07                     ; 76E1 c607     메시지 7은 끝 표시가 없어 메시지 6까지 이어서 쓴다
        JSR    task_print_color_msg     ; 76E3 bd730a
        RTS                             ; 76E6 39

* ---- task_calc_aim: 작업 $10. 물건을 목표로 날려 보낼 X, Y 속도를 구한다 (나눗셈이 느려서 IRQ 밖에서 계산)
* 입력: aim_from/aim_to 좌표와 거리, $3101 = 던져지는 객체(+$10). 결과는 객체의 X속도(+$0E)와 Y속도(+$10).
* 직선거리를 ((dx + dy)^2 - dx x dy) / (dx + dy)로 어림하고, 속도 = 거리 x 512 / 직선거리, 곧 한 프레임에 약 2픽셀이다.
task_calc_aim
        LDX    aim_shot                 ; 76E7 be3101   속도를 받을 객체
        LDD    aim_dx                   ; 76EA fc310e   A = 가로 거리, B = 세로 거리
        ADDA   aim_dy                   ; 76ED bb310f   두 거리의 합
        STA    aim_sum                  ; 76F0 b73110   나중에 제수로 쓴다
        LDA    aim_dx                   ; 76F3 b6310e   가로 거리 x 세로 거리
        MUL                             ; 76F6 3d
        STD    aim_product              ; 76F7 fd3111   곱을 보관
        LDA    aim_sum                  ; 76FA b63110   합의 제곱
        LDB    aim_sum                  ; 76FD f63110
        MUL                             ; 7700 3d
        SUBD   aim_product              ; 7701 b33111   제곱에서 곱을 뺀다
        TFR    D,U                      ; 7704 1f03     피제수
        CLRA                            ; 7706 4f       제수 = 거리의 합
        LDB    aim_sum                  ; 7707 f63110
        JSR    divide16                 ; 770A bd7753   직선거리의 근삿값
        STD    aim_length               ; 770D fd3113   두 속도 계산에 함께 쓴다
        CLRB                            ; 7710 5f       가로 거리 x 512
        LDA    aim_dx                   ; 7711 b6310e
        LSLA                            ; 7714 48       256배한 값을 다시 2배
        TFR    D,U                      ; 7715 1f03     피제수
        LDD    aim_length               ; 7717 fc3113   직선거리로 나눈다
        JSR    divide16                 ; 771A bd7753
        STD    <<-2,X                   ; 771D ed1e     X속도(8.8 고정 소수점)의 크기
        CLRB                            ; 771F 5f       세로 거리 x 512
        LDA    aim_dy                   ; 7720 b6310f
        LSLA                            ; 7723 48       256배한 값을 다시 2배
        TFR    D,U                      ; 7724 1f03     피제수
        LDD    aim_length               ; 7726 fc3113   직선거리로 나눈다
        JSR    divide16                 ; 7729 bd7753
        STD    ,X                       ; 772C ed84     Y속도의 크기
        LDA    aim_to_x                 ; 772E b6310c   목표가 오른쪽에 있으면
        CMPA   aim_from_x               ; 7731 b1310a
        BHI    aim_fix_y                ; 7734 2209     양수 그대로
        LDD    <<-2,X                   ; 7736 ec1e     왼쪽이면
        COMA                            ; 7738 43       부호를 바꾼다
        COMB                            ; 7739 53
        ADDD   #$0001                   ; 773A c30001
        STD    <<-2,X                   ; 773D ed1e     왼쪽으로 가는 속도
aim_fix_y
        LDA    aim_to_y                 ; 773F b6310d   목표가 위에 있으면
        CMPA   aim_from_y               ; 7742 b1310b
        BHI    aim_done                 ; 7745 2209     양수 그대로
        LDD    ,X                       ; 7747 ec84     아래이면
        COMA                            ; 7749 43       부호를 바꾼다
        COMB                            ; 774A 53
        ADDD   #$0001                   ; 774B c30001
        STD    ,X                       ; 774E ed84     아래로 가는 속도
aim_done
        CLR    <task_busy               ; 7750 0f6a     기다리는 IRQ 쪽에 계산이 끝났음을 알린다
        RTS                             ; 7752 39

* ---- divide16: U를 D로 나눈 몫을 D로 돌려준다 (부호 없는 16비트, 제수가 0이면 0)
* 제수를 맨 위 비트까지 밀어 올린 뒤 한 자리씩 내리며 빼는 나눗셈이다.
divide16
        CMPD   #$0000                   ; 7753 10830000 0으로 나누기는
        BEQ    task_nothing             ; 7757 2739     0을 돌려주고 끝낸다
        CLR    div_bits                 ; 7759 7f3107   자리 수
        CLR    div_quot                 ; 775C 7f3108   몫의 높은 바이트
div_normalize
        INC    div_bits                 ; 775F 7c3107   제수를 밀어 올린 횟수
        LSLB                            ; 7762 58       16비트 왼쪽 밀기
        ROLA                            ; 7763 49
        BCC    div_normalize            ; 7764 24f9     맨 위 비트가 넘칠 때까지
        RORA                            ; 7766 46       넘친 비트를 한 칸 되돌린다
        RORB                            ; 7767 56
        STD    div_den                  ; 7768 fd3105   맨 위로 맞춘 제수
        TFR    U,D                      ; 776B 1f30     피제수
        CLR    div_quot_lo              ; 776D 7f3109   몫의 낮은 바이트
div_step
        LSL    div_quot_lo              ; 7770 783109   몫을 한 자리 올린다
        ROL    div_quot                 ; 7773 793108   높은 바이트까지
        CMPD   div_den                  ; 7776 10b33105 뺄 수 있나?
        BCS    div_next                 ; 777A 2506     없으면 이 자리는 0
        SUBD   div_den                  ; 777C b33105   나머지에서 뺀다
        INC    div_quot_lo              ; 777F 7c3109   이 자리는 1
div_next
        DEC    div_bits                 ; 7782 7a3107   남은 자리
        BEQ    div_result               ; 7785 2708
        LSR    div_den                  ; 7787 743105   제수를 한 자리 내린다
        ROR    div_den_lo               ; 778A 763106   낮은 바이트까지
        BRA    div_step                 ; 778D 20e1
div_result
        LDD    div_quot                 ; 778F fc3108   몫

* ---- task_nothing: 작업 $0E. 아무 일도 하지 않는다 (나눗셈의 RTS를 함께 쓴다)
task_nothing
        RTS                             ; 7792 39

* ---- init_room_objects: 방에 들어갈 때 방 번호에 맞는 배치 루틴을 실행한다
* 난이도 단계가 홀수이면 $31E0, $31E2, $31E4, $31E6에 1을 넣는다: 경과 시간의 시작값과 난이도 항목 보정값이 커진다.
init_room_objects
        LDX    #stage_timer             ; 7793 8e31e0   방 경과 시간과 그 뒤의 보정값들
        LDA    <round_level             ; 7796 9673     난이도 단계의
        LSRA                            ; 7798 44       비트 0
        BCC    room_init_jump           ; 7799 2408     짝수이면 0 그대로
        LDD    #$0104                   ; 779B cc0104   1을 네 군데에
odd_level_loop
        STA    ,X++                     ; 779E a781     한 바이트 걸러 쓴다
        DECB                            ; 77A0 5a
        BNE    odd_level_loop           ; 77A1 26fb     네 번
room_init_jump
        LDX    #room_init_tbl           ; 77A3 8ed423   방별 배치 루틴 표
        LDA    <stage                   ; 77A6 9671     방 번호로 고른다
        LSLA                            ; 77A8 48
        JMP    [A,X]                    ; 77A9 6e96     그 루틴으로

* ---- room0_init: 교실 배치. 선생님으로 보이는 추격자(obj1), 앉은 학생 9명(obj2-obj10), 객체 16을 놓는다
room0_init
        LDU    #room0_level             ; 77AB ced471   쉬운 난이도의 시작 단계 표
        LDA    IO_DSW2                  ; 77AE b62501   난이도 스위치를 직접 읽는다
        COMA                            ; 77B1 43       ON이 1이 되게 뒤집는다
        ANDA   #$40                     ; 77B2 8440     난이도 스위치의 위쪽 비트
        BEQ    room0_set_level          ; 77B4 2703
        LDU    #room0_level_hard        ; 77B6 ced477   켜져 있으면 어려운 표
room0_set_level
        LDA    <loops_done              ; 77B9 9683     바퀴 수가 늘수록 어려워진다
        CMPA   #$06                     ; 77BB 8106     표는 6항목이므로
        BCS    room0_level_go           ; 77BD 2502
        LDA    #$05                     ; 77BF 8605     그 뒤로는 마지막 값을 쓴다
room0_level_go
        LDB    A,U                      ; 77C1 e6c6     이번 방의 시작 난이도
        STB    <chase_level             ; 77C3 d774     다른 방은 round_level을 그대로 쓴다
        TST    <retry_flag              ; 77C5 0d82     이 방을 다시 시작하는 것인가?
        BNE    room0_students           ; 77C7 2618     그렇다면 추격자는 새로 놓지 않는다
        CLR    <chase_delay             ; 77C9 0f89     ?추격자 관련 시간값을 0으로
        LDX    #obj1_on                 ; 77CB 8e2c38   추격자
        LDB    #$01                     ; 77CE c601     항목 1 = 평소 속도
        LDY    #level_tbl_room0         ; 77D0 108eedac 교실의 난이도별 값 표
        JSR    level_param              ; 77D4 bdadb9   난이도에 맞는 속도 번호
        ORB    #$20                     ; 77D7 ca20     비트 5-7 = 캐릭터 종류 1
        STB    <$27,X                   ; 77D9 e78827   +$27에 종류와 속도를 함께 둔다
        LDU    #room0_chaser1           ; 77DC ced4d7   추격자의 초기값
        BSR    load_object              ; 77DF 8d30     두 스프라이트까지 채운다
room0_students
        BSR    load_class_students      ; 77E1 8d47     학생 9명
        JSR    init_student_params      ; 77E3 bd7b3f   학생이 가진 하트 등을 정한다
        LDU    #room0_prop16            ; 77E6 ced5df   객체 16의 초기값
        LDX    #obj16_on                ; 77E9 8e2f80   앉은 자리 근처의 가구로 보임
        JSR    load_object              ; 77EC bd7811   두 스프라이트까지 채운다
        LDD    #$441A                   ; 77EF cc441a   주인공이 처음 앉는 자리의 좌표 (X $44, Y $1A)
        STD    end_step                 ; 77F2 fd2c20   학생의 +$20/+$21과 같은 뜻으로 쓴다
        LDU    #room0_throw_delay       ; 77F5 ced431   쉬운 난이도의 첫 던지기 대기 시간
        LDA    IO_DSW2                  ; 77F8 b62501   난이도 스위치
        COMA                            ; 77FB 43
        ANDA   #$40                     ; 77FC 8440     위쪽 비트
        BEQ    room0_throw_time         ; 77FE 2703
        LDU    #room0_throw_delay_hard  ; 7800 ced434   켜져 있으면 짧은 표
room0_throw_time
        LDA    <loops_done              ; 7803 9683     바퀴 수로 고른다
        CMPA   #$03                     ; 7805 8103     표는 3항목이므로
        BCS    room0_throw_go           ; 7807 2502
        LDA    #$02                     ; 7809 8602     그 뒤로는 마지막 값
room0_throw_go
        LDB    A,U                      ; 780B e6c6     16프레임 단위
        STB    enemy_throw_timer        ; 780D f731d9   선생님이 처음 던지기까지의 시간
        RTS                             ; 7810 39

* ---- load_object: U의 22바이트로 객체 X를 채운다. +0부터 18바이트, 이어서 두 번째 스프라이트의 위치와 타일
load_object
        LDA    #$12                     ; 7811 8612     앞의 18바이트는
load_obj_byte
        LDB    ,U+                      ; 7813 e6c0     그대로 복사
        STB    ,X+                      ; 7815 e780
        DECA                            ; 7817 4a
        BNE    load_obj_byte            ; 7818 26f9
        LEAX   <$16,X                   ; 781A 308816   두 번째 스프라이트(+$28)로
        INC    ,X                       ; 781D 6c84     사용 중으로

* ---- load_sprite: U의 (X, Y, 타일, 속성) 4바이트를 스프라이트 X에 넣는다
load_sprite
        LDD    ,U++                     ; 781F ecc1     위치
        STA    <<4,X                    ; 7821 a704     X
        STB    <<6,X                    ; 7823 e706     Y
        LDD    ,U                       ; 7825 ecc4     타일과 속성
        STD    <<8,X                    ; 7827 ed08
        RTS                             ; 7829 39

* ---- load_class_students: 교실의 학생 9명을 놓는다
load_class_students
        LDY    #seat_pos                ; 782A 108ed8e9 학생 9명의 자리 좌표
        LDU    #room0_seat_objs         ; 782E ced613   학생 9명의 초기값, 28바이트씩
        LDX    #obj2_on                 ; 7831 8e2c70   첫 학생

* ---- load_nine_objects: X부터 객체 9개를 채운다 (Y = 자리 좌표 표, U = 28바이트 초기값)
load_nine_objects
        LDA    #$09                     ; 7834 8609     아홉 명
        STA    <tmp_51                  ; 7836 9751
load_nine_loop
        BSR    load_seated_object       ; 7838 8d08     한 명
        LEAX   <$10,X                   ; 783A 308810   다음 객체로 (두 번째 스프라이트 +$28에서 $10 뒤)
        DEC    <tmp_51                  ; 783D 0a51
        BNE    load_nine_loop           ; 783F 26f7
        RTS                             ; 7841 39

* ---- load_seated_object: 객체 하나를 초기값 28바이트와 자리 좌표로 채운다. X는 두 번째 스프라이트에서 끝난다
load_seated_object
        LDD    ,Y++                     ; 7842 eca1     자리 좌표 (X, Y)
        DECB                            ; 7844 5a       저장할 때는 Y를 1 줄인다
        STD    <$20,X                   ; 7845 ed8820   +$20/+$21에 자리 좌표
        LDA    #$0C                     ; 7848 860c     앞의 24바이트
        STA    <tmp_50                  ; 784A 9750
load_seat_copy
        LDD    ,U++                     ; 784C ecc1     그대로 복사
        STD    ,X++                     ; 784E ed81
        DEC    <tmp_50                  ; 7850 0a50
        BNE    load_seat_copy           ; 7852 26f8
        LEAX   <$10,X                   ; 7854 308810   두 번째 스프라이트(+$28)
        LDA    #$01                     ; 7857 8601     사용 중
        STA    ,X                       ; 7859 a784
        LDD    ,U++                     ; 785B ecc1     위치
        STA    <<4,X                    ; 785D a704     X
        STB    <<6,X                    ; 785F e706     Y
        LDD    ,U++                     ; 7861 ecc1     타일과 속성
        STD    <<8,X                    ; 7863 ed08
        RTS                             ; 7865 39

* ---- room1_init: 복도 1 배치. 객체 16과 추격자 obj13을 놓는다
room1_init
        LDU    #room1_prop16            ; 7866 ced5b3   객체 16의 복도 1용 초기값
        LDX    #obj16_on                ; 7869 8e2f80   객체 16
        JSR    load_object              ; 786C bd7811
        LDX    #obj13_ix                ; 786F 8e2ee8   추격자
        INC    <<-$10,X                 ; 7872 6c10     아래쪽 스프라이트 사용
        INC    <$18,X                   ; 7874 6c8818   위쪽 스프라이트 사용
        LDA    <entry_y                 ; 7877 9688     주인공이 들어온 높이를 기준으로
        SUBA   #$0C                     ; 7879 800c     12픽셀 아래에 세운다
        STA    <<-$0A,X                 ; 787B a716
        ADDA   #$10                     ; 787D 8b10     위쪽 스프라이트는 16픽셀 위
        STA    <$1E,X                   ; 787F a7881e

* ---- hall_chaser_init: 복도 추격자의 속도, 시작 X, 걷는 방향을 정한다 (X = obj13_ix)
hall_chaser_init
        LDB    #$01                     ; 7882 c601     항목 1 = 평소 속도
        LDY    #level_tbl_corridor      ; 7884 108eede4 복도의 난이도별 값 표
        JSR    level_param              ; 7888 bdadb9   난이도에 맞는 속도 번호
        ORB    #$60                     ; 788B ca60     비트 5-7 = 캐릭터 종류 3
        STB    <$17,X                   ; 788D e78817   +$27에 종류와 속도
        LDU    #stairs_chaser_start     ; 7890 ced437   높이별 (시작 X, 방향) 표
        CLRA                            ; 7893 4f       A와 캐리를 비운다
        LDB    <entry_y                 ; 7894 d688     들어온 높이의
        ROLB                            ; 7896 59       맨 위 두 비트를
        ROLA                            ; 7897 49
        ROLB                            ; 7898 59       A로 옮긴다 (0-3)
        ROLA                            ; 7899 49
        LSLA                            ; 789A 48       표 항목은 2바이트. entry_y는 최대 $B4($690C, $C2B1)라 값은 0-2뿐이다
        LDD    A,U                      ; 789B ecc6     시작 X와 방향
        STA    <<-$0C,X                 ; 789D a714     두 스프라이트의 X
        STA    <<$0B,X                  ; 789F a70b     ?시작 X를 +$1B에도 남긴다
        STA    <$1C,X                   ; 78A1 a7881c
        STB    <<7,X                    ; 78A4 e707     방향
        STB    <<8,X                    ; 78A6 e708     같은 방향을 한 번 더
        LDU    #anim_actor3             ; 78A8 cedcdf   이 캐릭터의 걷기 애니메이션 표
        BITB   #$01                     ; 78AB c501     비트 0: 왼쪽인가?
        BEQ    hall_walk_right          ; 78AD 2704
        LDB    #$02                     ; 78AF c602     왼쪽 걷기는 표의 2번
        BRA    hall_walk_go             ; 78B1 2001     바로 시작
hall_walk_right
        CLRB                            ; 78B3 5f       오른쪽 걷기는 0번
hall_walk_go
        JSR    anim_set                 ; 78B4 bd6660
        LDA    <entry_zone              ; 78B7 968a     들어온 문이 있는 층의 구간 번호
        STA    <<-$0E,X                 ; 78B9 a712     추격자도 같은 층에서 시작한다
        RTS                             ; 78BB 39

* ---- room2_init: 체육관 배치. 객체 9개(obj3-obj11)와 추격자 obj13을 놓는다
* Y에는 $6765에서 넣은 방 불러오기 단계 표의 주소가 남아 있어, 자리 좌표(+$20, +$21)에 엉뚱한 값이 들어간다(이 방에서 쓰는지는 미확인).
room2_init
        LDU    #room2_objs              ; 78BC ced70f   체육관의 초기값 28바이트 x 9
        LDX    #obj3_on                 ; 78BF 8e2ca8   obj3부터
        JSR    load_nine_objects        ; 78C2 bd7834   Y를 정하지 않고 부른다
        LDX    #obj13_on                ; 78C5 8e2ed8   추격자
        LDB    #$01                     ; 78C8 c601     항목 1 = 평소 속도
        LDY    #level_tbl_room2         ; 78CA 108eee2c 체육관의 난이도별 값 표
        JSR    level_param              ; 78CE bdadb9   난이도에 맞는 속도 번호
        ORB    #$80                     ; 78D1 ca80     비트 5-7 = 캐릭터 종류 4
room2_chaser
        STB    <$27,X                   ; 78D3 e78827   +$27에 종류와 속도
        LDU    #room2_chaser13          ; 78D6 ced503   추격자의 초기값
        JSR    load_object              ; 78D9 bd7811   두 스프라이트까지 채운다
        TST    <retry_flag              ; 78DC 0d82     이 방을 다시 시작하는 것이 아니면
        BNE    room2_done               ; 78DE 2605
        LDA    #$03                     ; 78E0 8603     3 = 위쪽을 보는 방향
        STA    obj13_dir                ; 78E2 b72ee5
room2_done
        RTS                             ; 78E5 39
