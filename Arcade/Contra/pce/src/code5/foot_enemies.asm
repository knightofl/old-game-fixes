; CODE5: 아케이드 코드 A5C7 - A621 를 옮긴 것(원본: src/main/foot_enemies.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 상태 1, 하위 상태별
foe1_run:
        ; A5C7 LDU #foe1_run_substates
        ldx #<(foe1_run_substates)
        stx z:rU
        ldx #>(foe1_run_substates)
        stx z:rU+1
        ; A5CA LDA <<-$0D,X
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
        ; A5CC LSLA
        asl a
        ; A5CD JMP [A,U]
        tax
        jmp (T_A5CD,x)
foe1_run_ground:
        ; A5D3 JSR obj_animate
        jsr far_s_obj_animate
        ; A5D6 LDA p1_pos_h ; 버그: 항상 플레이어 1의 x. 다른 종류는 표적 +9를 쓴다. 플레이어 2 혼자면 x가 0이라 보병이 화면 경계에서 멈춘다(플레이에서 7번 중 7번)
        lda a:p1_pos_h
        ; A5D9 SUBA <<-$0C,X
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        sec
        sbc (rP)
        ; A5DB ADDA #$40 ; 좌우 64 픽셀 이내?
        clc
        adc #$40
        ; A5DD CMPA #$81
        cmp #$81
        ; A5DF BHI loc_A5F1 ; 아니오
        beq L353_
        bcs loc_A5F1
L353_:
        ; A5E1 LDU #foe1_wait_pic ; 낮은 사격 자세
        ldx #<(foe1_wait_pic)
        stx z:rU
        ldx #>(foe1_wait_pic)
        stx z:rU+1
        ; A5E4 JSR script_set
        jsr far_s_script_set
        ; A5E7 LDD #$0F00 ; 첫 발은 15 프레임 뒤, 지금까지 0발(+6)
        stz z:rB
        lda #$0F
        ; A5EA STD <<5,X
        ldy #5
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; A5EC INC <<-$0E,X ; 상태 2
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
        ; A5EE CLR <<-$0D,X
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
        ; A5F0 RTS
        rts
loc_A5F1:
        ; A5F1 JSR obj_move ; 계속 달린다
        jsr far_s_obj_move
        ; A5F4 JSR foe_on_ground
        jsr far_s_foe_on_ground
        ; A5F7 BCS loc_A606 ; 아직 바닥 위
        bcs loc_A606
        ; A5F9 LDD #$FD00 ; 점프, 프레임당 -3픽셀
        stz z:rB
        lda #$FD
        ; A5FC STD ,X
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        ; A5FE LDU #foe_jump_script ; 점프 스크립트
        ldx #<(foe_jump_script)
        stx z:rU
        ldx #>(foe_jump_script)
        stx z:rU+1
        ; A601 JSR script_set
        jsr far_s_script_set
        ; A604 INC <<-$0D,X ; 하위 상태 1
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
loc_A606:
        ; A606 RTS
        rts
foe1_run_air:
        ; A607 JSR obj_animate
        jsr far_s_obj_animate
        ; A60A JSR foe_fall
        jsr far_s_foe_fall
        ; A60D BCC loc_A606 ; 올라가는 중
        bcc loc_A606
        ; A60F JSR foe_on_ground
        jsr far_s_foe_on_ground
        ; A612 BCC loc_A621 ; 착지 안 함
        bcc loc_A621
        ; A614 LDU #foe_run_gunner_script ; 착지함: 달리기 스크립트
        ldx #<(foe_run_gunner_script)
        stx z:rU
        ldx #>(foe_run_gunner_script)
        stx z:rU+1
        ; A617 JSR script_set
        jsr far_s_script_set
        ; A61A LDD #$0000
        stz z:rB
        lda #$00
        ; A61D STD ,X ; 낙하 정지
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        ; A61F DEC <<-$0D,X ; 하위 상태 0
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
loc_A621:
        ; A621 RTS
        rts
