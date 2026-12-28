; CODE4: translated from the arcade code FCD2 - FCFB

; Two more restrictions of the scroll speed: stop at the maximum player distance; mission 1 when the boss is gone (stage_flags b7): no
; scrolling up, and down as long as cam_y >= $2B4, so that the picture comes back to the lift level for the exit walk
scroll_restrict:
        ; FCD2 JSR scroll_stop_if_apart
        jsr scroll_stop_if_apart
        ; FCD5 LDA >mission ; extended addressing, the only place for these variables
        lda z:mission
        ; FCD8 CMPA #$01
        cmp #$01
        ; FCDA BNE loc_FCFB ; other missions: done
        bne loc_FCFB
        ; FCDC LDA stage_flags
        lda a:stage_flags
        ; FCDF BPL loc_FCFB ; boss still there
        bpl loc_FCFB
        ; FCE1 LDD view_vy
        ldx a:view_vy+1
        stx z:rB
        lda a:view_vy
        tax
        ; FCE4 BMI loc_FCFB ; downwards is allowed
        bmi loc_FCFB
        ; FCE6 LDD #$0000
        stz z:rB
        lda #$00
        ; FCE9 STD view_vy
        sta a:view_vy
        ldx z:rB
        stx a:view_vy+1
        ; FCEC LDD >cam_y
        ldx z:cam_y+1
        stx z:rB
        lda z:cam_y
        ; FCEF CMPD #$02B4 ; 692; the view stood at $0265 in the test runs, so $FCF5 was not reached. It needs a player high up on the crates or a ladder
        cmp #$02
        bne L934_
        ldx z:rB
        cpx #$B4
L934_:
        ; FCF3 BCS loc_FCFB
        bcc loc_FCFB
        ; FCF5 LDD #$FF00 ; one pixel down. Not seen in the runs: the view was never higher than $265 in mission 1
        stz z:rB
        lda #$FF
        ; FCF8 STD view_vy
        sta a:view_vy
        ldx z:rB
        stx a:view_vy+1
loc_FCFB:
        ; FCFB RTS
        rts
JT_b0_4EBA:
        jmp (T_b0_4EBA,x)
JT_b0_522A:
        jmp (T_b0_522A,x)
JT_b0_557F:
        jmp (T_b0_557F,x)
JT_b0_5CC4:
        jmp (T_b0_5CC4,x)
JT_b3_7220:
        jmp (T_b3_7220,x)
JT_B4CB:
        jmp (T_B4CB,x)
JT_B5CA:
        jmp (T_B5CA,x)
JT_E086:
        jmp (T_E086,x)
