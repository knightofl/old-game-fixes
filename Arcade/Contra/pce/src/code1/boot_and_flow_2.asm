; CODE1: 아케이드 코드 8574 - 8580 를 옮긴 것(원본: src/main/boot_and_flow.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 게임 단계 4(데모 겸용): 플레이 한 프레임.
game_play:
        ; 8574 JSR stage_frame ; 스크롤, 맵, 스테이지 목록의 적
        jsr stage_frame
        ; 8577 JSR play_objects ; 플레이어, 탄, 적
        jsr play_objects
        ; 857A JSR play_collisions ; 충돌
        jsr play_collisions
        ; 857D JSR play_bookkeeping ; 시간, 랭크, 추가 목숨, 게임 오버
        jsr play_bookkeeping
        ; 8580 RTS
        rts
