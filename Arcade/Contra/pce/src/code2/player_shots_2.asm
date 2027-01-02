; CODE2: 아케이드 코드 9428 - 9625 를 옮긴 것(원본: src/main/player_shots.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 상태 -1: 죽는 중, 단계 -$0E.
player_st_dying:
        ; 9428 LDU #player_dying_table
        ldx #<(player_dying_table)
        stx z:rU
        ldx #>(player_dying_table)
        stx z:rU+1
        ; 942B LDA <<-$0E,X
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
        ; 942D LSLA
        asl a
        ; 942E JMP [A,U]
        tax
        jmp (T_942E,x)

; 상태 -1, 단계 0으로 설정한다; 더는 아무것도 맞지 않게 상태 바이트의 b6을 끈다.
player_kill:
        ; 961C LDA #$81
        lda #$81
        ; 961E STA <<-$10,X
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
        ; 9620 LDD #$FF00 ; 상태 $FF, 단계 0
        stz z:rB
        lda #$FF
        ; 9623 STD <<-$0F,X
        tax
        clc
        lda z:rX
        adc #<(-15)
        sta z:rP
        lda z:rX+1
        adc #>(-15)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
        ; 9625 RTS
        rts
