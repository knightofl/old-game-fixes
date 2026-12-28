; CODE0: translated from the arcade code b1:50A7 - b1:50BD

; Enemy states $13-$15 (mission 3): stand in a side door until a player passes, come 8 steps towards the viewer, then state 0.
; +$1E = step, +$1D = calls. $13 and $14 are used by spawn records; $15 by none.
enemy_state13_walk_in:
        ; b1:50A7 LDA <$1B,X
        ldy #27
        lda (rX),y
        ; b1:50AA BMI b1_loc_50B5 ; started
        bmi b1_loc_50B5
        ; b1:50AC JSR far_state_begin
        jsr far_s_state_begin
        ; b1:50AF CLR <$1E,X ; step 0
        ldy #30
        cla
        sta (rX),y
        ; b1:50B2 CLR <$1D,X
        ldy #29
        cla
        sta (rX),y
b1_loc_50B5:
        ; b1:50B5 LDA <$1E,X ; b7 of +$1E is lost in the LSLA
        ldy #30
        lda (rX),y
        ; b1:50B8 LDY #walk_in_step_tbl
        ldx #<(walk_in_step_tbl)
        stx z:rY
        ldx #>(walk_in_step_tbl)
        stx z:rY+1
        ; b1:50BC LSLA
        asl a
        ; b1:50BD JMP [A,Y]
        tax
        jmp (T_b1_50BD,x)
