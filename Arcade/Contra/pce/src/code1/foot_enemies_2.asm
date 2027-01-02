; CODE1: 아케이드 코드 A3F8 - A76E 를 옮긴 것(원본: src/main/foot_enemies.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 스테이지 종류 0, 3, 4, 5: y = $E0 아래나 옆에서 제거
foe_border_x_y:
        ; A3F8 LDA <<-$0A,X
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
        ; A3FA CMPA #$E0
        cmp #$E0
        ; A3FC BHI foe_free ; y가 화면 밖
        beq L346_
        bcs foe_free
L346_:

; 옆 경계: 상태 바이트의 b7 이 0 = 아직 바깥, x가 $F3 에 이르면 1이 된다. 그 뒤에는 x = $EE-$F2 에서 제거.
; b7 이 1인 종류는 x = $EA-$F6 에서 제거
foe_border_x:
        ; A3FE LDA <<-$0C,X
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
        ; A400 LDB <<-$10,X
        tax
        clc
        lda z:rX
        adc #<(-16)
        sta z:rP
        lda z:rX+1
        adc #>(-16)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sta z:rB
        sax
        ; A402 BEQ loc_A425 ; 이미 비어 있음
        beq loc_A425
        ; A404 BPL foe_entering ; b7 이 0: 아직 들어오지 않음
        bpl foe_entering
        ; A406 LDB <<-$0F,X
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
        ; A408 BMI foe_border_wide ; 종류 $80 이상
        bmi foe_border_wide
        ; A40A CMPA #$EE ; 화면 바깥의 틈, $EE-$F2
        cmp #$EE
        ; A40C BCS loc_A425
        bcc loc_A425
        ; A40E CMPA #$F2
        cmp #$F2
        ; A410 BHI loc_A425
        beq L347_
        bcs loc_A425
L347_:

; 기록을 비운다: 세 부분 모두 상태 바이트 0
foe_free:
        ; A412 CLRA
        cla

; 상태 바이트 A를 스프라이트 부분 셋에 모두 쓴다
foe_set_status:
        ; A413 STA <<-$10,X ; 부분 1
        tax
        clc
        lda z:rX
        adc #<(-16)
        sta z:rP
        lda z:rX+1
        adc #>(-16)
        sta z:rP+1
        txa
        sta (rP)
        ; A415 STA <<8,X ; 부분 2
        ldy #8
        sta (rX),y
        ; A417 STA <$20,X ; 부분 3
        ldy #32
        sta (rX),y
        ; A41A RTS
        rts
foe_entering:
        ; A41B CMPA #$F3
        cmp #$F3
        ; A41D BCS loc_A425 ; 아직 가장자리에 닿지 않음
        bcc loc_A425
        ; A41F LDA <<-$10,X
        tax
        clc
        lda z:rX
        adc #<(-16)
        sta z:rP
        lda z:rX+1
        adc #>(-16)
        sta z:rP+1
        txa
        lda (rP)
        ; A421 ORA #$80 ; b7: 이제부터 활성
        ora #$80
        ; A423 STA <<-$10,X
        tax
        clc
        lda z:rX
        adc #<(-16)
        sta z:rP
        lda z:rX+1
        adc #>(-16)
        sta z:rP+1
        txa
        sta (rP)
loc_A425:
        ; A425 RTS
        rts
foe_border_wide:
        ; A426 LDB <<-$0C,X ; 실행되지 않음: b7 이 1인 종류가 없다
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
        sta z:rB
        ; A428 SUBB #$F0
        lda z:rB
        sec
        sbc #$F0
        sta z:rB
        ; A42A ADDB #$06 ; x - $F0 + 6 이 $0D 미만: x = $EA-$F6
        lda z:rB
        clc
        adc #$06
        sta z:rB
        ; A42C CMPB #$0D
        ldx z:rB
        cpx #$0D
        ; A42E BCS foe_free ; 제거
        bcc foe_free
        ; A430 RTS
        rts

; 스테이지 종류 1과 2(y 스크롤): y는 9비트, 비트 8 = 속성의 b0. 남기는 범위: 0-$DF 와 $1E0-$1FF (화면 위 32 픽셀).
foe_border_scroll_y:
        ; A431 BSR foe_border_x ; 옆 경계 먼저
        jsr foe_border_x
        ; A433 PSHS X
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ; A435 BSR foe_update_y_bit8 ; 모든 부분에서 y의 비트 8을 갱신
        jsr foe_update_y_bit8
        ; A437 PULS X
        plx
        stx z:rX+1
        plx
        stx z:rX
        ; A439 LDB <<-$0A,X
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
        ; A43B LDA <<3,X
        ldy #3
        lda (rX),y
        ; A43D LSRA
        lsr a
        ; A43E BCS loc_A447 ; 비트 8이 1: 화면보다 위
        bcs loc_A447
        ; A440 CMPB #$E0
        ldx z:rB
        cpx #$E0
        ; A442 BCS loc_A44D ; 0-$DF: 보임
        bcc loc_A44D
        ; A444 JMP foe_free ; 아래로 벗어남
        jmp foe_free
loc_A447:
        ; A447 CMPB #$E0
        ldx z:rB
        cpx #$E0
        ; A449 LBCS foe_free ; 위로 32 픽셀 넘게 벗어남
        bcs *+5
        jmp foe_free
loc_A44D:
        ; A44D RTS
        rts

; 프레임당 중력 $28/256 픽셀을 더하고 이동. 출력: 캐리 1 = 하강, 0 = 상승
foe_fall:
        ; A74F LDA #$28
        lda #$28

; 프레임당 중력 A/256 픽셀을 더하고 물체 X를 이동. 출력: 캐리 1 = 하강
obj_fall:
        ; A751 CLR <tmp5f ; 증가량을 워드로
        stz z:tmp5f
        ; A753 STA <grav_step_lo
        sta z:grav_step_lo
        ; A755 LDD ,X
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; A757 ADDD <tmp5f ; y 속도 + 증가량
        tax
        clc
        lda z:rB
        adc z:tmp5f+1
        sta z:rB
        txa
        adc z:tmp5f
        ; A759 STD ,X
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y

; 물체 X의 위치에 속도를 더한다. 출력: y 속도가 음수가 아니면(하강 또는 수평) 캐리 1
obj_move:
        ; A75B LDD <<-$0C,X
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
        ; A75D ADDD <<-2,X ; x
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
        ; A75F STD <<-$0C,X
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
        ; A761 LDD <<-$0A,X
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
        ; A763 ADDD ,X ; y
        tax
        clc
        lda z:rB
        ldy #1
        adc (rX),y
        sta z:rB
        txa
        dey
        adc (rX),y
        ; A765 STD <<-$0A,X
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
        ; A767 LDA ,X
        lda (rX)
        ; A769 BMI loc_A76D ; 올라가는 중
        bmi loc_A76D
        ; A76B COMA  ; 캐리 = 1
        eor #$FF
        sec
        ; A76C RTS
        rts
loc_A76D:
        ; A76D CLRA  ; 캐리 = 0
        cla
        clc
        ; A76E RTS
        rts
