* game_over.asm - $6A72 부터

* ---- gs_turn_end: game_state 7. 차례가 끝난 뒤 순위 확인, 이름 입력, 차례 바꾸기 (6단계)
gs_turn_end
        LDA    <sub_state               ; 6A72 960b     0 확인, 1 지우기, 2 순위, 3 이름 입력, 4 결과 표시, 5 다음 차례
        LSLA                            ; 6A74 48
        LDY    #turn_end_tbl            ; 6A75 108ed1e9 차례 끝 단계 표
        JMP    [A,Y]                    ; 6A79 6eb6     해당 단계로

* ---- turn_end_check: 잔기가 남았으면 바로 차례를 바꾸고, 없으면 순위 확인으로
turn_end_check
        JSR    snd_stop                 ; 6A7B bdbce2   소리 정지
        TST    <player_state            ; 6A7E 0d70     남은 잔기
        LBNE   next_turn                ; 6A80 102601ba 잔기가 있으면 다음 차례로
        TST    <two_players             ; 6A84 0d1f     2인용이면 플레이어 이름 표시
        BEQ    loc_6A95                 ; 6A86 270d
        LDD    #$0100                   ; 6A88 cc0100   "PLAYER ONE"
        TST    <cur_player              ; 6A8B 0d1e
        BEQ    loc_6A92                 ; 6A8D 2703
        LDD    #$0101                   ; 6A8F cc0101   "PLAYER TWO"
loc_6A92
        JSR    post_task                ; 6A92 bd665c   이름 요청
loc_6A95
        INC    <sub_state               ; 6A95 0c0b
        CLR    <sub_state2              ; 6A97 0f0e
        RTS                             ; 6A99 39

* ---- rank_clear: 화면 지우기를 요청한다
rank_clear
        INC    <task_busy               ; 6A9A 0c6a     작업이 끝나면 0
        INC    <sub_state               ; 6A9C 0c0b
        LDD    #$00C0                   ; 6A9E cc00c0   작업 0: 화면 지우기
        JMP    post_task                ; 6AA1 7e665c

* ---- rank_check: 점수를 순위표와 비교해 들어갈 자리가 있으면 끼워 넣는다
rank_check
        TST    <task_busy               ; 6AA4 0d6a     화면을 다 지울 때까지
        BNE    loc_6B21                 ; 6AA6 2679     아직 지우는 중
        LDA    #$07                     ; 6AA8 8607     로고용 팔레트
        STA    IO_PALBANK               ; 6AAA b72200
        LDD    #$07A0                   ; 6AAD cc07a0   이름 입력에서는 읽지 않는 값 (용도 미확인)
        STD    fall_timer               ; 6AB0 fd31f1
        CLR    name_col                 ; 6AB3 7f31f7   첫 글자 자리부터
        LDA    #$08                     ; 6AB6 8608     읽는 곳을 찾지 못함
        STA    caught_side              ; 6AB8 b731f0
        LDA    #$05                     ; 6ABB 8605     5 = 1위부터 견준다
        STA    rank_row                 ; 6ABD b731f5
        LDU    #rank_score1             ; 6AC0 ce2a05   1위의 점수
        LDX    #score                   ; 6AC3 8e297c   이번 점수
loc_6AC6
        LDD    ,X                       ; 6AC6 ec84     상위 4자리 비교
        SUBD   ,U                       ; 6AC8 a3c4
        BCS    loc_6AD4                 ; 6ACA 2508     낮으면 다음 순위와
        BHI    loc_6AE3                 ; 6ACC 2215     높으면 여기에 넣는다
        LDD    <<2,X                    ; 6ACE ec02     같으면 하위 4자리
        SUBD   <<2,U                    ; 6AD0 a342
        BCC    loc_6AE3                 ; 6AD2 240f     같은 점수도 위로 넣는다
loc_6AD4
        LEAU   <<9,U                    ; 6AD4 3349     다음 순위 (항목은 9바이트)
        DEC    rank_row                 ; 6AD6 7a31f5   순위를 한 칸 내린다
        BNE    loc_6AC6                 ; 6AD9 26eb     5위까지
        INC    <sub_state               ; 6ADB 0c0b     순위 밖: 5단계(다음 차례)로 건너뛴다
        INC    <sub_state               ; 6ADD 0c0b
        INC    <sub_state               ; 6ADF 0c0b
        BRA    loc_6B21                 ; 6AE1 203e
loc_6AE3
        LEAU   <<-5,U                   ; 6AE3 335b     점수에서 5바이트 앞이 항목의 시작
        STU    rank_ptr                 ; 6AE5 ff31f3   이름 첫 글자의 주소
        CMPU   #rank_entry5             ; 6AE8 11832a24 5위에 넣으면
        BEQ    loc_6AFC                 ; 6AEC 270e     밀어 낼 것이 없다
        LDY    #rank_entry5             ; 6AEE 108e2a24 4위 항목의 끝에서 거꾸로
loc_6AF2
        LDA    ,-Y                      ; 6AF2 a6a2     한 항목(9바이트)씩 뒤로 민다
        STA    <<9,Y                    ; 6AF4 a729     9바이트 뒤로
        CMPY   rank_ptr                 ; 6AF6 10bc31f3 끼워 넣을 자리까지
        BHI    loc_6AF2                 ; 6AFA 22f6     아직 밀 것이 남았다
loc_6AFC
        LDD    #$1111                   ; 6AFC cc1111   이름은 "AAA"로 시작 (타일 $11 = 'A')
        STD    ,U++                     ; 6AFF edc1
        STA    ,U+                      ; 6B01 a7c0
        CLRA                            ; 6B03 4f       순위표에는 방 번호가 아니라 마친 바퀴 수를 적는다
        LDB    <loops_done              ; 6B04 d683     마친 바퀴 수
        STD    ,U++                     ; 6B06 edc1     2바이트로 저장
        LDD    ,X++                     ; 6B08 ec81     점수 상위
        STD    ,U++                     ; 6B0A edc1
        LDD    ,X                       ; 6B0C ec84     점수 하위
        STD    ,U                       ; 6B0E edc4
        JSR    snd_name_entry           ; 6B10 bdbd50   사운드 $16: 이름 입력 음악
        INC    <sub_state               ; 6B13 0c0b
        CLR    sec_frames               ; 6B15 7f31f9   입력 시간을 처음부터
        CLR    sec_count                ; 6B18 7f31fa
        LDD    #$0D00                   ; 6B1B cc0d00   작업 $0D: 순위표 그리기
        JMP    post_task                ; 6B1E 7e665c
loc_6B21
        RTS                             ; 6B21 39

* ---- name_entry: 이름 세 글자를 입력받는다. 제한 시간은 34초
* 왼쪽/오른쪽으로 글자를 바꾸고 버튼 1로 정한다. START를 누르면 그만둔다. 글자는 A-Z와 그 뒤 두 기호(타일 $11-$2C).
name_entry
        INC    sec_frames               ; 6B22 7c31f9   프레임 계수
        LDA    sec_frames               ; 6B25 b631f9   이 1초 안에서 지난 프레임
        CMPA   #$01                     ; 6B28 8101     첫 프레임인가
        BNE    loc_6B39                 ; 6B2A 260d     첫 프레임이 아니면 그리지 않는다
        PSHS   B,A                      ; 6B2C 3406     아래에서 다시 견줄 A를 지킨다
        JSR    place_logo               ; 6B2E bd657c   로고 배치
        JSR    calc_draw_flip           ; 6B31 bd98d8   화면 방향에 맞춘 뒤집기 값
        JSR    build_sprites            ; 6B34 bd98e8   객체 -> sprite_buf (움직이지 않으므로 매초 한 번만)
        PULS   A,B                      ; 6B37 3506
loc_6B39
        CMPA   #$3C                     ; 6B39 813c     60프레임 = 1초
        BCS    loc_6B4F                 ; 6B3B 2512     아직 1초가 안 됐다
        CLR    sec_frames               ; 6B3D 7f31f9   다음 1초
        INC    sec_count                ; 6B40 7c31fa   지난 시간
        LDA    sec_count                ; 6B43 b631fa
        CMPA   #$22                     ; 6B46 8122     34초가 지나면 시간 초과
        BCS    loc_6B4F                 ; 6B48 2505     아직 시간이 있다
        LDA    #$05                     ; 6B4A 8605     결과를 5초만 보여준다
        LBRA   name_entry_done          ; 6B4C 1600b0
loc_6B4F
        JSR    read_player_input        ; 6B4F bd6cd8   현재 플레이어의 조이스틱
        LDA    <in_system_old           ; 6B52 9634     막 눌린 버튼만
        COMA                            ; 6B54 43
        ANDA   <in_system               ; 6B55 9431
        ANDA   #$18                     ; 6B57 8418     START1, START2
        LBNE   name_entry_quit          ; 6B59 102600ae 누르면 바로 끝낸다
        LDA    rank_row                 ; 6B5D b631f5   1위 = 5
        DECA                            ; 6B60 4a       순위마다 화면에서 2칸 차이
        LSLA                            ; 6B61 48
        LDU    #vram_rank_name          ; 6B62 ce3d85   5위의 첫 글자 자리
        LEAU   A,U                      ; 6B65 33c6     순위에 맞는 줄로
        LDA    name_col                 ; 6B67 b631f7   글자 자리마다 $20
        LDB    #$20                     ; 6B6A c620     글자 하나의 간격
        MUL                             ; 6B6C 3d
        LEAU   D,U                      ; 6B6D 33cb     U = 고치고 있는 글자의 화면 주소
        LDA    name_tick                ; 6B6F b631f8   글자 바꾸기 속도
        INC    name_tick                ; 6B72 7c31f8
        ANDA   #$0F                     ; 6B75 840f     16프레임에 한 번만 입력을 받는다
        CMPA   #$0F                     ; 6B77 810f
        BNE    loc_6BB8                 ; 6B79 263d     입력을 받을 때가 아니다
        LDA    ,U                       ; 6B7B a6c4     지금 화면의 글자
        LDB    <pad                     ; 6B7D d639     조이스틱
        BITB   #$02                     ; 6B7F c502     오른쪽 = 다음 글자
        BNE    loc_6B89                 ; 6B81 2606
        BITB   #$01                     ; 6B83 c501     왼쪽 = 이전 글자
        BNE    loc_6B92                 ; 6B85 260b
        BRA    loc_6B9B                 ; 6B87 2012     그대로
loc_6B89
        INCA                            ; 6B89 4c       다음 글자
        CMPA   #$2D                     ; 6B8A 812d     마지막 글자를 넘으면
        BNE    loc_6B99                 ; 6B8C 260b
        LDA    #$11                     ; 6B8E 8611     'A'로
        BRA    loc_6B99                 ; 6B90 2007
loc_6B92
        DECA                            ; 6B92 4a       이전 글자
        CMPA   #$10                     ; 6B93 8110     'A' 앞이면
        BNE    loc_6B99                 ; 6B95 2602
        LDA    #$2C                     ; 6B97 862c     마지막 기호로 ('.'로 보임)
loc_6B99
        STA    ,U                       ; 6B99 a7c4     바뀐 글자를 화면에 쓴다
loc_6B9B
        LDB    >-$400,U                 ; 6B9B e6c9fc00 현재 색
        EORB   #$02                     ; 6B9F c802     색 비트 1을 뒤집어 깜박이게 한다
        LDA    name_col                 ; 6BA1 b631f7   아직 정하지 않은 글자만 함께 깜박인다
        CMPA   #$01                     ; 6BA4 8101
        BEQ    loc_6BB0                 ; 6BA6 2708     둘째 글자: 두 칸
        CMPA   #$02                     ; 6BA8 8102
        BEQ    loc_6BB4                 ; 6BAA 2708     셋째 글자: 한 칸
        STB    >-$3C0,U                 ; 6BAC e7c9fc40 첫 글자일 때는 셋째 칸까지
loc_6BB0
        STB    >-$3E0,U                 ; 6BB0 e7c9fc20 다음 칸
loc_6BB4
        STB    >-$400,U                 ; 6BB4 e7c9fc00 현재 칸
loc_6BB8
        LDA    <pad_old                 ; 6BB8 963a     버튼을 막 눌렀는가
        COMA                            ; 6BBA 43
        ANDA   <pad                     ; 6BBB 9439
        ANDA   #$10                     ; 6BBD 8410     버튼 1
        BEQ    loc_6C0A                 ; 6BBF 2749     누르지 않았으면 끝
        LDA    >-$260,U                 ; 6BC1 a6c9fda0 13칸 옆의 색(깜박이지 않는 같은 줄의 색)을 가져와
        STA    >-$400,U                 ; 6BC5 a7c9fc00 정한 글자의 깜박임을 멈춘다
        LDA    ,U                       ; 6BC9 a6c4     정한 글자
        LDU    rank_ptr                 ; 6BCB fe31f3   순위표 안의 글자 자리
        STA    ,U                       ; 6BCE a7c4     순위표에 저장
        LEAU   <<1,U                    ; 6BD0 3341
        STU    rank_ptr                 ; 6BD2 ff31f3   다음에 쓸 자리
        INC    name_col                 ; 6BD5 7c31f7   다음 글자 자리로
        LDA    name_col                 ; 6BD8 b631f7
        CMPA   #$03                     ; 6BDB 8103     세 글자를 다 정했는가
        BNE    loc_6C0A                 ; 6BDD 262b     아직 남은 글자가 있다
        LDA    <two_players             ; 6BDF 961f     2인용이고
        BEQ    loc_6BEC                 ; 6BE1 2709
        LDA    other_player             ; 6BE3 b62ac0   다른 플레이어가 아직 남아 있으면
        BEQ    loc_6BEC                 ; 6BE6 2704
        LDA    #$02                     ; 6BE8 8602     결과를 2초만 보여준다
        BRA    name_entry_done          ; 6BEA 2013
loc_6BEC
        LDA    sec_count                ; 6BEC b631fa   걸린 시간이 17초 이상이면
        CMPA   #$11                     ; 6BEF 8111
        BCS    loc_6BF8                 ; 6BF1 2505
        SUBA   #$11                     ; 6BF3 8011     17을 뺀다
        STA    sec_count                ; 6BF5 b731fa
loc_6BF8
        LDA    #$11                     ; 6BF8 8611     17 - 남은 값 + 5: 빨리 끝낼수록 길다, 6-22초
        SUBA   sec_count                ; 6BFA b031fa   남은 초로 바꾼다
        ADDA   #$05                     ; 6BFD 8b05
name_entry_done
        STA    sec_count                ; 6BFF b731fa   결과를 보여줄 시간(초)
        CLR    sec_frames               ; 6C02 7f31f9
        JSR    snd_name_done            ; 6C05 bdbd9b   사운드 $25
        INC    <sub_state               ; 6C08 0c0b     결과 표시로
loc_6C0A
        RTS                             ; 6C0A 39
name_entry_quit
        INC    <sub_state               ; 6C0B 0c0b     결과 표시를 건너뛴다
        INC    <sub_state               ; 6C0D 0c0b
        JMP    snd_stop                 ; 6C0F 7ebce2   소리 정지

* ---- name_show_result: 완성된 순위표를 정해진 시간만큼 보여준다. START로 건너뛸 수 있다
name_show_result
        JSR    read_player_input        ; 6C12 bd6cd8   현재 입력
        LDA    <in_system_old           ; 6C15 9634     막 눌린 버튼
        COMA                            ; 6C17 43
        ANDA   <in_system               ; 6C18 9431
        ANDA   #$18                     ; 6C1A 8418     START1, START2
        LBNE   loc_6C32                 ; 6C1C 10260012 누르면 바로 끝낸다
        INC    sec_frames               ; 6C20 7c31f9   프레임 계수
        LDA    sec_frames               ; 6C23 b631f9
        CMPA   #$3C                     ; 6C26 813c     60프레임 = 1초
        BCS    loc_6C3D                 ; 6C28 2513     아직 1초가 안 됐다
        CLR    sec_frames               ; 6C2A 7f31f9
        DEC    sec_count                ; 6C2D 7a31fa   남은 시간
        BNE    loc_6C3D                 ; 6C30 260b     아직 보여주는 중
loc_6C32
        CLR    sec_frames               ; 6C32 7f31f9   계수기 정리
        CLR    sec_count                ; 6C35 7f31fa
        INC    <sub_state               ; 6C38 0c0b
        JSR    snd_stop                 ; 6C3A bdbce2   소리 정지
loc_6C3D
        RTS                             ; 6C3D 39

* ---- next_turn: 다음 차례를 정한다. 둘 다 끝났으면 대기 화면으로
* 2인용에서 다른 플레이어의 잔기가 남아 있으면 상태 블록을 맞바꾸고($6C93), 아니면 현재 플레이어가 계속한다.
next_turn
        JSR    clear_objects            ; 6C3E bd6a62   객체 비우기
        JSR    calc_draw_flip           ; 6C41 bd98d8
        JSR    build_sprites            ; 6C44 bd98e8   빈 화면을 내보낸다
        TST    <two_players             ; 6C47 0d1f     1인용이면 바꿀 상대가 없다
        BEQ    loc_6C54                 ; 6C49 2709
        TST    <game_active             ; 6C4B 0d20     데모도 마찬가지
        BEQ    loc_6C54                 ; 6C4D 2705
        TST    other_player             ; 6C4F 7d2ac0   다른 플레이어의 잔기
        BNE    next_player              ; 6C52 263f     남아 있으면 차례를 바꾼다
loc_6C54
        CLR    <sub_state               ; 6C54 0f0b     현재 플레이어로 계속
        CLR    <sub_state2              ; 6C56 0f0e
        TST    <player_state            ; 6C58 0d70     잔기가 남았는가
        BNE    same_player_again        ; 6C5A 2613     잔기가 남았으면 계속
        CLR    <game_active             ; 6C5C 0f20     게임 끝
        TST    <cur_player              ; 6C5E 0d1e     2P 차례였으면
        BEQ    loc_6C64                 ; 6C60 2702
        BSR    swap_player_states       ; 6C62 8d42     상태 블록을 원래 자리(1P)로 되돌린다
loc_6C64
        BSR    clear_player_states      ; 6C64 8d0e     두 상태 블록을 비운다 (점수는 남긴다)
        CLR    <cur_player              ; 6C66 0f1e
        LDA    #$01                     ; 6C68 8601     main_state 1 = 대기 화면
        STA    <main_state              ; 6C6A 9702     대기 화면은 attract_state 0부터
        CLR    <game_state              ; 6C6C 0f08
        RTS                             ; 6C6E 39
same_player_again
        LDA    #$01                     ; 6C6F 8601     game_state 1 = 차례 시작
        STA    <game_state              ; 6C71 9708
        RTS                             ; 6C73 39
