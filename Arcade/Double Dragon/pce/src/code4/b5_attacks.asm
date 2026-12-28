; CODE4: translated from the arcade code b5:759A - b5:75A6

; Item kind 8 (flash): gone after 4 calls = 8 passes. Item routine, X = item ($BC37)
item8_update:
        ; b5:759A INC <$19,X ; age
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; b5:759D LDA <$19,X
        ldy #25
        lda (rX),y
        ; b5:75A0 CMPA #$04 ; 4 calls
        cmp #$04
        rol a
        eor #1
        ror a
        ; b5:75A2 BCS b5_loc_75A6
        bcs b5_loc_75A6
        ; b5:75A4 CLR ,X ; free the record
        tax
        cla
        sta (rX)
        clc
        sax
b5_loc_75A6:
        ; b5:75A6 RTS
        rts
