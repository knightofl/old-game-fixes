; CODE2: translated from the arcade code b5:6ED3 - b5:7201

; Enter enemy X into one of the two distance lists of player 1. In: +$3A/+$3B = distance across and in depth ($FF at most), enemy_index.
; Pairs (distance, enemy number): nearer than $40 across -> at $0081 with the squared distance / 256, else at $0094 with the distance across.
; Every second pass, from b1:5734 or rank_add_nearer. Changes D, Y.
rank_add_p1:
        ; b5:6ED3 LDA <$3A,X
        ldy #58
        lda (rX),y
        ; b5:6ED6 CMPA #$40 ; 64 pixels across
        cmp #$40
        ; b5:6ED8 BCC b5_loc_6F01 ; nearer than $40: list of the squared distance (high byte), at $0081
        bcs b5_loc_6F01
        ; b5:6EDA TFR A,B
        sta z:rB
        ; b5:6EDC MUL  ; dx * dx
        jsr mul8
        ; b5:6EDD PSHS B,A
        ldx z:rB
        phx
        pha
        ; b5:6EDF LDA <$3B,X
        ldy #59
        lda (rX),y
        ; b5:6EE2 TFR A,B
        sta z:rB
        ; b5:6EE4 MUL  ; dy * dy
        jsr mul8
        ; b5:6EE5 ADDD ,S ; can exceed $FFFF when dy is above $F7: the carry is lost and the enemy counts as very near
        tsx
        tay
        clc
        lda z:rB
        adc a:$2101+1,x
        tya
        adc a:$2101+0,x
        ; b5:6EE7 PSHS A ; high byte = squared distance / 256
        pha
        ; b5:6EE9 LDY #$0081 ; near list of player 1
        ldx #$81
        stx z:rY
        stz z:rY+1
        ; b5:6EED LDA <near_p1_n ; entries so far
        lda z:near_p1_n
        ; b5:6EEF LDB #$02 ; 2 bytes per entry
        ldx #$02
        stx z:rB
        ; b5:6EF1 MUL
        jsr mul8
        ; b5:6EF2 LEAY D,Y
        php
        tax
        clc
        lda z:rB
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        plp
        ; b5:6EF4 PULS A
        pla
        ; b5:6EF6 STA ,Y+ ; distance code
        sta (rY)
        inc z:rY
        bne L680_
        inc z:rY+1
L680_:
        ; b5:6EF8 LDA enemy_index
        lda a:enemy_index
        ; b5:6EFB STA ,Y ; number of the enemy
        sta (rY)
        ; b5:6EFD INC <near_p1_n
        inc z:near_p1_n
        ; b5:6EFF PULS A,B,PC ; drops the saved dx * dx
        pla
        plx
        stx z:rB
        rts
b5_loc_6F01:
        ; b5:6F01 PSHS A ; far list: plain distance across
        pha
        ; b5:6F03 LDY #$0094
        ldx #$94
        stx z:rY
        stz z:rY+1
        ; b5:6F07 LDA <far_p1_n ; entries so far
        lda z:far_p1_n
        ; b5:6F09 LDB #$02
        ldx #$02
        stx z:rB
        ; b5:6F0B MUL
        jsr mul8
        ; b5:6F0C LEAY D,Y
        php
        tax
        clc
        lda z:rB
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        plp
        ; b5:6F0E PULS A
        pla
        ; b5:6F10 STA ,Y+ ; distance
        sta (rY)
        inc z:rY
        bne L681_
        inc z:rY+1
L681_:
        ; b5:6F12 LDA enemy_index
        lda a:enemy_index
        ; b5:6F15 STA ,Y ; number of the enemy
        sta (rY)
        ; b5:6F17 INC <far_p1_n
        inc z:far_p1_n
        ; b5:6F19 RTS
        rts

; The same for player 2 with +$3C/+$3D, near list at $00A7, far list at $00BA
rank_add_p2:
        ; b5:6F1A LDA <$3C,X
        ldy #60
        lda (rX),y
        ; b5:6F1D CMPA #$40 ; 64 pixels across
        cmp #$40
        ; b5:6F1F BCC b5_loc_6F48
        bcs b5_loc_6F48
        ; b5:6F21 TFR A,B
        sta z:rB
        ; b5:6F23 MUL  ; dx * dx
        jsr mul8
        ; b5:6F24 PSHS B,A
        ldx z:rB
        phx
        pha
        ; b5:6F26 LDA <$3D,X
        ldy #61
        lda (rX),y
        ; b5:6F29 TFR A,B
        sta z:rB
        ; b5:6F2B MUL  ; dy * dy
        jsr mul8
        ; b5:6F2C ADDD ,S ; the carry is lost here too
        tsx
        tay
        clc
        lda z:rB
        adc a:$2101+1,x
        tya
        adc a:$2101+0,x
        ; b5:6F2E PSHS A ; squared distance / 256
        pha
        ; b5:6F30 LDY #$00A7 ; near list of player 2
        ldx #$A7
        stx z:rY
        stz z:rY+1
        ; b5:6F34 LDA <near_p2_n ; entries so far
        lda z:near_p2_n
        ; b5:6F36 LDB #$02
        ldx #$02
        stx z:rB
        ; b5:6F38 MUL
        jsr mul8
        ; b5:6F39 LEAY D,Y
        php
        tax
        clc
        lda z:rB
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        plp
        ; b5:6F3B PULS A
        pla
        ; b5:6F3D STA ,Y+ ; distance code
        sta (rY)
        inc z:rY
        bne L682_
        inc z:rY+1
L682_:
        ; b5:6F3F LDA enemy_index
        lda a:enemy_index
        ; b5:6F42 STA ,Y ; number of the enemy
        sta (rY)
        ; b5:6F44 INC <near_p2_n
        inc z:near_p2_n
        ; b5:6F46 PULS A,B,PC
        pla
        plx
        stx z:rB
        rts
b5_loc_6F48:
        ; b5:6F48 PSHS A ; far list
        pha
        ; b5:6F4A LDY #$00BA
        ldx #$BA
        stx z:rY
        stz z:rY+1
        ; b5:6F4E LDA <far_p2_n ; entries so far
        lda z:far_p2_n
        ; b5:6F50 LDB #$02
        ldx #$02
        stx z:rB
        ; b5:6F52 MUL
        jsr mul8
        ; b5:6F53 LEAY D,Y
        php
        tax
        clc
        lda z:rB
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        plp
        ; b5:6F55 PULS A
        pla
        ; b5:6F57 STA ,Y+ ; distance across
        sta (rY)
        inc z:rY
        bne L683_
        inc z:rY+1
L683_:
        ; b5:6F59 LDA enemy_index
        lda a:enemy_index
        ; b5:6F5C STA ,Y ; number of the enemy
        sta (rY)
        ; b5:6F5E INC <far_p2_n
        inc z:far_p2_n
        ; b5:6F60 RTS
        rts

; Two players: enter enemy X into the lists of the player who is nearer across; if equal the one nearer in depth, if that is equal too player 2.
rank_add_nearer:
        ; b5:6F61 LDA <$3A,X
        ldy #58
        lda (rX),y
        ; b5:6F64 CMPA <$3C,X ; distance across to player 1 and 2
        ldy #60
        cmp (rX),y
        ; b5:6F67 BEQ b5_loc_6F71
        beq b5_loc_6F71
        ; b5:6F69 LBCS rank_add_p1
        bcs *+5
        jmp rank_add_p1
        ; b5:6F6D LBCC rank_add_p2 ; always when it is not less
        bcc *+5
        jmp rank_add_p2
b5_loc_6F71:
        ; b5:6F71 LDA <$3B,X
        ldy #59
        lda (rX),y
        ; b5:6F74 CMPA <$3D,X ; equal: distance in depth
        ldy #61
        cmp (rX),y
        ; b5:6F77 LBCS rank_add_p1
        bcs *+5
        jmp rank_add_p1
        ; b5:6F7B LBCC rank_add_p2 ; always: the two branches cover all cases, nothing runs into rank_sort_all
        bcc *+5
        jmp rank_add_p2

; Sort the four distance lists, nearest first. Every 32 passes ($B9BF), just before the ranks are given out.
rank_sort_all:
        ; b5:6F7F LDY #$0081 ; near list of player 1
        ldx #$81
        stx z:rY
        stz z:rY+1
        ; b5:6F83 LDA <near_p1_n
        lda z:near_p1_n
        ; b5:6F85 CLRB  ; B = 0: player 1 decides equal distances
        stz z:rB
        clc
        ; b5:6F86 JSR rank_sort
        jsr rank_sort
        ; b5:6F89 LDY #$0094 ; far list of player 1
        ldx #$94
        stx z:rY
        stz z:rY+1
        ; b5:6F8D LDA <far_p1_n
        lda z:far_p1_n
        ; b5:6F8F CLRB
        stz z:rB
        clc
        ; b5:6F90 JSR rank_sort
        jsr rank_sort
        ; b5:6F93 LDY #$00A7 ; near list of player 2
        ldx #$A7
        stx z:rY
        stz z:rY+1
        ; b5:6F97 LDA <near_p2_n
        lda z:near_p2_n
        ; b5:6F99 LDB #$01 ; B = 1: player 2 decides
        ldx #$01
        stx z:rB
        ; b5:6F9B JSR rank_sort
        jsr rank_sort
        ; b5:6F9E LDY #$00BA ; far list of player 2
        ldx #$BA
        stx z:rY
        stz z:rY+1
        ; b5:6FA2 LDA <far_p2_n
        lda z:far_p2_n
        ; b5:6FA4 LDB #$01
        ldx #$01
        stx z:rB
        ; b5:6FA6 JSR rank_sort
        jsr rank_sort
        ; b5:6FA9 RTS
        rts

; Bubble sort of A pairs (distance, enemy number) at Y, smallest distance first. Equal distances: the smaller distance in depth goes first,
; +$3B (B = 0) or +$3D (B = 1). X, Y, U kept. Uses tmp0 = entries, tmp1/2 = list, tmp3 = pairs compared, tmp4 = swaps, tmp5 = player.
rank_sort:
        ; b5:6FAA PSHS U,Y,X
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ; b5:6FAC TSTA
        tax
        ; b5:6FAD BEQ b5_loc_700F ; empty list
        bne *+5
        jmp b5_loc_700F
        ; b5:6FAF STA <tmp0 ; entries
        sta z:tmp0
        ; b5:6FB1 STB <tmp5 ; player
        ldx z:rB
        stx z:tmp5
        ; b5:6FB3 STY <tmp1
        ldx z:rY
        stx z:tmp1+1
        ldx z:rY+1
        stx z:tmp1
b5_loc_6FB6:
        ; b5:6FB6 LDX <tmp1 ; one pass: X = entry, Y = next entry
        ldx z:tmp1+1
        stx z:rX
        ldx z:tmp1
        stx z:rX+1
        ; b5:6FB8 LEAY <<2,X
        clc
        lda z:rX
        adc #<(2)
        sta z:rY
        lda z:rX+1
        adc #>(2)
        sta z:rY+1
        ; b5:6FBA CLR <tmp3 ; no entry done, no swap
        stz z:tmp3
        ; b5:6FBC CLR <tmp4
        stz z:tmp4
b5_loc_6FBE:
        ; b5:6FBE LDA <tmp3
        lda z:tmp3
        ; b5:6FC0 INCA
        inc a
        ; b5:6FC1 CMPA <tmp0
        cmp z:tmp0
        rol a
        eor #1
        ror a
        ; b5:6FC3 BCC b5_loc_700B ; last pair done
        bcs *+5
        jmp b5_loc_700B
        ; b5:6FC5 INC <tmp3
        inc z:tmp3
        ; b5:6FC7 LDA ,Y++ ; distance of the next entry
        lda (rY)
        inc z:rY
        bne L684_
        inc z:rY+1
L684_:
        inc z:rY
        bne L685_
        inc z:rY+1
L685_:
        ; b5:6FC9 CMPA ,X++
        cmp (rX)
        php
        inc z:rX
        bne L686_
        inc z:rX+1
L686_:
        inc z:rX
        bne L687_
        inc z:rX+1
L687_:
        plp
        ; b5:6FCB BCS b5_loc_6FFB ; smaller: swap
        bcc b5_loc_6FFB
        ; b5:6FCD BNE b5_loc_7009 ; larger: right order
        bne b5_loc_6FBE
        ; b5:6FCF LDA <<-1,Y ; equal: number of the next enemy
        tax
        clc
        lda z:rY
        adc #<(-1)
        sta z:rP
        lda z:rY+1
        adc #>(-1)
        sta z:rP+1
        txa
        lda (rP)
        ; b5:6FD1 STA <tmp15
        sta z:tmp15
        ; b5:6FD3 JSR enemy_ptr_from_index
        jsr enemy_ptr_from_index
        ; b5:6FD6 LDU <ptr_0e ; U = its record
        ldx z:ptr_0e+1
        stx z:rU
        ldx z:ptr_0e
        stx z:rU+1
        ; b5:6FD8 LDB <$3B,U ; its depth distance to player 1
        ldy #59
        lda (rU),y
        sta z:rB
        ; b5:6FDB TST <tmp5
        ldx z:tmp5
        ; b5:6FDD BEQ b5_loc_6FE2
        beq b5_loc_6FE2
        ; b5:6FDF LDB <$3D,U ; or to player 2
        ldy #61
        lda (rU),y
        sta z:rB
b5_loc_6FE2:
        ; b5:6FE2 LDA <<-1,X ; number of the first enemy
        tax
        clc
        lda z:rX
        adc #<(-1)
        sta z:rP
        lda z:rX+1
        adc #>(-1)
        sta z:rP+1
        txa
        lda (rP)
        ; b5:6FE4 STA <tmp15
        sta z:tmp15
        ; b5:6FE6 JSR enemy_ptr_from_index
        jsr enemy_ptr_from_index
        ; b5:6FE9 LDU <ptr_0e ; U = its record
        ldx z:ptr_0e+1
        stx z:rU
        ldx z:ptr_0e
        stx z:rU+1
        ; b5:6FEB TST <tmp5
        ldx z:tmp5
        ; b5:6FED BEQ b5_loc_6FF6
        beq b5_loc_6FF6
        ; b5:6FEF CMPB <$3D,U ; next one not nearer in depth: right order
        lda z:rB
        ldy #61
        cmp (rU),y
        ; b5:6FF2 BCC b5_loc_7009
        bcc *+5
        jmp b5_loc_6FBE
        ; b5:6FF4 BCS b5_loc_6FFB
        bcc b5_loc_6FFB
b5_loc_6FF6:
        ; b5:6FF6 CMPB <$3B,U ; the same for player 1
        lda z:rB
        ldy #59
        cmp (rU),y
        ; b5:6FF9 BCC b5_loc_7009
        bcc *+5
        jmp b5_loc_6FBE
b5_loc_6FFB:
        ; b5:6FFB LDD <<-2,X ; swap
        tax
        clc
        lda z:rX
        adc #<(-2)
        sta z:rP
        lda z:rX+1
        adc #>(-2)
        sta z:rP+1
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
        ; b5:6FFD PSHS B,A
        ldx z:rB
        phx
        pha
        ; b5:6FFF LDD <<-2,Y
        tax
        clc
        lda z:rY
        adc #<(-2)
        sta z:rP
        lda z:rY+1
        adc #>(-2)
        sta z:rP+1
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
        ; b5:7001 STD <<-2,X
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
        ; b5:7003 PULS A,B
        pla
        plx
        stx z:rB
        ; b5:7005 STD <<-2,Y
        tax
        clc
        lda z:rY
        adc #<(-2)
        sta z:rP
        lda z:rY+1
        adc #>(-2)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
        ; b5:7007 INC <tmp4 ; count the swap
        inc z:tmp4
b5_loc_7009:
        ; b5:7009 BRA b5_loc_6FBE
        jmp b5_loc_6FBE
b5_loc_700B:
        ; b5:700B LDA <tmp4 ; until a pass has no swap
        lda z:tmp4
        ; b5:700D BNE b5_loc_6FB6 ; until a pass has no swap
        beq *+5
        jmp b5_loc_6FB6
b5_loc_700F:
        ; b5:700F PULS X,Y,U,PC
        plx
        stx z:rX+1
        plx
        stx z:rX
        plx
        stx z:rY+1
        plx
        stx z:rY
        plx
        stx z:rU+1
        plx
        stx z:rU
        rts

; Give the enemy at list entry Y its rank (tmp0) and make player 1 its target. +$39: b3-0 rank, 0 = nearest; b7 = rank already used: only
; a rank written without b7 makes the enemy choose its AI mode again ($BAB2). The enemies of rank 0-2 are noted in the player record.
; In: Y -> enemy number of the pair, tmp0 = next rank, tmp1 = entries done. Out: Y -> next pair, tmp0 + 1 (not for enemies that sit out),
; tmp1 + 1. Every 32 passes from rank_p1. Changes X, D.
rank_assign_p1:
        ; b5:7011 LDA ,Y++ ; number of the enemy; Y goes on by one pair
        lda (rY)
        inc z:rY
        bne L688_
        inc z:rY+1
L688_:
        inc z:rY
        bne L689_
        inc z:rY+1
L689_:
        ; b5:7013 STA <tmp15
        sta z:tmp15
        ; b5:7015 JSR enemy_ptr_from_index
        jsr enemy_ptr_from_index
        ; b5:7018 LDX <ptr_0e ; X = record of the enemy
        ldx z:ptr_0e+1
        stx z:rX
        ldx z:ptr_0e
        stx z:rX+1
        ; b5:701A LDA <$14,X
        ldy #20
        lda (rX),y
        ; b5:701D ANDA #$BF ; target = player 1
        and #$BF
        ; b5:701F STA <$14,X
        ldy #20
        sta (rX),y
        ; b5:7022 LDA <$39,X ; old rank without b7
        ldy #57
        lda (rX),y
        ; b5:7025 ANDA #$7F
        and #$7F
        ; b5:7027 CMPA <tmp0
        cmp z:tmp0
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:7029 BEQ b5_loc_704F ; unchanged: b7 stays set, no new decision
        beq b5_loc_704F
        ; b5:702B LDB <$17,X ; b7 of +$17 = boss: always rank 0
        tax
        ldy #23
        lda (rX),y
        sta z:rB
        sax
        ; b5:702E BPL b5_loc_7038
        bpl b5_loc_7038
        ; b5:7030 TSTA  ; boss with rank 0
        tax
        ; b5:7031 BEQ b5_loc_7087 ; has it already
        bne *+5
        jmp b5_loc_7087
        ; b5:7033 CLR <$39,X ; back to rank 0 with b7 clear: decide again; not seen, a boss starts with rank 0 and is never given another
        ldy #57
        tax
        cla
        sta (rX),y
        clc
        sax
        ; b5:7036 BRA b5_loc_7087
        jmp b5_loc_7087
b5_loc_7038:
        ; b5:7038 LDA <$38,X ; AI mode
        ldy #56
        lda (rX),y
        ; b5:703B ANDA #$7F
        and #$7F
        ; b5:703D CMPA #$06 ; AI mode 6 and state 5 keep their old rank
        cmp #$06
        ; b5:703F BEQ b5_loc_704F
        beq b5_loc_704F
        ; b5:7041 LDA <$1B,X ; state 5 = lies on the floor
        ldy #27
        lda (rX),y
        ; b5:7044 ANDA #$3F
        and #$3F
        ; b5:7046 CMPA #$05
        cmp #$05
        ; b5:7048 BEQ b5_loc_704F
        beq b5_loc_704F
        ; b5:704A LDA <tmp0 ; new rank
        lda z:tmp0
        ; b5:704C STA <$39,X ; b7 clear: decide again
        ldy #57
        sta (rX),y
b5_loc_704F:
        ; b5:704F LDD <<8,X ; height of the enemy
        ldy #9
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b5:7051 CMPD p1_z ; height of player 1
        cmp a:p1_z
        bne L690_
        ldx z:rB
        cpx a:p1_z+1
L690_:
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:7055 BEQ b5_loc_705E ; same level
        beq b5_loc_705E
        ; b5:7057 LDA #$80 ; on another level: rank 0 with b7 set, that is no new decision; it does not use up a rank
        lda #$80
        ; b5:7059 STA <$39,X
        ldy #57
        sta (rX),y
        ; b5:705C BRA b5_loc_7087
        bra b5_loc_7087
b5_loc_705E:
        ; b5:705E LDA <$39,X ; rank without b7
        ldy #57
        lda (rX),y
        ; b5:7061 ANDA #$7F
        and #$7F
        ; b5:7063 BNE b5_loc_7068
        bne b5_loc_7068
        ; b5:7065 STX p1_nearest_enemy ; +$3C of the player = nearest enemy, used for the grab from behind (b5:55B3)
        ldx z:rX
        stx a:p1_nearest_enemy+1
        ldx z:rX+1
        stx a:p1_nearest_enemy
b5_loc_7068:
        ; b5:7068 CMPA #$03 ; the first three ranks are kept in the player record
        cmp #$03
        ; b5:706A BCC b5_loc_7073
        bcs b5_loc_7073
        ; b5:706C LDX #p1_near_enemies ; list of the ranks 0-2 at +$54
        ldx #<(p1_near_enemies)
        stx z:rX
        ldx #>(p1_near_enemies)
        stx z:rX+1
        ; b5:706F LDB <<-2,Y ; Y stands behind the pair: number of the enemy
        tax
        clc
        lda z:rY
        adc #<(-2)
        sta z:rP
        lda z:rY+1
        adc #>(-2)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sta z:rB
        sax
        ; b5:7071 STB A,X
        tay
        lda z:rB
        sta (rX),y
b5_loc_7073:
        ; b5:7073 LDA <$38,X ; circling enemies (AI mode 6) do not use up a rank
        ldy #56
        lda (rX),y
        ; b5:7076 ANDA #$7F
        and #$7F
        ; b5:7078 CMPA #$06
        cmp #$06
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:707A BEQ b5_loc_7087
        beq b5_loc_7087
        ; b5:707C LDA <$1B,X ; neither do those on the floor
        ldy #27
        lda (rX),y
        ; b5:707F ANDA #$3F
        and #$3F
        ; b5:7081 CMPA #$05
        cmp #$05
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:7083 BEQ b5_loc_7087
        beq b5_loc_7087
        ; b5:7085 INC <tmp0 ; next rank
        inc z:tmp0
b5_loc_7087:
        ; b5:7087 INC <tmp1 ; next entry
        inc z:tmp1
        ; b5:7089 RTS
        rts

; The same for player 2: target bit set, height and lists of player 2. Not reached in the recorded play: only when player 2 is alone in the game
; (rank_p2 at b1:584F); with both players rank_assign_both does the work.
rank_assign_p2:
        ; b5:708A LDA ,Y++ ; number of the enemy
        lda (rY)
        inc z:rY
        bne L691_
        inc z:rY+1
L691_:
        inc z:rY
        bne L692_
        inc z:rY+1
L692_:
        ; b5:708C STA <tmp15
        sta z:tmp15
        ; b5:708E JSR enemy_ptr_from_index
        jsr enemy_ptr_from_index
        ; b5:7091 LDX <ptr_0e ; X = record of the enemy
        ldx z:ptr_0e+1
        stx z:rX
        ldx z:ptr_0e
        stx z:rX+1
        ; b5:7093 LDA <$14,X
        ldy #20
        lda (rX),y
        ; b5:7096 ORA #$40 ; target = player 2
        ora #$40
        ; b5:7098 STA <$14,X
        ldy #20
        sta (rX),y
        ; b5:709B LDA <$39,X ; old rank
        ldy #57
        lda (rX),y
        ; b5:709E ANDA #$7F
        and #$7F
        ; b5:70A0 CMPA <tmp0
        cmp z:tmp0
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:70A2 BEQ b5_loc_70C8 ; unchanged: no new decision
        beq b5_loc_70C8
        ; b5:70A4 LDB <$17,X ; b7 of +$17 = boss
        tax
        ldy #23
        lda (rX),y
        sta z:rB
        sax
        ; b5:70A7 BPL b5_loc_70B1
        bpl b5_loc_70B1
        ; b5:70A9 TSTA
        tax
        ; b5:70AA BEQ b5_loc_7100 ; has rank 0 already
        bne *+5
        jmp b5_loc_7100
        ; b5:70AC CLR <$39,X ; boss: back to rank 0, decide again
        ldy #57
        tax
        cla
        sta (rX),y
        clc
        sax
        ; b5:70AF BRA b5_loc_7100
        jmp b5_loc_7100
b5_loc_70B1:
        ; b5:70B1 LDA <$38,X ; AI mode 6 keeps the old rank
        ldy #56
        lda (rX),y
        ; b5:70B4 ANDA #$7F
        and #$7F
        ; b5:70B6 CMPA #$06
        cmp #$06
        ; b5:70B8 BEQ b5_loc_70C8
        beq b5_loc_70C8
        ; b5:70BA LDA <$1B,X ; state 5 = lies on the floor, keeps it too
        ldy #27
        lda (rX),y
        ; b5:70BD ANDA #$3F
        and #$3F
        ; b5:70BF CMPA #$05
        cmp #$05
        ; b5:70C1 BEQ b5_loc_70C8
        beq b5_loc_70C8
        ; b5:70C3 LDA <tmp0 ; new rank
        lda z:tmp0
        ; b5:70C5 STA <$39,X ; decide again
        ldy #57
        sta (rX),y
b5_loc_70C8:
        ; b5:70C8 LDD <<8,X
        ldy #9
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b5:70CA CMPD player2+$08 ; height of player 2
        cmp a:player2+$08
        bne L693_
        ldx z:rB
        cpx a:player2+$08+1
L693_:
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:70CE BEQ b5_loc_70D7
        beq b5_loc_70D7
        ; b5:70D0 LDA #$80 ; other level: rank 0, no new decision
        lda #$80
        ; b5:70D2 STA <$39,X
        ldy #57
        sta (rX),y
        ; b5:70D5 BRA b5_loc_7100
        bra b5_loc_7100
b5_loc_70D7:
        ; b5:70D7 LDA <$39,X ; rank without b7
        ldy #57
        lda (rX),y
        ; b5:70DA ANDA #$7F
        and #$7F
        ; b5:70DC BNE b5_loc_70E1
        bne b5_loc_70E1
        ; b5:70DE STX p2_nearest_enemy ; nearest enemy of player 2
        ldx z:rX
        stx a:p2_nearest_enemy+1
        ldx z:rX+1
        stx a:p2_nearest_enemy
b5_loc_70E1:
        ; b5:70E1 CMPA #$03 ; ranks 0-2 are kept in the player record
        cmp #$03
        ; b5:70E3 BCC b5_loc_70EC
        bcs b5_loc_70EC
        ; b5:70E5 LDX #p2_near_enemies
        ldx #<(p2_near_enemies)
        stx z:rX
        ldx #>(p2_near_enemies)
        stx z:rX+1
        ; b5:70E8 LDB <<-2,Y ; number of the enemy
        tax
        clc
        lda z:rY
        adc #<(-2)
        sta z:rP
        lda z:rY+1
        adc #>(-2)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sta z:rB
        sax
        ; b5:70EA STB A,X
        tay
        lda z:rB
        sta (rX),y
b5_loc_70EC:
        ; b5:70EC LDA <$38,X ; circling: no rank used up
        ldy #56
        lda (rX),y
        ; b5:70EF ANDA #$7F
        and #$7F
        ; b5:70F1 CMPA #$06
        cmp #$06
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:70F3 BEQ b5_loc_7100
        beq b5_loc_7100
        ; b5:70F5 LDA <$1B,X ; on the floor: no rank used up
        ldy #27
        lda (rX),y
        ; b5:70F8 ANDA #$3F
        and #$3F
        ; b5:70FA CMPA #$05
        cmp #$05
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:70FC BEQ b5_loc_7100
        beq b5_loc_7100
        ; b5:70FE INC <tmp0 ; next rank
        inc z:tmp0
b5_loc_7100:
        ; b5:7100 INC <tmp1 ; next entry
        inc z:tmp1
        ; b5:7102 RTS
        rts

; The same for two players and a merged list (near_merged, far_merged), in which the entries of the players alternate. The caller (b1:5917)
; toggles tmp4 = player after each entry, also where one list was longer: then an enemy may get the farther player as target.
; In: Y -> enemy number of the pair, tmp0 / tmp1 = next rank for player 1 / 2, tmp5 = entries done. Out: these advanced. Changes X, D.
rank_assign_both:
        ; b5:7103 LDA ,Y++ ; number of the enemy
        lda (rY)
        inc z:rY
        bne L694_
        inc z:rY+1
L694_:
        inc z:rY
        bne L695_
        inc z:rY+1
L695_:
        ; b5:7105 STA <tmp15
        sta z:tmp15
        ; b5:7107 JSR enemy_ptr_from_index
        jsr enemy_ptr_from_index
        ; b5:710A LDX <ptr_0e ; X = record of the enemy
        ldx z:ptr_0e+1
        stx z:rX
        ldx z:ptr_0e
        stx z:rX+1
        ; b5:710C LDA <tmp4
        lda z:tmp4
        ; b5:710E BNE b5_loc_7183 ; 1 = give it to player 2
        beq *+5
        jmp b5_loc_7183
        ; b5:7110 LDA <$14,X ; b6 of +$14 clear: target = player 1
        ldy #20
        lda (rX),y
        ; b5:7113 ANDA #$BF
        and #$BF
        ; b5:7115 STA <$14,X
        ldy #20
        sta (rX),y
        ; b5:7118 LDA <$39,X ; old rank
        ldy #57
        lda (rX),y
        ; b5:711B ANDA #$7F
        and #$7F
        ; b5:711D CMPA <tmp0
        cmp z:tmp0
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:711F BEQ b5_loc_7148 ; unchanged: no new decision
        beq b5_loc_7148
        ; b5:7121 LDB <$17,X ; b7 of +$17 = boss
        tax
        ldy #23
        lda (rX),y
        sta z:rB
        sax
        ; b5:7124 BPL b5_loc_7131
        bpl b5_loc_7131
        ; b5:7126 TSTA
        tax
        ; b5:7127 LBEQ b5_loc_71F0 ; has rank 0 already
        bne *+5
        jmp b5_loc_71F0
        ; b5:712B CLR <$39,X ; boss: back to rank 0, decide again (not seen)
        ldy #57
        tax
        cla
        sta (rX),y
        clc
        sax
        ; b5:712E JMP b5_loc_71F0
        jmp b5_loc_71F0
b5_loc_7131:
        ; b5:7131 LDA <$38,X ; AI mode 6 keeps the old rank
        ldy #56
        lda (rX),y
        ; b5:7134 ANDA #$7F
        and #$7F
        ; b5:7136 CMPA #$06
        cmp #$06
        ; b5:7138 BEQ b5_loc_7148
        beq b5_loc_7148
        ; b5:713A LDA <$1B,X ; state 5 = lies on the floor, keeps it too
        ldy #27
        lda (rX),y
        ; b5:713D ANDA #$3F
        and #$3F
        ; b5:713F CMPA #$05
        cmp #$05
        ; b5:7141 BEQ b5_loc_7148
        beq b5_loc_7148
        ; b5:7143 LDA <tmp0 ; new rank for player 1
        lda z:tmp0
        ; b5:7145 STA <$39,X ; decide again
        ldy #57
        sta (rX),y
b5_loc_7148:
        ; b5:7148 LDD <<8,X
        ldy #9
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b5:714A CMPD p1_z ; height of player 1
        cmp a:p1_z
        bne L696_
        ldx z:rB
        cpx a:p1_z+1
L696_:
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:714E BEQ b5_loc_7158
        beq b5_loc_7158
        ; b5:7150 LDA #$80 ; other level: rank 0, no new decision
        lda #$80
        ; b5:7152 STA <$39,X
        ldy #57
        sta (rX),y
        ; b5:7155 JMP b5_loc_71F0
        jmp b5_loc_71F0
b5_loc_7158:
        ; b5:7158 LDA <$39,X ; rank without b7
        ldy #57
        lda (rX),y
        ; b5:715B ANDA #$7F
        and #$7F
        ; b5:715D BNE b5_loc_7162
        bne b5_loc_7162
        ; b5:715F STX p1_nearest_enemy ; nearest enemy of player 1
        ldx z:rX
        stx a:p1_nearest_enemy+1
        ldx z:rX+1
        stx a:p1_nearest_enemy
b5_loc_7162:
        ; b5:7162 CMPA #$03 ; ranks 0-2 are kept in the player record
        cmp #$03
        ; b5:7164 BCC b5_loc_716D
        bcs b5_loc_716D
        ; b5:7166 LDX #p1_near_enemies
        ldx #<(p1_near_enemies)
        stx z:rX
        ldx #>(p1_near_enemies)
        stx z:rX+1
        ; b5:7169 LDB <<-2,Y ; number of the enemy
        tax
        clc
        lda z:rY
        adc #<(-2)
        sta z:rP
        lda z:rY+1
        adc #>(-2)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sta z:rB
        sax
        ; b5:716B STB A,X
        tay
        lda z:rB
        sta (rX),y
b5_loc_716D:
        ; b5:716D LDA <$38,X ; circling: no rank used up
        ldy #56
        lda (rX),y
        ; b5:7170 ANDA #$7F
        and #$7F
        ; b5:7172 CMPA #$06
        cmp #$06
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:7174 BEQ b5_loc_71F0
        bne *+5
        jmp b5_loc_71F0
        ; b5:7176 LDA <$1B,X ; on the floor: no rank used up
        ldy #27
        lda (rX),y
        ; b5:7179 ANDA #$3F
        and #$3F
        ; b5:717B CMPA #$05
        cmp #$05
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:717D BEQ b5_loc_71F0
        bne *+5
        jmp b5_loc_71F0
        ; b5:717F INC <tmp0 ; next rank of player 1
        inc z:tmp0
        ; b5:7181 BRA b5_loc_71F0
        jmp b5_loc_71F0
b5_loc_7183:
        ; b5:7183 LDA <$14,X ; b6 of +$14 set: target = player 2
        ldy #20
        lda (rX),y
        ; b5:7186 ORA #$40
        ora #$40
        ; b5:7188 STA <$14,X
        ldy #20
        sta (rX),y
        ; b5:718B LDA <$39,X ; old rank
        ldy #57
        lda (rX),y
        ; b5:718E ANDA #$7F
        and #$7F
        ; b5:7190 CMPA <tmp1
        cmp z:tmp1
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:7192 BEQ b5_loc_71B8 ; unchanged: no new decision
        beq b5_loc_71B8
        ; b5:7194 LDB <$17,X ; b7 of +$17 = boss
        tax
        ldy #23
        lda (rX),y
        sta z:rB
        sax
        ; b5:7197 BPL b5_loc_71A1
        bpl b5_loc_71A1
        ; b5:7199 TSTA
        tax
        ; b5:719A BEQ b5_loc_71F0 ; has rank 0 already
        bne *+5
        jmp b5_loc_71F0
        ; b5:719C CLR <$39,X ; boss: back to rank 0, decide again (not seen)
        ldy #57
        tax
        cla
        sta (rX),y
        clc
        sax
        ; b5:719F BRA b5_loc_71F0
        jmp b5_loc_71F0
b5_loc_71A1:
        ; b5:71A1 LDA <$38,X ; AI mode 6 keeps the old rank
        ldy #56
        lda (rX),y
        ; b5:71A4 ANDA #$7F
        and #$7F
        ; b5:71A6 CMPA #$06
        cmp #$06
        ; b5:71A8 BEQ b5_loc_71B8
        beq b5_loc_71B8
        ; b5:71AA LDA <$1B,X ; state 5 keeps it too
        ldy #27
        lda (rX),y
        ; b5:71AD ANDA #$3F
        and #$3F
        ; b5:71AF CMPA #$05
        cmp #$05
        ; b5:71B1 BEQ b5_loc_71B8
        beq b5_loc_71B8
        ; b5:71B3 LDA <tmp1 ; new rank for player 2
        lda z:tmp1
        ; b5:71B5 STA <$39,X ; decide again
        ldy #57
        sta (rX),y
b5_loc_71B8:
        ; b5:71B8 LDD <<8,X
        ldy #9
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b5:71BA CMPD player2+$08 ; height of player 2
        cmp a:player2+$08
        bne L697_
        ldx z:rB
        cpx a:player2+$08+1
L697_:
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:71BE BEQ b5_loc_71C7
        beq b5_loc_71C7
        ; b5:71C0 LDA #$80 ; other level: rank 0, no new decision
        lda #$80
        ; b5:71C2 STA <$39,X
        ldy #57
        sta (rX),y
        ; b5:71C5 BRA b5_loc_71F0
        bra b5_loc_71F0
b5_loc_71C7:
        ; b5:71C7 LDA <$39,X ; rank without b7
        ldy #57
        lda (rX),y
        ; b5:71CA ANDA #$7F
        and #$7F
        ; b5:71CC BNE b5_loc_71D1
        bne b5_loc_71D1
        ; b5:71CE STX p2_nearest_enemy ; nearest enemy of player 2
        ldx z:rX
        stx a:p2_nearest_enemy+1
        ldx z:rX+1
        stx a:p2_nearest_enemy
b5_loc_71D1:
        ; b5:71D1 CMPA #$03 ; ranks 0-2 are kept in the player record
        cmp #$03
        ; b5:71D3 BCC b5_loc_71DC
        bcs b5_loc_71DC
        ; b5:71D5 LDX #p2_near_enemies
        ldx #<(p2_near_enemies)
        stx z:rX
        ldx #>(p2_near_enemies)
        stx z:rX+1
        ; b5:71D8 LDB <<-2,Y ; number of the enemy
        tax
        clc
        lda z:rY
        adc #<(-2)
        sta z:rP
        lda z:rY+1
        adc #>(-2)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sta z:rB
        sax
        ; b5:71DA STB A,X
        tay
        lda z:rB
        sta (rX),y
b5_loc_71DC:
        ; b5:71DC LDA <$38,X ; circling: no rank used up
        ldy #56
        lda (rX),y
        ; b5:71DF ANDA #$7F
        and #$7F
        ; b5:71E1 CMPA #$06
        cmp #$06
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:71E3 BEQ b5_loc_71F0
        beq b5_loc_71F0
        ; b5:71E5 LDA <$1B,X ; on the floor: no rank used up
        ldy #27
        lda (rX),y
        ; b5:71E8 ANDA #$3F
        and #$3F
        ; b5:71EA CMPA #$05
        cmp #$05
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:71EC BEQ b5_loc_71F0
        beq b5_loc_71F0
        ; b5:71EE INC <tmp1 ; next rank of player 2
        inc z:tmp1
b5_loc_71F0:
        ; b5:71F0 INC <tmp5 ; next entry
        inc z:tmp5
        ; b5:71F2 RTS
        rts

; ptr_0e = enemies + $55 * tmp15. ptr_0e is $0E/$0F, so the number in tmp15 is overwritten. All registers kept but CC. Twin of b1:5941.
enemy_ptr_from_index:
        ; b5:71F3 PSHS Y,X,B,A
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ldx z:rB
        phx
        ; b5:71F5 LDX #enemies
        ldx #<(enemies)
        stx z:rX
        ldx #>(enemies)
        stx z:rX+1
        ; b5:71F8 LDA <tmp15 ; number of the enemy, 0-8
        lda z:tmp15
        ; b5:71FA LDB #$55 ; size of an enemy record
        ldx #$55
        stx z:rB
        ; b5:71FC MUL
        jsr mul8
        ; b5:71FD LEAX D,X
        tax
        clc
        lda z:rB
        adc z:rX
        sta z:rX
        txa
        adc z:rX+1
        sta z:rX+1
        ; b5:71FF STX <ptr_0e ; result
        ldx z:rX
        stx z:ptr_0e+1
        ldx z:rX+1
        stx z:ptr_0e
        ; b5:7201 PULS A,B,X,Y,PC
        plx
        stx z:rB
        plx
        stx z:rX+1
        plx
        stx z:rX
        rts
