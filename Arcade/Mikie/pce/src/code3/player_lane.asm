; CODE3: 아케이드 코드 84E4 - 8729 를 옮긴 것(원본: src/main/player_lane.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

loc_84E4:
        ; 84E4 BSR move_up_right ; 구간 2: 오른쪽 위로 비탈 오르기
        jsr move_up_right
        ; 84E6 LDA <<-$0C,X ; 비탈 꼭대기에 왔는지 X로 검사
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
        ; 84E8 CMPA #$E1 ; 구간 1과 만나는 X
        cmp #$E1
        ; 84EA BLS loc_84C4 ; 아직 비탈 위
        bcc loc_84C4
        beq loc_84C4
        ; 84EC DEC <<-$0E,X ; 구간 1로 넘어간다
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
        dec a
        sta (rP)
        ; 84EE LDD #$E19D ; 구간 경계 좌표 (X $E1, Y $9D)에 정확히 맞춘다
        ldx #$9D
        stx z:rB
        lda #$E1
        ; 84F1 STA <<-$0C,X ; X를 $E1로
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
        ; 84F3 STB <<-$0A,X ; Y를 $9D로
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; 84F5 RTS
        rts

; ---- move_down_left: 비탈을 따라 왼쪽 아래로 한 프레임 이동
; X = 객체+$10. 두 축에 같은 음수 속도를 넣고 좌표를 갱신한다.
move_down_left:
        ; 84C5 BSR slope_speed ; 난이도를 반영한 빗변 속도를 D에 얻는다
        jsr slope_speed
        ; 84C7 COMA  ; 같은 크기의 음수를 만든다 (2의 보수)
        eor #$FF
        ; 84C8 COMB
        tax
        lda z:rB
        eor #$FF
        sta z:rB
        sax
        ; 84C9 ADDD #$0001
        tax
        clc
        lda z:rB
        adc #$01
        sta z:rB
        txa
        adc #$00
        ; 84CC STD <<-2,X ; X속도: 왼쪽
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
        ; 84CE STD ,X ; Y속도: 아래
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        ; 84D0 JMP move_actor ; 속도를 좌표에 더하고 두 번째 스프라이트도 맞춘다
        jmp move_actor

; ---- move_up_right: 비탈을 따라 오른쪽 위로 한 프레임 이동
move_up_right:
        ; 84D3 BSR slope_speed ; 빗변 속도를 D에 얻는다
        jsr slope_speed
        ; 84D5 STD <<-2,X ; X속도: 오른쪽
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
        ; 84D7 STD ,X ; Y속도: 위
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        ; 84D9 JMP move_actor ; 속도를 좌표에 더하고 두 번째 스프라이트도 맞춘다
        jmp move_actor

; ---- slope_speed: 비탈에서 쓸 한 축 속도를 D로 돌려준다
; 기준 $00C0 = 프레임당 0.75픽셀. 평지($0100)보다 작은 것은 두 축을 함께 움직이기 때문으로 보인다.
slope_speed:
        ; 84DC LDD #$00C0 ; 0.75픽셀/프레임
        ldx #$C0
        stx z:rB
        lda #$00
        ; 84DF STD <<-2,X ; 배율 루틴이 X속도 칸을 입력으로 쓴다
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
        ; 84E1 JMP scale_dx ; 객체의 속도 단계(+$27)로 빠르기를 보정
        jmp far_s_scale_dx

; ---- path3_seg3: 방 3의 구간 3 (비탈 사이의 평평한 곳) 이동
; B = 방향 입력 비트. X가 $A3-$B7인 좁은 가로 구간이고, 양 끝을 넘으면 구간 번호(+2)를 바꾼다.
path3_seg3:
        ; 84FA CMPB #$01 ; 왼쪽?
        ldx z:rB
        cpx #$01
        ; 84FC BEQ loc_850B
        beq loc_850B
        ; 84FE CMPB #$02 ; 오른쪽?
        ldx z:rB
        cpx #$02
        ; 8500 BEQ loc_851E
        beq loc_851E
        ; 8502 CMPB #$04 ; 위는 오른쪽과 같게 처리
        ldx z:rB
        cpx #$04
        ; 8504 BEQ loc_8531
        beq loc_851E
        ; 8506 CMPB #$08 ; 아래는 왼쪽과 같게 처리
        ldx z:rB
        cpx #$08
        ; 8508 BEQ loc_8533
        beq loc_850B
        ; 850A RTS  ; 방향 입력이 없으면 그대로
        rts
loc_850B:
        ; 850B JSR velocity_left ; 왼쪽 속도를 정하고 이동
        jsr far_s_velocity_left
        ; 850E JSR move_actor
        jsr move_actor
        ; 8511 LDA <<-$0C,X ; 왼쪽 끝을 지났나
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
        ; 8513 CMPA #$A3 ; 구간 4(아래쪽 비탈)와 만나는 X
        cmp #$A3
        ; 8515 BCC loc_851D ; 아직 구간 안
        bcs loc_851D
        ; 8517 LDA #$A3 ; 경계에 맞춘 뒤
        lda #$A3
        ; 8519 STA <<-$0C,X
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
        ; 851B INC <<-$0E,X ; 구간 4로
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
loc_851D:
        ; 851D RTS
        rts
loc_851E:
        ; 851E JSR velocity_right ; 오른쪽 속도를 정하고 이동
        jsr far_s_velocity_right
        ; 8521 JSR move_actor
        jsr move_actor
        ; 8524 LDA <<-$0C,X ; 오른쪽 끝을 지났나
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
        ; 8526 CMPA #$B7 ; 구간 2(위쪽 비탈)와 만나는 X
        cmp #$B7
        ; 8528 BLS loc_851D ; 아직 구간 안
        bcc loc_851D
        beq loc_851D
        ; 852A LDA #$B7 ; 경계에 맞춘 뒤
        lda #$B7
        ; 852C STA <<-$0C,X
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
        ; 852E DEC <<-$0E,X ; 구간 2로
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
        dec a
        sta (rP)
        ; 8530 RTS
        rts

; ---- path3_seg4: 방 3의 구간 4 (아래쪽 비탈) 이동
; (X $8A, Y $5A)와 (X $A3, Y $73)을 잇는 빗변이다.
path3_seg4:
        ; 8535 CMPB #$01 ; 왼쪽: 비탈을 내려간다
        ldx z:rB
        cpx #$01
        ; 8537 BEQ loc_8546
        beq loc_8546
        ; 8539 CMPB #$02 ; 오른쪽: 비탈을 올라간다
        ldx z:rB
        cpx #$02
        ; 853B BEQ loc_8559
        beq loc_8559
        ; 853D CMPB #$04 ; 위 = 올라가기
        ldx z:rB
        cpx #$04
        ; 853F BEQ loc_856E
        beq loc_8559
        ; 8541 CMPB #$08 ; 아래 = 내려가기
        ldx z:rB
        cpx #$08
        ; 8543 BEQ loc_856C
        beq loc_8546
        ; 8545 RTS  ; 방향 입력 없음
        rts
loc_8546:
        ; 8546 JSR move_down_left ; 왼쪽 아래로 이동
        jsr move_down_left
        ; 8549 LDA <<-$0C,X ; 비탈 아래 끝에 닿았나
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
        ; 854B CMPA #$8A ; 구간 5와 만나는 X
        cmp #$8A
        ; 854D BCC loc_8558 ; 아직 비탈 위
        bcs loc_8558
        ; 854F INC <<-$0E,X ; 구간 5(아래층 넓은 바닥)로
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
        ; 8551 LDD #$8A5A ; 경계 좌표 (X $8A, Y $5A)
        ldx #$5A
        stx z:rB
        lda #$8A
        ; 8554 STA <<-$0C,X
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
        ; 8556 STB <<-$0A,X
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
loc_8558:
        ; 8558 RTS
        rts
loc_8559:
        ; 8559 JSR move_up_right ; 오른쪽 위로 이동
        jsr move_up_right
        ; 855C LDA <<-$0C,X ; 비탈 위 끝에 닿았나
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
        ; 855E CMPA #$A3 ; 구간 3과 만나는 X
        cmp #$A3
        ; 8560 BLS loc_8558 ; 아직 비탈 위
        bcc loc_8558
        beq loc_8558
        ; 8562 DEC <<-$0E,X ; 구간 3으로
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
        dec a
        sta (rP)
        ; 8564 LDD #$A373 ; 경계 좌표 (X $A3, Y $73)
        ldx #$73
        stx z:rB
        lda #$A3
        ; 8567 STA <<-$0C,X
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
        ; 8569 STB <<-$0A,X
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; 856B RTS
        rts

; ---- path3_seg5: 방 3의 구간 5 (아래층 넓은 바닥) 이동
; U = 구간 한계 5바이트: 위쪽 길 Y, 아래쪽 길 Y, 막힌 곳의 X 왼쪽/오른쪽, 막는 Y.
path3_seg5:
        ; 8570 LDU #r3_mid_limits ; 이 구간의 한계표
        ldx #<(r3_mid_limits)
        stx z:rU
        ldx #>(r3_mid_limits)
        stx z:rU+1
        ; 8573 CMPB #$01 ; 왼쪽
        ldx z:rB
        cpx #$01
        ; 8575 BEQ loc_8584
        beq loc_8584
        ; 8577 CMPB #$02 ; 오른쪽
        ldx z:rB
        cpx #$02
        ; 8579 BEQ loc_85B1
        bne *+5
        jmp loc_85B1
        ; 857B CMPB #$04 ; 위
        ldx z:rB
        cpx #$04
        ; 857D BEQ loc_85E0
        bne *+5
        jmp loc_85E0
        ; 857F CMPB #$08 ; 아래
        ldx z:rB
        cpx #$08
        ; 8581 BEQ loc_85E8
        bne *+5
        jmp loc_85E8
        ; 8583 RTS  ; 방향 입력 없음
        rts
loc_8584:
        ; 8584 JSR snap_to_lane ; 위/아래 길에 가까우면 그 Y로 맞춘다
        jsr snap_to_lane
        ; 8587 BCS loc_85B0 ; 두 길의 중간이면 가로로 못 간다
        bcc *+5
        jmp loc_85B0
        ; 8589 PSHS U ; 한계표 포인터 보존
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; 858B JSR velocity_left ; 왼쪽 속도를 정하고 이동
        jsr far_s_velocity_left
        ; 858E JSR move_actor
        jsr move_actor
        ; 8591 PULS U
        plx
        stx z:rU+1
        plx
        stx z:rU
        ; 8593 LDA <<-$0C,X ; 이동한 뒤의 좌표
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
        ; 8595 LDB <<-$0A,X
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
        ; 8597 CMPB ,U ; 위쪽 길을 걷고 있나
        tax
        lda z:rB
        cmp (rU)
        sax
        ; 8599 BNE loc_85A8 ; 아래쪽 길에는 막힌 곳이 없다
        bne loc_85A8
        ; 859B CMPA <<2,U ; 막힌 곳의 왼쪽보다 더 왼쪽이면 상관없다
        ldy #2
        cmp (rU),y
        ; 859D BCS loc_85A8
        bcc loc_85A8
        ; 859F CMPA <<3,U ; 막힌 곳의 오른쪽 밖이면 괜찮다
        ldy #3
        cmp (rU),y
        ; 85A1 BCC loc_85B0
        bcs loc_85B0
        ; 85A3 LDA <<3,U ; 막힌 곳 오른쪽 끝에서 멈춘다
        ldy #3
        lda (rU),y
        ; 85A5 STA <<-$0C,X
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
        ; 85A7 RTS
        rts
loc_85A8:
        ; 85A8 CMPA #$18 ; 화면 왼쪽 한계 $18
        cmp #$18
        ; 85AA BCC loc_85B0
        bcs loc_85B0
        ; 85AC LDA #$18 ; 한계를 넘으면 되돌린다
        lda #$18
        ; 85AE STA <<-$0C,X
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
loc_85B0:
        ; 85B0 RTS
        rts
loc_85B1:
        ; 85B1 JSR snap_to_lane ; 위/아래 길에 가까우면 그 Y로 맞춘다
        jsr snap_to_lane
        ; 85B4 BCS loc_85B0 ; 길 중간이면 못 간다
        bcs loc_85B0
        ; 85B6 PSHS U
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; 85B8 JSR velocity_right ; 오른쪽 속도를 정하고 이동
        jsr far_s_velocity_right
        ; 85BB JSR move_actor
        jsr move_actor
        ; 85BE PULS U
        plx
        stx z:rU+1
        plx
        stx z:rU
        ; 85C0 LDA <<-$0C,X ; 이동한 뒤의 좌표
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
        ; 85C2 LDB <<-$0A,X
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
        ; 85C4 CMPB ,U ; 위쪽 길이 아니면 오른쪽 한계만 본다
        tax
        lda z:rB
        cmp (rU)
        sax
        ; 85C6 BNE loc_85D7
        bne loc_85D7
        ; 85C8 CMPA #$8A ; 비탈 입구 X $8A-$8F인가
        cmp #$8A
        ; 85CA BCS loc_85B0 ; 비탈 입구보다 왼쪽
        bcc loc_85B0
        ; 85CC CMPA #$8F ; 입구를 지나쳤으면 한계만 본다
        cmp #$8F
        ; 85CE BHI loc_85D7
        beq L271_
        bcs loc_85D7
L271_:
        ; 85D0 LDA #$8A ; 비탈 아래 끝에 맞추고
        lda #$8A
        ; 85D2 STA <<-$0C,X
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
        ; 85D4 DEC <<-$0E,X ; 구간 4(비탈)로 올라선다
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
        dec a
        sta (rP)
        ; 85D6 RTS
        rts
loc_85D7:
        ; 85D7 CMPA #$EA ; 화면 오른쪽 한계 $EA
        cmp #$EA
        ; 85D9 BLS loc_85B0
        bcs *+5
        jmp loc_85B0
        bne *+5
        jmp loc_85B0
        ; 85DB LDA #$EA ; 한계를 넘으면 되돌린다
        lda #$EA
        ; 85DD STA <<-$0C,X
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
        ; 85DF RTS
        rts
loc_85E0:
        ; 85E0 JSR check_lane_up ; 위로 더 갈 수 있나 (캐리 = 막힘)
        jsr check_lane_up
        ; 85E3 BCS loc_8603 ; 막혀 있으면 제자리
        bcs loc_8603
        ; 85E5 JMP walk_up_to_lane ; 위로 이동
        jmp walk_up_to_lane
loc_85E8:
        ; 85E8 JSR check_lane_down ; 아래로 더 갈 수 있나 (캐리 = 막힘)
        jsr check_lane_down
        ; 85EB BCS loc_8603 ; 막혀 있으면 제자리
        bcs loc_8603
        ; 85ED JMP walk_down_to_lane ; 아래로 이동
        jmp walk_down_to_lane

; ---- path3_seg6: 방 3의 구간 6 (맨 아래 복도) 이동
; 비탈이 없는 단순한 두 줄 길이라 좌우 한계와 위아래 한계만 본다.
path3_seg6:
        ; 85F0 LDU #r3_bottom_limits ; 이 구간의 한계표 (위 $12, 아래 $0A)
        ldx #<(r3_bottom_limits)
        stx z:rU
        ldx #>(r3_bottom_limits)
        stx z:rU+1
        ; 85F3 CMPB #$01 ; 왼쪽
        ldx z:rB
        cpx #$01
        ; 85F5 BEQ loc_8604
        beq loc_8604
        ; 85F7 CMPB #$02 ; 오른쪽
        ldx z:rB
        cpx #$02
        ; 85F9 BEQ loc_860C
        beq loc_860C
        ; 85FB CMPB #$04 ; 위
        ldx z:rB
        cpx #$04
        ; 85FD BEQ loc_8622
        beq loc_8622
        ; 85FF CMPB #$08 ; 아래
        ldx z:rB
        cpx #$08
        ; 8601 BEQ loc_862A
        beq loc_862A
loc_8603:
        ; 8603 RTS
        rts
loc_8604:
        ; 8604 JSR snap_to_lane ; 길 높이에 맞춘다
        jsr snap_to_lane
        ; 8607 BCS loc_8603 ; 두 길의 중간이면 가로로 못 간다
        bcs loc_8603
        ; 8609 JMP walk_left_to_edge ; 왼쪽 이동 (한계 $18)
        jmp walk_left_to_edge
loc_860C:
        ; 860C JSR snap_to_lane ; 길 높이에 맞춘다
        jsr snap_to_lane
        ; 860F BCS loc_8603 ; 두 길의 중간이면 가로로 못 간다
        bcs loc_8603

; 오른쪽으로 걷고 화면 오른쪽 한계 $EA에서 멈춘다. 방 1의 구간들도 여기로 뛰어온다.
walk_right_edge:
        ; 8611 JSR velocity_right ; 오른쪽 속도를 정하고 이동
        jsr far_s_velocity_right
        ; 8614 JSR move_actor
        jsr move_actor
        ; 8617 LDA <<-$0C,X ; 한계를 넘었나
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
        ; 8619 CMPA #$EA ; 화면 오른쪽 한계
        cmp #$EA
        ; 861B BLS loc_8603
        bcc loc_8603
        beq loc_8603
        ; 861D LDA #$EA ; 한계에서 멈춘다
        lda #$EA
        ; 861F STA <<-$0C,X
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
        ; 8621 RTS
        rts
loc_8622:
        ; 8622 JSR check_lane_up ; 위로 더 갈 수 있나
        jsr check_lane_up
        ; 8625 BCS loc_8603
        bcs loc_8603
        ; 8627 JMP walk_up_to_lane ; 위로 이동
        jmp walk_up_to_lane
loc_862A:
        ; 862A JSR check_lane_down ; 아래로 더 갈 수 있나
        jsr check_lane_down
        ; 862D BCS loc_8603
        bcs loc_8603
        ; 862F JMP walk_down_to_lane ; 아래로 이동
        jmp walk_down_to_lane

; ---- stub_8728: 아무 일도 하지 않는다 (내용이 지워진 루틴으로 보인다)
stub_8728:
        ; 8728 RTS  ; 세 곳에서 부르지만 비어 있다
        rts

; ---- stub_8729: 아무 일도 하지 않는다 (내용이 지워진 루틴으로 보인다)
stub_8729:
        ; 8729 RTS  ; 세 곳에서 부르지만 비어 있다
        rts
