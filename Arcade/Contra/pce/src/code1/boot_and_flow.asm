; CODE1: 아케이드 코드 8473 - 8482 를 옮긴 것(원본: src/main/boot_and_flow.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 그림, 단계 2: 색 순환을 180 (16진) 프레임 동안 돌린 뒤 데모로.
picture_show:
        ; 8473 LDA <frame_count
        lda a:frame_count
        ; 8475 LSRA  ; 캐리 = 홀수 프레임
        lsr a
        ; 8476 BCC loc_8483
        bcc color_anim_step
        ; 8478 DEC <step_timer
        dec a:step_timer
        ; 847A BNE loc_8483 ; 시간이 안 지남
        bne color_anim_step
        ; 847C CLR <game_step
        stz a:game_step
        ; 847E CLR <sub_step
        stz a:sub_step
        ; 8480 INC <attract_step ; attract_step 3 = 데모
        inc a:attract_step
        ; 8482 RTS
        rts
