; CODE2: 아케이드 코드 9626 - 9B51 를 옮긴 것(원본: src/main/player_corridor.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 통로 스테이지(유형 5): 플레이어는 뒤에서 본 모습; 왼쪽/오른쪽은 바닥을 따라가고, 위는 벽이 없어졌을 때 다음 방으로 간다.
player_corridor:
        ; 9626 LDA room_time_up
        lda a:room_time_up
        ; 9629 LBNE player_kill ; 시간 끝: 죽는다
        bne player_kill
        ; 962D LDA room_move_timer
        lda a:room_move_timer
        ; 9630 LBEQ corridor_normal ; 지금은 방 전환 없음
        bne *+5
        jmp corridor_normal
        ; 9634 CMPA #$01
        cmp #$01
        ; 9636 LBEQ corridor_arrive ; 전환의 마지막 프레임
        bne *+5
        jmp corridor_arrive
        ; 963A LDB <<-$0F,X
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
        sta z:rB
        ; 963C CMPB #$01 ; 공중: 점프하는 동안에도 방 전환은 계속된다
        ldx z:rB
        cpx #$01
        ; 963E BNE loc_964F
        bne loc_964F
        ; 9640 LDA room_exit_dir
        lda a:room_exit_dir
        ; 9643 CMPA #$06 ; 앞으로: 속도 유지
        cmp #$06
        ; 9645 LBEQ corridor_gravity
        bne *+5
        jmp corridor_gravity
        ; 9649 LDA room_exit_dir ; 아니면 출구 방향으로 이동
        lda a:room_exit_dir
        ; 964C JMP loc_9B15
        jmp loc_9B15
loc_964F:
        ; 964F LDA room_move_timer
        lda a:room_move_timer
        ; 9652 CMPA #$18
        cmp #$18
        ; 9654 BEQ loc_965D ; 전환의 첫 프레임
        beq loc_965D
        ; 9656 LDA <$23,X
        ldy #35
        lda (rX),y
        ; 9659 BNE loc_965D ; 점프에서 온 경우도
        bne loc_965D
        ; 965B BRA loc_9685
        jmp loc_9685
loc_965D:
        ; 965D CLR <<-$0F,X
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
        ; 965F CLR <$1E,X
        ldy #30
        cla
        sta (rX),y
        ; 9662 LDA room_exit_dir
        lda a:room_exit_dir
        ; 9665 TFR A,B
        sta z:rB
        ; 9667 ASRB
        tax
        lda z:rB
        asl a
        txa
        ror z:rB
        ; 9668 ASRB
        tax
        lda z:rB
        asl a
        txa
        ror z:rB
        ; 9669 LBCC loc_97DA ; 방향 0 또는 4: 옆으로 걷는다
        bcs *+5
        jmp loc_97DA
        ; 966D STA <<-3,X
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        sta (rP)
        ; 966F LDU #corridor_body_walk_away ; 멀어지며 걷기, 몸통
        ldx #<(corridor_body_walk_away)
        stx z:rU
        ldx #>(corridor_body_walk_away)
        stx z:rU+1
        ; 9672 JSR script_set_body
        jsr script_set_body
        ; 9675 LDU #corridor_legs_walk_away ; 멀어지며 걷기, 다리
        ldx #<(corridor_legs_walk_away)
        stx z:rU
        ldx #>(corridor_legs_walk_away)
        stx z:rU+1
        ; 9678 JSR script_set_upper
        jsr script_set_upper
        ; 967B LDD #$FF60 ; 프레임당 5/8픽셀씩 그림 위쪽으로
        ldx #$60
        stx z:rB
        lda #$FF
        ; 967E STD ,X
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        ; 9680 CLR <<-2,X
        tax
        clc
        lda z:rX
        adc #<(-2)
        sta z:rP
        lda z:rX+1
        adc #>(-2)
        sta z:rP+1
        txa
        cla
        sta (rP)
        ; 9682 CLR <<-1,X
        tax
        clc
        lda z:rX
        adc #<(-1)
        sta z:rP
        lda z:rX+1
        adc #>(-1)
        sta z:rP+1
        txa
        cla
        sta (rP)
        ; 9684 RTS
        rts
loc_9685:
        ; 9685 LDD <<-$0C,X ; 좌우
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
        ; 9687 ADDD <<-2,X
        tax
        clc
        lda z:rX
        adc #<(-2)
        sta z:rP
        lda z:rX+1
        adc #>(-2)
        sta z:rP+1
        txa
        tax
        clc
        lda z:rB
        ldy #1
        adc (rP),y
        sta z:rB
        txa
        dey
        adc (rP),y
        ; 9689 STD <<-$0C,X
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
        ; 968B LDD <<-$0A,X ; 높이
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
        ; 968D ADDD ,X
        tax
        clc
        lda z:rB
        ldy #1
        adc (rX),y
        sta z:rB
        txa
        dey
        adc (rX),y
        ; 968F STD <<-$0A,X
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
        ; 9691 LDA room_exit_dir
        lda a:room_exit_dir
        ; 9694 ANDA #$0F
        and #$0F
        ; 9696 CMPA #$06
        cmp #$06
        ; 9698 LBNE obj_animate ; 옆 출구: 쏘지 않음
        beq *+5
        jmp obj_animate
        ; 969C LDA <cur_input
        lda z:cur_input
        ; 969E ANDA #$10
        and #$10
        ; 96A0 LBNE corridor_shoot ; 걸으며 쏘기
        beq *+5
        jmp corridor_shoot
        ; 96A4 JMP obj_animate
        jmp obj_animate

; 방 전환의 끝: 플레이어를 새 방의 바닥에, $30-$B0 안에 놓는다.
corridor_arrive:
        ; 96A7 INC <$1E,X
        ldy #30
        lda (rX),y
        inc a
        sta (rX),y
        ; 96AA LDA #$B0 ; 방의 왼쪽 경계
        lda #$B0
        ; 96AC CMPA <<-$0C,X
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        cmp (rP)
        ; 96AE BLS loc_96B8 ; 너무 왼쪽
        bcc loc_96B8
        beq loc_96B8
        ; 96B0 LDA #$30 ; 방의 오른쪽 경계
        lda #$30
        ; 96B2 CMPA <<-$0C,X
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        cmp (rP)
        ; 96B4 BHI loc_96B8 ; 너무 오른쪽
        beq L305_
        bcs loc_96B8
L305_:
        ; 96B6 BRA loc_96BA
        bra loc_96BA
loc_96B8:
        ; 96B8 STA <<-$0C,X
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
loc_96BA:
        ; 96BA LDD #$C800 ; 바닥 높이 $C8
        stz z:rB
        lda #$C8
        ; 96BD STD <<-$0A,X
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
        ; 96BF JMP obj_animate
        jmp obj_animate
corridor_normal:
        ; 96C2 LDU #corridor_state_table
        ldx #<(corridor_state_table)
        stx z:rU
        ldx #>(corridor_state_table)
        stx z:rU+1
        ; 96C5 LDA <<-$0F,X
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
        ; 96C7 LSLA
        asl a
        ; 96C8 JMP [A,U]
        tax
        jmp (T_96C8,x)

; 상태 3: 닫힌 벽에 감전, $60 프레임.
corridor_st_shock:
        ; 96D2 LDA <$1E,X
        ldy #30
        lda (rX),y
        ; 96D5 LBEQ corridor_stop ; 시간 지남
        bne *+5
        jmp corridor_stop
        ; 96D9 LDA <fight_lock
        lda z:fight_lock
        ; 96DB BNE loc_96E5 ; 벽이 아직 작동 중
        bne loc_96E5
        ; 96DD CLR <<-$0F,X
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
        ; 96DF CLR <$1E,X
        ldy #30
        cla
        sta (rX),y
        ; 96E2 JMP corridor_st_stand ; 벽이 없어짐: 바로 풀려난다
        jmp corridor_st_stand
loc_96E5:
        ; 96E5 DEC <$1E,X
        ldy #30
        lda (rX),y
        dec a
        sta (rX),y
        ; 96E8 LDB #$10 ; 소리: 감전
        ldx #$10
        stx z:rB
        ; 96EA JSR sound_request
        jsr sound_request
        ; 96ED INC <<-$0C,X ; 한 픽셀씩 떨린다
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        lda (rP)
        inc a
        sta (rP)
        ; 96EF LDA <frame_count
        lda a:frame_count
        ; 96F1 ASRA
        cmp #$80
        ror a
        ; 96F2 BCS loc_96F8
        bcc *+5
        jmp obj_animate
        ; 96F4 DEC <<-$0C,X ; 홀수 프레임만
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        lda (rP)
        dec a
        sta (rP)
        ; 96F6 DEC <<-$0C,X
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        lda (rP)
        dec a
        sta (rP)
loc_96F8:
        ; 96F8 JMP obj_animate
        jmp obj_animate

; 상태 2: 엎드림.
corridor_st_lying:
        ; 96FB LDA <$1E,X
        ldy #30
        lda (rX),y
        ; 96FE BEQ loc_9713
        beq loc_9713
        ; 9700 DEC <$1E,X
        ldy #30
        lda (rX),y
        dec a
        sta (rX),y
        ; 9703 LBNE loc_9828 ; 자세 고정됨
        beq *+5
        jmp obj_animate
corridor_lie_down:
        ; 9707 LDA #$02
        lda #$02
        ; 9709 STA <<-$0F,X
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
        ; 970B STA <<-3,X
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        sta (rP)
        ; 970D JSR corridor_anim_body
        jsr far_s_corridor_anim_body
        ; 9710 JMP loc_9828
        jmp obj_animate
loc_9713:
        ; 9713 LDA <cur_input
        lda z:cur_input
        ; 9715 BITA #$07
        bit #$07
        ; 9717 BNE loc_9730 ; 왼쪽, 오른쪽 또는 위: 일어선다
        bne loc_9730
        ; 9719 BITA #$08
        bit #$08
        ; 971B LBEQ corridor_stop_fire ; 아래를 놓음: 선다
        bne *+5
        jmp corridor_stop_fire
        ; 971F LDA <cur_input
        lda z:cur_input
        ; 9721 BITA #$20
        bit #$20
        ; 9723 LBNE corridor_jump ; 점프
        beq *+5
        jmp corridor_jump
        ; 9727 ANDA #$10
        and #$10
        ; 9729 LBNE corridor_shoot ; 쏘기
        beq *+5
        jmp corridor_shoot
        ; 972D JMP loc_9828
        jmp obj_animate
loc_9730:
        ; 9730 CLR <<-$0F,X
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
        ; 9732 JMP loc_976D
        jmp loc_976D

; 멈춰 서서 위(먼 벽)를 본다.
corridor_stop:
        ; 9735 LDA #$06
        lda #$06
        ; 9737 STA <<-3,X
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        sta (rP)
        ; 9739 CLR <<-$0F,X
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
        ; 973B LDU #player_stand_back ; 뒤에서 본 그림
        ldx #<(player_stand_back)
        stx z:rU
        ldx #>(player_stand_back)
        stx z:rU+1
        ; 973E JSR script_set_body
        jsr script_set_body
        ; 9741 CLRA  ; 속도 없음
        cla
        ; 9742 CLRB
        stz z:rB
        ; 9743 STD <<-2,X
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
        ; 9745 STD ,X
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        ; 9747 RTS
        rts
corridor_stop_fire:
        ; 9748 BSR corridor_stop
        jsr corridor_stop
loc_974A:
        ; 974A LDA <cur_input
        lda z:cur_input
        ; 974C ANDA #$10
        and #$10
        ; 974E LBNE corridor_shoot ; 버튼 1: 쏘기
        beq *+5
        jmp corridor_shoot
        ; 9752 RTS
        rts

; 상태 0: 서기 또는 달리기.
corridor_st_stand:
        ; 9753 LDA <$1E,X
        ldy #30
        lda (rX),y
        ; 9756 BEQ loc_9761
        beq loc_9761
        ; 9758 DEC <$1E,X
        ldy #30
        lda (rX),y
        dec a
        sta (rX),y
        ; 975B LBNE loc_9828 ; 자세 고정됨
        beq *+5
        jmp obj_animate
        ; 975F BRA loc_976D
        bra loc_976D
loc_9761:
        ; 9761 LDD <cur_input
        ldx z:cur_input+1
        stx z:rB
        lda z:cur_input
        ; 9763 BITA #$2F
        bit #$2F
        ; 9765 BNE loc_976D ; 방향 또는 점프
        bne loc_976D
        ; 9767 ANDB #$2F
        lda z:rB
        and #$2F
        sta z:rB
        ; 9769 BEQ loc_974A ; 지금도 전에도 없음: 쏘기만
        beq loc_974A
        ; 976B BRA corridor_stop_fire
        bra corridor_stop_fire
loc_976D:
        ; 976D LDA <cur_input
        lda z:cur_input
        ; 976F BITA #$20
        bit #$20
        ; 9771 LBNE corridor_jump ; 버튼 2: 점프
        beq *+5
        jmp corridor_jump
        ; 9775 ANDA #$0F
        and #$0F
        ; 9777 LBEQ corridor_stop_fire
        beq corridor_stop_fire
        ; 977B LDU #corridor_dir_table
        ldx #<(corridor_dir_table)
        stx z:rU
        ldx #>(corridor_dir_table)
        stx z:rU+1
        ; 977E LDA A,U
        tay
        lda (rU),y
        ; 9780 CMPA #$FF
        cmp #$FF
        ; 9782 LBEQ corridor_stop_fire
        beq corridor_stop_fire
        ; 9786 CMPA #$02
        cmp #$02
        ; 9788 LBEQ corridor_lie_down ; 아래: 엎드린다
        bne *+5
        jmp corridor_lie_down
        ; 978C CMPA #$06
        cmp #$06
        ; 978E BNE corridor_side ; 왼쪽 또는 오른쪽
        beq *+5
        jmp corridor_side

; 위: 다음 방으로 걷거나, 벽에 닿는다.
corridor_up:
        ; 9790 LDB <cur_input_prev
        ldx z:cur_input_prev
        stx z:rB
        ; 9792 ANDB #$0F
        tax
        lda z:rB
        and #$0F
        sta z:rB
        sax
        ; 9794 BEQ loc_97A6 ; 새로 누름
        beq loc_97A6
        ; 9796 LDB room_move_timer
        ldx a:room_move_timer
        stx z:rB
        ; 9799 BEQ loc_97A6 ; 방 전환 없음
        beq loc_97A6
        ; 979B LDA <cur_input ; 실행되는 일 없음: 방 타이머가 돌면 $9626 은 이쪽으로 오지 않는다
        lda z:cur_input
        ; 979D ANDA #$10
        and #$10
        ; 979F LBNE corridor_shoot
        beq *+5
        jmp corridor_shoot
        ; 97A3 JMP obj_animate
        jmp obj_animate
loc_97A6:
        ; 97A6 CMPA <<-3,X ; 이미 그렇다
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        cmp (rP)
        ; 97A8 BEQ loc_97AC
        beq loc_97AC
        ; 97AA STA <<-3,X
        php
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        sta (rP)
        plp
loc_97AC:
        ; 97AC LDA <fight_lock
        lda z:fight_lock
        ; 97AE BNE loc_97BB ; 벽이 닫힘: 감전
        bne loc_97BB
        ; 97B0 LDA p1_state
        lda a:p1_state
        ; 97B3 ORA p2_state
        ora a:p2_state
        ; 97B6 BMI loc_97CF ; 한 플레이어가 죽는 중: 기다린다
        bmi loc_97CF
        ; 97B8 JMP corridor_exit ; 방 전환을 요청
        jmp corridor_exit
loc_97BB:
        ; 97BB LDA #$03
        lda #$03
        ; 97BD STA <<-$0F,X ; 상태 3
        php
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
        plp
        ; 97BF LDA #$60 ; 96프레임
        lda #$60
        ; 97C1 STA <$1E,X
        ldy #30
        sta (rX),y
        ; 97C4 LDB #$10 ; 소리: 감전
        ldx #$10
        stx z:rB
        ; 97C6 JSR sound_request
        rol a
        eor #1
        ror a
        jsr sound_request
        ; 97C9 LDU #player_shock ; 감전 애니메이션
        ldx #<(player_shock)
        stx z:rU
        ldx #>(player_shock)
        stx z:rU+1
        ; 97CC JSR script_set_body
        jsr script_set_body
loc_97CF:
        ; 97CF RTS
        rts
corridor_side:
        ; 97D0 LDB <cur_input_prev
        ldx z:cur_input_prev
        stx z:rB
        ; 97D2 ANDB #$0F
        tax
        lda z:rB
        and #$0F
        sta z:rB
        sax
        ; 97D4 BEQ loc_97DA
        beq loc_97DA
        ; 97D6 CMPA <<-3,X
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        cmp (rP)
        ; 97D8 BEQ loc_97E5 ; 그대로
        beq loc_97E5
loc_97DA:
        ; 97DA STA <<-3,X
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        sta (rP)
        ; 97DC JSR corridor_anim_body ; 몸통, 달리기
        jsr far_s_corridor_anim_body
        ; 97DF LDU #player_legs_run ; 다리, 달리기
        ldx #<(player_legs_run)
        stx z:rU
        ldx #>(player_legs_run)
        stx z:rU+1
        ; 97E2 JSR script_set_upper
        jsr script_set_upper
loc_97E5:
        ; 97E5 LDU #corridor_run_speed
        ldx #<(corridor_run_speed)
        stx z:rU
        ldx #>(corridor_run_speed)
        stx z:rU+1
        ; 97E8 LDA <<-3,X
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
        ; 97EA BMI loc_97EE ; 왼쪽을 봄: 첫 워드
        bmi loc_97EE
        ; 97EC LEAU <<2,U
        inc z:rU
        bne L306_
        inc z:rU+1
L306_:
        inc z:rU
        bne L307_
        inc z:rU+1
L307_:
loc_97EE:
        ; 97EE LDD ,U
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; 97F0 STD <<-2,X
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
        ; 97F2 CLRA
        cla
        ; 97F3 CLRB
        stz z:rB
        ; 97F4 STD ,X ; 상하 속도 없음
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        ; 97F6 LDA <cur_input
        lda z:cur_input
        ; 97F8 ANDA #$10
        and #$10
        ; 97FA LBNE corridor_shoot
        beq *+5
        jmp corridor_shoot
        ; 97FE BRA corridor_move
        bra corridor_move

; 버튼 1을 눌렀지만 쏘지 못한 경우의 계속.
corridor_no_shot:
        ; 9814 LDA <<-$0F,X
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
        ; 9816 CMPA #$01
        cmp #$01
        ; 9818 LBEQ corridor_move ; 공중: 이동
        beq corridor_move
        ; 981C CMPA #$02
        cmp #$02
        ; 981E BEQ loc_9828 ; 엎드림
        bne *+5
        jmp obj_animate
        ; 9820 LDA <cur_input
        lda z:cur_input
        ; 9822 ANDA #$0F
        and #$0F
        ; 9824 LBNE corridor_move ; 방향을 누르고 있음: 이동
        bne corridor_move
loc_9828:
        ; 9828 JMP obj_animate
        jmp obj_animate

; 방 안에서 이동한다; 옆 경계에 닿으면 옆방을 요청한다.
corridor_move:
        ; 982B LDA room_move_timer
        lda a:room_move_timer
        ; 982E BNE loc_9828 ; 방 전환: 이동은 $9685 에서 한다
        beq *+5
        jmp obj_animate
loc_9830:
        ; 9830 LDD <<-2,X
        tax
        clc
        lda z:rX
        adc #<(-2)
        sta z:rP
        lda z:rX+1
        adc #>(-2)
        sta z:rP+1
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
        tax
        ora z:rB
        sax
        ; 9832 BEQ loc_9838 ; 좌우 속도 없음
        beq loc_9838
        ; 9834 ADDD <<-$0C,X
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        tax
        clc
        lda z:rB
        ldy #1
        adc (rP),y
        sta z:rB
        txa
        dey
        adc (rP),y
        ; 9836 BSR corridor_move_side
        jsr corridor_move_side
loc_9838:
        ; 9838 LDD ,X
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        tax
        ora z:rB
        sax
        ; 983A BEQ loc_9840 ; 상하 속도 없음
        bne *+5
        jmp obj_animate
        ; 983C ADDD <<-$0A,X
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        tax
        clc
        lda z:rB
        ldy #1
        adc (rP),y
        sta z:rB
        txa
        dey
        adc (rP),y
        ; 983E BSR corridor_move_height
        jsr corridor_move_height
loc_9840:
        ; 9840 JMP obj_animate
        jmp obj_animate
corridor_move_side:
        ; 9843 CMPA #$2F
        cmp #$2F
        ; 9845 BLS loc_984E ; 오른쪽 경계
        bcs *+5
        jmp corridor_exit
        bne *+5
        jmp corridor_exit
        ; 9847 CMPA #$B1
        cmp #$B1
        ; 9849 BHI loc_984E ; 왼쪽 경계
        beq L308_
        bcc *+5
        jmp corridor_exit
L308_:
        ; 984B STD <<-$0C,X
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
        ; 984D RTS
        rts
corridor_move_height:
        ; 9850 CMPA #$C8
        cmp #$C8
        ; 9852 BHI loc_9857 ; 바닥 높이
        beq L309_
        bcs loc_9857
L309_:
        ; 9854 STD <<-$0A,X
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
        ; 9856 RTS
        rts
loc_9857:
        ; 9857 LDB #$05 ; 소리: 착지
        ldx #$05
        stx z:rB
        ; 9859 JSR sound_request
        rol a
        eor #1
        ror a
        jsr sound_request
        ; 985C CLR <<-$0F,X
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
        ; 985E CLR <$23,X
        ldy #35
        cla
        sta (rX),y
        ; 9861 LDA #$01
        lda #$01
        ; 9863 STA <$1E,X ; 한 프레임 고정
        ldy #30
        sta (rX),y
        ; 9866 LDD #$C800 ; 정확히 바닥 위
        stz z:rB
        lda #$C8
        ; 9869 STD <<-$0A,X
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
        ; 986B JSR corridor_stop_fire
        jsr corridor_stop_fire
        ; 986E RTS
        rts

; 플레이어가 보는 방향에 방이 있는지 묻고 출구를 저장한다. 입력: X. 방 전환은 b6:6114 에서 시작된다.
corridor_exit:
        ; 986F LDU #heading_ptrs
        ldx #<(heading_ptrs)
        stx z:rU
        ldx #>(heading_ptrs)
        stx z:rU+1
        ; 9872 LDA <maze_dir ; 방의 방향
        lda z:maze_dir
        ; 9874 LSLA
        asl a
        ; 9875 LDU A,U
        tay
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        ; 9877 LDA <<-3,X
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
        ; 9879 ANDA #$06 ; 방향 0, 2, 4, 6 -> 0-3
        and #$06
        ; 987B LSRA
        lsr a
        ; 987C LDA A,U ; 맵 방향
        tay
        lda (rU),y
        ; 987E JSR maze_dir_blocked ; 캐리 = 거기에 방 없음(맵 코드 3 미만)
        jsr far_s_maze_dir_blocked
        ; 9881 BCC corridor_exit_ok
        bcc corridor_exit_ok
        ; 9883 LDA <<-3,X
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
        ; 9885 CMPA #$06
        cmp #$06
        ; 9887 LBEQ corridor_stop_fire ; 위: 멈춰 선다
        bne *+5
        jmp corridor_stop_fire
        ; 988B RTS
        rts
corridor_exit_ok:
        ; 988C STA room_exit_heading ; 다음 방의 방향
        sta a:room_exit_heading
        ; 988F LDA <<-3,X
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
        ; 9891 STA room_exit_dir ; 플레이어가 이쪽으로 걷는다; 0이 아니면 전환이 시작된다
        sta a:room_exit_dir
        ; 9894 RTS
        rts

; 점프: 프레임당 위로 3픽셀, 옆으로 1.5픽셀.
corridor_jump:
        ; 98AD LDU #corridor_jump_speed
        ldx #<(corridor_jump_speed)
        stx z:rU
        ldx #>(corridor_jump_speed)
        stx z:rU+1
        ; 98B0 LDA <cur_input
        lda z:cur_input
        ; 98B2 ANDA #$03
        and #$03
        ; 98B4 LSLA  ; 왼쪽 / 오른쪽 비트 x 2
        asl a
        ; 98B5 LDD A,U
        tay
        lda (rU),y
        tax
        iny
        lda (rU),y
        sta z:rB
        txa
        ; 98B7 STD <<-2,X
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
        ; 98B9 LDD #$FD00 ; 위로 속도, -3.0
        stz z:rB
        lda #$FD
        ; 98BC STD ,X
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        ; 98BE LDA <cur_input
        lda z:cur_input
        ; 98C0 ANDA #$0F
        and #$0F
        ; 98C2 BEQ loc_98D9 ; 방향 없음
        beq loc_98D9
        ; 98C4 LDU #corridor_dir_table
        ldx #<(corridor_dir_table)
        stx z:rU
        ldx #>(corridor_dir_table)
        stx z:rU+1
        ; 98C7 LDA A,U
        tay
        lda (rU),y
        ; 98C9 CMPA #$FF
        cmp #$FF
        ; 98CB BEQ loc_98D9
        beq loc_98D9
        ; 98CD CMPA #$06 ; 위: 향한 쪽 비트를 유지
        cmp #$06
        ; 98CF BNE loc_98D7
        bne loc_98D7
        ; 98D1 LDB <<-3,X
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
        ; 98D3 BPL loc_98D7
        bpl loc_98D7
        ; 98D5 LDA #$86 ; 왼쪽을 본 채로 위와 점프를 함께: 드묾, 플레이에서 관찰 안 됨
        lda #$86
loc_98D7:
        ; 98D7 STA <<-3,X
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        sta (rP)
loc_98D9:
        ; 98D9 LDA #$01 ; 상태 1
        lda #$01
        ; 98DB STA <<-$0F,X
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
        ; 98DD JSR corridor_anim_body
        jsr far_s_corridor_anim_body
        ; 98E0 JMP corridor_move
        jmp corridor_move

; 통로 스테이지의 버튼 1. 한 번 누르면 한 발; 기관총만 4프레임마다 반복한다.
corridor_shoot:
        ; 98F1 LDA <cur_input_prev
        lda z:cur_input_prev
        ; 98F3 ANDA #$10
        and #$10
        ; 98F5 BEQ loc_9909 ; 새로 누름
        beq loc_9909
        ; 98F7 LDA <<5,X
        ldy #5
        lda (rX),y
        ; 98F9 ANDA #$1F
        and #$1F
        ; 98FB CMPA #$04 ; 기관총
        cmp #$04
        ; 98FD LBNE corridor_no_shot
        beq *+5
        jmp corridor_no_shot
        ; 9901 LDA <frame_count
        lda a:frame_count
        ; 9903 ANDA #$03
        and #$03
        ; 9905 LBNE corridor_no_shot ; 4프레임마다
        beq *+5
        jmp corridor_no_shot
loc_9909:
        ; 9909 LDY #corridor_shot_ptrs
        ldx #<(corridor_shot_ptrs)
        stx z:rY
        ldx #>(corridor_shot_ptrs)
        stx z:rY+1
        ; 990D LDA <<-$0D,X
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
        ; 990F LSLA  ; 플레이어 번호 x 2
        asl a
        ; 9910 LDY A,Y
        tay
        lda (rY),y
        sta z:rT
        iny
        lda (rY),y
        sta z:rY
        lda z:rT
        sta z:rY+1
        ; 9913 LDA <<5,X ; 무기
        ldy #5
        lda (rX),y
        ; 9915 BITA #$02
        bit #$02
        ; 9917 LBNE corridor_shoot_laser ; 레이저 또는 스프레드
        beq *+5
        jmp corridor_shoot_laser
        ; 991B CLR <tmp54
        stz z:tmp54
        clc
corridor_find_shot:
        ; 991D LDA <<-$10,Y
        php
        tax
        clc
        lda z:rY
        adc #<(-16)
        sta z:rP
        lda z:rY+1
        adc #>(-16)
        sta z:rP+1
        txa
        lda (rP)
        jsr merge_carry
        ; 991F BPL loc_9933 ; 빈 기록
        bpl loc_9933
        ; 9921 LEAY <$18,Y
        tay
        clc
        lda z:rY
        adc #24
        sta z:rY
        bcc L310_
        inc z:rY+1
L310_:
        tya
        ; 9924 INC <tmp54
        inc z:tmp54
        ; 9926 LDA <tmp54
        lda z:tmp54
        ; 9928 CMPA #$09 ; 플레이어마다 탄 9개
        cmp #$09
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; 992A BNE corridor_find_shot
        bne corridor_find_shot
        ; 992C JMP corridor_no_shot ; 빈 것 없음
        jmp corridor_no_shot
loc_9933:
        ; 9933 LDA <<5,X
        ldy #5
        lda (rX),y
        ; 9935 BITA #$10
        bit #$10
        ; 9937 BNE corridor_shoot_fire ; 파이어
        beq *+5
        jmp corridor_shoot_fire
        ; 9939 ANDA #$04
        and #$04
        ; 993B BNE loc_994B ; 기관총
        bne loc_994B
        ; 993D PSHS Y
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ; 993F LDB #$0E ; 소리: 소총
        ldx #$0E
        stx z:rB
        ; 9941 JSR sound_request
        jsr sound_request
        ; 9944 PULS Y
        plx
        stx z:rY+1
        plx
        stx z:rY
        ; 9946 LDU #rifle_pictures
        ldx #<(rifle_pictures)
        stx z:rU
        ldx #>(rifle_pictures)
        stx z:rU+1
        ; 9949 BRA loc_9957
        bra loc_9957
loc_994B:
        ; 994B PSHS Y
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ; 994D LDB #$11 ; 소리: 기관총
        ldx #$11
        stx z:rB
        ; 994F JSR sound_request
        jsr sound_request
        ; 9952 PULS Y
        plx
        stx z:rY+1
        plx
        stx z:rY
        ; 9954 LDU #machine_gun_pictures
        ldx #<(machine_gun_pictures)
        stx z:rU
        ldx #>(machine_gun_pictures)
        stx z:rU+1
loc_9957:
        ; 9957 LDA <<-$0F,X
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
        ; 9959 LSLA  ; 상태 0-2
        asl a
        ; 995A LDD A,U
        tay
        lda (rU),y
        tax
        iny
        lda (rU),y
        sta z:rB
        txa
        ; 995C STD <<-8,Y ; 그림 코드와 색
        tax
        clc
        lda z:rY
        adc #<(-8)
        sta z:rP
        lda z:rY+1
        adc #>(-8)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
        ; 995E LDD #$800C ; +3 속성 $80, +4 애니메이션 없는 한 장 그림
        ldx #$0C
        stx z:rB
        lda #$80
        ; 9961 STD <<3,Y
        ldy #3
        sta (rY),y
        lda z:rB
        iny
        sta (rY),y
        ; 9963 JMP corridor_shot_done
        jmp corridor_shot_done

; 파이어: 비행 경로 둘레를 도는 탄.
corridor_shoot_fire:
        ; 9972 CLRA
        cla
        ; 9973 LDB <<-$0F,X
        tax
        clc
        lda z:rX
        adc #<(-15)
        sta z:rP
        lda z:rX+1
        adc #>(-15)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sta z:rB
        sax
        ; 9975 CMPB #$02
        ldx z:rB
        cpx #$02
        ; 9977 BEQ loc_997B ; 엎드림: 원이 위상 0에서 시작, 아니면 3
        beq loc_997B
        ; 9979 LDA #$03
        lda #$03
loc_997B:
        ; 997B STA <<2,Y
        ldy #2
        sta (rY),y
        ; 997D PSHS Y
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ; 997F LDB #$12 ; 소리: 파이어
        ldx #$12
        stx z:rB
        ; 9981 JSR sound_request
        rol a
        eor #1
        ror a
        jsr sound_request
        ; 9984 PULS Y
        plx
        stx z:rY+1
        plx
        stx z:rY
        ; 9986 LDD #$3F01 ; 그림 코드와 색
        ldx #$01
        stx z:rB
        lda #$3F
        ; 9989 STD <<-8,Y
        tax
        clc
        lda z:rY
        adc #<(-8)
        sta z:rP
        lda z:rY+1
        adc #>(-8)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
        ; 998B LDD #$800C
        ldx #$0C
        stx z:rB
        lda #$80
        ; 998E STD <<3,Y
        ldy #3
        sta (rY),y
        lda z:rB
        iny
        sta (rY),y
        ; 9990 JSR corridor_shot_init ; 주인, 목표, 속도
        jsr far_s_corridor_shot_init
        ; 9993 LDA #$06
        lda #$06
        ; 9995 STA IO_BANKSWITCH
        jsr setbank
        ; 9998 JSR shot_far_start ; 시작 위치
        jsr far_s_shot_far_start
        ; 999B LDU #K2_SPRITES1+$310 ; 중심 목록, 플레이어마다 $24 바이트
        ldx #<(demo_p2_delay+$02)
        stx z:rU
        ldx #>(demo_p2_delay+$02)
        stx z:rU+1
        ; 999E LDA <<-$0D,X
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
        ; 99A0 BEQ loc_99A5
        beq loc_99A5
        ; 99A2 LEAU <$24,U
        tay
        clc
        lda z:rU
        adc #36
        sta z:rU
        bcc L311_
        inc z:rU+1
L311_:
        tya
loc_99A5:
        ; 99A5 LDA <tmp54 ; 탄 번호 x 4
        lda z:tmp54
        ; 99A7 LSLA
        asl a
        ; 99A8 LSLA
        asl a
        ; 99A9 LEAU A,U
        clx
        tay
        bpl L312_
        dex
L312_:
        clc
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        ; 99AB LDD <<-$0C,Y ; 시작 위치가 첫 중심이다
        tax
        clc
        lda z:rY
        adc #<(-12)
        sta z:rP
        lda z:rY+1
        adc #>(-12)
        sta z:rP+1
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
        ; 99AD STD ,U
        sta (rU)
        lda z:rB
        ldy #1
        sta (rU),y
        ; 99AF LDD <<-$0A,Y
        tax
        clc
        lda z:rY
        adc #<(-10)
        sta z:rP
        lda z:rY+1
        adc #>(-10)
        sta z:rP+1
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
        ; 99B1 STD <<2,U
        ldy #2
        sta (rU),y
        lda z:rB
        iny
        sta (rU),y
        ; 99B3 JMP corridor_shot_pose
        jmp corridor_shot_pose
corridor_shoot_laser:
        ; 99B6 ANDA #$08
        and #$08
        ; 99B8 BNE corridor_shoot_spread ; 스프레드
        beq *+5
        jmp corridor_shoot_spread
        ; 99BA LDB #$09 ; 기록 9개
        ldx #$09
        stx z:rB
        ; 99BC STY <tmp56
        ldx z:rY
        stx z:tmp56+1
        ldx z:rY+1
        stx z:tmp56
loc_99BF:
        ; 99BF CLR <<-$10,Y ; 새 레이저는 이전 탄을 없앤다
        tax
        clc
        lda z:rY
        adc #<(-16)
        sta z:rP
        lda z:rY+1
        adc #>(-16)
        sta z:rP+1
        txa
        cla
        sta (rP)
        clc
        ; 99C1 LEAY <$18,Y
        php
        tay
        clc
        lda z:rY
        adc #24
        sta z:rY
        bcc L313_
        inc z:rY+1
L313_:
        tya
        plp
        ; 99C4 DECB
        dec z:rB
        ; 99C5 BNE loc_99BF
        bne loc_99BF
        ; 99C7 LDY <tmp56
        ldx z:tmp56+1
        stx z:rY
        ldx z:tmp56
        stx z:rY+1
        ; 99CA LDA #$10 ; 16 단계 빔, $9213 참고
        lda #$10
        ; 99CC STA <<2,Y
        ldy #2
        sta (rY),y
        ; 99CE PSHS Y
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ; 99D0 LDB #$10 ; 소리: 레이저
        ldx #$10
        stx z:rB
        ; 99D2 JSR sound_request
        jsr sound_request
        ; 99D5 PULS Y
        plx
        stx z:rY+1
        plx
        stx z:rY
        ; 99D7 LDA <<-$0C,X ; 빔은 방 안의 위치에 따라 비스듬히 그려진다
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        lda (rP)
        ; 99D9 LDU #laser_slant_table
        ldx #<(laser_slant_table)
        stx z:rU
        ldx #>(laser_slant_table)
        stx z:rU+1
        ; 99DC SUBA #$1C ; $28 기준, 16 픽셀 폭의 열 단위
        sec
        sbc #$1C
        ; 99DE SUBA #$0C
        sec
        sbc #$0C
        ; 99E0 LSRA
        lsr a
        ; 99E1 LSRA
        lsr a
        ; 99E2 LSRA
        lsr a
        ; 99E3 LSRA
        lsr a
        ; 99E4 LDA A,U
        tay
        lda (rU),y
        ; 99E6 STA <<-3,Y ; 그림 번호와 뒤집기 비트
        tax
        clc
        lda z:rY
        adc #<(-3)
        sta z:rP
        lda z:rY+1
        adc #>(-3)
        sta z:rP+1
        txa
        sta (rP)
        ; 99E8 PSHS Y,X
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ; 99EA TFR Y,X
        ldx z:rY
        stx z:rX
        ldx z:rY+1
        stx z:rX+1
        ; 99EC LDU #cpshot_laser_pics ; 레이저 그림, 통로
        ldx #<(cpshot_laser_pics)
        stx z:rU
        ldx #>(cpshot_laser_pics)
        stx z:rU+1
        ; 99EF JSR script_set_by_dir
        jsr script_set_by_dir
        ; 99F2 PULS X,Y
        plx
        stx z:rX+1
        plx
        stx z:rX
        ; 99F4 JSR corridor_shot_init
        jsr far_s_corridor_shot_init
        ; 99F7 LDA #$06
        lda #$06
        ; 99F9 STA IO_BANKSWITCH
        jsr setbank
        ; 99FC JSR shot_far_start
        jsr far_s_shot_far_start
        ; 99FF LDA <<-$0C,Y ; 다음 마디들의 위치, 속도
        tax
        clc
        lda z:rY
        adc #<(-12)
        sta z:rP
        lda z:rY+1
        adc #>(-12)
        sta z:rP+1
        txa
        lda (rP)
        ; 9A01 LDB <<-$0A,Y
        tax
        clc
        lda z:rY
        adc #<(-10)
        sta z:rP
        lda z:rY+1
        adc #>(-10)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sta z:rB
        sax
        ; 9A03 STD <$30,X ; 시작 위치
        ldy #48
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; 9A06 LDD <<-2,Y
        tax
        clc
        lda z:rY
        adc #<(-2)
        sta z:rP
        lda z:rY+1
        adc #>(-2)
        sta z:rP+1
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
        ; 9A08 STD <$42,X ; 속도
        ldy #66
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; 9A0B LDD ,Y
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        ; 9A0D STD <$44,X
        ldy #68
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; 9A10 JMP corridor_shot_pose
        jmp corridor_shot_pose

; 스프레드: 빈 기록에 최대 5발, 조준점은 탄 번호로 정한다(b6:652D).
corridor_shoot_spread:
        ; 9A1C LDD #$0509 ; 탄 5발, 기록 9개
        ldx #$09
        stx z:rB
        lda #$05
        ; 9A1F STD <tmp55
        sta z:tmp55
        ldx z:rB
        stx z:tmp55+1
        ; 9A21 PSHS Y
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ; 9A23 LDB #$13 ; 소리: 스프레드
        ldx #$13
        stx z:rB
        ; 9A25 JSR sound_request
        jsr sound_request
        ; 9A28 PULS Y
        plx
        stx z:rY+1
        plx
        stx z:rY
loc_9A2A:
        ; 9A2A LDA <<-$10,Y
        tax
        clc
        lda z:rY
        adc #<(-16)
        sta z:rP
        lda z:rY+1
        adc #>(-16)
        sta z:rP+1
        txa
        lda (rP)
        ; 9A2C BMI loc_9A49 ; 쓰고 있는 기록
        bmi loc_9A49
        ; 9A2E PSHS Y,X
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ; 9A30 TFR Y,X
        ldx z:rY
        stx z:rX
        ldx z:rY+1
        stx z:rX+1
        ; 9A32 LDU #pshot_spread_script ; 커지는 탄 애니메이션
        ldx #<(pshot_spread_script)
        stx z:rU
        ldx #>(pshot_spread_script)
        stx z:rU+1
        ; 9A35 JSR script_set
        jsr script_set
        ; 9A38 PULS X,Y
        plx
        stx z:rX+1
        plx
        stx z:rX
        plx
        stx z:rY+1
        plx
        stx z:rY
        ; 9A3A JSR corridor_shot_init ; 이 탄의 조준점으로 향하는 속도
        jsr far_s_corridor_shot_init
        ; 9A3D LDA #$06
        lda #$06
        ; 9A3F STA IO_BANKSWITCH
        jsr setbank
        ; 9A42 JSR shot_far_start
        jsr far_s_shot_far_start
        ; 9A45 DEC <tmp55
        dec z:tmp55
        ; 9A47 BEQ loc_9A52 ; 5발을 모두 만듦
        beq corridor_shot_pose
loc_9A49:
        ; 9A49 LEAY <$18,Y
        tay
        clc
        lda z:rY
        adc #24
        sta z:rY
        bcc L314_
        inc z:rY+1
L314_:
        tya
        ; 9A4C DEC <tmp56
        dec z:tmp56
        ; 9A4E BEQ loc_9A52 ; 남은 기록 없음
        beq corridor_shot_pose
        ; 9A50 BRA loc_9A2A
        bra loc_9A2A
corridor_shot_done:
        ; 9AA0 JSR corridor_shot_init
        jsr far_s_corridor_shot_init
        ; 9AA3 LDA #$06
        lda #$06
        ; 9AA5 STA IO_BANKSWITCH
        jsr setbank
        ; 9AA8 JSR shot_far_start ; 시작 위치
        jsr far_s_shot_far_start

; 탄 생성됨: 상태별로 짧은 사격 자세.
corridor_shot_pose:
        ; 9AAB LDA room_move_timer
        lda a:room_move_timer
        ; 9AAE LBNE corridor_move ; 다음 방으로 걷는 중: 자세 없음
        beq *+5
        jmp corridor_move
        ; 9AB2 LDA #$06 ; 6프레임, 기관총은 3
        lda #$06
        ; 9AB4 LDB <<5,X
        tax
        ldy #5
        lda (rX),y
        sta z:rB
        sax
        ; 9AB6 ANDB #$04 ; 기관총
        tax
        lda z:rB
        and #$04
        sta z:rB
        sax
        ; 9AB8 BEQ loc_9ABC
        beq loc_9ABC
        ; 9ABA LDA #$03
        lda #$03
loc_9ABC:
        ; 9ABC STA <$1E,X
        ldy #30
        sta (rX),y
        ; 9ABF LDU #corridor_pose_table ; 상태별 사격 그림
        ldx #<(corridor_pose_table)
        stx z:rU
        ldx #>(corridor_pose_table)
        stx z:rU+1
        ; 9AC2 LDA <<-$0F,X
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
        ; 9AC4 LSLA
        asl a
        ; 9AC5 JMP [A,U] ; 워드 표가 이어진다
        tax
        jmp (T_9AC5,x)

; 상태 1: 점프 중.
corridor_st_air:
        ; 9AF8 LDA <cur_input
        lda z:cur_input
        ; 9AFA ANDA #$0F
        and #$0F
        ; 9AFC BEQ corridor_gravity ; 방향 없음: 속도 유지
        bne *+5
        jmp corridor_gravity
        ; 9AFE LDU #corridor_dir_table
        ldx #<(corridor_dir_table)
        stx z:rU
        ldx #>(corridor_dir_table)
        stx z:rU+1
        ; 9B01 LDA A,U
        tay
        lda (rU),y
        ; 9B03 CMPA #$FF
        cmp #$FF
        ; 9B05 BEQ corridor_gravity
        bne *+5
        jmp corridor_gravity
        ; 9B07 CMPA #$02
        cmp #$02
        ; 9B09 BEQ corridor_gravity ; 위와 아래는 속도를 바꾸지 않는다
        bne *+5
        jmp corridor_gravity
        ; 9B0B CMPA #$06
        cmp #$06
        ; 9B0D BEQ corridor_gravity
        bne *+5
        jmp corridor_gravity
        ; 9B0F LDB <cur_input_prev
        ldx z:cur_input_prev
        stx z:rB
        ; 9B11 ANDB #$0F
        tax
        lda z:rB
        and #$0F
        sta z:rB
        sax
        ; 9B13 BEQ loc_9B19 ; 새로 누름
        beq loc_9B19
loc_9B15:
        ; 9B15 CMPA <<-3,X
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        cmp (rP)
        ; 9B17 BEQ loc_9B1B
        beq loc_9B1B
loc_9B19:
        ; 9B19 STA <<-3,X
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        sta (rP)
loc_9B1B:
        ; 9B1B LDU #corridor_run_speed
        ldx #<(corridor_run_speed)
        stx z:rU
        ldx #>(corridor_run_speed)
        stx z:rU+1
        ; 9B1E LDA <<-3,X ; 왼쪽: 첫 워드, 아니면 둘째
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
        ; 9B20 BMI loc_9B24
        bmi loc_9B24
        ; 9B22 LEAU <<2,U
        inc z:rU
        bne L315_
        inc z:rU+1
L315_:
        inc z:rU
        bne L316_
        inc z:rU+1
L316_:
loc_9B24:
        ; 9B24 LDD ,U
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; 9B26 STD <<-2,X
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
corridor_gravity:
        ; 9B28 LDD ,X
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; 9B2A ADDD #$0020 ; 프레임당 1/8 픽셀
        tax
        clc
        lda z:rB
        adc #$20
        sta z:rB
        txa
        adc #$00
        ; 9B2D STD ,X
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        ; 9B2F LDA room_move_timer
        lda a:room_move_timer
        ; 9B32 BNE loc_9B3F ; 방 전환 진행 중
        bne loc_9B3F
        ; 9B34 LDA <cur_input
        lda z:cur_input
        ; 9B36 ANDA #$10
        and #$10
        ; 9B38 LBNE corridor_shoot ; 버튼 1: 쏘기
        beq *+5
        jmp corridor_shoot
        ; 9B3C JMP loc_9830
        jmp loc_9830
loc_9B3F:
        ; 9B3F LDD <<-$0C,X ; 좌우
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
        ; 9B41 ADDD <<-2,X
        tax
        clc
        lda z:rX
        adc #<(-2)
        sta z:rP
        lda z:rX+1
        adc #>(-2)
        sta z:rP+1
        txa
        tax
        clc
        lda z:rB
        ldy #1
        adc (rP),y
        sta z:rB
        txa
        dey
        adc (rP),y
        ; 9B43 STD <<-$0C,X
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
        ; 9B45 LDD <<-$0A,X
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
        ; 9B47 CMPA #$C8
        cmp #$C8
        ; 9B49 LBHI loc_9857 ; 바닥에 닿음
        beq L317_
        bcc *+5
        jmp loc_9857
L317_:
        ; 9B4D ADDD ,X ; 높이
        tax
        clc
        lda z:rB
        ldy #1
        adc (rX),y
        sta z:rB
        txa
        dey
        adc (rX),y
        ; 9B4F STD <<-$0A,X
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
        ; 9B51 JMP obj_animate
        jmp obj_animate
