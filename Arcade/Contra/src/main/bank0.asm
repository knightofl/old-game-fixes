* bank0 - 시작 주소 $6000, 뱅크 0
* 하드웨어 나눗셈기를 쓰는 루틴과 스프라이트 목록 순서표.

* 물체 기록으로 두 칩의 스프라이트 목록을 표시 중이 아닌 버퍼에 만든다.
* 칩 1: $1AD0 의 기록 26 개와 $1650 의 36 개. 칩 2: sprite_list_chip2 참조. $18 바이트짜리 기록 부분마다 하드웨어 스프라이트(5바이트) 하나.
sprite_list_build
        BSR    sprite_list_chip2        ; 6000 8d24  칩 2 먼저
        LDU    #K1_SPRITES0             ; 6002 ce3000
        LDA    <shadow_ctrl3            ; 6005 96f1  b3 = 지금 표시 중인 버퍼
        ANDA   #$08                     ; 6007 8408
        BNE    b0_loc_600E              ; 6009 2603  1: 버퍼 1 표시 중, 버퍼 0을 채운다
        LDU    #K1_SPRITES1             ; 600B ce3800
b0_loc_600E
        JSR    sprites_1AE0             ; 600E bd60b5  적 기록 26 개
        JSR    sprites_1660             ; 6011 bd60ae  3부분짜리 물체 10 개 + 부분 6개 더

* 이전 프레임에서 남은 스프라이트를 숨긴다: 목록 끝(U) 뒤의 항목 17 개
sprite_list_hide_rest
        LDA    #$11                     ; 6014 8611  항목 17개
        STA    <tmp54                   ; 6016 9754
        LDD    #$F008                   ; 6018 ccf008  y = $F0 (화면 밖), 크기 코드 4 (32x32), x 상위 0
b0_loc_601B
        STA    <<2,U                    ; 601B a742  스프라이트 y
        STB    <<4,U                    ; 601D e744  스프라이트 플래그
        LEAU   <<5,U                    ; 601F 3345  다음 스프라이트, 5바이트
        DEC    <tmp54                   ; 6021 0a54
        BNE    b0_loc_601B              ; 6023 26f6
        RTS                             ; 6025 39

* 칩 2의 스프라이트 목록: $1D40 의 기록 6개, $19B0 의 12 개, $15F0 의 4개, 이어서 플레이어들과 $1380 의 기록 26 개(플레이어 탄과 8개 더)를
* 스테이지 종류 5에서는 플레이어 종류에 따른 순서로 넣는다. MAME 드라이버에서는 뒤 항목이 앞 항목을 덮는다.
sprite_list_chip2
        LDU    #K2_SPRITES0             ; 6026 ce5000
        LDA    <shadow_ctrl3            ; 6029 96f1  b3 = 지금 표시 중인 버퍼
        ANDA   #$08                     ; 602B 8408
        BNE    b0_loc_6032              ; 602D 2603  다른 쪽을 채운다
        LDU    #K2_SPRITES1             ; 602F ce5800
b0_loc_6032
        BSR    sprites_1D50             ; 6032 8d5c  기록 6개
        BSR    sprites_19C0             ; 6034 8d45  기록 12개
        BSR    sprites_1600             ; 6036 8d4a  기록 4개
        CLRA                            ; 6038 4f  A = 0: 보통 순서
        LDB    <stage_type              ; 6039 d6d4
        CMPB   #$05                     ; 603B c105
        BNE    b0_loc_6051              ; 603D 2612  스테이지 종류 5만 순서를 바꾼다
        LDB    p1_state                 ; 603F f61201  플레이어 1의 물체 종류
        CMPB   #$02                     ; 6042 c102
        BNE    b0_loc_6048              ; 6044 2602
        ORA    #$04                     ; 6046 8a04  표 오프셋 + 4
b0_loc_6048
        LDB    p2_state                 ; 6048 f612c1  플레이어 2의 물체 종류
        CMPB   #$02                     ; 604B c102
        BNE    b0_loc_6051              ; 604D 2602
        ORA    #$02                     ; 604F 8a02  표 오프셋 + 2
b0_loc_6051
        LDY    #sprite_order_table      ; 6051 108e6059
        JSR    [A,Y]                    ; 6055 adb6  고른 순서로 플레이어와 탄을 그린다
        BRA    sprite_list_hide_rest    ; 6057 20bb  목록의 나머지를 비운다

* 인덱스: b1 플레이어 2가 종류 2, b2 플레이어 1이 종류 2 (스테이지 종류 5만)
sprite_order_table
        FDB    order_shots_p1_p2        ; 6059  없음: 탄, 플레이어 1, 플레이어 2
        FDB    order_p2_shots_p1        ; 605B  플레이어 2을 먼저 그린다
        FDB    order_p1_shots_p2        ; 605D  플레이어 1을 먼저 그린다
        FDB    order_p1_p2_shots        ; 605F  둘 다: 플레이어 먼저, 탄은 마지막

* 순서: 탄, 플레이어 1, 플레이어 2
order_shots_p1_p2
        BSR    sprites_1390             ; 6061 8d26
        BRA    sprites_both_players     ; 6063 2012  플레이어 1과 플레이어 2

* 순서: 플레이어 2, 탄, 플레이어 1
order_p2_shots_p1
        BSR    sprites_player2          ; 6065 8d42  플레이어 2
        BSR    sprites_1390             ; 6067 8d20  탄
        BSR    sprites_player1          ; 6069 8d2c  플레이어 1
        RTS                             ; 606B 39

* 순서: 플레이어 1, 탄, 플레이어 2
order_p1_shots_p2
        BSR    sprites_player1          ; 606C 8d29  플레이어 1
        BSR    sprites_1390             ; 606E 8d19  탄
        BSR    sprites_player2          ; 6070 8d37  플레이어 2
        RTS                             ; 6072 39

* 순서: 플레이어 1, 플레이어 2, 탄
order_p1_p2_shots
        BSR    sprites_both_players     ; 6073 8d02
        BRA    sprites_1390             ; 6075 2012  탄은 마지막

* 플레이어 1, 이어서 플레이어 2
sprites_both_players
        BSR    sprites_player1          ; 6077 8d1e
        BRA    sprites_player2          ; 6079 202e

* X = $19C0 의 기록 12 개(스테이지 적의 앞부분)
sprites_19C0
        LDX    #enemies                 ; 607B 8e19c0
        LDA    #$0C                     ; 607E 860c  기록 12개
        BRA    sprites_run              ; 6080 201a

* X = $1600의 기록 4개
sprites_1600
        LDX    #enemy_shots_last4       ; 6082 8e1600
        LDA    #$04                     ; 6085 8604  기록 4개
        BRA    sprites_run              ; 6087 2013

* X = $1390 의 기록 26 개: 플레이어 탄 18 개와 그 뒤의 기록 8개
sprites_1390
        LDX    #p1_shots                ; 6089 8e1390
        LDA    #$1A                     ; 608C 861a  기록 26개
        BRA    sprites_run              ; 608E 200c

* X = $1D50의 기록 6개
sprites_1D50
        LDX    #boss_mid                ; 6090 8e1d50
        LDA    #$06                     ; 6093 8606  기록 6개
        BRA    sprites_run              ; 6095 2005

* 플레이어 1의 부분 8개
sprites_player1
        LDX    #p1_rec                  ; 6097 8e1210
b0_loc_609A
        LDA    #$08                     ; 609A 8608  플레이어당 8부분

* X부터 기록 A개를 목록에 더한다. 입력: X = 첫 기록의 가운데, A = 개수, U = 목록. 출력: U = 마지막 스프라이트 뒤
sprites_run
        STA    <tmp54                   ; 609C 9754
b0_loc_609E
        JSR    sprite_add               ; 609E bd60bc  비활성 기록이면 아무것도 더하지 않는다
        LEAX   <$18,X                   ; 60A1 308818  기록과 부분의 간격은 $18 바이트
        DEC    <tmp54                   ; 60A4 0a54
        BNE    b0_loc_609E              ; 60A6 26f6
        RTS                             ; 60A8 39

* 플레이어 2의 부분 8개
sprites_player2
        LDX    #p2_rec                  ; 60A9 8e12d0
        BRA    b0_loc_609A              ; 60AC 20ec

* X = $1660 부터 36 부분: 3부분짜리 기록 10 개와 그 뒤의 6부분
sprites_1660
        LDX    #soldiers                ; 60AE 8e1660
        LDA    #$24                     ; 60B1 8624  36 부분
        BRA    sprites_run              ; 60B3 20e7

* X = $1AE0 의 기록 26 개($1D3F 까지의 나머지 적)
sprites_1AE0
        LDX    #enemies_chip1           ; 60B5 8e1ae0
        LDA    #$1A                     ; 60B8 861a  기록 26개
        BRA    sprites_run              ; 60BA 20e0

* 기록 부분 하나가 활성이면 스프라이트 목록에 복사한다. 기록: -$10 상태 바이트, -8 스프라이트 코드, -7 색 / 하위 타일, -$0C x, -$0A y, +3 플래그
sprite_add
        LDB    <<-$10,X                 ; 60BC e610  상태 바이트
        BPL    b0_loc_60CE              ; 60BE 2a0e  b7 = 0: 스프라이트 없음
        LDD    <<-8,X                   ; 60C0 ec18  스프라이트 바이트 0과 1: 코드, 색 + 하위 타일 + 코드 상위
        STD    ,U++                     ; 60C2 edc1
        LDB    <<-$0A,X                 ; 60C4 e616  y는 스프라이트 바이트 2로
        LDA    <<-$0C,X                 ; 60C6 a614  x는 스프라이트 바이트 3으로
        STD    ,U++                     ; 60C8 edc1
        LDA    <<3,X                    ; 60CA a603  스프라이트 바이트 4: 반전, 크기, x 상위
        STA    ,U+                      ; 60CC a7c0
b0_loc_60CE
        RTS                             ; 60CE 39

* 007452 로 하는 부호 없는 나눗셈. 입력: D = 제수, div_word = 피제수. 출력: div_word = 몫, D = 나머지. $899C 를 거쳐 호출된다
* 바이트마다 그 앞에 $3F 를 $000E 에 쓴다: 이 칩은 뱅크 레지스터 3이 $3F 인 동안에만 연산 레지스터를 열고, 이 기판에서는 $0008-$000F 에 쓸 때마다 그 레지스터도 바뀐다. 오프셋 6에 다른 기능은 없다.
* 그래서 다음 바이트 전과 결과를 읽기 전에 $3F 를 다시 써야 한다(furrtek의 칩 분석과 회로도, references/schematic_facts.md). MAME에서는 필요 없다
* MUL 여섯 개는 대기 시간이다: 칩은 마지막 쓰기 뒤 18 클록이 필요하다
divide_word
        STB    <div_tmp                 ; 60CF d761  하위 바이트 보존
        LDB    #$3F                     ; 60D1 c63f  연산 레지스터를 연다, 위 참조
        STB    >$000E                   ; 60D3 f7000e
        STA    >MATH_DIVISOR_HI         ; 60D6 b7000a  제수 상위
        LDB    #$3F                     ; 60D9 c63f
        STB    >$000E                   ; 60DB f7000e
        LDB    <div_tmp                 ; 60DE d661  다시 하위 바이트
        STB    >MATH_DIVISOR_LO         ; 60E0 f7000b  제수 하위
        LDA    #$3F                     ; 60E3 863f
        STA    >$000E                   ; 60E5 b7000e
        LDA    <div_word                ; 60E8 9662  피제수 상위 바이트(MAME 오프셋 C, D)
        STA    >MATH_DIVIDEND_HI        ; 60EA b7000c
        LDA    #$3F                     ; 60ED 863f
        STA    >$000E                   ; 60EF b7000e
        LDA    <div_word_lo             ; 60F2 9663  피제수 하위 바이트
        STA    >MATH_DIVIDEND_LO        ; 60F4 b7000d  이 쓰기로 나눗셈 시작
        LDA    #$3F                     ; 60F7 863f
        STA    >$000E                   ; 60F9 b7000e
        MUL                             ; 60FC 3d  MUL 여섯 개는 결과가 나올 때까지의 지연일 뿐(각 11 사이클)
        MUL                             ; 60FD 3d
        MUL                             ; 60FE 3d
        MUL                             ; 60FF 3d
        MUL                             ; 6100 3d
        MUL                             ; 6101 3d  지연 끝
        LDA    >MATH_DIVIDEND_LO        ; 6102 b6000d  몫 상위
        LDB    >MATH_DIVIDEND_HI        ; 6105 f6000c  몫 하위
        STD    <div_word                ; 6108 dd62  결과는 메모리에
        LDA    >MATH_DIVISOR_LO         ; 610A b6000b  나머지 상위
        LDB    >MATH_DIVISOR_HI         ; 610D f6000a  나머지 하위
        RTS                             ; 6110 39
