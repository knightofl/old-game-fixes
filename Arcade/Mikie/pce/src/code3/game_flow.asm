; CODE3: 아케이드 코드 67DB - 67E8 를 옮긴 것(원본: src/main/game_flow.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- room_load_objects: 방의 등장 객체를 배치한다
room_load_objects:
        ; 67DB CLR <player_caught ; 잡힘 표시 해제
        stz a:player_caught
        ; 67DD JSR init_room_objects ; 방별 객체 배치
        jsr init_room_objects
        ; 67E0 LDD #$3202 ; 용도 미확인 (읽는 곳이 없음)
        ldx #$02
        stx z:rB
        lda #$32
        ; 67E3 STD unk_3200
        sta a:unk_3200
        ldx z:rB
        stx a:unk_3200+1
        ; 67E6 INC <sub_state
        inc a:sub_state
        ; 67E8 RTS
        rts
