* bank5_b5_text_data - starts at $6104

* Text messages, index = b5-0 of A in the call of $5FFF. Screen: 32 x 32 cells of 8 pixels, one word per cell, address = $1800 + row * 64 + column * 2.
* A message: colour 0-7 (goes to b7-5 of the first byte of the cell), address word, then characters and control codes:
* 00 end, 01 new address follows (same colour), 02 word added to the address, 03 new colour, address goes on, 04 n wait n frames after every
* character, 05 wait off, 06 word added to the tile codes. Only 00, 01 and 04 occur in the messages below.
* Calls from the fixed ROM go through $FEB0 or $FC50, from bank 3 through $FFC9. "row, column" below are the position of the first character.
text_table
        FDB    text_hud_labels          ; 6104  $00 labels of the score line, by hud_draw at the start of a mission
        FDB    text_credit              ; 6106  $01 CREDIT, credit_draw $8431: start page and opening scenes
        FDB    text_push_start          ; 6108  $02 PUSH START BUTTON, start page $8197
        FDB    text_one_player_only     ; 610A  $03 1 PLAYER ONLY, start page $81AB with one credit
        FDB    text_one_or_two          ; 610C  $04 ONE OR TWO PLAYERS, start page $81B4 with more credits
        FDB    text_start               ; 610E  $05 START, never printed
        FDB    text_copyright           ; 6110  $06 copyright line, title page $8106
        FDB    text_insert_coin         ; 6112  $07 INSERT COIN, title page $8110
        FDB    text_get_ready           ; 6114  $08 GET READY!, never printed
        FDB    text_game_over_p1        ; 6116  $09 GAME OVER left, $882F blinking and $88AB
        FDB    text_game_over_p2        ; 6118  $0A GAME OVER right, $8832 blinking and $88B4
        FDB    text_insert_coin_p1      ; 611A  $0B INSERT COIN left, $8830 blinking; with b7 it is also the eraser for GAME OVER and CONTINUE
        FDB    text_insert_coin_p2      ; 611C  $0C INSERT COIN right, $8833 blinking, also the eraser
        FDB    text_player1             ; 611E  $0D PLAYER1, never printed
        FDB    text_player2             ; 6120  $0E PLAYER2, never printed
        FDB    text_lets_fight          ; 6122  $0F LET'S FIGHT, exit_m3_2p_step1 $B08D before the final duel
        FDB    text_mission1            ; 6124  $10 MISSION 1, opening scene $B3AA, erased by $854A
        FDB    text_mission2            ; 6126  $11 MISSION 2, end of the mission before, $AF34
        FDB    text_mission3            ; 6128  $12 MISSION 3, on the way to the lift, $AFAB
        FDB    text_mission4            ; 612A  $13 MISSION 4, end of mission 3 $AF34 and opening scene $B3AA
        FDB    text_bonus_point         ; 612C  $14 BONUS POINT, stage_end $8597
        FDB    text_bonus_3000          ; 612E  $15 bonus after mission 1, $8594
        FDB    text_bonus_5000          ; 6130  $16 bonus after mission 2
        FDB    text_bonus_8000          ; 6132  $17 bonus after mission 3
        FDB    text_push_1p             ; 6134  $18 PUSH 1P, $8831 blinking when a credit is there
        FDB    text_push_2p             ; 6136  $19 PUSH 2P, $8834 and $8835 blinking when a credit is there
        FDB    text_invade_base         ; 6138  $1A INVADE THE ENEMYS BASE., mission 3 between its two sections, $AF30
        FDB    text_name_p1             ; 613A  $1B NAME left, name entry b3:6C7F
        FDB    text_name_p2             ; 613C  $1C NAME right, name entry b3:6C86
        FDB    text_rank_zeros          ; 613E  $1D last digits of the score table, never printed
        FDB    text_ending              ; 6140  $1E MAY YOU LIVE HAPPILY FOREVER., last page of the staff roll b3:7403
        FDB    text_time_over           ; 6142  $1F TIME OVER, clock_update b5:657F
        FDB    text_japan_only          ; 6144  $20 THIS GAME IS FOR USE IN JAPAN ONLY, never printed by this ROM
        FDB    text_continue_p1         ; 6146  $21 CONTINUE left, continue_blink $8948
        FDB    text_continue_p2         ; 6148  $22 CONTINUE right, continue_blink $894C

* Score line in row 2: 1P 000000 HI 000000 2P 000000. The single zeros are the last digits; print_number writes over them.
text_hud_labels
        FCB    $00                      ; 614A
        FDB    $1884                    ; 614B  row 2, column 2
        FCC    /1P/                     ; 614D
        FCB    $01                      ; 614F
        FDB    $1894                    ; 6150  column 10, last digit of the score of player 1
        FCC    /0/                      ; 6152
        FCB    $01                      ; 6153
        FDB    $1898                    ; 6154  column 12
        FCC    /HI/                     ; 6156
        FCB    $01                      ; 6158
        FDB    $18A6                    ; 6159  column 19, last digit of the high score
        FCC    /0/                      ; 615B
        FCB    $01                      ; 615C
        FDB    $18AA                    ; 615D  column 21
        FCC    /2P/                     ; 615F
        FCB    $01                      ; 6161
        FDB    $18BA                    ; 6162  column 29, last digit of the score of player 2
        FCC    /0/                      ; 6164
        FCB    $00                      ; 6165
text_credit
        FCB    $00                      ; 6166
        FDB    $1F56                    ; 6167  row 29, column 11; the number (field 4) follows in column 18
        FCC    /CREDIT/                 ; 6169
        FCB    $00                      ; 616F
text_push_start
        FCB    $00                      ; 6170
        FDB    $1ED0                    ; 6171  row 27, column 8; blinks in turn with message $03 or $04
        FCC    /PUSH START BUTTON/      ; 6173
        FCB    $00                      ; 6184
text_one_player_only
        FCB    $00                      ; 6185
        FDB    $1ED0                    ; 6186  row 27, column 8
        FCC    /1 PLAYER ONLY/          ; 6188
        FCB    $00                      ; 6195
text_one_or_two
        FCB    $00                      ; 6196
        FDB    $1ED0                    ; 6197  row 27, column 8
        FCC    /ONE OR TWO PLAYERS/     ; 6199
        FCB    $00                      ; 61AB
text_start
        FCB    $00                      ; 61AC
        FDB    $1B26                    ; 61AD  row 12, column 19
        FCC    /START/                  ; 61AF
        FCB    $00                      ; 61B4
text_copyright
        FCB    $00                      ; 61B5
        FDB    $1F46                    ; 61B6  row 29, column 3
        FCB    $87                      ; 61B8  code $87 = copyright sign
        FCC    / 1987 TAITO CORPORATION/ ; 61B9
        FCB    $00                      ; 61D0
text_insert_coin
        FCB    $00                      ; 61D1
        FDB    $1ED6                    ; 61D2  row 27, column 11
        FCC    /INSERT COIN/            ; 61D4
        FCB    $00                      ; 61DF
text_get_ready
        FCB    $00                      ; 61E0
        FDB    $1B1A                    ; 61E1  row 12, column 13
        FCC    /GET READY!/             ; 61E3
        FCB    $00                      ; 61ED
text_game_over_p1
        FCB    $00                      ; 61EE
        FDB    $1904                    ; 61EF  row 4, column 2: below the score of player 1
        FCC    /GAME OVER/              ; 61F1
        FCB    $00                      ; 61FA
text_game_over_p2
        FCB    $00                      ; 61FB
        FDB    $1928                    ; 61FC  row 4, column 20: below the score of player 2
        FCC    /GAME OVER/              ; 61FE
        FCB    $00                      ; 6207
text_insert_coin_p1
        FCB    $00                      ; 6208
        FDB    $1904                    ; 6209  row 4, column 2, the longest text of this place, therefore used to erase the others
        FCC    /INSERT COIN/            ; 620B
        FCB    $00                      ; 6216
text_insert_coin_p2
        FCB    $00                      ; 6217
        FDB    $1928                    ; 6218  row 4, column 20
        FCC    /INSERT COIN/            ; 621A
        FCB    $00                      ; 6225
text_player1
        FCB    $00                      ; 6226
        FDB    $1B0A                    ; 6227  row 12, column 5
        FCC    /PLAYER1/                ; 6229
        FCB    $00                      ; 6230
text_player2
        FCB    $00                      ; 6231
        FDB    $1B0A                    ; 6232  row 12, column 5
        FCC    /PLAYER2/                ; 6234
        FCB    $00                      ; 623B
text_lets_fight
        FCB    $00                      ; 623C
        FDB    $1A4A                    ; 623D  row 9, column 5
        FCC    /LET'S  FIGHT/           ; 623F
        FCB    $01                      ; 624B
        FDB    $1B0A                    ; 624C  row 12, column 5
        FCC    /1PLAYER  VS  2PLAYER/   ; 624E
        FCB    $00                      ; 6262
text_mission1
        FCB    $00                      ; 6263
        FDB    $1B12                    ; 6264  row 12, column 9, like all MISSION texts: one eraser fits all
        FCC    /MISSION 1/              ; 6266
        FCB    $00                      ; 626F
text_mission2
        FCB    $00                      ; 6270
        FDB    $1B12                    ; 6271  row 12, column 9
        FCC    /MISSION 2/              ; 6273
        FCB    $00                      ; 627C
text_mission3
        FCB    $00                      ; 627D
        FDB    $1B12                    ; 627E  row 12, column 9
        FCC    /MISSION 3/              ; 6280
        FCB    $00                      ; 6289
text_mission4
        FCB    $00                      ; 628A
        FDB    $1B12                    ; 628B  row 12, column 9
        FCC    /MISSION 4/              ; 628D
        FCB    $00                      ; 6296
text_bonus_point
        FCB    $00                      ; 6297
        FDB    $1B0A                    ; 6298  row 12, column 5; the value stands behind it
        FCC    /BONUS POINT/            ; 629A
        FCB    $00                      ; 62A5
text_bonus_3000
        FCB    $00                      ; 62A6
        FDB    $1B24                    ; 62A7  row 12, column 18
        FCC    /3000!!/                 ; 62A9
        FCB    $00                      ; 62AF
text_bonus_5000
        FCB    $00                      ; 62B0
        FDB    $1B24                    ; 62B1  row 12, column 18
        FCC    /5000!!/                 ; 62B3
        FCB    $00                      ; 62B9
text_bonus_8000
        FCB    $00                      ; 62BA
        FDB    $1B24                    ; 62BB  row 12, column 18
        FCC    /8000!!/                 ; 62BD
        FCB    $00                      ; 62C3
text_push_1p
        FCB    $00                      ; 62C4
        FDB    $1904                    ; 62C5  row 4, column 2
        FCC    /PUSH 1P/                ; 62C7
        FCB    $00                      ; 62CE
text_push_2p
        FCB    $00                      ; 62CF
        FDB    $1928                    ; 62D0  row 4, column 20
        FCC    /PUSH 2P/                ; 62D2
        FCB    $00                      ; 62D9
text_invade_base
        FCB    $00                      ; 62DA
        FDB    $1A4A                    ; 62DB  row 9, column 5
        FCC    /INVADE THE ENEMYS BASE./ ; 62DD
        FCB    $00                      ; 62F4
text_name_p1
        FCB    $05                      ; 62F5  colour 5
        FDB    $1904                    ; 62F6  row 4, column 2; the letters follow from column 7 (b3:6D62)
        FCC    /NAME/                   ; 62F8
        FCB    $00                      ; 62FC
text_name_p2
        FCB    $05                      ; 62FD
        FDB    $192C                    ; 62FE  row 4, column 22; the letters follow from column 27
        FCC    /NAME/                   ; 6300
        FCB    $00                      ; 6304

* A 0 behind each score of the table of the best five (number fields 9-13). Not used: the scores are stored with their last digit.
text_rank_zeros
        FCB    $00                      ; 6305
        FDB    $1AF2                    ; 6306  row 11, column 25
        FCC    /0/                      ; 6308
        FCB    $01                      ; 6309
        FDB    $1BF2                    ; 630A  row 15
        FCC    /0/                      ; 630C
        FCB    $01                      ; 630D
        FDB    $1CF2                    ; 630E  row 19
        FCC    /0/                      ; 6310
        FCB    $01                      ; 6311
        FDB    $1DF2                    ; 6312  row 23
        FCC    /0/                      ; 6314
        FCB    $01                      ; 6315
        FDB    $1EF2                    ; 6316  row 27
        FCC    /0/                      ; 6318
        FCB    $00                      ; 6319
text_ending
        FCB    $00                      ; 631A
        FDB    $1A86                    ; 631B  row 10, column 3
        FCB    $04,$04                  ; 631D  wait 4 frames per character
        FCC    /MAY YOU LIVE/           ; 631F
        FCB    $01                      ; 632B
        FDB    $1C18                    ; 632C  row 16, column 12
        FCC    /HAPPILY FOREVER./       ; 632E
        FCB    $00                      ; 633E

* TIME OVER in letters of two tiles height: not text but tile numbers + $20
text_time_over
        FCB    $00                      ; 633F
        FDB    $1BD4                    ; 6340  row 15, column 10: upper halves
        FCB    $A4,$A5,$A6,$A7,$A8,$A9,$AA,$AB,$AC,$AD,$AE,$AF,$BC ; 6342
        FCB    $01                      ; 634F
        FDB    $1C14                    ; 6350  row 16: lower halves
        FCB    $B0,$B1,$B2,$B3,$B4,$B5,$B6,$B7,$B8,$B9,$BA,$BB,$BD ; 6352
        FCB    $00                      ; 635F
text_japan_only
        FCB    $00                      ; 6360
        FDB    $198A                    ; 6361  row 6, column 5
        FCC    /THIS GAME IS FOR USE/   ; 6363
        FCB    $01                      ; 6377
        FDB    $1A0A                    ; 6378  row 8, column 5, every second row from here
        FCC    /IN JAPAN ONLY./         ; 637A
        FCB    $01                      ; 6388
        FDB    $1A8A                    ; 6389
        FCC    /SALES,EXPORT,OR/        ; 638B
        FCB    $01                      ; 639A
        FDB    $1B0A                    ; 639B
        FCC    /OPERATION OUTSIDE/      ; 639D
        FCB    $01                      ; 63AE
        FDB    $1B8A                    ; 63AF
        FCC    /THIS TERRITORY MAY/     ; 63B1
        FCB    $01                      ; 63C3
        FDB    $1C0A                    ; 63C4
        FCC    /VIOLATE INTERNATIONAL/  ; 63C6
        FCB    $01                      ; 63DB
        FDB    $1C8A                    ; 63DC
        FCC    /COPYRIGHT AND TRADEMARK/ ; 63DE
        FCB    $01                      ; 63F5
        FDB    $1D0A                    ; 63F6
        FCC    /LAWS AND THE VIOLATOR/  ; 63F8
        FCB    $01                      ; 640D
        FDB    $1D8A                    ; 640E
        FCC    /SUBJECT TO SEVERE/      ; 6410
        FCB    $01                      ; 6421
        FDB    $1E0A                    ; 6422
        FCC    /PENALTIES./             ; 6424
        FCB    $00                      ; 642E
text_continue_p1
        FCB    $00                      ; 642F
        FDB    $1904                    ; 6430  row 4, column 2
        FCC    /CONTINUE/               ; 6432
        FCB    $00                      ; 643A
text_continue_p2
        FCB    $00                      ; 643B
        FDB    $1928                    ; 643C  row 4, column 20
        FCC    /CONTINUE/               ; 643E
        FCB    $00                      ; 6446
