; CODE3: translated from the arcade code b4:4000 - b4:45CF

; Map collision: keeps a moved object out of the solid boxes of the map and says what it stands on or touches.
; In: X = object, col_old_* and col_new_* = position before and after the move, col_facing, col_probes (12 bytes from load_hitbox,
; per pose; nearly all poses have one probe at the feet, climbing poses one at height 1 and one at 40). Out: col_out_x/y/z = corrected position; col_surface = type of the last special box touched (0 = none, list at $4251);
; col_floor, col_floor2 = support per probe; col_blocked = side that stopped the move last: 1 going +X, 4 going -X, 2 going +Y, 8 going -Y.
; Axes: X to the right, Y = depth into the picture, Z = height; ground is at Z $0100. On screen a point is at Y + Z, so the box lists
; are sorted by Y + Z, and Z is kept as Y + Z between $4028 and $4075. Called for every moving player, enemy and item, once per frame.
col_map_check:
        ; b4:4000 PSHS U,Y,X,DP,B,A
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
        ldx z:rB
        phx
        pha
        ; b4:4002 LDU #col_surface ; U = result block for the whole call, used at $44E2
        ldx #<(col_surface)
        stx z:rU
        ldx #>(col_surface)
        stx z:rU+1
        ; b4:4005 LDA #$0B ; direct page $0B: col_* below are reached with short addresses
        lda #$0B
        ; b4:4007 TFR A,DP
        ; b4:4009 CLR <col_surface ; no special surface touched yet
        stz a:col_surface
        ; b4:400B CLR <col_blocked ; not stopped by a side
        stz a:col_blocked
        ; b4:400D CLR <col_floor2 ; no support by surface types 8-C
        stz a:col_floor2
        ; b4:400F CLR <col_floor ; no support by ordinary floor
        stz a:col_floor
        ; b4:4011 CLR <col_n_ramp ; four counters that nobody reads (left from testing)
        stz a:col_n_ramp
        ; b4:4013 CLR <col_n_top
        stz a:col_n_top
        ; b4:4015 CLR <col_n_side
        stz a:col_n_side
        ; b4:4017 CLR <col_n_climb
        stz a:col_n_climb
        ; b4:4019 STX <col_object ; kept for the type tests that look at the object
        ldx z:rX
        stx a:col_object+1
        ldx z:rX+1
        stx a:col_object
        ; b4:401B LDX #col_old_x
        ; b4:401E LDD <col_old_z
        ldx a:col_old_z+1
        stx z:rB
        lda a:col_old_z
        ; b4:4020 ADDD <col_old_y ; old height Z becomes Y + Z
        tax
        clc
        lda z:rB
        adc a:col_old_y+1
        sta z:rB
        txa
        adc a:col_old_y
        ; b4:4022 STD <col_old_z
        sta a:col_old_z
        ldx z:rB
        stx a:col_old_z+1
        ; b4:4024 LDD <col_new_z
        ldx a:col_new_z+1
        stx z:rB
        lda a:col_new_z
        ; b4:4026 ADDD <col_new_y
        tax
        clc
        lda z:rB
        adc a:col_new_y+1
        sta z:rB
        txa
        adc a:col_new_y
        ; b4:4028 STD <col_new_z ; new height Z becomes Y + Z
        sta a:col_new_z
        ldx z:rB
        stx a:col_new_z+1
        ; b4:402A LDA <col_facing
        lda a:col_facing
        ; b4:402C ANDA #$FF ; sets the flags only: 00 = faces right
        and #$FF
        ; b4:402E BEQ b4_loc_4038 ; probe offsets are stored for facing right
        beq b4_loc_4038
        ; b4:4030 NEG <col_probes ; facing left: mirror the X offset of the four probes
        lda #0
        sec
        sbc a:col_probes
        sta a:col_probes
        ; b4:4032 NEG <col_probe2
        lda #0
        sec
        sbc a:col_probe2
        sta a:col_probe2
        ; b4:4034 NEG <col_probe3
        lda #0
        sec
        sbc a:col_probe3
        sta a:col_probe3
        ; b4:4036 NEG <col_probe4
        lda #0
        sec
        sbc a:col_probe4
        sta a:col_probe4
b4_loc_4038:
        ; b4:4038 JSR col_get_move_dir ; direction 0-8, selects the lookahead
        jsr col_get_move_dir
        ; b4:403B LDD <col_new_x
        ldx a:col_new_x+1
        stx z:rB
        lda a:col_new_x
        ; b4:403D ADDD col_bias_x ; the point tested is 2 right of and 6 behind the object position
        tax
        clc
        lda z:rB
        adc a:col_bias_x+1
        sta z:rB
        txa
        adc a:col_bias_x
        ; b4:4040 STD <col_out_x ; from here on col_out_* is the working position
        sta a:col_out_x
        ldx z:rB
        stx a:col_out_x+1
        ; b4:4042 LDD <col_new_y
        ldx a:col_new_y+1
        stx z:rB
        lda a:col_new_y
        ; b4:4044 ADDD col_bias_y
        tax
        clc
        lda z:rB
        adc a:col_bias_y+1
        sta z:rB
        txa
        adc a:col_bias_y
        ; b4:4047 STD <col_out_y
        sta a:col_out_y
        ldx z:rB
        stx a:col_out_y+1
        ; b4:4049 LDD <col_new_z ; Y + Z
        ldx a:col_new_z+1
        stx z:rB
        lda a:col_new_z
        ; b4:404B ADDD col_bias_y
        tax
        clc
        lda z:rB
        adc a:col_bias_y+1
        sta z:rB
        txa
        adc a:col_bias_y
        ; b4:404E ADDD col_bias_z
        tax
        clc
        lda z:rB
        adc a:col_bias_z+1
        sta z:rB
        txa
        adc a:col_bias_z
        ; b4:4051 STD <col_out_z ; bias Y and bias height: the height itself is not moved
        sta a:col_out_z
        ldx z:rB
        stx a:col_out_z+1
        ; b4:4053 JSR col_test_map ; solid boxes of the map
        jsr col_test_map
        ; b4:4056 JSR col_test_items ; lift and crates, with the position the map test left
        jsr col_test_items
        ; b4:4059 LDD <col_out_x ; take the bias out again
        ldx a:col_out_x+1
        stx z:rB
        lda a:col_out_x
        ; b4:405B SUBD col_bias_x
        tax
        sec
        lda z:rB
        sbc a:col_bias_x+1
        sta z:rB
        txa
        sbc a:col_bias_x
        ; b4:405E STD <col_out_x ; col_out_x
        sta a:col_out_x
        ldx z:rB
        stx a:col_out_x+1
        ; b4:4060 LDD <col_out_y ; same for the depth
        ldx a:col_out_y+1
        stx z:rB
        lda a:col_out_y
        ; b4:4062 SUBD col_bias_y
        tax
        sec
        lda z:rB
        sbc a:col_bias_y+1
        sta z:rB
        txa
        sbc a:col_bias_y
        ; b4:4065 STD <col_out_y
        sta a:col_out_y
        ldx z:rB
        stx a:col_out_y+1
        ; b4:4067 LDD <col_out_z ; and for Y + Z
        ldx a:col_out_z+1
        stx z:rB
        lda a:col_out_z
        ; b4:4069 SUBD col_bias_y
        tax
        sec
        lda z:rB
        sbc a:col_bias_y+1
        sta z:rB
        txa
        sbc a:col_bias_y
        ; b4:406C SUBD col_bias_z
        tax
        sec
        lda z:rB
        sbc a:col_bias_z+1
        sta z:rB
        txa
        sbc a:col_bias_z
        ; b4:406F STD <col_out_z ; col_out_z
        sta a:col_out_z
        ldx z:rB
        stx a:col_out_z+1
        ; b4:4071 LDD <col_out_z ; result Y + Z less result Y = height above the ground plane
        ldx a:col_out_z+1
        stx z:rB
        lda a:col_out_z
        ; b4:4073 SUBD <col_out_y
        tax
        sec
        lda z:rB
        sbc a:col_out_y+1
        sta z:rB
        txa
        sbc a:col_out_y
        ; b4:4075 STD <col_out_z ; col_out_z
        sta a:col_out_z
        ldx z:rB
        stx a:col_out_z+1
        ; b4:4077 PULS A,B,DP,X,Y,U,PC
        pla
        plx
        stx z:rB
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
        rol a
        eor #1
        ror a
        rts

; col_move_dir from the signs of new - old: 0 none, 1 Y up, 2 Y and X up, 3 X up ... 8 Y up and X down
col_get_move_dir:
        ; b4:407F LDY #col_dir_tbl ; each row = one sign of the move in Y, each column = one sign in X
        ldx #<(col_dir_tbl)
        stx z:rY
        ldx #>(col_dir_tbl)
        stx z:rY+1
        ; b4:4083 LDD <col_old_x
        ldx a:col_old_x+1
        stx z:rB
        lda a:col_old_x
        ; b4:4085 CMPD <col_new_x
        cmp a:col_new_x
        bne L416_
        ldx z:rB
        cpx a:col_new_x+1
        beq L415_
L416_:
        tax
        sec
        lda z:rB
        sbc a:col_new_x+1
        txa
        sbc a:col_new_x
        bvc L414_
        eor #$80
L414_:
        and #$80
        ora #1
        sax
L415_:
        ; b4:4088 BGE b4_loc_408E ; not moved to the right
        bpl b4_loc_408E
        ; b4:408A LEAY <<2,Y ; moved right: third column
        inc z:rY
        bne L417_
        inc z:rY+1
L417_:
        inc z:rY
        bne L418_
        inc z:rY+1
L418_:
        ; b4:408C BRA b4_loc_4092
        bra b4_loc_4092
b4_loc_408E:
        ; b4:408E BNE b4_loc_4092 ; moved left: first column
        bne b4_loc_4092
        ; b4:4090 LEAY <<1,Y ; X unchanged: middle column
        inc z:rY
        bne L419_
        inc z:rY+1
L419_:
b4_loc_4092:
        ; b4:4092 LDD <col_old_y ; now the depth
        ldx a:col_old_y+1
        stx z:rB
        lda a:col_old_y
        ; b4:4094 CMPD <col_new_y
        cmp a:col_new_y
        bne L422_
        ldx z:rB
        cpx a:col_new_y+1
        beq L421_
L422_:
        sta z:rT
        tax
        sec
        lda a:col_new_y+1
        sbc z:rB
        lda a:col_new_y
        sbc z:rT
        bvc L420_
        eor #$80
L420_:
        and #$80
        ora #1
        sax
L421_:
        ; b4:4097 BLE b4_loc_409D ; not moved to the front
        bpl b4_loc_409D
        ; b4:4099 LEAY <<6,Y ; moved to the front (Y smaller): third row
        tay
        clc
        lda z:rY
        adc #6
        sta z:rY
        bcc L423_
        inc z:rY+1
L423_:
        tya
        ; b4:409B BRA b4_loc_40A1
        bra b4_loc_40A1
b4_loc_409D:
        ; b4:409D BNE b4_loc_40A1 ; moved to the back: first row
        bne b4_loc_40A1
        ; b4:409F LEAY <<3,Y ; Y unchanged: middle row
        tay
        clc
        lda z:rY
        adc #3
        sta z:rY
        bcc L424_
        inc z:rY+1
L424_:
        tya
b4_loc_40A1:
        ; b4:40A1 LDA ,Y ; 1-8 clockwise from "to the back", 0 = no move
        lda (rY)
        ; b4:40A3 STA <col_move_dir
        sta a:col_move_dir
        ; b4:40A5 RTS
        rts

; Tests the four probe points against every map box listed for their 8 line strip of the map.
; Each contact corrects col_out_* at once, so later boxes and probes work with the corrected position.
col_test_map:
        ; b4:40AF LDB #$01 ; probes are numbered from 1
        ldx #$01
        stx z:rB
        ; b4:40B1 STB <col_probe_n
        ldx z:rB
        stx a:col_probe_n
b4_loc_40B3:
        ; b4:40B3 JSR col_get_probe
        jsr col_get_probe
        ; b4:40B6 TSTA  ; 0 = no such probe for this pose
        tax
        ; b4:40B7 BEQ b4_loc_40DD
        beq b4_loc_40DD
        ; b4:40B9 JSR col_find_list ; leaves the whole loop when the map has no boxes there
        jsr col_find_list
b4_loc_40BC:
        ; b4:40BC LDY [col_list_ptr] ; box record
        tax
        lda a:col_list_ptr+1
        sta z:rP
        lda a:col_list_ptr
        sta z:rP+1
        lda (rP)
        sta z:rY+1
        ldy #1
        lda (rP),y
        sta z:rY
        txa
        ; b4:40C1 JSR col_load_box ; position of the box
        jsr col_load_box
        ; b4:40C4 JSR col_inside_box
        jsr col_inside_box
        ; b4:40C7 TSTA  ; 0 = probe outside
        tax
        ; b4:40C8 BEQ b4_loc_40CD
        beq b4_loc_40CD
        ; b4:40CA JSR col_respond ; push out, support or zone
        jsr col_respond
b4_loc_40CD:
        ; b4:40CD LDX <col_list_ptr ; next box of the list
        ldx a:col_list_ptr+1
        stx z:rX
        ldx a:col_list_ptr
        stx z:rX+1
        ; b4:40CF LEAX <<2,X
        inc z:rX
        bne L425_
        inc z:rX+1
L425_:
        inc z:rX
        bne L426_
        inc z:rX+1
L426_:
        ; b4:40D1 STX <col_list_ptr
        ldx z:rX
        stx a:col_list_ptr+1
        ldx z:rX+1
        stx a:col_list_ptr
        ; b4:40D3 LDD [col_list_ptr] ; list ends with FFFF
        lda a:col_list_ptr+1
        sta z:rP
        lda a:col_list_ptr
        sta z:rP+1
        ldy #1
        lda (rP),y
        sta z:rB
        lda (rP)
        ; b4:40D7 CMPD #$FFFF
        cmp #$FF
        bne L427_
        ldx z:rB
        cpx #$FF
L427_:
        ; b4:40DB BNE b4_loc_40BC
        bne b4_loc_40BC
b4_loc_40DD:
        ; b4:40DD INC <col_probe_n
        inc a:col_probe_n
        ; b4:40DF LDB <col_probe_n ; next probe
        ldx a:col_probe_n
        stx z:rB
        ; b4:40E1 CMPB #$05 ; 4 probes done
        ldx z:rB
        cpx #$05
        ; b4:40E3 BCS b4_loc_40B3
        bcc b4_loc_40B3
        ; b4:40E5 RTS
        rts

; Position of probe col_probe_n = working position + offset + a few pixels ahead in the direction of the move.
; Out: A = FF and col_probe_x/y/h, or A = 0: this probe is not used. The step ahead (6 in X, 4 in Y) makes the object stop
; before it touches a wall; it is not part of the result.
col_get_probe:
        ; b4:40E6 LDX #col_old_x
        ldx #<(col_old_x)
        stx z:rX
        ldx #>(col_old_x)
        stx z:rX+1
        ; b4:40E9 LDA #$03 ; 3 bytes per probe
        lda #$03
        ; b4:40EB LDB <col_probe_n
        ldx a:col_probe_n
        stx z:rB
        ; b4:40ED DECB
        dec z:rB
        ; b4:40EE MUL
        jsr mul8
        ; b4:40EF ADDB #$0D ; $0B31 + $0D + 3 * (n - 1) = col_probes entry
        lda z:rB
        clc
        adc #$0D
        sta z:rB
        ; b4:40F1 ABX  ; X = offsets of the probe less 0: X offset, Y offset, height offset
        tax
        clc
        lda z:rX
        adc z:rB
        sta z:rX
        bcc L428_
        inc z:rX+1
L428_:
        txa
        ; b4:40F2 LDA ,X
        lda (rX)
        ; b4:40F4 ORA <<1,X
        ldy #1
        ora (rX),y
        ; b4:40F6 ORA <<2,X
        ldy #2
        ora (rX),y
        ; b4:40F8 BEQ b4_loc_412F ; all three offsets 0: not used
        bne *+5
        jmp b4_loc_412F
        ; b4:40FA LDB ,X ; offsets are signed bytes
        lda (rX)
        sta z:rB
        ; b4:40FC SEX
        cla
        ldx z:rB
        bpl L429_
        lda #$FF
L429_:
        ; b4:40FD ADDD <col_out_x ; col_out_x
        tax
        clc
        lda z:rB
        adc a:col_out_x+1
        sta z:rB
        txa
        adc a:col_out_x
        ; b4:40FF STD <col_probe_x
        sta a:col_probe_x
        ldx z:rB
        stx a:col_probe_x+1
        ; b4:4101 LDB <<1,X ; depth
        ldy #1
        lda (rX),y
        sta z:rB
        ; b4:4103 SEX
        cla
        ldx z:rB
        bpl L430_
        lda #$FF
L430_:
        ; b4:4104 ADDD <col_out_y
        tax
        clc
        lda z:rB
        adc a:col_out_y+1
        sta z:rB
        txa
        adc a:col_out_y
        ; b4:4106 STD <col_probe_y
        sta a:col_probe_y
        ldx z:rB
        stx a:col_probe_y+1
        ; b4:4108 LDB <<2,X ; height
        ldy #2
        lda (rX),y
        sta z:rB
        ; b4:410A SEX
        cla
        ldx z:rB
        bpl L431_
        lda #$FF
L431_:
        ; b4:410B ADDD <col_out_z ; col_out_z
        tax
        clc
        lda z:rB
        adc a:col_out_z+1
        sta z:rB
        txa
        adc a:col_out_z
        ; b4:410D SUBD <col_probe_y ; Y + Z less Y = height above the ground plane
        tax
        sec
        lda z:rB
        sbc a:col_probe_y+1
        sta z:rB
        txa
        sbc a:col_probe_y
        ; b4:410F SUBD #$0001 ; the pixel below the feet: standing on a floor that ends at $0100 gives $00FF, inside the floor box
        tax
        sec
        lda z:rB
        sbc #$01
        sta z:rB
        txa
        sbc #$00
        ; b4:4112 STD <col_probe_h
        sta a:col_probe_h
        ldx z:rB
        stx a:col_probe_h+1
        ; b4:4114 LDX #col_lookahead ; step ahead for the direction
        ldx #<(col_lookahead)
        stx z:rX
        ldx #>(col_lookahead)
        stx z:rX+1
        ; b4:4117 LDB <col_move_dir
        ldx a:col_move_dir
        stx z:rB
        ; b4:4119 LSLB  ; 4 bytes per direction
        asl z:rB
        ; b4:411A LSLB
        asl z:rB
        ; b4:411B ABX
        tax
        clc
        lda z:rX
        adc z:rB
        sta z:rX
        bcc L432_
        inc z:rX+1
L432_:
        txa
        ; b4:411C LDD <col_probe_x
        ldx a:col_probe_x+1
        stx z:rB
        lda a:col_probe_x
        ; b4:411E ADDD ,X
        tax
        clc
        lda z:rB
        ldy #1
        adc (rX),y
        sta z:rB
        txa
        dey
        adc (rX),y
        tax
        ; b4:4120 BPL b4_loc_4125 ; left of the map
        bpl b4_loc_4125
        ; b4:4122 LDD #$0000 ; not below X = 0. Never seen: the camera limits keep players and enemies right of it
        stz z:rB
        lda #$00
b4_loc_4125:
        ; b4:4125 STD <col_probe_x
        sta a:col_probe_x
        ldx z:rB
        stx a:col_probe_x+1
        ; b4:4127 LDD <col_probe_y ; the height is not changed with the depth: the probe moves over the ground
        ldx a:col_probe_y+1
        stx z:rB
        lda a:col_probe_y
        ; b4:4129 ADDD <<2,X
        tax
        clc
        lda z:rB
        ldy #3
        adc (rX),y
        sta z:rB
        txa
        dey
        adc (rX),y
        ; b4:412B STD <col_probe_y
        sta a:col_probe_y
        ldx z:rB
        stx a:col_probe_y+1
        ; b4:412D LDA #$FF ; probe is valid
        lda #$FF
b4_loc_412F:
        ; b4:412F RTS
        rts

; Finds the box list for the probe: grid = col_block_tbl[(Y + height) / 256 - 1][X / 128], list = grid[(Y + height) / 8 & 31].
; Out: col_list_ptr. The whole map test is given up when there is no grid, or when the object (not the probe) is outside the
; map: X from $2000, Y + Z below $0100 or from $0400. The limits are tested after the table read; the bad pointer is not used then.
; Objects falling below the map get there with a negative Y + height and read far outside of the table; it only changes the time needed.
col_find_list:
        ; b4:4154 LDD <col_probe_h ; height of the probe in the picture = Y + height
        ldx a:col_probe_h+1
        stx z:rB
        lda a:col_probe_h
        ; b4:4156 ADDD <col_probe_y
        tax
        clc
        lda z:rB
        adc a:col_probe_y+1
        txa
        adc a:col_probe_y
        ; b4:4158 LDB #$80 ; high byte * 128 = one row of 64 words
        ldx #$80
        stx z:rB
        ; b4:415A MUL
        jsr mul8
        ; b4:415B PSHS B,A
        ldx z:rB
        phx
        pha
        ; b4:415D LDD <col_probe_x ; X / 128 = column
        ldx a:col_probe_x+1
        stx z:rB
        lda a:col_probe_x
        ; b4:415F LSLB  ; X bit 7 into the high byte
        asl z:rB
        ; b4:4160 ROLA
        rol a
        ; b4:4161 LSLA
        asl a
        ; b4:4162 TFR A,B ; * 2: words
        sta z:rB
        ; b4:4164 CLRA
        cla
        ; b4:4165 ADDD ,S++
        tsx
        tay
        clc
        lda z:rB
        adc a:$2101+1,x
        sta z:rB
        tya
        adc a:$2101+0,x
        plx
        plx
        ; b4:4167 ADDD #col_block_tbl-$80 ; col_block_tbl less one row: there is no row for Y + height 00xx
        tax
        clc
        lda z:rB
        adc #<(col_block_tbl-$80)
        sta z:rB
        txa
        adc #>(col_block_tbl-$80)
        ; b4:416A TFR D,X
        ldx z:rB
        stx z:rX
        sta z:rX+1
        ; b4:416C LDD ,X ; 0: no boxes in this part of the map
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        tax
        ora z:rB
        sax
        ; b4:416E BNE b4_loc_4173
        bne b4_loc_4173
        ; b4:4170 JSR col_give_up ; does not come back
        jsr col_give_up
b4_loc_4173:
        ; b4:4173 LDD <col_probe_h ; (Y + height) & $FF
        ldx a:col_probe_h+1
        stx z:rB
        lda a:col_probe_h
        ; b4:4175 ADDD <col_probe_y
        tax
        clc
        lda z:rB
        adc a:col_probe_y+1
        sta z:rB
        txa
        adc a:col_probe_y
        ; b4:4177 CLRA
        cla
        ; b4:4178 LSRB  ; / 8: strip of 8 lines
        lsr z:rB
        ; b4:4179 LSRB
        lsr z:rB
        ; b4:417A LSRB
        lsr z:rB
        ; b4:417B LSLB  ; * 2: words
        asl z:rB
        ; b4:417C ADDD ,X
        tax
        clc
        lda z:rB
        ldy #1
        adc (rX),y
        sta z:rB
        txa
        dey
        adc (rX),y
        ; b4:417E TFR D,X ; X = entry of the grid, Y = list
        ldx z:rB
        stx z:rX
        sta z:rX+1
        ; b4:4180 LDY ,X
        lda (rX)
        sta z:rY+1
        ldy #1
        lda (rX),y
        sta z:rY
        ; b4:4183 STY <col_list_ptr ; col_test_map walks this pointer along the list
        ldx z:rY
        stx a:col_list_ptr+1
        ldx z:rY+1
        stx a:col_list_ptr
        ; b4:4186 LDX #col_old_x
        ; b4:4189 LDA <col_new_x
        lda a:col_new_x
        ; b4:418B CMPA #$20 ; new X from $2000: right of the last mission
        cmp #$20
        ; b4:418D BCS b4_loc_4192
        bcc b4_loc_4192
        ; b4:418F JSR col_give_up ; not reached: the last scroll area ends before that
        jsr col_give_up
b4_loc_4192:
        ; b4:4192 LDA <col_new_z ; high byte of new Y + Z
        lda a:col_new_z
        ; b4:4194 BNE b4_loc_4199 ; 0 = fallen below the map
        bne b4_loc_4199
        ; b4:4196 JSR col_give_up
        jsr col_give_up
b4_loc_4199:
        ; b4:4199 CMPA #$04 ; above the map
        cmp #$04
        ; b4:419B BCS b4_loc_41A0
        bcc b4_loc_41A0
        ; b4:419D JSR col_give_up
        jsr col_give_up
b4_loc_41A0:
        ; b4:41A0 RTS
        rts

; Drops two return addresses: leaves col_find_list and its caller, back in col_map_check
col_give_up:
        ; b4:41A1 PULS X ; return address into col_find_list
        plx
        plx
        plx
        plx
        rts

; Pushes the object out through the nearest of the four upright sides. On a tie the order is left, front, right, back.
; In: col_dist_* (FF = side that does not count). A box where no side counts never comes here: its type is a zone.
col_push_nearest:
        ; b4:4343 LDX #col_push_x_down
        ldx #<(col_push_x_down)
        stx z:rX
        ldx #>(col_push_x_down)
        stx z:rX+1
        ; b4:4346 LDA <col_dist_x0 ; distance to the left side
        lda a:col_dist_x0
        ; b4:4348 CMPA <col_dist_y0
        cmp a:col_dist_y0
        ; b4:434A BLS b4_loc_4351
        bcc b4_loc_4351
        beq b4_loc_4351
        ; b4:434C LDX #col_push_y_down ; the front is nearer
        ldx #<(col_push_y_down)
        stx z:rX
        ldx #>(col_push_y_down)
        stx z:rX+1
        ; b4:434F LDA <col_dist_y0
        lda a:col_dist_y0
b4_loc_4351:
        ; b4:4351 CMPA <col_dist_x1 ; compare the best so far with the right side
        cmp a:col_dist_x1
        ; b4:4353 BLS b4_loc_435A
        bcc b4_loc_435A
        beq b4_loc_435A
        ; b4:4355 LDX #col_push_x_up ; the right side is nearer
        ldx #<(col_push_x_up)
        stx z:rX
        ldx #>(col_push_x_up)
        stx z:rX+1
        ; b4:4358 LDA <col_dist_x1
        lda a:col_dist_x1
b4_loc_435A:
        ; b4:435A CMPA <col_dist_y1 ; and with the back
        cmp a:col_dist_y1
        ; b4:435C BLS b4_loc_4361
        bcc b4_loc_4361
        beq b4_loc_4361
        ; b4:435E LDX #col_push_y_up ; the back is nearer
        ldx #<(col_push_y_up)
        stx z:rX
        ldx #>(col_push_y_up)
        stx z:rX+1
b4_loc_4361:
        ; b4:4361 JMP ,X ; the push routine returns to col_respond
        jmp (rX+$2000)

; Out through the front (low Y): the object came from the front and wanted to go back.
; Types 1-3: this is the climbable front. The object is lined up and reported at a ladder, not as blocked.
col_push_y_down:
        ; b4:4363 CLRA
        cla
        ; b4:4364 LDB <col_dist_y0 ; distance to the front
        ldx a:col_dist_y0
        stx z:rB
        ; b4:4366 CMPB #$FF ; FF = this side does not count
        ldx z:rB
        cpx #$FF
        ; b4:4368 BNE b4_loc_436D
        bne b4_loc_436D
        ; b4:436A JSR col_error_hang ; not reached: the nearest side was chosen, FF cannot win
        jsr col_error_hang
b4_loc_436D:
        ; b4:436D PSHS B,A ; 0,S = way back
        ldx z:rB
        phx
        pha
        ; b4:436F CMPY #col_box_5773 ; the ladder beside the striped wall of mission 2 (X $0618)
        ldx z:rY+1
        cpx #>(col_box_5773)
        bne L456_
        ldx z:rY
        cpx #<(col_box_5773)
L456_:
        ; b4:4373 BNE b4_loc_437F
        bne b4_loc_437F
        ; b4:4375 LDX <col_object ; is not felt by objects that fly or fall
        ldx a:col_object+1
        stx z:rX
        ldx a:col_object
        stx z:rX+1
        ; b4:4377 LDA ,X
        lda (rX)
        ; b4:4379 ANDA #$0F
        and #$0F
        ; b4:437B CMPA #$02
        cmp #$02
        ; b4:437D BEQ b4_loc_43BB ; no push
        bne *+5
        jmp b4_loc_43BB
b4_loc_437F:
        ; b4:437F LDA <<9,Y
        ldy #9
        lda (rY),y
        ; b4:4381 ANDA #$0F ; surface type
        and #$0F
        ; b4:4383 BEQ b4_loc_439D ; 0: plain wall
        beq b4_loc_439D
        ; b4:4385 CMPA #$04 ; 8 and up: a wall as well
        cmp #$04
        ; b4:4387 BCC b4_loc_439D
        bcs b4_loc_439D
        ; b4:4389 INC <col_n_climb ; types 1-3 climbable
        inc a:col_n_climb
        ; b4:438B JSR col_report ; col_surface = type, front bit in col_floor
        jsr col_report
        ; b4:438E JSR col_snap_ladder ; line up with the ladder
        jsr col_snap_ladder
        ; b4:4391 CMPY #col_box_5773 ; this box reports $0F in place of 1: marks it for the player code ($8DC2)
        ldx z:rY+1
        cpx #>(col_box_5773)
        bne L457_
        ldx z:rY
        cpx #<(col_box_5773)
L457_:
        ; b4:4395 BNE b4_loc_43A9
        bne b4_loc_43A9
        ; b4:4397 LDA #$0F
        lda #$0F
        ; b4:4399 STA <col_surface
        sta a:col_surface
        ; b4:439B BRA b4_loc_43A9 ; col_surface was 1
        bra b4_loc_43A9
b4_loc_439D:
        ; b4:439D INC <col_n_side ; wall: blocked going to the back
        inc a:col_n_side
        ; b4:439F LDA #$02 ; bit for +Y; an earlier contact is overwritten
        lda #$02
        ; b4:43A1 STA <col_blocked
        sta a:col_blocked
        ; b4:43A3 LDA <<1,S ; one more pixel, clear of the box
        tsx
        lda a:$2101+1,x
        ; b4:43A5 ADDA #$01
        clc
        adc #$01
        ; b4:43A7 STA <<1,S
        tsx
        sta a:$2101+1,x
b4_loc_43A9:
        ; b4:43A9 LDD <col_out_y ; working position to the front by that much
        ldx a:col_out_y+1
        stx z:rB
        lda a:col_out_y
        ; b4:43AB SUBD ,S
        tsx
        tay
        sec
        lda z:rB
        sbc a:$2101+1,x
        sta z:rB
        tya
        sbc a:$2101+0,x
        ; b4:43AD STD <col_out_y
        sta a:col_out_y
        ldx z:rB
        stx a:col_out_y+1
        ; b4:43AF LDD <col_probe_y
        ldx a:col_probe_y+1
        stx z:rB
        lda a:col_probe_y
        ; b4:43B1 SUBD ,S
        tsx
        tay
        sec
        lda z:rB
        sbc a:$2101+1,x
        sta z:rB
        tya
        sbc a:$2101+0,x
        ; b4:43B3 STD <col_probe_y
        sta a:col_probe_y
        ldx z:rB
        stx a:col_probe_y+1
        ; b4:43B5 LDD <col_out_z ; Y + Z changes with Y: the height stays
        ldx a:col_out_z+1
        stx z:rB
        lda a:col_out_z
        ; b4:43B7 SUBD ,S
        tsx
        tay
        sec
        lda z:rB
        sbc a:$2101+1,x
        sta z:rB
        tya
        sbc a:$2101+0,x
        ; b4:43B9 STD <col_out_z ; col_out_z
        sta a:col_out_z
        ldx z:rB
        stx a:col_out_z+1
b4_loc_43BB:
        ; b4:43BB LEAS <<2,S
        plx
        plx
        ; b4:43BD RTS
        rts

; Out through the left side (low X): object moved to the right into the box
col_push_x_down:
        ; b4:4406 CLRA
        cla
        ; b4:4407 LDB <col_dist_x0 ; distance to the left side
        ldx a:col_dist_x0
        stx z:rB
        ; b4:4409 CMPB #$FF
        ldx z:rB
        cpx #$FF
        ; b4:440B BNE b4_loc_4410
        bne b4_loc_4410
        ; b4:440D JSR col_error_hang ; not reached, FF is never the nearest
        jsr col_error_hang
b4_loc_4410:
        ; b4:4410 ADDB #$01 ; one pixel clear of the box
        tax
        lda z:rB
        clc
        adc #$01
        sta z:rB
        sax
        ; b4:4412 PSHS B,A
        ldx z:rB
        phx
        pha
        ; b4:4414 LDD <col_out_x ; working X to the left
        ldx a:col_out_x+1
        stx z:rB
        lda a:col_out_x
        ; b4:4416 SUBD ,S
        tsx
        tay
        sec
        lda z:rB
        sbc a:$2101+1,x
        sta z:rB
        tya
        sbc a:$2101+0,x
        ; b4:4418 STD <col_out_x ; col_out_x
        sta a:col_out_x
        ldx z:rB
        stx a:col_out_x+1
        ; b4:441A LDD <col_probe_x ; probe as well, for the boxes that follow
        ldx a:col_probe_x+1
        stx z:rB
        lda a:col_probe_x
        ; b4:441C SUBD ,S++
        tsx
        tay
        sec
        lda z:rB
        sbc a:$2101+1,x
        sta z:rB
        tya
        sbc a:$2101+0,x
        plx
        plx
        ; b4:441E STD <col_probe_x
        sta a:col_probe_x
        ldx z:rB
        stx a:col_probe_x+1
        ; b4:4420 LDA #$01 ; blocked going +X
        lda #$01
        ; b4:4422 STA <col_blocked
        sta a:col_blocked
        ; b4:4424 INC <col_n_side
        inc a:col_n_side
        ; b4:4426 RTS
        rts

; Out through the back (high Y): object moved to the front into the box; the front edge of all floors is made of such boxes
col_push_y_up:
        ; b4:442F LDB <col_dist_y1
        ldx a:col_dist_y1
        stx z:rB
        ; b4:4431 CMPB #$FF
        ldx z:rB
        cpx #$FF
        ; b4:4433 BNE b4_loc_4438
        bne b4_loc_4438
        ; b4:4435 JSR col_error_hang ; not reached, FF is never the nearest
        jsr col_error_hang
b4_loc_4438:
        ; b4:4438 CMPY #col_box_57CB ; box in front of the ladder beside the striped wall, mission 2
        ldx z:rY+1
        cpx #>(col_box_57CB)
        bne L462_
        ldx z:rY
        cpx #<(col_box_57CB)
L462_:
        ; b4:443C BNE b4_loc_4448
        bne b4_loc_4448
        ; b4:443E LDX <col_object ; players and enemies in a jump pass (seen in play: jump kick from the ladder)
        ldx a:col_object+1
        stx z:rX
        ldx a:col_object
        stx z:rX+1
        ; b4:4440 LDA ,X
        lda (rX)
        ; b4:4442 ANDA #$0F
        and #$0F
        ; b4:4444 CMPA #$02
        cmp #$02
        ; b4:4446 BEQ b4_loc_4467 ; no push
        beq b4_loc_4467
b4_loc_4448:
        ; b4:4448 CLRA
        cla
        ; b4:4449 ADDB #$01 ; one pixel clear of the box
        tax
        lda z:rB
        clc
        adc #$01
        sta z:rB
        sax
        ; b4:444B PSHS B,A
        ldx z:rB
        phx
        pha
        ; b4:444D INC <col_n_side
        inc a:col_n_side
        ; b4:444F LDD <col_out_y ; to the back
        ldx a:col_out_y+1
        stx z:rB
        lda a:col_out_y
        ; b4:4451 ADDD ,S
        tsx
        tay
        clc
        lda z:rB
        adc a:$2101+1,x
        sta z:rB
        tya
        adc a:$2101+0,x
        ; b4:4453 STD <col_out_y
        sta a:col_out_y
        ldx z:rB
        stx a:col_out_y+1
        ; b4:4455 LDD <col_probe_y
        ldx a:col_probe_y+1
        stx z:rB
        lda a:col_probe_y
        ; b4:4457 ADDD ,S
        tsx
        tay
        clc
        lda z:rB
        adc a:$2101+1,x
        sta z:rB
        tya
        adc a:$2101+0,x
        ; b4:4459 STD <col_probe_y
        sta a:col_probe_y
        ldx z:rB
        stx a:col_probe_y+1
        ; b4:445B LDD <col_out_z ; Y + Z with it: the height stays
        ldx a:col_out_z+1
        stx z:rB
        lda a:col_out_z
        ; b4:445D ADDD ,S
        tsx
        tay
        clc
        lda z:rB
        adc a:$2101+1,x
        sta z:rB
        tya
        adc a:$2101+0,x
        ; b4:445F STD <col_out_z ; col_out_z
        sta a:col_out_z
        ldx z:rB
        stx a:col_out_z+1
        ; b4:4461 LEAS <<2,S
        plx
        plx
        ; b4:4463 LDA #$08 ; blocked going -Y
        lda #$08
        ; b4:4465 STA <col_blocked
        sta a:col_blocked
b4_loc_4467:
        ; b4:4467 RTS
        rts

; Out through the right side (high X): object moved to the left into the box
col_push_x_up:
        ; b4:4470 CLRA
        cla
        ; b4:4471 LDB <col_dist_x1
        ldx a:col_dist_x1
        stx z:rB
        ; b4:4473 CMPB #$FF
        ldx z:rB
        cpx #$FF
        ; b4:4475 BNE b4_loc_447A
        bne b4_loc_447A
        ; b4:4477 JSR col_error_hang ; not reached, FF is never the nearest
        jsr col_error_hang
b4_loc_447A:
        ; b4:447A ADDB #$01 ; one pixel clear of the box
        tax
        lda z:rB
        clc
        adc #$01
        sta z:rB
        sax
        ; b4:447C PSHS B,A
        ldx z:rB
        phx
        pha
        ; b4:447E LDD <col_out_x ; working X to the right
        ldx a:col_out_x+1
        stx z:rB
        lda a:col_out_x
        ; b4:4480 ADDD ,S
        tsx
        tay
        clc
        lda z:rB
        adc a:$2101+1,x
        sta z:rB
        tya
        adc a:$2101+0,x
        ; b4:4482 STD <col_out_x ; col_out_x
        sta a:col_out_x
        ldx z:rB
        stx a:col_out_x+1
        ; b4:4484 LDD <col_probe_x ; probe as well
        ldx a:col_probe_x+1
        stx z:rB
        lda a:col_probe_x
        ; b4:4486 ADDD ,S++
        tsx
        tay
        clc
        lda z:rB
        adc a:$2101+1,x
        sta z:rB
        tya
        adc a:$2101+0,x
        plx
        plx
        ; b4:4488 STD <col_probe_x
        sta a:col_probe_x
        ldx z:rB
        stx a:col_probe_x+1
        ; b4:448A LDA #$04 ; blocked going -X
        lda #$04
        ; b4:448C STA <col_blocked
        sta a:col_blocked
        ; b4:448E INC <col_n_side
        inc a:col_n_side
        ; b4:4490 RTS
        rts

; Tests the object against the items that act as obstacles: the lift of mission 2 (kind 1) and boxes (kind 4).
; In: col_object, working position. The item record takes the place of the box list pointer.
col_test_items:
        ; b4:4507 LDX #items ; 16 item records
        ldx #<(items)
        stx z:rX
        ldx #>(items)
        stx z:rX+1
        ; b4:450A STX <col_list_ptr
        ldx z:rX
        stx a:col_list_ptr+1
        ldx z:rX+1
        stx a:col_list_ptr
        ; b4:450C LDB #$10
        ldx #$10
        stx z:rB
b4_loc_450E:
        ; b4:450E PSHS B
        ldx z:rB
        phx
        ; b4:4510 TST ,X ; b7 = item in use
        lda (rX)
        ; b4:4512 BPL b4_loc_452E
        bpl b4_loc_452E
        ; b4:4514 LDA <$17,X ; item kind
        ldy #23
        lda (rX),y
        ; b4:4517 LDX #col_item_tbl
        ldx #<(col_item_tbl)
        stx z:rX
        ldx #>(col_item_tbl)
        stx z:rX+1
        ; b4:451A LDB #$FF
        ldx #$FF
        stx z:rB
b4_loc_451C:
        ; b4:451C CMPA ,X ; compare the kind of the item with the table
        cmp (rX)
        ; b4:451E BEQ b4_loc_4528
        beq b4_loc_4528
        ; b4:4520 LEAX <<5,X
        tay
        clc
        lda z:rX
        adc #5
        sta z:rX
        bcc L464_
        inc z:rX+1
L464_:
        tya
        ; b4:4522 CMPB ,X ; end of the table: no obstacle
        tax
        lda z:rB
        cmp (rX)
        sax
        ; b4:4524 BNE b4_loc_451C
        bne b4_loc_451C
        ; b4:4526 BRA b4_loc_452E
        bra b4_loc_452E
b4_loc_4528:
        ; b4:4528 LDY <<3,X ; box of the kind
        ldy #3
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; b4:452B JSR [<1,X] ; test routine of the kind
        lda (rX)
        cmp #1
        bne Qx4452B
        jsr col_test_item
        bra Qy4452B
Qx4452B:
        jsr col_test_item4
Qy4452B:
b4_loc_452E:
        ; b4:452E LDX <col_list_ptr
        ldx a:col_list_ptr+1
        stx z:rX
        ldx a:col_list_ptr
        stx z:rX+1
        ; b4:4530 LEAX <$21,X ; next item record, $21 bytes
        tay
        clc
        lda z:rX
        adc #33
        sta z:rX
        bcc L465_
        inc z:rX+1
L465_:
        tya
        ; b4:4533 STX <col_list_ptr
        ldx z:rX
        stx a:col_list_ptr+1
        ldx z:rX+1
        stx a:col_list_ptr
        ; b4:4535 PULS B
        plx
        stx z:rB
        ; b4:4537 DECB
        dec z:rB
        ; b4:4538 BNE b4_loc_450E
        bne b4_loc_450E
        ; b4:453A RTS
        rts

; Position of box Y (list record) into col_box_*, and the X of the probe in the same terms.
; The left and right sides of a box can lean like the edges in the picture: with X - Y (or X + Y) in place of X
; a leaning side becomes a constant, and the test stays a simple comparison. In: Y = box. Out: col_box_x/y/h, col_probe_edge.
col_load_box:
        ; b4:41A7 LDD <<2,Y ; front side
        ldy #3
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        ; b4:41A9 STD <col_box_y
        sta a:col_box_y
        ldx z:rB
        stx a:col_box_y+1
        ; b4:41AB LDD <<4,Y ; the record holds Y + height, as seen in the picture
        ldy #5
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        ; b4:41AD SUBD <col_box_y
        tax
        sec
        lda z:rB
        sbc a:col_box_y+1
        sta z:rB
        txa
        sbc a:col_box_y
        ; b4:41AF STD <col_box_h ; height of the bottom above the ground plane
        sta a:col_box_h
        ldx z:rB
        stx a:col_box_h+1
        ; b4:41B1 LDA <<9,Y ; form in b7-b6
        ldy #9
        lda (rY),y
        ; b4:41B3 ANDA #$C0
        and #$C0
        ; b4:41B5 CMPA #$40
        cmp #$40
        ; b4:41B7 BCC b4_loc_41C7 ; form 1, 2 or 3
        bcs b4_loc_41C7
        ; b4:41B9 LDD ,Y ; form 0: sides run to the right with the depth, X - Y is constant along them
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        ; b4:41BB SUBD <col_box_y
        tax
        sec
        lda z:rB
        sbc a:col_box_y+1
        sta z:rB
        txa
        sbc a:col_box_y
        ; b4:41BD STD <col_box_x
        sta a:col_box_x
        ldx z:rB
        stx a:col_box_x+1
        ; b4:41BF LDD <col_probe_x ; the probe in the same measure
        ldx a:col_probe_x+1
        stx z:rB
        lda a:col_probe_x
        ; b4:41C1 SUBD <col_probe_y
        tax
        sec
        lda z:rB
        sbc a:col_probe_y+1
        sta z:rB
        txa
        sbc a:col_probe_y
        ; b4:41C3 STD <col_probe_edge
        sta a:col_probe_edge
        ldx z:rB
        stx a:col_probe_edge+1
        ; b4:41C5 BRA b4_loc_41DF
        bra b4_loc_41DF
b4_loc_41C7:
        ; b4:41C7 BNE b4_loc_41D7 ; forms 2 and 3: upright
        bne b4_loc_41D7
        ; b4:41C9 LDD ,Y ; form 1: sides run to the left with the depth, X + Y is constant
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        ; b4:41CB ADDD <col_box_y
        tax
        clc
        lda z:rB
        adc a:col_box_y+1
        sta z:rB
        txa
        adc a:col_box_y
        ; b4:41CD STD <col_box_x
        sta a:col_box_x
        ldx z:rB
        stx a:col_box_x+1
        ; b4:41CF LDD <col_probe_x
        ldx a:col_probe_x+1
        stx z:rB
        lda a:col_probe_x
        ; b4:41D1 ADDD <col_probe_y
        tax
        clc
        lda z:rB
        adc a:col_probe_y+1
        sta z:rB
        txa
        adc a:col_probe_y
        ; b4:41D3 STD <col_probe_edge
        sta a:col_probe_edge
        ldx z:rB
        stx a:col_probe_edge+1
        ; b4:41D5 BRA b4_loc_41DF
        bra b4_loc_41DF
b4_loc_41D7:
        ; b4:41D7 LDD ,Y ; upright: plain X
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        ; b4:41D9 STD <col_box_x
        sta a:col_box_x
        ldx z:rB
        stx a:col_box_x+1
        ; b4:41DB LDD <col_probe_x
        ldx a:col_probe_x+1
        stx z:rB
        lda a:col_probe_x
        ; b4:41DD STD <col_probe_edge
        sta a:col_probe_edge
        ldx z:rB
        stx a:col_probe_edge+1
b4_loc_41DF:
        ; b4:41DF RTS
        rts

; Tests whether the probe is inside the box and how far it is from each of the six sides.
; In: Y = box, col_box_*, col_probe_*. Out: A = FF inside, 0 outside; col_dist_* (0 = on that side, valid only when inside).
col_inside_box:
        ; b4:41E0 CLRA
        cla
        ; b4:41E1 LDB <<8,Y ; height, 0 = 256
        tax
        ldy #8
        lda (rY),y
        sta z:rB
        sax
        ; b4:41E3 BNE b4_loc_41E6
        bne b4_loc_41E6
        ; b4:41E5 INCA  ; no box in the ROM has height 0
        inc a
b4_loc_41E6:
        ; b4:41E6 PSHS B,A ; 4,S = size in height
        ldx z:rB
        phx
        pha
        ; b4:41E8 CLRA
        cla
        ; b4:41E9 LDB <<7,Y ; size in depth, 0 = 256
        tax
        ldy #7
        lda (rY),y
        sta z:rB
        sax
        ; b4:41EB BNE b4_loc_41EE
        bne b4_loc_41EE
        ; b4:41ED INCA  ; no box in the ROM has depth 0
        inc a
b4_loc_41EE:
        ; b4:41EE PSHS B,A ; 2,S = size in depth
        ldx z:rB
        phx
        pha
        ; b4:41F0 CLRA
        cla
        ; b4:41F1 LDB <<6,Y ; size in X, 0 = 256: used by the long floors
        tax
        ldy #6
        lda (rY),y
        sta z:rB
        sax
        ; b4:41F3 BNE b4_loc_41F6
        bne b4_loc_41F6
        ; b4:41F5 INCA
        inc a
b4_loc_41F6:
        ; b4:41F6 PSHS B,A ; 0,S = size in X
        ldx z:rB
        phx
        pha
        ; b4:41F8 LDD <col_box_x
        ldx a:col_box_x+1
        stx z:rB
        lda a:col_box_x
        ; b4:41FA CMPD <col_probe_edge ; box starts right of the probe
        sta z:rT
        tax
        sec
        lda a:col_probe_edge+1
        sbc z:rB
        lda a:col_probe_edge
        sbc z:rT
        bvc L433_
        eor #$80
L433_:
        and #$80
        sax
        ; b4:41FD BGT b4_loc_424D
        bpl *+5
        jmp b4_loc_424D
        ; b4:41FF ADDD ,S
        tsx
        tay
        clc
        lda z:rB
        adc a:$2101+1,x
        sta z:rB
        tya
        adc a:$2101+0,x
        ; b4:4201 CMPD <col_probe_edge ; box ends left of it
        sta z:rT
        tax
        sec
        lda a:col_probe_edge+1
        sbc z:rB
        lda a:col_probe_edge
        sbc z:rT
        bvc L436_
        eor #$80
L436_:
        and #$80
        sax
        ; b4:4204 BLE b4_loc_424D
        bmi *+5
        jmp b4_loc_424D
        ; b4:4206 LDD <col_box_y
        ldx a:col_box_y+1
        stx z:rB
        lda a:col_box_y
        ; b4:4208 CMPD <col_probe_y ; same for the depth
        sta z:rT
        tax
        sec
        lda a:col_probe_y+1
        sbc z:rB
        lda a:col_probe_y
        sbc z:rT
        bvc L439_
        eor #$80
L439_:
        and #$80
        sax
        ; b4:420B BGT b4_loc_424D
        bpl *+5
        jmp b4_loc_424D
        ; b4:420D ADDD <<2,S
        tsx
        tay
        clc
        lda z:rB
        adc a:$2101+3,x
        sta z:rB
        tya
        adc a:$2101+2,x
        ; b4:420F CMPD <col_probe_y
        sta z:rT
        tax
        sec
        lda a:col_probe_y+1
        sbc z:rB
        lda a:col_probe_y
        sbc z:rT
        bvc L442_
        eor #$80
L442_:
        and #$80
        sax
        ; b4:4212 BLE b4_loc_424D
        bmi *+5
        jmp b4_loc_424D
        ; b4:4214 LDD <col_box_h
        ldx a:col_box_h+1
        stx z:rB
        lda a:col_box_h
        ; b4:4216 CMPD <col_probe_h ; same for the height
        sta z:rT
        tax
        sec
        lda a:col_probe_h+1
        sbc z:rB
        lda a:col_probe_h
        sbc z:rT
        bvc L445_
        eor #$80
L445_:
        and #$80
        sax
        ; b4:4219 BGT b4_loc_424D
        bpl *+5
        jmp b4_loc_424D
        ; b4:421B ADDD <<4,S
        tsx
        tay
        clc
        lda z:rB
        adc a:$2101+5,x
        sta z:rB
        tya
        adc a:$2101+4,x
        ; b4:421D CMPD <col_probe_h
        sta z:rT
        tax
        sec
        lda a:col_probe_h+1
        sbc z:rB
        lda a:col_probe_h
        sbc z:rT
        bvc L448_
        eor #$80
L448_:
        and #$80
        sax
        ; b4:4220 BLE b4_loc_424D
        bmi *+5
        jmp b4_loc_424D
        ; b4:4222 LDB <col_probe_edge_lo ; inside, so the low bytes are enough for the distances
        ldx a:col_probe_edge_lo
        stx z:rB
        ; b4:4224 SUBB <col_box_x_lo ; col_box_x, low byte
        lda z:rB
        sec
        sbc a:col_box_x_lo
        sta z:rB
        ; b4:4226 STB <col_dist_x0
        ldx z:rB
        stx a:col_dist_x0
        ; b4:4228 LDB <<6,Y ; last column of the box, 0 - 1 = 255 for size 256
        ldy #6
        lda (rY),y
        sta z:rB
        ; b4:422A DECB
        dec z:rB
        ; b4:422B SUBB <col_dist_x0
        lda z:rB
        sec
        sbc a:col_dist_x0
        sta z:rB
        ; b4:422D STB <col_dist_x1
        ldx z:rB
        stx a:col_dist_x1
        ; b4:422F LDB <col_probe_y_lo ; depth: distance to the front and to the back side
        ldx a:col_probe_y_lo
        stx z:rB
        ; b4:4231 SUBB <col_box_y_lo ; col_box_y, low byte
        lda z:rB
        sec
        sbc a:col_box_y_lo
        sta z:rB
        ; b4:4233 STB <col_dist_y0
        ldx z:rB
        stx a:col_dist_y0
        ; b4:4235 LDB <<7,Y ; last line in depth
        ldy #7
        lda (rY),y
        sta z:rB
        ; b4:4237 DECB
        dec z:rB
        ; b4:4238 SUBB <col_dist_y0
        lda z:rB
        sec
        sbc a:col_dist_y0
        sta z:rB
        ; b4:423A STB <col_dist_y1
        ldx z:rB
        stx a:col_dist_y1
        ; b4:423C LDB <col_probe_h_lo ; height: distance to the bottom and to the top
        ldx a:col_probe_h_lo
        stx z:rB
        ; b4:423E SUBB <col_box_h_lo ; col_box_h, low byte
        lda z:rB
        sec
        sbc a:col_box_h_lo
        sta z:rB
        ; b4:4240 STB <col_dist_bottom
        ldx z:rB
        stx a:col_dist_bottom
        ; b4:4242 LDB <<8,Y ; 0 = the feet are exactly on the top
        ldy #8
        lda (rY),y
        sta z:rB
        ; b4:4244 DECB
        dec z:rB
        ; b4:4245 SUBB <col_dist_bottom
        lda z:rB
        sec
        sbc a:col_dist_bottom
        sta z:rB
        ; b4:4247 STB <col_dist_top
        ldx z:rB
        stx a:col_dist_top
        ; b4:4249 LDA #$FF
        lda #$FF
        ; b4:424B BRA b4_loc_424E
        bra b4_loc_424E
b4_loc_424D:
        ; b4:424D CLRA  ; outside
        cla
b4_loc_424E:
        ; b4:424E LEAS <<6,S ; three size words
        tay
        tsx
        txa
        clc
        adc #6
        tax
        txs
        tya
        ; b4:4250 RTS
        rts

; Reaction to a contact. In: Y = box, col_dist_*, col_object. Box byte +A = sides that count: b0 top, b1 low X, b2 front (low Y),
; b3 high X, b4 back (high Y), b5 bottom. Box byte +9 low nibble = surface type; what it is on the screen:
; 0 = floor, wall, kerb: solid. 1 = ladder: climbed up and down only (missions 1, 2). 2 = wire fence: also sideways (mission 2).
; 3 = rock face behind the bridge (mission 3), climbed like the fence. 4 = hole to fall into: end of the conveyor belt (mission 2),
; the two holes in the forest path (mission 3). 5 = water under the broken bridge (mission 3). 6 = pit in front of the walk of
; mission 4. 7 = trap door at the left wall of the throne room (mission 4), no floor effect on persons, items fall in (b4:426E). 8 = top of the lift (item) and the wall behind the belt's
; end. 9 = conveyor belt. A = steps of the stacked boxes in the factory (mission 2), objects that land on it bounce. B = top of a crate (item kind 4).
; C, E = not used by any box. D = front of the statue walk (mission 4), lets enemies pass. F = upper edge of a ladder or rock face.
; Types 1-3 are climbable at the front side and ordinary floor on top; 4-7 are zones that only set col_surface.
col_respond:
        ; b4:4251 LDB #$06 ; six sides, in the order of the bits and of col_dist_top ... col_dist_bottom
        ldx #$06
        stx z:rB
        ; b4:4253 LDA <<$0A,Y
        ldy #10
        lda (rY),y
        ; b4:4255 LDX #col_dist_top
        ldx #<(col_dist_top)
        stx z:rX
        ldx #>(col_dist_top)
        stx z:rX+1
b4_loc_4258:
        ; b4:4258 LSRA  ; b0 set: contact through this side counts
        lsr a
        ; b4:4259 BCS b4_loc_425F
        bcs b4_loc_425F
        ; b4:425B CLR ,X ; side does not count: distance FF, so that it is never the nearest
        tax
        cla
        sta (rX)
        sax
        ; b4:425D DEC ,X
        tax
        lda (rX)
        dec a
        sta (rX)
        sax
b4_loc_425F:
        ; b4:425F LEAX <<1,X
        inc z:rX
        bne L451_
        inc z:rX+1
L451_:
        ; b4:4261 DECB
        dec z:rB
        ; b4:4262 BNE b4_loc_4258
        bne b4_loc_4258
        ; b4:4264 JSR col_is_zone ; types 4-7
        jsr col_is_zone
        ; b4:4267 TSTB
        ldx z:rB
        ; b4:4268 BEQ b4_loc_4282 ; 0 = something solid
        beq b4_loc_4282
        ; b4:426A CMPA #$07 ; only the trap door needs the test below
        cmp #$07
        ; b4:426C BNE b4_loc_427D
        bne b4_loc_427D
        ; b4:426E LDB trap_door_flags ; switch of type 7. Closed when b7, b6, b0 are all 0 or all 1. Only b3:7261 was meant to open it, but $0AF8 is also lift_enemies + 3 (b0:5D3D)
        ldx a:trap_door_flags
        stx z:rB
        ; b4:4271 ANDB #$C1
        tax
        lda z:rB
        and #$C1
        sta z:rB
        sax
        ; b4:4273 LBEQ b4_loc_4316 ; all 0, as after the start of a game: closed, no contact
        bne *+5
        jmp b4_loc_4316
        ; b4:4277 CMPB #$C1 ; all 1: closed too. In play $B3 (enemy record $04B3, stored by b0:5D3D in mission 2) gives $81 here = open
        ldx z:rB
        cpx #$C1
        ; b4:4279 LBEQ b4_loc_4316
        bne *+5
        jmp b4_loc_4316
b4_loc_427D:
        ; b4:427D STA <col_surface ; zone: report the type, no push, no support. For type 7 only items ($CD0A) and the walk test of enemies (b1:475E) react to it
        sta a:col_surface
        ; b4:427F JMP b4_loc_4316
        jmp b4_loc_4316
b4_loc_4282:
        ; b4:4282 LDA #$01 ; look for the nearest side, start with the top
        lda #$01
        ; b4:4284 LDX #col_dist_top
        ldx #<(col_dist_top)
        stx z:rX
        ldx #>(col_dist_top)
        stx z:rX+1
        ; b4:4287 LDB ,X
        tax
        lda (rX)
        sta z:rB
        sax
        ; b4:4289 BEQ b4_loc_42A1 ; already at the top: standing on it
        beq b4_loc_42A1
b4_loc_428B:
        ; b4:428B CMPB A,X ; top at most as far as side A: keep it
        tay
        tax
        lda z:rB
        cmp (rX),y
        sax
        ; b4:428D BHI b4_loc_42CE ; a side is nearer: push out sideways
        beq L452_
        bcc *+5
        jmp b4_loc_42CE
L452_:
        ; b4:428F INCA
        inc a
        ; b4:4290 CMPA #$06 ; top, 3 sides, back and bottom compared
        cmp #$06
        ; b4:4292 BNE b4_loc_428B
        bne b4_loc_428B
        ; b4:4294 CLRA  ; lift the object to the top
        cla
        ; b4:4295 PSHS B,A
        ldx z:rB
        phx
        pha
        ; b4:4297 ADDD <col_out_z ; col_out_z
        tax
        clc
        lda z:rB
        adc a:col_out_z+1
        sta z:rB
        txa
        adc a:col_out_z
        ; b4:4299 STD <col_out_z ; col_out_z
        sta a:col_out_z
        ldx z:rB
        stx a:col_out_z+1
        ; b4:429B PULS A,B
        pla
        plx
        stx z:rB
        ; b4:429D ADDD <col_probe_h ; and the probe with it, for the boxes that follow
        tax
        clc
        lda z:rB
        adc a:col_probe_h+1
        sta z:rB
        txa
        adc a:col_probe_h
        ; b4:429F STD <col_probe_h
        sta a:col_probe_h
        ldx z:rB
        stx a:col_probe_h+1
b4_loc_42A1:
        ; b4:42A1 LDX <col_object
        ldx a:col_object+1
        stx z:rX
        ldx a:col_object
        stx z:rX+1
        ; b4:42A3 LDA <$15,X ; standing on the box
        ldy #21
        lda (rX),y
        ; b4:42A6 BITA #$40 ; +$15 b6 of the object: keep the lookahead displacement in X
        bit #$40
        ; b4:42A8 BEQ b4_loc_42BE ; on the ground already
        beq b4_loc_42BE
        ; b4:42AA LDX #col_lookahead ; landing from a jump or fall: the step ahead becomes part of the position, so the object ends up well over the box
        ldx #<(col_lookahead)
        stx z:rX
        ldx #>(col_lookahead)
        stx z:rX+1
        ; b4:42AD LDB <col_move_dir
        ldx a:col_move_dir
        stx z:rB
        ; b4:42AF LSLB
        asl z:rB
        ; b4:42B0 LSLB
        asl z:rB
        ; b4:42B1 ABX
        tax
        clc
        lda z:rX
        adc z:rB
        sta z:rX
        bcc L453_
        inc z:rX+1
L453_:
        txa
        ; b4:42B2 LDD <col_out_x ; col_out_x
        ldx a:col_out_x+1
        stx z:rB
        lda a:col_out_x
        ; b4:42B4 ADDD ,X
        tax
        clc
        lda z:rB
        ldy #1
        adc (rX),y
        sta z:rB
        txa
        dey
        adc (rX),y
        ; b4:42B6 STD <col_out_x ; col_out_x
        sta a:col_out_x
        ldx z:rB
        stx a:col_out_x+1
        ; b4:42B8 LDD <col_probe_x ; the probe, too
        ldx a:col_probe_x+1
        stx z:rB
        lda a:col_probe_x
        ; b4:42BA ADDD ,X
        tax
        clc
        lda z:rB
        ldy #1
        adc (rX),y
        sta z:rB
        txa
        dey
        adc (rX),y
        ; b4:42BC STD <col_probe_x
        sta a:col_probe_x
        ldx z:rB
        stx a:col_probe_x+1
b4_loc_42BE:
        ; b4:42BE LDA <<9,Y ; A = surface type for the report
        ldy #9
        lda (rY),y
        ; b4:42C0 ANDA #$0F
        and #$0F
        ; b4:42C2 CMPA #$04 ; types 1-3 are ordinary floor when stood on
        cmp #$04
        ; b4:42C4 BCC b4_loc_42C7
        bcs b4_loc_42C7
        ; b4:42C6 CLRA  ; report type 0 = ordinary floor
        cla
b4_loc_42C7:
        ; b4:42C7 JSR col_report
        jsr col_report
        ; b4:42CA INC <col_n_top ; test counter
        inc a:col_n_top
        ; b4:42CC BRA b4_loc_4316
        bra b4_loc_4316
b4_loc_42CE:
        ; b4:42CE LDA <<9,Y ; nearest side is not the top
        ldy #9
        lda (rY),y
        ; b4:42D0 ANDA #$0F
        and #$0F
        ; b4:42D2 CMPA #$0F
        cmp #$0F
        ; b4:42D4 BNE b4_loc_42DB ; not the upper edge of a ladder
        bne b4_loc_42DB
        ; b4:42D6 JSR col_ramp
        jsr col_ramp
        ; b4:42D9 BRA b4_loc_4316
        bra b4_loc_4316
b4_loc_42DB:
        ; b4:42DB CMPA #$0E ; type E: not reached, no box has this type
        cmp #$0E
        ; b4:42DD BNE b4_loc_42E7
        bne b4_loc_42E7
        ; b4:42DF LDX <col_object
        ldx a:col_object+1
        stx z:rX
        ldx a:col_object
        stx z:rX+1
        ; b4:42E1 LDA <<1,X ; stops players only
        ldy #1
        lda (rX),y
        ; b4:42E3 CMPA #$02 ; type 2 and up = enemy
        cmp #$02
        ; b4:42E5 BCC b4_loc_4316
        bcs b4_loc_4316
b4_loc_42E7:
        ; b4:42E7 LDA <<9,Y ; type D lets enemies pass
        ldy #9
        lda (rY),y
        ; b4:42E9 ANDA #$0F
        and #$0F
        ; b4:42EB CMPA #$0D
        cmp #$0D
        ; b4:42ED BNE b4_loc_4309 ; solid for everybody
        bne b4_loc_4309
        ; b4:42EF LDX <col_object
        ldx a:col_object+1
        stx z:rX
        ldx a:col_object
        stx z:rX+1
        ; b4:42F1 LDA <<1,X ; players are always stopped
        ldy #1
        lda (rX),y
        ; b4:42F3 CMPA #$02
        cmp #$02
        ; b4:42F5 BCS b4_loc_4309
        bcc b4_loc_4309
        ; b4:42F7 LDD <col_probe_y ; depth of an enemy
        ldx a:col_probe_y+1
        stx z:rB
        lda a:col_probe_y
        ; b4:42F9 CMPD #$0048 ; from depth $48 on (behind the first 8 lines) the enemy is pushed as well
        cmp #$00
        bne L454_
        ldx z:rB
        cpx #$48
L454_:
        ; b4:42FD BCC b4_loc_4309
        bcs b4_loc_4309
        ; b4:42FF LDA <col_move_dir ; in the first 8 lines he may go on along X
        lda a:col_move_dir
        ; b4:4301 CMPA #$03 ; moving along X
        cmp #$03
        ; b4:4303 BEQ b4_loc_4316 ; to the right
        beq b4_loc_4316
        ; b4:4305 CMPA #$07 ; to the left
        cmp #$07
        ; b4:4307 BEQ b4_loc_4316
        beq b4_loc_4316
b4_loc_4309:
        ; b4:4309 JSR col_push_nearest ; solid: out through the nearest side
        jsr col_push_nearest
        ; b4:430C BRA b4_loc_4316
        bra b4_loc_4316
b4_loc_4316:
        ; b4:4316 RTS
        rts

; Looks the type of box Y up in the list of zone types. Out: A = type, B = FF for a zone (4-7), 0 for a solid box
col_is_zone:
        ; b4:4329 LDX #col_zone_types ; list of the zone types
        ldx #<(col_zone_types)
        stx z:rX
        ldx #>(col_zone_types)
        stx z:rX+1
        ; b4:432C LDA <<9,Y
        ldy #9
        lda (rY),y
        ; b4:432E ANDA #$0F ; low nibble = type
        and #$0F
        ; b4:4330 LDB #$FF ; FF ends the list and is the result as well
        ldx #$FF
        stx z:rB
b4_loc_4332:
        ; b4:4332 CMPA ,X
        cmp (rX)
        ; b4:4334 BEQ b4_loc_433D ; found: B is still FF
        beq b4_loc_433D
        ; b4:4336 LEAX <<1,X
        inc z:rX
        bne L455_
        inc z:rX+1
L455_:
        ; b4:4338 CMPB ,X
        tax
        lda z:rB
        cmp (rX)
        sax
        ; b4:433A BNE b4_loc_4332
        bne b4_loc_4332
        ; b4:433C CLRB  ; solid
        stz z:rB
b4_loc_433D:
        ; b4:433D RTS
        rts

; Contact with a climbable front. In: Y = box. The boxes in col_ladder_tbl are narrow ladders: X is set to the middle of the ladder.
; The step ahead in Y (direction of the move) is added, as the push back that follows is counted from the probe.
col_snap_ladder:
        ; b4:43BE LDX #col_ladder_tbl ; list of ladders
        ldx #<(col_ladder_tbl)
        stx z:rX
        ldx #>(col_ladder_tbl)
        stx z:rX+1
        ; b4:43C1 LDD #$FFFF
        ldx #$FF
        stx z:rB
        lda #$FF
b4_loc_43C4:
        ; b4:43C4 CMPY ,X ; look for this box in the list
        tax
        lda z:rY+1
        cmp (rX)
        bne L458_
        lda z:rY
        ldy #1
        cmp (rX),y
L458_:
        sax
        ; b4:43C7 BEQ b4_loc_43D2
        beq b4_loc_43D2
        ; b4:43C9 LEAX <<4,X
        tay
        clc
        lda z:rX
        adc #4
        sta z:rX
        bcc L459_
        inc z:rX+1
L459_:
        tya
        ; b4:43CB CMPD ,X ; end of the list: fence or rock face, X stays
        cmp (rX)
        bne L460_
        tax
        lda z:rB
        ldy #1
        cmp (rX),y
        sax
L460_:
        ; b4:43CE BNE b4_loc_43C4
        bne b4_loc_43C4
        ; b4:43D0 BRA b4_loc_43D6
        bra b4_loc_43D6
b4_loc_43D2:
        ; b4:43D2 LDD <<2,X ; middle of the ladder
        ldy #3
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b4:43D4 STD <col_out_x ; col_out_x
        sta a:col_out_x
        ldx z:rB
        stx a:col_out_x+1
b4_loc_43D6:
        ; b4:43D6 LDX #col_lookahead ; step ahead of this direction
        ldx #<(col_lookahead)
        stx z:rX
        ldx #>(col_lookahead)
        stx z:rX+1
        ; b4:43D9 LDB <col_move_dir
        ldx a:col_move_dir
        stx z:rB
        ; b4:43DB LSLB
        asl z:rB
        ; b4:43DC LSLB
        asl z:rB
        ; b4:43DD ABX
        tax
        clc
        lda z:rX
        adc z:rB
        sta z:rX
        bcc L461_
        inc z:rX+1
L461_:
        txa
        ; b4:43DE LDD <col_out_y ; only the depth
        ldx a:col_out_y+1
        stx z:rB
        lda a:col_out_y
        ; b4:43E0 ADDD <<2,X
        tax
        clc
        lda z:rB
        ldy #3
        adc (rX),y
        sta z:rB
        txa
        dey
        adc (rX),y
        ; b4:43E2 STD <col_out_y
        sta a:col_out_y
        ldx z:rB
        stx a:col_out_y+1
        ; b4:43E4 LDD <col_out_z ; Y + Z with it
        ldx a:col_out_z+1
        stx z:rB
        lda a:col_out_z
        ; b4:43E6 ADDD <<2,X
        tax
        clc
        lda z:rB
        ldy #3
        adc (rX),y
        sta z:rB
        txa
        dey
        adc (rX),y
        ; b4:43E8 STD <col_out_z ; col_out_z
        sta a:col_out_z
        ldx z:rB
        stx a:col_out_z+1
        ; b4:43EA RTS
        rts

; Type F, a layer 1 pixel thick at the upper edge of a ladder, fence or rock face, in front of it: somebody who steps over the edge
; from above comes into it. He is put 1 pixel back and 1 pixel lower per frame, that is onto the climbable front below.
col_ramp:
        ; b4:449A LDB <col_dist_y1
        ldx a:col_dist_y1
        stx z:rB
        ; b4:449C CMPB #$FF ; this side must count, all type F boxes have it (+A = $10)
        ldx z:rB
        cpx #$FF
        ; b4:449E BNE b4_loc_44A3
        bne b4_loc_44A3
        ; b4:44A0 JSR col_error_hang ; not reached
        jsr col_error_hang
b4_loc_44A3:
        ; b4:44A3 CLRA
        cla
        ; b4:44A4 ADDD #$0001 ; constant 1; the distance is not used
        tax
        clc
        lda z:rB
        adc #$01
        sta z:rB
        txa
        adc #$00
        ; b4:44A7 PSHS B,A
        ldx z:rB
        phx
        pha
        ; b4:44A9 INC <col_n_ramp
        inc a:col_n_ramp
        ; b4:44AB LDD <col_out_y ; depth + 1
        ldx a:col_out_y+1
        stx z:rB
        lda a:col_out_y
        ; b4:44AD ADDD ,S
        tsx
        tay
        clc
        lda z:rB
        adc a:$2101+1,x
        sta z:rB
        tya
        adc a:$2101+0,x
        ; b4:44AF STD <col_out_y
        sta a:col_out_y
        ldx z:rB
        stx a:col_out_y+1
        ; b4:44B1 LDD <col_probe_y ; probe the same
        ldx a:col_probe_y+1
        stx z:rB
        lda a:col_probe_y
        ; b4:44B3 ADDD ,S
        tsx
        tay
        clc
        lda z:rB
        adc a:$2101+1,x
        sta z:rB
        tya
        adc a:$2101+0,x
        ; b4:44B5 STD <col_probe_y
        sta a:col_probe_y
        ldx z:rB
        stx a:col_probe_y+1
        ; b4:44B7 LDD <col_out_z ; Y + Z: + 1 for the depth, - 1 for the height
        ldx a:col_out_z+1
        stx z:rB
        lda a:col_out_z
        ; b4:44B9 ADDD ,S
        tsx
        tay
        clc
        lda z:rB
        adc a:$2101+1,x
        sta z:rB
        tya
        adc a:$2101+0,x
        ; b4:44BB SUBD #$0001
        tax
        sec
        lda z:rB
        sbc #$01
        sta z:rB
        txa
        sbc #$00
        ; b4:44BE STD <col_out_z ; col_out_z
        sta a:col_out_z
        ldx z:rB
        stx a:col_out_z+1
        ; b4:44C0 LDD <col_probe_h ; probe 1 lower
        ldx a:col_probe_h+1
        stx z:rB
        lda a:col_probe_h
        ; b4:44C2 SUBD #$0001
        tax
        sec
        lda z:rB
        sbc #$01
        sta z:rB
        txa
        sbc #$00
        ; b4:44C5 STD <col_probe_h
        sta a:col_probe_h
        ldx z:rB
        stx a:col_probe_h+1
        ; b4:44C7 LEAS <<2,S
        plx
        plx
        ; b4:44C9 RTS
        rts

; Reports a contact of type A: col_surface = A (if not 0) and the bit of the probe in col_floor or col_floor2.
; In: A = type 0-F, U = col_surface, col_probe_n.
col_report:
        ; b4:44CA TSTA
        tax
        ; b4:44CB BEQ b4_loc_44CF
        beq b4_loc_44CF
        ; b4:44CD STA <col_surface ; the last special surface wins
        sta a:col_surface
b4_loc_44CF:
        ; b4:44CF LDX #col_report_tbl
        ldx #<(col_report_tbl)
        stx z:rX
        ldx #>(col_report_tbl)
        stx z:rX+1
        ; b4:44D2 LSLA  ; 2 bytes per type
        asl a
        ; b4:44D3 LEAX A,X
        clx
        tay
        bpl L463_
        dex
L463_:
        clc
        adc z:rX
        sta z:rX
        txa
        adc z:rX+1
        sta z:rX+1
        ; b4:44D5 LDA <<1,X ; bit of probe 1
        ldy #1
        lda (rX),y
        ; b4:44D7 LDB <col_probe_n ; probe 1: as it is
        ldx a:col_probe_n
        stx z:rB
        ; b4:44D9 DECB
        dec z:rB
        ; b4:44DA BEQ b4_loc_44E0
        beq b4_loc_44E0
b4_loc_44DC:
        ; b4:44DC LSRA  ; one bit to the right for each further probe
        lsr a
        ; b4:44DD DECB
        dec z:rB
        ; b4:44DE BNE b4_loc_44DC
        bne b4_loc_44DC
b4_loc_44E0:
        ; b4:44E0 LDB ,X ; offset of the result byte
        tax
        lda (rX)
        sta z:rB
        sax
        ; b4:44E2 ORA B,U
        ldy z:rB
        ora (rU),y
        ; b4:44E4 STA B,U
        ldy z:rB
        sta (rU),y
        ; b4:44E6 RTS
        rts

; The four probes against the box of one item. In: Y = box, col_list_ptr = item record
col_test_item:
        ; b4:4546 LDB #$01 ; from the first probe
        ldx #$01
        stx z:rB
        ; b4:4548 STB <col_probe_n
        ldx z:rB
        stx a:col_probe_n
b4_loc_454A:
        ; b4:454A JSR col_get_probe
        jsr col_get_probe
        ; b4:454D TSTA  ; probe not used
        tax
        ; b4:454E BEQ b4_loc_455C
        beq b4_loc_455C
        ; b4:4550 JSR col_load_item_box ; box to the place of the item
        jsr col_load_item_box
        ; b4:4553 JSR col_inside_box
        jsr col_inside_box
        ; b4:4556 TSTA
        tax
        ; b4:4557 BEQ b4_loc_455C ; not inside
        beq b4_loc_455C
        ; b4:4559 JSR col_respond ; the same reactions as for map boxes
        jsr col_respond
b4_loc_455C:
        ; b4:455C INC <col_probe_n
        inc a:col_probe_n
        ; b4:455E LDB <col_probe_n
        ldx a:col_probe_n
        stx z:rB
        ; b4:4560 CMPB #$05 ; 4 probes done
        ldx z:rB
        cpx #$05
        ; b4:4562 BCS b4_loc_454A
        bcc b4_loc_454A
        ; b4:4564 RTS
        rts

; Same as col_load_box, for a box relative to the item. In: Y = box, col_list_ptr = item record
col_load_item_box:
        ; b4:4565 LDX <col_list_ptr ; X = item
        ldx a:col_list_ptr+1
        stx z:rX
        ldx a:col_list_ptr
        stx z:rX+1
        ; b4:4567 LDD <<6,X ; item Y + front side of the box
        ldy #7
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b4:4569 ADDD <<2,Y
        tax
        clc
        lda z:rB
        ldy #3
        adc (rY),y
        sta z:rB
        txa
        dey
        adc (rY),y
        ; b4:456B STD <col_box_y
        sta a:col_box_y
        ldx z:rB
        stx a:col_box_y+1
        ; b4:456D LDD <<8,X ; item Z + bottom; the record holds a plain height, not Y + height
        ldy #9
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b4:456F ADDD <<4,Y
        tax
        clc
        lda z:rB
        ldy #5
        adc (rY),y
        sta z:rB
        txa
        dey
        adc (rY),y
        ; b4:4571 SUBD <col_box_y ; the subtraction and the addition cancel out
        tax
        sec
        lda z:rB
        sbc a:col_box_y+1
        sta z:rB
        txa
        sbc a:col_box_y
        ; b4:4573 ADDD <col_box_y
        tax
        clc
        lda z:rB
        adc a:col_box_y+1
        sta z:rB
        txa
        adc a:col_box_y
        ; b4:4575 STD <col_box_h
        sta a:col_box_h
        ldx z:rB
        stx a:col_box_h+1
        ; b4:4577 LDA <<9,Y ; form as in col_load_box
        ldy #9
        lda (rY),y
        ; b4:4579 ANDA #$C0
        and #$C0
        ; b4:457B CMPA #$40
        cmp #$40
        ; b4:457D BCC b4_loc_458F
        bcs b4_loc_458F
        ; b4:457F LDD <<4,X ; form 0: not reached, the two item boxes have form 1 and form 2
        ldy #5
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b4:4581 ADDD ,Y
        tax
        clc
        lda z:rB
        ldy #1
        adc (rY),y
        sta z:rB
        txa
        dey
        adc (rY),y
        ; b4:4583 SUBD <col_box_y
        tax
        sec
        lda z:rB
        sbc a:col_box_y+1
        sta z:rB
        txa
        sbc a:col_box_y
        ; b4:4585 STD <col_box_x
        sta a:col_box_x
        ldx z:rB
        stx a:col_box_x+1
        ; b4:4587 LDD <col_probe_x
        ldx a:col_probe_x+1
        stx z:rB
        lda a:col_probe_x
        ; b4:4589 SUBD <col_probe_y
        tax
        sec
        lda z:rB
        sbc a:col_probe_y+1
        sta z:rB
        txa
        sbc a:col_probe_y
        ; b4:458B STD <col_probe_edge
        sta a:col_probe_edge
        ldx z:rB
        stx a:col_probe_edge+1
        ; b4:458D BRA b4_loc_45AB
        jmp b4_loc_45AB
b4_loc_458F:
        ; b4:458F BNE b4_loc_45A1
        bne b4_loc_45A1
        ; b4:4591 LDD <<4,X ; form 1: X + Y (lift)
        ldy #5
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b4:4593 ADDD ,Y
        tax
        clc
        lda z:rB
        ldy #1
        adc (rY),y
        sta z:rB
        txa
        dey
        adc (rY),y
        ; b4:4595 ADDD <col_box_y
        tax
        clc
        lda z:rB
        adc a:col_box_y+1
        sta z:rB
        txa
        adc a:col_box_y
        ; b4:4597 STD <col_box_x
        sta a:col_box_x
        ldx z:rB
        stx a:col_box_x+1
        ; b4:4599 LDD <col_probe_x ; probe in the same measure
        ldx a:col_probe_x+1
        stx z:rB
        lda a:col_probe_x
        ; b4:459B ADDD <col_probe_y
        tax
        clc
        lda z:rB
        adc a:col_probe_y+1
        sta z:rB
        txa
        adc a:col_probe_y
        ; b4:459D STD <col_probe_edge
        sta a:col_probe_edge
        ldx z:rB
        stx a:col_probe_edge+1
        ; b4:459F BRA b4_loc_45AB
        bra b4_loc_45AB
b4_loc_45A1:
        ; b4:45A1 LDD <<4,X ; upright (crate)
        ldy #5
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b4:45A3 ADDD ,Y
        tax
        clc
        lda z:rB
        ldy #1
        adc (rY),y
        sta z:rB
        txa
        dey
        adc (rY),y
        ; b4:45A5 STD <col_box_x
        sta a:col_box_x
        ldx z:rB
        stx a:col_box_x+1
        ; b4:45A7 LDD <col_probe_x ; plain X
        ldx a:col_probe_x+1
        stx z:rB
        lda a:col_probe_x
        ; b4:45A9 STD <col_probe_edge
        sta a:col_probe_edge
        ldx z:rB
        stx a:col_probe_edge+1
b4_loc_45AB:
        ; b4:45AB RTS
        rts

; Item kind 4 (crate): an obstacle only while it stands (state 0), not when it is lifted, thrown or broken
col_test_item4:
        ; b4:45AC LDX <col_list_ptr
        ldx a:col_list_ptr+1
        stx z:rX
        ldx a:col_list_ptr
        stx z:rX+1
        ; b4:45AE LDB <$1B,X ; state without its b7
        ldy #27
        lda (rX),y
        sta z:rB
        ; b4:45B1 ANDB #$7F
        lda z:rB
        and #$7F
        sta z:rB
        ; b4:45B3 BNE b4_loc_45B8 ; carried, flying or broken
        bne b4_loc_45B8
        ; b4:45B5 JSR col_test_item
        jsr col_test_item
b4_loc_45B8:
        ; b4:45B8 RTS
        rts

; Error trap for a push through a side that does not count. Writes 25 32 32 (E, R, R in the letter code of the text) into the
; shared RAM at $21D0 and hangs. The caller's return address is in X, for a debugger. No push routine can be entered with FF.
col_error_hang:
        ; b4:45CF PSHS X,B,A ; never executed: FF is never the nearest side, and a box without any upright side is a zone, a ladder edge or has a near top
        bra *
