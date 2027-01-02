* foot_enemies2 - 시작 주소 $A94B
* 보병의 종류별 행동과 사격.

* X의 발밑에 바닥이 있나? 출력: 캐리 1 = 있음(맵 코드 1 또는 6), A = 맵 코드
foe_on_ground
        LDA    <<-$0C,X                 ; A94B a614
        LDB    <<-$0A,X                 ; A94D e616
        ADDA   #$10                     ; A94F 8b10  위치에서 오른쪽 16, 아래 32 인 점
        ADDB   #$20                     ; A951 cb20
        JSR    map_type_at              ; A953 bdc5a5  그 점의 맵 코드
        CMPA   #$01                     ; A956 8101  단단한 바닥
        BEQ    loc_A960                 ; A958 2706
        CMPA   #$06                     ; A95A 8106
        BEQ    loc_A960                 ; A95C 2702
        CLRB                            ; A95E 5f  캐리 0: 바닥 없음
        RTS                             ; A95F 39
loc_A960
        COMB                            ; A960 53  캐리 1
        RTS                             ; A961 39

* 종류 7: 자리 고정. 열리고, 로켓(탄 종류 3)을 수직으로 쏘고, 닫히고, 192 프레임 기다린다. 관찰: 땅 구멍 속의 고글 쓴 사람, 스테이지 6
foe7_lobber
        LDU    #foe7_states             ; A962 cea972
        LSLB                            ; A965 58
        JSR    [B,U]                    ; A966 add5
        CLR    <<8,X                    ; A968 6f08  스프라이트 하나: 부분 2와 3은 숨긴다
        CLR    <$20,X                   ; A96A 6f8820
        RTS                             ; A96D 39
        FDB    foe_dying                ; A96E  상태 -2
        FDB    foe_die_start            ; A970  상태 -1

* 0 시작, 1 대기, 2 열고 발사, 3 발사 후, 4 닫기
foe7_states
        FDB    foe7_start               ; A972
        FDB    foe7_wait                ; A974
        FDB    foe7_fire                ; A976
        FDB    foe7_after_shot          ; A978
        FDB    foe7_close               ; A97A

foe7_start
        LDU    #foe7_closed_script      ; A97C ce6fa6
        JSR    script_set               ; A97F bdbe31
        LDD    #$C108                   ; A982 ccc108  상태 바이트 $C1, 8프레임 뒤 열린다
        STB    <<5,X                    ; A985 e705
        JSR    foe_set_status           ; A987 bda413
        INC    <<-$0E,X                 ; A98A 6c12  상태 1
loc_A98C
        RTS                             ; A98C 39

foe7_wait
        JSR    obj_animate              ; A98D bdbe39
        DEC    <<5,X                    ; A990 6a05
        BNE    loc_A98C                 ; A992 26f8  아직 아님

* 열기 시작: 32 프레임 뒤 발사
foe7_open
        LDA    #$20                     ; A994 8620
        STA    <<5,X                    ; A996 a705
        LDU    #foe7_opening_script     ; A998 ce6fc0  열리는 스크립트
        JSR    script_set               ; A99B bdbe31
        INC    <<-$0E,X                 ; A99E 6c12  상태 2
        LDB    #$06                     ; A9A0 c606  소리
        JMP    sound_request            ; A9A2 7e89a3

foe7_fire
        JSR    obj_animate              ; A9A5 bdbe39
        DEC    <<5,X                    ; A9A8 6a05
        BNE    loc_A9F3                 ; A9AA 2647  아직 열리는 중
        JSR    eshot_fire               ; A9AC bda059
        BCC    loc_A9E7                 ; A9AF 2436  쏠 수 없음
        LDA    #$03                     ; A9B1 8603  포탄: 공중에서 파편 셋으로 폭발
        STA    <<-$0F,Y                 ; A9B3 a731
        LDD    #$0020                   ; A9B5 cc0020  프레임당 1/8픽셀씩 오른쪽으로 흐른다
        STD    <<-2,Y                   ; A9B8 ed3e
        LDA    <<-$0F,X                 ; A9BA a611
        CMPA   #$11                     ; A9BC 8111  종류 $11 은 위치가 다르다:
        BNE    loc_A9C5                 ; A9BE 2605
        LDD    #$FB00                   ; A9C0 ccfb00  프레임당 -5픽셀
        BRA    loc_A9C8                 ; A9C3 2003
loc_A9C5
        LDD    #$FA80                   ; A9C5 ccfa80  종류 7: -5.5
loc_A9C8
        STD    ,Y                       ; A9C8 eda4
        LDA    <<-$0C,X                 ; A9CA a614
        ADDA   #$0C                     ; A9CC 8b0c  구멍 위: x + 12, y - 16
        STA    <<-$0C,Y                 ; A9CE a734
        LDA    <<-$0A,X                 ; A9D0 a616
        SUBA   #$10                     ; A9D2 8010
        STA    <<-$0A,Y                 ; A9D4 a736
        PSHS   U,Y,X                    ; A9D6 3470
        TFR    Y,X                      ; A9D8 1f21
        LDU    #foe7_shot_script        ; A9DA ce7158  스크립트에 끝 표시가 없다(bA:7161 이 84 가 아니라 04), 영향 없음: eshot3_rise 는 탄을 애니메이션하지 않아 첫 그림만 표시된다
        JSR    script_set               ; A9DD bdbe31
        PULS   X,Y,U                    ; A9E0 3570
        LDB    #$11                     ; A9E2 c611  발사 소리
        JSR    sound_request            ; A9E4 bd89a3
loc_A9E7
        LDU    #foe7_fired_script       ; A9E7 ce6fce  발사 후 스크립트
        JSR    script_set               ; A9EA bdbe31
        LDA    #$18                     ; A9ED 8618  24 프레임 동안
        STA    <<5,X                    ; A9EF a705
        INC    <<-$0E,X                 ; A9F1 6c12  상태 3
loc_A9F3
        RTS                             ; A9F3 39

foe7_after_shot
        JSR    obj_animate              ; A9F4 bdbe39
        DEC    <<5,X                    ; A9F7 6a05
        BNE    loc_A9F3                 ; A9F9 26f8
        LDA    #$30                     ; A9FB 8630  48 프레임 안에 닫힌다
        STA    <<5,X                    ; A9FD a705
        INC    <<-$0E,X                 ; A9FF 6c12  상태 4
        LDU    #foe7_closing_script     ; AA01 ce6fb2  닫히는 스크립트
        JMP    script_set               ; AA04 7ebe31

foe7_close
        JSR    obj_animate              ; AA07 bdbe39
        DEC    <<5,X                    ; AA0A 6a05
        BNE    loc_A9F3                 ; AA0C 26e5
        LDA    #$C0                     ; AA0E 86c0  192 프레임 대기
        STA    <<5,X                    ; AA10 a705
        LDA    #$01                     ; AA12 8601  상태 1
        STA    <<-$0E,X                 ; AA14 a712
        LDU    #foe7_closed_script      ; AA16 ce6fa6  닫힌 스크립트
        JMP    script_set               ; AA19 7ebe31

* 종류 $11: 종류 7과 같지만 맞지 않고, y = $BC-$C4 에 있을 때마다 열린다. 관찰: 스테이지 3
foe11_lobber_once
        LDU    #foe11_states            ; AA1C ceaa2c
        LSLB                            ; AA1F 58
        JSR    [B,U]                    ; AA20 add5
        CLR    <<8,X                    ; AA22 6f08  스프라이트 하나: 부분 2와 3은 숨긴다
        CLR    <$20,X                   ; AA24 6f8820
        RTS                             ; AA27 39
        FDB    foe_dying                ; AA28  상태 -2
        FDB    foe_die_start            ; AA2A  상태 -1

* 0 시작, 1 그 위치가 되기를 대기, 2-4 종류 7과 같음
foe11_states
        FDB    foe11_start              ; AA2C
        FDB    foe11_wait               ; AA2E
        FDB    foe7_fire                ; AA30
        FDB    foe7_after_shot          ; AA32
        FDB    foe7_close               ; AA34

foe11_start
        JSR    foe7_start               ; AA36 bda97c
        LDA    #$81                     ; AA39 8681  b6 이 0: 맞지 않음
        JSR    foe_set_status           ; AA3B bda413
        JSR    foe_init_y_bit8          ; AA3E bda519  y의 비트 8
        RTS                             ; AA41 39

foe11_wait
        JSR    obj_animate              ; AA42 bdbe39
        LDA    <<-$0A,X                 ; AA45 a616
        SUBA   #$C0                     ; AA47 80c0
        ADDA   #$04                     ; AA49 8b04
        CMPA   #$09                     ; AA4B 8109  y = $BC-$C4
        LBCS   foe7_open                ; AA4D 1025ff43  열림
        RTS                             ; AA51 39

* 종류 8: 난이도로 정한 간격마다 떨어지는 탄(종류 8)을 쏜다. 상태 -1, -2 없음. 관찰: 스테이지 6 시작. 자신은 그림이 없고 포탄만 보인다
foe8_dropper
        LDU    #foe8_states             ; AA52 ceaa58
        LSLB                            ; AA55 58
        JMP    [B,U]                    ; AA56 6ed5

* 0 시작, 1 발사
foe8_states
        FDB    foe8_start               ; AA58
        FDB    foe8_launch              ; AA5A

foe8_start
        JMP    foe8_init                ; AA5C 7ea937

foe8_launch
        DEC    <<5,X                    ; AA5F 6a05
        BNE    loc_AA7C                 ; AA61 2619  아직 아님
        LDU    #foe8_interval_table     ; AA63 ceaa7d
        LDA    <difficulty              ; AA66 964c  난이도 0-7
        LSRA                            ; AA68 44
        LDA    A,U                      ; AA69 a6c6  프레임 단위 간격
        STA    <<5,X                    ; AA6B a705
        JSR    eshot_fire               ; AA6D bda059
        BCC    loc_AA7C                 ; AA70 240a  쏠 수 없음
        LDD    #$0800                   ; AA72 cc0800  탄 종류 8, 상태 0
        STD    <<-$0F,Y                 ; AA75 ed31
        LDB    #$17                     ; AA77 c617  발사 소리
        JSR    sound_request            ; AA79 bd89a3
loc_AA7C
        RTS                             ; AA7C 39

* 발사 사이의 프레임, 인덱스 = 난이도 difficulty / 2
foe8_interval_table
        FCB    $A0,$90,$80,$70          ; AA7D

* 종류 9: 빈 핸들러, 실행되지 않는다. 만드는 코드가 없다
foe9_none
        RTS                             ; AA81 39

* 종류 $0B: 40 프레임 달리고 멈춰 막대 수류탄 4개(탄 종류 2, 조준)를 던지고 계속 달린다. 관찰: 스테이지 6
foeB_thrower
        LDU    #foeB_states             ; AA82 ceaa8c
        LSLB                            ; AA85 58
        JMP    [B,U]                    ; AA86 6ed5
        FDB    foe_dying                ; AA88  상태 -2
        FDB    foe_die_start            ; AA8A  상태 -1

* 0 시작, 1 달리기, 2 던지기, 3 계속 달리기
foeB_states
        FDB    foeB_start               ; AA8C
        FDB    foeB_run                 ; AA8E
        FDB    foeB_throw               ; AA90
        FDB    foe_run                  ; AA92

* 상태 0, 종류 $12 도 사용
foeB_start
        LDA    #$28                     ; AA94 8628  40 프레임 동안 달린다
        STA    <<5,X                    ; AA96 a705
        JSR    foe_start_run            ; AA98 bda4f6
        RTS                             ; AA9B 39

* 상태 1, 하위 상태별
foeB_run
        LDU    #foeB_run_substates      ; AA9C ceaaa4
        LDA    <<-$0D,X                 ; AA9F a613
        LSLA                            ; AAA1 48
        JMP    [A,U]                    ; AAA2 6ed6

* 0 바닥 위, 1 공중
foeB_run_substates
        FDB    foeB_run_ground          ; AAA4
        FDB    foeB_run_air             ; AAA6

foeB_run_ground
        JSR    obj_animate              ; AAA8 bdbe39
        DEC    <<5,X                    ; AAAB 6a05
        BNE    loc_AABF                 ; AAAD 2610  계속 달린다
        LDU    #foeB_stand_pic          ; AAAF ce6f78  서 있는 그림
        JSR    script_set               ; AAB2 bdbe31
        LDD    #$0500                   ; AAB5 cc0500  첫 투척은 5프레임 뒤, 0회 던짐
        STD    <<5,X                    ; AAB8 ed05
        INC    <<-$0E,X                 ; AABA 6c12  상태 2
        CLR    <<-$0D,X                 ; AABC 6f13
        RTS                             ; AABE 39
loc_AABF
        JSR    obj_move                 ; AABF bda75b
        JSR    foe_on_ground            ; AAC2 bda94b  발밑에 바닥?
        LBCS   loc_AAD6                 ; AAC5 1025000d
        LDD    #$FD00                   ; AAC9 ccfd00  아니오: 점프, 프레임당 -3픽셀
        STD    ,X                       ; AACC ed84
        LDU    #foe_jump_script         ; AACE ce6ea6  점프 스크립트
        JSR    script_set               ; AAD1 bdbe31
        INC    <<-$0D,X                 ; AAD4 6c13  하위 상태 1
loc_AAD6
        RTS                             ; AAD6 39

foeB_run_air
        JSR    obj_animate              ; AAD7 bdbe39
        JSR    foe_fall                 ; AADA bda74f
        BCC    loc_AAF1                 ; AADD 2412  올라가는 중
        JSR    foe_on_ground            ; AADF bda94b
        BCC    loc_AAF1                 ; AAE2 240d  착지 안 함
        LDU    #foe_run_script          ; AAE4 ce6f5c  착지함: 계속 달린다
        JSR    script_set               ; AAE7 bdbe31
        LDD    #$0000                   ; AAEA cc0000
        STD    ,X                       ; AAED ed84  낙하 정지
        DEC    <<-$0D,X                 ; AAEF 6a13  하위 상태 0
loc_AAF1
        RTS                             ; AAF1 39

* 상태 2, 하위 상태별. 종류 $12 의 상태 1이기도 하다
foeB_throw
        LDU    #foeB_throw_substates    ; AAF2 ceaafa
        LDA    <<-$0D,X                 ; AAF5 a613
        LSLA                            ; AAF7 48
        JMP    [A,U]                    ; AAF8 6ed6

* 0 대기 후 던지기, 1 던진 뒤
foeB_throw_substates
        FDB    foeB_throw_now           ; AAFA
        FDB    foeB_after_throw         ; AAFC

foeB_throw_now
        DEC    <<5,X                    ; AAFE 6a05
        BNE    loc_AB3D                 ; AB00 263b  아직 아님
        LDA    #$1C                     ; AB02 861c  팔 동작 28 프레임
        STA    <<5,X                    ; AB04 a705
        INC    <<-$0D,X                 ; AB06 6c13
        JSR    eshot_fire               ; AB08 bda059
        BCC    loc_AB37                 ; AB0B 242a  쏠 수 없음
        LDA    <<-$0F,X                 ; AB0D a611
        CMPA   #$12                     ; AB0F 8112
        BEQ    loc_AB1F                 ; AB11 270c  버그: 종류 $12 (스테이지 6)는 항상 겨누지만 분기가 표적 읽기를 건너뛴다: U가 아직 AAFA (AAF2 에서 옴)라서 h = $84 (AAEE 의 바이트)를 겨눈다
        LDU    <<9,X                    ; AB13 ee09  표적 기록
        LDA    <<-$0A,U                 ; AB15 a656
        SUBA   <<-$0A,X                 ; AB17 a016
        ADDA   #$10                     ; AB19 8b10
        CMPA   #$21                     ; AB1B 8121  표적이 자기 높이의 16 픽셀 이내?
        BHI    foeB_fixed_throw         ; AB1D 2247  아니오: 고정된 투척
loc_AB1F
        BSR    foe_calc_lob_speed       ; AB1F 8d1d  표적 U에 떨어지도록 하는 x 속도(종류 $12: 항상 h = $84, AB11 참고)
        LDD    #$FD00                   ; AB21 ccfd00  y 속도 -3
        STD    ,Y                       ; AB24 eda4
loc_AB26
        LDD    #$0200                   ; AB26 cc0200  탄 종류 2, 상태 0
        STD    <<-$0F,Y                 ; AB29 ed31
        PSHS   Y,X                      ; AB2B 3430
        TFR    Y,X                      ; AB2D 1f21
        LDU    #foeB_shot_script        ; AB2F ce714c  던진 탄의 그림
        JSR    script_set               ; AB32 bdbe31
        PULS   X,Y                      ; AB35 3530
loc_AB37
        LDU    #foeB_throw_script       ; AB37 ce6f7e  던지기 스크립트
        JSR    script_set               ; AB3A bdbe31
loc_AB3D
        RTS                             ; AB3D 39

* 탄 Y의 x 속도 = 프레임당 표적 U까지의 거리 / 64. y 속도 -3과 중력 $18/256 이면 64 프레임 뒤 탄이 원래 높이로 돌아온다.
foe_calc_lob_speed
        CLRB                            ; AB3E 5f  피제수의 하위 바이트 = 0
        CLR    target_side_x            ; AB3F 7f3368  부호 플래그
        LDA    <<-$0C,U                 ; AB42 a654
        SUBA   <<-$0C,X                 ; AB44 a014  x 거리
        BCC    loc_AB4F                 ; AB46 2407
        INC    target_side_x            ; AB48 7c3368  표적이 왼쪽
        INC    target_side_x            ; AB4B 7c3368
        NEGA                            ; AB4E 40
loc_AB4F
        STD    <div_word                ; AB4F dd62  |거리| * 256
        LDD    #$0040                   ; AB51 cc0040  제수 64
        JSR    math_divide              ; AB54 bd899c  뱅크 0: 007452 로 나눗셈
        LDD    <div_word                ; AB57 dc62
        TST    target_side_x            ; AB59 7d3368
        BEQ    loc_AB63                 ; AB5C 2705  오른쪽: 양수
        COMA                            ; AB5E 43  부호 반전
        COMB                            ; AB5F 53
        ADDD   #$0001                   ; AB60 c30001
loc_AB63
        STD    <<-2,Y                   ; AB63 ed3e
        RTS                             ; AB65 39
foeB_fixed_throw
        LDD    #$FF00                   ; AB66 ccff00  짧은 투척: y 속도 -1
        STD    ,Y                       ; AB69 eda4
        LDD    #$0040                   ; AB6B cc0040  x 속도 +0.25, 보는 방향과 무관
        STD    <<-2,Y                   ; AB6E ed3e
        BRA    loc_AB26                 ; AB70 20b4

foeB_after_throw
        JSR    obj_animate              ; AB72 bdbe39
        DEC    <<5,X                    ; AB75 6a05
        BNE    loc_AB3D                 ; AB77 26c4  스크립트가 아직 실행 중
        LDA    #$20                     ; AB79 8620  32 프레임 뒤 다음 투척
        STA    <<5,X                    ; AB7B a705
        LDU    #foeB_stand_pic          ; AB7D ce6f78  서 있는 그림
        JSR    script_set               ; AB80 bdbe31
        LDA    <<-$0F,X                 ; AB83 a611
        CMPA   #$12                     ; AB85 8112
        BEQ    loc_AB9B                 ; AB87 2712  종류 $12 는 던지기를 멈추지 않는다
        INC    <<6,X                    ; AB89 6c06  투척을 센다
        LDA    <<6,X                    ; AB8B a606
        CMPA   #$04                     ; AB8D 8104  4번 던진 뒤
        BCS    loc_AB9B                 ; AB8F 250a
        INC    <<-$0E,X                 ; AB91 6c12  상태 3 = foe_run
        CLR    <<-$0D,X                 ; AB93 6f13
        LDU    #foe_run_script          ; AB95 ce6f5c  달리기 스크립트
        JMP    script_set               ; AB98 7ebe31
loc_AB9B
        DEC    <<-$0D,X                 ; AB9B 6a13  하위 상태 0
        RTS                             ; AB9D 39

* 쓰이지 않음: 호출하는 곳을 찾지 못함. y에서 표적이 있는 쪽, 결과는 target_side_y
foe_target_side_y
        LDB    #$01                     ; AB9E c601
        LDY    <<9,X                    ; ABA0 10ae09
        LDA    <<-$0A,X                 ; ABA3 a616
        SUBA   <<-$0A,Y                 ; ABA5 a036
        BEQ    loc_ABB1                 ; ABA7 2708  같은 높이: 1
        BCC    loc_ABAC                 ; ABA9 2401  표적이 위: 1 + 1 = 2
        NEGB                            ; ABAB 50  아래: -1 + 1 = 0
loc_ABAC
        INCB                            ; ABAC 5c
        STB    target_side_y            ; ABAD f73366  결과를 보관
        RTS                             ; ABB0 39
loc_ABB1
        STB    target_side_y            ; ABB1 f73366
        RTS                             ; ABB4 39

* x에서 표적 +9가 있는 쪽. 출력: B와 target_side_x = 0 오른쪽, 1 같은 x, 2 왼쪽
foe_target_side_x
        LDB    #$01                     ; ABB5 c601
        LDY    <<9,X                    ; ABB7 10ae09
        LDA    <<-$0C,X                 ; ABBA a614
        SUBA   <<-$0C,Y                 ; ABBC a034
        BEQ    loc_ABC8                 ; ABBE 2708  같은 x: 1
        BCC    loc_ABC3                 ; ABC0 2401  표적이 왼쪽: 2
        NEGB                            ; ABC2 50  오른쪽: 0
loc_ABC3
        INCB                            ; ABC3 5c
        STB    target_side_x            ; ABC4 f73368  결과를 보관
        RTS                             ; ABC7 39
loc_ABC8
        STB    target_side_x            ; ABC8 f73368
        RTS                             ; ABCB 39

* 쓰이지 않음: 호출하는 곳을 찾지 못함. 표적이 x로 8픽셀 이내면 캐리 1
foe_target_same_x
        LDY    <<9,X                    ; ABCC 10ae09
        LDB    <<-$0C,X                 ; ABCF e614
        SUBB   <<-$0C,Y                 ; ABD1 e034
        ADDB   #$08                     ; ABD3 cb08
        CMPB   #$11                     ; ABD5 c111
        BHI    loc_AC03                 ; ABD7 222a  더 멂
        COMA                            ; ABD9 43  캐리 1
        RTS                             ; ABDA 39

* 쓰이지 않음: 호출하는 곳을 찾지 못함. 표적이 y로 40 픽셀 이내거나 80 보다 멀면 캐리 1
foe_target_y_40_80
        LDY    <<9,X                    ; ABDB 10ae09
        LDB    <<-$0A,X                 ; ABDE e616
        SUBB   <<-$0A,Y                 ; ABE0 e036
        TFR    B,A                      ; ABE2 1f98  A = y 거리
        ADDB   #$28                     ; ABE4 cb28
        CMPB   #$51                     ; ABE6 c151
        BHI    loc_ABEC                 ; ABE8 2202  40 초과
loc_ABEA
        COMA                            ; ABEA 43  캐리 1
        RTS                             ; ABEB 39
loc_ABEC
        ADDA   #$50                     ; ABEC 8b50
        CMPA   #$A1                     ; ABEE 81a1
        BHI    loc_ABEA                 ; ABF0 22f8  80 초과
        CLRA                            ; ABF2 4f  캐리 0
        RTS                             ; ABF3 39

* 쓰이지 않음: 호출하는 곳을 찾지 못함. 물체가 표적을 보고 있으면 캐리 1
foe_is_facing_target
        BSR    foe_target_side_x        ; ABF4 8dbf
        LDA    <<-3,X                   ; ABF6 a61d
        BMI    loc_AC00                 ; ABF8 2b06  오른쪽을 봄
        CMPB   #$02                     ; ABFA c102  왼쪽을 봄: 표적이 왼쪽인가?
        BNE    loc_AC03                 ; ABFC 2605
loc_ABFE
        COMA                            ; ABFE 43  캐리 1
        RTS                             ; ABFF 39
loc_AC00
        TSTB                            ; AC00 5d
        BEQ    loc_ABFE                 ; AC01 27fb  표적이 오른쪽인가?
loc_AC03
        CLRA                            ; AC03 4f  캐리 0
        RTS                             ; AC04 39

* 대부분 종류의 상태 -1: 내구력을 다 잃음. 종류별 스크립트, 위로 튕김; 상태 -2
foe_die_start
        LDA    <<-$0F,X                 ; AC05 a611
        CMPA   #$04                     ; AC07 8104  유형 4
        BEQ    loc_AC1C                 ; AC09 2711
        CMPA   #$14                     ; AC0B 8114
        BEQ    loc_AC21                 ; AC0D 2712  종류 $14 와 $15
        CMPA   #$15                     ; AC0F 8115
        BEQ    loc_AC21                 ; AC11 270e
        CMPA   #$20                     ; AC13 8120  종류 $20, $21: 스프라이트 하나
        BCC    loc_AC39                 ; AC15 2422
        LDU    #foe_die_script          ; AC17 ce6edc  나머지 모두
        BRA    foe_die_with             ; AC1A 2008
loc_AC1C
        LDU    #foe4_die_script         ; AC1C ce71fe  유형 4
        BRA    foe_die_with             ; AC1F 2003
loc_AC21
        LDU    #foe14_die_script        ; AC21 ce72a4  종류 $14, $15
foe_die_with
        JSR    script_set               ; AC24 bdbe31
        LDD    #$FDC0                   ; AC27 ccfdc0  위로 튕김, 프레임당 -2.25 픽셀
        STD    ,X                       ; AC2A ed84
        LDD    #$FFC0                   ; AC2C ccffc0  그리고 천천히 왼쪽으로, -0.25
        STD    <<-2,X                   ; AC2F ed1e
        LDD    #$3020                   ; AC31 cc3020  +5: 48 프레임 뒤 사라짐, +6: 32 프레임 동안 떨어짐
        STD    <<5,X                    ; AC34 ed05
        DEC    <<-$0E,X                 ; AC36 6a12  상태 -2
        RTS                             ; AC38 39
loc_AC39
        CLR    <<8,X                    ; AC39 6f08  부분 2와 3을 숨긴다
        CLR    <$20,X                   ; AC3B 6f8820
        LDU    #foe_explosion_script    ; AC3E ce72ba  폭발 스크립트
        BRA    foe_die_with             ; AC41 20e1

* 대부분 종류의 상태 -2: 32 프레임 떨어지고 48 프레임 뒤 기록을 비운다
foe_dying
        JSR    obj_animate              ; AC43 bdbe39
        LDA    <<-$0F,X                 ; AC46 a611
        CMPA   #$04                     ; AC48 8104  종류 4만 색이 바뀐다
        BNE    loc_AC71                 ; AC4A 2625
        LDA    <<-8,X                   ; AC4C a618
        CMPA   #$24                     ; AC4E 8124  스크립트가 코드 $24 에 이르면
        BNE    loc_AC71                 ; AC50 261f  아직 아님
        LDB    <<3,X                    ; AC52 e603
        ANDB   #$31                     ; AC54 c431  속성의 b5, b4, b0 을 유지하고 b7 과 b3 을 켠다
        ORB    #$88                     ; AC56 ca88
        STB    <<3,X                    ; AC58 e703
        LDA    #$01                     ; AC5A 8601  모든 부분의 스프라이트 코드 비트 / 색 바이트 = 1
        STA    <<-7,X                   ; AC5C a719
        STA    <$11,X                   ; AC5E a78811
        STA    <$29,X                   ; AC61 a78829
        LDA    <$1B,X                   ; AC64 a6881b  부분 2와 3의 속성
        ANDA   #$21                     ; AC67 8421
        ORA    #$80                     ; AC69 8a80
        STA    <$1B,X                   ; AC6B a7881b
        STA    <$33,X                   ; AC6E a78833
loc_AC71
        DEC    <<5,X                    ; AC71 6a05  48 프레임이 지남:
        LBEQ   foe_free                 ; AC73 1027f79b  기록을 비운다
        DEC    <<6,X                    ; AC77 6a06  이동은 32 프레임
        LBPL   foe_fall                 ; AC79 102afad2  중력과 이동
        RTS                             ; AC7D 39

* 종류 $0C: 60 프레임마다 직선탄을 쏜다. 플레이어의 탄은 앞면에서 튕기고 x + 15, y + 15 인 점만 맞는다. 관찰: 강철 방패 뒤에 무릎 꿇은 사수, 스테이지 6. 점수를 주지 않는다
* 명중 검사를 직접 하므로 상태 바이트 b6 은 0으로 남는다. +$0D = 첫 발까지 1, +$0F = 방패에 맞은 횟수
* 버그: 명중 검사가 상태 -1과 -2에서도 돈다. 죽는 중에 다시 맞으면 죽음을 처음부터 다시 시작한다(플레이에서 45 번 명중 중 41 번; 48 프레임이 아니라 56-126 프레임 뒤 사라짐)
foeC_shielded
        LDU    #foeC_states             ; AC7E ceac8a
        LSLB                            ; AC81 58
        JSR    [B,U]                    ; AC82 add5
        BRA    foeC_hit_test            ; AC84 2073  다음은 명중 검사
        FDB    foe_dying                ; AC86  상태 -2
        FDB    foe_die_start            ; AC88  상태 -1

* 0 시작, 1 대기 후 발사, 2 발사 후, 3 달리기(여기서는 들어가지 않음)
foeC_states
        FDB    foeC_start               ; AC8A
        FDB    foeC_fire                ; AC8C
        FDB    foeC_after_shot          ; AC8E
        FDB    foe_run                  ; AC90

foeC_start
        LDA    #$01                     ; AC92 8601  첫 발은 다음 프레임
        STA    <<5,X                    ; AC94 a705
        JSR    foe_start_run            ; AC96 bda4f6  방향, 상태 바이트, 상태 1. 달리기 스크립트는 아래에서 교체
        LDA    <<-$10,X                 ; AC99 a610
        ANDA   #$BF                     ; AC9B 84bf  보통 명중 검사는 이것을 건너뛰어야 한다
        STA    <<-$10,X                 ; AC9D a710
        LDD    #$0100                   ; AC9F cc0100
        STA    <<$0D,X                  ; ACA2 a70d  첫 발 전에는 맞지 않는다
        STB    <<$0F,X                  ; ACA4 e70f  아직 방패 명중 없음
        LDU    #foeC_wait_pic           ; ACA6 ce6fa0  대기 그림
        JMP    script_set               ; ACA9 7ebe31

foeC_fire
        DEC    <<5,X                    ; ACAC 6a05
        BNE    loc_ACE4                 ; ACAE 2634
        LDU    #foeC_fire_script        ; ACB0 ce6f92  발사 스크립트
        JSR    script_set               ; ACB3 bdbe31
        CLR    <<$0D,X                  ; ACB6 6f0d  이제부터 맞을 수 있다
        LDA    #$1C                     ; ACB8 861c  28프레임
        STA    <<5,X                    ; ACBA a705
        INC    <<-$0E,X                 ; ACBC 6c12  상태 2
        JSR    eshot_fire               ; ACBE bda059
        BCC    loc_ACE4                 ; ACC1 2421  쏠 수 없음
        LDA    <<-$0C,Y                 ; ACC3 a634
        ADDA   #$0C                     ; ACC5 8b0c  총구: 오른쪽 12, 아래 4
        STA    <<-$0C,Y                 ; ACC7 a734
        LDB    <<-$0A,Y                 ; ACC9 e636
        ADDB   #$04                     ; ACCB cb04
        STB    <<-$0A,Y                 ; ACCD e736
        LDA    #$80                     ; ACCF 8680  탄을 오른쪽으로 나는 것으로 표시
        STA    <<-3,Y                   ; ACD1 a73d
        PSHS   X                        ; ACD3 3410
        TFR    Y,X                      ; ACD5 1f21
        LDU    #eshot_large_pic         ; ACD7 ce7174  탄 그림
        JSR    script_set               ; ACDA bdbe31
        LDB    #$0C                     ; ACDD c60c  발사 소리
        JSR    sound_request            ; ACDF bd89a3
        PULS   X                        ; ACE2 3510
loc_ACE4
        RTS                             ; ACE4 39

foeC_after_shot
        JSR    obj_animate              ; ACE5 bdbe39
        DEC    <<5,X                    ; ACE8 6a05
        BNE    loc_ACE4                 ; ACEA 26f8
        LDA    #$20                     ; ACEC 8620  32 프레임 뒤 다음 발
        STA    <<5,X                    ; ACEE a705
        LDU    #foeC_wait_pic           ; ACF0 ce6fa0  대기 그림
        JSR    script_set               ; ACF3 bdbe31
        DEC    <<-$0E,X                 ; ACF6 6a12  상태 1
        RTS                             ; ACF8 39

* 플레이어 탄 18 개(X = $1390)를 약점과 방패에 대해 검사한다
foeC_hit_test
        LDA    <<$0D,X                  ; ACF9 a60d
        BNE    loc_ACE4                 ; ACFB 26e7  아직 쏘지 않음
        LDU    #p1_shots                ; ACFD ce1390
        LDA    #$12                     ; AD00 8612  탄 18 개
        STA    <tmp54                   ; AD02 9754
        LDA    <<-$0C,X                 ; AD04 a614
        ADDA   #$0F                     ; AD06 8b0f  약점 x + 15, y + 15 를 tmp55 / tmp56 에
        LDB    <<-$0A,X                 ; AD08 e616
        ADDB   #$0F                     ; AD0A cb0f
        STD    <tmp55                   ; AD0C dd55
        ADDA   #$10                     ; AD0E 8b10  방패는 16 픽셀 더 오른쪽
        STA    <tmp57                   ; AD10 9757
loc_AD12
        LDB    <<-$10,U                 ; AD12 e650
        CMPB   #$C0                     ; AD14 c1c0  탄이 활성 아님
        BCS    loc_AD81                 ; AD16 2569
        LDA    <tmp55                   ; AD18 9655
        CMPA   #$10                     ; AD1A 8110  왼쪽 경계(한 바퀴 돎): 방패만
        BCS    loc_AD3A                 ; AD1C 251c
        LDA    <<5,U                    ; AD1E a645  탄의 x(+5)
        SUBA   <tmp55                   ; AD20 9055
        ADDA   #$0B                     ; AD22 8b0b  11 픽셀 이내
        CMPA   #$17                     ; AD24 8117
        BHI    loc_AD3A                 ; AD26 2212
        LDB    <<6,U                    ; AD28 e646  탄의 y(+6)
        SUBB   <tmp56                   ; AD2A d056
        ADDB   #$0B                     ; AD2C cb0b  11 픽셀 이내
        CMPB   #$17                     ; AD2E c117
        BHI    loc_AD3A                 ; AD30 2208
        CLR    <<-$10,U                 ; AD32 6f50  약점 명중: 탄을 제거
        LDD    #$FF00                   ; AD34 ccff00  그리고 죽는다(상태 -1)
        STD    <<-$0E,X                 ; AD37 ed12
        RTS                             ; AD39 39
loc_AD3A
        LDA    <<5,U                    ; AD3A a645
        SUBA   <tmp57                   ; AD3C 9057
        ADDA   #$08                     ; AD3E 8b08  방패에서 x로 8픽셀 이내이고
        CMPA   #$11                     ; AD40 8111
        BHI    loc_AD81                 ; AD42 223d
        LDA    <<6,U                    ; AD44 a646
        SUBA   <tmp56                   ; AD46 9056
        ADDA   #$0E                     ; AD48 8b0e  y로 14 픽셀 이내?
        CMPA   #$1D                     ; AD4A 811d
        BHI    loc_AD81                 ; AD4C 2233
        PSHS   U                        ; AD4E 3440
        LDB    #$07                     ; AD50 c607  방패 소리
        JSR    sound_request            ; AD52 bd89a3
        PULS   U                        ; AD55 3540
        LDA    <<-$10,U                 ; AD57 a650
        ANDA   #$BF                     ; AD59 84bf  탄은 소모됨
        STA    <<-$10,U                 ; AD5B a750
        LDA    <<7,U                    ; AD5D a647
        CMPA   #$02                     ; AD5F 8102  탄 유형 +7 = 2 는 다르게 끝난다
        BNE    loc_AD6C                 ; AD61 2609
        LDD    #$03FF                   ; AD63 cc03ff  탄의 상태 3, 단계 -1
        STD    <<-$0E,U                 ; AD66 ed52
        LDB    #$08                     ; AD68 c608
        BRA    loc_AD71                 ; AD6A 2005
loc_AD6C
        LDD    #$0008                   ; AD6C cc0008  단계 0. 둘 다: 충돌을 표시, +7 = 8
        STA    <<-$0D,U                 ; AD6F a753
loc_AD71
        STB    <<7,U                    ; AD71 e747
        INC    <<$0F,X                  ; AD73 6c0f  방패 명중을 센다
        LDA    <<$0F,X                  ; AD75 a60f
        CMPA   #$0F                     ; AD77 810f  15 번째도 죽인다
        BNE    loc_AD81                 ; AD79 2606
        LDD    #$FF00                   ; AD7B ccff00  상태 -1
        STD    <<-$0E,X                 ; AD7E ed12
        RTS                             ; AD80 39
loc_AD81
        LEAU   <$18,U                   ; AD81 33c818  다음 탄
        DEC    <tmp54                   ; AD84 0a54
        BNE    loc_AD12                 ; AD86 268a
        RTS                             ; AD88 39

* 종류 6: 빈 핸들러, 실행되지 않는다. 만드는 코드가 없다(통로 밖에서는)
foe6_none
        RTS                             ; AD89 39

* 쓰이지 않음: 호출하는 곳을 찾지 못함. $18 바이트 기록을 $18 개만 지운다, 적 10 개 중 8개
foes_clear_8
        LDU    #soldiers                ; AD8A ce1660
        LDA    #$18                     ; AD8D 8618

* U부터 $18 바이트 기록 A개를 비운다(상태 바이트 = 0)
objs_clear
        CLRB                            ; AD8F 5f
loc_AD90
        STB    <<-$10,U                 ; AD90 e750  상태 바이트
        LEAU   <$18,U                   ; AD92 33c818  다음 기록
        DECA                            ; AD95 4a
        BNE    loc_AD90                 ; AD96 26f8
        RTS                             ; AD98 39

* 루틴이 없는 종류의 빈 핸들러
foe_none
        RTS                             ; AD99 39

* 종류 $0A 와 $0E: 숨은 사수. 열고, 쏘고, 다시 숨는다. +$30/+$31 = 원래 위치, +7 = 돌아온 횟수. 스테이지 0에서 관찰: $0A 벽 뒤에서 일어서는 저격수, $0E 풀밭에 엎드린 저격수
* 종류 $0A 는 8방향으로 겨누고 종류 $0E 는 수평으로 쏜다. 죽어도 난이도 / 4 번까지 돌아온다.
foeA_popup
        LDU    #foeA_states             ; AD9A ceadb7
        LSLB                            ; AD9D 58
        JSR    [B,U]                    ; AD9E add5  상태 핸들러
        LDA    <scroll_dy               ; ADA0 96b9  원래 위치는 x로 스크롤을 따라가고,
        NEGA                            ; ADA2 40
        ADDA   <$30,X                   ; ADA3 ab8830
        STA    <$30,X                   ; ADA6 a78830
        LDA    <scroll_dx               ; ADA9 96b8  y로도 따라간다
        NEGA                            ; ADAB 40
        ADDA   <$31,X                   ; ADAC ab8831
        STA    <$31,X                   ; ADAF a78831
        RTS                             ; ADB2 39
        FDB    foeA_dying               ; ADB3  상태 -2: 복귀를 위한 전용 핸들러
        FDB    foe_die_start            ; ADB5  상태 -1

* 0 시작, 1 동작
foeA_states
        FDB    foeA_start               ; ADB7
        FDB    foeA_work                ; ADB9

foeA_start
        CLR    <<7,X                    ; ADBB 6f07  아직 돌아온 적 없음

* foeA_dying 이 다시 들어온다
foeA_restart
        LDA    #$40                     ; ADBD 8640
        STA    <<5,X                    ; ADBF a705  64 프레임 숨어 있음
        LDA    <<-$0C,X                 ; ADC1 a614
        LDB    <<-$0A,X                 ; ADC3 e616
        STD    <$30,X                   ; ADC5 ed8830  원래 위치
        LDU    #foeE_open_script        ; ADC8 ce7072  종류 $0E 의 스크립트
        LDA    <<-$0F,X                 ; ADCB a611
        CMPA   #$0A                     ; ADCD 810a
        BNE    loc_ADD9                 ; ADCF 2608  유형 $0E
        LDA    #$80                     ; ADD1 8680  종류 $0A: 아직 맞지 않음
        JSR    foe_set_status           ; ADD3 bda413
        LDU    #foeA_open_script        ; ADD6 ce702a  그 종류의 열리는 스크립트
loc_ADD9
        JSR    script_set               ; ADD9 bdbe31
        INC    <<-$0E,X                 ; ADDC 6c12  상태 1
        CLR    <<-$0D,X                 ; ADDE 6f13
        RTS                             ; ADE0 39

* 상태 1, 하위 상태별
foeA_work
        LDU    #foeA_substates          ; ADE1 ceade9
        LDA    <<-$0D,X                 ; ADE4 a613
        LSLA                            ; ADE6 48
        JMP    [A,U]                    ; ADE7 6ed6

* 0 숨음, 1 열고 발사, 2 발사 후, 3 닫기
foeA_substates
        FDB    foeA_hidden              ; ADE9
        FDB    foeA_fire                ; ADEB
        FDB    foeA_after_shot          ; ADED
        FDB    foeA_close               ; ADEF

foeA_hidden
        DEC    <<5,X                    ; ADF1 6a05
        BNE    loc_ADFC                 ; ADF3 2607
        LDD    #$2000                   ; ADF5 cc2000  32 프레임 열림, 0발
        STD    <<5,X                    ; ADF8 ed05
        INC    <<-$0D,X                 ; ADFA 6c13  하위 상태 1
loc_ADFC
        RTS                             ; ADFC 39

foeA_fire
        JSR    obj_animate              ; ADFD bdbe39
        DEC    <<5,X                    ; AE00 6a05
        BNE    loc_ADFC                 ; AE02 26f8  아직 아님
        LDA    #$C1                     ; AE04 86c1  이제부터 맞을 수 있다
        STA    <<-$10,X                 ; AE06 a710
        LDA    <<-$0F,X                 ; AE08 a611
        CMPA   #$0A                     ; AE0A 810a
        BNE    foeE_fire                ; AE0C 2619  유형 $0E
        JSR    foe_aim_at_target        ; AE0E bda7f4  표적의 섹터를 -3 에
        JSR    eshot_fire               ; AE11 bda059
        BCC    loc_AE19                 ; AE14 2403  쏠 수 없음
        JSR    eshot_take_aim_speed     ; AE16 bdb1a3  조준 속도에 랭크 배율 적용
loc_AE19
        LDU    #foeA_fire_level_script  ; AE19 ce7056  섹터 0의 발사 스크립트(수평, 오른쪽)
        LDA    <<-3,X                   ; AE1C a61d
        ANDA   #$7F                     ; AE1E 847f
        BEQ    loc_AE25                 ; AE20 2703  섹터 0?
        LDU    #foeA_fire_other_script  ; AE22 ce7064  나머지 모든 섹터의 스크립트
loc_AE25
        BRA    foeA_fired               ; AE25 201b
foeE_fire
        JSR    eshot_fire               ; AE27 bda059  이전 방향으로 직선탄
        BCC    loc_AE32                 ; AE2A 2406
        LDA    #$06                     ; AE2C 8606  6 픽셀 더 낮음
        ADDA   <<-$0A,Y                 ; AE2E ab36
        STA    <<-$0A,Y                 ; AE30 a736
loc_AE32
        JSR    foe_face_target          ; AE32 bda7e2  이제야 표적 쪽으로 돈다
        LDB    #$04                     ; AE35 c604  4 = 왼쪽
        LDA    <<-3,X                   ; AE37 a61d
        BPL    loc_AE3D                 ; AE39 2a02
        LDB    #$80                     ; AE3B c680  $80 = 오른쪽
loc_AE3D
        STB    <<-3,X                   ; AE3D e71d
        LDU    #foeE_fire_script        ; AE3F ce7082  발사 스크립트
foeA_fired
        JSR    script_set               ; AE42 bdbe31
        LDA    #$60                     ; AE45 8660  다음 발까지 96 프레임,
        LDB    <difficulty              ; AE47 d64c
        CMPB   #$02                     ; AE49 c102
        BLS    loc_AE4F                 ; AE4B 2302  난이도 3 이상: 48
        LDA    #$30                     ; AE4D 8630
loc_AE4F
        STA    <<5,X                    ; AE4F a705
        INC    <<6,X                    ; AE51 6c06  발수를 센다
        INC    <<-$0D,X                 ; AE53 6c13  하위 상태 2
        RTS                             ; AE55 39

foeA_after_shot
        JSR    obj_animate              ; AE56 bdbe39
        DEC    <<5,X                    ; AE59 6a05
        BNE    loc_AE9A                 ; AE5B 263d
        LDA    #$30                     ; AE5D 8630  48 프레임 뒤 다음 발
        STA    <<5,X                    ; AE5F a705
        LDU    #foeA_open_pic           ; AE61 ce704e  열린 그림, 종류 $0A
        LDA    <<-$0F,X                 ; AE64 a611
        CMPA   #$0A                     ; AE66 810a
        BEQ    loc_AE6D                 ; AE68 2703
        LDU    #foeE_open_pic           ; AE6A ce708a  유형 $0E
loc_AE6D
        JSR    script_set               ; AE6D bdbe31
        DEC    <<-$0D,X                 ; AE70 6a13  하위 상태 1: 다시 발사
        LDA    <difficulty              ; AE72 964c  연속 발수: 난이도 / 4 + 1
        LSRA                            ; AE74 44
        LSRA                            ; AE75 44
        INCA                            ; AE76 4c
        STA    <tmp55                   ; AE77 9755
        LDA    <<6,X                    ; AE79 a606
        CMPA   <tmp55                   ; AE7B 9155
        BCS    loc_AE9A                 ; AE7D 251b  아직 다 쏘지 않음
        LDA    #$81                     ; AE7F 8681  더는 맞지 않음
        STA    <<-$10,X                 ; AE81 a710
        LDU    #foeA_close_script       ; AE83 ce703c  닫히는 스크립트, 종류 $0A
        LDA    <<-$0F,X                 ; AE86 a611
        CMPA   #$0A                     ; AE88 810a
        BEQ    loc_AE8F                 ; AE8A 2703
        LDU    #foeE_close_script       ; AE8C ce707a  유형 $0E
loc_AE8F
        JSR    script_set               ; AE8F bdbe31
        LDA    #$16                     ; AE92 8616  22프레임
        STA    <<5,X                    ; AE94 a705
        INC    <<-$0D,X                 ; AE96 6c13  하위 상태 1 + 2 = 3
        INC    <<-$0D,X                 ; AE98 6c13
loc_AE9A
        RTS                             ; AE9A 39

foeA_close
        JSR    obj_animate              ; AE9B bdbe39
        DEC    <<5,X                    ; AE9E 6a05
        BNE    loc_AE9A                 ; AEA0 26f8
        LDA    #$40                     ; AEA2 8640  64 프레임 숨어 있음
        STA    <<5,X                    ; AEA4 a705
        CLR    <<-$0D,X                 ; AEA6 6f13  하위 상태 0
loc_AEA8
        RTS                             ; AEA8 39

* 상태 -2: 보통의 죽음. 기록이 비면 원래 위치에서 다시 쓴다
foeA_dying
        JSR    foe_dying                ; AEA9 bdac43
        LDA    <<-$10,X                 ; AEAC a610
        BNE    loc_AEA8                 ; AEAE 26f8  죽는 스크립트가 아직 실행 중
        LDA    #$01                     ; AEB0 8601  내구력 1
        STA    <$2E,X                   ; AEB2 a7882e
        LDD    <$30,X                   ; AEB5 ec8830  원래 위치
        STA    <<-$0C,X                 ; AEB8 a714
        STB    <<-$0A,X                 ; AEBA e716
        INC    <<7,X                    ; AEBC 6c07  복귀를 센다
        LDA    <<7,X                    ; AEBE a607
        LDB    <difficulty              ; AEC0 d64c  난이도 / 4 + 1:
        LSRB                            ; AEC2 54
        LSRB                            ; AEC3 54
        INCB                            ; AEC4 5c  이만큼 죽으면 돌아오지 않는다
        STB    <tmp55                   ; AEC5 d755
        CMPA   <tmp55                   ; AEC7 9155
        BCC    loc_AEA8                 ; AEC9 24dd
        LDA    <auto_scroll             ; AECB 96e5  auto_scroll 가 켜짐: 아무도 돌아오지 않는다
        BNE    loc_AEA8                 ; AECD 26d9
        LDD    #$8100                   ; AECF cc8100  표시됨, 맞지 않음
        STA    <<-$10,X                 ; AED2 a710
        STB    <<-$0E,X                 ; AED4 e712
        JMP    foeA_restart             ; AED6 7eadbd  상태 0과 같지만 카운터는 지우지 않는다
