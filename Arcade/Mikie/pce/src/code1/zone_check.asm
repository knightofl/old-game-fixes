; CODE1: 아케이드 코드 9AC0 - 9B01 를 옮긴 것(원본: src/main/zone_check.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- check_missile: 던져진 물건이 벽이나 가구에 닿았는지 검사한다 (캐리 1 = 닿음)
; X = 물건(작은 객체). 물건의 움직임 처리 $B2B2와 $B407 부근에서 부른다.
; 양쪽 벽은 비스듬해서 Y가 클수록 안쪽으로 들어온다(side_wall_x). 오른쪽 벽은 왼쪽 값의 1의 보수다.
check_missile:
        ; 9AC0 LDA <stage ; 방 번호로
        lda a:stage
        ; 9AC2 LSLA
        asl a
        ; 9AC3 LDU #missile_obs_tbl ; 물건용 장애물 표를 고른다
        ldx #<(missile_obs_tbl)
        stx z:rU
        ldx #>(missile_obs_tbl)
        stx z:rU+1
        ; 9AC6 LDU A,U ; U = 표
        tay
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        ; 9AC8 BSR check_obstacles ; 장애물 검사
        jsr far_s_check_obstacles
        ; 9ACA BCS missile_rts ; 닿았다
        bcc *+5
        jmp missile_rts
        ; 9ACC LDA <<-$0A,X ; 위쪽 벽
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
        ; 9ACE CMPA #$C0 ; Y $C0을 넘으면 닿음
        cmp #$C0
        ; 9AD0 BHI missile_hit
        beq L393_
        bcc *+5
        jmp missile_hit
L393_:
        ; 9AD2 LDU #side_wall_x ; 벽 위치표
        ldx #<(side_wall_x)
        stx z:rU
        ldx #>(side_wall_x)
        stx z:rU+1
        ; 9AD5 LDB <<-$0A,X ; Y를 16픽셀 단위로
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
        lda (rP)
        sta z:rB
        sax
        ; 9AD7 LSRB
        lsr z:rB
        ; 9AD8 LSRB
        lsr z:rB
        ; 9AD9 LSRB
        lsr z:rB
        ; 9ADA LSRB
        lsr z:rB
        ; 9ADB TST <<-$0C,X ; X의 부호로 좌우 반쪽을 나눈다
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
        sax
        ; 9ADD BMI missile_right_half ; 오른쪽 반이면
        bmi missile_right_half
        ; 9ADF SUBB #$05 ; 표는 Y $50부터
        tax
        lda z:rB
        sec
        sbc #$05
        sta z:rB
        sax
        ; 9AE1 BMI missile_low_left ; 더 아래는
        bmi missile_low_left
        ; 9AE3 LDB B,U ; 왼쪽 벽의 X
        ldy z:rB
        tax
        lda (rU),y
        sta z:rB
        sax
        ; 9AE5 BRA missile_left
        bra missile_left
missile_low_left:
        ; 9AE7 LDB <<7,U ; 마지막 칸 = 가장 바깥쪽
        tax
        ldy #7
        lda (rU),y
        sta z:rB
        sax
missile_left:
        ; 9AE9 CMPB <<-$0C,X ; 벽보다 왼쪽이면 닿음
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
        lda z:rB
        cmp (rP)
        sax
        ; 9AEB BHI missile_hit
        beq L394_
        bcs missile_hit
L394_:
missile_clear:
        ; 9AED CLRA  ; 닿지 않았다
        cla
        clc
        ; 9AEE RTS
        rts
missile_right_half:
        ; 9AEF SUBB #$05 ; 오른쪽 반도 같은 표
        lda z:rB
        sec
        sbc #$05
        sta z:rB
        ; 9AF1 BPL missile_wall_x
        bpl missile_wall_x
        ; 9AF3 LDA <<7,U ; 가장 바깥쪽
        ldy #7
        lda (rU),y
        ; 9AF5 BRA missile_right
        bra missile_right
missile_wall_x:
        ; 9AF7 LDA B,U ; 이 높이의 벽 위치
        ldy z:rB
        lda (rU),y
missile_right:
        ; 9AF9 COMA  ; 좌우 대칭 위치
        eor #$FF
        ; 9AFA CMPA <<-$0C,X ; 벽보다 오른쪽이면 닿음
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
        ; 9AFC BCS missile_hit
        bcc missile_hit
        ; 9AFE BRA missile_clear
        bra missile_clear
missile_hit:
        ; 9B00 COMA  ; 닿았다
        eor #$FF
        sec
missile_rts:
        ; 9B01 RTS
        rts
