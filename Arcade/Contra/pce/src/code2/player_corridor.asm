; CODE2: 아케이드 코드 9AD0 - 9AEC 를 옮긴 것(원본: src/main/player_corridor.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

corridor_pose_stand:
        ; 9AD0 LDA <cur_input
        lda z:cur_input
        ; 9AD2 BITA #$0F
        bit #$0F
        ; 9AD4 BEQ loc_9AE6 ; 방향 없음
        beq loc_9AE6
        ; 9AD6 ANDA #$0B ; 위는 없음으로 친다
        and #$0B
        ; 9AD8 BEQ loc_9AE6
        beq loc_9AE6
        ; 9ADA CLR <$1E,X ; 계속 달린다
        ldy #30
        cla
        sta (rX),y
        ; 9ADD LDU #corridor_legs_run_fire ; 달리며 사격: 다리 스크립트
        ldx #<(corridor_legs_run_fire)
        stx z:rU
        ldx #>(corridor_legs_run_fire)
        stx z:rU+1
        ; 9AE0 JSR script_set_upper
        jsr script_set_upper
        ; 9AE3 JMP corridor_move
        jmp corridor_move
loc_9AE6:
        ; 9AE6 LDU #corridor_stand_fire ; 서서 사격
        ldx #<(corridor_stand_fire)
        stx z:rU
        ldx #>(corridor_stand_fire)
        stx z:rU+1
        ; 9AE9 JSR script_set_body
        jsr script_set_body
        ; 9AEC JMP loc_9828
        jmp obj_animate
