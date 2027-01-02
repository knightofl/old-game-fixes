; CODE4: 아케이드 코드 899C - 89A0 를 옮긴 것(원본: src/main/play_frame.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 007452 로 하는 16 / 16 비트 나눗셈. 입력: A, B = 제수; 1062, 1063 = 피제수. 출력: 1062-1063 = 몫, D = 나머지. 끝나면 뱅크 0.
math_divide:
        ; 899C CLRA
        cla
        clc
        ; 899D STA IO_BANKSWITCH
        jsr setbank
        ; 89A0 JMP divide_word
        jmp divide_word
