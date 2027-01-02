* player_opening.asm - $6C74 부터

* ---- clear_player_states: 두 플레이어의 상태 블록을 점수만 남기고 0으로 지운다
* 블록은 $2970(현재)과 $2AC0(다른 쪽)에서 $38바이트이고, 점수는 +$0C의 4바이트다.
clear_player_states
        LDA    #$06                     ; 6C74 8606     점수 앞의 6워드($2970-$297B)
        LDX    #player_state            ; 6C76 8e2970   현재 플레이어 블록
        LDY    #other_player            ; 6C79 108e2ac0 다른 플레이어 블록
        BSR    clear_words_xy           ; 6C7D 8d09
        LDA    #$14                     ; 6C7F 8614     점수 뒤의 20워드($2980-$29A7)
        LDX    #score_end               ; 6C81 8e2980   점수 4바이트를 건너뛴 자리
        LDY    #other_rest              ; 6C84 108e2ad0 다른 쪽도 같은 자리

* ---- clear_words_xy: X와 Y가 가리키는 두 곳을 A워드씩 0으로 채운다
clear_words_xy
        LDU    #$0000                   ; 6C88 ce0000   채울 값 0
        STU    ,X++                     ; 6C8B ef81     현재 플레이어 쪽
        STU    ,Y++                     ; 6C8D efa1     다른 플레이어 쪽
        DECA                            ; 6C8F 4a
        BNE    clear_words_xy           ; 6C90 26f6     남은 워드가 있으면 되풀이
        RTS                             ; 6C92 39

* ---- next_player: 상대 플레이어로 차례를 넘기고 게임 진행을 준비 단계로 되돌린다
next_player
        JSR    swap_player_states       ; 6C93 bd6ca6   상태 블록을 통째로 맞바꾼다
        LDA    <cur_player              ; 6C96 961e     0과 1을 번갈아 고른다
        INCA                            ; 6C98 4c
        ANDA   #$01                     ; 6C99 8401     1P와 2P 두 값만
        STA    <cur_player              ; 6C9B 971e
        LDA    #$01                     ; 6C9D 8601     game_state 1부터 다시 시작
        STA    <game_state              ; 6C9F 9708     게임 준비 단계로
        CLR    <sub_state               ; 6CA1 0f0b     안쪽 단계도 처음으로
        CLR    <sub_state2              ; 6CA3 0f0e
        RTS                             ; 6CA5 39

* ---- swap_player_states: 현재 플레이어와 다른 플레이어의 상태 블록 $38바이트를 맞바꾼다
* 현재 블록을 스택에 쌓아 두고, 다른 블록을 복사한 뒤, 스택에서 꺼내 다른 블록 자리에 넣는다.
swap_player_states
        LDB    #$07                     ; 6CA6 c607     8바이트씩 7번 = $38바이트
        LDU    #player_state            ; 6CA8 ce2970   현재 블록의 처음부터 읽는다
swap_push
        PULU   X,Y                      ; 6CAB 3730     4바이트를 읽어
        PSHS   Y,X                      ; 6CAD 3430     스택에 보관
        PULU   X,Y                      ; 6CAF 3730     이어지는 4바이트도
        PSHS   Y,X                      ; 6CB1 3430
        DECB                            ; 6CB3 5a
        BNE    swap_push                ; 6CB4 26f5     7번 되풀이
        LDX    #other_player            ; 6CB6 8e2ac0   다른 쪽 블록을
        LDY    #player_state            ; 6CB9 108e2970 현재 블록 자리로 옮긴다
swap_copy
        LDD    ,X++                     ; 6CBD ec81     2바이트씩 복사
        STD    ,Y++                     ; 6CBF eda1
        CMPY   #$29A8                   ; 6CC1 108c29a8 $29A8 = 현재 블록의 끝
        BNE    swap_copy                ; 6CC5 26f6     끝까지
        LDU    #other_end               ; 6CC7 ce2af8   나중에 쌓은 것이 먼저 나오므로 끝에서부터 채운다
        LDB    #$07                     ; 6CCA c607     역시 8바이트씩 7번
swap_pop
        PULS   X,Y                      ; 6CCC 3530     스택에 둔 옛 현재 블록을
        PSHU   Y,X                      ; 6CCE 3630     다른 쪽 블록에 뒤에서부터 쓴다
        PULS   X,Y                      ; 6CD0 3530
        PSHU   Y,X                      ; 6CD2 3630
        DECB                            ; 6CD4 5a
        BNE    swap_pop                 ; 6CD5 26f5     7번 되풀이
        RTS                             ; 6CD7 39

* ---- read_player_input: 현재 플레이어의 조작 값을 pad에 넣는다. 데모에서는 녹화된 입력을 쓴다
read_player_input
        TST    <game_active             ; 6CD8 0d20     크레딧을 넣은 게임인가?
        BEQ    read_demo_pad            ; 6CDA 271d     아니면 데모 입력
        LDA    <pad                     ; 6CDC 9639     눌린 순간을 알아내려고 직전 값을 남긴다
        STA    <pad_old                 ; 6CDE 973a
        LDA    IO_DSW3                  ; 6CE0 b62403   DSW3 비트 1 = 조작 장치가 1조인지 2조인지
        ANDA   #$02                     ; 6CE3 8402
        BEQ    read_own_pad             ; 6CE5 2704     0이면 플레이어마다 자기 조작 장치
        TST    <cocktail_mode           ; 6CE7 0d42     테이블형이면
        BEQ    read_pad_p1              ; 6CE9 2704     1P 쪽 하나만 읽는다
read_own_pad
        TST    <cur_player              ; 6CEB 0d1e     2P 차례인가?
        BNE    read_pad_p2              ; 6CED 2605
read_pad_p1
        LDA    <in_p1                   ; 6CEF 9632     1P 조작 장치
        STA    <pad                     ; 6CF1 9739
        RTS                             ; 6CF3 39
read_pad_p2
        LDA    <in_p2                   ; 6CF4 9633     2P 조작 장치
        STA    <pad                     ; 6CF6 9739
        RTS                             ; 6CF8 39
read_demo_pad
        LDA    <pad                     ; 6CF9 9639     데모도 직전 값을 남긴다
        STA    <pad_old                 ; 6CFB 973a
        LDU    <demo_ptr                ; 6CFD de3c     데모 데이터는 (입력, 프레임 수) 쌍의 열
        DEC    <demo_timer              ; 6CFF 0a3b     지금 입력을 유지할 시간이 남았으면
        BNE    read_pad_done            ; 6D01 2608     그대로 둔다
        LDD    ,U++                     ; 6D03 ecc1     다음 쌍을 읽는다
        STA    <pad                     ; 6D05 9739     새 입력
        STB    <demo_timer              ; 6D07 d73b     유지할 프레임 수
        STU    <demo_ptr                ; 6D09 df3c     다음에 읽을 위치
read_pad_done
        RTS                             ; 6D0B 39

* ---- open_clear: 오프닝 장면 0단계. 객체를 없애고 화면 지우기를 요청한다
* 오프닝은 attract_state 2에서 game_state를 색인으로 $D170 표의 11단계를 차례로 실행한다(매 프레임 한 번).
* 내용: 주인공이 걸어와 의자의 학생을 밀어내고 앉았다가, 오른쪽으로 가서 하트로 보이는 것(타일 $9F)을 얻는다.
open_clear
        TST    <task_busy               ; 6D0C 0d6a     앞의 화면 지우기가 끝날 때까지 기다린다
        BNE    open_clear_done          ; 6D0E 260d
        JSR    clear_objects            ; 6D10 bd6a62   모든 객체를 없앤다
        INC    <task_busy               ; 6D13 0c6a     지우기 작업이 진행 중임을 표시
        LDD    #$00C0                   ; 6D15 cc00c0   작업 0: 색 $C0으로 화면 지우기
        JSR    post_task                ; 6D18 bd665c
        INC    <game_state              ; 6D1B 0c08     다음 단계로
open_clear_done
        RTS                             ; 6D1D 39

* ---- open_setup: 오프닝 1단계. 글자를 요청하고 등장하는 객체를 늘어놓는다
open_setup
        TST    <task_busy               ; 6D1E 0d6a     화면이 다 지워졌나?
        LBNE   open_setup_done          ; 6D20 102600a6
        CLRA                            ; 6D24 4f
        STA    IO_PALBANK               ; 6D25 b72200   팔레트 뱅크 0
        JSR    draw_attract_pics        ; 6D28 bd7bc1   장면에 쓸 배경 그림
        LDX    #story_tasks             ; 6D2B 8ed02a   색, 메시지 7과 $0A(저작권), 크레딧 표시 작업
        JSR    post_task_list           ; 6D2E bd666f
        LDX    #obj0_ix                 ; 6D31 8e2c10   주인공 (X는 객체 시작 + $10)
        INC    <<-$10,X                 ; 6D34 6c10     아래쪽 스프라이트 사용
        INC    <$18,X                   ; 6D36 6c8818   위쪽 스프라이트 사용
        LDD    #$2048                   ; 6D39 cc2048   왼쪽 끝 X = $20, 바닥 Y = $48
        STA    <<-$0C,X                 ; 6D3C a714     두 스프라이트의 X는 같다
        STA    <$1C,X                   ; 6D3E a7881c
        STB    <<-$0A,X                 ; 6D41 e716     아래쪽 Y
        ADDB   #$10                     ; 6D43 cb10     위쪽 스프라이트는 16픽셀 위
        STB    <$1E,X                   ; 6D45 e7881e
        LDU    #anim_player             ; 6D48 cedd71   주인공 걷기 애니메이션 표
        LDB    #$00                     ; 6D4B c600     0번 = 오른쪽으로 걷기
        STB    <<-3,X                   ; 6D4D e71d     방향도 오른쪽
        JSR    anim_set                 ; 6D4F bd6679
        LDX    #obj2_on                 ; 6D52 8e2c70   객체 2 = 의자에 앉은 학생
        LDU    #room0_seat_objs         ; 6D55 ced791   교실 학생 표의 첫 항목을 그대로 가져다 쓴다
        LDA    #$0C                     ; 6D58 860c     12워드 = 객체 앞부분 24바이트
        STA    <tmp_50                  ; 6D5A 9750     반복 횟수
open_copy_student
        LDD    ,U++                     ; 6D5C ecc1     학생의 상태와 그림을 복사
        STD    ,X++                     ; 6D5E ed81
        DEC    <tmp_50                  ; 6D60 0a50
        BNE    open_copy_student        ; 6D62 26f8     24바이트를 모두 옮길 때까지
        LDX    #obj2_on                 ; 6D64 8e2c70   다시 학생 객체의 처음
        INC    ,X                       ; 6D67 6c84     +0을 하나 올려 0이 아니게 한다
        LDD    #$5843                   ; 6D69 cc5843   장면용 위치 (X $58, Y $43)
        STA    <<4,X                    ; 6D6C a704     표의 교실 좌표 대신 쓴다
        STB    <<6,X                    ; 6D6E e706
        LDX    #obj2_on2                ; 6D70 8e2c98   학생의 위쪽 스프라이트
        LEAU   <<2,U                    ; 6D73 3342     표의 교실 좌표 2바이트는 건너뛴다
        LDD    ,U++                     ; 6D75 ecc1     타일과 속성만 사용
        STD    <<8,X                    ; 6D77 ed08
        INC    ,X                       ; 6D79 6c84     위쪽 스프라이트 사용
        LDD    #$5853                   ; 6D7B cc5853   아래쪽보다 16픽셀 위
        STA    <<4,X                    ; 6D7E a704
        STB    <<6,X                    ; 6D80 e706
        LDX    #obj16_on                ; 6D82 8e2f80   객체 16 = 하트로 보이는 것
        INC    ,X                       ; 6D85 6c84
        LDD    #$9F30                   ; 6D87 cc9f30   타일 $9F, 속성 $30
        STD    <<8,X                    ; 6D8A ed08
        LDD    #$5838                   ; 6D8C cc5838   학생 의자 아래쪽 (X $58, Y $38)
        STA    <<4,X                    ; 6D8F a704
        STB    <<6,X                    ; 6D91 e706
        LDX    #obj11_on                ; 6D93 8e2e68   객체 11 = 오른쪽에 놓인 물건 (가로 32픽셀, 용도 미확인)
        INC    ,X                       ; 6D96 6c84
        LDD    #$F430                   ; 6D98 ccf430   타일 $F4, 속성 $30
        STD    <<8,X                    ; 6D9B ed08
        LDD    #$A058                   ; 6D9D cca058   왼쪽 반의 위치 (X $A0, Y $58)
        STA    <<4,X                    ; 6DA0 a704
        STB    <<6,X                    ; 6DA2 e706
        LDX    #obj11_on2               ; 6DA4 8e2e90   오른쪽 반
        INC    ,X                       ; 6DA7 6c84
        LDD    #$F430                   ; 6DA9 ccf430   같은 타일을 쓰되
        STD    <<8,X                    ; 6DAC ed08
        LDD    #$B058                   ; 6DAE ccb058   16픽셀 오른쪽에 놓는다
        STA    <<4,X                    ; 6DB1 a704
        STB    <<6,X                    ; 6DB3 e706
        LDX    #obj14_on                ; 6DB5 8e2f10   객체 14 = 학생이 비운 의자로 보임. 아직 보이지 않는다
        LDD    #$8A70                   ; 6DB8 cc8a70   타일 $8A, 속성 $70
        STD    <<8,X                    ; 6DBB ed08
        LDD    #$5843                   ; 6DBD cc5843   학생과 같은 자리
        STA    <<4,X                    ; 6DC0 a704
        STB    <<6,X                    ; 6DC2 e706
        LDA    #$50                     ; 6DC4 8650     ?대기 시간을 정하지만 $6FB2에서 다시 정하기 전에는 쓰이지 않는다
        STA    <wait_timer              ; 6DC6 9706
        INC    <game_state              ; 6DC8 0c08     다음 단계로
open_setup_done
        RTS                             ; 6DCA 39

* ---- open_walk_in: 오프닝 2단계. 주인공이 41프레임 동안 오른쪽으로 걸어 들어온다
open_walk_in
        LDX    #obj0_ix                 ; 6DCB 8e2c10
        INC    <<-$0C,X                 ; 6DCE 6c14     한 프레임에 1픽셀씩 오른쪽
        INC    <$1C,X                   ; 6DD0 6c881c   위쪽 스프라이트도 함께
        JSR    anim_step                ; 6DD3 bd6680   걷는 그림을 진행
        LDA    open_timer               ; 6DD6 b62bf0   지난 프레임 수
        INC    open_timer               ; 6DD9 7c2bf0
        CMPA   #$28                     ; 6DDC 8128     40프레임이 지났나?
        BCS    open_walk_done           ; 6DDE 250b
        LDD    #$0000                   ; 6DE0 cc0000   장면 카운터를 모두 0으로
        STD    open_timer               ; 6DE3 fd2bf0
        STD    open_repeat              ; 6DE6 fd2bf2
        INC    <game_state              ; 6DE9 0c08     학생 옆에 닿았으니 밀어내기로
open_walk_done
        RTS                             ; 6DEB 39

* ---- open_push: 오프닝 3단계. 주인공이 학생을 세 번 밀어 의자에서 떨어뜨린다
* 32프레임이 한 번의 밀기다. 끝에서 check_konami_nam(복제 방지)으로 이어진다.
open_push
        LDX    #obj0_ix                 ; 6DEC 8e2c10
        LDA    open_timer2              ; 6DEF b62bf1   밀기 한 번 안에서 지난 프레임 수
        INC    open_timer2              ; 6DF2 7c2bf1
        CMPA   #$10                     ; 6DF5 8110     16프레임째: 부딪히는 순간
        BNE    open_push_back           ; 6DF7 261e
        LDD    #$2930                   ; 6DF9 cc2930   주인공이 부딪히는 그림 (타일 $29/$21)
        STD    <<-8,X                   ; 6DFC ed18
        LDA    #$21                     ; 6DFE 8621     위쪽 타일. 속성 $30은 그대로
        STD    <$20,X                   ; 6E00 ed8820
        LDD    #$CFD2                   ; 6E03 cccfd2   학생이 밀린 그림 (타일 $CF/$D2)
        STA    obj2_tile                ; 6E06 b72c78   아래쪽
        STB    obj2_tile2               ; 6E09 f72ca0   위쪽
        INC    obj2_x                   ; 6E0C 7c2c74   학생이 1픽셀 밀려난다
        INC    obj2_x2                  ; 6E0F 7c2c9c
        JSR    snd_push_student         ; 6E12 bdbcf6   부딪히는 소리(사운드 4)
        BRA    open_push_end            ; 6E15 2052     검사로
open_push_back
        CMPA   #$20                     ; 6E17 8120     32프레임째: 물러난 자세
        BNE    open_push_end            ; 6E19 264e
        LDD    #$2B10                   ; 6E1B cc2b10   타일 $2B/$23, 속성 $10
        STD    <<-8,X                   ; 6E1E ed18
        LDA    #$23                     ; 6E20 8623     위쪽 타일
        STD    <$20,X                   ; 6E22 ed8820
        LDD    #$CEC6                   ; 6E25 cccec6   학생은 원래 앉은 그림 (타일 $CE/$C6)
        STA    obj2_tile                ; 6E28 b72c78
        STB    obj2_tile2               ; 6E2B f72ca0
        CLR    open_timer2              ; 6E2E 7f2bf1   다음 밀기를 위해 처음부터 센다
        INC    open_repeat              ; 6E31 7c2bf2   밀어낸 횟수
        LDA    open_repeat              ; 6E34 b62bf2
        CMPA   #$03                     ; 6E37 8103     세 번 밀었나?
        BNE    open_push_end            ; 6E39 262e
        LDD    #$D150                   ; 6E3B ccd150   학생이 바닥에 쓰러진 그림 (타일 $D1/$D0, 속성 $50)
        STD    obj2_tile                ; 6E3E fd2c78   왼쪽 반
        LDA    #$D0                     ; 6E41 86d0
        STD    obj2_tile2               ; 6E43 fd2ca0   오른쪽 반
        LDA    obj2_x                   ; 6E46 b62c74   의자 오른쪽으로 16픽셀 떨어진다
        ADDA   #$10                     ; 6E49 8b10     의자 폭만큼
        STA    obj2_x                   ; 6E4B b72c74
        ADDA   #$10                     ; 6E4E 8b10     누운 그림이라 두 스프라이트를 옆으로 나란히 둔다
        STA    obj2_x2                  ; 6E50 b72c9c
        LDA    obj2_y                   ; 6E53 b62c76   의자 높이만큼
        SUBA   #$08                     ; 6E56 8008     8픽셀 아래로
        STA    obj2_y                   ; 6E58 b72c76
        STA    obj2_y2                  ; 6E5B b72c9e   두 스프라이트의 높이가 같다
        INC    <game_state              ; 6E5E 0c08     다음 단계로
        LDD    #$0000                   ; 6E60 cc0000   장면 카운터 초기화
        STD    open_timer               ; 6E63 fd2bf0
        STD    open_repeat              ; 6E66 fd2bf2
open_push_end
        JSR    students_step            ; 6E69 bdc7d7   앉은 객체들의 공통 움직임 처리

* ---- check_konami_nam: 복제 방지. 화면의 "KONAMI" 가운데 N, A, M의 타일 합이 $4C인지 본다
* 다르면 데이터인 $D791(학생 초기값 표)로 뛰어 프로그램이 망가진다.
check_konami_nam
        LDX    #scr_konami_nam          ; 6E6C 8e3da2   제목 줄에서 N이 있는 칸
        LDA    ,X                       ; 6E6F a684     N의 타일 $1E
        LEAX   <$20,X                   ; 6E71 308820   오른쪽 다음 글자
        ADDA   ,X                       ; 6E74 ab84     A의 타일 $11
        ADDA   <$20,X                   ; 6E76 ab8820   M의 타일 $1D
        CMPA   #$4C                     ; 6E79 814c     $1E + $11 + $1D
        BEQ    check_nam_ok             ; 6E7B 2706     맞으면 정상 복귀
        LBSR   anim_step                ; 6E7D 17f800   틀림: 엉뚱한 객체의 애니메이션을 건드리고
        LBRA   room0_seat_objs          ; 6E80 16690e   데이터로 뛰어 폭주시킨다
check_nam_ok
        RTS                             ; 6E83 39

* ---- open_walk_to_chair: 오프닝 4단계. 빈 의자를 보이고 주인공이 X = $58까지 걸어간다
open_walk_to_chair
        INC    obj14_on                 ; 6E84 7c2f10   0이 아니면 보이므로 매 프레임 올려도 된다
        LDX    #obj0_ix                 ; 6E87 8e2c10
        LDA    <<-$0C,X                 ; 6E8A a614     주인공 X
        CMPA   #$58                     ; 6E8C 8158     의자 앞에 닿았나?
        BNE    open_chair_walk          ; 6E8E 260c
        CLR    obj2_on                  ; 6E90 7f2c70   쓰러진 학생을 없앤다
        CLR    sub0_x                   ; 6E93 7f2fbc   숨은 입력 횟수를 0으로
        CLR    secret_timer             ; 6E96 7f2fbb   숨은 문장 표시 시간도 0으로
        INC    <game_state              ; 6E99 0c08     다음 단계로
        RTS                             ; 6E9B 39
open_chair_walk
        INC    <<-$0C,X                 ; 6E9C 6c14     오른쪽으로 1픽셀
        INC    <$1C,X                   ; 6E9E 6c881c   위쪽 스프라이트도
        JSR    anim_step                ; 6EA1 bd6680   걷는 그림을 진행
        RTS                             ; 6EA4 39

* ---- open_sit: 오프닝 6단계. 주인공이 64프레임 앉아 있다가 일어서서 64프레임 머문다
* 이 129프레임 동안 숨은 입력을 센다: 1P 레버를 위로만, 2P 레버를 아래로만 놓고 START1을 누를 때마다 1.
* 정확히 4번이면 $6F1D가 숨은 문장을 띄우게 한다.
open_sit
        LDX    #obj0_ix                 ; 6EA5 8e2c10
        LDA    open_timer               ; 6EA8 b62bf0   이 단계에서 지난 프레임 수
        INC    open_timer               ; 6EAB 7c2bf0
        TSTA                            ; 6EAE 4d
        BNE    open_stand_up            ; 6EAF 261f     첫 프레임에만 앉는다
        CLR    obj14_on                 ; 6EB1 7f2f10   의자 그림을 지우고
        LDA    obj14_x                  ; 6EB4 b62f14   주인공을 의자 자리에 놓는다
        STA    <<-$0C,X                 ; 6EB7 a714     가로 위치
        STA    <$1C,X                   ; 6EB9 a7881c
        LDA    obj14_y                  ; 6EBC b62f16   의자의 높이
        STA    <<-$0A,X                 ; 6EBF a716
        ADDA   #$10                     ; 6EC1 8b10     위쪽 스프라이트는 16픽셀 위
        STA    <$1E,X                   ; 6EC3 a7881e
        LDD    #$5A52                   ; 6EC6 cc5a52   앉은 모습 (타일 $5A/$52)
        STA    <<-8,X                   ; 6EC9 a718     아래쪽
        STB    <$20,X                   ; 6ECB e78820   위쪽
        BRA    open_secret_input        ; 6ECE 2034
open_stand_up
        CMPA   #$40                     ; 6ED0 8140     64프레임째: 일어선다
        BNE    open_leave_chair         ; 6ED2 2619
        INC    obj14_on                 ; 6ED4 7c2f10   의자를 다시 보인다
        LDD    #$5848                   ; 6ED7 cc5848   의자 앞에 선 위치
        STA    <<-$0C,X                 ; 6EDA a714     가로 위치
        STB    <<-$0A,X                 ; 6EDC e716
        ADDB   #$10                     ; 6EDE cb10     위쪽 스프라이트
        STB    <$1E,X                   ; 6EE0 e7881e
        LDD    #$3E36                   ; 6EE3 cc3e36   뒤돌아 선 모습 (타일 $3E/$36, 위쪽을 볼 때의 그림)
        STA    <<-8,X                   ; 6EE6 a718
        STB    <$20,X                   ; 6EE8 e78820   위쪽 타일
        BRA    open_secret_input        ; 6EEB 2017
open_leave_chair
        CMPA   #$80                     ; 6EED 8180     128프레임째: 다시 걷기 시작
        BCS    open_secret_input        ; 6EEF 2513
        CLRB                            ; 6EF1 5f       0 = 오른쪽
        STB    <<-3,X                   ; 6EF2 e71d
        LDU    #anim_player             ; 6EF4 cedd71   주인공 애니메이션 표
        JSR    anim_set                 ; 6EF7 bd6679
        CLRA                            ; 6EFA 4f
        CLRB                            ; 6EFB 5f
        STD    open_timer               ; 6EFC fd2bf0   장면 카운터 초기화
        STD    open_repeat              ; 6EFF fd2bf2
        INC    <game_state              ; 6F02 0c08     다음 단계로
open_secret_input
        LDA    <in_system_old           ; 6F04 9634     직전 프레임에는 안 눌렸고
        COMA                            ; 6F06 43
        ANDA   <in_system               ; 6F07 9431     지금 새로 눌린 시스템 단추
        CMPA   #$08                     ; 6F09 8108     START1 하나만
        BNE    open_sit_done            ; 6F0B 260f
        LDA    <in_p1                   ; 6F0D 9632     1P 조작 장치
        CMPA   #$04                     ; 6F0F 8104     위쪽만 눌린 상태
        BNE    open_sit_done            ; 6F11 2609
        LDA    <in_p2                   ; 6F13 9633     2P 조작 장치
        CMPA   #$08                     ; 6F15 8108     아래쪽만 눌린 상태
        BNE    open_sit_done            ; 6F17 2603
        INC    sub0_x                   ; 6F19 7c2fbc   조건이 맞으면 횟수를 하나 올린다
open_sit_done
        RTS                             ; 6F1C 39

* ---- open_walk_right: 오프닝 7단계. 숨은 입력을 판정하고 오른쪽 물건까지 73프레임 걷는다
open_walk_right
        LDA    sub0_x                   ; 6F1D b62fbc   숨은 입력 횟수
        CMPA   #$04                     ; 6F20 8104     정확히 네 번일 때만
        BNE    open_walk_step           ; 6F22 2605
        LDA    #$08                     ; 6F24 8608     다음 단계에서 문장을 7프레임 보여 주고 8프레임째에 지운다
        STA    secret_timer             ; 6F26 b72fbb
open_walk_step
        LBSR   check_konami_nam         ; 6F29 17ff40   복제 방지 검사
        LDX    #obj0_ix                 ; 6F2C 8e2c10
        LDA    open_timer               ; 6F2F b62bf0
        INC    open_timer               ; 6F32 7c2bf0   지난 프레임 수
        CMPA   #$14                     ; 6F35 8114     20프레임 뒤에는
        BNE    open_walk_move           ; 6F37 2603
        CLR    obj14_on                 ; 6F39 7f2f10   의자를 치운다
open_walk_move
        INC    <<-$0C,X                 ; 6F3C 6c14     오른쪽으로 1픽셀
        INC    <$1C,X                   ; 6F3E 6c881c   위쪽 스프라이트도
        CMPA   #$48                     ; 6F41 8148     72프레임째에 도착
        BNE    open_walk_anim           ; 6F43 2623
        LDB    #$03                     ; 6F45 c603     3 = 위쪽(뒷모습)을 보는 방향
        STB    <<-3,X                   ; 6F47 e71d
        LDU    #anim_player             ; 6F49 cedd71   주인공 애니메이션 표
        JSR    anim_set                 ; 6F4C bd6679
        LDD    #$A059                   ; 6F4F cca059   하트로 보이는 것을 오른쪽 물건 자리에 놓는다
        STA    obj16_x                  ; 6F52 b72f84   X = $A0
        STB    obj16_y                  ; 6F55 f72f86   Y = $59
        LDD    #$9F30                   ; 6F58 cc9f30   타일 $9F, 속성 $30
        STD    obj16_tile               ; 6F5B fd2f88
        CLRA                            ; 6F5E 4f
        CLRB                            ; 6F5F 5f
        STD    open_timer               ; 6F60 fd2bf0   장면 카운터 초기화
        STD    open_repeat              ; 6F63 fd2bf2
        INC    <game_state              ; 6F66 0c08     다음 단계로
open_walk_anim
        JSR    anim_step                ; 6F68 bd6680   걷는 그림을 진행
        RTS                             ; 6F6B 39

* ---- open_shout: 오프닝 8단계. 주인공이 소리를 내는 몸짓을 세 번 한다 (숨은 문장도 여기서 표시)
open_shout
        JSR    secret_copyright         ; 6F6C bdbdc3   secret_timer가 있으면 "THIS SOFTWARE IS AN ORIGINAL PRODUCT OF KONAMI"
        LDX    #obj0_ix                 ; 6F6F 8e2c10
        LDA    open_timer               ; 6F72 b62bf0   한 번의 몸짓 안에서 지난 프레임 수
        INC    open_timer               ; 6F75 7c2bf0
        CMPA   #$10                     ; 6F78 8110     16프레임째
        BNE    open_shout_rest          ; 6F7A 2614
        JSR    snd_headbutt             ; 6F7C bdbd73   사운드 $1D
        LDD    #$1A12                   ; 6F7F cc1a12   몸짓 그림 (타일 $1A/$12)
        STA    <<-8,X                   ; 6F82 a718     아래쪽
        STB    <$20,X                   ; 6F84 e78820   위쪽
        LDA    #$70                     ; 6F87 8670     속성 $70
        STA    <<-7,X                   ; 6F89 a719
        STA    <$21,X                   ; 6F8B a78821   위쪽도 같은 속성
        BRA    open_shout_done          ; 6F8E 202b
open_shout_rest
        CMPA   #$20                     ; 6F90 8120     32프레임째부터
        BCS    open_shout_done          ; 6F92 2527
        LDD    #$3E36                   ; 6F94 cc3e36   다시 뒤돌아 선 모습
        STA    <<-8,X                   ; 6F97 a718     아래쪽
        STB    <$20,X                   ; 6F99 e78820
        LDA    #$30                     ; 6F9C 8630     속성 $30
        STA    <<-7,X                   ; 6F9E a719
        STA    <$21,X                   ; 6FA0 a78821   위쪽도 같은 속성
        CLR    open_timer               ; 6FA3 7f2bf0   다음 몸짓을 위해 처음부터 센다
        LDA    open_timer2              ; 6FA6 b62bf1   되풀이한 횟수
        INC    open_timer2              ; 6FA9 7c2bf1
        CMPA   #$02                     ; 6FAC 8102     세 번째였나?
        BNE    open_shout_done          ; 6FAE 260b
        LDA    #$10                     ; 6FB0 8610     마지막 단계의 대기 시간 16프레임
        STA    <wait_timer              ; 6FB2 9706
        INC    <game_state              ; 6FB4 0c08     다음 단계로
        CLRA                            ; 6FB6 4f
        CLRB                            ; 6FB7 5f
        STD    open_timer               ; 6FB8 fd2bf0   장면 카운터 초기화
open_shout_done
        RTS                             ; 6FBB 39

* ---- open_heart_rise: 오프닝 5단계와 9단계. 객체 16이 한 프레임에 3픽셀씩 떠올라 Y = $70에서 그림이 바뀐다
open_heart_rise
        LDX    #obj16_on                ; 6FBC 8e2f80   하트로 보이는 객체
        LDA    <<6,X                    ; 6FBF a606
        ADDA   #$03                     ; 6FC1 8b03     위로 3픽셀
        STA    <<6,X                    ; 6FC3 a706
        CMPA   #$70                     ; 6FC5 8170     충분히 떠올랐나?
        BCS    open_rise_done           ; 6FC7 2508
        LDD    #$A470                   ; 6FC9 cca470   타일 $A4로 바꾼다
        STD    obj16_tile               ; 6FCC fd2f88
        INC    <game_state              ; 6FCF 0c08     다음 단계로
open_rise_done
        RTS                             ; 6FD1 39

* ---- open_finish: 오프닝 10단계. 잠시 멈췄다가 다음 대기 화면(데모)으로 넘긴다
open_finish
        DEC    <wait_timer              ; 6FD2 0a06     16프레임을 기다린다
        BNE    open_finish_done         ; 6FD4 2611
        JSR    clear_objects            ; 6FD6 bd6a62   모든 객체를 없앤다
        CLRA                            ; 6FD9 4f
        CLRB                            ; 6FDA 5f
        STD    open_timer               ; 6FDB fd2bf0   장면 카운터 정리
        STA    open_repeat              ; 6FDE b72bf2
        STA    <game_state              ; 6FE1 9708     세부 단계도 처음으로
        STA    <sub_state               ; 6FE3 970b
        INC    <attract_state           ; 6FE5 0c05     다음 대기 화면으로
open_finish_done
        RTS                             ; 6FE7 39
