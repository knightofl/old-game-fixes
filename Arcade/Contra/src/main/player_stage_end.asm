* player_stage_end - 시작 주소 $9B54
* 스테이지를 깬 뒤 자동으로 걸어 나가는 동작과 다음 방으로의 이동.

* 죽는 중, 스테이지 끝, 보통 플레이 중에서 고른다. 입력: X = 플레이어 기록.
player_dispatch
        LDA    <<-$0F,X                 ; 9B54 a611
        CMPA   #$FF                     ; 9B56 81ff
        LBEQ   player_st_dying          ; 9B58 1027f8cc  죽는 과정은 어떤 상황에서도 계속된다
        LDA    <$37,X                   ; 9B5C a68837
        LBNE   stage_end_run            ; 9B5F 10260102  스테이지 밖으로 걷기가 시작됨
        LDA    boss_dead                ; 9B63 b63b2d
        LBEQ   player_play              ; 9B66 10270215  스테이지가 끝나지 않음
        LDA    #$81                     ; 9B6A 8681  활성, 맞지 않음
        STA    <<-$10,X                 ; 9B6C a710
        LDA    <<-$0F,X                 ; 9B6E a611
        CMPA   #$01                     ; 9B70 8101
        LBEQ   player_play_mode         ; 9B72 1027022a  공중: 점프를 먼저 마친다
        JSR    weapon_save              ; 9B76 bd9db5  다음 스테이지를 위해 무기를 보관
        INC    <$37,X                   ; 9B79 6c8837  단계 1
        INC    <$1E,X                   ; 9B7C 6c881e
        LDU    #stage_end_start_table   ; 9B7F ce9b87
        LDA    <stage                   ; 9B82 96c6
        LSLA                            ; 9B84 48  스테이지 번호 x 2
        JMP    [A,U]                    ; 9B85 6ed6

* 걸어 나가기의 첫 프레임, 인덱스 = 스테이지 0-6. 7의 항목은 없다: 그 번호는 플레이하지 않는 엔딩 그림일 뿐이다.
stage_end_start_table
        FDB    stage_end_run_right      ; 9B87
        FDB    stage_end_walk_away      ; 9B89
        FDB    stage_end_run_side       ; 9B8B
        FDB    stage_end_run_middle     ; 9B8D
        FDB    stage_end_walk_away      ; 9B8F
        FDB    stage_end_run_side       ; 9B91
        FDB    stage_end_stand          ; 9B93

* 스테이지 6: 멈춰 선다.
stage_end_stand
        LDU    #player_body_stand       ; 9B95 ce6344  몸통, 서기
        JSR    script_set_body          ; 9B98 bdbe1e
        LDU    #player_legs_stand       ; 9B9B ce6360  다리, 서기
        JMP    script_set_upper         ; 9B9E 7ebe0b

* 스테이지 0: 만들어 낸 조이스틱 입력: 오른쪽으로 달리고, 그림에서 낮은 곳에 있으면 점프하고, 아래 경계 밑으로 가면 끝.
stage_end_run_right
        LDA    #$02                     ; 9BA1 8602  오른쪽
        LDB    <<-$0A,X                 ; 9BA3 e616
        CMPB   #$F8                     ; 9BA5 c1f8
        LBHI   stage_end_done           ; 9BA7 102201c4  그림 밖: 끝
        CMPB   #$C0                     ; 9BAB c1c0  그림의 위쪽: 달리기만
        BLS    loc_9BB1                 ; 9BAD 2302
        LDA    #$22                     ; 9BAF 8622  오른쪽과 점프
loc_9BB1
        STA    <cur_input               ; 9BB1 9738
        STA    <cur_input_prev          ; 9BB3 9739  이전 입력으로도 넣어 새로 누른 것이 없게 한다
        JMP    player_normal            ; 9BB5 7e8b47  보통 플레이 루틴

* 스테이지 3: 가운데($74-$75)로 달려가 점프하고, 내려오는 중에 끝난다.
stage_end_run_middle
        LDA    #$02                     ; 9BB8 8602  오른쪽
        LDB    <<-$0C,X                 ; 9BBA e614
        CMPB   #$74                     ; 9BBC c174
        BEQ    loc_9BCF                 ; 9BBE 270f  가운데에 있음
        CMPB   #$75                     ; 9BC0 c175
        BEQ    loc_9BCF                 ; 9BC2 270b
        BHI    loc_9BC8                 ; 9BC4 2202  가운데의 왼쪽
        LDA    #$01                     ; 9BC6 8601  왼쪽
loc_9BC8
        STA    <cur_input               ; 9BC8 9738
        STA    <cur_input_prev          ; 9BCA 9739
        JMP    player_normal            ; 9BCC 7e8b47
loc_9BCF
        LDA    #$20                     ; 9BCF 8620  점프 버튼만
        STA    <cur_input               ; 9BD1 9738  조이스틱을 대신한다
        STA    <cur_input_prev          ; 9BD3 9739
        LDA    ,X                       ; 9BD5 a684
        LBEQ   player_normal            ; 9BD7 1027ef6c  아직 공중이 아님
        LBMI   player_normal            ; 9BDB 102bef68  올라가는 중
        LDA    <<-$0A,X                 ; 9BDF a616
        CMPA   #$90                     ; 9BE1 8190
        LBLS   player_normal            ; 9BE3 1023ef60  아직 높이 $90 보다 위
        JMP    stage_end_done           ; 9BE7 7e9d6f

* 스테이지 1과 4(통로): 먼 벽의 한 점으로 걷는다.
stage_end_walk_away
        CLR    walk_away_step           ; 9BEA 7f5b06
        CLRA                            ; 9BED 4f
        STA    IO_BANKSWITCH            ; 9BEE b77000
        LDA    <<-$0C,X                 ; 9BF1 a614  플레이어의 가운데
        ADDA   #$10                     ; 9BF3 8b10
        LDB    <<-$0A,X                 ; 9BF5 e616
        ADDB   #$10                     ; 9BF7 cb10
        LDU    #$8088                   ; 9BF9 ce8088  목표점: 좌우 $80, 높이 $88 (주소가 아니라 숫자)
        JSR    aim_velocity             ; 9BFC bd74f7  그쪽으로 향하는 속도
        LDD    aim_speed_y              ; 9BFF fc3334
        ASRA                            ; 9C02 47  절반 속도
        RORB                            ; 9C03 56
        STD    <<-2,X                   ; 9C04 ed1e
        LDD    aim_speed_x              ; 9C06 fc3336
        ASRA                            ; 9C09 47
        RORB                            ; 9C0A 56
        STD    ,X                       ; 9C0B ed84
        LDU    #stage_end_body_walk_away ; 9C0D ce6668  멀어지며 걷기, 몸통
        JSR    script_set_body          ; 9C10 bdbe1e
        LDU    #stage_end_legs_walk_away ; 9C13 ce6682  멀어지며 걷기, 다리
        JMP    script_set_upper         ; 9C16 7ebe0b

* 스테이지 2와 5(보스 방): 방의 한쪽으로 달린다; 두 플레이어면 서로 다른 쪽으로 간다.
stage_end_run_side
        LDU    #run_side_table          ; 9C19 ce9c5d
        LDA    <players_active          ; 9C1C 9615
        CMPA   #$03                     ; 9C1E 8103
        BEQ    loc_9C2C                 ; 9C20 270a  플레이어 두 명
        LDA    <<-$0C,X                 ; 9C22 a614
        ADDA   #$10                     ; 9C24 8b10  몸의 중간
        BMI    loc_9C49                 ; 9C26 2b21  왼쪽 절반: 왼쪽으로 달린다
        LEAU   <<4,U                    ; 9C28 3344  오른쪽으로 달린다
        BRA    loc_9C49                 ; 9C2A 201d
loc_9C2C
        LDY    #p2_rec                  ; 9C2C 108e12d0  플레이어 둘: 다른 쪽을 본다
        CMPX   #$1210                   ; 9C30 8c1210
        BEQ    loc_9C39                 ; 9C33 2704
        LDY    #p1_rec                  ; 9C35 108e1210
loc_9C39
        LDA    <<-2,Y                   ; 9C39 a63e
        BEQ    loc_9C41                 ; 9C3B 2704  다른 쪽은 아직 달리지 않음
        BMI    loc_9C49                 ; 9C3D 2b0a  다른 쪽이 오른쪽으로 달림: 왼쪽으로 간다
        BRA    loc_9C47                 ; 9C3F 2006
loc_9C41
        LDA    <<-$0C,X                 ; 9C41 a614
        CMPA   <<-$0C,Y                 ; 9C43 a134  더 왼쪽에 있는 쪽이 왼쪽으로 간다
        BHI    loc_9C49                 ; 9C45 2202
loc_9C47
        LEAU   <<4,U                    ; 9C47 3344
loc_9C49
        LDD    ,U                       ; 9C49 ecc4  A는 0, B는 방향
        STB    <<-3,X                   ; 9C4B e71d
        LDD    <<2,U                    ; 9C4D ec42
        STD    <<-2,X                   ; 9C4F ed1e  속도
        CLR    <<-$0F,X                 ; 9C51 6f11  상태 0
        JSR    corridor_anim_body       ; 9C53 bd98e3  달리기, 몸통
        LDU    #player_legs_run         ; 9C56 ce6024  다리, 달리기
        JMP    script_set_upper         ; 9C59 7ebe0b

* 쓰이지 않음: RTS 하나, 호출한 쪽 없음
        FCB    $39                      ; 9C5C

* 왼쪽 / 오른쪽: 0, 방향, 속도 워드.
run_side_table
        FCB    $00,$80,$01,$80          ; 9C5D
        FCB    $00,$04,$FE,$80          ; 9C61

* 걸어 나가기의 이후 프레임, 단계 +$37.
stage_end_run
        CMPA   #$03                     ; 9C65 8103
        LBEQ   stage_end_wait           ; 9C67 1027010c  3 = 끝, 다른 플레이어를 기다린다
        LDU    #stage_end_run_table     ; 9C6B ce9c73
        LDA    <stage                   ; 9C6E 96c6
        LSLA                            ; 9C70 48
        JMP    [A,U]                    ; 9C71 6ed6

* 인덱스: 스테이지 0-6(여기도 스테이지 7의 항목은 없다).
stage_end_run_table
        FDB    stage_end_run_right      ; 9C73
        FDB    stage_end_walking_away   ; 9C75
        FDB    stage_end_to_lift        ; 9C77
        FDB    stage_end_run_middle     ; 9C79
        FDB    stage_end_walking_away   ; 9C7B
        FDB    stage_end_to_lift        ; 9C7D
        FDB    stage_end_nop            ; 9C7F

* 스테이지 6: 더 할 일 없음.
stage_end_nop
        RTS                             ; 9C81 39

* 통로: 그림 위쪽으로 걷는다; $9CB2 의 각 선에서 열리는 벽의 다음 그림을 요청한다.
stage_end_walking_away
        JSR    weapon_save              ; 9C82 bd9db5  무기는 매 프레임 저장된다
        LDU    #walk_away_lines         ; 9C85 ce9cb2
        LDA    walk_away_step           ; 9C88 b65b06
        LEAU   A,U                      ; 9C8B 33c6
        LDD    <<-$0C,X                 ; 9C8D ec14  좌우
        ADDD   <<-2,X                   ; 9C8F e31e
        STD    <<-$0C,X                 ; 9C91 ed14
        LDD    <<-$0A,X                 ; 9C93 ec16  높이
        ADDD   ,X                       ; 9C95 e384
        CMPA   #$80                     ; 9C97 8180
        LBLS   stage_end_done           ; 9C99 102300d2  먼 벽에 닿음: 끝
        STD    <<-$0A,X                 ; 9C9D ed16
        CMPA   ,U                       ; 9C9F a1c4
        LBHI   obj_animate              ; 9CA1 10222194  아직 선에 닿지 않음
        INC    walk_away_step           ; 9CA5 7c5b06
        INC    <maze_walk               ; 9CA8 0ce0  다음 방 그림을 그린다
        LDA    room_exit_heading        ; 9CAA b65b08
        STA    <maze_dir                ; 9CAD 97e1  방향을 유지
        JMP    obj_animate              ; 9CAF 7ebe39

* 그림이 바뀌는 높이들.
walk_away_lines
        FCB    $B1,$A1,$91,$81          ; 9CB2

* 보스 방: 단계 1은 경계로 달린다; 그 뒤 스테이지 2는 승강기를 타고 올라가고(단계 2), 스테이지 5는 끝난다.
stage_end_to_lift
        LDA    <$37,X                   ; 9CB6 a68837
        CMPA   #$02                     ; 9CB9 8102
        BEQ    stage_end_on_lift        ; 9CBB 275d  타고 있음
        LDD    #$10CE                   ; 9CBD cc10ce  스테이지 2 경계: 오른쪽 $10, 왼쪽 $CE
        STA    <tmp54                   ; 9CC0 9754
        LDA    <stage                   ; 9CC2 96c6
        CMPA   #$02                     ; 9CC4 8102
        BEQ    loc_9CCD                 ; 9CC6 2705
        LDD    #$08E8                   ; 9CC8 cc08e8  스테이지 5: 오른쪽 $08, 왼쪽 $E8
        STA    <tmp54                   ; 9CCB 9754
loc_9CCD
        STB    <tmp55                   ; 9CCD d755
        LDA    <<-2,X                   ; 9CCF a61e  달리는 방향
        BPL    loc_9CE0                 ; 9CD1 2a0d
        LDD    <<-2,X                   ; 9CD3 ec1e
        ADDD   <<-$0C,X                 ; 9CD5 e314
        CMPA   <tmp54                   ; 9CD7 9154
        BLS    loc_9CEE                 ; 9CD9 2313  오른쪽 경계에 닿음
        STD    <<-$0C,X                 ; 9CDB ed14
        JMP    obj_animate              ; 9CDD 7ebe39
loc_9CE0
        LDD    <<-2,X                   ; 9CE0 ec1e
        ADDD   <<-$0C,X                 ; 9CE2 e314
        CMPA   <tmp55                   ; 9CE4 9155
        BHI    loc_9CEE                 ; 9CE6 2206  왼쪽 경계에 닿음
        STD    <<-$0C,X                 ; 9CE8 ed14
        JMP    obj_animate              ; 9CEA 7ebe39

* 쓰이지 않음: 점프 명령 뒤의 RTS
        RTS                             ; 9CED 39
loc_9CEE
        LDA    <stage                   ; 9CEE 96c6
        CMPA   #$05                     ; 9CF0 8105
        LBEQ   stage_end_done           ; 9CF2 10270079  스테이지 5: 끝
        INC    <$37,X                   ; 9CF6 6c8837  단계 2
        LDU    #lift_left_go            ; 9CF9 ce3b4b  왼쪽 승강기
        LDA    <<-$0C,X                 ; 9CFC a614
        BMI    loc_9D03                 ; 9CFE 2b03
        LDU    #lift_right_go           ; 9D00 ce3b48  오른쪽 승강기
loc_9D03
        INC    ,U                       ; 9D03 6cc4  플레이어가 올라섰음을 승강기 물체에 알린다
        CLRA                            ; 9D05 4f
        LDB    <<-3,X                   ; 9D06 e61d
        BMI    loc_9D0C                 ; 9D08 2b02  방향을 바꿈
        LDA    #$84                     ; 9D0A 8684
loc_9D0C
        STA    <<-3,X                   ; 9D0C a71d
        LDU    #player_body_stand       ; 9D0E ce6344  몸통, 서기
        JSR    script_set_body          ; 9D11 bdbe1e
        LDU    #player_legs_stand       ; 9D14 ce6360  다리, 서기
        JMP    script_set_upper         ; 9D17 7ebe0b
stage_end_on_lift
        LDU    #lift_left_speed         ; 9D1A ce3b4c  왼쪽 승강기
        LDA    <<-$0C,X                 ; 9D1D a614
        BMI    loc_9D24                 ; 9D1F 2b03
        LDU    #lift_right_speed        ; 9D21 ce3b49  오른쪽 승강기
loc_9D24
        LDD    ,U                       ; 9D24 ecc4  승강기 물체의 속도
        STD    <tmp54                   ; 9D26 dd54
        PSHS   X                        ; 9D28 3410
        BSR    lift_move                ; 9D2A 8d2b  몸통
        LDA    <<3,X                    ; 9D2C a603
        ANDA   #$01                     ; 9D2E 8401
        ORA    <$63,X                   ; 9D30 aa8863  높이의 상위 비트를 다른 모든 부분에
        STA    <$63,X                   ; 9D33 a78863
        STA    <$7B,X                   ; 9D36 a7887b  다리의 스프라이트 부분
        STA    >$93,X                   ; 9D39 a7890093
        LEAX   <$18,X                   ; 9D3D 308818  둘째 기록 그룹: 다리
        BSR    lift_move                ; 9D40 8d15
        LDA    <<3,X                    ; 9D42 a603
        ANDA   #$01                     ; 9D44 8401
        ORA    <$1B,X                   ; 9D46 aa881b  다리에도 같은 상위 비트
        STA    <$1B,X                   ; 9D49 a7881b
        STA    <$33,X                   ; 9D4C a78833
        STA    <$4B,X                   ; 9D4F a7884b  마지막 부분
        PULS   X                        ; 9D52 3510
        JMP    obj_animate              ; 9D54 7ebe39

* tmp54의 속도를 기록 X의 9비트 높이에 더한다.
lift_move
        LDA    <<3,X                    ; 9D57 a603
        ANDA   #$FE                     ; 9D59 84fe  +3의 b0 = 상위 비트
        STA    <tmpa0                   ; 9D5B 97a0
        LDD    <<-$0A,X                 ; 9D5D ec16
        ADDD   <tmp54                   ; 9D5F d354
        STD    <<-$0A,X                 ; 9D61 ed16
        LDB    <tmp54                   ; 9D63 d654
        SEX                             ; 9D65 1d  속도의 부호
        ADCA   <<3,X                    ; 9D66 a903
        ANDA   #$01                     ; 9D68 8401
        ORA    <tmpa0                   ; 9D6A 9aa0
        STA    <<3,X                    ; 9D6C a703
        RTS                             ; 9D6E 39

* 이 플레이어는 나갔다: 몸을 숨긴다; 모든 플레이어가 나가면 스테이지가 끝난다(b6:6548 이 $10D9 를 설정).
stage_end_done
        LDA    #$06                     ; 9D6F 8606
        STA    IO_BANKSWITCH            ; 9D71 b77000
        JMP    plr_leave_stage          ; 9D74 7e6548
stage_end_wait
        LDA    #$06                     ; 9D77 8606
        STA    IO_BANKSWITCH            ; 9D79 b77000
        JMP    plr_wait_leave           ; 9D7C 7e6575

* 보통 플레이: 입력을 읽고, 저장된 무기를 새 기록에 준다.
player_play
        JSR    player_get_input         ; 9D7F bd8778  조이스틱 또는 데모 데이터 -> cur_input, prev_input
        LDA    <<5,X                    ; 9D82 a605
        BNE    player_play_mode         ; 9D84 261a  이미 무기가 있다
        LDU    #weapon_store            ; 9D86 ce5b00
        LDA    <<-$0D,X                 ; 9D89 a613
        BEQ    loc_9D8F                 ; 9D8B 2702
        LEAU   <<2,U                    ; 9D8D 3342
loc_9D8F
        LDD    ,U                       ; 9D8F ecc4
        BNE    loc_9D94                 ; 9D91 2601
        INCA                            ; 9D93 4c  저장된 것 없음: 소총
loc_9D94
        STA    <<5,X                    ; 9D94 a705
        STB    <<$0A,X                  ; 9D96 e70a  남은 배리어 시간
        BEQ    player_play_mode         ; 9D98 2706
        LEAY   <$60,X                   ; 9D9A 318860  배리어 부분은 +$60 에 있다
        JSR    player_barrier_start     ; 9D9D bd940d
player_play_mode
        LDA    <$2D,X                   ; 9DA0 a6882d
        LBNE   player_corridor          ; 9DA3 1026f87f  통로 루틴이 이미 선택됨
        LDA    <stage_type              ; 9DA7 96d4  통로 스테이지
        CMPA   #$05                     ; 9DA9 8105
        LBNE   player_normal            ; 9DAB 1026ed98
        INC    <$2D,X                   ; 9DAF 6c882d  이제부터 통로 조작
        JMP    player_corridor          ; 9DB2 7e9626

* 다음 스테이지를 위해 플레이어의 무기와 배리어 시간(상위 바이트만)을 저장한다. 입력: X. 관찰: $0787 프레임 남은 배리어는 다음 스테이지를 $0700 으로 시작한다.
weapon_save
        LDU    #weapon_store            ; 9DB5 ce5b00
        LDA    <<-$0D,X                 ; 9DB8 a613
        BEQ    loc_9DBE                 ; 9DBA 2702
        LEAU   <<2,U                    ; 9DBC 3342
loc_9DBE
        LDA    <<5,X                    ; 9DBE a605
        BNE    loc_9DC3                 ; 9DC0 2601
        INCA                            ; 9DC2 4c  없음: 소총
loc_9DC3
        LDB    <<$0A,X                  ; 9DC3 e60a
        STD    ,U                       ; 9DC5 edc4
        RTS                             ; 9DC7 39

* 모든 보통 스테이지의 버튼 1. 한 번 누르면 한 발; 기관총만 4프레임마다 반복한다.
player_shoot
        LDA    <cur_input_prev          ; 9DC8 9639
        ANDA   #$10                     ; 9DCA 8410
        BEQ    loc_9DE0                 ; 9DCC 2712  새로 누름
        LDA    <<5,X                    ; 9DCE a605
        ANDA   #$1F                     ; 9DD0 841f
        CMPA   #$04                     ; 9DD2 8104  기관총
        LBNE   player_no_shot           ; 9DD4 1026f0a3
        LDA    <frame_count             ; 9DD8 9618
        ANDA   #$03                     ; 9DDA 8403
        LBNE   player_no_shot           ; 9DDC 1026f09b  4프레임마다
loc_9DE0
        LDY    #player_shot_ptrs        ; 9DE0 108e9e06
        LDA    <<-$0D,X                 ; 9DE4 a613
        LSLA                            ; 9DE6 48  플레이어 번호 x 2
        LDY    A,Y                      ; 9DE7 10aea6
        LDA    <<5,X                    ; 9DEA a605
        BITA   #$02                     ; 9DEC 8502
        LBNE   shoot_laser              ; 9DEE 102600ce  레이저 또는 스프레드
        CLR    <tmp54                   ; 9DF2 0f54
loc_9DF4
        LDA    <<-$10,Y                 ; 9DF4 a630
        BPL    loc_9E0A                 ; 9DF6 2a12  빈 기록
        LEAY   <$18,Y                   ; 9DF8 31a818
        INC    <tmp54                   ; 9DFB 0c54
        LDA    <tmp54                   ; 9DFD 9654
        CMPA   #$09                     ; 9DFF 8109  플레이어마다 탄 9개
        BNE    loc_9DF4                 ; 9E01 26f1
        JMP    player_no_shot           ; 9E03 7e8e7b  빈 것 없음

* 플레이어 0 / 1의 첫 탄 기록.
player_shot_ptrs
        FDB    p1_shots                 ; 9E06
        FDB    p2_shots                 ; 9E08
loc_9E0A
        LDU    #shot_flip_8             ; 9E0A ce9e50
        LDA    <$18,X                   ; 9E0D a68818  총 각도 / 4 = 8방향
        LSRA                            ; 9E10 44
        LSRA                            ; 9E11 44
        LDA    A,U                      ; 9E12 a6c6
        STA    <<-3,Y                   ; 9E14 a73d  그림과 뒤집기 비트
        LDA    <<5,X                    ; 9E16 a605
        BITA   #$10                     ; 9E18 8510
        BNE    shoot_fire               ; 9E1A 264c  파이어
        ANDA   #$04                     ; 9E1C 8404
        BNE    loc_9E38                 ; 9E1E 2618  기관총
        PSHS   Y                        ; 9E20 3420
        LDB    #$0F                     ; 9E22 c60f  소리: 소총
        JSR    sound_request            ; 9E24 bd89a3
        PULS   Y                        ; 9E27 3520
        PSHS   Y,X                      ; 9E29 3430
        TFR    Y,X                      ; 9E2B 1f21
        LDU    #pshot_rifle_pics        ; 9E2D ce6750  소총 그림, 3방향
        JSR    script_set_by_dir        ; 9E30 bdbe41
        PULS   X,Y                      ; 9E33 3530
        JMP    shoot_start              ; 9E35 7e9f97
loc_9E38
        PSHS   Y                        ; 9E38 3420
        LDB    #$11                     ; 9E3A c611  소리: 기관총
        JSR    sound_request            ; 9E3C bd89a3
        PULS   Y                        ; 9E3F 3520
        PSHS   Y,X                      ; 9E41 3430
        TFR    Y,X                      ; 9E43 1f21
        LDU    #pshot_machine_gun_pics  ; 9E45 ce6762  기관총 그림
        JSR    script_set_by_dir        ; 9E48 bdbe41
        PULS   X,Y                      ; 9E4B 3530
        JMP    shoot_start              ; 9E4D 7e9f97

* 인덱스: 총 각도 / 4. b0-3 그림 번호, b4 / b5 +3용 뒤집기 비트.
shot_flip_8
        FCB    $22,$21,$00,$01,$02,$11,$10,$31 ; 9E50

* 인덱스: 총 각도 / 2, 레이저용: 같은 비트, 그림 5장.
shot_flip_16
        FCB    $20,$11,$12,$13,$14,$33,$32,$31 ; 9E58
        FCB    $00,$21,$22,$23,$24,$03,$02,$01 ; 9E60

* 파이어: 똑바로 나는 중심 둘레를 돈다.
shoot_fire
        LDU    #fire_phase_table        ; 9E68 ce9eb8
        LDA    <<-3,X                   ; 9E6B a61d  방향 0-7
        ANDA   #$07                     ; 9E6D 8407
        LDA    A,U                      ; 9E6F a6c6
        STA    <<2,Y                    ; 9E71 a722  원 위의 시작 위상
        PSHS   Y                        ; 9E73 3420
        LDB    #$12                     ; 9E75 c612  소리: 파이어
        JSR    sound_request            ; 9E77 bd89a3
        PULS   Y                        ; 9E7A 3520
        LDD    #$3F01                   ; 9E7C cc3f01  그림 코드와 색
        STD    <<-8,Y                   ; 9E7F ed38
        LDD    #$800C                   ; 9E81 cc800c  +3 속성, +4 애니메이션 없는 한 장 그림
        STD    <<3,Y                    ; 9E84 ed23
        LDA    #$06                     ; 9E86 8606
        STA    IO_BANKSWITCH            ; 9E88 b77000
        JSR    shot_side_init           ; 9E8B bd6584  총 각도별 속도
        JSR    shot_side_start          ; 9E8E bd65b6  총구에서 시작
        LDU    #K2_SPRITES1+$310        ; 9E91 ce5b10  중심 목록, 플레이어마다 $24 바이트
        LDA    <<-$0D,X                 ; 9E94 a613
        BEQ    loc_9E9B                 ; 9E96 2703
        LEAU   <$24,U                   ; 9E98 33c824
loc_9E9B
        LDA    <tmp54                   ; 9E9B 9654  탄 번호 x 4
        LSLA                            ; 9E9D 48
        LSLA                            ; 9E9E 48  탄마다 4바이트
        LEAU   A,U                      ; 9E9F 33c6
        LDD    <<-2,Y                   ; 9EA1 ec3e  중심은 4단계 앞에서 시작
        LSLB                            ; 9EA3 58
        ROLA                            ; 9EA4 49
        LSLB                            ; 9EA5 58
        ROLA                            ; 9EA6 49
        ADDD   <<-$0C,Y                 ; 9EA7 e334
        STD    ,U                       ; 9EA9 edc4
        LDD    ,Y                       ; 9EAB eca4  높이도 같다
        LSLB                            ; 9EAD 58
        ROLA                            ; 9EAE 49
        LSLB                            ; 9EAF 58
        ROLA                            ; 9EB0 49
        ADDD   <<-$0A,Y                 ; 9EB1 e336
        STD    <<2,U                    ; 9EB3 ed42
        JMP    player_shot_pose         ; 9EB5 7e9fa2

* 방향 0-7에 따른 원의 시작 위상 0-15.
fire_phase_table
        FCB    $0C,$0A,$08,$06,$04,$02,$00,$0E ; 9EB8
shoot_laser
        ANDA   #$08                     ; 9EC0 8408
        BNE    shoot_spread             ; 9EC2 2652  스프레드
        PSHS   Y                        ; 9EC4 3420
        LDD    #$0009                   ; 9EC6 cc0009  새 레이저는 이전 탄을 없앤다
loc_9EC9
        STA    <<-$10,Y                 ; 9EC9 a730
        LEAY   <$18,Y                   ; 9ECB 31a818  다음 기록
        DECB                            ; 9ECE 5a
        BNE    loc_9EC9                 ; 9ECF 26f8
        PULS   Y                        ; 9ED1 3520
        LDA    #$10                     ; 9ED3 8610  16 단계 빔, $9213 참고
        STA    <<2,Y                    ; 9ED5 a722
        PSHS   Y                        ; 9ED7 3420
        LDB    #$10                     ; 9ED9 c610  소리: 레이저
        JSR    sound_request            ; 9EDB bd89a3
        PULS   Y                        ; 9EDE 3520
        LDU    #shot_flip_16            ; 9EE0 ce9e58  16 방향
        LDA    <$18,X                   ; 9EE3 a68818
        LSRA                            ; 9EE6 44
        LDA    A,U                      ; 9EE7 a6c6
        STA    <<-3,Y                   ; 9EE9 a73d
        PSHS   Y,X                      ; 9EEB 3430
        TFR    Y,X                      ; 9EED 1f21
        LDU    #pshot_laser_pics        ; 9EEF ce66f6  레이저 그림
        JSR    script_set_by_dir        ; 9EF2 bdbe41
        PULS   X,Y                      ; 9EF5 3530
        LDA    #$06                     ; 9EF7 8606
        STA    IO_BANKSWITCH            ; 9EF9 b77000
        JSR    shot_side_init           ; 9EFC bd6584  총 각도별 속도
        JSR    shot_side_start          ; 9EFF bd65b6
        LDA    <<-$0C,Y                 ; 9F02 a634  위치와 속도는 다음 마디들을 위해 보관
        LDB    <<-$0A,Y                 ; 9F04 e636
        STD    <$30,X                   ; 9F06 ed8830  시작 위치
        LDD    <<-2,Y                   ; 9F09 ec3e
        STD    <$42,X                   ; 9F0B ed8842  좌우 속도
        LDD    ,Y                       ; 9F0E eca4
        STD    <$44,X                   ; 9F10 ed8844  높이 속도
        JMP    player_shot_pose         ; 9F13 7e9fa2

* 스프레드: 빈 기록에 최대 5발, 각도 0, -1, +1, -2, +2(한 바퀴는 32 단계).
shoot_spread
        LDD    #$0509                   ; 9F16 cc0509  탄 5발, 기록 9개
        STD    <tmp55                   ; 9F19 dd55
        LDA    <$18,X                   ; 9F1B a68818
        STA    <tmp57                   ; 9F1E 9757  실제 총 각도, +$18 은 탄마다 바뀐다
        PSHS   Y                        ; 9F20 3420
        LDB    #$13                     ; 9F22 c613  소리: 스프레드
        JSR    sound_request            ; 9F24 bd89a3
        PULS   Y                        ; 9F27 3520
loc_9F29
        LDA    <<-$10,Y                 ; 9F29 a630
        BMI    loc_9F79                 ; 9F2B 2b4c  쓰고 있는 기록
        LDU    #shot_flip_8             ; 9F2D ce9e50
        LDA    <$18,X                   ; 9F30 a68818
        LSRA                            ; 9F33 44
        LSRA                            ; 9F34 44
        LDA    A,U                      ; 9F35 a6c6  그림과 뒤집기 비트
        STA    <<-3,Y                   ; 9F37 a73d
        PSHS   Y,X                      ; 9F39 3430
        TFR    Y,X                      ; 9F3B 1f21
        LDU    #pshot_spread_script     ; 9F3D ce67ce  커지는 탄 애니메이션
        JSR    script_set               ; 9F40 bdbe31
        PULS   X,Y                      ; 9F43 3530
        LDA    #$06                     ; 9F45 8606
        STA    IO_BANKSWITCH            ; 9F47 b77000
        JSR    shot_side_init           ; 9F4A bd6584  바뀐 각도에 따른 속도
        LDA    <tmp55                   ; 9F4D 9655
        CMPA   #$05                     ; 9F4F 8105  다섯 중 첫 탄: 그 총구 위치를 나머지에도 쓴다
        BEQ    loc_9F5C                 ; 9F51 2709
        LDD    <$30,X                   ; 9F53 ec8830  나머지는 같은 자리에서 시작
        STA    <<-$0C,Y                 ; 9F56 a734
        STB    <<-$0A,Y                 ; 9F58 e736
        BRA    loc_9F66                 ; 9F5A 200a
loc_9F5C
        JSR    shot_side_start          ; 9F5C bd65b6  첫 탄: 총구 위치
        LDA    <<-$0C,Y                 ; 9F5F a634
        LDB    <<-$0A,Y                 ; 9F61 e636
        STD    <$30,X                   ; 9F63 ed8830  나머지를 위해 보관
loc_9F66
        LDU    #spread_angles           ; 9F66 ce9f92  다음 탄의 각도
        LDA    <tmp55                   ; 9F69 9655
        DECA                            ; 9F6B 4a
        LDA    A,U                      ; 9F6C a6c6
        ADDA   <tmp57                   ; 9F6E 9b57  실제 각도 더하기 오프셋
        ANDA   #$1F                     ; 9F70 841f
        STA    <$18,X                   ; 9F72 a78818
        DEC    <tmp55                   ; 9F75 0a55
        BEQ    loc_9F82                 ; 9F77 2709  5발을 모두 만듦
loc_9F79
        LEAY   <$18,Y                   ; 9F79 31a818
        DEC    <tmp56                   ; 9F7C 0a56
        BEQ    loc_9F82                 ; 9F7E 2702  남은 기록 없음
        BRA    loc_9F29                 ; 9F80 20a7
loc_9F82
        LDA    <tmp57                   ; 9F82 9657  실제 총 각도로 되돌린다
        STA    <$18,X                   ; 9F84 a78818
        LDA    <tmp55                   ; 9F87 9655
        CMPA   #$05                     ; 9F89 8105
        LBNE   player_shot_pose         ; 9F8B 10260013  적어도 하나는 만들었다
        JMP    player_no_shot           ; 9F8F 7e8e7b

* 다음 탄의 각도 오프셋; 인덱스 = 아직 만들 탄의 수 - 1.
spread_angles
        FCB    $00,$02,$FE,$01,$FF      ; 9F92
shoot_start
        LDA    #$06                     ; 9F97 8606
        STA    IO_BANKSWITCH            ; 9F99 b77000
        JSR    shot_side_init           ; 9F9C bd6584  총 각도별 속도
        JSR    shot_side_start          ; 9F9F bd65b6  총구에서 시작

* 탄 생성됨: 이미 진행 중인 자세가 없으면 표 $9FB1 에서 상태별 사격 자세를 고른다.
player_shot_pose
        LDA    <$1E,X                   ; 9FA2 a6881e
        LBNE   player_move              ; 9FA5 1026f46c  자세 고정됨: 이동만
        LDU    #pl_anim_state_table     ; 9FA9 ce9fb1
        LDA    <<-$0F,X                 ; 9FAC a611  상태 -> 자세 처리 루틴
        LSLA                            ; 9FAE 48
        JMP    [A,U]                    ; 9FAF 6ed6

* 플레이어 애니메이션 선택, 인덱스 = 플레이어 상태 -$0F (0-3). X = 플레이어 기록. 넘겨주는 표에는 스크립트 포인터가 있다(뱅크 A).
pl_anim_state_table
        FDB    pl_anim_ground           ; 9FB1
        FDB    player_move              ; 9FB3
        FDB    pl_anim_state2           ; 9FB5
        FDB    pl_anim_state3           ; 9FB7

* 플레이어 상태 3: 표 $6260 / $627A 의 몸통과 다리 스크립트(둘째는 방향 -3으로도 인덱싱한다)
pl_anim_state3
        LDU    #pl_anim_body_water      ; 9FB9 ce6260
        JSR    script_set_body          ; 9FBC bdbe1e  스프라이트 부분 1의 스크립트를 설정한다
        LDU    #pl_anim_legs_water_by_dir ; 9FBF ce627a
        JSR    script_set_upper_dir     ; 9FC2 bdbdf8  부분 2과 3
        JMP    player_move              ; 9FC5 7e9415

* 플레이어 상태 0: 누르고 있는 방향 키에 따른 스크립트
pl_anim_ground
        LDA    <cur_input               ; 9FC8 9638
        BITA   #$0F                     ; 9FCA 850f  좌, 우, 상, 하 중 하나가 눌림
        BEQ    pl_anim_idle             ; 9FCC 2720
        ANDA   #$0B                     ; 9FCE 840b  위만 누른 경우는 따로 처리
        BEQ    pl_anim_up               ; 9FD0 2709
        LDU    #pl_anim_legs_by_dir     ; 9FD2 ce60f8  좌, 우, 하가 든 방향: 방향 -3 으로 스크립트 선택
        JSR    script_set_upper_dir     ; 9FD5 bdbdf8
        JMP    player_move              ; 9FD8 7e9415
pl_anim_up
        LDA    <stage_type              ; 9FDB 96d4
        BEQ    pl_anim_type0            ; 9FDD 2722  스테이지 종류 0은 공통 스크립트 하나를 쓴다
        LDU    #pl_anim_body_up         ; 9FDF ce61ee  위만
        JSR    script_set_body          ; 9FE2 bdbe1e
        LDU    #pl_anim_legs_up         ; 9FE5 ce6210
        JSR    script_set_upper         ; 9FE8 bdbe0b
        JMP    player_floor_object      ; 9FEB 7e8ebd  스크롤 보정 후 플레이어 루틴의 공통 끝부분
pl_anim_idle
        LDA    <stage_type              ; 9FEE 96d4  방향키 없음: 서 있는 스크립트
        BEQ    pl_anim_type0            ; 9FF0 270f
        LDU    #pl_anim_body_idle       ; 9FF2 ce619e
        JSR    script_set_body          ; 9FF5 bdbe1e
        LDU    #pl_anim_legs_idle       ; 9FF8 ce61c0  부분 2과 3
        JSR    script_set_upper         ; 9FFB bdbe0b
        JMP    player_floor_object      ; 9FFE 7e8ebd

* 스테이지 종류 0, 키 없음 또는 위만
pl_anim_type0
        LDU    #corridor_stand_fire     ; A001 ce65b0
        JSR    script_set_body          ; A004 bdbe1e
        JMP    player_floor_object      ; A007 7e8ebd

* 플레이어 상태 2: +$1E = 3 으로 고정, x 속도를 멈추고 스크립트를 고른다
pl_anim_state2
        LDA    #$03                     ; A00A 8603
        STA    <$1E,X                   ; A00C a7881e  +$1E 는 호출한 쪽(9FA2)이 검사하는 값
        CLR    <<-2,X                   ; A00F 6f1e  x 속도의 상위 바이트
        LDA    <stage_type              ; A011 96d4
        BEQ    loc_A01E                 ; A013 2709  스테이지 종류 0은 +$1A 를 먼저 본다
loc_A015
        LDU    #pl_anim_body_lying      ; A015 ce623e  보통 스크립트
        JSR    script_set_body          ; A018 bdbe1e
        JMP    player_floor_object      ; A01B 7e8ebd
loc_A01E
        LDB    <$1A,X                   ; A01E e6881a
        CMPB   #$06                     ; A021 c106  +$1A = 6 은 전용 스크립트가 있다
        BNE    loc_A015                 ; A023 26f0
        LDU    #corridor_lying_fire     ; A025 ce65de  스테이지 종류 0이고 +$1A = 6
        JSR    script_set_body          ; A028 bdbe1e
        JMP    player_floor_object      ; A02B 7e8ebd
