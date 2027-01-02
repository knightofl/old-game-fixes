; CODE1: 아케이드 코드 B465 - B6FC 를 옮긴 것(원본: src/main/foes_corridor.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 모든 통로 보병의 상태 -1: 위로 튕김; 다음 상태 -2
cfoe_die_start:
        ; B465 LDU #cfoe_die_script
        ldx #<(cfoe_die_script)
        stx z:rU
        ldx #>(cfoe_die_script)
        stx z:rU+1
        ; B468 JSR script_set
        jsr far_s_script_set
        ; B46B LDD #$FDC0 ; y 속도 -2.25: 위로
        ldx #$C0
        stx z:rB
        lda #$FD
        ; B46E STD ,X
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        ; B470 LDD #$FFC0 ; 왼쪽으로 1/4픽셀
        ldx #$C0
        stx z:rB
        lda #$FF
        ; B473 STD <<-2,X
        tax
        clc
        lda z:rX
        adc #<(-2)
        sta z:rP
        lda z:rX+1
        adc #>(-2)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
        ; B475 LDD #$301A ; 48 프레임 뒤 비움, 26 동안 떨어짐
        ldx #$1A
        stx z:rB
        lda #$30
        ; B478 STD <<5,X
        ldy #5
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; B47A DEC <<-$0E,X ; 상태 -2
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
        dec a
        sta (rP)
loc_B47C:
        ; B47C RTS
        rts

; 상태 -2: 낙하. 통로 옆에 닿거나 시간이 다 되면 기록을 비운다
cfoe_dying:
        ; B47D LDA <<-$0C,X
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        lda (rP)
        ; B47F BPL loc_B489
        bpl loc_B489
        ; B481 CMPA #$9D ; 오른쪽 경계 $9D
        cmp #$9D
        ; B483 LBCC foe_free
        bcc *+5
        jmp foe_free
        ; B487 BRA loc_B48F
        bra loc_B48F
loc_B489:
        ; B489 CMPA #$43 ; 왼쪽 경계 $43
        cmp #$43
        ; B48B LBLS foe_free
        bcs *+5
        jmp foe_free
        bne *+5
        jmp foe_free
loc_B48F:
        ; B48F JSR obj_animate
        jsr far_s_obj_animate
        ; B492 DEC <<5,X
        ldy #5
        lda (rX),y
        dec a
        sta (rX),y
        ; B494 LBEQ foe_free ; 시간이 다 됨
        bne *+5
        jmp foe_free
        ; B498 DEC <<6,X
        ldy #6
        lda (rX),y
        dec a
        sta (rX),y
        ; B49A BMI loc_B47C ; 가만히 누워 있음
        bmi loc_B47C
        ; B49C JMP foe_fall ; 떨어짐
        jmp foe_fall
cfoe4_runner:
        ; B49F LDU #cfoe4_states
        ldx #<(cfoe4_states)
        stx z:rU
        ldx #>(cfoe4_states)
        stx z:rU+1
        ; B4A2 LSLB
        asl z:rB
        ; B4A3 JMP [B,U]
        ldx z:rB
        inx
        inx
        inx
        inx
        jmp (T_B4A3,x)

; 종류 $20: 고정된 높이로 달려와 표적이 x로 16 픽셀 이내면 뛰어내린다. 관찰: 밝은색 병사, 스테이지 5
foe20_diver:
        ; B590 LDU #foe20_states
        ldx #<(foe20_states)
        stx z:rU
        ldx #>(foe20_states)
        stx z:rU+1
        ; B593 LSLB
        asl z:rB
        ; B594 JMP [B,U]
        ldx z:rB
        inx
        inx
        inx
        inx
        jmp (T_B594,x)

; 종류 $21 의 시작이기도 하다
foe20_start:
        ; B59E LDD #$0140 ; 프레임당 1.25 픽셀
        ldx #$40
        stx z:rB
        lda #$01
        ; B5A1 TST <<-3,X
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sax
        ; B5A3 BMI loc_B5A8
        bmi loc_B5A8
        ; B5A5 LDD #$FEC0 ; 왼쪽으로
        ldx #$C0
        stx z:rB
        lda #$FE
loc_B5A8:
        ; B5A8 STD <<-2,X
        tax
        clc
        lda z:rX
        adc #<(-2)
        sta z:rP
        lda z:rX+1
        adc #>(-2)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
        ; B5AA LDD #$0000 ; y 속도 없음
        stz z:rB
        lda #$00
        ; B5AD STD ,X
        sta (rX)
        tax
        lda z:rB
        ldy #1
        sta (rX),y
        sax
        ; B5AF STA <$32,X ; +$32 = 0: 부분 3의 h 속도 상위 바이트. 이 보병은 쓰지 않는다
        ldy #50
        sta (rX),y
        ; B5B2 LDU #foe20_run_script
        ldx #<(foe20_run_script)
        stx z:rU
        ldx #>(foe20_run_script)
        stx z:rU+1
        ; B5B5 JSR script_set
        jsr far_s_script_set
        ; B5B8 CLRA
        cla
        ; B5B9 STA <<8,X ; 부분 2와 3은 맞지 않는다
        ldy #8
        sta (rX),y
        ; B5BB STA <$20,X
        ldy #32
        sta (rX),y
        ; B5BE INC <<-$0E,X ; 상태 1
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
        ; B5C0 CLR <<-$0D,X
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
        ; B5C2 RTS
        rts
foe20_work:
        ; B5C3 LDA <<-$0D,X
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
        ; B5C5 LSLA
        asl a
        ; B5C6 LDU #foe20_substates
        ldx #<(foe20_substates)
        stx z:rU
        ldx #>(foe20_substates)
        stx z:rU+1
        ; B5C9 JMP [A,U]
        tax
        jmp (T_B5C9,x)
foe20_run:
        ; B5CF JSR obj_animate
        jsr far_s_obj_animate
        ; B5D2 JSR obj_move
        jsr obj_move
        ; B5D5 LDU <<9,X ; 그 표적
        ldy #9
        lda (rX),y
        sta z:rU+1
        iny
        lda (rX),y
        sta z:rU
        ; B5D7 LDA <<-$0C,X
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        lda (rP)
        ; B5D9 SUBA <<-$0C,U ; x 거리
        tax
        clc
        lda z:rU
        adc #<(-12)
        sta z:rP
        lda z:rU+1
        adc #>(-12)
        sta z:rP+1
        txa
        sec
        sbc (rP)
        ; B5DB ADDA #$10
        clc
        adc #$10
        ; B5DD CMPA #$21 ; 16 픽셀 이내?
        cmp #$21
        ; B5DF BHI loc_B601 ; 아니오
        beq L387_
        bcs loc_B601
L387_:
        ; B5E1 LDU #$0080 ; 프레임당 반 픽셀, 같은 방향
        ldx #$80
        stx z:rU
        stz z:rU+1
        ; B5E4 LDA <<-3,X
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        lda (rP)
        ; B5E6 BMI loc_B5EB
        bmi loc_B5EB
        ; B5E8 LDU #$FF80 ; -0.5픽셀
        ldx #$80
        stx z:rU
        ldx #$FF
        stx z:rU+1
loc_B5EB:
        ; B5EB STU <<-2,X
        tax
        clc
        lda z:rX
        adc #<(-2)
        sta z:rP
        lda z:rX+1
        adc #>(-2)
        sta z:rP+1
        txa
        lda z:rU+1
        sta (rP)
        lda z:rU
        ldy #1
        sta (rP),y
        ; B5ED LDD #$FE00 ; 2픽셀로 위로
        stz z:rB
        lda #$FE
        ; B5F0 STD ,X
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        ; B5F2 LDU #foe20_jump_script
        ldx #<(foe20_jump_script)
        stx z:rU
        ldx #>(foe20_jump_script)
        stx z:rU+1
        ; B5F5 JSR script_set
        jsr far_s_script_set
        ; B5F8 LDA #$80 ; 부분 2와 3이 활성이 된다
        lda #$80
        ; B5FA STA <<8,X
        ldy #8
        sta (rX),y
        ; B5FC STA <$20,X
        ldy #32
        sta (rX),y
        ; B5FF INC <<-$0D,X ; 점프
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
loc_B601:
        ; B601 RTS
        rts
foe20_fall:
        ; B602 JSR obj_animate
        jsr far_s_obj_animate
        ; B605 LDA #$20 ; 중력 $20/256, 경계 검사가 비울 때까지
        lda #$20
        ; B607 JSR obj_fall
        jsr obj_fall
        ; B60A RTS
        rts

; 종류 $21: 달려와 표적 근처에서 멈추고, 표적을 훑는 탄 3발을 쏘고 계속 달린다. 관찰: 빨간 병사, 스테이지 5
foe21_three_shots:
        ; B60B LDU #foe21_states
        ldx #<(foe21_states)
        stx z:rU
        ldx #>(foe21_states)
        stx z:rU+1
        ; B60E LSLB
        asl z:rB
        ; B60F JMP [B,U]
        ldx z:rB
        inx
        inx
        inx
        inx
        jmp (T_B60F,x)
foe21_start:
        ; B619 LDA #$03 ; 탄 3 개
        lda #$03
        ; B61B STA <<6,X
        ldy #6
        sta (rX),y
        ; B61D JSR foe20_start ; 종류 $20 과 같음
        jsr foe20_start
        ; B620 LDU #foe21_run_script
        ldx #<(foe21_run_script)
        stx z:rU
        ldx #>(foe21_run_script)
        stx z:rU+1
        ; B623 JMP script_set
        jmp far_s_script_set

; 탄 종류 $0B, 큰 물체가 쏨: 랭크를 그 물체가 시작된 때부터 센 조준탄, 최소 10
eshotB_aimed_big:
        ; B6E0 LDA <rank ; 랭크는 이 호출 동안만 바꾼다
        lda z:rank
        ; B6E2 PSHS A
        pha
        ; B6E4 LDB boss_level ; 물체가 시작된 때의 랭크
        ldx a:boss_level
        stx z:rB
        ; B6E7 CMPB #$0A
        ldx z:rB
        cpx #$0A
        ; B6E9 BCC loc_B6ED
        bcs loc_B6ED
        ; B6EB LDB #$0A ; 최소 10
        ldx #$0A
        stx z:rB
loc_B6ED:
        ; B6ED STB <tmp54
        ldx z:rB
        stx z:tmp54
        ; B6EF SUBA boss_level ; 그 뒤로 오른 만큼 ...
        sec
        sbc a:boss_level
        ; B6F2 ADDA <tmp54 ; ... 거기에 더한다
        clc
        adc z:tmp54
        ; B6F4 STA <rank
        sta z:rank
        ; B6F6 BSR eshot_aimed ; 탄을 실행
        jsr far_s_eshot_aimed
        ; B6F8 PULS A ; 실제 랭크로 복귀
        pla
        ; B6FA STA <rank
        sta z:rank
        ; B6FC RTS
        rts
