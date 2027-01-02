; CODE3: 아케이드 코드 A787 - AA36 를 옮긴 것(원본: src/main/teacher.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- teacher_write_move: 칠판 앞을 좌우로 오가고, 오른쪽으로 갈 때 글자를 하나씩 쓴다
; X좌표 $56-$A0 사이를 오간다. 글자는 $F11E 표의 글에서 X좌표 8픽셀마다 하나씩 나온다.
; 약 1024프레임이 지나면 글쓰기를 멈추고 주인공 자리로 간다.
teacher_write_move:
        ; A787 CLR ,X ; 위아래로는 움직이지 않는다 (Y속도 = 0)
        cla
        sta (rX)
        ; A789 CLR <<1,X ; Y속도의 하위 바이트
        ldy #1
        cla
        sta (rX),y
        ; A78B LDA <frame_lo ; 8프레임마다
        lda a:frame_lo
        ; A78D ANDA #$07
        and #$07
        ; A78F BNE loc_A794
        bne loc_A794
        ; A791 INC teacher_timer ; 칠판 앞에서 보낸 시간
        inc a:teacher_timer
loc_A794:
        ; A794 LDA teacher_timer
        lda a:teacher_timer
        ; A797 CMPA #$80 ; $80 = 1024프레임
        cmp #$80
        ; A799 BCS teacher_pace ; 아직 쓴다
        bcc teacher_pace
        ; A79B LDA #$18 ; 주인공 옆 24픽셀에 선다
        lda #$18
        ; A79D LDB obj0_x ; 주인공의 X좌표
        ldx a:obj0_x
        stx z:rB
        ; A7A0 BPL teacher_visit ; 주인공이 화면 왼쪽 반에 있으면 오른쪽에
        bpl teacher_visit
        ; A7A2 NEGA  ; 오른쪽 반이면 왼쪽에
        eor #$FF
        inc a
teacher_visit:
        ; A7A3 ADDA obj0_x
        clc
        adc a:obj0_x
        ; A7A6 LDB obj0_y ; 주인공보다
        ldx a:obj0_y
        stx z:rB
        ; A7A9 ADDB #$18 ; 24픽셀 위
        tax
        lda z:rB
        clc
        adc #$18
        sta z:rB
        sax
        ; A7AB STD teacher_dest_x ; 목적지
        sta a:teacher_dest_x
        ldx z:rB
        stx a:teacher_dest_x+1
        ; A7AE JSR set_dir_velocity ; 지금 방향에 맞는 속도로 되돌린다
        jsr far_s_set_dir_velocity
        ; A7B1 LDA #$02 ; 곧 방향을 다시 고르게 한다
        lda #$02
        ; A7B3 STA <<-$0D,X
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
        ; A7B5 CLR teacher_timer ; 시간을 처음으로
        stz a:teacher_timer
        ; A7B8 INC teacher_step ; 다가가는 단계로
        inc a:teacher_step
        ; A7BB RTS
        rts
teacher_pace:
        ; A7BC LDA <<-3,X ; 방향이 0(오른쪽)이 아니면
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
        ; A7BE LBNE teacher_pace_left ; 왼쪽으로 되돌아가는 중
        beq *+5
        jmp teacher_pace_left
        ; A7C2 LDD #$0040 ; 4프레임에 1픽셀 오른쪽으로
        ldx #$40
        stx z:rB
        lda #$00
        ; A7C5 STD <<-2,X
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
        ; A7C7 JSR move_actor ; 움직인다
        jsr move_actor
        ; A7CA LDA <<-$0C,X ; 오른쪽 끝 $A0에 왔는가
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
        ; A7CC CMPA #$A0
        cmp #$A0
        ; A7CE BCS board_write ; 아직 쓰는 구간
        bcc board_write
        ; A7D0 CLR board_wait ; 다음 왕복부터 다시 쓸 수 있다
        stz a:board_wait
        ; A7D3 LDA #$02 ; 왼쪽으로 돌아선다
        lda #$02
        ; A7D5 STA <<-3,X ; 방향 2 = 왼쪽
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
board_ret:
        ; A7D7 RTS
        rts
board_write:
        ; A7D8 LDA <<-$0C,X ; X좌표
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
        ; A7DA BITA #$07 ; X가 8의 배수일 때만 한 글자
        bit #$07
        ; A7DC BNE board_ret
        bne board_ret
        ; A7DE TST board_wait ; 이번 왕복에 쓸 줄이 끝났는가
        ldx a:board_wait
        ; A7E1 BNE board_ret
        bne board_ret
        ; A7E3 SUBA #$68 ; 글은 X = $68부터
        sec
        sbc #$68
        ; A7E5 BCS board_ret ; 아직 왼쪽
        bcc board_ret
        ; A7E7 LDU #board_text_tbl ; 칠판 글 목록
        ldx #<(board_text_tbl)
        stx z:rU
        ldx #>(board_text_tbl)
        stx z:rU+1
        ; A7EA LDB board_msg ; 지금 쓰는 글
        ldx a:board_msg
        stx z:rB
        ; A7ED LSLB
        asl z:rB
        ; A7EE LDU B,U ; 글자 자료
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
        ; A7F0 LSRA  ; (X - $68) / 8 = 몇 번째 글자
        lsr a
        ; A7F1 LSRA
        lsr a
        ; A7F2 LSRA
        lsr a
        ; A7F3 TST board_row ; 둘째 줄이면
        ldx a:board_row
        ; A7F6 BEQ board_char
        beq board_char
        ; A7F8 LEAU <<7,U ; 첫 줄 7바이트 뒤
        tay
        clc
        lda z:rU
        adc #7
        sta z:rU
        bcc L451_
        inc z:rU+1
L451_:
        tya
board_char:
        ; A7FA LDA A,U ; 이번 글자
        tay
        lda (rU),y
        ; A7FC CMPA #$FD ; $FD = 첫 줄 끝
        cmp #$FD
        ; A7FE BNE board_next_msg
        bne board_next_msg
        ; A800 INC board_row ; 둘째 줄로
        inc a:board_row
        ; A803 INC board_wait ; 다음 왕복까지 쉰다
        inc a:board_wait
        ; A806 RTS
        rts
board_next_msg:
        ; A807 CMPA #$FE ; $FE = 글 끝
        cmp #$FE
        ; A809 BNE board_wrap
        bne board_wrap
        ; A80B INC board_msg ; 다음 글로
        inc a:board_msg
        ; A80E CLR board_row ; 첫 줄부터
        stz a:board_row
        ; A811 INC board_wait ; 다음 왕복까지 쉰다
        inc a:board_wait
        ; A814 RTS
        rts
board_wrap:
        ; A815 CMPA #$FF ; $FF = 마지막 글의 끝
        cmp #$FF
        ; A817 BNE board_put
        bne board_put
        ; A819 CLR board_msg ; 첫 글로 돌아간다
        stz a:board_msg
        ; A81C CLR board_row ; 첫 줄부터
        stz a:board_row
        ; A81F INC board_wait ; 다음 왕복까지 쉰다
        inc a:board_wait
        ; A822 RTS
        rts
board_put:
        ; A823 STA <tmp_50 ; 글자를 잠시 보관
        sta a:tmp_50
        ; A825 CLRA
        cla
        ; A826 LDB <<-$0C,X ; 선생님의 X좌표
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
        lda (rP)
        sta z:rB
        sax
        ; A828 LSLB  ; X / 8 * 32 = 화면 줄 위치
        asl z:rB
        ; A829 ROLA
        rol a
        ; A82A LSLB
        asl z:rB
        ; A82B ROLA
        rol a
        ; A82C ADDD #$3C19 ; 칠판 윗줄은 19번째($19) 칸
        tax
        clc
        lda z:rB
        adc #$19
        sta z:rB
        txa
        adc #$3C
        ; A82F SUBB board_row ; 둘째 줄은 한 칸 아래
        tax
        lda z:rB
        sec
        sbc a:board_row
        sta z:rB
        sax
        ; A832 TFR D,Y
        ldx z:rB
        stx z:rY
        sta z:rY+1
        ; A834 LDA <tmp_50 ; 글자 타일
        lda a:tmp_50
        ; A836 STA ,Y ; 칠판에 쓴다
        jsr vstA_Y0
        ; A838 LDA #$E0 ; 색과 타일 뱅크: 둘째 글은 $E0
        lda #$E0
        ; A83A TST board_msg ; 둘째 글인가
        ldx a:board_msg
        ; A83D BNE board_color
        bne board_color
        ; A83F EORA #$20 ; 첫 글은 타일 비트 8을 끈 $C0
        eor #$20
board_color:
        ; A841 STA >-$400,Y ; 색 RAM
        ldx #$00
        ldy #$FC
        jsr vstA_Y
        ; A845 RTS
        rts
teacher_pace_left:
        ; A846 LDD #$FFC0 ; 4프레임에 1픽셀 왼쪽으로
        ldx #$C0
        stx z:rB
        lda #$FF
        ; A849 STD <<-2,X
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
        ; A84B JSR move_actor ; 움직인다
        jsr move_actor
        ; A84E LDA <<-$0C,X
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
        ; A850 CMPA #$56 ; 왼쪽 끝 $56에 왔는가
        cmp #$56
        ; A852 BHI board_ret ; 아직
        beq L452_
        bcc *+5
        jmp board_ret
L452_:
        ; A854 CLR <<-3,X ; 다시 오른쪽으로 쓰기 시작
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
        ; A856 RTS
        rts

; ---- move_actor: 객체 X를 속도만큼 옮기고 위쪽 스프라이트를 맞춘다
move_actor:
        ; AA22 LDD <<-$0C,X ; X좌표 += X속도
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
        ; AA24 ADDD <<-2,X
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
        ; AA26 STD <<-$0C,X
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
        tax
        lda z:rB
        ldy #1
        sta (rP),y
        sax
        ; AA28 STA <$1C,X ; 위쪽 스프라이트의 X
        ldy #28
        sta (rX),y
        ; AA2B LDD <<-$0A,X ; Y좌표 += Y속도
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
        ; AA2D ADDD ,X
        tax
        clc
        lda z:rB
        ldy #1
        adc (rX),y
        sta z:rB
        txa
        dey
        adc (rX),y
        ; AA2F STD <<-$0A,X ; 새 Y좌표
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
        tax
        lda z:rB
        ldy #1
        sta (rP),y
        sax
        ; AA31 ADDA #$10 ; 위쪽 스프라이트는 16픽셀 위
        clc
        adc #$10
        ; AA33 STA <$1E,X
        ldy #30
        sta (rX),y
move_actor_ret:
        ; AA36 RTS
        rts
