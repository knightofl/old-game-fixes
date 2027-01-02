* bank6_input_player - 시작 주소 $6000, 뱅크 6
* 조이스틱과 동전 입력, 플레이어 몸 애니메이션 선택.

* 뱅크 6: 고정 ROM이 LDA #$06 / STA IO_BANKSWITCH 뒤에 호출하는 코드.
* 여기의 모든 물체 기록의 좌표: -$0C(속도 -2)는 칩의 y = 모니터의 가로, 클수록 왼쪽.
* -$0A(속도 0)는 칩의 x = 모니터의 세로, 클수록 아래. 둘 다 8.8 고정소수점이고 x의 비트 8은 +3의 비트 0이다.
* 플레이어 기록: -$0F 상태(0 땅, 1 공중, 2 엎드림, 3 물속, 4 잠수, $FF 죽는 중), -$0D 플레이어 번호, +5 무기(b0-b4 종류, b6, b7 주위를 도는 스프라이트), +$0A 도는 스프라이트의 워드 타이머,
* +$15 원하는 조준(0-7), +$17 남은 회전 단계, +$18 현재 조준(0-31), +$19 회전 단계 폭, +$1A 이전 조준(0-7), +$1D 발사함, +$21 화면 아래쪽에 있음, +$2F 발밑의 타일,
* +$30/+$31 과 +$32, +$42, +$44 마지막 빔의 시작점, 수명, 속도, +$35 깜박이는 중, +$36 깜박임 타이머, +$37 스테이지 끝에서 걷는 동작의 상태.
* ----
* IO_SYSTEM (코인, 서비스, 스타트)을 읽어 최근 네 번의 표본을 보관하고 코인과 크레디트를 처리한다. 인터럽트마다.
input_system
        LDA    <sys_input_prev2         ; 6000 9636  표본을 한 칸씩 민다: 1037 이 가장 오래됨
        STA    <sys_input_prev3         ; 6002 9737
        LDA    <sys_input_prev          ; 6004 9632
        STA    <sys_input_prev2         ; 6006 9736
        LDA    <sys_input               ; 6008 962e  지난 프레임의 값
        STA    <sys_input_prev          ; 600A 9732
        LDA    >IO_SYSTEM               ; 600C b60010
        COMA                            ; 600F 43  입력은 0이 활성
        STA    <sys_input               ; 6010 972e
        BSR    coin_update              ; 6012 8d01  코인 카운터, 코인, 크레디트
        RTS                             ; 6014 39

* 두 코인 카운터를 움직이고, 새 코인을 찾고, 크레디트를 더한다.
coin_update
        LDX    #coin1_pulses            ; 6015 8e101c  코인 투입구 1
        LDU    #coin1_lamp              ; 6018 ce103d
        BSR    coin_counter_pulse       ; 601B 8d30  U의 램프 플래그를 정한다
        LDB    <shadow_coin             ; 601D d6f3
        TST    ,U                       ; 601F 6dc4  카운터 1의 램프 플래그가 출력 포트의 b0을 결정
        BEQ    b6_loc_6027              ; 6021 2704
        ORB    #$01                     ; 6023 ca01  카운터 1 켬
        BRA    b6_loc_6029              ; 6025 2002
b6_loc_6027
        ANDB   #$FE                     ; 6027 c4fe  카운터 1 끔
b6_loc_6029
        STB    <shadow_coin             ; 6029 d7f3
        STB    >IO_COIN_COUNTER         ; 602B f70018  포트에 쓰고 사본을 보관
        LEAX   <<5,X                    ; 602E 3005  코인 슬롯 2 기록($1021)
        LDU    #coin2_lamp              ; 6030 ce103f  카운터 2의 플래그
        BSR    coin_counter_pulse       ; 6033 8d18
        LDB    <shadow_coin             ; 6035 d6f3
        TST    ,U                       ; 6037 6dc4  카운터 2도 똑같이
        BEQ    b6_loc_603F              ; 6039 2704
        ORB    #$02                     ; 603B ca02
        BRA    b6_loc_6041              ; 603D 2002
b6_loc_603F
        ANDB   #$FD                     ; 603F c4fd
b6_loc_6041
        STB    <shadow_coin             ; 6041 d7f3
        STB    >IO_COIN_COUNTER         ; 6043 f70018
        BSR    coin_detect              ; 6046 8d22
        STB    <coin_edges              ; 6048 d7f5  이번 프레임에 감지한 코인
        BSR    coin_to_credit           ; 604A 8d33  크레디트로 바꾼다
        RTS                             ; 604C 39

* 기계식 코인 카운터 하나: 펄스마다 30 프레임 켜짐, 30 프레임 꺼짐.
* 입력: X = 코인 슬롯 기록, U = 켜짐/꺼짐 플래그.
coin_counter_pulse
        CLRA                            ; 604D 4f
        LDB    <<2,X                    ; 604E e602  펄스 진행 중: 줄여 센다
        BEQ    b6_loc_605C              ; 6050 270a
        DECB                            ; 6052 5a
        STB    <<2,X                    ; 6053 e702
        CMPB   #$1E                     ; 6055 c11e  30 프레임 남음: 뒤쪽 절반
        BNE    b6_loc_6069              ; 6057 2610
        STA    ,U                       ; 6059 a7c4  꺼짐 (A = 0)
        RTS                             ; 605B 39
b6_loc_605C
        LDB    ,X                       ; 605C e684  더 줄 펄스
        BEQ    b6_loc_6069              ; 605E 2709
        DEC    ,X                       ; 6060 6a84
        INCA                            ; 6062 4c  A = 1
        STA    ,U                       ; 6063 a7c4
        LDB    #$3C                     ; 6065 c63c  펄스 전체에 60 프레임
        STB    <<2,X                    ; 6067 e702
b6_loc_6069
        RTS                             ; 6069 39

* 채터링 제거: 두 프레임 닫혀 있다가 두 프레임 열려 있으면 코인으로 친다.
* 출력: B = b0 코인 1, b1 코인 2, b2 서비스. 이번 프레임에 새로 들어온 것.
coin_detect
        LDB    <sys_input               ; 606A d62e
        ORB    <sys_input_prev          ; 606C da32
        COMB                            ; 606E 53  B = 지금과 한 프레임 전에 열림
        ANDB   <sys_input_prev2         ; 606F d436  ... 두 프레임 전과 세 프레임 전에는 닫힘
        ANDB   <sys_input_prev3         ; 6071 d437
        ANDB   #$07                     ; 6073 c407  코인 1, 코인 2, 서비스만
        BEQ    b6_loc_60B5              ; 6075 273e
        PSHS   B                        ; 6077 3404
        TST    <game_running            ; 6079 0d17  쓰이지 않음: 검사가 효과 없음, 어느 쪽이든 같은 곳으로 간다
        BNE    b6_loc_607D              ; 607B 2600
b6_loc_607D
        PULS   B,PC                     ; 607D 3584

* coin_edges 의 코인을 슬롯에 더한다. 서비스 스위치는 바로 크레디트를 준다.
coin_to_credit
        LDB    <coin_edges              ; 607F d6f5
        BITB   #$01                     ; 6081 c501  코인 투입구 1
        BEQ    b6_loc_608A              ; 6083 2705
        LDX    #coin1_pulses            ; 6085 8e101c
        BSR    coin_accept              ; 6088 8d2c
b6_loc_608A
        LDB    <coin_edges              ; 608A d6f5
        BITB   #$02                     ; 608C c502  코인 투입구 2
        BEQ    b6_loc_6095              ; 608E 2705
        LDX    #coin2_pulses            ; 6090 8e1021
        BSR    coin_accept              ; 6093 8d21
b6_loc_6095
        LDB    <coin_edges              ; 6095 d6f5
        BITB   #$04                     ; 6097 c504  서비스 코인
        BEQ    b6_loc_60B5              ; 6099 271a
        LDA    #$01                     ; 609B 8601  어트랙트 모드에 알림
        STA    <credit_event            ; 609D 97f7
        LDA    <main_mode               ; 609F 9601  게임 중에는 어트랙트 상태를 그대로 둔다
        CMPA   #$02                     ; 60A1 8102
        BEQ    b6_loc_60AF              ; 60A3 270a
        LDA    #$01                     ; 60A5 8601  어트랙트 단계 1 = 크레디트가 있는 타이틀
        CMPA   <attract_step            ; 60A7 9103
        BEQ    b6_loc_60AF              ; 60A9 2704
        STA    <attract_step            ; 60AB 9703
        CLR    <sub_step                ; 60AD 0f07  그 단계를 다시 시작
b6_loc_60AF
        INC    <credits                 ; 60AF 0c1a  크레디트 하나 더, 255 에서 멈춤
        BNE    b6_loc_60B5              ; 60B1 2602
        DEC    <credits                 ; 60B3 0a1a  넘친 것을 되돌림
b6_loc_60B5
        RTS                             ; 60B5 39

* 슬롯의 코인 하나. 입력: X = 코인 슬롯 기록. 코인이 충분히 들어오면 크레디트를 더한다.
coin_accept
        INC    ,X                       ; 60B6 6c84  기계식 카운터에 펄스 하나 더
        INC    <<1,X                    ; 60B8 6c01  아직 크레디트가 안 된 코인
        LDA    <<1,X                    ; 60BA a601
        CMPA   <<3,X                    ; 60BC a103  크레디트가 될 만큼의 코인
        BNE    b6_loc_60B5              ; 60BE 26f5
        LDA    #$01                     ; 60C0 8601
        STA    <credit_event            ; 60C2 97f7  어트랙트 모드에 알림
        LDA    <<4,X                    ; 60C4 a604  그만큼의 코인에 주는 크레디트
        ADDA   <credits                 ; 60C6 9b1a
        BCS    b6_loc_60CC              ; 60C8 2502  255 초과: 더하지 않음
        STA    <credits                 ; 60CA 971a
b6_loc_60CC
        CLR    <<1,X                    ; 60CC 6f01  다시 세기 시작
        RTS                             ; 60CE 39

* 두 조이스틱을 읽고 지난 프레임의 값을 보관한다. 인터럽트마다.
input_players
        LDA    <p1_input                ; 60CF 962f  지난 프레임의 값
        STA    <p1_input_prev           ; 60D1 9733
        LDA    <p2_input                ; 60D3 9630
        STA    <p2_input_prev           ; 60D5 9734
        LDA    >IO_P1                   ; 60D7 b60011
        COMA                            ; 60DA 43  입력은 0이 활성
        LDB    >IO_P2                   ; 60DB f60012
        COMB                            ; 60DE 53
        ANDA   #$3F                     ; 60DF 843f  방향 4개와 버튼 2개
        ANDB   #$3F                     ; 60E1 c43f
        STD    <p1_input                ; 60E3 dd2f  플레이어 1은 A, 플레이어 2는 B
        RTS                             ; 60E5 39

* 두 플레이어 처리 뒤 매 프레임($8B1C 에서): 화면의 자동 이동과 방 전환 타이머.
* $3B42 / $3B44 = 다음 프레임의 둘째 칩 스크롤 x / y(8.8), $10D0 / $10D2 는 첫째 칩의 같은 값.
scroll_auto
        LDA    <stage                   ; 60E6 96c6
        CMPA   #$03                     ; 60E8 8103  스테이지 3만: 둘째 칩의 층이 스스로 움직인다
        BNE    b6_loc_60F5              ; 60EA 2609
        LDD    #$FF00                   ; 60EC ccff00  x로 프레임당 -1 픽셀
        ADDD   bg_scroll_x_want         ; 60EF f33b42
        STD    bg_scroll_x_want         ; 60F2 fd3b42
b6_loc_60F5
        LDA    <auto_scroll             ; 60F5 96e5  프레임당 픽셀 수, 0 = 플레이어가 화면을 움직임
        BEQ    room_change_timer        ; 60F7 271b
        LDB    <stage_type              ; 60F9 d6d4
        CMPB   #$01                     ; 60FB c101  스테이지 유형 1은 x로, 나머지는 y로 스크롤
        BNE    b6_loc_6105              ; 60FD 2606
        ADDA   <scroll_x_want           ; 60FF 9bd0  첫째 칩만
        STA    <scroll_x_want           ; 6101 97d0
        BRA    room_change_timer        ; 6103 200f
b6_loc_6105
        ADDA   <scroll_y_want           ; 6105 9bd2  y, 첫째 칩
        STA    <scroll_y_want           ; 6107 97d2
        LDA    <auto_scroll             ; 6109 96e5
        CLRB                            ; 610B 5f  둘째 칩은 속도의 절반
        ASRA                            ; 610C 47
        RORB                            ; 610D 56
        ADDD   bg_scroll_y_want         ; 610E f33b44
        STD    bg_scroll_y_want         ; 6111 fd3b44

* 방 전환: $5B05 = 플레이어가 나간 출구의 방향(0 = 없음), $5B07 = 남은 프레임, $5B08 = 전환 뒤의 맵 방향(0-3).
room_change_timer
        LDA    room_move_timer          ; 6114 b65b07  방 전환 진행 중: 줄여 센다
        BNE    b6_loc_6124              ; 6117 260b
        LDA    room_exit_dir            ; 6119 b65b05  플레이어가 출구로 들어감: 24 프레임부터 시작
        BEQ    b6_loc_6123              ; 611C 2705
        LDA    #$18                     ; 611E 8618  다음 방이 보일 때까지 24 프레임
        STA    room_move_timer          ; 6120 b75b07
b6_loc_6123
        RTS                             ; 6123 39
b6_loc_6124
        DEC    room_move_timer          ; 6124 7a5b07
        BNE    b6_loc_6133              ; 6127 260a
        INC    <maze_walk               ; 6129 0ce0  시간이 다 됨: 스크롤 코드($C262)에 새 방을 요청
        LDA    room_exit_heading        ; 612B b65b08  새 맵 방향
        STA    <maze_dir                ; 612E 97e1
        CLR    room_exit_dir            ; 6130 7f5b05  끝
b6_loc_6133
        RTS                             ; 6133 39

* 총을 새 방향으로 돌린다. 입력: X = 플레이어, +$15 = 원하는 조준(0-7), +$1A = 이전 조준(0-7).
* 이웃한 방향에는 단계로 도달한다: +$17 = +$19 씩 3단계(8프레임마다 하나, $8B59). 그 밖에는 조준이 바로 건너뛴다.
* 조준 +$18: 0-31, 0 = 왼쪽, 8 = 아래, 16 = 오른쪽, 24 = 위.
plr_aim_turn
        LDB    #$01                     ; 6134 c601  단계 폭 +1
        LDA    <$15,X                   ; 6136 a68815  이전 방향이 원하는 방향보다 하나 작음: 각도가 단계로 커짐
        DECA                            ; 6139 4a
        ANDA   #$07                     ; 613A 8407  8방향, 끝에서 처음으로 돌아감
        CMPA   <$1A,X                   ; 613C a1881a
        BEQ    b6_loc_614E              ; 613F 270d
        LDA    <$15,X                   ; 6141 a68815  하나 큼: 각도가 단계로 작아짐
        INCA                            ; 6144 4c
        ANDA   #$07                     ; 6145 8407
        CMPA   <$1A,X                   ; 6147 a1881a
        BNE    plr_aim_set              ; 614A 2618  둘 이상 떨어짐: 건너뜀
        LDB    #$FF                     ; 614C c6ff  단계 폭 -1
b6_loc_614E
        STB    <$19,X                   ; 614E e78819
        LDA    #$03                     ; 6151 8603  첫 단계 뒤에 세 단계 더
        STA    <$17,X                   ; 6153 a78817
        LDA    <$1A,X                   ; 6156 a6881a  이전 방향을 ...
        LSLA                            ; 6159 48  ... 원의 32분의 1 단위로
        LSLA                            ; 615A 48
        ADDA   <$19,X                   ; 615B ab8819  첫 단계는 즉시
        ANDA   #$1F                     ; 615E 841f
        STA    <$18,X                   ; 6160 a78818
        RTS                             ; 6163 39

* 조준을 원하는 방향으로 바로 맞춘다. 입력: X = 플레이어.
plr_aim_set
        CLR    <$17,X                   ; 6164 6f8817  회전 중 아님
        LDA    <$15,X                   ; 6167 a68815
        LSLA                            ; 616A 48  8방향을 원의 32분의 1 단위로
        LSLA                            ; 616B 48
        ANDA   #$1F                     ; 616C 841f
        STA    <$18,X                   ; 616E a78818
        RTS                             ; 6171 39

* 플래그 +$21 = 플레이어가 화면 아래쪽에 있음. 입력: X = 플레이어.
plr_check_low
        LDA    <<-$0A,X                 ; 6172 a616
        CMPA   #$AF                     ; 6174 81af  x가 $AF 보다 큼 = 바닥 근처
        BLS    b6_loc_617E              ; 6176 2306
        LDA    #$01                     ; 6178 8601
        STA    <$21,X                   ; 617A a78821
        RTS                             ; 617D 39
b6_loc_617E
        LDA    <$2F,X                   ; 617E a6882f  발밑의 타일. 종류 6은 플래그를 직접 켠다($9051)
        CMPA   #$06                     ; 6181 8106
        BEQ    b6_loc_6188              ; 6183 2703
        CLR    <$21,X                   ; 6185 6f8821
b6_loc_6188
        RTS                             ; 6188 39

* 빔 무기(종류 2): 바로 앞 슬롯의 조각을 복사해 다음 조각을 만든다.
* 입력: X = 플레이어, U = 빈 탄 슬롯(바로 앞 슬롯에 이전 조각이 있음).
shot_beam_copy
        LDA    #$80                     ; 6189 8680  스테이지 유형 5: 활성이지만 "맞힐 수 있음" 비트는 없음
        LDB    <stage_type              ; 618B d6d4
        CMPB   #$05                     ; 618D c105
        BEQ    b6_loc_6193              ; 618F 2702
        LDA    #$C0                     ; 6191 86c0  활성이고 맞힐 수 있음
b6_loc_6193
        STA    <<-$10,U                 ; 6193 a750
        LDA    <-$27,U                  ; 6195 a6c8d9  주인(앞 슬롯의 -$0F)
        STA    <<-$0F,U                 ; 6198 a751
        LDA    <$32,X                   ; 619A a68832  수명(프레임)
        STA    <<-$0E,U                 ; 619D a752
        LDA    <-$25,U                  ; 619F a6c8db  앞 슬롯의 -$0D
        STA    <<-$0D,U                 ; 61A2 a753
        LDA    #$02                     ; 61A4 8602  종류 2 = 빔
        STA    <<7,U                    ; 61A6 a747
        LDA    <-$1B,U                  ; 61A8 a6c8e5  앞 슬롯의 그림 방향
        STA    <<-3,U                   ; 61AB a75d
        LDA    <$30,X                   ; 61AD a68830  첫 조각의 시작점, y
        STA    <<-$0C,U                 ; 61B0 a754
        LDA    <$31,X                   ; 61B2 a68831  x
        STA    <<-$0A,U                 ; 61B5 a756
        LDD    <$42,X                   ; 61B7 ec8842  첫 조각의 속도, y
        STD    <<-2,U                   ; 61BA ed5e
        LDD    <$44,X                   ; 61BC ec8844  x
        STD    ,U                       ; 61BF edc4
        RTS                             ; 61C1 39

* 나선 탄(무기 비트 4): 중심은 탄 속도의 절반으로 움직이고, 탄은 그 둘레를 한 바퀴 16 단계로 돈다.
* 입력: X = 탄, tmp54 = 탄 번호(0-17). +2 = 각도.
shot_spiral_move
        LDU    #K2_SPRITES1+$310        ; 61C2 ce5b10  중심, 탄마다 4바이트
        LDA    <tmp54                   ; 61C5 9654
        LSLA                            ; 61C7 48
        LSLA                            ; 61C8 48
        LEAU   A,U                      ; 61C9 33c6
        LDD    <<-2,X                   ; 61CB ec1e  y 속도의 절반
        ASRA                            ; 61CD 47
        RORB                            ; 61CE 56
        ADDD   ,U                       ; 61CF e3c4
        STD    ,U                       ; 61D1 edc4
        LDD    ,X                       ; 61D3 ec84  x 속도의 절반
        ASRA                            ; 61D5 47
        RORB                            ; 61D6 56
        ADDD   <<2,U                    ; 61D7 e342
        SUBA   <scroll_dx               ; 61D9 90b8  스크롤하는 배경과 함께 움직임
        STD    <<2,U                    ; 61DB ed42
        LDA    <<2,X                    ; 61DD a602  각도
        JSR    sine16                   ; 61DF bd62d5  A = 오프셋, 최대 약 17 픽셀
        ADDA   ,U                       ; 61E2 abc4  y = 중심 + 오프셋
        STA    <<-$0C,X                 ; 61E4 a714
        LDA    <<2,X                    ; 61E6 a602
        ADDA   #$04                     ; 61E8 8b04  4분의 1 바퀴 더
        JSR    sine16                   ; 61EA bd62d5
        LDB    <<3,X                    ; 61ED e603
        ANDB   #$FE                     ; 61EF c4fe  x의 비트 8을 빼낸다
        STB    <tmpa0                   ; 61F1 d7a0
        TFR    A,B                      ; 61F3 1f89  캐리를 위해 부호 있는 오프셋을 보관
        ADDA   <<2,U                    ; 61F5 ab42  x = 중심 + 오프셋
        STA    <<-$0A,X                 ; 61F7 a716
        SEX                             ; 61F9 1d  9비트 덧셈: 오프셋의 부호 ...
        ADCA   <<3,X                    ; 61FA a903
        ANDA   #$01                     ; 61FC 8401  ... 와 캐리가 x의 비트 8을 만든다
        ORA    <tmpa0                   ; 61FE 9aa0
        STA    <<3,X                    ; 6200 a703
        LDU    #shot_spiral_codes       ; 6202 ce6210
        LDA    <<2,X                    ; 6205 a602
        ANDA   #$0F                     ; 6207 840f  각도별 그림: 멀리 있을 때 더 작음
        LDA    A,U                      ; 6209 a6c6
        STA    <<-8,X                   ; 620B a718
        INC    <<2,X                    ; 620D 6c02  다음 각도
        RTS                             ; 620F 39

* 나선 탄의 스프라이트 코드, 인덱스 = 각도(0-15).
shot_spiral_codes
        FCB    $BB,$BB,$BB,$BF,$BF,$BF,$F7,$F7,$F7,$B8,$B8,$B8,$B9,$B9,$BA,$BA ; 6210

* 플레이어 주위를 도는 스프라이트 세 개(무기 바이트 +5의 비트 7). 입력: X = 플레이어. 스프라이트는 부분 X+$60, X+$78, X+$90 이다.
* +$0A = 타이머. 상위 바이트 $FF 는 시작 요청이고, 스프라이트는 $2FF 에서 하나, $1FF 에서 하나, $0FF 에서 마지막 하나가 사라진다.
orbit_update
        LDA    <<5,X                    ; 6220 a605
        ANDA   #$80                     ; 6222 8480  활성 아님
        BNE    b6_loc_6227              ; 6224 2601
        RTS                             ; 6226 39
b6_loc_6227
        LEAY   <$60,X                   ; 6227 318860  세 부분 중 첫째
        LDA    <<$0A,X                  ; 622A a60a  타이머의 상위 바이트
        LBEQ   orbit_end                ; 622C 102700c9  0: 시간이 다 됨
        CMPA   #$FF                     ; 6230 81ff  $FF: 방금 주움
        BEQ    b6_loc_6243              ; 6232 270f
        CMPA   #$02                     ; 6234 8102
        BEQ    b6_loc_623E              ; 6236 2706
        CMPA   #$01                     ; 6238 8101  2 초과: 셋 다 남음
        BNE    orbit_move_all           ; 623A 264e
        CLR    <<8,Y                    ; 623C 6f28  $200 미만: 둘째 스프라이트 끔(그 상태 바이트)
b6_loc_623E
        CLR    <$20,Y                   ; 623E 6fa820  $300 미만: 셋째 스프라이트 끔
        BRA    orbit_move_all           ; 6241 2047
b6_loc_6243
        LDD    #$07FF                   ; 6243 cc07ff  2047프레임
        STD    <<$0A,X                  ; 6246 ed0a

* 스프라이트 세 개를 만든다. 입력: Y = 첫 부분.
orbit_start
        LDA    #$03                     ; 6248 8603  스프라이트 세 개
        STA    <tmp54                   ; 624A 9754
b6_loc_624C
        BSR    orbit_part_init          ; 624C 8d08
        LEAY   <$18,Y                   ; 624E 31a818  다음 부분
        DEC    <tmp54                   ; 6251 0a54
        BNE    b6_loc_624C              ; 6253 26f7
        RTS                             ; 6255 39

* 도는 스프라이트 하나. 입력: Y = 부분, tmp54 = 3, 2, 1.
orbit_part_init
        LDA    #$80                     ; 6256 8680  보임
        STA    <<-$10,Y                 ; 6258 a730
        LDU    #orbit_start_angles      ; 625A ce6277
        LDA    <tmp54                   ; 625D 9654  시작 각도, 원 위에 고르게 벌림
        DECA                            ; 625F 4a
        LDA    A,U                      ; 6260 a6c6
        STA    <<2,Y                    ; 6262 a722

* 각도별 도는 스프라이트의 그림. 입력: Y = 부분, +2 = 각도.
orbit_part_picture
        LDU    #orbit_codes             ; 6264 ce627a
        LDA    <<2,Y                    ; 6267 a622
        ANDA   #$0F                     ; 6269 840f  한 바퀴에 그림 16 개
        LDA    A,U                      ; 626B a6c6
        LDB    #$01                     ; 626D c601  색 1
        STD    <<-8,Y                   ; 626F ed38
        LDD    #$800C                   ; 6271 cc800c  속성과 크기
        STD    <<3,Y                    ; 6274 ed23
        RTS                             ; 6276 39

* 스프라이트 세 개의 시작 각도, 인덱스 = tmp54 - 1.
orbit_start_angles
        FCB    $15,$0A,$00              ; 6277

* 도는 스프라이트의 스프라이트 코드, 인덱스 = 각도(0-15).
orbit_codes
        FCB    $3E,$3E,$3D,$3D,$3D,$3D,$3C,$3F,$3F,$3C,$3D,$3D,$3D,$3D,$3E,$3E ; 627A
orbit_move_all
        LDA    #$03                     ; 628A 8603  스프라이트 세 개
        STA    <tmp54                   ; 628C 9754
b6_loc_628E
        LDA    <<-$10,Y                 ; 628E a630
        BPL    b6_loc_6294              ; 6290 2a02  아직 보이는 것만
        BSR    orbit_part_move          ; 6292 8d0f
b6_loc_6294
        LEAY   <$18,Y                   ; 6294 31a818  다음 부분
        DEC    <tmp54                   ; 6297 0a54
        BNE    b6_loc_628E              ; 6299 26f3
        LDD    <<$0A,X                  ; 629B ec0a
        SUBD   #$0001                   ; 629D 830001  타이머 - 1
        STD    <<$0A,X                  ; 62A0 ed0a
        RTS                             ; 62A2 39

* 도는 스프라이트 하나를 움직인다: y로는 원, x로는 납작한 타원이며 플레이어를 따라 아래로도 미끄러진다.
* 입력: X = 플레이어, Y = 부분.
orbit_part_move
        BSR    orbit_part_picture       ; 62A3 8dbf
        LDA    <<2,Y                    ; 62A5 a622  각도
        BSR    sine16                   ; 62A7 8d2c
        ADDA   <<-$0C,X                 ; 62A9 ab14
        ADDA   #$09                     ; 62AB 8b09  플레이어 가운데의 y
        STA    <<-$0C,Y                 ; 62AD a734
        LDA    <<2,Y                    ; 62AF a622
        ADDA   #$04                     ; 62B1 8b04  4분의 1 바퀴 더
        BSR    sine16                   ; 62B3 8d20
        ASRA                            ; 62B5 47  높이는 4분의 1만
        ASRA                            ; 62B6 47
        LDB    <<-$0F,X                 ; 62B7 e611  플레이어 상태
        CMPB   #$01                     ; 62B9 c101
        BHI    b6_loc_62C5              ; 62BB 2208  엎드림, 물속, 잠수: 더 좁은 범위
        ADDA   #$F0                     ; 62BD 8bf0  서 있음: 16 픽셀 더 높음
        LDB    <<2,Y                    ; 62BF e622  64 프레임에 32 픽셀을 미끄러짐
        ANDB   #$3F                     ; 62C1 c43f
        BRA    b6_loc_62C9              ; 62C3 2004
b6_loc_62C5
        LDB    <<2,Y                    ; 62C5 e622  32 프레임에 16 픽셀을 미끄러짐
        ANDB   #$1F                     ; 62C7 c41f
b6_loc_62C9
        LSRB                            ; 62C9 54
        STB    <tmp55                   ; 62CA d755
        ADDA   <tmp55                   ; 62CC 9b55
        ADDA   <<-$0A,X                 ; 62CE ab16  플레이어의 x
        STA    <<-$0A,Y                 ; 62D0 a736
        INC    <<2,Y                    ; 62D2 6c22  다음 각도
        RTS                             ; 62D4 39

* 사인, 한 바퀴 16 단계, 반지름 약 17. 입력: A = 각도(코사인은 4를 더함). 출력: A = 부호 있는 값. B를 변경.
sine16  BITA   #$08                     ; 62D5 8508  원의 뒤쪽 절반: 음수
        BEQ    sine16_half              ; 62D7 2704
        BSR    sine16_half              ; 62D9 8d02
        NEGA                            ; 62DB 40
        RTS                             ; 62DC 39

* 반파: 단계 4-7은 거꾸로 간다. 입력: A = 각도. 출력: A = 표의 두 항목 사이의 값.
sine16_half
        BITA   #$04                     ; 62DD 8504
        BEQ    b6_loc_62E2              ; 62DF 2701  올라가는 4분의 1
        COMA                            ; 62E1 43  내려가는 4분의 1: 거울상 인덱스
b6_loc_62E2
        ANDA   #$03                     ; 62E2 8403
        TFR    A,B                      ; 62E4 1f89
        INCB                            ; 62E6 5c  다음 항목
        PSHS   U                        ; 62E7 3440
        LDU    #sine16_table            ; 62E9 ce62f4
        LDA    A,U                      ; 62EC a6c6
        ADDA   B,U                      ; 62EE abc5  둘의 합을 ...
        RORA                            ; 62F0 46  ... 반으로
        PULS   U                        ; 62F1 3540
        RTS                             ; 62F3 39

* 사인파의 4분의 1, 진폭 $13.
sine16_table
        FCB    $00,$07,$0D,$10,$13      ; 62F4
orbit_end
        CLR    <<-$10,Y                 ; 62F9 6f30  마지막 스프라이트 끔
        LDA    <<5,X                    ; 62FB a605
        ANDA   #$7F                     ; 62FD 847f  회전 비트를 뺀 무기
        STA    <<5,X                    ; 62FF a705
        RTS                             ; 6301 39

* 플레이어의 한계, 1인일 때. 인덱스: 스테이지 유형 * 4. 열: 최소 y, 최대 y, 화면이 스크롤하기 시작하는 x(이보다 작을 때), 0.
* 스테이지 유형 3에서 첫 열은 이보다 작으면 화면이 스크롤하는 y이다.
plr_limits_one
        FCB    $14,$CF,$00,$00          ; 6302
        FCB    $0C,$D8,$40,$00          ; 6306
        FCB    $00,$00,$00,$00          ; 630A
        FCB    $80,$C0,$04,$00          ; 630E
        FCB    $00,$00,$00,$00          ; 6312

* 같은 표, 2인일 때.
plr_limits_two
        FCB    $14,$CF,$00,$00          ; 6316
        FCB    $0C,$D8,$30,$00          ; 631A
        FCB    $00,$00,$00,$00          ; 631E
        FCB    $48,$C8,$04,$00          ; 6322
        FCB    $00,$00,$00,$00          ; 6326

* 같은 표, 화면이 더 스크롤할 수 없을 때(보스, 또는 $10E3 이 스크롤을 잠갔을 때).
plr_limits_locked
        FCB    $0C,$D8,$00,$00          ; 632A

* 플레이어를 속도 -2(y)와 0(x)으로 한계 안에서 움직이고, 충분히 나아가면 화면을 스크롤한다.
* 입력: X = 플레이어. 둘이 할 때 Y = 다른 플레이어. tmp54-tmp56 = 한계.
plr_move
        LDU    #plr_limits_locked       ; 632E ce632a
        LDA    <fight_lock              ; 6331 96e3  스크롤 잠김(끝의 전투)
        BNE    b6_loc_6359              ; 6333 2624
        LDA    boss_dead                ; 6335 b63b2d  스테이지 승리
        BNE    b6_loc_6359              ; 6338 261f
        LDU    #plr_limits_one          ; 633A ce6302
        LDA    <players_active          ; 633D 9615  두 플레이어: 전용 한계, 위아래와 왼쪽으로 더 넓음
        CMPA   #$03                     ; 633F 8103
        BNE    b6_loc_6353              ; 6341 2610
        LDU    #plr_limits_two          ; 6343 ce6316
        LDY    #p2_rec                  ; 6346 108e12d0
        CMPX   #$1210                   ; 634A 8c1210  Y = 다른 쪽
        BEQ    b6_loc_6353              ; 634D 2704
        LDY    #p1_rec                  ; 634F 108e1210
b6_loc_6353
        LDA    <stage_type              ; 6353 96d4  스테이지 유형당 4바이트
        LSLA                            ; 6355 48
        LSLA                            ; 6356 48
        LEAU   A,U                      ; 6357 33c6
b6_loc_6359
        LDD    ,U                       ; 6359 ecc4
        STD    <tmp54                   ; 635B dd54  최소와 최대 y
        LDD    <<2,U                    ; 635D ec42
        STD    <tmp56                   ; 635F dd56  x의 스크롤 한계
        LDU    #plr_move_table          ; 6361 ce6369
        LDA    <stage_type              ; 6364 96d4
        LSLA                            ; 6366 48
        JMP    [A,U]                    ; 6367 6ed6  스테이지 유형별

* 스테이지 유형 0-4별 이동. 스테이지 유형 5는 여기에 오지 않는다.
plr_move_table
        FDB    plr_move_fixed           ; 6369
        FDB    plr_move_up              ; 636B
        FDB    plr_move_none            ; 636D
        FDB    plr_move_right           ; 636F
        FDB    plr_move_none            ; 6371

* 스테이지 유형 2와 4: 할 일 없음.
plr_move_none
        RTS                             ; 6373 39

* 스테이지 유형 0: 고정 화면, y는 한계 안, x는 자유.
plr_move_fixed
        LDD    <<-$0C,X                 ; 6374 ec14
        ADDD   <<-2,X                   ; 6376 e31e  새 y
        CMPA   <tmp54                   ; 6378 9154  오른쪽 가장자리: 머무름
        BLS    b6_loc_6382              ; 637A 2306
        CMPA   <tmp55                   ; 637C 9155  왼쪽 가장자리: 머무름
        BHI    b6_loc_6382              ; 637E 2202
        STD    <<-$0C,X                 ; 6380 ed14
b6_loc_6382
        LDD    <<-$0A,X                 ; 6382 ec16  x는 한계 없음(점프, 낙하)
        ADDD   ,X                       ; 6384 e384
        STD    <<-$0A,X                 ; 6386 ed16
        RTS                             ; 6388 39

* 스테이지 유형 1: 화면이 위로 스크롤한다.
plr_move_up
        LDA    ,X                       ; 6389 a684  올라가는 중
        BMI    b6_loc_6397              ; 638B 2b0a
        LDD    <<-$0A,X                 ; 638D ec16  내려감: 움직이고 화면을 따라감
        ADDD   ,X                       ; 638F e384
        SUBA   <scroll_dx               ; 6391 90b8  이번 프레임의 화면 이동량
        STD    <<-$0A,X                 ; 6393 ed16
        BRA    b6_loc_63B4              ; 6395 201d
b6_loc_6397
        LDD    <<-$0A,X                 ; 6397 ec16
        ADDD   ,X                       ; 6399 e384
        CMPA   <tmp56                   ; 639B 9156  스크롤 선보다 위: 움직이는 대신 스크롤
        BHI    b6_loc_63B0              ; 639D 2211
        LDA    <players_active          ; 639F 9615  두 플레이어: 다른 쪽이 화면 아래로 벗어나게 되면 안 함
        CMPA   #$03                     ; 63A1 8103
        BNE    b6_loc_63AB              ; 63A3 2606
        LDA    <<-$0A,Y                 ; 63A5 a636  다른 플레이어가 ...
        CMPA   #$D0                     ; 63A7 81d0
        BHI    b6_loc_63B4              ; 63A9 2209  ... 화면 아래로 벗어나게 됨: 스크롤도 이동도 안 함
b6_loc_63AB
        JSR    plr_scroll               ; 63AB bd643a  움직이는 대신 스크롤
        BRA    b6_loc_63B4              ; 63AE 2004
b6_loc_63B0
        SUBA   <scroll_dx               ; 63B0 90b8  아직 선 아래: 움직임
        STD    <<-$0A,X                 ; 63B2 ed16
b6_loc_63B4
        LDD    <<-$0C,X                 ; 63B4 ec14  새 y
        ADDD   <<-2,X                   ; 63B6 e31e
        CMPA   <tmp54                   ; 63B8 9154
        BLS    b6_loc_63C4              ; 63BA 2308  오른쪽 한계
        CMPA   <tmp55                   ; 63BC 9155
        BHI    b6_loc_63C4              ; 63BE 2204  왼쪽 한계
        SUBA   <scroll_dy               ; 63C0 90b9  화면을 따라감
        STD    <<-$0C,X                 ; 63C2 ed14
b6_loc_63C4
        RTS                             ; 63C4 39

* 스테이지 유형 3: 화면이 오른쪽으로 스크롤한다(y가 작아짐).
plr_move_right
        LDA    <<-2,X                   ; 63C5 a61e
        BMI    b6_loc_63D7              ; 63C7 2b0e  오른쪽으로 감(속도가 0보다 작음)
        LDD    <<-$0C,X                 ; 63C9 ec14  왼쪽: 한계까지 움직임
        ADDD   <<-2,X                   ; 63CB e31e
        CMPA   <tmp55                   ; 63CD 9155
        BHI    b6_loc_63D5              ; 63CF 2204
        SUBA   <scroll_dy               ; 63D1 90b9  화면을 따라감
        STD    <<-$0C,X                 ; 63D3 ed14
b6_loc_63D5
        BRA    b6_loc_63F3              ; 63D5 201c
b6_loc_63D7
        LDD    <<-$0C,X                 ; 63D7 ec14
        ADDD   <<-2,X                   ; 63D9 e31e
        CMPA   <tmp54                   ; 63DB 9154
        BHI    b6_loc_63EF              ; 63DD 2210  아직 스크롤 선 왼쪽: 움직임
        LDA    <players_active          ; 63DF 9615  두 플레이어: 다른 쪽이 왼쪽 한계에 있는 동안은 안 함
        CMPA   #$03                     ; 63E1 8103
        BNE    b6_loc_63EB              ; 63E3 2606
        LDA    <<-$0C,Y                 ; 63E5 a634  다른 플레이어가 ...
        CMPA   <tmp55                   ; 63E7 9155
        BCC    b6_loc_63F3              ; 63E9 2408  ... 왼쪽 가장자리에 있음: 스크롤도 이동도 안 함
b6_loc_63EB
        BSR    plr_scroll               ; 63EB 8d4d  움직이는 대신 스크롤
        BRA    b6_loc_63F3              ; 63ED 2004
b6_loc_63EF
        SUBA   <scroll_dy               ; 63EF 90b9  보통 이동
        STD    <<-$0C,X                 ; 63F1 ed14
b6_loc_63F3
        LDA    <<3,X                    ; 63F3 a603  9비트 x: 비트 8을 빼낸다
        ANDA   #$FE                     ; 63F5 84fe
        STA    <tmpa0                   ; 63F7 97a0
        LDD    ,X                       ; 63F9 ec84
        ADDD   <<-$0A,X                 ; 63FB e316  새 x, C = 캐리
        STD    <<-$0A,X                 ; 63FD ed16
        LDB    ,X                       ; 63FF e684  속도의 부호
        SEX                             ; 6401 1d
        ADCA   <<3,X                    ; 6402 a903  캐리를 더하면 x의 비트 8
        ANDA   #$01                     ; 6404 8401
        ORA    <tmpa0                   ; 6406 9aa0
        STA    <<3,X                    ; 6408 a703
        ASRA                            ; 640A 47  비트 8이 1 = 화면 위쪽 바깥
        BCS    plr_above_screen         ; 640B 250e
        LDA    <$36,X                   ; 640D a68836  아직 깜박이는 중: 무적 유지
        LBNE   b6_loc_641A              ; 6410 10260006
        LDA    <<-$10,X                 ; 6414 a610  화면 안: 다시 맞을 수 있음. BUG: 잠수한 플레이어(상태 4)도 마찬가지, analysis/bugs/player.md
        ORA    #$40                     ; 6416 8a40
        STA    <<-$10,X                 ; 6418 a710
b6_loc_641A
        RTS                             ; 641A 39
plr_above_screen
        LDA    <<-$10,X                 ; 641B a610  화면 밖: 맞지 않음
        ANDA   #$BF                     ; 641D 84bf
        STA    <<-$10,X                 ; 641F a710
        LDA    <$1B,X                   ; 6421 a6881b  플레이어의 다른 모든 부분에도 x의 비트 8을 켠다
        ORA    #$01                     ; 6424 8a01
        STA    <$1B,X                   ; 6426 a7881b
        STA    <$33,X                   ; 6429 a78833
        STA    <$4B,X                   ; 642C a7884b
        STA    <$63,X                   ; 642F a78863
        STA    <$7B,X                   ; 6432 a7887b
        STA    >$93,X                   ; 6435 a7890093  7번째 부분
        RTS                             ; 6439 39

* 플레이어의 속도로 화면을 스크롤한다, 프레임당 최대 한 번. 입력: X = 플레이어.
plr_scroll
        LDA    <auto_scroll             ; 643A 96e5  화면이 스스로 스크롤함
        BNE    plr_scroll_none          ; 643C 261e
        LDA    <fight_lock              ; 643E 96e3  스크롤이 잠겨 있음
        BNE    plr_scroll_none          ; 6440 261a
        LDA    K2_SPRITES1+$309         ; 6442 b65b09  다른 플레이어가 이미 했음
        BNE    plr_scroll_none          ; 6445 2615
        INC    K2_SPRITES1+$309         ; 6447 7c5b09  $8B07 이 매 프레임 지움
        LDU    #plr_scroll_table        ; 644A ce6452
        LDA    <stage_type              ; 644D 96d4
        LSLA                            ; 644F 48
        JMP    [A,U]                    ; 6450 6ed6

* 스테이지 유형 0-4별 스크롤 루틴.
plr_scroll_table
        FDB    plr_scroll_none          ; 6452
        FDB    plr_scroll_up            ; 6454
        FDB    plr_scroll_none          ; 6456
        FDB    plr_scroll_right         ; 6458
        FDB    plr_scroll_none          ; 645A

* 이 스테이지 유형에서는 스크롤 없음.
plr_scroll_none
        RTS                             ; 645C 39

* 스테이지 유형 1: 두 칩 모두 위로, 픽셀 단위, 프레임당 최대 3.
plr_scroll_up
        LDA    ,X                       ; 645D a684
        CMPA   #$FD                     ; 645F 81fd  프레임당 최대 3 픽셀, 점프는 4로 시작함
        BHI    b6_loc_6465              ; 6461 2202
        LDA    #$FD                     ; 6463 86fd
b6_loc_6465
        CLRB                            ; 6465 5f
        STD    <tmp58                   ; 6466 dd58
        ADDD   <scroll_x_want           ; 6468 d3d0  첫째 칩의 스크롤 x, 다음 프레임
        STD    <scroll_x_want           ; 646A ddd0
        LDD    <tmp58                   ; 646C dc58
        ADDD   bg_scroll_x_want         ; 646E f33b42  둘째 칩의 스크롤 x
        STD    bg_scroll_x_want         ; 6471 fd3b42
        RTS                             ; 6474 39

* 스테이지 유형 3: 첫째 칩은 플레이어의 속도로, 둘째 칩은 그 절반으로.
plr_scroll_right
        LDD    <scroll_y_want           ; 6475 dcd2  첫째 칩의 스크롤 y
        ADDD   <<-2,X                   ; 6477 e31e
        STD    <scroll_y_want           ; 6479 ddd2
        LDD    <<-2,X                   ; 647B ec1e
        ASRA                            ; 647D 47  절반 속도: 배경이 더 멀리 있음
        RORB                            ; 647E 56
        ADDD   bg_scroll_y_want         ; 647F f33b44  둘째 칩의 스크롤 y
        STD    bg_scroll_y_want         ; 6482 fd3b44
        RTS                             ; 6485 39

* 새로 나온 플레이어를 깜박인다: 타이머 +$36 이 도는 동안 2프레임마다 색이 바뀌고, 그 뒤에는 맞을 수 있다. 입력: X = 플레이어.
plr_blink
        LDA    <$35,X                   ; 6486 a68835  깜박이지 않음
        BEQ    b6_loc_64AD              ; 6489 2722
        DEC    <$36,X                   ; 648B 6a8836
        BNE    b6_loc_64AE              ; 648E 261e  아직 진행 중
        LDA    <<-$10,X                 ; 6490 a610  끝남: 이제부터 맞을 수 있음
        ORA    #$40                     ; 6492 8a40
        STA    <<-$10,X                 ; 6494 a710
        LDA    <<-7,X                   ; 6496 a619
        ANDA   #$0F                     ; 6498 840f  보통 색(b4-b7의 팔레트 번호 0)
        STA    <<-7,X                   ; 649A a719
        LDA    <$11,X                   ; 649C a68811
        ANDA   #$0F                     ; 649F 840f  부분 2-4
        STA    <$11,X                   ; 64A1 a78811
        STA    <$29,X                   ; 64A4 a78829
        STA    <$41,X                   ; 64A7 a78841
        CLR    <$35,X                   ; 64AA 6f8835  깜박임 끔
b6_loc_64AD
        RTS                             ; 64AD 39
b6_loc_64AE
        LDA    <<-7,X                   ; 64AE a619
        ANDA   #$0F                     ; 64B0 840f  이전 팔레트 번호를 지운다
        STA    <<-7,X                   ; 64B2 a719
        LDA    <$11,X                   ; 64B4 a68811
        ANDA   #$0F                     ; 64B7 840f
        STA    <$11,X                   ; 64B9 a78811
        LDU    #plr_blink_colors        ; 64BC ce64d9
        LDA    <frame_count             ; 64BF 9618  2프레임마다 새 색
        ANDA   #$06                     ; 64C1 8406
        LSRA                            ; 64C3 44
        LDA    A,U                      ; 64C4 a6c6
        TFR    A,B                      ; 64C6 1f89
        ORB    <<-7,X                   ; 64C8 ea19  부분 1
        STB    <<-7,X                   ; 64CA e719
        ORA    <$11,X                   ; 64CC aa8811  부분 2-4를 함께
        STA    <$11,X                   ; 64CF a78811
        STA    <$29,X                   ; 64D2 a78829
        STA    <$41,X                   ; 64D5 a78841
        RTS                             ; 64D8 39

* 깜박이는 플레이어의 팔레트 비트, 인덱스 = 프레임 / 2를 4로 나눈 나머지.
plr_blink_colors
        FCB    $00,$30,$00,$40          ; 64D9

* 뒤에서 보는 스테이지: 탄의 수명과 날아갈 점. 입력: X = 플레이어, Y = 탄, tmp55 = 스프레드 탄 안의 번호(5-1).
* 출력: U = 표적(상위 y, 하위 x), 조준 루틴 b0:74F7 용. 수명은 빔을 위해 플레이어의 +$32 에도 둔다.
shot_far_target
        LDU    #shot_far_table          ; 64DD ce6521
        LDA    <<-$0F,X                 ; 64E0 a611  플레이어 상태당 4바이트(0 땅, 1 공중, 2 엎드림)
        LSLA                            ; 64E2 48
        LSLA                            ; 64E3 48
        LEAU   A,U                      ; 64E4 33c6
        LDA    ,U                       ; 64E6 a6c4
        STA    <<-$0E,Y                 ; 64E8 a732  수명(프레임)
        STA    <$32,X                   ; 64EA a78832
        LDA    <<2,U                    ; 64ED a642  표적 y: 화면 가운데
        LDB    <<5,X                    ; 64EF e605
        ANDB   #$08                     ; 64F1 c408  스프레드 탄: 탄 번호에 따라 조준점을 옆으로 옮김
        BEQ    b6_loc_6500              ; 64F3 270b
        PSHS   U                        ; 64F5 3440
        LDU    #shot_far_spread         ; 64F7 ce652d
        LDB    <tmp55                   ; 64FA d655  탄의 번호
        ADDA   B,U                      ; 64FC abc5  표적을 더 왼쪽이나 오른쪽으로
        PULS   U                        ; 64FE 3540
b6_loc_6500
        LDB    <<3,U                    ; 6500 e643  표적 x
        TFR    D,U                      ; 6502 1f03
        LDA    <<-$0F,X                 ; 6504 a611
        CMPA   #$01                     ; 6506 8101  공중: 표적은 바닥에서 잰 높이의 절반만큼, 조준점은 4분의 1만큼 올라감
        BNE    b6_loc_6520              ; 6508 2616
        LDA    <<-$0A,X                 ; 650A a616  x = $C8 위로의 높이, 음수
        SUBA   #$C8                     ; 650C 80c8
        ASRA                            ; 650E 47  그 절반만큼 수명이 짧아짐
        STA    <tmp57                   ; 650F 9757
        ASR    <tmp57                   ; 6511 0757  그 4분의 1만큼 표적이 올라감
        ADDA   <<-$0E,Y                 ; 6513 ab32
        STA    <<-$0E,Y                 ; 6515 a732
        STA    <$32,X                   ; 6517 a78832
        TFR    U,D                      ; 651A 1f30
        ADDB   <tmp57                   ; 651C db57  표적 x
        TFR    D,U                      ; 651E 1f03
b6_loc_6520
        RTS                             ; 6520 39

* 인덱스: 플레이어 상태 * 4. 열: 수명, 쓰지 않음, 표적 y, 표적 x.
shot_far_table
        FCB    $90,$00,$78,$70          ; 6521
        FCB    $90,$00,$78,$70          ; 6525
        FCB    $98,$00,$78,$70          ; 6529

* 스프레드 탄: 표적 y의 오프셋, 인덱스 = 탄의 번호, 5-1(항목 0은 쓰지 않음).
shot_far_spread
        FCB    $00,$18,$E8,$0C,$F4,$00  ; 652D

* 뒤에서 보는 스테이지의 탄 시작점. 입력: X = 플레이어, Y = 탄.
shot_far_start
        LDA    <<-$0C,X                 ; 6533 a614
        ADDA   #$08                     ; 6535 8b08  플레이어의 가운데
        STA    <<-$0C,Y                 ; 6537 a734
        LDA    <<-$0A,X                 ; 6539 a616
        ADDA   #$F0                     ; 653B 8bf0  16 픽셀 위
        LDB    <<-$0F,X                 ; 653D e611
        CMPB   #$02                     ; 653F c102  엎드림: 총구가 12 픽셀 더 낮음
        BNE    b6_loc_6545              ; 6541 2602
        ADDA   #$0C                     ; 6543 8b0c  12 픽셀 더 낮음
b6_loc_6545
        STA    <<-$0A,Y                 ; 6545 a736
        RTS                             ; 6547 39

* 스테이지의 끝: 출구에 이른 플레이어를 화면에서 없앤다. 입력: X = 플레이어.
plr_leave_stage
        LDA    <<3,X                    ; 6548 a603
        ORA    #$01                     ; 654A 8a01  x의 비트 8: 화면 밖
        STA    <<3,X                    ; 654C a703
        CLRA                            ; 654E 4f
        STA    <<8,X                    ; 654F a708  부분 2-7의 상태 바이트 = 0
        STA    <$20,X                   ; 6551 a78820
        STA    <$38,X                   ; 6554 a78838
        STA    <$50,X                   ; 6557 a78850
        STA    <$68,X                   ; 655A a78868
        STA    >$80,X                   ; 655D a7890080
        STA    <<-$0F,X                 ; 6561 a711  상태 0, x 속도 없음
        STA    ,X                       ; 6563 a784
        STA    <<1,X                    ; 6565 a701
        LDA    #$03                     ; 6567 8603
        STA    <$37,X                   ; 6569 a78837  스테이지 끝의 걷기가 끝남
        LDA    <<-$0D,X                 ; 656C a613  플레이어 번호 + 1 = 그 비트
        INCA                            ; 656E 4c
        ORA    exit_players             ; 656F ba5b04
        STA    exit_players             ; 6572 b75b04

* 모두 떠날 때까지 기다렸다가 스테이지를 끝낸다.
plr_wait_leave
        LDA    exit_players             ; 6575 b65b04
        CMPA   <players_active          ; 6578 9115  활성 플레이어가 모두 떠남
        BNE    b6_loc_6583              ; 657A 2607
        CLR    exit_players             ; 657C 7f5b04
        LDA    #$01                     ; 657F 8601
        STA    <stage_clear             ; 6581 97d9  스테이지 끝남, 스크롤 코드($C076)가 검사
b6_loc_6583
        RTS                             ; 6583 39

* 옆에서 보는 화면의 새 탄: 상태, 주인, 무기, 조준에 따른 속도. 입력: X = 플레이어, Y = 탄.
shot_side_init
        LDA    #$C0                     ; 6584 86c0  활성이고 맞힐 수 있음
        STA    <<-$10,Y                 ; 6586 a730
        LDA    <<-$0D,X                 ; 6588 a613  주인 = 플레이어 번호
        STA    <<-$0F,Y                 ; 658A a731
        LDA    #$01                     ; 658C 8601  플레이어의 "발사함"
        STA    <$1D,X                   ; 658E a7881d
        LDA    <<5,X                    ; 6591 a605
        ANDA   #$3F                     ; 6593 843f  탄의 무기 종류
        STA    <<7,Y                    ; 6595 a727
        LDU    #shot_speeds             ; 6597 ce6604
        LDA    <$18,X                   ; 659A a68818  조준, 0-31
        ANDA   #$1F                     ; 659D 841f
        LDB    <<5,X                    ; 659F e605
        ANDB   #$1F                     ; 65A1 c41f
        CMPB   #$02                     ; 65A3 c102  레이저: 각도를 하나 걸러만 씀, 16 방향
        BNE    b6_loc_65A9              ; 65A5 2602
        ANDA   #$1E                     ; 65A7 841e  16 방향만
b6_loc_65A9
        LSLA                            ; 65A9 48
        LSLA                            ; 65AA 48
        LEAU   A,U                      ; 65AB 33c6
        LDD    ,U                       ; 65AD ecc4
        STD    <<-2,Y                   ; 65AF ed3e  y 속도
        LDD    <<2,U                    ; 65B1 ec42
        STD    ,Y                       ; 65B3 eda4  x 속도
        RTS                             ; 65B5 39

* 옆에서 보는 화면의 시작점: 플레이어에게서 8프레임 날아간 자리. 입력: X = 플레이어, Y = 속도가 정해진 탄.
shot_side_start
        LDD    <<-2,Y                   ; 65B6 ec3e
        LSLB                            ; 65B8 58  속도 * 8
        ROLA                            ; 65B9 49
        LSLB                            ; 65BA 58
        ROLA                            ; 65BB 49
        LSLB                            ; 65BC 58
        ROLA                            ; 65BD 49
        ADDA   <<-$0C,X                 ; 65BE ab14
        ADDA   #$0C                     ; 65C0 8b0c  플레이어의 가운데
        STA    <<-$0C,Y                 ; 65C2 a734
        LDA    <stage_type              ; 65C4 96d4  아래 보정은 스테이지 유형 0에는 하지 않음
        BEQ    b6_loc_65E3              ; 65C6 271b
        LDA    <$15,X                   ; 65C8 a68815  똑바로 위를 조준: 총구가 머리 옆
        CMPA   #$06                     ; 65CB 8106
        BNE    b6_loc_65E3              ; 65CD 2614
        LDA    #$FA                     ; 65CF 86fa  오른쪽을 봄: 오른쪽으로 6 픽셀
        LDB    <<-3,X                   ; 65D1 e61d  바라보는 방향, b7 = 왼쪽
        BPL    b6_loc_65DF              ; 65D3 2a0a
        LDA    #$04                     ; 65D5 8604  왼쪽을 봄: 왼쪽으로 4 픽셀
        LDB    <<5,X                    ; 65D7 e605
        ANDB   #$02                     ; 65D9 c402  빔
        BEQ    b6_loc_65DF              ; 65DB 2702
        LDA    #$FF                     ; 65DD 86ff  빔: 오른쪽으로 1 픽셀
b6_loc_65DF
        ADDA   <<-$0C,Y                 ; 65DF ab34
        STA    <<-$0C,Y                 ; 65E1 a734
b6_loc_65E3
        LDD    ,Y                       ; 65E3 eca4  x도 똑같이
        LSLB                            ; 65E5 58
        ROLA                            ; 65E6 49
        LSLB                            ; 65E7 58
        ROLA                            ; 65E8 49
        LSLB                            ; 65E9 58
        ROLA                            ; 65EA 49
        ADDA   <<-$0A,X                 ; 65EB ab16
        LDB    <<-$0F,X                 ; 65ED e611  플레이어 상태
        CMPB   #$02                     ; 65EF c102
        BEQ    b6_loc_65F7              ; 65F1 2704  엎드림, 또는 (다음 검사) 물속
        CMPB   #$03                     ; 65F3 c103
        BNE    b6_loc_65F9              ; 65F5 2602
b6_loc_65F7
        ADDA   #$12                     ; 65F7 8b12  총이 18 픽셀 더 낮음
b6_loc_65F9
        LDB    <<5,X                    ; 65F9 e605
        ANDB   #$02                     ; 65FB c402  레이저와 스프레드: 4 픽셀 더 높음
        BEQ    b6_loc_6601              ; 65FD 2702
        ADDA   #$FC                     ; 65FF 8bfc  4 픽셀 더 높음
b6_loc_6601
        STA    <<-$0A,Y                 ; 6601 a736
        RTS                             ; 6603 39

* 탄의 속도, 프레임당 3 픽셀. 인덱스 = 조준(0-31, 0 = 왼쪽, 8 = 아래, 16 = 오른쪽, 24 = 위). 열: y 속도, x 속도(8.8).
shot_speeds
        FDB    $0300,$0000              ; 6604
        FDB    $02F0,$00A0              ; 6608
        FDB    $02C0,$0130              ; 660C
        FDB    $0280,$01B0              ; 6610
        FDB    $0220,$0220              ; 6614
        FDB    $01B0,$0280              ; 6618
        FDB    $0130,$02C0              ; 661C
        FDB    $00A0,$02F0              ; 6620
        FDB    $0000,$0300              ; 6624
        FDB    $FF60,$02F0              ; 6628
        FDB    $FED0,$02C0              ; 662C
        FDB    $FE50,$0280              ; 6630
        FDB    $FDE0,$0220              ; 6634
        FDB    $FD80,$01B0              ; 6638
        FDB    $FD40,$0130              ; 663C
        FDB    $FD10,$00A0              ; 6640
        FDB    $FD00,$0000              ; 6644
        FDB    $FD10,$FF60              ; 6648
        FDB    $FD40,$FED0              ; 664C
        FDB    $FD80,$FE50              ; 6650
        FDB    $FDE0,$FDE0              ; 6654
        FDB    $FE50,$FD80              ; 6658
        FDB    $FED0,$FD40              ; 665C
        FDB    $FF60,$FD10              ; 6660
        FDB    $0000,$FD00              ; 6664
        FDB    $00A0,$FD10              ; 6668
        FDB    $0130,$FD40              ; 666C
        FDB    $01B0,$FD80              ; 6670
        FDB    $0220,$FDE0              ; 6674
        FDB    $0280,$FE50              ; 6678
        FDB    $02C0,$FED0              ; 667C
        FDB    $02F0,$FF60              ; 6680
