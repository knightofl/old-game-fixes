* enemy_corridor.asm - $B405 부터

* ---- corridor1_obj1: 방 1에서 obj1이 주인공을 쫓는다
* 복도는 구간 번호(+2)로 나뉜다: 0 가운데 층, 1-4 층을 잇는 통로, 5 아래층, 6 위층.
* 방향은 조이스틱 비트(1 왼쪽, 2 오른쪽, 4 위, 8 아래)로 +$18에 둔다. 구간별 루틴이 새 방향을 B로 돌려준다.
corridor1_obj1
        LDX    #obj1_ix                 ; B405 8e2c48
        TST    <<-$10,X                 ; B408 6d10     없는 객체
        BEQ    corridor1_none           ; B40A 2757
        LDA    <<-$0F,X                 ; B40C a611
        CMPA   #$0A                     ; B40E 810a     쓰러진 상태
        LBEQ   enemy_down               ; B410 1027fbe5 일어나기 처리
        LDA    <<3,X                    ; B414 a603     +$13 = 잠시 멈춤
        BEQ    corridor1_decide         ; B416 2707     멈춤이 아니면 방향 결정으로
        DEC    <<4,X                    ; B418 6a04     멈춤 시간
        BNE    corridor1_obj1_ret       ; B41A 2602     아직 머뭇거리는 중
        CLR    <<3,X                    ; B41C 6f03     다시 움직인다
corridor1_obj1_ret
        RTS                             ; B41E 39
corridor1_decide
        DEC    <<-$0D,X                 ; B41F 6a13     방향 결정까지 남은 프레임
        BNE    corridor1_walk           ; B421 263b     가던 대로
        LDA    #$0C                     ; B423 860c     12프레임마다
        STA    <<-$0D,X                 ; B425 a713
        LDU    #corridor1_obj1_tbl      ; B427 cef0a5   구간별 방향 결정
        LDY    #obj0_ix                 ; B42A 108e2c10 목표 = 주인공
        LDA    <<8,X                    ; B42E a608     이전 방향 보관
        PSHS   A                        ; B430 3402
        LDA    <<-$0E,X                 ; B432 a612     추적자가 있는 구간
        LSLA                            ; B434 48
        JSR    [A,U]                    ; B435 add6
        PULS   A                        ; B437 3502
        BITA   #$0C                     ; B439 850c     원래 위아래로 가던 중이면 그대로
        BNE    corridor1_turn           ; B43B 2617     머뭇거리지 않는다
        BITB   #$0C                     ; B43D c50c     새로 위아래로 꺾는가
        BEQ    corridor1_turn           ; B43F 2713     좌우로 가는 것이면 바로
        PSHS   B                        ; B441 3404
        LDB    #$02                     ; B443 c602     항목 2 = 꺾기 전에 머뭇거리는 시간
        LDY    #level_tbl_corridor      ; B445 108eede4 복도의 난이도 표
        JSR    level_param              ; B449 bdadb9
        STB    <<4,X                    ; B44C e704     멈출 시간
        PULS   B                        ; B44E 3504
        LDA    #$01                     ; B450 8601     멈춤 시작
        STA    <<3,X                    ; B452 a703
corridor1_turn
        STB    <<8,X                    ; B454 e708     새 방향 비트
        JSR    turn_on_stairs           ; B456 bd8312   방향이 바뀌었는가(C = 1)
        BCC    corridor1_walk           ; B459 2403     그림은 그대로
        JSR    set_walk_anim            ; B45B bd7d56   새 방향의 그림
corridor1_walk
        LDB    <<8,X                    ; B45E e608     지금 방향 비트
        JSR    stairs_room1_move        ; B460 bd8098   방 1의 구간 규칙으로 이동
corridor1_none
        RTS                             ; B463 39

* ---- corridor1_sec0: 추적자가 구간 0(Y = $52/$5C의 두 줄)에 있을 때
* 주인공이 다른 구간에 있으면 ($28,$5C)까지 가서 왼쪽 끝의 통로로 내려간다.
corridor1_sec0
        LDU    #r1_mid_limits           ; B464 ced8da   구간 0의 두 줄과 막힌 곳
        LDA    <<-$0E,Y                 ; B467 a632     주인공의 구간
        BEQ    two_lane_chase           ; B469 2757     같은 구간이면 두 줄 위의 추적
corridor1_sec0_exit
        LDA    <<-$0A,X                 ; B46B a616
        CMPA   #$5C                     ; B46D 815c     위쪽 줄에 있는가
        BNE    corridor1_sec0_goto      ; B46F 2611     아니면 통로 앞까지 간다
        LDA    <<-$0C,X                 ; B471 a614
        CMPA   #$28                     ; B473 8128     왼쪽 끝 가까이인가
        BHI    corridor1_sec0_goto      ; B475 220b     멀면 통로 앞까지 간다
        CMPA   #$1E                     ; B477 811e     X = $1E가 통로 입구
        BHI    corridor1_sec0_left      ; B479 2204     입구 전이면 더 왼쪽으로
        LDB    #$08                     ; B47B c608     아래로
        BRA    corridor1_sec0_ret       ; B47D 2002
corridor1_sec0_left
        LDB    #$01                     ; B47F c601     왼쪽으로
corridor1_sec0_ret
        RTS                             ; B481 39

* $2960을 객체+$10으로 보고 -$0C/-$0A 자리($2954, $2956)에 가상 목표 좌표를 넣는다.
corridor1_sec0_goto
        LDY    #text_color              ; B482 108e2960 가상 목표
        LDD    #$285C                   ; B486 cc285c   통로 앞 ($28,$5C)
        STA    <<-$0C,Y                 ; B489 a734
        STB    <<-$0A,Y                 ; B48B e736
        BRA    two_lane_chase           ; B48D 2033     두 줄 위의 추적으로

* ---- corridor1_sec1: 구간 1(세로 통로)
corridor1_sec1
        LDA    <<-$0E,Y                 ; B48F a632     주인공의 구간
        CMPA   #$01                     ; B491 8101
        LBEQ   toward_y                 ; B493 102701e7 같은 구간이면 위아래로 추적
        BCS    corridor1_sec1_up        ; B497 2503     주인공이 구간 0
        LDB    #$08                     ; B499 c608     더 먼 구간이면 아래로
        RTS                             ; B49B 39
corridor1_sec1_up
        LDA    <<-$0A,X                 ; B49C a616
        CMPA   #$5A                     ; B49E 815a     구간 0 높이에 닿았는가
        BCS    corridor1_sec1_climb     ; B4A0 2503
        LDB    #$02                     ; B4A2 c602     오른쪽으로 나간다
        RTS                             ; B4A4 39
corridor1_sec1_climb
        LDB    #$04                     ; B4A5 c604     아직이면 위로
        RTS                             ; B4A7 39

* ---- corridor1_sec2: 구간 2(가로 통로). 주인공의 구간 번호가 크면 오른쪽, 작으면 왼쪽
corridor1_sec2
        LDA    <<-$0E,Y                 ; B4A8 a632     주인공의 구간
        CMPA   #$02                     ; B4AA 8102
        LBEQ   toward_x                 ; B4AC 102701c2 같은 구간이면 좌우로 추적
corridor1_by_section
        BCS    corridor1_by_section_left ; B4B0 2503
        LDB    #$02                     ; B4B2 c602     번호가 큰 구간은 오른쪽
        RTS                             ; B4B4 39
corridor1_by_section_left
        LDB    #$01                     ; B4B5 c601     작은 구간은 왼쪽
        RTS                             ; B4B7 39

* ---- corridor1_sec3: 구간 3. 구간 2와 같은 규칙
corridor1_sec3
        LDA    <<-$0E,Y                 ; B4B8 a632     주인공의 구간
        CMPA   #$03                     ; B4BA 8103
        LBEQ   toward_x                 ; B4BC 102701b2 같은 구간이면 좌우로 추적
        BRA    corridor1_by_section     ; B4C0 20ee

* ---- two_lane_chase: 가로로 긴 두 줄 복도에서 목표 객체(레지스터 Y)를 쫓는다
* U = 구간 표 {윗줄 Y, 아랫줄 Y, 막힌 곳 왼쪽 X, 오른쪽 X, 막힌 곳을 지날 수 있는 줄의 Y}. 결과 B = 방향 비트.
two_lane_chase
        LDA    <<-$0A,X                 ; B4C2 a616     자기 Y
        CMPA   ,U                       ; B4C4 a1c4     윗줄 위에 있는가
        BEQ    two_lane_on_lane         ; B4C6 2707
        CMPA   <<1,U                    ; B4C8 a141     아랫줄 위에 있는가
        BEQ    two_lane_on_lane         ; B4CA 2703
        LDB    <<8,X                    ; B4CC e608     줄을 바꾸는 중이면 그대로
        RTS                             ; B4CE 39
two_lane_on_lane
        LDA    <<-$0C,X                 ; B4CF a614     목표와의 가로 거리
        SUBA   <<-$0C,Y                 ; B4D1 a034
        BCC    two_lane_near            ; B4D3 2401
        NEGA                            ; B4D5 40
two_lane_near
        CMPA   #$08                     ; B4D6 8108     8픽셀 안이면 줄을 바꾼다
        BHI    two_lane_far             ; B4D8 222d     멀면 줄을 가려서 간다
        BRA    change_lane_here         ; B4DA 2027

* 참조가 없는 코드 ($B4DC-$B510): 세로 차이가 5 미만이면 좌우로 가고 아니면 줄을 바꾸는 검사
        LDA    <<-$0A,X                 ; B4DC a616
        TFR    A,B                      ; B4DE 1f89
        SUBA   <<-$0A,Y                 ; B4E0 a036     목표와의 세로 거리
        BCC    two_lane_unused_cmp      ; B4E2 2401
        NEGA                            ; B4E4 40
two_lane_unused_cmp
        CMPA   #$05                     ; B4E5 8105     거의 같은 높이
        LBCS   toward_x                 ; B4E7 10250187
change_lane
        CMPB   ,U                       ; B4EB e1c4     윗줄인가
        BNE    change_lane_up           ; B4ED 260a
        JSR    check_lane_down          ; B4EF bd83af   지금 자리에서 내려갈 수 있는가
        LBCS   toward_x                 ; B4F2 1025017c 없으면 좌우로
        LDB    #$08                     ; B4F6 c608     아래로
        RTS                             ; B4F8 39
change_lane_up
        JSR    check_lane_up            ; B4F9 bd83cb   올라갈 수 있는가
        LBCS   toward_x                 ; B4FC 10250172 없으면 좌우로
        LDB    #$04                     ; B500 c604     위로
        RTS                             ; B502 39
change_lane_here
        LDB    <<-$0A,X                 ; B503 e616     B = 지금 줄
        BRA    change_lane              ; B505 20e4
two_lane_far
        LDB    <<-$0A,X                 ; B507 e616
        CMPB   <<4,U                    ; B509 e144     막힌 곳을 지날 수 있는 줄이면
        LBEQ   toward_x                 ; B50B 10270163 그대로 좌우로
        LDA    <<3,U                    ; B50F a643     막힌 곳의 가운데 X
        SUBA   <<2,U                    ; B511 a042     막힌 곳의 폭
        LSRA                            ; B513 44       절반
        ADDA   <<2,U                    ; B514 ab42
        CMPA   <<-$0C,X                 ; B516 a114     자기가 가운데보다 왼쪽인가
        BHI    two_lane_far_left        ; B518 2208
        CMPA   <<-$0C,Y                 ; B51A a134     목표도 오른쪽이면
        LBCS   toward_x                 ; B51C 10250152 막힌 곳을 건널 일이 없다
        BRA    change_lane              ; B520 20c9     건너야 하면 줄을 바꾼다
two_lane_far_left
        CMPA   <<-$0C,Y                 ; B522 a134     목표도 왼쪽이면
        LBHI   toward_x                 ; B524 1022014a 그대로 좌우로
        BRA    change_lane              ; B528 20c1     건너야 하면 줄을 바꾼다

* ---- corridor1_sec4: 구간 4. 규칙은 구간 2, 3과 같다
corridor1_sec4
        LDA    <<-$0E,Y                 ; B52A a632     주인공의 구간
        CMPA   #$04                     ; B52C 8104
        LBEQ   toward_x                 ; B52E 10270140 같은 구간이면 좌우로 추적
        JMP    corridor1_by_section     ; B532 7eb4b0

* ---- corridor1_sec5: 구간 5(Y = $0A/$12의 두 줄). 주인공이 위쪽 구간에 있으면 통로로 돌아간다
corridor1_sec5
        LDU    #r1_bottom_limits        ; B535 ced8df   구간 5의 표
        LDA    <<-$0E,Y                 ; B538 a632     주인공의 구간
        CMPA   #$05                     ; B53A 8105
        LBEQ   two_lane_chase           ; B53C 1027ff82 같은 구간이면 두 줄 추적
corridor1_sec5_other
        BCS    corridor1_sec5_exit      ; B540 2502     앞쪽 구간이면 통로로
        CLRB                            ; B542 5f       구간 6이면 길이 이어지지 않아 멈춘다
        RTS                             ; B543 39
corridor1_sec5_exit
        LDA    <<-$0A,X                 ; B544 a616
        CMPA   #$12                     ; B546 8112     윗줄에 있는가
        BNE    corridor1_sec5_goto      ; B548 2609     아니면 통로 앞까지 간다
        LDA    <<-$0C,X                 ; B54A a614
        CMPA   #$75                     ; B54C 8175     통로 입구의 오른쪽인가
        BCS    corridor1_sec5_goto      ; B54E 2503     입구를 지나쳤으면 돌아간다
        LDB    #$01                     ; B550 c601     왼쪽으로 통로에 들어간다
        RTS                             ; B552 39
corridor1_sec5_goto
        LDY    #text_color              ; B553 108e2960 가상 목표
        LDD    #$9012                   ; B557 cc9012   통로 앞 ($90,$12)
        STA    <<-$0C,Y                 ; B55A a734
        STB    <<-$0A,Y                 ; B55C e736
        JMP    two_lane_chase           ; B55E 7eb4c2   거기까지 두 줄 추적

* ---- corridor1_sec6: 구간 6(Y = $9A/$A4). 같은 구간일 때만 쫓는다
corridor1_sec6
        LDU    #r1_top_limits           ; B561 ced8e4   구간 6의 표
        LDA    <<-$0E,Y                 ; B564 a632     주인공의 구간
        CMPA   #$06                     ; B566 8106
        LBEQ   two_lane_chase           ; B568 1027ff56 두 줄 추적
        CLRB                            ; B56C 5f       다른 구간이면 제자리
        RTS                             ; B56D 39

* ---- corridor3_obj1: 방 3에서 obj1이 주인공을 쫓는다 (corridor1_obj1과 같은 구조)
* 구간: 0 위층, 1-4 통로, 5 가운데 층, 6 아래층.
corridor3_obj1
        LDX    #obj1_ix                 ; B56E 8e2c48
        TST    <<-$10,X                 ; B571 6d10     없는 객체
        BEQ    corridor3_none           ; B573 2755
        LDA    <<-$0F,X                 ; B575 a611
        CMPA   #$0A                     ; B577 810a     쓰러진 상태
        LBEQ   enemy_down               ; B579 1027fa7c 일어나기 처리
        LDA    <<3,X                    ; B57D a603     잠시 멈춤
        BEQ    corridor3_decide         ; B57F 2707     멈춤이 아니면 방향 결정으로
        DEC    <<4,X                    ; B581 6a04     멈춤 시간
        BNE    corridor3_obj1_ret       ; B583 2602     아직 머뭇거리는 중
        CLR    <<3,X                    ; B585 6f03     다시 움직인다
corridor3_obj1_ret
        RTS                             ; B587 39
corridor3_decide
        DEC    <<-$0D,X                 ; B588 6a13
        BNE    corridor3_keep           ; B58A 263f     가던 대로
        LDA    #$0C                     ; B58C 860c     12프레임마다 방향 결정
        STA    <<-$0D,X                 ; B58E a713
        LDU    #corridor3_obj1_tbl      ; B590 cef0b3   구간별 방향 결정
        LDY    #obj0_ix                 ; B593 108e2c10 목표 = 주인공
        LDA    <<8,X                    ; B597 a608     이전 방향 보관
        PSHS   A                        ; B599 3402
        LDA    <<-$0E,X                 ; B59B a612     추적자가 있는 구간
        LSLA                            ; B59D 48
        JSR    [A,U]                    ; B59E add6
        PULS   A                        ; B5A0 3502
        BITA   #$0C                     ; B5A2 850c     원래 위아래로 가던 중이면 그대로
        BNE    corridor3_turn           ; B5A4 2617     머뭇거리지 않는다
        BITB   #$0C                     ; B5A6 c50c     새로 위아래로 꺾는가
        BEQ    corridor3_turn           ; B5A8 2713     좌우로 가는 것이면 바로
        PSHS   B                        ; B5AA 3404
        LDB    #$02                     ; B5AC c602     항목 2 = 머뭇거리는 시간
        LDY    #level_tbl_corridor      ; B5AE 108eede4 복도의 난이도 표
        JSR    level_param              ; B5B2 bdadb9
        STB    <<4,X                    ; B5B5 e704     멈출 시간
        PULS   B                        ; B5B7 3504
        LDA    #$01                     ; B5B9 8601     멈춤 시작
        STA    <<3,X                    ; B5BB a703
corridor3_turn
        STB    <<8,X                    ; B5BD e708     새 방향 비트
        JSR    turn_on_stairs           ; B5BF bd8312   방향이 바뀌었는가(C = 1)
        BCC    corridor3_walk           ; B5C2 2403     그림은 그대로
        JSR    set_walk_anim            ; B5C4 bd7d56   새 방향의 그림
corridor3_walk
        JSR    stairs_room3_move        ; B5C7 bd82ea   방 3의 구간 규칙으로 이동
corridor3_none
        RTS                             ; B5CA 39
corridor3_keep
        LDB    <<8,X                    ; B5CB e608     결정하지 않는 프레임은 가던 대로
        JMP    stairs_room3_move        ; B5CD 7e82ea

* ---- corridor3_sec0: 구간 0(Y = $9A/$A4). 다른 구간의 주인공은 오른쪽 끝 통로로 쫓는다
corridor3_sec0
        LDU    #r3_top_limits           ; B5D0 ced8cb   구간 0의 표
        LDA    <<-$0E,Y                 ; B5D3 a632     주인공의 구간
        LBEQ   two_lane_chase           ; B5D5 1027fee9 같은 구간이면 두 줄 추적
corridor3_sec0_exit
        LDA    <<-$0A,X                 ; B5D9 a616
        CMPA   #$A4                     ; B5DB 81a4     윗줄에 있는가
        BNE    corridor3_sec0_goto      ; B5DD 2611     아니면 통로 앞까지 간다
        LDA    <<-$0C,X                 ; B5DF a614
        CMPA   #$D8                     ; B5E1 81d8     오른쪽 끝 가까이인가
        BCS    corridor3_sec0_goto      ; B5E3 250b     멀면 통로 앞까지 간다
        CMPA   #$E1                     ; B5E5 81e1     X = $E1이 통로 입구
        BCS    corridor3_sec0_right     ; B5E7 2504     입구 전이면 더 오른쪽으로
        LDB    #$08                     ; B5E9 c608     아래로
        BRA    corridor3_sec0_ret       ; B5EB 2002
corridor3_sec0_right
        LDB    #$02                     ; B5ED c602     오른쪽으로
corridor3_sec0_ret
        RTS                             ; B5EF 39
corridor3_sec0_goto
        LDY    #text_color              ; B5F0 108e2960 가상 목표
        LDD    #$D8A4                   ; B5F4 ccd8a4   통로 앞 ($D8,$A4)
        STA    <<-$0C,Y                 ; B5F7 a734
        STB    <<-$0A,Y                 ; B5F9 e736
        JMP    two_lane_chase           ; B5FB 7eb4c2   거기까지 두 줄 추적

* ---- corridor3_sec1: 구간 1(세로 통로)
corridor3_sec1
        LDA    <<-$0E,Y                 ; B5FE a632     주인공의 구간
        CMPA   #$01                     ; B600 8101
        LBEQ   toward_y                 ; B602 10270078 같은 구간이면 위아래로 추적
        BCS    corridor3_sec1_up        ; B606 2503     구간 0에 있으면 위로
        LDB    #$08                     ; B608 c608     더 먼 구간이면 아래로
        RTS                             ; B60A 39
corridor3_sec1_up
        LDA    <<-$0A,X                 ; B60B a616
        CMPA   #$A2                     ; B60D 81a2     구간 0 높이에 닿았는가
        BCS    corridor3_sec1_climb     ; B60F 2503
        LDB    #$01                     ; B611 c601     왼쪽으로 나간다
        RTS                             ; B613 39
corridor3_sec1_climb
        LDB    #$04                     ; B614 c604     아직이면 위로
        RTS                             ; B616 39

* ---- corridor3_sec2: 구간 2(가로 통로). 방 1과 반대로 번호가 큰 구간이 왼쪽이다
corridor3_sec2
        LDA    <<-$0E,Y                 ; B617 a632     주인공의 구간
        CMPA   #$02                     ; B619 8102
        LBEQ   toward_x                 ; B61B 10270053 같은 구간이면 좌우로 추적
corridor3_by_section
        BCS    corridor3_by_section_right ; B61F 2503
        LDB    #$01                     ; B621 c601     번호가 큰 구간은 왼쪽
        RTS                             ; B623 39
corridor3_by_section_right
        LDB    #$02                     ; B624 c602     작은 구간은 오른쪽
        RTS                             ; B626 39

* ---- corridor3_sec3: 구간 3. 구간 2와 같은 규칙
corridor3_sec3
        LDA    <<-$0E,Y                 ; B627 a632     주인공의 구간
        CMPA   #$03                     ; B629 8103
        LBEQ   toward_x                 ; B62B 10270043 같은 구간이면 좌우로 추적
        BRA    corridor3_by_section     ; B62F 20ee

* ---- corridor3_sec4: 구간 4. 구간 2와 같은 규칙
corridor3_sec4
        LDA    <<-$0E,Y                 ; B631 a632     주인공의 구간
        CMPA   #$04                     ; B633 8104
        BEQ    toward_x                 ; B635 273b     같은 구간이면 좌우로 추적
        BRA    corridor3_by_section     ; B637 20e6

* ---- corridor3_sec5: 구간 5(Y = $52/$5A)
corridor3_sec5
        LDU    #r3_mid_limits           ; B639 ced8d0   구간 5의 표
        LDA    <<-$0E,Y                 ; B63C a632     주인공의 구간
        CMPA   #$05                     ; B63E 8105
        LBEQ   two_lane_chase           ; B640 1027fe7e 같은 구간이면 두 줄 추적
corridor3_sec5_other
        BCS    corridor3_sec5_exit      ; B644 2502     앞쪽 구간이면 통로로
        CLRB                            ; B646 5f       구간 6이면 제자리
        RTS                             ; B647 39
corridor3_sec5_exit
        LDA    <<-$0A,X                 ; B648 a616
        CMPA   #$5A                     ; B64A 815a     윗줄에 있는가
        BNE    corridor3_sec5_goto      ; B64C 2609     아니면 통로 앞까지 간다
        LDA    <<-$0C,X                 ; B64E a614
        CMPA   #$8A                     ; B650 818a     통로 입구의 왼쪽인가
        BHI    corridor3_sec5_goto      ; B652 2203     입구를 지나쳤으면 돌아간다
        LDB    #$02                     ; B654 c602     오른쪽으로 통로에 들어간다
        RTS                             ; B656 39
corridor3_sec5_goto
        LDY    #text_color              ; B657 108e2960 가상 목표
        LDD    #$705A                   ; B65B cc705a   통로 앞 ($70,$5A)
        STA    <<-$0C,Y                 ; B65E a734
        STB    <<-$0A,Y                 ; B660 e736
        JMP    two_lane_chase           ; B662 7eb4c2   거기까지 두 줄 추적

* ---- corridor3_sec6: 구간 6(Y = $0A/$12). 같은 구간일 때만 쫓는다
corridor3_sec6
        LDU    #r3_bottom_limits        ; B665 ced8d5   구간 6의 표
        LDA    <<-$0E,Y                 ; B668 a632     주인공의 구간
        CMPA   #$06                     ; B66A 8106
        LBEQ   two_lane_chase           ; B66C 1027fe52 두 줄 추적
        CLRB                            ; B670 5f       다른 구간이면 제자리
        RTS                             ; B671 39

* ---- toward_x: 목표 객체(레지스터 Y)가 있는 쪽의 좌우 방향 비트를 B로
toward_x
        LDA    <<-$0C,Y                 ; B672 a634     목표 X
        CMPA   <<-$0C,X                 ; B674 a114
        BHI    toward_x_right           ; B676 2203
        LDB    #$01                     ; B678 c601     왼쪽
        RTS                             ; B67A 39
toward_x_right
        LDB    #$02                     ; B67B c602     오른쪽
        RTS                             ; B67D 39

* ---- toward_y: 목표 객체(레지스터 Y)가 있는 쪽의 상하 방향 비트를 B로
toward_y
        LDA    <<-$0A,Y                 ; B67E a636     목표 Y
        CMPA   <<-$0A,X                 ; B680 a116
        BHI    toward_y_up              ; B682 2203
        LDB    #$08                     ; B684 c608     아래
        RTS                             ; B686 39
toward_y_up
        LDB    #$04                     ; B687 c604     위
        RTS                             ; B689 39

* ---- corridor1_obj13: 방 1의 두 번째 추적자. 방에 들어오고 $20프레임쯤 뒤에 움직이기 시작하고, 매 프레임 방향을 정한다
corridor1_obj13
        LDX    #obj13_ix                ; B68A 8e2ee8
        TST    <<-$10,X                 ; B68D 6d10     없는 객체
        BEQ    corridor1_obj13_none     ; B68F 274b
        LDA    <<-$0F,X                 ; B691 a611
        CMPA   #$0A                     ; B693 810a     쓰러진 상태
        LBEQ   enemy_down               ; B695 1027f960 일어나기 처리
        LDA    <<$0C,X                  ; B699 a60c     출발을 늦추는 카운터
        CMPA   #$20                     ; B69B 8120
        BHI    corridor1_obj13_go       ; B69D 2203     기다림이 끝났다
        INC    <<$0C,X                  ; B69F 6c0c     아직 기다리는 중
        RTS                             ; B6A1 39
corridor1_obj13_go
        LDA    <<3,X                    ; B6A2 a603     잠시 멈춤
        BEQ    corridor1_obj13_decide   ; B6A4 2707     멈춤이 아니면 방향 결정으로
        DEC    <<4,X                    ; B6A6 6a04     멈춤 시간
        BNE    corridor1_obj13_ret      ; B6A8 2602
        CLR    <<3,X                    ; B6AA 6f03     다시 움직인다
corridor1_obj13_ret
        RTS                             ; B6AC 39
corridor1_obj13_decide
        LDY    #obj0_ix                 ; B6AD 108e2c10 목표 = 주인공
        LDU    #corridor1_obj13_tbl     ; B6B1 cef0c1   obj13 전용 구간별 루틴
        LDA    <<8,X                    ; B6B4 a608     이전 방향 보관
        PSHS   A                        ; B6B6 3402
        LDA    <<-$0E,X                 ; B6B8 a612     추적자가 있는 구간
        LSLA                            ; B6BA 48
        JSR    [A,U]                    ; B6BB add6
        PULS   A                        ; B6BD 3502
        BITA   #$0C                     ; B6BF 850c     원래 위아래로 가던 중이면 그대로
        BNE    corridor1_obj13_turn     ; B6C1 260a     머뭇거리지 않는다
        BITB   #$0C                     ; B6C3 c50c     새로 위아래로 꺾는가
        BEQ    corridor1_obj13_turn     ; B6C5 2706
        LDA    #$20                     ; B6C7 8620     꺾기 전에 $20프레임 멈춘다
        STA    <<4,X                    ; B6C9 a704
        STA    <<3,X                    ; B6CB a703     멈춤 시작
corridor1_obj13_turn
        STB    <<8,X                    ; B6CD e708     새 방향 비트
        JSR    turn_on_stairs           ; B6CF bd8312   방향이 바뀌었는가(C = 1)
        BCC    corridor1_obj13_walk     ; B6D2 2403     그림은 그대로
        JSR    set_walk_anim            ; B6D4 bd7d56   새 방향의 그림
corridor1_obj13_walk
        LDB    <<8,X                    ; B6D7 e608
        JSR    stairs_room1_move        ; B6D9 bd8098   방 1의 구간 규칙으로 이동
corridor1_obj13_none
        RTS                             ; B6DC 39
