; CODE0: 아케이드 코드 6A72 - 6A79 를 옮긴 것(원본: src/main/game_over.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- gs_turn_end: game_state 7. 차례가 끝난 뒤 순위 확인, 이름 입력, 차례 바꾸기 (6단계)
gs_turn_end:
        ; 6A72 LDA <sub_state ; 0 확인, 1 지우기, 2 순위, 3 이름 입력, 4 결과 표시, 5 다음 차례
        lda a:sub_state
        ; 6A74 LSLA
        asl a
        ; 6A75 LDY #turn_end_tbl ; 차례 끝 단계 표
        ldx #<(turn_end_tbl)
        stx z:rY
        ldx #>(turn_end_tbl)
        stx z:rY+1
        ; 6A79 JMP [A,Y] ; 해당 단계로
        tax
        jmp (T_6A79,x)
