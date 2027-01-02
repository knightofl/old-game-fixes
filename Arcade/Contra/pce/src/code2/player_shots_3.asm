; CODE2: 아케이드 코드 9415 - 941D 를 옮긴 것(원본: src/main/player_shots.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 스테이지 유형의 경계 안에서 속도를 더하고, 스크롤을 민 뒤(b6:632E), 바닥을 검사한다.
player_move:
        ; 9415 LDA #$06
        lda #$06
        ; 9417 STA IO_BANKSWITCH
        jsr setbank
        ; 941A JSR plr_move
        jsr plr_move
        ; 941D JMP player_after_move
        jmp player_after_move
