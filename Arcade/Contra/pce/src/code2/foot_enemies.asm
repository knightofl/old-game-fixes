; CODE2: 아케이드 코드 A548 - A5AB 를 옮긴 것(원본: src/main/foot_enemies.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 달리기, 하위 상태 -$0D 별. 종류 1, 2, $0B, $0C 의 마지막 상태이기도 하다
foe_run:
        ; A548 LDA <<-$0D,X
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
        ; A54A LSLA
        asl a
        ; A54B LDU #foe_run_substates
        ldx #<(foe_run_substates)
        stx z:rU
        ldx #>(foe_run_substates)
        stx z:rU+1
        ; A54E JMP [A,U]
        tax
        jmp (T_A54E,x)
foe_run_ground:
        ; A556 JSR obj_animate
        jsr obj_animate
        ; A559 JSR obj_move ; 이동
        jsr far_s_obj_move
        ; A55C JSR foe_on_ground
        jsr foe_on_ground
        ; A55F BCS loc_A5A3 ; 발밑에 바닥 있음: 계속
        bcc *+5
        jmp loc_A5A3
        ; A561 LDU #$FD00 ; 바닥 끝: 높은 점프, 프레임당 -3픽셀
        stz z:rU
        ldx #$FD
        stx z:rU+1
        ; A564 LDA <rank
        lda z:rank
        ; A566 CMPA #$03 ; 랭크 0-3:
        cmp #$03
        ; A568 BHI loc_A56D
        beq L352_
        bcs loc_A56D
L352_:
        ; A56A LDU #$FEC0 ; 낮은 점프, -1.25
        ldx #$C0
        stx z:rU
        ldx #$FE
        stx z:rU+1
loc_A56D:
        ; A56D STU ,X
        lda z:rU+1
        sta (rX)
        lda z:rU
        ldy #1
        sta (rX),y
        ; A56F LDU #foe_jump_script ; 점프 스크립트
        ldx #<(foe_jump_script)
        stx z:rU
        ldx #>(foe_jump_script)
        stx z:rU+1
        ; A572 JSR script_set
        jsr script_set
        ; A575 INC <<-$0D,X ; 하위 상태 1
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
        ; A577 RTS
        rts
foe_run_air:
        ; A578 JSR obj_animate
        jsr obj_animate
        ; A57B JSR foe_fall ; 중력과 이동
        jsr far_s_foe_fall
        ; A57E BCC loc_A5A3 ; 올라가는 중
        bcc loc_A5A3
        ; A580 JSR foe_on_ground
        jsr foe_on_ground
        ; A583 BCS loc_A596 ; 착지함
        bcs loc_A596
        ; A585 CMPA #$02 ; 맵 코드 2: 여기서 끝난다
        cmp #$02
        ; A587 BNE loc_A5A3
        bne loc_A5A3

; 사라지는 스크립트(34 프레임) 시작, 다음 하위 상태
foe_sink:
        ; A589 LDU #foe_sink_script
        ldx #<(foe_sink_script)
        stx z:rU
        ldx #>(foe_sink_script)
        stx z:rU+1
        ; A58C JSR script_set
        jsr script_set
        ; A58F LDA #$22
        lda #$22
        ; A591 STA <<5,X ; 34프레임
        ldy #5
        sta (rX),y
        ; A593 INC <<-$0D,X ; 하위 상태 2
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
        ; A595 RTS
        rts
loc_A596:
        ; A596 LDU #foe_run_script ; 달리기 스크립트로 복귀
        ldx #<(foe_run_script)
        stx z:rU
        ldx #>(foe_run_script)
        stx z:rU+1
        ; A599 JSR script_set
        jsr script_set
        ; A59C LDD #$0000
        stz z:rB
        lda #$00
        ; A59F STD ,X ; 낙하 정지
        sta (rX)
        tax
        lda z:rB
        ldy #1
        sta (rX),y
        sax
        ; A5A1 STA <<-$0D,X ; 하위 상태 0
        tax
        clc
        lda z:rX
        adc #<(-13)
        sta z:rP
        lda z:rX+1
        adc #>(-13)
        sta z:rP+1
        txa
        sta (rP)
loc_A5A3:
        ; A5A3 RTS
        rts
foe_sinking:
        ; A5A4 JSR obj_animate
        jsr obj_animate
        ; A5A7 DEC <<5,X
        ldy #5
        lda (rX),y
        dec a
        sta (rX),y
        ; A5A9 BNE loc_A5A3 ; 스크립트 끝을 기다린다
        bne loc_A5A3
        ; A5AB JMP foe_free ; 기록을 비운다
        jmp far_s_foe_free
