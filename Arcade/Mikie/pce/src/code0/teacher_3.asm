; CODE0: 아케이드 코드 A738 - A8F4 를 옮긴 것(원본: src/main/teacher.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- room0_teacher: 단계 0. 선생님 한 프레임
; 속도를 정하고, 물건 던지기와 학생들의 애니메이션을 처리한 뒤 teacher_mode에 따라 움직인다.
room0_teacher:
        ; A738 JSR set_teacher_speed ; 추적 중인지에 따라 속도를 정한다
        jsr set_teacher_speed
        ; A73B JSR update_throw ; 물건 던지기
        jsr update_throw
        ; A73E JSR step_students ; 학생 9명의 애니메이션
        jsr step_students
        ; A741 LDX #obj1_ix ; 다시 선생님
        ldx #<(obj1_ix)
        stx z:rX
        ldx #>(obj1_ix)
        stx z:rX+1
        ; A744 LDA <<-$0F,X ; 선생님의 상태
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
        ; A746 CMPA #$0A ; 상태 $0A = 쓰러져 있음
        cmp #$0A
        ; A748 LBEQ enemy_down ; 일어날 때까지 쓰러진 처리만
        bne *+5
        jmp enemy_down
        ; A74C LDA throwing ; 물건을 던지는 중인가
        lda a:throwing
        ; A74F BNE teacher_ret ; 던지는 동안은 멈춘다
        bne teacher_ret
        ; A751 LDA <$12,X ; 얼굴을 마주쳐 멈칫한 상태(비트 0)
        ldy #18
        lda (rX),y
        ; A754 BITA #$01
        bit #$01
        ; A756 BNE teacher_ret ; 멈칫한 동안은 움직이지 않는다
        bne teacher_ret
        ; A758 LDU #room0_mode_tbl ; 0 칠판, 1 추적, 2 돌아감
        ldx #<(room0_mode_tbl)
        stx z:rU
        ldx #>(room0_mode_tbl)
        stx z:rU+1
        ; A75B LDA teacher_mode
        lda a:teacher_mode
        ; A75E LSLA
        asl a
        ; A75F JMP [A,U] ; $F110 표로
        tax
        jmp (T_A75F,x)

; ---- teacher_at_board: teacher_mode 0. 주인공이 자리에서 일어났는지 살핀다
; 주인공이 앉아 있지 않으면 64프레임에 한 번 추적을 시작한다. 그 밖에는 teacher_step의 행동을 한다.
teacher_at_board:
        ; A761 LDA obj0_flags ; 주인공의 비트 0 = 자리에 앉아 있음($800F에서 켜진다)
        lda a:obj0_flags
        ; A764 ANDA #$01
        and #$01
        ; A766 BNE teacher_step_go ; 앉아 있으면 하던 일을 계속
        bne teacher_step_go
        ; A768 LDA <frame_lo ; 64프레임에 한 번만 알아챈다
        lda a:frame_lo
        ; A76A ANDA #$3F
        and #$3F
        ; A76C BNE teacher_step_go ; 아직 모른다
        bne teacher_step_go
        ; A76E CLR sub1_on ; 머리 위의 표시를 지운다
        stz a:sub1_on
        ; A771 LDA #$02 ; 곧바로 방향을 다시 고르게 한다
        lda #$02
        ; A773 STA <<-$0D,X
        tax
        clc
        lda z:rX
        adc #<(-13)
        sta z:rP
        lda z:rX+1
        adc #>(-13)
        sta z:rP+1
        txa
        sta (rP)
        ; A775 INC teacher_mode ; 추적 시작
        inc a:teacher_mode
teacher_ret:
        ; A778 RTS
        rts
teacher_step_go:
        ; A779 LDU #room0_idle_tbl ; 0 칠판, 1 다가가기, 2 서 있기, 3 돌아가기
        ldx #<(room0_idle_tbl)
        stx z:rU
        ldx #>(room0_idle_tbl)
        stx z:rU+1
        ; A77C LDA teacher_step
        lda a:teacher_step
        ; A77F LSLA  ; 포인터 하나가 2바이트
        asl a
        ; A780 JMP [A,U] ; $F116 표로
        tax
        jmp (T_A780,x)

; ---- teacher_chase: teacher_mode 1. 돌아다니는 주인공을 쫓아간다
teacher_chase:
        ; A8C4 LDA obj0_flags ; 주인공이 다시 앉았는가
        lda a:obj0_flags
        ; A8C7 ANDA #$01
        and #$01
        ; A8C9 BEQ chase_step ; 아직 서 있다
        beq chase_step
        ; A8CB INC teacher_mode ; 앉으면 추적을 그만두고 칠판으로
        inc a:teacher_mode
        ; A8CE LDA #$02 ; 곧 방향을 다시 고른다
        lda #$02
        ; A8D0 STA <<-$0D,X ; 2프레임 뒤 방향을 고른다
        tax
        clc
        lda z:rX
        adc #<(-13)
        sta z:rP
        lda z:rX+1
        adc #>(-13)
        sta z:rP+1
        txa
        sta (rP)
        ; A8D2 RTS
        rts
chase_step:
        ; A8D3 DEC <<-$0D,X ; 방향을 고를 때까지 남은 프레임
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
        dec a
        sta (rP)
        ; A8D5 LBNE move_same_dir ; 그동안은 같은 방향으로 걷는다
        beq *+5
        jmp move_same_dir
        ; A8D9 LDA #$06 ; 6프레임마다 방향을 고른다
        lda #$06
        ; A8DB STA <<-$0D,X
        tax
        clc
        lda z:rX
        adc #<(-13)
        sta z:rP
        lda z:rX+1
        adc #>(-13)
        sta z:rP+1
        txa
        sta (rP)
        ; A8DD LDA <<-3,X ; 원래 방향을 보존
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
        ; A8DF PSHS A
        pha
        ; A8E1 LDA obj0_x ; 목표 = 주인공의 자리
        lda a:obj0_x
        ; A8E4 LDB obj0_y
        ldx a:obj0_y
        stx z:rB
        ; A8E7 STD <chase_x
        sta a:chase_x
        ldx z:rB
        stx a:chase_x+1
        ; A8E9 JSR aim_target ; 목표의 방향을 구한다
        jsr aim_target
        ; A8EC JSR choose_dir ; 막힌 곳을 피해 갈 방향을 고른다
        jsr far_s_choose_dir
        ; A8EF PULS A
        pla
        ; A8F1 JSR move_new_dir ; 방향을 바꾸고 걷는다
        jsr move_new_dir
        ; A8F4 RTS
        rts
