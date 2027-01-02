* item_throw.asm - $8715 부터

* ---- items_update: 방 4와 5에서 매 프레임 던질 물건을 처리한다
* 물건 자리 그림, 점멸, 줍기/던지기 입력, 그리고 obj2-obj4(손에 든 것과 날아가는 것)의 이동을 차례로 한다.
items_update
        JSR    items_draw               ; 8715 bd8a14   개수에 맞춰 물건 자리를 다시 그린다
        JSR    items_blink              ; 8718 bd8bef   남은 물건이 있는 자리를 점멸시킨다
        BSR    item_input               ; 871B 8d3d     버튼을 보고 줍거나 던진다
        LDX    #obj2_ix                 ; 871D 8e2c80   물건 객체 3개: obj2, obj3, obj4
        LDA    #$03                     ; 8720 8603     객체 3개
        STA    <tmp_52                  ; 8722 9752
loc_8724
        BSR    item_step                ; 8724 8d08     물건 하나 진행
        LEAX   <$38,X                   ; 8726 308838   다음 객체
        DEC    <tmp_52                  ; 8729 0a52
        BNE    loc_8724                 ; 872B 26f7
loc_872D
        RTS                             ; 872D 39

* ---- item_step: 물건 객체 하나를 한 프레임 진행
* +$13이 0이 아니면 날아가는 중, +$15가 0이 아니면 손에 들린 상태다.
item_step
        LDA    <<-$10,X                 ; 872E a610     쓰지 않는 객체
        BEQ    loc_872D                 ; 8730 27fb
        LDA    <<3,X                    ; 8732 a603     던져진 물건인가
        BNE    loc_873B                 ; 8734 2605
        LDA    <<5,X                    ; 8736 a605     손에 들린 물건인가
        BNE    item_follow_hand         ; 8738 2609     손에 들려 있으면 주인공을 따라간다
        RTS                             ; 873A 39       둘 다 아니면 그대로
loc_873B
        LDU    #item_fly_tbl            ; 873B ced933   날아가는 물건의 단계별 처리
        LDA    <<-$0E,X                 ; 873E a612     단계 0 비행, 1 부딪힌 뒤 대기, 2 없애기
        LSLA                            ; 8740 48
        JMP    [A,U]                    ; 8741 6ed6
item_follow_hand
        LDB    #$08                     ; 8743 c608     몸 중심에서 8픽셀 옆
        LDA    obj0_dir                 ; 8745 b62c0d   주인공 방향
        BITA   #$02                     ; 8748 8502     비트 1: 왼쪽(2)과 위(3)
        BEQ    loc_874D                 ; 874A 2701
        NEGB                            ; 874C 50       그때는 왼쪽 옆에 둔다
loc_874D
        ADDB   obj0_x                   ; 874D fb2c04   주인공 위치를 따라다닌다
        STB    <<-$0C,X                 ; 8750 e714     물건의 X
        LDA    obj0_y                   ; 8752 b62c06   높이는 발에서 10픽셀 위
        ADDA   #$0A                     ; 8755 8b0a
        STA    <<-$0A,X                 ; 8757 a716     물건의 Y
        RTS                             ; 8759 39

* ---- item_input: 버튼 1을 보고 물건을 줍거나, 들고 있으면 던지기 처리로 간다
item_input
        LDA    obj0_flags               ; 875A b62c12   이미 물건을 들고 있나 (비트 6)
        BITA   #$40                     ; 875D 8540
        LBNE   loc_87E2                 ; 875F 1026007f 들고 있으면 던지기 쪽으로
        LDA    <pad_old                 ; 8763 963a     이번 프레임에 새로 눌린 버튼만
        COMA                            ; 8765 43
        ANDA   <pad                     ; 8766 9439
        BITA   #$10                     ; 8768 8510     버튼 1
        BEQ    loc_879D                 ; 876A 2731
        BSR    item_in_reach            ; 876C 8d38     가까이에 물건 자리가 있나
        BCC    loc_879D                 ; 876E 242d     없으면 끝
        LDX    #obj2_ix                 ; 8770 8e2c80   빈 물건 객체를 찾는다
        LDA    #$03                     ; 8773 8603     객체 3개까지
        STA    <tmp_53                  ; 8775 9753
loc_8777
        LDA    <<-$10,X                 ; 8777 a610     사용 중이면 다음 객체
        BNE    loc_879E                 ; 8779 2623
        LDA    <<3,Y                    ; 877B a623     그 자리의 번호
        DEC    A,U                      ; 877D 6ac6     남은 개수를 하나 줄인다
        LDB    <<2,Y                    ; 877F e622     물건 종류
        STB    <<-3,X                   ; 8781 e71d     종류를 객체에 기록 (아래 4비트는 충돌음 선택에 쓴다)
        LDA    #$01                     ; 8783 8601
        STA    <<5,X                    ; 8785 a705     손에 들린 상태로
        STA    <<-$10,X                 ; 8787 a710     객체 사용 시작
        LSRB                            ; 8789 54       종류의 위 4비트가 그림 번호
        LSRB                            ; 878A 54
        LSRB                            ; 878B 54
        LSRB                            ; 878C 54
        LSLB                            ; 878D 58       타일과 속성 두 바이트씩
        LDU    #item_gfx                ; 878E ced939   물건 그림표
        LDD    B,U                      ; 8791 ecc5
        STD    <<-8,X                   ; 8793 ed18     타일과 속성
        LDA    obj0_flags               ; 8795 b62c12   주인공에게 '들고 있음' 표시
        ORA    #$40                     ; 8798 8a40
        STA    obj0_flags               ; 879A b72c12   이제 물건을 든 상태
loc_879D
        RTS                             ; 879D 39
loc_879E
        LEAX   <$38,X                   ; 879E 308838   다음 객체
        DEC    <tmp_53                  ; 87A1 0a53
        BNE    loc_8777                 ; 87A3 26d2
        RTS                             ; 87A5 39       빈 객체가 없으면 못 줍는다

* ---- item_in_reach: 물건이 남은 자리가 손 닿는 곳에 있는지 찾는다
* 결과: 캐리 = 있음, Y = 자리 항목(4바이트), U = 남은 개수 배열.
item_in_reach
        LDA    obj0_state               ; 87A6 b62c01   던지는 자세 중에는 줍지 못한다
        CMPA   #$07                     ; 87A9 8107     동작 7 = 던지기 자세
        BEQ    loc_87E0                 ; 87AB 2733
        LDY    #item_spots              ; 87AD 108ed943 방별 물건 자리 목록
        LDA    <stage                   ; 87B1 9671
        LSLA                            ; 87B3 48
        LDY    A,Y                      ; 87B4 10aea6
        LDU    #item_stock0             ; 87B7 ce2b0d   자리별 남은 개수
loc_87BA
        LDA    <<3,Y                    ; 87BA a623     이 자리의 번호
        LDA    A,U                      ; 87BC a6c6
        BEQ    loc_87D8                 ; 87BE 2718     다 떨어진 자리는 건너뛴다
        LDA    obj0_x2                  ; 87C0 b62c2c   가로 거리
        SUBA   ,Y                       ; 87C3 a0a4
        ADDA   #$10                     ; 87C5 8b10     좌우 16픽셀 안이면 통과
        CMPA   #$20                     ; 87C7 8120
        BHI    loc_87D8                 ; 87C9 220d     멀면 다음 자리
        LDA    obj0_y                   ; 87CB b62c06   세로 거리
        SUBA   <<1,Y                    ; 87CE a021
        ADDA   #$10                     ; 87D0 8b10     위아래 16픽셀 안이면 통과
        CMPA   #$20                     ; 87D2 8120
        BHI    loc_87D8                 ; 87D4 2202     멀면 다음 자리
        COMA                            ; 87D6 43       캐리 = 찾았다
        RTS                             ; 87D7 39
loc_87D8
        LEAY   <<4,Y                    ; 87D8 3124     다음 자리 항목
        LDA    ,Y                       ; 87DA a6a4
        CMPA   #$FF                     ; 87DC 81ff     $FF = 목록 끝
        BNE    loc_87BA                 ; 87DE 26da     목록이 끝날 때까지
loc_87E0
        CLRA                            ; 87E0 4f       캐리 없음 = 닿는 자리가 없다
        RTS                             ; 87E1 39
loc_87E2
        LDB    #$03                     ; 87E2 c603     물건 객체 3개 중에서
        LDX    #obj2_ix                 ; 87E4 8e2c80
loc_87E7
        LDA    <<-$10,X                 ; 87E7 a610     사용 중이고
        BEQ    loc_87EF                 ; 87E9 2704
        LDA    <<5,X                    ; 87EB a605     손에 들린 것을 찾는다
        BNE    loc_87F6                 ; 87ED 2607
loc_87EF
        LEAX   <$38,X                   ; 87EF 308838   다음 객체
        DECB                            ; 87F2 5a
        BNE    loc_87E7                 ; 87F3 26f2
        RTS                             ; 87F5 39
loc_87F6
        LDU    #throw_step_tbl          ; 87F6 ced969   던지기 단계별 처리
        LDA    <<-$0E,X                 ; 87F9 a612     단계 0 버튼 대기, 1 조준 요청, 2 조준 계산이 끝나면 발사
        LSLA                            ; 87FB 48
        JMP    [A,U]                    ; 87FC 6ed6

* ---- throw_wait_button: 던지기 단계 0. 버튼 1을 누르면 던지는 자세를 잡는다
throw_wait_button
        LDA    obj0_state               ; 87FE b62c01   고함(동작 4) 중에는 던질 수 없다
        CMPA   #$04                     ; 8801 8104
        BEQ    loc_8834                 ; 8803 272f
        LDA    <pad_old                 ; 8805 963a     새로 눌린 버튼만
        COMA                            ; 8807 43
        ANDA   <pad                     ; 8808 9439
        BITA   #$10                     ; 880A 8510     버튼 1
        BEQ    loc_8834                 ; 880C 2726
        LDU    #throw_pose_tiles        ; 880E ced96f   방향별 던지는 자세 타일
        LDA    obj0_dir                 ; 8811 b62c0d   주인공 방향
        ANDA   #$03                     ; 8814 8403
        LSLA                            ; 8816 48
        LDD    A,U                      ; 8817 ecc6     첫째, 둘째 스프라이트 타일
        STA    obj0_tile                ; 8819 b72c08   몸 아래쪽 스프라이트
        STB    obj0_tile2               ; 881C f72c30   몸 위쪽 스프라이트
        LDA    obj0_state               ; 881F b62c01   지금 동작을 기억해 두고
        LDB    #$15                     ; 8822 c615     자세 유지 시간 21프레임
        STD    rank_ptr                 ; 8824 fd31f3   $31F3 = 되돌아갈 동작, $31F4 = 시간
        LDA    #$07                     ; 8827 8607     동작 7 = 던지기 자세
        STA    obj0_state               ; 8829 b72c01
        LDA    <pad                     ; 882C 9639     이 프레임의 버튼 2 입력은 버린다
        ANDA   #$DF                     ; 882E 84df
        STA    <pad                     ; 8830 9739
        INC    <<-$0E,X                 ; 8832 6c12     조준 단계로
loc_8834
        RTS                             ; 8834 39

* ---- throw_aim: 던지기 단계 1. 가장 가까운 상대 쪽으로 던질 속도를 계산하도록 요청한다
* 나눗셈이 오래 걸려서 메인 루프의 작업 $10에 맡기고, $3100과 task_busy로 겹치지 않게 한다.
throw_aim
        LDA    aim_lock                 ; 8835 b63100   다른 물체가 속도 계산을 쓰는 중이면 기다린다
        BNE    loc_8855                 ; 8838 261b
        LDU    #obj0_on2                ; 883A ce2c28   던지는 쪽 = 주인공
        PSHS   X                        ; 883D 3410     물건 객체 포인터 보존
        BSR    aim_nearest              ; 883F 8d15     Y = 목표 객체
        PULS   X                        ; 8841 3510
        JSR    aim_setup                ; 8843 bdb24f   두 점과 거리를 계산 칸에 넣는다
        LDA    #$03                     ; 8846 8603     계산이 끝날 때까지 0이 아님
        STA    <task_busy               ; 8848 976a     작업이 끝나면 메인 루프가 0으로 만든다
        STA    aim_lock                 ; 884A b73100   속도 계산 칸 사용 중
        LDD    #$1000                   ; 884D cc1000   작업 $10 = 방향별 속도 계산
        JSR    post_task                ; 8850 bd6643   메인 루프에 계산을 맡긴다
        INC    <<-$0E,X                 ; 8853 6c12     계산 결과를 기다리는 단계로
loc_8855
        RTS                             ; 8855 39

* ---- aim_nearest: 던질 목표를 고른다. Y = 목표 객체+$28
aim_nearest
        BSR    aim_collect              ; 8856 8d09     후보와 거리를 모은다
        LDA    <tmp_52                  ; 8858 9652     후보가 있으면 가장 가까운 것을 찾는다
        BNE    loc_88B9                 ; 885A 265d
        LDY    #obj13_on2               ; 885C 108e2f00 후보가 없으면 obj13 쪽으로 던진다
        RTS                             ; 8860 39

* ---- aim_collect: 쫓아오는 상대 obj1, obj13, obj10, obj9까지의 거리를 모은다
* 상태(+1)가 $0A인 상대는 뺀다($0A는 넘어져 있는 상태로 보인다). 사용 중 여부(+0)는 검사하지 않는다.
aim_collect
        CLR    <tmp_52                  ; 8861 0f52     후보 수
        LDX    #aim_dist                ; 8863 8e2b10   거리 배열
        LDY    #obj1_on2                ; 8866 108e2c60 후보 1: obj1
        LDA    <-$27,Y                  ; 886A a6a8d9   그 객체의 상태(+1)
        CMPA   #$0A                     ; 886D 810a     $0A면 제외
        BEQ    loc_8873                 ; 886F 2702
        BSR    aim_add                  ; 8871 8d28     거리 기록
loc_8873
        LDY    #obj13_on2               ; 8873 108e2f00 후보 2: obj13
        LDA    <-$27,Y                  ; 8877 a6a8d9   상태 확인
        CMPA   #$0A                     ; 887A 810a     넘어져 있으면 제외
        BEQ    loc_8880                 ; 887C 2702
        BSR    aim_add                  ; 887E 8d1b     거리 기록
loc_8880
        LDY    #obj10_on2               ; 8880 108e2e58 후보 3: obj10
        LDA    <-$27,Y                  ; 8884 a6a8d9   상태 확인
        CMPA   #$0A                     ; 8887 810a     넘어져 있으면 제외
        BEQ    loc_888D                 ; 8889 2702
        BSR    aim_add                  ; 888B 8d0e     거리 기록
loc_888D
        LDY    #obj9_on2                ; 888D 108e2e20 후보 4: obj9
        LDA    <-$27,Y                  ; 8891 a6a8d9   상태 확인
        CMPA   #$0A                     ; 8894 810a     넘어져 있으면 제외
        BEQ    loc_889A                 ; 8896 2702
        BSR    aim_add                  ; 8898 8d01     거리 기록
loc_889A
        RTS                             ; 889A 39

* ---- aim_add: U(주인공)와 Y(상대) 사이의 거리를 후보 목록에 덧붙인다
* 거리 = 가로 차이 + 세로 차이. X는 aim_dist의 다음 칸으로 나아간다.
aim_add
        JMP    aim_add_check            ; FIX aim
aim_add_go
        SUBB   <<4,Y                    ; 889E e024
        BCC    loc_88A3                 ; 88A0 2401
        NEGB                            ; 88A2 50       절댓값
loc_88A3
        STD    <tmp_50                  ; 88A3 dd50     가로 거리 보관
        LDB    <<6,U                    ; 88A5 e646     세로 차이
        SUBB   <<6,Y                    ; 88A7 e026
        BCC    loc_88AC                 ; 88A9 2401
        NEGB                            ; 88AB 50       절댓값
loc_88AC
        ADDD   <tmp_50                  ; 88AC d350     두 차이를 더한다
        STD    ,X++                     ; 88AE ed81     aim_dist에 기록
        STD    <$12,X                   ; 88B0 ed8812   aim_work에도 같은 값 (정렬용 사본)
        STY    <<8,X                    ; 88B3 10af08   aim_obj에 상대의 주소
        INC    <tmp_52                  ; 88B6 0c52     후보 수 +1
        RTS                             ; 88B8 39
loc_88B9
        LDX    #aim_work                ; 88B9 8e2b24   사본에서 가장 작은 거리를 끝으로 밀어 낸다
loc_88BC
        DEC    <tmp_52                  ; 88BC 0a52     비교할 이웃이 남았나
        BEQ    loc_88D3                 ; 88BE 2713     다 비교했다
        LDD    ,X++                     ; 88C0 ec81     앞쪽 거리
        CMPD   ,X                       ; 88C2 10a384   뒤쪽이 작거나 같으면 그대로
        BCC    loc_88BC                 ; 88C5 24f5
        STD    <tmp_50                  ; 88C7 dd50     앞쪽이 작으면 둘을 바꿔 작은 값을 뒤로
        LDD    ,X                       ; 88C9 ec84
        STD    <<-2,X                   ; 88CB ed1e
        LDD    <tmp_50                  ; 88CD dc50     바꾼 나머지 값
        STD    ,X                       ; 88CF ed84
        BRA    loc_88BC                 ; 88D1 20e9
loc_88D3
        CLR    <tmp_50                  ; 88D3 0f50     원래 배열에서의 위치
        LDD    ,X                       ; 88D5 ec84     찾은 최소 거리
        LDX    #aim_dist                ; 88D7 8e2b10   같은 거리가 몇 번째 후보인지 찾는다
loc_88DA
        CMPD   ,X++                     ; 88DA 10a381   같은 값인가
        BEQ    loc_88E3                 ; 88DD 2704
        INC    <tmp_50                  ; 88DF 0c50     다음 후보
        BRA    loc_88DA                 ; 88E1 20f7
loc_88E3
        LDX    #aim_obj                 ; 88E3 8e2b1a   후보의 객체 주소 목록
        LDA    <tmp_50                  ; 88E6 9650
        LSLA                            ; 88E8 48       16비트 항목
        LDY    A,X                      ; 88E9 10ae86   Y = 가장 가까운 상대
        RTS                             ; 88EC 39

* ---- throw_launch: 던지기 단계 2. 속도 계산이 끝나면 물건을 손에서 놓는다
throw_launch
        LDA    <task_busy               ; 88ED 966a     계산이 아직 안 끝났으면 기다린다
        BNE    loc_8913                 ; 88EF 2622
        CLR    aim_lock                 ; 88F1 7f3100   속도 계산 칸을 돌려준다
        INC    <<-$10,X                 ; 88F4 6c10     사용 표시를 2로 (날아가는 중)
        LDA    obj0_x2                  ; 88F6 b62c2c   출발점은 주인공의 위쪽 스프라이트 위치
        STA    <<-$0C,X                 ; 88F9 a714
        LDA    obj0_y2                  ; 88FB b62c2e   출발 높이
        STA    <<-$0A,X                 ; 88FE a716
        JSR    snd_throw                ; 8900 bdbcda   던지는 소리 (명령 6)
        LDA    #$01                     ; 8903 8601     이제 날아가는 물건
        STA    <<3,X                    ; 8905 a703
        LDA    obj0_flags               ; 8907 b62c12   '들고 있음' 표시를 지운다
        ANDA   #$BF                     ; 890A 84bf     비트 6만 지운다
        STA    obj0_flags               ; 890C b72c12
        CLR    <<-$0E,X                 ; 890F 6f12     비행 단계 0부터
        CLR    <<5,X                    ; 8911 6f05     손에 들린 상태 해제
loc_8913
        RTS                             ; 8913 39

* ---- state_knocked: 주인공 동작 6 = 밀려 넘어졌다가 일어나기
* +$16이 넘어뜨린 상대의 객체 주소, $31F0이 방향이다. 상대 옆으로 옮겨 놓고 $14프레임 뒤 자세를 바꾸며 $40프레임이 되면 다시 걷는다.
state_knocked
        LDA    fall_timer               ; 8914 b631f1   시작한 뒤 지난 프레임
        BNE    loc_8991                 ; 8917 2678
        LDA    <stage                   ; 8919 9671     고함 그림이 남아 있으면 지운다
        CMPA   #$02                     ; 891B 8102     방 2에서는
        BNE    knocked_clear_wave       ; 891D 2605
        CLR    obj12_on                 ; 891F 7f2ea0   obj12를 쓴다
        BRA    knocked_begin            ; 8922 2003
knocked_clear_wave
        CLR    obj11_on                 ; 8924 7f2e68   그 밖의 방은 obj11
knocked_begin
        INC    fall_timer               ; 8927 7c31f1   첫 프레임에만 아래 준비를 한다
        LDU    <<6,X                    ; 892A ee06     넘어뜨린 상대
        LDA    <<4,U                    ; 892C a644     상대의 X좌표
        LDB    caught_side              ; 892E f631f0   어느 쪽으로 밀렸나
        BEQ    loc_8940                 ; 8931 270d
        SUBA   #$15                     ; 8933 8015     상대 왼쪽 21픽셀 자리
        STA    <<-$0C,X                 ; 8935 a714
        SUBA   #$04                     ; 8937 8004     두 번째 스프라이트는 4픽셀 더 왼쪽
        STA    <$1C,X                   ; 8939 a7881c
        LDB    #$00                     ; 893C c600     왼쪽으로 넘어지는 그림
        BRA    loc_894B                 ; 893E 200b
loc_8940
        ADDA   #$15                     ; 8940 8b15     상대 오른쪽 21픽셀 자리
        STA    <<-$0C,X                 ; 8942 a714
        ADDA   #$04                     ; 8944 8b04     두 번째 스프라이트는 4픽셀 더 오른쪽
        STA    <$1C,X                   ; 8946 a7881c
        LDB    #$01                     ; 8949 c601     오른쪽으로 넘어지는 그림
loc_894B
        LDU    #left_wall_x             ; 894B ced881   높이별 벽 위치 표 (왼쪽 벽 기준)
        LDA    <<-$0A,X                 ; 894E a616     Y좌표 8픽셀마다 한 칸
        LSRA                            ; 8950 44
        LSRA                            ; 8951 44
        LSRA                            ; 8952 44
        LDA    A,U                      ; 8953 a6c6     이 높이에서 왼쪽 벽의 X
        CMPA   <<-$0C,X                 ; 8955 a114     왼쪽 벽 안쪽이면 괜찮다
        BCS    loc_8962                 ; 8957 2509     왼쪽 벽을 넘지 않았다
        STA    <<-$0C,X                 ; 8959 a714     벽에 붙인다
        SUBA   #$04                     ; 895B 8004     두 번째 스프라이트도 함께
        STA    <$1C,X                   ; 895D a7881c
        BRA    loc_896E                 ; 8960 200c
loc_8962
        NEGA                            ; 8962 40       부호를 바꾸면 좌우 대칭인 오른쪽 벽
        CMPA   <<-$0C,X                 ; 8963 a114
        BHI    loc_896E                 ; 8965 2207     오른쪽 벽도 넘지 않았다
        STA    <<-$0C,X                 ; 8967 a714     오른쪽 벽에 붙인다
        ADDA   #$04                     ; 8969 8b04     두 번째 스프라이트도 함께
        STA    <$1C,X                   ; 896B a7881c
loc_896E
        LDA    <<-$0A,X                 ; 896E a616     두 번째 스프라이트는
        ADDA   #$10                     ; 8970 8b10     16픽셀 위
        STA    <$1E,X                   ; 8972 a7881e
        LDU    #knocked_anims           ; 8975 cedb17   넘어지는 그림 (0 왼쪽, 1 오른쪽, 2 쓰러짐)
        JSR    anim_set                 ; 8978 bd6660
        RTS                             ; 897B 39
loc_897C
        LDB    #$02                     ; 897C c602     $14프레임째: 쓰러진 그림으로 바꾼다
        LDA    <<-$0A,X                 ; 897E a616     두 스프라이트를 다시 위아래로 맞춘다
        ADDA   #$10                     ; 8980 8b10
        STA    <$1E,X                   ; 8982 a7881e
        LDA    <<-$0C,X                 ; 8985 a614     가로 위치도 같게
        STA    <$1C,X                   ; 8987 a7881c
        LDU    #knocked_anims           ; 898A cedb17   같은 그림표의 2번
        JSR    anim_set                 ; 898D bd6660
        RTS                             ; 8990 39
loc_8991
        INC    fall_timer               ; 8991 7c31f1   시간 +1
        CMPA   #$14                     ; 8994 8114     20프레임까지는 넘어지는 중
        BCS    loc_89C3                 ; 8996 252b
        BEQ    loc_897C                 ; 8998 27e2     20프레임째에 그림 교체
        CMPA   #$40                     ; 899A 8140     64프레임까지 누워 있는다
        BCS    loc_89C3                 ; 899C 2525
        LDB    #$01                     ; 899E c601     일어난다: 아래를 보고
        STB    <<-3,X                   ; 89A0 e71d     방향 1 = 아래
        LDU    #anim_player             ; 89A2 cedbdd   걷기 애니메이션으로
        JSR    anim_set                 ; 89A5 bd6660
        JSR    set_dir_velocity         ; 89A8 bd7dd4   방향에 맞는 속도
        LDA    <<-$0C,X                 ; 89AB a614     두 번째 스프라이트 위치 복구
        STA    <$1C,X                   ; 89AD a7881c
        LDA    <<-$0A,X                 ; 89B0 a616
        ADDA   #$10                     ; 89B2 8b10     16픽셀 위
        STA    <$1E,X                   ; 89B4 a7881e
        LDA    <obj11_joined            ; 89B7 9684     ? 용도 미확인 표시($2984)
        BEQ    loc_89C1                 ; 89B9 2706
        JSR    stub_8714                ; 89BB bd8714   둘 다 빈 루틴이라 효과가 없다
        JSR    stub_8713                ; 89BE bd8713
loc_89C1
        CLR    <<-$0F,X                 ; 89C1 6f11     동작 0 = 걷기로
loc_89C3
        JSR    anim_step                ; 89C3 bd6667   넘어진 모습 진행
        RTS                             ; 89C6 39

* ---- player_caught_anim: 잡혀서 한 명을 잃을 때 쓰러지는 모습
* 잔기 상실 단계($69D9)가 매 프레임 부른다. 첫 호출에서 작은 객체를 모두 끄고 두 스프라이트를 옆으로 나란히 눕힌다.
player_caught_anim
        LDA    fall_timer               ; 89C7 b631f1   첫 호출인가
        BNE    loc_8A0D                 ; 89CA 2641     두 번째 호출부터는 애니메이션만
        LDA    #$0A                     ; 89CC 860a     작은 객체 10개
        STA    <tmp_50                  ; 89CE 9750
        LDY    #sub0_on                 ; 89D0 108e2fb8 sub0부터
        LDA    #$00                     ; 89D4 8600
loc_89D6
        STA    ,Y                       ; 89D6 a7a4     객체 끄기
        LEAY   <$20,Y                   ; 89D8 31a820   다음 작은 객체
        DEC    <tmp_50                  ; 89DB 0a50
        BNE    loc_89D6                 ; 89DD 26f7
        INC    fall_timer               ; 89DF 7c31f1   준비 끝 표시
        LDU    <<6,X                    ; 89E2 ee06     기준 객체 ($69CE에서 주인공 자신으로 정한다)
        LDA    <<4,U                    ; 89E4 a644     기준 X좌표
        LDB    caught_side              ; 89E6 f631f0   어느 쪽으로 넘어지나 (obj1의 방향값)
        BEQ    loc_89F6                 ; 89E9 270b
        SUBA   #$02                     ; 89EB 8002     왼쪽으로 2픽셀
        STA    <<-$0C,X                 ; 89ED a714
        STA    <$1C,X                   ; 89EF a7881c
        LDB    #$00                     ; 89F2 c600     왼쪽으로 쓰러진 그림
        BRA    loc_89FF                 ; 89F4 2009
loc_89F6
        ADDA   #$02                     ; 89F6 8b02     오른쪽으로 2픽셀
        STA    <<-$0C,X                 ; 89F8 a714
        STA    <$1C,X                   ; 89FA a7881c
        LDB    #$01                     ; 89FD c601     오른쪽으로 쓰러진 그림
loc_89FF
        LDA    <<-$0A,X                 ; 89FF a616     누웠으므로 두 스프라이트의 높이가 같다
        ADDA   #$10                     ; 8A01 8b10     머리 쪽 스프라이트를 16픽셀 위에 그대로 둔다 (mikie는 옆으로 눕힌다)
        STA    <$1E,X                   ; 8A03 a7881e
        LDU    #anim_player_caught      ; 8A06 cedbeb   쓰러진 모습의 애니메이션 표
        JSR    anim_set                 ; 8A09 bd6660
        RTS                             ; 8A0C 39
loc_8A0D
        INC    fall_timer               ; 8A0D 7c31f1   지난 프레임 +1
        JSR    anim_step                ; 8A10 bd6667   쓰러진 모습 진행
        RTS                             ; 8A13 39

* ---- items_draw: 방 4, 5의 물건 자리 세 곳을 남은 개수에 맞게 다시 그린다
* 1개 남으면 하나짜리 그림, 0개면 빈 그림으로 바꾼다(2-3개는 방을 그릴 때의 그림 그대로).
* 다 떨어진 순간 그 자리 위에 표시 스프라이트(sub4)를 한 번 띄우고, empty_sign_timer가 $80이 되면 지운다.
* ? 원작 버그: 2-3개 남은 자리에서는 tmp_51을 줄이지 않아 뒤의 자리를 한 번 부를 때 두세 번 처리한다. 그 자리가 비었으면 표시 시간도 그만큼 빨리 간다.
items_draw
        LDA    #$03                     ; 8A14 8603     처리할 자리 수
        STA    <tmp_51                  ; 8A16 9751
        LDA    <stage                   ; 8A18 9671     방 4와 5에만 물건이 있다
        CMPA   #$04                     ; 8A1A 8104
        BEQ    items_draw_room4         ; 8A1C 2707     방 4
        CMPA   #$05                     ; 8A1E 8105
        LBEQ   items_draw_room5         ; 8A20 102700b0 방 5는 자리 배치가 다르다
        RTS                             ; 8A24 39
items_draw_room4
        LDU    #vram_item4_0            ; 8A25 ce3cec   방 4, 자리 0
        LDA    item_stock0              ; 8A28 b62b0d   남은 개수
        BNE    loc_8A59                 ; 8A2B 262c     남아 있으면 개수에 맞는 그림으로
        LDA    empty_sign_timer         ; 8A2D b628e7   표시가 뜬 지 128번째인가
        CMPA   #$80                     ; 8A30 8180     $80번 세었으면
        BNE    loc_8A37                 ; 8A32 2603
        CLR    sub4_on                  ; 8A34 7f3038   표시를 지운다
loc_8A37
        LDA    sign_shown0              ; 8A37 b6304d   이 자리의 표시를 이미 띄웠나
        BNE    loc_8A56                 ; 8A3A 261a
        CLR    empty_sign_timer         ; 8A3C 7f28e7   표시 시간 시작
        LDB    #$01                     ; 8A3F c601     표시 스프라이트 켜기
        STB    sub4_on                  ; 8A41 f73038
        LDD    #$3870                   ; 8A44 cc3870   자리 0 위의 X $38, Y $70
        STA    sub4_x                   ; 8A47 b7303c
        STB    sub4_y                   ; 8A4A f7303e
        LDD    #$8D70                   ; 8A4D cc8d70   타일 $8D, 속성 $70
        STD    sub4_tile                ; 8A50 fd3040   표시의 타일과 속성
        INC    sign_shown0              ; 8A53 7c304d   다시 띄우지 않는다
loc_8A56
        LBRA   loc_8B89                 ; 8A56 160130   빈 자리 그림
loc_8A59
        JSR    item_slot_skip           ; FIX items
        NOP                             ; FIX items
        NOP                             ; FIX items
        NOP                             ; FIX items
items_draw4_2
        LDU    #vram_item4_2            ; 8A5F ce3dea   방 4, 자리 2
        LDA    item_stock2              ; 8A62 b62b0f   남은 개수
        BNE    loc_8A93                 ; 8A65 262c     남아 있으면 개수에 맞는 그림으로
        LDA    empty_sign_timer         ; 8A67 b628e7   표시 시간이 끝났나
        CMPA   #$80                     ; 8A6A 8180     $80번 세었으면
        BNE    loc_8A71                 ; 8A6C 2603
        CLR    sub4_on                  ; 8A6E 7f3038   표시를 지운다
loc_8A71
        LDA    sign_shown2              ; 8A71 b6304e   이미 띄웠나
        BNE    loc_8A90                 ; 8A74 261a
        CLR    empty_sign_timer         ; 8A76 7f28e7   표시 시간 시작
        LDB    #$01                     ; 8A79 c601     표시 스프라이트 켜기
        STB    sub4_on                  ; 8A7B f73038
        LDD    #$8060                   ; 8A7E cc8060   자리 2 위의 X $80, Y $60
        STA    sub4_x                   ; 8A81 b7303c
        STB    sub4_y                   ; 8A84 f7303e
        LDD    #$8D70                   ; 8A87 cc8d70   타일 $8D, 속성 $70
        STD    sub4_tile                ; 8A8A fd3040   표시의 타일과 속성
        INC    sign_shown2              ; 8A8D 7c304e   다시 띄우지 않는다
loc_8A90
        LBRA   loc_8B89                 ; 8A90 1600f6   빈 자리 그림
loc_8A93
        JSR    item_slot_skip           ; FIX items
        NOP                             ; FIX items
        NOP                             ; FIX items
        NOP                             ; FIX items
items_draw4_1
        LDU    #vram_item4_1            ; 8A99 ce3eec   방 4, 자리 1
        LDA    item_stock1              ; 8A9C b62b0e   남은 개수
        BNE    loc_8ACD                 ; 8A9F 262c     남아 있으면 개수에 맞는 그림으로
        LDA    empty_sign_timer         ; 8AA1 b628e7   표시 시간이 끝났나
        CMPA   #$80                     ; 8AA4 8180     $80번 세었으면
        BNE    loc_8AAB                 ; 8AA6 2603
        CLR    sub4_on                  ; 8AA8 7f3038   표시를 지운다
loc_8AAB
        LDA    sign_shown1              ; 8AAB b6304f   이미 띄웠나
        BNE    loc_8ACA                 ; 8AAE 261a
        CLR    empty_sign_timer         ; 8AB0 7f28e7   표시 시간 시작
        LDB    #$01                     ; 8AB3 c601     표시 스프라이트 켜기
        STB    sub4_on                  ; 8AB5 f73038
        LDD    #$C770                   ; 8AB8 ccc770   자리 1 위의 X $C7, Y $70
        STA    sub4_x                   ; 8ABB b7303c
        STB    sub4_y                   ; 8ABE f7303e
        LDD    #$8D70                   ; 8AC1 cc8d70   타일 $8D, 속성 $70
        STD    sub4_tile                ; 8AC4 fd3040   표시의 타일과 속성
        INC    sign_shown1              ; 8AC7 7c304f   다시 띄우지 않는다
loc_8ACA
        LBRA   loc_8B89                 ; 8ACA 1600bc   빈 자리 그림
loc_8ACD
        CMPA   #$01                     ; 8ACD 8101     하나 남았나
        LBEQ   loc_8B80                 ; 8ACF 102700ad
        RTS                             ; 8AD3 39       두 개 이상이면 그대로 둔다
items_draw_room5
        LDU    #vram_item5_0            ; 8AD4 ce3ce9   방 5, 자리 0
        LDA    item_stock0              ; 8AD7 b62b0d   남은 개수
        BNE    loc_8B0B                 ; 8ADA 262f     남아 있으면 개수에 맞는 그림으로
        LDA    empty_sign_timer         ; 8ADC b628e7   표시 시간이 끝났나
        CMPA   #$80                     ; 8ADF 8180     $80번 세었으면
        BNE    loc_8AE6                 ; 8AE1 2603
        CLR    sub4_on                  ; 8AE3 7f3038   표시를 지운다
loc_8AE6
        LDA    sign_shown0              ; 8AE6 b6304d   이미 띄웠나
        BNE    loc_8B08                 ; 8AE9 261d
        CLR    empty_sign_timer         ; 8AEB 7f28e7   표시 시간 시작
        LDB    #$01                     ; 8AEE c601     표시 스프라이트 켜기
        STB    sub4_on                  ; 8AF0 f73038
        LDD    #$4060                   ; 8AF3 cc4060   자리 0 위의 X $40, Y $60
        STA    sub4_x                   ; 8AF6 b7303c
        STB    sub4_y                   ; 8AF9 f7303e
        LDD    #$8D70                   ; 8AFC cc8d70   타일 $8D, 속성 $70
        STD    sub4_tile                ; 8AFF fd3040   표시의 타일과 속성
        INC    sign_shown0              ; 8B02 7c304d   다시 띄우지 않는다
        STD    sub4_tile                ; 8B05 fd3040   바로 위와 같은 값을 또 쓴다 (불필요한 중복)
loc_8B08
        LBRA   loc_8B9E                 ; 8B08 160093   빈 자리 그림
loc_8B0B
        JSR    item_slot_skip           ; FIX items
        NOP                             ; FIX items
        NOP                             ; FIX items
        NOP                             ; FIX items
items_draw5_2
        LDU    #vram_item5_2            ; 8B11 ce3eb0   방 5, 자리 2
        LDA    item_stock2              ; 8B14 b62b0f   남은 개수
        BNE    loc_8B44                 ; 8B17 262b     남아 있으면 개수에 맞는 그림으로
        LDA    empty_sign_timer         ; 8B19 b628e7   표시 시간이 끝났나
        CMPA   #$80                     ; 8B1C 8180     $80번 세었으면
        BNE    loc_8B23                 ; 8B1E 2603
        CLR    sub4_on                  ; 8B20 7f3038   표시를 지운다
loc_8B23
        LDA    sign_shown2              ; 8B23 b6304e   이미 띄웠나
        BNE    loc_8B42                 ; 8B26 261a
        CLR    empty_sign_timer         ; 8B28 7f28e7   표시 시간 시작
        LDB    #$01                     ; 8B2B c601     표시 스프라이트 켜기
        STB    sub4_on                  ; 8B2D f73038
        LDD    #$B098                   ; 8B30 ccb098   자리 2 위의 X $B0, Y $98
        STA    sub4_x                   ; 8B33 b7303c
        STB    sub4_y                   ; 8B36 f7303e
        LDD    #$8D70                   ; 8B39 cc8d70   타일 $8D, 속성 $70
        STD    sub4_tile                ; 8B3C fd3040   표시의 타일과 속성
        INC    sign_shown2              ; 8B3F 7c304e   다시 띄우지 않는다
loc_8B42
        BRA    loc_8B9E                 ; 8B42 205a     빈 자리 그림
loc_8B44
        JSR    item_slot_skip           ; FIX items
        NOP                             ; FIX items
items_draw5_1
        LDU    #vram_item5_1            ; 8B48 ce3ee9   방 5, 자리 1
        LDA    item_stock1              ; 8B4B b62b0e   남은 개수
        BNE    loc_8B7B                 ; 8B4E 262b     남아 있으면 개수에 맞는 그림으로
        LDA    empty_sign_timer         ; 8B50 b628e7   표시 시간이 끝났나
        CMPA   #$80                     ; 8B53 8180     $80번 세었으면
        BNE    loc_8B5A                 ; 8B55 2603
        CLR    sub4_on                  ; 8B57 7f3038   표시를 지운다
loc_8B5A
        LDA    sign_shown1              ; 8B5A b6304f   이미 띄웠나
        BNE    loc_8B79                 ; 8B5D 261a
        CLR    empty_sign_timer         ; 8B5F 7f28e7   표시 시간 시작
        LDB    #$01                     ; 8B62 c601     표시 스프라이트 켜기
        STB    sub4_on                  ; 8B64 f73038
        LDD    #$C060                   ; 8B67 ccc060   자리 1 위의 X $C0, Y $60
        STA    sub4_x                   ; 8B6A b7303c
        STB    sub4_y                   ; 8B6D f7303e
        LDD    #$8D70                   ; 8B70 cc8d70   타일 $8D, 속성 $70
        STD    sub4_tile                ; 8B73 fd3040   표시의 타일과 속성
        INC    sign_shown1              ; 8B76 7c304f   다시 띄우지 않는다
loc_8B79
        BRA    loc_8B9E                 ; 8B79 2023     빈 자리 그림
loc_8B7B
        CMPA   #$01                     ; 8B7B 8101     하나 남았나
        BEQ    loc_8B95                 ; 8B7D 2716
        RTS                             ; 8B7F 39       두 개 이상이면 그대로 둔다
loc_8B80
        LDX    #item4_one_tiles         ; 8B80 8ed977   방 4, 하나 남은 그림의 타일
        LDY    #item4_one_attr          ; 8B83 108ed97f 그 색 속성
        BRA    items_draw_2x2           ; 8B87 201f
loc_8B89
        LDX    #item4_empty_tiles       ; 8B89 8ed97b   방 4, 빈 자리의 타일
        LDY    #item4_empty_attr        ; 8B8C 108ed983 그 색 속성
        INC    empty_sign_timer         ; 8B90 7c28e7   표시 시간 +1 (빈 자리마다 더한다)
        BRA    items_draw_2x2           ; 8B93 2013
loc_8B95
        LDX    #item5_one_tiles         ; 8B95 8ed987   방 5, 하나 남은 그림의 타일
        LDY    #item5_one_attr          ; 8B98 108ed98f 그 색 속성
        BRA    items_draw_2x2           ; 8B9C 200a
loc_8B9E
        LDX    #item5_empty_tiles       ; 8B9E 8ed98b   방 5, 빈 자리의 타일
        LDY    #item5_empty_attr        ; 8BA1 108ed993 그 색 속성
        INC    empty_sign_timer         ; 8BA5 7c28e7   표시 시간 +1
items_draw_2x2
        LDA    #$02                     ; 8BA8 8602     가로 2칸
        STA    <tmp_50                  ; 8BAA 9750
loc_8BAC
        LDA    #$02                     ; 8BAC 8602     세로 2칸
        STA    <tmp_52                  ; 8BAE 9752
loc_8BB0
        LDA    ,Y+                      ; 8BB0 a6a0     색 속성
        STA    >-$400,U                 ; 8BB2 a7c9fc00 색 RAM은 VRAM보다 $400 앞
        LDA    ,X+                      ; 8BB6 a680     타일 번호
        STA    ,U                       ; 8BB8 a7c4     타일은 VRAM에
        LEAU   <<1,U                    ; 8BBA 3341     한 칸 위
        DEC    <tmp_52                  ; 8BBC 0a52
        BNE    loc_8BB0                 ; 8BBE 26f0
        LEAU   <$1E,U                   ; 8BC0 33c81e   다음 세로줄의 아래 칸
        DEC    <tmp_50                  ; 8BC3 0a50
        BNE    loc_8BAC                 ; 8BC5 26e5
        LDA    <stage                   ; 8BC7 9671     방에 따라 돌아갈 곳이 다르다
        CMPA   #$05                     ; 8BC9 8105
        BEQ    loc_8BDE                 ; 8BCB 2711
        DEC    <tmp_51                  ; 8BCD 0a51     방 4: 자리 하나 끝
        LDA    <tmp_51                  ; 8BCF 9651
        BEQ    loc_8BDD                 ; 8BD1 270a     세 자리를 모두 그렸다
        CMPA   #$02                     ; 8BD3 8102     2 남음: 자리 2로
        LBEQ   items_draw4_2            ; 8BD5 1027fe86
        LBCS   items_draw4_1            ; 8BD9 1025febc 1 남음: 자리 1로
loc_8BDD
        RTS                             ; 8BDD 39
loc_8BDE
        DEC    <tmp_51                  ; 8BDE 0a51     방 5: 자리 하나 끝
        LDA    <tmp_51                  ; 8BE0 9651
        BEQ    loc_8BEE                 ; 8BE2 270a     세 자리를 모두 그렸다
        CMPA   #$02                     ; 8BE4 8102     2 남음: 자리 2로
        LBEQ   items_draw5_2            ; 8BE6 1027ff27
        LBCS   items_draw5_1            ; 8BEA 1025ff5a 1 남음: 자리 1로
loc_8BEE
        RTS                             ; 8BEE 39

* ---- items_blink: 물건이 남은 자리를 8프레임마다 색을 바꿔 점멸시킨다
* 집을 수 있는 자리임을 알리는 효과로 보인다. 타일은 그대로 두고 색 RAM만 고친다.
items_blink
        LDA    #$03                     ; 8BEF 8603     자리 세 곳
        STA    <tmp_50                  ; 8BF1 9750
        LDA    <stage                   ; 8BF3 9671     방 4와 5에만 있다
        CMPA   #$04                     ; 8BF5 8104
        BEQ    loc_8BFE                 ; 8BF7 2705
        CMPA   #$05                     ; 8BF9 8105     방 5
        BEQ    loc_8C1B                 ; 8BFB 271e
        RTS                             ; 8BFD 39
loc_8BFE
        LDU    #vram_item4_0            ; 8BFE ce3cec   방 4, 자리 0
        LDA    item_stock0              ; 8C01 b62b0d   남은 물건이 있으면 점멸
        BNE    loc_8C38                 ; 8C04 2632
        DEC    <tmp_50                  ; 8C06 0a50     빈 자리는 건너뛴다
loc_8C08
        LDU    #vram_item4_2            ; 8C08 ce3dea   방 4, 자리 2
        LDA    item_stock2              ; 8C0B b62b0f   남은 물건이 있으면 점멸
        BNE    loc_8C38                 ; 8C0E 2628
        DEC    <tmp_50                  ; 8C10 0a50     빈 자리는 건너뛴다
loc_8C12
        LDU    #vram_item4_1            ; 8C12 ce3eec   방 4, 자리 1
        LDA    item_stock1              ; 8C15 b62b0e   남은 물건이 있으면 점멸
        BNE    loc_8C38                 ; 8C18 261e
        RTS                             ; 8C1A 39
loc_8C1B
        LDU    #vram_item5_0            ; 8C1B ce3ce9   방 5, 자리 0
        LDA    item_stock0              ; 8C1E b62b0d   남은 물건이 있으면 점멸
        BNE    loc_8C4A                 ; 8C21 2627
        DEC    <tmp_50                  ; 8C23 0a50     빈 자리는 건너뛴다
loc_8C25
        LDU    #vram_item5_2            ; 8C25 ce3eb0   방 5, 자리 2
        LDA    item_stock2              ; 8C28 b62b0f   남은 물건이 있으면 점멸
        BNE    loc_8C4A                 ; 8C2B 261d
        DEC    <tmp_50                  ; 8C2D 0a50     빈 자리는 건너뛴다
loc_8C2F
        LDU    #vram_item5_1            ; 8C2F ce3ee9   방 5, 자리 1
        LDA    item_stock1              ; 8C32 b62b0e   남은 물건이 있으면 점멸
        BNE    loc_8C4A                 ; 8C35 2613
        RTS                             ; 8C37 39
loc_8C38
        CMPA   #$01                     ; 8C38 8101     0이 아닐 때만 오므로 이 비교는 늘 통과한다
        BCS    loc_8C4A                 ; 8C3A 250e
        LDX    #item4_blink_a           ; 8C3C 8ed997   방 4의 기본 색
        LDA    <frame_lo                ; 8C3F 9622     8프레임마다 번갈아
        ANDA   #$08                     ; 8C41 8408
        BEQ    loc_8C56                 ; 8C43 2711
        LDX    #item4_blink_b           ; 8C45 8ed99b   방 4의 밝힌 색
        BRA    loc_8C56                 ; 8C48 200c
loc_8C4A
        LDX    #item5_blink_a           ; 8C4A 8ed99f   방 5의 기본 색
        LDA    <frame_lo                ; 8C4D 9622     8프레임마다 번갈아
        ANDA   #$08                     ; 8C4F 8408
        BEQ    loc_8C56                 ; 8C51 2703
        LDX    #item5_blink_b           ; 8C53 8ed9a3   방 5의 밝힌 색
loc_8C56
        LDA    #$02                     ; 8C56 8602     가로 2칸
        STA    <tmp_51                  ; 8C58 9751
loc_8C5A
        LDA    #$02                     ; 8C5A 8602     세로 2칸
        STA    <tmp_52                  ; 8C5C 9752
loc_8C5E
        LDA    ,X+                      ; 8C5E a680     색 속성만 바꾼다
        STA    >-$400,U                 ; 8C60 a7c9fc00 색 RAM에만 쓴다
        LEAU   <<1,U                    ; 8C64 3341     한 칸 위
        DEC    <tmp_52                  ; 8C66 0a52
        BNE    loc_8C5E                 ; 8C68 26f4
        LEAU   <$1E,U                   ; 8C6A 33c81e   다음 세로줄
        DEC    <tmp_51                  ; 8C6D 0a51
        BNE    loc_8C5A                 ; 8C6F 26e9
        DEC    <tmp_50                  ; 8C71 0a50     자리 하나 끝
        LDA    <tmp_50                  ; 8C73 9650
        BEQ    loc_8C8C                 ; 8C75 2715     세 자리를 모두 처리했다
        LDB    <stage                   ; 8C77 d671     방에 따라 다음 자리의 주소가 다르다
        CMPB   #$04                     ; 8C79 c104
        BNE    loc_8C86                 ; 8C7B 2609
        CMPA   #$02                     ; 8C7D 8102
        LBEQ   loc_8C08                 ; 8C7F 1027ff85 2 남음: 자리 2로
        LBRA   loc_8C12                 ; 8C83 16ff8c   1 남음: 자리 1로
loc_8C86
        CMPA   #$02                     ; 8C86 8102     방 5도 같은 순서
        BEQ    loc_8C25                 ; 8C88 279b
        BRA    loc_8C2F                 ; 8C8A 20a3
loc_8C8C
        RTS                             ; 8C8C 39
