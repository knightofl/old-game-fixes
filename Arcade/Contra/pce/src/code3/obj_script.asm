; CODE3: 아케이드 코드 BE49 - BE4D 를 옮긴 것(원본: src/main/obj_script.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 물체 기록에서 두 스프라이트 버퍼를 쓴다
sprites_build:
        ; BE49 CLRA  ; 뱅크 0
        cla
        clc
        ; BE4A STA IO_BANKSWITCH
        jsr setbank
        ; BE4D JMP sprite_list_build
        jmp sprite_list_build
