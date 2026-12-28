* bank5_b5_scroll_sign_items - starts at $7203

* GO sign: flash it 4 times with sound $12 after sign_active was set (all enemies of a wave dead, b0:51AB). Once per pass from $83A9.
sign_update
        TST    sign_active              ; 7203 7d0e3f  nobody asked for it
        BEQ    b5_loc_7257              ; 7206 274f
        LDA    sign_active              ; 7208 b60e3f  first call: start with the sign off
        BMI    b5_loc_721B              ; 720B 2b0e
        ORA    #$80                     ; 720D 8a80  b7 = running
        STA    sign_active              ; 720F b70e3f
        LDD    #$0000                   ; 7212 cc0000
        STA    sign_on                  ; 7215 b70e40  not lit
        STD    sign_timer               ; 7218 fd0e41  clears sign_timer and, as its low byte, sign_count
b5_loc_721B
        INC    sign_timer               ; 721B 7c0e41  one pass more in this phase
        LDB    sign_timer               ; 721E f60e41
        LDY    #sign_times              ; 7221 108e7258
        LDA    sign_on                  ; 7225 b60e40  0 = dark, 1 = lit
        CMPB   A,Y                      ; 7228 e1a6  length of the phase: $10 passes dark, $20 lit
        BCS    b5_loc_7257              ; 722A 252b
        LDA    sign_on                  ; 722C b60e40
        EORA   #$01                     ; 722F 8801  other phase
        STA    sign_on                  ; 7231 b70e40
        CLR    sign_timer               ; 7234 7f0e41
        TSTA                            ; 7237 4d
        BEQ    b5_loc_7246              ; 7238 270c  now dark: erase it
        INC    sign_count               ; 723A 7c0e42  lit once more
        PSHS   A                        ; 723D 3402
        LDA    #$12                     ; 723F 8612  sound $12
        JSR    sound_play_b5            ; 7241 bd66e2
        PULS   A                        ; 7244 3502
b5_loc_7246
        JSR    sign_draw                ; 7246 bd725a  A = 1 draw, 0 erase
        LDA    sign_count               ; 7249 b60e42
        CMPA   #$04                     ; 724C 8104  four times lit: finished in the same pass, so the fourth time the sign is erased at once and only its sound is heard
        BCS    b5_loc_7257              ; 724E 2507
        CLR    sign_active              ; 7250 7f0e3f  off
        CLRA                            ; 7253 4f  erase
        JSR    sign_draw                ; 7254 bd725a
b5_loc_7257
        RTS                             ; 7257 39

* Passes per phase: dark, lit
sign_times
        FCB    $10,$20                  ; 7258

* Draw (A not 0) or erase (A = 0) the GO sign, 4 x 4 tiles, rows 10-13, columns 22-25 of the text layer. Changes D, X kept, Y destroyed.
sign_draw
        PSHS   U                        ; 725A 3440
        LEAS   <<-4,S                   ; 725C 327c
        STA    ,S                       ; 725E a7e4  draw or erase
        LDA    #$04                     ; 7260 8604
        STA    <<1,S                    ; 7262 a761  4 rows
        LDY    #sign_tiles              ; 7264 108e728a
        LDU    #fg_vram+$2AC            ; 7268 ce1aac  row 10, column 22
b5_loc_726B
        LDA    #$04                     ; 726B 8604  4 tiles per row
        STA    <<2,S                    ; 726D a762
        LDA    #$63                     ; 726F 8663  colour 3, tiles $37A-$38C
b5_loc_7271
        LDB    ,Y+                      ; 7271 e6a0
        TST    ,S                       ; 7273 6de4
        BNE    b5_loc_7279              ; 7275 2602
        CLRB                            ; 7277 5f  erase: word 0, tile 0 of colour 0 is blank
        CLRA                            ; 7278 4f
b5_loc_7279
        STD    ,U++                     ; 7279 edc1
        DEC    <<2,S                    ; 727B 6a62
        BNE    b5_loc_7271              ; 727D 26f2
        LEAU   <$38,U                   ; 727F 33c838  next text row (64 bytes minus the 8 done)
        DEC    <<1,S                    ; 7282 6a61
        BNE    b5_loc_726B              ; 7284 26e5
        LEAS   <<4,S                    ; 7286 3264
        PULS   U,PC                     ; 7288 35c0
sign_tiles
        FCB    $7A,$7B,$7C,$7D          ; 728A  low bytes of the tiles, one row of the sign per line
        FCB    $81,$82,$83,$84          ; 728E
        FCB    $85,$86,$87,$88          ; 7292
        FCB    $89,$8A,$8B,$8C          ; 7296

* Empty target of the vectors b5:40A8 and b5:40B1, which nobody calls. The only instruction here that no path leads to.
b5_unused_rts
        RTS                             ; 729A 39

* Remove the items the scrolling has left behind. Runs once per pass of the stage end sequence, which walks the players to the next mission ($AEE7).
items_remove_behind
        LDA    <mission                 ; 729B 9636
        LSLA                            ; 729D 48
        LDY    #items_remove_tbl        ; 729E 108e72a5  routine by mission
        JMP    [A,Y]                    ; 72A2 6eb6
        FCB    $39                      ; 72A4  unreached RTS behind the jump
items_remove_tbl
        FDB    items_remove_left        ; 72A5  mission 0: leaves to the right
        FDB    items_remove_above       ; 72A7  mission 1: leaves upwards
        FDB    items_remove_left        ; 72A9  mission 2
        FDB    items_remove_left        ; 72AB  mission 3

* Missions 0, 2, 3: remove items more than $10 left of the camera, except those in the hand of an active object. Counters are lowered
* without a test for 0. Changes all registers.
items_remove_left
        LEAS   <<-1,S                   ; 72AD 327f
        LDX    #items                   ; 72AF 8e075b  X = item record, local = its number
        CLR    ,S                       ; 72B2 6fe4
b5_loc_72B4
        LDA    ,X                       ; 72B4 a684  not in use
        BPL    b5_loc_72EB              ; 72B6 2a33
        LDA    <$16,X                   ; 72B8 a68816  b7 = carried
        BPL    b5_loc_72C5              ; 72BB 2a08
        LDY    <$1F,X                   ; 72BD 10ae881f  held by an active object: keep
        LDA    ,Y                       ; 72C1 a6a4  holder is active: keep
        BMI    b5_loc_72EB              ; 72C3 2b26
b5_loc_72C5
        LDD    <<4,X                    ; 72C5 ec04
        ADDD   #$0010                   ; 72C7 c30010  16 pixels left of the camera
        CMPD   <cam_x                   ; 72CA 10933c
        BCC    b5_loc_72EB              ; 72CD 241c  not that far
        CLR    ,X                       ; 72CF 6f84  free the record
        LDA    <$17,X                   ; 72D1 a68817
        CMPA   #$07                     ; 72D4 8107  counted kinds are 0 and 3-6
        BCC    b5_loc_72EB              ; 72D6 2413
        LDY    #item_counter_index      ; 72D8 108e734b
        LDA    A,Y                      ; 72DC a6a6
        CMPA   #$FF                     ; 72DE 81ff  kind without a counter
        BEQ    b5_loc_72EB              ; 72E0 2709
        LDY    #item_counter_ptrs       ; 72E2 108e7352
        LDY    A,Y                      ; 72E6 10aea6
        DEC    ,Y                       ; 72E9 6aa4  no test for 0, unlike $6AB6
b5_loc_72EB
        LDB    #$21                     ; 72EB c621  next record
        ABX                             ; 72ED 3a
        INC    ,S                       ; 72EE 6ce4
        LDA    ,S                       ; 72F0 a6e4
        CMPA   #$10                     ; 72F2 8110  16 records
        BCS    b5_loc_72B4              ; 72F4 25be
        LEAS   <<1,S                    ; 72F6 3261
        RTS                             ; 72F8 39

* Mission 1: remove items whose place in the picture (Y+Z) is more than $110 above cam_y, just above the upper edge. Otherwise as above.
items_remove_above
        LEAS   <<-4,S                   ; 72F9 327c
        LDX    #items                   ; 72FB 8e075b  X = item record
        CLR    ,S                       ; 72FE 6fe4
b5_loc_7300
        LDA    ,X                       ; 7300 a684  not in use
        BPL    b5_loc_733D              ; 7302 2a39
        LDA    <$16,X                   ; 7304 a68816  b7 = carried
        BPL    b5_loc_7311              ; 7307 2a08
        LDY    <$1F,X                   ; 7309 10ae881f
        LDA    ,Y                       ; 730D a6a4  holder is active: keep
        BMI    b5_loc_733D              ; 730F 2b2c
b5_loc_7311
        LDD    <<8,X                    ; 7311 ec08  height + depth
        ADDD   <<6,X                    ; 7313 e306
        STD    <<1,S                    ; 7315 ed61
        LDD    <cam_y                   ; 7317 dc3f  upper edge of the picture + 16
        ADDD   #$0110                   ; 7319 c30110
        CMPD   <<1,S                    ; 731C 10a361
        BCC    b5_loc_733D              ; 731F 241c  lower than that: keep
        CLR    ,X                       ; 7321 6f84  free the record
        LDA    <$17,X                   ; 7323 a68817
        CMPA   #$07                     ; 7326 8107  counted kinds are 0 and 3-6
        BCC    b5_loc_733D              ; 7328 2413
        LDY    #item_counter_index      ; 732A 108e734b
        LDA    A,Y                      ; 732E a6a6
        CMPA   #$FF                     ; 7330 81ff  kind without a counter; the only items left here are kinds 1, 2 and $0D
        BEQ    b5_loc_733D              ; 7332 2709
        LDY    #item_counter_ptrs       ; 7334 108e7352  rare: a counted item lies above the picture at the end of mission 1
        LDY    A,Y                      ; 7338 10aea6
        DEC    ,Y                       ; 733B 6aa4
b5_loc_733D
        LDB    #$21                     ; 733D c621  next record
        ABX                             ; 733F 3a
        INC    ,S                       ; 7340 6ce4
        LDA    ,S                       ; 7342 a6e4
        CMPA   #$10                     ; 7344 8110  16 records
        BCS    b5_loc_7300              ; 7346 25b8
        LEAS   <<4,S                    ; 7348 3264
        RTS                             ; 734A 39

* Offset into item_counter_ptrs by item kind 0-6, $FF = not counted
item_counter_index
        FCB    $04,$FF,$FF,$08,$06,$02,$00 ; 734B

* Addresses of the item counters: kind 6, 5, 0, 4, 3
item_counter_ptrs
        FDB    item6_free_n             ; 7352  offset 0: kind 6 (knife)
        FDB    item5_free_n             ; 7354  offset 2: kind 5 (dynamite)
        FDB    item0_n                  ; 7356  offset 4: kind 0
        FDB    item4_n                  ; 7358  offset 6: kind 4
        FDB    item3_n                  ; 735A  offset 8: kind 3
