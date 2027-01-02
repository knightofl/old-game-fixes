; CODE0: 아케이드 코드 664F - 686C 를 옮긴 것(원본: src/main/game_flow.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- state_game: main_state 2. game_state에 따라 게임을 진행한다
; 0 새 게임, 1 차례 시작, 2 방 불러오기, 3 주인공 배치, 4 플레이, 5 방 이동, 6 잡힘, 7 게임 오버/차례 바꿈.
state_game:
        ; 664F LDA <game_state ; 현재 단계
        lda a:game_state
        ; 6651 LSLA
        asl a
        ; 6652 LDX #game_state_tbl ; 8단계 표
        ldx #<(game_state_tbl)
        stx z:rX
        ldx #>(game_state_tbl)
        stx z:rX+1
        ; 6655 JMP [A,X] ; 끝나면 바로 IRQ로 돌아간다
        tax
        jmp (T_6655,x)

; ---- gs_new_game: game_state 0. 새 게임 준비 (3단계)
gs_new_game:
        ; 66AE LDA <sub_state ; 0 초기화, 1 화면 지우기 요청, 2 대기
        lda a:sub_state
        ; 66B0 LSLA
        asl a
        ; 66B1 LDY #new_game_tbl ; 새 게임 단계 표
        ldx #<(new_game_tbl)
        stx z:rY
        ldx #>(new_game_tbl)
        stx z:rY+1
        ; 66B5 JMP [A,Y] ; 해당 단계로
        tax
        jmp (T_66B5,x)

; ---- gs_turn_start: game_state 1. 플레이어 차례 시작. 화면을 지우고 방향을 맞춘다 (3단계)
gs_turn_start:
        ; 673A LDA <sub_state ; 0 화면 지우기, 1 방향 맞추기, 2 다음으로
        lda a:sub_state
        ; 673C LSLA
        asl a
        ; 673D LDY #turn_start_tbl ; 차례 시작 단계 표
        ldx #<(turn_start_tbl)
        stx z:rY
        ldx #>(turn_start_tbl)
        stx z:rY+1
        ; 6741 JMP [A,Y] ; 해당 단계로
        tax
        jmp (T_6741,x)

; ---- gs_load_room: game_state 2. 방 하나를 준비한다 (5단계, 데모와 공용)
gs_load_room:
        ; 677A LDA <sub_state ; 0 START 표시, 1 대기와 음악, 2 객체, 3 배경, 4 마무리
        lda a:sub_state
        ; 677C LDY #load_room_tbl ; 방 불러오기 단계 표
        ldx #<(load_room_tbl)
        stx z:rY
        ldx #>(load_room_tbl)
        stx z:rY+1
        ; 6780 LSLA
        asl a
        ; 6781 JMP [A,Y] ; 해당 단계로
        tax
        jmp (T_6781,x)

; ---- gs_place_player: game_state 3. 방 안의 표시를 비우고 주인공을 놓는다
gs_place_player:
        ; 6829 LDX #$0000 ; 지울 값
        stz z:rX
        stz z:rX+1
        ; 682C LDB #$04 ; 2바이트 x 4 = 물건 8개 표시
        ldx #$04
        stx z:rB
        ; 682E LDU #item_taken ; 물건 획득 표시
        ldx #<(item_taken)
        stx z:rU
        ldx #>(item_taken)
        stx z:rU+1
        ; 6831 STX letter_vram ; 글자 쓰기 위치
        ldx z:rX
        stx a:letter_vram+1
        ldx z:rX+1
        stx a:letter_vram
        ; 6834 CLR letter_started ; 모은 글자를 처음부터 쓰게 한다
        stz a:letter_started
        ; 6837 CLR exit_open ; 아직 나갈 수 없다
        stz a:exit_open
        ; 683A CLR rank_row ; 시작 연출의 계수기 두 개
        stz a:rank_row
        ; 683D CLR heart_goal
        stz a:heart_goal
loc_6840:
        ; 6840 STX ,U++ ; 획득 표시를 비운다
        lda z:rX+1
        sta (rU)
        lda z:rX
        ldy #1
        sta (rU),y
        inc z:rU
        bne L83_
        inc z:rU+1
L83_:
        inc z:rU
        bne L84_
        inc z:rU+1
L84_:
        ; 6842 DECB
        dec z:rB
        ; 6843 BNE loc_6840
        bne loc_6840
        ; 6845 CLR <blink_timer ; 깜박임 박자도 처음부터
        stz a:blink_timer
        ; 6847 JSR player_room_init ; 주인공(과 obj11)을 입구에 놓는다
        jsr far_s_player_room_init
        ; 684A LDA #$01 ; 잡힌 뒤에는 START 표시를 생략하게 한다
        lda #$01
        ; 684C STA <retry_flag
        sta a:retry_flag
        ; 684E INC <game_state ; game_state 4
        inc a:game_state
        ; 6850 CLR <sub_state
        stz a:sub_state
        ; 6852 CLR <frame_count ; 프레임 번호를 0부터 (움직임의 박자를 맞춘다)
        stz a:frame_count
        ; 6854 CLR <frame_lo
        stz a:frame_lo
        ; 6856 RTS
        rts

; ---- gs_play: game_state 4. 플레이 한 프레임
; stage_ready가 0인 동안은 시작 연출($9057)만 돈다.
gs_play:
        ; 6857 LDA <stage_ready ; 시작 연출이 끝났는가
        lda a:stage_ready
        ; 6859 LBEQ stage_intro_step ; 아직이면 연출 루틴으로
        beq stage_intro_step
        ; 685D JSR read_player_input ; 조이스틱, 데모면 저장된 입력
        jsr read_player_input
        ; 6860 JSR player_frame ; 주인공
        jsr player_frame
        ; 6863 JSR room_step ; 다른 객체, 물건, 문
        jsr far_s_room_step
        ; 6866 JSR room_common ; 대기 시간, 난이도 상승, 잡힘, 보너스
        jsr room_common
        ; 6869 JSR calc_draw_flip ; 화면 방향에 맞춘 뒤집기 값
        jsr calc_draw_flip
        ; 686C JMP build_sprites ; 객체 -> sprite_buf
        jmp build_sprites
