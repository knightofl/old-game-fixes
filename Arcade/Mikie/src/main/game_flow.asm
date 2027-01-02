* game_flow.asm - $664F 부터

* ---- state_game: main_state 2. game_state에 따라 게임을 진행한다
* 0 새 게임, 1 차례 시작, 2 방 불러오기, 3 주인공 배치, 4 플레이, 5 방 이동, 6 잡힘, 7 게임 오버/차례 바꿈.
state_game
        LDA    <game_state              ; 664F 9608     현재 단계
        LSLA                            ; 6651 48
        LDX    #game_state_tbl          ; 6652 8ed186   8단계 표
        JMP    [A,X]                    ; 6655 6e96     끝나면 바로 IRQ로 돌아간다

* ---- bad_copy_crash: 복제 방지에 걸렸을 때. 일부러 폭주시킨다
* A, X에 남은 값을 작업 목록으로 넘긴 뒤 $0400(코드가 없는 주소)으로 뛴다.
bad_copy_crash
        BSR    post_task_list           ; 6657 8d16     X가 목록이 아니므로 엉뚱한 작업이 큐를 채운다
        LBRA   $0400                    ; 6659 169da4   돌아오지 않는다

* ---- post_task: 작업 큐에 작업 하나를 넣는다. A = 작업 번호, B = 인자
* Y만 바뀐다. 큐(32칸)가 가득 찼는지는 검사하지 않는다.
post_task
        LDY    <task_wr                 ; 665C 109e12   쓸 자리
        STD    ,Y++                     ; 665F eda1     번호와 인자
        CMPY   #$2A7F                   ; 6661 108c2a7f 큐의 끝을 넘으면
        BLS    loc_666B                 ; 6665 2304
        LDY    #task_queue              ; 6667 108e2a40 처음으로 돌아간다
loc_666B
        STY    <task_wr                 ; 666B 109f12   다음에 쓸 자리
loc_666E
        RTS                             ; 666E 39

* ---- post_task_list: X가 가리키는 (번호, 인자) 목록을 $FF가 나올 때까지 큐에 넣는다
post_task_list
        LDD    ,X++                     ; 666F ec81     번호와 인자
        CMPA   #$FF                     ; 6671 81ff     $FF = 목록의 끝
        BEQ    loc_666E                 ; 6673 27f9     목록 끝
        BSR    post_task                ; 6675 8de5     하나 넣고 다음으로
        BRA    post_task_list           ; 6677 20f6

* ---- anim_set: 새 애니메이션을 시작한다. X = 객체+$10, U = 포인터 표, B = 번호
* 첫 프레임을 바로 적용하기 위해 anim_step으로 이어진다.
anim_set
        LSLB                            ; 6679 58       포인터는 2바이트
        LDD    B,U                      ; 667A ecc5     프레임 열의 주소
        STD    <<-6,X                   ; 667C ed1a     객체 +$0A: 애니메이션 포인터
        CLR    <<-4,X                   ; 667E 6f1c     시간을 0으로 하여 바로 첫 프레임을 읽는다

* ---- anim_step: 애니메이션을 한 프레임 진행한다. X = 객체+$10
* 프레임 형식: 타일1, 속성, 타일2, 시간. 시간의 비트 7이 1이면 뒤의 2바이트가 다음 프레임 주소(반복).
* 한 프레임은 시간+1번의 호출 동안 유지된다.
anim_step
        LDB    <<-4,X                   ; 6680 e61c     남은 시간
        BNE    loc_66AB                 ; 6682 2627     남았으면 줄이기만 한다
        LDY    <<-6,X                   ; 6684 10ae1a   다음 프레임 데이터
        LDD    ,Y++                     ; 6687 eca1     A = 첫 스프라이트 타일, B = 속성
        STA    <<-8,X                   ; 6689 a718     +8: 타일
        LDA    <<-7,X                   ; 668B a619     색(하위 4비트)은 객체가 가진 값을 지킨다
        ANDA   #$0F                     ; 668D 840f
        STA    <<-7,X                   ; 668F a719
        ANDB   #$F0                     ; 6691 c4f0     뒤집기와 타일 비트만 데이터에서 가져온다
        ORB    <<-7,X                   ; 6693 ea19
        STB    <<-7,X                   ; 6695 e719     +9: 합친 속성
        LDA    ,Y+                      ; 6697 a6a0     둘째 스프라이트 타일
        STD    <$20,X                   ; 6699 ed8820   +$30, +$31: 타일과 같은 속성
        LDB    ,Y+                      ; 669C e6a0     이 프레임의 시간
        BPL    loc_66A5                 ; 669E 2a05     비트 7이 0이면 다음 데이터가 이어진다
        LDY    ,Y++                     ; 66A0 10aea1   반복할 프레임의 주소
        ANDB   #$7F                     ; 66A3 c47f     시간 값만 남긴다
loc_66A5
        STB    <<-4,X                   ; 66A5 e71c     +$0C: 남은 시간
        STY    <<-6,X                   ; 66A7 10af1a   +$0A: 다음에 읽을 곳
        RTS                             ; 66AA 39
loc_66AB
        DEC    <<-4,X                   ; 66AB 6a1c     1프레임 지남
        RTS                             ; 66AD 39

* ---- gs_new_game: game_state 0. 새 게임 준비 (3단계)
gs_new_game
        LDA    <sub_state               ; 66AE 960b     0 초기화, 1 화면 지우기 요청, 2 대기
        LSLA                            ; 66B0 48
        LDY    #new_game_tbl            ; 66B1 108ed196 새 게임 단계 표
        JMP    [A,Y]                    ; 66B5 6eb6     해당 단계로

* ---- new_game_init: 두 플레이어의 상태를 모두 초기값으로 만든다
new_game_init
        JSR    clear_objects            ; 66B7 bd6a62   객체 비우기
        JSR    clear_sprite_buf         ; 66BA bd6783   스프라이트 치우기
        JSR    clear_player_states      ; 66BD bd6c74   점수를 뺀 두 상태 블록을 0으로
        LDA    #$02                     ; 66C0 8602     2바이트 x 2 = 점수 4바이트
        LDX    #score                   ; 66C2 8e297c   점수는 여기서 따로 지운다
        LDY    #other_score             ; 66C5 108e2acc 다른 플레이어의 점수
        JSR    clear_words_xy           ; 66C9 bd6c88   두 플레이어 점수를 함께 지운다
        LDA    <difficulty              ; 66CC 9643     DIP 스위치 난이도
        TFR    A,B                      ; 66CE 1f89
        STD    <round_level             ; 66D0 dd73     round_level과 chase_level을 같은 값으로
        STD    other_level              ; 66D2 fd2ac3   다른 플레이어도 같게
        LDA    <lives_setting           ; 66D5 963f     DIP 스위치 잔기
        STA    <player_state            ; 66D7 9770
        STA    other_player             ; 66D9 b72ac0   다른 플레이어의 잔기
        LDU    #$0000                   ; 66DC ce0000   지울 값
        STU    <visits_room0            ; 66DF df8d     방 방문 횟수 4개를 지운다
        STU    <visits_room5            ; 66E1 df8f     방 5와 방 2
        STU    pickup_match             ; 66E3 ff28c0   방 안 표시와 계수기
        STU    other_visits0            ; 66E6 ff2add   다른 플레이어의 방문 횟수 4개
        STU    other_visits5            ; 66E9 ff2adf
        CLR    clear_bonus_tick         ; 66EC 7f28c4   모으기 보너스 계수
        CLR    clear_snd_done           ; 66EF 7f28d6
        LDA    #$01                     ; 66F2 8601     게임은 방 0의 첫 방문에서 시작한다
        STA    <visits_room0            ; 66F4 978d     1 = 물건을 모으는 단계
        STA    other_visits0            ; 66F6 b72add   다른 플레이어도 같게
        LDA    #$1E                     ; 66F9 861e     보너스 계수를 "이미 끝남"($1E)으로
        STA    intro_bonus_cnt          ; 66FB b728d8
        LDX    #extend_first            ; 66FE 8e2948   DIP에서 읽은 첫 보너스 점수
        LDU    #next_bonus              ; 6701 ce2976   현재 플레이어의 다음 보너스 점수
        LDY    #other_next_extend       ; 6704 108e2ac6 다른 플레이어의 다음 보너스 점수
        CLR    <<-1,U                   ; 6708 6f5f     보너스를 아직 받지 않음
        CLR    <<-1,Y                   ; 670A 6f3f     다른 플레이어도 같게
        LDD    ,X++                     ; 670C ec81     앞의 2바이트
        STD    ,U++                     ; 670E edc1     현재 플레이어
        STD    ,Y++                     ; 6710 eda1     다른 플레이어
        LDB    ,X                       ; 6712 e684     셋째 바이트
        STB    ,U                       ; 6714 e7c4
        STB    ,Y                       ; 6716 e7a4
        CLR    <cur_player              ; 6718 0f1e     1P부터
        INC    <sub_state               ; 671A 0c0b     다음 단계
        RTS                             ; 671C 39

* ---- new_game_clear: 화면 지우기를 요청한다
new_game_clear
        INC    <task_busy               ; 671D 0c6a     작업이 끝나면 0
        INC    <sub_state               ; 671F 0c0b
        LDD    #$00C0                   ; 6721 cc00c0   작업 0: 화면 지우기
        JMP    post_task                ; 6724 7e665c
        RTS                             ; 6727 39       도달하지 않는 명령

* ---- new_game_wait: 화면이 지워지면 차례 시작으로
new_game_wait
        TST    <task_busy               ; 6728 0d6a     아직 지우는 중인지
        BNE    loc_6739                 ; 672A 260d     아직 지우는 중
        JSR    snd_game_start           ; 672C bdbcec   사운드 3
        INC    <game_state              ; 672F 0c08     game_state 1
        CLR    <sub_state               ; 6731 0f0b
        LDD    #$3202                   ; 6733 cc3202   용도 미확인 (읽는 곳이 없음)
        STD    unk_3200                 ; 6736 fd3200
loc_6739
        RTS                             ; 6739 39

* ---- gs_turn_start: game_state 1. 플레이어 차례 시작. 화면을 지우고 방향을 맞춘다 (3단계)
gs_turn_start
        LDA    <sub_state               ; 673A 960b     0 화면 지우기, 1 방향 맞추기, 2 다음으로
        LSLA                            ; 673C 48
        LDY    #turn_start_tbl          ; 673D 108ed19c 차례 시작 단계 표
        JMP    [A,Y]                    ; 6741 6eb6     해당 단계로

* ---- turn_clear: 화면 지우기를 요청한다
turn_clear
        LDA    #$01                     ; 6743 8601     작업이 끝나면 0
        STA    <task_busy               ; 6745 976a
        LDD    #$00C0                   ; 6747 cc00c0   작업 0: 화면 지우기
        JSR    post_task                ; 674A bd665c
        INC    <sub_state               ; 674D 0c0b
        RTS                             ; 674F 39

* ---- turn_set_flip: 2P 차례이고 테이블형이면 화면을 뒤집는다
turn_set_flip
        TST    <task_busy               ; 6750 0d6a     화면이 다 지워진 뒤에
        BNE    loc_6772                 ; 6752 261e     아직 지우는 중
        LDA    #$01                     ; 6754 8601     기본값: 뒤집지 않음
        LDB    <cur_player              ; 6756 d61e     2P 차례이고
        ANDB   <cocktail_mode           ; 6758 d442     변수 cocktail_mode가 1일 때만(= 테이블형, $614E 설명 참고)
        BEQ    loc_675F                 ; 675A 2703     1P이거나 업라이트면 그대로
        CLRA                            ; 675C 4f       뒤집는다
        CLR    <wait_timer              ; 675D 0f06
loc_675F
        LDB    IO_DSW3                  ; 675F f62403   DSW3 비트 0 = 화면 뒤집기
        ANDB   #$01                     ; 6762 c401
        BNE    loc_6768                 ; 6764 2602     OFF면 그대로
        EORA   #$01                     ; 6766 8801     ON이면 반대로
loc_6768
        STA    IO_FLIP                  ; 6768 b72006   화면 방향 확정
        LDA    #$FC                     ; 676B 86fc     $2300에 늘 쓰는 값
        STA    IO_2300                  ; 676D b72300
        INC    <sub_state               ; 6770 0c0b
loc_6772
        RTS                             ; 6772 39

* ---- turn_go: 단계 번호를 정리하고 방 불러오기로
turn_go INC    <game_state              ; 6773 0c08     game_state 2
        CLR    <sub_state               ; 6775 0f0b
        CLR    <sub_state2              ; 6777 0f0e
        RTS                             ; 6779 39

* ---- gs_load_room: game_state 2. 방 하나를 준비한다 (5단계, 데모와 공용)
gs_load_room
        LDA    <sub_state               ; 677A 960b     0 START 표시, 1 대기와 음악, 2 객체, 3 배경, 4 마무리
        LDY    #load_room_tbl           ; 677C 108ed1a2 방 불러오기 단계 표
        LSLA                            ; 6780 48
        JMP    [A,Y]                    ; 6781 6eb6     해당 단계로

* ---- clear_sprite_buf: 스프라이트 버퍼 36항목을 0으로 지운다
* 버퍼의 마지막 두 항목($3760-$3767)은 지우지 않는다.
clear_sprite_buf
        LDY    #$0000                   ; 6783 108e0000 한 번에 4바이트씩
        LDX    #$0000                   ; 6787 8e0000
        LDU    #sprite_buf_end36        ; 678A ce3760   버퍼 끝에서 앞으로 밀어 넣는다
        LDA    #$24                     ; 678D 8624     36항목
loc_678F
        PSHU   Y,X                      ; 678F 3630     0 네 바이트
        DECA                            ; 6791 4a
        BNE    loc_678F                 ; 6792 26fb
        RTS                             ; 6794 39

* ---- room_show_start: 방을 처음 시작할 때 "START"와 플레이어 이름을 보여준다
room_show_start
        INC    <sub_state               ; 6795 0c0b
        LDA    #$04                     ; 6797 8604     다시 시작이면 4프레임만 기다린다
        LDB    <retry_flag              ; 6799 d682     이 방을 이미 시작했는가
        BNE    loc_67AB                 ; 679B 260e     다시 시작이면 START를 띄우지 않는다
        LDD    #$02C0                   ; 679D cc02c0   글자색 $C0
        JSR    post_task                ; 67A0 bd665c
        LDD    #$010B                   ; 67A3 cc010b   메시지 $0B: "START"
        JSR    post_task                ; 67A6 bd665c
        LDA    #$50                     ; 67A9 8650     80프레임 보여준다
loc_67AB
        STA    <wait_timer              ; 67AB 9706
        LDX    #room_start_tasks        ; 67AD 8ed1ac   남은 잔기와 글자색
        JSR    post_task_list           ; 67B0 bd666f   화면 작업 요청
        TST    <two_players             ; 67B3 0d1f     2인용이면 누구 차례인지도 표시
        BEQ    loc_67C4                 ; 67B5 270d     1인용은 생략
        LDD    #$0100                   ; 67B7 cc0100   "PLAYER ONE"
        TST    <cur_player              ; 67BA 0d1e
        BEQ    loc_67C1                 ; 67BC 2703
        LDD    #$0101                   ; 67BE cc0101   "PLAYER TWO"
loc_67C1
        JMP    post_task                ; 67C1 7e665c
loc_67C4
        RTS                             ; 67C4 39

* ---- room_wait_music: 표시 시간이 지나면 방의 음악을 튼다
room_wait_music
        DEC    <wait_timer              ; 67C5 0a06     표시 시간
        BNE    loc_67CD                 ; 67C7 2604     아직 표시 중
        BSR    play_room_music          ; 67C9 8d03     음악 시작
        INC    <sub_state               ; 67CB 0c0b
loc_67CD
        RTS                             ; 67CD 39

* ---- play_room_music: 소리를 멈추고 현재 방의 음악을 요청한다
play_room_music
        JSR    snd_stop                 ; 67CE bdbce2   사운드 0 = 정지
        LDB    <stage                   ; 67D1 d671     방 번호로
        LSLB                            ; 67D3 58
        LDY    #room_music_tbl          ; 67D4 108ed1b1 음악 요청 루틴 표
        JSR    [B,Y]                    ; 67D8 adb5     해당 방의 음악
        RTS                             ; 67DA 39

* ---- room_load_objects: 방의 등장 객체를 배치한다
room_load_objects
        CLR    <player_caught           ; 67DB 0fb2     잡힘 표시 해제
        JSR    init_room_objects        ; 67DD bd77a8   방별 객체 배치
        LDD    #$3202                   ; 67E0 cc3202   용도 미확인 (읽는 곳이 없음)
        STD    unk_3200                 ; 67E3 fd3200
        INC    <sub_state               ; 67E6 0c0b
        RTS                             ; 67E8 39

* ---- room_draw: 방의 팔레트를 고르고 배경 그리기를 요청한다
room_draw
        INC    <sub_state               ; 67E9 0c0b
        LDX    #room_palette_tbl        ; 67EB 8ed1c6   방별 팔레트 뱅크
        LDA    <stage                   ; 67EE 9671     현재 방
        LDB    A,X                      ; 67F0 e686
        STB    IO_PALBANK               ; 67F2 f72200   색을 먼저 바꾼다
        LDA    #$01                     ; 67F5 8601     배경 작업이 끝나면 0
        STA    <task_busy               ; 67F7 976a
        LDX    #room_draw_tasks         ; 67F9 8ed1bf   배경, 잔기, STEP 번호
        JSR    post_task_list           ; 67FC bd666f
        RTS                             ; 67FF 39

* ---- room_finish: 배경이 완성되면 물건을 놓고 방의 영역 표를 고른다
room_finish
        TST    <task_busy               ; 6800 0d6a     배경을 다 그릴 때까지
        BNE    loc_6828                 ; 6802 2624     아직 그리는 중
        JSR    draw_hearts              ; 6804 bd9f8d   모을 물건 표시
        LDU    #zone_list_tbl           ; 6807 cef158   방별 영역 표
        LDA    <stage                   ; 680A 9671     방 번호 x 2
        LSLA                            ; 680C 48
        LDU    A,U                      ; 680D eec6
        STU    <zone_ptr                ; 680F dfb4     기본 영역 표
        CMPA   #$08                     ; 6811 8108     방 4인가
        BNE    loc_681D                 ; 6813 2608     다른 방은 그대로
        LDB    <loops_done              ; 6815 d683     방 4는 첫 바퀴가 아니면
        BEQ    loc_681D                 ; 6817 2704     첫 바퀴면 그대로
        LEAU   <<4,U                    ; 6819 3344     다른 영역 표를 쓴다 (4바이트 뒤)
        STU    <zone_ptr                ; 681B dfb4
loc_681D
        LDU    #zone_func_tbl           ; 681D cef1f3   방별 영역 검사 루틴
        LDU    A,U                      ; 6820 eec6
        STU    <zone_func               ; 6822 dfb6     이동할 때 이 루틴으로 검사한다
        INC    <game_state              ; 6824 0c08     game_state 3
        CLR    <sub_state               ; 6826 0f0b
loc_6828
        RTS                             ; 6828 39

* ---- gs_place_player: game_state 3. 방 안의 표시를 비우고 주인공을 놓는다
gs_place_player
        LDX    #$0000                   ; 6829 8e0000   지울 값
        LDB    #$04                     ; 682C c604     2바이트 x 4 = 물건 8개 표시
        LDU    #item_taken              ; 682E ce28db   물건 획득 표시
        STX    letter_vram              ; 6831 bf28c6   글자 쓰기 위치
        CLR    letter_started           ; 6834 7f28c8   모은 글자를 처음부터 쓰게 한다
        CLR    exit_open                ; 6837 7f31fd   아직 나갈 수 없다
        CLR    rank_row                 ; 683A 7f31f5   시작 연출의 계수기 두 개
        CLR    heart_goal               ; 683D 7f31f6
loc_6840
        STX    ,U++                     ; 6840 afc1     획득 표시를 비운다
        DECB                            ; 6842 5a
        BNE    loc_6840                 ; 6843 26fb
        CLR    <blink_timer             ; 6845 0f07     깜박임 박자도 처음부터
        JSR    player_room_init         ; 6847 bd7a98   주인공(과 obj11)을 입구에 놓는다
        LDA    #$01                     ; 684A 8601     잡힌 뒤에는 START 표시를 생략하게 한다
        STA    <retry_flag              ; 684C 9782
        INC    <game_state              ; 684E 0c08     game_state 4
        CLR    <sub_state               ; 6850 0f0b
        CLR    <frame_count             ; 6852 0f21     프레임 번호를 0부터 (움직임의 박자를 맞춘다)
        CLR    <frame_lo                ; 6854 0f22
        RTS                             ; 6856 39

* ---- gs_play: game_state 4. 플레이 한 프레임
* stage_ready가 0인 동안은 시작 연출($9057)만 돈다.
gs_play LDA    <stage_ready             ; 6857 9685     시작 연출이 끝났는가
        LBEQ   stage_intro_step         ; 6859 102727fa 아직이면 연출 루틴으로
        JSR    read_player_input        ; 685D bd6cd8   조이스틱, 데모면 저장된 입력
        JSR    player_frame             ; 6860 bd7bab   주인공
        JSR    room_step                ; 6863 bdc0d2   다른 객체, 물건, 문
        JSR    room_common              ; 6866 bd9b6d   대기 시간, 난이도 상승, 잡힘, 보너스
        JSR    calc_draw_flip           ; 6869 bd98d8   화면 방향에 맞춘 뒤집기 값
        JMP    build_sprites            ; 686C 7e98e8   객체 -> sprite_buf

* ---- on_player_caught: 주인공이 잡혔다($29B2가 0이 아님). 잡힘 처리로 넘긴다 ($9B86에서 호출)
on_player_caught
        LDA    <stage                   ; 686F 9671     방 0에서만
        BNE    loc_687A                 ; 6871 2607     다른 방은 확인하지 않는다
        LDA    obj11_on                 ; 6873 b62e68   obj11이 함께 있었으면
        BEQ    loc_687A                 ; 6876 2702
        STA    <obj11_joined            ; 6878 9784     다시 시작할 때도 함께 배치한다
loc_687A
        LDA    #$06                     ; 687A 8606     game_state 6
        STA    <game_state              ; 687C 9708
        CLR    <sub_state               ; 687E 0f0b
        CLR    <sub_state2              ; 6880 0f0e
        CLR    <retry_flag              ; 6882 0f82     다시 시작할 때 START 표시부터 하게 한다
        CLR    fall_timer               ; 6884 7f31f1   잡힘 동작을 처음부터
        JSR    snd_caught               ; 6887 bdbd0a   사운드 8
        LDD    #$2030                   ; 688A cc2030   쓰러지는 소리까지 32프레임
        STA    <wait_timer              ; 688D 9706
        STB    <chase_delay             ; 688F d789     다시 시작한 뒤 추격 시작까지 48프레임
        RTS                             ; 6891 39

* ---- gs_change_room: game_state 5. 문을 나가 다음 방으로 옮긴다 (4단계, 데모와 공용)
* stage, entry_x, entry_y, entry_door_no는 문 처리($C39B)에서 이미 새 방의 값으로 바뀌어 있다.
gs_change_room
        LDA    <sub_state               ; 6892 960b     0 정리, 1 방문 기록과 화면 지우기, 2 대기, 3 다음으로
        LSLA                            ; 6894 48
        LDY    #change_room_tbl         ; 6895 108ed1cd 방 이동 단계 표
        JSR    [A,Y]                    ; 6899 adb6
        JSR    calc_draw_flip           ; 689B bd98d8   화면 방향에 맞춘 뒤집기 값
        JMP    build_sprites            ; 689E 7e98e8   객체 -> sprite_buf

* ---- change_begin: 방 안의 표시를 지우고 난이도를 올린다
* 복도(방 1, 3)로 나갈 때는 오르지 않고, 그 밖의 방에 들어갈 때마다 1씩 오른다.
change_begin
        LDD    #$0000                   ; 68A1 cc0000   지울 값
        STD    pickup_match             ; 68A4 fd28c0   물건 계수
        STD    letter_vram              ; 68A7 fd28c6   글자 쓰기 위치
        STA    letter_started           ; 68AA b728c8
        STA    clear_bonus_tick         ; 68AD b728c4   모으기 보너스 계수
        STA    clear_snd_done           ; 68B0 b728d6   모으기 완료 소리도 다시 낼 수 있게
        STA    items_placed             ; 68B3 b728e3   물건 타일을 다시 놓게 한다
        STA    hall_items_placed        ; 68B6 b728e8   복도 물건도 다시 놓게 한다
        STA    exit_open                ; 68B9 b731fd   아직 나갈 수 없다
        LDA    <stage                   ; 68BC 9671     새 방 번호
        CMPA   #$01                     ; 68BE 8101     방 1(복도)
        BEQ    loc_68D9                 ; 68C0 2717     복도면 난이도를 올리지 않는다
        CMPA   #$03                     ; 68C2 8103     방 3(복도)
        BEQ    loc_68D9                 ; 68C4 2713     복도면 난이도를 올리지 않는다
        LDB    <round_level             ; 68C6 d673     방에 들어갈 때마다 어려워진다
        INCB                            ; 68C8 5c
        CMPB   #$1F                     ; 68C9 c11f     최대 31
        BLS    loc_68CF                 ; 68CB 2302
        LDB    #$1F                     ; 68CD c61f
loc_68CF
        STB    <round_level             ; 68CF d773     새 난이도
        STB    <chase_level             ; 68D1 d774     현재 적용 값도 함께
        CMPA   #$07                     ; 68D3 8107     방 7은 마지막 연출이라 소리가 다르다
        BNE    loc_68D9                 ; 68D5 2602     방 7이 아니면 보통 소리
        BRA    loc_68E3                 ; 68D7 200a     방 이동 소리를 내지 않는다
loc_68D9
        JSR    snd_stop                 ; 68D9 bdbce2   음악 정지
        JSR    snd_room_leave           ; 68DC bdbd05   사운드 7: 방 이동
        LDA    <round_level             ; 68DF 9673     시간에 따라 오른 값을 버리고 기본값으로 되돌린다
        STA    <chase_level             ; 68E1 9774
loc_68E3
        INC    <sub_state               ; 68E3 0c0b
        RTS                             ; 68E5 39

* ---- change_enter: 방문 횟수를 세고 화면을 지운다. 방 7이면 마지막 연출로
change_enter
        LDA    <stage                   ; 68E6 9671     새 방 번호
        CMPA   #$07                     ; 68E8 8107     방 7 = 한 바퀴의 끝
        BNE    loc_68F4                 ; 68EA 2608
        LDU    #ending_tbl              ; 68EC ced1d5   연출 4단계 표
        LDA    <sub_state2              ; 68EF 960e     연출 단계 번호
        LSLA                            ; 68F1 48
        JMP    [A,U]                    ; 68F2 6ed6     해당 단계로
loc_68F4
        JSR    count_room_visit         ; 68F4 bd8c96   새 방의 방문 횟수 +1
        LDD    #$0000                   ; 68F7 cc0000
        STD    pickup_match             ; 68FA fd28c0   물건 계수
        STA    door_bonus_done          ; 68FD b728d4   용도 미확인 표시 ($A3EB 등에서 사용)
        STA    clear_bonus_tick         ; 6900 b728c4
        STD    clear_snd_done           ; 6903 fd28d6   모으기 효과음과 다음 바이트
        STA    items_placed             ; 6906 b728e3   새 방의 물건을 놓게 한다
        STD    hall_items_placed        ; 6909 fd28e8   복도 물건 표시와 다음 바이트
        BRA    change_clear             ; 690C 205f

* ---- ending_play: 방 7의 연출을 진행하고, 끝나면 다음 바퀴의 출발 위치를 정한다
ending_play
        JSR    ending_scene             ; 690E bdbf82   연출 한 프레임
        LDA    ending_done              ; 6911 b62eea   연출이 끝났는가
        BEQ    loc_6944                 ; 6914 272e     아직 연출 중
        JSR    clear_objects            ; 6916 bd6a62   연출 객체를 치운다
        LDA    #$10                     ; 6919 8610     다음 방에서 추격 시작까지 16프레임
        STA    <chase_delay             ; 691B 9789
        LDA    #$48                     ; 691D 8648     나타날 X = $48
        STA    <entry_x                 ; 691F 9787     entry_x
        LDA    #$B4                     ; 6921 86b4     나타날 Y = $B4
        STA    <entry_y                 ; 6923 9788     entry_y
        LDA    #$01                     ; 6925 8601     문 번호 1에서 나온 것으로
        STA    <entry_door_no           ; 6927 978c
        LDB    <round_level             ; 6929 d673     바퀴를 마치면 난이도를 조금 낮춘다
        CMPB   #$02                     ; 692B c102     2보다 작으면 그대로
        BCS    loc_6933                 ; 692D 2504
        SUBB   #$02                     ; 692F c002     2단계 낮춤
        STB    <round_level             ; 6931 d773     다음 바퀴의 기본 난이도
loc_6933
        INC    <task_busy               ; 6933 0c6a     작업이 끝나면 0
        LDD    #$00C0                   ; 6935 cc00c0   작업 0: 화면 지우기
        JSR    post_task                ; 6938 bd665c
        INC    <sub_state2              ; 693B 0c0e
        RTS                             ; 693D 39

* ---- ending_wait: 화면이 지워지기를 기다린다
ending_wait
        TST    <task_busy               ; 693E 0d6a     아직 지우는 중인지
        BNE    loc_6944                 ; 6940 2602     아직 지우는 중
        INC    <sub_state2              ; 6942 0c0e
loc_6944
        RTS                             ; 6944 39

* ---- ending_skip: 한 프레임 쉬고 다음 단계로
ending_skip
        INC    <sub_state2              ; 6945 0c0e
        RTS                             ; 6947 39

* ---- ending_next_lap: 다음 바퀴(STEP)를 시작한다. 첫 방은 바퀴 번호에 따라 정해진다
ending_next_lap
        LDU    #lap_first_room_tbl      ; 6948 ced1dd   바퀴별 첫 방: 4, 5, 5, 0
        LDA    <loops_done              ; 694B 9683     loops_done는 방이 아니라 마친 바퀴 수를 센다 (화면에는 +1하여 STEP으로 표시)
        ANDA   #$03                     ; 694D 8403     네 바퀴마다 되풀이
        LDA    A,U                      ; 694F a6c6
        STA    <stage                   ; 6951 9771     첫 방 번호
        CLR    <retry_flag              ; 6953 0f82     새 방으로 시작
        CLR    <obj11_joined            ; 6955 0f84     obj11 없이 시작
        CLR    <secret_flags            ; 6957 0f91     방 안 사건 표시도 비운다
        INC    <loops_done              ; 6959 0c83     한 바퀴 완료
        BSR    clear_lap_work           ; 695B 8d21     바퀴마다 지우는 6바이트
        LDD    #$0000                   ; 695D cc0000
        STD    <visits_room0            ; 6960 dd8d     네 방의 방문 횟수를 0으로
        STD    <visits_room5            ; 6962 dd8f     방 5와 방 2
        STA    items_placed             ; 6964 b728e3
        STD    hall_items_placed        ; 6967 fd28e8
        JSR    count_room_visit         ; 696A bd8c96   첫 방의 방문 횟수를 1로
change_clear
        JSR    clear_sprite_buf         ; 696D bd6783   스프라이트와 객체를 모두 치운다
        JSR    clear_objects            ; 6970 bd6a62
        INC    <task_busy               ; 6973 0c6a     작업이 끝나면 0
        LDD    #$00C0                   ; 6975 cc00c0   작업 0: 화면 지우기
        JSR    post_task                ; 6978 bd665c
        INC    <sub_state               ; 697B 0c0b
        RTS                             ; 697D 39

* ---- clear_lap_work: $2B00-$2B05를 지운다 (용도 미확인)
clear_lap_work
        LDU    #obj_work                ; 697E ce2b00
        LDD    #$0006                   ; 6981 cc0006   A = 0, B = 6바이트
loc_6984
        STA    ,U+                      ; 6984 a7c0
        DECB                            ; 6986 5a
        BNE    loc_6984                 ; 6987 26fb
        RTS                             ; 6989 39

* ---- change_wait: 화면이 지워지기를 기다린다
change_wait
        TST    <task_busy               ; 698A 0d6a     아직 지우는 중인지
        BNE    loc_6990                 ; 698C 2602     아직 지우는 중
        INC    <sub_state               ; 698E 0c0b
loc_6990
        RTS                             ; 6990 39

* ---- change_go: 새 방 불러오기로 넘긴다
change_go
        LDA    #$02                     ; 6991 8602     game_state 2
        STA    <game_state              ; 6993 9708     방 불러오기
        CLR    <sub_state               ; 6995 0f0b     처음 단계부터
        CLR    <sub_state2              ; 6997 0f0e
        RTS                             ; 6999 39

* ---- gs_caught: game_state 6. 주인공이 잡힌 뒤의 처리 (4단계, 데모와 공용)
gs_caught
        LDA    <sub_state               ; 699A 960b     0 동작, 1 통과, 2 잔기 줄이기, 3 대기
        LSLA                            ; 699C 48
        LDY    #caught_tbl              ; 699D 108ed1e1 잡힘 단계 표
        JSR    [A,Y]                    ; 69A1 adb6
        JSR    calc_draw_flip           ; 69A3 bd98d8   화면 방향에 맞춘 뒤집기 값
        JMP    build_sprites            ; 69A6 7e98e8   객체 -> sprite_buf

* ---- caught_anim: 잡힌 동작을 128프레임 보여주고 방 안의 표시를 비운다
caught_anim
        LDD    #$0004                   ; 69A9 cc0004   B = 물건 획득 표시 4워드
        LDU    #$0000                   ; 69AC ce0000
        STU    letter_vram              ; 69AF ff28c6   글자 쓰기 위치
        STU    letter_x                 ; 69B2 ff28cd
        STA    letter_started           ; 69B5 b728c8   글자 쓰기를 처음부터
        STU    pickup_match             ; 69B8 ff28c0   물건 계수
        STA    clear_bonus_tick         ; 69BB b728c4   모으기 보너스 계수
        STU    clear_snd_done           ; 69BE ff28d6
        STA    heart_fly                ; 69C1 b728d1
        STA    items_placed             ; 69C4 b728e3   물건을 다시 놓게 한다
        STA    hall_items_placed        ; 69C7 b728e8   복도 물건도 다시 놓게 한다
        STA    exit_open                ; 69CA b731fd   아직 나갈 수 없다
        LDX    #item_taken              ; 69CD 8e28db
loc_69D0
        STU    ,X++                     ; 69D0 ef81     모은 물건을 모두 잃는다
        DECB                            ; 69D2 5a
        BNE    loc_69D0                 ; 69D3 26fb
        LDB    <round_level             ; 69D5 d673     시간에 따라 오른 난이도를 되돌린다
        STB    <chase_level             ; 69D7 d774     방에 들어올 때의 값으로
        DEC    <wait_timer              ; 69D9 0a06     잡힌 지 32프레임째에
        BNE    loc_69E0                 ; 69DB 2603
        JSR    snd_miss                 ; 69DD bdbd46   사운드 $14
loc_69E0
        LDX    #obj0_ix                 ; 69E0 8e2c10   주인공
        LDD    #obj0_on                 ; 69E3 cc2c00   상대 객체 포인터를 주인공 자신으로 (잡힘 동작이 이 객체의 X를 기준으로 삼는다)
        STD    <<6,X                    ; 69E6 ed06     객체 +$16
        LDA    obj1_dir                 ; 69E8 b62c45   잡은 상대가 보던 방향
        STA    caught_side              ; 69EB b731f0   쓰러지는 쪽을 정한다
        JSR    player_caught_anim       ; 69EE bd89ce   잡힌 동작 한 프레임
        LDU    #sub0_ix                 ; 69F1 ce2fc8   작은 객체 0을
        LDX    #obj1_ix                 ; 69F4 8e2c48
        JSR    show_teacher_mark        ; 69F7 bda8a2   obj1 머리 위에서 깜박이는 표시로 쓴다
        LDA    fall_timer               ; 69FA b631f1   동작이 진행된 프레임 수
        CMPA   #$80                     ; 69FD 8180     128프레임
        BNE    loc_6A13                 ; 69FF 2612     아직 동작 중
        LDA    <stage                   ; 6A01 9671     방 2에서
        CMPA   #$02                     ; 6A03 8102
        BNE    loc_6A0F                 ; 6A05 2608
        LDA    <visits_stage2           ; 6A07 9690     아직 물건을 모으던 방문이면
        CMPA   #$02                     ; 6A09 8102
        BCC    loc_6A0F                 ; 6A0B 2402     두 번째 방문부터는 유지
        CLR    <obj11_joined            ; 6A0D 0f84     obj11을 함께 배치하지 않는다
loc_6A0F
        INC    <sub_state               ; 6A0F 0c0b
        CLR    <player_caught           ; 6A11 0fb2     잡힘 표시 해제
loc_6A13
        RTS                             ; 6A13 39

* ---- caught_skip: 하는 일 없이 다음 단계로
caught_skip
        INC    <sub_state               ; 6A14 0c0b
        RTS                             ; 6A16 39

* ---- caught_lose_life: 잔기를 줄인다. 0이면 "GAME OVER"를 띄운다
caught_lose_life
        LDA    #$30                     ; 6A17 8630     48프레임 뒤 다시 시작
        STA    <wait_timer              ; 6A19 9706
        DEC    <player_state            ; 6A1B 0a70     남은 잔기
        BNE    loc_6A52                 ; 6A1D 2633     남았으면 바로 다음 단계
        CLRA                            ; 6A1F 4f
        LDU    #$0000                   ; 6A20 ce0000
        STA    push_dir                 ; 6A23 b731f2
        STU    <visits_room0            ; 6A26 df8d     방 방문 기록을 지운다
        STU    <visits_room5            ; 6A28 df8f     방 5와 방 2
        STU    <door_item_done3         ; 6A2A df99     obj11 등의 진행 표시 ($2993-$299A)
        STU    <items_hall1             ; 6A2C df93     방 1의 물건 표시부터
        STU    <items_hall1_c           ; 6A2E df95
        STU    <items_hall3_b           ; 6A30 df97     $2997-$2998
        LDA    #$FE                     ; 6A32 86fe     게임 오버는 254프레임 보여준다
        STA    <wait_timer              ; 6A34 9706
        JSR    snd_game_over            ; 6A36 bdbd55   사운드 $17
        LDD    #$02D0                   ; 6A39 cc02d0   글자색 $D0
        JSR    post_task                ; 6A3C bd665c
        LDD    #$0102                   ; 6A3F cc0102   "GAME  OVER"
        JSR    post_task                ; 6A42 bd665c
        LDD    #$0100                   ; 6A45 cc0100   "PLAYER ONE"
        TST    <cur_player              ; 6A48 0d1e
        BEQ    loc_6A4F                 ; 6A4A 2703
        LDD    #$0101                   ; 6A4C cc0101   "PLAYER TWO"
loc_6A4F
        JSR    post_task                ; 6A4F bd665c   누구의 게임이 끝났는지 표시
loc_6A52
        INC    <sub_state               ; 6A52 0c0b
        RTS                             ; 6A54 39

* ---- caught_wait: 시간이 지나면 game_state 7로 (데모에서는 demo_end)
caught_wait
        DEC    <wait_timer              ; 6A55 0a06
        BNE    loc_6A61                 ; 6A57 2608     아직 기다리는 중
        BSR    clear_objects            ; 6A59 8d07     객체를 치운다
        INC    <game_state              ; 6A5B 0c08     game_state 7
        CLR    <sub_state               ; 6A5D 0f0b
        CLR    <sub_state2              ; 6A5F 0f0e
loc_6A61
        RTS                             ; 6A61 39

* ---- clear_objects: 객체 작업 영역 $2B00-$31EF를 모두 0으로
clear_objects
        LDX    #obj_work                ; 6A62 8e2b00
        LDU    #$0000                   ; 6A65 ce0000
loc_6A68
        STU    ,X++                     ; 6A68 ef81
        CMPX   #caught_side             ; 6A6A 8c31f0   객체 영역의 끝
        BCS    loc_6A68                 ; 6A6D 25f9     $31EF까지
        CLR    <enter_step              ; 6A6F 0f86     추격 시작 표시도 끈다
        RTS                             ; 6A71 39
