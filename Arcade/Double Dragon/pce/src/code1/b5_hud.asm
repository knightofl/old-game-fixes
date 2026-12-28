; CODE1: translated from the arcade code b5:66CA - b5:66E0

; A hold does damage: take A off the energy of the object that +$2D of X points to (not below 0) and redraw the bars. A kept. Out: Y = partner
damage_partner:
        ; b5:66CA PSHS A
        pha
        ; b5:66CC LDY <$2D,X ; Y = the one who is held
        ldy #45
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; b5:66D0 LDA <$1F,Y ; has none left
        ldy #31
        lda (rY),y
        ; b5:66D3 BEQ b5_loc_66DD
        beq b5_loc_66DD
        ; b5:66D5 SUBA ,S
        tsx
        sec
        sbc a:$2101+0,x
        ; b5:66D7 BCC b5_loc_66DA
        bcs b5_loc_66DA
        ; b5:66D9 CLRA  ; not below 0
        cla
b5_loc_66DA:
        ; b5:66DA STA <$1F,Y
        ldy #31
        sta (rY),y
b5_loc_66DD:
        ; b5:66DD JSR hud_draw_energy
        jsr far_s_hud_draw_energy
        ; b5:66E0 PULS A,PC
        pla
        rts
