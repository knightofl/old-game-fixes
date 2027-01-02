; CODE0: 아케이드 코드 CBA1 - CBAB 를 옮긴 것(원본: src/main/color_anim.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 적 종류 $0F: 기지 지도에서 현재 방의 표지.
enemy_0f_map_marker:
        ; CBA1 LDU #map_marker_states
        ldx #<(map_marker_states)
        stx z:rU
        ldx #>(map_marker_states)
        stx z:rU+1
        ; CBA4 JMP [B,U]
        ldx z:rB
        jmp (T_CBA4,x)

; 상태 0: 깜박이는 애니메이션을 시작한다.
map_marker_init:
        ; CBA6 INC <<-$0E,X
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
        tax
        lda (rP)
        inc a
        sta (rP)
        sax
        plp
        ; CBA8 LDU #map_marker_anims
        ldx #<(map_marker_anims)
        stx z:rU
        ldx #>(map_marker_anims)
        stx z:rU+1
        ; CBAB JMP enemy_anim_start
        jmp enemy_anim_start
