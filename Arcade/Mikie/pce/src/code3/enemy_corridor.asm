; CODE3: 아케이드 코드 B529 - B6A3 를 옮긴 것(원본: src/main/enemy_corridor.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

change_lane_here:
        ; B529 LDB <<-$0A,X ; B = 지금 줄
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
        ; B52B BRA change_lane
        jmp change_lane

; ---- corridor1_sec1: 구간 1(세로 통로)
corridor1_sec1:
        ; B4B5 LDA <<-$0E,Y ; 주인공의 구간
        tax
        clc
        lda z:rY
        adc #<(-14)
        sta z:rP
        lda z:rY+1
        adc #>(-14)
        sta z:rP+1
        txa
        lda (rP)
        ; B4B7 CMPA #$01
        cmp #$01
        ; B4B9 LBEQ toward_y ; 같은 구간이면 위아래로 추적
        beq toward_y
        ; B4BD BCS corridor1_sec1_up ; 주인공이 구간 0
        bcc corridor1_sec1_up
        ; B4BF LDB #$08 ; 더 먼 구간이면 아래로
        ldx #$08
        stx z:rB
        ; B4C1 RTS
        rts
corridor1_sec1_up:
        ; B4C2 LDA <<-$0A,X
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
        ; B4C4 CMPA #$5A ; 구간 0 높이에 닿았는가
        cmp #$5A
        ; B4C6 BCS corridor1_sec1_climb
        bcc corridor1_sec1_climb
        ; B4C8 LDB #$02 ; 오른쪽으로 나간다
        ldx #$02
        stx z:rB
        ; B4CA RTS
        rts
corridor1_sec1_climb:
        ; B4CB LDB #$04 ; 아직이면 위로
        ldx #$04
        stx z:rB
        ; B4CD RTS
        rts

; ---- corridor3_sec1: 구간 1(세로 통로)
corridor3_sec1:
        ; B624 LDA <<-$0E,Y ; 주인공의 구간
        tax
        clc
        lda z:rY
        adc #<(-14)
        sta z:rP
        lda z:rY+1
        adc #>(-14)
        sta z:rP+1
        txa
        lda (rP)
        ; B626 CMPA #$01
        cmp #$01
        ; B628 LBEQ toward_y ; 같은 구간이면 위아래로 추적
        beq toward_y
        ; B62C BCS corridor3_sec1_up ; 구간 0에 있으면 위로
        bcc corridor3_sec1_up
        ; B62E LDB #$08 ; 더 먼 구간이면 아래로
        ldx #$08
        stx z:rB
        ; B630 RTS
        rts
corridor3_sec1_up:
        ; B631 LDA <<-$0A,X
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
        ; B633 CMPA #$A2 ; 구간 0 높이에 닿았는가
        cmp #$A2
        ; B635 BCS corridor3_sec1_climb
        bcc corridor3_sec1_climb
        ; B637 LDB #$01 ; 왼쪽으로 나간다
        ldx #$01
        stx z:rB
        ; B639 RTS
        rts
corridor3_sec1_climb:
        ; B63A LDB #$04 ; 아직이면 위로
        ldx #$04
        stx z:rB
        ; B63C RTS
        rts

; ---- toward_y: 목표 객체(레지스터 Y)가 있는 쪽의 상하 방향 비트를 B로
toward_y:
        ; B6A4 LDA <<-$0A,Y ; 목표 Y
        tax
        clc
        lda z:rY
        adc #<(-10)
        sta z:rP
        lda z:rY+1
        adc #>(-10)
        sta z:rP+1
        txa
        lda (rP)
        ; B6A6 CMPA <<-$0A,X
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        cmp (rP)
        ; B6A8 BHI toward_y_up
        beq L540_
        bcs toward_y_up
L540_:
        ; B6AA LDB #$08 ; 아래
        ldx #$08
        stx z:rB
        ; B6AC RTS
        rts
toward_y_up:
        ; B6AD LDB #$04 ; 위
        ldx #$04
        stx z:rB
        ; B6AF RTS
        rts

; ---- corridor1_sec0: 추적자가 구간 0(Y = $52/$5C의 두 줄)에 있을 때
; 주인공이 다른 구간에 있으면 ($28,$5C)까지 가서 왼쪽 끝의 통로로 내려간다.
corridor1_sec0:
        ; B48A LDU #r1_mid_limits ; 구간 0의 두 줄과 막힌 곳
        ldx #<(r1_mid_limits)
        stx z:rU
        ldx #>(r1_mid_limits)
        stx z:rU+1
        ; B48D LDA <<-$0E,Y ; 주인공의 구간
        tax
        clc
        lda z:rY
        adc #<(-14)
        sta z:rP
        lda z:rY+1
        adc #>(-14)
        sta z:rP+1
        txa
        lda (rP)
        ; B48F BEQ two_lane_chase ; 같은 구간이면 두 줄 위의 추적
        bne *+5
        jmp two_lane_chase
corridor1_sec0_exit:
        ; B491 LDA <<-$0A,X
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
        ; B493 CMPA #$5C ; 위쪽 줄에 있는가
        cmp #$5C
        ; B495 BNE corridor1_sec0_goto ; 아니면 통로 앞까지 간다
        bne corridor1_sec0_goto
        ; B497 LDA <<-$0C,X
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
        ; B499 CMPA #$28 ; 왼쪽 끝 가까이인가
        cmp #$28
        ; B49B BHI corridor1_sec0_goto ; 멀면 통로 앞까지 간다
        beq L533_
        bcs corridor1_sec0_goto
L533_:
        ; B49D CMPA #$1E ; X = $1E가 통로 입구
        cmp #$1E
        ; B49F BHI corridor1_sec0_left ; 입구 전이면 더 왼쪽으로
        beq L534_
        bcs corridor1_sec0_left
L534_:
        ; B4A1 LDB #$08 ; 아래로
        ldx #$08
        stx z:rB
        ; B4A3 BRA corridor1_sec0_ret
        bra corridor1_sec0_ret
corridor1_sec0_left:
        ; B4A5 LDB #$01 ; 왼쪽으로
        ldx #$01
        stx z:rB
corridor1_sec0_ret:
        ; B4A7 RTS
        rts

; $2960을 객체+$10으로 보고 -$0C/-$0A 자리($2954, $2956)에 가상 목표 좌표를 넣는다.
corridor1_sec0_goto:
        ; B4A8 LDY #text_color ; 가상 목표
        ldx #<(text_color)
        stx z:rY
        ldx #>(text_color)
        stx z:rY+1
        ; B4AC LDD #$285C ; 통로 앞 ($28,$5C)
        ldx #$5C
        stx z:rB
        lda #$28
        ; B4AF STA <<-$0C,Y
        tax
        clc
        lda z:rY
        adc #<(-12)
        sta z:rP
        lda z:rY+1
        adc #>(-12)
        sta z:rP+1
        txa
        sta (rP)
        ; B4B1 STB <<-$0A,Y
        tax
        clc
        lda z:rY
        adc #<(-10)
        sta z:rP
        lda z:rY+1
        adc #>(-10)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; B4B3 BRA two_lane_chase ; 두 줄 위의 추적으로
        bra two_lane_chase

; ---- corridor1_sec2: 구간 2(가로 통로). 주인공의 구간 번호가 크면 오른쪽, 작으면 왼쪽
corridor1_sec2:
        ; B4CE LDA <<-$0E,Y ; 주인공의 구간
        tax
        clc
        lda z:rY
        adc #<(-14)
        sta z:rP
        lda z:rY+1
        adc #>(-14)
        sta z:rP+1
        txa
        lda (rP)
        ; B4D0 CMPA #$02
        cmp #$02
        ; B4D2 LBEQ toward_x ; 같은 구간이면 좌우로 추적
        bne *+5
        jmp toward_x
corridor1_by_section:
        ; B4D6 BCS corridor1_by_section_left
        bcc corridor1_by_section_left
        ; B4D8 LDB #$02 ; 번호가 큰 구간은 오른쪽
        ldx #$02
        stx z:rB
        ; B4DA RTS
        rts
corridor1_by_section_left:
        ; B4DB LDB #$01 ; 작은 구간은 왼쪽
        ldx #$01
        stx z:rB
        ; B4DD RTS
        rts

; ---- corridor1_sec3: 구간 3. 구간 2와 같은 규칙
corridor1_sec3:
        ; B4DE LDA <<-$0E,Y ; 주인공의 구간
        tax
        clc
        lda z:rY
        adc #<(-14)
        sta z:rP
        lda z:rY+1
        adc #>(-14)
        sta z:rP+1
        txa
        lda (rP)
        ; B4E0 CMPA #$03
        cmp #$03
        ; B4E2 LBEQ toward_x ; 같은 구간이면 좌우로 추적
        bne *+5
        jmp toward_x
        ; B4E6 BRA corridor1_by_section
        bra corridor1_by_section

; ---- two_lane_chase: 가로로 긴 두 줄 복도에서 목표 객체(레지스터 Y)를 쫓는다
; U = 구간 표 {윗줄 Y, 아랫줄 Y, 막힌 곳 왼쪽 X, 오른쪽 X, 막힌 곳을 지날 수 있는 줄의 Y}. 결과 B = 방향 비트.
two_lane_chase:
        ; B4E8 LDA <<-$0A,X ; 자기 Y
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
        ; B4EA CMPA ,U ; 윗줄 위에 있는가
        cmp (rU)
        ; B4EC BEQ two_lane_on_lane
        beq two_lane_on_lane
        ; B4EE CMPA <<1,U ; 아랫줄 위에 있는가
        ldy #1
        cmp (rU),y
        ; B4F0 BEQ two_lane_on_lane
        beq two_lane_on_lane
        ; B4F2 LDB <<8,X ; 줄을 바꾸는 중이면 그대로
        ldy #8
        lda (rX),y
        sta z:rB
        ; B4F4 RTS
        rts
two_lane_on_lane:
        ; B4F5 LDA <<-$0C,X ; 목표와의 가로 거리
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
        ; B4F7 SUBA <<-$0C,Y
        tax
        clc
        lda z:rY
        adc #<(-12)
        sta z:rP
        lda z:rY+1
        adc #>(-12)
        sta z:rP+1
        txa
        sec
        sbc (rP)
        ; B4F9 BCC two_lane_near
        bcs two_lane_near
        ; B4FB NEGA
        eor #$FF
        inc a
two_lane_near:
        ; B4FC CMPA #$08 ; 8픽셀 안이면 줄을 바꾼다
        cmp #$08
        ; B4FE BHI two_lane_far ; 멀면 줄을 가려서 간다
        beq L535_
        bcs two_lane_far
L535_:
        ; B500 BRA change_lane_here
        jmp change_lane_here
change_lane:
        ; B511 CMPB ,U ; 윗줄인가
        tax
        lda z:rB
        cmp (rU)
        sax
        ; B513 BNE change_lane_up
        bne change_lane_up
        ; B515 JSR check_lane_down ; 지금 자리에서 내려갈 수 있는가
        jsr check_lane_down
        ; B518 LBCS toward_x ; 없으면 좌우로
        bcc *+5
        jmp toward_x
        ; B51C LDB #$08 ; 아래로
        ldx #$08
        stx z:rB
        ; B51E RTS
        rts
change_lane_up:
        ; B51F JSR check_lane_up ; 올라갈 수 있는가
        jsr check_lane_up
        ; B522 LBCS toward_x ; 없으면 좌우로
        bcc *+5
        jmp toward_x
        ; B526 LDB #$04 ; 위로
        ldx #$04
        stx z:rB
        ; B528 RTS
        rts
two_lane_far:
        ; B52D LDB <<-$0A,X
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
        sta z:rB
        ; B52F CMPB <<4,U ; 막힌 곳을 지날 수 있는 줄이면
        lda z:rB
        ldy #4
        cmp (rU),y
        ; B531 LBEQ toward_x ; 그대로 좌우로
        bne *+5
        jmp toward_x
        ; B535 LDA <<3,U ; 막힌 곳의 가운데 X
        ldy #3
        lda (rU),y
        ; B537 SUBA <<2,U ; 막힌 곳의 폭
        sec
        ldy #2
        sbc (rU),y
        ; B539 LSRA  ; 절반
        lsr a
        ; B53A ADDA <<2,U
        clc
        ldy #2
        adc (rU),y
        ; B53C CMPA <<-$0C,X ; 자기가 가운데보다 왼쪽인가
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
        ; B53E BHI two_lane_far_left
        beq L536_
        bcs two_lane_far_left
L536_:
        ; B540 CMPA <<-$0C,Y ; 목표도 오른쪽이면
        tax
        clc
        lda z:rY
        adc #<(-12)
        sta z:rP
        lda z:rY+1
        adc #>(-12)
        sta z:rP+1
        txa
        cmp (rP)
        ; B542 LBCS toward_x ; 막힌 곳을 건널 일이 없다
        bcs *+5
        jmp toward_x
        ; B546 BRA change_lane ; 건너야 하면 줄을 바꾼다
        jmp change_lane
two_lane_far_left:
        ; B548 CMPA <<-$0C,Y ; 목표도 왼쪽이면
        tax
        clc
        lda z:rY
        adc #<(-12)
        sta z:rP
        lda z:rY+1
        adc #>(-12)
        sta z:rP+1
        txa
        cmp (rP)
        ; B54A LBHI toward_x ; 그대로 좌우로
        beq L537_
        bcc *+5
        jmp toward_x
L537_:
        ; B54E BRA change_lane ; 건너야 하면 줄을 바꾼다
        jmp change_lane

; ---- corridor1_sec4: 구간 4. 규칙은 구간 2, 3과 같다
corridor1_sec4:
        ; B550 LDA <<-$0E,Y ; 주인공의 구간
        tax
        clc
        lda z:rY
        adc #<(-14)
        sta z:rP
        lda z:rY+1
        adc #>(-14)
        sta z:rP+1
        txa
        lda (rP)
        ; B552 CMPA #$04
        cmp #$04
        ; B554 LBEQ toward_x ; 같은 구간이면 좌우로 추적
        bne *+5
        jmp toward_x
        ; B558 JMP corridor1_by_section
        jmp corridor1_by_section

; ---- corridor1_sec5: 구간 5(Y = $0A/$12의 두 줄). 주인공이 위쪽 구간에 있으면 통로로 돌아간다
corridor1_sec5:
        ; B55B LDU #r1_bottom_limits ; 구간 5의 표
        ldx #<(r1_bottom_limits)
        stx z:rU
        ldx #>(r1_bottom_limits)
        stx z:rU+1
        ; B55E LDA <<-$0E,Y ; 주인공의 구간
        tax
        clc
        lda z:rY
        adc #<(-14)
        sta z:rP
        lda z:rY+1
        adc #>(-14)
        sta z:rP+1
        txa
        lda (rP)
        ; B560 CMPA #$05
        cmp #$05
        ; B562 LBEQ two_lane_chase ; 같은 구간이면 두 줄 추적
        bne *+5
        jmp two_lane_chase
corridor1_sec5_other:
        ; B566 BCS corridor1_sec5_exit ; 앞쪽 구간이면 통로로
        bcc corridor1_sec5_exit
        ; B568 CLRB  ; 구간 6이면 길이 이어지지 않아 멈춘다
        stz z:rB
        ; B569 RTS
        rts
corridor1_sec5_exit:
        ; B56A LDA <<-$0A,X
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
        ; B56C CMPA #$12 ; 윗줄에 있는가
        cmp #$12
        ; B56E BNE corridor1_sec5_goto ; 아니면 통로 앞까지 간다
        bne corridor1_sec5_goto
        ; B570 LDA <<-$0C,X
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
        ; B572 CMPA #$75 ; 통로 입구의 오른쪽인가
        cmp #$75
        ; B574 BCS corridor1_sec5_goto ; 입구를 지나쳤으면 돌아간다
        bcc corridor1_sec5_goto
        ; B576 LDB #$01 ; 왼쪽으로 통로에 들어간다
        ldx #$01
        stx z:rB
        ; B578 RTS
        rts
corridor1_sec5_goto:
        ; B579 LDY #text_color ; 가상 목표
        ldx #<(text_color)
        stx z:rY
        ldx #>(text_color)
        stx z:rY+1
        ; B57D LDD #$9012 ; 통로 앞 ($90,$12)
        ldx #$12
        stx z:rB
        lda #$90
        ; B580 STA <<-$0C,Y
        tax
        clc
        lda z:rY
        adc #<(-12)
        sta z:rP
        lda z:rY+1
        adc #>(-12)
        sta z:rP+1
        txa
        sta (rP)
        ; B582 STB <<-$0A,Y
        tax
        clc
        lda z:rY
        adc #<(-10)
        sta z:rP
        lda z:rY+1
        adc #>(-10)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; B584 JMP two_lane_chase ; 거기까지 두 줄 추적
        jmp two_lane_chase

; ---- corridor1_sec6: 구간 6(Y = $9A/$A4). 같은 구간일 때만 쫓는다
corridor1_sec6:
        ; B587 LDU #r1_top_limits ; 구간 6의 표
        ldx #<(r1_top_limits)
        stx z:rU
        ldx #>(r1_top_limits)
        stx z:rU+1
        ; B58A LDA <<-$0E,Y ; 주인공의 구간
        tax
        clc
        lda z:rY
        adc #<(-14)
        sta z:rP
        lda z:rY+1
        adc #>(-14)
        sta z:rP+1
        txa
        lda (rP)
        ; B58C CMPA #$06
        cmp #$06
        ; B58E LBEQ two_lane_chase ; 두 줄 추적
        bne *+5
        jmp two_lane_chase
        ; B592 CLRB  ; 다른 구간이면 제자리
        stz z:rB
        ; B593 RTS
        rts

; ---- corridor3_sec0: 구간 0(Y = $9A/$A4). 다른 구간의 주인공은 오른쪽 끝 통로로 쫓는다
corridor3_sec0:
        ; B5F6 LDU #r3_top_limits ; 구간 0의 표
        ldx #<(r3_top_limits)
        stx z:rU
        ldx #>(r3_top_limits)
        stx z:rU+1
        ; B5F9 LDA <<-$0E,Y ; 주인공의 구간
        tax
        clc
        lda z:rY
        adc #<(-14)
        sta z:rP
        lda z:rY+1
        adc #>(-14)
        sta z:rP+1
        txa
        lda (rP)
        ; B5FB LBEQ two_lane_chase ; 같은 구간이면 두 줄 추적
        bne *+5
        jmp two_lane_chase
corridor3_sec0_exit:
        ; B5FF LDA <<-$0A,X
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
        ; B601 CMPA #$A4 ; 윗줄에 있는가
        cmp #$A4
        ; B603 BNE corridor3_sec0_goto ; 아니면 통로 앞까지 간다
        bne corridor3_sec0_goto
        ; B605 LDA <<-$0C,X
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
        ; B607 CMPA #$D8 ; 오른쪽 끝 가까이인가
        cmp #$D8
        ; B609 BCS corridor3_sec0_goto ; 멀면 통로 앞까지 간다
        bcc corridor3_sec0_goto
        ; B60B CMPA #$E1 ; X = $E1이 통로 입구
        cmp #$E1
        ; B60D BCS corridor3_sec0_right ; 입구 전이면 더 오른쪽으로
        bcc corridor3_sec0_right
        ; B60F LDB #$08 ; 아래로
        ldx #$08
        stx z:rB
        ; B611 BRA corridor3_sec0_ret
        bra corridor3_sec0_ret
corridor3_sec0_right:
        ; B613 LDB #$02 ; 오른쪽으로
        ldx #$02
        stx z:rB
corridor3_sec0_ret:
        ; B615 RTS
        rts
corridor3_sec0_goto:
        ; B616 LDY #text_color ; 가상 목표
        ldx #<(text_color)
        stx z:rY
        ldx #>(text_color)
        stx z:rY+1
        ; B61A LDD #$D8A4 ; 통로 앞 ($D8,$A4)
        ldx #$A4
        stx z:rB
        lda #$D8
        ; B61D STA <<-$0C,Y
        tax
        clc
        lda z:rY
        adc #<(-12)
        sta z:rP
        lda z:rY+1
        adc #>(-12)
        sta z:rP+1
        txa
        sta (rP)
        ; B61F STB <<-$0A,Y
        tax
        clc
        lda z:rY
        adc #<(-10)
        sta z:rP
        lda z:rY+1
        adc #>(-10)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; B621 JMP two_lane_chase ; 거기까지 두 줄 추적
        jmp two_lane_chase

; ---- corridor3_sec2: 구간 2(가로 통로). 방 1과 반대로 번호가 큰 구간이 왼쪽이다
corridor3_sec2:
        ; B63D LDA <<-$0E,Y ; 주인공의 구간
        tax
        clc
        lda z:rY
        adc #<(-14)
        sta z:rP
        lda z:rY+1
        adc #>(-14)
        sta z:rP+1
        txa
        lda (rP)
        ; B63F CMPA #$02
        cmp #$02
        ; B641 LBEQ toward_x ; 같은 구간이면 좌우로 추적
        bne *+5
        jmp toward_x
corridor3_by_section:
        ; B645 BCS corridor3_by_section_right
        bcc corridor3_by_section_right
        ; B647 LDB #$01 ; 번호가 큰 구간은 왼쪽
        ldx #$01
        stx z:rB
        ; B649 RTS
        rts
corridor3_by_section_right:
        ; B64A LDB #$02 ; 작은 구간은 오른쪽
        ldx #$02
        stx z:rB
        ; B64C RTS
        rts

; ---- corridor3_sec3: 구간 3. 구간 2와 같은 규칙
corridor3_sec3:
        ; B64D LDA <<-$0E,Y ; 주인공의 구간
        tax
        clc
        lda z:rY
        adc #<(-14)
        sta z:rP
        lda z:rY+1
        adc #>(-14)
        sta z:rP+1
        txa
        lda (rP)
        ; B64F CMPA #$03
        cmp #$03
        ; B651 LBEQ toward_x ; 같은 구간이면 좌우로 추적
        bne *+5
        jmp toward_x
        ; B655 BRA corridor3_by_section
        bra corridor3_by_section

; ---- corridor3_sec4: 구간 4. 구간 2와 같은 규칙
corridor3_sec4:
        ; B657 LDA <<-$0E,Y ; 주인공의 구간
        tax
        clc
        lda z:rY
        adc #<(-14)
        sta z:rP
        lda z:rY+1
        adc #>(-14)
        sta z:rP+1
        txa
        lda (rP)
        ; B659 CMPA #$04
        cmp #$04
        ; B65B BEQ toward_x ; 같은 구간이면 좌우로 추적
        bne *+5
        jmp toward_x
        ; B65D BRA corridor3_by_section
        bra corridor3_by_section

; ---- corridor3_sec5: 구간 5(Y = $52/$5A)
corridor3_sec5:
        ; B65F LDU #r3_mid_limits ; 구간 5의 표
        ldx #<(r3_mid_limits)
        stx z:rU
        ldx #>(r3_mid_limits)
        stx z:rU+1
        ; B662 LDA <<-$0E,Y ; 주인공의 구간
        tax
        clc
        lda z:rY
        adc #<(-14)
        sta z:rP
        lda z:rY+1
        adc #>(-14)
        sta z:rP+1
        txa
        lda (rP)
        ; B664 CMPA #$05
        cmp #$05
        ; B666 LBEQ two_lane_chase ; 같은 구간이면 두 줄 추적
        bne *+5
        jmp two_lane_chase
corridor3_sec5_other:
        ; B66A BCS corridor3_sec5_exit ; 앞쪽 구간이면 통로로
        bcc corridor3_sec5_exit
        ; B66C CLRB  ; 구간 6이면 제자리
        stz z:rB
        ; B66D RTS
        rts
corridor3_sec5_exit:
        ; B66E LDA <<-$0A,X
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
        ; B670 CMPA #$5A ; 윗줄에 있는가
        cmp #$5A
        ; B672 BNE corridor3_sec5_goto ; 아니면 통로 앞까지 간다
        bne corridor3_sec5_goto
        ; B674 LDA <<-$0C,X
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
        ; B676 CMPA #$8A ; 통로 입구의 왼쪽인가
        cmp #$8A
        ; B678 BHI corridor3_sec5_goto ; 입구를 지나쳤으면 돌아간다
        beq L538_
        bcs corridor3_sec5_goto
L538_:
        ; B67A LDB #$02 ; 오른쪽으로 통로에 들어간다
        ldx #$02
        stx z:rB
        ; B67C RTS
        rts
corridor3_sec5_goto:
        ; B67D LDY #text_color ; 가상 목표
        ldx #<(text_color)
        stx z:rY
        ldx #>(text_color)
        stx z:rY+1
        ; B681 LDD #$705A ; 통로 앞 ($70,$5A)
        ldx #$5A
        stx z:rB
        lda #$70
        ; B684 STA <<-$0C,Y
        tax
        clc
        lda z:rY
        adc #<(-12)
        sta z:rP
        lda z:rY+1
        adc #>(-12)
        sta z:rP+1
        txa
        sta (rP)
        ; B686 STB <<-$0A,Y
        tax
        clc
        lda z:rY
        adc #<(-10)
        sta z:rP
        lda z:rY+1
        adc #>(-10)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; B688 JMP two_lane_chase ; 거기까지 두 줄 추적
        jmp two_lane_chase

; ---- corridor3_sec6: 구간 6(Y = $0A/$12). 같은 구간일 때만 쫓는다
corridor3_sec6:
        ; B68B LDU #r3_bottom_limits ; 구간 6의 표
        ldx #<(r3_bottom_limits)
        stx z:rU
        ldx #>(r3_bottom_limits)
        stx z:rU+1
        ; B68E LDA <<-$0E,Y ; 주인공의 구간
        tax
        clc
        lda z:rY
        adc #<(-14)
        sta z:rP
        lda z:rY+1
        adc #>(-14)
        sta z:rP+1
        txa
        lda (rP)
        ; B690 CMPA #$06
        cmp #$06
        ; B692 LBEQ two_lane_chase ; 두 줄 추적
        bne *+5
        jmp two_lane_chase
        ; B696 CLRB  ; 다른 구간이면 제자리
        stz z:rB
        ; B697 RTS
        rts

; ---- toward_x: 목표 객체(레지스터 Y)가 있는 쪽의 좌우 방향 비트를 B로
toward_x:
        ; B698 LDA <<-$0C,Y ; 목표 X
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
        ; B69A CMPA <<-$0C,X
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
        ; B69C BHI toward_x_right
        beq L539_
        bcs toward_x_right
L539_:
        ; B69E LDB #$01 ; 왼쪽
        ldx #$01
        stx z:rB
        ; B6A0 RTS
        rts
toward_x_right:
        ; B6A1 LDB #$02 ; 오른쪽
        ldx #$02
        stx z:rB
        ; B6A3 RTS
        rts
