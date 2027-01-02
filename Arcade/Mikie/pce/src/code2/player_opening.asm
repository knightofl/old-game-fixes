; CODE2: 아케이드 코드 6C93 - 6CA5 를 옮긴 것(원본: src/main/player_opening.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- next_player: 상대 플레이어로 차례를 넘기고 게임 진행을 준비 단계로 되돌린다
next_player:
        ; 6C93 JSR swap_player_states ; 상태 블록을 통째로 맞바꾼다
        jsr swap_player_states
        ; 6C96 LDA <cur_player ; 0과 1을 번갈아 고른다
        lda a:cur_player
        ; 6C98 INCA
        inc a
        ; 6C99 ANDA #$01 ; 1P와 2P 두 값만
        and #$01
        ; 6C9B STA <cur_player
        sta a:cur_player
        ; 6C9D LDA #$01 ; game_state 1부터 다시 시작
        lda #$01
        ; 6C9F STA <game_state ; 게임 준비 단계로
        sta a:game_state
        ; 6CA1 CLR <sub_state ; 안쪽 단계도 처음으로
        stz a:sub_state
        ; 6CA3 CLR <sub_state2
        stz a:sub_state2
        ; 6CA5 RTS
        rts
