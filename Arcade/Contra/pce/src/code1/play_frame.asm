; CODE1: 아케이드 코드 8856 - 8A91 를 옮긴 것(원본: src/main/play_frame.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; join_request 에 있는 플레이어의 기록을 준비하고 목숨을 센다(뱅크 0).
join_players:
        ; 8856 CLRA
        cla
        ; 8857 STA IO_BANKSWITCH
        jsr setbank
        ; 885A JSR player_setup ; 목숨과 기록 원본
        jsr player_setup
        ; 885D LDA p1_weapon ; 플레이어 1의 상태 바이트 +5; 0이 아니면 값 유지
        lda a:p1_weapon
        ; 8860 BNE loc_8868
        bne loc_8868
        ; 8862 LDD #player_body_by_state_p1_air_w0_loop ; 몸통의 애니메이션 스크립트; 각 상태가 첫 그림과 함께 다시 설정한다
        ldx #<(player_body_by_state_p1_air_w0_loop)
        stx z:rB
        lda #>(player_body_by_state_p1_air_w0_loop)
        ; 8865 STD p1_anim
        sta a:p1_anim
        ldx z:rB
        stx a:p1_anim+1
loc_8868:
        ; 8868 LDA p2_weapon ; 플레이어 2도 같음
        lda a:p2_weapon
        ; 886B BNE loc_8873
        bne loc_8873
        ; 886D LDD #player_body_by_state_p2_air_w0_loop
        ldx #<(player_body_by_state_p2_air_w0_loop)
        stx z:rB
        lda #>(player_body_by_state_p2_air_w0_loop)
        ; 8870 STD p2_anim
        sta a:p2_anim
        ldx z:rB
        stx a:p2_anim+1
loc_8873:
        ; 8873 RTS
        rts

; 프레임의 이동 부분: 시작 버튼, 플레이어, 스테이지 적의 명중, 적.
play_objects:
        ; 897C CLRA
        cla
        ; 897D STA IO_BANKSWITCH
        jsr setbank
        ; 8980 JSR status_text_update ; 점수 열의 "insert coin" / "press start" / "game over"를 깜박인다
        jsr status_text_update
        ; 8983 LDA boss_dead ; 스테이지 보스를 이기면 설정된다
        lda a:boss_dead
        ; 8986 BNE loc_8992 ; 그 뒤로는 아무도 참가할 수 없다
        bne loc_8992
        ; 8988 JSR game_poll_join ; 시작 버튼으로 뒤늦게 참가
        jsr game_poll_join
        ; 898B CLRA
        cla
        ; 898C STA IO_BANKSWITCH
        jsr setbank
        ; 898F JSR continue_give_lives ; 컨티뉴하는 플레이어에게 목숨을 준다
        jsr continue_give_lives
loc_8992:
        ; 8992 JSR players_update ; 플레이어와 그 탄
        jsr players_update
        ; 8995 JSR enemy_collisions ; 탄 대 스테이지 적(19C0 의 기록)
        jsr enemy_collisions
        ; 8998 JSR foes_update ; 1660 의 기록에 있는 적
        jsr foes_update
        ; 899B RTS
        rts

; 프레임 끝: 스테이지 시간과 랭크, 추가 목숨, 게임 오버 검사.
play_bookkeeping:
        ; 89E3 JSR play_time_and_rank
        jsr play_time_and_rank
        ; 89E6 CLRA
        cla
        ; 89E7 STA IO_BANKSWITCH
        jsr setbank
        ; 89EA BSR play_check_bonus ; 추가 목숨
        jsr play_check_bonus
        ; 89EC JSR game_over_check ; all_players_out 설정됨: game_step 6으로
        jsr game_over_check
loc_89EF:
        ; 89EF RTS
        rts

; 점수가 다음 보너스 점수에 이른 모든 플레이어에게 추가 목숨을 준다.
play_check_bonus:
        ; 89F0 CLR <tmp54 ; 준 목숨을 센다
        stz z:tmp54
        clc
        ; 89F2 JSR extra_life_check
        jsr extra_life_check
        ; 89F5 LDA <tmp54
        lda z:tmp54
        ; 89F7 BEQ loc_89EF
        beq loc_89EF
        ; 89F9 LDB #$03 ; 소리 3 = 추가 목숨
        ldx #$03
        stx z:rB
        ; 89FB JMP sound_request
        jmp far_s_sound_request

; 시간에 따라 랭크를 올린다: 시간 단위 8개(2048 프레임)마다, 시간 2D 뒤로는 단위 2개(512 프레임)마다.
play_time_and_rank:
        ; 89FE BSR play_count_time ; 시간을 센다
        jsr play_count_time
        ; 8A00 BSR play_time_limit ; 시간 제한
        jsr play_time_limit
        ; 8A02 LDB #$01 ; 후반용 마스크
        ldx #$01
        stx z:rB
        ; 8A04 LDA <stage_time
        lda a:stage_time
        ; 8A06 CMPA #$2D ; 2E 단위 = 11776 프레임
        cmp #$2D
        ; 8A08 BHI loc_8A0C
        beq L289_
        bcs loc_8A0C
L289_:
        ; 8A0A LDB #$07 ; 전반용 마스크
        ldx #$07
        stx z:rB
loc_8A0C:
        ; 8A0C STB <tmp54
        ldx z:rB
        stx z:tmp54
        ; 8A0E ANDA <tmp54 ; 시간이 8 또는 2의 배수인가?
        and z:tmp54
        ; 8A10 BNE loc_8A21
        bne loc_8A21
        ; 8A12 LDA <frame_count ; 시간 단위마다 한 번만
        lda a:frame_count
        ; 8A14 BNE loc_8A21
        bne loc_8A21
        ; 8A16 LDA <rank
        lda z:rank
        ; 8A18 INCA
        inc a
        ; 8A19 CMPA #$0F ; 최고 랭크 0F
        cmp #$0F
        ; 8A1B BLS loc_8A1F
        bcc loc_8A1F
        beq loc_8A1F
        ; 8A1D LDA #$0F
        lda #$0F
loc_8A1F:
        ; 8A1F STA <rank ; 적의 난이도
        sta z:rank
loc_8A21:
        ; 8A21 RTS
        rts

; 256 프레임마다 stage_time 을 올린다; FF에서 멈춘다.
play_count_time:
        ; 8A22 LDA <frame_count
        lda a:frame_count
        ; 8A24 ANDA #$FF ; 효과 없음, 모든 비트가 유지된다
        and #$FF
        ; 8A26 BNE loc_8A21
        bne loc_8A21
        ; 8A28 INC <stage_time
        inc a:stage_time
        ; 8A2A BNE loc_8A2E ; 넘침 없음
        bne loc_8A2E
        ; 8A2C DEC <stage_time ; FF에서 유지
        dec a:stage_time
loc_8A2E:
        ; 8A2E RTS
        rts

; 시간 제한: 시간 3E 부터(15872 프레임) 맞을 수 있는 플레이어는 모두 죽는다. 스테이지 유형 5에는 없다.
play_time_limit:
        ; 8A2F LDA <stage_type
        lda z:stage_type
        ; 8A31 CMPA #$05 ; 유형 5에는 시간 제한이 없다
        cmp #$05
        ; 8A33 BEQ loc_8A2E
        beq loc_8A2E
        ; 8A35 LDA <stage_time
        lda a:stage_time
        ; 8A37 CMPA #$3E ; 시간이 다 됐나?
        cmp #$3E
        ; 8A39 BCS loc_8A53
        bcc loc_8A53
        ; 8A3B LDA p1_obj
        lda a:p1_obj
        ; 8A3E CMPA #$C0 ; 상태가 C0 이상 = 활성이며 무적이 아님
        cmp #$C0
        ; 8A40 BCS loc_8A47
        bcc loc_8A47
        ; 8A42 LDA #$FF ; 상태 FF = 죽는 중
        lda #$FF
        ; 8A44 STA p1_state
        sta a:p1_state
loc_8A47:
        ; 8A47 LDA p2_obj ; 플레이어 2도 같다
        lda a:p2_obj
        ; 8A4A CMPA #$C0
        cmp #$C0
        ; 8A4C BCS loc_8A53
        bcc loc_8A53
        ; 8A4E LDA #$FF
        lda #$FF
        ; 8A50 STA p2_state
        sta a:p2_state
loc_8A53:
        ; 8A53 RTS
        rts

; 1540 및 1660 기록을 다루는 프레임의 모든 충돌 검사, 스테이지 유형별.
play_collisions:
        ; 8A54 CLRA
        cla
        ; 8A55 STA IO_BANKSWITCH
        jsr setbank
        ; 8A58 CLR <unread_1098 ; 읽는 곳 없음
        stz z:unread_1098
        ; 8A5A LDU #collision_table
        ldx #<(collision_table)
        stx z:rU
        ldx #>(collision_table)
        stx z:rU+1
        ; 8A5D LDA <stage_type
        lda z:stage_type
        ; 8A5F LSLA
        asl a
        ; 8A60 JMP [A,U]
        tax
        jmp (T_8A60,x)

; 스테이지 유형 0-4.
collide_normal:
        ; 8A7C JSR hit_shots_soldiers ; 플레이어 탄 대 적
        jsr hit_shots_soldiers
        ; 8A7F JSR hit_bullets_players ; 적의 탄 대 플레이어
        jsr hit_bullets_players
        ; 8A82 JSR hit_soldiers_players ; 적 대 플레이어
        jsr hit_soldiers_players
loc_8A85:
        ; 8A85 RTS
        rts

; 게임 중의 시작 버튼: 새로 오거나 컨티뉴하는 플레이어가 크레디트 하나로 참가한다.
game_poll_join:
        ; 8A86 CLRA
        cla
        ; 8A87 STA IO_BANKSWITCH
        jsr setbank
        ; 8A8A JSR join_check ; continue_request 및 join_request 를 설정한다
        jsr join_check
        ; 8A8D LDA <game_running
        lda a:game_running
        ; 8A8F BEQ loc_8A85 ; 데모에서는 하지 않음
        beq loc_8A85
        ; 8A91 JMP join_players
        jmp join_players
