; CODE2: 아케이드 코드 6657 - 6A71 를 옮긴 것(원본: src/main/game_flow.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- bad_copy_crash: 복제 방지에 걸렸을 때. 일부러 폭주시킨다
; A, X에 남은 값을 작업 목록으로 넘긴 뒤 $0400(코드가 없는 주소)으로 뛴다.
bad_copy_crash:
        ; 6657 BSR post_task_list ; X가 목록이 아니므로 엉뚱한 작업이 큐를 채운다
        rts

; ---- new_game_init: 두 플레이어의 상태를 모두 초기값으로 만든다
new_game_init:
        ; 66B7 JSR clear_objects ; 객체 비우기
        jsr clear_objects
        ; 66BA JSR clear_sprite_buf ; 스프라이트 치우기
        jsr clear_sprite_buf
        ; 66BD JSR clear_player_states ; 점수를 뺀 두 상태 블록을 0으로
        jsr clear_player_states
        ; 66C0 LDA #$02 ; 2바이트 x 2 = 점수 4바이트
        lda #$02
        ; 66C2 LDX #score ; 점수는 여기서 따로 지운다
        ldx #<(score)
        stx z:rX
        ldx #>(score)
        stx z:rX+1
        ; 66C5 LDY #other_score ; 다른 플레이어의 점수
        ldx #<(other_score)
        stx z:rY
        ldx #>(other_score)
        stx z:rY+1
        ; 66C9 JSR clear_words_xy ; 두 플레이어 점수를 함께 지운다
        jsr clear_words_xy
        ; 66CC LDA <difficulty ; DIP 스위치 난이도
        lda a:difficulty
        ; 66CE TFR A,B
        sta z:rB
        ; 66D0 STD <round_level ; round_level과 chase_level을 같은 값으로
        sta a:round_level
        ldx z:rB
        stx a:round_level+1
        ; 66D2 STD other_level ; 다른 플레이어도 같게
        sta a:other_level
        ldx z:rB
        stx a:other_level+1
        ; 66D5 LDA <lives_setting ; DIP 스위치 잔기
        lda a:lives_setting
        ; 66D7 STA <player_state
        sta a:player_state
        ; 66D9 STA other_player ; 다른 플레이어의 잔기
        sta a:other_player
        ; 66DC LDU #$0000 ; 지울 값
        stz z:rU
        stz z:rU+1
        ; 66DF STU <visits_room0 ; 방 방문 횟수 4개를 지운다
        ldx z:rU
        stx a:visits_room0+1
        ldx z:rU+1
        stx a:visits_room0
        ; 66E1 STU <visits_room5 ; 방 5와 방 2
        ldx z:rU
        stx a:visits_room5+1
        ldx z:rU+1
        stx a:visits_room5
        ; 66E3 STU pickup_match ; 방 안 표시와 계수기
        ldx z:rU
        stx a:pickup_match+1
        ldx z:rU+1
        stx a:pickup_match
        ; 66E6 STU other_visits0 ; 다른 플레이어의 방문 횟수 4개
        ldx z:rU
        stx a:other_visits0+1
        ldx z:rU+1
        stx a:other_visits0
        ; 66E9 STU other_visits5
        ldx z:rU
        stx a:other_visits5+1
        ldx z:rU+1
        stx a:other_visits5
        ; 66EC CLR clear_bonus_tick ; 모으기 보너스 계수
        stz a:clear_bonus_tick
        ; 66EF CLR clear_snd_done
        stz a:clear_snd_done
        ; 66F2 LDA #$01 ; 게임은 방 0의 첫 방문에서 시작한다
        lda #$01
        ; 66F4 STA <visits_room0 ; 1 = 물건을 모으는 단계
        sta a:visits_room0
        ; 66F6 STA other_visits0 ; 다른 플레이어도 같게
        sta a:other_visits0
        ; 66F9 LDA #$1E ; 보너스 계수를 "이미 끝남"($1E)으로
        lda #$1E
        ; 66FB STA intro_bonus_cnt
        sta a:intro_bonus_cnt
        ; 66FE LDX #extend_first ; DIP에서 읽은 첫 보너스 점수
        ldx #<(extend_first)
        stx z:rX
        ldx #>(extend_first)
        stx z:rX+1
        ; 6701 LDU #next_bonus ; 현재 플레이어의 다음 보너스 점수
        ldx #<(next_bonus)
        stx z:rU
        ldx #>(next_bonus)
        stx z:rU+1
        ; 6704 LDY #other_next_extend ; 다른 플레이어의 다음 보너스 점수
        ldx #<(other_next_extend)
        stx z:rY
        ldx #>(other_next_extend)
        stx z:rY+1
        ; 6708 CLR <<-1,U ; 보너스를 아직 받지 않음
        tax
        clc
        lda z:rU
        adc #<(-1)
        sta z:rP
        lda z:rU+1
        adc #>(-1)
        sta z:rP+1
        txa
        cla
        sta (rP)
        ; 670A CLR <<-1,Y ; 다른 플레이어도 같게
        tax
        clc
        lda z:rY
        adc #<(-1)
        sta z:rP
        lda z:rY+1
        adc #>(-1)
        sta z:rP+1
        txa
        cla
        sta (rP)
        ; 670C LDD ,X++ ; 앞의 2바이트
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        inc z:rX
        bne L75_
        inc z:rX+1
L75_:
        inc z:rX
        bne L76_
        inc z:rX+1
L76_:
        ; 670E STD ,U++ ; 현재 플레이어
        sta (rU)
        tax
        lda z:rB
        ldy #1
        sta (rU),y
        sax
        inc z:rU
        bne L77_
        inc z:rU+1
L77_:
        inc z:rU
        bne L78_
        inc z:rU+1
L78_:
        ; 6710 STD ,Y++ ; 다른 플레이어
        sta (rY)
        lda z:rB
        ldy #1
        sta (rY),y
        inc z:rY
        bne L79_
        inc z:rY+1
L79_:
        inc z:rY
        bne L80_
        inc z:rY+1
L80_:
        ; 6712 LDB ,X ; 셋째 바이트
        lda (rX)
        sta z:rB
        ; 6714 STB ,U
        lda z:rB
        sta (rU)
        ; 6716 STB ,Y
        lda z:rB
        sta (rY)
        ; 6718 CLR <cur_player ; 1P부터
        stz a:cur_player
        ; 671A INC <sub_state ; 다음 단계
        inc a:sub_state
        ; 671C RTS
        rts

; ---- new_game_clear: 화면 지우기를 요청한다
new_game_clear:
        ; 671D INC <task_busy ; 작업이 끝나면 0
        inc a:task_busy
        ; 671F INC <sub_state
        inc a:sub_state
        ; 6721 LDD #$00C0 ; 작업 0: 화면 지우기
        ldx #$C0
        stx z:rB
        lda #$00
        ; 6724 JMP post_task
        bra post_task

; ---- turn_clear: 화면 지우기를 요청한다
turn_clear:
        ; 6743 LDA #$01 ; 작업이 끝나면 0
        lda #$01
        ; 6745 STA <task_busy
        sta a:task_busy
        ; 6747 LDD #$00C0 ; 작업 0: 화면 지우기
        ldx #$C0
        stx z:rB
        lda #$00
        ; 674A JSR post_task
        jsr post_task
        ; 674D INC <sub_state
        inc a:sub_state
        ; 674F RTS
        rts

; ---- clear_sprite_buf: 스프라이트 버퍼 36항목을 0으로 지운다
; 버퍼의 마지막 두 항목($3760-$3767)은 지우지 않는다.
clear_sprite_buf:
        ; 6783 LDY #$0000 ; 한 번에 4바이트씩
        stz z:rY
        stz z:rY+1
        ; 6787 LDX #$0000
        stz z:rX
        stz z:rX+1
        ; 678A LDU #sprite_buf_end36 ; 버퍼 끝에서 앞으로 밀어 넣는다
        ldx #<(sprite_buf_end36)
        stx z:rU
        ldx #>(sprite_buf_end36)
        stx z:rU+1
        ; 678D LDA #$24 ; 36항목
        lda #$24
loc_678F:
        ; 678F PSHU Y,X ; 0 네 바이트
        tay
        sec
        lda z:rU
        sbc #4
        sta z:rU
        bcs L81_
        dec z:rU+1
L81_:
        tya
        sta z:rT
        ldy #0
        lda z:rX+1
        sta (rU),y
        ldy #1
        lda z:rX
        sta (rU),y
        ldy #2
        lda z:rY+1
        sta (rU),y
        ldy #3
        lda z:rY
        sta (rU),y
        lda z:rT
        ; 6791 DECA
        dec a
        ; 6792 BNE loc_678F
        bne loc_678F
        ; 6794 RTS
        rts

; ---- post_task: 작업 큐에 작업 하나를 넣는다. A = 작업 번호, B = 인자
; Y만 바뀐다. 큐(32칸)가 가득 찼는지는 검사하지 않는다.
post_task:
        ; 665C LDY <task_wr ; 쓸 자리
        ldx a:task_wr+1
        stx z:rY
        ldx a:task_wr
        stx z:rY+1
        ; 665F STD ,Y++ ; 번호와 인자
        sta (rY)
        tax
        lda z:rB
        ldy #1
        sta (rY),y
        sax
        inc z:rY
        bne L66_
        inc z:rY+1
L66_:
        inc z:rY
        bne L67_
        inc z:rY+1
L67_:
        ; 6661 CMPY #$2A7F ; 큐의 끝을 넘으면
        ldx z:rY+1
        cpx #$2A
        bne L68_
        ldx z:rY
        cpx #$7F
L68_:
        ; 6665 BLS loc_666B
        bcc loc_666B
        beq loc_666B
        ; 6667 LDY #task_queue ; 처음으로 돌아간다
        ldx #<(task_queue)
        stx z:rY
        ldx #>(task_queue)
        stx z:rY+1
loc_666B:
        ; 666B STY <task_wr ; 다음에 쓸 자리
        ldx z:rY
        stx a:task_wr+1
        ldx z:rY+1
        stx a:task_wr
loc_666E:
        ; 666E RTS
        rts

; ---- post_task_list: X가 가리키는 (번호, 인자) 목록을 $FF가 나올 때까지 큐에 넣는다
post_task_list:
        ; 666F LDD ,X++ ; 번호와 인자
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        inc z:rX
        bne L69_
        inc z:rX+1
L69_:
        inc z:rX
        bne L70_
        inc z:rX+1
L70_:
        ; 6671 CMPA #$FF ; $FF = 목록의 끝
        cmp #$FF
        ; 6673 BEQ loc_666E ; 목록 끝
        beq loc_666E
        ; 6675 BSR post_task ; 하나 넣고 다음으로
        jsr post_task
        ; 6677 BRA post_task_list
        bra post_task_list

; ---- room_show_start: 방을 처음 시작할 때 "START"와 플레이어 이름을 보여준다
room_show_start:
        ; 6795 INC <sub_state
        inc a:sub_state
        ; 6797 LDA #$04 ; 다시 시작이면 4프레임만 기다린다
        lda #$04
        ; 6799 LDB <retry_flag ; 이 방을 이미 시작했는가
        ldx a:retry_flag
        stx z:rB
        ; 679B BNE loc_67AB ; 다시 시작이면 START를 띄우지 않는다
        bne loc_67AB
        ; 679D LDD #$02C0 ; 글자색 $C0
        ldx #$C0
        stx z:rB
        lda #$02
        ; 67A0 JSR post_task
        jsr post_task
        ; 67A3 LDD #$010B ; 메시지 $0B: "START"
        ldx #$0B
        stx z:rB
        lda #$01
        ; 67A6 JSR post_task
        jsr post_task
        ; 67A9 LDA #$50 ; 80프레임 보여준다
        lda #$50
loc_67AB:
        ; 67AB STA <wait_timer
        sta a:wait_timer
        ; 67AD LDX #room_start_tasks ; 남은 잔기와 글자색
        ldx #<(room_start_tasks)
        stx z:rX
        ldx #>(room_start_tasks)
        stx z:rX+1
        ; 67B0 JSR post_task_list ; 화면 작업 요청
        jsr post_task_list
        ; 67B3 TST <two_players ; 2인용이면 누구 차례인지도 표시
        ldx a:two_players
        ; 67B5 BEQ loc_67C4 ; 1인용은 생략
        beq loc_67C4
        ; 67B7 LDD #$0100 ; "PLAYER ONE"
        stz z:rB
        lda #$01
        ; 67BA TST <cur_player
        ldx a:cur_player
        ; 67BC BEQ loc_67C1
        bne *+5
        jmp post_task
        ; 67BE LDD #$0101 ; "PLAYER TWO"
        ldx #$01
        stx z:rB
        lda #$01
loc_67C1:
        ; 67C1 JMP post_task
        jmp post_task
loc_67C4:
        ; 67C4 RTS
        rts

; ---- room_draw: 방의 팔레트를 고르고 배경 그리기를 요청한다
room_draw:
        ; 67E9 INC <sub_state
        inc a:sub_state
        ; 67EB LDX #room_palette_tbl ; 방별 팔레트 뱅크
        ldx #<(room_palette_tbl)
        stx z:rX
        ldx #>(room_palette_tbl)
        stx z:rX+1
        ; 67EE LDA <stage ; 현재 방
        lda a:stage
        ; 67F0 LDB A,X
        tay
        lda (rX),y
        sta z:rB
        ; 67F2 STB IO_PALBANK ; 색을 먼저 바꾼다
        jsr set_palbankB
        ; 67F5 LDA #$01 ; 배경 작업이 끝나면 0
        lda #$01
        ; 67F7 STA <task_busy
        sta a:task_busy
        ; 67F9 LDX #room_draw_tasks ; 배경, 잔기, STEP 번호
        ldx #<(room_draw_tasks)
        stx z:rX
        ldx #>(room_draw_tasks)
        stx z:rX+1
        ; 67FC JSR post_task_list
        jsr post_task_list
        ; 67FF RTS
        rts

; ---- change_enter: 방문 횟수를 세고 화면을 지운다. 방 7이면 마지막 연출로
change_enter:
        ; 68E6 LDA <stage ; 새 방 번호
        lda a:stage
        ; 68E8 CMPA #$07 ; 방 7 = 한 바퀴의 끝
        cmp #$07
        ; 68EA BNE loc_68F4
        bne loc_68F4
        ; 68EC LDU #ending_tbl ; 연출 4단계 표
        ldx #<(ending_tbl)
        stx z:rU
        ldx #>(ending_tbl)
        stx z:rU+1
        ; 68EF LDA <sub_state2 ; 연출 단계 번호
        lda a:sub_state2
        ; 68F1 LSLA
        asl a
        ; 68F2 JMP [A,U] ; 해당 단계로
        tax
        jmp (T_68F2,x)
loc_68F4:
        ; 68F4 JSR count_room_visit ; 새 방의 방문 횟수 +1
        jsr count_room_visit
        ; 68F7 LDD #$0000
        stz z:rB
        lda #$00
        ; 68FA STD pickup_match ; 물건 계수
        sta a:pickup_match
        ldx z:rB
        stx a:pickup_match+1
        ; 68FD STA door_bonus_done ; 용도 미확인 표시 ($A3EB 등에서 사용)
        sta a:door_bonus_done
        ; 6900 STA clear_bonus_tick
        sta a:clear_bonus_tick
        ; 6903 STD clear_snd_done ; 모으기 효과음과 다음 바이트
        sta a:clear_snd_done
        ldx z:rB
        stx a:clear_snd_done+1
        ; 6906 STA items_placed ; 새 방의 물건을 놓게 한다
        sta a:items_placed
        ; 6909 STD hall_items_placed ; 복도 물건 표시와 다음 바이트
        sta a:hall_items_placed
        ldx z:rB
        stx a:hall_items_placed+1
        ; 690C BRA change_clear
        jmp change_clear

; ---- ending_play: 방 7의 연출을 진행하고, 끝나면 다음 바퀴의 출발 위치를 정한다
ending_play:
        ; 690E JSR ending_scene ; 연출 한 프레임
        jsr ending_scene
        ; 6911 LDA ending_done ; 연출이 끝났는가
        lda a:ending_done
        ; 6914 BEQ loc_6944 ; 아직 연출 중
        beq loc_6944
        ; 6916 JSR clear_objects ; 연출 객체를 치운다
        jsr clear_objects
        ; 6919 LDA #$10 ; 다음 방에서 추격 시작까지 16프레임
        lda #$10
        ; 691B STA <chase_delay
        sta a:chase_delay
        ; 691D LDA #$48 ; 나타날 X = $48
        lda #$48
        ; 691F STA <entry_x ; entry_x
        sta a:entry_x
        ; 6921 LDA #$B4 ; 나타날 Y = $B4
        lda #$B4
        ; 6923 STA <entry_y ; entry_y
        sta a:entry_y
        ; 6925 LDA #$01 ; 문 번호 1에서 나온 것으로
        lda #$01
        ; 6927 STA <entry_door_no
        sta a:entry_door_no
        ; 6929 LDB <round_level ; 바퀴를 마치면 난이도를 조금 낮춘다
        ldx a:round_level
        stx z:rB
        ; 692B CMPB #$02 ; 2보다 작으면 그대로
        ldx z:rB
        cpx #$02
        ; 692D BCS loc_6933
        bcc loc_6933
        ; 692F SUBB #$02 ; 2단계 낮춤
        lda z:rB
        sec
        sbc #$02
        sta z:rB
        ; 6931 STB <round_level ; 다음 바퀴의 기본 난이도
        ldx z:rB
        stx a:round_level
loc_6933:
        ; 6933 INC <task_busy ; 작업이 끝나면 0
        inc a:task_busy
        ; 6935 LDD #$00C0 ; 작업 0: 화면 지우기
        ldx #$C0
        stx z:rB
        lda #$00
        ; 6938 JSR post_task
        jsr post_task
        ; 693B INC <sub_state2
        inc a:sub_state2
        ; 693D RTS
        rts

; ---- ending_wait: 화면이 지워지기를 기다린다
ending_wait:
        ; 693E TST <task_busy ; 아직 지우는 중인지
        ldx a:task_busy
        ; 6940 BNE loc_6944 ; 아직 지우는 중
        bne loc_6944
        ; 6942 INC <sub_state2
        inc a:sub_state2
loc_6944:
        ; 6944 RTS
        rts

; ---- ending_skip: 한 프레임 쉬고 다음 단계로
ending_skip:
        ; 6945 INC <sub_state2
        inc a:sub_state2
        ; 6947 RTS
        rts

; ---- ending_next_lap: 다음 바퀴(STEP)를 시작한다. 첫 방은 바퀴 번호에 따라 정해진다
ending_next_lap:
        ; 6948 LDU #lap_first_room_tbl ; 바퀴별 첫 방: 4, 5, 5, 0
        ldx #<(lap_first_room_tbl)
        stx z:rU
        ldx #>(lap_first_room_tbl)
        stx z:rU+1
        ; 694B LDA <loops_done ; loops_done는 방이 아니라 마친 바퀴 수를 센다 (화면에는 +1하여 STEP으로 표시)
        lda a:loops_done
        ; 694D ANDA #$03 ; 네 바퀴마다 되풀이
        and #$03
        ; 694F LDA A,U
        tay
        lda (rU),y
        ; 6951 STA <stage ; 첫 방 번호
        sta a:stage
        ; 6953 CLR <retry_flag ; 새 방으로 시작
        stz a:retry_flag
        ; 6955 CLR <obj11_joined ; obj11 없이 시작
        stz a:obj11_joined
        ; 6957 CLR <secret_flags ; 방 안 사건 표시도 비운다
        stz a:secret_flags
        ; 6959 INC <loops_done ; 한 바퀴 완료
        inc a:loops_done
        ; 695B BSR clear_lap_work ; 바퀴마다 지우는 6바이트
        jsr clear_lap_work
        ; 695D LDD #$0000
        stz z:rB
        lda #$00
        ; 6960 STD <visits_room0 ; 네 방의 방문 횟수를 0으로
        sta a:visits_room0
        ldx z:rB
        stx a:visits_room0+1
        ; 6962 STD <visits_room5 ; 방 5와 방 2
        sta a:visits_room5
        ldx z:rB
        stx a:visits_room5+1
        ; 6964 STA items_placed
        sta a:items_placed
        ; 6967 STD hall_items_placed
        sta a:hall_items_placed
        ldx z:rB
        stx a:hall_items_placed+1
        ; 696A JSR count_room_visit ; 첫 방의 방문 횟수를 1로
        jsr count_room_visit
change_clear:
        ; 696D JSR clear_sprite_buf ; 스프라이트와 객체를 모두 치운다
        jsr clear_sprite_buf
        ; 6970 JSR clear_objects
        jsr clear_objects
        ; 6973 INC <task_busy ; 작업이 끝나면 0
        inc a:task_busy
        ; 6975 LDD #$00C0 ; 작업 0: 화면 지우기
        ldx #$C0
        stx z:rB
        lda #$00
        ; 6978 JSR post_task
        jsr post_task
        ; 697B INC <sub_state
        inc a:sub_state
        ; 697D RTS
        rts

; ---- clear_lap_work: $2B00-$2B05를 지운다 (용도 미확인)
clear_lap_work:
        ; 697E LDU #obj_work
        ldx #<(obj_work)
        stx z:rU
        ldx #>(obj_work)
        stx z:rU+1
        ; 6981 LDD #$0006 ; A = 0, B = 6바이트
        ldx #$06
        stx z:rB
        lda #$00
loc_6984:
        ; 6984 STA ,U+
        sta (rU)
        inc z:rU
        bne L85_
        inc z:rU+1
L85_:
        ; 6986 DECB
        dec z:rB
        ; 6987 BNE loc_6984
        bne loc_6984
        ; 6989 RTS
        rts

; ---- change_wait: 화면이 지워지기를 기다린다
change_wait:
        ; 698A TST <task_busy ; 아직 지우는 중인지
        ldx a:task_busy
        ; 698C BNE loc_6990 ; 아직 지우는 중
        bne loc_6990
        ; 698E INC <sub_state
        inc a:sub_state
loc_6990:
        ; 6990 RTS
        rts

; ---- caught_lose_life: 잔기를 줄인다. 0이면 "GAME OVER"를 띄운다
caught_lose_life:
        ; 6A17 LDA #$30 ; 48프레임 뒤 다시 시작
        lda #$30
        ; 6A19 STA <wait_timer
        sta a:wait_timer
        ; 6A1B DEC <player_state ; 남은 잔기
        dec a:player_state
        ; 6A1D BNE loc_6A52 ; 남았으면 바로 다음 단계
        bne loc_6A52
        ; 6A1F CLRA
        cla
        ; 6A20 LDU #$0000
        stz z:rU
        stz z:rU+1
        ; 6A23 STA push_dir
        sta a:push_dir
        ; 6A26 STU <visits_room0 ; 방 방문 기록을 지운다
        ldx z:rU
        stx a:visits_room0+1
        ldx z:rU+1
        stx a:visits_room0
        ; 6A28 STU <visits_room5 ; 방 5와 방 2
        ldx z:rU
        stx a:visits_room5+1
        ldx z:rU+1
        stx a:visits_room5
        ; 6A2A STU <door_item_done3 ; obj11 등의 진행 표시 ($2993-$299A)
        ldx z:rU
        stx a:door_item_done3+1
        ldx z:rU+1
        stx a:door_item_done3
        ; 6A2C STU <items_hall1 ; 방 1의 물건 표시부터
        ldx z:rU
        stx a:items_hall1+1
        ldx z:rU+1
        stx a:items_hall1
        ; 6A2E STU <items_hall1_c
        ldx z:rU
        stx a:items_hall1_c+1
        ldx z:rU+1
        stx a:items_hall1_c
        ; 6A30 STU <items_hall3_b ; $2997-$2998
        ldx z:rU
        stx a:items_hall3_b+1
        ldx z:rU+1
        stx a:items_hall3_b
        ; 6A32 LDA #$FE ; 게임 오버는 254프레임 보여준다
        lda #$FE
        ; 6A34 STA <wait_timer
        sta a:wait_timer
        ; 6A36 JSR snd_game_over ; 사운드 $17
        jsr snd_game_over
        ; 6A39 LDD #$02D0 ; 글자색 $D0
        ldx #$D0
        stx z:rB
        lda #$02
        ; 6A3C JSR post_task
        jsr post_task
        ; 6A3F LDD #$0102 ; "GAME  OVER"
        ldx #$02
        stx z:rB
        lda #$01
        ; 6A42 JSR post_task
        jsr post_task
        ; 6A45 LDD #$0100 ; "PLAYER ONE"
        stz z:rB
        lda #$01
        ; 6A48 TST <cur_player
        ldx a:cur_player
        ; 6A4A BEQ loc_6A4F
        beq loc_6A4F
        ; 6A4C LDD #$0101 ; "PLAYER TWO"
        ldx #$01
        stx z:rB
        lda #$01
loc_6A4F:
        ; 6A4F JSR post_task ; 누구의 게임이 끝났는지 표시
        jsr post_task
loc_6A52:
        ; 6A52 INC <sub_state
        inc a:sub_state
        ; 6A54 RTS
        rts

; ---- caught_wait: 시간이 지나면 game_state 7로 (데모에서는 demo_end)
caught_wait:
        ; 6A55 DEC <wait_timer
        dec a:wait_timer
        ; 6A57 BNE loc_6A61 ; 아직 기다리는 중
        bne loc_6A61
        ; 6A59 BSR clear_objects ; 객체를 치운다
        jsr clear_objects
        ; 6A5B INC <game_state ; game_state 7
        inc a:game_state
        ; 6A5D CLR <sub_state
        stz a:sub_state
        ; 6A5F CLR <sub_state2
        stz a:sub_state2
loc_6A61:
        ; 6A61 RTS
        rts

; ---- clear_objects: 객체 작업 영역 $2B00-$31EF를 모두 0으로
clear_objects:
        ; 6A62 LDX #obj_work
        ldx #<(obj_work)
        stx z:rX
        ldx #>(obj_work)
        stx z:rX+1
        ; 6A65 LDU #$0000
        stz z:rU
        stz z:rU+1
loc_6A68:
        ; 6A68 STU ,X++
        lda z:rU+1
        sta (rX)
        lda z:rU
        ldy #1
        sta (rX),y
        inc z:rX
        bne L88_
        inc z:rX+1
L88_:
        inc z:rX
        bne L89_
        inc z:rX+1
L89_:
        ; 6A6A CMPX #caught_side ; 객체 영역의 끝
        ldx z:rX+1
        cpx #>(caught_side)
        bne L90_
        ldx z:rX
        cpx #<(caught_side)
L90_:
        ; 6A6D BCS loc_6A68 ; $31EF까지
        bcc loc_6A68
        ; 6A6F CLR <enter_step ; 추격 시작 표시도 끈다
        stz a:enter_step
        ; 6A71 RTS
        rts
