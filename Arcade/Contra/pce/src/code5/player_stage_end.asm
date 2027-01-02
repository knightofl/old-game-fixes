; CODE5: 아케이드 코드 9C19 - 9D6E 를 옮긴 것(원본: src/main/player_stage_end.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 스테이지 2와 5(보스 방): 방의 한쪽으로 달린다; 두 플레이어면 서로 다른 쪽으로 간다.
stage_end_run_side:
        ; 9C19 LDU #run_side_table
        ldx #<(run_side_table)
        stx z:rU
        ldx #>(run_side_table)
        stx z:rU+1
        ; 9C1C LDA <players_active
        lda a:players_active
        ; 9C1E CMPA #$03
        cmp #$03
        ; 9C20 BEQ loc_9C2C ; 플레이어 두 명
        beq loc_9C2C
        ; 9C22 LDA <<-$0C,X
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
        ; 9C24 ADDA #$10 ; 몸의 중간
        clc
        adc #$10
        ; 9C26 BMI loc_9C49 ; 왼쪽 절반: 왼쪽으로 달린다
        bpl *+5
        jmp loc_9C49
        ; 9C28 LEAU <<4,U ; 오른쪽으로 달린다
        tay
        clc
        lda z:rU
        adc #4
        sta z:rU
        bcc L320_
        inc z:rU+1
L320_:
        tya
        ; 9C2A BRA loc_9C49
        bra loc_9C49
loc_9C2C:
        ; 9C2C LDY #p2_rec ; 플레이어 둘: 다른 쪽을 본다
        ldx #<(p2_rec)
        stx z:rY
        ldx #>(p2_rec)
        stx z:rY+1
        ; 9C30 CMPX #$1210
        ldx z:rX+1
        cpx #$12
        bne L321_
        ldx z:rX
        cpx #$10
L321_:
        ; 9C33 BEQ loc_9C39
        beq loc_9C39
        ; 9C35 LDY #p1_rec
        ldx #<(p1_rec)
        stx z:rY
        ldx #>(p1_rec)
        stx z:rY+1
loc_9C39:
        ; 9C39 LDA <<-2,Y
        tax
        clc
        lda z:rY
        adc #<(-2)
        sta z:rP
        lda z:rY+1
        adc #>(-2)
        sta z:rP+1
        txa
        lda (rP)
        ; 9C3B BEQ loc_9C41 ; 다른 쪽은 아직 달리지 않음
        beq loc_9C41
        ; 9C3D BMI loc_9C49 ; 다른 쪽이 오른쪽으로 달림: 왼쪽으로 간다
        bmi loc_9C49
        ; 9C3F BRA loc_9C47
        bra loc_9C47
loc_9C41:
        ; 9C41 LDA <<-$0C,X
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
        ; 9C43 CMPA <<-$0C,Y ; 더 왼쪽에 있는 쪽이 왼쪽으로 간다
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
        ; 9C45 BHI loc_9C49
        beq L322_
        bcs loc_9C49
L322_:
loc_9C47:
        ; 9C47 LEAU <<4,U
        tay
        clc
        lda z:rU
        adc #4
        sta z:rU
        bcc L323_
        inc z:rU+1
L323_:
        tya
loc_9C49:
        ; 9C49 LDD ,U ; A는 0, B는 방향
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; 9C4B STB <<-3,X
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; 9C4D LDD <<2,U
        ldy #3
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; 9C4F STD <<-2,X ; 속도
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
        ; 9C51 CLR <<-$0F,X ; 상태 0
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
        ; 9C53 JSR corridor_anim_body ; 달리기, 몸통
        jsr corridor_anim_body
        ; 9C56 LDU #player_legs_run ; 다리, 달리기
        ldx #<(player_legs_run)
        stx z:rU
        ldx #>(player_legs_run)
        stx z:rU+1
        ; 9C59 JMP script_set_upper
        jmp far_s_script_set_upper

; tmp54의 속도를 기록 X의 9비트 높이에 더한다.
lift_move:
        ; 9D57 LDA <<3,X
        ldy #3
        lda (rX),y
        ; 9D59 ANDA #$FE ; +3의 b0 = 상위 비트
        and #$FE
        ; 9D5B STA <tmpa0
        sta z:tmpa0
        ; 9D5D LDD <<-$0A,X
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
        ; 9D5F ADDD <tmp54
        tax
        clc
        lda z:rB
        adc z:tmp54+1
        sta z:rB
        txa
        adc z:tmp54
        ; 9D61 STD <<-$0A,X
        php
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
        plp
        ; 9D63 LDB <tmp54
        ldx z:tmp54
        stx z:rB
        ; 9D65 SEX  ; 속도의 부호
        cla
        ldx z:rB
        bpl L328_
        lda #$FF
L328_:
        ; 9D66 ADCA <<3,X
        ldy #3
        adc (rX),y
        ; 9D68 ANDA #$01
        and #$01
        ; 9D6A ORA <tmpa0
        ora z:tmpa0
        ; 9D6C STA <<3,X
        ldy #3
        sta (rX),y
        ; 9D6E RTS
        rts
