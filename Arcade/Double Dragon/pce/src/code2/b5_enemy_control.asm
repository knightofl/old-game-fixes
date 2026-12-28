; CODE2: translated from the arcade code b5:6ABD - b5:6D60

; Last mission with area_no set: when the last boss (enemy type 2) is free to act, its target is on its feet, within 8 in depth and at least
; $39 away across, start attack 4: the machine gun. Runs after the state routine ($BA67). In: X. X, Y, U kept except Y.
type2_try_shot:
        ; b5:6ABD PSHS U
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; b5:6ABF LEAS <<-3,S ; the locals are not used
        phx
        phx
        phx
        ; b5:6AC1 LDA <area_no ; the first area has no boss
        lda z:area_no
        ; b5:6AC3 BEQ b5_loc_6B1F
        bne *+5
        jmp b5_loc_6B1F
        ; b5:6AC5 LDA <<1,X
        ldy #1
        lda (rX),y
        ; b5:6AC7 CMPA #$02 ; last boss only
        cmp #$02
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:6AC9 BNE b5_loc_6B1F
        beq *+5
        jmp b5_loc_6B1F
        ; b5:6ACB LDA <$15,X
        ldy #21
        lda (rX),y
        ; b5:6ACE BITA #$40 ; b6 = in the air
        bit #$40
        ; b5:6AD0 BNE b5_loc_6B1F
        beq *+5
        jmp b5_loc_6B1F
        ; b5:6AD2 LDA <$1B,X ; state 0 = free to act
        ldy #27
        lda (rX),y
        ; b5:6AD5 ANDA #$3F
        and #$3F
        ; b5:6AD7 CMPA #$00
        cmp #$00
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:6AD9 BNE b5_loc_6B1F
        beq *+5
        jmp b5_loc_6B1F
        ; b5:6ADB LDU target_obj ; U = target. The last boss was reached with K_MISSION=3
        ldx a:target_obj+1
        stx z:rU
        ldx a:target_obj
        stx z:rU+1
        ; b5:6ADE LDA <$1B,U
        ldy #27
        lda (rU),y
        ; b5:6AE1 ANDA #$3F
        and #$3F
        ; b5:6AE3 CMPA #$05 ; lies on the floor
        cmp #$05
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:6AE5 BEQ b5_loc_6B1F
        beq b5_loc_6B1F
        ; b5:6AE7 CMPA #$01 ; is knocked down
        cmp #$01
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:6AE9 BEQ b5_loc_6B1F
        beq b5_loc_6B1F
        ; b5:6AEB CMPA #$04 ; gets up
        cmp #$04
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:6AED BEQ b5_loc_6B1F
        beq b5_loc_6B1F
        ; b5:6AEF LDA target_dy ; depth distance
        lda a:target_dy
        ; b5:6AF2 CMPA #$08
        cmp #$08
        rol a
        eor #1
        ror a
        ; b5:6AF4 BCC b5_loc_6B1F
        bcc b5_loc_6B1F
        ; b5:6AF6 LDA target_dx
        lda a:target_dx
        ; b5:6AF9 CMPA #$39 ; closer: he uses his fists instead
        cmp #$39
        rol a
        eor #1
        ror a
        ; b5:6AFB BCS b5_loc_6B1F
        bcs b5_loc_6B1F
        ; b5:6AFD JSR random_b5 ; index 0-7 by chance
        jsr random_b5
        ; b5:6B00 TFR A,B
        sta z:rB
        ; b5:6B02 ANDA #$07
        and #$07
        ; b5:6B04 LDY #type2_shot_chance
        ldx #<(type2_shot_chance)
        stx z:rY
        ldx #>(type2_shot_chance)
        stx z:rY+1
        ; b5:6B08 LDA A,Y ; 0 = shoot; negative entries would mean not this time
        tay
        lda (rY),y
        ; b5:6B0A BMI b5_loc_6B1F ; all entries are 0, so the random choice never prevents the shot
        bmi b5_loc_6B1F
        ; b5:6B0C LDA #$07 ; state 7 = attack
        lda #$07
        ; b5:6B0E STA <$1B,X
        ldy #27
        sta (rX),y
        ; b5:6B11 LDA #$04 ; attack 4, b5:7755
        lda #$04
        ; b5:6B13 STA <$1E,X
        ldy #30
        sta (rX),y
        ; b5:6B16 LDA target_side ; b0 = target on the left -> facing $80
        lda a:target_side
        ; b5:6B19 RORA  ; turn to the target
        ror a
        ; b5:6B1A RORA
        ror a
        ; b5:6B1B ANDA #$80
        and #$80
        ; b5:6B1D STA <<3,X
        ldy #3
        sta (rX),y
b5_loc_6B1F:
        ; b5:6B1F LEAS <<3,S
        plx
        plx
        plx
        ; b5:6B21 PULS U,PC
        plx
        stx z:rU+1
        plx
        stx z:rU
        rts

; Choose the walking pictures (+$37: 0 = seen from the front, 1 = from the back, walks upwards) and turn enemy X to its target.
; After every step of the AI and when an object gets up ($9DB5). Changes D, Y.
enemy_face_target:
        ; b5:6BE1 LEAS <<-3,S ; the locals are not used
        phx
        phx
        phx
        ; b5:6BE3 CLR <$37,X ; front view
        ldy #55
        cla
        sta (rX),y
        ; b5:6BE6 LDA target_side
        lda a:target_side
        ; b5:6BE9 BITA #$02 ; b1 of target_side: target is nearer to the viewer (lower depth)
        bit #$02
        ; b5:6BEB BNE b5_loc_6C02
        bne b5_loc_6C02
        ; b5:6BED LDY target_obj
        ldx a:target_obj+1
        stx z:rY
        ldx a:target_obj
        stx z:rY+1
        ; b5:6BF1 LDA <$31,Y ; b4 climbs, b3 on a ladder
        ldy #49
        lda (rY),y
        ; b5:6BF4 ANDA #$18 ; the target is on a ladder or fence: look up
        and #$18
        ; b5:6BF6 BNE b5_loc_6BFF ; target climbs: look up
        bne b5_loc_6BFF
        ; b5:6BF8 LDA target_dy
        lda a:target_dy
        ; b5:6BFB CMPA #$08 ; less than 8 further back: stay in front view
        cmp #$08
        ; b5:6BFD BCS b5_loc_6C02
        bcc b5_loc_6C02
b5_loc_6BFF:
        ; b5:6BFF INC <$37,X ; 1 = back view
        ldy #55
        lda (rX),y
        inc a
        sta (rX),y
b5_loc_6C02:
        ; b5:6C02 LDA <$38,X
        ldy #56
        lda (rX),y
        ; b5:6C05 ANDA #$0F
        and #$0F
        ; b5:6C07 CMPA #$03 ; mode 3 fetches an item: keep the facing of the walk
        cmp #$03
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:6C09 BEQ b5_loc_6C17
        beq b5_loc_6C17
        ; b5:6C0B CLRB
        stz z:rB
        clc
        ; b5:6C0C LDA target_side
        lda a:target_side
        ; b5:6C0F BITA #$01 ; b0 of target_side: target is on the left
        bit #$01
        ; b5:6C11 BEQ b5_loc_6C15
        beq b5_loc_6C15
        ; b5:6C13 ORB #$80 ; $80 = looks left
        tax
        lda z:rB
        ora #$80
        sta z:rB
        sax
b5_loc_6C15:
        ; b5:6C15 STB <<3,X
        tax
        lda z:rB
        ldy #3
        sta (rX),y
        sax
b5_loc_6C17:
        ; b5:6C17 LEAS <<3,S
        plx
        plx
        plx
        ; b5:6C19 RTS
        rts

; Enemy types that can climb: if a ladder or fence is here and the target is on another level, start to climb. All registers kept but CC.
enemy_try_ladder:
        ; b5:6C1A PSHS U,Y,X,DP,B,A
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ldx z:rB
        phx
        pha
        ; b5:6C1C LDY #ladder_types
        ldx #<(ladder_types)
        stx z:rY
        ldx #>(ladder_types)
        stx z:rY+1
        ; b5:6C20 LDA <<1,X ; type
        ldy #1
        lda (rX),y
        ; b5:6C22 CMPA #$22
        cmp #$22
        rol a
        eor #1
        ror a
        ; b5:6C24 BCS b5_loc_6C28
        bcs b5_loc_6C28
        ; b5:6C26 SUBA #$17 ; $22 -> $0B, $23 -> $0C
        sec
        sbc #$17
        rol a
        eor #1
        ror a
b5_loc_6C28:
        ; b5:6C28 LDA A,Y
        tay
        lda (rY),y
        ; b5:6C2A BNE b5_loc_6C3C ; not 0: this type cannot climb
        bne b5_loc_6C3C
        ; b5:6C2C LDY target_obj
        ldx a:target_obj+1
        stx z:rY
        ldx a:target_obj
        stx z:rY+1
        ; b5:6C30 LDA <$1B,X ; state
        ldy #27
        lda (rX),y
        ; b5:6C33 ANDA #$3F
        and #$3F
        ; b5:6C35 CMPA #$12 ; already climbing
        cmp #$12
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:6C37 BEQ b5_loc_6C3C
        beq b5_loc_6C3C
        ; b5:6C39 JSR enemy_ladder_start
        jsr enemy_ladder_start
b5_loc_6C3C:
        ; b5:6C3C PULS A,B,DP,X,Y,U,PC
        pla
        plx
        stx z:rB
        plx
        stx z:rY+1
        plx
        stx z:rY
        rts

; Start climbing (state $12) when the target is $38 or more higher or more than $60 lower and the last step of the enemy touched a ladder or fence.
; Only one enemy at a time climbs (climb_users). In: X enemy, Y target, col_surface and $0B4D of the last step. Changes D, Y.
enemy_ladder_start:
        ; b5:6C4B PSHS Y ; 0,S to 3,S locals, 4,S saved Y
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ; b5:6C4D LEAS <<-4,S
        phx
        phx
        phx
        phx
        ; b5:6C4F LDA #$02 ; local 0 = climbing phase, 2 = up
        lda #$02
        ; b5:6C51 STA ,S
        tsx
        sta a:$2101+0,x
        ; b5:6C53 LDD <<8,Y ; height of the target minus own height
        ldy #9
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        ; b5:6C55 SUBD <<8,X
        tax
        sec
        lda z:rB
        ldy #9
        sbc (rX),y
        sta z:rB
        txa
        dey
        sbc (rX),y
        tax
        bne L663_
        ldx z:rB
        beq L663_
        ldx #1
L663_:
        ; b5:6C57 LBEQ b5_loc_6D13 ; same level
        bne *+5
        jmp b5_loc_6D13
        ; b5:6C5B BPL b5_loc_6C72 ; target is higher
        bpl b5_loc_6C72
        ; b5:6C5D STD <<1,S
        tsx
        sta a:$2101+1,x
        ldy z:rB
        say
        sta a:$2101+2,x
        say
        ; b5:6C5F LDD #$0000 ; make it positive
        stz z:rB
        lda #$00
        ; b5:6C62 SUBD <<1,S
        tsx
        tay
        sec
        lda z:rB
        sbc a:$2101+2,x
        sta z:rB
        tya
        sbc a:$2101+1,x
        ; b5:6C64 CMPD #$0060 ; lower by less than $60: nothing
        cmp #$00
        bne L664_
        ldx z:rB
        cpx #$60
L664_:
        ; b5:6C68 LBCS b5_loc_6D13 ; less than $60 lower: stay up here
        bcs *+5
        jmp b5_loc_6D13
        ; b5:6C6C LDA #$03 ; 3 = climb down
        lda #$03
        ; b5:6C6E STA ,S
        tsx
        sta a:$2101+0,x
        ; b5:6C70 BRA b5_loc_6C7A
        bra b5_loc_6C7A
b5_loc_6C72:
        ; b5:6C72 CMPD #$0038 ; higher by less than $38: nothing
        cmp #$00
        bne L665_
        ldx z:rB
        cpx #$38
L665_:
        ; b5:6C76 LBCS b5_loc_6D13 ; less than $38 higher: no need
        bcs *+5
        jmp b5_loc_6D13
b5_loc_6C7A:
        ; b5:6C7A LDA col_floor ; low nibble = probes that touch something climbable
        lda a:col_floor
        ; b5:6C7D ANDA #$0F
        and #$0F
        ; b5:6C7F LBEQ b5_loc_6D13
        bne *+5
        jmp b5_loc_6D13
        ; b5:6C83 LDA <$21,X ; code of the thing it carries
        ldy #33
        lda (rX),y
        ; b5:6C86 BEQ b5_loc_6C9F ; nothing
        beq b5_loc_6C9F
        ; b5:6C88 LDA <<1,X
        ldy #1
        lda (rX),y
        ; b5:6C8A CMPA #$02 ; a player type: never here
        cmp #$02
        ; b5:6C8C LBCS b5_loc_6D13
        bcs *+5
        jmp b5_loc_6D13
        ; b5:6C90 LDA <$21,X
        ldy #33
        lda (rX),y
        ; b5:6C93 CMPA #$03 ; 1 = knife, 2 = kind 7
        cmp #$03
        ; b5:6C95 BCS b5_loc_6C9F
        bcc b5_loc_6C9F
        ; b5:6C97 CMPA #$04 ; 4 = dynamite
        cmp #$04
        ; b5:6C99 BEQ b5_loc_6C9F
        beq b5_loc_6C9F
        ; b5:6C9B CMPA #$07 ; 7 = kind $0E; types that climb never carry it, so the branch is not reached
        cmp #$07
        ; b5:6C9D BNE b5_loc_6D13
        beq *+5
        jmp b5_loc_6D13
b5_loc_6C9F:
        ; b5:6C9F LDA <$32,X ; b6 of +$32 = surface $0F, set again below
        ldy #50
        lda (rX),y
        ; b5:6CA2 ANDA #$BF
        and #$BF
        ; b5:6CA4 STA <$32,X
        ldy #50
        sta (rX),y
        ; b5:6CA7 CLRB  ; B = value for the AI mode, 0 = ladder
        stz z:rB
        ; b5:6CA8 LDA col_surface
        lda a:col_surface
        ; b5:6CAB CMPA #$01 ; 1 = ladder
        cmp #$01
        ; b5:6CAD BEQ b5_loc_6CDD
        bne *+5
        jmp b5_loc_6CDD
        ; b5:6CAF CMPA #$02 ; 2 = fence
        cmp #$02
        ; b5:6CB1 BNE b5_loc_6CCF
        bne b5_loc_6CCF
        ; b5:6CB3 LDD <<8,X ; this load destroys B: the low byte of the height becomes the AI mode at $6CF4 (0 in play, see analysis/bugs/b5b.md)
        ldy #9
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b5:6CB5 CMPD #$0110
        cmp #$01
        bne L666_
        ldx z:rB
        cpx #$10
L666_:
        ; b5:6CB9 BCS b5_loc_6CDD ; below $110: may climb
        bcc b5_loc_6CDD
        ; b5:6CBB CMPD #$0160
        cmp #$01
        bne L667_
        ldx z:rB
        cpx #$60
L667_:
        ; b5:6CBF BCC b5_loc_6CDD ; from $160 on: may climb
        bcs b5_loc_6CDD
        ; b5:6CC1 LDY #move_old ; not reached in play, enemies start to climb from below $110 or from $160 on: back to the position before the step
        ldx #<(move_old)
        stx z:rY
        ldx #>(move_old)
        stx z:rY+1
        ; b5:6CC5 LDD ,Y++
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        inc z:rY
        bne L668_
        inc z:rY+1
L668_:
        inc z:rY
        bne L669_
        inc z:rY+1
L669_:
        ; b5:6CC7 STD <<4,X ; X
        ldy #4
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b5:6CC9 LDD ,Y++
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        inc z:rY
        bne L670_
        inc z:rY+1
L670_:
        inc z:rY
        bne L671_
        inc z:rY+1
L671_:
        ; b5:6CCB STD <<6,X ; depth
        ldy #6
        sta (rX),y
        tax
        lda z:rB
        iny
        sta (rX),y
        sax
        ; b5:6CCD BCS b5_loc_6D13 ; always taken: LDD and STD leave the C of the compare
        bcs *+5
        jmp b5_loc_6D13
b5_loc_6CCF:
        ; b5:6CCF CMPA #$03 ; 3 = fence as well
        cmp #$03
        ; b5:6CD1 BEQ b5_loc_6CDD
        beq b5_loc_6CDD
        ; b5:6CD3 LDB <$32,X ; all others, in practice $0F = ladder of mission 2
        ldy #50
        lda (rX),y
        sta z:rB
        ; b5:6CD6 ORB #$40
        lda z:rB
        ora #$40
        sta z:rB
        ; b5:6CD8 STB <$32,X
        lda z:rB
        ldy #50
        sta (rX),y
        ; b5:6CDB LDB #$80 ; AI mode 0 with b7
        ldx #$80
        stx z:rB
b5_loc_6CDD:
        ; b5:6CDD STB <<1,S ; local 1 = AI mode
        tsx
        lda z:rB
        sta a:$2101+1,x
        ; b5:6CDF ANDB #$0F ; index of the list of climbers: always 0
        lda z:rB
        and #$0F
        sta z:rB
        ; b5:6CE1 TFR B,A
        lda z:rB
        ; b5:6CE3 INCA  ; limit = index + 1 = 1 climber
        inc a
        ; b5:6CE4 STA <<2,S
        tsx
        sta a:$2101+2,x
        ; b5:6CE6 LDY #climb_users ; enemies already on this ladder
        ldx #<(climb_users)
        stx z:rY
        ldx #>(climb_users)
        stx z:rY+1
        ; b5:6CEA LDA B,Y ; number of climbers
        ldy z:rB
        lda (rY),y
        ; b5:6CEC CMPA <<2,S
        tsx
        cmp a:$2101+2,x
        ; b5:6CEE BCC b5_loc_6D13 ; ladder is occupied
        bcs b5_loc_6D13
        ; b5:6CF0 INC B,Y ; take the place; climb_end (b1:4FB7) gives it back
        ldy z:rB
        lda (rY),y
        inc a
        sta (rY),y
        ; b5:6CF2 LDA <<1,S
        tsx
        lda a:$2101+1,x
        ; b5:6CF4 STA <$38,X ; AI mode: 0 or $80 in play, not a ladder number
        ldy #56
        sta (rX),y
        ; b5:6CF7 LDA ,S ; phase 2 = up, 3 = down
        tsx
        lda a:$2101+0,x
        ; b5:6CF9 STA <$37,X
        ldy #55
        sta (rX),y
        ; b5:6CFC LDA #$12 ; state $12 = climbing
        lda #$12
        ; b5:6CFE STA <$1B,X
        ldy #27
        sta (rX),y
        ; b5:6D01 LDA <$31,X ; b4 of +$31 = climbs
        ldy #49
        lda (rX),y
        ; b5:6D04 ORA #$10
        ora #$10
        ; b5:6D06 TSTB  ; B is 0 since $6CDF, so b3 (no steps sideways) is always set, for fences too; harmless
        ldx z:rB
        ; b5:6D07 BNE b5_loc_6D0B
        bne b5_loc_6D0B
        ; b5:6D09 ORA #$08
        ora #$08
b5_loc_6D0B:
        ; b5:6D0B STA <$31,X
        ldy #49
        sta (rX),y
        ; b5:6D0E LDD <<4,S ; saved Y = the target
        tsx
        ldy a:$2101+5,x
        sty z:rB
        lda a:$2101+4,x
        ; b5:6D10 STD <$2D,X ; +$2D = the player it climbs after
        ldy #45
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
b5_loc_6D13:
        ; b5:6D13 LEAS <<4,S
        plx
        plx
        plx
        plx
        ; b5:6D15 PULS Y,PC
        plx
        stx z:rY+1
        plx
        stx z:rY
        rol a
        eor #1
        ror a
        rts

; Ladder of mission 2: section 1, cam_x from $1100 and cam_y below $120. Send enemies that have +$31 b3 set to the ladder (AI mode $0F), unless
; a player is on a ladder. +$31 b3 is only set while an enemy climbs (state $12), and this runs in state 0: the mode is never given.
enemy_mode_f_check:
        ; b5:6D17 LDA <mission
        lda z:mission
        ; b5:6D19 LDB <section ; compares mission and section together
        ldx z:section
        stx z:rB
        ; b5:6D1B CMPD #$0201
        cmp #$02
        bne L672_
        ldx z:rB
        cpx #$01
L672_:
        ; b5:6D1F BNE b5_loc_6D60
        bne b5_loc_6D60
        ; b5:6D21 LDD <cam_x ; rarely reached: section 1 of mission 2. Last part of the section only
        ldx z:cam_x+1
        stx z:rB
        lda z:cam_x
        ; b5:6D23 CMPD #$1100
        cmp #$11
        bne L673_
        ldx z:rB
        cpx #$00
L673_:
        ; b5:6D27 BCS b5_loc_6D60
        bcc b5_loc_6D60
        ; b5:6D29 LDD <cam_y
        ldx z:cam_y+1
        stx z:rB
        lda z:cam_y
        ; b5:6D2B CMPD #$0120
        cmp #$01
        bne L674_
        ldx z:rB
        cpx #$20
L674_:
        ; b5:6D2F BCC b5_loc_6D60 ; already above the ladder
        bcs b5_loc_6D60
        ; b5:6D31 LDA p1_climb_flags ; b3 = a player is on a ladder
        lda a:p1_climb_flags
        ; b5:6D34 ORA p2_climb_flags
        ora a:p2_climb_flags
        ; b5:6D37 ANDA #$08
        and #$08
        ; b5:6D39 BNE b5_loc_6D60
        bne b5_loc_6D60
        ; b5:6D3B LDY #ladder_types
        ldx #<(ladder_types)
        stx z:rY
        ldx #>(ladder_types)
        stx z:rY+1
        ; b5:6D3F LDA <<1,X
        ldy #1
        lda (rX),y
        ; b5:6D41 CMPA #$22
        cmp #$22
        ; b5:6D43 BCS b5_loc_6D47
        bcc b5_loc_6D47
        ; b5:6D45 SUBA #$17 ; $22 -> $0B, $23 -> $0C; no such enemy came here in play
        sec
        sbc #$17
b5_loc_6D47:
        ; b5:6D47 LDA A,Y ; type cannot climb
        tay
        lda (rY),y
        ; b5:6D49 BNE b5_loc_6D60
        bne b5_loc_6D60
        ; b5:6D4B LDA <$38,X ; already on its way
        ldy #56
        lda (rX),y
        ; b5:6D4E ANDA #$0F
        and #$0F
        ; b5:6D50 CMPA #$0F
        cmp #$0F
        ; b5:6D52 BEQ b5_loc_6D60
        beq b5_loc_6D60
        ; b5:6D54 LDA <$31,X
        ldy #49
        lda (rX),y
        ; b5:6D57 BITA #$08 ; b3 of the enemy, cleared at the end of every climb (b1:4FEE)
        bit #$08
        ; b5:6D59 BEQ b5_loc_6D60
        beq b5_loc_6D60
        ; b5:6D5B LDA #$0F ; never reached, see the header: AI mode $0F = go to the ladder, b1:4A7A
        lda #$0F
        ; b5:6D5D STA <$38,X
        ldy #56
        sta (rX),y
b5_loc_6D60:
        ; b5:6D60 RTS
        rol a
        eor #1
        ror a
        rts
