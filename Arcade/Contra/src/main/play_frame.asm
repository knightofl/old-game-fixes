* play_frame - 시작 주소 $8778
* 플레이 중 한 프레임의 순서와 입력, 화면 지우기 명령, 플레이어 참가, 소환 지점 초기화, 사운드 대기열.

* 플레이어 X의 입력을 cur_input / cur_input_prev 로 가져온다; 데모에서는 스크립트에서. 뱅크 6을 선택한 상태로 $9D7F 에서 호출된다.
player_get_input
        TST    <game_running            ; 8778 0d17  실제 게임인가?
        BEQ    loc_878D                 ; 877A 2711
        LDA    <<-$0D,X                 ; 877C a613  플레이어 기록의 -0D: 0 플레이어 1, 1 플레이어 2
        BNE    loc_8786                 ; 877E 2606
        LDA    <p1_input                ; 8780 962f  플레이어 1
        LDB    <p1_input_prev           ; 8782 d633
        BRA    loc_878A                 ; 8784 2004
loc_8786
        LDA    <p2_input                ; 8786 9630  플레이어 2
        LDB    <p2_input_prev           ; 8788 d634
loc_878A
        STD    <cur_input               ; 878A dd38  cur_input 및 cur_input_prev
loc_878C
        RTS                             ; 878C 39
loc_878D
        LDA    <<-$0D,X                 ; 878D a613  데모
        BNE    loc_87E9                 ; 878F 2658
        LDA    <demo_no_p2              ; 8791 9600  항상 0, demo_no_p2 참고
        BNE    loc_87C6                 ; 8793 2631
        LDD    demo_p2_delay            ; 8795 fc5b0e  플레이어 2의 등장까지 센다
        BEQ    loc_87C6                 ; 8798 272c  이미 참가함
        CMPD   #$0001                   ; 879A 10830001  마지막 프레임: 이제 플레이어 2가 참가
        BNE    loc_87C0                 ; 879E 2620
        CLRA                            ; 87A0 4f  아래에서 읽는 스크립트는 뱅크 6에 있는데 여기는 뱅크 0. 해는 없다: 플레이어 2는 호출 302 에 등장하고, 스크립트 1은 호출 280 다음에 355 에서 읽는다
        STA    IO_BANKSWITCH            ; 87A1 b77000
        LDA    <players_active          ; 87A4 9615
        ORA    #$02                     ; 87A6 8a02  b1 = 플레이어 2
        STA    <players_active          ; 87A8 9715
        PSHS   X                        ; 87AA 3410
        LDX    #p2_obj                  ; 87AC 8e12c0  기록의 중간이 아닌 시작
        LDA    #$01                     ; 87AF 8601  플레이어 번호 1
        STA    <<3,X                    ; 87B1 a703
        JSR    player_record_init       ; 87B3 bd6f36  기록을 준비
        LDD    #player_body_by_state_p2_air_w0_loop ; 87B6 cc6888  $886D 와 같은 값
        STD    <<$0A,X                  ; 87B9 ed0a
        PULS   X                        ; 87BB 3510
        LDD    demo_p2_delay            ; 87BD fc5b0e
loc_87C0
        SUBD   #$0001                   ; 87C0 830001
        STD    demo_p2_delay            ; 87C3 fd5b0e
loc_87C6
        BSR    demo_p1_step             ; 87C6 8d07  플레이어 1 스크립트의 다음 단계
        LDA    <demo_p1_input           ; 87C8 9631
        LDB    <demo_p1_input_prev      ; 87CA d635
        STD    <cur_input               ; 87CC dd38  스크립트에서 온 조이스틱 비트
        RTS                             ; 87CE 39

* 플레이어 1의 입력 스크립트: 입력, 프레임 수의 쌍. 프레임 수 = 0이면 플레이어를 죽여 데모를 끝낸다.
demo_p1_step
        LDA    <demo_p1_input           ; 87CF 9631
        STA    <demo_p1_input_prev      ; 87D1 9735
        LDU    <demo_p1_script          ; 87D3 de3b
        DEC    <demo_p1_timer           ; 87D5 0a3a  이 입력의 프레임이 남았나?
        BNE    loc_878C                 ; 87D7 26b3
        LDD    ,U++                     ; 87D9 ecc1  다음 쌍, 뱅크 6
        STA    <demo_p1_input           ; 87DB 9731
        STB    <demo_p1_timer           ; 87DD d73a
        BNE    loc_87E6                 ; 87DF 2605  끝이 아님
        LDD    #$FF00                   ; 87E1 ccff00  상태 FF(죽는 중), 단계 0. 도달하지 않음: 플레이어 1은 스크립트가 끝나기 약 50 프레임 전에 죽는다
        STD    <<-$0F,X                 ; 87E4 ed11
loc_87E6
        STU    <demo_p1_script          ; 87E6 df3b
        RTS                             ; 87E8 39
loc_87E9
        BSR    demo_p2_step             ; 87E9 8d07  플레이어 2
        LDA    <demo_p2_input           ; 87EB 9629
        LDB    <demo_p2_input_prev      ; 87ED d62a
        STD    <cur_input               ; 87EF dd38
        RTS                             ; 87F1 39

* 플레이어 2의 입력 스크립트. 같은 쌍이지만 끝 표시는 검사하지 않는다.
demo_p2_step
        LDA    <demo_p2_input           ; 87F2 9629
        STA    <demo_p2_input_prev      ; 87F4 972a
        LDU    <demo_p2_script          ; 87F6 de27
        DEC    <demo_p2_timer           ; 87F8 0a26  이 입력의 프레임이 남았나?
        BNE    loc_878C                 ; 87FA 2690
        LDD    ,U++                     ; 87FC ecc1  다음 쌍, 뱅크 6
        STA    <demo_p2_input           ; 87FE 9729
        STB    <demo_p2_timer           ; 8800 d726  0이면 256 프레임이 된다
        STU    <demo_p2_script          ; 8802 df27
        RTS                             ; 8804 39

* 명령 0: 두 칩의 그림 평면과 글자 열을 빈 타일로 채운다. 입력: B = 색. clear_busy 를 지운다.
cmd_clear_screen
        LDX    #K1_TILE_A               ; 8805 8e2400
        LDU    #K2_TILE_A               ; 8808 ce4400
        LDA    #$20                     ; 880B 8620  타일 32개짜리 32행
        STA    <cmd_tmp1                ; 880D 9771
loc_880F
        LDA    #$20                     ; 880F 8620
        STA    <cmd_tmp                 ; 8811 9770
        LDA    #$10                     ; 8813 8610  타일 10 = 공백
loc_8815
        STB    >-$400,X                 ; 8815 e789fc00  색 RAM은 타일 RAM보다 $400 아래
        STB    >-$400,U                 ; 8819 e7c9fc00
        STA    ,X+                      ; 881D a780
        STA    ,U+                      ; 881F a7c0
        DEC    <cmd_tmp                 ; 8821 0a70
        BNE    loc_8815                 ; 8823 26f0
        DEC    <cmd_tmp1                ; 8825 0a71
        BNE    loc_880F                 ; 8827 26e6
        LDX    #K1_TILE_B               ; 8829 8e2c00  칩 1의 글자 열과 칩 2의 같은 영역
        LDU    #k2_ram_4C00             ; 882C ce4c00
        LDA    #$20                     ; 882F 8620
        STA    <cmd_tmp1                ; 8831 9771
loc_8833
        LDA    #$05                     ; 8833 8605  보이는 5열만
        STA    <cmd_tmp                 ; 8835 9770
        LDA    #$10                     ; 8837 8610  타일 10 = 공백
loc_8839
        STB    >-$400,X                 ; 8839 e789fc00
        STB    >-$400,U                 ; 883D e7c9fc00
        STA    ,X+                      ; 8841 a780
        STA    ,U+                      ; 8843 a7c0
        DEC    <cmd_tmp                 ; 8845 0a70
        BNE    loc_8839                 ; 8847 26f0
        LEAU   <$1B,U                   ; 8849 33c81b  다음 행: 20 - 5
        LEAX   <$1B,X                   ; 884C 30881b
        DEC    <cmd_tmp1                ; 884F 0a71
        BNE    loc_8833                 ; 8851 26e0
        CLR    <clear_busy              ; 8853 0f6e  빈 화면을 기다리던 단계들이 계속할 수 있다
        RTS                             ; 8855 39

* join_request 에 있는 플레이어의 기록을 준비하고 목숨을 센다(뱅크 0).
join_players
        CLRA                            ; 8856 4f
        STA    IO_BANKSWITCH            ; 8857 b77000
        JSR    player_setup             ; 885A bd6eea  목숨과 기록 원본
        LDA    p1_weapon                ; 885D b61215  플레이어 1의 상태 바이트 +5; 0이 아니면 값 유지
        BNE    loc_8868                 ; 8860 2606
        LDD    #player_body_by_state_p1_air_w0_loop ; 8862 cc608a  몸통의 애니메이션 스크립트; 각 상태가 첫 그림과 함께 다시 설정한다
        STD    p1_anim                  ; 8865 fd120a
loc_8868
        LDA    p2_weapon                ; 8868 b612d5  플레이어 2도 같음
        BNE    loc_8873                 ; 886B 2606
        LDD    #player_body_by_state_p2_air_w0_loop ; 886D cc6888
        STD    p2_anim                  ; 8870 fd12ca
loc_8873
        RTS                             ; 8873 39

* 배치된 적 목록의 포인터(3320)를 설정하고, 이어서 스테이지의 적 생성기를 준비한다(아래로 이어짐).
stage_enemy_list_init
        LDU    #spawn_list_table        ; 8874 ceb84e
        LDA    <stage_type              ; 8877 96d4  스테이지 유형별 표: stage_variant 마다 워드 하나
        LSLA                            ; 8879 48
        LDU    A,U                      ; 887A eec6
        LDA    <stage_variant           ; 887C 96e4  이 스테이지의 목록, 적마다 3바이트, $B7AA 에서 읽는다
        LSLA                            ; 887E 48
        LDU    A,U                      ; 887F eec6
        STU    spawn_list_ptr           ; 8881 ff3320

* 적 생성기 준비: 크기 $18 인 기록이 X = 33A0 및 X = 3430 에 4개씩. -0C x, -0A y, +4 종류, +5 타이머, -3 방향. $B9CB 부터 사용된다.
generators_init
        LDX    #spawn_points            ; 8884 8e33a0
        LDU    #generators_init_table   ; 8887 ce888f  스테이지 유형별
        LDA    <stage_type              ; 888A 96d4
        LSLA                            ; 888C 48
        JMP    [A,U]                    ; 888D 6ed6

* 생성기 준비, 인덱스 = stage_type. 유형 1, 2, 4에는 없다
generators_init_table
        FDB    generators_init_type0    ; 888F
        FDB    generators_init_none     ; 8891
        FDB    generators_init_none     ; 8893
        FDB    generators_init_type3    ; 8895
        FDB    generators_init_none     ; 8897
        FDB    generators_init_type5    ; 8899

* 생성기 없음.
generators_init_none
        RTS                             ; 889B 39

* 스테이지 유형 0: 생성기 4개짜리 목록 둘.
generators_init_type0
        LDU    #generators_type0_table  ; 889C ce88bb
        LDA    <stage_variant           ; 889F 96e4
        LSLA                            ; 88A1 48
        LDU    A,U                      ; 88A2 eec6  이 stage_variant 의 목록들
        PSHS   U                        ; 88A4 3440
        LDU    ,U                       ; 88A6 eec4  첫째 목록, 33A0 의 그룹
        LDX    #spawn_points            ; 88A8 8e33a0
        LDA    #$04                     ; 88AB 8604  생성기 4개
        JSR    generators_load          ; 88AD bd8937
        PULS   U                        ; 88B0 3540
        LDU    <<2,U                    ; 88B2 ee42  둘째 목록, 3430 의 그룹
        LDX    #spawn_points_right      ; 88B4 8e3430
        LDA    #$04                     ; 88B7 8604
        BRA    generators_load          ; 88B9 207c

* 인덱스 = stage_variant; 항목은 모두 같다
generators_type0_table
        FDB    generators_type0_pair    ; 88BB
        FDB    generators_type0_pair    ; 88BD
        FDB    generators_type0_pair    ; 88BF
        FDB    generators_type0_pair    ; 88C1

* 첫째와 둘째 그룹
generators_type0_pair
        FDB    generators_type0_a       ; 88C3
        FDB    generators_type0_b       ; 88C5

* 생성기마다 5바이트: x, y, 타이머, 방향(b7), 종류
generators_type0_a
        FCB    $F8,$48,$00,$80,$00      ; 88C7
        FCB    $F8,$48,$40,$80,$01      ; 88CC
        FCB    $F8,$78,$80,$80,$00      ; 88D1
        FCB    $F8,$78,$60,$80,$02      ; 88D6

* 둘째 그룹, 형식은 위와 같다
generators_type0_b
        FCB    $E8,$48,$00,$00,$00      ; 88DB
        FCB    $E8,$48,$C0,$00,$01      ; 88E0
        FCB    $E8,$78,$80,$00,$00      ; 88E5
        FCB    $E8,$78,$D0,$00,$02      ; 88EA

* 스테이지 유형 5: 생성기 둘, 양쪽에 하나씩. 입력: X = 첫 기록.
generators_init_type5
        LDD    #$A484                   ; 88EF cca484  x = A4, y = 84
        STA    <<-$0C,X                 ; 88F2 a714
        STB    <<-$0A,X                 ; 88F4 e716
        STA    <<5,X                    ; 88F6 a705  첫 적은 A4 카운트 뒤
        CLR    <<-3,X                   ; 88F8 6f1d  방향 b7 = 0
        LEAX   <$18,X                   ; 88FA 308818
        LDD    #$3C84                   ; 88FD cc3c84  x = 3C, y = 84
        STA    <<-$0C,X                 ; 8900 a714
        STB    <<-$0A,X                 ; 8902 e716
        STA    <<5,X                    ; 8904 a705
        LDA    #$80                     ; 8906 8680  방향 b7 = 1
        STA    <<-3,X                   ; 8908 a71d
        RTS                             ; 890A 39

* 스테이지 유형 3: 생성기 8개; 이 유형의 둘째 스테이지에서는 y 값이 다르다.
generators_init_type3
        BSR    generators_type3_default ; 890B 8d1d
        LDA    <stage_variant           ; 890D 96e4
        BEQ    loc_8942                 ; 890F 2731  첫째 스테이지: 끝
        LDX    #spawn_points            ; 8911 8e33a0  첫째 그룹
        BSR    generators_type3_set_y   ; 8914 8d03
        LDX    #spawn_points_right      ; 8916 8e3430  둘째 그룹(아래로 이어짐)

* X부터 생성기 4개에 새 y 값 50, 68, 90, D0 을 준다.
generators_type3_set_y
        LDD    #$5068                   ; 8919 cc5068  생성기 0 및 1
        STA    <<-$0A,X                 ; 891C a716
        STB    <<$0E,X                  ; 891E e70e  다음 기록의 -0A
        LDD    #$90D0                   ; 8920 cc90d0  생성기 2 및 3
        STA    <$26,X                   ; 8923 a78826
        STB    <$3E,X                   ; 8926 e7883e
        RTS                             ; 8929 39

* 스테이지 유형 3의 두 그룹을 모두 불러온다.
generators_type3_default
        LDU    #generators_type3_a      ; 892A ce8954
        BSR    generators_load_4        ; 892D 8d06
        LDX    #spawn_points_right      ; 892F 8e3430  둘째 그룹
        LDU    #generators_type3_b      ; 8932 ce8968

* 목록 U에서 X로 생성기 4개를 복사한다.
generators_load_4
        LDA    #$04                     ; 8935 8604

* 목록 U에서 X의 기록들로 생성기 A개를 복사한다.
generators_load
        STA    <tmp54                   ; 8937 9754
loc_8939
        BSR    generator_load_one       ; 8939 8d08
        LEAX   <$18,X                   ; 893B 308818  다음 기록
        DEC    <tmp54                   ; 893E 0a54
        BNE    loc_8939                 ; 8940 26f7
loc_8942
        RTS                             ; 8942 39

* 생성기 하나를 복사한다: x, y, 타이머, 방향, 종류.
generator_load_one
        LDD    ,U++                     ; 8943 ecc1
        STA    <<-$0C,X                 ; 8945 a714  x, y
        STB    <<-$0A,X                 ; 8947 e716
        LDD    ,U++                     ; 8949 ecc1  타이머, 방향
        STA    <<5,X                    ; 894B a705
        STB    <<-3,X                   ; 894D e71d
        LDA    ,U+                      ; 894F a6c0  종류: $BA0F 의 재장전 표를 고른다
        STA    <<4,X                    ; 8951 a704
        RTS                             ; 8953 39

* 스테이지 유형 3, 첫째 그룹: x, y, 타이머, 방향(b7), 종류
generators_type3_a
        FCB    $0A,$40,$40,$80,$00      ; 8954
        FCB    $0A,$80,$60,$80,$00      ; 8959
        FCB    $0A,$A8,$80,$80,$00      ; 895E
        FCB    $0A,$E8,$A0,$80,$00      ; 8963

* 스테이지 유형 3, 둘째 그룹
generators_type3_b
        FCB    $F4,$40,$C0,$00,$00      ; 8968
        FCB    $F4,$80,$D0,$00,$00      ; 896D
        FCB    $F4,$A8,$E0,$00,$00      ; 8972
        FCB    $F4,$E8,$F0,$00,$00      ; 8977

* 프레임의 이동 부분: 시작 버튼, 플레이어, 스테이지 적의 명중, 적.
play_objects
        CLRA                            ; 897C 4f
        STA    IO_BANKSWITCH            ; 897D b77000
        JSR    status_text_update       ; 8980 bd6da7  점수 열의 "insert coin" / "press start" / "game over"를 깜박인다
        LDA    boss_dead                ; 8983 b63b2d  스테이지 보스를 이기면 설정된다
        BNE    loc_8992                 ; 8986 260a  그 뒤로는 아무도 참가할 수 없다
        JSR    game_poll_join           ; 8988 bd8a86  시작 버튼으로 뒤늦게 참가
        CLRA                            ; 898B 4f
        STA    IO_BANKSWITCH            ; 898C b77000
        JSR    continue_give_lives      ; 898F bd6ea2  컨티뉴하는 플레이어에게 목숨을 준다
loc_8992
        JSR    players_update           ; 8992 bd8b07  플레이어와 그 탄
        JSR    enemy_collisions         ; 8995 bdcead  탄 대 스테이지 적(19C0 의 기록)
        JSR    foes_update              ; 8998 bda02e  1660 의 기록에 있는 적
        RTS                             ; 899B 39

* 007452 로 하는 16 / 16 비트 나눗셈. 입력: A, B = 제수; 1062, 1063 = 피제수. 출력: 1062-1063 = 몫, D = 나머지. 끝나면 뱅크 0.
math_divide
        CLRA                            ; 899C 4f
        STA    IO_BANKSWITCH            ; 899D b77000
        JMP    divide_word              ; 89A0 7e60cf

* 소리 B를 요청한다. 어트랙트 모드에서는 데모 소리가 켜져 있을 때만; 서비스 모드에서는 항상.
sound_request
        LDA    <dsw3_inv                ; 89A3 962d
        BITA   #$04                     ; 89A5 8504  DSW3 b2 = 서비스 모드
        BNE    sound_enqueue            ; 89A7 2608
        TST    <demo_sound_on           ; 89A9 0d4a  데모 소리
        BNE    sound_enqueue            ; 89AB 2604
        TST    <game_running            ; 89AD 0d17
        BEQ    loc_89C0                 ; 89AF 270f  어트랙트 모드: 무음

* 조건 없이 소리 B를 큐에 넣는다. U 변경.
sound_enqueue
        LDU    <snd_q_write             ; 89B1 de10
        STB    ,U+                      ; 89B3 e7c0
        CMPU   #$11EF                   ; 89B5 118311ef  마지막 바이트는 11EF 에 있다
        BLS    loc_89BE                 ; 89B9 2303
        LDU    #snd_queue               ; 89BB ce11b0  처음으로 돌아감
loc_89BE
        STU    <snd_q_write             ; 89BE df10
loc_89C0
        RTS                             ; 89C0 39

* 큐의 다음 소리를 사운드 CPU로 보낸다.
sound_send_next
        BSR    sound_dequeue            ; 89C1 8d09
        BCS    loc_89CB                 ; 89C3 2506  큐가 비었다
        STB    >IO_SOUNDLATCH           ; 89C5 f7001c
        STA    >IO_SOUND_IRQ            ; 89C8 b7001a  무엇을 쓰든 사운드 CPU에 인터럽트가 걸린다
loc_89CB
        RTS                             ; 89CB 39

* 출력: 캐리 0, B = 소리; 캐리 1 = 큐가 비었음.
sound_dequeue
        LDX    <snd_q_read              ; 89CC 9e12
        CMPX   <snd_q_write             ; 89CE 9c10  읽기 = 쓰기: 비었음
        BEQ    loc_89E0                 ; 89D0 270e
        LDB    ,X+                      ; 89D2 e680
        CMPX   #$11EF                   ; 89D4 8c11ef  마지막 바이트는 11EF 에 있다
        BLS    loc_89DC                 ; 89D7 2303
        LDX    #snd_queue               ; 89D9 8e11b0  처음으로 돌아감
loc_89DC
        STX    <snd_q_read              ; 89DC 9f12
        CLRA                            ; 89DE 4f
        RTS                             ; 89DF 39
loc_89E0
        COMA                            ; 89E0 43  캐리 1
        RTS                             ; 89E1 39
        FCB    $00                      ; 89E2  채움

* 프레임 끝: 스테이지 시간과 랭크, 추가 목숨, 게임 오버 검사.
play_bookkeeping
        JSR    play_time_and_rank       ; 89E3 bd89fe
        CLRA                            ; 89E6 4f
        STA    IO_BANKSWITCH            ; 89E7 b77000
        BSR    play_check_bonus         ; 89EA 8d04  추가 목숨
        JSR    game_over_check          ; 89EC bd7023  all_players_out 설정됨: game_step 6으로
loc_89EF
        RTS                             ; 89EF 39

* 점수가 다음 보너스 점수에 이른 모든 플레이어에게 추가 목숨을 준다.
play_check_bonus
        CLR    <tmp54                   ; 89F0 0f54  준 목숨을 센다
        JSR    extra_life_check         ; 89F2 bd70ca
        LDA    <tmp54                   ; 89F5 9654
        BEQ    loc_89EF                 ; 89F7 27f6
        LDB    #$03                     ; 89F9 c603  소리 3 = 추가 목숨
        JMP    sound_request            ; 89FB 7e89a3

* 시간에 따라 랭크를 올린다: 시간 단위 8개(2048 프레임)마다, 시간 2D 뒤로는 단위 2개(512 프레임)마다.
play_time_and_rank
        BSR    play_count_time          ; 89FE 8d22  시간을 센다
        BSR    play_time_limit          ; 8A00 8d2d  시간 제한
        LDB    #$01                     ; 8A02 c601  후반용 마스크
        LDA    <stage_time              ; 8A04 9619
        CMPA   #$2D                     ; 8A06 812d  2E 단위 = 11776 프레임
        BHI    loc_8A0C                 ; 8A08 2202
        LDB    #$07                     ; 8A0A c607  전반용 마스크
loc_8A0C
        STB    <tmp54                   ; 8A0C d754
        ANDA   <tmp54                   ; 8A0E 9454  시간이 8 또는 2의 배수인가?
        BNE    loc_8A21                 ; 8A10 260f
        LDA    <frame_count             ; 8A12 9618  시간 단위마다 한 번만
        BNE    loc_8A21                 ; 8A14 260b
        LDA    <rank                    ; 8A16 9690
        INCA                            ; 8A18 4c
        CMPA   #$0F                     ; 8A19 810f  최고 랭크 0F
        BLS    loc_8A1F                 ; 8A1B 2302
        LDA    #$0F                     ; 8A1D 860f
loc_8A1F
        STA    <rank                    ; 8A1F 9790  적의 난이도
loc_8A21
        RTS                             ; 8A21 39

* 256 프레임마다 stage_time 을 올린다; FF에서 멈춘다.
play_count_time
        LDA    <frame_count             ; 8A22 9618
        ANDA   #$FF                     ; 8A24 84ff  효과 없음, 모든 비트가 유지된다
        BNE    loc_8A21                 ; 8A26 26f9
        INC    <stage_time              ; 8A28 0c19
        BNE    loc_8A2E                 ; 8A2A 2602  넘침 없음
        DEC    <stage_time              ; 8A2C 0a19  FF에서 유지
loc_8A2E
        RTS                             ; 8A2E 39

* 시간 제한: 시간 3E 부터(15872 프레임) 맞을 수 있는 플레이어는 모두 죽는다. 스테이지 유형 5에는 없다.
play_time_limit
        LDA    <stage_type              ; 8A2F 96d4
        CMPA   #$05                     ; 8A31 8105  유형 5에는 시간 제한이 없다
        BEQ    loc_8A2E                 ; 8A33 27f9
        LDA    <stage_time              ; 8A35 9619
        CMPA   #$3E                     ; 8A37 813e  시간이 다 됐나?
        BCS    loc_8A53                 ; 8A39 2518
        LDA    p1_obj                   ; 8A3B b61200
        CMPA   #$C0                     ; 8A3E 81c0  상태가 C0 이상 = 활성이며 무적이 아님
        BCS    loc_8A47                 ; 8A40 2505
        LDA    #$FF                     ; 8A42 86ff  상태 FF = 죽는 중
        STA    p1_state                 ; 8A44 b71201
loc_8A47
        LDA    p2_obj                   ; 8A47 b612c0  플레이어 2도 같다
        CMPA   #$C0                     ; 8A4A 81c0
        BCS    loc_8A53                 ; 8A4C 2505
        LDA    #$FF                     ; 8A4E 86ff
        STA    p2_state                 ; 8A50 b712c1
loc_8A53
        RTS                             ; 8A53 39

* 1540 및 1660 기록을 다루는 프레임의 모든 충돌 검사, 스테이지 유형별.
play_collisions
        CLRA                            ; 8A54 4f
        STA    IO_BANKSWITCH            ; 8A55 b77000
        CLR    <unread_1098             ; 8A58 0f98  읽는 곳 없음
        LDU    #collision_table         ; 8A5A ce8a62
        LDA    <stage_type              ; 8A5D 96d4
        LSLA                            ; 8A5F 48
        JMP    [A,U]                    ; 8A60 6ed6

* 인덱스 = stage_type: 0-4 는 같은 루틴, 5는 전용 루틴
collision_table
        FDB    collide_normal           ; 8A62
        FDB    collide_normal           ; 8A64
        FDB    collide_normal           ; 8A66
        FDB    collide_normal           ; 8A68
        FDB    collide_normal           ; 8A6A
        FDB    collide_type5            ; 8A6C

* 스테이지 유형 5. 프로그램 ROM 검사로 시작한다: 워드 b0:6232 (RAM 검사 안)가 0이면 멈춘다. 따라서 전원 투입 검사를 잘라 내고 0으로 채운 복제판은 첫 통로 스테이지에서 멈춘다. 10 개 세트 모두 같은 주소로 이 검사를 한다; gryzor와 gryzor1에서는 그 자리의 루틴이 옮겨져 워드가 다르지만(4FCE) 역시 0이 아니다.
collide_type5
        LDD    $6232                    ; 8A6E fc6232  팔레트 RAM 검사 중간의 두 바이트, 이 ROM에서는 F220
loc_8A71
        BEQ    loc_8A71                 ; 8A71 27fe  인터럽트 안에서 무한 반복: 워치독을 갱신하는 곳이 없어 약 0.3초 뒤 기계가 리셋된다
        JSR    collide_shots_type5      ; 8A73 bd8a94  탄 대 적
        JSR    hit_shots_objects        ; 8A76 bd7a2c  탄 대 1600 부터의 기록
        JMP    hit_bullets_type5        ; 8A79 7e79a5  적의 탄 대 플레이어

* 스테이지 유형 0-4.
collide_normal
        JSR    hit_shots_soldiers       ; 8A7C bd7752  플레이어 탄 대 적
        JSR    hit_bullets_players      ; 8A7F bd785c  적의 탄 대 플레이어
        JSR    hit_soldiers_players     ; 8A82 bd7902  적 대 플레이어
loc_8A85
        RTS                             ; 8A85 39

* 게임 중의 시작 버튼: 새로 오거나 컨티뉴하는 플레이어가 크레디트 하나로 참가한다.
game_poll_join
        CLRA                            ; 8A86 4f
        STA    IO_BANKSWITCH            ; 8A87 b77000
        JSR    join_check               ; 8A8A bd7035  continue_request 및 join_request 를 설정한다
        LDA    <game_running            ; 8A8D 9617
        BEQ    loc_8A85                 ; 8A8F 27f4  데모에서는 하지 않음
        JMP    join_players             ; 8A91 7e8856

* 스테이지 유형 5: 플레이어 탄 18 개(+5, +6 = 명중점 x, y) 대 1660 의 처음 적 기록 8개.
collide_shots_type5
        LDX    #p1_shots                ; 8A94 8e1390
        LDA    #$12                     ; 8A97 8612  탄 18 개
        STA    <tmp54                   ; 8A99 9754
loc_8A9B
        LDA    <<-$10,X                 ; 8A9B a610
        CMPA   #$C0                     ; 8A9D 81c0  b7과 b6: 활성이며 맞힐 수 있음
        BCS    loc_8AFF                 ; 8A9F 255e
        LDU    #soldiers                ; 8AA1 ce1660
        LDA    #$08                     ; 8AA4 8608  적 8개
        STA    <tmp55                   ; 8AA6 9755
loc_8AA8
        LDA    <<-$10,U                 ; 8AA8 a650
        CMPA   #$C0                     ; 8AAA 81c0  b7과 b6: 활성이며 맞을 수 있음
        BCS    loc_8AF8                 ; 8AAC 254a
        LDA    <<-$0C,U                 ; 8AAE a654  몸의 중간: x + 0F
        ADDA   #$0F                     ; 8AB0 8b0f
        LDB    <<-$0A,U                 ; 8AB2 e656
        ADDB   #$14                     ; 8AB4 cb14  y + 14
        SUBA   <<5,X                    ; 8AB6 a005
        ADDA   #$04                     ; 8AB8 8b04  dx가 -4 ~ +5이고
        CMPA   #$09                     ; 8ABA 8109
        BHI    loc_8AF8                 ; 8ABC 223a
        SUBB   <<6,X                    ; 8ABE e006
        ADDB   #$08                     ; 8AC0 cb08  dy가 -8 ~ +9이면 명중
        CMPB   #$11                     ; 8AC2 c111
        BHI    loc_8AF8                 ; 8AC4 2232
        CLRB                            ; 8AC6 5f
        STB    <<-$10,X                 ; 8AC7 e710  탄이 소모된다
        LDA    #$FF                     ; 8AC9 86ff  -0E = FF: 단계 -1(죽는 중), -0D = 0
        STD    <<-$0E,U                 ; 8ACB ed52
        LDA    <<-$10,U                 ; 8ACD a650
        ANDA   #$BF                     ; 8ACF 84bf  b6 끔: 다시 맞지 않음
        STA    <<-$10,U                 ; 8AD1 a750
        PSHS   U                        ; 8AD3 3440
        LDB    <<-$0F,U                 ; 8AD5 e651
        CMPB   #$05                     ; 8AD7 c105  적 유형 5는 아이템을 남긴다
        BNE    loc_8AE3                 ; 8AD9 2608
        LDA    <frame_count             ; 8ADB 9618  프레임 카운트로 정하는 무작위 종류 1-4
        ANDA   #$03                     ; 8ADD 8403
        INCA                            ; 8ADF 4c
        JSR    item_drop_24             ; 8AE0 bdd6e9  적이 있던 자리에 아이템
loc_8AE3
        LDB    #$1E                     ; 8AE3 c61e  소리 1E = 적 명중
        JSR    sound_request            ; 8AE5 bd89a3
        PULS   U                        ; 8AE8 3540
        LDD    #$0482                   ; 8AEA cc0482  명령 4(점수), 값 2, b7 = 플레이어 2
        TST    <<-$0F,X                 ; 8AED 6d11  탄의 -0F = 쏜 플레이어
        BNE    loc_8AF3                 ; 8AEF 2602
        LDB    #$02                     ; 8AF1 c602
loc_8AF3
        JSR    cmd_add                  ; 8AF3 bd84a1
        BRA    loc_8AFF                 ; 8AF6 2007  탄 하나는 적 하나만 맞힌다
loc_8AF8
        LEAU   <$48,U                   ; 8AF8 33c848  다음 적, 18 크기 부분 3개
        DEC    <tmp55                   ; 8AFB 0a55
        BNE    loc_8AA8                 ; 8AFD 26a9
loc_8AFF
        LEAX   <$18,X                   ; 8AFF 308818  다음 탄
        DEC    <tmp54                   ; 8B02 0a54
        BNE    loc_8A9B                 ; 8B04 2695
        RTS                             ; 8B06 39
