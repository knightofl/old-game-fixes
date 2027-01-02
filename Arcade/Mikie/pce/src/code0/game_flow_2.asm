; CODE0: 아케이드 코드 6892 - 6A16 를 옮긴 것(원본: src/main/game_flow.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- gs_change_room: game_state 5. 문을 나가 다음 방으로 옮긴다 (4단계, 데모와 공용)
; stage, entry_x, entry_y, entry_door_no는 문 처리($C39B)에서 이미 새 방의 값으로 바뀌어 있다.
gs_change_room:
        ; 6892 LDA <sub_state ; 0 정리, 1 방문 기록과 화면 지우기, 2 대기, 3 다음으로
        lda a:sub_state
        ; 6894 LSLA
        asl a
        ; 6895 LDY #change_room_tbl ; 방 이동 단계 표
        ldx #<(change_room_tbl)
        stx z:rY
        ldx #>(change_room_tbl)
        stx z:rY+1
        ; 6899 JSR [A,Y]
        tax
        jsr JT_6899
        ; 689B JSR calc_draw_flip ; 화면 방향에 맞춘 뒤집기 값
        jsr calc_draw_flip
        ; 689E JMP build_sprites ; 객체 -> sprite_buf
        jmp build_sprites

; ---- gs_caught: game_state 6. 주인공이 잡힌 뒤의 처리 (4단계, 데모와 공용)
gs_caught:
        ; 699A LDA <sub_state ; 0 동작, 1 통과, 2 잔기 줄이기, 3 대기
        lda a:sub_state
        ; 699C LSLA
        asl a
        ; 699D LDY #caught_tbl ; 잡힘 단계 표
        ldx #<(caught_tbl)
        stx z:rY
        ldx #>(caught_tbl)
        stx z:rY+1
        ; 69A1 JSR [A,Y]
        tax
        jsr JT_69A1
        ; 69A3 JSR calc_draw_flip ; 화면 방향에 맞춘 뒤집기 값
        jsr calc_draw_flip
        ; 69A6 JMP build_sprites ; 객체 -> sprite_buf
        jmp build_sprites

; ---- caught_skip: 하는 일 없이 다음 단계로
caught_skip:
        ; 6A14 INC <sub_state
        inc a:sub_state
        ; 6A16 RTS
        rts
