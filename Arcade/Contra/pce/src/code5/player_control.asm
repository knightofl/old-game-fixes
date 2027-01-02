; CODE5: 아케이드 코드 91C1 - 9212 를 옮긴 것(원본: src/main/player_control.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 무기가 바뀐 뒤 누르고 있는 방향에 맞는 새 몸통과 다리 그림.
player_redraw:
        ; 91C1 LDA <$2D,X
        ldy #45
        lda (rX),y
        ; 91C4 BNE loc_91F8 ; 통로 스테이지
        bne loc_91F8
        ; 91C6 LDA <cur_input
        lda z:cur_input
        ; 91C8 BITA #$0F
        bit #$0F
        ; 91CA BEQ loc_91EB
        beq loc_91EB
        ; 91CC ANDA #$0B ; 왼쪽, 오른쪽 또는 아래
        and #$0B
        ; 91CE BEQ loc_91DE
        beq loc_91DE
        ; 91D0 JSR player_anim_body
        jsr far_s_player_anim_body
        ; 91D3 LDA <<-$0F,X
        tax
        clc
        lda z:rX
        adc #<(-15)
        sta z:rP
        lda z:rX+1
        adc #>(-15)
        sta z:rP+1
        txa
        lda (rP)
        ; 91D5 BNE loc_9212 ; 엎드림: 다리 없음
        bne loc_9212
        ; 91D7 LDU #player_legs_run ; 다리, 달리기
        ldx #<(player_legs_run)
        stx z:rU
        ldx #>(player_legs_run)
        stx z:rU+1
        ; 91DA JSR script_set_upper
        jsr far_s_script_set_upper
        ; 91DD RTS
        rts
loc_91DE:
        ; 91DE LDU #player_body_up ; 몸통, 총은 위로
        ldx #<(player_body_up)
        stx z:rU
        ldx #>(player_body_up)
        stx z:rU+1
        ; 91E1 JSR script_set_body
        jsr far_s_script_set_body
        ; 91E4 LDU #player_legs_up ; 다리, 서기
        ldx #<(player_legs_up)
        stx z:rU
        ldx #>(player_legs_up)
        stx z:rU+1
        ; 91E7 JSR script_set_upper
        jsr far_s_script_set_upper
        ; 91EA RTS
        rts
loc_91EB:
        ; 91EB LDU #player_body_stand ; 몸통, 서기
        ldx #<(player_body_stand)
        stx z:rU
        ldx #>(player_body_stand)
        stx z:rU+1
        ; 91EE JSR script_set_body
        jsr far_s_script_set_body
        ; 91F1 LDU #player_legs_stand ; 다리, 서기
        ldx #<(player_legs_stand)
        stx z:rU
        ldx #>(player_legs_stand)
        stx z:rU+1
        ; 91F4 JSR script_set_upper
        jsr far_s_script_set_upper
        ; 91F7 RTS
        rts
loc_91F8:
        ; 91F8 LDA <cur_input
        lda z:cur_input
        ; 91FA ANDA #$0B
        and #$0B
        ; 91FC BEQ loc_920C
        beq loc_920C
        ; 91FE JSR corridor_anim_body
        jsr corridor_anim_body
        ; 9201 LDA <<-$0F,X
        tax
        clc
        lda z:rX
        adc #<(-15)
        sta z:rP
        lda z:rX+1
        adc #>(-15)
        sta z:rP+1
        txa
        lda (rP)
        ; 9203 BNE loc_9212
        bne loc_9212
        ; 9205 LDU #player_legs_run ; 다리, 달리기
        ldx #<(player_legs_run)
        stx z:rU
        ldx #>(player_legs_run)
        stx z:rU+1
        ; 9208 JSR script_set_upper
        jsr far_s_script_set_upper
        ; 920B RTS
        rts
loc_920C:
        ; 920C LDU #player_stand_back ; 통로: 뒤에서 본 모습
        ldx #<(player_stand_back)
        stx z:rU
        ldx #>(player_stand_back)
        stx z:rU+1
        ; 920F JSR script_set_body
        jsr far_s_script_set_body
loc_9212:
        ; 9212 RTS
        rts
