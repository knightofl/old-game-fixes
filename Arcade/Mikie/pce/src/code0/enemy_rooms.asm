; CODE0: 아케이드 코드 B252 - B258 를 옮긴 것(원본: src/main/enemy_rooms.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- shot_update: 던진 물건 하나의 단계(+2) 처리. X = 물건+$10
shot_update:
        ; B252 LDU #shot_tbl
        ldx #<(shot_tbl)
        stx z:rU
        ldx #>(shot_tbl)
        stx z:rU+1
        ; B255 LDA <<-$0E,X ; 물건의 단계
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
        ; B257 LSLA
        asl a
        ; B258 JMP [A,U]
        tax
        jmp (T_B258,x)
