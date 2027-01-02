* headbutt.asm - $91BD 부터

* ---- headbutt_enemies: 박치기가 쫓아오는 상대에게 맞았는지 검사한다
* X = 주인공(obj0_ix). 주인공 상태 4의 첫 프레임에 한 번 불린다($918B).
* 방에 따라 검사할 상대 수가 다르다: 방 0-3은 2명, 방 4, 5는 4명, 방 6은 3명.
* tmp_50/51 = 점수를 띄울 좌표, tmp_52 = 점수 종류(0 = 맞은 상대 없음), tmp_53 = 맞은 수.
* 한 번에 여러 명을 맞히면 점수가 커진다. 점수는 마지막에 한 번만 띄운다.
headbutt_enemies
        LDD    #$0000                   ; 91BD cc0000   점수 좌표와 맞은 수를 비운다
        STD    <tmp_50                  ; 91C0 dd50     점수 좌표
        STD    <tmp_52                  ; 91C2 dd52     종류와 맞은 수
        LDA    <<-3,X                   ; 91C4 a61d     바라보는 방향(0 오른쪽, 1 아래, 2 왼쪽, 3 위)
        LDU    #butt_dir_tbl            ; 91C6 cedc0c
        LSLA                            ; 91C9 48       방향별 판정 루틴을 고른다
        LDY    A,U                      ; 91CA 10aec6   판정 루틴 주소
        LDB    #$04                     ; 91CD c604     기본은 상대 4명
        LDA    <stage                   ; 91CF 9671     방 번호를 본다
        CMPA   #$06                     ; 91D1 8106     방 6만 3명
        BNE    headbutt_count           ; 91D3 2601     방 6이 아니면 그대로
        DECB                            ; 91D5 5a
headbutt_count
        CMPA   #$04                     ; 91D6 8104     방 0-3이면
        BCC    headbutt_next            ; 91D8 2402     방 4 이상은 그대로
        LDB    #$02                     ; 91DA c602     상대는 2명뿐
headbutt_next
        LDA    <stage                   ; 91DC 9671     목록을 고르기 위해 방 번호를 다시 본다
        CMPA   #$06                     ; 91DE 8106     방 6은 상대가 들어 있는 객체가 다르다
        BEQ    headbutt_room6           ; 91E0 2705
        LDU    #butt_targets            ; 91E2 cedc14   방 0-5의 상대 목록
        BRA    headbutt_test            ; 91E5 2003
headbutt_room6
        LDU    #butt_targets6           ; 91E7 cedc1c   방 6의 상대 목록
headbutt_test
        TFR    B,A                      ; 91EA 1f98     목록의 뒤에서 앞으로 검사
        DECA                            ; 91EC 4a       번호는 1부터이므로 0부터로 바꾼다
        LSLA                            ; 91ED 48
        LDU    A,U                      ; 91EE eec6     U = 상대 객체 + $10
        LDA    <<-$0F,U                 ; 91F0 a651     이미 기절한 상대(상태 $0A)는 건너뛴다
        CMPA   #$0A                     ; 91F2 810a
        BEQ    headbutt_skip            ; 91F4 2706
        PSHS   Y,X,B                    ; 91F6 3434     판정 루틴이 레지스터를 바꾸므로 보관
        JSR    ,Y                       ; 91F8 ada4     방향별 판정. 맞으면 상대를 기절시키고 점수 종류를 정한다
        PULS   B,X,Y                    ; 91FA 3534
headbutt_skip
        DECB                            ; 91FC 5a       다음 상대
        BNE    headbutt_next            ; 91FD 26dd     모두 검사할 때까지
        LDA    <tmp_52                  ; 91FF 9652     한 명이라도 맞았으면
        BEQ    headbutt_done            ; 9201 2705     아무도 맞지 않았다
        LDU    <tmp_50                  ; 9203 de50     마지막으로 정해진 좌표에
        JSR    award_points             ; 9205 bd96d8   점수를 띄우고 더한다
headbutt_done
        RTS                             ; 9208 39

* ---- butt_right: 오른쪽 박치기 판정 (X = 주인공, U = 상대)
* 상대가 0-$14 픽셀 오른쪽이고, 몸 높이와 머리 높이의 차이가 모두 8픽셀 이내면 맞는다.
* 네 판정 모두 두 번째 스프라이트(+$2E = 머리)의 Y도 비교한다.
butt_right
        LDA    <<-$0C,U                 ; 9209 a654     상대 X - 주인공 X
        SUBA   <<-$0C,X                 ; 920B a014     상대와의 가로 거리
        CMPA   #$14                     ; 920D 8114     왼쪽에 있으면 음수라 여기서 걸러진다
        BHI    headbutt_done            ; 920F 22f7     너무 멀거나 반대쪽
        LDA    <<-$0A,X                 ; 9211 a616     높이 차이 -8..+8
        SUBA   <<-$0A,U                 ; 9213 a056     높이 차이
        ADDA   #$08                     ; 9215 8b08
        CMPA   #$10                     ; 9217 8110     8픽셀을 벗어나면 빗나감
        BHI    headbutt_done            ; 9219 22ed
        LDA    <$1E,X                   ; 921B a6881e   박치기 자세의 머리 높이와 상대 머리 높이도 비교
        SUBA   <$1E,U                   ; 921E a0c81e   머리 높이 차이
        ADDA   #$08                     ; 9221 8b08
        CMPA   #$10                     ; 9223 8110     역시 8픽셀 이내
        BHI    headbutt_done            ; 9225 22e1
        BRA    butt_hit                 ; 9227 205c     맞음

* ---- butt_down: 아래쪽 박치기 판정
* 상대가 0-$10 픽셀 아래, 좌우 8픽셀 이내면 맞는다.
butt_down
        LDA    <<-$0A,X                 ; 9229 a616     주인공이 상대보다 얼마나 위에 있는가
        SUBA   <<-$0A,U                 ; 922B a056     세로 거리
        CMPA   #$10                     ; 922D 8110     $10 픽셀까지
        BHI    headbutt_done            ; 922F 22d7
        LDA    <<-$0C,X                 ; 9231 a614     좌우 차이 -8..+8
        SUBA   <<-$0C,U                 ; 9233 a054     가로 차이
        ADDA   #$08                     ; 9235 8b08
        CMPA   #$10                     ; 9237 8110
        BHI    headbutt_done            ; 9239 22cd
        LDA    <$1E,X                   ; 923B a6881e   머리끼리의 차이도 $10 이내
        SUBA   <$1E,U                   ; 923E a0c81e   머리의 세로 거리
        CMPA   #$10                     ; 9241 8110
        LBHI   butt_rts                 ; 9243 10220083 빗나감
        BRA    butt_hit                 ; 9247 203c     맞음

* ---- butt_left: 왼쪽 박치기 판정 (butt_right의 좌우 반대)
butt_left
        LDA    <<-$0C,X                 ; 9249 a614     주인공 X - 상대 X
        SUBA   <<-$0C,U                 ; 924B a054     가로 거리
        CMPA   #$14                     ; 924D 8114     $14 픽셀까지
        BHI    butt_rts                 ; 924F 2279
        LDA    <<-$0A,X                 ; 9251 a616     높이 차이 -8..+8
        SUBA   <<-$0A,U                 ; 9253 a056     높이 차이
        ADDA   #$08                     ; 9255 8b08
        CMPA   #$10                     ; 9257 8110
        BHI    butt_rts                 ; 9259 226f
        LDA    <$1E,X                   ; 925B a6881e   머리 높이 차이 -8..+8
        SUBA   <$1E,U                   ; 925E a0c81e   머리 높이 차이
        ADDA   #$08                     ; 9261 8b08
        CMPA   #$10                     ; 9263 8110
        BHI    butt_rts                 ; 9265 2263
        BRA    butt_hit                 ; 9267 201c     맞음

* ---- butt_up: 위쪽 박치기 판정 (butt_down의 상하 반대)
butt_up LDA    <<-$0A,U                 ; 9269 a656     상대가 주인공보다 얼마나 위에 있는가
        SUBA   <<-$0A,X                 ; 926B a016     세로 거리
        CMPA   #$10                     ; 926D 8110
        BHI    butt_rts                 ; 926F 2259
        LDA    <<-$0C,X                 ; 9271 a614     좌우 차이 -8..+8
        SUBA   <<-$0C,U                 ; 9273 a054     가로 차이
        ADDA   #$08                     ; 9275 8b08
        CMPA   #$10                     ; 9277 8110
        BHI    butt_rts                 ; 9279 224f
        LDA    <$1E,U                   ; 927B a6c81e   머리끼리의 차이도 $10 이내
        SUBA   <$1E,X                   ; 927E a0881e   머리의 세로 거리
        CMPA   #$10                     ; 9281 8110
        BHI    butt_rts                 ; 9283 2245

* ---- butt_hit: 맞은 상대를 처리한다 (U = 상대)
* 점수 종류: 첫 상대는 좌우 1(400점), 상하 3(800점). 두 번째는 8(2000점)/9(3000점), 세 번째부터는 7(5000점).
* 끝에 복제 방지 검사가 있다: ROM의 메시지 "KONAMI" 첫 두 글자가 "KO"가 아니면 obj1을 없애 버린다.
butt_hit
        LDA    <$20,U                   ; 9285 a6c820   상대의 머리 타일이 $D7인 캐릭터이고
        CMPA   #$D7                     ; 9288 81d7
        BNE    butt_score               ; 928A 2609     다른 캐릭터다
        LDA    <secret_flags            ; 928C 9691     방 5의 숨은 보너스를 아직 얻지 않았으면
        BITA   #$08                     ; 928E 8508
        BNE    butt_score               ; 9290 2603     이미 얻었다
        INC    tile_d7_hits             ; 9292 7c2bff   맞힌 횟수를 남긴다 (secret_room5가 본다)
butt_score
        LDA    <tmp_53                  ; 9295 9653     이번 박치기에서 이미 맞힌 상대가 있으면 더 높은 점수
        BNE    butt_combo               ; 9297 2632
        LDA    <<-$0C,U                 ; 9299 a654     점수를 띄울 자리: 상대의 머리 위치
        LDB    <<-$0A,U                 ; 929B e656
        ADDB   #$10                     ; 929D cb10     머리 스프라이트는 16픽셀 위
        STD    <tmp_50                  ; 929F dd50
        INC    <tmp_53                  ; 92A1 0c53     맞은 수 = 1
        LDA    #$01                     ; 92A3 8601     좌우 방향이면 종류 1 = 400점
        LDB    <<-3,X                   ; 92A5 e61d     방향
        BITB   #$01                     ; 92A7 c501     비트 0 = 상하 방향
        BEQ    butt_stun                ; 92A9 2702
        LDA    #$03                     ; 92AB 8603     상하 방향이면 종류 3 = 800점
butt_stun
        STA    <tmp_52                  ; 92AD 9752
        LDA    #$04                     ; 92AF 8604     anim_set에 넘길 기절 동작 번호 4
        STA    <knock_anim              ; 92B1 975f
        LDA    <$12,U                   ; 92B3 a6c812   상대 +$22의 비트 1을 세운다. ? 박치기로 기절했다는 표시
        ORA    #$02                     ; 92B6 8a02     비트 1을 더한다
        STA    <$12,U                   ; 92B8 a7c812
        JSR    knock_down               ; 92BB bdca77   상대를 기절 상태로 만든다
        LDD    $D301                    ; 92BE fcd301   복제 방지: 메시지 "KONAMI"의 첫 두 글자
        CMPD   #$4B4F                   ; 92C1 10834b4f "KO"인가
        BEQ    butt_rts                 ; 92C5 2703     정상이면 그대로
        CLR    obj1_on                  ; 92C7 7f2c38   고쳐졌으면 obj1(쫓아오는 상대)이 사라진다
butt_rts
        RTS                             ; 92CA 39
butt_combo
        CMPA   #$02                     ; 92CB 8102     이미 두 명을 맞혔으면
        BNE    butt_second              ; 92CD 2604
        LDA    #$07                     ; 92CF 8607     종류 7 = 5000점
        BRA    butt_stun                ; 92D1 20da
butt_second
        LDA    #$08                     ; 92D3 8608     두 번째 상대, 좌우면 종류 8 = 2000점
        LDB    <<-3,X                   ; 92D5 e61d     방향
        BITB   #$01                     ; 92D7 c501
        BEQ    butt_count               ; 92D9 2702
        LDA    #$09                     ; 92DB 8609     상하면 종류 9 = 3000점
butt_count
        INC    <tmp_53                  ; 92DD 0c53     맞은 수 = 2. 세 번째에서는 늘리지 않는다
        BRA    butt_stun                ; 92DF 20cc

* ---- headbutt_room4: 방 4에서 물건을 박치기해 하트를 꺼낸다
* 위쪽을 보고 박치기할 때만. 물건은 첫 회 6개, 다음 회부터 8개(room4_items / room4_items2).
* 물건마다 맞은 횟수($2BF0부터 1바이트씩)를 세어 1번 타일 $48, 2번 $4E, 3번이면 $E7로 바꾸고 드러남 표시를 켠다.
headbutt_room4
        LDA    <<-3,X                   ; 92E1 a61d     위를 보고 있을 때만
        CMPA   #$03                     ; 92E3 8103
        BNE    butt_rts                 ; 92E5 26e3
        LDA    <stage                   ; 92E7 9671     방 4가 아니면 끝
        CMPA   #$04                     ; 92E9 8104     방 4인가
        BNE    room4_rts                ; 92EB 267c
        LDY    #open_timer              ; 92ED 108e2bf0 Y = 물건별 맞은 횟수
        LDU    #heart_objs_4a           ; 92F1 cee230   첫 회 물건 목록
        LDB    #$06                     ; 92F4 c606     6개
        LDA    <loops_done              ; 92F6 9683     첫 회인가
        BEQ    room4_item_loop          ; 92F8 2705
        LDU    #heart_objs_4b           ; 92FA cee23c   두 번째 회부터는
        LDB    #$08                     ; 92FD c608     8개
room4_item_loop
        PSHS   U                        ; 92FF 3440     목록 위치를 보관
        LDU    ,U                       ; 9301 eec4     U = 물건 객체
        LDA    <<8,U                    ; 9303 a648     이미 부서진 물건($E7)은 건너뛴다
        CMPA   #$E7                     ; 9305 81e7
        BEQ    room4_item_next          ; 9307 2757
        LDA    <<4,U                    ; 9309 a644     좌우 차이 -4..+4
        SUBA   <<-$0C,X                 ; 930B a014
        ADDA   #$04                     ; 930D 8b04
        CMPA   #$08                     ; 930F 8108
        BHI    room4_item_next          ; 9311 224d     옆으로 벗어났다
        LDA    <<6,U                    ; 9313 a646     머리 높이와 물건 높이의 차이 -$10..+$10
        SUBA   <$1E,X                   ; 9315 a0881e   머리 높이
        ADDA   #$10                     ; 9318 8b10
        CMPA   #$20                     ; 931A 8120
        BHI    room4_item_next          ; 931C 2242     너무 멀다
        INC    ,Y                       ; 931E 6ca4     맞은 횟수 +1
        LDA    ,Y                       ; 9320 a6a4     이번이 몇 번째인가
        PSHS   B,A                      ; 9322 3406     뒤에서 쓸 남은 개수 B를 지킨다
        CMPA   #$02                     ; 9324 8102     두 번째인가
        BEQ    room4_second_hit         ; 9326 2705
        LDD    #$4870                   ; 9328 cc4870   첫 번째(세 번째도 일단) 모양
        BRA    room4_set_tile           ; 932B 2003
room4_second_hit
        LDD    #$4E70                   ; 932D cc4e70   두 번째 모양
room4_set_tile
        STD    <<8,U                    ; 9330 ed48     타일과 속성을 바꾼다
        PULS   A,B                      ; 9332 3506
        CMPA   #$03                     ; 9334 8103     세 번 맞아야 부서진다
        BCS    room4_item_next          ; 9336 2528
        CLR    ,Y                       ; 9338 6fa4     횟수를 비우고
        PSHS   Y,X                      ; 933A 3430     효과음 루틴이 레지스터를 바꾼다
        PSHS   B                        ; 933C 3404
        JSR    snd_heart_out            ; 933E bdbd64   부서지는 효과음 (사운드 $1A)
        PULS   B                        ; 9341 3504
        LDX    #heart_state             ; 9343 8e2f30   물건별 드러남 표시. heart_pickup 쪽($9EC6)이 이것을 보고 주울 수 있게 한다
        LDA    <loops_done              ; 9346 9683     표시 번호 = 물건 수 - 남은 개수
        BNE    room4_eight              ; 9348 2604
        LDA    #$06                     ; 934A 8606
        BRA    room4_open               ; 934C 2002
room4_eight
        LDA    #$08                     ; 934E 8608     두 번째 회부터는 8개 기준
room4_open
        STB    <tmp_50                  ; 9350 d750     B는 남은 개수(마지막 물건이면 1)
        SUBA   <tmp_50                  ; 9352 9050
        INC    A,X                      ; 9354 6c86     이 물건의 하트가 드러났다
        PULS   X,Y                      ; 9356 3530
        LDA    #$E7                     ; 9358 86e7     부서진 모양
        STA    <<8,U                    ; 935A a748
        LDA    #$30                     ; 935C 8630     속성(색 0)
        STA    <<9,U                    ; 935E a749     새 속성을 쓴다
room4_item_next
        LEAY   <<1,Y                    ; 9360 3121     다음 물건의 횟수
        PULS   U                        ; 9362 3540
        LEAU   <<2,U                    ; 9364 3342     다음 목록 항목
        DECB                            ; 9366 5a       한 개 끝
        BNE    room4_item_loop          ; 9367 2696
room4_rts
        RTS                             ; 9369 39

* ---- headbutt_room5: 방 5의 물건(최대 2개)을 박치기한다
* 오른쪽을 보면 obj7, 왼쪽을 보면 obj8 자리의 물건. 두 번째 물건은 두 번째 회부터 있다.
* 방 4와 같이 세 번 맞으면 부서지고(타일 $D3) heart_open 표시가 켜진다.
headbutt_room5
        LDA    <stage                   ; 936A 9671     방 5만
        CMPA   #$05                     ; 936C 8105     다른 방이면 끝
        BNE    room4_rts                ; 936E 26f9
        LDA    <<-3,X                   ; 9370 a61d     오른쪽을 보고 있는가
        BNE    room5_left               ; 9372 2645     왼쪽 검사로
        LDU    #obj7_ix                 ; 9374 ce2d98   물건 1
        LDA    <<-8,U                   ; 9377 a658     이미 부서졌으면 끝
        CMPA   #$D3                     ; 9379 81d3
        BEQ    room5_rts                ; 937B 277f
        LDA    <<-$0C,U                 ; 937D a654     물건이 0-$10 픽셀 오른쪽
        SUBA   <<-$0C,X                 ; 937F a014     가로 거리
        CMPA   #$10                     ; 9381 8110
        BHI    room5_rts                ; 9383 2277
        LDA    <<-$0A,U                 ; 9385 a656     높이는 0-$18 픽셀 위
        SUBA   <<-$0A,X                 ; 9387 a016     세로 거리
        CMPA   #$18                     ; 9389 8118
        BHI    room5_rts                ; 938B 226f
        INC    open_timer               ; 938D 7c2bf0   맞은 횟수. 방 4의 배열과 같은 자리를 쓴다
        LDA    open_timer               ; 9390 b62bf0   몇 번째인가
        CMPA   #$02                     ; 9393 8102     첫 번째
        BCC    room5_item1_second       ; 9395 2406
        LDB    #$47                     ; 9397 c647     첫 번째 모양 $47
        STB    <<-8,U                   ; 9399 e758
        BRA    room5_rts                ; 939B 205f
room5_item1_second
        LDB    #$4D                     ; 939D c64d     두 번째 모양 $4D
        STB    <<-8,U                   ; 939F e758
        CMPA   #$03                     ; 93A1 8103     세 번째면 부서진다
        BNE    room5_rts                ; 93A3 2657
        LDB    #$D3                     ; 93A5 c6d3     부서진 모양 $D3
        STB    <<-8,U                   ; 93A7 e758
        LDU    #heart_open_6            ; 93A9 ce2f36   드러남 표시: 두 번째 회부터는 6번 칸
        LDA    <loops_done              ; 93AC 9683     첫 회인가
        BNE    room5_item1_open         ; 93AE 2602
        LEAU   <<1,U                    ; 93B0 3341     첫 회는 물건이 하나뿐이라 7번 칸을 쓴다
room5_item1_open
        INC    ,U                       ; 93B2 6cc4     하트가 드러났다
        CLR    open_timer               ; 93B4 7f2bf0   횟수를 비운다
        BRA    room5_rts                ; 93B7 2043
room5_left
        CMPA   #$02                     ; 93B9 8102     왼쪽을 볼 때
        BNE    room5_rts                ; 93BB 263f     상하 방향이면 끝
        LDA    <loops_done              ; 93BD 9683     첫 회에는 물건 2가 없다
        BEQ    room5_rts                ; 93BF 273b
        LDU    #obj8_on                 ; 93C1 ce2dc0   물건 2는 obj7의 두 번째 스프라이트($2DB4 X, $2DB6 Y, $2DB8 타일)다
        LDA    <<-8,U                   ; 93C4 a658     이미 부서졌으면 끝
        CMPA   #$D3                     ; 93C6 81d3
        BEQ    room5_rts                ; 93C8 2732
        LDA    <<-$0C,X                 ; 93CA a614     물건이 0-$10 픽셀 왼쪽
        SUBA   <<-$0C,U                 ; 93CC a054     가로 거리
        CMPA   #$10                     ; 93CE 8110
        BHI    room5_rts                ; 93D0 222a
        LDA    <<-$0A,U                 ; 93D2 a656     높이는 0-$18 픽셀 위
        SUBA   <<-$0A,X                 ; 93D4 a016     세로 거리
        CMPA   #$18                     ; 93D6 8118
        BHI    room5_rts                ; 93D8 2222
        INC    open_timer2              ; 93DA 7c2bf1   물건 2의 맞은 횟수
        LDA    open_timer2              ; 93DD b62bf1   몇 번째인가
        CMPA   #$02                     ; 93E0 8102
        BCC    room5_item2_second       ; 93E2 2406
        LDB    #$47                     ; 93E4 c647     첫 번째 모양
        STB    <<-8,U                   ; 93E6 e758
        BRA    room5_rts                ; 93E8 2012
room5_item2_second
        LDB    #$4D                     ; 93EA c64d     두 번째 모양
        STB    <<-8,U                   ; 93EC e758
        CMPA   #$03                     ; 93EE 8103     세 번째면
        BNE    room5_rts                ; 93F0 260a
        LDB    #$D3                     ; 93F2 c6d3     부서진 모양으로 바꾸고
        STB    <<-8,U                   ; 93F4 e758
        INC    heart_open_7             ; 93F6 7c2f37   하트가 드러났다
        CLR    open_timer2              ; 93F9 7f2bf1   횟수를 비운다
room5_rts
        RTS                             ; 93FC 39

* ---- secret_room4_near: 방 4의 숨은 보너스 자리 앞에 오면 효과음을 한 번 낸다
* 매 프레임 불린다($C0F3). 자리의 X는 회차마다 다르다(secret_room4_x). 자리를 떠나면 다시 울릴 수 있다.
secret_room4_near
        LDX    #obj0_ix                 ; 93FD 8e2c10   X = 주인공
        LDA    <stage                   ; 9400 9671     방 4만
        CMPA   #$04                     ; 9402 8104
        BNE    secret_near_reset        ; 9404 2629
        LDA    <<-$0A,X                 ; 9406 a616     위쪽 벽 가까이(Y $A5 이상)에 있어야 한다
        CMPA   #$A5                     ; 9408 81a5
        BCS    secret_near_reset        ; 940A 2523
        LDA    <loops_done              ; 940C 9683     회차 0-3에 따라
        ANDA   #$03                     ; 940E 8403     네 가지를 되풀이
        LDU    #secret_room4_x          ; 9410 cedc30   숨은 자리의 X가 바뀐다
        LDA    A,U                      ; 9413 a6c6     자리의 X
        SUBA   <<-$0C,X                 ; 9415 a014     좌우 5픽셀 이내
        ADDA   #$05                     ; 9417 8b05
        CMPA   #$0A                     ; 9419 810a
        BHI    secret_near_reset        ; 941B 2212
        LDA    <secret_flags            ; 941D 9691     이미 얻었으면 울리지 않는다
        BITA   #$20                     ; 941F 8520
        BNE    secret_near_reset        ; 9421 260c
        LDA    secret_near              ; 9423 b62bfa   이미 울렸으면 떠날 때까지 조용히
        BNE    secret_near_rts          ; 9426 2606
        INC    secret_near              ; 9428 7c2bfa   울렸다고 표시
        JSR    snd_secret_near          ; 942B bdbda0   힌트 효과음 (사운드 $26)
secret_near_rts
        RTS                             ; 942E 39
secret_near_reset
        CLR    secret_near              ; 942F 7f2bfa   자리를 벗어났다
        RTS                             ; 9432 39

* ---- headbutt_secret: 방별 숨은 보너스 검사로 갈라진다 (박치기할 때 한 번)
headbutt_secret
        LDA    <stage                   ; 9433 9671     방 1, 3에는 없다
        CMPA   #$01                     ; 9435 8101     방 1
        BEQ    secret_rts               ; 9437 270a
        CMPA   #$03                     ; 9439 8103     방 3
        BEQ    secret_rts               ; 943B 2706
        LDU    #secret_tbl              ; 943D cedc22   방별 처리 표
        LSLA                            ; 9440 48       2바이트 항목
        JMP    [A,U]                    ; 9441 6ed6
secret_rts
        RTS                             ; 9443 39

* ---- secret_room0: 방 0의 숨은 보너스. obj16을 위로 세 번 박치기하면 나온다
* 맞은 횟수는 주인공 +$18에 센다(방 2, 4도 같다). obj16 앞이 아니면 대신 앉은 학생에게 맞았는지 본다.
secret_room0
        LDA    <<-3,X                   ; 9444 a61d     위를 보고 있을 때만
        CMPA   #$03                     ; 9446 8103
        BNE    secret_rts               ; 9448 26f9
        LDA    <secret_flags            ; 944A 9691     이미 얻었으면 학생 검사로
        BITA   #$04                     ; 944C 8504
        BNE    secret_room0_student     ; 944E 264c
        LDU    #obj16_ix                ; 9450 ce2f90   obj16 = 교탁
        LDA    <<-$0C,U                 ; 9453 a654     좌우 $10 픽셀 이내
        SUBA   <<-$0C,X                 ; 9455 a014
        ADDA   #$10                     ; 9457 8b10
        CMPA   #$20                     ; 9459 8120
        BHI    secret_room0_student     ; 945B 223f
        LDA    <<-$0A,U                 ; 945D a656     0-$20 픽셀 위
        SUBA   <<-$0A,X                 ; 945F a016
        CMPA   #$20                     ; 9461 8120
        BHI    secret_room0_student     ; 9463 2237     멀면 학생 검사로
        INC    <<8,X                    ; 9465 6c08     맞은 횟수 +1
        LDA    <<8,X                    ; 9467 a608     몇 번째 박치기인가
        CMPA   #$03                     ; 9469 8103     세 번째에만 나온다
        BNE    secret_rts               ; 946B 26d6
        CLR    <<8,X                    ; 946D 6f08     횟수를 비운다
        LDA    <<-$0C,U                 ; 946F a654     보너스 물건은 obj16의 가운데 위
        ADDA   #$08                     ; 9471 8b08
        STA    bonus_obj_x              ; 9473 b730bc   보너스 물건의 X
        LDB    <<-$0A,U                 ; 9476 e656     Y는 $10 위
        ADDB   #$10                     ; 9478 cb10
        STB    bonus_obj_y              ; 947A f730be
        ADDB   #$10                     ; 947D cb10     점수는 거기서 다시 $10 위
        TFR    D,U                      ; 947F 1f03     U = 점수 좌표
        LDD    #$4C70                   ; 9481 cc4c70   보너스 물건의 타일 $4C
        STD    bonus_obj_tile           ; 9484 fd30c0
        LDA    #$80                     ; 9487 8680     128프레임 동안 보인다
        STA    bonus_obj_time           ; 9489 b730ca
        INC    bonus_obj_on             ; 948C 7c30b8   보너스 물건을 켠다
        LDA    #$04                     ; 948F 8604     점수 종류 4 = 1000점
        JSR    award_points             ; 9491 bd96d8   점수를 띄운다
        LDA    <secret_flags            ; 9494 9691     다시 나오지 않게 표시
        ORA    #$04                     ; 9496 8a04
        STA    <secret_flags            ; 9498 9791
        BRA    secret_room0_rts         ; 949A 2008
secret_room0_student
        JSR    find_student_narrow      ; 949C bdc8aa   가까운 학생(좌우 8, 위로 $0E 픽셀)을 찾는다
        BCC    secret_room0_rts         ; 949F 2403     없으면 끝
        CLR    <$23,U                   ; 94A1 6fc823   아래에서 박치기하면 기다리지 않고 그 학생을 다시 밀 수 있다
secret_room0_rts
        RTS                             ; 94A4 39

* ---- secret_room1: 방 1에는 숨은 보너스가 없다
secret_room1
        RTS                             ; 94A5 39

* ---- secret_room2: 방 2의 숨은 보너스. X $A8 근처 위쪽 벽을 세 번 박치기하면 나온다
secret_room2
        LDA    <<-3,X                   ; 94A6 a61d     위를 보고 있을 때만
        CMPA   #$03                     ; 94A8 8103
        BNE    secret_room2_rts         ; 94AA 2649
        LDA    <secret_flags            ; 94AC 9691     이미 얻었으면 끝
        BITA   #$10                     ; 94AE 8510
        BNE    secret_room2_rts         ; 94B0 2643
        LDA    #$A8                     ; 94B2 86a8     X가 $A0-$B0
        SUBA   <<-$0C,X                 ; 94B4 a014     주인공과의 차이
        ADDA   #$08                     ; 94B6 8b08
        CMPA   #$10                     ; 94B8 8110
        BHI    secret_room2_rts         ; 94BA 2239
        LDA    #$A0                     ; 94BC 86a0     Y가 $A0보다 커야 한다(위쪽 벽)
        SUBA   <<-$0A,X                 ; 94BE a016
        BCC    secret_room2_rts         ; 94C0 2433
        INC    <<8,X                    ; 94C2 6c08     세 번째 박치기에서만
        LDA    <<8,X                    ; 94C4 a608     몇 번째 박치기인가
        CMPA   #$03                     ; 94C6 8103
        BNE    secret_room2_rts         ; 94C8 262b
        CLR    <<8,X                    ; 94CA 6f08     횟수를 비운다
        LDU    #bonus_obj_ix            ; 94CC ce30c8   보너스 물건을 쓴다
        LDD    #$4470                   ; 94CF cc4470   타일 $44
        STD    <<-8,U                   ; 94D2 ed58     보너스 물건의 모양
        LDA    <<-$0C,X                 ; 94D4 a614     주인공 머리 위에 나타난다
        STA    <<-$0C,U                 ; 94D6 a754
        LDB    <<-$0A,X                 ; 94D8 e616     $14 픽셀 위
        ADDB   #$14                     ; 94DA cb14
        STB    <<-$0A,U                 ; 94DC e756
        ADDB   #$10                     ; 94DE cb10     점수는 $10 더 위
        TFR    D,U                      ; 94E0 1f03     U = 점수 좌표
        LDA    #$04                     ; 94E2 8604     점수 종류 4 = 1000점
        JSR    award_points             ; 94E4 bd96d8   점수를 띄운다
        INC    bonus_obj_on             ; 94E7 7c30b8   보너스 물건을 켠다
        LDA    #$80                     ; 94EA 8680     128프레임 동안 보인다
        STA    bonus_obj_time           ; 94EC b730ca
        LDA    <secret_flags            ; 94EF 9691     다시 나오지 않게 표시
        ORA    #$10                     ; 94F1 8a10
        STA    <secret_flags            ; 94F3 9791
secret_room2_rts
        RTS                             ; 94F5 39

* ---- secret_room3: 방 3에는 숨은 보너스가 없다
secret_room3
        RTS                             ; 94F6 39

* ---- secret_room4: 방 4의 숨은 보너스. secret_room4_x 자리의 위쪽 벽을 세 번 박치기하면 나온다
secret_room4
        LDA    <secret_flags            ; 94F7 9691     이미 얻었으면 끝
        BITA   #$20                     ; 94F9 8520
        BNE    secret_room4_rts         ; 94FB 264e
        LDA    <<-3,X                   ; 94FD a61d     위를 보고 있을 때만
        CMPA   #$03                     ; 94FF 8103
        BNE    secret_room4_rts         ; 9501 2648
        LDA    <<-$0A,X                 ; 9503 a616     위쪽 벽 가까이
        CMPA   #$A5                     ; 9505 81a5
        BCS    secret_room4_rts         ; 9507 2542
        LDA    <loops_done              ; 9509 9683     회차별 자리의 X
        ANDA   #$03                     ; 950B 8403     네 가지를 되풀이
        LDU    #secret_room4_x          ; 950D cedc30
        LDA    A,U                      ; 9510 a6c6
        TFR    A,B                      ; 9512 1f89     A에는 자리의 X를 남긴다
        SUBB   <<-$0C,X                 ; 9514 e014     주인공과의 차이
        ADDB   #$05                     ; 9516 cb05     좌우 5픽셀 이내
        CMPB   #$0A                     ; 9518 c10a
        BHI    secret_room4_rts         ; 951A 222f
        INC    <<8,X                    ; 951C 6c08     세 번째 박치기에서만
        LDB    <<8,X                    ; 951E e608     몇 번째 박치기인가
        CMPB   #$03                     ; 9520 c103
        BNE    secret_room4_rts         ; 9522 2627
        CLR    <<8,X                    ; 9524 6f08     횟수를 비운다
        STA    bonus_obj_x              ; 9526 b730bc   보너스 물건의 위치
        LDB    #$C0                     ; 9529 c6c0     Y는 $C0 고정
        STB    bonus_obj_y              ; 952B f730be
        INC    bonus_obj_on             ; 952E 7c30b8   보너스 물건을 켠다
        ADDB   #$10                     ; 9531 cb10     점수는 $10 위
        TFR    D,U                      ; 9533 1f03     U = 점수 좌표
        LDA    #$04                     ; 9535 8604     점수 종류 4 = 1000점
        JSR    award_points             ; 9537 bd96d8   점수를 띄운다
        LDD    #$4570                   ; 953A cc4570   타일 $45
        STD    bonus_obj_tile           ; 953D fd30c0
        LDA    #$80                     ; 9540 8680     128프레임 동안 보인다
        STA    bonus_obj_time           ; 9542 b730ca
        LDA    <secret_flags            ; 9545 9691     다시 나오지 않게 표시
        ORA    #$20                     ; 9547 8a20
        STA    <secret_flags            ; 9549 9791
secret_room4_rts
        RTS                             ; 954B 39

* ---- secret_room5: 방 5의 숨은 보너스. 머리 타일이 $D7인 상대를 박치기하면 나온다
secret_room5
        LDA    tile_d7_hits             ; 954C b62bff   이번 박치기에서 맞혔는가 (butt_hit이 센다)
        BEQ    secret_room5_rts         ; 954F 2729
        CLR    tile_d7_hits             ; 9551 7f2bff   이번 표시는 다 썼다
        LDA    <secret_flags            ; 9554 9691     다시 나오지 않게 표시
        ORA    #$08                     ; 9556 8a08
        STA    <secret_flags            ; 9558 9791
        LDD    #$80C0                   ; 955A cc80c0   위쪽 가운데 고정 위치 X $80, Y $C0
        STA    bonus_obj_x              ; 955D b730bc
        STB    bonus_obj_y              ; 9560 f730be
        INC    bonus_obj_on             ; 9563 7c30b8   보너스 물건을 켠다
        ADDB   #$10                     ; 9566 cb10     점수는 $10 위
        TFR    D,U                      ; 9568 1f03     U = 점수 좌표
        LDA    #$04                     ; 956A 8604     점수 종류 4 = 1000점
        JSR    award_points             ; 956C bd96d8   점수를 띄운다
        LDD    #$4A70                   ; 956F cc4a70   타일 $4A
        STD    bonus_obj_tile           ; 9572 fd30c0
        LDA    #$80                     ; 9575 8680     128프레임 동안 보인다
        STA    bonus_obj_time           ; 9577 b730ca
secret_room5_rts
        RTS                             ; 957A 39

* ---- secret_room6: 방 6에는 숨은 보너스가 없다
secret_room6
        RTS                             ; 957B 39

* ---- hip_bump: 주인공 상태 8. 옆에 앉은 학생을 엉덩이로 밀어 의자에서 떨어뜨린다 (방 0)
* X = 주인공, B = pad. 첫 프레임($19 카운터 0)에 모든 일을 하고 16프레임 동안 자세를 유지한다.
* 학생(U) 필드: +$15 생김새 종류, +$13 한 번에 밀리는 거리(16비트), +$20 떨어지는 X 한계, +$23 밀려남, +$24 점수를 이미 줌.
* 학생은 밀 때마다 조금씩 움직이고, 한계를 넘으면 의자에서 떨어진다.
* 점수는 책상 줄에 따라 다르고(뒤쪽 = 위쪽 줄이 높다) 학생마다 한 번뿐이다.
hip_bump
        LDA    <<9,X                    ; 957C a609     첫 프레임인가
        LBNE   hip_hold                 ; 957E 1026013a 자세 유지 중
        LDA    #$29                     ; 9582 8629     엉덩이를 내민 아래쪽 타일
        STA    <<-8,X                   ; 9584 a718
        LDA    #$21                     ; 9586 8621     위쪽 타일
        STA    <$20,X                   ; 9588 a78820
        LDU    #$F804                   ; 958B cef804   왼쪽이면 X -8, Y +4
        LDA    #$10                     ; 958E 8610     속성(색 0, 좌우 방향)
        BITB   #$01                     ; 9590 c501     왼쪽 입력인가
        BNE    hip_pose                 ; 9592 2605
        LDU    #$0804                   ; 9594 ce0804   오른쪽이면 X +8, Y +4
        LDA    #$30                     ; 9597 8630
hip_pose
        STU    sec_frames               ; 9599 ff31f9   X, Y 이동량을 한꺼번에 저장
        STA    <<-7,X                   ; 959C a719     두 스프라이트의 속성
        STA    <$21,X                   ; 959E a78821
        LDA    <<-$0C,X                 ; 95A1 a614     학생 쪽으로 8픽셀 다가간다
        ADDA   sec_frames               ; 95A3 bb31f9
        STA    <<-$0C,X                 ; 95A6 a714     두 스프라이트의 X
        STA    <$1C,X                   ; 95A8 a7881c
        JSR    snd_push_student         ; 95AB bdbcf6   엉덩이 미는 효과음 (사운드 4)
        LDA    <stage                   ; 95AE 9671     방 2에는
        CMPA   #$02                     ; 95B0 8102
        LBEQ   hip_check_desk           ; 95B2 102700e2 밀 학생이 없다
        JSR    find_student             ; 95B6 bdc6d6   가까운 학생을 찾아 U로
        LBCC   hip_check_desk           ; 95B9 102400db 없으면 헛동작
        LDA    <$23,U                   ; 95BD a6c823   이미 밀려난 학생이면
        LBNE   hip_check_desk           ; 95C0 102600d4 헛동작
        LDA    <$15,U                   ; 95C4 a6c815   학생의 생김새: 짝수 / 1 / 3
        BITA   #$01                     ; 95C7 8501
        BEQ    hip_type_even            ; 95C9 270e     짝수
        CMPA   #$03                     ; 95CB 8103     종류 3인가
        BEQ    hip_type3                ; 95CD 2705
        LDD    #$8BC8                   ; 95CF cc8bc8   종류 1의 버티는 모양
        BRA    hip_push_pose            ; 95D2 2008
hip_type3
        LDD    #$CFD2                   ; 95D4 cccfd2   종류 3의 버티는 모양
        BRA    hip_push_pose            ; 95D7 2003
hip_type_even
        LDD    #$88C0                   ; 95D9 cc88c0   짝수 종류의 버티는 모양
hip_push_pose
        STA    <<8,U                    ; 95DC a748     아래 타일
        STB    <$30,U                   ; 95DE e7c830   위 타일
        LDA    #$0F                     ; 95E1 860f     15프레임 동안 이 모양을 유지
        STA    <<$0C,U                  ; 95E3 a74c
        LDA    <<9,U                    ; 95E5 a649     색만 남기고
        ANDA   #$0F                     ; 95E7 840f
        STA    <<9,U                    ; 95E9 a749
        LDA    #$70                     ; 95EB 8670     방향 비트를 새로 넣는다
        LDB    <<-3,X                   ; 95ED e61d     오른쪽으로 미는가
        BEQ    hip_push_attr            ; 95EF 2702
        LDA    #$50                     ; 95F1 8650     왼쪽으로 밀 때의 속성
hip_push_attr
        ORA    <<9,U                    ; 95F3 aa49
        STA    <<9,U                    ; 95F5 a749
        STA    <$31,U                   ; 95F7 a7c831   두 스프라이트 모두
        LDA    <<-3,X                   ; 95FA a61d     미는 방향
        BNE    hip_push_left            ; 95FC 2615
        LDD    <<4,U                    ; 95FE ec44     오른쪽으로 민다
        ADDD   <$13,U                   ; 9600 e3c813   학생별 이동 거리만큼
        STD    <<4,U                    ; 9603 ed44
        STD    <$2C,U                   ; 9605 edc82c   두 번째 스프라이트도
        SUBA   #$04                     ; 9608 8004     4픽셀 여유를 두고
        CMPA   <$20,U                   ; 960A a1c820   의자 끝을 넘었는가
        LBCS   hip_check_desk           ; 960D 10250087 아직 버틴다
        BRA    hip_knock_off            ; 9611 2011     떨어졌다
hip_push_left
        LDD    <<4,U                    ; 9613 ec44     왼쪽으로 민다
        SUBD   <$13,U                   ; 9615 a3c813
hip_push_left_set
        STD    <<4,U                    ; 9618 ed44
        STD    <$2C,U                   ; 961A edc82c
        ADDA   #$04                     ; 961D 8b04     4픽셀 여유를 두고
        CMPA   <$20,U                   ; 961F a1c820   의자 왼쪽 끝을 넘었는가
        BHI    hip_check_desk           ; 9622 2274     아직 버틴다
hip_knock_off
        LDA    <<-3,X                   ; 9624 a61d     떨어지는 방향을 기억
        STA    <$1A,U                   ; 9626 a7c81a
        LDD    #student_slide_path      ; 9629 ccda79   떨어지는 움직임 데이터 $DA79 (X, Y 이동량 열)
        STD    <$1B,U                   ; 962C edc81b
        LDA    <$15,U                   ; 962F a6c815   생김새에 따라 떨어진 모양을 고른다
        BITA   #$01                     ; 9632 8501
        BEQ    hip_fall_type_even       ; 9634 270e
        CMPA   #$03                     ; 9636 8103
        BEQ    hip_fall_type3           ; 9638 2705
        LDD    #$9A99                   ; 963A cc9a99   종류 1
        BRA    hip_fall_pose            ; 963D 2008
hip_fall_type3
        LDD    #$D1D0                   ; 963F ccd1d0   종류 3
        BRA    hip_fall_pose            ; 9642 2003
hip_fall_type_even
        LDD    #$9291                   ; 9644 cc9291   짝수 종류
hip_fall_pose
        STA    <<8,U                    ; 9647 a748     아래 타일
        STB    <$30,U                   ; 9649 e7c830   위 타일
        LDA    <<9,U                    ; 964C a649     색만 남기고
        ANDA   #$0F                     ; 964E 840f
        STA    <<9,U                    ; 9650 a749
        LDA    #$70                     ; 9652 8670     왼쪽으로 떨어질 때
        LDB    <<-3,X                   ; 9654 e61d     방향
        BNE    hip_fall_attr            ; 9656 2602
        LDA    #$50                     ; 9658 8650     오른쪽으로 떨어질 때 (버틸 때와 반대쪽을 본다)
hip_fall_attr
        ORA    <<9,U                    ; 965A aa49
        STA    <<9,U                    ; 965C a749
        STA    <$31,U                   ; 965E a7c831   두 스프라이트 모두
        LDA    #$01                     ; 9661 8601     밀려났다. 당분간 다시 밀 수 없다
        STA    <$23,U                   ; 9663 a7c823
        STA    bump_flag                ; 9666 b7309a   ? 용도 미확인
        CLR    <$16,U                   ; 9669 6fc816   앉아 있음 표시를 지운다
        LDA    <visits_room0            ; 966C 968d     방 0에 들어온 횟수
        CMPA   #$02                     ; 966E 8102     두 번째 방문부터는 점수를 주지 않는다
        BCC    hip_fall_sound           ; 9670 2421
        LDA    <$24,U                   ; 9672 a6c824   이 학생으로 이미 점수를 받았으면
        BNE    hip_fall_sound           ; 9675 261c     다시 주지 않는다
        INC    <$24,U                   ; 9677 6cc824   받았다고 표시
        LDA    <<4,U                    ; 967A a644     점수 위치: 학생 머리 위
        LDB    <<6,U                    ; 967C e646
        ADDB   #$20                     ; 967E cb20     32픽셀 위
        TFR    D,U                      ; 9680 1f03
        LDA    #$03                     ; 9682 8603     맨 윗줄은 종류 3 = 800점
        CMPB   #$80                     ; 9684 c180     점수 위치 Y로 줄을 구분
        BHI    hip_award                ; 9686 2208
        LDA    #$02                     ; 9688 8602     가운데 줄은 종류 2 = 600점
        CMPB   #$58                     ; 968A c158
        BHI    hip_award                ; 968C 2202
        LDA    #$01                     ; 968E 8601     아랫줄은 종류 1 = 400점
hip_award
        JSR    award_points             ; 9690 bd96d8
hip_fall_sound
        JSR    snd_knock_away           ; 9693 bdbcfb   떨어지는 효과음 (사운드 5)
        BRA    hip_step_back            ; 9696 2005
hip_check_desk
        JSR    check_furniture          ; 9698 bd99c7   다가간 자리가 책상과 겹치는가
        BCC    hip_raise                ; 969B 2411     겹치지 않으면 그대로
hip_step_back
        LDA    #$08                     ; 969D 8608     왼쪽을 보면 오른쪽으로 8
        LDB    <<-3,X                   ; 969F e61d     방향
        CMPB   #$00                     ; 96A1 c100
        BNE    hip_back_x               ; 96A3 2602
        LDA    #$F8                     ; 96A5 86f8     오른쪽을 보면 왼쪽으로 8: 다가간 만큼 되돌린다
hip_back_x
        ADDA   <<-$0C,X                 ; 96A7 ab14
        STA    <<-$0C,X                 ; 96A9 a714
        STA    <$1C,X                   ; 96AB a7881c   두 번째 스프라이트도
hip_raise
        LDA    <<-$0A,X                 ; 96AE a616
        ADDA   sec_count                ; 96B0 bb31fa   몸을 4픽셀 올린다
        STA    <<-$0A,X                 ; 96B3 a716     새 높이를 쓴다
        ADDA   #$10                     ; 96B5 8b10     두 번째 스프라이트는 16픽셀 위
        STA    <$1E,X                   ; 96B7 a7881e
        BRA    hip_count                ; 96BA 2019
hip_hold
        CMPA   #$10                     ; 96BC 8110     16프레임이 지났는가
        BCS    hip_count                ; 96BE 2515     아직이면 세기만 한다
        LDB    <<-3,X                   ; 96C0 e61d     끝나면 걷는 모양으로
        LDU    #anim_player             ; 96C2 cedd71   걷는 동작 표
        JSR    anim_set                 ; 96C5 bd6679
        CLR    <<-$0F,X                 ; 96C8 6f11     주인공 상태를 0(보통)으로
        LDA    <<-$0A,X                 ; 96CA a616
        SUBA   #$04                     ; 96CC 8004     올렸던 4픽셀을 되돌린다
        STA    <<-$0A,X                 ; 96CE a716     새 높이를 쓴다
        ADDA   #$10                     ; 96D0 8b10     두 번째 스프라이트
        STA    <$1E,X                   ; 96D2 a7881e
hip_count
        INC    <<9,X                    ; 96D5 6c09     자세 유지 프레임 수
        RTS                             ; 96D7 39

* ---- award_points: 점수를 더하고 그 자리에 점수 글자를 128프레임 동안 띄운다
* A = 점수 종류, U = 좌표(상위 X, 하위 Y).
* 종류 0 = 200, 1 = 400, 2 = 600, 3 = 800, 4 = 1000, 5 = 1200, 6 = 1500, 7 = 5000, 8 = 2000, 9 = 3000, $0A = 100점 (작업 4의 표 $D33F에서 확인).
* 글자는 sub6-sub8 세 자리를 돌려 쓴다. 자리가 없으면 점수만 더한다.
* sub8은 숨은 보너스 물건도 쓰므로, 점수를 먼저 띄우는 방 2에서는 글자와 물건이 같은 자리를 쓸 수 있다.
award_points
        PSHS   A                        ; 96D8 3402     점수 종류를 보관
        LDY    #popup_on                ; 96DA 108e3078 점수 글자 자리
        LDB    #$03                     ; 96DE c603     3개
award_find
        LDA    ,Y                       ; 96E0 a6a4     비어 있는가
        BEQ    award_popup              ; 96E2 270a
        LEAY   <$20,Y                   ; 96E4 31a820   다음 자리
        DECB                            ; 96E7 5a
        BNE    award_find               ; 96E8 26f6
        PULS   B                        ; 96EA 3504     빈자리가 없다. 점수만 준다
        BRA    award_task               ; 96EC 201c
award_popup
        INC    ,Y                       ; 96EE 6ca4     자리를 쓴다
        TFR    U,D                      ; 96F0 1f30     좌표를 풀어
        STA    <<4,Y                    ; 96F2 a724     X
        STB    <<6,Y                    ; 96F4 e726     Y
        PULS   B                        ; 96F6 3504     점수 종류
        TFR    B,A                      ; 96F8 1f98
        LDU    #popup_tiles             ; 96FA cedc34   종류별 글자 타일
        LDA    A,U                      ; 96FD a6c6
        STA    <<8,Y                    ; 96FF a728     타일
        LDA    #$70                     ; 9701 8670     속성 $70
        STA    <<9,Y                    ; 9703 a729
        LDA    #$80                     ; 9705 8680     128프레임 뒤에 사라진다
        STA    <$12,Y                   ; 9707 a7a812   남은 표시 시간
award_task
        INCB                            ; 970A 5c       작업 인자는 종류 + 1
        LDA    #$04                     ; 970B 8604     작업 4 = 점수 더하기
        JMP    post_task                ; 970D 7e665c

* ---- last_heart_students: 하트가 하나 남으면 밀려났던 학생들을 모두 다시 밀 수 있게 한다
* 매 프레임 불린다($C0F0). $31F6 = 이 방의 하트 수 + 1, $31F5 = 찾은 수 + 1 ($8D1F에서 계산).
last_heart_students
        LDA    heart_goal               ; 9710 b631f6
        SUBA   rank_row                 ; 9713 b031f5   남은 하트 수
        CMPA   #$01                     ; 9716 8101     하나 남았을 때만
        BNE    last_heart_rts           ; 9718 2611
        LDB    #$09                     ; 971A c609     학생 9명
        LDU    #obj2_bumped             ; 971C ce2c93   학생의 +$23
last_heart_loop
        LDA    <<-$0D,U                 ; 971F a653     +$16: 자리에 앉아 있는가
        BEQ    last_heart_next          ; 9721 2702
        CLR    ,U                       ; 9723 6fc4     다시 밀 수 있다
last_heart_next
        LEAU   <$38,U                   ; 9725 33c838   다음 학생
        DECB                            ; 9728 5a
        BNE    last_heart_loop          ; 9729 26f4
last_heart_rts
        RTS                             ; 972B 39

* ---- blink_and_mark: 물건을 깜박이게 하고 보너스 표시를 옮긴다
* 앞부분: 8프레임마다 방 4의 물건 5쌍 또는 방 5의 물건 1쌍의 색을 바꾼다.
* 뒷부분: 96프레임마다 보너스 표시(sub9, 타일 $27)를 하트 자리 가운데 하나로 옮긴다.
* 표시가 있는 자리의 하트를 주우면 200점이 아니라 1000점이다($9E39, $9EFF).
blink_and_mark
        LDA    <frame_lo                ; 972C 9622     8프레임에 한 번
        ANDA   #$07                     ; 972E 8407
        CMPA   #$07                     ; 9730 8107     마지막 프레임에서
        BNE    mark_check               ; 9732 2635
        LDA    mark_attr                ; 9734 b630e1   보너스 표시의 색도
        EORA   #$02                     ; 9737 8802     두 가지를 번갈아
        STA    mark_attr                ; 9739 b730e1   새 속성을 쓴다
        LDU    #blink_items             ; 973C cedc5b   색을 바꿀 물건 목록
        LDA    #$01                     ; 973F 8601     방 4는 색 비트 0
        STA    <tmp_50                  ; 9741 9750
        LDA    <stage                   ; 9743 9671
        CMPA   #$04                     ; 9745 8104     방 4인가
        BNE    blink_room5              ; 9747 2604
        LDB    #$05                     ; 9749 c605     5쌍
        BRA    item_blink_loop          ; 974B 2008
blink_room5
        CMPA   #$05                     ; 974D 8105     방 5인가
        BNE    mark_check               ; 974F 2618
        LDB    #$01                     ; 9751 c601     1쌍
        INC    <tmp_50                  ; 9753 0c50     방 5는 색 비트 1
item_blink_loop
        LDY    ,U++                     ; 9755 10aec1   Y = 물건의 속성 주소
        LDA    ,Y                       ; 9758 a6a4     첫 번째 스프라이트
        EORA   <tmp_50                  ; 975A 9850     색 비트를 뒤집는다
        STA    ,Y                       ; 975C a7a4
        LDA    <$28,Y                   ; 975E a6a828   두 번째 스프라이트
        EORA   <tmp_50                  ; 9761 9850
        STA    <$28,Y                   ; 9763 a7a828
        DECB                            ; 9766 5a       다음 물건
        BNE    item_blink_loop          ; 9767 26ec
mark_check
        LDA    mark_timer               ; 9769 b631fb   보너스 표시 카운터
        CMPA   #$60                     ; 976C 8160     96프레임이 지났는가
        BNE    mark_count               ; 976E 2648
        CLR    mark_timer               ; 9770 7f31fb   다시 센다
        LDA    <stage                   ; 9773 9671     복도(방 1, 3)에는 없다
        CMPA   #$01                     ; 9775 8101
        BEQ    mark_rts                 ; 9777 2742
        CMPA   #$03                     ; 9779 8103
        BEQ    mark_rts                 ; 977B 273e
        LDB    <loops_done              ; 977D d683     두 번째 회부터는
        BEQ    mark_table               ; 977F 2702
        ADDA   #$07                     ; 9781 8b07     표의 뒤쪽 7칸을 쓴다
mark_table
        LSLA                            ; 9783 48
        LDU    #mark_pos_tbl            ; 9784 cedc3f   방별 하트 위치표
        LDU    A,U                      ; 9787 eec6     U = 이 방의 위치 8개
mark_next
        INC    mark_index               ; 9789 7c31fc   다음 자리
        LDA    mark_index               ; 978C b631fc   자리 번호
        CMPA   #$08                     ; 978F 8108     8자리를 돌면
        BNE    mark_place               ; 9791 2603
        CLR    mark_index               ; 9793 7f31fc   처음으로
mark_place
        LDA    mark_index               ; 9796 b631fc
        LSLA                            ; 9799 48
        LDD    A,U                      ; 979A ecc6     A = X, B = Y
        TSTA                            ; 979C 4d
        BEQ    mark_next                ; 979D 27ea     X가 0인 칸은 쓰지 않는 자리
        STA    mark_x                   ; 979F b730dc   표시의 X
        LDA    <stage                   ; 97A2 9671     방 4가 아니면
        CMPA   #$04                     ; 97A4 8104
        BEQ    mark_show                ; 97A6 2702
        SUBB   #$04                     ; 97A8 c004     4픽셀 아래
mark_show
        STB    mark_y                   ; 97AA f730de   표시의 Y
        LDD    #$2770                   ; 97AD cc2770   타일 $27, 속성 $70
        STD    mark_tile                ; 97B0 fd30e0
        LDA    #$01                     ; 97B3 8601     표시를 켠다
        STA    mark_on                  ; 97B5 b730d8
mark_count
        INC    mark_timer               ; 97B8 7c31fb
mark_rts
        RTS                             ; 97BB 39

* ---- scene_dispatch: 주인공 상태 2. obj11과 함께 움직이는 짧은 장면의 7단계
* ? 주인공 상태를 2로 만드는 코드를 찾지 못했다. 쓰이지 않는 장면일 수 있다.
* 다른 루틴($C520, $C722)은 상태 2일 때 붙잡힘 판정과 상대 처리를 건너뛴다.
scene_dispatch
        LDX    #obj0_ix                 ; 97BC 8e2c10   X = 주인공
        LDA    duo_step                 ; 97BF b62bf8   장면 단계
        LDU    #scene_tbl               ; 97C2 cedc65   단계별 루틴
        LSLA                            ; 97C5 48       2바이트 항목
        JMP    [A,U]                    ; 97C6 6ed6
        RTS                             ; 97C8 39       닿지 않는 명령

* ---- scene_hide: 단계 0. 주인공을 숨기고 두 상대를 기절시켜 멈춘다
scene_hide
        CLR    <<-$10,X                 ; 97C9 6f10     주인공을 감춘다
        INC    duo_step                 ; 97CB 7c2bf8   다음 단계로
        LDU    #obj1_ix                 ; 97CE ce2c48   첫 번째 상대
        LDA    #$FF                     ; 97D1 86ff     멈추는 시간을 최대로. stun이 다시 정한다
        STA    <<-$0D,U                 ; 97D3 a753
        LDA    <<-$0F,U                 ; 97D5 a651     이미 기절했으면 그대로
        CMPA   #$0A                     ; 97D7 810a
        BEQ    scene_hide_2             ; 97D9 2703
        JSR    knock_down               ; 97DB bdca77   기절시킨다
scene_hide_2
        LDU    #obj13_ix                ; 97DE ce2ee8   두 번째 상대
        LDA    #$FF                     ; 97E1 86ff     같은 처리
        STA    <<-$0D,U                 ; 97E3 a753
        LDA    <<-$0F,U                 ; 97E5 a651
        CMPA   #$0A                     ; 97E7 810a     이미 기절했으면 그대로
        BEQ    scene_freeze             ; 97E9 2703
        JSR    knock_down               ; 97EB bdca77
scene_freeze
        INC    obj1_frozen              ; 97EE 7c2c51   두 상대의 이동 처리를 멈춘다
        INC    obj13_frozen             ; 97F1 7c2ef1
        RTS                             ; 97F4 39

* ---- scene_appear: 단계 1. 32프레임 뒤 주인공과 obj11을 나란히 보여준다
scene_appear
        INC    duo_step_time            ; 97F5 7c2bf9   프레임 수 +1
        LDA    duo_step_time            ; 97F8 b62bf9   단계 안의 프레임 수
        CMPA   #$20                     ; 97FB 8120     32프레임 기다린다
        BCS    scene_appear_rts         ; 97FD 2530
        LDU    #anim_player_scene       ; 97FF cede3b   장면용 동작
        LDB    #$01                     ; 9802 c601     아래쪽
        STB    <<-3,X                   ; 9804 e71d     방향을 바꾼다
        JSR    anim_set                 ; 9806 bd6679
        CLR    duo_step_time            ; 9809 7f2bf9   다음 단계의 시간을 0부터
        INC    duo_step                 ; 980C 7c2bf8   다음 단계로
        LDA    <<-$0C,X                 ; 980F a614     obj11은 32픽셀 오른쪽
        ADDA   #$20                     ; 9811 8b20
        STA    obj11_x                  ; 9813 b72e6c   두 스프라이트의 X
        STA    obj11_x2                 ; 9816 b72e94
        LDA    <<-$0A,X                 ; 9819 a616     높이는 8픽셀 아래
        SUBA   #$08                     ; 981B 8008
        STA    obj11_y                  ; 981D b72e6e   아래 스프라이트의 Y
        ADDA   #$10                     ; 9820 8b10     두 번째 스프라이트는 16픽셀 위
        STA    obj11_y2                 ; 9822 b72e96
        CLR    <obj11_joined            ; 9825 0f84     obj11 동행 표시를 끈다
        LDU    #obj11_scene_frames      ; 9827 cedd0b   obj11의 동작
        STU    obj11_anim               ; 982A ff2e72
        INC    <<-$10,X                 ; 982D 6c10     주인공을 다시 보인다
scene_appear_rts
        RTS                             ; 982F 39

* ---- scene_wait: 단계 2. 160프레임 동안 제자리에서 움직인다
* $30과의 비교는 양쪽이 같은 곳으로 가므로 아무 효과가 없다.
scene_wait
        INC    duo_step_time            ; 9830 7c2bf9   프레임 수 +1
        LDA    duo_step_time            ; 9833 b62bf9   단계 안의 프레임 수
        CMPA   #$30                     ; 9836 8130     효과 없는 검사
        BNE    scene_wait_long          ; 9838 2602
        BRA    scene_wait_anim          ; 983A 2014
scene_wait_long
        CMPA   #$A0                     ; 983C 81a0     160프레임
        BCS    scene_wait_anim          ; 983E 2510
        LDU    #anim_player_scene       ; 9840 cede3b   다음은 왼쪽으로 걷는 동작
        LDB    #$02                     ; 9843 c602     방향 2 = 왼쪽
        STB    <<-3,X                   ; 9845 e71d
        JSR    anim_set                 ; 9847 bd6679   동작을 바꾼다
        CLR    duo_step_time            ; 984A 7f2bf9
        INC    duo_step                 ; 984D 7c2bf8   다음 단계
scene_wait_anim
        JSR    anim_step                ; 9850 bd6680
        RTS                             ; 9853 39

* ---- scene_walk_left: 단계 3, 5. 48프레임 동안 한 프레임에 1픽셀씩 왼쪽으로 걷는다
scene_walk_left
        INC    duo_step_time            ; 9854 7c2bf9   프레임 수 +1
        LDA    duo_step_time            ; 9857 b62bf9   단계 안의 프레임 수
        CMPA   #$30                     ; 985A 8130     48프레임
        BCS    scene_left_step          ; 985C 2511
        LDU    #anim_player_scene       ; 985E cede3b   다음은 오른쪽으로 걷는 동작
        CLRB                            ; 9861 5f       방향 0 = 오른쪽
        STB    <<-3,X                   ; 9862 e71d
        JSR    anim_set                 ; 9864 bd6679   동작을 바꾼다
        CLR    duo_step_time            ; 9867 7f2bf9
        INC    duo_step                 ; 986A 7c2bf8   다음 단계
        BRA    scene_left_rts           ; 986D 2008
scene_left_step
        DEC    <<-$0C,X                 ; 986F 6a14     두 스프라이트를 1픽셀 왼쪽으로
        DEC    <$1C,X                   ; 9871 6a881c
        JSR    anim_step                ; 9874 bd6680   걷는 그림을 진행
scene_left_rts
        RTS                             ; 9877 39

* ---- scene_walk_right: 단계 4. 96프레임 동안 오른쪽으로 걷는다
scene_walk_right
        INC    duo_step_time            ; 9878 7c2bf9   프레임 수 +1
        LDA    duo_step_time            ; 987B b62bf9   단계 안의 프레임 수
        CMPA   #$60                     ; 987E 8160     96프레임
        BCS    scene_right_step         ; 9880 2512
        LDU    #anim_player_scene       ; 9882 cede3b   다음은 다시 왼쪽
        LDB    #$02                     ; 9885 c602     방향 2 = 왼쪽
        STB    <<-3,X                   ; 9887 e71d
        JSR    anim_set                 ; 9889 bd6679   동작을 바꾼다
        CLR    duo_step_time            ; 988C 7f2bf9
        INC    duo_step                 ; 988F 7c2bf8   다음 단계
        BRA    scene_right_rts          ; 9892 2008
scene_right_step
        INC    <<-$0C,X                 ; 9894 6c14     두 스프라이트를 1픽셀 오른쪽으로
        INC    <$1C,X                   ; 9896 6c881c
        JSR    anim_step                ; 9899 bd6680   걷는 그림을 진행
scene_right_rts
        RTS                             ; 989C 39

* ---- scene_end: 단계 6. 보통 상태로 돌아간다. obj11이 주인공 곁에 붙는다
scene_end
        LDU    #anim_player             ; 989D cedd71   걷는 동작, 아래쪽
        LDB    #$01                     ; 98A0 c601
        STB    <<-3,X                   ; 98A2 e71d
        JSR    anim_set                 ; 98A4 bd6679   동작을 바꾼다
        CLR    duo_step_time            ; 98A7 7f2bf9   장면 변수를 비운다
        CLR    duo_step                 ; 98AA 7f2bf8
        INC    <obj11_joined            ; 98AD 0c84     obj11 동행 표시 (다음 방 준비 $7A9F가 본다)
        LDU    #obj11_ix                ; 98AF ce2e78   U = obj11
        LDA    <<-$0C,X                 ; 98B2 a614     obj11은 주인공보다 8픽셀 오른쪽
        ADDA   #$08                     ; 98B4 8b08
        STA    <<-$0C,U                 ; 98B6 a754     새 위치
        STA    <$1C,U                   ; 98B8 a7c81c   두 번째 스프라이트도
        LDA    <<-$0A,X                 ; 98BB a616     2픽셀 위
        ADDA   #$02                     ; 98BD 8b02
        STA    <<-$0A,U                 ; 98BF a756     새 높이
        ADDA   #$10                     ; 98C1 8b10     두 번째 스프라이트는 16픽셀 위
        STA    <$1E,U                   ; 98C3 a7c81e
        CLR    obj1_frozen              ; 98C6 7f2c51   두 상대를 다시 움직이게 한다
        CLR    obj13_frozen             ; 98C9 7f2ef1
        CLR    obj3_on                  ; 98CC 7f2ca8   ? obj3을 없앤다
        LDA    <secret_flags            ; 98CF 9691     장면을 끝냈다고 표시
        ORA    #$40                     ; 98D1 8a40
        STA    <secret_flags            ; 98D3 9791
        CLR    <<-$0F,X                 ; 98D5 6f11     주인공 상태를 보통으로
        RTS                             ; 98D7 39
