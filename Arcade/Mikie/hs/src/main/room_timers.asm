* room_timers.asm - $9B7F 부터

* ---- room_common: 게임 중 매 프레임 하는 공통 처리 ($684F에서 부른다)
room_common
        BSR    enter_countdown          ; 9B7F 8d0a     상대가 들어올 때까지의 시간
        LBSR   room_clock               ; 9B81 170109   방 경과 시간과 난이도
        BSR    caught_check             ; 9B84 8d12     붙잡혔는가
        BSR    bonus_life               ; 9B86 8d18     보너스 잔기
        BSR    chaser_flinch            ; 9B88 8d4e     가까이 선 상대의 멈칫
        RTS                             ; 9B8A 39

* ---- enter_countdown: 쫓아오는 상대가 방에 들어오기까지 $2989를 센다
enter_countdown
        LDA    <chase_delay             ; 9B8B 9689     기다리는 중이 아니면 끝
        BEQ    enter_countdown_rts      ; 9B8D 2708
        DEC    <chase_delay             ; 9B8F 0a89     1프레임 지났다
        BNE    enter_countdown_rts      ; 9B91 2604
        LDA    #$01                     ; 9B93 8601     시간이 되면
        STA    <enter_step              ; 9B95 9786     들어오는 동작을 시작($2986 = 1)
enter_countdown_rts
        RTS                             ; 9B97 39

* ---- caught_check: 충돌 판정 $C419이 $29B2를 세우면 주인공이 잡힌 장면으로 넘긴다
caught_check
        LDB    <player_caught           ; 9B98 d6b2     잡혔는가
        BEQ    caught_rts               ; 9B9A 2703
        JSR    on_player_caught         ; 9B9C bd6858   game_state를 6으로 바꾼다
caught_rts
        RTS                             ; 9B9F 39

* ---- bonus_life: 점수가 다음 보너스 점수에 닿으면 잔기를 하나 준다
* bonus_repeat가 0이면 한 번만 준다. 0이 아니면 bonus_step씩 올려 가며 계속 준다.
* 비교하는 것은 점수의 상위 2바이트(만 점 단위, BCD)뿐이다.
* ? next_bonus가 9999를 넘으면 자리올림이 사라져 매 프레임 잔기가 늘 수 있다(점수 99,990,000 이상에서만).
bonus_life
        TST    <game_active             ; 9BA0 0d20     데모에서는 주지 않는다
        BEQ    bonus_life_rts           ; 9BA2 2733
        LDX    #score                   ; 9BA4 8e297c
        LDD    ,X                       ; 9BA7 ec84     점수 상위 2바이트
        CMPD   <next_bonus              ; 9BA9 109376   다음 보너스 점수와 비교
        BCS    bonus_life_rts           ; 9BAC 2529
        TST    <bonus_repeat            ; 9BAE 0d44     되풀이 설정인가
        BNE    bonus_life_give          ; 9BB0 2604
        TST    <bonus_given             ; 9BB2 0d75     한 번만 주는 설정이면 이미 줬는지 본다
        BNE    bonus_life_rts           ; 9BB4 2621
bonus_life_give
        LDA    #$01                     ; 9BB6 8601     줬다고 표시
        STA    <bonus_given             ; 9BB8 9775
        JSR    snd_extra_life           ; 9BBA bdbd16   잔기 추가 효과음 (사운드 $12)
        INC    <player_state            ; 9BBD 0c70     잔기 +1
        LDD    #$0B00                   ; 9BBF cc0b00   작업 $0B 요청. 잔기 표시를 다시 그린다
        JSR    post_task                ; 9BC2 bd6643
        TST    <bonus_repeat            ; 9BC5 0d44     한 번만 주는 설정이면 끝
        BEQ    bonus_life_rts           ; 9BC7 270e
        LDA    <next_bonus_lo           ; 9BC9 9677     다음 보너스 점수를 BCD로 더한다
        ADDA   <bonus_step_lo           ; 9BCB 9b46     간격 하위
        DAA                             ; 9BCD 19
        STA    <next_bonus_lo           ; 9BCE 9777
        LDA    <next_bonus              ; 9BD0 9676     상위 바이트와 자리올림
        ADCA   <extend_step             ; 9BD2 9945     간격 상위
        DAA                             ; 9BD4 19
        STA    <next_bonus              ; 9BD5 9776
bonus_life_rts
        RTS                             ; 9BD7 39

* ---- chaser_flinch: 상대(obj1)가 주인공과 정해진 거리만큼 떨어지면 56프레임 동안 멈칫하게 한다
* 두 사람이 같은 방향이나 정반대 방향을 볼 때만, 거리가 flinch_dist_x/flinch_dist_y의 한 값과 같을 때만 걸린다.
* 멈칫하는 동안(+$22 비트 0) 상대의 추적 처리는 건너뛰고($A756 등) 두 그림을 번갈아 보여준다. ? 화내거나 손을 뻗는 동작으로 보인다.
* 방 1, 3, 6에는 없다.
chaser_flinch
        LDA    <stage                   ; 9BD8 9671
        CMPA   #$01                     ; 9BDA 8101     복도
        BEQ    bonus_life_rts           ; 9BDC 27f9
        CMPA   #$03                     ; 9BDE 8103     복도
        BEQ    bonus_life_rts           ; 9BE0 27f5
        CMPA   #$06                     ; 9BE2 8106     방 6
        BEQ    bonus_life_rts           ; 9BE4 27f1
        LDX    #obj1_ix                 ; 9BE6 8e2c48   X = 상대
        LDU    #obj0_ix                 ; 9BE9 ce2c10   U = 주인공
        LDA    <<-$10,X                 ; 9BEC a610     상대가 없으면 끝
        BEQ    bonus_life_rts           ; 9BEE 27e7
        LDA    <$12,X                   ; 9BF0 a68812   이미 멈칫하는 중인가
        BITA   #$01                     ; 9BF3 8501
        LBNE   flinch_anim              ; 9BF5 10260071 그림을 바꾸러
        LDA    <<-$0F,X                 ; 9BF9 a611     기절해 있으면
        CMPA   #$0A                     ; 9BFB 810a
        BEQ    bonus_life_rts           ; 9BFD 27d8     하지 않는다
        LDA    throwing                 ; 9BFF b631d8   물건을 던지는 중이면
        BNE    bonus_life_rts           ; 9C02 26d3     하지 않는다
        LDB    <<-3,U                   ; 9C04 e65d     주인공의 방향
        CMPB   <<-3,X                   ; 9C06 e11d     상대와 같은 방향
        BEQ    flinch_same_dir          ; 9C08 270c
        ADDB   #$02                     ; 9C0A cb02     정반대 방향으로 바꿔 비교
        ANDB   #$03                     ; 9C0C c403
        CMPB   <<-3,X                   ; 9C0E e11d
        BNE    bonus_life_rts           ; 9C10 26c5     둘 다 아니면 끝
        LDB    #$02                     ; 9C12 c602     거리표의 둘째 쌍(마주 보거나 등질 때)
        BRA    flinch_distance          ; 9C14 2001
flinch_same_dir
        CLRB                            ; 9C16 5f       첫째 쌍(같은 방향)
flinch_distance
        LDA    <<-3,U                   ; 9C17 a65d     상하 방향인가
        RORA                            ; 9C19 46
        BCS    flinch_vertical          ; 9C1A 2521     세로 거리로 잰다
        LDA    <<-$0C,U                 ; 9C1C a654     가로 거리
        LDY    #flinch_dist_x           ; 9C1E 108ee055 가로용 거리표
        LEAY   B,Y                      ; 9C22 31a5
        SUBA   <<-$0C,X                 ; 9C24 a014
        BCC    flinch_check_x           ; 9C26 2401     절댓값으로
        NEGA                            ; 9C28 40
flinch_check_x
        CMPA   ,Y+                      ; 9C29 a1a0     상한보다 멀다
        BHI    flinch_rts               ; 9C2B 223c
        CMPA   ,Y                       ; 9C2D a1a4     하한보다 가깝다
        BLS    flinch_rts               ; 9C2F 2338
        LDA    <<-$0A,U                 ; 9C31 a656     높이 차이는 12픽셀 이내
        SUBA   <<-$0A,X                 ; 9C33 a016
        ADDA   #$0C                     ; 9C35 8b0c
        CMPA   #$18                     ; 9C37 8118
        BHI    flinch_rts               ; 9C39 222e     벗어났다
        BRA    flinch_start             ; 9C3B 201f
flinch_vertical
        LDA    <<-$0A,U                 ; 9C3D a656     세로 거리
        LDY    #flinch_dist_y           ; 9C3F 108ee059 세로용 거리표
        LEAY   B,Y                      ; 9C43 31a5
        SUBA   <<-$0A,X                 ; 9C45 a016
        BCC    flinch_check_y           ; 9C47 2401     절댓값으로
        NEGA                            ; 9C49 40
flinch_check_y
        CMPA   ,Y+                      ; 9C4A a1a0     상한보다 멀다
        BHI    flinch_rts               ; 9C4C 221b
        CMPA   ,Y                       ; 9C4E a1a4     하한보다 가깝다
        BLS    flinch_rts               ; 9C50 2317
        LDA    <<-$0C,U                 ; 9C52 a654     가로 차이는 16픽셀 이내
        SUBA   <<-$0C,X                 ; 9C54 a014
        ADDA   #$10                     ; 9C56 8b10
        CMPA   #$20                     ; 9C58 8120
        BHI    flinch_rts               ; 9C5A 220d     벗어났다
flinch_start
        LDA    <frame_lo                ; 9C5C 9622     8프레임에 한 번만 걸린다
        ANDA   #$07                     ; 9C5E 8407
        BNE    flinch_rts               ; 9C60 2607
        LDB    #$38                     ; 9C62 c638     56프레임 동안
        LDA    #$01                     ; 9C64 8601     비트 0 = 멈칫하는 중
        STD    <$12,X                   ; 9C66 ed8812   +$22 상태와 +$23 시간
flinch_rts
        RTS                             ; 9C69 39
flinch_anim
        DEC    <$13,X                   ; 9C6A 6a8813   남은 시간
        BEQ    flinch_end               ; 9C6D 2711
        LDA    <frame_lo                ; 9C6F 9622     8프레임마다
        ANDA   #$08                     ; 9C71 8408
        LSRA                            ; 9C73 44       0 또는 2로 만든다
        LSRA                            ; 9C74 44
        LDU    #flinch_tiles            ; 9C75 ce9c89   번갈아 보일 그림
        LDD    A,U                      ; 9C78 ecc6
        STA    <<-8,X                   ; 9C7A a718     아래 타일
        STB    <$20,X                   ; 9C7C e78820   위 타일
        RTS                             ; 9C7F 39
flinch_end
        LDA    <$12,X                   ; 9C80 a68812   다시 쫓아온다
        ANDA   #$FE                     ; 9C83 84fe     비트 0을 지운다
        STA    <$12,X                   ; 9C85 a78812
        RTS                             ; 9C88 39

* ---- flinch_tiles: 멈칫하는 상대의 그림 두 장 (아래 타일, 위 타일)
flinch_tiles
        FCB    $68,$60                  ; 9C89
        FCB    $78,$70                  ; 9C8B

* ---- room_clock: 방에서 보낸 시간을 세고 시간에 따라 난이도를 올린다
* 시간은 두 개다. $30AB와 $31E0 모두 $FFFF에서 멈춘다. $31E0은 난이도에만 쓴다.
* 라운드 난이도가 홀수이면 $31E0은 $0100에서 시작한다($7793). 그만큼 일찍 어려워진다.
room_clock
        LDD    room_timer               ; 9C8D fc30ab   방 경과 시간(프레임)
        ADDD   #$0001                   ; 9C90 c30001   한 프레임 지났다
        BNE    room_clock_store         ; 9C93 2603     넘쳐서 0이 되었으면
        SUBD   #$0001                   ; 9C95 830001   $FFFF로 되돌린다
room_clock_store
        STD    room_timer               ; 9C98 fd30ab   저장. mikie처럼 시간이 지났다고 알리는 소리는 없다
room_clock_level
        LDX    #stage_timer_end         ; 9C9B 8e31e2   난이도용 시간 $31E0의 바로 뒤
        LDD    <<-2,X                   ; 9C9E ec1e     1프레임 지났다
        ADDD   #$0001                   ; 9CA0 c30001
        BEQ    room_clock_jump          ; 9CA3 2702     넘치면 $FFFF에 둔다
        STD    <<-2,X                   ; 9CA5 ed1e
room_clock_jump
        LDA    <stage                   ; 9CA7 9671     방별 처리로
        LSLA                            ; 9CA9 48
        LDU    #clock_tbl               ; 9CAA cee05d   방 번호로 고른다
        JMP    [A,U]                    ; 9CAD 6ed6

* ---- room0_clock: 방 0의 난이도 상승. 정해진 시간이 지난 뒤부터 128프레임마다 $2974를 1씩 올린다
* DIP 난이도 상위 비트가 켜졌거나 두 번째 방문부터는 기다리지 않고 바로 오르기 시작한다.
room0_clock
        LDD    room0_timer              ; 9CAF fc2f95   방 0 전용 시간
        ADDD   #$0001                   ; 9CB2 c30001
        CMPD   #$F000                   ; 9CB5 1083f000 $EE43에서 멈춘다
        BCS    room0_clock_store        ; 9CB9 2503
        SUBD   #$0001                   ; 9CBB 830001   되돌린다
room0_clock_store
        STD    room0_timer              ; 9CBE fd2f95
        LDA    IO_DSW2                  ; 9CC1 b62501   DIP 스위치
        COMA                            ; 9CC4 43
        ANDA   #$40                     ; 9CC5 8440     비트 6이 ON(어려운 두 단계)이면
        BNE    level_up                 ; 9CC7 2616     바로 오른다
        LDA    <visits_room0            ; 9CC9 968d     방 0에 들어온 횟수
        CMPA   #$02                     ; 9CCB 8102     두 번째 방문부터는
        BCC    level_up                 ; 9CCD 2410     바로 오른다
        LDY    #room0_level_times       ; 9CCF 108e9cf1 회차별 시작 시간
        LDB    <loops_done              ; 9CD3 d683
        ANDB   #$03                     ; 9CD5 c403     네 가지를 되풀이
        LSLB                            ; 9CD7 58
        LDU    <<-2,X                   ; 9CD8 ee1e     난이도용 시간
        CMPU   B,Y                      ; 9CDA 11a3a5
        BCS    level_up_rts             ; 9CDD 2511     아직 이르다

* ---- level_up: 128프레임마다 현재 난이도 $2974를 1 올린다 (최대 $1F)
level_up
        LDA    <frame_lo                ; 9CDF 9622     128프레임에 한 번
        ANDA   #$7F                     ; 9CE1 847f
        BNE    level_up_rts             ; 9CE3 260b
        LDA    <chase_level             ; 9CE5 9674     현재 난이도
        INCA                            ; 9CE7 4c
        CMPA   #$1F                     ; 9CE8 811f     최대 $1F
        BLS    level_up_store           ; 9CEA 2302
        LDA    #$1F                     ; 9CEC 861f     더 오르지 않는다
level_up_store
        STA    <chase_level             ; 9CEE 9774
level_up_rts
        RTS                             ; 9CF0 39

* ---- room0_level_times: 방 0에서 난이도가 오르기 시작하는 시간(프레임). loops_done의 아래 2비트로 고른다
room0_level_times
        FDB    $0700,$0700,$0800,$0800  ; 9CF1

* ---- hall_clock: 방 1, 3(복도). 난이도를 올리고 두 상대의 속도를 다시 정한다
hall_clock
        BSR    level_after_640          ; 9CF9 8d1f     시간이 됐으면 난이도를 올린다
        LDX    #obj1_ix                 ; 9CFB 8e2c48   첫 번째 상대
        CLRB                            ; 9CFE 5f       속도표 0
        BSR    set_hall_speed           ; 9CFF 8d05
        LDB    #$01                     ; 9D01 c601     속도표 1
        LDX    #obj13_ix                ; 9D03 8e2ee8   두 번째 상대. 아래로 이어져 실행된다

* ---- set_hall_speed: X의 상대 속도를 현재 난이도에 맞는 값으로 바꾼다 (B = 속도표 번호)
set_hall_speed
        LDY    #level_tbl_corridor      ; 9D06 108eede4 복도용 속도표 묶음
        JSR    level_param              ; 9D0A bdadb9   난이도로 속도를 고른다 (결과 B)
        LDA    <$17,X                   ; 9D0D a68817   +$27 상위 3비트는 캐릭터 종류
        ANDA   #$E0                     ; 9D10 84e0
        STA    <tmp_50                  ; 9D12 9750
        ORB    <tmp_50                  ; 9D14 da50     하위 비트에 속도를 넣는다
        STB    <$17,X                   ; 9D16 e78817
        RTS                             ; 9D19 39

* ---- level_after_640: 640프레임이 지나면 난이도를 올리기 시작한다
level_after_640
        LDD    <<-2,X                   ; 9D1A ec1e     난이도용 시간
        CMPD   #$0280                   ; 9D1C 10830280 $280 = 640프레임
        BCC    level_up                 ; 9D20 24bd     level_up에서 돌아간다
        RTS                             ; 9D22 39

* ---- room2_clock: 방 2(6)의 난이도 상승. 두 번째 방문이거나 1792프레임이 지나면 오른다 (mikie는 640)
room2_clock
        LDA    <visits_stage2           ; 9D23 9690     방 2에 들어온 횟수
        CMPA   #$02                     ; 9D25 8102     두 번째 방문부터는 바로
        BCC    level_up                 ; 9D27 24b6
        LDD    <<-2,X                   ; 9D29 ec1e     난이도용 시간
        CMPD   #$0700                   ; 9D2B 10830700 1792프레임
        BCC    level_up                 ; 9D2F 24ae
        RTS                             ; 9D31 39

* ---- room4_clock: 방 4의 난이도 상승. 어려운 DIP 설정, 두 번째 방문, 2432프레임 경과 가운데 하나면 오른다 (mikie는 640)
room4_clock
        LDA    IO_DSW2                  ; 9D32 b62501   DIP 스위치
        COMA                            ; 9D35 43
        ANDA   #$40                     ; 9D36 8440     비트 6이 ON(어려운 두 단계)
        BNE    level_up                 ; 9D38 26a5
        LDA    <visits_stage4           ; 9D3A 968e     방 4에 들어온 횟수
        CMPA   #$02                     ; 9D3C 8102     두 번째 방문부터는 바로
        BCC    level_up                 ; 9D3E 249f
        LDD    <<-2,X                   ; 9D40 ec1e     난이도용 시간
        CMPD   #$0980                   ; 9D42 10830980 2432프레임
        BCC    level_up                 ; 9D46 2497
        RTS                             ; 9D48 39

* ---- room5_clock: 방 5의 난이도 상승. room4_clock과 같고 기다리는 시간만 2560프레임이다 (mikie는 896)
room5_clock
        LDA    IO_DSW2                  ; 9D49 b62501   DIP 스위치
        COMA                            ; 9D4C 43
        ANDA   #$40                     ; 9D4D 8440     비트 6이 ON(어려운 두 단계)
        BNE    level_up                 ; 9D4F 268e
        LDA    <visits_room5            ; 9D51 968f     방 5에 들어온 횟수
        CMPA   #$02                     ; 9D53 8102     두 번째 방문부터는 바로
        BCC    level_up                 ; 9D55 2488
        LDD    <<-2,X                   ; 9D57 ec1e     난이도용 시간
        CMPD   #$0A00                   ; 9D59 10830a00 2560프레임
        LBCC   level_up                 ; 9D5D 1024ff7e
        RTS                             ; 9D61 39

* ---- too_many_visits: 같은 방을 다섯 번째 들어오면 상대가 처음부터 방 안에 있다
* 방 시작 화면($904E)에서 매번 불린다. 횟수를 2로 되돌리므로 한 번 들어올 때 한 번만 일한다.
too_many_visits
        LDB    <stage                   ; 9D62 d671     방 번호
        CMPB   #$06                     ; 9D64 c106     방 6에는 없다
        BCC    loc_9D90                 ; 9D66 2428
        CMPB   #$01                     ; 9D68 c101     복도
        BEQ    loc_9D90                 ; 9D6A 2724
        CMPB   #$03                     ; 9D6C c103     복도
        BEQ    loc_9D90                 ; 9D6E 2720
        LDU    #visit_slot_tbl          ; 9D70 cee06d   방 번호를 방문 횟수 칸 번호로 바꾼다
        LDX    #visits_room0            ; 9D73 8e298d   방별 방문 횟수 4칸
        LDB    B,U                      ; 9D76 e6c5
        LDA    B,X                      ; 9D78 a685     이 방의 방문 횟수
        CMPA   #$04                     ; 9D7A 8104     네 번까지는 그대로
        BLS    loc_9D90                 ; 9D7C 2312
        LDA    #$02                     ; 9D7E 8602     횟수를 2로 되돌린다
        STA    B,X                      ; 9D80 a785
        JSR    spawn_chaser             ; 9D82 bdb134   상대 obj1을 문 앞에 세운다
        LDA    <<-$0A,X                 ; 9D85 a616     10픽셀 아래로 내려 세운다
        SUBA   #$0A                     ; 9D87 800a
        STA    <<-$0A,X                 ; 9D89 a716
        ADDA   #$10                     ; 9D8B 8b10     두 번째 스프라이트는 16픽셀 위
        STA    <$1E,X                   ; 9D8D a7881e
loc_9D90
        RTS                             ; 9D90 39
