; CODE5: 아케이드 코드 E7E0 - E9C4 를 옮긴 것(원본: src/main/enemy_types_3.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 유형 2E, 상태 1: 시작 속도. 공통 부분은 E7E9.
homing_2e_aim:
        ; E7E0 JSR target_nearest_player
        jsr far_s_target_nearest_player
        ; E7E3 JSR aim_at_target ; 플레이어로 향하는 방향
        jsr far_s_aim_at_target
        ; E7E6 LDU #speeds_2_25px ; 2.25픽셀 속도, 아래에서 반으로 줄인다
        ldx #<(speeds_2_25px)
        stx z:rU
        ldx #>(speeds_2_25px)
        stx z:rU+1

; 입력: U = 속도 표. 플레이어 쪽으로 그 속도의 절반과, 반대 방향의 가속도로 시작한다.
homing_start:
        ; E7E9 STA <saved_a
        sta z:saved_a
        ; E7EB LDA #$0B
        lda #$0B
        ; E7ED STA IO_BANKSWITCH
        jsr setbank
        ; E7F0 LDA <saved_a
        lda z:saved_a
        ; E7F2 LDB <$18,X
        ldy #24
        lda (rX),y
        sta z:rB
        ; E7F5 LSLB  ; 방향당 4바이트
        asl z:rB
        ; E7F6 LSLB
        asl z:rB
        ; E7F7 LEAU B,U
        lda z:rB
        clx
        tay
        bpl L700_
        dex
L700_:
        clc
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        ; E7F9 LDD ,U
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; E7FB ASRA  ; x 속도의 절반
        cmp #$80
        ror a
        ; E7FC RORB
        ror z:rB
        ; E7FD STD <<-2,X
        tax
        clc
        lda z:rX
        adc #<(-2)
        sta z:rP
        lda z:rX+1
        adc #>(-2)
        sta z:rP+1
        txa
        sta (rP)
        tax
        lda z:rB
        ldy #1
        sta (rP),y
        sax
        ; E7FF STA <$15,X ; 국면 0에서 이 부호를 비교한다
        ldy #21
        sta (rX),y
        ; E802 LDD <<2,U
        ldy #3
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; E804 ASRA  ; y 속도의 절반
        cmp #$80
        ror a
        ; E805 RORB
        ror z:rB
        ; E806 STD ,X
        sta (rX)
        tax
        lda z:rB
        ldy #1
        sta (rX),y
        sax
        ; E808 JSR accel_to_target ; 플레이어 쪽 가속도 ...
        jsr far_s_accel_to_target
        ; E80B LDD <<6,X
        ldy #7
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; E80D COMA  ; ... x에서 뒤집음: 감속
        eor #$FF
        ; E80E COMB
        tax
        lda z:rB
        eor #$FF
        sta z:rB
        sax
        ; E80F ADDD #$0001
        tax
        clc
        lda z:rB
        adc #$01
        sta z:rB
        txa
        adc #$00
        ; E812 STD <<6,X
        ldy #6
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; E814 LDD <$12,X
        ldy #19
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; E817 COMA  ; ... y에서도
        eor #$FF
        ; E818 COMB
        tax
        lda z:rB
        eor #$FF
        sta z:rB
        sax
        ; E819 ADDD #$0001
        tax
        clc
        lda z:rB
        adc #$01
        sta z:rB
        txa
        adc #$00
        ; E81C STD <$12,X
        ldy #18
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; E81F CLR <<-3,X
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        cla
        sta (rP)
        ; E821 LDA <<-$10,X ; 맞을 수 있고 해를 준다
        tax
        clc
        lda z:rX
        adc #<(-16)
        sta z:rP
        lda z:rX+1
        adc #>(-16)
        sta z:rP+1
        txa
        lda (rP)
        ; E823 ORA #$40
        ora #$40
        ; E825 STA <<-$10,X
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
        ; E827 INC <<-$0E,X
        tax
        clc
        lda z:rX
        adc #<(-14)
        sta z:rP
        lda z:rX+1
        adc #>(-14)
        sta z:rP+1
        txa
        lda (rP)
        inc a
        sta (rP)
        ; E829 BRA loc_E833
        jmp far_s_loc_E833

; 탄 유형 7, 상태 1: 기다린 뒤 속도를 설정한다.
eshot7_wait:
        ; E9A5 DEC <<7,X
        ldy #7
        lda (rX),y
        dec a
        sta (rX),y
        ; E9A7 BNE loc_E9BC
        bne loc_E9BC
        ; E9A9 LDU #eshot7_speeds
        ldx #<(eshot7_speeds)
        stx z:rU
        ldx #>(eshot7_speeds)
        stx z:rU+1
        ; E9AC LDB <<-3,X ; 방향
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        lda (rP)
        sta z:rB
        ; E9AE LSLB
        asl z:rB
        ; E9AF LSLB
        asl z:rB
        ; E9B0 LEAU B,U
        lda z:rB
        clx
        tay
        bpl L705_
        dex
L705_:
        clc
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        ; E9B2 LDD ,U ; x 속도: 0 또는 4픽셀
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; E9B4 STD <<-2,X
        tax
        clc
        lda z:rX
        adc #<(-2)
        sta z:rP
        lda z:rX+1
        adc #>(-2)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
        ; E9B6 LDD <<2,U ; y 속도
        ldy #3
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; E9B8 STD ,X
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        ; E9BA BRA eshot7_next_state
        bra eshot7_next_state
loc_E9BC:
        ; E9BC RTS
        rts

; 탄 유형 7, 상태 0: 조각과 방향에 따른 그림.
eshot7_init:
        ; E97B STA <saved_a
        sta z:saved_a
        ; E97D LDA #$0B ; 그림 표의 뱅크
        lda #$0B
        ; E97F STA IO_BANKSWITCH
        jsr setbank
        ; E982 LDA <saved_a
        lda z:saved_a
        ; E984 LDU #eshot7_by_piece
        ldx #<(eshot7_by_piece)
        stx z:rU
        ldx #>(eshot7_by_piece)
        stx z:rU+1
        ; E987 LDB <<6,X ; 조각 번호
        tax
        ldy #6
        lda (rX),y
        sta z:rB
        sax
        ; E989 LSLB
        asl z:rB
        ; E98A LDU B,U
        ldy z:rB
        tax
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        sax
        ; E98C LDB <<-3,X ; 방향
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sta z:rB
        sax
        ; E98E LSLB
        asl z:rB
        ; E98F LEAU B,U
        php
        sta z:rT
        lda z:rB
        clx
        tay
        bpl L704_
        dex
L704_:
        clc
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        lda z:rT
        plp
        ; E991 JSR enemy_anim_start
        jsr far_s_enemy_anim_start

; 이 조각의 현재 상태 타이머를 넣고 다음 상태로 간다.
eshot7_next_state:
        ; E994 LDU #eshot7_time_ptrs
        ldx #<(eshot7_time_ptrs)
        stx z:rU
        ldx #>(eshot7_time_ptrs)
        stx z:rU+1
        ; E997 LDB <<6,X ; 조각 번호
        ldy #6
        lda (rX),y
        sta z:rB
        ; E999 LSLB
        asl z:rB
        ; E99A LDU B,U
        ldy z:rB
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        ; E99C LDB <<-$0E,X ; 항목 0-2 = 상태 1, 2, 3의 시간
        tax
        clc
        lda z:rX
        adc #<(-14)
        sta z:rP
        lda z:rX+1
        adc #>(-14)
        sta z:rP+1
        txa
        lda (rP)
        sta z:rB
        ; E99E LDA B,U
        ldy z:rB
        lda (rU),y
        ; E9A0 STA <<7,X
        ldy #7
        sta (rX),y
        ; E9A2 INC <<-$0E,X
        tax
        clc
        lda z:rX
        adc #<(-14)
        sta z:rP
        lda z:rX+1
        adc #>(-14)
        sta z:rP+1
        txa
        lda (rP)
        inc a
        sta (rP)
        ; E9A4 RTS
        rts

; 탄 유형 7, 상태 2: 타이머가 끝날 때까지 움직인다.
eshot7_move:
        ; E9BD JSR enemy_move
        jsr far_s_enemy_move
        ; E9C0 DEC <<7,X
        ldy #7
        lda (rX),y
        dec a
        sta (rX),y
        ; E9C2 BEQ eshot7_next_state ; 줄에서 제자리에 도달했다
        beq eshot7_next_state
        ; E9C4 RTS
        rts
