; CODE1: translated from the arcade code b1:5171 - b1:6117

; Turn X towards the partner at +$2D: opposite of the partner's facing. In: X object, target_side. Out: Y partner, B offset (unused).
face_partner:
        ; b1:5171 PSHS U
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; b1:5173 LDY <$2D,X
        ldy #45
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; b1:5177 LDA target_side ; b0 = target on the left
        lda a:target_side
        ; b1:517A ANDA #$01
        and #$01
        ; b1:517C LDB <<1,X
        tax
        ldy #1
        lda (rX),y
        sta z:rB
        sax
        ; b1:517E CMPB #$02 ; target_side belongs to the enemy; for a player as X it is inverted
        ldx z:rB
        cpx #$02
        ; b1:5180 BCC b1_loc_5184
        bcs b1_loc_5184
        ; b1:5182 EORA #$01
        eor #$01
b1_loc_5184:
        ; b1:5184 LDU #face_partner_tbl
        ldx #<(face_partner_tbl)
        stx z:rU
        ldx #>(face_partner_tbl)
        stx z:rU+1
        ; b1:5187 LSLA  ; 2 bytes per side
        asl a
        ; b1:5188 LDB A,U
        tay
        tax
        lda (rU),y
        sta z:rB
        sax
        ; b1:518A STB <<3,X ; replaced at b1:5193
        tax
        lda z:rB
        ldy #3
        sta (rX),y
        sax
        ; b1:518C INCA
        inc a
        ; b1:518D LDB A,U ; offset to the partner in B, not used by the callers
        tay
        lda (rU),y
        sta z:rB
        ; b1:518F LDA <<3,Y ; facing of the partner decides
        ldy #3
        lda (rY),y
        ; b1:5191 EORA #$80
        eor #$80
        ; b1:5193 STA <<3,X
        ldy #3
        sta (rX),y
        tax
        ; b1:5195 PULS U,PC ; the table value is lost
        php
        ply
        sty z:rT
        plx
        stx z:rU+1
        plx
        stx z:rU
        ldy z:rT
        phy
        plp
        rts

; X lets go of the item in its hand. Out: Y = item, free, in state 2 (falling); the caller often changes the state. Item +$1E = type of the thrower.
drop_held_item:
        ; b1:5C32 PSHS X,B,A
        ldx z:rB
        phx
        pha
        ; b1:5C34 LDY <$41,X ; item record
        ldy #65
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; b1:5C38 LDD #$0000
        stz z:rB
        lda #$00
        ; b1:5C3B STD <$41,X ; clears the item pointer, below also the item code +$21
        ldy #65
        sta (rX),y
        tax
        lda z:rB
        iny
        sta (rX),y
        sax
        ; b1:5C3E STD <$1F,Y ; item: no holder
        ldy #31
        sta (rY),y
        tax
        lda z:rB
        iny
        sta (rY),y
        sax
        ; b1:5C41 STA <$16,Y ; item: not carried
        ldy #22
        sta (rY),y
        ; b1:5C44 STA <$21,X ; empty hand
        ldy #33
        sta (rX),y
        ; b1:5C47 LDA #$02 ; item state 2
        lda #$02
        ; b1:5C49 STA <$1B,Y
        ldy #27
        sta (rY),y
        ; b1:5C4C LDA <<3,X ; item looks where the holder looks
        ldy #3
        lda (rX),y
        ; b1:5C4E STA <<3,Y
        ldy #3
        sta (rY),y
        ; b1:5C50 LDA <<1,X ; who has dropped it: score and hits depend on it
        ldy #1
        lda (rX),y
        ; b1:5C52 STA <$1E,Y
        ldy #30
        sta (rY),y
        ; b1:5C55 CMPA #$02 ; types 0 and 1 = players
        cmp #$02
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b1:5C57 BCS b1_loc_5C86 ; dropped by a player: no limit
        bcs b1_loc_5C86
        ; b1:5C59 LDA <$17,Y ; item kind without flags
        ldy #23
        lda (rY),y
        ; b1:5C5C ANDA #$1F
        and #$1F
        ; b1:5C5E CMPA #$05
        cmp #$05
        ; b1:5C60 BEQ b1_loc_5C77
        beq b1_loc_5C77
        ; b1:5C62 CMPA #$06 ; kinds 5 (dynamite) and 6 (knife) are thrown by enemies who get a new one each time
        cmp #$06
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b1:5C64 BNE b1_loc_5C86
        bne b1_loc_5C86
        ; b1:5C66 INC item6_free_n ; only one free knife (kind 6) and one free dynamite (kind 5) at a time
        inc a:item6_free_n
        ; b1:5C69 LDA item6_free_n
        lda a:item6_free_n
        ; b1:5C6C CMPA #$02 ; first free one: may stay
        cmp #$02
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b1:5C6E BCS b1_loc_5C86
        bcs b1_loc_5C86
        ; b1:5C70 DEC item6_free_n ; second one: counter back
        dec a:item6_free_n
        ; b1:5C73 CLR ,Y ; and the record is freed
        lda #0
        sta (rY)
        clc
        ; b1:5C75 BRA b1_loc_5C86
        bra b1_loc_5C86
b1_loc_5C77:
        ; b1:5C77 INC item5_free_n ; the same for dynamite
        inc a:item5_free_n
        ; b1:5C7A LDA item5_free_n
        lda a:item5_free_n
        ; b1:5C7D CMPA #$02
        cmp #$02
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b1:5C7F BCS b1_loc_5C86
        bcs b1_loc_5C86
        ; b1:5C81 DEC item5_free_n ; second one: gone
        dec a:item5_free_n
        ; b1:5C84 CLR ,Y
        lda #0
        sta (rY)
        clc
b1_loc_5C86:
        ; b1:5C86 PULS A,B,X,PC
        php
        ply
        sty z:rT
        pla
        plx
        stx z:rB
        ldy z:rT
        phy
        plp
        rts

; Steer a player in the exit walk of a mission. In: X player, Y points into exit_target_tbl: axis (0 = x, else y), then the target coordinate (word). Sets +$0D and +3.
autowalk_direction:
        ; b1:5E55 LDA ,Y
        lda (rY)
        ; b1:5E57 BNE b1_loc_5E70 ; along y
        bne b1_loc_5E70
        ; b1:5E59 CLR <<3,X ; target to the right: facing 0, direction $40
        ldy #3
        cla
        sta (rX),y
        ; b1:5E5B LDA #$40
        lda #$40
        ; b1:5E5D STA <<$0D,X
        ldy #13
        sta (rX),y
        ; b1:5E5F LDD <<1,Y ; target x
        ldy #2
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        ; b1:5E61 CMPD <<4,X
        ldy #4
        cmp (rX),y
        bne L340_
        tax
        lda z:rB
        iny
        cmp (rX),y
        sax
L340_:
        ; b1:5E64 BCC b1_loc_5E81
        bcs b1_loc_5E81
        ; b1:5E66 LDA #$C0 ; target to the left
        lda #$C0
        ; b1:5E68 STA <<$0D,X
        ldy #13
        sta (rX),y
        ; b1:5E6A LDA #$80 ; and facing left
        lda #$80
        ; b1:5E6C STA <<3,X
        ldy #3
        sta (rX),y
        tax
        ; b1:5E6E BRA b1_loc_5E90
        bra b1_loc_5E90
b1_loc_5E70:
        ; b1:5E70 CLR <<3,X ; facing right for walks in depth
        ldy #3
        cla
        sta (rX),y
        ; b1:5E72 LDA #$80 ; direction $80 = -y, towards the viewer
        lda #$80
        ; b1:5E74 STA <<$0D,X
        ldy #13
        sta (rX),y
        ; b1:5E76 LDD <<1,Y ; target y
        ldy #2
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        ; b1:5E78 CMPD <<6,X
        ldy #6
        cmp (rX),y
        bne L341_
        tax
        lda z:rB
        iny
        cmp (rX),y
        sax
L341_:
        ; b1:5E7B BCS b1_loc_5E81 ; target nearer to the viewer: done
        bcc b1_loc_5E81
        ; b1:5E7D LDA #$00 ; direction 0 = +y, away from the viewer
        lda #$00
        ; b1:5E7F STA <<$0D,X
        ldy #13
        sta (rX),y
b1_loc_5E81:
        ; b1:5E81 LDA <mission ; last mission only
        lda z:mission
        ; b1:5E83 CMPA #$03
        cmp #$03
        ; b1:5E85 BNE b1_loc_5E90
        bne b1_loc_5E90
        ; b1:5E87 TST <area_no ; before the last area
        ldx z:area_no
        ; b1:5E89 BNE b1_loc_5E90
        bne b1_loc_5E90
        ; b1:5E8B LDA #$90 ; not reached: mission 3 ends in its last area, area_no is 1 then. Direction $90, and always for player 1, also when X is player 2
        lda #$90
        ; b1:5E8D STA player1+$0D
        sta a:player1+$0D
        tax
b1_loc_5E90:
        ; b1:5E90 RTS
        php
        say
        pla
        eor #1
        pha
        say
        plp
        rts

; Random, by energy: X, held from behind by a player, breaks free. In: X = held enemy. Out: carry set = yes. For $A2EA (type 3 only).
energy_random_check:
        ; b1:60FB PSHS Y,X,B,A
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ldx z:rB
        phx
        pha
        ; b1:60FD LEAS <<-1,S
        phx
        ; b1:60FF JSR far_random
        jsr far_s_far_random
        ; b1:6102 ANDA #$0F ; not reached: needs an enemy of type 3 who is held from behind (state $0A). Random column 0-15
        and #$0F
        ; b1:6104 STA ,S
        tsx
        sta a:$2101+0,x
        ; b1:6106 LDA <$1F,X ; row = energy / 16; energy never exceeds $4F
        ldy #31
        lda (rX),y
        ; b1:6109 ANDA #$F0
        and #$F0
        ; b1:610B ORA ,S ; index in the table
        tsx
        ora a:$2101+0,x
        ; b1:610D LDY #energy_chance_tbl
        ldx #<(energy_chance_tbl)
        stx z:rY
        ldx #>(energy_chance_tbl)
        stx z:rY+1
        ; b1:6111 LDB #$10
        ldx #$10
        stx z:rB
        ; b1:6113 CMPB A,Y ; carry when the entry is $20
        tay
        lda z:rB
        cmp (rY),y
        ; b1:6115 LEAS <<1,S
        php
        ply
        sty z:rT
        plx
        ldy z:rT
        phy
        plp
        ; b1:6117 PULS A,B,X,Y,PC
        php
        ply
        sty z:rT
        pla
        plx
        stx z:rB
        plx
        stx z:rY+1
        plx
        stx z:rY
        ldy z:rT
        phy
        plp
        php
        say
        pla
        eor #1
        pha
        say
        plp
        rts
