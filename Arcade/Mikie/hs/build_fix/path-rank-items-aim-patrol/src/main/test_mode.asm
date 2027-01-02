* test_mode.asm - $C97C 부터

* ---- test_mode: 서비스(테스트) 모드의 한 프레임
* 전원을 켤 때 START1과 START2를 함께 누르고 있으면 main_state = 3이 되고, irq_handler가 게임 대신 이 루틴만 부른다.
* test_page(0 입력, 1-2 코인 카운터, 3 DIP 스위치)를 sub_state2 단계로 진행한다. START1을 누르면 다음 화면으로
* 넘어가고 마지막 화면 다음은 처음으로 돌아온다. 나가는 방법은 전원을 끄는 것뿐이다.
test_mode
        JSR    read_inputs              ; C97C bd6280   입력 포트를 읽고 이전 값을 보관
        LDA    <test_page               ; C97F 960d     현재 화면 번호
        LSLA                            ; C981 48
        LDU    #test_page_tbl           ; C982 cef6ce
        JSR    [A,U]                    ; C985 add6     그 화면의 처리 루틴
        RTS                             ; C987 39

* ---- test_io: 화면 0 - 버튼, 레버, 코인, 시작 스위치의 상태를 0/1로 보여 준다
test_io LDB    #$02                     ; C988 c602     START1을 누르면 갈 단계: 2 = 다음 화면
        JSR    test_start_key           ; C98A bdcb62   눌렸으면 이 줄 아래로 돌아오지 않는다
        LDA    <sub_state2              ; C98D 960e     단계별 처리
        LSLA                            ; C98F 48
        LDU    #test_io_tbl             ; C990 cef6d6
        JMP    [A,U]                    ; C993 6ed6     단계 0 그리기, 1 표시, 2 다음 화면

* ---- test_io_draw: 입력 검사 화면의 글자를 그린다
test_io_draw
        JSR    diag_clear_screen        ; C995 bdcb8b   화면을 비움
        LDU    #msg_test_io             ; C998 cef764   "IO TEST"와 스위치 이름들
        LDB    #$C0                     ; C99B c6c0     색
        JSR    print_at                 ; C99D bdcb71   고정 글자를 그림
        INC    <sub_state2              ; C9A0 0c0e     다음 프레임부터 상태 표시
        RTS                             ; C9A2 39

* ---- test_io_show: 세 입력 포트의 비트를 이름 옆에 표시한다
test_io_show
        LDX    #vram_p1_bits            ; C9A3 8e3dda   1P 이름 옆 자리
        LDA    <in_p1                   ; C9A6 9632     1P 입력 (1 = 눌림)
        LDB    #$06                     ; C9A8 c606     왼쪽, 오른쪽, 위, 아래, 버튼 둘
        BSR    show_bits                ; C9AA 8d18
        LDX    #vram_p2_bits            ; C9AC 8e3f7a   2P 이름 옆 자리
        LDA    <in_p2                   ; C9AF 9633     2P 입력
        LDB    #$06                     ; C9B1 c606     역시 여섯 비트
        BSR    show_bits                ; C9B3 8d0f
        LDX    #vram_sys_bits           ; C9B5 8e3e8b   코인 이름 옆 자리
        LDA    <in_system               ; C9B8 9631     코인 1, 코인 2, 서비스, START1, START2
        LDB    #$05                     ; C9BA c605     다섯 비트
        BSR    show_bits                ; C9BC 8d06
        RTS                             ; C9BE 39

* ---- test_next_page: 다음 테스트 화면으로 넘어간다
test_next_page
        INC    <test_page               ; C9BF 0c0d     다음 화면
        CLR    <sub_state2              ; C9C1 0f0e     그 화면의 첫 단계부터
        RTS                             ; C9C3 39

* ---- show_bits: A의 하위 B비트를 X부터 세로로 0/1로 표시한다 (비트 0이 맨 위)
show_bits
        STB    <attract_state           ; C9C4 d705     테스트 모드에서는 attract_state를 반복 횟수로 쓴다
show_bits_loop
        LDB    #$01                     ; C9C6 c601     숫자 1의 타일
        LSRA                            ; C9C8 44       다음 비트를 꺼냄
        BCS    show_bits_put            ; C9C9 2502
        LDB    #$00                     ; C9CB c600     숫자 0의 타일
show_bits_put
        STB    ,X                       ; C9CD e784     결과를 적고
        LEAX   <<-2,X                   ; C9CF 301e     두 줄 아래로
        DEC    <attract_state           ; C9D1 0a05     남은 비트 수
        BNE    show_bits_loop           ; C9D3 26f1
        RTS                             ; C9D5 39

* ---- test_counter1: 화면 1 - 코인 카운터 1을 여덟 번 움직인다
test_counter1
        LDB    #$03                     ; C9D6 c603     START1을 누르면 3단계(다음 화면)로
        JSR    test_start_key           ; C9D8 bdcb62
        LDA    <sub_state2              ; C9DB 960e     단계별 처리
        LSLA                            ; C9DD 48
        LDU    #test_cnt1_tbl           ; C9DE cef6dc
        JMP    [A,U]                    ; C9E1 6ed6     단계 0 그리기, 1 펄스, 2 대기, 3 다음 화면

* ---- test_counter2: 화면 2 - 코인 카운터 2를 여덟 번 움직인다
test_counter2
        LDB    #$03                     ; C9E3 c603     START1을 누르면 3단계(다음 화면)로
        JSR    test_start_key           ; C9E5 bdcb62
        LDA    <sub_state2              ; C9E8 960e     단계별 처리
        LSLA                            ; C9EA 48
        LDU    #test_cnt2_tbl           ; C9EB cef6e4
        JMP    [A,U]                    ; C9EE 6ed6     단계 0 그리기, 1 펄스, 2 대기, 3 다음 화면

* ---- test_cnt1_draw: 코인 카운터 1 검사 화면을 그린다
test_cnt1_draw
        JSR    diag_clear_screen        ; C9F0 bdcb8b   화면을 비움
        LDU    #msg_test_cnt1           ; C9F3 cef70e   "IO TEST / COIN COUNTER1"
test_cnt_start
        LDB    #$C0                     ; C9F6 c6c0     색
        JSR    print_at                 ; C9F8 bdcb71
        LDD    #$0800                   ; C9FB cc0800   카운터 펄스 8번, 시간은 0부터
        STD    <attract_state           ; C9FE dd05     attract_state = 남은 횟수, wait_timer = 프레임
        INC    <sub_state2              ; CA00 0c0e     다음 단계로
        RTS                             ; CA02 39

* ---- test_cnt2_draw: 코인 카운터 2 검사 화면을 그린다
test_cnt2_draw
        JSR    diag_clear_screen        ; CA03 bdcb8b   화면을 비움
        LDU    #msg_test_cnt2           ; CA06 cef739   "IO TEST / COIN COUNTER2"
        BRA    test_cnt_start           ; CA09 20eb

* ---- test_cnt1_pulse: 코인 카운터 1 출력에 펄스를 보낸다
test_cnt1_pulse
        LDU    #$2000                   ; CA0B ce2000   코인 카운터 1 래치
        BRA    test_pulse               ; CA0E 2015

* ---- test_cnt_wait: 펄스가 끝난 뒤 64프레임 기다린다
test_cnt_wait
        DEC    <task_wr                 ; CA10 0a12     작업 큐를 쓰지 않으므로 task_wr의 상위 바이트를 대기 카운터로 쓴다
        BNE    test_cnt_wait_end        ; CA12 2604
        INC    <sub_state2              ; CA14 0c0e     다 기다리면 다음 화면 단계로
        CLR    <task_wr                 ; CA16 0f12     카운터 정리
test_cnt_wait_end
        RTS                             ; CA18 39

* ---- test_cnt_next: 다음 테스트 화면으로 넘어간다 (대기 카운터도 지움)
test_cnt_next
        INC    <test_page               ; CA19 0c0d     다음 화면
        CLR    <sub_state2              ; CA1B 0f0e     첫 단계부터
        CLR    <task_wr                 ; CA1D 0f12     START1로 건너뛴 때를 위해 대기 카운터도 지움
        RTS                             ; CA1F 39

* ---- test_cnt2_pulse: 코인 카운터 2 출력에 펄스를 보낸다
test_cnt2_pulse
        LDU    #$2001                   ; CA20 ce2001   코인 카운터 2 래치
        BRA    test_pulse               ; CA23 2000

* ---- test_pulse: 래치 U를 32프레임 켜고 32프레임 끄기를 되풀이한다
test_pulse
        LDA    #$01                     ; CA25 8601     1 = 카운터 켜기
        LDB    <wait_timer              ; CA27 d606     주기 안의 프레임 번호
        BEQ    test_pulse_out           ; CA29 2705     0이면 켠다
        CMPB   #$20                     ; CA2B c120     $20이면 끈다
        BNE    test_pulse_time          ; CA2D 2603
        CLRA                            ; CA2F 4f       0 = 카운터 끄기
test_pulse_out
        STA    ,U                       ; CA30 a7c4     코인 카운터 출력
test_pulse_time
        INC    <wait_timer              ; CA32 0c06     한 프레임 지남
        LDA    <wait_timer              ; CA34 9606
        ANDA   #$3F                     ; CA36 843f     64프레임이 한 주기
        BNE    test_pulse_end           ; CA38 260c
        CLR    <wait_timer              ; CA3A 0f06     주기를 처음부터
        DEC    <attract_state           ; CA3C 0a05     남은 펄스 수
        BNE    test_pulse_end           ; CA3E 2606
        LDA    #$40                     ; CA40 8640     여덟 번 끝나면 64프레임 대기
        STA    <task_wr                 ; CA42 9712
        INC    <sub_state2              ; CA44 0c0e     대기 단계로
test_pulse_end
        RTS                             ; CA46 39

* ---- test_dips: 화면 3 - DIP 스위치 설정을 말로 풀어 보여 준다
test_dips
        LDB    #$02                     ; CA47 c602     START1을 누르면 2단계(처음 화면으로)
        JSR    test_start_key           ; CA49 bdcb62
        LDA    <sub_state2              ; CA4C 960e     단계별 처리
        LSLA                            ; CA4E 48
        LDU    #test_dips_tbl           ; CA4F cef6ec
        JMP    [A,U]                    ; CA52 6ed6     단계 0 그리기, 1 표시, 2 처음 화면

* ---- test_dips_draw: DIP 스위치 화면의 고정 글자를 그린다
test_dips_draw
        JSR    diag_clear_screen        ; CA54 bdcb8b   화면을 비움
        LDB    #$C0                     ; CA57 c6c0     색
        LDU    #msg_test_dips           ; CA59 cef829   "DIPSW SELECT"와 항목 이름들
        JSR    print_at                 ; CA5C bdcb71   고정 글자를 그림
        INC    <sub_state2              ; CA5F 0c0e     다음 프레임부터 설정 표시
        RTS                             ; CA61 39

* ---- test_dips_show: 두 DIP 스위치를 매 프레임 다시 읽어 표시한다
test_dips_show
        BSR    show_dsw1                ; CA62 8d0a     코인 요금 (DSW1)
        BSR    show_dsw2                ; CA64 8d60     나머지 설정 (DSW2)
        RTS                             ; CA66 39

* ---- test_first_page: 첫 테스트 화면(입력 검사)으로 돌아간다
test_first_page
        CLR    <test_page               ; CA67 0f0d     화면 0
        CLR    <sub_state2              ; CA69 0f0e     첫 단계부터
        CLR    <task_wr                 ; CA6B 0f12
        RTS                             ; CA6D 39

* ---- show_dsw1: 코인 1과 코인 2의 요금(코인 수, 플레이 수)을 표시한다
show_dsw1
        LDA    IO_DSW1                  ; CA6E b62500   코인 요금 스위치
        COMA                            ; CA71 43       스위치는 0 = ON이라 뒤집는다
        ANDA   #$0F                     ; CA72 840f     하위 4비트 = 코인 1 요금
        LSLA                            ; CA74 48
        LDU    #coin1_rate_tbl          ; CA75 cece27   요금 표 (코인 수, 플레이 수)
        LDD    A,U                      ; CA78 ecc6
        TSTB                            ; CA7A 5d       플레이 수가 음수($FF)면
        BMI    show_free_play           ; CA7B 2b39     무료 플레이
        LDX    #vram_coin1              ; CA7D 8e3d79   COIN1 줄
        BSR    show_rate                ; CA80 8d13
        LDA    IO_DSW1                  ; CA82 b62500   다시 읽어서
        COMA                            ; CA85 43
        ANDA   #$F0                     ; CA86 84f0     상위 4비트 = 코인 2 요금
        LSRA                            ; CA88 44       오른쪽으로 네 번 밀고 두 배 = 세 번
        LSRA                            ; CA89 44
        LSRA                            ; CA8A 44
        LDU    #coin2_rate_tbl          ; CA8B cece47   코인 2의 요금 표
        LDD    A,U                      ; CA8E ecc6
        BMI    show_coin2_none          ; CA90 2b2c     첫 바이트가 $FF면 코인 2를 쓰지 않음
        LDX    #vram_coin2              ; CA92 8e3d77   COIN2 줄 (아래로 이어서 표시)

* ---- show_rate: A = 코인 수, B = 플레이 수를 X 줄에 적고 두 줄의 낱말을 모두 다시 그린다
show_rate
        STA    ,X                       ; CA95 a784     코인 수
        LDA    #$CF                     ; CA97 86cf     숫자 색
        STA    >-$400,X                 ; CA99 a789fc00 색 RAM = 비디오 RAM - $400
        LEAX   >$120,X                  ; CA9D 30890120 아홉 글자 오른쪽
        STB    ,X                       ; CAA1 e784     플레이 수
        STA    >-$400,X                 ; CAA3 a789fc00 같은 색
        LDU    #msg_coin1_rate          ; CAA7 cef8f1   "COIN1  COIN  PLAY"
        LDB    #$CF                     ; CAAA c6cf
        JSR    print_at                 ; CAAC bdcb71
        LDU    #msg_coin2_rate          ; CAAF cef90f   "COIN2  COIN  PLAY"
        JSR    print_at                 ; CAB2 bdcb71
        RTS                             ; CAB5 39
show_free_play
        LDU    #msg_free_play           ; CAB6 cef8a3   "FREE PLAY"와 둘째 줄을 지울 빈칸
        LDB    #$CF                     ; CAB9 c6cf     숫자와 같은 색
        JMP    print_at                 ; CABB 7ecb71
show_coin2_none
        LDU    #msg_coin2_none          ; CABE cef8d7   "COIN2 INVALIDITY" = 코인 2 사용 안 함
        LDB    #$C0                     ; CAC1 c6c0     색
        JMP    print_at                 ; CAC3 7ecb71

* ---- show_dsw2: 난이도, 잔기, 캐비닛, 데모 소리, 보너스 점수를 표시한다
show_dsw2
        LDA    IO_DSW2                  ; CAC6 b62501   게임 설정 스위치
        COMA                            ; CAC9 43       스위치는 0 = ON이라 뒤집는다
        STA    <test_dsw2               ; CACA 9709
        ANDA   #$60                     ; CACC 8460     비트 5-6 = 난이도
        LSRA                            ; CACE 44       비트 0-1 자리로 내림
        LSRA                            ; CACF 44
        LSRA                            ; CAD0 44
        LSRA                            ; CAD1 44
        LSRA                            ; CAD2 44
        LDU    #msg_level               ; CAD3 cef954   난이도 이름 네 개가
        LDB    #$0F                     ; CAD6 c60f     15바이트 간격으로 놓여 있다
        MUL                             ; CAD8 3d
        LEAU   B,U                      ; CAD9 33c5
        LDB    #$CF                     ; CADB c6cf     색
        JSR    print_at                 ; CADD bdcb71
        LDA    <test_dsw2               ; CAE0 9609     비트 0-1 = 잔기 수
        ANDA   #$03                     ; CAE2 8403
        LDU    #dsw_lives_tbl           ; CAE4 cece07   잔기 수 표 (3, 4, 5, 7)
        LDA    A,U                      ; CAE7 a6c6
        LDX    #vram_lives              ; CAE9 8e3e49   PLAYER 줄
        STA    ,X                       ; CAEC a784     숫자를 적고
        LDA    #$CF                     ; CAEE 86cf     같은 색으로
        STA    >-$400,X                 ; CAF0 a789fc00
        LDA    <test_dsw2               ; CAF4 9609
        LDU    #msg_table               ; CAF6 cef88d   "TABLE"
        BITA   #$04                     ; CAF9 8504     비트 2 = 캐비닛
        BEQ    show_cabinet             ; CAFB 2703
        LDU    #msg_upright             ; CAFD cef898   "UP RIGHT"
show_cabinet
        LDB    #$CF                     ; CB00 c6cf
        JSR    print_at                 ; CB02 bdcb71
        LDU    #msg_off                 ; CB05 cef933   "OFF"
        LDA    <test_dsw2               ; CB08 9609
        BITA   #$80                     ; CB0A 8580     비트 7 = 데모 소리
        BEQ    show_demo_snd            ; CB0C 2703
        LDU    #msg_on                  ; CB0E cef92d   "ON"
show_demo_snd
        LDB    #$CF                     ; CB11 c6cf
        JSR    print_at                 ; CB13 bdcb71
        LDA    <test_dsw2               ; CB16 9609
        ANDA   #$18                     ; CB18 8418     비트 3-4 = 보너스 점수
        LSRA                            ; CB1A 44       비트 0-1 자리로 내림
        LSRA                            ; CB1B 44
        LSRA                            ; CB1C 44
        LDB    #$07                     ; CB1D c607     항목은 7바이트
        MUL                             ; CB1F 3d
        LDU    #test_bonus_tbl          ; CB20 cef6f2   보너스 표시 표
        LEAU   B,U                      ; CB23 33c5
        LEAY   <<1,U                    ; CB25 3141     첫 보너스 숫자 세 자리
        LDX    #vram_bonus_1st          ; CB27 8e3e51
        BSR    show_3digits             ; CB2A 8d17     "00 POINTS" 앞에 적음
        TST    ,U                       ; CB2C 6dc4     둘째 보너스가 있는가
        BEQ    show_bonus_only          ; CB2E 270c
        LDX    #vram_bonus_nth          ; CB30 8e3e4d   있으면 둘째 숫자도 적는다
        BSR    show_3digits             ; CB33 8d0e
        LDU    #msg_bonus_every         ; CB35 cef939   "EVERY ... 00 POINTS"
        LDB    #$C0                     ; CB38 c6c0
        BRA    print_at                 ; CB3A 2035
show_bonus_only
        LDB    #$15                     ; CB3C c615     없으면 둘째 줄 21글자를
        LDX    #vram_bonus2             ; CB3E 8e3d2d   빈칸으로 지운다
        BRA    blank_row                ; CB41 2014

* ---- show_3digits: Y의 숫자 세 개를 X부터 적는다
show_3digits
        LDB    #$03                     ; CB43 c603     세 자리
show_3digits_loop
        LDA    ,Y+                      ; CB45 a6a0     표의 숫자가 그대로 타일 번호
        STA    ,X                       ; CB47 a784
        LDA    #$C0                     ; CB49 86c0     색
        STA    >-$400,X                 ; CB4B a789fc00
        LEAX   <$20,X                   ; CB4F 308820   다음 글자 자리
        CLRA                            ; CB52 4f
        DECB                            ; CB53 5a
        BNE    show_3digits_loop        ; CB54 26ef
        RTS                             ; CB56 39
blank_row
        LDA    #$10                     ; CB57 8610     빈칸 타일
blank_row_loop
        STA    ,X                       ; CB59 a784
        LEAX   <$20,X                   ; CB5B 308820   다음 글자 자리
        DECB                            ; CB5E 5a       B글자만큼
        BNE    blank_row_loop           ; CB5F 26f8
        RTS                             ; CB61 39

* ---- test_start_key: START1을 막 눌렀으면 sub_state2 = B로 하고 호출한 루틴까지 끝낸다
* 눌리지 않았을 때만 호출한 곳으로 돌아간다.
test_start_key
        LDA    <in_system_old           ; CB62 9634     직전 프레임에는 떼어져 있고
        EORA   #$08                     ; CB64 8808
        ANDA   <in_system               ; CB66 9431     이번 프레임에 눌린
        ANDA   #$08                     ; CB68 8408     비트 3 = START1
        BNE    test_start_pressed       ; CB6A 2601     눌렸음
        RTS                             ; CB6C 39
test_start_pressed
        STB    <sub_state2              ; CB6D d70e     지정된 단계로 건너뜀
        PULS   X,PC                     ; CB6F 3590     자신의 복귀 주소를 버리고 한 단계 위로 돌아간다

* ---- print_at: U가 가리키는 메시지를 색 B로 출력한다
* 형식: 화면 위치 2바이트, 글자들, $2F = 새 위치가 이어짐, $3F = 끝. 글자 코드 - $30 = 타일 번호.
print_at
        LDX    ,U++                     ; CB71 aec1     화면 위치
print_at_loop
        LDA    ,U+                      ; CB73 a6c0     다음 글자
        CMPA   #$2F                     ; CB75 812f     "/" = 줄바꿈
        BEQ    print_at                 ; CB77 27f8
        CMPA   #$3F                     ; CB79 813f     "?" = 끝
        BEQ    print_at_end             ; CB7B 270d
        SUBA   #$30                     ; CB7D 8030     타일 번호로 바꿈
        STA    ,X                       ; CB7F a784
        STB    >-$400,X                 ; CB81 e789fc00 색 RAM에 색을 적음
        LEAX   <$20,X                   ; CB85 308820   다음 글자 자리
        BRA    print_at_loop            ; CB88 20e9
print_at_end
        RTS                             ; CB8A 39
