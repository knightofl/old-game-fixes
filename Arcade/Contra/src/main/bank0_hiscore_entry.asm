* bank0_hiscore_entry - 시작 주소 $7AFA, 뱅크 0
* 이름 입력 화면.

* 게임 단계 7(마지막 게임 뒤), 하위 단계 2: 두 점수를 순위에 끼워 넣고, 표를 그리고, 글자 3개 입력을 준비한다.
* 작업 영역 $3300: 플레이어당 5바이트: +0 색(3 = 플레이어 1, 2 = 플레이어 2, 0 = 목록에 없음), +1 워드 순위표의 다음 글자, +3 워드 그 타일 주소. +$10 입력한 글자 수.
name_entry_init
        TST    <clear_busy              ; 7AFA 0d6e
        LBNE   b0_loc_7BC0              ; 7AFC 102600c0  아직 화면을 지우는 중
        LDX    #p1_score                ; 7B00 8e107c  플레이어 1의 점수
        LDY    #hs_p1_colour            ; 7B03 108e3300
        LDU    #rank_table_score        ; 7B07 ce1124  첫 순위 항목의 점수 부분
        LDA    #$02                     ; 7B0A 8602  플레이어 1 = 2, 플레이어 2 = 1
        STA    <tmp54                   ; 7B0C 9754
        CLR    <tmp55                   ; 7B0E 0f55  tmp55: 순위 0-7
        LDA    #$0F                     ; 7B10 860f  처음에는 느린 깜박임
        STA    <$11,Y                   ; 7B12 a7a811
        STA    <$16,Y                   ; 7B15 a7a816  순위 $0F: 목록에 없음
        STA    <$17,Y                   ; 7B18 a7a817
b0_loc_7B1B
        LDD    ,X                       ; 7B1B ec84  BCD 4바이트 비교
        SUBD   ,U                       ; 7B1D a3c4
        BCS    b0_loc_7B29              ; 7B1F 2508  더 낮음: 다음 순위
        BHI    b0_loc_7B35              ; 7B21 2212  더 높음: 여기에 끼워 넣는다
        LDD    <<2,X                    ; 7B23 ec02
        SUBD   <<2,U                    ; 7B25 a342
        BCC    b0_loc_7B35              ; 7B27 240c  같은 점수: 새것이 앞선다
b0_loc_7B29
        LEAU   <<8,U                    ; 7B29 3348  다음 항목
        INC    <tmp55                   ; 7B2B 0c55
        LDA    <tmp55                   ; 7B2D 9655
        CMPA   #$08                     ; 7B2F 8108  항목 8개
        BNE    b0_loc_7B1B              ; 7B31 26e8
        BRA    b0_loc_7B78              ; 7B33 2043  점수가 모자람
b0_loc_7B35
        LEAU   <<-4,U                   ; 7B35 335c  항목의 시작: 이름
        STU    <<1,Y                    ; 7B37 ef21
        CMPU   #$1158                   ; 7B39 11831158  마지막 항목: 옮길 것 없음
        BEQ    b0_loc_7B4F              ; 7B3D 2710
        PSHS   U                        ; 7B3F 3440
        LDU    #rank_table_last         ; 7B41 ce1158  여기부터 모든 항목을 하나씩 아래로 옮긴다
b0_loc_7B44
        LDA    ,-U                      ; 7B44 a6c2
        STA    <<8,U                    ; 7B46 a748  마지막 항목은 빠진다
        CMPU   <<1,Y                    ; 7B48 11a321
        BHI    b0_loc_7B44              ; 7B4B 22f7
        PULS   U                        ; 7B4D 3540
b0_loc_7B4F
        INC    hs_players               ; 7B4F 7c3313  이름을 입력할 플레이어 한 명 더
        LDD    #$1111                   ; 7B52 cc1111  "AAA" (타일 $11 = A)
        STD    ,U                       ; 7B55 edc4
        STD    <<2,U                    ; 7B57 ed42
        LDD    ,X                       ; 7B59 ec84  점수를 복사
        STD    <<4,U                    ; 7B5B ed44
        LDD    <<2,X                    ; 7B5D ec02
        STD    <<6,U                    ; 7B5F ed46
        LDU    #K1_TILE_A+$229          ; 7B61 ce2629  1위 첫 글자의 타일
        LDA    <tmp55                   ; 7B64 9655
        LSLA                            ; 7B66 48  순위당 2열
        LEAU   A,U                      ; 7B67 33c6
        STU    <<3,Y                    ; 7B69 ef23
        LDA    <tmp54                   ; 7B6B 9654  색 3 또는 2
        INCA                            ; 7B6D 4c
        STA    ,Y                       ; 7B6E a7a4
        DECA                            ; 7B70 4a
        DECA                            ; 7B71 4a
        LSLA                            ; 7B72 48
        LDU    #name_rank_table         ; 7B73 ce7bd8  0 = 플레이어 2, 1 = 플레이어 1
        JSR    [A,U]                    ; 7B76 add6
b0_loc_7B78
        LEAX   <<$0C,X                  ; 7B78 300c  다음 플레이어
        LEAY   <<5,Y                    ; 7B7A 3125
        LDU    #rank_table_score        ; 7B7C ce1124  맨 위부터 다시 찾는다
        CLR    <tmp55                   ; 7B7F 0f55
        DEC    <tmp54                   ; 7B81 0a54
        BNE    b0_loc_7B1B              ; 7B83 2696
        LDA    hs_players               ; 7B85 b63313  목록에 든 사람이 있나?
        BEQ    b0_loc_7BBA              ; 7B88 2730
        LDB    #$45                     ; 7B8A c645  사운드 $45
        JSR    sound_request_b0         ; 7B8C bd7d43
        LDD    #$0200                   ; 7B8F cc0200  글자 색 0
        JSR    cmd_add_b0               ; 7B92 bd6d94
        LDD    #$0107                   ; 7B95 cc0107  메시지 7(그림 문자)
        JSR    cmd_add_b0               ; 7B98 bd6d94
        LDD    #$0D00                   ; 7B9B cc0d00  명령 $0D: 순위표
        JSR    cmd_add_b0               ; 7B9E bd6d94
        LDD    #$010A                   ; 7BA1 cc010a  메시지 $0A
        JSR    cmd_add_b0               ; 7BA4 bd6d94
        LDD    #$1003                   ; 7BA7 cc1003  명령 $10: 두 점수와 최고 점수
        JSR    cmd_add_b0               ; 7BAA bd6d94
        LDY    #hs_p1_colour            ; 7BAD 108e3300  각 플레이어의 줄을 색칠한다
        BSR    name_line_colour         ; 7BB1 8d0e
        LEAY   <<5,Y                    ; 7BB3 3125
        BSR    name_line_colour         ; 7BB5 8d0a
        INC    <sub_step                ; 7BB7 0c07  하위 단계 3: 이름 입력
        RTS                             ; 7BB9 39
b0_loc_7BBA
        INC    <sub_step                ; 7BBA 0c07  아무도 없음: 하위 단계 5, 어트랙트 모드로 돌아감
        INC    <sub_step                ; 7BBC 0c07
        INC    <sub_step                ; 7BBE 0c07
b0_loc_7BC0
        RTS                             ; 7BC0 39

* 플레이어 기록 Y의 순위 줄을 색칠한다, 20 글자.
name_line_colour
        LDB    #$14                     ; 7BC1 c614
        LDA    ,Y                       ; 7BC3 a6a4  목록에 없음
        BEQ    b0_loc_7BD7              ; 7BC5 2710
        LDU    <<3,Y                    ; 7BC7 ee23
        LEAU   >$E0,U                   ; 7BC9 33c900e0  이름에서 7글자 왼쪽
b0_loc_7BCD
        STA    >-$400,U                 ; 7BCD a7c9fc00  색 RAM
        LEAU   <-$20,U                  ; 7BD1 33c8e0  오른쪽 다음 글자
        DECB                            ; 7BD4 5a
        BNE    b0_loc_7BCD              ; 7BD5 26f6
b0_loc_7BD7
        RTS                             ; 7BD7 39

* 인덱스: 0 플레이어 2, 1 플레이어 1. 끼워 넣은 뒤 호출된다.
name_rank_table
        FDB    name_rank_p2             ; 7BD8
        FDB    name_rank_p1             ; 7BDA

* 플레이어 1의 순위를 기억한다.
name_rank_p1
        LDA    <tmp55                   ; 7BDC 9655
        STA    hs_p1_rank               ; 7BDE b73316
        RTS                             ; 7BE1 39

* 플레이어 2의 순위를 기억한다; 플레이어 1과 같거나 위면 그 항목이 하나 내려갔으므로 플레이어 1의 포인터도 옮긴다.
* 버그: 순위는 0-7인데 "목록에서 빠짐"을 8이 아니라 9로 검사한다: 마지막 자리에서 밀려난 플레이어 1이 표 뒤의 $1160 에 KONAMI 로고의 타일로 이름을 계속 입력한다(관찰, 점수는 강제; analysis/bugs/maps.md)
name_rank_p2
        LDA    <tmp55                   ; 7BE2 9655
        STA    hs_p2_rank               ; 7BE4 b73317
        CMPA   hs_p1_rank               ; 7BE7 b13316
        BHI    b0_loc_7C0E              ; 7BEA 2222  플레이어 2가 더 낮음: 바뀌는 것 없음
        LDD    hs_p1_name_ptr           ; 7BEC fc3301  다음 순위 항목
        ADDD   #$0008                   ; 7BEF c30008
        STD    hs_p1_name_ptr           ; 7BF2 fd3301
        LDD    hs_p1_tile_ptr           ; 7BF5 fc3303  화면의 다음 줄
        ADDD   #$0002                   ; 7BF8 c30002
        STD    hs_p1_tile_ptr           ; 7BFB fd3303
        INC    hs_p1_rank               ; 7BFE 7c3316  플레이어 1의 순위
        LDA    hs_p1_rank               ; 7C01 b63316
        CMPA   #$09                     ; 7C04 8109  순위 7에서는 여기에 오지 않음(8이 됨)
        BNE    b0_loc_7C0E              ; 7C06 2606
        CLR    hs_p1_colour             ; 7C08 7f3300  플레이어 1이 목록 밖: 한계값이 잘못되어 여기에 오지 않음
        DEC    hs_players               ; 7C0B 7a3313
b0_loc_7C0E
        RTS                             ; 7C0E 39

* 게임 단계 7, 하위 단계 3: 이름 입력. 8프레임마다 스틱으로 글자를 바꾸고, 버튼(매 프레임 검사)으로 확정한다. 스타트 버튼이나 $FF * 8프레임 경과로 끝난다.
name_entry
        LDA    <sys_input_prev          ; 7C0F 9632
        COMA                            ; 7C11 43
        ANDA   <sys_input               ; 7C12 942e  스타트 1 또는 2가 새로 눌림
        ANDA   #$18                     ; 7C14 8418
        LBNE   b0_loc_7CD6              ; 7C16 102600bc  이름 입력을 끝낸다
        LDA    <frame_count             ; 7C1A 9618
        ANDA   #$07                     ; 7C1C 8407
        CMPA   #$07                     ; 7C1E 8107  8프레임마다
        BNE    b0_loc_7C4E              ; 7C20 262c
        LDY    #hs_p1_colour            ; 7C22 108e3300  플레이어 1
        LDX    #p1_input                ; 7C26 8e102f
        BSR    name_change_letter       ; 7C29 8d34
        LEAY   <<5,Y                    ; 7C2B 3125  플레이어 2
        LDX    #p2_input                ; 7C2D 8e1030
        BSR    name_change_letter       ; 7C30 8d2d
        INC    hs_time                  ; 7C32 7c330f  8프레임 단위의 시간
        LDA    hs_time                  ; 7C35 b6330f
        CMPA   #$FF                     ; 7C38 81ff  시간 지남
        LBEQ   b0_loc_7CD6              ; 7C3A 10270098
        ANDA   #$C0                     ; 7C3E 84c0  시간의 4분의 1이 지날 때마다 ...
        CMPA   hs_time_quarter          ; 7C40 b13312
        LBEQ   b0_loc_7CDA              ; 7C43 10270093
        STA    hs_time_quarter          ; 7C47 b73312  ... 그것을 기억하고 ...
        LSR    hs_flash_mask            ; 7C4A 743311  ... 두 배 빠르게 깜박인다
        RTS                             ; 7C4D 39
b0_loc_7C4E
        LDY    #hs_p1_colour            ; 7C4E 108e3300  그 밖의 프레임: 깜박임과 버튼만
        LDX    #p1_input                ; 7C52 8e102f
        BSR    name_flash_button        ; 7C55 8d34
        LEAY   <<5,Y                    ; 7C57 3125
        LDX    #p2_input                ; 7C59 8e1030  플레이어 2
        BSR    name_flash_button        ; 7C5C 8d2d
        RTS                             ; 7C5E 39

* Y = 플레이어의 기록, X = 입력 바이트. 스틱 오른쪽: 다음 글자, 왼쪽: 이전 글자.
name_change_letter
        LDA    ,Y                       ; 7C5F a6a4
        LBEQ   b0_loc_7CDA              ; 7C61 10270075  이 플레이어는 입력하지 않음
        JSR    name_flash_letter        ; 7C65 bd7cfb  글자를 깜박인다
        LDU    <<3,Y                    ; 7C68 ee23
        LDA    ,U                       ; 7C6A a6c4  현재 글자의 타일
        LDB    ,X                       ; 7C6C e684
        BITB   #$02                     ; 7C6E c502  오른쪽
        BNE    b0_loc_7C77              ; 7C70 2605
        BITB   #$01                     ; 7C72 c501  왼쪽
        BNE    b0_loc_7C80              ; 7C74 260a
        RTS                             ; 7C76 39
b0_loc_7C77
        INCA                            ; 7C77 4c
        CMPA   #$2C                     ; 7C78 812c  타일 $0D-$2B, 그다음은 처음으로
        BNE    b0_loc_7C87              ; 7C7A 260b
        LDA    #$0D                     ; 7C7C 860d
        BRA    b0_loc_7C87              ; 7C7E 2007
b0_loc_7C80
        DECA                            ; 7C80 4a
        CMPA   #$0C                     ; 7C81 810c  첫 글자보다 아래: 마지막 글자
        BNE    b0_loc_7C87              ; 7C83 2602
        LDA    #$2B                     ; 7C85 862b
b0_loc_7C87
        STA    ,U                       ; 7C87 a7c4  표시한다
        BRA    b0_loc_7C91              ; 7C89 2006

name_flash_button
        LDA    ,Y                       ; 7C8B a6a4
        BEQ    b0_loc_7CDA              ; 7C8D 274b  이 플레이어는 입력하지 않음
        BSR    name_flash_letter        ; 7C8F 8d6a
b0_loc_7C91
        LDA    <<4,X                    ; 7C91 a604  +4: 이전 프레임의 입력
        COMA                            ; 7C93 43
        ANDA   ,X                       ; 7C94 a484
        ANDA   #$30                     ; 7C96 8430  버튼 1 또는 2가 새로 눌림
        BEQ    b0_loc_7CDA              ; 7C98 2740
        PSHS   Y                        ; 7C9A 3420
        LDB    #$3A                     ; 7C9C c63a  사운드 $3A
        JSR    sound_request_b0         ; 7C9E bd7d43
        PULS   Y                        ; 7CA1 3520
        LDU    <<3,Y                    ; 7CA3 ee23
        CLR    >-$400,U                 ; 7CA5 6fc9fc00  확정된 글자: 색 0
        LDA    ,U                       ; 7CA9 a6c4
        LEAU   <-$20,U                  ; 7CAB 33c8e0  화면의 다음 위치
        STU    <<3,Y                    ; 7CAE ef23
        LDU    <<1,Y                    ; 7CB0 ee21
        STA    ,U+                      ; 7CB2 a7c0  글자를 순위표에 저장
        STU    <<1,Y                    ; 7CB4 ef21
        INC    <$10,Y                   ; 7CB6 6ca810  입력한 글자 수
        LDA    <$10,Y                   ; 7CB9 a6a810
        CMPA   #$03                     ; 7CBC 8103  세 글자
        BNE    b0_loc_7CDA              ; 7CBE 261a
        LDA    ,Y                       ; 7CC0 a6a4  마지막 깜박임에 쓸 색을 +1에 둔다
        STA    <<1,Y                    ; 7CC2 a721
        CLR    ,Y                       ; 7CC4 6fa4  이 플레이어는 끝남
        DEC    hs_players               ; 7CC6 7a3313
        BNE    b0_loc_7CDA              ; 7CC9 260f  다른 플레이어는 아직 입력 중
        CLR    hs_time                  ; 7CCB 7f330f  시간 카운터를 다시 시작
        LDB    #$80                     ; 7CCE c680  사운드 $80
        JSR    sound_request_b0         ; 7CD0 bd7d43
        INC    <sub_step                ; 7CD3 0c07  하위 단계 4: 마지막 깜박임
        RTS                             ; 7CD5 39
b0_loc_7CD6
        INC    <sub_step                ; 7CD6 0c07  하위 단계 두 개 앞으로: 끝
        INC    <sub_step                ; 7CD8 0c07
b0_loc_7CDA
        RTS                             ; 7CDA 39

* 게임 단계 7, 하위 단계 4: 새 항목의 줄을 $D0 프레임 동안 또는 스타트 버튼을 누를 때까지 깜박인다. 그 뒤 874E 가 어트랙트 모드로 되돌린다.
name_entry_end
        LDY    #hs_p1_colour            ; 7CDB 108e3300
        BSR    name_flash_line          ; 7CDF 8d35  플레이어 1
        LEAY   <<5,Y                    ; 7CE1 3125
        BSR    name_flash_line          ; 7CE3 8d31  플레이어 2
        LDA    <sys_input_prev          ; 7CE5 9632
        COMA                            ; 7CE7 43
        ANDA   <sys_input               ; 7CE8 942e  스타트 1 또는 2가 새로 눌림
        ANDA   #$18                     ; 7CEA 8418
        BNE    b0_loc_7CF8              ; 7CEC 260a
        INC    hs_time                  ; 7CEE 7c330f
        LDA    hs_time                  ; 7CF1 b6330f
        CMPA   #$D0                     ; 7CF4 81d0  $D0프레임
        BNE    b0_loc_7CFA              ; 7CF6 2602
b0_loc_7CF8
        INC    <sub_step                ; 7CF8 0c07  하위 단계 5
b0_loc_7CFA
        RTS                             ; 7CFA 39

* frame_count 에서 hs_flash_mask 의 비트가 모두 1일 때마다 현재 글자의 색을 0과 플레이어 색 사이에서 바꾼다.
name_flash_letter
        LDA    <frame_count             ; 7CFB 9618
        ANDA   hs_flash_mask            ; 7CFD b43311
        CMPA   hs_flash_mask            ; 7D00 b13311
        BNE    b0_loc_7D42              ; 7D03 263d  아직 아님
        LDU    <<3,Y                    ; 7D05 ee23
        LDA    >-$400,U                 ; 7D07 a6c9fc00  글자의 색
        EORA   ,Y                       ; 7D0B a8a4  같음: 결과 0
        BEQ    b0_loc_7D11              ; 7D0D 2702
        LDA    ,Y                       ; 7D0F a6a4  아니면 플레이어 색
b0_loc_7D11
        STA    >-$400,U                 ; 7D11 a7c9fc00
        RTS                             ; 7D15 39

* 줄 전체(20 글자)에 같은 일을 8프레임마다 한다. 색은 +1에 있다. 4 이상 = 포인터, 이 플레이어는 아직 끝나지 않았다.
name_flash_line
        LDA    <<1,Y                    ; 7D16 a621  0: 목록에 든 적 없음
        BEQ    b0_loc_7D42              ; 7D18 2728
        CMPA   #$04                     ; 7D1A 8104  이름 입력이 끝나지 않음
        BCC    b0_loc_7D42              ; 7D1C 2424
        LDA    <frame_count             ; 7D1E 9618
        ANDA   #$07                     ; 7D20 8407
        CMPA   #$07                     ; 7D22 8107  8프레임마다
        BNE    b0_loc_7D42              ; 7D24 261c
        LDB    #$14                     ; 7D26 c614
        LDU    <<3,Y                    ; 7D28 ee23
        LEAU   >$140,U                  ; 7D2A 33c90140  이름 끝에서 왼쪽으로 10 글자
        LDA    >-$400,U                 ; 7D2E a6c9fc00  첫 글자가 전체를 결정
        EORA   <<1,Y                    ; 7D32 a821
        BEQ    b0_loc_7D38              ; 7D34 2702
        LDA    <<1,Y                    ; 7D36 a621  플레이어 색
b0_loc_7D38
        STA    >-$400,U                 ; 7D38 a7c9fc00
        LEAU   <-$20,U                  ; 7D3C 33c8e0  다음 문자
        DECB                            ; 7D3F 5a
        BNE    b0_loc_7D38              ; 7D40 26f6
b0_loc_7D42
        RTS                             ; 7D42 39

* 소리 B를 요청한다. 고정 ROM의 89A3 과 같다.
sound_request_b0
        LDA    <dsw3_inv                ; 7D43 962d
        BITA   #$04                     ; 7D45 8504  서비스 모드
        BNE    b0_loc_7D51              ; 7D47 2608
        TST    <demo_sound_on           ; 7D49 0d4a  데모 소리 켜짐
        BNE    b0_loc_7D51              ; 7D4B 2604
        TST    <game_running            ; 7D4D 0d17  어트랙트 모드에서는 무음
        BEQ    b0_loc_7D60              ; 7D4F 270f
b0_loc_7D51
        LDU    <snd_q_write             ; 7D51 de10
        STB    ,U+                      ; 7D53 e7c0
        CMPU   #$11EF                   ; 7D55 118311ef  큐 끝에서 되감기
        BLS    b0_loc_7D5E              ; 7D59 2303
        LDU    #snd_queue               ; 7D5B ce11b0
b0_loc_7D5E
        STU    <snd_q_write             ; 7D5E df10
b0_loc_7D60
        RTS                             ; 7D60 39

* 쓰이지 않음: 뱅크 끝까지 $FF
        FILL   $FF,671                  ; 7D61
