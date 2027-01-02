* room_step.asm - $BFCB 부터

* ---- room_step: 게임 중 매 프레임, 주인공과 적이 움직인 뒤에 부르는 처리 목록 ($684C)
room_step
        JSR    check_player_hit         ; BFCB bdc419   적이나 물건에 맞았는가
        JSR    pick_hearts              ; BFCE bd9d91   하트와 물건 줍기
        JSR    hearts_update            ; BFD1 bd8ca6   모은 하트에 따라 편지 글자 보이기
        JSR    draw_hearts              ; BFD4 bd9f92   주울 것을 화면에 놓기
        JSR    update_doors             ; BFD7 bda0cc   복도의 문 뒤 사건
        JSR    draw_hall_marker         ; BFDA bda635   복도의 깜박이는 표시
        JSR    hall_arrow_blink         ; BFDD bd8fa0   복도의 화살표 점멸
        JSR    heart_fly_start          ; BFE0 bda688   주운 하트를 날릴 준비
        JSR    heart_fly_move           ; BFE3 bda703   날아가는 하트의 이동
        JSR    blink_and_mark           ; BFE6 bd973e   방 4, 5의 깜박이는 표식
        JSR    last_heart_students      ; BFE9 bd9722   방 시작 직후의 정리
        JSR    secret_room4_near        ; BFEC bd9411   방 4의 숨은 보너스 자리
        JSR    door_hit_obj1            ; BFEF bdc60d   문에 맞은 obj1
        JSR    door_hit_obj13           ; BFF2 bdc614   문에 맞은 obj13
        JSR    door_hit_obj3            ; BFF5 bdc5f4   문에 맞은 obj3
        JSR    check_enemy_hit          ; BFF8 bdc8c0   던진 물건이 적에 맞았는가
        JSR    door_timer_step          ; BFFB bdc2eb   열린 문 닫기
        JSR    garden_exit_check        ; BFFE bdc022   방 6의 끝
        JSR    door_control             ; C001 bdc053   문 열고 나가기
        LDA    <stage                   ; C004 9671     방마다 다른 처리
        BEQ    room_step_students       ; C006 2710     방 0
        CMPA   #$02                     ; C008 8102     방 2가 아니면 끝
        BNE    room_step_popups         ; C00A 2612     (방 1, 3-7)
        LDA    obj0_state               ; C00C b62c01   방 2: 이미 넘어지는 중(동작 6)이면
        CMPA   #$06                     ; C00F 8106
        BEQ    room_step_popups         ; C011 270b     검사하지 않는다
        JSR    bump_objects             ; C013 bdc579   춤추는 인물과 부딪혔는가
        BRA    room_step_popups         ; C016 2006
room_step_students
        JSR    students_step            ; C018 bdc6ab   방 0: 밀려난 학생의 이동
        JSR    student_shove            ; C01B bdc7a3   오래 붙어 있으면 학생이 밀쳐 낸다
room_step_popups
        JSR    popup_timers             ; C01E bdc871   점수 글자의 표시 시간
        RTS                             ; C021 39

* ---- garden_exit_check: 방 6에서 하트를 다 모으고 위쪽 가운데로 가면 방 7(엔딩)로 넘어간다
garden_exit_check
        LDA    <stage                   ; C022 9671     방 6에서만
        CMPA   #$06                     ; C024 8106
        BNE    loc_C052                 ; C026 262a     다른 방이면 끝
        LDA    exit_open                ; C028 b631fd   하트를 다 모았는가
        BEQ    loc_C052                 ; C02B 2725     아직 다 모으지 않았다
        LDA    obj0_y                   ; C02D b62c06   Y $8C 이상이고
        CMPA   #$8C                     ; C030 818c
        BCS    loc_C052                 ; C032 251e     아직 아래쪽이다
        LDA    obj0_x                   ; C034 b62c04   X $68부터
        CMPA   #$68                     ; C037 8168
        BCS    loc_C052                 ; C039 2517     왼쪽 밖이면 아직
        CMPA   #$98                     ; C03B 8198     $98까지면
        BHI    loc_C052                 ; C03D 2213
        CLR    obj0_flags               ; C03F 7f2c12   주인공 표시와
        CLR    obj15_12                 ; C042 7f2f5a   obj15 표시를 지우고
        JSR    snd_stop                 ; C045 bdbcbc   소리를 멈춘 뒤
        JSR    snd_garden_done          ; C048 bdbd39   완료 음악
        LDD    #$0705                   ; C04B cc0705   방 7, 단계 5(다음 방 준비)로
        STA    <stage                   ; C04E 9771
        STB    <game_state              ; C050 d708
loc_C052
        RTS                             ; C052 39

* ---- door_control: 문 앞에 선 주인공의 문 열기, 닫기, 나가기를 처리한다
* door_phase: 0 문 밖, 2 문 앞, 4 문을 지나감. 문 열기 버튼은 버튼 1(pad 비트 4)이다.
* 방 1, 3에서는 언제나, 나머지 방에서는 exit_open이 켜진 뒤에만 열 수 있다.
* +$1A(주인공) = 행선지 항목 주소 {새 방에서 추적자가 열고 들어올 문 번호, 방 번호, 입구 번호}. 첫 바이트 0 = 들어갈 수 없는 문.
door_control
        LDX    #obj0_ix                 ; C053 8e2c10   X = 주인공
        LDA    door_phase               ; C056 b630f8   문을 지나갔으면
        CMPA   #$04                     ; C059 8104
        LBEQ   leave_room               ; C05B 102701cd 다음 방으로
        LDA    <<-$0F,X                 ; C05F a611     동작 2 중에는 문을 다루지 않는다
        CMPA   #$02                     ; C061 8102
        BEQ    door_not_here            ; C063 2726     문 앞 처리 없이 끝
        JSR    find_door                ; C065 bdc37a   어느 문 앞에 있는가
        BCC    door_not_here            ; C068 2421     문 앞이 아니다
        STY    <<$0A,X                  ; C06A 10af0a   행선지 항목 기억
        STU    <$14,X                   ; C06D ef8814   문 영역 항목 기억
        LDA    ,U                       ; C070 a6c4     문 번호 (비트 7은 목록 끝 표시)
        ANDA   #$7F                     ; C072 847f     문 번호만 남긴다
        DECA                            ; C074 4a       1부터이므로 하나 뺀다
        LDB    #$08                     ; C075 c608     상태 기록은 문마다 8바이트
        MUL                             ; C077 3d
        LDU    #door_slots              ; C078 ce3120   문 상태 기록 표
        LEAU   D,U                      ; C07B 33cb
        CLR    <<2,U                    ; C07D 6f42     문 앞에 있는 동안은 자동으로 닫히지 않게 시간을 되돌린다
        LDA    door_phase               ; C07F b630f8   find_door가 막 2로 해 두었으므로
        CMPA   #$02                     ; C082 8102
        BCC    door_check               ; C084 2409     언제나 여기서 갈라진다
        CMPA   #$01                     ; C086 8101     아래 두 명령은 실행되지 않는 것으로 보인다
        LBRA   door_close_check         ; C088 16009d   무조건 닫기 검사로
door_not_here
        JSR    unblink_door             ; C08B bdc3e8   깜박이던 문의 색을 되돌린다
        RTS                             ; C08E 39
door_check
        LDB    <<1,U                    ; C08F e641     문이 열려 있는가
        BNE    door_is_open             ; C091 2602
        BRA    door_is_closed           ; C093 202a     닫혀 있다
door_is_open
        LDA    <<-$0F,X                 ; C095 a611     고함(동작 4) 중에는 들어가지 않는다
        CMPA   #$04                     ; C097 8104
        BEQ    door_try_close           ; C099 271a
        LDY    <<$0A,X                  ; C09B 10ae0a   행선지 항목
        LDA    ,Y                       ; C09E a6a4     들어갈 수 없는 문이면
        BEQ    door_try_close           ; C0A0 2713     건너뛴다
        LDA    <stage                   ; C0A2 9671     방 1과
        CMPA   #$01                     ; C0A4 8101
        BEQ    door_walk_in             ; C0A6 2709     방 3은 언제나 드나들 수 있고
        CMPA   #$03                     ; C0A8 8103
        BEQ    door_walk_in             ; C0AA 2705
        LDA    exit_open                ; C0AC b631fd   다른 방은 하트를 다 모아야 한다
        BEQ    door_try_close           ; C0AF 2704     출구가 아직 닫혀 있다
door_walk_in
        LDA    #$05                     ; C0B1 8605     동작 5 = 열린 문 안에서 걷기
        STA    <<-$0F,X                 ; C0B3 a711     주인공 동작 5로
door_try_close
        LDA    door_phase               ; C0B5 b630f8   문 앞이면
        CMPA   #$02                     ; C0B8 8102
        LBEQ   door_close_check         ; C0BA 1027006a 버튼으로 닫을 수 있다
        RTS                             ; C0BE 39
door_is_closed
        LDA    <stage                   ; C0BF 9671     방 1과
        CMPA   #$01                     ; C0C1 8101
        BEQ    door_try_open            ; C0C3 2715     방 3은 바로 열 수 있다
        CMPA   #$03                     ; C0C5 8103
        BEQ    door_try_open            ; C0C7 2711
        LDA    exit_open                ; C0C9 b631fd   다른 방은 출구가 열려야 한다
        LBEQ   loc_C172                 ; C0CC 102700a2 열 수 없는 문이면 끝
        LDA    <stage                   ; C0D0 9671     방 번호 비교의 결과는
        CMPA   #$00                     ; C0D2 8100
        BEQ    door_try_open            ; C0D4 2704     어느 쪽이든 다음 명령으로 가므로
        CMPA   #$02                     ; C0D6 8102
        BNE    door_try_open            ; C0D8 2600     쓸모가 없다
door_try_open
        LDB    <<1,U                    ; C0DA e641     이미 열렸으면 끝
        LBNE   loc_C172                 ; C0DC 10260092
        STU    door_rec_ptr             ; C0E0 ff30fd   지금 문을 기억
        JSR    blink_door               ; C0E3 bdc3d3   열 수 있는 문이라고 깜박인다
        LDA    <<-$0F,X                 ; C0E6 a611     고함(동작 4) 중이거나
        CMPA   #$04                     ; C0E8 8104
        LBEQ   loc_C172                 ; C0EA 10270084
        CMPA   #$02                     ; C0EE 8102     동작 2이면 열지 않는다
        LBEQ   loc_C172                 ; C0F0 1027007e 동작 2
        LDB    <pad_old                 ; C0F4 d63a     이번 프레임에 새로 눌린
        COMB                            ; C0F6 53       직전에 눌리지 않았고
        ANDB   <pad                     ; C0F7 d439     지금 눌린 비트
        ANDB   #$10                     ; C0F9 c410     버튼 1
        LBEQ   loc_C172                 ; C0FB 10270073 누르지 않았다
        JSR    unblink_door             ; C0FF bdc3e8   깜박임을 끄고
        INC    <<1,U                    ; C102 6c41     열림으로 표시
        LDA    ,U                       ; C104 a6c4     그림 번호 0-21 = 열린 문
        DECA                            ; C106 4a
        PSHS   U                        ; C107 3440
        JSR    draw_door                ; C109 bdc33d   문을 그린다
        PULS   U                        ; C10C 3540
        JSR    door_open_sound          ; C10E bdc208   여는 소리
        LDY    #obj1_ix                 ; C111 108e2c48 문 앞에 있던 적을 친다:
        JSR    door_hit_enemy           ; C115 bdc173   obj1
        LDY    #obj13_ix                ; C118 108e2ee8 obj13
        JSR    door_hit_enemy           ; C11C bdc173   (같은 검사)
        LDY    #obj3_ix                 ; C11F 108e2cb8 obj3
        JSR    door_hit_enemy           ; C123 bdc173   던지는 인물의 물건도 문에 튕긴다
        BRA    loc_C172                 ; C126 204a
door_close_check
        LDB    <<1,U                    ; C128 e641     닫혀 있으면 끝
        BEQ    loc_C172                 ; C12A 2746
        STU    door_rec_ptr             ; C12C ff30fd   지금 문을 기억
        JSR    blink_door               ; C12F bdc3d3   깜박인다
        LDA    <<-$0F,X                 ; C132 a611     고함(동작 4) 중이면
        CMPA   #$04                     ; C134 8104
        BEQ    loc_C172                 ; C136 273a     닫지 않는다
        LDB    <pad_old                 ; C138 d63a     새로 눌린
        COMB                            ; C13A 53       직전에 눌리지 않았고
        ANDB   <pad                     ; C13B d439     지금 눌린 비트
        ANDB   #$10                     ; C13D c410     버튼 1
        BEQ    loc_C172                 ; C13F 2731
        JSR    unblink_door             ; C141 bdc3e8   깜박임을 끄고
        LDA    <<-$0F,X                 ; C144 a611     넘어지는 중(동작 6)이면 닫지 않는다
        CMPA   #$06                     ; C146 8106
        BEQ    loc_C172                 ; C148 2728
        CLR    <<-$0F,X                 ; C14A 6f11     걷기 상태로
        CLR    <<1,U                    ; C14C 6f41     닫힘으로 표시
        LDA    ,U                       ; C14E a6c4     문 번호
        DECA                            ; C150 4a
        ADDA   #$16                     ; C151 8b16     그림 번호 22-43 = 닫힌 문
        PSHS   U                        ; C153 3440
        JSR    draw_door                ; C155 bdc33d   문을 그린다
        LDY    #obj1_ix                 ; C158 108e2c48 닫히는 문도 앞에 있던 적을 친다
        JSR    door_hit_enemy           ; C15C bdc173   obj1
        LDY    #obj13_ix                ; C15F 108e2ee8 obj13
        JSR    door_hit_enemy           ; C163 bdc173   같은 검사
        LDY    #obj3_ix                 ; C166 108e2cb8 obj3
        JSR    door_hit_enemy           ; C16A bdc173
        PULS   U                        ; C16D 3540
        JSR    door_close_sound         ; C16F bdc20c   닫는 소리
loc_C172
        RTS                             ; C172 39

* ---- door_hit_enemy: 여닫는 문 앞에 적(Y)이 있으면 문으로 쳐서 600점을 준다
* 문 번호 3 이상이고 $0A, $12가 아닌 문(복도의 보통 문)만 해당한다. +$19 = 1로 하면 door_hit 루틴들이 적을 날려 보낸다.
* 적이 문턱보다 0-$10픽셀 위에 있고 X가 문의 왼쪽 - 8에서 오른쪽 사이면 맞는다.
door_hit_enemy
        LDX    #obj0_ix                 ; C173 8e2c10   X = 주인공
        LDA    <<-$10,Y                 ; C176 a630     적이 없으면 끝
        BEQ    loc_C172                 ; C178 27f8
        LDA    <<-$0F,X                 ; C17A a611     주인공이 동작 2이면 끝
        CMPA   #$02                     ; C17C 8102
        BEQ    loc_C172                 ; C17E 27f2
        LDA    <<9,Y                    ; C180 a629     이미 맞은 적이면 끝
        BNE    loc_C172                 ; C182 26ee
        LDU    <$14,X                   ; C184 ee8814   문 영역 {번호, Y, X 왼쪽, X 오른쪽}
        LDA    ,U                       ; C187 a6c4     문 번호
        ANDA   #$7F                     ; C189 847f
        CMPA   #$03                     ; C18B 8103     1, 2번은 방의 출구
        BCS    loc_C207                 ; C18D 2578
        CMPA   #$0A                     ; C18F 810a     $0A와
        BEQ    loc_C207                 ; C191 2774
        CMPA   #$12                     ; C193 8112     $12는 넓은 문
        BEQ    loc_C207                 ; C195 2770
        LDA    <<-$0A,Y                 ; C197 a636     적이 주인공보다
        SUBA   <<-$0A,X                 ; C199 a016     적과 주인공의 높이 차
        BCS    loc_C207                 ; C19B 256a     아래에 있거나
        CMPA   #$10                     ; C19D 8110     $10픽셀보다 위면 빗나감
        BHI    loc_C207                 ; C19F 2266
        LDA    <<-$0C,Y                 ; C1A1 a634     문의 오른쪽 끝
        CMPA   <<3,U                    ; C1A3 a143     문 오른쪽 끝보다 오른쪽이면 빗나감
        BHI    loc_C207                 ; C1A5 2260
        ADDA   #$08                     ; C1A7 8b08     문의 왼쪽 끝은 8픽셀 여유
        CMPA   <<2,U                    ; C1A9 a142     문 왼쪽 끝보다 왼쪽이면 빗나감
        BCS    loc_C207                 ; C1AB 255a
        LDA    <<-$0F,Y                 ; C1AD a631     쓰러져 있던(상태 $0A) 적이면
        CMPA   #$0A                     ; C1AF 810a
        BNE    door_hit_mark            ; C1B1 262f     먼저 일으켜 세운다
        PSHS   U,Y,X                    ; C1B3 3470
        TFR    Y,X                      ; C1B5 1f21     X = 적
        LDU    door_rec_ptr             ; C1B7 fe30fd   문의 상태
        CLRB                            ; C1BA 5f       열리면 오른쪽(0)
        LDA    <<1,U                    ; C1BB a641
        BNE    loc_C1C1                 ; C1BD 2602
        LDB    #$02                     ; C1BF c602     닫히면 왼쪽(2)
loc_C1C1
        STB    <<-3,X                   ; C1C1 e71d     적이 보는 방향
        LDA    <<-$0C,X                 ; C1C3 a614     두 번째 스프라이트를
        STA    <$1C,X                   ; C1C5 a7881c
        LDA    <<-$0A,X                 ; C1C8 a616     다시 몸 위에 맞춘다
        ADDA   #$10                     ; C1CA 8b10
        STA    <$1E,X                   ; C1CC a7881e
        LDU    #anim_teacher            ; C1CF cedd4b   obj1의 걷기 애니메이션
        CMPX   #obj1_ix                 ; C1D2 8c2c48   obj1인가
        BEQ    door_hit_anim            ; C1D5 2703
        LDU    #anim_actor3             ; C1D7 cedcdf   obj13과 obj3은 다른 표
door_hit_anim
        JSR    anim_set                 ; C1DA bd6660   방향에 맞는 걷기로
        JSR    set_dir_velocity         ; C1DD bd7dd4   방향에 맞는 속도
        PULS   X,Y,U                    ; C1E0 3570
door_hit_mark
        LDA    #$01                     ; C1E2 8601     문에 맞았다는 표시
        STA    <<9,Y                    ; C1E4 a729
        LDU    door_rec_ptr             ; C1E6 fe30fd   지금 문
        LDA    <<1,U                    ; C1E9 a641     열리는 문이면 오른쪽, 닫히는 문이면 왼쪽으로 날아간다
        STA    <$13,Y                   ; C1EB a7a813   날아갈 방향으로 쓰인다 ($C64D)
        LDA    <<7,Y                    ; C1EE a627     걷던 가로 방향을 뒤집는다
        COMA                            ; C1F0 43       1은 2로, 2는 1로
        ANDA   #$03                     ; C1F1 8403
        STA    <<7,Y                    ; C1F3 a727     마지막 가로 방향과
        STA    <<8,Y                    ; C1F5 a728     지금 방향
        LDA    <<-$0C,Y                 ; C1F7 a634     점수 글자는
        LDB    <<-$0A,Y                 ; C1F9 e636
        ADDB   #$28                     ; C1FB cb28     적보다 $28픽셀 위
        TFR    D,U                      ; C1FD 1f03
        LDA    #$02                     ; C1FF 8602     점수 종류 2 = 600점
        JSR    award_points             ; C201 bd96ea   점수를 더하고 글자를 띄운다
        JMP    snd_door_hit             ; C204 7ebd02   문에 맞는 소리
loc_C207
        RTS                             ; C207 39

* ---- door_open_sound: 문(U)을 여는 소리. 문 $0A, $12는 다른 소리를 쓴다
door_open_sound
        LDA    #$01                     ; C208 8601     1 = 열기
        BRA    door_sound               ; C20A 2002

* ---- door_close_sound: 문(U)을 닫는 소리
door_close_sound
        LDA    #$02                     ; C20C 8602     2 = 닫기
door_sound
        LDB    ,U                       ; C20E e6c4     문 번호
        CMPB   #$0A                     ; C210 c10a     $0A(방 1)와
        BEQ    loc_C218                 ; C212 2704
        CMPB   #$12                     ; C214 c112     $12(방 3)는 넓은 문
        BNE    loc_C222                 ; C216 260a
loc_C218
        CMPA   #$01                     ; C218 8101     여는 중인가
        BEQ    loc_C21F                 ; C21A 2703
        JMP    snd_wide_door_close      ; C21C 7ebd57   넓은 문 닫기
loc_C21F
        JMP    snd_wide_door_open       ; C21F 7ebd5c   넓은 문 열기
loc_C222
        CMPA   #$01                     ; C222 8101     여는 중인가
        BEQ    loc_C229                 ; C224 2703
        JMP    snd_door_close           ; C226 7ebd34   보통 문 닫기
loc_C229
        JMP    snd_door_open            ; C229 7ebcfd   보통 문 열기

* ---- leave_room: 문을 지나갔을 때 다음 방과 추적자의 등장 시각을 정한다
* chase_delay = 추적자와의 거리(가로 + 세로, 최소 $60). 멀리 떼어 놓을수록 다음 방에 늦게 따라온다.
* 거리를 재는 상대는 obj0 + $70 = obj2인데 다음 방에 따라오는 것은 obj1이다. obj1까지의 간격은 $38이므로 원작의 실수일 수 있다(?).
* 이 방의 첫 방문이면 남은 던질 물건 수에 따라 보너스를 준다. 끝나면 game_state = 5(다음 방 준비).
leave_room
        CLR    <enter_step              ; C22C 0f86     추적자 등장 단계를 처음으로
        LDA    <$60,X                   ; C22E a68860   obj2가 있는가
        BEQ    loc_C24D                 ; C231 271a
        LDA    <<-$0C,X                 ; C233 a614     가로 거리
        SUBA   <$64,X                   ; C235 a08864   obj2의 X
        BCC    loc_C23B                 ; C238 2401
        NEGA                            ; C23A 40       절댓값
loc_C23B
        STA    <chase_delay             ; C23B 9789     가로 거리 보관
        LDA    <<-$0A,X                 ; C23D a616     세로 거리
        SUBA   <$66,X                   ; C23F a08866   obj2의 Y
        BCC    loc_C245                 ; C242 2401
        NEGA                            ; C244 40       절댓값
loc_C245
        ADDA   <chase_delay             ; C245 9b89     두 거리의 합
        BCC    leave_min_delay          ; C247 2406
        LDA    #$FF                     ; C249 86ff     넘치면 $FF
        BRA    leave_min_delay          ; C24B 2002
loc_C24D
        LDA    #$80                     ; C24D 8680     상대가 없으면 $80
leave_min_delay
        CMPA   #$60                     ; C24F 8160     최소 $60프레임
        BHI    loc_C255                 ; C251 2202
        LDA    #$60                     ; C253 8660
loc_C255
        STA    <chase_delay             ; C255 9789     다음 방에서 추적자가 나올 때까지
        LDA    <stage                   ; C257 9671     이 방의 방문 횟수를 찾는다
        BNE    loc_C25F                 ; C259 2604
        LDA    <visits_room0            ; C25B 968d     방 0
        BRA    leave_first_visit        ; C25D 2018
loc_C25F
        CMPA   #$04                     ; C25F 8104
        BNE    loc_C267                 ; C261 2604
        LDA    <visits_stage4           ; C263 968e     방 4
        BRA    leave_first_visit        ; C265 2010
loc_C267
        CMPA   #$05                     ; C267 8105
        BNE    loc_C26F                 ; C269 2604
        LDA    <visits_room5            ; C26B 968f     방 5
        BRA    leave_first_visit        ; C26D 2008
loc_C26F
        CMPA   #$02                     ; C26F 8102
        BNE    leave_next_room          ; C271 2621
        LDA    <visits_stage2           ; C273 9690     방 2
        BRA    leave_first_visit        ; C275 2000
leave_first_visit
        CMPA   #$01                     ; C277 8101     첫 방문인가
        BNE    leave_next_room          ; C279 2619
        CLR    intro_bonus_cnt          ; C27B 7f28d8   다음 방에서 남은 보너스를 세게 한다
        LDA    item_stock0              ; C27E b62b0d   남은 던질 물건 세 자리의 합
        ADDA   item_stock1              ; C281 bb2b0e   두 번째 자리
        ADDA   item_stock2              ; C284 bb2b0f   세 번째 자리
        BEQ    leave_next_room          ; C287 270b     하나도 없으면 보너스 없음
        LDU    #stock_bonus_tbl         ; C289 cef207   남은 수별 점수 표
        DECA                            ; C28C 4a       1개부터 시작
        LDB    A,U                      ; C28D e6c6
        LDA    #$04                     ; C28F 8604     작업 4 = 점수 더하기
        JSR    post_task                ; C291 bd6643   점수 요청
leave_next_room
        LDU    <<$0A,X                  ; C294 ee0a     행선지 항목에서
        LDD    <<1,U                    ; C296 ec41     다음 방 번호와 입구 번호
        STD    <stage                   ; C298 dd71
        LDA    #$05                     ; C29A 8605     다음 방 준비 단계로
        STA    <game_state              ; C29C 9708
        PSHS   U                        ; C29E 3440
        LDX    #obj0_on                 ; C2A0 8e2c00
        LDA    <entry_pos               ; C2A3 9672     입구 번호
        ANDA   #$0F                     ; C2A5 840f     입구 번호 0-15
        LDU    #door_front_pos          ; C2A7 ced4c3   입구별 좌표 표 (Y, X)
        LSLA                            ; C2AA 48
        LEAU   A,U                      ; C2AB 33c6
        LDD    ,U                       ; C2AD ecc4     A = Y, B = X
        STB    <entry_x                 ; C2AF d787     추적자가 나타날 X
        ADDA   #$08                     ; C2B1 8b08     문턱보다 8픽셀 위에서 내려온다
        STA    <entry_y                 ; C2B3 9788     추적자가 나타날 Y
        LDY    #entry_seg_r1            ; C2B5 108ef210 방 1의 구간 번호 표
        LDA    <stage                   ; C2B9 9671     다음 방이 방 1인가
        CMPA   #$01                     ; C2BB 8101
        BEQ    leave_seg                ; C2BD 270c
        LDY    #entry_seg_r3            ; C2BF 108ef213 방 3의 구간 번호 표
        CMPA   #$03                     ; C2C3 8103     다음 방이 방 3인가
        BEQ    leave_seg                ; C2C5 2704
        CLR    <entry_zone              ; C2C7 0f8a     다른 방은 구간이 없다
        BRA    leave_done               ; C2C9 2016
leave_seg
        LDA    ,U                       ; C2CB a6c4     입구의 높이로 구간을 정한다
        CMPA   #$98                     ; C2CD 8198     Y $98 이상: 위층
        BCS    loc_C2D5                 ; C2CF 2504
        LDA    ,Y                       ; C2D1 a6a4     위층의 구간
        BRA    leave_seg_set            ; C2D3 200a
loc_C2D5
        CMPA   #$50                     ; C2D5 8150     Y $50 이상: 가운데층
        BCS    loc_C2DD                 ; C2D7 2504
        LDA    <<1,Y                    ; C2D9 a621     가운데층의 구간
        BRA    leave_seg_set            ; C2DB 2002
loc_C2DD
        LDA    <<2,Y                    ; C2DD a622     그 아래: 아래층
leave_seg_set
        STA    <entry_zone              ; C2DF 978a     추적자의 시작 구간
leave_done
        PULS   U                        ; C2E1 3540
        LDA    ,U                       ; C2E3 a6c4     추적자가 열고 들어올 문
        STA    <entry_door_no           ; C2E5 978c
        CLR    door_phase               ; C2E7 7f30f8   문 상태를 처음으로
        RTS                             ; C2EA 39
