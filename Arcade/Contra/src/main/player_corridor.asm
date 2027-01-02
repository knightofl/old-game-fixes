* player_corridor - 시작 주소 $9626
* 기지(통로) 스테이지에서 뒷모습으로 움직이는 플레이어.

* 통로 스테이지(유형 5): 플레이어는 뒤에서 본 모습; 왼쪽/오른쪽은 바닥을 따라가고, 위는 벽이 없어졌을 때 다음 방으로 간다.
player_corridor
        LDA    room_time_up             ; 9626 b63b1e
        LBNE   player_kill              ; 9629 1026ffef  시간 끝: 죽는다
        LDA    room_move_timer          ; 962D b65b07
        LBEQ   corridor_normal          ; 9630 1027008e  지금은 방 전환 없음
        CMPA   #$01                     ; 9634 8101
        LBEQ   corridor_arrive          ; 9636 1027006d  전환의 마지막 프레임
        LDB    <<-$0F,X                 ; 963A e611
        CMPB   #$01                     ; 963C c101  공중: 점프하는 동안에도 방 전환은 계속된다
        BNE    loc_964F                 ; 963E 260f
        LDA    room_exit_dir            ; 9640 b65b05
        CMPA   #$06                     ; 9643 8106  앞으로: 속도 유지
        LBEQ   corridor_gravity         ; 9645 102704df
        LDA    room_exit_dir            ; 9649 b65b05  아니면 출구 방향으로 이동
        JMP    loc_9B15                 ; 964C 7e9b15
loc_964F
        LDA    room_move_timer          ; 964F b65b07
        CMPA   #$18                     ; 9652 8118
        BEQ    loc_965D                 ; 9654 2707  전환의 첫 프레임
        LDA    <$23,X                   ; 9656 a68823
        BNE    loc_965D                 ; 9659 2602  점프에서 온 경우도
        BRA    loc_9685                 ; 965B 2028
loc_965D
        CLR    <<-$0F,X                 ; 965D 6f11
        CLR    <$1E,X                   ; 965F 6f881e
        LDA    room_exit_dir            ; 9662 b65b05
        TFR    A,B                      ; 9665 1f89
        ASRB                            ; 9667 57
        ASRB                            ; 9668 57
        LBCC   loc_97DA                 ; 9669 1024016d  방향 0 또는 4: 옆으로 걷는다
        STA    <<-3,X                   ; 966D a71d
        LDU    #corridor_body_walk_away ; 966F ce64e8  멀어지며 걷기, 몸통
        JSR    script_set_body          ; 9672 bdbe1e
        LDU    #corridor_legs_walk_away ; 9675 ce6502  멀어지며 걷기, 다리
        JSR    script_set_upper         ; 9678 bdbe0b
        LDD    #$FF60                   ; 967B ccff60  프레임당 5/8픽셀씩 그림 위쪽으로
        STD    ,X                       ; 967E ed84
        CLR    <<-2,X                   ; 9680 6f1e
        CLR    <<-1,X                   ; 9682 6f1f
        RTS                             ; 9684 39
loc_9685
        LDD    <<-$0C,X                 ; 9685 ec14  좌우
        ADDD   <<-2,X                   ; 9687 e31e
        STD    <<-$0C,X                 ; 9689 ed14
        LDD    <<-$0A,X                 ; 968B ec16  높이
        ADDD   ,X                       ; 968D e384
        STD    <<-$0A,X                 ; 968F ed16
        LDA    room_exit_dir            ; 9691 b65b05
        ANDA   #$0F                     ; 9694 840f
        CMPA   #$06                     ; 9696 8106
        LBNE   obj_animate              ; 9698 1026279d  옆 출구: 쏘지 않음
        LDA    <cur_input               ; 969C 9638
        ANDA   #$10                     ; 969E 8410
        LBNE   corridor_shoot           ; 96A0 1026024d  걸으며 쏘기
        JMP    obj_animate              ; 96A4 7ebe39

* 방 전환의 끝: 플레이어를 새 방의 바닥에, $30-$B0 안에 놓는다.
corridor_arrive
        INC    <$1E,X                   ; 96A7 6c881e
        LDA    #$B0                     ; 96AA 86b0  방의 왼쪽 경계
        CMPA   <<-$0C,X                 ; 96AC a114
        BLS    loc_96B8                 ; 96AE 2308  너무 왼쪽
        LDA    #$30                     ; 96B0 8630  방의 오른쪽 경계
        CMPA   <<-$0C,X                 ; 96B2 a114
        BHI    loc_96B8                 ; 96B4 2202  너무 오른쪽
        BRA    loc_96BA                 ; 96B6 2002
loc_96B8
        STA    <<-$0C,X                 ; 96B8 a714
loc_96BA
        LDD    #$C800                   ; 96BA ccc800  바닥 높이 $C8
        STD    <<-$0A,X                 ; 96BD ed16
        JMP    obj_animate              ; 96BF 7ebe39
corridor_normal
        LDU    #corridor_state_table    ; 96C2 ce96ca
        LDA    <<-$0F,X                 ; 96C5 a611
        LSLA                            ; 96C7 48
        JMP    [A,U]                    ; 96C8 6ed6

* 인덱스: 상태 0-3.
corridor_state_table
        FDB    corridor_st_stand        ; 96CA
        FDB    corridor_st_air          ; 96CC
        FDB    corridor_st_lying        ; 96CE
        FDB    corridor_st_shock        ; 96D0

* 상태 3: 닫힌 벽에 감전, $60 프레임.
corridor_st_shock
        LDA    <$1E,X                   ; 96D2 a6881e
        LBEQ   corridor_stop            ; 96D5 1027005c  시간 지남
        LDA    <fight_lock              ; 96D9 96e3
        BNE    loc_96E5                 ; 96DB 2608  벽이 아직 작동 중
        CLR    <<-$0F,X                 ; 96DD 6f11
        CLR    <$1E,X                   ; 96DF 6f881e
        JMP    corridor_st_stand        ; 96E2 7e9753  벽이 없어짐: 바로 풀려난다
loc_96E5
        DEC    <$1E,X                   ; 96E5 6a881e
        LDB    #$10                     ; 96E8 c610  소리: 감전
        JSR    sound_request            ; 96EA bd89a3
        INC    <<-$0C,X                 ; 96ED 6c14  한 픽셀씩 떨린다
        LDA    <frame_count             ; 96EF 9618
        ASRA                            ; 96F1 47
        BCS    loc_96F8                 ; 96F2 2504
        DEC    <<-$0C,X                 ; 96F4 6a14  홀수 프레임만
        DEC    <<-$0C,X                 ; 96F6 6a14
loc_96F8
        JMP    obj_animate              ; 96F8 7ebe39

* 상태 2: 엎드림.
corridor_st_lying
        LDA    <$1E,X                   ; 96FB a6881e
        BEQ    loc_9713                 ; 96FE 2713
        DEC    <$1E,X                   ; 9700 6a881e
        LBNE   loc_9828                 ; 9703 10260121  자세 고정됨
corridor_lie_down
        LDA    #$02                     ; 9707 8602
        STA    <<-$0F,X                 ; 9709 a711
        STA    <<-3,X                   ; 970B a71d
        JSR    corridor_anim_body       ; 970D bd98e3
        JMP    loc_9828                 ; 9710 7e9828
loc_9713
        LDA    <cur_input               ; 9713 9638
        BITA   #$07                     ; 9715 8507
        BNE    loc_9730                 ; 9717 2617  왼쪽, 오른쪽 또는 위: 일어선다
        BITA   #$08                     ; 9719 8508
        LBEQ   corridor_stop_fire       ; 971B 10270029  아래를 놓음: 선다
        LDA    <cur_input               ; 971F 9638
        BITA   #$20                     ; 9721 8520
        LBNE   corridor_jump            ; 9723 10260186  점프
        ANDA   #$10                     ; 9727 8410
        LBNE   corridor_shoot           ; 9729 102601c4  쏘기
        JMP    loc_9828                 ; 972D 7e9828
loc_9730
        CLR    <<-$0F,X                 ; 9730 6f11
        JMP    loc_976D                 ; 9732 7e976d

* 멈춰 서서 위(먼 벽)를 본다.
corridor_stop
        LDA    #$06                     ; 9735 8606
        STA    <<-3,X                   ; 9737 a71d
        CLR    <<-$0F,X                 ; 9739 6f11
        LDU    #player_stand_back       ; 973B ce6600  뒤에서 본 그림
        JSR    script_set_body          ; 973E bdbe1e
        CLRA                            ; 9741 4f  속도 없음
        CLRB                            ; 9742 5f
        STD    <<-2,X                   ; 9743 ed1e
        STD    ,X                       ; 9745 ed84
        RTS                             ; 9747 39

corridor_stop_fire
        BSR    corridor_stop            ; 9748 8deb
loc_974A
        LDA    <cur_input               ; 974A 9638
        ANDA   #$10                     ; 974C 8410
        LBNE   corridor_shoot           ; 974E 1026019f  버튼 1: 쏘기
        RTS                             ; 9752 39

* 상태 0: 서기 또는 달리기.
corridor_st_stand
        LDA    <$1E,X                   ; 9753 a6881e
        BEQ    loc_9761                 ; 9756 2709
        DEC    <$1E,X                   ; 9758 6a881e
        LBNE   loc_9828                 ; 975B 102600c9  자세 고정됨
        BRA    loc_976D                 ; 975F 200c
loc_9761
        LDD    <cur_input               ; 9761 dc38
        BITA   #$2F                     ; 9763 852f
        BNE    loc_976D                 ; 9765 2606  방향 또는 점프
        ANDB   #$2F                     ; 9767 c42f
        BEQ    loc_974A                 ; 9769 27df  지금도 전에도 없음: 쏘기만
        BRA    corridor_stop_fire       ; 976B 20db
loc_976D
        LDA    <cur_input               ; 976D 9638
        BITA   #$20                     ; 976F 8520
        LBNE   corridor_jump            ; 9771 10260138  버튼 2: 점프
        ANDA   #$0F                     ; 9775 840f
        LBEQ   corridor_stop_fire       ; 9777 1027ffcd
        LDU    #corridor_dir_table      ; 977B ce9800
        LDA    A,U                      ; 977E a6c6
        CMPA   #$FF                     ; 9780 81ff
        LBEQ   corridor_stop_fire       ; 9782 1027ffc2
        CMPA   #$02                     ; 9786 8102
        LBEQ   corridor_lie_down        ; 9788 1027ff7b  아래: 엎드린다
        CMPA   #$06                     ; 978C 8106
        BNE    corridor_side            ; 978E 2640  왼쪽 또는 오른쪽

* 위: 다음 방으로 걷거나, 벽에 닿는다.
corridor_up
        LDB    <cur_input_prev          ; 9790 d639
        ANDB   #$0F                     ; 9792 c40f
        BEQ    loc_97A6                 ; 9794 2710  새로 누름
        LDB    room_move_timer          ; 9796 f65b07
        BEQ    loc_97A6                 ; 9799 270b  방 전환 없음
        LDA    <cur_input               ; 979B 9638  실행되는 일 없음: 방 타이머가 돌면 $9626 은 이쪽으로 오지 않는다
        ANDA   #$10                     ; 979D 8410
        LBNE   corridor_shoot           ; 979F 1026014e
        JMP    obj_animate              ; 97A3 7ebe39
loc_97A6
        CMPA   <<-3,X                   ; 97A6 a11d  이미 그렇다
        BEQ    loc_97AC                 ; 97A8 2702
        STA    <<-3,X                   ; 97AA a71d
loc_97AC
        LDA    <fight_lock              ; 97AC 96e3
        BNE    loc_97BB                 ; 97AE 260b  벽이 닫힘: 감전
        LDA    p1_state                 ; 97B0 b61201
        ORA    p2_state                 ; 97B3 ba12c1
        BMI    loc_97CF                 ; 97B6 2b17  한 플레이어가 죽는 중: 기다린다
        JMP    corridor_exit            ; 97B8 7e986f  방 전환을 요청
loc_97BB
        LDA    #$03                     ; 97BB 8603
        STA    <<-$0F,X                 ; 97BD a711  상태 3
        LDA    #$60                     ; 97BF 8660  96프레임
        STA    <$1E,X                   ; 97C1 a7881e
        LDB    #$10                     ; 97C4 c610  소리: 감전
        JSR    sound_request            ; 97C6 bd89a3
        LDU    #player_shock            ; 97C9 ce664e  감전 애니메이션
        JSR    script_set_body          ; 97CC bdbe1e
loc_97CF
        RTS                             ; 97CF 39
corridor_side
        LDB    <cur_input_prev          ; 97D0 d639
        ANDB   #$0F                     ; 97D2 c40f
        BEQ    loc_97DA                 ; 97D4 2704
        CMPA   <<-3,X                   ; 97D6 a11d
        BEQ    loc_97E5                 ; 97D8 270b  그대로
loc_97DA
        STA    <<-3,X                   ; 97DA a71d
        JSR    corridor_anim_body       ; 97DC bd98e3  몸통, 달리기
        LDU    #player_legs_run         ; 97DF ce6024  다리, 달리기
        JSR    script_set_upper         ; 97E2 bdbe0b
loc_97E5
        LDU    #corridor_run_speed      ; 97E5 ce9810
        LDA    <<-3,X                   ; 97E8 a61d
        BMI    loc_97EE                 ; 97EA 2b02  왼쪽을 봄: 첫 워드
        LEAU   <<2,U                    ; 97EC 3342
loc_97EE
        LDD    ,U                       ; 97EE ecc4
        STD    <<-2,X                   ; 97F0 ed1e
        CLRA                            ; 97F2 4f
        CLRB                            ; 97F3 5f
        STD    ,X                       ; 97F4 ed84  상하 속도 없음
        LDA    <cur_input               ; 97F6 9638
        ANDA   #$10                     ; 97F8 8410
        LBNE   corridor_shoot           ; 97FA 102600f3
        BRA    corridor_move            ; 97FE 202b

* $8E3B 와 같지만 대각선은 왼쪽($80)과 오른쪽($04)으로 친다.
corridor_dir_table
        FCB    $FF,$80,$04,$FF,$06,$80,$04,$06 ; 9800
        FCB    $02,$80,$04,$02,$FF,$80,$04,$FF ; 9808

* 좌우 속도 왼쪽 / 오른쪽, 프레임당 1.5픽셀.
corridor_run_speed
        FDB    $0180,$FE80              ; 9810

* 버튼 1을 눌렀지만 쏘지 못한 경우의 계속.
corridor_no_shot
        LDA    <<-$0F,X                 ; 9814 a611
        CMPA   #$01                     ; 9816 8101
        LBEQ   corridor_move            ; 9818 1027000f  공중: 이동
        CMPA   #$02                     ; 981C 8102
        BEQ    loc_9828                 ; 981E 2708  엎드림
        LDA    <cur_input               ; 9820 9638
        ANDA   #$0F                     ; 9822 840f
        LBNE   corridor_move            ; 9824 10260003  방향을 누르고 있음: 이동
loc_9828
        JMP    obj_animate              ; 9828 7ebe39

* 방 안에서 이동한다; 옆 경계에 닿으면 옆방을 요청한다.
corridor_move
        LDA    room_move_timer          ; 982B b65b07
        BNE    loc_9828                 ; 982E 26f8  방 전환: 이동은 $9685 에서 한다
loc_9830
        LDD    <<-2,X                   ; 9830 ec1e
        BEQ    loc_9838                 ; 9832 2704  좌우 속도 없음
        ADDD   <<-$0C,X                 ; 9834 e314
        BSR    corridor_move_side       ; 9836 8d0b
loc_9838
        LDD    ,X                       ; 9838 ec84
        BEQ    loc_9840                 ; 983A 2704  상하 속도 없음
        ADDD   <<-$0A,X                 ; 983C e316
        BSR    corridor_move_height     ; 983E 8d10
loc_9840
        JMP    obj_animate              ; 9840 7ebe39

corridor_move_side
        CMPA   #$2F                     ; 9843 812f
        BLS    loc_984E                 ; 9845 2307  오른쪽 경계
        CMPA   #$B1                     ; 9847 81b1
        BHI    loc_984E                 ; 9849 2203  왼쪽 경계
        STD    <<-$0C,X                 ; 984B ed14
        RTS                             ; 984D 39
loc_984E
        BRA    corridor_exit            ; 984E 201f  방을 나가려고 한다

corridor_move_height
        CMPA   #$C8                     ; 9850 81c8
        BHI    loc_9857                 ; 9852 2203  바닥 높이
        STD    <<-$0A,X                 ; 9854 ed16
        RTS                             ; 9856 39
loc_9857
        LDB    #$05                     ; 9857 c605  소리: 착지
        JSR    sound_request            ; 9859 bd89a3
        CLR    <<-$0F,X                 ; 985C 6f11
        CLR    <$23,X                   ; 985E 6f8823
        LDA    #$01                     ; 9861 8601
        STA    <$1E,X                   ; 9863 a7881e  한 프레임 고정
        LDD    #$C800                   ; 9866 ccc800  정확히 바닥 위
        STD    <<-$0A,X                 ; 9869 ed16
        JSR    corridor_stop_fire       ; 986B bd9748
        RTS                             ; 986E 39

* 플레이어가 보는 방향에 방이 있는지 묻고 출구를 저장한다. 입력: X. 방 전환은 b6:6114 에서 시작된다.
corridor_exit
        LDU    #heading_ptrs            ; 986F ce9895
        LDA    <maze_dir                ; 9872 96e1  방의 방향
        LSLA                            ; 9874 48
        LDU    A,U                      ; 9875 eec6
        LDA    <<-3,X                   ; 9877 a61d
        ANDA   #$06                     ; 9879 8406  방향 0, 2, 4, 6 -> 0-3
        LSRA                            ; 987B 44
        LDA    A,U                      ; 987C a6c6  맵 방향
        JSR    maze_dir_blocked         ; 987E bdc1f7  캐리 = 거기에 방 없음(맵 코드 3 미만)
        BCC    corridor_exit_ok         ; 9881 2409
        LDA    <<-3,X                   ; 9883 a61d
        CMPA   #$06                     ; 9885 8106
        LBEQ   corridor_stop_fire       ; 9887 1027febd  위: 멈춰 선다
        RTS                             ; 988B 39
corridor_exit_ok
        STA    room_exit_heading        ; 988C b75b08  다음 방의 방향
        LDA    <<-3,X                   ; 988F a61d
        STA    room_exit_dir            ; 9891 b75b05  플레이어가 이쪽으로 걷는다; 0이 아니면 전환이 시작된다
        RTS                             ; 9894 39

* 인덱스: 방의 방향 0-3 -> 4바이트 표.
heading_ptrs
        FDB    heading_turn_0           ; 9895
        FDB    heading_turn_1           ; 9897
        FDB    heading_turn_2           ; 9899
        FDB    heading_turn_3           ; 989B

* 플레이어가 방향 0을 볼 때 왼쪽, 아래, 오른쪽, 위의 맵 방향.
heading_turn_0
        FCB    $03,$01,$02,$00          ; 989D

* 방향 1 에 대해서도 같음.
heading_turn_1
        FCB    $02,$00,$03,$01          ; 98A1

* 방향 2 에 대해서도 같음.
heading_turn_2
        FCB    $00,$03,$01,$02          ; 98A5

* 방향 3 에 대해서도 같음.
heading_turn_3
        FCB    $01,$02,$00,$03          ; 98A9

* 점프: 프레임당 위로 3픽셀, 옆으로 1.5픽셀.
corridor_jump
        LDU    #corridor_jump_speed     ; 98AD ce98e9
        LDA    <cur_input               ; 98B0 9638
        ANDA   #$03                     ; 98B2 8403
        LSLA                            ; 98B4 48  왼쪽 / 오른쪽 비트 x 2
        LDD    A,U                      ; 98B5 ecc6
        STD    <<-2,X                   ; 98B7 ed1e
        LDD    #$FD00                   ; 98B9 ccfd00  위로 속도, -3.0
        STD    ,X                       ; 98BC ed84
        LDA    <cur_input               ; 98BE 9638
        ANDA   #$0F                     ; 98C0 840f
        BEQ    loc_98D9                 ; 98C2 2715  방향 없음
        LDU    #corridor_dir_table      ; 98C4 ce9800
        LDA    A,U                      ; 98C7 a6c6
        CMPA   #$FF                     ; 98C9 81ff
        BEQ    loc_98D9                 ; 98CB 270c
        CMPA   #$06                     ; 98CD 8106  위: 향한 쪽 비트를 유지
        BNE    loc_98D7                 ; 98CF 2606
        LDB    <<-3,X                   ; 98D1 e61d
        BPL    loc_98D7                 ; 98D3 2a02
        LDA    #$86                     ; 98D5 8686  왼쪽을 본 채로 위와 점프를 함께: 드묾, 플레이에서 관찰 안 됨
loc_98D7
        STA    <<-3,X                   ; 98D7 a71d
loc_98D9
        LDA    #$01                     ; 98D9 8601  상태 1
        STA    <<-$0F,X                 ; 98DB a711
        JSR    corridor_anim_body       ; 98DD bd98e3
        JMP    corridor_move            ; 98E0 7e982b

* bA:64C8 의 표에서 플레이어, 상태, 무기에 맞는 몸통 그림(뒤에서 본 모습).
corridor_anim_body
        LDU    #corridor_body_by_state  ; 98E3 ce64c8
        JMP    player_set_body          ; 98E6 7ebddd

* 좌우 속도; 인덱스 = 왼쪽 / 오른쪽 비트.
corridor_jump_speed
        FDB    $0000,$0180,$FE80,$0000  ; 98E9

* 통로 스테이지의 버튼 1. 한 번 누르면 한 발; 기관총만 4프레임마다 반복한다.
corridor_shoot
        LDA    <cur_input_prev          ; 98F1 9639
        ANDA   #$10                     ; 98F3 8410
        BEQ    loc_9909                 ; 98F5 2712  새로 누름
        LDA    <<5,X                    ; 98F7 a605
        ANDA   #$1F                     ; 98F9 841f
        CMPA   #$04                     ; 98FB 8104  기관총
        LBNE   corridor_no_shot         ; 98FD 1026ff13
        LDA    <frame_count             ; 9901 9618
        ANDA   #$03                     ; 9903 8403
        LBNE   corridor_no_shot         ; 9905 1026ff0b  4프레임마다
loc_9909
        LDY    #corridor_shot_ptrs      ; 9909 108e992f
        LDA    <<-$0D,X                 ; 990D a613
        LSLA                            ; 990F 48  플레이어 번호 x 2
        LDY    A,Y                      ; 9910 10aea6
        LDA    <<5,X                    ; 9913 a605  무기
        BITA   #$02                     ; 9915 8502
        LBNE   corridor_shoot_laser     ; 9917 1026009b  레이저 또는 스프레드
        CLR    <tmp54                   ; 991B 0f54
corridor_find_shot
        LDA    <<-$10,Y                 ; 991D a630
        BPL    loc_9933                 ; 991F 2a12  빈 기록
        LEAY   <$18,Y                   ; 9921 31a818
        INC    <tmp54                   ; 9924 0c54
        LDA    <tmp54                   ; 9926 9654
        CMPA   #$09                     ; 9928 8109  플레이어마다 탄 9개
        BNE    corridor_find_shot       ; 992A 26f1
        JMP    corridor_no_shot         ; 992C 7e9814  빈 것 없음

* 플레이어 0 / 1의 첫 탄 기록.
corridor_shot_ptrs
        FDB    p1_shots                 ; 992F
        FDB    p2_shots                 ; 9931
loc_9933
        LDA    <<5,X                    ; 9933 a605
        BITA   #$10                     ; 9935 8510
        BNE    corridor_shoot_fire      ; 9937 2639  파이어
        ANDA   #$04                     ; 9939 8404
        BNE    loc_994B                 ; 993B 260e  기관총
        PSHS   Y                        ; 993D 3420
        LDB    #$0E                     ; 993F c60e  소리: 소총
        JSR    sound_request            ; 9941 bd89a3
        PULS   Y                        ; 9944 3520
        LDU    #rifle_pictures          ; 9946 ce9966
        BRA    loc_9957                 ; 9949 200c
loc_994B
        PSHS   Y                        ; 994B 3420
        LDB    #$11                     ; 994D c611  소리: 기관총
        JSR    sound_request            ; 994F bd89a3
        PULS   Y                        ; 9952 3520
        LDU    #machine_gun_pictures    ; 9954 ce996c
loc_9957
        LDA    <<-$0F,X                 ; 9957 a611
        LSLA                            ; 9959 48  상태 0-2
        LDD    A,U                      ; 995A ecc6
        STD    <<-8,Y                   ; 995C ed38  그림 코드와 색
        LDD    #$800C                   ; 995E cc800c  +3 속성 $80, +4 애니메이션 없는 한 장 그림
        STD    <<3,Y                    ; 9961 ed23
        JMP    corridor_shot_done       ; 9963 7e9aa0

* 소총 탄: 코드, 속성; 인덱스 = 상태 0-2(서기, 공중, 엎드림).
rifle_pictures
        FCB    $E9,$0A                  ; 9966
        FCB    $72,$03                  ; 9968
        FCB    $F1,$0A                  ; 996A

* 기관총 탄, 같은 배치.
machine_gun_pictures
        FCB    $EC,$0A                  ; 996C
        FCB    $73,$03                  ; 996E
        FCB    $F4,$0A                  ; 9970

* 파이어: 비행 경로 둘레를 도는 탄.
corridor_shoot_fire
        CLRA                            ; 9972 4f
        LDB    <<-$0F,X                 ; 9973 e611
        CMPB   #$02                     ; 9975 c102
        BEQ    loc_997B                 ; 9977 2702  엎드림: 원이 위상 0에서 시작, 아니면 3
        LDA    #$03                     ; 9979 8603
loc_997B
        STA    <<2,Y                    ; 997B a722
        PSHS   Y                        ; 997D 3420
        LDB    #$12                     ; 997F c612  소리: 파이어
        JSR    sound_request            ; 9981 bd89a3
        PULS   Y                        ; 9984 3520
        LDD    #$3F01                   ; 9986 cc3f01  그림 코드와 색
        STD    <<-8,Y                   ; 9989 ed38
        LDD    #$800C                   ; 998B cc800c
        STD    <<3,Y                    ; 998E ed23
        JSR    corridor_shot_init       ; 9990 bd9a55  주인, 목표, 속도
        LDA    #$06                     ; 9993 8606
        STA    IO_BANKSWITCH            ; 9995 b77000
        JSR    shot_far_start           ; 9998 bd6533  시작 위치
        LDU    #K2_SPRITES1+$310        ; 999B ce5b10  중심 목록, 플레이어마다 $24 바이트
        LDA    <<-$0D,X                 ; 999E a613
        BEQ    loc_99A5                 ; 99A0 2703
        LEAU   <$24,U                   ; 99A2 33c824
loc_99A5
        LDA    <tmp54                   ; 99A5 9654  탄 번호 x 4
        LSLA                            ; 99A7 48
        LSLA                            ; 99A8 48
        LEAU   A,U                      ; 99A9 33c6
        LDD    <<-$0C,Y                 ; 99AB ec34  시작 위치가 첫 중심이다
        STD    ,U                       ; 99AD edc4
        LDD    <<-$0A,Y                 ; 99AF ec36
        STD    <<2,U                    ; 99B1 ed42
        JMP    corridor_shot_pose       ; 99B3 7e9aab
corridor_shoot_laser
        ANDA   #$08                     ; 99B6 8408
        BNE    corridor_shoot_spread    ; 99B8 2662  스프레드
        LDB    #$09                     ; 99BA c609  기록 9개
        STY    <tmp56                   ; 99BC 109f56
loc_99BF
        CLR    <<-$10,Y                 ; 99BF 6f30  새 레이저는 이전 탄을 없앤다
        LEAY   <$18,Y                   ; 99C1 31a818
        DECB                            ; 99C4 5a
        BNE    loc_99BF                 ; 99C5 26f8
        LDY    <tmp56                   ; 99C7 109e56
        LDA    #$10                     ; 99CA 8610  16 단계 빔, $9213 참고
        STA    <<2,Y                    ; 99CC a722
        PSHS   Y                        ; 99CE 3420
        LDB    #$10                     ; 99D0 c610  소리: 레이저
        JSR    sound_request            ; 99D2 bd89a3
        PULS   Y                        ; 99D5 3520
        LDA    <<-$0C,X                 ; 99D7 a614  빔은 방 안의 위치에 따라 비스듬히 그려진다
        LDU    #laser_slant_table       ; 99D9 ce9a13
        SUBA   #$1C                     ; 99DC 801c  $28 기준, 16 픽셀 폭의 열 단위
        SUBA   #$0C                     ; 99DE 800c
        LSRA                            ; 99E0 44
        LSRA                            ; 99E1 44
        LSRA                            ; 99E2 44
        LSRA                            ; 99E3 44
        LDA    A,U                      ; 99E4 a6c6
        STA    <<-3,Y                   ; 99E6 a73d  그림 번호와 뒤집기 비트
        PSHS   Y,X                      ; 99E8 3430
        TFR    Y,X                      ; 99EA 1f21
        LDU    #cpshot_laser_pics       ; 99EC ce6774  레이저 그림, 통로
        JSR    script_set_by_dir        ; 99EF bdbe41
        PULS   X,Y                      ; 99F2 3530
        JSR    corridor_shot_init       ; 99F4 bd9a55
        LDA    #$06                     ; 99F7 8606
        STA    IO_BANKSWITCH            ; 99F9 b77000
        JSR    shot_far_start           ; 99FC bd6533
        LDA    <<-$0C,Y                 ; 99FF a634  다음 마디들의 위치, 속도
        LDB    <<-$0A,Y                 ; 9A01 e636
        STD    <$30,X                   ; 9A03 ed8830  시작 위치
        LDD    <<-2,Y                   ; 9A06 ec3e
        STD    <$42,X                   ; 9A08 ed8842  속도
        LDD    ,Y                       ; 9A0B eca4
        STD    <$44,X                   ; 9A0D ed8844
        JMP    corridor_shot_pose       ; 9A10 7e9aab

* 인덱스: (좌우 위치 - $28) / 16. b0-3 그림 0-4, b5 = 좌우 반전.
laser_slant_table
        FCB    $00,$01,$02,$03,$04,$23,$22,$21,$20 ; 9A13

* 스프레드: 빈 기록에 최대 5발, 조준점은 탄 번호로 정한다(b6:652D).
corridor_shoot_spread
        LDD    #$0509                   ; 9A1C cc0509  탄 5발, 기록 9개
        STD    <tmp55                   ; 9A1F dd55
        PSHS   Y                        ; 9A21 3420
        LDB    #$13                     ; 9A23 c613  소리: 스프레드
        JSR    sound_request            ; 9A25 bd89a3
        PULS   Y                        ; 9A28 3520
loc_9A2A
        LDA    <<-$10,Y                 ; 9A2A a630
        BMI    loc_9A49                 ; 9A2C 2b1b  쓰고 있는 기록
        PSHS   Y,X                      ; 9A2E 3430
        TFR    Y,X                      ; 9A30 1f21
        LDU    #pshot_spread_script     ; 9A32 ce67ce  커지는 탄 애니메이션
        JSR    script_set               ; 9A35 bdbe31
        PULS   X,Y                      ; 9A38 3530
        JSR    corridor_shot_init       ; 9A3A bd9a55  이 탄의 조준점으로 향하는 속도
        LDA    #$06                     ; 9A3D 8606
        STA    IO_BANKSWITCH            ; 9A3F b77000
        JSR    shot_far_start           ; 9A42 bd6533
        DEC    <tmp55                   ; 9A45 0a55
        BEQ    loc_9A52                 ; 9A47 2709  5발을 모두 만듦
loc_9A49
        LEAY   <$18,Y                   ; 9A49 31a818
        DEC    <tmp56                   ; 9A4C 0a56
        BEQ    loc_9A52                 ; 9A4E 2702  남은 기록 없음
        BRA    loc_9A2A                 ; 9A50 20d8
loc_9A52
        JMP    corridor_shot_pose       ; 9A52 7e9aab

* 통로의 탄을 준비한다. 입력: X = 플레이어, Y = 탄. 속도는 총에서 먼 벽의 한 점을 향하도록 정한다.
corridor_shot_init
        LDA    #$80                     ; 9A55 8680  활성, 먼 벽에 닿기 전에는 맞힐 수 없음
        STA    <<-$10,Y                 ; 9A57 a730
        LDA    <<-$0D,X                 ; 9A59 a613  주인
        STA    <<-$0F,Y                 ; 9A5B a731
        LDU    #corridor_shot_class     ; 9A5D ce9acd
        LDA    <<-$0F,X                 ; 9A60 a611
        LDA    A,U                      ; 9A62 a6c6  상태별 높이 등급
        STA    <<-$0D,Y                 ; 9A64 a733  0 = 바닥에서 쏜 탄, 구르는 물체를 맞힐 수 있다($7A2C)
        LDA    <<5,X                    ; 9A66 a605
        ANDA   #$3F                     ; 9A68 843f  배리어와 점프 비트를 뺀 값
        STA    <<7,Y                    ; 9A6A a727
        LDA    #$06                     ; 9A6C 8606
        STA    IO_BANKSWITCH            ; 9A6E b77000
        JSR    shot_far_target          ; 9A71 bd64dd  U = 조준점, -$0E = 탄이 끝나는 높이
        CLRA                            ; 9A74 4f
        STA    IO_BANKSWITCH            ; 9A75 b77000
        LDB    <<-$0A,X                 ; 9A78 e616
        SUBB   #$10                     ; 9A7A c010  총의 높이
        LDA    <<-$0F,X                 ; 9A7C a611
        CMPA   #$02                     ; 9A7E 8102
        BNE    loc_9A84                 ; 9A80 2602  엎드림: 12 픽셀 아래
        ADDB   #$0C                     ; 9A82 cb0c
loc_9A84
        LDA    <<-$0C,X                 ; 9A84 a614
        ADDA   #$08                     ; 9A86 8b08
        JSR    aim_velocity             ; 9A88 bd74f7  A,B에서 U로 향하는 속도 워드
        LDD    aim_speed_y              ; 9A8B fc3334
        ASRA                            ; 9A8E 47  x 1.5
        RORB                            ; 9A8F 56
        ADDD   aim_speed_y              ; 9A90 f33334
        STD    <<-2,Y                   ; 9A93 ed3e  좌우
        LDD    aim_speed_x              ; 9A95 fc3336
        ASRA                            ; 9A98 47
        RORB                            ; 9A99 56
        ADDD   aim_speed_x              ; 9A9A f33336
        STD    ,Y                       ; 9A9D eda4  높이
        RTS                             ; 9A9F 39
corridor_shot_done
        JSR    corridor_shot_init       ; 9AA0 bd9a55
        LDA    #$06                     ; 9AA3 8606
        STA    IO_BANKSWITCH            ; 9AA5 b77000
        JSR    shot_far_start           ; 9AA8 bd6533  시작 위치

* 탄 생성됨: 상태별로 짧은 사격 자세.
corridor_shot_pose
        LDA    room_move_timer          ; 9AAB b65b07
        LBNE   corridor_move            ; 9AAE 1026fd79  다음 방으로 걷는 중: 자세 없음
        LDA    #$06                     ; 9AB2 8606  6프레임, 기관총은 3
        LDB    <<5,X                    ; 9AB4 e605
        ANDB   #$04                     ; 9AB6 c404  기관총
        BEQ    loc_9ABC                 ; 9AB8 2702
        LDA    #$03                     ; 9ABA 8603
loc_9ABC
        STA    <$1E,X                   ; 9ABC a7881e
        LDU    #corridor_pose_table     ; 9ABF ce9ac7  상태별 사격 그림
        LDA    <<-$0F,X                 ; 9AC2 a611
        LSLA                            ; 9AC4 48
        JMP    [A,U]                    ; 9AC5 6ed6  워드 표가 이어진다

* 인덱스: 상태 0-2.
corridor_pose_table
        FDB    corridor_pose_stand      ; 9AC7
        FDB    corridor_move            ; 9AC9
        FDB    corridor_pose_lying      ; 9ACB

* 상태별 탄 필드 -$0D: 1 서기, 2 공중, 0 엎드림.
corridor_shot_class
        FCB    $01,$02,$00              ; 9ACD

corridor_pose_stand
        LDA    <cur_input               ; 9AD0 9638
        BITA   #$0F                     ; 9AD2 850f
        BEQ    loc_9AE6                 ; 9AD4 2710  방향 없음
        ANDA   #$0B                     ; 9AD6 840b  위는 없음으로 친다
        BEQ    loc_9AE6                 ; 9AD8 270c
        CLR    <$1E,X                   ; 9ADA 6f881e  계속 달린다
        LDU    #corridor_legs_run_fire  ; 9ADD ce6582  달리며 사격: 다리 스크립트
        JSR    script_set_upper         ; 9AE0 bdbe0b
        JMP    corridor_move            ; 9AE3 7e982b
loc_9AE6
        LDU    #corridor_stand_fire     ; 9AE6 ce65b0  서서 사격
        JSR    script_set_body          ; 9AE9 bdbe1e
        JMP    loc_9828                 ; 9AEC 7e9828

corridor_pose_lying
        LDU    #corridor_lying_fire     ; 9AEF ce65de  엎드려 사격
        JSR    script_set_body          ; 9AF2 bdbe1e
        JMP    loc_9828                 ; 9AF5 7e9828

* 상태 1: 점프 중.
corridor_st_air
        LDA    <cur_input               ; 9AF8 9638
        ANDA   #$0F                     ; 9AFA 840f
        BEQ    corridor_gravity         ; 9AFC 272a  방향 없음: 속도 유지
        LDU    #corridor_dir_table      ; 9AFE ce9800
        LDA    A,U                      ; 9B01 a6c6
        CMPA   #$FF                     ; 9B03 81ff
        BEQ    corridor_gravity         ; 9B05 2721
        CMPA   #$02                     ; 9B07 8102
        BEQ    corridor_gravity         ; 9B09 271d  위와 아래는 속도를 바꾸지 않는다
        CMPA   #$06                     ; 9B0B 8106
        BEQ    corridor_gravity         ; 9B0D 2719
        LDB    <cur_input_prev          ; 9B0F d639
        ANDB   #$0F                     ; 9B11 c40f
        BEQ    loc_9B19                 ; 9B13 2704  새로 누름
loc_9B15
        CMPA   <<-3,X                   ; 9B15 a11d
        BEQ    loc_9B1B                 ; 9B17 2702
loc_9B19
        STA    <<-3,X                   ; 9B19 a71d
loc_9B1B
        LDU    #corridor_run_speed      ; 9B1B ce9810
        LDA    <<-3,X                   ; 9B1E a61d  왼쪽: 첫 워드, 아니면 둘째
        BMI    loc_9B24                 ; 9B20 2b02
        LEAU   <<2,U                    ; 9B22 3342
loc_9B24
        LDD    ,U                       ; 9B24 ecc4
        STD    <<-2,X                   ; 9B26 ed1e
corridor_gravity
        LDD    ,X                       ; 9B28 ec84
        ADDD   #$0020                   ; 9B2A c30020  프레임당 1/8 픽셀
        STD    ,X                       ; 9B2D ed84
        LDA    room_move_timer          ; 9B2F b65b07
        BNE    loc_9B3F                 ; 9B32 260b  방 전환 진행 중
        LDA    <cur_input               ; 9B34 9638
        ANDA   #$10                     ; 9B36 8410
        LBNE   corridor_shoot           ; 9B38 1026fdb5  버튼 1: 쏘기
        JMP    loc_9830                 ; 9B3C 7e9830
loc_9B3F
        LDD    <<-$0C,X                 ; 9B3F ec14  좌우
        ADDD   <<-2,X                   ; 9B41 e31e
        STD    <<-$0C,X                 ; 9B43 ed14
        LDD    <<-$0A,X                 ; 9B45 ec16
        CMPA   #$C8                     ; 9B47 81c8
        LBHI   loc_9857                 ; 9B49 1022fd0a  바닥에 닿음
        ADDD   ,X                       ; 9B4D e384  높이
        STD    <<-$0A,X                 ; 9B4F ed16
        JMP    obj_animate              ; 9B51 7ebe39
