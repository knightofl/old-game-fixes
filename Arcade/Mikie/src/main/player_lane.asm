* player_lane.asm - $84C5 부터

* ---- move_down_left: 비탈을 따라 왼쪽 아래로 한 프레임 이동
* X = 객체+$10. 두 축에 같은 음수 속도를 넣고 좌표를 갱신한다.
move_down_left
        BSR    slope_speed              ; 84C5 8d15     난이도를 반영한 빗변 속도를 D에 얻는다
        COMA                            ; 84C7 43       같은 크기의 음수를 만든다 (2의 보수)
        COMB                            ; 84C8 53
        ADDD   #$0001                   ; 84C9 c30001
        STD    <<-2,X                   ; 84CC ed1e     X속도: 왼쪽
        STD    ,X                       ; 84CE ed84     Y속도: 아래
        JMP    move_actor               ; 84D0 7eaa22   속도를 좌표에 더하고 두 번째 스프라이트도 맞춘다

* ---- move_up_right: 비탈을 따라 오른쪽 위로 한 프레임 이동
move_up_right
        BSR    slope_speed              ; 84D3 8d07     빗변 속도를 D에 얻는다
        STD    <<-2,X                   ; 84D5 ed1e     X속도: 오른쪽
        STD    ,X                       ; 84D7 ed84     Y속도: 위
        JMP    move_actor               ; 84D9 7eaa22   속도를 좌표에 더하고 두 번째 스프라이트도 맞춘다

* ---- slope_speed: 비탈에서 쓸 한 축 속도를 D로 돌려준다
* 기준 $00C0 = 프레임당 0.75픽셀. 평지($0100)보다 작은 것은 두 축을 함께 움직이기 때문으로 보인다.
slope_speed
        LDD    #$00C0                   ; 84DC cc00c0   0.75픽셀/프레임
        STD    <<-2,X                   ; 84DF ed1e     배율 루틴이 X속도 칸을 입력으로 쓴다
        JMP    scale_dx                 ; 84E1 7e7df1   객체의 속도 단계(+$27)로 빠르기를 보정
loc_84E4
        BSR    move_up_right            ; 84E4 8ded     구간 2: 오른쪽 위로 비탈 오르기
        LDA    <<-$0C,X                 ; 84E6 a614     비탈 꼭대기에 왔는지 X로 검사
        CMPA   #$E1                     ; 84E8 81e1     구간 1과 만나는 X
        BLS    loc_84C4                 ; 84EA 23d8     아직 비탈 위
        DEC    <<-$0E,X                 ; 84EC 6a12     구간 1로 넘어간다
        LDD    #$E19D                   ; 84EE cce19d   구간 경계 좌표 (X $E1, Y $9D)에 정확히 맞춘다
        STA    <<-$0C,X                 ; 84F1 a714     X를 $E1로
        STB    <<-$0A,X                 ; 84F3 e716     Y를 $9D로
        RTS                             ; 84F5 39
loc_84F6
        BRA    loc_84E4                 ; 84F6 20ec     위 입력도 오른쪽과 같은 뜻
loc_84F8
        BRA    loc_84B3                 ; 84F8 20b9     아래 입력도 왼쪽과 같은 뜻

* ---- path3_seg3: 방 3의 구간 3 (비탈 사이의 평평한 곳) 이동
* B = 방향 입력 비트. X가 $A3-$B7인 좁은 가로 구간이고, 양 끝을 넘으면 구간 번호(+2)를 바꾼다.
path3_seg3
        CMPB   #$01                     ; 84FA c101     왼쪽?
        BEQ    loc_850B                 ; 84FC 270d
        CMPB   #$02                     ; 84FE c102     오른쪽?
        BEQ    loc_851E                 ; 8500 271c
        CMPB   #$04                     ; 8502 c104     위는 오른쪽과 같게 처리
        BEQ    loc_8531                 ; 8504 272b
        CMPB   #$08                     ; 8506 c108     아래는 왼쪽과 같게 처리
        BEQ    loc_8533                 ; 8508 2729
        RTS                             ; 850A 39       방향 입력이 없으면 그대로
loc_850B
        JSR    velocity_left            ; 850B bd7e8e   왼쪽 속도를 정하고 이동
        JSR    move_actor               ; 850E bdaa22
        LDA    <<-$0C,X                 ; 8511 a614     왼쪽 끝을 지났나
        CMPA   #$A3                     ; 8513 81a3     구간 4(아래쪽 비탈)와 만나는 X
        BCC    loc_851D                 ; 8515 2406     아직 구간 안
        LDA    #$A3                     ; 8517 86a3     경계에 맞춘 뒤
        STA    <<-$0C,X                 ; 8519 a714
        INC    <<-$0E,X                 ; 851B 6c12     구간 4로
loc_851D
        RTS                             ; 851D 39
loc_851E
        JSR    velocity_right           ; 851E bd7e7f   오른쪽 속도를 정하고 이동
        JSR    move_actor               ; 8521 bdaa22
        LDA    <<-$0C,X                 ; 8524 a614     오른쪽 끝을 지났나
        CMPA   #$B7                     ; 8526 81b7     구간 2(위쪽 비탈)와 만나는 X
        BLS    loc_851D                 ; 8528 23f3     아직 구간 안
        LDA    #$B7                     ; 852A 86b7     경계에 맞춘 뒤
        STA    <<-$0C,X                 ; 852C a714
        DEC    <<-$0E,X                 ; 852E 6a12     구간 2로
        RTS                             ; 8530 39
loc_8531
        BRA    loc_851E                 ; 8531 20eb     위 = 오른쪽
loc_8533
        BRA    loc_850B                 ; 8533 20d6     아래 = 왼쪽

* ---- path3_seg4: 방 3의 구간 4 (아래쪽 비탈) 이동
* (X $8A, Y $5A)와 (X $A3, Y $73)을 잇는 빗변이다.
path3_seg4
        CMPB   #$01                     ; 8535 c101     왼쪽: 비탈을 내려간다
        BEQ    loc_8546                 ; 8537 270d
        CMPB   #$02                     ; 8539 c102     오른쪽: 비탈을 올라간다
        BEQ    loc_8559                 ; 853B 271c
        CMPB   #$04                     ; 853D c104     위 = 올라가기
        BEQ    loc_856E                 ; 853F 272d
        CMPB   #$08                     ; 8541 c108     아래 = 내려가기
        BEQ    loc_856C                 ; 8543 2727
        RTS                             ; 8545 39       방향 입력 없음
loc_8546
        JSR    move_down_left           ; 8546 bd84c5   왼쪽 아래로 이동
        LDA    <<-$0C,X                 ; 8549 a614     비탈 아래 끝에 닿았나
        CMPA   #$8A                     ; 854B 818a     구간 5와 만나는 X
        BCC    loc_8558                 ; 854D 2409     아직 비탈 위
        INC    <<-$0E,X                 ; 854F 6c12     구간 5(아래층 넓은 바닥)로
        LDD    #$8A5A                   ; 8551 cc8a5a   경계 좌표 (X $8A, Y $5A)
        STA    <<-$0C,X                 ; 8554 a714
        STB    <<-$0A,X                 ; 8556 e716
loc_8558
        RTS                             ; 8558 39
loc_8559
        JSR    move_up_right            ; 8559 bd84d3   오른쪽 위로 이동
        LDA    <<-$0C,X                 ; 855C a614     비탈 위 끝에 닿았나
        CMPA   #$A3                     ; 855E 81a3     구간 3과 만나는 X
        BLS    loc_8558                 ; 8560 23f6     아직 비탈 위
        DEC    <<-$0E,X                 ; 8562 6a12     구간 3으로
        LDD    #$A373                   ; 8564 cca373   경계 좌표 (X $A3, Y $73)
        STA    <<-$0C,X                 ; 8567 a714
        STB    <<-$0A,X                 ; 8569 e716
        RTS                             ; 856B 39
loc_856C
        BRA    loc_8546                 ; 856C 20d8     아래 = 내려가기
loc_856E
        BRA    loc_8559                 ; 856E 20e9     위 = 올라가기

* ---- path3_seg5: 방 3의 구간 5 (아래층 넓은 바닥) 이동
* U = 구간 한계 5바이트: 위쪽 길 Y, 아래쪽 길 Y, 막힌 곳의 X 왼쪽/오른쪽, 막는 Y.
path3_seg5
        LDU    #r3_mid_limits           ; 8570 ceda4e   이 구간의 한계표
        CMPB   #$01                     ; 8573 c101     왼쪽
        BEQ    loc_8584                 ; 8575 270d
        CMPB   #$02                     ; 8577 c102     오른쪽
        BEQ    loc_85B1                 ; 8579 2736
        CMPB   #$04                     ; 857B c104     위
        BEQ    loc_85E0                 ; 857D 2761
        CMPB   #$08                     ; 857F c108     아래
        BEQ    loc_85E8                 ; 8581 2765
        RTS                             ; 8583 39       방향 입력 없음
loc_8584
        JSR    snap_to_lane             ; 8584 bd83e8   위/아래 길에 가까우면 그 Y로 맞춘다
        BCS    loc_85B0                 ; 8587 2527     두 길의 중간이면 가로로 못 간다
        PSHS   U                        ; 8589 3440     한계표 포인터 보존
        JSR    velocity_left            ; 858B bd7e8e   왼쪽 속도를 정하고 이동
        JSR    move_actor               ; 858E bdaa22
        PULS   U                        ; 8591 3540
        LDA    <<-$0C,X                 ; 8593 a614     이동한 뒤의 좌표
        LDB    <<-$0A,X                 ; 8595 e616
        CMPB   ,U                       ; 8597 e1c4     위쪽 길을 걷고 있나
        BNE    loc_85A8                 ; 8599 260d     아래쪽 길에는 막힌 곳이 없다
        CMPA   <<2,U                    ; 859B a142     막힌 곳의 왼쪽보다 더 왼쪽이면 상관없다
        BCS    loc_85A8                 ; 859D 2509
        CMPA   <<3,U                    ; 859F a143     막힌 곳의 오른쪽 밖이면 괜찮다
        BCC    loc_85B0                 ; 85A1 240d
        LDA    <<3,U                    ; 85A3 a643     막힌 곳 오른쪽 끝에서 멈춘다
        STA    <<-$0C,X                 ; 85A5 a714
        RTS                             ; 85A7 39
loc_85A8
        CMPA   #$18                     ; 85A8 8118     화면 왼쪽 한계 $18
        BCC    loc_85B0                 ; 85AA 2404
        LDA    #$18                     ; 85AC 8618     한계를 넘으면 되돌린다
        STA    <<-$0C,X                 ; 85AE a714
loc_85B0
        RTS                             ; 85B0 39
loc_85B1
        JSR    snap_to_lane             ; 85B1 bd83e8   위/아래 길에 가까우면 그 Y로 맞춘다
        BCS    loc_85B0                 ; 85B4 25fa     길 중간이면 못 간다
        PSHS   U                        ; 85B6 3440
        JSR    velocity_right           ; 85B8 bd7e7f   오른쪽 속도를 정하고 이동
        JSR    move_actor               ; 85BB bdaa22
        PULS   U                        ; 85BE 3540
        LDA    <<-$0C,X                 ; 85C0 a614     이동한 뒤의 좌표
        LDB    <<-$0A,X                 ; 85C2 e616
        CMPB   ,U                       ; 85C4 e1c4     위쪽 길이 아니면 오른쪽 한계만 본다
        BNE    loc_85D7                 ; 85C6 260f
        CMPA   #$8A                     ; 85C8 818a     비탈 입구 X $8A-$8F인가
        BCS    loc_85B0                 ; 85CA 25e4     비탈 입구보다 왼쪽
        CMPA   #$8F                     ; 85CC 818f     입구를 지나쳤으면 한계만 본다
        BHI    loc_85D7                 ; 85CE 2207
        LDA    #$8A                     ; 85D0 868a     비탈 아래 끝에 맞추고
        STA    <<-$0C,X                 ; 85D2 a714
        DEC    <<-$0E,X                 ; 85D4 6a12     구간 4(비탈)로 올라선다
        RTS                             ; 85D6 39
loc_85D7
        CMPA   #$EA                     ; 85D7 81ea     화면 오른쪽 한계 $EA
        BLS    loc_85B0                 ; 85D9 23d5
        LDA    #$EA                     ; 85DB 86ea     한계를 넘으면 되돌린다
        STA    <<-$0C,X                 ; 85DD a714
        RTS                             ; 85DF 39
loc_85E0
        JSR    check_lane_up            ; 85E0 bd83e0   위로 더 갈 수 있나 (캐리 = 막힘)
        BCS    loc_8603                 ; 85E3 251e     막혀 있으면 제자리
        JMP    walk_up_to_lane          ; 85E5 7e8424   위로 이동
loc_85E8
        JSR    check_lane_down          ; 85E8 bd83c4   아래로 더 갈 수 있나 (캐리 = 막힘)
        BCS    loc_8603                 ; 85EB 2516     막혀 있으면 제자리
        JMP    walk_down_to_lane        ; 85ED 7e8413   아래로 이동

* ---- path3_seg6: 방 3의 구간 6 (맨 아래 복도) 이동
* 비탈이 없는 단순한 두 줄 길이라 좌우 한계와 위아래 한계만 본다.
path3_seg6
        LDU    #r3_bottom_limits        ; 85F0 ceda53   이 구간의 한계표 (위 $12, 아래 $0A)
        CMPB   #$01                     ; 85F3 c101     왼쪽
        BEQ    loc_8604                 ; 85F5 270d
        CMPB   #$02                     ; 85F7 c102     오른쪽
        BEQ    loc_860C                 ; 85F9 2711
        CMPB   #$04                     ; 85FB c104     위
        BEQ    loc_8622                 ; 85FD 2723
        CMPB   #$08                     ; 85FF c108     아래
        BEQ    loc_862A                 ; 8601 2727
loc_8603
        RTS                             ; 8603 39
loc_8604
        JSR    snap_to_lane             ; 8604 bd83e8   길 높이에 맞춘다
        BCS    loc_8603                 ; 8607 25fa     두 길의 중간이면 가로로 못 간다
        JMP    walk_left_to_edge        ; 8609 7e838a   왼쪽 이동 (한계 $18)
loc_860C
        JSR    snap_to_lane             ; 860C bd83e8   길 높이에 맞춘다
        BCS    loc_8603                 ; 860F 25f2     두 길의 중간이면 가로로 못 간다

* 오른쪽으로 걷고 화면 오른쪽 한계 $EA에서 멈춘다. 방 1의 구간들도 여기로 뛰어온다.
walk_right_edge
        JSR    velocity_right           ; 8611 bd7e7f   오른쪽 속도를 정하고 이동
        JSR    move_actor               ; 8614 bdaa22
        LDA    <<-$0C,X                 ; 8617 a614     한계를 넘었나
        CMPA   #$EA                     ; 8619 81ea     화면 오른쪽 한계
        BLS    loc_8603                 ; 861B 23e6
        LDA    #$EA                     ; 861D 86ea     한계에서 멈춘다
        STA    <<-$0C,X                 ; 861F a714
        RTS                             ; 8621 39
loc_8622
        JSR    check_lane_up            ; 8622 bd83e0   위로 더 갈 수 있나
        BCS    loc_8603                 ; 8625 25dc
        JMP    walk_up_to_lane          ; 8627 7e8424   위로 이동
loc_862A
        JSR    check_lane_down          ; 862A bd83c4   아래로 더 갈 수 있나
        BCS    loc_8603                 ; 862D 25d4
        JMP    walk_down_to_lane        ; 862F 7e8413   아래로 이동

* ---- place_at_seat: 닿은 자리의 좌표를 찾아 obj14를 그 자리에 놓는다
* +$14가 가리키는 자리 번호(1부터)로 좌표표 $DA67을 읽는다. 이동 처리($7DB3)가 자리에 부딪혔을 때 부른다.
place_at_seat
        LDA    [<4,X]                   ; 8632 a69804   부딪힌 자리의 번호 (1부터)
        DECA                            ; 8635 4a       번호는 1부터이므로 1을 뺀다
        LDU    #seat_pos                ; 8636 ceda67   자리 좌표표 (X, Y 두 바이트씩)
        LSLA                            ; 8639 48
        LDD    A,U                      ; 863A ecc6     자리의 X, Y
        STA    obj14_x                  ; 863C b72f14   자리 그림 obj14의 위치
        STB    obj14_y                  ; 863F f72f16
        STD    <<$0E,X                  ; 8642 ed0e     주인공에도 자리 좌표를 기억해 둔다
        LDA    #$01                     ; 8644 8601
        STA    obj14_on                 ; 8646 b72f10   obj14를 보이게 한다
        RTS                             ; 8649 39

* ---- state_doorway: 주인공 동작 5 = 열린 문 안에서 움직이기
* B = 방향 입력 비트. 방향이 바뀌면 걷기 애니메이션을 바꾸고, 방향별 루틴이 문을 벗어났는지 검사한다.
state_doorway
        BITB   #$01                     ; 864A c501     왼쪽
        BNE    loc_8663                 ; 864C 2615
        BITB   #$02                     ; 864E c502     오른쪽
        BNE    loc_865B                 ; 8650 2609
        BITB   #$04                     ; 8652 c504     위
        BNE    loc_8667                 ; 8654 2611
        BITB   #$08                     ; 8656 c508     아래
        BNE    loc_865F                 ; 8658 2605
        RTS                             ; 865A 39       입력이 없으면 문 안에 서 있는다
loc_865B
        LDB    #$00                     ; 865B c600     방향 0 = 오른쪽
        BRA    loc_8669                 ; 865D 200a
loc_865F
        LDB    #$01                     ; 865F c601     방향 1 = 아래
        BRA    loc_8669                 ; 8661 2006
loc_8663
        LDB    #$02                     ; 8663 c602     방향 2 = 왼쪽
        BRA    loc_8669                 ; 8665 2002
loc_8667
        LDB    #$03                     ; 8667 c603     방향 3 = 위
loc_8669
        CMPB   <<-3,X                   ; 8669 e11d     방향이 그대로면 애니메이션도 그대로
        BEQ    loc_8675                 ; 866B 2708
        STB    <<-3,X                   ; 866D e71d     새 방향 기록
        LDU    #anim_player             ; 866F cedd71   주인공 걷기 애니메이션 (방향별 4종)
        JSR    anim_set                 ; 8672 bd6679   새 방향의 걷기를 처음부터
loc_8675
        LDA    <<-3,X                   ; 8675 a61d     방향별 처리 루틴을 부른다
        LDU    #doorway_dir_tbl         ; 8677 ce8695
        LSLA                            ; 867A 48
        JSR    [A,U]                    ; 867B add6     속도를 정하고 문 경계를 검사
        LDD    <<-$0C,X                 ; 867D ec14     X 이동
        ADDD   <<-2,X                   ; 867F e31e
        STD    <<-$0C,X                 ; 8681 ed14
        STD    <$1C,X                   ; 8683 ed881c   두 번째 스프라이트도 같은 X
        LDD    <<-$0A,X                 ; 8686 ec16     Y 이동
        ADDD   ,X                       ; 8688 e384
        STD    <<-$0A,X                 ; 868A ed16
        ADDA   #$10                     ; 868C 8b10     두 번째 스프라이트는 16픽셀 위
        STD    <$1E,X                   ; 868E ed881e
        JSR    anim_step                ; 8691 bd6680   걷는 모습 진행
        RTS                             ; 8694 39

* 문 안에서의 방향별 처리 (방향 0 오른쪽, 1 아래, 2 왼쪽, 3 위). state_doorway가 읽는다.
doorway_dir_tbl
        FDB    doorway_right            ; 8695
        FDB    doorway_down             ; 8697
        FDB    doorway_left             ; 8699
        FDB    doorway_up               ; 869B

* ---- doorway_right: 문 안에서 오른쪽으로. 문틀을 벗어나면 보통 걷기로 돌아간다
doorway_right
        JSR    velocity_right           ; 869D bd7e7f   오른쪽 속도
        LDU    #door_y                  ; 86A0 ce30f9   문의 Y, 왼쪽 X, 오른쪽 X
        LDA    <<-$0A,X                 ; 86A3 a616     문턱보다 안쪽(위)에 있나
        CMPA   ,U                       ; 86A5 a1c4
        BHI    loc_86B4                 ; 86A7 220b     안쪽이면 문턱으로 되돌린다
        LDA    <<-$0C,X                 ; 86A9 a614     문의 오른쪽 끝을 지났나
        CMPA   <<2,U                    ; 86AB a142     오른쪽 한계와 비교
        BLS    loc_86B8                 ; 86AD 2309
        CLR    door_phase               ; 86AF 7f30f8   문을 벗어났다
        CLR    <<-$0F,X                 ; 86B2 6f11     동작 0 = 걷기로
loc_86B4
        LDA    ,U                       ; 86B4 a6c4     문턱 높이에 맞춘다
        STA    <<-$0A,X                 ; 86B6 a716
loc_86B8
        RTS                             ; 86B8 39

* ---- doorway_down: 문 안에서 아래로. 문턱을 내려오면 보통 걷기로 돌아간다
doorway_down
        LDD    #$FF00                   ; 86B9 ccff00   아래로 1픽셀/프레임
        STD    ,X                       ; 86BC ed84
        CLR    <<-2,X                   ; 86BE 6f1e     가로로는 움직이지 않는다
        CLR    <<-1,X                   ; 86C0 6f1f
        LDU    #door_y                  ; 86C2 ce30f9   문의 Y
        LDA    <<-$0A,X                 ; 86C5 a616
        CMPA   ,U                       ; 86C7 a1c4     아직 문턱이거나 그 안쪽
        BCC    loc_86D0                 ; 86C9 2405
        CLR    door_phase               ; 86CB 7f30f8   문에서 나왔다
        CLR    <<-$0F,X                 ; 86CE 6f11     동작 0 = 걷기로
loc_86D0
        RTS                             ; 86D0 39

* ---- doorway_left: 문 안에서 왼쪽으로. doorway_right와 좌우만 반대
doorway_left
        JSR    velocity_left            ; 86D1 bd7e8e   왼쪽 속도
        LDU    #door_y                  ; 86D4 ce30f9   문의 Y, 왼쪽 X, 오른쪽 X
        LDA    <<-$0A,X                 ; 86D7 a616     문턱보다 안쪽에 있나
        CMPA   ,U                       ; 86D9 a1c4
        BHI    loc_86E8                 ; 86DB 220b
        LDA    <<-$0C,X                 ; 86DD a614     문의 왼쪽 끝을 지났나
        CMPA   <<1,U                    ; 86DF a141     왼쪽 한계와 비교
        BCC    loc_86EC                 ; 86E1 2409
        CLR    door_phase               ; 86E3 7f30f8   문을 벗어났다
        CLR    <<-$0F,X                 ; 86E6 6f11     동작 0 = 걷기로
loc_86E8
        LDA    ,U                       ; 86E8 a6c4     문턱 높이에 맞춘다
        STA    <<-$0A,X                 ; 86EA a716
loc_86EC
        RTS                             ; 86EC 39

* ---- doorway_up: 문 안에서 위로. 문턱에서 8픽셀 들어가면 문을 지난 것으로 한다
doorway_up
        LDD    #$0100                   ; 86ED cc0100   위로 1픽셀/프레임
        STD    ,X                       ; 86F0 ed84
        CLR    <<-2,X                   ; 86F2 6f1e     가로로는 움직이지 않는다
        CLR    <<-1,X                   ; 86F4 6f1f
        LDU    #door_y                  ; 86F6 ce30f9   문의 Y, 왼쪽 X, 오른쪽 X
        LDA    <<-$0A,X                 ; 86F9 a616     이미 문턱을 넘었나
        CMPA   ,U                       ; 86FB a1c4
        BHI    loc_870B                 ; 86FD 220c
        LDA    <<-$0C,X                 ; 86FF a614     문틀 폭 안에 서 있어야 들어갈 수 있다
        CMPA   <<1,U                    ; 8701 a141
        BCS    loc_8718                 ; 8703 2513
        CMPA   <<2,U                    ; 8705 a142     오른쪽 문틀에 걸리면 못 들어간다
        BHI    loc_8718                 ; 8707 220f
        BRA    loc_871C                 ; 8709 2011
loc_870B
        SUBA   #$08                     ; 870B 8008     문턱보다 8픽셀 이상 들어갔나
        CMPA   ,U                       ; 870D a1c4
        BCS    loc_871C                 ; 870F 250b
        LDA    #$04                     ; 8711 8604     문 통과 완료: 방 이동 처리($C333)가 이어받는다
        STA    door_phase               ; 8713 b730f8
        BRA    loc_871C                 ; 8716 2004
loc_8718
        CLR    ,X                       ; 8718 6f84     문틀에 막혀 제자리
        CLR    <<1,X                    ; 871A 6f01
loc_871C
        RTS                             ; 871C 39

* ---- state_throwing: 주인공 동작 7 = 던지는 자세로 잠깐 멈추기
state_throwing
        DEC    throw_pose_timer         ; 871D 7a31f4   자세 유지 시간 (처음 $15 = 21프레임)
        BNE    loc_8727                 ; 8720 2605     시간이 남았으면 자세 유지
        LDA    rank_ptr                 ; 8722 b631f3   끝나면 던지기 전의 동작으로 돌아간다
        STA    <<-$0F,X                 ; 8725 a711
loc_8727
        RTS                             ; 8727 39

* ---- stub_8728: 아무 일도 하지 않는다 (내용이 지워진 루틴으로 보인다)
stub_8728
        RTS                             ; 8728 39       세 곳에서 부르지만 비어 있다

* ---- stub_8729: 아무 일도 하지 않는다 (내용이 지워진 루틴으로 보인다)
stub_8729
        RTS                             ; 8729 39       세 곳에서 부르지만 비어 있다
