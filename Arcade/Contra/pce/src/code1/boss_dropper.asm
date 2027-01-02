; CODE1: 아케이드 코드 b6:6F8A - b6:701C 를 옮긴 것(원본: src/main/boss_dropper.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 적 목록의 유형 $16 ($A4D8), 발사대 A에서 나온다. 관찰: 제트팩을 멘 병사가 바닥으로 떨어져 왼쪽으로 달린다. 입력: X = 물체, -$0E = 상태.
lander_update:
        ; b6:6F8A LDA <<-$0E,X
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
        ; b6:6F8C LSLA
        asl a
        ; b6:6F8D LDU #lander_state_table
        ldx #<(lander_state_table)
        stx z:rU
        ldx #>(lander_state_table)
        stx z:rU+1
        ; b6:6F90 JMP [A,U]
        tax
        inx
        inx
        inx
        inx
        jmp (T_b6_6F90,x)

; 적 목록의 유형 $17 ($A4E0), 발사대 B에서 나온다. 관찰: 제트팩을 멘 병사가 왼쪽으로 날다가 아래로 돌고, 그 뒤 오른쪽으로 달린다.
diver_update:
        ; b6:7016 LDA <<-$0E,X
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
        ; b6:7018 LSLA
        asl a
        ; b6:7019 LDU #diver_state_table
        ldx #<(diver_state_table)
        stx z:rU
        ldx #>(diver_state_table)
        stx z:rU+1
        ; b6:701C JMP [A,U]
        tax
        inx
        inx
        inx
        inx
        jmp (T_b6_701C,x)
