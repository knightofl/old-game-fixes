; CODE4: 아케이드 코드 b0:74F7 - b0:75F1 를 옮긴 것(원본: src/main/aim_collision.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 한 점에서 다른 점으로의 방향과 속도.
; 입력: A,B = 자기 위치(-$0C, -$0A), U = 표적, 같은 순서. X는 보존.
; 출력: aim_angle: 0 = 모니터 왼쪽(-$0C 에서 +), $40 = 위, $80 = 오른쪽, $C0 = 아래; aim_speed $3334 (기록 -2용), $3336 (기록 0용): 프레임당 약 1.5픽셀, 부호 있는 8.8.
aim_velocity:
        ; b0:74F7 PSHS X ; 매개변수는 작업 영역으로
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ; b0:74F9 LDX #aim_from_y
        ldx #<(aim_from_y)
        stx z:rX
        ldx #>(aim_from_y)
        stx z:rX+1
        ; b0:74FC STD ,X
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        ; b0:74FE STU <<2,X
        lda z:rU+1
        ldy #2
        sta (rX),y
        lda z:rU
        iny
        sta (rX),y
        ; b0:7500 CLR <<$0A,X ; 0: 세로 거리가 더 크다
        ldy #10
        cla
        sta (rX),y
        ; b0:7502 LDB #$00 ; 사분면 비트
        stz z:rB
        ; b0:7504 LDA <<2,X ; -$0C의 거리
        ldy #2
        lda (rX),y
        ; b0:7506 SUBA ,X
        sec
        sbc (rX)
        ; b0:7508 BCC b0_loc_750C ; 표적이 더 왼쪽
        bcs b0_loc_750C
        ; b0:750A INCB  ; b0: 표적이 오른쪽
        inc z:rB
        ; b0:750B NEGA
        eor #$FF
        inc a
b0_loc_750C:
        ; b0:750C STA <<4,X ; 절댓값
        ldy #4
        sta (rX),y
        ; b0:750E LDA <<3,X ; -$0A의 거리
        ldy #3
        lda (rX),y
        ; b0:7510 SUBA <<1,X
        sec
        ldy #1
        sbc (rX),y
        ; b0:7512 BCC b0_loc_7517 ; 표적이 더 아래
        bcs b0_loc_7517
        ; b0:7514 ORB #$02 ; b1: 표적이 더 위
        tax
        lda z:rB
        ora #$02
        sta z:rB
        sax
        ; b0:7516 NEGA
        eor #$FF
        inc a
b0_loc_7517:
        ; b0:7517 STA <<5,X ; 절댓값
        ldy #5
        sta (rX),y
        ; b0:7519 STB <<6,X
        tax
        lda z:rB
        ldy #6
        sta (rX),y
        sax
        ; b0:751B LDB <<4,X
        tax
        ldy #4
        lda (rX),y
        sta z:rB
        sax
        ; b0:751D CMPA <<4,X ; 어느 거리가 더 큰가?
        ldy #4
        cmp (rX),y
        ; b0:751F BCC b0_loc_7525
        bcs b0_loc_7525
        ; b0:7521 INC <<$0A,X ; 가로가 더 크다 ...
        ldy #10
        tax
        lda (rX),y
        inc a
        sta (rX),y
        sax
        ; b0:7523 EXG A,B ; ... 맞바꾼다: A = 큰 쪽, B = 작은 쪽
        ldx z:rB
        sta z:rB
        txa
b0_loc_7525:
        ; b0:7525 LSRA  ; 큰 쪽이 16 미만이 될 때까지 둘 다 반으로
        lsr a
        ; b0:7526 LSRB
        lsr z:rB
        ; b0:7527 CMPA #$10
        cmp #$10
        ; b0:7529 BCC b0_loc_7525
        bcs b0_loc_7525
        ; b0:752B LSLA
        asl a
        ; b0:752C LDU #atan_rows ; 행 = 큰 거리
        ldx #<(atan_rows)
        stx z:rU
        ldx #>(atan_rows)
        stx z:rU+1
        ; b0:752F LDU A,U
        tay
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        ; b0:7531 LDA B,U ; 열 = 작은 거리: 작은 거리의 축에 대한 각도, $20-$40
        ldy z:rB
        lda (rU),y
        ; b0:7533 LDB <<$0A,X ; 맞바꿨나?
        tax
        ldy #10
        lda (rX),y
        sta z:rB
        sax
        ; b0:7535 BNE b0_loc_7546
        bne b0_loc_7546
        ; b0:7537 LDB <<6,X
        tax
        ldy #6
        lda (rX),y
        sta z:rB
        sax
        ; b0:7539 CMPB #$01 ; 사분면 1과 2는 각도를 그대로 쓴다
        ldx z:rB
        cpx #$01
        ; b0:753B BEQ b0_loc_7551
        beq b0_loc_7551
        ; b0:753D CMPB #$02
        ldx z:rB
        cpx #$02
        ; b0:753F BEQ b0_loc_7551
        beq b0_loc_7551
        ; b0:7541 NEGA  ; 나머지: $40 - 각도
        eor #$FF
        inc a
        ; b0:7542 ADDA #$40
        clc
        adc #$40
        ; b0:7544 BRA b0_loc_7551
        bra b0_loc_7551
b0_loc_7546:
        ; b0:7546 LDB <<6,X ; 맞바꿈: 사분면 0과 3이 그대로 쓴다
        tax
        ldy #6
        lda (rX),y
        sta z:rB
        sax
        ; b0:7548 BEQ b0_loc_7551
        beq b0_loc_7551
        ; b0:754A CMPB #$03
        ldx z:rB
        cpx #$03
        ; b0:754C BEQ b0_loc_7551
        beq b0_loc_7551
        ; b0:754E NEGA  ; 나머지: $40 - 각도
        eor #$FF
        inc a
        ; b0:754F ADDA #$40
        clc
        adc #$40
b0_loc_7551:
        ; b0:7551 LDB <<6,X ; 사분면의 시작을 더한다
        tax
        ldy #6
        lda (rX),y
        sta z:rB
        sax
        ; b0:7553 BNE b0_loc_7559
        bne b0_loc_7559
        ; b0:7555 ADDA #$C0 ; 0: 왼쪽 아래, $C0-$FF
        clc
        adc #$C0
        ; b0:7557 BRA b0_loc_7565
        bra b0_loc_7565
b0_loc_7559:
        ; b0:7559 DECB
        dec z:rB
        ; b0:755A BNE b0_loc_7560
        bne b0_loc_7560
        ; b0:755C ADDA #$80 ; 1: 오른쪽 아래, $80-$BF
        clc
        adc #$80
        ; b0:755E BRA b0_loc_7565
        bra b0_loc_7565
b0_loc_7560:
        ; b0:7560 DECB
        dec z:rB
        ; b0:7561 BEQ b0_loc_7565 ; 2: 왼쪽 위, $00-$3F
        beq b0_loc_7565
        ; b0:7563 ADDA #$40 ; 3: 오른쪽 위, $40-$7F
        clc
        adc #$40
b0_loc_7565:
        ; b0:7565 STA <<$0B,X
        ldy #11
        sta (rX),y
        ; b0:7567 LDU #$0202 ; 두 성분 모두 속도 2
        ldx #$02
        stx z:rU
        ldx #$02
        stx z:rU+1
        ; b0:756A JSR polar_to_xy
        jsr polar_to_xy
        ; b0:756D STD <<$0C,X ; 결과
        ldy #12
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b0:756F STU <<$0E,X
        lda z:rU+1
        ldy #14
        sta (rX),y
        lda z:rU
        iny
        sta (rX),y
        ; b0:7571 PULS X
        plx
        stx z:rX+1
        plx
        stx z:rX
        ; b0:7573 RTS
        rts

; 각도를 속도로 바꾼다. 입력: A = 각도(256 = 한 바퀴), U = 두 성분의 길이(상위 바이트 가로, 하위 바이트 세로).
; 출력: D = 3/4 * 길이 * cos(각도), U = -3/4 * 길이 * sin(각도), 부호 있는 8.8 고정 소수점. X는 보존.
polar_to_xy:
        ; b0:7574 PSHS X ; 둘째 작업 영역
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ; b0:7576 LDX #vec_angle
        ldx #<(vec_angle)
        stx z:rX
        ldx #>(vec_angle)
        stx z:rX+1
        ; b0:7579 STA ,X
        sta (rX)
        ; b0:757B STU <<2,X
        tax
        lda z:rU+1
        ldy #2
        sta (rX),y
        lda z:rU
        iny
        sta (rX),y
        txa
        ; b0:757D LDB ,X
        tax
        lda (rX)
        sta z:rB
        sax
        ; b0:757F ANDA #$3F ; 사분면 안의 각도
        and #$3F
        ; b0:7581 LDU #sine_table
        ldx #<(sine_table)
        stx z:rU
        ldx #>(sine_table)
        stx z:rU+1
        ; b0:7584 BITB #$40 ; 사분면 1과 3은 사인 표를 위로 읽는다
        tax
        lda z:rB
        and #$40
        sax
        ; b0:7586 BNE b0_loc_758C
        bne b0_loc_758C
        ; b0:7588 LDU #cosine_table_end ; 사분면 0과 2: 끝에서 거꾸로 = 코사인
        ldx #<(cosine_table_end)
        stx z:rU
        ldx #>(cosine_table_end)
        stx z:rU+1
        ; b0:758B NEGA
        eor #$FF
        inc a
b0_loc_758C:
        ; b0:758C LDB A,U
        clx
        tay
        bpl *+3
        dex
        clc
        adc z:rU
        sta z:rP
        txa
        adc z:rU+1
        sta z:rP+1
        lda (rP)
        sta z:rB
        ; b0:758E LDA <<2,X ; 길이 * 코사인
        ldy #2
        lda (rX),y
        ; b0:7590 MUL
        jsr mul8
        ; b0:7591 STD <<4,X
        ldy #4
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b0:7593 LDA ,X ; 코사인의 부호
        lda (rX)
        ; b0:7595 ANDA #$C0
        and #$C0
        ; b0:7597 BEQ b0_loc_75A6 ; 사분면 0: 양수
        beq b0_loc_75A6
        ; b0:7599 CMPA #$C0 ; 사분면 3: 양수
        cmp #$C0
        ; b0:759B BEQ b0_loc_75A6
        beq b0_loc_75A6
        ; b0:759D LDD <<4,X
        ldy #5
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b0:759F COMA  ; 사분면 1, 2: 부호 반전
        eor #$FF
        ; b0:75A0 COMB
        tax
        lda z:rB
        eor #$FF
        sta z:rB
        sax
        ; b0:75A1 ADDD #$0001
        tax
        clc
        lda z:rB
        adc #$01
        sta z:rB
        txa
        adc #$00
        ; b0:75A4 STD <<4,X
        ldy #4
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
b0_loc_75A6:
        ; b0:75A6 LDA ,X ; 이제 사인
        lda (rX)
        ; b0:75A8 LDB ,X
        tax
        lda (rX)
        sta z:rB
        sax
        ; b0:75AA ANDA #$3F
        and #$3F
        ; b0:75AC LDU #sine_table
        ldx #<(sine_table)
        stx z:rU
        ldx #>(sine_table)
        stx z:rU+1
        ; b0:75AF BITB #$40 ; 사분면 0과 2: 표를 위로
        tax
        lda z:rB
        and #$40
        sax
        ; b0:75B1 BEQ b0_loc_75B7
        beq b0_loc_75B7
        ; b0:75B3 LDU #cosine_table_end ; 사분면 1과 3: 거꾸로
        ldx #<(cosine_table_end)
        stx z:rU
        ldx #>(cosine_table_end)
        stx z:rU+1
        ; b0:75B6 NEGA
        eor #$FF
        inc a
b0_loc_75B7:
        ; b0:75B7 LDB A,U
        clx
        tay
        bpl *+3
        dex
        clc
        adc z:rU
        sta z:rP
        txa
        adc z:rU+1
        sta z:rP+1
        lda (rP)
        sta z:rB
        ; b0:75B9 LDA <<3,X ; 길이 * 사인
        ldy #3
        lda (rX),y
        ; b0:75BB MUL
        jsr mul8
        ; b0:75BC STD <<6,X
        ldy #6
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b0:75BE LDA ,X
        lda (rX)
        ; b0:75C0 BITA #$80 ; 각도 $80-$FF: 양수 = 아래로
        bit #$80
        ; b0:75C2 BNE b0_loc_75CD
        bne b0_loc_75CD
        ; b0:75C4 LDD <<6,X
        ldy #7
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b0:75C6 COMA  ; 각도 $00-$7F: 음수 = 위로
        eor #$FF
        ; b0:75C7 COMB
        tax
        lda z:rB
        eor #$FF
        sta z:rB
        sax
        ; b0:75C8 ADDD #$0001
        tax
        clc
        lda z:rB
        adc #$01
        sta z:rB
        txa
        adc #$00
        ; b0:75CB STD <<6,X
        ldy #6
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
b0_loc_75CD:
        ; b0:75CD LDD <<4,X ; 값 / 4 ...
        ldy #5
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b0:75CF ASRA
        cmp #$80
        ror a
        ; b0:75D0 RORB
        ror z:rB
        ; b0:75D1 ASRA
        cmp #$80
        ror a
        ; b0:75D2 RORB
        ror z:rB
        ; b0:75D3 SUBD <<4,X ; ... - 값, 부호 반전: 값의 3/4
        tax
        sec
        lda z:rB
        ldy #5
        sbc (rX),y
        sta z:rB
        txa
        dey
        sbc (rX),y
        ; b0:75D5 COMA
        eor #$FF
        ; b0:75D6 COMB
        tax
        lda z:rB
        eor #$FF
        sta z:rB
        sax
        ; b0:75D7 ADDD #$0001
        tax
        clc
        lda z:rB
        adc #$01
        sta z:rB
        txa
        adc #$00
        ; b0:75DA STD <<4,X
        ldy #4
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b0:75DC LDD <<6,X ; 세로 성분도 같음
        ldy #7
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b0:75DE ASRA
        cmp #$80
        ror a
        ; b0:75DF RORB
        ror z:rB
        ; b0:75E0 ASRA
        cmp #$80
        ror a
        ; b0:75E1 RORB
        ror z:rB
        ; b0:75E2 SUBD <<6,X
        tax
        sec
        lda z:rB
        ldy #7
        sbc (rX),y
        sta z:rB
        txa
        dey
        sbc (rX),y
        ; b0:75E4 COMA
        eor #$FF
        ; b0:75E5 COMB
        tax
        lda z:rB
        eor #$FF
        sta z:rB
        sax
        ; b0:75E6 ADDD #$0001
        tax
        clc
        lda z:rB
        adc #$01
        sta z:rB
        txa
        adc #$00
        ; b0:75E9 TFR D,U ; 세로 성분은 U로 돌려준다
        ldx z:rB
        stx z:rU
        sta z:rU+1
        ; b0:75EB STU <<6,X
        lda z:rU+1
        ldy #6
        sta (rX),y
        lda z:rU
        iny
        sta (rX),y
        ; b0:75ED LDD <<4,X ; 가로 성분은 D로
        ldy #5
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b0:75EF PULS X
        plx
        stx z:rX+1
        plx
        stx z:rX
        ; b0:75F1 RTS
        rts
