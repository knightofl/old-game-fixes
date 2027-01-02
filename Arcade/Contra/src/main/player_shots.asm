* player_shots - 시작 주소 $9277
* 플레이어 탄: 일반, 기관총, 레이저, 화염, 스프레드의 발사와 이동.

* 플레이어 탄 18 개를 모두 움직인다. 레이저, 스프레드, 그리고 아이템 b5(빠름)가 붙은 모든 탄은 프레임당 두 번 움직인다.
* 탄 기록: -$0F 플레이어, -$0E 시간 또는 통로의 목표 높이, -$0D 높이 등급 또는 착탄 단계, +2 레이저 길이 / 파이어 위상, +5/+6 판정 중심, +7 무기($08 = 착탄)
shots_update
        LDX    #p1_shots                ; 9277 8e1390
        CLR    <tmp54                   ; 927A 0f54  탄 번호
loc_927C
        LDA    <<-$10,X                 ; 927C a610
        BPL    loc_928E                 ; 927E 2a0e  빈 기록
        BSR    shot_run                 ; 9280 8d1c
        LDA    <<7,X                    ; 9282 a607
        CMPA   #$08                     ; 9284 8108  착탄: 두 번째 이동 없음
        BEQ    loc_928E                 ; 9286 2706
        ANDA   #$2A                     ; 9288 842a  b5 빠름, b3 스프레드, b1 레이저
        BEQ    loc_928E                 ; 928A 2702
        BSR    shot_move                ; 928C 8d50  두 번째 이동
loc_928E
        LEAX   <$18,X                   ; 928E 308818
        INC    <tmp54                   ; 9291 0c54
        LDA    <tmp54                   ; 9293 9654
        CMPA   #$12                     ; 9295 8112
        BNE    loc_927C                 ; 9297 26e3
        RTS                             ; 9299 39

* 레이저 색(상위 니블), 4프레임마다 바뀐다.
laser_colours
        FCB    $00,$10,$00,$20          ; 929A

* 탄 하나: 특수 무기의 색 효과, 그다음 이동.
shot_run
        LDA    <<7,X                    ; 929E a607
        CMPA   #$08                     ; 92A0 8108
        LBEQ   shot_impact              ; 92A2 102700c6  착탄
        ANDA   #$1A                     ; 92A6 841a
        BEQ    shot_move                ; 92A8 2734  소총과 기관총: 효과 없음
        LDB    <<-7,X                   ; 92AA e619
        ANDB   #$0F                     ; 92AC c40f  색 니블을 지운다
        STB    <<-7,X                   ; 92AE e719
        BITA   #$10                     ; 92B0 8510
        BNE    loc_92CC                 ; 92B2 2618  파이어
        ANDA   #$08                     ; 92B4 8408
        BNE    loc_92C5                 ; 92B6 260d  스프레드
        LDU    #laser_colours           ; 92B8 ce929a
        LDA    <frame_count             ; 92BB 9618
        ANDA   #$0C                     ; 92BD 840c
        LSRA                            ; 92BF 44
        LSRA                            ; 92C0 44
        LDA    A,U                      ; 92C1 a6c6  레이저 색
        BRA    loc_92DA                 ; 92C3 2015
loc_92C5
        JSR    obj_animate              ; 92C5 bdbe39  스프레드 탄이 커진다
        BSR    shot_flicker             ; 92C8 8d08  색이 매 프레임 바뀐다
        BRA    loc_92DA                 ; 92CA 200e
loc_92CC
        BSR    shot_flicker             ; 92CC 8d04  파이어: 색이 매 프레임 바뀐다
        RORA                            ; 92CE 46
        RORA                            ; 92CF 46
        BRA    loc_92DA                 ; 92D0 2008

* 출력: 홀수 프레임에 A = $40, 아니면 0(호출한 쪽의 캐리도 b5로 들어온다).
shot_flicker
        LDA    <frame_count             ; 92D2 9618
        ANDA   #$01                     ; 92D4 8401
        RORA                            ; 92D6 46
        RORA                            ; 92D7 46
        RORA                            ; 92D8 46
        RTS                             ; 92D9 39
loc_92DA
        ORA    <<-7,X                   ; 92DA aa19  새 색
        STA    <<-7,X                   ; 92DC a719

* 이동하고, 판정 중심을 설정하고, 그림을 벗어난 탄을 없앤다.
shot_move
        LDA    <<7,X                    ; 92DE a607
        CMPA   #$08                     ; 92E0 8108
        LBEQ   shot_impact              ; 92E2 10270086  착탄
        ANDA   #$1F                     ; 92E6 841f
        CMPA   #$14                     ; 92E8 8114
        BEQ    shot_fire_circle         ; 92EA 2775  파이어: 움직이는 중심 둘레를 돈다
        LDD    <<-$0C,X                 ; 92EC ec14  좌우
        ADDD   <<-2,X                   ; 92EE e31e
        STD    <<-$0C,X                 ; 92F0 ed14
        LDA    <<3,X                    ; 92F2 a603
        ANDA   #$FE                     ; 92F4 84fe  b0 = 높이의 상위 비트
        STA    <tmpa0                   ; 92F6 97a0
        LDD    ,X                       ; 92F8 ec84
        ADDD   <<-$0A,X                 ; 92FA e316  높이
        STD    <<-$0A,X                 ; 92FC ed16
        LDB    ,X                       ; 92FE e684
        SEX                             ; 9300 1d  속도의 부호
        ADCA   <<3,X                    ; 9301 a903  9비트 덧셈
        ANDA   #$01                     ; 9303 8401
        ORA    <tmpa0                   ; 9305 9aa0
        STA    <<3,X                    ; 9307 a703
shot_hit_centre
        LDA    <stage_type              ; 9309 96d4
        CMPA   #$05                     ; 930B 8105  통로 스테이지
        BEQ    loc_931F                 ; 930D 2710
        LDA    <<7,X                    ; 930F a607
        ANDA   #$02                     ; 9311 8402  레이저
        BNE    loc_931A                 ; 9313 2605
        LDD    #$0404                   ; 9315 cc0404  작은 탄의 중간 오프셋
        BRA    loc_9322                 ; 9318 2008
loc_931A
        LDD    #$0408                   ; 931A cc0408  레이저 조각은 높이 16 픽셀
        BRA    loc_9322                 ; 931D 2003
loc_931F
        LDD    #$0804                   ; 931F cc0804  통로
loc_9322
        ADDA   <<-$0C,X                 ; 9322 ab14
        ADDB   <<-$0A,X                 ; 9324 eb16
        STD    <<5,X                    ; 9326 ed05
shot_limits
        LDA    <<7,X                    ; 9328 a607
        CMPA   #$08                     ; 932A 8108
        BEQ    loc_9347                 ; 932C 2719
        LDA    <stage_type              ; 932E 96d4
        CMPA   #$05                     ; 9330 8105
        BEQ    shot_corridor_end        ; 9332 2714  통로: 목표에서 끝난다
        LDA    <<-$0C,X                 ; 9334 a614
        ADDA   #$05                     ; 9336 8b05  좌우 경계에서 5픽셀 이내(한 바퀴 돈 값)
        CMPA   #$0A                     ; 9338 810a
        BLS    shot_remove              ; 933A 2305
        LDA    <<3,X                    ; 933C a603
        ASRA                            ; 933E 47
        BCC    loc_9347                 ; 933F 2406  높이 상위 비트 0: 아직 안쪽

* 기록을 비운다; 판정 중심 0.
shot_remove
        CLRA                            ; 9341 4f
        CLRB                            ; 9342 5f
        STA    <<-$10,X                 ; 9343 a710
        STD    <<5,X                    ; 9345 ed05
loc_9347
        RTS                             ; 9347 39
shot_corridor_end
        LDA    <<-$0A,X                 ; 9348 a616
        CMPA   <<-$0E,X                 ; 934A a112  먼 벽에서의 목표 높이
        BHI    loc_9347                 ; 934C 22f9
        LDA    #$C0                     ; 934E 86c0  착탄, 맞힐 수 있음
        STA    <<-$10,X                 ; 9350 a710
        LDD    #$03FF                   ; 9352 cc03ff  3프레임, 착탄 단계 -1
        STD    <<-$0E,X                 ; 9355 ed12
        LDA    #$08                     ; 9357 8608  착탄 자국
        STA    <<7,X                    ; 9359 a707
        LDB    #$14                     ; 935B c614  소리: 탄이 뒷벽에 맞음
        JSR    sound_request            ; 935D bd89a3
        RTS                             ; 9360 39

* 파이어 탄: b6:61C2 가 중심을 옮기고 원 위의 위치를 설정한다.
shot_fire_circle
        LDA    #$06                     ; 9361 8606
        STA    IO_BANKSWITCH            ; 9363 b77000
        JSR    shot_spiral_move         ; 9366 bd61c2
        JMP    shot_hit_centre          ; 9369 7e9309

* 탄의 착탄, 단계 -$0D: -1 통로 벽에서 대기, 0-1 도탄, 2 또는 4 섬광 시작, 3 섬광 진행.
shot_impact
        LDA    <<-$0D,X                 ; 936C a613
        LSLA                            ; 936E 48
        LDU    #shot_impact_table       ; 936F ce9376
        JMP    [A,U]                    ; 9372 6ed6
        FDB    shot_impact_wall         ; 9374  단계 폭 -1
shot_impact_table
        FDB    shot_ricochet_start      ; 9376
        FDB    shot_ricochet            ; 9378
        FDB    shot_flash_start         ; 937A
        FDB    shot_flash               ; 937C
        FDB    shot_flash_corridor      ; 937E

shot_impact_wall
        DEC    <<-$0E,X                 ; 9380 6a12
        BNE    loc_939A                 ; 9382 2616  3프레임
        LDA    #$80                     ; 9384 8680  더는 맞힐 수 없음
        STA    <<-$10,X                 ; 9386 a710
        LDA    #$04                     ; 9388 8604  단계 4
        STA    <<-$0D,X                 ; 938A a713
        LDA    <<-$0C,X                 ; 938C a614
        ADDA   #$04                     ; 938E 8b04  자국을 섬광의 중간으로 옮긴다
        STA    <<-$0C,X                 ; 9390 a714
        LDA    <<-$0A,X                 ; 9392 a616
        SUBA   #$02                     ; 9394 8002
        STA    <<-$0A,X                 ; 9396 a716
        BRA    shot_flash_corridor      ; 9398 205e
loc_939A
        RTS                             ; 939A 39

* 프레임 카운터로 정한 두 방향 중 하나로 3프레임 동안 튄다.
shot_ricochet_start
        INC    <<-$0D,X                 ; 939B 6c13
        LDA    #$03                     ; 939D 8603
        STA    <<-$0E,X                 ; 939F a712
        LDA    <frame_count             ; 93A1 9618
        ANDA   #$01                     ; 93A3 8401
        BEQ    loc_93B2                 ; 93A5 270b
        LDD    #$0300                   ; 93A7 cc0300  옆으로 3, 위로 2
        STD    <<-2,X                   ; 93AA ed1e
        LDD    #$FE00                   ; 93AC ccfe00
        STD    ,X                       ; 93AF ed84
        RTS                             ; 93B1 39
loc_93B2
        LDD    #$0100                   ; 93B2 cc0100  옆으로 1, 위로 3
        STD    <<-2,X                   ; 93B5 ed1e
        LDD    #$FD00                   ; 93B7 ccfd00
        STD    ,X                       ; 93BA ed84  위로 3
        RTS                             ; 93BC 39

shot_ricochet
        LDD    <<-$0C,X                 ; 93BD ec14
        ADDD   <<-2,X                   ; 93BF e31e  속도를 더한다
        STD    <<-$0C,X                 ; 93C1 ed14
        LDD    <<-$0A,X                 ; 93C3 ec16
        ADDD   ,X                       ; 93C5 e384
        STD    <<-$0A,X                 ; 93C7 ed16
        BSR    shot_scroll              ; 93C9 8d13  스크롤을 따라간다
        DEC    <<-$0E,X                 ; 93CB 6a12
        BNE    loc_93D1                 ; 93CD 2602
        INC    <<-$0D,X                 ; 93CF 6c13  단계 2
loc_93D1
        RTS                             ; 93D1 39

* 섬광 시작, 32 프레임.
shot_flash_start
        INC    <<-$0D,X                 ; 93D2 6c13
        LDA    #$20                     ; 93D4 8620
        STA    <<-$0E,X                 ; 93D6 a712
        LDU    #pshot_flash_script      ; 93D8 ce7180  섬광 애니메이션
        JSR    script_set               ; 93DB bdbe31

shot_scroll
        LDA    <<-$0C,X                 ; 93DE a614
        SUBA   <scroll_dy               ; 93E0 90b9  두 축 모두 스크롤을 따라간다
        STA    <<-$0C,X                 ; 93E2 a714
        LDA    <<-$0A,X                 ; 93E4 a616
        SUBA   <scroll_dx               ; 93E6 90b8
        STA    <<-$0A,X                 ; 93E8 a716
        JMP    shot_limits              ; 93EA 7e9328

shot_flash
        DEC    <<-$0E,X                 ; 93ED 6a12
        LBEQ   shot_remove              ; 93EF 1027ff4e  시간 끝: 기록을 비운다
        JSR    obj_animate              ; 93F3 bdbe39
        BRA    shot_scroll              ; 93F6 20e6

* 단계 2와 같지만 단계 4로 온다: 단계 3으로 복귀.
shot_flash_corridor
        LDU    #pshot_flash_script      ; 93F8 ce7180  섬광 애니메이션
        JSR    script_set               ; 93FB bdbe31
        LDA    #$20                     ; 93FE 8620
        STA    <<-$0E,X                 ; 9400 a712
        DEC    <<-$0D,X                 ; 9402 6a13
        RTS                             ; 9404 39

* 배리어(무기의 b7): 플레이어 둘레를 도는 물체, b6:6220.
player_barrier
        LDA    #$06                     ; 9405 8606
        STA    IO_BANKSWITCH            ; 9407 b77000
        JMP    orbit_update             ; 940A 7e6220

* 배리어 물체 셋을 만든다, b6:6248. 입력: Y = X+$60.
player_barrier_start
        LDA    #$06                     ; 940D 8606
        STA    IO_BANKSWITCH            ; 940F b77000
        JMP    orbit_start              ; 9412 7e6248

* 스테이지 유형의 경계 안에서 속도를 더하고, 스크롤을 민 뒤(b6:632E), 바닥을 검사한다.
player_move
        LDA    #$06                     ; 9415 8606
        STA    IO_BANKSWITCH            ; 9417 b77000
        JSR    plr_move                 ; 941A bd632e
        JMP    player_after_move        ; 941D 7e8ee8

* 시작 뒤의 무적 시간, b6:6486.
player_blink
        LDA    #$06                     ; 9420 8606
        STA    IO_BANKSWITCH            ; 9422 b77000
        JMP    plr_blink                ; 9425 7e6486

* 상태 -1: 죽는 중, 단계 -$0E.
player_st_dying
        LDU    #player_dying_table      ; 9428 ce9430
        LDA    <<-$0E,X                 ; 942B a612
        LSLA                            ; 942D 48
        JMP    [A,U]                    ; 942E 6ed6

* 인덱스: 단계 -$0E: 0 시작, 1 날아감, 2 누움, 3 다음 목숨, 4 그림 밖에서 대기.
player_dying_table
        FDB    dying_start              ; 9430
        FDB    dying_fly                ; 9432
        FDB    dying_lie                ; 9434
        FDB    dying_next_life          ; 9436
        FDB    dying_wait               ; 9438

dying_start
        INC    <<-$0E,X                 ; 943A 6c12
        LDB    #$39                     ; 943C c639  소리: 플레이어 피격
        JSR    sound_request            ; 943E bd89a3
        LDD    #$FD40                   ; 9441 ccfd40  위로 튕겨 오름, 프레임당 2.75 픽셀
        STD    ,X                       ; 9444 ed84
        LDA    <stage_type              ; 9446 96d4
        BEQ    loc_945D                 ; 9448 2713  보스 방 또는 통로: 곧장 아래로
        CMPA   #$05                     ; 944A 8105
        BEQ    loc_945D                 ; 944C 270f
        CLRA                            ; 944E 4f
        LDB    <<-3,X                   ; 944F e61d
        BPL    loc_9454                 ; 9451 2a01  뒤로 날아감, 프레임당 반 픽셀
        DECA                            ; 9453 4a
loc_9454
        LDB    #$80                     ; 9454 c680
        STD    <<-2,X                   ; 9456 ed1e
        LDU    #player_dying_side       ; 9458 ce63c0  옆에서 본 죽는 애니메이션
        BRA    loc_9464                 ; 945B 2007
loc_945D
        CLRA                            ; 945D 4f
        CLRB                            ; 945E 5f
        STD    <<-2,X                   ; 945F ed1e
        LDU    #player_dying_back       ; 9461 ce6622  뒤에서 본 죽는 애니메이션
loc_9464
        JSR    script_set_body          ; 9464 bdbe1e
        LDA    <<-7,X                   ; 9467 a619
        ANDA   #$0F                     ; 9469 840f
        ORA    #$50                     ; 946B 8a50  몸의 모든 부분에 색 세트 5
        STA    <<-7,X                   ; 946D a719
        STA    <$11,X                   ; 946F a78811
        STA    <$29,X                   ; 9472 a78829
        STA    <$41,X                   ; 9475 a78841
        LDU    #weapon_store            ; 9478 ce5b00
        LDA    <<-$0D,X                 ; 947B a613  플레이어 1(둘째 플레이어)
        BEQ    loc_9481                 ; 947D 2702
        LEAU   <<2,U                    ; 947F 3342
loc_9481
        CLR    ,U                       ; 9481 6fc4  무기와 배리어를 잃는다
        CLR    <<1,U                    ; 9483 6f41
        LDA    <<-$0D,X                 ; 9485 a613
        INCA                            ; 9487 4c  플레이어 번호 + 1, $BE90 에서 난이도를 낮춘다
        STA    player_died              ; 9488 b73b0c
        LDA    <stage_time              ; 948B 9619
        CMPA   #$2D                     ; 948D 812d  스테이지 시간이 $2D 이상($3E 중): $29 로 되돌려 다음 목숨에 시간을 준다
        BCS    loc_9495                 ; 948F 2504
        LDB    #$29                     ; 9491 c629  다음 목숨에 다시 시간을 준다
        STB    <stage_time              ; 9493 d719
loc_9495
        RTS                             ; 9495 39

dying_fly
        JSR    obj_animate              ; 9496 bdbe39
        LDD    ,X                       ; 9499 ec84  중력, 프레임당 1/8픽셀
        ADDD   #$0020                   ; 949B c30020
        CMPA   #$08                     ; 949E 8108  한계는 프레임당 8픽셀
        BEQ    loc_94A4                 ; 94A0 2702
        STD    ,X                       ; 94A2 ed84
loc_94A4
        LDA    <stage_type              ; 94A4 96d4
        LBEQ   loc_954C                 ; 94A6 102700a2  보스 방
        CMPA   #$05                     ; 94AA 8105
        LBEQ   loc_954C                 ; 94AC 1027009c  통로
        LDD    <<-$0A,X                 ; 94B0 ec16
        SUBA   <scroll_dx               ; 94B2 90b8
        CMPA   #$EF                     ; 94B4 81ef  그림 아래: 거기서 대기(단계 4)
        BHI    loc_94FC                 ; 94B6 2244
        ADDD   ,X                       ; 94B8 e384
        STD    <<-$0A,X                 ; 94BA ed16
        LDD    <<-$0C,X                 ; 94BC ec14
        ADDD   <<-2,X                   ; 94BE e31e
        SUBA   <scroll_dy               ; 94C0 90b9
        CMPA   #$E0                     ; 94C2 81e0  좌우 경계
        BLS    loc_94CA                 ; 94C4 2304
        LDA    #$E0                     ; 94C6 86e0
        BRA    loc_94D0                 ; 94C8 2006
loc_94CA
        CMPA   #$08                     ; 94CA 8108
        BHI    loc_94D0                 ; 94CC 2202
        LDA    #$08                     ; 94CE 8608
loc_94D0
        STD    <<-$0C,X                 ; 94D0 ed14
        LDA    <<-$0C,X                 ; 94D2 a614
        ADDA   #$10                     ; 94D4 8b10  몸의 중간
        LDB    <<-$0A,X                 ; 94D6 e616
        ADDB   #$20                     ; 94D8 cb20  발
        STD    <tmp54                   ; 94DA dd54
        JSR    map_type_at              ; 94DC bdc5a5
        BNE    loc_94E6                 ; 94DF 2605  맵 코드, 아니면 물체
        LDD    <tmp54                   ; 94E1 dc54
        JSR    platform_find            ; 94E3 bdcf90
loc_94E6
        LSLA                            ; 94E6 48  코드 x 2
        LDU    #dying_floor_table       ; 94E7 ce94ec
        JMP    [A,U]                    ; 94EA 6ed6

* 인덱스: 발 위치의 맵 코드, $8F23 과 같다.
dying_floor_table
        FDB    dying_nop                ; 94EC
        FDB    dying_floor              ; 94EE
        FDB    dying_water              ; 94F0
        FDB    dying_wall               ; 94F2
        FDB    dying_floor              ; 94F4
        FDB    dying_nop                ; 94F6
        FDB    dying_floor              ; 94F8
        FDB    dying_nop                ; 94FA
loc_94FC
        CLRA                            ; 94FC 4f  몸의 나머지 부분을 숨긴다
        STA    <$38,X                   ; 94FD a78838
        STA    <$50,X                   ; 9500 a78850
        STA    <$68,X                   ; 9503 a78868
        STA    >$80,X                   ; 9506 a7890080
        INC    <<-$0E,X                 ; 950A 6c12  단계 3, 아래의 +1로 4가 된다
        INC    <<-$0E,X                 ; 950C 6c12
        BRA    loc_953C                 ; 950E 202c

dying_wall
        CLR    <<-2,X                   ; 9510 6f1e  벽에서 멈춘다
        CLR    <<-1,X                   ; 9512 6f1f

dying_nop
        RTS                             ; 9514 39

dying_floor
        LDA    ,X                       ; 9515 a684
        BMI    dying_nop                ; 9517 2bfb  아직 올라가는 중
loc_9519
        LDB    #$36                     ; 9519 c636  소리: 몸이 쓰러짐
        JSR    sound_request            ; 951B bd89a3
        BRA    loc_953C                 ; 951E 201c

dying_water
        LDB    #$37                     ; 9520 c637  소리: 물
        JSR    sound_request            ; 9522 bd89a3
        LDU    #player_dying_water      ; 9525 ce63fe  가라앉는 애니메이션
        JSR    script_set_body          ; 9528 bdbe1e
        LDA    <<-7,X                   ; 952B a619
        ANDA   #$0F                     ; 952D 840f  색 세트 5
        ORA    #$50                     ; 952F 8a50
        STA    <<-7,X                   ; 9531 a719
        STA    <$11,X                   ; 9533 a78811
        STA    <$29,X                   ; 9536 a78829
        STA    <$41,X                   ; 9539 a78841
loc_953C
        LDA    #$40                     ; 953C 8640  64프레임
        STA    <$1E,X                   ; 953E a7881e
        LDA    boss_dead                ; 9541 b63b2d
        BEQ    loc_9549                 ; 9544 2703  스테이지 끝에서는 그 절반
        LSR    <$1E,X                   ; 9546 64881e  보스를 이미 이겼으면 시간의 절반
loc_9549
        INC    <<-$0E,X                 ; 9549 6c12
        RTS                             ; 954B 39
loc_954C
        LDD    <<-$0A,X                 ; 954C ec16  수직 낙하
        ADDD   ,X                       ; 954E e384
        CMPA   #$C8                     ; 9550 81c8  방의 바닥
        BHI    loc_9519                 ; 9552 22c5
        STD    <<-$0A,X                 ; 9554 ed16
        RTS                             ; 9556 39

* 타이머가 끝날 때까지 바닥에 누워 스크롤과 움직이는 바닥을 따라간다.
dying_lie
        DEC    <$1E,X                   ; 9557 6a881e
        BNE    loc_956D                 ; 955A 2611
        CLRA                            ; 955C 4f
        STA    <$38,X                   ; 955D a78838  몸의 나머지 부분을 숨긴다
        STA    <$50,X                   ; 9560 a78850
        STA    <$68,X                   ; 9563 a78868
        STA    >$80,X                   ; 9566 a7890080
        INC    <<-$0E,X                 ; 956A 6c12  단계 3
        RTS                             ; 956C 39
loc_956D
        JSR    obj_animate              ; 956D bdbe39
        LDA    <<-$0C,X                 ; 9570 a614
        ADDA   #$10                     ; 9572 8b10  몸의 중간
        LDB    <<-$0A,X                 ; 9574 e616
        ADDB   #$20                     ; 9576 cb20  발
        JSR    platform_find            ; 9578 bdcf90
        CMPA   #$04                     ; 957B 8104
        BEQ    loc_9592                 ; 957D 2713  움직이는 바닥 위
        LDA    <<-$0C,X                 ; 957F a614
        SUBA   <scroll_dy               ; 9581 90b9  스크롤을 따라간다
        CMPA   #$E0                     ; 9583 81e0  왼쪽 경계
        BLS    loc_9589                 ; 9585 2302
        LDA    #$E0                     ; 9587 86e0
loc_9589
        STA    <<-$0C,X                 ; 9589 a714
        LDA    <<-$0A,X                 ; 958B a616
        SUBA   <scroll_dx               ; 958D 90b8
        STA    <<-$0A,X                 ; 958F a716
        RTS                             ; 9591 39
loc_9592
        LDD    <<-$0C,X                 ; 9592 ec14
        ADDD   <tmpa6                   ; 9594 d3a6  바닥의 속도에서 스크롤을 뺀 값
        SUBA   <scroll_dy               ; 9596 90b9
        STD    <<-$0C,X                 ; 9598 ed14
        LDD    <<-$0A,X                 ; 959A ec16
        ADDD   <tmpa4                   ; 959C d3a4
        SUBA   <scroll_dx               ; 959E 90b8
        STD    <<-$0A,X                 ; 95A0 ed16
        RTS                             ; 95A2 39

* 목숨 하나를 뺀다. 남은 것이 없으면: 플레이어가 게임에서 빠지고, 다른 쪽도 없으면 게임 오버.
dying_next_life
        LDA    room_time_up             ; 95A3 b63b1e
        BEQ    loc_95AB                 ; 95A6 2703  통로 시간이 끝났었다
        JSR    base_timer_start         ; 95A8 bdcbb1  초읽기를 다시 시작
loc_95AB
        LDB    <<-$0D,X                 ; 95AB e613
        LSLB                            ; 95AD 58
        LDU    #lives_ptrs              ; 95AE ce960e
        LDU    B,U                      ; 95B1 eec5
        LDA    #$99                     ; 95B3 8699  BCD: 1을 뺀다
        ADDA   ,U                       ; 95B5 abc4
        DAA                             ; 95B7 19
        STA    ,U                       ; 95B8 a7c4
        BNE    loc_95E5                 ; 95BA 2629  목숨이 남음
        LDU    #lives_other_ptrs        ; 95BC ce9610
        LDU    B,U                      ; 95BF eec5
        LDA    ,U                       ; 95C1 a6c4
        BNE    loc_95CE                 ; 95C3 2609  다른 플레이어에게 아직 목숨이 있다
        INCA                            ; 95C5 4c  게임 오버
        STA    <all_players_out         ; 95C6 9794
        CLR    <players_active          ; 95C8 0f15
        CLR    <continue_request        ; 95CA 0f9f  진행 중인 게임에서 컨티뉴할 수 있는 사람이 없다
        BRA    loc_95D6                 ; 95CC 2008
loc_95CE
        LDA    <<-$0D,X                 ; 95CE a613
        INCA                            ; 95D0 4c
        COMA                            ; 95D1 43  이 플레이어를 뺀 마스크
        ANDA   <players_active          ; 95D2 9415
        STA    <players_active          ; 95D4 9715
loc_95D6
        PSHS   X                        ; 95D6 3410
        LDD    #$005F                   ; 95D8 cc005f  기록의 $5F 바이트를 지운다
        LEAX   <<-$10,X                 ; 95DB 3010
loc_95DD
        STA    ,X+                      ; 95DD a780
        DECB                            ; 95DF 5a
        BNE    loc_95DD                 ; 95E0 26fb  상태도 지우므로 기록이 비게 된다
        PULS   X                        ; 95E2 3510
        RTS                             ; 95E4 39
loc_95E5
        PSHS   X                        ; 95E5 3410
        BSR    player_lives_draw        ; 95E7 8d0f  새 숫자를 표시
        PULS   X                        ; 95E9 3510
        LDB    <<-$0D,X                 ; 95EB e613
        INCB                            ; 95ED 5c  b0 플레이어 1, b1 플레이어 2
        STB    <join_request            ; 95EE d716
        PSHS   X                        ; 95F0 3410
        JSR    join_players             ; 95F2 bd8856  시작 위치에 새 기록
        PULS   X                        ; 95F5 3510
        RTS                             ; 95F7 39

* 글자 열에 목숨 수(빼기 1)를 출력한다.
player_lives_draw
        LDA    <<-$0D,X                 ; 95F8 a613
        LDX    #K1_TILE_B+$A4           ; 95FA 8e2ca4  플레이어 2
        LDB    <p2_lives                ; 95FD d68d
        TSTA                            ; 95FF 4d
        BNE    loc_9607                 ; 9600 2605
        LDX    #K1_TILE_B+$304          ; 9602 8e2f04  플레이어 1
        LDB    <p1_lives                ; 9605 d681
loc_9607
        CLRA                            ; 9607 4f
        STA    IO_BANKSWITCH            ; 9608 b77000
        JMP    lives_draw_one           ; 960B 7e6e75

* 플레이어 0 / 1의 목숨 카운터; 플레이어 1의 항목은 다음 표의 첫 워드이다.
lives_ptrs
        FDB    p1_lives                 ; 960E

* 플레이어 0 / 1에 대한 상대 플레이어의 목숨 카운터.
lives_other_ptrs
        FDB    p2_lives                 ; 9610
        FDB    p1_lives                 ; 9612

* 그림 밖으로 떨어짐: 기다린 뒤 단계 3.
dying_wait
        DEC    <$1E,X                   ; 9614 6a881e
        BNE    loc_961B                 ; 9617 2602
        DEC    <<-$0E,X                 ; 9619 6a12  단계 3
loc_961B
        RTS                             ; 961B 39

* 상태 -1, 단계 0으로 설정한다; 더는 아무것도 맞지 않게 상태 바이트의 b6을 끈다.
player_kill
        LDA    #$81                     ; 961C 8681
        STA    <<-$10,X                 ; 961E a710
        LDD    #$FF00                   ; 9620 ccff00  상태 $FF, 단계 0
        STD    <<-$0F,X                 ; 9623 ed11
        RTS                             ; 9625 39
