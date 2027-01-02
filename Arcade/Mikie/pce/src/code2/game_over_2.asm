; CODE2: 아케이드 코드 6A9A - 6AA1 를 옮긴 것(원본: src/main/game_over.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- rank_clear: 화면 지우기를 요청한다
rank_clear:
        ; 6A9A INC <task_busy ; 작업이 끝나면 0
        inc a:task_busy
        ; 6A9C INC <sub_state
        inc a:sub_state
        ; 6A9E LDD #$00C0 ; 작업 0: 화면 지우기
        ldx #$C0
        stx z:rB
        lda #$00
        ; 6AA1 JMP post_task
        jmp post_task
