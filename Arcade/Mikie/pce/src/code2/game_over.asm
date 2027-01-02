; CODE2: 아케이드 코드 6A7B - 6C73 를 옮긴 것(원본: src/main/game_over.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- turn_end_check: 잔기가 남았으면 바로 차례를 바꾸고, 없으면 순위 확인으로
turn_end_check:
        ; 6A7B JSR snd_stop ; 소리 정지
        jsr far_s_snd_stop
        ; 6A7E TST <player_state ; 남은 잔기
        ldx a:player_state
        ; 6A80 LBNE next_turn ; 잔기가 있으면 다음 차례로
        bne next_turn
        ; 6A84 TST <two_players ; 2인용이면 플레이어 이름 표시
        ldx a:two_players
        ; 6A86 BEQ loc_6A95
        beq loc_6A95
        ; 6A88 LDD #$0100 ; "PLAYER ONE"
        stz z:rB
        lda #$01
        ; 6A8B TST <cur_player
        ldx a:cur_player
        ; 6A8D BEQ loc_6A92
        beq loc_6A92
        ; 6A8F LDD #$0101 ; "PLAYER TWO"
        ldx #$01
        stx z:rB
        lda #$01
loc_6A92:
        ; 6A92 JSR post_task ; 이름 요청
        jsr post_task
loc_6A95:
        ; 6A95 INC <sub_state
        inc a:sub_state
        ; 6A97 CLR <sub_state2
        stz a:sub_state2
        ; 6A99 RTS
        rts

; ---- next_turn: 다음 차례를 정한다. 둘 다 끝났으면 대기 화면으로
; 2인용에서 다른 플레이어의 잔기가 남아 있으면 상태 블록을 맞바꾸고($6C93), 아니면 현재 플레이어가 계속한다.
next_turn:
        ; 6C3E JSR clear_objects ; 객체 비우기
        jsr clear_objects
        ; 6C41 JSR calc_draw_flip
        jsr far_s_calc_draw_flip
        ; 6C44 JSR build_sprites ; 빈 화면을 내보낸다
        jsr far_s_build_sprites
        ; 6C47 TST <two_players ; 1인용이면 바꿀 상대가 없다
        ldx a:two_players
        ; 6C49 BEQ loc_6C54
        beq loc_6C54
        ; 6C4B TST <game_active ; 데모도 마찬가지
        ldx a:game_active
        ; 6C4D BEQ loc_6C54
        beq loc_6C54
        ; 6C4F TST other_player ; 다른 플레이어의 잔기
        ldx a:other_player
        ; 6C52 BNE next_player ; 남아 있으면 차례를 바꾼다
        bne next_player
loc_6C54:
        ; 6C54 CLR <sub_state ; 현재 플레이어로 계속
        stz a:sub_state
        ; 6C56 CLR <sub_state2
        stz a:sub_state2
        ; 6C58 TST <player_state ; 잔기가 남았는가
        ldx a:player_state
        ; 6C5A BNE same_player_again ; 잔기가 남았으면 계속
        bne same_player_again
        ; 6C5C CLR <game_active ; 게임 끝
        stz a:game_active
        ; 6C5E TST <cur_player ; 2P 차례였으면
        ldx a:cur_player
        ; 6C60 BEQ loc_6C64
        beq loc_6C64
        ; 6C62 BSR swap_player_states ; 상태 블록을 원래 자리(1P)로 되돌린다
        jsr swap_player_states
loc_6C64:
        ; 6C64 BSR clear_player_states ; 두 상태 블록을 비운다 (점수는 남긴다)
        jsr clear_player_states
        ; 6C66 CLR <cur_player
        stz a:cur_player
        ; 6C68 LDA #$01 ; main_state 1 = 대기 화면
        lda #$01
        ; 6C6A STA <main_state ; 대기 화면은 attract_state 0부터
        sta a:main_state
        ; 6C6C CLR <game_state
        stz a:game_state
        ; 6C6E RTS
        rts
same_player_again:
        ; 6C6F LDA #$01 ; game_state 1 = 차례 시작
        lda #$01
        ; 6C71 STA <game_state
        sta a:game_state
        ; 6C73 RTS
        rts
