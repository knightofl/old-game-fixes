; CODE1: translated from the arcade code A000 - A8CF

        ; A000 PSHS B
        ldx z:rB
        phx
        ; A002 LSLB
        asl z:rB
        ; A003 ADDB ,S
        tsx
        lda z:rB
        clc
        adc a:$2101+0,x
        sta z:rB
        ; A005 LEAY B,Y
        php
        lda z:rB
        clx
        tay
        bpl L764_
        dex
L764_:
        clc
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        plp
        ; A007 PULS B
        plx
        stx z:rB
        ; A009 LDA ,Y+
        lda (rY)
        inc z:rY
        bne L765_
        inc z:rY+1
L765_:
        ; A00B ORA <<3,X ; +3 b7 = facing (set = left) goes into the picture number as the mirror bit
        ldy #3
        ora (rX),y
        ; A00D STA <<2,X
        ldy #2
        sta (rX),y
        ; A00F LDA #$08 ; frames of the first picture
        lda #$08
        ; A011 STA <$19,X
        ldy #25
        sta (rX),y
        ; A014 PULS U,PC
        rts
loc_A016:
        ; A016 LDA <$43,X ; b4 of +$43 = punch button held: kick forward while held
        ldy #67
        lda (rX),y
        ; A019 ANDA #$10
        and #$10
        ; A01B BEQ loc_A045 ; no button: go on struggling
        beq loc_A045
        ; A01D LDA #$03 ; phase 3: the held player kicks forward
        lda #$03
        ; A01F STA <$2F,X
        ldy #47
        sta (rX),y
        ; A022 LDA #$02 ; +$1A = kind of blow for the sound and score code: 2 here, 5 for the break-free of phase 2
        lda #$02
        ; A024 STA <$1A,X
        ldy #26
        sta (rX),y
        ; A027 CLR <$18,X ; +$18 = step inside the new phase
        ldy #24
        cla
        sta (rX),y
        ; A02A JSR hold_pairing
        jsr hold_pairing
        ; A02D LDY #held_kick_pose_tbl ; 3 pictures per pair of fighters
        ldx #<(held_kick_pose_tbl)
        stx z:rY
        ldx #>(held_kick_pose_tbl)
        stx z:rY+1
        ; A031 PSHS B
        ldx z:rB
        phx
        ; A033 LSLB  ; B = pair * 3
        asl z:rB
        ; A034 ADDB ,S
        tsx
        lda z:rB
        clc
        adc a:$2101+0,x
        sta z:rB
        ; A036 LEAY B,Y
        php
        lda z:rB
        clx
        tay
        bpl L766_
        dex
L766_:
        clc
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        plp
        ; A038 PULS B
        plx
        stx z:rB
        ; A03A LDA ,Y+ ; first picture at once
        lda (rY)
        inc z:rY
        bne L767_
        inc z:rY+1
L767_:
        ; A03C ORA <<3,X
        ldy #3
        ora (rX),y
        ; A03E STA <<2,X
        ldy #2
        sta (rX),y
        ; A040 LDA #$08 ; 8 frames (counted in +$19), later pictures 4
        lda #$08
        ; A042 STA <$19,X
        ldy #25
        sta (rX),y
loc_A045:
        ; A045 PULS U,PC
        rts
loc_A047:
        ; A047 CMPA #$03 ; the held object is an enemy, A = its type: only type 3 can do anything, the others hang on until the holder lets go
        cmp #$03
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; A049 LBNE loc_A0FD
        beq *+5
        jmp loc_A0FD
        ; A04D JSR held_enemy_breaks_free ; not seen in the long runs: needs a type 3 enemy (boss of mission 2, three enemies of mission 3) held from behind in a two player game; forced types 3 come here
        jsr held_enemy_breaks_free
        ; A050 BCC loc_A077 ; C clear = no luck this frame
        bcc loc_A077
        ; A052 LDA #$02 ; phase 2: break free
        lda #$02
        ; A054 STA <$2F,X
        ldy #47
        sta (rX),y
        ; A057 CLR <$18,X
        ldy #24
        cla
        sta (rX),y
        ; A05A JSR hold_pairing ; B = 3 here (held type 3)
        jsr hold_pairing
        ; A05D LDY #held_break_free_pose_tbl ; same start as for a player: first picture, but 4 frames
        ldx #<(held_break_free_pose_tbl)
        stx z:rY
        ldx #>(held_break_free_pose_tbl)
        stx z:rY+1
        ; A061 PSHS B
        ldx z:rB
        phx
        ; A063 LSLB
        asl z:rB
        ; A064 ADDB ,S
        tsx
        lda z:rB
        clc
        adc a:$2101+0,x
        sta z:rB
        ; A066 LEAY B,Y
        php
        lda z:rB
        clx
        tay
        bpl L768_
        dex
L768_:
        clc
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        plp
        ; A068 PULS B
        plx
        stx z:rB
        ; A06A LDA ,Y+ ; mirror bit from the facing
        lda (rY)
        inc z:rY
        bne L769_
        inc z:rY+1
L769_:
        ; A06C ORA <<3,X
        ldy #3
        ora (rX),y
        ; A06E STA <<2,X
        ldy #2
        sta (rX),y
        ; A070 LDA #$04 ; 4 frames
        lda #$04
        ; A072 STA <$19,X
        ldy #25
        sta (rX),y
        ; A075 PULS U,PC
        rts
loc_A077:
        ; A077 LDA <player_mask ; no luck: with two players the held enemy kicks the other player when he stands close in front
        lda z:player_mask
        ; A079 ANDA #$03
        and #$03
        ; A07B CMPA #$03 ; two player game with both alive
        cmp #$03
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; A07D BNE loc_A0FD
        beq *+5
        jmp loc_A0FD
        ; A07F LDY <$2D,X ; +$2D = the holder
        ldy #45
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; A083 CMPY #player1 ; pick the player who is not the holder
        ldx z:rY+1
        cpx #>(player1)
        bne L770_
        ldx z:rY
        cpx #<(player1)
L770_:
        ; A087 BEQ loc_A08F
        beq loc_A08F
        ; A089 LDY #player1
        ldx #<(player1)
        stx z:rY
        ldx #>(player1)
        stx z:rY+1
        ; A08D BRA loc_A093
        bra loc_A093
loc_A08F:
        ; A08F LDY #player2
        ldx #<(player2)
        stx z:rY
        ldx #>(player2)
        stx z:rY+1
loc_A093:
        ; A093 LDD <<8,X ; both must stand at the same height
        ldy #9
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; A095 CMPD <<8,Y
        ldy #8
        cmp (rY),y
        bne L771_
        tax
        lda z:rB
        iny
        cmp (rY),y
        sax
L771_:
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; A098 BNE loc_A0FD
        beq *+5
        jmp loc_A0FD
        ; A09A LDD <<6,X ; and at nearly the same depth
        ldy #7
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; A09C SUBD <<6,Y
        tax
        sec
        lda z:rB
        ldy #7
        sbc (rY),y
        sta z:rB
        txa
        dey
        sbc (rY),y
        rol a
        eor #1
        ror a
        ; A09E STD <tmp0
        sta z:tmp0
        ldx z:rB
        stx z:tmp0+1
        tax
        ; A0A0 BPL loc_A0A9
        bpl loc_A0A9
        ; A0A2 LDD #$0000 ; absolute value of the depth difference
        stz z:rB
        lda #$00
        ; A0A5 SUBD <tmp0
        tax
        sec
        lda z:rB
        sbc z:tmp0+1
        sta z:rB
        txa
        sbc z:tmp0
        rol a
        eor #1
        ror a
        ; A0A7 STD <tmp0
        sta z:tmp0
        ldx z:rB
        stx z:tmp0+1
loc_A0A9:
        ; A0A9 LDD <tmp0
        ldx z:tmp0+1
        stx z:rB
        lda z:tmp0
        ; A0AB TSTA
        tax
        ; A0AC BNE loc_A0FD ; 256 or more apart
        beq *+5
        jmp loc_A0FD
        ; A0AE CMPB #$07 ; less than 7 pixels
        ldx z:rB
        cpx #$07
        rol a
        eor #1
        ror a
        ; A0B0 BCC loc_A0FD
        bcs *+5
        jmp loc_A0FD
        ; A0B2 CLR <tmp2 ; tmp2 = side of the other player: 0 = left of the enemy, 1 = right
        stz z:tmp2
        ; A0B4 LDD <<4,X ; original bug: X of the enemy minus the DEPTH (+6) of the player; +4 = X was meant (fix: $A0B6 A3 26 -> A3 24)
        ldy #5
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; A0B6 SUBD <<6,Y
        tax
        sec
        lda z:rB
        ldy #7
        sbc (rY),y
        sta z:rB
        txa
        dey
        sbc (rY),y
        rol a
        eor #1
        ror a
        ; A0B8 STD <tmp0
        sta z:tmp0
        ldx z:rB
        stx z:tmp0+1
        tax
        ; A0BA BPL loc_A0C5
        bpl loc_A0C5
        ; A0BC LDD #$0000 ; absolute value, remember the sign
        stz z:rB
        lda #$00
        ; A0BF SUBD <tmp0
        tax
        sec
        lda z:rB
        sbc z:tmp0+1
        sta z:rB
        txa
        sbc z:tmp0
        rol a
        eor #1
        ror a
        ; A0C1 STD <tmp0
        sta z:tmp0
        ldx z:rB
        stx z:tmp0+1
        ; A0C3 INC <tmp2 ; 1 = he is to the right
        inc z:tmp2
loc_A0C5:
        ; A0C5 LDD <tmp0
        ldx z:tmp0+1
        stx z:rB
        lda z:tmp0
        ; A0C7 TSTA
        tax
        ; A0C8 BNE loc_A0FD ; 256 or more
        beq *+5
        jmp loc_A0FD
        ; A0CA CMPB #$1C ; closer than 28 pixels
        ldx z:rB
        cpx #$1C
        rol a
        eor #1
        ror a
        ; A0CC BCC loc_A0FD
        bcs *+5
        jmp loc_A0FD
        ; A0CE LDY #held_kick_facing_tbl ; facing needed to look at him
        ldx #<(held_kick_facing_tbl)
        stx z:rY
        ldx #>(held_kick_facing_tbl)
        stx z:rY+1
        ; A0D2 LDA <tmp2
        lda z:tmp2
        ; A0D4 LDB <<3,X ; +3 = facing, $80 = left
        tax
        ldy #3
        lda (rX),y
        sta z:rB
        sax
        ; A0D6 CMPB A,Y
        tay
        tax
        lda z:rB
        cmp (rY),y
        sax
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; A0D8 BNE loc_A0FD ; he is behind the enemy (that is where the holder is)
        bne loc_A0FD
        ; A0DA LDA #$03 ; phase 3: kick
        lda #$03
        ; A0DC STA <$2F,X
        ldy #47
        sta (rX),y
        ; A0DF CLR <$18,X
        ldy #24
        cla
        sta (rX),y
        ; A0E2 JSR hold_pairing
        jsr hold_pairing
        ; A0E5 LDY #held_kick_pose_tbl
        ldx #<(held_kick_pose_tbl)
        stx z:rY
        ldx #>(held_kick_pose_tbl)
        stx z:rY+1
        ; A0E9 PSHS B ; first picture, as at $A02D but 4 frames
        ldx z:rB
        phx
        ; A0EB LSLB
        asl z:rB
        ; A0EC ADDB ,S
        tsx
        lda z:rB
        clc
        adc a:$2101+0,x
        sta z:rB
        ; A0EE LEAY B,Y
        php
        lda z:rB
        clx
        tay
        bpl L772_
        dex
L772_:
        clc
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        plp
        ; A0F0 PULS B
        plx
        stx z:rB
        ; A0F2 LDA ,Y+
        lda (rY)
        inc z:rY
        bne L773_
        inc z:rY+1
L773_:
        ; A0F4 ORA <<3,X ; mirror bit
        ldy #3
        ora (rX),y
        ; A0F6 STA <<2,X
        ldy #2
        sta (rX),y
        ; A0F8 LDA #$04
        lda #$04
        ; A0FA STA <$19,X ; 4 frames
        ldy #25
        sta (rX),y
loc_A0FD:
        ; A0FD PULS U,PC
        rts

; Held phase 2: three pictures of 4 frames, then the holder is knocked down and the held object is free.
; In: X held object (state $0A), +$2D holder, +$18 step, +$19 timer. Out: holder state 1 with reaction 5, X state 0.
held_break_free:
        ; A101 PSHS U
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; A103 LDU <$2D,X ; U = holder
        tax
        ldy #45
        lda (rX),y
        sta z:rU+1
        iny
        lda (rX),y
        sta z:rU
        sax
        ; A106 DEC <$19,X ; picture still running
        ldy #25
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; A109 BNE loc_A155 ; not over yet
        beq *+5
        jmp loc_A155
        ; A10B JSR hold_pairing ; B = 0-5, pair of fighters
        jsr hold_pairing
        ; A10E LDY #held_break_free_pose_tbl
        ldx #<(held_break_free_pose_tbl)
        stx z:rY
        ldx #>(held_break_free_pose_tbl)
        stx z:rY+1
        ; A112 PSHS B ; row of this pair, 3 pictures
        ldx z:rB
        phx
        ; A114 LSLB
        asl z:rB
        ; A115 ADDB ,S
        tsx
        lda z:rB
        clc
        adc a:$2101+0,x
        sta z:rB
        ; A117 LEAY B,Y
        lda z:rB
        clx
        tay
        bpl L774_
        dex
L774_:
        clc
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        ; A119 PULS B
        plx
        stx z:rB
        ; A11B INC <$18,X ; next picture
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; A11E LDA <$18,X
        ldy #24
        lda (rX),y
        ; A121 CMPA #$03
        cmp #$03
        rol a
        eor #1
        ror a
        ; A123 BCC loc_A132 ; all three shown: end of the hold
        bcc loc_A132
        ; A125 LDB A,Y
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; A127 ORB <<3,X
        tax
        lda z:rB
        ldy #3
        ora (rX),y
        sta z:rB
        sax
        ; A129 STB <<2,X
        tax
        lda z:rB
        ldy #2
        sta (rX),y
        sax
        ; A12B LDB #$04 ; 4 frames per picture
        ldx #$04
        stx z:rB
        ; A12D STB <$19,X
        tax
        lda z:rB
        ldy #25
        sta (rX),y
        sax
        ; A130 BRA loc_A155
        bra loc_A155
loc_A132:
        ; A132 LDA #$01 ; holder: state 1 (knocked down), reaction 5 = thrown backwards
        lda #$01
        ; A134 STA <$1B,U
        ldy #27
        sta (rU),y
        ; A137 LDA #$05
        lda #$05
        ; A139 STA <$22,U ; +$22 = reaction
        ldy #34
        sta (rU),y
        ; A13C LDA #$00 ; this object: state 0
        lda #$00
        ; A13E STA <$1B,X
        ldy #27
        sta (rX),y
        ; A141 LDA #$7F ; $7F = invisible: hides both for one frame, the new states set their own picture
        lda #$7F
        ; A143 STA <<2,U
        ldy #2
        sta (rU),y
        ; A145 STA <<2,X
        ldy #2
        sta (rX),y
        ; A147 LDA <$16,X ; +$16 b1, b2 = "in a hold", cleared
        ldy #22
        lda (rX),y
        ; A14A ANDA #$F9
        and #$F9
        ; A14C STA <$16,X
        ldy #22
        sta (rX),y
        ; A14F CLR <$51,X ; forget buttons collected during the hold (+$51)
        ldy #81
        tax
        cla
        sta (rX),y
        sax
        ; A152 CLR <$2F,X ; grapple phase 0
        ldy #47
        tax
        cla
        sta (rX),y
        clc
        sax
loc_A155:
        ; A155 PULS U,PC
        plx
        stx z:rU+1
        plx
        stx z:rU
        rts

; Held phase 3: kick while held, three pictures of 4 frames, then back to phase 1 (struggle).
; In: X held object, +$18 = pictures shown so far, +$19 timer. The kick hits through the normal pose tables of bank 0.
held_kick:
        ; A157 PSHS U
        ; A159 DEC <$19,X ; picture still running
        ldy #25
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; A15C BNE loc_A18B
        bne loc_A18B
        ; A15E JSR hold_pairing
        jsr hold_pairing
        ; A161 LDY #held_kick_pose_tbl
        ldx #<(held_kick_pose_tbl)
        stx z:rY
        ldx #>(held_kick_pose_tbl)
        stx z:rY+1
        ; A165 PSHS B ; row of this pair, 3 pictures
        ldx z:rB
        phx
        ; A167 LSLB
        asl z:rB
        ; A168 ADDB ,S
        tsx
        lda z:rB
        clc
        adc a:$2101+0,x
        sta z:rB
        ; A16A LEAY B,Y
        lda z:rB
        clx
        tay
        bpl L775_
        dex
L775_:
        clc
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        ; A16C PULS B
        plx
        stx z:rB
        ; A16E LDA <$18,X ; the first picture is set again here: step starts at 0
        ldy #24
        lda (rX),y
        ; A171 LDB A,Y
        tay
        lda (rY),y
        sta z:rB
        ; A173 ORB <<3,X
        lda z:rB
        ldy #3
        ora (rX),y
        sta z:rB
        ; A175 STB <<2,X
        lda z:rB
        ldy #2
        sta (rX),y
        ; A177 LDB #$04 ; 4 frames
        ldx #$04
        stx z:rB
        ; A179 STB <$19,X
        lda z:rB
        ldy #25
        sta (rX),y
        ; A17C INC <$18,X ; count it as shown
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; A17F LDA <$18,X
        ldy #24
        lda (rX),y
        ; A182 CMPA #$03 ; less than 3 shown
        cmp #$03
        rol a
        eor #1
        ror a
        ; A184 BCS loc_A18B
        bcs loc_A18B
        ; A186 LDA #$01 ; phase 1: struggle again
        lda #$01
        ; A188 STA <$2F,X
        ldy #47
        sta (rX),y
loc_A18B:
        ; A18B PULS U,PC
        rts

; Held phase 4: two pictures, then this object goes to state 4 (get up) and the holder to state 0.
; Never executed: no code sets +$2F to 4; the values written are 0, 1, 2, 3, $80 and $FF.
held_release:
        ; A18D JSR hold_pairing
        jsr hold_pairing
        ; A190 LDY #held_release_pose_tbl
        ldx #<(held_release_pose_tbl)
        stx z:rY
        ldx #>(held_release_pose_tbl)
        stx z:rY+1
        ; A194 LSLB  ; 2 pictures per pair
        asl z:rB
        ; A195 LEAY B,Y
        php
        lda z:rB
        clx
        tay
        bpl L776_
        dex
L776_:
        clc
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        plp
        ; A197 LDA <$2F,X
        ldy #47
        lda (rX),y
        ; A19A BMI loc_A1AF ; b7 of +$2F = phase initialised
        bmi loc_A1AF
        ; A19C ORA #$80
        ora #$80
        ; A19E STA <$2F,X
        ldy #47
        sta (rX),y
        ; A1A1 JSR state_begin ; clears step and timer
        jsr state_begin
        ; A1A4 LDA ,Y+
        lda (rY)
        inc z:rY
        bne L777_
        inc z:rY+1
L777_:
        ; A1A6 ORA <<3,X
        ldy #3
        ora (rX),y
        ; A1A8 STA <<2,X
        ldy #2
        sta (rX),y
        ; A1AA LDA #$04 ; 4 frames
        lda #$04
        ; A1AC STA <$19,X
        ldy #25
        sta (rX),y
loc_A1AF:
        ; A1AF DEC <$19,X ; timer
        ldy #25
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; A1B2 BNE loc_A1EE
        bne loc_A1EE
        ; A1B4 LDA <$18,X
        ldy #24
        lda (rX),y
        ; A1B7 LDB A,Y ; next picture
        tay
        lda (rY),y
        sta z:rB
        ; A1B9 ORB <<3,X
        lda z:rB
        ldy #3
        ora (rX),y
        sta z:rB
        ; A1BB STB <<2,X
        lda z:rB
        ldy #2
        sta (rX),y
        ; A1BD LDB #$04 ; 4 frames
        ldx #$04
        stx z:rB
        ; A1BF STB <$19,X
        lda z:rB
        ldy #25
        sta (rX),y
        ; A1C2 INC <$18,X
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; A1C5 LDA <$18,X
        ldy #24
        lda (rX),y
        ; A1C8 CMPA #$02 ; two shown
        cmp #$02
        rol a
        eor #1
        ror a
        ; A1CA BCS loc_A1EE
        bcs loc_A1EE
        ; A1CC LDA #$04 ; state 4 = get up
        lda #$04
        ; A1CE STA <$1B,X
        ldy #27
        sta (rX),y
        ; A1D1 LDY <$2D,X ; Y = holder, back to state 0
        ldy #45
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; A1D5 LDA #$00
        lda #$00
        ; A1D7 STA <$1B,Y
        ldy #27
        sta (rY),y
        ; A1DA LDA #$7F ; both invisible until the new states draw them
        lda #$7F
        ; A1DC STA <<2,X
        ldy #2
        sta (rX),y
        ; A1DE STA <<2,Y
        ldy #2
        sta (rY),y
        ; A1E0 LDA <$16,X ; clear the hold bits
        ldy #22
        lda (rX),y
        ; A1E3 ANDA #$F9
        and #$F9
        ; A1E5 STA <$16,X
        ldy #22
        sta (rX),y
        ; A1E8 CLR <$2F,X ; phase 0 for both
        ldy #47
        tax
        cla
        sta (rX),y
        sax
        ; A1EB CLR <$2F,Y
        ldy #47
        tax
        cla
        sta (rY),y
        clc
        sax
loc_A1EE:
        ; A1EE RTS
        rts

; Push this object X and its partner (+$2D) apart from the shared position when a hold ends, 16 pixels each. All registers kept.
hold_separate_pair:
        ; A2C3 PSHS U,Y,X,B,A
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ldx z:rB
        phx
        ; A2C5 JSR hold_step_back
        jsr hold_step_back
        ; A2C8 LDX <$2D,X ; now the partner
        ldy #45
        lda (rX),y
        sta z:rT
        iny
        lda (rX),y
        sta z:rX
        lda z:rT
        sta z:rX+1
        ; A2CB JSR hold_step_back
        jsr hold_step_back
        ; A2CE PULS A,B,X,Y,U,PC
        plx
        stx z:rB
        plx
        stx z:rX+1
        plx
        stx z:rX
        rts

; X position 16 pixels backwards, against the facing (+3 b7 set = looks left -> step to the right).
; Not in state $0C: this one is the invisible half of a pair and keeps its place. Out: +4, changes A, B.
hold_step_back:
        ; A2D0 LDA <$1B,X
        ldy #27
        lda (rX),y
        ; A2D3 ANDA #$7F
        and #$7F
        ; A2D5 CMPA #$0C
        cmp #$0C
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; A2D7 BEQ loc_A2E9 ; hidden partner: stays
        beq loc_A2E9
        ; A2D9 LDB #$10 ; D = +16
        ldx #$10
        stx z:rB
        ; A2DB LDA <<3,X ; looks left: to the right
        ldy #3
        lda (rX),y
        ; A2DD BMI loc_A2E4
        bmi loc_A2E4
        ; A2DF NEGB  ; D = -16
        lda z:rB
        eor #$FF
        inc a
        sta z:rB
        ; A2E0 LDA #$FF ; sign extension of the negative step
        lda #$FF
        ; A2E2 BRA loc_A2E5
        bra loc_A2E5
loc_A2E4:
        ; A2E4 CLRA
        cla
loc_A2E5:
        ; A2E5 ADDD <<4,X ; +4 = X in pixels
        tax
        clc
        lda z:rB
        ldy #5
        adc (rX),y
        sta z:rB
        txa
        dey
        adc (rX),y
        ; A2E7 STD <<4,X
        ldy #4
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
loc_A2E9:
        ; A2E9 RTS
        rts

; stub for b1:60FB: C set = the held enemy breaks free (random against its energy)
held_enemy_breaks_free:
        ; A2EA JSR bank1_push ; enemies held by a player, only from $A04D
        jsr far_s_bank1_push
        ; A2ED JSR v_energy_random_check
        jsr energy_random_check
        ; A2F0 PSHS CC ; keep the answer in the carry over the bank change
        php
        ; A2F2 JSR bank1_pop
        jsr far_s_bank1_pop
        ; A2F5 PULS CC,PC
        plp
        rts

; State 9 of a player: holds an enemy from behind (two player game, b5:55A9); the enemy's picture shows both.
; In: X player, +$2D the enemy in state $0A. The player can only let go; hitting the victim is left to the other player.
player_state_hold_behind:
        ; A3D5 LDA <$43,X ; +$43 = buttons held
        ldy #67
        lda (rX),y
        ; A3D8 ANDA #$40 ; b6 = third button: let go
        and #$40
        ; A3DA BEQ loc_A401 ; not pressed
        beq loc_A401
        ; A3DC LDY <$2D,X ; Y = the enemy
        ldy #45
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; A3E0 LDA #$00 ; player back to state 0
        lda #$00
        ; A3E2 STA <$1B,X
        ldy #27
        sta (rX),y
        ; A3E5 LDA #$04 ; the released enemy goes to state 4 (get up)
        lda #$04
        ; A3E7 STA <$1B,Y
        ldy #27
        sta (rY),y
        ; A3EA LDA <$16,X ; +$16 b1, b2 = "in a hold", cleared for the player
        ldy #22
        lda (rX),y
        ; A3ED ANDA #$F9
        and #$F9
        ; A3EF STA <$16,X
        ldy #22
        sta (rX),y
        ; A3F2 LDA <$16,Y
        ldy #22
        lda (rY),y
        ; A3F5 ANDA #$F9
        and #$F9
        ; A3F7 STA <$16,X ; original bug: stores the flags of the enemy into the player, ,Y was meant (fix: A7 88 16 -> A7 A8 16); see analysis/bugs/fA0.md
        ldy #22
        sta (rX),y
        ; A3FA LDA #$7F ; both invisible for one frame
        lda #$7F
        ; A3FC STA <<2,X
        ldy #2
        sta (rX),y
        ; A3FE STA <<2,Y
        ldy #2
        sta (rY),y
        ; A400 RTS
        rts
loc_A401:
        ; A401 LDA #$7F ; no button: stay invisible
        lda #$7F
        ; A403 STA <<2,X
        ldy #2
        sta (rX),y
        ; A405 LDY <$2D,X
        ldy #45
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; A409 LDA <$1B,Y ; state of the enemy
        ldy #27
        lda (rY),y
        ; A40C ANDA #$7F
        and #$7F
        ; A40E CMPA #$0A ; still $0A = held
        cmp #$0A
        ; A410 BEQ loc_A417
        beq loc_A417
        ; A412 LDA #$00 ; hold is over; not seen in the long runs, a held enemy normally ends the hold itself and writes the player's state
        lda #$00
        ; A414 STA <$1B,X
        ldy #27
        sta (rX),y
loc_A417:
        ; A417 RTS
        rol a
        eor #1
        ror a
        rts

; State $16: pick up an item of the kinds 0, 3 and 4 (heavy, table b5:6881) in 3 pictures of 4 frames.
; In: X object, +$41 = the item. Out: item carried (+$21 = code), state 0. Uses 4 bytes of the stack.
obj_state_lift_item:
        ; A418 LEAS <<-4,S
        phx
        phx
        phx
        phx
        ; A41A LDY #obj_lift_item_tbl ; pairs pose, frames
        ldx #<(obj_lift_item_tbl)
        stx z:rY
        ldx #>(obj_lift_item_tbl)
        stx z:rY+1
        ; A41E LDA <$1B,X
        ldy #27
        lda (rX),y
        ; A421 BMI loc_A452 ; already begun
        bpl *+5
        jmp loc_A452
        ; A423 STY ,S ; keep the table pointer
        tsx
        lda z:rY
        sta a:$2101+1,x
        lda z:rY+1
        sta a:$2101+0,x
        ; A426 LDY <$41,X ; Y = the item
        ldy #65
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; A42A LDA <$16,Y ; b7 of +$16: carried by someone else already
        ldy #22
        lda (rY),y
        ; A42D BMI loc_A471
        bpl *+5
        jmp loc_A471
        ; A42F LDD <<8,Y ; +8 = height, must be equal, else give up
        ldy #9
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        ; A431 CMPD <<8,X ; height of the item against the own
        ldy #8
        cmp (rX),y
        bne L779_
        tax
        lda z:rB
        iny
        cmp (rX),y
        sax
L779_:
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; A434 BNE loc_A471
        beq *+5
        jmp loc_A471
        ; A436 LDY ,S
        tsx
        ldy a:$2101+1,x
        sty z:rY
        ldy a:$2101+0,x
        sty z:rY+1
        ; A439 JSR state_begin ; first frame of the state
        jsr state_begin
        ; A43C LDA ,Y+ ; first picture, bending down
        lda (rY)
        inc z:rY
        bne L780_
        inc z:rY+1
L780_:
        ; A43E ORA <<3,X
        ldy #3
        ora (rX),y
        ; A440 STA <<2,X
        ldy #2
        sta (rX),y
        ; A442 LDA ,Y ; 4 frames
        lda (rY)
        ; A444 STA <$19,X
        ldy #25
        sta (rX),y
        ; A447 LDA <$16,X ; a hold ends with it
        ldy #22
        lda (rX),y
        ; A44A ANDA #$F9
        and #$F9
        ; A44C STA <$16,X
        ldy #22
        sta (rX),y
        ; A44F JSR item_take ; attach the item: +$21 = item code, item +$1F = owner
        jsr item_take
loc_A452:
        ; A452 DEC <$19,X ; frames of this picture
        ldy #25
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; A455 BNE loc_A46E ; picture still running
        bne loc_A46E
        ; A457 INC <$18,X ; next step
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; A45A LDA <$18,X
        ldy #24
        lda (rX),y
        ; A45D CMPA #$03 ; 3 steps done
        cmp #$03
        rol a
        eor #1
        ror a
        ; A45F BCC loc_A471
        bcc loc_A471
        ; A461 LSLA  ; pairs: pose
        asl a
        ; A462 LDB A,Y
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; A464 ORB <<3,X
        tax
        lda z:rB
        ldy #3
        ora (rX),y
        sta z:rB
        sax
        ; A466 STB <<2,X
        tax
        lda z:rB
        ldy #2
        sta (rX),y
        sax
        ; A468 INCA  ; and frames
        inc a
        ; A469 LDB A,Y
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; A46B STB <$19,X
        tax
        lda z:rB
        ldy #25
        sta (rX),y
        sax
loc_A46E:
        ; A46E LEAS <<4,S ; give the 4 bytes back
        plx
        plx
        plx
        plx
        ; A470 RTS
        rts
loc_A471:
        ; A471 LDA #$00 ; back to state 0
        lda #$00
        ; A473 STA <$1B,X ; back to state 0
        ldy #27
        sta (rX),y
        ; A476 BRA loc_A46E
        bra loc_A46E

; State $0B: the object drops into a pit and is removed. Set by the floor tests in bank 1 for surface 4 and 6 (b1:5D66).
; In: X object. Out: record freed after 3 pictures of 8 frames; a player loses the life (+$4C), an enemy leaves enemy_count.
obj_state_fall_out:
        ; A2F7 LDY #obj_fall_out_pose_tbl ; pictures by step
        ldx #<(obj_fall_out_pose_tbl)
        stx z:rY
        ldx #>(obj_fall_out_pose_tbl)
        stx z:rY+1
        ; A2FB LDA <$1B,X
        ldy #27
        lda (rX),y
        ; A2FE BMI loc_A32E ; already falling
        bmi loc_A32E
        ; A300 JSR state_begin ; first frame: start the picture and the fall
        jsr state_begin
        ; A303 LDA ,Y ; pose $0C, face down
        lda (rY)
        ; A305 ORA <<3,X
        ldy #3
        ora (rX),y
        ; A307 STA <<2,X
        ldy #2
        sta (rX),y
        ; A309 LDA #$08 ; 8 frames per picture
        lda #$08
        ; A30B STA <$19,X
        ldy #25
        sta (rX),y
        ; A30E LDY #obj_fall_out_speed_tbl ; start speed by mission
        ldx #<(obj_fall_out_speed_tbl)
        stx z:rY
        ldx #>(obj_fall_out_speed_tbl)
        stx z:rY+1
        ; A312 LDA <mission
        lda z:mission
        ; A314 LDA A,Y
        tay
        lda (rY),y
        ; A316 JSR far_ballistic_start_fed1 ; presets of b0:482E: 7 = straight down, $0E = also 1.5 pixels to the right per frame
        jsr ballistic_start
        ; A319 LDA <$15,X ; b6 of +$15 = in the air
        ldy #21
        lda (rX),y
        ; A31C ORA #$40
        ora #$40
        ; A31E STA <$15,X
        ldy #21
        sta (rX),y
        ; A321 LDA <$21,X ; a carried item is dropped and starts to fall
        ldy #33
        lda (rX),y
        ; A324 BEQ loc_A32E ; empty hands
        beq loc_A32E
        ; A326 JSR item_release ; Y = item, now in state 2
        jsr item_release
        ; A329 LDA #$01 ; item state 1: flies off by itself
        lda #$01
        ; A32B STA <$1B,Y
        ldy #27
        sta (rY),y
loc_A32E:
        ; A32E DEC <$19,X ; picture still running
        ldy #25
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; A331 BNE loc_A389
        beq *+5
        jmp loc_A389
        ; A333 INC <$18,X ; next step
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; A336 LDA <$18,X ; step 1 and 2: invisible ($7F), it only falls on
        ldy #24
        lda (rX),y
        ; A339 CMPA #$03
        cmp #$03
        ; A33B BCC loc_A348 ; over
        bcs loc_A348
        ; A33D LDA A,Y
        tay
        lda (rY),y
        ; A33F STA <<2,X
        ldy #2
        sta (rX),y
        ; A341 LDA #$08 ; 8 frames
        lda #$08
        ; A343 STA <$19,X
        ldy #25
        sta (rX),y
        ; A346 BRA loc_A389
        bra loc_A389
loc_A348:
        ; A348 CLR ,X ; last step done: free the record
        cla
        sta (rX)
        ; A34A CLR <$13,X ; side and plan bits
        ldy #19
        cla
        sta (rX),y
        ; A34D CLR <$15,X ; no longer in the air
        ldy #21
        cla
        sta (rX),y
        ; A350 LDA <<1,X ; types 0 and 1 = players
        ldy #1
        lda (rX),y
        ; A352 CMPA #$02
        cmp #$02
        ; A354 BCC loc_A360 ; enemy
        bcs loc_A360
        ; A356 LDA <$4C,X ; +$4C b7 = life lost, b5 = name entry pending; b5 is set without looking at the lives, the respawn at $84D8 clears both
        ldy #76
        lda (rX),y
        ; A359 ORA #$A0
        ora #$A0
        ; A35B STA <$4C,X
        ldy #76
        sta (rX),y
        ; A35E BRA loc_A378
        bra loc_A378
loc_A360:
        ; A360 TST <$17,X ; b7 of +$17 = boss, his end is recorded in b7 and b6 of stage_flags
        ldy #23
        lda (rX),y
        ; A363 BPL loc_A36D ; no boss
        bpl loc_A36D
        ; A365 LDA stage_flags ; not reached in play: the bosses never stood on a pit surface in the logged games
        lda a:stage_flags
        ; A368 ORA #$C0
        ora #$C0
        ; A36A STA stage_flags
        sta a:stage_flags
loc_A36D:
        ; A36D DEC enemy_count ; one enemy less
        dec a:enemy_count
        ; A370 LDA <$45,X ; +$45 of an enemy: counted in enemy_flag45_n as well
        ldy #69
        lda (rX),y
        ; A373 BEQ loc_A378
        beq loc_A378
        ; A375 DEC enemy_flag45_n ; not reached in play: such an enemy never fell into a pit
        dec a:enemy_flag45_n
loc_A378:
        ; A378 LDA <<1,X ; types $22 and $23 use the rows of $0B and $0C
        ldy #1
        lda (rX),y
        ; A37A CMPA #$22
        cmp #$22
        ; A37C BCS loc_A380
        bcc loc_A380
        ; A37E SUBA #$17 ; not reached in play: types $22 and $23 never fell into a pit
        sec
        sbc #$17
loc_A380:
        ; A380 LDY #obj_fall_out_sound_tbl ; scream by type: $97 player, $91 type $0A, $88 other enemies
        ldx #<(obj_fall_out_sound_tbl)
        stx z:rY
        ldx #>(obj_fall_out_sound_tbl)
        stx z:rY+1
        ; A384 LDA A,Y
        tay
        lda (rY),y
        ; A386 JSR far_sound_play
        rol a
        eor #1
        ror a
        jsr sound_play
loc_A389:
        ; A389 JSR far_object_move_fe80 ; the fall itself: move by X speed, height speed and gravity, without the map
        jsr far_s_object_move
        ; A38C RTS
        rts

; State $18, set when the object stands on surface 5 (b1:5DDA; map boxes b4:6A17 and b4:6A6F, mission 3 at X $0C00-$0D7F, depth $58 and more):
; sinks in 7 pictures of 2 frames drawn as type $16, then the record is freed as after a fall into a pit. In: X object.
obj_state_removed_by_terrain:
        ; A47E LDY #obj_removed_pose_tbl ; pictures of type $16
        ldx #<(obj_removed_pose_tbl)
        stx z:rY
        ldx #>(obj_removed_pose_tbl)
        stx z:rY+1
        ; A482 LDA <$1B,X
        ldy #27
        lda (rX),y
        ; A485 BMI loc_A4AE ; started already
        bmi loc_A4AE
        ; A487 JSR state_begin
        jsr state_begin
        ; A48A LDA ,Y
        lda (rY)
        ; A48C STA <<2,X ; no mirror bit
        ldy #2
        sta (rX),y
        ; A48E LDA #$02 ; 2 frames
        lda #$02
        ; A490 STA <$19,X
        ldy #25
        sta (rX),y
        ; A493 LDA #$8C ; sound $8C
        lda #$8C
        ; A495 JSR far_sound_play ; far_sound_play plays it
        jsr sound_play
        ; A498 LDA <<1,X ; the type is kept in +$1D while the object is drawn as type $16; player_update leaves this type alone ($8AAF)
        ldy #1
        lda (rX),y
        ; A49A STA <$1D,X
        ldy #29
        sta (rX),y
        ; A49D LDA #$16 ; type $16 = pictures of the sinking
        lda #$16
        ; A49F STA <<1,X
        ldy #1
        sta (rX),y
        ; A4A1 LDA <$21,X ; drop what is carried
        ldy #33
        lda (rX),y
        ; A4A4 BEQ loc_A4AE
        beq loc_A4AE
        ; A4A6 JSR item_release ; drop what is carried; not seen in play, nobody carried an item there
        jsr item_release
        ; A4A9 LDA #$01 ; item state 1: flies off
        lda #$01
        ; A4AB STA <$1B,Y
        ldy #27
        sta (rY),y
loc_A4AE:
        ; A4AE DEC <$19,X ; picture still running
        ldy #25
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; A4B1 BNE loc_A4C6
        bne loc_A4C6
        ; A4B3 INC <$18,X ; next picture
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; A4B6 LDA <$18,X
        ldy #24
        lda (rX),y
        ; A4B9 CMPA #$07 ; 7 pictures
        cmp #$07
        rol a
        eor #1
        ror a
        ; A4BB BCC loc_A4C7
        bcc loc_A4C7
        ; A4BD LDB A,Y
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; A4BF STB <<2,X
        tax
        lda z:rB
        ldy #2
        sta (rX),y
        sax
        ; A4C1 LDB #$02 ; 2 frames
        ldx #$02
        stx z:rB
        ; A4C3 STB <$19,X
        tax
        lda z:rB
        ldy #25
        sta (rX),y
        sax
loc_A4C6:
        ; A4C6 RTS
        rts
loc_A4C7:
        ; A4C7 CLR ,X ; done: free the record
        cla
        sta (rX)
        ; A4C9 CLR <$13,X ; as in state $0B
        ldy #19
        cla
        sta (rX),y
        ; A4CC CLR <$15,X
        ldy #21
        cla
        sta (rX),y
        ; A4CF LDA <$1D,X ; restore the type
        ldy #29
        lda (rX),y
        ; A4D2 STA <<1,X
        ldy #1
        sta (rX),y
        ; A4D4 CMPA #$02 ; types 0 and 1 = players
        cmp #$02
        ; A4D6 BCS loc_A4F4
        bcc loc_A4F4
        ; A4D8 TST <$17,X ; b7 of +$17 = boss, as at $A360. The enemy half down to $A4F2 was not reached in play, only players came to surface 5
        ldy #23
        lda (rX),y
        ; A4DB BPL loc_A4E5
        bpl loc_A4E5
        ; A4DD LDA stage_flags
        lda a:stage_flags
        ; A4E0 ORA #$C0
        ora #$C0
        ; A4E2 STA stage_flags
        sta a:stage_flags
loc_A4E5:
        ; A4E5 DEC enemy_count ; one enemy less
        dec a:enemy_count
        ; A4E8 LDA <$45,X
        ldy #69
        lda (rX),y
        ; A4EB LBEQ loc_A378 ; +$45 = 0: joins state $0B for the sound at the end
        bne *+5
        jmp loc_A378
        ; A4EF DEC enemy_flag45_n ; enemies with +$45 end without the scream
        dec a:enemy_flag45_n
        ; A4F2 BRA loc_A4FC
        bra loc_A4FC
loc_A4F4:
        ; A4F4 LDA <$4C,X ; player: +$4C b7 = life lost, b5 = name entry pending
        ldy #76
        lda (rX),y
        ; A4F7 ORA #$A0
        ora #$A0
        ; A4F9 STA <$4C,X
        ldy #76
        sta (rX),y
loc_A4FC:
        ; A4FC RTS
        rol a
        eor #1
        ror a
        rts

; First frame of any state: clears timer +$19 and step +$18, sets b7 of the state +$1B (= initialised). For enemies also
; b7 of +$14 (attack landed) is cleared and +$1D counted up. In: X object. Changes A only.
state_begin:
        ; A504 CLR <$19,X
        ldy #25
        cla
        sta (rX),y
        ; A507 CLR <$18,X
        ldy #24
        cla
        sta (rX),y
        ; A50A LDA <$1B,X ; b7 of +$1B = initialised
        ldy #27
        lda (rX),y
        ; A50D ORA #$80
        ora #$80
        ; A50F STA <$1B,X
        ldy #27
        sta (rX),y
        ; A512 LDA <<1,X ; players: done
        ldy #1
        lda (rX),y
        ; A514 CMPA #$02
        cmp #$02
        ; A516 BCS loc_A523
        bcc loc_A523
        ; A518 LDA <$14,X ; b7 = my attack landed
        ldy #20
        lda (rX),y
        ; A51B ANDA #$7F
        and #$7F
        ; A51D STA <$14,X
        ldy #20
        sta (rX),y
        ; A520 INC <$1D,X ; +$1D = number of the blow, a fighter is hit only once by the same number (b0:6B1F)
        ldy #29
        tax
        lda (rX),y
        inc a
        sta (rX),y
        sax
loc_A523:
        ; A523 RTS
        rol a
        eor #1
        ror a
        rts

; Take A energy points from the partner (+$2D), not below 0. Stub for b5:66CA. In: X object, A points.
obj_damage_partner:
        ; A524 PSHS A
        ; A526 JSR bank5_or
        jsr far_s_bank5_or
        ; A529 JSR v_damage_partner ; b5:66CA, also redraws the energy bars
        jsr damage_partner
        ; A52C JSR bank0_select
        jsr far_s_bank0_select
        ; A52F PULS A,PC
        rts

; Decides whether a hit object stays on its feet. In: X object. Out: C set = stays up, C clear = is knocked down. Changes A, B, Y.
obj_hit_stays_up:
        ; A531 LDA <$15,X
        ldy #21
        lda (rX),y
        ; A534 BITA #$40 ; b6 = in the air
        bit #$40
        ; A536 BNE loc_A55F
        bne loc_A55F
        ; A538 LDD <<$0F,X ; X speed in 1/256 pixel per frame
        ldy #16
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        tax
        ; A53A BPL loc_A547 ; moving to the right
        bpl loc_A547
        ; A53C LEAS <<-2,S ; absolute value of the X speed
        phx
        phx
        ; A53E STD ,S
        tsx
        sta a:$2101+0,x
        ldy z:rB
        say
        sta a:$2101+1,x
        say
        ; A540 LDD #$0000 ; D = -speed
        stz z:rB
        lda #$00
        ; A543 SUBD ,S
        tsx
        tay
        sec
        lda z:rB
        sbc a:$2101+1,x
        sta z:rB
        tya
        sbc a:$2101+0,x
        ; A545 LEAS <<2,S
        plx
        plx
loc_A547:
        ; A547 CMPD #$0400 ; $0400 = 4 pixels per frame
        cmp #$04
        bne L781_
        ldx z:rB
        cpx #$00
L781_:
        ; A54B BCC loc_A55F ; too fast to stay up
        bcs loc_A55F
        ; A54D LDY #obj_hits_to_fall_tbl
        ldx #<(obj_hits_to_fall_tbl)
        stx z:rY
        ldx #>(obj_hits_to_fall_tbl)
        stx z:rY+1
        ; A551 LDA <<1,X ; types $22 and $23 follow $0A
        ldy #1
        lda (rX),y
        ; A553 CMPA #$22
        cmp #$22
        ; A555 BCS loc_A559
        bcc loc_A559
        ; A557 SUBA #$17
        sec
        sbc #$17
loc_A559:
        ; A559 LDB <$25,X ; +$25 = hits taken in a row; forgotten when the timer +$24 runs out (b0:67C4)
        tax
        ldy #37
        lda (rX),y
        sta z:rB
        sax
        ; A55C CMPB A,Y ; C set = fewer than the limit
        tay
        lda z:rB
        cmp (rY),y
        ; A55E RTS
        rol a
        eor #1
        ror a
        rts
loc_A55F:
        ; A55F ANDCC #$FE ; C clear: falls
        clc
        ; A561 RTS
        rts

; State 1: reaction to a heavy hit, dispatched by the reaction number +$22 (0-9). In: X object. Also called directly by states 2 and 3
; when the hit is too much to stay up. All registers kept; the handlers end with the PULS that belongs to the PSHS here.
obj_state_knocked:
        ; A6CF PSHS U,Y,X,B,A
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ldx z:rB
        phx
        pha
        ; A6D1 CLR <$25,X ; the hits in a row start again
        ldy #37
        cla
        sta (rX),y
        ; A6D4 LDA <<1,X ; +1 = type
        ldy #1
        lda (rX),y
        ; A6D6 CMPA #$02
        cmp #$02
        ; A6D8 BCS loc_A6EF
        bcc loc_A6EF
        ; A6DA CMPA #$08 ; only types 2-7 (the big ones and the bosses)
        cmp #$08
        ; A6DC BCC loc_A6EF
        bcs loc_A6EF
        ; A6DE LDA <$1F,X ; with $18 energy or more they are not thrown backwards: reaction 1 instead of 0
        ldy #31
        lda (rX),y
        ; A6E1 CMPA #$18
        cmp #$18
        ; A6E3 BCS loc_A6EF
        bcc loc_A6EF
        ; A6E5 TST <$22,X ; only reaction 0 is replaced
        ldy #34
        lda (rX),y
        ; A6E8 BNE loc_A6EF
        bne loc_A6EF
        ; A6EA LDA #$01 ; 1 = forwards
        lda #$01
        ; A6EC STA <$22,X
        ldy #34
        sta (rX),y
loc_A6EF:
        ; A6EF LDA <$22,X ; +$22 = reaction
        ldy #34
        lda (rX),y
        ; A6F2 LSLA  ; word index
        asl a
        ; A6F3 LDY #obj_knocked_tbl
        ldx #<(obj_knocked_tbl)
        stx z:rY
        ldx #>(obj_knocked_tbl)
        stx z:rY+1
        ; A6F7 JMP [A,Y] ; X is still the object
        tax
        jmp (T_A6F7,x)

; Reactions 0-7. First frame: let go of holds, items and ladders, cry of a dying enemy. Then +9 frames in the first picture, lift-off,
; flight with a picture by height; walls, landing and death are done by the code at b1:5EDE.
; In: X object, +$22 reaction. Y = record of the reaction while it runs. Changes +$26 (height at the start).
obj_knocked_down:
        ; A70D LDA <$22,X
        ldy #34
        lda (rX),y
        ; A710 LDY #obj_knocked_def_tbl ; 11 bytes per reaction
        ldx #<(obj_knocked_def_tbl)
        stx z:rY
        ldx #>(obj_knocked_def_tbl)
        stx z:rY+1
        ; A714 LDB #$0B ; A * 11 = record
        ldx #$0B
        stx z:rB
        ; A716 MUL
        jsr mul8
        ; A717 LEAY D,Y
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
        ; A719 LDA <$1B,X ; b7 = first frame done
        ldy #27
        lda (rX),y
        ; A71C LBMI loc_A7EB ; the first frame is over
        bpl *+5
        jmp loc_A7EB
        ; A720 JSR state_begin
        jsr state_begin
        ; A723 LDA <$16,X ; clear the hold bits b1, b2
        ldy #22
        lda (rX),y
        ; A726 ANDA #$F9
        and #$F9
        ; A728 STA <$16,X
        ldy #22
        sta (rX),y
        ; A72B LDA <$15,X ; b3 of +$15 = hand of the last hit
        ldy #21
        lda (rX),y
        ; A72E ANDA #$F7
        and #$F7
        ; A730 STA <$15,X
        ldy #21
        sta (rX),y
        ; A733 LDA <$21,X ; drop the carried item
        ldy #33
        lda (rX),y
        ; A736 BEQ loc_A766 ; empty hands
        beq loc_A766
        ; A738 PSHS Y
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ; A73A LDY <$41,X ; Y = the item
        ldy #65
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; A73E LDA <$1B,Y
        ldy #27
        lda (rY),y
        ; A741 PSHS A ; its state before the drop
        ; A743 JSR item_release ; empties the hands, item in state 2
        jsr item_release
        ; A746 PULS A
        ; A748 TFR A,B ; B = with b7
        sta z:rB
        ; A74A ANDA #$7F
        and #$7F
        ; A74C CMPA #$04 ; a burning item (state 4) keeps its state, others go to state 1 = fly off
        cmp #$04
        ; A74E BNE loc_A755
        bne loc_A755
        ; A750 STB <$1B,Y ; not seen in play: needs a kind 5 item that goes off while it is carried by somebody just knocked down
        lda z:rB
        ldy #27
        sta (rY),y
        ; A753 BRA loc_A75A
        bra loc_A75A
loc_A755:
        ; A755 LDA #$01 ; 1 = flies off
        lda #$01
        ; A757 STA <$1B,Y
        ldy #27
        sta (rY),y
loc_A75A:
        ; A75A LDA <$17,X
        ldy #23
        lda (rX),y
        ; A75D BITA #$20 ; b5 of +$17: the enemy was created with a kind 5 or 6 item (b0:6400): he gets the next one at once ($990A)
        bit #$20
        ; A75F BEQ loc_A764
        beq loc_A764
        ; A761 JSR item_refill ; only types from 8 on with energy left
        jsr item_refill
loc_A764:
        ; A764 PULS Y
        plx
        stx z:rY+1
        plx
        stx z:rY
loc_A766:
        ; A766 LDA <<1,X ; Y = record again
        ldy #1
        lda (rX),y
        ; A768 CMPA #$02 ; players: no cry here
        cmp #$02
        ; A76A BCS loc_A77E
        bcc loc_A77E
        ; A76C LDA <$1F,X ; death cry of an enemy without energy
        ldy #31
        lda (rX),y
        ; A76F BNE loc_A77E ; still alive: no cry
        bne loc_A77E
        ; A771 LDA #$88 ; $88, type $0A has its own cry $91
        lda #$88
        ; A773 LDB <<1,X
        tax
        ldy #1
        lda (rX),y
        sta z:rB
        sax
        ; A775 CMPB #$0A ; type 10 has its own cry
        ldx z:rB
        cpx #$0A
        ; A777 BNE loc_A77B
        bne loc_A77B
        ; A779 LDA #$91
        lda #$91
loc_A77B:
        ; A77B JSR far_sound_play
        rol a
        eor #1
        ror a
        jsr sound_play
loc_A77E:
        ; A77E LDA <$31,X ; b3, b4 of +$31 = the enemy was on a ladder or fence: give the place free
        ldy #49
        lda (rX),y
        ; A781 ANDA #$18
        and #$18
        ; A783 BEQ loc_A7B0 ; was not climbing
        beq loc_A7B0
        ; A785 LDA <$38,X ; +$38 = number of the list, 0 except in AI mode $0F
        ldy #56
        lda (rX),y
        ; A788 ANDA #$0F
        and #$0F
        ; A78A BNE loc_A79A
        bne loc_A79A
        ; A78C LDD #$0000 ; list 0: one place only
        stz z:rB
        lda #$00
        ; A78F STD climb_list_0
        sta a:climb_list_0
        ldx z:rB
        stx a:climb_list_0+1
        ; A792 STA climb_users ; climb_users = 0: the ladder is free
        sta a:climb_users
        ; A795 STD <$2D,X ; +$2D = partner / target of the climb
        ldy #45
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; A798 BRA loc_A7B0
        bra loc_A7B0
loc_A79A:
        ; A79A DEC climb_users_2 ; second list: at most two entries; only counted down, see climb_users_2
        dec a:climb_users_2
        ; A79D LDU #climb_list_2
        ldx #<(climb_list_2)
        stx z:rU
        ldx #>(climb_list_2)
        stx z:rU+1
        ; A7A0 CMPX ,U ; is it the first entry
        tax
        lda z:rX+1
        cmp (rU)
        bne L787_
        lda z:rX
        ldy #1
        cmp (rU),y
L787_:
        sax
        ; A7A2 BNE loc_A7A8
        bne loc_A7A8
        ; A7A4 LDD <<2,U ; never executed: nothing ever writes a pointer to $0E0F, it stays 0
        ldy #3
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; A7A6 STD ,U
        sta (rU)
        lda z:rB
        ldy #1
        sta (rU),y
loc_A7A8:
        ; A7A8 LDD #$0000 ; second entry empty
        stz z:rB
        lda #$00
        ; A7AB STD <<2,U
        ldy #2
        sta (rU),y
        tax
        lda z:rB
        iny
        sta (rU),y
        sax
        ; A7AD STD <$2D,X
        ldy #45
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
loc_A7B0:
        ; A7B0 LDA <$31,X
        ldy #49
        lda (rX),y
        ; A7B3 ANDA #$C7 ; b3-b5 = climbing, cleared
        and #$C7
        ; A7B5 STA <$31,X
        ldy #49
        sta (rX),y
        ; A7B8 LDA <<9,Y ; frames before lift-off (always 4)
        ldy #9
        lda (rY),y
        ; A7BA STA <$19,X
        ldy #25
        sta (rX),y
        ; A7BD LDA <<$0A,Y ; start speed preset
        ldy #10
        lda (rY),y
        ; A7BF JSR far_ballistic_start_fed1 ; sets +$0D to +$12 and movement mode 2
        jsr ballistic_start
        ; A7C2 LDA <<3,X ; facing
        ldy #3
        lda (rX),y
        ; A7C4 BMI loc_A7C9
        bmi loc_A7C9
        ; A7C6 JSR far_speed_x_negate_fec2 ; the presets are for one who looks left, so for the other side negate the X speed
        jsr speed_x_negate
loc_A7C9:
        ; A7C9 LDA <$15,X
        ldy #21
        lda (rX),y
        ; A7CC BITA #$40 ; already in the air: no lift-off
        bit #$40
        ; A7CE BNE loc_A7EB
        bne loc_A7EB
        ; A7D0 LDA <$14,X
        ldy #20
        lda (rX),y
        ; A7D3 BITA #$10 ; b4 of +$14 = height already raised
        bit #$10
        ; A7D5 BNE loc_A7EB
        bne loc_A7EB
        ; A7D7 LDD <<8,X ; remember the height at the start (+$26)
        ldy #9
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; A7D9 STD <$26,X
        ldy #38
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; A7DC CLRA  ; the raise as a word
        cla
        ; A7DD LDB <<7,Y ; raise by 16-40 pixels
        tax
        ldy #7
        lda (rY),y
        sta z:rB
        sax
        ; A7DF ADDD <<8,X
        tax
        clc
        lda z:rB
        ldy #9
        adc (rX),y
        sta z:rB
        txa
        dey
        adc (rX),y
        ; A7E1 STD <<8,X
        ldy #8
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; A7E3 LDA <$14,X ; b4 of +$14 = raised
        ldy #20
        lda (rX),y
        ; A7E6 ORA #$10
        ora #$10
        ; A7E8 STA <$14,X
        ldy #20
        sta (rX),y
loc_A7EB:
        ; A7EB LDA <$15,X ; waiting for lift-off
        ldy #21
        lda (rX),y
        ; A7EE BITA #$40
        bit #$40
        ; A7F0 BNE loc_A826 ; yes: flying
        beq *+5
        jmp loc_A826
        ; A7F2 LDA <<3,X ; standing picture of this reaction, mirrored by the facing
        ldy #3
        lda (rX),y
        ; A7F4 EORA ,Y
        eor (rY)
        ; A7F6 STA <<2,X
        ldy #2
        sta (rX),y
        ; A7F8 DEC <$19,X ; waiting time
        ldy #25
        lda (rX),y
        dec a
        sta (rX),y
        ; A7FB LBNE loc_A84A ; not yet
        beq *+5
        jmp loc_A84A
        ; A7FF LDA <$15,X ; lift-off: b6 of +$15 = in the air
        ldy #21
        lda (rX),y
        ; A802 ORA #$40
        ora #$40
        ; A804 STA <$15,X
        ldy #21
        sta (rX),y
        ; A807 LDA <$14,X ; b4 of +$14 off, the raise is used up
        ldy #20
        lda (rX),y
        ; A80A ANDA #$EF
        and #$EF
        ; A80C STA <$14,X
        ldy #20
        sta (rX),y
        ; A80F CLRA  ; raise again by the same height
        cla
        ; A810 LDB <<7,Y
        tax
        ldy #7
        lda (rY),y
        sta z:rB
        sax
        ; A812 ADDD <<8,X
        tax
        clc
        lda z:rB
        ldy #9
        adc (rX),y
        sta z:rB
        txa
        dey
        adc (rX),y
        ; A814 STD <<8,X
        ldy #8
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; A816 LDA <<3,X ; +3 = facing
        ldy #3
        lda (rX),y
        ; A818 TFR A,B
        sta z:rB
        ; A81A ANDA #$80
        and #$80
        ; A81C EORA <<8,Y ; facing change of the record, 0 in all of them
        ldy #8
        eor (rY),y
        ; A81E STA <<3,X
        ldy #3
        sta (rX),y
        ; A820 ANDB #$0F ; put the low bits back
        tax
        lda z:rB
        and #$0F
        sta z:rB
        sax
        ; A822 ORB <<3,X
        tax
        lda z:rB
        ldy #3
        ora (rX),y
        sta z:rB
        sax
        ; A824 STB <<3,X
        tax
        lda z:rB
        ldy #3
        sta (rX),y
        sax
loc_A826:
        ; A826 JSR far_obj_move_collide ; move with collision
        jsr far_s_far_obj_move_collide
        ; A829 JSR obj_knocked_land ; bounce, landing and death
        jsr far_s_obj_knocked_land
        ; A82C LDD <<8,X ; height above the start selects the picture
        ldy #9
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; A82E SUBD <$26,X ; height above the start
        tax
        sec
        lda z:rB
        ldy #39
        sbc (rX),y
        sta z:rB
        txa
        dey
        sbc (rX),y
        tax
        ; A831 BPL loc_A834
        bpl loc_A834
        ; A833 CLRB  ; below the start: 0
        stz z:rB
loc_A834:
        ; A834 CLRA
        cla
        ; A835 TFR Y,U ; U = the three thresholds
        ldx z:rY
        stx z:rU
        ldx z:rY+1
        stx z:rU+1
        ; A837 LEAU <<1,Y
        tax
        clc
        lda z:rY
        adc #<(1)
        sta z:rU
        lda z:rY+1
        adc #>(1)
        sta z:rU+1
        txa
loc_A839:
        ; A839 CMPB A,U ; B = height, the second threshold is 0 and always fits, so the third is never used
        tay
        tax
        lda z:rB
        cmp (rU),y
        sax
        rol a
        eor #1
        ror a
        ; A83B BCC loc_A842
        bcc loc_A842
        ; A83D INCA
        inc a
        ; A83E CMPA #$02
        cmp #$02
        rol a
        eor #1
        ror a
        ; A840 BCS loc_A839
        bcs loc_A839
loc_A842:
        ; A842 LEAU <<4,Y ; the pictures that belong to them
        php
        tax
        clc
        lda z:rY
        adc #<(4)
        sta z:rU
        lda z:rY+1
        adc #>(4)
        sta z:rU+1
        txa
        plp
        ; A844 LDB <<3,X
        tax
        ldy #3
        lda (rX),y
        sta z:rB
        sax
        ; A846 EORB A,U ; mirrored by the facing
        tay
        lda z:rB
        eor (rU),y
        sta z:rB
        ; A848 STB <<2,X
        lda z:rB
        ldy #2
        sta (rX),y
loc_A84A:
        ; A84A PULS A,B,X,Y,U,PC
        pla
        plx
        stx z:rB
        plx
        stx z:rY+1
        plx
        stx z:rY
        plx
        stx z:rU+1
        plx
        stx z:rU
        rts

; Reaction 8: death on the ground, stub for b1:420B; pops the registers saved at $A6CF
obj_knocked_death:
        ; A8B1 JSR bank1_push
        jsr far_s_bank1_push
        ; A8B4 JSR v_react8_death
        jsr react8_death
        ; A8B7 JSR bank1_pop
        jsr far_s_bank1_pop
        ; A8BA PULS A,B,X,Y,U,PC
        pla
        plx
        stx z:rB
        plx
        stx z:rY+1
        plx
        stx z:rY
        plx
        stx z:rU+1
        plx
        stx z:rU
        rts

; Reaction 9: two pictures of 3 frames and back to state 0, stub for b1:42D1; pops the registers saved at $A6CF. Not seen in play:
; needs a player's kick (pose $1F or $3A) into the guard picture $26 of type 2 (attack 3).
obj_knocked_stagger:
        ; A8C6 JSR bank1_push
        jsr far_s_bank1_push
        ; A8C9 JSR v_react9_two_poses
        jsr react9_two_poses
        ; A8CC JSR bank1_pop
        jsr far_s_bank1_pop
        ; A8CF PULS A,B,X,Y,U,PC
        pla
        plx
        stx z:rB
        plx
        stx z:rY+1
        plx
        stx z:rY
        plx
        stx z:rU+1
        plx
        stx z:rU
        rts
