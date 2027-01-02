* enemy_types_4 - 시작 주소 $EA11
* 배치형 적 종류별 처리 4: 외계 생물과 마지막 보스, 엔딩 진행.

* 유형 3A (스테이지 6): 마지막 보스, 관찰: 외계인의 심장. 4부분, 난이도와 상관없이 내구력 32. 남은 내구력이 적을수록 빨리 뛴다. 끝나면 팔레트를 검정으로 페이드한다.
* 상태: 0 시작, 1 대기, 2 내구력 8 초과, 3 마지막 내구력 8, 4 폭발, 5 유형 21 연쇄, 6 멈춤, 7 페이드.
boss_3a_main
        LDU    #boss_3a_states          ; EA11 cef8a0
        JMP    [B,U]                    ; EA14 6ed5

* 종류 3A, 상태 0.
boss_3a_init
        LDU    #boss_3a_colors          ; EA16 ce7a57  공유 색 순환
        JSR    enemy_color_start        ; EA19 bdd20b
        LDA    #$FF                     ; EA1C 86ff
        STA    <auto_scroll             ; EA1E 97e5  자동 스크롤, 속도 -1, 보스를 화면으로 들여온다. 새 보병도 막는다
        LDA    <<2,X                    ; EA20 a602
        ORA    #$10                     ; EA22 8a10  b4 = 장갑: 맞을 때 다른 소리
        STA    <<2,X                    ; EA24 a702
        LDU    #boss_3a_sizes           ; EA26 cef8b0  크기 $00, $18, 내구력 32
        JSR    set_sizes_hp             ; EA29 bde3f3
        LDU    #boss_3a_anims           ; EA2C ce6758
        JSR    enemy_anim_start         ; EA2F bdd28b
        JMP    boss_3a_pulse_speed      ; EA32 7eeb6d  박동의 속도

* 유형 3A, 상태 1: x가 0-$A0 이 될 때까지 기다린다(스테이지 유형 0-2 에서는 y 0-$B0).
boss_3a_wait
        JSR    boss_3a_pulse            ; EA35 bdeb66
        LDU    #boss_3a_window          ; EA38 cef8b3  창
        JSR    in_window                ; EA3B bdd58d
        BCC    loc_EA48                 ; EA3E 2408
        LDA    <<-$10,X                 ; EA40 a610
        ORA    #$40                     ; EA42 8a40  맞을 수 있음
        STA    <<-$10,X                 ; EA44 a710
        INC    <<-$0E,X                 ; EA46 6c12
loc_EA48
        JMP    enemy_free_if_outside    ; EA48 7ecfc9

* 유형 3A, 상태 2: 내구력이 8 남을 때까지.
boss_3a_full
        LDA    <fight_lock              ; EA4B 96e3
        BNE    loc_EA55                 ; EA4D 2606
        LDA    <auto_scroll             ; EA4F 96e5  자동 스크롤이 아직 도는가?
        BNE    loc_EA55                 ; EA51 2602
        INC    <fight_lock              ; EA53 0ce3  스크롤이 끝났다(C102): 보스전이 시작된다
loc_EA55
        JSR    boss_3a_pulse            ; EA55 bdeb66
        LDA    <script_event            ; EA58 96a1
        BEQ    loc_EA61                 ; EA5A 2705  0 = 이 프레임에 박동 없음
        LDB    #$1B                     ; EA5C c61b  심장 박동 소리
        JSR    sound_request            ; EA5E bd89a3
loc_EA61
        LDA    <<-$10,X                 ; EA61 a610
        BITA   #$20                     ; EA63 8520  이 프레임에 맞음
        BEQ    loc_EA83                 ; EA65 271c
        ANDA   #$DF                     ; EA67 84df  다음 명중을 받을 준비
        ORA    #$40                     ; EA69 8a40
        STA    <<-$10,X                 ; EA6B a710
        LDB    <$1A,X                   ; EA6D e6881a
        SUBB   #$01                     ; EA70 c001  탄마다 내구력 1
        STB    <$1A,X                   ; EA72 e7881a
        CMPB   #$08                     ; EA75 c108  8 이하 남음: 다음 상태
        BLS    loc_EA9B                 ; EA77 2322
        LDB    #$04                     ; EA79 c604  장갑에 맞은 소리
        JSR    sound_request            ; EA7B bd89a3
        LDA    #$01                     ; EA7E 8601
        STA    <$16,X                   ; EA80 a78816  명중 색을 요청한다
loc_EA83
        JSR    enemy_color_step         ; EA83 bdd244  공유 색 순환을 진행한다
        LDA    <script_event            ; EA86 96a1
        BEQ    loc_EA8A                 ; EA88 2700  효과 없음: 분기가 바로 다음 명령으로 간다
loc_EA8A
        LDA    <$16,X                   ; EA8A a68816  이 프레임에 맞음
        BEQ    loc_EA98                 ; EA8D 2709
        CLR    <$16,X                   ; EA8F 6f8816
        LDU    #boss_3a_hit_colors      ; EA92 ce7a86  명중 색
        JSR    enemy_color_start        ; EA95 bdd20b
loc_EA98
        JMP    enemy_free_if_outside    ; EA98 7ecfc9
loc_EA9B
        LDU    #boss_3a_weak_colors     ; EA9B ce7a9a  마지막 국면의 색
        JSR    enemy_color_start        ; EA9E bdd20b
        INC    <<-$0E,X                 ; EAA1 6c12
        BRA    loc_EA98                 ; EAA3 20f3

* 유형 3A, 상태 3: 마지막 내구력 8. 자체 죽음 처리.
boss_3a_weak
        JSR    boss_3a_pulse            ; EAA5 bdeb66
        LDA    <script_event            ; EAA8 96a1
        BEQ    loc_EAB1                 ; EAAA 2705  0 = 이 프레임에 박동 없음
        LDB    #$1B                     ; EAAC c61b  심장 박동 소리
        JSR    sound_request            ; EAAE bd89a3
loc_EAB1
        LDA    <<-$10,X                 ; EAB1 a610
        BITA   #$20                     ; EAB3 8520  이 프레임에 맞음
        BEQ    loc_EAF8                 ; EAB5 2741
        ANDA   #$DF                     ; EAB7 84df
        STA    <<-$10,X                 ; EAB9 a710
        LDB    <$1A,X                   ; EABB e6881a
        SUBB   #$01                     ; EABE c001  탄마다 내구력 1
        STB    <$1A,X                   ; EAC0 e7881a
        BLS    loc_EAD0                 ; EAC3 230b  파괴됨
        ORA    #$40                     ; EAC5 8a40  다시 맞을 수 있음
        STA    <<-$10,X                 ; EAC7 a710
        LDB    #$04                     ; EAC9 c604  장갑에 맞은 소리
        JSR    sound_request            ; EACB bd89a3
        BRA    loc_EAF8                 ; EACE 2028
loc_EAD0
        ORA    #$04                     ; EAD0 8a04  b2 = 죽는 중
        STA    <<-$10,X                 ; EAD2 a710
        JSR    enemy_score              ; EAD4 bdd4f2  맞힌 플레이어에게 점수
        LDU    #blast_4part_anims       ; EAD7 ce652e  폭발
        JSR    enemy_anim_start         ; EADA bdd28b
        LDB    #$2E                     ; EADD c62e  폭발 소리
        JSR    sound_request            ; EADF bd89a3
        LDB    #$80                     ; EAE2 c680  소리 명령 $80: 음악을 페이드아웃한다(사운드 CPU 810B)
        JSR    sound_request            ; EAE4 bd89a3
        JSR    foes_kill_all            ; EAE7 bdaed9  보병을 죽인다
        JSR    shots_clear              ; EAEA bd85f0  플레이어 탄을 없앤다
        INC    kill_all_enemies         ; EAED 7c3b2c  다른 적을 모두 죽인다
        INC    spawning_off             ; EAF0 7c3b62  새 보병 없음
        INC    <<-$0E,X                 ; EAF3 6c12
        JMP    enemy_free_if_outside    ; EAF5 7ecfc9
loc_EAF8
        JSR    enemy_color_step         ; EAF8 bdd244  공유 색 순환을 진행한다
        LDA    <script_event            ; EAFB 96a1
        BEQ    loc_EAFF                 ; EAFD 2700  효과 없음: 분기가 바로 다음 명령으로 간다
loc_EAFF
        JMP    enemy_free_if_outside    ; EAFF 7ecfc9

* 유형 3A, 상태 4: 폭발의 첫 표식에서 배경을 바꾸고 폭발 연쇄를 시작한다.
boss_3a_explode
        JSR    enemy_anim_step          ; EB02 bdd2e8
        LDA    <script_event            ; EB05 96a1  표식에 도달했는가?
        BEQ    loc_EB1B                 ; EB07 2712
        JSR    map_replace_blocks       ; EB09 bdc72d  보스 아래의 배경 타일
        LDU    #boss_3a_chain_script    ; EB0C cef8bb  보스 둘레에 유형 21 폭발 14 개
        JSR    spawn_script_start       ; EB0F bdd480
        PSHS   X                        ; EB12 3410
        JSR    color_anim_stop_all      ; EB14 bdca63  색 애니메이션을 모두 멈춘다
        PULS   X                        ; EB17 3510
        INC    <<-$0E,X                 ; EB19 6c12
loc_EB1B
        RTS                             ; EB1B 39

* 유형 3A, 상태 5: 스크립트가 끝날 때까지 폭발 연쇄.
boss_3a_chain
        JSR    enemy_anim_step          ; EB1C bdd2e8
        LDA    <script_event            ; EB1F 96a1
        BEQ    loc_EB29                 ; EB21 2706  보스 자신의 폭발의 표식
        LDU    #boss_3a_blank_list      ; EB23 cef8f4  4부분 모두 빈 그림
        JSR    enemy_anim_start         ; EB26 bdd28b
loc_EB29
        JSR    spawn_script_step        ; EB29 bdd48c
        LDA    <script_event            ; EB2C 96a1
        BPL    loc_EB37                 ; EB2E 2a07  양수: 스크립트가 끝나지 않음
        LDA    #$80                     ; EB30 8680  128 프레임 쉼
        STA    <$15,X                   ; EB32 a78815
        INC    <<-$0E,X                 ; EB35 6c12
loc_EB37
        RTS                             ; EB37 39

* 유형 3A, 상태 6: 멈춤.
boss_3a_pause
        DEC    <$15,X                   ; EB38 6a8815
        BNE    loc_EB4A                 ; EB3B 260d
        INC    <<-$0E,X                 ; EB3D 6c12
        LDB    #$4C                     ; EB3F c64c  소리 번호 $4C
        JSR    sound_request            ; EB41 bd89a3
        LDU    #PALETTE                 ; EB44 ce0c00  페이드는 색 0에서 시작한다
        STU    fade_ptr                 ; EB47 ff3fe2
loc_EB4A
        RTS                             ; EB4A 39

* 유형 3A, 상태 7: 검정으로 페이드한 뒤 스테이지를 끝내고 엔딩을 시작한다.
boss_3a_fade
        STA    <saved_a                 ; EB4B 97e7
        LDA    #$0B                     ; EB4D 860b  페이드 루틴의 뱅크
        STA    IO_BANKSWITCH            ; EB4F b77000
        LDA    <saved_a                 ; EB52 96e7
        JSR    fade_step                ; EB54 bd6fe1  프레임당 색 8개, 각 성분 - 1
        LDA    <script_event            ; EB57 96a1
        BEQ    loc_EB65                 ; EB59 270a  0 = 아직 모든 색이 검정은 아니다
        LDA    #$01                     ; EB5B 8601
        STA    ending_step              ; EB5D b73fe0  엔딩 단계 1 (표 F344)
        INC    <stage_clear             ; EB60 0cd9  스테이지 끝
        JMP    enemy_free               ; EB62 7ecfd5  기록을 비운다
loc_EB65
        RTS                             ; EB65 39

* 유형 3A: 애니메이션을 진행하고, 이벤트마다 박동의 속도를 설정한다. 출력: $10A1 = 이벤트.
boss_3a_pulse
        JSR    enemy_anim_step          ; EB66 bdd2e8
        LDA    <script_event            ; EB69 96a1
        BEQ    loc_EB89                 ; EB6B 271c  0 = 이벤트 없음

* 네 부분 모두 현재 그림의 프레임 수를 내구력에 따라 넣는다.
boss_3a_pulse_speed
        STA    <saved_a                 ; EB6D 97e7
        LDA    #$0B                     ; EB6F 860b
        STA    IO_BANKSWITCH            ; EB71 b77000
        LDA    <saved_a                 ; EB74 96e7
        LDU    #boss_3a_pulse_frames    ; EB76 ce7402  박동 표: 내구력 0에서 2프레임, 32 에서 42 프레임까지
        LDB    <$1A,X                   ; EB79 e6881a  내구력
        LDA    B,U                      ; EB7C a6c5
        STA    <<-4,X                   ; EB7E a71c  부분 1의 타이머
        STA    <$14,X                   ; EB80 a78814  부분 2, 3, 4
        STA    <$2C,X                   ; EB83 a7882c
        STA    <$44,X                   ; EB86 a78844
loc_EB89
        RTS                             ; EB89 39

* 유형 2F (스테이지 6): 관찰: 천장이나 바닥의 송곳니 난 입. 96-196 프레임마다 유도 물체 유형 40 을 내보낸다. 내구력 4.
hatch_2f_main
        JSR    enemy_damage             ; EB8A bdd08b
        LDU    #hatch_2f_states         ; EB8D cef900
        JMP    [B,U]                    ; EB90 6ed5

* 유형 2F, 상태 0. 애니메이션은 고정 ROM에 있다.
hatch_2f_init
        LDU    #hatch_2f_anim_list      ; EB92 cef916
        JSR    enemy_anim_start         ; EB95 bdd28b
        LDU    #hatch_2f_sizes          ; EB98 cef906  크기 $00, $0D, 내구력 4
        JSR    set_sizes_hp             ; EB9B bde3f3
        BSR    hatch_2f_restart         ; EB9E 8d13
        LDA    #$01                     ; EBA0 8601  1프레임 뒤에 처음 내보낸다
        STA    <$1D,X                   ; EBA2 a7881d
        RTS                             ; EBA5 39

* 유형 2F, 상태 1: x가 $10-$D8이 될 때까지 기다린다.
hatch_2f_wait
        LDU    #hatch_2f_window         ; EBA6 cef909
        JMP    wait_window_then_hittable ; EBA9 7eebf3

* 유형 2F, 상태 2: 생성 스크립트를 진행한다.
hatch_2f_run
        JSR    spawn_script_step        ; EBAC bdd48c
        LDA    <script_event            ; EBAF 96a1
        BEQ    loc_EBC6                 ; EBB1 2713  0 = 아무것도 만들지 않았다

* 무작위 지연으로 스크립트를 다시 시작한다. 애니메이션을 진행하고 처리기를 끝낸다.
hatch_2f_restart
        LDU    #hatch_2f_script         ; EBB3 cef911  유형 $40, 오프셋 8, 8
        JSR    spawn_script_start       ; EBB6 bdd480
        LDU    #hatch_2f_delays         ; EBB9 cef90d  $60, $B2, $80 또는 $C4프레임
        JSR    random                   ; EBBC bdd423
        ANDA   #$03                     ; EBBF 8403
        LDB    A,U                      ; EBC1 e6c6
        STB    <$1D,X                   ; EBC3 e7881d  스크립트의 지연을 대신한다
loc_EBC6
        JSR    enemy_anim_step          ; EBC6 bdd2e8
        JMP    enemy_free_if_outside    ; EBC9 7ecfc9

* 유형 36 (스테이지 6): 관찰: 바닥에 있는 골 진 알. 열리고 닫히며 유형 38 을 내보낸다. 내구력 16 + 2 * 난이도.
egg_36_main
        JSR    enemy_damage             ; EBCC bdd08b
        LDU    #egg_36_states           ; EBCF cef92a
        JMP    [B,U]                    ; EBD2 6ed5

* 유형 36, 상태 0. 유형 37 은 자체 그림을 가지고 EBD7 로 들어온다.
egg_36_init
        LDU    #egg_36_anims            ; EBD4 ce6ddc
egg_init_common
        JSR    enemy_anim_start         ; EBD7 bdd28b
        LDA    <<2,X                    ; EBDA a602
        ORA    #$10                     ; EBDC 8a10  b4 = 장갑: 맞을 때 다른 소리
        STA    <<2,X                    ; EBDE a702
        JSR    random                   ; EBE0 bdd423
        ANDA   #$1F                     ; EBE3 841f  열리기 전까지 난수 1-32 프레임
        ADDA   #$01                     ; EBE5 8b01
        STA    <$15,X                   ; EBE7 a78815
        LDU    #egg_sizes               ; EBEA cef934  크기 $00, $0C, 내구력 16 + 2 * 난이도
        JMP    set_sizes_scaled_hp_2    ; EBED 7eedaa

* 유형 36 과 37, 상태 1: x가 0-$D8 이 될 때까지 기다린다.
egg_wait
        LDU    #egg_window              ; EBF0 cef937

* 입력: U = 범위. 그 안이면 맞을 수 있게 되고 다음 상태로. 유형 2F 도 쓴다.
wait_window_then_hittable
        JSR    in_window                ; EBF3 bdd58d
        BCC    loc_EC00                 ; EBF6 2408  범위 밖
        LDA    <<-$10,X                 ; EBF8 a610
        ORA    #$40                     ; EBFA 8a40  맞을 수 있음
        STA    <<-$10,X                 ; EBFC a710
        INC    <<-$0E,X                 ; EBFE 6c12
loc_EC00
        JMP    enemy_free_if_outside    ; EC00 7ecfc9

* 유형 36 과 37, 상태 2: 무작위 지연.
egg_delay
        DEC    <$15,X                   ; EC03 6a8815
        BNE    loc_EC0A                 ; EC06 2602  지연이 끝나지 않음
        INC    <<-$0E,X                 ; EC08 6c12
loc_EC0A
        JMP    enemy_free_if_outside    ; EC0A 7ecfc9

* 유형 36, 상태 3: 여는 그림을 한 번 돌린다.
egg_36_open
        LDU    #egg_36_script           ; EC0D cef94f  유형 $38을 만든다

* 입력: U = 생성 스크립트. 유형 36 과 37 의 공통 부분.
egg_open_common
        STU    burst_shot_ptr           ; EC10 ff3b53  EC58 에서 다시 시작할 때 쓰려고 보관한다
        JSR    enemy_anim_step          ; EC13 bdd2e8
        LDA    <script_event            ; EC16 96a1
        BEQ    loc_EC1E                 ; EC18 2704
        INC    <<-$0E,X                 ; EC1A 6c12  그림이 끝났다
        BRA    egg_restart              ; EC1C 201d
loc_EC1E
        JMP    enemy_free_if_outside    ; EC1E 7ecfc9

* 유형 36, 상태 4: 맥동. 그림이 끝나면 생물을 내보낸다.
egg_36_run
        LDU    #egg_36_script           ; EC21 cef94f

* 입력: U = 생성 스크립트. 유형 36 과 37 의 공통 부분.
egg_run_common
        STU    burst_shot_ptr           ; EC24 ff3b53
        LDU    #egg_window              ; EC27 cef937
        JSR    in_window                ; EC2A bdd58d
        BCC    loc_EC6D                 ; EC2D 243e  x 0-$D8 밖: 변화 없음
        JSR    enemy_anim_step          ; EC2F bdd2e8
        LDA    <script_event            ; EC32 96a1
        BEQ    loc_EC6D                 ; EC34 2737  이벤트 없음
        BPL    loc_EC61                 ; EC36 2a29  표식: 다음 그림의 속도를 바꾼다
        JSR    spawn_script_step        ; EC38 bdd48c  끝: 생물을 만든다

* 닫힌 그림의 시간을 고르고 생성 스크립트를 다시 시작한다.
egg_restart
        LDU    #egg_36_closed_times     ; EC3B cef93b  유형 36의 시간
        LDA    <<-$0F,X                 ; EC3E a611
        CMPA   #$36                     ; EC40 8136
        BEQ    loc_EC47                 ; EC42 2703
        LDU    #egg_37_closed_times     ; EC44 cef943  유형 37의 시간
loc_EC47
        LDA    <players_active          ; EC47 9615
        ANDA   #$03                     ; EC49 8403
        BNE    loc_EC4F                 ; EC4B 2602  게임 중인 플레이어가 하나라도 있는가?
        LEAU   <<4,U                    ; EC4D 3344  실행되지 않음: 게임 중인 플레이어가 없을 때만인데, 스테이지 6의 이 부분을 보여 주는 데모가 없다. 표의 뒤쪽 절반, 값은 같다
loc_EC4F
        JSR    random                   ; EC4F bdd423
        ANDA   #$03                     ; EC52 8403  난수 0-3
        LDB    A,U                      ; EC54 e6c6
        STB    <<-4,X                   ; EC56 e71c  현재 그림의 프레임
        LDU    burst_shot_ptr           ; EC58 fe3b53
        JSR    spawn_script_start       ; EC5B bdd480  1프레임 지연, 다음 끝 이벤트에서 쓴다
        JMP    enemy_free_if_outside    ; EC5E 7ecfc9
loc_EC61
        LDU    #egg_pulse_times         ; EC61 cef94b  $04, $08, $0A 또는 $02프레임
        JSR    random                   ; EC64 bdd423
        ANDA   #$03                     ; EC67 8403
        LDB    A,U                      ; EC69 e6c6
        STB    <<-4,X                   ; EC6B e71c  현재 그림의 프레임
loc_EC6D
        JMP    enemy_free_if_outside    ; EC6D 7ecfc9

* 유형 37 (스테이지 6): 천장의 알, 유형 36 과 같고 유형 39 를 내보낸다. 내구력 16 + 2 * 난이도.
egg_37_main
        JSR    enemy_damage             ; EC70 bdd08b
        LDU    #egg_37_states           ; EC73 cef959
        JMP    [B,U]                    ; EC76 6ed5

* 종류 37, 상태 0.
egg_37_init
        LDU    #egg_37_anims            ; EC78 ce6e12
        JMP    egg_init_common          ; EC7B 7eebd7

* 종류 37, 상태 3.
egg_37_open
        LDU    #egg_37_script           ; EC7E cef954  유형 $39을 만든다
        JMP    egg_open_common          ; EC81 7eec10

* 종류 37, 상태 4.
egg_37_run
        LDU    #egg_37_script           ; EC84 cef954
        JMP    egg_run_common           ; EC87 7eec24

* 유형 38 (스테이지 6): 바닥의 알에서 나오는 생물, 따로 놓이기도 한다. 관찰: 분홍색, 긴 다리와 꼬리. 튀어 올랐다가 떨어지고, 왼쪽으로 달리다가 가까운 플레이어에게 뛰어든다. 내구력 2.
creature_38_main
        JSR    enemy_damage             ; EC8A bdd08b
        LDU    #creature_38_states      ; EC8D cef963
        JMP    [B,U]                    ; EC90 6ed5

* 종류 38, 상태 0.
creature_38_init
        LDU    #creature_38_run_anims   ; EC92 ce6e24

* 입력: U = 애니메이션 목록. 유형 38 과 39 의 시작(39 는 그다음 F986 에서 y 값을 뒤집는다).
creature_init_common
        JSR    enemy_anim_start         ; EC95 bdd28b
        LDA    <<-$10,X                 ; EC98 a610
        ORA    #$40                     ; EC9A 8a40  맞을 수 있고 해를 준다
        STA    <<-$10,X                 ; EC9C a710
        LDU    #creature_init_data      ; EC9E cef96d  크기 $0E, $0A, 내구력 2
        JSR    set_sizes_hp             ; ECA1 bde3f3
        LDD    ,U++                     ; ECA4 ecc1
        STD    <<-2,X                   ; ECA6 ed1e  x 속도 $C0/256: 왼쪽으로
        LDD    ,U++                     ; ECA8 ecc1
        STD    ,X                       ; ECAA ed84  y 속도 -3 픽셀
        LDD    ,U++                     ; ECAC ecc1
        STD    <$12,X                   ; ECAE ed8812  y 가속도 $20/256
        LDA    <<2,X                    ; ECB1 a602
        ORA    #$10                     ; ECB3 8a10  b4 = 장갑: 맞을 때 다른 소리
        STA    <<2,X                    ; ECB5 a702
        LDB    #$0C                     ; ECB7 c60c  방향 12 = 왼쪽
        STB    <<-3,X                   ; ECB9 e71d
        LDA    #$48                     ; ECBB 8648  뛰어드는 x 거리: 72 픽셀
        STA    <$15,X                   ; ECBD a78815
        RTS                             ; ECC0 39

* 유형 38, 상태 1: 날아오르고 떨어진다. 지면에 닿으면 달리기 시작한다.
creature_38_fall
        LDA    ,X                       ; ECC1 a684
        BMI    creature_fly             ; ECC3 2b20  아직 올라가는 중: 지면 검사 없음
        LDA    <<-$0C,X                 ; ECC5 a614
        LDB    <<-$0A,X                 ; ECC7 e616
        ADDA   #$10                     ; ECC9 8b10  발밑의 점
        ADDB   #$20                     ; ECCB cb20

* 입력: A, B = 검사할 점. 유형 38 과 39 의 공통 부분: 공중이면 계속 날고, 지면이면 달린다.
creature_land_test
        JSR    map_type_at              ; ECCD bdc5a5
        TSTA                            ; ECD0 4d  배경 코드 0 = 공기
        BEQ    creature_fly             ; ECD1 2712
        CMPA   #$03                     ; ECD3 8103  코드 3도 공기로 친다
        BEQ    creature_fly             ; ECD5 270e
        INC    <<-$0E,X                 ; ECD7 6c12
        LDD    #$0180                   ; ECD9 cc0180  왼쪽으로 프레임당 1.5 픽셀
        STD    <<-2,X                   ; ECDC ed1e
        CLR    ,X                       ; ECDE 6f84  y 속도 0
        CLR    <<1,X                    ; ECE0 6f01
        JMP    creature_move            ; ECE2 7eed2d

* 애니메이션하고, y로 가속하고, 움직인다.
creature_fly
        JSR    enemy_anim_step          ; ECE5 bdd2e8
        JSR    enemy_accel_y_move       ; ECE8 bdd388
        JMP    enemy_free_if_outside    ; ECEB 7ecfc9

* 유형 38, 상태 2: 달린다. 플레이어가 앞(왼쪽) 72 픽셀 이내면 뛰어든다.
creature_38_run
        JSR    target_nearest_player    ; ECEE bdd3ba
        LDA    <<-$0C,Y                 ; ECF1 a634  플레이어 x - 자기 x
        SUBA   <<-$0C,X                 ; ECF3 a014
        BCS    creature_move            ; ECF5 2536  플레이어가 뒤(오른쪽)에 있다
        CMPA   <$15,X                   ; ECF7 a18815
        BHI    creature_move            ; ECFA 2231  너무 멂
        JSR    aim_at_target            ; ECFC bdd417  플레이어로 향하는 방향
        LDB    <$18,X                   ; ECFF e68818
        CMPB   #$0C                     ; ED02 c10c  12 미만: 플레이어가 더 아래나 오른쪽에 있다
        BCS    creature_move            ; ED04 2527
        BNE    loc_ED09                 ; ED06 2601  정확히 왼쪽이면 ...
        INCB                            ; ED08 5c  ... 한 단계 위로 바꾼다
loc_ED09
        STB    <<-3,X                   ; ED09 e71d  뛰어드는 방향 13-15
        LDU    #creature_38_leap_anims  ; ED0B ce6e3e

* 입력: U = 애니메이션 목록, -3 = 방향. 프레임당 2.5 픽셀로 뛰어들고 다음 상태로.
creature_leap
        JSR    enemy_anim_start         ; ED0E bdd28b
        LDB    <<-3,X                   ; ED11 e61d
        LSLB                            ; ED13 58  방향당 4바이트
        LSLB                            ; ED14 58
        STA    <saved_a                 ; ED15 97e7
        LDA    #$0B                     ; ED17 860b
        STA    IO_BANKSWITCH            ; ED19 b77000
        LDA    <saved_a                 ; ED1C 96e7
        LDU    #speeds_2_5px            ; ED1E ce7e55
        LEAU   B,U                      ; ED21 33c5
        LDD    ,U                       ; ED23 ecc4
        STD    <<-2,X                   ; ED25 ed1e  x 속도
        LDD    <<2,U                    ; ED27 ec42
        STD    ,X                       ; ED29 ed84  y 속도
        INC    <<-$0E,X                 ; ED2B 6c12

* 애니메이션하고, 움직이고, 화면 밖이면 기록을 비운다.
creature_move
        JSR    enemy_anim_step          ; ED2D bdd2e8
        JSR    enemy_move               ; ED30 bdd38f
        JMP    enemy_free_if_outside    ; ED33 7ecfc9

* 유형 38, 상태 3: 위쪽에서 지면을 만날 때까지 뛴다.
creature_38_leap
        LDA    <<-$0C,X                 ; ED36 a614
        ADDA   #$10                     ; ED38 8b10
        LDB    <<-$0A,X                 ; ED3A e616  위쪽 가장자리의 점
        JSR    map_type_at              ; ED3C bdc5a5
        CMPA   #$03                     ; ED3F 8103  코드 3은 허공으로 침
        BEQ    creature_leap_on         ; ED41 2703
        TSTA                            ; ED43 4d
        BNE    loc_ED4F                 ; ED44 2609  지면을 만났다
creature_leap_on
        JSR    enemy_anim_step          ; ED46 bdd2e8  계속 난다
        JSR    enemy_move               ; ED49 bdd38f
        JMP    enemy_free_if_outside    ; ED4C 7ecfc9
loc_ED4F
        LDU    #creature_38_ceiling_anims ; ED4F ce6e4c  뒤집힌 그림: 이제 천장에 매달린다

* 입력: U = 애니메이션 목록. 만난 면을 따라 계속 달린다.
creature_land
        JSR    enemy_anim_start         ; ED52 bdd28b
        INC    <<-$0E,X                 ; ED55 6c12
        LDD    #$0180                   ; ED57 cc0180  왼쪽으로 프레임당 1.5 픽셀
        STD    <<-2,X                   ; ED5A ed1e
        CLR    ,X                       ; ED5C 6f84  y 속도 0
        CLR    <<1,X                    ; ED5E 6f01
        BRA    creature_leap_on         ; ED60 20e4

* 유형 38, 상태 4: 다시 뛰어들지 않고 계속 달린다.
creature_38_run_on
        JMP    creature_move            ; ED62 7eed2d

* 유형 39: 천장의 알에서 나오는 생물. 상태 처리기는 F980-F9E8 에 있다.
creature_39_main
        JSR    enemy_damage             ; ED65 bdd08b
        LDU    #creature_39_states      ; ED68 cef976
        JMP    [B,U]                    ; ED6B 6ed5

* 유형 34 (스테이지 6): 관찰: 뿔 달린 거대한 외계인 머리. 소굴 입구의 4부분짜리 보스, 유형 35 무리를 내보낸다. 내구력 40 + 2 * 난이도. 죽은 뒤에도 스테이지는 계속된다.
* 필드: +$15 멈춤, +$2D 보여 준 그림의 수.
boss_34_main
        LDA    <<-$10,X                 ; ED6D a610
        BITA   #$04                     ; ED6F 8504  b2 = 죽는 중
        BEQ    loc_ED78                 ; ED71 2705
        LDA    #$01                     ; ED73 8601
        STA    type34_dying             ; ED75 b73b5f  유형 35 도 모두 죽는다(D0A2)
loc_ED78
        LDA    <<-$10,X                 ; ED78 a610
        ANDA   #$20                     ; ED7A 8420  이 프레임에 맞음
        BEQ    loc_ED8A                 ; ED7C 270c
        PSHS   B                        ; ED7E 3404
        LDU    #boss_34_hit_cycle_list  ; ED80 ce7b06  명중 색 애니메이션
        LDB    #$01                     ; ED83 c601
        JSR    color_anim_start         ; ED85 bdc9ac
        PULS   B                        ; ED88 3504
loc_ED8A
        JSR    enemy_damage_split       ; ED8A bdd06d  죽을 때 D15D 가 유형 3B 와 3C 를 만든다
        LDU    #boss_34_states          ; ED8D cef9eb
        JMP    [B,U]                    ; ED90 6ed5

* 종류 34, 상태 0.
boss_34_init
        LDU    #boss_34_anims           ; ED92 ce678c
        JSR    enemy_anim_start         ; ED95 bdd28b
        LDU    #boss_34_cycle_list      ; ED98 ce7b04  보통 때의 색 애니메이션
        LDB    #$01                     ; ED9B c601
        JSR    color_anim_start         ; ED9D bdc9ac
        CLR    <$15,X                   ; EDA0 6f8815  멈춤 없음
        LDA    #$FF                     ; EDA3 86ff
        STA    <auto_scroll             ; EDA5 97e5  자동 스크롤, 속도 -1, 보스를 화면으로 들여온다. 새 보병도 막는다
        LDU    #boss_34_sizes           ; EDA7 cef9f7  크기 $20, $18, 내구력 40

* set_sizes_scaled_hp 로 점프, 유형 36 과 37 도 쓴다.
set_sizes_scaled_hp_2
        JMP    set_sizes_scaled_hp      ; EDAA 7ee0be

* 유형 34, 상태 1: x가 0-$D8 이면 피격 가능. 전투는 x = $30 에서 시작한다.
boss_34_wait
        LDU    #boss_34_window          ; EDAD cef9fa
        JSR    in_window                ; EDB0 bdd58d
        BCC    loc_EDCA                 ; EDB3 2415  범위 밖
        LDA    <<-$10,X                 ; EDB5 a610
        ORA    #$40                     ; EDB7 8a40  맞을 수 있고 해를 준다
        STA    <<-$10,X                 ; EDB9 a710
        LDA    <<-$0C,X                 ; EDBB a614
        CMPA   #$30                     ; EDBD 8130  충분히 들어왔는가?
        BCS    loc_EDCA                 ; EDBF 2509
        INC    <fight_lock              ; EDC1 0ce3  보스전이 시작된다
        CLR    <auto_scroll             ; EDC3 0fe5  자동 스크롤을 멈춘다
        CLR    <$2D,X                   ; EDC5 6f882d
        INC    <<-$0E,X                 ; EDC8 6c12
loc_EDCA
        JMP    enemy_free_if_outside    ; EDCA 7ecfc9

* 유형 34, 상태 2: 멈춤, 그다음 길이가 무작위인 그림 4장.
boss_34_idle
        LDA    <$15,X                   ; EDCD a68815
        BEQ    loc_EDD7                 ; EDD0 2705  0 = 멈춤 없음
        DEC    <$15,X                   ; EDD2 6a8815
        BNE    loc_EE04                 ; EDD5 262d  쉼이 이어짐
loc_EDD7
        JSR    enemy_anim_step          ; EDD7 bdd2e8
        LDA    <script_event            ; EDDA 96a1
        BEQ    loc_EE04                 ; EDDC 2726  그림이 끝나지 않음
        INC    <$2D,X                   ; EDDE 6c882d
        LDA    <$2D,X                   ; EDE1 a6882d
        CMPA   #$04                     ; EDE4 8104  넷째 그림: 열림
        BNE    loc_EDEA                 ; EDE6 2602
        INC    <<-$0E,X                 ; EDE8 6c12
loc_EDEA
        LDU    #boss_34_picture_times   ; EDEA cef9fe
        JSR    random                   ; EDED bdd423
        ANDA   #$03                     ; EDF0 8403  $14, $1E, $10 또는 $24프레임
        LDB    A,U                      ; EDF2 e6c6
        STB    <<-4,X                   ; EDF4 e71c  4부분 모두 같은 시간
        STB    <$14,X                   ; EDF6 e78814
        STB    <$2C,X                   ; EDF9 e7882c
        STB    <$44,X                   ; EDFC e78844
        LDB    #$1A                     ; EDFF c61a  소리 번호 $1A
        JSR    sound_request            ; EE01 bd89a3
loc_EE04
        JMP    enemy_free_if_outside    ; EE04 7ecfc9

* 유형 34, 상태 3: 다음 이벤트에서 유형 35 무리를 시작한다.
boss_34_open
        JSR    enemy_anim_step          ; EE07 bdd2e8
        LDA    <script_event            ; EE0A 96a1
        BEQ    loc_EE21                 ; EE0C 2713
        INC    <<-$0E,X                 ; EE0E 6c12
        LDU    #boss_34_group_easy      ; EE10 cefa0a  긴 간격으로 물체 6개
        LDA    weapon_bits              ; EE13 b63b61  0이 아니면 번호가 1보다 큰 무기를 가진 플레이어가 있거나 ...
        ORA    two_players              ; EE16 ba3b60  ... 두 플레이어가 게임 중이다
        BEQ    loc_EE1E                 ; EE19 2703
        LDU    #boss_34_group_hard      ; EE1B cefa23  짧은 간격으로 물체 8개
loc_EE1E
        JSR    spawn_script_start       ; EE1E bdd480
loc_EE21
        JMP    enemy_free_if_outside    ; EE21 7ecfc9

* 유형 34, 상태 4: 무리를 내보낸다.
boss_34_release
        JSR    spawn_script_step        ; EE24 bdd48c
        LDA    <script_event            ; EE27 96a1
        BPL    loc_EE2D                 ; EE29 2a02  양수: 목록이 끝나지 않음
        INC    <<-$0E,X                 ; EE2B 6c12
loc_EE2D
        JMP    enemy_free_if_outside    ; EE2D 7ecfc9

* 유형 34, 상태 5: 다음 이벤트에서 난이도에 따른 멈춤과 함께 상태 2로 돌아간다.
boss_34_close
        JSR    enemy_anim_step          ; EE30 bdd2e8
        LDA    <script_event            ; EE33 96a1
        BEQ    loc_EE54                 ; EE35 271d
        LDA    #$02                     ; EE37 8602
        STA    <<-$0E,X                 ; EE39 a712
        LDU    #boss_34_pauses_easy     ; EE3B cefa02  $80에서 $10프레임
        LDA    weapon_bits              ; EE3E b63b61  EE13 과 같은 검사
        ORA    two_players              ; EE41 ba3b60
        BEQ    loc_EE49                 ; EE44 2703
        LDU    #boss_34_pauses_hard     ; EE46 cefa06  $30에서 8프레임
loc_EE49
        LDB    dip_difficulty           ; EE49 f63fc3  DIP 스위치의 난이도 0-3
        LDA    B,U                      ; EE4C a6c5
        STA    <$15,X                   ; EE4E a78815
        CLR    <$2D,X                   ; EE51 6f882d  아직 보여 준 그림 없음
loc_EE54
        JMP    enemy_free_if_outside    ; EE54 7ecfc9

* 유형 35 (스테이지 6): 관찰: 웅크린 분홍색 애벌레. 무작위로 돌며 날아다니고 플레이어를 따라간다. 내구력 2. 유형 34 나 스테이지 목록에서 나온다(목록의 것은 모두 유형 34 보다 앞에 온다).
* 필드: -3 방향(짝수만), +$15 다음 회전까지의 프레임.
flyer_35_main
        JSR    enemy_damage             ; EE57 bdd08b
        LDU    #flyer_35_states         ; EE5A cefa44
        JMP    [B,U]                    ; EE5D 6ed5

* 유형 35, 상태 0. 상태 1로 이어진다.
flyer_35_init
        LDA    <<-$10,X                 ; EE5F a610
        ORA    #$40                     ; EE61 8a40
        STA    <<-$10,X                 ; EE63 a710
        LDU    #flyer_35_sizes          ; EE65 cefa4a  크기 $0D, $0C, 내구력 2
        LDD    ,U++                     ; EE68 ecc1
        STA    <<$0D,X                  ; EE6A a70d
        STB    <<$0F,X                  ; EE6C e70f
        LDA    ,U++                     ; EE6E a6c1  U를 다시 쓰지 않으므로 한 단계 더 가도 해가 없다
        STA    <$1A,X                   ; EE70 a7881a
        INC    <<-$0E,X                 ; EE73 6c12

* 유형 35, 상태 1: 무작위 시작 방향 8, 10, 12 또는 14 (아래에서 왼쪽을 거쳐 왼쪽 위까지).
flyer_35_start
        JSR    flyer_35_set_hittable    ; EE75 bdef25
        JSR    random                   ; EE78 bdd423
        ANDA   #$06                     ; EE7B 8406  난수 0, 2, 4 또는 6
        ADDA   #$08                     ; EE7D 8b08
        STA    <<-3,X                   ; EE7F a71d
        INC    <<-$0E,X                 ; EE81 6c12
        LDB    <<-3,X                   ; EE83 e61d
        BSR    flyer_35_set_speed       ; EE85 8d33
        JSR    random                   ; EE87 bdd423
        ANDA   #$1F                     ; EE8A 841f  첫 회전까지 $20-$3F 프레임
        ADDA   #$20                     ; EE8C 8b20
        STA    <$15,X                   ; EE8E a78815
        RTS                             ; EE91 39

* 유형 35, 상태 2: 지연이 끝날 때마다 가장 가까운 플레이어 쪽으로 두 단계 돈다.
flyer_35_fly
        JSR    flyer_35_set_hittable    ; EE92 bdef25
        DEC    <$15,X                   ; EE95 6a8815  지연이 끝나지 않음
        BNE    loc_EF0C                 ; EE98 2672
        JSR    target_nearest_player    ; EE9A bdd3ba
        JSR    aim_at_target            ; EE9D bdd417  플레이어로 향하는 방향
        LDA    <$18,X                   ; EEA0 a68818
        ANDA   #$0E                     ; EEA3 840e  짝수 방향만
        STA    <$18,X                   ; EEA5 a78818
        JSR    turn_amount              ; EEA8 bdd39b  부호 있는 회전을 $10DA 에
        BEQ    flyer_35_new_delay       ; EEAB 2748  이미 방향이 맞음: 속도를 유지한다
        LDB    #$02                     ; EEAD c602
        TST    <turn_step               ; EEAF 0dda
        BPL    loc_EEB4                 ; EEB1 2a01  회전의 부호
        NEGB                            ; EEB3 50
loc_EEB4
        ADDB   <<-3,X                   ; EEB4 eb1d
        ANDB   #$0E                     ; EEB6 c40e  모듈로 16
        STB    <<-3,X                   ; EEB8 e71d

* 입력: B = 방향(-3). 속도와 그림을 설정한다. 플레이어를 향하면 더 빠르다.
flyer_35_set_speed
        STA    <saved_a                 ; EEBA 97e7
        LDA    #$0B                     ; EEBC 860b  속도 표의 뱅크
        STA    IO_BANKSWITCH            ; EEBE b77000
        LDA    <saved_a                 ; EEC1 96e7
        LDU    #speeds_3_5px            ; EEC3 ce7e95  3.5 픽셀(아래에서 반으로 줄인다)
        LDA    <<-3,X                   ; EEC6 a61d
        CMPA   <$18,X                   ; EEC8 a18818  플레이어를 향하는가?
        BEQ    loc_EED8                 ; EECB 270b
        LDU    #flyer_35_speed_ptrs     ; EECD cefa59  아니오: 표 포인터 4개 가운데 하나를 무작위로
        JSR    random                   ; EED0 bdd423  난수 0-3
        ANDA   #$03                     ; EED3 8403
        LSLA                            ; EED5 48
        LDU    A,U                      ; EED6 eec6
loc_EED8
        LSLB                            ; EED8 58  방향당 4바이트
        LSLB                            ; EED9 58
        LEAU   B,U                      ; EEDA 33c5
        LDD    ,U                       ; EEDC ecc4
        ASRA                            ; EEDE 47  x 속도의 절반
        RORB                            ; EEDF 56
        STD    <<-2,X                   ; EEE0 ed1e
        LDD    <<2,U                    ; EEE2 ec42
        ASRA                            ; EEE4 47  y 속도의 절반
        RORB                            ; EEE5 56
        STD    ,X                       ; EEE6 ed84
        LDU    #flyer_35_anims          ; EEE8 ce6e88  방향별 그림
        LDB    <<-3,X                   ; EEEB e61d
        ANDB   #$0E                     ; EEED c40e
        LSLB                            ; EEEF 58
        LEAU   B,U                      ; EEF0 33c5
        JSR    enemy_anim_start         ; EEF2 bdd28b
flyer_35_new_delay
        LDU    #flyer_35_turns_easy     ; EEF5 cefa51  난이도 0과 1에서 $10-$1E 프레임
        LDA    dip_difficulty           ; EEF8 b63fc3
        CMPA   #$01                     ; EEFB 8101
        BLS    loc_EF02                 ; EEFD 2303
        LDU    #flyer_35_turns_hard     ; EEFF cefa55  2와 3에서 $0B-$14 프레임
loc_EF02
        JSR    random                   ; EF02 bdd423
        ANDA   #$03                     ; EF05 8403  난수 0-3
        LDB    A,U                      ; EF07 e6c6
        STB    <$15,X                   ; EF09 e78815  다음 회전까지의 프레임
loc_EF0C
        JSR    enemy_anim_step          ; EF0C bdd2e8
        LDA    <script_event            ; EF0F 96a1
        BEQ    loc_EF1F                 ; EF11 270c  이벤트 없음
        LDU    #flyer_35_picture_times  ; EF13 cefa4d  $03, $06, $02 또는 $0A프레임
        JSR    random                   ; EF16 bdd423
        ANDA   #$03                     ; EF19 8403
        LDB    A,U                      ; EF1B e6c6
        STB    <<-4,X                   ; EF1D e71c  현재 그림의 길이
loc_EF1F
        JSR    enemy_move               ; EF1F bdd38f
        JMP    enemy_free_if_outside    ; EF22 7ecfc9

* 유형 35: x와 y 모두 비트 8이 0인 동안만 맞을 수 있고 해를 준다.
flyer_35_set_hittable
        LDA    <<-$10,X                 ; EF25 a610
        ANDA   #$BF                     ; EF27 84bf  b6 끔
        LDB    <<-$0D,X                 ; EF29 e613
        ORB    <<3,X                    ; EF2B ea03
        ANDB   #$01                     ; EF2D c401  x나 y의 비트 8 = 범위 밖
        BNE    loc_EF33                 ; EF2F 2602
        ORA    #$40                     ; EF31 8a40  b6 켬
loc_EF33
        STA    <<-$10,X                 ; EF33 a710
        RTS                             ; EF35 39

* 적의 발사, 한 프레임. 입력: X = 적. -3 방향, +$16 탄 종류 * 2, +$17 다음 탄까지의 프레임, +$19 연발의 남은 탄, +$1E 표적. 종류: 0 유형 0D, 1C; 1 유형 0E; 2 유형 13; 3 유형 14; 4 유형 1D; 5 유형 20.
* 출력: $10A1 = 0 탄 없음, 1 한 발, 2 연발의 마지막 탄. 표적이 맞을 수 있는 동안만 지연을 센다.
* 종류별 표, 인덱스는 +$16 (포인터) 또는 +$16/2 (바이트): bB:7D31 기록 값, 7D3D 오프셋, 7D49 거리, 7D4F 속도, 7D5B / 7D67 지연, 7D73 연발, 7D7F.
eshoot_step
        STA    <saved_a                 ; EF36 97e7
        LDA    #$0B                     ; EF38 860b  표의 뱅크
        STA    IO_BANKSWITCH            ; EF3A b77000
        LDA    <saved_a                 ; EF3D 96e7
        CLR    <script_event            ; EF3F 0fa1  아직 탄 없음
        LDY    <$1E,X                   ; EF41 10ae881e
        LDA    <<-$10,Y                 ; EF45 a630
        BITA   #$40                     ; EF47 8540  b6 = 표적이 살아 있음
        BEQ    loc_EF50                 ; EF49 2705
        DEC    <$17,X                   ; EF4B 6a8817  다음 탄까지의 지연
        BEQ    eshoot_try               ; EF4E 2701
loc_EF50
        RTS                             ; EF50 39

* 지연이 끝났다: 탄의 자리를 구하고 화면 경계와 거리를 검사한다.
eshoot_try
        LDU    #eshoot_muzzle_by_dir    ; EF51 ce7d7f
        LDA    <$16,X                   ; EF54 a68816
        LSRA                            ; EF57 44  종류
        LDB    A,U                      ; EF58 e6c6
        STB    eshoot_by_dir            ; EF5A f73b0d  0이 아니면 오프셋이 방향에 따라 달라진다
        LDU    #eshoot_muzzle_table     ; EF5D ce7d3d
        LDA    <$16,X                   ; EF60 a68816
        LDU    A,U                      ; EF63 eec6
        TSTB                            ; EF65 5d
        BEQ    loc_EF6D                 ; EF66 2705  모든 방향에 오프셋 하나
        LDA    <<-3,X                   ; EF68 a61d
        LSLA                            ; EF6A 48
        LEAU   A,U                      ; EF6B 33c6  방향당 2바이트
loc_EF6D
        LDB    ,U                       ; EF6D e6c4  x 오프셋, 부호 있음
        SEX                             ; EF6F 1d
        ADDD   <<-$0D,X                 ; EF70 e313
        TSTA                            ; EF72 4d
        BNE    eshoot_skip              ; EF73 262f  화면 밖: 쏘지 않는다
        LDA    <<3,X                    ; EF75 a603
        ANDA   #$01                     ; EF77 8401  비트 8을 포함한 y
        LDB    <<-$0A,X                 ; EF79 e616
        STD    <tmpa4                   ; EF7B dda4
        LDB    <<1,U                    ; EF7D e641  y 오프셋, 부호 있음
        SEX                             ; EF7F 1d
        ADDD   <tmpa4                   ; EF80 d3a4
        TSTA                            ; EF82 4d
        BNE    eshoot_skip              ; EF83 261f  화면 밖: 쏘지 않는다
        LDU    #eshoot_min_distance     ; EF85 ce7d49
        LDB    <$16,X                   ; EF88 e68816
        LSRB                            ; EF8B 54
        LDA    <<9,X                    ; EF8C a609
        SUBA   <$2A,Y                   ; EF8E a0a82a  플레이어 중심까지의 x 거리
        BCC    loc_EF94                 ; EF91 2401
        NEGA                            ; EF93 40
loc_EF94
        STA    <tmpa0                   ; EF94 97a0
        LDA    <<$0A,X                  ; EF96 a60a
        SUBA   <$2B,Y                   ; EF98 a0a82b  y 거리
        BCC    loc_EF9E                 ; EF9B 2401
        NEGA                            ; EF9D 40
loc_EF9E
        ADDA   <tmpa0                   ; EF9E 9ba0  버그: 8비트 합이라 256-271 이 0-15 로 넘쳐 가까운 것으로 친다: 쏘지 않고 새로 멈춘다(종류 0, 1. 종류 2-5 는 정확히 256 일 때만). 강제로 만든 경우: 5번 중 5번 거부. 실제 플레이에서는 드물다
        CMPA   B,U                      ; EFA0 a1c5  이 종류의 최소 거리
        BCC    eshoot_create            ; EFA2 2406

* 이번에는 쏘지 않는다: 새 연발 지연을 시작한다.
eshoot_skip
        LDA    <$16,X                   ; EFA4 a68816
        JMP    eshoot_new_burst         ; EFA7 7ef095

* 탄 기록을 채운다.
eshoot_create
        JSR    eshot_find_free          ; EFAA bdf0ca
        BCS    eshoot_skip              ; EFAD 25f5  빈 기록 없음
        STA    <saved_a                 ; EFAF 97e7
        LDA    #$0B                     ; EFB1 860b
        STA    IO_BANKSWITCH            ; EFB3 b77000
        LDA    <saved_a                 ; EFB6 96e7
        LDU    #eshoot_record_table     ; EFB8 ce7d31
        LDA    <$16,X                   ; EFBB a68816
        LDU    A,U                      ; EFBE eec6
        LDA    ,U                       ; EFC0 a6c4  탄 유형
        STA    <<-$0F,Y                 ; EFC2 a731
        CLR    <<-$0E,Y                 ; EFC4 6f32  상태 0
        LDA    <<1,U                    ; EFC6 a641  상태 바이트($C1 또는 $81)
        STA    <<-$10,Y                 ; EFC8 a730
        LDA    <<2,U                    ; EFCA a642  x 속도의 상위 바이트(-2): 0 또는 1이 탄 유형 5의 경로를 고른다(A32F). 다른 종류는 나중에 속도를 받는다
        STA    <<-2,Y                   ; EFCC a73e
        LDA    #$0C                     ; EFCE 860c  +5 = 12
        STA    <<5,Y                    ; EFD0 a725
        STX    <tmpa8                   ; EFD2 9fa8
        STY    <tmpaa                   ; EFD4 109faa
        STU    <tmpac                   ; EFD7 dfac
        LDA    <$16,X                   ; EFD9 a68816
        CMPA   #$08                     ; EFDC 8108  종류 4: 포물선으로 던진다, 속도는 계산한다
        BNE    loc_EFE3                 ; EFDE 2603
        JMP    eshoot_lob               ; EFE0 7ef0e6
loc_EFE3
        LEAX   ,Y                       ; EFE3 30a4
        LDU    #eshot_script            ; EFE5 ce7168  보통 탄 그림
        LDA    <stage                   ; EFE8 96c6
        CMPA   #$03                     ; EFEA 8103  스테이지 인덱스 3은 다른 것을 쓴다
        BNE    loc_EFF1                 ; EFEC 2603
        LDU    #eshot_stage3_pic        ; EFEE ce71e0
loc_EFF1
        JSR    script_set               ; EFF1 bdbe31

* 탄의 위치와 속도. 입력: EFD2 에서 저장한 포인터 세 개.
eshoot_place
        LDX    <tmpa8                   ; EFF4 9ea8
        LDY    <tmpaa                   ; EFF6 109eaa
        LDU    <tmpac                   ; EFF9 deac
        STA    <saved_a                 ; EFFB 97e7
        LDA    #$0B                     ; EFFD 860b  표의 뱅크, 그사이 다른 뱅크가 선택되었다
        STA    IO_BANKSWITCH            ; EFFF b77000
        LDA    <saved_a                 ; F002 96e7
        LDU    #eshoot_muzzle_table     ; F004 ce7d3d
        LDA    <$16,X                   ; F007 a68816
        LDU    A,U                      ; F00A eec6
        LDA    eshoot_by_dir            ; F00C b63b0d  방향별 오프셋인가?
        BEQ    loc_F016                 ; F00F 2705
        LDA    <<-3,X                   ; F011 a61d
        LSLA                            ; F013 48
        LEAU   A,U                      ; F014 33c6
loc_F016
        LDB    ,U                       ; F016 e6c4  x 오프셋, 부호 있음
        SEX                             ; F018 1d
        ADDD   <<-$0D,X                 ; F019 e313
        ANDA   #$01                     ; F01B 8401
        STD    <<-$0D,Y                 ; F01D ed33  탄의 x
        CLR    <<-$0B,Y                 ; F01F 6f35  소수부 0
        LDA    <<3,X                    ; F021 a603
        ANDA   #$01                     ; F023 8401
        LDB    <<-$0A,X                 ; F025 e616
        STD    <tmpa4                   ; F027 dda4  비트 8을 포함한 y
        LDB    <<1,U                    ; F029 e641  y 오프셋, 부호 있음
        SEX                             ; F02B 1d
        ADDD   <tmpa4                   ; F02C d3a4
        ANDA   #$01                     ; F02E 8401
        ORA    <<3,Y                    ; F030 aa23  y의 비트 8을 속성에 넣는다
        STA    <<3,Y                    ; F032 a723
        STB    <<-$0A,Y                 ; F034 e736  탄의 y
        CLR    <<-9,Y                   ; F036 6f37
        LDA    <$16,X                   ; F038 a68816
        CMPA   #$04                     ; F03B 8104  종류 2, 3, 4는 속도를 유지한다
        BEQ    loc_F070                 ; F03D 2731
        CMPA   #$06                     ; F03F 8106
        BEQ    loc_F070                 ; F041 272d
        CMPA   #$08                     ; F043 8108
        BEQ    loc_F070                 ; F045 2729
        LDA    diff_level               ; F047 b63fc0  난이도 랭크별 속도:
        CMPA   #$06                     ; F04A 8106
        BCS    loc_F05A                 ; F04C 250c
        LDU    #speeds_2_25px           ; F04E ce7e15  랭크 6-11: 2.25픽셀
        CMPA   #$0C                     ; F051 810c
        BCS    loc_F062                 ; F053 250d
        LDU    #speeds_2_5px            ; F055 ce7e55  랭크 12-15: 2.5픽셀
        BRA    loc_F062                 ; F058 2008
loc_F05A
        LDU    #eshoot_slow_speed_table ; F05A ce7d4f  랭크 0-5: 2픽셀
        LDA    <$16,X                   ; F05D a68816
        LDU    A,U                      ; F060 eec6
loc_F062
        LDB    <<-3,X                   ; F062 e61d  방향당 4바이트
        LSLB                            ; F064 58
        LSLB                            ; F065 58
        LEAU   B,U                      ; F066 33c5
        LDD    ,U                       ; F068 ecc4
        STD    <<-2,Y                   ; F06A ed3e  x 속도
        LDD    <<2,U                    ; F06C ec42
        STD    ,Y                       ; F06E eda4  y 속도
loc_F070
        INC    <script_event            ; F070 0ca1  결과: 한 발
        INC    eshoot_total             ; F072 7c3b0a  쓰기만 하고 읽는 곳 없음
        LDU    #eshoot_sound_ptrs       ; F075 cefa61  이 종류의 소리
        LDA    <$16,X                   ; F078 a68816
        JSR    [A,U]                    ; F07B add6
        STA    <saved_a                 ; F07D 97e7
        LDA    #$0B                     ; F07F 860b
        STA    IO_BANKSWITCH            ; F081 b77000
        LDA    <saved_a                 ; F084 96e7
        LDU    #eshoot_delay_table      ; F086 ce7d67  연발 안의 지연
        LDA    <$16,X                   ; F089 a68816
        LDU    A,U                      ; F08C eec6
        DEC    <$19,X                   ; F08E 6a8819  연발의 남은 탄
        BNE    eshoot_set_delay         ; F091 2623
        INC    <script_event            ; F093 0ca1  결과 2: 연발이 끝났다

* 새 연발을 시작한다. 입력: A = 탄 종류 * 2. 탄 수와 지연은 랭크별.
eshoot_new_burst
        STA    <saved_a                 ; F095 97e7
        LDA    #$0B                     ; F097 860b
        STA    IO_BANKSWITCH            ; F099 b77000
        LDA    <saved_a                 ; F09C 96e7
        LDU    #eshoot_burst_table      ; F09E ce7d73
        LDA    <$16,X                   ; F0A1 a68816
        LDU    A,U                      ; F0A4 eec6
        LDB    diff_level               ; F0A6 f63fc0  난이도 랭크 0-15
        LDA    B,U                      ; F0A9 a6c5
        STA    <$19,X                   ; F0AB a78819  탄 수
        LDU    #eshoot_pause_table      ; F0AE ce7d5b  두 연발 사이의 멈춤
        LDA    <$16,X                   ; F0B1 a68816
        LDU    A,U                      ; F0B4 eec6

* 입력: U = 16 바이트 지연 표. +$17 = 랭크의 항목 + 난수 0-15.
eshoot_set_delay
        LDB    diff_level               ; F0B6 f63fc0
        JSR    random                   ; F0B9 bdd423
        ANDA   #$0F                     ; F0BC 840f  난수 0-15
        ADDA   B,U                      ; F0BE abc5
        STA    <$17,X                   ; F0C0 a78817  다음 탄까지의 프레임
        RTS                             ; F0C3 39

* 입력: B = 탄 종류 0-5. 저장하고 첫 연발 지연을 시작한다.
eshoot_init
        LSLB                            ; F0C4 58
        STB    <$16,X                   ; F0C5 e78816  종류 * 2
        BRA    eshoot_new_burst         ; F0C8 20cb

* 적 탄의 빈 기록을 찾는다. 출력: Y = 기록, 캐리 꺼짐. 캐리 켜짐 = 빈 기록 없음.
eshot_find_free
        LDY    #enemy_shots             ; F0CA 108e1540
        LDB    #$0C                     ; F0CE c60c  기록 12개
        LDA    <stage_type              ; F0D0 96d4
        CMPA   #$05                     ; F0D2 8105  스테이지 유형 5 (기지):
        BNE    loc_F0D8                 ; F0D4 2602
        LDB    #$08                     ; F0D6 c608  처음 8개만
loc_F0D8
        LDA    <<-$10,Y                 ; F0D8 a630
        BEQ    loc_F0E4                 ; F0DA 2708  상태 0 = 비어 있음
        LEAY   <$18,Y                   ; F0DC 31a818
        DECB                            ; F0DF 5a
        BNE    loc_F0D8                 ; F0E0 26f6
        COMA                            ; F0E2 43  빈 것 없음
        RTS                             ; F0E3 39
loc_F0E4
        CLRA                            ; F0E4 4f  찾음
        RTS                             ; F0E5 39

* 탄 종류 4: 표적으로 던지는 속도.
eshoot_lob
        LDD    <$1E,X                   ; F0E6 ec881e
        STD    <<6,Y                    ; F0E9 ed26  탄의 표적 기록
        LDA    #$00                     ; F0EB 8600  변형 0
        STA    <<2,Y                    ; F0ED a722
        JSR    cshot_aim                ; F0EF bdb206  거리에 따른 위치와 속도
        JSR    eshot_take_aim_speed     ; F0F2 bdb1a3  속도를 기록에 넣는다, 설정 $1090 에 따라 바뀐다
        JMP    eshoot_place             ; F0F5 7eeff4
        RTS                             ; F0F8 39  실행되지 않음: EFF4 는 점프로 들어가며 여기로 돌아오지 않는다
