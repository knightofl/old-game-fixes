; CODE5: 아케이드 코드 AA9C - AAF1 를 옮긴 것(원본: src/main/foot_enemies2.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 상태 1, 하위 상태별
foeB_run:
        ; AA9C LDU #foeB_run_substates
        ldx #<(foeB_run_substates)
        stx z:rU
        ldx #>(foeB_run_substates)
        stx z:rU+1
        ; AA9F LDA <<-$0D,X
        tax
        clc
        lda z:rX
        adc #<(-13)
        sta z:rP
        lda z:rX+1
        adc #>(-13)
        sta z:rP+1
        txa
        lda (rP)
        ; AAA1 LSLA
        asl a
        ; AAA2 JMP [A,U]
        tax
        jmp (T_AAA2,x)
foeB_run_ground:
        ; AAA8 JSR obj_animate
        jsr far_s_obj_animate
        ; AAAB DEC <<5,X
        ldy #5
        lda (rX),y
        dec a
        sta (rX),y
        ; AAAD BNE loc_AABF ; 계속 달린다
        bne loc_AABF
        ; AAAF LDU #foeB_stand_pic ; 서 있는 그림
        ldx #<(foeB_stand_pic)
        stx z:rU
        ldx #>(foeB_stand_pic)
        stx z:rU+1
        ; AAB2 JSR script_set
        jsr far_s_script_set
        ; AAB5 LDD #$0500 ; 첫 투척은 5프레임 뒤, 0회 던짐
        stz z:rB
        lda #$05
        ; AAB8 STD <<5,X
        ldy #5
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; AABA INC <<-$0E,X ; 상태 2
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
        ; AABC CLR <<-$0D,X
        tax
        clc
        lda z:rX
        adc #<(-13)
        sta z:rP
        lda z:rX+1
        adc #>(-13)
        sta z:rP+1
        txa
        cla
        sta (rP)
        ; AABE RTS
        rts
loc_AABF:
        ; AABF JSR obj_move
        jsr far_s_obj_move
        ; AAC2 JSR foe_on_ground ; 발밑에 바닥?
        jsr far_s_foe_on_ground
        ; AAC5 LBCS loc_AAD6
        bcs loc_AAD6
        ; AAC9 LDD #$FD00 ; 아니오: 점프, 프레임당 -3픽셀
        stz z:rB
        lda #$FD
        ; AACC STD ,X
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        ; AACE LDU #foe_jump_script ; 점프 스크립트
        ldx #<(foe_jump_script)
        stx z:rU
        ldx #>(foe_jump_script)
        stx z:rU+1
        ; AAD1 JSR script_set
        jsr far_s_script_set
        ; AAD4 INC <<-$0D,X ; 하위 상태 1
        tax
        clc
        lda z:rX
        adc #<(-13)
        sta z:rP
        lda z:rX+1
        adc #>(-13)
        sta z:rP+1
        txa
        lda (rP)
        inc a
        sta (rP)
loc_AAD6:
        ; AAD6 RTS
        rts
foeB_run_air:
        ; AAD7 JSR obj_animate
        jsr far_s_obj_animate
        ; AADA JSR foe_fall
        jsr far_s_foe_fall
        ; AADD BCC loc_AAF1 ; 올라가는 중
        bcc loc_AAF1
        ; AADF JSR foe_on_ground
        jsr far_s_foe_on_ground
        ; AAE2 BCC loc_AAF1 ; 착지 안 함
        bcc loc_AAF1
        ; AAE4 LDU #foe_run_script ; 착지함: 계속 달린다
        ldx #<(foe_run_script)
        stx z:rU
        ldx #>(foe_run_script)
        stx z:rU+1
        ; AAE7 JSR script_set
        jsr far_s_script_set
        ; AAEA LDD #$0000
        stz z:rB
        lda #$00
        ; AAED STD ,X ; 낙하 정지
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        ; AAEF DEC <<-$0D,X ; 하위 상태 0
        tax
        clc
        lda z:rX
        adc #<(-13)
        sta z:rP
        lda z:rX+1
        adc #>(-13)
        sta z:rP+1
        txa
        lda (rP)
        dec a
        sta (rP)
loc_AAF1:
        ; AAF1 RTS
        rts
