; CODE3: translated from the arcade code b3:7033 - b3:7095

; Moves a flying bullet and tests it against the map with a single probe. In: X = item. Item +$31 b1-b0 = 0: it flies
bullet_move:
        ; b3:7033 PSHS U,Y,X,DP,B,A
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ldx z:rB
        phx
        pha
        ; b3:7035 LDA <$31,X
        ldy #49
        lda (rX),y
        ; b3:7038 BITA #$03
        bit #$03
        ; b3:703A BNE b3_loc_7095 ; has hit something
        beq *+5
        jmp b3_loc_7095
        ; b3:703C LDD <<4,X ; old position for the collision test
        ldy #5
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b3:703E STD col_old_x
        sta a:col_old_x
        ldx z:rB
        stx a:col_old_x+1
        ; b3:7041 LDD <<6,X
        ldy #7
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b3:7043 STD col_old_y ; depth and height the same way
        sta a:col_old_y
        ldx z:rB
        stx a:col_old_y+1
        ; b3:7046 LDD <<8,X
        ldy #9
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b3:7048 STD col_old_z
        sta a:col_old_z
        ldx z:rB
        stx a:col_old_z+1
        ; b3:704B LBSR far_object_move ; b0:4009, moves the object by +$0D angle and +$0E speed
        jsr far_s_far_object_move
        ; b3:704E LDD <<4,X ; new position
        ldy #5
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b3:7050 STD col_new_x
        sta a:col_new_x
        ldx z:rB
        stx a:col_new_x+1
        ; b3:7053 LDD <<6,X
        ldy #7
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b3:7055 STD col_new_y
        sta a:col_new_y
        ldx z:rB
        stx a:col_new_y+1
        ; b3:7058 LDD <<8,X
        ldy #9
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b3:705A STD col_new_z
        sta a:col_new_z
        ldx z:rB
        stx a:col_new_z+1
        ; b3:705D LDA <<3,X
        ldy #3
        lda (rX),y
        ; b3:705F STA col_facing
        sta a:col_facing
        ; b3:7062 LDY #col_probes_y ; probes: only the first one is used
        ldx #<(col_probes_y)
        stx z:rY
        ldx #>(col_probes_y)
        stx z:rY+1
b3_loc_7066:
        ; b3:7066 CLR ,Y+
        cla
        sta (rY)
        inc z:rY
        bne L394_
        inc z:rY+1
L394_:
        ; b3:7068 CMPY #$0B4A
        ldx z:rY+1
        cpx #$0B
        bne L395_
        ldx z:rY
        cpx #$4A
L395_:
        ; b3:706C BCS b3_loc_7066
        bcc b3_loc_7066
        ; b3:706E LDA #$01 ; one probe 1 pixel ahead in X
        lda #$01
        ; b3:7070 STA col_probes ; X + 1; mirrored for the left by col_facing
        sta a:col_probes
        ; b3:7073 PSHS X
        ; b3:7075 LBSR far_col_map_check ; col_map_check
        jsr far_col_map_check
        ; b3:7078 PULS X ; bullet again
        ; b3:707A LDD col_out_x ; corrected position
        ldx a:col_out_x+1
        stx z:rB
        lda a:col_out_x
        ; b3:707D STD <<4,X
        ldy #4
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b3:707F LDD col_out_y
        ldx a:col_out_y+1
        stx z:rB
        lda a:col_out_y
        ; b3:7082 STD <<6,X ; depth, height
        ldy #6
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b3:7084 LDD col_out_z
        ldx a:col_out_z+1
        stx z:rB
        lda a:col_out_z
        ; b3:7087 STD <<8,X
        ldy #8
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b3:7089 LDA col_blocked ; b3-b0 = stopped by a wall
        lda a:col_blocked
        ; b3:708C ANDA #$05 ; blocked in X: state 1
        and #$05
        ; b3:708E BEQ b3_loc_7095
        beq b3_loc_7095
        ; b3:7090 LDA #$01 ; has hit the map
        lda #$01
        ; b3:7092 STA <$31,X
        ldy #49
        sta (rX),y
b3_loc_7095:
        ; b3:7095 PULS A,B,DP,X,Y,U,PC
        pla
        plx
        stx z:rB
        plx
        stx z:rY+1
        plx
        stx z:rY
        rts
