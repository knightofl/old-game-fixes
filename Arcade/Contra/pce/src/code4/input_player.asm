; CODE4: 아케이드 코드 b6:64DD - b6:6520 를 옮긴 것(원본: src/main/input_player.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 뒤에서 보는 스테이지: 탄의 수명과 날아갈 점. 입력: X = 플레이어, Y = 탄, tmp55 = 스프레드 탄 안의 번호(5-1).
; 출력: U = 표적(상위 y, 하위 x), 조준 루틴 b0:74F7 용. 수명은 빔을 위해 플레이어의 +$32 에도 둔다.
shot_far_target:
        ; b6:64DD LDU #shot_far_table
        ldx #<(shot_far_table)
        stx z:rU
        ldx #>(shot_far_table)
        stx z:rU+1
        ; b6:64E0 LDA <<-$0F,X ; 플레이어 상태당 4바이트(0 땅, 1 공중, 2 엎드림)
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
        ; b6:64E2 LSLA
        asl a
        ; b6:64E3 LSLA
        asl a
        ; b6:64E4 LEAU A,U
        clx
        tay
        bpl L168_
        dex
L168_:
        clc
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        ; b6:64E6 LDA ,U
        lda (rU)
        ; b6:64E8 STA <<-$0E,Y ; 수명(프레임)
        tax
        clc
        lda z:rY
        adc #<(-14)
        sta z:rP
        lda z:rY+1
        adc #>(-14)
        sta z:rP+1
        txa
        sta (rP)
        ; b6:64EA STA <$32,X
        ldy #50
        sta (rX),y
        ; b6:64ED LDA <<2,U ; 표적 y: 화면 가운데
        ldy #2
        lda (rU),y
        ; b6:64EF LDB <<5,X
        tax
        ldy #5
        lda (rX),y
        sta z:rB
        sax
        ; b6:64F1 ANDB #$08 ; 스프레드 탄: 탄 번호에 따라 조준점을 옆으로 옮김
        tax
        lda z:rB
        and #$08
        sta z:rB
        sax
        ; b6:64F3 BEQ b6_loc_6500
        beq b6_loc_6500
        ; b6:64F5 PSHS U
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; b6:64F7 LDU #shot_far_spread
        ldx #<(shot_far_spread)
        stx z:rU
        ldx #>(shot_far_spread)
        stx z:rU+1
        ; b6:64FA LDB <tmp55 ; 탄의 번호
        ldx z:tmp55
        stx z:rB
        ; b6:64FC ADDA B,U ; 표적을 더 왼쪽이나 오른쪽으로
        ldy z:rB
        clc
        adc (rU),y
        ; b6:64FE PULS U
        plx
        stx z:rU+1
        plx
        stx z:rU
b6_loc_6500:
        ; b6:6500 LDB <<3,U ; 표적 x
        tax
        ldy #3
        lda (rU),y
        sta z:rB
        sax
        ; b6:6502 TFR D,U
        ldx z:rB
        stx z:rU
        sta z:rU+1
        ; b6:6504 LDA <<-$0F,X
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
        ; b6:6506 CMPA #$01 ; 공중: 표적은 바닥에서 잰 높이의 절반만큼, 조준점은 4분의 1만큼 올라감
        cmp #$01
        ; b6:6508 BNE b6_loc_6520
        bne b6_loc_6520
        ; b6:650A LDA <<-$0A,X ; x = $C8 위로의 높이, 음수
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
        ; b6:650C SUBA #$C8
        sec
        sbc #$C8
        ; b6:650E ASRA  ; 그 절반만큼 수명이 짧아짐
        cmp #$80
        ror a
        ; b6:650F STA <tmp57
        sta z:tmp57
        ; b6:6511 ASR <tmp57 ; 그 4분의 1만큼 표적이 올라감
        tax
        lda z:tmp57
        cmp #$80
        ror a
        sta z:tmp57
        sax
        ; b6:6513 ADDA <<-$0E,Y
        tax
        clc
        lda z:rY
        adc #<(-14)
        sta z:rP
        lda z:rY+1
        adc #>(-14)
        sta z:rP+1
        txa
        clc
        adc (rP)
        ; b6:6515 STA <<-$0E,Y
        tax
        clc
        lda z:rY
        adc #<(-14)
        sta z:rP
        lda z:rY+1
        adc #>(-14)
        sta z:rP+1
        txa
        sta (rP)
        ; b6:6517 STA <$32,X
        ldy #50
        sta (rX),y
        ; b6:651A TFR U,D
        ldx z:rU
        stx z:rB
        lda z:rU+1
        ; b6:651C ADDB <tmp57 ; 표적 x
        tax
        lda z:rB
        clc
        adc z:tmp57
        sta z:rB
        sax
        ; b6:651E TFR D,U
        ldx z:rB
        stx z:rU
        sta z:rU+1
b6_loc_6520:
        ; b6:6520 RTS
        rts
