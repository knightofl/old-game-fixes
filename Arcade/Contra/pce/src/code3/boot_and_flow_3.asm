; CODE3: 아케이드 코드 8607 - 8777 를 옮긴 것(원본: src/main/boot_and_flow.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 컨티뉴 화면, sub_step 1: 시작을 누를 때까지 초읽기.
continue_wait_start:
        ; 8607 LDA <continue_count
        lda z:continue_count
        ; 8609 CMPA #$03 ; 컨티뉴를 세 번 썼다(또는 엔딩이 나왔다): 더는 없음
        cmp #$03
        ; 860B BCS loc_8610
        bcc loc_8610
        ; 860D INC <sub_step ; 게임 오버
        inc a:sub_step
        ; 860F RTS
        rts
loc_8610:
        ; 8610 JSR continue_poll
        jsr continue_poll
        ; 8613 LDA <game_step ; 4 = 누군가 컨티뉴한다
        lda a:game_step
        ; 8615 CMPA #$04
        cmp #$04
        ; 8617 BNE loc_861C
        beq *+5
        jmp continue_countdown_step
        ; 8619 JSR stage_music ; 스테이지 음악을 다시
        jsr stage_music
loc_861C:
        ; 861C JMP continue_countdown_step ; 초읽기를 한 단계 줄이거나 화면을 떠난다
        jmp continue_countdown_step

; 크레디트가 있는 플레이어가 시작을 눌렀나? 그렇다면 양쪽 모두 새로 시작하게 하고 game_step 4로 돌아간다.
continue_poll:
        ; 861F JSR game_poll_join ; 시작 버튼과 크레디트
        jsr far_s_game_poll_join
        ; 8622 LDA <continue_request
        lda z:continue_request
        ; 8624 BEQ loc_8669 ; 아무도 없음
        beq loc_8669
        ; 8626 STA <players_active ; 이 플레이어들만 계속한다
        sta a:players_active
        ; 8628 CLRA
        cla
        ; 8629 STA IO_BANKSWITCH
        jsr setbank
        ; 862C JSR continue_give_lives ; 목숨을 더하고 출력
        jsr far_s_continue_give_lives
        ; 862F JSR join_players ; 플레이어 기록을 준비
        jsr far_s_join_players
        ; 8632 LDX #p2_score_rec ; 점수를 0으로, 이전 점수는 보관
        ldx #<(p2_score_rec)
        stx z:rX
        ldx #>(p2_score_rec)
        stx z:rX+1
        ; 8635 BSR score_to_old
        jsr score_to_old
        ; 8637 LDX #p1_score_rec
        ldx #<(p1_score_rec)
        stx z:rX
        ldx #>(p1_score_rec)
        stx z:rX+1
        ; 863A BSR score_to_old
        jsr score_to_old
        ; 863C LDA <players_active
        lda a:players_active
        ; 863E BITA #$01
        bit #$01
        ; 8640 BEQ loc_864A ; 플레이어 1 참가
        beq loc_864A
        ; 8642 LDX #p1_score_rec
        ldx #<(p1_score_rec)
        stx z:rX
        ldx #>(p1_score_rec)
        stx z:rX+1
        ; 8645 BSR score_to_old ; 두 번째: 보관한 점수도 0이 된다
        jsr score_to_old
        ; 8647 CLRB  ; 플레이어 1
        stz z:rB
        ; 8648 BSR score_print
        jsr score_print
loc_864A:
        ; 864A LDA <players_active
        lda a:players_active
        ; 864C BITA #$02
        bit #$02
        ; 864E BEQ loc_8659 ; 플레이어 2 참가
        beq loc_8659
        ; 8650 LDX #p2_score_rec
        ldx #<(p2_score_rec)
        stx z:rX
        ldx #>(p2_score_rec)
        stx z:rX+1
        ; 8653 BSR score_to_old
        jsr score_to_old
        ; 8655 LDB #$80 ; b7 = 플레이어 2
        ldx #$80
        stx z:rB
        ; 8657 BSR score_print
        jsr score_print
loc_8659:
        ; 8659 LDU #p1_next_bonus ; 첫 추가 목숨은 다시 첫 보너스 점수에서
        ldx #<(p1_next_bonus)
        stx z:rU
        ldx #>(p1_next_bonus)
        stx z:rU+1
        ; 865C BSR bonus_score_reset
        jsr bonus_score_reset
        ; 865E LDU #p2_next_bonus
        ldx #<(p2_next_bonus)
        stx z:rU
        ldx #>(p2_next_bonus)
        stx z:rU+1
        ; 8661 BSR bonus_score_reset
        jsr bonus_score_reset
        ; 8663 LDA #$04 ; 플레이로 복귀
        lda #$04
        ; 8665 STA <game_step
        sta a:game_step
        ; 8667 CLR <sub_step
        stz a:sub_step
loc_8669:
        ; 8669 RTS
        rts

; 다음 추가 목숨의 점수를 첫 보너스 점수로 설정한다. 입력: U = p1_next_bonus 또는 p2_next_bonus.
bonus_score_reset:
        ; 866A LDX #first_bonus
        ldx #<(first_bonus)
        stx z:rX
        ldx #>(first_bonus)
        stx z:rX+1
        ; 866D LDD ,X++ ; 3바이트
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        inc z:rX
        bne L260_
        inc z:rX+1
L260_:
        inc z:rX
        bne L261_
        inc z:rX+1
L261_:
        ; 866F STD ,U++
        sta (rU)
        lda z:rB
        ldy #1
        sta (rU),y
        inc z:rU
        bne L262_
        inc z:rU+1
L262_:
        inc z:rU
        bne L263_
        inc z:rU+1
L263_:
        ; 8671 LDB ,X
        lda (rX)
        sta z:rB
        ; 8673 STB ,U
        lda z:rB
        sta (rU)

; DIP 설정이 "추가 목숨 한 번만"이면 이미 받은 플레이어는 컨티뉴 뒤에 다시 받지 못한다(관찰: 점수 40500, 목숨 없음).
        ; 8675 CLR <<7,U ; 버그: U가 2만큼 움직였으므로 1082 / 108E 를 지우는데, 이곳은 읽는 곳 없음. "보너스 지급됨" 플래그는 1080 / 108C 에 있다(b0:715B 는 오프셋 5로 지운다),
        ldy #7
        cla
        sta (rU),y
        ; 8677 RTS
        rts

; 점수를 이전 점수로 옮기고 점수를 지운다. 입력: X = p1_score_rec 또는 p2_score_rec.
score_to_old:
        ; 8678 LDD <<4,X ; BCD 4바이트
        ldy #5
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; 867A STD ,X
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        ; 867C LDD <<6,X
        ldy #7
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; 867E STD <<2,X
        ldy #2
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; 8680 CLRA
        cla
        ; 8681 CLRB
        stz z:rB
        ; 8682 STD <<4,X
        ldy #4
        sta (rX),y
        tax
        lda z:rB
        iny
        sta (rX),y
        sax
        ; 8684 STD <<6,X
        ldy #6
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; 8686 RTS
        rts

; 점수표의 값 0을 더해 점수를 출력한다. 입력: B = 0 플레이어 1, 80 플레이어 2.
score_print:
        ; 8687 STB <tmp55
        ldx z:rB
        stx z:tmp55
        ; 8689 LDD #$0400 ; 명령 4
        stz z:rB
        lda #$04
        ; 868C ORB <tmp55
        tax
        lda z:rB
        ora z:tmp55
        sta z:rB
        sax
        ; 868E JSR cmd_add
        jsr cmd_add
        ; 8691 RTS
        rts

; 모든 물체 기록과 스프라이트 버퍼의 빈 부분을 지운다, 3FC0-3FFF 및 5B00-5FFF 는 제외.
objects_clear:
        ; 8692 LDX #p1_obj
        ldx #<(p1_obj)
        stx z:rX
        ldx #>(p1_obj)
        stx z:rX+1
        ; 8695 LDU #$0000
        stz z:rU
        stz z:rU+1
loc_8698:
        ; 8698 STU ,X++
        lda z:rU+1
        sta (rX)
        lda z:rU
        ldy #1
        sta (rX),y
        inc z:rX
        bne L264_
        inc z:rX+1
L264_:
        inc z:rX
        bne L265_
        inc z:rX+1
L265_:
        ; 869A CMPX #$1F80 ; 물체 기록의 끝
        ldx z:rX+1
        cpx #$1E
        ; 869D BCS loc_8698
        bcc loc_8698
        ; 869F LDY #hs_p1_colour ; 3300-37FF
        jsr clear_work
        rts

; 게임 변수 1090-109F 와 빈 스프라이트 RAM 5B00-5FFF 를 지운다.
game_vars_clear:
        ; 86BC LDX #rank
        ldx #<(rank)
        stx z:rX
        ldx #>(rank)
        stx z:rX+1
        ; 86BF LDD #$0010 ; A = 0, 10 바이트
        ldx #$10
        stx z:rB
        lda #$00
loc_86C2:
        ; 86C2 STA ,X+
        sta (rX)
        inc z:rX
        bne L269_
        inc z:rX+1
L269_:
        ; 86C4 DECB
        dec z:rB
        ; 86C5 BNE loc_86C2
        bne loc_86C2
        ; 86C7 LDU #$0000
        stz z:rU
        stz z:rU+1
        ; 86CA LDY #weapon_store ; 5B00-5FFF
        jsr clear_carry
        rts

; 스테이지 변수 10A0-10EF (스테이지 번호, 스크롤)를 지운다.
stage_vars_clear:
        ; 86D0 LDX #tmpa0
        ldx #<(tmpa0)
        stx z:rX
        ldx #>(tmpa0)
        stx z:rX+1
        ; 86D3 LDD #$0050 ; A = 0, 50 바이트
        ldx #$50
        stx z:rB
        lda #$00
loc_86D6:
        ; 86D6 STA ,X+
        sta (rX)
        inc z:rX
        bne L270_
        inc z:rX+1
L270_:
        ; 86D8 DECB
        dec z:rB
        ; 86D9 BNE loc_86D6
        bne loc_86D6
        ; 86DB RTS
        rts

; 게임 단계 7: 이름 입력; 시작 버튼을 누르면 바로 새 게임이 시작된다.
game_name_entry:
        ; 86DC LDD #$0000
        stz z:rB
        lda #$00
        ; 86DF STA <join_request ; 아직 아무도 참가하지 않음
        sta a:join_request
        ; 86E1 STD <p1_joined ; 둘 다 다시 시작할 수 있다
        sta z:p1_joined
        ldx z:rB
        stx z:p1_joined+1
        ; 86E3 JSR game_poll_start ; 누가 시작하면 game_step 을 지운다
        jsr game_poll_start
        ; 86E6 LDA <game_step
        lda a:game_step
        ; 86E8 BNE loc_870C ; 아무도 없음
        bne loc_870C
        ; 86EA LDD <p1_joined ; 초기화하는 동안 누가 시작했는지 보관
        ldx z:p1_joined+1
        stx z:rB
        lda z:p1_joined
        ; 86EC PSHS B,A
        ldx z:rB
        phx
        pha
        ; 86EE LDA <join_request
        lda a:join_request
        ; 86F0 PSHS A
        pha
        ; 86F2 JSR game_to_attract ; 모두 지우고 어트랙트 모드를 선택한다
        jsr game_to_attract
        ; 86F5 PULS A
        pla
        ; 86F7 STA <join_request
        sta a:join_request
        ; 86F9 PULS A,B
        pla
        plx
        stx z:rB
        ; 86FB STD <p1_joined
        sta z:p1_joined
        ldx z:rB
        stx z:p1_joined+1
        ; 86FD LDA #$01 ; 크레디트를 쓴 게임
        lda #$01
        ; 86FF STA <game_running
        sta a:game_running
        ; 8701 LDD #$0200 ; main_mode 2 = 게임
        stz z:rB
        lda #$02
        ; 8704 STA <main_mode
        sta a:main_mode
        ; 8706 CLRA
        cla
        ; 8707 STD <attract_step ; attract_step 및 game_step
        sta a:attract_step
        ldx z:rB
        stx a:attract_step+1
        ; 8709 STD <sub_step ; sub_step 및 sub_step2, 모두 0
        sta a:sub_step
        ldx z:rB
        stx a:sub_step+1
        ; 870B RTS
        rts
loc_870C:
        ; 870C CLRA  ; 이름 입력을 계속한다
        cla
        ; 870D STA IO_BANKSWITCH
        jsr setbank
        ; 8710 LDA <sub_step
        lda a:sub_step
        ; 8712 LSLA
        asl a
        ; 8713 LDY #name_entry_table
        ldx #<(name_entry_table)
        stx z:rY
        ldx #>(name_entry_table)
        stx z:rY+1
        ; 8717 JMP [A,Y]
        tax
        jmp (T_8717,x)

; 이름 입력, sub_step 0.
name_entry_begin:
        ; 8725 LDA K1_SPRITES0+$399 ; 항상 0이라 기다리는 일이 없다: 3399 는 첫 적 생성기의 필드(33A0 - 7)이며 지우기 루프만 쓴다
        lda a:continue_digit_timer+$07
        ; 8728 BNE loc_8734
        bne loc_8734
        ; 872A JSR palette_load_attract ; 순위의 팔레트
        jsr palette_load_attract
        ; 872D JSR objects_clear
        jsr objects_clear
        ; 8730 INC <sub_step
        inc a:sub_step
        ; 8732 CLR <sub_step2
        stz a:sub_step2
loc_8734:
        ; 8734 RTS
        rts

; 이름 입력, sub_step 1: 자신의 변수 3300-331E 와 화면을 지운다.
name_entry_clear:
        ; 8735 LDY #hs_p1_colour
        ldx #<(hs_p1_colour)
        stx z:rY
        ldx #>(hs_p1_colour)
        stx z:rY+1
        ; 8739 LDD #$001F ; A = 0, 1F 바이트
        ldx #$1F
        stx z:rB
        lda #$00
loc_873C:
        ; 873C STA ,Y+
        sta (rY)
        inc z:rY
        bne L271_
        inc z:rY+1
L271_:
        ; 873E DECB
        dec z:rB
        ; 873F BNE loc_873C
        bne loc_873C
        ; 8741 INC <clear_busy
        inc z:clear_busy
        ; 8743 INC <sub_step
        inc a:sub_step
        ; 8745 JSR scroll_distance_reset ; 스크롤 위치 0
        jsr scroll_distance_reset
        ; 8748 LDD #$0000 ; 명령 0: 화면 지우기, 색 0
        stz z:rB
        lda #$00
        ; 874B JMP cmd_add
        jmp cmd_add

; 게임 끝: 무음, 모두 지우기, 어트랙트 모드의 타이틀로.
game_to_attract:
        ; 874E LDB #$00 ; 소리 0: 무음
        stz z:rB
        ; 8750 JSR sound_request
        jsr far_s_sound_request
        ; 8753 JSR objects_clear
        jsr objects_clear
        ; 8756 JSR stage_vars_clear
        jsr stage_vars_clear
        ; 8759 JSR game_vars_clear
        jsr game_vars_clear
        ; 875C CLR <game_running ; 더는 크레디트를 쓴 게임이 아님
        stz a:game_running
        ; 875E CLR <players_active
        stz a:players_active
        ; 8760 CLR <join_request
        stz a:join_request
        ; 8762 LDA <shadow_coin
        lda z:shadow_coin
        ; 8764 ORA #$40 ; 코인 출력의 b6: 게임 끝부터 attract_init 까지 켜짐. 이 기판에서는 효과 없음: 래치 9D 는 b0-b5만 받는다(회로도; b2 = 커넥터 핀 END, 설정되는 일 없음). references/schematic_facts.md 참고
        ora #$40
        ; 8766 STA <shadow_coin
        sta z:shadow_coin
        ; 8768 STA >IO_COIN_COUNTER
        ; 876B LDA #$01 ; main_mode 1, attract_step 1 = 타이틀
        lda #$01
        ; 876D STA <main_mode
        sta a:main_mode
        ; 876F STA <attract_step
        sta a:attract_step
        ; 8771 CLR <game_step
        stz a:game_step
        ; 8773 CLR <sub_step
        stz a:sub_step
        ; 8775 CLR <sub_step2
        stz a:sub_step2
        ; 8777 RTS
        rts
