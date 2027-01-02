* enemy_rooms.asm - $ADA4 부터

* ---- step_students: 객체 2-10의 애니메이션을 한 단계 진행 (방 0)
step_students
        LDX    #obj2_ix                 ; ADA4 8e2c80   객체 2부터
        LDA    #$09                     ; ADA7 8609     아홉 명

* ---- step_objs: X부터 A개 객체의 애니메이션 진행. +$23이 0이 아닌 객체는 건너뛴다
step_objs
        STA    <tmp_50                  ; ADA9 9750
step_objs_loop
        TST    <<-$10,X                 ; ADAB 6d10     쓰지 않는 객체
        BEQ    step_objs_next           ; ADAD 2708
        TST    <$13,X                   ; ADAF 6d8813   ? +$23 = 멈춰 있는 시간 등, 0이 아니면 그림을 그대로 둔다
        BNE    step_objs_next           ; ADB2 2603
        JSR    anim_step                ; ADB4 bd6680   그림 한 단계
step_objs_next
        LEAX   <$38,X                   ; ADB7 308838   다음 객체($38바이트)
        DEC    <tmp_50                  ; ADBA 0a50
        BNE    step_objs_loop           ; ADBC 26ed
        RTS                             ; ADBE 39

* ---- level_param: 난이도에 맞는 값을 표에서 읽는다
* 입력 Y = 포인터 표, B = 항목 번호. 색인 = 현재 난이도($2974) / 2 + 항목별 보정($31E2+B), 최대 15. 결과 B.
level_param
        LSLB                            ; ADBF 58
        LDY    B,Y                      ; ADC0 10aea5   항목별 16바이트 표
        LDA    <chase_level             ; ADC3 9674     시간이 지나면 올라가는 난이도
        LSRA                            ; ADC5 44       두 단계마다 표 한 칸
        LDU    #stage_timer_end         ; ADC6 ce31e2   $31E2부터의 항목별 보정값
        LSRB                            ; ADC9 54
        ADDA   B,U                      ; ADCA abc5     항목별 보정(홀수 난이도면 일부 항목이 1)
        CMPA   #$10                     ; ADCC 8110     표의 마지막 칸을 넘지 않게
        BCS    level_param_get          ; ADCE 2502
        LDA    #$0F                     ; ADD0 860f     최대 난이도로 고정
level_param_get
        LDB    A,Y                      ; ADD2 e6a6     결과
        RTS                             ; ADD4 39

* ---- room1_enemies: 방 1(복도)의 적. 객체 2/3의 투척, 추적자 obj1, 추적자 obj13
room1_enemies
        JSR    hall_thrower             ; ADD5 bdb864   문에서 나타나 던지는 적(객체 2, 3)
        LDX    #obj1_ix                 ; ADD8 8e2c48
        LDU    #room1_enter_tbl         ; ADDB cef201   추적자 1: 문에서 나오는 단계별 처리
        LDA    <enter_step              ; ADDE 9686     등장 단계
        LSLA                            ; ADE0 48
        JSR    [A,U]                    ; ADE1 add6
        TST    obj13_frozen             ; ADE3 7d2ef1   연출로 멈춰 있는 동안은 추적자 2도 쉰다
        BNE    room1_done               ; ADE6 260b
        JMP    corridor1_obj13          ; ADE8 7eb6b0   추적자 2

* ---- room1_obj1: 방 1에서 평상시의 obj1
room1_obj1
        TST    obj1_frozen              ; ADEB 7d2c51   멈춤 표시
        BNE    room1_done               ; ADEE 2603
        JSR    corridor1_obj1           ; ADF0 bdb42b   복도 추적
room1_done
        RTS                             ; ADF3 39

* ---- room2_enemies: 방 2의 적. 순찰하다 쫓는 obj13, 춤추는 객체 3-11, 문에서 나온 obj1
room2_enemies
        BSR    room2_patrol             ; ADF4 8d70     순찰자
        BSR    room2_dancers            ; ADF6 8d24     춤추는 무리와 애니메이션
        LDX    #obj1_ix                 ; ADF8 8e2c48
        LDU    #room2_enter_tbl         ; ADFB cef20b   obj1의 단계별 처리
        LDA    <enter_step              ; ADFE 9686     등장 단계
        LSLA                            ; AE00 48
        JMP    [A,U]                    ; AE01 6ed6

* ---- room2_obj1: 방 2에서 평상시의 obj1. 장애물을 돌아 주인공을 쫓는다
room2_obj1
        LDX    #obj1_ix                 ; AE03 8e2c48
        LDA    <<-$10,X                 ; AE06 a610     사용 중인가
        BEQ    enemy_idle               ; AE08 2724     아직 나오지 않음
        LDA    <<-$0F,X                 ; AE0A a611
        CMPA   #$0A                     ; AE0C 810a     쓰러진 상태인가
        LBEQ   enemy_down               ; AE0E 10270206 일어나기 처리
        LDA    <$12,X                   ; AE12 a68812   +$22 비트 0 = 박치기를 맞아 비틀거리는 중
        BITA   #$01                     ; AE15 8501
        BNE    enemy_idle               ; AE17 2615     비틀거리면 제자리
        JMP    chase_step               ; AE19 7ea8d3   주인공 추적(6프레임마다 방향 결정)

* ---- room2_dancers: 춤추는 객체의 이동과 애니메이션
room2_dancers
        JSR    dancer_kick              ; AE1C bdba3d   객체 3-11의 회전 이동과 주인공 붙잡기
        LDX    #obj13_ix                ; AE1F 8e2ee8
        LDA    #$01                     ; AE22 8601     obj13 하나
        BSR    step_objs                ; AE24 8d83
        LDX    #obj3_ix                 ; AE26 8e2cb8
        LDA    #$09                     ; AE29 8609     객체 3부터 아홉 개
        JSR    step_objs                ; AE2B bdada9
enemy_idle
        RTS                             ; AE2E 39

* ---- enter_open_door: 등장 1단계. 문을 연다
enter_open_door
        JSR    open_entry_door          ; AE2F bdc9b5   문 여는 연출 시작
        LDA    #$01                     ; AE32 8601     1프레임 뒤 다음 단계
enter_next
        STA    <<$0B,X                  ; AE34 a70b     +$1B = 단계 대기 시간 (4단계에서는 출발 Y)
        INC    <enter_step              ; AE36 0c86     다음 등장 단계로
enter_ret
        RTS                             ; AE38 39

* ---- enter_spawn: 등장 2단계. 문 자리에 obj1을 만든다
enter_spawn
        DEC    <<$0B,X                  ; AE39 6a0b
        BNE    enemy_idle               ; AE3B 26f1     아직 문이 열리는 중
        JSR    spawn_chaser             ; AE3D bdb153   문 위치에 추적자 만들기
        LDA    #$20                     ; AE40 8620     $20프레임 서 있는다
        BRA    enter_next               ; AE42 20f0

* ---- enter_wait: 등장 3단계. 문 안에 잠시 서 있다가 출발 Y를 적어 둔다
enter_wait
        DEC    <<$0B,X                  ; AE44 6a0b
        BNE    enter_ret                ; AE46 26f0     아직 서 있는 중
        LDA    <<-$0A,X                 ; AE48 a616     걸은 거리를 재기 위한 출발 Y
        BRA    enter_next               ; AE4A 20e8

* ---- enter_walk: 등장 4단계. 8픽셀 내려온 뒤 문을 닫고 평상시로 돌아간다
enter_walk
        LDD    <<-$0A,X                 ; AE4C ec16
        SUBD   #$0040                   ; AE4E 830040   프레임마다 1/4픽셀 아래로
        STD    <<-$0A,X                 ; AE51 ed16
        ADDA   #$10                     ; AE53 8b10     두 번째 스프라이트는 16픽셀 위
        STA    <$1E,X                   ; AE55 a7881e
        LDB    <<$0B,X                  ; AE58 e60b     출발 Y에서 내려온 거리
        SUBB   <<-$0A,X                 ; AE5A e016
        CMPB   #$08                     ; AE5C c108     8픽셀이면 충분
        BCS    enter_ret                ; AE5E 25d8     아직 덜 내려왔다
        JSR    close_entry_door         ; AE60 bdc9bb   문 닫기
        CLR    <enter_step              ; AE63 0f86     등장 끝, 이제부터 추적
        RTS                             ; AE65 39

* ---- room2_patrol: 방 2의 obj13. 두 지점 ($58,$9C)와 ($A8,$9C)를 오가다가 주인공이 가까이 오면 쫓는다
* 주인공 Y가 난이도별 경계보다 위이거나 방에 오래 있으면 추적으로 바뀐다.
room2_patrol
        LDD    room_timer               ; AE66 fc30ab   방에 머문 시간
        CMPD   #$2007                   ; AE69 10832007 약 2분 15초
        BCS    room2_patrol_state       ; AE6D 250c     아직 시간 전
        LDX    #obj1_ix                 ; AE6F 8e2c48   그 뒤로는 추적자 1도 최고 속도
        JSR    set_max_speed            ; AE72 bdaf6c
        LDX    #obj13_ix                ; AE75 8e2ee8   obj13도 최고 속도
        JSR    set_max_speed            ; AE78 bdaf6c
room2_patrol_state
        LDX    #obj13_ix                ; AE7B 8e2ee8
        LDA    <<-$0F,X                 ; AE7E a611     객체 상태
        CMPA   #$0A                     ; AE80 810a     쓰러진 상태
        LBEQ   enemy_down               ; AE82 10270192 일어나기 처리
        LDD    room_timer               ; AE86 fc30ab
        CMPD   #$2002                   ; AE89 10832002 시간이 넘으면 순찰하지 않고
        LBHI   chase_greedy             ; AE8D 102201c9 계속 추적
        LDB    #$03                     ; AE91 c603     항목 3 = 추적을 시작하는 Y 경계
        LDY    #level_tbl_room2         ; AE93 108eefe8 방 2의 난이도 표
        JSR    level_param              ; AE97 bdadbf
        CMPB   obj0_y                   ; AE9A f12c06   주인공이 경계보다 위에 있으면
        LBCS   chase_greedy             ; AE9D 102501b9 추적
        LDA    patrol_leg               ; AEA1 b6311f   지금 향하는 지점
        BNE    room2_patrol_right       ; AEA4 262c     1이면 오른쪽 지점으로
        LDA    <<-3,X                   ; AEA6 a61d     방향이 바뀌는지 알기 위해 이전 방향 보관
        PSHS   A                        ; AEA8 3402
        LDD    #$589C                   ; AEAA cc589c   왼쪽 순찰 지점
        STD    <chase_x                 ; AEAD dd5a
        JSR    aim_target               ; AEAF bdaa8c   목표 방향과 구간 계산
        JSR    choose_dir               ; AEB2 bdaad5   장애물을 피해 방향 결정
        PULS   A                        ; AEB5 3502
        JSR    move_new_dir             ; AEB7 bdafb0   그 방향으로 이동
        LDA    <<-$0C,X                 ; AEBA a614     지점에 닿았는지: X는 8픽셀 안
        SUBA   #$58                     ; AEBC 8058     왼쪽 지점의 X
        ADDA   #$08                     ; AEBE 8b08
        CMPA   #$10                     ; AEC0 8110
        BHI    room2_patrol_ret         ; AEC2 220d
        LDA    <<-$0A,X                 ; AEC4 a616     Y는 4픽셀 안
        SUBA   #$9C                     ; AEC6 809c     순찰 지점의 Y
        ADDA   #$04                     ; AEC8 8b04
        CMPA   #$08                     ; AECA 8108
        BHI    room2_patrol_ret         ; AECC 2203     아직 멀다
        INC    patrol_leg               ; AECE 7c311f   다음은 오른쪽 지점
room2_patrol_ret
        RTS                             ; AED1 39
room2_patrol_right
        LDA    <<-3,X                   ; AED2 a61d     이전 방향 보관
        PSHS   A                        ; AED4 3402
        LDD    #$A89C                   ; AED6 cca89c   오른쪽 순찰 지점
        STD    <chase_x                 ; AED9 dd5a
        JSR    aim_target               ; AEDB bdaa8c   목표 방향과 구간 계산
        JSR    choose_dir               ; AEDE bdaad5   장애물을 피해 방향 결정
        PULS   A                        ; AEE1 3502
        JSR    move_new_dir             ; AEE3 bdafb0   그 방향으로 이동
        LDA    <<-$0C,X                 ; AEE6 a614     지점에 닿았는지: X는 8픽셀 안
        SUBA   #$A8                     ; AEE8 80a8     오른쪽 지점의 X
        ADDA   #$08                     ; AEEA 8b08
        CMPA   #$10                     ; AEEC 8110
        BHI    enemies_ret              ; AEEE 220d
        LDA    <<-$0A,X                 ; AEF0 a616     Y는 4픽셀 안
        SUBA   #$9C                     ; AEF2 809c     순찰 지점의 Y
        ADDA   #$04                     ; AEF4 8b04
        CMPA   #$08                     ; AEF6 8108
        BHI    enemies_ret              ; AEF8 2203     아직 멀다
        CLR    patrol_leg               ; AEFA 7f311f   다음은 왼쪽 지점
enemies_ret
        RTS                             ; AEFD 39

* ---- room3_enemies: 방 3(복도)의 적. 방 1과 같은 구성이고 길 표만 좌우가 바뀐다
room3_enemies
        JSR    hall_thrower             ; AEFE bdb864   문에서 나타나 던지는 적(객체 2, 3)
        LDX    #obj1_ix                 ; AF01 8e2c48
        LDU    #room3_enter_tbl         ; AF04 cef215   추적자 1의 단계별 처리
        LDA    <enter_step              ; AF07 9686     등장 단계
        LSLA                            ; AF09 48
        JSR    [A,U]                    ; AF0A add6
        LDA    obj13_frozen             ; AF0C b62ef1   연출로 멈춰 있는 동안은 쉰다
        BNE    enemies_ret              ; AF0F 26ec
        JMP    room3_chaser2            ; AF11 7eb7ea   추적자 2

* ---- room3_obj1: 방 3에서 평상시의 obj1
room3_obj1
        TST    obj1_frozen              ; AF14 7d2c51   멈춤 표시
        BNE    enemies_ret              ; AF17 26e4
        JMP    corridor3_obj1           ; AF19 7eb594   복도 추적

* ---- room4_enemies: 방 4의 적 obj1, obj9, obj13 (방 5도 요리사 처리 뒤에 이리로 온다)
room4_enemies
        LDX    #obj1_ix                 ; AF1C 8e2c48
        CLRB                            ; AF1F 5f       항목 0 = obj1의 속도
        LDY    #level_tbl_room4         ; AF20 108ef044 방 4의 난이도 표
        JSR    set_actor_speed          ; AF24 bda95a   난이도에 맞는 속도로
        LDU    #room4_enter_tbl         ; AF27 cef21f   obj1의 단계별 처리
        LDA    <enter_step              ; AF2A 9686     등장 단계
        LSLA                            ; AF2C 48
        JSR    [A,U]                    ; AF2D add6
        LDX    #obj9_ix                 ; AF2F 8e2e08
        JSR    chase_flank              ; AF32 bdafc7   obj9는 주인공 위쪽으로 돌아서 온다
        LDX    #obj13_ix                ; AF35 8e2ee8
        BRA    chase_player             ; AF38 203f     obj13은 곧장 추적

* ---- room4_obj1: 방 4와 5에서 평상시의 obj1. 던지기를 겸한 추적
room4_obj1
        LDX    #obj1_ix                 ; AF3A 8e2c48
        LDD    room_timer               ; AF3D fc30ab   방에 머문 시간
        CMPD   #$2001                   ; AF40 10832001 $2001프레임을 넘으면
        BCS    room4_obj1_throw         ; AF44 250e     아직 시간 전
        BSR    set_max_speed            ; AF46 8d24     세 추적자 모두 최고 속도
        LDX    #obj9_ix                 ; AF48 8e2e08
        JSR    set_max_speed            ; AF4B bdaf6c
        LDX    #obj13_ix                ; AF4E 8e2ee8
        JSR    set_max_speed            ; AF51 bdaf6c   이때 X는 obj13에 남는다
room4_obj1_throw
        LDA    <<-$10,X                 ; AF54 a610     ? 시간이 지난 뒤에는 obj1이 아니라 obj13의 사용 여부를 보게 된다
        BEQ    enemies_ret              ; AF56 27a5
        JSR    update_throw             ; AF58 bda96c   던지기 처리(객체 sub0)
        LDX    #obj1_ix                 ; AF5B 8e2c48
        LDA    <<-$0F,X                 ; AF5E a611
        CMPA   #$0A                     ; AF60 810a     쓰러진 상태
        LBEQ   enemy_down               ; AF62 102700b2 일어나기 처리
        LDA    throwing                 ; AF66 b631d8   던지는 자세 중
        BEQ    chase_active             ; AF69 271a     아니면 추적
        RTS                             ; AF6B 39

* ---- set_max_speed: 객체의 속도 단계를 9로 올린다
set_max_speed
        LDB    <$17,X                   ; AF6C e68817   +$27: 비트 5-7 = 캐릭터 종류, 비트 0-3 = 속도 단계
        ANDB   #$E0                     ; AF6F c4e0     캐릭터 종류는 남긴다
        ORB    #$09                     ; AF71 ca09     속도 단계 9
        STB    <$17,X                   ; AF73 e78817
        JMP    set_dir_velocity         ; AF76 7e7de9   속도 성분 다시 계산

* ---- chase_player: 장애물을 돌아 주인공을 쫓는 기본 추적
* X = 객체+$10. 3프레임마다 방향을 정한다. +$26이 0이 아니면 단순 추적(chase_greedy)을 쓴다.
chase_player
        LDA    <<-$10,X                 ; AF79 a610     없는 객체
        BEQ    move_ret                 ; AF7B 2745
        LDA    <<-$0F,X                 ; AF7D a611
        CMPA   #$0A                     ; AF7F 810a     쓰러진 상태
        LBEQ   enemy_down               ; AF81 10270093 일어나기 처리
chase_active
        LDA    <$12,X                   ; AF85 a68812   비틀거리는 중이면 멈춤
        BITA   #$01                     ; AF88 8501
        BNE    move_ret                 ; AF8A 2636     제자리
        LDA    <$16,X                   ; AF8C a68816   추적 방식
        BEQ    chase_smart              ; AF8F 2703
        JMP    chase_greedy             ; AF91 7eb05a   단순 추적
chase_smart
        DEC    <<-$0D,X                 ; AF94 6a13     방향 결정까지 남은 프레임
        BNE    move_same_dir            ; AF96 262b     이번 프레임은 가던 대로
        LDA    #$03                     ; AF98 8603     3프레임마다
        STA    <<-$0D,X                 ; AF9A a713
        LDA    <<-3,X                   ; AF9C a61d     이전 방향 보관
        PSHS   A                        ; AF9E 3402
        LDA    obj0_x                   ; AFA0 b62c04   목표 = 주인공
        LDB    obj0_y                   ; AFA3 f62c06
chase_to_point
        STD    <chase_x                 ; AFA6 dd5a     목표 좌표 저장
        JSR    aim_target               ; AFA8 bdaa8c   목표 방향과 구간 계산
        JSR    choose_dir               ; AFAB bdaad5   장애물을 피해 방향 결정
chase_apply
        PULS   A                        ; AFAE 3502     A = 이전 방향

* ---- move_new_dir: 새 방향(-3,X)과 이전 방향(A)으로 이동 루틴을 부른다
* 방향이 바뀌면 -3,X를 이전 값으로 되돌려 두어 이동 루틴이 변화를 알아채고 그림을 바꾸게 한다.
move_new_dir
        CMPA   <<-3,X                   ; AFB0 a11d     방향이 그대로인가
        BEQ    move_dir                 ; AFB2 2706     그대로면 바로 이동
        TFR    A,B                      ; AFB4 1f89
        LDA    <<-3,X                   ; AFB6 a61d     A = 새 방향
        STB    <<-3,X                   ; AFB8 e71d     이전 방향으로 되돌려 둔다
move_dir
        LDU    #dir_to_pad              ; AFBA cef229   방향 번호를 조이스틱 비트로
        LDB    A,U                      ; AFBD e6c6     2 오른쪽, 8 아래, 1 왼쪽, 4 위
        JSR    move_by_pad              ; AFBF bd7d3c   이동, 벽 처리, 애니메이션
move_ret
        RTS                             ; AFC2 39
move_same_dir
        LDA    <<-3,X                   ; AFC3 a61d     결정하지 않는 프레임은 가던 대로
        BRA    move_dir                 ; AFC5 20f3

* ---- chase_flank: 주인공의 $16픽셀 위를 먼저 노리고, 거기 닿으면 $18프레임 동안 곧장 쫓는다
* 방 4, 5의 obj9와 방 6의 obj2가 쓴다.
chase_flank
        LDA    swoop_on                 ; AFC7 b631db   이미 직접 쫓는 중인가
        BNE    flank_swoop              ; AFCA 2640
        BSR    move_above_player        ; AFCC 8d21     위쪽 지점으로 이동
        LDA    <<-$0C,X                 ; AFCE a614     지점과의 X 차이 4픽셀 안
        SUBA   obj0_x                   ; AFD0 b02c04
        ADDA   #$04                     ; AFD3 8b04
        CMPA   #$08                     ; AFD5 8108
        BHI    flank_ret                ; AFD7 2215     아직 멀다
        LDA    obj0_y                   ; AFD9 b62c06   지점과의 Y 차이 4픽셀 안
        ADDA   #$16                     ; AFDC 8b16     노리는 지점은 $16픽셀 위
        SUBA   <<-$0A,X                 ; AFDE a016
        ADDA   #$04                     ; AFE0 8b04
        CMPA   #$08                     ; AFE2 8108
        BHI    flank_ret                ; AFE4 2208     아직 멀다
        LDA    #$18                     ; AFE6 8618     $18프레임 직접 추적
        STA    swoop_time               ; AFE8 b731dc
        INC    swoop_on                 ; AFEB 7c31db   직접 추적 시작
flank_ret
        RTS                             ; AFEE 39

* ---- move_above_player: 주인공 위쪽 지점을 목표로 이동. 그 지점이 막혔으면 곧장 추적
move_above_player
        LDA    obj0_x                   ; AFEF b62c04
        LDB    obj0_y                   ; AFF2 f62c06   $16픽셀 위
        ADDB   #$16                     ; AFF5 cb16
        JSR    point_blocked            ; AFF7 bdad25   갈 수 있는 곳인가
        LBCS   chase_player             ; AFFA 1025ff7b 막혔으면 기본 추적
        LDA    <<-$0F,X                 ; AFFE a611
        CMPA   #$0A                     ; B000 810a     쓰러진 상태
        BEQ    enemy_down               ; B002 2714     일어나기 처리
        LDA    <<-3,X                   ; B004 a61d     이전 방향 보관
        PSHS   A                        ; B006 3402
        LDD    <probe_x                 ; B008 dc5c     검사했던 점이 목표
        BRA    chase_to_point           ; B00A 209a     그 점을 향해 추적
flank_swoop
        JSR    chase_player             ; B00C bdaf79   직접 추적
        DEC    swoop_time               ; B00F 7a31dc   남은 시간
        BNE    flank_ret                ; B012 26da     아직 직접 추적 중
        CLR    swoop_on                 ; B014 7f31db   다시 위쪽 지점을 노린다
        RTS                             ; B017 39

* ---- enemy_down: 쓰러진 적(+1 = $0A). 시간이 다 되면 일어난다
enemy_down
        DEC    <<-$0D,X                 ; B018 6a13     누워 있는 시간
        BNE    enemy_down_step          ; B01A 261f     아직 누워 있다
        CLR    <<-$0F,X                 ; B01C 6f11     평상시로
        CLR    <<-4,X                   ; B01E 6f1c     새 그림부터 시작
        LDB    <<-$0C,X                 ; B020 e614     두 번째 스프라이트를 다시 몸 위로
        STB    <$1C,X                   ; B022 e7881c
        LDB    <<-$0A,X                 ; B025 e616
        ADDB   #$10                     ; B027 cb10     16픽셀 위
        STB    <$1E,X                   ; B029 e7881e
        LDB    <<-3,X                   ; B02C e61d     가던 방향의 걷는 그림
        JSR    set_walk_anim            ; B02E bd7d6b
        LDA    <<-$0A,X                 ; B031 a616     두 번째 스프라이트 Y를 다시 맞춘다
        ADDA   #$10                     ; B033 8b10
        STA    <$1E,X                   ; B035 a7881e
        INC    <<-$0D,X                 ; B038 6c13     다음 프레임에 방향 결정
        RTS                             ; B03A 39
enemy_down_step
        JSR    anim_step                ; B03B bd6680   쓰러지는 애니메이션
        LDA    <$12,X                   ; B03E a68812   +$22 비트 1이 켜진 경우에만
        BITA   #$02                     ; B041 8502
        BEQ    enemy_down_ret           ; B043 2714     옆으로 눕는 처리가 필요 없다
        LDU    <<-6,X                   ; B045 ee1a     다음에 쓸 그림 데이터
        LDA    <<3,U                    ; B047 a643
        BITA   #$80                     ; B049 8580     비트 7 = 마지막 그림(되돌아가는 프레임)
        BEQ    enemy_down_ret           ; B04B 270c     아직 넘어지는 중
        LDA    <<-$0C,X                 ; B04D a614     누운 그림: 두 번째 스프라이트를 옆으로 16픽셀
        ADDA   #$10                     ; B04F 8b10
        STA    <$1C,X                   ; B051 a7881c
        LDB    <<-$0A,X                 ; B054 e616     Y는 같은 높이
        STB    <$1E,X                   ; B056 e7881e
enemy_down_ret
        RTS                             ; B059 39

* ---- chase_greedy: 6픽셀 앞만 살피며 쫓는 단순 추적. 8프레임마다 방향을 정한다
chase_greedy
        DEC    <<-$0D,X                 ; B05A 6a13     방향 결정까지 남은 프레임
        LBNE   move_same_dir            ; B05C 1026ff63 가던 대로
        LDA    #$08                     ; B060 8608     8프레임마다
        STA    <<-$0D,X                 ; B062 a713
        LDA    <<-3,X                   ; B064 a61d     이전 방향 보관
        PSHS   A                        ; B066 3402
        JSR    greedy_dir               ; B068 bdb1a6   방향 결정
        JMP    chase_apply              ; B06B 7eafae   이동

* ---- room5_enemies: 방 5의 적. 좌우로 움직이며 던지는 obj10(조리대의 요리사)을 처리한 뒤 방 4와 같은 추적자들을 돌린다
room5_enemies
        LDX    #obj10_ix                ; B06E 8e2e40
        LDA    <<-$0F,X                 ; B071 a611
        CMPA   #$0A                     ; B073 810a     obj10이 쓰러졌는가
        BEQ    room5_cook_down          ; B075 270a     쓰러진 동안은 던지지 않는다
        BSR    cook_throw               ; B077 8d0d     던지기 단계
        BSR    cook_move                ; B079 8d17     좌우 이동
room5_rest
        JSR    room5_shots              ; B07B bdb140   던진 물건 두 개
        JMP    room4_enemies            ; B07E 7eaf1c   추적자는 방 4와 같다
room5_cook_down
        JSR    enemy_down               ; B081 bdb018   쓰러짐/일어나기
        BRA    room5_rest               ; B084 20f5

* ---- cook_throw: obj10의 던지기 단계(+2) 처리
cook_throw
        LDX    #obj10_ix                ; B086 8e2e40
        LDY    #cook_throw_tbl          ; B089 108ef22d
        LDA    <<-$0E,X                 ; B08D a612
        LSLA                            ; B08F 48
        JMP    [A,Y]                    ; B090 6eb6

* ---- cook_move: obj10의 좌우 왕복. 속도는 마친 바퀴 수로 정한다
cook_move
        BSR    cook_turn                ; B092 8d1f     끝에 닿으면 방향 전환
        LDU    #cook_speed_tbl          ; B094 cef233   마친 바퀴 수별 속도
        LDA    <loops_done              ; B097 9683     마친 바퀴 수, 최대 3
        CMPA   #$03                     ; B099 8103
        BLS    cook_move_speed          ; B09B 2302
        LDA    #$03                     ; B09D 8603     네 단계까지만
cook_move_speed
        LSLA                            ; B09F 48
        LDD    A,U                      ; B0A0 ecc6     16비트 속도
        TST    <<3,X                    ; B0A2 6d03     +$13: 0 = 오른쪽, 아니면 왼쪽
        BEQ    cook_move_add            ; B0A4 2705
        COMA                            ; B0A6 43       왼쪽이면 부호를 바꾼다
        COMB                            ; B0A7 53
        ADDD   #$0001                   ; B0A8 c30001   2의 보수
cook_move_add
        ADDD   <<-$0C,X                 ; B0AB e314     X 갱신
        STD    <<-$0C,X                 ; B0AD ed14
        STA    <$1C,X                   ; B0AF a7881c   두 번째 스프라이트도 같은 X
cook_move_ret
        RTS                             ; B0B2 39

* ---- cook_turn: 왕복 범위 X = $64-$9C의 끝에서 방향을 뒤집는다
cook_turn
        LDA    <<-$0C,X                 ; B0B3 a614
        LDB    <<3,X                    ; B0B5 e603     지금 방향
        BNE    cook_turn_left           ; B0B7 2607
        CMPA   #$9C                     ; B0B9 819c     오른쪽 끝
        BCS    cook_move_ret            ; B0BB 25f5     아직 끝이 아니다
        STA    <<3,X                    ; B0BD a703     0이 아닌 값 = 왼쪽으로
        RTS                             ; B0BF 39
cook_turn_left
        CMPA   #$64                     ; B0C0 8164     왼쪽 끝
        BHI    cook_move_ret            ; B0C2 22ee     아직 끝이 아니다
        CLR    <<3,X                    ; B0C4 6f03     오른쪽으로
        RTS                             ; B0C6 39

* ---- cook_wait: 던지기 0단계. 난이도별 간격이 찰 때까지 센다
cook_wait
        LDA    <frame_lo                ; B0C7 9622
        ANDA   #$03                     ; B0C9 8403     4프레임마다 센다
        BNE    cook_animate             ; B0CB 261e
        INC    <<-$0D,X                 ; B0CD 6c13     기다린 시간
        LDB    #$05                     ; B0CF c605     항목 5 = 던지는 간격
        LDY    #level_tbl_room5         ; B0D1 108ef08c 방 5의 난이도 표
        JSR    level_param              ; B0D5 bdadbf
        CMPB   <<-$0D,X                 ; B0D8 e113     간격이 찼는가
        BHI    cook_animate             ; B0DA 220f     아직 간격이 안 찼다
        LDD    #$DFD7                   ; B0DC ccdfd7   팔을 든 그림
        STA    <<-8,X                   ; B0DF a718
        STB    <$20,X                   ; B0E1 e78820   위쪽 스프라이트의 타일
        LDA    #$20                     ; B0E4 8620     $20프레임 유지
        STA    <<-$0D,X                 ; B0E6 a713
        INC    <<-$0E,X                 ; B0E8 6c12     다음 단계
cook_ret
        RTS                             ; B0EA 39
cook_animate
        JMP    anim_step                ; B0EB 7e6680   기다리는 동안 애니메이션

* ---- cook_windup: 던지기 1단계. 두 번째 자세
cook_windup
        DEC    <<-$0D,X                 ; B0EE 6a13
        BNE    cook_ret                 ; B0F0 26f8     자세 유지
        LDA    #$10                     ; B0F2 8610     $10프레임 유지
        STA    <<-$0D,X                 ; B0F4 a713
        LDD    #$CCC4                   ; B0F6 ccccc4   던지기 직전 그림
        STA    <<-8,X                   ; B0F9 a718
        STB    <$20,X                   ; B0FB e78820   위쪽 스프라이트의 타일
        INC    <<-$0E,X                 ; B0FE 6c12     던지기 단계로
        RTS                             ; B100 39

* ---- cook_release: 던지기 2단계. 빈 물건 객체(sub1, sub2)를 찾아 던진다
cook_release
        DEC    <<-$0D,X                 ; B101 6a13
        BNE    cook_ret                 ; B103 26e5     자세 유지
        LDD    #$CDC5                   ; B105 cccdc5   던진 그림
        STA    <<-8,X                   ; B108 a718
        STB    <$20,X                   ; B10A e78820   위쪽 스프라이트의 타일
        CLR    <<-$0D,X                 ; B10D 6f13     간격을 처음부터 다시 센다
        CLR    <<-$0E,X                 ; B10F 6f12     다시 기다리는 단계로
        LDX    #sub1_ix                 ; B111 8e2fe8   첫 물건 칸
        LDB    #$02                     ; B114 c602     동시에 두 개까지
cook_release_find
        LDA    <<-$10,X                 ; B116 a610
        BNE    cook_release_next        ; B118 261f     이미 날아가는 중
        LDD    #$A370                   ; B11A cca370   타일 $A3, 속성 $70
        STD    <<-8,X                   ; B11D ed18
        STA    <<-$10,X                 ; B11F a710     사용 중 표시(0이 아닌 값)
        CLR    <<-$0E,X                 ; B121 6f12     조준 단계부터
        LDU    #obj10_on2               ; B123 ce2e58   손 위치 = 두 번째 스프라이트
        LDA    <<4,U                    ; B126 a644
        ADDA   #$04                     ; B128 8b04     X는 4픽셀 옆
        STA    <<-$0C,X                 ; B12A a714
        LDA    <<6,U                    ; B12C a646     Y도 4픽셀 옮긴 자리
        ADDA   #$04                     ; B12E 8b04
        STA    <<-$0A,X                 ; B130 a716
        LDA    #$04                     ; B132 8604     종류 4: 맞는 소리를 고르는 번호
        STA    <<-3,X                   ; B134 a71d
        STU    <<4,X                    ; B136 ef04     조준할 때 쓸 던진 쪽 좌표
        RTS                             ; B138 39
cook_release_next
        LEAX   <$20,X                   ; B139 308820   다음 물건 칸
        DECB                            ; B13C 5a
        BNE    cook_release_find        ; B13D 26d7
        RTS                             ; B13F 39

* ---- room5_shots: sub1, sub2의 던진 물건 처리
room5_shots
        LDX    #sub1_ix                 ; B140 8e2fe8   첫 물건 칸
room5_shots_loop
        LDA    <<-$10,X                 ; B143 a610     쓰지 않는 칸
        BEQ    room5_shots_next         ; B145 2703
        JSR    shot_update              ; B147 bdb252   조준, 비행, 소멸
room5_shots_next
        LEAX   <$20,X                   ; B14A 308820
        CMPX   #$3028                   ; B14D 8c3028   sub3부터는 다루지 않는다
        BCS    room5_shots_loop         ; B150 25f1
        RTS                             ; B152 39

* ---- spawn_chaser: 주인공이 들어온 문 자리에 obj1을 만든다
spawn_chaser
        LDX    #obj1_ix                 ; B153 8e2c48   obj1을 추적자로 쓴다
        INC    <<-$10,X                 ; B156 6c10     두 스프라이트 모두 사용
        INC    <$18,X                   ; B158 6c8818   두 번째 스프라이트
        INC    <<-$0D,X                 ; B15B 6c13     곧 방향을 정하도록 1
        LDD    <entry_x                 ; B15D dc87     주인공이 들어온 문의 위치
        STA    <<-$0C,X                 ; B15F a714
        STA    <$1C,X                   ; B161 a7881c   두 번째 스프라이트 X
        STB    <<-$0A,X                 ; B164 e716
        ADDB   #$10                     ; B166 cb10     두 번째 스프라이트는 16픽셀 위
        STB    <$1E,X                   ; B168 e7881e
        LDA    <stage                   ; B16B 9671     방에 따라 시작 값이 다르다
        CMPA   #$01                     ; B16D 8101     복도(방 1, 3)인가
        BNE    spawn_chaser_room3       ; B16F 2602     아니면 방 3인지 본다
        BRA    spawn_chaser_corridor    ; B171 2004
spawn_chaser_room3
        CMPA   #$03                     ; B173 8103
        BNE    spawn_chaser_speed       ; B175 2604     보통 방
spawn_chaser_corridor
        LDA    #$08                     ; B177 8608     복도 추적은 아래로 가는 것부터 시작
        STA    <<8,X                    ; B179 a708     8 = 아래 비트
spawn_chaser_speed
        LDB    <stage                   ; B17B d671
        LSLB                            ; B17D 58
        LDY    #room_level_tbl          ; B17E 108ef13e 방마다 다른 난이도 표
        LDY    B,Y                      ; B182 10aea5   이 방의 난이도 표
        CLRB                            ; B185 5f       항목 0 = 추적자 속도
        JSR    level_param              ; B186 bdadbf
        ORB    #$20                     ; B189 ca20     캐릭터 종류 1
        STB    <$17,X                   ; B18B e78817   종류와 속도를 함께 저장
        LDA    <entry_zone              ; B18E 968a     복도에서 들어온 구간 번호
        STA    <<-$0E,X                 ; B190 a712     복도 구간
        LDA    #$01                     ; B192 8601     +$17의 우회 방향 값
        STA    <<7,X                    ; B194 a707
        STA    <<-3,X                   ; B196 a71d     방향 = 아래
        CLR    <<-4,X                   ; B198 6f1c     그림을 바로 바꾸도록 시간 0
        LDD    #$DF07                   ; B19A ccdf07   아래로 걷는 그림
        STD    <<-6,X                   ; B19D ed1a
        JSR    anim_step                ; B19F bd6680
        JSR    set_dir_velocity         ; B1A2 bd7de9   속도 성분 계산
        RTS                             ; B1A5 39

* ---- greedy_dir: 목표 쪽 두 방향 중 6픽셀 앞이 비어 있는 것을 고른다
* 지금 방향이 목표 쪽이고 앞이 비어 있으면 유지, 막히면 다른 축으로, 그것도 막히면 그 반대로 간다.
greedy_dir
        LDA    obj0_x                   ; B1A6 b62c04   목표 = 주인공
        LDB    obj0_y                   ; B1A9 f62c06
        STD    <chase_x                 ; B1AC dd5a
        JSR    aim_target               ; B1AE bdaa8c   목표 쪽 가로/세로 방향 계산
        LDA    <<-3,X                   ; B1B1 a61d
        ASRA                            ; B1B3 47       비트 0 = 세로로 가는 중
        BCC    greedy_dir_h             ; B1B4 2404     가로로 가는 중
        LDA    <want_dir_v              ; B1B6 9657     같은 축에서 목표 쪽 방향
        BRA    greedy_dir_cmp           ; B1B8 2002
greedy_dir_h
        LDA    <want_dir_h              ; B1BA 9656
greedy_dir_cmp
        CMPA   <<-3,X                   ; B1BC a11d
        BNE    greedy_dir_away          ; B1BE 2636     목표에서 멀어지는 중
        BSR    ahead_point_dir          ; B1C0 8d19     바로 앞의 점
        JSR    point_blocked            ; B1C2 bdad25   막혔는가
        BCC    greedy_dir_ret           ; B1C5 2411     비어 있으면 그대로
        BSR    other_axis_dir           ; B1C7 8d1d     다른 축의 목표 쪽 방향
        PSHS   A                        ; B1C9 3402
        BSR    ahead_point_dir          ; B1CB 8d0e     그쪽 앞을 검사
        JSR    point_blocked            ; B1CD bdad25   막혔는가
        PULS   A                        ; B1D0 3502
        BCC    greedy_dir_set           ; B1D2 2402     비었으면 그쪽으로
        BSR    reverse_dir              ; B1D4 8d1b     막혔으면 그 반대쪽
greedy_dir_set
        STA    <<-3,X                   ; B1D6 a71d
greedy_dir_ret
        RTS                             ; B1D8 39

* ---- ahead_point: 지금 방향으로 6픽셀 앞의 점 (A = X, B = Y)
ahead_point
        LDA    <<-3,X                   ; B1D9 a61d

* ---- ahead_point_dir: 방향 A로 6픽셀 앞의 점
ahead_point_dir
        LDU    #ahead_offset            ; B1DB cef23b   방향별 (dx, dy)
        LSLA                            ; B1DE 48
        LDD    A,U                      ; B1DF ecc6     A = dx, B = dy
        ADDA   <<-$0C,X                 ; B1E1 ab14     자기 위치에 더한다
        ADDB   <<-$0A,X                 ; B1E3 eb16
        RTS                             ; B1E5 39

* ---- other_axis_dir: 지금과 다른 축에서 목표 쪽 방향
other_axis_dir
        LDA    <<-3,X                   ; B1E6 a61d
        ASRA                            ; B1E8 47
        BCC    other_axis_dir_v         ; B1E9 2403     가로로 가는 중이면 세로 방향을
        LDA    <want_dir_h              ; B1EB 9656     세로로 가는 중이면 가로 방향을
        RTS                             ; B1ED 39
other_axis_dir_v
        LDA    <want_dir_v              ; B1EE 9657
        RTS                             ; B1F0 39

* ---- reverse_dir: 방향 A의 반대
reverse_dir
        ADDA   #$02                     ; B1F1 8b02     두 칸 돌리면 반대
        ANDA   #$03                     ; B1F3 8403
        RTS                             ; B1F5 39
greedy_dir_away
        BSR    other_axis_dir           ; B1F6 8dee     목표에서 멀어지는 중이면 먼저 다른 축을 본다
        PSHS   A                        ; B1F8 3402
        BSR    ahead_point_dir          ; B1FA 8ddf
        JSR    point_blocked            ; B1FC bdad25   그쪽이 비었는가
        PULS   A                        ; B1FF 3502
        BCC    greedy_dir_store         ; B201 240b     비었으면 바로 꺾는다
        BSR    ahead_point              ; B203 8dd4     아니면 가던 방향
        JSR    point_blocked            ; B205 bdad25   막혔는가
        BCC    greedy_dir_done          ; B208 2406     비었으면 유지
        BSR    other_axis_dir           ; B20A 8dda     둘 다 막히면 다른 축의 반대쪽
        BSR    reverse_dir              ; B20C 8de3
greedy_dir_store
        STA    <<-3,X                   ; B20E a71d
greedy_dir_done
        RTS                             ; B210 39

* ---- room6_enemies: 방 6의 적 obj1, obj2, obj3과 장식 객체
room6_enemies
        LDB    <frame_lo                ; B211 d622     프레임 수의 아래 바이트
        ANDB   #$FF                     ; B213 c4ff     256프레임마다
        BNE    room6_speed              ; B215 2603
        JSR    snd_garden_ambient       ; B217 bdbdbe   배경 소리 $2C
room6_speed
        LDX    #obj1_ix                 ; B21A 8e2c48
        LDD    room_timer               ; B21D fc30ab   방에 머문 시간
        CMPD   #$0F00                   ; B220 10830f00 이 방은 $0F00프레임이면
        BCS    room6_move               ; B224 250f     아직 시간 전
        JSR    set_max_speed            ; B226 bdaf6c   셋 모두 최고 속도
        LDX    #obj2_ix                 ; B229 8e2c80
        JSR    set_max_speed            ; B22C bdaf6c
        LDX    #obj3_ix                 ; B22F 8e2cb8
        JSR    set_max_speed            ; B232 bdaf6c
room6_move
        JSR    garden_scenery           ; B235 bdbe0a   obj12, 13, sub0의 장식
        LDX    #obj1_ix                 ; B238 8e2c48
        JSR    chase_player             ; B23B bdaf79   obj1은 곧장 추적
        LDX    #obj2_ix                 ; B23E 8e2c80
        JSR    chase_flank              ; B241 bdafc7   obj2는 주인공 위쪽으로 돌아온다
        LDX    #obj3_ix                 ; B244 8e2cb8
        JMP    chase_player             ; B247 7eaf79   obj3도 곧장 추적

* 참조가 없는 코드: sub0의 던진 쪽을 obj1로 정하고 shot_update로 이어진다. 비슷한 일은 $A9DD에서 한다.
        LDX    #sub0_ix                 ; B24A 8e2fc8   던진 물건 sub0
        LDU    #obj1_on2                ; B24D ce2c60   던진 쪽 = obj1의 두 번째 스프라이트
        STU    <<4,X                    ; B250 ef04

* ---- shot_update: 던진 물건 하나의 단계(+2) 처리. X = 물건+$10
shot_update
        LDU    #shot_tbl                ; B252 cef243
        LDA    <<-$0E,X                 ; B255 a612     물건의 단계
        LSLA                            ; B257 48
        JMP    [A,U]                    ; B258 6ed6

* ---- shot_aim: 0단계. 주인공을 향한 속도 계산을 작업 $10에 맡긴다
shot_aim
        LDU    <<4,X                    ; B25A ee04     던진 쪽
        LDY    #obj0_on2                ; B25C 108e2c28 목표 = 주인공의 두 번째 스프라이트
        LDA    aim_lock                 ; B260 b63100   다른 물건이 계산 중이면 기다린다
        BNE    shot_aim_ret             ; B263 260f     차례를 기다린다
        BSR    aim_setup                ; B265 8d0e     두 점의 좌표와 거리 준비
        LDD    #$1000                   ; B267 cc1000   작업 $10 = 속도 계산
        STA    <task_busy               ; B26A 976a     끝나면 작업이 0으로 만든다
        STA    aim_lock                 ; B26C b73100   계산기 점유
        JSR    post_task                ; B26F bd665c   배경 작업으로 계산
        INC    <<-$0E,X                 ; B272 6c12     계산 결과를 기다리는 단계로
shot_aim_ret
        RTS                             ; B274 39

* ---- aim_setup: 던진 쪽 U와 목표 Y의 좌표를 조준 변수에 넣는다
* $310A/B = 출발점, $310C/D = 목표, $310E/F = 가로/세로 거리(어느 쪽이든 $80 이상이면 둘 다 절반), aim_shot = X
aim_setup
        LDA    <<4,U                    ; B275 a644     출발 X
        STA    aim_from_x               ; B277 b7310a   출발점 X 저장
        SUBA   <<4,Y                    ; B27A a024     가로 거리의 절댓값
        BCC    aim_setup_y              ; B27C 2401
        NEGA                            ; B27E 40
aim_setup_y
        LDB    <<6,U                    ; B27F e646     출발 Y
        STB    aim_from_y               ; B281 f7310b   출발점 Y 저장
        SUBB   <<6,Y                    ; B284 e026     세로 거리의 절댓값
        BCC    aim_setup_scale_x        ; B286 2401
        NEGB                            ; B288 50
aim_setup_scale_x
        CMPA   #$80                     ; B289 8180     가로 거리가 너무 크면
        BCS    aim_setup_scale_y        ; B28B 2502     세로 거리 검사로
        LSRA                            ; B28D 44       비율을 지키며 둘 다 절반
        LSRB                            ; B28E 54
aim_setup_scale_y
        CMPB   #$80                     ; B28F c180     세로 거리도 같은 처리
        BCS    aim_setup_store          ; B291 2502
        LSRA                            ; B293 44       둘 다 절반
        LSRB                            ; B294 54
aim_setup_store
        STD    aim_dx                   ; B295 fd310e   가로, 세로 거리
        LDA    <<4,Y                    ; B298 a624     목표 좌표
        LDB    <<6,Y                    ; B29A e626
        STD    aim_to_x                 ; B29C fd310c
        STX    aim_shot                 ; B29F bf3101   속도를 받을 객체
        RTS                             ; B2A2 39

* ---- shot_launch: 1단계. 계산이 끝나면 소리를 내고 날아간다
shot_launch
        LDA    <task_busy               ; B2A3 966a     아직 계산 중
        BNE    shot_ret                 ; B2A5 260a     다음 프레임에 다시 확인
        CLR    aim_lock                 ; B2A7 7f3100   계산기를 놓아준다
        LDU    <<4,X                    ; B2AA ee04
        JSR    snd_throw                ; B2AC bdbd00   던지는 소리 $06
        INC    <<-$0E,X                 ; B2AF 6c12     비행 단계로
shot_ret
        RTS                             ; B2B1 39

* ---- shot_fly: 2단계. 벽이나 가구에 닿을 때까지 날아간다
shot_fly
        JSR    add_velocity             ; B2B2 bdb3d7   속도만큼 이동
        JSR    spin_shot                ; B2B5 bdb41e   빙글빙글 도는 그림
        JSR    check_missile            ; B2B8 bd9ac0   부딪혔는가(C = 1)
        BCC    shot_ret                 ; B2BB 24f4     아직 날아가는 중

* ---- shot_hit: 부딪힌 물건. $18프레임 남아 있다가 사라지게 하고 소리를 낸다
shot_hit
        LDA    #$18                     ; B2BD 8618     남아 있는 시간
        STA    <<-$0D,X                 ; B2BF a713
        INC    <<-$0E,X                 ; B2C1 6c12     다음 단계

* ---- shot_hit_sound: 물건 종류(+$0D의 아래 4비트: 0, 2, 4)에 맞는 소리
shot_hit_sound
        LDU    #shot_sound_tbl          ; B2C3 cef24d
        LDA    <<-3,X                   ; B2C6 a61d
        ANDA   #$0F                     ; B2C8 840f     종류 번호만
        JMP    [A,U]                    ; B2CA 6ed6     종류가 곧 표의 바이트 위치

* ---- shot_linger: 3단계. 부딪힌 자리에 잠시 남는다
shot_linger
        DEC    <<-$0D,X                 ; B2CC 6a13
        BNE    shot_ret                 ; B2CE 26e1     아직 남아 있는다
        INC    <<-$0E,X                 ; B2D0 6c12     시간이 다 되면 지우기
        RTS                             ; B2D2 39

* ---- shot_remove: 4단계. 물건 칸을 비운다
shot_remove
        LDD    #$0000                   ; B2D3 cc0000
        STA    <<-$10,X                 ; B2D6 a710     사용 안 함
        STD    <<-$0E,X                 ; B2D8 ed12     단계와 시간도 0
        STA    <<3,X                    ; B2DA a703
        RTS                             ; B2DC 39

* ---- volley_update: 방 0에서 학생들이 한꺼번에 던지는 공격 (volley_step별 처리)
volley_update
        LDA    volley_step              ; B2DD b63104   진행 단계
        LDU    #volley_tbl              ; B2E0 cef253
        LSLA                            ; B2E3 48
        JMP    [A,U]                    ; B2E4 6ed6

* ---- volley_wait: 0단계. 조건이 맞으면 던질 학생을 찾는다
* 첫 바퀴에서는 $2000프레임이 지난 뒤에만, 그 뒤 바퀴에서는 주인공 Y가 $90보다 클 때도 던진다.
volley_wait
        LDA    aim_lock                 ; B2E6 b63100   조준 계산기를 쓰는 중
        BNE    volley_ret               ; B2E9 264c     다음 기회에
        LDA    <loops_done              ; B2EB 9683     첫 바퀴인가
        BEQ    volley_first_round       ; B2ED 2750     첫 바퀴에는 시간 조건만 본다
        LDD    room_timer               ; B2EF fc30ab   방에 머문 시간
        CMPD   #$2000                   ; B2F2 10832000
        BHI    volley_timed             ; B2F6 2208     오래 있었으면 주기적으로 공격
        LDA    obj0_y                   ; B2F8 b62c06   주인공이 방 위쪽에 있는가
        CMPA   #$90                     ; B2FB 8190
        BHI    volley_high              ; B2FD 220c     거기 있으면 공격
        RTS                             ; B2FF 39
volley_timed
        LDB    <frame_lo                ; B300 d622
        ANDB   #$FF                     ; B302 c4ff     256프레임마다 한 번
        BNE    volley_ret               ; B304 2631     때가 아니다
        LDA    obj0_y2                  ; B306 b62c2e   목표 = 주인공의 두 번째 스프라이트 Y
        BRA    volley_target            ; B309 2005
volley_high
        LDA    obj0_y                   ; B30B b62c06
        ADDA   #$30                     ; B30E 8b30     목표를 주인공보다 $30픽셀 위로 잡는다
volley_target
        STA    fly_target_y             ; B310 b7311b   가짜 객체의 Y 자리(volley_src + 6)
        LDA    obj0_x                   ; B313 b62c04   목표 X = 주인공
        STA    fly_target_x             ; B316 b73119   가짜 객체의 X 자리(volley_src + 4)
        LDU    #obj2_on                 ; B319 ce2c70   객체 2-10 = 학생 아홉 명
        LDB    #$09                     ; B31C c609
volley_find
        LDA    ,U                       ; B31E a6c4     없는 학생
        BEQ    volley_find_next         ; B320 2716
        LDA    <<3,U                    ; B322 a643     +3이 0이 아니면 던지지 않는다
        BNE    volley_find_next         ; B324 2612     던질 수 없는 학생
        STU    volley_src               ; B326 ff3115   던지는 학생
        LDX    #sub1_ix                 ; B329 8e2fe8   첫 물건 칸
        LDA    #$02                     ; B32C 8602
        STA    aim_lock                 ; B32E b73100   조준 계산기 점유
        STX    aim_shot                 ; B331 bf3101
        INC    volley_step              ; B334 7c3104   조준 단계로
volley_ret
        RTS                             ; B337 39
volley_find_next
        LEAU   <$38,U                   ; B338 33c838   다음 학생
        DECB                            ; B33B 5a
        BNE    volley_find              ; B33C 26e0     아홉 명을 다 본다
        RTS                             ; B33E 39
volley_first_round
        LDD    room_timer               ; B33F fc30ab
        CMPD   #$2000                   ; B342 10832000 첫 바퀴는 $2000프레임이 지나야
        BHI    volley_timed             ; B346 22b8     주기적으로 공격
        RTS                             ; B348 39

* ---- volley_aim: 1단계. 학생 한 명분의 속도 계산을 요청한다
volley_aim
        LDX    aim_shot                 ; B349 be3101   결과를 받을 물건
        LDU    volley_src               ; B34C fe3115   던지는 학생
        LDY    #volley_src              ; B34F 108e3115 volley_src를 객체로 보면 +4/+6이 목표 좌표
        JSR    aim_setup                ; B353 bdb275   출발점과 목표 준비
        LDD    #$1000                   ; B356 cc1000   작업 $10 = 속도 계산
        STA    <task_busy               ; B359 976a
        JSR    post_task                ; B35B bd665c
        INC    volley_step              ; B35E 7c3104   결과 기다리기
        RTS                             ; B361 39

* ---- volley_next: 2단계. 다음 학생이 있으면 다시 조준하고, 없으면 물건들을 한꺼번에 내보낸다
volley_next
        LDA    <task_busy               ; B362 966a     아직 계산 중
        BNE    volley_next_ret          ; B364 2670     다음 프레임에 다시 확인
        LDU    volley_src               ; B366 fe3115   방금 계산한 학생의 다음부터
        LEAU   <$38,U                   ; B369 33c838
volley_next_find
        LDA    ,U                       ; B36C a6c4     없는 학생
        BEQ    volley_next_skip         ; B36E 2711
        LDA    <<3,U                    ; B370 a643     던지지 않는 학생
        BNE    volley_next_skip         ; B372 260d
        LDX    aim_shot                 ; B374 be3101   다음 물건 칸
        LEAX   <$20,X                   ; B377 308820
        CMPX   #$3088                   ; B37A 8c3088   ? 다섯 칸까지 계산하지만 아래에서는 네 개만 내보낸다
        BCS    volley_aim_again         ; B37D 254e     칸이 남았으면 다시 조준
        BRA    volley_launch            ; B37F 2009     칸이 다 찼으면 내보내기
volley_next_skip
        LEAU   <$38,U                   ; B381 33c838
        CMPU   #obj11_on                ; B384 11832e68 객체 10까지
        BCS    volley_next_find         ; B388 25e2     남은 학생 계속 찾기
volley_launch
        LDX    #sub1_on                 ; B38A 8e2fd8   이번에는 +0 기준 주소
        LDU    #obj2_on                 ; B38D ce2c70   학생을 처음부터 다시 훑는다
volley_launch_loop
        TST    ,U                       ; B390 6dc4     없는 학생
        BEQ    volley_launch_next       ; B392 2724
        TST    <<3,U                    ; B394 6d43     던지지 않는 학생
        BNE    volley_launch_next       ; B396 2620
        INC    ,X                       ; B398 6c84     물건 사용 시작
        LDA    <$2C,U                   ; B39A a6c82c   출발점 = 학생의 두 번째 스프라이트
        STA    <<4,X                    ; B39D a704
        LDA    <$2E,U                   ; B39F a6c82e   출발 Y
        STA    <<6,X                    ; B3A2 a706
        LDD    #$A270                   ; B3A4 cca270   타일 $A2, 속성 $70
        STD    <<8,X                    ; B3A7 ed08
        CLR    <<$0D,X                  ; B3A9 6f0d     종류 0: 맞는 소리 $29
        LEAX   <$20,X                   ; B3AB 308820   다음 물건 칸
        CMPX   #popup_on                ; B3AE 8c3078   ? 결과를 쓰지 않는 비교(바로 다음 비교로 덮인다)
        CMPX   #$3058                   ; B3B1 8c3058   네 개를 채우면 끝
        BCS    volley_launch_next       ; B3B4 2502
        BRA    volley_started           ; B3B6 2009
volley_launch_next
        LEAU   <$38,U                   ; B3B8 33c838
        CMPU   #obj11_on                ; B3BB 11832e68 객체 10까지
        BCS    volley_launch_loop       ; B3BF 25cf     남은 학생 계속
volley_started
        LDA    #$D0                     ; B3C1 86d0     공격이 이어지는 시간
        STA    volley_time              ; B3C3 b73118
        CLR    aim_lock                 ; B3C6 7f3100   조준 계산기를 놓아준다
        INC    volley_step              ; B3C9 7c3104   비행 단계로
        RTS                             ; B3CC 39
volley_aim_again
        STX    aim_shot                 ; B3CD bf3101   다음 물건 칸
        STU    volley_src               ; B3D0 ff3115   다음 학생
        DEC    volley_step              ; B3D3 7a3104   조준 단계로 되돌아간다
volley_next_ret
        RTS                             ; B3D6 39

* ---- add_velocity: 속도(+$0E, +$10)를 좌표(+4, +6)에 더한다
add_velocity
        LDD    <<-$0C,X                 ; B3D7 ec14     X
        ADDD   <<-2,X                   ; B3D9 e31e
        STD    <<-$0C,X                 ; B3DB ed14
        LDD    <<-$0A,X                 ; B3DD ec16     Y
        ADDD   ,X                       ; B3DF e384
        STD    <<-$0A,X                 ; B3E1 ed16
        RTS                             ; B3E3 39

* ---- volley_fly: 3단계. $D0프레임 동안 물건 네 개를 움직인다
volley_fly
        LDX    #sub1_ix                 ; B3E4 8e2fe8
        DEC    volley_time              ; B3E7 7a3118   공격 시간이 끝났는가
        BNE    volley_fly_all           ; B3EA 2604     아직 공격 중
        CLR    volley_step              ; B3EC 7f3104   처음 단계로
        RTS                             ; B3EF 39
volley_fly_all
        LDA    #$04                     ; B3F0 8604     물건 네 칸
        STA    <tmp_50                  ; B3F2 9750
volley_fly_loop
        TST    <<-$10,X                 ; B3F4 6d10     쓰지 않는 칸
        BEQ    volley_fly_next          ; B3F6 271e
        LDA    <<-$0E,X                 ; B3F8 a612     물건마다의 단계
        LSLA                            ; B3FA 48
        LDY    #volley_shot_tbl         ; B3FB 108ef25b 비행, 멈춤, 소멸
        JSR    [A,Y]                    ; B3FF adb6     물건마다의 처리
        BRA    volley_fly_next          ; B401 2013

* ---- volley_shot_fly: 날아가는 중. shot_fly와 같은 일을 한다
volley_shot_fly
        BSR    spin_shot                ; B403 8d19     도는 그림
        BSR    add_velocity             ; B405 8dd0     속도만큼 이동
        JSR    check_missile            ; B407 bd9ac0   부딪혔는가
        BCC    volley_shot_ret          ; B40A 2403     아직 날아가는 중
        JSR    shot_hit                 ; B40C bdb2bd   부딪힌 처리
volley_shot_ret
        RTS                             ; B40F 39

* ---- volley_shot_linger: 부딪힌 자리에 잠시 남는다
volley_shot_linger
        JMP    shot_linger              ; B410 7eb2cc

* ---- volley_shot_remove: 물건 칸을 비운다
volley_shot_remove
        JMP    shot_remove              ; B413 7eb2d3
volley_fly_next
        LEAX   <$20,X                   ; B416 308820   다음 물건 칸
        DEC    <tmp_50                  ; B419 0a50
        BNE    volley_fly_loop          ; B41B 26d7
        RTS                             ; B41D 39

* ---- spin_shot: 8프레임마다 좌우와 상하를 함께 뒤집어 도는 것처럼 보이게 한다
spin_shot
        LDA    <frame_lo                ; B41E 9622
        ANDA   #$07                     ; B420 8407     8프레임마다
        BNE    spin_shot_ret            ; B422 2606     이번 프레임은 그대로
        LDA    <<-7,X                   ; B424 a619
        EORA   #$30                     ; B426 8830     속성의 뒤집기 비트 두 개
        STA    <<-7,X                   ; B428 a719
spin_shot_ret
        RTS                             ; B42A 39
