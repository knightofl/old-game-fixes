* map_draw - 시작 주소 $C329
* 스크롤로 드러난 맵의 행과 열을 타일 RAM에 그리고 바닥 판정용 유형 맵을 만든다. 부서진 벽 등의 블록 교체도 여기 있다.

* 입력: D = 거리, 맵 B. map_a_find_strip 과 같지만 맵이 뱅크 9에 있다.
map_b_find_strip
        STD    <tmpa4                   ; C329 dda4
        LDA    #$09                     ; C32B 8609  모든 스크롤 스테이지의 맵 B
        STA    IO_BANKSWITCH            ; C32D b77000
        LDY    map_b_ptr                ; C330 10be3b46
        BRA    map_find_strip           ; C334 200e

* 입력: D = 거리, script_event = 움직임(부호). 출력: Y = strip_ptr = 띠의 블록 번호 8개, 뱅크 선택됨(strip_bank),
* strip_sub = 32 픽셀 띠 안의 8픽셀 줄.
* 맵 = 거리 32 픽셀마다 워드 하나: 띠 번호. 띠 = b1:6000 의 16 바이트: 화면을 가로지르는 블록 번호(워드) 8개.
map_a_find_strip
        STD    <tmpa4                   ; C336 dda4
        STA    <saved_a                 ; C338 97e7
        LDA    <map_a_bank              ; C33A 96cd  맵 A의 뱅크
        STA    IO_BANKSWITCH            ; C33C b77000
        LDA    <saved_a                 ; C33F 96e7
        LDY    <map_a_ptr               ; C341 109ede
map_find_strip
        LDD    <tmpa4                   ; C344 dca4
        ANDB   #$E0                     ; C346 c4e0  32 의 배수
        LSRA                            ; C348 44  / 16 = 거리 / 32 의 워드 인덱스
        RORB                            ; C349 56
        LSRA                            ; C34A 44
        RORB                            ; C34B 56
        LSRA                            ; C34C 44
        RORB                            ; C34D 56
        LSRA                            ; C34E 44
        RORB                            ; C34F 56
        LDD    D,Y                      ; C350 ecab  띠 번호
        STD    <strip_no                ; C352 ddc8
        LDB    <tmpa5                   ; C354 d6a5  하위 바이트: 띠 안의 위치
        LDA    <script_event            ; C356 96a1  스크롤 값이 줄어드는가?
        BPL    loc_C35B                 ; C358 2a01
        COMB                            ; C35A 53  그러면 블록에 반대쪽 끝부터 들어간다
loc_C35B
        ANDB   #$1F                     ; C35B c41f
        LSRB                            ; C35D 54  / 8: 타일 줄 0-3
        LSRB                            ; C35E 54
        LSRB                            ; C35F 54
        STB    <strip_sub               ; C360 d7cc
        LDD    <strip_no                ; C362 dcc8  A = 띠 번호의 상위 바이트
        STB    <block_no_lo             ; C364 d7e8
        LDY    #map_strips              ; C366 108e6000  띠 000-1FF
        LDB    #$01                     ; C36A c601
        BITA   #$02                     ; C36C 8502
        BEQ    loc_C378                 ; C36E 2708
        LDY    #unused_6000             ; C370 108e6000  띠 200 이상은 뱅크 2가 된다. 맵은 00-FF 만 쓴다
        LDB    #$02                     ; C374 c602
        ANDA   #$01                     ; C376 8401
loc_C378
        STB    IO_BANKSWITCH            ; C378 f77000
        STB    <strip_bank              ; C37B d7eb
        LDB    <block_no_lo             ; C37D d6e8  띠 번호 * 16
        LSLB                            ; C37F 58
        ROLA                            ; C380 49
        LSLB                            ; C381 58
        ROLA                            ; C382 49
        LSLB                            ; C383 58  D를 왼쪽으로 네 번 시프트
        ROLA                            ; C384 49
        LSLB                            ; C385 58
        ROLA                            ; C386 49
        LEAY   D,Y                      ; C387 31ab
        STY    <strip_ptr               ; C389 109fd5  블록 종류에 다시 쓴다
        RTS                             ; C38C 39

* 맵 B의 열. 입력: Y = 띠, strip_dest = 타일 RAM 주소.
map_draw_col_chip2
        LDD    #$4800                   ; C38D cc4800  칩 2 타일 RAM의 끝
        BRA    loc_C395                 ; C390 2003

* 열 하나(타일 32 개)를 색과 함께 그린 뒤, 그 열의 블록 종류를 4800-4BFF 에 쓴다. 입력: X = strip_dest, Y = 띠.
* 블록 n: b3/b4/b5:6000 + n * 16 에 타일 코드 16 개(4개씩 4줄), 뱅크마다 블록 512 개. b5:64F0 + n 에 색 바이트.
* 종류: b8/b9:6000 + n * 8 에 4니블씩 4줄.
map_draw_col_chip1
        LDD    #$2800                   ; C392 cc2800  칩 1 타일 RAM의 끝
loc_C395
        STD    <tmpa4                   ; C395 dda4
        LDB    #$08                     ; C397 c608  띠 하나에 블록 8개
        STB    <tmpa2                   ; C399 d7a2
loc_C39B
        STA    <saved_a                 ; C39B 97e7
        LDA    <strip_bank              ; C39D 96eb  띠가 있는 뱅크, 1
        STA    IO_BANKSWITCH            ; C39F b77000
        LDA    <saved_a                 ; C3A2 96e7
        LDD    ,Y++                     ; C3A4 eca1  블록 번호
        STD    <block_no                ; C3A6 ddca
        STA    <saved_a                 ; C3A8 97e7
        LDA    #$05                     ; C3AA 8605
        STA    IO_BANKSWITCH            ; C3AC b77000
        LDA    <saved_a                 ; C3AF 96e7
        LDU    #block_colours           ; C3B1 ce64f0  블록마다 색 바이트 하나
        LDA    D,U                      ; C3B4 a6cb
        STA    <tmpa0                   ; C3B6 97a0
        LDD    <block_no                ; C3B8 dcca  상위 바이트가 뱅크를 고른다
        STB    <block_no_lo             ; C3BA d7e8
        LDU    #block_tiles_000         ; C3BC ce6000  블록 000-1FF
        LDB    #$03                     ; C3BF c603
        CMPA   #$02                     ; C3C1 8102
        BCS    loc_C3D3                 ; C3C3 250e
        LDU    #block_tiles_200         ; C3C5 ce6000  블록 200-3FF
        LDB    #$04                     ; C3C8 c604
        CMPA   #$04                     ; C3CA 8104
        BCS    loc_C3D3                 ; C3CC 2505
        LDU    #block_tiles_400         ; C3CE ce6000  블록 400-44E
        LDB    #$05                     ; C3D1 c605
loc_C3D3
        STB    IO_BANKSWITCH            ; C3D3 f77000
        ANDA   #$01                     ; C3D6 8401  뱅크 안의 블록 번호
        LDB    <block_no_lo             ; C3D8 d6e8  * 16
        LSLB                            ; C3DA 58
        ROLA                            ; C3DB 49
        LSLB                            ; C3DC 58
        ROLA                            ; C3DD 49
        LSLB                            ; C3DE 58  D를 왼쪽으로 네 번 시프트
        ROLA                            ; C3DF 49
        LSLB                            ; C3E0 58
        ROLA                            ; C3E1 49
        LEAU   D,U                      ; C3E2 33cb  블록의 첫 타일
        LDB    <strip_sub               ; C3E4 d6cc  블록의 열 0-3
        LEAU   B,U                      ; C3E6 33c5
        LDB    #$04                     ; C3E8 c604  아래로 타일 4개
loc_C3EA
        LDA    <tmpa0                   ; C3EA 96a0  블록 전체의 색
        STA    >-$400,X                 ; C3EC a789fc00
        LDA    ,U                       ; C3F0 a6c4
        STA    ,X                       ; C3F2 a784
        LEAU   <<4,U                    ; C3F4 3344  블록의 다음 줄
        LEAX   <$20,X                   ; C3F6 308820
        CMPX   <tmpa4                   ; C3F9 9ca4  층의 끝을 넘음
        BCS    loc_C401                 ; C3FB 2504
        LEAX   >-$400,X                 ; C3FD 3089fc00  맨 위로
loc_C401
        DECB                            ; C401 5a
        BNE    loc_C3EA                 ; C402 26e6
        DEC    <tmpa2                   ; C404 0aa2
        BNE    loc_C39B                 ; C406 2693
        LDB    #$08                     ; C408 c608  둘째 단계: 바닥과 벽 검사용 종류
        STB    <tmpa2                   ; C40A d7a2
        LDY    <strip_ptr               ; C40C 109ed5  같은 블록 8개
        LDX    <strip_dest              ; C40F 9ed7
        LEAX   >$2400,X                 ; C411 30892400  +2400: 타일 RAM 2400 -> 종류 맵 4800. 칩 2는 6800, 즉 ROM이 되어 아무것도 저장되지 않는다
loc_C415
        STA    <saved_a                 ; C415 97e7
        LDA    <strip_bank              ; C417 96eb  다시 띠
        STA    IO_BANKSWITCH            ; C419 b77000
        LDA    <saved_a                 ; C41C 96e7
        LDD    ,Y++                     ; C41E eca1
        STB    <block_no_lo             ; C420 d7e8
        LDU    #block_types_000         ; C422 ce6000  블록 000-3FF
        LDB    #$08                     ; C425 c608
        BITA   #$04                     ; C427 8504
        BEQ    loc_C432                 ; C429 2707
        LDU    #block_types_400         ; C42B ce6000  블록 400 이상
        LDB    #$09                     ; C42E c609
        ANDA   #$03                     ; C430 8403
loc_C432
        STB    IO_BANKSWITCH            ; C432 f77000
        LDB    <block_no_lo             ; C435 d6e8
        LSLB                            ; C437 58  * 8
        ROLA                            ; C438 49
        LSLB                            ; C439 58
        ROLA                            ; C43A 49
        LSLB                            ; C43B 58
        ROLA                            ; C43C 49
        LEAU   D,U                      ; C43D 33cb
        CLRA                            ; C43F 4f
        LDB    <strip_sub               ; C440 d6cc  열 0-3
        LSRB                            ; C442 54  한 바이트에 종류 둘: 홀수 열 = 하위 니블
        BCC    loc_C446                 ; C443 2401
        INCA                            ; C445 4c
loc_C446
        STA    <tmpa0                   ; C446 97a0
        LEAU   B,U                      ; C448 33c5
        LDB    #$04                     ; C44A c604
loc_C44C
        LDA    ,U++                     ; C44C a6c1  줄마다 2바이트
        TST    <tmpa0                   ; C44E 0da0
        BNE    loc_C456                 ; C450 2604
        LSRA                            ; C452 44  짝수 열: 상위 니블
        LSRA                            ; C453 44
        LSRA                            ; C454 44
        LSRA                            ; C455 44
loc_C456
        ANDA   #$0F                     ; C456 840f  종류 0-15, 실제로는 0-3과 5-7이 나온다
        STA    ,X                       ; C458 a784
        LEAX   <$20,X                   ; C45A 308820  종류 맵의 다음 줄
        DECB                            ; C45D 5a
        BNE    loc_C44C                 ; C45E 26ec
        DEC    <tmpa2                   ; C460 0aa2
        BNE    loc_C415                 ; C462 26b1
        RTS                             ; C464 39

* 행 하나(타일 32 개)를 색과 함께 그린 뒤 그 블록 종류를 쓴다. 입력: X = strip_dest, Y = 띠. 데이터 형식은 map_draw_col_chip1 참조.
map_draw_row
        LDB    #$08                     ; C465 c608  가로로 블록 8개
        STB    <tmpa2                   ; C467 d7a2
loc_C469
        STA    <saved_a                 ; C469 97e7
        LDA    <strip_bank              ; C46B 96eb  띠가 있는 뱅크, 1
        STA    IO_BANKSWITCH            ; C46D b77000
        LDA    <saved_a                 ; C470 96e7
        LDD    ,Y++                     ; C472 eca1  블록 번호
        STD    <block_no                ; C474 ddca
        STA    <saved_a                 ; C476 97e7
        LDA    #$05                     ; C478 8605  색 바이트는 뱅크 5에 있다
        STA    IO_BANKSWITCH            ; C47A b77000
        LDA    <saved_a                 ; C47D 96e7
        LDU    #block_colours           ; C47F ce64f0  블록의 색
        LDA    D,U                      ; C482 a6cb
        STA    <tmpa0                   ; C484 97a0
        LDD    <block_no                ; C486 dcca
        STB    <block_no_lo             ; C488 d7e8
        LDU    #block_tiles_000         ; C48A ce6000
        LDB    #$03                     ; C48D c603
        CMPA   #$02                     ; C48F 8102  블록 000-1FF
        BCS    loc_C4A1                 ; C491 250e
        LDU    #block_tiles_200         ; C493 ce6000  블록 200-3FF
        LDB    #$04                     ; C496 c604
        CMPA   #$04                     ; C498 8104
        BCS    loc_C4A1                 ; C49A 2505
        LDU    #block_tiles_400         ; C49C ce6000  블록 400 이상
        LDB    #$05                     ; C49F c605
loc_C4A1
        STB    IO_BANKSWITCH            ; C4A1 f77000
        ANDA   #$01                     ; C4A4 8401
        LDB    <block_no_lo             ; C4A6 d6e8  * 16
        LSLB                            ; C4A8 58
        ROLA                            ; C4A9 49
        LSLB                            ; C4AA 58
        ROLA                            ; C4AB 49
        LSLB                            ; C4AC 58  D를 왼쪽으로 네 번 시프트
        ROLA                            ; C4AD 49
        LSLB                            ; C4AE 58
        ROLA                            ; C4AF 49
        LEAU   D,U                      ; C4B0 33cb
        LDB    <strip_sub               ; C4B2 d6cc  블록의 줄 0-3
        LSLB                            ; C4B4 58  한 줄에 타일 4개
        LSLB                            ; C4B5 58
        LEAU   B,U                      ; C4B6 33c5
        LDB    #$04                     ; C4B8 c604
loc_C4BA
        LDA    <tmpa0                   ; C4BA 96a0  색 RAM은 $400 아래
        STA    >-$400,X                 ; C4BC a789fc00
        LDA    ,U+                      ; C4C0 a6c0  타일 코드
        STA    ,X+                      ; C4C2 a780
        DECB                            ; C4C4 5a
        BNE    loc_C4BA                 ; C4C5 26f3
        DEC    <tmpa2                   ; C4C7 0aa2
        BNE    loc_C469                 ; C4C9 269e
        LDB    #$08                     ; C4CB c608  둘째 단계: 종류
        STB    <tmpa2                   ; C4CD d7a2
        LDY    <strip_ptr               ; C4CF 109ed5
        LDX    <strip_dest              ; C4D2 9ed7
        LEAX   >$2400,X                 ; C4D4 30892400  +2400: 종류 맵 4800 (칩 2: 6800 = ROM, 효과 없음)
loc_C4D8
        STA    <saved_a                 ; C4D8 97e7
        LDA    <strip_bank              ; C4DA 96eb  다시 띠
        STA    IO_BANKSWITCH            ; C4DC b77000
        LDA    <saved_a                 ; C4DF 96e7
        LDD    ,Y++                     ; C4E1 eca1
        STB    <block_no_lo             ; C4E3 d7e8
        LDU    #block_types_000         ; C4E5 ce6000  블록 000-3FF
        LDB    #$08                     ; C4E8 c608
        BITA   #$04                     ; C4EA 8504
        BEQ    loc_C4F5                 ; C4EC 2707
        LDU    #block_types_400         ; C4EE ce6000  블록 400 이상
        LDB    #$09                     ; C4F1 c609
        ANDA   #$03                     ; C4F3 8403
loc_C4F5
        STB    IO_BANKSWITCH            ; C4F5 f77000
        LDB    <block_no_lo             ; C4F8 d6e8
        LSLB                            ; C4FA 58  * 8
        ROLA                            ; C4FB 49
        LSLB                            ; C4FC 58
        ROLA                            ; C4FD 49
        LSLB                            ; C4FE 58
        ROLA                            ; C4FF 49
        LEAU   D,U                      ; C500 33cb
        LDB    <strip_sub               ; C502 d6cc  블록의 줄, 각 2바이트
        LSLB                            ; C504 58
        LEAU   B,U                      ; C505 33c5
        LDB    #$02                     ; C507 c602  2바이트 = 종류 4개
loc_C509
        LDA    ,U                       ; C509 a6c4
        LSRA                            ; C50B 44  상위 니블 먼저
        LSRA                            ; C50C 44
        LSRA                            ; C50D 44
        LSRA                            ; C50E 44
        STA    ,X+                      ; C50F a780  왼쪽 타일
        LDA    ,U+                      ; C511 a6c0
        ANDA   #$0F                     ; C513 840f  하위 니블
        STA    ,X+                      ; C515 a780  오른쪽 타일
        DECB                            ; C517 5a
        BNE    loc_C509                 ; C518 26ef
        DEC    <tmpa2                   ; C51A 0aa2
        BNE    loc_C4D8                 ; C51C 26ba
        RTS                             ; C51E 39

* 출력: strip_dest = 보이게 될 열의 맨 위 타일, 칩 1.
map_a_dest_col
        LDX    #K1_TILE_A+$1F           ; C51F 8e241f  스크롤 감소: 화면 앞의 한 열
        LDA    <scroll_dx               ; C522 96b8
        BMI    loc_C529                 ; C524 2b03
        LDX    #K1_TILE_A+$1E           ; C526 8e241e  스크롤 증가: 마지막 열 뒤
loc_C529
        LDB    <scroll_x_next           ; C529 d6ba
        ADDB   #$07                     ; C52B cb07  타일 단위로 올림
        LSRB                            ; C52D 54
        LSRB                            ; C52E 54
        LSRB                            ; C52F 54
        LEAX   B,X                      ; C530 3085
        CMPX   #$2420                   ; C532 8c2420  첫 줄의 끝을 넘음: 맵은 고리 모양이다
        BCS    loc_C53A                 ; C535 2503
        LEAX   <-$20,X                  ; C537 3088e0
loc_C53A
        STX    <strip_dest              ; C53A 9fd7
        RTS                             ; C53C 39

* 칩 2의 맵 B도 같다.
map_b_dest_col
        LDX    #K2_TILE_A+$1F           ; C53D 8e441f
        LDA    bg_scroll_dx             ; C540 b63b38  움직임의 방향
        BMI    loc_C548                 ; C543 2b03
        LDX    #K2_TILE_A+$1E           ; C545 8e441e
loc_C548
        LDB    bg_scroll_x_next         ; C548 f63b3a
        ADDB   #$07                     ; C54B cb07
        LSRB                            ; C54D 54  픽셀을 타일로
        LSRB                            ; C54E 54
        LSRB                            ; C54F 54
        LEAX   B,X                      ; C550 3085
        CMPX   #$4420                   ; C552 8c4420  32 열의 고리
        BCS    loc_C55A                 ; C555 2503
        LEAX   <-$20,X                  ; C557 3088e0
loc_C55A
        STX    <strip_dest              ; C55A 9fd7
        RTS                             ; C55C 39

* 출력: strip_dest = 보이게 될 행의 첫 타일, 칩 1.
* 실행된 적 없음: C564 와 C588 (스크롤 증가): 종류 4인 스테이지가 없다.
map_a_dest_row
        LDX    #K1_TILE_A+$20           ; C55D 8e2420  스크롤 감소: 줄 1(칩의 줄 0-15 는 보이지 않는다)
        LDA    <scroll_dy               ; C560 96b9
        BMI    loc_C567                 ; C562 2b03
        LDX    #K1_TILE_A+$3C0          ; C564 8e27c0  스크롤 증가: 줄 30
loc_C567
        LDB    <scroll_y_next           ; C567 d6bc
        ADDB   #$07                     ; C569 cb07  타일 단위로 올림
        CLRA                            ; C56B 4f
        ANDB   #$F8                     ; C56C c4f8  타일 줄 * 8
        LSLB                            ; C56E 58  * 한 줄의 타일 32 개
        ROLA                            ; C56F 49
        LSLB                            ; C570 58
        ROLA                            ; C571 49
        LEAX   D,X                      ; C572 308b
        CMPX   #$2800                   ; C574 8c2800  32 줄의 고리
        BCS    loc_C57D                 ; C577 2504
        LEAX   >-$400,X                 ; C579 3089fc00
loc_C57D
        STX    <strip_dest              ; C57D 9fd7
        RTS                             ; C57F 39

* 칩 2의 맵 B도 같다.
map_b_dest_row
        LDX    #K2_TILE_A+$20           ; C580 8e4420
        LDA    bg_scroll_dy             ; C583 b63b39  움직임의 방향
        BMI    loc_C58B                 ; C586 2b03
        LDX    #K2_TILE_A+$3C0          ; C588 8e47c0
loc_C58B
        LDB    bg_scroll_y_next         ; C58B f63b3c
        ADDB   #$07                     ; C58E cb07
        CLRA                            ; C590 4f
        ANDB   #$F8                     ; C591 c4f8
        LSLB                            ; C593 58  타일 줄 * 32
        ROLA                            ; C594 49
        LSLB                            ; C595 58
        ROLA                            ; C596 49
        LEAX   D,X                      ; C597 308b  기준 주소에 더한다
        CMPX   #$4800                   ; C599 8c4800  32 줄의 고리
        BCS    loc_C5A2                 ; C59C 2504
        LEAX   >-$400,X                 ; C59E 3089fc00
loc_C5A2
        STX    <strip_dest              ; C5A2 9fd7
        RTS                             ; C5A4 39

* 한 점의 맵 종류를 읽는다. 입력: A = y, B = x (칩 좌표, 스프라이트 시스템의 오프셋 +$10 과 +$20 은 호출한 쪽이 더해 둔다).
* 출력: A = 종류, 플래그 설정됨, U = 종류 맵 4800 안의 주소. 0 = 빈 곳, 1과 6 = A1DB, A8EB, BB0B 의 물체에게 바닥, 3은 D6AA, ECD3 에서 통과할 수 있다.
* B, U, Y가 바뀐다.
map_type_at
        LDU    #K2_WORK                 ; C5A5 ce4800  바닥이 있는 층의 종류 맵

* 임의의 층에 대해 같은 일을 한다. 입력: U = 32 x 32 맵(타일 또는 종류)의 시작. 출력: U = 칸의 주소, A = 그 값.
map_cell_at
        STD    <tmpa4                   ; C5A8 dda4
        LDY    #map_cell_table          ; C5AA 108ef2dd
        LDB    <stage_type              ; C5AE d6d4
        LSLB                            ; C5B0 58
        JMP    [B,Y]                    ; C5B1 6eb5  표 F2DD, 스테이지 종류별

* 종류 0: 스크롤 없음.
map_cell_still
        CLRA                            ; C5B3 4f
        LDB    <tmpa4                   ; C5B4 d6a4
        ANDB   #$F8                     ; C5B6 c4f8  타일 줄 * 8
        LSLB                            ; C5B8 58  * 4 = 줄 * 32
        ROLA                            ; C5B9 49
        LSLB                            ; C5BA 58
        ROLA                            ; C5BB 49
        LEAU   D,U                      ; C5BC 33cb
        LDB    <tmpa5                   ; C5BE d6a5
        LSRB                            ; C5C0 54  / 8 = 열
        LSRB                            ; C5C1 54
        LSRB                            ; C5C2 54
        LEAU   B,U                      ; C5C3 33c5
        LDA    ,U                       ; C5C5 a6c4  값과 플래그
        RTS                             ; C5C7 39

* 종류 1과 2: x 스크롤을 더하고 256 에서 되돌아간다.
map_cell_scroll_x
        CLRA                            ; C5C8 4f
        LDB    <tmpa4                   ; C5C9 d6a4
        ANDB   #$F8                     ; C5CB c4f8
        LSLB                            ; C5CD 58  줄 * 32
        ROLA                            ; C5CE 49
        LSLB                            ; C5CF 58
        ROLA                            ; C5D0 49
        LEAU   D,U                      ; C5D1 33cb
        LDB    <scroll_x_next           ; C5D3 d6ba  32 열 고리 안의 위치
        ADDB   <tmpa5                   ; C5D5 dba5
        LSRB                            ; C5D7 54
        LSRB                            ; C5D8 54
        LSRB                            ; C5D9 54
        LEAU   B,U                      ; C5DA 33c5
        LDA    ,U                       ; C5DC a6c4
        RTS                             ; C5DE 39

* 종류 3과 4: y 스크롤을 더한다.
map_cell_scroll_y
        CLRA                            ; C5DF 4f
        LDB    <scroll_y_next           ; C5E0 d6bc  32 줄 고리 안의 위치
        ADDB   <tmpa4                   ; C5E2 dba4
        ANDB   #$F8                     ; C5E4 c4f8
        LSLB                            ; C5E6 58  줄 * 32
        ROLA                            ; C5E7 49
        LSLB                            ; C5E8 58
        ROLA                            ; C5E9 49
        ANDA   #$03                     ; C5EA 8403  $400 안에서 되돌아간다
        LEAU   D,U                      ; C5EC 33cb
        LDB    <tmpa5                   ; C5EE d6a5
        LSRB                            ; C5F0 54
        LSRB                            ; C5F1 54
        LSRB                            ; C5F2 54
        LEAU   B,U                      ; C5F3 33c5
        LDA    ,U                       ; C5F5 a6c4
        RTS                             ; C5F7 39

* 종류 5(미로): 검사 없음. A는 여전히 y 좌표이므로 결과는 종류가 아니다.
* 실행된 적 없음: 기지에서는 아무것도 맵을 검사하지 않는다.
map_cell_none
        RTS                             ; C5F8 39

* 미로 스테이지: 방을 둘러싼 벽, b9:65C8 의 8 x 8 블록을 칩 1로. 보스 물체 뒤에 벽을 되살리는 데도 쓴다.
maze_draw_walls
        LDA    #$09                     ; C5F9 8609
        STA    <map_src_bank            ; C5FB 97ec
        LDY    #maze_wall_blocks        ; C5FD 108e65c8
        LDX    #K1_TILE_A               ; C601 8e2400
        BRA    block_screen_draw        ; C604 2031

* 쓰이지 않음: 호출한 쪽을 찾지 못함. 뱅크 9의 맵 표(스테이지마다 워드 하나)에서 칩 2에 화면을 그렸을 것이다. Y = 표, 여기서 설정하지 않는다.
block_screen_unused
        LDA    #$09                     ; C606 8609
        STA    <map_src_bank            ; C608 97ec
        STA    <saved_a                 ; C60A 97e7
        LDA    <map_src_bank            ; C60C 96ec  표의 뱅크
        STA    IO_BANKSWITCH            ; C60E b77000
        LDA    <saved_a                 ; C611 96e7
        LDA    <stage                   ; C613 96c6
        LSLA                            ; C615 48
        LDY    A,Y                      ; C616 10aea6
        BRA    block_screen_chip2       ; C619 2019

* 정지 스테이지: 맵 B(8 x 8 블록, 뱅크 5)를 칩 1로, 색과 타일.
still_draw_map_b
        LDY    map_b_ptr                ; C61B 10be3b46
        LDA    #$05                     ; C61F 8605
        STA    <map_src_bank            ; C621 97ec
        LDX    #K1_TILE_A               ; C623 8e2400
        BRA    block_screen_draw        ; C626 200f

* 정지 스테이지: 맵 A를 칩 2로, 그 종류를 4800 으로.
still_draw_map_a
        BSR    still_draw_map_a_tiles   ; C628 8d03  타일과 색
        JMP    still_draw_types         ; C62A 7ec6c4  종류

still_draw_map_a_tiles
        LDY    <map_a_ptr               ; C62D 109ede
        LDA    #$05                     ; C630 8605
        STA    <map_src_bank            ; C632 97ec
block_screen_chip2
        LDX    #K2_TILE_A               ; C634 8e4400

* 입력: Y = 블록 번호 64 개, map_src_bank = 그 뱅크, X = 타일 RAM. 워드는 블록 8개짜리 열을 따라 내려간 뒤 다음 열로 간다.
block_screen_draw
        LDB    #$08                     ; C637 c608  8열
        STB    <tmpa4                   ; C639 d7a4
loc_C63B
        LDB    #$08                     ; C63B c608  아래로 블록 8개
        STB    <tmpa3                   ; C63D d7a3

* 블록을 아래쪽으로 그린다. 입력: Y = map_src_bank 의 블록 번호, X = 타일 RAM, 10A3 = 블록 수, 10A4 = 열 수. 형식은 map_draw_col_chip1 참조.
block_column_draw
        STA    <saved_a                 ; C63F 97e7
        LDA    <map_src_bank            ; C641 96ec
        STA    IO_BANKSWITCH            ; C643 b77000
        LDA    <saved_a                 ; C646 96e7
        LDD    ,Y++                     ; C648 eca1  블록 번호
        STD    <block_no                ; C64A ddca
        STA    <saved_a                 ; C64C 97e7
        LDA    #$05                     ; C64E 8605  색 바이트는 뱅크 5에 있다
        STA    IO_BANKSWITCH            ; C650 b77000
        LDA    <saved_a                 ; C653 96e7
        LDU    #block_colours           ; C655 ce64f0  블록의 색 바이트
        LDA    D,U                      ; C658 a6cb
        STA    <tmpa0                   ; C65A 97a0
        LDD    <block_no                ; C65C dcca
        STB    <block_no_lo             ; C65E d7e8
        LDU    #block_tiles_000         ; C660 ce6000  블록 000-1FF
        LDB    #$03                     ; C663 c603
        CMPA   #$02                     ; C665 8102
        BCS    loc_C677                 ; C667 250e
        LDU    #block_tiles_200         ; C669 ce6000  블록 200-3FF
        LDB    #$04                     ; C66C c604
        CMPA   #$04                     ; C66E 8104
        BCS    loc_C677                 ; C670 2505
        LDU    #block_tiles_400         ; C672 ce6000  블록 400 이상
        LDB    #$05                     ; C675 c605
loc_C677
        STB    IO_BANKSWITCH            ; C677 f77000
        ANDA   #$01                     ; C67A 8401
        LDB    <block_no_lo             ; C67C d6e8  * 16
        LSLB                            ; C67E 58
        ROLA                            ; C67F 49
        LSLB                            ; C680 58
        ROLA                            ; C681 49
        LSLB                            ; C682 58  D를 왼쪽으로 네 번 시프트
        ROLA                            ; C683 49
        LSLB                            ; C684 58
        ROLA                            ; C685 49
        LEAU   D,U                      ; C686 33cb
        LDB    #$04                     ; C688 c604  4줄
        STB    <tmpa2                   ; C68A d7a2
        LDB    <tmpa0                   ; C68C d6a0  타일 16 개 모두의 색
loc_C68E
        LDA    ,U+                      ; C68E a6c0
        STA    ,X                       ; C690 a784
        STB    >-$400,X                 ; C692 e789fc00  색 RAM
        LDA    ,U+                      ; C696 a6c0
        STA    <<1,X                    ; C698 a701
        STB    >-$3FF,X                 ; C69A e789fc01
        LDA    ,U+                      ; C69E a6c0  줄의 셋째 타일
        STA    <<2,X                    ; C6A0 a702
        STB    >-$3FE,X                 ; C6A2 e789fc02
        LDA    ,U+                      ; C6A6 a6c0
        STA    <<3,X                    ; C6A8 a703  줄의 넷째 타일
        STB    >-$3FD,X                 ; C6AA e789fc03
        LEAX   <$20,X                   ; C6AE 308820  다음 타일 줄
        DEC    <tmpa2                   ; C6B1 0aa2
        BNE    loc_C68E                 ; C6B3 26d9
        DEC    <tmpa3                   ; C6B5 0aa3
        BNE    block_column_draw        ; C6B7 2686
        LEAX   >-$3FC,X                 ; C6B9 3089fc04  위로 32 줄, 오른쪽으로 타일 4개
        DEC    <tmpa4                   ; C6BD 0aa4
        LBNE   loc_C63B                 ; C6BF 1026ff78
        RTS                             ; C6C3 39

* 맵 A(8 x 8 블록)의 종류를 종류 맵 4800 에 쓴다.
still_draw_types
        LDY    <map_a_ptr               ; C6C4 109ede
        LDX    #K2_WORK                 ; C6C7 8e4800
        LDB    #$08                     ; C6CA c608  블록 8개짜리 열 8개
        STB    <tmpa3                   ; C6CC d7a3
loc_C6CE
        LDB    #$08                     ; C6CE c608
        STB    <tmpa2                   ; C6D0 d7a2
loc_C6D2
        STA    <saved_a                 ; C6D2 97e7
        LDA    <map_src_bank            ; C6D4 96ec  다시 맵 A
        STA    IO_BANKSWITCH            ; C6D6 b77000
        LDA    <saved_a                 ; C6D9 96e7
        LDD    ,Y++                     ; C6DB eca1
        STB    <block_no_lo             ; C6DD d7e8
        LDU    #block_types_000         ; C6DF ce6000  블록 000-3FF
        LDB    #$08                     ; C6E2 c608
        BITA   #$04                     ; C6E4 8504
        BEQ    loc_C6EF                 ; C6E6 2707
        LDU    #block_types_400         ; C6E8 ce6000  블록 400 이상
        LDB    #$09                     ; C6EB c609
        ANDA   #$03                     ; C6ED 8403
loc_C6EF
        STB    IO_BANKSWITCH            ; C6EF f77000
        LDB    <block_no_lo             ; C6F2 d6e8  * 8
        LSLB                            ; C6F4 58
        ROLA                            ; C6F5 49
        LSLB                            ; C6F6 58
        ROLA                            ; C6F7 49
        LSLB                            ; C6F8 58
        ROLA                            ; C6F9 49
        LEAU   D,U                      ; C6FA 33cb
        LDB    #$04                     ; C6FC c604  4줄, 각 2바이트
loc_C6FE
        LDA    ,U                       ; C6FE a6c4  상위 니블 = 왼쪽 타일
        LSRA                            ; C700 44
        LSRA                            ; C701 44
        LSRA                            ; C702 44
        LSRA                            ; C703 44
        STA    ,X                       ; C704 a784
        LDA    ,U+                      ; C706 a6c0
        ANDA   #$0F                     ; C708 840f  하위 니블
        STA    <<1,X                    ; C70A a701
        LDA    ,U                       ; C70C a6c4  둘째 바이트: 타일 3과 4
        LSRA                            ; C70E 44
        LSRA                            ; C70F 44
        LSRA                            ; C710 44
        LSRA                            ; C711 44
        STA    <<2,X                    ; C712 a702
        LDA    ,U+                      ; C714 a6c0
        ANDA   #$0F                     ; C716 840f  하위 니블
        STA    <<3,X                    ; C718 a703
        LEAX   <$20,X                   ; C71A 308820
        DECB                            ; C71D 5a  블록의 다음 줄
        BNE    loc_C6FE                 ; C71E 26de
        DEC    <tmpa2                   ; C720 0aa2
        BNE    loc_C6D2                 ; C722 26ae
        LEAX   >-$3FC,X                 ; C724 3089fc04  다음 블록 열
        DEC    <tmpa3                   ; C728 0aa3
        BNE    loc_C6CE                 ; C72A 26a2
        RTS                             ; C72C 39

* 적 위치의 맵을 바꾼다(파괴된 포, 열린 벽 ...): 한 층의 타일과 색, 그리고 블록 종류. 입력: X = 적 기록.
* FB36 (적 종류 -$0F 순서): b7 = 칩 2, b0-6 = FC94 의 기록: y 오프셋, x 오프셋, 세로 블록 수, 가로 블록 수, 블록 번호의 포인터
* (뱅크 5 또는 고정 ROM), 열 단위로 저장됨. X는 유지, A, B, Y, U는 변경.
* 실행된 적 없음: 블록 400 이상(목록에 하나도 없음)과 고리 가장자리의 되돌림(그곳에 놓인 교체 그림이 없었음).
map_replace_blocks
        LDU    #enemy_replacements      ; C72D cefb36
        LDA    <<-$0F,X                 ; C730 a611
        LDB    A,U                      ; C732 e6c6  어느 교체인지
        STB    repl_index               ; C734 f73b5c
        ANDB   #$7F                     ; C737 c47f
        LDU    #map_replacements        ; C739 cefc94
        LDA    #$06                     ; C73C 8606  기록마다 6바이트
        MUL                             ; C73E 3d
        LEAU   D,U                      ; C73F 33cb
        LDD    <<2,U                    ; C741 ec42  블록 단위의 높이와 폭
        STD    <repl_rows               ; C743 dddc
        LDD    ,U                       ; C745 ecc4  적 중심에서의 오프셋
        ADDA   <<-$0C,X                 ; C747 ab14  y
        ADDB   <<-$0A,X                 ; C749 eb16  x
        LDY    <<4,U                    ; C74B 10ae44  블록 번호
        STY    <tmpaa                   ; C74E 109faa
        LDU    #K1_TILE_A               ; C751 ce2400  층
        TST    repl_index               ; C754 7d3b5c
        BPL    loc_C75C                 ; C757 2a03
        LDU    #K2_TILE_A               ; C759 ce4400
loc_C75C
        LEAU   >$0400,U                 ; C75C 33c90400  층의 끝
        STU    repl_layer_end           ; C760 ff3b5a
        LEAU   >-$400,U                 ; C763 33c9fc00  처음부터 다시
        JSR    map_cell_at              ; C767 bdc5a8  U = 왼쪽 위 모서리의 타일
        STX    <tmp_ae                  ; C76A 9fae  적 포인터 보존
        LEAX   ,U                       ; C76C 30c4
        STX    <tmpac                   ; C76E 9fac  둘째 단계의 시작 위치
        LDY    <tmpaa                   ; C770 109eaa
        LDB    <repl_cols               ; C773 d6dd
        STB    <tmpa5                   ; C775 d7a5
loc_C777
        STX    <turn_step               ; C777 9fda  블록 열의 맨 위
        LDB    <repl_rows               ; C779 d6dc
        STB    <tmpa4                   ; C77B d7a4
loc_C77D
        STA    <saved_a                 ; C77D 97e7
        LDA    #$05                     ; C77F 8605  속성 표는 뱅크 5에 있다
        STA    IO_BANKSWITCH            ; C781 b77000
        LDA    <saved_a                 ; C784 96e7
        LDD    ,Y                       ; C786 eca4
        LDU    #block_colours           ; C788 ce64f0  색 바이트
        STA    <saved_a                 ; C78B 97e7
        LDA    #$05                     ; C78D 8605  뱅크 5가 아직 선택되어 있다
        STA    IO_BANKSWITCH            ; C78F b77000
        LDA    <saved_a                 ; C792 96e7
        LDA    D,U                      ; C794 a6cb
        STA    <tmpa0                   ; C796 97a0
        LDD    ,Y++                     ; C798 eca1  블록 번호
        STB    <block_no_lo             ; C79A d7e8
        LDU    #block_tiles_000         ; C79C ce6000  블록 000-1FF
        LDB    #$03                     ; C79F c603
        CMPA   #$02                     ; C7A1 8102
        BCS    loc_C7B3                 ; C7A3 250e
        LDU    #block_tiles_200         ; C7A5 ce6000  블록 200-3FF
        LDB    #$04                     ; C7A8 c604
        CMPA   #$04                     ; C7AA 8104
        BCS    loc_C7B3                 ; C7AC 2505
        LDU    #block_tiles_400         ; C7AE ce6000  블록 400 이상
        LDB    #$05                     ; C7B1 c605
loc_C7B3
        STB    IO_BANKSWITCH            ; C7B3 f77000
        ANDA   #$01                     ; C7B6 8401
        LDB    <block_no_lo             ; C7B8 d6e8  * 16
        LSLB                            ; C7BA 58
        ROLA                            ; C7BB 49
        LSLB                            ; C7BC 58
        ROLA                            ; C7BD 49
        LSLB                            ; C7BE 58  D를 왼쪽으로 네 번 시프트
        ROLA                            ; C7BF 49
        LSLB                            ; C7C0 58
        ROLA                            ; C7C1 49
        LEAU   D,U                      ; C7C2 33cb
        LDB    #$04                     ; C7C4 c604  4줄
        STB    <tmpa3                   ; C7C6 d7a3
loc_C7C8
        LDA    #$04                     ; C7C8 8604  타일 4개
        STA    <tmpa2                   ; C7CA 97a2
        STX    <tmpa8                   ; C7CC 9fa8
loc_C7CE
        LDB    <tmpa0                   ; C7CE d6a0  색 RAM
        STB    >-$400,X                 ; C7D0 e789fc00
        LDA    ,U+                      ; C7D4 a6c0
        STA    ,X+                      ; C7D6 a780  다음 타일, 아직 되돌림 없음
        TFR    X,D                      ; C7D8 1f10  맵의 오른쪽 가장자리?
        ANDB   #$1F                     ; C7DA c41f
        BNE    loc_C7E1                 ; C7DC 2603
        LEAX   <-$20,X                  ; C7DE 3088e0  같은 줄의 왼쪽 가장자리에서 계속
loc_C7E1
        DEC    <tmpa2                   ; C7E1 0aa2
        BNE    loc_C7CE                 ; C7E3 26e9
        LDX    <tmpa8                   ; C7E5 9ea8
        LEAX   <$20,X                   ; C7E7 308820
        CMPX   repl_layer_end           ; C7EA bc3b5a  아래쪽 가장자리
        BCS    loc_C7F3                 ; C7ED 2504
        LEAX   >-$400,X                 ; C7EF 3089fc00  맨 위에서 계속
loc_C7F3
        DEC    <tmpa3                   ; C7F3 0aa3
        BNE    loc_C7C8                 ; C7F5 26d1
        DEC    <tmpa4                   ; C7F7 0aa4  아래의 다음 블록
        BNE    loc_C77D                 ; C7F9 2682
        LDX    <turn_step               ; C7FB 9eda
        LEAX   <<4,X                    ; C7FD 3004  다음 블록 열
        TFR    X,D                      ; C7FF 1f10
        ANDB   #$1F                     ; C801 c41f
        CMPB   #$04                     ; C803 c104  열 번호가 한 바퀴 돌았는가?
        BCC    loc_C80A                 ; C805 2403
        LEAX   <-$20,X                  ; C807 3088e0
loc_C80A
        DEC    <tmpa5                   ; C80A 0aa5
        LBNE   loc_C777                 ; C80C 1026ff67
        LDY    <tmpaa                   ; C810 109eaa  둘째 단계: 종류
        LDX    <tmpac                   ; C813 9eac
        LEAX   >$2400,X                 ; C815 30892400  타일 RAM + 2400 = 종류 맵
        TST    repl_index               ; C819 7d3b5c
        BPL    loc_C822                 ; C81C 2a04
        LEAX   >-$2000,X                ; C81E 3089e000  칩 2: 추가로 - 2000, 두 층이 같은 종류 맵을 바꾼다
loc_C822
        LDB    <repl_cols               ; C822 d6dd
        STB    <tmpa5                   ; C824 d7a5
loc_C826
        STX    <turn_step               ; C826 9fda
        LDB    <repl_rows               ; C828 d6dc
        STB    <tmpa4                   ; C82A d7a4
loc_C82C
        STA    <saved_a                 ; C82C 97e7
        LDA    #$05                     ; C82E 8605  블록 목록은 뱅크 5 또는 고정 영역에 있다
        STA    IO_BANKSWITCH            ; C830 b77000
        LDA    <saved_a                 ; C833 96e7
        LDD    ,Y++                     ; C835 eca1
        STB    <block_no_lo             ; C837 d7e8
        LDU    #block_types_000         ; C839 ce6000  블록 000-3FF
        LDB    #$08                     ; C83C c608
        BITA   #$04                     ; C83E 8504
        BEQ    loc_C849                 ; C840 2707
        LDU    #block_types_400         ; C842 ce6000  블록 400 이상
        LDB    #$09                     ; C845 c609
        ANDA   #$03                     ; C847 8403
loc_C849
        STB    IO_BANKSWITCH            ; C849 f77000
        LDB    <block_no_lo             ; C84C d6e8
        LSLB                            ; C84E 58  * 8
        ROLA                            ; C84F 49
        LSLB                            ; C850 58
        ROLA                            ; C851 49
        LSLB                            ; C852 58
        ROLA                            ; C853 49
        LEAU   D,U                      ; C854 33cb
        LDB    #$04                     ; C856 c604  4줄
        STB    <tmpa3                   ; C858 d7a3
loc_C85A
        STX    <tmpa8                   ; C85A 9fa8
        LDA    ,U                       ; C85C a6c4  상위 니블
        LSRA                            ; C85E 44
        LSRA                            ; C85F 44
        LSRA                            ; C860 44
        LSRA                            ; C861 44
        STA    ,X+                      ; C862 a780  왼쪽 타일
        TFR    X,D                      ; C864 1f10
        ANDB   #$1F                     ; C866 c41f  오른쪽 가장자리
        BNE    loc_C86D                 ; C868 2603
        LEAX   <-$20,X                  ; C86A 3088e0
loc_C86D
        LDA    ,U+                      ; C86D a6c0  하위 니블
        ANDA   #$0F                     ; C86F 840f
        STA    ,X+                      ; C871 a780
        TFR    X,D                      ; C873 1f10
        ANDB   #$1F                     ; C875 c41f  오른쪽 가장자리
        BNE    loc_C87C                 ; C877 2603
        LEAX   <-$20,X                  ; C879 3088e0
loc_C87C
        LDA    ,U                       ; C87C a6c4  둘째 바이트: 타일 3과 4
        LSRA                            ; C87E 44
        LSRA                            ; C87F 44
        LSRA                            ; C880 44
        LSRA                            ; C881 44
        STA    ,X+                      ; C882 a780
        TFR    X,D                      ; C884 1f10  오른쪽 가장자리
        ANDB   #$1F                     ; C886 c41f
        BNE    loc_C88D                 ; C888 2603
        LEAX   <-$20,X                  ; C88A 3088e0
loc_C88D
        LDA    ,U+                      ; C88D a6c0
        ANDA   #$0F                     ; C88F 840f  넷째 타일, X는 아래에서 다시 읽는다
        STA    ,X                       ; C891 a784
        LDX    <tmpa8                   ; C893 9ea8  다음 줄
        LEAX   <$20,X                   ; C895 308820
        CMPX   #$4C00                   ; C898 8c4c00  종류 맵의 아래쪽 가장자리
        BCS    loc_C8A1                 ; C89B 2504
        LEAX   >-$400,X                 ; C89D 3089fc00
loc_C8A1
        DEC    <tmpa3                   ; C8A1 0aa3
        BNE    loc_C85A                 ; C8A3 26b5
        DEC    <tmpa4                   ; C8A5 0aa4
        BNE    loc_C82C                 ; C8A7 2683
        LDX    <turn_step               ; C8A9 9eda
        LEAX   <<4,X                    ; C8AB 3004  다음 블록 열
        TFR    X,D                      ; C8AD 1f10
        ANDB   #$1F                     ; C8AF c41f
        CMPB   #$04                     ; C8B1 c104
        BCC    loc_C8B8                 ; C8B3 2403
        LEAX   <-$20,X                  ; C8B5 3088e0
loc_C8B8
        DEC    <tmpa5                   ; C8B8 0aa5
        LBNE   loc_C826                 ; C8BA 1026ff68
        LDX    <tmp_ae                  ; C8BE 9eae  적 기록
        RTS                             ; C8C0 39

* 핵이 있는 방: core_active 가 설정된 동안 전기 울타리를 돌린다. 상태(F2E9): 시작, 진행, 핵 파괴, 끝. 관찰: 양옆 벽의 상자 사이로 바닥을 가로지르는 노란 섬광 두 줄.
core_update
        LDA    core_active              ; C8C1 b63b20
        BNE    loc_C8C7                 ; C8C4 2601
        RTS                             ; C8C6 39
loc_C8C7
        LDU    #core_state_table        ; C8C7 cef2e9
        LDB    core_state               ; C8CA f63b21
        LSLB                            ; C8CD 58
        JMP    [B,U]                    ; C8CE 6ed5

* 상태 0: 첫 그림, 팔레트 순환 다섯 개, 3부분짜리 스프라이트 묶음 둘.
core_state_start
        LDD    #core_wall_pictures      ; C8D0 cc6648  블록 5개짜리 그림 7개
        STD    core_anim_ptr            ; C8D3 fd3b24
        LDA    #$01                     ; C8D6 8601
        STA    core_anim_time           ; C8D8 b73b23
        JSR    core_anim_step           ; C8DB bdc976
        INC    core_state               ; C8DE 7c3b21  상태 1
        LDB    #$FF                     ; C8E1 c6ff  읽는 곳을 찾지 못함
        STB    core_unused              ; C8E3 f73b22
        LDU    #core_room_cycles_list   ; C8E6 ce6348  팔레트 순환 5개의 목록
        LDB    #$05                     ; C8E9 c605
        JSR    color_anim_start         ; C8EB bdc9ac
        LDX    #group1_rec              ; C8EE 8e1930  첫째 묶음: 기록 1920, 1938, 1950
        LDA    #$81                     ; C8F1 8681  사용 중, 적 목록에는 속하지 않음
        STA    <<-$10,X                 ; C8F3 a710
        STA    <<8,X                    ; C8F5 a708
        STA    <$20,X                   ; C8F7 a78820
        STA    <$38,X                   ; C8FA a78838  둘째 묶음: 기록 1968, 1980, 1998
        STA    <$50,X                   ; C8FD a78850
        STA    <$68,X                   ; C900 a78868
        LDD    #$A884                   ; C903 cca884  y = $A8, x = $84
        STA    <<-$0C,X                 ; C906 a714
        STB    <<-$0A,X                 ; C908 e716
        LDA    #$38                     ; C90A 8638  둘째 묶음은 y = $38
        STA    <$3C,X                   ; C90C a7883c
        STB    <$3E,X                   ; C90F e7883e
        LDU    #core_room_sprites_2     ; C912 ce7104
        JSR    script_set               ; C915 bdbe31
        LEAX   <$48,X                   ; C918 308848
        LDU    #core_room_sprites_1     ; C91B ce70fc
        JMP    script_set               ; C91E 7ebe31

* 상태 1: 애니메이션. 핵이 파괴되면 D1B0 에서 상태 2가 된다.
core_state_run
        JMP    core_anim_step           ; C921 7ec976

* 상태 2: 팔레트 순환 다섯 개의 타이머를 지워 멈추고(각 순환의 첫 바이트 = 색 번호, 3B80 에 색마다 3바이트)
* 보통 벽을 다시 그린다.
core_state_stop
        STA    <saved_a                 ; C924 97e7
        LDA    #$0B                     ; C926 860b  팔레트 순환은 뱅크 B에 있다
        STA    IO_BANKSWITCH            ; C928 b77000
        LDA    <saved_a                 ; C92B 96e7
        LDB    core_room_cycles_0       ; C92D f66352  순환 1의 색 번호
        LDU    #color_anim_tab          ; C930 ce3b80
        LDA    #$03                     ; C933 8603
        MUL                             ; C935 3d
        CLR    D,U                      ; C936 6fcb  타이머 0 = 꺼짐
        LDB    core_room_cycles_1       ; C938 f66369  순환 2
        LDU    #color_anim_tab          ; C93B ce3b80
        LDA    #$03                     ; C93E 8603
        MUL                             ; C940 3d
        CLR    D,U                      ; C941 6fcb
        LDB    core_room_cycles_2       ; C943 f66380  순환 3
        LDU    #color_anim_tab          ; C946 ce3b80
        LDA    #$03                     ; C949 8603
        MUL                             ; C94B 3d
        CLR    D,U                      ; C94C 6fcb
        LDB    core_room_cycles_3       ; C94E f66397  순환 4
        LDU    #color_anim_tab          ; C951 ce3b80
        LDA    #$03                     ; C954 8603
        MUL                             ; C956 3d
        CLR    D,U                      ; C957 6fcb
        LDB    core_room_cycles_4       ; C959 f663ae  순환 5
        LDU    #color_anim_tab          ; C95C ce3b80
        LDA    #$03                     ; C95F 8603
        MUL                             ; C961 3d
        CLR    D,U                      ; C962 6fcb
        INC    core_state               ; C964 7c3b21  상태 3
        JMP    maze_draw_walls          ; C967 7ec5f9

* 상태 3: 울타리가 꺼지고 앞길이 다시 열린다.
core_state_end
        CLR    core_active              ; C96A 7f3b20
        CLR    kill_all_enemies         ; C96D 7f3b2c
        CLR    <fight_lock              ; C970 0fe3
        CLR    corridor_type5_done      ; C972 7f336f
        RTS                             ; C975 39

* 섬광 그림 7개(바닥을 가로지르는 블록 5개) 중 다음 것을 칩 1의 줄 6, 열 22 위치에 그린다.
* 버그: C979 의 분기가 거꾸로다. 타이머가 0이 되는 한 프레임(첫 호출뿐)에만 복귀하고 나머지에서는 모두 그린다. 그림마다
* 타이머를 16 으로 맞추므로 그림은 매 프레임 바뀌고(측정함, analysis/bugs/maps.md) 16 프레임 지연은 효과가 없다.
core_anim_step
        DEC    core_anim_time           ; C976 7a3b23
        BNE    loc_C97C                 ; C979 2601  0 아님: 그린다
        RTS                             ; C97B 39
loc_C97C
        LDA    #$09                     ; C97C 8609  블록 번호는 뱅크 9에 있다
        STA    <map_src_bank            ; C97E 97ec
        LDY    core_anim_ptr            ; C980 10be3b24
        LDX    #K1_TILE_A+$D6           ; C984 8e24d6  줄 6, 열 22
        LDB    #$01                     ; C987 c601  블록 5개짜리 한 열
        STB    <tmpa4                   ; C989 d7a4
        LDB    #$05                     ; C98B c605
        STB    <tmpa3                   ; C98D d7a3
        JSR    block_column_draw        ; C98F bdc63f
        LDY    core_anim_ptr            ; C992 10be3b24
        LEAY   <<$0A,Y                  ; C996 312a  5워드
        CMPY   #core_wall_pictures+$46  ; C998 108c668e  그림 7개의 끝
        BCS    loc_C9A2                 ; C99C 2504
        LDY    #core_wall_pictures      ; C99E 108e6648  다시 첫 그림
loc_C9A2
        STY    core_anim_ptr            ; C9A2 10bf3b24
        LDB    #$10                     ; C9A6 c610  16 프레임(위 참조)
        STB    core_anim_time           ; C9A8 f73b23
        RTS                             ; C9AB 39
