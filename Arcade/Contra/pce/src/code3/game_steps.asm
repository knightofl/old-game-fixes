; CODE3: 아케이드 코드 b0:7138 - b0:74F5 를 옮긴 것(원본: src/main/game_steps.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 게임 단계 0, 하위 단계 0의 끝(84DF 에서 점프): 난이도 스위치에 따른 랭크, 게임당 목숨, 첫 추가 목숨 기준점.
game_init_rank:
        ; b0:7138 LDA <difficulty ; DSW2 의 난이도
        lda z:difficulty
        ; b0:713A TFR A,B
        sta z:rB
        ; b0:713C STD <rank ; 랭크와 기본 랭크는 난이도에서 시작
        sta z:rank
        ldx z:rB
        stx z:rank+1
        ; b0:713E JSR read_lives_switch ; DSW2 의 크레디트당 목숨
        jsr read_lives_switch
        ; b0:7141 LDU #p1_next_bonus ; 플레이어 1의 기준점
        ldx #<(p1_next_bonus)
        stx z:rU
        ldx #>(p1_next_bonus)
        stx z:rU+1
        ; b0:7144 BSR set_first_bonus
        jsr set_first_bonus
        ; b0:7146 LDU #p2_next_bonus ; 플레이어 2의 기준점
        ldx #<(p2_next_bonus)
        stx z:rU
        ldx #>(p2_next_bonus)
        stx z:rU+1
        ; b0:7149 BSR set_first_bonus
        jsr set_first_bonus
        ; b0:714B CLR <players_active ; 기록을 만들 때 다시 설정(6EEA)
        stz a:players_active
        ; b0:714D INC <sub_step
        inc a:sub_step
        ; b0:714F RTS
        rts

; U = 플레이어의 기준점: 3바이트짜리 첫 기준점을 복사하고 "추가 목숨 지급됨" 플래그(+7)를 지운다.
set_first_bonus:
        ; b0:7150 LDX #first_bonus
        ldx #<(first_bonus)
        stx z:rX
        ldx #>(first_bonus)
        stx z:rX+1
        ; b0:7153 LDD ,X++
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        inc z:rX
        bne L79_
        inc z:rX+1
L79_:
        inc z:rX
        bne L80_
        inc z:rX+1
L80_:
        ; b0:7155 STD ,U++
        sta (rU)
        lda z:rB
        ldy #1
        sta (rU),y
        inc z:rU
        bne L81_
        inc z:rU+1
L81_:
        inc z:rU
        bne L82_
        inc z:rU+1
L82_:
        ; b0:7157 LDB ,X ; 셋째 바이트, 비교하는 곳 없음
        lda (rX)
        sta z:rB
        ; b0:7159 STB ,U
        lda z:rB
        sta (rU)
        ; b0:715B CLR <<5,U ; U가 2만큼 나아갔다: 여기는 점수 +4
        ldy #5
        cla
        sta (rU),y
        ; b0:715D RTS
        rts

; 게임 단계 0, 하위 단계 1: 화면 지우기를 요청한다.
game_init_clear:
        ; b0:715E INC <clear_busy ; 화면이 지워지면 명령 0이 되돌린다
        inc z:clear_busy
        ; b0:7160 INC <sub_step
        inc a:sub_step
        ; b0:7162 LDD #$0000 ; 명령 0: 화면 지우기
        stz z:rB
        lda #$00
        ; b0:7165 JMP cmd_add_b0
        jmp far_s_cmd_add_b0

; 게임 단계 0, 하위 단계 2: 화면 지우기를 기다린 뒤 게임 단계 1.
game_init_end:
        ; b0:7168 TST <clear_busy
        ldx z:clear_busy
        ; b0:716A BNE b0_loc_717C ; 메인 루프가 아직 지우는 중
        bne b0_loc_717C
        ; b0:716C JSR scroll_reset_b0 ; 스크롤 레지스터를 0으로
        jsr scroll_reset_b0
        ; b0:716F LDA <shadow_coin
        lda z:shadow_coin
        ; b0:7171 ANDA #$F8 ; 코인 카운터 둘 다 끔, b2 끔
        and #$F8
        ; b0:7173 STA <shadow_coin
        sta z:shadow_coin
        ; b0:7175 STA >IO_COIN_COUNTER
        ; b0:7178 INC <game_step ; 다음: 게임 단계 1, 스테이지 준비
        inc a:game_step
        ; b0:717A CLR <sub_step
        stz a:sub_step
b0_loc_717C:
        ; b0:717C RTS
        rts

; 게임 단계 1의 끝(84EC 에서 점프): 화면 반전, 스테이지 타이머 0, 팔레트 뱅크, 물체 RAM 모두 지우기; 다음 게임 단계.
stage_init_end:
        ; b0:717D LDB <shadow_ctrl7
        ldx z:shadow_ctrl7
        stx z:rB
        ; b0:717F ANDB #$F7 ; 반전 비트 끔, 필요하면 71F2 가 다시 켠다
        lda z:rB
        and #$F7
        sta z:rB
        ; b0:7181 JSR set_screen_flip_b0_in_b
        jsr set_screen_flip_b0_in_b
        ; b0:7184 CLR <end_wait_timer
        stz a:end_wait_timer
        ; b0:7186 CLR <stage_time ; 스테이지 시간은 0에서 시작
        stz a:stage_time
        ; b0:7188 LDD #$0010 ; 칩 1은 팔레트 뱅크 0, 칩 2는 1
        ldx #$10
        stx z:rB
        lda #$00
        ; b0:718B STA <shadow_k1_ctrl6
        sta z:shadow_k1_ctrl6
        ; b0:718D STB <shadow_k2_ctrl6
        ldx z:rB
        stx z:shadow_k2_ctrl6
        ; b0:718F JSR clear_object_ram_b0 ; 물체 기록을 모두 지운다
        jsr clear_object_ram_b0
        ; b0:7192 INC <game_step
        inc a:game_step
        ; b0:7194 CLR <sub_step
        stz a:sub_step
        ; b0:7196 CLR <sub_step2
        stz a:sub_step2
        ; b0:7198 RTS
        rts

; 게임 단계 2, 하위 단계 0: "START"를 $20 프레임 동안 표시한다.
stage_intro_text:
        ; b0:7199 INC <sub_step
        inc a:sub_step
        ; b0:719B LDD #$0200 ; 명령 2: 글자 색 0
        stz z:rB
        lda #$02
        ; b0:719E JSR cmd_add_b0
        jsr far_s_cmd_add_b0
        ; b0:71A1 LDD #$010B ; 명령 1: 메시지 $0B "START"
        ldx #$0B
        stx z:rB
        lda #$01
        ; b0:71A4 JSR cmd_add_b0
        jsr far_s_cmd_add_b0
        ; b0:71A7 LDA #$20 ; $20프레임
        lda #$20
        ; b0:71A9 STA <step_timer
        sta a:step_timer
b0_loc_71AB:
        ; b0:71AB RTS
        rts

; 게임 단계 2, 하위 단계 1: 기다린 뒤 화면 지우기를 요청한다.
stage_intro_wait:
        ; b0:71AC DEC <step_timer
        dec a:step_timer
        ; b0:71AE BNE b0_loc_71AB ; 시간이 안 지남
        bne b0_loc_71AB
        ; b0:71B0 INC <clear_busy
        inc z:clear_busy
        ; b0:71B2 LDD #$0000 ; 명령 0: 화면 지우기
        stz z:rB
        lda #$00
        ; b0:71B5 JSR cmd_add_b0
        jsr far_s_cmd_add_b0
        ; b0:71B8 INC <sub_step
        inc a:sub_step
        ; b0:71BA RTS
        rts

; 게임 단계 2, 하위 단계 3: 화면 지우기를 기다린다. 명령 $0B 와 8은 cmd_table 에서 둘 다 RTS(쓰이지 않는 기능)다.
stage_intro_clear:
        ; b0:71BB TST <clear_busy ; 아직 지우는 중
        ldx z:clear_busy
        ; b0:71BD BNE b0_loc_71AB
        bne b0_loc_71AB
        ; b0:71BF CLR <all_players_out ; 다시 살아 있는 사람이 있다
        stz z:all_players_out
        ; b0:71C1 LDA #$01 ; 이것을 되돌리는 명령은 없다; 다음 화면 지우기가 되돌린다
        lda #$01
        ; b0:71C3 STA <clear_busy
        sta z:clear_busy
        ; b0:71C5 LDD #$0B00 ; 명령 $0B: 아무 일도 안 함
        stz z:rB
        lda #$0B
        ; b0:71C8 JSR cmd_add_b0
        jsr far_s_cmd_add_b0
        ; b0:71CB LDD #$0810 ; 명령 8: 아무 일도 안 함
        ldx #$10
        stx z:rB
        lda #$08
        ; b0:71CE JSR cmd_add_b0
        jsr far_s_cmd_add_b0
        ; b0:71D1 INC <sub_step
        inc a:sub_step
        ; b0:71D3 RTS
        rts

; 메인 모드 0, 리셋 뒤 한 번 실행: 반전, 스크롤 0, 모든 단계 카운터 0, 이어서 어트랙트 모드.
main_mode_init:
        ; b0:71D4 JSR set_screen_flip_b0
        jsr set_screen_flip_b0
        ; b0:71D7 LDA <shadow_coin
        lda z:shadow_coin
        ; b0:71D9 ANDA #$BF ; b6 끔(게임이 끝날 때 8764 에서 다시 켠다)
        and #$BF
        ; b0:71DB STA <shadow_coin
        sta z:shadow_coin
        ; b0:71DD STA >IO_COIN_COUNTER
        ; b0:71E0 JSR scroll_reset_b0
        jsr scroll_reset_b0
        ; b0:71E3 CLR <game_step ; 모든 단계 카운터를 0으로
        stz a:game_step
        ; b0:71E5 CLR <sub_step
        stz a:sub_step
        ; b0:71E7 CLR <sub_step2
        stz a:sub_step2
        ; b0:71E9 CLR <game_running ; 크레디트를 넣은 게임 아님
        stz a:game_running
        ; b0:71EB INC <main_mode ; 메인 모드 1: 어트랙트
        inc a:main_mode
        ; b0:71ED RTS
        rts

; DSW3 에 따라 칩 1의 반전 비트(CTRL7 의 b3)를 설정한다. 진입점 71F2: CTRL7 을 B로 받아 같은 처리.
set_screen_flip_b0:
        ; b0:71EE LDB <shadow_ctrl7
        ldx z:shadow_ctrl7
        stx z:rB
        ; b0:71F0 ANDB #$F7
        lda z:rB
        and #$F7
        sta z:rB
set_screen_flip_b0_in_b:
        ; b0:71F2 LDA <dsw3_inv
        lda z:dsw3_inv
        ; b0:71F4 ANDA #$01 ; DSW3 b0: 화면 반전
        and #$01
        ; b0:71F6 BEQ b0_loc_71FA
        beq b0_loc_71FA
        ; b0:71F8 EORB #$08 ; b3: 반전
        lda z:rB
        eor #$08
        sta z:rB
b0_loc_71FA:
        ; b0:71FA STB <shadow_ctrl7
        ldx z:rB
        stx z:shadow_ctrl7
        ; b0:71FC STB >K1_CTRL7
        ; b0:71FF RTS
        rts

; 두 칩의 스크롤 레지스터와 칩 1용 인터럽트 사본을 0으로 한다.
scroll_reset_b0:
        ; b0:7200 CLRA
        cla
        ; b0:7201 STA >K1_CTRL0 ; 레지스터 자체
        ; b0:7204 STA >K2_CTRL0
        ; b0:7207 STA >K1_CTRL2
        ; b0:720A STA >K2_CTRL2
        ; b0:720D STA <k1_scroll_x ; 인터럽트가 쓰는 사본
        sta z:k1_scroll_x
        ; b0:720F STA <k1_scroll_y
        sta z:k1_scroll_y
        ; b0:7211 RTS
        rts

; 물체 기록 1200-1F7F 와 스프라이트 버퍼 빈 부분 3300-37FF, 3B00-3FBF, 5300-57FF 의 변수를 지운다. 8692 와 같다.
clear_object_ram_b0:
        ; b0:7212 LDX #p1_obj ; 물체 기록
        ldx #<(p1_obj)
        stx z:rX
        ldx #>(p1_obj)
        stx z:rX+1
        ; b0:7215 LDU #$0000
        stz z:rU
        stz z:rU+1
b0_loc_7218:
        ; b0:7218 STU ,X++
        lda z:rU+1
        sta (rX)
        lda z:rU
        ldy #1
        sta (rX),y
        inc z:rX
        bne L83_
        inc z:rX+1
L83_:
        inc z:rX
        bne L84_
        inc z:rX+1
L84_:
        ; b0:721A CMPX #$1F80
        ldx z:rX+1
        cpx #$1E
        ; b0:721D BCS b0_loc_7218
        bcc b0_loc_7218
        ; b0:721F LDY #hs_p1_colour ; 칩 1 스프라이트 버퍼 0 뒤의 변수
        jsr clear_work
        rts

; 어트랙트 단계 1(타이틀), 하위 단계 0: 스크롤 0, 반전, 화면 지우기 요청.
title_init:
        ; b0:723C JSR scroll_reset_b0
        jsr scroll_reset_b0
        ; b0:723F JSR set_screen_flip_b0
        jsr set_screen_flip_b0
        ; b0:7242 LDA #$01
        lda #$01
        ; b0:7244 STA <clear_busy
        sta z:clear_busy
        ; b0:7246 LDD #$0000 ; 명령 0: 화면 지우기
        stz z:rB
        lda #$00
        ; b0:7249 JSR cmd_add_b0
        jsr far_s_cmd_add_b0
        ; b0:724C INC <sub_step
        inc a:sub_step
        ; b0:724E RTS
        rts

; 게임 단계 5(스테이지 완료), 하위 단계 0: 종류 0 스테이지 뒤에 랭크를 올리고, 모든 플레이어를 다시 만들게 하고, 물체와 화면을 지운다.
stage_end_init:
        ; b0:724F CLR <stage_time ; 스테이지 시간 0
        stz a:stage_time
        ; b0:7251 LDA <stage_type
        lda z:stage_type
        ; b0:7253 BNE b0_loc_7263 ; 스테이지 종류 0만
        bne b0_loc_7263
        ; b0:7255 LDB <rank_at_start ; 기본 랭크 + 3, 최대 $0C
        ldx z:rank_at_start
        stx z:rB
        ; b0:7257 ADDB #$03
        lda z:rB
        clc
        adc #$03
        sta z:rB
        ; b0:7259 CMPB #$0C
        ldx z:rB
        cpx #$0C
        ; b0:725B BLS b0_loc_725F
        bcc b0_loc_725F
        beq b0_loc_725F
        ; b0:725D LDB #$0C ; 필요한 적 없음: 스위치는 최대 6, 유형 0 스테이지 두 개가 3씩 더해 $0C
        ldx #$0C
        stx z:rB
b0_loc_725F:
        ; b0:725F STB <rank_at_start
        ldx z:rB
        stx z:rank_at_start
        ; b0:7261 STB <rank ; 진행 중인 랭크는 여기서 다시 시작
        ldx z:rB
        stx z:rank
b0_loc_7263:
        ; b0:7263 LDA <players_active ; 아직 플레이 중인 사람은 모두 새 기록을 받는다
        lda a:players_active
        ; b0:7265 STA <join_request
        sta a:join_request
        ; b0:7267 JSR clear_object_ram_b0
        jsr clear_object_ram_b0
        ; b0:726A INC <sub_step
        inc a:sub_step
        ; b0:726C INC <clear_busy
        inc z:clear_busy
        ; b0:726E LDD #$0000 ; 명령 0: 화면 지우기
        stz z:rB
        lda #$00
        ; b0:7271 JMP cmd_add_b0
        jmp far_s_cmd_add_b0

; 게임 단계 6, 하위 단계 3: "THE END"를 $FF 프레임 유지한 뒤 물체와 화면을 지운다.
the_end_wait:
        ; b0:7274 DEC <step_timer
        dec a:step_timer
        ; b0:7276 BNE b0_loc_7289 ; 시간이 안 지남
        bne b0_loc_7289
        ; b0:7278 JSR clear_object_ram_b0
        jsr clear_object_ram_b0
        ; b0:727B INC <clear_busy
        inc z:clear_busy
        ; b0:727D LDD #$0000 ; 명령 0: 화면 지우기
        stz z:rB
        lda #$00
        ; b0:7280 JSR cmd_add_b0
        jsr far_s_cmd_add_b0
        ; b0:7283 INC <sub_step
        inc a:sub_step
        ; b0:7285 LDA #$50 ; 다음 단계까지 $50 프레임
        lda #$50
        ; b0:7287 STA <end_wait_timer
        sta a:end_wait_timer
b0_loc_7289:
        ; b0:7289 RTS
        rts

; 어트랙트 단계 0: 코인 카운터 포트 비트 0-2와 6 끔; 다음 어트랙트 단계.
attract_init:
        ; b0:728A LDA <shadow_coin
        lda z:shadow_coin
        ; b0:728C ANDA #$B8
        and #$B8
        ; b0:728E ORA #$00 ; 효과 없음
        ora #$00
        ; b0:7290 STA <shadow_coin
        sta z:shadow_coin
        ; b0:7292 STA >IO_COIN_COUNTER
        ; b0:7295 INC <attract_step ; 어트랙트 단계 1: 타이틀
        inc a:attract_step
        ; b0:7297 CLR <game_step
        stz a:game_step
        ; b0:7299 CLR <sub_step
        stz a:sub_step
        ; b0:729B RTS
        rts

; 타이틀, 하위 단계 2, 크레디트 없음: "PLEASE DEPOSIT COIN"을 $60 프레임 표시한다.
title_no_credit:
        ; b0:729C LDD #$0106 ; 명령 1: 메시지 6
        ldx #$06
        stx z:rB
        lda #$01
        ; b0:729F JSR cmd_add_b0
        jsr far_s_cmd_add_b0
        ; b0:72A2 LDA #$60 ; $60프레임
        lda #$60
        ; b0:72A4 STA <step_timer
        sta a:step_timer
        ; b0:72A6 INC <sub_step
        inc a:sub_step
        ; b0:72A8 CLR <sub_step2
        stz a:sub_step2
        ; b0:72AA CLR p1_obj ; 플레이어 1의 상태 바이트 끔
        stz a:p1_obj
        ; b0:72AD CLR p1_state
        stz a:p1_state
        ; b0:72B0 RTS
        rts

; 타이틀, 하위 단계 3: 시간이 지나면 다음 어트랙트 단계로 간다.
title_no_credit_wait:
        ; b0:72B1 DEC <step_timer
        dec a:step_timer
        ; b0:72B3 BNE b0_loc_72BF
        bne b0_loc_72BF
        ; b0:72B5 INC <attract_step ; 어트랙트 단계 2
        inc a:attract_step
        ; b0:72B7 CLR <sub_step
        stz a:sub_step
        ; b0:72B9 CLR <sub_step2
        stz a:sub_step2
        ; b0:72BB LDA #$20 ; $20프레임
        lda #$20
        ; b0:72BD STA <step_timer
        sta a:step_timer
b0_loc_72BF:
        ; b0:72BF RTS
        rts

; 타이틀, 하위 단계 4, 크레디트 있음: "PRESS START"와 몇 명이 할 수 있는지 알리는 깜박이는 줄, $60 프레임.
title_credit:
        ; b0:72C0 DEC <step_timer
        dec a:step_timer
        ; b0:72C2 BEQ b0_loc_72F7 ; 시간 지남
        beq b0_loc_72F7
        ; b0:72C4 LDD #$0200 ; 명령 2: 글자 색 0
        stz z:rB
        lda #$02
        ; b0:72C7 JSR cmd_add_b0
        jsr far_s_cmd_add_b0
        ; b0:72CA LDD #$0103 ; 메시지 3 "PRESS START"
        ldx #$03
        stx z:rB
        lda #$01
        ; b0:72CD JSR cmd_add_b0
        jsr far_s_cmd_add_b0
        ; b0:72D0 LDA <title_blink_count
        lda a:title_blink_count
        ; b0:72D2 INC <title_blink_count
        inc a:title_blink_count
        ; b0:72D4 ANDA #$1F ; 깜박임 주기 $20 프레임
        and #$1F
        ; b0:72D6 BEQ b0_loc_72E3 ; 주기 시작: 줄을 표시
        beq b0_loc_72E3
        ; b0:72D8 CMPA #$14 ; $14 프레임 뒤 ...
        cmp #$14
        ; b0:72DA BNE b0_loc_72E2
        bne b0_loc_72E2
        ; b0:72DC LDD #$0185 ; ... 지운다(메시지 5, b7 = 지우기)
        ldx #$85
        stx z:rB
        lda #$01
        ; b0:72DF JSR cmd_add_b0
        jsr far_s_cmd_add_b0
b0_loc_72E2:
        ; b0:72E2 RTS
        rts
b0_loc_72E3:
        ; b0:72E3 LDA <credits ; 크레디트가 정확히 하나일 때만 0
        lda a:credits
        ; b0:72E5 DECA
        dec a
        ; b0:72E6 ORA <free_play ; 무료 플레이는 두 명분으로 친다
        ora z:free_play
        ; b0:72E8 BNE b0_loc_72F1
        bne b0_loc_72F1
        ; b0:72EA LDD #$0104 ; 메시지 4 "ONE PLAYER ONLY"
        ldx #$04
        stx z:rB
        lda #$01
        ; b0:72ED JSR cmd_add_b0
        jsr far_s_cmd_add_b0
        ; b0:72F0 RTS
        rts
b0_loc_72F1:
        ; b0:72F1 LDD #$0105 ; 메시지 5 "ONE OR TWO PLAYERS"
        ldx #$05
        stx z:rB
        lda #$01
        ; b0:72F4 JMP cmd_add_b0
        jmp far_s_cmd_add_b0
b0_loc_72F7:
        ; b0:72F7 INC <attract_step ; 어트랙트 단계 2
        inc a:attract_step
        ; b0:72F9 CLR <game_step
        stz a:game_step
        ; b0:72FB CLR <sub_step
        stz a:sub_step
        ; b0:72FD CLR <step_timer
        stz a:step_timer
        ; b0:72FF CLR <title_blink_count ; 깜박임 카운터
        stz a:title_blink_count
        ; b0:7301 RTS
        rts

; 어트랙트 단계 3(데모 게임), 단계 0: 앞선 화면 지우기를 기다린 뒤 새로 요청한다.
demo_init:
        ; b0:7302 TST <clear_busy
        ldx z:clear_busy
        ; b0:7304 BNE b0_loc_7310 ; 아직 지우는 중
        bne b0_loc_7310
        ; b0:7306 INC <game_step
        inc a:game_step
        ; b0:7308 INC <clear_busy
        inc z:clear_busy
        ; b0:730A LDD #$0000 ; 명령 0: 화면 지우기
        stz z:rB
        lda #$00
        ; b0:730D JMP cmd_add_b0
        jmp far_s_cmd_add_b0
b0_loc_7310:
        ; b0:7310 RTS  ; 필요한 적 없음: 그림의 화면 지우기는 오래전에 끝남
        rts

; 어트랙트 단계 4(순위표), 단계 0: 화면 지우기를 요청한다.
ranking_init:
        ; b0:7311 TST <clear_busy
        ldx z:clear_busy
        ; b0:7313 BNE b0_loc_732B ; 아직 지우는 중
        bne b0_loc_732B
        ; b0:7315 LDA #$01
        lda #$01
        ; b0:7317 STA <clear_busy
        sta z:clear_busy
        ; b0:7319 INC <game_step
        inc a:game_step
        ; b0:731B LDD #$0000 ; 명령 0: 화면 지우기
        stz z:rB
        lda #$00
        ; b0:731E JMP cmd_add_b0
        jmp far_s_cmd_add_b0

; 어트랙트 단계 4, 단계 2: 순위표를 유지한 뒤 어트랙트 단계 0부터 다시 시작한다.
ranking_wait:
        ; b0:7321 DEC <step_timer
        dec a:step_timer
        ; b0:7323 BNE b0_loc_732B ; 시간이 안 지남
        bne b0_loc_732B
        ; b0:7325 CLR <attract_step ; 타이틀로 돌아감
        stz a:attract_step
        ; b0:7327 CLR <game_step
        stz a:game_step
        ; b0:7329 CLR <sub_step
        stz a:sub_step
b0_loc_732B:
        ; b0:732B RTS
        rts

; 게임 단계 6, 하위 단계 0의 끝(85ED 에서 점프): 스프라이트로 컨티뉴 화면을 만든다: "CONTINUE"와 점으로 된 숫자, 10 부터 시작.
; 컨티뉴를 세 번 했거나 게임을 끝냈으면 표시하지 않는다(CCFC 가 continue_count 를 3으로 설정).
continue_init:
        ; b0:732C LDA <continue_count
        lda z:continue_count
        ; b0:732E CMPA #$03 ; 컨티뉴는 최대 3번
        cmp #$03
        ; b0:7330 BCC b0_loc_733A
        bcs b0_loc_733A
        ; b0:7332 LDU #word_continue ; "CONTINUE"
        ldx #<(word_continue)
        stx z:rU
        ldx #>(word_continue)
        stx z:rU+1
        ; b0:7335 JSR word_init
        jsr word_init
        ; b0:7338 BSR dots_init ; 점 30 개 전부
        jsr dots_init
b0_loc_733A:
        ; b0:733A LDD #$0000 ; 8의 가로대인 점 8을 지우고 ...
        stz z:rB
        lda #$00
        ; b0:733D STA p2_obj
        sta a:p2_obj
        ; b0:7340 STA continue_dot11 ; ... 점 11 도 지운다: 숫자가 10 으로 읽힌다
        sta a:continue_dot11
        ; b0:7343 STD <p1_joined ; 두 플레이어 모두 다시 크레디트를 낼 수 있다
        sta z:p1_joined
        ldx z:rB
        stx z:p1_joined+1
        ; b0:7345 LDA #$0A ; 10 부터 센다
        lda #$0A
        ; b0:7347 STA continue_digit
        sta a:continue_digit
        ; b0:734A LDB #$80 ; 10 은 $80 프레임 머문다
        ldx #$80
        stx z:rB
        ; b0:734C STB continue_digit_timer
        ldx z:rB
        stx a:continue_digit_timer
        ; b0:734F INC <sub_step
        inc a:sub_step
        ; b0:7351 CLR <all_players_out ; 이벤트 처리됨
        stz z:all_players_out
        ; b0:7353 RTS
        rts

; X = $1210 부터의 기록에 점 스프라이트 30 개를 넣는다(두 플레이어를 모두 덮어쓴다).
dots_init:
        ; b0:7354 LDX #p1_rec
        ldx #<(p1_rec)
        stx z:rX
        ldx #>(p1_rec)
        stx z:rX+1
        ; b0:7357 LDA #$1E ; 점 30 개
        lda #$1E
        ; b0:7359 STA <tmp54
        sta z:tmp54
        ; b0:735B LDD #$7070 ; 숫자의 모서리
        ldx #$70
        stx z:rB
        lda #$70
        ; b0:735E STD <tmp55
        sta z:tmp55
        ldx z:rB
        stx z:tmp55+1
        ; b0:7360 LDU #dot_offsets
        ldx #<(dot_offsets)
        stx z:rU
        ldx #>(dot_offsets)
        stx z:rU+1
dots_init_loop:
        ; b0:7363 LDD #$8106 ; 상태 바이트: 보임; 속성 6: 8x8 픽셀
        ldx #$06
        stx z:rB
        lda #$81
        ; b0:7366 STA <<-$10,X
        tax
        clc
        lda z:rX
        adc #<(-16)
        sta z:rP
        lda z:rX+1
        adc #>(-16)
        sta z:rP+1
        txa
        sta (rP)
        ; b0:7368 STB <<3,X
        lda z:rB
        ldy #3
        sta (rX),y
        ; b0:736A LDD #$0200 ; 스프라이트 코드 2, 색 0
        stz z:rB
        lda #$02
        ; b0:736D STD <<-8,X
        tax
        clc
        lda z:rX
        adc #<(-8)
        sta z:rP
        lda z:rX+1
        adc #>(-8)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
        ; b0:736F LDD ,U++ ; 이 점의 오프셋
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L88_
        inc z:rU+1
L88_:
        inc z:rU
        bne L89_
        inc z:rU+1
L89_:
        ; b0:7371 ADDA <tmp55
        clc
        adc z:tmp55
        ; b0:7373 STA <<-$0C,X
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        sta (rP)
        ; b0:7375 ADDB <tmp56 ; 모니터의 세로
        lda z:rB
        clc
        adc z:tmp56
        sta z:rB
        ; b0:7377 STB <<-$0A,X
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; b0:7379 LEAX <$18,X ; 다음 기록
        tay
        clc
        lda z:rX
        adc #24
        sta z:rX
        bcc L90_
        inc z:rX+1
L90_:
        tya
        ; b0:737C DEC <tmp54
        dec z:tmp54
        ; b0:737E BNE dots_init_loop
        beq *+5
        jmp dots_init_loop
        ; b0:7380 RTS
        rts

; 단어의 글자 8개를 X = $1660 부터의 기록에 넣는다. U = 워드 8개: 스프라이트 코드, 하위 타일.
word_init:
        ; b0:7381 LDX #soldiers
        ldx #<(soldiers)
        stx z:rX
        ldx #>(soldiers)
        stx z:rX+1
        ; b0:7384 LDA #$08 ; 글자 8개
        lda #$08
        ; b0:7386 STA <tmp54
        sta z:tmp54
        ; b0:7388 LDD #$9850 ; 첫 글자의 위치
        ldx #$50
        stx z:rB
        lda #$98
        ; b0:738B STD <tmp55
        sta z:tmp55
        ldx z:rB
        stx z:tmp55+1
b0_loc_738D:
        ; b0:738D LDD #$8106 ; 보임, 8x8 픽셀
        ldx #$06
        stx z:rB
        lda #$81
        ; b0:7390 STA <<-$10,X
        tax
        clc
        lda z:rX
        adc #<(-16)
        sta z:rP
        lda z:rX+1
        adc #>(-16)
        sta z:rP+1
        txa
        sta (rP)
        ; b0:7392 STB <<3,X
        lda z:rB
        ldy #3
        sta (rX),y
        ; b0:7394 LDD <tmp55
        ldx z:tmp55+1
        stx z:rB
        lda z:tmp55
        ; b0:7396 STA <<-$0C,X
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        sta (rP)
        ; b0:7398 STB <<-$0A,X
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; b0:739A LDD ,U++ ; 글자의 코드와 하위 타일
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L91_
        inc z:rU+1
L91_:
        inc z:rU
        bne L92_
        inc z:rU+1
L92_:
        ; b0:739C STD <<-8,X
        tax
        clc
        lda z:rX
        adc #<(-8)
        sta z:rP
        lda z:rX+1
        adc #>(-8)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
        ; b0:739E LDA <tmp55
        lda z:tmp55
        ; b0:73A0 SUBA #$08 ; 다음 글자는 8픽셀 오른쪽
        sec
        sbc #$08
        ; b0:73A2 STA <tmp55
        sta z:tmp55
        ; b0:73A4 LEAX <$18,X
        tay
        clc
        lda z:rX
        adc #24
        sta z:rX
        bcc L93_
        inc z:rX+1
L93_:
        tya
        ; b0:73A7 DEC <tmp54
        dec z:tmp54
        ; b0:73A9 BNE b0_loc_738D
        beq *+5
        jmp b0_loc_738D
        ; b0:73AB RTS
        rts

; 게임 단계 6, 하위 단계 4: 화면 지우기와 $50 프레임을 더 기다린 뒤 게임 단계 7, 이름 입력.
the_end_clear:
        ; b0:74BC TST <clear_busy
        ldx z:clear_busy
        ; b0:74BE BNE b0_loc_74D4 ; 아직 지우는 중
        bne b0_loc_74D4
        ; b0:74C0 LDA <shadow_k1_ctrl6
        lda z:shadow_k1_ctrl6
        ; b0:74C2 ANDA #$CF ; 팔레트 뱅크 0
        and #$CF
        ; b0:74C4 STA >K1_CTRL6
        ; b0:74C7 STA <shadow_k1_ctrl6
        sta z:shadow_k1_ctrl6
        ; b0:74C9 DEC >end_wait_timer ; $50 프레임, 7285 에서
        dec a:end_wait_timer
        ; b0:74CC BNE b0_loc_74D4
        bne b0_loc_74D4
        ; b0:74CE INC <game_step ; 게임 단계 7
        inc a:game_step
        ; b0:74D0 CLR <sub_step
        stz a:sub_step
        ; b0:74D2 CLR <sub_step2
        stz a:sub_step2
b0_loc_74D4:
        ; b0:74D4 RTS
        rts

; 게임 단계 6, 하위 단계 2: 아무도 컨티뉴하지 않음, "THE END"를 $FF 프레임 표시한다.
the_end_init:
        ; b0:74AF LDU #word_the_end
        ldx #<(word_the_end)
        stx z:rU
        ldx #>(word_the_end)
        stx z:rU+1
        ; b0:74B2 JSR word_init
        jsr word_init
        ; b0:74B5 LDA #$FF ; $FF프레임
        lda #$FF
        ; b0:74B7 STA <step_timer
        sta a:step_timer
        ; b0:74B9 INC <sub_step
        inc a:sub_step
b0_loc_74BB:
        ; b0:74BB RTS
        rts

; 글을 바로 그린다(837D 에서 점프). U = 색 바이트, 문자들(+$30), 끝 $3F; X = 칩 1 텍스트 열의 타일 주소.
text_draw_rom:
        ; b0:74D5 LDA ,U+ ; 첫 바이트: 색
        lda (rU)
        inc z:rU
        bne L100_
        inc z:rU+1
L100_:
        ; b0:74D7 STA <tmp56
        sta z:tmp56
b0_loc_74D9:
        ; b0:74D9 LDB ,U+
        lda (rU)
        sta z:rB
        inc z:rU
        bne L101_
        inc z:rU+1
L101_:
        ; b0:74DB CMPB #$3F ; 끝 표시
        ldx z:rB
        cpx #$3F
        ; b0:74DD BEQ b0_loc_74BB
        beq b0_loc_74BB
        ; b0:74DF SUBB #$30 ; 문자는 ASCII로 저장되어 있고 타일은 "0"에서 시작
        lda z:rB
        sec
        sbc #$30
        sta z:rB
        ; b0:74E1 LDA <tmp56
        lda z:tmp56
        ; b0:74E3 STA >-$400,X ; 색 RAM은 타일보다 $400 아래
        ldx #$00
        ldy #$FC
        jsr vpokeX
        ; b0:74E7 STB ,X
        ldx #$00
        ldy #$00
        jsr vpokeBX
        ; b0:74E9 LEAX <-$20,X ; 다음 문자: 한 행 위 = 모니터에서 오른쪽
        tay
        sec
        lda z:rX
        sbc #32
        sta z:rX
        bcs L102_
        dec z:rX+1
L102_:
        tya
        ; b0:74EC CMPX #$2400 ; 주소를 타일 RAM 안에 둔다
        ldx z:rX+1
        cpx #$24
        bne L103_
        ldx z:rX
        cpx #$00
L103_:
        ; b0:74EF BCC b0_loc_74F5
        bcs b0_loc_74D9
        ; b0:74F1 LEAX >$0400,X ; 필요한 적 없음: 데모의 두 문자열은 범위 안에 있음
        tay
        clc
        lda z:rX
        adc #<(1024)
        sta z:rX
        lda z:rX+1
        adc #>(1024)
        sta z:rX+1
        tya
b0_loc_74F5:
        ; b0:74F5 BRA b0_loc_74D9
        bra b0_loc_74D9
