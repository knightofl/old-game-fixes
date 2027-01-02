* teacher.asm - $A71C 부터

* ---- update_enemies: 방 번호별 적 처리 루틴으로 간다 ($F0F8 표)
update_enemies
        LDX    #obj1_ix                 ; A71C 8e2c48   첫 번째 적
        LDU    #room_enemies_tbl        ; A71F cef0f8
        LDA    <stage                   ; A722 9671     방 번호가 색인
        LSLA                            ; A724 48
        JMP    [A,U]                    ; A725 6ed6     방 0은 바로 아래 room0_enemies

* ---- room0_enemies: 방 0(교실)의 적 처리
* $2986의 단계에 따라 $F106 표로 다시 갈라진다. 단계 0이 선생님의 보통 행동이다.
room0_enemies
        JSR    demo_game_over_blink     ; A727 bdc089   데모 화면의 깜박이는 글자
        JSR    volley_update            ; A72A bdb2dd   ? $3104 단계에 따른 별도 사건 처리
        LDX    #obj1_ix                 ; A72D 8e2c48   선생님 객체
        LDU    #room0_enter_tbl         ; A730 cef106   방 0의 단계표
        LDA    <enter_step              ; A733 9686     이 방 적들의 단계
        LSLA                            ; A735 48       포인터 하나가 2바이트
        JMP    [A,U]                    ; A736 6ed6     $F106 표로

* ---- room0_teacher: 단계 0. 선생님 한 프레임
* 속도를 정하고, 물건 던지기와 학생들의 애니메이션을 처리한 뒤 teacher_mode에 따라 움직인다.
room0_teacher
        JSR    set_teacher_speed        ; A738 bda94c   추적 중인지에 따라 속도를 정한다
        JSR    update_throw             ; A73B bda96c   물건 던지기
        JSR    step_students            ; A73E bdada4   학생 9명의 애니메이션
        LDX    #obj1_ix                 ; A741 8e2c48   다시 선생님
        LDA    <<-$0F,X                 ; A744 a611     선생님의 상태
        CMPA   #$0A                     ; A746 810a     상태 $0A = 쓰러져 있음
        LBEQ   enemy_down               ; A748 102708cc 일어날 때까지 쓰러진 처리만
        LDA    throwing                 ; A74C b631d8   물건을 던지는 중인가
        BNE    teacher_ret              ; A74F 2627     던지는 동안은 멈춘다
        LDA    <$12,X                   ; A751 a68812   얼굴을 마주쳐 멈칫한 상태(비트 0)
        BITA   #$01                     ; A754 8501
        BNE    teacher_ret              ; A756 2620     멈칫한 동안은 움직이지 않는다
        LDU    #room0_mode_tbl          ; A758 cef110   0 칠판, 1 추적, 2 돌아감
        LDA    teacher_mode             ; A75B b631d0
        LSLA                            ; A75E 48
        JMP    [A,U]                    ; A75F 6ed6     $F110 표로

* ---- teacher_at_board: teacher_mode 0. 주인공이 자리에서 일어났는지 살핀다
* 주인공이 앉아 있지 않으면 64프레임에 한 번 추적을 시작한다. 그 밖에는 teacher_step의 행동을 한다.
teacher_at_board
        LDA    obj0_flags               ; A761 b62c12   주인공의 비트 0 = 자리에 앉아 있음($800F에서 켜진다)
        ANDA   #$01                     ; A764 8401
        BNE    teacher_step_go          ; A766 2611     앉아 있으면 하던 일을 계속
        LDA    <frame_lo                ; A768 9622     64프레임에 한 번만 알아챈다
        ANDA   #$3F                     ; A76A 843f
        BNE    teacher_step_go          ; A76C 260b     아직 모른다
        CLR    sub1_on                  ; A76E 7f2fd8   머리 위의 표시를 지운다
        LDA    #$02                     ; A771 8602     곧바로 방향을 다시 고르게 한다
        STA    <<-$0D,X                 ; A773 a713
        INC    teacher_mode             ; A775 7c31d0   추적 시작
teacher_ret
        RTS                             ; A778 39
teacher_step_go
        LDU    #room0_idle_tbl          ; A779 cef116   0 칠판, 1 다가가기, 2 서 있기, 3 돌아가기
        LDA    teacher_step             ; A77C b631d1
        LSLA                            ; A77F 48       포인터 하나가 2바이트
        JMP    [A,U]                    ; A780 6ed6     $F116 표로

* ---- teacher_write: teacher_step 0. 칠판 앞을 오가며 글을 쓴다
teacher_write
        BSR    teacher_write_move       ; A782 8d03     이동과 글쓰기
        JMP    anim_step                ; A784 7e6680   팔 동작 애니메이션

* ---- teacher_write_move: 칠판 앞을 좌우로 오가고, 오른쪽으로 갈 때 글자를 하나씩 쓴다
* X좌표 $56-$A0 사이를 오간다. 글자는 $F11E 표의 글에서 X좌표 8픽셀마다 하나씩 나온다.
* 약 1024프레임이 지나면 글쓰기를 멈추고 주인공 자리로 간다.
teacher_write_move
        CLR    ,X                       ; A787 6f84     위아래로는 움직이지 않는다 (Y속도 = 0)
        CLR    <<1,X                    ; A789 6f01     Y속도의 하위 바이트
        LDA    <frame_lo                ; A78B 9622     8프레임마다
        ANDA   #$07                     ; A78D 8407
        BNE    loc_A794                 ; A78F 2603
        INC    teacher_timer            ; A791 7c31d7   칠판 앞에서 보낸 시간
loc_A794
        LDA    teacher_timer            ; A794 b631d7
        CMPA   #$80                     ; A797 8180     $80 = 1024프레임
        BCS    teacher_pace             ; A799 2521     아직 쓴다
        LDA    #$18                     ; A79B 8618     주인공 옆 24픽셀에 선다
        LDB    obj0_x                   ; A79D f62c04   주인공의 X좌표
        BPL    teacher_visit            ; A7A0 2a01     주인공이 화면 왼쪽 반에 있으면 오른쪽에
        NEGA                            ; A7A2 40       오른쪽 반이면 왼쪽에
teacher_visit
        ADDA   obj0_x                   ; A7A3 bb2c04
        LDB    obj0_y                   ; A7A6 f62c06   주인공보다
        ADDB   #$18                     ; A7A9 cb18     24픽셀 위
        STD    teacher_dest_x           ; A7AB fd31d2   목적지
        JSR    set_dir_velocity         ; A7AE bd7de9   지금 방향에 맞는 속도로 되돌린다
        LDA    #$02                     ; A7B1 8602     곧 방향을 다시 고르게 한다
        STA    <<-$0D,X                 ; A7B3 a713
        CLR    teacher_timer            ; A7B5 7f31d7   시간을 처음으로
        INC    teacher_step             ; A7B8 7c31d1   다가가는 단계로
        RTS                             ; A7BB 39
teacher_pace
        LDA    <<-3,X                   ; A7BC a61d     방향이 0(오른쪽)이 아니면
        LBNE   teacher_pace_left        ; A7BE 10260084 왼쪽으로 되돌아가는 중
        LDD    #$0040                   ; A7C2 cc0040   4프레임에 1픽셀 오른쪽으로
        STD    <<-2,X                   ; A7C5 ed1e
        JSR    move_actor               ; A7C7 bdaa22   움직인다
        LDA    <<-$0C,X                 ; A7CA a614     오른쪽 끝 $A0에 왔는가
        CMPA   #$A0                     ; A7CC 81a0
        BCS    board_write              ; A7CE 2508     아직 쓰는 구간
        CLR    board_wait               ; A7D0 7f31d6   다음 왕복부터 다시 쓸 수 있다
        LDA    #$02                     ; A7D3 8602     왼쪽으로 돌아선다
        STA    <<-3,X                   ; A7D5 a71d     방향 2 = 왼쪽
board_ret
        RTS                             ; A7D7 39
board_write
        LDA    <<-$0C,X                 ; A7D8 a614     X좌표
        BITA   #$07                     ; A7DA 8507     X가 8의 배수일 때만 한 글자
        BNE    board_ret                ; A7DC 26f9
        TST    board_wait               ; A7DE 7d31d6   이번 왕복에 쓸 줄이 끝났는가
        BNE    board_ret                ; A7E1 26f4
        SUBA   #$68                     ; A7E3 8068     글은 X = $68부터
        BCS    board_ret                ; A7E5 25f0     아직 왼쪽
        LDU    #board_text_tbl          ; A7E7 cef11e   칠판 글 목록
        LDB    board_msg                ; A7EA f631d4   지금 쓰는 글
        LSLB                            ; A7ED 58
        LDU    B,U                      ; A7EE eec5     글자 자료
        LSRA                            ; A7F0 44       (X - $68) / 8 = 몇 번째 글자
        LSRA                            ; A7F1 44
        LSRA                            ; A7F2 44
        TST    board_row                ; A7F3 7d31d5   둘째 줄이면
        BEQ    board_char               ; A7F6 2702
        LEAU   <<7,U                    ; A7F8 3347     첫 줄 7바이트 뒤
board_char
        LDA    A,U                      ; A7FA a6c6     이번 글자
        CMPA   #$FD                     ; A7FC 81fd     $FD = 첫 줄 끝
        BNE    board_next_msg           ; A7FE 2607
        INC    board_row                ; A800 7c31d5   둘째 줄로
        INC    board_wait               ; A803 7c31d6   다음 왕복까지 쉰다
        RTS                             ; A806 39
board_next_msg
        CMPA   #$FE                     ; A807 81fe     $FE = 글 끝
        BNE    board_wrap               ; A809 260a
        INC    board_msg                ; A80B 7c31d4   다음 글로
        CLR    board_row                ; A80E 7f31d5   첫 줄부터
        INC    board_wait               ; A811 7c31d6   다음 왕복까지 쉰다
        RTS                             ; A814 39
board_wrap
        CMPA   #$FF                     ; A815 81ff     $FF = 마지막 글의 끝
        BNE    board_put                ; A817 260a
        CLR    board_msg                ; A819 7f31d4   첫 글로 돌아간다
        CLR    board_row                ; A81C 7f31d5   첫 줄부터
        INC    board_wait               ; A81F 7c31d6   다음 왕복까지 쉰다
        RTS                             ; A822 39
board_put
        STA    <tmp_50                  ; A823 9750     글자를 잠시 보관
        CLRA                            ; A825 4f
        LDB    <<-$0C,X                 ; A826 e614     선생님의 X좌표
        LSLB                            ; A828 58       X / 8 * 32 = 화면 줄 위치
        ROLA                            ; A829 49
        LSLB                            ; A82A 58
        ROLA                            ; A82B 49
        ADDD   #$3C19                   ; A82C c33c19   칠판 윗줄은 19번째($19) 칸
        SUBB   board_row                ; A82F f031d5   둘째 줄은 한 칸 아래
        TFR    D,Y                      ; A832 1f02
        LDA    <tmp_50                  ; A834 9650     글자 타일
        STA    ,Y                       ; A836 a7a4     칠판에 쓴다
        LDA    #$E0                     ; A838 86e0     색과 타일 뱅크: 둘째 글은 $E0
        TST    board_msg                ; A83A 7d31d4   둘째 글인가
        BNE    board_color              ; A83D 2602
        EORA   #$20                     ; A83F 8820     첫 글은 타일 비트 8을 끈 $C0
board_color
        STA    >-$400,Y                 ; A841 a7a9fc00 색 RAM
        RTS                             ; A845 39
teacher_pace_left
        LDD    #$FFC0                   ; A846 ccffc0   4프레임에 1픽셀 왼쪽으로
        STD    <<-2,X                   ; A849 ed1e
        JSR    move_actor               ; A84B bdaa22   움직인다
        LDA    <<-$0C,X                 ; A84E a614
        CMPA   #$56                     ; A850 8156     왼쪽 끝 $56에 왔는가
        BHI    board_ret                ; A852 2283     아직
        CLR    <<-3,X                   ; A854 6f1d     다시 오른쪽으로 쓰기 시작
        RTS                             ; A856 39

* ---- teacher_approach: teacher_step 1. 앉아 있는 주인공 옆으로 걸어간다
teacher_approach
        LDA    <<-3,X                   ; A857 a61d     원래 방향을 보존
        PSHS   A                        ; A859 3402
        LDD    teacher_dest_x           ; A85B fc31d2   주인공 옆자리
        STD    <chase_x                 ; A85E dd5a
        JSR    aim_target               ; A860 bdaa8c   목표의 방향을 구한다
        JSR    choose_dir               ; A863 bdaad5   막힌 곳을 피해 갈 방향을 고른다
        PULS   A                        ; A866 3502
        JSR    move_new_dir             ; A868 bdafb0   방향이 바뀌었으면 돌고 걷는다
        LDA    <<-$0C,X                 ; A86B a614     목적지와의 X 차이
        SUBA   teacher_dest_x           ; A86D b031d2
        ADDA   #$04                     ; A870 8b04     -4..+4이면 도착
        CMPA   #$08                     ; A872 8108
        BHI    approach_ret             ; A874 221d     아직
        LDA    <<-$0A,X                 ; A876 a616     목적지와의 Y 차이
        SUBA   teacher_dest_y           ; A878 b031d3
        ADDA   #$04                     ; A87B 8b04     이것도 -4..+4
        CMPA   #$08                     ; A87D 8108
        BHI    approach_ret             ; A87F 2212
        LDA    #$80                     ; A881 8680     128프레임 동안 서 있는다
        STA    teacher_timer            ; A883 b731d7
        LDB    #$01                     ; A886 c601     아래쪽(주인공 쪽)을 본다
        STB    <<-3,X                   ; A888 e71d
        LDU    #anim_teacher            ; A88A cedee7   선생님 애니메이션 1: 아래로 걷기
        JSR    anim_set                 ; A88D bd6679
        INC    teacher_step             ; A890 7c31d1   다음 단계
approach_ret
        RTS                             ; A893 39

* ---- teacher_scold: teacher_step 2. 주인공 옆에 서서 머리 위에 표시를 깜박인다
teacher_scold
        LDU    #sub1_ix                 ; A894 ce2fe8   머리 위 표시
        DEC    teacher_timer            ; A897 7a31d7   남은 시간
        BNE    show_teacher_mark        ; A89A 2606
        CLR    <<-$10,U                 ; A89C 6f50     표시를 지운다
        INC    teacher_step             ; A89E 7c31d1   칠판으로 돌아가는 단계
        RTS                             ; A8A1 39

* ---- show_teacher_mark: 객체 X의 머리 위에 표시 U를 16프레임 간격으로 깜박인다
* 잔기 상실 화면($69F7)에서도 sub0을 표시로 써서 부른다.
show_teacher_mark
        LDA    <frame_lo                ; A8A2 9622
        ANDA   #$10                     ; A8A4 8410     16프레임 켜고 16프레임 끈다
        STA    <<-$10,U                 ; A8A6 a750
        LDD    #$A270                   ; A8A8 cca270   표시 타일 $A2, 속성 $70
        STD    <<-8,U                   ; A8AB ed58
        LDA    <<-$0C,X                 ; A8AD a614     선생님과 같은 X
        STA    <<-$0C,U                 ; A8AF a754
        LDA    <<-$0A,X                 ; A8B1 a616
        ADDA   #$1C                     ; A8B3 8b1c     28픽셀 위
        STA    <<-$0A,U                 ; A8B5 a756
        RTS                             ; A8B7 39

* ---- teacher_go_back: teacher_step 3. 칠판으로 걸어 돌아간다
teacher_go_back
        JSR    walk_to_board            ; A8B8 bda90a   도착하면 teacher_step이 0이 된다
        TST    teacher_step             ; A8BB 7d31d1
        BNE    go_back_ret              ; A8BE 2603     아직 걷는 중
        CLR    board_wait               ; A8C0 7f31d6   다시 글을 쓸 수 있다
go_back_ret
        RTS                             ; A8C3 39

* ---- teacher_chase: teacher_mode 1. 돌아다니는 주인공을 쫓아간다
teacher_chase
        LDA    obj0_flags               ; A8C4 b62c12   주인공이 다시 앉았는가
        ANDA   #$01                     ; A8C7 8401
        BEQ    chase_step               ; A8C9 2708     아직 서 있다
        INC    teacher_mode             ; A8CB 7c31d0   앉으면 추적을 그만두고 칠판으로
        LDA    #$02                     ; A8CE 8602     곧 방향을 다시 고른다
        STA    <<-$0D,X                 ; A8D0 a713     2프레임 뒤 방향을 고른다
        RTS                             ; A8D2 39
chase_step
        DEC    <<-$0D,X                 ; A8D3 6a13     방향을 고를 때까지 남은 프레임
        LBNE   move_same_dir            ; A8D5 102606ea 그동안은 같은 방향으로 걷는다
        LDA    #$06                     ; A8D9 8606     6프레임마다 방향을 고른다
        STA    <<-$0D,X                 ; A8DB a713
        LDA    <<-3,X                   ; A8DD a61d     원래 방향을 보존
        PSHS   A                        ; A8DF 3402
        LDA    obj0_x                   ; A8E1 b62c04   목표 = 주인공의 자리
        LDB    obj0_y                   ; A8E4 f62c06
        STD    <chase_x                 ; A8E7 dd5a
        JSR    aim_target               ; A8E9 bdaa8c   목표의 방향을 구한다
        JSR    choose_dir               ; A8EC bdaad5   막힌 곳을 피해 갈 방향을 고른다
        PULS   A                        ; A8EF 3502
        JSR    move_new_dir             ; A8F1 bdafb0   방향을 바꾸고 걷는다
        RTS                             ; A8F4 39

* ---- teacher_return: teacher_mode 2. 칠판으로 돌아가다가 주인공이 일어나면 다시 쫓는다
teacher_return
        LDA    obj0_flags               ; A8F5 b62c12   주인공이 앉아 있는가
        ANDA   #$01                     ; A8F8 8401
        BNE    walk_to_board            ; A8FA 260e     앉아 있으면 계속 돌아간다
        LDA    <frame_lo                ; A8FC 9622     64프레임에 한 번만 알아챈다
        ANDA   #$3F                     ; A8FE 843f
        BNE    walk_to_board            ; A900 2608
        LDA    #$02                     ; A902 8602     곧 방향을 고르게 한다
        STA    <<-$0D,X                 ; A904 a713     2프레임 뒤 방향을 고른다
        DEC    teacher_mode             ; A906 7a31d0   다시 추적으로
        RTS                             ; A909 39

* ---- walk_to_board: 칠판 앞(X = $66, Y = $AA)으로 걷고, 도착하면 글쓰기를 다시 시작한다
walk_to_board
        LDD    #$66AA                   ; A90A cc66aa   칠판 앞자리
        STD    <chase_x                 ; A90D dd5a
        LDA    <<-3,X                   ; A90F a61d     원래 방향을 보존
        PSHS   A                        ; A911 3402
        JSR    aim_target               ; A913 bdaa8c   목표의 방향을 구한다
        JSR    choose_dir               ; A916 bdaad5   막힌 곳을 피해 갈 방향을 고른다
        PULS   A                        ; A919 3502
        JSR    move_new_dir             ; A91B bdafb0   방향을 바꾸고 걷는다
        LDA    <<-$0A,X                 ; A91E a616
        CMPA   #$AA                     ; A920 81aa     칠판 높이까지 올라왔는가
        BCS    walk_board_ret           ; A922 2527     아직
        LDA    <<-$0C,X                 ; A924 a614
        SUBA   #$66                     ; A926 8066     X는 $66에서 -3..+3
        ADDA   #$03                     ; A928 8b03
        CMPA   #$06                     ; A92A 8106
        BHI    walk_board_ret           ; A92C 221d     아직
        LDD    #anim_teacher_write      ; A92E ccdf8f   글쓰는 팔 동작
        STD    <<-6,X                   ; A931 ed1a
        LDA    <<-3,X                   ; A933 a61d
        BEQ    board_right              ; A935 2709     오른쪽을 보고 있으면 오른쪽부터
        LDA    #$02                     ; A937 8602     아니면 왼쪽으로 가는 것으로 시작
        STA    <<-3,X                   ; A939 a71d     방향 2 = 왼쪽
        LDD    #$FFC0                   ; A93B ccffc0   왼쪽으로 4프레임에 1픽셀
        BRA    board_restart            ; A93E 2003
board_right
        LDD    #$0040                   ; A940 cc0040   오른쪽으로 4프레임에 1픽셀
board_restart
        STD    <<-2,X                   ; A943 ed1e
        CLR    teacher_mode             ; A945 7f31d0   칠판 앞 행동으로
        CLR    teacher_step             ; A948 7f31d1   글쓰기 단계부터
walk_board_ret
        RTS                             ; A94B 39

* ---- set_teacher_speed: 선생님의 속도를 난이도와 상태에 맞춘다
set_teacher_speed
        CLRB                            ; A94C 5f       추적 중에는 속도표 0번
        LDA    teacher_mode             ; A94D b631d0
        CMPA   #$01                     ; A950 8101     추적 중인가
        BEQ    teacher_speed_tbl        ; A952 2702
        LDB    #$01                     ; A954 c601     그 밖에는 속도표 1번
teacher_speed_tbl
        LDY    #level_tbl_room0         ; A956 108eef68 방 0의 속도표

* ---- set_actor_speed: 객체 X의 속도 번호를 난이도별 표에서 골라 적용한다
* Y = 속도표 묶음, B = 묶음 안의 번호. +$27의 아래 5비트가 속도 번호, 위 3비트는 인물 종류다.
set_actor_speed
        JSR    level_param              ; A95A bdadbf   현재 난이도에 맞는 속도 번호
        LDA    <$17,X                   ; A95D a68817
        ANDA   #$E0                     ; A960 84e0     인물 종류는 그대로 둔다
        STA    <tmp_50                  ; A962 9750
        ORB    <tmp_50                  ; A964 da50     속도 번호를 합친다
        STB    <$17,X                   ; A966 e78817
        JMP    set_dir_velocity         ; A969 7e7de9   지금 방향의 속도로 바꾼다

* ---- update_throw: obj1의 물건 던지기 전체 처리 (방 0과 방 4)
update_throw
        BSR    throw_check              ; A96C 8d0c     언제 던질지
        BSR    throw_run                ; A96E 8d42     던지는 동작
        LDX    #sub0_ix                 ; A970 8e2fc8   던진 물건
        LDA    <<-$10,X                 ; A973 a610
        LBNE   shot_update              ; A975 102608d9 날아가는 중이면 물건을 움직인다
        RTS                             ; A979 39

* ---- throw_check: 던질 때가 되었는지 센다
throw_check
        LDX    #obj1_ix                 ; A97A 8e2c48
        LDA    <<-$0F,X                 ; A97D a611
        CMPA   #$0A                     ; A97F 810a     쓰러져 있으면 던지지 않는다
        BEQ    throw_ret                ; A981 272e
        LDA    throwing                 ; A983 b631d8   던지는 중에는 세지 않는다
        BNE    throw_ret                ; A986 2629     이미 던지는 중
        LDA    <frame_lo                ; A988 9622     16프레임마다 하나씩 센다
        ANDA   #$0F                     ; A98A 840f
        BNE    throw_ret                ; A98C 2623
        DEC    enemy_throw_timer        ; A98E 7a31d9   다음 던지기까지
        BNE    throw_ret                ; A991 261e
        LDB    <stage                   ; A993 d671     방마다 다른 표
        LSLB                            ; A995 58
        LDY    #room_level_tbl          ; A996 108ef13e
        LDY    B,Y                      ; A99A 10aea5
        LDB    #$03                     ; A99D c603     묶음의 3번 = 던지는 간격
        JSR    level_param              ; A99F bdadbf   난이도에 맞는 간격
        LDA    <$12,X                   ; A9A2 a68812   다른 동작 중(멈칫 등)인가
        BEQ    throw_begin              ; A9A5 2704
        LDB    #$0A                     ; A9A7 c60a     그러면 160프레임 뒤에 다시
        BRA    throw_set_timer          ; A9A9 2003
throw_begin
        INC    throwing                 ; A9AB 7c31d8   던지기 시작
throw_set_timer
        STB    enemy_throw_timer        ; A9AE f731d9   다음 간격
throw_ret
        RTS                             ; A9B1 39

* ---- throw_run: 던지는 중이면 throw_step에 따라 진행한다
throw_run
        LDA    throwing                 ; A9B2 b631d8   던지는 중인가
        BEQ    throw_ret                ; A9B5 27fa     던지는 중이 아니다
        LDA    throw_step               ; A9B7 b6311d   단계 번호. 아래의 비교와 다시 읽기는 결과에 영향이 없다
        BEQ    throw_run_go             ; A9BA 2703
        LDA    throw_step               ; A9BC b6311d
throw_run_go
        LDY    #obj1_throw_tbl          ; A9BF 108ef14c 던지기 단계표
        LSLA                            ; A9C3 48
        JMP    [A,Y]                    ; A9C4 6eb6     $F14C 표로

* ---- throw_pose: 던지기 단계 0. 던지는 자세를 잡는다
throw_pose
        LDA    #$18                     ; A9C6 8618     24프레임 동안 자세를 유지
        STA    throw_wait               ; A9C8 b7311e
        LDY    #obj1_throw_tiles        ; A9CB 108ef150 방향별 자세 타일
        LDA    <<-3,X                   ; A9CF a61d     지금 방향
        LSLA                            ; A9D1 48
        LDD    A,Y                      ; A9D2 eca6
        STA    <<-8,X                   ; A9D4 a718     아래쪽 타일
        STB    <$20,X                   ; A9D6 e78820   위쪽 타일
        INC    throw_step               ; A9D9 7c311d   다음 단계
        RTS                             ; A9DC 39

* ---- throw_release: 던지기 단계 1. 시간이 되면 물건을 손에서 내보낸다
throw_release
        DEC    throw_wait               ; A9DD 7a311e   자세를 유지하는 시간
        BNE    throw_ret                ; A9E0 26cf
        LDU    #sub0_ix                 ; A9E2 ce2fc8   던진 물건 객체
        LDA    <<-$10,U                 ; A9E5 a650
        BNE    throw_wait_free          ; A9E7 2620     앞에 던진 것이 아직 날고 있다
        CLRA                            ; A9E9 4f
        STA    throw_step               ; A9EA b7311d   다음에는 자세부터
        STA    throwing                 ; A9ED b731d8   던지기 끝, 다시 움직인다
        INC    <<-$10,U                 ; A9F0 6c50     물건을 켠다
        STA    <<-$0E,U                 ; A9F2 a752     처음 단계부터 ($F243 표)
        LDY    #obj1_on2                ; A9F4 108e2c60 던진 사람의 위쪽 스프라이트
        STY    <<4,U                    ; A9F8 10af44   출발점으로 기억한다
        LDD    #$8740                   ; A9FB cc8740   물건 타일 $87, 속성 $40
        STD    <<-8,U                   ; A9FE ed58
        LDA    <<4,Y                    ; AA00 a624     던진 사람의 머리 높이에서 출발
        STA    <<-$0C,U                 ; AA02 a754     물건의 X
        LDA    <<6,Y                    ; AA04 a626
        STA    <<-$0A,U                 ; AA06 a756     물건의 Y
        RTS                             ; AA08 39
throw_wait_free
        LDA    #$01                     ; AA09 8601     다음 프레임에 다시 확인
        STA    throw_wait               ; AA0B b7311e
        RTS                             ; AA0E 39
        STD    <chase_x                 ; AA0F dd5a     여기부터 $AA21까지는 부르는 곳을 찾지 못했다
        DEC    <<-$0D,X                 ; AA11 6a13
        BNE    unused_turn              ; AA13 2622
        LDA    #$08                     ; AA15 8608     8프레임마다 방향을 고른다
        STA    <<-$0D,X                 ; AA17 a713
        BSR    aim_target               ; AA19 8d71     목표의 방향을 구한다
        JSR    choose_dir               ; AA1B bdaad5   갈 방향을 고른다
unused_set_speed
        JSR    set_dir_velocity         ; AA1E bd7de9   방향에 맞는 속도
        RTS                             ; AA21 39

* ---- move_actor: 객체 X를 속도만큼 옮기고 위쪽 스프라이트를 맞춘다
move_actor
        LDD    <<-$0C,X                 ; AA22 ec14     X좌표 += X속도
        ADDD   <<-2,X                   ; AA24 e31e
        STD    <<-$0C,X                 ; AA26 ed14
        STA    <$1C,X                   ; AA28 a7881c   위쪽 스프라이트의 X
        LDD    <<-$0A,X                 ; AA2B ec16     Y좌표 += Y속도
        ADDD   ,X                       ; AA2D e384
        STD    <<-$0A,X                 ; AA2F ed16     새 Y좌표
        ADDA   #$10                     ; AA31 8b10     위쪽 스프라이트는 16픽셀 위
        STA    <$1E,X                   ; AA33 a7881e
move_actor_ret
        RTS                             ; AA36 39

* ---- unused_turn: 다른 방향으로 꺾을 수 있으면 바로 꺾는다. $AA13에서만 오므로 쓰이지 않는 코드로 보인다
unused_turn
        BSR    aim_target               ; AA37 8d53     목표의 방향을 구한다
        LDB    <<-3,X                   ; AA39 e61d     지금 방향
        RORB                            ; AA3B 56
        BCS    unused_vertical          ; AA3C 2515     홀수 = 위아래로 가는 중
        LDA    #$08                     ; AA3E 8608     왼쪽/오른쪽으로 가는 중: 8픽셀 앞을 본다
        RORB                            ; AA40 56
        BCC    unused_ahead_x           ; AA41 2401
        NEGA                            ; AA43 40       왼쪽이면 -8
unused_ahead_x
        ADDA   <<-$0C,X                 ; AA44 ab14     앞쪽 X
        LDB    <<-$0A,X                 ; AA46 e616
        JSR    point_blocked            ; AA48 bdad25   그 자리가 막혔는지 검사
        BCC    move_actor_ret           ; AA4B 24e9     막히지 않았으면 그대로
        LDA    <want_dir_v              ; AA4D 9657     위아래 방향으로 꺾는다
        STA    <<-3,X                   ; AA4F a71d
        BRA    unused_set_speed         ; AA51 20cb
unused_vertical
        LDA    #$02                     ; AA53 8602     위아래로 가는 중: 2픽셀 앞을 본다
        RORB                            ; AA55 56
        BCS    unused_ahead_y           ; AA56 2501
        NEGA                            ; AA58 40       ? 부호 처리
unused_ahead_y
        ADDA   <<-$0A,X                 ; AA59 ab16     앞쪽 Y
        TFR    A,B                      ; AA5B 1f89
        LDA    <<-$0C,X                 ; AA5D a614
        JSR    point_blocked            ; AA5F bdad25   그 자리가 막혔는지 검사
        BCC    move_actor_ret           ; AA62 24d2     막히지 않았으면 그대로
        LDA    <want_dir_h              ; AA64 9656     좌우 방향으로 꺾는다
        STA    <<-3,X                   ; AA66 a71d
        BRA    unused_set_speed         ; AA68 20b4

* 목표와 X가 같을 때. 좌우 중 하나를 임시로 정한다.
* ? 이때 $2950/$2951(X 범위)은 새로 쓰지 않아 앞서 쓰던 값이 남는다.
aim_x_equal
        LDA    <<-3,X                   ; AA6A a61d
        BITA   #$01                     ; AA6C 8501     위아래로 가는 중인가
        BEQ    aim_x_reverse            ; AA6E 2703
        DECA                            ; AA70 4a       아래(1)면 오른쪽(0), 위(3)면 왼쪽(2)
        BRA    aim_x_store              ; AA71 2004
aim_x_reverse
        ADDA   #$02                     ; AA73 8b02     좌우로 가던 중이면 반대 방향
        ANDA   #$03                     ; AA75 8403
aim_x_store
        STA    <want_dir_h              ; AA77 9756     좌우 방향 후보
        BRA    aim_y                    ; AA79 202b

* 목표와 Y가 같을 때. 위아래 중 하나를 임시로 정한다. Y 범위는 역시 새로 쓰지 않는다.
aim_y_equal
        LDA    <<-3,X                   ; AA7B a61d
        BITA   #$01                     ; AA7D 8501     위아래로 가는 중인가
        BNE    aim_y_reverse            ; AA7F 2603
        INCA                            ; AA81 4c       오른쪽(0)이면 아래(1), 왼쪽(2)이면 위(3)
        BRA    aim_y_store              ; AA82 2004
aim_y_reverse
        ADDA   #$02                     ; AA84 8b02     위아래로 가던 중이면 반대 방향
        ANDA   #$03                     ; AA86 8403
aim_y_store
        STA    <want_dir_v              ; AA88 9757     위아래 방향 후보
        BRA    aim_corner               ; AA8A 2036

* ---- aim_target: 객체 X에서 목표(chase_x, chase_y)까지의 방향과 지나갈 범위를 구한다
* 결과: $2956 = 좌우 방향(0 오른쪽, 2 왼쪽), $2957 = 위아래 방향(1 아래, 3 위).
* $2950/$2951 = X 범위의 큰 값/작은 값, $2952/$2953 = Y 범위의 큰 값/작은 값.
* $2954/$2955 = 지금 방향으로 끝까지 간 뒤 꺾을 모서리의 X, Y. 이어지는 $AAD5가 벽 검사에 쓴다.
aim_target
        LDA    <<-$0C,X                 ; AA8C a614     지금 X좌표
        CMPA   <chase_x                 ; AA8E 915a
        BHI    aim_left                 ; AA90 220c     목표가 왼쪽
        BEQ    aim_x_equal              ; AA92 27d6     X가 같다
        STA    <tmp_51                  ; AA94 9751     작은 X = 지금 자리
        LDA    <chase_x                 ; AA96 965a
        STA    <tmp_50                  ; AA98 9750     큰 X = 목표
        CLR    <want_dir_h              ; AA9A 0f56     오른쪽으로
        BRA    aim_y                    ; AA9C 2008
aim_left
        LDB    <chase_x                 ; AA9E d65a     A = 지금 X
        STD    <tmp_50                  ; AAA0 dd50     큰 X = 지금 자리, 작은 X = 목표
        LDA    #$02                     ; AAA2 8602     왼쪽으로
        STA    <want_dir_h              ; AAA4 9756
aim_y   LDA    <<-$0A,X                 ; AAA6 a616     지금 Y좌표
        CMPA   <chase_y                 ; AAA8 915b
        BHI    aim_down                 ; AAAA 220e     목표가 아래쪽
        BEQ    aim_y_equal              ; AAAC 27cd     Y가 같다
        STA    <tmp_53                  ; AAAE 9753     작은 Y = 지금 자리
        LDA    <chase_y                 ; AAB0 965b
        STA    <tmp_52                  ; AAB2 9752     큰 Y = 목표
        LDA    #$03                     ; AAB4 8603     위로 (Y가 클수록 화면 위쪽)
        STA    <want_dir_v              ; AAB6 9757
        BRA    aim_corner               ; AAB8 2008
aim_down
        LDB    <chase_y                 ; AABA d65b
        STD    <tmp_52                  ; AABC dd52     큰 Y = 지금 자리, 작은 Y = 목표
        LDA    #$01                     ; AABE 8601     아래로
        STA    <want_dir_v              ; AAC0 9757
aim_corner
        LDA    <<-3,X                   ; AAC2 a61d
        RORA                            ; AAC4 46       비트 0 = 위아래로 가는 중
        BCS    aim_corner_vert          ; AAC5 2507
        LDA    <chase_x                 ; AAC7 965a     좌우로 가는 중: 목표 X에서
        LDB    <<-$0A,X                 ; AAC9 e616     지금 높이에서 꺾는다
        STD    <tmp_54                  ; AACB dd54     모서리 좌표
        RTS                             ; AACD 39
aim_corner_vert
        LDA    <<-$0C,X                 ; AACE a614     위아래로 가는 중: 지금 X에서
        LDB    <chase_y                 ; AAD0 d65b     목표 높이에서 꺾는다
        STD    <tmp_54                  ; AAD2 dd54     모서리 좌표
        RTS                             ; AAD4 39
