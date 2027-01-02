; CODE5: 아케이드 코드 bA:64C8 - 98E6 를 옮긴 것(원본: src/main/player_corridor.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; bA:64C8 의 표에서 플레이어, 상태, 무기에 맞는 몸통 그림(뒤에서 본 모습).
corridor_anim_body:
        ; 98E3 LDU #corridor_body_by_state
        ldx #<(corridor_body_by_state)
        stx z:rU
        ldx #>(corridor_body_by_state)
        stx z:rU+1
        ; 98E6 JMP player_set_body
        jmp player_set_body
