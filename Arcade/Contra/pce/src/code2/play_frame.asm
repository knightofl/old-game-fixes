; CODE2: 아케이드 코드 8778 - 89C0 를 옮긴 것(원본: src/main/play_frame.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 플레이어 X의 입력을 cur_input / cur_input_prev 로 가져온다; 데모에서는 스크립트에서. 뱅크 6을 선택한 상태로 $9D7F 에서 호출된다.
player_get_input:
        ; 8778 TST <game_running ; 실제 게임인가?
        ldx a:game_running
        ; 877A BEQ loc_878D
        beq loc_878D
        ; 877C LDA <<-$0D,X ; 플레이어 기록의 -0D: 0 플레이어 1, 1 플레이어 2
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
        ; 877E BNE loc_8786
        bne loc_8786
        ; 8780 LDA <p1_input ; 플레이어 1
        lda z:p1_input
        ; 8782 LDB <p1_input_prev
        ldx z:p1_input_prev
        stx z:rB
        ; 8784 BRA loc_878A
        bra loc_878A
loc_8786:
        ; 8786 LDA <p2_input ; 플레이어 2
        lda z:p2_input
        ; 8788 LDB <p2_input_prev
        ldx z:p2_input_prev
        stx z:rB
loc_878A:
        ; 878A STD <cur_input ; cur_input 및 cur_input_prev
        sta z:cur_input
        ldx z:rB
        stx z:cur_input+1
loc_878C:
        ; 878C RTS
        rts
loc_878D:
        ; 878D LDA <<-$0D,X ; 데모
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
        ; 878F BNE loc_87E9
        beq *+5
        jmp loc_87E9
        ; 8791 LDA <demo_no_p2 ; 항상 0, demo_no_p2 참고
        lda a:demo_no_p2
        ; 8793 BNE loc_87C6
        bne loc_87C6
        ; 8795 LDD demo_p2_delay ; 플레이어 2의 등장까지 센다
        ldx a:demo_p2_delay+1
        stx z:rB
        lda a:demo_p2_delay
        tax
        ora z:rB
        sax
        ; 8798 BEQ loc_87C6 ; 이미 참가함
        beq loc_87C6
        ; 879A CMPD #$0001 ; 마지막 프레임: 이제 플레이어 2가 참가
        cmp #$00
        bne L272_
        ldx z:rB
        cpx #$01
L272_:
        ; 879E BNE loc_87C0
        bne loc_87C0
        ; 87A0 CLRA  ; 아래에서 읽는 스크립트는 뱅크 6에 있는데 여기는 뱅크 0. 해는 없다: 플레이어 2는 호출 302 에 등장하고, 스크립트 1은 호출 280 다음에 355 에서 읽는다
        cla
        ; 87A1 STA IO_BANKSWITCH
        jsr setbank
        ; 87A4 LDA <players_active
        lda a:players_active
        ; 87A6 ORA #$02 ; b1 = 플레이어 2
        ora #$02
        ; 87A8 STA <players_active
        sta a:players_active
        ; 87AA PSHS X
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ; 87AC LDX #p2_obj ; 기록의 중간이 아닌 시작
        ldx #<(p2_obj)
        stx z:rX
        ldx #>(p2_obj)
        stx z:rX+1
        ; 87AF LDA #$01 ; 플레이어 번호 1
        lda #$01
        ; 87B1 STA <<3,X
        ldy #3
        sta (rX),y
        ; 87B3 JSR player_record_init ; 기록을 준비
        jsr far_s_player_record_init
        ; 87B6 LDD #player_body_by_state_p2_air_w0_loop ; $886D 와 같은 값
        ldx #<(player_body_by_state_p2_air_w0_loop)
        stx z:rB
        lda #>(player_body_by_state_p2_air_w0_loop)
        ; 87B9 STD <<$0A,X
        ldy #10
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; 87BB PULS X
        plx
        stx z:rX+1
        plx
        stx z:rX
        ; 87BD LDD demo_p2_delay
        ldx a:demo_p2_delay+1
        stx z:rB
        lda a:demo_p2_delay
loc_87C0:
        ; 87C0 SUBD #$0001
        tax
        sec
        lda z:rB
        sbc #$01
        sta z:rB
        txa
        sbc #$00
        ; 87C3 STD demo_p2_delay
        sta a:demo_p2_delay
        ldx z:rB
        stx a:demo_p2_delay+1
loc_87C6:
        ; 87C6 BSR demo_p1_step ; 플레이어 1 스크립트의 다음 단계
        jsr demo_p1_step
        ; 87C8 LDA <demo_p1_input
        lda z:demo_p1_input
        ; 87CA LDB <demo_p1_input_prev
        ldx z:demo_p1_input_prev
        stx z:rB
        ; 87CC STD <cur_input ; 스크립트에서 온 조이스틱 비트
        sta z:cur_input
        ldx z:rB
        stx z:cur_input+1
        ; 87CE RTS
        rts

; 플레이어 1의 입력 스크립트: 입력, 프레임 수의 쌍. 프레임 수 = 0이면 플레이어를 죽여 데모를 끝낸다.
demo_p1_step:
        ; 87CF LDA <demo_p1_input
        lda z:demo_p1_input
        ; 87D1 STA <demo_p1_input_prev
        sta z:demo_p1_input_prev
        ; 87D3 LDU <demo_p1_script
        ldx z:demo_p1_script+1
        stx z:rU
        ldx z:demo_p1_script
        stx z:rU+1
        ; 87D5 DEC <demo_p1_timer ; 이 입력의 프레임이 남았나?
        dec z:demo_p1_timer
        ; 87D7 BNE loc_878C
        beq *+5
        jmp loc_878C
        ; 87D9 LDD ,U++ ; 다음 쌍, 뱅크 6
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L273_
        inc z:rU+1
L273_:
        inc z:rU
        bne L274_
        inc z:rU+1
L274_:
        ; 87DB STA <demo_p1_input
        sta z:demo_p1_input
        ; 87DD STB <demo_p1_timer
        ldx z:rB
        stx z:demo_p1_timer
        ; 87DF BNE loc_87E6 ; 끝이 아님
        bne loc_87E6
        ; 87E1 LDD #$FF00 ; 상태 FF(죽는 중), 단계 0. 도달하지 않음: 플레이어 1은 스크립트가 끝나기 약 50 프레임 전에 죽는다
        stz z:rB
        lda #$FF
        ; 87E4 STD <<-$0F,X
        tax
        clc
        lda z:rX
        adc #<(-15)
        sta z:rP
        lda z:rX+1
        adc #>(-15)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
loc_87E6:
        ; 87E6 STU <demo_p1_script
        ldx z:rU
        stx z:demo_p1_script+1
        ldx z:rU+1
        stx z:demo_p1_script
        ; 87E8 RTS
        rts
loc_87E9:
        ; 87E9 BSR demo_p2_step ; 플레이어 2
        jsr demo_p2_step
        ; 87EB LDA <demo_p2_input
        lda a:demo_p2_input
        ; 87ED LDB <demo_p2_input_prev
        ldx a:demo_p2_input_prev
        stx z:rB
        ; 87EF STD <cur_input
        sta z:cur_input
        ldx z:rB
        stx z:cur_input+1
        ; 87F1 RTS
        rts

; 플레이어 2의 입력 스크립트. 같은 쌍이지만 끝 표시는 검사하지 않는다.
demo_p2_step:
        ; 87F2 LDA <demo_p2_input
        lda a:demo_p2_input
        ; 87F4 STA <demo_p2_input_prev
        sta a:demo_p2_input_prev
        ; 87F6 LDU <demo_p2_script
        ldx a:demo_p2_script+1
        stx z:rU
        ldx a:demo_p2_script
        stx z:rU+1
        ; 87F8 DEC <demo_p2_timer ; 이 입력의 프레임이 남았나?
        dec a:demo_p2_timer
        ; 87FA BNE loc_878C
        beq *+5
        jmp loc_878C
        ; 87FC LDD ,U++ ; 다음 쌍, 뱅크 6
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L275_
        inc z:rU+1
L275_:
        inc z:rU
        bne L276_
        inc z:rU+1
L276_:
        ; 87FE STA <demo_p2_input
        sta a:demo_p2_input
        ; 8800 STB <demo_p2_timer ; 0이면 256 프레임이 된다
        ldx z:rB
        stx a:demo_p2_timer
        ; 8802 STU <demo_p2_script
        ldx z:rU
        stx a:demo_p2_script+1
        ldx z:rU+1
        stx a:demo_p2_script
        ; 8804 RTS
        rts

; 소리 B를 요청한다. 어트랙트 모드에서는 데모 소리가 켜져 있을 때만; 서비스 모드에서는 항상.
sound_request:
        ; 89A3 LDA <dsw3_inv
        lda z:dsw3_inv
        ; 89A5 BITA #$04 ; DSW3 b2 = 서비스 모드
        bit #$04
        ; 89A7 BNE sound_enqueue
        bne sound_enqueue
        ; 89A9 TST <demo_sound_on ; 데모 소리
        ldx z:demo_sound_on
        ; 89AB BNE sound_enqueue
        bne sound_enqueue
        ; 89AD TST <game_running
        ldx a:game_running
        ; 89AF BEQ loc_89C0 ; 어트랙트 모드: 무음
        beq loc_89C0

; 조건 없이 소리 B를 큐에 넣는다. U 변경.
sound_enqueue:
        ; 89B1 LDU <snd_q_write
        ldx a:snd_q_write+1
        stx z:rU
        ldx a:snd_q_write
        stx z:rU+1
        ; 89B3 STB ,U+
        tax
        lda z:rB
        sta (rU)
        sax
        inc z:rU
        bne L284_
        inc z:rU+1
L284_:
        ; 89B5 CMPU #$11EF ; 마지막 바이트는 11EF 에 있다
        ldx z:rU+1
        cpx #$11
        bne L285_
        ldx z:rU
        cpx #$EF
L285_:
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; 89B9 BLS loc_89BE
        bcs loc_89BE
        beq loc_89BE
        ; 89BB LDU #snd_queue ; 처음으로 돌아감
        ldx #<(snd_queue)
        stx z:rU
        ldx #>(snd_queue)
        stx z:rU+1
loc_89BE:
        ; 89BE STU <snd_q_write
        ldx z:rU
        stx a:snd_q_write+1
        ldx z:rU+1
        stx a:snd_q_write
loc_89C0:
        ; 89C0 RTS
        rts
