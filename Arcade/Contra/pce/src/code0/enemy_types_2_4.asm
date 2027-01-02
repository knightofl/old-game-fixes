; CODE0: 아케이드 코드 E401 - E469 를 옮긴 것(원본: src/main/enemy_types_2.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 유형 1A, 상태 1: y가 0-$D0 인 동안만 동작한다.
dropper_1a_run:
        ; E401 LDU #dropper_1a_window
        ldx #<(dropper_1a_window)
        stx z:rU
        ldx #>(dropper_1a_window)
        stx z:rU+1
        ; E404 JSR in_window
        jsr in_window
        ; E407 BCC loc_E40B
        bcs *+5
        jmp enemy_free_if_outside
        ; E409 BSR dropper_1a_step
        jsr far_s_dropper_1a_step
loc_E40B:
        ; E40B JMP enemy_free_if_outside
        jmp enemy_free_if_outside

; 유형 1F, 상태 1: 기다린 뒤 해로워지고 떨어진다.
bouncer_1f_hang:
        ; E453 JSR enemy_anim_step
        jsr enemy_anim_step
        ; E456 DEC <$15,X
        ldy #21
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; E459 BNE loc_E469 ; 아직 걸려 있음
        beq *+5
        jmp enemy_free_if_outside
        ; E45B INC <<-$0E,X
        php
        tax
        clc
        lda z:rX
        adc #<(-14)
        sta z:rP
        lda z:rX+1
        adc #>(-14)
        sta z:rP+1
        txa
        lda (rP)
        inc a
        sta (rP)
        plp
        ; E45D LDA <<-$10,X
        php
        tax
        clc
        lda z:rX
        adc #<(-16)
        sta z:rP
        lda z:rX+1
        adc #>(-16)
        sta z:rP+1
        txa
        lda (rP)
        plp
        ; E45F ORA #$40 ; 맞을 수 있고 해를 준다
        ora #$40
        ; E461 STA <<-$10,X
        php
        tax
        clc
        lda z:rX
        adc #<(-16)
        sta z:rP
        lda z:rX+1
        adc #>(-16)
        sta z:rP+1
        txa
        sta (rP)
        plp
        ; E463 LDU #bouncer_1f_roll_anims ; 구르는 그림
        ldx #<(bouncer_1f_roll_anims)
        stx z:rU
        ldx #>(bouncer_1f_roll_anims)
        stx z:rU+1
        ; E466 JSR enemy_anim_start
        jsr enemy_anim_start
loc_E469:
        ; E469 JMP enemy_free_if_outside
        jmp enemy_free_if_outside
