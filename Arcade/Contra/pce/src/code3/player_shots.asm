; CODE3: 아케이드 코드 940D - 960B 를 옮긴 것(원본: src/main/player_shots.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 배리어 물체 셋을 만든다, b6:6248. 입력: Y = X+$60.
player_barrier_start:
        ; 940D LDA #$06
        lda #$06
        ; 940F STA IO_BANKSWITCH
        jsr setbank
        ; 9412 JMP orbit_start
        jmp far_s_orbit_start

; 목숨 하나를 뺀다. 남은 것이 없으면: 플레이어가 게임에서 빠지고, 다른 쪽도 없으면 게임 오버.
dying_next_life:
        ; 95A3 LDA room_time_up
        lda a:room_time_up
        ; 95A6 BEQ loc_95AB ; 통로 시간이 끝났었다
        beq loc_95AB
        ; 95A8 JSR base_timer_start ; 초읽기를 다시 시작
        jsr base_timer_start
loc_95AB:
        ; 95AB LDB <<-$0D,X
        tax
        clc
        lda z:rX
        adc #<(-13)
        sta z:rP
        lda z:rX+1
        adc #>(-13)
        sta z:rP+1
        txa
        lda (rP)
        sta z:rB
        ; 95AD LSLB
        asl z:rB
        ; 95AE LDU #lives_ptrs
        ldx #<(lives_ptrs)
        stx z:rU
        ldx #>(lives_ptrs)
        stx z:rU+1
        ; 95B1 LDU B,U
        ldy z:rB
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        ; 95B3 LDA #$99 ; BCD: 1을 뺀다
        lda #$99
        ; 95B5 ADDA ,U
        sed
        clc
        adc (rU)
        cld
        ; 95B7 DAA
        ; 95B8 STA ,U
        sta (rU)
        tax
        ; 95BA BNE loc_95E5 ; 목숨이 남음
        bne loc_95E5
        ; 95BC LDU #lives_other_ptrs
        ldx #<(lives_other_ptrs)
        stx z:rU
        ldx #>(lives_other_ptrs)
        stx z:rU+1
        ; 95BF LDU B,U
        ldy z:rB
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        ; 95C1 LDA ,U
        lda (rU)
        ; 95C3 BNE loc_95CE ; 다른 플레이어에게 아직 목숨이 있다
        bne loc_95CE
        ; 95C5 INCA  ; 게임 오버
        inc a
        ; 95C6 STA <all_players_out
        sta z:all_players_out
        ; 95C8 CLR <players_active
        stz a:players_active
        ; 95CA CLR <continue_request ; 진행 중인 게임에서 컨티뉴할 수 있는 사람이 없다
        stz z:continue_request
        ; 95CC BRA loc_95D6
        bra loc_95D6
loc_95CE:
        ; 95CE LDA <<-$0D,X
        tax
        clc
        lda z:rX
        adc #<(-13)
        sta z:rP
        lda z:rX+1
        adc #>(-13)
        sta z:rP+1
        txa
        lda (rP)
        ; 95D0 INCA
        inc a
        ; 95D1 COMA  ; 이 플레이어를 뺀 마스크
        eor #$FF
        ; 95D2 ANDA <players_active
        and a:players_active
        ; 95D4 STA <players_active
        sta a:players_active
loc_95D6:
        ; 95D6 PSHS X
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ; 95D8 LDD #$005F ; 기록의 $5F 바이트를 지운다
        ldx #$5F
        stx z:rB
        lda #$00
        ; 95DB LEAX <<-$10,X
        tay
        sec
        lda z:rX
        sbc #16
        sta z:rX
        bcs L303_
        dec z:rX+1
L303_:
        tya
loc_95DD:
        ; 95DD STA ,X+
        sta (rX)
        inc z:rX
        bne L304_
        inc z:rX+1
L304_:
        ; 95DF DECB
        dec z:rB
        ; 95E0 BNE loc_95DD ; 상태도 지우므로 기록이 비게 된다
        bne loc_95DD
        ; 95E2 PULS X
        plx
        stx z:rX+1
        plx
        stx z:rX
        ; 95E4 RTS
        rts
loc_95E5:
        ; 95E5 PSHS X
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ; 95E7 BSR player_lives_draw ; 새 숫자를 표시
        jsr player_lives_draw
        ; 95E9 PULS X
        plx
        stx z:rX+1
        plx
        stx z:rX
        ; 95EB LDB <<-$0D,X
        tax
        clc
        lda z:rX
        adc #<(-13)
        sta z:rP
        lda z:rX+1
        adc #>(-13)
        sta z:rP+1
        txa
        lda (rP)
        sta z:rB
        ; 95ED INCB  ; b0 플레이어 1, b1 플레이어 2
        inc z:rB
        ; 95EE STB <join_request
        ldx z:rB
        stx a:join_request
        ; 95F0 PSHS X
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ; 95F2 JSR join_players ; 시작 위치에 새 기록
        jsr far_s_join_players
        ; 95F5 PULS X
        plx
        stx z:rX+1
        plx
        stx z:rX
        ; 95F7 RTS
        rts

; 글자 열에 목숨 수(빼기 1)를 출력한다.
player_lives_draw:
        ; 95F8 LDA <<-$0D,X
        tax
        clc
        lda z:rX
        adc #<(-13)
        sta z:rP
        lda z:rX+1
        adc #>(-13)
        sta z:rP+1
        txa
        lda (rP)
        ; 95FA LDX #K1_TILE_B+$A4 ; 플레이어 2
        ldx #$A4
        stx z:rX
        ldx #$2C
        stx z:rX+1
        ; 95FD LDB <p2_lives
        ldx z:p2_lives
        stx z:rB
        ; 95FF TSTA
        tax
        ; 9600 BNE loc_9607
        bne loc_9607
        ; 9602 LDX #K1_TILE_B+$304 ; 플레이어 1
        ldx #$04
        stx z:rX
        ldx #$2F
        stx z:rX+1
        ; 9605 LDB <p1_lives
        ldx z:p1_lives
        stx z:rB
loc_9607:
        ; 9607 CLRA
        cla
        ; 9608 STA IO_BANKSWITCH
        jsr setbank
        ; 960B JMP lives_draw_one
        jmp lives_draw_one
