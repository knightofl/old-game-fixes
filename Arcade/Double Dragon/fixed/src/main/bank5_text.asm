* bank5_text - starts at $5FFF

* Prints text A (b0-b5) of the table at b5:6104 to the text layer; b7 of A prints spaces instead, which erases it
* Text: colour, address word, characters. Codes: 0 end, 1 new address, 2 + word move, 3 new colour (address goes on), 4 + n delay per character, 5 delay off, 6 + word tile offset
text_print
        PSHS   U,Y,X,DP,B,A,CC          ; 5FFF 347f
        LEAS   <<-$0F,S                 ; 6001 3271  15 bytes of work area, U points at it
        TFR    S,U                      ; 6003 1f43
        STA    <<7,U                    ; 6005 a747  +7 = message with the erase flag in b7
        ANDA   #$3F                     ; 6007 843f  b6 is not used here (msg_slots marks other calls with it)
        LSLA                            ; 6009 48
        LDX    #text_table              ; 600A 8e6104  b7 of A = erase: spaces are printed instead of the characters
        LDY    A,X                      ; 600D 10ae86  Y = text
        CLR    <<2,U                    ; 6010 6f42  no delay, tile offset 0
        CLR    <<$0C,U                  ; 6012 6f4c
        CLR    <<$0D,U                  ; 6014 6f4d
        CLRB                            ; 6016 5f  B = 0: an address follows the colour
b5_loc_6017
        LDA    ,Y+                      ; 6017 a6a0
        RORA                            ; 6019 46  colour 0-7 to b7-5
        RORA                            ; 601A 46
        RORA                            ; 601B 46
        RORA                            ; 601C 46
        ANDA   #$E0                     ; 601D 84e0
        STA    <<8,U                    ; 601F a748  +8 = colour byte for text_put_char
        TSTB                            ; 6021 5d  B is not 0 after control 3: keep the address, take only a new attribute
        BNE    b5_loc_6026              ; 6022 2602
b5_loc_6024
        LDX    ,Y++                     ; 6024 aea1  X = VRAM address
b5_loc_6026
        LDB    ,Y+                      ; 6026 e6a0
        CMPB   #$00                     ; 6028 c100  control 0: end
        BEQ    b5_loc_6067              ; 602A 273b
        CMPB   #$01                     ; 602C c101  control 1: new VRAM address
        BEQ    b5_loc_6024              ; 602E 27f4
        CMPB   #$03                     ; 6030 c103  control 3: new attribute
        BNE    b5_loc_6038              ; 6032 2604
        LDB    #$01                     ; 6034 c601  control 3 occurs in no message: B = 1 skips the address
        BRA    b5_loc_6017              ; 6036 20df
b5_loc_6038
        CMPB   #$02                     ; 6038 c102  control 2: move the VRAM address
        BNE    b5_loc_6044              ; 603A 2608
        TFR    X,D                      ; 603C 1f10  control 2 occurs in no message
        ADDD   ,Y++                     ; 603E e3a1
        TFR    D,X                      ; 6040 1f01
        BRA    b5_loc_6026              ; 6042 20e2
b5_loc_6044
        CMPB   #$05                     ; 6044 c105  control 5: delay off
        BNE    b5_loc_604C              ; 6046 2604
        CLR    <<2,U                    ; 6048 6f42  control 5 occurs in no message
        BRA    b5_loc_6026              ; 604A 20da
b5_loc_604C
        CMPB   #$04                     ; 604C c104  control 4: delay of n frames after every character
        BNE    b5_loc_6058              ; 604E 2608
        COM    <<2,U                    ; 6050 6342  b7 of +2 = delay on; a second code 04 would switch it off. Only message $1E uses it
        LDB    ,Y+                      ; 6052 e6a0
        STB    <<5,U                    ; 6054 e745  +5 = frames per character
        BRA    b5_loc_6026              ; 6056 20ce
b5_loc_6058
        CMPB   #$06                     ; 6058 c106  control 6: offset added to every tile code
        BNE    b5_loc_6062              ; 605A 2606
        LDD    ,Y++                     ; 605C eca1  control 6 occurs in no message
        STD    <<$0C,U                  ; 605E ed4c
        BRA    b5_loc_6026              ; 6060 20c4
b5_loc_6062
        JSR    text_put_char            ; 6062 bd606b  every other code is a character
        BRA    b5_loc_6026              ; 6065 20bf
b5_loc_6067
        LEAS   <<$0F,S                  ; 6067 326f
        PULS   CC,A,B,DP,X,Y,U,PC       ; 6069 35ff

* Write character B to VRAM at X and advance X by one cell. U = work area of text_print or print_number: +2 b7 delay on, +5 frames of delay,
* +7 b7 erase, +8 colour in b7-5, +$0C word added to the tile code
text_put_char
        LDA    <<7,U                    ; 606B a647  b7 = erase
        BPL    b5_loc_6071              ; 606D 2a02
        LDB    #$20                     ; 606F c620  print a space instead
b5_loc_6071
        SUBB   #$20                     ; 6071 c020  the font starts at tile 0 with the space
        CLRA                            ; 6073 4f
        ADDD   <<$0C,U                  ; 6074 e34c  tile number + offset
        ORA    <<8,U                    ; 6076 aa48  colour in b7-5, b2-0 = b10-8 of the tile number
        STD    ,X++                     ; 6078 ed81  next cell to the right
        TST    <<2,U                    ; 607A 6d42
        BPL    b5_loc_6083              ; 607C 2a05
        LDA    <<5,U                    ; 607E a645  letter by letter: the ending text only
        JSR    far_delay_frames         ; 6080 bdfe23
b5_loc_6083
        RTS                             ; 6083 39

* Draw the fixed parts of the display at the start of a mission ($82FF): score labels (message 0), frame, scores and player pictures.
* Prints number fields 0 (player 1) and 1 (high score), but not 5 (player 2): his score stays on the screen from the mission before.
hud_draw
        LDA    #$00                     ; 6084 8600  message $00
        LBSR   text_print               ; 6086 17ff76
        LBSR   fg_fill_border           ; 6089 170041
b5_loc_608C
        JSR    print_number             ; 608C bd6447  number fields 0 and 1
        INCA                            ; 608F 4c
        CMPA   #$02                     ; 6090 8102  two fields: 0 and 1
        BCS    b5_loc_608C              ; 6092 25f8

* Draw the pictures in front of the lives at the bottom, 2 x 2 tiles: player 1 in row 28, column 2 ($1F04), player 2 in column 22 ($1F2C)
hud_draw_marks
        LDX    #fg_vram+$704            ; 6094 8e1f04
        LDY    #hud_mark_tiles          ; 6097 108e60c5  per row: right player, left player, twice
        LDA    #$42                     ; 609B 8642  colour 2, tiles $2D7-$2DE
        LDB    ,Y+                      ; 609D e6a0  upper row: player 2, left tile
        STD    <$28,X                   ; 609F ed8828
        LDB    ,Y+                      ; 60A2 e6a0  player 1, left tile
        STD    ,X++                     ; 60A4 ed81
        LDB    ,Y+                      ; 60A6 e6a0  player 2, right tile
        STD    <$28,X                   ; 60A8 ed8828
        LDB    ,Y+                      ; 60AB e6a0  player 1, right tile
        STD    ,X++                     ; 60AD ed81
        LEAX   <$3C,X                   ; 60AF 30883c  next text row (64 bytes minus the 4 done)
        LDB    ,Y+                      ; 60B2 e6a0  lower row, same order
        STD    <$28,X                   ; 60B4 ed8828
        LDB    ,Y+                      ; 60B7 e6a0
        STD    ,X++                     ; 60B9 ed81
        LDB    ,Y+                      ; 60BB e6a0  player 2, right tile
        STD    <$28,X                   ; 60BD ed8828
        LDB    ,Y+                      ; 60C0 e6a0  player 1, right tile
        STD    ,X                       ; 60C2 ed84
        RTS                             ; 60C4 39
hud_mark_tiles
        FCB    $D9,$D7,$DA,$D8,$DD,$DB,$DE,$DC ; 60C5  low bytes of the tiles: player 2, 1, 2, 1 of the upper row, then the lower row

* Black frame: fill rows 1 and 30 and columns 0 and 31 of the text layer with tile $062, which hides the edges of the scrolling picture
fg_fill_border
        LEAS   <<-1,S                   ; 60CD 327f
        LDB    #$20                     ; 60CF c620  32 columns
        STB    ,S                       ; 60D1 e7e4
        LDX    #fg_vram+$42             ; 60D3 8e1842  row 1, column 1
        LDY    #fg_vram+$782            ; 60D6 108e1f82  row 30, column 1
b5_loc_60DA
        LDD    #$0062                   ; 60DA cc0062  colour 0, tile $062; 32 cells from column 1 on: the last one is column 0 of the next row
        STD    ,X++                     ; 60DD ed81
        STD    ,Y++                     ; 60DF eda1
        DEC    ,S                       ; 60E1 6ae4
        BNE    b5_loc_60DA              ; 60E3 26f5
        LDX    #fg_vram                 ; 60E5 8e1800  column 0
        LDY    #fg_vram+$3E             ; 60E8 108e183e  column 31
        LDB    #$20                     ; 60EC c620  32 rows
        STB    ,S                       ; 60EE e7e4
b5_loc_60F0
        LDD    #$0062                   ; 60F0 cc0062
        STD    ,X                       ; 60F3 ed84
        STD    ,Y                       ; 60F5 eda4
        LEAX   <$40,X                   ; 60F7 308840  next row
        LEAY   <$40,Y                   ; 60FA 31a840
        DEC    ,S                       ; 60FD 6ae4
        BNE    b5_loc_60F0              ; 60FF 26ef
        LEAS   <<1,S                    ; 6101 3261
        RTS                             ; 6103 39
