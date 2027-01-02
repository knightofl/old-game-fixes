* bank6_boss_dropper - 시작 주소 $6D64, 뱅크 6
* 스테이지 6의 큰 적 가운데 물체를 떨어뜨리는 변형.

* 변형 1(투하형): 위쪽에 머물며 유형 1 물체를 떨어뜨리고 물체 $16 과 $17 을 내보낸다. 상태별 처리, 그다음 색.
* 전용 필드: +$1F 다음 투하까지의 프레임. 발사대 A: +$2A 단계, +$35 타이머, +$19 그림. 발사대 B: +$2B 단계, +$2D 타이머, +$18 그림.
dropper_update
        LDA    <<-$0F,X                 ; 6D64 a611
        LSLA                            ; 6D66 48
        LDU    #dropper_state_table     ; 6D67 ce6d7c
        JSR    [A,U]                    ; 6D6A add6  상태 루틴
        LDD    <<-8,X                   ; 6D6C ec18  부분 1의 코드와 색
        CMPA   #$C0                     ; 6D6E 81c0  코드 $C0 은 팔레트 2(여기의 애니메이션 중 이 코드를 쓰는 것은 없음)
        BEQ    b6_loc_6D77              ; 6D70 2705
        ANDB   #$0F                     ; 6D72 c40f  팔레트 번호 0: 이 변형은 번쩍이지 않음
        JMP    boss_set_color           ; 6D74 7e6789
b6_loc_6D77
        ORB    #$20                     ; 6D77 ca20
        JMP    boss_set_color           ; 6D79 7e6789
dropper_state_table
        FDB    dropper_setup            ; 6D7C
        FDB    dropper_move_in          ; 6D7E
        FDB    dropper_fight            ; 6D80

* 상태 0.
dropper_setup
        JSR    boss_setup               ; 6D82 bd671a
        LDD    #$1429                   ; 6D85 cc1429  피격 상자: y - $14 ... + $29
        STD    <$54,X                   ; 6D88 ed8854
        LDD    #$162D                   ; 6D8B cc162d  x - $16 ... + $2D
        STD    <$56,X                   ; 6D8E ed8856
        LDA    #$0E                     ; 6D91 860e  내구력 14 + 난이도 스위치에 따라 0, 2, 4 또는 6
        ADDA   <difficulty              ; 6D93 9b4c
        STA    <$2F,X                   ; 6D95 a7882f
        LDA    #$20                     ; 6D98 8620  x = $20: 위쪽 근처
        STA    <<-$0A,X                 ; 6D9A a716
        LDU    #dropper_anim            ; 6D9C ce6840
        JMP    anim4_start              ; 6D9F 7e6760

* 상태 1: 점프형처럼 들어온 뒤 타이머들을 시작한다.
dropper_move_in
        JSR    boss_walk_in             ; 6DA2 bd6869
        LDA    <<-$0F,X                 ; 6DA5 a611
        CMPA   #$02                     ; 6DA7 8102  도착했나?
        BNE    b6_loc_6DBF              ; 6DA9 2614
        CLR    <$2A,X                   ; 6DAB 6f882a  두 발사대 모두 단계 0
        CLR    <$2B,X                   ; 6DAE 6f882b
        LDA    #$01                     ; 6DB1 8601  첫 투하는 다음 프레임
        STA    <$1F,X                   ; 6DB3 a7881f
        LDD    #$1030                   ; 6DB6 cc1030  발사대 A는 16 프레임 뒤, 발사대 B는 48 프레임 뒤
        STA    <$35,X                   ; 6DB9 a78835
        STB    <$2D,X                   ; 6DBC e7882d
b6_loc_6DBF
        RTS                             ; 6DBF 39

* 상태 2.
dropper_fight
        BSR    dropper_flutter          ; 6DC0 8d1a  그림
        LDA    <frame_count             ; 6DC2 9618
        ANDA   #$FF                     ; 6DC4 84ff  256 프레임에 한 번
        BNE    b6_loc_6DCB              ; 6DC6 2603
        INC    <$4F,X                   ; 6DC8 6c884f  시간 + 1
b6_loc_6DCB
        LDU    #dropper_action_table    ; 6DCB ce6dda
        LDA    <<-$0E,X                 ; 6DCE a612  동작: 0, -1 파괴됨, -2 폭발 중
        LSLA                            ; 6DD0 48
        JSR    [A,U]                    ; 6DD1 add6
        JMP    boss_place_parts         ; 6DD3 7e68a2

* 투하형의 동작. 항목 -2(폭발)와 -1(방금 파괴됨)은 레이블 dropper_action_table 앞에 있다.
        FDB    boss_explode             ; 6DD6
        FDB    boss_explode_start       ; 6DD8
dropper_action_table
        FDB    dropper_action           ; 6DDA

* 아래 두 부분: 그림 두 개, 4프레임씩.
dropper_flutter
        LDA    <<-$0E,X                 ; 6DDC a612
        BMI    b6_loc_6DEE              ; 6DDE 2b0e  폭발 중에는 안 함
        LDA    <frame_count             ; 6DE0 9618
        ANDA   #$04                     ; 6DE2 8404  4 프레임마다
        BEQ    b6_loc_6DEF              ; 6DE4 2709
        LDD    #$E0E4                   ; 6DE6 cce0e4
b6_loc_6DE9
        STA    <<-8,X                   ; 6DE9 a718  부분 1과 2
        STB    <$10,X                   ; 6DEB e78810
b6_loc_6DEE
        RTS                             ; 6DEE 39
b6_loc_6DEF
        LDD    #$E8EC                   ; 6DEF cce8ec  다른 그림
        BRA    b6_loc_6DE9              ; 6DF2 20f5

* 발사대 B의 그림, 닫힘에서 열림까지(부분 3).
launch_b_codes
        FCB    $B8,$BC,$C0,$C4,$C8      ; 6DF4

* 발사대 A의 그림, 닫힘에서 열림까지(부분 4).
launch_a_codes
        FCB    $CC,$D0,$D4,$D8,$DC      ; 6DF9

* 동작 0: 투하, 두 발사대, 끝에는 느린 이동.
dropper_action
        BSR    dropper_drop             ; 6DFE 8d14
        BSR    launch_a_update          ; 6E00 8d35
        JSR    launch_b_update          ; 6E02 bd6f0f
        LDA    <$4F,X                   ; 6E05 a6884f  시간
        CMPA   #$04                     ; 6E08 8104
        BCS    b6_loc_6E36              ; 6E0A 252a  4 * 256 프레임 미만
        LDD    #$0030                   ; 6E0C cc0030  그다음 왼쪽으로 떠남, 프레임당 0.19 픽셀
        STD    <<-2,X                   ; 6E0F ed1e
        JMP    obj_add_speed            ; 6E11 7e68cb

* 16 프레임마다 유형 1 물체(상태 4: 떨어짐)를 떨어뜨린다.
dropper_drop
        DEC    <$1F,X                   ; 6E14 6a881f
        BNE    b6_loc_6E36              ; 6E17 261d
        JSR    boss_throw               ; 6E19 bd693d  슬롯을 잡음. 있었으면 C = 1
        BCC    b6_loc_6E31              ; 6E1C 2413
        LDA    boss_y                   ; 6E1E b61d44  부분 1의 오른쪽으로 16 픽셀
        SUBA   #$10                     ; 6E21 8010
        STA    <<-$0C,U                 ; 6E23 a754
        LDA    boss_x                   ; 6E25 b61d46
        ADDA   #$20                     ; 6E28 8b20  32 픽셀 아래
        STA    <<-$0A,U                 ; 6E2A a756
        LDD    #$0104                   ; 6E2C cc0104  유형 1, 상태 4 ($A1BA)
        STD    <<-$0F,U                 ; 6E2F ed51
b6_loc_6E31
        LDA    #$10                     ; 6E31 8610  다음 것까지 16 프레임
        STA    <$1F,X                   ; 6E33 a7881f
b6_loc_6E36
        RTS                             ; 6E36 39

* 발사대 A, 단계별.
launch_a_update
        LDU    #launch_a_steps          ; 6E37 ce6e40
        LDA    <$2A,X                   ; 6E3A a6882a
        LSLA                            ; 6E3D 48
        JMP    [A,U]                    ; 6E3E 6ed6
launch_a_steps
        FDB    launch_a_wait            ; 6E40
        FDB    launch_a_open            ; 6E42
        FDB    launch_a_close           ; 6E44

* 단계 0: 닫힌 채 기다림.
launch_a_wait
        DEC    <$35,X                   ; 6E46 6a8835
        BNE    b6_loc_6E56              ; 6E49 260b
        CLR    <$19,X                   ; 6E4B 6f8819  그림 0
        INC    <$2A,X                   ; 6E4E 6c882a  단계 1
b6_loc_6E51
        LDA    #$03                     ; 6E51 8603  그림당 3프레임
        STA    <$35,X                   ; 6E53 a78835
b6_loc_6E56
        RTS                             ; 6E56 39

* 단계 1: 열림. 유형 $16의 제트팩 병사가 나온다.
launch_a_open
        DEC    <$35,X                   ; 6E57 6a8835
        BNE    b6_loc_6E56              ; 6E5A 26fa
        LDU    #launch_a_codes          ; 6E5C ce6df9
        INC    <$19,X                   ; 6E5F 6c8819  다음 그림
        LDA    <$19,X                   ; 6E62 a68819
        LDB    A,U                      ; 6E65 e6c6
        STB    <$40,X                   ; 6E67 e78840  부분 4
        CMPA   #$04                     ; 6E6A 8104  다 열렸나?
        BNE    b6_loc_6E51              ; 6E6C 26e3
        BSR    launch_new_enemy         ; 6E6E 8d4d  새 적 물체
        BCC    b6_loc_6E76              ; 6E70 2404  빈 슬롯 없음
        LDA    #$16                     ; 6E72 8616  유형 $16
        STA    <<-$0F,U                 ; 6E74 a751
b6_loc_6E76
        LDA    #$08                     ; 6E76 8608  8프레임 동안 열려 있음
        STA    <$35,X                   ; 6E78 a78835
        INC    <$2A,X                   ; 6E7B 6c882a
        RTS                             ; 6E7E 39

* 단계 2: 닫힘. 쉬는 시간은 난이도에 따라 다르다.
launch_a_close
        DEC    <$35,X                   ; 6E7F 6a8835
        BNE    b6_loc_6EA0              ; 6E82 261c
        LDU    #launch_a_codes          ; 6E84 ce6df9
        DEC    <$19,X                   ; 6E87 6a8819  이전 그림
        LDA    <$19,X                   ; 6E8A a68819
        LDB    A,U                      ; 6E8D e6c6
        STB    <$40,X                   ; 6E8F e78840
        TSTA                            ; 6E92 4d
        BNE    b6_loc_6E51              ; 6E93 26bc  아직 닫히지 않음
        LDU    #launch_a_pauses         ; 6E95 ce6ea1  멈춤
        BSR    launch_pause             ; 6E98 8d0b
        STB    <$35,X                   ; 6E9A e78835
        CLR    <$2A,X                   ; 6E9D 6f882a  단계 0
b6_loc_6EA0
        RTS                             ; 6EA0 39

* 발사대 A의 멈춤 시간(프레임), 인덱스 = $104C / 2(난이도 스위치, 0-3).
launch_a_pauses
        FCB    $1C,$16,$10,$0C          ; 6EA1

* 난이도별 멈춤 시간, 플레이어에게 더 좋은 무기가 있으면 4프레임 짧다. 입력: U = 표. 출력: B = 프레임 수.
launch_pause
        LDB    <difficulty              ; 6EA5 d64c
        LSRB                            ; 6EA7 54  0, 2, 4, 6을 0-3으로
        LDB    B,U                      ; 6EA8 e6c5
        LDA    p1_weapon                ; 6EAA b61215
        ANDA   #$FE                     ; 6EAD 84fe  플레이어 1의 무기, 비트 0은 따지지 않음
        STA    <tmp54                   ; 6EAF 9754
        LDA    p2_weapon                ; 6EB1 b612d5
        ANDA   #$FE                     ; 6EB4 84fe  플레이어 2
        ORA    <tmp54                   ; 6EB6 9a54
        BEQ    b6_loc_6EBC              ; 6EB8 2702
        SUBB   #$04                     ; 6EBA c004  4프레임 짧게
b6_loc_6EBC
        RTS                             ; 6EBC 39

* 적 목록(X = $1660, $48 바이트 기록 10 개)에서 자리 하나를 잡는다. 출력: C = 1이고 U = 물체, 빈 자리가 없으면 C = 0.
launch_new_enemy
        LDU    #soldiers                ; 6EBD ce1660
        LDA    #$0A                     ; 6EC0 860a  슬롯 10개
b6_loc_6EC2
        LDB    <<-$10,U                 ; 6EC2 e650
        BNE    b6_loc_6EE6              ; 6EC4 2620  사용 중
        LDD    #$0100                   ; 6EC6 cc0100  상태 바이트 1: 사용 중, 보이지 않음; 상태 0
        STA    <<-$10,U                 ; 6EC9 a750
        STB    <<-$0E,U                 ; 6ECB e752
        LDA    <<-$0C,X                 ; 6ECD a614
        SUBA   #$24                     ; 6ECF 8024  부분 1의 오른쪽으로 36 픽셀
        STA    <<-$0C,U                 ; 6ED1 a754
        LDA    <<-$0A,X                 ; 6ED3 a616
        SUBA   #$1E                     ; 6ED5 801e  30 픽셀 더 높음
        STA    <<-$0A,U                 ; 6ED7 a756
        LDA    #$01                     ; 6ED9 8601  남은 명중 1회(b0:779F 에서 줄임)
        STA    <$2E,U                   ; 6EDB a7c82e
        PSHS   U                        ; 6EDE 3440
        BSR    launch_choose_target     ; 6EE0 8d0c  어느 플레이어를 노리는지
        PULS   U                        ; 6EE2 3540
        COMA                            ; 6EE4 43  C = 1: 만듦
        RTS                             ; 6EE5 39
b6_loc_6EE6
        LEAU   <$48,U                   ; 6EE6 33c848  다음 슬롯
        DECA                            ; 6EE9 4a
        BNE    b6_loc_6EC2              ; 6EEA 26d6
        CLRA                            ; 6EEC 4f  C = 0; 관찰 안 됨: 늘 빈 자리가 있었음
        RTS                             ; 6EED 39

* 새 적의 표적 플레이어: +9 = $1210 또는 $12D0, 두 명이면 번갈아. 입력: U = 물체. (X를 쓰는 $B82D 와 같다.)
launch_choose_target
        LDA    <players_active          ; 6EEE 9615
        CMPA   #$01                     ; 6EF0 8101  플레이어 1 혼자
        BEQ    b6_loc_6F03              ; 6EF2 270f
        CMPA   #$02                     ; 6EF4 8102  플레이어 2 혼자
        BEQ    b6_loc_6F09              ; 6EF6 2711
        LDA    target_toggle            ; 6EF8 b63369
        EORA   #$01                     ; 6EFB 8801  둘 다: 지난번과 다른 쪽
        STA    target_toggle            ; 6EFD b73369
        TSTA                            ; 6F00 4d
        BNE    b6_loc_6F09              ; 6F01 2606
b6_loc_6F03
        LDD    #$1210                   ; 6F03 cc1210  플레이어 1의 기록
        STD    <<9,U                    ; 6F06 ed49
        RTS                             ; 6F08 39
b6_loc_6F09
        LDD    #$12D0                   ; 6F09 cc12d0  플레이어 2의 기록
        STD    <<9,U                    ; 6F0C ed49
        RTS                             ; 6F0E 39

* 단계별 발사대 B.
launch_b_update
        LDU    #launch_b_steps          ; 6F0F ce6f18
        LDA    <$2B,X                   ; 6F12 a6882b
        LSLA                            ; 6F15 48
        JMP    [A,U]                    ; 6F16 6ed6
launch_b_steps
        FDB    launch_b_wait            ; 6F18
        FDB    launch_b_open            ; 6F1A
        FDB    launch_b_close           ; 6F1C

* 단계 0: 닫힌 채 기다림.
launch_b_wait
        DEC    <$2D,X                   ; 6F1E 6a882d
        BNE    b6_loc_6F2E              ; 6F21 260b
        CLR    <$18,X                   ; 6F23 6f8818  그림 0
        INC    <$2B,X                   ; 6F26 6c882b  단계 1
b6_loc_6F29
        LDA    #$03                     ; 6F29 8603  그림당 3프레임
        STA    <$2D,X                   ; 6F2B a7882d
b6_loc_6F2E
        RTS                             ; 6F2E 39

* 단계 1: 열림. 유형 $17의 제트팩 병사가 나온다.
launch_b_open
        DEC    <$2D,X                   ; 6F2F 6a882d
        BNE    b6_loc_6F57              ; 6F32 2623
        LDU    #launch_b_codes          ; 6F34 ce6df4
        INC    <$18,X                   ; 6F37 6c8818  다음 그림
        LDA    <$18,X                   ; 6F3A a68818
        LDB    A,U                      ; 6F3D e6c6
        STB    <$28,X                   ; 6F3F e78828  부분 3
        CMPA   #$04                     ; 6F42 8104  다 열렸나?
        BNE    b6_loc_6F29              ; 6F44 26e3
        JSR    launch_new_enemy         ; 6F46 bd6ebd
        BCC    b6_loc_6F4F              ; 6F49 2404  빈 슬롯 없음
        LDA    #$17                     ; 6F4B 8617  유형 $17
        STA    <<-$0F,U                 ; 6F4D a751
b6_loc_6F4F
        LDA    #$08                     ; 6F4F 8608  8프레임 동안 열려 있음
        STA    <$2D,X                   ; 6F51 a7882d
        INC    <$2B,X                   ; 6F54 6c882b
b6_loc_6F57
        RTS                             ; 6F57 39

* 단계 2: 닫힌다.
launch_b_close
        DEC    <$2D,X                   ; 6F58 6a882d
        BNE    b6_loc_6F57              ; 6F5B 26fa
        LDU    #launch_b_codes          ; 6F5D ce6df4
        DEC    <$18,X                   ; 6F60 6a8818  이전 그림
        LDA    <$18,X                   ; 6F63 a68818
        LDB    A,U                      ; 6F66 e6c6
        STB    <$28,X                   ; 6F68 e78828
        TSTA                            ; 6F6B 4d
        BNE    b6_loc_6F29              ; 6F6C 26bb  아직 닫히지 않음
        LDU    #launch_b_pauses         ; 6F6E ce6f7b  멈춤
        JSR    launch_pause             ; 6F71 bd6ea5
        STB    <$2D,X                   ; 6F74 e7882d
        CLR    <$2B,X                   ; 6F77 6f882b  단계 0
        RTS                             ; 6F7A 39

* 발사대 B의 멈춤 시간(프레임), 인덱스 = $104C / 2.
launch_b_pauses
        FCB    $24,$20,$1C,$16          ; 6F7B

* 쓰이지 않음: 호출한 쪽이 없고 실행된 적 없음; 물체의 x 속도를 지우고 유형 1, 상태 2로 만드는 코드.
unused_make_type1
        LDD    #$0000                   ; 6F7F cc0000
        STD    ,X                       ; 6F82 ed84
        LDD    #$0102                   ; 6F84 cc0102  유형 1, 상태 2
        STD    <<-$0F,X                 ; 6F87 ed11
        RTS                             ; 6F89 39

* 적 목록의 유형 $16 ($A4D8), 발사대 A에서 나온다. 관찰: 제트팩을 멘 병사가 바닥으로 떨어져 왼쪽으로 달린다. 입력: X = 물체, -$0E = 상태.
lander_update
        LDA    <<-$0E,X                 ; 6F8A a612
        LSLA                            ; 6F8C 48
        LDU    #lander_state_table      ; 6F8D ce6f96
        JMP    [A,U]                    ; 6F90 6ed6

* 유형 $16 의 상태들; -2와 -1(폭발)은 라벨 lander_state_table 앞에 있다.
        FDB    launch_explode           ; 6F92
        FDB    launch_explode_start     ; 6F94
lander_state_table
        FDB    lander_begin             ; 6F96
        FDB    lander_fall              ; 6F98
        FDB    lander_settle            ; 6F9A
        FDB    lander_run               ; 6F9C

* 상태 0: 준비.
lander_begin
        LDU    #lander_anim_fall        ; 6F9E ce70d8
        JSR    anim1_start              ; 6FA1 bd70f2
        LDA    #$C0                     ; 6FA4 86c0  보임, 맞을 수 있음
        STA    <<-$10,X                 ; 6FA6 a710
        LDD    #$FF80                   ; 6FA8 ccff80  프레임당 반 픽셀 위로
        STD    ,X                       ; 6FAB ed84
        LDD    #$0000                   ; 6FAD cc0000  y 속도 0
        STD    <<-2,X                   ; 6FB0 ed1e
        INC    <<-$0E,X                 ; 6FB2 6c12
        RTS                             ; 6FB4 39

* 상태 1: 떨어진다.
lander_fall
        JSR    anim1_update             ; 6FB5 bd6859
        LDD    ,X                       ; 6FB8 ec84
        ADDD   #$0028                   ; 6FBA c30028  중력
        STD    ,X                       ; 6FBD ed84
        JSR    obj_add_speed            ; 6FBF bd68cb
        LDA    <<-$0A,X                 ; 6FC2 a616
        CMPA   #$70                     ; 6FC4 8170  땅은 x = $70
        BCS    b6_loc_6FF5              ; 6FC6 252d
        LDU    #lander_speeds           ; 6FC8 ce6ff6
        LDA    p1_weapon                ; 6FCB b61215
        ANDA   #$FE                     ; 6FCE 84fe  플레이어 1의 무기가 더 좋은가?
        STA    <tmp54                   ; 6FD0 9754
        LDA    p2_weapon                ; 6FD2 b612d5
        ANDA   #$FE                     ; 6FD5 84fe  플레이어 2?
        ORA    <tmp54                   ; 6FD7 9a54
        BEQ    b6_loc_6FDF              ; 6FD9 2704
        LDA    #$08                     ; 6FDB 8608  그러면 최고 속도
        BRA    b6_loc_6FE1              ; 6FDD 2002
b6_loc_6FDF
        LDA    <difficulty              ; 6FDF 964c  아니면 난이도 스위치대로, 0, 2, 4, 6
b6_loc_6FE1
        LDD    A,U                      ; 6FE1 ecc6  y 속도: 왼쪽으로
        STD    <<-2,X                   ; 6FE3 ed1e
        LDA    #$80                     ; 6FE5 8680  왼쪽을 봄
        STA    <<-3,X                   ; 6FE7 a71d

* 바닥에 닿음: 달리는 그림, 8프레임, 다음 상태. 유형 $17 도 쓴다.
lander_land
        LDU    #lander_anim_ground      ; 6FE9 ce70e8
        JSR    anim1_start              ; 6FEC bd70f2
        LDA    #$08                     ; 6FEF 8608
        STA    <<5,X                    ; 6FF1 a705
        INC    <<-$0E,X                 ; 6FF3 6c12
b6_loc_6FF5
        RTS                             ; 6FF5 39

* 바닥에서의 y 속도, 바이트 인덱스 = $104C (0, 2, 4, 6), 플레이어에게 더 좋은 무기가 있으면 8.
lander_speeds
        FDB    $0100,$0140,$0180,$01C0,$0200 ; 6FF6

* 상태 2(유형 $17 은 3): 바닥에서 8프레임, 그 뒤 x 속도 없음.
lander_settle
        DEC    <<5,X                    ; 7000 6a05
        BNE    b6_loc_6FF5              ; 7002 26f1
        LDA    #$C0                     ; 7004 86c0  192, 유형 $17 이 타이머로 씀
        STA    <<5,X                    ; 7006 a705
        LDD    #$0000                   ; 7008 cc0000  x 속도 0
        STD    ,X                       ; 700B ed84
        INC    <<-$0E,X                 ; 700D 6c12
        RTS                             ; 700F 39

* 상태 3: 화면을 벗어날 때까지 계속 달린다.
lander_run
        JSR    anim1_update             ; 7010 bd6859  그림
        JMP    obj_add_speed            ; 7013 7e68cb  이동

* 적 목록의 유형 $17 ($A4E0), 발사대 B에서 나온다. 관찰: 제트팩을 멘 병사가 왼쪽으로 날다가 아래로 돌고, 그 뒤 오른쪽으로 달린다.
diver_update
        LDA    <<-$0E,X                 ; 7016 a612
        LSLA                            ; 7018 48
        LDU    #diver_state_table       ; 7019 ce7022
        JMP    [A,U]                    ; 701C 6ed6

* 유형 $17 의 상태들; -2와 -1(폭발)은 라벨 diver_state_table 앞에 있다. 상태 5(똑바로 계속)는 이 뱅크에서 설정되는 일이 없다.
        FDB    launch_explode           ; 701E
        FDB    launch_explode_start     ; 7020
diver_state_table
        FDB    diver_begin              ; 7022
        FDB    diver_fly                ; 7024
        FDB    diver_dive               ; 7026
        FDB    lander_settle            ; 7028
        FDB    diver_roll               ; 702A
        FDB    obj_add_speed            ; 702C

* 상태 0: 준비.
diver_begin
        INC    <<-$0E,X                 ; 702E 6c12
        LDD    #$80C0                   ; 7030 cc80c0  방향 0 = 왼쪽; 보임, 맞을 수 있음
        STA    <<-3,X                   ; 7033 a71d
        STB    <<-$10,X                 ; 7035 e710
        LDA    <<-$0C,X                 ; 7037 a614
        ADDA   #$28                     ; 7039 8b28  launch_new_enemy 가 놓은 곳보다 40 픽셀 더 왼쪽
        STA    <<-$0C,X                 ; 703B a714
        LDU    #diver_anim_fly          ; 703D ce70c8
        JSR    anim1_start              ; 7040 bd70f2
        JSR    obj_speed_dir16          ; 7043 bd6cf9
        BRA    obj_half_speed           ; 7046 2025  절반 속도

* 상태 1: y = $A0 이 될 때까지 왼쪽으로 난다.
diver_fly
        JSR    anim1_update             ; 7048 bd6859
        JSR    obj_add_speed            ; 704B bd68cb
        LDA    <<-$0C,X                 ; 704E a614
        CMPA   #$A0                     ; 7050 81a0  아직 덜 감
        BCS    b6_loc_7061              ; 7052 250d
        INC    <<-$0E,X                 ; 7054 6c12  상태 2

* 방향을 한 칸 더 아래로, 새 속도, 다음 회전까지 8프레임.
diver_turn
        BSR    diver_dir_next           ; 7056 8d0a
        JSR    obj_speed_dir16          ; 7058 bd6cf9
        BSR    obj_half_speed           ; 705B 8d10
        LDA    #$08                     ; 705D 8608  프레임 수
        STA    <<5,X                    ; 705F a705
b6_loc_7061
        RTS                             ; 7061 39

* 방향 + 1, 최대 4 = 똑바로 아래.
diver_dir_next
        INC    <<-3,X                   ; 7062 6c1d
        LDA    <<-3,X                   ; 7064 a61d
        CMPA   #$85                     ; 7066 8185  4를 넘음
        BCS    b6_loc_706C              ; 7068 2502
        DEC    <<-3,X                   ; 706A 6a1d  다시 4로
b6_loc_706C
        RTS                             ; 706C 39

* 두 속도를 모두 반으로 줄인다. 입력: X = 물체.
obj_half_speed
        LDD    <<-2,X                   ; 706D ec1e
        ASRA                            ; 706F 47  y
        RORB                            ; 7070 56
        STD    <<-2,X                   ; 7071 ed1e
        LDD    ,X                       ; 7073 ec84
        ASRA                            ; 7075 47  x
        RORB                            ; 7076 56
        STD    ,X                       ; 7077 ed84
        RTS                             ; 7079 39

* 상태 2: 바닥에 닿을 때까지 8프레임마다 아래로 돈다.
diver_dive
        JSR    anim1_update             ; 707A bd6859
        JSR    obj_add_speed            ; 707D bd68cb
        JSR    diver_tile_at_player     ; 7080 bd710d  여기서 찾은 타일은 쓰지 않음(없앤 검사의 무해한 흔적)
        LDA    <<-$0A,X                 ; 7083 a616
        CMPA   #$71                     ; 7085 8171  땅은 x = $72
        BHI    b6_loc_7090              ; 7087 2207
        DEC    <<5,X                    ; 7089 6a05
        BNE    b6_loc_708F              ; 708B 2602
        BSR    diver_turn               ; 708D 8dc7  다음 방향
b6_loc_708F
        RTS                             ; 708F 39
b6_loc_7090
        LDD    #$FF00                   ; 7090 ccff00  착지: 프레임당 1픽셀 오른쪽으로
        STD    <<-2,X                   ; 7093 ed1e
        CLR    <<-3,X                   ; 7095 6f1d  오른쪽을 봄
        JMP    lander_land              ; 7097 7e6fe9  상태 3

* 상태 4: 384 프레임 동안 달린 뒤 그림을 바꾸고 떠오른다.
diver_roll
        JSR    lander_run               ; 709A bd7010
        LDA    <frame_count             ; 709D 9618  한 프레임 걸러
        ANDA   #$01                     ; 709F 8401
        BNE    b6_loc_70B0              ; 70A1 260d
        DEC    <<5,X                    ; 70A3 6a05  192 단계, lander_settle 이 설정
        BNE    b6_loc_70B0              ; 70A5 2609
        LDA    #$B8                     ; 70A7 86b8  다른 그림
        STA    <<-8,X                   ; 70A9 a718
        LDD    #$FF80                   ; 70AB ccff80  프레임당 반 픽셀 위로
        STD    ,X                       ; 70AE ed84
b6_loc_70B0
        RTS                             ; 70B0 39

* 상태 -1, 유형 $16, $17: 파괴됨, 폭발을 시작한다.
launch_explode_start
        LDU    #launch_anim_explode     ; 70B1 ce681e
        JSR    anim1_start              ; 70B4 bd70f2
        LDA    #$20                     ; 70B7 8620  32프레임
        STA    <<5,X                    ; 70B9 a705
        DEC    <<-$0E,X                 ; 70BB 6a12  상태 -2
        RTS                             ; 70BD 39

* 상태 -2: 폭발, 그 뒤 자리가 빈다.
launch_explode
        JSR    anim1_update             ; 70BE bd6859
        DEC    <<5,X                    ; 70C1 6a05
        BNE    b6_loc_70C7              ; 70C3 2602
        CLR    <<-$10,X                 ; 70C5 6f10  비어 있음
b6_loc_70C7
        RTS                             ; 70C7 39

* 머리(속성, 색)가 있는 한 부분짜리 애니메이션; 항목: 코드, 프레임 수(b7 = 마지막, 뒤에 포인터). 비행 중인 유형 $17, 마지막 그림이 남는다.
diver_anim_fly
        FCB    $C8,$B3                  ; 70C8
        FCB    $7C,$18                  ; 70CA
        FCB    $B0,$18                  ; 70CC
        FCB    $B4,$18                  ; 70CE
        FCB    $B8,$18                  ; 70D0
        FCB    $BC,$18                  ; 70D2
diver_anim_fly_end
        FCB    $C0,$FF                  ; 70D4
        FDB    diver_anim_fly_end       ; 70D6

* 떨어지는 유형 $16, 마지막 그림이 남는다.
lander_anim_fall
        FCB    $C8,$B3                  ; 70D8
        FCB    $7C,$16                  ; 70DA
        FCB    $B0,$16                  ; 70DC
        FCB    $B4,$16                  ; 70DE
        FCB    $B8,$16                  ; 70E0
        FCB    $BC,$16                  ; 70E2
lander_anim_fall_end
        FCB    $C0,$FF                  ; 70E4
        FDB    lander_anim_fall_end     ; 70E6

* 바닥에 있는 두 유형, 반복한다.
lander_anim_ground
        FCB    $C8,$B3                  ; 70E8
lander_anim_ground_loop
        FCB    $C4,$06                  ; 70EA
        FCB    $C8,$06                  ; 70EC
        FCB    $CC,$86                  ; 70EE
        FDB    lander_anim_ground_loop  ; 70F0

* 머리가 있는 한 부분짜리 애니메이션을 시작한다. 입력: X = 물체, U = 데이터(속성, 색, 항목들).
anim1_start
        LEAU   <<2,U                    ; 70F2 3342  첫 항목
        STU    <<-6,X                   ; 70F4 ef1a
        LDA    #$0B                     ; 70F6 860b  +4 = $0B
        STA    <<4,X                    ; 70F8 a704
        LDA    <<-2,U                   ; 70FA a65e  속성
        STA    <<3,X                    ; 70FC a703
        LDA    <<1,U                    ; 70FE a641  프레임 수, b7 = 끝 표시
        ANDA   #$7F                     ; 7100 847f
        STA    <<-4,X                   ; 7102 a71c
        LDA    ,U                       ; 7104 a6c4  스프라이트 코드
        LDB    <<-1,U                   ; 7106 e65f  색, 팔레트 번호 0
        ANDB   #$0F                     ; 7108 c40f
        STD    <<-8,X                   ; 710A ed18
        RTS                             ; 710C 39

* 표적 플레이어가 x로 16 픽셀 안에 있을 때 물체 아래의 타일 종류. 입력: X = 물체, +9 = 표적. 출력: A = $4800 맵의 종류, 가깝지 않으면 0.
diver_tile_at_player
        LDA    <<-$0A,X                 ; 710D a616
        LDU    <<9,X                    ; 710F ee09  표적 플레이어
        SUBA   <<-$0A,U                 ; 7111 a056
        ADDA   #$10                     ; 7113 8b10
        CMPA   #$21                     ; 7115 8121
        BHI    b6_loc_713D              ; 7117 2224  높이가 다름
        LDA    <<-$0C,X                 ; 7119 a614
        ADDA   #$10                     ; 711B 8b10  물체의 가운데, y
        LDB    <<-$0A,X                 ; 711D e616
        ADDB   #$20                     ; 711F cb20  x
        LDU    #K2_WORK                 ; 7121 ce4800
        STD    <tmpa4                   ; 7124 dda4
        CLRA                            ; 7126 4f
        LDB    <scroll_y_next           ; 7127 d6bc  다음 프레임의 스크롤 y
        ADDB   <tmpa4                   ; 7129 dba4
        ANDB   #$F8                     ; 712B c4f8  행당 8픽셀 ...
        LSLB                            ; 712D 58  ... * 4 = 행당 타일 32 개
        ROLA                            ; 712E 49
        LSLB                            ; 712F 58
        ROLA                            ; 7130 49
        ANDA   #$03                     ; 7131 8403  맵은 32 행마다 처음으로 돌아감
        LEAU   D,U                      ; 7133 33cb
        LDB    <tmpa5                   ; 7135 d6a5
        LSRB                            ; 7137 54  x / 8 = 열
        LSRB                            ; 7138 54
        LSRB                            ; 7139 54
        LDA    B,U                      ; 713A a6c5  타일 종류
        RTS                             ; 713C 39
b6_loc_713D
        CLRA                            ; 713D 4f  A = 0: 아무것도 없음
        RTS                             ; 713E 39
