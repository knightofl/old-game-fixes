* enemy_corridor.asm - $B42B 부터

* ---- corridor1_obj1: 방 1에서 obj1이 주인공을 쫓는다
* 복도는 구간 번호(+2)로 나뉜다: 0 가운데 층, 1-4 층을 잇는 통로, 5 아래층, 6 위층.
* 방향은 조이스틱 비트(1 왼쪽, 2 오른쪽, 4 위, 8 아래)로 +$18에 둔다. 구간별 루틴이 새 방향을 B로 돌려준다.
corridor1_obj1
        LDX    #obj1_ix                 ; B42B 8e2c48
        TST    <<-$10,X                 ; B42E 6d10     없는 객체
        BEQ    corridor1_none           ; B430 2757
        LDA    <<-$0F,X                 ; B432 a611
        CMPA   #$0A                     ; B434 810a     쓰러진 상태
        LBEQ   enemy_down               ; B436 1027fbde 일어나기 처리
        LDA    <<3,X                    ; B43A a603     +$13 = 잠시 멈춤
        BEQ    corridor1_decide         ; B43C 2707     멈춤이 아니면 방향 결정으로
        DEC    <<4,X                    ; B43E 6a04     멈춤 시간
        BNE    corridor1_obj1_ret       ; B440 2602     아직 머뭇거리는 중
        CLR    <<3,X                    ; B442 6f03     다시 움직인다
corridor1_obj1_ret
        RTS                             ; B444 39
corridor1_decide
        DEC    <<-$0D,X                 ; B445 6a13     방향 결정까지 남은 프레임
        BNE    corridor1_walk           ; B447 263b     가던 대로
        LDA    #$0C                     ; B449 860c     12프레임마다
        STA    <<-$0D,X                 ; B44B a713
        LDU    #corridor1_obj1_tbl      ; B44D cef261   구간별 방향 결정
        LDY    #obj0_ix                 ; B450 108e2c10 목표 = 주인공
        LDA    <<8,X                    ; B454 a608     이전 방향 보관
        PSHS   A                        ; B456 3402
        LDA    <<-$0E,X                 ; B458 a612     추적자가 있는 구간
        LSLA                            ; B45A 48
        JSR    [A,U]                    ; B45B add6
        PULS   A                        ; B45D 3502
        BITA   #$0C                     ; B45F 850c     원래 위아래로 가던 중이면 그대로
        BNE    corridor1_turn           ; B461 2617     머뭇거리지 않는다
        BITB   #$0C                     ; B463 c50c     새로 위아래로 꺾는가
        BEQ    corridor1_turn           ; B465 2713     좌우로 가는 것이면 바로
        PSHS   B                        ; B467 3404
        LDB    #$02                     ; B469 c602     항목 2 = 꺾기 전에 머뭇거리는 시간
        LDY    #level_tbl_corridor      ; B46B 108eefa0 복도의 난이도 표
        JSR    level_param              ; B46F bdadbf
        STB    <<4,X                    ; B472 e704     멈출 시간
        PULS   B                        ; B474 3504
        LDA    #$01                     ; B476 8601     멈춤 시작
        STA    <<3,X                    ; B478 a703
corridor1_turn
        STB    <<8,X                    ; B47A e708     새 방향 비트
        JSR    turn_on_stairs           ; B47C bd8327   방향이 바뀌었는가(C = 1)
        BCC    corridor1_walk           ; B47F 2403     그림은 그대로
        JSR    set_walk_anim            ; B481 bd7d6b   새 방향의 그림
corridor1_walk
        LDB    <<8,X                    ; B484 e608     지금 방향 비트
        JSR    stairs_room1_move        ; B486 bd80ad   방 1의 구간 규칙으로 이동
corridor1_none
        RTS                             ; B489 39

* ---- corridor1_sec0: 추적자가 구간 0(Y = $52/$5C의 두 줄)에 있을 때
* 주인공이 다른 구간에 있으면 ($28,$5C)까지 가서 왼쪽 끝의 통로로 내려간다.
corridor1_sec0
        LDU    #r1_mid_limits           ; B48A ceda58   구간 0의 두 줄과 막힌 곳
        LDA    <<-$0E,Y                 ; B48D a632     주인공의 구간
        BEQ    two_lane_chase           ; B48F 2757     같은 구간이면 두 줄 위의 추적
corridor1_sec0_exit
        LDA    <<-$0A,X                 ; B491 a616
        CMPA   #$5C                     ; B493 815c     위쪽 줄에 있는가
        BNE    corridor1_sec0_goto      ; B495 2611     아니면 통로 앞까지 간다
        LDA    <<-$0C,X                 ; B497 a614
        CMPA   #$28                     ; B499 8128     왼쪽 끝 가까이인가
        BHI    corridor1_sec0_goto      ; B49B 220b     멀면 통로 앞까지 간다
        CMPA   #$1E                     ; B49D 811e     X = $1E가 통로 입구
        BHI    corridor1_sec0_left      ; B49F 2204     입구 전이면 더 왼쪽으로
        LDB    #$08                     ; B4A1 c608     아래로
        BRA    corridor1_sec0_ret       ; B4A3 2002
corridor1_sec0_left
        LDB    #$01                     ; B4A5 c601     왼쪽으로
corridor1_sec0_ret
        RTS                             ; B4A7 39

* $2960을 객체+$10으로 보고 -$0C/-$0A 자리($2954, $2956)에 가상 목표 좌표를 넣는다.
corridor1_sec0_goto
        LDY    #text_color              ; B4A8 108e2960 가상 목표
        LDD    #$285C                   ; B4AC cc285c   통로 앞 ($28,$5C)
        STA    <<-$0C,Y                 ; B4AF a734
        STB    <<-$0A,Y                 ; B4B1 e736
        BRA    two_lane_chase           ; B4B3 2033     두 줄 위의 추적으로

* ---- corridor1_sec1: 구간 1(세로 통로)
corridor1_sec1
        LDA    <<-$0E,Y                 ; B4B5 a632     주인공의 구간
        CMPA   #$01                     ; B4B7 8101
        LBEQ   toward_y                 ; B4B9 102701e7 같은 구간이면 위아래로 추적
        BCS    corridor1_sec1_up        ; B4BD 2503     주인공이 구간 0
        LDB    #$08                     ; B4BF c608     더 먼 구간이면 아래로
        RTS                             ; B4C1 39
corridor1_sec1_up
        LDA    <<-$0A,X                 ; B4C2 a616
        CMPA   #$5A                     ; B4C4 815a     구간 0 높이에 닿았는가
        BCS    corridor1_sec1_climb     ; B4C6 2503
        LDB    #$02                     ; B4C8 c602     오른쪽으로 나간다
        RTS                             ; B4CA 39
corridor1_sec1_climb
        LDB    #$04                     ; B4CB c604     아직이면 위로
        RTS                             ; B4CD 39

* ---- corridor1_sec2: 구간 2(가로 통로). 주인공의 구간 번호가 크면 오른쪽, 작으면 왼쪽
corridor1_sec2
        LDA    <<-$0E,Y                 ; B4CE a632     주인공의 구간
        CMPA   #$02                     ; B4D0 8102
        LBEQ   toward_x                 ; B4D2 102701c2 같은 구간이면 좌우로 추적
corridor1_by_section
        BCS    corridor1_by_section_left ; B4D6 2503
        LDB    #$02                     ; B4D8 c602     번호가 큰 구간은 오른쪽
        RTS                             ; B4DA 39
corridor1_by_section_left
        LDB    #$01                     ; B4DB c601     작은 구간은 왼쪽
        RTS                             ; B4DD 39

* ---- corridor1_sec3: 구간 3. 구간 2와 같은 규칙
corridor1_sec3
        LDA    <<-$0E,Y                 ; B4DE a632     주인공의 구간
        CMPA   #$03                     ; B4E0 8103
        LBEQ   toward_x                 ; B4E2 102701b2 같은 구간이면 좌우로 추적
        BRA    corridor1_by_section     ; B4E6 20ee

* ---- two_lane_chase: 가로로 긴 두 줄 복도에서 목표 객체(레지스터 Y)를 쫓는다
* U = 구간 표 {윗줄 Y, 아랫줄 Y, 막힌 곳 왼쪽 X, 오른쪽 X, 막힌 곳을 지날 수 있는 줄의 Y}. 결과 B = 방향 비트.
two_lane_chase
        LDA    <<-$0A,X                 ; B4E8 a616     자기 Y
        CMPA   ,U                       ; B4EA a1c4     윗줄 위에 있는가
        BEQ    two_lane_on_lane         ; B4EC 2707
        CMPA   <<1,U                    ; B4EE a141     아랫줄 위에 있는가
        BEQ    two_lane_on_lane         ; B4F0 2703
        LDB    <<8,X                    ; B4F2 e608     줄을 바꾸는 중이면 그대로
        RTS                             ; B4F4 39
two_lane_on_lane
        LDA    <<-$0C,X                 ; B4F5 a614     목표와의 가로 거리
        SUBA   <<-$0C,Y                 ; B4F7 a034
        BCC    two_lane_near            ; B4F9 2401
        NEGA                            ; B4FB 40
two_lane_near
        CMPA   #$08                     ; B4FC 8108     8픽셀 안이면 줄을 바꾼다
        BHI    two_lane_far             ; B4FE 222d     멀면 줄을 가려서 간다
        BRA    change_lane_here         ; B500 2027

* 참조가 없는 코드 ($B502-$B510): 세로 차이가 5 미만이면 좌우로 가고 아니면 줄을 바꾸는 검사
        LDA    <<-$0A,X                 ; B502 a616
        TFR    A,B                      ; B504 1f89
        SUBA   <<-$0A,Y                 ; B506 a036     목표와의 세로 거리
        BCC    two_lane_unused_cmp      ; B508 2401
        NEGA                            ; B50A 40
two_lane_unused_cmp
        CMPA   #$05                     ; B50B 8105     거의 같은 높이
        LBCS   toward_x                 ; B50D 10250187
change_lane
        CMPB   ,U                       ; B511 e1c4     윗줄인가
        BNE    change_lane_up           ; B513 260a
        JSR    check_lane_down          ; B515 bd83c4   지금 자리에서 내려갈 수 있는가
        LBCS   toward_x                 ; B518 1025017c 없으면 좌우로
        LDB    #$08                     ; B51C c608     아래로
        RTS                             ; B51E 39
change_lane_up
        JSR    check_lane_up            ; B51F bd83e0   올라갈 수 있는가
        LBCS   toward_x                 ; B522 10250172 없으면 좌우로
        LDB    #$04                     ; B526 c604     위로
        RTS                             ; B528 39
change_lane_here
        LDB    <<-$0A,X                 ; B529 e616     B = 지금 줄
        BRA    change_lane              ; B52B 20e4
two_lane_far
        LDB    <<-$0A,X                 ; B52D e616
        CMPB   <<4,U                    ; B52F e144     막힌 곳을 지날 수 있는 줄이면
        LBEQ   toward_x                 ; B531 10270163 그대로 좌우로
        LDA    <<3,U                    ; B535 a643     막힌 곳의 가운데 X
        SUBA   <<2,U                    ; B537 a042     막힌 곳의 폭
        LSRA                            ; B539 44       절반
        ADDA   <<2,U                    ; B53A ab42
        CMPA   <<-$0C,X                 ; B53C a114     자기가 가운데보다 왼쪽인가
        BHI    two_lane_far_left        ; B53E 2208
        CMPA   <<-$0C,Y                 ; B540 a134     목표도 오른쪽이면
        LBCS   toward_x                 ; B542 10250152 막힌 곳을 건널 일이 없다
        BRA    change_lane              ; B546 20c9     건너야 하면 줄을 바꾼다
two_lane_far_left
        CMPA   <<-$0C,Y                 ; B548 a134     목표도 왼쪽이면
        LBHI   toward_x                 ; B54A 1022014a 그대로 좌우로
        BRA    change_lane              ; B54E 20c1     건너야 하면 줄을 바꾼다

* ---- corridor1_sec4: 구간 4. 규칙은 구간 2, 3과 같다
corridor1_sec4
        LDA    <<-$0E,Y                 ; B550 a632     주인공의 구간
        CMPA   #$04                     ; B552 8104
        LBEQ   toward_x                 ; B554 10270140 같은 구간이면 좌우로 추적
        JMP    corridor1_by_section     ; B558 7eb4d6

* ---- corridor1_sec5: 구간 5(Y = $0A/$12의 두 줄). 주인공이 위쪽 구간에 있으면 통로로 돌아간다
corridor1_sec5
        LDU    #r1_bottom_limits        ; B55B ceda5d   구간 5의 표
        LDA    <<-$0E,Y                 ; B55E a632     주인공의 구간
        CMPA   #$05                     ; B560 8105
        LBEQ   two_lane_chase           ; B562 1027ff82 같은 구간이면 두 줄 추적
corridor1_sec5_other
        BCS    corridor1_sec5_exit      ; B566 2502     앞쪽 구간이면 통로로
        CLRB                            ; B568 5f       구간 6이면 길이 이어지지 않아 멈춘다
        RTS                             ; B569 39
corridor1_sec5_exit
        LDA    <<-$0A,X                 ; B56A a616
        CMPA   #$12                     ; B56C 8112     윗줄에 있는가
        BNE    corridor1_sec5_goto      ; B56E 2609     아니면 통로 앞까지 간다
        LDA    <<-$0C,X                 ; B570 a614
        CMPA   #$75                     ; B572 8175     통로 입구의 오른쪽인가
        BCS    corridor1_sec5_goto      ; B574 2503     입구를 지나쳤으면 돌아간다
        LDB    #$01                     ; B576 c601     왼쪽으로 통로에 들어간다
        RTS                             ; B578 39
corridor1_sec5_goto
        LDY    #text_color              ; B579 108e2960 가상 목표
        LDD    #$9012                   ; B57D cc9012   통로 앞 ($90,$12)
        STA    <<-$0C,Y                 ; B580 a734
        STB    <<-$0A,Y                 ; B582 e736
        JMP    two_lane_chase           ; B584 7eb4e8   거기까지 두 줄 추적

* ---- corridor1_sec6: 구간 6(Y = $9A/$A4). 같은 구간일 때만 쫓는다
corridor1_sec6
        LDU    #r1_top_limits           ; B587 ceda62   구간 6의 표
        LDA    <<-$0E,Y                 ; B58A a632     주인공의 구간
        CMPA   #$06                     ; B58C 8106
        LBEQ   two_lane_chase           ; B58E 1027ff56 두 줄 추적
        CLRB                            ; B592 5f       다른 구간이면 제자리
        RTS                             ; B593 39

* ---- corridor3_obj1: 방 3에서 obj1이 주인공을 쫓는다 (corridor1_obj1과 같은 구조)
* 구간: 0 위층, 1-4 통로, 5 가운데 층, 6 아래층.
corridor3_obj1
        LDX    #obj1_ix                 ; B594 8e2c48
        TST    <<-$10,X                 ; B597 6d10     없는 객체
        BEQ    corridor3_none           ; B599 2755
        LDA    <<-$0F,X                 ; B59B a611
        CMPA   #$0A                     ; B59D 810a     쓰러진 상태
        LBEQ   enemy_down               ; B59F 1027fa75 일어나기 처리
        LDA    <<3,X                    ; B5A3 a603     잠시 멈춤
        BEQ    corridor3_decide         ; B5A5 2707     멈춤이 아니면 방향 결정으로
        DEC    <<4,X                    ; B5A7 6a04     멈춤 시간
        BNE    corridor3_obj1_ret       ; B5A9 2602     아직 머뭇거리는 중
        CLR    <<3,X                    ; B5AB 6f03     다시 움직인다
corridor3_obj1_ret
        RTS                             ; B5AD 39
corridor3_decide
        DEC    <<-$0D,X                 ; B5AE 6a13
        BNE    corridor3_keep           ; B5B0 263f     가던 대로
        LDA    #$0C                     ; B5B2 860c     12프레임마다 방향 결정
        STA    <<-$0D,X                 ; B5B4 a713
        LDU    #corridor3_obj1_tbl      ; B5B6 cef26f   구간별 방향 결정
        LDY    #obj0_ix                 ; B5B9 108e2c10 목표 = 주인공
        LDA    <<8,X                    ; B5BD a608     이전 방향 보관
        PSHS   A                        ; B5BF 3402
        LDA    <<-$0E,X                 ; B5C1 a612     추적자가 있는 구간
        LSLA                            ; B5C3 48
        JSR    [A,U]                    ; B5C4 add6
        PULS   A                        ; B5C6 3502
        BITA   #$0C                     ; B5C8 850c     원래 위아래로 가던 중이면 그대로
        BNE    corridor3_turn           ; B5CA 2617     머뭇거리지 않는다
        BITB   #$0C                     ; B5CC c50c     새로 위아래로 꺾는가
        BEQ    corridor3_turn           ; B5CE 2713     좌우로 가는 것이면 바로
        PSHS   B                        ; B5D0 3404
        LDB    #$02                     ; B5D2 c602     항목 2 = 머뭇거리는 시간
        LDY    #level_tbl_corridor      ; B5D4 108eefa0 복도의 난이도 표
        JSR    level_param              ; B5D8 bdadbf
        STB    <<4,X                    ; B5DB e704     멈출 시간
        PULS   B                        ; B5DD 3504
        LDA    #$01                     ; B5DF 8601     멈춤 시작
        STA    <<3,X                    ; B5E1 a703
corridor3_turn
        STB    <<8,X                    ; B5E3 e708     새 방향 비트
        JSR    turn_on_stairs           ; B5E5 bd8327   방향이 바뀌었는가(C = 1)
        BCC    corridor3_walk           ; B5E8 2403     그림은 그대로
        JSR    set_walk_anim            ; B5EA bd7d6b   새 방향의 그림
corridor3_walk
        JSR    stairs_room3_move        ; B5ED bd82ff   방 3의 구간 규칙으로 이동
corridor3_none
        RTS                             ; B5F0 39
corridor3_keep
        LDB    <<8,X                    ; B5F1 e608     결정하지 않는 프레임은 가던 대로
        JMP    stairs_room3_move        ; B5F3 7e82ff

* ---- corridor3_sec0: 구간 0(Y = $9A/$A4). 다른 구간의 주인공은 오른쪽 끝 통로로 쫓는다
corridor3_sec0
        LDU    #r3_top_limits           ; B5F6 ceda49   구간 0의 표
        LDA    <<-$0E,Y                 ; B5F9 a632     주인공의 구간
        LBEQ   two_lane_chase           ; B5FB 1027fee9 같은 구간이면 두 줄 추적
corridor3_sec0_exit
        LDA    <<-$0A,X                 ; B5FF a616
        CMPA   #$A4                     ; B601 81a4     윗줄에 있는가
        BNE    corridor3_sec0_goto      ; B603 2611     아니면 통로 앞까지 간다
        LDA    <<-$0C,X                 ; B605 a614
        CMPA   #$D8                     ; B607 81d8     오른쪽 끝 가까이인가
        BCS    corridor3_sec0_goto      ; B609 250b     멀면 통로 앞까지 간다
        CMPA   #$E1                     ; B60B 81e1     X = $E1이 통로 입구
        BCS    corridor3_sec0_right     ; B60D 2504     입구 전이면 더 오른쪽으로
        LDB    #$08                     ; B60F c608     아래로
        BRA    corridor3_sec0_ret       ; B611 2002
corridor3_sec0_right
        LDB    #$02                     ; B613 c602     오른쪽으로
corridor3_sec0_ret
        RTS                             ; B615 39
corridor3_sec0_goto
        LDY    #text_color              ; B616 108e2960 가상 목표
        LDD    #$D8A4                   ; B61A ccd8a4   통로 앞 ($D8,$A4)
        STA    <<-$0C,Y                 ; B61D a734
        STB    <<-$0A,Y                 ; B61F e736
        JMP    two_lane_chase           ; B621 7eb4e8   거기까지 두 줄 추적

* ---- corridor3_sec1: 구간 1(세로 통로)
corridor3_sec1
        LDA    <<-$0E,Y                 ; B624 a632     주인공의 구간
        CMPA   #$01                     ; B626 8101
        LBEQ   toward_y                 ; B628 10270078 같은 구간이면 위아래로 추적
        BCS    corridor3_sec1_up        ; B62C 2503     구간 0에 있으면 위로
        LDB    #$08                     ; B62E c608     더 먼 구간이면 아래로
        RTS                             ; B630 39
corridor3_sec1_up
        LDA    <<-$0A,X                 ; B631 a616
        CMPA   #$A2                     ; B633 81a2     구간 0 높이에 닿았는가
        BCS    corridor3_sec1_climb     ; B635 2503
        LDB    #$01                     ; B637 c601     왼쪽으로 나간다
        RTS                             ; B639 39
corridor3_sec1_climb
        LDB    #$04                     ; B63A c604     아직이면 위로
        RTS                             ; B63C 39

* ---- corridor3_sec2: 구간 2(가로 통로). 방 1과 반대로 번호가 큰 구간이 왼쪽이다
corridor3_sec2
        LDA    <<-$0E,Y                 ; B63D a632     주인공의 구간
        CMPA   #$02                     ; B63F 8102
        LBEQ   toward_x                 ; B641 10270053 같은 구간이면 좌우로 추적
corridor3_by_section
        BCS    corridor3_by_section_right ; B645 2503
        LDB    #$01                     ; B647 c601     번호가 큰 구간은 왼쪽
        RTS                             ; B649 39
corridor3_by_section_right
        LDB    #$02                     ; B64A c602     작은 구간은 오른쪽
        RTS                             ; B64C 39

* ---- corridor3_sec3: 구간 3. 구간 2와 같은 규칙
corridor3_sec3
        LDA    <<-$0E,Y                 ; B64D a632     주인공의 구간
        CMPA   #$03                     ; B64F 8103
        LBEQ   toward_x                 ; B651 10270043 같은 구간이면 좌우로 추적
        BRA    corridor3_by_section     ; B655 20ee

* ---- corridor3_sec4: 구간 4. 구간 2와 같은 규칙
corridor3_sec4
        LDA    <<-$0E,Y                 ; B657 a632     주인공의 구간
        CMPA   #$04                     ; B659 8104
        BEQ    toward_x                 ; B65B 273b     같은 구간이면 좌우로 추적
        BRA    corridor3_by_section     ; B65D 20e6

* ---- corridor3_sec5: 구간 5(Y = $52/$5A)
corridor3_sec5
        LDU    #r3_mid_limits           ; B65F ceda4e   구간 5의 표
        LDA    <<-$0E,Y                 ; B662 a632     주인공의 구간
        CMPA   #$05                     ; B664 8105
        LBEQ   two_lane_chase           ; B666 1027fe7e 같은 구간이면 두 줄 추적
corridor3_sec5_other
        BCS    corridor3_sec5_exit      ; B66A 2502     앞쪽 구간이면 통로로
        CLRB                            ; B66C 5f       구간 6이면 제자리
        RTS                             ; B66D 39
corridor3_sec5_exit
        LDA    <<-$0A,X                 ; B66E a616
        CMPA   #$5A                     ; B670 815a     윗줄에 있는가
        BNE    corridor3_sec5_goto      ; B672 2609     아니면 통로 앞까지 간다
        LDA    <<-$0C,X                 ; B674 a614
        CMPA   #$8A                     ; B676 818a     통로 입구의 왼쪽인가
        BHI    corridor3_sec5_goto      ; B678 2203     입구를 지나쳤으면 돌아간다
        LDB    #$02                     ; B67A c602     오른쪽으로 통로에 들어간다
        RTS                             ; B67C 39
corridor3_sec5_goto
        LDY    #text_color              ; B67D 108e2960 가상 목표
        LDD    #$705A                   ; B681 cc705a   통로 앞 ($70,$5A)
        STA    <<-$0C,Y                 ; B684 a734
        STB    <<-$0A,Y                 ; B686 e736
        JMP    two_lane_chase           ; B688 7eb4e8   거기까지 두 줄 추적

* ---- corridor3_sec6: 구간 6(Y = $0A/$12). 같은 구간일 때만 쫓는다
corridor3_sec6
        LDU    #r3_bottom_limits        ; B68B ceda53   구간 6의 표
        LDA    <<-$0E,Y                 ; B68E a632     주인공의 구간
        CMPA   #$06                     ; B690 8106
        LBEQ   two_lane_chase           ; B692 1027fe52 두 줄 추적
        CLRB                            ; B696 5f       다른 구간이면 제자리
        RTS                             ; B697 39

* ---- toward_x: 목표 객체(레지스터 Y)가 있는 쪽의 좌우 방향 비트를 B로
toward_x
        LDA    <<-$0C,Y                 ; B698 a634     목표 X
        CMPA   <<-$0C,X                 ; B69A a114
        BHI    toward_x_right           ; B69C 2203
        LDB    #$01                     ; B69E c601     왼쪽
        RTS                             ; B6A0 39
toward_x_right
        LDB    #$02                     ; B6A1 c602     오른쪽
        RTS                             ; B6A3 39

* ---- toward_y: 목표 객체(레지스터 Y)가 있는 쪽의 상하 방향 비트를 B로
toward_y
        LDA    <<-$0A,Y                 ; B6A4 a636     목표 Y
        CMPA   <<-$0A,X                 ; B6A6 a116
        BHI    toward_y_up              ; B6A8 2203
        LDB    #$08                     ; B6AA c608     아래
        RTS                             ; B6AC 39
toward_y_up
        LDB    #$04                     ; B6AD c604     위
        RTS                             ; B6AF 39

* ---- corridor1_obj13: 방 1의 두 번째 추적자. 방에 들어오고 $20프레임쯤 뒤에 움직이기 시작하고, 매 프레임 방향을 정한다
corridor1_obj13
        LDX    #obj13_ix                ; B6B0 8e2ee8
        TST    <<-$10,X                 ; B6B3 6d10     없는 객체
        BEQ    corridor1_obj13_none     ; B6B5 274b
        LDA    <<-$0F,X                 ; B6B7 a611
        CMPA   #$0A                     ; B6B9 810a     쓰러진 상태
        LBEQ   enemy_down               ; B6BB 1027f959 일어나기 처리
        LDA    <<$0C,X                  ; B6BF a60c     출발을 늦추는 카운터
        CMPA   #$20                     ; B6C1 8120
        BHI    corridor1_obj13_go       ; B6C3 2203     기다림이 끝났다
        INC    <<$0C,X                  ; B6C5 6c0c     아직 기다리는 중
        RTS                             ; B6C7 39
corridor1_obj13_go
        LDA    <<3,X                    ; B6C8 a603     잠시 멈춤
        BEQ    corridor1_obj13_decide   ; B6CA 2707     멈춤이 아니면 방향 결정으로
        DEC    <<4,X                    ; B6CC 6a04     멈춤 시간
        BNE    corridor1_obj13_ret      ; B6CE 2602
        CLR    <<3,X                    ; B6D0 6f03     다시 움직인다
corridor1_obj13_ret
        RTS                             ; B6D2 39
corridor1_obj13_decide
        LDY    #obj0_ix                 ; B6D3 108e2c10 목표 = 주인공
        LDU    #corridor1_obj13_tbl     ; B6D7 cef27d   obj13 전용 구간별 루틴
        LDA    <<8,X                    ; B6DA a608     이전 방향 보관
        PSHS   A                        ; B6DC 3402
        LDA    <<-$0E,X                 ; B6DE a612     추적자가 있는 구간
        LSLA                            ; B6E0 48
        JSR    [A,U]                    ; B6E1 add6
        PULS   A                        ; B6E3 3502
        BITA   #$0C                     ; B6E5 850c     원래 위아래로 가던 중이면 그대로
        BNE    corridor1_obj13_turn     ; B6E7 260a     머뭇거리지 않는다
        BITB   #$0C                     ; B6E9 c50c     새로 위아래로 꺾는가
        BEQ    corridor1_obj13_turn     ; B6EB 2706
        LDA    #$20                     ; B6ED 8620     꺾기 전에 $20프레임 멈춘다
        STA    <<4,X                    ; B6EF a704
        STA    <<3,X                    ; B6F1 a703     멈춤 시작
corridor1_obj13_turn
        STB    <<8,X                    ; B6F3 e708     새 방향 비트
        JSR    turn_on_stairs           ; B6F5 bd8327   방향이 바뀌었는가(C = 1)
        BCC    corridor1_obj13_walk     ; B6F8 2403     그림은 그대로
        JSR    set_walk_anim            ; B6FA bd7d6b   새 방향의 그림
corridor1_obj13_walk
        LDB    <<8,X                    ; B6FD e608
        JSR    stairs_room1_move        ; B6FF bd80ad   방 1의 구간 규칙으로 이동
corridor1_obj13_none
        RTS                             ; B702 39
