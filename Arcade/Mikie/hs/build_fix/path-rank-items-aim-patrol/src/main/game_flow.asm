* game_flow.asm - $6636 부터

* ---- state_game: main_state 2. game_state에 따라 게임을 진행한다
* 0 새 게임, 1 차례 시작, 2 방 불러오기, 3 주인공 배치, 4 플레이, 5 방 이동, 6 잡힘, 7 게임 오버/차례 바꿈.
state_game
        LDA    <game_state              ; 6636 9608     현재 단계
        LSLA                            ; 6638 48
        LDX    #game_state_tbl          ; 6639 8ecfd4   8단계 표
        JMP    [A,X]                    ; 663C 6e96     끝나면 바로 IRQ로 돌아간다

* ---- bad_copy_crash: 복제 방지에 걸렸을 때. 일부러 폭주시킨다
* A, X에 남은 값을 작업 목록으로 넘긴 뒤 $0400(코드가 없는 주소)으로 뛴다.
bad_copy_crash
        BSR    post_task_list           ; 663E 8d16     X가 목록이 아니므로 엉뚱한 작업이 큐를 채운다
        LBRA   $0400                    ; 6640 169dbd   돌아오지 않는다

* ---- post_task: 작업 큐에 작업 하나를 넣는다. A = 작업 번호, B = 인자
* Y만 바뀐다. 큐(32칸)가 가득 찼는지는 검사하지 않는다.
post_task
        LDY    <task_wr                 ; 6643 109e12   쓸 자리
        STD    ,Y++                     ; 6646 eda1     번호와 인자
        CMPY   #$2A7F                   ; 6648 108c2a7f 큐의 끝을 넘으면
        BLS    loc_6652                 ; 664C 2304
        LDY    #task_queue              ; 664E 108e2a40 처음으로 돌아간다
loc_6652
        STY    <task_wr                 ; 6652 109f12   다음에 쓸 자리
loc_6655
        RTS                             ; 6655 39

* ---- post_task_list: X가 가리키는 (번호, 인자) 목록을 $FF가 나올 때까지 큐에 넣는다
post_task_list
        LDD    ,X++                     ; 6656 ec81     번호와 인자
        CMPA   #$FF                     ; 6658 81ff     $FF = 목록의 끝
        BEQ    loc_6655                 ; 665A 27f9     목록 끝
        BSR    post_task                ; 665C 8de5     하나 넣고 다음으로
        BRA    post_task_list           ; 665E 20f6

* ---- anim_set: 새 애니메이션을 시작한다. X = 객체+$10, U = 포인터 표, B = 번호
* 첫 프레임을 바로 적용하기 위해 anim_step으로 이어진다.
anim_set
        LSLB                            ; 6660 58       포인터는 2바이트
        LDD    B,U                      ; 6661 ecc5     프레임 열의 주소
        STD    <<-6,X                   ; 6663 ed1a     객체 +$0A: 애니메이션 포인터
        CLR    <<-4,X                   ; 6665 6f1c     시간을 0으로 하여 바로 첫 프레임을 읽는다

* ---- anim_step: 애니메이션을 한 프레임 진행한다. X = 객체+$10
* 프레임 형식: 타일1, 속성, 타일2, 시간. 시간의 비트 7이 1이면 뒤의 2바이트가 다음 프레임 주소(반복).
* 한 프레임은 시간+1번의 호출 동안 유지된다.
anim_step
        LDB    <<-4,X                   ; 6667 e61c     남은 시간
        BNE    loc_6692                 ; 6669 2627     남았으면 줄이기만 한다
        LDY    <<-6,X                   ; 666B 10ae1a   다음 프레임 데이터
        LDD    ,Y++                     ; 666E eca1     A = 첫 스프라이트 타일, B = 속성
        STA    <<-8,X                   ; 6670 a718     +8: 타일
        LDA    <<-7,X                   ; 6672 a619     색(하위 4비트)은 객체가 가진 값을 지킨다
        ANDA   #$0F                     ; 6674 840f
        STA    <<-7,X                   ; 6676 a719
        ANDB   #$F0                     ; 6678 c4f0     뒤집기와 타일 비트만 데이터에서 가져온다
        ORB    <<-7,X                   ; 667A ea19
        STB    <<-7,X                   ; 667C e719     +9: 합친 속성
        LDA    ,Y+                      ; 667E a6a0     둘째 스프라이트 타일
        STD    <$20,X                   ; 6680 ed8820   +$30, +$31: 타일과 같은 속성
        LDB    ,Y+                      ; 6683 e6a0     이 프레임의 시간
        BPL    loc_668C                 ; 6685 2a05     비트 7이 0이면 다음 데이터가 이어진다
        LDY    ,Y++                     ; 6687 10aea1   반복할 프레임의 주소
        ANDB   #$7F                     ; 668A c47f     시간 값만 남긴다
loc_668C
        STB    <<-4,X                   ; 668C e71c     +$0C: 남은 시간
        STY    <<-6,X                   ; 668E 10af1a   +$0A: 다음에 읽을 곳
        RTS                             ; 6691 39
loc_6692
        DEC    <<-4,X                   ; 6692 6a1c     1프레임 지남
        RTS                             ; 6694 39

* ---- gs_new_game: game_state 0. 새 게임 준비 (3단계)
gs_new_game
        LDA    <sub_state               ; 6695 960b     0 초기화, 1 화면 지우기 요청, 2 대기
        LSLA                            ; 6697 48
        LDY    #new_game_tbl            ; 6698 108ecfe4 새 게임 단계 표
        JMP    [A,Y]                    ; 669C 6eb6     해당 단계로

* ---- new_game_init: 두 플레이어의 상태를 모두 초기값으로 만든다
new_game_init
        JSR    clear_objects            ; 669E bd6a4d   객체 비우기
        JSR    clear_sprite_buf         ; 66A1 bd676c   스프라이트 치우기
clear_players
        LDA    #$38                     ; 66A4 8638     상태 블록 $38바이트
        LDX    #player_state            ; 66A6 8e2970   지금 플레이어
        LDY    #other_player            ; 66A9 108e2ac0 다른 플레이어
        CLRB                            ; 66AD 5f       0으로 채운다
clear_players_loop
        STB    ,X+                      ; 66AE e780     점수까지 한꺼번에 지운다
        STB    ,Y+                      ; 66B0 e7a0     다른 플레이어도 같은 자리
        DECA                            ; 66B2 4a
        BNE    clear_players_loop       ; 66B3 26f9     $38바이트
        LDA    <difficulty              ; 66B5 9643     DIP 스위치 난이도
        TFR    A,B                      ; 66B7 1f89
        STD    <round_level             ; 66B9 dd73     round_level과 chase_level을 같은 값으로
        STD    other_level              ; 66BB fd2ac3   다른 플레이어도 같게
        LDA    <lives_setting           ; 66BE 963f     DIP 스위치 잔기
        STA    <player_state            ; 66C0 9770
        STA    other_player             ; 66C2 b72ac0   다른 플레이어의 잔기
        LDU    #$0000                   ; 66C5 ce0000   지울 값
        STU    <visits_room0            ; 66C8 df8d     방 방문 횟수 4개를 지운다
        STU    <visits_room5            ; 66CA df8f     방 5와 방 2
        STU    pickup_match             ; 66CC ff28c0   방 안 표시와 계수기
        STU    other_visits0            ; 66CF ff2add   다른 플레이어의 방문 횟수 4개
        STU    other_visits5            ; 66D2 ff2adf
        CLR    clear_bonus_tick         ; 66D5 7f28c4   모으기 보너스 계수
        CLR    clear_snd_done           ; 66D8 7f28d6
        LDA    #$01                     ; 66DB 8601     게임은 방 0의 첫 방문에서 시작한다
        STA    <visits_room0            ; 66DD 978d     1 = 물건을 모으는 단계
        STA    other_visits0            ; 66DF b72add   다른 플레이어도 같게
        LDA    #$1E                     ; 66E2 861e     보너스 계수를 "이미 끝남"($1E)으로
        STA    intro_bonus_cnt          ; 66E4 b728d8
        LDX    #extend_first            ; 66E7 8e2948   DIP에서 읽은 첫 보너스 점수
        LDU    #next_bonus              ; 66EA ce2976   현재 플레이어의 다음 보너스 점수
        LDY    #other_next_extend       ; 66ED 108e2ac6 다른 플레이어의 다음 보너스 점수
        CLR    <<-1,U                   ; 66F1 6f5f     보너스를 아직 받지 않음
        CLR    <<-1,Y                   ; 66F3 6f3f     다른 플레이어도 같게
        LDD    ,X++                     ; 66F5 ec81     앞의 2바이트
        STD    ,U++                     ; 66F7 edc1     현재 플레이어
        STD    ,Y++                     ; 66F9 eda1     다른 플레이어
        LDB    ,X                       ; 66FB e684     셋째 바이트
        STB    ,U                       ; 66FD e7c4
        STB    ,Y                       ; 66FF e7a4
        CLR    <cur_player              ; 6701 0f1e     1P부터
        INC    <sub_state               ; 6703 0c0b     다음 단계
        RTS                             ; 6705 39

* ---- new_game_clear: 화면 지우기를 요청한다
new_game_clear
        INC    <task_busy               ; 6706 0c6a     작업이 끝나면 0
        INC    <sub_state               ; 6708 0c0b
        LDD    #$00C0                   ; 670A cc00c0   작업 0: 화면 지우기
        JMP    post_task                ; 670D 7e6643
        RTS                             ; 6710 39       도달하지 않는 명령

* ---- new_game_wait: 화면이 지워지면 차례 시작으로
new_game_wait
        TST    <task_busy               ; 6711 0d6a     아직 지우는 중인지
        BNE    loc_6722                 ; 6713 260d     아직 지우는 중
        JSR    snd_game_start           ; 6715 bdbcc6   사운드 3
        INC    <game_state              ; 6718 0c08     game_state 1
        CLR    <sub_state               ; 671A 0f0b
        LDD    #$3202                   ; 671C cc3202   용도 미확인 (읽는 곳이 없음)
        STD    unk_3200                 ; 671F fd3200
loc_6722
        RTS                             ; 6722 39

* ---- gs_turn_start: game_state 1. 플레이어 차례 시작. 화면을 지우고 방향을 맞춘다 (3단계)
gs_turn_start
        LDA    <sub_state               ; 6723 960b     0 화면 지우기, 1 방향 맞추기, 2 다음으로
        LSLA                            ; 6725 48
        LDY    #turn_start_tbl          ; 6726 108ecfea 차례 시작 단계 표
        JMP    [A,Y]                    ; 672A 6eb6     해당 단계로

* ---- turn_clear: 화면 지우기를 요청한다
turn_clear
        LDA    #$01                     ; 672C 8601     작업이 끝나면 0
        STA    <task_busy               ; 672E 976a
        LDD    #$00C0                   ; 6730 cc00c0   작업 0: 화면 지우기
        JSR    post_task                ; 6733 bd6643
        INC    <sub_state               ; 6736 0c0b
        RTS                             ; 6738 39

* ---- turn_set_flip: 2P 차례이고 테이블형이면 화면을 뒤집는다
turn_set_flip
        TST    <task_busy               ; 6739 0d6a     화면이 다 지워진 뒤에
        BNE    loc_675B                 ; 673B 261e     아직 지우는 중
        LDA    #$01                     ; 673D 8601     기본값: 뒤집지 않음
        LDB    <cur_player              ; 673F d61e     2P 차례이고
        ANDB   <cocktail_mode           ; 6741 d442     변수 cocktail_mode가 1일 때만(= 테이블형, $614E 설명 참고)
        BEQ    loc_6748                 ; 6743 2703     1P이거나 업라이트면 그대로
        CLRA                            ; 6745 4f       뒤집는다
        CLR    <wait_timer              ; 6746 0f06
loc_6748
        LDB    IO_DSW3                  ; 6748 f62403   DSW3 비트 0 = 화면 뒤집기
        ANDB   #$01                     ; 674B c401
        BNE    loc_6751                 ; 674D 2602     OFF면 그대로
        EORA   #$01                     ; 674F 8801     ON이면 반대로
loc_6751
        STA    IO_FLIP                  ; 6751 b72006   화면 방향 확정
        LDA    #$FC                     ; 6754 86fc     $2300에 늘 쓰는 값
        STA    IO_2300                  ; 6756 b72300
        INC    <sub_state               ; 6759 0c0b
loc_675B
        RTS                             ; 675B 39

* ---- turn_go: 단계 번호를 정리하고 방 불러오기로
turn_go INC    <game_state              ; 675C 0c08     game_state 2
        CLR    <sub_state               ; 675E 0f0b
        CLR    <sub_state2              ; 6760 0f0e
        RTS                             ; 6762 39

* ---- gs_load_room: game_state 2. 방 하나를 준비한다 (5단계, 데모와 공용)
gs_load_room
        LDA    <sub_state               ; 6763 960b     0 START 표시, 1 대기와 음악, 2 객체, 3 배경, 4 마무리
        LDY    #load_room_tbl           ; 6765 108ecff0 방 불러오기 단계 표
        LSLA                            ; 6769 48
        JMP    [A,Y]                    ; 676A 6eb6     해당 단계로

* ---- clear_sprite_buf: 스프라이트 버퍼 36항목을 0으로 지운다
* 버퍼의 마지막 두 항목($3760-$3767)은 지우지 않는다.
clear_sprite_buf
        LDY    #$0000                   ; 676C 108e0000 한 번에 4바이트씩
        LDX    #$0000                   ; 6770 8e0000
        LDU    #sprite_buf_end36        ; 6773 ce3760   버퍼 끝에서 앞으로 밀어 넣는다
        LDA    #$24                     ; 6776 8624     36항목
loc_6778
        PSHU   Y,X                      ; 6778 3630     0 네 바이트
        DECA                            ; 677A 4a
        BNE    loc_6778                 ; 677B 26fb
        RTS                             ; 677D 39

* ---- room_show_start: 방을 처음 시작할 때 "START"와 플레이어 이름을 보여준다
room_show_start
        INC    <sub_state               ; 677E 0c0b
        LDA    #$04                     ; 6780 8604     다시 시작이면 4프레임만 기다린다
        LDB    <retry_flag              ; 6782 d682     이 방을 이미 시작했는가
        BNE    loc_6794                 ; 6784 260e     다시 시작이면 START를 띄우지 않는다
        LDD    #$02C0                   ; 6786 cc02c0   글자색 $C0
        JSR    post_task                ; 6789 bd6643
        LDD    #$010B                   ; 678C cc010b   메시지 $0B: "START"
        JSR    post_task                ; 678F bd6643
        LDA    #$50                     ; 6792 8650     80프레임 보여준다
loc_6794
        STA    <wait_timer              ; 6794 9706
        LDX    #room_start_tasks        ; 6796 8ecffa   남은 잔기와 글자색
        JSR    post_task_list           ; 6799 bd6656   화면 작업 요청
        TST    <two_players             ; 679C 0d1f     2인용이면 누구 차례인지도 표시
        BEQ    loc_67AD                 ; 679E 270d     1인용은 생략
        LDD    #$0100                   ; 67A0 cc0100   "PLAYER ONE"
        TST    <cur_player              ; 67A3 0d1e
        BEQ    loc_67AA                 ; 67A5 2703
        LDD    #$0101                   ; 67A7 cc0101   "PLAYER TWO"
loc_67AA
        JMP    post_task                ; 67AA 7e6643
loc_67AD
        RTS                             ; 67AD 39

* ---- room_wait_music: 표시 시간이 지나면 방의 음악을 튼다
room_wait_music
        DEC    <wait_timer              ; 67AE 0a06     표시 시간
        BNE    loc_67B6                 ; 67B0 2604     아직 표시 중
        BSR    play_room_music          ; 67B2 8d03     음악 시작
        INC    <sub_state               ; 67B4 0c0b
loc_67B6
        RTS                             ; 67B6 39

* ---- play_room_music: 소리를 멈추고 현재 방의 음악을 요청한다
play_room_music
        JSR    snd_stop                 ; 67B7 bdbcbc   사운드 0 = 정지
        LDB    <stage                   ; 67BA d671     방 번호로
        LSLB                            ; 67BC 58
        LDY    #room_music_tbl          ; 67BD 108ecfff 음악 요청 루틴 표
        JSR    [B,Y]                    ; 67C1 adb5     해당 방의 음악
        RTS                             ; 67C3 39

* ---- room_load_objects: 방의 등장 객체를 배치한다
room_load_objects
        CLR    <player_caught           ; 67C4 0fb2     잡힘 표시 해제
        JSR    init_room_objects        ; 67C6 bd7793   방별 객체 배치
        LDD    #$3202                   ; 67C9 cc3202   용도 미확인 (읽는 곳이 없음)
        STD    unk_3200                 ; 67CC fd3200
        INC    <sub_state               ; 67CF 0c0b
        RTS                             ; 67D1 39

* ---- room_draw: 방의 팔레트를 고르고 배경 그리기를 요청한다
room_draw
        INC    <sub_state               ; 67D2 0c0b
        LDX    #room_palette_tbl        ; 67D4 8ed014   방별 팔레트 뱅크
        LDA    <stage                   ; 67D7 9671     현재 방
        LDB    A,X                      ; 67D9 e686
        STB    IO_PALBANK               ; 67DB f72200   색을 먼저 바꾼다
        LDA    #$01                     ; 67DE 8601     배경 작업이 끝나면 0
        STA    <task_busy               ; 67E0 976a
        LDX    #room_draw_tasks         ; 67E2 8ed00d   배경, 잔기, STEP 번호
        JSR    post_task_list           ; 67E5 bd6656
        RTS                             ; 67E8 39

* ---- room_finish: 배경이 완성되면 물건을 놓고 방의 영역 표를 고른다
room_finish
        TST    <task_busy               ; 67E9 0d6a     배경을 다 그릴 때까지
        BNE    loc_6811                 ; 67EB 2624     아직 그리는 중
        JSR    draw_hearts              ; 67ED bd9f92   모을 물건 표시
        LDU    #zone_list_tbl           ; 67F0 ceef9c   방별 영역 표
        LDA    <stage                   ; 67F3 9671     방 번호 x 2
        LSLA                            ; 67F5 48
        LDU    A,U                      ; 67F6 eec6
        STU    <zone_ptr                ; 67F8 dfb4     기본 영역 표
        CMPA   #$08                     ; 67FA 8108     방 4인가
        BNE    loc_6806                 ; 67FC 2608     다른 방은 그대로
        LDB    <loops_done              ; 67FE d683     방 4는 첫 바퀴가 아니면
        BEQ    loc_6806                 ; 6800 2704     첫 바퀴면 그대로
        LEAU   <<4,U                    ; 6802 3344     다른 영역 표를 쓴다 (4바이트 뒤)
        STU    <zone_ptr                ; 6804 dfb4
loc_6806
        LDU    #zone_func_tbl           ; 6806 cef037   방별 영역 검사 루틴
        LDU    A,U                      ; 6809 eec6
        STU    <zone_func               ; 680B dfb6     이동할 때 이 루틴으로 검사한다
        INC    <game_state              ; 680D 0c08     game_state 3
        CLR    <sub_state               ; 680F 0f0b
loc_6811
        RTS                             ; 6811 39

* ---- gs_place_player: game_state 3. 방 안의 표시를 비우고 주인공을 놓는다
gs_place_player
        LDX    #$0000                   ; 6812 8e0000   지울 값
        LDB    #$04                     ; 6815 c604     2바이트 x 4 = 물건 8개 표시
        LDU    #item_taken              ; 6817 ce28db   물건 획득 표시
        STX    letter_vram              ; 681A bf28c6   글자 쓰기 위치
        CLR    letter_started           ; 681D 7f28c8   모은 글자를 처음부터 쓰게 한다
        CLR    exit_open                ; 6820 7f31fd   아직 나갈 수 없다
        CLR    rank_row                 ; 6823 7f31f5   시작 연출의 계수기 두 개
        CLR    heart_goal               ; 6826 7f31f6
loc_6829
        STX    ,U++                     ; 6829 afc1     획득 표시를 비운다
        DECB                            ; 682B 5a
        BNE    loc_6829                 ; 682C 26fb
        CLR    <blink_timer             ; 682E 0f07     깜박임 박자도 처음부터
        JSR    player_room_init         ; 6830 bd7a83   주인공(과 obj11)을 입구에 놓는다
        LDA    #$01                     ; 6833 8601     잡힌 뒤에는 START 표시를 생략하게 한다
        STA    <retry_flag              ; 6835 9782
        INC    <game_state              ; 6837 0c08     game_state 4
        CLR    <sub_state               ; 6839 0f0b
        CLR    <frame_count             ; 683B 0f21     프레임 번호를 0부터 (움직임의 박자를 맞춘다)
        CLR    <frame_lo                ; 683D 0f22
        RTS                             ; 683F 39

* ---- gs_play: game_state 4. 플레이 한 프레임
* stage_ready가 0인 동안은 시작 연출($9057)만 돈다.
gs_play LDA    <stage_ready             ; 6840 9685     시작 연출이 끝났는가
        LBEQ   stage_intro_step         ; 6842 10272808 아직이면 연출 루틴으로
        JSR    read_player_input        ; 6846 bd6cc3   조이스틱, 데모면 저장된 입력
        JSR    player_frame             ; 6849 bd7b96   주인공
        JSR    room_step                ; 684C bdbfcb   다른 객체, 물건, 문
        JSR    room_common              ; 684F bd9b7f   대기 시간, 난이도 상승, 잡힘, 보너스
        JSR    calc_draw_flip           ; 6852 bd98ea   화면 방향에 맞춘 뒤집기 값
        JMP    build_sprites            ; 6855 7e98fa   객체 -> sprite_buf

* ---- on_player_caught: 주인공이 잡혔다($29B2가 0이 아님). 잡힘 처리로 넘긴다 ($9B98에서 호출)
on_player_caught
        LDA    <stage                   ; 6858 9671     방 0에서만
        BNE    loc_6863                 ; 685A 2607     다른 방은 확인하지 않는다
        LDA    obj11_on                 ; 685C b62e68   obj11이 함께 있었으면
        BEQ    loc_6863                 ; 685F 2702
        STA    <obj11_joined            ; 6861 9784     다시 시작할 때도 함께 배치한다
loc_6863
        LDA    #$06                     ; 6863 8606     game_state 6
        STA    <game_state              ; 6865 9708
        CLR    <sub_state               ; 6867 0f0b
        CLR    <sub_state2              ; 6869 0f0e
        CLR    <retry_flag              ; 686B 0f82     다시 시작할 때 START 표시부터 하게 한다
        CLR    fall_timer               ; 686D 7f31f1   잡힘 동작을 처음부터
        JSR    snd_caught               ; 6870 bdbce4   사운드 8
        LDD    #$2030                   ; 6873 cc2030   쓰러지는 소리까지 32프레임
        STA    <wait_timer              ; 6876 9706
        STB    <chase_delay             ; 6878 d789     다시 시작한 뒤 추격 시작까지 48프레임
        RTS                             ; 687A 39

* ---- gs_change_room: game_state 5. 문을 나가 다음 방으로 옮긴다 (4단계, 데모와 공용)
* stage, entry_x, entry_y, entry_door_no는 문 처리($C294)에서 이미 새 방의 값으로 바뀌어 있다.
gs_change_room
        LDA    <sub_state               ; 687B 960b     0 정리, 1 방문 기록과 화면 지우기, 2 대기, 3 다음으로
        LSLA                            ; 687D 48
        LDY    #change_room_tbl         ; 687E 108ed01b 방 이동 단계 표
        JSR    [A,Y]                    ; 6882 adb6
        JSR    calc_draw_flip           ; 6884 bd98ea   화면 방향에 맞춘 뒤집기 값
        JMP    build_sprites            ; 6887 7e98fa   객체 -> sprite_buf

* ---- change_begin: 방 안의 표시를 지우고 난이도를 올린다
* 복도(방 1, 3)로 나갈 때는 오르지 않고, 그 밖의 방에 들어갈 때마다 1씩 오른다.
change_begin
        LDD    #$0000                   ; 688A cc0000   지울 값
        STD    pickup_match             ; 688D fd28c0   물건 계수
        STD    letter_vram              ; 6890 fd28c6   글자 쓰기 위치
        STA    letter_started           ; 6893 b728c8
        STA    clear_bonus_tick         ; 6896 b728c4   모으기 보너스 계수
        STA    clear_snd_done           ; 6899 b728d6   모으기 완료 소리도 다시 낼 수 있게
        STA    items_placed             ; 689C b728e3   물건 타일을 다시 놓게 한다
        STA    hall_items_placed        ; 689F b728e8   복도 물건도 다시 놓게 한다
        STA    exit_open                ; 68A2 b731fd   아직 나갈 수 없다
        LDA    <stage                   ; 68A5 9671     새 방 번호
        CMPA   #$01                     ; 68A7 8101     방 1(복도)
        BEQ    loc_68C4                 ; 68A9 2719     복도면 난이도를 올리지 않는다
        CMPA   #$03                     ; 68AB 8103     방 3(복도)
        BEQ    loc_68C4                 ; 68AD 2715     복도면 난이도를 올리지 않는다
        LDB    <round_level             ; 68AF d673     방에 들어갈 때마다 어려워진다
        INCB                            ; 68B1 5c
        CMPB   #$1F                     ; 68B2 c11f     최대 31
        BLS    loc_68B8                 ; 68B4 2302
        LDB    #$1F                     ; 68B6 c61f     최대값에 묶는다
loc_68B8
        ANDB   #$1F                     ; 68B8 c41f     이미 0-31이라 달라지는 것이 없다 (mikie에서는 이 명령이 빠졌다)
        STB    <round_level             ; 68BA d773     새 난이도
        STB    <chase_level             ; 68BC d774     현재 적용 값도 함께
        CMPA   #$07                     ; 68BE 8107     방 7은 마지막 연출이라 소리가 다르다
        BNE    loc_68C4                 ; 68C0 2602     방 7이 아니면 보통 소리
        BRA    loc_68CE                 ; 68C2 200a     방 이동 소리를 내지 않는다
loc_68C4
        JSR    snd_stop                 ; 68C4 bdbcbc   음악 정지
        JSR    snd_room_leave           ; 68C7 bdbcdf   사운드 7: 방 이동
        LDA    <round_level             ; 68CA 9673     시간에 따라 오른 값을 버리고 기본값으로 되돌린다
        STA    <chase_level             ; 68CC 9774
loc_68CE
        INC    <sub_state               ; 68CE 0c0b
        RTS                             ; 68D0 39

* ---- change_enter: 방문 횟수를 세고 화면을 지운다. 방 7이면 마지막 연출로
change_enter
        LDA    <stage                   ; 68D1 9671     새 방 번호
        CMPA   #$07                     ; 68D3 8107     방 7 = 한 바퀴의 끝
        BNE    loc_68DF                 ; 68D5 2608
        LDU    #ending_tbl              ; 68D7 ced023   연출 4단계 표
        LDA    <sub_state2              ; 68DA 960e     연출 단계 번호
        LSLA                            ; 68DC 48
        JMP    [A,U]                    ; 68DD 6ed6     해당 단계로
loc_68DF
        JSR    count_room_visit         ; 68DF bd8c8d   새 방의 방문 횟수 +1
        LDD    #$0000                   ; 68E2 cc0000
        STD    pickup_match             ; 68E5 fd28c0   물건 계수
        STA    door_bonus_done          ; 68E8 b728d4   용도 미확인 표시 ($A3F0 등에서 사용)
        STA    clear_bonus_tick         ; 68EB b728c4
        STD    clear_snd_done           ; 68EE fd28d6   모으기 효과음과 다음 바이트
        STA    items_placed             ; 68F1 b728e3   새 방의 물건을 놓게 한다
        STD    hall_items_placed        ; 68F4 fd28e8   복도 물건 표시와 다음 바이트
        BRA    change_clear             ; 68F7 205f

* ---- ending_play: 방 7의 연출을 진행하고, 끝나면 다음 바퀴의 출발 위치를 정한다
ending_play
        JSR    ending_scene             ; 68F9 bdbe85   연출 한 프레임
        LDA    ending_done              ; 68FC b62eea   연출이 끝났는가
        BEQ    loc_692F                 ; 68FF 272e     아직 연출 중
        JSR    clear_objects            ; 6901 bd6a4d   연출 객체를 치운다
        LDA    #$10                     ; 6904 8610     다음 방에서 추격 시작까지 16프레임
        STA    <chase_delay             ; 6906 9789
        LDA    #$48                     ; 6908 8648     나타날 X = $48
        STA    <entry_x                 ; 690A 9787     entry_x
        LDA    #$B4                     ; 690C 86b4     나타날 Y = $B4
        STA    <entry_y                 ; 690E 9788     entry_y
        LDA    #$01                     ; 6910 8601     문 번호 1에서 나온 것으로
        STA    <entry_door_no           ; 6912 978c
        LDB    <round_level             ; 6914 d673     바퀴를 마치면 난이도를 조금 낮춘다
        CMPB   #$02                     ; 6916 c102     2보다 작으면 그대로
        BCS    loc_691E                 ; 6918 2504
        SUBB   #$02                     ; 691A c002     2단계 낮춤
        STB    <round_level             ; 691C d773     다음 바퀴의 기본 난이도
loc_691E
        INC    <task_busy               ; 691E 0c6a     작업이 끝나면 0
        LDD    #$00C0                   ; 6920 cc00c0   작업 0: 화면 지우기
        JSR    post_task                ; 6923 bd6643
        INC    <sub_state2              ; 6926 0c0e
        RTS                             ; 6928 39

* ---- ending_wait: 화면이 지워지기를 기다린다
ending_wait
        TST    <task_busy               ; 6929 0d6a     아직 지우는 중인지
        BNE    loc_692F                 ; 692B 2602     아직 지우는 중
        INC    <sub_state2              ; 692D 0c0e
loc_692F
        RTS                             ; 692F 39

* ---- ending_skip: 한 프레임 쉬고 다음 단계로
ending_skip
        INC    <sub_state2              ; 6930 0c0e
        RTS                             ; 6932 39

* ---- ending_next_lap: 다음 바퀴(STEP)를 시작한다. 첫 방은 바퀴 번호에 따라 정해진다
ending_next_lap
        LDU    #lap_first_room_tbl      ; 6933 ced02b   바퀴별 첫 방: 4, 5, 5, 0
        LDA    <loops_done              ; 6936 9683     loops_done는 방이 아니라 마친 바퀴 수를 센다 (화면에는 +1하여 STEP으로 표시)
        ANDA   #$03                     ; 6938 8403     네 바퀴마다 되풀이
        LDA    A,U                      ; 693A a6c6
        STA    <stage                   ; 693C 9771     첫 방 번호
        CLR    <retry_flag              ; 693E 0f82     새 방으로 시작
        CLR    <obj11_joined            ; 6940 0f84     obj11 없이 시작
        CLR    <secret_flags            ; 6942 0f91     방 안 사건 표시도 비운다
        INC    <loops_done              ; 6944 0c83     한 바퀴 완료
        BSR    clear_lap_work           ; 6946 8d21     바퀴마다 지우는 6바이트
        LDD    #$0000                   ; 6948 cc0000
        STD    <visits_room0            ; 694B dd8d     네 방의 방문 횟수를 0으로
        STD    <visits_room5            ; 694D dd8f     방 5와 방 2
        STA    items_placed             ; 694F b728e3
        STD    hall_items_placed        ; 6952 fd28e8
        JSR    count_room_visit         ; 6955 bd8c8d   첫 방의 방문 횟수를 1로
change_clear
        JSR    clear_sprite_buf         ; 6958 bd676c   스프라이트와 객체를 모두 치운다
        JSR    clear_objects            ; 695B bd6a4d
        INC    <task_busy               ; 695E 0c6a     작업이 끝나면 0
        LDD    #$00C0                   ; 6960 cc00c0   작업 0: 화면 지우기
        JSR    post_task                ; 6963 bd6643
        INC    <sub_state               ; 6966 0c0b
        RTS                             ; 6968 39

* ---- clear_lap_work: $2B00-$2B05를 지운다 (용도 미확인)
clear_lap_work
        LDU    #obj_work                ; 6969 ce2b00
        LDD    #$0006                   ; 696C cc0006   A = 0, B = 6바이트
loc_696F
        STA    ,U+                      ; 696F a7c0
        DECB                            ; 6971 5a
        BNE    loc_696F                 ; 6972 26fb
        RTS                             ; 6974 39

* ---- change_wait: 화면이 지워지기를 기다린다
change_wait
        TST    <task_busy               ; 6975 0d6a     아직 지우는 중인지
        BNE    loc_697B                 ; 6977 2602     아직 지우는 중
        INC    <sub_state               ; 6979 0c0b
loc_697B
        RTS                             ; 697B 39

* ---- change_go: 새 방 불러오기로 넘긴다
change_go
        LDA    #$02                     ; 697C 8602     game_state 2
        STA    <game_state              ; 697E 9708     방 불러오기
        CLR    <sub_state               ; 6980 0f0b     처음 단계부터
        CLR    <sub_state2              ; 6982 0f0e
        RTS                             ; 6984 39

* ---- gs_caught: game_state 6. 주인공이 잡힌 뒤의 처리 (4단계, 데모와 공용)
gs_caught
        LDA    <sub_state               ; 6985 960b     0 동작, 1 통과, 2 잔기 줄이기, 3 대기
        LSLA                            ; 6987 48
        LDY    #caught_tbl              ; 6988 108ed02f 잡힘 단계 표
        JSR    [A,Y]                    ; 698C adb6
        JSR    calc_draw_flip           ; 698E bd98ea   화면 방향에 맞춘 뒤집기 값
        JMP    build_sprites            ; 6991 7e98fa   객체 -> sprite_buf

* ---- caught_anim: 잡힌 동작을 128프레임 보여주고 방 안의 표시를 비운다
caught_anim
        LDD    #$0004                   ; 6994 cc0004   B = 물건 획득 표시 4워드
        LDU    #$0000                   ; 6997 ce0000
        STU    letter_vram              ; 699A ff28c6   글자 쓰기 위치
        STU    letter_x                 ; 699D ff28cd
        STA    letter_started           ; 69A0 b728c8   글자 쓰기를 처음부터
        STU    pickup_match             ; 69A3 ff28c0   물건 계수
        STA    clear_bonus_tick         ; 69A6 b728c4   모으기 보너스 계수
        STU    clear_snd_done           ; 69A9 ff28d6
        STA    heart_fly                ; 69AC b728d1
        STA    items_placed             ; 69AF b728e3   물건을 다시 놓게 한다
        STA    hall_items_placed        ; 69B2 b728e8   복도 물건도 다시 놓게 한다
        STA    exit_open                ; 69B5 b731fd   아직 나갈 수 없다
        LDX    #item_taken              ; 69B8 8e28db
loc_69BB
        STU    ,X++                     ; 69BB ef81     모은 물건을 모두 잃는다
        DECB                            ; 69BD 5a
        BNE    loc_69BB                 ; 69BE 26fb
        LDB    <round_level             ; 69C0 d673     시간에 따라 오른 난이도를 되돌린다
        STB    <chase_level             ; 69C2 d774     방에 들어올 때의 값으로
        DEC    <wait_timer              ; 69C4 0a06     잡힌 지 32프레임째에
        BNE    loc_69CB                 ; 69C6 2603
        JSR    snd_miss                 ; 69C8 bdbd20   사운드 $14
loc_69CB
        LDX    #obj0_ix                 ; 69CB 8e2c10   주인공
        LDD    #obj0_on                 ; 69CE cc2c00   상대 객체 포인터를 주인공 자신으로 (잡힘 동작이 이 객체의 X를 기준으로 삼는다)
        STD    <<6,X                    ; 69D1 ed06     객체 +$16
        LDA    obj1_dir                 ; 69D3 b62c45   잡은 상대가 보던 방향
        STA    caught_side              ; 69D6 b731f0   쓰러지는 쪽을 정한다
        JSR    player_caught_anim       ; 69D9 bd89c7   잡힌 동작 한 프레임
        LDU    #sub0_ix                 ; 69DC ce2fc8   작은 객체 0을
        LDX    #obj1_ix                 ; 69DF 8e2c48
        JSR    show_teacher_mark        ; 69E2 bda89c   obj1 머리 위에서 깜박이는 표시로 쓴다
        LDA    fall_timer               ; 69E5 b631f1   동작이 진행된 프레임 수
        CMPA   #$80                     ; 69E8 8180     128프레임
        BNE    loc_69FE                 ; 69EA 2612     아직 동작 중
        LDA    <stage                   ; 69EC 9671     방 2에서
        CMPA   #$02                     ; 69EE 8102
        BNE    loc_69FA                 ; 69F0 2608
        LDA    <visits_stage2           ; 69F2 9690     아직 물건을 모으던 방문이면
        CMPA   #$02                     ; 69F4 8102
        BCC    loc_69FA                 ; 69F6 2402     두 번째 방문부터는 유지
        CLR    <obj11_joined            ; 69F8 0f84     obj11을 함께 배치하지 않는다
loc_69FA
        INC    <sub_state               ; 69FA 0c0b
        CLR    <player_caught           ; 69FC 0fb2     잡힘 표시 해제
loc_69FE
        RTS                             ; 69FE 39

* ---- caught_skip: 하는 일 없이 다음 단계로
caught_skip
        INC    <sub_state               ; 69FF 0c0b
        RTS                             ; 6A01 39

* ---- caught_lose_life: 잔기를 줄인다. 0이면 "GAME OVER"를 띄운다
caught_lose_life
        LDA    #$30                     ; 6A02 8630     48프레임 뒤 다시 시작
        STA    <wait_timer              ; 6A04 9706
        DEC    <player_state            ; 6A06 0a70     남은 잔기
        BNE    loc_6A3D                 ; 6A08 2633     남았으면 바로 다음 단계
        CLRA                            ; 6A0A 4f
        LDU    #$0000                   ; 6A0B ce0000
        STA    push_dir                 ; 6A0E b731f2
        STU    <visits_room0            ; 6A11 df8d     방 방문 기록을 지운다
        STU    <visits_room5            ; 6A13 df8f     방 5와 방 2
        STU    <door_item_done3         ; 6A15 df99     obj11 등의 진행 표시 ($2993-$299A)
        STU    <items_hall1             ; 6A17 df93     방 1의 물건 표시부터
        STU    <items_hall1_c           ; 6A19 df95
        STU    <items_hall3_b           ; 6A1B df97     $2997-$2998
        LDA    #$FE                     ; 6A1D 86fe     게임 오버는 254프레임 보여준다
        STA    <wait_timer              ; 6A1F 9706
        JSR    snd_game_over            ; 6A21 bdbd2f   사운드 $17
        LDD    #$02D0                   ; 6A24 cc02d0   글자색 $D0
        JSR    post_task                ; 6A27 bd6643
        LDD    #$0102                   ; 6A2A cc0102   "GAME  OVER"
        JSR    post_task                ; 6A2D bd6643
        LDD    #$0100                   ; 6A30 cc0100   "PLAYER ONE"
        TST    <cur_player              ; 6A33 0d1e
        BEQ    loc_6A3A                 ; 6A35 2703
        LDD    #$0101                   ; 6A37 cc0101   "PLAYER TWO"
loc_6A3A
        JSR    post_task                ; 6A3A bd6643   누구의 게임이 끝났는지 표시
loc_6A3D
        INC    <sub_state               ; 6A3D 0c0b
        RTS                             ; 6A3F 39

* ---- caught_wait: 시간이 지나면 game_state 7로 (데모에서는 demo_end)
caught_wait
        DEC    <wait_timer              ; 6A40 0a06
        BNE    loc_6A4C                 ; 6A42 2608     아직 기다리는 중
        BSR    clear_objects            ; 6A44 8d07     객체를 치운다
        INC    <game_state              ; 6A46 0c08     game_state 7
        CLR    <sub_state               ; 6A48 0f0b
        CLR    <sub_state2              ; 6A4A 0f0e
loc_6A4C
        RTS                             ; 6A4C 39

* ---- clear_objects: 객체 작업 영역 $2B00-$31EF를 모두 0으로
clear_objects
        LDX    #obj_work                ; 6A4D 8e2b00
        LDU    #$0000                   ; 6A50 ce0000
loc_6A53
        STU    ,X++                     ; 6A53 ef81
        CMPX   #caught_side             ; 6A55 8c31f0   객체 영역의 끝
        BCS    loc_6A53                 ; 6A58 25f9     $31EF까지
        CLR    <enter_step              ; 6A5A 0f86     추격 시작 표시도 끈다
        RTS                             ; 6A5C 39
