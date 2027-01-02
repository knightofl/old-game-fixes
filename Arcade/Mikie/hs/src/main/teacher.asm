* teacher.asm - $A721 부터

* ---- update_enemies: 방 번호별 적 처리 루틴으로 간다 ($EF3C 표)
update_enemies
        LDX    #obj1_ix                 ; A721 8e2c48   첫 번째 적
        LDU    #room_enemies_tbl        ; A724 ceef3c
        LDA    <stage                   ; A727 9671     방 번호가 색인
        LSLA                            ; A729 48
        JMP    [A,U]                    ; A72A 6ed6     방 0은 바로 아래 room0_enemies

* ---- room0_enemies: 방 0(교실)의 적 처리
* $2986의 단계에 따라 $EF4A 표로 다시 갈라진다. 단계 0이 선생님의 보통 행동이다.
room0_enemies
        JSR    demo_game_over_blink     ; A72C bdbf82   데모 화면의 깜박이는 글자
        JSR    volley_update            ; A72F bdb2b7   ? $3104 단계에 따른 별도 사건 처리
        LDX    #obj1_ix                 ; A732 8e2c48   선생님 객체
        LDU    #room0_enter_tbl         ; A735 ceef4a   방 0의 단계표
        LDA    <enter_step              ; A738 9686     이 방 적들의 단계
        LSLA                            ; A73A 48       포인터 하나가 2바이트
        JMP    [A,U]                    ; A73B 6ed6     $EF4A 표로

* ---- room0_teacher: 단계 0. 선생님 한 프레임
* 속도를 정하고, 물건 던지기와 학생들의 애니메이션을 처리한 뒤 teacher_mode에 따라 움직인다.
room0_teacher
        JSR    set_teacher_speed        ; A73D bda946   추적 중인지에 따라 속도를 정한다
        JSR    update_throw             ; A740 bda966   물건 던지기
        JSR    step_students            ; A743 bdad9e   학생 9명의 애니메이션
        LDX    #obj1_ix                 ; A746 8e2c48   다시 선생님
        LDA    <<-$0F,X                 ; A749 a611     선생님의 상태
        CMPA   #$0A                     ; A74B 810a     상태 $0A = 쓰러져 있음
        LBEQ   enemy_down               ; A74D 102708a8 일어날 때까지 쓰러진 처리만
        LDA    throwing                 ; A751 b631d8   물건을 던지는 중인가 (mikie는 비트 0만 본다)
        BNE    teacher_ret              ; A754 2625     던지는 동안은 멈춘다
        LDA    <$12,X                   ; A756 a68812   얼굴을 마주쳐 멈칫한 상태(비트 0)
        BNE    teacher_ret              ; A759 2620     멈칫한 동안은 움직이지 않는다
        LDU    #room0_mode_tbl          ; A75B ceef54   0 칠판, 1 추적, 2 돌아감
        LDA    teacher_mode             ; A75E b631d0
        LSLA                            ; A761 48
        JMP    [A,U]                    ; A762 6ed6     $EF54 표로

* ---- teacher_at_board: teacher_mode 0. 주인공이 자리에서 일어났는지 살핀다
* 주인공이 앉아 있지 않으면 64프레임에 한 번 추적을 시작한다. 그 밖에는 teacher_step의 행동을 한다.
teacher_at_board
        LDA    obj0_flags               ; A764 b62c12   주인공의 비트 0 = 자리에 앉아 있음($7FFA에서 켜진다)
        ANDA   #$01                     ; A767 8401
        BNE    teacher_step_go          ; A769 2611     앉아 있으면 하던 일을 계속
        LDA    <frame_lo                ; A76B 9622     64프레임에 한 번만 알아챈다
        ANDA   #$3F                     ; A76D 843f
        BNE    teacher_step_go          ; A76F 260b     아직 모른다
        CLR    sub1_on                  ; A771 7f2fd8   머리 위의 표시를 지운다
        LDA    #$02                     ; A774 8602     곧바로 방향을 다시 고르게 한다
        STA    <<-$0D,X                 ; A776 a713
        INC    teacher_mode             ; A778 7c31d0   추적 시작
teacher_ret
        RTS                             ; A77B 39
teacher_step_go
        LDU    #room0_idle_tbl          ; A77C ceef5a   0 칠판, 1 다가가기, 2 서 있기, 3 돌아가기
        LDA    teacher_step             ; A77F b631d1
        LSLA                            ; A782 48       포인터 하나가 2바이트
        JMP    [A,U]                    ; A783 6ed6     $EF5A 표로

* ---- teacher_write: teacher_step 0. 칠판 앞을 오가며 글을 쓴다
teacher_write
        BSR    teacher_write_move       ; A785 8d03     이동과 글쓰기
        JMP    anim_step                ; A787 7e6667   팔 동작 애니메이션

* ---- teacher_write_move: 칠판 앞을 좌우로 오가고, 오른쪽으로 갈 때 글자를 하나씩 쓴다
* X좌표 $56-$A0 사이를 오간다. 글자는 $EF62 표의 글에서 X좌표 8픽셀마다 하나씩 나온다.
* 약 1024프레임이 지나면 글쓰기를 멈추고 주인공 자리로 간다.
teacher_write_move
        CLR    ,X                       ; A78A 6f84     위아래로는 움직이지 않는다 (Y속도 = 0)
        CLR    <<1,X                    ; A78C 6f01     Y속도의 하위 바이트
        LDA    <frame_lo                ; A78E 9622     8프레임마다
        ANDA   #$07                     ; A790 8407
        BNE    loc_A797                 ; A792 2603
        INC    teacher_timer            ; A794 7c31d7   칠판 앞에서 보낸 시간
loc_A797
        LDA    teacher_timer            ; A797 b631d7
        CMPA   #$80                     ; A79A 8180     $80 = 1024프레임
        BCS    teacher_pace             ; A79C 2521     아직 쓴다
        LDA    #$18                     ; A79E 8618     주인공 옆 24픽셀에 선다
        LDB    obj0_x                   ; A7A0 f62c04   주인공의 X좌표
        BPL    teacher_visit            ; A7A3 2a01     주인공이 화면 왼쪽 반에 있으면 오른쪽에
        NEGA                            ; A7A5 40       오른쪽 반이면 왼쪽에
teacher_visit
        ADDA   obj0_x                   ; A7A6 bb2c04
        LDB    obj0_y                   ; A7A9 f62c06   주인공보다
        ADDB   #$18                     ; A7AC cb18     24픽셀 위
        STD    teacher_dest_x           ; A7AE fd31d2   목적지
        JSR    set_dir_velocity         ; A7B1 bd7dd4   지금 방향에 맞는 속도로 되돌린다
        LDA    #$02                     ; A7B4 8602     곧 방향을 다시 고르게 한다
        STA    <<-$0D,X                 ; A7B6 a713
        CLR    teacher_timer            ; A7B8 7f31d7   시간을 처음으로
        INC    teacher_step             ; A7BB 7c31d1   다가가는 단계로
        RTS                             ; A7BE 39
teacher_pace
        LDA    <<-3,X                   ; A7BF a61d     방향이 0(오른쪽)이 아니면
        BNE    teacher_pace_left        ; A7C1 267d     왼쪽으로 되돌아가는 중
        LDD    #$0040                   ; A7C3 cc0040   4프레임에 1픽셀 오른쪽으로
        STD    <<-2,X                   ; A7C6 ed1e
        JSR    move_actor               ; A7C8 bdaa1c   움직인다
        LDA    <<-$0C,X                 ; A7CB a614     오른쪽 끝 $A0에 왔는가
        CMPA   #$A0                     ; A7CD 81a0
        BCS    board_write              ; A7CF 2508     아직 쓰는 구간
        CLR    board_wait               ; A7D1 7f31d6   다음 왕복부터 다시 쓸 수 있다
        LDA    #$02                     ; A7D4 8602     왼쪽으로 돌아선다
        STA    <<-3,X                   ; A7D6 a71d     방향 2 = 왼쪽
board_ret
        RTS                             ; A7D8 39
board_write
        LDA    <<-$0C,X                 ; A7D9 a614     X좌표
        BITA   #$07                     ; A7DB 8507     X가 8의 배수일 때만 한 글자
        BNE    board_ret                ; A7DD 26f9
        TST    board_wait               ; A7DF 7d31d6   이번 왕복에 쓸 줄이 끝났는가
        BNE    board_ret                ; A7E2 26f4
        SUBA   #$68                     ; A7E4 8068     글은 X = $68부터
        BCS    board_ret                ; A7E6 25f0     아직 왼쪽
        LDU    #board_text_tbl          ; A7E8 ceef62   칠판 글 목록
        LDB    board_msg                ; A7EB f631d4   지금 쓰는 글
        LSLB                            ; A7EE 58
        LDU    B,U                      ; A7EF eec5     글자 자료
        LSRA                            ; A7F1 44       (X - $68) / 8 = 몇 번째 글자
        LSRA                            ; A7F2 44
        LSRA                            ; A7F3 44
        TST    board_row                ; A7F4 7d31d5   둘째 줄이면
        BEQ    board_char               ; A7F7 2702
        LEAU   <<7,U                    ; A7F9 3347     첫 줄 7바이트 뒤
board_char
        LDA    A,U                      ; A7FB a6c6     이번 글자
        CMPA   #$FD                     ; A7FD 81fd     $FD = 첫 줄 끝
        BNE    board_next_msg           ; A7FF 2607
        INC    board_row                ; A801 7c31d5   둘째 줄로
        INC    board_wait               ; A804 7c31d6   다음 왕복까지 쉰다
        RTS                             ; A807 39
board_next_msg
        CMPA   #$FE                     ; A808 81fe     $FE = 글 끝
        BNE    board_wrap               ; A80A 260a
        INC    board_msg                ; A80C 7c31d4   다음 글로
        CLR    board_row                ; A80F 7f31d5   첫 줄부터
        INC    board_wait               ; A812 7c31d6   다음 왕복까지 쉰다
        RTS                             ; A815 39
board_wrap
        CMPA   #$FF                     ; A816 81ff     $FF = 마지막 글의 끝
        BNE    board_put                ; A818 260a
        CLR    board_msg                ; A81A 7f31d4   첫 글로 돌아간다
        CLR    board_row                ; A81D 7f31d5   첫 줄부터
        INC    board_wait               ; A820 7c31d6   다음 왕복까지 쉰다
        RTS                             ; A823 39
board_put
        STA    <tmp_50                  ; A824 9750     글자를 잠시 보관
        CLRA                            ; A826 4f
        LDB    <<-$0C,X                 ; A827 e614     선생님의 X좌표
        LSLB                            ; A829 58       X / 8 * 32 = 화면 줄 위치
        ROLA                            ; A82A 49
        LSLB                            ; A82B 58
        ROLA                            ; A82C 49
        ADDD   #$3C19                   ; A82D c33c19   칠판 윗줄은 19번째($19) 칸
        SUBB   board_row                ; A830 f031d5   둘째 줄은 한 칸 아래
        TFR    D,Y                      ; A833 1f02
        LDA    <tmp_50                  ; A835 9650     글자 타일
        STA    ,Y                       ; A837 a7a4     칠판에 쓴다
        LDA    #$E0                     ; A839 86e0     색과 타일 뱅크. mikie와 달리 두 글이 같은 색이다
board_color
        STA    >-$400,Y                 ; A83B a7a9fc00 색 RAM
        RTS                             ; A83F 39
teacher_pace_left
        LDD    #$FFC0                   ; A840 ccffc0   4프레임에 1픽셀 왼쪽으로
        STD    <<-2,X                   ; A843 ed1e
        JSR    move_actor               ; A845 bdaa1c   움직인다
        LDA    <<-$0C,X                 ; A848 a614
        CMPA   #$56                     ; A84A 8156     왼쪽 끝 $56에 왔는가
        BHI    board_ret                ; A84C 228a     아직
        CLR    <<-3,X                   ; A84E 6f1d     다시 오른쪽으로 쓰기 시작
        RTS                             ; A850 39

* ---- teacher_approach: teacher_step 1. 앉아 있는 주인공 옆으로 걸어간다
teacher_approach
        LDA    <<-3,X                   ; A851 a61d     원래 방향을 보존
        PSHS   A                        ; A853 3402
        LDD    teacher_dest_x           ; A855 fc31d2   주인공 옆자리
        STD    <chase_x                 ; A858 dd5a
        JSR    aim_target               ; A85A bdaa86   목표의 방향을 구한다
        JSR    choose_dir               ; A85D bdaacf   막힌 곳을 피해 갈 방향을 고른다
        PULS   A                        ; A860 3502
        JSR    move_new_dir             ; A862 bdaf91   방향이 바뀌었으면 돌고 걷는다
        LDA    <<-$0C,X                 ; A865 a614     목적지와의 X 차이
        SUBA   teacher_dest_x           ; A867 b031d2
        ADDA   #$04                     ; A86A 8b04     -4..+4이면 도착
        CMPA   #$08                     ; A86C 8108
        BHI    approach_ret             ; A86E 221d     아직
        LDA    <<-$0A,X                 ; A870 a616     목적지와의 Y 차이
        SUBA   teacher_dest_y           ; A872 b031d3
        ADDA   #$04                     ; A875 8b04     이것도 -4..+4
        CMPA   #$08                     ; A877 8108
        BHI    approach_ret             ; A879 2212
        LDA    #$80                     ; A87B 8680     128프레임 동안 서 있는다
        STA    teacher_timer            ; A87D b731d7
        LDB    #$01                     ; A880 c601     아래쪽(주인공 쪽)을 본다
        STB    <<-3,X                   ; A882 e71d
        LDU    #anim_teacher            ; A884 cedd4b   선생님 애니메이션 1: 아래로 걷기
        JSR    anim_set                 ; A887 bd6660
        INC    teacher_step             ; A88A 7c31d1   다음 단계
approach_ret
        RTS                             ; A88D 39

* ---- teacher_scold: teacher_step 2. 주인공 옆에 서서 머리 위에 표시를 깜박인다
teacher_scold
        LDU    #sub1_ix                 ; A88E ce2fe8   머리 위 표시
        DEC    teacher_timer            ; A891 7a31d7   남은 시간
        BNE    show_teacher_mark        ; A894 2606
        CLR    <<-$10,U                 ; A896 6f50     표시를 지운다
        INC    teacher_step             ; A898 7c31d1   칠판으로 돌아가는 단계
        RTS                             ; A89B 39

* ---- show_teacher_mark: 객체 X의 머리 위에 표시 U를 16프레임 간격으로 깜박인다
* 잔기 상실 화면($69E2)에서도 sub0을 표시로 써서 부른다.
show_teacher_mark
        LDA    <frame_lo                ; A89C 9622
        ANDA   #$10                     ; A89E 8410     16프레임 켜고 16프레임 끈다
        STA    <<-$10,U                 ; A8A0 a750
        LDD    #$A270                   ; A8A2 cca270   표시 타일 $A2, 속성 $70
        STD    <<-8,U                   ; A8A5 ed58
        LDA    <<-$0C,X                 ; A8A7 a614     선생님과 같은 X
        STA    <<-$0C,U                 ; A8A9 a754
        LDA    <<-$0A,X                 ; A8AB a616
        ADDA   #$1C                     ; A8AD 8b1c     28픽셀 위
        STA    <<-$0A,U                 ; A8AF a756
        RTS                             ; A8B1 39

* ---- teacher_go_back: teacher_step 3. 칠판으로 걸어 돌아간다
teacher_go_back
        JSR    walk_to_board            ; A8B2 bda904   도착하면 teacher_step이 0이 된다
        TST    teacher_step             ; A8B5 7d31d1
        BNE    go_back_ret              ; A8B8 2603     아직 걷는 중
        CLR    board_wait               ; A8BA 7f31d6   다시 글을 쓸 수 있다
go_back_ret
        RTS                             ; A8BD 39

* ---- teacher_chase: teacher_mode 1. 돌아다니는 주인공을 쫓아간다
teacher_chase
        LDA    obj0_flags               ; A8BE b62c12   주인공이 다시 앉았는가
        ANDA   #$01                     ; A8C1 8401
        BEQ    chase_step               ; A8C3 2708     아직 서 있다
        INC    teacher_mode             ; A8C5 7c31d0   앉으면 추적을 그만두고 칠판으로
        LDA    #$02                     ; A8C8 8602     곧 방향을 다시 고른다
        STA    <<-$0D,X                 ; A8CA a713     2프레임 뒤 방향을 고른다
        RTS                             ; A8CC 39
chase_step
        DEC    <<-$0D,X                 ; A8CD 6a13     방향을 고를 때까지 남은 프레임
        LBNE   move_same_dir            ; A8CF 102606d1 그동안은 같은 방향으로 걷는다
        LDA    #$06                     ; A8D3 8606     6프레임마다 방향을 고른다
        STA    <<-$0D,X                 ; A8D5 a713
        LDA    <<-3,X                   ; A8D7 a61d     원래 방향을 보존
        PSHS   A                        ; A8D9 3402
        LDA    obj0_x                   ; A8DB b62c04   목표 = 주인공의 자리
        LDB    obj0_y                   ; A8DE f62c06
        STD    <chase_x                 ; A8E1 dd5a
        JSR    aim_target               ; A8E3 bdaa86   목표의 방향을 구한다
        JSR    choose_dir               ; A8E6 bdaacf   막힌 곳을 피해 갈 방향을 고른다
        PULS   A                        ; A8E9 3502
        JSR    move_new_dir             ; A8EB bdaf91   방향을 바꾸고 걷는다
        RTS                             ; A8EE 39

* ---- teacher_return: teacher_mode 2. 칠판으로 돌아가다가 주인공이 일어나면 다시 쫓는다
teacher_return
        LDA    obj0_flags               ; A8EF b62c12   주인공이 앉아 있는가
        ANDA   #$01                     ; A8F2 8401
        BNE    walk_to_board            ; A8F4 260e     앉아 있으면 계속 돌아간다
        LDA    <frame_lo                ; A8F6 9622     64프레임에 한 번만 알아챈다
        ANDA   #$3F                     ; A8F8 843f
        BNE    walk_to_board            ; A8FA 2608
        LDA    #$02                     ; A8FC 8602     곧 방향을 고르게 한다
        STA    <<-$0D,X                 ; A8FE a713     2프레임 뒤 방향을 고른다
        DEC    teacher_mode             ; A900 7a31d0   다시 추적으로
        RTS                             ; A903 39

* ---- walk_to_board: 칠판 앞(X = $66, Y = $AA)으로 걷고, 도착하면 글쓰기를 다시 시작한다
walk_to_board
        LDD    #$66AA                   ; A904 cc66aa   칠판 앞자리
        STD    <chase_x                 ; A907 dd5a
        LDA    <<-3,X                   ; A909 a61d     원래 방향을 보존
        PSHS   A                        ; A90B 3402
        JSR    aim_target               ; A90D bdaa86   목표의 방향을 구한다
        JSR    choose_dir               ; A910 bdaacf   막힌 곳을 피해 갈 방향을 고른다
        PULS   A                        ; A913 3502
        JSR    move_new_dir             ; A915 bdaf91   방향을 바꾸고 걷는다
        LDA    <<-$0A,X                 ; A918 a616
        CMPA   #$AA                     ; A91A 81aa     칠판 높이까지 올라왔는가
        BCS    walk_board_ret           ; A91C 2527     아직
        LDA    <<-$0C,X                 ; A91E a614
        SUBA   #$66                     ; A920 8066     X는 $66에서 -3..+3
        ADDA   #$03                     ; A922 8b03
        CMPA   #$06                     ; A924 8106
        BHI    walk_board_ret           ; A926 221d     아직
        LDD    #anim_teacher_write      ; A928 ccddef   글쓰는 팔 동작
        STD    <<-6,X                   ; A92B ed1a
        LDA    <<-3,X                   ; A92D a61d
        BEQ    board_right              ; A92F 2709     오른쪽을 보고 있으면 오른쪽부터
        LDA    #$02                     ; A931 8602     아니면 왼쪽으로 가는 것으로 시작
        STA    <<-3,X                   ; A933 a71d     방향 2 = 왼쪽
        LDD    #$FFC0                   ; A935 ccffc0   왼쪽으로 4프레임에 1픽셀
        BRA    board_restart            ; A938 2003
board_right
        LDD    #$0040                   ; A93A cc0040   오른쪽으로 4프레임에 1픽셀
board_restart
        STD    <<-2,X                   ; A93D ed1e
        CLR    teacher_mode             ; A93F 7f31d0   칠판 앞 행동으로
        CLR    teacher_step             ; A942 7f31d1   글쓰기 단계부터
walk_board_ret
        RTS                             ; A945 39

* ---- set_teacher_speed: 선생님의 속도를 난이도와 상태에 맞춘다
set_teacher_speed
        CLRB                            ; A946 5f       추적 중에는 속도표 0번
        LDA    teacher_mode             ; A947 b631d0
        CMPA   #$01                     ; A94A 8101     추적 중인가
        BEQ    teacher_speed_tbl        ; A94C 2702
        LDB    #$01                     ; A94E c601     그 밖에는 속도표 1번
teacher_speed_tbl
        LDY    #level_tbl_room0         ; A950 108eedac 방 0의 속도표

* ---- set_actor_speed: 객체 X의 속도 번호를 난이도별 표에서 골라 적용한다
* Y = 속도표 묶음, B = 묶음 안의 번호. +$27의 아래 5비트가 속도 번호, 위 3비트는 인물 종류다.
set_actor_speed
        JSR    level_param              ; A954 bdadb9   현재 난이도에 맞는 속도 번호
        LDA    <$17,X                   ; A957 a68817
        ANDA   #$E0                     ; A95A 84e0     인물 종류는 그대로 둔다
        STA    <tmp_50                  ; A95C 9750
        ORB    <tmp_50                  ; A95E da50     속도 번호를 합친다
        STB    <$17,X                   ; A960 e78817
        JMP    set_dir_velocity         ; A963 7e7dd4   지금 방향의 속도로 바꾼다

* ---- update_throw: obj1의 물건 던지기 전체 처리 (방 0과 방 4)
update_throw
        BSR    throw_check              ; A966 8d0c     언제 던질지
        BSR    throw_run                ; A968 8d42     던지는 동작
        LDX    #sub0_ix                 ; A96A 8e2fc8   던진 물건
        LDA    <<-$10,X                 ; A96D a610
        LBNE   shot_update              ; A96F 102608b9 날아가는 중이면 물건을 움직인다
        RTS                             ; A973 39

* ---- throw_check: 던질 때가 되었는지 센다
throw_check
        LDX    #obj1_ix                 ; A974 8e2c48
        LDA    <<-$0F,X                 ; A977 a611
        CMPA   #$0A                     ; A979 810a     쓰러져 있으면 던지지 않는다
        BEQ    throw_ret                ; A97B 272e
        LDA    throwing                 ; A97D b631d8   던지는 중에는 세지 않는다
        BNE    throw_ret                ; A980 2629     이미 던지는 중
        LDA    <frame_lo                ; A982 9622     16프레임마다 하나씩 센다
        ANDA   #$0F                     ; A984 840f
        BNE    throw_ret                ; A986 2623
        DEC    enemy_throw_timer        ; A988 7a31d9   다음 던지기까지
        BNE    throw_ret                ; A98B 261e
        LDB    <stage                   ; A98D d671     방마다 다른 표
        LSLB                            ; A98F 58
        LDY    #room_level_tbl          ; A990 108eef82
        LDY    B,Y                      ; A994 10aea5
        LDB    #$03                     ; A997 c603     묶음의 3번 = 던지는 간격
        JSR    level_param              ; A999 bdadb9   난이도에 맞는 간격
        LDA    <$12,X                   ; A99C a68812   다른 동작 중(멈칫 등)인가
        BEQ    throw_begin              ; A99F 2704
        LDB    #$0A                     ; A9A1 c60a     그러면 160프레임 뒤에 다시
        BRA    throw_set_timer          ; A9A3 2003
throw_begin
        INC    throwing                 ; A9A5 7c31d8   던지기 시작
throw_set_timer
        STB    enemy_throw_timer        ; A9A8 f731d9   다음 간격
throw_ret
        RTS                             ; A9AB 39

* ---- throw_run: 던지는 중이면 throw_step에 따라 진행한다
throw_run
        LDA    throwing                 ; A9AC b631d8   던지는 중인가
        BEQ    throw_ret                ; A9AF 27fa     던지는 중이 아니다
        LDA    throw_step               ; A9B1 b6311d   단계 번호. 아래의 비교와 다시 읽기는 결과에 영향이 없다
        BEQ    throw_run_go             ; A9B4 2703
        LDA    throw_step               ; A9B6 b6311d
throw_run_go
        LDY    #obj1_throw_tbl          ; A9B9 108eef90 던지기 단계표
        LSLA                            ; A9BD 48
        JMP    [A,Y]                    ; A9BE 6eb6     $EF90 표로

* ---- throw_pose: 던지기 단계 0. 던지는 자세를 잡는다
throw_pose
        LDA    #$18                     ; A9C0 8618     24프레임 동안 자세를 유지
        STA    throw_wait               ; A9C2 b7311e
        LDY    #obj1_throw_tiles        ; A9C5 108eef94 방향별 자세 타일
        LDA    <<-3,X                   ; A9C9 a61d     지금 방향
        LSLA                            ; A9CB 48
        LDD    A,Y                      ; A9CC eca6
        STA    <<-8,X                   ; A9CE a718     아래쪽 타일
        STB    <$20,X                   ; A9D0 e78820   위쪽 타일
        INC    throw_step               ; A9D3 7c311d   다음 단계
        RTS                             ; A9D6 39

* ---- throw_release: 던지기 단계 1. 시간이 되면 물건을 손에서 내보낸다
throw_release
        DEC    throw_wait               ; A9D7 7a311e   자세를 유지하는 시간
        BNE    throw_ret                ; A9DA 26cf
        LDU    #sub0_ix                 ; A9DC ce2fc8   던진 물건 객체
        LDA    <<-$10,U                 ; A9DF a650
        BNE    throw_wait_free          ; A9E1 2620     앞에 던진 것이 아직 날고 있다
        CLRA                            ; A9E3 4f
        STA    throw_step               ; A9E4 b7311d   다음에는 자세부터
        STA    throwing                 ; A9E7 b731d8   던지기 끝, 다시 움직인다
        INC    <<-$10,U                 ; A9EA 6c50     물건을 켠다
        STA    <<-$0E,U                 ; A9EC a752     처음 단계부터 ($F087 표)
        LDY    #obj1_on2                ; A9EE 108e2c60 던진 사람의 위쪽 스프라이트
        STY    <<4,U                    ; A9F2 10af44   출발점으로 기억한다
        LDD    #$8740                   ; A9F5 cc8740   물건 타일 $87, 속성 $40
        STD    <<-8,U                   ; A9F8 ed58
        LDA    <<4,Y                    ; A9FA a624     던진 사람의 머리 높이에서 출발
        STA    <<-$0C,U                 ; A9FC a754     물건의 X
        LDA    <<6,Y                    ; A9FE a626
        STA    <<-$0A,U                 ; AA00 a756     물건의 Y
        RTS                             ; AA02 39
throw_wait_free
        LDA    #$01                     ; AA03 8601     다음 프레임에 다시 확인
        STA    throw_wait               ; AA05 b7311e
        RTS                             ; AA08 39
        STD    <chase_x                 ; AA09 dd5a     여기부터 $AA1B까지는 부르는 곳을 찾지 못했다
        DEC    <<-$0D,X                 ; AA0B 6a13
        BNE    unused_turn              ; AA0D 2622
        LDA    #$08                     ; AA0F 8608     8프레임마다 방향을 고른다
        STA    <<-$0D,X                 ; AA11 a713
        BSR    aim_target               ; AA13 8d71     목표의 방향을 구한다
        JSR    choose_dir               ; AA15 bdaacf   갈 방향을 고른다
unused_set_speed
        JSR    set_dir_velocity         ; AA18 bd7dd4   방향에 맞는 속도
        RTS                             ; AA1B 39

* ---- move_actor: 객체 X를 속도만큼 옮기고 위쪽 스프라이트를 맞춘다
move_actor
        LDD    <<-$0C,X                 ; AA1C ec14     X좌표 += X속도
        ADDD   <<-2,X                   ; AA1E e31e
        STD    <<-$0C,X                 ; AA20 ed14
        STA    <$1C,X                   ; AA22 a7881c   위쪽 스프라이트의 X
        LDD    <<-$0A,X                 ; AA25 ec16     Y좌표 += Y속도
        ADDD   ,X                       ; AA27 e384
        STD    <<-$0A,X                 ; AA29 ed16     새 Y좌표
        ADDA   #$10                     ; AA2B 8b10     위쪽 스프라이트는 16픽셀 위
        STA    <$1E,X                   ; AA2D a7881e
move_actor_ret
        RTS                             ; AA30 39

* ---- unused_turn: 다른 방향으로 꺾을 수 있으면 바로 꺾는다. $AA0D에서만 오므로 쓰이지 않는 코드로 보인다
unused_turn
        BSR    aim_target               ; AA31 8d53     목표의 방향을 구한다
        LDB    <<-3,X                   ; AA33 e61d     지금 방향
        RORB                            ; AA35 56
        BCS    unused_vertical          ; AA36 2515     홀수 = 위아래로 가는 중
        LDA    #$08                     ; AA38 8608     왼쪽/오른쪽으로 가는 중: 8픽셀 앞을 본다
        RORB                            ; AA3A 56
        BCC    unused_ahead_x           ; AA3B 2401
        NEGA                            ; AA3D 40       왼쪽이면 -8
unused_ahead_x
        ADDA   <<-$0C,X                 ; AA3E ab14     앞쪽 X
        LDB    <<-$0A,X                 ; AA40 e616
        JSR    point_blocked            ; AA42 bdad1f   그 자리가 막혔는지 검사
        BCC    move_actor_ret           ; AA45 24e9     막히지 않았으면 그대로
        LDA    <want_dir_v              ; AA47 9657     위아래 방향으로 꺾는다
        STA    <<-3,X                   ; AA49 a71d
        BRA    unused_set_speed         ; AA4B 20cb
unused_vertical
        LDA    #$02                     ; AA4D 8602     위아래로 가는 중: 2픽셀 앞을 본다
        RORB                            ; AA4F 56
        BCS    unused_ahead_y           ; AA50 2501
        NEGA                            ; AA52 40       ? 부호 처리
unused_ahead_y
        ADDA   <<-$0A,X                 ; AA53 ab16     앞쪽 Y
        TFR    A,B                      ; AA55 1f89
        LDA    <<-$0C,X                 ; AA57 a614
        JSR    point_blocked            ; AA59 bdad1f   그 자리가 막혔는지 검사
        BCC    move_actor_ret           ; AA5C 24d2     막히지 않았으면 그대로
        LDA    <want_dir_h              ; AA5E 9656     좌우 방향으로 꺾는다
        STA    <<-3,X                   ; AA60 a71d
        BRA    unused_set_speed         ; AA62 20b4

* 목표와 X가 같을 때. 좌우 중 하나를 임시로 정한다.
* ? 이때 $2950/$2951(X 범위)은 새로 쓰지 않아 앞서 쓰던 값이 남는다.
aim_x_equal
        LDA    <<-3,X                   ; AA64 a61d
        BITA   #$01                     ; AA66 8501     위아래로 가는 중인가
        BEQ    aim_x_reverse            ; AA68 2703
        DECA                            ; AA6A 4a       아래(1)면 오른쪽(0), 위(3)면 왼쪽(2)
        BRA    aim_x_store              ; AA6B 2004
aim_x_reverse
        ADDA   #$02                     ; AA6D 8b02     좌우로 가던 중이면 반대 방향
        ANDA   #$03                     ; AA6F 8403
aim_x_store
        STA    <want_dir_h              ; AA71 9756     좌우 방향 후보
        BRA    aim_y                    ; AA73 202b

* 목표와 Y가 같을 때. 위아래 중 하나를 임시로 정한다. Y 범위는 역시 새로 쓰지 않는다.
aim_y_equal
        LDA    <<-3,X                   ; AA75 a61d
        BITA   #$01                     ; AA77 8501     위아래로 가는 중인가
        BNE    aim_y_reverse            ; AA79 2603
        INCA                            ; AA7B 4c       오른쪽(0)이면 아래(1), 왼쪽(2)이면 위(3)
        BRA    aim_y_store              ; AA7C 2004
aim_y_reverse
        ADDA   #$02                     ; AA7E 8b02     위아래로 가던 중이면 반대 방향
        ANDA   #$03                     ; AA80 8403
aim_y_store
        STA    <want_dir_v              ; AA82 9757     위아래 방향 후보
        BRA    aim_corner               ; AA84 2036

* ---- aim_target: 객체 X에서 목표(chase_x, chase_y)까지의 방향과 지나갈 범위를 구한다
* 결과: $2956 = 좌우 방향(0 오른쪽, 2 왼쪽), $2957 = 위아래 방향(1 아래, 3 위).
* $2950/$2951 = X 범위의 큰 값/작은 값, $2952/$2953 = Y 범위의 큰 값/작은 값.
* $2954/$2955 = 지금 방향으로 끝까지 간 뒤 꺾을 모서리의 X, Y. 이어지는 $AACF가 벽 검사에 쓴다.
aim_target
        LDA    <<-$0C,X                 ; AA86 a614     지금 X좌표
        CMPA   <chase_x                 ; AA88 915a
        BHI    aim_left                 ; AA8A 220c     목표가 왼쪽
        BEQ    aim_x_equal              ; AA8C 27d6     X가 같다
        STA    <tmp_51                  ; AA8E 9751     작은 X = 지금 자리
        LDA    <chase_x                 ; AA90 965a
        STA    <tmp_50                  ; AA92 9750     큰 X = 목표
        CLR    <want_dir_h              ; AA94 0f56     오른쪽으로
        BRA    aim_y                    ; AA96 2008
aim_left
        LDB    <chase_x                 ; AA98 d65a     A = 지금 X
        STD    <tmp_50                  ; AA9A dd50     큰 X = 지금 자리, 작은 X = 목표
        LDA    #$02                     ; AA9C 8602     왼쪽으로
        STA    <want_dir_h              ; AA9E 9756
aim_y   LDA    <<-$0A,X                 ; AAA0 a616     지금 Y좌표
        CMPA   <chase_y                 ; AAA2 915b
        BHI    aim_down                 ; AAA4 220e     목표가 아래쪽
        BEQ    aim_y_equal              ; AAA6 27cd     Y가 같다
        STA    <tmp_53                  ; AAA8 9753     작은 Y = 지금 자리
        LDA    <chase_y                 ; AAAA 965b
        STA    <tmp_52                  ; AAAC 9752     큰 Y = 목표
        LDA    #$03                     ; AAAE 8603     위로 (Y가 클수록 화면 위쪽)
        STA    <want_dir_v              ; AAB0 9757
        BRA    aim_corner               ; AAB2 2008
aim_down
        LDB    <chase_y                 ; AAB4 d65b
        STD    <tmp_52                  ; AAB6 dd52     큰 Y = 지금 자리, 작은 Y = 목표
        LDA    #$01                     ; AAB8 8601     아래로
        STA    <want_dir_v              ; AABA 9757
aim_corner
        LDA    <<-3,X                   ; AABC a61d
        RORA                            ; AABE 46       비트 0 = 위아래로 가는 중
        BCS    aim_corner_vert          ; AABF 2507
        LDA    <chase_x                 ; AAC1 965a     좌우로 가는 중: 목표 X에서
        LDB    <<-$0A,X                 ; AAC3 e616     지금 높이에서 꺾는다
        STD    <tmp_54                  ; AAC5 dd54     모서리 좌표
        RTS                             ; AAC7 39
aim_corner_vert
        LDA    <<-$0C,X                 ; AAC8 a614     위아래로 가는 중: 지금 X에서
        LDB    <chase_y                 ; AACA d65b     목표 높이에서 꺾는다
        STD    <tmp_54                  ; AACC dd54     모서리 좌표
        RTS                             ; AACE 39
