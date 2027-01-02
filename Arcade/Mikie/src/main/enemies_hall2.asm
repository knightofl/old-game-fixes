* enemies_hall2.asm - $B703 부터

* ---- chaser2_r1_seg0: 방 1 구간 0에 있는 obj13의 다음 방향
* 주인공도 구간 0이면 순찰(patrol_dir), 아니면 obj1과 같은 코드로 구간 출구를 향한다.
* X = 추적자, Y = 주인공. 돌려주는 B = 방향. chaser2의 표($F27D)에서 불린다.
chaser2_r1_seg0
        LDU    #corridor1_obj13_lanes   ; B703 cef28b   구간 0의 두 갈래 길 좌표
        LDA    <<-$0E,Y                 ; B706 a632     주인공의 구간 번호
        BEQ    patrol_dir               ; B708 271a     같은 구간이면 순찰
        JMP    corridor1_sec0_exit      ; B70A 7eb491   다르면 다음 구간으로 가는 길 찾기

* ---- chaser2_r1_seg5: 방 1 구간 5에 있는 obj13의 다음 방향
chaser2_r1_seg5
        LDU    #r1_bottom_limits        ; B70D ceda5d   구간 5의 길 좌표
        LDA    <<-$0E,Y                 ; B710 a632     주인공의 구간 번호
        CMPA   #$05                     ; B712 8105     주인공도 구간 5인가
        BEQ    patrol_dir               ; B714 270e     그렇다면 순찰
        JMP    corridor1_sec5_other     ; B716 7eb566   다른 구간이면 구간 5의 길 찾기로

* ---- chaser2_r1_seg6: 방 1 구간 6에 있는 obj13의 다음 방향
* 이 구간에서는 주인공이 다른 곳에 있으면 쫓아가지 않고 멈춘다.
chaser2_r1_seg6
        LDU    #r1_top_limits           ; B719 ceda62   구간 6의 길 좌표
        LDA    <<-$0E,Y                 ; B71C a632     주인공의 구간 번호
        CMPA   #$06                     ; B71E 8106     주인공도 구간 6인가
        BEQ    patrol_dir               ; B720 2702
        CLRB                            ; B722 5f       아니면 정지
        RTS                             ; B723 39

* ---- patrol_dir: 두 갈래 길을 오가는 순찰 방향을 정한다
* U = 길 기록 5바이트: 윗길 Y, 아랫길 Y, 막힌 구간의 X 시작과 끝(0 = 없음), 막힌 구간에서 지나갈 수 있는 Y.
* 주인공의 위치를 보지 않고 길을 따라 돌아다닌다. +$17 = 마지막 가로 방향, +$18 = 지금 방향, +$1B = 마지막으로 길을 바꾼 X.
* ? 원작 버그 후보: 방향이 0($B722, $B862에서 정지)이면 왼쪽 처리로 들어가고, +$1B에서 충분히 멀지 않으면 $B767이 0을 그대로 돌려줘 계속 서 있다.
patrol_dir
        LDA    <<8,X                    ; B724 a608     지금 가는 방향
        LSRA                            ; B726 44       1은 0으로, 나머지는 그대로 짝수로 만들어 표의 바이트 위치로 쓴다
        LSLA                            ; B727 48
        LDY    #obj13_roam_tbl          ; B728 108ef295 방향별 순찰 처리
        JMP    [A,Y]                    ; B72C 6eb6

* ---- patrol_left: 왼쪽으로 순찰 중
* 길을 바꾼 곳에서 충분히 멀어졌으면(마친 바퀴가 많을수록 짧은 거리) 다른 길로 옮겨 간다.
patrol_left
        JSR    step_ahead               ; B72E bdb7df   두 픽셀 앞의 위치
        BSR    can_stand                ; B731 8d57     그곳이 길 위인가
        BCS    patrol_blocked           ; B733 251d     막혔으면 방향 전환
patrol_far_check
        LDY    #obj13_turn_dist         ; B735 108ef29f 길을 바꾸는 간격 표
        LDA    <<-$0C,X                 ; B739 a614     마지막으로 길을 바꾼 X에서
        SUBA   <<$0B,X                  ; B73B a00b     얼마나 왔는지
        BCC    loc_B740                 ; B73D 2401     음수면
        NEGA                            ; B73F 40       절댓값
loc_B740
        LDB    <loops_done              ; B740 d683     마친 바퀴 수를 색인으로
        CMPB   #$04                     ; B742 c104     최대 3
        BCS    loc_B748                 ; B744 2502     네 단계까지만
        LDB    #$03                     ; B746 c603
loc_B748
        CMPA   B,Y                      ; B748 a1a5     간격보다 가까우면
        BCS    patrol_keep              ; B74A 251b     그대로 진행
        LDA    <<-$0C,X                 ; B74C a614     이 자리에서 길을 바꾼다
        STA    <<$0B,X                  ; B74E a70b     새 기준 위치로 기억
        BRA    patrol_change_aisle      ; B750 2023

* 가로로 더 갈 수 없을 때: 가능하면 다른 길로, 안 되면 뒤로 돈다.
patrol_blocked
        LDA    <<-$0A,X                 ; B752 a616     윗길에 있는가
        CMPA   ,U                       ; B754 a1c4     (윗길 Y와 비교)
        BNE    patrol_try_up            ; B756 2615     아니면 위로 올라가 본다
        JSR    check_lane_down          ; B758 bd83c4   아래로 내려갈 수 있는지 (C = 1이면 불가)
        BCC    patrol_go_down           ; B75B 240d     갈 수 있으면 아래로
patrol_turn_back
        LDB    <<7,X                    ; B75D e607     마지막 가로 방향을 뒤집는다: 1 -> 2
        LSRB                            ; B75F 54       비트 0이 1이면 왼쪽이었다
        BCC    loc_B764                 ; B760 2402
        LDB    #$02                     ; B762 c602     왼쪽이었으면 오른쪽
loc_B764
        STB    <<7,X                    ; B764 e707     오른쪽이었으면 왼쪽(1)
        RTS                             ; B766 39
patrol_keep
        LDB    <<8,X                    ; B767 e608     지금 방향 유지
        RTS                             ; B769 39
patrol_go_down
        LDB    #$08                     ; B76A c608     아래로
        RTS                             ; B76C 39
patrol_try_up
        JSR    check_lane_up            ; B76D bd83e0   위로 올라갈 수 있는지
        BCS    patrol_turn_back         ; B770 25eb     막혔으면 뒤로 돈다
        LDB    #$04                     ; B772 c604     위로
        RTS                             ; B774 39
patrol_change_aisle
        LDA    <<-$0A,X                 ; B775 a616     윗길이면 아래로, 아랫길이면 위로
        CMPA   ,U                       ; B777 a1c4
        BNE    loc_B782                 ; B779 2607     아랫길에 있으면 위로
        JSR    check_lane_down          ; B77B bd83c4   내려갈 수 있는지
        BCC    patrol_go_down           ; B77E 24ea     갈 수 있으면 아래로
        BRA    patrol_keep              ; B780 20e5     안 되면 계속 직진
loc_B782
        JSR    check_lane_up            ; B782 bd83e0   올라갈 수 있는지
        BCS    patrol_keep              ; B785 25e0     안 되면 계속 직진
        LDB    #$04                     ; B787 c604     위로
        RTS                             ; B789 39

* ---- can_stand: 좌표가 길 위인지 검사한다
* 입력 A = X, B = Y, U = 길 기록. C = 1이면 갈 수 없는 곳.
can_stand
        CMPB   ,U                       ; B78A e1c4     윗길보다 위면 불가
        BHI    loc_B7AC                 ; B78C 221e     윗길 위쪽
        CMPB   <<1,U                    ; B78E e141     아랫길보다 아래면 불가
        BCS    loc_B7AC                 ; B790 251a     아랫길 아래쪽
        CMPA   #$18                     ; B792 8118     왼쪽 벽 $18
        BCS    loc_B7AC                 ; B794 2516
        CMPA   #$EA                     ; B796 81ea     오른쪽 벽 $EA
        BHI    loc_B7AC                 ; B798 2212
        TST    <<2,U                    ; B79A 6d42     막힌 구간이 없는 길이면 통과
        BEQ    loc_B7AA                 ; B79C 270c
        CMPB   <<4,U                    ; B79E e144     막힌 구간에서도 이 Y는 지나갈 수 있다
        BEQ    loc_B7AA                 ; B7A0 2708
        CMPA   <<2,U                    ; B7A2 a142     막힌 구간의 왼쪽이면 통과
        BCS    loc_B7AA                 ; B7A4 2504     막힌 구간 왼쪽은 통과
        CMPA   <<3,U                    ; B7A6 a143     막힌 구간 안이면 불가
        BLS    loc_B7AC                 ; B7A8 2302
loc_B7AA
        CLRA                            ; B7AA 4f       C = 0: 갈 수 있다
        RTS                             ; B7AB 39
loc_B7AC
        COMA                            ; B7AC 43       C = 1: 갈 수 없다
        RTS                             ; B7AD 39

* ---- patrol_right: 오른쪽으로 순찰 중. 처리는 patrol_left와 같다
patrol_right
        BSR    step_ahead               ; B7AE 8d2f     두 픽셀 오른쪽
        BSR    can_stand                ; B7B0 8dd8     길 위인가
        BCS    patrol_blocked           ; B7B2 259e     막혔으면 방향 전환
        JMP    patrol_far_check         ; B7B4 7eb735   아니면 길을 바꿀 때인지 본다

* ---- patrol_up: 위로 옮겨 가는 중
patrol_up
        BRA    patrol_vertical          ; B7B7 2000     바로 다음 명령으로 가는, 하는 일 없는 분기

* ---- patrol_vertical: 위아래로 옮겨 가는 중. 길 끝에 닿으면 다시 가로로 걷는다
patrol_vertical
        BSR    step_ahead               ; B7B9 8d24     진행 방향으로 두 픽셀 앞
        BSR    can_stand                ; B7BB 8dcd     아직 두 길 사이면
        BCS    loc_B7C2                 ; B7BD 2503
        LDB    <<8,X                    ; B7BF e608     계속 간다
        RTS                             ; B7C1 39
loc_B7C2
        LDA    <<8,X                    ; B7C2 a608     어느 길에 닿았는지: 위로 가던 중이면 윗길
        CMPA   #$04                     ; B7C4 8104     위(4)로 가던 중인가
        BEQ    loc_B7CC                 ; B7C6 2704
        LDA    <<1,U                    ; B7C8 a641     아래로 가던 중이면 아랫길 Y
        BRA    loc_B7CE                 ; B7CA 2002
loc_B7CC
        LDA    ,U                       ; B7CC a6c4     윗길 Y
loc_B7CE
        STA    <tmp_50                  ; B7CE 9750     도착한 길의 Y
        LDA    <<7,X                    ; B7D0 a607     전에 걷던 가로 방향으로
        LSRA                            ; B7D2 44       1은 0으로 바꿔 표의 위치로
        LSLA                            ; B7D3 48
        BSR    step_ahead               ; B7D4 8d09     두 픽셀 앞의 X를 구하고
        LDB    <tmp_50                  ; B7D6 d650     Y는 도착한 길로 바꿔
        BSR    can_stand                ; B7D8 8db0     갈 수 있는지 본다
        BCS    patrol_turn_back         ; B7DA 2581     막혔으면 반대쪽으로
        LDB    <<7,X                    ; B7DC e607     전에 걷던 방향으로 계속
        RTS                             ; B7DE 39

* ---- step_ahead: 방향 A로 두 픽셀 앞의 좌표를 D(A = X, B = Y)로 구한다
step_ahead
        LDY    #obj13_probe_offset      ; B7DF 108ef2a3 방향별 (dx, dy) 표, 색인은 짝수 방향 값
        LDD    A,Y                      ; B7E3 eca6
        ADDA   <<-$0C,X                 ; B7E5 ab14     X + dx
        ADDB   <<-$0A,X                 ; B7E7 eb16     Y + dy
        RTS                             ; B7E9 39

* ---- room3_chaser2: 방 3의 obj13 (방 1의 $B6B0과 같은 구성)
* 들어온 뒤 $20프레임은 움직이지 않고, 가로에서 세로로 방향을 바꿀 때도 $20프레임 멈춘다.
room3_chaser2
        LDX    #obj13_ix                ; B7EA 8e2ee8
        TST    <<-$10,X                 ; B7ED 6d10     없으면 끝
        BEQ    loc_B83C                 ; B7EF 274b     끝
        LDA    <<-$0F,X                 ; B7F1 a611     상태 $0A = 문이나 박치기에 맞아 쓰러진 상태
        CMPA   #$0A                     ; B7F3 810a
        LBEQ   enemy_down               ; B7F5 1027f81f 일어날 때까지 기다리는 처리로
        LDA    <<$0C,X                  ; B7F9 a60c     등장 직후의 대기 시간
        CMPA   #$20                     ; B7FB 8120     $20프레임이 지났는가
        BHI    loc_B802                 ; B7FD 2203
        INC    <<$0C,X                  ; B7FF 6c0c     아직이면 세기만 한다
        RTS                             ; B801 39
loc_B802
        LDA    <<3,X                    ; B802 a603     방향 전환 뒤 멈춰 있는가
        BEQ    loc_B80D                 ; B804 2707
        DEC    <<4,X                    ; B806 6a04     멈춤 시간 감소
        BNE    loc_B80C                 ; B808 2602     아직 멈춰 있다
        CLR    <<3,X                    ; B80A 6f03     다 지났으면 다시 움직인다
loc_B80C
        RTS                             ; B80C 39
loc_B80D
        LDU    #corridor3_obj13_tbl     ; B80D cef2ad   방 3의 구간별 처리 표
        LDY    #obj0_ix                 ; B810 108e2c10 Y = 주인공
        LDA    <<8,X                    ; B814 a608     이전 방향을 보관
        PSHS   A                        ; B816 3402
        LDA    <<-$0E,X                 ; B818 a612     자기 구간 번호로
        LSLA                            ; B81A 48
        JSR    [A,U]                    ; B81B add6     새 방향을 B로 얻는다
        PULS   A                        ; B81D 3502     A = 이전 방향, B = 새 방향
        BITA   #$0C                     ; B81F 850c     이전이 세로 방향이었으면 멈추지 않는다
        BNE    loc_B82D                 ; B821 260a
        BITB   #$0C                     ; B823 c50c     새 방향이 가로여도 멈추지 않는다
        BEQ    loc_B82D                 ; B825 2706
        LDA    #$20                     ; B827 8620     가로에서 세로로 바뀌면 $20프레임 멈춤
        STA    <<4,X                    ; B829 a704
        STA    <<3,X                    ; B82B a703
loc_B82D
        STB    <<8,X                    ; B82D e708     새 방향 기록
        JSR    turn_on_stairs           ; B82F bd8327   보는 방향이 달라졌는지
        BCC    loc_B837                 ; B832 2403
        JSR    set_walk_anim            ; B834 bd7d6b   달라졌으면 그 방향의 걷기 그림으로
loc_B837
        LDB    <<8,X                    ; B837 e608     이동 방향
        JSR    stairs_room3_move        ; B839 bd82ff   방 3의 구간 규칙에 따라 이동
loc_B83C
        RTS                             ; B83C 39

* ---- chaser2_r3_seg0: 방 3 구간 0에 있는 obj13의 다음 방향
chaser2_r3_seg0
        LDU    #corridor3_obj13_lanes   ; B83D cef290   구간 0의 길 좌표
        LDA    <<-$0E,Y                 ; B840 a632     주인공의 구간
        LBEQ   patrol_dir               ; B842 1027fede 같은 구간이면 순찰
        JMP    corridor3_sec0_exit      ; B846 7eb5ff   다르면 구간 출구로

* ---- chaser2_r3_seg5: 방 3 구간 5에 있는 obj13의 다음 방향
chaser2_r3_seg5
        LDU    #r3_mid_limits           ; B849 ceda4e   구간 5의 길 좌표
        LDA    <<-$0E,Y                 ; B84C a632     주인공의 구간
        CMPA   #$05                     ; B84E 8105     주인공도 구간 5인가
        LBEQ   patrol_dir               ; B850 1027fed0 그렇다면 순찰
        JMP    corridor3_sec5_other     ; B854 7eb66a

* ---- chaser2_r3_seg6: 방 3 구간 6에 있는 obj13의 다음 방향. 주인공이 다른 곳이면 정지
chaser2_r3_seg6
        LDU    #r3_bottom_limits        ; B857 ceda53   구간 6의 길 좌표
        LDA    <<-$0E,Y                 ; B85A a632     주인공의 구간
        CMPA   #$06                     ; B85C 8106     주인공도 구간 6인가
        LBEQ   patrol_dir               ; B85E 1027fec2 그렇다면 순찰
        CLRB                            ; B862 5f       아니면 정지
        RTS                             ; B863 39

* ---- hall_thrower: 복도에서 물건을 던지는 인물(obj2)과 날아가는 물건(obj3)을 처리한다
* obj2 상태(+1): 0 대기, 1 화면 끝에서 걸어 나옴, 2 조준, 3 던진 뒤. +3 = 남은 시간.
* obj3 상태(+1): 0 날아감, 1 부딪혀 멈춤. +$0D는 진행 방향(0 = 오른쪽).
hall_thrower
        LDX    #obj2_ix                 ; B864 8e2c80   X = 던지는 인물
        LDU    #obj3_ix                 ; B867 ce2cb8   U = 물건
        LDY    #corridor_thrower_tbl    ; B86A 108ef2bb
        LDA    <<-$0F,X                 ; B86E a611     상태별 처리
        LSLA                            ; B870 48
        JSR    [A,Y]                    ; B871 adb6
        JMP    thrown_step              ; B873 7eb9b9   이어서 물건을 움직인다

* ---- thrower_wait: 상태 0. 다음 등장까지 기다렸다가 주인공이 있는 길의 화면 끝에 나타난다
thrower_wait
        LDA    <frame_lo                ; B876 9622     두 프레임에 한 번만 센다
        ANDA   #$01                     ; B878 8401
        BNE    loc_B8CB                 ; B87A 264f     홀수 프레임은 쉰다
        DEC    <<-$0D,X                 ; B87C 6a13     등장까지 남은 시간
        BNE    loc_B8CB                 ; B87E 264b
        LDY    #obj0_ix                 ; B880 108e2c10 Y = 주인공
        LDA    #$01                     ; B884 8601
        STA    <<-$10,U                 ; B886 a750     두 스프라이트를 모두 켠다
        STA    <<-$10,X                 ; B888 a710
        LDA    <stage                   ; B88A 9671     방 1과 방 3은
        CMPA   #$01                     ; B88C 8101
        LBNE   loc_B91E                 ; B88E 1026008c 나타날 자리를 따로 정한다
        BSR    thrower_pos_r1           ; B892 8d38     방 1의 자리: tmp_50 = Y, tmp_51 = 0이면 왼쪽 끝
thrower_place
        LDA    <tmp_50                  ; B894 9650     주인공이 다니는 길의 높이에 맞춘다
        STA    <<-$0A,X                 ; B896 a716     인물과
        STA    <<-$0A,U                 ; B898 a756     물건의 Y
        LDA    <tmp_51                  ; B89A 9651     어느 쪽 끝인가
        BNE    loc_B8A9                 ; B89C 260b
        CLR    <<-3,U                   ; B89E 6f5d     물건은 오른쪽으로 날아간다
        LDA    #$50                     ; B8A0 8650     오른쪽을 보는 그림
        STA    <<-7,X                   ; B8A2 a719
        LDD    #$0610                   ; B8A4 cc0610   인물 X = 6, 물건 X = $10
        BRA    loc_B8B6                 ; B8A7 200d
loc_B8A9
        LDD    #$FAF0                   ; B8A9 ccfaf0   오른쪽 끝: 인물 X = $FA, 물건 X = $F0
        STA    <<-3,U                   ; B8AC a75d     물건은 왼쪽으로 날아간다
        PSHS   A                        ; B8AE 3402
        LDA    #$70                     ; B8B0 8670     왼쪽을 보는 그림
        STA    <<-7,X                   ; B8B2 a719
        PULS   A                        ; B8B4 3502
loc_B8B6
        STA    <<-$0C,X                 ; B8B6 a714     인물과 물건의 X
        STB    <<-$0C,U                 ; B8B8 e754
        LDD    #$B4BC                   ; B8BA ccb4bc   든 자세 $B4, 물건 $BC
        STA    <<-8,X                   ; B8BD a718     인물의 타일
        STB    <<-8,U                   ; B8BF e758     물건의 타일
        LDA    #$70                     ; B8C1 8670     물건의 속성
        STA    <<-7,U                   ; B8C3 a759
        LDA    #$0A                     ; B8C5 860a     10프레임 동안 걸어 나온다
        STA    <<-$0D,X                 ; B8C7 a713     나오는 시간
        INC    <<-$0F,X                 ; B8C9 6c11     상태 1로
loc_B8CB
        RTS                             ; B8CB 39

* ---- thrower_pos_r1: 방 1에서 나타날 자리를 정한다
* 결과: tmp_50 = Y, tmp_51 = 0이면 왼쪽 끝, 아니면 오른쪽 끝. 주인공의 구간과 위치를 따른다.
thrower_pos_r1
        LDA    <<-$0E,Y                 ; B8CC a632     주인공의 구간
        BEQ    loc_B8DE                 ; B8CE 270e     구간 0
        CMPA   #$06                     ; B8D0 8106     구간 6
        BEQ    loc_B906                 ; B8D2 2732
        CMPA   #$05                     ; B8D4 8105     구간 5
        BEQ    loc_B8EB                 ; B8D6 2713
        LDD    #$1201                   ; B8D8 cc1201   구간 1-4(층 사이): 아래층 Y $12의 오른쪽
        STD    <tmp_50                  ; B8DB dd50     두 값을 한 번에
        RTS                             ; B8DD 39
loc_B8DE
        LDA    <<-$0A,Y                 ; B8DE a636     구간 0: 주인공이 아랫길($52)에 있으면 그 길
        CMPA   #$52                     ; B8E0 8152
        BEQ    loc_B8E6                 ; B8E2 2702
        LDA    #$5C                     ; B8E4 865c     아니면 윗길 $5C
loc_B8E6
        STA    <tmp_50                  ; B8E6 9750     정한 Y를
        STA    <tmp_51                  ; B8E8 9751     오른쪽 끝
        RTS                             ; B8EA 39
loc_B8EB
        LDA    <<-$0A,Y                 ; B8EB a636     구간 5: 아랫길 $0A에 있으면
        CMPA   #$0A                     ; B8ED 810a     구간 5의 아랫길
        BEQ    loc_B901                 ; B8EF 2710
        LDA    #$12                     ; B8F1 8612     윗길 $12
        STA    <tmp_50                  ; B8F3 9750
        LDA    <<-$0C,Y                 ; B8F5 a634     주인공이 X $68보다 오른쪽이면 오른쪽 끝에서
        CMPA   #$68                     ; B8F7 8168
        BHI    loc_B8FE                 ; B8F9 2203
        CLR    <tmp_51                  ; B8FB 0f51     왼쪽 끝
        RTS                             ; B8FD 39
loc_B8FE
        STA    <tmp_51                  ; B8FE 9751     오른쪽 끝
        RTS                             ; B900 39
loc_B901
        STA    <tmp_50                  ; B901 9750     아랫길에서는 언제나 오른쪽 끝
        STA    <tmp_51                  ; B903 9751
        RTS                             ; B905 39
loc_B906
        LDA    <<-$0A,Y                 ; B906 a636     구간 6: 아랫길 $9A에 있으면 그 길
        CMPA   #$9A                     ; B908 819a     구간 6의 아랫길
        BNE    loc_B910                 ; B90A 2604
        STA    <tmp_50                  ; B90C 9750
        BRA    loc_B914                 ; B90E 2004
loc_B910
        LDA    #$A4                     ; B910 86a4     아니면 윗길 $A4
        STA    <tmp_50                  ; B912 9750
loc_B914
        LDA    <<-$0C,Y                 ; B914 a634     주인공이 화면 오른쪽 절반(X >= $80)이면 오른쪽 끝에서
        BPL    loc_B91B                 ; B916 2a03
        STA    <tmp_51                  ; B918 9751
        RTS                             ; B91A 39
loc_B91B
        CLR    <tmp_51                  ; B91B 0f51     왼쪽 끝
        RTS                             ; B91D 39
loc_B91E
        BSR    thrower_pos_r3           ; B91E 8d03     방 3의 자리를 구해
        JMP    thrower_place            ; B920 7eb894   같은 방법으로 놓는다

* ---- thrower_pos_r3: 방 3에서 나타날 자리를 정한다 (방 1과 좌우가 반대인 구조)
thrower_pos_r3
        LDA    <<-$0E,Y                 ; B923 a632     주인공의 구간
        BEQ    loc_B935                 ; B925 270e     구간 0
        CMPA   #$06                     ; B927 8106     구간 6
        BEQ    loc_B95D                 ; B929 2732
        CMPA   #$05                     ; B92B 8105     구간 5
        BEQ    loc_B942                 ; B92D 2713
        LDD    #$5A00                   ; B92F cc5a00   구간 1-4: Y $5A의 왼쪽
        STD    <tmp_50                  ; B932 dd50
        RTS                             ; B934 39
loc_B935
        LDA    <<-$0A,Y                 ; B935 a636     구간 0: 아랫길 $9A
        CMPA   #$9A                     ; B937 819a     구간 0의 아랫길
        BEQ    loc_B93D                 ; B939 2702
        LDA    #$A4                     ; B93B 86a4     또는 윗길 $A4
loc_B93D
        STA    <tmp_50                  ; B93D 9750
        CLR    <tmp_51                  ; B93F 0f51     언제나 왼쪽 끝
        RTS                             ; B941 39
loc_B942
        LDA    <<-$0A,Y                 ; B942 a636     구간 5: 아랫길 $52에 있으면
        CMPA   #$52                     ; B944 8152     구간 5의 아랫길
        BEQ    loc_B958                 ; B946 2710
        LDA    #$5A                     ; B948 865a     윗길 $5A
        STA    <tmp_50                  ; B94A 9750
        LDA    <<-$0C,Y                 ; B94C a634     주인공이 X $98보다 오른쪽이면 오른쪽 끝에서
        CMPA   #$98                     ; B94E 8198
        BHI    loc_B955                 ; B950 2203
        CLR    <tmp_51                  ; B952 0f51     왼쪽 끝
        RTS                             ; B954 39
loc_B955
        STA    <tmp_51                  ; B955 9751     오른쪽 끝
        RTS                             ; B957 39
loc_B958
        STA    <tmp_50                  ; B958 9750     아랫길에서는 언제나 왼쪽 끝
        CLR    <tmp_51                  ; B95A 0f51
        RTS                             ; B95C 39
loc_B95D
        LDA    <<-$0A,Y                 ; B95D a636     구간 6: 아랫길 $0A에 있으면 그 길
        CMPA   #$0A                     ; B95F 810a     구간 6의 아랫길
        BNE    loc_B967                 ; B961 2604
        STA    <tmp_50                  ; B963 9750
        BRA    loc_B96B                 ; B965 2004
loc_B967
        LDA    #$12                     ; B967 8612     아니면 윗길 $12
        STA    <tmp_50                  ; B969 9750
loc_B96B
        LDA    <<-$0C,Y                 ; B96B a634     화면 오른쪽 절반이면 오른쪽 끝에서
        BPL    loc_B972                 ; B96D 2a03
        STA    <tmp_51                  ; B96F 9751
        RTS                             ; B971 39
loc_B972
        CLR    <tmp_51                  ; B972 0f51     왼쪽 끝
        RTS                             ; B974 39

* ---- thrower_enter: 상태 1. 10프레임 동안 한 픽셀씩 화면 안으로 들어온다
thrower_enter
        DEC    <<-$0D,X                 ; B975 6a13     다 나왔으면 조준으로
        BEQ    loc_B987                 ; B977 270e
        LDA    <<-3,U                   ; B979 a65d     어느 쪽에서 나오는가
        BEQ    loc_B982                 ; B97B 2705
        DEC    <<-$0C,X                 ; B97D 6a14     오른쪽 끝에서 왼쪽으로
        DEC    <<-$0C,U                 ; B97F 6a54     든 물건도 함께
        RTS                             ; B981 39
loc_B982
        INC    <<-$0C,X                 ; B982 6c14     왼쪽 끝에서 오른쪽으로
        INC    <<-$0C,U                 ; B984 6c54
        RTS                             ; B986 39
loc_B987
        LDA    #$40                     ; B987 8640     $40프레임 동안 조준
        STA    <<-$0D,X                 ; B989 a713     조준 시간
        INC    <<-$0F,X                 ; B98B 6c11     상태 2로
        RTS                             ; B98D 39

* ---- thrower_aim: 상태 2. 조준이 끝나면 던진다
thrower_aim
        DEC    <<-$0D,X                 ; B98E 6a13     조준 시간
        BNE    loc_B9A1                 ; B990 260f
        JSR    snd_hall_throw           ; B992 bdbd91   던지는 소리
        LDA    #$B5                     ; B995 86b5     던진 자세
        STA    <<-8,X                   ; B997 a718
        LDA    #$80                     ; B999 8680     $80프레임 뒤에 사라진다
        STA    <<-$0D,X                 ; B99B a713
        STA    <<2,U                    ; B99D a742     물건의 +$12를 켜서 날아가게 한다
        INC    <<-$0F,X                 ; B99F 6c11     상태 3으로
loc_B9A1
        RTS                             ; B9A1 39

* ---- thrower_leave: 상태 3. 잠시 서 있다가 사라지고, 난이도에 따라 다음 등장 시각을 정한다
thrower_leave
        DEC    <<-$0D,X                 ; B9A2 6a13     남은 시간
        BNE    loc_B9A1                 ; B9A4 26fb
        LDB    #$03                     ; B9A6 c603     3번 항목 = 다음 등장까지의 시간
        LDY    #level_tbl_corridor      ; B9A8 108eefa0 방 1의 난이도 표
        JSR    level_param              ; B9AC bdadbf
        STB    <<-$0D,X                 ; B9AF e713     다음 등장까지 (두 프레임에 1씩 준다)
        CLRA                            ; B9B1 4f
        STA    <<-$10,X                 ; B9B2 a710     인물을 지운다
        STA    <<-$0F,X                 ; B9B4 a711     상태 0으로
        STA    <<9,X                    ; B9B6 a709
        RTS                             ; B9B8 39

* ---- thrown_step: 날아가는 물건(obj3)의 상태별 처리
thrown_step
        LDA    <<-$10,U                 ; B9B9 a650     물건이 없으면 끝
        BEQ    loc_B9A1                 ; B9BB 27e4
        LDA    <<2,U                    ; B9BD a642     아직 손에 들려 있으면 끝
        BEQ    loc_B9A1                 ; B9BF 27e0     아직 손에 있다
        LDY    #corridor_missile_tbl    ; B9C1 108ef2c3 상태별 처리 표
        LDA    <<-$0F,U                 ; B9C5 a651
        LSLA                            ; B9C7 48
        JMP    [A,Y]                    ; B9C8 6eb6

* ---- thrown_fly: 상태 0. 화면 끝이나 정해진 장애물에 닿을 때까지 날아간다
thrown_fly
        BSR    thrown_move              ; B9CA 8d45     이번 프레임의 이동
        LDA    <<-$0C,U                 ; B9CC a654
        LDB    <<-3,U                   ; B9CE e65d     방향
        BNE    loc_B9D8                 ; B9D0 2606
        CMPA   #$E8                     ; B9D2 81e8     오른쪽으로: X $E8에서 끝
        BCS    loc_B9DE                 ; B9D4 2508     아직 끝이 아니면 장애물 검사
        BRA    thrown_break             ; B9D6 2023     화면 끝에 닿았다
loc_B9D8
        CMPA   #$18                     ; B9D8 8118     왼쪽으로: X $18에서 끝
        BHI    loc_B9DE                 ; B9DA 2202     아직 끝이 아니면 장애물 검사
        BRA    thrown_break             ; B9DC 201d
loc_B9DE
        LDA    <stage                   ; B9DE 9671     방마다 물건이 걸리는 자리가 있다
        CMPA   #$01                     ; B9E0 8101
        BNE    loc_BA0C                 ; B9E2 2628
        LDX    #thrown_stops_r1         ; B9E4 8ef2c7   방 1의 장애물 세 곳
thrown_hit_check
        LDA    #$03                     ; B9E7 8603     세 곳을 차례로 본다
        STA    <tmp_50                  ; B9E9 9750
loc_B9EB
        LDA    <<-$0A,U                 ; B9EB a656     같은 높이인가
        CMPA   <<1,X                    ; B9ED a101     장애물의 Y
        BNE    loc_BA05                 ; B9EF 2614
        LDB    <<-$0C,U                 ; B9F1 e654     X 차이가
        SUBB   ,X                       ; B9F3 e084     장애물의 X
        ADDB   #$03                     ; B9F5 cb03     3픽셀 이내인가
        CMPB   #$06                     ; B9F7 c106
        BHI    loc_BA05                 ; B9F9 220a     아니면 다음 자리
thrown_break
        LDD    #$40A0                   ; B9FB cc40a0   $40프레임 동안 부딪힌 그림 $A0
        STA    <<-$0D,U                 ; B9FE a753     부딪힌 그림을 보이는 시간
        STB    <<-8,U                   ; BA00 e758
        INC    <<-$0F,U                 ; BA02 6c51     상태 1로
        RTS                             ; BA04 39
loc_BA05
        LEAX   <<2,X                    ; BA05 3002     다음 장애물
        DEC    <tmp_50                  ; BA07 0a50     남은 자리 수
        BNE    loc_B9EB                 ; BA09 26e0
        RTS                             ; BA0B 39
loc_BA0C
        LDX    #thrown_stops_r3         ; BA0C 8ef2cd   방 3의 장애물 세 곳
        BRA    thrown_hit_check         ; BA0F 20d6

* ---- thrown_move: 물건을 진행 방향으로 옮긴다
* 보통은 프레임당 2.75픽셀. +$19가 켜지면(문에 맞은 경우, $C2EB) 5픽셀로 빨라진다.
thrown_move
        LDD    #$02C0                   ; BA11 cc02c0   속도 2.75픽셀 (8.8 고정소수점)
        STD    <tmp_53                  ; BA14 dd53
        LDA    <<9,U                    ; BA16 a649     문에 맞았는가
        BEQ    loc_BA1F                 ; BA18 2705
        LDD    #$0500                   ; BA1A cc0500   속도 5픽셀
        STD    <tmp_53                  ; BA1D dd53
loc_BA1F
        LDD    <<-$0C,U                 ; BA1F ec54     지금 X
        TST    <<-3,U                   ; BA21 6d5d     방향이 왼쪽이면 뺀다
        BNE    loc_BA2A                 ; BA23 2605
        ADDD   <tmp_53                  ; BA25 d353     오른쪽으로
        STD    <<-$0C,U                 ; BA27 ed54     새 X
        RTS                             ; BA29 39
loc_BA2A
        SUBD   <tmp_53                  ; BA2A 9353     왼쪽으로
        STD    <<-$0C,U                 ; BA2C ed54     새 X
        RTS                             ; BA2E 39

* ---- thrown_end: 상태 1. $40프레임 뒤에 물건을 지운다
thrown_end
        DEC    <<-$0D,U                 ; BA2F 6a53     부딪힌 그림을 보이는 시간
        BNE    loc_BA3C                 ; BA31 2609
        CLRA                            ; BA33 4f
        STA    <<-$10,U                 ; BA34 a750     물건을 끄고
        STA    <<-$0F,U                 ; BA36 a751     상태와 표시를 처음으로
        STA    <<2,U                    ; BA38 a742     다시 손에 들린 상태
        STA    <<9,U                    ; BA3A a749
loc_BA3C
        RTS                             ; BA3C 39

* ---- dancer_kick: 방 2에서 주인공이 가까이 오면 춤추는 인물이 주인공 쪽으로 큰 동작을 한다
* 두 바퀴째(loops_done 0, 1)까지는 방에 들어온 지 $2000프레임(약 2분 15초)이 지나야 시작한다.
* obj2를 큰 동작의 바깥쪽 절반(? 뻗은 다리)으로 쓴다. 한 번에 한 명만 한다.
dancer_kick
        JSR    dancers_move             ; BA3D bdbaf8   무리의 이동
        LDA    <loops_done              ; BA40 9683     마친 바퀴 수
        CMPA   #$02                     ; BA42 8102     둘 이상이면 바로
        BCC    loc_BA4F                 ; BA44 2409     바로 시작
        LDD    room_timer               ; BA46 fc30ab   방에 들어온 뒤의 프레임 수
        CMPD   #$2000                   ; BA49 10832000 $2000 미만이면 아직
        BCS    loc_BABA                 ; BA4D 256b
loc_BA4F
        LDX    #obj3_ix                 ; BA4F 8e2cb8   X = 첫 번째 인물(obj3)
        LDU    #obj2_ix                 ; BA52 ce2c80   U = 동작의 바깥쪽 절반(obj2)
        TST    <<-$10,U                 ; BA55 6d50     이미 누군가 하고 있으면 이어서 한다
        BNE    kick_follow              ; BA57 2662
        LDA    #$09                     ; BA59 8609     아홉 명
        STA    <tmp_50                  ; BA5B 9750     남은 사람 수
kick_find
        LDA    <<-$0C,X                 ; BA5D a614     가로로 $18픽셀 이내이고
        SUBA   obj0_x                   ; BA5F b02c04   주인공 X
        ADDA   #$18                     ; BA62 8b18
        CMPA   #$30                     ; BA64 8130     (-$18..+$18)
        BHI    loc_BAB3                 ; BA66 224b     멀면 다음 사람
        LDA    <<-$0A,X                 ; BA68 a616     세로로도 $18픽셀 이내인
        SUBA   obj0_y                   ; BA6A b02c06   주인공 Y
        ADDA   #$18                     ; BA6D 8b18     사람을 찾는다
        CMPA   #$30                     ; BA6F 8130
        BHI    loc_BAB3                 ; BA71 2240     멀면 다음 사람
        INC    <<-$10,U                 ; BA73 6c50     바깥쪽 절반을 켠다
        INC    <$18,U                   ; BA75 6cc818   위쪽 스프라이트도 켠다
        STX    ,U                       ; BA78 afc4     누가 하는지 기억
        LDB    <<-$0A,X                 ; BA7A e616     높이를 그 사람에게 맞춘다
        STB    <<-$0A,U                 ; BA7C e756
        ADDB   #$10                     ; BA7E cb10     두 번째 스프라이트는 16픽셀 위
        STB    <$1E,U                   ; BA80 e7c81e
        LDA    #$F0                     ; BA83 86f0     기본은 16픽셀 왼쪽
        LDB    <<-$0C,X                 ; BA85 e614     주인공이 어느 쪽인가
        CMPB   obj0_x                   ; BA87 f12c04
        BHI    loc_BA90                 ; BA8A 2204
        NEGA                            ; BA8C 40       주인공이 오른쪽이거나 같은 자리면 16픽셀 오른쪽
        CLRB                            ; BA8D 5f       방향 0 = 오른쪽
        BRA    loc_BA92                 ; BA8E 2002
loc_BA90
        LDB    #$01                     ; BA90 c601     방향 1 = 왼쪽
loc_BA92
        STB    <<-3,U                   ; BA92 e75d     방향 기록
        STB    <tmp_51                  ; BA94 d751     바깥쪽 그림 번호로도 쓴다
        ADDA   <<-$0C,X                 ; BA96 ab14     바깥쪽 절반의 X
        STA    <<-$0C,U                 ; BA98 a754
        STA    <$1C,U                   ; BA9A a7c81c
        CLR    <<-4,X                   ; BA9D 6f1c     두 애니메이션을 처음부터 맞춰 시작
        CLR    <<-4,U                   ; BA9F 6f5c
        PSHS   U                        ; BAA1 3440
        LDU    #anim_room2_grab         ; BAA3 cee02f   인물 쪽 그림, 번호 = 방향
        JSR    anim_set                 ; BAA6 bd6679
        PULS   X                        ; BAA9 3510     X = obj2
        LDU    #anim_room2_grab_2       ; BAAB cee057   바깥쪽 그림
        LDB    <tmp_51                  ; BAAE d651
        JMP    anim_set                 ; BAB0 7e6679
loc_BAB3
        LEAX   <$38,X                   ; BAB3 308838   다음 사람
        DEC    <tmp_50                  ; BAB6 0a50
        BNE    kick_find                ; BAB8 26a3
loc_BABA
        RTS                             ; BABA 39

* 이미 시작한 동작: 바깥쪽 절반을 인물에 붙여 움직이고 네 번 되풀이하면 끝낸다.
kick_follow
        LDX    ,U                       ; BABB aec4     X = 동작 중인 인물
        LDA    #$F0                     ; BABD 86f0     방향에 따라 16픽셀 왼쪽
        TST    <<-3,U                   ; BABF 6d5d
        BNE    loc_BAC4                 ; BAC1 2601
        NEGA                            ; BAC3 40       또는 오른쪽
loc_BAC4
        ADDA   <<-$0C,X                 ; BAC4 ab14     인물의 좌표에 맞춘다
        LDB    <<-$0A,X                 ; BAC6 e616
        STA    <<-$0C,U                 ; BAC8 a754     obj2의 두 스프라이트
        STA    <$1C,U                   ; BACA a7c81c
        STB    <<-$0A,U                 ; BACD e756
        ADDB   #$10                     ; BACF cb10     위쪽 절반은 16픽셀 위
        STB    <$1E,U                   ; BAD1 e7c81e
        EXG    U,X                      ; BAD4 1e31     X = obj2, U = 인물
        JSR    anim_step                ; BAD6 bd6680   바깥쪽 그림만 진행 (인물은 $AE2B에서)
        LDA    <<-8,U                   ; BAD9 a658     인물이 마지막 그림(타일 $0A)이고
        CMPA   #$0A                     ; BADB 810a
        BNE    loc_BAF7                 ; BADD 2618
        TST    <<-4,U                   ; BADF 6d5c     그 시간도 끝났으면
        BNE    loc_BAF7                 ; BAE1 2614
        INC    <<2,X                    ; BAE3 6c02     한 번 한 것으로 센다
        LDA    <<2,X                    ; BAE5 a602     되풀이한 횟수
        CMPA   #$04                     ; BAE7 8104     네 번 했는가
        BNE    loc_BAF7                 ; BAE9 260c
        CLR    <<2,X                    ; BAEB 6f02     횟수를 지우고
        CLR    <<-$10,X                 ; BAED 6f10     obj2를 끈다
        CLR    <$18,X                   ; BAEF 6f8818
        LDD    #$E01D                   ; BAF2 cce01d   인물은 평소의 춤으로 되돌린다
        STD    <<-6,U                   ; BAF5 ed5a
loc_BAF7
        RTS                             ; BAF7 39

* ---- dancers_move: 춤추는 인물 아홉 명(obj3-obj11)의 이동
* +1 = 0이면 제자리(+$12, +$13)를 중심으로 +$14픽셀 안을 좌우로 오가고, 주인공이 가까우면 +1 = 1이 되어 원을 그리며 돈다.
* +$0D: 오갈 때는 0 오른쪽, 2 왼쪽. 원을 돌 때는 16방향 각도(0 위, 4 오른쪽, 8 아래, $0C 왼쪽).
dancers_move
        LDX    #obj3_ix                 ; BAF8 8e2cb8
        LDA    #$09                     ; BAFB 8609     아홉 명
        STA    <tmp_50                  ; BAFD 9750
dancer_loop
        TST    <<-$10,X                 ; BAFF 6d10     없는 자리는 건너뛴다
        LBEQ   dancer_next              ; BB01 102700cd
        LDA    <<-$0F,X                 ; BB05 a611     원을 돌고 있는가
        BNE    dancer_circle            ; BB07 2679     그렇다면 원 처리로
        BSR    dancer_sway              ; BB09 8d47     좌우로 한 걸음
        LDA    <<6,X                    ; BB0B a606     상태가 바뀐 뒤의 시간
        INCA                            ; BB0D 4c
        CMPA   #$0A                     ; BB0E 810a     10프레임 동안은 다시 바꾸지 않는다
        BHI    loc_BB17                 ; BB10 2205
        STA    <<6,X                    ; BB12 a706     시간만 기록
        JMP    dancer_next              ; BB14 7ebbd2
loc_BB17
        JSR    dancer_at_home           ; BB17 bdbbdc   제자리에 왔을 때만
        LBCC   dancer_next              ; BB1A 102400b4 원을 돌기 시작할 수 있다
        JSR    dancer_near_player       ; BB1E bdbbf4   주인공이 가까운가
        LBCC   dancer_next              ; BB21 102400ad 멀면 계속 오간다
        LDD    <<2,X                    ; BB25 ec02     X를 제자리로 맞추고, B = 제자리 Y
        STA    <<-$0C,X                 ; BB27 a714
        STA    <$1C,X                   ; BB29 a7881c
        LDA    <<-3,X                   ; BB2C a61d     걷던 방향
        BNE    loc_BB3C                 ; BB2E 260c
        LDA    #$04                     ; BB30 8604     오른쪽으로 걷던 중이면 각도 4에서 시작
        STA    <<-3,X                   ; BB32 a71d     각도 4
        CLRA                            ; BB34 4f
        CMPB   obj0_y                   ; BB35 f12c06   주인공이 아래쪽이거나 같은 높이면 시계 방향
        BCC    loc_BB47                 ; BB38 240d
        BRA    loc_BB46                 ; BB3A 200a     위쪽이면 반시계 방향
loc_BB3C
        LDA    #$0C                     ; BB3C 860c     왼쪽으로 걷던 중이면 각도 $0C에서 시작
        STA    <<-3,X                   ; BB3E a71d     각도 $0C
        CLRA                            ; BB40 4f
        CMPB   obj0_y                   ; BB41 f12c06   주인공이 위쪽이면 시계 방향
        BCS    loc_BB47                 ; BB44 2501
loc_BB46
        INCA                            ; BB46 4c       반시계 방향
loc_BB47
        STA    <<7,X                    ; BB47 a707     도는 방향: 0 시계, 1 반시계
        CLR    <<5,X                    ; BB49 6f05     각도를 바꿀 시간과
        CLR    <<6,X                    ; BB4B 6f06     경과 시간을 처음부터
        INC    <<-$0F,X                 ; BB4D 6c11     원을 도는 상태로
        JMP    dancer_next              ; BB4F 7ebbd2

* ---- dancer_sway: 제자리를 중심으로 좌우로 오간다 (프레임당 3/8픽셀)
dancer_sway
        LDA    <<-3,X                   ; BB52 a61d     방향
        BNE    loc_BB6D                 ; BB54 2617
        LDD    #$0060                   ; BB56 cc0060   오른쪽으로 $0060/256픽셀
        ADDD   <<-$0C,X                 ; BB59 e314
        STD    <<-$0C,X                 ; BB5B ed14
        STA    <$1C,X                   ; BB5D a7881c   위쪽 스프라이트도 함께
        LDB    <<4,X                    ; BB60 e604     제자리 + 범위에
        ADDB   <<2,X                    ; BB62 eb02
        CMPB   <<-$0C,X                 ; BB64 e114     닿았으면
        BNE    loc_BB81                 ; BB66 2619     아직이면 그대로
        LDA    #$02                     ; BB68 8602     왼쪽으로 돌아선다
        STA    <<-3,X                   ; BB6A a71d
        RTS                             ; BB6C 39
loc_BB6D
        LDD    #$FFA0                   ; BB6D ccffa0   왼쪽으로 같은 속도
        ADDD   <<-$0C,X                 ; BB70 e314
        STD    <<-$0C,X                 ; BB72 ed14
        STA    <$1C,X                   ; BB74 a7881c   위쪽 스프라이트도 함께
        LDB    <<2,X                    ; BB77 e602     제자리 - 범위에 닿으면
        SUBB   <<4,X                    ; BB79 e004
        CMPB   <<-$0C,X                 ; BB7B e114
        BNE    loc_BB81                 ; BB7D 2602
        CLR    <<-3,X                   ; BB7F 6f1d     오른쪽으로 돌아선다
loc_BB81
        RTS                             ; BB81 39

* 원을 도는 중: 제자리로 돌아왔을 때 주인공이 멀어졌으면 다시 좌우로 오간다.
dancer_circle
        BSR    dancer_circle_step       ; BB82 8d2b     원을 따라 한 걸음
        LDA    <<6,X                    ; BB84 a606     돌기 시작한 뒤의 시간
        INCA                            ; BB86 4c
        CMPA   #$0A                     ; BB87 810a     10프레임 동안은 검사하지 않는다
        BHI    loc_BB8F                 ; BB89 2204     넘었으면 검사
        STA    <<6,X                    ; BB8B a706
        BRA    dancer_next              ; BB8D 2043
loc_BB8F
        BSR    dancer_at_home           ; BB8F 8d4b     제자리에 왔는가
        BCC    dancer_next              ; BB91 243f
        BSR    dancer_near_player       ; BB93 8d5f     주인공이 아직 가까우면
        BCS    dancer_next              ; BB95 253b     한 바퀴 더
        LDD    <<2,X                    ; BB97 ec02     제자리에 정확히 맞춘다
        STA    <<-$0C,X                 ; BB99 a714
        STA    <$1C,X                   ; BB9B a7881c
        STB    <<-$0A,X                 ; BB9E e716     높이도
        ADDB   #$10                     ; BBA0 cb10     위쪽 스프라이트
        STB    <$1E,X                   ; BBA2 e7881e
        CLR    <<-$0F,X                 ; BBA5 6f11     오가는 상태로
        CLR    <<6,X                    ; BBA7 6f06
        LDA    #$02                     ; BBA9 8602     왼쪽부터 걷기 시작
        STA    <<-3,X                   ; BBAB a71d
        BRA    dancer_next              ; BBAD 2023

* ---- dancer_circle_step: 정해진 프레임마다 각도를 1/16바퀴 돌리고 그 방향으로 움직인다
dancer_circle_step
        LDB    <<5,X                    ; BBAF e605     각도를 바꿀 때가 됐는가
        BNE    loc_BBCD                 ; BBB1 261a
        INCB                            ; BBB3 5c       시계 방향이면 +1
        TST    <<7,X                    ; BBB4 6d07     도는 방향
        BEQ    loc_BBB9                 ; BBB6 2701
        NEGB                            ; BBB8 50       반시계 방향이면 -1
loc_BBB9
        ADDB   <<-3,X                   ; BBB9 eb1d     새 각도 (0-15)
        ANDB   #$0F                     ; BBBB c40f
        STB    <<-3,X                   ; BBBD e71d
        JSR    set_circle_velocity      ; BBBF bdbc20   각도에 맞는 속도
        LDB    #$04                     ; BBC2 c604     4번 항목 = 각도를 유지하는 시간 (길수록 큰 원)
        LDY    #level_tbl_room2         ; BBC4 108eefe8 방 2의 난이도 표
        JSR    level_param              ; BBC8 bdadbf
        STB    <<5,X                    ; BBCB e705     다음에 각도를 바꿀 시간
loc_BBCD
        DEC    <<5,X                    ; BBCD 6a05     남은 시간 감소
        JMP    move_actor               ; BBCF 7eaa22   속도만큼 이동
dancer_next
        LEAX   <$38,X                   ; BBD2 308838   다음 사람
        DEC    <tmp_50                  ; BBD5 0a50
        LBNE   dancer_loop              ; BBD7 1026ff24
        RTS                             ; BBDB 39

* ---- dancer_at_home: 제자리에서 4픽셀 이내면 C = 1
dancer_at_home
        LDA    <<-$0C,X                 ; BBDC a614     제자리와의 가로 차이
        SUBA   <<2,X                    ; BBDE a002
        ADDA   #$04                     ; BBE0 8b04     -4..+4
        CMPA   #$08                     ; BBE2 8108
        BHI    loc_BBF2                 ; BBE4 220c
        LDB    <<-$0A,X                 ; BBE6 e616     세로 차이
        SUBB   <<3,X                    ; BBE8 e003
        ADDB   #$04                     ; BBEA cb04     -4..+4
        CMPB   #$08                     ; BBEC c108
        BHI    loc_BBF2                 ; BBEE 2202
        COMA                            ; BBF0 43       제자리다
        RTS                             ; BBF1 39
loc_BBF2
        CLRA                            ; BBF2 4f       제자리가 아니다
        RTS                             ; BBF3 39

* ---- dancer_near_player: 주인공이 난이도에 따른 거리 안에 있으면 C = 1
dancer_near_player
        LDA    <<-$0C,X                 ; BBF4 a614     주인공과의 가로 차이
        SUBA   obj0_x                   ; BBF6 b02c04
        STA    <want_dir_h              ; BBF9 9756
        LDB    #$05                     ; BBFB c605     5번 항목 = 알아차리는 거리
        LDY    #level_tbl_room2         ; BBFD 108eefe8 방 2의 난이도 표
        JSR    level_param              ; BC01 bdadbf
        STB    <cost_a                  ; BC04 d758     거리 r
        TFR    B,A                      ; BC06 1f98     거리의 두 배
        LSLA                            ; BC08 48       비교용 2r
        STA    <want_dir_v              ; BC09 9757
        ADDB   <want_dir_h              ; BC0B db56     -r..+r 안인가
        CMPB   <want_dir_v              ; BC0D d157
        BHI    loc_BC1E                 ; BC0F 220d
        LDB    <<-$0A,X                 ; BC11 e616     세로 차이도
        SUBB   obj0_y                   ; BC13 f02c06
        ADDB   <cost_a                  ; BC16 db58     같은 방법으로
        CMPB   <want_dir_v              ; BC18 d157
        BHI    loc_BC1E                 ; BC1A 2202     세로로 멀다
        COMA                            ; BC1C 43       가깝다
        RTS                             ; BC1D 39
loc_BC1E
        CLRA                            ; BC1E 4f       멀다
        RTS                             ; BC1F 39

* ---- set_circle_velocity: 16방향 각도(B)를 속도(+$0E, +$10)로 바꾼다
* 4분의 1바퀴의 사인 표를 부호와 순서를 바꿔 네 번 쓴다. 최대 $80/256 = 프레임당 0.5픽셀.
set_circle_velocity
        TFR    B,A                      ; BC20 1f98     사분면 안의 위치 0-3
        ANDA   #$03                     ; BC22 8403     0-3
        LSLA                            ; BC24 48
        LDU    #quarter_sine            ; BC25 cef2d3   (작은 성분, 큰 성분) 표
        LEAU   A,U                      ; BC28 33c6
        CLRA                            ; BC2A 4f       속도의 상위 바이트는 0
        LSRB                            ; BC2B 54       사분면 번호
        LSRB                            ; BC2C 54
        BEQ    loc_BC4B                 ; BC2D 271c     0: 위에서 오른쪽으로
        CMPB   #$01                     ; BC2F c101     1: 오른쪽에서 아래로
        BEQ    loc_BC54                 ; BC31 2721
        CMPB   #$02                     ; BC33 c102     2: 아래에서 왼쪽으로
        BNE    loc_BC62                 ; BC35 262b
        LDB    ,U                       ; BC37 e6c4     X 속도 = -표[0]
        COMA                            ; BC39 43       두 바이트 부호 바꾸기
        COMB                            ; BC3A 53
        ADDD   #$0001                   ; BC3B c30001
        STD    <<-2,X                   ; BC3E ed1e     X 속도 기록
        CLRA                            ; BC40 4f
        LDB    <<1,U                    ; BC41 e641     Y 속도 = -표[1]
        COMA                            ; BC43 43       부호 바꾸기
        COMB                            ; BC44 53
        ADDD   #$0001                   ; BC45 c30001
        STD    ,X                       ; BC48 ed84     Y 속도 기록
        RTS                             ; BC4A 39
loc_BC4B
        LDB    ,U                       ; BC4B e6c4     X 속도 = 표[0]
        STD    <<-2,X                   ; BC4D ed1e
        LDB    <<1,U                    ; BC4F e641     Y 속도 = 표[1]
        STD    ,X                       ; BC51 ed84
        RTS                             ; BC53 39
loc_BC54
        LDB    <<1,U                    ; BC54 e641     X 속도 = 표[1]
        STD    <<-2,X                   ; BC56 ed1e
        LDB    ,U                       ; BC58 e6c4     Y 속도 = -표[0]
        COMA                            ; BC5A 43       부호 바꾸기
        COMB                            ; BC5B 53
        ADDD   #$0001                   ; BC5C c30001
        STD    ,X                       ; BC5F ed84
        RTS                             ; BC61 39
loc_BC62
        LDB    ,U                       ; BC62 e6c4     사분면 3: Y 속도 = 표[0]
        STD    ,X                       ; BC64 ed84
        LDB    <<1,U                    ; BC66 e641     X 속도 = -표[1]
        COMA                            ; BC68 43       부호 바꾸기
        COMB                            ; BC69 53
        ADDD   #$0001                   ; BC6A c30001
        STD    <<-2,X                   ; BC6D ed1e
        RTS                             ; BC6F 39
