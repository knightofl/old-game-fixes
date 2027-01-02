* player_opening.asm - $6C5F 부터

* ---- clear_player_states: 두 플레이어의 상태 블록을 점수만 남기고 0으로 지운다
* 블록은 $2970(현재)과 $2AC0(다른 쪽)에서 $38바이트이고, 점수는 +$0C의 4바이트다.
clear_player_states
        LDA    #$06                     ; 6C5F 8606     점수 앞의 6워드($2970-$297B)
        LDX    #player_state            ; 6C61 8e2970   현재 플레이어 블록
        LDY    #other_player            ; 6C64 108e2ac0 다른 플레이어 블록
        BSR    clear_words_xy           ; 6C68 8d09
        LDA    #$14                     ; 6C6A 8614     점수 뒤의 20워드($2980-$29A7)
        LDX    #score_end               ; 6C6C 8e2980   점수 4바이트를 건너뛴 자리
        LDY    #other_rest              ; 6C6F 108e2ad0 다른 쪽도 같은 자리

* ---- clear_words_xy: X와 Y가 가리키는 두 곳을 A워드씩 0으로 채운다
clear_words_xy
        LDU    #$0000                   ; 6C73 ce0000   채울 값 0
        STU    ,X++                     ; 6C76 ef81     현재 플레이어 쪽
        STU    ,Y++                     ; 6C78 efa1     다른 플레이어 쪽
        DECA                            ; 6C7A 4a
        BNE    clear_words_xy           ; 6C7B 26f6     남은 워드가 있으면 되풀이
        RTS                             ; 6C7D 39

* ---- next_player: 상대 플레이어로 차례를 넘기고 게임 진행을 준비 단계로 되돌린다
next_player
        JSR    swap_player_states       ; 6C7E bd6c91   상태 블록을 통째로 맞바꾼다
        LDA    <cur_player              ; 6C81 961e     0과 1을 번갈아 고른다
        INCA                            ; 6C83 4c
        ANDA   #$01                     ; 6C84 8401     1P와 2P 두 값만
        STA    <cur_player              ; 6C86 971e
        LDA    #$01                     ; 6C88 8601     game_state 1부터 다시 시작
        STA    <game_state              ; 6C8A 9708     게임 준비 단계로
        CLR    <sub_state               ; 6C8C 0f0b     안쪽 단계도 처음으로
        CLR    <sub_state2              ; 6C8E 0f0e
        RTS                             ; 6C90 39

* ---- swap_player_states: 현재 플레이어와 다른 플레이어의 상태 블록 $38바이트를 맞바꾼다
* 현재 블록을 스택에 쌓아 두고, 다른 블록을 복사한 뒤, 스택에서 꺼내 다른 블록 자리에 넣는다.
swap_player_states
        LDB    #$07                     ; 6C91 c607     8바이트씩 7번 = $38바이트
        LDU    #player_state            ; 6C93 ce2970   현재 블록의 처음부터 읽는다
swap_push
        PULU   X,Y                      ; 6C96 3730     4바이트를 읽어
        PSHS   Y,X                      ; 6C98 3430     스택에 보관
        PULU   X,Y                      ; 6C9A 3730     이어지는 4바이트도
        PSHS   Y,X                      ; 6C9C 3430
        DECB                            ; 6C9E 5a
        BNE    swap_push                ; 6C9F 26f5     7번 되풀이
        LDX    #other_player            ; 6CA1 8e2ac0   다른 쪽 블록을
        LDY    #player_state            ; 6CA4 108e2970 현재 블록 자리로 옮긴다
swap_copy
        LDD    ,X++                     ; 6CA8 ec81     2바이트씩 복사
        STD    ,Y++                     ; 6CAA eda1
        CMPY   #$29A8                   ; 6CAC 108c29a8 $29A8 = 현재 블록의 끝
        BNE    swap_copy                ; 6CB0 26f6     끝까지
        LDU    #other_end               ; 6CB2 ce2af8   나중에 쌓은 것이 먼저 나오므로 끝에서부터 채운다
        LDB    #$07                     ; 6CB5 c607     역시 8바이트씩 7번
swap_pop
        PULS   X,Y                      ; 6CB7 3530     스택에 둔 옛 현재 블록을
        PSHU   Y,X                      ; 6CB9 3630     다른 쪽 블록에 뒤에서부터 쓴다
        PULS   X,Y                      ; 6CBB 3530
        PSHU   Y,X                      ; 6CBD 3630
        DECB                            ; 6CBF 5a
        BNE    swap_pop                 ; 6CC0 26f5     7번 되풀이
        RTS                             ; 6CC2 39

* ---- read_player_input: 현재 플레이어의 조작 값을 pad에 넣는다. 데모에서는 녹화된 입력을 쓴다
read_player_input
        TST    <game_active             ; 6CC3 0d20     크레딧을 넣은 게임인가?
        BEQ    read_demo_pad            ; 6CC5 271d     아니면 데모 입력
        LDA    <pad                     ; 6CC7 9639     눌린 순간을 알아내려고 직전 값을 남긴다
        STA    <pad_old                 ; 6CC9 973a
        LDA    IO_DSW3                  ; 6CCB b62403   DSW3 비트 1 = 조작 장치가 1조인지 2조인지
        ANDA   #$02                     ; 6CCE 8402
        BEQ    read_own_pad             ; 6CD0 2704     0이면 플레이어마다 자기 조작 장치
        TST    <cocktail_mode           ; 6CD2 0d42     테이블형이면
        BEQ    read_pad_p1              ; 6CD4 2704     1P 쪽 하나만 읽는다
read_own_pad
        TST    <cur_player              ; 6CD6 0d1e     2P 차례인가?
        BNE    read_pad_p2              ; 6CD8 2605
read_pad_p1
        LDA    <in_p1                   ; 6CDA 9632     1P 조작 장치
        STA    <pad                     ; 6CDC 9739
        RTS                             ; 6CDE 39
read_pad_p2
        LDA    <in_p2                   ; 6CDF 9633     2P 조작 장치
        STA    <pad                     ; 6CE1 9739
        RTS                             ; 6CE3 39
read_demo_pad
        LDA    <pad                     ; 6CE4 9639     데모도 직전 값을 남긴다
        STA    <pad_old                 ; 6CE6 973a
        LDU    <demo_ptr                ; 6CE8 de3c     데모 데이터는 (입력, 프레임 수) 쌍의 열
        DEC    <demo_timer              ; 6CEA 0a3b     지금 입력을 유지할 시간이 남았으면
        BNE    read_pad_done            ; 6CEC 2608     그대로 둔다
        LDD    ,U++                     ; 6CEE ecc1     다음 쌍을 읽는다
        STA    <pad                     ; 6CF0 9739     새 입력
        STB    <demo_timer              ; 6CF2 d73b     유지할 프레임 수
        STU    <demo_ptr                ; 6CF4 df3c     다음에 읽을 위치
read_pad_done
        RTS                             ; 6CF6 39

* ---- open_clear: 오프닝 장면 0단계. 객체를 없애고 화면 지우기를 요청한다
* 오프닝은 attract_state 2에서 game_state를 색인으로 $CFBE 표의 11단계를 차례로 실행한다(매 프레임 한 번).
* 내용: 주인공이 걸어와 의자의 학생을 밀어내고 앉았다가, 오른쪽으로 가서 하트로 보이는 것(타일 $9F)을 얻는다.
open_clear
        TST    <task_busy               ; 6CF7 0d6a     앞의 화면 지우기가 끝날 때까지 기다린다
        BNE    open_clear_done          ; 6CF9 260d
        JSR    clear_objects            ; 6CFB bd6a4d   모든 객체를 없앤다
        INC    <task_busy               ; 6CFE 0c6a     지우기 작업이 진행 중임을 표시
        LDD    #$00C0                   ; 6D00 cc00c0   작업 0: 색 $C0으로 화면 지우기
        JSR    post_task                ; 6D03 bd6643
        INC    <game_state              ; 6D06 0c08     다음 단계로
open_clear_done
        RTS                             ; 6D08 39

* ---- open_setup: 오프닝 1단계. 글자를 요청하고 등장하는 객체를 늘어놓는다
open_setup
        TST    <task_busy               ; 6D09 0d6a     화면이 다 지워졌나?
        LBNE   open_setup_done          ; 6D0B 102600a6
        CLRA                            ; 6D0F 4f
        STA    IO_PALBANK               ; 6D10 b72200   팔레트 뱅크 0
        JSR    draw_attract_pics        ; 6D13 bd7bac   장면에 쓸 배경 그림
        LDX    #story_tasks             ; 6D16 8eced8   색, 메시지 7과 $0A(저작권), 크레딧 표시 작업
        JSR    post_task_list           ; 6D19 bd6656
        LDX    #obj0_ix                 ; 6D1C 8e2c10   주인공 (X는 객체 시작 + $10)
        INC    <<-$10,X                 ; 6D1F 6c10     아래쪽 스프라이트 사용
        INC    <$18,X                   ; 6D21 6c8818   위쪽 스프라이트 사용
        LDD    #$2048                   ; 6D24 cc2048   왼쪽 끝 X = $20, 바닥 Y = $48
        STA    <<-$0C,X                 ; 6D27 a714     두 스프라이트의 X는 같다
        STA    <$1C,X                   ; 6D29 a7881c
        STB    <<-$0A,X                 ; 6D2C e716     아래쪽 Y
        ADDB   #$10                     ; 6D2E cb10     위쪽 스프라이트는 16픽셀 위
        STB    <$1E,X                   ; 6D30 e7881e
        LDU    #anim_player             ; 6D33 cedbdd   주인공 걷기 애니메이션 표
        LDB    #$00                     ; 6D36 c600     0번 = 오른쪽으로 걷기
        STB    <<-3,X                   ; 6D38 e71d     방향도 오른쪽
        JSR    anim_set                 ; 6D3A bd6660
        LDX    #obj2_on                 ; 6D3D 8e2c70   객체 2 = 의자에 앉은 학생
        LDU    #room0_seat_objs         ; 6D40 ced613   교실 학생 표의 첫 항목을 그대로 가져다 쓴다
        LDA    #$0C                     ; 6D43 860c     12워드 = 객체 앞부분 24바이트
        STA    <tmp_50                  ; 6D45 9750     반복 횟수
open_copy_student
        LDD    ,U++                     ; 6D47 ecc1     학생의 상태와 그림을 복사
        STD    ,X++                     ; 6D49 ed81
        DEC    <tmp_50                  ; 6D4B 0a50
        BNE    open_copy_student        ; 6D4D 26f8     24바이트를 모두 옮길 때까지
        LDX    #obj2_on                 ; 6D4F 8e2c70   다시 학생 객체의 처음
        INC    ,X                       ; 6D52 6c84     +0을 하나 올려 0이 아니게 한다
        LDD    #$5843                   ; 6D54 cc5843   장면용 위치 (X $58, Y $43)
        STA    <<4,X                    ; 6D57 a704     표의 교실 좌표 대신 쓴다
        STB    <<6,X                    ; 6D59 e706
        LDX    #obj2_on2                ; 6D5B 8e2c98   학생의 위쪽 스프라이트
        LEAU   <<2,U                    ; 6D5E 3342     표의 교실 좌표 2바이트는 건너뛴다
        LDD    ,U++                     ; 6D60 ecc1     타일과 속성만 사용
        STD    <<8,X                    ; 6D62 ed08
        INC    ,X                       ; 6D64 6c84     위쪽 스프라이트 사용
        LDD    #$5853                   ; 6D66 cc5853   아래쪽보다 16픽셀 위
        STA    <<4,X                    ; 6D69 a704
        STB    <<6,X                    ; 6D6B e706
        LDX    #obj16_on                ; 6D6D 8e2f80   객체 16 = 하트로 보이는 것
        INC    ,X                       ; 6D70 6c84
        LDD    #$9F30                   ; 6D72 cc9f30   타일 $9F, 속성 $30
        STD    <<8,X                    ; 6D75 ed08
        LDD    #$5838                   ; 6D77 cc5838   학생 의자 아래쪽 (X $58, Y $38)
        STA    <<4,X                    ; 6D7A a704
        STB    <<6,X                    ; 6D7C e706
        LDX    #obj11_on                ; 6D7E 8e2e68   객체 11 = 오른쪽에 놓인 물건 (가로 32픽셀, 용도 미확인)
        INC    ,X                       ; 6D81 6c84
        LDD    #$F430                   ; 6D83 ccf430   타일 $F4, 속성 $30
        STD    <<8,X                    ; 6D86 ed08
        LDD    #$A058                   ; 6D88 cca058   왼쪽 반의 위치 (X $A0, Y $58)
        STA    <<4,X                    ; 6D8B a704
        STB    <<6,X                    ; 6D8D e706
        LDX    #obj11_on2               ; 6D8F 8e2e90   오른쪽 반
        INC    ,X                       ; 6D92 6c84
        LDD    #$F430                   ; 6D94 ccf430   같은 타일을 쓰되
        STD    <<8,X                    ; 6D97 ed08
        LDD    #$B058                   ; 6D99 ccb058   16픽셀 오른쪽에 놓는다
        STA    <<4,X                    ; 6D9C a704
        STB    <<6,X                    ; 6D9E e706
        LDX    #obj14_on                ; 6DA0 8e2f10   객체 14 = 학생이 비운 의자로 보임. 아직 보이지 않는다
        LDD    #$8A70                   ; 6DA3 cc8a70   타일 $8A, 속성 $70
        STD    <<8,X                    ; 6DA6 ed08
        LDD    #$5843                   ; 6DA8 cc5843   학생과 같은 자리
        STA    <<4,X                    ; 6DAB a704
        STB    <<6,X                    ; 6DAD e706
        LDA    #$50                     ; 6DAF 8650     ?대기 시간을 정하지만 $6F9D에서 다시 정하기 전에는 쓰이지 않는다
        STA    <wait_timer              ; 6DB1 9706
        INC    <game_state              ; 6DB3 0c08     다음 단계로
open_setup_done
        RTS                             ; 6DB5 39

* ---- open_walk_in: 오프닝 2단계. 주인공이 41프레임 동안 오른쪽으로 걸어 들어온다
open_walk_in
        LDX    #obj0_ix                 ; 6DB6 8e2c10
        INC    <<-$0C,X                 ; 6DB9 6c14     한 프레임에 1픽셀씩 오른쪽
        INC    <$1C,X                   ; 6DBB 6c881c   위쪽 스프라이트도 함께
        JSR    anim_step                ; 6DBE bd6667   걷는 그림을 진행
        LDA    open_timer               ; 6DC1 b62bf0   지난 프레임 수
        INC    open_timer               ; 6DC4 7c2bf0
        CMPA   #$28                     ; 6DC7 8128     40프레임이 지났나?
        BCS    open_walk_done           ; 6DC9 250b
        LDD    #$0000                   ; 6DCB cc0000   장면 카운터를 모두 0으로
        STD    open_timer               ; 6DCE fd2bf0
        STD    open_repeat              ; 6DD1 fd2bf2
        INC    <game_state              ; 6DD4 0c08     학생 옆에 닿았으니 밀어내기로
open_walk_done
        RTS                             ; 6DD6 39

* ---- open_push: 오프닝 3단계. 주인공이 학생을 세 번 밀어 의자에서 떨어뜨린다
* 32프레임이 한 번의 밀기다. 끝에서 check_konami_nam(복제 방지)으로 이어진다.
open_push
        LDX    #obj0_ix                 ; 6DD7 8e2c10
        LDA    open_timer2              ; 6DDA b62bf1   밀기 한 번 안에서 지난 프레임 수
        INC    open_timer2              ; 6DDD 7c2bf1
        CMPA   #$10                     ; 6DE0 8110     16프레임째: 부딪히는 순간
        BNE    open_push_back           ; 6DE2 261e
        LDD    #$2930                   ; 6DE4 cc2930   주인공이 부딪히는 그림 (타일 $29/$21)
        STD    <<-8,X                   ; 6DE7 ed18
        LDA    #$21                     ; 6DE9 8621     위쪽 타일. 속성 $30은 그대로
        STD    <$20,X                   ; 6DEB ed8820
        LDD    #$CFD2                   ; 6DEE cccfd2   학생이 밀린 그림 (타일 $CF/$D2)
        STA    obj2_tile                ; 6DF1 b72c78   아래쪽
        STB    obj2_tile2               ; 6DF4 f72ca0   위쪽
        INC    obj2_x                   ; 6DF7 7c2c74   학생이 1픽셀 밀려난다
        INC    obj2_x2                  ; 6DFA 7c2c9c
        JSR    snd_push_student         ; 6DFD bdbcd0   부딪히는 소리(사운드 4)
        BRA    open_push_end            ; 6E00 2052     검사로
open_push_back
        CMPA   #$20                     ; 6E02 8120     32프레임째: 물러난 자세
        BNE    open_push_end            ; 6E04 264e
        LDD    #$2B10                   ; 6E06 cc2b10   타일 $2B/$23, 속성 $10
        STD    <<-8,X                   ; 6E09 ed18
        LDA    #$23                     ; 6E0B 8623     위쪽 타일
        STD    <$20,X                   ; 6E0D ed8820
        LDD    #$CEC6                   ; 6E10 cccec6   학생은 원래 앉은 그림 (타일 $CE/$C6)
        STA    obj2_tile                ; 6E13 b72c78
        STB    obj2_tile2               ; 6E16 f72ca0
        CLR    open_timer2              ; 6E19 7f2bf1   다음 밀기를 위해 처음부터 센다
        INC    open_repeat              ; 6E1C 7c2bf2   밀어낸 횟수
        LDA    open_repeat              ; 6E1F b62bf2
        CMPA   #$03                     ; 6E22 8103     세 번 밀었나?
        BNE    open_push_end            ; 6E24 262e
        LDD    #$D150                   ; 6E26 ccd150   학생이 바닥에 쓰러진 그림 (타일 $D1/$D0, 속성 $50)
        STD    obj2_tile                ; 6E29 fd2c78   왼쪽 반
        LDA    #$D0                     ; 6E2C 86d0
        STD    obj2_tile2               ; 6E2E fd2ca0   오른쪽 반
        LDA    obj2_x                   ; 6E31 b62c74   의자 오른쪽으로 16픽셀 떨어진다
        ADDA   #$10                     ; 6E34 8b10     의자 폭만큼
        STA    obj2_x                   ; 6E36 b72c74
        ADDA   #$10                     ; 6E39 8b10     누운 그림이라 두 스프라이트를 옆으로 나란히 둔다
        STA    obj2_x2                  ; 6E3B b72c9c
        LDA    obj2_y                   ; 6E3E b62c76   의자 높이만큼
        SUBA   #$08                     ; 6E41 8008     8픽셀 아래로
        STA    obj2_y                   ; 6E43 b72c76
        STA    obj2_y2                  ; 6E46 b72c9e   두 스프라이트의 높이가 같다
        INC    <game_state              ; 6E49 0c08     다음 단계로
        LDD    #$0000                   ; 6E4B cc0000   장면 카운터 초기화
        STD    open_timer               ; 6E4E fd2bf0
        STD    open_repeat              ; 6E51 fd2bf2
open_push_end
        JSR    students_step            ; 6E54 bdc6ab   앉은 객체들의 공통 움직임 처리

* ---- check_konami_nam: 복제 방지. 화면의 "KONAMI" 가운데 N, A, M의 타일 합이 $4C인지 본다
* 다르면 데이터인 $D613(학생 초기값 표)로 뛰어 프로그램이 망가진다.
check_konami_nam
        LDX    #scr_konami_nam          ; 6E57 8e3da2   제목 줄에서 N이 있는 칸
        LDA    ,X                       ; 6E5A a684     N의 타일 $1E
        LEAX   <$20,X                   ; 6E5C 308820   오른쪽 다음 글자
        ADDA   ,X                       ; 6E5F ab84     A의 타일 $11
        ADDA   <$20,X                   ; 6E61 ab8820   M의 타일 $1D
        CMPA   #$4C                     ; 6E64 814c     $1E + $11 + $1D
        BEQ    check_nam_ok             ; 6E66 2706     맞으면 정상 복귀
        LBSR   anim_step                ; 6E68 17f7fc   틀림: 엉뚱한 객체의 애니메이션을 건드리고
        LBRA   room0_seat_objs          ; 6E6B 1667a5   데이터로 뛰어 폭주시킨다
check_nam_ok
        RTS                             ; 6E6E 39

* ---- open_walk_to_chair: 오프닝 4단계. 빈 의자를 보이고 주인공이 X = $58까지 걸어간다
open_walk_to_chair
        INC    obj14_on                 ; 6E6F 7c2f10   0이 아니면 보이므로 매 프레임 올려도 된다
        LDX    #obj0_ix                 ; 6E72 8e2c10
        LDA    <<-$0C,X                 ; 6E75 a614     주인공 X
        CMPA   #$58                     ; 6E77 8158     의자 앞에 닿았나?
        BNE    open_chair_walk          ; 6E79 260c
        CLR    obj2_on                  ; 6E7B 7f2c70   쓰러진 학생을 없앤다
        CLR    sub0_x                   ; 6E7E 7f2fbc   숨은 입력 횟수를 0으로
        CLR    secret_timer             ; 6E81 7f2fbb   숨은 문장 표시 시간도 0으로
        INC    <game_state              ; 6E84 0c08     다음 단계로
        RTS                             ; 6E86 39
open_chair_walk
        INC    <<-$0C,X                 ; 6E87 6c14     오른쪽으로 1픽셀
        INC    <$1C,X                   ; 6E89 6c881c   위쪽 스프라이트도
        JSR    anim_step                ; 6E8C bd6667   걷는 그림을 진행
        RTS                             ; 6E8F 39

* ---- open_sit: 오프닝 6단계. 주인공이 64프레임 앉아 있다가 일어서서 64프레임 머문다
* 이 129프레임 동안 숨은 입력을 센다: 1P 레버를 위로만, 2P 레버를 아래로만 놓고 START1을 누를 때마다 1.
* 정확히 4번이면 $6F08가 숨은 문장을 띄우게 한다.
open_sit
        LDX    #obj0_ix                 ; 6E90 8e2c10
        LDA    open_timer               ; 6E93 b62bf0   이 단계에서 지난 프레임 수
        INC    open_timer               ; 6E96 7c2bf0
        TSTA                            ; 6E99 4d
        BNE    open_stand_up            ; 6E9A 261f     첫 프레임에만 앉는다
        CLR    obj14_on                 ; 6E9C 7f2f10   의자 그림을 지우고
        LDA    obj14_x                  ; 6E9F b62f14   주인공을 의자 자리에 놓는다
        STA    <<-$0C,X                 ; 6EA2 a714     가로 위치
        STA    <$1C,X                   ; 6EA4 a7881c
        LDA    obj14_y                  ; 6EA7 b62f16   의자의 높이
        STA    <<-$0A,X                 ; 6EAA a716
        ADDA   #$10                     ; 6EAC 8b10     위쪽 스프라이트는 16픽셀 위
        STA    <$1E,X                   ; 6EAE a7881e
        LDD    #$5A52                   ; 6EB1 cc5a52   앉은 모습 (타일 $5A/$52)
        STA    <<-8,X                   ; 6EB4 a718     아래쪽
        STB    <$20,X                   ; 6EB6 e78820   위쪽
        BRA    open_secret_input        ; 6EB9 2034
open_stand_up
        CMPA   #$40                     ; 6EBB 8140     64프레임째: 일어선다
        BNE    open_leave_chair         ; 6EBD 2619
        INC    obj14_on                 ; 6EBF 7c2f10   의자를 다시 보인다
        LDD    #$5848                   ; 6EC2 cc5848   의자 앞에 선 위치
        STA    <<-$0C,X                 ; 6EC5 a714     가로 위치
        STB    <<-$0A,X                 ; 6EC7 e716
        ADDB   #$10                     ; 6EC9 cb10     위쪽 스프라이트
        STB    <$1E,X                   ; 6ECB e7881e
        LDD    #$3E36                   ; 6ECE cc3e36   뒤돌아 선 모습 (타일 $3E/$36, 위쪽을 볼 때의 그림)
        STA    <<-8,X                   ; 6ED1 a718
        STB    <$20,X                   ; 6ED3 e78820   위쪽 타일
        BRA    open_secret_input        ; 6ED6 2017
open_leave_chair
        CMPA   #$80                     ; 6ED8 8180     128프레임째: 다시 걷기 시작
        BCS    open_secret_input        ; 6EDA 2513
        CLRB                            ; 6EDC 5f       0 = 오른쪽
        STB    <<-3,X                   ; 6EDD e71d
        LDU    #anim_player             ; 6EDF cedbdd   주인공 애니메이션 표
        JSR    anim_set                 ; 6EE2 bd6660
        CLRA                            ; 6EE5 4f
        CLRB                            ; 6EE6 5f
        STD    open_timer               ; 6EE7 fd2bf0   장면 카운터 초기화
        STD    open_repeat              ; 6EEA fd2bf2
        INC    <game_state              ; 6EED 0c08     다음 단계로
open_secret_input
        LDA    <in_system_old           ; 6EEF 9634     직전 프레임에는 안 눌렸고
        COMA                            ; 6EF1 43
        ANDA   <in_system               ; 6EF2 9431     지금 새로 눌린 시스템 단추
        CMPA   #$08                     ; 6EF4 8108     START1 하나만
        BNE    open_sit_done            ; 6EF6 260f
        LDA    <in_p1                   ; 6EF8 9632     1P 조작 장치
        CMPA   #$04                     ; 6EFA 8104     위쪽만 눌린 상태
        BNE    open_sit_done            ; 6EFC 2609
        LDA    <in_p2                   ; 6EFE 9633     2P 조작 장치
        CMPA   #$08                     ; 6F00 8108     아래쪽만 눌린 상태
        BNE    open_sit_done            ; 6F02 2603
        INC    sub0_x                   ; 6F04 7c2fbc   조건이 맞으면 횟수를 하나 올린다
open_sit_done
        RTS                             ; 6F07 39

* ---- open_walk_right: 오프닝 7단계. 숨은 입력을 판정하고 오른쪽 물건까지 73프레임 걷는다
open_walk_right
        LDA    sub0_x                   ; 6F08 b62fbc   숨은 입력 횟수
        CMPA   #$04                     ; 6F0B 8104     정확히 네 번일 때만
        BNE    open_walk_step           ; 6F0D 2605
        LDA    #$08                     ; 6F0F 8608     다음 단계에서 문장을 7프레임 보여 주고 8프레임째에 지운다
        STA    secret_timer             ; 6F11 b72fbb
open_walk_step
        LBSR   check_konami_nam         ; 6F14 17ff40   복제 방지 검사
        LDX    #obj0_ix                 ; 6F17 8e2c10
        LDA    open_timer               ; 6F1A b62bf0
        INC    open_timer               ; 6F1D 7c2bf0   지난 프레임 수
        CMPA   #$14                     ; 6F20 8114     20프레임 뒤에는
        BNE    open_walk_move           ; 6F22 2603
        CLR    obj14_on                 ; 6F24 7f2f10   의자를 치운다
open_walk_move
        INC    <<-$0C,X                 ; 6F27 6c14     오른쪽으로 1픽셀
        INC    <$1C,X                   ; 6F29 6c881c   위쪽 스프라이트도
        CMPA   #$48                     ; 6F2C 8148     72프레임째에 도착
        BNE    open_walk_anim           ; 6F2E 2623
        LDB    #$03                     ; 6F30 c603     3 = 위쪽(뒷모습)을 보는 방향
        STB    <<-3,X                   ; 6F32 e71d
        LDU    #anim_player             ; 6F34 cedbdd   주인공 애니메이션 표
        JSR    anim_set                 ; 6F37 bd6660
        LDD    #$A059                   ; 6F3A cca059   하트로 보이는 것을 오른쪽 물건 자리에 놓는다
        STA    obj16_x                  ; 6F3D b72f84   X = $A0
        STB    obj16_y                  ; 6F40 f72f86   Y = $59
        LDD    #$9F30                   ; 6F43 cc9f30   타일 $9F, 속성 $30
        STD    obj16_tile               ; 6F46 fd2f88
        CLRA                            ; 6F49 4f
        CLRB                            ; 6F4A 5f
        STD    open_timer               ; 6F4B fd2bf0   장면 카운터 초기화
        STD    open_repeat              ; 6F4E fd2bf2
        INC    <game_state              ; 6F51 0c08     다음 단계로
open_walk_anim
        JSR    anim_step                ; 6F53 bd6667   걷는 그림을 진행
        RTS                             ; 6F56 39

* ---- open_shout: 오프닝 8단계. 주인공이 소리를 내는 몸짓을 세 번 한다 (숨은 문장도 여기서 표시)
open_shout
        JSR    secret_copyright         ; 6F57 bdbd98   secret_timer가 있으면 "THIS SOFTWARE IS AN ORIGINAL PRODUCT OF KONAMI"
        LDX    #obj0_ix                 ; 6F5A 8e2c10
        LDA    open_timer               ; 6F5D b62bf0   한 번의 몸짓 안에서 지난 프레임 수
        INC    open_timer               ; 6F60 7c2bf0
        CMPA   #$10                     ; 6F63 8110     16프레임째
        BNE    open_shout_rest          ; 6F65 2614
        JSR    snd_shout                ; 6F67 bdbd4d   사운드 $1D
        LDD    #$1A12                   ; 6F6A cc1a12   몸짓 그림 (타일 $1A/$12)
        STA    <<-8,X                   ; 6F6D a718     아래쪽
        STB    <$20,X                   ; 6F6F e78820   위쪽
        LDA    #$70                     ; 6F72 8670     속성 $70
        STA    <<-7,X                   ; 6F74 a719
        STA    <$21,X                   ; 6F76 a78821   위쪽도 같은 속성
        BRA    open_shout_done          ; 6F79 202b
open_shout_rest
        CMPA   #$20                     ; 6F7B 8120     32프레임째부터
        BCS    open_shout_done          ; 6F7D 2527
        LDD    #$3E36                   ; 6F7F cc3e36   다시 뒤돌아 선 모습
        STA    <<-8,X                   ; 6F82 a718     아래쪽
        STB    <$20,X                   ; 6F84 e78820
        LDA    #$30                     ; 6F87 8630     속성 $30
        STA    <<-7,X                   ; 6F89 a719
        STA    <$21,X                   ; 6F8B a78821   위쪽도 같은 속성
        CLR    open_timer               ; 6F8E 7f2bf0   다음 몸짓을 위해 처음부터 센다
        LDA    open_timer2              ; 6F91 b62bf1   되풀이한 횟수
        INC    open_timer2              ; 6F94 7c2bf1
        CMPA   #$02                     ; 6F97 8102     세 번째였나?
        BNE    open_shout_done          ; 6F99 260b
        LDA    #$10                     ; 6F9B 8610     마지막 단계의 대기 시간 16프레임
        STA    <wait_timer              ; 6F9D 9706
        INC    <game_state              ; 6F9F 0c08     다음 단계로
        CLRA                            ; 6FA1 4f
        CLRB                            ; 6FA2 5f
        STD    open_timer               ; 6FA3 fd2bf0   장면 카운터 초기화
open_shout_done
        RTS                             ; 6FA6 39

* ---- open_heart_rise: 오프닝 5단계와 9단계. 객체 16이 한 프레임에 3픽셀씩 떠올라 Y = $70에서 그림이 바뀐다
open_heart_rise
        LDX    #obj16_on                ; 6FA7 8e2f80   하트로 보이는 객체
        LDA    <<6,X                    ; 6FAA a606
        ADDA   #$03                     ; 6FAC 8b03     위로 3픽셀
        STA    <<6,X                    ; 6FAE a706
        CMPA   #$70                     ; 6FB0 8170     충분히 떠올랐나?
        BCS    open_rise_done           ; 6FB2 2508
        LDD    #$A470                   ; 6FB4 cca470   타일 $A4로 바꾼다
        STD    obj16_tile               ; 6FB7 fd2f88
        INC    <game_state              ; 6FBA 0c08     다음 단계로
open_rise_done
        RTS                             ; 6FBC 39

* ---- open_finish: 오프닝 10단계. 잠시 멈췄다가 다음 대기 화면(데모)으로 넘긴다
open_finish
        DEC    <wait_timer              ; 6FBD 0a06     16프레임을 기다린다
        BNE    open_finish_done         ; 6FBF 2611
        JSR    clear_objects            ; 6FC1 bd6a4d   모든 객체를 없앤다
        CLRA                            ; 6FC4 4f
        CLRB                            ; 6FC5 5f
        STD    open_timer               ; 6FC6 fd2bf0   장면 카운터 정리
        STA    open_repeat              ; 6FC9 b72bf2
        STA    <game_state              ; 6FCC 9708     세부 단계도 처음으로
        STA    <sub_state               ; 6FCE 970b
        INC    <attract_state           ; 6FD0 0c05     다음 대기 화면으로
open_finish_done
        RTS                             ; 6FD2 39
