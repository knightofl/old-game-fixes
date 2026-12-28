; CODE4: translated from the arcade code b4:7E3B - b4:7EA4

; On even frames writes the 6 tiles of the current step of each object into the background video RAM.
; Locals: 0,S X and 2,S Y of the tile, 4,S video address, 6,S position in the tile list. tmp0 = tile 0-5, tmp1 = record.
bg_anim_draw:
        ; b4:7E3B LEAS <<-8,S
        tay
        tsx
        txa
        sec
        sbc #8
        tax
        txs
        tya
        ; b4:7E3D LDA <frame_count
        lda z:frame_count
        ; b4:7E3F ANDA #$01 ; odd frames: nothing, half the work is enough
        and #$01
        ; b4:7E41 BNE b4_loc_7EA2
        beq *+5
        jmp b4_loc_7EA2
        ; b4:7E43 LDX #bg_anim_recs
        ldx #<(bg_anim_recs)
        stx z:rX
        ldx #>(bg_anim_recs)
        stx z:rX+1
b4_loc_7E46:
        ; b4:7E46 LDA ,X
        lda (rX)
        ; b4:7E48 BITA #$40 ; left edge in the view; b5 is not tested, but an object left of the view fails this one as well
        bit #$40
        ; b4:7E4A BEQ b4_loc_7E9B
        bne *+5
        jmp b4_loc_7E9B
        ; b4:7E4C CLR <tmp0 ; first tile
        stz z:tmp0
        ; b4:7E4E LDY #bg_anim_steps
        ldx #<(bg_anim_steps)
        stx z:rY
        ldx #>(bg_anim_steps)
        stx z:rY+1
        ; b4:7E52 LDA <<6,X ; animation step
        ldy #6
        lda (rX),y
        ; b4:7E54 LSLA
        asl a
        ; b4:7E55 LDY A,Y
        tay
        lda (rY),y
        sta z:rT
        iny
        lda (rY),y
        sta z:rY
        lda z:rT
        sta z:rY+1
        ; b4:7E58 STY <<6,S ; list of 6 tile words
        tsx
        lda z:rY
        sta a:$2101+7,x
        lda z:rY+1
        sta a:$2101+6,x
b4_loc_7E5B:
        ; b4:7E5B LDY #bg_anim_offsets ; offset of this tile
        ldx #<(bg_anim_offsets)
        stx z:rY
        ldx #>(bg_anim_offsets)
        stx z:rY+1
        ; b4:7E5F LDB <tmp0
        ldx z:tmp0
        stx z:rB
        ; b4:7E61 LSLB  ; 2 bytes per tile
        asl z:rB
        ; b4:7E62 LDD B,Y
        ldy z:rB
        lda (rY),y
        tax
        iny
        lda (rY),y
        sta z:rB
        txa
        ; b4:7E64 STA <<1,S ; low bytes of two words; X and Y are at most $20
        tsx
        sta a:$2101+1,x
        ; b4:7E66 STB <<3,S
        tsx
        lda z:rB
        sta a:$2101+3,x
        ; b4:7E68 CLR ,S ; their high bytes
        tsx
        stz a:$2101+0,x
        ; b4:7E6A CLR <<2,S
        tsx
        stz a:$2101+2,x
        ; b4:7E6C LDD <<1,X ; X of the tile in the world
        ldy #2
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b4:7E6E ADDD ,S
        tsx
        tay
        clc
        lda z:rB
        adc a:$2101+1,x
        sta z:rB
        tya
        adc a:$2101+0,x
        ; b4:7E70 STD ,S
        tsx
        sta a:$2101+0,x
        ldy z:rB
        say
        sta a:$2101+1,x
        say
        ; b4:7E72 LDD <<3,X ; Y of the tile
        ldy #4
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b4:7E74 ADDD <<2,S
        tsx
        tay
        clc
        lda z:rB
        adc a:$2101+3,x
        sta z:rB
        tya
        adc a:$2101+2,x
        ; b4:7E76 STD <<2,S
        tsx
        sta a:$2101+2,x
        ldy z:rB
        say
        sta a:$2101+3,x
        say
        ; b4:7E78 STX <tmp1 ; X is needed for the call
        ldx z:rX
        stx z:tmp1+1
        ldx z:rX+1
        stx z:tmp1
        ; b4:7E7A LDX ,S
        tsx
        ldy a:$2101+1,x
        sty z:rX
        ldy a:$2101+0,x
        sty z:rX+1
        ; b4:7E7C LDY <<2,S
        tsx
        ldy a:$2101+3,x
        sty z:rY
        ldy a:$2101+2,x
        sty z:rY+1
        ; b4:7E7F JSR far_bg_vram_address ; in X, Y = world position; out D = video address
        jsr bg_vram_address
        ; b4:7E82 STD <<4,S
        tsx
        sta a:$2101+4,x
        ldy z:rB
        say
        sta a:$2101+5,x
        say
        ; b4:7E84 LDX <tmp1 ; back to the record
        ldx z:tmp1+1
        stx z:rX
        ldx z:tmp1
        stx z:rX+1
        ; b4:7E86 LDY <<6,S
        tsx
        ldy a:$2101+7,x
        sty z:rY
        ldy a:$2101+6,x
        sty z:rY+1
        ; b4:7E89 LDD ,Y++ ; tile word, attribute first
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        inc z:rY
        bne L494_
        inc z:rY+1
L494_:
        inc z:rY
        bne L495_
        inc z:rY+1
L495_:
        ; b4:7E8B STY <<6,S
        tsx
        tay
        lda z:rY
        sta a:$2101+7,x
        lda z:rY+1
        sta a:$2101+6,x
        tya
        ; b4:7E8E LDY <<4,S
        tsx
        ldy a:$2101+5,x
        sty z:rY
        ldy a:$2101+4,x
        sty z:rY+1
        ; b4:7E91 STD ,Y ; into the video RAM
        jsr bg_putY
        ; b4:7E93 INC <tmp0
        inc z:tmp0
        ; b4:7E95 LDB <tmp0
        ldx z:tmp0
        stx z:rB
        ; b4:7E97 CMPB #$06 ; 6 tiles
        ldx z:rB
        cpx #$06
        ; b4:7E99 BNE b4_loc_7E5B
        beq *+5
        jmp b4_loc_7E5B
b4_loc_7E9B:
        ; b4:7E9B LEAX <<8,X
        tay
        clc
        lda z:rX
        adc #8
        sta z:rX
        bcc L496_
        inc z:rX+1
L496_:
        tya
        ; b4:7E9D CMPX #$0ACD ; 2 records
        ldx z:rX+1
        cpx #$0A
        bne L497_
        ldx z:rX
        cpx #$CD
L497_:
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b4:7EA0 BNE b4_loc_7E46
        beq *+5
        jmp b4_loc_7E46
b4_loc_7EA2:
        ; b4:7EA2 LEAS <<8,S
        php
        ply
        sty z:rT
        tay
        tsx
        txa
        clc
        adc #8
        tax
        txs
        tya
        ldy z:rT
        phy
        plp
        ; b4:7EA4 RTS
        rts
