; CODE3: 아케이드 코드 8155 - 85ED 를 옮긴 것(원본: src/main/boot_and_flow.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 현재 스테이지의 팔레트 세트를 불러온다.
palette_load_stage:
        ; 8155 LDA <stage_palette
        lda z:stage_palette

; 스테이지 목록의 팔레트 세트 A를 불러온다. 입력: A = 번호.
palette_load_nr:
        ; 8157 LDY #palette_sets_stage ; 스테이지 세트 목록, 뱅크 9
        ldx #<(palette_sets_stage)
        stx z:rY
        ldx #>(palette_sets_stage)
        stx z:rY+1

; 128 색을 모두 불러온다. 입력: Y = 뱅크 9의 팔레트 세트 목록, A = 인덱스. 한 세트는 16 색을 가리키는 포인터 8개. 끝나면 뱅크 9가 선택된 채로 남는다.
palette_load:
        ; 815B STA <saved_a
        sta z:saved_a
        ; 815D LDA #$09 ; 뱅크 9
        lda #$09
        ; 815F STA IO_BANKSWITCH
        jsr setbank
        ; 8162 LDA <saved_a
        lda z:saved_a
        ; 8164 LDX #PALETTE
        ldx #<(PALETTE)
        stx z:rX
        ldx #>(PALETTE)
        stx z:rX+1
        ; 8167 LDB #$08 ; 팔레트 8개
        ldx #$08
        stx z:rB
        ; 8169 STB <tmp55
        ldx z:rB
        stx z:tmp55
        ; 816B LSLA
        asl a
        ; 816C LDY A,Y ; 세트
        tay
        lda (rY),y
        sta z:rT
        iny
        lda (rY),y
        sta z:rY
        lda z:rT
        sta z:rY+1
loc_816F:
        ; 816F LDU ,Y ; 팔레트
        lda (rY)
        sta z:rU+1
        ldy #1
        lda (rY),y
        sta z:rU
        ; 8171 LDA #$10 ; 색 16개
        lda #$10
        ; 8173 STA <tmp54
        sta z:tmp54
loc_8175:
        ; 8175 LDD ,U++ ; 색, ROM에는 상위 바이트가 먼저
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L247_
        inc z:rU+1
L247_:
        inc z:rU
        bne L248_
        inc z:rU+1
L248_:
        ; 8177 STB ,X+ ; 팔레트 RAM은 하위 바이트가 먼저 와야 한다
        tax
        lda z:rB
        sta (rX)
        sax
        inc z:rX
        bne L249_
        inc z:rX+1
L249_:
        ; 8179 STA ,X+
        sta (rX)
        inc z:rX
        bne L250_
        inc z:rX+1
L250_:
        ; 817B DEC <tmp54
        dec z:tmp54
        ; 817D BNE loc_8175
        bne loc_8175
        ; 817F LEAY <<2,Y ; 세트의 다음 포인터
        inc z:rY
        bne L251_
        inc z:rY+1
L251_:
        inc z:rY
        bne L252_
        inc z:rY+1
L252_:
        ; 8181 DEC <tmp55
        dec z:tmp55
        ; 8183 BNE loc_816F
        bne loc_816F
        ; 8185 RTS
        rts

; 수직 귀선 인터럽트: 한 프레임의 게임 로직 전체. 지난번에 채운 스프라이트 버퍼를 표시하고, 스크롤 레지스터를 쓰고, 소리 하나를 보내고, 입력을 읽고, 현재 모드를 실행한다.
irq_handler:
        ; 8186 LDA <shadow_ctrl7
        lda z:shadow_ctrl7
        ; 8188 ANDA #$FD ; b1 끔: 인터럽트 확인, 더는 걸리지 않게 한다
        and #$FD
        ; 818A STA <shadow_ctrl7
        sta z:shadow_ctrl7
        ; 818C STA >K1_CTRL7
        ; 818F STA >K2_CTRL7
        ; 8192 STA >IO_WATCHDOG ; 정기적인 워치독 리셋은 여기뿐
        ; 8195 LDA <shadow_ctrl3
        lda z:shadow_ctrl3
        ; 8197 EORA #$08 ; b3 = 스프라이트 버퍼: 지난 프레임에 채운 쪽을 표시
        eor #$08
        ; 8199 STA <shadow_ctrl3
        sta z:shadow_ctrl3
        ; 819B STA >K1_CTRL3
        ; 819E STA >K2_CTRL3
        ; 81A1 LDA <k1_scroll_x ; 첫째 칩의 스크롤
        lda z:k1_scroll_x
        ; 81A3 STA >K1_CTRL0
        ; 81A6 LDA <k1_scroll_y
        lda z:k1_scroll_y
        ; 81A8 STA >K1_CTRL2
        ; 81AB LDA k2_scroll_x ; 둘째 칩의 스크롤
        lda a:k2_scroll_x
        ; 81AE STA >K2_CTRL0
        ; 81B1 LDA k2_scroll_y
        lda a:k2_scroll_y
        ; 81B4 STA >K2_CTRL2
        ; 81B7 JSR sound_send_next ; 프레임당 소리는 많아야 하나
        jsr sound_send_next
        ; 81BA INC <frame_count
        inc a:frame_count
        ; 81BC LDA #$06 ; 뱅크 6
        lda #$06
        ; 81BE STA IO_BANKSWITCH
        jsr setbank
        ; 81C1 JSR input_players ; 두 조이스틱을 읽는다
        jsr input_players
        ; 81C4 JSR input_system ; 코인을 읽고 크레디트를 센다
        jsr input_system
        ; 81C7 LDA <game_running
        lda a:game_running
        ; 81C9 BNE loc_81D6 ; 게임 중에는 코인 소리 없음
        bne loc_81D6
        ; 81CB LDA <coin_edges ; 이 프레임에 코인이나 서비스 스위치가 닫혔나?
        lda z:coin_edges
        ; 81CD BEQ loc_81D6
        beq loc_81D6
        ; 81CF CLR <coin_edges
        stz z:coin_edges
        ; 81D1 LDB #$3B ; 코인 소리; 큐에 직접 넣으므로 데모 소리가 꺼져 있어도 난다
        ldx #$3B
        stx z:rB
        ; 81D3 JSR sound_enqueue
        jsr far_s_sound_enqueue
loc_81D6:
        ; 81D6 CLRA  ; 모드 처리 루틴은 뱅크 0에서 시작
        cla
        ; 81D7 STA IO_BANKSWITCH
        jsr setbank
        ; 81DA LDA <main_mode
        lda a:main_mode
        ; 81DC LSLA
        asl a
        ; 81DD LDX #main_mode_table
        ldx #<(main_mode_table)
        stx z:rX
        ldx #>(main_mode_table)
        stx z:rX+1
        ; 81E0 JSR [A,X] ; 전원 투입, 어트랙트, 게임 또는 서비스 모드
        tax
        jsr JT_81E0
        ; 81E2 LDA <shadow_ctrl7
        lda z:shadow_ctrl7
        ; 81E4 ORA #$02 ; 인터럽트를 다시 켠다
        ora #$02
        ; 81E6 STA <shadow_ctrl7
        sta z:shadow_ctrl7
        ; 81E8 STA >K1_CTRL7
        ; 81EB CLRA
        cla
        ; 81EC STA IO_BANKSWITCH ; 명령 루프는 뱅크 0을 전제로 한다
        jsr setbank
        ; 81EF RTI
        rts

; 화면 뒤집기 스위치(DSW3 b0)를 제어 레지스터에 복사한다.
flip_screen_set:
        ; 8205 LDB <shadow_ctrl7
        ldx z:shadow_ctrl7
        stx z:rB
        ; 8207 ANDB #$F7 ; b3 = 화면 뒤집기
        lda z:rB
        and #$F7
        sta z:rB
        ; 8209 LDA <dsw3_inv ; 스위치는 반전: 1 = 뒤집기 켬
        lda z:dsw3_inv
        ; 820B ANDA #$01
        and #$01
        ; 820D BEQ loc_8211
        beq loc_8211
        ; 820F EORB #$08
        lda z:rB
        eor #$08
        sta z:rB
loc_8211:
        ; 8211 STB <shadow_ctrl7 ; 첫째 칩에만 쓴다
        ldx z:rB
        stx z:shadow_ctrl7
        ; 8213 STB >K1_CTRL7
        ; 8216 RTS
        rts

; 모드 1: 어트랙트 단계를 실행하고, 스프라이트 목록을 만든 뒤, 시작 버튼을 본다(game_poll_start 로 이어짐).
mode_attract:
        ; 8217 LDA <attract_step
        lda a:attract_step
        ; 8219 LSLA  ; 워드 인덱스
        asl a
        ; 821A LDX #attract_step_table
        ldx #<(attract_step_table)
        stx z:rX
        ldx #>(attract_step_table)
        stx z:rX+1
        ; 821D JSR [A,X]
        tax
        jsr JT_821D
        ; 821F JSR sprites_build ; 이 프레임의 스프라이트 목록
        jsr sprites_build

; 게임 중이 아닐 때의 시작 버튼. 시작하면 크레디트 하나를 쓰고 game_running 및 main_mode 2를 설정한다(b0:6D1D 에서). 출력: join_request, 아무도 시작하지 않으면 그대로.
game_poll_start:
        ; 8222 LDA <join_request
        lda a:join_request
        ; 8224 PSHS A ; 이전 값을 보관
        pha
        ; 8226 CLR <join_request
        stz a:join_request
        clc
        ; 8228 JSR start_buttons
        jsr start_buttons
        ; 822B PULS A
        pla
        ; 822D LDB <join_request ; 누가 시작했나?
        ldx a:join_request
        stx z:rB
        ; 822F BNE loc_8234
        bne loc_8234
        ; 8231 STA <join_request ; 아니오: 이전 값으로 되돌린다
        sta a:join_request
loc_8233:
        ; 8233 RTS
        rts
loc_8234:
        ; 8234 BITB #$01 ; 새 게임: 시작을 누르지 않은 쪽은 목숨이 없다
        lda z:rB
        and #$01
        ; 8236 BNE loc_823A
        bne loc_823A
        ; 8238 CLR <p1_lives ; 플레이어 1 불참
        stz z:p1_lives
        clc
loc_823A:
        ; 823A BITB #$02
        lda z:rB
        and #$02
        ; 823C BNE loc_8233
        bne loc_8233
        ; 823E CLR <p2_lives ; 플레이어 2 불참
        stz z:p2_lives
        clc
        ; 8240 RTS
        rts

; 어트랙트 단계 1: 타이틀 화면. 첫 크레디트가 들어오면 문구가 맞도록 다시 시작한다.
attract_title:
        ; 824B LBSR credits_show_change ; 숫자가 바뀌었으면 크레디트 줄
        jsr credits_show_change
        ; 824E LDA <credits
        lda a:credits
        ; 8250 DECA  ; 크레디트가 정확히 하나일 때만 0
        dec a
        ; 8251 ORA <free_play ; 무료 플레이: 다시 시작하지 않음
        ora z:free_play
        ; 8253 BNE loc_8265
        bne loc_8265
        ; 8255 LDA <credit_event ; 지난번 확인 뒤 크레디트가 늘었나?
        lda z:credit_event
        ; 8257 BEQ loc_8265
        beq loc_8265
        ; 8259 CLR <credit_event
        stz z:credit_event
        ; 825B CLR <step_timer
        stz a:step_timer
        ; 825D LDA <sub_step
        lda a:sub_step
        ; 825F CMPA #$04 ; 이미 마지막 단계: 거기서 계속
        cmp #$04
        ; 8261 LBNE attract_restart_title ; 다른 단계: 처음부터
        bne attract_restart_title
loc_8265:
        ; 8265 LDA <sub_step
        lda a:sub_step
        ; 8267 LSLA
        asl a
        ; 8268 LDY #title_step_table ; sub_step 처리 루틴
        ldx #<(title_step_table)
        stx z:rY
        ldx #>(title_step_table)
        stx z:rY+1
        ; 826C JMP [A,Y]
        tax
        jmp (T_826C,x)

; 어트랙트 모드 중 코인: 타이틀로 돌아간다.
attract_restart_title:
        ; 82D9 CLR <title_blink_count
        stz a:title_blink_count
        ; 82DB CLR <game_step
        stz a:game_step
        ; 82DD CLR <sub_step
        stz a:sub_step
        ; 82DF CLR <sub_step2
        stz a:sub_step2
        ; 82E1 LDA #$01 ; attract_step 1 = 타이틀
        lda #$01
        ; 82E3 STA <attract_step
        sta a:attract_step
        ; 82E5 LDA #$40 ; 효과 없음: 타이틀은 타이머를 쓰기 전에 설정한다
        lda #$40
        ; 82E7 STA <step_timer
        sta a:step_timer
        ; 82E9 RTS
        rts

; 타이틀, sub_step 1: 지우기 명령을 기다린 뒤 문구들을 큐에 넣는다.
title_draw:
        ; 8278 TST <clear_busy ; 화면 지우기가 아직 큐에 있거나 실행 중
        ldx z:clear_busy
        ; 827A BNE loc_82A0
        bne loc_82A0
        ; 827C BSR palette_load_attract
        jsr palette_load_attract
        ; 827E JSR objects_clear
        jsr objects_clear
        ; 8281 LDX #title_cmd_list ; 보너스 목숨 문구, 크레디트 줄
        ldx #<(title_cmd_list)
        stx z:rX
        ldx #>(title_cmd_list)
        stx z:rX+1
        ; 8284 JSR cmd_add_list
        jsr cmd_add_list
        ; 8287 LDB #$00 ; 소리 0: 무음
        stz z:rB
        ; 8289 JSR sound_request
        jsr far_s_sound_request
        ; 828C LDD #$0200 ; 글자 색 0
        stz z:rB
        lda #$02
        ; 828F JSR cmd_add
        jsr cmd_add
        ; 8292 LDD #$010A ; 메시지 0A: KONAMI 로고와 (C) KONAMI 1987
        ldx #$0A
        stx z:rB
        lda #$01
        ; 8295 JSR cmd_add
        jsr cmd_add
        ; 8298 LDA <credits ; 크레디트 또는 무료 플레이?
        lda a:credits
        ; 829A ORA <free_play
        ora z:free_play
        ; 829C BNE loc_82A1
        bne loc_82A1
        ; 829E INC <sub_step ; 아니오: 다음 문구
        inc a:sub_step
loc_82A0:
        ; 82A0 RTS
        rts
loc_82A1:
        ; 82A1 LDA #$60 ; 예: 곧바로 "press start" 문구, $60 프레임 동안
        lda #$60
        ; 82A3 STA <step_timer
        sta a:step_timer
        ; 82A5 LDA #$04 ; sub_step 4
        lda #$04
        ; 82A7 STA <sub_step
        sta a:sub_step
        ; 82A9 RTS
        rts

; 타이틀, 데모 끝, 순위, 이름 입력에 쓰는 팔레트 세트를 불러온다.
palette_load_attract:
        ; 82AA LDY #palette_set_title ; 뱅크 9 목록의 항목 8
        ldx #<(palette_set_title)
        stx z:rY
        ldx #>(palette_set_title)
        stx z:rY+1

; 목록 Y(뱅크 9)의 첫 팔레트 세트를 불러온 뒤 뱅크 0을 선택한다.
palette_load_first:
        ; 82AE CLRA
        cla
        ; 82AF JSR palette_load
        jsr palette_load
        ; 82B2 CLRA  ; 뱅크 0
        cla
        ; 82B3 STA IO_BANKSWITCH
        jsr setbank
        ; 82B6 RTS
        rts

; 크레디트 수가 바뀌면 크레디트 줄을 다시 그린다.
credits_show_change:
        ; 82C2 LDA <credits
        lda a:credits
        ; 82C4 CMPA <credits_shown ; 지난 프레임 뒤로 바뀌었나?
        cmp a:credits_shown
        ; 82C6 BEQ loc_82D8
        beq loc_82D8
        ; 82C8 LDA #$3C ; 실행 중인 타이틀 단계에 지금부터 $3C 프레임을 준다
        lda #$3C
        ; 82CA STA <step_timer
        sta a:step_timer
        ; 82CC LDD #$0300 ; 숫자 색 0
        stz z:rB
        lda #$03
        ; 82CF JSR cmd_add
        jsr cmd_add
        ; 82D2 LDD #$0A00 ; 크레디트 줄
        stz z:rB
        lda #$0A
        ; 82D5 JMP cmd_add
        jmp cmd_add
loc_82D8:
        ; 82D8 RTS
        rts

; 어트랙트 단계 3: 데모 게임, 입력 스크립트로 진행. 실제 게임의 처리 루틴을 쓴다.
attract_demo:
        ; 82EA LDA <credit_event ; 크레디트가 들어오면 데모 종료
        lda z:credit_event
        ; 82EC BEQ loc_82F2
        beq loc_82F2
        ; 82EE CLR <credit_event
        stz z:credit_event
        ; 82F0 BRA attract_restart_title ; 코인은 credit_event 만 설정한다; 서비스 스위치는 attract_step 도 1로 설정한다(b6:6095)
        jmp attract_restart_title
loc_82F2:
        ; 82F2 LDA <game_step
        lda a:game_step
        ; 82F4 LSLA  ; game_step 처리 루틴
        asl a
        ; 82F5 LDY #demo_step_table
        ldx #<(demo_step_table)
        stx z:rY
        ldx #>(demo_step_table)
        stx z:rY+1
        ; 82F9 JSR [A,Y]
        tax
        jsr JT_82F9
        ; 82FB RTS
        rts

; 데모, 단계 1: 스크립트, 보통 게임과 같은 스위치, 첫 스테이지 불러오기(game_load_stage 가 단계 2로 넘긴다).
demo_setup:
        ; 8308 TST <clear_busy ; 화면이 아직 지워지지 않음
        ldx z:clear_busy
        ; 830A BNE loc_8346
        bne loc_8346
        ; 830C LDA #$06 ; 뱅크 6
        lda #$06
        ; 830E STA IO_BANKSWITCH
        jsr setbank
        ; 8311 LDX #demo_input_p1 ; 플레이어 1의 입력 스크립트, 뱅크 6
        ldx #<(demo_input_p1)
        stx z:rX
        ldx #>(demo_input_p1)
        stx z:rX+1
        ; 8314 STX <demo_p1_script
        ldx z:rX
        stx z:demo_p1_script+1
        ldx z:rX+1
        stx z:demo_p1_script
        ; 8316 LDX #demo_input_p2 ; 플레이어 2의 입력 스크립트
        ldx #<(demo_input_p2)
        stx z:rX
        ldx #>(demo_input_p2)
        stx z:rX+1
        ; 8319 STX <demo_p2_script
        ldx z:rX
        stx a:demo_p2_script+1
        ldx z:rX+1
        stx a:demo_p2_script
        ; 831B JSR game_vars_clear ; 랭크, 컨티뉴 횟수, 시작 플래그를 0으로
        jsr game_vars_clear
        ; 831E JSR flip_screen_set
        jsr flip_screen_set
        ; 8321 LDD #$0101 ; 플레이어 1만, 기록은 아직 준비 전
        ldx #$01
        stx z:rB
        lda #$01
        ; 8324 STD <players_active
        sta a:players_active
        ldx z:rB
        stx a:players_active+1
        ; 8326 LDD #$0201 ; DIP 스위치가 아닌 고정값: 난이도 2, 목숨 1
        ldx #$01
        stx z:rB
        lda #$02
        ; 8329 STA <difficulty
        sta z:difficulty
        ; 832B STB <lives_per_credit
        ldx z:rB
        stx z:lives_per_credit
        ; 832D STA <rank_at_start ; 랭크 2
        sta z:rank_at_start
        ; 832F STA <rank
        sta z:rank
        ; 8331 CLR <p1_lives ; 남은 목숨 없음
        stz z:p1_lives
        ; 8333 LDA #$01 ; 두 스크립트 모두 다음 프레임에 시작
        lda #$01
        ; 8335 STA <demo_p1_timer
        sta z:demo_p1_timer
        ; 8337 STA <demo_p2_timer
        sta a:demo_p2_timer
        ; 8339 JSR game_load_stage ; 항상 스테이지 0: 스테이지 번호는 지난 데모나 게임이 끝날 때 지워졌다
        jsr game_load_stage
        ; 833C JSR difficulty_init
        jsr difficulty_init
        ; 833F LDD #$0001 ; sub_step 0, step_timer 1
        ldx #$01
        stx z:rB
        lda #$00
        ; 8342 STA <sub_step
        sta a:sub_step
        ; 8344 STB <step_timer
        ldx z:rB
        stx a:step_timer
loc_8346:
        ; 8346 CLR <frame_count ; 그래서 데모는 항상 프레임 0에서 시작한다
        stz a:frame_count
        ; 8348 RTS
        rts

; 16 프레임마다 문구를 표시하거나 지운다.
demo_blink_game_over:
        ; 836A LDU #str_demo_game_over
        ldx #<(str_demo_game_over)
        stx z:rU
        ldx #>(str_demo_game_over)
        stx z:rU+1
        ; 836D LDA <frame_count
        lda a:frame_count
        ; 836F ANDA #$10 ; 프레임 카운트의 b4
        and #$10
        ; 8371 BEQ loc_8376
        beq loc_8376

; GAME OVER 위에 공백을 쓴다.
demo_erase_game_over:
        ; 8373 LDU #str_demo_blank
        ldx #<(str_demo_blank)
        stx z:rU
        ldx #>(str_demo_blank)
        stx z:rU+1
loc_8376:
        ; 8376 LDX #K1_TILE_B+$284 ; 점수 열의 화면 위치
        ldx #$84
        stx z:rX
        ldx #$2E
        stx z:rX+1
        ; 8379 CLRA
        cla
        ; 837A STA IO_BANKSWITCH
        jsr setbank
        ; 837D JMP text_draw_rom ; 문자열 복사
        jmp text_draw_rom

; 데모, 단계 4: 한 프레임을 플레이하고, GAME OVER를 깜박이고, 두 플레이어가 모두 죽으면 끝낸다.
demo_play:
        ; 8349 BSR demo_blink_game_over
        jsr demo_blink_game_over
        ; 834B JSR game_play ; 게임과 같은 프레임 루틴
        jsr far_s_game_play
        ; 834E LDA <all_players_out ; 데모 끝?
        lda z:all_players_out
        ; 8350 BEQ loc_8369
        beq loc_8369
        ; 8352 BSR demo_erase_game_over ; GAME OVER를 지운다
        jsr demo_erase_game_over
        ; 8354 JSR objects_clear
        jsr objects_clear
        ; 8357 JSR game_vars_clear
        jsr game_vars_clear
        ; 835A JSR stage_vars_clear
        jsr stage_vars_clear
        ; 835D INC <clear_busy ; 화면 지우기
        inc z:clear_busy
        ; 835F LDD #$0000
        stz z:rB
        lda #$00
        ; 8362 JSR cmd_add
        jsr cmd_add
        ; 8365 LDA #$05 ; 단계 5
        lda #$05
        ; 8367 STA <game_step
        sta a:game_step
loc_8369:
        ; 8369 RTS
        rts

; 데모, 단계 5: 팔레트와 스크롤을 되돌리고 순위로 넘어간다.
demo_end:
        ; 8396 TST <clear_busy ; 지우기 명령을 기다린다
        ldx z:clear_busy
        ; 8398 BNE loc_8369
        bne loc_8369
        ; 839A JSR palette_load_attract
        jsr palette_load_attract
        ; 839D JSR scroll_reset
        jsr scroll_reset
        ; 83A0 LDA >IO_DSW2 ; DIP 스위치를 여기서 다시 읽는다
        lda a:io_dsw2
        ; 83A3 COMA
        eor #$FF
        ; 83A4 STA <dsw2_inv
        sta z:dsw2_inv
        ; 83A6 CLR <all_players_out ; 게임 오버 처리가 끝났다
        stz z:all_players_out
        ; 83A8 INC <attract_step ; attract_step 4
        inc a:attract_step
        ; 83AA CLR <game_step
        stz a:game_step
        ; 83AC CLR <sub_step
        stz a:sub_step
        ; 83AE CLR <sub_step2
        stz a:sub_step2
        ; 83B0 RTS
        rts

; 두 칩을 스크롤 위치 0으로, 칩 1의 사본도 함께.
scroll_reset:
        ; 83B1 CLRA
        cla
        ; 83B2 STA >K1_CTRL0
        ; 83B5 STA >K2_CTRL0
        ; 83B8 STA >K1_CTRL2
        ; 83BB STA >K2_CTRL2
        ; 83BE STA <k1_scroll_x ; 인터럽트가 매 프레임 이 값을 복사한다
        sta z:k1_scroll_x
        ; 83C0 STA <k1_scroll_y
        sta z:k1_scroll_y
        ; 83C2 RTS
        rts

; 어트랙트 단계 4: 순위 목록.
attract_ranking:
        ; 83C3 LDA <credit_event ; 크레디트가 들어오면 타이틀로 돌아간다
        lda z:credit_event
        ; 83C5 BEQ loc_83CC
        beq loc_83CC
        ; 83C7 CLR <credit_event
        stz z:credit_event
        ; 83C9 JMP attract_restart_title
        jmp attract_restart_title
loc_83CC:
        ; 83CC LDA <game_step ; game_step 처리 루틴
        lda a:game_step
        ; 83CE LDY #ranking_step_table
        ldx #<(ranking_step_table)
        stx z:rY
        ldx #>(ranking_step_table)
        stx z:rY+1
        ; 83D2 LSLA
        asl a
        ; 83D3 JMP [A,Y]
        tax
        jmp (T_83D3,x)

; 순위, 단계 1.
ranking_draw:
        ; 83DB TST <clear_busy ; 지우기 명령을 기다린다
        ldx z:clear_busy
        ; 83DD BNE loc_8400
        bne loc_8400
        ; 83DF JSR palette_load_attract
        jsr palette_load_attract
        ; 83E2 LDX #ranking_cmd_list ; 순위 목록, 크레디트 줄, 메시지 7
        ldx #<(ranking_cmd_list)
        stx z:rX
        ldx #>(ranking_cmd_list)
        stx z:rX+1
        ; 83E5 JSR cmd_add_list
        jsr cmd_add_list
        ; 83E8 LDD #$1003 ; 점수 열의 테두리, 두 플레이어 모두
        ldx #$03
        stx z:rB
        lda #$10
        ; 83EB JSR cmd_add
        jsr cmd_add
        ; 83EE LDD #$0200 ; 글자 색 0
        stz z:rB
        lda #$02
        ; 83F1 JSR cmd_add
        jsr cmd_add
        ; 83F4 LDD #$010A ; 메시지 0A: KONAMI 로고와 저작권 줄
        ldx #$0A
        stx z:rB
        lda #$01
        ; 83F7 JSR cmd_add
        jsr cmd_add
        ; 83FA LDA #$60 ; $60 프레임 동안 표시
        lda #$60
        ; 83FC STA <step_timer
        sta a:step_timer
        ; 83FE INC <game_step
        inc a:game_step
loc_8400:
        ; 8400 RTS
        rts

; 어트랙트 단계 2: 색이 순환하는 전체 화면 그림.
attract_picture:
        ; 840C LDA <credit_event ; 크레디트가 들어오면 타이틀로 돌아간다
        lda z:credit_event
        ; 840E BEQ loc_8415
        beq loc_8415
        ; 8410 CLR <credit_event
        stz z:credit_event
        ; 8412 JMP attract_restart_title
        jmp attract_restart_title
loc_8415:
        ; 8415 LDA <game_step ; game_step 처리 루틴
        lda a:game_step
        ; 8417 LDY #picture_step_table
        ldx #<(picture_step_table)
        stx z:rY
        ldx #>(picture_step_table)
        stx z:rY+1
        ; 841B LSLA
        asl a
        ; 841C JMP [A,Y]
        tax
        jmp (T_841C,x)

; 그림, 단계 0: 화면을 지운다.
picture_clear:
        ; 8424 LDA #$01
        lda #$01
        ; 8426 STA <clear_busy ; 먼저 설정하고, 명령이 되돌린다
        sta z:clear_busy
        ; 8428 LDD #$0000
        stz z:rB
        lda #$00
        ; 842B JSR cmd_add
        jsr cmd_add
        ; 842E INC <game_step
        inc a:game_step
        ; 8430 RTS
        rts

; 그림, 단계 1: 음악, 팔레트, 색 순환, 타일.
picture_draw:
        ; 8431 TST <clear_busy ; 지우기 명령을 기다린다
        ldx z:clear_busy
        ; 8433 BNE loc_8472
        bne loc_8472
        ; 8435 LDB #$4D ; 사운드 4D
        ldx #$4D
        stx z:rB
        ; 8437 JSR sound_request
        jsr far_s_sound_request
        ; 843A LDY #palette_set_picture ; 그림의 팔레트 세트, 뱅크 9
        ldx #<(palette_set_picture)
        stx z:rY
        ldx #>(palette_set_picture)
        stx z:rY+1
        ; 843E JSR palette_load_first
        jsr palette_load_first
        ; 8441 LDA #$01
        lda #$01
        ; 8443 STA <step_timer
        sta a:step_timer
        ; 8445 JSR color_anim_stop_all ; 색 순환을 모두 멈춘다
        jsr color_anim_stop_all
        ; 8448 LDU #attract_picture_cycles_list ; 색 순환 5개의 목록, 뱅크 B
        ldx #<(attract_picture_cycles_list)
        stx z:rU
        ldx #>(attract_picture_cycles_list)
        stx z:rU+1
        ; 844B LDB #$05
        ldx #$05
        stx z:rB
        ; 844D JSR color_anim_start
        jsr color_anim_start
        ; 8450 LDD #$0200 ; 글자 색 0
        stz z:rB
        lda #$02
        ; 8453 JSR cmd_add
        jsr cmd_add
        ; 8456 LDD #$010A ; 메시지 0A: KONAMI 로고와 저작권 줄. 그림 자체는 LANCE와 BILL이 있는 CONTRA 로고
        ldx #$0A
        stx z:rB
        lda #$01
        ; 8459 JSR cmd_add
        jsr cmd_add
        ; 845C LDA #$00
        lda #$00
        ; 845E STA <step_timer
        sta a:step_timer
        ; 8460 LDA #$06 ; 뱅크 6
        lda #$06
        ; 8462 STA IO_BANKSWITCH
        jsr setbank
        ; 8465 JSR title_draw_tiles ; 그림을 두 칩에 복사
        jsr far_n_title_draw_tiles
        ; 8468 CLRA
        cla
        ; 8469 STA IO_BANKSWITCH
        jsr setbank
        ; 846C LDA #$C0 ; C0 카운트, 두 프레임마다 하나
        lda #$C0
        ; 846E STA <step_timer
        sta a:step_timer
        ; 8470 INC <game_step
        inc a:game_step
loc_8472:
        ; 8472 RTS
        rts

; 모드 2: 게임 단계를 실행한 뒤 스프라이트 목록을 만든다.
mode_game:
        ; 8486 LDA <game_step
        lda a:game_step
        ; 8488 LSLA
        asl a
        ; 8489 LDX #game_step_table
        ldx #<(game_step_table)
        stx z:rX
        ldx #>(game_step_table)
        stx z:rX+1
        ; 848C JSR [A,X]
        tax
        jsr JT_848C
        ; 848E JMP sprites_build ; 이 프레임의 스프라이트 목록
        jmp sprites_build

; 메인 루프에 명령을 추가한다. 입력: A = 명령, B = 매개변수. Y 변경. 큐(항목 32 개)가 가득 찼는지는 검사하지 않는다.
cmd_add:
        ; 84A1 LDY <cmd_q_write
        ldx a:cmd_q_write+1
        stx z:rY
        ldx a:cmd_q_write
        stx z:rY+1
        ; 84A4 STD ,Y++
        sta (rY)
        tax
        lda z:rB
        ldy #1
        sta (rY),y
        sax
        inc z:rY
        bne L253_
        inc z:rY+1
L253_:
        inc z:rY
        bne L254_
        inc z:rY+1
L254_:
        ; 84A6 CMPY #$11AF ; 마지막 워드는 11AE 에 있다
        ldx z:rY+1
        cpx #$11
        bne L255_
        ldx z:rY
        cpx #$AF
L255_:
        ; 84AA BLS loc_84B0
        bcc loc_84B0
        beq loc_84B0
        ; 84AC LDY #cmd_queue ; 처음으로 돌아감
        ldx #<(cmd_queue)
        stx z:rY
        ldx #>(cmd_queue)
        stx z:rY+1
loc_84B0:
        ; 84B0 STY <cmd_q_write
        ldx z:rY
        stx a:cmd_q_write+1
        ldx z:rY+1
        stx a:cmd_q_write
loc_84B3:
        ; 84B3 RTS
        rol a
        eor #1
        ror a
        rts

; 명령 목록을 추가한다. 입력: X = 명령, 매개변수 쌍; 끝 FF.
cmd_add_list:
        ; 84B4 LDD ,X++
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        inc z:rX
        bne L256_
        inc z:rX+1
L256_:
        inc z:rX
        bne L257_
        inc z:rX+1
L257_:
        ; 84B6 CMPA #$FF ; 명령 자리에 있는 끝 표시
        cmp #$FF
        ; 84B8 BEQ loc_84B3
        beq loc_84B3
        ; 84BA BSR cmd_add
        jsr cmd_add
        ; 84BC BRA cmd_add_list
        bra cmd_add_list

; 게임 단계 0: 새 게임 시작.
game_new:
        ; 84BE LDA <sub_step
        lda a:sub_step
        ; 84C0 LSLA
        asl a
        ; 84C1 LDY #game_new_table
        ldx #<(game_new_table)
        stx z:rY
        ldx #>(game_new_table)
        stx z:rY+1
        ; 84C5 JMP [A,Y]
        tax
        jmp (T_84C5,x)

; 새 게임, sub_step 0.
game_new_reset:
        ; 84CD JSR objects_clear ; 모든 물체 기록과 빈 스프라이트 RAM
        jsr objects_clear
        ; 84D0 JSR read_difficulty_switch ; DSW2 의 난이도
        jsr read_difficulty_switch
        ; 84D3 JSR stage_vars_clear ; 스테이지 변수, 따라서 스테이지 0
        jsr stage_vars_clear
        ; 84D6 JSR difficulty_init ; 3FC0-3FCD 의 난이도 카운터
        jsr difficulty_init
        ; 84D9 CLRA
        cla
        ; 84DA STA <stage_time
        sta a:stage_time
        ; 84DC STA IO_BANKSWITCH
        jsr setbank
        ; 84DF JMP game_init_rank ; DIP 스위치에서 랭크와 목숨, 보너스 점수, 활성 플레이어는 아직 없음
        jmp game_init_rank

; 게임 단계 1(데모 준비 겸용): 팔레트, 화면 뒤집기, 물체 지우기; 뱅크 0 쪽이 game_step 2로 넘긴다.
game_load_stage:
        ; 84E2 JSR palette_banks_0_1 ; 두 칩의 팔레트 뱅크를 원래대로
        jsr far_s_palette_banks_0_1
        ; 84E5 JSR palette_load_stage ; 스테이지의 색
        jsr palette_load_stage
        ; 84E8 CLRA
        cla
        ; 84E9 STA IO_BANKSWITCH
        jsr setbank
        ; 84EC JMP stage_init_end
        jmp stage_init_end

; 게임 단계 2(데모 겸용): 스테이지 앞의 그림과 스테이지 첫 화면.
stage_intro:
        ; 84EF LDA <sub_step
        lda a:sub_step
        ; 84F1 LDY #stage_intro_table
        ldx #<(stage_intro_table)
        stx z:rY
        ldx #>(stage_intro_table)
        stx z:rY+1
        ; 84F5 LSLA
        asl a
        ; 84F6 JMP [A,Y]
        tax
        jmp (T_84F6,x)

; 스테이지 도입, sub_step 2: 스테이지 변수를 설정하고 첫 화면을 그린다.
stage_intro_draw:
        ; 8502 TST <clear_busy ; 지우기 명령을 기다린다
        ldx z:clear_busy
        ; 8504 BNE loc_850F
        bne loc_850F
        ; 8506 JSR stage_start ; 스테이지 유형, 변형, 맵
        jsr stage_start
        ; 8509 LDA <rank_at_start ; 새 스테이지는 기본 랭크로 시작한다
        lda z:rank_at_start
        ; 850B STA <rank
        sta z:rank
        ; 850D INC <sub_step
        inc a:sub_step
loc_850F:
        ; 850F RTS
        rts

; 스테이지 도입, sub_step 4: 적 목록, 생성기, 음악.
stage_intro_end:
        ; 8510 JSR stage_enemy_list_init
        jsr stage_enemy_list_init
        ; 8513 BSR stage_music
        jsr stage_music
        ; 8515 INC <game_step ; game_step 3 = 레벨 시작
        inc a:game_step
        ; 8517 CLR <sub_step
        stz a:sub_step
loc_8519:
        ; 8519 RTS
        rts

; 현재 스테이지의 음악을 요청한다. 데모에서는 무음.
stage_music:
        ; 851A LDB <game_running
        ldx a:game_running
        stx z:rB
        ; 851C BEQ loc_8519 ; 데모: 음악 없음
        beq loc_8519
        ; 851E LDU #stage_music_table
        ldx #<(stage_music_table)
        stx z:rU
        ldx #>(stage_music_table)
        stx z:rU+1
        ; 8521 LDA <stage_type
        lda z:stage_type
        ; 8523 CMPA #$03 ; 유형 3은 스테이지 0과 스테이지 6에 나온다
        cmp #$03
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; 8525 BEQ loc_8532
        beq loc_8532
stage_music_from:
        ; 8527 LDB A,U
        tay
        lda (rU),y
        sta z:rB
        ; 8529 JMP sound_request
        jmp far_s_sound_request
loc_8532:
        ; 8532 TST <stage_variant
        ldx z:stage_variant
        ; 8534 BEQ stage_music_from ; 변형 0: 보통 표
        beq stage_music_from
        ; 8536 LDA stage6_section ; 스테이지의 구간, $CA92 의 스크롤 스크립트가 올린다
        lda a:stage6_section
        ; 8539 LDU #stage_music_type3_second
        ldx #<(stage_music_type3_second)
        stx z:rU
        ldx #>(stage_music_type3_second)
        stx z:rU+1
        ; 853C BRA stage_music_from
        bra stage_music_from

; 게임 단계 3(데모 겸용): 플레이어를 스테이지에 넣고 목숨과 점수 열을 출력한다.
game_level_start:
        ; 8542 JSR join_players ; 참가하는 플레이어의 기록을 준비
        jsr far_s_join_players
        ; 8545 CLRA
        cla
        ; 8546 STA IO_BANKSWITCH
        jsr setbank
        ; 8549 JSR lives_draw_active ; 목숨을 출력
        jsr lives_draw_active
        ; 854C LDD #$1003 ; 명령 10: 점수 열, 데모에서는 두 플레이어 모두
        ldx #$03
        stx z:rB
        lda #$10
        ; 854F TST <game_running
        ldx a:game_running
        ; 8551 BEQ loc_8557
        beq loc_8557
        ; 8553 LDA #$10
        lda #$10
        ; 8555 LDB <players_active ; 게임에서는 활성 플레이어만
        ldx a:players_active
        stx z:rB
loc_8557:
        ; 8557 JSR cmd_add ; 명령 10, B = 플레이어
        jsr cmd_add
        ; 855A LDU #k2_ram_4C02 ; $3F0 바이트 4C02-4FF1 을 0으로: 숨은 글자 열 뒤에 있는 칩 2의 빈 RAM; 주소로 읽는 코드는 없다
        bra cf_8567
cf_8567:
        ; 8567 LDD #$012E ; 플레이어 2는 $12E 프레임 뒤에 데모에 참가
        ldx #$2E
        stx z:rB
        lda #$01
        ; 856A STD demo_p2_delay
        sta a:demo_p2_delay
        ldx z:rB
        stx a:demo_p2_delay+1
        ; 856D CLR <frame_count ; 모든 레벨은 프레임 0에서 시작
        stz a:frame_count
        ; 856F INC <game_step ; game_step 4 = 플레이
        inc a:game_step
        ; 8571 CLR <sub_step
        stz a:sub_step
        ; 8573 RTS
        rts

; 게임 단계 5: 스테이지를 깼다.
game_stage_clear:
        ; 8581 CLRA
        cla
        ; 8582 STA IO_BANKSWITCH
        jsr setbank
        ; 8585 LDA <sub_step
        lda a:sub_step
        ; 8587 LSLA
        asl a
        ; 8588 LDY #stage_clear_table
        ldx #<(stage_clear_table)
        stx z:rY
        ldx #>(stage_clear_table)
        stx z:rY+1
        ; 858C JMP [A,Y]
        tax
        jmp (T_858C,x)

; 스테이지 클리어, sub_step 1: 스테이지를 하나 올리고, 불러오거나 엔딩을 보여 준다.
stage_clear_next:
        ; 8594 TST <clear_busy ; 지우기 명령을 기다린다
        ldx z:clear_busy
        ; 8596 BNE loc_85B4
        bne loc_85B4
        ; 8598 CLR <unread_109d
        stz z:unread_109d
        ; 859A INC <stage_palette ; 다음 팔레트 세트
        inc z:stage_palette
        ; 859C JSR color_anim_stop_all ; 색 순환을 멈춘다
        jsr color_anim_stop_all
        ; 859F JSR scroll_distance_reset ; 스크롤 위치 0
        jsr scroll_distance_reset
        ; 85A2 INC <stage
        inc z:stage
        ; 85A4 LDA ending_step ; 마지막 스테이지가 설정한다($EB5D)
        lda a:ending_step
        ; 85A7 BEQ loc_85AC ; 엔딩 없음
        beq loc_85AC
        ; 85A9 INC <sub_step ; sub_step 2 = 엔딩
        inc a:sub_step
        ; 85AB RTS
        rts
loc_85AC:
        ; 85AC LDA #$01 ; game_step 1 = 다음 스테이지 불러오기
        lda #$01
        ; 85AE STA <game_step
        sta a:game_step
        ; 85B0 CLR <sub_step
        stz a:sub_step
        ; 85B2 CLR <sub_step2
        stz a:sub_step2
loc_85B4:
        ; 85B4 RTS
        rts

; 스테이지 클리어, sub_step 2: 엔딩 진행, 단계는 $F344 에 있다. game_step 6으로 끝나며 컨티뉴는 없다.
stage_clear_ending:
        ; 85B5 JSR finale_run
        jsr finale_run
        ; 85B8 CLRA
        cla
        ; 85B9 STA IO_BANKSWITCH
        jsr setbank
        ; 85BC RTS
        rts

; 게임 단계 6: 물체로 그린 GAME OVER, 초읽기, 컨티뉴.
game_continue:
        ; 85BD CLRA
        cla
        ; 85BE STA IO_BANKSWITCH
        jsr setbank
        ; 85C1 LDA <sub_step
        lda a:sub_step
        ; 85C3 LSLA
        asl a
        ; 85C4 LDY #continue_table
        ldx #<(continue_table)
        stx z:rY
        ldx #>(continue_table)
        stx z:rY+1
        ; 85C8 JSR [A,Y]
        tax
        jsr JT_85C8
        ; 85CA JMP sprites_build ; 스프라이트 목록. 필요 없지만 해는 없다: mode_game 이 같은 프레임에 같은 목록을 한 번 더 만든다
        jmp sprites_build

; 컨티뉴 화면, sub_step 0.
continue_setup:
        ; 85D7 LDB #$00 ; 소리 0: 무음
        stz z:rB
        ; 85D9 JSR sound_request
        jsr far_s_sound_request
        ; 85DC LDB #$4A ; 사운드 4A
        ldx #$4A
        stx z:rB
        ; 85DE JSR sound_request
        jsr far_s_sound_request
        ; 85E1 CLR <stage_time
        stz a:stage_time
        ; 85E3 LDU #soldiers ; 1660 부터 기록 30 개 모두: 적을 비운다
        ldx #<(soldiers)
        stx z:rU
        ldx #>(soldiers)
        stx z:rU+1
        ; 85E6 LDA #$1E
        lda #$1E
        ; 85E8 JSR objs_clear
        jsr objs_clear
        ; 85EB BSR shots_clear ; 탄도 비운다
        jsr far_s_shots_clear
        ; 85ED JMP continue_init ; 물체로 그린 글자와 초읽기 숫자
        jmp continue_init
