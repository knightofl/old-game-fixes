* enemies_hall2.asm - $B6DD 부터

* ---- chaser2_r1_seg0: 방 1 구간 0에 있는 obj13의 다음 방향
* 주인공도 구간 0이면 순찰(patrol_dir), 아니면 obj1과 같은 코드로 구간 출구를 향한다.
* X = 추적자, Y = 주인공. 돌려주는 B = 방향. chaser2의 표($F0C1)에서 불린다.
chaser2_r1_seg0
        LDU    #corridor1_obj13_lanes   ; B6DD cef0cf   구간 0의 두 갈래 길 좌표
        LDA    <<-$0E,Y                 ; B6E0 a632     주인공의 구간 번호
        BEQ    patrol_dir               ; B6E2 271a     같은 구간이면 순찰
        JMP    corridor1_sec0_exit      ; B6E4 7eb46b   다르면 다음 구간으로 가는 길 찾기

* ---- chaser2_r1_seg5: 방 1 구간 5에 있는 obj13의 다음 방향
chaser2_r1_seg5
        LDU    #r1_bottom_limits        ; B6E7 ced8df   구간 5의 길 좌표
        LDA    <<-$0E,Y                 ; B6EA a632     주인공의 구간 번호
        CMPA   #$05                     ; B6EC 8105     주인공도 구간 5인가
        BEQ    patrol_dir               ; B6EE 270e     그렇다면 순찰
        JMP    corridor1_sec5_other     ; B6F0 7eb540   다른 구간이면 구간 5의 길 찾기로

* ---- chaser2_r1_seg6: 방 1 구간 6에 있는 obj13의 다음 방향
* 이 구간에서는 주인공이 다른 곳에 있으면 쫓아가지 않고 멈춘다.
chaser2_r1_seg6
        LDU    #r1_top_limits           ; B6F3 ced8e4   구간 6의 길 좌표
        LDA    <<-$0E,Y                 ; B6F6 a632     주인공의 구간 번호
        CMPA   #$06                     ; B6F8 8106     주인공도 구간 6인가
        BEQ    patrol_dir               ; B6FA 2702
        CLRB                            ; B6FC 5f       아니면 정지
        RTS                             ; B6FD 39

* ---- patrol_dir: 두 갈래 길을 오가는 순찰 방향을 정한다
* U = 길 기록 5바이트: 윗길 Y, 아랫길 Y, 막힌 구간의 X 시작과 끝(0 = 없음), 막힌 구간에서 지나갈 수 있는 Y.
* 주인공의 위치를 보지 않고 길을 따라 돌아다닌다. +$17 = 마지막 가로 방향, +$18 = 지금 방향, +$1B = 마지막으로 길을 바꾼 X.
* ? 원작 버그 후보: 방향이 0($B6FC, $B83C에서 정지)이면 왼쪽 처리로 들어가고, +$1B에서 충분히 멀지 않으면 $B741이 0을 그대로 돌려줘 계속 서 있다.
patrol_dir
        LDA    <<8,X                    ; B6FE a608     지금 가는 방향
        LSRA                            ; B700 44       1은 0으로, 나머지는 그대로 짝수로 만들어 표의 바이트 위치로 쓴다
        LSLA                            ; B701 48
        LDY    #obj13_roam_tbl          ; B702 108ef0d9 방향별 순찰 처리
        JMP    [A,Y]                    ; B706 6eb6

* ---- patrol_left: 왼쪽으로 순찰 중
* 길을 바꾼 곳에서 충분히 멀어졌으면(마친 바퀴가 많을수록 짧은 거리) 다른 길로 옮겨 간다.
patrol_left
        JSR    step_ahead               ; B708 bdb7b9   두 픽셀 앞의 위치
        BSR    can_stand                ; B70B 8d57     그곳이 길 위인가
        BCS    patrol_blocked           ; B70D 251d     막혔으면 방향 전환
patrol_far_check
        LDY    #obj13_turn_dist         ; B70F 108ef0e3 길을 바꾸는 간격 표
        LDA    <<-$0C,X                 ; B713 a614     마지막으로 길을 바꾼 X에서
        SUBA   <<$0B,X                  ; B715 a00b     얼마나 왔는지
        BCC    loc_B71A                 ; B717 2401     음수면
        NEGA                            ; B719 40       절댓값
loc_B71A
        LDB    <loops_done              ; B71A d683     마친 바퀴 수를 색인으로
        CMPB   #$04                     ; B71C c104     최대 3
        BCS    loc_B722                 ; B71E 2502     네 단계까지만
        LDB    #$03                     ; B720 c603
loc_B722
        CMPA   B,Y                      ; B722 a1a5     간격보다 가까우면
        BCS    patrol_keep              ; B724 251b     그대로 진행
        LDA    <<-$0C,X                 ; B726 a614     이 자리에서 길을 바꾼다
        STA    <<$0B,X                  ; B728 a70b     새 기준 위치로 기억
        BRA    patrol_change_aisle      ; B72A 2023

* 가로로 더 갈 수 없을 때: 가능하면 다른 길로, 안 되면 뒤로 돈다.
patrol_blocked
        LDA    <<-$0A,X                 ; B72C a616     윗길에 있는가
        CMPA   ,U                       ; B72E a1c4     (윗길 Y와 비교)
        BNE    patrol_try_up            ; B730 2615     아니면 위로 올라가 본다
        JSR    check_lane_down          ; B732 bd83af   아래로 내려갈 수 있는지 (C = 1이면 불가)
        BCC    patrol_go_down           ; B735 240d     갈 수 있으면 아래로
patrol_turn_back
        LDB    <<7,X                    ; B737 e607     마지막 가로 방향을 뒤집는다: 1 -> 2
        LSRB                            ; B739 54       비트 0이 1이면 왼쪽이었다
        BCC    loc_B73E                 ; B73A 2402
        LDB    #$02                     ; B73C c602     왼쪽이었으면 오른쪽
loc_B73E
        STB    <<7,X                    ; B73E e707     오른쪽이었으면 왼쪽(1)
        RTS                             ; B740 39
patrol_keep
        LDB    <<8,X                    ; B741 e608     지금 방향 유지
        RTS                             ; B743 39
patrol_go_down
        LDB    #$08                     ; B744 c608     아래로
        RTS                             ; B746 39
patrol_try_up
        JSR    check_lane_up            ; B747 bd83cb   위로 올라갈 수 있는지
        BCS    patrol_turn_back         ; B74A 25eb     막혔으면 뒤로 돈다
        LDB    #$04                     ; B74C c604     위로
        RTS                             ; B74E 39
patrol_change_aisle
        LDA    <<-$0A,X                 ; B74F a616     윗길이면 아래로, 아랫길이면 위로
        CMPA   ,U                       ; B751 a1c4
        BNE    loc_B75C                 ; B753 2607     아랫길에 있으면 위로
        JSR    check_lane_down          ; B755 bd83af   내려갈 수 있는지
        BCC    patrol_go_down           ; B758 24ea     갈 수 있으면 아래로
        BRA    patrol_keep              ; B75A 20e5     안 되면 계속 직진
loc_B75C
        JSR    check_lane_up            ; B75C bd83cb   올라갈 수 있는지
        BCS    patrol_keep              ; B75F 25e0     안 되면 계속 직진
        LDB    #$04                     ; B761 c604     위로
        RTS                             ; B763 39

* ---- can_stand: 좌표가 길 위인지 검사한다
* 입력 A = X, B = Y, U = 길 기록. C = 1이면 갈 수 없는 곳.
can_stand
        CMPB   ,U                       ; B764 e1c4     윗길보다 위면 불가
        BHI    loc_B786                 ; B766 221e     윗길 위쪽
        CMPB   <<1,U                    ; B768 e141     아랫길보다 아래면 불가
        BCS    loc_B786                 ; B76A 251a     아랫길 아래쪽
        CMPA   #$18                     ; B76C 8118     왼쪽 벽 $18
        BCS    loc_B786                 ; B76E 2516
        CMPA   #$EA                     ; B770 81ea     오른쪽 벽 $EA
        BHI    loc_B786                 ; B772 2212
        TST    <<2,U                    ; B774 6d42     막힌 구간이 없는 길이면 통과
        BEQ    loc_B784                 ; B776 270c
        CMPB   <<4,U                    ; B778 e144     막힌 구간에서도 이 Y는 지나갈 수 있다
        BEQ    loc_B784                 ; B77A 2708
        CMPA   <<2,U                    ; B77C a142     막힌 구간의 왼쪽이면 통과
        BCS    loc_B784                 ; B77E 2504     막힌 구간 왼쪽은 통과
        CMPA   <<3,U                    ; B780 a143     막힌 구간 안이면 불가
        BLS    loc_B786                 ; B782 2302
loc_B784
        CLRA                            ; B784 4f       C = 0: 갈 수 있다
        RTS                             ; B785 39
loc_B786
        COMA                            ; B786 43       C = 1: 갈 수 없다
        RTS                             ; B787 39

* ---- patrol_right: 오른쪽으로 순찰 중. 처리는 patrol_left와 같다
patrol_right
        BSR    step_ahead               ; B788 8d2f     두 픽셀 오른쪽
        BSR    can_stand                ; B78A 8dd8     길 위인가
        BCS    patrol_blocked           ; B78C 259e     막혔으면 방향 전환
        JMP    patrol_far_check         ; B78E 7eb70f   아니면 길을 바꿀 때인지 본다

* ---- patrol_up: 위로 옮겨 가는 중
patrol_up
        BRA    patrol_vertical          ; B791 2000     바로 다음 명령으로 가는, 하는 일 없는 분기

* ---- patrol_vertical: 위아래로 옮겨 가는 중. 길 끝에 닿으면 다시 가로로 걷는다
patrol_vertical
        BSR    step_ahead               ; B793 8d24     진행 방향으로 두 픽셀 앞
        BSR    can_stand                ; B795 8dcd     아직 두 길 사이면
        BCS    loc_B79C                 ; B797 2503
        LDB    <<8,X                    ; B799 e608     계속 간다
        RTS                             ; B79B 39
loc_B79C
        LDA    <<8,X                    ; B79C a608     어느 길에 닿았는지: 위로 가던 중이면 윗길
        CMPA   #$04                     ; B79E 8104     위(4)로 가던 중인가
        BEQ    loc_B7A6                 ; B7A0 2704
        LDA    <<1,U                    ; B7A2 a641     아래로 가던 중이면 아랫길 Y
        BRA    loc_B7A8                 ; B7A4 2002
loc_B7A6
        LDA    ,U                       ; B7A6 a6c4     윗길 Y
loc_B7A8
        STA    <tmp_50                  ; B7A8 9750     도착한 길의 Y
        LDA    <<7,X                    ; B7AA a607     전에 걷던 가로 방향으로
        LSRA                            ; B7AC 44       1은 0으로 바꿔 표의 위치로
        LSLA                            ; B7AD 48
        BSR    step_ahead               ; B7AE 8d09     두 픽셀 앞의 X를 구하고
        LDB    <tmp_50                  ; B7B0 d650     Y는 도착한 길로 바꿔
        BSR    can_stand                ; B7B2 8db0     갈 수 있는지 본다
        BCS    patrol_turn_back         ; B7B4 2581     막혔으면 반대쪽으로
        LDB    <<7,X                    ; B7B6 e607     전에 걷던 방향으로 계속
        RTS                             ; B7B8 39

* ---- step_ahead: 방향 A로 두 픽셀 앞의 좌표를 D(A = X, B = Y)로 구한다
step_ahead
        LDY    #obj13_probe_offset      ; B7B9 108ef0e7 방향별 (dx, dy) 표, 색인은 짝수 방향 값
        LDD    A,Y                      ; B7BD eca6
        ADDA   <<-$0C,X                 ; B7BF ab14     X + dx
        ADDB   <<-$0A,X                 ; B7C1 eb16     Y + dy
        RTS                             ; B7C3 39

* ---- room3_chaser2: 방 3의 obj13 (방 1의 $B68A과 같은 구성)
* 들어온 뒤 $20프레임은 움직이지 않고, 가로에서 세로로 방향을 바꿀 때도 $20프레임 멈춘다.
room3_chaser2
        LDX    #obj13_ix                ; B7C4 8e2ee8
        TST    <<-$10,X                 ; B7C7 6d10     없으면 끝
        BEQ    loc_B816                 ; B7C9 274b     끝
        LDA    <<-$0F,X                 ; B7CB a611     상태 $0A = 문이나 고함에 맞아 쓰러진 상태
        CMPA   #$0A                     ; B7CD 810a
        LBEQ   enemy_down               ; B7CF 1027f826 일어날 때까지 기다리는 처리로
        LDA    <<$0C,X                  ; B7D3 a60c     등장 직후의 대기 시간
        CMPA   #$20                     ; B7D5 8120     $20프레임이 지났는가
        BHI    loc_B7DC                 ; B7D7 2203
        INC    <<$0C,X                  ; B7D9 6c0c     아직이면 세기만 한다
        RTS                             ; B7DB 39
loc_B7DC
        LDA    <<3,X                    ; B7DC a603     방향 전환 뒤 멈춰 있는가
        BEQ    loc_B7E7                 ; B7DE 2707
        DEC    <<4,X                    ; B7E0 6a04     멈춤 시간 감소
        BNE    loc_B7E6                 ; B7E2 2602     아직 멈춰 있다
        CLR    <<3,X                    ; B7E4 6f03     다 지났으면 다시 움직인다
loc_B7E6
        RTS                             ; B7E6 39
loc_B7E7
        LDU    #corridor3_obj13_tbl     ; B7E7 cef0f1   방 3의 구간별 처리 표
        LDY    #obj0_ix                 ; B7EA 108e2c10 Y = 주인공
        LDA    <<8,X                    ; B7EE a608     이전 방향을 보관
        PSHS   A                        ; B7F0 3402
        LDA    <<-$0E,X                 ; B7F2 a612     자기 구간 번호로
        LSLA                            ; B7F4 48
        JSR    [A,U]                    ; B7F5 add6     새 방향을 B로 얻는다
        PULS   A                        ; B7F7 3502     A = 이전 방향, B = 새 방향
        BITA   #$0C                     ; B7F9 850c     이전이 세로 방향이었으면 멈추지 않는다
        BNE    loc_B807                 ; B7FB 260a
        BITB   #$0C                     ; B7FD c50c     새 방향이 가로여도 멈추지 않는다
        BEQ    loc_B807                 ; B7FF 2706
        LDA    #$20                     ; B801 8620     가로에서 세로로 바뀌면 $20프레임 멈춤
        STA    <<4,X                    ; B803 a704
        STA    <<3,X                    ; B805 a703
loc_B807
        STB    <<8,X                    ; B807 e708     새 방향 기록
        JSR    turn_on_stairs           ; B809 bd8312   보는 방향이 달라졌는지
        BCC    loc_B811                 ; B80C 2403
        JSR    set_walk_anim            ; B80E bd7d56   달라졌으면 그 방향의 걷기 그림으로
loc_B811
        LDB    <<8,X                    ; B811 e608     이동 방향
        JSR    stairs_room3_move        ; B813 bd82ea   방 3의 구간 규칙에 따라 이동
loc_B816
        RTS                             ; B816 39

* ---- chaser2_r3_seg0: 방 3 구간 0에 있는 obj13의 다음 방향
chaser2_r3_seg0
        LDU    #corridor3_obj13_lanes   ; B817 cef0d4   구간 0의 길 좌표
        LDA    <<-$0E,Y                 ; B81A a632     주인공의 구간
        LBEQ   patrol_dir               ; B81C 1027fede 같은 구간이면 순찰
        JMP    corridor3_sec0_exit      ; B820 7eb5d9   다르면 구간 출구로

* ---- chaser2_r3_seg5: 방 3 구간 5에 있는 obj13의 다음 방향
chaser2_r3_seg5
        LDU    #r3_mid_limits           ; B823 ced8d0   구간 5의 길 좌표
        LDA    <<-$0E,Y                 ; B826 a632     주인공의 구간
        CMPA   #$05                     ; B828 8105     주인공도 구간 5인가
        LBEQ   patrol_dir               ; B82A 1027fed0 그렇다면 순찰
        JMP    corridor3_sec5_other     ; B82E 7eb644

* ---- chaser2_r3_seg6: 방 3 구간 6에 있는 obj13의 다음 방향. 주인공이 다른 곳이면 정지
chaser2_r3_seg6
        LDU    #r3_bottom_limits        ; B831 ced8d5   구간 6의 길 좌표
        LDA    <<-$0E,Y                 ; B834 a632     주인공의 구간
        CMPA   #$06                     ; B836 8106     주인공도 구간 6인가
        LBEQ   patrol_dir               ; B838 1027fec2 그렇다면 순찰
        CLRB                            ; B83C 5f       아니면 정지
        RTS                             ; B83D 39

* ---- hall_thrower: 복도에서 물건을 던지는 인물(obj2)과 날아가는 물건(obj3)을 처리한다
* obj2 상태(+1): 0 대기, 1 화면 끝에서 걸어 나옴, 2 조준, 3 던진 뒤. +3 = 남은 시간.
* obj3 상태(+1): 0 날아감, 1 부딪혀 멈춤. +$0D는 진행 방향(0 = 오른쪽).
hall_thrower
        LDX    #obj2_ix                 ; B83E 8e2c80   X = 던지는 인물
        LDU    #obj3_ix                 ; B841 ce2cb8   U = 물건
        LDY    #corridor_thrower_tbl    ; B844 108ef0ff
        LDA    <<-$0F,X                 ; B848 a611     상태별 처리
        LSLA                            ; B84A 48
        JSR    [A,Y]                    ; B84B adb6
        JMP    thrown_step              ; B84D 7eb993   이어서 물건을 움직인다

* ---- thrower_wait: 상태 0. 다음 등장까지 기다렸다가 주인공이 있는 길의 화면 끝에 나타난다
thrower_wait
        LDA    <frame_lo                ; B850 9622     두 프레임에 한 번만 센다
        ANDA   #$01                     ; B852 8401
        BNE    loc_B8A5                 ; B854 264f     홀수 프레임은 쉰다
        DEC    <<-$0D,X                 ; B856 6a13     등장까지 남은 시간
        BNE    loc_B8A5                 ; B858 264b
        LDY    #obj0_ix                 ; B85A 108e2c10 Y = 주인공
        LDA    #$01                     ; B85E 8601
        STA    <<-$10,U                 ; B860 a750     두 스프라이트를 모두 켠다
        STA    <<-$10,X                 ; B862 a710
        LDA    <stage                   ; B864 9671     방 1과 방 3은
        CMPA   #$01                     ; B866 8101
        LBNE   loc_B8F8                 ; B868 1026008c 나타날 자리를 따로 정한다
        BSR    thrower_pos_r1           ; B86C 8d38     방 1의 자리: tmp_50 = Y, tmp_51 = 0이면 왼쪽 끝
thrower_place
        LDA    <tmp_50                  ; B86E 9650     주인공이 다니는 길의 높이에 맞춘다
        STA    <<-$0A,X                 ; B870 a716     인물과
        STA    <<-$0A,U                 ; B872 a756     물건의 Y
        LDA    <tmp_51                  ; B874 9651     어느 쪽 끝인가
        BNE    loc_B883                 ; B876 260b
        CLR    <<-3,U                   ; B878 6f5d     물건은 오른쪽으로 날아간다
        LDA    #$50                     ; B87A 8650     오른쪽을 보는 그림
        STA    <<-7,X                   ; B87C a719
        LDD    #$0610                   ; B87E cc0610   인물 X = 6, 물건 X = $10
        BRA    loc_B890                 ; B881 200d
loc_B883
        LDD    #$FAF0                   ; B883 ccfaf0   오른쪽 끝: 인물 X = $FA, 물건 X = $F0
        STA    <<-3,U                   ; B886 a75d     물건은 왼쪽으로 날아간다
        PSHS   A                        ; B888 3402
        LDA    #$70                     ; B88A 8670     왼쪽을 보는 그림
        STA    <<-7,X                   ; B88C a719
        PULS   A                        ; B88E 3502
loc_B890
        STA    <<-$0C,X                 ; B890 a714     인물과 물건의 X
        STB    <<-$0C,U                 ; B892 e754
        LDD    #$B4BC                   ; B894 ccb4bc   든 자세 $B4, 물건 $BC
        STA    <<-8,X                   ; B897 a718     인물의 타일
        STB    <<-8,U                   ; B899 e758     물건의 타일
        LDA    #$70                     ; B89B 8670     물건의 속성
        STA    <<-7,U                   ; B89D a759
        LDA    #$0A                     ; B89F 860a     10프레임 동안 걸어 나온다
        STA    <<-$0D,X                 ; B8A1 a713     나오는 시간
        INC    <<-$0F,X                 ; B8A3 6c11     상태 1로
loc_B8A5
        RTS                             ; B8A5 39

* ---- thrower_pos_r1: 방 1에서 나타날 자리를 정한다
* 결과: tmp_50 = Y, tmp_51 = 0이면 왼쪽 끝, 아니면 오른쪽 끝. 주인공의 구간과 위치를 따른다.
thrower_pos_r1
        LDA    <<-$0E,Y                 ; B8A6 a632     주인공의 구간
        BEQ    loc_B8B8                 ; B8A8 270e     구간 0
        CMPA   #$06                     ; B8AA 8106     구간 6
        BEQ    loc_B8E0                 ; B8AC 2732
        CMPA   #$05                     ; B8AE 8105     구간 5
        BEQ    loc_B8C5                 ; B8B0 2713
        LDD    #$1201                   ; B8B2 cc1201   구간 1-4(층 사이): 아래층 Y $12의 오른쪽
        STD    <tmp_50                  ; B8B5 dd50     두 값을 한 번에
        RTS                             ; B8B7 39
loc_B8B8
        LDA    <<-$0A,Y                 ; B8B8 a636     구간 0: 주인공이 아랫길($52)에 있으면 그 길
        CMPA   #$52                     ; B8BA 8152
        BEQ    loc_B8C0                 ; B8BC 2702
        LDA    #$5C                     ; B8BE 865c     아니면 윗길 $5C
loc_B8C0
        STA    <tmp_50                  ; B8C0 9750     정한 Y를
        STA    <tmp_51                  ; B8C2 9751     오른쪽 끝
        RTS                             ; B8C4 39
loc_B8C5
        LDA    <<-$0A,Y                 ; B8C5 a636     구간 5: 아랫길 $0A에 있으면
        CMPA   #$0A                     ; B8C7 810a     구간 5의 아랫길
        BEQ    loc_B8DB                 ; B8C9 2710
        LDA    #$12                     ; B8CB 8612     윗길 $12
        STA    <tmp_50                  ; B8CD 9750
        LDA    <<-$0C,Y                 ; B8CF a634     주인공이 X $68보다 오른쪽이면 오른쪽 끝에서
        CMPA   #$68                     ; B8D1 8168
        BHI    loc_B8D8                 ; B8D3 2203
        CLR    <tmp_51                  ; B8D5 0f51     왼쪽 끝
        RTS                             ; B8D7 39
loc_B8D8
        STA    <tmp_51                  ; B8D8 9751     오른쪽 끝
        RTS                             ; B8DA 39
loc_B8DB
        STA    <tmp_50                  ; B8DB 9750     아랫길에서는 언제나 오른쪽 끝
        STA    <tmp_51                  ; B8DD 9751
        RTS                             ; B8DF 39
loc_B8E0
        LDA    <<-$0A,Y                 ; B8E0 a636     구간 6: 아랫길 $9A에 있으면 그 길
        CMPA   #$9A                     ; B8E2 819a     구간 6의 아랫길
        BNE    loc_B8EA                 ; B8E4 2604
        STA    <tmp_50                  ; B8E6 9750
        BRA    loc_B8EE                 ; B8E8 2004
loc_B8EA
        LDA    #$A4                     ; B8EA 86a4     아니면 윗길 $A4
        STA    <tmp_50                  ; B8EC 9750
loc_B8EE
        LDA    <<-$0C,Y                 ; B8EE a634     주인공이 화면 오른쪽 절반(X >= $80)이면 오른쪽 끝에서
        BPL    loc_B8F5                 ; B8F0 2a03
        STA    <tmp_51                  ; B8F2 9751
        RTS                             ; B8F4 39
loc_B8F5
        CLR    <tmp_51                  ; B8F5 0f51     왼쪽 끝
        RTS                             ; B8F7 39
loc_B8F8
        BSR    thrower_pos_r3           ; B8F8 8d03     방 3의 자리를 구해
        JMP    thrower_place            ; B8FA 7eb86e   같은 방법으로 놓는다

* ---- thrower_pos_r3: 방 3에서 나타날 자리를 정한다 (방 1과 좌우가 반대인 구조)
thrower_pos_r3
        LDA    <<-$0E,Y                 ; B8FD a632     주인공의 구간
        BEQ    loc_B90F                 ; B8FF 270e     구간 0
        CMPA   #$06                     ; B901 8106     구간 6
        BEQ    loc_B937                 ; B903 2732
        CMPA   #$05                     ; B905 8105     구간 5
        BEQ    loc_B91C                 ; B907 2713
        LDD    #$5A00                   ; B909 cc5a00   구간 1-4: Y $5A의 왼쪽
        STD    <tmp_50                  ; B90C dd50
        RTS                             ; B90E 39
loc_B90F
        LDA    <<-$0A,Y                 ; B90F a636     구간 0: 아랫길 $9A
        CMPA   #$9A                     ; B911 819a     구간 0의 아랫길
        BEQ    loc_B917                 ; B913 2702
        LDA    #$A4                     ; B915 86a4     또는 윗길 $A4
loc_B917
        STA    <tmp_50                  ; B917 9750
        CLR    <tmp_51                  ; B919 0f51     언제나 왼쪽 끝
        RTS                             ; B91B 39
loc_B91C
        LDA    <<-$0A,Y                 ; B91C a636     구간 5: 아랫길 $52에 있으면
        CMPA   #$52                     ; B91E 8152     구간 5의 아랫길
        BEQ    loc_B932                 ; B920 2710
        LDA    #$5A                     ; B922 865a     윗길 $5A
        STA    <tmp_50                  ; B924 9750
        LDA    <<-$0C,Y                 ; B926 a634     주인공이 X $98보다 오른쪽이면 오른쪽 끝에서
        CMPA   #$98                     ; B928 8198
        BHI    loc_B92F                 ; B92A 2203
        CLR    <tmp_51                  ; B92C 0f51     왼쪽 끝
        RTS                             ; B92E 39
loc_B92F
        STA    <tmp_51                  ; B92F 9751     오른쪽 끝
        RTS                             ; B931 39
loc_B932
        STA    <tmp_50                  ; B932 9750     아랫길에서는 언제나 왼쪽 끝
        CLR    <tmp_51                  ; B934 0f51
        RTS                             ; B936 39
loc_B937
        LDA    <<-$0A,Y                 ; B937 a636     구간 6: 아랫길 $0A에 있으면 그 길
        CMPA   #$0A                     ; B939 810a     구간 6의 아랫길
        BNE    loc_B941                 ; B93B 2604
        STA    <tmp_50                  ; B93D 9750
        BRA    loc_B945                 ; B93F 2004
loc_B941
        LDA    #$12                     ; B941 8612     아니면 윗길 $12
        STA    <tmp_50                  ; B943 9750
loc_B945
        LDA    <<-$0C,Y                 ; B945 a634     화면 오른쪽 절반이면 오른쪽 끝에서
        BPL    loc_B94C                 ; B947 2a03
        STA    <tmp_51                  ; B949 9751
        RTS                             ; B94B 39
loc_B94C
        CLR    <tmp_51                  ; B94C 0f51     왼쪽 끝
        RTS                             ; B94E 39

* ---- thrower_enter: 상태 1. 10프레임 동안 한 픽셀씩 화면 안으로 들어온다
thrower_enter
        DEC    <<-$0D,X                 ; B94F 6a13     다 나왔으면 조준으로
        BEQ    loc_B961                 ; B951 270e
        LDA    <<-3,U                   ; B953 a65d     어느 쪽에서 나오는가
        BEQ    loc_B95C                 ; B955 2705
        DEC    <<-$0C,X                 ; B957 6a14     오른쪽 끝에서 왼쪽으로
        DEC    <<-$0C,U                 ; B959 6a54     든 물건도 함께
        RTS                             ; B95B 39
loc_B95C
        INC    <<-$0C,X                 ; B95C 6c14     왼쪽 끝에서 오른쪽으로
        INC    <<-$0C,U                 ; B95E 6c54
        RTS                             ; B960 39
loc_B961
        LDA    #$40                     ; B961 8640     $40프레임 동안 조준
        STA    <<-$0D,X                 ; B963 a713     조준 시간
        INC    <<-$0F,X                 ; B965 6c11     상태 2로
        RTS                             ; B967 39

* ---- thrower_aim: 상태 2. 조준이 끝나면 던진다
thrower_aim
        DEC    <<-$0D,X                 ; B968 6a13     조준 시간
        BNE    loc_B97B                 ; B96A 260f
        JSR    snd_hall_throw           ; B96C bdbd6b   던지는 소리
        LDA    #$B5                     ; B96F 86b5     던진 자세
        STA    <<-8,X                   ; B971 a718
        LDA    #$80                     ; B973 8680     $80프레임 뒤에 사라진다
        STA    <<-$0D,X                 ; B975 a713
        STA    <<2,U                    ; B977 a742     물건의 +$12를 켜서 날아가게 한다
        INC    <<-$0F,X                 ; B979 6c11     상태 3으로
loc_B97B
        RTS                             ; B97B 39

* ---- thrower_leave: 상태 3. 잠시 서 있다가 사라지고, 난이도에 따라 다음 등장 시각을 정한다
thrower_leave
        DEC    <<-$0D,X                 ; B97C 6a13     남은 시간
        BNE    loc_B97B                 ; B97E 26fb
        LDB    #$03                     ; B980 c603     3번 항목 = 다음 등장까지의 시간
        LDY    #level_tbl_corridor      ; B982 108eede4 방 1의 난이도 표
        JSR    level_param              ; B986 bdadb9
        STB    <<-$0D,X                 ; B989 e713     다음 등장까지 (두 프레임에 1씩 준다)
        CLRA                            ; B98B 4f
        STA    <<-$10,X                 ; B98C a710     인물을 지운다
        STA    <<-$0F,X                 ; B98E a711     상태 0으로
        STA    <<9,X                    ; B990 a709
        RTS                             ; B992 39

* ---- thrown_step: 날아가는 물건(obj3)의 상태별 처리
thrown_step
        LDA    <<-$10,U                 ; B993 a650     물건이 없으면 끝
        BEQ    loc_B97B                 ; B995 27e4
        LDA    <<2,U                    ; B997 a642     아직 손에 들려 있으면 끝
        BEQ    loc_B97B                 ; B999 27e0     아직 손에 있다
        LDY    #corridor_missile_tbl    ; B99B 108ef107 상태별 처리 표
        LDA    <<-$0F,U                 ; B99F a651
        LSLA                            ; B9A1 48
        JMP    [A,Y]                    ; B9A2 6eb6

* ---- thrown_fly: 상태 0. 화면 끝이나 정해진 장애물에 닿을 때까지 날아간다
thrown_fly
        BSR    thrown_move              ; B9A4 8d45     이번 프레임의 이동
        LDA    <<-$0C,U                 ; B9A6 a654
        LDB    <<-3,U                   ; B9A8 e65d     방향
        BNE    loc_B9B2                 ; B9AA 2606
        CMPA   #$E8                     ; B9AC 81e8     오른쪽으로: X $E8에서 끝
        BCS    loc_B9B8                 ; B9AE 2508     아직 끝이 아니면 장애물 검사
        BRA    thrown_break             ; B9B0 2023     화면 끝에 닿았다
loc_B9B2
        CMPA   #$18                     ; B9B2 8118     왼쪽으로: X $18에서 끝
        BHI    loc_B9B8                 ; B9B4 2202     아직 끝이 아니면 장애물 검사
        BRA    thrown_break             ; B9B6 201d
loc_B9B8
        LDA    <stage                   ; B9B8 9671     방마다 물건이 걸리는 자리가 있다
        CMPA   #$01                     ; B9BA 8101
        BNE    loc_B9E6                 ; B9BC 2628
        LDX    #thrown_stops_r1         ; B9BE 8ef10b   방 1의 장애물 세 곳
thrown_hit_check
        LDA    #$03                     ; B9C1 8603     세 곳을 차례로 본다
        STA    <tmp_50                  ; B9C3 9750
loc_B9C5
        LDA    <<-$0A,U                 ; B9C5 a656     같은 높이인가
        CMPA   <<1,X                    ; B9C7 a101     장애물의 Y
        BNE    loc_B9DF                 ; B9C9 2614
        LDB    <<-$0C,U                 ; B9CB e654     X 차이가
        SUBB   ,X                       ; B9CD e084     장애물의 X
        ADDB   #$03                     ; B9CF cb03     3픽셀 이내인가
        CMPB   #$06                     ; B9D1 c106
        BHI    loc_B9DF                 ; B9D3 220a     아니면 다음 자리
thrown_break
        LDD    #$40A0                   ; B9D5 cc40a0   $40프레임 동안 부딪힌 그림 $A0
        STA    <<-$0D,U                 ; B9D8 a753     부딪힌 그림을 보이는 시간
        STB    <<-8,U                   ; B9DA e758
        INC    <<-$0F,U                 ; B9DC 6c51     상태 1로
        RTS                             ; B9DE 39
loc_B9DF
        LEAX   <<2,X                    ; B9DF 3002     다음 장애물
        DEC    <tmp_50                  ; B9E1 0a50     남은 자리 수
        BNE    loc_B9C5                 ; B9E3 26e0
        RTS                             ; B9E5 39
loc_B9E6
        LDX    #thrown_stops_r3         ; B9E6 8ef111   방 3의 장애물 세 곳
        BRA    thrown_hit_check         ; B9E9 20d6

* ---- thrown_move: 물건을 진행 방향으로 옮긴다
* 보통은 프레임당 2픽셀 (mikie는 2.75). +$19가 켜지면(문에 맞은 경우, $C1E4) 5픽셀로 빨라진다.
thrown_move
        LDD    #$0200                   ; B9EB cc0200   속도 2픽셀 (8.8 고정소수점)
        STD    <tmp_53                  ; B9EE dd53
        LDA    <<9,U                    ; B9F0 a649     문에 맞았는가
        BEQ    loc_B9F9                 ; B9F2 2705
        LDD    #$0500                   ; B9F4 cc0500   속도 5픽셀
        STD    <tmp_53                  ; B9F7 dd53
loc_B9F9
        LDD    <<-$0C,U                 ; B9F9 ec54     지금 X
        TST    <<-3,U                   ; B9FB 6d5d     방향이 왼쪽이면 뺀다
        BNE    loc_BA04                 ; B9FD 2605
        ADDD   <tmp_53                  ; B9FF d353     오른쪽으로
        STD    <<-$0C,U                 ; BA01 ed54     새 X
        RTS                             ; BA03 39
loc_BA04
        SUBD   <tmp_53                  ; BA04 9353     왼쪽으로
        STD    <<-$0C,U                 ; BA06 ed54     새 X
        RTS                             ; BA08 39

* ---- thrown_end: 상태 1. $40프레임 뒤에 물건을 지운다
thrown_end
        DEC    <<-$0D,U                 ; BA09 6a53     부딪힌 그림을 보이는 시간
        BNE    loc_BA16                 ; BA0B 2609
        CLRA                            ; BA0D 4f
        STA    <<-$10,U                 ; BA0E a750     물건을 끄고
        STA    <<-$0F,U                 ; BA10 a751     상태와 표시를 처음으로
        STA    <<2,U                    ; BA12 a742     다시 손에 들린 상태
        STA    <<9,U                    ; BA14 a749
loc_BA16
        RTS                             ; BA16 39

* ---- dancer_kick: 방 2에서 주인공이 가까이 오면 춤추는 인물이 주인공 쪽으로 큰 동작을 한다
* 두 바퀴째(loops_done 0, 1)까지는 방에 들어온 지 $3000프레임(약 3분 25초)이 지나야 시작한다.
* obj2를 큰 동작의 바깥쪽 절반(? 뻗은 다리)으로 쓴다. 한 번에 한 명만 한다.
dancer_kick
        JSR    dancers_move             ; BA17 bdbad2   무리의 이동
        LDA    <loops_done              ; BA1A 9683     마친 바퀴 수
        CMPA   #$02                     ; BA1C 8102     둘 이상이면 바로
        BCC    loc_BA29                 ; BA1E 2409     바로 시작
        LDD    room_timer               ; BA20 fc30ab   방에 들어온 뒤의 프레임 수
        CMPD   #$3000                   ; BA23 10833000 $3000 미만이면 아직
        BCS    loc_BA94                 ; BA27 256b
loc_BA29
        LDX    #obj3_ix                 ; BA29 8e2cb8   X = 첫 번째 인물(obj3)
        LDU    #obj2_ix                 ; BA2C ce2c80   U = 동작의 바깥쪽 절반(obj2)
        TST    <<-$10,U                 ; BA2F 6d50     이미 누군가 하고 있으면 이어서 한다
        BNE    kick_follow              ; BA31 2662
        LDA    #$09                     ; BA33 8609     아홉 명
        STA    <tmp_50                  ; BA35 9750     남은 사람 수
kick_find
        LDA    <<-$0C,X                 ; BA37 a614     가로로 $18픽셀 이내이고
        SUBA   obj0_x                   ; BA39 b02c04   주인공 X
        ADDA   #$18                     ; BA3C 8b18
        CMPA   #$30                     ; BA3E 8130     (-$18..+$18)
        BHI    loc_BA8D                 ; BA40 224b     멀면 다음 사람
        LDA    <<-$0A,X                 ; BA42 a616     세로로도 $18픽셀 이내인
        SUBA   obj0_y                   ; BA44 b02c06   주인공 Y
        ADDA   #$18                     ; BA47 8b18     사람을 찾는다
        CMPA   #$30                     ; BA49 8130
        BHI    loc_BA8D                 ; BA4B 2240     멀면 다음 사람
        INC    <<-$10,U                 ; BA4D 6c50     바깥쪽 절반을 켠다
        INC    <$18,U                   ; BA4F 6cc818   위쪽 스프라이트도 켠다
        STX    ,U                       ; BA52 afc4     누가 하는지 기억
        LDB    <<-$0A,X                 ; BA54 e616     높이를 그 사람에게 맞춘다
        STB    <<-$0A,U                 ; BA56 e756
        ADDB   #$10                     ; BA58 cb10     두 번째 스프라이트는 16픽셀 위
        STB    <$1E,U                   ; BA5A e7c81e
        LDA    #$F0                     ; BA5D 86f0     기본은 16픽셀 왼쪽
        LDB    <<-$0C,X                 ; BA5F e614     주인공이 어느 쪽인가
        CMPB   obj0_x                   ; BA61 f12c04
        BHI    loc_BA6A                 ; BA64 2204
        NEGA                            ; BA66 40       주인공이 오른쪽이거나 같은 자리면 16픽셀 오른쪽
        CLRB                            ; BA67 5f       방향 0 = 오른쪽
        BRA    loc_BA6C                 ; BA68 2002
loc_BA6A
        LDB    #$01                     ; BA6A c601     방향 1 = 왼쪽
loc_BA6C
        STB    <<-3,U                   ; BA6C e75d     방향 기록
        STB    <tmp_51                  ; BA6E d751     바깥쪽 그림 번호로도 쓴다
        ADDA   <<-$0C,X                 ; BA70 ab14     바깥쪽 절반의 X
        STA    <<-$0C,U                 ; BA72 a754
        STA    <$1C,U                   ; BA74 a7c81c
        CLR    <<-4,X                   ; BA77 6f1c     두 애니메이션을 처음부터 맞춰 시작
        CLR    <<-4,U                   ; BA79 6f5c
        PSHS   U                        ; BA7B 3440
        LDU    #anim_room2_grab         ; BA7D cede7f   인물 쪽 그림, 번호 = 방향
        JSR    anim_set                 ; BA80 bd6660
        PULS   X                        ; BA83 3510     X = obj2
        LDU    #anim_room2_grab_2       ; BA85 cedea7   바깥쪽 그림
        LDB    <tmp_51                  ; BA88 d651
        JMP    anim_set                 ; BA8A 7e6660
loc_BA8D
        LEAX   <$38,X                   ; BA8D 308838   다음 사람
        DEC    <tmp_50                  ; BA90 0a50
        BNE    kick_find                ; BA92 26a3
loc_BA94
        RTS                             ; BA94 39

* 이미 시작한 동작: 바깥쪽 절반을 인물에 붙여 움직이고 네 번 되풀이하면 끝낸다.
kick_follow
        LDX    ,U                       ; BA95 aec4     X = 동작 중인 인물
        LDA    #$F0                     ; BA97 86f0     방향에 따라 16픽셀 왼쪽
        TST    <<-3,U                   ; BA99 6d5d
        BNE    loc_BA9E                 ; BA9B 2601
        NEGA                            ; BA9D 40       또는 오른쪽
loc_BA9E
        ADDA   <<-$0C,X                 ; BA9E ab14     인물의 좌표에 맞춘다
        LDB    <<-$0A,X                 ; BAA0 e616
        STA    <<-$0C,U                 ; BAA2 a754     obj2의 두 스프라이트
        STA    <$1C,U                   ; BAA4 a7c81c
        STB    <<-$0A,U                 ; BAA7 e756
        ADDB   #$10                     ; BAA9 cb10     위쪽 절반은 16픽셀 위
        STB    <$1E,U                   ; BAAB e7c81e
        EXG    U,X                      ; BAAE 1e31     X = obj2, U = 인물
        JSR    anim_step                ; BAB0 bd6667   바깥쪽 그림만 진행 (인물은 $AE25에서)
        LDA    <<-8,U                   ; BAB3 a658     인물이 마지막 그림(타일 $0A)이고
        CMPA   #$0A                     ; BAB5 810a
        BNE    loc_BAD1                 ; BAB7 2618
        TST    <<-4,U                   ; BAB9 6d5c     그 시간도 끝났으면
        BNE    loc_BAD1                 ; BABB 2614
        INC    <<2,X                    ; BABD 6c02     한 번 한 것으로 센다
        LDA    <<2,X                    ; BABF a602     되풀이한 횟수
        CMPA   #$04                     ; BAC1 8104     네 번 했는가
        BNE    loc_BAD1                 ; BAC3 260c
        CLR    <<2,X                    ; BAC5 6f02     횟수를 지우고
        CLR    <<-$10,X                 ; BAC7 6f10     obj2를 끈다
        CLR    <$18,X                   ; BAC9 6f8818
        LDD    #$DE6D                   ; BACC ccde6d   인물은 평소의 춤으로 되돌린다
        STD    <<-6,U                   ; BACF ed5a
loc_BAD1
        RTS                             ; BAD1 39

* ---- dancers_move: 춤추는 인물 아홉 명(obj3-obj11)의 이동
* +1 = 0이면 제자리(+$12, +$13)를 중심으로 +$14픽셀 안을 좌우로 오가고, 주인공이 가까우면 +1 = 1이 되어 원을 그리며 돈다.
* +$0D: 오갈 때는 0 오른쪽, 2 왼쪽. 원을 돌 때는 16방향 각도(0 위, 4 오른쪽, 8 아래, $0C 왼쪽).
dancers_move
        LDX    #obj3_ix                 ; BAD2 8e2cb8
        LDA    #$09                     ; BAD5 8609     아홉 명
        STA    <tmp_50                  ; BAD7 9750
dancer_loop
        TST    <<-$10,X                 ; BAD9 6d10     없는 자리는 건너뛴다
        LBEQ   dancer_next              ; BADB 102700cd
        LDA    <<-$0F,X                 ; BADF a611     원을 돌고 있는가
        BNE    dancer_circle            ; BAE1 2679     그렇다면 원 처리로
        BSR    dancer_sway              ; BAE3 8d47     좌우로 한 걸음
        LDA    <<6,X                    ; BAE5 a606     상태가 바뀐 뒤의 시간
        INCA                            ; BAE7 4c
        CMPA   #$0A                     ; BAE8 810a     10프레임 동안은 다시 바꾸지 않는다
        BHI    loc_BAF1                 ; BAEA 2205
        STA    <<6,X                    ; BAEC a706     시간만 기록
        JMP    dancer_next              ; BAEE 7ebbac
loc_BAF1
        JSR    dancer_at_home           ; BAF1 bdbbb6   제자리에 왔을 때만
        LBCC   dancer_next              ; BAF4 102400b4 원을 돌기 시작할 수 있다
        JSR    dancer_near_player       ; BAF8 bdbbce   주인공이 가까운가
        LBCC   dancer_next              ; BAFB 102400ad 멀면 계속 오간다
        LDD    <<2,X                    ; BAFF ec02     X를 제자리로 맞추고, B = 제자리 Y
        STA    <<-$0C,X                 ; BB01 a714
        STA    <$1C,X                   ; BB03 a7881c
        LDA    <<-3,X                   ; BB06 a61d     걷던 방향
        BNE    loc_BB16                 ; BB08 260c
        LDA    #$04                     ; BB0A 8604     오른쪽으로 걷던 중이면 각도 4에서 시작
        STA    <<-3,X                   ; BB0C a71d     각도 4
        CLRA                            ; BB0E 4f
        CMPB   obj0_y                   ; BB0F f12c06   주인공이 아래쪽이거나 같은 높이면 시계 방향
        BCC    loc_BB21                 ; BB12 240d
        BRA    loc_BB20                 ; BB14 200a     위쪽이면 반시계 방향
loc_BB16
        LDA    #$0C                     ; BB16 860c     왼쪽으로 걷던 중이면 각도 $0C에서 시작
        STA    <<-3,X                   ; BB18 a71d     각도 $0C
        CLRA                            ; BB1A 4f
        CMPB   obj0_y                   ; BB1B f12c06   주인공이 위쪽이면 시계 방향
        BCS    loc_BB21                 ; BB1E 2501
loc_BB20
        INCA                            ; BB20 4c       반시계 방향
loc_BB21
        STA    <<7,X                    ; BB21 a707     도는 방향: 0 시계, 1 반시계
        CLR    <<5,X                    ; BB23 6f05     각도를 바꿀 시간과
        CLR    <<6,X                    ; BB25 6f06     경과 시간을 처음부터
        INC    <<-$0F,X                 ; BB27 6c11     원을 도는 상태로
        JMP    dancer_next              ; BB29 7ebbac

* ---- dancer_sway: 제자리를 중심으로 좌우로 오간다 (프레임당 3/8픽셀)
dancer_sway
        LDA    <<-3,X                   ; BB2C a61d     방향
        BNE    loc_BB47                 ; BB2E 2617
        LDD    #$0060                   ; BB30 cc0060   오른쪽으로 $0060/256픽셀
        ADDD   <<-$0C,X                 ; BB33 e314
        STD    <<-$0C,X                 ; BB35 ed14
        STA    <$1C,X                   ; BB37 a7881c   위쪽 스프라이트도 함께
        LDB    <<4,X                    ; BB3A e604     제자리 + 범위에
        ADDB   <<2,X                    ; BB3C eb02
        CMPB   <<-$0C,X                 ; BB3E e114     닿았으면
        BNE    loc_BB5B                 ; BB40 2619     아직이면 그대로
        LDA    #$02                     ; BB42 8602     왼쪽으로 돌아선다
        STA    <<-3,X                   ; BB44 a71d
        RTS                             ; BB46 39
loc_BB47
        LDD    #$FFA0                   ; BB47 ccffa0   왼쪽으로 같은 속도
        ADDD   <<-$0C,X                 ; BB4A e314
        STD    <<-$0C,X                 ; BB4C ed14
        STA    <$1C,X                   ; BB4E a7881c   위쪽 스프라이트도 함께
        LDB    <<2,X                    ; BB51 e602     제자리 - 범위에 닿으면
        SUBB   <<4,X                    ; BB53 e004
        CMPB   <<-$0C,X                 ; BB55 e114
        BNE    loc_BB5B                 ; BB57 2602
        CLR    <<-3,X                   ; BB59 6f1d     오른쪽으로 돌아선다
loc_BB5B
        RTS                             ; BB5B 39

* 원을 도는 중: 제자리로 돌아왔을 때 주인공이 멀어졌으면 다시 좌우로 오간다.
dancer_circle
        BSR    dancer_circle_step       ; BB5C 8d2b     원을 따라 한 걸음
        LDA    <<6,X                    ; BB5E a606     돌기 시작한 뒤의 시간
        INCA                            ; BB60 4c
        CMPA   #$0A                     ; BB61 810a     10프레임 동안은 검사하지 않는다
        BHI    loc_BB69                 ; BB63 2204     넘었으면 검사
        STA    <<6,X                    ; BB65 a706
        BRA    dancer_next              ; BB67 2043
loc_BB69
        BSR    dancer_at_home           ; BB69 8d4b     제자리에 왔는가
        BCC    dancer_next              ; BB6B 243f
        BSR    dancer_near_player       ; BB6D 8d5f     주인공이 아직 가까우면
        BCS    dancer_next              ; BB6F 253b     한 바퀴 더
        LDD    <<2,X                    ; BB71 ec02     제자리에 정확히 맞춘다
        STA    <<-$0C,X                 ; BB73 a714
        STA    <$1C,X                   ; BB75 a7881c
        STB    <<-$0A,X                 ; BB78 e716     높이도
        ADDB   #$10                     ; BB7A cb10     위쪽 스프라이트
        STB    <$1E,X                   ; BB7C e7881e
        CLR    <<-$0F,X                 ; BB7F 6f11     오가는 상태로
        CLR    <<6,X                    ; BB81 6f06
        LDA    #$02                     ; BB83 8602     왼쪽부터 걷기 시작
        STA    <<-3,X                   ; BB85 a71d
        BRA    dancer_next              ; BB87 2023

* ---- dancer_circle_step: 정해진 프레임마다 각도를 1/16바퀴 돌리고 그 방향으로 움직인다
dancer_circle_step
        LDB    <<5,X                    ; BB89 e605     각도를 바꿀 때가 됐는가
        BNE    loc_BBA7                 ; BB8B 261a
        INCB                            ; BB8D 5c       시계 방향이면 +1
        TST    <<7,X                    ; BB8E 6d07     도는 방향
        BEQ    loc_BB93                 ; BB90 2701
        NEGB                            ; BB92 50       반시계 방향이면 -1
loc_BB93
        ADDB   <<-3,X                   ; BB93 eb1d     새 각도 (0-15)
        ANDB   #$0F                     ; BB95 c40f
        STB    <<-3,X                   ; BB97 e71d
        JSR    set_circle_velocity      ; BB99 bdbbfa   각도에 맞는 속도
        LDB    #$04                     ; BB9C c604     4번 항목 = 각도를 유지하는 시간 (길수록 큰 원)
        LDY    #level_tbl_room2         ; BB9E 108eee2c 방 2의 난이도 표
        JSR    level_param              ; BBA2 bdadb9
        STB    <<5,X                    ; BBA5 e705     다음에 각도를 바꿀 시간
loc_BBA7
        DEC    <<5,X                    ; BBA7 6a05     남은 시간 감소
        JMP    move_actor               ; BBA9 7eaa1c   속도만큼 이동
dancer_next
        LEAX   <$38,X                   ; BBAC 308838   다음 사람
        DEC    <tmp_50                  ; BBAF 0a50
        LBNE   dancer_loop              ; BBB1 1026ff24
        RTS                             ; BBB5 39

* ---- dancer_at_home: 제자리에서 4픽셀 이내면 C = 1
dancer_at_home
        LDA    <<-$0C,X                 ; BBB6 a614     제자리와의 가로 차이
        SUBA   <<2,X                    ; BBB8 a002
        ADDA   #$04                     ; BBBA 8b04     -4..+4
        CMPA   #$08                     ; BBBC 8108
        BHI    loc_BBCC                 ; BBBE 220c
        LDB    <<-$0A,X                 ; BBC0 e616     세로 차이
        SUBB   <<3,X                    ; BBC2 e003
        ADDB   #$04                     ; BBC4 cb04     -4..+4
        CMPB   #$08                     ; BBC6 c108
        BHI    loc_BBCC                 ; BBC8 2202
        COMA                            ; BBCA 43       제자리다
        RTS                             ; BBCB 39
loc_BBCC
        CLRA                            ; BBCC 4f       제자리가 아니다
        RTS                             ; BBCD 39

* ---- dancer_near_player: 주인공이 난이도에 따른 거리 안에 있으면 C = 1
dancer_near_player
        LDA    <<-$0C,X                 ; BBCE a614     주인공과의 가로 차이
        SUBA   obj0_x                   ; BBD0 b02c04
        STA    <want_dir_h              ; BBD3 9756
        LDB    #$05                     ; BBD5 c605     5번 항목 = 알아차리는 거리
        LDY    #level_tbl_room2         ; BBD7 108eee2c 방 2의 난이도 표
        JSR    level_param              ; BBDB bdadb9
        STB    <cost_a                  ; BBDE d758     거리 r
        TFR    B,A                      ; BBE0 1f98     거리의 두 배
        LSLA                            ; BBE2 48       비교용 2r
        STA    <want_dir_v              ; BBE3 9757
        ADDB   <want_dir_h              ; BBE5 db56     -r..+r 안인가
        CMPB   <want_dir_v              ; BBE7 d157
        BHI    loc_BBF8                 ; BBE9 220d
        LDB    <<-$0A,X                 ; BBEB e616     세로 차이도
        SUBB   obj0_y                   ; BBED f02c06
        ADDB   <cost_a                  ; BBF0 db58     같은 방법으로
        CMPB   <want_dir_v              ; BBF2 d157
        BHI    loc_BBF8                 ; BBF4 2202     세로로 멀다
        COMA                            ; BBF6 43       가깝다
        RTS                             ; BBF7 39
loc_BBF8
        CLRA                            ; BBF8 4f       멀다
        RTS                             ; BBF9 39

* ---- set_circle_velocity: 16방향 각도(B)를 속도(+$0E, +$10)로 바꾼다
* 4분의 1바퀴의 사인 표를 부호와 순서를 바꿔 네 번 쓴다. 최대 $80/256 = 프레임당 0.5픽셀.
set_circle_velocity
        TFR    B,A                      ; BBFA 1f98     사분면 안의 위치 0-3
        ANDA   #$03                     ; BBFC 8403     0-3
        LSLA                            ; BBFE 48
        LDU    #quarter_sine            ; BBFF cef117   (작은 성분, 큰 성분) 표
        LEAU   A,U                      ; BC02 33c6
        CLRA                            ; BC04 4f       속도의 상위 바이트는 0
        LSRB                            ; BC05 54       사분면 번호
        LSRB                            ; BC06 54
        BEQ    loc_BC25                 ; BC07 271c     0: 위에서 오른쪽으로
        CMPB   #$01                     ; BC09 c101     1: 오른쪽에서 아래로
        BEQ    loc_BC2E                 ; BC0B 2721
        CMPB   #$02                     ; BC0D c102     2: 아래에서 왼쪽으로
        BNE    loc_BC3C                 ; BC0F 262b
        LDB    ,U                       ; BC11 e6c4     X 속도 = -표[0]
        COMA                            ; BC13 43       두 바이트 부호 바꾸기
        COMB                            ; BC14 53
        ADDD   #$0001                   ; BC15 c30001
        STD    <<-2,X                   ; BC18 ed1e     X 속도 기록
        CLRA                            ; BC1A 4f
        LDB    <<1,U                    ; BC1B e641     Y 속도 = -표[1]
        COMA                            ; BC1D 43       부호 바꾸기
        COMB                            ; BC1E 53
        ADDD   #$0001                   ; BC1F c30001
        STD    ,X                       ; BC22 ed84     Y 속도 기록
        RTS                             ; BC24 39
loc_BC25
        LDB    ,U                       ; BC25 e6c4     X 속도 = 표[0]
        STD    <<-2,X                   ; BC27 ed1e
        LDB    <<1,U                    ; BC29 e641     Y 속도 = 표[1]
        STD    ,X                       ; BC2B ed84
        RTS                             ; BC2D 39
loc_BC2E
        LDB    <<1,U                    ; BC2E e641     X 속도 = 표[1]
        STD    <<-2,X                   ; BC30 ed1e
        LDB    ,U                       ; BC32 e6c4     Y 속도 = -표[0]
        COMA                            ; BC34 43       부호 바꾸기
        COMB                            ; BC35 53
        ADDD   #$0001                   ; BC36 c30001
        STD    ,X                       ; BC39 ed84
        RTS                             ; BC3B 39
loc_BC3C
        LDB    ,U                       ; BC3C e6c4     사분면 3: Y 속도 = 표[0]
        STD    ,X                       ; BC3E ed84
        LDB    <<1,U                    ; BC40 e641     X 속도 = -표[1]
        COMA                            ; BC42 43       부호 바꾸기
        COMB                            ; BC43 53
        ADDD   #$0001                   ; BC44 c30001
        STD    <<-2,X                   ; BC47 ed1e
        RTS                             ; BC49 39
