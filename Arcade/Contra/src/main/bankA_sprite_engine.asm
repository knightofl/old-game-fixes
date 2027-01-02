* bankA_sprite_engine - 시작 주소 $72CA, 뱅크 A
* 여러 스프라이트로 된 물체의 애니메이션과 배치, 하드웨어 스프라이트 목록 만들기.

* 합성 스프라이트 스크립트. 물체는 스프라이트 1-4개이며 $18 바이트 간격이다(부분 0은 X, 1은 X+$18, 2는 +$30, 3은 +$48).
* 스크립트: 속성 바이트, 종류(b4-7)와 스프라이트 코드 비트 8-11(b0-3)이 든 바이트, 그다음 프레임들 = 부분마다 코드 하나 + 지속 시간.
* 지속 시간의 b7은 마지막 프레임 표시이며, 이 스크립트나 다른 스크립트의 다음 프레임을 가리키는 포인터가 뒤따른다.
* 종류: 0 2 5 F 부분 0-2 세 개 / 3 4 6 7 E 부분 1-3 세 개(하반신) / 8 9 A 부분 네 개 / 1 B C D 부분 하나.
* 물체 X에 스크립트 U를 시작한다. 출력: 코드, 속성, 타이머, 부분 위치가 설정됨.
comp_start
        LEAU   <<2,U                    ; 72CA 3342  머리를 건너 첫 프레임으로

* 같은 일, U가 이미 첫 프레임을 가리킴
comp_start_frame
        STU    <<-6,X                   ; 72CC ef1a  물체의 스크립트 위치
        LDA    <<-1,U                   ; 72CE a65f  프레임 앞 머리 바이트의 종류
        LSRA                            ; 72D0 44
        LSRA                            ; 72D1 44
        LSRA                            ; 72D2 44
        LSRA                            ; 72D3 44
        STA    <<4,X                    ; 72D4 a704  애니메이션과 배치를 위해 보관
        LSLA                            ; 72D6 48  종류의 두 배
        LDY    #comp_load_table         ; 72D7 108e72fd
        JSR    [A,Y]                    ; 72DB adb6  프레임 1을 불러온다
        JMP    comp_place               ; 72DD 7e7496  부분을 배치

* 방향에 따라 하반신을 시작한다. 입력: U = 스크립트 포인터 표, 인덱스 = -3(b7은 빠짐).
comp_start_lower_by_dir
        LDB    <<-3,X                   ; 72E0 e61d
        LSLB                            ; 72E2 58  포인터당 두 바이트, b7은 사라짐
        LDU    B,U                      ; 72E3 eec5

* 하반신(부분 1-3)에 스크립트 U를 시작한다: 전용 위치 +$12, 타이머 +$14, 종류 +$1C
comp_start_lower
        LEAU   <<2,U                    ; 72E5 3342  첫 프레임으로
comp_start_lower_frame
        STU    <$12,X                   ; 72E7 ef8812  둘째 스크립트 위치
        LDA    <<-1,U                   ; 72EA a65f  하반신의 종류
        LSRA                            ; 72EC 44
        LSRA                            ; 72ED 44
        LSRA                            ; 72EE 44
        LSRA                            ; 72EF 44
        STA    <$1C,X                   ; 72F0 a7881c  +$1C 에 보관
        LSLA                            ; 72F3 48
        LDY    #comp_load_table         ; 72F4 108e72fd
        JSR    [A,Y]                    ; 72F8 adb6  프레임 1을 불러온다
        JMP    comp_place               ; 72FA 7e7496  부분을 배치

* 종류 0-F별 불러오기 루틴
comp_load_table
        FDB    comp_load_parts012       ; 72FD
        FDB    comp_load_part0          ; 72FF
        FDB    comp_load_parts012       ; 7301
        FDB    comp_load_parts123       ; 7303
        FDB    comp_load_parts123       ; 7305
        FDB    comp_load_parts012       ; 7307
        FDB    comp_load_parts123       ; 7309
        FDB    comp_load_parts123       ; 730B
        FDB    comp_load_parts0123      ; 730D
        FDB    comp_load_parts0123      ; 730F
        FDB    comp_load_parts0123      ; 7311
        FDB    comp_load_part0          ; 7313
        FDB    comp_load_part0          ; 7315
        FDB    comp_load_part0          ; 7317
        FDB    comp_load_parts123       ; 7319
        FDB    comp_load_parts012       ; 731B

* 종류 0, 2, 5, F: 부분 0-2. 입력: U = 첫 프레임.
comp_load_parts012
        LDA    <<-2,U                   ; 731D a65e
        ANDA   #$F1                     ; 731F 84f1  부분 1과 2는 16 x 16: 크기 비트를 지움
        LSR    <$1B,X                   ; 7321 64881b  b0 = 좌표의 비트 8, 남겨야 함
        BCC    bA_loc_7327              ; 7324 2401
        INCA                            ; 7326 4c  되돌려 넣는다
bA_loc_7327
        STA    <$1B,X                   ; 7327 a7881b
        STA    <$33,X                   ; 732A a78833  부분 2도 같은 바이트
        LDA    <<3,U                    ; 732D a643  지속 시간, 여기서는 b7 포함: 마지막으로 표시된 첫 프레임은 128 프레임 더 남음
        STA    <<-4,X                   ; 732F a71c
        LDA    <<-2,U                   ; 7331 a65e  부분 0은 머리에 적힌 크기를 유지
        LSR    <<3,X                    ; 7333 6403  여기서도 b0을 지킴
        BCC    bA_loc_7338              ; 7335 2401
        INCA                            ; 7337 4c
bA_loc_7338
        STA    <<3,X                    ; 7338 a703

* 프레임 U에서 부분 0-2의 코드
comp_put_codes012
        LDA    ,U                       ; 733A a6c4  부분 0의 코드
        LDB    <<-1,U                   ; 733C e65f  상위 코드 비트, 모든 부분 공통
        ANDB   #$0F                     ; 733E c40f
        STD    <<-8,X                   ; 7340 ed18
        LDA    <<1,U                    ; 7342 a641  부분 1
        STD    <$10,X                   ; 7344 ed8810
        LDA    <<2,U                    ; 7347 a642  부분 2
        STD    <$28,X                   ; 7349 ed8828
        RTS                             ; 734C 39

* 종류 3, 4, 6, 7, E: 부분 1-3, 따로 노는 부분 0 아래의 하반신
comp_load_parts123
        LDA    #$80                     ; 734D 8680  부분 3 표시
        STA    <$38,X                   ; 734F a78838
        LDA    <<-2,U                   ; 7352 a65e
        ANDA   #$F1                     ; 7354 84f1  셋 다 16 x 16
        STA    <$1B,X                   ; 7356 a7881b
        STA    <$33,X                   ; 7359 a78833
        STA    <$4B,X                   ; 735C a7884b
        LDA    <<3,U                    ; 735F a643  지속 시간을 둘째 타이머로
        STA    <$14,X                   ; 7361 a78814
        LDA    ,U                       ; 7364 a6c4  부분 1의 코드
        LDB    <<-1,U                   ; 7366 e65f  상위 코드 비트
        ANDB   #$0F                     ; 7368 c40f
        STD    <$10,X                   ; 736A ed8810
        LDA    <<1,U                    ; 736D a641  부분 2
        STD    <$28,X                   ; 736F ed8828
        LDA    <<2,U                    ; 7372 a642  부분 3
        STD    <$40,X                   ; 7374 ed8840
        RTS                             ; 7377 39

* 종류 8, 9, A: 네 부분 모두
comp_load_parts0123
        LDA    #$80                     ; 7378 8680  부분 3 표시
        STA    <$38,X                   ; 737A a78838
        LDA    <<-2,U                   ; 737D a65e
        STA    <<3,X                    ; 737F a703  부분 0은 머리에 적힌 크기
        ANDA   #$F1                     ; 7381 84f1  부분 1-3은 16 x 16
        STA    <$1B,X                   ; 7383 a7881b
        STA    <$33,X                   ; 7386 a78833
        STA    <$4B,X                   ; 7389 a7884b
        LDA    <<4,U                    ; 738C a644  코드 네 개 뒤의 지속 시간
        STA    <<-4,X                   ; 738E a71c
        BSR    comp_put_codes012        ; 7390 8da8  부분 0-2의 코드
        LDA    <<3,U                    ; 7392 a643  그리고 부분 3
        STD    <$40,X                   ; 7394 ed8840
        RTS                             ; 7397 39

* 종류 1, B, C, D: 스프라이트 하나
comp_load_part0
        LDA    <<1,U                    ; 7398 a641  코드 하나 뒤의 지속 시간
        STA    <<-4,X                   ; 739A a71c
        LDA    <<-2,U                   ; 739C a65e  크기가 든 속성
        STA    <<3,X                    ; 739E a703
        LDA    ,U                       ; 73A0 a6c4  코드
        LDB    <<-1,U                   ; 73A2 e65f  상위 코드 비트
        ANDB   #$0F                     ; 73A4 c40f
        STD    <<-8,X                   ; 73A6 ed18
        RTS                             ; 73A8 39

* 물체 X의 스크립트를 한 프레임 진행하고 부분을 배치한다
comp_animate
        LDA    <<4,X                    ; 73A9 a604
        CMPA   #$01                     ; 73AB 8101  종류 1 = 상반신만: 하반신의 종류가 결정
        BNE    bA_loc_73B5              ; 73AD 2606
        JSR    comp_flip_part0          ; 73AF bd7650  부분 0 좌우 반전
        LDA    <$1C,X                   ; 73B2 a6881c
bA_loc_73B5
        LSLA                            ; 73B5 48  종류별 진행 루틴
        LDU    #comp_step_table         ; 73B6 ce73be
        JSR    [A,U]                    ; 73B9 add6
        JMP    comp_place               ; 73BB 7e7496  부분을 배치

* 종류 0-F별 진행 루틴
comp_step_table
        FDB    comp_step_parts012       ; 73BE
        FDB    comp_step_none           ; 73C0
        FDB    comp_step_parts012       ; 73C2
        FDB    comp_step_two_scripts    ; 73C4
        FDB    comp_step_two_scripts    ; 73C6
        FDB    comp_step_parts012       ; 73C8
        FDB    comp_step_two_scripts    ; 73CA
        FDB    comp_step_two_scripts    ; 73CC
        FDB    comp_step_parts0123      ; 73CE
        FDB    comp_step_parts0123      ; 73D0
        FDB    comp_step_parts0123      ; 73D2
        FDB    comp_step_part0          ; 73D4
        FDB    comp_step_part0          ; 73D6
        FDB    comp_step_part0          ; 73D8
        FDB    comp_step_two_scripts    ; 73DA
        FDB    comp_step_parts012       ; 73DC

* 종류 0, 2, 5, F: 타이머가 다하면 다음 프레임
comp_step_parts012
        DEC    <<-4,X                   ; 73DE 6a1c  프레임이 아직 남음
        BNE    bA_loc_740D              ; 73E0 262b
        LDU    <<-6,X                   ; 73E2 ee1a
        LEAU   <<4,U                    ; 73E4 3344  다음 프레임: 코드 3개와 지속 시간
        LDB    <<-1,U                   ; 73E6 e65f  이전 프레임의 지속 시간: b7 = 마지막이었음
        BPL    bA_loc_73F9              ; 73E8 2a0f
        LDU    ,U                       ; 73EA eec4  포인터를 따라간다
        LDA    <<-1,U                   ; 73EC a65f  가리킨 곳 바로 앞의 바이트: 첫 프레임이면 종류
        ASRA                            ; 73EE 47  부호 있는 시프트(실수): 종류 8-F는 $F8-$FF 가 되어 결코 맞지 않으므로 이 스크립트들은 늘 새로 불러온다. 눈에 보이는 영향은 없음
        ASRA                            ; 73EF 47
        ASRA                            ; 73F0 47
        ASRA                            ; 73F1 47
        CMPA   <<4,X                    ; 73F2 a104  같은 종류인가?
        BEQ    bA_loc_73F9              ; 73F4 2703
        JMP    comp_start_frame         ; 73F6 7e72cc  다른 스크립트: 전부 불러온다
bA_loc_73F9
        STU    <<-6,X                   ; 73F9 ef1a
        LDA    <<3,U                    ; 73FB a643
        ANDA   #$7F                     ; 73FD 847f  끝 표시를 뺀 값
        STA    <<-4,X                   ; 73FF a71c
        LDD    ,U                       ; 7401 ecc4  부분 0과 1의 코드
        STA    <<-8,X                   ; 7403 a718
        STB    <$10,X                   ; 7405 e78810
        LDA    <<2,U                    ; 7408 a642  부분 2
        STA    <$28,X                   ; 740A a78828
bA_loc_740D
        RTS                             ; 740D 39

* 하반신으로서의 종류 1: 할 일 없음
comp_step_none
        RTS                             ; 740E 39

* 종류 3, 4, 6, 7, E: 부분 0은 코드 하나짜리 자기 스크립트를, 부분 1-3은 둘째 스크립트를 돌린다
comp_step_two_scripts
        JSR    comp_step_part0          ; 740F bd747b  상반신 먼저
        DEC    <$14,X                   ; 7412 6a8814  둘째 타이머
        BNE    bA_loc_7447              ; 7415 2630
        LDU    <$12,X                   ; 7417 ee8812
        LEAU   <<4,U                    ; 741A 3344  하반신의 다음 프레임
        LDB    <<-1,U                   ; 741C e65f
        BPL    bA_loc_7430              ; 741E 2a10  이전 프레임은 마지막이 아니었음
        LDU    ,U                       ; 7420 eec4
        LDA    <<-1,U                   ; 7422 a65f
        ASRA                            ; 7424 47  가리킨 곳 앞의 종류, 위처럼 부호 있음
        ASRA                            ; 7425 47
        ASRA                            ; 7426 47
        ASRA                            ; 7427 47
        CMPA   <$1C,X                   ; 7428 a1881c
        BEQ    bA_loc_7430              ; 742B 2703
        JMP    comp_start_lower_frame   ; 742D 7e72e7  다른 종류: 전부 불러온다
bA_loc_7430
        STU    <$12,X                   ; 7430 ef8812
        LDA    <<3,U                    ; 7433 a643  새 지속 시간
        ANDA   #$7F                     ; 7435 847f
        STA    <$14,X                   ; 7437 a78814
        LDD    ,U                       ; 743A ecc4  부분 1과 2의 코드
        STA    <$10,X                   ; 743C a78810
        STB    <$28,X                   ; 743F e78828
        LDA    <<2,U                    ; 7442 a642  부분 3
        STA    <$40,X                   ; 7444 a78840
bA_loc_7447
        RTS                             ; 7447 39

* 종류 8, 9, A: 프레임당 코드 네 개
comp_step_parts0123
        DEC    <<-4,X                   ; 7448 6a1c  프레임이 아직 남음
        BNE    bA_loc_747A              ; 744A 262e
        LDU    <<-6,X                   ; 744C ee1a
        LEAU   <<5,U                    ; 744E 3345  코드 4개와 지속 시간
        LDB    <<-1,U                   ; 7450 e65f
        BPL    bA_loc_7463              ; 7452 2a0f  이전 프레임은 마지막이 아니었음
        LDU    ,U                       ; 7454 eec4  포인터를 따라간다
        LDA    <<-1,U                   ; 7456 a65f
        ASRA                            ; 7458 47  부호 있는 시프트: 종류 8-A는 결코 같지 않아 늘 전부 불러옴
        ASRA                            ; 7459 47
        ASRA                            ; 745A 47
        ASRA                            ; 745B 47
        CMPA   <<4,X                    ; 745C a104
        BEQ    bA_loc_7463              ; 745E 2703
        JMP    comp_start_frame         ; 7460 7e72cc
bA_loc_7463
        STU    <<-6,X                   ; 7463 ef1a
        LDA    <<4,U                    ; 7465 a644  새 지속 시간
        ANDA   #$7F                     ; 7467 847f
        STA    <<-4,X                   ; 7469 a71c
        LDD    ,U                       ; 746B ecc4  부분 0과 1
        STA    <<-8,X                   ; 746D a718
        STB    <$10,X                   ; 746F e78810
        LDD    <<2,U                    ; 7472 ec42  부분 2과 3
        STA    <$28,X                   ; 7474 a78828
        STB    <$40,X                   ; 7477 e78840
bA_loc_747A
        RTS                             ; 747A 39

* 종류 B, C, D와 따로 노는 모든 상반신: 프레임당 코드 하나, 종류 검사 없음
comp_step_part0
        DEC    <<-4,X                   ; 747B 6a1c  프레임이 아직 남음
        BNE    bA_loc_7495              ; 747D 2616
        LDU    <<-6,X                   ; 747F ee1a
        LEAU   <<2,U                    ; 7481 3342  코드와 지속 시간
        LDB    <<-1,U                   ; 7483 e65f
        BPL    bA_loc_7489              ; 7485 2a02  이전 프레임은 마지막이 아니었음
        LDU    ,U                       ; 7487 eec4
bA_loc_7489
        STU    <<-6,X                   ; 7489 ef1a
        LDA    <<1,U                    ; 748B a641  새 지속 시간
        ANDA   #$7F                     ; 748D 847f
        STA    <<-4,X                   ; 748F a71c
        LDA    ,U                       ; 7491 a6c4  새 코드
        STA    <<-8,X                   ; 7493 a718
bA_loc_7495
        RTS                             ; 7495 39

* 종류와 바라보는 방향(-3의 b7)에 따라 부분 0을 기준으로 부분 1-3의 위치와 반전 비트를 정한다
comp_place
        LDA    <<4,X                    ; 7496 a604
        CMPA   #$01                     ; 7498 8101  상반신만: 하반신이 결정
        BNE    bA_loc_749F              ; 749A 2603
        LDA    <$1C,X                   ; 749C a6881c
bA_loc_749F
        LSLA                            ; 749F 48  종류별
        LDU    #comp_place_table        ; 74A0 ce74a5
        JMP    [A,U]                    ; 74A3 6ed6

* 종류 0-F별 배치
comp_place_table
        FDB    comp_place_0             ; 74A5
        FDB    comp_place_none          ; 74A7
        FDB    comp_place_2             ; 74A9
        FDB    comp_place_3             ; 74AB
        FDB    comp_place_4             ; 74AD
        FDB    comp_place_5             ; 74AF
        FDB    comp_place_6             ; 74B1
        FDB    comp_place_7             ; 74B3
        FDB    comp_place_8             ; 74B5
        FDB    comp_place_9             ; 74B7
        FDB    comp_place_a             ; 74B9
        FDB    comp_flip_part0          ; 74BB
        FDB    comp_flip_part0          ; 74BD
        FDB    comp_flip_part0          ; 74BF
        FDB    comp_place_e             ; 74C1
        FDB    comp_place_f             ; 74C3

* 종류 0
comp_place_0
        LDU    #comp_offs_0             ; 74C5 ce7515

* 입력: U = 8바이트: 부분 1과 2의 오프셋(각각 -$0C, -$0A), 앞쪽은 -3의 b7이 0일 때, 뒤쪽은 b7이 1일 때
comp_place_parts12
        BSR    comp_flip_parts012       ; 74C8 8d17  반전 비트. 필요하면 U가 뒤쪽 절반으로 옮겨 감
        LDD    ,U++                     ; 74CA ecc1  부분 1의 오프셋
        ADDA   <<-$0C,X                 ; 74CC ab14
        STA    <<$0C,X                  ; 74CE a70c  부분 1의 -$0C 좌표
        ADDB   <<-$0A,X                 ; 74D0 eb16
        STB    <<$0E,X                  ; 74D2 e70e  그 -$0A 좌표
        LDD    ,U                       ; 74D4 ecc4  부분 2의 오프셋
        ADDA   <<-$0C,X                 ; 74D6 ab14
        STA    <$24,X                   ; 74D8 a78824
        ADDB   <<-$0A,X                 ; 74DB eb16
        STB    <$26,X                   ; 74DD e78826  비트 8은 부분들로 올려 주지 않음
        RTS                             ; 74E0 39

* 부분 0-2의 반전 비트 $20 = -3의 b7. 출력: 켜져 있으면 U가 4만큼 더 나아감.
comp_flip_parts012
        LDA    <<-3,X                   ; 74E1 a61d
        BPL    bA_loc_74FE              ; 74E3 2a19  반전 아님
        LEAU   <<4,U                    ; 74E5 3344  오프셋 둘째 벌
        LDA    <<3,X                    ; 74E7 a603
        ORA    #$20                     ; 74E9 8a20  -$0C 방향으로 반전(돌려 놓은 모니터에서 좌우)
        STA    <<3,X                    ; 74EB a703
        LDA    <$1B,X                   ; 74ED a6881b
        ORA    #$20                     ; 74F0 8a20  부분 1
        STA    <$1B,X                   ; 74F2 a7881b
        LDA    <$33,X                   ; 74F5 a68833
        ORA    #$20                     ; 74F8 8a20  부분 2
        STA    <$33,X                   ; 74FA a78833
        RTS                             ; 74FD 39
bA_loc_74FE
        LDA    <<3,X                    ; 74FE a603
        ANDA   #$DF                     ; 7500 84df  반전 아님: 비트를 지운다
        STA    <<3,X                    ; 7502 a703
        LDA    <$1B,X                   ; 7504 a6881b
        ANDA   #$DF                     ; 7507 84df  부분 1
        STA    <$1B,X                   ; 7509 a7881b
        LDA    <$33,X                   ; 750C a68833
        ANDA   #$DF                     ; 750F 84df  부분 2
        STA    <$33,X                   ; 7511 a78833
        RTS                             ; 7514 39

* 부분 1, 2의 오프셋. 둘째 줄: 반전
comp_offs_0
        FCB    $10,$F0,$00,$F0          ; 7515
        FCB    $00,$F0,$10,$F0          ; 7519

* 종류 1
comp_place_none
        RTS                             ; 751D 39

* 종류 2(길고 납작한 몸): 부분 1과 2가 화면 가장자리를 넘어 반대편으로 돌아가면 숨긴다
comp_place_2
        LDU    #comp_offs_2             ; 751E ce754a
        JSR    comp_place_parts12       ; 7521 bd74c8
        LDA    <<-3,X                   ; 7524 a61d
        BMI    bA_loc_753A              ; 7526 2b12  반전됨
        LDA    <<-$0C,X                 ; 7528 a614
        ADDA   #$10                     ; 752A 8b10  부분 0이 오른쪽 가장자리 바로 바깥(-$0C = $F0-$FF)인가?
        BMI    bA_loc_7549              ; 752C 2b1b
        LDB    <<$0C,X                  ; 752E e60c  그리고 부분 1이 반대쪽 끝에 있음: 넘어간 것
        ADDB   #$10                     ; 7530 cb10
        BPL    bA_loc_7549              ; 7532 2a15
        CLR    <<8,X                    ; 7534 6f08  부분 1과 2 끔
        CLR    <$20,X                   ; 7536 6f8820
        RTS                             ; 7539 39
bA_loc_753A
        LDA    <<-$0C,X                 ; 753A a614
        ADDA   #$10                     ; 753C 8b10  반전됨: 부분 0의 -$0C = $E0-$EF 인가?
        BPL    bA_loc_7549              ; 753E 2a09
        LDB    <<$0C,X                  ; 7540 e60c  부분 1이 낮은 쪽 끝으로 넘어감
        BMI    bA_loc_7549              ; 7542 2b05
        CLR    <<8,X                    ; 7544 6f08  부분 1과 2 끔
        CLR    <$20,X                   ; 7546 6f8820
bA_loc_7549
        RTS                             ; 7549 39

* 부분 1, 2의 오프셋. 둘째 줄: 반전
comp_offs_2
        FCB    $F0,$00,$F0,$10          ; 754A
        FCB    $20,$00,$20,$10          ; 754E

* 종류 3
comp_place_3
        LDU    #comp_offs_347           ; 7552 ce75ee
        LDY    #comp_offs_3             ; 7555 108e755c  부분 3의 오프셋
        JMP    comp_place_parts123      ; 7559 7e75dc

* 부분 3의 오프셋: 정상, 반전
comp_offs_3
        FCB    $F8,$F0                  ; 755C
        FCB    $18,$F0                  ; 755E

* 종류 4
comp_place_4
        LDU    #comp_offs_347           ; 7560 ce75ee
        LDY    #comp_offs_4             ; 7563 108e756a  부분 3의 오프셋
        JMP    comp_place_parts123      ; 7567 7e75dc

* 부분 3의 오프셋: 정상, 반전
comp_offs_4
        FCB    $08,$E8                  ; 756A
        FCB    $08,$E8                  ; 756C

* 종류 5
comp_place_5
        LDU    #comp_offs_5             ; 756E ce7574
        JMP    comp_place_parts12       ; 7571 7e74c8

* 부분 1, 2의 오프셋. 둘째 줄: 반전
comp_offs_5
        FCB    $00,$F0,$F0,$00          ; 7574
        FCB    $10,$F0,$20,$00          ; 7578

* 종류 F
comp_place_f
        LDU    #comp_offs_f             ; 757C ce7582
        JMP    comp_place_parts12       ; 757F 7e74c8

* 부분 1, 2의 오프셋. 둘째 줄: 반전
comp_offs_f
        FCB    $10,$F0,$10,$E0          ; 7582
        FCB    $00,$F0,$00,$E0          ; 7586

* 종류 6: 부분 3은 방향 전체에 따라 달라짐
comp_place_6
        LDU    #comp_offs_6             ; 758A ce75bd
        JSR    comp_place_parts12       ; 758D bd74c8
        BSR    comp_flip_part3          ; 7590 8d13  부분 3의 반전 비트(Y의 변화는 쓰지 않음)
        LDU    #comp_offs_6_part3       ; 7592 ce75c5  방향별 부분 3의 오프셋

* 부분 3을 배치한다. 입력: U = 오프셋 쌍, 인덱스 = 방향 -3(b7은 빠짐)
comp_place_part3_dir
        LDA    <<-3,X                   ; 7595 a61d
        LSLA                            ; 7597 48  방향당 두 바이트
        LDD    A,U                      ; 7598 ecc6
        ADDA   <<-$0C,X                 ; 759A ab14
        STA    <$3C,X                   ; 759C a7883c  부분 3
        ADDB   <<-$0A,X                 ; 759F eb16
        STB    <$3E,X                   ; 75A1 e7883e
        RTS                             ; 75A4 39

* 부분 3의 반전 비트 = -3의 b7. 출력: 켜져 있으면 Y가 2만큼 더 나아감.
comp_flip_part3
        LDA    <<-3,X                   ; 75A5 a61d
        BPL    bA_loc_75B4              ; 75A7 2a0b
        LEAY   <<2,Y                    ; 75A9 3122  둘째 오프셋 쌍
        LDA    <$4B,X                   ; 75AB a6884b
        ORA    #$20                     ; 75AE 8a20  반전됨
        STA    <$4B,X                   ; 75B0 a7884b
        RTS                             ; 75B3 39
bA_loc_75B4
        LDA    <$4B,X                   ; 75B4 a6884b
        ANDA   #$DF                     ; 75B7 84df  반전 아님
        STA    <$4B,X                   ; 75B9 a7884b
        RTS                             ; 75BC 39

* 부분 1, 2의 오프셋. 둘째 줄: 반전
comp_offs_6
        FCB    $10,$F8,$00,$F8          ; 75BD
        FCB    $00,$F8,$10,$F8          ; 75C1

* 부분 3의 오프셋, 방향 0-7마다 한 쌍
comp_offs_6_part3
        FCB    $20,$F8                  ; 75C5
        FCB    $10,$08                  ; 75C7
        FCB    $00,$00                  ; 75C9
        FCB    $00,$08                  ; 75CB
        FCB    $F0,$F8                  ; 75CD
        FCB    $F8,$E8                  ; 75CF
        FCB    $00,$00                  ; 75D1
        FCB    $18,$E8                  ; 75D3

* 종류 7
comp_place_7
        LDU    #comp_offs_347           ; 75D5 ce75ee
        LDY    #comp_offs_7             ; 75D8 108e75f6  부분 3의 오프셋

* 입력: U = 부분 1과 2의 오프셋(8바이트), Y = 부분 3의 오프셋(4바이트)
comp_place_parts123
        JSR    comp_place_parts12       ; 75DC bd74c8
        BSR    comp_flip_part3          ; 75DF 8dc4  부분 3을 반전하고 그 쌍을 고른다
        LDD    ,Y                       ; 75E1 eca4  부분 3의 오프셋
        ADDA   <<-$0C,X                 ; 75E3 ab14
        STA    <$3C,X                   ; 75E5 a7883c  그 위치
        ADDB   <<-$0A,X                 ; 75E8 eb16
        STB    <$3E,X                   ; 75EA e7883e
        RTS                             ; 75ED 39

* 종류 3, 4, 7의 부분 1, 2 오프셋. 둘째 줄: 반전
comp_offs_347
        FCB    $10,$F8,$00,$F8          ; 75EE
        FCB    $00,$F8,$10,$F8          ; 75F2

* 부분 3의 오프셋: 정상, 반전
comp_offs_7
        FCB    $F0,$F8                  ; 75F6
        FCB    $20,$F8                  ; 75F8

* 종류 8
comp_place_8
        LDU    #comp_offs_89a           ; 75FA ce7603
        LDY    #comp_offs_8             ; 75FD 108e760b  부분 3의 오프셋
        BRA    comp_place_parts123      ; 7601 20d9

* 종류 8-A의 부분 1, 2 오프셋. 둘째 줄: 반전
comp_offs_89a
        FCB    $10,$F0,$00,$F0          ; 7603
        FCB    $00,$F0,$10,$F0          ; 7607

* 부분 3의 오프셋: 정상, 반전
comp_offs_8
        FCB    $F0,$00                  ; 760B
        FCB    $20,$00                  ; 760D

* 종류 9
comp_place_9
        LDU    #comp_offs_89a           ; 760F ce7603
        LDY    #comp_offs_9             ; 7612 108e7618  부분 3의 오프셋
        BRA    comp_place_parts123      ; 7616 20c4

* 부분 3의 오프셋: 정상, 반전
comp_offs_9
        FCB    $F8,$E8                  ; 7618
        FCB    $18,$E8                  ; 761A

* 종류 A
comp_place_a
        LDU    #comp_offs_89a           ; 761C ce7603
        LDY    #comp_offs_a             ; 761F 108e7625  부분 3의 오프셋
        BRA    comp_place_parts123      ; 7623 20b7

* 부분 3의 오프셋: 정상, 반전
comp_offs_a
        FCB    $20,$10                  ; 7625
        FCB    $F0,$10                  ; 7627

* 종류 E: 종류 6과 같고 오프셋만 다름
comp_place_e
        LDU    #comp_offs_e             ; 7629 ce7638
        JSR    comp_place_parts12       ; 762C bd74c8
        JSR    comp_flip_part3          ; 762F bd75a5  부분 3 좌우 반전
        LDU    #comp_offs_e_part3       ; 7632 ce7640  방향별 부분 3
        JMP    comp_place_part3_dir     ; 7635 7e7595

* 부분 1, 2의 오프셋. 둘째 줄: 반전
comp_offs_e
        FCB    $10,$0C,$00,$0C          ; 7638
        FCB    $00,$0C,$10,$0C          ; 763C

* 부분 3의 오프셋, 방향 0-7마다 한 쌍
comp_offs_e_part3
        FCB    $20,$0C                  ; 7640
        FCB    $00,$00                  ; 7642
        FCB    $00,$00                  ; 7644
        FCB    $00,$00                  ; 7646
        FCB    $F0,$0C                  ; 7648
        FCB    $F8,$FC                  ; 764A
        FCB    $08,$00                  ; 764C
        FCB    $18,$FC                  ; 764E

* 종류 B, C, D: 하나뿐인 부분의 반전 비트 = -3의 b7
comp_flip_part0
        LDA    <<-3,X                   ; 7650 a61d
        BPL    bA_loc_765B              ; 7652 2a07
        LDA    <<3,X                    ; 7654 a603
        ORA    #$20                     ; 7656 8a20  반전됨
        STA    <<3,X                    ; 7658 a703
        RTS                             ; 765A 39
bA_loc_765B
        LDA    <<3,X                    ; 765B a603
        ANDA   #$DF                     ; 765D 84df  반전 아님
        STA    <<3,X                    ; 765F a703
        RTS                             ; 7661 39

* 방향별 플레이어 탄 그림. 입력: U = 프레임 하나짜리 스크립트의 표, X = 탄, -3 = b0-3 인덱스, b4-5 반전 비트.
shot_set_picture
        LDB    <<-3,X                   ; 7662 e61d
        ANDB   #$0F                     ; 7664 c40f  그림의 인덱스
        LSLB                            ; 7666 58
        LDU    B,U                      ; 7667 eec5
        LEAU   <<2,U                    ; 7669 3342  머리를 건너뜀
        LDA    <<-1,U                   ; 766B a65f
        LSRA                            ; 766D 44
        LSRA                            ; 766E 44
        LSRA                            ; 766F 44
        LSRA                            ; 7670 44
        STA    <<4,X                    ; 7671 a704  종류
        LDA    <<1,U                    ; 7673 a641  지속 시간. 스크립트 위치는 저장하지 않음
        STA    <<-4,X                   ; 7675 a71c
        LDA    <<-2,U                   ; 7677 a65e  속성
        STA    <<3,X                    ; 7679 a703
        LDA    ,U                       ; 767B a6c4  코드와 상위 코드 비트
        LDB    <<-1,U                   ; 767D e65f
        ANDB   #$0F                     ; 767F c40f
        STD    <<-8,X                   ; 7681 ed18
        LDA    <<-3,X                   ; 7683 a61d
        ANDA   #$30                     ; 7685 8430  방향 값에 반전 비트가 들어 있음
        ORA    <<3,X                    ; 7687 aa03  속성에 더한다
        STA    <<3,X                    ; 7689 a703
        RTS                             ; 768B 39

* 빈 곳: 뱅크 끝까지 $FF
        FILL   $FF,2420                 ; 768C
