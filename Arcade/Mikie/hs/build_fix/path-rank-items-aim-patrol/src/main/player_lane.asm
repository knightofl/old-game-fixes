* player_lane.asm - $84B0 부터

* ---- move_down_left: 비탈을 따라 왼쪽 아래로 한 프레임 이동
* X = 객체+$10. 두 축에 같은 음수 속도를 넣고 좌표를 갱신한다.
move_down_left
        BSR    slope_speed              ; 84B0 8d15     난이도를 반영한 빗변 속도를 D에 얻는다
        COMA                            ; 84B2 43       같은 크기의 음수를 만든다 (2의 보수)
        COMB                            ; 84B3 53
        ADDD   #$0001                   ; 84B4 c30001
        STD    <<-2,X                   ; 84B7 ed1e     X속도: 왼쪽
        STD    ,X                       ; 84B9 ed84     Y속도: 아래
        JMP    move_actor               ; 84BB 7eaa1c   속도를 좌표에 더하고 두 번째 스프라이트도 맞춘다

* ---- move_up_right: 비탈을 따라 오른쪽 위로 한 프레임 이동
move_up_right
        BSR    slope_speed              ; 84BE 8d07     빗변 속도를 D에 얻는다
        STD    <<-2,X                   ; 84C0 ed1e     X속도: 오른쪽
        STD    ,X                       ; 84C2 ed84     Y속도: 위
        JMP    move_actor               ; 84C4 7eaa1c   속도를 좌표에 더하고 두 번째 스프라이트도 맞춘다

* ---- slope_speed: 비탈에서 쓸 한 축 속도를 D로 돌려준다
* 기준 $00C0 = 프레임당 0.75픽셀. 평지($0100)보다 작은 것은 두 축을 함께 움직이기 때문으로 보인다.
slope_speed
        LDD    #$00C0                   ; 84C7 cc00c0   0.75픽셀/프레임
        STD    <<-2,X                   ; 84CA ed1e     배율 루틴이 X속도 칸을 입력으로 쓴다
        JMP    scale_dx                 ; 84CC 7e7ddc   객체의 속도 단계(+$27)로 빠르기를 보정
loc_84CF
        BSR    move_up_right            ; 84CF 8ded     구간 2: 오른쪽 위로 비탈 오르기
        LDA    <<-$0C,X                 ; 84D1 a614     비탈 꼭대기에 왔는지 X로 검사
        CMPA   #$E1                     ; 84D3 81e1     구간 1과 만나는 X
        BLS    loc_84AF                 ; 84D5 23d8     아직 비탈 위
        DEC    <<-$0E,X                 ; 84D7 6a12     구간 1로 넘어간다
        LDD    #$E19D                   ; 84D9 cce19d   구간 경계 좌표 (X $E1, Y $9D)에 정확히 맞춘다
        STA    <<-$0C,X                 ; 84DC a714     X를 $E1로
        STB    <<-$0A,X                 ; 84DE e716     Y를 $9D로
        RTS                             ; 84E0 39
loc_84E1
        BRA    loc_84CF                 ; 84E1 20ec     위 입력도 오른쪽과 같은 뜻
loc_84E3
        BRA    loc_849E                 ; 84E3 20b9     아래 입력도 왼쪽과 같은 뜻

* ---- path3_seg3: 방 3의 구간 3 (비탈 사이의 평평한 곳) 이동
* B = 방향 입력 비트. X가 $A3-$B7인 좁은 가로 구간이고, 양 끝을 넘으면 구간 번호(+2)를 바꾼다.
path3_seg3
        CMPB   #$01                     ; 84E5 c101     왼쪽?
        BEQ    loc_84F6                 ; 84E7 270d
        CMPB   #$02                     ; 84E9 c102     오른쪽?
        BEQ    loc_8509                 ; 84EB 271c
        CMPB   #$04                     ; 84ED c104     위는 오른쪽과 같게 처리
        BEQ    loc_851C                 ; 84EF 272b
        CMPB   #$08                     ; 84F1 c108     아래는 왼쪽과 같게 처리
        BEQ    loc_851E                 ; 84F3 2729
        RTS                             ; 84F5 39       방향 입력이 없으면 그대로
loc_84F6
        JSR    velocity_left            ; 84F6 bd7e79   왼쪽 속도를 정하고 이동
        JSR    move_actor               ; 84F9 bdaa1c
        LDA    <<-$0C,X                 ; 84FC a614     왼쪽 끝을 지났나
        CMPA   #$A3                     ; 84FE 81a3     구간 4(아래쪽 비탈)와 만나는 X
        BCC    loc_8508                 ; 8500 2406     아직 구간 안
        LDA    #$A3                     ; 8502 86a3     경계에 맞춘 뒤
        STA    <<-$0C,X                 ; 8504 a714
        INC    <<-$0E,X                 ; 8506 6c12     구간 4로
loc_8508
        RTS                             ; 8508 39
loc_8509
        JSR    velocity_right           ; 8509 bd7e6a   오른쪽 속도를 정하고 이동
        JSR    move_actor               ; 850C bdaa1c
        LDA    <<-$0C,X                 ; 850F a614     오른쪽 끝을 지났나
        CMPA   #$B7                     ; 8511 81b7     구간 2(위쪽 비탈)와 만나는 X
        BLS    loc_8508                 ; 8513 23f3     아직 구간 안
        LDA    #$B7                     ; 8515 86b7     경계에 맞춘 뒤
        STA    <<-$0C,X                 ; 8517 a714
        DEC    <<-$0E,X                 ; 8519 6a12     구간 2로
        RTS                             ; 851B 39
loc_851C
        BRA    loc_8509                 ; 851C 20eb     위 = 오른쪽
loc_851E
        BRA    loc_84F6                 ; 851E 20d6     아래 = 왼쪽

* ---- path3_seg4: 방 3의 구간 4 (아래쪽 비탈) 이동
* (X $8A, Y $5A)와 (X $A3, Y $73)을 잇는 빗변이다.
path3_seg4
        CMPB   #$01                     ; 8520 c101     왼쪽: 비탈을 내려간다
        BEQ    loc_8531                 ; 8522 270d
        CMPB   #$02                     ; 8524 c102     오른쪽: 비탈을 올라간다
        BEQ    loc_8544                 ; 8526 271c
        CMPB   #$04                     ; 8528 c104     위 = 올라가기
        BEQ    loc_8559                 ; 852A 272d
        CMPB   #$08                     ; 852C c108     아래 = 내려가기
        BEQ    loc_8557                 ; 852E 2727
        RTS                             ; 8530 39       방향 입력 없음
loc_8531
        JSR    move_down_left           ; 8531 bd84b0   왼쪽 아래로 이동
        LDA    <<-$0C,X                 ; 8534 a614     비탈 아래 끝에 닿았나
        CMPA   #$8A                     ; 8536 818a     구간 5와 만나는 X
        BCC    loc_8543                 ; 8538 2409     아직 비탈 위
        INC    <<-$0E,X                 ; 853A 6c12     구간 5(아래층 넓은 바닥)로
        LDD    #$8A5A                   ; 853C cc8a5a   경계 좌표 (X $8A, Y $5A)
        STA    <<-$0C,X                 ; 853F a714
        STB    <<-$0A,X                 ; 8541 e716
loc_8543
        RTS                             ; 8543 39
loc_8544
        JSR    move_up_right            ; 8544 bd84be   오른쪽 위로 이동
        LDA    <<-$0C,X                 ; 8547 a614     비탈 위 끝에 닿았나
        CMPA   #$A3                     ; 8549 81a3     구간 3과 만나는 X
        BLS    loc_8543                 ; 854B 23f6     아직 비탈 위
        DEC    <<-$0E,X                 ; 854D 6a12     구간 3으로
        LDD    #$A373                   ; 854F cca373   경계 좌표 (X $A3, Y $73)
        STA    <<-$0C,X                 ; 8552 a714
        STB    <<-$0A,X                 ; 8554 e716
        RTS                             ; 8556 39
loc_8557
        BRA    loc_8531                 ; 8557 20d8     아래 = 내려가기
loc_8559
        BRA    loc_8544                 ; 8559 20e9     위 = 올라가기

* ---- path3_seg5: 방 3의 구간 5 (아래층 넓은 바닥) 이동
* U = 구간 한계 5바이트: 위쪽 길 Y, 아래쪽 길 Y, 막힌 곳의 X 왼쪽/오른쪽, 막는 Y.
path3_seg5
        LDU    #r3_mid_limits           ; 855B ced8d0   이 구간의 한계표
        CMPB   #$01                     ; 855E c101     왼쪽
        BEQ    loc_856F                 ; 8560 270d
        CMPB   #$02                     ; 8562 c102     오른쪽
        BEQ    loc_859C                 ; 8564 2736
        CMPB   #$04                     ; 8566 c104     위
        BEQ    loc_85CB                 ; 8568 2761
        CMPB   #$08                     ; 856A c108     아래
        BEQ    loc_85D3                 ; 856C 2765
        RTS                             ; 856E 39       방향 입력 없음
loc_856F
        JSR    snap_to_lane             ; 856F bd83d3   위/아래 길에 가까우면 그 Y로 맞춘다
        BCS    loc_859B                 ; 8572 2527     두 길의 중간이면 가로로 못 간다
        PSHS   U                        ; 8574 3440     한계표 포인터 보존
        JSR    velocity_left            ; 8576 bd7e79   왼쪽 속도를 정하고 이동
        JSR    move_actor               ; 8579 bdaa1c
        PULS   U                        ; 857C 3540
        LDA    <<-$0C,X                 ; 857E a614     이동한 뒤의 좌표
        LDB    <<-$0A,X                 ; 8580 e616
        CMPB   ,U                       ; 8582 e1c4     위쪽 길을 걷고 있나
        BNE    loc_8593                 ; 8584 260d     아래쪽 길에는 막힌 곳이 없다
        CMPA   <<2,U                    ; 8586 a142     막힌 곳의 왼쪽보다 더 왼쪽이면 상관없다
        BCS    loc_8593                 ; 8588 2509
        CMPA   <<3,U                    ; 858A a143     막힌 곳의 오른쪽 밖이면 괜찮다
        BCC    loc_859B                 ; 858C 240d
        LDA    <<3,U                    ; 858E a643     막힌 곳 오른쪽 끝에서 멈춘다
        STA    <<-$0C,X                 ; 8590 a714
        RTS                             ; 8592 39
loc_8593
        CMPA   #$18                     ; 8593 8118     화면 왼쪽 한계 $18
        BCC    loc_859B                 ; 8595 2404
        LDA    #$18                     ; 8597 8618     한계를 넘으면 되돌린다
        STA    <<-$0C,X                 ; 8599 a714
loc_859B
        RTS                             ; 859B 39
loc_859C
        JSR    snap_to_lane             ; 859C bd83d3   위/아래 길에 가까우면 그 Y로 맞춘다
        BCS    loc_859B                 ; 859F 25fa     길 중간이면 못 간다
        PSHS   U                        ; 85A1 3440
        JSR    velocity_right           ; 85A3 bd7e6a   오른쪽 속도를 정하고 이동
        JSR    move_actor               ; 85A6 bdaa1c
        PULS   U                        ; 85A9 3540
        LDA    <<-$0C,X                 ; 85AB a614     이동한 뒤의 좌표
        LDB    <<-$0A,X                 ; 85AD e616
        CMPB   ,U                       ; 85AF e1c4     위쪽 길이 아니면 오른쪽 한계만 본다
        BNE    loc_85C2                 ; 85B1 260f
        CMPA   #$8A                     ; 85B3 818a     비탈 입구 X $8A-$8F인가
        BCS    loc_859B                 ; 85B5 25e4     비탈 입구보다 왼쪽
        CMPA   #$8F                     ; 85B7 818f     입구를 지나쳤으면 한계만 본다
        BHI    loc_85C2                 ; 85B9 2207
        LDA    #$8A                     ; 85BB 868a     비탈 아래 끝에 맞추고
        STA    <<-$0C,X                 ; 85BD a714
        DEC    <<-$0E,X                 ; 85BF 6a12     구간 4(비탈)로 올라선다
        RTS                             ; 85C1 39
loc_85C2
        CMPA   #$EA                     ; 85C2 81ea     화면 오른쪽 한계 $EA
        BLS    loc_859B                 ; 85C4 23d5
        LDA    #$EA                     ; 85C6 86ea     한계를 넘으면 되돌린다
        STA    <<-$0C,X                 ; 85C8 a714
        RTS                             ; 85CA 39
loc_85CB
        JSR    check_lane_up            ; 85CB bd83cb   위로 더 갈 수 있나 (캐리 = 막힘)
        BCS    loc_85EE                 ; 85CE 251e     막혀 있으면 제자리
        JMP    walk_up_to_lane          ; 85D0 7e840f   위로 이동
loc_85D3
        JSR    check_lane_down          ; 85D3 bd83af   아래로 더 갈 수 있나 (캐리 = 막힘)
        BCS    loc_85EE                 ; 85D6 2516     막혀 있으면 제자리
        JMP    walk_down_to_lane        ; 85D8 7e83fe   아래로 이동

* ---- path3_seg6: 방 3의 구간 6 (맨 아래 복도) 이동
* 비탈이 없는 단순한 두 줄 길이라 좌우 한계와 위아래 한계만 본다.
path3_seg6
        LDU    #r3_bottom_limits        ; 85DB ced8d5   이 구간의 한계표 (위 $12, 아래 $0A)
        CMPB   #$01                     ; 85DE c101     왼쪽
        BEQ    loc_85EF                 ; 85E0 270d
        CMPB   #$02                     ; 85E2 c102     오른쪽
        BEQ    loc_85F7                 ; 85E4 2711
        CMPB   #$04                     ; 85E6 c104     위
        BEQ    loc_860D                 ; 85E8 2723
        CMPB   #$08                     ; 85EA c108     아래
        BEQ    loc_8615                 ; 85EC 2727
loc_85EE
        RTS                             ; 85EE 39
loc_85EF
        JSR    snap_to_lane             ; 85EF bd83d3   길 높이에 맞춘다
        BCS    loc_85EE                 ; 85F2 25fa     두 길의 중간이면 가로로 못 간다
        JMP    walk_left_to_edge        ; 85F4 7e8375   왼쪽 이동 (한계 $18)
loc_85F7
        JSR    snap_to_lane             ; 85F7 bd83d3   길 높이에 맞춘다
        BCS    loc_85EE                 ; 85FA 25f2     두 길의 중간이면 가로로 못 간다

* 오른쪽으로 걷고 화면 오른쪽 한계 $EA에서 멈춘다. 방 1의 구간들도 여기로 뛰어온다.
walk_right_edge
        JSR    velocity_right           ; 85FC bd7e6a   오른쪽 속도를 정하고 이동
        JSR    move_actor               ; 85FF bdaa1c
        LDA    <<-$0C,X                 ; 8602 a614     한계를 넘었나
        CMPA   #$EA                     ; 8604 81ea     화면 오른쪽 한계
        BLS    loc_85EE                 ; 8606 23e6
        LDA    #$EA                     ; 8608 86ea     한계에서 멈춘다
        STA    <<-$0C,X                 ; 860A a714
        RTS                             ; 860C 39
loc_860D
        JSR    check_lane_up            ; 860D bd83cb   위로 더 갈 수 있나
        BCS    loc_85EE                 ; 8610 25dc
        JMP    walk_up_to_lane          ; 8612 7e840f   위로 이동
loc_8615
        JSR    check_lane_down          ; 8615 bd83af   아래로 더 갈 수 있나
        BCS    loc_85EE                 ; 8618 25d4
        JMP    walk_down_to_lane        ; 861A 7e83fe   아래로 이동

* ---- place_at_seat: 닿은 자리의 좌표를 찾아 obj14를 그 자리에 놓는다
* +$14가 가리키는 자리 번호(1부터)로 좌표표 $D8E9을 읽는다. 이동 처리($7D9E)가 자리에 부딪혔을 때 부른다.
place_at_seat
        LDA    [<4,X]                   ; 861D a69804   부딪힌 자리의 번호 (1부터)
        DECA                            ; 8620 4a       번호는 1부터이므로 1을 뺀다
        LDU    #seat_pos                ; 8621 ced8e9   자리 좌표표 (X, Y 두 바이트씩)
        LSLA                            ; 8624 48
        LDD    A,U                      ; 8625 ecc6     자리의 X, Y
        STA    obj14_x                  ; 8627 b72f14   자리 그림 obj14의 위치
        STB    obj14_y                  ; 862A f72f16
        STD    <<$0E,X                  ; 862D ed0e     주인공에도 자리 좌표를 기억해 둔다
        LDA    #$01                     ; 862F 8601
        STA    obj14_on                 ; 8631 b72f10   obj14를 보이게 한다
        RTS                             ; 8634 39

* ---- state_doorway: 주인공 동작 5 = 열린 문 안에서 움직이기
* B = 방향 입력 비트. 방향이 바뀌면 걷기 애니메이션을 바꾸고, 방향별 루틴이 문을 벗어났는지 검사한다.
state_doorway
        BITB   #$01                     ; 8635 c501     왼쪽
        BNE    loc_864E                 ; 8637 2615
        BITB   #$02                     ; 8639 c502     오른쪽
        BNE    loc_8646                 ; 863B 2609
        BITB   #$04                     ; 863D c504     위
        BNE    loc_8652                 ; 863F 2611
        BITB   #$08                     ; 8641 c508     아래
        BNE    loc_864A                 ; 8643 2605
        RTS                             ; 8645 39       입력이 없으면 문 안에 서 있는다
loc_8646
        LDB    #$00                     ; 8646 c600     방향 0 = 오른쪽
        BRA    loc_8654                 ; 8648 200a
loc_864A
        LDB    #$01                     ; 864A c601     방향 1 = 아래
        BRA    loc_8654                 ; 864C 2006
loc_864E
        LDB    #$02                     ; 864E c602     방향 2 = 왼쪽
        BRA    loc_8654                 ; 8650 2002
loc_8652
        LDB    #$03                     ; 8652 c603     방향 3 = 위
loc_8654
        CMPB   <<-3,X                   ; 8654 e11d     방향이 그대로면 애니메이션도 그대로
        BEQ    loc_8660                 ; 8656 2708
        STB    <<-3,X                   ; 8658 e71d     새 방향 기록
        LDU    #anim_player             ; 865A cedbdd   주인공 걷기 애니메이션 (방향별 4종)
        JSR    anim_set                 ; 865D bd6660   새 방향의 걷기를 처음부터
loc_8660
        LDA    <<-3,X                   ; 8660 a61d     방향별 처리 루틴을 부른다
        LDU    #doorway_dir_tbl         ; 8662 ce8680
        LSLA                            ; 8665 48
        JSR    [A,U]                    ; 8666 add6     속도를 정하고 문 경계를 검사
        LDD    <<-$0C,X                 ; 8668 ec14     X 이동
        ADDD   <<-2,X                   ; 866A e31e
        STD    <<-$0C,X                 ; 866C ed14
        STD    <$1C,X                   ; 866E ed881c   두 번째 스프라이트도 같은 X
        LDD    <<-$0A,X                 ; 8671 ec16     Y 이동
        ADDD   ,X                       ; 8673 e384
        STD    <<-$0A,X                 ; 8675 ed16
        ADDA   #$10                     ; 8677 8b10     두 번째 스프라이트는 16픽셀 위
        STD    <$1E,X                   ; 8679 ed881e
        JSR    anim_step                ; 867C bd6667   걷는 모습 진행
        RTS                             ; 867F 39

* 문 안에서의 방향별 처리 (방향 0 오른쪽, 1 아래, 2 왼쪽, 3 위). state_doorway가 읽는다.
doorway_dir_tbl
        FDB    doorway_right            ; 8680
        FDB    doorway_down             ; 8682
        FDB    doorway_left             ; 8684
        FDB    doorway_up               ; 8686

* ---- doorway_right: 문 안에서 오른쪽으로. 문틀을 벗어나면 보통 걷기로 돌아간다
doorway_right
        JSR    velocity_right           ; 8688 bd7e6a   오른쪽 속도
        LDU    #door_y                  ; 868B ce30f9   문의 Y, 왼쪽 X, 오른쪽 X
        LDA    <<-$0A,X                 ; 868E a616     문턱보다 안쪽(위)에 있나
        CMPA   ,U                       ; 8690 a1c4
        BHI    loc_869F                 ; 8692 220b     안쪽이면 문턱으로 되돌린다
        LDA    <<-$0C,X                 ; 8694 a614     문의 오른쪽 끝을 지났나
        CMPA   <<2,U                    ; 8696 a142     오른쪽 한계와 비교
        BLS    loc_86A3                 ; 8698 2309
        CLR    door_phase               ; 869A 7f30f8   문을 벗어났다
        CLR    <<-$0F,X                 ; 869D 6f11     동작 0 = 걷기로
loc_869F
        LDA    ,U                       ; 869F a6c4     문턱 높이에 맞춘다
        STA    <<-$0A,X                 ; 86A1 a716
loc_86A3
        RTS                             ; 86A3 39

* ---- doorway_down: 문 안에서 아래로. 문턱을 내려오면 보통 걷기로 돌아간다
doorway_down
        LDD    #$FF00                   ; 86A4 ccff00   아래로 1픽셀/프레임
        STD    ,X                       ; 86A7 ed84
        CLR    <<-2,X                   ; 86A9 6f1e     가로로는 움직이지 않는다
        CLR    <<-1,X                   ; 86AB 6f1f
        LDU    #door_y                  ; 86AD ce30f9   문의 Y
        LDA    <<-$0A,X                 ; 86B0 a616
        CMPA   ,U                       ; 86B2 a1c4     아직 문턱이거나 그 안쪽
        BCC    loc_86BB                 ; 86B4 2405
        CLR    door_phase               ; 86B6 7f30f8   문에서 나왔다
        CLR    <<-$0F,X                 ; 86B9 6f11     동작 0 = 걷기로
loc_86BB
        RTS                             ; 86BB 39

* ---- doorway_left: 문 안에서 왼쪽으로. doorway_right와 좌우만 반대
doorway_left
        JSR    velocity_left            ; 86BC bd7e79   왼쪽 속도
        LDU    #door_y                  ; 86BF ce30f9   문의 Y, 왼쪽 X, 오른쪽 X
        LDA    <<-$0A,X                 ; 86C2 a616     문턱보다 안쪽에 있나
        CMPA   ,U                       ; 86C4 a1c4
        BHI    loc_86D3                 ; 86C6 220b
        LDA    <<-$0C,X                 ; 86C8 a614     문의 왼쪽 끝을 지났나
        CMPA   <<1,U                    ; 86CA a141     왼쪽 한계와 비교
        BCC    loc_86D7                 ; 86CC 2409
        CLR    door_phase               ; 86CE 7f30f8   문을 벗어났다
        CLR    <<-$0F,X                 ; 86D1 6f11     동작 0 = 걷기로
loc_86D3
        LDA    ,U                       ; 86D3 a6c4     문턱 높이에 맞춘다
        STA    <<-$0A,X                 ; 86D5 a716
loc_86D7
        RTS                             ; 86D7 39

* ---- doorway_up: 문 안에서 위로. 문턱에서 8픽셀 들어가면 문을 지난 것으로 한다
doorway_up
        LDD    #$0100                   ; 86D8 cc0100   위로 1픽셀/프레임
        STD    ,X                       ; 86DB ed84
        CLR    <<-2,X                   ; 86DD 6f1e     가로로는 움직이지 않는다
        CLR    <<-1,X                   ; 86DF 6f1f
        LDU    #door_y                  ; 86E1 ce30f9   문의 Y, 왼쪽 X, 오른쪽 X
        LDA    <<-$0A,X                 ; 86E4 a616     이미 문턱을 넘었나
        CMPA   ,U                       ; 86E6 a1c4
        BHI    loc_86F6                 ; 86E8 220c
        LDA    <<-$0C,X                 ; 86EA a614     문틀 폭 안에 서 있어야 들어갈 수 있다
        CMPA   <<1,U                    ; 86EC a141
        BCS    loc_8703                 ; 86EE 2513
        CMPA   <<2,U                    ; 86F0 a142     오른쪽 문틀에 걸리면 못 들어간다
        BHI    loc_8703                 ; 86F2 220f
        BRA    loc_8707                 ; 86F4 2011
loc_86F6
        SUBA   #$08                     ; 86F6 8008     문턱보다 8픽셀 이상 들어갔나
        CMPA   ,U                       ; 86F8 a1c4
        BCS    loc_8707                 ; 86FA 250b
        LDA    #$04                     ; 86FC 8604     문 통과 완료: 방 이동 처리($C22C)가 이어받는다
        STA    door_phase               ; 86FE b730f8
        BRA    loc_8707                 ; 8701 2004
loc_8703
        CLR    ,X                       ; 8703 6f84     문틀에 막혀 제자리
        CLR    <<1,X                    ; 8705 6f01
loc_8707
        RTS                             ; 8707 39

* ---- state_throwing: 주인공 동작 7 = 던지는 자세로 잠깐 멈추기
state_throwing
        DEC    throw_pose_timer         ; 8708 7a31f4   자세 유지 시간 (처음 $15 = 21프레임)
        BNE    loc_8712                 ; 870B 2605     시간이 남았으면 자세 유지
        LDA    rank_ptr                 ; 870D b631f3   끝나면 던지기 전의 동작으로 돌아간다
        STA    <<-$0F,X                 ; 8710 a711
loc_8712
        RTS                             ; 8712 39

* ---- stub_8713: 아무 일도 하지 않는다 (내용이 지워진 루틴으로 보인다)
stub_8713
        RTS                             ; 8713 39       세 곳에서 부르지만 비어 있다

* ---- stub_8714: 아무 일도 하지 않는다 (내용이 지워진 루틴으로 보인다)
stub_8714
        RTS                             ; 8714 39       세 곳에서 부르지만 비어 있다
