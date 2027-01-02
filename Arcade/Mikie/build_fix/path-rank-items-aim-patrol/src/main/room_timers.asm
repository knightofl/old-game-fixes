* room_timers.asm - $9B6D 부터

* ---- room_common: 게임 중 매 프레임 하는 공통 처리 ($6866에서 부른다)
room_common
        BSR    enter_countdown          ; 9B6D 8d0a     상대가 들어올 때까지의 시간
        LBSR   room_clock               ; 9B6F 170109   방 경과 시간과 난이도
        BSR    caught_check             ; 9B72 8d12     붙잡혔는가
        BSR    bonus_life               ; 9B74 8d18     보너스 잔기
        BSR    chaser_flinch            ; 9B76 8d4e     가까이 선 상대의 멈칫
        RTS                             ; 9B78 39

* ---- enter_countdown: 쫓아오는 상대가 방에 들어오기까지 $2989를 센다
enter_countdown
        LDA    <chase_delay             ; 9B79 9689     기다리는 중이 아니면 끝
        BEQ    enter_countdown_rts      ; 9B7B 2708
        DEC    <chase_delay             ; 9B7D 0a89     1프레임 지났다
        BNE    enter_countdown_rts      ; 9B7F 2604
        LDA    #$01                     ; 9B81 8601     시간이 되면
        STA    <enter_step              ; 9B83 9786     들어오는 동작을 시작($2986 = 1)
enter_countdown_rts
        RTS                             ; 9B85 39

* ---- caught_check: 충돌 판정 $C520이 $29B2를 세우면 주인공이 잡힌 장면으로 넘긴다
caught_check
        LDB    <player_caught           ; 9B86 d6b2     잡혔는가
        BEQ    caught_rts               ; 9B88 2703
        JSR    on_player_caught         ; 9B8A bd686f   game_state를 6으로 바꾼다
caught_rts
        RTS                             ; 9B8D 39

* ---- bonus_life: 점수가 다음 보너스 점수에 닿으면 잔기를 하나 준다
* bonus_repeat가 0이면 한 번만 준다. 0이 아니면 bonus_step씩 올려 가며 계속 준다.
* 비교하는 것은 점수의 상위 2바이트(만 점 단위, BCD)뿐이다.
* ? next_bonus가 9999를 넘으면 자리올림이 사라져 매 프레임 잔기가 늘 수 있다(점수 99,990,000 이상에서만).
bonus_life
        TST    <game_active             ; 9B8E 0d20     데모에서는 주지 않는다
        BEQ    bonus_life_rts           ; 9B90 2733
        LDX    #score                   ; 9B92 8e297c
        LDD    ,X                       ; 9B95 ec84     점수 상위 2바이트
        CMPD   <next_bonus              ; 9B97 109376   다음 보너스 점수와 비교
        BCS    bonus_life_rts           ; 9B9A 2529
        TST    <bonus_repeat            ; 9B9C 0d44     되풀이 설정인가
        BNE    bonus_life_give          ; 9B9E 2604
        TST    <bonus_given             ; 9BA0 0d75     한 번만 주는 설정이면 이미 줬는지 본다
        BNE    bonus_life_rts           ; 9BA2 2621
bonus_life_give
        LDA    #$01                     ; 9BA4 8601     줬다고 표시
        STA    <bonus_given             ; 9BA6 9775
        JSR    snd_extra_life           ; 9BA8 bdbd3c   잔기 추가 효과음 (사운드 $12)
        INC    <player_state            ; 9BAB 0c70     잔기 +1
        LDD    #$0B00                   ; 9BAD cc0b00   작업 $0B 요청. 잔기 표시를 다시 그린다
        JSR    post_task                ; 9BB0 bd665c
        TST    <bonus_repeat            ; 9BB3 0d44     한 번만 주는 설정이면 끝
        BEQ    bonus_life_rts           ; 9BB5 270e
        LDA    <next_bonus_lo           ; 9BB7 9677     다음 보너스 점수를 BCD로 더한다
        ADDA   <bonus_step_lo           ; 9BB9 9b46     간격 하위
        DAA                             ; 9BBB 19
        STA    <next_bonus_lo           ; 9BBC 9777
        LDA    <next_bonus              ; 9BBE 9676     상위 바이트와 자리올림
        ADCA   <extend_step             ; 9BC0 9945     간격 상위
        DAA                             ; 9BC2 19
        STA    <next_bonus              ; 9BC3 9776
bonus_life_rts
        RTS                             ; 9BC5 39

* ---- chaser_flinch: 상대(obj1)가 주인공과 정해진 거리만큼 떨어지면 56프레임 동안 멈칫하게 한다
* 두 사람이 같은 방향이나 정반대 방향을 볼 때만, 거리가 flinch_dist_x/flinch_dist_y의 한 값과 같을 때만 걸린다.
* 멈칫하는 동안(+$22 비트 0) 상대의 추적 처리는 건너뛰고($A751 등) 두 그림을 번갈아 보여준다. ? 화내거나 손을 뻗는 동작으로 보인다.
* 방 1, 3, 6에는 없다.
chaser_flinch
        LDA    <stage                   ; 9BC6 9671
        CMPA   #$01                     ; 9BC8 8101     복도
        BEQ    bonus_life_rts           ; 9BCA 27f9
        CMPA   #$03                     ; 9BCC 8103     복도
        BEQ    bonus_life_rts           ; 9BCE 27f5
        CMPA   #$06                     ; 9BD0 8106     방 6
        BEQ    bonus_life_rts           ; 9BD2 27f1
        LDX    #obj1_ix                 ; 9BD4 8e2c48   X = 상대
        LDU    #obj0_ix                 ; 9BD7 ce2c10   U = 주인공
        LDA    <<-$10,X                 ; 9BDA a610     상대가 없으면 끝
        BEQ    bonus_life_rts           ; 9BDC 27e7
        LDA    <$12,X                   ; 9BDE a68812   이미 멈칫하는 중인가
        BITA   #$01                     ; 9BE1 8501
        LBNE   flinch_anim              ; 9BE3 10260071 그림을 바꾸러
        LDA    <<-$0F,X                 ; 9BE7 a611     기절해 있으면
        CMPA   #$0A                     ; 9BE9 810a
        BEQ    bonus_life_rts           ; 9BEB 27d8     하지 않는다
        LDA    throwing                 ; 9BED b631d8   물건을 던지는 중이면
        BNE    bonus_life_rts           ; 9BF0 26d3     하지 않는다
        LDB    <<-3,U                   ; 9BF2 e65d     주인공의 방향
        CMPB   <<-3,X                   ; 9BF4 e11d     상대와 같은 방향
        BEQ    flinch_same_dir          ; 9BF6 270c
        ADDB   #$02                     ; 9BF8 cb02     정반대 방향으로 바꿔 비교
        ANDB   #$03                     ; 9BFA c403
        CMPB   <<-3,X                   ; 9BFC e11d
        BNE    bonus_life_rts           ; 9BFE 26c5     둘 다 아니면 끝
        LDB    #$02                     ; 9C00 c602     거리표의 둘째 쌍(마주 보거나 등질 때)
        BRA    flinch_distance          ; 9C02 2001
flinch_same_dir
        CLRB                            ; 9C04 5f       첫째 쌍(같은 방향)
flinch_distance
        LDA    <<-3,U                   ; 9C05 a65d     상하 방향인가
        RORA                            ; 9C07 46
        BCS    flinch_vertical          ; 9C08 2521     세로 거리로 잰다
        LDA    <<-$0C,U                 ; 9C0A a654     가로 거리
        LDY    #flinch_dist_x           ; 9C0C 108ee211 가로용 거리표
        LEAY   B,Y                      ; 9C10 31a5
        SUBA   <<-$0C,X                 ; 9C12 a014
        BCC    flinch_check_x           ; 9C14 2401     절댓값으로
        NEGA                            ; 9C16 40
flinch_check_x
        CMPA   ,Y+                      ; 9C17 a1a0     상한보다 멀다
        BHI    flinch_rts               ; 9C19 223c
        CMPA   ,Y                       ; 9C1B a1a4     하한보다 가깝다
        BLS    flinch_rts               ; 9C1D 2338
        LDA    <<-$0A,U                 ; 9C1F a656     높이 차이는 12픽셀 이내
        SUBA   <<-$0A,X                 ; 9C21 a016
        ADDA   #$0C                     ; 9C23 8b0c
        CMPA   #$18                     ; 9C25 8118
        BHI    flinch_rts               ; 9C27 222e     벗어났다
        BRA    flinch_start             ; 9C29 201f
flinch_vertical
        LDA    <<-$0A,U                 ; 9C2B a656     세로 거리
        LDY    #flinch_dist_y           ; 9C2D 108ee215 세로용 거리표
        LEAY   B,Y                      ; 9C31 31a5
        SUBA   <<-$0A,X                 ; 9C33 a016
        BCC    flinch_check_y           ; 9C35 2401     절댓값으로
        NEGA                            ; 9C37 40
flinch_check_y
        CMPA   ,Y+                      ; 9C38 a1a0     상한보다 멀다
        BHI    flinch_rts               ; 9C3A 221b
        CMPA   ,Y                       ; 9C3C a1a4     하한보다 가깝다
        BLS    flinch_rts               ; 9C3E 2317
        LDA    <<-$0C,U                 ; 9C40 a654     가로 차이는 16픽셀 이내
        SUBA   <<-$0C,X                 ; 9C42 a014
        ADDA   #$10                     ; 9C44 8b10
        CMPA   #$20                     ; 9C46 8120
        BHI    flinch_rts               ; 9C48 220d     벗어났다
flinch_start
        LDA    <frame_lo                ; 9C4A 9622     8프레임에 한 번만 걸린다
        ANDA   #$07                     ; 9C4C 8407
        BNE    flinch_rts               ; 9C4E 2607
        LDB    #$38                     ; 9C50 c638     56프레임 동안
        LDA    #$01                     ; 9C52 8601     비트 0 = 멈칫하는 중
        STD    <$12,X                   ; 9C54 ed8812   +$22 상태와 +$23 시간
flinch_rts
        RTS                             ; 9C57 39
flinch_anim
        DEC    <$13,X                   ; 9C58 6a8813   남은 시간
        BEQ    flinch_end               ; 9C5B 2711
        LDA    <frame_lo                ; 9C5D 9622     8프레임마다
        ANDA   #$08                     ; 9C5F 8408
        LSRA                            ; 9C61 44       0 또는 2로 만든다
        LSRA                            ; 9C62 44
        LDU    #flinch_tiles            ; 9C63 ce9c77   번갈아 보일 그림
        LDD    A,U                      ; 9C66 ecc6
        STA    <<-8,X                   ; 9C68 a718     아래 타일
        STB    <$20,X                   ; 9C6A e78820   위 타일
        RTS                             ; 9C6D 39
flinch_end
        LDA    <$12,X                   ; 9C6E a68812   다시 쫓아온다
        ANDA   #$FE                     ; 9C71 84fe     비트 0을 지운다
        STA    <$12,X                   ; 9C73 a78812
        RTS                             ; 9C76 39

* ---- flinch_tiles: 멈칫하는 상대의 그림 두 장 (아래 타일, 위 타일)
flinch_tiles
        FCB    $68,$60                  ; 9C77
        FCB    $78,$70                  ; 9C79

* ---- room_clock: 방에서 보낸 시간을 세고 시간에 따라 난이도를 올린다
* 시간은 두 개다. $30AB는 $FEFF에서 멈추고 여러 루틴이 읽는다. $31E0은 $FFFF에서 멈추고 난이도에만 쓴다.
* 라운드 난이도가 홀수이면 $31E0은 $0100에서 시작한다($77A8). 그만큼 일찍 어려워진다.
room_clock
        LDD    room_timer               ; 9C7B fc30ab   방 경과 시간(프레임)
        ADDD   #$0001                   ; 9C7E c30001
        CMPD   #$FF00                   ; 9C81 1083ff00 끝까지 가면 더 세지 않는다
        BCS    room_clock_store         ; 9C85 2503
        SUBD   #$0001                   ; 9C87 830001   되돌린다
room_clock_store
        STD    room_timer               ; 9C8A fd30ab
        CMPD   #$1E00                   ; 9C8D 10831e00 7680프레임(약 127초)이 되면
        BNE    room_clock_level         ; 9C91 2603
        JSR    snd_time_warning         ; 9C93 bdbd37   재촉하는 소리 (사운드 $11)
room_clock_level
        LDX    #stage_timer_end         ; 9C96 8e31e2   난이도용 시간 $31E0의 바로 뒤
        LDD    <<-2,X                   ; 9C99 ec1e     1프레임 지났다
        ADDD   #$0001                   ; 9C9B c30001
        BEQ    room_clock_jump          ; 9C9E 2702     넘치면 $FFFF에 둔다
        STD    <<-2,X                   ; 9CA0 ed1e
room_clock_jump
        LDA    <stage                   ; 9CA2 9671     방별 처리로
        LSLA                            ; 9CA4 48
        LDU    #clock_tbl               ; 9CA5 cee219   방 번호로 고른다
        JMP    [A,U]                    ; 9CA8 6ed6

* ---- room0_clock: 방 0의 난이도 상승. 정해진 시간이 지난 뒤부터 128프레임마다 $2974를 1씩 올린다
* DIP 난이도 상위 비트가 켜졌거나 두 번째 방문부터는 기다리지 않고 바로 오르기 시작한다.
room0_clock
        LDD    room0_timer              ; 9CAA fc2f95   방 0 전용 시간
        ADDD   #$0001                   ; 9CAD c30001
        CMPD   #$F000                   ; 9CB0 1083f000 $EFFF에서 멈춘다
        BCS    room0_clock_store        ; 9CB4 2503
        SUBD   #$0001                   ; 9CB6 830001   되돌린다
room0_clock_store
        STD    room0_timer              ; 9CB9 fd2f95
        LDA    IO_DSW2                  ; 9CBC b62501   DIP 스위치
        COMA                            ; 9CBF 43
        ANDA   #$40                     ; 9CC0 8440     비트 6이 ON(어려운 두 단계)이면
        BNE    level_up                 ; 9CC2 2616     바로 오른다
        LDA    <visits_room0            ; 9CC4 968d     방 0에 들어온 횟수
        CMPA   #$02                     ; 9CC6 8102     두 번째 방문부터는
        BCC    level_up                 ; 9CC8 2410     바로 오른다
        LDY    #room0_level_times       ; 9CCA 108e9cec 회차별 시작 시간
        LDB    <loops_done              ; 9CCE d683
        ANDB   #$03                     ; 9CD0 c403     네 가지를 되풀이
        LSLB                            ; 9CD2 58
        LDU    <<-2,X                   ; 9CD3 ee1e     난이도용 시간
        CMPU   B,Y                      ; 9CD5 11a3a5
        BCS    level_up_rts             ; 9CD8 2511     아직 이르다

* ---- level_up: 128프레임마다 현재 난이도 $2974를 1 올린다 (최대 $1F)
level_up
        LDA    <frame_lo                ; 9CDA 9622     128프레임에 한 번
        ANDA   #$7F                     ; 9CDC 847f
        BNE    level_up_rts             ; 9CDE 260b
        LDA    <chase_level             ; 9CE0 9674     현재 난이도
        INCA                            ; 9CE2 4c
        CMPA   #$1F                     ; 9CE3 811f     최대 $1F
        BLS    level_up_store           ; 9CE5 2302
        LDA    #$1F                     ; 9CE7 861f     더 오르지 않는다
level_up_store
        STA    <chase_level             ; 9CE9 9774
level_up_rts
        RTS                             ; 9CEB 39

* ---- room0_level_times: 방 0에서 난이도가 오르기 시작하는 시간(프레임). loops_done의 아래 2비트로 고른다
room0_level_times
        FDB    $0700,$0700,$0800,$0800  ; 9CEC

* ---- hall_clock: 방 1, 3(복도). 난이도를 올리고 두 상대의 속도를 다시 정한다
hall_clock
        BSR    level_after_640          ; 9CF4 8d1f     시간이 됐으면 난이도를 올린다
        LDX    #obj1_ix                 ; 9CF6 8e2c48   첫 번째 상대
        CLRB                            ; 9CF9 5f       속도표 0
        BSR    set_hall_speed           ; 9CFA 8d05
        LDB    #$01                     ; 9CFC c601     속도표 1
        LDX    #obj13_ix                ; 9CFE 8e2ee8   두 번째 상대. 아래로 이어져 실행된다

* ---- set_hall_speed: X의 상대 속도를 현재 난이도에 맞는 값으로 바꾼다 (B = 속도표 번호)
set_hall_speed
        LDY    #level_tbl_corridor      ; 9D01 108eefa0 복도용 속도표 묶음
        JSR    level_param              ; 9D05 bdadbf   난이도로 속도를 고른다 (결과 B)
        LDA    <$17,X                   ; 9D08 a68817   +$27 상위 3비트는 캐릭터 종류
        ANDA   #$E0                     ; 9D0B 84e0
        STA    <tmp_50                  ; 9D0D 9750
        ORB    <tmp_50                  ; 9D0F da50     하위 비트에 속도를 넣는다
        STB    <$17,X                   ; 9D11 e78817
        RTS                             ; 9D14 39

* ---- level_after_640: 640프레임이 지나면 난이도를 올리기 시작한다
level_after_640
        LDD    <<-2,X                   ; 9D15 ec1e     난이도용 시간
        CMPD   #$0280                   ; 9D17 10830280 $280 = 640프레임
        BCC    level_up                 ; 9D1B 24bd     level_up에서 돌아간다
        RTS                             ; 9D1D 39

* ---- room2_clock: 방 2(6)의 난이도 상승. 두 번째 방문이거나 640프레임이 지나면 오른다
room2_clock
        LDA    <visits_stage2           ; 9D1E 9690     방 2에 들어온 횟수
        CMPA   #$02                     ; 9D20 8102     두 번째 방문부터는 바로
        BCC    level_up                 ; 9D22 24b6
        LDD    <<-2,X                   ; 9D24 ec1e     난이도용 시간
        CMPD   #$0280                   ; 9D26 10830280 640프레임
        BCC    level_up                 ; 9D2A 24ae
        RTS                             ; 9D2C 39

* ---- room4_clock: 방 4의 난이도 상승. 어려운 DIP 설정, 두 번째 방문, 640프레임 경과 가운데 하나면 오른다
room4_clock
        LDA    IO_DSW2                  ; 9D2D b62501   DIP 스위치
        COMA                            ; 9D30 43
        ANDA   #$40                     ; 9D31 8440     비트 6이 ON(어려운 두 단계)
        BNE    level_up                 ; 9D33 26a5
        LDA    <visits_stage4           ; 9D35 968e     방 4에 들어온 횟수
        CMPA   #$02                     ; 9D37 8102     두 번째 방문부터는 바로
        BCC    level_up                 ; 9D39 249f
        LDD    <<-2,X                   ; 9D3B ec1e     난이도용 시간
        CMPD   #$0280                   ; 9D3D 10830280 640프레임
        BCC    level_up                 ; 9D41 2497
        RTS                             ; 9D43 39

* ---- room5_clock: 방 5의 난이도 상승. room4_clock과 같고 기다리는 시간만 896프레임이다
room5_clock
        LDA    IO_DSW2                  ; 9D44 b62501   DIP 스위치
        COMA                            ; 9D47 43
        ANDA   #$40                     ; 9D48 8440     비트 6이 ON(어려운 두 단계)
        BNE    level_up                 ; 9D4A 268e
        LDA    <visits_room5            ; 9D4C 968f     방 5에 들어온 횟수
        CMPA   #$02                     ; 9D4E 8102     두 번째 방문부터는 바로
        BCC    level_up                 ; 9D50 2488
        LDD    <<-2,X                   ; 9D52 ec1e     난이도용 시간
        CMPD   #$0380                   ; 9D54 10830380 $380 = 896프레임
        LBCC   level_up                 ; 9D58 1024ff7e
        RTS                             ; 9D5C 39

* ---- too_many_visits: 같은 방을 다섯 번째 들어오면 상대가 처음부터 방 안에 있다
* 방 시작 화면($9079)에서 매번 불린다. 횟수를 2로 되돌리므로 한 번 들어올 때 한 번만 일한다.
too_many_visits
        LDB    <stage                   ; 9D5D d671     방 번호
        CMPB   #$06                     ; 9D5F c106     방 6에는 없다
        BCC    loc_9D8B                 ; 9D61 2428
        CMPB   #$01                     ; 9D63 c101     복도
        BEQ    loc_9D8B                 ; 9D65 2724
        CMPB   #$03                     ; 9D67 c103     복도
        BEQ    loc_9D8B                 ; 9D69 2720
        LDU    #visit_slot_tbl          ; 9D6B cee229   방 번호를 방문 횟수 칸 번호로 바꾼다
        LDX    #visits_room0            ; 9D6E 8e298d   방별 방문 횟수 4칸
        LDB    B,U                      ; 9D71 e6c5
        LDA    B,X                      ; 9D73 a685     이 방의 방문 횟수
        CMPA   #$04                     ; 9D75 8104     네 번까지는 그대로
        BLS    loc_9D8B                 ; 9D77 2312
        LDA    #$02                     ; 9D79 8602     횟수를 2로 되돌린다
        STA    B,X                      ; 9D7B a785
        JSR    spawn_chaser             ; 9D7D bdb153   상대 obj1을 문 앞에 세운다
        LDA    <<-$0A,X                 ; 9D80 a616     10픽셀 아래로 내려 세운다
        SUBA   #$0A                     ; 9D82 800a
        STA    <<-$0A,X                 ; 9D84 a716
        ADDA   #$10                     ; 9D86 8b10     두 번째 스프라이트는 16픽셀 위
        STA    <$1E,X                   ; 9D88 a7881e
loc_9D8B
        RTS                             ; 9D8B 39
