; CODE1: translated from the arcade code 9949 - 99FB

; Attack $0E (button 3 with weapon code 2 or 7): swing the weapon, 4 poses. The item stays in the hand. In: X object, also enemies.
; Code 7 has a routine of its own with other poses and a speed by mission
attack_swing_weapon:
        ; 9949 PSHS U
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; 994B LDA <$21,X ; weapon code, 0 = nothing any more: state 0
        ldy #33
        lda (rX),y
        ; 994E LBEQ loc_99A3
        bne *+5
        jmp loc_99A3
        ; 9952 CMPA #$07 ; code 7 = item kind $0E
        cmp #$07
        ; 9954 BNE loc_995B
        bne loc_995B
        ; 9956 JSR obj_attack_item_7
        rol a
        eor #1
        ror a
        jsr obj_attack_item_7
        ; 9959 PULS U,PC
        plx
        stx z:rU+1
        plx
        stx z:rU
        rts
loc_995B:
        ; 995B LDY #attack_swing_seq
        ldx #<(attack_swing_seq)
        stx z:rY
        ldx #>(attack_swing_seq)
        stx z:rY+1
        ; 995F LDA <$1B,X ; state byte, b7 = running
        ldy #27
        lda (rX),y
        ; 9962 BMI swing_run
        bmi swing_run
        ; 9964 JSR state_begin ; first call
        jsr state_begin
swing_begin:
        ; 9967 LDA ,Y+ ; first pose; also entered from attack $0F after the turn
        lda (rY)
        inc z:rY
        bne L752_
        inc z:rY+1
L752_:
        ; 9969 ORA <<3,X
        ldy #3
        ora (rX),y
        ; 996B STA <<2,X
        ldy #2
        sta (rX),y
        ; 996D LDA ,Y ; calls of the pose
        lda (rY)
        ; 996F LDB <<1,X ; type
        tax
        ldy #1
        lda (rX),y
        sta z:rB
        sax
        ; 9971 CMPB #$02
        ldx z:rB
        cpx #$02
        ; 9973 BCC loc_9976
        bcs loc_9976
        ; 9975 INCA  ; a player is one frame slower per step
        inc a
loc_9976:
        ; 9976 STA <$19,X
        ldy #25
        sta (rX),y
        ; 9979 LDA #$8E ; sound $8E
        lda #$8E
        ; 997B JSR far_sound_play
        rol a
        eor #1
        ror a
        jsr sound_play
swing_run:
        ; 997E DEC <$19,X ; calls left in this pose
        ldy #25
        lda (rX),y
        dec a
        sta (rX),y
        ; 9981 BNE loc_99A8
        bne loc_99A8
        ; 9983 INC <$18,X ; next step
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; 9986 LDA <$18,X
        ldy #24
        lda (rX),y
        ; 9989 CMPA #$04 ; four poses
        cmp #$04
        ; 998B BCC loc_99A3
        bcs loc_99A3
        ; 998D LSLA  ; 2 bytes per step
        asl a
        ; 998E LDB A,Y
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; 9990 ORB <<3,X
        tax
        lda z:rB
        ldy #3
        ora (rX),y
        sta z:rB
        sax
        ; 9992 STB <<2,X
        tax
        lda z:rB
        ldy #2
        sta (rX),y
        sax
        ; 9994 INCA  ; calls of the new pose
        inc a
        ; 9995 LDB A,Y
        tay
        lda (rY),y
        sta z:rB
        ; 9997 LDA <<1,X
        ldy #1
        lda (rX),y
        ; 9999 CMPA #$02 ; players get one more
        cmp #$02
        ; 999B BCC loc_999E
        bcs loc_999E
        ; 999D INCB
        inc z:rB
loc_999E:
        ; 999E STB <$19,X
        lda z:rB
        ldy #25
        sta (rX),y
        ; 99A1 BRA loc_99A8
        bra loc_99A8
loc_99A3:
        ; 99A3 LDA #$00 ; over: state 0
        lda #$00
        ; 99A5 STA <$1B,X
        ldy #27
        sta (rX),y
loc_99A8:
        ; 99A8 LDA <<1,X ; player only
        ldy #1
        lda (rX),y
        ; 99AA CMPA #$02
        cmp #$02
        rol a
        eor #1
        ror a
        ; 99AC BCC loc_99B4
        bcc loc_99B4
        ; 99AE JSR player_check_dazed_target ; no effect: it only acts on attack 0
        jsr far_s_player_check_dazed_target
        ; 99B1 JSR far_b5_nop_55a8
        jsr far_s_far_b5_nop_55a8
loc_99B4:
        ; 99B4 PULS U,PC
        plx
        stx z:rU+1
        plx
        stx z:rU
        rts

; Attack $0F (buttons 2 + 3 with weapon code 2 or 7): turn round, then swing the weapon. In: X player.
attack_swing_weapon_back:
        ; 99BE PSHS U
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; 99C0 LDA <$21,X ; nothing in the hand: state 0
        ldy #33
        lda (rX),y
        ; 99C3 LBEQ loc_99A3
        beq loc_99A3
        ; 99C7 CMPA #$07 ; code 7 = item kind $0E
        cmp #$07
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; 99C9 BNE loc_99E9
        bne loc_99E9
        ; 99CB LDY #obj_attack_item_7_pose_tbl ; carried item code 7: poses and per mission step time
        ldx #<(obj_attack_item_7_pose_tbl)
        stx z:rY
        ldx #>(obj_attack_item_7_pose_tbl)
        stx z:rY+1
        ; 99CF LDU #obj_attack_item_7_time_tbl
        ldx #<(obj_attack_item_7_time_tbl)
        stx z:rU
        ldx #>(obj_attack_item_7_time_tbl)
        stx z:rU+1
        ; 99D2 LDA <mission ; speed by mission
        lda z:mission
        ; 99D4 LEAU A,U
        php
        clx
        tay
        bpl L753_
        dex
L753_:
        clc
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        plp
        ; 99D6 LDA <$1B,X ; state byte
        ldy #27
        lda (rX),y
        ; 99D9 LBMI loc_AE49 ; running: continue in obj_attack_item_7
        bpl *+5
        jmp loc_AE49
        ; 99DD JSR state_begin
        jsr state_begin
        ; 99E0 LDA <<3,X ; turn round
        ldy #3
        lda (rX),y
        ; 99E2 EORA #$80
        eor #$80
        ; 99E4 STA <<3,X
        ldy #3
        sta (rX),y
        ; 99E6 JMP loc_AE32 ; continue with the first pose at $AE32
        bra loc_AE32
loc_99E9:
        ; 99E9 LDY #attack_swing_seq ; weapon code 2
        ldx #<(attack_swing_seq)
        stx z:rY
        ldx #>(attack_swing_seq)
        stx z:rY+1
        ; 99ED LDA <$1B,X
        ldy #27
        lda (rX),y
        ; 99F0 BMI swing_run ; running: same as attack $0E
        bpl *+5
        jmp swing_run
        ; 99F2 JSR state_begin
        jsr state_begin
        ; 99F5 LDA <<3,X ; turn round
        ldy #3
        lda (rX),y
        ; 99F7 EORA #$80
        eor #$80
        ; 99F9 STA <<3,X
        ldy #3
        sta (rX),y
        ; 99FB JMP swing_begin
        jmp swing_begin
