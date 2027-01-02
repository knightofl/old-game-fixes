; CODE6: 아케이드 코드 A1A0 - A36C 를 옮긴 것(원본: src/main/enemy_shots.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 상태 2: 구르는 그림, 상태 3으로
eshot1_start:
        ; A1A0 INC <<-$0E,X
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
        ; A1A2 LDU #eshot1_script
        ldx #<(eshot1_script)
        stx z:rU
        ldx #>(eshot1_script)
        stx z:rU+1
        ; A1A5 JMP script_set
        jmp far_s_script_set

; 상태 0: 그림 설정
eshot5_start:
        ; A318 INC <<-$0E,X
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
        ; A31A LDU #eshot5_script
        ldx #<(eshot5_script)
        stx z:rU
        ldx #>(eshot5_script)
        stx z:rU+1
        ; A31D JMP script_set
        jmp far_s_script_set
eshot8_start:
        ; A356 LDA #$80 ; 처음에는 무해
        lda #$80
        ; A358 STA <<-$10,X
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
        ; A35A LDU #eshot8_script
        ldx #<(eshot8_script)
        stx z:rU
        ldx #>(eshot8_script)
        stx z:rU+1
        ; A35D JSR script_set
        jsr far_s_script_set
        ; A360 LDD #$FDE0 ; y 속도 -2.125
        ldx #$E0
        stx z:rB
        lda #$FD
        ; A363 STD ,X
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        ; A365 LDU #$FF80 ; x 속도 -0.5
        ldx #$80
        stx z:rU
        ldx #$FF
        stx z:rU+1
        ; A368 STU <<-2,X
        tax
        clc
        lda z:rX
        adc #<(-2)
        sta z:rP
        lda z:rX+1
        adc #>(-2)
        sta z:rP+1
        txa
        lda z:rU+1
        sta (rP)
        lda z:rU
        ldy #1
        sta (rP),y
        ; A36A INC <<-$0E,X ; 상태 1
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
        ; A36C RTS
        rts
