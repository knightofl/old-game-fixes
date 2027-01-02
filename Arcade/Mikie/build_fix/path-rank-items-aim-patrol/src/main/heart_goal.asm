* heart_goal.asm - $8C96 부터

* ---- count_room_visit: 새로 들어가는 방의 방문 횟수를 센다
* 방 0, 4, 5, 2만 센다. 첫 방문(1)에만 하트가 놓이고, 다시 들어오면 출구가 바로 열려 있다.
count_room_visit
        LDA    <stage                   ; 8C96 9671     방 0
        BNE    loc_8C9C                 ; 8C98 2602
        INC    <visits_room0            ; 8C9A 0c8d     방 0 방문 횟수
loc_8C9C
        CMPA   #$04                     ; 8C9C 8104     방 4
        BNE    loc_8CA2                 ; 8C9E 2602
        INC    <visits_stage4           ; 8CA0 0c8e     방 4 방문 횟수
loc_8CA2
        CMPA   #$05                     ; 8CA2 8105     방 5
        BNE    loc_8CA8                 ; 8CA4 2602
        INC    <visits_room5            ; 8CA6 0c8f     방 5 방문 횟수
loc_8CA8
        CMPA   #$02                     ; 8CA8 8102     방 2
        BNE    loc_8CAE                 ; 8CAA 2602
        INC    <visits_stage2           ; 8CAC 0c90     방 2 방문 횟수
loc_8CAE
        RTS                             ; 8CAE 39

* ---- hearts_update: 하트 획득 처리, 모두 모았는지 검사, 출구 열기
* 매 프레임 $C0D8에서 부른다. 새로 얻은 하트를 화면에서 지우고, 다 모았으면 보너스와 출구 점멸로 넘어간다.
hearts_update
        LDA    <stage                   ; 8CAF 9671     복도인 방 1과 3에는
        CMPA   #$01                     ; 8CB1 8101
        BEQ    loc_8CB9                 ; 8CB3 2704     방 1
        CMPA   #$03                     ; 8CB5 8103     모아야 할 하트가 없다
        BNE    loc_8CC8                 ; 8CB7 260f
loc_8CB9
        LDD    #$0000                   ; 8CB9 cc0000   획득 표시 8개를 계속 비워 둔다
        STD    item_taken               ; 8CBC fd28db   1-2번째
        STD    item_taken_2             ; 8CBF fd28dd   3-4번째
        STD    item_taken_4             ; 8CC2 fd28df   5-6번째
        STD    item_taken_6             ; 8CC5 fd28e1   7-8번째
loc_8CC8
        LDB    <visits_room0            ; 8CC8 d68d     방 0의 방문 횟수
        LDA    <stage                   ; 8CCA 9671
        BEQ    loc_8CE5                 ; 8CCC 2717     방 0이면 이 횟수로 판단
        LDB    <visits_stage4           ; 8CCE d68e     방 4의 방문 횟수
        CMPA   #$04                     ; 8CD0 8104
        BEQ    loc_8CE5                 ; 8CD2 2711     방 4
        LDB    <visits_room5            ; 8CD4 d68f     방 5의 방문 횟수
        CMPA   #$05                     ; 8CD6 8105
        BEQ    loc_8CE5                 ; 8CD8 270b     방 5
        LDB    <visits_stage2           ; 8CDA d690     방 2의 방문 횟수
        CMPA   #$02                     ; 8CDC 8102
        BEQ    loc_8CE5                 ; 8CDE 2705     방 2
        CMPA   #$06                     ; 8CE0 8106     방 6은 방문 횟수와 상관없이 하트가 있다
        BEQ    loc_8CEB                 ; 8CE2 2707     방 6
        RTS                             ; 8CE4 39       복도는 여기서 끝
loc_8CE5
        CMPB   #$01                     ; 8CE5 c101     첫 방문인가
        LBNE   loc_8E4D                 ; 8CE7 10260162 아니면 출구 처리로
loc_8CEB
        LDX    #heart_state             ; 8CEB 8e2f30   하트별 상태 배열
        LDA    <stage                   ; 8CEE 9671     방 5는 하트 수가 다르다
        CMPA   #$05                     ; 8CF0 8105
        BNE    loc_8D02                 ; 8CF2 260e
        LDA    #$07                     ; 8CF4 8607     두 번째 바퀴부터: 6개 검사
        STA    <tmp_51                  ; 8CF6 9751
        LDA    <loops_done              ; 8CF8 9683     지금까지 지난 라운드 수
        BNE    loc_8D06                 ; 8CFA 260a     두 번째 바퀴부터
        LDA    #$08                     ; 8CFC 8608     첫 바퀴: 7개 검사
        STA    <tmp_51                  ; 8CFE 9751
        BRA    loc_8D06                 ; 8D00 2004
loc_8D02
        LDA    #$09                     ; 8D02 8609     나머지 방: 8칸 검사
        STA    <tmp_51                  ; 8D04 9751
loc_8D06
        DEC    <tmp_51                  ; 8D06 0a51     다 보았는데 새로 얻은 것이 없으면
        BEQ    loc_8D1F                 ; 8D08 2715     새로 얻은 하트가 없다
        LDA    ,X+                      ; 8D0A a680     이 하트의 상태
        CMPA   #$01                     ; 8D0C 8101     방금 얻은 하트를 찾는다
        BNE    loc_8D06                 ; 8D0E 26f6
        INC    <<-1,X                   ; 8D10 6c1f     상태 2 = 처리 끝
        LDA    <tmp_51                  ; 8D12 9651     배열 뒤에서부터 센 번호
        LDY    #room0_floor_tiles       ; 8D14 108edb25 방 0에서 하트를 지우고 놓을 타일
        LDB    A,Y                      ; 8D18 e6a6
        STB    <tmp_50                  ; 8D1A d750     타일 번호 보관
        LBRA   heart_erase              ; 8D1C 160042   하트를 화면에서 지운다
loc_8D1F
        LDU    #heart_state             ; 8D1F ce2f30   모두 모았는지 센다
        CLR    <tmp_54                  ; 8D22 0f54     센 개수 (+1부터 시작)
        LDA    <loops_done              ; 8D24 9683     첫 바퀴만 하트 수가 적은 방이 있다
        BNE    loc_8D3C                 ; 8D26 2614
        LDA    <stage                   ; 8D28 9671     방 0
        BNE    loc_8D32                 ; 8D2A 2606
        LDA    #$06                     ; 8D2C 8606     첫 바퀴의 방 0: 5개 (목표 = 개수 + 1)
        STA    <want_dir_h              ; 8D2E 9756     $2956에 목표값을 둔다
        BRA    loc_8D40                 ; 8D30 200e
loc_8D32
        CMPA   #$04                     ; 8D32 8104     방 4
        BNE    loc_8D3C                 ; 8D34 2606
        LDA    #$07                     ; 8D36 8607     첫 바퀴의 방 4: 6개
        STA    <want_dir_h              ; 8D38 9756     $2956에 목표값을 둔다
        BRA    loc_8D40                 ; 8D3A 2004
loc_8D3C
        LDA    #$09                     ; 8D3C 8609     그 밖에는 8개
        STA    <want_dir_h              ; 8D3E 9756     $2956에 목표값을 둔다
loc_8D40
        STA    heart_goal               ; 8D40 b731f6   남은 개수 비교($9710)에 쓰는 목표값
        LDA    #$09                     ; 8D43 8609     배열은 8칸
        STA    <tmp_55                  ; 8D45 9755     배열을 훑을 남은 칸
loc_8D47
        INC    <tmp_54                  ; 8D47 0c54     얻은 하트 하나를 센다
        LDA    <tmp_54                  ; 8D49 9654
        STA    rank_row                 ; 8D4B b731f5   지금까지 센 값 ($9710이 하나 남았는지 볼 때 쓴다)
loc_8D4E
        LDA    <tmp_54                  ; 8D4E 9654     목표에 이르렀나
        CMPA   <want_dir_h              ; 8D50 9156
        LBEQ   hearts_complete          ; 8D52 1027011e 다 모았다: 완성 연출로
        DEC    <tmp_55                  ; 8D56 0a55     배열 끝
        BEQ    loc_8D60                 ; 8D58 2706     아직 다 모으지 못했다
        LDA    ,U+                      ; 8D5A a6c0     0이 아니면 얻은 하트
        BNE    loc_8D47                 ; 8D5C 26e9
        BRA    loc_8D4E                 ; 8D5E 20ee     안 얻은 하트는 세지 않고 다음으로
loc_8D60
        RTS                             ; 8D60 39

* 방금 얻은 하트를 배경에서 지운다. 방 4는 하트가 배경에 그려져 있지 않아 건너뛴다.
heart_erase
        LDA    <stage                   ; 8D61 9671     방 4는
        CMPA   #$04                     ; 8D63 8104
        BEQ    letter_update            ; 8D65 2718     지울 배경이 없다
        LDD    heart_vram_ofs           ; 8D67 fc28c2   하트의 화면 위치
        ADDD   #$3C00                   ; 8D6A c33c00   VRAM 시작 주소를 더한다
        TFR    D,U                      ; 8D6D 1f03
        LDA    #$6A                     ; 8D6F 866a     기본은 빈 바닥 타일 $6A
        LDB    <stage                   ; 8D71 d671
        BNE    loc_8D77                 ; 8D73 2602     방 0만 자리마다 바닥 무늬가 다르다
        LDA    <tmp_50                  ; 8D75 9650     하트 번호에 맞는 타일
loc_8D77
        STA    ,U                       ; 8D77 a7c4     하트 자리를 바닥으로 바꾼다
        LDA    #$E0                     ; 8D79 86e0     바닥 색 속성
        STA    >-$400,U                 ; 8D7B a7c9fc00 색도 함께

* ---- letter_update: 하트가 표시판까지 날아오면 글자를 하나 쓴다
* 글자는 방마다 다르다(방 0 첫 바퀴 "OPEN!"). $A719에서도 뛰어온다.
letter_update
        LDA    letter_req               ; 8D7F b628e6   하트가 표시판에 닿았나
        BNE    loc_8D85                 ; 8D82 2601     닿지 않았으면 여기서 끝
        RTS                             ; 8D84 39
loc_8D85
        LDA    letter_started           ; 8D85 b628c8   이미 쓰기 시작했으면 이어서 쓴다
        LBNE   loc_8E0A                 ; 8D88 1026007e 이미 정해진 위치에 이어서 쓴다
        LDU    #vram_letters5           ; 8D8C ce3ddd   글자 5칸짜리의 시작 위치
        STU    letter_vram              ; 8D8F ff28c6
        LDA    <loops_done              ; 8D92 9683     두 번째 바퀴부터는 모두 9칸짜리
        BNE    loc_8DA6                 ; 8D94 2610
        LDA    <stage                   ; 8D96 9671     첫 바퀴의 방 0은 5칸
        BEQ    loc_8DAC                 ; 8D98 2712
        CMPA   #$04                     ; 8D9A 8104     첫 바퀴의 방 4는
        BNE    loc_8DA6                 ; 8D9C 2608
        LDU    #vram_letters6           ; 8D9E ce3dbd   7칸짜리
        STU    letter_vram              ; 8DA1 ff28c6
        BRA    loc_8DAC                 ; 8DA4 2006
loc_8DA6
        LDU    #vram_letters8           ; 8DA6 ce3d9d   그 밖에는 9칸짜리
        STU    letter_vram              ; 8DA9 ff28c6
loc_8DAC
        INC    letter_started           ; 8DAC 7c28c8   시작 위치를 정했다고 표시
        LDA    #$64                     ; 8DAF 8664     첫 하트가 날아갈 X좌표
        STA    letter_x                 ; 8DB1 b728cd
        LDA    <stage                   ; 8DB4 9671     방별 글자 데이터 고르기
        CMPA   #$00                     ; 8DB6 8100
        BNE    loc_8DC6                 ; 8DB8 260c
        LDX    #letters0_first          ; 8DBA 8edb36   방 0 첫 바퀴 "OPEN!"
        LDB    <loops_done              ; 8DBD d683
        BEQ    loc_8DC4                 ; 8DBF 2703     첫 바퀴면 그대로
        LDX    #letters0_next           ; 8DC1 8edb7c   이후 "DOOR OPEN"
loc_8DC4
        BRA    loc_8E07                 ; 8DC4 2041
loc_8DC6
        CMPA   #$04                     ; 8DC6 8104     방 4
        BNE    loc_8DD6                 ; 8DC8 260c
        LDX    #letters4_first          ; 8DCA 8edb40   첫 바퀴 "GET ON!"
        LDB    <loops_done              ; 8DCD d683
        BEQ    loc_8DD4                 ; 8DCF 2703     첫 바퀴면 그대로
        LDX    #letters4_next           ; 8DD1 8edb8c   이후 "I DIG YOU"
loc_8DD4
        BRA    loc_8E07                 ; 8DD4 2031
loc_8DD6
        CMPA   #$05                     ; 8DD6 8105     방 5
        BNE    loc_8DE6                 ; 8DD8 260c
        LDX    #letters5_first          ; 8DDA 8edb4c   첫 바퀴 "HOLD ON!!"
        LDB    <loops_done              ; 8DDD d683
        BEQ    loc_8DE4                 ; 8DDF 2703     첫 바퀴면 그대로
        LDX    #letters5_next           ; 8DE1 8edb9c   이후 "LOOK OUT!"
loc_8DE4
        BRA    loc_8E07                 ; 8DE4 2021
loc_8DE6
        CMPA   #$02                     ; 8DE6 8102     방 2
        BNE    loc_8DF6                 ; 8DE8 260c
        LDX    #letters2_first          ; 8DEA 8edb5c   첫 바퀴 "HURRY UP!"
        LDB    <loops_done              ; 8DED d683
        BEQ    loc_8DF4                 ; 8DEF 2703     첫 바퀴면 그대로
        LDX    #letters2_next           ; 8DF1 8edbac   이후 "RIGHT ON!"
loc_8DF4
        BRA    loc_8E07                 ; 8DF4 2011
loc_8DF6
        CMPA   #$06                     ; 8DF6 8106     방 6
        BNE    loc_8E06                 ; 8DF8 260c     복도에는 표시판 글자가 없다
        LDX    #letters6_first          ; 8DFA 8edb6c   첫 바퀴 "LET'S GO!"
        LDB    <loops_done              ; 8DFD d683
        BEQ    loc_8E04                 ; 8DFF 2703     첫 바퀴면 그대로
        LDX    #letters6_next           ; 8E01 8edbbc   이후 "MY DEAR!!"
loc_8E04
        BRA    loc_8E07                 ; 8E04 2001
loc_8E06
        RTS                             ; 8E06 39
loc_8E07
        STX    letter_ptr               ; 8E07 bf28e4   다음에 쓸 글자 위치
loc_8E0A
        LDA    #$D0                     ; 8E0A 86d0     보통 글자 색
        STA    <tmp_51                  ; 8E0C 9751
        LDA    pickup_match             ; 8E0E b628c0   번쩍이는 하트를 얻었나 ($9E54, $9F14)
        BEQ    loc_8E17                 ; 8E11 2704
        LDA    #$DD                     ; 8E13 86dd     그때는 색 $DD로 쓴다
        STA    <tmp_51                  ; 8E15 9751
loc_8E17
        JSR    snd_letter               ; 8E17 bdbd78   글자 소리 (명령 $1E)
        LDA    #$02                     ; 8E1A 8602     한 번에 두 칸
        STA    <tmp_50                  ; 8E1C 9750
        LDU    letter_vram              ; 8E1E fe28c6   쓸 자리
        LDX    letter_ptr               ; 8E21 be28e4   이번 하트의 글자 두 칸
loc_8E24
        LDA    ,X+                      ; 8E24 a680     글자 타일
        STA    ,U                       ; 8E26 a7c4     VRAM에 글자
        LDA    <tmp_51                  ; 8E28 9651     글자 색
        STA    >-$400,U                 ; 8E2A a7c9fc00 색 RAM에 색
        LEAU   <$20,U                   ; 8E2E 33c820   오른쪽 칸
        DEC    <tmp_50                  ; 8E31 0a50
        BNE    loc_8E24                 ; 8E33 26ef
        LEAU   <-$20,U                  ; 8E35 33c8e0   다음에는 둘째 칸부터 덮어쓴다 (한 하트에 한 칸씩 늘어난다)
        STU    letter_vram              ; 8E38 ff28c6   다음 하트의 자리
        STX    letter_ptr               ; 8E3B bf28e4   다음 하트의 글자
        LDA    letter_x                 ; 8E3E b628cd   다음 하트의 목표는
        ADDA   #$08                     ; 8E41 8b08     8픽셀 오른쪽
        STA    letter_x                 ; 8E43 b728cd
        CLR    letter_req               ; 8E46 7f28e6   요청 처리 끝
        CLR    pickup_match             ; 8E49 7f28c0   번쩍이는 하트 표시도 지운다
        RTS                             ; 8E4C 39
loc_8E4D
        LDB    <visits_room0            ; 8E4D d68d     첫 방문이 아닐 때: 다시 방문 횟수를 고른다
        LDA    <stage                   ; 8E4F 9671
        CMPA   #$00                     ; 8E51 8100
        BEQ    loc_8E68                 ; 8E53 2713     방 0
        LDB    <visits_stage4           ; 8E55 d68e     방 4의 방문 횟수
        CMPA   #$04                     ; 8E57 8104
        BEQ    loc_8E68                 ; 8E59 270d     방 4
        LDB    <visits_room5            ; 8E5B d68f     방 5의 방문 횟수
        CMPA   #$05                     ; 8E5D 8105
        BEQ    loc_8E68                 ; 8E5F 2707     방 5
        LDB    <visits_stage2           ; 8E61 d690     방 2의 방문 횟수
        CMPA   #$02                     ; 8E63 8102
        BEQ    loc_8E68                 ; 8E65 2701     방 2
        RTS                             ; 8E67 39       그 밖의 방은 할 일이 없다
loc_8E68
        CMPB   #$00                     ; 8E68 c100     0번이면 완성 연출 쪽 (보통은 들어올 때 1 이상이 된다)
        BEQ    hearts_complete          ; 8E6A 2708
        LDA    #$01                     ; 8E6C 8601     두 번째 방문부터는 출구가 처음부터 열려 있다
        STA    exit_open                ; 8E6E b731fd   나갈 수 있음 표시
        LBRA   exit_sign_blink          ; 8E71 1600c7   출구 표지 점멸

* 하트를 모두 모은 뒤의 연출. 모두 번쩍일 때 얻었으면 200점씩 25번(5000점)을 더한다.
hearts_complete
        LDA    clear_snd_done           ; 8E74 b628d6   0일 때 0을 넣는 의미 없는 코드
        BNE    loc_8E7C                 ; 8E77 2603
        CLR    clear_snd_done           ; 8E79 7f28d6
loc_8E7C
        LDB    #$D0                     ; 8E7C c6d0     기본 색
        STB    <tmp_52                  ; 8E7E d752
        LDA    <frame_lo                ; 8E80 9622     8프레임마다 번갈아
        ANDA   #$08                     ; 8E82 8408
        BNE    loc_8E8A                 ; 8E84 2604
        LDB    #$DD                     ; 8E86 c6dd     밝은 색
        STB    <tmp_52                  ; 8E88 d752
loc_8E8A
        LDA    <loops_done              ; 8E8A 9683     이 방의 하트 수를 정한다
        BNE    loc_8E9E                 ; 8E8C 2610     두 번째 바퀴부터는 모두 8개
        LDB    #$05                     ; 8E8E c605     첫 바퀴의 방 0: 5개
        STB    <tmp_53                  ; 8E90 d753
        LDA    <stage                   ; 8E92 9671
        BEQ    loc_8EA2                 ; 8E94 270c
        LDB    #$06                     ; 8E96 c606     첫 바퀴의 방 4: 6개
        STB    <tmp_53                  ; 8E98 d753
        CMPA   #$04                     ; 8E9A 8104
        BEQ    loc_8EA2                 ; 8E9C 2704
loc_8E9E
        LDB    #$08                     ; 8E9E c608     그 밖에는 8개
        STB    <tmp_53                  ; 8EA0 d753
loc_8EA2
        LDA    bonus_hearts             ; 8EA2 b628c1   번쩍일 때 얻은 하트 수
        CMPA   <tmp_53                  ; 8EA5 9153     전부 번쩍일 때 얻었나
        BEQ    loc_8ED4                 ; 8EA7 272b     보너스를 준다
        LDA    #$01                     ; 8EA9 8601     보너스 없음: 바로 출구를 연다
        STA    exit_open                ; 8EAB b731fd   나갈 수 있음 표시
        LDA    clear_snd_done           ; 8EAE b628d6   완성 소리는 한 번만
        BNE    loc_8EB9                 ; 8EB1 2606
        JSR    snd_exit_open            ; 8EB3 bdbd69   완성 소리 (명령 $1B)
        INC    clear_snd_done           ; 8EB6 7c28d6   소리를 냈다고 표시
loc_8EB9
        LDU    #vram_letters8           ; 8EB9 ce3d9d   표시판의 글자 9칸
        LDA    #$09                     ; 8EBC 8609     9칸
        STA    <tmp_50                  ; 8EBE 9750
loc_8EC0
        LDB    <tmp_52                  ; 8EC0 d652     글자 색만 점멸시킨다
        STB    >-$400,U                 ; 8EC2 e7c9fc00 색 RAM
        LEAU   <$20,U                   ; 8EC6 33c820   오른쪽 칸
        DEC    <tmp_50                  ; 8EC9 0a50
        BNE    loc_8EC0                 ; 8ECB 26f3
        LDA    #$01                     ; 8ECD 8601     출구 표지 점멸 허용
        STA    heart_bonus_done         ; 8ECF b728d7
        BRA    loc_8F35                 ; 8ED2 2061
loc_8ED4
        LDA    clear_bonus_tick         ; 8ED4 b628c4   보너스를 다 더했나
        CMPA   #$1E                     ; 8ED7 811e
        BEQ    loc_8EFC                 ; 8ED9 2721     다 더했으면 점멸만
        LDA    <frame_lo                ; 8EDB 9622     4프레임마다 한 번
        ANDA   #$03                     ; 8EDD 8403
        BNE    loc_8EFC                 ; 8EDF 261b     이번 프레임은 쉰다
        INC    clear_bonus_tick         ; 8EE1 7c28c4   더한 횟수
        LDA    clear_bonus_tick         ; 8EE4 b628c4
        CMPA   #$19                     ; 8EE7 8119     25번 = 5000점
        BNE    loc_8EF3                 ; 8EE9 2608     아직 25번이 안 되었다
        LDA    #$1E                     ; 8EEB 861e     $1E = 끝
        STA    clear_bonus_tick         ; 8EED b728c4
        STA    heart_bonus_done         ; 8EF0 b728d7   이제 출구 표지를 점멸시킨다
loc_8EF3
        LDD    #$0401                   ; 8EF3 cc0401   작업 4, 인자 1 = 200점 더하기
        JSR    post_task                ; 8EF6 bd665c   점수를 더한다
        JSR    snd_letter               ; 8EF9 bdbd78   점수 올라가는 소리
loc_8EFC
        LDU    #scr_box_bottom          ; 8EFC ce3d7c   표시판 전체
        LDA    #$0B                     ; 8EFF 860b     가로 11칸
        STA    <tmp_50                  ; 8F01 9750
loc_8F03
        LDA    #$03                     ; 8F03 8603     세로 3칸
        STA    <tmp_51                  ; 8F05 9751
loc_8F07
        LDB    <tmp_52                  ; 8F07 d652     테두리까지 함께 점멸
        STB    >-$400,U                 ; 8F09 e7c9fc00 색 RAM
        LEAU   <<1,U                    ; 8F0D 3341     한 칸 위
        DEC    <tmp_51                  ; 8F0F 0a51
        BNE    loc_8F07                 ; 8F11 26f4
        LEAU   <$1D,U                   ; 8F13 33c81d   다음 세로줄
        DEC    <tmp_50                  ; 8F16 0a50
        BNE    loc_8F03                 ; 8F18 26e9
        LDU    #vram_bonus_text         ; 8F1A ce3d92   표시판 아래의 보너스 글자
        LDX    #bonus_text_tiles        ; 8F1D 8edb2e   8칸짜리 그림 타일
        LDA    #$08                     ; 8F20 8608     8칸
        STA    <tmp_50                  ; 8F22 9750
loc_8F24
        LDB    ,X+                      ; 8F24 e680     타일
        STB    ,U                       ; 8F26 e7c4
        LDB    <tmp_52                  ; 8F28 d652     같은 색으로 점멸
        STB    >-$400,U                 ; 8F2A e7c9fc00
        LEAU   <$20,U                   ; 8F2E 33c820   오른쪽 칸
        DEC    <tmp_50                  ; 8F31 0a50
        BNE    loc_8F24                 ; 8F33 26ef
loc_8F35
        LDA    heart_bonus_done         ; 8F35 b628d7   연출이 끝나야 출구로
        BNE    exit_sign_blink          ; 8F38 2601     연출이 끝났다
        RTS                             ; 8F3A 39

* ---- exit_sign_blink: 나갈 수 있는 출구 위의 표지를 점멸시킨다
* 방 6에는 없다. 라운드(loops_done 아래 2비트)마다 정해진 한 방만 오른쪽 출구, 나머지는 왼쪽 출구다.
exit_sign_blink
        LDA    #$01                     ; 8F3B 8601     이제 방에서 나갈 수 있다
        STA    exit_open                ; 8F3D b731fd
        LDA    <stage                   ; 8F40 9671     방 6은 출구 표지가 없다
        CMPA   #$06                     ; 8F42 8106
        BEQ    loc_8F68                 ; 8F44 2722
        LDB    #$05                     ; 8F46 c605     라운드 0: 방 5가 오른쪽 출구
        STB    <tmp_50                  ; 8F48 d750
        LDA    <loops_done              ; 8F4A 9683     네 라운드가 한 바퀴
        ANDA   #$03                     ; 8F4C 8403
        BEQ    loc_8F69                 ; 8F4E 2719     라운드 0
        LDB    #$05                     ; 8F50 c605     라운드 1: 방 5
        STB    <tmp_50                  ; 8F52 d750
        CMPA   #$01                     ; 8F54 8101     라운드 1
        BEQ    loc_8F69                 ; 8F56 2711
        LDB    #$04                     ; 8F58 c604     라운드 2: 방 4
        STB    <tmp_50                  ; 8F5A d750
        CMPA   #$02                     ; 8F5C 8102     라운드 2
        BEQ    loc_8F69                 ; 8F5E 2709
        LDB    #$00                     ; 8F60 c600     라운드 3: 방 0
        STB    <tmp_50                  ; 8F62 d750
        CMPA   #$03                     ; 8F64 8103     라운드 3
        BEQ    loc_8F69                 ; 8F66 2701
loc_8F68
        RTS                             ; 8F68 39
loc_8F69
        LDU    #vram_exit_right         ; 8F69 ce3eda   오른쪽 출구 위
        LDX    #exit_right_tiles        ; 8F6C 8edbd2   오른쪽 출구 표지 타일
        LDA    <stage                   ; 8F6F 9671     이 방이 오른쪽 출구 방인가
        CMPA   <tmp_50                  ; 8F71 9150
        BEQ    loc_8F7B                 ; 8F73 2706     오른쪽 출구를 그대로 쓴다
        LDU    #vram_exit_left          ; 8F75 ce3cfa   왼쪽 출구 위
        LDX    #exit_left_tiles         ; 8F78 8edbcc   왼쪽 출구 표지 타일
loc_8F7B
        LDA    #$C0                     ; 8F7B 86c0     기본 색
        STA    <tmp_53                  ; 8F7D 9753
        LDA    <frame_lo                ; 8F7F 9622     8프레임마다 번갈아
        ANDA   #$08                     ; 8F81 8408
        BEQ    loc_8F89                 ; 8F83 2704
        LDA    #$C4                     ; 8F85 86c4     밝은 색
        STA    <tmp_53                  ; 8F87 9753
loc_8F89
        LDA    #$03                     ; 8F89 8603     가로 3칸
        STA    <tmp_50                  ; 8F8B 9750
loc_8F8D
        LDA    #$02                     ; 8F8D 8602     세로 2칸
        STA    <tmp_52                  ; 8F8F 9752
loc_8F91
        LDA    ,X+                      ; 8F91 a680     표지 타일
        STA    ,U                       ; 8F93 a7c4
        LDA    <tmp_53                  ; 8F95 9653     점멸 색
        STA    >-$400,U                 ; 8F97 a7c9fc00 색 RAM
        LEAU   <<1,U                    ; 8F9B 3341     한 칸 위
        DEC    <tmp_52                  ; 8F9D 0a52
        BNE    loc_8F91                 ; 8F9F 26f0
        LEAU   <$1E,U                   ; 8FA1 33c81e   다음 세로줄
        DEC    <tmp_50                  ; 8FA4 0a50
        BNE    loc_8F8D                 ; 8FA6 26e5
        RTS                             ; 8FA8 39

* ---- hall_arrow_blink: 복도(방 1, 3)에서 꺾인 네 칸을 차례로 밝힌다
* 8프레임마다 밝은 칸이 하나씩 옮겨 간다. 갈 방향을 알리는 표시로 보인다. 타일은 두고 색 RAM만 바꾼다.
hall_arrow_blink
        CLR    <tmp_53                  ; 8FA9 0f53     0 = 방 3의 모양, 1 = 방 1의 모양
        LDA    <stage                   ; 8FAB 9671     방 3
        CMPA   #$03                     ; 8FAD 8103
        BEQ    loc_8FBE                 ; 8FAF 270d
        CMPA   #$01                     ; 8FB1 8101     방 1
        BNE    loc_8FC8                 ; 8FB3 2613
        LDU    #vram_arrow1             ; 8FB5 ce3c8e   방 1의 표시 위치
        LDA    #$01                     ; 8FB8 8601     방 1의 모양
        STA    <tmp_53                  ; 8FBA 9753     방 1의 모양으로 그린다
        BRA    loc_8FC1                 ; 8FBC 2003
loc_8FBE
        LDU    #vram_arrow3             ; 8FBE ce3f38   방 3의 표시 위치
loc_8FC1
        LDA    <frame_lo                ; 8FC1 9622     프레임 번호의 아래 3비트가 0일 때만
        LSLA                            ; 8FC3 48
        ANDA   #$0E                     ; 8FC4 840e     8프레임마다 한 번
        BEQ    loc_8FC9                 ; 8FC6 2701     이번 프레임에 칸을 옮긴다
loc_8FC8
        RTS                             ; 8FC8 39
loc_8FC9
        INC    arrow_phase              ; 8FC9 7c28cb   다음 칸으로
        LDA    arrow_phase              ; 8FCC b628cb   1-4 가운데 어느 단계인가
        CMPA   #$01                     ; 8FCF 8101     첫째 칸
        BEQ    loc_8FE0                 ; 8FD1 270d
        CMPA   #$02                     ; 8FD3 8102     둘째 칸
        BEQ    loc_8FEC                 ; 8FD5 2715
        CMPA   #$03                     ; 8FD7 8103     셋째 칸
        BEQ    loc_8FF8                 ; 8FD9 271d
        CMPA   #$04                     ; 8FDB 8104     넷째 칸
        BEQ    loc_9004                 ; 8FDD 2725
        RTS                             ; 8FDF 39
loc_8FE0
        LDX    #arrow1_attr1            ; 8FE0 8edbe8   방 1, 단계 1의 색
        LDA    <tmp_53                  ; 8FE3 9653     방 1이면 그대로
        BNE    loc_9014                 ; 8FE5 262d
        LDX    #arrow3_attr1            ; 8FE7 8edbd8   방 3, 단계 1의 색
        BRA    loc_9014                 ; 8FEA 2028
loc_8FEC
        LDX    #arrow1_attr2            ; 8FEC 8edbec   방 1, 단계 2의 색
        LDA    <tmp_53                  ; 8FEF 9653     방 1이면 그대로
        BNE    loc_9014                 ; 8FF1 2621
        LDX    #arrow3_attr2            ; 8FF3 8edbdc   방 3, 단계 2의 색
        BRA    loc_9014                 ; 8FF6 201c
loc_8FF8
        LDX    #arrow1_attr3            ; 8FF8 8edbf0   방 1, 단계 3의 색
        LDA    <tmp_53                  ; 8FFB 9653     방 1이면 그대로
        BNE    loc_9014                 ; 8FFD 2615
        LDX    #arrow3_attr3            ; 8FFF 8edbe0   방 3, 단계 3의 색
        BRA    loc_9014                 ; 9002 2010
loc_9004
        LDX    #arrow1_attr4            ; 9004 8edbf4   방 1, 단계 4의 색
        CLR    arrow_phase              ; 9007 7f28cb   처음 단계로 되돌린다
        LDA    <tmp_53                  ; 900A 9653     방 1이면 그대로
        BNE    loc_9014                 ; 900C 2606
        LDX    #arrow3_attr4            ; 900E 8edbe4   방 3, 단계 4의 색
        CLR    arrow_phase              ; 9011 7f28cb   이미 지웠으므로 불필요한 중복
loc_9014
        LDA    #$02                     ; 9014 8602     줄 수
        STA    <tmp_50                  ; 9016 9750
        LDA    #$03                     ; 9018 8603     방 3: 첫 줄은 가로 3칸
        STA    <tmp_52                  ; 901A 9752
        LDA    <tmp_53                  ; 901C 9653     방 1은 모양이 다르다
        BNE    loc_9037                 ; 901E 2617
loc_9020
        LDA    ,X+                      ; 9020 a680     색 속성
        STA    >-$400,U                 ; 9022 a7c9fc00 색 RAM
        LEAU   <$20,U                   ; 9026 33c820   오른쪽 칸
        DEC    <tmp_52                  ; 9029 0a52
        BNE    loc_9020                 ; 902B 26f3
        LEAU   <-$21,U                  ; 902D 33c8df   셋째 칸 바로 아래로
        INC    <tmp_52                  ; 9030 0c52     둘째 줄은 한 칸
        DEC    <tmp_50                  ; 9032 0a50     둘째 줄까지
        BNE    loc_9020                 ; 9034 26ea
        RTS                             ; 9036 39
loc_9037
        LDA    #$02                     ; 9037 8602     방 1: 첫 줄은 세로 2칸
        STA    <tmp_52                  ; 9039 9752
loc_903B
        LDA    ,X+                      ; 903B a680     색 속성
        STA    >-$400,U                 ; 903D a7c9fc00 색 RAM
        LEAU   <<1,U                    ; 9041 3341     한 칸 위
        DEC    <tmp_52                  ; 9043 0a52
        BNE    loc_903B                 ; 9045 26f4
        LEAU   <$1F,U                   ; 9047 33c81f   오른쪽 줄로
        INC    <tmp_52                  ; 904A 0c52     둘째 줄은 한 칸
        DEC    <tmp_50                  ; 904C 0a50     둘째 줄까지
        BNE    loc_903B                 ; 904E 26eb
        LDA    ,X                       ; 9050 a684     마지막 넷째 칸
        STA    >-$400,U                 ; 9052 a7c9fc00 색 RAM
        RTS                             ; 9056 39
