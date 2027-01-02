* shout.asm - $91D0 부터

* ---- shout_enemies: 고함이 쫓아오는 상대에게 맞았는지 검사한다
* X = 주인공(obj0_ix). 주인공 상태 4의 첫 프레임에 한 번 불린다($918A).
* 방에 따라 검사할 상대 수가 다르다: 방 0, 1, 3은 obj13, 방 2는 없음, 방 4, 5는 obj13, obj9, obj10, 방 6은 obj1-obj3.
* 방 0에는 obj13이 나오지 않으므로 고함이 아무에게도 통하지 않고, 방 0-5의 obj1에게는 어디서도 통하지 않는다 (MAME으로 확인). mikie는 방 0-5에서 obj1도 맞힌다.
* tmp_50/51 = 점수를 띄울 좌표, tmp_52 = 점수 종류(0 = 맞은 상대 없음), tmp_53 = 맞은 수.
* 한 번에 여러 명을 맞히면 점수가 커진다. 점수는 마지막에 한 번만 띄운다.
shout_enemies
        LDD    #$0000                   ; 91D0 cc0000   점수 좌표와 맞은 수를 비운다
        STD    <tmp_50                  ; 91D3 dd50     점수 좌표
        STD    <tmp_52                  ; 91D5 dd52     종류와 맞은 수
        LDA    <<-3,X                   ; 91D7 a61d     바라보는 방향(0 오른쪽, 1 아래, 2 왼쪽, 3 위)
        LDU    #shout_hit_dir_tbl       ; 91D9 ceda7a
        LSLA                            ; 91DC 48       방향별 판정 루틴을 고른다
        LDY    A,U                      ; 91DD 10aec6   판정 루틴 주소
        LDB    #$03                     ; 91E0 c603     방 4, 5, 6은 3명
        LDA    <stage                   ; 91E2 9671     방 번호를 본다
        CMPA   #$02                     ; 91E4 8102     방 2에서는
        BEQ    shout_done               ; 91E6 2734     검사하지 않는다
        CMPA   #$06                     ; 91E8 8106     방 6이면
        BEQ    shout_next               ; 91EA 2706     3명 그대로
        CMPA   #$04                     ; 91EC 8104     방 4 이상이면
        BCC    shout_next               ; 91EE 2402     3명 그대로
        LDB    #$01                     ; 91F0 c601     방 0, 1, 3은 1명
shout_next
        LDU    #shout_hit_targets       ; 91F2 ceda82   방 0-5의 상대 목록
        LDA    <stage                   ; 91F5 9671     방 6은 상대가 들어 있는 객체가 다르다
        CMPA   #$06                     ; 91F7 8106     방 6인가
        BNE    shout_test               ; 91F9 2603     아니면 이 목록으로
shout_room6
        LDU    #shout_hit_targets6      ; 91FB ceda88   방 6의 상대 목록
shout_test
        TFR    B,A                      ; 91FE 1f98     목록의 뒤에서 앞으로 검사
        DECA                            ; 9200 4a       번호는 1부터이므로 0부터로 바꾼다
        LSLA                            ; 9201 48
        LDU    A,U                      ; 9202 eec6     U = 상대 객체 + $10
        LDA    <<-$0F,U                 ; 9204 a651     이미 기절한 상대(상태 $0A)는 건너뛴다
        CMPA   #$0A                     ; 9206 810a
        BEQ    shout_skip               ; 9208 2706
        PSHS   Y,X,B                    ; 920A 3434     판정 루틴이 레지스터를 바꾸므로 보관
        JSR    ,Y                       ; 920C ada4     방향별 판정. 맞으면 상대를 기절시키고 점수 종류를 정한다
        PULS   B,X,Y                    ; 920E 3534
shout_skip
        DECB                            ; 9210 5a       다음 상대
        BNE    shout_next               ; 9211 26df     모두 검사할 때까지
        LDA    <tmp_52                  ; 9213 9652     한 명이라도 맞았으면
        BEQ    shout_done               ; 9215 2705     아무도 맞지 않았다
        LDU    <tmp_50                  ; 9217 de50     마지막으로 정해진 좌표에
        JSR    award_points             ; 9219 bd96ea   점수를 띄우고 더한다
shout_done
        RTS                             ; 921C 39

* ---- shout_hit_right: 오른쪽 고함 판정 (X = 주인공, U = 상대)
* 상대가 0-$14 픽셀 오른쪽이고, 몸 높이와 머리 높이의 차이가 모두 8픽셀 이내면 맞는다.
* 네 판정 모두 두 번째 스프라이트(+$2E = 머리)의 Y도 비교한다.
shout_hit_right
        LDA    <<-$0C,U                 ; 921D a654     상대 X - 주인공 X
        SUBA   <<-$0C,X                 ; 921F a014     상대와의 가로 거리
        CMPA   #$14                     ; 9221 8114     왼쪽에 있으면 음수라 여기서 걸러진다
        BHI    shout_done               ; 9223 22f7     너무 멀거나 반대쪽
        LDA    <<-$0A,X                 ; 9225 a616     높이 차이 -8..+8
        SUBA   <<-$0A,U                 ; 9227 a056     높이 차이
        ADDA   #$08                     ; 9229 8b08
        CMPA   #$10                     ; 922B 8110     8픽셀을 벗어나면 빗나감
        BHI    shout_done               ; 922D 22ed
        LDA    <$1E,X                   ; 922F a6881e   고함칠 때의 머리 높이와 상대 머리 높이도 비교
        SUBA   <$1E,U                   ; 9232 a0c81e   머리 높이 차이
        ADDA   #$08                     ; 9235 8b08
        CMPA   #$10                     ; 9237 8110     역시 8픽셀 이내
        BHI    shout_done               ; 9239 22e1
        BRA    shout_hit                ; 923B 205c     맞음

* ---- shout_hit_down: 아래쪽 고함 판정
* 상대가 0-$10 픽셀 아래, 좌우 8픽셀 이내면 맞는다.
shout_hit_down
        LDA    <<-$0A,X                 ; 923D a616     주인공이 상대보다 얼마나 위에 있는가
        SUBA   <<-$0A,U                 ; 923F a056     세로 거리
        CMPA   #$10                     ; 9241 8110     $10 픽셀까지
        BHI    shout_done               ; 9243 22d7
        LDA    <<-$0C,X                 ; 9245 a614     좌우 차이 -8..+8
        SUBA   <<-$0C,U                 ; 9247 a054     가로 차이
        ADDA   #$08                     ; 9249 8b08
        CMPA   #$10                     ; 924B 8110
        BHI    shout_done               ; 924D 22cd
        LDA    <$1E,X                   ; 924F a6881e   머리끼리의 차이도 $10 이내
        SUBA   <$1E,U                   ; 9252 a0c81e   머리의 세로 거리
        CMPA   #$10                     ; 9255 8110
        LBHI   shout_hit_rts            ; 9257 10220083 빗나감
        BRA    shout_hit                ; 925B 203c     맞음

* ---- shout_hit_left: 왼쪽 고함 판정 (shout_hit_right의 좌우 반대)
shout_hit_left
        LDA    <<-$0C,X                 ; 925D a614     주인공 X - 상대 X
        SUBA   <<-$0C,U                 ; 925F a054     가로 거리
        CMPA   #$14                     ; 9261 8114     $14 픽셀까지
        BHI    shout_hit_rts            ; 9263 2279
        LDA    <<-$0A,X                 ; 9265 a616     높이 차이 -8..+8
        SUBA   <<-$0A,U                 ; 9267 a056     높이 차이
        ADDA   #$08                     ; 9269 8b08
        CMPA   #$10                     ; 926B 8110
        BHI    shout_hit_rts            ; 926D 226f
        LDA    <$1E,X                   ; 926F a6881e   머리 높이 차이 -8..+8
        SUBA   <$1E,U                   ; 9272 a0c81e   머리 높이 차이
        ADDA   #$08                     ; 9275 8b08
        CMPA   #$10                     ; 9277 8110
        BHI    shout_hit_rts            ; 9279 2263
        BRA    shout_hit                ; 927B 201c     맞음

* ---- shout_hit_up: 위쪽 고함 판정 (shout_hit_down의 상하 반대)
shout_hit_up
        LDA    <<-$0A,U                 ; 927D a656     상대가 주인공보다 얼마나 위에 있는가
        SUBA   <<-$0A,X                 ; 927F a016     세로 거리
        CMPA   #$10                     ; 9281 8110
        BHI    shout_hit_rts            ; 9283 2259
        LDA    <<-$0C,X                 ; 9285 a614     좌우 차이 -8..+8
        SUBA   <<-$0C,U                 ; 9287 a054     가로 차이
        ADDA   #$08                     ; 9289 8b08
        CMPA   #$10                     ; 928B 8110
        BHI    shout_hit_rts            ; 928D 224f
        LDA    <$1E,U                   ; 928F a6c81e   머리끼리의 차이도 $10 이내
        SUBA   <$1E,X                   ; 9292 a0881e   머리의 세로 거리
        CMPA   #$10                     ; 9295 8110
        BHI    shout_hit_rts            ; 9297 2245

* ---- shout_hit: 맞은 상대를 처리한다 (U = 상대)
* 점수 종류: 첫 상대는 좌우 1(400점), 상하 3(800점). 두 번째는 8(2000점)/9(3000점), 세 번째부터는 7(5000점).
* 끝에 복제 방지 검사가 있다: ROM의 메시지 "KONAMI" 첫 두 글자가 "KO"가 아니면 obj1을 없애 버린다.
shout_hit
        LDA    <$20,U                   ; 9299 a6c820   상대의 머리 타일이 $D7인 캐릭터이고
        CMPA   #$D7                     ; 929C 81d7
        BNE    shout_hit_score          ; 929E 2609     다른 캐릭터다
        LDA    <secret_flags            ; 92A0 9691     방 5의 숨은 보너스를 아직 얻지 않았으면
        BITA   #$08                     ; 92A2 8508
loc_92A4
        BNE    shout_hit_score          ; 92A4 2603     이미 얻었다
        INC    tile_d7_hits             ; 92A6 7c2bff   맞힌 횟수를 남긴다 (secret_room5가 본다)
shout_hit_score
        LDA    <tmp_53                  ; 92A9 9653     이번 고함에서 이미 맞힌 상대가 있으면 더 높은 점수
        BNE    shout_hit_combo          ; 92AB 2632
        LDA    <<-$0C,U                 ; 92AD a654     점수를 띄울 자리: 상대의 머리 위치
        LDB    <<-$0A,U                 ; 92AF e656
        ADDB   #$10                     ; 92B1 cb10     머리 스프라이트는 16픽셀 위
        STD    <tmp_50                  ; 92B3 dd50
        INC    <tmp_53                  ; 92B5 0c53     맞은 수 = 1
        LDA    #$01                     ; 92B7 8601     좌우 방향이면 종류 1 = 400점
        LDB    <<-3,X                   ; 92B9 e61d     방향
        BITB   #$01                     ; 92BB c501     비트 0 = 상하 방향
        BEQ    shout_hit_stun           ; 92BD 2702
        LDA    #$03                     ; 92BF 8603     상하 방향이면 종류 3 = 800점
shout_hit_stun
        STA    <tmp_52                  ; 92C1 9752
        LDA    #$04                     ; 92C3 8604     anim_set에 넘길 기절 동작 번호 4
        STA    <knock_anim              ; 92C5 975f
        LDA    <$12,U                   ; 92C7 a6c812   상대 +$22의 비트 1을 세운다. ? 고함으로 기절했다는 표시
        ORA    #$02                     ; 92CA 8a02     비트 1을 더한다
        STA    <$12,U                   ; 92CC a7c812
        JSR    knock_down               ; 92CF bdc93d   상대를 기절 상태로 만든다
        LDD    $D151                    ; 92D2 fcd151   복제 방지: 메시지 "KONAMI"의 첫 두 글자
        CMPD   #$4B4F                   ; 92D5 10834b4f "KO"인가
        BEQ    shout_hit_rts            ; 92D9 2703     정상이면 그대로
        CLR    obj1_on                  ; 92DB 7f2c38   고쳐졌으면 obj1(쫓아오는 상대)이 사라진다
shout_hit_rts
        RTS                             ; 92DE 39
shout_hit_combo
        CMPA   #$02                     ; 92DF 8102     이미 두 명을 맞혔으면
        BNE    shout_hit_second         ; 92E1 2604
        LDA    #$07                     ; 92E3 8607     종류 7 = 5000점
        BRA    shout_hit_stun           ; 92E5 20da
shout_hit_second
        LDA    #$08                     ; 92E7 8608     두 번째 상대, 좌우면 종류 8 = 2000점
        LDB    <<-3,X                   ; 92E9 e61d     방향
        BITB   #$01                     ; 92EB c501
        BEQ    shout_hit_count          ; 92ED 2702
        LDA    #$09                     ; 92EF 8609     상하면 종류 9 = 3000점
shout_hit_count
        INC    <tmp_53                  ; 92F1 0c53     맞은 수 = 2. 세 번째에서는 늘리지 않는다
        BRA    shout_hit_stun           ; 92F3 20cc

* ---- shout_room4: 방 4에서 물건에 고함을 질러 하트를 꺼낸다
* 위쪽을 보고 고함칠 때만. 물건은 첫 회 6개, 다음 회부터 8개(room4_items / room4_items2).
* 물건마다 맞은 횟수($2BF0부터 1바이트씩)를 세어 1번 타일 $48, 2번 $4E, 3번이면 $E7로 바꾸고 드러남 표시를 켠다.
shout_room4
        LDA    <<-3,X                   ; 92F5 a61d     위를 보고 있을 때만
        CMPA   #$03                     ; 92F7 8103
        BNE    shout_hit_rts            ; 92F9 26e3
        LDA    <stage                   ; 92FB 9671     방 4가 아니면 끝
        CMPA   #$04                     ; 92FD 8104     방 4인가
        BNE    room4_rts                ; 92FF 267c
        LDY    #open_timer              ; 9301 108e2bf0 Y = 물건별 맞은 횟수
        LDU    #heart_objs_4a           ; 9305 cee074   첫 회 물건 목록
        LDB    #$06                     ; 9308 c606     6개
        LDA    <loops_done              ; 930A 9683     첫 회인가
        BEQ    room4_item_loop          ; 930C 2705
        LDU    #heart_objs_4b           ; 930E cee080   두 번째 회부터는
        LDB    #$08                     ; 9311 c608     8개
room4_item_loop
        PSHS   U                        ; 9313 3440     목록 위치를 보관
        LDU    ,U                       ; 9315 eec4     U = 물건 객체
        LDA    <<8,U                    ; 9317 a648     이미 부서진 물건($E7)은 건너뛴다
        CMPA   #$E7                     ; 9319 81e7
        BEQ    room4_item_next          ; 931B 2757
        LDA    <<4,U                    ; 931D a644     좌우 차이 -4..+4
        SUBA   <<-$0C,X                 ; 931F a014
        ADDA   #$04                     ; 9321 8b04
        CMPA   #$08                     ; 9323 8108
        BHI    room4_item_next          ; 9325 224d     옆으로 벗어났다
        LDA    <<6,U                    ; 9327 a646     머리 높이와 물건 높이의 차이 -$10..+$10
        SUBA   <$1E,X                   ; 9329 a0881e   머리 높이
        ADDA   #$10                     ; 932C 8b10
        CMPA   #$20                     ; 932E 8120
        BHI    room4_item_next          ; 9330 2242     너무 멀다
        INC    ,Y                       ; 9332 6ca4     맞은 횟수 +1
        LDA    ,Y                       ; 9334 a6a4     이번이 몇 번째인가
        PSHS   B,A                      ; 9336 3406     뒤에서 쓸 남은 개수 B를 지킨다
        CMPA   #$02                     ; 9338 8102     두 번째인가
        BEQ    room4_second_hit         ; 933A 2705
        LDD    #$4870                   ; 933C cc4870   첫 번째(세 번째도 일단) 모양
        BRA    room4_set_tile           ; 933F 2003
room4_second_hit
        LDD    #$4E70                   ; 9341 cc4e70   두 번째 모양
room4_set_tile
        STD    <<8,U                    ; 9344 ed48     타일과 속성을 바꾼다
        PULS   A,B                      ; 9346 3506
        CMPA   #$03                     ; 9348 8103     세 번 맞아야 부서진다
        BCS    room4_item_next          ; 934A 2528
        CLR    ,Y                       ; 934C 6fa4     횟수를 비우고
        PSHS   Y,X                      ; 934E 3430     효과음 루틴이 레지스터를 바꾼다
        PSHS   B                        ; 9350 3404
        JSR    snd_heart_out            ; 9352 bdbd3e   부서지는 효과음 (사운드 $1A)
        PULS   B                        ; 9355 3504
        LDX    #heart_state             ; 9357 8e2f30   물건별 드러남 표시. heart_pickup 쪽($9ECB)이 이것을 보고 주울 수 있게 한다
        LDA    <loops_done              ; 935A 9683     표시 번호 = 물건 수 - 남은 개수
        BNE    room4_eight              ; 935C 2604
        LDA    #$06                     ; 935E 8606
        BRA    room4_open               ; 9360 2002
room4_eight
        LDA    #$08                     ; 9362 8608     두 번째 회부터는 8개 기준
room4_open
        STB    <tmp_50                  ; 9364 d750     B는 남은 개수(마지막 물건이면 1)
        SUBA   <tmp_50                  ; 9366 9050
        INC    A,X                      ; 9368 6c86     이 물건의 하트가 드러났다
        PULS   X,Y                      ; 936A 3530
        LDA    #$E7                     ; 936C 86e7     부서진 모양
        STA    <<8,U                    ; 936E a748
        LDA    #$30                     ; 9370 8630     속성(색 0)
        STA    <<9,U                    ; 9372 a749     새 속성을 쓴다
room4_item_next
        LEAY   <<1,Y                    ; 9374 3121     다음 물건의 횟수
        PULS   U                        ; 9376 3540
        LEAU   <<2,U                    ; 9378 3342     다음 목록 항목
        DECB                            ; 937A 5a       한 개 끝
        BNE    room4_item_loop          ; 937B 2696
room4_rts
        RTS                             ; 937D 39

* ---- shout_room5: 방 5의 물건(최대 2개)에 고함친다
* 오른쪽을 보면 obj7, 왼쪽을 보면 obj8 자리의 물건. 두 번째 물건은 두 번째 회부터 있다.
* 방 4와 같이 세 번 맞으면 부서지고(타일 $D3) heart_open 표시가 켜진다.
shout_room5
        LDA    <stage                   ; 937E 9671     방 5만
        CMPA   #$05                     ; 9380 8105     다른 방이면 끝
        BNE    room4_rts                ; 9382 26f9
        LDA    <<-3,X                   ; 9384 a61d     오른쪽을 보고 있는가
        BNE    room5_left               ; 9386 2645     왼쪽 검사로
        LDU    #obj7_ix                 ; 9388 ce2d98   물건 1
        LDA    <<-8,U                   ; 938B a658     이미 부서졌으면 끝
        CMPA   #$D3                     ; 938D 81d3
        BEQ    room5_rts                ; 938F 277f
        LDA    <<-$0C,U                 ; 9391 a654     물건이 0-$10 픽셀 오른쪽
        SUBA   <<-$0C,X                 ; 9393 a014     가로 거리
        CMPA   #$10                     ; 9395 8110
        BHI    room5_rts                ; 9397 2277
        LDA    <<-$0A,U                 ; 9399 a656     높이는 0-$18 픽셀 위
        SUBA   <<-$0A,X                 ; 939B a016     세로 거리
        CMPA   #$18                     ; 939D 8118
        BHI    room5_rts                ; 939F 226f
        INC    open_timer               ; 93A1 7c2bf0   맞은 횟수. 방 4의 배열과 같은 자리를 쓴다
        LDA    open_timer               ; 93A4 b62bf0   몇 번째인가
        CMPA   #$02                     ; 93A7 8102     첫 번째
        BCC    room5_item1_second       ; 93A9 2406
        LDB    #$47                     ; 93AB c647     첫 번째 모양 $47
        STB    <<-8,U                   ; 93AD e758
        BRA    room5_rts                ; 93AF 205f
room5_item1_second
        LDB    #$4D                     ; 93B1 c64d     두 번째 모양 $4D
        STB    <<-8,U                   ; 93B3 e758
        CMPA   #$03                     ; 93B5 8103     세 번째면 부서진다
        BNE    room5_rts                ; 93B7 2657
        LDB    #$D3                     ; 93B9 c6d3     부서진 모양 $D3
        STB    <<-8,U                   ; 93BB e758
        LDU    #heart_open_6            ; 93BD ce2f36   드러남 표시: 두 번째 회부터는 6번 칸
        LDA    <loops_done              ; 93C0 9683     첫 회인가
        BNE    room5_item1_open         ; 93C2 2602
        LEAU   <<1,U                    ; 93C4 3341     첫 회는 물건이 하나뿐이라 7번 칸을 쓴다
room5_item1_open
        INC    ,U                       ; 93C6 6cc4     하트가 드러났다
        CLR    open_timer               ; 93C8 7f2bf0   횟수를 비운다
        BRA    room5_rts                ; 93CB 2043
room5_left
        CMPA   #$02                     ; 93CD 8102     왼쪽을 볼 때
        BNE    room5_rts                ; 93CF 263f     상하 방향이면 끝
        LDA    <loops_done              ; 93D1 9683     첫 회에는 물건 2가 없다
        BEQ    room5_rts                ; 93D3 273b
        LDU    #obj8_on                 ; 93D5 ce2dc0   물건 2는 obj7의 두 번째 스프라이트($2DB4 X, $2DB6 Y, $2DB8 타일)다
        LDA    <<-8,U                   ; 93D8 a658     이미 부서졌으면 끝
        CMPA   #$D3                     ; 93DA 81d3
        BEQ    room5_rts                ; 93DC 2732
        LDA    <<-$0C,X                 ; 93DE a614     물건이 0-$10 픽셀 왼쪽
        SUBA   <<-$0C,U                 ; 93E0 a054     가로 거리
        CMPA   #$10                     ; 93E2 8110
        BHI    room5_rts                ; 93E4 222a
        LDA    <<-$0A,U                 ; 93E6 a656     높이는 0-$18 픽셀 위
        SUBA   <<-$0A,X                 ; 93E8 a016     세로 거리
        CMPA   #$18                     ; 93EA 8118
        BHI    room5_rts                ; 93EC 2222
        INC    open_timer2              ; 93EE 7c2bf1   물건 2의 맞은 횟수
        LDA    open_timer2              ; 93F1 b62bf1   몇 번째인가
        CMPA   #$02                     ; 93F4 8102
        BCC    room5_item2_second       ; 93F6 2406
        LDB    #$47                     ; 93F8 c647     첫 번째 모양
        STB    <<-8,U                   ; 93FA e758
        BRA    room5_rts                ; 93FC 2012
room5_item2_second
        LDB    #$4D                     ; 93FE c64d     두 번째 모양
        STB    <<-8,U                   ; 9400 e758
        CMPA   #$03                     ; 9402 8103     세 번째면
        BNE    room5_rts                ; 9404 260a
        LDB    #$D3                     ; 9406 c6d3     부서진 모양으로 바꾸고
        STB    <<-8,U                   ; 9408 e758
        INC    heart_open_7             ; 940A 7c2f37   하트가 드러났다
        CLR    open_timer2              ; 940D 7f2bf1   횟수를 비운다
room5_rts
        RTS                             ; 9410 39

* ---- secret_room4_near: 방 4의 숨은 보너스 자리 앞에 오면 효과음을 한 번 낸다
* 매 프레임 불린다($BFEC). 자리의 X는 회차마다 다르다(secret_room4_x). 자리를 떠나면 다시 울릴 수 있다.
secret_room4_near
        LDX    #obj0_ix                 ; 9411 8e2c10   X = 주인공
loc_9414
        LDA    <stage                   ; 9414 9671     방 4만
        CMPA   #$04                     ; 9416 8104
        BNE    secret_near_reset        ; 9418 2629
        LDA    <<-$0A,X                 ; 941A a616     위쪽 벽 가까이(Y $A5 이상)에 있어야 한다
        CMPA   #$A5                     ; 941C 81a5
        BCS    secret_near_reset        ; 941E 2523
        LDA    <loops_done              ; 9420 9683     회차 0-3에 따라
        ANDA   #$03                     ; 9422 8403     네 가지를 되풀이
        LDU    #secret_room4_x          ; 9424 ceda9c   숨은 자리의 X가 바뀐다
        LDA    A,U                      ; 9427 a6c6     자리의 X
        SUBA   <<-$0C,X                 ; 9429 a014     좌우 5픽셀 이내
        ADDA   #$05                     ; 942B 8b05
        CMPA   #$0A                     ; 942D 810a
        BHI    secret_near_reset        ; 942F 2212
        LDA    <secret_flags            ; 9431 9691     이미 얻었으면 울리지 않는다
        BITA   #$20                     ; 9433 8520
        BNE    secret_near_reset        ; 9435 260c
        LDA    secret_near              ; 9437 b62bfa   이미 울렸으면 떠날 때까지 조용히
        BNE    secret_near_rts          ; 943A 2606
        INC    secret_near              ; 943C 7c2bfa   울렸다고 표시
        JSR    snd_secret_near          ; 943F bdbd7a   힌트 효과음 (사운드 $26)
secret_near_rts
        RTS                             ; 9442 39
secret_near_reset
        CLR    secret_near              ; 9443 7f2bfa   자리를 벗어났다
        RTS                             ; 9446 39

* ---- shout_secret: 방별 숨은 보너스 검사로 갈라진다 (고함칠 때 한 번)
* 방 1과 3은 여기서 걸러지므로 secret_tbl의 그 칸(방 2, 4의 루틴)은 쓰이지 않는다.
shout_secret
        LDA    <stage                   ; 9447 9671     방 1, 3에는 없다
        CMPA   #$01                     ; 9449 8101     방 1
        BEQ    secret_rts               ; 944B 270a
        CMPA   #$03                     ; 944D 8103     방 3
        BEQ    secret_rts               ; 944F 2706
        LDU    #secret_tbl              ; 9451 ceda8e   방별 처리 표
        LSLA                            ; 9454 48       2바이트 항목
        JMP    [A,U]                    ; 9455 6ed6
secret_rts
        RTS                             ; 9457 39

* ---- secret_room0: 방 0의 숨은 보너스. obj16을 보고 위로 세 번 고함을 지르면 나온다
* 맞은 횟수는 주인공 +$18에 센다(방 2, 4도 같다). obj16 앞이 아니면 대신 앉은 학생에게 맞았는지 본다.
secret_room0
        LDA    <<-3,X                   ; 9458 a61d     위를 보고 있을 때만
        CMPA   #$03                     ; 945A 8103
        BNE    secret_rts               ; 945C 26f9
        LDA    <secret_flags            ; 945E 9691     이미 얻었으면 학생 검사로
        BITA   #$04                     ; 9460 8504
        BNE    secret_room0_student     ; 9462 264c
        LDU    #obj16_ix                ; 9464 ce2f90   obj16 = 교탁
        LDA    <<-$0C,U                 ; 9467 a654     좌우 $10 픽셀 이내
        SUBA   <<-$0C,X                 ; 9469 a014
        ADDA   #$10                     ; 946B 8b10
        CMPA   #$20                     ; 946D 8120
        BHI    secret_room0_student     ; 946F 223f
        LDA    <<-$0A,U                 ; 9471 a656     0-$20 픽셀 위
        SUBA   <<-$0A,X                 ; 9473 a016
        CMPA   #$20                     ; 9475 8120
        BHI    secret_room0_student     ; 9477 2237     멀면 학생 검사로
        INC    <<8,X                    ; 9479 6c08     맞은 횟수 +1
        LDA    <<8,X                    ; 947B a608     몇 번째 고함인가
        CMPA   #$03                     ; 947D 8103     세 번째에만 나온다
        BNE    secret_rts               ; 947F 26d6
        CLR    <<8,X                    ; 9481 6f08     횟수를 비운다
        LDA    <<-$0C,U                 ; 9483 a654     보너스 물건은 obj16의 가운데 위
        ADDA   #$08                     ; 9485 8b08
        STA    bonus_obj_x              ; 9487 b730bc   보너스 물건의 X
        LDB    <<-$0A,U                 ; 948A e656     Y는 $10 위
        ADDB   #$10                     ; 948C cb10
        STB    bonus_obj_y              ; 948E f730be
        ADDB   #$10                     ; 9491 cb10     점수는 거기서 다시 $10 위
        TFR    D,U                      ; 9493 1f03     U = 점수 좌표
        LDD    #$4C70                   ; 9495 cc4c70   보너스 물건의 타일 $4C
        STD    bonus_obj_tile           ; 9498 fd30c0
        LDA    #$80                     ; 949B 8680     128프레임 동안 보인다
        STA    bonus_obj_time           ; 949D b730ca
        INC    bonus_obj_on             ; 94A0 7c30b8   보너스 물건을 켠다
        LDA    #$04                     ; 94A3 8604     점수 종류 4 = 1000점
        JSR    award_points             ; 94A5 bd96ea   점수를 띄운다
        LDA    <secret_flags            ; 94A8 9691     다시 나오지 않게 표시
        ORA    #$04                     ; 94AA 8a04
        STA    <secret_flags            ; 94AC 9791
        BRA    secret_room0_rts         ; 94AE 2008
secret_room0_student
        JSR    find_student_narrow      ; 94B0 bdc77e   가까운 학생(좌우 8, 위로 $0E 픽셀)을 찾는다
        BCC    secret_room0_rts         ; 94B3 2403     없으면 끝
        CLR    <$23,U                   ; 94B5 6fc823   아래에서 고함을 지르면 기다리지 않고 그 학생을 다시 밀 수 있다
secret_room0_rts
        RTS                             ; 94B8 39

* ---- secret_room2: 방 2의 숨은 보너스. X $A8 근처 위쪽 벽을 보고 세 번 고함을 지르면 나온다
secret_room2
        LDA    <<-3,X                   ; 94B9 a61d     위를 보고 있을 때만
        CMPA   #$03                     ; 94BB 8103
        BNE    secret_room2_rts         ; 94BD 2649
        LDA    <secret_flags            ; 94BF 9691     이미 얻었으면 끝
        BITA   #$10                     ; 94C1 8510
        BNE    secret_room2_rts         ; 94C3 2643
        LDA    #$A8                     ; 94C5 86a8     X가 $A0-$B0
        SUBA   <<-$0C,X                 ; 94C7 a014     주인공과의 차이
        ADDA   #$08                     ; 94C9 8b08
        CMPA   #$10                     ; 94CB 8110
        BHI    secret_room2_rts         ; 94CD 2239
        LDA    #$A0                     ; 94CF 86a0     Y가 $A0보다 커야 한다(위쪽 벽)
        SUBA   <<-$0A,X                 ; 94D1 a016
        BCC    secret_room2_rts         ; 94D3 2433
        INC    <<8,X                    ; 94D5 6c08     세 번째 고함에서만
        LDA    <<8,X                    ; 94D7 a608     몇 번째 고함인가
        CMPA   #$03                     ; 94D9 8103
        BNE    secret_room2_rts         ; 94DB 262b
        CLR    <<8,X                    ; 94DD 6f08     횟수를 비운다
        LDU    #bonus_obj_ix            ; 94DF ce30c8   보너스 물건을 쓴다
        LDD    #$4470                   ; 94E2 cc4470   타일 $44
        STD    <<-8,U                   ; 94E5 ed58     보너스 물건의 모양
        LDA    <<-$0C,X                 ; 94E7 a614     주인공 머리 위에 나타난다
        STA    <<-$0C,U                 ; 94E9 a754
        LDB    <<-$0A,X                 ; 94EB e616     $14 픽셀 위
        ADDB   #$14                     ; 94ED cb14
        STB    <<-$0A,U                 ; 94EF e756
        ADDB   #$10                     ; 94F1 cb10     점수는 $10 더 위
        TFR    D,U                      ; 94F3 1f03     U = 점수 좌표
        LDA    #$04                     ; 94F5 8604     점수 종류 4 = 1000점
        JSR    award_points             ; 94F7 bd96ea   점수를 띄운다
        INC    bonus_obj_on             ; 94FA 7c30b8   보너스 물건을 켠다
        LDA    #$80                     ; 94FD 8680     128프레임 동안 보인다
        STA    bonus_obj_time           ; 94FF b730ca
        LDA    <secret_flags            ; 9502 9691     다시 나오지 않게 표시
        ORA    #$10                     ; 9504 8a10
        STA    <secret_flags            ; 9506 9791
secret_room2_rts
        RTS                             ; 9508 39

* ---- secret_room4: 방 4의 숨은 보너스. secret_room4_x 자리의 위쪽 벽을 보고 세 번 고함을 지르면 나온다
secret_room4
        LDA    <secret_flags            ; 9509 9691     이미 얻었으면 끝
        BITA   #$20                     ; 950B 8520
        BNE    secret_room4_rts         ; 950D 264e
        LDA    <<-3,X                   ; 950F a61d     위를 보고 있을 때만
        CMPA   #$03                     ; 9511 8103
        BNE    secret_room4_rts         ; 9513 2648
        LDA    <<-$0A,X                 ; 9515 a616     위쪽 벽 가까이
        CMPA   #$A5                     ; 9517 81a5
        BCS    secret_room4_rts         ; 9519 2542
        LDA    <loops_done              ; 951B 9683     회차별 자리의 X
        ANDA   #$03                     ; 951D 8403     네 가지를 되풀이
        LDU    #secret_room4_x          ; 951F ceda9c
        LDA    A,U                      ; 9522 a6c6
        TFR    A,B                      ; 9524 1f89     A에는 자리의 X를 남긴다
        SUBB   <<-$0C,X                 ; 9526 e014     주인공과의 차이
        ADDB   #$05                     ; 9528 cb05     좌우 5픽셀 이내
        CMPB   #$0A                     ; 952A c10a
        BHI    secret_room4_rts         ; 952C 222f
        INC    <<8,X                    ; 952E 6c08     세 번째 고함에서만
        LDB    <<8,X                    ; 9530 e608     몇 번째 고함인가
        CMPB   #$03                     ; 9532 c103
        BNE    secret_room4_rts         ; 9534 2627
        CLR    <<8,X                    ; 9536 6f08     횟수를 비운다
        STA    bonus_obj_x              ; 9538 b730bc   보너스 물건의 위치
        LDB    #$C0                     ; 953B c6c0     Y는 $C0 고정
        STB    bonus_obj_y              ; 953D f730be
        INC    bonus_obj_on             ; 9540 7c30b8   보너스 물건을 켠다
        ADDB   #$10                     ; 9543 cb10     점수는 $10 위
        TFR    D,U                      ; 9545 1f03     U = 점수 좌표
        LDA    #$04                     ; 9547 8604     점수 종류 4 = 1000점
        JSR    award_points             ; 9549 bd96ea   점수를 띄운다
        LDD    #$4570                   ; 954C cc4570   타일 $45
        STD    bonus_obj_tile           ; 954F fd30c0
        LDA    #$80                     ; 9552 8680     128프레임 동안 보인다
        STA    bonus_obj_time           ; 9554 b730ca
        LDA    <secret_flags            ; 9557 9691     다시 나오지 않게 표시
        ORA    #$20                     ; 9559 8a20
        STA    <secret_flags            ; 955B 9791
secret_room4_rts
        RTS                             ; 955D 39

* ---- secret_room5: 방 5의 숨은 보너스. 머리 타일이 $D7인 상대에게 고함을 지르면 나온다
secret_room5
        LDA    tile_d7_hits             ; 955E b62bff   이번 고함에서 맞혔는가 (shout_hit이 센다)
        BEQ    secret_room5_rts         ; 9561 2729
        CLR    tile_d7_hits             ; 9563 7f2bff   이번 표시는 다 썼다
        LDA    <secret_flags            ; 9566 9691     다시 나오지 않게 표시
        ORA    #$08                     ; 9568 8a08
        STA    <secret_flags            ; 956A 9791
        LDD    #$80C0                   ; 956C cc80c0   위쪽 가운데 고정 위치 X $80, Y $C0
        STA    bonus_obj_x              ; 956F b730bc
        STB    bonus_obj_y              ; 9572 f730be
        INC    bonus_obj_on             ; 9575 7c30b8   보너스 물건을 켠다
        ADDB   #$10                     ; 9578 cb10     점수는 $10 위
        TFR    D,U                      ; 957A 1f03     U = 점수 좌표
        LDA    #$04                     ; 957C 8604     점수 종류 4 = 1000점
        JSR    award_points             ; 957E bd96ea   점수를 띄운다
        LDD    #$4A70                   ; 9581 cc4a70   타일 $4A
        STD    bonus_obj_tile           ; 9584 fd30c0
        LDA    #$80                     ; 9587 8680     128프레임 동안 보인다
        STA    bonus_obj_time           ; 9589 b730ca
secret_room5_rts
        RTS                             ; 958C 39

* ---- secret_room6: 방 6에는 숨은 보너스가 없다
secret_room6
        RTS                             ; 958D 39

* ---- hip_bump: 주인공 상태 8. 옆에 앉은 학생을 엉덩이로 밀어 의자에서 떨어뜨린다 (방 0)
* X = 주인공, B = pad. 첫 프레임($19 카운터 0)에 모든 일을 하고 16프레임 동안 자세를 유지한다.
* 학생(U) 필드: +$15 생김새 종류, +$13 한 번에 밀리는 거리(16비트), +$20 떨어지는 X 한계, +$23 밀려남, +$24 점수를 이미 줌.
* 학생은 밀 때마다 조금씩 움직이고, 한계를 넘으면 의자에서 떨어진다.
* 점수는 책상 줄에 따라 다르고(뒤쪽 = 위쪽 줄이 높다) 학생마다 한 번뿐이다.
hip_bump
        LDA    <<9,X                    ; 958E a609     첫 프레임인가
        LBNE   hip_hold                 ; 9590 1026013a 자세 유지 중
        LDA    #$29                     ; 9594 8629     엉덩이를 내민 아래쪽 타일
        STA    <<-8,X                   ; 9596 a718
        LDA    #$21                     ; 9598 8621     위쪽 타일
        STA    <$20,X                   ; 959A a78820
        LDU    #$F804                   ; 959D cef804   왼쪽이면 X -8, Y +4
        LDA    #$10                     ; 95A0 8610     속성(색 0, 좌우 방향)
        BITB   #$01                     ; 95A2 c501     왼쪽 입력인가
        BNE    hip_pose                 ; 95A4 2605
        LDU    #$0804                   ; 95A6 ce0804   오른쪽이면 X +8, Y +4
        LDA    #$30                     ; 95A9 8630
hip_pose
        STU    sec_frames               ; 95AB ff31f9   X, Y 이동량을 한꺼번에 저장
        STA    <<-7,X                   ; 95AE a719     두 스프라이트의 속성
        STA    <$21,X                   ; 95B0 a78821
        LDA    <<-$0C,X                 ; 95B3 a614     학생 쪽으로 8픽셀 다가간다
        ADDA   sec_frames               ; 95B5 bb31f9
        STA    <<-$0C,X                 ; 95B8 a714     두 스프라이트의 X
        STA    <$1C,X                   ; 95BA a7881c
        JSR    snd_push_student         ; 95BD bdbcd0   엉덩이 미는 효과음 (사운드 4)
        LDA    <stage                   ; 95C0 9671     방 2에는
        CMPA   #$02                     ; 95C2 8102
        LBEQ   hip_check_desk           ; 95C4 102700e2 밀 학생이 없다
        JSR    find_student             ; 95C8 bdc5cf   가까운 학생을 찾아 U로
        LBCC   hip_check_desk           ; 95CB 102400db 없으면 헛동작
        LDA    <$23,U                   ; 95CF a6c823   이미 밀려난 학생이면
        LBNE   hip_check_desk           ; 95D2 102600d4 헛동작
        LDA    <$15,U                   ; 95D6 a6c815   학생의 생김새: 짝수 / 1 / 3
        BITA   #$01                     ; 95D9 8501
        BEQ    hip_type_even            ; 95DB 270e     짝수
        CMPA   #$03                     ; 95DD 8103     종류 3인가
        BEQ    hip_type3                ; 95DF 2705
        LDD    #$8BC8                   ; 95E1 cc8bc8   종류 1의 버티는 모양
        BRA    hip_push_pose            ; 95E4 2008
hip_type3
        LDD    #$CFD2                   ; 95E6 cccfd2   종류 3의 버티는 모양
        BRA    hip_push_pose            ; 95E9 2003
hip_type_even
        LDD    #$88C0                   ; 95EB cc88c0   짝수 종류의 버티는 모양
hip_push_pose
        STA    <<8,U                    ; 95EE a748     아래 타일
        STB    <$30,U                   ; 95F0 e7c830   위 타일
        LDA    #$0F                     ; 95F3 860f     15프레임 동안 이 모양을 유지
        STA    <<$0C,U                  ; 95F5 a74c
        LDA    <<9,U                    ; 95F7 a649     색만 남기고
        ANDA   #$0F                     ; 95F9 840f
        STA    <<9,U                    ; 95FB a749
        LDA    #$70                     ; 95FD 8670     방향 비트를 새로 넣는다
        LDB    <<-3,X                   ; 95FF e61d     오른쪽으로 미는가
        BEQ    hip_push_attr            ; 9601 2702
        LDA    #$50                     ; 9603 8650     왼쪽으로 밀 때의 속성
hip_push_attr
        ORA    <<9,U                    ; 9605 aa49
        STA    <<9,U                    ; 9607 a749
        STA    <$31,U                   ; 9609 a7c831   두 스프라이트 모두
        LDA    <<-3,X                   ; 960C a61d     미는 방향
        BNE    hip_push_left            ; 960E 2615
        LDD    <<4,U                    ; 9610 ec44     오른쪽으로 민다
        ADDD   <$13,U                   ; 9612 e3c813   학생별 이동 거리만큼
        STD    <<4,U                    ; 9615 ed44
        STD    <$2C,U                   ; 9617 edc82c   두 번째 스프라이트도
        SUBA   #$04                     ; 961A 8004     4픽셀 여유를 두고
        CMPA   <$20,U                   ; 961C a1c820   의자 끝을 넘었는가
        LBCS   hip_check_desk           ; 961F 10250087 아직 버틴다
        BRA    hip_knock_off            ; 9623 2011     떨어졌다
hip_push_left
        LDD    <<4,U                    ; 9625 ec44     왼쪽으로 민다
        SUBD   <$13,U                   ; 9627 a3c813
hip_push_left_set
        STD    <<4,U                    ; 962A ed44
        STD    <$2C,U                   ; 962C edc82c
        ADDA   #$04                     ; 962F 8b04     4픽셀 여유를 두고
        CMPA   <$20,U                   ; 9631 a1c820   의자 왼쪽 끝을 넘었는가
        BHI    hip_check_desk           ; 9634 2274     아직 버틴다
hip_knock_off
        LDA    <<-3,X                   ; 9636 a61d     떨어지는 방향을 기억
        STA    <$1A,U                   ; 9638 a7c81a
        LDD    #student_slide_path      ; 963B ccd8fb   떨어지는 움직임 데이터 $D8FB (X, Y 이동량 열)
        STD    <$1B,U                   ; 963E edc81b
        LDA    <$15,U                   ; 9641 a6c815   생김새에 따라 떨어진 모양을 고른다
        BITA   #$01                     ; 9644 8501
        BEQ    hip_fall_type_even       ; 9646 270e
        CMPA   #$03                     ; 9648 8103
        BEQ    hip_fall_type3           ; 964A 2705
        LDD    #$9A99                   ; 964C cc9a99   종류 1
        BRA    hip_fall_pose            ; 964F 2008
hip_fall_type3
        LDD    #$D1D0                   ; 9651 ccd1d0   종류 3
        BRA    hip_fall_pose            ; 9654 2003
hip_fall_type_even
        LDD    #$9291                   ; 9656 cc9291   짝수 종류
hip_fall_pose
        STA    <<8,U                    ; 9659 a748     아래 타일
        STB    <$30,U                   ; 965B e7c830   위 타일
        LDA    <<9,U                    ; 965E a649     색만 남기고
        ANDA   #$0F                     ; 9660 840f
        STA    <<9,U                    ; 9662 a749
        LDA    #$70                     ; 9664 8670     왼쪽으로 떨어질 때
        LDB    <<-3,X                   ; 9666 e61d     방향
        BNE    hip_fall_attr            ; 9668 2602
        LDA    #$50                     ; 966A 8650     오른쪽으로 떨어질 때 (버틸 때와 반대쪽을 본다)
hip_fall_attr
        ORA    <<9,U                    ; 966C aa49
        STA    <<9,U                    ; 966E a749
        STA    <$31,U                   ; 9670 a7c831   두 스프라이트 모두
        LDA    #$01                     ; 9673 8601     밀려났다. 당분간 다시 밀 수 없다
        STA    <$23,U                   ; 9675 a7c823
        STA    bump_flag                ; 9678 b7309a   ? 용도 미확인
        CLR    <$16,U                   ; 967B 6fc816   앉아 있음 표시를 지운다
        LDA    <visits_room0            ; 967E 968d     방 0에 들어온 횟수
        CMPA   #$02                     ; 9680 8102     두 번째 방문부터는 점수를 주지 않는다
        BCC    hip_fall_sound           ; 9682 2421
        LDA    <$24,U                   ; 9684 a6c824   이 학생으로 이미 점수를 받았으면
        BNE    hip_fall_sound           ; 9687 261c     다시 주지 않는다
        INC    <$24,U                   ; 9689 6cc824   받았다고 표시
        LDA    <<4,U                    ; 968C a644     점수 위치: 학생 머리 위
        LDB    <<6,U                    ; 968E e646
        ADDB   #$20                     ; 9690 cb20     32픽셀 위
        TFR    D,U                      ; 9692 1f03
        LDA    #$03                     ; 9694 8603     맨 윗줄은 종류 3 = 800점
        CMPB   #$80                     ; 9696 c180     점수 위치 Y로 줄을 구분
        BHI    hip_award                ; 9698 2208
        LDA    #$02                     ; 969A 8602     가운데 줄은 종류 2 = 600점
        CMPB   #$58                     ; 969C c158
        BHI    hip_award                ; 969E 2202
        LDA    #$01                     ; 96A0 8601     아랫줄은 종류 1 = 400점
hip_award
        JSR    award_points             ; 96A2 bd96ea
hip_fall_sound
        JSR    snd_knock_away           ; 96A5 bdbcd5   떨어지는 효과음 (사운드 5)
loc_96A8
        BRA    hip_step_back            ; 96A8 2005
hip_check_desk
        JSR    check_furniture          ; 96AA bd99d9   다가간 자리가 책상과 겹치는가
        BCC    hip_raise                ; 96AD 2411     겹치지 않으면 그대로
hip_step_back
        LDA    #$08                     ; 96AF 8608     왼쪽을 보면 오른쪽으로 8
        LDB    <<-3,X                   ; 96B1 e61d     방향
        CMPB   #$00                     ; 96B3 c100
        BNE    hip_back_x               ; 96B5 2602
        LDA    #$F8                     ; 96B7 86f8     오른쪽을 보면 왼쪽으로 8: 다가간 만큼 되돌린다
hip_back_x
        ADDA   <<-$0C,X                 ; 96B9 ab14
        STA    <<-$0C,X                 ; 96BB a714
        STA    <$1C,X                   ; 96BD a7881c   두 번째 스프라이트도
hip_raise
        LDA    <<-$0A,X                 ; 96C0 a616
        ADDA   sec_count                ; 96C2 bb31fa   몸을 4픽셀 올린다
        STA    <<-$0A,X                 ; 96C5 a716     새 높이를 쓴다
        ADDA   #$10                     ; 96C7 8b10     두 번째 스프라이트는 16픽셀 위
        STA    <$1E,X                   ; 96C9 a7881e
        BRA    hip_count                ; 96CC 2019
hip_hold
        CMPA   #$10                     ; 96CE 8110     16프레임이 지났는가
        BCS    hip_count                ; 96D0 2515     아직이면 세기만 한다
        LDB    <<-3,X                   ; 96D2 e61d     끝나면 걷는 모양으로
        LDU    #anim_player             ; 96D4 cedbdd   걷는 동작 표
        JSR    anim_set                 ; 96D7 bd6660
        CLR    <<-$0F,X                 ; 96DA 6f11     주인공 상태를 0(보통)으로
        LDA    <<-$0A,X                 ; 96DC a616
        SUBA   #$04                     ; 96DE 8004     올렸던 4픽셀을 되돌린다
        STA    <<-$0A,X                 ; 96E0 a716     새 높이를 쓴다
        ADDA   #$10                     ; 96E2 8b10     두 번째 스프라이트
        STA    <$1E,X                   ; 96E4 a7881e
hip_count
        INC    <<9,X                    ; 96E7 6c09     자세 유지 프레임 수
        RTS                             ; 96E9 39

* ---- award_points: 점수를 더하고 그 자리에 점수 글자를 128프레임 동안 띄운다
* A = 점수 종류, U = 좌표(상위 X, 하위 Y).
* 종류 0 = 200, 1 = 400, 2 = 600, 3 = 800, 4 = 1000, 5 = 1200, 6 = 1500, 7 = 5000, 8 = 2000, 9 = 3000, $0A = 100점 (작업 4의 표 $D1A2에서 확인).
* 글자는 sub6-sub8 세 자리를 돌려 쓴다. 자리가 없으면 점수만 더한다.
* sub8은 숨은 보너스 물건도 쓰므로, 점수를 먼저 띄우는 방 2에서는 글자와 물건이 같은 자리를 쓸 수 있다.
award_points
        PSHS   A                        ; 96EA 3402     점수 종류를 보관
        LDY    #popup_on                ; 96EC 108e3078 점수 글자 자리
        LDB    #$03                     ; 96F0 c603     3개
award_find
        LDA    ,Y                       ; 96F2 a6a4     비어 있는가
        BEQ    award_popup              ; 96F4 270a
        LEAY   <$20,Y                   ; 96F6 31a820   다음 자리
        DECB                            ; 96F9 5a
        BNE    award_find               ; 96FA 26f6
        PULS   B                        ; 96FC 3504     빈자리가 없다. 점수만 준다
        BRA    award_task               ; 96FE 201c
award_popup
        INC    ,Y                       ; 9700 6ca4     자리를 쓴다
        TFR    U,D                      ; 9702 1f30     좌표를 풀어
        STA    <<4,Y                    ; 9704 a724     X
        STB    <<6,Y                    ; 9706 e726     Y
        PULS   B                        ; 9708 3504     점수 종류
        TFR    B,A                      ; 970A 1f98
        LDU    #popup_tiles             ; 970C cedaa0   종류별 글자 타일
        LDA    A,U                      ; 970F a6c6
        STA    <<8,Y                    ; 9711 a728     타일
        LDA    #$70                     ; 9713 8670     속성 $70
        STA    <<9,Y                    ; 9715 a729
        LDA    #$80                     ; 9717 8680     128프레임 뒤에 사라진다
        STA    <$12,Y                   ; 9719 a7a812   남은 표시 시간
award_task
        INCB                            ; 971C 5c       작업 인자는 종류 + 1
        LDA    #$04                     ; 971D 8604     작업 4 = 점수 더하기
        JMP    post_task                ; 971F 7e6643

* ---- last_heart_students: 하트가 하나 남으면 밀려났던 학생들을 모두 다시 밀 수 있게 한다
* 매 프레임 불린다($BFE9). $31F6 = 이 방의 하트 수 + 1, $31F5 = 찾은 수 + 1 ($8D16에서 계산).
last_heart_students
        LDA    heart_goal               ; 9722 b631f6
        SUBA   rank_row                 ; 9725 b031f5   남은 하트 수
        CMPA   #$01                     ; 9728 8101     하나 남았을 때만
        BNE    last_heart_rts           ; 972A 2611
        LDB    #$09                     ; 972C c609     학생 9명
        LDU    #obj2_bumped             ; 972E ce2c93   학생의 +$23
last_heart_loop
        LDA    <<-$0D,U                 ; 9731 a653     +$16: 자리에 앉아 있는가
        BEQ    last_heart_next          ; 9733 2702
        CLR    ,U                       ; 9735 6fc4     다시 밀 수 있다
last_heart_next
        LEAU   <$38,U                   ; 9737 33c838   다음 학생
        DECB                            ; 973A 5a
        BNE    last_heart_loop          ; 973B 26f4
last_heart_rts
        RTS                             ; 973D 39

* ---- blink_and_mark: 물건을 깜박이게 하고 보너스 표시를 옮긴다
* 앞부분: 8프레임마다 방 4의 물건 5쌍 또는 방 5의 물건 1쌍의 색을 바꾼다.
* 뒷부분: 96프레임마다 보너스 표시(sub9, 타일 $27)를 하트 자리 가운데 하나로 옮긴다.
* 표시가 있는 자리의 하트를 주우면 200점이 아니라 1000점이다($9E3E, $9F04).
blink_and_mark
        LDA    <frame_lo                ; 973E 9622     8프레임에 한 번
        ANDA   #$07                     ; 9740 8407
        CMPA   #$07                     ; 9742 8107     마지막 프레임에서
        BNE    mark_check               ; 9744 2635
        LDA    mark_attr                ; 9746 b630e1   보너스 표시의 색도
        EORA   #$02                     ; 9749 8802     두 가지를 번갈아
        STA    mark_attr                ; 974B b730e1   새 속성을 쓴다
        LDU    #blink_items             ; 974E cedac7   색을 바꿀 물건 목록
        LDA    #$01                     ; 9751 8601     방 4는 색 비트 0
        STA    <tmp_50                  ; 9753 9750
        LDA    <stage                   ; 9755 9671
        CMPA   #$04                     ; 9757 8104     방 4인가
        BNE    blink_room5              ; 9759 2604
        LDB    #$05                     ; 975B c605     5쌍
        BRA    item_blink_loop          ; 975D 2008
blink_room5
        CMPA   #$05                     ; 975F 8105     방 5인가
        BNE    mark_check               ; 9761 2618
        LDB    #$01                     ; 9763 c601     1쌍
        INC    <tmp_50                  ; 9765 0c50     방 5는 색 비트 1
item_blink_loop
        LDY    ,U++                     ; 9767 10aec1   Y = 물건의 속성 주소
        LDA    ,Y                       ; 976A a6a4     첫 번째 스프라이트
        EORA   <tmp_50                  ; 976C 9850     색 비트를 뒤집는다
        STA    ,Y                       ; 976E a7a4
        LDA    <$28,Y                   ; 9770 a6a828   두 번째 스프라이트
        EORA   <tmp_50                  ; 9773 9850
        STA    <$28,Y                   ; 9775 a7a828
        DECB                            ; 9778 5a       다음 물건
        BNE    item_blink_loop          ; 9779 26ec
mark_check
        LDA    mark_timer               ; 977B b631fb   보너스 표시 카운터
        CMPA   #$60                     ; 977E 8160     96프레임이 지났는가
        BNE    mark_count               ; 9780 2648
        CLR    mark_timer               ; 9782 7f31fb   다시 센다
        LDA    <stage                   ; 9785 9671     복도(방 1, 3)에는 없다
        CMPA   #$01                     ; 9787 8101
        BEQ    mark_rts                 ; 9789 2742
        CMPA   #$03                     ; 978B 8103
        BEQ    mark_rts                 ; 978D 273e
        LDB    <loops_done              ; 978F d683     두 번째 회부터는
        BEQ    mark_table               ; 9791 2702
        ADDA   #$07                     ; 9793 8b07     표의 뒤쪽 7칸을 쓴다
mark_table
        LSLA                            ; 9795 48
        LDU    #mark_pos_tbl            ; 9796 cedaab   방별 하트 위치표
        LDU    A,U                      ; 9799 eec6     U = 이 방의 위치 8개
mark_next
        INC    mark_index               ; 979B 7c31fc   다음 자리
        LDA    mark_index               ; 979E b631fc   자리 번호
        CMPA   #$08                     ; 97A1 8108     8자리를 돌면
        BNE    mark_place               ; 97A3 2603
        CLR    mark_index               ; 97A5 7f31fc   처음으로
mark_place
        LDA    mark_index               ; 97A8 b631fc
        LSLA                            ; 97AB 48
        LDD    A,U                      ; 97AC ecc6     A = X, B = Y
        TSTA                            ; 97AE 4d
        BEQ    mark_next                ; 97AF 27ea     X가 0인 칸은 쓰지 않는 자리
        STA    mark_x                   ; 97B1 b730dc   표시의 X
        LDA    <stage                   ; 97B4 9671     방 4가 아니면
        CMPA   #$04                     ; 97B6 8104
        BEQ    mark_show                ; 97B8 2702
        SUBB   #$04                     ; 97BA c004     4픽셀 아래
mark_show
        STB    mark_y                   ; 97BC f730de   표시의 Y
        LDD    #$2770                   ; 97BF cc2770   타일 $27, 속성 $70
        STD    mark_tile                ; 97C2 fd30e0
        LDA    #$01                     ; 97C5 8601     표시를 켠다
        STA    mark_on                  ; 97C7 b730d8
mark_count
        INC    mark_timer               ; 97CA 7c31fb
mark_rts
        RTS                             ; 97CD 39

* ---- scene_dispatch: 주인공 상태 2. obj11과 함께 움직이는 짧은 장면의 7단계
* ? 주인공 상태를 2로 만드는 코드를 찾지 못했다. 쓰이지 않는 장면일 수 있다.
* 다른 루틴($C419, $C61B)은 상태 2일 때 붙잡힘 판정과 상대 처리를 건너뛴다.
scene_dispatch
        LDX    #obj0_ix                 ; 97CE 8e2c10   X = 주인공
        LDA    duo_step                 ; 97D1 b62bf8   장면 단계
        LDU    #scene_tbl               ; 97D4 cedad1   단계별 루틴
        LSLA                            ; 97D7 48       2바이트 항목
        JMP    [A,U]                    ; 97D8 6ed6
        RTS                             ; 97DA 39       닿지 않는 명령

* ---- scene_hide: 단계 0. 주인공을 숨기고 두 상대를 기절시켜 멈춘다
scene_hide
        CLR    <<-$10,X                 ; 97DB 6f10     주인공을 감춘다
        INC    duo_step                 ; 97DD 7c2bf8   다음 단계로
        LDU    #obj1_ix                 ; 97E0 ce2c48   첫 번째 상대
        LDA    #$FF                     ; 97E3 86ff     멈추는 시간을 최대로. stun이 다시 정한다
        STA    <<-$0D,U                 ; 97E5 a753
        LDA    <<-$0F,U                 ; 97E7 a651     이미 기절했으면 그대로
        CMPA   #$0A                     ; 97E9 810a
        BEQ    scene_hide_2             ; 97EB 2703
        JSR    knock_down               ; 97ED bdc93d   기절시킨다
scene_hide_2
        LDU    #obj13_ix                ; 97F0 ce2ee8   두 번째 상대
        LDA    #$FF                     ; 97F3 86ff     같은 처리
        STA    <<-$0D,U                 ; 97F5 a753
        LDA    <<-$0F,U                 ; 97F7 a651
        CMPA   #$0A                     ; 97F9 810a     이미 기절했으면 그대로
        BEQ    scene_freeze             ; 97FB 2703
        JSR    knock_down               ; 97FD bdc93d
scene_freeze
        INC    obj1_frozen              ; 9800 7c2c51   두 상대의 이동 처리를 멈춘다
        INC    obj13_frozen             ; 9803 7c2ef1
        RTS                             ; 9806 39

* ---- scene_appear: 단계 1. 32프레임 뒤 주인공과 obj11을 나란히 보여준다
scene_appear
        INC    duo_step_time            ; 9807 7c2bf9   프레임 수 +1
        LDA    duo_step_time            ; 980A b62bf9   단계 안의 프레임 수
        CMPA   #$20                     ; 980D 8120     32프레임 기다린다
        BCS    scene_appear_rts         ; 980F 2530
        LDU    #anim_player_scene       ; 9811 cedca7   장면용 동작
        LDB    #$01                     ; 9814 c601     아래쪽
        STB    <<-3,X                   ; 9816 e71d     방향을 바꾼다
        JSR    anim_set                 ; 9818 bd6660
        CLR    duo_step_time            ; 981B 7f2bf9   다음 단계의 시간을 0부터
        INC    duo_step                 ; 981E 7c2bf8   다음 단계로
        LDA    <<-$0C,X                 ; 9821 a614     obj11은 32픽셀 오른쪽
        ADDA   #$20                     ; 9823 8b20
        STA    obj11_x                  ; 9825 b72e6c   두 스프라이트의 X
        STA    obj11_x2                 ; 9828 b72e94
        LDA    <<-$0A,X                 ; 982B a616     높이는 8픽셀 아래
        SUBA   #$08                     ; 982D 8008
        STA    obj11_y                  ; 982F b72e6e   아래 스프라이트의 Y
        ADDA   #$10                     ; 9832 8b10     두 번째 스프라이트는 16픽셀 위
        STA    obj11_y2                 ; 9834 b72e96
        CLR    <obj11_joined            ; 9837 0f84     obj11 동행 표시를 끈다
        LDU    #obj11_scene_frames      ; 9839 cedb77   obj11의 동작
        STU    obj11_anim               ; 983C ff2e72
        INC    <<-$10,X                 ; 983F 6c10     주인공을 다시 보인다
scene_appear_rts
        RTS                             ; 9841 39

* ---- scene_wait: 단계 2. 160프레임 동안 제자리에서 움직인다
* $30과의 비교는 양쪽이 같은 곳으로 가므로 아무 효과가 없다.
scene_wait
        INC    duo_step_time            ; 9842 7c2bf9   프레임 수 +1
        LDA    duo_step_time            ; 9845 b62bf9   단계 안의 프레임 수
        CMPA   #$30                     ; 9848 8130     효과 없는 검사
        BNE    scene_wait_long          ; 984A 2602
        BRA    scene_wait_anim          ; 984C 2014
scene_wait_long
        CMPA   #$A0                     ; 984E 81a0     160프레임
        BCS    scene_wait_anim          ; 9850 2510
        LDU    #anim_player_scene       ; 9852 cedca7   다음은 왼쪽으로 걷는 동작
        LDB    #$02                     ; 9855 c602     방향 2 = 왼쪽
        STB    <<-3,X                   ; 9857 e71d
        JSR    anim_set                 ; 9859 bd6660   동작을 바꾼다
        CLR    duo_step_time            ; 985C 7f2bf9
        INC    duo_step                 ; 985F 7c2bf8   다음 단계
scene_wait_anim
        JSR    anim_step                ; 9862 bd6667
        RTS                             ; 9865 39

* ---- scene_walk_left: 단계 3, 5. 48프레임 동안 한 프레임에 1픽셀씩 왼쪽으로 걷는다
scene_walk_left
        INC    duo_step_time            ; 9866 7c2bf9   프레임 수 +1
        LDA    duo_step_time            ; 9869 b62bf9   단계 안의 프레임 수
        CMPA   #$30                     ; 986C 8130     48프레임
        BCS    scene_left_step          ; 986E 2511
        LDU    #anim_player_scene       ; 9870 cedca7   다음은 오른쪽으로 걷는 동작
        CLRB                            ; 9873 5f       방향 0 = 오른쪽
        STB    <<-3,X                   ; 9874 e71d
        JSR    anim_set                 ; 9876 bd6660   동작을 바꾼다
        CLR    duo_step_time            ; 9879 7f2bf9
        INC    duo_step                 ; 987C 7c2bf8   다음 단계
        BRA    scene_left_rts           ; 987F 2008
scene_left_step
        DEC    <<-$0C,X                 ; 9881 6a14     두 스프라이트를 1픽셀 왼쪽으로
        DEC    <$1C,X                   ; 9883 6a881c
        JSR    anim_step                ; 9886 bd6667   걷는 그림을 진행
scene_left_rts
        RTS                             ; 9889 39

* ---- scene_walk_right: 단계 4. 96프레임 동안 오른쪽으로 걷는다
scene_walk_right
        INC    duo_step_time            ; 988A 7c2bf9   프레임 수 +1
        LDA    duo_step_time            ; 988D b62bf9   단계 안의 프레임 수
        CMPA   #$60                     ; 9890 8160     96프레임
        BCS    scene_right_step         ; 9892 2512
        LDU    #anim_player_scene       ; 9894 cedca7   다음은 다시 왼쪽
        LDB    #$02                     ; 9897 c602     방향 2 = 왼쪽
        STB    <<-3,X                   ; 9899 e71d
        JSR    anim_set                 ; 989B bd6660   동작을 바꾼다
        CLR    duo_step_time            ; 989E 7f2bf9
        INC    duo_step                 ; 98A1 7c2bf8   다음 단계
        BRA    scene_right_rts          ; 98A4 2008
scene_right_step
        INC    <<-$0C,X                 ; 98A6 6c14     두 스프라이트를 1픽셀 오른쪽으로
        INC    <$1C,X                   ; 98A8 6c881c
        JSR    anim_step                ; 98AB bd6667   걷는 그림을 진행
scene_right_rts
        RTS                             ; 98AE 39

* ---- scene_end: 단계 6. 보통 상태로 돌아간다. obj11이 주인공 곁에 붙는다
scene_end
        LDU    #anim_player             ; 98AF cedbdd   걷는 동작, 아래쪽
        LDB    #$01                     ; 98B2 c601
        STB    <<-3,X                   ; 98B4 e71d
        JSR    anim_set                 ; 98B6 bd6660   동작을 바꾼다
        CLR    duo_step_time            ; 98B9 7f2bf9   장면 변수를 비운다
        CLR    duo_step                 ; 98BC 7f2bf8
        INC    <obj11_joined            ; 98BF 0c84     obj11 동행 표시 (다음 방 준비 $7A8A가 본다)
        LDU    #obj11_ix                ; 98C1 ce2e78   U = obj11
        LDA    <<-$0C,X                 ; 98C4 a614     obj11은 주인공보다 8픽셀 오른쪽
        ADDA   #$08                     ; 98C6 8b08
        STA    <<-$0C,U                 ; 98C8 a754     새 위치
        STA    <$1C,U                   ; 98CA a7c81c   두 번째 스프라이트도
        LDA    <<-$0A,X                 ; 98CD a616     2픽셀 위
        ADDA   #$02                     ; 98CF 8b02
        STA    <<-$0A,U                 ; 98D1 a756     새 높이
        ADDA   #$10                     ; 98D3 8b10     두 번째 스프라이트는 16픽셀 위
        STA    <$1E,U                   ; 98D5 a7c81e
        CLR    obj1_frozen              ; 98D8 7f2c51   두 상대를 다시 움직이게 한다
        CLR    obj13_frozen             ; 98DB 7f2ef1
        CLR    obj3_on                  ; 98DE 7f2ca8   ? obj3을 없앤다
        LDA    <secret_flags            ; 98E1 9691     장면을 끝냈다고 표시
        ORA    #$40                     ; 98E3 8a40
        STA    <secret_flags            ; 98E5 9791
        CLR    <<-$0F,X                 ; 98E7 6f11     주인공 상태를 보통으로
        RTS                             ; 98E9 39
