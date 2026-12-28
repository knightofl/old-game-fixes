* palette - starts at $ECE6

* Mission 1, once per pass (b0:4E07): moving conveyor belt of the warehouse. Three colours of background palette row 7 rotate.
col_cycle_update
        TST    col_cycle_state          ; ECE6 7d0acd  b7 = records ready
        BMI    loc_ECEE                 ; ECE9 2b03
        JSR    col_cycle_init           ; ECEB bdecf2
loc_ECEE
        JSR    col_cycle_run            ; ECEE bded28
        RTS                             ; ECF1 39

* Build the RAM records from col_cycle_tbl. Done once per game: $82DA clears col_cycle_state
col_cycle_init
        TST    col_cycle_state          ; ECF2 7d0acd  tested again, cannot be set here
        BMI    loc_ED27                 ; ECF5 2b30
        LDY    #col_cycle_tbl           ; ECF7 108eedac  Y = table in the ROM, X = records in the RAM
        LDX    #col_cycle_recs          ; ECFB 8e0ace
        CLR    <tmp0                    ; ECFE 0f00
loc_ED00
        LDD    ,Y                       ; ED00 eca4
        CMPD   #$FFFF                   ; ED02 1083ffff  end of the table
        BEQ    loc_ED1D                 ; ED06 2715
        LDA    #$80                     ; ED08 8680  record in use
        STA    ,X                       ; ED0A a784
        CLR    <<2,X                    ; ED0C 6f02  timer and step
        CLR    <<1,X                    ; ED0E 6f01
        STY    <<3,X                    ; ED10 10af03  address of the ROM record
        INC    <tmp0                    ; ED13 0c00  count them
        LEAY   >$0A,Y                   ; ED15 31a9000a  next record of 10 bytes
        LEAX   <<5,X                    ; ED19 3005  5 bytes per RAM record
        BRA    loc_ED00                 ; ED1B 20e3
loc_ED1D
        LDA    <tmp0                    ; ED1D 9600
        STA    col_cycle_n              ; ED1F b70b1a  3
        LDA    #$80                     ; ED22 8680
        STA    col_cycle_state          ; ED24 b70acd
loc_ED27
        RTS                             ; ED27 39

* Run all colour cycling records whose X range contains cam_x
col_cycle_run
        TST    col_cycle_n              ; ED28 7d0b1a
        BEQ    loc_ED4F                 ; ED2B 2722  empty table
        CLR    <tmp15                   ; ED2D 0f0f  record number
        LDX    #col_cycle_recs          ; ED2F 8e0ace
loc_ED32
        LDA    ,X                       ; ED32 a684
        BPL    loc_ED44                 ; ED34 2a0e  not in use
        JSR    col_cycle_range          ; ED36 bded50  sets b6 and b5
        LDA    ,X                       ; ED39 a684
        EORA   #$60                     ; ED3B 8860  both range flags set: the camera is inside
        ANDA   #$60                     ; ED3D 8460
        BNE    loc_ED44                 ; ED3F 2603  outside of the range: the colour stays
        JSR    col_cycle_step           ; ED41 bded77  inside the range: count
loc_ED44
        LEAX   <<5,X                    ; ED44 3005
        INC    <tmp15                   ; ED46 0c0f
        LDA    <tmp15                   ; ED48 960f
        CMPA   col_cycle_n              ; ED4A b10b1a  all records done
        BNE    loc_ED32                 ; ED4D 26e3
loc_ED4F
        RTS                             ; ED4F 39

* In: X = RAM record. b6 = cam_x at or behind the start, b5 = cam_x in front of the end
col_cycle_range
        PSHS   X                        ; ED50 3410
        LDA    ,X                       ; ED52 a684  clear both flags
        ANDA   #$9F                     ; ED54 849f
        STA    ,X                       ; ED56 a784
        LDY    <<3,X                    ; ED58 10ae03  Y = ROM record
        LDD    <cam_x                   ; ED5B dc3c
        CMPD   ,Y                       ; ED5D 10a3a4
        BCS    loc_ED6A                 ; ED60 2508  in front of the start
        LDA    ,X                       ; ED62 a684
        ORA    #$40                     ; ED64 8a40
        STA    ,X                       ; ED66 a784
        LDD    <cam_x                   ; ED68 dc3c
loc_ED6A
        CMPD   <<2,Y                    ; ED6A 10a322  end X
        BCC    loc_ED75                 ; ED6D 2406
        LDA    ,X                       ; ED6F a684
        ORA    #$20                     ; ED71 8a20
        STA    ,X                       ; ED73 a784
loc_ED75
        PULS   X,PC                     ; ED75 3590

* In: X = RAM record. Count, take the next step every 16 passes and queue one colour
col_cycle_step
        PSHS   X                        ; ED77 3410
        LDY    <<3,X                    ; ED79 10ae03
        INC    <<2,X                    ; ED7C 6c02
        LDA    <<2,X                    ; ED7E a602  timer
        CMPA   <<4,Y                    ; ED80 a124  passes per step
        BCS    loc_EDAA                 ; ED82 2526  not yet
        CLR    <<2,X                    ; ED84 6f02
        INC    <<1,X                    ; ED86 6c01
        LDA    <<1,X                    ; ED88 a601
        CMPA   <<5,Y                    ; ED8A a125  number of steps
        BCS    loc_ED90                 ; ED8C 2502
        CLR    <<1,X                    ; ED8E 6f01  back to the first colour
loc_ED90
        LDA    #$01                     ; ED90 8601  one colour, background plane
        STA    <tmp2                    ; ED92 9702
        LDA    <<6,Y                    ; ED94 a626  palette row
        STA    <tmp3                    ; ED96 9703
        LDA    <<7,Y                    ; ED98 a627  colour in the row
        STA    <tmp4                    ; ED9A 9704
        LDY    <<8,Y                    ; ED9C 10ae28
        LDA    <<1,X                    ; ED9F a601  word index
        LSLA                            ; EDA1 48
        LEAY   A,Y                      ; EDA2 31a6
        STY    <tmp0                    ; EDA4 109f00  address of the colour
        JSR    far_palette_queue_add    ; EDA7 bdfe89  written by the next NMI
loc_EDAA
        PULS   X,PC                     ; EDAA 3590

* records: first X, end X, frames per step, steps, palette row, colour number, pointer to the colours; ends with $FFFF
col_cycle_tbl
        FDB    $0710,$0890              ; EDAC  camera $710-$88F: the belt is in or near the picture
        FCB    $10,$03,$07,$0D          ; EDB0  16 passes, 3 steps, row 7, colour 13
        FDB    col_cycle_colors_0       ; EDB4
        FDB    $0710,$0890              ; EDB6
        FCB    $10,$03,$07,$0E          ; EDBA  colour 14
        FDB    col_cycle_colors_1       ; EDBE
        FDB    $0710,$0890              ; EDC0
        FCB    $10,$03,$07,$0F          ; EDC4  colour 15
        FDB    col_cycle_colors_2       ; EDC8
        FDB    $FFFF                    ; EDCA  end of the table
col_cycle_colors_0
        FDB    $0506,$0608,$070A        ; EDCC  colour 13: dark, middle, light
col_cycle_colors_1
        FDB    $070A,$0506,$0608        ; EDD2  colour 14: one step ahead
col_cycle_colors_2
        FDB    $0608,$070A,$0506        ; EDD8  colour 15: one step behind

* Mission 2, section 4, once: replace sprite palette row 3 by stage_pal_patch_colors, so that the boss that comes out of the gate
* (type 7, b0:560D) has a green skin. Written straight into the palette RAM, not through the queue.
stage_pal_patch
        LEAS   <<-1,S                   ; EDDE 327f
        LDD    spawn_mission            ; EDE0 fc0b04
        CMPD   #$0204                   ; EDE3 10830204  enemies of mission 2, section 4
        BNE    loc_EE0D                 ; EDE7 2624  any other section
        LDA    stage_pal_done           ; EDE9 b60b20  reached in section 4 only
        BMI    loc_EE0D                 ; EDEC 2b1f  already done
        LDX    #stage_pal_patch_colors  ; EDEE 8eee10
        LDY    #palette_lo+$B0          ; EDF1 108e10b0  sprite row 3
        LDB    #$10                     ; EDF5 c610  16 colours
        STB    ,S                       ; EDF7 e7e4
loc_EDF9
        LDD    ,X++                     ; EDF9 ec81
        STB    >pal_offset,Y            ; EDFB e7a90200  blue plane
        STA    ,Y+                      ; EDFF a7a0  green and red plane
        DEC    ,S                       ; EE01 6ae4
        BNE    loc_EDF9                 ; EE03 26f4
        LDA    stage_pal_done           ; EE05 b60b20
        ORA    #$80                     ; EE08 8a80  done; cleared at the start of a mission (b0:4DD6)
        STA    stage_pal_done           ; EE0A b70b20
loc_EE0D
        LEAS   <<1,S                    ; EE0D 3261  the main loop runs this during the picture: one frame can show a mixture of old and new colours
        RTS                             ; EE0F 39

* 16 colours in hardware order: green and red nibble, blue nibble. Skin greens, white, greys, red: a giant with green skin
stage_pal_patch_colors
        FCB    $00,$00,$A1,$04,$81,$02,$61,$04 ; EE10  colours 0-3: transparent, then three greens for the skin
        FCB    $86,$08,$DA,$0C,$FF,$0F,$00,$00 ; EE18  colours 4-7: grey-green, two light tones, black
        FCB    $23,$03,$34,$04,$68,$07,$0F,$00 ; EE20  colours 8-11: dark grey, grey, blue-grey, red
        FCB    $D2,$07,$40,$00,$56,$06,$20,$00 ; EE28  colours 12-15: light green, dark green, grey, darkest green

* Select palette set 0 everywhere and force a reload, then fall through. Called at power on and before every new screen ($80FD, $8166,
* $82B5). Changes A, B, X, Y.
palette_sets_init
        CLR    <pal_set_spr             ; EE30 0f4b
        CLR    <pal_set_fg              ; EE32 0f4d
        CLR    <pal_set_bg              ; EE34 0f4f
        LDA    #$FF                     ; EE36 86ff  no set has the number $FF
        STA    <pal_set_spr_old         ; EE38 974c
        STA    <pal_set_fg_old          ; EE3A 974e
        STA    <pal_set_bg_old          ; EE3C 9750

* Load the sprite, text and background palettes whose set number has changed. Called by every NMI that transfers a frame, and directly
* at the start of a screen. In: pal_set_spr, pal_set_fg, pal_set_bg. During play only the sprite set changes this way.
palette_sets_load
        PSHS   U                        ; EE3E 3440
        LEAS   <<-1,S                   ; EE40 327f
        LDA    <pal_set_spr             ; EE42 964b
        CMPA   <pal_set_spr_old         ; EE44 914c
        BEQ    loc_EE64                 ; EE46 271c  same set as before
        STA    <pal_set_spr_old         ; EE48 974c
        LDB    #$10                     ; EE4A c610  8 rows of 16 colours, 16 bytes of pointers per set
        MUL                             ; EE4C 3d
        STA    ,S                       ; EE4D a7e4
        LDY    #palette_lo+$80          ; EE4F 108e1080  sprite palette $1080
        LDX    #pal_sets_spr            ; EE53 8eeed5
loc_EE56
        LDA    ,S                       ; EE56 a6e4
        LDU    D,X                      ; EE58 ee8b  D = set * 16 + 2 * row; A = 0, taken from the product
        BSR    palette_row_copy         ; EE5A 8d50
        INCB                            ; EE5C 5c  next pointer
        INCB                            ; EE5D 5c
        TFR    B,A                      ; EE5E 1f98  until all 8 pointers of the set are done
        ANDA   #$0F                     ; EE60 840f
        BNE    loc_EE56                 ; EE62 26f2
loc_EE64
        LDA    <pal_set_fg              ; EE64 964d  text palette, same scheme
        CMPA   <pal_set_fg_old          ; EE66 914e  same set
        BEQ    loc_EE86                 ; EE68 271c  always equal during play, only set 0 exists
        STA    <pal_set_fg_old          ; EE6A 974e
        LDB    #$10                     ; EE6C c610
        MUL                             ; EE6E 3d
        STA    ,S                       ; EE6F a7e4
        LDX    #pal_sets_fg             ; EE71 8ef7e5
        LDY    #palette_lo              ; EE74 108e1000  text palette $1000
loc_EE78
        LDA    ,S                       ; EE78 a6e4
        LDU    D,X                      ; EE7A ee8b
        BSR    palette_row_copy         ; EE7C 8d2e
        INCB                            ; EE7E 5c
        INCB                            ; EE7F 5c
        TFR    B,A                      ; EE80 1f98  8 pointers done
        ANDA   #$0F                     ; EE82 840f
        BNE    loc_EE78                 ; EE84 26f2
loc_EE86
        LDA    <pal_set_bg              ; EE86 964f  background palette, same scheme
        CMPA   <pal_set_bg_old          ; EE88 9150  same set
        BEQ    loc_EEA8                 ; EE8A 271c  set of the start of mission 0, the title or the staff roll; the regions of the map use bg_palette_by_x
        STA    <pal_set_bg_old          ; EE8C 9750
        LDB    #$10                     ; EE8E c610
        MUL                             ; EE90 3d
        STA    ,S                       ; EE91 a7e4
        LDY    #palette_lo+$100         ; EE93 108e1100  background palette $1100
        LDX    #pal_sets_bg             ; EE97 8ef215
loc_EE9A
        LDA    ,S                       ; EE9A a6e4
        LDU    D,X                      ; EE9C ee8b
        BSR    palette_row_copy         ; EE9E 8d0c
        INCB                            ; EEA0 5c
        INCB                            ; EEA1 5c
        TFR    B,A                      ; EEA2 1f98  8 pointers done
        ANDA   #$0F                     ; EEA4 840f
        BNE    loc_EE9A                 ; EEA6 26f2
loc_EEA8
        LEAS   <<1,S                    ; EEA8 3261
        PULS   U,PC                     ; EEAA 35c0

* In: U = 16 colour words $0GRB, Y = palette address. Out: Y + 16. Wait for the vertical blank, then copy one row. B and X are kept.
palette_row_copy
        PSHS   X,B                      ; EEAC 3414
        LEAS   <<-3,S                   ; EEAE 327d
loc_EEB0
        LDA    IO_EXTRA                 ; EEB0 b63802
        ANDA   #$08                     ; EEB3 8408  b3 = vertical blank
        BEQ    loc_EEB0                 ; EEB5 27f9  wait for it
        LDA    #$10                     ; EEB7 8610  16 colours
        STA    <<2,S                    ; EEB9 a762
loc_EEBB
        LDD    ,U                       ; EEBB ecc4  one colour word
        STB    >pal_offset,Y            ; EEBD e7a90200  blue; the word is $0GRB
        LSLB                            ; EEC1 58  shift by 4: A = GGGGRRRR
        ROLA                            ; EEC2 49
        LSLB                            ; EEC3 58
        ROLA                            ; EEC4 49
        LSLB                            ; EEC5 58
        ROLA                            ; EEC6 49
        LSLB                            ; EEC7 58
        ROLA                            ; EEC8 49
        STA    ,Y+                      ; EEC9 a7a0  green and red
        LEAU   <<2,U                    ; EECB 3342  next word
        DEC    <<2,S                    ; EECD 6a62
        BNE    loc_EEBB                 ; EECF 26ea
        LEAS   <<3,S                    ; EED1 3263
        PULS   B,X,PC                   ; EED3 3594

* sprite palettes, 6 sets of 8 rows
pal_sets_spr
        FDB    pal_spr_00               ; EED5  set 0: mission 0; row 0: player 1, bat, knife
        FDB    pal_spr_01               ; EED7  row 1: player 2, whip, bullets, the woman
        FDB    pal_spr_06               ; EED9  row 2: enemies 4, 6, 8, 9: light skin
        FDB    pal_spr_10               ; EEDB  row 3: enemies 5, 7, $22, $23: dark skin
        FDB    pal_spr_15               ; EEDD  row 4: enemy $0A with the whip
        FDB    $0000                    ; EEDF  row 5: no palette: the loader reads RAM $0000-$001F as colours; no object of mission 0 uses the row
        FDB    pal_spr_16               ; EEE1  row 6: barrel, dynamite, doors
        FDB    pal_spr_17               ; EEE3  row 7: breaking wall
        FDB    pal_spr_00               ; EEE5  set 1: mission 1, also the exit walk of mission 0; row 0: player 1, bat, knife
        FDB    pal_spr_01               ; EEE7  row 1: player 2, whip, bullets, the woman
        FDB    pal_spr_07               ; EEE9  row 2: enemies 4, 6, 8, 9: light skin
        FDB    pal_spr_11               ; EEEB  row 3: enemies 5, 7, $22, $23: dark skin
        FDB    pal_spr_15               ; EEED  row 4: enemy $0A with the whip
        FDB    pal_spr_03               ; EEEF  row 5: enemy 3 (boss) and the lift door
        FDB    pal_spr_16               ; EEF1  row 6: barrel, dynamite, doors
        FDB    pal_spr_18               ; EEF3  row 7: crate, lift, belt roller
        FDB    pal_spr_00               ; EEF5  set 2: mission 2, from the arrival of the lift on; row 0: player 1, bat, knife
        FDB    pal_spr_01               ; EEF7  row 1: player 2, whip, bullets, the woman
        FDB    pal_spr_08               ; EEF9  row 2: enemies 4, 6, 8, 9: light skin
        FDB    pal_spr_12               ; EEFB  row 3: enemies 5, 7, $22, $23: dark skin
        FDB    pal_spr_15               ; EEFD  row 4: enemy $0A with the whip
        FDB    pal_spr_05               ; EEFF  row 5: enemy 3
        FDB    pal_spr_16               ; EF01  row 6: barrel, dynamite, doors
        FDB    pal_spr_19               ; EF03  row 7: rock, splash, GO sign
        FDB    pal_spr_00               ; EF05  set 3: mission 3, from the end of mission 2 on; row 0: player 1, bat, knife
        FDB    pal_spr_01               ; EF07  row 1: player 2, whip, bullets, the woman
        FDB    pal_spr_09               ; EF09  row 2: enemies 4, 6, 8, 9: light skin
        FDB    pal_spr_13               ; EF0B  row 3: enemies 5, 7, $22, $23: dark skin
        FDB    pal_spr_02               ; EF0D  row 4: last boss, type 2
        FDB    pal_spr_04               ; EF0F  row 5: enemy 3 that jumps from the ledge
        FDB    pal_spr_16               ; EF11  row 6: barrel, dynamite, doors
        FDB    pal_spr_21               ; EF13  row 7: stone beams, statues, breaking wall
        FDB    pal_spr_22               ; EF15  set 4: title page; row 0: sprite part of the title
        FDB    pal_blank                ; EF17  row 1: not used
        FDB    pal_blank                ; EF19  row 2: not used
        FDB    pal_blank                ; EF1B  row 3: not used
        FDB    pal_blank                ; EF1D  row 4: not used
        FDB    pal_blank                ; EF1F  row 5: not used
        FDB    pal_blank                ; EF21  row 6: not used
        FDB    pal_blank                ; EF23  row 7: not used
        FDB    pal_spr_00               ; EF25  set 5: opening scene of mission 0; row 0: player 1, bat, knife
        FDB    pal_spr_01               ; EF27  row 1: player 2, whip, bullets, the woman
        FDB    pal_spr_07               ; EF29  row 2: enemies 4, 6, 8, 9: light skin
        FDB    pal_spr_14               ; EF2B  row 3: enemies 5, 7, $22, $23: dark skin
        FDB    pal_spr_02               ; EF2D  row 4: last boss, type 2
        FDB    pal_spr_03               ; EF2F  row 5: nobody
        FDB    pal_spr_16               ; EF31  row 6: barrel, dynamite, doors
        FDB    pal_spr_17               ; EF33  row 7: wall next to the garage

* Sprite palettes, 16 words $0GRB per row (green, red, blue nibble), colour 0 is transparent. Here: player 1, blond, blue clothes; bat, knife (row 0 in sets 0, 1, 2, 3, 5)
pal_spr_00
        FDB    $0000,$0BFA,$07D7,$0484,$0217,$053B,$073F,$0000 ; EF35
        FDB    $0757,$088A,$0FFF,$0AF3,$0BBA,$031F,$0DFA,$05C5 ; EF45

* player 2, red clothes; whip, bullets, the woman (row 1 in sets 0, 1, 2, 3, 5)
pal_spr_01
        FDB    $0000,$0DFA,$07D7,$0484,$0163,$04B6,$00F6,$0000 ; EF55
        FDB    $0757,$088A,$0FFF,$03A3,$0BBA,$031F,$06E6,$0050 ; EF65

* last boss, yellow clothes (row 4 in sets 3, 5)
pal_spr_02
        FDB    $0000,$09E8,$07D7,$0484,$07D0,$0AF0,$0CFA,$0000 ; EF75
        FDB    $0757,$0889,$0FFF,$0344,$0BFA,$0570,$0790,$0BBC ; EF85

* enemy type 3 as boss of mission 1, green clothes (row 5 in sets 1, 5)
pal_spr_03
        FDB    $0000,$0BFA,$07D7,$0484,$0414,$0715,$0B16,$0000 ; EF95
        FDB    $0551,$0AA5,$0FFB,$06A5,$0CC8,$031F,$08D7,$0474 ; EFA5

* enemy type 3 of mission 3 (jumps from the ledge, b1:63B2), sand coloured clothes (row 5 in set 3)
pal_spr_04
        FDB    $0000,$0BFA,$07D7,$0484,$0884,$0CC7,$0EFB,$0000 ; EFB5
        FDB    $0445,$0778,$0EEF,$0AF3,$0BBC,$031F,$0DFA,$05C5 ; EFC5

* enemy type 3 of mission 2, dark skin, turquoise clothes (row 5 in set 2)
pal_spr_05
        FDB    $0000,$06C4,$0591,$0250,$0706,$0A19,$0D1C,$0000 ; EFD5
        FDB    $0757,$088A,$0FFF,$0AF3,$0BBA,$031F,$0DF3,$05C5 ; EFE5

* enemies 4, 6, 8, 9: light skin, dark clothes (row 2 in set 0)
pal_spr_06
        FDB    $0000,$09E8,$07D7,$06A6,$0222,$0323,$0536,$0000 ; EFF5
        FDB    $0544,$0767,$0FFF,$00F0,$0BFA,$0484,$0ABC,$0262 ; F005

* the same enemies, light grey clothes (row 2 in sets 1, 5)
pal_spr_07
        FDB    $0000,$09E8,$07D7,$06A6,$0668,$0AAB,$0FDF,$0000 ; F015
        FDB    $0331,$0062,$00F8,$00D0,$0BFA,$0484,$00B5,$0262 ; F025

* the same enemies, dark red clothes (row 2 in set 2)
pal_spr_08
        FDB    $0000,$09E8,$07D7,$06A6,$0032,$0163,$0396,$0000 ; F035
        FDB    $0554,$0775,$0FFD,$00F0,$0BFA,$0484,$0BB9,$0262 ; F045

* the same enemies, blue clothes (row 2 in set 3)
pal_spr_09
        FDB    $0000,$09E8,$07D7,$06A6,$0306,$050A,$071E,$0000 ; F055
        FDB    $0030,$05A0,$0BF2,$00F0,$0BFA,$0484,$09D1,$0262 ; F065

* enemies 5, 7, $22, $23: dark skin, blue clothes (row 3 in set 0)
pal_spr_10
        FDB    $0000,$0381,$0260,$0241,$0203,$0538,$074A,$0000 ; F075
        FDB    $0545,$0767,$0FFF,$00F0,$05A2,$0251,$099C,$0020 ; F085

* the same enemies, teal clothes (row 3 in set 1)
pal_spr_11
        FDB    $0000,$0381,$0260,$0240,$0312,$0614,$0827,$0000 ; F095
        FDB    $0545,$0767,$0FFF,$00F0,$05A2,$0251,$099C,$0020 ; F0A5

* the same enemies, grey clothes; in section 4 replaced by $EE10 (row 3 in set 2)
pal_spr_12
        FDB    $0000,$0381,$0260,$0241,$0333,$0556,$0779,$0000 ; F0B5
        FDB    $0545,$0657,$0FFF,$00F0,$05A2,$0251,$099C,$0020 ; F0C5

* the same enemies, dark grey-green clothes (row 3 in set 3)
pal_spr_13
        FDB    $0000,$0381,$0260,$0240,$0112,$0324,$0535,$0000 ; F0D5
        FDB    $0545,$0657,$0FFF,$00F0,$05A2,$0251,$099C,$0020 ; F0E5

* the same enemies in the opening scene, violet clothes (row 3 in set 5)
pal_spr_14
        FDB    $0000,$05B2,$0481,$0471,$0166,$028A,$05CF,$0000 ; F0F5
        FDB    $0545,$0767,$0FFF,$00F0,$07F4,$0361,$0ABC,$0250 ; F105

* enemy $0A: light skin, violet suit (row 4 in sets 0, 1, 2)
pal_spr_15
        FDB    $0000,$0BFA,$09E8,$07D7,$0484,$0000,$028A,$03CD ; F115
        FDB    $0156,$0555,$0BBA,$00F0,$0FFF,$06A6,$07A0,$0BF0 ; F125

* barrel, dynamite and doors, in every set but the title (row 6 in sets 0, 1, 2, 3, 5)
pal_spr_16
        FDB    $0000,$0000,$00C0,$0060,$0090,$0AAA,$0DDD,$07F0 ; F135
        FDB    $0333,$0444,$0555,$0666,$0888,$0222,$05F0,$02F0 ; F145

* brown bricks of the wall that breaks (row 7 in sets 0, 5)
pal_spr_17
        FDB    $0000,$0000,$08A6,$07A4,$0473,$0584,$0351,$0473 ; F155
        FDB    $0242,$0584,$0382,$0141,$0362,$0000,$0000,$0000 ; F165

* crate, lift, belt roller (row 7 in set 1)
pal_spr_18
        FDB    $0000,$0000,$0570,$0996,$0892,$0DEA,$0CC7,$0AB0 ; F175
        FDB    $00BA,$0553,$0665,$0886,$0407,$0007,$0077,$0770 ; F185

* rock, splashing water, GO sign (row 7 in set 2)
pal_spr_19
        FDB    $0000,$0000,$0446,$0779,$088A,$099C,$0067,$03AD ; F195
        FDB    $0664,$050C,$0B0F,$0FFF,$0DBF,$0007,$0DE8,$0886 ; F1A5

* same words as pal_bg_31, not used (in no set)
pal_spr_20
        FDB    $0000,$0080,$0090,$00A0,$00B0,$00C0,$00D0,$0AD6 ; F1B5
        FDB    $08C5,$07A4,$0694,$0584,$0473,$0362,$0352,$0231 ; F1C5

* stone beams and statues of mission 3 (row 7 in set 3)
pal_spr_21
        FDB    $0000,$0000,$0CE8,$0AD6,$08C5,$07A4,$0694,$0584 ; F1D5
        FDB    $0473,$0362,$0352,$0241,$0130,$0DDE,$0778,$0AA3 ; F1E5

* sprite part of the title picture (row 0 in set 4)
pal_spr_22
        FDB    $0000,$0000,$0AF4,$08C1,$06A0,$0471,$0140,$0C90 ; F1F5
        FDB    $0A73,$0842,$0732,$0501,$0000,$0FFF,$0DAF,$083E ; F205

* background palettes, 13 sets of 8 rows
pal_sets_bg
        FDB    pal_bg_01                ; F215  set 0: X $0000-$01FB, mission 0; row 0: street, bushes, posters
        FDB    pal_bg_02                ; F217  row 1: house with the shop and the garage
        FDB    pal_bg_03                ; F219  row 2: stone wall, earth
        FDB    pal_bg_04                ; F21B  row 3: sky and skyline
        FDB    pal_bg_05                ; F21D  row 4: brick house
        FDB    pal_bg_08                ; F21F  row 5: car poster
        FDB    pal_bg_07                ; F221  row 6: shaded side of the brick house (from X $03C0)
        FDB    pal_bg_12                ; F223  row 7: red car in the garage, second poster
        FDB    pal_bg_01                ; F225  set 1: X $01FC-$03FB, mission 0; row 0: street
        FDB    pal_bg_09                ; F227  row 1: iron fence and broken wall at the end
        FDB    pal_bg_10                ; F229  row 2: yard, barrels in the background
        FDB    pal_bg_11                ; F22B  row 3: wall of the yard
        FDB    pal_bg_05                ; F22D  row 4: brick house
        FDB    pal_bg_08                ; F22F  row 5: car poster
        FDB    pal_bg_07                ; F231  row 6: shaded side of the brick house
        FDB    pal_bg_06                ; F233  row 7: poster of the brick house
        FDB    pal_bg_13                ; F235  set 2: X $03FC-$04FB, mission 0; row 0: yellow and black gate of mission 1 (from X $0500)
        FDB    pal_bg_09                ; F237  row 1: iron fence and broken wall, end of mission 0
        FDB    pal_bg_10                ; F239  row 2: yard
        FDB    pal_bg_11                ; F23B  row 3: wall of the yard
        FDB    pal_bg_05                ; F23D  row 4: no visible tile
        FDB    pal_bg_18                ; F23F  row 5: green fence and hole of mission 1
        FDB    pal_bg_19                ; F241  row 6: floor of mission 1
        FDB    pal_bg_06                ; F243  row 7: no visible tile
        FDB    pal_bg_13                ; F245  set 3: X $04FC-$079B, mission 1; row 0: yellow and black gate
        FDB    pal_bg_14                ; F247  row 1: machines; colours 13-15 = lamps of the lift door (b0:5F2B)
        FDB    pal_bg_15                ; F249  row 2: warehouse: walls, crates, ramp
        FDB    pal_bg_16                ; F24B  row 3: pipes
        FDB    pal_bg_17                ; F24D  row 4: red iron stairs
        FDB    pal_bg_18                ; F24F  row 5: green fence and hole in the wall
        FDB    pal_bg_19                ; F251  row 6: floor at the entrance
        FDB    pal_bg_20                ; F253  row 7: no visible tile
        FDB    pal_bg_05                ; F255  set 4: X $079C-$07FB, mission 1; row 0: brick wall behind the warehouse
        FDB    pal_bg_14                ; F257  row 1: machines, lamps of the lift door
        FDB    pal_bg_15                ; F259  row 2: warehouse
        FDB    pal_bg_17                ; F25B  row 3: no visible tile
        FDB    pal_bg_25                ; F25D  row 4: red iron stairs
        FDB    pal_bg_05                ; F25F  row 5: no visible tile
        FDB    pal_bg_20                ; F261  row 6: no visible tile
        FDB    pal_bg_20                ; F263  row 7: dark side of the warehouse, conveyor belt (colours 13-15 rotate, $ED77)
        FDB    pal_bg_05                ; F265  set 5: X $07FC-$088B, missions 1 and 2; row 0: brick wall behind the warehouse
        FDB    pal_bg_14                ; F267  row 1: lamps of the lift door
        FDB    pal_bg_15                ; F269  row 2: warehouse seen from outside
        FDB    pal_bg_17                ; F26B  row 3: no visible tile
        FDB    pal_bg_25                ; F26D  row 4: no visible tile
        FDB    pal_bg_25                ; F26F  row 5: sandy ground of mission 2
        FDB    pal_bg_05                ; F271  row 6: brick house of mission 2 (from X $08D0)
        FDB    pal_bg_20                ; F273  row 7: dark side of the warehouse, conveyor belt
        FDB    pal_bg_05                ; F275  set 6: X $088C-$08FB, mission 2; row 0: brick wall next to the warehouse
        FDB    pal_bg_01                ; F277  row 1: door of the brick house
        FDB    pal_bg_15                ; F279  row 2: warehouse seen from outside
        FDB    pal_bg_17                ; F27B  row 3: no visible tile
        FDB    pal_bg_25                ; F27D  row 4: no visible tile
        FDB    pal_bg_25                ; F27F  row 5: sandy ground
        FDB    pal_bg_05                ; F281  row 6: brick house
        FDB    pal_bg_20                ; F283  row 7: dark side of the warehouse
        FDB    pal_bg_21                ; F285  set 7: X $08FC-$09F3, mission 2; row 0: black parts above and below, rocks behind them
        FDB    pal_bg_01                ; F287  row 1: door of the brick house
        FDB    pal_bg_03                ; F289  row 2: stone wall with posters
        FDB    pal_bg_23                ; F28B  row 3: trees
        FDB    pal_bg_24                ; F28D  row 4: wooden bridge and water
        FDB    pal_bg_25                ; F28F  row 5: sandy ground
        FDB    pal_bg_05                ; F291  row 6: brick house
        FDB    pal_bg_20                ; F293  row 7: no visible tile
        FDB    pal_bg_21                ; F295  set 8: X $09F4-$14FF, mission 2; row 0: rocks, iron bridge, cave
        FDB    pal_bg_22                ; F297  row 1: night sky
        FDB    pal_bg_03                ; F299  row 2: stone wall with posters
        FDB    pal_bg_23                ; F29B  row 3: trees and fence
        FDB    pal_bg_24                ; F29D  row 4: wooden bridge and water
        FDB    pal_bg_25                ; F29F  row 5: sandy ground, path on the rocks
        FDB    pal_bg_36                ; F2A1  row 6: gate the boss comes out of (tiles from b0:5745)
        FDB    pal_bg_20                ; F2A3  row 7: no visible tile
        FDB    pal_bg_26                ; F2A5  set 9: X $1500-$196B, mission 3; row 0: stone: floor and walls of the halls
        FDB    pal_bg_27                ; F2A7  row 1: golden mask at the entrance
        FDB    pal_bg_28                ; F2A9  row 2: fires in the niches (moving, b4:7EB5)
        FDB    pal_bg_29                ; F2AB  row 3: statues and closed arches
        FDB    pal_bg_30                ; F2AD  row 4: spikes
        FDB    pal_bg_31                ; F2AF  row 5: red carpet
        FDB    pal_bg_32                ; F2B1  row 6: golden dragon
        FDB    pal_bg_33                ; F2B3  row 7: blue jewel of the dragon
        FDB    pal_bg_35                ; F2B5  set 10: title page (b0:4ABF); row 0: title picture
        FDB    pal_blank                ; F2B7  row 1: black
        FDB    pal_blank                ; F2B9  row 2: black
        FDB    pal_blank                ; F2BB  row 3: black
        FDB    pal_blank                ; F2BD  row 4: black
        FDB    pal_blank                ; F2BF  row 5: black
        FDB    pal_blank                ; F2C1  row 6: black
        FDB    pal_blank                ; F2C3  row 7: black
        FDB    pal_bg_26                ; F2C5  set 11: X $196C on, mission 3; row 0: stone: floor and walls
        FDB    pal_bg_27                ; F2C7  row 1: as in set 9
        FDB    pal_bg_34                ; F2C9  row 2: grey gate at the end (b0:5835), the only change against set 9
        FDB    pal_bg_29                ; F2CB  row 3: as in set 9
        FDB    pal_bg_30                ; F2CD  row 4: spikes
        FDB    pal_bg_31                ; F2CF  row 5: red carpet
        FDB    pal_bg_32                ; F2D1  row 6: golden dragon
        FDB    pal_bg_33                ; F2D3  row 7: blue jewel of the dragon
        FDB    pal_bg_37                ; F2D5  set 12: staff roll (b3:75D0); row 0: white letters
        FDB    pal_bg_38                ; F2D7  row 1: yellow letters
        FDB    pal_bg_39                ; F2D9  row 2: light blue letters
        FDB    pal_blank                ; F2DB  row 3: black
        FDB    pal_blank                ; F2DD  row 4: black
        FDB    pal_blank                ; F2DF  row 5: black
        FDB    pal_blank                ; F2E1  row 6: black
        FDB    pal_blank                ; F2E3  row 7: black

* Background palettes, 16 words $0GRB per row. This one is black and fills the unused rows of the sprite set 4 and the background sets 10 and 12
pal_blank
        FDB    $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; F2E5
        FDB    $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; F2F5

* street of mission 0, door of mission 2 (row 0 in sets 0, 1, row 1 in sets 6, 7)
pal_bg_01
        FDB    $0000,$0000,$0311,$0411,$0623,$0812,$0333,$0444 ; F305
        FDB    $0555,$0541,$0030,$0666,$0777,$0888,$0999,$0222 ; F315

* house with the shop (row 1 in set 0)
pal_bg_02
        FDB    $0000,$0000,$08A7,$0796,$0685,$0574,$0463,$0352 ; F325
        FDB    $08C5,$07B4,$06A3,$0482,$0271,$0BFA,$08C7,$0AD9 ; F335

* stone wall with posters (row 2 in sets 0, 7, 8)
pal_bg_03
        FDB    $0000,$0241,$0319,$076D,$054E,$0000,$0131,$0351 ; F345
        FDB    $0361,$0472,$0582,$06A4,$08B5,$09C6,$0BD8,$0DF9 ; F355

* sky and skyline (row 3 in set 0)
pal_bg_04
        FDB    $0000,$0545,$0656,$0878,$0A9A,$0EDE,$0CAC,$0000 ; F365
        FDB    $0434,$0323,$0319,$0CBF,$0A9E,$087C,$076D,$054E ; F375

* brick houses and brick walls (row 0 in sets 4, 5, 6, row 4 in sets 0, 1, 2, row 5 in set 4, row 6 in sets 5, 6, 7)
pal_bg_05
        FDB    $0000,$0000,$0242,$0362,$0584,$0473,$0334,$08A6 ; F385
        FDB    $0777,$0666,$0556,$0445,$0889,$099A,$0692,$07A4 ; F395

* poster of the brick house, mission 0 (row 7 in sets 1, 2)
pal_bg_06
        FDB    $0000,$0000,$0BBB,$08B5,$0AE7,$0463,$0584,$0250 ; F3A5
        FDB    $0140,$0131,$0DDD,$0444,$08C6,$0888,$03B5,$0795 ; F3B5

* shaded side of the brick house (row 6 in sets 0, 1)
pal_bg_07
        FDB    $0000,$0000,$0020,$0130,$0241,$0251,$0362,$0582 ; F3C5
        FDB    $0222,$0333,$0444,$0555,$0666,$0777,$0888,$0665 ; F3D5

* car poster (row 5 in sets 0, 1)
pal_bg_08
        FDB    $0000,$0000,$0FFF,$0DDD,$0CCC,$0BBB,$0AAA,$0999 ; F3E5
        FDB    $0888,$0EEE,$0666,$0508,$0444,$09D3,$070D,$02B5 ; F3F5

* iron fence and broken wall (row 1 in sets 1, 2)
pal_bg_09
        FDB    $0000,$0EFB,$0BD8,$09B7,$08A5,$0795,$0573,$0362 ; F405
        FDB    $0140,$0000,$0333,$0444,$0555,$0666,$0777,$0AAA ; F415

* yard at the end of mission 0 (row 2 in sets 1, 2)
pal_bg_10
        FDB    $0000,$0000,$0574,$0241,$0372,$0392,$0685,$04A2 ; F425
        FDB    $05C3,$0222,$0333,$0444,$0555,$0666,$0777,$0888 ; F435

* wall of the yard (row 3 in sets 1, 2)
pal_bg_11
        FDB    $0000,$0000,$0573,$0342,$0453,$0564,$0683,$0675 ; F445
        FDB    $0786,$0222,$0333,$0444,$0555,$0666,$0777,$0776 ; F455

* red car in the garage (row 7 in set 0)
pal_bg_12
        FDB    $0000,$00F0,$0060,$00D0,$0080,$00A0,$00B0,$0000 ; F465
        FDB    $09D0,$0040,$06F4,$0999,$0555,$0444,$0333,$0222 ; F475

* yellow and black gate (row 0 in sets 2, 3)
pal_bg_13
        FDB    $0000,$0000,$0CC4,$0992,$0CC8,$0222,$0555,$0777 ; F485
        FDB    $0888,$0BBB,$0333,$0A56,$0666,$0D7C,$0660,$0999 ; F495

* machines (row 1 in sets 3, 4, 5)
pal_bg_14
        FDB    $0000,$0000,$0231,$0342,$0453,$0564,$0675,$0120 ; F4A5
        FDB    $00F0,$0770,$0778,$087B,$0CCC,$0777,$0777,$0777 ; F4B5

* warehouse (row 2 in sets 3, 4, 5, 6)
pal_bg_15
        FDB    $0000,$0000,$0785,$0570,$0896,$09A6,$0AB7,$0996 ; F4C5
        FDB    $0CC8,$0665,$0777,$0887,$0988,$0775,$05C6,$0553 ; F4D5

* pipes (row 3 in set 3)
pal_bg_16
        FDB    $0000,$0000,$0222,$0656,$0777,$0989,$0BAB,$0665 ; F4E5
        FDB    $0EDE,$0554,$0443,$0332,$0794,$0434,$0561,$0AC4 ; F4F5

* red iron stairs (row 3 in sets 4, 5, 6, row 4 in set 3)
pal_bg_17
        FDB    $0000,$0000,$0AA8,$0997,$0776,$0554,$03A2,$0271 ; F505
        FDB    $0281,$04C3,$0131,$0251,$0DCD,$0BAB,$0888,$0555 ; F515

* green fence and hole in the wall (row 5 in sets 2, 3)
pal_bg_18
        FDB    $0000,$0EFB,$0BC8,$09B7,$08A5,$0795,$0573,$0352 ; F525
        FDB    $0140,$0000,$0462,$0B28,$0725,$0C5A,$0522,$0827 ; F535

* floor at the entrance of mission 1 (row 6 in sets 2, 3)
pal_bg_19
        FDB    $0000,$0000,$0340,$0665,$0666,$0776,$0886,$0997 ; F545
        FDB    $0670,$0450,$0060,$0AA8,$0BCB,$0888,$0470,$0444 ; F555

* side of the warehouse, conveyor belt (row 6 in set 4, row 7 in sets 3, 4, 5, 6, 7, 8)
pal_bg_20
        FDB    $0000,$0000,$0757,$08A7,$0999,$0007,$0553,$0243 ; F565
        FDB    $0554,$0665,$0777,$0886,$0988,$0607,$0608,$0639 ; F575

* rocks of mission 2 (row 0 in sets 7, 8)
pal_bg_21
        FDB    $0000,$0000,$0333,$0343,$0443,$0544,$0656,$0766 ; F585
        FDB    $0987,$0A97,$0996,$0BA8,$0746,$0A78,$0B99,$0524 ; F595

* night sky (row 1 in set 8)
pal_bg_22
        FDB    $0000,$0000,$0577,$0115,$0068,$0057,$0800,$0C00 ; F5A5
        FDB    $0D90,$0465,$0079,$008A,$0098,$0007,$089E,$0F9F ; F5B5

* trees (row 3 in sets 7, 8)
pal_bg_23
        FDB    $0000,$0000,$0342,$0553,$0674,$0784,$0894,$0AB5 ; F5C5
        FDB    $0603,$0AB6,$0803,$0604,$0503,$0D90,$0B20,$0403 ; F5D5

* wooden bridge, water (row 4 in sets 7, 8)
pal_bg_24
        FDB    $0000,$0662,$0664,$0785,$0AB6,$0440,$0784,$0453 ; F5E5
        FDB    $0563,$0775,$09C5,$0896,$0894,$09B5,$000C,$0000 ; F5F5

* sandy ground (row 4 in sets 4, 5, 6, row 5 in sets 5, 6, 7, 8)
pal_bg_25
        FDB    $0000,$0662,$0664,$0553,$09B6,$0440,$0885,$0453 ; F605
        FDB    $0563,$0775,$0774,$0886,$0DE8,$0884,$0000,$0333 ; F615

* stone rooms of mission 3 (row 0 in sets 9, 11)
pal_bg_26
        FDB    $0000,$0000,$0CE8,$0AD6,$08C5,$07A4,$0694,$0584 ; F625
        FDB    $0473,$0362,$0352,$0241,$0130,$0DDE,$0778,$0AAB ; F635

* golden mask (row 1 in sets 9, 11)
pal_bg_27
        FDB    $0000,$0000,$0FF9,$0CE7,$0AD6,$08B5,$07A4,$0694 ; F645
        FDB    $0583,$0472,$0352,$0241,$0130,$0BE7,$0AC5,$0CF9 ; F655

* fires (row 2 in set 9)
pal_bg_28
        FDB    $0000,$0000,$00F0,$00A0,$0050,$0EF0,$09F0,$0FFF ; F665
        FDB    $0CF0,$0222,$0444,$0333,$0666,$0555,$0778,$099A ; F675

* statues and arches (row 3 in sets 9, 11)
pal_bg_29
        FDB    $0000,$0000,$0CE8,$0AD6,$08C5,$07A4,$0694,$0453 ; F685
        FDB    $0473,$0564,$0786,$0241,$0675,$0BCA,$09A8,$0897 ; F695

* spikes (row 4 in sets 9, 11)
pal_bg_30
        FDB    $0000,$0000,$0223,$0334,$0445,$0556,$0667,$0889 ; F6A5
        FDB    $0778,$0AAB,$099A,$0BBC,$0CCD,$0000,$0000,$0000 ; F6B5

* red carpet (row 5 in sets 9, 11)
pal_bg_31
        FDB    $0000,$0080,$0090,$00A0,$00B0,$00C0,$00D0,$0AD6 ; F6C5
        FDB    $08C5,$07A4,$0694,$0584,$0473,$0362,$0352,$0231 ; F6D5

* golden dragon (row 6 in sets 9, 11)
pal_bg_32
        FDB    $0000,$0000,$0FFD,$0FF3,$0BE2,$08D4,$09B5,$08B5 ; F6E5
        FDB    $0795,$0684,$0573,$0463,$0352,$0131,$0FF9,$01F2 ; F6F5

* blue jewel of the dragon, differs from pal_bg_32 in colours 7 and 15 (row 7 in sets 9, 11)
pal_bg_33
        FDB    $0000,$0000,$0FFD,$0FF3,$0BE2,$08D4,$09B5,$0F8E ; F705
        FDB    $0795,$0684,$0573,$0463,$0352,$0131,$0FF9,$0A2E ; F715

* grey gate of the last hall (row 2 in set 11)
pal_bg_34
        FDB    $0000,$0000,$0332,$0443,$0554,$0665,$0776,$0887 ; F725
        FDB    $0998,$0AA9,$0DDC,$0BBA,$0DDF,$0FDF,$00B4,$06F8 ; F735

* title picture, same words as pal_spr_22 (row 0 in set 10)
pal_bg_35
        FDB    $0000,$0000,$0AF4,$08C1,$06A0,$0471,$0140,$0C90 ; F745
        FDB    $0A73,$0842,$0732,$0501,$0000,$0FFF,$0DAF,$083E ; F755

* iron gate of the boss, mission 2 section 4 (row 6 in set 8)
pal_bg_36
        FDB    $0000,$0000,$0334,$0778,$0445,$0555,$0667,$0667 ; F765
        FDB    $0333,$0666,$0567,$0FFF,$0DBF,$0334,$0DE8,$0886 ; F775

* staff roll: white (row 0 in set 12)
pal_bg_37
        FDB    $0000,$0FFF,$0BBB,$0666,$0000,$0999,$0444,$0000 ; F785
        FDB    $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; F795

* staff roll: yellow (row 1 in set 12)
pal_bg_38
        FDB    $0000,$0FFA,$0BBB,$0666,$0000,$0999,$0444,$0000 ; F7A5
        FDB    $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; F7B5

* staff roll: light blue (row 2 in set 12)
pal_bg_39
        FDB    $0000,$0FAF,$0BBB,$0666,$0000,$0999,$0444,$0000 ; F7C5
        FDB    $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; F7D5

* text palettes, one set of 8 rows
pal_sets_fg
        FDB    pal_fg_00                ; F7E5  row 0: nearly all texts: score, credits, messages; clock, energy bar of player 2
        FDB    pal_fg_02                ; F7E7  row 1: title letters, loaded in 6 steps of brightness by $FFB5
        FDB    pal_fg_05                ; F7E9  row 2: pictures of the players in front of the lives
        FDB    pal_fg_06                ; F7EB  row 3: blinking sign (b5:726F)
        FDB    pal_fg_03                ; F7ED  row 4: letters while a name is entered (b3:6D75)
        FDB    pal_fg_04                ; F7EF  row 5: NAME of player 1 in the name entry (b5:62F5)
        FDB    pal_fg_01                ; F7F1  row 6: energy bar of player 1
        FDB    pal_fg_07                ; F7F3  row 7: title letters, same treatment as row 1

* Text palettes, 16 words $0GRB per row, colour 0 is transparent. Here: row 0, white letters, colour 10 red
pal_fg_00
        FDB    $0000,$0000,$0FFF,$0FFB,$0756,$0FAF,$0709,$0D3D ; F7F5
        FDB    $0EEF,$00AD,$00F0,$0000,$0A9C,$068A,$000B,$0FDF ; F805

* row 6: like row 0, but colour 10 is blue (energy bar of player 1)
pal_fg_01
        FDB    $0000,$0000,$0FFF,$0FFB,$0756,$0FAF,$0709,$0D3D ; F815
        FDB    $0EEF,$00AD,$000F,$0000,$0A9C,$068A,$000B,$0FDF ; F825

* row 1: letters of the title, final brightness
pal_fg_02
        FDB    $0000,$0FFA,$0FFD,$0FFF,$0020,$0231,$0241,$0251 ; F835
        FDB    $0372,$0483,$0594,$0693,$07B4,$0AD6,$0DF7,$0000 ; F845

* row 4: like row 0 with yellow letters
pal_fg_03
        FDB    $0000,$0000,$0FF0,$0FFB,$0756,$0FAF,$0709,$0D3D ; F855
        FDB    $0EEF,$00AD,$00F0,$0000,$0A9C,$068A,$000B,$0FDF ; F865

* row 5: like row 0 with red letters
pal_fg_04
        FDB    $0000,$0000,$00F0,$0FFB,$0756,$0FAF,$0709,$0D3D ; F875
        FDB    $0EEF,$00AD,$00F0,$0000,$0A9C,$068A,$000B,$0FDF ; F885

* row 2: pictures of the two players
pal_fg_05
        FDB    $0000,$0BFA,$07D7,$0484,$0217,$0419,$031F,$0000 ; F895
        FDB    $0932,$0050,$03A3,$0AF3,$06E6,$031F,$0DFA,$05C5 ; F8A5

* row 3: the blinking sign
pal_fg_06
        FDB    $0000,$0F77,$0C44,$0922,$0FD7,$0DB5,$0000,$0000 ; F8B5
        FDB    $0FFB,$00F0,$00FE,$0FFF,$0000,$0000,$0000,$0000 ; F8C5

* row 7: letters of the title, same words as row 1
pal_fg_07
        FDB    $0000,$0FFA,$0FFD,$0FFF,$0020,$0231,$0241,$0251 ; F8D5
        FDB    $0372,$0483,$0594,$0693,$07B4,$0AD6,$0DF7,$0000 ; F8E5

* end of the data; unused area
        FCB    $F5                      ; F8F5  low byte of its own address, see $E06C
        FCB    $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F8F6
