* foes_corridor - 시작 주소 $AED9
* 기지 스테이지의 보병.

* 스테이지나 보스의 끝: 출현 지점을 초기화하고 보병 10 개를 모두 상태 -1(죽는 중)로 만든다
foes_kill_all
        PSHS   X                        ; AED9 3410
        JSR    generators_init          ; AEDB bd8884  출현 지점의 초깃값
        PULS   X                        ; AEDE 3510
        LDU    #soldiers                ; AEE0 ce1660
        LDA    #$0A                     ; AEE3 860a  보병 기록 10 개
        STA    <tmp54                   ; AEE5 9754
loc_AEE7
        LDA    <<-$0E,U                 ; AEE7 a652  상태
        BMI    loc_AEF0                 ; AEE9 2b05  음수: 이미 죽는 중
        LDD    #$FF00                   ; AEEB ccff00  상태 -1, 하위 상태 0
        STD    <<-$0E,U                 ; AEEE ed52
loc_AEF0
        LEAU   <$48,U                   ; AEF0 33c848  다음 보병
        DEC    <tmp54                   ; AEF3 0a54
        BNE    loc_AEE7                 ; AEF5 26f0
        RTS                             ; AEF7 39

* 종류 $10: 종류 0처럼 달린다. 막 턱을 넘어섰으면 거기 멈춰 종류 3이 된다. 게임에서는 만들어지지 않는다: 어느 출현 목록에도 없고 만드는 코드도 없다(강제로 만들면 동작함)
foe10_edge_stopper
        JSR    foe0_runner              ; AEF8 bda4e8  달리기
        JSR    foe_on_ground            ; AEFB bda94b
        BCS    loc_AF31                 ; AEFE 2531  아직 바닥 위
        LDA    <<-$0C,X                 ; AF00 a614
        ADDA   #$10                     ; AF02 8b10  몸의 가운데
        SUBA   #$80                     ; AF04 8080
        ADDA   #$3A                     ; AF06 8b3a
        CMPA   #$B1                     ; AF08 81b1  화면 안쪽만: x = $36-$E7
        BHI    loc_AF31                 ; AF0A 2225
        LDA    <<-$0C,X                 ; AF0C a614
        PSHS   A                        ; AF0E 3402  x를 보관
        LDB    #$04                     ; AF10 c604  4픽셀 뒤의 점을 검사
        LDA    <<-3,X                   ; AF12 a61d
        BPL    loc_AF17                 ; AF14 2a01  왼쪽으로 달림: 뒤쪽은 x가 큰 쪽
        NEGB                            ; AF16 50
loc_AF17
        ADDB   <<-$0C,X                 ; AF17 eb14
        STB    <<-$0C,X                 ; AF19 e714
        JSR    foe_on_ground            ; AF1B bda94b  그 점의 맵 코드
        PULS   B                        ; AF1E 3504
        STB    <<-$0C,X                 ; AF20 e714  x 복원
        CMPA   #$01                     ; AF22 8101  1 또는 6 = 단단한 바닥: 턱이 바로 여기다
        BEQ    loc_AF2A                 ; AF24 2704
        CMPA   #$06                     ; AF26 8106
        BNE    loc_AF31                 ; AF28 2607
loc_AF2A
        LDD    #$0300                   ; AF2A cc0300  유형 3, 상태 0
        STD    <<-$0F,X                 ; AF2D ed11
        STB    <<-$0D,X                 ; AF2F e713  하위 상태 0
loc_AF31
        RTS                             ; AF31 39

* 종류 $14 와 $15: 승객을 태운 바퀴 달린 수레($14 에는 종류 $13, $15 에는 종류 $12). 플레이어가 올라설 수 있고 함께 실려 간다. 7번 맞으면 파괴. 관찰: 스테이지 6
foe14_carrier
        LDU    #foe14_states            ; AF32 ceaf3c
        LSLB                            ; AF35 58  상태 * 2
        JMP    [B,U]                    ; AF36 6ed5
        FDB    foe_dying                ; AF38  상태 -2
        FDB    foe_die_start            ; AF3A  상태 -1

* 0 시작, 1 주행
foe14_states
        FDB    foe14_start              ; AF3C
        FDB    foe14_drive              ; AF3E

foe14_start
        JSR    foe_start_run            ; AF40 bda4f6  공통 시작: 상태 바이트, 속도, 상태 1
        LDU    #foe14_carrier_script    ; AF43 ce7298
        JSR    script_set               ; AF46 bdbe31
        LDD    #$00C0                   ; AF49 cc00c0  오른쪽으로 속도 0.75 픽셀
        STD    <<-2,X                   ; AF4C ed1e
        LDA    #$07                     ; AF4E 8607  내구력 7
        STA    <$2E,X                   ; AF50 a7882e
        LDD    #$0020                   ; AF53 cc0020  +$16 = 0: 흔들림 단계, +$17 = 32 프레임
        STD    <$16,X                   ; AF56 ed8816
        JSR    foe_new                  ; AF59 bdbb5e  승객용 기록을 얻는다, U
        BCC    loc_AF7F                 ; AF5C 2421  빈 기록 없음: 승객 없이 달린다
        STU    <$18,X                   ; AF5E ef8818  양쪽으로 연결
        STX    <$18,U                   ; AF61 afc818
        LDB    <<-$0C,X                 ; AF64 e614  BB5E 가 읽은 자리보다 8픽셀 오른쪽
        ADDB   #$08                     ; AF66 cb08
        STB    <<-$0C,X                 ; AF68 e714
        LDB    <<-$0A,X                 ; AF6A e616  같은 높이
        STB    <<-$0A,U                 ; AF6C e756
        LDB    #$13                     ; AF6E c613  승객 종류 $13
        LDA    <<-$0F,X                 ; AF70 a611
        CMPA   #$14                     ; AF72 8114
        BEQ    loc_AF78                 ; AF74 2702
        LDB    #$12                     ; AF76 c612  승객 종류 $12
loc_AF78
        STB    <<-$0F,U                 ; AF78 e751
        LDB    #$01                     ; AF7A c601  내구력 1
        STB    <$2E,U                   ; AF7C e7c82e
loc_AF7F
        RTS                             ; AF7F 39

foe14_drive
        JSR    obj_animate              ; AF80 bdbe39
        LDA    <<-$0C,X                 ; AF83 a614  이전 x, 움직인 거리를 알기 위해
        STA    <tmp56                   ; AF85 9756
        JSR    obj_move                 ; AF87 bda75b
        BSR    foe14_bob                ; AF8A 8d02  흔들림; tmp56 = 움직인 픽셀
        BRA    loc_AFB9                 ; AF8C 202b

* tmp56 = 이번 프레임의 x 이동; 흔들림: 3프레임 동안 1픽셀 위, 다시 16 프레임 동안 아래
foe14_bob
        LDA    <<-$0C,X                 ; AF8E a614
        SUBA   <tmp56                   ; AF90 9056  새 x - 이전 x
        STA    <tmp56                   ; AF92 9756
        LDA    <$16,X                   ; AF94 a68816  단계
        BNE    loc_AFA9                 ; AF97 2610
        DEC    <$17,X                   ; AF99 6a8817  단계 0: 남은 프레임
        BNE    loc_AFB8                 ; AF9C 261a
        DEC    <<-$0A,X                 ; AF9E 6a16  1픽셀 위로
        LDA    #$03                     ; AFA0 8603  3 프레임 동안
        STA    <$17,X                   ; AFA2 a78817
        INC    <$16,X                   ; AFA5 6c8816
        RTS                             ; AFA8 39
loc_AFA9
        DEC    <$17,X                   ; AFA9 6a8817  국면 1
        BNE    loc_AFB8                 ; AFAC 260a
        INC    <<-$0A,X                 ; AFAE 6c16  1픽셀 아래로
        LDA    #$10                     ; AFB0 8610  16 프레임 동안
        STA    <$17,X                   ; AFB2 a78817
        DEC    <$16,X                   ; AFB5 6a8816
loc_AFB8
        RTS                             ; AFB8 39
loc_AFB9
        LDU    #p1_rec                  ; AFB9 ce1210  두 플레이어 모두
        BSR    foe14_carry_player       ; AFBC 8d03
        LDU    #p2_rec                  ; AFBE ce12d0

* 플레이어 U를 발판 X 위에 서게 한다. 플레이어의 +$1F = 실려 가는 동안 1, +$4E = 발판. tmp56 = x 이동
foe14_carry_player
        LDA    <<-$10,U                 ; AFC1 a650  플레이어가 게임 중인가?
        BEQ    loc_B00B                 ; AFC3 2746
        LDA    ,U                       ; AFC5 a6c4  y 속도의 상위 바이트
        BMI    loc_B00B                 ; AFC7 2b42  상승 중: 점프
        LDA    <$1F,U                   ; AFC9 a6c81f  이미 발판 위인가?
        BNE    loc_B00C                 ; AFCC 263e
loc_AFCE
        LDB    <<-$0C,X                 ; AFCE e614  발판의 가운데
        ADDB   #$18                     ; AFD0 cb18
        STB    <tmp54                   ; AFD2 d754
        LDA    <<-$0C,U                 ; AFD4 a654  플레이어의 가운데
        ADDA   #$10                     ; AFD6 8b10
        SUBA   <tmp54                   ; AFD8 9054
        ADDA   #$1C                     ; AFDA 8b1c  28 픽셀 이내
        CMPA   #$39                     ; AFDC 8139
        BHI    loc_B007                 ; AFDE 2227
        LDB    <<-$0A,X                 ; AFE0 e616  윗면의 높이
        ADDB   #$03                     ; AFE2 cb03
        STB    <tmp54                   ; AFE4 d754
        LDA    <<-$0A,U                 ; AFE6 a656  플레이어의 발
        ADDA   #$1F                     ; AFE8 8b1f
        SUBA   <tmp54                   ; AFEA 9054
        ADDA   #$03                     ; AFEC 8b03  -3 ~ +4 픽셀
        CMPA   #$07                     ; AFEE 8107
        BHI    loc_B007                 ; AFF0 2215
        STX    <$4E,U                   ; AFF2 afc84e  발판을 기억
        LDA    <tmp56                   ; AFF5 9656  플레이어를 함께 옮긴다
        ADDA   <<-$0C,U                 ; AFF7 ab54
        STA    <<-$0C,U                 ; AFF9 a754
        LDA    <<-$0A,X                 ; AFFB a616  발을 윗면에 정확히 맞춘다
        SUBA   #$1D                     ; AFFD 801d
        STA    <<-$0A,U                 ; AFFF a756
        LDA    #$01                     ; B001 8601  실려 가는 중
        STA    <$1F,U                   ; B003 a7c81f
        RTS                             ; B006 39
loc_B007
        CLRA                            ; B007 4f  그 위에 없음
        STA    <$1F,U                   ; B008 a7c81f
loc_B00B
        RTS                             ; B00B 39
loc_B00C
        CMPX   <$4E,U                   ; B00C acc84e  이 발판 위인가? 아니면 건드리지 않는다
        BNE    loc_B00B                 ; B00F 26fa
        BRA    loc_AFCE                 ; B011 20bb

foe15_carrier
        JMP    foe14_carrier            ; B013 7eaf32

* 종류 $13: 수레 위의 소총수. 종류 3처럼 행동하며(조준탄) 자신을 태운 수레를 따라간다
foe13_passenger
        JSR    foe3_aimer               ; B016 bda76f
foe_follow_carrier
        LDA    <<-$0E,X                 ; B019 a612  상태
        BMI    loc_B034                 ; B01B 2b17  죽는 중: 따라가지 않는다
        LDU    <$18,X                   ; B01D ee8818  태운 수레
        LDA    <<-$0C,U                 ; B020 a654  8픽셀 오른쪽
        ADDA   #$08                     ; B022 8b08
        STA    <<-$0C,X                 ; B024 a714
        LDB    <<-$0A,U                 ; B026 e656  24 픽셀 위
        SUBB   #$18                     ; B028 c018
        STB    <<-$0A,X                 ; B02A e716
        LDA    <<-$0E,U                 ; B02C a652  태운 수레가 파괴됨
        BPL    loc_B034                 ; B02E 2a04
        LDA    #$FF                     ; B030 86ff  그러면 승객도 죽는다
        STA    <<-$0E,X                 ; B032 a712
loc_B034
        RTS                             ; B034 39

* 종류 $12: 수레 위의 수류탄병(종류 $0B 의 상태들), 태운 수레를 따라간다
foe12_passenger
        LDU    #foe12_states            ; B035 ceb041
        LSLB                            ; B038 58
        JSR    [B,U]                    ; B039 add5
        BRA    foe_follow_carrier       ; B03B 20dc
        FDB    foe_dying                ; B03D  상태 -2
        FDB    foe_die_start            ; B03F  상태 -1

* 0 시작, 1 던지기
foe12_states
        FDB    foeB_start               ; B041
        FDB    foe12_throw              ; B043

foe12_throw
        JMP    foeB_throw               ; B045 7eaaf2

* 통로 스테이지: 적 탄 기록 12 개를 실행한다
cshots_update
        LDX    #enemy_shots             ; B048 8e1540
        LDA    #$0C                     ; B04B 860c  기록 12개
        STA    <tmp54                   ; B04D 9754
loc_B04F
        LDA    <<-$10,X                 ; B04F a610  상태 바이트
        BEQ    loc_B05B                 ; B051 2708  비어 있음
        LDD    <<-$0F,X                 ; B053 ec11  A = 종류, B = 상태
        LSLA                            ; B055 48
        LDU    #cshot_types             ; B056 ceb065
        JSR    [A,U]                    ; B059 add6
loc_B05B
        LEAX   <$18,X                   ; B05B 308818  다음 기록
        DEC    <tmp54                   ; B05E 0a54
        BNE    loc_B04F                 ; B060 26ed

* 쓰이지 않음: 종류 표의 항목 -1
cshot_none
        RTS                             ; B062 39
        FDB    cshot_none               ; B063

* 통로 스테이지의 탄 종류: 0 플레이어에게 직선, 1 포물선
cshot_types
        FDB    cshot0_straight          ; B065
        FDB    cshot1_lob               ; B067

* 탄 종류 0. +2: b0 표적 높이(실제로는 항상 0), b7 플레이어가 쏠 수 있는 통. 경로의 끝 근처에서만 맞힐 수 있다
cshot0_straight
        LSLB                            ; B069 58
        LDU    #cshot0_states           ; B06A ceb073
        JMP    [B,U]                    ; B06D 6ed5
        FDB    cshot_explode            ; B06F  상태 -2: 폭발
        FDB    eshot_explode            ; B071  상태 -1: 폭발 진행 중

* 0 대기, 1 비행, 2 마지막 프레임들
cshot0_states
        FDB    cshot0_wait              ; B073
        FDB    cshot0_fly               ; B075
        FDB    cshot0_end               ; B077

cshot0_wait
        JSR    obj_animate              ; B079 bdbe39
        DEC    <<5,X                    ; B07C 6a05  날아가기 전의 프레임
        BNE    loc_B082                 ; B07E 2602
        INC    <<-$0E,X                 ; B080 6c12
loc_B082
        RTS                             ; B082 39

cshot0_fly
        JSR    obj_animate              ; B083 bdbe39
        JSR    obj_move                 ; B086 bda75b  일정한 속도
        LDU    #$DEDA                   ; B089 cededa  $E0 을 겨눔: y = $DE 에서 끝, $DA 부터 위험
        LDA    <<2,X                    ; B08C a602  b0: 더 작은 y를 겨눈다
        LSRA                            ; B08E 44
        BCC    loc_B094                 ; B08F 2403
        LDU    #$C0BA                   ; B091 cec0ba  $C0 을 겨눔: $C0 에서 끝, $BA 부터 위험
loc_B094
        LDA    <<2,X                    ; B094 a602  b7: 다른 유형의 탄
        BPL    loc_B09B                 ; B096 2a03
        LDU    #$DED6                   ; B098 ceded6  $DE 에서 끝, $D6 부터 위험
loc_B09B
        STU    <tmp55                   ; B09B df55  tmp55 = 끝, tmp56 = 위험해지는 첫 y
        LDA    <<-$0A,X                 ; B09D a616
        CMPA   <tmp55                   ; B09F 9155
        BCS    loc_B0AA                 ; B0A1 2507
        LDA    #$02                     ; B0A3 8602  2프레임 더
        STA    <<5,X                    ; B0A5 a705
        INC    <<-$0E,X                 ; B0A7 6c12
loc_B0A9
        RTS                             ; B0A9 39
loc_B0AA
        CMPA   <tmp56                   ; B0AA 9156  아직 플레이어 근처가 아님
        BCS    loc_B0A9                 ; B0AC 25fb
        LDA    #$C1                     ; B0AE 86c1  상태 바이트 $C1: 이제부터 맞힐 수 있다
        STA    <<-$10,X                 ; B0B0 a710
        RTS                             ; B0B2 39

cshot0_end
        DEC    <<5,X                    ; B0B3 6a05
        BNE    loc_B0A9                 ; B0B5 26f2
        CLR    <<-$10,X                 ; B0B7 6f10  비어 있음
        RTS                             ; B0B9 39

* 다음 상태로 가고 폭발 스크립트를 시작
cshot_explode
        INC    <<-$0E,X                 ; B0BA 6c12  -2에서 -1로, 포물선 탄이면 2에서 3으로
        LDU    #eshot_explosion_script  ; B0BC ce7090
        JMP    script_set               ; B0BF 7ebe31

* 탄 종류 1: 곡선으로 나는 수류탄. 장갑판이 막고 있을 때(종류 0)와 미로의 마지막 구간(종류 3, 6)에서 던진다
cshot1_lob
        LSLB                            ; B0C2 58
        LDU    #cshot1_states           ; B0C3 ceb0c8
        JMP    [B,U]                    ; B0C6 6ed5

* 0 시작, 1 상승, 2 낙하, 3 폭발
cshot1_states
        FDB    cshot1_start             ; B0C8
        FDB    cshot1_rise              ; B0CA
        FDB    cshot1_fall              ; B0CC
        FDB    eshot_explode            ; B0CE

cshot1_start
        LDA    #$80                     ; B0D0 8680  오르는 동안은 맞힐 수 없다
        STA    <<-$10,X                 ; B0D2 a710
        LDU    #eshot8_script           ; B0D4 ce71e6
        JSR    script_set               ; B0D7 bdbe31
        LDD    #$FE40                   ; B0DA ccfe40  y 속도 -1.75 픽셀: 위로
        STD    ,X                       ; B0DD ed84
        LDD    #$0010                   ; B0DF cc0010  프레임당 1/16 픽셀씩 흐른다
        TST    <<-$0C,X                 ; B0E2 6d14  화면 오른쪽 절반: 오른쪽으로
        BMI    loc_B0EB                 ; B0E4 2b05
        COMA                            ; B0E6 43  왼쪽 절반: 왼쪽으로
        COMB                            ; B0E7 53
        ADDD   #$0001                   ; B0E8 c30001
loc_B0EB
        STD    <<-2,X                   ; B0EB ed1e
        INC    <<-$0E,X                 ; B0ED 6c12  상승
loc_B0EF
        RTS                             ; B0EF 39

cshot1_rise
        JSR    obj_animate              ; B0F0 bdbe39
        LDA    #$08                     ; B0F3 8608  약한 중력 8/256
        JSR    obj_fall                 ; B0F5 bda751
        BCC    loc_B0EF                 ; B0F8 24f5  아직 올라가는 중
        LDA    #$C1                     ; B0FA 86c1  꼭대기 도달: 이제부터 맞힐 수 있다
        STA    <<-$10,X                 ; B0FC a710
        INC    <<-$0E,X                 ; B0FE 6c12
        RTS                             ; B100 39

cshot1_fall
        JSR    obj_animate              ; B101 bdbe39
        LDA    #$28                     ; B104 8628  중력 $28/256
        JSR    obj_fall                 ; B106 bda751
        LDA    #$20                     ; B109 8620  폭발 길이, 32 프레임
        STA    <<5,X                    ; B10B a705
        LDA    <<-$0A,X                 ; B10D a616
        CMPA   #$C8                     ; B10F 81c8  바닥
        BHI    cshot_explode            ; B111 22a7
        RTS                             ; B113 39

* 통로 스테이지: 앞의 보병 기록 8개를 실행한다
cfoes_update
        LDX    #soldiers                ; B114 8e1660
        LDA    #$08                     ; B117 8608  기록 8개
        STA    <tmp58                   ; B119 9758
loc_B11B
        LDA    <<-$10,X                 ; B11B a610  상태 바이트
        BEQ    loc_B12D                 ; B11D 270e
        LDA    <<-$0A,X                 ; B11F a616  지난 프레임의 y를 보관
        STA    <<$0B,X                  ; B121 a70b
        LDU    #cfoe_types              ; B123 ceb147
        LDD    <<-$0F,X                 ; B126 ec11  A = 종류, B = 상태
        LSLA                            ; B128 48
        JSR    [A,U]                    ; B129 add6
        BSR    cfoe_remove_at_side      ; B12B 8d08  통로를 벗어났나?
loc_B12D
        LEAX   <$48,X                   ; B12D 308848  다음 보병
        DEC    <tmp58                   ; B130 0a58
        BNE    loc_B11B                 ; B132 26e7
        RTS                             ; B134 39

* 보병이 통로 안쪽 끝을 벗어나면(x $3C-$A4) 비운다
cfoe_remove_at_side
        LDA    <<-$0C,X                 ; B135 a614
        BPL    loc_B140                 ; B137 2a07
        CMPA   #$A5                     ; B139 81a5  오른쪽 문 너머
        BCS    loc_B146                 ; B13B 2509
        CLR    <<-$10,X                 ; B13D 6f10
        RTS                             ; B13F 39
loc_B140
        CMPA   #$3B                     ; B140 813b  왼쪽 문 너머
        BHI    loc_B146                 ; B142 2202
        CLR    <<-$10,X                 ; B144 6f10
loc_B146
        RTS                             ; B146 39

* 통로 스테이지의 보병 종류, 모두 1과 4에서 관찰: 0 걷고 쏨, 1 점프하고 쏨, 2 다섯 명 무리, 3과 6 걷고 쏨, 4와 7 달리며 통을 굴림, 5 점프, 주황색; 나머지는 보라색
cfoe_types
        FDB    cfoe0_walker             ; B147
        FDB    cfoe1_jumper             ; B149
        FDB    cfoe2_group              ; B14B
        FDB    cfoe3_thrower            ; B14D
        FDB    cfoe4_runner             ; B14F
        FDB    cfoe5_special            ; B151
        FDB    cfoe3_thrower            ; B153
        FDB    cfoe4_runner             ; B155

cfoe0_walker
        LDU    #cfoe0_states            ; B157 ceb161
        LSLB                            ; B15A 58
        JMP    [B,U]                    ; B15B 6ed5
        FDB    cfoe_dying               ; B15D  상태 -2
        FDB    cfoe_die_start           ; B15F  상태 -1

* 0 시작, 1 걸으며 사격
cfoe0_states
        FDB    cfoe_start_walk          ; B161
        FDB    cfoe0_walk               ; B163

cfoe_start_walk
        LDD    #$FE80                   ; B165 ccfe80  왼쪽으로 속도 1.5픽셀

* 입력: D = 왼쪽 속도. 방향 -3 이 오른쪽이면 뒤집는다
cfoe_start_speed
        TST    <<-3,X                   ; B168 6d1d
        BPL    loc_B171                 ; B16A 2a05
        COMA                            ; B16C 43  D의 부호 반전
        COMB                            ; B16D 53
        ADDD   #$0001                   ; B16E c30001
loc_B171
        STD    <<-2,X                   ; B171 ed1e
        LDD    #$0000                   ; B173 cc0000  y 속도 없음
        STD    ,X                       ; B176 ed84
        LDU    #cfoe_walk_script        ; B178 ce70ae
        JSR    script_set               ; B17B bdbe31
        LDA    #$10                     ; B17E 8610  16 프레임 뒤 첫 발
        STA    <<5,X                    ; B180 a705
        INC    <<-$0E,X                 ; B182 6c12  상태 1
        RTS                             ; B184 39

cfoe0_walk
        JSR    cfoe_walk_and_time       ; B185 bdb261  걷기; 캐리 = 타이머가 다 됨
        BCC    aimshot_speed_x1         ; B188 2429
        TSTA                            ; B18A 4d  0 = 옆으로 너무 치우침
        BEQ    loc_B201                 ; B18B 2774
        JSR    eshot_fire               ; B18D bda059  새 탄, Y
        BCC    aimshot_speed_x1         ; B190 2421  없음: 타이머가 한 바퀴 돌아 다음 시도는 256 프레임 뒤. 보병은 그 전에 사라진다(강제로 확인; 플레이에서는 항상 빈 기록이 있었음)
        JSR    cfoe_way_clear           ; B192 bdb565  앞에 무언가 있나?
        BCC    loc_B1B4                 ; B195 241d  막힘: 탄을 포물선으로 던진다
        CLRB                            ; B197 5f  플레이어를 직접 겨눔, 표적 높이 $E0
        STB    <<2,Y                    ; B198 e722

* 탄 Y를 겨누고, 다음 발까지 16 프레임, 탄을 출발시킨다
cfoe_fire_16
        BSR    cshot_aim                ; B19A 8d6a
        LDD    #$1081                   ; B19C cc1081  16 프레임; 상태 바이트 $81: 날지만 아직 맞힐 수 없다

* 입력: A = 다음 발까지의 프레임, B = 탄 Y의 상태 바이트
cfoe_fire_start
        STA    <<5,X                    ; B19F a705
        STB    <<-$10,Y                 ; B1A1 e730  탄이 활성이 된다

* 마지막 조준 계산의 속도를 탄 Y에 복사하고 랭크 배율을 적용한다
eshot_take_aim_speed
        LDD    aim_speed_y              ; B1A3 fc3334  계산의 y 워드가 여기서는 x
        STD    <<-2,Y                   ; B1A6 ed3e
        LDD    aim_speed_x              ; B1A8 fc3336
        STD    ,Y                       ; B1AB eda4
        PSHS   U                        ; B1AD 3440
        BSR    aimshot_scale_speed      ; B1AF 8d0b  랭크가 높을수록 빠르다
        PULS   U                        ; B1B1 3540

aimshot_speed_x1
        RTS                             ; B1B3 39
loc_B1B4
        JSR    cshot_make_lob           ; B1B4 bdb441  보병 위치에 탄 종류 1
        LDB    <<-$0A,X                 ; B1B7 e616  보통의 오프셋이 없는 높이
        STB    <<-$0A,Y                 ; B1B9 e736
        RTS                             ; B1BB 39

* 랭크별 조준탄 속도 배율: 0-3 1, 4-7 1.25, 8-11 1.5, 12-15 2; 통로 스테이지에서는 쓰지 않음
aimshot_scale_speed
        LDA    <stage_type              ; B1BC 96d4
        CMPA   #$05                     ; B1BE 8105  통로: 일정한 속도
        BEQ    aimshot_speed_x1         ; B1C0 27f1
        LDU    #aimshot_scale_table     ; B1C2 ceb1cc
        LDA    <rank                    ; B1C5 9690
        LSRA                            ; B1C7 44  랭크 / 4 를 워드 인덱스로
        ANDA   #$FE                     ; B1C8 84fe
        JMP    [A,U]                    ; B1CA 6ed6

* 인덱스 랭크 / 4
aimshot_scale_table
        FDB    aimshot_speed_x1         ; B1CC
        FDB    aimshot_speed_x5_4       ; B1CE
        FDB    aimshot_speed_x3_2       ; B1D0
        FDB    aimshot_speed_x2         ; B1D2

aimshot_speed_x5_4
        LDD    <<-2,Y                   ; B1D4 ec3e  x 속도 / 4
        ASRA                            ; B1D6 47
        RORB                            ; B1D7 56
        ASRA                            ; B1D8 47
        RORB                            ; B1D9 56
        ADDD   <<-2,Y                   ; B1DA e33e  속도 자체를 더한다
        STD    <<-2,Y                   ; B1DC ed3e
        LDD    ,Y                       ; B1DE eca4  y도 같음
        ASRA                            ; B1E0 47
        RORB                            ; B1E1 56
loc_B1E2
        ASRA                            ; B1E2 47
        RORB                            ; B1E3 56
        ADDD   ,Y                       ; B1E4 e3a4
loc_B1E6
        STD    ,Y                       ; B1E6 eda4
        RTS                             ; B1E8 39

aimshot_speed_x3_2
        LDD    <<-2,Y                   ; B1E9 ec3e  x 속도 / 2 + x 속도
        ASRA                            ; B1EB 47
        RORB                            ; B1EC 56
        ADDD   <<-2,Y                   ; B1ED e33e
        STD    <<-2,Y                   ; B1EF ed3e
        LDD    ,Y                       ; B1F1 eca4  y도 같음
        BRA    loc_B1E2                 ; B1F3 20ed

aimshot_speed_x2
        LDD    <<-2,Y                   ; B1F5 ec3e  x 속도 * 2
        LSLB                            ; B1F7 58
        ROLA                            ; B1F8 49
        STD    <<-2,Y                   ; B1F9 ed3e
        LDD    ,Y                       ; B1FB eca4  y 속도 * 2
        LSLB                            ; B1FD 58
        ROLA                            ; B1FE 49
        BRA    loc_B1E6                 ; B1FF 20e5
loc_B201
        LDA    #$10                     ; B201 8610  16 프레임 뒤 다시 시도
        STA    <<5,X                    ; B203 a705
        RTS                             ; B205 39

* 탄 Y를 보병 X의 총구에 놓고 겨눈다. 탄의 +2, b0-6: 0 또는 1 = 표적 플레이어, 2 이상 = 맞은편에 있는 앞 가장자리의 점; b0 은 표적 높이 $E0 / $C0 선택; b7 = 느린 탄의 스크립트
cshot_aim
        LDA    <<-$0C,X                 ; B206 a614  총구: x + 8, y + 16
        ADDA   #$08                     ; B208 8b08
        LDB    <<-$0A,X                 ; B20A e616
        ADDB   #$10                     ; B20C cb10
        STA    <<-$0C,Y                 ; B20E a734
        STB    <<-$0A,Y                 ; B210 e736
        LDA    <<2,Y                    ; B212 a622  조준 유형
        ANDA   #$7F                     ; B214 847f
        CMPA   #$01                     ; B216 8101
        BHI    loc_B222                 ; B218 2208
        LDU    <<6,Y                    ; B21A ee26  이 표적을 가진 플레이어
        LDA    <<-$0C,U                 ; B21C a654
        ADDA   #$10                     ; B21E 8b10  플레이어의 가운데
        BRA    loc_B235                 ; B220 2013
loc_B222
        LDA    <<-$0C,X                 ; B222 a614  안쪽 벽의 왼쪽 끝 $47 에서의 거리
        SUBA   #$47                     ; B224 8047
        LDB    #$A0                     ; B226 c6a0  * 160
        MUL                             ; B228 3d
        STD    <div_word                ; B229 dd62
        LDD    #$0052                   ; B22B cc0052  / 82: 안쪽 벽에서 앞 가장자리로
        JSR    math_divide              ; B22E bd899c  divide_word
        LDA    <div_word_lo             ; B231 9663
        ADDA   #$30                     ; B233 8b30  앞 가장자리는 $30 에서 시작
loc_B235
        LDB    <<2,Y                    ; B235 e622  b0: 어느 높이인지
        LSRB                            ; B237 54
        BCC    loc_B23E                 ; B238 2404
        LDB    #$C0                     ; B23A c6c0  실행되지 않음: +2의 b0 을 켜는 곳이 없다
        BRA    loc_B240                 ; B23C 2002
loc_B23E
        LDB    #$E0                     ; B23E c6e0
loc_B240
        JSR    foe_aim_at_point         ; B240 bda7fe  속도와 방향
        PSHS   Y,X                      ; B243 3430  탄의 스크립트
        TFR    Y,X                      ; B245 1f21
        LDU    #cshot_small_pic         ; B247 ce717a
        LDA    <<2,X                    ; B24A a602
        LSRA                            ; B24C 44
        BCC    loc_B252                 ; B24D 2403
        LDU    #eshot_large_pic         ; B24F ce7174
loc_B252
        LDA    <<2,X                    ; B252 a602  b7: 느린 탄
        BPL    loc_B25B                 ; B254 2a05
        CLR    <<-$0D,X                 ; B256 6f13
        LDU    #cshot_slow_script       ; B258 ce7220
loc_B25B
        JSR    script_set               ; B25B bdbe31
        PULS   X,Y                      ; B25E 3530
        RTS                             ; B260 39

* 이동, 애니메이션, 타이머 +5 세기. 출력: 캐리 0 = 타이머 진행 중; 캐리 1, A = 0 옆으로 너무 치우침, A = 1 쏘아도 됨
cfoe_walk_and_time
        JSR    obj_move                 ; B261 bda75b
        JSR    obj_animate              ; B264 bdbe39
        DEC    <<5,X                    ; B267 6a05  아직 아님
        BNE    loc_B27D                 ; B269 2612

* 출력: 캐리 1; x가 $4B 와 $95 사이면 A = 1
cfoe_in_front
        LDA    <<-$0C,X                 ; B26B a614
        CMPA   #$95                     ; B26D 8195  너무 오른쪽
        BHI    loc_B279                 ; B26F 2208
        CMPA   #$4B                     ; B271 814b  너무 왼쪽
        BCS    loc_B279                 ; B273 2504
        LDA    #$01                     ; B275 8601  COMB 앞의 LDA: A는 1로 남는다
        COMB                            ; B277 53
        RTS                             ; B278 39
loc_B279
        LDA    #$00                     ; B279 8600
        COMB                            ; B27B 53
        RTS                             ; B27C 39
loc_B27D
        CLRB                            ; B27D 5f  캐리 0: 대기
        RTS                             ; B27E 39

cfoe1_jumper
        LDU    #cfoe1_states            ; B27F ceb289
        LSLB                            ; B282 58
        JMP    [B,U]                    ; B283 6ed5
        FDB    foe_dying                ; B285  상태 -2
        FDB    cfoe_die_start           ; B287  상태 -1

* 0 시작, 1 점프, 2 발사 후 서 있기
cfoe1_states
        FDB    cfoe1_start              ; B289
        FDB    cfoe1_jump               ; B28B
        FDB    cfoe1_stand              ; B28D

cfoe1_start
        LDD    #$FF00                   ; B28F ccff00  프레임당 1픽셀
        TST    <<-3,X                   ; B292 6d1d
        BPL    loc_B29B                 ; B294 2a05  왼쪽으로 간다
        COMA                            ; B296 43  오른쪽으로: 부호 반전
        COMB                            ; B297 53
        ADDD   #$0001                   ; B298 c30001
loc_B29B
        STD    <<-2,X                   ; B29B ed1e
        BSR    cfoe_jump_speed          ; B29D 8d09  점프
        LDU    #cfoe1_jump_script       ; B29F ce70c6
        JSR    script_set               ; B2A2 bdbe31
        INC    <<-$0E,X                 ; B2A5 6c12
        RTS                             ; B2A7 39

cfoe_jump_speed
        LDD    #$FE00                   ; B2A8 ccfe00  y 속도 -2 픽셀
        STD    ,X                       ; B2AB ed84
        RTS                             ; B2AD 39

cfoe1_jump
        JSR    obj_animate              ; B2AE bdbe39
        JSR    foe_fall                 ; B2B1 bda74f  중력
        BCC    loc_B2F2                 ; B2B4 243c  아직 올라가는 중
        LDA    <<-$0A,X                 ; B2B6 a616
        SUBA   #$86                     ; B2B8 8086  바닥 위, y = $82-$8A 인가?
        ADDA   #$04                     ; B2BA 8b04
        CMPA   #$09                     ; B2BC 8109
        BHI    loc_B2F2                 ; B2BE 2232  아니오
        LDU    #cfoe_stand_script       ; B2C0 ce70be
        JSR    script_set               ; B2C3 bdbe31
        LDD    #$8404                   ; B2C6 cc8404  바닥선 y = $84, 4프레임 서 있음
        STA    <<-$0A,X                 ; B2C9 a716
        STB    <<5,X                    ; B2CB e705
        BSR    cfoe_in_front            ; B2CD 8d9c  두 문 사이인가?
        TSTA                            ; B2CF 4d
        BEQ    loc_B2EA                 ; B2D0 2718  아니오: 계속 점프
        JSR    cshot_new_if_clear       ; B2D2 bdb55e  앞에 아무것도 없으면 새 탄
        BCC    loc_B2EA                 ; B2D5 2413
        CLR    <<2,Y                    ; B2D7 6f22  플레이어를 직접 겨눈다
        JSR    cshot_aim                ; B2D9 bdb206
        INC    <<-$0E,X                 ; B2DC 6c12  서 있기
        LDD    #$1881                   ; B2DE cc1881  24 프레임 서 있음
        JMP    cfoe_fire_start          ; B2E1 7eb19f

cfoe1_stand
        DEC    <<5,X                    ; B2E4 6a05
        BNE    loc_B2F2                 ; B2E6 260a
        DEC    <<-$0E,X                 ; B2E8 6a12  상태 1 로 복귀
loc_B2EA
        BSR    cfoe_jump_speed          ; B2EA 8dbc  다음 점프
        LDU    #cfoe1_jump_script       ; B2EC ce70c6
        JSR    script_set               ; B2EF bdbe31
loc_B2F2
        RTS                             ; B2F2 39

* 종류 2: 한 번의 출현이 다섯 명이 되어 한 줄로 달려와 멈추고, 쏘고, 자리를 바꾸고, 쏘고, 떠난다
cfoe2_group
        LDU    #cfoe2_states            ; B2F3 ceb2fd
        LSLB                            ; B2F6 58
        JMP    [B,U]                    ; B2F7 6ed5
        FDB    cfoe_dying               ; B2F9  상태 -2
        FDB    cfoe_die_start           ; B2FB  상태 -1

* 0 시작, 1 첫째 자리로, 2 대기 후 사격, 3 둘째 자리로, 4 대기 후 사격, 5 떠남
cfoe2_states
        FDB    cfoe2_start              ; B2FD
        FDB    cfoe2_to_place1          ; B2FF
        FDB    cfoe2_shoot1             ; B301
        FDB    cfoe2_to_place2          ; B303
        FDB    cfoe2_shoot2             ; B305
        FDB    cfoe2_leave              ; B307

cfoe2_start
        PSHS   X                        ; B309 3410
        BSR    cfoe2_make_five          ; B30B 8d02
        PULS   X,PC                     ; B30D 3590

* 이 기록을 비우고 보병 기록 3-7을 설정한다
cfoe2_make_five
        LDA    #$80                     ; B30F 8680  256 프레임 동안 두 문에서 다른 보병이 나오지 않는다
        STA    spawn_point0_timer       ; B311 b733a5
        STA    spawn_point1_timer       ; B314 b733bd
        LDU    #cfoe2_places_from_left  ; B317 ceb369  왼쪽에서 온 보병
        LDD    #$0120                   ; B31A cc0120  오른쪽으로 1.125 픽셀
        TST    <<-3,X                   ; B31D 6d1d
        BMI    loc_B327                 ; B31F 2b06
        LDU    #cfoe2_places_from_right ; B321 ceb378  오른쪽에서 온 보병
        LDD    #$FEE0                   ; B324 ccfee0  왼쪽으로 1.125 픽셀
loc_B327
        CLR    <<-$10,X                 ; B327 6f10  출현한 기록 자체는 쓰지 않는다
        STD    <tmp55                   ; B329 dd55  속도
        LDX    #soldier3                ; B32B 8e1738  기록 3
        LDA    #$05                     ; B32E 8605  다섯 명
        STA    <tmp54                   ; B330 9754
loc_B332
        LDD    #$C102                   ; B332 ccc102  상태 바이트 $C1, 종류 2
        STD    <<-$10,X                 ; B335 ed10
        LDD    #$0100                   ; B337 cc0100  상태 1, 하위 상태 0
        STD    <<-$0E,X                 ; B33A ed12
        CLRA                            ; B33C 4f  y 속도 없음
        STD    ,X                       ; B33D ed84
        JSR    foe_choose_target        ; B33F bdb82d  표적 플레이어를 고른다
        LDD    <tmp55                   ; B342 dc55
        STD    <<-2,X                   ; B344 ed1e
        LDB    #$84                     ; B346 c684  바닥선
        LDA    ,U+                      ; B348 a6c0  시작 x
        STA    <<-$0C,X                 ; B34A a714
        STB    <<-$0A,X                 ; B34C e716
        LDD    ,U++                     ; B34E ecc1  첫째와 둘째 자리
        STD    <$12,X                   ; B350 ed8812
        PSHS   U                        ; B353 3440
        LDU    #cfoe2_run_script        ; B355 ce709e
        JSR    script_set               ; B358 bdbe31
        PULS   U                        ; B35B 3540
        LEAX   <$48,X                   ; B35D 308848  다음 사람
        DEC    <tmp54                   ; B360 0a54
        BNE    loc_B332                 ; B362 26ce
        RTS                             ; B364 39

* 쓰이지 않음: 아래 두 표의 포인터
cfoe2_place_ptrs
        FDB    cfoe2_places_from_left   ; B365
        FDB    cfoe2_places_from_right  ; B367

* 다섯 명: 시작 x, 첫째 자리, 둘째 자리
cfoe2_places_from_left
        FCB    $48,$76,$8C              ; B369
        FCB    $45,$73,$7E              ; B36C
        FCB    $42,$70,$70              ; B36F
        FCB    $3F,$6D,$62              ; B372
        FCB    $3C,$6A,$54              ; B375

* 오른쪽에서 오는 보병도 같은 형식
cfoe2_places_from_right
        FCB    $98,$6A,$54              ; B378
        FCB    $9B,$6D,$66              ; B37B
        FCB    $9E,$70,$70              ; B37E
        FCB    $A1,$73,$7E              ; B381
        FCB    $A4,$76,$8C              ; B384

cfoe2_to_place1
        JSR    obj_move                 ; B387 bda75b
        JSR    obj_animate              ; B38A bdbe39
        LDA    <<-$0C,X                 ; B38D a614  첫째 자리까지의 거리
        SUBA   <$12,X                   ; B38F a08812
        ADDA   #$02                     ; B392 8b02  2 픽셀 이내
        CMPA   #$05                     ; B394 8105
        BHI    loc_B3A3                 ; B396 220b
        LDA    <$12,X                   ; B398 a68812  정확히 그 자리
        STA    <<-$0C,X                 ; B39B a714
        LDA    #$12                     ; B39D 8612  18 프레임 대기
        STA    <<5,X                    ; B39F a705
        INC    <<-$0E,X                 ; B3A1 6c12
loc_B3A3
        RTS                             ; B3A3 39

cfoe2_shoot1
        DEC    <<5,X                    ; B3A4 6a05
        BNE    loc_B3A3                 ; B3A6 26fb
        JSR    cshot_new_if_clear       ; B3A8 bdb55e  앞에 아무것도 없으면 새 탄
        BCC    loc_B3B4                 ; B3AB 2407
        LDA    #$02                     ; B3AD 8602  앞 가장자리의 맞은편 점을 겨눈다
        STA    <<2,Y                    ; B3AF a722
        JSR    cfoe_fire_16             ; B3B1 bdb19a
loc_B3B4
        INC    <<-$0E,X                 ; B3B4 6c12  둘째 자리로 간다
        BSR    cfoe2_turn_to_place2     ; B3B6 8d01
        RTS                             ; B3B8 39

* 둘째 자리로 향하는 속도와 방향을 정한다
* 자리가 같으면(가운데 사람, $70 과 $70): 속도는 왼쪽, 방향은 오른쪽. 보이는 영향 없음: 왼쪽으로 떠나고 스크립트에는 방향이 없다
cfoe2_turn_to_place2
        LDA    <<-$0C,X                 ; B3B9 a614
        CMPA   <$13,X                   ; B3BB a18813
        BEQ    loc_B3D5                 ; B3BE 2715  이미 그 자리에 있음
        BHI    loc_B3CC                 ; B3C0 220a
        LDD    #$0140                   ; B3C2 cc0140  오른쪽으로 1.25 픽셀
loc_B3C5
        STD    <<-2,X                   ; B3C5 ed1e
        LDA    #$80                     ; B3C7 8680  방향 오른쪽
loc_B3C9
        STA    <<-3,X                   ; B3C9 a71d
        RTS                             ; B3CB 39
loc_B3CC
        LDD    #$FEC0                   ; B3CC ccfec0  왼쪽으로 1.25 픽셀
        STD    <<-2,X                   ; B3CF ed1e
        LDA    #$04                     ; B3D1 8604  방향 왼쪽
        BRA    loc_B3C9                 ; B3D3 20f4
loc_B3D5
        LDD    #$FEC0                   ; B3D5 ccfec0
        BRA    loc_B3C5                 ; B3D8 20eb

cfoe2_to_place2
        JSR    obj_move                 ; B3DA bda75b
        JSR    obj_animate              ; B3DD bdbe39
        LDA    <<-$0C,X                 ; B3E0 a614  둘째 자리까지의 거리
        SUBA   <$13,X                   ; B3E2 a08813
        ADDA   #$02                     ; B3E5 8b02  2 픽셀 이내
        CMPA   #$05                     ; B3E7 8105
        BHI    loc_B3F7                 ; B3E9 220c
        LDA    <$13,X                   ; B3EB a68813  정확히 그 자리
        STA    <<-$0C,X                 ; B3EE a714
        LDD    #$2800                   ; B3F0 cc2800  40 프레임 대기
        STD    <<5,X                    ; B3F3 ed05
        INC    <<-$0E,X                 ; B3F5 6c12
loc_B3F7
        RTS                             ; B3F7 39

cfoe2_shoot2
        DEC    <<5,X                    ; B3F8 6a05
        BNE    loc_B3F7                 ; B3FA 26fb
        JSR    cshot_new_if_clear       ; B3FC bdb55e  앞에 아무것도 없으면 새 탄
        BCC    loc_B408                 ; B3FF 2407
        LDA    #$02                     ; B401 8602  맞은편 점을 겨눈다
        STA    <<2,Y                    ; B403 a722
        JSR    cfoe_fire_16             ; B405 bdb19a
loc_B408
        INC    <<-$0E,X                 ; B408 6c12  떠남
        RTS                             ; B40A 39

cfoe2_leave
        JSR    obj_animate              ; B40B bdbe39
        JSR    obj_move                 ; B40E bda75b  마지막 방향으로, 옆 검사가 비울 때까지
        RTS                             ; B411 39

cfoe3_thrower
        LDU    #cfoe3_states            ; B412 ceb41c
        LSLB                            ; B415 58
        JMP    [B,U]                    ; B416 6ed5
        FDB    cfoe_dying               ; B418  상태 -2
        FDB    cfoe_die_start           ; B41A  상태 -1

* 0 시작, 1 걸으며 12 프레임마다 사격
cfoe3_states
        FDB    cfoe3_start              ; B41C
        FDB    cfoe3_walk               ; B41E

cfoe3_start
        JMP    cfoe_start_walk          ; B420 7eb165

cfoe3_walk
        JSR    cfoe_walk_and_time       ; B423 bdb261  캐리 = 타이머가 다 됨
        BCC    loc_B45F                 ; B426 2437
        TSTA                            ; B428 4d  0 = 옆으로 너무 치우침
        BEQ    loc_B460                 ; B429 2735
        JSR    cshot_new_if_clear       ; B42B bdb55e  앞에 아무것도 없으면 새 탄
        BCC    loc_B460                 ; B42E 2430
        LDA    maze_view                ; B430 b63b1a  방의 맵 코드
        CMPA   #$0B                     ; B433 810b  방 $0B
        BNE    loc_B452                 ; B435 261b
        LDU    <<6,Y                    ; B437 ee26  쓰이지 않음
        LDA    <p1_lives                ; B439 9681  두 플레이어의 목숨 합계
        ADDA   <p2_lives                ; B43B 9b8d
        CMPA   #$02                     ; B43D 8102  2 미만: 직선탄; 2 이상: 포물선, +5는 0으로 남음(두 번째 발 없음)
        BCS    loc_B452                 ; B43F 2511

* 탄 Y를 보병 X 총구의 포물선 탄(종류 1)으로 만든다
cshot_make_lob
        LDB    #$01                     ; B441 c601
        STB    <<-$0F,Y                 ; B443 e731  유형 1
        LDA    <<-$0C,X                 ; B445 a614  x + 8
        ADDA   #$08                     ; B447 8b08
        LDB    <<-$0A,X                 ; B449 e616  y + 16
        ADDB   #$10                     ; B44B cb10
        STA    <<-$0C,Y                 ; B44D a734
        STB    <<-$0A,Y                 ; B44F e736
        RTS                             ; B451 39
loc_B452
        LDA    #$02                     ; B452 8602  앞 가장자리의 맞은편 점을 겨눈다
        STA    <<2,Y                    ; B454 a722
        JSR    cshot_aim                ; B456 bdb206
        LDD    #$0C81                   ; B459 cc0c81  12 프레임 뒤 다음 발
        JSR    cfoe_fire_start          ; B45C bdb19f
loc_B45F
        RTS                             ; B45F 39
loc_B460
        LDA    #$0C                     ; B460 860c  12 프레임 뒤 다시 시도
        STA    <<5,X                    ; B462 a705
        RTS                             ; B464 39

* 모든 통로 보병의 상태 -1: 위로 튕김; 다음 상태 -2
cfoe_die_start
        LDU    #cfoe_die_script         ; B465 ce70e4
        JSR    script_set               ; B468 bdbe31
        LDD    #$FDC0                   ; B46B ccfdc0  y 속도 -2.25: 위로
        STD    ,X                       ; B46E ed84
        LDD    #$FFC0                   ; B470 ccffc0  왼쪽으로 1/4픽셀
        STD    <<-2,X                   ; B473 ed1e
        LDD    #$301A                   ; B475 cc301a  48 프레임 뒤 비움, 26 동안 떨어짐
        STD    <<5,X                    ; B478 ed05
        DEC    <<-$0E,X                 ; B47A 6a12  상태 -2
loc_B47C
        RTS                             ; B47C 39

* 상태 -2: 낙하. 통로 옆에 닿거나 시간이 다 되면 기록을 비운다
cfoe_dying
        LDA    <<-$0C,X                 ; B47D a614
        BPL    loc_B489                 ; B47F 2a08
        CMPA   #$9D                     ; B481 819d  오른쪽 경계 $9D
        LBCC   foe_free                 ; B483 1024ef8b
        BRA    loc_B48F                 ; B487 2006
loc_B489
        CMPA   #$43                     ; B489 8143  왼쪽 경계 $43
        LBLS   foe_free                 ; B48B 1023ef83
loc_B48F
        JSR    obj_animate              ; B48F bdbe39
        DEC    <<5,X                    ; B492 6a05
        LBEQ   foe_free                 ; B494 1027ef7a  시간이 다 됨
        DEC    <<6,X                    ; B498 6a06
        BMI    loc_B47C                 ; B49A 2be0  가만히 누워 있음
        JMP    foe_fall                 ; B49C 7ea74f  떨어짐

cfoe4_runner
        LDU    #cfoe4_states            ; B49F ceb4a9
        LSLB                            ; B4A2 58
        JMP    [B,U]                    ; B4A3 6ed5
        FDB    foe_dying                ; B4A5  상태 -2
        FDB    cfoe_die_start           ; B4A7  상태 -1

* 0 시작, 1 달리며 물체를 내보냄
cfoe4_states
        FDB    cfoe4_start              ; B4A9
        FDB    cfoe4_run                ; B4AB

cfoe4_start
        LDD    #$FE00                   ; B4AD ccfe00  프레임당 2픽셀
        JMP    cfoe_start_speed         ; B4B0 7eb168

cfoe4_run
        JSR    cfoe_walk_and_time       ; B4B3 bdb261
        BCC    loc_B4E1                 ; B4B6 2429
        TSTA                            ; B4B8 4d  0 = 옆으로 너무 치우침
        LBEQ   loc_B4E2                 ; B4B9 10270025
        BSR    cshot_new_shootable      ; B4BD 8d28  마지막 탄 기록 4개 중 하나
        BCC    loc_B4E1                 ; B4BF 2420
        LDA    #$82                     ; B4C1 8682  맞은편 점, 느린 유형(b7)
        STA    <<2,Y                    ; B4C3 a722
        JSR    cshot_aim                ; B4C5 bdb206
        LDD    #$0A81                   ; B4C8 cc0a81  10 프레임 뒤 다음 것
        STA    <<5,X                    ; B4CB a705
        STB    <<-$10,Y                 ; B4CD e730
        LDD    aim_speed_y              ; B4CF fc3334  조준 계산의 속도 / 4
        ASRA                            ; B4D2 47
        RORB                            ; B4D3 56
        ASRA                            ; B4D4 47
        RORB                            ; B4D5 56
        STD    <<-2,Y                   ; B4D6 ed3e
        LDD    aim_speed_x              ; B4D8 fc3336  y도 같음
        ASRA                            ; B4DB 47
        RORB                            ; B4DC 56
        ASRA                            ; B4DD 47
        RORB                            ; B4DE 56
        STD    ,Y                       ; B4DF eda4
loc_B4E1
        RTS                             ; B4E1 39
loc_B4E2
        LDA    #$0A                     ; B4E2 860a  10 프레임 뒤 다시 시도
        STA    <<5,X                    ; B4E4 a705
        RTS                             ; B4E6 39

* 플레이어가 쏠 수 있는 기록을 얻는다. 출력: 캐리 1 = Y가 그 기록, 0 = 막혔거나 빈 기록 없음
cshot_new_shootable
        JSR    cfoe_way_clear           ; B4E7 bdb565
        BCC    loc_B4E1                 ; B4EA 24f5  막힘
        LDY    #enemy_shots_last4       ; B4EC 108e1600  기록 8-11 만
        LDA    #$04                     ; B4F0 8604
        JMP    loc_A073                 ; B4F2 7ea073  eshot_fire 의 안쪽

* 종류 5: 종류 1처럼 점프하지만 쏘지 않는다. 색 1의 핵이 있는 방마다 한 번 나온다
cfoe5_special
        LDU    #cfoe5_states            ; B4F5 ceb511
        LSLB                            ; B4F8 58
        JSR    [B,U]                    ; B4F9 add5
        LDA    <<-7,X                   ; B4FB a619  스프라이트 색은 -7의 상위 니블
        LDB    <<-$0E,X                 ; B4FD e612
        BPL    loc_B506                 ; B4FF 2a05  살아 있음
        ANDA   #$0F                     ; B501 840f  죽는 중: 색 0
        STA    <<-7,X                   ; B503 a719
        RTS                             ; B505 39
loc_B506
        ANDA   #$0F                     ; B506 840f
        ORA    #$10                     ; B508 8a10  색 1
        STA    <<-7,X                   ; B50A a719
loc_B50C
        RTS                             ; B50C 39
        FDB    cfoe_dying               ; B50D  상태 -2
        FDB    cfoe_die_start           ; B50F  상태 -1

* 0 시작, 1 점프, 2 서 있기
cfoe5_states
        FDB    cfoe1_start              ; B511
        FDB    cfoe5_jump               ; B513
        FDB    cfoe1_stand              ; B515

cfoe5_jump
        JSR    obj_animate              ; B517 bdbe39
        JSR    foe_fall                 ; B51A bda74f  중력
        BCC    loc_B50C                 ; B51D 24ed
        LDA    <<-$0A,X                 ; B51F a616
        SUBA   #$86                     ; B521 8086  바닥 위인가?
        ADDA   #$04                     ; B523 8b04
        CMPA   #$09                     ; B525 8109
        BHI    loc_B50C                 ; B527 22e3  아니오
        LDU    #cfoe_stand_script       ; B529 ce70be
        JSR    script_set               ; B52C bdbe31
        LDD    #$8410                   ; B52F cc8410  바닥선, 16 프레임 서 있음
        STA    <<-$0A,X                 ; B532 a716
        STB    <<5,X                    ; B534 e705
        INC    <<-$0E,X                 ; B536 6c12
        RTS                             ; B538 39

* 통로 보스의 끝: 쏠 수 있는 물체(기록 8-11)를 폭발시킨다
cshots_blow_up
        LDU    #enemy_shots_last4       ; B539 ce1600
        LDA    #$04                     ; B53C 8604
        STA    <tmp54                   ; B53E 9754
loc_B540
        LDA    <<-$10,U                 ; B540 a650  활성인가?
        BPL    loc_B556                 ; B542 2a12
        LDD    #$FE00                   ; B544 ccfe00  상태 -2: 폭발을 시작한다
        STD    <<-$0E,U                 ; B547 ed52
        LDA    #$20                     ; B549 8620  32프레임
        STA    <<5,U                    ; B54B a745
        PSHS   U                        ; B54D 3440
        LDB    #$15                     ; B54F c615
        JSR    sound_request            ; B551 bd89a3
        PULS   U                        ; B554 3540
loc_B556
        LEAU   <$18,U                   ; B556 33c818  다음 기록
        DEC    <tmp54                   ; B559 0a54
        BNE    loc_B540                 ; B55B 26e3
loc_B55D
        RTS                             ; B55D 39

* 앞에 무언가 서 있지 않으면 보병 X의 새 탄 Y. 출력: 캐리 1 = 탄을 만듦
cshot_new_if_clear
        BSR    cfoe_way_clear           ; B55E 8d05
        BCC    loc_B55D                 ; B560 24fb  막힘
        JMP    eshot_fire               ; B562 7ea059

* 출력: 캐리 0 = 종류 $1E 의 물체가 보병 X 앞에 있음, 캐리 1 = 비어 있음. U는 유지
cfoe_way_clear
        PSHS   U                        ; B565 3440
        BSR    cfoe_way_clear_u         ; B567 8d02
        PULS   U,PC                     ; B569 35c0

cfoe_way_clear_u
        LDU    #enemies                 ; B56B ce19c0  스테이지 물체 기록을 하나씩 건너 6개
        LDA    #$06                     ; B56E 8606
loc_B570
        LDB    <<-$10,U                 ; B570 e650
        BEQ    loc_B588                 ; B572 2714
        LDB    <<-$0F,U                 ; B574 e651  유형
        CMPB   #$1E                     ; B576 c11e  장갑판
        BNE    loc_B588                 ; B578 260e
        LDB    <<-$0C,X                 ; B57A e614  보병의 가운데
        ADDB   #$10                     ; B57C cb10
        SUBB   <<9,U                    ; B57E e049  물체의 가운데
        ADDB   #$0D                     ; B580 cb0d  13 픽셀 이내
        CMPB   #$1B                     ; B582 c11b
        BHI    loc_B588                 ; B584 2202
        CLRB                            ; B586 5f  막힘
        RTS                             ; B587 39
loc_B588
        LEAU   <$30,U                   ; B588 33c830  기록 두 개 뒤로
        DECA                            ; B58B 4a
        BNE    loc_B570                 ; B58C 26e2
        COMB                            ; B58E 53  아무것도 찾지 못함
        RTS                             ; B58F 39

* 종류 $20: 고정된 높이로 달려와 표적이 x로 16 픽셀 이내면 뛰어내린다. 관찰: 밝은색 병사, 스테이지 5
foe20_diver
        LDU    #foe20_states            ; B590 ceb59a
        LSLB                            ; B593 58
        JMP    [B,U]                    ; B594 6ed5
        FDB    foe_dying                ; B596  상태 -2
        FDB    foe_die_start            ; B598  상태 -1

* 0 시작, 1 동작
foe20_states
        FDB    foe20_start              ; B59A
        FDB    foe20_work               ; B59C

* 종류 $21 의 시작이기도 하다
foe20_start
        LDD    #$0140                   ; B59E cc0140  프레임당 1.25 픽셀
        TST    <<-3,X                   ; B5A1 6d1d
        BMI    loc_B5A8                 ; B5A3 2b03
        LDD    #$FEC0                   ; B5A5 ccfec0  왼쪽으로
loc_B5A8
        STD    <<-2,X                   ; B5A8 ed1e
        LDD    #$0000                   ; B5AA cc0000  y 속도 없음
        STD    ,X                       ; B5AD ed84
        STA    <$32,X                   ; B5AF a78832  +$32 = 0: 부분 3의 h 속도 상위 바이트. 이 보병은 쓰지 않는다
        LDU    #foe20_run_script        ; B5B2 ce7236
        JSR    script_set               ; B5B5 bdbe31
        CLRA                            ; B5B8 4f
        STA    <<8,X                    ; B5B9 a708  부분 2와 3은 맞지 않는다
        STA    <$20,X                   ; B5BB a78820
        INC    <<-$0E,X                 ; B5BE 6c12  상태 1
        CLR    <<-$0D,X                 ; B5C0 6f13
        RTS                             ; B5C2 39

foe20_work
        LDA    <<-$0D,X                 ; B5C3 a613
        LSLA                            ; B5C5 48
        LDU    #foe20_substates         ; B5C6 ceb5cb
        JMP    [A,U]                    ; B5C9 6ed6

* 0 달리기, 1 뛰어내리기
foe20_substates
        FDB    foe20_run                ; B5CB
        FDB    foe20_fall               ; B5CD

foe20_run
        JSR    obj_animate              ; B5CF bdbe39
        JSR    obj_move                 ; B5D2 bda75b
        LDU    <<9,X                    ; B5D5 ee09  그 표적
        LDA    <<-$0C,X                 ; B5D7 a614
        SUBA   <<-$0C,U                 ; B5D9 a054  x 거리
        ADDA   #$10                     ; B5DB 8b10
        CMPA   #$21                     ; B5DD 8121  16 픽셀 이내?
        BHI    loc_B601                 ; B5DF 2220  아니오
        LDU    #$0080                   ; B5E1 ce0080  프레임당 반 픽셀, 같은 방향
        LDA    <<-3,X                   ; B5E4 a61d
        BMI    loc_B5EB                 ; B5E6 2b03
        LDU    #$FF80                   ; B5E8 ceff80  -0.5픽셀
loc_B5EB
        STU    <<-2,X                   ; B5EB ef1e
        LDD    #$FE00                   ; B5ED ccfe00  2픽셀로 위로
        STD    ,X                       ; B5F0 ed84
        LDU    #foe20_jump_script       ; B5F2 ce7258
        JSR    script_set               ; B5F5 bdbe31
        LDA    #$80                     ; B5F8 8680  부분 2와 3이 활성이 된다
        STA    <<8,X                    ; B5FA a708
        STA    <$20,X                   ; B5FC a78820
        INC    <<-$0D,X                 ; B5FF 6c13  점프
loc_B601
        RTS                             ; B601 39

foe20_fall
        JSR    obj_animate              ; B602 bdbe39
        LDA    #$20                     ; B605 8620  중력 $20/256, 경계 검사가 비울 때까지
        JSR    obj_fall                 ; B607 bda751
        RTS                             ; B60A 39

* 종류 $21: 달려와 표적 근처에서 멈추고, 표적을 훑는 탄 3발을 쏘고 계속 달린다. 관찰: 빨간 병사, 스테이지 5
foe21_three_shots
        LDU    #foe21_states            ; B60B ceb615
        LSLB                            ; B60E 58
        JMP    [B,U]                    ; B60F 6ed5
        FDB    foe_dying                ; B611  상태 -2
        FDB    foe_die_start            ; B613  상태 -1

* 0 시작, 1 동작
foe21_states
        FDB    foe21_start              ; B615
        FDB    foe21_work               ; B617

foe21_start
        LDA    #$03                     ; B619 8603  탄 3 개
        STA    <<6,X                    ; B61B a706
        JSR    foe20_start              ; B61D bdb59e  종류 $20 과 같음
        LDU    #foe21_run_script        ; B620 ce7270
        JMP    script_set               ; B623 7ebe31

foe21_work
        LDA    <<-$0D,X                 ; B626 a613
        LSLA                            ; B628 48
        LDU    #foe21_substates         ; B629 ceb62e
        JMP    [A,U]                    ; B62C 6ed6

* 0 달리기, 1 대기 후 발사, 2 발사 후, 3 계속 달리기
foe21_substates
        FDB    foe21_run                ; B62E
        FDB    foe21_fire               ; B630
        FDB    foe21_after_shot         ; B632
        FDB    foe21_leave              ; B634

foe21_run
        JSR    obj_animate              ; B636 bdbe39
        JSR    obj_move                 ; B639 bda75b
        LDU    #$3871                   ; B63C ce3871  오프셋과 폭: 56 픽셀 이내에서 멈춘다
        LDA    <<-$0A,X                 ; B63F a616
        CMPA   #$60                     ; B641 8160  화면 위쪽인가?
        BCS    loc_B648                 ; B643 2503
        LDU    #$2041                   ; B645 ce2041  더 아래: 32 픽셀 이내
loc_B648
        STU    <tmp54                   ; B648 df54
        LDU    <<9,X                    ; B64A ee09  그 표적
        LDA    <<-$0C,U                 ; B64C a654
        SUBA   <<-$0C,X                 ; B64E a014  x 거리
        ADDA   <tmp54                   ; B650 9b54
        CMPA   <tmp55                   ; B652 9155
        BHI    loc_B669                 ; B654 2213  너무 멂
        LDB    #$20                     ; B656 c620  첫 발은 표적보다 32 픽셀 뒤
        LDA    <<-3,X                   ; B658 a61d
        BPL    loc_B65D                 ; B65A 2a01  왼쪽으로 달림: 표적의 오른쪽
        NEGB                            ; B65C 50  오른쪽으로 달림: 표적의 왼쪽
loc_B65D
        ADDB   <<-$0C,U                 ; B65D eb54
        ADDB   #$10                     ; B65F cb10  플레이어의 가운데
        STB    <<7,X                    ; B661 e707  +7 = 표적 점의 x
        LDB    #$08                     ; B663 c608  8프레임 뒤 발사
        STB    <<5,X                    ; B665 e705
        INC    <<-$0D,X                 ; B667 6c13
loc_B669
        RTS                             ; B669 39

foe21_fire
        DEC    <<5,X                    ; B66A 6a05
        BNE    loc_B669                 ; B66C 26fb
        JSR    eshot_fire               ; B66E bda059  새 탄, Y
        BCC    loc_B6A7                 ; B671 2434  없음: 탄 없이 계속
        CLRA                            ; B673 4f  aim_velocity 용 뱅크 0
        STA    IO_BANKSWITCH            ; B674 b77000
        LDA    <<7,X                    ; B677 a607  표적 점: x = +7, y = $D8
        LDB    #$D8                     ; B679 c6d8
        TFR    D,U                      ; B67B 1f03
        LDA    <<-$0C,X                 ; B67D a614  총구
        ADDA   #$10                     ; B67F 8b10
        LDB    <<-$0A,X                 ; B681 e616
        ADDB   #$0F                     ; B683 cb0f
        STA    <<-$0C,Y                 ; B685 a734
        STB    <<-$0A,Y                 ; B687 e736
        JSR    aim_velocity             ; B689 bd74f7  속도
        JSR    eshot_take_aim_speed     ; B68C bdb1a3  랭크 배율 적용
        LDD    <<-2,Y                   ; B68F ec3e  * 0.75: 1/2 ...
        ASRA                            ; B691 47
        RORB                            ; B692 56
        STD    <tmp54                   ; B693 dd54
        ASRA                            ; B695 47  ... + 1/4
        RORB                            ; B696 56
        ADDD   <tmp54                   ; B697 d354
        STD    <<-2,Y                   ; B699 ed3e
        LDD    ,Y                       ; B69B eca4  y도 같음
        ASRA                            ; B69D 47
        RORB                            ; B69E 56
        STD    <tmp54                   ; B69F dd54
        ASRA                            ; B6A1 47
        RORB                            ; B6A2 56
        ADDD   <tmp54                   ; B6A3 d354
        STD    ,Y                       ; B6A5 eda4  y 속도
loc_B6A7
        LDU    #foe21_fire_script       ; B6A7 ce728e
        JSR    script_set               ; B6AA bdbe31
        LDA    #$16                     ; B6AD 8616  22프레임
        STA    <<5,X                    ; B6AF a705
        INC    <<-$0D,X                 ; B6B1 6c13
loc_B6B3
        RTS                             ; B6B3 39

foe21_after_shot
        JSR    obj_animate              ; B6B4 bdbe39
        DEC    <<5,X                    ; B6B7 6a05
        BNE    loc_B6B3                 ; B6B9 26f8
        DEC    <<6,X                    ; B6BB 6a06  남은 발수
        BNE    loc_B6C8                 ; B6BD 2609
        LDU    #foe21_run_script        ; B6BF ce7270
        JSR    script_set               ; B6C2 bdbe31
        INC    <<-$0D,X                 ; B6C5 6c13  계속 달린다
        RTS                             ; B6C7 39
loc_B6C8
        LDB    #$20                     ; B6C8 c620  다음 표적 점은 32 픽셀 더 앞
        LDA    <<-3,X                   ; B6CA a61d
        BMI    loc_B6CF                 ; B6CC 2b01  보는 방향으로
        NEGB                            ; B6CE 50
loc_B6CF
        ADDB   <<7,X                    ; B6CF eb07
        STB    <<7,X                    ; B6D1 e707
        LDA    #$14                     ; B6D3 8614  20 프레임 뒤 다음 발
        STA    <<5,X                    ; B6D5 a705
        DEC    <<-$0D,X                 ; B6D7 6a13  발사 상태로 복귀
        RTS                             ; B6D9 39

foe21_leave
        JSR    obj_animate              ; B6DA bdbe39
        JMP    obj_move                 ; B6DD 7ea75b

* 탄 종류 $0B, 큰 물체가 쏨: 랭크를 그 물체가 시작된 때부터 센 조준탄, 최소 10
eshotB_aimed_big
        LDA    <rank                    ; B6E0 9690  랭크는 이 호출 동안만 바꾼다
        PSHS   A                        ; B6E2 3402
        LDB    boss_level               ; B6E4 f61d87  물체가 시작된 때의 랭크
        CMPB   #$0A                     ; B6E7 c10a
        BCC    loc_B6ED                 ; B6E9 2402
        LDB    #$0A                     ; B6EB c60a  최소 10
loc_B6ED
        STB    <tmp54                   ; B6ED d754
        SUBA   boss_level               ; B6EF b01d87  그 뒤로 오른 만큼 ...
        ADDA   <tmp54                   ; B6F2 9b54  ... 거기에 더한다
        STA    <rank                    ; B6F4 9790
        BSR    eshot_aimed              ; B6F6 8d05  탄을 실행
        PULS   A                        ; B6F8 3502  실제 랭크로 복귀
        STA    <rank                    ; B6FA 9790
        RTS                             ; B6FC 39

* 상태 0: 속도 워드에 저장된 점(-2 = x, -1 = y)을 겨눈 뒤 직선으로 난다. 탄 종류 -1은 여기로 바로 온다
eshot_aimed
        LDA    <<-$0E,X                 ; B6FD a612
        BNE    loc_B739                 ; B6FF 2638  이미 날고 있음
        LDU    #eshot_aimed_script      ; B701 ce67e2
        JSR    script_set               ; B704 bdbe31
        CLRA                            ; B707 4f  aim_velocity 용 뱅크 0
        STA    IO_BANKSWITCH            ; B708 b77000
        INC    <<-$0E,X                 ; B70B 6c12
        LDU    <<-2,X                   ; B70D ee1e  표적 점
        LDA    <<-$0C,X                 ; B70F a614  자기 위치
        ADDA   #$08                     ; B711 8b08
        LDB    <<-$0A,X                 ; B713 e616
        PSHS   X                        ; B715 3410
        TFR    X,Y                      ; B717 1f12  Y = 탄
        JSR    aim_velocity             ; B719 bd74f7
        JSR    eshot_take_aim_speed     ; B71C bdb1a3  속도, 랭크 배율 적용
        LDD    <<-2,Y                   ; B71F ec3e
        TST    <<-$0F,Y                 ; B721 6d31  종류 -1: * 2, 아니면 * 1.5
        BMI    loc_B727                 ; B723 2b02
        ASRA                            ; B725 47  그 절반
        RORB                            ; B726 56
loc_B727
        ADDD   <<-2,Y                   ; B727 e33e
        STD    <<-2,Y                   ; B729 ed3e
        LDD    ,Y                       ; B72B eca4  y도 같음
        TST    <<-$0F,Y                 ; B72D 6d31
        BMI    loc_B733                 ; B72F 2b02
        ASRA                            ; B731 47
        RORB                            ; B732 56
loc_B733
        ADDD   ,Y                       ; B733 e3a4
        STD    ,Y                       ; B735 eda4
        PULS   X,PC                     ; B737 3590
loc_B739
        JSR    obj_animate              ; B739 bdbe39  애니메이션
        JMP    obj_move                 ; B73C 7ea75b  일정한 속도
