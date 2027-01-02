* bankB_enemy_helpers - 시작 주소 $6F18, 뱅크 B
* 배치형 적의 보조 루틴: 회전, 범위 검사, 조준.

* 물체가 범위 안에 있나? 입력: U = 워드 두 쌍(최소, 최대): 스테이지 유형 3-5는 첫 쌍을 -$0D/-$0C 에, 유형 0-2는 둘째 쌍을 +3의 b0 / -$0A 에 쓴다.
* 출력: 캐리 1 = 최소 <= 값 <= 최대. script_event 는 지워짐
en_in_range
        LDY    #en_range_offsets        ; 6F18 108e6f3f
        CLRB                            ; 6F1C 5f
        STB    <script_event            ; 6F1D d7a1
        LDA    <stage_type              ; 6F1F 96d4
        CMPA   #$03                     ; 6F21 8103  스테이지가 스크롤하는 축
        BCC    bB_loc_6F29              ; 6F23 2404
        LDB    #$02                     ; 6F25 c602  유형 0-2: 다른 좌표
        LEAU   <<4,U                    ; 6F27 3344
bB_loc_6F29
        LDD    B,Y                      ; 6F29 eca5  기록 안에서 상위 바이트와 하위 바이트의 오프셋
        LDA    A,X                      ; 6F2B a686
        ANDA   #$01                     ; 6F2D 8401  9비트 좌표
        LDB    B,X                      ; 6F2F e685
        CMPD   ,U                       ; 6F31 10a3c4  최솟값보다 작음
        BCC    bB_loc_6F38              ; 6F34 2402
bB_loc_6F36
        CLRA                            ; 6F36 4f
        RTS                             ; 6F37 39
bB_loc_6F38
        CMPD   <<2,U                    ; 6F38 10a342  최댓값 자체는 범위 안
        BHI    bB_loc_6F36              ; 6F3B 22f9
        COMA                            ; 6F3D 43  캐리 1: 안에 있음
        RTS                             ; 6F3E 39

* 부호 있는 기록 오프셋(상위, 하위): -$0D, -$0C / +3, -$0A
en_range_offsets
        FCB    $F3,$F4                  ; 6F3F
        FCB    $03,$F6                  ; 6F41

* 플레이어가 물체에 닿았나? 닿았으면 물체 상태의 b5를 켜고 물체의 +$17 을 플레이어의 +$22 에 넣는다.
item_touch_player
        LDY    #p1_rec                  ; 6F43 108e1210  플레이어 1 먼저
        LDB    #$02                     ; 6F47 c602
        STB    <tmpa2                   ; 6F49 d7a2
bB_loc_6F4B
        LDA    <<-$10,Y                 ; 6F4B a630  플레이어가 활성이 아님
        BPL    bB_loc_6F7B              ; 6F4D 2a2c
        LDA    <<-$0F,Y                 ; 6F4F a631  플레이어가 죽는 중: 상태가 음수
        BMI    bB_loc_6F7B              ; 6F51 2b28
        LDD    <<9,X                    ; 6F53 ec09  물체의 중심
        SUBB   <$2B,Y                   ; 6F55 e0a82b  플레이어 중심까지의 거리
        BHI    bB_loc_6F5B              ; 6F58 2201
        NEGB                            ; 6F5A 50
bB_loc_6F5B
        CMPB   <<$0D,X                  ; 6F5B e10d  +$D = 닿는 거리
        BHI    bB_loc_6F7B              ; 6F5D 221c
        SUBA   <$2A,Y                   ; 6F5F a0a82a  다른 축
        BHI    bB_loc_6F65              ; 6F62 2201
        NEGA                            ; 6F64 40
bB_loc_6F65
        CMPA   <<$0D,X                  ; 6F65 a10d  같은 닿는 거리
        BHI    bB_loc_6F7B              ; 6F67 2212
        LDA    <<$0D,X                  ; 6F69 a60d  닿는 거리 0: 닿을 수 없음
        BEQ    bB_loc_6F7B              ; 6F6B 270e
        LDA    <<-$10,X                 ; 6F6D a610  닿음
        ORA    #$20                     ; 6F6F 8a20
        STA    <<-$10,X                 ; 6F71 a710
        LDA    <$17,X                   ; 6F73 a68817  플레이어가 얻는 것
        STA    <$22,Y                   ; 6F76 a7a822
        BRA    bB_loc_6F83              ; 6F79 2008
bB_loc_6F7B
        LDY    #p2_rec                  ; 6F7B 108e12d0  플레이어 2
        DEC    <tmpa2                   ; 6F7F 0aa2
        BNE    bB_loc_6F4B              ; 6F81 26c8
bB_loc_6F83
        RTS                             ; 6F83 39

* 적탄 한 묶음을 시작한다. 입력: A = 유형, B = 개수, X = 쏘는 물체, $3B02/$3B04 = 위치 워드. X = $1540 부터의 목록에 빈 기록이 B개 연달아 있어야 한다.
* 출력: 캐리 1 = 시작함, Y = 첫 기록
shot_group_spawn
        STA    spawn_type               ; 6F84 b73b06
        STB    <tmpa2                   ; 6F87 d7a2
        LDY    #enemy_shots             ; 6F89 108e1540  기록 12개
bB_loc_6F8D
        LDA    <<-$10,Y                 ; 6F8D a630
        BEQ    bB_loc_6F95              ; 6F8F 2704  비어 있음
        LDB    <tmpa2                   ; 6F91 d6a2  사용 중: 처음부터 다시 센다
        BRA    bB_loc_6FD4              ; 6F93 203f
bB_loc_6F95
        DECB                            ; 6F95 5a  연달아 하나 더
        BNE    bB_loc_6FD4              ; 6F96 263c
bB_loc_6F98
        LDA    #$C3                     ; 6F98 86c3  마지막 기록부터 거꾸로 채운다
        STA    <<-$10,Y                 ; 6F9A a730
        LDD    spawn_type               ; 6F9C fc3b06
        STA    <<-$0F,Y                 ; 6F9F a731  유형
        LDA    #$01                     ; 6FA1 8601  +5 = 1
        STA    <<5,Y                    ; 6FA3 a725
        LDA    <tmpa2                   ; 6FA5 96a2
        DECA                            ; 6FA7 4a
        STA    <<6,Y                    ; 6FA8 a726  +6 = 묶음 안의 번호, 0 = 첫 기록
        LDA    <<-3,X                   ; 6FAA a61d  쏘는 물체의 방향
        STA    <<-3,Y                   ; 6FAC a73d
        CLR    <<-$0E,Y                 ; 6FAE 6f32  상태 0
        LDD    spawn_x                  ; 6FB0 fc3b02
        STD    <<-$0D,Y                 ; 6FB3 ed33  위치
        CLR    <<-$0B,Y                 ; 6FB5 6f35
        LDD    spawn_y                  ; 6FB7 fc3b04
        STA    <<3,Y                    ; 6FBA a723  다른 좌표의 비트 8은 +3의 b0으로
        STB    <<-$0A,Y                 ; 6FBC e736
        CLR    <<-9,Y                   ; 6FBE 6f37
        LDD    #$1F00                   ; 6FC0 cc1f00  시작할 때는 빈 그림 $1F
        STD    <<-8,Y                   ; 6FC3 ed38
        LDA    #$86                     ; 6FC5 8686  8 x 8 스프라이트, 코드 비트 11
        ORA    <<3,Y                    ; 6FC7 aa23
        STA    <<3,Y                    ; 6FC9 a723
        DEC    <tmpa2                   ; 6FCB 0aa2  모두 채움
        BEQ    bB_loc_6FDF              ; 6FCD 2710
        LEAY   <-$18,Y                  ; 6FCF 31a8e8
        BRA    bB_loc_6F98              ; 6FD2 20c4
bB_loc_6FD4
        LEAY   <$18,Y                   ; 6FD4 31a818
        CMPY   #$1660                   ; 6FD7 108c1660  기록의 끝
        BNE    bB_loc_6F8D              ; 6FDB 26b0
        CLRA                            ; 6FDD 4f  자리 없음: 캐리 0
        RTS                             ; 6FDE 39
bB_loc_6FDF
        COMA                            ; 6FDF 43
        RTS                             ; 6FE0 39

* 검은색으로 페이드, 호출당 8색: 16 번 호출하면 모든 색 성분이 한 단계 낮아진다. 출력: 128 색이 모두 검은색이면 script_event = 1.
fade_step
        CLR    <script_event            ; 6FE1 0fa1
        LDU    fade_ptr                 ; 6FE3 fe3fe2
        LEAY   <$10,U                   ; 6FE6 31c810  이번 몫의 끝: 8색
        STY    <tmpa6                   ; 6FE9 109fa6
        CMPU   #$0C00                   ; 6FEC 11830c00  첫 색: 새 훑기 시작
        BNE    bB_loc_6FF7              ; 6FF0 2605
        LDA    #$01                     ; 6FF2 8601
        STA    fade_all_black           ; 6FF4 b73fe4
bB_loc_6FF7
        LDB    ,U                       ; 6FF7 e6c4  하드웨어는 하위 바이트를 먼저 둠
        LDA    <<1,U                    ; 6FF9 a641
        BITA   #$7C                     ; 6FFB 857c  파랑이 남았나? b10-14
        BEQ    bB_loc_7002              ; 6FFD 2703
        SUBD   #$0400                   ; 6FFF 830400
bB_loc_7002
        BITA   #$03                     ; 7002 8503  초록이 남았나? b5-9는 두 바이트에 걸쳐 있음
        BNE    bB_loc_700A              ; 7004 2604
        BITB   #$E0                     ; 7006 c5e0
        BEQ    bB_loc_700D              ; 7008 2703
bB_loc_700A
        SUBD   #$0020                   ; 700A 830020
bB_loc_700D
        BITB   #$1F                     ; 700D c51f  빨강이 남았나? b0-4
        BEQ    bB_loc_7014              ; 700F 2703
        SUBD   #$0001                   ; 7011 830001
bB_loc_7014
        STB    ,U+                      ; 7014 e7c0  다시 써 넣는다
        STA    ,U+                      ; 7016 a7c0
        CMPD   #$0000                   ; 7018 10830000  아직 검은색 아님: 한 번 더 훑어야 함
        BEQ    bB_loc_7021              ; 701C 2703
        CLR    fade_all_black           ; 701E 7f3fe4
bB_loc_7021
        CMPU   <tmpa6                   ; 7021 1193a6
        BCS    bB_loc_6FF7              ; 7024 25d1
        STU    fade_ptr                 ; 7026 ff3fe2
        CMPU   #$0D00                   ; 7029 11830d00  팔레트의 끝
        BNE    bB_loc_703A              ; 702D 260b
        LDU    #PALETTE                 ; 702F ce0c00  다음에는 처음부터
        STU    fade_ptr                 ; 7032 ff3fe2
        LDA    fade_all_black           ; 7035 b63fe4  훑기 전체의 결과
        STA    <script_event            ; 7038 97a1
bB_loc_703A
        RTS                             ; 703A 39

* 어느 축으로든 화면을 벗어난 물체를 비운다
en_free_if_outside
        LDA    <<-$0D,X                 ; 703B a613
        LDB    <<-$0C,X                 ; 703D e614
        CMPD   #$00F0                   ; 703F 108300f0  0-$F0 은 화면 안
        BLS    bB_loc_7058              ; 7043 2313
        CMPD   #$01B0                   ; 7045 108301b0  $1B0-$1FF = 가장자리 앞 80 픽셀까지
        BCC    bB_loc_7058              ; 7049 240d

* 물체의 기록 +5개를 모두 비운다
en_free LDB    <<5,X                    ; 704B e605
        LEAY   ,X                       ; 704D 3184
bB_loc_704F
        CLR    <<-$10,Y                 ; 704F 6f30  상태 0 = 비어 있음
        LEAY   <$18,Y                   ; 7051 31a818
        DECB                            ; 7054 5a
        BNE    bB_loc_704F              ; 7055 26f8
        RTS                             ; 7057 39
bB_loc_7058
        LDA    <<3,X                    ; 7058 a603  다른 축도 같은 검사
        ANDA   #$01                     ; 705A 8401
        LDB    <<-$0A,X                 ; 705C e616
        CMPD   #$00F0                   ; 705E 108300f0  0-$F0 은 화면 안
        BLS    bB_loc_706A              ; 7062 2306
        CMPD   #$01A0                   ; 7064 108301a0  $1A0-$1FF 도 안(96 픽셀), $F1-$19F 는 바깥
        BCS    en_free                  ; 7068 25e1
bB_loc_706A
        RTS                             ; 706A 39

* 물체를 배경과 함께 옮긴다, 두 축 모두 9비트
en_follow_scroll
        LDA    <<3,X                    ; 706B a603
        ANDA   #$FE                     ; 706D 84fe  속성의 다른 비트
        STA    <tmpa0                   ; 706F 97a0
        LDA    <<3,X                    ; 7071 a603  9비트 좌표: +3의 b0, -$0A
        ANDA   #$01                     ; 7073 8401
        LDB    <<-$0A,X                 ; 7075 e616
        STD    <tmpa4                   ; 7077 dda4
        LDB    <scroll_dx               ; 7079 d6b8
        NEGB                            ; 707B 50  이번 프레임의 스크롤 양을 뺀다
        SEX                             ; 707C 1d
        ADDD   <tmpa4                   ; 707D d3a4
        ANDA   #$01                     ; 707F 8401  512 에서 처음으로 돌아감
        ORA    <tmpa0                   ; 7081 9aa0
        STA    <<3,X                    ; 7083 a703
        STB    <<-$0A,X                 ; 7085 e716
        LDB    <scroll_dy               ; 7087 d6b9  다른 축도 똑같이
        NEGB                            ; 7089 50
        SEX                             ; 708A 1d
        ADDD   <<-$0D,X                 ; 708B e313
        ANDA   #$01                     ; 708D 8401  512 에서 처음으로 돌아감
        STD    <<-$0D,X                 ; 708F ed13
        RTS                             ; 7091 39

* 속도(-2를 -$0C 에, 0을 -$0A 에. 부호 있음, 1/256 픽셀)를 9비트 위치에 더한다
en_move LDD    <<-2,X                   ; 7092 ec1e
        ADDD   <<-$0C,X                 ; 7094 e314
        STD    <<-$0C,X                 ; 7096 ed14
        LDB    <<-2,X                   ; 7098 e61e  속도의 부호를 비트 8로
        SEX                             ; 709A 1d
        ADCA   <<-$0D,X                 ; 709B a913
        ANDA   #$01                     ; 709D 8401  512 에서 처음으로 돌아감
        STA    <<-$0D,X                 ; 709F a713
        LDA    <<3,X                    ; 70A1 a603  속성의 다른 비트
        ANDA   #$FE                     ; 70A3 84fe
        STA    <tmpa0                   ; 70A5 97a0
        LDD    ,X                       ; 70A7 ec84  다른 축
        ADDD   <<-$0A,X                 ; 70A9 e316
        STD    <<-$0A,X                 ; 70AB ed16
        LDB    ,X                       ; 70AD e684
        SEX                             ; 70AF 1d
        ADCA   <<3,X                    ; 70B0 a903  캐리와 부호
        ANDA   #$01                     ; 70B2 8401
        ORA    <tmpa0                   ; 70B4 9aa0  b0만 바뀜
        STA    <<3,X                    ; 70B6 a703
        RTS                             ; 70B8 39

* 물체에서 그 표적(+$1E = 플레이어 기록)으로 가는 방향. 출력: +$18 = 0-15. 0 = -$0A 가 작아지는 쪽, 4 = -$0C 가 작아지는 쪽, 8 = -$0A 가 커지는 쪽, $C = -$0C 가 커지는 쪽.
* 표적을 맞힐 수 없으면(상태 b6이 0) 그대로 둔다
en_direction_to_target
        LDY    <$1E,X                   ; 70B9 10ae881e
        LDA    <<-$10,Y                 ; 70BD a630
        BITA   #$40                     ; 70BF 8540  b6: 맞힐 수 있음
        BEQ    bB_loc_7122              ; 70C1 275f
        LDU    #angle_table             ; 70C3 ce7302  16 픽셀 단위 거리로 구한 사분면 안의 각도
        CLRA                            ; 70C6 4f
        STA    <tmpa4                   ; 70C7 97a4  사분면 번호와 음수인 거리의 수
        STA    <tmpa5                   ; 70C9 97a5
        LDB    <<-$0D,X                 ; 70CB e613
        LDA    <<9,X                    ; 70CD a609
        SUBA   <$2A,Y                   ; 70CF a0a82a  -$0C 축의 거리, 9비트
        ADCB   #$00                     ; 70D2 c900
        LSRB                            ; 70D4 54
        BCC    bB_loc_70DD              ; 70D5 2406
        LDB    #$02                     ; 70D7 c602  표적의 좌표가 더 큼: 사분면 b1
        STB    <tmpa4                   ; 70D9 d7a4
        INC    <tmpa5                   ; 70DB 0ca5
bB_loc_70DD
        LDB    <<9,X                    ; 70DD e609
        CMPB   <$2A,Y                   ; 70DF e1a82a  거리를 양수로 만든다
        BCC    bB_loc_70E5              ; 70E2 2401
        NEGA                            ; 70E4 40
bB_loc_70E5
        ANDA   #$F0                     ; 70E5 84f0  표 인덱스의 상위 절반
        STA    <tmpa0                   ; 70E7 97a0
        LDA    <<3,X                    ; 70E9 a603
        ANDA   #$01                     ; 70EB 8401
        LDB    <<$0A,X                  ; 70ED e60a
        SUBB   <$2B,Y                   ; 70EF e0a82b  -$0A 축의 거리
        ADCA   #$00                     ; 70F2 8900
        LSRA                            ; 70F4 44
        BCC    bB_loc_70FB              ; 70F5 2404
        INC    <tmpa4                   ; 70F7 0ca4  사분면 b0
        INC    <tmpa5                   ; 70F9 0ca5
bB_loc_70FB
        LDA    <<$0A,X                  ; 70FB a60a
        CMPA   <$2B,Y                   ; 70FD a1a82b  양수로 만든다
        BCC    bB_loc_7103              ; 7100 2401
        NEGB                            ; 7102 50
bB_loc_7103
        LSRB                            ; 7103 54  인덱스의 하위 절반
        LSRB                            ; 7104 54
        LSRB                            ; 7105 54
        LSRB                            ; 7106 54
        ADDB   <tmpa0                   ; 7107 dba0
        CLRA                            ; 7109 4f
        LDB    D,U                      ; 710A e6cb  0 = -$0A 방향 ... 4 = -$0C 방향
        DEC    <tmpa5                   ; 710C 0aa5  음수인 거리가 꼭 하나: 각도를 반대로 센다
        BNE    bB_loc_7116              ; 710E 2606
        STB    <tmpa5                   ; 7110 d7a5
        LDB    #$04                     ; 7112 c604
        SUBB   <tmpa5                   ; 7114 d0a5  4 - 각도
bB_loc_7116
        LDU    #en_quadrant_base        ; 7116 ce7123
        LDA    <tmpa4                   ; 7119 96a4  사분면의 첫 방향
        ADDB   A,U                      ; 711B ebc6
        ANDB   #$0F                     ; 711D c40f  16 방향
        STB    <$18,X                   ; 711F e78818
bB_loc_7122
        RTS                             ; 7122 39

* 사분면의 첫 방향. 인덱스 b1 = 표적의 -$0C 가 더 큼, b0 = -$0A 가 더 큼
en_quadrant_base
        FCB    $00,$04,$0C,$08          ; 7123

* 이동 스크립트: 단계마다 한 쌍의 속도를 몇 프레임 동안 유지한다. +$1D = 타이머, +6 = 스크립트 위치.
* 단계: 프레임 수, -2의 속도(워드), 0의 속도(워드). 끝: 0, 플래그, 다음 단계의 포인터. 플래그: b4는 속도 -2를, b5는 속도 0을 지우고 나머지는 script_event 로 간다.
en_move_script
        CLR    <script_event            ; 7127 0fa1
        LDA    <$1D,X                   ; 7129 a6881d  타이머 0: 스크립트가 멈춰 있음
        BEQ    bB_loc_7166              ; 712C 2738
        DEC    <$1D,X                   ; 712E 6a881d
        BNE    bB_loc_7166              ; 7131 2633
        LDU    <<6,X                    ; 7133 ee06  단계가 끝남
        LDA    ,U                       ; 7135 a6c4
        BNE    bB_loc_7155              ; 7137 261c  보통 단계
        LDB    <<1,U                    ; 7139 e641  끝 기록: 플래그
        BITB   #$10                     ; 713B c510  b4: 한 축을 멈춤
        BEQ    bB_loc_7143              ; 713D 2704
        CLR    <<-2,X                   ; 713F 6f1e
        CLR    <<-1,X                   ; 7141 6f1f
bB_loc_7143
        BITB   #$20                     ; 7143 c520  b5: 다른 축을 멈춤
        BEQ    bB_loc_714B              ; 7145 2704
        CLR    ,X                       ; 7147 6f84
        CLR    <<1,X                    ; 7149 6f01
bB_loc_714B
        ANDB   #$8F                     ; 714B c48f  나머지 플래그를 알림
        ORB    <script_event            ; 714D daa1
        STB    <script_event            ; 714F d7a1
        LDU    <<2,U                    ; 7151 ee42  다음 단계. 시간이 0이면 스크립트는 거기서 멈춤
        LDA    ,U                       ; 7153 a6c4
bB_loc_7155
        STA    <$1D,X                   ; 7155 a7881d
        BEQ    bB_loc_7164              ; 7158 270a
        LDD    <<1,U                    ; 715A ec41  이 단계의 속도
        STD    <<-2,X                   ; 715C ed1e
        LDD    <<3,U                    ; 715E ec43
        STD    ,X                       ; 7160 ed84
        LEAU   <<5,U                    ; 7162 3345
bB_loc_7164
        STU    <<6,X                    ; 7164 ef06  그다음 단계의 위치
bB_loc_7166
        RTS                             ; 7166 39

* -$0C 방향으로 점점 크게 흔든다. +$12 = 지난 오프셋(부호 있음), +$13 = 최대 진폭. 출력: 최대 진폭에 이르면 script_event = 1.
en_shake_grow
        CLR    <script_event            ; 7167 0fa1
        LDA    <$12,X                   ; 7169 a68812
        LDB    <$12,X                   ; 716C e68812
        BPL    bB_loc_7172              ; 716F 2a01  지난 오프셋의 크기
        NEGA                            ; 7171 40
bB_loc_7172
        CMPA   <$13,X                   ; 7172 a18813  이미 한계인가?
        BCS    bB_loc_717B              ; 7175 2504
        INC    <script_event            ; 7177 0ca1  예: 진폭 유지
        BRA    en_shake_apply           ; 7179 200b
bB_loc_717B
        LDB    <$12,X                   ; 717B e68812
        BMI    bB_loc_7184              ; 717E 2b04  한 픽셀 더
        ADDB   #$01                     ; 7180 cb01
        BRA    en_shake_apply           ; 7182 2002
bB_loc_7184
        ADDB   #$FF                     ; 7184 cbff
en_shake_apply
        NEGB                            ; 7186 50  이번에는 반대 방향
        STB    <$12,X                   ; 7187 e78812
        ADDB   <<-$0C,X                 ; 718A eb14
        STB    <<-$0C,X                 ; 718C e714
        RTS                             ; 718E 39

* -$0C 방향으로 호출마다 한 픽셀씩 작아지게 흔든다. 출력: 멈추면 script_event = 1.
en_shake_shrink
        CLR    <script_event            ; 718F 0fa1
        LDB    <$12,X                   ; 7191 e68812
        BNE    bB_loc_7199              ; 7194 2603  진폭 0
        INC    <script_event            ; 7196 0ca1
        RTS                             ; 7198 39
bB_loc_7199
        BMI    bB_loc_719F              ; 7199 2b04
        ADDB   #$FF                     ; 719B cbff  한 픽셀 덜
        BRA    en_shake_apply           ; 719D 20e7
bB_loc_719F
        ADDB   #$01                     ; 719F cb01  한 픽셀 덜, 음수 쪽
        BRA    en_shake_apply           ; 71A1 20e3

* 표적 +$1E 를 향하는 부호 있는 워드 두 개, 가까울수록 크다: +6은 -$0C 축, +$12 는 -$0A 축. 호출한 쪽은 가속도로 쓴다.
en_speed_to_target
        LDY    <$1E,X                   ; 71A3 10ae881e  표적
        CLR    <tmpa4                   ; 71A7 0fa4
        LDA    <<-$0C,X                 ; 71A9 a614
        SUBA   <<-$0C,Y                 ; 71AB a034  -$0C 축의 거리
        BCC    bB_loc_71B2              ; 71AD 2403
        NEGA                            ; 71AF 40
        INC    <tmpa4                   ; 71B0 0ca4  표적의 좌표가 더 큼
bB_loc_71B2
        STA    <tmpa6                   ; 71B2 97a6
        CLR    <tmpa5                   ; 71B4 0fa5
        LDB    <<-$0A,X                 ; 71B6 e616
        SUBB   <<-$0A,Y                 ; 71B8 e036  -$0A 축의 거리
        BCC    bB_loc_71BF              ; 71BA 2403
        INC    <tmpa5                   ; 71BC 0ca5  표적의 좌표가 더 큼
        NEGB                            ; 71BE 50
bB_loc_71BF
        STB    <tmp_a7                  ; 71BF d7a7
        LDU    #pull_table              ; 71C1 ce742b  두 거리로 찾는 표, 16 픽셀 단위
        ANDA   #$F0                     ; 71C4 84f0  자기 축 = 인덱스의 상위 절반
        LSRB                            ; 71C6 54
        LSRB                            ; 71C7 54
        LSRB                            ; 71C8 54
        LSRB                            ; 71C9 54
        STB    <tmpa0                   ; 71CA d7a0
        ADDA   <tmpa0                   ; 71CC 9ba0  다른 축 = 하위 절반
        TFR    A,B                      ; 71CE 1f89
        CLRA                            ; 71D0 4f
        LSLB                            ; 71D1 58  워드
        ROLA                            ; 71D2 49
        LDD    D,U                      ; 71D3 eccb
        TST    <tmpa4                   ; 71D5 0da4  표의 값은 양수
        BNE    bB_loc_71DE              ; 71D7 2605
        COMA                            ; 71D9 43  표적의 좌표가 더 작음: 음수
        COMB                            ; 71DA 53
        ADDD   #$0001                   ; 71DB c30001
bB_loc_71DE
        STD    <<6,X                    ; 71DE ed06  -$0C 축의 결과
        LDA    <tmp_a7                  ; 71E0 96a7  두 거리를 맞바꾸어 같은 표
        LDB    <tmpa6                   ; 71E2 d6a6
        ANDA   #$F0                     ; 71E4 84f0
        LSRB                            ; 71E6 54  이번에는 다른 거리가 하위 절반
        LSRB                            ; 71E7 54
        LSRB                            ; 71E8 54
        LSRB                            ; 71E9 54
        STB    <tmpa0                   ; 71EA d7a0
        ADDA   <tmpa0                   ; 71EC 9ba0
        TFR    A,B                      ; 71EE 1f89
        CLRA                            ; 71F0 4f
        LSLB                            ; 71F1 58  워드
        ROLA                            ; 71F2 49
        LDD    D,U                      ; 71F3 eccb
        TST    <tmpa5                   ; 71F5 0da5
        BNE    bB_loc_71FE              ; 71F7 2605
        COMA                            ; 71F9 43  음수
        COMB                            ; 71FA 53
        ADDD   #$0001                   ; 71FB c30001
bB_loc_71FE
        STD    <$12,X                   ; 71FE ed8812  -$0A 축의 결과
        RTS                             ; 7201 39
