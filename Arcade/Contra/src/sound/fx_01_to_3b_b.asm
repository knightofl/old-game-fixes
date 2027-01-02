* fx_01_to_3b_b - 시작 주소 $D25D
* 효과음 프로그램 $01-$3B, 뒷부분.

* 사운드 $3A의 음색 데이터: 양쪽, 피드백 0, 연결 4 = 캐리어 2개
fx_3a_patch
        FCB    $C4,$00,$00,$46,$17,$15,$1F,$00,$05,$32,$8B,$10,$0B,$80,$F8,$46,$1C,$15,$1F,$00,$01,$72,$8B,$10,$0B,$40,$F8 ; D25D

* 사운드 $3A : 키 온 한 번, C#4, 3 * 160 틱( 0.96 초), 시작 뒤 변화 없음.
* 레벨 호출은 연결 2를 받지만 음색 데이터는 4다: C2 만 레벨 7 + 8을 받고, 캐리어 C1 은 음색 데이터의 $0B + 8을 유지해 3 dB 작다(측정함). 실수인지 의도인지는 미확인.
* 메인 CPU가 b0:7C9E 에서 요청. 게임에서: 이름 입력, 버튼
fx_3a_start
        LDU    #fx_3a_patch             ; D278 ced25d  양쪽, 연결 4
        JSR    ym_load_effect           ; D27B bd8474  키 오프, 음색 데이터를 채널에 씀
        LDA    #$07                     ; D27E 8607  시작 감쇠 $07
        LDB    #$02                     ; D280 c602  연결 2, 그러나 음색 데이터는 4
        JSR    ym_set_level             ; D282 bdf3e5
        LDA    #$A0                     ; D285 86a0  160틱(0.32초)
        STA    fx3a_tick                ; D287 b762c0
        LDA    #$03                     ; D28A 8603  구간 3개
        STA    fx3a_repeats             ; D28C b762c1
        LDD    #$0C00                   ; D28F cc0c00  C#4
        JSR    ym_set_pitch             ; D292 bd850c
        JSR    ym_key_on                ; D295 bd84e3
        LDU    #fx_3a_step              ; D298 ced29e  다음 틱부터의 핸들러
        STU    ,Y                       ; D29B efa4
loc_D29D
        RTS                             ; D29D 39
fx_3a_step
        DEC    fx3a_tick                ; D29E 7a62c0
        BNE    loc_D29D                 ; D2A1 26fa
        LDA    #$A0                     ; D2A3 86a0  다음 구간, 같은 길이
        STA    fx3a_tick                ; D2A5 b762c0
        DEC    fx3a_repeats             ; D2A8 7a62c1
        BNE    loc_D29D                 ; D2AB 26f0
        JMP    fx_end                   ; D2AD 7ecb2d  시간이 다 됨

* 사운드 $1A의 음색 데이터: 양쪽, 피드백 0, 연결 7 = 캐리어 4개
fx_1a_patch
        FCB    $C7,$00,$00,$72,$00,$10,$0F,$00,$0F,$72,$00,$0E,$07,$40,$0F,$32,$00,$0E,$0A,$C0,$0F,$34,$00,$10,$00,$8C,$1F ; D2B0

* 사운드 $1A : 384 틱( 0.77 초). F1 에서 시작. 틱마다 표의 한 단계: 첫째 표는 음높이가 $21 = A#2에 이를 때까지 16 틱마다 +1씩 밀리고, 그 뒤 둘째 표는 -1씩 밀린다.
* 마지막 96 틱에는 감쇠가 16 틱마다 1씩 는다.
* 메인 CPU가 EE01 에서 요청. 게임에서: 보스 34
fx_1a_start
        LDU    #fx_1a_patch             ; D2CB ced2b0  양쪽, 연결 7
        JSR    ym_load_effect           ; D2CE bd8474  키 오프, 음색 데이터를 채널에 씀
        LDD    #$0A07                   ; D2D1 cc0a07  감쇠 $0A, 연결 7
        STA    fx1a_atten               ; D2D4 b7610e  다음 단계용으로 보관
        JSR    ym_set_level             ; D2D7 bdf3e5
        LDD    #$0180                   ; D2DA cc0180  384틱(0.77초)
        STD    fx1a_timer               ; D2DD fd6108
        LDA    #$10                     ; D2E0 8610  반음 16 = F1
        STA    fx1a_pitch               ; D2E2 b7610c
        JSR    ym_set_semitone          ; D2E5 bdf3c3
        CLR    fx1a_fade_tick           ; D2E8 7f610a
        CLR    fx1a_wob_tick            ; D2EB 7f610b
        CLR    fx1a_falling             ; D2EE 7f610f  상승 표로 시작
        CLR    fx1a_wob_idx             ; D2F1 7f610d  표의 처음
        JSR    ym_key_on                ; D2F4 bd84e3
        LDU    #fx_1a_step              ; D2F7 ced2fd  다음 틱부터의 핸들러
        STU    ,Y                       ; D2FA efa4
        RTS                             ; D2FC 39
fx_1a_step
        LDX    fx1a_timer               ; D2FD be6108  남은 틱
        LEAX   <<-1,X                   ; D300 301f  한 틱 감소
        STX    fx1a_timer               ; D302 bf6108
        BNE    loc_D30A                 ; D305 2603
        JMP    fx_end                   ; D307 7ecb2d  시간이 다 됨
loc_D30A
        CMPX   #$0060                   ; D30A 8c0060  마지막 96틱
        BCC    loc_D329                 ; D30D 241a
        INC    fx1a_fade_tick           ; D30F 7c610a
        LDA    fx1a_fade_tick           ; D312 b6610a
        CMPA   #$10                     ; D315 8110  16틱마다
        BNE    loc_D329                 ; D317 2610
        CLR    fx1a_fade_tick           ; D319 7f610a
        LDA    fx1a_atten               ; D31C b6610e
        ADDA   #$01                     ; D31F 8b01  한 단계(0.75 dB) 작게
        STA    fx1a_atten               ; D321 b7610e  다음 단계용으로 보관
        LDB    #$07                     ; D324 c607  음색 데이터의 연결 7
        JSR    ym_set_level             ; D326 bdf3e5
loc_D329
        INC    fx1a_wob_tick            ; D329 7c610b
        LDA    fx1a_wob_tick            ; D32C b6610b
        CMPA   #$01                     ; D32F 8101  늘 도달: 틱마다 한 단계
        BCS    loc_D367                 ; D331 2534
        CLR    fx1a_wob_tick            ; D333 7f610b
        INC    fx1a_wob_idx             ; D336 7c610d  표의 다음 항목
        LDB    fx1a_wob_idx             ; D339 f6610d
        ANDB   #$0F                     ; D33C c40f
        TST    fx1a_falling             ; D33E 7d610f  어느 방향인가
        BNE    loc_D348                 ; D341 2605
        LDX    #fx_1a_rise_steps        ; D343 8ed368  상승 표
        BRA    loc_D34B                 ; D346 2003
loc_D348
        LDX    #fx_1a_fall_steps        ; D348 8ed378  하강 표
loc_D34B
        LDA    fx1a_pitch               ; D34B b6610c
        ADDA   B,X                      ; D34E ab85  부호 있는 변화량, 변수에 보관
        STA    fx1a_pitch               ; D350 b7610c
        TST    fx1a_falling             ; D353 7d610f  이미 방향이 바뀜: 검사 안 함
        BNE    loc_D364                 ; D356 260c
        CMPA   #$21                     ; D358 8121  꼭대기에 닿음(또는 0 아래)?
        BCS    loc_D364                 ; D35A 2508
        LDB    #$01                     ; D35C c601  이제부터 하강 표
        STB    fx1a_falling             ; D35E f7610f
        CLR    fx1a_wob_idx             ; D361 7f610d  표의 처음
loc_D364
        JSR    ym_set_semitone          ; D364 bdf3c3  새 음높이, 보이스는 계속 울림
loc_D367
        RTS                             ; D367 39

* 상승 중 사운드 $1A 의 부호 있는 반음 변화량, 틱마다 하나, 합 +1
fx_1a_rise_steps
        FCB    $FE,$03,$FB,$03,$02,$06,$08,$F1 ; D368
        FCB    $04,$FE,$02,$03,$FB,$06,$08,$F1 ; D370

* 하강 중의 같은 표: 항목 8만 다름(4 대신 2), 합 -1
fx_1a_fall_steps
        FCB    $FE,$03,$FB,$03,$02,$06,$08,$F1 ; D378
        FCB    $02,$FE,$02,$03,$FB,$06,$08,$F1 ; D380

* 사운드 $1B의 음색 데이터: 양쪽, 피드백 4, 연결 2 = 캐리어 1개(C2)
fx_1b_patch
        FCB    $E2,$00,$00,$01,$11,$1A,$00,$40,$F4,$01,$1F,$1A,$00,$80,$F4,$03,$20,$1A,$00,$80,$F4,$01,$10,$DA,$80,$00,$F4 ; D388

* 사운드 $1B : 224 틱( 0.45 초): F1, 96 틱 뒤 한 반음 위에서 새로 키 온.
* 메인 CPU가 EA5E EAAE 에서 요청. 게임에서: 마지막 보스( 3A ) 명중
fx_1b_start
        LDU    #fx_1b_patch             ; D3A3 ced388  양쪽, 연결 2
        JSR    ym_load_effect           ; D3A6 bd8474  키 오프, 음색 데이터를 채널에 씀
        LDD    #$0002                   ; D3A9 cc0002  감쇠 $00, 연결 2
        JSR    ym_set_level             ; D3AC bdf3e5
        LDD    #$00E0                   ; D3AF cc00e0  224틱(0.45초)
        STD    fx1b_timer               ; D3B2 fd6110
        LDA    #$10                     ; D3B5 8610  반음 16 = F1
        STA    fx1b_pitch               ; D3B7 b76112
        JSR    ym_set_semitone          ; D3BA bdf3c3
        JSR    ym_key_on                ; D3BD bd84e3
        LDU    #fx_1b_step              ; D3C0 ced3c6  다음 틱부터의 핸들러
        STU    ,Y                       ; D3C3 efa4
        RTS                             ; D3C5 39
fx_1b_step
        LDX    fx1b_timer               ; D3C6 be6110  남은 틱
        LEAX   <<-1,X                   ; D3C9 301f  한 틱 감소
        STX    fx1b_timer               ; D3CB bf6110
        BNE    loc_D3D3                 ; D3CE 2603
        JMP    fx_end                   ; D3D0 7ecb2d  시간이 다 됨
loc_D3D3
        CMPX   #$0080                   ; D3D3 8c0080  96 틱 뒤
        BNE    loc_D3E9                 ; D3D6 2611
        JSR    ym_key_off               ; D3D8 bd84fc  이전 음을 끔
        LDA    fx1b_pitch               ; D3DB b66112
        ADDA   #$01                     ; D3DE 8b01  1반음 위
        STA    fx1b_pitch               ; D3E0 b76112
        JSR    ym_set_semitone          ; D3E3 bdf3c3
        JSR    ym_key_on                ; D3E6 bd84e3
loc_D3E9
        RTS                             ; D3E9 39

* 사운드 $17의 음색 데이터: 양쪽, 피드백 5, 연결 6 = 캐리어 3개
fx_17_patch
        FCB    $EE,$00,$00,$01,$24,$1F,$00,$00,$F9,$01,$00,$0F,$08,$00,$F9,$01,$00,$0B,$0B,$80,$09,$01,$00,$CD,$88,$00,$19 ; D3EA

* 사운드 $17 : 800 틱( 1.60 초). F7 에서 시작, 36 틱마다 1반음 아래로. 처음 32 틱이 지나면 감쇠가 32 틱마다 1씩 는다.
* 메인 CPU가 AA79 에서 요청. 게임에서: 보병 유형 8의 발사
fx_17_start
        LDU    #fx_17_patch             ; D405 ced3ea  양쪽, 연결 6
        JSR    ym_load_effect           ; D408 bd8474  키 오프, 음색 데이터를 채널에 씀
        LDD    #$0C06                   ; D40B cc0c06  감쇠 $0C, 연결 6
        STA    fx17_atten               ; D40E b76325  다음 단계용으로 보관
        JSR    ym_set_level             ; D411 bdf3e5
        LDD    #$0320                   ; D414 cc0320  800틱(1.60초)
        STD    fx17_timer               ; D417 fd6320
        CLR    fx17_glide_tick          ; D41A 7f6322
        CLR    fx17_fade_tick           ; D41D 7f6323
        LDA    #$58                     ; D420 8658  반음 88 = F7
        STA    fx17_pitch               ; D422 b76324
        JSR    ym_set_semitone          ; D425 bdf3c3
        JSR    ym_key_on                ; D428 bd84e3
        LDU    #fx_17_step              ; D42B ced431  다음 틱부터의 핸들러
        STU    ,Y                       ; D42E efa4
        RTS                             ; D430 39
fx_17_step
        LDX    fx17_timer               ; D431 be6320  남은 틱
        LEAX   <<-1,X                   ; D434 301f  한 틱 감소
        STX    fx17_timer               ; D436 bf6320
        BNE    loc_D43E                 ; D439 2603
        JMP    fx_end                   ; D43B 7ecb2d  시간이 다 됨
loc_D43E
        CMPX   #$0300                   ; D43E 8c0300  처음 32 틱: 페이드 없음
        BGT    loc_D45B                 ; D441 2e18
        INC    fx17_fade_tick           ; D443 7c6323
        LDA    fx17_fade_tick           ; D446 b66323
        CMPA   #$20                     ; D449 8120  32틱마다
        BCS    loc_D45B                 ; D44B 250e
        CLR    fx17_fade_tick           ; D44D 7f6323
        INC    fx17_atten               ; D450 7c6325
        LDA    fx17_atten               ; D453 b66325  한 단계 작게
        LDB    #$06                     ; D456 c606  음색 데이터의 연결 6
        JSR    ym_set_level             ; D458 bdf3e5
loc_D45B
        INC    fx17_glide_tick          ; D45B 7c6322
        LDA    fx17_glide_tick          ; D45E b66322
        CMPA   #$24                     ; D461 8124  36틱마다
        BNE    loc_D474                 ; D463 260f
        CLR    fx17_glide_tick          ; D465 7f6322
        LDA    fx17_pitch               ; D468 b66324
        DECA                            ; D46B 4a  한 단계 아래로
        BMI    loc_D474                 ; D46C 2b06  0에 머묾
        STA    fx17_pitch               ; D46E b76324
        JSR    ym_set_semitone          ; D471 bdf3c3  새 음높이, 보이스는 계속 울림
loc_D474
        RTS                             ; D474 39

* 사운드 $05의 음색 데이터: 양쪽, 피드백 7, 연결 0 = 캐리어 1개(C2)
fx_05_patch
        FCB    $F8,$00,$00,$00,$16,$1F,$1F,$C0,$2F,$20,$10,$10,$1F,$00,$AA,$50,$10,$10,$10,$80,$35,$40,$00,$1F,$00,$00,$0A ; D475

* 사운드 $05 : 96 틱( 0.19 초). C#4에서 시작, 3틱마다 1단계 아래로.
* 메인 CPU가 8F82 9859 에서 요청. 게임에서: 플레이어가 점프 뒤 착지
fx_05_start
        LDU    #fx_05_patch             ; D490 ced475  양쪽, 연결 0
        JSR    ym_load_effect           ; D493 bd8474  키 오프, 음색 데이터를 채널에 씀
        LDD    #$0800                   ; D496 cc0800  감쇠 $08, 연결 0
        JSR    ym_set_level             ; D499 bdf3e5
        LDD    #$0060                   ; D49C cc0060  96틱(0.19초)
        STD    fx05_timer               ; D49F fd6130
        CLR    fx05_glide_tick          ; D4A2 7f6132
        LDA    #$40                     ; D4A5 8640  음 C#4
        STA    fx05_pitch               ; D4A7 b76133
        JSR    ym_set_note              ; D4AA bdf39d
        JSR    ym_key_on                ; D4AD bd84e3
        LDU    #fx_05_step              ; D4B0 ced4b6  다음 틱부터의 핸들러
        STU    ,Y                       ; D4B3 efa4
        RTS                             ; D4B5 39
fx_05_step
        LDX    fx05_timer               ; D4B6 be6130  남은 틱
        LEAX   <<-1,X                   ; D4B9 301f  한 틱 감소
        STX    fx05_timer               ; D4BB bf6130
        BNE    loc_D4C3                 ; D4BE 2603
        JMP    fx_end                   ; D4C0 7ecb2d  시간이 다 됨
loc_D4C3
        INC    fx05_glide_tick          ; D4C3 7c6132
        LDA    fx05_glide_tick          ; D4C6 b66132
        CMPA   #$03                     ; D4C9 8103  3틱마다
        BNE    fx_rts_b                 ; D4CB 260d
        CLR    fx05_glide_tick          ; D4CD 7f6132
        LDA    fx05_pitch               ; D4D0 b66133
        DECA                            ; D4D3 4a  한 단계 아래로
        STA    fx05_pitch               ; D4D4 b76133
        JSR    ym_set_note              ; D4D7 bdf39d  새 음높이, 보이스는 계속 울림
fx_rts_b
        RTS                             ; D4DA 39

* 사운드 $39 첫째 부분의 음색 데이터: 양쪽, 피드백 0, 연결 0 = 캐리어 1개(C2)
fx_39_patch1
        FCB    $C0,$00,$00,$30,$20,$8A,$13,$CE,$18,$51,$20,$CD,$12,$C8,$07,$20,$05,$10,$0B,$88,$36,$70,$00,$10,$9E,$0A,$0F ; D4DB

* 사운드 $39 둘째 부분의 음색 데이터: 양쪽, 피드백 0, 연결 1 = 캐리어 1개(C2)
fx_39_patch2
        FCB    $C1,$00,$00,$4F,$20,$1F,$12,$04,$54,$76,$2D,$15,$0E,$06,$6A,$50,$16,$0C,$1F,$03,$0A,$35,$04,$1B,$9F,$01,$09 ; D4F6

* 사운드 $39 : 1부: G3 에서 128 틱( 0.26 초), 30 틱마다 1단계 위로. 2부: 다른 음색 데이터, 새 키 온, E4 에서 768 틱( 1.54 초), 10 틱마다 1단계 아래로.
* 메인 CPU가 943E 에서 요청. 게임에서: 플레이어가 죽음
fx_39_start
        LDU    #fx_39_patch1            ; D511 ced4db  양쪽, 연결 0
        JSR    ym_load_effect           ; D514 bd8474  키 오프, 음색 데이터를 채널에 씀
        LDD    #$0000                   ; D517 cc0000  감쇠 $00, 연결 0
        JSR    ym_set_level             ; D51A bdf3e5
        LDD    #$0080                   ; D51D cc0080  128틱(0.26초)
        STD    fx39_timer               ; D520 fd62b8
        CLR    fx39_glide_tick          ; D523 7f62ba
        LDA    #$36                     ; D526 8636  음 G3
        STA    fx39_pitch               ; D528 b762bc
        JSR    ym_set_note              ; D52B bdf39d
        JSR    ym_key_on                ; D52E bd84e3
        LDU    #fx_39_step1             ; D531 ced537  다음 틱부터의 핸들러
        STU    ,Y                       ; D534 efa4
        RTS                             ; D536 39
fx_39_step1
        LDX    fx39_timer               ; D537 be62b8  남은 틱
        LEAX   <<-1,X                   ; D53A 301f  한 틱 감소
        STX    fx39_timer               ; D53C bf62b8
        BNE    loc_D544                 ; D53F 2603
        JMP    fx_39_part2              ; D541 7ed560  1부 끝
loc_D544
        INC    fx39_glide_tick          ; D544 7c62ba
        LDA    fx39_glide_tick          ; D547 b662ba
        CMPA   #$1E                     ; D54A 811e  30틱마다
        BNE    loc_D55F                 ; D54C 2611
        CLR    fx39_glide_tick          ; D54E 7f62ba
        LDA    fx39_pitch               ; D551 b662bc
        CMPA   #$0A                     ; D554 810a  미끄러짐의 하한
        BLE    loc_D55F                 ; D556 2f07  분기하지 않음: 음높이는 $36 에서 시작해 오른다
        INCA                            ; D558 4c  1단계 위로
        STA    fx39_pitch               ; D559 b762bc
        JSR    ym_set_note              ; D55C bdf39d  새 음높이, 보이스는 계속 울림
loc_D55F
        RTS                             ; D55F 39

* 사운드 $39 의 둘째 부분: 새 음색 데이터
fx_39_part2
        LDU    #fx_39_patch2            ; D560 ced4f6  양쪽, 연결 1
        JSR    ym_load_effect           ; D563 bd8474  키 오프, 음색 데이터를 채널에 씀
        LDD    #$0001                   ; D566 cc0001  감쇠 $00, 연결 1
        JSR    ym_set_level             ; D569 bdf3e5
        LDD    #$0300                   ; D56C cc0300  768틱(1.54초)
        STD    fx39_timer               ; D56F fd62b8
        CLR    fx39_glide_tick          ; D572 7f62ba
        LDA    #$3F                     ; D575 863f  음 E4
        STA    fx39_pitch               ; D577 b762bc
        JSR    ym_set_note              ; D57A bdf39d
        CLR    fx39_unused1             ; D57D 7f62bb
        CLR    fx39_unused2             ; D580 7f62bd
        JSR    ym_key_on                ; D583 bd84e3
        LDU    #fx_39_step2             ; D586 ced58c  다음 틱부터의 핸들러
        STU    ,Y                       ; D589 efa4
loc_D58B
        RTS                             ; D58B 39
fx_39_step2
        LDX    fx39_timer               ; D58C be62b8  남은 틱
        LEAX   <<-1,X                   ; D58F 301f  한 틱 감소
        STX    fx39_timer               ; D591 bf62b8
        BNE    loc_D599                 ; D594 2603
        JMP    fx_end                   ; D596 7ecb2d  시간이 다 됨
loc_D599
        INC    fx39_glide_tick          ; D599 7c62ba
        LDA    fx39_glide_tick          ; D59C b662ba
        CMPA   #$0A                     ; D59F 810a  10틱마다
        BNE    loc_D58B                 ; D5A1 26e8
        CLR    fx39_glide_tick          ; D5A3 7f62ba
        LDA    fx39_pitch               ; D5A6 b662bc
        BMI    loc_D58B                 ; D5A9 2be0  -1에서 멈춤
        DECA                            ; D5AB 4a  마지막 단계: 0 -> $FF, 키 코드 $83 으로 쓰임(칩은 b7을 쓰지 않음: 가장 낮은 옥타브)
        STA    fx39_pitch               ; D5AC b762bc
        JMP    ym_set_note              ; D5AF 7ef39d  새 음높이, 보이스는 계속 울림

* 사운드 $35의 음색 데이터: 양쪽, 피드백 0, 연결 1 = 캐리어 1개(C2)
fx_35_patch
        FCB    $C1,$00,$00,$4F,$20,$1F,$12,$04,$54,$7F,$2D,$15,$0E,$06,$6A,$57,$16,$14,$1F,$03,$0A,$3A,$05,$10,$9F,$01,$09 ; D5B2

* 사운드 $35 : C#2에서 시작. +1 15 단계와 -2 한 단계, 3틱마다 한 단계. 128 틱마다 새 키 온으로 다시 시작. 감쇠는 0부터 16 틱마다 1씩 늘고(한 번에 7단계, 남은 카운트는 버려짐) $28 에서 끝 = 약 720 틱( 1.44 초).
* 메인 CPU가 918A 에서 요청. 게임에서: 무기 아이템을 주움
fx_35_start
        LDU    #fx_35_patch             ; D5CD ced5b2  양쪽, 연결 1
        JSR    ym_load_effect           ; D5D0 bd8474  키 오프, 음색 데이터를 채널에 씀
        LDA    #$00                     ; D5D3 8600  시작 감쇠 $00
        STA    fx35_atten               ; D5D5 b7629e  다음 단계용으로 보관
        LDB    #$01                     ; D5D8 c601  음색 데이터의 연결 1
        JSR    ym_set_level             ; D5DA bdf3e5

* 사운드 $35 상승 구간의 시작 또는 재시작
fx_35_repeat
        LDD    #$0080                   ; D5DD cc0080  128틱(0.26초)
        STD    fx35_timer               ; D5E0 fd6298
        LDA    #$20                     ; D5E3 8620  음 C#2
        STA    fx35_pitch               ; D5E5 b7629c
        JSR    ym_set_note              ; D5E8 bdf39d
        CLR    fx35_wob_tick            ; D5EB 7f629a
        CLR    fx35_fade_tick           ; D5EE 7f629b
        CLR    fx35_wob_idx             ; D5F1 7f629d  표의 처음
        JSR    ym_key_on                ; D5F4 bd84e3
        LDU    #fx_35_step              ; D5F7 ced5fd  다음 틱부터의 핸들러
        STU    ,Y                       ; D5FA efa4
        RTS                             ; D5FC 39
fx_35_step
        LDX    fx35_timer               ; D5FD be6298  남은 틱
        LEAX   <<-1,X                   ; D600 301f  한 틱 감소
        STX    fx35_timer               ; D602 bf6298
        BNE    loc_D60A                 ; D605 2603
        JMP    fx_35_repeat             ; D607 7ed5dd  구간 끝: 다시 울림
loc_D60A
        INC    fx35_fade_tick           ; D60A 7c629b
        LDA    fx35_fade_tick           ; D60D b6629b
        CMPA   #$10                     ; D610 8110  16틱마다
        BNE    loc_D62B                 ; D612 2617
        CLR    fx35_fade_tick           ; D614 7f629b
        LDA    fx35_atten               ; D617 b6629e
        ADDA   #$01                     ; D61A 8b01  한 단계(0.75 dB) 작게
        CMPA   #$28                     ; D61C 8128  소리의 끝
        LBCC   fx_end                   ; D61E 1024f50b
        STA    fx35_atten               ; D622 b7629e  다음 단계용으로 보관
        LDB    #$01                     ; D625 c601  음색 데이터의 연결 1
        JSR    ym_set_level             ; D627 bdf3e5
        RTS                             ; D62A 39
loc_D62B
        INC    fx35_wob_tick            ; D62B 7c629a
        LDA    fx35_wob_tick            ; D62E b6629a
        CMPA   #$03                     ; D631 8103  3틱마다
        BNE    loc_D64E                 ; D633 2619
        CLR    fx35_wob_tick            ; D635 7f629a
        INC    fx35_wob_idx             ; D638 7c629d  표의 다음 항목
        LDB    fx35_wob_idx             ; D63B f6629d
        ANDB   #$0F                     ; D63E c40f  16단계짜리 표
        LDX    #fx_35_pitch_steps       ; D640 8ed64f
        LDA    fx35_pitch               ; D643 b6629c
        ADDA   B,X                      ; D646 ab85  부호 있는 변화량, 변수에 보관
        STA    fx35_pitch               ; D648 b7629c
        JSR    ym_set_note              ; D64B bdf39d  새 음높이, 보이스는 계속 울림
loc_D64E
        RTS                             ; D64E 39

* 사운드 $35 의 압축 음에 더하는 부호 있는 변화량, 3틱마다 하나
fx_35_pitch_steps
        FCB    $01,$01,$01,$01,$01,$01,$01,$01 ; D64F
        FCB    $01,$01,$01,$01,$01,$01,$01,$FE ; D657

* 사운드 $36의 음색 데이터: 양쪽, 피드백 7, 연결 0 = 캐리어 1개(C2)
fx_36_patch
        FCB    $F8,$00,$00,$00,$20,$8A,$13,$0E,$18,$01,$14,$CD,$12,$08,$07,$01,$10,$10,$0B,$88,$36,$00,$02,$10,$9E,$0A,$0F ; D65F

* 사운드 $36 : 256 틱( 0.51 초). C#3에서 시작, 음이 $0A 보다 높은 동안 16 틱마다 1단계 아래로.
* 메인 CPU가 951B 에서 요청. 게임에서: 죽은 플레이어가 바닥에 떨어짐
fx_36_start
        LDU    #fx_36_patch             ; D67A ced65f  양쪽, 연결 0
        JSR    ym_load_effect           ; D67D bd8474  키 오프, 음색 데이터를 채널에 씀
        LDD    #$0000                   ; D680 cc0000  감쇠 $00, 연결 0
        JSR    ym_set_level             ; D683 bdf3e5
        LDD    #$0100                   ; D686 cc0100  256틱(0.51초)
        STD    fx36_timer               ; D689 fd62a0
        CLR    fx36_glide_tick          ; D68C 7f62a2
        LDA    #$30                     ; D68F 8630  음 C#3
        STA    fx36_pitch               ; D691 b762a4
        JSR    ym_set_note              ; D694 bdf39d
        JSR    ym_key_on                ; D697 bd84e3
        LDU    #fx_36_step              ; D69A ced6a0  다음 틱부터의 핸들러
        STU    ,Y                       ; D69D efa4
loc_D69F
        RTS                             ; D69F 39
fx_36_step
        LDX    fx36_timer               ; D6A0 be62a0  남은 틱
        LEAX   <<-1,X                   ; D6A3 301f  한 틱 감소
        STX    fx36_timer               ; D6A5 bf62a0
        BNE    loc_D6AD                 ; D6A8 2603
        JMP    fx_end                   ; D6AA 7ecb2d  시간이 다 됨
loc_D6AD
        INC    fx36_glide_tick          ; D6AD 7c62a2
        LDA    fx36_glide_tick          ; D6B0 b662a2
        CMPA   #$10                     ; D6B3 8110  16틱마다
        BNE    loc_D69F                 ; D6B5 26e8
        CLR    fx36_glide_tick          ; D6B7 7f62a2
        LDA    fx36_pitch               ; D6BA b662a4
        CMPA   #$0A                     ; D6BD 810a  미끄러짐의 하한
        BLE    loc_D69F                 ; D6BF 2fde
        DECA                            ; D6C1 4a  한 단계 아래로
        STA    fx36_pitch               ; D6C2 b762a4
        JMP    ym_set_note              ; D6C5 7ef39d  새 음높이, 보이스는 계속 울림

* 사운드 $16의 음색 데이터: 양쪽, 피드백 0, 연결 4 = 캐리어 2개
fx_16_patch
        FCB    $C4,$00,$00,$00,$10,$9F,$1F,$C1,$05,$0A,$00,$9F,$1F,$5F,$03,$00,$05,$5F,$1F,$C0,$13,$04,$00,$5F,$13,$0D,$56 ; D6C8

* 사운드 $16 : 두 번 울림: C#2에서 3틱, 한 틱 키 오프, 그 뒤 음색 데이터를 바꾸지 않고 A2 에서 72 틱( 0.14 초). 2틱마다 떨림, 16 틱마다 1단계 아래로.
* 메인 CPU 리스팅에서 사운드 테스트 목록 b2:6901 외에는 직접 요청을 찾지 못함
fx_16_start
        LDU    #fx_16_patch             ; D6E3 ced6c8  양쪽, 연결 4
        JSR    ym_load_effect           ; D6E6 bd8474  키 오프, 음색 데이터를 채널에 씀
        LDD    #$0304                   ; D6E9 cc0304  감쇠 $03, 연결 4
        JSR    ym_set_level             ; D6EC bdf3e5
        LDA    #$03                     ; D6EF 8603  첫 타격: 3틱
        STA    fx16_tick                ; D6F1 b76128
        CLR    fx16_glide_tick          ; D6F4 7f6129
        CLR    fx16_wob_tick            ; D6F7 7f612a
        CLR    fx16_wob_idx             ; D6FA 7f612c  표의 처음
        LDA    #$20                     ; D6FD 8620  음 C#2
        STA    fx16_pitch               ; D6FF b7612b
        JSR    ym_set_note              ; D702 bdf39d
        JSR    ym_key_on                ; D705 bd84e3
        LDU    #fx_16_step1             ; D708 ced70e  다음 틱부터의 핸들러
        STU    ,Y                       ; D70B efa4
loc_D70D
        RTS                             ; D70D 39
fx_16_step1
        DEC    fx16_tick                ; D70E 7a6128
        BNE    fx_16_pitch              ; D711 2630
        JSR    ym_key_off               ; D713 bd84fc  한 틱 키 오프
        LDU    #fx_16_part2             ; D716 ced71c  다음 틱부터의 핸들러
        STU    ,Y                       ; D719 efa4
        RTS                             ; D71B 39

* 사운드 $16 의 둘째 타격
fx_16_part2
        LDD    #$0204                   ; D71C cc0204  감쇠 $02, 연결 4
        JSR    ym_set_level             ; D71F bdf3e5
        LDA    #$48                     ; D722 8648  둘째 타격: 72 틱( 0.14 초)
        STA    fx16_tick                ; D724 b76128
        CLR    fx16_glide_tick          ; D727 7f6129
        LDA    #$28                     ; D72A 8628  음 A2
        STA    fx16_pitch               ; D72C b7612b
        JSR    ym_set_note              ; D72F bdf39d
        JSR    ym_key_on                ; D732 bd84e3
        LDU    #fx_16_step2             ; D735 ced73b  다음 틱부터의 핸들러
        STU    ,Y                       ; D738 efa4
        RTS                             ; D73A 39
fx_16_step2
        DEC    fx16_tick                ; D73B 7a6128
        BNE    fx_16_pitch              ; D73E 2603
        JMP    fx_end                   ; D740 7ecb2d  시간이 다 됨

* 사운드 $16 두 타격의 떨림과 미끄러짐
fx_16_pitch
        INC    fx16_wob_tick            ; D743 7c612a
        LDB    fx16_wob_tick            ; D746 f6612a
        CMPB   #$02                     ; D749 c102  2틱마다
        BNE    loc_D763                 ; D74B 2616
        CLR    fx16_wob_tick            ; D74D 7f612a
        INC    fx16_wob_idx             ; D750 7c612c  표의 다음 항목
        LDB    fx16_wob_idx             ; D753 f6612c
        ANDB   #$7F                     ; D756 c47f  128단계짜리 표
        LDX    #rnd_semitones           ; D758 8ef493
        LDA    fx16_pitch               ; D75B b6612b
        ADDA   B,X                      ; D75E ab85  부호 있는 변화량, 변수에 보관
        STA    fx16_pitch               ; D760 b7612b
loc_D763
        INC    fx16_glide_tick          ; D763 7c6129
        LDB    fx16_glide_tick          ; D766 f66129
        CMPB   #$10                     ; D769 c110  16틱마다
        BCS    loc_D777                 ; D76B 250a
        CLR    fx16_glide_tick          ; D76D 7f6129
        LDA    fx16_pitch               ; D770 b6612b
        DECA                            ; D773 4a  한 단계 아래로
        STA    fx16_pitch               ; D774 b7612b
loc_D777
        LDA    fx16_pitch               ; D777 b6612b
        BMI    loc_D70D                 ; D77A 2b91  0 아래: 마지막 음높이 유지
        JMP    ym_set_note              ; D77C 7ef39d  새 음높이, 보이스는 계속 울림

* 사운드 $30의 음색 데이터: 양쪽, 피드백 0, 연결 5 = 캐리어 3개
fx_30_patch
        FCB    $C5,$00,$00,$43,$10,$1F,$00,$06,$06,$30,$10,$12,$00,$09,$06,$55,$10,$0E,$00,$00,$07,$73,$10,$0E,$00,$00,$06 ; D77F

* 사운드 $30 : 키 온 한 번, F2, 192 틱( 0.38 초) 유지.
* 메인 CPU가 D9B3 DAC0 에서 요청. 게임에서: 내구력이 8보다 큰 핵에 명중
fx_30_start
        LDU    #fx_30_patch             ; D79A ced77f  양쪽, 연결 5
        JSR    ym_load_effect           ; D79D bd8474  키 오프, 음색 데이터를 채널에 씀
        LDD    #$0700                   ; D7A0 cc0700  F2
        JSR    ym_set_pitch             ; D7A3 bd850c
        LDD    #$0A05                   ; D7A6 cc0a05  감쇠 $0A, 연결 5
        JSR    ym_set_level             ; D7A9 bdf3e5
        LDD    #$100C                   ; D7AC cc100c  16틱짜리 구간 12개
        STD    fx30_tick                ; D7AF fd6288
        LDU    #fx_30_step              ; D7B2 ced7ba  다음 틱부터의 핸들러
        STU    ,Y                       ; D7B5 efa4
        JMP    ym_key_on                ; D7B7 7e84e3
fx_30_step
        DEC    fx30_tick                ; D7BA 7a6288
        LBNE   fx_rts_b                 ; D7BD 1026fd19  아직 이 구간
        DEC    fx30_repeats             ; D7C1 7a6289
        LBEQ   fx_end                   ; D7C4 1027f365
        LDA    #$10                     ; D7C8 8610  다음 구간, 같은 길이
        STA    fx30_tick                ; D7CA b76288
        RTS                             ; D7CD 39

* 사운드 $31의 음색 데이터: 양쪽, 피드백 6, 연결 5 = 캐리어 3개
fx_31_patch
        FCB    $F5,$00,$00,$43,$10,$1F,$00,$06,$06,$30,$10,$0B,$00,$09,$06,$55,$10,$0B,$00,$00,$07,$73,$10,$0E,$00,$00,$06 ; D7CE

* 사운드 $31 : 키 온 한 번, F3, $30 보다 4단계 크게, 192 틱( 0.38 초) 유지.
* 메인 CPU가 DA11 DB1B 에서 요청. 게임에서: 핵에 명중, 마지막 내구력 8
fx_31_start
        LDU    #fx_31_patch             ; D7E9 ced7ce  양쪽, 연결 5
        JSR    ym_load_effect           ; D7EC bd8474  키 오프, 음색 데이터를 채널에 씀
        LDD    #$0A00                   ; D7EF cc0a00  F3
        JSR    ym_set_pitch             ; D7F2 bd850c
        LDD    #$0605                   ; D7F5 cc0605  감쇠 $06, 연결 5
        JSR    ym_set_level             ; D7F8 bdf3e5
        LDD    #$100C                   ; D7FB cc100c  16틱짜리 구간 12개
        STD    fx31_tick                ; D7FE fd6290
        LDU    #fx_31_step              ; D801 ced809  다음 틱부터의 핸들러
        STU    ,Y                       ; D804 efa4
        JMP    ym_key_on                ; D806 7e84e3
fx_31_step
        DEC    fx31_tick                ; D809 7a6290
        LBNE   fx_rts_b                 ; D80C 1026fcca  아직 이 구간
        DEC    fx31_repeats             ; D810 7a6291
        LBEQ   fx_end                   ; D813 1027f316
        LDA    #$10                     ; D817 8610  다음 구간, 같은 길이
        STA    fx31_tick                ; D819 b76290
        RTS                             ; D81C 39

* 사운드 $38의 음색 데이터: 양쪽, 피드백 7, 연결 0 = 캐리어 1개(C2)
fx_38_patch
        FCB    $F8,$00,$00,$00,$08,$1F,$1F,$C0,$34,$21,$10,$1F,$1F,$00,$84,$50,$0A,$1F,$1A,$80,$35,$40,$00,$1C,$00,$00,$0A ; D81D

* 사운드 $38 : 96 틱( 0.19 초). A2 에서 시작, 3틱마다 1단계 위로. 마지막 19 틱에는 3틱마다 3단계 아래로.
* 메인 CPU 리스팅에서 사운드 테스트 목록 b2:6901 외에는 직접 요청을 찾지 못함
fx_38_start
        LDU    #fx_38_patch             ; D838 ced81d  양쪽, 연결 0
        JSR    ym_load_effect           ; D83B bd8474  키 오프, 음색 데이터를 채널에 씀
        LDD    #$0000                   ; D83E cc0000  감쇠 $00, 연결 0
        JSR    ym_set_level             ; D841 bdf3e5
        LDD    #$0060                   ; D844 cc0060  96틱(0.19초)
        STD    fx38_timer               ; D847 fd62b0
        CLR    fx38_glide_tick          ; D84A 7f62b2
        LDA    #$28                     ; D84D 8628  음 A2
        STA    fx38_pitch               ; D84F b762b3
        JSR    ym_set_note              ; D852 bdf39d
        JSR    ym_key_on                ; D855 bd84e3
        LDU    #fx_38_step              ; D858 ced85e  다음 틱부터의 핸들러
        STU    ,Y                       ; D85B efa4
        RTS                             ; D85D 39
fx_38_step
        LDX    fx38_timer               ; D85E be62b0  남은 틱
        LEAX   <<-1,X                   ; D861 301f  한 틱 감소
        STX    fx38_timer               ; D863 bf62b0
        BNE    loc_D86B                 ; D866 2603
        JMP    fx_end                   ; D868 7ecb2d  시간이 다 됨
loc_D86B
        INC    fx38_glide_tick          ; D86B 7c62b2
        LDA    fx38_glide_tick          ; D86E b662b2
        CMPA   #$03                     ; D871 8103  3틱마다
        BNE    loc_D88E                 ; D873 2619
        CLR    fx38_glide_tick          ; D875 7f62b2
        LDA    fx38_pitch               ; D878 b662b3
        LDX    fx38_timer               ; D87B be62b0  남은 틱
        CMPX   #$0014                   ; D87E 8c0014  마지막 19틱
        BCS    loc_D886                 ; D881 2503
        INCA                            ; D883 4c  1단계 위로
        BRA    loc_D888                 ; D884 2002
loc_D886
        SUBA   #$03                     ; D886 8003  끝부분의 빠른 하강
loc_D888
        STA    fx38_pitch               ; D888 b762b3
        JSR    ym_set_note              ; D88B bdf39d  새 음높이, 보이스는 계속 울림
loc_D88E
        RTS                             ; D88E 39

* 사운드 $12의 음색 데이터: 양쪽, 피드백 7, 연결 1 = 캐리어 1개(C2)
fx_12_patch
        FCB    $F9,$00,$00,$40,$28,$1F,$12,$80,$34,$40,$30,$D5,$00,$00,$FA,$47,$1C,$94,$00,$80,$0A,$3A,$00,$1F,$00,$00,$09 ; D88F

* 사운드 $12 : C#3에서 시작, 틱마다 표의 한 단계(16 틱에 합 -2), 80 틱마다 새 키 온으로 다시 시작. 감쇠는 0부터 8틱마다 1씩 늘고(한 번에 9단계) $30 에서 끝 = 약 424 틱( 0.85 초).
* 메인 CPU가 9981 9E77 에서 요청. 게임에서: 파이어 건
fx_12_start
        LDU    #fx_12_patch             ; D8AA ced88f  양쪽, 연결 1
        JSR    ym_load_effect           ; D8AD bd8474  키 오프, 음색 데이터를 채널에 씀
        LDA    #$00                     ; D8B0 8600  시작 감쇠 $00
        STA    fx12_atten               ; D8B2 b7619e  다음 단계용으로 보관
        LDB    #$01                     ; D8B5 c601  음색 데이터의 연결 1
        JSR    ym_set_level             ; D8B7 bdf3e5

* 사운드 $12 구간의 시작 또는 재시작
fx_12_repeat
        LDD    #$0050                   ; D8BA cc0050  80틱(0.16초)
        STD    fx12_timer               ; D8BD fd6198
        LDA    #$2C                     ; D8C0 862c  음 C#3
        STA    fx12_pitch               ; D8C2 b7619c
        JSR    ym_set_note              ; D8C5 bdf39d
        CLR    fx12_wob_tick            ; D8C8 7f619a
        CLR    fx12_fade_tick           ; D8CB 7f619b
        CLR    fx12_wob_idx             ; D8CE 7f619d  표의 처음
        JSR    ym_key_on                ; D8D1 bd84e3
        LDU    #fx_12_step              ; D8D4 ced8da  다음 틱부터의 핸들러
        STU    ,Y                       ; D8D7 efa4
        RTS                             ; D8D9 39
fx_12_step
        LDX    fx12_timer               ; D8DA be6198  남은 틱
        LEAX   <<-1,X                   ; D8DD 301f  한 틱 감소
        STX    fx12_timer               ; D8DF bf6198
        BNE    loc_D8E7                 ; D8E2 2603
        JMP    fx_12_repeat             ; D8E4 7ed8ba  구간 끝: 다시 울림
loc_D8E7
        INC    fx12_fade_tick           ; D8E7 7c619b
        LDA    fx12_fade_tick           ; D8EA b6619b
        CMPA   #$08                     ; D8ED 8108  8틱마다
        BNE    loc_D908                 ; D8EF 2617
        CLR    fx12_fade_tick           ; D8F1 7f619b
        LDA    fx12_atten               ; D8F4 b6619e
        ADDA   #$01                     ; D8F7 8b01  한 단계(0.75 dB) 작게
        CMPA   #$30                     ; D8F9 8130  소리의 끝
        LBCC   fx_end                   ; D8FB 1024f22e
        STA    fx12_atten               ; D8FF b7619e  다음 단계용으로 보관
        LDB    #$01                     ; D902 c601  음색 데이터의 연결 1
        JSR    ym_set_level             ; D904 bdf3e5
        RTS                             ; D907 39
loc_D908
        INC    fx12_wob_tick            ; D908 7c619a
        LDA    fx12_wob_tick            ; D90B b6619a
        CMPA   #$01                     ; D90E 8101  틱마다
        BNE    loc_D92B                 ; D910 2619
        CLR    fx12_wob_tick            ; D912 7f619a
        INC    fx12_wob_idx             ; D915 7c619d  표의 다음 항목
        LDB    fx12_wob_idx             ; D918 f6619d
        ANDB   #$0F                     ; D91B c40f  16단계짜리 표
        LDX    #fx_12_pitch_steps       ; D91D 8ed92c
        LDA    fx12_pitch               ; D920 b6619c
        ADDA   B,X                      ; D923 ab85  부호 있는 변화량, 변수에 보관
        STA    fx12_pitch               ; D925 b7619c
        JSR    ym_set_note              ; D928 bdf39d  새 음높이, 보이스는 계속 울림
loc_D92B
        RTS                             ; D92B 39

* 사운드 $12 의 압축 음에 더하는 부호 있는 변화량, 틱마다 하나, 합 -2
fx_12_pitch_steps
        FCB    $00,$02,$00,$02,$00,$FE,$00,$FD ; D92C
        FCB    $00,$02,$00,$02,$00,$FE,$00,$FD ; D934
