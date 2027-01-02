* room_step.asm - $C0D2 부터

* ---- room_step: 게임 중 매 프레임, 주인공과 적이 움직인 뒤에 부르는 처리 목록 ($6863)
room_step
        JSR    check_player_hit         ; C0D2 bdc520   적이나 물건에 맞았는가
        JSR    pick_hearts              ; C0D5 bd9d8c   하트와 물건 줍기
        JSR    hearts_update            ; C0D8 bd8caf   모은 하트에 따라 편지 글자 보이기
        JSR    draw_hearts              ; C0DB bd9f8d   주울 것을 화면에 놓기
        JSR    update_doors             ; C0DE bda0c7   복도의 문 뒤 사건
        JSR    draw_hall_marker         ; C0E1 bda630   복도의 깜박이는 표시
        JSR    hall_arrow_blink         ; C0E4 bd8fa9   복도의 화살표 점멸
        JSR    heart_fly_start          ; C0E7 bda683   주운 하트를 날릴 준비
        JSR    heart_fly_move           ; C0EA bda6fe   날아가는 하트의 이동
        JSR    blink_and_mark           ; C0ED bd972c   방 4, 5의 깜박이는 표식
        JSR    last_heart_students      ; C0F0 bd9710   방 시작 직후의 정리
        JSR    secret_room4_near        ; C0F3 bd93fd   방 4의 숨은 보너스 자리
        JSR    door_hit_obj1            ; C0F6 bdc714   문에 맞은 obj1
        JSR    door_hit_obj13           ; C0F9 bdc71b   문에 맞은 obj13
        JSR    door_hit_obj3            ; C0FC bdc6fb   문에 맞은 obj3
        JSR    check_enemy_hit          ; C0FF bdc9ec   던진 물건이 적에 맞았는가
        JSR    door_timer_step          ; C102 bdc3f2   열린 문 닫기
        JSR    garden_exit_check        ; C105 bdc129   방 6의 끝
        JSR    door_control             ; C108 bdc15a   문 열고 나가기
        LDA    <stage                   ; C10B 9671     방마다 다른 처리
        BEQ    room_step_students       ; C10D 2710     방 0
        CMPA   #$02                     ; C10F 8102     방 2가 아니면 끝
        BNE    room_step_popups         ; C111 2612     (방 1, 3-7)
        LDA    obj0_state               ; C113 b62c01   방 2: 이미 넘어지는 중(동작 6)이면
        CMPA   #$06                     ; C116 8106
        BEQ    room_step_popups         ; C118 270b     검사하지 않는다
        JSR    bump_objects             ; C11A bdc680   춤추는 인물과 부딪혔는가
        BRA    room_step_popups         ; C11D 2006
room_step_students
        JSR    students_step            ; C11F bdc7d7   방 0: 밀려난 학생의 이동
        JSR    student_shove            ; C122 bdc8cf   오래 붙어 있으면 학생이 밀쳐 낸다
room_step_popups
        JSR    popup_timers             ; C125 bdc99d   점수 글자의 표시 시간
        RTS                             ; C128 39

* ---- garden_exit_check: 방 6에서 하트를 다 모으고 위쪽 가운데로 가면 방 7(엔딩)로 넘어간다
garden_exit_check
        LDA    <stage                   ; C129 9671     방 6에서만
        CMPA   #$06                     ; C12B 8106
        BNE    loc_C159                 ; C12D 262a     다른 방이면 끝
        LDA    exit_open                ; C12F b631fd   하트를 다 모았는가
        BEQ    loc_C159                 ; C132 2725     아직 다 모으지 않았다
        LDA    obj0_y                   ; C134 b62c06   Y $8C 이상이고
        CMPA   #$8C                     ; C137 818c
        BCS    loc_C159                 ; C139 251e     아직 아래쪽이다
        LDA    obj0_x                   ; C13B b62c04   X $68부터
        CMPA   #$68                     ; C13E 8168
        BCS    loc_C159                 ; C140 2517     왼쪽 밖이면 아직
        CMPA   #$98                     ; C142 8198     $98까지면
        BHI    loc_C159                 ; C144 2213
        CLR    obj0_flags               ; C146 7f2c12   주인공 표시와
        CLR    obj15_12                 ; C149 7f2f5a   obj15 표시를 지우고
        JSR    snd_stop                 ; C14C bdbce2   소리를 멈춘 뒤
        JSR    snd_garden_done          ; C14F bdbd5f   완료 음악
        LDD    #$0705                   ; C152 cc0705   방 7, 단계 5(다음 방 준비)로
        STA    <stage                   ; C155 9771
        STB    <game_state              ; C157 d708
loc_C159
        RTS                             ; C159 39

* ---- door_control: 문 앞에 선 주인공의 문 열기, 닫기, 나가기를 처리한다
* door_phase: 0 문 밖, 2 문 앞, 4 문을 지나감. 문 열기 버튼은 버튼 1(pad 비트 4)이다.
* 방 1, 3에서는 언제나, 나머지 방에서는 exit_open이 켜진 뒤에만 열 수 있다.
* +$1A(주인공) = 행선지 항목 주소 {새 방에서 추적자가 열고 들어올 문 번호, 방 번호, 입구 번호}. 첫 바이트 0 = 들어갈 수 없는 문.
door_control
        LDX    #obj0_ix                 ; C15A 8e2c10   X = 주인공
        LDA    door_phase               ; C15D b630f8   문을 지나갔으면
        CMPA   #$04                     ; C160 8104
        LBEQ   leave_room               ; C162 102701cd 다음 방으로
        LDA    <<-$0F,X                 ; C166 a611     동작 2 중에는 문을 다루지 않는다
        CMPA   #$02                     ; C168 8102
        BEQ    door_not_here            ; C16A 2726     문 앞 처리 없이 끝
        JSR    find_door                ; C16C bdc481   어느 문 앞에 있는가
        BCC    door_not_here            ; C16F 2421     문 앞이 아니다
        STY    <<$0A,X                  ; C171 10af0a   행선지 항목 기억
        STU    <$14,X                   ; C174 ef8814   문 영역 항목 기억
        LDA    ,U                       ; C177 a6c4     문 번호 (비트 7은 목록 끝 표시)
        ANDA   #$7F                     ; C179 847f     문 번호만 남긴다
        DECA                            ; C17B 4a       1부터이므로 하나 뺀다
        LDB    #$08                     ; C17C c608     상태 기록은 문마다 8바이트
        MUL                             ; C17E 3d
        LDU    #door_slots              ; C17F ce3120   문 상태 기록 표
        LEAU   D,U                      ; C182 33cb
        CLR    <<2,U                    ; C184 6f42     문 앞에 있는 동안은 자동으로 닫히지 않게 시간을 되돌린다
        LDA    door_phase               ; C186 b630f8   find_door가 막 2로 해 두었으므로
        CMPA   #$02                     ; C189 8102
        BCC    door_check               ; C18B 2409     언제나 여기서 갈라진다
        CMPA   #$01                     ; C18D 8101     아래 두 명령은 실행되지 않는 것으로 보인다
        LBRA   door_close_check         ; C18F 16009d   무조건 닫기 검사로
door_not_here
        JSR    unblink_door             ; C192 bdc4ef   깜박이던 문의 색을 되돌린다
        RTS                             ; C195 39
door_check
        LDB    <<1,U                    ; C196 e641     문이 열려 있는가
        BNE    door_is_open             ; C198 2602
        BRA    door_is_closed           ; C19A 202a     닫혀 있다
door_is_open
        LDA    <<-$0F,X                 ; C19C a611     박치기(동작 4) 중에는 들어가지 않는다
        CMPA   #$04                     ; C19E 8104
        BEQ    door_try_close           ; C1A0 271a
        LDY    <<$0A,X                  ; C1A2 10ae0a   행선지 항목
        LDA    ,Y                       ; C1A5 a6a4     들어갈 수 없는 문이면
        BEQ    door_try_close           ; C1A7 2713     건너뛴다
        LDA    <stage                   ; C1A9 9671     방 1과
        CMPA   #$01                     ; C1AB 8101
        BEQ    door_walk_in             ; C1AD 2709     방 3은 언제나 드나들 수 있고
        CMPA   #$03                     ; C1AF 8103
        BEQ    door_walk_in             ; C1B1 2705
        LDA    exit_open                ; C1B3 b631fd   다른 방은 하트를 다 모아야 한다
        BEQ    door_try_close           ; C1B6 2704     출구가 아직 닫혀 있다
door_walk_in
        LDA    #$05                     ; C1B8 8605     동작 5 = 열린 문 안에서 걷기
        STA    <<-$0F,X                 ; C1BA a711     주인공 동작 5로
door_try_close
        LDA    door_phase               ; C1BC b630f8   문 앞이면
        CMPA   #$02                     ; C1BF 8102
        LBEQ   door_close_check         ; C1C1 1027006a 버튼으로 닫을 수 있다
        RTS                             ; C1C5 39
door_is_closed
        LDA    <stage                   ; C1C6 9671     방 1과
        CMPA   #$01                     ; C1C8 8101
        BEQ    door_try_open            ; C1CA 2715     방 3은 바로 열 수 있다
        CMPA   #$03                     ; C1CC 8103
        BEQ    door_try_open            ; C1CE 2711
        LDA    exit_open                ; C1D0 b631fd   다른 방은 출구가 열려야 한다
        LBEQ   loc_C279                 ; C1D3 102700a2 열 수 없는 문이면 끝
        LDA    <stage                   ; C1D7 9671     방 번호 비교의 결과는
        CMPA   #$00                     ; C1D9 8100
        BEQ    door_try_open            ; C1DB 2704     어느 쪽이든 다음 명령으로 가므로
        CMPA   #$02                     ; C1DD 8102
        BNE    door_try_open            ; C1DF 2600     쓸모가 없다
door_try_open
        LDB    <<1,U                    ; C1E1 e641     이미 열렸으면 끝
        LBNE   loc_C279                 ; C1E3 10260092
        STU    door_rec_ptr             ; C1E7 ff30fd   지금 문을 기억
        JSR    blink_door               ; C1EA bdc4da   열 수 있는 문이라고 깜박인다
        LDA    <<-$0F,X                 ; C1ED a611     박치기(동작 4) 중이거나
        CMPA   #$04                     ; C1EF 8104
        LBEQ   loc_C279                 ; C1F1 10270084
        CMPA   #$02                     ; C1F5 8102     동작 2이면 열지 않는다
        LBEQ   loc_C279                 ; C1F7 1027007e 동작 2
        LDB    <pad_old                 ; C1FB d63a     이번 프레임에 새로 눌린
        COMB                            ; C1FD 53       직전에 눌리지 않았고
        ANDB   <pad                     ; C1FE d439     지금 눌린 비트
        ANDB   #$10                     ; C200 c410     버튼 1
        LBEQ   loc_C279                 ; C202 10270073 누르지 않았다
        JSR    unblink_door             ; C206 bdc4ef   깜박임을 끄고
        INC    <<1,U                    ; C209 6c41     열림으로 표시
        LDA    ,U                       ; C20B a6c4     그림 번호 0-21 = 열린 문
        DECA                            ; C20D 4a
        PSHS   U                        ; C20E 3440
        JSR    draw_door                ; C210 bdc444   문을 그린다
        PULS   U                        ; C213 3540
        JSR    door_open_sound          ; C215 bdc30f   여는 소리
        LDY    #obj1_ix                 ; C218 108e2c48 문 앞에 있던 적을 친다:
        JSR    door_hit_enemy           ; C21C bdc27a   obj1
        LDY    #obj13_ix                ; C21F 108e2ee8 obj13
        JSR    door_hit_enemy           ; C223 bdc27a   (같은 검사)
        LDY    #obj3_ix                 ; C226 108e2cb8 obj3
        JSR    door_hit_enemy           ; C22A bdc27a   던지는 인물의 물건도 문에 튕긴다
        BRA    loc_C279                 ; C22D 204a
door_close_check
        LDB    <<1,U                    ; C22F e641     닫혀 있으면 끝
        BEQ    loc_C279                 ; C231 2746
        STU    door_rec_ptr             ; C233 ff30fd   지금 문을 기억
        JSR    blink_door               ; C236 bdc4da   깜박인다
        LDA    <<-$0F,X                 ; C239 a611     박치기(동작 4) 중이면
        CMPA   #$04                     ; C23B 8104
        BEQ    loc_C279                 ; C23D 273a     닫지 않는다
        LDB    <pad_old                 ; C23F d63a     새로 눌린
        COMB                            ; C241 53       직전에 눌리지 않았고
        ANDB   <pad                     ; C242 d439     지금 눌린 비트
        ANDB   #$10                     ; C244 c410     버튼 1
        BEQ    loc_C279                 ; C246 2731
        JSR    unblink_door             ; C248 bdc4ef   깜박임을 끄고
        LDA    <<-$0F,X                 ; C24B a611     넘어지는 중(동작 6)이면 닫지 않는다
        CMPA   #$06                     ; C24D 8106
        BEQ    loc_C279                 ; C24F 2728
        CLR    <<-$0F,X                 ; C251 6f11     걷기 상태로
        CLR    <<1,U                    ; C253 6f41     닫힘으로 표시
        LDA    ,U                       ; C255 a6c4     문 번호
        DECA                            ; C257 4a
        ADDA   #$16                     ; C258 8b16     그림 번호 22-43 = 닫힌 문
        PSHS   U                        ; C25A 3440
        JSR    draw_door                ; C25C bdc444   문을 그린다
        LDY    #obj1_ix                 ; C25F 108e2c48 닫히는 문도 앞에 있던 적을 친다
        JSR    door_hit_enemy           ; C263 bdc27a   obj1
        LDY    #obj13_ix                ; C266 108e2ee8 obj13
        JSR    door_hit_enemy           ; C26A bdc27a   같은 검사
        LDY    #obj3_ix                 ; C26D 108e2cb8 obj3
        JSR    door_hit_enemy           ; C271 bdc27a
        PULS   U                        ; C274 3540
        JSR    door_close_sound         ; C276 bdc313   닫는 소리
loc_C279
        RTS                             ; C279 39

* ---- door_hit_enemy: 여닫는 문 앞에 적(Y)이 있으면 문으로 쳐서 600점을 준다
* 문 번호 3 이상이고 $0A, $12가 아닌 문(복도의 보통 문)만 해당한다. +$19 = 1로 하면 door_hit 루틴들이 적을 날려 보낸다.
* 적이 문턱보다 0-$10픽셀 위에 있고 X가 문의 왼쪽 - 8에서 오른쪽 사이면 맞는다.
door_hit_enemy
        LDX    #obj0_ix                 ; C27A 8e2c10   X = 주인공
        LDA    <<-$10,Y                 ; C27D a630     적이 없으면 끝
        BEQ    loc_C279                 ; C27F 27f8
        LDA    <<-$0F,X                 ; C281 a611     주인공이 동작 2이면 끝
        CMPA   #$02                     ; C283 8102
        BEQ    loc_C279                 ; C285 27f2
        LDA    <<9,Y                    ; C287 a629     이미 맞은 적이면 끝
        BNE    loc_C279                 ; C289 26ee
        LDU    <$14,X                   ; C28B ee8814   문 영역 {번호, Y, X 왼쪽, X 오른쪽}
        LDA    ,U                       ; C28E a6c4     문 번호
        ANDA   #$7F                     ; C290 847f
        CMPA   #$03                     ; C292 8103     1, 2번은 방의 출구
        BCS    loc_C30E                 ; C294 2578
        CMPA   #$0A                     ; C296 810a     $0A와
        BEQ    loc_C30E                 ; C298 2774
        CMPA   #$12                     ; C29A 8112     $12는 넓은 문
        BEQ    loc_C30E                 ; C29C 2770
        LDA    <<-$0A,Y                 ; C29E a636     적이 주인공보다
        SUBA   <<-$0A,X                 ; C2A0 a016     적과 주인공의 높이 차
        BCS    loc_C30E                 ; C2A2 256a     아래에 있거나
        CMPA   #$10                     ; C2A4 8110     $10픽셀보다 위면 빗나감
        BHI    loc_C30E                 ; C2A6 2266
        LDA    <<-$0C,Y                 ; C2A8 a634     문의 오른쪽 끝
        CMPA   <<3,U                    ; C2AA a143     문 오른쪽 끝보다 오른쪽이면 빗나감
        BHI    loc_C30E                 ; C2AC 2260
        ADDA   #$08                     ; C2AE 8b08     문의 왼쪽 끝은 8픽셀 여유
        CMPA   <<2,U                    ; C2B0 a142     문 왼쪽 끝보다 왼쪽이면 빗나감
        BCS    loc_C30E                 ; C2B2 255a
        LDA    <<-$0F,Y                 ; C2B4 a631     쓰러져 있던(상태 $0A) 적이면
        CMPA   #$0A                     ; C2B6 810a
        BNE    door_hit_mark            ; C2B8 262f     먼저 일으켜 세운다
        PSHS   U,Y,X                    ; C2BA 3470
        TFR    Y,X                      ; C2BC 1f21     X = 적
        LDU    door_rec_ptr             ; C2BE fe30fd   문의 상태
        CLRB                            ; C2C1 5f       열리면 오른쪽(0)
        LDA    <<1,U                    ; C2C2 a641
        BNE    loc_C2C8                 ; C2C4 2602
        LDB    #$02                     ; C2C6 c602     닫히면 왼쪽(2)
loc_C2C8
        STB    <<-3,X                   ; C2C8 e71d     적이 보는 방향
        LDA    <<-$0C,X                 ; C2CA a614     두 번째 스프라이트를
        STA    <$1C,X                   ; C2CC a7881c
        LDA    <<-$0A,X                 ; C2CF a616     다시 몸 위에 맞춘다
        ADDA   #$10                     ; C2D1 8b10
        STA    <$1E,X                   ; C2D3 a7881e
        LDU    #anim_teacher            ; C2D6 cedee7   obj1의 걷기 애니메이션
        CMPX   #obj1_ix                 ; C2D9 8c2c48   obj1인가
        BEQ    door_hit_anim            ; C2DC 2703
        LDU    #anim_actor3             ; C2DE cede73   obj13과 obj3은 다른 표
door_hit_anim
        JSR    anim_set                 ; C2E1 bd6679   방향에 맞는 걷기로
        JSR    set_dir_velocity         ; C2E4 bd7de9   방향에 맞는 속도
        PULS   X,Y,U                    ; C2E7 3570
door_hit_mark
        LDA    #$01                     ; C2E9 8601     문에 맞았다는 표시
        STA    <<9,Y                    ; C2EB a729
        LDU    door_rec_ptr             ; C2ED fe30fd   지금 문
        LDA    <<1,U                    ; C2F0 a641     열리는 문이면 오른쪽, 닫히는 문이면 왼쪽으로 날아간다
        STA    <$13,Y                   ; C2F2 a7a813   날아갈 방향으로 쓰인다 ($C756)
        LDA    <<7,Y                    ; C2F5 a627     걷던 가로 방향을 뒤집는다
        COMA                            ; C2F7 43       1은 2로, 2는 1로
        ANDA   #$03                     ; C2F8 8403
        STA    <<7,Y                    ; C2FA a727     마지막 가로 방향과
        STA    <<8,Y                    ; C2FC a728     지금 방향
        LDA    <<-$0C,Y                 ; C2FE a634     점수 글자는
        LDB    <<-$0A,Y                 ; C300 e636
        ADDB   #$28                     ; C302 cb28     적보다 $28픽셀 위
        TFR    D,U                      ; C304 1f03
        LDA    #$02                     ; C306 8602     점수 종류 2 = 600점
        JSR    award_points             ; C308 bd96d8   점수를 더하고 글자를 띄운다
        JMP    snd_door_hit             ; C30B 7ebd28   문에 맞는 소리
loc_C30E
        RTS                             ; C30E 39

* ---- door_open_sound: 문(U)을 여는 소리. 문 $0A, $12는 다른 소리를 쓴다
door_open_sound
        LDA    #$01                     ; C30F 8601     1 = 열기
        BRA    door_sound               ; C311 2002

* ---- door_close_sound: 문(U)을 닫는 소리
door_close_sound
        LDA    #$02                     ; C313 8602     2 = 닫기
door_sound
        LDB    ,U                       ; C315 e6c4     문 번호
        CMPB   #$0A                     ; C317 c10a     $0A(방 1)와
        BEQ    loc_C31F                 ; C319 2704
        CMPB   #$12                     ; C31B c112     $12(방 3)는 넓은 문
        BNE    loc_C329                 ; C31D 260a
loc_C31F
        CMPA   #$01                     ; C31F 8101     여는 중인가
        BEQ    loc_C326                 ; C321 2703
        JMP    snd_wide_door_close      ; C323 7ebd7d   넓은 문 닫기
loc_C326
        JMP    snd_wide_door_open       ; C326 7ebd82   넓은 문 열기
loc_C329
        CMPA   #$01                     ; C329 8101     여는 중인가
        BEQ    loc_C330                 ; C32B 2703
        JMP    snd_door_close           ; C32D 7ebd5a   보통 문 닫기
loc_C330
        JMP    snd_door_open            ; C330 7ebd23   보통 문 열기

* ---- leave_room: 문을 지나갔을 때 다음 방과 추적자의 등장 시각을 정한다
* chase_delay = 추적자와의 거리(가로 + 세로, 최소 $60). 멀리 떼어 놓을수록 다음 방에 늦게 따라온다.
* 거리를 재는 상대는 obj0 + $70 = obj2인데 다음 방에 따라오는 것은 obj1이다. obj1까지의 간격은 $38이므로 원작의 실수일 수 있다(?).
* 이 방의 첫 방문이면 남은 던질 물건 수에 따라 보너스를 준다. 끝나면 game_state = 5(다음 방 준비).
leave_room
        CLR    <enter_step              ; C333 0f86     추적자 등장 단계를 처음으로
        LDA    <$60,X                   ; C335 a68860   obj2가 있는가
        BEQ    loc_C354                 ; C338 271a
        LDA    <<-$0C,X                 ; C33A a614     가로 거리
        SUBA   <$64,X                   ; C33C a08864   obj2의 X
        BCC    loc_C342                 ; C33F 2401
        NEGA                            ; C341 40       절댓값
loc_C342
        STA    <chase_delay             ; C342 9789     가로 거리 보관
        LDA    <<-$0A,X                 ; C344 a616     세로 거리
        SUBA   <$66,X                   ; C346 a08866   obj2의 Y
        BCC    loc_C34C                 ; C349 2401
        NEGA                            ; C34B 40       절댓값
loc_C34C
        ADDA   <chase_delay             ; C34C 9b89     두 거리의 합
        BCC    leave_min_delay          ; C34E 2406
        LDA    #$FF                     ; C350 86ff     넘치면 $FF
        BRA    leave_min_delay          ; C352 2002
loc_C354
        LDA    #$80                     ; C354 8680     상대가 없으면 $80
leave_min_delay
        CMPA   #$60                     ; C356 8160     최소 $60프레임
        BHI    loc_C35C                 ; C358 2202
        LDA    #$60                     ; C35A 8660
loc_C35C
        STA    <chase_delay             ; C35C 9789     다음 방에서 추적자가 나올 때까지
        LDA    <stage                   ; C35E 9671     이 방의 방문 횟수를 찾는다
        BNE    loc_C366                 ; C360 2604
        LDA    <visits_room0            ; C362 968d     방 0
        BRA    leave_first_visit        ; C364 2018
loc_C366
        CMPA   #$04                     ; C366 8104
        BNE    loc_C36E                 ; C368 2604
        LDA    <visits_stage4           ; C36A 968e     방 4
        BRA    leave_first_visit        ; C36C 2010
loc_C36E
        CMPA   #$05                     ; C36E 8105
        BNE    loc_C376                 ; C370 2604
        LDA    <visits_room5            ; C372 968f     방 5
        BRA    leave_first_visit        ; C374 2008
loc_C376
        CMPA   #$02                     ; C376 8102
        BNE    leave_next_room          ; C378 2621
        LDA    <visits_stage2           ; C37A 9690     방 2
        BRA    leave_first_visit        ; C37C 2000
leave_first_visit
        CMPA   #$01                     ; C37E 8101     첫 방문인가
        BNE    leave_next_room          ; C380 2619
        CLR    intro_bonus_cnt          ; C382 7f28d8   다음 방에서 남은 보너스를 세게 한다
        LDA    item_stock0              ; C385 b62b0d   남은 던질 물건 세 자리의 합
        ADDA   item_stock1              ; C388 bb2b0e   두 번째 자리
        ADDA   item_stock2              ; C38B bb2b0f   세 번째 자리
        BEQ    leave_next_room          ; C38E 270b     하나도 없으면 보너스 없음
        LDU    #stock_bonus_tbl         ; C390 cef3d5   남은 수별 점수 표
        DECA                            ; C393 4a       1개부터 시작
        LDB    A,U                      ; C394 e6c6
        LDA    #$04                     ; C396 8604     작업 4 = 점수 더하기
        JSR    post_task                ; C398 bd665c   점수 요청
leave_next_room
        LDU    <<$0A,X                  ; C39B ee0a     행선지 항목에서
        LDD    <<1,U                    ; C39D ec41     다음 방 번호와 입구 번호
        STD    <stage                   ; C39F dd71
        LDA    #$05                     ; C3A1 8605     다음 방 준비 단계로
        STA    <game_state              ; C3A3 9708
        PSHS   U                        ; C3A5 3440
        LDX    #obj0_on                 ; C3A7 8e2c00
        LDA    <entry_pos               ; C3AA 9672     입구 번호
        ANDA   #$0F                     ; C3AC 840f     입구 번호 0-15
        LDU    #door_front_pos          ; C3AE ced641   입구별 좌표 표 (Y, X)
        LSLA                            ; C3B1 48
        LEAU   A,U                      ; C3B2 33c6
        LDD    ,U                       ; C3B4 ecc4     A = Y, B = X
        STB    <entry_x                 ; C3B6 d787     추적자가 나타날 X
        ADDA   #$08                     ; C3B8 8b08     문턱보다 8픽셀 위에서 내려온다
        STA    <entry_y                 ; C3BA 9788     추적자가 나타날 Y
        LDY    #entry_seg_r1            ; C3BC 108ef3de 방 1의 구간 번호 표
        LDA    <stage                   ; C3C0 9671     다음 방이 방 1인가
        CMPA   #$01                     ; C3C2 8101
        BEQ    leave_seg                ; C3C4 270c
        LDY    #entry_seg_r3            ; C3C6 108ef3e1 방 3의 구간 번호 표
        CMPA   #$03                     ; C3CA 8103     다음 방이 방 3인가
        BEQ    leave_seg                ; C3CC 2704
        CLR    <entry_zone              ; C3CE 0f8a     다른 방은 구간이 없다
        BRA    leave_done               ; C3D0 2016
leave_seg
        LDA    ,U                       ; C3D2 a6c4     입구의 높이로 구간을 정한다
        CMPA   #$98                     ; C3D4 8198     Y $98 이상: 위층
        BCS    loc_C3DC                 ; C3D6 2504
        LDA    ,Y                       ; C3D8 a6a4     위층의 구간
        BRA    leave_seg_set            ; C3DA 200a
loc_C3DC
        CMPA   #$50                     ; C3DC 8150     Y $50 이상: 가운데층
        BCS    loc_C3E4                 ; C3DE 2504
        LDA    <<1,Y                    ; C3E0 a621     가운데층의 구간
        BRA    leave_seg_set            ; C3E2 2002
loc_C3E4
        LDA    <<2,Y                    ; C3E4 a622     그 아래: 아래층
leave_seg_set
        STA    <entry_zone              ; C3E6 978a     추적자의 시작 구간
leave_done
        PULS   U                        ; C3E8 3540
        LDA    ,U                       ; C3EA a6c4     추적자가 열고 들어올 문
        STA    <entry_door_no           ; C3EC 978c
        CLR    door_phase               ; C3EE 7f30f8   문 상태를 처음으로
        RTS                             ; C3F1 39
