; CODE1: translated from the arcade code AE1D - AEE3

; Attack with item code 7 (kind $0E), 4 pictures; for type $0A and for anybody who carries it ($9956). In: X object. Ends with state 0
obj_attack_item_7:
        ; AE1D PSHS U
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; AE1F LDU #obj_attack_item_7_time_tbl ; row of the mission, one byte
        ldx #<(obj_attack_item_7_time_tbl)
        stx z:rU
        ldx #>(obj_attack_item_7_time_tbl)
        stx z:rU+1
        ; AE22 LDA <mission ; frames per picture by mission
        lda z:mission
        ; AE24 LEAU A,U
        php
        clx
        tay
        bpl L798_
        dex
L798_:
        clc
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        plp
        ; AE26 LDY #obj_attack_item_7_pose_tbl ; pose by step
        ldx #<(obj_attack_item_7_pose_tbl)
        stx z:rY
        ldx #>(obj_attack_item_7_pose_tbl)
        stx z:rY+1
        ; AE2A LDA <$1B,X ; b7 = running; the player's version with a turn enters here ($99D9)
        ldy #27
        lda (rX),y
        ; AE2D BMI loc_AE49
        bmi loc_AE49
        ; AE2F JSR state_begin
        jsr state_begin
loc_AE32:
        ; AE32 LDA ,Y+
        lda (rY)
        inc z:rY
        bne L799_
        inc z:rY+1
L799_:
        ; AE34 ORA <<3,X ; mirror bit
        ldy #3
        ora (rX),y
        ; AE36 STA <<2,X
        ldy #2
        sta (rX),y
        ; AE38 LDA ,U
        lda (rU)
        ; AE3A LDB <<1,X
        tax
        ldy #1
        lda (rX),y
        sta z:rB
        sax
        ; AE3C CMPB #$02 ; a player is one frame slower
        ldx z:rB
        cpx #$02
        ; AE3E BCC loc_AE41
        bcs loc_AE41
        ; AE40 INCA
        inc a
loc_AE41:
        ; AE41 STA <$19,X
        ldy #25
        sta (rX),y
        ; AE44 LDA #$8D ; sound $8D
        lda #$8D
        ; AE46 JSR far_sound_play
        rol a
        eor #1
        ror a
        jsr sound_play
loc_AE49:
        ; AE49 DEC <$19,X ; picture still running
        ldy #25
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; AE4C BNE loc_AE71
        bne loc_AE71
        ; AE4E INC <$18,X ; next picture
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; AE51 LDA <$18,X
        ldy #24
        lda (rX),y
        ; AE54 CMPA #$04 ; 4 pictures
        cmp #$04
        rol a
        eor #1
        ror a
        ; AE56 BCC loc_AE6C
        bcc loc_AE6C
        ; AE58 LDB A,Y ; pose of this step
        tay
        lda (rY),y
        sta z:rB
        ; AE5A ORB <<3,X
        lda z:rB
        ldy #3
        ora (rX),y
        sta z:rB
        ; AE5C STB <<2,X
        lda z:rB
        ldy #2
        sta (rX),y
        ; AE5E LDB ,U ; frames as at the start
        lda (rU)
        sta z:rB
        ; AE60 LDA <<1,X
        ldy #1
        lda (rX),y
        ; AE62 CMPA #$02
        cmp #$02
        rol a
        eor #1
        ror a
        ; AE64 BCC loc_AE67
        bcc loc_AE67
        ; AE66 INCB  ; player: one more
        inc z:rB
loc_AE67:
        ; AE67 STB <$19,X
        tax
        lda z:rB
        ldy #25
        sta (rX),y
        sax
        ; AE6A BRA loc_AE71
        bra loc_AE71
loc_AE6C:
        ; AE6C LDA #$00 ; state 0
        lda #$00
        ; AE6E STA <$1B,X
        ldy #27
        sta (rX),y
loc_AE71:
        ; AE71 PULS U,PC
        plx
        stx z:rU+1
        plx
        stx z:rU
        rts

; Types 4-7 attack 2: pictures $43-$46, faster in later missions, stub for b5:76FC
enemy_big_attack2:
        ; AE7B JSR bank5_or
        jsr far_s_bank5_or
        ; AE7E JSR v_enemy_attack_43 ; vector to b5:76FC
        jsr enemy_attack_43
        ; AE81 JSR bank0_select
        jsr far_s_bank0_select
        ; AE84 RTS
        rts

; Types 6 and 7 attack 3: pictures $2C-$2E, times by mission. In: X enemy. Ends with state 0
enemy_big_attack3:
        ; AE85 PSHS U
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; AE87 LDU #enemy_big_attack3_time_tbl
        ldx #<(enemy_big_attack3_time_tbl)
        stx z:rU
        ldx #>(enemy_big_attack3_time_tbl)
        stx z:rU+1
        ; AE8A LDA <mission
        lda z:mission
        ; AE8C LSLA
        asl a
        ; AE8D ADDA <mission ; 3 bytes per mission
        clc
        adc z:mission
        ; AE8F LEAU A,U
        php
        clx
        tay
        bpl L800_
        dex
L800_:
        clc
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        plp
        ; AE91 LDY #enemy_big_attack3_pose_tbl ; pose by step
        ldx #<(enemy_big_attack3_pose_tbl)
        stx z:rY
        ldx #>(enemy_big_attack3_pose_tbl)
        stx z:rY+1
        ; AE95 LDA <$1B,X
        ldy #27
        lda (rX),y
        ; AE98 BMI loc_AEA8
        bmi loc_AEA8
        ; AE9A JSR state_begin
        jsr state_begin
        ; AE9D LDA ,Y+ ; first picture with mirror bit
        lda (rY)
        inc z:rY
        bne L801_
        inc z:rY+1
L801_:
        ; AE9F ORA <<3,X
        ldy #3
        ora (rX),y
        ; AEA1 STA <<2,X
        ldy #2
        sta (rX),y
        ; AEA3 LDA ,U ; its frames
        lda (rU)
        ; AEA5 STA <$19,X
        ldy #25
        sta (rX),y
loc_AEA8:
        ; AEA8 DEC <$19,X ; picture still running
        ldy #25
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; AEAB BNE loc_AEC9
        bne loc_AEC9
        ; AEAD INC <$18,X ; next picture
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; AEB0 LDA <$18,X
        ldy #24
        lda (rX),y
        ; AEB3 CMPA #$03 ; 3 pictures
        cmp #$03
        rol a
        eor #1
        ror a
        ; AEB5 BCC loc_AEC4
        bcc loc_AEC4
        ; AEB7 LDB A,Y ; pose of this step
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; AEB9 ORB <<3,X
        tax
        lda z:rB
        ldy #3
        ora (rX),y
        sta z:rB
        sax
        ; AEBB STB <<2,X
        tax
        lda z:rB
        ldy #2
        sta (rX),y
        sax
        ; AEBD LDB A,U ; frames of this step
        tay
        tax
        lda (rU),y
        sta z:rB
        sax
        ; AEBF STB <$19,X
        tax
        lda z:rB
        ldy #25
        sta (rX),y
        sax
        ; AEC2 BRA loc_AEC9
        bra loc_AEC9
loc_AEC4:
        ; AEC4 LDA #$00 ; state 0
        lda #$00
        ; AEC6 STA <$1B,X
        ldy #27
        sta (rX),y
loc_AEC9:
        ; AEC9 PULS U,PC
        plx
        stx z:rU+1
        plx
        stx z:rU
        rts

; Type 2 attack 4: turns to the player and shoots, repeats while he is in line (chosen at b5:6ABD), stub for b5:7755
enemy_t2_attack4:
        ; AEDA JSR bank5_or
        jsr far_s_bank5_or
        ; AEDD JSR v_type2_attack_shoot ; vector to b5:7755
        jsr type2_attack_shoot
        ; AEE0 JSR bank0_select
        jsr far_s_bank0_select
        ; AEE3 RTS
        rts
