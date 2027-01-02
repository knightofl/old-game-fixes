; CODE1: 아케이드 코드 9405 - 9425 를 옮긴 것(원본: src/main/player_shots.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 배리어(무기의 b7): 플레이어 둘레를 도는 물체, b6:6220.
player_barrier:
        ; 9405 LDA #$06
        lda #$06
        ; 9407 STA IO_BANKSWITCH
        jsr setbank
        ; 940A JMP orbit_update
        jmp orbit_update

; 시작 뒤의 무적 시간, b6:6486.
player_blink:
        ; 9420 LDA #$06
        lda #$06
        ; 9422 STA IO_BANKSWITCH
        jsr setbank
        ; 9425 JMP plr_blink
        jmp plr_blink
