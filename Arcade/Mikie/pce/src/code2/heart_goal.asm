; CODE2: 아케이드 코드 8C96 - 8CAE 를 옮긴 것(원본: src/main/heart_goal.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- count_room_visit: 새로 들어가는 방의 방문 횟수를 센다
; 방 0, 4, 5, 2만 센다. 첫 방문(1)에만 하트가 놓이고, 다시 들어오면 출구가 바로 열려 있다.
count_room_visit:
        ; 8C96 LDA <stage ; 방 0
        lda a:stage
        ; 8C98 BNE loc_8C9C
        bne loc_8C9C
        ; 8C9A INC <visits_room0 ; 방 0 방문 횟수
        inc a:visits_room0
loc_8C9C:
        ; 8C9C CMPA #$04 ; 방 4
        cmp #$04
        ; 8C9E BNE loc_8CA2
        bne loc_8CA2
        ; 8CA0 INC <visits_stage4 ; 방 4 방문 횟수
        inc a:visits_stage4
loc_8CA2:
        ; 8CA2 CMPA #$05 ; 방 5
        cmp #$05
        ; 8CA4 BNE loc_8CA8
        bne loc_8CA8
        ; 8CA6 INC <visits_room5 ; 방 5 방문 횟수
        inc a:visits_room5
loc_8CA8:
        ; 8CA8 CMPA #$02 ; 방 2
        cmp #$02
        ; 8CAA BNE loc_8CAE
        bne loc_8CAE
        ; 8CAC INC <visits_stage2 ; 방 2 방문 횟수
        inc a:visits_stage2
loc_8CAE:
        ; 8CAE RTS
        rts
