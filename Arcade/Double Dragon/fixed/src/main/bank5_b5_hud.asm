* bank5_b5_hud - starts at $6447

* Print BCD number A of number_fields. Work area U: +8 colour, +9 not 0 = skip the first nibble, +$0A leading zeros still to blank,
* +$0B bytes, +$0E byte index; +2 and +$0C cleared for text_put_char
print_number
        PSHS   U,Y,X,DP,B,A,CC          ; 6447 347f
        LEAS   <<-$0F,S                 ; 6449 3271  work area as in text_print, U points at it
        TFR    S,U                      ; 644B 1f43
        STA    <<7,U                    ; 644D a747  no erase: A is below $80
        CLR    <<2,U                    ; 644F 6f42  no delay, no tile offset
        CLR    <<$0C,U                  ; 6451 6f4c
        CLR    <<$0D,U                  ; 6453 6f4d
        LDB    #$06                     ; 6455 c606  6 bytes per field
        MUL                             ; 6457 3d
        ADDD   #number_fields           ; 6458 c364c7
        TFR    D,Y                      ; 645B 1f02
        LDX    ,Y++                     ; 645D aea1  X = VRAM address
        LDA    ,Y+                      ; 645F a6a0  number of digits
        STA    <<$0A,U                  ; 6461 a74a
        DEC    <<$0A,U                  ; 6463 6a4a  blank zeros in front, but not the last digit
        LSRA                            ; 6465 44  an odd digit count starts with the low nibble
        PSHS   CC                       ; 6466 3401  C = odd number of digits
        ADCA   #$00                     ; 6468 8900  bytes = (digits + 1) / 2
        STA    <<$0B,U                  ; 646A a74b
        CLR    <<$0E,U                  ; 646C 6f4e
        PSHS   X                        ; 646E 3410
        LDX    ,Y++                     ; 6470 aea1  address of the number
        LDA    ,Y                       ; 6472 a6a4  only b2-0 are used
        ANDA   #$07                     ; 6474 8407
        STA    ,U                       ; 6476 a7c4  written, never read
        RORA                            ; 6478 46  colour to b7-5, as in text_print
        RORA                            ; 6479 46
        RORA                            ; 647A 46
        RORA                            ; 647B 46
        ANDA   #$E0                     ; 647C 84e0
        STA    <<8,U                    ; 647E a748
        TFR    X,Y                      ; 6480 1f12  Y = number, X = VRAM address again
        PULS   X                        ; 6482 3510
        CLRA                            ; 6484 4f  A = 0: start with the high nibble
        PULS   CC                       ; 6485 3501
        BCC    b5_loc_648A              ; 6487 2401
        COMA                            ; 6489 43  $FF: start with the low nibble; only the unused one digit fields 7 and 8 need it
b5_loc_648A
        STA    <<9,U                    ; 648A a749
b5_loc_648C
        LDA    <<$0E,U                  ; 648C a64e  next byte of the number
        LDB    A,Y                      ; 648E e6a6
        TST    <<9,U                    ; 6490 6d49  b7: high nibble is not part of the number
        BMI    b5_loc_649E              ; 6492 2b0a
        TFR    B,A                      ; 6494 1f98  keep the byte for the low nibble
        LSRB                            ; 6496 54
        LSRB                            ; 6497 54
        LSRB                            ; 6498 54
        LSRB                            ; 6499 54
        BSR    print_digit              ; 649A 8d12  high nibble
        TFR    A,B                      ; 649C 1f89
b5_loc_649E
        BSR    print_digit              ; 649E 8d0e  low nibble
        CLR    <<9,U                    ; 64A0 6f49  only the first byte can be halved
        INC    <<$0E,U                  ; 64A2 6c4e
        LDA    <<$0E,U                  ; 64A4 a64e
        CMPA   <<$0B,U                  ; 64A6 a14b  count the bytes
        BCS    b5_loc_648C              ; 64A8 25e2
        LEAS   <<$0F,S                  ; 64AA 326f
        PULS   CC,A,B,DP,X,Y,U,PC       ; 64AC 35ff

* Print the low nibble of B, or a space while only leading zeros were seen; the last digit is always printed
print_digit
        PSHS   A                        ; 64AE 3402
        ANDB   #$0F                     ; 64B0 c40f
        ADDB   #$30                     ; 64B2 cb30  character 0-9
        CMPB   #$30                     ; 64B4 c130
        BEQ    b5_loc_64BA              ; 64B6 2702
        CLR    <<$0A,U                  ; 64B8 6f4a  a digit other than 0: no more blanking
b5_loc_64BA
        LDA    <<$0A,U                  ; 64BA a64a  zeros left to blank
        BEQ    b5_loc_64C2              ; 64BC 2704
        DEC    <<$0A,U                  ; 64BE 6a4a  one leading zero less to blank
        LDB    #$20                     ; 64C0 c620  leading zero: print a space
b5_loc_64C2
        JSR    text_put_char            ; 64C2 bd606b
        PULS   A,PC                     ; 64C5 3582

* BCD numbers for print_number, 6 bytes each: VRAM address word, digit count, address word of the number, colour
number_fields
        FCB    $18,$8A,$06,$03,$EB,$00  ; 64C7  field 0: score of player 1 ($03EB), row 2, column 5
        FCB    $18,$9C,$06,$00,$23,$00  ; 64CD  field 1: high score ($0023), row 2, column 14
        FCB    $1F,$BA,$02,$00,$48,$00  ; 64D3  field 2: two digits from $0048, row 30, column 29; never printed, $0048 is not used either
        FCB    $1A,$E2,$02,$00,$28,$00  ; 64D9  field 3: two digits from $0028, row 11, column 17; never printed
        FCB    $1F,$64,$02,$00,$21,$00  ; 64DF  field 4: credits, row 29, column 18
        FCB    $18,$B0,$06,$04,$49,$00  ; 64E5  field 5: score of player 2 ($0449), row 2, column 24
        FCB    $19,$0C,$02,$0E,$60,$00  ; 64EB  field 6: two digits from $0E60, row 4, column 6; never printed, from an older clock like fields 7 and 8
        FCB    $19,$12,$01,$0E,$61,$00  ; 64F1  field 7: clock, tens ($0E61), row 4, column 9; never printed, clock_draw does it with large digits
        FCB    $19,$14,$01,$0E,$62,$00  ; 64F7  field 8: clock, units ($0E62), row 4, column 10; never printed
        FCB    $1A,$E6,$06,$0E,$73,$00  ; 64FD  fields 9-13: the best five scores, by hiscore_scores b3:6F7E; rows 11, 15, 19, 23, 27, column 19
        FCB    $1B,$E6,$06,$0E,$79,$00  ; 6503  field 10
        FCB    $1C,$E6,$06,$0E,$7F,$00  ; 6509  field 11
        FCB    $1D,$E6,$06,$0E,$85,$00  ; 650F  field 12
        FCB    $1E,$E6,$06,$0E,$8B,$00  ; 6515  field 13

* Load the time of the mission, draw the clock and erase the TIME OVER message. Called at the start of a mission ($8302), when a player
* joins ($87B6), when one respawns after the time was over ($84E0) and before the final duel ($B0B8). All registers kept.
clock_init
        PSHS   Y,X,B,A                  ; 651B 3436
        LDY    #clock_start_values      ; 651D 108e6563
        LDA    <mission                 ; 6521 9636  mission 3 has a second value for section 1 and up
        CMPA   #$03                     ; 6523 8103
        BNE    b5_loc_652D              ; 6525 2606
        TST    <section                 ; 6527 0d37  last mission, first section: normal value
        BEQ    b5_loc_652D              ; 6529 2702
        LDA    #$04                     ; 652B 8604  entry 4: the final duel has a short time
b5_loc_652D
        LDB    A,Y                      ; 652D e6a6
        CLRA                            ; 652F 4f
        STD    clock_hi                 ; 6530 fd0e5d  clock_hi = 0: at most 99 counts
        CLR    clock_ticks              ; 6533 7f0e5f
        LDY    #clock_caption           ; 6536 108e6646  caption TIME in tiles, 2 rows of 4
        LDA    #$00                     ; 653A 8600  colour 0
        LDX    #fg_vram+$11A            ; 653C 8e191a  row 4, column 13
b5_loc_653F
        LDB    ,Y+                      ; 653F e6a0
        CMPB   #$FF                     ; 6541 c1ff  end of the row
        BEQ    b5_loc_6549              ; 6543 2704
        STD    ,X++                     ; 6545 ed81
        BRA    b5_loc_653F              ; 6547 20f6
b5_loc_6549
        LDX    #fg_vram+$15A            ; 6549 8e195a  row 5, column 13
b5_loc_654C
        LDB    ,Y+                      ; 654C e6a0
        CMPB   #$FF                     ; 654E c1ff
        BEQ    b5_loc_6556              ; 6550 2704
        STD    ,X++                     ; 6552 ed81
        BRA    b5_loc_654C              ; 6554 20f6
b5_loc_6556
        JSR    clock_draw               ; 6556 bd658b
        CLR    clock_flags              ; 6559 7f0e63  TIME OVER not shown
        LDA    #$9F                     ; 655C 869f  message $1F with b7 = erase
        JSR    text_print               ; 655E bd5fff
        PULS   A,B,X,Y,PC               ; 6561 35b6

* Counts (BCD) for missions 0-3 and for mission 3 from section 1 on (the final duel)
clock_start_values
        FCB    $70,$70,$90,$90,$30      ; 6563  70, 70, 90, 90 and 30 counts

* Run the clock, once per pass from $8397. Stops when b7 of stage_flags is set (final enemy gone) or the time is over; prints TIME OVER at zero.
* The players are killed by player_time_over, which looks at clock_hi and clock_lo itself.
clock_update
        LDA    stage_flags              ; 6568 b609f2
        BMI    b5_loc_65C8              ; 656B 2b5b  final enemy gone
        LDA    clock_flags              ; 656D b60e63  b7: TIME OVER is shown, nothing more to do
        BMI    b5_loc_65C8              ; 6570 2b56
        JSR    clock_tick               ; 6572 bd65c9  C = 1: no time left
        BCC    b5_loc_6584              ; 6575 240d
        LDA    clock_flags              ; 6577 b60e63  say it once
        ORA    #$80                     ; 657A 8a80
        STA    clock_flags              ; 657C b70e63
        LDA    #$1F                     ; 657F 861f  TIME OVER
        JSR    text_print               ; 6581 bd5fff
b5_loc_6584
        LDA    clock_ticks              ; 6584 b60e5f  redraw only when the value has just changed
        LBNE   b5_loc_65C8              ; 6587 1026003d  ticks are 0 only when a count has just ended (or in the pass after clock_init)

* Draw the two clock digits in row 4, columns 17 and 18, with tiles two rows high
clock_draw
        LDA    clock_lo                 ; 658B b60e5e
        TFR    A,B                      ; 658E 1f89  split the BCD byte: A tens, B units
        LSRA                            ; 6590 44
        LSRA                            ; 6591 44
        LSRA                            ; 6592 44
        LSRA                            ; 6593 44
        ANDA   #$0F                     ; 6594 840f
        STA    clock_tens               ; 6596 b70e61  kept for the number fields 7 and 8, which nobody prints
        ANDB   #$0F                     ; 6599 c40f
        STB    clock_units              ; 659B f70e62
        LDA    clock_tens               ; 659E b60e61  tens
        LDX    #tall_digits             ; 65A1 8e6650
        LSLA                            ; 65A4 48  two tiles per digit
        LEAX   A,X                      ; 65A5 3086
        LDA    #$00                     ; 65A7 8600  colour 0
        LDB    ,X+                      ; 65A9 e680  upper half: row 4, column 17
        STD    fg_vram+$122             ; 65AB fd1922
        LDB    ,X+                      ; 65AE e680  lower half: row 5
        STD    fg_vram+$162             ; 65B0 fd1962
        LDA    clock_units              ; 65B3 b60e62  units
        LSLA                            ; 65B6 48
        LDX    #tall_digits             ; 65B7 8e6650
        LEAX   A,X                      ; 65BA 3086
        LDA    #$00                     ; 65BC 8600
        LDB    ,X+                      ; 65BE e680  upper half: row 4, column 18
        STD    fg_vram+$124             ; 65C0 fd1924
        LDB    ,X+                      ; 65C3 e680  lower half: row 5
        STD    fg_vram+$164             ; 65C5 fd1964
b5_loc_65C8
        RTS                             ; 65C8 39

* Count down on every second pass. Out: C = 1 when no time is left. clock_ticks = 0 when the value has changed
clock_tick
        LDA    <frame_count             ; 65C9 9651
        ANDA   #$01                     ; 65CB 8401
        BEQ    b5_loc_6605              ; 65CD 2736  even pass: C = 0
        INC    clock_ticks              ; 65CF 7c0e5f  passes / 2 since the last count
        LDA    <difficulty              ; 65D2 9655
        LDY    #clock_rates             ; 65D4 108e6642
        LDB    A,Y                      ; 65D8 e6a6  ticks per count, fewer with a higher difficulty index
        CMPB   clock_ticks              ; 65DA f10e5f  not reached yet
        BCC    b5_loc_65FD              ; 65DD 241e
        CLR    clock_ticks              ; 65DF 7f0e5f  one count is over: 322, 290, 242 or 194 passes
        LDA    clock_lo                 ; 65E2 b60e5e
        ADDA   #$99                     ; 65E5 8b99  BCD minus 1
        DAA                             ; 65E7 19
        STA    clock_lo                 ; 65E8 b70e5e
        CMPA   #$99                     ; 65EB 8199  borrow from the high byte, 59 follows 00
        BNE    b5_loc_65FD              ; 65ED 260e
        LDA    #$59                     ; 65EF 8659  never run: clock_hi is always 0, the clock ends before a borrow
        STA    clock_lo                 ; 65F1 b70e5e
        LDA    clock_hi                 ; 65F4 b60e5d
        ADDA   #$99                     ; 65F7 8b99  BCD minus 1
        DAA                             ; 65F9 19
        STA    clock_hi                 ; 65FA b70e5d
b5_loc_65FD
        LDD    clock_hi                 ; 65FD fc0e5d  both bytes 0: time over
        BNE    b5_loc_6605              ; 6600 2603
        ORCC   #$01                     ; 6602 1a01
        RTS                             ; 6604 39
b5_loc_6605
        ANDCC  #$FE                     ; 6605 1cfe  time left: C = 0
        RTS                             ; 6607 39

* Draw the lives of both players next to their pictures, 9 at most (the switch for endless lives stores 99)
hud_draw_lives
        PSHS   X                        ; 6608 3410
        LDA    p1_lives                 ; 660A b603ea  lives left, BCD
        CMPA   #$09                     ; 660D 8109
        BCS    b5_loc_6613              ; 660F 2502
        LDA    #$09                     ; 6611 8609  show 9
b5_loc_6613
        LDX    #tall_digits             ; 6613 8e6650
        LSLA                            ; 6616 48  two tiles per digit
        LEAX   A,X                      ; 6617 3086
        LDA    #$00                     ; 6619 8600  colour 0
        LDB    ,X+                      ; 661B e680  upper half: row 28, column 4
        STD    fg_vram+$708             ; 661D fd1f08
        LDB    ,X+                      ; 6620 e680  lower half: row 29
        STD    fg_vram+$748             ; 6622 fd1f48
        LDA    p2_lives                 ; 6625 b60448  the same for player 2
        CMPA   #$09                     ; 6628 8109
        BCS    b5_loc_662E              ; 662A 2502
        LDA    #$09                     ; 662C 8609  show 9
b5_loc_662E
        LDX    #tall_digits             ; 662E 8e6650
        LSLA                            ; 6631 48
        LEAX   A,X                      ; 6632 3086
        LDA    #$00                     ; 6634 8600
        LDB    ,X+                      ; 6636 e680  upper half: row 28, column 24
        STD    fg_vram+$730             ; 6638 fd1f30
        LDB    ,X+                      ; 663B e680  lower half: row 29
        STD    fg_vram+$770             ; 663D fd1f70
        PULS   X,PC                     ; 6640 3590

* Ticks (of 2 passes) per count, minus 1, by difficulty 0-3: the clock is faster on harder settings
clock_rates
        FCB    $A0,$90,$78,$60          ; 6642  easy, normal, hard, hardest

* Tiles of the caption TIME, upper and lower row, each ended by $FF
clock_caption
        FCB    $63,$64,$65,$66,$FF      ; 6646  upper row
        FCB    $6C,$6D,$6E,$6F,$FF      ; 664B  lower row

* Tiles of the digits 0-9: upper half, lower half
tall_digits
        FCB    $70,$7A                  ; 6650
        FCB    $71,$7B                  ; 6652
        FCB    $72,$7C                  ; 6654
        FCB    $73,$7D                  ; 6656
        FCB    $74,$7E                  ; 6658
        FCB    $75,$7F                  ; 665A
        FCB    $76,$80                  ; 665C
        FCB    $77,$81                  ; 665E
        FCB    $78,$82                  ; 6660
        FCB    $79,$83                  ; 6662

* Draw the energy bars of both players
hud_draw_energy
        LDA    p1_energy                ; 6664 b603c1  player 1
        STA    <tmp0                    ; 6667 9700
        LDA    #$C0                     ; 6669 86c0  colour 6
        STA    <tmp3                    ; 666B 9703
        LDD    #$1F4A                   ; 666D cc1f4a  row 29, column 5
        STD    <tmp1                    ; 6670 dd01
        JSR    energy_bar_draw          ; 6672 bd6687
        LDA    p2_energy                ; 6675 b6041f  player 2
        STA    <tmp0                    ; 6678 9700
        LDA    #$00                     ; 667A 8600  colour 0
        STA    <tmp3                    ; 667C 9703
        LDD    #$1F72                   ; 667E cc1f72  row 29, column 25
        STD    <tmp1                    ; 6681 dd01
        JSR    energy_bar_draw          ; 6683 bd6687
        RTS                             ; 6686 39

* Draw one energy bar of 5 tiles. In: tmp0 = energy, tmp1/2 = VRAM address, tmp3 = colour byte. X and U kept
energy_bar_draw
        PSHS   U,X                      ; 6687 3450
        LEAS   <<-2,S                   ; 6689 327e
        LDA    <tmp0                    ; 668B 9600
        JSR    energy_to_segments       ; 668D bd66b8
        STB    ,S                       ; 6690 e7e4  full tiles still to draw
        LDU    <tmp1                    ; 6692 de01
        LDA    #$05                     ; 6694 8605  tiles still to draw
        STA    <<1,S                    ; 6696 a761
        LDA    <tmp3                    ; 6698 9603
        TST    ,S                       ; 669A 6de4  no energy: 5 empty tiles
        BEQ    b5_loc_66AC              ; 669C 270e
        LDB    #$61                     ; 669E c661  full tile
b5_loc_66A0
        STD    ,U++                     ; 66A0 edc1
        DEC    <<1,S                    ; 66A2 6a61
        DEC    ,S                       ; 66A4 6ae4
        BNE    b5_loc_66A0              ; 66A6 26f8
        TST    <<1,S                    ; 66A8 6d61  no empty tiles
        BEQ    b5_loc_66B4              ; 66AA 2708
b5_loc_66AC
        LDB    #$60                     ; 66AC c660  empty tile
b5_loc_66AE
        STD    ,U++                     ; 66AE edc1
        DEC    <<1,S                    ; 66B0 6a61
        BNE    b5_loc_66AE              ; 66B2 26fa
b5_loc_66B4
        LEAS   <<2,S                    ; 66B4 3262
        PULS   X,U,PC                   ; 66B6 35d0

* B = energy A / 10 + 1, 5 at most; 0 only when A is 0. The start value $35 fills the bar.
energy_to_segments
        CLRB                            ; 66B8 5f
        TSTA                            ; 66B9 4d  dead: nothing lit
        BEQ    b5_loc_66C9              ; 66BA 270d
b5_loc_66BC
        INCB                            ; 66BC 5c
        CMPB   #$05                     ; 66BD c105
        BCS    b5_loc_66C5              ; 66BF 2504
        LDB    #$05                     ; 66C1 c605  limit of the bar
        BRA    b5_loc_66C9              ; 66C3 2004
b5_loc_66C5
        SUBA   #$0A                     ; 66C5 800a  next 10 units
        BPL    b5_loc_66BC              ; 66C7 2af3  signed test, fine because the energy never exceeds $40
b5_loc_66C9
        RTS                             ; 66C9 39

* A hold does damage: take A off the energy of the object that +$2D of X points to (not below 0) and redraw the bars. A kept. Out: Y = partner
damage_partner
        PSHS   A                        ; 66CA 3402
        LDY    <$2D,X                   ; 66CC 10ae882d  Y = the one who is held
        LDA    <$1F,Y                   ; 66D0 a6a81f  has none left
        BEQ    b5_loc_66DD              ; 66D3 2708
        SUBA   ,S                       ; 66D5 a0e4
        BCC    b5_loc_66DA              ; 66D7 2401
        CLRA                            ; 66D9 4f  not below 0
b5_loc_66DA
        STA    <$1F,Y                   ; 66DA a7a81f
b5_loc_66DD
        JSR    hud_draw_energy          ; 66DD bd6664
        PULS   A,PC                     ; 66E0 3582

* Send sound A to the sound CPU; in attract mode only when DSW1 b2 is set. B is destroyed
sound_play_b5
        LDB    <in_game                 ; 66E2 d626
        BNE    b5_loc_66ED              ; 66E4 2607  a game is running: always
        LDB    IO_DSW1                  ; 66E6 f63804  not executed in play: only when no game runs, in the attract mode; DIP switch for sound there
        ANDB   #$04                     ; 66E9 c404  DIP switch for sound in attract mode
        BEQ    b5_loc_66F0              ; 66EB 2703
b5_loc_66ED
        STA    IO_SOUNDLATCH            ; 66ED b7380e  sound latch
b5_loc_66F0
        RTS                             ; 66F0 39
