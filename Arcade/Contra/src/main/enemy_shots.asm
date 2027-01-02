* enemy_shots - 시작 주소 $A02E
* 적 탄: 포물선, 직선, 유도, 큰 탄.

* 프레임마다 한 번: 스테이지의 적 생성기, 모든 보병(X = $1660), 모든 적 탄(X = $1540)을 실행한다.
* 여기서 쓰는 기록 오프셋, X = 가운데: -$10 상태 바이트(b7 표시됨, b6 명중시키거나 맞을 수 있음, 0 빈 기록), -$0F 종류, -$0E 상태, -$0D 하위 상태,
* -$0C/-$0B x 워드, -$0A/-9 y 워드(y는 아래로 증가), -8/-7 스프라이트 코드, -6 스크립트 포인터, -4 스크립트 타이머, -3 방향,
* -2 x 속도, 0 y 속도(부호 있음, 프레임당 1/256 픽셀), +3 스프라이트 속성(b0 = y의 비트 8), +4 스크립트 유형, +5 타이머, +6 카운터 또는 포인터.
foes_update
        LDA    #$0A                     ; A02E 860a  뱅크 A에 스크립트가 있다. 생성기도 목록을 거기서 읽는다
        STA    IO_BANKSWITCH            ; A030 b77000
        JSR    spawn_update             ; A033 bdb9b7  스테이지 종류별 생성기
        LDU    #foes_update_table       ; A036 cea03e
        LDA    <stage_type              ; A039 96d4
        LSLA                            ; A03B 48
        JMP    [A,U]                    ; A03C 6ed6  나머지도 스테이지 종류별

* 인덱스 = stage_type (0-5)
foes_update_table
        FDB    foes_update_normal       ; A03E
        FDB    foes_update_normal       ; A040
        FDB    foes_update_normal       ; A042
        FDB    foes_update_normal       ; A044
        FDB    foes_update_normal       ; A046
        FDB    foes_update_type5        ; A048

* 스테이지 종류 5는 적과 탄 루틴이 따로 있다
foes_update_type5
        JSR    cfoes_update             ; A04A bdb114  적 8개, 종류는 $B147
        JMP    cshots_update            ; A04D 7eb048  탄 12 개, 종류는 $B065

* 스테이지 종류 0-4
foes_update_normal
        JSR    penalty_shots            ; A050 bdb73f  stage_time >= $39 부터 128 프레임마다: 양쪽에서 종류 -1 탄
        JSR    foe_run_all              ; A053 bda3a8  보병 10 개
        JMP    eshots_update            ; A056 7ea121  다음은 탄 12 개

* 적 탄을 만든다. 입력: X = 쏘는 쪽(-3 방향, +9 표적 기록). 출력: 캐리 1이고 Y = 새 탄, 캐리 0 = 없음.
* 탄은 종류 0(직선, 수평, 프레임당 2.25 픽셀에 랭크 배율). 종류, 위치, 속도는 호출한 쪽이 나중에 바꾼다.
eshot_fire
        LDA    <<-$0C,X                 ; A059 a614  화면 가장자리에서 바깥쪽으로는 쏘지 않는다
        ADDA   #$10                     ; A05B 8b10
        LDB    <<-3,X                   ; A05D e61d  방향의 b7 = 오른쪽(+x)을 봄
        BMI    loc_A067                 ; A05F 2b06
        CMPA   #$30                     ; A061 8130  왼쪽을 봄: x + 16 이 $30 보다 커야 한다
        BHI    loc_A06D                 ; A063 2208
        BRA    loc_A06B                 ; A065 2004
loc_A067
        CMPA   #$C0                     ; A067 81c0  오른쪽을 봄: x + 16 이 $C0 보다 작아야 한다
        BCS    loc_A06D                 ; A069 2502
loc_A06B
        CLRB                            ; A06B 5f  캐리 0: 쏘지 않음
        RTS                             ; A06C 39
loc_A06D
        LDY    #enemy_shots             ; A06D 108e1540
        LDA    #$08                     ; A071 8608  기록 12 개 중 앞의 8개만
loc_A073
        STA    <tmp57                   ; A073 9757
loc_A075
        LDA    <<-$10,Y                 ; A075 a630
        BNE    loc_A0BF                 ; A077 2646  0 = 빈 기록
        LDD    #$C186                   ; A079 ccc186  상태 바이트 $C1: 표시됨, 위험함. 속성 $86
        STA    <<-$10,Y                 ; A07C a730
        STB    <<3,Y                    ; A07E e723
        LDD    <<9,X                    ; A080 ec09  쏘는 쪽의 표적을 ...
        STD    <<6,Y                    ; A082 ed26  ... 탄에 넣어 둔다(+6)
        PSHS   U,Y,X                    ; A084 3470
        BSR    eshot_set_muzzle         ; A086 8d76  총구 위치
        TFR    Y,X                      ; A088 1f21
        LDU    #eshot_script            ; A08A ce7168  보통 탄 그림
        LDA    <stage_type              ; A08D 96d4
        CMPA   #$01                     ; A08F 8101
        BNE    loc_A096                 ; A091 2603  스테이지 종류 1은 다른 그림을 쓴다
        LDU    #eshot_stage3_pic        ; A093 ce71e0
loc_A096
        JSR    script_set               ; A096 bdbe31
        PULS   X,Y,U                    ; A099 3570
        LDD    #$0240                   ; A09B cc0240  오른쪽으로 프레임당 +2.25 픽셀
        TST    <<-3,X                   ; A09E 6d1d  쏘는 쪽이 어디를 보는가?
        BMI    loc_A0A5                 ; A0A0 2b03
        LDD    #$FDC0                   ; A0A2 ccfdc0  왼쪽으로 -2.25
loc_A0A5
        STD    <<-2,Y                   ; A0A5 ed3e
        LDD    #$0000                   ; A0A7 cc0000
        STD    <<-$0F,Y                 ; A0AA ed31  유형 0, 상태 0
        STD    ,Y                       ; A0AC eda4  y 속도 0
        STA    <<2,Y                    ; A0AE a722
        LDD    #$0C00                   ; A0B0 cc0c00
        STA    <<5,Y                    ; A0B3 a725  움직이기 전 총구에서 12 프레임
        STB    <<-$0E,Y                 ; A0B5 e732
        PSHS   U                        ; A0B7 3440
        BSR    eshot_scale_speed        ; A0B9 8d0d  속도에 랭크 배율을 적용
        PULS   U                        ; A0BB 3540
        COMB                            ; A0BD 53  캐리 1: 쏘았음
        RTS                             ; A0BE 39
loc_A0BF
        LEAY   <$18,Y                   ; A0BF 31a818  다음 기록
        DEC    <tmp57                   ; A0C2 0a57
        BNE    loc_A075                 ; A0C4 26af
        CLRB                            ; A0C6 5f  빈 기록 없음: 캐리 0
        RTS                             ; A0C7 39

* 탄 Y의 x 속도에 랭크 rank (0-15) 배율을 적용한다
eshot_scale_speed
        LDA    <rank                    ; A0C8 9690
        LSRA                            ; A0CA 44
        ANDA   #$FE                     ; A0CB 84fe  랭크 / 4, 표 오프셋으로
        LDU    #eshot_scale_table       ; A0CD cea0d2
        JMP    [A,U]                    ; A0D0 6ed6

* 인덱스 = 랭크 / 4: 속도의 3/4, 1, 5/4, 3/2
eshot_scale_table
        FDB    eshot_speed_x3_4         ; A0D2
        FDB    eshot_speed_x1           ; A0D4
        FDB    eshot_speed_x5_4         ; A0D6
        FDB    eshot_speed_x3_2         ; A0D8

* 속도 = -(속도 / 4 - 속도)
eshot_speed_x3_4
        LDD    <<-2,Y                   ; A0DA ec3e
        ASRA                            ; A0DC 47  산술 시프트 두 번: / 4
        RORB                            ; A0DD 56
        ASRA                            ; A0DE 47
        RORB                            ; A0DF 56
        SUBD   <<-2,Y                   ; A0E0 a33e
        COMA                            ; A0E2 43  부호 반전
        COMB                            ; A0E3 53
        ADDD   #$0001                   ; A0E4 c30001
        STD    <<-2,Y                   ; A0E7 ed3e

eshot_speed_x1
        RTS                             ; A0E9 39

* 속도 + 속도 / 4
eshot_speed_x5_4
        LDD    <<-2,Y                   ; A0EA ec3e
        ASRA                            ; A0EC 47
        RORB                            ; A0ED 56
        ASRA                            ; A0EE 47
        RORB                            ; A0EF 56
        ADDD   <<-2,Y                   ; A0F0 e33e  + 원래 속도
        STD    <<-2,Y                   ; A0F2 ed3e
        RTS                             ; A0F4 39

* 속도 + 속도 / 2
eshot_speed_x3_2
        LDD    <<-2,Y                   ; A0F5 ec3e
        ASRA                            ; A0F7 47
        RORB                            ; A0F8 56
        ADDD   <<-2,Y                   ; A0F9 e33e  + 원래 속도
        STD    <<-2,Y                   ; A0FB ed3e
        RTS                             ; A0FD 39

* 탄 Y의 위치 = 쏘는 쪽 X의 위치 + 방향별 오프셋
eshot_set_muzzle
        LDU    #muzzle_offset_table     ; A0FE cea111
        LDA    <<-3,X                   ; A101 a61d
        ANDA   #$07                     ; A103 8407  하위 3비트 = 섹터, 0 오른쪽, 2 위, 4 왼쪽, 6 아래
        LSLA                            ; A105 48
        LDD    A,U                      ; A106 ecc6
        ADDA   <<-$0C,X                 ; A108 ab14  x 오프셋
        STA    <<-$0C,Y                 ; A10A a734
        ADDB   <<-$0A,X                 ; A10C eb16  y 오프셋
        STB    <<-$0A,Y                 ; A10E e736
        RTS                             ; A110 39

* 인덱스 = 방향 & 7 (45 도 섹터, 오른쪽부터 반시계 방향); dx, dy 부호 있음
muzzle_offset_table
        FCB    $20,$FC                  ; A111
        FCB    $14,$F0                  ; A113
        FCB    $10,$E8                  ; A115
        FCB    $03,$EF                  ; A117
        FCB    $F8,$FC                  ; A119
        FCB    $02,$10                  ; A11B
        FCB    $10,$10                  ; A11D
        FCB    $16,$10                  ; A11F

* 적 탄 12 개를 실행한다
eshots_update
        LDX    #enemy_shots             ; A121 8e1540
        LDA    #$0C                     ; A124 860c  $18 바이트 기록 12 개
        STA    <tmp54                   ; A126 9754
loc_A128
        LDA    <<-$10,X                 ; A128 a610
        BEQ    loc_A138                 ; A12A 270c  빈 기록
        LDA    <<-$0F,X                 ; A12C a611  유형
        LSLA                            ; A12E 48
        LDU    #eshot_type_table        ; A12F cea151
        JSR    [A,U]                    ; A132 add6  종류별 핸들러
        BSR    obj_follow_scroll        ; A134 8d0a  스크롤을 따라간다
        BSR    eshot_remove_at_border   ; A136 8d41  경계에서 제거
loc_A138
        LEAX   <$18,X                   ; A138 308818
        DEC    <tmp54                   ; A13B 0a54
        BNE    loc_A128                 ; A13D 26e9
        RTS                             ; A13F 39

* 물체 X를 이번 프레임의 스크롤 반대로 옮긴다(x는 scroll_dy, y는 scroll_dx)
obj_follow_scroll
        LDA    <scroll_dy               ; A140 96b9
        NEGA                            ; A142 40
        ADDA   <<-$0C,X                 ; A143 ab14  x - 스크롤 양
        STA    <<-$0C,X                 ; A145 a714
        LDA    <scroll_dx               ; A147 96b8
        NEGA                            ; A149 40
        ADDA   <<-$0A,X                 ; A14A ab16  y - 스크롤 양
        STA    <<-$0A,X                 ; A14C a716
        RTS                             ; A14E 39

* 탄 종류 -1 의 항목($B769 에서 D = $C0FF 로 만듦): 속도 워드에 저장된 점을 겨눈다. 코드는 종류 $0B 와 같다
        FDB    eshot_aimed              ; A14F

* 인덱스 = 탄 종류 -$0F (0-$0B; -1은 바로 앞 워드를 쓴다). 종류 6은 코드가 아니라 어떤 적의 상태 표 $F786 을 가리킨다.
eshot_type_table
        FDB    eshot0_straight          ; A151
        FDB    eshot1_roller            ; A153
        FDB    eshot2_lob               ; A155
        FDB    eshot3_shell             ; A157
        FDB    eshot4_piece             ; A159
        FDB    eshot5_delayed           ; A15B
        FDB    car_states               ; A15D  버그(무해): 표 주소를 루틴으로 쓴다. 종류 6은 데이터를 실행하겠지만 탄 종류 6을 만드는 코드가 없다
        FDB    eshot7_main              ; A15F
        FDB    eshot8_dropped           ; A161
        FDB    eshot9_far               ; A163
        FDB    eshotA_far               ; A165
        FDB    eshotB_far               ; A167

* 탄 종류 0: 총구에서 +5 프레임 기다린 뒤(상태 0) 직선으로 날아간다. 관찰: 병사의 작은 흰 예광탄; 종류 $0C 가 쏘면 불덩이
eshot0_straight
        LDA    <<-$0E,X                 ; A169 a612
        LBNE   obj_move                 ; A16B 102605ec  상태가 0이 아님: 속도만 더한다
        JSR    obj_animate              ; A16F bdbe39
        DEC    <<5,X                    ; A172 6a05  총구에서 대기
        BNE    loc_A178                 ; A174 2602
        INC    <<-$0E,X                 ; A176 6c12  날기 시작
loc_A178
        RTS                             ; A178 39

* 탄 X가 경계에 있으면 비운다: x = $FC-$03 또는 y = $F4-$FB
eshot_remove_at_border
        LDA    <<-$0C,X                 ; A179 a614
        ADDA   #$04                     ; A17B 8b04  x가 0 근처(한 바퀴 돎)?
        CMPA   #$08                     ; A17D 8108
        BCS    loc_A18B                 ; A17F 250a
        LDA    <<-$0A,X                 ; A181 a616
        SUBA   #$F8                     ; A183 80f8
        ADDA   #$04                     ; A185 8b04  y - $F4 가 8 미만?
        CMPA   #$08                     ; A187 8108
        BCC    loc_A18D                 ; A189 2402
loc_A18B
        CLR    <<-$10,X                 ; A18B 6f10  기록을 비운다
loc_A18D
        RTS                             ; A18D 39

* 탄 종류 1: 떨어지거나 바닥을 튀며 가고(상태는 만든 쪽이 정함) 착지하면 폭발한다. 관찰: 스테이지 6 비행 보스의 갈색 폭탄(b6:6E2C, 상태 4)
eshot1_roller
        LDU    #eshot1_states           ; A18E cea196

* 표 U에서 상태 -$0E 의 핸들러로 점프
eshot_run_state
        LDA    <<-$0E,X                 ; A191 a612
        LSLA                            ; A193 48
        JMP    [A,U]                    ; A194 6ed6

* 0 낙하, 1 폭발, 2 구르기 시작, 3 중력 받으며 구름, 4 수직 낙하
eshot1_states
        FDB    eshot1_fall              ; A196
        FDB    eshot_explode            ; A198
        FDB    eshot1_start             ; A19A
        FDB    eshot1_roll              ; A19C
        FDB    eshot1_drop              ; A19E

* 상태 2: 구르는 그림, 상태 3으로
eshot1_start
        INC    <<-$0E,X                 ; A1A0 6c12
        LDU    #eshot1_script           ; A1A2 ce67da
        JMP    script_set               ; A1A5 7ebe31

* 상태 3: 더 강한 중력. 착지하면 폭발 시작
eshot1_roll
        JSR    obj_animate              ; A1A8 bdbe39
        LDA    #$30                     ; A1AB 8630  프레임당 $30/256 픽셀
        BSR    eshot_fall_and_land      ; A1AD 8d21
        LDA    <<-$0E,X                 ; A1AF a612  착지 코드는 상태를 4로 올렸을 뿐 ...
        CMPA   #$04                     ; A1B1 8104
        BNE    loc_A1B9                 ; A1B3 2604
        LDB    #$01                     ; A1B5 c601  ... 폭발은 상태 1이다
        STB    <<-$0E,X                 ; A1B7 e712
loc_A1B9
        RTS                             ; A1B9 39

* 상태 4: x 이동을 멈추고 처음에 프레임당 1/4 픽셀로 떨어진 뒤 상태 3과 같다
eshot1_drop
        LDA    #$03                     ; A1BA 8603
        STA    <<-$0E,X                 ; A1BC a712
        LDD    #$0000                   ; A1BE cc0000
        STD    <<-2,X                   ; A1C1 ed1e  x 속도 0
        LDD    #$0040                   ; A1C3 cc0040
        STD    ,X                       ; A1C6 ed84  y 속도 $0040
        LDU    #eshot1_script           ; A1C8 ce67da
        JMP    script_set               ; A1CB 7ebe31

* 상태 0: 중력 $18/256 으로 낙하
eshot1_fall
        LDA    #$18                     ; A1CE 8618

* 중력 A, 이동, 떨어지다 바닥에 닿으면 폭발
eshot_fall_and_land
        JSR    obj_fall                 ; A1D0 bda751
        BCC    loc_A200                 ; A1D3 242b  아직 상승 중: 바닥 검사 안 함

* 탄 X가 바닥 위면(맵 코드 1 또는 6): 32 프레임 폭발을 시작하고 다음 상태로
eshot_land
        LDA    <<-$0C,X                 ; A1D5 a614
        LDB    <<-$0A,X                 ; A1D7 e616
        ADDB   #$04                     ; A1D9 cb04  위치에서 4픽셀 아래
        JSR    map_type_at              ; A1DB bdc5a5  그 점의 맵 코드
        CMPA   #$01                     ; A1DE 8101  1과 6 = 단단한 바닥
        BEQ    loc_A1E6                 ; A1E0 2704
        CMPA   #$06                     ; A1E2 8106
        BNE    loc_A200                 ; A1E4 261a
loc_A1E6
        STA    <<2,X                    ; A1E6 a702  바닥 코드를 기억
        LDU    #eshot_explosion_script  ; A1E8 ce7090  폭발 스크립트
        JSR    script_set               ; A1EB bdbe31
        LDA    <<-$0C,X                 ; A1EE a614
        LDB    <<-$0A,X                 ; A1F0 e616
        SUBA   #$0C                     ; A1F2 800c  폭발 그림이 더 크다: 위와 왼쪽으로 12 옮긴다
        SUBB   #$0C                     ; A1F4 c00c
        STA    <<-$0C,X                 ; A1F6 a714
        STB    <<-$0A,X                 ; A1F8 e716
        LDA    #$20                     ; A1FA 8620  32 프레임 지속
        STA    <<5,X                    ; A1FC a705
        INC    <<-$0E,X                 ; A1FE 6c12  다음 상태
loc_A200
        RTS                             ; A200 39

* 폭발: +5 = 남은 프레임. 마지막 22 프레임만 위험하다
eshot_explode
        JSR    obj_animate              ; A201 bdbe39
        DEC    <<5,X                    ; A204 6a05
        BEQ    loc_A213                 ; A206 270b  끝남
        LDA    <<5,X                    ; A208 a605
        CMPA   #$16                     ; A20A 8116  그림이 최대 크기가 됨
        BNE    loc_A215                 ; A20C 2607
        LDA    #$C0                     ; A20E 86c0  상태 바이트 $C0: 이제 플레이어를 맞힐 수 있다
        STA    <<-$10,X                 ; A210 a710
        RTS                             ; A212 39
loc_A213
        CLR    <<-$10,X                 ; A213 6f10  기록을 비운다
loc_A215
        RTS                             ; A215 39

* 탄 종류 2: 표적을 향해 포물선으로 던지고, 표적 높이 근처의 바닥에서 폭발한다. 관찰: 막대 수류탄
eshot2_lob
        LDU    #eshot2_states           ; A216 cea21c
        JMP    eshot_run_state          ; A219 7ea191

* 0 비행, 1 폭발
eshot2_states
        FDB    eshot2_fly               ; A21C
        FDB    eshot_explode            ; A21E

eshot2_fly
        LDA    #$80                     ; A220 8680  상태 바이트 $80: 나는 동안은 무해
        STA    <<-$10,X                 ; A222 a710
        JSR    obj_animate              ; A224 bdbe39
        LDA    #$18                     ; A227 8618  중력 $18/256
        JSR    obj_fall                 ; A229 bda751
        BCC    loc_A23C                 ; A22C 240e  올라가는 중
        LDU    <<6,X                    ; A22E ee06  표적 기록
        LDA    <<-$0A,U                 ; A230 a656
        ADDA   #$20                     ; A232 8b20  표적의 발 높이
        SUBA   <<-$0A,X                 ; A234 a016
        ADDA   #$10                     ; A236 8b10  그 위아래 16 픽셀 이내?
        CMPA   #$20                     ; A238 8120
        BLS    eshot_land               ; A23A 2399  예: 바닥 검사, 아니면 발판을 통과해 떨어진다
loc_A23C
        RTS                             ; A23C 39

* 탄 종류 3: 위로 올라가 경로 꼭대기에서 종류 4의 파편 셋으로 터진다. 관찰: 작은 빨간 로켓, 스테이지 3과 6
eshot3_shell
        LDU    #eshot3_states           ; A23D cea243
        JMP    eshot_run_state          ; A240 7ea191

* 0 상승, 1 파열
eshot3_states
        FDB    eshot3_rise              ; A243
        FDB    eshot3_burst             ; A245

eshot3_rise
        LDA    #$80                     ; A247 8680  무해
        STA    <<-$10,X                 ; A249 a710
        LDA    #$18                     ; A24B 8618  중력 $18/256
        JSR    obj_fall                 ; A24D bda751
        BCC    loc_A265                 ; A250 2413  아직 올라가는 중
        LDU    #eshot3_burst_script     ; A252 ce712a  꼭대기 도달: 파열 스크립트
        JSR    script_set               ; A255 bdbe31
        LDA    #$3E                     ; A258 863e  62 프레임 동안
        STA    <<5,X                    ; A25A a705
        STA    <<2,X                    ; A25C a702  기록의 표시도 겸한다(+2)
        INC    <<-$0E,X                 ; A25E 6c12  상태 1
        LDB    #$2D                     ; A260 c62d  파열 소리
        JMP    sound_request            ; A262 7e89a3
loc_A265
        RTS                             ; A265 39

* 파열: 끝나기 24 프레임 전에 파편 셋을 던진다
eshot3_burst
        JSR    obj_animate              ; A266 bdbe39
        DEC    <<5,X                    ; A269 6a05
        BEQ    loc_A2C1                 ; A26B 2754  끝남
        LDA    <<5,X                    ; A26D a605
        CMPA   #$18                     ; A26F 8118  파편이 튀어 나가는 프레임
        BNE    loc_A265                 ; A271 26f2
        LDY    #eshot3_piece_speeds     ; A273 108ea2c4  파편의 x 속도
        LDU    #enemy_shots             ; A277 ce1540
        LDD    #$0308                   ; A27A cc0308  파편 3개, 기록 8개를 찾는다
        STD    <tmp55                   ; A27D dd55
loc_A27F
        LDA    <<-$10,U                 ; A27F a650
        BEQ    loc_A28D                 ; A281 270a  빈 기록
        LDA    <<-$0F,U                 ; A283 a651
        CMPA   #$04                     ; A285 8104  다른 파편이나 포탄의 기록은 남기고,
        BEQ    loc_A2B9                 ; A287 2730
        CMPA   #$03                     ; A289 8103
        BEQ    loc_A2B9                 ; A28B 272c
loc_A28D
        LDD    #$8104                   ; A28D cc8104  그 밖의 탄은 덮어쓴다!
        STD    <<-$10,U                 ; A290 ed50  상태 바이트 $81, 종류 4
        CLR    <<-$0E,U                 ; A292 6f52  상태 0
        LDA    <<-$0C,X                 ; A294 a614
        ADDA   #$0F                     ; A296 8b0f  파열 그림의 가운데에서(+15, +15)
        LDB    <<-$0A,X                 ; A298 e616
        ADDB   #$0F                     ; A29A cb0f
        STA    <<-$0C,U                 ; A29C a754
        STB    <<-$0A,U                 ; A29E e756
        LDD    ,Y++                     ; A2A0 eca1  다음 x 속도
        STD    <<-2,U                   ; A2A2 ed5e
        LDD    #$FE00                   ; A2A4 ccfe00  y 속도 -2: 위로 던짐
        STD    ,U                       ; A2A7 edc4
        PSHS   U,Y,X                    ; A2A9 3470
        TFR    U,X                      ; A2AB 1f31
        LDU    #eshot3_piece_pic        ; A2AD ce7164  파편 그림
        JSR    script_set               ; A2B0 bdbe31
        PULS   X,Y,U                    ; A2B3 3570
        DEC    <tmp55                   ; A2B5 0a55  셋 다 만들었나?
        BEQ    loc_A2C0                 ; A2B7 2707
loc_A2B9
        LEAU   <$18,U                   ; A2B9 33c818  다음 기록
        DEC    <tmp56                   ; A2BC 0a56
        BNE    loc_A27F                 ; A2BE 26bf
loc_A2C0
        RTS                             ; A2C0 39
loc_A2C1
        CLR    <<-$10,X                 ; A2C1 6f10  포탄을 비운다
        RTS                             ; A2C3 39

* 세 파편의 x 속도: 프레임당 +0.75, -0.25, -1.5 픽셀
eshot3_piece_speeds
        FDB    $00C0                    ; A2C4
        FDB    $FFC0                    ; A2C6
        FDB    $FE80                    ; A2C8

* 탄 종류 4: 포탄 파편. 떨어지다 표적 높이 근처의 바닥에서 폭발한다
eshot4_piece
        LDU    #eshot4_states           ; A2CA cea2d0
        JMP    eshot_run_state          ; A2CD 7ea191

* 0 비행, 1 폭발
eshot4_states
        FDB    eshot4_fly               ; A2D0
        FDB    eshot_explode            ; A2D2

eshot4_fly
        LDA    #$C1                     ; A2D4 86c1  나는 동안 위험
        STA    <<-$10,X                 ; A2D6 a710
        JSR    obj_animate              ; A2D8 bdbe39
        LDA    #$18                     ; A2DB 8618  중력 $18/256
        JSR    obj_fall                 ; A2DD bda751
        BCC    loc_A309                 ; A2E0 2427  올라가는 중
        LDA    <<-$0F,X                 ; A2E2 a611
        CMPA   #$05                     ; A2E4 8105  종류 5는 어떤 바닥에서든 폭발
        BEQ    loc_A2F6                 ; A2E6 270e
        LDU    <<6,X                    ; A2E8 ee06  버그: eshot3_burst 가 만든 종류 4는 표적을 받지 못한다. +6은 그 기록을 마지막에 쓴 쪽이 남긴 값이고, 측정한 검사 602 회 중 59 회가 0000 (이때는 FFF6 의 ROM 바이트 = 80 이 높이)
        LDA    <<-$0A,U                 ; A2EA a656
        ADDA   #$1C                     ; A2EC 8b1c  표적의 발
        SUBA   <<-$0A,X                 ; A2EE a016
        ADDA   #$14                     ; A2F0 8b14  20 픽셀 이내?
        CMPA   #$29                     ; A2F2 8129
        BHI    loc_A309                 ; A2F4 2213  아니오: 계속 낙하
loc_A2F6
        JSR    eshot_land               ; A2F6 bda1d5  바닥 검사
        LDA    <<-$0E,X                 ; A2F9 a612
        CMPA   #$01                     ; A2FB 8101
        BNE    loc_A309                 ; A2FD 260a  상태 1 = 착지함
        LDU    #eshot4_explosion_script ; A2FF ce713c  전용 폭발 스크립트
        JSR    script_set               ; A302 bdbe31
        LDA    #$2C                     ; A305 862c  44프레임
        STA    <<5,X                    ; A307 a705
loc_A309
        RTS                             ; A309 39

* 탄 종류 5: 만든 쪽이 정한 속도로 +5 프레임 난 뒤 종류 4처럼 떨어진다. 관찰: 스테이지 0 끝 관문의 둥근 포탄
eshot5_delayed
        LDU    #eshot5_states           ; A30A cea310
        JMP    eshot_run_state          ; A30D 7ea191

* 0 시작, 1 대기, 2 낙하, 3 폭발
eshot5_states
        FDB    eshot5_start             ; A310
        FDB    eshot5_wait              ; A312
        FDB    eshot5_fall              ; A314
        FDB    eshot_explode            ; A316

* 상태 0: 그림 설정
eshot5_start
        INC    <<-$0E,X                 ; A318 6c12
        LDU    #eshot5_script           ; A31A ce71d4
        JMP    script_set               ; A31D 7ebe31

* 상태 1: +5 프레임 뒤 고정된 x 속도로 떨어지기 시작
eshot5_wait
        JSR    obj_animate              ; A320 bdbe39
        DEC    <<5,X                    ; A323 6a05  기다릴 프레임
        BNE    loc_A33A                 ; A325 2613
        LDD    #$0000                   ; A327 cc0000
        STD    ,X                       ; A32A ed84  y 속도 0
        LDU    #$0130                   ; A32C ce0130  이전 속도의 상위 바이트가 0이면 프레임당 +1.1875 픽셀 ...
        LDA    <<-2,X                   ; A32F a61e
        BEQ    loc_A336                 ; A331 2703
        LDU    #$0180                   ; A333 ce0180  ... 아니면 +1.5
loc_A336
        STU    <<-2,X                   ; A336 ef1e
        INC    <<-$0E,X                 ; A338 6c12  상태 2
loc_A33A
        RTS                             ; A33A 39

* 상태 2: 종류 4와 같고, 착지 뒤에는 표준 폭발 그림을 쓴다
eshot5_fall
        JSR    eshot4_fly               ; A33B bda2d4
        LDA    <<-$0E,X                 ; A33E a612
        CMPA   #$03                     ; A340 8103
        BNE    loc_A33A                 ; A342 26f6  아직 착지 안 함
        LDU    #eshot_explosion_script  ; A344 ce7090
        JMP    script_set               ; A347 7ebe31

* 탄 종류 8 (foe8_dropper 가 만듦): 위로 조금 던져진 뒤 착지할 때까지 떨어진다. 관찰: 스테이지 6 시작의 구르는 포탄
eshot8_dropped
        LDU    #eshot8_states           ; A34A cea350
        JMP    eshot_run_state          ; A34D 7ea191

* 0 시작, 1 비행, 2 폭발
eshot8_states
        FDB    eshot8_start             ; A350
        FDB    eshot8_fly               ; A352
        FDB    eshot_explode            ; A354

eshot8_start
        LDA    #$80                     ; A356 8680  처음에는 무해
        STA    <<-$10,X                 ; A358 a710
        LDU    #eshot8_script           ; A35A ce71e6
        JSR    script_set               ; A35D bdbe31
        LDD    #$FDE0                   ; A360 ccfde0  y 속도 -2.125
        STD    ,X                       ; A363 ed84
        LDU    #$FF80                   ; A365 ceff80  x 속도 -0.5
        STU    <<-2,X                   ; A368 ef1e
        INC    <<-$0E,X                 ; A36A 6c12  상태 1
        RTS                             ; A36C 39

eshot8_fly
        JSR    obj_animate              ; A36D bdbe39
        LDA    #$08                     ; A370 8608  오르는 동안은 약한 중력,
        LDB    ,X                       ; A372 e684
        BMI    loc_A378                 ; A374 2b02
        LDA    #$18                     ; A376 8618  떨어질 때는 $18/256
loc_A378
        JSR    obj_fall                 ; A378 bda751
        BCC    loc_A394                 ; A37B 2417  상승 중: 위험하지 않음
        LDA    #$C1                     ; A37D 86c1  하강 중: 위험
        STA    <<-$10,X                 ; A37F a710
        JSR    eshot_land               ; A381 bda1d5  바닥 검사
        LDA    <<-$0E,X                 ; A384 a612
        CMPA   #$02                     ; A386 8102  상태 2 = 착지함
        BNE    loc_A394                 ; A388 260a
        LDU    #eshot_explosion_script  ; A38A ce7090
        JSR    script_set               ; A38D bdbe31
        LDA    #$2C                     ; A390 862c  44 프레임 폭발
        STA    <<5,X                    ; A392 a705
loc_A394
        RTS                             ; A394 39

* 탄 종류 9: 거인의 원반, 핸들러는 뱅크 6
eshot9_far
        LDA    #$06                     ; A395 8606
        STA    IO_BANKSWITCH            ; A397 b77000
        JMP    disc_update              ; A39A 7e6c1f  뱅크 6에서 실행

* 탄 종류 $0A: 핸들러는 뱅크 6. 종류 1(상태 2) 또는 9가 된다. 드묾: 변형 2의 거인만 만든다(동작 5, 던질 때 4번마다). 거인의 내구력을 14 로 고정하고 관찰함
eshotA_far
        LDA    #$06                     ; A39D 8606
        STA    IO_BANKSWITCH            ; A39F b77000
        JMP    triple_begin             ; A3A2 7e6ca7  뱅크 6에서 실행

* 탄 종류 $0B: 속도 워드에 저장된 점을 겨눈다. 관찰: 스테이지 6 거인의 줄무늬 원반
eshotB_far
        JMP    eshotB_aimed_big         ; A3A5 7eb6e0
