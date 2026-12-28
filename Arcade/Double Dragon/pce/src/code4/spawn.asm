; CODE4: translated from the arcade code b0:5F85 - b0:652F

; Called once per pass by the main loop: work off the enemy scripts and item lists of the section, then start the waiting enemies whose
; trigger is reached. During the stage end sequence the lists of the next mission are loaded already. U kept.
enemies_spawn:
        ; b0:5F85 PSHS U
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; b0:5F87 LDA stage_end_phase ; 0 = no stage end sequence, $FF = sequence over
        lda a:stage_end_phase
        ; b0:5F8A BEQ b0_loc_5FAC
        beq b0_loc_5FAC
        ; b0:5F8C CMPA #$FF
        cmp #$FF
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b0:5F8E BEQ b0_loc_5FC0
        beq b0_loc_5FC0
        ; b0:5F90 LDA <mission ; A:B = mission and area
        lda z:mission
        ; b0:5F92 LDB <area_no
        ldx z:area_no
        stx z:rB
        ; b0:5F94 CMPD #$0204 ; mission 2 area 4 has no walk to the next mission
        cmp #$02
        bne L134_
        ldx z:rB
        cpx #$04
L134_:
        ; b0:5F98 BEQ b0_loc_5FAC
        beq b0_loc_5FAC
        ; b0:5F9A LDA <mission ; during the stage end sequence use the lists of the next mission; after mission 3 that is 4, which has no lists
        lda z:mission
        ; b0:5F9C INCA
        inc a
        ; b0:5F9D CLRB
        stz z:rB
        ; b0:5F9E CMPD spawn_mission ; loaded already
        cmp a:spawn_mission
        bne L135_
        ldx z:rB
        cpx a:spawn_mission+1
L135_:
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b0:5FA2 BEQ b0_loc_5FC0 ; lists are loaded: go on
        beq b0_loc_5FC0
        ; b0:5FA4 STD spawn_mission
        sta a:spawn_mission
        ldx z:rB
        stx a:spawn_mission+1
        ; b0:5FA7 CLR spawn_flags ; run the script again
        stz a:spawn_flags
        clc
        ; b0:5FAA BRA b0_loc_5FC0
        bra b0_loc_5FC0
b0_loc_5FAC:
        ; b0:5FAC LDA <mission ; normal play: compare with the area whose lists are loaded
        lda z:mission
        ; b0:5FAE LDB <area_no
        ldx z:area_no
        stx z:rB
        ; b0:5FB0 CMPD spawn_mission
        cmp a:spawn_mission
        bne L136_
        ldx z:rB
        cpx a:spawn_mission+1
L136_:
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b0:5FB4 BLS b0_loc_5FC0 ; only forward, an area is filled once
        bcs b0_loc_5FC0
        beq b0_loc_5FC0
        ; b0:5FB6 LDA <mission
        lda z:mission
        ; b0:5FB8 LDB <area_no
        ldx z:area_no
        stx z:rB
        ; b0:5FBA STD spawn_mission
        sta a:spawn_mission
        ldx z:rB
        stx a:spawn_mission+1
        ; b0:5FBD CLR spawn_flags ; all flags off: script and items run again
        stz a:spawn_flags
        clc
b0_loc_5FC0:
        ; b0:5FC0 LDA stage_ending ; not 0 during the stage end sequence: go on in spite of a dead boss
        lda a:stage_ending
        ; b0:5FC3 BNE b0_loc_5FCA
        bne b0_loc_5FCA
        ; b0:5FC5 LDA stage_flags ; b7 = the boss is gone
        lda a:stage_flags
        ; b0:5FC8 BMI b0_loc_5FF1 ; no more enemies
        bmi b0_loc_5FF1
b0_loc_5FCA:
        ; b0:5FCA JSR section_spawn ; enemies at fixed places
        jsr section_spawn
        ; b0:5FCD JSR zone_spawn ; enemies that come in at the edges of the picture
        jsr zone_spawn
        ; b0:5FD0 JSR items_place ; items that lie around
        jsr items_place
        ; b0:5FD3 JSR boss_spawn ; boss of missions 1 and 3
        jsr boss_spawn
        ; b0:5FD6 JSR boss_spawn_m0 ; boss of mission 0
        jsr boss_spawn_m0
        ; b0:5FD9 LDX #enemies
        ldx #<(enemies)
        stx z:rX
        ldx #>(enemies)
        stx z:rX+1
b0_loc_5FDC:
        ; b0:5FDC LDA ,X ; b7 = in use, b4 = waiting for its trigger
        lda (rX)
        ; b0:5FDE BITA #$80 ; record in use
        bit #$80
        ; b0:5FE0 BEQ b0_loc_5FE9
        beq b0_loc_5FE9
        ; b0:5FE2 BITA #$10 ; waits for its trigger
        bit #$10
        ; b0:5FE4 BEQ b0_loc_5FE9 ; it moves on its own already
        beq b0_loc_5FE9
        ; b0:5FE6 JSR spawn_trigger
        jsr spawn_trigger
b0_loc_5FE9:
        ; b0:5FE9 LEAX <$55,X
        tay
        clc
        lda z:rX
        adc #85
        sta z:rX
        bcc L137_
        inc z:rX+1
L137_:
        tya
        ; b0:5FEC CMPX #$075B ; all 9 records, the boss included
        ldx z:rX+1
        cpx #$07
        bne L138_
        ldx z:rX
        cpx #$5B
L138_:
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b0:5FEF BNE b0_loc_5FDC
        bne b0_loc_5FDC
b0_loc_5FF1:
        ; b0:5FF1 PULS U,PC
        plx
        stx z:rU+1
        plx
        stx z:rU
        rts

; Enemies that appear just outside the picture, by zone of cam_x. Each list is worked off once: at most zone_limit of them live at the
; same time, the rest waits in zone_resume. Going back does not start an old zone again. U kept.
zone_spawn:
        ; b0:5FF7 PSHS U
        ; b0:5FF9 LDA zone_flags
        lda a:zone_flags
        ; b0:5FFC BMI b0_loc_6006 ; b7 = table pointer is set
        bmi b0_loc_6006
        ; b0:5FFE LDY #zone_spawn_tbl ; first zone
        ldx #<(zone_spawn_tbl)
        stx z:rY
        ldx #>(zone_spawn_tbl)
        stx z:rY+1
        ; b0:6002 STY zone_entry
        ldx z:rY
        stx a:zone_entry+1
        ldx z:rY+1
        stx a:zone_entry
b0_loc_6006:
        ; b0:6006 LDY zone_entry
        ldx a:zone_entry+1
        stx z:rY
        ldx a:zone_entry
        stx z:rY+1
b0_loc_600A:
        ; b0:600A LDD <cam_x
        ldx z:cam_x+1
        stx z:rB
        lda z:cam_x
        ; b0:600C CMPD ,Y ; find the zone that holds cam_x
        cmp (rY)
        bne L139_
        tax
        lda z:rB
        ldy #1
        cmp (rY),y
        sax
L139_:
        ; b0:600F BCC b0_loc_6015
        bcs b0_loc_6015
        ; b0:6011 LEAY <<-4,Y ; one zone back. Never executed: in no mission the camera returns into an earlier zone
        tay
        sec
        lda z:rY
        sbc #4
        sta z:rY
        bcs L140_
        dec z:rY+1
L140_:
        tya
        ; b0:6013 BRA b0_loc_600A
        bra b0_loc_600A
b0_loc_6015:
        ; b0:6015 CMPD <<4,Y ; start of the next zone
        ldy #4
        cmp (rY),y
        bne L141_
        tax
        lda z:rB
        iny
        cmp (rY),y
        sax
L141_:
        ; b0:6018 BCS b0_loc_601E ; cam_x is inside this zone
        bcc b0_loc_601E
        ; b0:601A LEAY <<4,Y ; one zone on
        tay
        clc
        lda z:rY
        adc #4
        sta z:rY
        bcc L142_
        inc z:rY+1
L142_:
        tya
        ; b0:601C BRA b0_loc_600A
        bra b0_loc_600A
b0_loc_601E:
        ; b0:601E CMPY zone_entry ; Y = zone of the camera
        ldx z:rY+1
        cpx a:zone_entry
        bne L143_
        ldx z:rY
        cpx a:zone_entry+1
L143_:
        ; b0:6022 BLS b0_loc_6035 ; no new zone
        bcc b0_loc_6035
        beq b0_loc_6035
        ; b0:6024 STY zone_entry ; a new zone begins
        ldx z:rY
        stx a:zone_entry+1
        ldx z:rY+1
        stx a:zone_entry
        ; b0:6028 LDY <<2,Y ; its list
        ldy #2
        lda (rY),y
        sta z:rT
        iny
        lda (rY),y
        sta z:rY
        lda z:rT
        sta z:rY+1
        ; b0:602B LDA zone_flags
        lda a:zone_flags
        ; b0:602E ANDA #$80 ; forget the rest of the old list
        and #$80
        ; b0:6030 STA zone_flags
        sta a:zone_flags
        ; b0:6033 BRA b0_loc_604A
        bra b0_loc_604A
b0_loc_6035:
        ; b0:6035 LDY <<2,Y ; list from the start
        ldy #2
        lda (rY),y
        sta z:rT
        iny
        lda (rY),y
        sta z:rY
        lda z:rT
        sta z:rY+1
        ; b0:6038 LDA zone_flags
        lda a:zone_flags
        ; b0:603B BPL b0_loc_604A ; very first pass
        bpl b0_loc_604A
        ; b0:603D LDA zone_flags
        lda a:zone_flags
        ; b0:6040 ANDA #$40
        and #$40
        ; b0:6042 LBEQ b0_loc_60E4 ; the list is finished
        bne *+5
        jmp b0_loc_60E4
        ; b0:6046 LDY zone_resume ; go on where the limit stopped it. Never executed: no list of the ROM is longer than its limit
        ldx a:zone_resume+1
        stx z:rY
        ldx a:zone_resume
        stx z:rY+1
b0_loc_604A:
        ; b0:604A LDX #enemies ; X = enemy record to try
        ldx #<(enemies)
        stx z:rX
        ldx #>(enemies)
        stx z:rX+1
b0_loc_604D:
        ; b0:604D LDA ,Y
        lda (rY)
        ; b0:604F CMPA #$FF ; $FF: end of the list
        cmp #$FF
        ; b0:6051 LBEQ b0_loc_60DC ; finished
        bne *+5
        jmp b0_loc_60DC
        ; b0:6055 CMPA #$FC ; $FC n: camera relative enemies, at most n alive
        cmp #$FC
        ; b0:6057 BNE b0_loc_606C
        bne b0_loc_606C
        ; b0:6059 LDA zone_flags
        lda a:zone_flags
        ; b0:605C ORA #$40 ; b6 = list not finished
        ora #$40
        ; b0:605E STA zone_flags
        sta a:zone_flags
        ; b0:6061 LEAY <<1,Y
        inc z:rY
        bne L144_
        inc z:rY+1
L144_:
        ; b0:6063 LDA ,Y
        lda (rY)
        ; b0:6065 STA zone_limit ; n
        sta a:zone_limit
        ; b0:6068 LEAY <<1,Y
        inc z:rY
        bne L145_
        inc z:rY+1
L145_:
        ; b0:606A BRA b0_loc_604D
        bra b0_loc_604D
b0_loc_606C:
        ; b0:606C CMPA #$FB ; $FB pointer: go on there
        cmp #$FB
        ; b0:606E BNE b0_loc_6075
        bne b0_loc_6075
        ; b0:6070 LDY <<1,Y ; never executed, the command is not used
        ldy #1
        lda (rY),y
        sta z:rT
        iny
        lda (rY),y
        sta z:rY
        lda z:rT
        sta z:rY+1
        ; b0:6073 BRA b0_loc_604D
        bra b0_loc_604D
b0_loc_6075:
        ; b0:6075 LDA zone_flags
        lda a:zone_flags
        ; b0:6078 ANDA #$40
        and #$40
        ; b0:607A BEQ b0_loc_60E4 ; list without $FC: ignored
        bne *+5
        jmp b0_loc_60E4
        ; b0:607C LDA enemy_flag45_n ; limit reached: go on here later
        lda a:enemy_flag45_n
        ; b0:607F CMPA zone_limit ; as many as allowed are alive: go on later
        cmp a:zone_limit
        ; b0:6082 BCC b0_loc_60CE ; wait until one of them is gone
        bcc *+5
        jmp b0_loc_60CE
        ; b0:6084 LDA ,X
        lda (rX)
        ; b0:6086 ANDA #$80 ; b7 = record in use
        and #$80
        ; b0:6088 BNE b0_loc_60C6 ; try the next record
        bne b0_loc_60C6
        ; b0:608A STY <$43,X ; +$43 = pointer to the spawn record
        lda z:rY+1
        ldy #67
        sta (rX),y
        lda z:rY
        iny
        sta (rX),y
        ; b0:608E LDA ,X
        lda (rX)
        ; b0:6090 ORA #$91 ; active, waiting for its trigger; not in play
        ora #$91
        ; b0:6092 STA ,X
        sta (rX)
        ; b0:6094 INC enemy_count ; counts as alive from now on
        inc a:enemy_count
        ; b0:6097 CLR <$47,X ; no group delay
        ldy #71
        cla
        sta (rX),y
        ; b0:609A CLR <$46,X ; no delay
        ldy #70
        cla
        sta (rX),y
        ; b0:609D CLR <$4A,X ; spawn record not unpacked
        ldy #74
        cla
        sta (rX),y
        ; b0:60A0 CLR <$45,X
        ldy #69
        cla
        sta (rX),y
        ; b0:60A3 LDA zone_flags
        lda a:zone_flags
        ; b0:60A6 ANDA #$40
        and #$40
        ; b0:60A8 BEQ b0_loc_60B0 ; always set here
        beq b0_loc_60B0
        ; b0:60AA DEC <$45,X ; +$45 not 0 = x is relative to the camera
        ldy #69
        lda (rX),y
        dec a
        sta (rX),y
        ; b0:60AD INC enemy_flag45_n ; counted separately, see zone_limit
        inc a:enemy_flag45_n
b0_loc_60B0:
        ; b0:60B0 LDA <<4,Y
        ldy #4
        lda (rY),y
        ; b0:60B2 ANDA #$40 ; b6 of byte 4: $100 further right
        and #$40
        ; b0:60B4 ANDCC #$FE
        clc
        ; b0:60B6 LSLA  ; b6 to bit 0 of A
        asl a
        ; b0:60B7 LSLA
        asl a
        ; b0:60B8 ROLA
        rol a
        ; b0:60B9 CLRB
        stz z:rB
        ; b0:60BA ADDD <cam_x ; together with the +$30 a little inside the left edge
        tax
        clc
        lda z:rB
        adc z:cam_x+1
        sta z:rB
        txa
        adc z:cam_x
        ; b0:60BC ADDD #$0030
        tax
        clc
        lda z:rB
        adc #$30
        sta z:rB
        txa
        adc #$00
        ; b0:60BF STA <$48,X ; +$48/+$49 = cam_x + $30 (+$100); nobody reads them of an enemy
        ldy #72
        sta (rX),y
        ; b0:60C2 LEAY <<$0A,Y ; next record of the list
        tay
        clc
        lda z:rY
        adc #10
        sta z:rY
        bcc L146_
        inc z:rY+1
L146_:
        tya
        ; b0:60C4 BRA b0_loc_604D
        jmp b0_loc_604D
b0_loc_60C6:
        ; b0:60C6 LEAX <$55,X
        tay
        clc
        lda z:rX
        adc #85
        sta z:rX
        bcc L147_
        inc z:rX+1
L147_:
        tya
        ; b0:60C9 CMPX #$0706
        ldx z:rX+1
        cpx #$07
        bne L148_
        ldx z:rX
        cpx #$06
L148_:
        ; b0:60CC BCS b0_loc_6075 ; records 0-7
        bcs *+5
        jmp b0_loc_6075
b0_loc_60CE:
        ; b0:60CE STY zone_resume ; no room: remember the place. Never executed, see b0:6046
        ldx z:rY
        stx a:zone_resume+1
        ldx z:rY+1
        stx a:zone_resume
        ; b0:60D2 LDA zone_flags
        lda a:zone_flags
        ; b0:60D5 ORA #$20 ; b5 is never read
        ora #$20
        ; b0:60D7 STA zone_flags
        sta a:zone_flags
        ; b0:60DA BRA b0_loc_60E4
        bra b0_loc_60E4
b0_loc_60DC:
        ; b0:60DC LDA zone_flags
        lda a:zone_flags
        ; b0:60DF ANDA #$9F ; end of the list: b6 and b5 off
        and #$9F
        ; b0:60E1 STA zone_flags
        sta a:zone_flags
b0_loc_60E4:
        ; b0:60E4 LDA zone_flags
        lda a:zone_flags
        ; b0:60E7 ORA #$80 ; b7 = zone has been looked at
        ora #$80
        ; b0:60E9 STA zone_flags
        sta a:zone_flags
        ; b0:60EC PULS U,PC
        rts

; Once per section: create an enemy, waiting for its trigger, for every record of the script of spawn_mission and spawn_section. U kept.
; Spawn record, 10 bytes: 0 x low, 1 y low, 2 delay (b7-4, in 16 passes) and y high (b3-0), 3 trigger distance / 8,
; 4 type index (b4-0), b5 trigger side, b6 for +$48, 5 first state, 6 b7-6 for +$3E, b5-3 entrance number +$4B, b1-0 z high,
; 7 z low, 8 b7-6 for +$17 (b7 boss), b5 pose $67, b3-0 item code, 9 x high.
; Commands: $FF end, $FE n group of n, $FD and $FC skipped here, $FB pointer = go on there. The ROM uses only $FF.
section_spawn:
        ; b0:60EE PSHS U
        ; b0:60F0 LDA spawn_flags
        lda a:spawn_flags
        ; b0:60F3 LBMI b0_loc_61EA ; b7 = done for this section
        bpl *+5
        jmp b0_loc_61EA
        ; b0:60F7 LDA spawn_mission ; by mission. For 4 (stage end after the last boss) the table is too short: Y becomes $2030, see the bugs file
        lda a:spawn_mission
        ; b0:60FA LSLA
        asl a
        ; b0:60FB LDY #spawn_script_tbl
        ldx #<(spawn_script_tbl)
        stx z:rY
        ldx #>(spawn_script_tbl)
        stx z:rY+1
        ; b0:60FF LDY A,Y ; list of the sections
        tay
        lda (rY),y
        sta z:rT
        iny
        lda (rY),y
        sta z:rY
        lda z:rT
        sta z:rY+1
        ; b0:6102 LDA spawn_section ; by section
        lda a:spawn_section
        ; b0:6105 LSLA
        asl a
        ; b0:6106 LDY A,Y ; Y = script
        tay
        lda (rY),y
        sta z:rT
        iny
        lda (rY),y
        sta z:rY
        lda z:rT
        sta z:rY+1
        ; b0:6109 LDX #enemies
        ldx #<(enemies)
        stx z:rX
        ldx #>(enemies)
        stx z:rX+1
b0_loc_610C:
        ; b0:610C LDA ,Y ; next entry; Y may be $2030, the RAM of the sprite CPU, which reads as $FF while that CPU runs
        lda z:rY+1
        cmp #$40
        bcs Qx0610C
        lda #$FF
        bra Qy0610C
Qx0610C:
        lda (rY)
Qy0610C:
        ; b0:610E CMPA #$FF ; $FF: end
        cmp #$FF
        ; b0:6110 LBEQ b0_loc_61DA
        bne *+5
        jmp b0_loc_61DA
        ; b0:6114 CMPA #$FE ; $FE n: the next n enemies follow each other
        cmp #$FE
        ; b0:6116 BNE b0_loc_6129
        bne b0_loc_6129
        ; b0:6118 LDA spawn_flags ; not used by any script: never executed
        lda a:spawn_flags
        ; b0:611B ANDA #$F0
        and #$F0
        ; b0:611D ORA <<1,Y ; b3-0 = members
        ldy #1
        ora (rY),y
        ; b0:611F ORA #$10 ; b4 = group running
        ora #$10
        ; b0:6121 STA spawn_flags
        sta a:spawn_flags
        ; b0:6124 LEAY <<2,Y
        inc z:rY
        bne L149_
        inc z:rY+1
L149_:
        inc z:rY
        bne L150_
        inc z:rY+1
L150_:
        ; b0:6126 LBRA b0_loc_610C
        bra b0_loc_610C
b0_loc_6129:
        ; b0:6129 CMPA #$FD ; $FD: ignored
        cmp #$FD
        ; b0:612B BNE b0_loc_6131
        bne b0_loc_6131
        ; b0:612D LEAY <<1,Y ; never executed
        inc z:rY
        bne L151_
        inc z:rY+1
L151_:
        ; b0:612F BRA b0_loc_610C
        bra b0_loc_610C
b0_loc_6131:
        ; b0:6131 CMPA #$FC ; $FC: skipped, here without its argument
        cmp #$FC
        ; b0:6133 BNE b0_loc_6139
        bne b0_loc_6139
        ; b0:6135 LEAY <<1,Y ; never executed
        inc z:rY
        bne L152_
        inc z:rY+1
L152_:
        ; b0:6137 BRA b0_loc_610C
        bra b0_loc_610C
b0_loc_6139:
        ; b0:6139 CMPA #$FB ; $FB: jump
        cmp #$FB
        ; b0:613B BNE b0_loc_6142 ; jump
        bne b0_loc_6142
        ; b0:613D LDY <<1,Y ; never executed
        ldy #1
        lda (rY),y
        sta z:rT
        iny
        lda (rY),y
        sta z:rY
        lda z:rT
        sta z:rY+1
        ; b0:6140 BRA b0_loc_610C
        bra b0_loc_610C
b0_loc_6142:
        ; b0:6142 LDA spawn_flags
        lda a:spawn_flags
        ; b0:6145 ANDA #$40 ; b6 as limit switch; always 0 here, items_place sets it after this routine
        and #$40
        ; b0:6147 BEQ b0_loc_6151
        beq b0_loc_6151
        ; b0:6149 LDA enemy_flag45_n ; never executed for that reason
        lda a:enemy_flag45_n
        ; b0:614C CMPA spawn_limit ; always 0
        cmp a:spawn_limit
        ; b0:614F BCC b0_loc_61CC
        bcc *+5
        jmp b0_loc_61CC
b0_loc_6151:
        ; b0:6151 LDA ,X ; b7 = record in use
        lda (rX)
        ; b0:6153 ANDA #$80
        and #$80
        ; b0:6155 BNE b0_loc_61C2
        beq *+5
        jmp b0_loc_61C2
        ; b0:6157 STY <$43,X ; +$43 = pointer to the spawn record
        lda z:rY+1
        ldy #67
        sta (rX),y
        lda z:rY
        iny
        sta (rX),y
        ; b0:615B LDA ,X
        lda (rX)
        ; b0:615D ORA #$91 ; active, waiting for its trigger; not in play
        ora #$91
        ; b0:615F STA ,X
        sta (rX)
        ; b0:6161 LDA #$07 ; pose 7 = standing
        lda #$07
        ; b0:6163 STA <<2,X
        ldy #2
        sta (rX),y
        ; b0:6165 INC enemy_count ; counts as alive from now on
        inc a:enemy_count
        ; b0:6168 LDA #$00
        lda #$00
        ; b0:616A STA <$47,X ; no group delay
        ldy #71
        sta (rX),y
        ; b0:616D STA <$46,X ; no delay
        ldy #70
        sta (rX),y
        ; b0:6170 STA <$4A,X ; spawn record not unpacked
        ldy #74
        sta (rX),y
        ; b0:6173 STA <$45,X ; fixed position
        ldy #69
        sta (rX),y
        ; b0:6176 LDA spawn_flags
        lda a:spawn_flags
        ; b0:6179 ANDA #$40
        and #$40
        ; b0:617B BEQ b0_loc_6183 ; always 0, see b0:6145
        beq b0_loc_6183
        ; b0:617D DEC <$45,X ; never executed
        ldy #69
        lda (rX),y
        dec a
        sta (rX),y
        ; b0:6180 INC enemy_flag45_n
        inc a:enemy_flag45_n
b0_loc_6183:
        ; b0:6183 LDA <<4,Y
        ldy #4
        lda (rY),y
        ; b0:6185 ANDA #$40 ; b6 of byte 4 to bit 0 of A
        and #$40
        ; b0:6187 ANDCC #$FE
        clc
        ; b0:6189 LSLA
        asl a
        ; b0:618A LSLA
        asl a
        ; b0:618B ROLA
        rol a
        ; b0:618C ADDA spawn_x_base ; always 0
        clc
        adc a:spawn_x_base
        ; b0:618F STA <$48,X ; +$48/+$49: nobody reads them of an enemy
        ldy #72
        sta (rX),y
        ; b0:6192 CLR <$49,X
        ldy #73
        cla
        sta (rX),y
        ; b0:6195 LDA spawn_flags
        lda a:spawn_flags
        ; b0:6198 ANDA #$10
        and #$10
        ; b0:619A BEQ b0_loc_61BD ; not in a group
        beq b0_loc_61BD
        ; b0:619C DEC <$49,X ; never executed, no groups
        ldy #73
        lda (rX),y
        dec a
        sta (rX),y
        ; b0:619F LDA spawn_group_pos ; +$47 = position in the group, 8 passes each
        lda a:spawn_group_pos
        ; b0:61A2 STA <$47,X
        ldy #71
        sta (rX),y
        ; b0:61A5 INC spawn_group_pos
        inc a:spawn_group_pos
        ; b0:61A8 DEC spawn_flags ; one member less to come
        dec a:spawn_flags
        ; b0:61AB LDA spawn_flags
        lda a:spawn_flags
        ; b0:61AE ANDA #$0F
        and #$0F
        ; b0:61B0 BNE b0_loc_6142 ; more members
        beq *+5
        jmp b0_loc_6142
        ; b0:61B2 LDA spawn_flags
        lda a:spawn_flags
        ; b0:61B5 ANDA #$EF ; group complete
        and #$EF
        ; b0:61B7 STA spawn_flags
        sta a:spawn_flags
        ; b0:61BA CLR spawn_group_pos
        stz a:spawn_group_pos
b0_loc_61BD:
        ; b0:61BD LEAY <<$0A,Y ; next record of the script
        tay
        clc
        lda z:rY
        adc #10
        sta z:rY
        bcc L153_
        inc z:rY+1
L153_:
        tya
        ; b0:61BF LBRA b0_loc_610C
        jmp b0_loc_610C
b0_loc_61C2:
        ; b0:61C2 LEAX <$55,X
        tay
        clc
        lda z:rX
        adc #85
        sta z:rX
        bcc L154_
        inc z:rX+1
L154_:
        tya
        ; b0:61C5 CMPX #$0706 ; record 9 = boss
        ldx z:rX+1
        cpx #$07
        bne L155_
        ldx z:rX
        cpx #$06
L155_:
        ; b0:61C8 LBCS b0_loc_6142 ; try the next of the 8 records
        bcs *+5
        jmp b0_loc_6142
b0_loc_61CC:
        ; b0:61CC STY spawn_resume ; no free record: the rest of the script is lost, spawn_resume is never read. Never executed, enough records are free at each new section
        ldx z:rY
        stx a:spawn_resume+1
        ldx z:rY+1
        stx a:spawn_resume
        ; b0:61D0 LDA spawn_flags
        lda a:spawn_flags
        ; b0:61D3 ORA #$20 ; b5 = stopped; never read
        ora #$20
        ; b0:61D5 STA spawn_flags
        sta a:spawn_flags
        ; b0:61D8 BRA b0_loc_61E2
        bra b0_loc_61E2
b0_loc_61DA:
        ; b0:61DA LDA spawn_flags
        lda a:spawn_flags
        ; b0:61DD ANDA #$9F ; end: b6 and b5 off
        and #$9F
        ; b0:61DF STA spawn_flags
        sta a:spawn_flags
b0_loc_61E2:
        ; b0:61E2 LDA spawn_flags
        lda a:spawn_flags
        ; b0:61E5 ORA #$80 ; b7 = done for this section
        ora #$80
        ; b0:61E7 STA spawn_flags
        sta a:spawn_flags
b0_loc_61EA:
        ; b0:61EA PULS U,PC
        rts

; Enemy X waits (b4 of +0). Unpack its spawn record once, then watch trigger and delay; at the end put it into play (b6).
; +$4A: b4 = record unpacked, b7 = started. +$46 = delay in passes, +$47 = position in the group. X, U kept.
spawn_trigger:
        ; b0:61EC PSHS U,X
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; b0:61EE LEAS <<-4,S ; locals: 0-1 distance, 2 side
        phx
        phx
        phx
        phx
        ; b0:61F0 LDY <$43,X ; Y = spawn record
        ldy #67
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; b0:61F4 LDA <$4A,X
        ldy #74
        lda (rX),y
        ; b0:61F7 BITA #$90 ; b7 and b4 at once: N = started, not zero = unpacked
        tax
        and #$90
        sax
        ; b0:61F9 LBMI b0_loc_633A ; b7: started already
        bpl *+5
        jmp b0_loc_633A
        ; b0:61FD BNE b0_loc_627E ; b4: unpacked already
        beq *+5
        jmp b0_loc_627E
        ; b0:61FF LDA <$45,X
        ldy #69
        lda (rX),y
        ; b0:6202 BNE b0_loc_6219 ; camera relative ones get x and y when they start; object_reset is skipped as well, so old fields of the record stay
        bne b0_loc_6219
        ; b0:6204 JSR object_reset
        jsr object_reset
        ; b0:6207 LDA <<9,Y ; x = byte 9 : byte 0
        ldy #9
        lda (rY),y
        ; b0:6209 LDB ,Y
        tax
        lda (rY)
        sta z:rB
        sax
        ; b0:620B STD <<4,X
        ldy #4
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b0:620D CLR <<$0A,X
        ldy #10
        cla
        sta (rX),y
        ; b0:620F LDD <<1,Y ; y = b3-0 of byte 2 : byte 1
        ldy #2
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        ; b0:6211 EXG A,B
        ldx z:rB
        sta z:rB
        txa
        ; b0:6213 ANDA #$0F
        and #$0F
        ; b0:6215 STD <<6,X
        ldy #6
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b0:6217 CLR <<$0B,X
        ldy #11
        cla
        sta (rX),y
b0_loc_6219:
        ; b0:6219 LDD <<6,Y ; z = b1-0 of byte 6 : byte 7
        ldy #7
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        ; b0:621B ANDA #$03
        and #$03
        ; b0:621D STD <<8,X
        ldy #8
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b0:621F CLR <<$0C,X
        ldy #12
        cla
        sta (rX),y
        clc
        ; b0:6221 LDA <<2,Y
        ldy #2
        lda (rY),y
        ; b0:6223 ANDA #$F0
        and #$F0
        ; b0:6225 STA <$46,X ; delay in passes, multiple of 16; 0 in all records of the ROM
        ldy #70
        sta (rX),y
        ; b0:6228 LDA <<4,Y
        ldy #4
        lda (rY),y
        ; b0:622A ANDA #$1F ; type index
        and #$1F
        ; b0:622C STA <$17,X ; +$17 = type index, 0 = type 2
        ldy #23
        sta (rX),y
        ; b0:622F LDU #enemy_type_tbl
        ldx #<(enemy_type_tbl)
        stx z:rU
        ldx #>(enemy_type_tbl)
        stx z:rU+1
        ; b0:6232 LDB A,U
        tay
        lda (rU),y
        sta z:rB
        ; b0:6234 STB <<1,X ; +1 = type
        lda z:rB
        ldy #1
        sta (rX),y
        ; b0:6236 LDA #$80 ; looks to the left
        lda #$80
        ; b0:6238 STA <<3,X
        ldy #3
        sta (rX),y
        ; b0:623A LDA <<8,Y
        ldy #8
        lda (rY),y
        ; b0:623C ANDA #$C0 ; b7 = boss, b6 without a reader
        and #$C0
        ; b0:623E ORA <$17,X ; on top of the type index
        ldy #23
        ora (rX),y
        ; b0:6241 STA <$17,X
        ldy #23
        sta (rX),y
        ; b0:6244 LDA <<6,Y
        ldy #6
        lda (rY),y
        ; b0:6246 TFR A,B ; b7-6 of byte 6 to bits 1-0
        sta z:rB
        ; b0:6248 ROLB
        rol z:rB
        ; b0:6249 ROLB
        rol z:rB
        ; b0:624A ROLB
        rol z:rB
        ; b0:624B ANDB #$03
        tax
        lda z:rB
        and #$03
        sta z:rB
        sax
        ; b0:624D STB <$3E,X ; 0 in all records of the ROM
        tax
        lda z:rB
        ldy #62
        sta (rX),y
        sax
        ; b0:6250 LSRA
        lsr a
        ; b0:6251 LSRA
        lsr a
        ; b0:6252 LSRA
        lsr a
        ; b0:6253 ANDA #$07 ; b5-3 = number of the entrance
        and #$07
        ; b0:6255 STA <$4B,X ; +$4B: used by the states $10 and $13-$15
        ldy #75
        sta (rX),y
        ; b0:6258 LDA <<8,Y ; carried item
        ldy #8
        lda (rY),y
        ; b0:625A ANDA #$0F ; item in the hand
        and #$0F
        ; b0:625C JSR give_item ; code 0 = nothing
        jsr give_item
        ; b0:625F LDA <<5,Y ; first state
        ldy #5
        lda (rY),y
        ; b0:6261 STA <$1B,X
        ldy #27
        sta (rX),y
        tax
        ; b0:6264 BPL b0_loc_6276 ; b7: random state from a list. No record of the ROM uses it, and the table read is that of the zones: never executed
        bpl b0_loc_6276
        ; b0:6266 LSLA
        asl a
        ; b0:6267 LDU #zone_spawn_tbl
        ldx #<(zone_spawn_tbl)
        stx z:rU
        ldx #>(zone_spawn_tbl)
        stx z:rU+1
        ; b0:626A LDU A,U
        tay
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        ; b0:626C JSR random
        jsr far_s_random
        ; b0:626F ANDA ,U+ ; first byte of the list = mask
        and (rU)
        inc z:rU
        bne L156_
        inc z:rU+1
L156_:
        ; b0:6271 LDA A,U
        tay
        lda (rU),y
        ; b0:6273 STA <$1B,X
        ldy #27
        sta (rX),y
b0_loc_6276:
        ; b0:6276 LDA <$4A,X
        ldy #74
        lda (rX),y
        ; b0:6279 ORA #$10 ; b4 = unpacked
        ora #$10
        ; b0:627B STA <$4A,X
        ldy #74
        sta (rX),y
b0_loc_627E:
        ; b0:627E LDA <$45,X
        ldy #69
        lda (rX),y
        ; b0:6281 BNE b0_loc_62D8 ; camera relative: no trigger, it starts at once
        beq *+5
        jmp b0_loc_62D8
        ; b0:6283 CLR <<2,S ; side 0 = enemy is right of cam_x
        tsx
        stz a:$2101+2,x
        ; b0:6285 LDD <<4,X
        ldy #5
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b0:6287 SUBD <cam_x ; distance from the left edge of the picture
        tax
        sec
        lda z:rB
        sbc z:cam_x+1
        sta z:rB
        txa
        sbc z:cam_x
        tax
        ; b0:6289 BPL b0_loc_6296
        bpl b0_loc_6296
        ; b0:628B STD ,S ; enemy is left of the picture. Never executed: the enemies start before the camera reaches them
        tsx
        sta a:$2101+0,x
        ldy z:rB
        say
        sta a:$2101+1,x
        say
        ; b0:628D LDA #$20 ; side $20 = enemy is left of cam_x
        lda #$20
        ; b0:628F STA <<2,S
        tsx
        sta a:$2101+2,x
        ; b0:6291 LDD #$0000 ; absolute value
        stz z:rB
        lda #$00
        ; b0:6294 SUBD ,S
        tsx
        tay
        sec
        lda z:rB
        sbc a:$2101+1,x
        sta z:rB
        tya
        sbc a:$2101+0,x
b0_loc_6296:
        ; b0:6296 STD ,S
        tsx
        sta a:$2101+0,x
        ldy z:rB
        say
        sta a:$2101+1,x
        say
        ; b0:6298 LDA <<4,Y
        ldy #4
        lda (rY),y
        ; b0:629A EORA <<2,S
        tsx
        eor a:$2101+2,x
        ; b0:629C ANDA #$20 ; b5 of byte 4 = the enemy waits on the left side
        and #$20
        ; b0:629E LBNE b0_loc_633A ; wrong side: keep waiting
        beq *+5
        jmp b0_loc_633A
        ; b0:62A2 CLRA
        cla
        ; b0:62A3 LDB <<3,Y
        tax
        ldy #3
        lda (rY),y
        sta z:rB
        sax
        ; b0:62A5 LSLB  ; distance / 8; $24 = 288 pixels in all records, that is 32 pixels outside of the right edge
        asl z:rB
        ; b0:62A6 ROLA
        rol a
        ; b0:62A7 LSLB
        asl z:rB
        ; b0:62A8 ROLA
        rol a
        ; b0:62A9 LSLB
        asl z:rB
        ; b0:62AA ROLA
        rol a
        ; b0:62AB CMPD ,S ; carry is kept by the next two instructions
        tsx
        cmp a:$2101+0,x
        bne L157_
        tay
        lda z:rB
        cmp a:$2101+1,x
        say
L157_:
        ; b0:62AE LDA <<4,Y
        ldy #4
        lda (rY),y
        ; b0:62B0 ANDA #$20
        and #$20
        ; b0:62B2 BNE b0_loc_62BA ; b5 selects the side of the test
        bne b0_loc_62BA
        ; b0:62B4 LBCS b0_loc_633A ; too far away: keep waiting
        bcs *+5
        jmp b0_loc_633A
        ; b0:62B8 BRA b0_loc_62BE
        bra b0_loc_62D8
b0_loc_62BA:
        ; b0:62BA LBCC b0_loc_633A ; enemy on the left side: starts when it is further away than the distance. Not used in the ROM
        bcc *+5
        jmp b0_loc_633A
b0_loc_62BE:
        ; b0:62BE BRA b0_loc_62D8 ; skips the test in depth
        bra b0_loc_62D8
b0_loc_62D8:
        ; b0:62D8 LDA <$46,X
        ldy #70
        lda (rX),y
        ; b0:62DB BEQ b0_loc_62E2 ; delay over
        beq b0_loc_62E2
        ; b0:62DD DEC <$46,X ; never executed: no record has a delay
        ldy #70
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; b0:62E0 BRA b0_loc_633A
        jmp b0_loc_633A
b0_loc_62E2:
        ; b0:62E2 LDA stage_end_phase ; not during the stage end sequence
        lda a:stage_end_phase
        ; b0:62E5 BNE b0_loc_633A ; not during the stage end sequence
        beq *+5
        jmp b0_loc_633A
        ; b0:62E7 LDA <$47,X
        ldy #71
        lda (rX),y
        ; b0:62EA BEQ b0_loc_62F6 ; not in a group
        beq b0_loc_62F6
        ; b0:62EC DEC <$47,X ; never executed: no groups
        ldy #71
        lda (rX),y
        dec a
        sta (rX),y
        ; b0:62EF LDA #$08 ; 8 passes per position in the group
        lda #$08
        ; b0:62F1 STA <$46,X
        ldy #70
        sta (rX),y
        ; b0:62F4 BRA b0_loc_633A
        jmp b0_loc_633A
b0_loc_62F6:
        ; b0:62F6 LDA <$45,X
        ldy #69
        lda (rX),y
        ; b0:62F9 BEQ b0_loc_6317 ; fixed position: x and y are set already
        beq b0_loc_6317
        ; b0:62FB LDD <cam_x ; camera relative: x = cam_x + $100 + byte 0 (signed)
        ldx z:cam_x+1
        stx z:rB
        lda z:cam_x
        ; b0:62FD INCA  ; camera relative: x = cam_x + $100 + byte 0, or cam_x + byte 0 from the left side
        inc a
        ; b0:62FE STD ,S
        tsx
        sta a:$2101+0,x
        ldy z:rB
        say
        sta a:$2101+1,x
        say
        ; b0:6300 LDB ,Y
        lda (rY)
        sta z:rB
        ; b0:6302 LDA <<4,Y
        ldy #4
        lda (rY),y
        ; b0:6304 ANDA #$20 ; b5 of byte 4: from the left side
        and #$20
        ; b0:6306 BEQ b0_loc_630A
        beq b0_loc_630A
        ; b0:6308 DEC ,S ; x = cam_x + byte 0
        tsx
        dec a:$2101+0,x
b0_loc_630A:
        ; b0:630A SEX
        cla
        ldx z:rB
        bpl L158_
        lda #$FF
L158_:
        ; b0:630B ADDD ,S ; low byte 8 = 8 pixels outside of the right edge, -8 = outside of the left edge
        tsx
        tay
        clc
        lda z:rB
        adc a:$2101+1,x
        sta z:rB
        tya
        adc a:$2101+0,x
        ; b0:630D STD <<4,X
        ldy #4
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b0:630F LDA <<2,Y ; y
        ldy #2
        lda (rY),y
        ; b0:6311 ANDA #$0F
        and #$0F
        ; b0:6313 LDB <<1,Y
        tax
        ldy #1
        lda (rY),y
        sta z:rB
        sax
        ; b0:6315 STD <<6,X
        ldy #6
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
b0_loc_6317:
        ; b0:6317 LDA <<1,X
        ldy #1
        lda (rX),y
        ; b0:6319 JSR enemy_energy ; B = energy by type, mission and difficulty
        jsr enemy_energy
        ; b0:631C STB <$1F,X
        lda z:rB
        ldy #31
        sta (rX),y
        ; b0:631F LDA <mission
        lda z:mission
        ; b0:6321 CMPA #$01 ; the boss of mission 1 is not put into play here: he comes up with the lift (b5:5CBF)
        cmp #$01
        ; b0:6323 BNE b0_loc_632A
        bne b0_loc_632A
        ; b0:6325 LDA <$17,X
        ldy #23
        lda (rX),y
        ; b0:6328 BMI b0_loc_6330 ; b7 of +$17 = boss
        bmi b0_loc_6330
b0_loc_632A:
        ; b0:632A LDA ,X
        lda (rX)
        ; b0:632C ORA #$40 ; b6 = in play; b4 stays set, but b7 of +$4A ends this routine from now on
        ora #$40
        ; b0:632E STA ,X
        sta (rX)
b0_loc_6330:
        ; b0:6330 LDA <$4A,X
        ldy #74
        lda (rX),y
        ; b0:6333 ANDA #$EF ; b4 off
        and #$EF
        ; b0:6335 ORA #$80 ; b7 = started
        ora #$80
        ; b0:6337 STA <$4A,X
        ldy #74
        sta (rX),y
b0_loc_633A:
        ; b0:633A LEAS <<4,S
        plx
        plx
        plx
        plx
        ; b0:633C PULS X,U,PC
        plx
        stx z:rU+1
        plx
        stx z:rU
        rts

; Clear the working fields of enemy X, then runs into object_clear_bits. In: Y spawn record, used only if b4 of +0 is set. Changes A, B.
object_reset:
        ; b0:6350 CLR <$4B,X ; no entrance
        ldy #75
        cla
        sta (rX),y
        ; b0:6353 CLR <$21,X ; no item: code 0
        ldy #33
        cla
        sta (rX),y
        ; b0:6356 CLR <$41,X ; no item: pointer 0
        ldy #65
        cla
        sta (rX),y
        ; b0:6359 CLR <$42,X
        ldy #66
        cla
        sta (rX),y
        ; b0:635C LDD #$00FF ; +$29 hit number 0, +$2A/+$2B attacker $FF00 = nobody
        ldx #$FF
        stx z:rB
        lda #$00
        ; b0:635F STD <$29,X
        ldy #41
        sta (rX),y
        tax
        lda z:rB
        iny
        sta (rX),y
        sax
        ; b0:6362 STA <$2B,X
        ldy #43
        sta (rX),y
        ; b0:6365 CLRA
        cla
        ; b0:6366 STA <$24,X ; no hits in a row
        ldy #36
        sta (rX),y
        ; b0:6369 STA <$25,X
        ldy #37
        sta (rX),y
        ; b0:636C STA <$2F,X ; +$2F step of a hold
        ldy #47
        sta (rX),y
        ; b0:636F STA <$31,X ; +$31 not on a ladder
        ldy #49
        sta (rX),y
        ; b0:6372 LDA ,X
        lda (rX)
        ; b0:6374 BITA #$10 ; only an enemy with a spawn record
        bit #$10
        ; b0:6376 BEQ b0_loc_637E
        beq b0_loc_637E
        ; b0:6378 LDA <<8,Y
        ldy #8
        lda (rY),y
        ; b0:637A BITA #$20 ; b5 of byte 8: first pose $67 instead of 7
        bit #$20
        ; b0:637C BNE b0_loc_6382
        bne b0_loc_6382
b0_loc_637E:
        ; b0:637E LDA #$07 ; pose 7 = standing
        lda #$07
        ; b0:6380 BRA b0_loc_6384
        bra b0_loc_6384
b0_loc_6382:
        ; b0:6382 LDA #$67 ; pose $67: figure in an entrance
        lda #$67
b0_loc_6384:
        ; b0:6384 STA <<2,X
        ldy #2
        sta (rX),y

; Clear +$13 to +$16 of record X: attack plan, hit flags, condition, hold bits. Also used for items.
object_clear_bits:
        ; b0:6386 CLRA
        cla
        ; b0:6387 STA <$13,X
        ldy #19
        sta (rX),y
        ; b0:638A STA <$14,X
        ldy #20
        sta (rX),y
        ; b0:638D STA <$15,X
        ldy #21
        sta (rX),y
        ; b0:6390 STA <$16,X
        ldy #22
        sta (rX),y
        ; b0:6393 RTS
        rts

; Create an item in the hand of X. In: A item code 1-7, 0 = none. Without a free item record nothing happens. All registers kept.
give_item:
        ; b0:6394 PSHS U,Y,X,B,A
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ldx z:rB
        phx
        ; b0:6396 LEAS <<-1,S
        phx
        ; b0:6398 STA ,S
        tsx
        sta a:$2101+0,x
        ; b0:639A TSTA
        tax
        ; b0:639B BEQ b0_loc_6405 ; nothing to give
        bne *+5
        jmp b0_loc_6405
        ; b0:639D LDY #items
        ldx #<(items)
        stx z:rY
        ldx #>(items)
        stx z:rY+1
b0_loc_63A1:
        ; b0:63A1 LDA ,Y
        lda (rY)
        ; b0:63A3 BPL b0_loc_63B0 ; b7 clear: free record
        bpl b0_loc_63B0
        ; b0:63A5 LEAY <$21,Y
        tay
        clc
        lda z:rY
        adc #33
        sta z:rY
        bcc L159_
        inc z:rY+1
L159_:
        tya
        ; b0:63A8 CMPY #$096B ; 16 item records
        ldx z:rY+1
        cpx #$09
        bne L160_
        ldx z:rY
        cpx #$6B
L160_:
        ; b0:63AC BNE b0_loc_63A1 ; next record
        bne b0_loc_63A1
        ; b0:63AE BRA b0_loc_6405 ; all 16 in use: the enemy comes without the item. Not reached in play
        jmp b0_loc_6405
b0_loc_63B0:
        ; b0:63B0 STY <$41,X ; +$41 = item carried
        lda z:rY+1
        ldy #65
        sta (rX),y
        lda z:rY
        iny
        sta (rX),y
        ; b0:63B4 LDA ,S
        tsx
        lda a:$2101+0,x
        ; b0:63B6 STA <$21,X ; +$21 = item code
        ldy #33
        sta (rX),y
        ; b0:63B9 PSHS X
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ; b0:63BB LDA #$80
        lda #$80
        ; b0:63BD STA <$16,Y ; b7 = carried
        ldy #22
        sta (rY),y
        ; b0:63C0 LDA #$80
        lda #$80
        ; b0:63C2 STA ,Y ; active
        sta (rY)
        ; b0:63C4 STX <$1F,Y ; +$1F of the item = owner
        lda z:rX+1
        ldy #31
        sta (rY),y
        lda z:rX
        iny
        sta (rY),y
        ; b0:63C7 LDD #$FFFF
        ldx #$FF
        stx z:rB
        lda #$FF
        ; b0:63CA STD <<4,Y ; far outside until the first update places it in the hand
        ldy #4
        sta (rY),y
        lda z:rB
        iny
        sta (rY),y
        ; b0:63CC LDD #$0000
        stz z:rB
        lda #$00
        ; b0:63CF STD <<6,Y
        ldy #6
        sta (rY),y
        lda z:rB
        iny
        sta (rY),y
        ; b0:63D1 CLR <<2,Y
        ldy #2
        cla
        sta (rY),y
        ; b0:63D3 LDA <<3,X
        ldy #3
        lda (rX),y
        ; b0:63D5 ANDA #$80 ; looks the same way as the owner
        and #$80
        ; b0:63D7 STA <<3,Y
        ldy #3
        sta (rY),y
        ; b0:63D9 LDA <$21,X
        ldy #33
        lda (rX),y
        ; b0:63DC LSLA  ; item code to kind and type
        asl a
        ; b0:63DD LDX #item_code_tbl
        ldx #<(item_code_tbl)
        stx z:rX
        ldx #>(item_code_tbl)
        stx z:rX+1
        ; b0:63E0 LEAX A,X
        clx
        tay
        bpl L161_
        dex
L161_:
        clc
        adc z:rX
        sta z:rX
        txa
        adc z:rX+1
        sta z:rX+1
        ; b0:63E2 LDA ,X+
        lda (rX)
        inc z:rX
        bne L162_
        inc z:rX+1
L162_:
        ; b0:63E4 STA <$17,Y ; kind
        ldy #23
        sta (rY),y
        ; b0:63E7 LDA ,X+
        lda (rX)
        inc z:rX
        bne L163_
        inc z:rX+1
L163_:
        ; b0:63E9 STA <<1,Y ; type = sprite set
        ldy #1
        sta (rY),y
        ; b0:63EB CLR <$1B,Y ; state 0 = held
        ldy #27
        cla
        sta (rY),y
        ; b0:63EE PULS X
        plx
        stx z:rX+1
        plx
        stx z:rX
        ; b0:63F0 LDA <$17,Y
        ldy #23
        lda (rY),y
        ; b0:63F3 ANDA #$1F
        and #$1F
        ; b0:63F5 CMPA #$05 ; kinds 5 (dynamite) and 6 (knife) are thrown: b5 of +$17 of the owner = he takes out a new one (item_refill)
        cmp #$05
        ; b0:63F7 BEQ b0_loc_63FD
        beq b0_loc_63FD
        ; b0:63F9 CMPA #$06 ; knife
        cmp #$06
        ; b0:63FB BNE b0_loc_6405
        bne b0_loc_6405
b0_loc_63FD:
        ; b0:63FD LDA <$17,X
        ldy #23
        lda (rX),y
        ; b0:6400 ORA #$20 ; b5 = has more of them
        ora #$20
        ; b0:6402 STA <$17,X
        ldy #23
        sta (rX),y
b0_loc_6405:
        ; b0:6405 LEAS <<1,S
        plx
        ; b0:6407 PULS A,B,X,Y,U,PC
        plx
        stx z:rB
        plx
        stx z:rY+1
        plx
        stx z:rY
        rts

; In: A type. Out: B = energy by type and spawn_mission plus the bonus for the difficulty. A, X, Y kept.
enemy_energy:
        ; b0:6419 PSHS Y,X,A
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ; b0:641B JSR type_to_index
        jsr type_to_index
        ; b0:641E SUBA #$02 ; 0 = type 2
        sec
        sbc #$02
        ; b0:6420 BMI b0_loc_6436 ; types 0 and 1 = players
        bmi b0_loc_6436
        ; b0:6422 LDX #enemy_energy_tbl
        ldx #<(enemy_energy_tbl)
        stx z:rX
        ldx #>(enemy_energy_tbl)
        stx z:rX+1
        ; b0:6425 LSLA  ; 2 bytes per pointer
        asl a
        ; b0:6426 LDX A,X
        tay
        lda (rX),y
        sta z:rT
        iny
        lda (rX),y
        sta z:rX
        lda z:rT
        sta z:rX+1
        ; b0:6428 LDA spawn_mission ; mission of the lists in use
        lda a:spawn_mission
        ; b0:642B LDB A,X
        tay
        lda (rX),y
        sta z:rB
        ; b0:642D LDX #energy_bonus
        ldx #<(energy_bonus)
        stx z:rX
        ldx #>(energy_bonus)
        stx z:rX+1
        ; b0:6430 LDA <difficulty
        lda z:difficulty
        ; b0:6432 ADDB A,X ; 0, 4, 8 or 12 more
        tay
        lda z:rB
        clc
        adc (rX),y
        sta z:rB
        ; b0:6434 BRA b0_loc_6438
        bra b0_loc_6438
b0_loc_6436:
        ; b0:6436 LDB #$0A ; player types get 10. Never executed: no caller asks for a player
        ldx #$0A
        stx z:rB
b0_loc_6438:
        ; b0:6438 PULS A,X,Y,PC
        plx
        stx z:rX+1
        plx
        stx z:rX
        rts

; Type in A to table index: types $22 and $23 become $0B and $0C, all others stay.
type_to_index:
        ; b0:6480 CMPA #$22
        cmp #$22
        ; b0:6482 BCS b0_loc_6486 ; below $22: nothing to do
        bcc b0_loc_6486
        ; b0:6484 SUBA #$17 ; $22 becomes $0B
        sec
        sbc #$17
b0_loc_6486:
        ; b0:6486 RTS
        rts

; Mission 0 section 2: when 2 or fewer enemies are left create the boss, type 7, at the right side of the picture. Every pass until then.
boss_spawn_m0:
        ; b0:6487 LDA stage_flags
        lda a:stage_flags
        ; b0:648A BITA #$01 ; b0 of stage_flags = boss created
        bit #$01
        ; b0:648C BNE b0_loc_64DF ; he is here already
        beq *+5
        jmp b0_loc_64DF
        ; b0:648E LDD spawn_mission ; only this section
        ldx a:spawn_mission+1
        stx z:rB
        lda a:spawn_mission
        ; b0:6491 CMPD #$0002
        cmp #$00
        bne L164_
        ldx z:rB
        cpx #$02
L164_:
        ; b0:6495 BNE b0_loc_64DF
        beq *+5
        jmp b0_loc_64DF
        ; b0:6497 LDA enemy_count
        lda a:enemy_count
        ; b0:649A CMPA #$02
        cmp #$02
        ; b0:649C BHI b0_loc_64DF ; too many others left
        beq L165_
        bcc *+5
        jmp b0_loc_64DF
L165_:
        ; b0:649E LDX #enemy9 ; ninth enemy record
        ldx #<(enemy9)
        stx z:rX
        ldx #>(enemy9)
        stx z:rX+1
        ; b0:64A1 LDA #$C1
        lda #$C1
        ; b0:64A3 STA ,X ; active and in play at once, no trigger
        sta (rX)
        ; b0:64A5 JSR object_reset
        jsr object_reset
        ; b0:64A8 LDA #$85 ; type index 5, b7 of +$17 = boss
        lda #$85
        ; b0:64AA STA <$17,X
        ldy #23
        sta (rX),y
        ; b0:64AD ADDA #$02 ; type 7, the big enemy
        clc
        adc #$02
        ; b0:64AF ANDA #$7F
        and #$7F
        ; b0:64B1 STA <<1,X
        ldy #1
        sta (rX),y
        ; b0:64B3 JSR enemy_energy
        jsr enemy_energy
        ; b0:64B6 STB <$1F,X
        lda z:rB
        ldy #31
        sta (rX),y
        ; b0:64B9 LDA #$00 ; state 0
        lda #$00
        ; b0:64BB STA <$1B,X
        ldy #27
        sta (rX),y
        ; b0:64BE LDD <cam_x
        ldx z:cam_x+1
        stx z:rB
        lda z:cam_x
        ; b0:64C0 ADDD #$0108 ; 8 pixels outside of the right edge
        tax
        clc
        lda z:rB
        adc #$08
        sta z:rB
        txa
        adc #$01
        ; b0:64C3 STD <<4,X
        ldy #4
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b0:64C5 LDD #$0140 ; depth
        ldx #$40
        stx z:rB
        lda #$01
        ; b0:64C8 STD <<6,X
        ldy #6
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b0:64CA LDD #$0100 ; height of the ground
        stz z:rB
        lda #$01
        ; b0:64CD STD <<8,X
        ldy #8
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b0:64CF LDA stage_flags
        lda a:stage_flags
        ; b0:64D2 ORA #$01 ; only once per section
        ora #$01
        ; b0:64D4 STA stage_flags
        sta a:stage_flags
        ; b0:64D7 INC enemy_count
        inc a:enemy_count
        ; b0:64DA LDA #$03 ; sound 3 = music of the boss
        lda #$03
        ; b0:64DC JSR sound_play
        jsr sound_play
b0_loc_64DF:
        ; b0:64DF RTS
        rts

; In the last section of the mission put its boss into the ninth record, waiting for its trigger. In missions 1 and 3 only.
boss_spawn:
        ; b0:64E0 LDA stage_flags
        lda a:stage_flags
        ; b0:64E3 BITA #$01 ; b0 = boss exists
        bit #$01
        ; b0:64E5 BNE b0_loc_652F
        bne b0_loc_652F
        ; b0:64E7 LDX #boss_section_tbl
        ldx #<(boss_section_tbl)
        stx z:rX
        ldx #>(boss_section_tbl)
        stx z:rX+1
        ; b0:64EA LDA spawn_mission
        lda a:spawn_mission
        ; b0:64ED LDA A,X
        tay
        lda (rX),y
        ; b0:64EF CMPA spawn_section ; section of the boss
        cmp a:spawn_section
        ; b0:64F2 BNE b0_loc_652F ; not his section
        bne b0_loc_652F
        ; b0:64F4 LDX #enemy9 ; record 9 is kept for him
        ldx #<(enemy9)
        stx z:rX
        ldx #>(enemy9)
        stx z:rX+1
        ; b0:64F7 LDY #boss_script_tbl
        ldx #<(boss_script_tbl)
        stx z:rY
        ldx #>(boss_script_tbl)
        stx z:rY+1
        ; b0:64FB LDA <mission ; script by mission, section by spawn_mission: they differ during the stage end sequence, but section 0 is no boss section
        lda z:mission
        ; b0:64FD LSLA
        asl a
        ; b0:64FE LDY A,Y
        tay
        lda (rY),y
        sta z:rT
        iny
        lda (rY),y
        sta z:rY
        lda z:rT
        sta z:rY+1
        ; b0:6501 LDA ,Y
        lda (rY)
        ; b0:6503 CMPA #$FF ; missions 0 and 2 create their boss elsewhere (b0:6487, b0:55C1)
        cmp #$FF
        ; b0:6505 BEQ b0_loc_652F
        beq b0_loc_652F
        ; b0:6507 STY <$43,X ; +$43 = spawn record, unpacked by spawn_trigger
        lda z:rY+1
        ldy #67
        sta (rX),y
        lda z:rY
        iny
        sta (rX),y
        ; b0:650B LDA ,X
        lda (rX)
        ; b0:650D ORA #$91 ; active, waiting for its trigger
        ora #$91
        ; b0:650F STA ,X
        sta (rX)
        ; b0:6511 INC enemy_count
        inc a:enemy_count
        ; b0:6514 LDA <<9,Y
        ldy #9
        lda (rY),y
        ; b0:6516 STA <$48,X ; high byte of x; no reader
        ldy #72
        sta (rX),y
        ; b0:6519 LDA #$00
        lda #$00
        ; b0:651B STA <$47,X ; no group delay
        ldy #71
        sta (rX),y
        ; b0:651E STA <$46,X ; no delay
        ldy #70
        sta (rX),y
        ; b0:6521 STA <$4A,X ; record not unpacked
        ldy #74
        sta (rX),y
        ; b0:6524 STA <$45,X ; fixed position
        ldy #69
        sta (rX),y
        ; b0:6527 LDA stage_flags
        lda a:stage_flags
        ; b0:652A ORA #$01 ; only once
        ora #$01
        ; b0:652C STA stage_flags
        sta a:stage_flags
b0_loc_652F:
        ; b0:652F RTS
        rts
