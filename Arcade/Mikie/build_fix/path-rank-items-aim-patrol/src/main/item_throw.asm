* item_throw.asm - $872A 부터

* ---- items_update: 방 4와 5에서 매 프레임 던질 물건을 처리한다
* 물건 자리 그림, 점멸, 줍기/던지기 입력, 그리고 obj2-obj4(손에 든 것과 날아가는 것)의 이동을 차례로 한다.
items_update
        JSR    items_draw               ; 872A bd8a1d   개수에 맞춰 물건 자리를 다시 그린다
        JSR    items_blink              ; 872D bd8bf8   남은 물건이 있는 자리를 점멸시킨다
        BSR    item_input               ; 8730 8d3d     버튼을 보고 줍거나 던진다
        LDX    #obj2_ix                 ; 8732 8e2c80   물건 객체 3개: obj2, obj3, obj4
        LDA    #$03                     ; 8735 8603     객체 3개
        STA    <tmp_52                  ; 8737 9752
loc_8739
        BSR    item_step                ; 8739 8d08     물건 하나 진행
        LEAX   <$38,X                   ; 873B 308838   다음 객체
        DEC    <tmp_52                  ; 873E 0a52
        BNE    loc_8739                 ; 8740 26f7
loc_8742
        RTS                             ; 8742 39

* ---- item_step: 물건 객체 하나를 한 프레임 진행
* +$13이 0이 아니면 날아가는 중, +$15가 0이 아니면 손에 들린 상태다.
item_step
        LDA    <<-$10,X                 ; 8743 a610     쓰지 않는 객체
        BEQ    loc_8742                 ; 8745 27fb
        LDA    <<3,X                    ; 8747 a603     던져진 물건인가
        BNE    loc_8750                 ; 8749 2605
        LDA    <<5,X                    ; 874B a605     손에 들린 물건인가
        BNE    item_follow_hand         ; 874D 2609     손에 들려 있으면 주인공을 따라간다
        RTS                             ; 874F 39       둘 다 아니면 그대로
loc_8750
        LDU    #item_fly_tbl            ; 8750 cedab1   날아가는 물건의 단계별 처리
        LDA    <<-$0E,X                 ; 8753 a612     단계 0 비행, 1 부딪힌 뒤 대기, 2 없애기
        LSLA                            ; 8755 48
        JMP    [A,U]                    ; 8756 6ed6
item_follow_hand
        LDB    #$08                     ; 8758 c608     몸 중심에서 8픽셀 옆
        LDA    obj0_dir                 ; 875A b62c0d   주인공 방향
        BITA   #$02                     ; 875D 8502     비트 1: 왼쪽(2)과 위(3)
        BEQ    loc_8762                 ; 875F 2701
        NEGB                            ; 8761 50       그때는 왼쪽 옆에 둔다
loc_8762
        ADDB   obj0_x                   ; 8762 fb2c04   주인공 위치를 따라다닌다
        STB    <<-$0C,X                 ; 8765 e714     물건의 X
        LDA    obj0_y                   ; 8767 b62c06   높이는 발에서 10픽셀 위
        ADDA   #$0A                     ; 876A 8b0a
        STA    <<-$0A,X                 ; 876C a716     물건의 Y
        RTS                             ; 876E 39

* ---- item_input: 버튼 1을 보고 물건을 줍거나, 들고 있으면 던지기 처리로 간다
item_input
        LDA    obj0_flags               ; 876F b62c12   이미 물건을 들고 있나 (비트 6)
        BITA   #$40                     ; 8772 8540
        LBNE   loc_87F7                 ; 8774 1026007f 들고 있으면 던지기 쪽으로
        LDA    <pad_old                 ; 8778 963a     이번 프레임에 새로 눌린 버튼만
        COMA                            ; 877A 43
        ANDA   <pad                     ; 877B 9439
        BITA   #$10                     ; 877D 8510     버튼 1
        BEQ    loc_87B2                 ; 877F 2731
        BSR    item_in_reach            ; 8781 8d38     가까이에 물건 자리가 있나
        BCC    loc_87B2                 ; 8783 242d     없으면 끝
        LDX    #obj2_ix                 ; 8785 8e2c80   빈 물건 객체를 찾는다
        LDA    #$03                     ; 8788 8603     객체 3개까지
        STA    <tmp_53                  ; 878A 9753
loc_878C
        LDA    <<-$10,X                 ; 878C a610     사용 중이면 다음 객체
        BNE    loc_87B3                 ; 878E 2623
        LDA    <<3,Y                    ; 8790 a623     그 자리의 번호
        DEC    A,U                      ; 8792 6ac6     남은 개수를 하나 줄인다
        LDB    <<2,Y                    ; 8794 e622     물건 종류
        STB    <<-3,X                   ; 8796 e71d     종류를 객체에 기록 (아래 4비트는 충돌음 선택에 쓴다)
        LDA    #$01                     ; 8798 8601
        STA    <<5,X                    ; 879A a705     손에 들린 상태로
        STA    <<-$10,X                 ; 879C a710     객체 사용 시작
        LSRB                            ; 879E 54       종류의 위 4비트가 그림 번호
        LSRB                            ; 879F 54
        LSRB                            ; 87A0 54
        LSRB                            ; 87A1 54
        LSLB                            ; 87A2 58       타일과 속성 두 바이트씩
        LDU    #item_gfx                ; 87A3 cedab7   물건 그림표
        LDD    B,U                      ; 87A6 ecc5
        STD    <<-8,X                   ; 87A8 ed18     타일과 속성
        LDA    obj0_flags               ; 87AA b62c12   주인공에게 '들고 있음' 표시
        ORA    #$40                     ; 87AD 8a40
        STA    obj0_flags               ; 87AF b72c12   이제 물건을 든 상태
loc_87B2
        RTS                             ; 87B2 39
loc_87B3
        LEAX   <$38,X                   ; 87B3 308838   다음 객체
        DEC    <tmp_53                  ; 87B6 0a53
        BNE    loc_878C                 ; 87B8 26d2
        RTS                             ; 87BA 39       빈 객체가 없으면 못 줍는다

* ---- item_in_reach: 물건이 남은 자리가 손 닿는 곳에 있는지 찾는다
* 결과: 캐리 = 있음, Y = 자리 항목(4바이트), U = 남은 개수 배열.
item_in_reach
        LDA    obj0_state               ; 87BB b62c01   던지는 자세 중에는 줍지 못한다
        CMPA   #$07                     ; 87BE 8107     동작 7 = 던지기 자세
        BEQ    loc_87F5                 ; 87C0 2733
        LDY    #item_spots              ; 87C2 108edac1 방별 물건 자리 목록
        LDA    <stage                   ; 87C6 9671
        LSLA                            ; 87C8 48
        LDY    A,Y                      ; 87C9 10aea6
        LDU    #item_stock0             ; 87CC ce2b0d   자리별 남은 개수
loc_87CF
        LDA    <<3,Y                    ; 87CF a623     이 자리의 번호
        LDA    A,U                      ; 87D1 a6c6
        BEQ    loc_87ED                 ; 87D3 2718     다 떨어진 자리는 건너뛴다
        LDA    obj0_x2                  ; 87D5 b62c2c   가로 거리
        SUBA   ,Y                       ; 87D8 a0a4
        ADDA   #$10                     ; 87DA 8b10     좌우 16픽셀 안이면 통과
        CMPA   #$20                     ; 87DC 8120
        BHI    loc_87ED                 ; 87DE 220d     멀면 다음 자리
        LDA    obj0_y                   ; 87E0 b62c06   세로 거리
        SUBA   <<1,Y                    ; 87E3 a021
        ADDA   #$10                     ; 87E5 8b10     위아래 16픽셀 안이면 통과
        CMPA   #$20                     ; 87E7 8120
        BHI    loc_87ED                 ; 87E9 2202     멀면 다음 자리
        COMA                            ; 87EB 43       캐리 = 찾았다
        RTS                             ; 87EC 39
loc_87ED
        LEAY   <<4,Y                    ; 87ED 3124     다음 자리 항목
        LDA    ,Y                       ; 87EF a6a4
        CMPA   #$FF                     ; 87F1 81ff     $FF = 목록 끝
        BNE    loc_87CF                 ; 87F3 26da     목록이 끝날 때까지
loc_87F5
        CLRA                            ; 87F5 4f       캐리 없음 = 닿는 자리가 없다
        RTS                             ; 87F6 39
loc_87F7
        LDB    #$03                     ; 87F7 c603     물건 객체 3개 중에서
        LDX    #obj2_ix                 ; 87F9 8e2c80
loc_87FC
        LDA    <<-$10,X                 ; 87FC a610     사용 중이고
        BEQ    loc_8804                 ; 87FE 2704
        LDA    <<5,X                    ; 8800 a605     손에 들린 것을 찾는다
        BNE    loc_880B                 ; 8802 2607
loc_8804
        LEAX   <$38,X                   ; 8804 308838   다음 객체
        DECB                            ; 8807 5a
        BNE    loc_87FC                 ; 8808 26f2
        RTS                             ; 880A 39
loc_880B
        LDU    #throw_step_tbl          ; 880B cedae7   던지기 단계별 처리
        LDA    <<-$0E,X                 ; 880E a612     단계 0 버튼 대기, 1 조준 요청, 2 조준 계산이 끝나면 발사
        LSLA                            ; 8810 48
        JMP    [A,U]                    ; 8811 6ed6

* ---- throw_wait_button: 던지기 단계 0. 버튼 1을 누르면 던지는 자세를 잡는다
throw_wait_button
        LDA    obj0_state               ; 8813 b62c01   박치기(동작 4) 중에는 던질 수 없다
        CMPA   #$04                     ; 8816 8104
        BEQ    loc_8849                 ; 8818 272f
        LDA    <pad_old                 ; 881A 963a     새로 눌린 버튼만
        COMA                            ; 881C 43
        ANDA   <pad                     ; 881D 9439
        BITA   #$10                     ; 881F 8510     버튼 1
        BEQ    loc_8849                 ; 8821 2726
        LDU    #throw_pose_tiles        ; 8823 cedaed   방향별 던지는 자세 타일
        LDA    obj0_dir                 ; 8826 b62c0d   주인공 방향
        ANDA   #$03                     ; 8829 8403
        LSLA                            ; 882B 48
        LDD    A,U                      ; 882C ecc6     첫째, 둘째 스프라이트 타일
        STA    obj0_tile                ; 882E b72c08   몸 아래쪽 스프라이트
        STB    obj0_tile2               ; 8831 f72c30   몸 위쪽 스프라이트
        LDA    obj0_state               ; 8834 b62c01   지금 동작을 기억해 두고
        LDB    #$15                     ; 8837 c615     자세 유지 시간 21프레임
        STD    rank_ptr                 ; 8839 fd31f3   $31F3 = 되돌아갈 동작, $31F4 = 시간
        LDA    #$07                     ; 883C 8607     동작 7 = 던지기 자세
        STA    obj0_state               ; 883E b72c01
        LDA    <pad                     ; 8841 9639     이 프레임의 버튼 2 입력은 버린다
        ANDA   #$DF                     ; 8843 84df
        STA    <pad                     ; 8845 9739
        INC    <<-$0E,X                 ; 8847 6c12     조준 단계로
loc_8849
        RTS                             ; 8849 39

* ---- throw_aim: 던지기 단계 1. 가장 가까운 상대 쪽으로 던질 속도를 계산하도록 요청한다
* 나눗셈이 오래 걸려서 메인 루프의 작업 $10에 맡기고, $3100과 task_busy로 겹치지 않게 한다.
throw_aim
        LDA    aim_lock                 ; 884A b63100   다른 물체가 속도 계산을 쓰는 중이면 기다린다
        BNE    loc_886A                 ; 884D 261b
        LDU    #obj0_on2                ; 884F ce2c28   던지는 쪽 = 주인공
        PSHS   X                        ; 8852 3410     물건 객체 포인터 보존
        BSR    aim_nearest              ; 8854 8d15     Y = 목표 객체
        PULS   X                        ; 8856 3510
        JSR    aim_setup                ; 8858 bdb275   두 점과 거리를 계산 칸에 넣는다
        LDA    #$03                     ; 885B 8603     계산이 끝날 때까지 0이 아님
        STA    <task_busy               ; 885D 976a     작업이 끝나면 메인 루프가 0으로 만든다
        STA    aim_lock                 ; 885F b73100   속도 계산 칸 사용 중
        LDD    #$1000                   ; 8862 cc1000   작업 $10 = 방향별 속도 계산
        JSR    post_task                ; 8865 bd665c   메인 루프에 계산을 맡긴다
        INC    <<-$0E,X                 ; 8868 6c12     계산 결과를 기다리는 단계로
loc_886A
        RTS                             ; 886A 39

* ---- aim_nearest: 던질 목표를 고른다. Y = 목표 객체+$28
aim_nearest
        BSR    aim_collect              ; 886B 8d09     후보와 거리를 모은다
        LDA    <tmp_52                  ; 886D 9652     후보가 있으면 가장 가까운 것을 찾는다
        BNE    loc_88CE                 ; 886F 265d
        LDY    #obj13_on2               ; 8871 108e2f00 후보가 없으면 obj13 쪽으로 던진다
        RTS                             ; 8875 39

* ---- aim_collect: 쫓아오는 상대 obj1, obj13, obj10, obj9까지의 거리를 모은다
* 상태(+1)가 $0A인 상대는 뺀다($0A는 넘어져 있는 상태로 보인다). 사용 중 여부(+0)는 검사하지 않는다.
aim_collect
        CLR    <tmp_52                  ; 8876 0f52     후보 수
        LDX    #aim_dist                ; 8878 8e2b10   거리 배열
        LDY    #obj1_on2                ; 887B 108e2c60 후보 1: obj1
        LDA    <-$27,Y                  ; 887F a6a8d9   그 객체의 상태(+1)
        CMPA   #$0A                     ; 8882 810a     $0A면 제외
        BEQ    loc_8888                 ; 8884 2702
        BSR    aim_add                  ; 8886 8d28     거리 기록
loc_8888
        LDY    #obj13_on2               ; 8888 108e2f00 후보 2: obj13
        LDA    <-$27,Y                  ; 888C a6a8d9   상태 확인
        CMPA   #$0A                     ; 888F 810a     넘어져 있으면 제외
        BEQ    loc_8895                 ; 8891 2702
        BSR    aim_add                  ; 8893 8d1b     거리 기록
loc_8895
        LDY    #obj10_on2               ; 8895 108e2e58 후보 3: obj10
        LDA    <-$27,Y                  ; 8899 a6a8d9   상태 확인
        CMPA   #$0A                     ; 889C 810a     넘어져 있으면 제외
        BEQ    loc_88A2                 ; 889E 2702
        BSR    aim_add                  ; 88A0 8d0e     거리 기록
loc_88A2
        LDY    #obj9_on2                ; 88A2 108e2e20 후보 4: obj9
        LDA    <-$27,Y                  ; 88A6 a6a8d9   상태 확인
        CMPA   #$0A                     ; 88A9 810a     넘어져 있으면 제외
        BEQ    loc_88AF                 ; 88AB 2702
        BSR    aim_add                  ; 88AD 8d01     거리 기록
loc_88AF
        RTS                             ; 88AF 39

* ---- aim_add: U(주인공)와 Y(상대) 사이의 거리를 후보 목록에 덧붙인다
* 거리 = 가로 차이 + 세로 차이. X는 aim_dist의 다음 칸으로 나아간다.
aim_add
        JMP    aim_add_check            ; FIX aim
aim_add_go
        SUBB   <<4,Y                    ; 88B3 e024
        BCC    loc_88B8                 ; 88B5 2401
        NEGB                            ; 88B7 50       절댓값
loc_88B8
        STD    <tmp_50                  ; 88B8 dd50     가로 거리 보관
        LDB    <<6,U                    ; 88BA e646     세로 차이
        SUBB   <<6,Y                    ; 88BC e026
        BCC    loc_88C1                 ; 88BE 2401
        NEGB                            ; 88C0 50       절댓값
loc_88C1
        ADDD   <tmp_50                  ; 88C1 d350     두 차이를 더한다
        STD    ,X++                     ; 88C3 ed81     aim_dist에 기록
        STD    <$12,X                   ; 88C5 ed8812   aim_work에도 같은 값 (정렬용 사본)
        STY    <<8,X                    ; 88C8 10af08   aim_obj에 상대의 주소
        INC    <tmp_52                  ; 88CB 0c52     후보 수 +1
        RTS                             ; 88CD 39
loc_88CE
        LDX    #aim_work                ; 88CE 8e2b24   사본에서 가장 작은 거리를 끝으로 밀어 낸다
loc_88D1
        DEC    <tmp_52                  ; 88D1 0a52     비교할 이웃이 남았나
        BEQ    loc_88E8                 ; 88D3 2713     다 비교했다
        LDD    ,X++                     ; 88D5 ec81     앞쪽 거리
        CMPD   ,X                       ; 88D7 10a384   뒤쪽이 작거나 같으면 그대로
        BCC    loc_88D1                 ; 88DA 24f5
        STD    <tmp_50                  ; 88DC dd50     앞쪽이 작으면 둘을 바꿔 작은 값을 뒤로
        LDD    ,X                       ; 88DE ec84
        STD    <<-2,X                   ; 88E0 ed1e
        LDD    <tmp_50                  ; 88E2 dc50     바꾼 나머지 값
        STD    ,X                       ; 88E4 ed84
        BRA    loc_88D1                 ; 88E6 20e9
loc_88E8
        CLR    <tmp_50                  ; 88E8 0f50     원래 배열에서의 위치
        LDD    ,X                       ; 88EA ec84     찾은 최소 거리
        LDX    #aim_dist                ; 88EC 8e2b10   같은 거리가 몇 번째 후보인지 찾는다
loc_88EF
        CMPD   ,X++                     ; 88EF 10a381   같은 값인가
        BEQ    loc_88F8                 ; 88F2 2704
        INC    <tmp_50                  ; 88F4 0c50     다음 후보
        BRA    loc_88EF                 ; 88F6 20f7
loc_88F8
        LDX    #aim_obj                 ; 88F8 8e2b1a   후보의 객체 주소 목록
        LDA    <tmp_50                  ; 88FB 9650
        LSLA                            ; 88FD 48       16비트 항목
        LDY    A,X                      ; 88FE 10ae86   Y = 가장 가까운 상대
        RTS                             ; 8901 39

* ---- throw_launch: 던지기 단계 2. 속도 계산이 끝나면 물건을 손에서 놓는다
throw_launch
        LDA    <task_busy               ; 8902 966a     계산이 아직 안 끝났으면 기다린다
        BNE    loc_8928                 ; 8904 2622
        CLR    aim_lock                 ; 8906 7f3100   속도 계산 칸을 돌려준다
        INC    <<-$10,X                 ; 8909 6c10     사용 표시를 2로 (날아가는 중)
        LDA    obj0_x2                  ; 890B b62c2c   출발점은 주인공의 위쪽 스프라이트 위치
        STA    <<-$0C,X                 ; 890E a714
        LDA    obj0_y2                  ; 8910 b62c2e   출발 높이
        STA    <<-$0A,X                 ; 8913 a716
        JSR    snd_throw                ; 8915 bdbd00   던지는 소리 (명령 6)
        LDA    #$01                     ; 8918 8601     이제 날아가는 물건
        STA    <<3,X                    ; 891A a703
        LDA    obj0_flags               ; 891C b62c12   '들고 있음' 표시를 지운다
        ANDA   #$BF                     ; 891F 84bf     비트 6만 지운다
        STA    obj0_flags               ; 8921 b72c12
        CLR    <<-$0E,X                 ; 8924 6f12     비행 단계 0부터
        CLR    <<5,X                    ; 8926 6f05     손에 들린 상태 해제
loc_8928
        RTS                             ; 8928 39

* ---- state_knocked: 주인공 동작 6 = 밀려 넘어졌다가 일어나기
* +$16이 넘어뜨린 상대의 객체 주소, $31F0이 방향이다. 상대 옆으로 옮겨 놓고 $14프레임 뒤 자세를 바꾸며 $40프레임이 되면 다시 걷는다.
state_knocked
        LDA    fall_timer               ; 8929 b631f1   시작한 뒤 지난 프레임
        BNE    loc_8998                 ; 892C 266a
        INC    fall_timer               ; 892E 7c31f1   첫 프레임에만 아래 준비를 한다
        LDU    <<6,X                    ; 8931 ee06     넘어뜨린 상대
        LDA    <<4,U                    ; 8933 a644     상대의 X좌표
        LDB    caught_side              ; 8935 f631f0   어느 쪽으로 밀렸나
        BEQ    loc_8947                 ; 8938 270d
        SUBA   #$15                     ; 893A 8015     상대 왼쪽 21픽셀 자리
        STA    <<-$0C,X                 ; 893C a714
        SUBA   #$04                     ; 893E 8004     두 번째 스프라이트는 4픽셀 더 왼쪽
        STA    <$1C,X                   ; 8940 a7881c
        LDB    #$00                     ; 8943 c600     왼쪽으로 넘어지는 그림
        BRA    loc_8952                 ; 8945 200b
loc_8947
        ADDA   #$15                     ; 8947 8b15     상대 오른쪽 21픽셀 자리
        STA    <<-$0C,X                 ; 8949 a714
        ADDA   #$04                     ; 894B 8b04     두 번째 스프라이트는 4픽셀 더 오른쪽
        STA    <$1C,X                   ; 894D a7881c
        LDB    #$01                     ; 8950 c601     오른쪽으로 넘어지는 그림
loc_8952
        LDU    #left_wall_x             ; 8952 ced9ff   높이별 벽 위치 표 (왼쪽 벽 기준)
        LDA    <<-$0A,X                 ; 8955 a616     Y좌표 8픽셀마다 한 칸
        LSRA                            ; 8957 44
        LSRA                            ; 8958 44
        LSRA                            ; 8959 44
        LDA    A,U                      ; 895A a6c6     이 높이에서 왼쪽 벽의 X
        CMPA   <<-$0C,X                 ; 895C a114     왼쪽 벽 안쪽이면 괜찮다
        BCS    loc_8969                 ; 895E 2509     왼쪽 벽을 넘지 않았다
        STA    <<-$0C,X                 ; 8960 a714     벽에 붙인다
        SUBA   #$04                     ; 8962 8004     두 번째 스프라이트도 함께
        STA    <$1C,X                   ; 8964 a7881c
        BRA    loc_8975                 ; 8967 200c
loc_8969
        NEGA                            ; 8969 40       부호를 바꾸면 좌우 대칭인 오른쪽 벽
        CMPA   <<-$0C,X                 ; 896A a114
        BHI    loc_8975                 ; 896C 2207     오른쪽 벽도 넘지 않았다
        STA    <<-$0C,X                 ; 896E a714     오른쪽 벽에 붙인다
        ADDA   #$04                     ; 8970 8b04     두 번째 스프라이트도 함께
        STA    <$1C,X                   ; 8972 a7881c
loc_8975
        LDA    <<-$0A,X                 ; 8975 a616     두 번째 스프라이트는
        ADDA   #$10                     ; 8977 8b10     16픽셀 위
        STA    <$1E,X                   ; 8979 a7881e
        LDU    #knocked_anims           ; 897C cedcab   넘어지는 그림 (0 왼쪽, 1 오른쪽, 2 쓰러짐)
        JSR    anim_set                 ; 897F bd6679
        RTS                             ; 8982 39
loc_8983
        LDB    #$02                     ; 8983 c602     $14프레임째: 쓰러진 그림으로 바꾼다
        LDA    <<-$0A,X                 ; 8985 a616     두 스프라이트를 다시 위아래로 맞춘다
        ADDA   #$10                     ; 8987 8b10
        STA    <$1E,X                   ; 8989 a7881e
        LDA    <<-$0C,X                 ; 898C a614     가로 위치도 같게
        STA    <$1C,X                   ; 898E a7881c
        LDU    #knocked_anims           ; 8991 cedcab   같은 그림표의 2번
        JSR    anim_set                 ; 8994 bd6679
        RTS                             ; 8997 39
loc_8998
        INC    fall_timer               ; 8998 7c31f1   시간 +1
        CMPA   #$14                     ; 899B 8114     20프레임까지는 넘어지는 중
        BCS    loc_89CA                 ; 899D 252b
        BEQ    loc_8983                 ; 899F 27e2     20프레임째에 그림 교체
        CMPA   #$40                     ; 89A1 8140     64프레임까지 누워 있는다
        BCS    loc_89CA                 ; 89A3 2525
        LDB    #$01                     ; 89A5 c601     일어난다: 아래를 보고
        STB    <<-3,X                   ; 89A7 e71d     방향 1 = 아래
        LDU    #anim_player             ; 89A9 cedd71   걷기 애니메이션으로
        JSR    anim_set                 ; 89AC bd6679
        JSR    set_dir_velocity         ; 89AF bd7de9   방향에 맞는 속도
        LDA    <<-$0C,X                 ; 89B2 a614     두 번째 스프라이트 위치 복구
        STA    <$1C,X                   ; 89B4 a7881c
        LDA    <<-$0A,X                 ; 89B7 a616
        ADDA   #$10                     ; 89B9 8b10     16픽셀 위
        STA    <$1E,X                   ; 89BB a7881e
        LDA    <obj11_joined            ; 89BE 9684     ? 용도 미확인 표시($2984)
        BEQ    loc_89C8                 ; 89C0 2706
        JSR    stub_8729                ; 89C2 bd8729   둘 다 빈 루틴이라 효과가 없다
        JSR    stub_8728                ; 89C5 bd8728
loc_89C8
        CLR    <<-$0F,X                 ; 89C8 6f11     동작 0 = 걷기로
loc_89CA
        JSR    anim_step                ; 89CA bd6680   넘어진 모습 진행
        RTS                             ; 89CD 39

* ---- player_caught_anim: 잡혀서 한 명을 잃을 때 쓰러지는 모습
* 잔기 상실 단계($69EE)가 매 프레임 부른다. 첫 호출에서 작은 객체를 모두 끄고 두 스프라이트를 옆으로 나란히 눕힌다.
player_caught_anim
        LDA    fall_timer               ; 89CE b631f1   첫 호출인가
        BNE    loc_8A16                 ; 89D1 2643     두 번째 호출부터는 애니메이션만
        LDA    #$0A                     ; 89D3 860a     작은 객체 10개
        STA    <tmp_50                  ; 89D5 9750
        LDY    #sub0_on                 ; 89D7 108e2fb8 sub0부터
        LDA    #$00                     ; 89DB 8600
loc_89DD
        STA    ,Y                       ; 89DD a7a4     객체 끄기
        LEAY   <$20,Y                   ; 89DF 31a820   다음 작은 객체
        DEC    <tmp_50                  ; 89E2 0a50
        BNE    loc_89DD                 ; 89E4 26f7
        INC    fall_timer               ; 89E6 7c31f1   준비 끝 표시
        LDU    <<6,X                    ; 89E9 ee06     기준 객체 ($69E3에서 주인공 자신으로 정한다)
        LDA    <<4,U                    ; 89EB a644     기준 X좌표
        LDB    caught_side              ; 89ED f631f0   어느 쪽으로 넘어지나 (obj1의 방향값)
        BEQ    loc_89FF                 ; 89F0 270d
        SUBA   #$02                     ; 89F2 8002     왼쪽으로 2픽셀
        STA    <<-$0C,X                 ; 89F4 a714
        SUBA   #$10                     ; 89F6 8010     머리 쪽은 16픽셀 더 왼쪽
        STA    <$1C,X                   ; 89F8 a7881c
        LDB    #$00                     ; 89FB c600     왼쪽으로 쓰러진 그림
        BRA    loc_8A0A                 ; 89FD 200b
loc_89FF
        ADDA   #$02                     ; 89FF 8b02     오른쪽으로 2픽셀
        STA    <<-$0C,X                 ; 8A01 a714
        ADDA   #$10                     ; 8A03 8b10     머리 쪽은 16픽셀 더 오른쪽
        STA    <$1C,X                   ; 8A05 a7881c
        LDB    #$01                     ; 8A08 c601     오른쪽으로 쓰러진 그림
loc_8A0A
        LDA    <<-$0A,X                 ; 8A0A a616     누웠으므로 두 스프라이트의 높이가 같다
        STA    <$1E,X                   ; 8A0C a7881e
        LDU    #anim_player_caught      ; 8A0F cedd7f   쓰러진 모습의 애니메이션 표
        JSR    anim_set                 ; 8A12 bd6679
        RTS                             ; 8A15 39
loc_8A16
        INC    fall_timer               ; 8A16 7c31f1   지난 프레임 +1
        JSR    anim_step                ; 8A19 bd6680   쓰러진 모습 진행
        RTS                             ; 8A1C 39

* ---- items_draw: 방 4, 5의 물건 자리 세 곳을 남은 개수에 맞게 다시 그린다
* 1개 남으면 하나짜리 그림, 0개면 빈 그림으로 바꾼다(2-3개는 방을 그릴 때의 그림 그대로).
* 다 떨어진 순간 그 자리 위에 표시 스프라이트(sub4)를 한 번 띄우고, empty_sign_timer가 $80이 되면 지운다.
* ? 원작 버그: 2-3개 남은 자리에서는 tmp_51을 줄이지 않아 뒤의 자리를 한 번 부를 때 두세 번 처리한다. 그 자리가 비었으면 표시 시간도 그만큼 빨리 간다.
items_draw
        LDA    #$03                     ; 8A1D 8603     처리할 자리 수
        STA    <tmp_51                  ; 8A1F 9751
        LDA    <stage                   ; 8A21 9671     방 4와 5에만 물건이 있다
        CMPA   #$04                     ; 8A23 8104
        BEQ    items_draw_room4         ; 8A25 2707     방 4
        CMPA   #$05                     ; 8A27 8105
        LBEQ   items_draw_room5         ; 8A29 102700b0 방 5는 자리 배치가 다르다
        RTS                             ; 8A2D 39
items_draw_room4
        LDU    #vram_item4_0            ; 8A2E ce3cec   방 4, 자리 0
        LDA    item_stock0              ; 8A31 b62b0d   남은 개수
        BNE    loc_8A62                 ; 8A34 262c     남아 있으면 개수에 맞는 그림으로
        LDA    empty_sign_timer         ; 8A36 b628e7   표시가 뜬 지 128번째인가
        CMPA   #$80                     ; 8A39 8180     $80번 세었으면
        BNE    loc_8A40                 ; 8A3B 2603
        CLR    sub4_on                  ; 8A3D 7f3038   표시를 지운다
loc_8A40
        LDA    sign_shown0              ; 8A40 b6304d   이 자리의 표시를 이미 띄웠나
        BNE    loc_8A5F                 ; 8A43 261a
        CLR    empty_sign_timer         ; 8A45 7f28e7   표시 시간 시작
        LDB    #$01                     ; 8A48 c601     표시 스프라이트 켜기
        STB    sub4_on                  ; 8A4A f73038
        LDD    #$3870                   ; 8A4D cc3870   자리 0 위의 X $38, Y $70
        STA    sub4_x                   ; 8A50 b7303c
        STB    sub4_y                   ; 8A53 f7303e
        LDD    #$8D70                   ; 8A56 cc8d70   타일 $8D, 속성 $70
        STD    sub4_tile                ; 8A59 fd3040   표시의 타일과 속성
        INC    sign_shown0              ; 8A5C 7c304d   다시 띄우지 않는다
loc_8A5F
        LBRA   loc_8B92                 ; 8A5F 160130   빈 자리 그림
loc_8A62
        JSR    item_slot_skip           ; FIX items
        NOP                             ; FIX items
        NOP                             ; FIX items
        NOP                             ; FIX items
items_draw4_2
        LDU    #vram_item4_2            ; 8A68 ce3dea   방 4, 자리 2
        LDA    item_stock2              ; 8A6B b62b0f   남은 개수
        BNE    loc_8A9C                 ; 8A6E 262c     남아 있으면 개수에 맞는 그림으로
        LDA    empty_sign_timer         ; 8A70 b628e7   표시 시간이 끝났나
        CMPA   #$80                     ; 8A73 8180     $80번 세었으면
        BNE    loc_8A7A                 ; 8A75 2603
        CLR    sub4_on                  ; 8A77 7f3038   표시를 지운다
loc_8A7A
        LDA    sign_shown2              ; 8A7A b6304e   이미 띄웠나
        BNE    loc_8A99                 ; 8A7D 261a
        CLR    empty_sign_timer         ; 8A7F 7f28e7   표시 시간 시작
        LDB    #$01                     ; 8A82 c601     표시 스프라이트 켜기
        STB    sub4_on                  ; 8A84 f73038
        LDD    #$8060                   ; 8A87 cc8060   자리 2 위의 X $80, Y $60
        STA    sub4_x                   ; 8A8A b7303c
        STB    sub4_y                   ; 8A8D f7303e
        LDD    #$8D70                   ; 8A90 cc8d70   타일 $8D, 속성 $70
        STD    sub4_tile                ; 8A93 fd3040   표시의 타일과 속성
        INC    sign_shown2              ; 8A96 7c304e   다시 띄우지 않는다
loc_8A99
        LBRA   loc_8B92                 ; 8A99 1600f6   빈 자리 그림
loc_8A9C
        JSR    item_slot_skip           ; FIX items
        NOP                             ; FIX items
        NOP                             ; FIX items
        NOP                             ; FIX items
items_draw4_1
        LDU    #vram_item4_1            ; 8AA2 ce3eec   방 4, 자리 1
        LDA    item_stock1              ; 8AA5 b62b0e   남은 개수
        BNE    loc_8AD6                 ; 8AA8 262c     남아 있으면 개수에 맞는 그림으로
        LDA    empty_sign_timer         ; 8AAA b628e7   표시 시간이 끝났나
        CMPA   #$80                     ; 8AAD 8180     $80번 세었으면
        BNE    loc_8AB4                 ; 8AAF 2603
        CLR    sub4_on                  ; 8AB1 7f3038   표시를 지운다
loc_8AB4
        LDA    sign_shown1              ; 8AB4 b6304f   이미 띄웠나
        BNE    loc_8AD3                 ; 8AB7 261a
        CLR    empty_sign_timer         ; 8AB9 7f28e7   표시 시간 시작
        LDB    #$01                     ; 8ABC c601     표시 스프라이트 켜기
        STB    sub4_on                  ; 8ABE f73038
        LDD    #$C770                   ; 8AC1 ccc770   자리 1 위의 X $C7, Y $70
        STA    sub4_x                   ; 8AC4 b7303c
        STB    sub4_y                   ; 8AC7 f7303e
        LDD    #$8D70                   ; 8ACA cc8d70   타일 $8D, 속성 $70
        STD    sub4_tile                ; 8ACD fd3040   표시의 타일과 속성
        INC    sign_shown1              ; 8AD0 7c304f   다시 띄우지 않는다
loc_8AD3
        LBRA   loc_8B92                 ; 8AD3 1600bc   빈 자리 그림
loc_8AD6
        CMPA   #$01                     ; 8AD6 8101     하나 남았나
        LBEQ   loc_8B89                 ; 8AD8 102700ad
        RTS                             ; 8ADC 39       두 개 이상이면 그대로 둔다
items_draw_room5
        LDU    #vram_item5_0            ; 8ADD ce3ce9   방 5, 자리 0
        LDA    item_stock0              ; 8AE0 b62b0d   남은 개수
        BNE    loc_8B14                 ; 8AE3 262f     남아 있으면 개수에 맞는 그림으로
        LDA    empty_sign_timer         ; 8AE5 b628e7   표시 시간이 끝났나
        CMPA   #$80                     ; 8AE8 8180     $80번 세었으면
        BNE    loc_8AEF                 ; 8AEA 2603
        CLR    sub4_on                  ; 8AEC 7f3038   표시를 지운다
loc_8AEF
        LDA    sign_shown0              ; 8AEF b6304d   이미 띄웠나
        BNE    loc_8B11                 ; 8AF2 261d
        CLR    empty_sign_timer         ; 8AF4 7f28e7   표시 시간 시작
        LDB    #$01                     ; 8AF7 c601     표시 스프라이트 켜기
        STB    sub4_on                  ; 8AF9 f73038
        LDD    #$4060                   ; 8AFC cc4060   자리 0 위의 X $40, Y $60
        STA    sub4_x                   ; 8AFF b7303c
        STB    sub4_y                   ; 8B02 f7303e
        LDD    #$8D70                   ; 8B05 cc8d70   타일 $8D, 속성 $70
        STD    sub4_tile                ; 8B08 fd3040   표시의 타일과 속성
        INC    sign_shown0              ; 8B0B 7c304d   다시 띄우지 않는다
        STD    sub4_tile                ; 8B0E fd3040   바로 위와 같은 값을 또 쓴다 (불필요한 중복)
loc_8B11
        LBRA   loc_8BA7                 ; 8B11 160093   빈 자리 그림
loc_8B14
        JSR    item_slot_skip           ; FIX items
        NOP                             ; FIX items
        NOP                             ; FIX items
        NOP                             ; FIX items
items_draw5_2
        LDU    #vram_item5_2            ; 8B1A ce3eb0   방 5, 자리 2
        LDA    item_stock2              ; 8B1D b62b0f   남은 개수
        BNE    loc_8B4D                 ; 8B20 262b     남아 있으면 개수에 맞는 그림으로
        LDA    empty_sign_timer         ; 8B22 b628e7   표시 시간이 끝났나
        CMPA   #$80                     ; 8B25 8180     $80번 세었으면
        BNE    loc_8B2C                 ; 8B27 2603
        CLR    sub4_on                  ; 8B29 7f3038   표시를 지운다
loc_8B2C
        LDA    sign_shown2              ; 8B2C b6304e   이미 띄웠나
        BNE    loc_8B4B                 ; 8B2F 261a
        CLR    empty_sign_timer         ; 8B31 7f28e7   표시 시간 시작
        LDB    #$01                     ; 8B34 c601     표시 스프라이트 켜기
        STB    sub4_on                  ; 8B36 f73038
        LDD    #$B098                   ; 8B39 ccb098   자리 2 위의 X $B0, Y $98
        STA    sub4_x                   ; 8B3C b7303c
        STB    sub4_y                   ; 8B3F f7303e
        LDD    #$8D70                   ; 8B42 cc8d70   타일 $8D, 속성 $70
        STD    sub4_tile                ; 8B45 fd3040   표시의 타일과 속성
        INC    sign_shown2              ; 8B48 7c304e   다시 띄우지 않는다
loc_8B4B
        BRA    loc_8BA7                 ; 8B4B 205a     빈 자리 그림
loc_8B4D
        JSR    item_slot_skip           ; FIX items
        NOP                             ; FIX items
items_draw5_1
        LDU    #vram_item5_1            ; 8B51 ce3ee9   방 5, 자리 1
        LDA    item_stock1              ; 8B54 b62b0e   남은 개수
        BNE    loc_8B84                 ; 8B57 262b     남아 있으면 개수에 맞는 그림으로
        LDA    empty_sign_timer         ; 8B59 b628e7   표시 시간이 끝났나
        CMPA   #$80                     ; 8B5C 8180     $80번 세었으면
        BNE    loc_8B63                 ; 8B5E 2603
        CLR    sub4_on                  ; 8B60 7f3038   표시를 지운다
loc_8B63
        LDA    sign_shown1              ; 8B63 b6304f   이미 띄웠나
        BNE    loc_8B82                 ; 8B66 261a
        CLR    empty_sign_timer         ; 8B68 7f28e7   표시 시간 시작
        LDB    #$01                     ; 8B6B c601     표시 스프라이트 켜기
        STB    sub4_on                  ; 8B6D f73038
        LDD    #$C060                   ; 8B70 ccc060   자리 1 위의 X $C0, Y $60
        STA    sub4_x                   ; 8B73 b7303c
        STB    sub4_y                   ; 8B76 f7303e
        LDD    #$8D70                   ; 8B79 cc8d70   타일 $8D, 속성 $70
        STD    sub4_tile                ; 8B7C fd3040   표시의 타일과 속성
        INC    sign_shown1              ; 8B7F 7c304f   다시 띄우지 않는다
loc_8B82
        BRA    loc_8BA7                 ; 8B82 2023     빈 자리 그림
loc_8B84
        CMPA   #$01                     ; 8B84 8101     하나 남았나
        BEQ    loc_8B9E                 ; 8B86 2716
        RTS                             ; 8B88 39       두 개 이상이면 그대로 둔다
loc_8B89
        LDX    #item4_one_tiles         ; 8B89 8edaf5   방 4, 하나 남은 그림의 타일
        LDY    #item4_one_attr          ; 8B8C 108edafd 그 색 속성
        BRA    items_draw_2x2           ; 8B90 201f
loc_8B92
        LDX    #item4_empty_tiles       ; 8B92 8edaf9   방 4, 빈 자리의 타일
        LDY    #item4_empty_attr        ; 8B95 108edb01 그 색 속성
        INC    empty_sign_timer         ; 8B99 7c28e7   표시 시간 +1 (빈 자리마다 더한다)
        BRA    items_draw_2x2           ; 8B9C 2013
loc_8B9E
        LDX    #item5_one_tiles         ; 8B9E 8edb05   방 5, 하나 남은 그림의 타일
        LDY    #item5_one_attr          ; 8BA1 108edb0d 그 색 속성
        BRA    items_draw_2x2           ; 8BA5 200a
loc_8BA7
        LDX    #item5_empty_tiles       ; 8BA7 8edb09   방 5, 빈 자리의 타일
        LDY    #item5_empty_attr        ; 8BAA 108edb11 그 색 속성
        INC    empty_sign_timer         ; 8BAE 7c28e7   표시 시간 +1
items_draw_2x2
        LDA    #$02                     ; 8BB1 8602     가로 2칸
        STA    <tmp_50                  ; 8BB3 9750
loc_8BB5
        LDA    #$02                     ; 8BB5 8602     세로 2칸
        STA    <tmp_52                  ; 8BB7 9752
loc_8BB9
        LDA    ,Y+                      ; 8BB9 a6a0     색 속성
        STA    >-$400,U                 ; 8BBB a7c9fc00 색 RAM은 VRAM보다 $400 앞
        LDA    ,X+                      ; 8BBF a680     타일 번호
        STA    ,U                       ; 8BC1 a7c4     타일은 VRAM에
        LEAU   <<1,U                    ; 8BC3 3341     한 칸 위
        DEC    <tmp_52                  ; 8BC5 0a52
        BNE    loc_8BB9                 ; 8BC7 26f0
        LEAU   <$1E,U                   ; 8BC9 33c81e   다음 세로줄의 아래 칸
        DEC    <tmp_50                  ; 8BCC 0a50
        BNE    loc_8BB5                 ; 8BCE 26e5
        LDA    <stage                   ; 8BD0 9671     방에 따라 돌아갈 곳이 다르다
        CMPA   #$05                     ; 8BD2 8105
        BEQ    loc_8BE7                 ; 8BD4 2711
        DEC    <tmp_51                  ; 8BD6 0a51     방 4: 자리 하나 끝
        LDA    <tmp_51                  ; 8BD8 9651
        BEQ    loc_8BE6                 ; 8BDA 270a     세 자리를 모두 그렸다
        CMPA   #$02                     ; 8BDC 8102     2 남음: 자리 2로
        LBEQ   items_draw4_2            ; 8BDE 1027fe86
        LBCS   items_draw4_1            ; 8BE2 1025febc 1 남음: 자리 1로
loc_8BE6
        RTS                             ; 8BE6 39
loc_8BE7
        DEC    <tmp_51                  ; 8BE7 0a51     방 5: 자리 하나 끝
        LDA    <tmp_51                  ; 8BE9 9651
        BEQ    loc_8BF7                 ; 8BEB 270a     세 자리를 모두 그렸다
        CMPA   #$02                     ; 8BED 8102     2 남음: 자리 2로
        LBEQ   items_draw5_2            ; 8BEF 1027ff27
        LBCS   items_draw5_1            ; 8BF3 1025ff5a 1 남음: 자리 1로
loc_8BF7
        RTS                             ; 8BF7 39

* ---- items_blink: 물건이 남은 자리를 8프레임마다 색을 바꿔 점멸시킨다
* 집을 수 있는 자리임을 알리는 효과로 보인다. 타일은 그대로 두고 색 RAM만 고친다.
items_blink
        LDA    #$03                     ; 8BF8 8603     자리 세 곳
        STA    <tmp_50                  ; 8BFA 9750
        LDA    <stage                   ; 8BFC 9671     방 4와 5에만 있다
        CMPA   #$04                     ; 8BFE 8104
        BEQ    loc_8C07                 ; 8C00 2705
        CMPA   #$05                     ; 8C02 8105     방 5
        BEQ    loc_8C24                 ; 8C04 271e
        RTS                             ; 8C06 39
loc_8C07
        LDU    #vram_item4_0            ; 8C07 ce3cec   방 4, 자리 0
        LDA    item_stock0              ; 8C0A b62b0d   남은 물건이 있으면 점멸
        BNE    loc_8C41                 ; 8C0D 2632
        DEC    <tmp_50                  ; 8C0F 0a50     빈 자리는 건너뛴다
loc_8C11
        LDU    #vram_item4_2            ; 8C11 ce3dea   방 4, 자리 2
        LDA    item_stock2              ; 8C14 b62b0f   남은 물건이 있으면 점멸
        BNE    loc_8C41                 ; 8C17 2628
        DEC    <tmp_50                  ; 8C19 0a50     빈 자리는 건너뛴다
loc_8C1B
        LDU    #vram_item4_1            ; 8C1B ce3eec   방 4, 자리 1
        LDA    item_stock1              ; 8C1E b62b0e   남은 물건이 있으면 점멸
        BNE    loc_8C41                 ; 8C21 261e
        RTS                             ; 8C23 39
loc_8C24
        LDU    #vram_item5_0            ; 8C24 ce3ce9   방 5, 자리 0
        LDA    item_stock0              ; 8C27 b62b0d   남은 물건이 있으면 점멸
        BNE    loc_8C53                 ; 8C2A 2627
        DEC    <tmp_50                  ; 8C2C 0a50     빈 자리는 건너뛴다
loc_8C2E
        LDU    #vram_item5_2            ; 8C2E ce3eb0   방 5, 자리 2
        LDA    item_stock2              ; 8C31 b62b0f   남은 물건이 있으면 점멸
        BNE    loc_8C53                 ; 8C34 261d
        DEC    <tmp_50                  ; 8C36 0a50     빈 자리는 건너뛴다
loc_8C38
        LDU    #vram_item5_1            ; 8C38 ce3ee9   방 5, 자리 1
        LDA    item_stock1              ; 8C3B b62b0e   남은 물건이 있으면 점멸
        BNE    loc_8C53                 ; 8C3E 2613
        RTS                             ; 8C40 39
loc_8C41
        CMPA   #$01                     ; 8C41 8101     0이 아닐 때만 오므로 이 비교는 늘 통과한다
        BCS    loc_8C53                 ; 8C43 250e
        LDX    #item4_blink_a           ; 8C45 8edb15   방 4의 기본 색
        LDA    <frame_lo                ; 8C48 9622     8프레임마다 번갈아
        ANDA   #$08                     ; 8C4A 8408
        BEQ    loc_8C5F                 ; 8C4C 2711
        LDX    #item4_blink_b           ; 8C4E 8edb19   방 4의 밝힌 색
        BRA    loc_8C5F                 ; 8C51 200c
loc_8C53
        LDX    #item5_blink_a           ; 8C53 8edb1d   방 5의 기본 색
        LDA    <frame_lo                ; 8C56 9622     8프레임마다 번갈아
        ANDA   #$08                     ; 8C58 8408
        BEQ    loc_8C5F                 ; 8C5A 2703
        LDX    #item5_blink_b           ; 8C5C 8edb21   방 5의 밝힌 색
loc_8C5F
        LDA    #$02                     ; 8C5F 8602     가로 2칸
        STA    <tmp_51                  ; 8C61 9751
loc_8C63
        LDA    #$02                     ; 8C63 8602     세로 2칸
        STA    <tmp_52                  ; 8C65 9752
loc_8C67
        LDA    ,X+                      ; 8C67 a680     색 속성만 바꾼다
        STA    >-$400,U                 ; 8C69 a7c9fc00 색 RAM에만 쓴다
        LEAU   <<1,U                    ; 8C6D 3341     한 칸 위
        DEC    <tmp_52                  ; 8C6F 0a52
        BNE    loc_8C67                 ; 8C71 26f4
        LEAU   <$1E,U                   ; 8C73 33c81e   다음 세로줄
        DEC    <tmp_51                  ; 8C76 0a51
        BNE    loc_8C63                 ; 8C78 26e9
        DEC    <tmp_50                  ; 8C7A 0a50     자리 하나 끝
        LDA    <tmp_50                  ; 8C7C 9650
        BEQ    loc_8C95                 ; 8C7E 2715     세 자리를 모두 처리했다
        LDB    <stage                   ; 8C80 d671     방에 따라 다음 자리의 주소가 다르다
        CMPB   #$04                     ; 8C82 c104
        BNE    loc_8C8F                 ; 8C84 2609
        CMPA   #$02                     ; 8C86 8102
        LBEQ   loc_8C11                 ; 8C88 1027ff85 2 남음: 자리 2로
        LBRA   loc_8C1B                 ; 8C8C 16ff8c   1 남음: 자리 1로
loc_8C8F
        CMPA   #$02                     ; 8C8F 8102     방 5도 같은 순서
        BEQ    loc_8C2E                 ; 8C91 279b
        BRA    loc_8C38                 ; 8C93 20a3
loc_8C95
        RTS                             ; 8C95 39
