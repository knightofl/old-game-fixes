; CODE0: 아케이드 코드 7BAB - 7BBF 를 옮긴 것(원본: src/main/room_init.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- player_frame: 매 프레임 주인공 쪽 처리의 입구
player_frame:
        ; 7BAB LDA <stage
        lda a:stage
        ; 7BAD CMPA #$04 ; 던질 물건이 있는 방 4와
        cmp #$04
        ; 7BAF BEQ loc_7BBC
        beq loc_7BBC
        ; 7BB1 CMPA #$05 ; 방 5에서는
        cmp #$05
        ; 7BB3 BEQ loc_7BBC
        beq loc_7BBC
loc_7BB5:
        ; 7BB5 JSR player_update ; 주인공의 상태와 이동
        jsr player_update
        ; 7BB8 JSR update_enemies ; 이어서 주인공 주변을 살피는 처리($A71C)
        jsr update_enemies
        ; 7BBB RTS
        rts
loc_7BBC:
        ; 7BBC JSR items_update ; 먼저 물건 집기와 던지기를 처리
        jsr far_s_items_update
        ; 7BBF BRA loc_7BB5
        bra loc_7BB5
