; CODE2: 아케이드 코드 8E6B - 917E 를 옮긴 것(원본: src/main/player_control.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 총 각도 +$18 을 방향 +$15 에 맞춘다: 이전 방향의 이웃이면 8프레임짜리 3단계로, 아니면 바로.
player_turn_gun:
        ; 8E6B LDA #$06
        lda #$06
        ; 8E6D STA IO_BANKSWITCH
        jsr setbank
        ; 8E70 JMP plr_aim_turn
        jmp far_s_plr_aim_turn

; 코드 1, 4, 6: 그 위에 선다. 반응은 상태에 따라 다르다.
floor_solid:
        ; 8F60 LDU #floor_solid_table
        ldx #<(floor_solid_table)
        stx z:rU
        ldx #>(floor_solid_table)
        stx z:rU+1
        ; 8F63 LDA <<-$0F,X
        tax
        clc
        lda z:rX
        adc #<(-15)
        sta z:rP
        lda z:rX+1
        adc #>(-15)
        sta z:rP+1
        txa
        lda (rP)
        ; 8F65 LSLA
        asl a
        ; 8F66 JMP [A,U]
        tax
        jmp (T_8F66,x)

; 헤엄치는 플레이어 밑의 바닥: 올라온다, 29 프레임.
player_leave_water:
        ; 8FB6 LDB #$37 ; 소리: 물
        ldx #$37
        stx z:rB
        ; 8FB8 JSR sound_request
        jsr sound_request
        ; 8FBB CLR <<-$0F,X ; 상태 0
        tax
        clc
        lda z:rX
        adc #<(-15)
        sta z:rP
        lda z:rX+1
        adc #>(-15)
        sta z:rP+1
        txa
        cla
        sta (rP)
        ; 8FBD LDA #$1D
        lda #$1D
        ; 8FBF STA <$1E,X
        ldy #30
        sta (rX),y
        ; 8FC2 LDU #player_climb_out ; 올라오는 애니메이션
        ldx #<(player_climb_out)
        stx z:rU
        ldx #>(player_climb_out)
        stx z:rU+1
        ; 8FC5 JMP script_set_body
        jmp script_set_body

; 물 위에서 상태 2(엎드림): 실행되는 일 없음, 거기서는 아무도 엎드릴 수 없다.
player_water_nop:
        ; 8FF9 RTS
        rts

; 코드 4: 움직이는 바닥. $10A6 / $10A4 = $CF90 이 찾은 물체의 속도 워드.
floor_moving:
        ; 9023 LDD <<-$0C,X
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
        ; 9025 ADDD <tmpa6 ; 좌우
        tax
        clc
        lda z:rB
        adc z:tmpa6+1
        sta z:rB
        txa
        adc z:tmpa6
        ; 9027 STD <<-$0C,X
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
        lda z:rB
        ldy #1
        sta (rP),y
        ; 9029 LDD <<-$0A,X
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
        ; 902B ADDD <tmpa4 ; 높이
        tax
        clc
        lda z:rB
        adc z:tmpa4+1
        sta z:rB
        txa
        adc z:tmpa4
        ; 902D STD <<-$0A,X
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
        ; 902F JMP floor_solid ; 그 뒤는 보통 바닥처럼
        jmp floor_solid

; 코드 6: 아래로 내려갈 수 없는 바닥.
floor_bottom:
        ; 904F LDA #$01
        lda #$01
        ; 9051 STA <$21,X
        ldy #33
        sta (rX),y
        ; 9054 JMP floor_solid
        jmp floor_solid

; bA:6000 의 표에서 플레이어, 상태, 무기에 맞는 몸통 그림. 기록 포인터: [플레이어] -> [상태] -> [무기 & 6] -> 스크립트.
player_anim_body:
        ; 9173 LDU #player_body_by_state
        ldx #<(player_body_by_state)
        stx z:rU
        ldx #>(player_body_by_state)
        stx z:rU+1
        ; 9176 JMP player_set_body
        jmp far_s_player_set_body

; 높이 $AF 아래에서 +$21 = 1, 거기 바닥에서는 아래로 내려갈 수 없다.
player_bottom_flag:
        ; 9179 LDA #$06
        lda #$06
        ; 917B STA IO_BANKSWITCH
        jsr setbank
        ; 917E JMP plr_check_low
        jmp plr_check_low
