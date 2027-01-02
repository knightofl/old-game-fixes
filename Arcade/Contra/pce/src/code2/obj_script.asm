; CODE2: 아케이드 코드 BE39 - BE3E 를 옮긴 것(원본: src/main/obj_script.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 물체 X의 실행 중인 스크립트를 한 프레임 진행하고 부분을 배치한다. 뱅크 A가 선택된 채로 남는다
obj_animate:
        ; BE39 LDA #$0A
        lda #$0A
        ; BE3B STA IO_BANKSWITCH
        jsr setbank
        ; BE3E JMP comp_animate
        jmp comp_animate
