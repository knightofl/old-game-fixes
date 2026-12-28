* screen_tasks - starts at $6EAE

* ---- Task 0: blank the playfield with attribute B, reset scroll, redraw the score header
task_clear_screen
        LDX    #scroll_row_vram_tbl     ; 6EAE 8ebdda
        LDA    <camera_x_lo             ; 6EB1 96d1
        LSRA                            ; 6EB3 44
        LSRA                            ; 6EB4 44
        ANDA   #$FE                     ; 6EB5 84fe
        LDX    A,X                      ; 6EB7 ae86
        LEAX   <<-4,X                   ; 6EB9 301c
        LDA    #$20                     ; 6EBB 8620
        STA    <task_tmp_6D             ; 6EBD 976d
loc_6EBF
        LDA    #$20                     ; 6EBF 8620
        STA    <task_tmp_6C             ; 6EC1 976c
        LDA    #$10                     ; 6EC3 8610
loc_6EC5
        STB    >-$400,X                 ; 6EC5 e789fc00
        STA    ,X+                      ; 6EC9 a780
        CMPX   #$4000                   ; 6ECB 8c4000
        BNE    loc_6ED3                 ; 6ECE 2603
        LDX    #VIDEORAM                ; 6ED0 8e3c00
loc_6ED3
        DEC    <task_tmp_6C             ; 6ED3 0a6c
        BNE    loc_6EC5                 ; 6ED5 26ee
        DEC    <task_tmp_6D             ; 6ED7 0a6d
        BNE    loc_6EBF                 ; 6ED9 26e4
        LDD    #$38FF                   ; 6EDB cc38ff  reset view and scroll
        STA    <camera_x_lo             ; 6EDE 97d1
        STB    <scroll_y                ; 6EE0 d7d4
        STB    IO_SCROLL                ; 6EE2 f72000
        LDA    <game_active             ; 6EE5 961e
        BNE    loc_6EF3                 ; 6EE7 260a
        LDA    <attract_state           ; 6EE9 9605  no score header on attract screens 1 and 4
        CMPA   #$01                     ; 6EEB 8101
        BEQ    loc_6F48                 ; 6EED 2759
        CMPA   #$04                     ; 6EEF 8104
        BEQ    loc_6F48                 ; 6EF1 2755
loc_6EF3
        LDB    #$00                     ; 6EF3 c600  "1P" and player 1 score
        LDY    #msg_score_headers       ; 6EF5 108ebe63
        LDX    #vram_3FA0               ; 6EF9 8e3fa0
        BSR    print_string_attr_b      ; 6EFC 8d4d
        LDB    #$00                     ; 6EFE c600
        LDU    #score                   ; 6F00 ce2a81
        TST    <cur_player              ; 6F03 0d1c
        BEQ    loc_6F0A                 ; 6F05 2703
        LDU    #other_player_score      ; 6F07 ce2bc9
loc_6F0A
        LDX    #vram_3F60               ; 6F0A 8e3f60
        JSR    draw_score_6digits       ; 6F0D bd7031
        LDB    #$00                     ; 6F10 c600
        LDX    #vram_3E60               ; 6F12 8e3e60  "HI" and hi_score
        BSR    print_string_attr_b      ; 6F15 8d34
        LDB    #$00                     ; 6F17 c600
        LDU    #hi_score                ; 6F19 ce2af0
        LDX    #vram_3E20               ; 6F1C 8e3e20
        JSR    draw_score_6digits       ; 6F1F bd7031
        TST    <game_active             ; 6F22 0d1e
        BEQ    loc_6F2A                 ; 6F24 2704
        LDA    <two_player_game         ; 6F26 961d
        STA    <show_2p_score           ; 6F28 976b
loc_6F2A
        TST    <show_2p_score           ; 6F2A 0d6b
        BEQ    loc_6F48                 ; 6F2C 271a
        LDB    #$00                     ; 6F2E c600  "2P" and player 2 score
        LDX    #vram_3D20               ; 6F30 8e3d20
        JSR    print_string_attr_b      ; 6F33 bd6f4b
        LDB    #$00                     ; 6F36 c600
        LDU    #score                   ; 6F38 ce2a81
        TST    <cur_player              ; 6F3B 0d1c
        BNE    loc_6F42                 ; 6F3D 2603
        LDU    #other_player_score      ; 6F3F ce2bc9
loc_6F42
        LDX    #vram_3CE0               ; 6F42 8e3ce0
        JSR    draw_score_6digits       ; 6F45 bd7031
loc_6F48
        CLR    <screen_busy             ; 6F48 0f6a  screen is ready
        RTS                             ; 6F4A 39

* ---- Print ASCII string at Y ('?' ends) to X with attribute B
print_string_attr_b
        LDA    ,Y+                      ; 6F4B a6a0
        CMPA   #$3F                     ; 6F4D 813f
        BEQ    loc_6F5E                 ; 6F4F 270d
        SUBA   #$30                     ; 6F51 8030
        STA    ,X                       ; 6F53 a784
        STB    >-$400,X                 ; 6F55 e789fc00
        LEAX   <-$20,X                  ; 6F59 3088e0
        BRA    print_string_attr_b      ; 6F5C 20ed
loc_6F5E
        RTS                             ; 6F5E 39

* ---- Task 1: print string B of table $BE6C. Bit 7 = erase, bit 6 = only remember it
task_print_string
        LSLB                            ; 6F5F 58
        BCS    erase_string             ; 6F60 252f
        BMI    defer_string             ; 6F62 2b50
        ANDB   #$7F                     ; 6F64 c47f
        LDX    #msg_ptr_tbl             ; 6F66 8ebe6c
        LDU    B,X                      ; 6F69 ee85
        LDA    <text_attr               ; 6F6B 9660
loc_6F6D
        LDX    ,U++                     ; 6F6D aec1

* ---- A = attribute, X = video address, U = text: 0 skips a cell, '/' starts a new record, '?' ends
print_string_body
        LDB    ,U+                      ; 6F6F e6c0
        BEQ    loc_6F83                 ; 6F71 2710
        CMPB   #$3F                     ; 6F73 c13f
        BEQ    loc_6FB3                 ; 6F75 273c
        CMPB   #$2F                     ; 6F77 c12f
        BEQ    loc_6F6D                 ; 6F79 27f2
        SUBB   #$30                     ; 6F7B c030
        STA    >-$400,X                 ; 6F7D a789fc00
        STB    ,X                       ; 6F81 e784
loc_6F83
        LEAX   <-$20,X                  ; 6F83 3088e0
        CMPX   #$3C00                   ; 6F86 8c3c00  wrap inside video RAM
        BCC    print_string_body        ; 6F89 24e4
        LEAX   >$400,X                  ; 6F8B 30890400
        BRA    print_string_body        ; 6F8F 20de
erase_string
        LDX    #msg_ptr_tbl             ; 6F91 8ebe6c
        LDU    B,X                      ; 6F94 ee85
        LDA    <text_attr               ; 6F96 9660
loc_6F98
        LDX    ,U++                     ; 6F98 aec1
loc_6F9A
        LDB    ,U+                      ; 6F9A e6c0
        BEQ    loc_6FAE                 ; 6F9C 2710
        CMPB   #$3F                     ; 6F9E c13f
        BEQ    loc_6FB3                 ; 6FA0 2711
        CMPB   #$2F                     ; 6FA2 c12f
        BEQ    loc_6F98                 ; 6FA4 27f2
        LDB    #$10                     ; 6FA6 c610
        STB    ,X                       ; 6FA8 e784
        STA    >-$400,X                 ; 6FAA a789fc00
loc_6FAE
        LEAX   <-$20,X                  ; 6FAE 3088e0
        BRA    loc_6F9A                 ; 6FB1 20e7
loc_6FB3
        RTS                             ; 6FB3 39
defer_string
        LDA    #$01                     ; 6FB4 8601
        STA    <pending_text_flag       ; 6FB6 9769  no reader of these three variables found in the listing
        LDX    #msg_ptr_tbl             ; 6FB8 8ebe6c
        ANDB   #$7F                     ; 6FBB c47f
        LDU    B,X                      ; 6FBD ee85
        LDX    ,U++                     ; 6FBF aec1
        STX    <pending_text_vram       ; 6FC1 9f66
        STU    <pending_text_ptr        ; 6FC3 df64
        RTS                             ; 6FC5 39

* ---- Task 2
task_set_text_attr
        STB    <text_attr               ; 6FC6 d760
        RTS                             ; 6FC8 39

* ---- Task 3
task_set_digit_attr
        STB    <digit_attr              ; 6FC9 d761
        RTS                             ; 6FCB 39

* ---- Task 4: add points entry B of table $BF83 to the score, update hi_score, redraw
task_add_score
        LDA    <game_active             ; 6FCC 961e
        BEQ    loc_7030                 ; 6FCE 2760
        LSLB                            ; 6FD0 58
        LDY    #score_value_ptr_tbl     ; 6FD1 108ebf83  entry 0 points at variable_points in RAM, the rest at ROM values
        LDX    #stage_timer             ; 6FD5 8e2a85
        LDY    B,Y                      ; 6FD8 10aea5
        LDA    ,-X                      ; 6FDB a682
        ADDA   ,-Y                      ; 6FDD aba2
        DAA                             ; 6FDF 19
        STA    ,X                       ; 6FE0 a784
        LDA    ,-X                      ; 6FE2 a682
        ADCA   ,-Y                      ; 6FE4 a9a2
        DAA                             ; 6FE6 19
        STA    ,X                       ; 6FE7 a784
        LDA    ,-X                      ; 6FE9 a682
        ADCA   ,-Y                      ; 6FEB a9a2
        DAA                             ; 6FED 19
        STA    ,X                       ; 6FEE a784
        LDA    ,-X                      ; 6FF0 a682
        ADCA   ,-Y                      ; 6FF2 a9a2
        DAA                             ; 6FF4 19
        STA    ,X                       ; 6FF5 a784
        LDD    ,X                       ; 6FF7 ec84
        CMPD   <hi_score                ; 6FF9 1093f0  new high score?
        BHI    loc_7007                 ; 6FFC 2209
        BCS    loc_701C                 ; 6FFE 251c
        LDD    <<2,X                    ; 7000 ec02
        CMPD   <hi_score_2              ; 7002 1093f2
        BCS    loc_701C                 ; 7005 2515
loc_7007
        LDU    #hi_score                ; 7007 ce2af0
        LDD    ,X                       ; 700A ec84
        STD    ,U                       ; 700C edc4
        LDD    <<2,X                    ; 700E ec02
        STD    <<2,U                    ; 7010 ed42
        LDB    #$00                     ; 7012 c600
        LDU    #hi_score                ; 7014 ce2af0
        LDX    #vram_3E20               ; 7017 8e3e20
        BSR    draw_score_6digits       ; 701A 8d15
loc_701C
        LDX    #vram_3F60               ; 701C 8e3f60
        LDU    #score                   ; 701F ce2a81
        LDB    #$00                     ; 7022 c600
        TST    <cur_player              ; 7024 0d1c
        BEQ    loc_702D                 ; 7026 2705
        LDX    #vram_3CE0               ; 7028 8e3ce0
        LDB    #$00                     ; 702B c600
loc_702D
        JMP    draw_score_6digits       ; 702D 7e7031
loc_7030
        RTS                             ; 7030 39

* ---- U = 4 BCD bytes, X = video, B = attribute: low 6 digits, leading zeros skipped
draw_score_6digits
        TST    ,U                       ; 7031 6dc4
        BNE    loc_709E                 ; 7033 2669
        BRA    loc_7050                 ; 7035 2019

* ---- Same as draw_score_6digits for all 8 digits, blanking leading zeros with tile $10
draw_bcd_8digits
        LDA    ,U                       ; 7037 a6c4
        LSRA                            ; 7039 44
        LSRA                            ; 703A 44
        LSRA                            ; 703B 44
        LSRA                            ; 703C 44
        ANDA   #$0F                     ; 703D 840f
        BNE    loc_708E                 ; 703F 264d
        LDA    #$10                     ; 7041 8610
        LBSR   put_digit                ; 7043 170086
        LDA    ,U                       ; 7046 a6c4
        ANDA   #$0F                     ; 7048 840f
        BNE    loc_7098                 ; 704A 264c
        LDA    #$10                     ; 704C 8610
        BSR    put_digit                ; 704E 8d7c
loc_7050
        LDA    <<1,U                    ; 7050 a641
        LSRA                            ; 7052 44
        LSRA                            ; 7053 44
        LSRA                            ; 7054 44
        LSRA                            ; 7055 44
        ANDA   #$0F                     ; 7056 840f
        BNE    loc_709E                 ; 7058 2644
        LDA    #$10                     ; 705A 8610
        BSR    put_digit                ; 705C 8d6e
        LDA    <<1,U                    ; 705E a641
        ANDA   #$0F                     ; 7060 840f
        BNE    loc_70A8                 ; 7062 2644
        LDA    #$10                     ; 7064 8610
        BSR    put_digit                ; 7066 8d64
        LDA    <<2,U                    ; 7068 a642
        LSRA                            ; 706A 44
        LSRA                            ; 706B 44
        LSRA                            ; 706C 44
        LSRA                            ; 706D 44
        ANDA   #$0F                     ; 706E 840f
        BNE    loc_70AE                 ; 7070 263c
        LDA    #$10                     ; 7072 8610
        BSR    put_digit                ; 7074 8d56
        LDA    <<2,U                    ; 7076 a642
        ANDA   #$0F                     ; 7078 840f
        BNE    loc_70B8                 ; 707A 263c
        LDA    #$10                     ; 707C 8610
        BSR    put_digit                ; 707E 8d4c
        LDA    <<3,U                    ; 7080 a643
        LSRA                            ; 7082 44
        LSRA                            ; 7083 44
        LSRA                            ; 7084 44
        LSRA                            ; 7085 44
        ANDA   #$0F                     ; 7086 840f
        BNE    loc_70BE                 ; 7088 2634
        LDA    #$10                     ; 708A 8610
        BRA    loc_70C6                 ; 708C 2038
loc_708E
        LDA    ,U                       ; 708E a6c4
        LSRA                            ; 7090 44
        LSRA                            ; 7091 44
        LSRA                            ; 7092 44
        LSRA                            ; 7093 44
        ANDA   #$0F                     ; 7094 840f
        BSR    put_digit                ; 7096 8d34
loc_7098
        LDA    ,U                       ; 7098 a6c4
        ANDA   #$0F                     ; 709A 840f
        BSR    put_digit                ; 709C 8d2e
loc_709E
        LDA    <<1,U                    ; 709E a641
        LSRA                            ; 70A0 44
        LSRA                            ; 70A1 44
        LSRA                            ; 70A2 44
        LSRA                            ; 70A3 44
        ANDA   #$0F                     ; 70A4 840f
        BSR    put_digit                ; 70A6 8d24
loc_70A8
        LDA    <<1,U                    ; 70A8 a641
        ANDA   #$0F                     ; 70AA 840f
        BSR    put_digit                ; 70AC 8d1e
loc_70AE
        LDA    <<2,U                    ; 70AE a642
        LSRA                            ; 70B0 44
        LSRA                            ; 70B1 44
        LSRA                            ; 70B2 44
        LSRA                            ; 70B3 44
        ANDA   #$0F                     ; 70B4 840f
        BSR    put_digit                ; 70B6 8d14
loc_70B8
        LDA    <<2,U                    ; 70B8 a642
        ANDA   #$0F                     ; 70BA 840f
        BSR    put_digit                ; 70BC 8d0e
loc_70BE
        LDA    <<3,U                    ; 70BE a643
        LSRA                            ; 70C0 44
        LSRA                            ; 70C1 44
        LSRA                            ; 70C2 44
        LSRA                            ; 70C3 44
        ANDA   #$0F                     ; 70C4 840f
loc_70C6
        BSR    put_digit                ; 70C6 8d04
        LDA    <<3,U                    ; 70C8 a643
        ANDA   #$0F                     ; 70CA 840f

* ---- Write tile A, attribute B, advance one character cell (X - $20)
put_digit
        STB    >-$400,X                 ; 70CC e789fc00
        STA    ,X                       ; 70D0 a784
        LEAX   <-$20,X                  ; 70D2 3088e0
        RTS                             ; 70D5 39

* ---- Task 5: B = 0 all, 1 player in turn, 2 other player (4th table entry $70F5 = hi score)
task_reset_score
        LSLB                            ; 70D6 58
        LDY    #score_clear_tbl         ; 70D7 108ebfc7
        JMP    [B,Y]                    ; 70DB 6eb5

reset_current_score
        LDX    #score                   ; 70DD 8e2a81
        TST    <cur_player              ; 70E0 0d1c
        BEQ    loc_70E7                 ; 70E2 2703
        LDX    #other_score_end         ; 70E4 8e2bcc  original slip, harmless (block is re-initialised right after): $2BCC is 3 bytes past the swapped score copy at other_player_score
loc_70E7
        BRA    clear_4_bytes            ; 70E7 2017

reset_other_score
        LDX    #other_score_end         ; 70E9 8e2bcc
        TST    <cur_player              ; 70EC 0d1c
        BEQ    loc_70F3                 ; 70EE 2703
        LDX    #score                   ; 70F0 8e2a81
loc_70F3
        BRA    clear_4_bytes            ; 70F3 200b

reset_hi_score
        LDX    #hi_score                ; 70F5 8e2af0
        BRA    clear_4_bytes            ; 70F8 2006

reset_all_scores
        BSR    reset_current_score      ; 70FA 8de1
        BSR    reset_other_score        ; 70FC 8deb
        BRA    reset_hi_score           ; 70FE 20f5
clear_4_bytes
        CLR    ,X+                      ; 7100 6f80
        CLR    ,X+                      ; 7102 6f80
        CLR    ,X+                      ; 7104 6f80
        CLR    ,X                       ; 7106 6f84
        RTS                             ; 7108 39

* ---- Task 6: B = 0 all scores, 1 player 1, 2 player 2, 3 hi score
task_draw_score
        TSTB                            ; 7109 5d
        BEQ    loc_7114                 ; 710A 2708
        CMPB   #$02                     ; 710C c102
        BCS    loc_7142                 ; 710E 2532
        BEQ    loc_7155                 ; 7110 2743
        BRA    loc_7136                 ; 7112 2022
loc_7114
        LDU    #score                   ; 7114 ce2a81
        TST    <cur_player              ; 7117 0d1c
        BEQ    loc_711E                 ; 7119 2703
        LDU    #other_score_end         ; 711B ce2bcc  same slip as at $70E4; task 6 is never posted, so this never shows
loc_711E
        LDX    #vram_3F60               ; 711E 8e3f60
        LDB    <digit_attr              ; 7121 d661
        LBSR   draw_bcd_8digits         ; 7123 17ff11
        LDU    #score                   ; 7126 ce2a81
        TST    <cur_player              ; 7129 0d1c
        BNE    loc_7130                 ; 712B 2603
        LDU    #other_score_end         ; 712D ce2bcc
loc_7130
        LDX    #vram_3CE0               ; 7130 8e3ce0
        LBSR   draw_bcd_8digits         ; 7133 17ff01
loc_7136
        LDU    #hi_score                ; 7136 ce2af0
        LDX    #vram_3E20               ; 7139 8e3e20
        LDB    <digit_attr              ; 713C d661
        JSR    draw_bcd_8digits         ; 713E bd7037
        RTS                             ; 7141 39
loc_7142
        LDU    #score                   ; 7142 ce2a81
        TST    <cur_player              ; 7145 0d1c
        BEQ    loc_714C                 ; 7147 2703
        LDU    #other_score_end         ; 7149 ce2bcc
loc_714C
        LDX    #vram_3F60               ; 714C 8e3f60
        LDB    <digit_attr              ; 714F d661
        JSR    draw_bcd_8digits         ; 7151 bd7037
        RTS                             ; 7154 39
loc_7155
        LDU    #score                   ; 7155 ce2a81
        TST    <cur_player              ; 7158 0d1c
        BNE    loc_715F                 ; 715A 2603
        LDU    #other_score_end         ; 715C ce2bcc
loc_715F
        LDX    #vram_3CE0               ; 715F 8e3ce0
        LDB    <digit_attr              ; 7162 d661
        JSR    draw_bcd_8digits         ; 7164 bd7037
        RTS                             ; 7167 39

* ---- D = binary value. Returns with 6 decimal digit bytes left on the stack (caller pops them)
bin16_to_digits
        PSHS   B,A                      ; 7168 3406
        CLRA                            ; 716A 4f
        CLRB                            ; 716B 5f
        LEAS   <<-6,S                   ; 716C 327a
        STD    ,S                       ; 716E ede4
        STD    <<2,S                    ; 7170 ed62
loc_7172
        LSR    <<6,S                    ; 7172 6466  for each set bit add that power of two in BCD
        ROR    <<7,S                    ; 7174 6667
        BCC    loc_717A                 ; 7176 2402
        BSR    bcd_add_power_of_two     ; 7178 8d26
loc_717A
        INC    ,S                       ; 717A 6ce4
        LDB    ,S                       ; 717C e6e4
        CMPB   #$0F                     ; 717E c10f
        BLS    loc_7172                 ; 7180 23f0
        LEAS   <<1,S                    ; 7182 3261
        LDY    <<7,S                    ; 7184 10ae67
        LEAU   <<3,S                    ; 7187 3363
        LDB    #$03                     ; 7189 c603
loc_718B
        LDA    ,S                       ; 718B a6e4
        LSRA                            ; 718D 44
        LSRA                            ; 718E 44
        LSRA                            ; 718F 44
        LSRA                            ; 7190 44
        ANDA   #$0F                     ; 7191 840f
        STA    ,U+                      ; 7193 a7c0
        LDA    ,S+                      ; 7195 a6e0
        ANDA   #$0F                     ; 7197 840f
        STA    ,U+                      ; 7199 a7c0
        DECB                            ; 719B 5a
        BNE    loc_718B                 ; 719C 26ed
        JMP    ,Y                       ; 719E 6ea4

* ---- Add the 3-byte BCD entry of table $BFCF for the bit number on the stack
bcd_add_power_of_two
        LEAU   <<6,S                    ; 71A0 3366
        LDB    <<2,S                    ; 71A2 e662
        LSLB                            ; 71A4 58
        ADDB   <<2,S                    ; 71A5 eb62
        LEAY   >bcd_pow2_tbl,PCR        ; 71A7 318d4e24
        LEAY   B,Y                      ; 71AB 31a5
        LEAY   <<3,Y                    ; 71AD 3123
        LDB    #$03                     ; 71AF c603
        CLRA                            ; 71B1 4f
loc_71B2
        LDA    ,-Y                      ; 71B2 a6a2
        ADCA   ,-U                      ; 71B4 a9c2
        DAA                             ; 71B6 19
        STA    ,U                       ; 71B7 a7c4
        DECB                            ; 71B9 5a
        BNE    loc_71B2                 ; 71BA 26f6
        RTS                             ; 71BC 39

* ---- D = value, X = video: up to 6 digits with digit_attr, leading zeros suppressed
draw_number
        JSR    bin16_to_digits          ; 71BD bd7168
        LDB    #$10                     ; 71C0 c610
        STB    ,X                       ; 71C2 e784
        STB    <-$20,X                  ; 71C4 e788e0
        STB    <-$40,X                  ; 71C7 e788c0
        STB    <-$60,X                  ; 71CA e788a0
        STB    <-$80,X                  ; 71CD e78880
        STB    >-$A0,X                  ; 71D0 e789ff60
        LDA    <digit_attr              ; 71D4 9661
        STA    >-$400,X                 ; 71D6 a789fc00
        STA    >-$420,X                 ; 71DA a789fbe0
        STA    >-$440,X                 ; 71DE a789fbc0
        STA    >-$460,X                 ; 71E2 a789fba0
        STA    >-$480,X                 ; 71E6 a789fb80
        STA    >-$4A0,X                 ; 71EA a789fb60
        LDB    #$06                     ; 71EE c606
loc_71F0
        LDA    ,S                       ; 71F0 a6e4
        BNE    loc_71FC                 ; 71F2 2608
        LEAS   <<1,S                    ; 71F4 3261
        DECB                            ; 71F6 5a
        BNE    loc_71F0                 ; 71F7 26f7
        STA    ,X                       ; 71F9 a784
        RTS                             ; 71FB 39
loc_71FC
        LDA    ,S+                      ; 71FC a6e0
        STA    ,X                       ; 71FE a784
        LEAX   <-$20,X                  ; 7200 3088e0
        DECB                            ; 7203 5a
        BNE    loc_71FC                 ; 7204 26f6
        RTS                             ; 7206 39

* ---- String B of table $BFFF (video address, attribute, text); B bit 7 = erase
print_attr_string
        LDX    #cmsg_ptr_tbl            ; 7207 8ebfff
        LSLB                            ; 720A 58
        BCS    loc_722D                 ; 720B 2520
        LDU    B,X                      ; 720D ee85
loc_720F
        LDX    ,U++                     ; 720F aec1
        LDB    ,U+                      ; 7211 e6c0
loc_7213
        LDA    ,U+                      ; 7213 a6c0
        BEQ    loc_7227                 ; 7215 2710
        CMPA   #$3F                     ; 7217 813f
        BEQ    loc_722C                 ; 7219 2711
        CMPA   #$2F                     ; 721B 812f
        BEQ    loc_720F                 ; 721D 27f0
        SUBA   #$30                     ; 721F 8030
        STA    ,X                       ; 7221 a784
        STB    >-$400,X                 ; 7223 e789fc00
loc_7227
        LEAX   <-$20,X                  ; 7227 3088e0
        BRA    loc_7213                 ; 722A 20e7
loc_722C
        RTS                             ; 722C 39
loc_722D
        LDU    B,X                      ; 722D ee85
loc_722F
        LDX    ,U++                     ; 722F aec1
        LDB    ,U+                      ; 7231 e6c0
loc_7233
        LDA    ,U+                      ; 7233 a6c0
        BEQ    loc_7247                 ; 7235 2710
        CMPA   #$3F                     ; 7237 813f
        BEQ    loc_722C                 ; 7239 27f1
        CMPA   #$2F                     ; 723B 812f
        BEQ    loc_722F                 ; 723D 27f0
        LDA    #$10                     ; 723F 8610
        STA    ,X                       ; 7241 a784
        STB    >-$400,X                 ; 7243 e789fc00
loc_7247
        LEAX   <-$20,X                  ; 7247 3088e0
        BRA    loc_7233                 ; 724A 20e7

* ---- Write 9 fixed tiles from $C0C0 downwards from $3D83 ("DAMAGE 123 OUT" gauge, right to left)
draw_hud_column
        LDX    #vram_3D83               ; 724C 8e3d83
        LDY    #status_column_tiles     ; 724F 108ec0c0
        CLRB                            ; 7253 5f
        LDA    #$09                     ; 7254 8609
        STA    <tmp_50                  ; 7256 9750
loc_7258
        LDA    ,Y+                      ; 7258 a6a0
        STA    ,X                       ; 725A a784
        STB    >-$400,X                 ; 725C e789fc00
        LEAX   <$20,X                   ; 7260 308820
        DEC    <tmp_50                  ; 7263 0a50
        BNE    loc_7258                 ; 7265 26f1
        RTS                             ; 7267 39

* ---- Task 8: draw the whole stage map, one column per IRQ
task_draw_stage
        JSR    draw_hud_column          ; 7268 bd724c
        LDX    #vram_3C25               ; 726B 8e3c25
        LDY    #stage_tile_attr_tbl     ; 726E 108ec0c9
        LDA    <stage_in_loop           ; 7272 9679  per-stage tile attribute
        LDA    A,Y                      ; 7274 a6a6
        STA    <task_tmp_6F             ; 7276 976f
        LDU    #stage_map_end_tbl       ; 7278 cec62b
        LDA    <stage_x2                ; 727B 96b9
        ADDA   #$02                     ; 727D 8b02
        LDU    A,U                      ; 727F eec6
        LDD    #$1B06                   ; 7281 cc1b06
        MUL                             ; 7284 3d
        STD    <task_tmp_6D             ; 7285 dd6d
        TFR    U,D                      ; 7287 1f30
        SUBD   <task_tmp_6D             ; 7289 936d
        TFR    D,U                      ; 728B 1f03  back off 6 columns from the end of this stage's map
        LDA    #$1F                     ; 728D 861f  31 columns
        STA    <task_tmp_6C             ; 728F 976c
        LDB    #$23                     ; 7291 c623
        STB    <task_tmp_70             ; 7293 d770
loc_7295
        LDY    #stage_overlay_tbl       ; 7295 108edc5d
        LDA    <stage_x2                ; 7299 96b9  per-column list of cells that use the alternate attribute
        LDY    A,Y                      ; 729B 10aea6
        LDB    #$1B                     ; 729E c61b
loc_72A0
        LDA    <task_tmp_6F             ; 72A0 966f  27 tiles of one column
        STA    >-$400,X                 ; 72A2 a789fc00
        LDA    ,-U                      ; 72A6 a6c2
        STA    ,X+                      ; 72A8 a780
        DECB                            ; 72AA 5a
        BNE    loc_72A0                 ; 72AB 26f3
        LDB    <task_tmp_6F             ; 72AD d66f
        EORB   #$20                     ; 72AF c820  alternate attribute toggles bit 5 (flip Y)
        LDA    <task_tmp_70             ; 72B1 9670
        LSLA                            ; 72B3 48
        LDY    A,Y                      ; 72B4 10aea6
        LEAX   >-$41B,X                 ; 72B7 3089fbe5
        BSR    patch_cell_attrs         ; 72BB 8d0f
        DEC    <task_tmp_70             ; 72BD 0a70
        LEAX   >$420,X                  ; 72BF 30890420
        CWAI   #$EF                     ; 72C3 3cef  wait for the next IRQ
        DEC    <task_tmp_6C             ; 72C5 0a6c
        BNE    loc_7295                 ; 72C7 26cc
        CLR    <screen_busy             ; 72C9 0f6a  screen is ready
        RTS                             ; 72CB 39

* ---- Y = list of cell offsets: store B at X+offset; bit 7 marks the last entry, $FF an empty list
patch_cell_attrs
        LDA    ,Y+                      ; 72CC a6a0
        CMPA   #$FF                     ; 72CE 81ff
        BEQ    loc_72E0                 ; 72D0 270e
        BITA   #$80                     ; 72D2 8580
        BNE    loc_72DC                 ; 72D4 2606
        ANDA   #$7F                     ; 72D6 847f
        STB    A,X                      ; 72D8 e786
        BRA    patch_cell_attrs         ; 72DA 20f0
loc_72DC
        ANDA   #$7F                     ; 72DC 847f
        STB    A,X                      ; 72DE e786
loc_72E0
        RTS                             ; 72E0 39

* ---- Tasks 9 and 11: show spare lives as icons; more than 4 shows one icon and a number
task_draw_lives
        LDX    #vram_3FA2               ; 72E1 8e3fa2
        LDB    #$08                     ; 72E4 c608
        PSHS   B                        ; 72E6 3404
        LDD    #$1010                   ; 72E8 cc1010
loc_72EB
        STD    ,X                       ; 72EB ed84
        LEAX   <-$20,X                  ; 72ED 3088e0
        DEC    ,S                       ; 72F0 6ae4
        BNE    loc_72EB                 ; 72F2 26f7
        LEAS   <<1,S                    ; 72F4 3261
        LDB    <lives                   ; 72F6 d678  the life in play is not counted
        CMPB   #$01                     ; 72F8 c101
        BLS    loc_7329                 ; 72FA 232d
        DECB                            ; 72FC 5a
        CMPB   #$04                     ; 72FD c104
        BHI    loc_730E                 ; 72FF 220d
        PSHS   B                        ; 7301 3404
        LDX    #vram_3FA2               ; 7303 8e3fa2
loc_7306
        BSR    draw_life_icon           ; 7306 8d22
        DEC    ,S                       ; 7308 6ae4
        BNE    loc_7306                 ; 730A 26fa
        PULS   B,PC                     ; 730C 3584
loc_730E
        LDX    #vram_3FA2               ; 730E 8e3fa2
        BSR    draw_life_icon           ; 7311 8d17
        LDA    <digit_attr              ; 7313 9661
        PSHS   U,Y,A                    ; 7315 3462
        LDA    #$00                     ; 7317 8600
        STA    <digit_attr              ; 7319 9761
        LDX    #vram_3F62               ; 731B 8e3f62
        LDB    <lives                   ; 731E d678
        DECB                            ; 7320 5a
        CLRA                            ; 7321 4f
        JSR    draw_number              ; 7322 bd71bd
        PULS   A,Y,U                    ; 7325 3562
        STA    <digit_attr              ; 7327 9761
loc_7329
        RTS                             ; 7329 39

* ---- One 2x2-tile icon at X (tiles $30 $40 / $31 $41)
draw_life_icon
        LDY    #$3040                   ; 732A 108e3040
        LDD    #$0000                   ; 732E cc0000
        BSR    put_life_icon_column     ; 7331 8d07
        LDY    #$3141                   ; 7333 108e3141
        LDD    #$0000                   ; 7337 cc0000

put_life_icon_column
        STY    ,X                       ; 733A 10af84
        STD    >-$400,X                 ; 733D ed89fc00
        LEAX   <-$20,X                  ; 7341 3088e0
        RTS                             ; 7344 39

* ---- Task 10: "FREE PLAY", or "CREDIT" and the count
task_draw_credits
        LDB    #$04                     ; 7345 c604
        LDA    <free_play               ; 7347 9641
        LBNE   print_attr_string        ; 7349 1026feba
        CLRB                            ; 734D 5f
        JSR    print_attr_string        ; 734E bd7207
        CLRA                            ; 7351 4f
        LDB    <credits                 ; 7352 d621
        LDX    #vram_3CBF               ; 7354 8e3cbf
        JMP    draw_number              ; 7357 7e71bd

* ---- Task 12: "STEP" and loop_count * 5 + stage number in the loop + 1
task_draw_step_number
        LDB    #$02                     ; 735A c602
        JSR    print_attr_string        ; 735C bd7207
        LDX    #vram_3CA1               ; 735F 8e3ca1
        LDA    <digit_attr              ; 7362 9661
        STA    <task_tmp_6C             ; 7364 976c
        LDA    #$00                     ; 7366 8600
        STA    <digit_attr              ; 7368 9761
        LDA    #$05                     ; 736A 8605
        LDB    <loop_count              ; 736C d67a
        MUL                             ; 736E 3d
        ADDB   <stage_in_loop           ; 736F db79
        CLRA                            ; 7371 4f
        ADDD   #$0001                   ; 7372 c30001
        PSHS   U,Y                      ; 7375 3460
        JSR    draw_number              ; 7377 bd71bd
        PULS   Y,U                      ; 737A 3560
        LDA    <task_tmp_6C             ; 737C 966c
        STA    <digit_attr              ; 737E 9761
        RTS                             ; 7380 39

* ---- Task 13: headings and the 8 ranking entries (initials, step, score)
task_draw_ranking
        LDB    #$01                     ; 7381 c601
        JSR    print_attr_string        ; 7383 bd7207
        LDB    #$05                     ; 7386 c605
        JSR    print_attr_string        ; 7388 bd7207
        LDB    #$08                     ; 738B c608
        STB    <task_tmp_6C             ; 738D d76c
        CLR    <task_tmp_6D             ; 738F 0f6d
loc_7391
        LDA    <task_tmp_6D             ; 7391 966d
        LSLA                            ; 7393 48
        LSLA                            ; 7394 48
        ADDA   <task_tmp_6D             ; 7395 9b6d
        LDY    #ranking_row_tbl         ; 7397 108ec0ce  per-row record: table entry address, video address, attribute
        LEAY   A,Y                      ; 739B 31a6
        LDU    ,Y++                     ; 739D eea1
        LDX    ,Y++                     ; 739F aea1
        LDB    ,Y                       ; 73A1 e6a4
        STB    >-$400,X                 ; 73A3 e789fc00
        STB    >-$420,X                 ; 73A7 e789fbe0
        STB    >-$440,X                 ; 73AB e789fbc0
        LDA    ,U+                      ; 73AF a6c0
        STA    ,X                       ; 73B1 a784
        LDA    ,U+                      ; 73B3 a6c0
        STA    <-$20,X                  ; 73B5 a788e0
        LDA    ,U+                      ; 73B8 a6c0
        STA    <-$40,X                  ; 73BA a788c0
        LEAX   <-$80,X                  ; 73BD 308880
        BSR    draw_ranking_step        ; 73C0 8d0d
        LEAX   <-$20,X                  ; 73C2 3088e0
        JSR    draw_bcd_8digits         ; 73C5 bd7037
        INC    <task_tmp_6D             ; 73C8 0c6d
        DEC    <task_tmp_6C             ; 73CA 0a6c
        BNE    loc_7391                 ; 73CC 26c3
        RTS                             ; 73CE 39

* ---- Print (stage byte at U) + 1 as up to 4 digits coloured with B; returns U advanced by 1
draw_ranking_step
        PSHS   U,Y,B                    ; 73CF 3464
        CLRA                            ; 73D1 4f
        LDB    ,U+                      ; 73D2 e6c0
        ADDD   #$0001                   ; 73D4 c30001
        JSR    bin16_to_digits          ; 73D7 bd7168
        LEAS   <<2,S                    ; 73DA 3262
        LDB    <<4,S                    ; 73DC e664
        LEAU   ,S                       ; 73DE 33e4
        PSHS   X                        ; 73E0 3410
        LDB    #$04                     ; 73E2 c604
loc_73E4
        LDA    ,U+                      ; 73E4 a6c0
        STA    ,X                       ; 73E6 a784
        LEAX   <-$20,X                  ; 73E8 3088e0
        DECB                            ; 73EB 5a
        BNE    loc_73E4                 ; 73EC 26f6
        PULS   X                        ; 73EE 3510
        LEAS   <<4,S                    ; 73F0 3264
        LDB    #$04                     ; 73F2 c604
loc_73F4
        TST    ,X                       ; 73F4 6d84
        BNE    loc_7402                 ; 73F6 260a
        LDA    #$10                     ; 73F8 8610
        STA    ,X                       ; 73FA a784
        LEAX   <-$20,X                  ; 73FC 3088e0
        DECB                            ; 73FF 5a
        BNE    loc_73F4                 ; 7400 26f2
loc_7402
        LDA    ,S                       ; 7402 a6e4
loc_7404
        TSTB                            ; 7404 5d
        BEQ    loc_7411                 ; 7405 270a
        STA    >-$400,X                 ; 7407 a789fc00
        LEAX   <-$20,X                  ; 740B 3088e0
        DECB                            ; 740E 5a
        BRA    loc_7404                 ; 740F 20f3
loc_7411
        PULS   B,Y,U                    ; 7411 3564
        LEAU   <<1,U                    ; 7413 3341
        RTS                             ; 7415 39

* ---- Task 14: extra-life scores ("1ST BONUS AFTER ... PTS" and, if repeating, "AND EVERY BONUS ...")
task_draw_bonus_info
        TST    <extend_repeat_flag      ; 7416 0d45
        BNE    loc_7437                 ; 7418 261d
        LDX    cmsg_bonus_first         ; 741A bec114  video position taken from the text record, 14 cells on
        LEAX   >-$1C0,X                 ; 741D 3089fe40
        LDU    #task_tmp_6C             ; 7421 ce2a6c
        LDD    <extend_first            ; 7424 dc49
        STD    <task_tmp_6C             ; 7426 dd6c
        CLR    <task_tmp_6E             ; 7428 0f6e
        CLR    <task_tmp_6F             ; 742A 0f6f
        LDB    #$00                     ; 742C c600
        JSR    draw_bcd_8digits         ; 742E bd7037
        LDB    #$06                     ; 7431 c606
        JSR    print_attr_string        ; 7433 bd7207
        RTS                             ; 7436 39
loc_7437
        LDX    cmsg_bonus_first         ; 7437 bec114
        LEAX   >-$1C0,X                 ; 743A 3089fe40
        LDU    #task_tmp_6C             ; 743E ce2a6c
        LDD    <extend_first            ; 7441 dc49
        STD    <task_tmp_6C             ; 7443 dd6c
        CLR    <task_tmp_6E             ; 7445 0f6e
        CLR    <task_tmp_6F             ; 7447 0f6f
        LDB    #$00                     ; 7449 c600
        JSR    draw_bcd_8digits         ; 744B bd7037
        LDX    cmsg_bonus_every         ; 744E bec0f6
        LEAX   >-$1C0,X                 ; 7451 3089fe40
        LDU    #task_tmp_6C             ; 7455 ce2a6c
        LDD    <extend_step             ; 7458 dc46
        STD    <task_tmp_6C             ; 745A dd6c
        CLR    <task_tmp_6E             ; 745C 0f6e
        CLR    <task_tmp_6F             ; 745E 0f6f
        LDB    #$00                     ; 7460 c600
        JSR    draw_bcd_8digits         ; 7462 bd7037
        LDB    #$07                     ; 7465 c607
        JSR    print_attr_string        ; 7467 bd7207
        RTS                             ; 746A 39

* ---- Set up the two player sprites (objects 0 and 1), then fall into init_stage_objects
init_player_object
        LDX    #pl_dead                 ; 746B 8e3110
        LDA    #$80                     ; 746E 8680
        STA    <<-$10,X                 ; 7470 a710
        STA    pl_upper_on              ; 7472 b73120
        STA    <<-$0C,X                 ; 7475 a714
        STA    pl_upper_x               ; 7477 b73124
        STA    pl_upper_attr            ; 747A b73129
        STA    <<-7,X                   ; 747D a719
        LDA    #$20                     ; 747F 8620
        STA    <<-$0A,X                 ; 7481 a716
        ADDA   #$10                     ; 7483 8b10
        STA    pl_upper_y               ; 7485 b73126
        LDD    #$0800                   ; 7488 cc0800
        STA    <<-8,X                   ; 748B a718
        STB    pl_upper_code            ; 748D f73128
        LDD    #player_anim_0           ; 7490 ccc1ff
        STD    <<-6,X                   ; 7493 ed1a

* ---- Per-stage object setup (sub at $75F4 and table $C138), then set stage_timer
init_stage_objects
        JSR    init_spawner_records     ; 7495 bd75f4
        LDA    <stage_x2                ; 7498 96b9
        LDU    #stage_setup_tbl         ; 749A cec138
        JSR    [A,U]                    ; 749D add6

* ---- stage_timer and stage_time_initial = table $C132[min(enemies_left / 4, 5)] * 256
set_stage_timer
        LDA    <enemies_left            ; 749F 9687
        LDU    #stage_time_tbl          ; 74A1 cec132
        LSRA                            ; 74A4 44
        LSRA                            ; 74A5 44
        CMPA   #$05                     ; 74A6 8105
        BLS    loc_74AC                 ; 74A8 2302
        LDA    #$05                     ; 74AA 8605
loc_74AC
        LDA    A,U                      ; 74AC a6c6
        CLRB                            ; 74AE 5f
        STD    <stage_timer             ; 74AF dd85
        STD    <stage_time_initial      ; 74B1 ddc6
        RTS                             ; 74B3 39
