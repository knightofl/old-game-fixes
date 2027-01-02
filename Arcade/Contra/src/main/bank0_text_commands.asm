* bank0_text_commands - 시작 주소 $65EB, 뱅크 0
* 글자, 숫자, 점수, 순위표를 그리는 명령 처리기.

* 명령 1: text_table 의 문자열 B를 그린다. B b7 = 지운다(빈칸을 쓴다), B b6 = 느린 출력용으로 기록만 한다(그 기록을 읽는 곳은 없다).
* 문자열: 16 비트 타일 맵 주소, 문자들, $2F = 새 주소가 이어짐, $3F = 끝, 0 = 건너뜀. 타일 코드 = 문자 - $30, 따라서 $40 은 빈 타일 $10.
* 모니터를 돌려 놓았으므로 글은 맵 행이 줄어드는 쪽으로 나아간다(문자당 -$20); 주소의 하위 5비트가 줄이다.
* 속성(색 맵은 주소 - $400)은 text_attr
cmd_text
        LSLB                            ; 65EB 58  b7은 캐리로, b6은 부호로, B = 인덱스 * 2
        BCS    cmd_text_erase           ; 65EC 2526  b7: 지우기
        BMI    cmd_text_slow            ; 65EE 2b47  b6: 느린 출력
        ANDB   #$7F                     ; 65F0 c47f
        LDX    #text_table              ; 65F2 8e6649
        LDU    B,X                      ; 65F5 ee85  문자열 시작
        LDA    <text_attr               ; 65F7 9664  속성
b0_loc_65F9
        LDX    ,U++                     ; 65F9 aec1  화면 주소
b0_loc_65FB
        LDB    ,U+                      ; 65FB e6c0  다음 문자
        BEQ    b0_loc_6612              ; 65FD 2713  0: 건너뜀
        CMPB   #$3F                     ; 65FF c13f  끝 표시
        BEQ    b0_loc_6636              ; 6601 2733
        CMPB   #$2F                     ; 6603 c12f  새 주소가 이어짐
        BEQ    b0_loc_65F9              ; 6605 27f2
        SUBB   #$30                     ; 6607 c030  문자를 타일 코드로
        STA    >-$400,X                 ; 6609 a789fc00  색 맵
        STB    ,X                       ; 660D e784
        LEAX   <-$20,X                  ; 660F 3088e0  오른쪽 다음 열
b0_loc_6612
        BRA    b0_loc_65FB              ; 6612 20e7
cmd_text_erase
        LDX    #text_table              ; 6614 8e6649  인덱스는 부호가 있지만 b7은 밀려 나갔으므로 여전히 양수
        LDU    B,X                      ; 6617 ee85
        LDA    <text_attr               ; 6619 9664  속성도 쓴다
b0_loc_661B
        LDX    ,U++                     ; 661B aec1
b0_loc_661D
        LDB    ,U+                      ; 661D e6c0
        BEQ    b0_loc_6634              ; 661F 2713  0: 건너뜀
        CMPB   #$3F                     ; 6621 c13f  끝 표시
        BEQ    b0_loc_6636              ; 6623 2711
        CMPB   #$2F                     ; 6625 c12f  새 주소가 이어짐
        BEQ    b0_loc_661B              ; 6627 27f2
        LDB    #$10                     ; 6629 c610  문자 대신 빈칸
        STA    >-$400,X                 ; 662B a789fc00
        STB    ,X                       ; 662F e784
        LEAX   <-$20,X                  ; 6631 3088e0  오른쪽 다음 열
b0_loc_6634
        BRA    b0_loc_661D              ; 6634 20e7
b0_loc_6636
        RTS                             ; 6636 39

* 쓰이지 않음: 매개변수 $40-$7F; b6이 켜진 요청은 찾지 못했고 slow_text_* 는 읽는 곳 없음
cmd_text_slow
        LDA    #$01                     ; 6637 8601  느린 출력 요청됨
        STA    <slow_text_flag          ; 6639 976d
        LDX    #text_table              ; 663B 8e6649
        ANDB   #$7F                     ; 663E c47f
        LDU    B,X                      ; 6640 ee85  문자열 시작
        LDX    ,U++                     ; 6642 aec1
        STX    <slow_text_pos           ; 6644 9f6a  화면 주소
        STU    <slow_text_ptr           ; 6646 df68  첫 문자
        RTS                             ; 6648 39

* 명령 1의 문자열; 인덱스 = 매개변수. 항목 $0E-$17 은 명령 2의 RTS 루틴을 가리키는 채움 값(문자열 아님)
text_table
        FDB    txt_player_one           ; 6649  0 PLAYER ONE
        FDB    txt_player_two           ; 664B
        FDB    txt_press_start          ; 664D  2, 3 PRESS START
        FDB    txt_press_start          ; 664F
        FDB    txt_one_player_only      ; 6651  4 ONE PLAYER ONLY
        FDB    txt_one_or_two           ; 6653  5 ONE OR TWO PLAYERS
        FDB    txt_please_deposit       ; 6655  6 PLEASE DEPOSIT COIN
        FDB    txt_rank_tiles           ; 6657  7 KONAMI 로고
        FDB    txt_memory_test          ; 6659  8 메모리 검사
        FDB    txt_title_tiles          ; 665B  9, $0A KONAMI 로고와 저작권 줄
        FDB    txt_title_tiles          ; 665D
        FDB    txt_start                ; 665F  $0B START
        FDB    txt_press_shoot          ; 6661  $0C, $0D PRESS SHOOT BUTTON
        FDB    txt_press_shoot          ; 6663
        FDB    cmd_set_text_attr        ; 6665  $0E-$17 쓰이지 않음
        FDB    cmd_set_text_attr        ; 6667
        FDB    cmd_set_text_attr        ; 6669
        FDB    cmd_set_text_attr        ; 666B
        FDB    cmd_set_text_attr        ; 666D
        FDB    cmd_set_text_attr        ; 666F
        FDB    cmd_set_text_attr        ; 6671
        FDB    cmd_set_text_attr        ; 6673
        FDB    cmd_set_text_attr        ; 6675
        FDB    cmd_set_text_attr        ; 6677

* cmd_text 용 문자열: 0번 "PLAYER ONE"
txt_player_one
        FDB    $268D                    ; 6679  위치: 줄 13, 열 20
        FCC    /PLAYER@ONE?/            ; 667B  "PLAYER ONE", ? = 끝

* cmd_text 용 문자열: 1번 "PLAYER TWO"
txt_player_two
        FDB    $268D                    ; 6686  위치: 줄 13, 열 20
        FCC    /PLAYER@TWO?/            ; 6688  "PLAYER TWO", ? = 끝

* cmd_text 용 문자열: 2번과 3번 "PRESS START"
txt_press_start
        FDB    $268C                    ; 6693  위치: 줄 12, 열 20
        FCC    /PRESS@START?/           ; 6695  "PRESS START", ? = 끝

* cmd_text 용 문자열: 4번 "ONE PLAYER ONLY"; 크레디트가 정확히 하나일 때의 어트랙트 타이틀
txt_one_player_only
        FDB    $26CE                    ; 66A1  위치: 줄 14, 열 22
        FCC    /ONE@PLAYER@ONLY?/       ; 66A3  "ONE PLAYER ONLY", ? = 끝

* cmd_text 용 문자열: 5번 "ONE OR TWO PLAYERS"; 크레디트 둘 이상 또는 무료 플레이
txt_one_or_two
        FDB    $26EE                    ; 66B3  위치: 줄 14, 열 23
        FCC    /ONE@OR@TWO@PLAYERS?/    ; 66B5  "ONE OR TWO PLAYERS", ? = 끝

* cmd_text 용 문자열: 6번 "PLEASE DEPOSIT COIN"; 크레디트 없을 때의 어트랙트 타이틀
txt_please_deposit
        FDB    $26EF                    ; 66C8  위치: 줄 15, 열 23
        FCC    /PLEASE@DEPOSIT@COIN?/   ; 66CA  "PLEASE DEPOSIT COIN", ? = 끝

* cmd_text 용 문자열: 7번: KONAMI 로고, 타일 $E8-$FF 로 된 두 줄, 최고 점수 화면. 바이트 - $30 은 $30 미만에서 되감긴다
txt_rank_tiles
        FDB    $2678                    ; 66DE  위치: 줄 24, 열 19
        FCB    $18,$19,$40,$40,$40,$40,$1E,$2F ; 66E0  타일 $E8-$EE, 이어서 다음 위치
        FDB    $2679                    ; 66E8  위치: 줄 25, 열 19
        FCB    $28,$29,$2A,$2B,$2C,$2D,$2E,$1F,$3F ; 66EA  타일 $F8-$EF, 이어서 끝

* cmd_text 용 문자열: 8번: 전원 투입 때 검사하는 메모리 여섯 개의 이름. 번호는 칩의 기판 위치
* 줄 순서는 결과 바이트 $1054-$1059 의 순서와 같다: 작업 RAM, 팔레트 RAM, 칩 1의 비디오 RAM, 칩 2의 비디오 RAM, ROM 뱅크 0-7, ROM 뱅크 8-B + 고정
txt_memory_test
        FDB    $26C9                    ; 66F3  위치: 줄 9, 열 22
        FCC    /RAM@@18C/               ; 66F5  "RAM  18C"
        FCB    $2F                      ; 66FD  다음 위치
        FDB    $26CB                    ; 66FE  위치: 줄 11, 열 22
        FCC    /RAM@@@1F/               ; 6700  "RAM   1F"
        FCB    $2F                      ; 6708  다음 위치
        FDB    $26CD                    ; 6709  위치: 줄 13, 열 22
        FCC    /RAM@@14E/               ; 670B  "RAM  14E"
        FCB    $2F                      ; 6713  다음 위치
        FDB    $26CF                    ; 6714  위치: 줄 15, 열 22
        FCC    /RAM@@22E/               ; 6716  "RAM  22E"
        FCB    $2F                      ; 671E  다음 위치
        FDB    $26D1                    ; 671F  위치: 줄 17, 열 22
        FCC    /ROM@@17A/               ; 6721  "ROM  17A"
        FCB    $2F                      ; 6729  다음 위치
        FDB    $26D3                    ; 672A  위치: 줄 19, 열 22
        FCC    /ROM@@18A?/              ; 672C  "ROM  18A", ? = 끝

* cmd_text 용 문자열: 9번과 $0A 번: 타일 $70-$91 로 된 세 줄짜리 KONAMI 로고, 이어서 저작권 줄
* 저작권 줄은 두 번째 글자 세트를 쓴다: $7n = 숫자 n, $8n = 알파벳 n번째 글자(1 = A), 그래서 $8B,$8F,$8E,$81,$8D,$89 $71,$79,$78,$77 은 KONAMI 1987 로 읽힌다; 앞의 $3A 는 저작권 기호
txt_title_tiles
        FDB    $26B9                    ; 6735  위치: 줄 25, 열 21
        FCB    $A0,$A1,$A2,$A3,$A4,$A5,$A6,$A7,$A8,$A9 ; 6737  타일 $70-$7D, 이어서 다음 위치
        FCB    $AA,$AB,$AC,$AD,$2F      ; 6741
        FDB    $26BA                    ; 6746  위치: 줄 26, 열 21
        FCB    $B0,$B1,$B2,$B3,$B4,$B5,$B6,$B7,$B8,$B9 ; 6748  타일 $80-$8F, 이어서 다음 위치
        FCB    $BA,$BB,$BC,$BD,$BF,$2F  ; 6752
        FDB    $26BB                    ; 6758  위치: 줄 27, 열 21
        FCB    $C0,$C1,$2F              ; 675A  타일 $90-$91, 이어서 다음 위치
        FDB    $26DC                    ; 675D  위치: 줄 28, 열 22
        FCB    $3A,$80,$8B,$8F,$8E,$81,$8D,$89,$80,$71 ; 675F  타일 $0A-$47, 이어서 끝
        FCB    $79,$78,$77,$3F          ; 6769

* cmd_text 용 문자열: $0B 번 "START"; 첫 스테이지를 준비하는 동안 그린다
txt_start
        FDB    $264B                    ; 676D  위치: 줄 11, 열 18
        FCC    /START?/                 ; 676F  "START", ? = 끝

* cmd_text 용 문자열: $0C 번과 $0D 번 "PRESS SHOOT BUTTON"
txt_press_shoot
        FDB    $270C                    ; 6775  위치: 줄 12, 열 24
        FCC    /PRESS@SHOOT@BUTTON?/    ; 6777  "PRESS SHOOT BUTTON", ? = 끝

* 명령 2: 명령 1의 문자열용 속성
cmd_set_text_attr
        STB    <text_attr               ; 678A d764  팔레트와 타일 뱅크 비트
        RTS                             ; 678C 39

* 명령 3: 숫자용 속성. cmd_draw_credits 만 따른다, digit_put 참조
cmd_set_digit_attr
        STB    <digit_attr              ; 678D d765  digit_put 참조
        RTS                             ; 678F 39

* 명령 4의 점수, 인덱스 = 매개변수 b0-3. 각 포인터는 4바이트 BCD 값의 뒤 주소다.
* 항목 0은 rank_table 앞의 네 바이트 $111C-$111F 를 쓰는데, 여기에 쓰는 곳은 찾지 못했다(RAM을 지운 뒤로 0): 0점, 표시를 새로 고칠 때 쓴다
score_value_table
        FDB    rank_table               ; 6790  0: 0점
        FDB    score_500                ; 6792  1: 300
        FDB    score_700                ; 6794  2: 500
        FDB    score_1000               ; 6796  3: 700
        FDB    score_2000               ; 6798  4: 1000
        FDB    score_5000               ; 679A  5: 2000
        FDB    score_7000               ; 679C  6: 5000
        FDB    score_10000              ; 679E  7: 7000
        FDB    score_1000000            ; 67A0  8: 10000
        FDB    cmd_add_score            ; 67A2  9: 1000000

* 값, 각각 BCD 4바이트, 높은 자리 먼저
score_300
        FCB    $00,$00,$03,$00          ; 67A4  300
score_500
        FCB    $00,$00,$05,$00          ; 67A8  500
score_700
        FCB    $00,$00,$07,$00          ; 67AC  700
score_1000
        FCB    $00,$00,$10,$00          ; 67B0  1000
score_2000
        FCB    $00,$00,$20,$00          ; 67B4  2000
score_5000
        FCB    $00,$00,$50,$00          ; 67B8  5000
score_7000
        FCB    $00,$00,$70,$00          ; 67BC  7000
score_10000
        FCB    $00,$01,$00,$00          ; 67C0  10000
score_1000000
        FCB    $01,$00,$00,$00          ; 67C4  1000000

* 명령 4: 점수를 더하고 그린다; 새 최고 점수면 복사해서 함께 그린다.
* 입력: B b7 = 플레이어(0 = 플레이어 1), b0-3 = score_value_table 의 인덱스. 어트랙트 모드에서는 무시
cmd_add_score
        LDA    <game_running            ; 67C8 9617
        BEQ    b0_loc_683C              ; 67CA 2770  어트랙트 모드에서는 점수 없음
        STB    <cmd_tmp                 ; 67CC d770  플레이어 비트 보존
        ANDB   #$0F                     ; 67CE c40f  값의 인덱스
        LSLB                            ; 67D0 58
        LDY    #score_value_table       ; 67D1 108e6790
        LDY    B,Y                      ; 67D5 10aea5  Y = 값의 뒤
        LDA    #$02                     ; 67D8 8602  플레이어 2: 표 오프셋 2
        LDB    <cmd_tmp                 ; 67DA d670
        BMI    b0_loc_67DF              ; 67DC 2b01  b7 = 플레이어 2
        CLRA                            ; 67DE 4f  플레이어 1: 오프셋 0
b0_loc_67DF
        STA    <cmd_tmp                 ; 67DF 9770
        LDX    #score_address_table     ; 67E1 8e6841
        LDX    A,X                      ; 67E4 ae86  이 플레이어의 점수
        LEAX   <<4,X                    ; 67E6 3004  가장 낮은 바이트 뒤에서 시작
        LDA    ,-X                      ; 67E8 a682  BCD 덧셈, 한 번에 두 자리
        ADDA   ,-Y                      ; 67EA aba2
        DAA                             ; 67EC 19
        STA    ,X                       ; 67ED a784
        LDA    ,-X                      ; 67EF a682
        ADCA   ,-Y                      ; 67F1 a9a2  캐리 포함
        DAA                             ; 67F3 19
        STA    ,X                       ; 67F4 a784
        LDA    ,-X                      ; 67F6 a682
        ADCA   ,-Y                      ; 67F8 a9a2  셋째 바이트
        DAA                             ; 67FA 19
        STA    ,X                       ; 67FB a784
        LDA    ,-X                      ; 67FD a682
        ADCA   ,-Y                      ; 67FF a9a2  가장 높은 자리
        DAA                             ; 6801 19
        STA    ,X                       ; 6802 a784
        LDD    ,X                       ; 6804 ec84  최고 점수와 비교, 상위 절반 먼저
        CMPD   high_score               ; 6806 10b31118
        BHI    b0_loc_6816              ; 680A 220a  더 크다
        BCS    b0_loc_682B              ; 680C 251d  더 작다
        LDD    <<2,X                    ; 680E ec02
        CMPD   high_score_lo            ; 6810 10b3111a  하위 절반
        BCS    b0_loc_682B              ; 6814 2515
b0_loc_6816
        LDU    #high_score              ; 6816 ce1118  새 최고 점수
        LDD    ,X                       ; 6819 ec84
        STD    ,U                       ; 681B edc4
        LDD    <<2,X                    ; 681D ec02  하위 절반
        STD    <<2,U                    ; 681F ed42
        LDB    #$01                     ; 6821 c601
        LDU    #high_score              ; 6823 ce1118
        LDX    #K1_TILE_B+$261          ; 6826 8e2e61  맨 윗줄 가운데
        BSR    number_draw              ; 6829 8d34  그린다
b0_loc_682B
        LDA    <cmd_tmp                 ; 682B 9670
        LDX    #score_position_table    ; 682D 8e683d  이 플레이어의 점수 위치
        LDX    A,X                      ; 6830 ae86
        LDU    #score_address_table     ; 6832 ce6841  이 플레이어의 점수
        LDU    A,U                      ; 6835 eec6
        LDB    #$01                     ; 6837 c601
        JMP    number_draw              ; 6839 7e685f  8자리
b0_loc_683C
        RTS                             ; 683C 39

* 플레이어 1, 플레이어 2 점수의 화면 주소
score_position_table
        FDB    K1_TILE_B+$3A1           ; 683D
        FDB    K1_TILE_B+$121           ; 683F

* 플레이어 1, 플레이어 2의 점수
score_address_table
        FDB    p1_score                 ; 6841
        FDB    p2_score                 ; 6843

* U의 BCD 수(4바이트)를 앞자리 0은 빈칸으로 그린다. 처음 두 자리가 0이면 두 번 그린다. 즉 숫자가 number_draw 때보다
* number_draw보다 두 열 오른쪽에 놓인다. 입력: U = 수, X = 화면 주소
number_draw_10
        LDA    ,U                       ; 6845 a6c4  가장 높은 자리
        LSRA                            ; 6847 44
        LSRA                            ; 6848 44
        LSRA                            ; 6849 44
        LSRA                            ; 684A 44
        ANDA   #$0F                     ; 684B 840f
        BNE    b0_loc_68B6              ; 684D 2667  0이 아님: 빈칸 전혀 없음
        LDA    #$10                     ; 684F 8610  빈칸
        JSR    digit_put                ; 6851 bd68f4
        LDA    ,U                       ; 6854 a6c4  둘째 자리
        ANDA   #$0F                     ; 6856 840f
        BNE    b0_loc_68C0              ; 6858 2666  처음으로 의미 있는 자리
        LDA    #$10                     ; 685A 8610  빈칸, 이어서 8자리 모두
        JSR    digit_put                ; 685C bd68f4

* U의 BCD 수(4바이트, 8자리)를 앞자리 0은 빈칸으로 그린다; 마지막 자리는 항상 그린다. 입력: X = 화면 주소. B는 무시
number_draw
        LDA    ,U                       ; 685F a6c4  1번째 자리
        LSRA                            ; 6861 44
        LSRA                            ; 6862 44
        LSRA                            ; 6863 44
        LSRA                            ; 6864 44
        ANDA   #$0F                     ; 6865 840f
        BNE    b0_loc_68B6              ; 6867 264d  여기부터 모든 자리를 그린다
        LDA    #$10                     ; 6869 8610  빈칸
        JSR    digit_put                ; 686B bd68f4
        LDA    ,U                       ; 686E a6c4  2번째 자리
        ANDA   #$0F                     ; 6870 840f
        BNE    b0_loc_68C0              ; 6872 264c  처음으로 의미 있는 자리
        LDA    #$10                     ; 6874 8610
        BSR    digit_put                ; 6876 8d7c
        LDA    <<1,U                    ; 6878 a641  3번째 자리
        LSRA                            ; 687A 44
        LSRA                            ; 687B 44
        LSRA                            ; 687C 44
        LSRA                            ; 687D 44
        ANDA   #$0F                     ; 687E 840f
        BNE    b0_loc_68C6              ; 6880 2644  처음으로 의미 있는 자리
        LDA    #$10                     ; 6882 8610
        BSR    digit_put                ; 6884 8d6e
        LDA    <<1,U                    ; 6886 a641  4번째 자리
        ANDA   #$0F                     ; 6888 840f
        BNE    b0_loc_68D0              ; 688A 2644
        LDA    #$10                     ; 688C 8610  빈칸
        BSR    digit_put                ; 688E 8d64
        LDA    <<2,U                    ; 6890 a642  5번째 자리
        LSRA                            ; 6892 44
        LSRA                            ; 6893 44
        LSRA                            ; 6894 44
        LSRA                            ; 6895 44
        ANDA   #$0F                     ; 6896 840f
        BNE    b0_loc_68D6              ; 6898 263c  처음으로 의미 있는 자리
        LDA    #$10                     ; 689A 8610
        BSR    digit_put                ; 689C 8d56
        LDA    <<2,U                    ; 689E a642  6번째 자리
        ANDA   #$0F                     ; 68A0 840f
        BNE    b0_loc_68E0              ; 68A2 263c
        LDA    #$10                     ; 68A4 8610  빈칸
        BSR    digit_put                ; 68A6 8d4c
        LDA    <<3,U                    ; 68A8 a643  7번째 자리
        LSRA                            ; 68AA 44
        LSRA                            ; 68AB 44
        LSRA                            ; 68AC 44
        LSRA                            ; 68AD 44
        ANDA   #$0F                     ; 68AE 840f
        BNE    b0_loc_68E6              ; 68B0 2634  처음으로 의미 있는 자리
        LDA    #$10                     ; 68B2 8610
        BRA    b0_loc_68EE              ; 68B4 2038  빈칸, 이어서 마지막 자리
b0_loc_68B6
        LDA    ,U                       ; 68B6 a6c4  10000000 점부터만; 1번째 자리, 더는 0을 감추지 않음
        LSRA                            ; 68B8 44
        LSRA                            ; 68B9 44
        LSRA                            ; 68BA 44
        LSRA                            ; 68BB 44
        ANDA   #$0F                     ; 68BC 840f
        BSR    digit_put                ; 68BE 8d34
b0_loc_68C0
        LDA    ,U                       ; 68C0 a6c4  2번째 자리
        ANDA   #$0F                     ; 68C2 840f
        BSR    digit_put                ; 68C4 8d2e
b0_loc_68C6
        LDA    <<1,U                    ; 68C6 a641  3번째 자리
        LSRA                            ; 68C8 44
        LSRA                            ; 68C9 44
        LSRA                            ; 68CA 44
        LSRA                            ; 68CB 44
        ANDA   #$0F                     ; 68CC 840f
        BSR    digit_put                ; 68CE 8d24
b0_loc_68D0
        LDA    <<1,U                    ; 68D0 a641  4번째 자리
        ANDA   #$0F                     ; 68D2 840f
        BSR    digit_put                ; 68D4 8d1e
b0_loc_68D6
        LDA    <<2,U                    ; 68D6 a642  5번째 자리
        LSRA                            ; 68D8 44
        LSRA                            ; 68D9 44
        LSRA                            ; 68DA 44
        LSRA                            ; 68DB 44
        ANDA   #$0F                     ; 68DC 840f
        BSR    digit_put                ; 68DE 8d14
b0_loc_68E0
        LDA    <<2,U                    ; 68E0 a642  6번째 자리
        ANDA   #$0F                     ; 68E2 840f
        BSR    digit_put                ; 68E4 8d0e
b0_loc_68E6
        LDA    <<3,U                    ; 68E6 a643  7번째 자리
        LSRA                            ; 68E8 44
        LSRA                            ; 68E9 44
        LSRA                            ; 68EA 44
        LSRA                            ; 68EB 44
        ANDA   #$0F                     ; 68EC 840f
b0_loc_68EE
        BSR    digit_put                ; 68EE 8d04
        LDA    <<3,U                    ; 68F0 a643  8번째 자리, digit_put 으로 이어짐
        ANDA   #$0F                     ; 68F2 840f

* X에 타일 A를 쓰고 다음 열로 간다. 여기서 B를 0으로 만들므로 호출한 쪽마다 싣는 속성(digit_attr)은 효과가 없다. 해는 없다: 명령 3은 0으로만 요청된다
digit_put
        LDB    #$00                     ; 68F4 c600  항상 색 0
        STB    >-$400,X                 ; 68F6 e789fc00  색 맵
        STA    ,X                       ; 68FA a784
        LEAX   <-$20,X                  ; 68FC 3088e0  오른쪽 다음 열
        RTS                             ; 68FF 39

* 명령 5: 점수를 지운다. B = 0 모두, 1 플레이어 1, 2 플레이어 2, 3 최고 점수. 어트랙트 모드에서는 항상 모두
cmd_clear_score
        LDA    <game_running            ; 6900 9617  어트랙트 모드
        BNE    b0_loc_6905              ; 6902 2601
        CLRB                            ; 6904 5f  실행되지 않음, clear_all_scores 참조
b0_loc_6905
        LSLB                            ; 6905 58  워드 표
        LDY    #clear_score_table       ; 6906 108e690c
        JMP    [B,Y]                    ; 690A 6eb5

* 인덱스: 명령 5의 매개변수
clear_score_table
        FDB    clear_all_scores         ; 690C  셋 모두
        FDB    clear_score_p1           ; 690E
        FDB    clear_score_p2           ; 6910
        FDB    clear_high_score         ; 6912

* 플레이어 1의 점수를 지운다
clear_score_p1
        LDX    #p1_score                ; 6914 8e107c  플레이어 1
        BRA    b0_loc_6929              ; 6917 2010

* 플레이어 2의 점수를 지운다
clear_score_p2
        LDX    #p2_score                ; 6919 8e1088  플레이어 2
        BRA    b0_loc_6929              ; 691C 200b

* 최고 점수를 지운다
clear_high_score
        LDX    #high_score              ; 691E 8e1118  최고 점수
        BRA    b0_loc_6929              ; 6921 2006

* 두 점수와 최고 점수를 지운다
* 실행되지 않음: 0501 과 0502 만, 그것도 game_running 이 설정된 때만 요청되므로 최고 점수는 지워지지 않는다
clear_all_scores
        BSR    clear_score_p1           ; 6923 8def
        BSR    clear_score_p2           ; 6925 8df2
        BRA    clear_high_score         ; 6927 20f5
b0_loc_6929
        CLR    ,X+                      ; 6929 6f80  BCD 8자리
        CLR    ,X+                      ; 692B 6f80
        CLR    ,X+                      ; 692D 6f80
        CLR    ,X                       ; 692F 6f84
        RTS                             ; 6931 39

* 명령 6: 점수를 그린다. B = 0 모두, 1 플레이어 1, 2 플레이어 2, 3 최고 점수. 어트랙트 모드에서는 항상 모두
cmd_draw_score
        LDA    <game_running            ; 6932 9617  어트랙트 모드
        BNE    b0_loc_6937              ; 6934 2601
        CLRB                            ; 6936 5f  모두
b0_loc_6937
        LSLB                            ; 6937 58  워드 표
        LDY    #draw_score_table        ; 6938 108e693e
        JMP    [B,Y]                    ; 693C 6eb5

* 인덱스: 명령 6의 매개변수
draw_score_table
        FDB    draw_all_scores          ; 693E  셋 모두
        FDB    draw_score_p1            ; 6940
        FDB    draw_score_p2            ; 6942
        FDB    draw_high_score          ; 6944

* 두 점수와 최고 점수를 그린다
* 실행되지 않음, draw_high_score 참조
draw_all_scores
        BSR    draw_score_p1            ; 6946 8d0e  플레이어 1
        BSR    draw_score_p2            ; 6948 8d18  플레이어 2

* 최고 점수를 그린다. 실행되지 않음: 0601 과 0602 만 요청된다. 실행된다면 버그: number_draw_10 은 다른 곳보다 두 열 오른쪽에서 시작하므로, 다음에 보통으로 그리면 옛 숫자 두 자리가 남아 25800 이 2580000 으로 보인다(강제로 확인)
draw_high_score
        LDU    #high_score              ; 694A ce1118
        LDX    #K1_TILE_B+$261          ; 694D 8e2e61  줄 1, 열 19
        LDB    <digit_attr              ; 6950 d665  효과 없음, digit_put 참조
        JSR    number_draw_10           ; 6952 bd6845
        RTS                             ; 6955 39

* 플레이어 1의 점수를 그린다
draw_score_p1
        LDU    #p1_score                ; 6956 ce107c  게임은 점수를 명령 4와 10 으로 표시; 0601 / 0602 는 플레이어가 참가할 때만
        LDX    #K1_TILE_B+$3A1          ; 6959 8e2fa1  줄 1, 열 29
        LDB    <digit_attr              ; 695C d665  효과 없음, digit_put 참조
        JSR    number_draw              ; 695E bd685f
        RTS                             ; 6961 39

* 플레이어 2의 점수를 그린다
draw_score_p2
        LDU    #p2_score                ; 6962 ce1088
        LDX    #K1_TILE_B+$121          ; 6965 8e2d21  줄 1, 열 9
        LDB    <digit_attr              ; 6968 d665  효과 없음, digit_put 참조
        JSR    number_draw              ; 696A bd685f
        RTS                             ; 696D 39

* 이진수 D를 십진수 6자리로 바꿔 스택에 남긴다(자리당 1바이트, 높은 자리 먼저); 치우는 것은 호출한 쪽의 몫.
* 켜진 비트마다 BCD 값을 더하는 방식. S의 작업 영역: +0 비트 카운터, +1 BCD 합(3), +6 수
bin_to_digits
        PSHS   B,A                      ; 696E 3406  수, 아래에서 밀어낸다
        CLRA                            ; 6970 4f
        CLRB                            ; 6971 5f
        LEAS   <<-6,S                   ; 6972 327a  작업 영역
        STD    ,S                       ; 6974 ede4  카운터와 첫 BCD 바이트 0
        STD    <<2,S                    ; 6976 ed62  나머지 BCD 바이트 두 개 0
b0_loc_6978
        LSR    <<6,S                    ; 6978 6466  가장 낮은 비트를 캐리로
        ROR    <<7,S                    ; 697A 6667
        BCC    b0_loc_6980              ; 697C 2402  비트 꺼짐
        BSR    add_power_of_two         ; 697E 8d26  2 ^ 카운터를 BCD로 더한다
b0_loc_6980
        INC    ,S                       ; 6980 6ce4
        LDB    ,S                       ; 6982 e6e4
        CMPB   #$0F                     ; 6984 c10f  16비트
        BLS    b0_loc_6978              ; 6986 23f0
        LEAS   <<1,S                    ; 6988 3261  카운터를 버린다: S = BCD 합
        LDY    <<7,S                    ; 698A 10ae67  복귀 주소, 숫자들이 덮어쓰게 된다
        LEAU   <<3,S                    ; 698D 3363  숫자는 S+3 .. S+8로
        LDB    #$03                     ; 698F c603  3바이트 = 6자리
b0_loc_6991
        LDA    ,S                       ; 6991 a6e4  윗자리
        LSRA                            ; 6993 44
        LSRA                            ; 6994 44
        LSRA                            ; 6995 44
        LSRA                            ; 6996 44
        ANDA   #$0F                     ; 6997 840f
        STA    ,U+                      ; 6999 a7c0
        LDA    ,S+                      ; 699B a6e0  아랫자리; S는 BCD 바이트 위로 나아간다
        ANDA   #$0F                     ; 699D 840f
        STA    ,U+                      ; 699F a7c0
        DECB                            ; 69A1 5a
        BNE    b0_loc_6991              ; 69A2 26ed
        JMP    ,Y                       ; 69A4 6ea4  S가 첫 숫자를 가리킨 채 복귀

* power_of_two_table 의 항목 [비트 카운터]를 호출한 쪽 스택의 3바이트 BCD 합에 더한다
add_power_of_two
        LEAU   <<6,S                    ; 69A6 3366  합의 뒤(복귀 주소 2바이트)
        LDB    <<2,S                    ; 69A8 e662  비트 카운터
        LSLB                            ; 69AA 58  항목당 3바이트
        ADDB   <<2,S                    ; 69AB eb62
        LEAY   >power_of_two_table,PCR  ; 69AD 318d0012
        LEAY   B,Y                      ; 69B1 31a5
        LEAY   <<3,Y                    ; 69B3 3123  항목의 뒤
        LDB    #$03                     ; 69B5 c603
        CLRA                            ; 69B7 4f  CLRA는 첫 덧셈을 위해 캐리도 지운다
b0_loc_69B8
        LDA    ,-Y                      ; 69B8 a6a2
        ADCA   ,-U                      ; 69BA a9c2  가장 낮은 바이트부터 위로 BCD 덧셈
        DAA                             ; 69BC 19
        STA    ,U                       ; 69BD a7c4
        DECB                            ; 69BF 5a
        BNE    b0_loc_69B8              ; 69C0 26f6  3바이트
        RTS                             ; 69C2 39

* BCD 6자리로 나타낸 2^n, n = 0-15
power_of_two_table
        FCB    $00,$00,$01              ; 69C3  1
        FCB    $00,$00,$02              ; 69C6
        FCB    $00,$00,$04              ; 69C9
        FCB    $00,$00,$08              ; 69CC
        FCB    $00,$00,$16              ; 69CF
        FCB    $00,$00,$32              ; 69D2  32
        FCB    $00,$00,$64              ; 69D5
        FCB    $00,$01,$28              ; 69D8
        FCB    $00,$02,$56              ; 69DB  256
        FCB    $00,$05,$12              ; 69DE
        FCB    $00,$10,$24              ; 69E1
        FCB    $00,$20,$48              ; 69E4
        FCB    $00,$40,$96              ; 69E7
        FCB    $00,$81,$92              ; 69EA
        FCB    $01,$63,$84              ; 69ED
        FCB    $03,$27,$68              ; 69F0  32768

* 이진수 D를 앞자리 0 없이 X에 그린다, 속성은 digit_attr.
* 앞의 빈칸 처리는 STD(두 줄, 한 열)를 두 열 간격으로 쓴다: 열 0, 2, 4만 지워지고, 아래
* 줄도 지워진다. 크레디트가 10 에서 9로 줄면 옛 둘째 숫자가 남는다: "90" (강제로 확인). 플레이에서는 보이지 않음: 수는 시작할 때만 줄고, 그때 화면이 지워진다
number_draw_bin
        JSR    bin_to_digits            ; 69F3 bd696e  스택에 숫자 6자리
        LDB    #$10                     ; 69F6 c610  빈칸
        TFR    B,A                      ; 69F8 1f98
        STD    ,X                       ; 69FA ed84
        STD    <-$40,X                  ; 69FC ed88c0  두 열 더 간다
        STD    <-$80,X                  ; 69FF ed8880  두 열 더 간다
        LDA    <digit_attr              ; 6A02 9665  같은 칸의 속성
        TFR    A,B                      ; 6A04 1f89
        STD    >-$400,X                 ; 6A06 ed89fc00
        STD    >-$440,X                 ; 6A0A ed89fbc0
        STD    >-$480,X                 ; 6A0E ed89fb80
        LDB    #$06                     ; 6A12 c606  6자리
b0_loc_6A14
        LDA    ,S                       ; 6A14 a6e4
        BNE    b0_loc_6A20              ; 6A16 2608  0이 아닌 첫 자리
        LEAS   <<1,S                    ; 6A18 3261  앞자리 0을 버린다
        DECB                            ; 6A1A 5a
        BNE    b0_loc_6A14              ; 6A1B 26f7
        STA    ,X                       ; 6A1D a784  모두 0: 0 하나를 그린다(A = 0)
        RTS                             ; 6A1F 39
b0_loc_6A20
        LDA    ,S+                      ; 6A20 a6e0  나머지 자리
        STA    ,X                       ; 6A22 a784
        LEAX   <-$20,X                  ; 6A24 3088e0  오른쪽 다음 열
        DECB                            ; 6A27 5a
        BNE    b0_loc_6A20              ; 6A28 26f6
        RTS                             ; 6A2A 39

* attr_text_table 의 문자열 B를 그린다; B b7 = 지운다. 문자열은 cmd_text 와 같지만 주소마다 속성 바이트가 뒤따른다
attr_text_draw
        LDX    #attr_text_table         ; 6A2B 8e6a70
        LSLB                            ; 6A2E 58  b7을 캐리로
        BCS    b0_loc_6A51              ; 6A2F 2520  지우기
        LDU    B,X                      ; 6A31 ee85
b0_loc_6A33
        LDX    ,U++                     ; 6A33 aec1  화면 주소
        LDB    ,U+                      ; 6A35 e6c0  속성
b0_loc_6A37
        LDA    ,U+                      ; 6A37 a6c0
        BEQ    b0_loc_6A4E              ; 6A39 2713  0: 건너뜀
        CMPA   #$3F                     ; 6A3B 813f  끝 표시
        BEQ    b0_loc_6A50              ; 6A3D 2711
        CMPA   #$2F                     ; 6A3F 812f  새 주소와 속성이 이어짐
        BEQ    b0_loc_6A33              ; 6A41 27f0
        SUBA   #$30                     ; 6A43 8030  문자를 타일 코드로
        STB    >-$400,X                 ; 6A45 e789fc00  색 맵
        STA    ,X                       ; 6A49 a784
        LEAX   <-$20,X                  ; 6A4B 3088e0  오른쪽 다음 열
b0_loc_6A4E
        BRA    b0_loc_6A37              ; 6A4E 20e7
b0_loc_6A50
        RTS                             ; 6A50 39
b0_loc_6A51
        LDU    B,X                      ; 6A51 ee85  지우기 분기는 쓰이지 않음: b7을 켜는 호출이 없다
b0_loc_6A53
        LDX    ,U++                     ; 6A53 aec1
        LDB    ,U+                      ; 6A55 e6c0  속성
b0_loc_6A57
        LDA    ,U+                      ; 6A57 a6c0
        BEQ    b0_loc_6A6E              ; 6A59 2713  0: 건너뜀
        CMPA   #$3F                     ; 6A5B 813f  끝 표시
        BEQ    b0_loc_6A50              ; 6A5D 27f1
        CMPA   #$2F                     ; 6A5F 812f  새 주소와 속성이 이어짐
        BEQ    b0_loc_6A53              ; 6A61 27f0
        LDA    #$10                     ; 6A63 8610  빈칸
        STB    >-$400,X                 ; 6A65 e789fc00
        STA    ,X                       ; 6A69 a784
        LEAX   <-$20,X                  ; 6A6B 3088e0  오른쪽 다음 열
b0_loc_6A6E
        BRA    b0_loc_6A57              ; 6A6E 20e7

* 속성이 있는 문자열; 인덱스 = attr_text_draw 의 B
attr_text_table
        FDB    txt_credit               ; 6A70  0 CREDIT
        FDB    txt_ranks                ; 6A72  1 순위 목록
        FDB    txt_free_play            ; 6A74  2 FREE PLAY
        FDB    txt_ranks_from_3         ; 6A76  3 순위 목록의 3RD부터
        FDB    txt_free_play            ; 6A78  4 FREE PLAY
        FDB    txt_score_ranking        ; 6A7A  5 SCORE RANKING
        FDB    txt_1st_bonus            ; 6A7C  6 1ST BONUS
        FDB    txt_then_every           ; 6A7E  7 AND THEN EVERY

* attr_text_draw 용 문자열: 0번 "CREDIT"; 숫자는 cmd_draw_credits 가 그 뒤에 그린다
txt_credit
        FDB    $257D                    ; 6A80  위치: 줄 29, 열 11
        FCB    $00                      ; 6A82  속성 0
        FCC    /CREDIT?/                ; 6A83  "CREDIT", ? = 끝

* attr_text_draw 용 문자열: 1번: 최고 점수 화면의 "1ST"부터 "8TH"까지와 열 제목 "RANK NAME SCORE", 속성은 7에서 0까지 내려간다
txt_ranks
        FDB    $2709                    ; 6A8A  위치: 줄 9, 열 24
        FCB    $07                      ; 6A8C  속성 7
        FCC    /1ST/                    ; 6A8D  "1ST"
        FCB    $2F                      ; 6A90  다음 위치
        FDB    $270B                    ; 6A91  위치: 줄 11, 열 24
        FCB    $06                      ; 6A93  속성 6
        FCC    /2ND/                    ; 6A94  "2ND"
        FCB    $2F                      ; 6A97  다음 위치

* attr_text_draw 용 문자열: 3번: 같은 목록의 "3RD"부터(1번 문자열의 이어지는 부분); 3번 문자열을 요청하는 곳은 찾지 못함
txt_ranks_from_3
        FDB    $270D                    ; 6A98  위치: 줄 13, 열 24
        FCB    $05                      ; 6A9A  속성 5
        FCC    /3RD/                    ; 6A9B  "3RD"
        FCB    $2F                      ; 6A9E  다음 위치
        FDB    $270F                    ; 6A9F  위치: 줄 15, 열 24
        FCB    $04                      ; 6AA1  속성 4
        FCC    /4TH/                    ; 6AA2  "4TH"
        FCB    $2F                      ; 6AA5  다음 위치
        FDB    $2711                    ; 6AA6  위치: 줄 17, 열 24
        FCB    $03                      ; 6AA8  속성 3
        FCC    /5TH/                    ; 6AA9  "5TH"
        FCB    $2F                      ; 6AAC  다음 위치
        FDB    $2713                    ; 6AAD  위치: 줄 19, 열 24
        FCB    $02                      ; 6AAF  속성 2
        FCC    /6TH/                    ; 6AB0  "6TH"
        FCB    $2F                      ; 6AB3  다음 위치
        FDB    $2715                    ; 6AB4  위치: 줄 21, 열 24
        FCB    $01                      ; 6AB6  속성 1
        FCC    /7TH/                    ; 6AB7  "7TH"
        FCB    $2F                      ; 6ABA  다음 위치
        FDB    $2717                    ; 6ABB  위치: 줄 23, 열 24
        FCB    $00                      ; 6ABD  속성 0
        FCC    /8TH/                    ; 6ABE  "8TH"
        FCB    $2F                      ; 6AC1  다음 위치
        FDB    $2727                    ; 6AC2  위치: 줄 7, 열 25
        FCB    $00                      ; 6AC4  속성 0
        FCC    /RANK@@@NAME@@@@@SCORE?/ ; 6AC5  "RANK   NAME     SCORE", ? = 끝

* attr_text_draw 용 문자열: 2번과 4번 "FREE PLAY"
* cmd_table 항목 7($813D)은 루틴이 아니라 이 문자열을 가리킨다; 명령 7을 요청하는 코드는 없다
txt_free_play
        FDB    $257D                    ; 6ADB  위치: 줄 29, 열 11
        FCB    $00                      ; 6ADD  속성 0
        FCC    /FREE@PLAY?/             ; 6ADE  "FREE PLAY", ? = 끝

* attr_text_draw 용 문자열: 5번 "SCORE  RANKING"
txt_score_ranking
        FDB    $26A4                    ; 6AE8  위치: 줄 4, 열 21
        FCB    $05                      ; 6AEA  속성 5
        FCC    /SCORE@@RANKING?/        ; 6AEB  "SCORE  RANKING", ? = 끝

* 명령 8, 9, $0B, $0C: 아무 일도 안 함
cmd_nop RTS                             ; 6AFA 39

* 명령 $0A: "CREDIT"과 크레디트 수, 또는 "FREE PLAY"를 그린다
cmd_draw_credits
        LDB    #$04                     ; 6AFB c604  FREE PLAY
        LDA    <free_play               ; 6AFD 9649
        LBNE   attr_text_draw           ; 6AFF 1026ff28  무료 플레이
        CLRB                            ; 6B03 5f  문자열 0: CREDIT
        JSR    attr_text_draw           ; 6B04 bd6a2b
        CLRA                            ; 6B07 4f
        LDB    <credits                 ; 6B08 d61a  크레디트 수, 이진수
        LDX    #K1_TILE_A+$9D           ; 6B0A 8e249d  줄 29, 열 4
        JMP    number_draw_bin          ; 6B0D 7e69f3

* 명령 $0D: 최고 점수 화면: 제목, 이어서 rank_table 기록 8개의 글자와 점수
cmd_draw_ranking
        LDB    #$01                     ; 6B10 c601  순위 번호와 열 제목
        JSR    attr_text_draw           ; 6B12 bd6a2b
        LDB    #$05                     ; 6B15 c605  SCORE RANKING
        JSR    attr_text_draw           ; 6B17 bd6a2b
        LDB    #$08                     ; 6B1A c608  기록 8개
        STB    <cmd_tmp                 ; 6B1C d770
        CLR    <cmd_tmp1                ; 6B1E 0f71  기록 번호
b0_loc_6B20
        LDA    <cmd_tmp1                ; 6B20 9671
        LSLA                            ; 6B22 48  표 항목당 5바이트
        LSLA                            ; 6B23 48
        ADDA   <cmd_tmp1                ; 6B24 9b71
        LDY    #ranking_line_table      ; 6B26 108e6bfd
        LEAY   A,Y                      ; 6B2A 31a6
        LDU    ,Y++                     ; 6B2C eea1  그 기록
        LDX    ,Y++                     ; 6B2E aea1  화면 주소
        LEAX   <<2,X                    ; 6B30 3002  두 줄 아래
        LDB    ,Y                       ; 6B32 e6a4  속성, 1위는 7
        STB    >-$400,X                 ; 6B34 e789fc00  글자 세 개의 색
        STB    >-$420,X                 ; 6B38 e789fbe0
        STB    >-$440,X                 ; 6B3C e789fbc0
        LDA    ,U+                      ; 6B40 a6c0  첫째 글자, 이미 타일 코드
        STA    ,X                       ; 6B42 a784
        LDA    ,U+                      ; 6B44 a6c0  둘째 글자
        STA    <-$20,X                  ; 6B46 a788e0
        LDA    ,U+                      ; 6B49 a6c0  셋째 글자
        STA    <-$40,X                  ; 6B4B a788c0
        LEAX   >-$A0,X                  ; 6B4E 3089ff60  5열 더 가서: 점수
        LEAU   <<1,U                    ; 6B52 3341  넷째 바이트는 표시하지 않는다
        JSR    number_draw_attr         ; 6B54 bd6b5e
        INC    <cmd_tmp1                ; 6B57 0c71
        DEC    <cmd_tmp                 ; 6B59 0a70
        BNE    b0_loc_6B20              ; 6B5B 26c3  다음 순위
        RTS                             ; 6B5D 39

* number_draw 와 같지만 속성은 B로 받는다
number_draw_attr
        LDA    ,U                       ; 6B5E a6c4  1번째 자리
        LSRA                            ; 6B60 44
        LSRA                            ; 6B61 44
        LSRA                            ; 6B62 44
        LSRA                            ; 6B63 44
        ANDA   #$0F                     ; 6B64 840f
        BNE    b0_loc_6BB5              ; 6B66 264d  여기부터 모든 자리를 그린다
        LDA    #$10                     ; 6B68 8610  빈칸
        JSR    digit_put_attr           ; 6B6A bd6bf3
        LDA    ,U                       ; 6B6D a6c4  2번째 자리
        ANDA   #$0F                     ; 6B6F 840f
        BNE    b0_loc_6BBF              ; 6B71 264c  처음으로 의미 있는 자리
        LDA    #$10                     ; 6B73 8610
        BSR    digit_put_attr           ; 6B75 8d7c
        LDA    <<1,U                    ; 6B77 a641  3번째 자리
        LSRA                            ; 6B79 44
        LSRA                            ; 6B7A 44
        LSRA                            ; 6B7B 44
        LSRA                            ; 6B7C 44
        ANDA   #$0F                     ; 6B7D 840f
        BNE    b0_loc_6BC5              ; 6B7F 2644  처음으로 의미 있는 자리
        LDA    #$10                     ; 6B81 8610
        BSR    digit_put_attr           ; 6B83 8d6e
        LDA    <<1,U                    ; 6B85 a641  4번째 자리
        ANDA   #$0F                     ; 6B87 840f
        BNE    b0_loc_6BCF              ; 6B89 2644
        LDA    #$10                     ; 6B8B 8610  빈칸
        BSR    digit_put_attr           ; 6B8D 8d64
        LDA    <<2,U                    ; 6B8F a642  5번째 자리
        LSRA                            ; 6B91 44
        LSRA                            ; 6B92 44
        LSRA                            ; 6B93 44
        LSRA                            ; 6B94 44
        ANDA   #$0F                     ; 6B95 840f
        BNE    b0_loc_6BD5              ; 6B97 263c  처음으로 의미 있는 자리
        LDA    #$10                     ; 6B99 8610
        BSR    digit_put_attr           ; 6B9B 8d56
        LDA    <<2,U                    ; 6B9D a642  6번째 자리
        ANDA   #$0F                     ; 6B9F 840f
        BNE    b0_loc_6BDF              ; 6BA1 263c
        LDA    #$10                     ; 6BA3 8610  빈칸
        BSR    digit_put_attr           ; 6BA5 8d4c
        LDA    <<3,U                    ; 6BA7 a643  7번째 자리
        LSRA                            ; 6BA9 44
        LSRA                            ; 6BAA 44
        LSRA                            ; 6BAB 44
        LSRA                            ; 6BAC 44
        ANDA   #$0F                     ; 6BAD 840f
        BNE    b0_loc_6BE5              ; 6BAF 2634  처음으로 의미 있는 자리
        LDA    #$10                     ; 6BB1 8610
        BRA    b0_loc_6BED              ; 6BB3 2038  빈칸, 이어서 마지막 자리
b0_loc_6BB5
        LDA    ,U                       ; 6BB5 a6c4  1번째 자리, 여기부터 0도 그린다
        LSRA                            ; 6BB7 44
        LSRA                            ; 6BB8 44
        LSRA                            ; 6BB9 44
        LSRA                            ; 6BBA 44
        ANDA   #$0F                     ; 6BBB 840f
        BSR    digit_put_attr           ; 6BBD 8d34
b0_loc_6BBF
        LDA    ,U                       ; 6BBF a6c4  2번째 자리
        ANDA   #$0F                     ; 6BC1 840f
        BSR    digit_put_attr           ; 6BC3 8d2e
b0_loc_6BC5
        LDA    <<1,U                    ; 6BC5 a641  3번째 자리
        LSRA                            ; 6BC7 44
        LSRA                            ; 6BC8 44
        LSRA                            ; 6BC9 44
        LSRA                            ; 6BCA 44
        ANDA   #$0F                     ; 6BCB 840f
        BSR    digit_put_attr           ; 6BCD 8d24
b0_loc_6BCF
        LDA    <<1,U                    ; 6BCF a641  4번째 자리
        ANDA   #$0F                     ; 6BD1 840f
        BSR    digit_put_attr           ; 6BD3 8d1e
b0_loc_6BD5
        LDA    <<2,U                    ; 6BD5 a642  5번째 자리
        LSRA                            ; 6BD7 44
        LSRA                            ; 6BD8 44
        LSRA                            ; 6BD9 44
        LSRA                            ; 6BDA 44
        ANDA   #$0F                     ; 6BDB 840f
        BSR    digit_put_attr           ; 6BDD 8d14
b0_loc_6BDF
        LDA    <<2,U                    ; 6BDF a642  6번째 자리
        ANDA   #$0F                     ; 6BE1 840f
        BSR    digit_put_attr           ; 6BE3 8d0e
b0_loc_6BE5
        LDA    <<3,U                    ; 6BE5 a643  7번째 자리
        LSRA                            ; 6BE7 44
        LSRA                            ; 6BE8 44
        LSRA                            ; 6BE9 44
        LSRA                            ; 6BEA 44
        ANDA   #$0F                     ; 6BEB 840f
b0_loc_6BED
        BSR    digit_put_attr           ; 6BED 8d04
        LDA    <<3,U                    ; 6BEF a643  8번째 자리, digit_put_attr 로 이어짐
        ANDA   #$0F                     ; 6BF1 840f

* X에 타일 A를 속성 B로 쓰고 다음 열로 간다
digit_put_attr
        STB    >-$400,X                 ; 6BF3 e789fc00
        STA    ,X                       ; 6BF7 a784
        LEAX   <-$20,X                  ; 6BF9 3088e0  오른쪽 다음 열
        RTS                             ; 6BFC 39

* 최고 점수 화면, 순위당 5바이트: rank_table 안의 기록 주소(2), 화면 주소(2; 글은 그보다 두 줄 아래), 속성(1)
ranking_line_table
        FCB    $11,$20,$26,$27,$07      ; 6BFD  1st
        FCB    $11,$28,$26,$29,$06      ; 6C02
        FCB    $11,$30,$26,$2B,$05      ; 6C07
        FCB    $11,$38,$26,$2D,$04      ; 6C0C
        FCB    $11,$40,$26,$2F,$03      ; 6C11
        FCB    $11,$48,$26,$31,$02      ; 6C16
        FCB    $11,$50,$26,$33,$01      ; 6C1B
        FCB    $11,$58,$26,$35,$00      ; 6C20  8th

* 명령 $0E: "1ST BONUS AT n PTS", 보너스가 반복되면 "AND THEN EVERY n PTS"도. 점수는 cmd_tmp 에서 조립한다(BCD 4바이트)
cmd_draw_bonus_info
        TST    <bonus_repeat            ; 6C25 0d4d  보너스 목숨 하나뿐
        BNE    b0_loc_6C45              ; 6C27 261c
        LDX    txt_1st_bonus            ; 6C29 be6c92  글 줄의 주소, 문자열 자체에서 읽는다
        LEAX   >-$1A0,X                 ; 6C2C 3089fe60  13 열 더 가서: 글 뒤
        LDU    #cmd_tmp                 ; 6C30 ce1070  그릴 수
        LDD    <first_bonus             ; 6C33 dc51  상위 4자리
        STD    <cmd_tmp                 ; 6C35 dd70

* 보너스 점수의 셋째 바이트는 여기서 버린다; 모든 설정에서 0이다
        CLR    <cmd_tmp2                ; 6C37 0f72  하위 4자리 0
        CLR    <cmd_tmp3                ; 6C39 0f73
        LDB    #$00                     ; 6C3B c600
        JSR    number_draw_10           ; 6C3D bd6845  앞은 빈칸
        LDB    #$06                     ; 6C40 c606  1ST BONUS AT
        JMP    attr_text_draw           ; 6C42 7e6a2b
b0_loc_6C45
        LDX    txt_1st_bonus            ; 6C45 be6c92  반복 보너스: 먼저 첫 줄의 수
        LEAX   >-$1A0,X                 ; 6C48 3089fe60  글 뒤
        LDU    #cmd_tmp                 ; 6C4C ce1070
        LDD    <first_bonus             ; 6C4F dc51  첫 보너스
        STD    <cmd_tmp                 ; 6C51 dd70
        CLR    <cmd_tmp2                ; 6C53 0f72  하위 4자리 0
        CLR    <cmd_tmp3                ; 6C55 0f73
        LDB    #$00                     ; 6C57 c600
        JSR    number_draw_10           ; 6C59 bd6845
        LDX    txt_then_every           ; 6C5C be6c78  둘째 줄
        LEAX   >-$1A0,X                 ; 6C5F 3089fe60  글 뒤
        LDU    #cmd_tmp                 ; 6C63 ce1070
        LDD    <bonus_interval          ; 6C66 dc4e  이후 보너스 목숨의 간격
        STD    <cmd_tmp                 ; 6C68 dd70
        CLR    <cmd_tmp2                ; 6C6A 0f72  하위 4자리 0
        CLR    <cmd_tmp3                ; 6C6C 0f73
        LDB    #$00                     ; 6C6E c600
        JSR    number_draw_10           ; 6C70 bd6845
        LDB    #$07                     ; 6C73 c607  이 문자열은 6번 문자열로 이어진다
        JMP    attr_text_draw           ; 6C75 7e6a2b

* attr_text_draw 용 문자열: 7번 "AND THEN  EVERY"와 "PTS"; 끝 표시가 없어 6번 문자열로 이어진다
txt_then_every
        FDB    $27B5                    ; 6C78  위치: 줄 21, 열 29
        FCB    $07                      ; 6C7A  속성 7
        FCC    /AND@THEN@@EVERY/        ; 6C7B  "AND THEN  EVERY"
        FCB    $2F                      ; 6C8A  다음 위치
        FDB    $24B5                    ; 6C8B  위치: 줄 21, 열 5
        FCB    $07                      ; 6C8D  속성 7
        FCC    /PTS/                    ; 6C8E  "PTS"
        FCB    $2F                      ; 6C91  다음 위치

* attr_text_draw 용 문자열: 6번 "1ST BONUS  AT"과 "PTS". 끝 표시 없이 여기로 이어지는 위 문자열 바로 뒤에 있어야 한다
txt_1st_bonus
        FDB    $27B2                    ; 6C92  위치: 줄 18, 열 29
        FCB    $05                      ; 6C94  속성 5
        FCC    /1ST@BONUS@@AT@@/        ; 6C95  "1ST BONUS  AT  "
        FCB    $2F                      ; 6CA4  다음 위치
        FDB    $24B2                    ; 6CA5  위치: 줄 18, 열 5
        FCB    $05                      ; 6CA7  속성 5
        FCC    /PTS?/                   ; 6CA8  "PTS", ? = 끝

* 명령 $0F: 아무 일도 안 함
cmd_nop_0f
        RTS                             ; 6CAC 39

* 명령 $10: "HIGH", "1UP", "2UP"과 최고 점수를 그린다; B b0 = 플레이어 1의 점수도, b1 = 플레이어 2의 점수도
cmd_draw_top_line
        STB    <cmd_tmp3                ; 6CAD d773  플레이어 비트
        LDB    #$00                     ; 6CAF c600  색 0
        LDY    #txt_high                ; 6CB1 108e6d10
        LDX    #K1_TILE_B+$220          ; 6CB5 8e2e20  줄 0, 열 17
        BSR    label_draw               ; 6CB8 8d42
        LDB    #$01                     ; 6CBA c601  효과 없음, digit_put 참조
        LDU    #high_score              ; 6CBC ce1118
        LDX    #K1_TILE_B+$261          ; 6CBF 8e2e61  줄 1, 열 19
        JSR    number_draw              ; 6CC2 bd685f
        LDY    #txt_1up                 ; 6CC5 108e6d15  1UP
        LDX    #K1_TILE_B+$340          ; 6CC9 8e2f40  줄 0, 열 26
        LDB    #$00                     ; 6CCC c600
        BSR    label_draw               ; 6CCE 8d2c
        LDY    #txt_2up                 ; 6CD0 108e6d19  2UP
        LDX    #K1_TILE_B+$E0           ; 6CD4 8e2ce0  줄 0, 열 7
        LDB    #$00                     ; 6CD7 c600
        BSR    label_draw               ; 6CD9 8d21
        LSR    <cmd_tmp3                ; 6CDB 0473  b0: 플레이어 1
        BCC    b0_loc_6CE1              ; 6CDD 2402
        BSR    top_line_score_p1        ; 6CDF 8d05
b0_loc_6CE1
        LSR    <cmd_tmp3                ; 6CE1 0473  b1: 플레이어 2
        BCS    top_line_score_p2        ; 6CE3 250c
        RTS                             ; 6CE5 39

* 맨 윗줄의 플레이어 1 점수
top_line_score_p1
        LDU    #p1_score                ; 6CE6 ce107c
        LDB    #$00                     ; 6CE9 c600
        LDX    #K1_TILE_B+$3A1          ; 6CEB 8e2fa1  줄 1, 열 29
        JMP    number_draw              ; 6CEE 7e685f
top_line_score_p2
        LDU    #p2_score                ; 6CF1 ce1088  플레이어 2의 점수
        LDB    #$00                     ; 6CF4 c600
        LDX    #K1_TILE_B+$121          ; 6CF6 8e2d21  줄 1, 열 9
        JMP    number_draw              ; 6CF9 7e685f

* Y의 문자들을 $3F 까지 그린다. 입력: X = 화면 주소, B = 속성
label_draw
        LDA    ,Y+                      ; 6CFC a6a0
        CMPA   #$3F                     ; 6CFE 813f  끝 표시
        BEQ    b0_loc_6D0F              ; 6D00 270d
        SUBA   #$30                     ; 6D02 8030  문자를 타일 코드로
        STB    >-$400,X                 ; 6D04 e789fc00
        STA    ,X                       ; 6D08 a784
        LEAX   <-$20,X                  ; 6D0A 3088e0  오른쪽 다음 열
        BRA    label_draw               ; 6D0D 20ed
b0_loc_6D0F
        RTS                             ; 6D0F 39

* label_draw 용 문자열: "HIGH"
txt_high
        FCC    /HIGH?/                  ; 6D10  "HIGH", ? = 끝

* label_draw 용 문자열: "1UP"
txt_1up FCC    /1UP?/                   ; 6D15  "1UP", ? = 끝

* label_draw 용 문자열: "2UP"
txt_2up FCC    /2UP?/                   ; 6D19  "2UP", ? = 끝
