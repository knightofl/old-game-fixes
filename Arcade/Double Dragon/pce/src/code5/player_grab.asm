; CODE5: translated from the arcade code b5:56A5 - b5:56ED

; Player X hits a stunned enemy right in front of him: attack 0 becomes attack 7, the finishing blow (poses $2C-$2E).
; In: X = player, cur_player. Called at the start of the attacks at $9427, $98DF and $99AE.
player_finish_stunned:
        ; b5:56A5 PSHS U
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; b5:56A7 LDA ,X ; player must be active and in play
        lda (rX)
        ; b5:56A9 ANDA #$C0
        and #$C0
        ; b5:56AB CMPA #$C0
        cmp #$C0
        ; b5:56AD BNE b5_loc_56ED
        bne b5_loc_56ED
        ; b5:56AF LDY <$3C,X ; +$3C = nearest enemy
        tax
        ldy #60
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        sax
        ; b5:56B3 CMPY #$045E ; enemies; below = none
        ldx z:rY+1
        cpx #$04
        bne L545_
        ldx z:rY
        cpx #$5E
L545_:
        ; b5:56B7 BCS b5_loc_56ED
        bcc b5_loc_56ED
        ; b5:56B9 LDA <$1B,Y ; state of the enemy
        ldy #27
        lda (rY),y
        ; b5:56BC ANDA #$3F
        and #$3F
        ; b5:56BE CMPA #$03 ; state 3 = stunned
        cmp #$03
        ; b5:56C0 BNE b5_loc_56ED
        bne b5_loc_56ED
        ; b5:56C2 LDA <cur_player ; distance pair of this player: +$3A or +$3C of the enemy
        lda z:cur_player
        ; b5:56C4 LSLA
        asl a
        ; b5:56C5 TFR Y,U
        ldx z:rY
        stx z:rU
        ldx z:rY+1
        stx z:rU+1
        ; b5:56C7 LEAU <$3A,U ; x distance to this player
        tay
        clc
        lda z:rU
        adc #58
        sta z:rU
        bcc L546_
        inc z:rU+1
L546_:
        tya
        ; b5:56CA LDA A,U ; distance across; depth is not tested
        tay
        lda (rU),y
        ; b5:56CC CMPA #$20 ; 32: made useless by the next test
        cmp #$20
        ; b5:56CE BCC b5_loc_56ED
        bcs b5_loc_56ED
        ; b5:56D0 CMPA #$08 ; less than 8 pixels
        cmp #$08
        ; b5:56D2 BCC b5_loc_56ED
        bcs b5_loc_56ED
        ; b5:56D4 LDA <$1E,X ; only from attack 0
        ldy #30
        lda (rX),y
        ; b5:56D7 CMPA #$00
        cmp #$00
        ; b5:56D9 BNE b5_loc_56ED
        bne b5_loc_56ED
        ; b5:56DB LDA #$07 ; state 7 without b7: starts anew
        lda #$07
        ; b5:56DD STA <$1B,X
        ldy #27
        sta (rX),y
        ; b5:56E0 LDA #$07 ; attack 7, planned and running
        lda #$07
        ; b5:56E2 STA <$1C,X
        ldy #28
        sta (rX),y
        ; b5:56E5 STA <$1E,X
        ldy #30
        sta (rX),y
        ; b5:56E8 LDA #$00 ; attacks in a row start again
        lda #$00
        ; b5:56EA STA <$1D,X
        ldy #29
        sta (rX),y
b5_loc_56ED:
        ; b5:56ED PULS U,PC
        plx
        stx z:rU+1
        plx
        stx z:rU
        rol a
        eor #1
        ror a
        rts
