; CODE1: 아케이드 코드 6728 - 6999 를 옮긴 것(원본: src/main/game_flow.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- new_game_wait: 화면이 지워지면 차례 시작으로
new_game_wait:
        ; 6728 TST <task_busy ; 아직 지우는 중인지
        ldx a:task_busy
        ; 672A BNE loc_6739 ; 아직 지우는 중
        bne loc_6739
        ; 672C JSR snd_game_start ; 사운드 3
        jsr snd_game_start
        ; 672F INC <game_state ; game_state 1
        inc a:game_state
        ; 6731 CLR <sub_state
        stz a:sub_state
        ; 6733 LDD #$3202 ; 용도 미확인 (읽는 곳이 없음)
        ldx #$02
        stx z:rB
        lda #$32
        ; 6736 STD unk_3200
        sta a:unk_3200
        ldx z:rB
        stx a:unk_3200+1
loc_6739:
        ; 6739 RTS
        rts

; ---- turn_go: 단계 번호를 정리하고 방 불러오기로
turn_go:
        ; 6773 INC <game_state ; game_state 2
        inc a:game_state
        ; 6775 CLR <sub_state
        stz a:sub_state
        ; 6777 CLR <sub_state2
        stz a:sub_state2
        ; 6779 RTS
        rts

; ---- room_wait_music: 표시 시간이 지나면 방의 음악을 튼다
room_wait_music:
        ; 67C5 DEC <wait_timer ; 표시 시간
        dec a:wait_timer
        ; 67C7 BNE loc_67CD ; 아직 표시 중
        bne loc_67CD
        ; 67C9 BSR play_room_music ; 음악 시작
        jsr play_room_music
        ; 67CB INC <sub_state
        inc a:sub_state
loc_67CD:
        ; 67CD RTS
        rts

; ---- play_room_music: 소리를 멈추고 현재 방의 음악을 요청한다
play_room_music:
        ; 67CE JSR snd_stop ; 사운드 0 = 정지
        jsr snd_stop
        ; 67D1 LDB <stage ; 방 번호로
        ldx a:stage
        stx z:rB
        ; 67D3 LSLB
        asl z:rB
        ; 67D4 LDY #room_music_tbl ; 음악 요청 루틴 표
        ldx #<(room_music_tbl)
        stx z:rY
        ldx #>(room_music_tbl)
        stx z:rY+1
        ; 67D8 JSR [B,Y] ; 해당 방의 음악
        ldx z:rB
        jsr JT_67D8
        ; 67DA RTS
        rts

; ---- room_finish: 배경이 완성되면 물건을 놓고 방의 영역 표를 고른다
room_finish:
        ; 6800 TST <task_busy ; 배경을 다 그릴 때까지
        ldx a:task_busy
        ; 6802 BNE loc_6828 ; 아직 그리는 중
        bne loc_6828
        ; 6804 JSR draw_hearts ; 모을 물건 표시
        jsr draw_hearts
        ; 6807 LDU #zone_list_tbl ; 방별 영역 표
        ldx #<(zone_list_tbl)
        stx z:rU
        ldx #>(zone_list_tbl)
        stx z:rU+1
        ; 680A LDA <stage ; 방 번호 x 2
        lda a:stage
        ; 680C LSLA
        asl a
        ; 680D LDU A,U
        tay
        tax
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        sax
        ; 680F STU <zone_ptr ; 기본 영역 표
        ldx z:rU
        stx a:zone_ptr+1
        ldx z:rU+1
        stx a:zone_ptr
        ; 6811 CMPA #$08 ; 방 4인가
        cmp #$08
        ; 6813 BNE loc_681D ; 다른 방은 그대로
        bne loc_681D
        ; 6815 LDB <loops_done ; 방 4는 첫 바퀴가 아니면
        ldx a:loops_done
        stx z:rB
        ; 6817 BEQ loc_681D ; 첫 바퀴면 그대로
        beq loc_681D
        ; 6819 LEAU <<4,U ; 다른 영역 표를 쓴다 (4바이트 뒤)
        tay
        clc
        lda z:rU
        adc #4
        sta z:rU
        bcc L82_
        inc z:rU+1
L82_:
        tya
        ; 681B STU <zone_ptr
        ldx z:rU
        stx a:zone_ptr+1
        ldx z:rU+1
        stx a:zone_ptr
loc_681D:
        ; 681D LDU #zone_func_tbl ; 방별 영역 검사 루틴
        ldx #<(zone_func_tbl)
        stx z:rU
        ldx #>(zone_func_tbl)
        stx z:rU+1
        ; 6820 LDU A,U
        tay
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        ; 6822 STU <zone_func ; 이동할 때 이 루틴으로 검사한다
        ldx z:rU
        stx a:zone_func+1
        ldx z:rU+1
        stx a:zone_func
        ; 6824 INC <game_state ; game_state 3
        inc a:game_state
        ; 6826 CLR <sub_state
        stz a:sub_state
loc_6828:
        ; 6828 RTS
        rts

; ---- on_player_caught: 주인공이 잡혔다($29B2가 0이 아님). 잡힘 처리로 넘긴다 ($9B86에서 호출)
on_player_caught:
        ; 686F LDA <stage ; 방 0에서만
        lda a:stage
        ; 6871 BNE loc_687A ; 다른 방은 확인하지 않는다
        bne loc_687A
        ; 6873 LDA obj11_on ; obj11이 함께 있었으면
        lda a:obj11_on
        ; 6876 BEQ loc_687A
        beq loc_687A
        ; 6878 STA <obj11_joined ; 다시 시작할 때도 함께 배치한다
        sta a:obj11_joined
loc_687A:
        ; 687A LDA #$06 ; game_state 6
        lda #$06
        ; 687C STA <game_state
        sta a:game_state
        ; 687E CLR <sub_state
        stz a:sub_state
        ; 6880 CLR <sub_state2
        stz a:sub_state2
        ; 6882 CLR <retry_flag ; 다시 시작할 때 START 표시부터 하게 한다
        stz a:retry_flag
        ; 6884 CLR fall_timer ; 잡힘 동작을 처음부터
        stz a:fall_timer
        ; 6887 JSR snd_caught ; 사운드 8
        jsr snd_caught
        ; 688A LDD #$2030 ; 쓰러지는 소리까지 32프레임
        ldx #$30
        stx z:rB
        lda #$20
        ; 688D STA <wait_timer
        sta a:wait_timer
        ; 688F STB <chase_delay ; 다시 시작한 뒤 추격 시작까지 48프레임
        ldx z:rB
        stx a:chase_delay
        ; 6891 RTS
        rts

; ---- change_begin: 방 안의 표시를 지우고 난이도를 올린다
; 복도(방 1, 3)로 나갈 때는 오르지 않고, 그 밖의 방에 들어갈 때마다 1씩 오른다.
change_begin:
        ; 68A1 LDD #$0000 ; 지울 값
        stz z:rB
        lda #$00
        ; 68A4 STD pickup_match ; 물건 계수
        sta a:pickup_match
        ldx z:rB
        stx a:pickup_match+1
        ; 68A7 STD letter_vram ; 글자 쓰기 위치
        sta a:letter_vram
        ldx z:rB
        stx a:letter_vram+1
        ; 68AA STA letter_started
        sta a:letter_started
        ; 68AD STA clear_bonus_tick ; 모으기 보너스 계수
        sta a:clear_bonus_tick
        ; 68B0 STA clear_snd_done ; 모으기 완료 소리도 다시 낼 수 있게
        sta a:clear_snd_done
        ; 68B3 STA items_placed ; 물건 타일을 다시 놓게 한다
        sta a:items_placed
        ; 68B6 STA hall_items_placed ; 복도 물건도 다시 놓게 한다
        sta a:hall_items_placed
        ; 68B9 STA exit_open ; 아직 나갈 수 없다
        sta a:exit_open
        ; 68BC LDA <stage ; 새 방 번호
        lda a:stage
        ; 68BE CMPA #$01 ; 방 1(복도)
        cmp #$01
        ; 68C0 BEQ loc_68D9 ; 복도면 난이도를 올리지 않는다
        beq loc_68D9
        ; 68C2 CMPA #$03 ; 방 3(복도)
        cmp #$03
        ; 68C4 BEQ loc_68D9 ; 복도면 난이도를 올리지 않는다
        beq loc_68D9
        ; 68C6 LDB <round_level ; 방에 들어갈 때마다 어려워진다
        ldx a:round_level
        stx z:rB
        ; 68C8 INCB
        inc z:rB
        ; 68C9 CMPB #$1F ; 최대 31
        ldx z:rB
        cpx #$1F
        ; 68CB BLS loc_68CF
        bcc loc_68CF
        beq loc_68CF
        ; 68CD LDB #$1F
        ldx #$1F
        stx z:rB
loc_68CF:
        ; 68CF STB <round_level ; 새 난이도
        ldx z:rB
        stx a:round_level
        ; 68D1 STB <chase_level ; 현재 적용 값도 함께
        ldx z:rB
        stx a:chase_level
        ; 68D3 CMPA #$07 ; 방 7은 마지막 연출이라 소리가 다르다
        cmp #$07
        ; 68D5 BNE loc_68D9 ; 방 7이 아니면 보통 소리
        bne loc_68D9
        ; 68D7 BRA loc_68E3 ; 방 이동 소리를 내지 않는다
        bra loc_68E3
loc_68D9:
        ; 68D9 JSR snd_stop ; 음악 정지
        jsr snd_stop
        ; 68DC JSR snd_room_leave ; 사운드 7: 방 이동
        jsr snd_room_leave
        ; 68DF LDA <round_level ; 시간에 따라 오른 값을 버리고 기본값으로 되돌린다
        lda a:round_level
        ; 68E1 STA <chase_level
        sta a:chase_level
loc_68E3:
        ; 68E3 INC <sub_state
        inc a:sub_state
        ; 68E5 RTS
        rts

; ---- change_go: 새 방 불러오기로 넘긴다
change_go:
        ; 6991 LDA #$02 ; game_state 2
        lda #$02
        ; 6993 STA <game_state ; 방 불러오기
        sta a:game_state
        ; 6995 CLR <sub_state ; 처음 단계부터
        stz a:sub_state
        ; 6997 CLR <sub_state2
        stz a:sub_state2
        ; 6999 RTS
        rts
