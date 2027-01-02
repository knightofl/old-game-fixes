* bank2_service_texts - 시작 주소 $64A4, 뱅크 2
* 서비스 모드의 글자.

* 서비스 모드의 글, 인덱스: 글 번호
* 글: 화면 주소, 글자들(타일 = 코드 - $30, @ = 빈칸, [ = 아포스트로피), $2F = 새 주소가 이어짐, $3F = 끝
svc_text_table
        FDB    svc_text_18_io_read_test ; 64A4  00 요청되지 않음, 채움
        FDB    svc_text_18_io_read_test ; 64A6  01 요청되지 않음, 채움
        FDB    svc_text_18_io_read_test ; 64A8  02 요청되지 않음, 채움
        FDB    svc_text_18_io_read_test ; 64AA  03 요청되지 않음, 채움
        FDB    svc_text_18_io_read_test ; 64AC  04 요청되지 않음, 채움
        FDB    svc_text_18_io_read_test ; 64AE  05 요청되지 않음, 채움
        FDB    svc_text_18_io_read_test ; 64B0  06 요청되지 않음, 채움
        FDB    svc_text_18_io_read_test ; 64B2  07 요청되지 않음, 채움
        FDB    svc_text_18_io_read_test ; 64B4  08 요청되지 않음, 채움
        FDB    svc_text_18_io_read_test ; 64B6  09 요청되지 않음, 채움
        FDB    svc_text_18_io_read_test ; 64B8  0A 요청되지 않음, 채움
        FDB    svc_text_18_io_read_test ; 64BA  0B 요청되지 않음, 채움
        FDB    svc_text_18_io_read_test ; 64BC  0C 요청되지 않음, 채움
        FDB    svc_text_18_io_read_test ; 64BE  0D 요청되지 않음, 채움
        FDB    svc_text_18_io_read_test ; 64C0  0E 요청되지 않음, 채움
        FDB    svc_text_18_io_read_test ; 64C2  0F 요청되지 않음, 채움
        FDB    svc_text_18_io_read_test ; 64C4  10 요청되지 않음, 채움
        FDB    svc_text_18_io_read_test ; 64C6  11 요청되지 않음, 채움
        FDB    svc_text_18_io_read_test ; 64C8  12 요청되지 않음, 채움
        FDB    svc_text_18_io_read_test ; 64CA  13 요청되지 않음, 채움
        FDB    svc_text_18_io_read_test ; 64CC  14 요청되지 않음, 채움
        FDB    svc_text_18_io_read_test ; 64CE  15 요청되지 않음, 채움
        FDB    svc_text_18_io_read_test ; 64D0  16 요청되지 않음, 채움
        FDB    svc_text_18_io_read_test ; 64D2  17 요청되지 않음, 채움
        FDB    svc_text_18_io_read_test ; 64D4  18 IO READ TEST; 1P 2P; LEFT; COIN1; RIGHT;
        FDB    svc_text_19_coin_counter_test ; 64D6  19 COIN COUNTER TEST; COIN COUNTER
        FDB    svc_text_1a_dip_sw_select ; 64D8  1A DIP SW  SELECT; BONUS POINTS; DEMO SOUND
        FDB    svc_text_1b_coin1_coins_plays ; 64DA  1B COIN1    COINS   PLAYS
        FDB    svc_text_1c_coin2_coins_plays ; 64DC  1C COIN2    COINS   PLAYS
        FDB    svc_text_1d_free_play    ; 64DE  1D FREE  PLAY
        FDB    svc_text_1e_coin2_invalidity ; 64E0  1E COIN2  INVALIDITY
        FDB    svc_text_1f_first_at     ; 64E2  1F FIRST AT; PTS; AND AT EVERY; PTS
        FDB    svc_text_20_30000        ; 64E4  20 30000; 70000
        FDB    svc_text_21_40000        ; 64E6  21 40000; 80000
        FDB    svc_text_22_40000        ; 64E8  22 40000; 
        FDB    svc_text_23_50000        ; 64EA  23 50000; 
        FDB    svc_text_24_blank        ; 64EC  24 (빈칸)
        FDB    svc_text_25_on           ; 64EE  25 ON
        FDB    svc_text_26_off          ; 64F0  26 OFF
        FDB    svc_text_27_easy         ; 64F2  27 EASY
        FDB    svc_text_28_normal       ; 64F4  28 NORMAL
        FDB    svc_text_29_difficult    ; 64F6  29 DIFFICULT
        FDB    svc_text_2a_very_difficult ; 64F8  2A VERY DIFFICULT
        FDB    svc_text_2b_2p_alternating_upright ; 64FA  2B 2P ALTERNATING UPRIGHT - 요청되지 않음
        FDB    svc_text_2c_table_type   ; 64FC  2C TABLE TYPE - 요청되지 않음
        FDB    svc_text_2d_game_mode    ; 64FE  2D GAME MODE
        FDB    svc_text_2e_test_mode    ; 6500  2E TEST MODE
        FDB    svc_text_2f_stereo_sound ; 6502  2F STEREO SOUND
        FDB    svc_text_30_monaural_sound ; 6504  30 MONAURAL SOUND
        FDB    svc_text_31_screen_normal_position ; 6506  31 SCREEN NORMAL POSITION
        FDB    svc_text_32_screen_upside_down ; 6508  32 SCREEN UPSIDE DOWN
        FDB    svc_text_33_color_test   ; 650A  33 COLOR TEST
        FDB    svc_text_34_sound_test   ; 650C  34 SOUND TEST; SOUND CODE
        FDB    svc_text_35_2p_interactive_upright ; 650E  35 2P INTERACTIVE UPRIGHT - 요청되지 않음
        FDB    svc_text_36_logo_konami_1987 ; 6510  36 ~~~; ~~~~~~~~~~; ~~; : KONAMI 1987
svc_text_18_io_read_test
        FDB    $26C0                    ; 6512
        FCC    /IO@READ@TEST/           ; 6514
        FCB    $2F                      ; 6520
        FDB    $26A3                    ; 6521
        FCC    /1P@2P/                  ; 6523
        FCB    $2F                      ; 6528
        FDB    $2784                    ; 6529
        FCC    /LEFT/                   ; 652B
        FCB    $2F                      ; 652F
        FDB    $25C4                    ; 6530
        FCC    /COIN1/                  ; 6532
        FCB    $2F                      ; 6537
        FDB    $2786                    ; 6538
        FCC    /RIGHT/                  ; 653A
        FCB    $2F                      ; 653F
        FDB    $25C6                    ; 6540
        FCC    /COIN2/                  ; 6542
        FCB    $2F                      ; 6547
        FDB    $2788                    ; 6548
        FCC    /UP/                     ; 654A
        FCB    $2F                      ; 654C
        FDB    $25C8                    ; 654D
        FCC    /SERVICE/                ; 654F
        FCB    $2F                      ; 6556
        FDB    $278A                    ; 6557
        FCC    /DOWN/                   ; 6559
        FCB    $2F                      ; 655D
        FDB    $25CA                    ; 655E
        FCC    /1PSTART/                ; 6560
        FCB    $2F                      ; 6567
        FDB    $278C                    ; 6568
        FCC    /SHOOT/                  ; 656A
        FCB    $2F                      ; 656F
        FDB    $25CC                    ; 6570
        FCC    /2PSTART/                ; 6572
        FCB    $2F                      ; 6579
        FDB    $278E                    ; 657A
        FCC    /JUMP/                   ; 657C
        FCB    $2F                      ; 6580
        FDB    $2673                    ; 6581
        FCC    /1@2@3@4@5@6@7@8/        ; 6583
        FCB    $2F                      ; 6592
        FDB    $2795                    ; 6593
        FCC    /DIP@SW1/                ; 6595
        FCB    $2F                      ; 659C
        FDB    $2797                    ; 659D
        FCC    /DIP@SW2/                ; 659F
        FCB    $2F                      ; 65A6
        FDB    $2799                    ; 65A7
        FCC    /DIP@SW3/                ; 65A9
        FCB    $3F                      ; 65B0
svc_text_19_coin_counter_test
        FDB    $26E1                    ; 65B1
        FCC    /COIN@COUNTER@TEST/      ; 65B3
        FCB    $2F                      ; 65C4
        FDB    $26A9                    ; 65C5
        FCC    /COIN@COUNTER/           ; 65C7
        FCB    $3F                      ; 65D3
svc_text_1a_dip_sw_select
        FDB    $26C0                    ; 65D4
        FCC    /DIP@SW@@SELECT/         ; 65D6
        FCB    $2F                      ; 65E4
        FDB    $2766                    ; 65E5
        FCC    /BONUS@POINTS/           ; 65E7
        FCB    $2F                      ; 65F3
        FDB    $276E                    ; 65F4
        FCC    /DEMO@SOUND/             ; 65F6
        FCB    $2F                      ; 6600
        FDB    $2770                    ; 6601
        FCC    /DIFFICULTY/             ; 6603
        FCB    $2F                      ; 660D
        FDB    $2772                    ; 660E
        FCC    /PLAYER[S@LIVES/         ; 6610
        FCB    $3F                      ; 661E
svc_text_1b_coin1_coins_plays
        FDB    $2762                    ; 661F
        FCC    /COIN1@@@@COINS@@@PLAYS/ ; 6621
        FCB    $3F                      ; 6637
svc_text_1c_coin2_coins_plays
        FDB    $2764                    ; 6638
        FCC    /COIN2@@@@COINS@@@PLAYS/ ; 663A
        FCB    $3F                      ; 6650
svc_text_1d_free_play
        FDB    $2762                    ; 6651
        FCC    /FREE@@PLAY@@@@@@@@@@@@/ ; 6653
        FCB    $3F                      ; 6669
svc_text_1e_coin2_invalidity
        FDB    $2764                    ; 666A
        FCC    /COIN2@@INVALIDITY@@@@@/ ; 666C
        FCB    $3F                      ; 6682
svc_text_1f_first_at
        FDB    $2728                    ; 6683
        FCC    /FIRST@AT/               ; 6685
        FCB    $2F                      ; 668D
        FDB    $24A8                    ; 668E
        FCC    /PTS/                    ; 6690
        FCB    $2F                      ; 6693
        FDB    $272A                    ; 6694
        FCC    /AND@AT@EVERY/           ; 6696
        FCB    $2F                      ; 66A2
        FDB    $24AA                    ; 66A3
        FCC    /PTS/                    ; 66A5
        FCB    $3F                      ; 66A8
svc_text_20_30000
        FDB    $2588                    ; 66A9
        FCC    /@30000/                 ; 66AB
        FCB    $2F                      ; 66B1
        FDB    $258A                    ; 66B2
        FCC    /@70000/                 ; 66B4
        FCB    $3F                      ; 66BA
svc_text_21_40000
        FDB    $2588                    ; 66BB
        FCC    /@40000/                 ; 66BD
        FCB    $2F                      ; 66C3
        FDB    $258A                    ; 66C4
        FCC    /@80000/                 ; 66C6
        FCB    $3F                      ; 66CC
svc_text_22_40000
        FDB    $2588                    ; 66CD
        FCC    /@40000/                 ; 66CF
        FCB    $2F                      ; 66D5
        FDB    $272A                    ; 66D6
        FCC    /@@@@@@@@@@@@@@@@@@@@@@@@/ ; 66D8
        FCB    $3F                      ; 66F0
svc_text_23_50000
        FDB    $2588                    ; 66F1
        FCC    /@50000/                 ; 66F3
        FCB    $2F                      ; 66F9
        FDB    $272A                    ; 66FA
        FCC    /@@@@@@@@@@@@@@@@@@@@@@@@/ ; 66FC
        FCB    $3F                      ; 6714
svc_text_24_blank
        FDB    $2764                    ; 6715
        FCC    /@@@@@@@@@@@@@@@@@@@@@@/ ; 6717
        FCB    $3F                      ; 672D
svc_text_25_on
        FDB    $25EE                    ; 672E
        FCC    /ON@/                    ; 6730
        FCB    $3F                      ; 6733
svc_text_26_off
        FDB    $25EE                    ; 6734
        FCC    /OFF/                    ; 6736
        FCB    $3F                      ; 6739
svc_text_27_easy
        FDB    $25F0                    ; 673A
        FCC    /EASY@@@@@@@@@@/         ; 673C
        FCB    $3F                      ; 674A
svc_text_28_normal
        FDB    $25F0                    ; 674B
        FCC    /NORMAL@@@@@@@@/         ; 674D
        FCB    $3F                      ; 675B
svc_text_29_difficult
        FDB    $25F0                    ; 675C
        FCC    /DIFFICULT@@@@@/         ; 675E
        FCB    $3F                      ; 676C
svc_text_2a_very_difficult
        FDB    $25F0                    ; 676D
        FCC    /VERY@DIFFICULT/         ; 676F
        FCB    $3F                      ; 677D

* 요청되는 일 없음
svc_text_2b_2p_alternating_upright
        FDB    $2774                    ; 677E
        FCC    /2P@ALTERNATING@UPRIGHT/ ; 6780
        FCB    $3F                      ; 6796

* 요청되는 일 없음
svc_text_2c_table_type
        FDB    $2774                    ; 6797
        FCC    /TABLE@TYPE@@@@@@@@@@@@/ ; 6799
        FCB    $3F                      ; 67AF
svc_text_2d_game_mode
        FDB    $2778                    ; 67B0
        FCC    /GAME@MODE/              ; 67B2
        FCB    $3F                      ; 67BB
svc_text_2e_test_mode
        FDB    $2778                    ; 67BC
        FCC    /TEST@MODE/              ; 67BE
        FCB    $3F                      ; 67C7
svc_text_2f_stereo_sound
        FDB    $277A                    ; 67C8
        FCC    /STEREO@SOUND@@/         ; 67CA
        FCB    $3F                      ; 67D8
svc_text_30_monaural_sound
        FDB    $277A                    ; 67D9
        FCC    /MONAURAL@SOUND/         ; 67DB
        FCB    $3F                      ; 67E9
svc_text_31_screen_normal_position
        FDB    $2776                    ; 67EA
        FCC    /SCREEN@NORMAL@POSITION/ ; 67EC
        FCB    $3F                      ; 6802
svc_text_32_screen_upside_down
        FDB    $2776                    ; 6803
        FCC    /SCREEN@UPSIDE@DOWN@@@@/ ; 6805
        FCB    $3F                      ; 681B
svc_text_33_color_test
        FDB    $2681                    ; 681C
        FCC    /COLOR@TEST/             ; 681E
        FCB    $3F                      ; 6828
svc_text_34_sound_test
        FDB    $2681                    ; 6829
        FCC    /SOUND@TEST/             ; 682B
        FCB    $2F                      ; 6835
        FDB    $26CF                    ; 6836
        FCC    /SOUND@CODE/             ; 6838
        FCB    $3F                      ; 6842

* 요청되는 일 없음
svc_text_35_2p_interactive_upright
        FDB    $2774                    ; 6843
        FCC    /2P@INTERACTIVE@UPRIGHT/ ; 6845
        FCB    $3F                      ; 685B
svc_text_36_logo_konami_1987
        FDB    $26B8                    ; 685C
        FCB    $A0,$A1,$A2              ; 685E
        FCB    $2F                      ; 6861
        FDB    $26B9                    ; 6862
        FCB    $B0,$B1,$B2,$B3,$B4,$B5,$B6,$B7,$B8,$B9 ; 6864
        FCB    $2F                      ; 686E
        FDB    $26BA                    ; 686F
        FCB    $C0,$C1                  ; 6871
        FCB    $2F                      ; 6873
        FDB    $26DC                    ; 6874
        FCC    /:@KONAMI@1987/          ; 6876
        FCB    $3F                      ; 6883

* 칩 1을 2 x 2 타일 블록 하나($2F $2D 위에 $2E $2C)로 채운다: 글자 열, 이어서 주 레이어
svc_draw_pattern
        LDU    #$2E2C                   ; 6884 ce2e2c  주소가 아니라 타일 코드 한 쌍: $2E, $2C
        LDY    #$2F2D                   ; 6887 108e2f2d  블록의 다른 줄: $2F, $2D
        LDX    #K1_TILE_B+$41           ; 688B 8e2c41  글자 열, 블록의 둘째 줄은 한 줄 아래
        LDB    #$0E                     ; 688E c60e  한 방향으로 블록 14 개
        STB    <cmd_tmp                 ; 6890 d770
b2_loc_6892
        LDB    #$03                     ; 6892 c603  다른 방향으로 3개
        STB    <cmd_tmp1                ; 6894 d771
b2_loc_6896
        LDD    #$0000                   ; 6896 cc0000  속성 0
        STY    <$20,X                   ; 6899 10af8820  둘째 줄, 타일 두 개
        STD    >-$3E0,X                 ; 689D ed89fc20  속성은 타일보다 $400 아래
        STD    >-$400,X                 ; 68A1 ed89fc00
        STU    ,X++                     ; 68A5 ef81  첫째 줄, 다음 블록
        DEC    <cmd_tmp1                ; 68A7 0a71
        BNE    b2_loc_6896              ; 68A9 26eb
        STB    >IO_WATCHDOG             ; 68AB f7001e  긴 루프: 워치독을 달랜다
        LEAX   <$3A,X                   ; 68AE 30883a  다음 두 줄로
        DEC    <cmd_tmp                 ; 68B1 0a70
        BNE    b2_loc_6892              ; 68B3 26dd
        LDX    #K1_TILE_A+$40           ; 68B5 8e2440  주 레이어
        LDB    #$0E                     ; 68B8 c60e  블록 14 개
        STB    <cmd_tmp                 ; 68BA d770
b2_loc_68BC
        LDB    #$0F                     ; 68BC c60f  곱하기 15
        STB    <cmd_tmp1                ; 68BE d771
b2_loc_68C0
        LDD    #$0000                   ; 68C0 cc0000  속성 0
        STY    <$20,X                   ; 68C3 10af8820  둘째 줄
        STD    >-$3E0,X                 ; 68C7 ed89fc20  속성
        STD    >-$400,X                 ; 68CB ed89fc00
        STU    ,X++                     ; 68CF ef81  첫째 줄, 다음 블록
        DEC    <cmd_tmp1                ; 68D1 0a71
        BNE    b2_loc_68C0              ; 68D3 26eb
        STB    >IO_WATCHDOG             ; 68D5 f7001e  다시 워치독
        LEAX   <$22,X                   ; 68D8 308822  다음 두 줄
        DEC    <cmd_tmp                 ; 68DB 0a70
        BNE    b2_loc_68BC              ; 68DD 26dd
        RTS                             ; 68DF 39

* 사운드 테스트의 소리 번호 B(0-$43)를 사운드 큐에 넣는다
svc_send_sound
        LDA    <dsw3_inv                ; 68E0 962d
        BITA   #$04                     ; 68E2 8504  쓸모없는 검사: 어느 쪽이든 다음 명령으로 간다, 소리는 늘 보냄
        BNE    b2_loc_68EA              ; 68E4 2604
        TST    <demo_sound_on           ; 68E6 0d4a  데모 소리도 같음
        BNE    b2_loc_68EA              ; 68E8 2600
b2_loc_68EA
        LDU    <snd_q_write             ; 68EA de10  sound_enqueue 의 자체 사본
        LDY    #svc_sound_codes         ; 68EC 108e6901
        CLRA                            ; 68F0 4f
        LDB    D,Y                      ; 68F1 e6ab  번호를 소리 코드로
        STB    ,U+                      ; 68F3 e7c0
        CMPU   #$11EF                   ; 68F5 118311ef  큐의 끝?
        BLS    b2_loc_68FE              ; 68F9 2303
        LDU    #snd_queue               ; 68FB ce11b0  처음부터 다시
b2_loc_68FE
        STU    <snd_q_write             ; 68FE df10
        RTS                             ; 6900 39

* 사운드 테스트의 소리 코드. 인덱스: 소리 번호; 마지막은 $80
svc_sound_codes
        FCB    $00,$05,$06,$07,$08,$09,$0A,$0B,$0C,$0D,$0E,$0F,$10,$11,$12,$13 ; 6901
        FCB    $14,$15,$16,$17,$18,$19,$1A,$1B,$1C,$1D,$1E,$1F,$20,$21,$22,$23 ; 6911
        FCB    $24,$25,$26,$27,$28,$29,$2A,$2B,$2C,$2D,$2E,$2F,$30,$31,$32,$33 ; 6921
        FCB    $34,$35,$36,$37,$38,$39,$3A,$3B,$40,$41,$42,$43,$44,$45,$46,$47 ; 6931
        FCB    $48,$49,$4A,$80          ; 6941

* 빈 곳: 6BFF 까지 $FF 699 바이트
svc_sound_codes_end
        FILL   $FF,699                  ; 6945

* 서비스 모드의 화면들, 인덱스 svc_screen
svc_screen_table
        FDB    svc_init_palette         ; 6C00  0 준비
        FDB    svc_io_test              ; 6C02  1 입력
        FDB    svc_coin_test            ; 6C04  2 코인 카운터
        FDB    svc_dip_screen           ; 6C06  3 스위치
        FDB    svc_pattern_screen       ; 6C08  4 무늬
        FDB    svc_color_test           ; 6C0A  색 5개
        FDB    svc_sound_test           ; 6C0C  6 소리
        FDB    svc_restart              ; 6C0E  7 화면 1로 돌아감

* 코인과 플레이 수, 인덱스: 반전한 DSW1 니블 0-14 (15 = 무료 플레이 또는 무효)
svc_coinage_table
        FCB    $01,$01                  ; 6C10
        FCB    $01,$02                  ; 6C12
        FCB    $01,$03                  ; 6C14
        FCB    $01,$04                  ; 6C16
        FCB    $01,$05                  ; 6C18
        FCB    $01,$06                  ; 6C1A
        FCB    $01,$07                  ; 6C1C
        FCB    $02,$01                  ; 6C1E
        FCB    $02,$03                  ; 6C20
        FCB    $02,$05                  ; 6C22
        FCB    $03,$01                  ; 6C24
        FCB    $03,$02                  ; 6C26
        FCB    $03,$04                  ; 6C28
        FCB    $04,$01                  ; 6C2A
        FCB    $04,$03                  ; 6C2C

* 보너스 목숨의 글 번호, 인덱스: 반전한 DSW2 b3-4
svc_bonus_texts
        FCB    $20,$21,$22,$23          ; 6C2E

* 난이도의 글 번호, 인덱스: DSW2 b5-6
svc_difficulty_texts
        FCB    $2A,$29,$28,$27          ; 6C32

* 목숨 수, 인덱스: DSW2 b0-1. 버그, 관찰: 둘째 항목은 4인데 게임은 5를 준다(lives_table, b0:6547)
svc_lives_digits
        FCB    $07,$04,$03,$02          ; 6C36

* 색 테스트의 막대 여덟 개의 타일 코드
svc_color_bar_tiles
        FCB    $10,$31,$32,$38,$37,$36,$3B,$3F ; 6C3A

* 작은 블록들의 타일 코드: 그리는 순서로 7, 3, 4, 6, 1, 6, 1개짜리 행
svc_color_block_tiles
        FCB    $39,$3A,$3B,$3C,$3D,$3E,$3F ; 6C42
        FCB    $01,$02,$03              ; 6C49
        FCB    $33,$34,$35,$36          ; 6C4C
        FCB    $04,$05,$06,$07,$08,$09  ; 6C50
        FCB    $37                      ; 6C56
        FCB    $0A,$0B,$0C,$0D,$0E,$0F  ; 6C57
        FCB    $38                      ; 6C5D

* 16 색 팔레트 세 개(xBGR 555, 상위 바이트 먼저), PALETTE+$60, +$A0, +$E0 에 복사
svc_palettes
        FDB    $0000,$2C1D,$01FF,$4E74,$77BD,$0000,$0000,$0000 ; 6C5E
        FDB    $0000,$1CE7,$2D6B,$3DEF,$4E73,$5EF7,$6F7B,$7FFF ; 6C6E
        FDB    $0000,$0007,$000B,$000F,$00E0,$0160,$01E0,$0260 ; 6C7E
        FDB    $02E0,$0360,$1C00,$2C00,$3C00,$4C00,$5C00,$6C00 ; 6C8E
        FDB    $0000,$03FF,$7C1F,$0013,$0017,$001B,$001F,$03E0 ; 6C9E
        FDB    $7C00,$1CE7,$2D6B,$3DEF,$4E73,$5EF7,$6F7B,$7FFF ; 6CAE

* 빈 곳: 뱅크 끝까지 $FF
        FILL   $FF,4930                 ; 6CBE
