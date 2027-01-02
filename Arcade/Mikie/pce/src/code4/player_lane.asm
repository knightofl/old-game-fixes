; CODE4: 아케이드 코드 8632 - 871C 를 옮긴 것(원본: src/main/player_lane.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- place_at_seat: 닿은 자리의 좌표를 찾아 obj14를 그 자리에 놓는다
; +$14가 가리키는 자리 번호(1부터)로 좌표표 $DA67을 읽는다. 이동 처리($7DB3)가 자리에 부딪혔을 때 부른다.
place_at_seat:
        ; 8632 LDA [<4,X] ; 부딪힌 자리의 번호 (1부터)
        tax
        ldy #4
        lda (rX),y
        sta z:rP+1
        iny
        lda (rX),y
        sta z:rP
        txa
        lda (rP)
        ; 8635 DECA  ; 번호는 1부터이므로 1을 뺀다
        dec a
        ; 8636 LDU #seat_pos ; 자리 좌표표 (X, Y 두 바이트씩)
        ldx #<(seat_pos)
        stx z:rU
        ldx #>(seat_pos)
        stx z:rU+1
        ; 8639 LSLA
        asl a
        ; 863A LDD A,U ; 자리의 X, Y
        tay
        lda (rU),y
        tax
        iny
        lda (rU),y
        sta z:rB
        txa
        ; 863C STA obj14_x ; 자리 그림 obj14의 위치
        sta a:obj14_x
        ; 863F STB obj14_y
        ldx z:rB
        stx a:obj14_y
        ; 8642 STD <<$0E,X ; 주인공에도 자리 좌표를 기억해 둔다
        ldy #14
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; 8644 LDA #$01
        lda #$01
        ; 8646 STA obj14_on ; obj14를 보이게 한다
        sta a:obj14_on
        ; 8649 RTS
        rts

; ---- doorway_right: 문 안에서 오른쪽으로. 문틀을 벗어나면 보통 걷기로 돌아간다
doorway_right:
        ; 869D JSR velocity_right ; 오른쪽 속도
        jsr far_s_velocity_right
        ; 86A0 LDU #door_y ; 문의 Y, 왼쪽 X, 오른쪽 X
        ldx #<(door_y)
        stx z:rU
        ldx #>(door_y)
        stx z:rU+1
        ; 86A3 LDA <<-$0A,X ; 문턱보다 안쪽(위)에 있나
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        lda (rP)
        ; 86A5 CMPA ,U
        cmp (rU)
        ; 86A7 BHI loc_86B4 ; 안쪽이면 문턱으로 되돌린다
        beq L272_
        bcs loc_86B4
L272_:
        ; 86A9 LDA <<-$0C,X ; 문의 오른쪽 끝을 지났나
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
        ; 86AB CMPA <<2,U ; 오른쪽 한계와 비교
        ldy #2
        cmp (rU),y
        ; 86AD BLS loc_86B8
        bcc loc_86B8
        beq loc_86B8
        ; 86AF CLR door_phase ; 문을 벗어났다
        stz a:door_phase
        ; 86B2 CLR <<-$0F,X ; 동작 0 = 걷기로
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
loc_86B4:
        ; 86B4 LDA ,U ; 문턱 높이에 맞춘다
        lda (rU)
        ; 86B6 STA <<-$0A,X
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
loc_86B8:
        ; 86B8 RTS
        rts

; ---- doorway_down: 문 안에서 아래로. 문턱을 내려오면 보통 걷기로 돌아간다
doorway_down:
        ; 86B9 LDD #$FF00 ; 아래로 1픽셀/프레임
        stz z:rB
        lda #$FF
        ; 86BC STD ,X
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        ; 86BE CLR <<-2,X ; 가로로는 움직이지 않는다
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
        ; 86C0 CLR <<-1,X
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
        ; 86C2 LDU #door_y ; 문의 Y
        ldx #<(door_y)
        stx z:rU
        ldx #>(door_y)
        stx z:rU+1
        ; 86C5 LDA <<-$0A,X
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        lda (rP)
        ; 86C7 CMPA ,U ; 아직 문턱이거나 그 안쪽
        cmp (rU)
        ; 86C9 BCC loc_86D0
        bcs loc_86D0
        ; 86CB CLR door_phase ; 문에서 나왔다
        stz a:door_phase
        ; 86CE CLR <<-$0F,X ; 동작 0 = 걷기로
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
loc_86D0:
        ; 86D0 RTS
        rts

; ---- doorway_left: 문 안에서 왼쪽으로. doorway_right와 좌우만 반대
doorway_left:
        ; 86D1 JSR velocity_left ; 왼쪽 속도
        jsr far_s_velocity_left
        ; 86D4 LDU #door_y ; 문의 Y, 왼쪽 X, 오른쪽 X
        ldx #<(door_y)
        stx z:rU
        ldx #>(door_y)
        stx z:rU+1
        ; 86D7 LDA <<-$0A,X ; 문턱보다 안쪽에 있나
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        lda (rP)
        ; 86D9 CMPA ,U
        cmp (rU)
        ; 86DB BHI loc_86E8
        beq L273_
        bcs loc_86E8
L273_:
        ; 86DD LDA <<-$0C,X ; 문의 왼쪽 끝을 지났나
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
        ; 86DF CMPA <<1,U ; 왼쪽 한계와 비교
        ldy #1
        cmp (rU),y
        ; 86E1 BCC loc_86EC
        bcs loc_86EC
        ; 86E3 CLR door_phase ; 문을 벗어났다
        stz a:door_phase
        ; 86E6 CLR <<-$0F,X ; 동작 0 = 걷기로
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
loc_86E8:
        ; 86E8 LDA ,U ; 문턱 높이에 맞춘다
        lda (rU)
        ; 86EA STA <<-$0A,X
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
loc_86EC:
        ; 86EC RTS
        rts

; ---- doorway_up: 문 안에서 위로. 문턱에서 8픽셀 들어가면 문을 지난 것으로 한다
doorway_up:
        ; 86ED LDD #$0100 ; 위로 1픽셀/프레임
        stz z:rB
        lda #$01
        ; 86F0 STD ,X
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        ; 86F2 CLR <<-2,X ; 가로로는 움직이지 않는다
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
        ; 86F4 CLR <<-1,X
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
        ; 86F6 LDU #door_y ; 문의 Y, 왼쪽 X, 오른쪽 X
        ldx #<(door_y)
        stx z:rU
        ldx #>(door_y)
        stx z:rU+1
        ; 86F9 LDA <<-$0A,X ; 이미 문턱을 넘었나
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        lda (rP)
        ; 86FB CMPA ,U
        cmp (rU)
        ; 86FD BHI loc_870B
        beq L274_
        bcs loc_870B
L274_:
        ; 86FF LDA <<-$0C,X ; 문틀 폭 안에 서 있어야 들어갈 수 있다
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
        ; 8701 CMPA <<1,U
        ldy #1
        cmp (rU),y
        ; 8703 BCS loc_8718
        bcc loc_8718
        ; 8705 CMPA <<2,U ; 오른쪽 문틀에 걸리면 못 들어간다
        ldy #2
        cmp (rU),y
        ; 8707 BHI loc_8718
        beq L275_
        bcs loc_8718
L275_:
        ; 8709 BRA loc_871C
        bra loc_871C
loc_870B:
        ; 870B SUBA #$08 ; 문턱보다 8픽셀 이상 들어갔나
        sec
        sbc #$08
        ; 870D CMPA ,U
        cmp (rU)
        ; 870F BCS loc_871C
        bcc loc_871C
        ; 8711 LDA #$04 ; 문 통과 완료: 방 이동 처리($C333)가 이어받는다
        lda #$04
        ; 8713 STA door_phase
        sta a:door_phase
        ; 8716 BRA loc_871C
        bra loc_871C
loc_8718:
        ; 8718 CLR ,X ; 문틀에 막혀 제자리
        cla
        sta (rX)
        ; 871A CLR <<1,X
        ldy #1
        cla
        sta (rX),y
loc_871C:
        ; 871C RTS
        rts
