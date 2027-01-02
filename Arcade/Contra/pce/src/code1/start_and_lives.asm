; CODE1: 아케이드 코드 b0:6D94 - b0:6F29 를 옮긴 것(원본: src/main/start_and_lives.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 그리기 명령 D(명령 * 256 + 매개변수)를 큐에 넣는다; $84A1 을 뱅크 0 안에 복사한 것. D는 보존
cmd_add_b0:
        ; b0:6D94 LDY <cmd_q_write ; 다음 빈 워드
        ldx a:cmd_q_write+1
        stx z:rY
        ldx a:cmd_q_write
        stx z:rY+1
        ; b0:6D97 STD ,Y++
        sta (rY)
        tax
        lda z:rB
        ldy #1
        sta (rY),y
        sax
        inc z:rY
        bne L68_
        inc z:rY+1
L68_:
        inc z:rY
        bne L69_
        inc z:rY+1
L69_:
        ; b0:6D99 CMPY #$11AF ; 큐의 끝
        ldx z:rY+1
        cpx #$11
        bne L70_
        ldx z:rY
        cpx #$AF
L70_:
        ; b0:6D9D BLS b0_loc_6DA3
        bcc b0_loc_6DA3
        beq b0_loc_6DA3
        ; b0:6D9F LDY #cmd_queue ; 되감기
        ldx #<(cmd_queue)
        stx z:rY
        ldx #>(cmd_queue)
        stx z:rY+1
b0_loc_6DA3:
        ; b0:6DA3 STY <cmd_q_write
        ldx z:rY
        stx a:cmd_q_write+1
        ldx z:rY+1
        stx a:cmd_q_write
        ; b0:6DA6 RTS
        rts

; 게임의 매 프레임 $8980 에서 호출: 플레이어마다 두 줄짜리 상태 글: REMAIN P, GAME OVER, PRESS START 또는 INSERT COIN
status_text_update:
        ; b0:6DA7 LDY #p1_lives ; 플레이어 1
        ldx #<(p1_lives)
        stx z:rY
        ldx #>(p1_lives)
        stx z:rY+1
        ; b0:6DAB LDU #p1_joined
        ldx #<(p1_joined)
        stx z:rU
        ldx #>(p1_joined)
        stx z:rU+1
        ; b0:6DAE LDX #K1_TILE_B+$383 ; 줄 3, 열 28
        ldx #$83
        stx z:rX
        ldx #$2F
        stx z:rX+1
        ; b0:6DB1 BSR status_text_select ; 글을 고른다
        jsr status_text_select
        ; b0:6DB3 BSR status_text_draw ; 그린다
        jsr status_text_draw
        ; b0:6DB5 LDY #p2_lives ; 플레이어 2
        ldx #<(p2_lives)
        stx z:rY
        ldx #>(p2_lives)
        stx z:rY+1
        ; b0:6DB9 LDU #p2_joined
        ldx #<(p2_joined)
        stx z:rU
        ldx #>(p2_joined)
        stx z:rU+1
        ; b0:6DBC LDX #K1_TILE_B+$123 ; 줄 3, 열 9
        ldx #$23
        stx z:rX
        ldx #$2D
        stx z:rX+1
        ; b0:6DBF BSR status_text_select
        jsr status_text_select
        ; b0:6DC1 BRA status_text_draw
        bra status_text_draw

; 상태 글을 고른다. 입력: Y = 목숨, U = pN_joined. 출력: U = 글, B = 1 고정, 0 깜박임
status_text_select:
        ; b0:6DC3 CLRB  ; 깜박임
        stz z:rB
        ; b0:6DC4 LDA ,U ; 이 플레이어가 크레디트를 냈나?
        lda (rU)
        ; b0:6DC6 BNE b0_loc_6DD6
        bne b0_loc_6DD6
        ; b0:6DC8 LDA <credits ; 크레디트 또는 무료 플레이
        lda a:credits
        ; b0:6DCA ORA <free_play
        ora z:free_play
        ; b0:6DCC BNE b0_loc_6DD2
        bne b0_loc_6DD2
        ; b0:6DCE LDU #txt_insert_coin ; 크레디트 없음: INSERT COIN
        ldx #<(txt_insert_coin)
        stx z:rU
        ldx #>(txt_insert_coin)
        stx z:rU+1
        ; b0:6DD1 RTS
        rts
b0_loc_6DD2:
        ; b0:6DD2 LDU #txt_press_start2 ; PRESS START
        ldx #<(txt_press_start2)
        stx z:rU
        ldx #>(txt_press_start2)
        stx z:rU+1
        ; b0:6DD5 RTS
        rts
b0_loc_6DD6:
        ; b0:6DD6 LDA ,Y ; 목숨
        lda (rY)
        ; b0:6DD8 BNE b0_loc_6DDE
        bne b0_loc_6DDE
        ; b0:6DDA LDU #txt_game_over ; 남은 것 없음: GAME OVER
        ldx #<(txt_game_over)
        stx z:rU
        ldx #>(txt_game_over)
        stx z:rU+1
        ; b0:6DDD RTS
        rts
b0_loc_6DDE:
        ; b0:6DDE LDU #txt_remain ; REMAIN P
        ldx #<(txt_remain)
        stx z:rU
        ldx #>(txt_remain)
        stx z:rU+1
        ; b0:6DE1 INCB  ; 고정
        inc z:rB
b0_loc_6DE2:
        ; b0:6DE2 RTS
        rts
b0_loc_6DE3:
        ; b0:6DE3 LEAX <<1,Y ; 둘째 줄; Y를 옮기지 않으므로 줄바꿈은 한 번만 가능
        tax
        clc
        lda z:rY
        adc #<(1)
        sta z:rX
        lda z:rY+1
        adc #>(1)
        sta z:rX+1
        txa
        ; b0:6DE5 BRA b0_loc_6DFA
        bra b0_loc_6DFA

; 상태 글 U를 X에 색 0으로 그린다; $2F = 다음 줄, $3F = 끝. 깜박이는 글(B = 0)은 한 프레임 걸러 빈칸으로 바뀐다
status_text_draw:
        ; b0:6DE7 LDA <game_running
        lda a:game_running
        ; b0:6DE9 BEQ b0_loc_6DF7 ; 어트랙트 모드: 깜박임 없음
        beq b0_loc_6DF7
        ; b0:6DEB TSTB
        ldx z:rB
        ; b0:6DEC BNE b0_loc_6DF7 ; 고정
        bne b0_loc_6DF7
        ; b0:6DEE LDA <frame_count ; 짝수 프레임에만
        lda a:frame_count
        ; b0:6DF0 ANDA #$01
        and #$01
        ; b0:6DF2 BNE b0_loc_6DF7
        bne b0_loc_6DF7
        ; b0:6DF4 LDU #txt_blank_status ; 빈칸
        ldx #<(txt_blank_status)
        stx z:rU
        ldx #>(txt_blank_status)
        stx z:rU+1
b0_loc_6DF7:
        ; b0:6DF7 TFR X,Y ; 줄의 시작
        ldx z:rX
        stx z:rY
        ldx z:rX+1
        stx z:rY+1
        ; b0:6DF9 CLRA  ; 색 0
        cla
b0_loc_6DFA:
        ; b0:6DFA LDB ,U+
        tax
        lda (rU)
        sta z:rB
        sax
        inc z:rU
        bne L71_
        inc z:rU+1
L71_:
        ldx z:rB
        ; b0:6DFC BEQ b0_loc_6E11 ; 0: 건너뜀
        beq b0_loc_6DFA
        ; b0:6DFE CMPB #$3F ; 끝 표시
        ldx z:rB
        cpx #$3F
        ; b0:6E00 BEQ b0_loc_6DE2
        beq b0_loc_6DE2
        ; b0:6E02 CMPB #$2F ; 다음 줄
        ldx z:rB
        cpx #$2F
        ; b0:6E04 BEQ b0_loc_6DE3
        beq b0_loc_6DE3
        ; b0:6E06 SUBB #$30 ; 문자를 타일 코드로
        tax
        lda z:rB
        sec
        sbc #$30
        sta z:rB
        sax
        ; b0:6E08 STA >-$400,X ; 색 맵
        ldx #$00
        ldy #$FC
        jsr vpokeX
        ; b0:6E0C STB ,X
        ldx #$00
        ldy #$00
        jsr vpokeBX
        ; b0:6E0E LEAX <-$20,X ; 오른쪽 다음 열
        tay
        sec
        lda z:rX
        sbc #32
        sta z:rX
        bcs L72_
        dec z:rX+1
L72_:
        tya
b0_loc_6E11:
        ; b0:6E11 BRA b0_loc_6DFA
        bra b0_loc_6DFA

; continue_request 의 플레이어에게 새 목숨을 주고 요청을 지운다
continue_give_lives:
        ; b0:6EA2 LDB <continue_request
        ldx z:continue_request
        stx z:rB
        ; b0:6EA4 BITB #$01 ; 플레이어 1
        lda z:rB
        and #$01
        ; b0:6EA6 BEQ b0_loc_6EAE
        beq b0_loc_6EAE
        ; b0:6EA8 LDX #p1_score_rec ; 점수 기록으로 플레이어를 고른다
        ldx #<(p1_score_rec)
        stx z:rX
        ldx #>(p1_score_rec)
        stx z:rX+1
        ; b0:6EAB JSR lives_add_and_draw
        jsr far_s_lives_add_and_draw
b0_loc_6EAE:
        ; b0:6EAE LDB <continue_request
        ldx z:continue_request
        stx z:rB
        ; b0:6EB0 BITB #$02 ; 플레이어 2
        lda z:rB
        and #$02
        ; b0:6EB2 BEQ b0_loc_6EBA
        beq b0_loc_6EBA
        ; b0:6EB4 LDX #p2_score_rec
        ldx #<(p2_score_rec)
        stx z:rX
        ldx #>(p2_score_rec)
        stx z:rX+1
        ; b0:6EB7 JSR lives_add_and_draw
        jsr far_s_lives_add_and_draw
b0_loc_6EBA:
        ; b0:6EBA CLR <continue_request ; 끝
        stz z:continue_request
        ; b0:6EBC RTS
        rts

; join_request 의 플레이어를 시작 또는 재시작시킨다: 활성으로 표시, 첫 스테이지가 시작될 때 목숨 지급, 플레이어 기록 작성. 요청은 지우지 않는다
player_setup:
        ; b0:6EEA LDA <join_request
        lda a:join_request
        ; b0:6EEC BEQ b0_loc_6F29 ; 아무도 없음
        bne *+5
        jmp b0_loc_6F29
        ; b0:6EEE LDB #$02 ; 플레이어 두 명
        ldx #$02
        stx z:rB
        ; b0:6EF0 STB <tmp54
        ldx z:rB
        stx z:tmp54
        ; b0:6EF2 LDU #player_setup_table
        ldx #<(player_setup_table)
        stx z:rU
        ldx #>(player_setup_table)
        stx z:rU+1
b0_loc_6EF5:
        ; b0:6EF5 ANDA ,U ; 이 플레이어의 비트
        and (rU)
        ; b0:6EF7 BEQ b0_loc_6F1F
        beq b0_loc_6F1F
        ; b0:6EF9 LDA <players_active ; 이제 활성
        lda a:players_active
        ; b0:6EFB ORA ,U
        ora (rU)
        ; b0:6EFD STA <players_active
        sta a:players_active
        ; b0:6EFF LDX <<4,U ; 점수 기록
        ldy #4
        lda (rU),y
        sta z:rX+1
        iny
        lda (rU),y
        sta z:rX
        ; b0:6F01 LDA <game_step
        lda a:game_step
        ; b0:6F03 CMPA #$03 ; 게임 단계 3 = 스테이지 시작; 목숨을 잃은 뒤 재시작(단계 4)에서는 목숨을 주지 않는다
        cmp #$03
        ; b0:6F05 BNE b0_loc_6F12
        bne b0_loc_6F12
        ; b0:6F07 LDA <stage_palette ; $1092 는 끝낸 스테이지를 센다: 목숨은 첫 스테이지에서만
        lda z:stage_palette
        ; b0:6F09 BNE b0_loc_6F12
        bne b0_loc_6F12
        ; b0:6F0B PSHS U ; U = 표 항목
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; b0:6F0D JSR lives_add_and_draw
        jsr far_s_lives_add_and_draw
        ; b0:6F10 PULS U
        plx
        stx z:rU+1
        plx
        stx z:rU
b0_loc_6F12:
        ; b0:6F12 LDX <<2,U ; 플레이어 기록
        ldy #2
        lda (rU),y
        sta z:rX+1
        iny
        lda (rU),y
        sta z:rX
        ; b0:6F14 LDA <<1,U ; 플레이어 번호
        ldy #1
        lda (rU),y
        ; b0:6F16 STA <<3,X ; +3 = 가운데 기준 -$0D: 플레이어 번호
        ldy #3
        sta (rX),y
        ; b0:6F18 PSHS U
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; b0:6F1A JSR player_record_init
        jsr far_s_player_record_init
        ; b0:6F1D PULS U
        plx
        stx z:rU+1
        plx
        stx z:rU
b0_loc_6F1F:
        ; b0:6F1F LDA <join_request ; 다음 비트를 위해 다시 요청값
        lda a:join_request
        ; b0:6F21 BEQ b0_loc_6F29
        beq b0_loc_6F29
        ; b0:6F23 LEAU <<6,U ; 다음 항목
        tay
        clc
        lda z:rU
        adc #6
        sta z:rU
        bcc L74_
        inc z:rU+1
L74_:
        tya
        ; b0:6F25 DEC <tmp54
        dec z:tmp54
        ; b0:6F27 BNE b0_loc_6EF5
        bne b0_loc_6EF5
b0_loc_6F29:
        ; b0:6F29 RTS
        rts
