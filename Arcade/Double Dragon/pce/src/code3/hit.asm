; CODE3: translated from the arcade code b0:67EC - b0:681A

; X was in state 6, 8, 9 or $0A (tmp0) and its partner is in state $0C (hidden): X goes to state 0 instead of the reaction and so
; lets go. The damage is still subtracted. In: X, tmp0 = old state. Changes A, Y.
hit_release_partner:
        ; b0:67EC LDA <$1B,X
        ldy #27
        lda (rX),y
        ; b0:67EF CMPA #$0A ; now held itself: nothing to release
        cmp #$0A
        ; b0:67F1 BEQ b0_loc_680B
        beq b0_loc_680B
        ; b0:67F3 LDY <$2D,X ; Y = partner
        ldy #45
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; b0:67F7 LDA <tmp0
        lda z:tmp0
        ; b0:67F9 ANDA #$7F
        and #$7F
        ; b0:67FB CMPA #$09 ; 9 = holds from behind
        cmp #$09
        ; b0:67FD BEQ b0_loc_680C
        beq b0_loc_680C
        ; b0:67FF CMPA #$0A ; $0A = held
        cmp #$0A
        ; b0:6801 BEQ b0_loc_680C
        beq b0_loc_680C
        ; b0:6803 CMPA #$06 ; 6 = holds from the front
        cmp #$06
        ; b0:6805 BEQ b0_loc_680C
        beq b0_loc_680C
        ; b0:6807 CMPA #$08 ; 8 = attack out of the hold
        cmp #$08
        ; b0:6809 BEQ b0_loc_680C
        beq b0_loc_680C
b0_loc_680B:
        ; b0:680B RTS  ; X held nobody
        rts
b0_loc_680C:
        ; b0:680C LDA <$1B,Y
        ldy #27
        lda (rY),y
        ; b0:680F ANDA #$7F
        and #$7F
        ; b0:6811 CMPA #$0C ; $0C = hidden, drawn by X
        cmp #$0C
        ; b0:6813 BNE b0_loc_680B ; partner is free already
        bne b0_loc_680B
        ; b0:6815 LDA #$00 ; state 0
        lda #$00
        ; b0:6817 STA <$1B,X
        ldy #27
        sta (rX),y
        ; b0:681A RTS
        rts
