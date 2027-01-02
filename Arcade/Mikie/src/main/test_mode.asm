* test_mode.asm - $CACE 부터

* ---- test_mode: 서비스(테스트) 모드의 한 프레임
* 전원을 켤 때 START1과 START2를 함께 누르고 있으면 main_state = 3이 되고, irq_handler가 게임 대신 이 루틴만 부른다.
* test_page(0 입력, 1-2 코인 카운터, 3 DIP 스위치)를 sub_state2 단계로 진행한다. START1을 누르면 다음 화면으로
* 넘어가고 마지막 화면 다음은 처음으로 돌아온다. 나가는 방법은 전원을 끄는 것뿐이다.
test_mode
        JSR    read_inputs              ; CACE bd6280   입력 포트를 읽고 이전 값을 보관
        LDA    <test_page               ; CAD1 960d     현재 화면 번호
        LSLA                            ; CAD3 48
        LDU    #test_page_tbl           ; CAD4 cef89c
        JSR    [A,U]                    ; CAD7 add6     그 화면의 처리 루틴
        RTS                             ; CAD9 39

* ---- test_io: 화면 0 - 버튼, 레버, 코인, 시작 스위치의 상태를 0/1로 보여 준다
test_io LDB    #$02                     ; CADA c602     START1을 누르면 갈 단계: 2 = 다음 화면
        JSR    test_start_key           ; CADC bdccb4   눌렸으면 이 줄 아래로 돌아오지 않는다
        LDA    <sub_state2              ; CADF 960e     단계별 처리
        LSLA                            ; CAE1 48
        LDU    #test_io_tbl             ; CAE2 cef8a4
        JMP    [A,U]                    ; CAE5 6ed6     단계 0 그리기, 1 표시, 2 다음 화면

* ---- test_io_draw: 입력 검사 화면의 글자를 그린다
test_io_draw
        JSR    diag_clear_screen        ; CAE7 bdccdd   화면을 비움
        LDU    #msg_test_io             ; CAEA cef932   "IO TEST"와 스위치 이름들
        LDB    #$C0                     ; CAED c6c0     색
        JSR    print_at                 ; CAEF bdccc3   고정 글자를 그림
        INC    <sub_state2              ; CAF2 0c0e     다음 프레임부터 상태 표시
        RTS                             ; CAF4 39

* ---- test_io_show: 세 입력 포트의 비트를 이름 옆에 표시한다
test_io_show
        LDX    #vram_p1_bits            ; CAF5 8e3dda   1P 이름 옆 자리
        LDA    <in_p1                   ; CAF8 9632     1P 입력 (1 = 눌림)
        LDB    #$06                     ; CAFA c606     왼쪽, 오른쪽, 위, 아래, 버튼 둘
        BSR    show_bits                ; CAFC 8d18
        LDX    #vram_p2_bits            ; CAFE 8e3f7a   2P 이름 옆 자리
        LDA    <in_p2                   ; CB01 9633     2P 입력
        LDB    #$06                     ; CB03 c606     역시 여섯 비트
        BSR    show_bits                ; CB05 8d0f
        LDX    #vram_sys_bits           ; CB07 8e3e8b   코인 이름 옆 자리
        LDA    <in_system               ; CB0A 9631     코인 1, 코인 2, 서비스, START1, START2
        LDB    #$05                     ; CB0C c605     다섯 비트
        BSR    show_bits                ; CB0E 8d06
        RTS                             ; CB10 39

* ---- test_next_page: 다음 테스트 화면으로 넘어간다
test_next_page
        INC    <test_page               ; CB11 0c0d     다음 화면
        CLR    <sub_state2              ; CB13 0f0e     그 화면의 첫 단계부터
        RTS                             ; CB15 39

* ---- show_bits: A의 하위 B비트를 X부터 세로로 0/1로 표시한다 (비트 0이 맨 위)
show_bits
        STB    <attract_state           ; CB16 d705     테스트 모드에서는 attract_state를 반복 횟수로 쓴다
show_bits_loop
        LDB    #$01                     ; CB18 c601     숫자 1의 타일
        LSRA                            ; CB1A 44       다음 비트를 꺼냄
        BCS    show_bits_put            ; CB1B 2502
        LDB    #$00                     ; CB1D c600     숫자 0의 타일
show_bits_put
        STB    ,X                       ; CB1F e784     결과를 적고
        LEAX   <<-2,X                   ; CB21 301e     두 줄 아래로
        DEC    <attract_state           ; CB23 0a05     남은 비트 수
        BNE    show_bits_loop           ; CB25 26f1
        RTS                             ; CB27 39

* ---- test_counter1: 화면 1 - 코인 카운터 1을 여덟 번 움직인다
test_counter1
        LDB    #$03                     ; CB28 c603     START1을 누르면 3단계(다음 화면)로
        JSR    test_start_key           ; CB2A bdccb4
        LDA    <sub_state2              ; CB2D 960e     단계별 처리
        LSLA                            ; CB2F 48
        LDU    #test_cnt1_tbl           ; CB30 cef8aa
        JMP    [A,U]                    ; CB33 6ed6     단계 0 그리기, 1 펄스, 2 대기, 3 다음 화면

* ---- test_counter2: 화면 2 - 코인 카운터 2를 여덟 번 움직인다
test_counter2
        LDB    #$03                     ; CB35 c603     START1을 누르면 3단계(다음 화면)로
        JSR    test_start_key           ; CB37 bdccb4
        LDA    <sub_state2              ; CB3A 960e     단계별 처리
        LSLA                            ; CB3C 48
        LDU    #test_cnt2_tbl           ; CB3D cef8b2
        JMP    [A,U]                    ; CB40 6ed6     단계 0 그리기, 1 펄스, 2 대기, 3 다음 화면

* ---- test_cnt1_draw: 코인 카운터 1 검사 화면을 그린다
test_cnt1_draw
        JSR    diag_clear_screen        ; CB42 bdccdd   화면을 비움
        LDU    #msg_test_cnt1           ; CB45 cef8dc   "IO TEST / COIN COUNTER1"
test_cnt_start
        LDB    #$C0                     ; CB48 c6c0     색
        JSR    print_at                 ; CB4A bdccc3
        LDD    #$0800                   ; CB4D cc0800   카운터 펄스 8번, 시간은 0부터
        STD    <attract_state           ; CB50 dd05     attract_state = 남은 횟수, wait_timer = 프레임
        INC    <sub_state2              ; CB52 0c0e     다음 단계로
        RTS                             ; CB54 39

* ---- test_cnt2_draw: 코인 카운터 2 검사 화면을 그린다
test_cnt2_draw
        JSR    diag_clear_screen        ; CB55 bdccdd   화면을 비움
        LDU    #msg_test_cnt2           ; CB58 cef907   "IO TEST / COIN COUNTER2"
        BRA    test_cnt_start           ; CB5B 20eb

* ---- test_cnt1_pulse: 코인 카운터 1 출력에 펄스를 보낸다
test_cnt1_pulse
        LDU    #$2000                   ; CB5D ce2000   코인 카운터 1 래치
        BRA    test_pulse               ; CB60 2015

* ---- test_cnt_wait: 펄스가 끝난 뒤 64프레임 기다린다
test_cnt_wait
        DEC    <task_wr                 ; CB62 0a12     작업 큐를 쓰지 않으므로 task_wr의 상위 바이트를 대기 카운터로 쓴다
        BNE    test_cnt_wait_end        ; CB64 2604
        INC    <sub_state2              ; CB66 0c0e     다 기다리면 다음 화면 단계로
        CLR    <task_wr                 ; CB68 0f12     카운터 정리
test_cnt_wait_end
        RTS                             ; CB6A 39

* ---- test_cnt_next: 다음 테스트 화면으로 넘어간다 (대기 카운터도 지움)
test_cnt_next
        INC    <test_page               ; CB6B 0c0d     다음 화면
        CLR    <sub_state2              ; CB6D 0f0e     첫 단계부터
        CLR    <task_wr                 ; CB6F 0f12     START1로 건너뛴 때를 위해 대기 카운터도 지움
        RTS                             ; CB71 39

* ---- test_cnt2_pulse: 코인 카운터 2 출력에 펄스를 보낸다
test_cnt2_pulse
        LDU    #$2001                   ; CB72 ce2001   코인 카운터 2 래치
        BRA    test_pulse               ; CB75 2000

* ---- test_pulse: 래치 U를 32프레임 켜고 32프레임 끄기를 되풀이한다
test_pulse
        LDA    #$01                     ; CB77 8601     1 = 카운터 켜기
        LDB    <wait_timer              ; CB79 d606     주기 안의 프레임 번호
        BEQ    test_pulse_out           ; CB7B 2705     0이면 켠다
        CMPB   #$20                     ; CB7D c120     $20이면 끈다
        BNE    test_pulse_time          ; CB7F 2603
        CLRA                            ; CB81 4f       0 = 카운터 끄기
test_pulse_out
        STA    ,U                       ; CB82 a7c4     코인 카운터 출력
test_pulse_time
        INC    <wait_timer              ; CB84 0c06     한 프레임 지남
        LDA    <wait_timer              ; CB86 9606
        ANDA   #$3F                     ; CB88 843f     64프레임이 한 주기
        BNE    test_pulse_end           ; CB8A 260c
        CLR    <wait_timer              ; CB8C 0f06     주기를 처음부터
        DEC    <attract_state           ; CB8E 0a05     남은 펄스 수
        BNE    test_pulse_end           ; CB90 2606
        LDA    #$40                     ; CB92 8640     여덟 번 끝나면 64프레임 대기
        STA    <task_wr                 ; CB94 9712
        INC    <sub_state2              ; CB96 0c0e     대기 단계로
test_pulse_end
        RTS                             ; CB98 39

* ---- test_dips: 화면 3 - DIP 스위치 설정을 말로 풀어 보여 준다
test_dips
        LDB    #$02                     ; CB99 c602     START1을 누르면 2단계(처음 화면으로)
        JSR    test_start_key           ; CB9B bdccb4
        LDA    <sub_state2              ; CB9E 960e     단계별 처리
        LSLA                            ; CBA0 48
        LDU    #test_dips_tbl           ; CBA1 cef8ba
        JMP    [A,U]                    ; CBA4 6ed6     단계 0 그리기, 1 표시, 2 처음 화면

* ---- test_dips_draw: DIP 스위치 화면의 고정 글자를 그린다
test_dips_draw
        JSR    diag_clear_screen        ; CBA6 bdccdd   화면을 비움
        LDB    #$C0                     ; CBA9 c6c0     색
        LDU    #msg_test_dips           ; CBAB cef9f3   "DIPSW SELECT"와 항목 이름들
        JSR    print_at                 ; CBAE bdccc3   고정 글자를 그림
        INC    <sub_state2              ; CBB1 0c0e     다음 프레임부터 설정 표시
        RTS                             ; CBB3 39

* ---- test_dips_show: 두 DIP 스위치를 매 프레임 다시 읽어 표시한다
test_dips_show
        BSR    show_dsw1                ; CBB4 8d0a     코인 요금 (DSW1)
        BSR    show_dsw2                ; CBB6 8d60     나머지 설정 (DSW2)
        RTS                             ; CBB8 39

* ---- test_first_page: 첫 테스트 화면(입력 검사)으로 돌아간다
test_first_page
        CLR    <test_page               ; CBB9 0f0d     화면 0
        CLR    <sub_state2              ; CBBB 0f0e     첫 단계부터
        CLR    <task_wr                 ; CBBD 0f12
        RTS                             ; CBBF 39

* ---- show_dsw1: 코인 1과 코인 2의 요금(코인 수, 플레이 수)을 표시한다
show_dsw1
        LDA    IO_DSW1                  ; CBC0 b62500   코인 요금 스위치
        COMA                            ; CBC3 43       스위치는 0 = ON이라 뒤집는다
        ANDA   #$0F                     ; CBC4 840f     하위 4비트 = 코인 1 요금
        LSLA                            ; CBC6 48
        LDU    #coin1_rate_tbl          ; CBC7 cecf79   요금 표 (코인 수, 플레이 수)
        LDD    A,U                      ; CBCA ecc6
        TSTB                            ; CBCC 5d       플레이 수가 음수($FF)면
        BMI    show_free_play           ; CBCD 2b39     무료 플레이
        LDX    #vram_coin1              ; CBCF 8e3d79   COIN1 줄
        BSR    show_rate                ; CBD2 8d13
        LDA    IO_DSW1                  ; CBD4 b62500   다시 읽어서
        COMA                            ; CBD7 43
        ANDA   #$F0                     ; CBD8 84f0     상위 4비트 = 코인 2 요금
        LSRA                            ; CBDA 44       오른쪽으로 네 번 밀고 두 배 = 세 번
        LSRA                            ; CBDB 44
        LSRA                            ; CBDC 44
        LDU    #coin2_rate_tbl          ; CBDD cecf99   코인 2의 요금 표
        LDD    A,U                      ; CBE0 ecc6
        BMI    show_coin2_none          ; CBE2 2b2c     첫 바이트가 $FF면 코인 2를 쓰지 않음
        LDX    #vram_coin2              ; CBE4 8e3d77   COIN2 줄 (아래로 이어서 표시)

* ---- show_rate: A = 코인 수, B = 플레이 수를 X 줄에 적고 두 줄의 낱말을 모두 다시 그린다
show_rate
        STA    ,X                       ; CBE7 a784     코인 수
        LDA    #$CF                     ; CBE9 86cf     숫자 색
        STA    >-$400,X                 ; CBEB a789fc00 색 RAM = 비디오 RAM - $400
        LEAX   >$120,X                  ; CBEF 30890120 아홉 글자 오른쪽
        STB    ,X                       ; CBF3 e784     플레이 수
        STA    >-$400,X                 ; CBF5 a789fc00 같은 색
        LDU    #msg_coin1_rate          ; CBF9 cefabb   "COIN1  COIN  PLAY"
        LDB    #$CF                     ; CBFC c6cf
        JSR    print_at                 ; CBFE bdccc3
        LDU    #msg_coin2_rate          ; CC01 cefad9   "COIN2  COIN  PLAY"
        JSR    print_at                 ; CC04 bdccc3
        RTS                             ; CC07 39
show_free_play
        LDU    #msg_free_play           ; CC08 cefa6d   "FREE PLAY"와 둘째 줄을 지울 빈칸
        LDB    #$CF                     ; CC0B c6cf     숫자와 같은 색
        JMP    print_at                 ; CC0D 7eccc3
show_coin2_none
        LDU    #msg_coin2_none          ; CC10 cefaa1   "COIN2 INVALIDITY" = 코인 2 사용 안 함
        LDB    #$C0                     ; CC13 c6c0     색
        JMP    print_at                 ; CC15 7eccc3

* ---- show_dsw2: 난이도, 잔기, 캐비닛, 데모 소리, 보너스 점수를 표시한다
show_dsw2
        LDA    IO_DSW2                  ; CC18 b62501   게임 설정 스위치
        COMA                            ; CC1B 43       스위치는 0 = ON이라 뒤집는다
        STA    <test_dsw2               ; CC1C 9709
        ANDA   #$60                     ; CC1E 8460     비트 5-6 = 난이도
        LSRA                            ; CC20 44       비트 0-1 자리로 내림
        LSRA                            ; CC21 44
        LSRA                            ; CC22 44
        LSRA                            ; CC23 44
        LSRA                            ; CC24 44
        LDU    #msg_level               ; CC25 cefb1e   난이도 이름 네 개가
        LDB    #$0F                     ; CC28 c60f     15바이트 간격으로 놓여 있다
        MUL                             ; CC2A 3d
        LEAU   B,U                      ; CC2B 33c5
        LDB    #$CF                     ; CC2D c6cf     색
        JSR    print_at                 ; CC2F bdccc3
        LDA    <test_dsw2               ; CC32 9609     비트 0-1 = 잔기 수
        ANDA   #$03                     ; CC34 8403
        LDU    #dsw_lives_tbl           ; CC36 cecf59   잔기 수 표 (3, 4, 5, 7)
        LDA    A,U                      ; CC39 a6c6
        LDX    #vram_lives              ; CC3B 8e3e49   PLAYER 줄
        STA    ,X                       ; CC3E a784     숫자를 적고
        LDA    #$CF                     ; CC40 86cf     같은 색으로
        STA    >-$400,X                 ; CC42 a789fc00
        LDA    <test_dsw2               ; CC46 9609
        LDU    #msg_table               ; CC48 cefa57   "TABLE"
        BITA   #$04                     ; CC4B 8504     비트 2 = 캐비닛
        BEQ    show_cabinet             ; CC4D 2703
        LDU    #msg_upright             ; CC4F cefa62   "UP RIGHT"
show_cabinet
        LDB    #$CF                     ; CC52 c6cf
        JSR    print_at                 ; CC54 bdccc3
        LDU    #msg_off                 ; CC57 cefafd   "OFF"
        LDA    <test_dsw2               ; CC5A 9609
        BITA   #$80                     ; CC5C 8580     비트 7 = 데모 소리
        BEQ    show_demo_snd            ; CC5E 2703
        LDU    #msg_on                  ; CC60 cefaf7   "ON"
show_demo_snd
        LDB    #$CF                     ; CC63 c6cf
        JSR    print_at                 ; CC65 bdccc3
        LDA    <test_dsw2               ; CC68 9609
        ANDA   #$18                     ; CC6A 8418     비트 3-4 = 보너스 점수
        LSRA                            ; CC6C 44       비트 0-1 자리로 내림
        LSRA                            ; CC6D 44
        LSRA                            ; CC6E 44
        LDB    #$07                     ; CC6F c607     항목은 7바이트
        MUL                             ; CC71 3d
        LDU    #test_bonus_tbl          ; CC72 cef8c0   보너스 표시 표
        LEAU   B,U                      ; CC75 33c5
        LEAY   <<1,U                    ; CC77 3141     첫 보너스 숫자 세 자리
        LDX    #vram_bonus_1st          ; CC79 8e3e51
        BSR    show_3digits             ; CC7C 8d17     "00 POINTS" 앞에 적음
        TST    ,U                       ; CC7E 6dc4     둘째 보너스가 있는가
        BEQ    show_bonus_only          ; CC80 270c
        LDX    #vram_bonus_nth          ; CC82 8e3e4d   있으면 둘째 숫자도 적는다
        BSR    show_3digits             ; CC85 8d0e
        LDU    #msg_bonus_every         ; CC87 cefb03   "EVERY ... 00 POINTS"
        LDB    #$C0                     ; CC8A c6c0
        BRA    print_at                 ; CC8C 2035
show_bonus_only
        LDB    #$15                     ; CC8E c615     없으면 둘째 줄 21글자를
        LDX    #vram_bonus2             ; CC90 8e3d2d   빈칸으로 지운다
        BRA    blank_row                ; CC93 2014

* ---- show_3digits: Y의 숫자 세 개를 X부터 적는다
show_3digits
        LDB    #$03                     ; CC95 c603     세 자리
show_3digits_loop
        LDA    ,Y+                      ; CC97 a6a0     표의 숫자가 그대로 타일 번호
        STA    ,X                       ; CC99 a784
        LDA    #$C0                     ; CC9B 86c0     색
        STA    >-$400,X                 ; CC9D a789fc00
        LEAX   <$20,X                   ; CCA1 308820   다음 글자 자리
        CLRA                            ; CCA4 4f
        DECB                            ; CCA5 5a
        BNE    show_3digits_loop        ; CCA6 26ef
        RTS                             ; CCA8 39
blank_row
        LDA    #$10                     ; CCA9 8610     빈칸 타일
blank_row_loop
        STA    ,X                       ; CCAB a784
        LEAX   <$20,X                   ; CCAD 308820   다음 글자 자리
        DECB                            ; CCB0 5a       B글자만큼
        BNE    blank_row_loop           ; CCB1 26f8
        RTS                             ; CCB3 39

* ---- test_start_key: START1을 막 눌렀으면 sub_state2 = B로 하고 호출한 루틴까지 끝낸다
* 눌리지 않았을 때만 호출한 곳으로 돌아간다.
test_start_key
        LDA    <in_system_old           ; CCB4 9634     직전 프레임에는 떼어져 있고
        EORA   #$08                     ; CCB6 8808
        ANDA   <in_system               ; CCB8 9431     이번 프레임에 눌린
        ANDA   #$08                     ; CCBA 8408     비트 3 = START1
        BNE    test_start_pressed       ; CCBC 2601     눌렸음
        RTS                             ; CCBE 39
test_start_pressed
        STB    <sub_state2              ; CCBF d70e     지정된 단계로 건너뜀
        PULS   X,PC                     ; CCC1 3590     자신의 복귀 주소를 버리고 한 단계 위로 돌아간다

* ---- print_at: U가 가리키는 메시지를 색 B로 출력한다
* 형식: 화면 위치 2바이트, 글자들, $2F = 새 위치가 이어짐, $3F = 끝. 글자 코드 - $30 = 타일 번호.
print_at
        LDX    ,U++                     ; CCC3 aec1     화면 위치
print_at_loop
        LDA    ,U+                      ; CCC5 a6c0     다음 글자
        CMPA   #$2F                     ; CCC7 812f     "/" = 줄바꿈
        BEQ    print_at                 ; CCC9 27f8
        CMPA   #$3F                     ; CCCB 813f     "?" = 끝
        BEQ    print_at_end             ; CCCD 270d
        SUBA   #$30                     ; CCCF 8030     타일 번호로 바꿈
        STA    ,X                       ; CCD1 a784
        STB    >-$400,X                 ; CCD3 e789fc00 색 RAM에 색을 적음
        LEAX   <$20,X                   ; CCD7 308820   다음 글자 자리
        BRA    print_at_loop            ; CCDA 20e9
print_at_end
        RTS                             ; CCDC 39
