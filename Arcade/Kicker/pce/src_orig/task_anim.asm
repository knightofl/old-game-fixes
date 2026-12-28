; task_anim - bank 0, always at $E000, starts at $FA37
        .segment "KERNEL"

; ---- Append task D (A = task number, B = argument) to the circular task queue
post_task:
        tax                                  ; FA37 AA                   65F2 LDY <task_wr
        lda  task_wr+1                       ; FA38 AD 13 2A
        sec                                  ; FA3B 38
        sbc  #80                             ; FA3C E9 50
        sta  rRY                             ; FA3E 85 03
        lda  task_wr                         ; FA40 AD 12 2A
        sbc  #0                              ; FA43 E9 00
        sta  rRY+1                           ; FA45 85 04
        sax                                  ; FA47 22
        ldy  #80                             ; FA48 A0 50                65F5 STD ,Y++
        sta  (rRY),y                         ; FA4A 91 03
        iny                                  ; FA4C C8
        tax                                  ; FA4D AA
        lda  rB                              ; FA4E A5 00
        sta  (rRY),y                         ; FA50 91 03
        sax                                  ; FA52 22
        tax                                  ; FA53 AA
        clc                                  ; FA54 18
        lda  rRY                             ; FA55 A5 03
        adc  #2                              ; FA57 69 02
        sta  rRY                             ; FA59 85 03
        bcc  loc_FA5F                        ; FA5B 90 02
        inc  rRY+1                           ; FA5D E6 04
loc_FA5F:
        txa                                  ; FA5F 8A
        ldx  rRY+1                           ; FA60 A6 04                65F7 CMPY #$2B7F
        cpx  #>($2B7F-80)                    ; FA62 E0 2B
        bne  loc_FA6A                        ; FA64 D0 04
        ldx  rRY                             ; FA66 A6 03
        cpx  #<($2B7F-80)                    ; FA68 E0 2F
loc_FA6A:
        bcc  loc_FA76                        ; FA6A 90 0A                65FB BLS loc_6601
        beq  loc_FA76                        ; FA6C F0 08
        ldx  #<(task_queue-80)               ; FA6E A2 F0                65FD LDY #task_queue
        stx  rRY                             ; FA70 86 03
        ldx  #>(task_queue-80)               ; FA72 A2 2A
        stx  rRY+1                           ; FA74 86 04
loc_FA76:
        tax                                  ; FA76 AA                   6601 STY <task_wr
        clc                                  ; FA77 18
        lda  rRY                             ; FA78 A5 03
        adc  #80                             ; FA7A 69 50
        sta  task_wr+1                       ; FA7C 8D 13 2A
        lda  rRY+1                           ; FA7F A5 04
        adc  #0                              ; FA81 69 00
        sta  task_wr                         ; FA83 8D 12 2A
        sax                                  ; FA86 22
loc_FA87:
        rts                                  ; FA87 60                   6604 RTS

; ---- Post every 2-byte task from the list at X, ending at a high byte of $FF
post_task_list:
        ldy  #81                             ; FA88 A0 51                6605 LDD ,X++
        lda  (rRX),y                         ; FA8A B1 01
        sta  rB                              ; FA8C 85 00
        dey                                  ; FA8E 88
        lda  (rRX),y                         ; FA8F B1 01
        tax                                  ; FA91 AA
        clc                                  ; FA92 18
        lda  rRX                             ; FA93 A5 01
        adc  #2                              ; FA95 69 02
        sta  rRX                             ; FA97 85 01
        bcc  loc_FA9D                        ; FA99 90 02
        inc  rRX+1                           ; FA9B E6 02
loc_FA9D:
        txa                                  ; FA9D 8A
        cmp  #$FF                            ; FA9E C9 FF                6607 CMPA #$FF
        beq  loc_FA87                        ; FAA0 F0 E5                6609 BEQ loc_6604
        jsr  post_task                       ; FAA2 20 37 FA             660B BSR post_task
        bra  post_task_list                  ; FAA5 80 E1                660D BRA post_task_list

; ---- X = object + $10. B = animation number from object byte +$0D, then set_anim_from_type
set_anim_from_state:
        ldy  #77                             ; FAA7 A0 4D                660F LDB <<-3,X
        lda  (rRX),y                         ; FAA9 B1 01
        sta  rB                              ; FAAB 85 00

; ---- A = animation set from the byte at X+4, B = animation number
set_anim_from_type:
        ldy  #84                             ; FAAD A0 54                6611 LDA <<4,X
        lda  (rRX),y                         ; FAAF B1 01

; ---- A = animation set, B = animation: store the script pointer and apply the first frame
set_anim:
        asl  a                               ; FAB1 0A                   6613 LSLA
        ldx  #<(anim_set_tbl-80)             ; FAB2 A2 2C                6614 LDU #anim_set_tbl   ; per-set animation tables
        stx  rRU                             ; FAB4 86 05
        ldx  #>(anim_set_tbl-80)             ; FAB6 A2 CB
        stx  rRU+1                           ; FAB8 86 06
        tax                                  ; FABA AA                   6617 LDU A,U
        clc                                  ; FABB 18
        adc  #81                             ; FABC 69 51
        tay                                  ; FABE A8
        txa                                  ; FABF 8A
        tax                                  ; FAC0 AA
        lda  (rRU),y                         ; FAC1 B1 05
        sec                                  ; FAC3 38
        sbc  #80                             ; FAC4 E9 50
        sta  rT                              ; FAC6 85 09
        dey                                  ; FAC8 88
        lda  (rRU),y                         ; FAC9 B1 05
        sbc  #0                              ; FACB E9 00
        sta  rRU+1                           ; FACD 85 06
        lda  rT                              ; FACF A5 09
        sta  rRU                             ; FAD1 85 05
        sax                                  ; FAD3 22
        cmp  #$10                            ; FAD4 C9 10                6619 CMPA #$10   ; sets 8 and 9 are single sprites, sets below are 2 sprites, sets above are 4 sprites
        bne  loc_FADB                        ; FAD6 D0 03                661B BEQ start_anim_1sprite
        jmp  start_anim_1sprite              ; FAD8 4C AD FC
loc_FADB:
        cmp  #$12                            ; FADB C9 12                661D CMPA #$12
        bne  loc_FAE2                        ; FADD D0 03                661F BEQ start_anim_1sprite
        jmp  start_anim_1sprite              ; FADF 4C AD FC
loc_FAE2:
        beq  start_anim_2sprite              ; FAE2 F0 05                6621 BHI start_anim_4sprite
        bcc  start_anim_2sprite              ; FAE4 90 03
        jmp  start_anim_4sprite              ; FAE6 4C B6 FB

; ---- U = animation set table, B = animation number (2-sprite objects)
start_anim_2sprite:
        asl  rB                              ; FAE9 06 00                6623 LSLB
        tax                                  ; FAEB AA                   6624 LDD B,U
        lda  rB                              ; FAEC A5 00
        clc                                  ; FAEE 18
        adc  #81                             ; FAEF 69 51
        tay                                  ; FAF1 A8
        txa                                  ; FAF2 8A
        lda  (rRU),y                         ; FAF3 B1 05
        sta  rB                              ; FAF5 85 00
        dey                                  ; FAF7 88
        lda  (rRU),y                         ; FAF8 B1 05
        ldy  #74                             ; FAFA A0 4A                6626 STD <<-6,X
        sta  (rRX),y                         ; FAFC 91 01
        iny                                  ; FAFE C8
        tax                                  ; FAFF AA
        lda  rB                              ; FB00 A5 00
        sta  (rRX),y                         ; FB02 91 01
        sax                                  ; FB04 22
        ldy  #76                             ; FB05 A0 4C                6628 CLR <<-4,X
        tax                                  ; FB07 AA
        cla                                  ; FB08 62
        sta  (rRX),y                         ; FB09 91 01
        sax                                  ; FB0B 22

; ---- Per frame. Record: code, attribute, second code, delay; delay bit 7 = a new script pointer follows
step_anim_2sprite:
        ldy  #76                             ; FB0C A0 4C                662A LDB <<-4,X
        tax                                  ; FB0E AA
        lda  (rRX),y                         ; FB0F B1 01
        sta  rB                              ; FB11 85 00
        sax                                  ; FB13 22
        beq  loc_FB19                        ; FB14 F0 03                662C BNE loc_664B
        jmp  loc_FBAC                        ; FB16 4C AC FB
loc_FB19:
        ldy  #75                             ; FB19 A0 4B                662E LDY <<-6,X
        lda  (rRX),y                         ; FB1B B1 01
        sec                                  ; FB1D 38
        sbc  #80                             ; FB1E E9 50
        sta  rRY                             ; FB20 85 03
        dey                                  ; FB22 88
        lda  (rRX),y                         ; FB23 B1 01
        sbc  #0                              ; FB25 E9 00
        sta  rRY+1                           ; FB27 85 04
        jsr  anim_null2                      ; FB29 20 F8 E5             6631 LDD ,Y++
        ldy  #81                             ; FB2C A0 51
        lda  (rRY),y                         ; FB2E B1 03
        sta  rB                              ; FB30 85 00
        dey                                  ; FB32 88
        lda  (rRY),y                         ; FB33 B1 03
        tax                                  ; FB35 AA
        clc                                  ; FB36 18
        lda  rRY                             ; FB37 A5 03
        adc  #2                              ; FB39 69 02
        sta  rRY                             ; FB3B 85 03
        bcc  loc_FB41                        ; FB3D 90 02
        inc  rRY+1                           ; FB3F E6 04
loc_FB41:
        txa                                  ; FB41 8A
        ldy  #72                             ; FB42 A0 48                6633 STA <<-8,X
        sta  (rRX),y                         ; FB44 91 01
        ldy  #73                             ; FB46 A0 49                6635 STB <<-7,X
        lda  rB                              ; FB48 A5 00
        sta  (rRX),y                         ; FB4A 91 01
        ldy  #80                             ; FB4C A0 50                6637 LDA ,Y+
        lda  (rRY),y                         ; FB4E B1 03
        inc  rRY                             ; FB50 E6 03
        bne  loc_FB56                        ; FB52 D0 02
        inc  rRY+1                           ; FB54 E6 04
loc_FB56:
        ldy  #104                            ; FB56 A0 68                6639 STD <$18,X   ; second sprite is the next object slot ($20 bytes on)
        sta  (rRX),y                         ; FB58 91 01
        iny                                  ; FB5A C8
        tax                                  ; FB5B AA
        lda  rB                              ; FB5C A5 00
        sta  (rRX),y                         ; FB5E 91 01
        sax                                  ; FB60 22
        ldy  #80                             ; FB61 A0 50                663C LDB ,Y+
        tax                                  ; FB63 AA
        lda  (rRY),y                         ; FB64 B1 03
        sta  rB                              ; FB66 85 00
        sax                                  ; FB68 22
        inc  rRY                             ; FB69 E6 03
        bne  loc_FB6F                        ; FB6B D0 02
        inc  rRY+1                           ; FB6D E6 04
loc_FB6F:
        ldx  rB                              ; FB6F A6 00
        bpl  loc_FB91                        ; FB71 10 1E                663E BPL loc_6645
        ldy  #81                             ; FB73 A0 51                6640 LDY ,Y++
        tax                                  ; FB75 AA
        lda  (rRY),y                         ; FB76 B1 03
        sec                                  ; FB78 38
        sbc  #80                             ; FB79 E9 50
        sta  rT                              ; FB7B 85 09
        dey                                  ; FB7D 88
        lda  (rRY),y                         ; FB7E B1 03
        sbc  #0                              ; FB80 E9 00
        sta  rRY+1                           ; FB82 85 04
        lda  rT                              ; FB84 A5 09
        sta  rRY                             ; FB86 85 03
        sax                                  ; FB88 22
        tax                                  ; FB89 AA                   6643 ANDB #$7F
        lda  rB                              ; FB8A A5 00
        and  #$7F                            ; FB8C 29 7F
        sta  rB                              ; FB8E 85 00
        sax                                  ; FB90 22
loc_FB91:
        ldy  #76                             ; FB91 A0 4C                6645 STB <<-4,X
        tax                                  ; FB93 AA
        lda  rB                              ; FB94 A5 00
        sta  (rRX),y                         ; FB96 91 01
        sax                                  ; FB98 22
        ldy  #75                             ; FB99 A0 4B                6647 STY <<-6,X
        tax                                  ; FB9B AA
        clc                                  ; FB9C 18
        lda  rRY                             ; FB9D A5 03
        adc  #80                             ; FB9F 69 50
        sta  (rRX),y                         ; FBA1 91 01
        dey                                  ; FBA3 88
        lda  rRY+1                           ; FBA4 A5 04
        adc  #0                              ; FBA6 69 00
        sta  (rRX),y                         ; FBA8 91 01
        sax                                  ; FBAA 22
        rts                                  ; FBAB 60                   664A RTS
loc_FBAC:
        ldy  #76                             ; FBAC A0 4C                664B DEC <<-4,X
        tax                                  ; FBAE AA
        lda  (rRX),y                         ; FBAF B1 01
        dec  a                               ; FBB1 3A
        sta  (rRX),y                         ; FBB2 91 01
        sax                                  ; FBB4 22
        rts                                  ; FBB5 60                   664D RTS
start_anim_4sprite:
        asl  rB                              ; FBB6 06 00                664E LSLB
        tax                                  ; FBB8 AA                   664F LDD B,U
        lda  rB                              ; FBB9 A5 00
        clc                                  ; FBBB 18
        adc  #81                             ; FBBC 69 51
        tay                                  ; FBBE A8
        txa                                  ; FBBF 8A
        lda  (rRU),y                         ; FBC0 B1 05
        sta  rB                              ; FBC2 85 00
        dey                                  ; FBC4 88
        lda  (rRU),y                         ; FBC5 B1 05
        ldy  #74                             ; FBC7 A0 4A                6651 STD <<-6,X
        sta  (rRX),y                         ; FBC9 91 01
        iny                                  ; FBCB C8
        lda  rB                              ; FBCC A5 00
        sta  (rRX),y                         ; FBCE 91 01
        ldy  #76                             ; FBD0 A0 4C                6653 CLR <<-4,X
        cla                                  ; FBD2 62
        sta  (rRX),y                         ; FBD3 91 01

; ---- Per frame. Record: code, attribute, 3 more codes, delay; keeps the low nibble of the old attribute
step_anim_4sprite:
        ldy  #76                             ; FBD5 A0 4C                6655 LDB <<-4,X
        lda  (rRX),y                         ; FBD7 B1 01
        sta  rB                              ; FBD9 85 00
        beq  loc_FBE0                        ; FBDB F0 03                6657 BNE loc_668A
        jmp  loc_FCA5                        ; FBDD 4C A5 FC
loc_FBE0:
        ldy  #75                             ; FBE0 A0 4B                6659 LDY <<-6,X
        lda  (rRX),y                         ; FBE2 B1 01
        sec                                  ; FBE4 38
        sbc  #80                             ; FBE5 E9 50
        sta  rRY                             ; FBE7 85 03
        dey                                  ; FBE9 88
        lda  (rRX),y                         ; FBEA B1 01
        sbc  #0                              ; FBEC E9 00
        sta  rRY+1                           ; FBEE 85 04
        jsr  anim_null4                      ; FBF0 20 FE E5             665C LDD ,Y++
        ldy  #81                             ; FBF3 A0 51
        lda  (rRY),y                         ; FBF5 B1 03
        sta  rB                              ; FBF7 85 00
        dey                                  ; FBF9 88
        lda  (rRY),y                         ; FBFA B1 03
        tax                                  ; FBFC AA
        clc                                  ; FBFD 18
        lda  rRY                             ; FBFE A5 03
        adc  #2                              ; FC00 69 02
        sta  rRY                             ; FC02 85 03
        bcc  loc_FC08                        ; FC04 90 02
        inc  rRY+1                           ; FC06 E6 04
loc_FC08:
        txa                                  ; FC08 8A
        ldy  #72                             ; FC09 A0 48                665E STA <<-8,X
        sta  (rRX),y                         ; FC0B 91 01
        ldy  #73                             ; FC0D A0 49                6660 LDA <<-7,X
        lda  (rRX),y                         ; FC0F B1 01
        and  #$0F                            ; FC11 29 0F                6662 ANDA #$0F
        ldy  #73                             ; FC13 A0 49                6664 STA <<-7,X
        sta  (rRX),y                         ; FC15 91 01
        lda  rB                              ; FC17 A5 00                6666 ANDB #$F0
        and  #$F0                            ; FC19 29 F0
        sta  rB                              ; FC1B 85 00
        ldy  #73                             ; FC1D A0 49                6668 ORB <<-7,X
        lda  rB                              ; FC1F A5 00
        ora  (rRX),y                         ; FC21 11 01
        sta  rB                              ; FC23 85 00
        ldy  #73                             ; FC25 A0 49                666A STB <<-7,X
        lda  rB                              ; FC27 A5 00
        sta  (rRX),y                         ; FC29 91 01
        ldy  #80                             ; FC2B A0 50                666C LDA ,Y+
        lda  (rRY),y                         ; FC2D B1 03
        inc  rRY                             ; FC2F E6 03
        bne  loc_FC35                        ; FC31 D0 02
        inc  rRY+1                           ; FC33 E6 04
loc_FC35:
        ldy  #104                            ; FC35 A0 68                666E STD <$18,X
        sta  (rRX),y                         ; FC37 91 01
        iny                                  ; FC39 C8
        lda  rB                              ; FC3A A5 00
        sta  (rRX),y                         ; FC3C 91 01
        ldy  #80                             ; FC3E A0 50                6671 LDA ,Y+
        lda  (rRY),y                         ; FC40 B1 03
        inc  rRY                             ; FC42 E6 03
        bne  loc_FC48                        ; FC44 D0 02
        inc  rRY+1                           ; FC46 E6 04
loc_FC48:
        ldy  #136                            ; FC48 A0 88                6673 STD <$38,X
        sta  (rRX),y                         ; FC4A 91 01
        iny                                  ; FC4C C8
        lda  rB                              ; FC4D A5 00
        sta  (rRX),y                         ; FC4F 91 01
        ldy  #80                             ; FC51 A0 50                6676 LDA ,Y+
        lda  (rRY),y                         ; FC53 B1 03
        inc  rRY                             ; FC55 E6 03
        bne  loc_FC5B                        ; FC57 D0 02
        inc  rRY+1                           ; FC59 E6 04
loc_FC5B:
        ldy  #168                            ; FC5B A0 A8                6678 STD <$58,X
        sta  (rRX),y                         ; FC5D 91 01
        iny                                  ; FC5F C8
        lda  rB                              ; FC60 A5 00
        sta  (rRX),y                         ; FC62 91 01
        ldy  #80                             ; FC64 A0 50                667B LDB ,Y+
        lda  (rRY),y                         ; FC66 B1 03
        sta  rB                              ; FC68 85 00
        inc  rRY                             ; FC6A E6 03
        bne  loc_FC70                        ; FC6C D0 02
        inc  rRY+1                           ; FC6E E6 04
loc_FC70:
        ldx  rB                              ; FC70 A6 00
        bpl  loc_FC8E                        ; FC72 10 1A                667D BPL loc_6684
        ldy  #81                             ; FC74 A0 51                667F LDY ,Y++
        lda  (rRY),y                         ; FC76 B1 03
        sec                                  ; FC78 38
        sbc  #80                             ; FC79 E9 50
        sta  rT                              ; FC7B 85 09
        dey                                  ; FC7D 88
        lda  (rRY),y                         ; FC7E B1 03
        sbc  #0                              ; FC80 E9 00
        sta  rRY+1                           ; FC82 85 04
        lda  rT                              ; FC84 A5 09
        sta  rRY                             ; FC86 85 03
        lda  rB                              ; FC88 A5 00                6682 ANDB #$7F
        and  #$7F                            ; FC8A 29 7F
        sta  rB                              ; FC8C 85 00
loc_FC8E:
        ldy  #76                             ; FC8E A0 4C                6684 STB <<-4,X
        lda  rB                              ; FC90 A5 00
        sta  (rRX),y                         ; FC92 91 01
        ldy  #75                             ; FC94 A0 4B                6686 STY <<-6,X
        clc                                  ; FC96 18
        lda  rRY                             ; FC97 A5 03
        adc  #80                             ; FC99 69 50
        sta  (rRX),y                         ; FC9B 91 01
        dey                                  ; FC9D 88
        lda  rRY+1                           ; FC9E A5 04
        adc  #0                              ; FCA0 69 00
        sta  (rRX),y                         ; FCA2 91 01
        rts                                  ; FCA4 60                   6689 RTS
loc_FCA5:
        ldy  #76                             ; FCA5 A0 4C                668A DEC <<-4,X
        lda  (rRX),y                         ; FCA7 B1 01
        dec  a                               ; FCA9 3A
        sta  (rRX),y                         ; FCAA 91 01
        rts                                  ; FCAC 60                   668C RTS
start_anim_1sprite:
        asl  rB                              ; FCAD 06 00                668D LSLB
        tax                                  ; FCAF AA                   668E LDD B,U
        lda  rB                              ; FCB0 A5 00
        clc                                  ; FCB2 18
        adc  #81                             ; FCB3 69 51
        tay                                  ; FCB5 A8
        txa                                  ; FCB6 8A
        lda  (rRU),y                         ; FCB7 B1 05
        sta  rB                              ; FCB9 85 00
        dey                                  ; FCBB 88
        lda  (rRU),y                         ; FCBC B1 05
        ldy  #74                             ; FCBE A0 4A                6690 STD <<-6,X
        sta  (rRX),y                         ; FCC0 91 01
        iny                                  ; FCC2 C8
        lda  rB                              ; FCC3 A5 00
        sta  (rRX),y                         ; FCC5 91 01
        ldy  #76                             ; FCC7 A0 4C                6692 CLR <<-4,X
        cla                                  ; FCC9 62
        sta  (rRX),y                         ; FCCA 91 01

; ---- Per frame. Record: code, attribute, delay
step_anim_1sprite:
        ldy  #76                             ; FCCC A0 4C                6694 LDB <<-4,X
        lda  (rRX),y                         ; FCCE B1 01
        sta  rB                              ; FCD0 85 00
        bne  loc_FD48                        ; FCD2 D0 74                6696 BNE loc_66B0
        ldy  #75                             ; FCD4 A0 4B                6698 LDY <<-6,X
        lda  (rRX),y                         ; FCD6 B1 01
        sec                                  ; FCD8 38
        sbc  #80                             ; FCD9 E9 50
        sta  rRY                             ; FCDB 85 03
        dey                                  ; FCDD 88
        lda  (rRX),y                         ; FCDE B1 01
        sbc  #0                              ; FCE0 E9 00
        sta  rRY+1                           ; FCE2 85 04
        jsr  anim_null1                      ; FCE4 20 F2 E5             669B LDD ,Y++
        ldy  #81                             ; FCE7 A0 51
        lda  (rRY),y                         ; FCE9 B1 03
        sta  rB                              ; FCEB 85 00
        dey                                  ; FCED 88
        lda  (rRY),y                         ; FCEE B1 03
        tax                                  ; FCF0 AA
        clc                                  ; FCF1 18
        lda  rRY                             ; FCF2 A5 03
        adc  #2                              ; FCF4 69 02
        sta  rRY                             ; FCF6 85 03
        bcc  loc_FCFC                        ; FCF8 90 02
        inc  rRY+1                           ; FCFA E6 04
loc_FCFC:
        txa                                  ; FCFC 8A
        ldy  #72                             ; FCFD A0 48                669D STA <<-8,X
        sta  (rRX),y                         ; FCFF 91 01
        ldy  #73                             ; FD01 A0 49                669F STB <<-7,X
        lda  rB                              ; FD03 A5 00
        sta  (rRX),y                         ; FD05 91 01
        ldy  #80                             ; FD07 A0 50                66A1 LDB ,Y+
        lda  (rRY),y                         ; FD09 B1 03
        sta  rB                              ; FD0B 85 00
        inc  rRY                             ; FD0D E6 03
        bne  loc_FD13                        ; FD0F D0 02
        inc  rRY+1                           ; FD11 E6 04
loc_FD13:
        ldx  rB                              ; FD13 A6 00
        bpl  loc_FD31                        ; FD15 10 1A                66A3 BPL loc_66AA
        ldy  #81                             ; FD17 A0 51                66A5 LDY ,Y++
        lda  (rRY),y                         ; FD19 B1 03
        sec                                  ; FD1B 38
        sbc  #80                             ; FD1C E9 50
        sta  rT                              ; FD1E 85 09
        dey                                  ; FD20 88
        lda  (rRY),y                         ; FD21 B1 03
        sbc  #0                              ; FD23 E9 00
        sta  rRY+1                           ; FD25 85 04
        lda  rT                              ; FD27 A5 09
        sta  rRY                             ; FD29 85 03
        lda  rB                              ; FD2B A5 00                66A8 ANDB #$7F
        and  #$7F                            ; FD2D 29 7F
        sta  rB                              ; FD2F 85 00
loc_FD31:
        ldy  #76                             ; FD31 A0 4C                66AA STB <<-4,X
        lda  rB                              ; FD33 A5 00
        sta  (rRX),y                         ; FD35 91 01
        ldy  #75                             ; FD37 A0 4B                66AC STY <<-6,X
        clc                                  ; FD39 18
        lda  rRY                             ; FD3A A5 03
        adc  #80                             ; FD3C 69 50
        sta  (rRX),y                         ; FD3E 91 01
        dey                                  ; FD40 88
        lda  rRY+1                           ; FD41 A5 04
        adc  #0                              ; FD43 69 00
        sta  (rRX),y                         ; FD45 91 01
        rts                                  ; FD47 60                   66AF RTS
loc_FD48:
        ldy  #76                             ; FD48 A0 4C                66B0 DEC <<-4,X
        lda  (rRX),y                         ; FD4A B1 01
        dec  a                               ; FD4C 3A
        sta  (rRX),y                         ; FD4D 91 01
        rts                                  ; FD4F 60                   66B2 RTS

; ---- U = record (video address, ASCII text ending in '?'): draw with colour $80, tile = ASCII - $30
print_hidden_message:
        ldy  #81                             ; FD50 A0 51                66B3 LDX ,U++
        lda  (rRU),y                         ; FD52 B1 05
        sec                                  ; FD54 38
        sbc  #80                             ; FD55 E9 50
        sta  rT                              ; FD57 85 09
        dey                                  ; FD59 88
        lda  (rRU),y                         ; FD5A B1 05
        sbc  #0                              ; FD5C E9 00
        sta  rRX+1                           ; FD5E 85 02
        lda  rT                              ; FD60 A5 09
        sta  rRX                             ; FD62 85 01
        tax                                  ; FD64 AA
        clc                                  ; FD65 18
        lda  rRU                             ; FD66 A5 05
        adc  #2                              ; FD68 69 02
        sta  rRU                             ; FD6A 85 05
        bcc  loc_FD70                        ; FD6C 90 02
        inc  rRU+1                           ; FD6E E6 06
loc_FD70:
        txa                                  ; FD70 8A
        ldx  #$80                            ; FD71 A2 80                66B5 LDB #$80
        stx  rB                              ; FD73 86 00
loc_FD75:
        ldy  #80                             ; FD75 A0 50                66B7 LDA ,U+
        lda  (rRU),y                         ; FD77 B1 05
        inc  rRU                             ; FD79 E6 05
        bne  loc_FD7F                        ; FD7B D0 02
        inc  rRU+1                           ; FD7D E6 06
loc_FD7F:
        cmp  #$3F                            ; FD7F C9 3F                66B9 CMPA #$3F
        beq  loc_FDA5                        ; FD81 F0 22                66BB BEQ loc_66CA
        sec                                  ; FD83 38                   66BD SUBA #$30
        sbc  #$30                            ; FD84 E9 30
        ldy  #80                             ; FD86 A0 50                66BF STA ,X
        jsr  vputX                           ; FD88 20 F6 E4
        ldy  #80                             ; FD8B A0 50                66C1 STB >-$400,X
        tax                                  ; FD8D AA
        lda  rB                              ; FD8E A5 00
        phx                                  ; FD90 DA
        jsr  vput4X                          ; FD91 20 29 E5
        plx                                  ; FD94 FA
        sax                                  ; FD95 22
        tax                                  ; FD96 AA                   66C5 LEAX <-$20,X
        sec                                  ; FD97 38
        lda  rRX                             ; FD98 A5 01
        sbc  #32                             ; FD9A E9 20
        sta  rRX                             ; FD9C 85 01
        bcs  loc_FDA2                        ; FD9E B0 02
        dec  rRX+1                           ; FDA0 C6 02
loc_FDA2:
        txa                                  ; FDA2 8A
        bra  loc_FD75                        ; FDA3 80 D0                66C8 BRA loc_66B7
loc_FDA5:
        rts                                  ; FDA5 60                   66CA RTS
