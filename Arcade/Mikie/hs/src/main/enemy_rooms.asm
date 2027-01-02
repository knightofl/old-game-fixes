* enemy_rooms.asm - $AD9E 부터

* ---- step_students: 객체 2-10의 애니메이션을 한 단계 진행 (방 0)
step_students
        LDX    #obj2_ix                 ; AD9E 8e2c80   객체 2부터
        LDA    #$09                     ; ADA1 8609     아홉 명

* ---- step_objs: X부터 A개 객체의 애니메이션 진행. +$23이 0이 아닌 객체는 건너뛴다
step_objs
        STA    <tmp_50                  ; ADA3 9750
step_objs_loop
        TST    <<-$10,X                 ; ADA5 6d10     쓰지 않는 객체
        BEQ    step_objs_next           ; ADA7 2708
        TST    <$13,X                   ; ADA9 6d8813   ? +$23 = 멈춰 있는 시간 등, 0이 아니면 그림을 그대로 둔다
        BNE    step_objs_next           ; ADAC 2603
        JSR    anim_step                ; ADAE bd6667   그림 한 단계
step_objs_next
        LEAX   <$38,X                   ; ADB1 308838   다음 객체($38바이트)
        DEC    <tmp_50                  ; ADB4 0a50
        BNE    step_objs_loop           ; ADB6 26ed
        RTS                             ; ADB8 39

* ---- level_param: 난이도에 맞는 값을 표에서 읽는다
* 입력 Y = 포인터 표, B = 항목 번호. 색인 = 현재 난이도($2974) / 2 + 항목별 보정($31E2+B), 최대 15. 결과 B.
level_param
        LSLB                            ; ADB9 58
        LDY    B,Y                      ; ADBA 10aea5   항목별 16바이트 표
        LDA    <chase_level             ; ADBD 9674     시간이 지나면 올라가는 난이도
        LSRA                            ; ADBF 44       두 단계마다 표 한 칸
        LDU    #stage_timer_end         ; ADC0 ce31e2   $31E2부터의 항목별 보정값
        LSRB                            ; ADC3 54
        ADDA   B,U                      ; ADC4 abc5     항목별 보정(홀수 난이도면 일부 항목이 1)
        CMPA   #$10                     ; ADC6 8110     표의 마지막 칸을 넘지 않게
        BCS    level_param_get          ; ADC8 2502
        LDA    #$0F                     ; ADCA 860f     최대 난이도로 고정
level_param_get
        LDB    A,Y                      ; ADCC e6a6     결과
        RTS                             ; ADCE 39

* ---- room1_enemies: 방 1(복도)의 적. 객체 2/3의 투척, 추적자 obj1, 추적자 obj13
room1_enemies
        JSR    hall_thrower             ; ADCF bdb83e   문에서 나타나 던지는 적(객체 2, 3)
        LDX    #obj1_ix                 ; ADD2 8e2c48
        LDU    #room1_enter_tbl         ; ADD5 cef045   추적자 1: 문에서 나오는 단계별 처리
        LDA    <enter_step              ; ADD8 9686     등장 단계
        LSLA                            ; ADDA 48
        JSR    [A,U]                    ; ADDB add6
        TST    obj13_frozen             ; ADDD 7d2ef1   연출로 멈춰 있는 동안은 추적자 2도 쉰다
        BNE    room1_done               ; ADE0 260b
        JMP    corridor1_obj13          ; ADE2 7eb68a   추적자 2

* ---- room1_obj1: 방 1에서 평상시의 obj1
room1_obj1
        TST    obj1_frozen              ; ADE5 7d2c51   멈춤 표시
        BNE    room1_done               ; ADE8 2603
        JSR    corridor1_obj1           ; ADEA bdb405   복도 추적
room1_done
        RTS                             ; ADED 39

* ---- room2_enemies: 방 2의 적. 순찰하다 쫓는 obj13, 춤추는 객체 3-11, 문에서 나온 obj1
room2_enemies
        BSR    room2_patrol             ; ADEE 8d70     순찰자
        BSR    room2_dancers            ; ADF0 8d24     춤추는 무리와 애니메이션
        LDX    #obj1_ix                 ; ADF2 8e2c48
        LDU    #room2_enter_tbl         ; ADF5 cef04f   obj1의 단계별 처리
        LDA    <enter_step              ; ADF8 9686     등장 단계
        LSLA                            ; ADFA 48
        JMP    [A,U]                    ; ADFB 6ed6

* ---- room2_obj1: 방 2에서 평상시의 obj1. 장애물을 돌아 주인공을 쫓는다
room2_obj1
        LDX    #obj1_ix                 ; ADFD 8e2c48
        LDA    <<-$10,X                 ; AE00 a610     사용 중인가
        BEQ    enemy_idle               ; AE02 2724     아직 나오지 않음
        LDA    <<-$0F,X                 ; AE04 a611
        CMPA   #$0A                     ; AE06 810a     쓰러진 상태인가
        LBEQ   enemy_down               ; AE08 102701ed 일어나기 처리
        LDA    <$12,X                   ; AE0C a68812   +$22 비트 0 = 고함에 맞아 비틀거리는 중
        BITA   #$01                     ; AE0F 8501
        BNE    enemy_idle               ; AE11 2615     비틀거리면 제자리
        JMP    chase_step               ; AE13 7ea8cd   주인공 추적(6프레임마다 방향 결정)

* ---- room2_dancers: 춤추는 객체의 이동과 애니메이션
room2_dancers
        JSR    dancer_kick              ; AE16 bdba17   객체 3-11의 회전 이동과 주인공 붙잡기
        LDX    #obj13_ix                ; AE19 8e2ee8
        LDA    #$01                     ; AE1C 8601     obj13 하나
        BSR    step_objs                ; AE1E 8d83
        LDX    #obj3_ix                 ; AE20 8e2cb8
        LDA    #$09                     ; AE23 8609     객체 3부터 아홉 개
        JSR    step_objs                ; AE25 bdada3
enemy_idle
        RTS                             ; AE28 39

* ---- enter_open_door: 등장 1단계. 문을 연다
enter_open_door
        JSR    open_entry_door          ; AE29 bdc889   문 여는 연출 시작
        LDA    #$01                     ; AE2C 8601     1프레임 뒤 다음 단계
enter_next
        STA    <<$0B,X                  ; AE2E a70b     +$1B = 단계 대기 시간 (4단계에서는 출발 Y)
        INC    <enter_step              ; AE30 0c86     다음 등장 단계로
enter_ret
        RTS                             ; AE32 39

* ---- enter_spawn: 등장 2단계. 문 자리에 obj1을 만든다
enter_spawn
        DEC    <<$0B,X                  ; AE33 6a0b
        BNE    enemy_idle               ; AE35 26f1     아직 문이 열리는 중
        JSR    spawn_chaser             ; AE37 bdb134   문 위치에 추적자 만들기
        LDA    #$20                     ; AE3A 8620     $20프레임 서 있는다
        BRA    enter_next               ; AE3C 20f0

* ---- enter_wait: 등장 3단계. 문 안에 잠시 서 있다가 출발 Y를 적어 둔다
enter_wait
        DEC    <<$0B,X                  ; AE3E 6a0b
        BNE    enter_ret                ; AE40 26f0     아직 서 있는 중
        LDA    <<-$0A,X                 ; AE42 a616     걸은 거리를 재기 위한 출발 Y
        BRA    enter_next               ; AE44 20e8

* ---- enter_walk: 등장 4단계. 8픽셀 내려온 뒤 문을 닫고 평상시로 돌아간다
enter_walk
        LDD    <<-$0A,X                 ; AE46 ec16
        SUBD   #$0040                   ; AE48 830040   프레임마다 1/4픽셀 아래로
        STD    <<-$0A,X                 ; AE4B ed16
        ADDA   #$10                     ; AE4D 8b10     두 번째 스프라이트는 16픽셀 위
        STA    <$1E,X                   ; AE4F a7881e
        LDB    <<$0B,X                  ; AE52 e60b     출발 Y에서 내려온 거리
        SUBB   <<-$0A,X                 ; AE54 e016
        CMPB   #$08                     ; AE56 c108     8픽셀이면 충분
        BCS    enter_ret                ; AE58 25d8     아직 덜 내려왔다
        JSR    close_entry_door         ; AE5A bdc88f   문 닫기
        CLR    <enter_step              ; AE5D 0f86     등장 끝, 이제부터 추적
        RTS                             ; AE5F 39

* ---- room2_patrol: 방 2의 obj13. 두 지점 ($58,$9C)와 ($A8,$9C)를 오가다가 주인공이 가까이 오면 쫓는다
* 주인공 Y가 난이도별 경계보다 위이거나 방에 오래 있으면 추적으로 바뀐다. mikie와 달리 obj1의 속도는 올리지 않는다.
room2_patrol
        LDX    #obj13_ix                ; AE60 8e2ee8   순찰자
        LDD    room_timer               ; AE63 fc30ab   방에 머문 시간
        CMPD   #$2100                   ; AE66 10832100 $2100프레임 (약 2분 20초)
        BCS    room2_patrol_state       ; AE6A 250a     아직 시간 전
        LBHI   chase_greedy             ; AE6C 102201cb 시간이 넘으면 순찰하지 않고 계속 추적
        LDX    #obj13_ix                ; AE70 8e2ee8   꼭 $2100프레임째에
        JSR    set_max_speed            ; AE73 bdaf4d   obj13을 최고 속도로
room2_patrol_state
        LDA    <<-$0F,X                 ; AE76 a611     객체 상태
        CMPA   #$0A                     ; AE78 810a     쓰러진 상태
        LBEQ   enemy_down               ; AE7A 1027017b 일어나기 처리
        LDB    #$03                     ; AE7E c603     항목 3 = 추적을 시작하는 Y 경계
        LDY    #level_tbl_room2         ; AE80 108eee2c 방 2의 난이도 표
        JSR    level_param              ; AE84 bdadb9
        CMPB   obj0_y                   ; AE87 f12c06   주인공이 경계보다 위에 있으면
        LBCS   chase_greedy             ; AE8A 102501ad 추적
        LDA    patrol_leg               ; AE8E b6311f   지금 향하는 지점
        BNE    room2_patrol_right       ; AE91 262c     1이면 오른쪽 지점으로
        LDA    <<-3,X                   ; AE93 a61d     방향이 바뀌는지 알기 위해 이전 방향 보관
        PSHS   A                        ; AE95 3402
        LDD    #$589C                   ; AE97 cc589c   왼쪽 순찰 지점
        STD    <chase_x                 ; AE9A dd5a
        JSR    aim_target               ; AE9C bdaa86   목표 방향과 구간 계산
        JSR    choose_dir               ; AE9F bdaacf   장애물을 피해 방향 결정
        PULS   A                        ; AEA2 3502
        JSR    move_new_dir             ; AEA4 bdaf91   그 방향으로 이동
        LDA    <<-$0C,X                 ; AEA7 a614     지점에 닿았는지: X는 8픽셀 안
        SUBA   #$58                     ; AEA9 8058     왼쪽 지점의 X
        ADDA   #$08                     ; AEAB 8b08
        CMPA   #$10                     ; AEAD 8110
        BHI    room2_patrol_ret         ; AEAF 220d
        LDA    <<-$0A,X                 ; AEB1 a616     Y는 4픽셀 안
        SUBA   #$9C                     ; AEB3 809c     순찰 지점의 Y
        ADDA   #$04                     ; AEB5 8b04
        CMPA   #$08                     ; AEB7 8108
        BHI    room2_patrol_ret         ; AEB9 2203     아직 멀다
        INC    patrol_leg               ; AEBB 7c311f   다음은 오른쪽 지점
room2_patrol_ret
        RTS                             ; AEBE 39
room2_patrol_right
        LDA    <<-3,X                   ; AEBF a61d     이전 방향 보관
        PSHS   A                        ; AEC1 3402
        LDD    #$A89C                   ; AEC3 cca89c   오른쪽 순찰 지점
        STD    <chase_x                 ; AEC6 dd5a
        JSR    aim_target               ; AEC8 bdaa86   목표 방향과 구간 계산
        JSR    choose_dir               ; AECB bdaacf   장애물을 피해 방향 결정
        PULS   A                        ; AECE 3502
        JSR    move_new_dir             ; AED0 bdaf91   그 방향으로 이동
        LDA    <<-$0C,X                 ; AED3 a614     지점에 닿았는지: X는 8픽셀 안
        SUBA   #$A8                     ; AED5 80a8     오른쪽 지점의 X
        ADDA   #$08                     ; AED7 8b08
        CMPA   #$10                     ; AED9 8110
        BHI    enemies_ret              ; AEDB 220d
        LDA    <<-$0A,X                 ; AEDD a616     Y는 4픽셀 안
        SUBA   #$9C                     ; AEDF 809c     순찰 지점의 Y
        ADDA   #$04                     ; AEE1 8b04
        CMPA   #$08                     ; AEE3 8108
        BHI    enemies_ret              ; AEE5 2203     아직 멀다
        CLR    patrol_leg               ; AEE7 7f311f   다음은 왼쪽 지점
enemies_ret
        RTS                             ; AEEA 39

* ---- room3_enemies: 방 3(복도)의 적. 방 1과 같은 구성이고 길 표만 좌우가 바뀐다
room3_enemies
        JSR    hall_thrower             ; AEEB bdb83e   문에서 나타나 던지는 적(객체 2, 3)
        LDX    #obj1_ix                 ; AEEE 8e2c48
        LDU    #room3_enter_tbl         ; AEF1 cef059   추적자 1의 단계별 처리
        LDA    <enter_step              ; AEF4 9686     등장 단계
        LSLA                            ; AEF6 48
        JSR    [A,U]                    ; AEF7 add6
        LDA    obj13_frozen             ; AEF9 b62ef1   연출로 멈춰 있는 동안은 쉰다
        BNE    enemies_ret              ; AEFC 26ec
        JMP    room3_chaser2            ; AEFE 7eb7c4   추적자 2

* ---- room3_obj1: 방 3에서 평상시의 obj1
room3_obj1
        TST    obj1_frozen              ; AF01 7d2c51   멈춤 표시
        BNE    enemies_ret              ; AF04 26e4
        JMP    corridor3_obj1           ; AF06 7eb56e   복도 추적

* ---- room4_enemies: 방 4의 적 obj1, obj9, obj13 (방 5도 요리사 처리 뒤에 이리로 온다)
room4_enemies
        LDX    #obj1_ix                 ; AF09 8e2c48
        CLRB                            ; AF0C 5f       항목 0 = obj1의 속도
        LDY    #level_tbl_room4         ; AF0D 108eee88 방 4의 난이도 표
        JSR    set_actor_speed          ; AF11 bda954   난이도에 맞는 속도로
        LDU    #room4_enter_tbl         ; AF14 cef063   obj1의 단계별 처리
        LDA    <enter_step              ; AF17 9686     등장 단계
        LSLA                            ; AF19 48
        JSR    [A,U]                    ; AF1A add6
        LDX    #obj9_ix                 ; AF1C 8e2e08
        JSR    chase_flank              ; AF1F bdafa8   obj9는 주인공 위쪽으로 돌아서 온다
        LDX    #obj13_ix                ; AF22 8e2ee8
        BRA    chase_player             ; AF25 2033     obj13은 곧장 추적

* ---- room4_obj1: 방 4와 5에서 평상시의 obj1. 던지기를 겸한 추적
room4_obj1
        LDX    #obj1_ix                 ; AF27 8e2c48
        LDD    room_timer               ; AF2A fc30ab   방에 머문 시간
        CMPD   #$2200                   ; AF2D 10832200 $2200프레임 (약 2분 25초)
        BCS    room4_obj1_throw         ; AF31 2502     아직 시간 전
        BSR    set_max_speed            ; AF33 8d18     obj1만 최고 속도로. X가 obj1에 그대로 있으므로 mikie($AF54)와 같은 실수가 없다
room4_obj1_throw
        LDA    <<-$10,X                 ; AF35 a610     사용 중인가
        BEQ    enemies_ret              ; AF37 27b1
        JSR    update_throw             ; AF39 bda966   던지기 처리(객체 sub0)
        LDX    #obj1_ix                 ; AF3C 8e2c48
        LDA    <<-$0F,X                 ; AF3F a611
        CMPA   #$0A                     ; AF41 810a     쓰러진 상태
        LBEQ   enemy_down               ; AF43 102700b2 일어나기 처리
        LDA    throwing                 ; AF47 b631d8   던지는 자세 중
        BEQ    chase_active             ; AF4A 271a     아니면 추적
        RTS                             ; AF4C 39

* ---- set_max_speed: 객체의 속도 단계를 9로 올린다
set_max_speed
        LDB    <$17,X                   ; AF4D e68817   +$27: 비트 5-7 = 캐릭터 종류, 비트 0-3 = 속도 단계
        ANDB   #$E0                     ; AF50 c4e0     캐릭터 종류는 남긴다
        ORB    #$09                     ; AF52 ca09     속도 단계 9
        STB    <$17,X                   ; AF54 e78817
        JMP    set_dir_velocity         ; AF57 7e7dd4   속도 성분 다시 계산

* ---- chase_player: 장애물을 돌아 주인공을 쫓는 기본 추적
* X = 객체+$10. 3프레임마다 방향을 정한다. +$26이 0이 아니면 단순 추적(chase_greedy)을 쓴다.
chase_player
        LDA    <<-$10,X                 ; AF5A a610     없는 객체
        BEQ    move_ret                 ; AF5C 2745
        LDA    <<-$0F,X                 ; AF5E a611
        CMPA   #$0A                     ; AF60 810a     쓰러진 상태
        LBEQ   enemy_down               ; AF62 10270093 일어나기 처리
chase_active
        LDA    <$12,X                   ; AF66 a68812   비틀거리는 중이면 멈춤
        BITA   #$01                     ; AF69 8501
        BNE    move_ret                 ; AF6B 2636     제자리
        LDA    <$16,X                   ; AF6D a68816   추적 방식
        BEQ    chase_smart              ; AF70 2703
        JMP    chase_greedy             ; AF72 7eb03b   단순 추적
chase_smart
        DEC    <<-$0D,X                 ; AF75 6a13     방향 결정까지 남은 프레임
        BNE    move_same_dir            ; AF77 262b     이번 프레임은 가던 대로
        LDA    #$03                     ; AF79 8603     3프레임마다
        STA    <<-$0D,X                 ; AF7B a713
        LDA    <<-3,X                   ; AF7D a61d     이전 방향 보관
        PSHS   A                        ; AF7F 3402
        LDA    obj0_x                   ; AF81 b62c04   목표 = 주인공
        LDB    obj0_y                   ; AF84 f62c06
chase_to_point
        STD    <chase_x                 ; AF87 dd5a     목표 좌표 저장
        JSR    aim_target               ; AF89 bdaa86   목표 방향과 구간 계산
        JSR    choose_dir               ; AF8C bdaacf   장애물을 피해 방향 결정
chase_apply
        PULS   A                        ; AF8F 3502     A = 이전 방향

* ---- move_new_dir: 새 방향(-3,X)과 이전 방향(A)으로 이동 루틴을 부른다
* 방향이 바뀌면 -3,X를 이전 값으로 되돌려 두어 이동 루틴이 변화를 알아채고 그림을 바꾸게 한다.
move_new_dir
        CMPA   <<-3,X                   ; AF91 a11d     방향이 그대로인가
        BEQ    move_dir                 ; AF93 2706     그대로면 바로 이동
        TFR    A,B                      ; AF95 1f89
        LDA    <<-3,X                   ; AF97 a61d     A = 새 방향
        STB    <<-3,X                   ; AF99 e71d     이전 방향으로 되돌려 둔다
move_dir
        LDU    #dir_to_pad              ; AF9B cef06d   방향 번호를 조이스틱 비트로
        LDB    A,U                      ; AF9E e6c6     2 오른쪽, 8 아래, 1 왼쪽, 4 위
        JSR    move_by_pad              ; AFA0 bd7d27   이동, 벽 처리, 애니메이션
move_ret
        RTS                             ; AFA3 39
move_same_dir
        LDA    <<-3,X                   ; AFA4 a61d     결정하지 않는 프레임은 가던 대로
        BRA    move_dir                 ; AFA6 20f3

* ---- chase_flank: 주인공의 $16픽셀 위를 먼저 노리고, 거기 닿으면 $18프레임 동안 곧장 쫓는다
* 방 4, 5의 obj9와 방 6의 obj2가 쓴다.
chase_flank
        LDA    swoop_on                 ; AFA8 b631db   이미 직접 쫓는 중인가
        BNE    flank_swoop              ; AFAB 2640
        BSR    move_above_player        ; AFAD 8d21     위쪽 지점으로 이동
        LDA    <<-$0C,X                 ; AFAF a614     지점과의 X 차이 4픽셀 안
        SUBA   obj0_x                   ; AFB1 b02c04
        ADDA   #$04                     ; AFB4 8b04
        CMPA   #$08                     ; AFB6 8108
        BHI    flank_ret                ; AFB8 2215     아직 멀다
        LDA    obj0_y                   ; AFBA b62c06   지점과의 Y 차이 4픽셀 안
        ADDA   #$16                     ; AFBD 8b16     노리는 지점은 $16픽셀 위
        SUBA   <<-$0A,X                 ; AFBF a016
        ADDA   #$04                     ; AFC1 8b04
        CMPA   #$08                     ; AFC3 8108
        BHI    flank_ret                ; AFC5 2208     아직 멀다
        LDA    #$18                     ; AFC7 8618     $18프레임 직접 추적
        STA    swoop_time               ; AFC9 b731dc
        INC    swoop_on                 ; AFCC 7c31db   직접 추적 시작
flank_ret
        RTS                             ; AFCF 39

* ---- move_above_player: 주인공 위쪽 지점을 목표로 이동. 그 지점이 막혔으면 곧장 추적
move_above_player
        LDA    obj0_x                   ; AFD0 b62c04
        LDB    obj0_y                   ; AFD3 f62c06   $16픽셀 위
        ADDB   #$16                     ; AFD6 cb16
        JSR    point_blocked            ; AFD8 bdad1f   갈 수 있는 곳인가
        LBCS   chase_player             ; AFDB 1025ff7b 막혔으면 기본 추적
        LDA    <<-$0F,X                 ; AFDF a611
        CMPA   #$0A                     ; AFE1 810a     쓰러진 상태
        BEQ    enemy_down               ; AFE3 2714     일어나기 처리
        LDA    <<-3,X                   ; AFE5 a61d     이전 방향 보관
        PSHS   A                        ; AFE7 3402
        LDD    <probe_x                 ; AFE9 dc5c     검사했던 점이 목표
        BRA    chase_to_point           ; AFEB 209a     그 점을 향해 추적
flank_swoop
        JSR    chase_player             ; AFED bdaf5a   직접 추적
        DEC    swoop_time               ; AFF0 7a31dc   남은 시간
        BNE    flank_ret                ; AFF3 26da     아직 직접 추적 중
        CLR    swoop_on                 ; AFF5 7f31db   다시 위쪽 지점을 노린다
        RTS                             ; AFF8 39

* ---- enemy_down: 쓰러진 적(+1 = $0A). 시간이 다 되면 일어난다
* 옆으로 누운 적은 그림에 맞춰 X를 좌우로 4픽셀 흔든다. 원래 X는 +$36에 있다.
enemy_down
        DEC    <<-$0D,X                 ; AFF9 6a13     누워 있는 시간
        BNE    enemy_down_step          ; AFFB 2622     아직 누워 있다
        CLR    <<-$0F,X                 ; AFFD 6f11     평상시로
        CLR    <<-4,X                   ; AFFF 6f1c     새 그림부터 시작
        LDB    <$12,X                   ; B001 e68812   흔들던 적이었나 (+$22 비트 1)
        BITB   #$02                     ; B004 c502
        BEQ    enemy_down_stand         ; B006 2708     아니면 X는 그대로다
        LDB    <$26,X                   ; B008 e68826   +$36에 보관한 원래 X로
        STB    <<-$0C,X                 ; B00B e714     되돌린다
        STB    <$1C,X                   ; B00D e7881c   두 번째 스프라이트도
enemy_down_stand
        LDB    <<-3,X                   ; B010 e61d     가던 방향의 걷는 그림
        JSR    set_walk_anim            ; B012 bd7d56
        LDA    <<-$0A,X                 ; B015 a616     두 번째 스프라이트 Y를 다시 맞춘다
        ADDA   #$10                     ; B017 8b10
        STA    <$1E,X                   ; B019 a7881e
        INC    <<-$0D,X                 ; B01C 6c13     다음 프레임에 방향 결정
        RTS                             ; B01E 39
enemy_down_step
        JSR    anim_step                ; B01F bd6667   쓰러지는 애니메이션
        LDA    <$12,X                   ; B022 a68812   +$22 비트 1이 켜진 경우에만
        BITA   #$02                     ; B025 8502
        BEQ    enemy_down_ret           ; B027 2711     옆으로 눕는 처리가 필요 없다
        LDB    #$04                     ; B029 c604     4픽셀
        LDA    <<-7,X                   ; B02B a619     지금 그림의 속성
        BITA   #$20                     ; B02D 8520     비트 5(좌우 뒤집기 안 함)에 따라
        BEQ    enemy_down_shake         ; B02F 2701
        NEGB                            ; B031 50       반대쪽으로
enemy_down_shake
        ADDB   <$26,X                   ; B032 eb8826   원래 X + 또는 - 4
        STB    <<-$0C,X                 ; B035 e714     두 스프라이트 모두 옮긴다
        STB    <$1C,X                   ; B037 e7881c   두 번째 스프라이트
enemy_down_ret
        RTS                             ; B03A 39

* ---- chase_greedy: 6픽셀 앞만 살피며 쫓는 단순 추적. 8프레임마다 방향을 정한다
chase_greedy
        DEC    <<-$0D,X                 ; B03B 6a13     방향 결정까지 남은 프레임
        LBNE   move_same_dir            ; B03D 1026ff63 가던 대로
        LDA    #$08                     ; B041 8608     8프레임마다
        STA    <<-$0D,X                 ; B043 a713
        LDA    <<-3,X                   ; B045 a61d     이전 방향 보관
        PSHS   A                        ; B047 3402
        JSR    greedy_dir               ; B049 bdb187   방향 결정
        JMP    chase_apply              ; B04C 7eaf8f   이동

* ---- room5_enemies: 방 5의 적. 좌우로 움직이며 던지는 obj10(조리대의 요리사)을 처리한 뒤 방 4와 같은 추적자들을 돌린다
room5_enemies
        LDX    #obj10_ix                ; B04F 8e2e40
        LDA    <<-$0F,X                 ; B052 a611
        CMPA   #$0A                     ; B054 810a     obj10이 쓰러졌는가
        BEQ    room5_cook_down          ; B056 270a     쓰러진 동안은 던지지 않는다
        BSR    cook_throw               ; B058 8d0d     던지기 단계
        BSR    cook_move                ; B05A 8d17     좌우 이동
room5_rest
        JSR    room5_shots              ; B05C bdb121   던진 물건 두 개
        JMP    room4_enemies            ; B05F 7eaf09   추적자는 방 4와 같다
room5_cook_down
        JSR    enemy_down               ; B062 bdaff9   쓰러짐/일어나기
        BRA    room5_rest               ; B065 20f5

* ---- cook_throw: obj10의 던지기 단계(+2) 처리
cook_throw
        LDX    #obj10_ix                ; B067 8e2e40
        LDY    #cook_throw_tbl          ; B06A 108ef071
        LDA    <<-$0E,X                 ; B06E a612
        LSLA                            ; B070 48
        JMP    [A,Y]                    ; B071 6eb6

* ---- cook_move: obj10의 좌우 왕복. 속도는 마친 바퀴 수로 정한다
cook_move
        BSR    cook_turn                ; B073 8d1f     끝에 닿으면 방향 전환
        LDU    #cook_speed_tbl          ; B075 cef077   마친 바퀴 수별 속도
        LDA    <loops_done              ; B078 9683     마친 바퀴 수, 최대 3
        CMPA   #$03                     ; B07A 8103
        BLS    cook_move_speed          ; B07C 2302
        LDA    #$03                     ; B07E 8603     네 단계까지만
cook_move_speed
        LSLA                            ; B080 48
        LDD    A,U                      ; B081 ecc6     16비트 속도
        TST    <<3,X                    ; B083 6d03     +$13: 0 = 오른쪽, 아니면 왼쪽
        BEQ    cook_move_add            ; B085 2705
        COMA                            ; B087 43       왼쪽이면 부호를 바꾼다
        COMB                            ; B088 53
        ADDD   #$0001                   ; B089 c30001   2의 보수
cook_move_add
        ADDD   <<-$0C,X                 ; B08C e314     X 갱신
        STD    <<-$0C,X                 ; B08E ed14
        STA    <$1C,X                   ; B090 a7881c   두 번째 스프라이트도 같은 X
cook_move_ret
        RTS                             ; B093 39

* ---- cook_turn: 왕복 범위 X = $64-$9C의 끝에서 방향을 뒤집는다
cook_turn
        LDA    <<-$0C,X                 ; B094 a614
        LDB    <<3,X                    ; B096 e603     지금 방향
        BNE    cook_turn_left           ; B098 2607
        CMPA   #$9C                     ; B09A 819c     오른쪽 끝
        BCS    cook_move_ret            ; B09C 25f5     아직 끝이 아니다
        STA    <<3,X                    ; B09E a703     0이 아닌 값 = 왼쪽으로
        RTS                             ; B0A0 39
cook_turn_left
        CMPA   #$64                     ; B0A1 8164     왼쪽 끝
        BHI    cook_move_ret            ; B0A3 22ee     아직 끝이 아니다
        CLR    <<3,X                    ; B0A5 6f03     오른쪽으로
        RTS                             ; B0A7 39

* ---- cook_wait: 던지기 0단계. 난이도별 간격이 찰 때까지 센다
cook_wait
        LDA    <frame_lo                ; B0A8 9622
        ANDA   #$03                     ; B0AA 8403     4프레임마다 센다
        BNE    cook_animate             ; B0AC 261e
        INC    <<-$0D,X                 ; B0AE 6c13     기다린 시간
        LDB    #$05                     ; B0B0 c605     항목 5 = 던지는 간격
        LDY    #level_tbl_room5         ; B0B2 108eeed0 방 5의 난이도 표
        JSR    level_param              ; B0B6 bdadb9
        CMPB   <<-$0D,X                 ; B0B9 e113     간격이 찼는가
        BHI    cook_animate             ; B0BB 220f     아직 간격이 안 찼다
        LDD    #$DFD7                   ; B0BD ccdfd7   팔을 든 그림
        STA    <<-8,X                   ; B0C0 a718
        STB    <$20,X                   ; B0C2 e78820   위쪽 스프라이트의 타일
        LDA    #$20                     ; B0C5 8620     $20프레임 유지
        STA    <<-$0D,X                 ; B0C7 a713
        INC    <<-$0E,X                 ; B0C9 6c12     다음 단계
cook_ret
        RTS                             ; B0CB 39
cook_animate
        JMP    anim_step                ; B0CC 7e6667   기다리는 동안 애니메이션

* ---- cook_windup: 던지기 1단계. 두 번째 자세
cook_windup
        DEC    <<-$0D,X                 ; B0CF 6a13
        BNE    cook_ret                 ; B0D1 26f8     자세 유지
        LDA    #$10                     ; B0D3 8610     $10프레임 유지
        STA    <<-$0D,X                 ; B0D5 a713
        LDD    #$CCC4                   ; B0D7 ccccc4   던지기 직전 그림
        STA    <<-8,X                   ; B0DA a718
        STB    <$20,X                   ; B0DC e78820   위쪽 스프라이트의 타일
        INC    <<-$0E,X                 ; B0DF 6c12     던지기 단계로
        RTS                             ; B0E1 39

* ---- cook_release: 던지기 2단계. 빈 물건 객체(sub1, sub2)를 찾아 던진다
cook_release
        DEC    <<-$0D,X                 ; B0E2 6a13
        BNE    cook_ret                 ; B0E4 26e5     자세 유지
        LDD    #$CDC5                   ; B0E6 cccdc5   던진 그림
        STA    <<-8,X                   ; B0E9 a718
        STB    <$20,X                   ; B0EB e78820   위쪽 스프라이트의 타일
        CLR    <<-$0D,X                 ; B0EE 6f13     간격을 처음부터 다시 센다
        CLR    <<-$0E,X                 ; B0F0 6f12     다시 기다리는 단계로
        LDX    #sub1_ix                 ; B0F2 8e2fe8   첫 물건 칸
        LDB    #$02                     ; B0F5 c602     동시에 두 개까지
cook_release_find
        LDA    <<-$10,X                 ; B0F7 a610
        BNE    cook_release_next        ; B0F9 261f     이미 날아가는 중
        LDD    #$A370                   ; B0FB cca370   타일 $A3, 속성 $70
        STD    <<-8,X                   ; B0FE ed18
        STA    <<-$10,X                 ; B100 a710     사용 중 표시(0이 아닌 값)
        CLR    <<-$0E,X                 ; B102 6f12     조준 단계부터
        LDU    #obj10_on2               ; B104 ce2e58   손 위치 = 두 번째 스프라이트
        LDA    <<4,U                    ; B107 a644
        ADDA   #$04                     ; B109 8b04     X는 4픽셀 옆
        STA    <<-$0C,X                 ; B10B a714
        LDA    <<6,U                    ; B10D a646     Y도 4픽셀 옮긴 자리
        ADDA   #$04                     ; B10F 8b04
        STA    <<-$0A,X                 ; B111 a716
        LDA    #$04                     ; B113 8604     종류 4: 맞는 소리를 고르는 번호
        STA    <<-3,X                   ; B115 a71d
        STU    <<4,X                    ; B117 ef04     조준할 때 쓸 던진 쪽 좌표
        RTS                             ; B119 39
cook_release_next
        LEAX   <$20,X                   ; B11A 308820   다음 물건 칸
        DECB                            ; B11D 5a
        BNE    cook_release_find        ; B11E 26d7
        RTS                             ; B120 39

* ---- room5_shots: sub1, sub2의 던진 물건 처리
room5_shots
        LDX    #sub1_ix                 ; B121 8e2fe8   첫 물건 칸
room5_shots_loop
        LDA    <<-$10,X                 ; B124 a610     쓰지 않는 칸
        BEQ    room5_shots_next         ; B126 2703
        JSR    shot_update              ; B128 bdb22c   조준, 비행, 소멸
room5_shots_next
        LEAX   <$20,X                   ; B12B 308820
        CMPX   #$3028                   ; B12E 8c3028   sub3부터는 다루지 않는다
        BCS    room5_shots_loop         ; B131 25f1
        RTS                             ; B133 39

* ---- spawn_chaser: 주인공이 들어온 문 자리에 obj1을 만든다
spawn_chaser
        LDX    #obj1_ix                 ; B134 8e2c48   obj1을 추적자로 쓴다
        INC    <<-$10,X                 ; B137 6c10     두 스프라이트 모두 사용
        INC    <$18,X                   ; B139 6c8818   두 번째 스프라이트
        INC    <<-$0D,X                 ; B13C 6c13     곧 방향을 정하도록 1
        LDD    <entry_x                 ; B13E dc87     주인공이 들어온 문의 위치
        STA    <<-$0C,X                 ; B140 a714
        STA    <$1C,X                   ; B142 a7881c   두 번째 스프라이트 X
        STB    <<-$0A,X                 ; B145 e716
        ADDB   #$10                     ; B147 cb10     두 번째 스프라이트는 16픽셀 위
        STB    <$1E,X                   ; B149 e7881e
        LDA    <stage                   ; B14C 9671     방에 따라 시작 값이 다르다
        CMPA   #$01                     ; B14E 8101     복도(방 1, 3)인가
        BNE    spawn_chaser_room3       ; B150 2602     아니면 방 3인지 본다
        BRA    spawn_chaser_corridor    ; B152 2004
spawn_chaser_room3
        CMPA   #$03                     ; B154 8103
        BNE    spawn_chaser_speed       ; B156 2604     보통 방
spawn_chaser_corridor
        LDA    #$08                     ; B158 8608     복도 추적은 아래로 가는 것부터 시작
        STA    <<8,X                    ; B15A a708     8 = 아래 비트
spawn_chaser_speed
        LDB    <stage                   ; B15C d671
        LSLB                            ; B15E 58
        LDY    #room_level_tbl          ; B15F 108eef82 방마다 다른 난이도 표
        LDY    B,Y                      ; B163 10aea5   이 방의 난이도 표
        CLRB                            ; B166 5f       항목 0 = 추적자 속도
        JSR    level_param              ; B167 bdadb9
        ORB    #$20                     ; B16A ca20     캐릭터 종류 1
        STB    <$17,X                   ; B16C e78817   종류와 속도를 함께 저장
        LDA    <entry_zone              ; B16F 968a     복도에서 들어온 구간 번호
        STA    <<-$0E,X                 ; B171 a712     복도 구간
        LDA    #$01                     ; B173 8601     +$17의 우회 방향 값
        STA    <<7,X                    ; B175 a707
        STA    <<-3,X                   ; B177 a71d     방향 = 아래
        CLR    <<-4,X                   ; B179 6f1c     그림을 바로 바꾸도록 시간 0
        LDD    #$DD6B                   ; B17B ccdd6b   아래로 걷는 그림
        STD    <<-6,X                   ; B17E ed1a
        JSR    anim_step                ; B180 bd6667
        JSR    set_dir_velocity         ; B183 bd7dd4   속도 성분 계산
        RTS                             ; B186 39

* ---- greedy_dir: 목표 쪽 두 방향 중 6픽셀 앞이 비어 있는 것을 고른다
* 지금 방향이 목표 쪽이고 앞이 비어 있으면 유지, 막히면 다른 축으로, 그것도 막히면 그 반대로 간다.
greedy_dir
        LDA    obj0_x                   ; B187 b62c04   목표 = 주인공
        LDB    obj0_y                   ; B18A f62c06
        STD    <chase_x                 ; B18D dd5a
        JSR    aim_target               ; B18F bdaa86   목표 쪽 가로/세로 방향 계산
        LDA    <<-3,X                   ; B192 a61d
        ASRA                            ; B194 47       비트 0 = 세로로 가는 중
        BCC    greedy_dir_h             ; B195 2404     가로로 가는 중
        LDA    <want_dir_v              ; B197 9657     같은 축에서 목표 쪽 방향
        BRA    greedy_dir_cmp           ; B199 2002
greedy_dir_h
        LDA    <want_dir_h              ; B19B 9656
greedy_dir_cmp
        CMPA   <<-3,X                   ; B19D a11d
        BNE    greedy_dir_away          ; B19F 2636     목표에서 멀어지는 중
        BSR    ahead_point_dir          ; B1A1 8d19     바로 앞의 점
        JSR    point_blocked            ; B1A3 bdad1f   막혔는가
        BCC    greedy_dir_ret           ; B1A6 2411     비어 있으면 그대로
        BSR    other_axis_dir           ; B1A8 8d1d     다른 축의 목표 쪽 방향
        PSHS   A                        ; B1AA 3402
        BSR    ahead_point_dir          ; B1AC 8d0e     그쪽 앞을 검사
        JSR    point_blocked            ; B1AE bdad1f   막혔는가
        PULS   A                        ; B1B1 3502
        BCC    greedy_dir_set           ; B1B3 2402     비었으면 그쪽으로
        BSR    reverse_dir              ; B1B5 8d1b     막혔으면 그 반대쪽
greedy_dir_set
        STA    <<-3,X                   ; B1B7 a71d
greedy_dir_ret
        RTS                             ; B1B9 39

* ---- ahead_point: 지금 방향으로 6픽셀 앞의 점 (A = X, B = Y)
ahead_point
        LDA    <<-3,X                   ; B1BA a61d

* ---- ahead_point_dir: 방향 A로 6픽셀 앞의 점
ahead_point_dir
        LDU    #ahead_offset            ; B1BC cef07f   방향별 (dx, dy)
        LSLA                            ; B1BF 48
        LDD    A,U                      ; B1C0 ecc6     A = dx, B = dy
        ADDA   <<-$0C,X                 ; B1C2 ab14     자기 위치에 더한다
        ADDB   <<-$0A,X                 ; B1C4 eb16
        RTS                             ; B1C6 39

* ---- other_axis_dir: 지금과 다른 축에서 목표 쪽 방향
other_axis_dir
        LDA    <<-3,X                   ; B1C7 a61d
        ASRA                            ; B1C9 47
        BCC    other_axis_dir_v         ; B1CA 2403     가로로 가는 중이면 세로 방향을
        LDA    <want_dir_h              ; B1CC 9656     세로로 가는 중이면 가로 방향을
        RTS                             ; B1CE 39
other_axis_dir_v
        LDA    <want_dir_v              ; B1CF 9657
        RTS                             ; B1D1 39

* ---- reverse_dir: 방향 A의 반대
reverse_dir
        ADDA   #$02                     ; B1D2 8b02     두 칸 돌리면 반대
        ANDA   #$03                     ; B1D4 8403
        RTS                             ; B1D6 39
greedy_dir_away
        BSR    other_axis_dir           ; B1D7 8dee     목표에서 멀어지는 중이면 먼저 다른 축을 본다
        PSHS   A                        ; B1D9 3402
        BSR    ahead_point_dir          ; B1DB 8ddf
        JSR    point_blocked            ; B1DD bdad1f   그쪽이 비었는가
        PULS   A                        ; B1E0 3502
        BCC    greedy_dir_store         ; B1E2 240b     비었으면 바로 꺾는다
        BSR    ahead_point              ; B1E4 8dd4     아니면 가던 방향
        JSR    point_blocked            ; B1E6 bdad1f   막혔는가
        BCC    greedy_dir_done          ; B1E9 2406     비었으면 유지
        BSR    other_axis_dir           ; B1EB 8dda     둘 다 막히면 다른 축의 반대쪽
        BSR    reverse_dir              ; B1ED 8de3
greedy_dir_store
        STA    <<-3,X                   ; B1EF a71d
greedy_dir_done
        RTS                             ; B1F1 39

* ---- room6_enemies: 방 6의 적 obj1, obj2, obj3과 장식 객체
room6_enemies
        LDX    #obj1_ix                 ; B1F2 8e2c48
        LDD    room_timer               ; B1F5 fc30ab   방에 머문 시간
        CMPD   #$0F00                   ; B1F8 10830f00 이 방은 $0F00프레임이면
        BCS    room6_move               ; B1FC 2511     아직 시간 전
        BHI    room6_move               ; B1FE 220f     꼭 $0F00프레임째에만 속도를 올린다
        JSR    set_max_speed            ; B200 bdaf4d   셋 모두 최고 속도
        LDX    #obj2_ix                 ; B203 8e2c80
        JSR    set_max_speed            ; B206 bdaf4d
        LDX    #obj3_ix                 ; B209 8e2cb8
        JSR    set_max_speed            ; B20C bdaf4d
room6_move
        JSR    garden_scenery           ; B20F bdbddf   obj12, 13, sub0의 장식
        LDX    #obj1_ix                 ; B212 8e2c48
        JSR    chase_player             ; B215 bdaf5a   obj1은 곧장 추적
        LDX    #obj2_ix                 ; B218 8e2c80
        JSR    chase_flank              ; B21B bdafa8   obj2는 주인공 위쪽으로 돌아온다
        LDX    #obj3_ix                 ; B21E 8e2cb8
        JMP    chase_player             ; B221 7eaf5a   obj3도 곧장 추적

* 참조가 없는 코드: sub0의 던진 쪽을 obj1로 정하고 shot_update로 이어진다. 비슷한 일은 $A9D7에서 한다.
        LDX    #sub0_ix                 ; B224 8e2fc8   던진 물건 sub0
        LDU    #obj1_on2                ; B227 ce2c60   던진 쪽 = obj1의 두 번째 스프라이트
        STU    <<4,X                    ; B22A ef04

* ---- shot_update: 던진 물건 하나의 단계(+2) 처리. X = 물건+$10
shot_update
        LDU    #shot_tbl                ; B22C cef087
        LDA    <<-$0E,X                 ; B22F a612     물건의 단계
        LSLA                            ; B231 48
        JMP    [A,U]                    ; B232 6ed6

* ---- shot_aim: 0단계. 주인공을 향한 속도 계산을 작업 $10에 맡긴다
shot_aim
        LDU    <<4,X                    ; B234 ee04     던진 쪽
        LDY    #obj0_on2                ; B236 108e2c28 목표 = 주인공의 두 번째 스프라이트
        LDA    aim_lock                 ; B23A b63100   다른 물건이 계산 중이면 기다린다
        BNE    shot_aim_ret             ; B23D 260f     차례를 기다린다
        BSR    aim_setup                ; B23F 8d0e     두 점의 좌표와 거리 준비
        LDD    #$1000                   ; B241 cc1000   작업 $10 = 속도 계산
        STA    <task_busy               ; B244 976a     끝나면 작업이 0으로 만든다
        STA    aim_lock                 ; B246 b73100   계산기 점유
        JSR    post_task                ; B249 bd6643   배경 작업으로 계산
        INC    <<-$0E,X                 ; B24C 6c12     계산 결과를 기다리는 단계로
shot_aim_ret
        RTS                             ; B24E 39

* ---- aim_setup: 던진 쪽 U와 목표 Y의 좌표를 조준 변수에 넣는다
* $310A/B = 출발점, $310C/D = 목표, $310E/F = 가로/세로 거리(어느 쪽이든 $80 이상이면 둘 다 절반), aim_shot = X
aim_setup
        LDA    <<4,U                    ; B24F a644     출발 X
        STA    aim_from_x               ; B251 b7310a   출발점 X 저장
        SUBA   <<4,Y                    ; B254 a024     가로 거리의 절댓값
        BCC    aim_setup_y              ; B256 2401
        NEGA                            ; B258 40
aim_setup_y
        LDB    <<6,U                    ; B259 e646     출발 Y
        STB    aim_from_y               ; B25B f7310b   출발점 Y 저장
        SUBB   <<6,Y                    ; B25E e026     세로 거리의 절댓값
        BCC    aim_setup_scale_x        ; B260 2401
        NEGB                            ; B262 50
aim_setup_scale_x
        CMPA   #$80                     ; B263 8180     가로 거리가 너무 크면
        BCS    aim_setup_scale_y        ; B265 2502     세로 거리 검사로
        LSRA                            ; B267 44       비율을 지키며 둘 다 절반
        LSRB                            ; B268 54
aim_setup_scale_y
        CMPB   #$80                     ; B269 c180     세로 거리도 같은 처리
        BCS    aim_setup_store          ; B26B 2502
        LSRA                            ; B26D 44       둘 다 절반
        LSRB                            ; B26E 54
aim_setup_store
        STD    aim_dx                   ; B26F fd310e   가로, 세로 거리
        LDA    <<4,Y                    ; B272 a624     목표 좌표
        LDB    <<6,Y                    ; B274 e626
        STD    aim_to_x                 ; B276 fd310c
        STX    aim_shot                 ; B279 bf3101   속도를 받을 객체
        RTS                             ; B27C 39

* ---- shot_launch: 1단계. 계산이 끝나면 소리를 내고 날아간다
shot_launch
        LDA    <task_busy               ; B27D 966a     아직 계산 중
        BNE    shot_ret                 ; B27F 260a     다음 프레임에 다시 확인
        CLR    aim_lock                 ; B281 7f3100   계산기를 놓아준다
        LDU    <<4,X                    ; B284 ee04
        JSR    snd_throw                ; B286 bdbcda   던지는 소리 $06
        INC    <<-$0E,X                 ; B289 6c12     비행 단계로
shot_ret
        RTS                             ; B28B 39

* ---- shot_fly: 2단계. 벽이나 가구에 닿을 때까지 날아간다
shot_fly
        JSR    add_velocity             ; B28C bdb3b1   속도만큼 이동
        JSR    spin_shot                ; B28F bdb3f8   빙글빙글 도는 그림
        JSR    check_missile            ; B292 bd9ad2   부딪혔는가(C = 1)
        BCC    shot_ret                 ; B295 24f4     아직 날아가는 중

* ---- shot_hit: 부딪힌 물건. $18프레임 남아 있다가 사라지게 하고 소리를 낸다
shot_hit
        LDA    #$18                     ; B297 8618     남아 있는 시간
        STA    <<-$0D,X                 ; B299 a713
        INC    <<-$0E,X                 ; B29B 6c12     다음 단계

* ---- shot_hit_sound: 물건 종류(+$0D의 아래 4비트: 0, 2, 4)에 맞는 소리
shot_hit_sound
        LDU    #shot_sound_tbl          ; B29D cef091
        LDA    <<-3,X                   ; B2A0 a61d
        ANDA   #$0F                     ; B2A2 840f     종류 번호만
        JMP    [A,U]                    ; B2A4 6ed6     종류가 곧 표의 바이트 위치

* ---- shot_linger: 3단계. 부딪힌 자리에 잠시 남는다
shot_linger
        DEC    <<-$0D,X                 ; B2A6 6a13
        BNE    shot_ret                 ; B2A8 26e1     아직 남아 있는다
        INC    <<-$0E,X                 ; B2AA 6c12     시간이 다 되면 지우기
        RTS                             ; B2AC 39

* ---- shot_remove: 4단계. 물건 칸을 비운다
shot_remove
        LDD    #$0000                   ; B2AD cc0000
        STA    <<-$10,X                 ; B2B0 a710     사용 안 함
        STD    <<-$0E,X                 ; B2B2 ed12     단계와 시간도 0
        STA    <<3,X                    ; B2B4 a703
        RTS                             ; B2B6 39

* ---- volley_update: 방 0에서 학생들이 한꺼번에 던지는 공격 (volley_step별 처리)
volley_update
        LDA    volley_step              ; B2B7 b63104   진행 단계
        LDU    #volley_tbl              ; B2BA cef097
        LSLA                            ; B2BD 48
        JMP    [A,U]                    ; B2BE 6ed6

* ---- volley_wait: 0단계. 조건이 맞으면 던질 학생을 찾는다
* 첫 바퀴에서는 $3C00프레임(약 4분 16초)이 지난 뒤에만, 그 뒤 바퀴에서는 $2000프레임이 지났거나 주인공 Y가 $90보다 클 때 던진다.
* 시간은 방 0 전용 시계 $2F95로 잰다. mikie에서는 room_timer로 바뀌어 $2F95를 읽는 곳이 없어졌다.
volley_wait
        LDA    aim_lock                 ; B2C0 b63100   조준 계산기를 쓰는 중
        BNE    volley_ret               ; B2C3 264c     다음 기회에
        LDA    <loops_done              ; B2C5 9683     첫 바퀴인가
        BEQ    volley_first_round       ; B2C7 2750     첫 바퀴에는 시간 조건만 본다
        LDD    room0_timer              ; B2C9 fc2f95   방에 머문 시간
        CMPD   #$2000                   ; B2CC 10832000
        BHI    volley_timed             ; B2D0 2208     오래 있었으면 주기적으로 공격
        LDA    obj0_y                   ; B2D2 b62c06   주인공이 방 위쪽에 있는가
        CMPA   #$90                     ; B2D5 8190
        BHI    volley_high              ; B2D7 220c     거기 있으면 공격
        RTS                             ; B2D9 39
volley_timed
        LDB    <frame_lo                ; B2DA d622
        ANDB   #$FF                     ; B2DC c4ff     256프레임마다 한 번
        BNE    volley_ret               ; B2DE 2631     때가 아니다
        LDA    obj0_y2                  ; B2E0 b62c2e   목표 = 주인공의 두 번째 스프라이트 Y
        BRA    volley_target            ; B2E3 2005
volley_high
        LDA    obj0_y                   ; B2E5 b62c06
        ADDA   #$30                     ; B2E8 8b30     목표를 주인공보다 $30픽셀 위로 잡는다
volley_target
        STA    fly_target_y             ; B2EA b7311b   가짜 객체의 Y 자리(volley_src + 6)
        LDA    obj0_x                   ; B2ED b62c04   목표 X = 주인공
        STA    fly_target_x             ; B2F0 b73119   가짜 객체의 X 자리(volley_src + 4)
        LDU    #obj2_on                 ; B2F3 ce2c70   객체 2-10 = 학생 아홉 명
        LDB    #$09                     ; B2F6 c609
volley_find
        LDA    ,U                       ; B2F8 a6c4     없는 학생
        BEQ    volley_find_next         ; B2FA 2716
        LDA    <<3,U                    ; B2FC a643     +3이 0이 아니면 던지지 않는다
        BNE    volley_find_next         ; B2FE 2612     던질 수 없는 학생
        STU    volley_src               ; B300 ff3115   던지는 학생
        LDX    #sub1_ix                 ; B303 8e2fe8   첫 물건 칸
        LDA    #$02                     ; B306 8602
        STA    aim_lock                 ; B308 b73100   조준 계산기 점유
        STX    aim_shot                 ; B30B bf3101
        INC    volley_step              ; B30E 7c3104   조준 단계로
volley_ret
        RTS                             ; B311 39
volley_find_next
        LEAU   <$38,U                   ; B312 33c838   다음 학생
        DECB                            ; B315 5a
        BNE    volley_find              ; B316 26e0     아홉 명을 다 본다
        RTS                             ; B318 39
volley_first_round
        LDD    room0_timer              ; B319 fc2f95   방 0 전용 시계
        CMPD   #$3C00                   ; B31C 10833c00 첫 바퀴는 $3C00프레임(약 4분 16초)이 지나야
        BHI    volley_timed             ; B320 22b8     주기적으로 공격
        RTS                             ; B322 39

* ---- volley_aim: 1단계. 학생 한 명분의 속도 계산을 요청한다
volley_aim
        LDX    aim_shot                 ; B323 be3101   결과를 받을 물건
        LDU    volley_src               ; B326 fe3115   던지는 학생
        LDY    #volley_src              ; B329 108e3115 volley_src를 객체로 보면 +4/+6이 목표 좌표
        JSR    aim_setup                ; B32D bdb24f   출발점과 목표 준비
        LDD    #$1000                   ; B330 cc1000   작업 $10 = 속도 계산
        STA    <task_busy               ; B333 976a
        JSR    post_task                ; B335 bd6643
        INC    volley_step              ; B338 7c3104   결과 기다리기
        RTS                             ; B33B 39

* ---- volley_next: 2단계. 다음 학생이 있으면 다시 조준하고, 없으면 물건들을 한꺼번에 내보낸다
volley_next
        LDA    <task_busy               ; B33C 966a     아직 계산 중
        BNE    volley_next_ret          ; B33E 2670     다음 프레임에 다시 확인
        LDU    volley_src               ; B340 fe3115   방금 계산한 학생의 다음부터
        LEAU   <$38,U                   ; B343 33c838
volley_next_find
        LDA    ,U                       ; B346 a6c4     없는 학생
        BEQ    volley_next_skip         ; B348 2711
        LDA    <<3,U                    ; B34A a643     던지지 않는 학생
        BNE    volley_next_skip         ; B34C 260d
        LDX    aim_shot                 ; B34E be3101   다음 물건 칸
        LEAX   <$20,X                   ; B351 308820
        CMPX   #$3088                   ; B354 8c3088   ? 다섯 칸까지 계산하지만 아래에서는 네 개만 내보낸다
        BCS    volley_aim_again         ; B357 254e     칸이 남았으면 다시 조준
        BRA    volley_launch            ; B359 2009     칸이 다 찼으면 내보내기
volley_next_skip
        LEAU   <$38,U                   ; B35B 33c838
        CMPU   #obj11_on                ; B35E 11832e68 객체 10까지
        BCS    volley_next_find         ; B362 25e2     남은 학생 계속 찾기
volley_launch
        LDX    #sub1_on                 ; B364 8e2fd8   이번에는 +0 기준 주소
        LDU    #obj2_on                 ; B367 ce2c70   학생을 처음부터 다시 훑는다
volley_launch_loop
        TST    ,U                       ; B36A 6dc4     없는 학생
        BEQ    volley_launch_next       ; B36C 2724
        TST    <<3,U                    ; B36E 6d43     던지지 않는 학생
        BNE    volley_launch_next       ; B370 2620
        INC    ,X                       ; B372 6c84     물건 사용 시작
        LDA    <$2C,U                   ; B374 a6c82c   출발점 = 학생의 두 번째 스프라이트
        STA    <<4,X                    ; B377 a704
        LDA    <$2E,U                   ; B379 a6c82e   출발 Y
        STA    <<6,X                    ; B37C a706
        LDD    #$A270                   ; B37E cca270   타일 $A2, 속성 $70
        STD    <<8,X                    ; B381 ed08
        CLR    <<$0D,X                  ; B383 6f0d     종류 0: 맞는 소리 $29
        LEAX   <$20,X                   ; B385 308820   다음 물건 칸
        CMPX   #popup_on                ; B388 8c3078   ? 결과를 쓰지 않는 비교(바로 다음 비교로 덮인다)
        CMPX   #$3058                   ; B38B 8c3058   네 개를 채우면 끝
        BCS    volley_launch_next       ; B38E 2502
        BRA    volley_started           ; B390 2009
volley_launch_next
        LEAU   <$38,U                   ; B392 33c838
        CMPU   #obj11_on                ; B395 11832e68 객체 10까지
        BCS    volley_launch_loop       ; B399 25cf     남은 학생 계속
volley_started
        LDA    #$D0                     ; B39B 86d0     공격이 이어지는 시간
        STA    volley_time              ; B39D b73118
        CLR    aim_lock                 ; B3A0 7f3100   조준 계산기를 놓아준다
        INC    volley_step              ; B3A3 7c3104   비행 단계로
        RTS                             ; B3A6 39
volley_aim_again
        STX    aim_shot                 ; B3A7 bf3101   다음 물건 칸
        STU    volley_src               ; B3AA ff3115   다음 학생
        DEC    volley_step              ; B3AD 7a3104   조준 단계로 되돌아간다
volley_next_ret
        RTS                             ; B3B0 39

* ---- add_velocity: 속도(+$0E, +$10)를 좌표(+4, +6)에 더한다
add_velocity
        LDD    <<-$0C,X                 ; B3B1 ec14     X
        ADDD   <<-2,X                   ; B3B3 e31e
        STD    <<-$0C,X                 ; B3B5 ed14
        LDD    <<-$0A,X                 ; B3B7 ec16     Y
        ADDD   ,X                       ; B3B9 e384
        STD    <<-$0A,X                 ; B3BB ed16
        RTS                             ; B3BD 39

* ---- volley_fly: 3단계. $D0프레임 동안 물건 네 개를 움직인다
volley_fly
        LDX    #sub1_ix                 ; B3BE 8e2fe8
        DEC    volley_time              ; B3C1 7a3118   공격 시간이 끝났는가
        BNE    volley_fly_all           ; B3C4 2604     아직 공격 중
        CLR    volley_step              ; B3C6 7f3104   처음 단계로
        RTS                             ; B3C9 39
volley_fly_all
        LDA    #$04                     ; B3CA 8604     물건 네 칸
        STA    <tmp_50                  ; B3CC 9750
volley_fly_loop
        TST    <<-$10,X                 ; B3CE 6d10     쓰지 않는 칸
        BEQ    volley_fly_next          ; B3D0 271e
        LDA    <<-$0E,X                 ; B3D2 a612     물건마다의 단계
        LSLA                            ; B3D4 48
        LDY    #volley_shot_tbl         ; B3D5 108ef09f 비행, 멈춤, 소멸
        JSR    [A,Y]                    ; B3D9 adb6     물건마다의 처리
        BRA    volley_fly_next          ; B3DB 2013

* ---- volley_shot_fly: 날아가는 중. shot_fly와 같은 일을 한다
volley_shot_fly
        BSR    spin_shot                ; B3DD 8d19     도는 그림
        BSR    add_velocity             ; B3DF 8dd0     속도만큼 이동
        JSR    check_missile            ; B3E1 bd9ad2   부딪혔는가
        BCC    volley_shot_ret          ; B3E4 2403     아직 날아가는 중
        JSR    shot_hit                 ; B3E6 bdb297   부딪힌 처리
volley_shot_ret
        RTS                             ; B3E9 39

* ---- volley_shot_linger: 부딪힌 자리에 잠시 남는다
volley_shot_linger
        JMP    shot_linger              ; B3EA 7eb2a6

* ---- volley_shot_remove: 물건 칸을 비운다
volley_shot_remove
        JMP    shot_remove              ; B3ED 7eb2ad
volley_fly_next
        LEAX   <$20,X                   ; B3F0 308820   다음 물건 칸
        DEC    <tmp_50                  ; B3F3 0a50
        BNE    volley_fly_loop          ; B3F5 26d7
        RTS                             ; B3F7 39

* ---- spin_shot: 8프레임마다 좌우와 상하를 함께 뒤집어 도는 것처럼 보이게 한다
spin_shot
        LDA    <frame_lo                ; B3F8 9622
        ANDA   #$07                     ; B3FA 8407     8프레임마다
        BNE    spin_shot_ret            ; B3FC 2606     이번 프레임은 그대로
        LDA    <<-7,X                   ; B3FE a619
        EORA   #$30                     ; B400 8830     속성의 뒤집기 비트 두 개
        STA    <<-7,X                   ; B402 a719
spin_shot_ret
        RTS                             ; B404 39
