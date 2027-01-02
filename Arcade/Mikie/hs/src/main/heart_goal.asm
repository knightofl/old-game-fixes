* heart_goal.asm - $8C8D 부터

* ---- count_room_visit: 새로 들어가는 방의 방문 횟수를 센다
* 방 0, 4, 5, 2만 센다. 첫 방문(1)에만 하트가 놓이고, 다시 들어오면 출구가 바로 열려 있다.
count_room_visit
        LDA    <stage                   ; 8C8D 9671     방 0
        BNE    loc_8C93                 ; 8C8F 2602
        INC    <visits_room0            ; 8C91 0c8d     방 0 방문 횟수
loc_8C93
        CMPA   #$04                     ; 8C93 8104     방 4
        BNE    loc_8C99                 ; 8C95 2602
        INC    <visits_stage4           ; 8C97 0c8e     방 4 방문 횟수
loc_8C99
        CMPA   #$05                     ; 8C99 8105     방 5
        BNE    loc_8C9F                 ; 8C9B 2602
        INC    <visits_room5            ; 8C9D 0c8f     방 5 방문 횟수
loc_8C9F
        CMPA   #$02                     ; 8C9F 8102     방 2
        BNE    loc_8CA5                 ; 8CA1 2602
        INC    <visits_stage2           ; 8CA3 0c90     방 2 방문 횟수
loc_8CA5
        RTS                             ; 8CA5 39

* ---- hearts_update: 하트 획득 처리, 모두 모았는지 검사, 출구 열기
* 매 프레임 $BFD1에서 부른다. 새로 얻은 하트를 화면에서 지우고, 다 모았으면 보너스와 출구 점멸로 넘어간다.
hearts_update
        LDA    <stage                   ; 8CA6 9671     복도인 방 1과 3에는
        CMPA   #$01                     ; 8CA8 8101
        BEQ    loc_8CB0                 ; 8CAA 2704     방 1
        CMPA   #$03                     ; 8CAC 8103     모아야 할 하트가 없다
        BNE    loc_8CBF                 ; 8CAE 260f
loc_8CB0
        LDD    #$0000                   ; 8CB0 cc0000   획득 표시 8개를 계속 비워 둔다
        STD    item_taken               ; 8CB3 fd28db   1-2번째
        STD    item_taken_2             ; 8CB6 fd28dd   3-4번째
        STD    item_taken_4             ; 8CB9 fd28df   5-6번째
        STD    item_taken_6             ; 8CBC fd28e1   7-8번째
loc_8CBF
        LDB    <visits_room0            ; 8CBF d68d     방 0의 방문 횟수
        LDA    <stage                   ; 8CC1 9671
        BEQ    loc_8CDC                 ; 8CC3 2717     방 0이면 이 횟수로 판단
        LDB    <visits_stage4           ; 8CC5 d68e     방 4의 방문 횟수
        CMPA   #$04                     ; 8CC7 8104
        BEQ    loc_8CDC                 ; 8CC9 2711     방 4
        LDB    <visits_room5            ; 8CCB d68f     방 5의 방문 횟수
        CMPA   #$05                     ; 8CCD 8105
        BEQ    loc_8CDC                 ; 8CCF 270b     방 5
        LDB    <visits_stage2           ; 8CD1 d690     방 2의 방문 횟수
        CMPA   #$02                     ; 8CD3 8102
        BEQ    loc_8CDC                 ; 8CD5 2705     방 2
        CMPA   #$06                     ; 8CD7 8106     방 6은 방문 횟수와 상관없이 하트가 있다
        BEQ    loc_8CE2                 ; 8CD9 2707     방 6
        RTS                             ; 8CDB 39       복도는 여기서 끝
loc_8CDC
        CMPB   #$01                     ; 8CDC c101     첫 방문인가
        LBNE   loc_8E44                 ; 8CDE 10260162 아니면 출구 처리로
loc_8CE2
        LDX    #heart_state             ; 8CE2 8e2f30   하트별 상태 배열
        LDA    <stage                   ; 8CE5 9671     방 5는 하트 수가 다르다
        CMPA   #$05                     ; 8CE7 8105
        BNE    loc_8CF9                 ; 8CE9 260e
        LDA    #$07                     ; 8CEB 8607     두 번째 바퀴부터: 6개 검사
        STA    <tmp_51                  ; 8CED 9751
        LDA    <loops_done              ; 8CEF 9683     지금까지 지난 라운드 수
        BNE    loc_8CFD                 ; 8CF1 260a     두 번째 바퀴부터
        LDA    #$08                     ; 8CF3 8608     첫 바퀴: 7개 검사
        STA    <tmp_51                  ; 8CF5 9751
        BRA    loc_8CFD                 ; 8CF7 2004
loc_8CF9
        LDA    #$09                     ; 8CF9 8609     나머지 방: 8칸 검사
        STA    <tmp_51                  ; 8CFB 9751
loc_8CFD
        DEC    <tmp_51                  ; 8CFD 0a51     다 보았는데 새로 얻은 것이 없으면
        BEQ    loc_8D16                 ; 8CFF 2715     새로 얻은 하트가 없다
        LDA    ,X+                      ; 8D01 a680     이 하트의 상태
        CMPA   #$01                     ; 8D03 8101     방금 얻은 하트를 찾는다
        BNE    loc_8CFD                 ; 8D05 26f6
        INC    <<-1,X                   ; 8D07 6c1f     상태 2 = 처리 끝
        LDA    <tmp_51                  ; 8D09 9651     배열 뒤에서부터 센 번호
        LDY    #room0_floor_tiles       ; 8D0B 108ed9a7 방 0에서 하트를 지우고 놓을 타일
        LDB    A,Y                      ; 8D0F e6a6
        STB    <tmp_50                  ; 8D11 d750     타일 번호 보관
        LBRA   heart_erase              ; 8D13 160042   하트를 화면에서 지운다
loc_8D16
        LDU    #heart_state             ; 8D16 ce2f30   모두 모았는지 센다
        CLR    <tmp_54                  ; 8D19 0f54     센 개수 (+1부터 시작)
        LDA    <loops_done              ; 8D1B 9683     첫 바퀴만 하트 수가 적은 방이 있다
        BNE    loc_8D33                 ; 8D1D 2614
        LDA    <stage                   ; 8D1F 9671     방 0
        BNE    loc_8D29                 ; 8D21 2606
        LDA    #$06                     ; 8D23 8606     첫 바퀴의 방 0: 5개 (목표 = 개수 + 1)
        STA    <want_dir_h              ; 8D25 9756     $2956에 목표값을 둔다
        BRA    loc_8D37                 ; 8D27 200e
loc_8D29
        CMPA   #$04                     ; 8D29 8104     방 4
        BNE    loc_8D33                 ; 8D2B 2606
        LDA    #$07                     ; 8D2D 8607     첫 바퀴의 방 4: 6개
        STA    <want_dir_h              ; 8D2F 9756     $2956에 목표값을 둔다
        BRA    loc_8D37                 ; 8D31 2004
loc_8D33
        LDA    #$09                     ; 8D33 8609     그 밖에는 8개
        STA    <want_dir_h              ; 8D35 9756     $2956에 목표값을 둔다
loc_8D37
        STA    heart_goal               ; 8D37 b731f6   남은 개수 비교($9722)에 쓰는 목표값
        LDA    #$09                     ; 8D3A 8609     배열은 8칸
        STA    <tmp_55                  ; 8D3C 9755     배열을 훑을 남은 칸
loc_8D3E
        INC    <tmp_54                  ; 8D3E 0c54     얻은 하트 하나를 센다
        LDA    <tmp_54                  ; 8D40 9654
        STA    rank_row                 ; 8D42 b731f5   지금까지 센 값 ($9722이 하나 남았는지 볼 때 쓴다)
loc_8D45
        LDA    <tmp_54                  ; 8D45 9654     목표에 이르렀나
        CMPA   <want_dir_h              ; 8D47 9156
        LBEQ   hearts_complete          ; 8D49 1027011e 다 모았다: 완성 연출로
        DEC    <tmp_55                  ; 8D4D 0a55     배열 끝
        BEQ    loc_8D57                 ; 8D4F 2706     아직 다 모으지 못했다
        LDA    ,U+                      ; 8D51 a6c0     0이 아니면 얻은 하트
        BNE    loc_8D3E                 ; 8D53 26e9
        BRA    loc_8D45                 ; 8D55 20ee     안 얻은 하트는 세지 않고 다음으로
loc_8D57
        RTS                             ; 8D57 39

* 방금 얻은 하트를 배경에서 지운다. 방 4는 하트가 배경에 그려져 있지 않아 건너뛴다.
heart_erase
        LDA    <stage                   ; 8D58 9671     방 4는
        CMPA   #$04                     ; 8D5A 8104
        BEQ    letter_update            ; 8D5C 2718     지울 배경이 없다
        LDD    heart_vram_ofs           ; 8D5E fc28c2   하트의 화면 위치
        ADDD   #$3C00                   ; 8D61 c33c00   VRAM 시작 주소를 더한다
        TFR    D,U                      ; 8D64 1f03
        LDA    #$6A                     ; 8D66 866a     기본은 빈 바닥 타일 $6A
        LDB    <stage                   ; 8D68 d671
        BNE    loc_8D6E                 ; 8D6A 2602     방 0만 자리마다 바닥 무늬가 다르다
        LDA    <tmp_50                  ; 8D6C 9650     하트 번호에 맞는 타일
loc_8D6E
        STA    ,U                       ; 8D6E a7c4     하트 자리를 바닥으로 바꾼다
        LDA    #$E0                     ; 8D70 86e0     바닥 색 속성
        STA    >-$400,U                 ; 8D72 a7c9fc00 색도 함께

* ---- letter_update: 하트가 표시판까지 날아오면 글자를 하나 쓴다
* 글자는 방마다 다르다(방 0 첫 바퀴 "OPEN!"). $A71E에서도 뛰어온다.
letter_update
        LDA    letter_req               ; 8D76 b628e6   하트가 표시판에 닿았나
        BNE    loc_8D7C                 ; 8D79 2601     닿지 않았으면 여기서 끝
        RTS                             ; 8D7B 39
loc_8D7C
        LDA    letter_started           ; 8D7C b628c8   이미 쓰기 시작했으면 이어서 쓴다
        LBNE   loc_8E01                 ; 8D7F 1026007e 이미 정해진 위치에 이어서 쓴다
        LDU    #vram_letters5           ; 8D83 ce3ddd   글자 5칸짜리의 시작 위치
        STU    letter_vram              ; 8D86 ff28c6
        LDA    <loops_done              ; 8D89 9683     두 번째 바퀴부터는 모두 9칸짜리
        BNE    loc_8D9D                 ; 8D8B 2610
        LDA    <stage                   ; 8D8D 9671     첫 바퀴의 방 0은 5칸
        BEQ    loc_8DA3                 ; 8D8F 2712
        CMPA   #$04                     ; 8D91 8104     첫 바퀴의 방 4는
        BNE    loc_8D9D                 ; 8D93 2608
        LDU    #vram_letters6           ; 8D95 ce3dbd   7칸짜리
        STU    letter_vram              ; 8D98 ff28c6
        BRA    loc_8DA3                 ; 8D9B 2006
loc_8D9D
        LDU    #vram_letters8           ; 8D9D ce3d9d   그 밖에는 9칸짜리
        STU    letter_vram              ; 8DA0 ff28c6
loc_8DA3
        INC    letter_started           ; 8DA3 7c28c8   시작 위치를 정했다고 표시
        LDA    #$64                     ; 8DA6 8664     첫 하트가 날아갈 X좌표
        STA    letter_x                 ; 8DA8 b728cd
        LDA    <stage                   ; 8DAB 9671     방별 글자 데이터 고르기
        CMPA   #$00                     ; 8DAD 8100
        BNE    loc_8DBD                 ; 8DAF 260c
        LDX    #letters0_first          ; 8DB1 8ed9b8   방 0 첫 바퀴 "OPEN!"
        LDB    <loops_done              ; 8DB4 d683
        BEQ    loc_8DBB                 ; 8DB6 2703     첫 바퀴면 그대로
        LDX    #letters0_next           ; 8DB8 8ed9fe   이후 "DOOR OPEN"
loc_8DBB
        BRA    loc_8DFE                 ; 8DBB 2041
loc_8DBD
        CMPA   #$04                     ; 8DBD 8104     방 4
        BNE    loc_8DCD                 ; 8DBF 260c
        LDX    #letters4_first          ; 8DC1 8ed9c2   첫 바퀴 "GET ON!"
        LDB    <loops_done              ; 8DC4 d683
        BEQ    loc_8DCB                 ; 8DC6 2703     첫 바퀴면 그대로
        LDX    #letters4_next           ; 8DC8 8eda0e   이후 "I DIG YOU"
loc_8DCB
        BRA    loc_8DFE                 ; 8DCB 2031
loc_8DCD
        CMPA   #$05                     ; 8DCD 8105     방 5
        BNE    loc_8DDD                 ; 8DCF 260c
        LDX    #letters5_first          ; 8DD1 8ed9ce   첫 바퀴 "HOLD ON!!"
        LDB    <loops_done              ; 8DD4 d683
        BEQ    loc_8DDB                 ; 8DD6 2703     첫 바퀴면 그대로
        LDX    #letters5_next           ; 8DD8 8eda1e   이후 "LOOK OUT!"
loc_8DDB
        BRA    loc_8DFE                 ; 8DDB 2021
loc_8DDD
        CMPA   #$02                     ; 8DDD 8102     방 2
        BNE    loc_8DED                 ; 8DDF 260c
        LDX    #letters2_first          ; 8DE1 8ed9de   첫 바퀴 "HURRY UP!"
        LDB    <loops_done              ; 8DE4 d683
        BEQ    loc_8DEB                 ; 8DE6 2703     첫 바퀴면 그대로
        LDX    #letters2_next           ; 8DE8 8eda2e   이후 "RIGHT ON!"
loc_8DEB
        BRA    loc_8DFE                 ; 8DEB 2011
loc_8DED
        CMPA   #$06                     ; 8DED 8106     방 6
        BNE    loc_8DFD                 ; 8DEF 260c     복도에는 표시판 글자가 없다
        LDX    #letters6_first          ; 8DF1 8ed9ee   첫 바퀴 "LET'S GO!"
        LDB    <loops_done              ; 8DF4 d683
        BEQ    loc_8DFB                 ; 8DF6 2703     첫 바퀴면 그대로
        LDX    #letters6_next           ; 8DF8 8eda3e   이후 "MY DEAR!!"
loc_8DFB
        BRA    loc_8DFE                 ; 8DFB 2001
loc_8DFD
        RTS                             ; 8DFD 39
loc_8DFE
        STX    letter_ptr               ; 8DFE bf28e4   다음에 쓸 글자 위치
loc_8E01
        LDA    #$D0                     ; 8E01 86d0     보통 글자 색
        STA    <tmp_51                  ; 8E03 9751
        LDA    pickup_match             ; 8E05 b628c0   번쩍이는 하트를 얻었나 ($9E59, $9F19)
        BEQ    loc_8E0E                 ; 8E08 2704
        LDA    #$DD                     ; 8E0A 86dd     그때는 색 $DD로 쓴다
        STA    <tmp_51                  ; 8E0C 9751
loc_8E0E
        JSR    snd_letter               ; 8E0E bdbd52   글자 소리 (명령 $1E)
        LDA    #$02                     ; 8E11 8602     한 번에 두 칸
        STA    <tmp_50                  ; 8E13 9750
        LDU    letter_vram              ; 8E15 fe28c6   쓸 자리
        LDX    letter_ptr               ; 8E18 be28e4   이번 하트의 글자 두 칸
loc_8E1B
        LDA    ,X+                      ; 8E1B a680     글자 타일
        STA    ,U                       ; 8E1D a7c4     VRAM에 글자
        LDA    <tmp_51                  ; 8E1F 9651     글자 색
        STA    >-$400,U                 ; 8E21 a7c9fc00 색 RAM에 색
        LEAU   <$20,U                   ; 8E25 33c820   오른쪽 칸
        DEC    <tmp_50                  ; 8E28 0a50
        BNE    loc_8E1B                 ; 8E2A 26ef
        LEAU   <-$20,U                  ; 8E2C 33c8e0   다음에는 둘째 칸부터 덮어쓴다 (한 하트에 한 칸씩 늘어난다)
        STU    letter_vram              ; 8E2F ff28c6   다음 하트의 자리
        STX    letter_ptr               ; 8E32 bf28e4   다음 하트의 글자
        LDA    letter_x                 ; 8E35 b628cd   다음 하트의 목표는
        ADDA   #$08                     ; 8E38 8b08     8픽셀 오른쪽
        STA    letter_x                 ; 8E3A b728cd
        CLR    letter_req               ; 8E3D 7f28e6   요청 처리 끝
        CLR    pickup_match             ; 8E40 7f28c0   번쩍이는 하트 표시도 지운다
        RTS                             ; 8E43 39
loc_8E44
        LDB    <visits_room0            ; 8E44 d68d     첫 방문이 아닐 때: 다시 방문 횟수를 고른다
        LDA    <stage                   ; 8E46 9671
        CMPA   #$00                     ; 8E48 8100
        BEQ    loc_8E5F                 ; 8E4A 2713     방 0
        LDB    <visits_stage4           ; 8E4C d68e     방 4의 방문 횟수
        CMPA   #$04                     ; 8E4E 8104
        BEQ    loc_8E5F                 ; 8E50 270d     방 4
        LDB    <visits_room5            ; 8E52 d68f     방 5의 방문 횟수
        CMPA   #$05                     ; 8E54 8105
        BEQ    loc_8E5F                 ; 8E56 2707     방 5
        LDB    <visits_stage2           ; 8E58 d690     방 2의 방문 횟수
        CMPA   #$02                     ; 8E5A 8102
        BEQ    loc_8E5F                 ; 8E5C 2701     방 2
        RTS                             ; 8E5E 39       그 밖의 방은 할 일이 없다
loc_8E5F
        CMPB   #$00                     ; 8E5F c100     0번이면 완성 연출 쪽 (보통은 들어올 때 1 이상이 된다)
        BEQ    hearts_complete          ; 8E61 2708
        LDA    #$01                     ; 8E63 8601     두 번째 방문부터는 출구가 처음부터 열려 있다
        STA    exit_open                ; 8E65 b731fd   나갈 수 있음 표시
        LBRA   exit_sign_blink          ; 8E68 1600c7   출구 표지 점멸

* 하트를 모두 모은 뒤의 연출. 모두 번쩍일 때 얻었으면 200점씩 25번(5000점)을 더한다.
hearts_complete
        LDA    clear_snd_done           ; 8E6B b628d6   0일 때 0을 넣는 의미 없는 코드
        BNE    loc_8E73                 ; 8E6E 2603
        CLR    clear_snd_done           ; 8E70 7f28d6
loc_8E73
        LDB    #$D0                     ; 8E73 c6d0     기본 색
        STB    <tmp_52                  ; 8E75 d752
        LDA    <frame_lo                ; 8E77 9622     8프레임마다 번갈아
        ANDA   #$08                     ; 8E79 8408
        BNE    loc_8E81                 ; 8E7B 2604
        LDB    #$DD                     ; 8E7D c6dd     밝은 색
        STB    <tmp_52                  ; 8E7F d752
loc_8E81
        LDA    <loops_done              ; 8E81 9683     이 방의 하트 수를 정한다
        BNE    loc_8E95                 ; 8E83 2610     두 번째 바퀴부터는 모두 8개
        LDB    #$05                     ; 8E85 c605     첫 바퀴의 방 0: 5개
        STB    <tmp_53                  ; 8E87 d753
        LDA    <stage                   ; 8E89 9671
        BEQ    loc_8E99                 ; 8E8B 270c
        LDB    #$06                     ; 8E8D c606     첫 바퀴의 방 4: 6개
        STB    <tmp_53                  ; 8E8F d753
        CMPA   #$04                     ; 8E91 8104
        BEQ    loc_8E99                 ; 8E93 2704
loc_8E95
        LDB    #$08                     ; 8E95 c608     그 밖에는 8개
        STB    <tmp_53                  ; 8E97 d753
loc_8E99
        LDA    bonus_hearts             ; 8E99 b628c1   번쩍일 때 얻은 하트 수
        CMPA   <tmp_53                  ; 8E9C 9153     전부 번쩍일 때 얻었나
        BEQ    loc_8ECB                 ; 8E9E 272b     보너스를 준다
        LDA    #$01                     ; 8EA0 8601     보너스 없음: 바로 출구를 연다
        STA    exit_open                ; 8EA2 b731fd   나갈 수 있음 표시
        LDA    clear_snd_done           ; 8EA5 b628d6   완성 소리는 한 번만
        BNE    loc_8EB0                 ; 8EA8 2606
        JSR    snd_exit_open            ; 8EAA bdbd43   완성 소리 (명령 $1B)
        INC    clear_snd_done           ; 8EAD 7c28d6   소리를 냈다고 표시
loc_8EB0
        LDU    #vram_letters8           ; 8EB0 ce3d9d   표시판의 글자 9칸
        LDA    #$09                     ; 8EB3 8609     9칸
        STA    <tmp_50                  ; 8EB5 9750
loc_8EB7
        LDB    <tmp_52                  ; 8EB7 d652     글자 색만 점멸시킨다
        STB    >-$400,U                 ; 8EB9 e7c9fc00 색 RAM
        LEAU   <$20,U                   ; 8EBD 33c820   오른쪽 칸
        DEC    <tmp_50                  ; 8EC0 0a50
        BNE    loc_8EB7                 ; 8EC2 26f3
        LDA    #$01                     ; 8EC4 8601     출구 표지 점멸 허용
        STA    heart_bonus_done         ; 8EC6 b728d7
        BRA    loc_8F2C                 ; 8EC9 2061
loc_8ECB
        LDA    clear_bonus_tick         ; 8ECB b628c4   보너스를 다 더했나
        CMPA   #$1E                     ; 8ECE 811e
        BEQ    loc_8EF3                 ; 8ED0 2721     다 더했으면 점멸만
        LDA    <frame_lo                ; 8ED2 9622     4프레임마다 한 번
        ANDA   #$03                     ; 8ED4 8403
        BNE    loc_8EF3                 ; 8ED6 261b     이번 프레임은 쉰다
        INC    clear_bonus_tick         ; 8ED8 7c28c4   더한 횟수
        LDA    clear_bonus_tick         ; 8EDB b628c4
        CMPA   #$19                     ; 8EDE 8119     25번 = 5000점
        BNE    loc_8EEA                 ; 8EE0 2608     아직 25번이 안 되었다
        LDA    #$1E                     ; 8EE2 861e     $1E = 끝
        STA    clear_bonus_tick         ; 8EE4 b728c4
        STA    heart_bonus_done         ; 8EE7 b728d7   이제 출구 표지를 점멸시킨다
loc_8EEA
        LDD    #$0401                   ; 8EEA cc0401   작업 4, 인자 1 = 200점 더하기
        JSR    post_task                ; 8EED bd6643   점수를 더한다
        JSR    snd_letter               ; 8EF0 bdbd52   점수 올라가는 소리
loc_8EF3
        LDU    #scr_box_bottom          ; 8EF3 ce3d7c   표시판 전체
        LDA    #$0B                     ; 8EF6 860b     가로 11칸
        STA    <tmp_50                  ; 8EF8 9750
loc_8EFA
        LDA    #$03                     ; 8EFA 8603     세로 3칸
        STA    <tmp_51                  ; 8EFC 9751
loc_8EFE
        LDB    <tmp_52                  ; 8EFE d652     테두리까지 함께 점멸
        STB    >-$400,U                 ; 8F00 e7c9fc00 색 RAM
        LEAU   <<1,U                    ; 8F04 3341     한 칸 위
        DEC    <tmp_51                  ; 8F06 0a51
        BNE    loc_8EFE                 ; 8F08 26f4
        LEAU   <$1D,U                   ; 8F0A 33c81d   다음 세로줄
        DEC    <tmp_50                  ; 8F0D 0a50
        BNE    loc_8EFA                 ; 8F0F 26e9
        LDU    #vram_bonus_text         ; 8F11 ce3d92   표시판 아래의 보너스 글자
        LDX    #bonus_text_tiles        ; 8F14 8ed9b0   8칸짜리 그림 타일
        LDA    #$08                     ; 8F17 8608     8칸
        STA    <tmp_50                  ; 8F19 9750
loc_8F1B
        LDB    ,X+                      ; 8F1B e680     타일
        STB    ,U                       ; 8F1D e7c4
        LDB    <tmp_52                  ; 8F1F d652     같은 색으로 점멸
        STB    >-$400,U                 ; 8F21 e7c9fc00
        LEAU   <$20,U                   ; 8F25 33c820   오른쪽 칸
        DEC    <tmp_50                  ; 8F28 0a50
        BNE    loc_8F1B                 ; 8F2A 26ef
loc_8F2C
        LDA    heart_bonus_done         ; 8F2C b628d7   연출이 끝나야 출구로
        BNE    exit_sign_blink          ; 8F2F 2601     연출이 끝났다
        RTS                             ; 8F31 39

* ---- exit_sign_blink: 나갈 수 있는 출구 위의 표지를 점멸시킨다
* 방 6에는 없다. 라운드(loops_done 아래 2비트)마다 정해진 한 방만 오른쪽 출구, 나머지는 왼쪽 출구다.
exit_sign_blink
        LDA    #$01                     ; 8F32 8601     이제 방에서 나갈 수 있다
        STA    exit_open                ; 8F34 b731fd
        LDA    <stage                   ; 8F37 9671     방 6은 출구 표지가 없다
        CMPA   #$06                     ; 8F39 8106
        BEQ    loc_8F5F                 ; 8F3B 2722
        LDB    #$05                     ; 8F3D c605     라운드 0: 방 5가 오른쪽 출구
        STB    <tmp_50                  ; 8F3F d750
        LDA    <loops_done              ; 8F41 9683     네 라운드가 한 바퀴
        ANDA   #$03                     ; 8F43 8403
        BEQ    loc_8F60                 ; 8F45 2719     라운드 0
        LDB    #$05                     ; 8F47 c605     라운드 1: 방 5
        STB    <tmp_50                  ; 8F49 d750
        CMPA   #$01                     ; 8F4B 8101     라운드 1
        BEQ    loc_8F60                 ; 8F4D 2711
        LDB    #$04                     ; 8F4F c604     라운드 2: 방 4
        STB    <tmp_50                  ; 8F51 d750
        CMPA   #$02                     ; 8F53 8102     라운드 2
        BEQ    loc_8F60                 ; 8F55 2709
        LDB    #$00                     ; 8F57 c600     라운드 3: 방 0
        STB    <tmp_50                  ; 8F59 d750
        CMPA   #$03                     ; 8F5B 8103     라운드 3
        BEQ    loc_8F60                 ; 8F5D 2701
loc_8F5F
        RTS                             ; 8F5F 39
loc_8F60
        LDU    #vram_exit_right         ; 8F60 ce3eda   오른쪽 출구 위
        LDX    #exit_right_tiles        ; 8F63 8eda54   오른쪽 출구 표지 타일
        LDA    <stage                   ; 8F66 9671     이 방이 오른쪽 출구 방인가
        CMPA   <tmp_50                  ; 8F68 9150
        BEQ    loc_8F72                 ; 8F6A 2706     오른쪽 출구를 그대로 쓴다
        LDU    #vram_exit_left          ; 8F6C ce3cfa   왼쪽 출구 위
        LDX    #exit_left_tiles         ; 8F6F 8eda4e   왼쪽 출구 표지 타일
loc_8F72
        LDA    #$C0                     ; 8F72 86c0     기본 색
        STA    <tmp_53                  ; 8F74 9753
        LDA    <frame_lo                ; 8F76 9622     8프레임마다 번갈아
        ANDA   #$08                     ; 8F78 8408
        BEQ    loc_8F80                 ; 8F7A 2704
        LDA    #$C4                     ; 8F7C 86c4     밝은 색
        STA    <tmp_53                  ; 8F7E 9753
loc_8F80
        LDA    #$03                     ; 8F80 8603     가로 3칸
        STA    <tmp_50                  ; 8F82 9750
loc_8F84
        LDA    #$02                     ; 8F84 8602     세로 2칸
        STA    <tmp_52                  ; 8F86 9752
loc_8F88
        LDA    ,X+                      ; 8F88 a680     표지 타일
        STA    ,U                       ; 8F8A a7c4
        LDA    <tmp_53                  ; 8F8C 9653     점멸 색
        STA    >-$400,U                 ; 8F8E a7c9fc00 색 RAM
        LEAU   <<1,U                    ; 8F92 3341     한 칸 위
        DEC    <tmp_52                  ; 8F94 0a52
        BNE    loc_8F88                 ; 8F96 26f0
        LEAU   <$1E,U                   ; 8F98 33c81e   다음 세로줄
        DEC    <tmp_50                  ; 8F9B 0a50
        BNE    loc_8F84                 ; 8F9D 26e5
        RTS                             ; 8F9F 39

* ---- hall_arrow_blink: 복도(방 1, 3)에서 꺾인 네 칸을 차례로 밝힌다
* 8프레임마다 밝은 칸이 하나씩 옮겨 간다. 갈 방향을 알리는 표시로 보인다. 타일은 두고 색 RAM만 바꾼다.
hall_arrow_blink
        CLR    <tmp_53                  ; 8FA0 0f53     0 = 방 3의 모양, 1 = 방 1의 모양
        LDA    <stage                   ; 8FA2 9671     방 3
        CMPA   #$03                     ; 8FA4 8103
        BEQ    loc_8FB5                 ; 8FA6 270d
        CMPA   #$01                     ; 8FA8 8101     방 1
        BNE    loc_8FBF                 ; 8FAA 2613
        LDU    #vram_arrow1             ; 8FAC ce3c8e   방 1의 표시 위치
        LDA    #$01                     ; 8FAF 8601     방 1의 모양
        STA    <tmp_53                  ; 8FB1 9753     방 1의 모양으로 그린다
        BRA    loc_8FB8                 ; 8FB3 2003
loc_8FB5
        LDU    #vram_arrow3             ; 8FB5 ce3f38   방 3의 표시 위치
loc_8FB8
        LDA    <frame_lo                ; 8FB8 9622     프레임 번호의 아래 3비트가 0일 때만
        LSLA                            ; 8FBA 48
        ANDA   #$0E                     ; 8FBB 840e     8프레임마다 한 번
        BEQ    loc_8FC0                 ; 8FBD 2701     이번 프레임에 칸을 옮긴다
loc_8FBF
        RTS                             ; 8FBF 39
loc_8FC0
        INC    arrow_phase              ; 8FC0 7c28cb   다음 칸으로
        LDA    arrow_phase              ; 8FC3 b628cb   1-4 가운데 어느 단계인가
        CMPA   #$01                     ; 8FC6 8101     첫째 칸
        BEQ    loc_8FD7                 ; 8FC8 270d
        CMPA   #$02                     ; 8FCA 8102     둘째 칸
        BEQ    loc_8FE3                 ; 8FCC 2715
        CMPA   #$03                     ; 8FCE 8103     셋째 칸
        BEQ    loc_8FEF                 ; 8FD0 271d
        CMPA   #$04                     ; 8FD2 8104     넷째 칸
        BEQ    loc_8FFB                 ; 8FD4 2725
        RTS                             ; 8FD6 39
loc_8FD7
        LDX    #arrow1_attr1            ; 8FD7 8eda6a   방 1, 단계 1의 색
        LDA    <tmp_53                  ; 8FDA 9653     방 1이면 그대로
        BNE    loc_900B                 ; 8FDC 262d
        LDX    #arrow3_attr1            ; 8FDE 8eda5a   방 3, 단계 1의 색
        BRA    loc_900B                 ; 8FE1 2028
loc_8FE3
        LDX    #arrow1_attr2            ; 8FE3 8eda6e   방 1, 단계 2의 색
        LDA    <tmp_53                  ; 8FE6 9653     방 1이면 그대로
        BNE    loc_900B                 ; 8FE8 2621
        LDX    #arrow3_attr2            ; 8FEA 8eda5e   방 3, 단계 2의 색
        BRA    loc_900B                 ; 8FED 201c
loc_8FEF
        LDX    #arrow1_attr3            ; 8FEF 8eda72   방 1, 단계 3의 색
        LDA    <tmp_53                  ; 8FF2 9653     방 1이면 그대로
        BNE    loc_900B                 ; 8FF4 2615
        LDX    #arrow3_attr3            ; 8FF6 8eda62   방 3, 단계 3의 색
        BRA    loc_900B                 ; 8FF9 2010
loc_8FFB
        LDX    #arrow1_attr4            ; 8FFB 8eda76   방 1, 단계 4의 색
        CLR    arrow_phase              ; 8FFE 7f28cb   처음 단계로 되돌린다
        LDA    <tmp_53                  ; 9001 9653     방 1이면 그대로
        BNE    loc_900B                 ; 9003 2606
        LDX    #arrow3_attr4            ; 9005 8eda66   방 3, 단계 4의 색
        CLR    arrow_phase              ; 9008 7f28cb   이미 지웠으므로 불필요한 중복
loc_900B
        LDA    #$02                     ; 900B 8602     줄 수
        STA    <tmp_50                  ; 900D 9750
        LDA    #$03                     ; 900F 8603     방 3: 첫 줄은 가로 3칸
        STA    <tmp_52                  ; 9011 9752
        LDA    <tmp_53                  ; 9013 9653     방 1은 모양이 다르다
        BNE    loc_902E                 ; 9015 2617
loc_9017
        LDA    ,X+                      ; 9017 a680     색 속성
        STA    >-$400,U                 ; 9019 a7c9fc00 색 RAM
        LEAU   <$20,U                   ; 901D 33c820   오른쪽 칸
        DEC    <tmp_52                  ; 9020 0a52
        BNE    loc_9017                 ; 9022 26f3
        LEAU   <-$21,U                  ; 9024 33c8df   셋째 칸 바로 아래로
        INC    <tmp_52                  ; 9027 0c52     둘째 줄은 한 칸
        DEC    <tmp_50                  ; 9029 0a50     둘째 줄까지
        BNE    loc_9017                 ; 902B 26ea
        RTS                             ; 902D 39
loc_902E
        LDA    #$02                     ; 902E 8602     방 1: 첫 줄은 세로 2칸
        STA    <tmp_52                  ; 9030 9752
loc_9032
        LDA    ,X+                      ; 9032 a680     색 속성
        STA    >-$400,U                 ; 9034 a7c9fc00 색 RAM
        LEAU   <<1,U                    ; 9038 3341     한 칸 위
        DEC    <tmp_52                  ; 903A 0a52
        BNE    loc_9032                 ; 903C 26f4
        LEAU   <$1F,U                   ; 903E 33c81f   오른쪽 줄로
        INC    <tmp_52                  ; 9041 0c52     둘째 줄은 한 칸
        DEC    <tmp_50                  ; 9043 0a50     둘째 줄까지
        BNE    loc_9032                 ; 9045 26eb
        LDA    ,X                       ; 9047 a684     마지막 넷째 칸
        STA    >-$400,U                 ; 9049 a7c9fc00 색 RAM
        RTS                             ; 904D 39
