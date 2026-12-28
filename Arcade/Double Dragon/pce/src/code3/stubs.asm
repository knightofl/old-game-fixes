; CODE3: translated from the arcade code FB00 - FB23

; call b4:4000. From any bank, returns to it; A is lost
far_col_map_check:
        ; FB00 LDA <bank_shadow
        lda z:bank_shadow
        ; FB02 STA bank_save_4 ; bank of the caller
        sta a:bank_save_4
        ; FB05 ANDA #$1F ; bank 4
        and #$1F
        ; FB07 ORA #$80
        ora #$80
        ; FB09 STA <bank_shadow
        sta z:bank_shadow
        ; FB0B STA IO_BANKSWITCH
        jsr setbank
        ; FB0E JSR col_map_check ; the routine is the start of the bank, no vector
        jsr col_map_check
        ; FB11 LDA <bank_shadow
        lda z:bank_shadow
        ; FB13 ANDA #$1F
        and #$1F
        ; FB15 STA <bank_shadow
        sta z:bank_shadow
        ; FB17 LDA bank_save_4 ; back to the bank of the caller, other bits as they are now
        lda a:bank_save_4
        ; FB1A ANDA #$E0
        and #$E0
        ; FB1C ORA <bank_shadow
        ora z:bank_shadow
        ; FB1E STA <bank_shadow
        sta z:bank_shadow
        ; FB20 STA IO_BANKSWITCH
        jsr setbank
        ; FB23 RTS
        rts
JT_b1_4DAA:
        jmp (T_b1_4DAA,x)
JT_BC84:
        jmp (T_BC84,x)
JT_BD84:
        jmp (T_BD84,x)
JT_BF9E:
        jmp (T_BF9E,x)
JT_C09C:
        jmp (T_C09C,x)
JT_C254:
        jmp (T_C254,x)
JT_C344:
        jmp (T_C344,x)
JT_C4E7:
        jmp (T_C4E7,x)
JT_C575:
        jmp (T_C575,x)
JT_C6BD:
        jmp (T_C6BD,x)
JT_C737:
        jmp (T_C737,x)
JT_C7E3:
        jmp (T_C7E3,x)
JT_C86C:
        jmp (T_C86C,x)
JT_CA1C:
        jmp (T_CA1C,x)
JT_CA9F:
        jmp (T_CA9F,x)
