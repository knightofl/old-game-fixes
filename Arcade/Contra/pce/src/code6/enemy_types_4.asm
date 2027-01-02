; CODE6: 아케이드 코드 EB38 - EC87 를 옮긴 것(원본: src/main/enemy_types_4.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 유형 3A, 상태 6: 멈춤.
boss_3a_pause:
        ; EB38 DEC <$15,X
        ldy #21
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; EB3B BNE loc_EB4A
        bne loc_EB4A
        ; EB3D INC <<-$0E,X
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
        ; EB3F LDB #$4C ; 소리 번호 $4C
        ldx #$4C
        stx z:rB
        ; EB41 JSR sound_request
        jsr far_s_sound_request
        ; EB44 LDU #PALETTE ; 페이드는 색 0에서 시작한다
        ldx #<(PALETTE)
        stx z:rU
        ldx #>(PALETTE)
        stx z:rU+1
        ; EB47 STU fade_ptr
        ldx z:rU
        stx a:fade_ptr+1
        ldx z:rU+1
        stx a:fade_ptr
loc_EB4A:
        ; EB4A RTS
        rts

; 유형 2F, 상태 1: x가 $10-$D8이 될 때까지 기다린다.
hatch_2f_wait:
        ; EBA6 LDU #hatch_2f_window
        ldx #<(hatch_2f_window)
        stx z:rU
        ldx #>(hatch_2f_window)
        stx z:rU+1
        ; EBA9 JMP wait_window_then_hittable
        jmp far_s_wait_window_then_hittable

; 종류 37, 상태 0.
egg_37_init:
        ; EC78 LDU #egg_37_anims
        ldx #<(egg_37_anims)
        stx z:rU
        ldx #>(egg_37_anims)
        stx z:rU+1
        ; EC7B JMP egg_init_common
        jmp far_s_egg_init_common

; 종류 37, 상태 3.
egg_37_open:
        ; EC7E LDU #egg_37_script ; 유형 $39을 만든다
        ldx #<(egg_37_script)
        stx z:rU
        ldx #>(egg_37_script)
        stx z:rU+1
        ; EC81 JMP egg_open_common
        jmp far_s_egg_open_common

; 종류 37, 상태 4.
egg_37_run:
        ; EC84 LDU #egg_37_script
        ldx #<(egg_37_script)
        stx z:rU
        ldx #>(egg_37_script)
        stx z:rU+1
        ; EC87 JMP egg_run_common
        jmp far_s_egg_run_common
