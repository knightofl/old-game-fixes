; CODE2: 아케이드 코드 6328 - 664C 를 옮긴 것(원본: src/main/attract_mode.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- state_init: main_state 0. 화면 방향을 맞추고 단계 변수를 비운 뒤 대기 화면으로
state_init:
        ; 6328 LDA #$01
        lda #$01
        ; 632A LDB IO_DSW3 ; DSW3 비트 0 = 화면 뒤집기
        ldx a:io_dsw3
        stx z:rB
        ; 632D ANDB #$01 ; 비트 0만
        tax
        lda z:rB
        and #$01
        sta z:rB
        sax
        ; 632F BNE loc_6333 ; OFF(1)이면 1을 그대로 쓴다
        bne loc_6333
        ; 6331 EORA #$01 ; ON이면 반대로
        eor #$01
loc_6333:
        ; 6333 STA IO_FLIP ; 화면 방향 확정
        ; 6336 LDA #$FC
        lda #$FC
        ; 6338 STA IO_2300 ; $2300은 용도를 모르는 래치. 늘 $FC를 쓴다
        ; 633B CLR <game_state ; 모든 단계 번호를 처음으로
        stz a:game_state
        ; 633D CLR <sub_state
        stz a:sub_state
        ; 633F CLR <sub_state2
        stz a:sub_state2
        ; 6341 CLR <game_active ; 대기 화면은 게임이 아니다
        stz a:game_active
        ; 6343 INC <main_state ; main_state 1 = 대기 화면
        inc a:main_state
        ; 6345 RTS
        rts

; ---- state_attract: main_state 1. 대기 화면 한 단계를 실행한 뒤 START 버튼을 본다
state_attract:
        ; 6346 LDA <attract_state ; attract_state: 0 준비, 1 타이틀, 2 연출, 3 데모 게임, 4 순위표
        lda a:attract_state
        ; 6348 LSLA
        asl a
        ; 6349 LDX #attract_state_tbl ; 단계별 루틴 표
        ldx #<(attract_state_tbl)
        stx z:rX
        ldx #>(attract_state_tbl)
        stx z:rX+1
        ; 634C JSR [A,X] ; 현재 단계 실행
        tax
        jsr JT_634C
        ; 634E LDB <credits ; 크레딧도 없고 무료 플레이도 아니면
        ldx a:credits
        stx z:rB
        ; 6350 ORB <free_play
        lda z:rB
        ora a:free_play
        sta z:rB
        ; 6352 BEQ loc_6398 ; START를 받지 않는다
        beq loc_6398
        ; 6354 LDA <in_system ; START 버튼
        lda a:in_system
        ; 6356 BITA #$08 ; START1
        bit #$08
        ; 6358 BEQ loc_6369 ; 아니면 START2를 본다
        beq loc_6369
        ; 635A LDD #$0000 ; cur_player = 0, two_players = 0
        stz z:rB
        lda #$00
        ; 635D TST <free_play ; 무료면 크레딧을 줄이지 않는다
        ldx a:free_play
        ; 635F BNE start_game ; 바로 시작
        bne start_game
        ; 6361 TST <credits
        ldx a:credits
        ; 6363 BEQ loc_6398 ; 유료인데 크레딧이 없다
        beq loc_6398
        ; 6365 DEC <credits ; 1인용은 1크레딧
        dec a:credits
        ; 6367 BRA start_game
        bra start_game
loc_6369:
        ; 6369 BITA #$10 ; START2
        bit #$10
        ; 636B BEQ loc_6398
        beq loc_6398
        ; 636D TST <free_play ; 무료면 크레딧을 보지 않는다
        ldx a:free_play
        ; 636F BNE loc_637B
        bne loc_637B
        ; 6371 LDA <credits ; 2인용은 2크레딧이 필요
        lda a:credits
        ; 6373 CMPA #$02 ; 모자라면 무시
        cmp #$02
        ; 6375 BCS loc_6398 ; 크레딧 부족
        bcc loc_6398
        ; 6377 SUBA #$02 ; 2크레딧 사용
        sec
        sbc #$02
        ; 6379 STA <credits
        sta a:credits
loc_637B:
        ; 637B LDD #$0001 ; cur_player = 0, two_players = 1
        ldx #$01
        stx z:rB
        lda #$00
start_game:
        ; 637E STD <cur_player ; 두 변수를 한 번에 저장
        sta a:cur_player
        ldx z:rB
        stx a:cur_player+1
        ; 6380 LDA #$01
        lda #$01
        ; 6382 STA <game_active ; 이제부터 점수와 소리가 유효하다
        sta a:game_active
        ; 6384 LDD #$0501 ; 작업 5(점수 지우기), 인자 1 = 현재 플레이어
        ldx #$01
        stx z:rB
        lda #$05
        ; 6387 JSR post_task ; 현재 플레이어 점수
        jsr post_task
        ; 638A INCB  ; 인자 2 = 다른 플레이어
        inc z:rB
        ; 638B JSR post_task ; 다른 플레이어 점수
        jsr post_task
        ; 638E CLR <attract_state ; 대기 화면 단계를 초기화
        stz a:attract_state
        ; 6390 CLR <game_state ; 0 = 새 게임 준비부터
        stz a:game_state
        ; 6392 CLR <sub_state
        stz a:sub_state
        ; 6394 CLR <sub_state2
        stz a:sub_state2
        ; 6396 INC <main_state ; main_state 2 = 게임
        inc a:main_state
loc_6398:
        ; 6398 LDA <credits ; 다음 프레임에 코인 투입을 알아채기 위해
        lda a:credits
        ; 639A STA <credits_old ; 이전 크레딧으로 보관
        sta a:credits_old
        ; 639C RTS
        rts

; ---- attract_init: attract_state 0. 다음 단계의 타이틀을 준비한다
attract_init:
        ; 639D LDA #$01
        lda #$01
        ; 639F STA <visits_room0 ; 데모 게임의 방 0을 첫 방문(물건 있음)으로 만든다
        sta a:visits_room0
        ; 63A1 LDA #$07 ; 로고용 팔레트
        lda #$07
        ; 63A3 STA IO_PALBANK ; 로고에 쓰는 팔레트 뱅크 7
        jsr set_palbank
        ; 63A6 INC <attract_state ; 타이틀로
        inc a:attract_state
        ; 63A8 RTS
        rts

; ---- title_clear: 타이틀 0단계. 화면 지우기를 요청한다
title_clear:
        ; 63D1 TST <task_busy ; 앞선 화면 지우기가 끝나기를 기다린다
        ldx a:task_busy
        ; 63D3 BNE loc_63F7 ; 아직 지우는 중
        bne loc_63F7
        ; 63D5 LDA #$01 ; 화면 방향을 다시 맞춘다 (2P 차례에 뒤집혔을 수 있다)
        lda #$01
        ; 63D7 LDB IO_DSW3
        ldx a:io_dsw3
        stx z:rB
        ; 63DA ANDB #$01
        tax
        lda z:rB
        and #$01
        sta z:rB
        sax
        ; 63DC BNE loc_63E0 ; DIP가 OFF면 그대로
        bne loc_63E0
        ; 63DE EORA #$01
        eor #$01
loc_63E0:
        ; 63E0 STA IO_FLIP ; 화면 방향 확정
        ; 63E3 LDB #$FC ; $2300에 늘 쓰는 값
        ldx #$FC
        stx z:rB
        ; 63E5 STB IO_2300
        ; 63E8 JSR clear_objects ; 객체를 모두 비운다
        jsr clear_objects
        ; 63EB LDA #$01
        lda #$01
        ; 63ED STA <task_busy ; 작업이 끝나면 0이 된다
        sta a:task_busy
        ; 63EF LDD #$00C0 ; 작업 0(화면 지우기), 색 $C0
        ldx #$C0
        stx z:rB
        lda #$00
        ; 63F2 JSR post_task
        jsr post_task
        ; 63F5 INC <game_state ; 다음 단계로
        inc a:game_state
loc_63F7:
        ; 63F7 RTS
        rts

; ---- title_draw: 타이틀 1단계. 로고와 글자를 그린다
title_draw:
        ; 63F8 TST <task_busy ; 화면을 다 지울 때까지 기다린다
        ldx a:task_busy
        ; 63FA BNE loc_6414 ; 아직 지우는 중
        bne loc_6414
        ; 63FC BSR clear_top_line ; 윗줄(점수 자리)을 비운다
        jsr clear_top_line
        ; 63FE LDA #$07 ; 로고용 팔레트
        lda #$07
        ; 6400 STA IO_PALBANK
        jsr set_palbank
        ; 6403 JSR place_logo ; 로고 배치
        jsr place_logo
        ; 6406 LDX #title_tasks ; 보너스 안내, 로고 글자, 제작사, 크레딧
        ldx #<(title_tasks)
        stx z:rX
        ldx #>(title_tasks)
        stx z:rX+1
        ; 6409 JSR post_task_list ; 목록 전체를 요청
        jsr post_task_list
        ; 640C LDA <credits ; 이미 시작할 수 있으면
        lda a:credits
        ; 640E ORA <free_play ; 무료 플레이도 시작할 수 있다
        ora a:free_play
        ; 6410 BNE loc_6415 ; START 안내로 바로 간다
        bne loc_6415
        ; 6412 INC <game_state ; 아니면 코인 안내로
        inc a:game_state
loc_6414:
        ; 6414 RTS
        rts
loc_6415:
        ; 6415 LDA #$04 ; 4 = START 안내 단계
        lda #$04
        ; 6417 STA <game_state
        sta a:game_state
        ; 6419 RTS
        rts

; ---- clear_top_line: 화면 맨 윗줄(1P 표시가 있는 줄) 28칸을 빈칸으로
clear_top_line:
        ; 641A LDU #vram_label_1p ; 윗줄의 첫 칸
        ldx #<(vram_label_1p)
        stx z:rU
        ldx #>(vram_label_1p)
        stx z:rU+1
        ; 641D LDD #$1C10 ; A = 28칸, B = 빈칸 타일
        ldx #$10
        stx z:rB
        lda #$1C
loc_6420:
        ; 6420 STB ,U
        jsr vstB_U0
        ; 6422 LEAU <$20,U ; 한 칸 옆은 $20 뒤
        tay
        clc
        lda z:rU
        adc #32
        sta z:rU
        bcc L45_
        inc z:rU+1
L45_:
        tya
        ; 6425 DECA
        dec a
        ; 6426 BNE loc_6420
        bne loc_6420
        ; 6428 RTS
        rts

; ---- title_ask_coin: 타이틀 2단계. "PLEASE DEPOSIT COIN"
title_ask_coin:
        ; 6429 LDD #$0106 ; 작업 1, 메시지 6
        ldx #$06
        stx z:rB
        lda #$01
        ; 642C JSR post_task
        jsr post_task
        ; 642F LDA #$80 ; 128프레임 보여준다
        lda #$80
        ; 6431 STA <wait_timer
        sta a:wait_timer
        ; 6433 INC <game_state
        inc a:game_state
        ; 6435 RTS
        rts

; ---- title_wait: 타이틀 3단계. 시간이 지나면 다음 대기 화면으로
title_wait:
        ; 6436 DEC <wait_timer ; 약 2초
        dec a:wait_timer
        ; 6438 BNE loc_643E ; 아직 기다리는 중
        bne loc_643E
        ; 643A INC <attract_state ; attract_state 2 = 연출 장면
        inc a:attract_state
        ; 643C CLR <game_state
        stz a:game_state
loc_643E:
        ; 643E LDA <wait_timer ; 아래 비교는 결과가 없다. 분기 대상이 바로 다음 명령이라 지운 기능의 흔적으로 보인다
        lda a:wait_timer
        ; 6440 CMPA #$38
        cmp #$38
        ; 6442 BCS loc_6444 ; 어느 쪽이든 RTS
        bcc loc_6444
loc_6444:
        ; 6444 RTS
        rts

; ---- title_push_start: 타이틀 4단계. "PRESS START"와 가능한 인원을 깜박인다
title_push_start:
        ; 6445 DEC <wait_timer ; 시간이 다 되면 다음 대기 화면
        dec a:wait_timer
        ; 6447 BEQ title_done ; 다음 화면으로
        beq title_done
        ; 6449 BSR check_konami_text ; 복제 방지 검사
        jsr check_konami_text
        ; 644B LDD #$02C4 ; 작업 2: 글자색 $C4
        ldx #$C4
        stx z:rB
        lda #$02
        ; 644E JSR post_task
        jsr post_task
        ; 6451 LDD #$0103 ; 작업 1: "PRESS START"
        ldx #$03
        stx z:rB
        lda #$01
        ; 6454 JSR post_task
        jsr post_task
        ; 6457 LDA <blink_timer ; 64프레임 주기
        lda a:blink_timer
        ; 6459 INC <blink_timer ; 깜박임 박자
        inc a:blink_timer
        ; 645B ANDA #$3F ; 64로 나눈 나머지
        and #$3F
        ; 645D BEQ loc_646A ; 주기의 처음에 인원 안내를 쓴다
        beq loc_646A
        ; 645F CMPA #$28 ; 40프레임째에
        cmp #$28
        ; 6461 BNE loc_6469 ; 그 밖의 프레임에는 할 일 없음
        bne loc_6469
        ; 6463 LDD #$0185 ; 메시지 5를 지운다 (비트 7 = 지우기)
        ldx #$85
        stx z:rB
        lda #$01
        ; 6466 JSR post_task
        jsr post_task
loc_6469:
        ; 6469 RTS
        rts
loc_646A:
        ; 646A LDA <credits ; 1크레딧 유료면 1인용만
        lda a:credits
        ; 646C DECA
        dec a
        ; 646D ORA <free_play
        ora a:free_play
        ; 646F BNE loc_6478 ; 2크레딧 이상이거나 무료
        bne loc_6478
        ; 6471 LDD #$0104 ; "ONE PLAYER ONLY"
        ldx #$04
        stx z:rB
        lda #$01
        ; 6474 JSR post_task
        jsr post_task
        ; 6477 RTS
        rts
loc_6478:
        ; 6478 LDD #$0105 ; "ONE OR TWO PLAYERS"
        ldx #$05
        stx z:rB
        lda #$01
        ; 647B JSR post_task
        jsr post_task
        ; 647E LBSR check_konami_nam ; 다른 복제 방지 검사(화면의 문자 합, $6E6C)도 여기서 실행된다
        jsr far_s_check_konami_nam
        ; 6481 RTS
        rts
title_done:
        ; 6482 JSR clear_sprite_buf ; 로고 스프라이트를 지운다
        jsr clear_sprite_buf
        ; 6485 INC <attract_state ; 다음 대기 화면으로
        inc a:attract_state
        ; 6487 CLR <game_state
        stz a:game_state
        ; 6489 CLR <wait_timer ; 대기 시간과 깜박임도 처음으로
        stz a:wait_timer
        ; 648B CLR <blink_timer
        stz a:blink_timer
        ; 648D RTS
        rts

; ---- check_konami_text: 복제 방지. 화면에 쓰인 "KONAMI"의 K와 O를 더해 본다
; 타일 $1B + $1F = $3A가 아니면 bad_copy_crash로 간다.
check_konami_text:
        ; 648E LDA vram_konami_k ; 'K' 자리
        lda a:vram_konami_k
        ; 6491 ADDA vram_konami_o ; 'O' 자리
        clc
        adc a:vram_konami_o
        ; 6494 CMPA #$3A ; 정상 값
        cmp #$3A
        ; 6496 BEQ loc_649B ; 정상
        beq loc_649B
        ; 6498 LBSR bad_copy_crash ; 글자가 바뀌었으면 폭주시킨다
        jsr bad_copy_crash
loc_649B:
        ; 649B RTS
        rts

; ---- show_new_credit: 크레딧 수가 바뀌었으면 다시 표시하고 대기 시간을 늘린다
show_new_credit:
        ; 649C LDA <credits
        lda a:credits
        ; 649E CMPA <credits_old ; 직전 프레임과 같으면 할 일 없음
        cmp a:credits_old
        ; 64A0 BEQ loc_64B2 ; 바뀌지 않았다
        beq loc_64B2
        ; 64A2 LDA #$F0 ; 240프레임
        lda #$F0
        ; 64A4 STA <wait_timer ; 안내를 다시 충분히 보여준다
        sta a:wait_timer
        ; 64A6 LDD #$03C0 ; 작업 3: 숫자색 $C0
        ldx #$C0
        stx z:rB
        lda #$03
        ; 64A9 JSR post_task
        jsr post_task
        ; 64AC LDD #$0AC0 ; 작업 $0A: 크레딧 표시
        ldx #$C0
        stx z:rB
        lda #$0A
        ; 64AF JMP post_task
        jmp post_task
loc_64B2:
        ; 64B2 RTS
        rts

; ---- demo_clear: 데모 0단계. 상태를 비우고 화면 지우기를 요청한다
demo_clear:
        ; 64D6 TST <task_busy
        ldx a:task_busy
        ; 64D8 BNE loc_64EE ; 아직 지우는 중
        bne loc_64EE
        ; 64DA INC <game_state
        inc a:game_state
        ; 64DC CLR <retry_flag ; 방을 처음 시작하는 것으로
        stz a:retry_flag
        ; 64DE JSR clear_objects ; 이전 화면의 객체를 치운다
        jsr clear_objects
        ; 64E1 CLR <stage_ready ; 방 시작 연출부터
        stz a:stage_ready
        ; 64E3 CLR obj0_state ; 주인공의 동작 상태
        stz a:obj0_state
        ; 64E6 INC <task_busy
        inc a:task_busy
        ; 64E8 LDD #$00C0 ; 작업 0: 화면 지우기
        ldx #$C0
        stx z:rB
        lda #$00
        ; 64EB JMP post_task
        jmp post_task
loc_64EE:
        ; 64EE RTS
        rts

; ---- demo_setup: 데모 1단계. 입력 데이터, 화면 방향, 잔기를 준비한다
demo_setup:
        ; 64EF TST <task_busy ; 화면을 다 지울 때까지
        ldx a:task_busy
        ; 64F1 BNE loc_652A ; 아직 지우는 중
        bne loc_652A
        ; 64F3 LDA #$07 ; 팔레트 뱅크 7
        lda #$07
        ; 64F5 STA IO_PALBANK
        jsr set_palbank
        ; 64F8 LDX #demo_input ; 저장된 입력의 처음
        ldx #<(demo_input)
        stx z:rX
        ldx #>(demo_input)
        stx z:rX+1
        ; 64FB STX <demo_ptr ; read_player_input이 여기서부터 읽는다
        ldx z:rX
        stx a:demo_ptr+1
        ldx z:rX+1
        stx a:demo_ptr
        ; 64FD LDA #$01 ; 화면 방향 맞추기
        lda #$01
        ; 64FF LDB IO_DSW3
        ldx a:io_dsw3
        stx z:rB
        ; 6502 ANDB #$01
        tax
        lda z:rB
        and #$01
        sta z:rB
        sax
        ; 6504 BNE loc_6508 ; DIP가 OFF면 그대로
        bne loc_6508
        ; 6506 EORA #$01
        eor #$01
loc_6508:
        ; 6508 STA IO_FLIP ; 화면 방향 확정
        ; 650B CLRB  ; 1인용, 1P 차례
        stz z:rB
        ; 650C STB <two_players
        ldx z:rB
        stx a:two_players
        ; 650E STB <cur_player
        ldx z:rB
        stx a:cur_player
        ; 6510 LDA #$01 ; 첫 프레임에 바로 첫 항목을 읽게 한다
        lda #$01
        ; 6512 STA <demo_timer
        sta a:demo_timer
        ; 6514 JSR clear_sprite_buf
        jsr clear_sprite_buf
        ; 6517 LDA #$03 ; 데모의 잔기 3
        lda #$03
        ; 6519 STA <player_state
        sta a:player_state
        ; 651B LDD #$0B00 ; 작업 $0B: 남은 잔기 표시
        stz z:rB
        lda #$0B
        ; 651E JSR post_task
        jsr post_task
        ; 6521 LDD #$0101 ; A = B = 1
        ldx #$01
        stx z:rB
        lda #$01
        ; 6524 STA <sub_state ; START 표시 단계(0)를 건너뛴다
        sta a:sub_state
        ; 6526 STB <wait_timer ; 다음 프레임에 바로 진행
        ldx z:rB
        stx a:wait_timer
        ; 6528 INC <game_state ; 방 불러오기로
        inc a:game_state
loc_652A:
        ; 652A RTS
        rts

; ---- demo_end: 데모 7단계. 주인공이 잡히면 데모를 끝내고 순위표로
demo_end:
        ; 652B JSR clear_sprite_buf ; 게임 화면의 스프라이트를 치운다
        jsr clear_sprite_buf
        ; 652E CLR <player_caught ; 잡힘 표시 해제
        stz a:player_caught
        ; 6530 INC <attract_state ; attract_state 4 = 순위표
        inc a:attract_state
        ; 6532 CLR <game_state ; 단계 번호 초기화
        stz a:game_state
        ; 6534 CLR <sub_state
        stz a:sub_state
        ; 6536 CLR <sub_state2
        stz a:sub_state2
        ; 6538 RTS
        rts

; ---- ranking_clear: 순위표 0단계. 화면 지우기 요청
ranking_clear:
        ; 6550 TST <task_busy ; 앞선 작업이 끝나기를 기다린다
        ldx a:task_busy
        ; 6552 BNE loc_6560 ; 아직 지우는 중
        bne loc_6560
        ; 6554 LDA #$01 ; 작업이 끝날 때까지 다음 단계는 멈춘다
        lda #$01
        ; 6556 STA <task_busy
        sta a:task_busy
        ; 6558 LDD #$00C0 ; 작업 0: 화면 지우기
        ldx #$C0
        stx z:rB
        lda #$00
        ; 655B JSR post_task
        jsr post_task
        ; 655E INC <game_state
        inc a:game_state
loc_6560:
        ; 6560 RTS
        rts

; ---- ranking_draw: 순위표 1단계. 로고, 제작사, 순위표, 크레딧을 그린다
ranking_draw:
        ; 6561 TST <task_busy ; 화면을 다 지울 때까지
        ldx a:task_busy
        ; 6563 BNE loc_657B ; 아직 지우는 중
        bne loc_657B
        ; 6565 JSR clear_top_line ; 윗줄은 비워 둔다
        jsr clear_top_line
        ; 6568 LDA #$07 ; 로고용 팔레트
        lda #$07
        ; 656A STA IO_PALBANK
        jsr set_palbank
        ; 656D BSR place_logo ; 로고 배치
        jsr place_logo
        ; 656F LDX #ranking_tasks ; 이 화면에 쓸 작업 목록
        ldx #<(ranking_tasks)
        stx z:rX
        ldx #>(ranking_tasks)
        stx z:rX+1
        ; 6572 JSR post_task_list ; 글자와 순위표를 요청
        jsr post_task_list
        ; 6575 LDA #$C0 ; 192프레임 보여준다
        lda #$C0
        ; 6577 STA <wait_timer
        sta a:wait_timer
        ; 6579 INC <game_state
        inc a:game_state
loc_657B:
        ; 657B RTS
        rts

; ---- place_logo: 스프라이트와 타일로 된 로고를 배치한다 (타이틀, 순위표, 이름 입력에서 사용)
; 타이틀 화면에 나오므로 로고로 추정한다. 그래픽은 확인하지 않았다.
place_logo:
        ; 657C BSR place_logo_sprites ; 스프라이트 부분
        jsr place_logo_sprites
        ; 657E BRA loc_65AE ; 이어서 마지막 한 개와 배경 타일
        jmp loc_65AE

; ---- place_logo_sprites: 16픽셀 폭 두 개짜리 12개와 한 개짜리 9개를 놓는다
place_logo_sprites:
        ; 6580 LDX #obj0_on ; obj0부터 12개를 빌려 쓴다
        ldx #<(obj0_on)
        stx z:rX
        ldx #>(obj0_on)
        stx z:rX+1
        ; 6583 LDU #logo_sprites ; 로고 스프라이트 표
        ldx #<(logo_sprites)
        stx z:rU
        ldx #>(logo_sprites)
        stx z:rU+1
        ; 6586 LDA #$0C ; 두 개짜리 12개
        lda #$0C
        ; 6588 STA <tmp_50
        sta a:tmp_50
loc_658A:
        ; 658A BSR place_logo_pair
        jsr place_logo_pair
        ; 658C LEAX <$38,X ; 다음 객체
        tay
        clc
        lda z:rX
        adc #56
        sta z:rX
        bcc L46_
        inc z:rX+1
L46_:
        tya
        ; 658F DEC <tmp_50
        dec a:tmp_50
        ; 6591 BNE loc_658A
        bne loc_658A
        ; 6593 LDA #$09 ; 한 개짜리 9개는 작은 객체에
        lda #$09
        ; 6595 STA <tmp_50
        sta a:tmp_50
        ; 6597 LDX #sub0_on ; 작은 객체의 처음
        ldx #<(sub0_on)
        stx z:rX
        ldx #>(sub0_on)
        stx z:rX+1
loc_659A:
        ; 659A LDD ,U++ ; X, Y
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L47_
        inc z:rU+1
L47_:
        inc z:rU
        bne L48_
        inc z:rU+1
L48_:
        ; 659C STA ,X ; X좌표를 사용 중 표시로도 쓴다 (0이 아니면 됨)
        sta (rX)
        ; 659E STA <<4,X
        ldy #4
        sta (rX),y
        ; 65A0 STB <<6,X
        lda z:rB
        ldy #6
        sta (rX),y
        ; 65A2 LDD ,U++ ; 타일, 속성
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L49_
        inc z:rU+1
L49_:
        inc z:rU
        bne L50_
        inc z:rU+1
L50_:
        ; 65A4 STD <<8,X ; +8 타일, +9 속성
        ldy #8
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; 65A6 LEAX <$20,X ; 다음 작은 객체
        tay
        clc
        lda z:rX
        adc #32
        sta z:rX
        bcc L51_
        inc z:rX+1
L51_:
        tya
        ; 65A9 DEC <tmp_50
        dec a:tmp_50
        ; 65AB BNE loc_659A ; 9개 모두
        bne loc_659A
        ; 65AD RTS
        rts
loc_65AE:
        ; 65AE LDX #obj13_on ; 마지막 한 개는 obj13에
        ldx #<(obj13_on)
        stx z:rX
        ldx #>(obj13_on)
        stx z:rX+1
        ; 65B1 LDU #logo_last_sprite ; 마지막 항목
        ldx #<(logo_last_sprite)
        stx z:rU
        ldx #>(logo_last_sprite)
        stx z:rU+1
        ; 65B4 LDD ,U++ ; X, Y
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L52_
        inc z:rU+1
L52_:
        inc z:rU
        bne L53_
        inc z:rU+1
L53_:
        ; 65B6 STA ,X
        sta (rX)
        ; 65B8 STA <<4,X
        ldy #4
        sta (rX),y
        ; 65BA STB <<6,X
        lda z:rB
        ldy #6
        sta (rX),y
        ; 65BC LDD ,U++ ; 타일, 속성
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L54_
        inc z:rU+1
L54_:
        inc z:rU
        bne L55_
        inc z:rU+1
L55_:
        ; 65BE STD <<8,X
        ldy #8
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; 65C0 BRA draw_logo_tiles ; 이어서 배경 타일
        bra draw_logo_tiles

; ---- place_logo_pair: 표에서 4바이트를 읽어 나란한 스프라이트 두 개를 놓는다. X = 객체, U = 표
place_logo_pair:
        ; 65C2 LDD ,U++ ; X, Y
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L56_
        inc z:rU+1
L56_:
        inc z:rU
        bne L57_
        inc z:rU+1
L57_:
        ; 65C4 STA ,X ; 두 스프라이트 모두 사용 중으로
        sta (rX)
        ; 65C6 STA <$28,X ; +$28: 둘째 스프라이트 사용 중
        ldy #40
        sta (rX),y
        ; 65C9 STA <<4,X
        ldy #4
        sta (rX),y
        ; 65CB ADDA #$10 ; 둘째는 X로 16픽셀 옆
        clc
        adc #$10
        ; 65CD STA <$2C,X ; +$2C: 둘째 X
        ldy #44
        sta (rX),y
        ; 65D0 STB <<6,X ; Y는 같다
        lda z:rB
        ldy #6
        sta (rX),y
        ; 65D2 STB <$2E,X
        lda z:rB
        ldy #46
        sta (rX),y
        ; 65D5 LDD ,U++ ; 두 타일 번호
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L58_
        inc z:rU+1
L58_:
        inc z:rU
        bne L59_
        inc z:rU+1
L59_:
        ; 65D7 STA <<8,X ; +8: 첫째 타일
        ldy #8
        sta (rX),y
        ; 65D9 STB <$30,X ; +$30: 둘째 타일
        lda z:rB
        ldy #48
        sta (rX),y
        ; 65DC LDA #$70 ; 색 0, 뒤집기 없음(비트 4 = 1), 타일 비트 7 = 1
        lda #$70
        ; 65DE STA <<9,X
        ldy #9
        sta (rX),y
        ; 65E0 STA <$31,X
        ldy #49
        sta (rX),y
        ; 65E3 RTS
        rts

; ---- draw_logo_tiles: 로고 주변의 배경 타일을 직접 그린다
draw_logo_tiles:
        ; 65E4 LDX #vram_logo_mid
        ldx #<(vram_logo_mid)
        stx z:rX
        ldx #>(vram_logo_mid)
        stx z:rX+1
        ; 65E7 LDY #logo_mid_tiles ; 2 x 5 타일
        ldx #<(logo_mid_tiles)
        stx z:rY
        ldx #>(logo_mid_tiles)
        stx z:rY+1
        ; 65EB LDA #$05 ; 다섯 줄
        lda #$05
loc_65ED:
        ; 65ED LDU ,Y++ ; 한 번에 두 칸
        tax
        lda (rY)
        sta z:rU+1
        ldy #1
        lda (rY),y
        sta z:rU
        sax
        inc z:rY
        bne L60_
        inc z:rY+1
L60_:
        inc z:rY
        bne L61_
        inc z:rY+1
L61_:
        ; 65EF STU ,X
        jsr vstU_X0
        ; 65F1 LEAX <$20,X ; 다음 줄
        tay
        clc
        lda z:rX
        adc #32
        sta z:rX
        bcc L62_
        inc z:rX+1
L62_:
        tya
        ; 65F4 DECA
        dec a
        ; 65F5 BNE loc_65ED
        bne loc_65ED
        ; 65F7 LDX #vram_logo_l ; 한쪽 장식 3 x 5
        ldx #<(vram_logo_l)
        stx z:rX
        ldx #>(vram_logo_l)
        stx z:rX+1
        ; 65FA LDU #logo_l_tiles ; 타일 15개
        ldx #<(logo_l_tiles)
        stx z:rU
        ldx #>(logo_l_tiles)
        stx z:rU+1
        ; 65FD BSR copy_block_3x5
        jsr copy_block_3x5
        ; 65FF LDX #cram_logo_l ; 같은 자리의 색과 뒤집기
        ldx #<(cram_logo_l)
        stx z:rX
        ldx #>(cram_logo_l)
        stx z:rX+1
        ; 6602 LDU #logo_l_colors ; 색 15개
        ldx #<(logo_l_colors)
        stx z:rU
        ldx #>(logo_l_colors)
        stx z:rU+1
        ; 6605 BSR copy_block_3x5
        jsr copy_block_3x5
        ; 6607 LDX #vram_logo_r ; 다른 쪽 장식 3 x 5
        ldx #<(vram_logo_r)
        stx z:rX
        ldx #>(vram_logo_r)
        stx z:rX+1
        ; 660A LDU #logo_r_tiles ; 타일 15개
        ldx #<(logo_r_tiles)
        stx z:rU
        ldx #>(logo_r_tiles)
        stx z:rU+1
        ; 660D BSR copy_block_3x5
        jsr copy_block_3x5
        ; 660F LDX #cram_logo_r ; 색은 아래 루틴으로 이어서 복사
        ldx #<(cram_logo_r)
        stx z:rX
        ldx #>(cram_logo_r)
        stx z:rX+1
        ; 6612 LDU #logo_r_colors ; 색 15개
        ldx #<(logo_r_colors)
        stx z:rU
        ldx #>(logo_r_colors)
        stx z:rU+1

; ---- copy_block_3x5: U의 15바이트를 화면의 3 x 5 칸에 복사한다. X = 화면 주소
copy_block_3x5:
        ; 6615 LDA #$05 ; 다섯 줄
        lda #$05
        ; 6617 STA <tmp_50
        sta a:tmp_50
loc_6619:
        ; 6619 LDB #$03 ; 한 줄에 세 칸
        ldx #$03
        stx z:rB
loc_661B:
        ; 661B LDA ,U+
        lda (rU)
        inc z:rU
        bne L63_
        inc z:rU+1
L63_:
        ; 661D STA ,X+
        jsr vstA_X0
        inc z:rX
        bne L64_
        inc z:rX+1
L64_:
        ; 661F DECB
        dec z:rB
        ; 6620 BNE loc_661B ; 세 칸
        bne loc_661B
        ; 6622 LEAX <$1D,X ; 다음 줄의 처음 ($20 - 3)
        tay
        clc
        lda z:rX
        adc #29
        sta z:rX
        bcc L65_
        inc z:rX+1
L65_:
        tya
        ; 6625 DEC <tmp_50
        dec a:tmp_50
        ; 6627 BNE loc_6619 ; 다섯 줄
        bne loc_6619
        ; 6629 RTS
        rts

; ---- ranking_wait: 순위표 2단계. 시간이 지나면 대기 화면을 처음부터 되풀이한다
ranking_wait:
        ; 662A DEC <wait_timer ; 192프레임
        dec a:wait_timer
        ; 662C BNE loc_6637
        bne loc_6637
        ; 662E JSR clear_objects ; 로고를 치운다
        jsr clear_objects
        ; 6631 CLR <game_state
        stz a:game_state
        ; 6633 CLR <sub_state
        stz a:sub_state
        ; 6635 CLR <attract_state ; attract_state 0으로
        stz a:attract_state
loc_6637:
        ; 6637 RTS
        rts

; ---- attract_title: attract_state 1. 타이틀 로고. 크레딧이 있으면 START 안내로 넘어간다
attract_title:
        ; 63A9 LBSR show_new_credit ; 크레딧 수가 바뀌면 다시 표시
        jsr show_new_credit
        ; 63AC LDA <credits ; 크레딧이 정확히 1이고 유료일 때만 0이 된다
        lda a:credits
        ; 63AE DECA
        dec a
        ; 63AF ORA <free_play ; 무료 플레이도 제외
        ora a:free_play
        ; 63B1 BNE loc_63C5 ; 그 밖에는 하던 단계를 계속
        bne loc_63C5
        ; 63B3 LDA <credits_old ; 크레딧이 막 늘어난 순간인지
        lda a:credits_old
        ; 63B5 CMPA <credits ; 직전 프레임보다 많은가
        cmp a:credits
        ; 63B7 LBCC loc_63C5 ; 늘지 않았으면 계속
        bcs loc_63C5
        ; 63BB CLR <wait_timer ; 0에서 줄이므로 256프레임 대기가 된다
        stz a:wait_timer
        ; 63BD LDA <game_state
        lda a:game_state
        ; 63BF CMPA #$04 ; 이미 START 안내 중이면 그대로
        cmp #$04
        ; 63C1 LBNE restart_title ; 아니면 타이틀을 처음부터 다시 그린다
        bne restart_title
loc_63C5:
        ; 63C5 LDA <game_state ; 타이틀의 세부 단계
        lda a:game_state
        ; 63C7 LSLA
        asl a
        ; 63C8 LDY #title_tbl ; 5단계 표
        ldx #<(title_tbl)
        stx z:rY
        ldx #>(title_tbl)
        stx z:rY+1
        ; 63CC JSR [A,Y] ; 세부 단계 실행
        tax
        jsr JT_63CC
        ; 63CE JMP render_objects ; 스프라이트 갱신
        bra render_objects

; ---- restart_title: 코인이 들어오면 어떤 대기 화면에서든 타이틀로 돌아간다
restart_title:
        ; 64B3 JSR clear_sprite_buf ; 보이던 스프라이트를 치운다
        jsr clear_sprite_buf
        ; 64B6 CLR <blink_timer
        stz a:blink_timer
        ; 64B8 CLR <game_state ; 단계 번호를 모두 처음으로
        stz a:game_state
        ; 64BA CLR <sub_state
        stz a:sub_state
        ; 64BC CLR <sub_state2
        stz a:sub_state2
        ; 64BE LDA #$01 ; attract_state 1 = 타이틀
        lda #$01
        ; 64C0 STA <attract_state ; 다음 프레임부터 타이틀
        sta a:attract_state
        ; 64C2 LDA #$FF ; 255프레임
        lda #$FF
        ; 64C4 STA <wait_timer
        sta a:wait_timer
        ; 64C6 RTS
        rts

; ---- attract_demo: attract_state 3. 저장된 입력으로 게임을 보여준다
; 2-6단계는 실제 게임과 같은 루틴이다. game_active = 0이므로 read_player_input이 demo_input을 읽는다.
attract_demo:
        ; 64C7 LDA <credits_old ; 코인이 들어왔는가
        lda a:credits_old
        ; 64C9 CMPA <credits
        cmp a:credits
        ; 64CB BCS restart_title ; 들어왔으면 타이틀로
        bcc restart_title
        ; 64CD LDA <game_state ; 데모의 세부 단계
        lda a:game_state
        ; 64CF LSLA
        asl a
        ; 64D0 LDY #demo_tbl ; 데모 단계 표
        ldx #<(demo_tbl)
        stx z:rY
        ldx #>(demo_tbl)
        stx z:rY+1
        ; 64D4 JMP [A,Y] ; 처리 루틴에서 바로 IRQ로 돌아간다
        tax
        jmp (T_64D4,x)

; ---- attract_ranking: attract_state 4. 로고와 순위표
attract_ranking:
        ; 6539 LDA <credits_old ; 코인이 들어오면
        lda a:credits_old
        ; 653B CMPA <credits
        cmp a:credits
        ; 653D LBCS restart_title ; 타이틀로
        bcc restart_title
        ; 6541 LDA <game_state ; 0 지우기, 1 그리기, 2 대기
        lda a:game_state
        ; 6543 LDY #ranking_tbl ; 순위표 단계 표
        ldx #<(ranking_tbl)
        stx z:rY
        ldx #>(ranking_tbl)
        stx z:rY+1
        ; 6547 LSLA
        asl a
        ; 6548 JSR [A,Y]
        tax
        jsr JT_6548

; ---- render_objects: 객체를 정렬해 스프라이트 버퍼에 쓴다 (타이틀과 순위표에서 공용)
render_objects:
        ; 654A JSR calc_draw_flip ; 화면 방향에 맞춘 뒤집기 값을 정한다
        jsr far_s_calc_draw_flip
        ; 654D JMP build_sprites ; 객체 -> sprite_buf
        jmp far_s_build_sprites

; ---- attract_story: attract_state 2. 연출 장면 (11단계, 처리 루틴은 $6D0C 이후)
attract_story:
        ; 6638 LDA <credits_old ; 코인이 들어오면
        lda a:credits_old
        ; 663A CMPA <credits
        cmp a:credits
        ; 663C LBCS restart_title ; 타이틀로
        bcc restart_title
        ; 6640 LDA <game_state ; 연출의 세부 단계
        lda a:game_state
        ; 6642 LDY #story_tbl ; 연출 단계 표
        ldx #<(story_tbl)
        stx z:rY
        ldx #>(story_tbl)
        stx z:rY+1
        ; 6646 LSLA
        asl a
        ; 6647 JSR [A,Y]
        tax
        jsr JT_6647
        ; 6649 JSR calc_draw_flip ; 화면 방향에 맞춘 뒤집기 값
        jsr far_s_calc_draw_flip
        ; 664C JMP build_sprites ; 객체 -> sprite_buf
        jmp far_s_build_sprites
