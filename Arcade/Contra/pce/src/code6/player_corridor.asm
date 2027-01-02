; CODE6: 아케이드 코드 9AEF - 9AF5 를 옮긴 것(원본: src/main/player_corridor.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

corridor_pose_lying:
        ; 9AEF LDU #corridor_lying_fire ; 엎드려 사격
        ldx #<(corridor_lying_fire)
        stx z:rU
        ldx #>(corridor_lying_fire)
        stx z:rU+1
        ; 9AF2 JSR script_set_body
        jsr far_s_script_set_body
        ; 9AF5 JMP loc_9828
        jmp far_s_obj_animate
