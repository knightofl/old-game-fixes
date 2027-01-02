* bank2 - 시작 주소 $6000, 뱅크 2
* 서비스 모드(시험 화면) 프로그램.

* 쓰이지 않음, 코드 앞의 0 두 바이트
unused_6000
        FCB    $00,$00                  ; 6000

* 서비스 모드, 프레임마다 한 번(메인 모드 3). 스타트 버튼과 뒤집기 스위치를 읽고 svc_screen 화면을 실행한다.
svc_run LDA    svc_start_now            ; 6002 b61802  새로 눌린 것을 알려고 지난 프레임의 버튼을 보관
        STA    svc_start_prev           ; 6005 b71803
        LDA    >IO_SYSTEM               ; 6008 b60010
        ANDA   #$18                     ; 600B 8418  스타트 1과 스타트 2만, 0 = 눌림
        STA    svc_start_now            ; 600D b71802
        LDB    <shadow_ctrl7            ; 6010 d6f0  화면 뒤집기는 DSW3 b0을 바로 따름
        ANDB   #$F7                     ; 6012 c4f7
        LDA    >IO_DSW3                 ; 6014 b60016
        ANDA   #$01                     ; 6017 8401
        BNE    b2_loc_601D              ; 6019 2602  스위치 비트 1: 정상 화면
        ORB    #$08                     ; 601B ca08
b2_loc_601D
        STB    <shadow_ctrl7            ; 601D d7f0
        ANDB   #$08                     ; 601F c408  둘째 칩은 뒤집기 비트만 받음
        STB    <flip_flag               ; 6021 d7f8
        STB    >K2_CTRL7                ; 6023 f70067
        LDB    svc_screen               ; 6026 f61800  현재 화면
        LSLB                            ; 6029 58
        LDU    #svc_screen_table        ; 602A ce6c00
        JMP    [B,U]                    ; 602D 6ed5  표 $6C00: 0 준비, 1 입력, 2 코인 카운터, 3 스위치, 4 무늬, 5 색, 6 소리, 7 1로 돌아감

* 화면 1: 입력 시험. 모든 스위치 비트를 0이나 1로 보여 준다.
svc_io_test
        LDA    svc_step                 ; 602F b61801  단계 0: 문구를 그린다
        BNE    b2_loc_6041              ; 6032 260d
        CLRB                            ; 6034 5f  색 속성 0
        JSR    svc_clear_screen         ; 6035 bd63f5
        LDB    #$18                     ; 6038 c618  문구 $18, "IO READ TEST"와 모든 표제
        JSR    svc_print                ; 603A bd6446
        INC    svc_step                 ; 603D 7c1801
        RTS                             ; 6040 39
b2_loc_6041
        LDA    >IO_P1                   ; 6041 b60011  매 프레임: 플레이어 1의 6비트
        LDX    #K1_TILE_A+$2A4          ; 6044 8e26a4
        LDB    #$06                     ; 6047 c606  왼쪽, 오른쪽, 위, 아래, 버튼 두 개
        BSR    svc_show_bits_a          ; 6049 8d43
        LDA    >IO_P2                   ; 604B b60012  플레이어 2
        LDX    #K1_TILE_A+$244          ; 604E 8e2644
        LDB    #$06                     ; 6051 c606
        BSR    svc_show_bits_a          ; 6053 8d39
        LDA    >IO_SYSTEM               ; 6055 b60010  코인, 서비스, 스타트 버튼
        LDX    #K1_TILE_A+$C4           ; 6058 8e24c4
        LDB    #$05                     ; 605B c605  5비트
        BSR    svc_show_bits_a          ; 605D 8d2f
        LDA    >IO_DSW1                 ; 605F b60014  DIP 스위치 1, 스위치 8개를 한 줄에
        LDX    #K1_TILE_A+$275          ; 6062 8e2675
        LDB    #$08                     ; 6065 c608
        BSR    svc_show_bits_b          ; 6067 8d37
        LDA    >IO_DSW2                 ; 6069 b60015  DIP 스위치 2
        LDX    #K1_TILE_A+$277          ; 606C 8e2677
        LDB    #$08                     ; 606F c608
        BSR    svc_show_bits_b          ; 6071 8d2d
        LDA    >IO_DSW3                 ; 6073 b60016  DIP 스위치 3에는 스위치가 4개
        LDX    #K1_TILE_A+$279          ; 6076 8e2679
        LDB    #$04                     ; 6079 c604
        BSR    svc_show_bits_b          ; 607B 8d23

* 두 스타트 버튼이 모두 눌려 있고 한 프레임 전에는 둘 다 눌려 있지는 않았으면 다음 화면으로 간다.
svc_next_on_starts
        LDA    svc_start_now            ; 607D b61802
        BNE    b2_loc_608D              ; 6080 260b  적어도 하나는 눌리지 않음
        LDA    svc_start_prev           ; 6082 b61803
        BEQ    b2_loc_608D              ; 6085 2706  둘 다 이미 누르고 있던 것

* 다음 화면, 첫 단계부터
svc_next_screen
        INC    svc_screen               ; 6087 7c1800
        CLR    svc_step                 ; 608A 7f1801
b2_loc_608D
        RTS                             ; 608D 39

* A의 하위 B개 비트를 비트 0부터 위로 하나씩 세로로 보여 준다. 입력: X = 첫 타일. 눌린 스위치(비트 0)는 1로 보인다.
svc_show_bits_a
        STB    <tmpa2                   ; 608E d7a2  비트 수
b2_loc_6090
        LDB    #$00                     ; 6090 c600
        LSRA                            ; 6092 44  다음 비트
        BCS    b2_loc_6097              ; 6093 2502
        LDB    #$01                     ; 6095 c601  0이 활성: 0을 숫자 1로 표시
b2_loc_6097
        STB    ,X                       ; 6097 e784
        LEAX   <<2,X                    ; 6099 3002  두 칸 앞으로: 돌려 놓은 모니터에서 한 줄 건너 다음 줄
        DEC    <tmpa2                   ; 609B 0aa2
        BNE    b2_loc_6090              ; 609D 26f1
        RTS                             ; 609F 39

* 같은 일을 가로로 나란히
svc_show_bits_b
        STB    <tmpa2                   ; 60A0 d7a2  비트 수
b2_loc_60A2
        LDB    #$00                     ; 60A2 c600
        LSRA                            ; 60A4 44  다음 비트
        BCS    b2_loc_60A9              ; 60A5 2502
        LDB    #$01                     ; 60A7 c601  스위치 켜짐 = 숫자 1
b2_loc_60A9
        STB    ,X                       ; 60A9 e784
        LEAX   <-$40,X                  ; 60AB 3088c0  옆으로 두 칸
        DEC    <tmpa2                   ; 60AE 0aa2
        BNE    b2_loc_60A2              ; 60B0 26f0
        RTS                             ; 60B2 39

* 화면 2: 두 코인 카운터에 네 번씩 펄스를 주고, 이를 두 번 반복한 뒤 스스로 다음으로 넘어간다.
svc_coin_test
        LDA    svc_step                 ; 60B3 b61801  단계 0: 그리기
        BNE    b2_loc_60E4              ; 60B6 262c
        CLRB                            ; 60B8 5f
        JSR    svc_clear_screen         ; 60B9 bd63f5
        LDB    #$19                     ; 60BC c619  문구 $19, "COIN COUNTER TEST"
        JSR    svc_print                ; 60BE bd6446
        LDB    #$36                     ; 60C1 c636  문구 $36, 저작권 줄
        JSR    svc_print                ; 60C3 bd6446
        LDA    #$10                     ; 60C6 8610  반 펄스당 16 프레임
        STA    svc_tmp8                 ; 60C8 b71808
        CLR    svc_tmp9                 ; 60CB 7f1809  펄스부터 시작
        LDA    #$02                     ; 60CE 8602  두 회차
        STA    svc_coin_rounds          ; 60D0 b7180c
        INC    svc_step                 ; 60D3 7c1801

* 회차 시작: 카운터 1, 표제 뒤에 숫자 1
svc_coin_first
        LDA    #$01                     ; 60D6 8601
        STA    K1_TILE_A+$109           ; 60D8 b72509  화면에 표시할 카운터 번호
        LDA    #$01                     ; 60DB 8601
        STA    svc_coin_bit             ; 60DD b7180a  카운터 1의 비트
        CLR    svc_coin_phases          ; 60E0 7f180b
        RTS                             ; 60E3 39
b2_loc_60E4
        DEC    svc_tmp8                 ; 60E4 7a1808  단계 1: 다음 반 펄스를 기다림
        BNE    b2_loc_6115              ; 60E7 262c
        CLRB                            ; 60E9 5f  꺼짐 절반: 0을 쓴다
        LDA    svc_tmp9                 ; 60EA b61809
        BNE    b2_loc_60F2              ; 60ED 2603
        LDB    svc_coin_bit             ; 60EF f6180a  켜짐 절반: 카운터의 비트
b2_loc_60F2
        STB    >IO_COIN_COUNTER         ; 60F2 f70018
        INC    svc_coin_phases          ; 60F5 7c180b  반 펄스를 센다
        LDA    #$10                     ; 60F8 8610  다시 16 프레임
        STA    svc_tmp8                 ; 60FA b71808
        COM    svc_tmp9                 ; 60FD 731809  켜짐 <-> 꺼짐
        LDA    svc_coin_phases          ; 6100 b6180b
        CMPA   #$10                     ; 6103 8110  절반 16 개: 두 카운터 모두 끝
        BEQ    b2_loc_6118              ; 6105 2711
        CMPA   #$08                     ; 6107 8108  절반 8개: 카운터 2
        BNE    b2_loc_6115              ; 6109 260a
        LDB    #$02                     ; 610B c602
        STB    svc_coin_bit             ; 610D f7180a
        LDA    #$02                     ; 6110 8602
        STA    K1_TILE_A+$109           ; 6112 b72509  숫자 2를 표시
b2_loc_6115
        JMP    svc_next_on_starts       ; 6115 7e607d
b2_loc_6118
        DEC    svc_coin_rounds          ; 6118 7a180c  한 회차 끝
        BNE    b2_loc_6120              ; 611B 2603
        JMP    svc_next_screen          ; 611D 7e6087  모든 회차 끝: 다음 화면
b2_loc_6120
        BSR    svc_coin_first           ; 6120 8db4
        BRA    b2_loc_6115              ; 6122 20f1

* 화면 3: DIP 스위치의 뜻. 문구를 매 프레임 다시 그리므로 바뀐 것이 바로 보인다.
svc_dip_screen
        LDA    svc_step                 ; 6124 b61801  단계 0: 그리기
        BNE    b2_loc_6135              ; 6127 260c
        INC    svc_step                 ; 6129 7c1801
        CLRB                            ; 612C 5f
        JSR    svc_clear_screen         ; 612D bd63f5
        LDB    #$1A                     ; 6130 c61a  문구 $1A, 표제
        JMP    svc_print                ; 6132 7e6446
b2_loc_6135
        LDA    >IO_DSW1                 ; 6135 b60014
        COMA                            ; 6138 43  코인 슬롯 1: DSW1의 하위 니블, 반전
        ANDA   #$0F                     ; 6139 840f
        CMPA   #$0F                     ; 613B 810f  15 = 무료 플레이
        BEQ    b2_loc_619D              ; 613D 275e
        STA    svc_tmp8                 ; 613F b71808
        LDB    #$1B                     ; 6142 c61b  문구 $1B, "COIN1  COINS  PLAYS"
        JSR    svc_print                ; 6144 bd6446
        LDA    svc_tmp8                 ; 6147 b61808
        LSLA                            ; 614A 48
        LDU    #svc_coinage_table       ; 614B ce6c10  쌍: 코인, 플레이
        LDD    A,U                      ; 614E ecc6
        STA    K1_TILE_A+$282           ; 6150 b72682  코인 수
        STB    K1_TILE_A+$182           ; 6153 f72582  플레이 수
        DECA                            ; 6156 4a  코인 하나: 복수형 S를 지운다
        BNE    b2_loc_615E              ; 6157 2605
        LDA    #$10                     ; 6159 8610
        STA    K1_TILE_A+$1C2           ; 615B b725c2
b2_loc_615E
        DECB                            ; 615E 5a  플레이 하나: 그 S도 지운다
        BNE    b2_loc_6166              ; 615F 2605
        LDA    #$10                     ; 6161 8610
        STA    K1_TILE_A+$C2            ; 6163 b724c2
b2_loc_6166
        LDA    >IO_DSW1                 ; 6166 b60014
        COMA                            ; 6169 43  코인 슬롯 2: 상위 니블
        LSRA                            ; 616A 44
        LSRA                            ; 616B 44
        LSRA                            ; 616C 44
        LSRA                            ; 616D 44
        ANDA   #$0F                     ; 616E 840f  이제 하위 비트에 있음
        CMPA   #$0F                     ; 6170 810f  15 = 슬롯이 유효하지 않음
        BEQ    b2_loc_61A6              ; 6172 2732
        STA    svc_tmp8                 ; 6174 b71808
        LDB    #$1C                     ; 6177 c61c  문구 $1C, "COIN2  COINS  PLAYS"
        JSR    svc_print                ; 6179 bd6446
        LDA    svc_tmp8                 ; 617C b61808
        LSLA                            ; 617F 48
        LDU    #svc_coinage_table       ; 6180 ce6c10  같은 쌍 표
        LDD    A,U                      ; 6183 ecc6
        STA    K1_TILE_A+$284           ; 6185 b72684
        STB    K1_TILE_A+$184           ; 6188 f72584  플레이 수
        DECA                            ; 618B 4a  코인 하나: S를 지운다
        BNE    b2_loc_6193              ; 618C 2605
        LDA    #$10                     ; 618E 8610
        STA    K1_TILE_A+$1C4           ; 6190 b725c4
b2_loc_6193
        DECB                            ; 6193 5a  플레이 하나: S를 지운다
        BNE    b2_loc_619B              ; 6194 2605
        LDA    #$10                     ; 6196 8610
        STA    K1_TILE_A+$C4            ; 6198 b724c4
b2_loc_619B
        BRA    b2_loc_61AB              ; 619B 200e
b2_loc_619D
        LDB    #$24                     ; 619D c624  문구 $24, 코인 2 줄을 덮는 빈칸
        JSR    svc_print                ; 619F bd6446
        LDB    #$1D                     ; 61A2 c61d  문구 $1D, "FREE PLAY"
        BRA    b2_loc_61A8              ; 61A4 2002
b2_loc_61A6
        LDB    #$1E                     ; 61A6 c61e  문구 $1E, "COIN2 INVALIDITY"
b2_loc_61A8
        JSR    svc_print                ; 61A8 bd6446
b2_loc_61AB
        LDB    #$1F                     ; 61AB c61f  문구 $1F, 보너스 목숨의 표제
        JSR    svc_print                ; 61AD bd6446
        LDA    >IO_DSW2                 ; 61B0 b60015
        COMA                            ; 61B3 43  보너스 목숨: DSW2 b3-4 반전
        LSRA                            ; 61B4 44
        LSRA                            ; 61B5 44
        LSRA                            ; 61B6 44
        ANDA   #$03                     ; 61B7 8403
        LDU    #svc_bonus_texts         ; 61B9 ce6c2e
        LDB    A,U                      ; 61BC e6c6  문구 $20-$23
        JSR    svc_print                ; 61BE bd6446
        LDB    #$25                     ; 61C1 c625  데모 소리: $25 "ON", $26 "OFF"
        LDA    >IO_DSW2                 ; 61C3 b60015
        BITA   #$80                     ; 61C6 8580  b7 = 0이면 켜짐
        BEQ    b2_loc_61CB              ; 61C8 2701
        INCB                            ; 61CA 5c
b2_loc_61CB
        JSR    svc_print                ; 61CB bd6446
        LDA    >IO_DSW2                 ; 61CE b60015
        ROLA                            ; 61D1 49  캐리를 거쳐 네 번 돌리면 b5-6이 b0-1로 온다
        ROLA                            ; 61D2 49
        ROLA                            ; 61D3 49
        ROLA                            ; 61D4 49
        ANDA   #$03                     ; 61D5 8403  난이도, 3 = 쉬움
        LDU    #svc_difficulty_texts    ; 61D7 ce6c32
        LDB    A,U                      ; 61DA e6c6  문구 $27-$2A
        JSR    svc_print                ; 61DC bd6446
        LDA    >IO_DSW2                 ; 61DF b60015
        ANDA   #$03                     ; 61E2 8403  목숨: DSW2 b0-1
        LDU    #svc_lives_digits        ; 61E4 ce6c36  BUG: 7 4 3 2로 표시하지만, 여기서 4로 표시할 때 게임(표 b0:6547)은 목숨 5개를 준다(둘 다 관찰)
        LDA    A,U                      ; 61E7 a6c6
        STA    K1_TILE_A+$192           ; 61E9 b72592  표제 뒤의 숫자
        LDB    #$31                     ; 61EC c631  화면: $31 정상, $32 뒤집힘
        LDA    >IO_DSW3                 ; 61EE b60016
        BITA   #$01                     ; 61F1 8501  b0 = 뒤집기 스위치
        BNE    b2_loc_61F6              ; 61F3 2601
        INCB                            ; 61F5 5c
b2_loc_61F6
        JSR    svc_print                ; 61F6 bd6446
        LDB    #$2D                     ; 61F9 c62d  $2D "GAME MODE", $2E "TEST MODE"
        LDA    >IO_DSW3                 ; 61FB b60016
        BITA   #$04                     ; 61FE 8504  b2 = 서비스 모드 스위치
        BNE    b2_loc_6203              ; 6200 2601
        INCB                            ; 6202 5c
b2_loc_6203
        JSR    svc_print                ; 6203 bd6446
        LDB    #$2F                     ; 6206 c62f  $2F 스테레오, $30 모노
        LDA    >IO_DSW3                 ; 6208 b60016
        BITA   #$08                     ; 620B 8508  b3 = 소리 스위치
        BNE    b2_loc_6210              ; 620D 2601
        INCB                            ; 620F 5c
b2_loc_6210
        JSR    svc_print                ; 6210 bd6446
        JMP    svc_next_on_starts       ; 6213 7e607d  두 스타트 모두: 다음 화면

* 화면 5: 색 시험. 두 칩의 단색 타일로 된 큰 블록.
svc_color_test
        LDA    svc_step                 ; 6216 b61801  단계 0
        BNE    b2_loc_622A              ; 6219 260f
        JSR    svc_palette_color_test   ; 621B bd63eb  이 화면에서는 칩 1을 팔레트 뱅크 3으로
        INC    svc_step                 ; 621E 7c1801
        CLRB                            ; 6221 5f
        JSR    svc_clear_screen         ; 6222 bd63f5
        LDB    #$33                     ; 6225 c633  문구 $33, "COLOR TEST"
        JMP    svc_print                ; 6227 7e6446
b2_loc_622A
        DECA                            ; 622A 4a
        LBNE   b2_loc_62B1              ; 622B 10260082  단계 2: 기다리기만 함
        LDU    #svc_color_bar_tiles     ; 622F ce6c3a  색 막대 8개
        LDX    #K1_TILE_A+$383          ; 6232 8e2783  오른쪽 열, 칩 1
        LDB    #$08                     ; 6235 c608  타일 8개
        STB    <tmpa3                   ; 6237 d7a3
        STB    <tmpa0                   ; 6239 d7a0
        LDB    #$00                     ; 623B c600  속성 0
b2_loc_623D
        LDA    ,U+                      ; 623D a6c0  이 막대의 타일
        LDB    #$03                     ; 623F c603  막대는 3 x 8칸
        STB    <tmpa2                   ; 6241 d7a2
b2_loc_6243
        LDB    #$08                     ; 6243 c608
        STB    <tmpa0                   ; 6245 d7a0
        LDB    #$00                     ; 6247 c600
b2_loc_6249
        STB    >-$400,X                 ; 6249 e789fc00  속성은 타일보다 $400 아래에 있음
        STA    ,X+                      ; 624D a780
        DEC    <tmpa0                   ; 624F 0aa0
        BNE    b2_loc_6249              ; 6251 26f6
        LEAX   <-$28,X                  ; 6253 3088d8  8칸을 되돌아가 한 열 앞으로
        DEC    <tmpa2                   ; 6256 0aa2
        BNE    b2_loc_6243              ; 6258 26e9
        DEC    <tmpa3                   ; 625A 0aa3
        BNE    b2_loc_623D              ; 625C 26df
        LDU    #svc_color_block_tiles   ; 625E ce6c42  작은 블록용 타일 28 개, 차례로 꺼냄
        LDX    #K1_TILE_A+$34E          ; 6261 8e274e  블록 7개짜리 줄, 칩 1
        LDB    #$07                     ; 6264 c607
        STB    <tmpa2                   ; 6266 d7a2
        LDB    #$00                     ; 6268 c600
        BSR    svc_color_blocks         ; 626A 8d50
        LDX    #K2_TILE_A+$28E          ; 626C 8e468e  블록 3개, 칩 2
        LDB    #$03                     ; 626F c603
        STB    <tmpa2                   ; 6271 d7a2
        LDB    #$00                     ; 6273 c600
        BSR    svc_color_blocks         ; 6275 8d45
        LDX    #K1_TILE_A+$294          ; 6277 8e2694  블록 4개, 칩 1
        LDB    #$04                     ; 627A c604
        STB    <tmpa2                   ; 627C d7a2
        LDB    #$00                     ; 627E c600
        BSR    svc_color_blocks         ; 6280 8d3a
        LDX    #K2_TILE_A+$1CE          ; 6282 8e45ce  블록 6개, 칩 2
        LDB    #$06                     ; 6285 c606
        STB    <tmpa2                   ; 6287 d7a2
        LDB    #$00                     ; 6289 c600
        BSR    svc_color_blocks         ; 628B 8d2f
        LDX    #K1_TILE_A+$1DA          ; 628D 8e25da  블록 1개, 칩 1
        LDB    #$01                     ; 6290 c601
        STB    <tmpa2                   ; 6292 d7a2
        LDB    #$00                     ; 6294 c600
        BSR    svc_color_blocks         ; 6296 8d24
        LDX    #K2_TILE_A+$10E          ; 6298 8e450e  블록 6개, 칩 2
        LDB    #$06                     ; 629B c606
        STB    <tmpa2                   ; 629D d7a2
        LDB    #$00                     ; 629F c600
        BSR    svc_color_blocks         ; 62A1 8d19
        LDX    #K1_TILE_A+$11A          ; 62A3 8e251a  마지막 블록, 칩 1
        LDB    #$01                     ; 62A6 c601
        STB    <tmpa2                   ; 62A8 d7a2
        LDB    #$00                     ; 62AA c600
        INC    svc_step                 ; 62AC 7c1801  다 그림: 단계 2
        BRA    svc_color_blocks         ; 62AF 200b
b2_loc_62B1
        JSR    svc_next_on_starts       ; 62B1 bd607d  두 스타트 모두: 다음 화면
        LDA    svc_step                 ; 62B4 b61801
        LBEQ   svc_palette_normal       ; 62B7 10270128  나감: 칩 1을 팔레트 뱅크 1로 되돌림
        RTS                             ; 62BB 39

* 2 x 4칸 블록을 한 줄로 그린다. 입력: U = 타일 코드, X = 첫 칸, B = 속성, $10A2 = 블록 수.
svc_color_blocks
        LDA    ,U+                      ; 62BC a6c0  블록마다 타일 코드 하나
        STB    >-$400,X                 ; 62BE e789fc00  첫 줄 4칸의 속성
        STB    >-$420,X                 ; 62C2 e789fbe0
        STB    >-$440,X                 ; 62C6 e789fbc0
        STB    >-$460,X                 ; 62CA e789fba0
        STB    >-$3FF,X                 ; 62CE e789fc01  둘째 줄의 속성
        STB    >-$41F,X                 ; 62D2 e789fbe1
        STB    >-$43F,X                 ; 62D6 e789fbc1
        STB    >-$45F,X                 ; 62DA e789fba1
        STA    <-$20,X                  ; 62DE a788e0  타일 코드, 첫 줄
        STA    <-$40,X                  ; 62E1 a788c0
        STA    <-$60,X                  ; 62E4 a788a0
        STA    <<1,X                    ; 62E7 a701  둘째 줄
        STA    <-$1F,X                  ; 62E9 a788e1
        STA    <-$3F,X                  ; 62EC a788c1
        STA    <-$5F,X                  ; 62EF a788a1
        STA    ,X++                     ; 62F2 a781  다음 블록, 두 칸 앞
        DEC    <tmpa2                   ; 62F4 0aa2
        BNE    svc_color_blocks         ; 62F6 26c4
        RTS                             ; 62F8 39

* 화면 6: 모든 소리를 하나씩 240 프레임 동안 낸다. 스타트 1만 누르면 다음 소리로 건너뛴다.
svc_sound_test
        LDA    svc_step                 ; 62F9 b61801  단계 0: 그리기
        BNE    b2_loc_6319              ; 62FC 261b
        LDA    #$01                     ; 62FE 8601  첫 소리 번호
        STA    svc_tmp8                 ; 6300 b71808
        LDA    #$18                     ; 6303 8618  24 프레임 뒤에 시작
        STA    svc_tmp9                 ; 6305 b71809
        INC    svc_step                 ; 6308 7c1801
        CLRB                            ; 630B 5f
        JSR    svc_clear_screen         ; 630C bd63f5
        LDB    #$34                     ; 630F c634  문구 $34, "SOUND TEST / SOUND CODE"
        JSR    svc_print                ; 6311 bd6446
        LDB    #$36                     ; 6314 c636  문구 $36, 저작권 줄
        JMP    svc_print                ; 6316 7e6446
b2_loc_6319
        DECA                            ; 6319 4a  단계 1: 재생, 단계 2: 모두 재생함
        LBNE   b2_loc_637A              ; 631A 1026005c
        LDA    svc_start_now            ; 631E b61802
        CMPA   #$10                     ; 6321 8110  스타트 1 눌림, 스타트 2 떼어짐
        BNE    b2_loc_632C              ; 6323 2607
        LDA    svc_start_prev           ; 6325 b61803
        CMPA   #$18                     ; 6328 8118  전에는 둘 다 떼어져 있었음: 새로 누른 것
        BEQ    b2_loc_6331              ; 632A 2705
b2_loc_632C
        DEC    svc_tmp9                 ; 632C 7a1809  또는 시간이 다 됨
        BNE    b2_loc_636D              ; 632F 263c
b2_loc_6331
        CLRB                            ; 6331 5f  번호 0 = 코드 $00, 다음 소리 전의 무음
        JSR    svc_send_sound           ; 6332 bd68e0
        LDB    svc_tmp8                 ; 6335 f61808  그다음 새 소리
        JSR    svc_send_sound           ; 6338 bd68e0
        LDU    #svc_hex_tiles           ; 633B ce6394
        LDA    svc_tmp8                 ; 633E b61808  번호(코드가 아님)를 16진수로 표시
        LSRA                            ; 6341 44
        LSRA                            ; 6342 44
        LSRA                            ; 6343 44
        LSRA                            ; 6344 44
        LDA    A,U                      ; 6345 a6c6  상위 자리의 타일
        STA    K1_TILE_A+$16F           ; 6347 b7256f
        LDA    svc_tmp8                 ; 634A b61808
        ANDA   #$0F                     ; 634D 840f  하위 자리
        LDA    A,U                      ; 634F a6c6
        STA    K1_TILE_A+$14F           ; 6351 b7254f
        LDA    #$F0                     ; 6354 86f0  240프레임
        STA    svc_tmp9                 ; 6356 b71809
        INC    svc_tmp8                 ; 6359 7c1808  다음 소리
        LDU    #svc_sound_codes         ; 635C ce6901
        LDB    svc_tmp8                 ; 635F f61808
        LEAU   B,U                      ; 6362 33c5
        CMPU   #svc_sound_codes_end     ; 6364 11836945  표의 마지막 항목을 지났나?
        BNE    b2_loc_636D              ; 6368 2603
        INC    svc_step                 ; 636A 7c1801  예: 단계 2
b2_loc_636D
        JSR    svc_next_on_starts       ; 636D bd607d  두 스타트 모두: 화면을 나감
        LDA    svc_step                 ; 6370 b61801
        BEQ    b2_loc_6376              ; 6373 2701
        RTS                             ; 6375 39
b2_loc_6376
        CLRB                            ; 6376 5f  나감: 무음
        JMP    svc_send_sound           ; 6377 7e68e0
b2_loc_637A
        LDA    svc_start_now            ; 637A b61802  단계 2: 스타트 1이나 시간을 기다림
        CMPA   #$10                     ; 637D 8110
        BNE    b2_loc_6388              ; 637F 2607
        LDA    svc_start_prev           ; 6381 b61803  새로 누른 것만
        CMPA   #$18                     ; 6384 8118
        BEQ    b2_loc_638D              ; 6386 2705
b2_loc_6388
        DEC    svc_tmp9                 ; 6388 7a1809
        BNE    b2_loc_636D              ; 638B 26e0
b2_loc_638D
        CLRB                            ; 638D 5f  무음, 그다음 다음 화면
        JSR    svc_send_sound           ; 638E bd68e0
        JMP    svc_next_screen          ; 6391 7e6087

* 16진 숫자 0-F의 타일 코드
svc_hex_tiles
        FCB    $00,$01,$02,$03,$04,$05,$06,$07,$08,$09,$11,$12,$13,$14,$15,$16 ; 6394

* 화면 4: 2 x 2 타일 무늬 하나로 화면을 채운다(코드는 $6884 에 있음)
svc_pattern_screen
        LDA    svc_step                 ; 63A4 b61801
        LBNE   svc_next_on_starts       ; 63A7 1026fcd2  단계 1: 두 스타트를 기다림
        INC    svc_step                 ; 63AB 7c1801
        JMP    svc_draw_pattern         ; 63AE 7e6884  한 번 그린다

* 화면 7: 화면 1로 돌아감
svc_restart
        LDA    #$01                     ; 63B1 8601
        STA    svc_screen               ; 63B3 b71800
        RTS                             ; 63B6 39

* 화면 0: 서비스 모드용 16 색 팔레트 세 개, 그다음 화면 1
svc_init_palette
        LDU    #svc_palettes            ; 63B7 ce6c5e
        LDX    #PALETTE+$60             ; 63BA 8e0c60  첫 벌의 색 48-63
b2_loc_63BD
        LDB    #$10                     ; 63BD c610  색 16개
        STB    <tmpa2                   ; 63BF d7a2
b2_loc_63C1
        LDD    ,U++                     ; 63C1 ecc1  상위 바이트부터 저장되어 있음
        STB    ,X+                      ; 63C3 e780  하드웨어는 하위 바이트가 먼저
        STA    ,X+                      ; 63C5 a780
        DEC    <tmpa2                   ; 63C7 0aa2
        BNE    b2_loc_63C1              ; 63C9 26f6
        LEAX   <$20,X                   ; 63CB 308820  다음 16 색을 건너뜀
        CMPX   #$0D20                   ; 63CE 8c0d20  세 번
        BNE    b2_loc_63BD              ; 63D1 26ea
        BSR    svc_palette_normal       ; 63D3 8d0e
        LDA    <shadow_k2_ctrl6         ; 63D5 96fd
        ANDA   #$CF                     ; 63D7 84cf  칩 2: 팔레트 뱅크 2
        ORA    #$20                     ; 63D9 8a20
        STA    <shadow_k2_ctrl6         ; 63DB 97fd
        STA    >K2_CTRL6                ; 63DD b70066  칩에도 쓴다
        JMP    svc_next_screen          ; 63E0 7e6087  화면 1

* 칩 1을 팔레트 뱅크 1로
svc_palette_normal
        LDA    <shadow_k1_ctrl6         ; 63E3 96fc
        ANDA   #$CF                     ; 63E5 84cf
        ORA    #$10                     ; 63E7 8a10  b4-5 = 뱅크
        BRA    b2_loc_63EF              ; 63E9 2004

* 칩 1을 팔레트 뱅크 3로
svc_palette_color_test
        LDA    <shadow_k1_ctrl6         ; 63EB 96fc
        ORA    #$30                     ; 63ED 8a30
b2_loc_63EF
        STA    <shadow_k1_ctrl6         ; 63EF 97fc  사본도 맞춰 둔다
        STA    >K1_CTRL6                ; 63F1 b70006
        RTS                             ; 63F4 39

* 모든 타일 층을 빈 타일 $10 으로 채운다. 입력: B = 속성.
svc_clear_screen
        LDX    #K1_TILE_A               ; 63F5 8e2400  칩 1의 주 화면 층
        LDU    #K2_TILE_A               ; 63F8 ce4400  칩 2의 주 화면 층
        LDA    #$20                     ; 63FB 8620  32줄
        STA    <cmd_tmp1                ; 63FD 9771
b2_loc_63FF
        LDA    #$20                     ; 63FF 8620
        STA    <cmd_tmp                 ; 6401 9770
        LDA    #$10                     ; 6403 8610  빈 타일
b2_loc_6405
        STB    >-$400,X                 ; 6405 e789fc00  속성
        STB    >-$400,U                 ; 6409 e7c9fc00
        STA    ,X+                      ; 640D a780  타일
        STA    ,U+                      ; 640F a7c0
        DEC    <cmd_tmp                 ; 6411 0a70
        BNE    b2_loc_6405              ; 6413 26f0
        DEC    <cmd_tmp1                ; 6415 0a71
        BNE    b2_loc_63FF              ; 6417 26e6
        LDX    #K1_TILE_B               ; 6419 8e2c00  칩 1의 글자 열
        LDU    #k2_ram_4C00             ; 641C ce4c00  칩 2 뒤의 같은 자리: $4800-$4FFF 의 작업 RAM
        LDA    #$20                     ; 641F 8620
        STA    <cmd_tmp1                ; 6421 9771
b2_loc_6423
        LDA    #$05                     ; 6423 8605  32 열 중 5열만 쓰임
        STA    <cmd_tmp                 ; 6425 9770
        LDA    #$10                     ; 6427 8610
b2_loc_6429
        STB    >-$400,X                 ; 6429 e789fc00  위와 같이 속성과 타일
        STB    >-$400,U                 ; 642D e7c9fc00
        STA    ,X+                      ; 6431 a780
        STA    ,U+                      ; 6433 a7c0
        DEC    <cmd_tmp                 ; 6435 0a70
        BNE    b2_loc_6429              ; 6437 26f0
        LEAU   <$1B,U                   ; 6439 33c81b  나머지 27 열은 건너뜀
        LEAX   <$1B,X                   ; 643C 30881b
        DEC    <cmd_tmp1                ; 643F 0a71
        BNE    b2_loc_6423              ; 6441 26e0
        CLR    <clear_busy              ; 6443 0f6e  화면이 지워졌음을 메인 루프에 알림
        RTS                             ; 6445 39

* 문구를 출력한다. 입력: B = 문구 번호. +$80 = 빈칸으로 지움, +$40 = 느린 출력을 위해 주소만 저장(여기서는 요청하는 곳 없음).
* 문구: 화면 주소, 그다음 문자(ASCII, 타일 = 코드 - $30, "@" = 빈칸). $2F = 새 주소가 이어짐, $3F = 끝, 0은 건너뜀.
svc_print
        LSLB                            ; 6446 58
        BCS    b2_loc_646F              ; 6447 2526  번호의 b7: 지우기
        BMI    b2_loc_6492              ; 6449 2b47  b6: 느린 문구
        ANDB   #$7F                     ; 644B c47f
        LDX    #svc_text_table          ; 644D 8e64a4
        LDU    B,X                      ; 6450 ee85
        LDA    <text_attr               ; 6452 9664  속성은 $1064 에서
b2_loc_6454
        LDX    ,U++                     ; 6454 aec1  화면 주소
b2_loc_6456
        LDB    ,U+                      ; 6456 e6c0
        BEQ    b2_loc_646D              ; 6458 2713
        CMPB   #$3F                     ; 645A c13f  끝
        BEQ    b2_loc_6491              ; 645C 2733
        CMPB   #$2F                     ; 645E c12f  새 주소
        BEQ    b2_loc_6454              ; 6460 27f2
        SUBB   #$30                     ; 6462 c030  ASCII를 타일로
        STA    >-$400,X                 ; 6464 a789fc00
        STB    ,X                       ; 6468 e784
        LEAX   <-$20,X                  ; 646A 3088e0  다음 문자: 32 칸 뒤로
b2_loc_646D
        BRA    b2_loc_6456              ; 646D 20e7
b2_loc_646F
        LDX    #svc_text_table          ; 646F 8e64a4  지우기: 문구를 똑같이 훑음
        LDU    B,X                      ; 6472 ee85
        LDA    <text_attr               ; 6474 9664
b2_loc_6476
        LDX    ,U++                     ; 6476 aec1  화면 주소
b2_loc_6478
        LDB    ,U+                      ; 6478 e6c0
        BEQ    b2_loc_648F              ; 647A 2713
        CMPB   #$3F                     ; 647C c13f  끝
        BEQ    b2_loc_6491              ; 647E 2711
        CMPB   #$2F                     ; 6480 c12f  새 주소
        BEQ    b2_loc_6476              ; 6482 27f2
        LDB    #$10                     ; 6484 c610  항상 빈 타일
        STA    >-$400,X                 ; 6486 a789fc00
        STB    ,X                       ; 648A e784
        LEAX   <-$20,X                  ; 648C 3088e0
b2_loc_648F
        BRA    b2_loc_6478              ; 648F 20e7
b2_loc_6491
        RTS                             ; 6491 39
b2_loc_6492
        LDA    #$01                     ; 6492 8601  쓰이지 않음, 실행된 적 없음: b6이 켜진 문구 번호가 없음
        STA    <slow_text_flag          ; 6494 976d
        LDX    #svc_text_table          ; 6496 8e64a4
        ANDB   #$7F                     ; 6499 c47f
        LDU    B,X                      ; 649B ee85
        LDX    ,U++                     ; 649D aec1  주소와 문자를 따로 보관
        STX    <slow_text_pos           ; 649F 9f6a
        STU    <slow_text_ptr           ; 64A1 df68
        RTS                             ; 64A3 39
