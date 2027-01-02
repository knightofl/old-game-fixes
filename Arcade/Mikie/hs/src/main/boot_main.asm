* boot_main.asm - $6000 부터

        SETDP  $29
* ---- main_start: 자가 진단이 끝난 뒤의 초기화
* 화면에 격자 무늬를 잠시 띄우고, RAM과 큐를 비우고, 순위표와 DIP 설정을 읽은 뒤
* IRQ를 켜고 task_loop로 들어간다.
main_start
        CLRA                            ; 6000 4f       래치 비트 0 = 0
        STA    IO_IRQ_ENABLE            ; 6001 b72007   초기화가 끝날 때까지 IRQ 금지
        LDA    #$01                     ; 6004 8601     워치독에 쓸 값
        LDB    #$05                     ; 6006 c605     65536회 반복을 5번: 약 2.8초 대기
loc_6008
        LDX    #$0000                   ; 6008 8e0000
loc_600B
        STA    IO_WATCHDOG              ; 600B b72100   기다리는 동안 워치독이 리셋하지 않게 한다
        LEAX   <<-1,X                   ; 600E 301f
        BNE    loc_600B                 ; 6010 26f9     안쪽 반복
        DECB                            ; 6012 5a
        BNE    loc_6008                 ; 6013 26f3
        LDX    #COLORRAM                ; 6015 8e3800   색 RAM 전체를 색 0으로
        LDD    #$0001                   ; 6018 cc0001   A = 색 0, B = 워치독 값
loc_601B
        STA    ,X+                      ; 601B a780
        STB    IO_WATCHDOG              ; 601D f72100
        CMPX   #$3BFF                   ; 6020 8c3bff   색 RAM의 끝
        BLS    loc_601B                 ; 6023 23f6     $3BFF까지
        LDX    #vram_visible            ; 6025 8e3c40   보이는 첫 줄부터 격자 무늬를 그린다
        LDY    #$0000                   ; 6028 108e0000 한 줄에 놓은 2 x 2 묶음 수
        LDB    #$01                     ; 602C c601
loc_602E
        LDA    #$5C                     ; 602E 865c     타일 4개($5C, $2D, $2E, $5B)로 격자 한 칸
        STA    ,X                       ; 6030 a784     왼쪽 위
        STB    IO_WATCHDOG              ; 6032 f72100
        LDA    #$2D                     ; 6035 862d
        STA    <$20,X                   ; 6037 a78820   $20 뒤 = 이웃한 글자 줄
        STB    IO_WATCHDOG              ; 603A f72100
        LEAX   <<1,X                    ; 603D 3001
        LDA    #$2E                     ; 603F 862e     묶음의 나머지 반쪽
        STA    ,X                       ; 6041 a784
        STB    IO_WATCHDOG              ; 6043 f72100
        LDA    #$5B                     ; 6046 865b     넷째 타일
        STA    <$20,X                   ; 6048 a78820
        STB    IO_WATCHDOG              ; 604B f72100
        LEAX   <<1,X                    ; 604E 3001
        LEAY   <<1,Y                    ; 6050 3121     묶음 하나 완성
        CMPY   #$000F                   ; 6052 108c000f 한 줄에 16묶음(32칸)
        BLS    loc_602E                 ; 6056 23d6     줄 끝까지 반복
        LDY    #$0000                   ; 6058 108e0000 다음 두 줄로
        LEAX   <$20,X                   ; 605C 308820   방금 함께 채운 줄은 건너뛴다
        CMPX   #$3FBF                   ; 605F 8c3fbf   화면 끝까지
        BLS    loc_602E                 ; 6062 23ca     화면을 다 채울 때까지
        LDX    #SPRITERAM               ; 6064 8e2800   스프라이트를 모두 지운다
        LDY    #$0022                   ; 6067 108e0022 34개 x 4바이트
        CLRA                            ; 606B 4f
        CLRB                            ; 606C 5f
loc_606D
        STD    ,X++                     ; 606D ed81     한 번에 4바이트
        STD    ,X++                     ; 606F ed81
        LEAY   <<-1,Y                   ; 6071 313f
        BNE    loc_606D                 ; 6073 26f8     34개를 다 지울 때까지
loc_6075
        LDA    #$05                     ; 6075 8605     격자 화면을 보여주는 시간: 약 2.8초
        LDB    #$01                     ; 6077 c601
loc_6079
        LDX    #$0000                   ; 6079 8e0000
loc_607C
        STB    IO_WATCHDOG              ; 607C f72100   기다리는 동안 워치독 갱신
        LEAX   <<-1,X                   ; 607F 301f
        BNE    loc_607C                 ; 6081 26f9
        DECA                            ; 6083 4a
        BNE    loc_6079                 ; 6084 26f3     바깥 반복 5번
        LDX    #$D151                   ; 6086 8ed151   복제 방지: ROM의 "KONAMI 1984" 문자열을 검사
        LDD    ,X++                     ; 6089 ec81     "KO"
        ADDD   ,X                       ; 608B e384     "NA"를 더하면 $9990이어야 한다
        CMPD   #$9990                   ; 608D 10839990 $4B4F + $4E41
        BNE    loc_6075                 ; 6091 26e2     다르면 이 대기를 영원히 되풀이한다
        LDA    #$29                     ; 6093 8629     지금부터 DP = $29
        TFR    A,DP                     ; 6095 1f8b
        LDD    #$0000                   ; 6097 cc0000   아래에서 RAM을 지울 값이기도 하다
        STA    IO_PALBANK               ; 609A b72200   팔레트 뱅크 0
        LDX    #dp_vars                 ; 609D 8e2900   DP 변수부터
loc_60A0
        STD    ,X++                     ; 60A0 ed81     $2900부터 스택 바로 아래까지 0으로
        CMPX   #stack_top               ; 60A2 8c37fe   스택 영역은 남긴다
        BCS    loc_60A0                 ; 60A5 25f9
        LDX    #draw_list               ; 60A7 8e2890   $2890-$29FF도 지운다 ($2900 이후는 두 번째)
loc_60AA
        STD    ,X++                     ; 60AA ed81
        CMPX   #ranking                 ; 60AC 8c2a00   순위표 앞까지
        BCS    loc_60AA                 ; 60AF 25f9
        LDA    boot_mode                ; 60B1 b637ff   리셋 코드가 정해 둔 시작 단계 (0 또는 3 = 테스트 모드)
        STA    <main_state              ; 60B4 9702     첫 IRQ가 이 단계를 실행한다
        LDX    #SPRITERAM               ; 60B6 8e2800   스프라이트 RAM도 0으로
loc_60B9
        STD    ,X++                     ; 60B9 ed81
        CMPX   #draw_list               ; 60BB 8c2890   스프라이트 RAM의 끝
        BCS    loc_60B9                 ; 60BE 25f9
        LDS    #stack_top               ; 60C0 10ce37fe 스택은 $37FE부터 아래로
        LDX    #snd_queue               ; 60C4 8e2a80   사운드 큐: 읽기와 쓰기 위치가 같으면 빈 것
        STX    <sndq_rd                 ; 60C7 9f18     읽기 위치
        STX    <sndq_wr                 ; 60C9 9f16     쓰기 위치
        LDX    #task_queue              ; 60CB 8e2a40   작업 큐도 처음 위치에서 시작
        STX    <task_rd                 ; 60CE 9f14
        STX    <task_wr                 ; 60D0 9f12
        LDD    #$FFFF                   ; 60D2 ccffff   작업 큐는 $FFFF로 채워 빈 칸을 나타낸다
loc_60D5
        STD    ,X++                     ; 60D5 ed81
        STD    ,X++                     ; 60D7 ed81
        CMPX   #$2A7F                   ; 60D9 8c2a7f   큐의 끝
        BLS    loc_60D5                 ; 60DC 23f7
        LDU    #ranking_default         ; 60DE cece8d   순위표 초기값을 RAM으로 복사
        LDX    #ranking                 ; 60E1 8e2a00   순위표의 RAM 자리
        LDB    #$05                     ; 60E4 c605     항목 5개
        STB    ,-S                      ; 60E6 e7e2     바깥 반복 횟수는 스택에
        LEAY   ,U                       ; 60E8 31c4
loc_60EA
        LDB    #$09                     ; 60EA c609     항목당 9바이트
loc_60EC
        LDA    ,Y+                      ; 60EC a6a0
        STA    ,X+                      ; 60EE a780
        DECB                            ; 60F0 5a
        BNE    loc_60EC                 ; 60F1 26f9     이름, 바퀴 수, 점수 모두 그대로 복사
        DEC    ,S                       ; 60F3 6ae4     다음 항목
        BNE    loc_60EA                 ; 60F5 26f3
        LEAS   <<1,S                    ; 60F7 3261     횟수 버리기
        LDX    <<5,U                    ; 60F9 ae45     1위 항목의 점수(+5)를 최고 점수의 초기값으로
        LDD    <<7,U                    ; 60FB ec47     점수의 하위 4자리
        STX    <hiscore                 ; 60FD 9ff0
        STD    <hiscore_lo              ; 60FF ddf2     최고 점수 하위
        STX    <score                   ; 6101 9f7c     1P 점수 칸에도 같은 값을 넣는다 (첫 대기 화면에 표시됨)
        STD    <score_lo                ; 6103 dd7e     1P 점수 하위
        CLRB                            ; 6105 5f       사운드 명령 0 = 정지
        STB    IO_SOUNDLATCH            ; 6106 f72400
        STB    IO_SOUNDON               ; 6109 f72002   신호선도 0으로 두어 첫 요청을 준비
        LDA    IO_DSW1                  ; 610C b62500   DSW1 = 코인 설정
        COMA                            ; 610F 43       0이 ON이므로 뒤집어 둔다
        STA    <dsw1                    ; 6110 972f     이후 읽을 때는 1 = ON
        LDA    IO_DSW2                  ; 6112 b62501   DSW2 = 잔기, 캐비닛, 보너스, 난이도, 데모 소리
        COMA                            ; 6115 43
        STA    <dsw2                    ; 6116 9730     이후 읽을 때는 1 = ON
        CLRB                            ; 6118 5f
        LDA    <dsw1                    ; 6119 962f     하위 4비트 = 코인 1 요금
        ANDA   #$0F                     ; 611B 840f
        CMPA   #$0F                     ; 611D 810f     모두 ON이면 무료 플레이
        BNE    loc_6122                 ; 611F 2601     하나라도 OFF면 유료
        INCB                            ; 6121 5c
loc_6122
        STB    <free_play               ; 6122 d740     1 = 무료 플레이
        LSLA                            ; 6124 48       표 한 항목은 2바이트
        LDX    #coin1_rate_tbl          ; 6125 8ece27   코인 1 요금표
        LDD    A,X                      ; 6128 ec86     필요 코인 수와 지급 크레딧
        STD    <coin1_need              ; 612A dd28
        LDA    <dsw1                    ; 612C 962f     상위 4비트 = 코인 2 요금
        ANDA   #$F0                     ; 612E 84f0
        LSRA                            ; 6130 44       3번만 밀어 번호 x 2로 만든다
        LSRA                            ; 6131 44
        LSRA                            ; 6132 44
        LDX    #coin2_rate_tbl          ; 6133 8ece47   코인 2 요금표
        LDD    A,X                      ; 6136 ec86
        STD    <coin2_need              ; 6138 dd2d     코인 2의 필요 코인 수와 지급 크레딧
        LDA    <dsw2                    ; 613A 9630     비트 0-1 = 잔기
        ANDA   #$03                     ; 613C 8403
        LDX    #dsw_lives_tbl           ; 613E 8ece07   잔기 표
        LDA    A,X                      ; 6141 a686     3, 4, 5, 7 중 하나
        STA    <lives_setting           ; 6143 973f     새 게임을 시작할 때 쓴다
        CLRB                            ; 6145 5f
        LDA    <dsw2                    ; 6146 9630     비트 2 = 캐비닛
        BITA   #$04                     ; 6148 8504
        BNE    loc_614E                 ; 614A 2602     스위치가 ON이면 0
        LDB    #$01                     ; 614C c601     스위치가 OFF면 1
loc_614E
        STB    <cocktail_mode           ; 614E d742     1이면 2P 차례에 화면을 뒤집고 P2 입력을 쓴다($673F, $6CD2): 테이블형
        LDB    <dsw2                    ; 6150 d630     비트 3-4 = 보너스 점수
        ANDB   #$18                     ; 6152 c418
        LSRB                            ; 6154 54       번호 x 7을 만든다: x4 ...
        PSHS   B                        ; 6155 3404
        LSRB                            ; 6157 54       ... + x2
        PSHS   B                        ; 6158 3404
        LSRB                            ; 615A 54       ... + x1
        ADDB   ,S+                      ; 615B ebe0
        ADDB   ,S+                      ; 615D ebe0
        LDX    #dsw_extend_tbl          ; 615F 8ece0b   한 항목이 7바이트인 표
        LEAX   B,X                      ; 6162 3085     이 설정의 항목
        LDA    ,X+                      ; 6164 a680     첫 바이트: 0이 아니면 반복해서 보너스를 준다
        STA    <bonus_repeat            ; 6166 9744     0 = 한 번만
        LDD    ,X++                     ; 6168 ec81     첫 보너스 점수 3바이트
        STD    <extend_first            ; 616A dd48     점수 상위 4자리와 바로 견주는 값
        LDB    ,X+                      ; 616C e680
        STB    <extend_first_lo         ; 616E d74a
        LDD    ,X++                     ; 6170 ec81     그 다음 보너스까지의 간격 3바이트
        STD    <extend_step             ; 6172 dd45     보너스를 받을 때마다 더할 값
        LDB    ,X+                      ; 6174 e680
        STB    <extend_step_lo          ; 6176 d747
        LDA    <dsw2                    ; 6178 9630     비트 5-6 = 난이도
        ANDA   #$60                     ; 617A 8460
        LSRA                            ; 617C 44       5비트 밀어 표 번호 0-3으로
        LSRA                            ; 617D 44
        LSRA                            ; 617E 44
        LSRA                            ; 617F 44
        LSRA                            ; 6180 44
        LDX    #dsw_difficulty_tbl      ; 6181 8ece67   난이도 표
        LDA    A,X                      ; 6184 a686     시작 난이도 0, 4, 6, 10
        STA    <difficulty              ; 6186 9743     새 게임의 round_level이 된다
        LDB    <dsw2                    ; 6188 d630     비트 7 = 데모 소리
        ANDB   #$80                     ; 618A c480
        SEX                             ; 618C 1d       비트 7을 A 전체로 펼친다 (0 또는 $FF)
        STA    <demo_sound              ; 618D 9741     데모 중 소리를 낼지
        LDA    #$27                     ; 618F 8627     숨은 설정: DSW2 반전값이 정확히 $27이고
        CMPA   <dsw2                    ; 6191 9130
        BNE    loc_619D                 ; 6193 2608     다르면 보통 잔기
        LDA    #$FF                     ; 6195 86ff     DSW1이 모두 ON(코인 1, 2 모두 $F)이면
        CMPA   <dsw1                    ; 6197 912f
        BNE    loc_619D                 ; 6199 2602     다르면 보통 잔기
        STA    <lives_setting           ; 619B 973f     잔기 255
loc_619D
        LDA    #$FF                     ; 619D 86ff
        STA    IO_IRQ_ENABLE            ; 619F b72007   비트 0 = 1: IRQ 허용
        ANDCC  #$EF                     ; 61A2 1cef     CPU 쪽 IRQ 마스크 해제
        BRA    task_loop                ; 61A4 2016     이후 게임은 IRQ가 진행한다
task_run
        ANDA   #$7F                     ; 61A6 847f     LSLA로 생긴 번호 x 2에서 비트 7을 지운다
        LDU    #$FFFF                   ; 61A8 ceffff   꺼낸 칸은 빈 칸($FFFF)으로 되돌린다
        STU    ,X++                     ; 61AB ef81     읽기 위치를 한 칸 앞으로
        CMPX   #$2A7F                   ; 61AD 8c2a7f   큐 끝을 넘으면
        BLS    loc_61B5                 ; 61B0 2303
        LDX    #task_queue              ; 61B2 8e2a40   처음으로 돌아간다
loc_61B5
        STX    <task_rd                 ; 61B5 9f14     실행하기 전에 읽기 위치부터 갱신
        LDX    #task_table              ; 61B7 8ece6b   작업 번호별 루틴
        JSR    [A,X]                    ; 61BA ad96     B = 인자, U = $FFFF 상태로 호출

* ---- task_loop: 메인 루프. 작업 큐에서 하나씩 꺼내 실행한다
* 큐가 비어 있으면(번호의 비트 7 = 1) 그동안 현재 플레이어 표시를 깜박인다.
task_loop
        LDX    <task_rd                 ; 61BC 9e14     다음에 읽을 칸
        LDD    ,X                       ; 61BE ec84     A = 작업 번호, B = 인자
        LSLA                            ; 61C0 48       비트 7이 1이면 빈 칸
        BCC    task_run                 ; 61C1 24e3     요청이 있으면 실행
        BSR    blink_player_label       ; 61C3 8d02     할 일이 없을 때만 깜박임 처리
        BRA    task_loop                ; 61C5 20f5     큐를 계속 살핀다

* ---- blink_player_label: 차례인 플레이어의 "1P"/"2P" 글자를 16프레임마다 켜고 끈다
blink_player_label
        TST    <game_active             ; 61C7 0d20     데모 중에는 깜박이지 않는다
        BEQ    loc_61FB                 ; 61C9 2730
        LDB    <frame_lo                ; 61CB d622     프레임 번호로 박자를 맞춘다
        BITB   #$0F                     ; 61CD c50f     16프레임 경계에서는 쉬어 간다
        BEQ    loc_61FB                 ; 61CF 272a
        BITB   #$10                     ; 61D1 c510     비트 4: 끄는 구간과 켜는 구간
        BEQ    loc_61E7                 ; 61D3 2712     짝수 구간에서는 글자를 쓴다
        LDX    #vram_label_1p           ; 61D5 8e3c5f   1P 자리
        TST    <cur_player              ; 61D8 0d1e
        BEQ    loc_61DF                 ; 61DA 2703     1P 차례
        LDX    #vram_label_2p           ; 61DC 8e3edf   2P 자리
loc_61DF
        LDA    #$10                     ; 61DF 8610     타일 $10 = 빈칸
        STA    ,X                       ; 61E1 a784
        STA    <$20,X                   ; 61E3 a78820   두 글자 모두 지운다
        RTS                             ; 61E6 39
loc_61E7
        LDX    #vram_label_1p           ; 61E7 8e3c5f   1P 자리
        LDB    #$01                     ; 61EA c601     숫자 1
        TST    <cur_player              ; 61EC 0d1e
        BEQ    loc_61F4                 ; 61EE 2704
        LDX    #vram_label_2p           ; 61F0 8e3edf   2P 자리
        INCB                            ; 61F3 5c       숫자 2
loc_61F4
        STB    ,X                       ; 61F4 e784
        LDB    #$20                     ; 61F6 c620     타일 $20 = 'P' ($50 - $30)
        STB    <$20,X                   ; 61F8 e78820   숫자 옆에 'P'
loc_61FB
        RTS                             ; 61FB 39

* 호출하는 곳을 찾지 못한 코드: A의 타일로 화면 끝 줄 28칸을 채운다. 시험용으로 남은 것으로 보인다(추정).
        LDX    #vram_last_col           ; 61FC 8e3fbe
        LDB    #$1C                     ; 61FF c61c     28칸
loc_6201
        STA    ,X                       ; 6201 a784
        LEAX   <-$20,X                  ; 6203 3088e0   거꾸로 한 칸씩
        DECB                            ; 6206 5a
        BNE    loc_6201                 ; 6207 26f8
        RTS                             ; 6209 39

* ---- irq_handler: 매 프레임(약 60 Hz) 게임 전체를 한 단계 진행한다
* 스프라이트 전송 -> 입력 읽기 -> 사운드 한 바이트 전송 -> 코인 -> main_state별 처리 순서.
* 맨 앞에서 추가 ROM 자리 $5FF0-$5FFF가 55 AA로 채워져 있으면 $5000으로 뛴다 (개발/진단용 ROM 연결점으로 추정).
irq_handler
        CLRA                            ; 620A 4f
        STA    IO_IRQ_ENABLE            ; 620B b72007   처리 중에는 IRQ를 끈다
        STA    IO_WATCHDOG              ; 620E b72100   매 프레임 워치독 갱신
        LDX    #$5FF0                   ; 6211 8e5ff0   추가 ROM의 마지막 16바이트
loc_6214
        LDA    #$55                     ; 6214 8655     55와 AA가 번갈아 있어야 한다
        CMPA   ,X+                      ; 6216 a180
        BNE    loc_6228                 ; 6218 260e     다르면 보통의 처리로
        LDA    #$AA                     ; 621A 86aa     둘째 바이트는 AA
        CMPA   ,X+                      ; 621C a180
        BNE    loc_6228                 ; 621E 2608     추가 ROM 없음
        CMPX   #main_start              ; 6220 8c6000   16바이트가 모두 맞으면
        BCS    loc_6214                 ; 6223 25ef
        JMP    $5000                    ; 6225 7e5000   추가 ROM의 코드로 (이 세트에는 없음)
loc_6228
        LDD    #$0001                   ; 6228 cc0001   프레임 번호 증가
        ADDD   <frame_count             ; 622B d321
        STD    <frame_count             ; 622D dd21     데모와 깜박임, 움직임의 박자로 쓰인다
        LDA    <main_state              ; 622F 9602     테스트 모드(3)는 따로 처리한다
        CMPA   #$03                     ; 6231 8103
        BEQ    loc_624E                 ; 6233 2719     테스트 모드로
        BSR    copy_sprites             ; 6235 8d1c     지난 프레임에 만든 스프라이트를 먼저 내보낸다
        JSR    read_inputs              ; 6237 bd6280   입력 읽기
        JSR    snd_dispatch             ; 623A bdbc73   사운드 CPU로 명령 하나 보내기
        JSR    coin_update              ; 623D bd62a5   코인 처리
        LDA    <main_state              ; 6240 9602     0 초기화, 1 대기 화면, 2 게임
        LSLA                            ; 6242 48
        LDX    #main_state_tbl          ; 6243 8eceba
        JSR    [A,X]                    ; 6246 ad96     해당 단계 실행
loc_6248
        LDA    #$01                     ; 6248 8601     다음 IRQ를 허용하고 끝낸다
        STA    IO_IRQ_ENABLE            ; 624A b72007
        RTI                             ; 624D 3b
loc_624E
        JSR    test_mode                ; 624E bdc97c   테스트 모드의 한 프레임
        BRA    loc_6248                 ; 6251 20f5

* ---- copy_sprites: sprite_buf에서 쓰는 항목만 앞으로 모아 스프라이트 RAM에 복사한다
* 버퍼 38항목($36D0-$3767) 중 Y = $FC인 것은 숨긴 것으로 보고 건너뛴다. 남은 하드웨어 자리는 Y = $FC로 숨긴다.
* 하드웨어 자리는 36개라 38항목이 모두 쓰이면 뒤의 정렬 목록 $2890-$2897까지 쓴다(그 목록은 매번 새로 만든다).
* ? 정리는 34개까지만 하므로, 35-36번째 자리에는 전에 쓴 스프라이트가 남을 수 있다.
copy_sprites
        LDU    #SPRITERAM               ; 6253 ce2800   하드웨어 스프라이트 자리
        LDX    #sprite_buf              ; 6256 8e36d0   프로그램이 만든 스프라이트
        LDA    #$26                     ; 6259 8626     버퍼 항목 38개
        STA    <tmp_50                  ; 625B 9750
loc_625D
        LDD    ,X++                     ; 625D ec81     A = 속성, B = Y
        CMPB   #$FC                     ; 625F c1fc     $FC = 화면 밖(숨김)
        BEQ    loc_626B                 ; 6261 2708     숨긴 항목
        STD    ,U++                     ; 6263 edc1
        LDD    ,X++                     ; 6265 ec81     타일과 X
        STD    ,U++                     ; 6267 edc1
        BRA    loc_626D                 ; 6269 2002
loc_626B
        LEAX   <<2,X                    ; 626B 3002     숨긴 항목은 나머지 2바이트도 건너뛴다
loc_626D
        DEC    <tmp_50                  ; 626D 0a50
        BNE    loc_625D                 ; 626F 26ec     38항목 모두
        LDA    #$FC                     ; 6271 86fc     남은 자리는 화면 밖으로
loc_6273
        CMPU   #$2888                   ; 6273 11832888 34개까지만 정리한다
        BCC    loc_627F                 ; 6277 2406     다 정리했으면 끝
        STA    <<1,U                    ; 6279 a741     Y만 바꾼다
        LEAU   <<4,U                    ; 627B 3344
        BRA    loc_6273                 ; 627D 20f4
loc_627F
        RTS                             ; 627F 39

* ---- read_inputs: 입력 포트를 읽어 1 = 눌림으로 저장하고, 지난 값을 보관한다
* SYSTEM은 코인 판정을 위해 4프레임분을 보관한다.
read_inputs
        LDA    <in_system_old2          ; 6280 9637     3프레임 전 값
        STA    <in_system_old3          ; 6282 9738
        LDA    <in_system_old           ; 6284 9634     2프레임 전 값
        STA    <in_system_old2          ; 6286 9737
        LDA    <in_system               ; 6288 9631     직전 값
        STA    <in_system_old           ; 628A 9734
        LDA    <in_p1                   ; 628C 9632     P1, P2는 직전 값만
        STA    <in_p1_old               ; 628E 9735
        LDA    <in_p2                   ; 6290 9633
        STA    <in_p2_old               ; 6292 9736
        LDA    IO_SYSTEM                ; 6294 b62400   코인, 서비스, START
        COMA                            ; 6297 43       0 = 눌림을 뒤집는다
        STA    <in_system               ; 6298 9731
        LDA    IO_P1                    ; 629A b62401   P1 조이스틱과 버튼
        COMA                            ; 629D 43
        LDB    IO_P2                    ; 629E f62402   P2 조이스틱과 버튼
        COMB                            ; 62A1 53
        STD    <in_p1                   ; 62A2 dd32     in_p1과 in_p2를 한 번에 저장
        RTS                             ; 62A4 39

* ---- coin_update: 코인 카운터를 움직이고 새로 들어온 코인을 크레딧으로 바꾼다
coin_update
        LDX    #coin1_rec               ; 62A5 8e2925   코인 1 기록
        LDU    #$2000                   ; 62A8 ce2000   코인 카운터 1의 래치
        BSR    coin_counter_step        ; 62AB 8d0e
        LEAX   <<5,X                    ; 62AD 3005     코인 2 기록으로 (+5바이트)
        LDU    #$2001                   ; 62AF ce2001   코인 카운터 2의 래치
        BSR    coin_counter_step        ; 62B2 8d07
        BSR    coin_edge                ; 62B4 8d22     이번 프레임에 확정된 코인 비트
        STB    <tmp_50                  ; 62B6 d750     비트 0 코인 1, 1 코인 2, 2 서비스
        BSR    coin_credit              ; 62B8 8d36     코인 1, 2, 서비스를 각각 처리
        RTS                             ; 62BA 39

* ---- coin_counter_step: 기계식 코인 카운터에 펄스를 보낸다
* X = 코인 기록, U = 래치 주소. 한 펄스는 60프레임이며 앞 30프레임만 켠다.
coin_counter_step
        CLRA                            ; 62BB 4f
        LDB    <<2,X                    ; 62BC e602     진행 중인 펄스의 남은 시간
        BEQ    loc_62CA                 ; 62BE 270a     쉬는 중이면 다음 코인을 본다
        DECB                            ; 62C0 5a
        STB    <<2,X                    ; 62C1 e702     1프레임 진행
        CMPB   #$1E                     ; 62C3 c11e     30프레임이 남으면
        BNE    loc_62D7                 ; 62C5 2610
        STA    ,U                       ; 62C7 a7c4     카운터를 끈다
        RTS                             ; 62C9 39
loc_62CA
        LDB    ,X                       ; 62CA e684     아직 세지 않은 코인
        BEQ    loc_62D7                 ; 62CC 2709     셀 코인이 없다
        DEC    ,X                       ; 62CE 6a84     하나 꺼내어
        INCA                            ; 62D0 4c
        STA    ,U                       ; 62D1 a7c4     카운터를 켠다
        LDB    #$3C                     ; 62D3 c63c     60프레임짜리 펄스
        STB    <<2,X                    ; 62D5 e702
loc_62D7
        RTS                             ; 62D7 39

* ---- coin_edge: 코인/서비스 스위치 판정. 돌려주는 값 B = 이번에 확정된 비트
* 앞의 두 프레임은 눌림, 최근 두 프레임은 떨어짐이어야 하므로 잡음과 길게 누름을 거른다.
coin_edge
        LDB    <in_system               ; 62D8 d631     최근 두 프레임 중 한 번이라도 눌렸으면 제외
        ORB    <in_system_old           ; 62DA da34
        COMB                            ; 62DC 53
        ANDB   <in_system_old2          ; 62DD d437     그 전 두 프레임은 모두 눌려 있어야 한다
        ANDB   <in_system_old3          ; 62DF d438     연속 두 프레임 눌림을 확인
        ANDB   #$07                     ; 62E1 c407     코인 1, 코인 2, 서비스만
        BEQ    loc_6312                 ; 62E3 272d     없으면 B = 0으로 끝낸다
        PSHS   B                        ; 62E5 3404
        TST    <game_active             ; 62E7 0d20     게임 중에는 코인 소리를 내지 않는다
        BNE    loc_62EE                 ; 62E9 2603     게임 중이면 소리 생략
        JSR    snd_coin                 ; 62EB bdbccb   사운드 1 = 코인 소리 (데모 소리 설정과 무관)
loc_62EE
        PULS   B,PC                     ; 62EE 3584     확정된 비트를 돌려준다

* ---- coin_credit: 확정된 코인마다 기록을 갱신한다. 서비스는 바로 1크레딧
coin_credit
        LDB    <tmp_50                  ; 62F0 d650
        BITB   #$01                     ; 62F2 c501     코인 1
        BEQ    loc_62FB                 ; 62F4 2705
        LDX    #coin1_rec               ; 62F6 8e2925
        BSR    coin_accept              ; 62F9 8d18     코인 1 기록에 반영
loc_62FB
        LDB    <tmp_50                  ; 62FB d650
        BITB   #$02                     ; 62FD c502     코인 2
        BEQ    loc_6306                 ; 62FF 2705
        LDX    #coin2_rec               ; 6301 8e292a   코인 2 기록
        BSR    coin_accept              ; 6304 8d0d     코인 2 기록에 반영
loc_6306
        LDB    <tmp_50                  ; 6306 d650
        BITB   #$04                     ; 6308 c504     서비스 스위치
        BEQ    loc_6312                 ; 630A 2706
        INC    <credits                 ; 630C 0c23     1크레딧
        BNE    loc_6312                 ; 630E 2602
        DEC    <credits                 ; 6310 0a23     255를 넘으면 되돌린다
loc_6312
        RTS                             ; 6312 39

* ---- coin_accept: 코인 한 개. X = 코인 기록
coin_accept
        INC    ,X                       ; 6313 6c84     코인 카운터가 셀 몫
        INC    <<1,X                    ; 6315 6c01     넣은 코인 수
        LDA    <<1,X                    ; 6317 a601
        CMPA   <<3,X                    ; 6319 a103     요금만큼 모였는가
        BNE    loc_6312                 ; 631B 26f5     아직 모자라면 끝
        LDA    <<4,X                    ; 631D a604     지급 크레딧
        ADDA   <credits                 ; 631F 9b23     가진 크레딧에 더한다
        BCS    loc_6325                 ; 6321 2502     255를 넘으면 더하지 않는다
        STA    <credits                 ; 6323 9723
loc_6325
        CLR    <<1,X                    ; 6325 6f01     다음 요금을 처음부터 센다
        RTS                             ; 6327 39
