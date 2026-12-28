; player - banks 1-5 at $4000-$DFFF, starts at $821E
        .segment "GAME"

; ---- round_init_layout1: stage_setup_tbl entry for stage_x2 = 2 only.
; Presets byte pairs ($80,$40) ($50,$40) ($20,$40) at $3048/$304B/$304E (never read back at runtime), then common init.
; Purpose unknown: no reader in the listing and none at runtime.
round_init_layout1:
        ldx  #<(layout_pairs_m1-80)          ; 821E A2 F7                74B4 LDU #layout_pairs_m1
        stx  rRU                             ; 8220 86 05
        ldx  #>(layout_pairs_m1-80)          ; 8222 A2 2F
        stx  rRU+1                           ; 8224 86 06
        ldx  #<($8040)                       ; 8226 A2 40                74B7 LDD #$8040
        stx  rB                              ; 8228 86 00
        lda  #>($8040)                       ; 822A A9 80
        ldy  #81                             ; 822C A0 51                74BA STA <<1,U
        sta  (rRU),y                         ; 822E 91 05
        ldy  #82                             ; 8230 A0 52                74BC STB <<2,U
        lda  rB                              ; 8232 A5 00
        sta  (rRU),y                         ; 8234 91 05
        ldy  #85                             ; 8236 A0 55                74BE STB <<5,U
        lda  rB                              ; 8238 A5 00
        sta  (rRU),y                         ; 823A 91 05
        ldy  #88                             ; 823C A0 58                74C0 STB <<8,U
        lda  rB                              ; 823E A5 00
        sta  (rRU),y                         ; 8240 91 05
        ldx  #<($5020)                       ; 8242 A2 20                74C2 LDD #$5020
        stx  rB                              ; 8244 86 00
        lda  #>($5020)                       ; 8246 A9 50
        ldy  #84                             ; 8248 A0 54                74C5 STA <<4,U
        sta  (rRU),y                         ; 824A 91 05
        ldy  #87                             ; 824C A0 57                74C7 STB <<7,U
        lda  rB                              ; 824E A5 00
        sta  (rRU),y                         ; 8250 91 05
        bra  round_init_enemies              ; 8252 80 00                74C9 BRA round_init_enemies

; ---- round_init_enemies: place the on-screen enemies at round start.
; Up to 5 enemies (3 in a boss round), limited by enemies_left. Each enemy is $40 bytes
; (two sprite records, X register = base+$10), starting at base $31A0.
round_init_enemies:
        lda  boss_round                      ; 8254 AD 98 2A             74CB LDA <boss_round
        cmp  #$01                            ; 8257 C9 01                74CD CMPA #$01
        bne  loc_8264                        ; 8259 D0 09                74CF BNE loc_74D8
        jsr  init_boss                       ; 825B 20 E1 44             74D1 JSR init_boss   ; boss round: set up the boss
        ldx  #$03                            ; 825E A2 03                74D4 LDB #$03
        stx  rB                              ; 8260 86 00
        bra  loc_8268                        ; 8262 80 04                74D6 BRA loc_74DA
loc_8264:
        ldx  #$05                            ; 8264 A2 05                74D8 LDB #$05
        stx  rB                              ; 8266 86 00
loc_8268:
        ldx  rB                              ; 8268 A6 00                74DA CMPB <enemies_left
        cpx  enemies_left                    ; 826A EC 87 2A
        bcc  loc_827B                        ; 826D 90 0C                74DC BLS loc_74E4
        beq  loc_827B                        ; 826F F0 0A
        ldx  enemies_left                    ; 8271 AE 87 2A             74DE LDB <enemies_left
        stx  rB                              ; 8274 86 00
        bne  loc_827B                        ; 8276 D0 03                74E0 LBEQ loc_7576
        jmp  loc_83DA                        ; 8278 4C DA 83
loc_827B:
        ldx  rB                              ; 827B A6 00                74E4 STB <tmp_51
        stx  tmp_51                          ; 827D 8E 51 2A
        ldx  #<(enemy_ix-80)                 ; 8280 A2 60                74E6 LDX #enemy_ix
        stx  rRX                             ; 8282 86 01
        ldx  #>(enemy_ix-80)                 ; 8284 A2 31
        stx  rRX+1                           ; 8286 86 02
        ldx  #<(spawn_pos_tbl-80)            ; 8288 A2 E1                74E9 LDY #spawn_pos_tbl   ; (X, Y) start position per enemy
        stx  rRY                             ; 828A 86 03
        ldx  #>(spawn_pos_tbl-80)            ; 828C A2 CE
        stx  rRY+1                           ; 828E 86 04
loc_8290:
        ldy  #81                             ; 8290 A0 51                74ED LDD ,Y++
        lda  (rRY),y                         ; 8292 B1 03
        sta  rB                              ; 8294 85 00
        dey                                  ; 8296 88
        lda  (rRY),y                         ; 8297 B1 03
        tax                                  ; 8299 AA
        clc                                  ; 829A 18
        lda  rRY                             ; 829B A5 03
        adc  #2                              ; 829D 69 02
        sta  rRY                             ; 829F 85 03
        bcc  loc_82A5                        ; 82A1 90 02
        inc  rRY+1                           ; 82A3 E6 04
loc_82A5:
        txa                                  ; 82A5 8A
        ldy  #68                             ; 82A6 A0 44                74EF STA <<-$0C,X
        sta  (rRX),y                         ; 82A8 91 01
        ldy  #100                            ; 82AA A0 64                74F1 STA <$14,X
        sta  (rRX),y                         ; 82AC 91 01
        ldy  #70                             ; 82AE A0 46                74F4 STB <<-$0A,X
        lda  rB                              ; 82B0 A5 00
        sta  (rRX),y                         ; 82B2 91 01
        ldy  #85                             ; 82B4 A0 55                74F6 STB <<5,X
        lda  rB                              ; 82B6 A5 00
        sta  (rRX),y                         ; 82B8 91 01
        lda  rB                              ; 82BA A5 00                74F8 ADDB #$10
        clc                                  ; 82BC 18
        adc  #$10                            ; 82BD 69 10
        sta  rB                              ; 82BF 85 00
        ldy  #102                            ; 82C1 A0 66                74FA STB <$16,X
        lda  rB                              ; 82C3 A5 00
        sta  (rRX),y                         ; 82C5 91 01
        ldy  #64                             ; 82C7 A0 40                74FD INC <<-$10,X   ; activate both sprite records
        lda  (rRX),y                         ; 82C9 B1 01
        inc  a                               ; 82CB 1A
        sta  (rRX),y                         ; 82CC 91 01
        ldy  #96                             ; 82CE A0 60                74FF INC <$10,X
        lda  (rRX),y                         ; 82D0 B1 01
        inc  a                               ; 82D2 1A
        sta  (rRX),y                         ; 82D3 91 01
        stz  rB                              ; 82D5 64 00                7502 LDD #$0000
        lda  #>($0000)                       ; 82D7 A9 00
        ldy  #65                             ; 82D9 A0 41                7505 STD <<-$0F,X
        sta  (rRX),y                         ; 82DB 91 01
        iny                                  ; 82DD C8
        tax                                  ; 82DE AA
        lda  rB                              ; 82DF A5 00
        sta  (rRX),y                         ; 82E1 91 01
        sax                                  ; 82E3 22
        ldy  #67                             ; 82E4 A0 43                7507 STA <<-$0D,X
        sta  (rRX),y                         ; 82E6 91 01
        ldy  #78                             ; 82E8 A0 4E                7509 STD <<-2,X
        sta  (rRX),y                         ; 82EA 91 01
        iny                                  ; 82EC C8
        tax                                  ; 82ED AA
        lda  rB                              ; 82EE A5 00
        sta  (rRX),y                         ; 82F0 91 01
        sax                                  ; 82F2 22
        ldy  #80                             ; 82F3 A0 50                750B STD ,X
        sta  (rRX),y                         ; 82F5 91 01
        iny                                  ; 82F7 C8
        tax                                  ; 82F8 AA
        lda  rB                              ; 82F9 A5 00
        sta  (rRX),y                         ; 82FB 91 01
        sax                                  ; 82FD 22
        ldy  #88                             ; 82FE A0 58                750D STA <<8,X
        sta  (rRX),y                         ; 8300 91 01
        ldy  #120                            ; 8302 A0 78                750F STA <$28,X
        sta  (rRX),y                         ; 8304 91 01
        inc  a                               ; 8306 1A                   7512 INCA
        ldy  #77                             ; 8307 A0 4D                7513 STA <<-3,X
        sta  (rRX),y                         ; 8309 91 01
        ldx  #<($8080)                       ; 830B A2 80                7515 LDD #$8080
        stx  rB                              ; 830D 86 00
        lda  #>($8080)                       ; 830F A9 80
        ldy  #86                             ; 8311 A0 56                7518 STD <<6,X
        sta  (rRX),y                         ; 8313 91 01
        iny                                  ; 8315 C8
        lda  rB                              ; 8316 A5 00
        sta  (rRX),y                         ; 8318 91 01
        lda  #$02                            ; 831A A9 02                751A LDA #$02
        ldy  #95                             ; 831C A0 5F                751C STA <<$0F,X
        sta  (rRX),y                         ; 831E 91 01
        ldx  rRX+1                           ; 8320 A6 02                751E CMPX #$31B0   ; first enemy is marked (+$14 = 7): hitting it releases the item
        cpx  #>($31B0-80)                    ; 8322 E0 31
        bne  loc_832A                        ; 8324 D0 04
        ldx  rRX                             ; 8326 A6 01
        cpx  #<($31B0-80)                    ; 8328 E0 60
loc_832A:
        bne  loc_8332                        ; 832A D0 06                7521 BNE loc_7527
        lda  #$07                            ; 832C A9 07                7523 LDA #$07
        ldy  #84                             ; 832E A0 54                7525 STA <<4,X
        sta  (rRX),y                         ; 8330 91 01
loc_8332:
        ldx  rRY                             ; 8332 A6 03                7527 PSHS Y
        phx                                  ; 8334 DA
        ldx  rRY+1                           ; 8335 A6 04
        phx                                  ; 8337 DA
        jsr  set_anim_from_state             ; 8338 20 A7 FA             7529 JSR set_anim_from_state
        plx                                  ; 833B FA                   752C PULS Y
        stx  rRY+1                           ; 833C 86 04
        plx                                  ; 833E FA
        stx  rRY                             ; 833F 86 03
        tax                                  ; 8341 AA                   752E LEAX <$40,X
        clc                                  ; 8342 18
        lda  rRX                             ; 8343 A5 01
        adc  #64                             ; 8345 69 40
        sta  rRX                             ; 8347 85 01
        bcc  loc_834D                        ; 8349 90 02
        inc  rRX+1                           ; 834B E6 02
loc_834D:
        txa                                  ; 834D 8A
        dec  tmp_51                          ; 834E CE 51 2A             7531 DEC <tmp_51
        beq  loc_8356                        ; 8351 F0 03                7533 BNE loc_74ED
        jmp  loc_8290                        ; 8353 4C 90 82
loc_8356:
        jsr  assign_enemy_attr2              ; 8356 20 DB 83             7535 JSR assign_enemy_attr2   ; assign second per-type attribute, then fall into type assignment

; ---- assign_enemy_types: distribute enemy types over the active slots.
; Difficulty record (get_difficulty_record) byte 0 selects an 8-byte count list in formation_behaviour_tbl:
; entry n = how many enemies get type n (stored at slot +$12).
assign_enemy_types:
        ldx  #<(enemy_ix-80)                 ; 8359 A2 60                7538 LDX #enemy_ix
        stx  rRX                             ; 835B 86 01
        ldx  #>(enemy_ix-80)                 ; 835D A2 31
        stx  rRX+1                           ; 835F 86 02
        jsr  get_difficulty_record           ; 8361 20 12 49             753B JSR get_difficulty_record
        ldy  #80                             ; 8364 A0 50                753E LDA ,U
        lda  (rRU),y                         ; 8366 B1 05
        ldx  #$08                            ; 8368 A2 08                7540 LDB #$08
        stx  rB                              ; 836A 86 00
        jsr  mul8                            ; 836C 20 D4 E5             7542 MUL
        ldx  #<(formation_behaviour_tbl-80)  ; 836F A2 C8                7543 LDU #formation_behaviour_tbl
        stx  rRU                             ; 8371 86 05
        ldx  #>(formation_behaviour_tbl-80)  ; 8373 A2 D5
        stx  rRU+1                           ; 8375 86 06
        tax                                  ; 8377 AA                   7546 LEAU D,U
        clc                                  ; 8378 18
        lda  rB                              ; 8379 A5 00
        adc  rRU                             ; 837B 65 05
        sta  rRU                             ; 837D 85 05
        txa                                  ; 837F 8A
        adc  rRU+1                           ; 8380 65 06
        sta  rRU+1                           ; 8382 85 06
        ldx  #$03                            ; 8384 A2 03                7548 LDB #$03
        stx  rB                              ; 8386 86 00
        lda  boss_round                      ; 8388 AD 98 2A             754A LDA <boss_round
        cmp  #$01                            ; 838B C9 01                754C CMPA #$01
        beq  loc_8393                        ; 838D F0 04                754E BEQ loc_7552
        ldx  #$05                            ; 838F A2 05                7550 LDB #$05
        stx  rB                              ; 8391 86 00
loc_8393:
        ldx  rB                              ; 8393 A6 00                7552 STB <tmp_50
        stx  tmp_50                          ; 8395 8E 50 2A
        stz  rB                              ; 8398 64 00                7554 CLRB
loc_839A:
        ldy  #80                             ; 839A A0 50                7555 LDA ,U+
        lda  (rRU),y                         ; 839C B1 05
        inc  rRU                             ; 839E E6 05
        bne  loc_83A4                        ; 83A0 D0 02
        inc  rRU+1                           ; 83A2 E6 06
loc_83A4:
        sta  tmp_51                          ; 83A4 8D 51 2A             7557 STA <tmp_51
        ora  #0                              ; 83A7 09 00
        beq  loc_83D6                        ; 83A9 F0 2B                7559 BEQ loc_7573
loc_83AB:
        lda  assign_all_slots                ; 83AB AD 3F 30             755B LDA assign_all_slots   ; include inactive slots when assign_all_slots is set
        bne  loc_83B6                        ; 83AE D0 06                755E BNE loc_7564
        ldy  #64                             ; 83B0 A0 40                7560 LDA <<-$10,X
        lda  (rRX),y                         ; 83B2 B1 01
        beq  loc_83BF                        ; 83B4 F0 09                7562 BEQ loc_7568
loc_83B6:
        ldy  #82                             ; 83B6 A0 52                7564 STB <<2,X
        lda  rB                              ; 83B8 A5 00
        sta  (rRX),y                         ; 83BA 91 01
        dec  tmp_51                          ; 83BC CE 51 2A             7566 DEC <tmp_51
loc_83BF:
        tax                                  ; 83BF AA                   7568 LEAX <$40,X
        clc                                  ; 83C0 18
        lda  rRX                             ; 83C1 A5 01
        adc  #64                             ; 83C3 69 40
        sta  rRX                             ; 83C5 85 01
        bcc  loc_83CB                        ; 83C7 90 02
        inc  rRX+1                           ; 83C9 E6 02
loc_83CB:
        txa                                  ; 83CB 8A
        dec  tmp_50                          ; 83CC CE 50 2A             756B DEC <tmp_50
        beq  loc_83DA                        ; 83CF F0 09                756D BEQ loc_7576
        ldx  tmp_51                          ; 83D1 AE 51 2A             756F TST <tmp_51
        bne  loc_83AB                        ; 83D4 D0 D5                7571 BNE loc_755B
loc_83D6:
        inc  rB                              ; 83D6 E6 00                7573 INCB
        bra  loc_839A                        ; 83D8 80 C0                7574 BRA loc_7555
loc_83DA:
        rts                                  ; 83DA 60                   7576 RTS

; ---- assign_enemy_attr2: same scheme with difficulty record byte 1 and 7-byte
; lists in formation_attack_tbl; stores at slot +$13. That byte is the attack style ($9325).
assign_enemy_attr2:
        ldx  #<(enemy_ix-80)                 ; 83DB A2 60                7577 LDX #enemy_ix
        stx  rRX                             ; 83DD 86 01
        ldx  #>(enemy_ix-80)                 ; 83DF A2 31
        stx  rRX+1                           ; 83E1 86 02
        jsr  get_difficulty_record           ; 83E3 20 12 49             757A JSR get_difficulty_record
        ldy  #81                             ; 83E6 A0 51                757D LDA <<1,U
        lda  (rRU),y                         ; 83E8 B1 05
        ldx  #$07                            ; 83EA A2 07                757F LDB #$07
        stx  rB                              ; 83EC 86 00
        jsr  mul8                            ; 83EE 20 D4 E5             7581 MUL
        ldx  #<(formation_attack_tbl-80)     ; 83F1 A2 18                7582 LDU #formation_attack_tbl
        stx  rRU                             ; 83F3 86 05
        ldx  #>(formation_attack_tbl-80)     ; 83F5 A2 D6
        stx  rRU+1                           ; 83F7 86 06
        tax                                  ; 83F9 AA                   7585 LEAU D,U
        clc                                  ; 83FA 18
        lda  rB                              ; 83FB A5 00
        adc  rRU                             ; 83FD 65 05
        sta  rRU                             ; 83FF 85 05
        txa                                  ; 8401 8A
        adc  rRU+1                           ; 8402 65 06
        sta  rRU+1                           ; 8404 85 06
        ldx  #$03                            ; 8406 A2 03                7587 LDB #$03
        stx  rB                              ; 8408 86 00
        lda  boss_round                      ; 840A AD 98 2A             7589 LDA <boss_round
        cmp  #$01                            ; 840D C9 01                758B CMPA #$01
        beq  loc_8415                        ; 840F F0 04                758D BEQ loc_7591
        ldx  #$05                            ; 8411 A2 05                758F LDB #$05
        stx  rB                              ; 8413 86 00
loc_8415:
        ldx  rB                              ; 8415 A6 00                7591 STB <tmp_50
        stx  tmp_50                          ; 8417 8E 50 2A
        stz  rB                              ; 841A 64 00                7593 CLRB
loc_841C:
        ldy  #80                             ; 841C A0 50                7594 LDA ,U+
        lda  (rRU),y                         ; 841E B1 05
        inc  rRU                             ; 8420 E6 05
        bne  loc_8426                        ; 8422 D0 02
        inc  rRU+1                           ; 8424 E6 06
loc_8426:
        sta  tmp_51                          ; 8426 8D 51 2A             7596 STA <tmp_51
        ora  #0                              ; 8429 09 00
        beq  loc_8458                        ; 842B F0 2B                7598 BEQ loc_75B2
loc_842D:
        lda  assign_all_slots                ; 842D AD 3F 30             759A LDA assign_all_slots
        bne  loc_8438                        ; 8430 D0 06                759D BNE loc_75A3
        ldy  #64                             ; 8432 A0 40                759F LDA <<-$10,X
        lda  (rRX),y                         ; 8434 B1 01
        beq  loc_8441                        ; 8436 F0 09                75A1 BEQ loc_75A7
loc_8438:
        ldy  #83                             ; 8438 A0 53                75A3 STB <<3,X
        lda  rB                              ; 843A A5 00
        sta  (rRX),y                         ; 843C 91 01
        dec  tmp_51                          ; 843E CE 51 2A             75A5 DEC <tmp_51
loc_8441:
        tax                                  ; 8441 AA                   75A7 LEAX <$40,X
        clc                                  ; 8442 18
        lda  rRX                             ; 8443 A5 01
        adc  #64                             ; 8445 69 40
        sta  rRX                             ; 8447 85 01
        bcc  loc_844D                        ; 8449 90 02
        inc  rRX+1                           ; 844B E6 02
loc_844D:
        txa                                  ; 844D 8A
        dec  tmp_50                          ; 844E CE 50 2A             75AA DEC <tmp_50
        beq  loc_845C                        ; 8451 F0 09                75AC BEQ loc_75B5
        ldx  tmp_51                          ; 8453 AE 51 2A             75AE TST <tmp_51
        bne  loc_842D                        ; 8456 D0 D5                75B0 BNE loc_759A
loc_8458:
        inc  rB                              ; 8458 E6 00                75B2 INCB
        bra  loc_841C                        ; 845A 80 C0                75B3 BRA loc_7594
loc_845C:
        rts                                  ; 845C 60                   75B5 RTS

; ---- enemy_slot_reset: (re)initialise the enemy at X (both sprite records) at Y=$20.
; Called from the spawner code at $A4A4.
enemy_slot_reset:
        ldx  #$20                            ; 845D A2 20                75B6 LDB #$20
        stx  rB                              ; 845F 86 00
        ldy  #85                             ; 8461 A0 55                75B8 STB <<5,X
        lda  rB                              ; 8463 A5 00
        sta  (rRX),y                         ; 8465 91 01
        lda  rB                              ; 8467 A5 00                75BA ADDB #$10
        clc                                  ; 8469 18
        adc  #$10                            ; 846A 69 10
        sta  rB                              ; 846C 85 00
        ldy  #102                            ; 846E A0 66                75BC STB <$16,X
        lda  rB                              ; 8470 A5 00
        sta  (rRX),y                         ; 8472 91 01
        ldy  #64                             ; 8474 A0 40                75BF INC <<-$10,X
        lda  (rRX),y                         ; 8476 B1 01
        inc  a                               ; 8478 1A
        sta  (rRX),y                         ; 8479 91 01
        ldy  #96                             ; 847B A0 60                75C1 INC <$10,X
        lda  (rRX),y                         ; 847D B1 01
        inc  a                               ; 847F 1A
        sta  (rRX),y                         ; 8480 91 01
        stz  rB                              ; 8482 64 00                75C4 LDD #$0000
        lda  #>($0000)                       ; 8484 A9 00
        ldy  #65                             ; 8486 A0 41                75C7 STD <<-$0F,X
        sta  (rRX),y                         ; 8488 91 01
        iny                                  ; 848A C8
        tax                                  ; 848B AA
        lda  rB                              ; 848C A5 00
        sta  (rRX),y                         ; 848E 91 01
        sax                                  ; 8490 22
        ldy  #67                             ; 8491 A0 43                75C9 STA <<-$0D,X
        sta  (rRX),y                         ; 8493 91 01
        ldy  #78                             ; 8495 A0 4E                75CB STD <<-2,X
        sta  (rRX),y                         ; 8497 91 01
        iny                                  ; 8499 C8
        tax                                  ; 849A AA
        lda  rB                              ; 849B A5 00
        sta  (rRX),y                         ; 849D 91 01
        sax                                  ; 849F 22
        ldy  #80                             ; 84A0 A0 50                75CD STD ,X
        sta  (rRX),y                         ; 84A2 91 01
        iny                                  ; 84A4 C8
        tax                                  ; 84A5 AA
        lda  rB                              ; 84A6 A5 00
        sta  (rRX),y                         ; 84A8 91 01
        sax                                  ; 84AA 22
        ldy  #88                             ; 84AB A0 58                75CF STA <<8,X
        sta  (rRX),y                         ; 84AD 91 01
        ldy  #120                            ; 84AF A0 78                75D1 STA <$28,X
        sta  (rRX),y                         ; 84B1 91 01
        ldx  rRX+1                           ; 84B3 A6 02                75D4 CMPX #$31B0   ; the first enemy slot keeps the item-carrier mark
        cpx  #>($31B0-80)                    ; 84B5 E0 31
        bne  loc_84BD                        ; 84B7 D0 04
        ldx  rRX                             ; 84B9 A6 01
        cpx  #<($31B0-80)                    ; 84BB E0 60
loc_84BD:
        bne  loc_84C1                        ; 84BD D0 02                75D7 BNE loc_75DB
        lda  #$07                            ; 84BF A9 07                75D9 LDA #$07
loc_84C1:
        ldy  #84                             ; 84C1 A0 54                75DB STA <<4,X
        sta  (rRX),y                         ; 84C3 91 01
        ldx  #<(respawn_bytes_tbl-80)        ; 84C5 A2 EB                75DD LDU #respawn_bytes_tbl
        stx  rRU                             ; 84C7 86 05
        ldx  #>(respawn_bytes_tbl-80)        ; 84C9 A2 CE
        stx  rRU+1                           ; 84CB 86 06
        inc  spawn_dir_cycle                 ; 84CD EE 3B 30             75E0 INC spawn_dir_cycle   ; cycle through four initial direction pairs (respawn_bytes_tbl)
        lda  spawn_dir_cycle                 ; 84D0 AD 3B 30             75E3 LDA spawn_dir_cycle
        and  #$03                            ; 84D3 29 03                75E6 ANDA #$03
        asl  a                               ; 84D5 0A                   75E8 LSLA
        tax                                  ; 84D6 AA                   75E9 LDD A,U
        clc                                  ; 84D7 18
        adc  #81                             ; 84D8 69 51
        tay                                  ; 84DA A8
        txa                                  ; 84DB 8A
        lda  (rRU),y                         ; 84DC B1 05
        sta  rB                              ; 84DE 85 00
        dey                                  ; 84E0 88
        lda  (rRU),y                         ; 84E1 B1 05
        ldy  #86                             ; 84E3 A0 56                75EB STD <<6,X
        sta  (rRX),y                         ; 84E5 91 01
        iny                                  ; 84E7 C8
        lda  rB                              ; 84E8 A5 00
        sta  (rRX),y                         ; 84EA 91 01
        cla                                  ; 84EC 62                   75ED CLRA
        inc  a                               ; 84ED 1A                   75EE INCA
        ldy  #77                             ; 84EE A0 4D                75EF STA <<-3,X
        sta  (rRX),y                         ; 84F0 91 01
        jmp  set_anim_from_state             ; 84F2 4C A7 FA             75F1 JMP set_anim_from_state

; ---- init_spawner_records: fill the two records at $3050 from the per-stage table stage_door_ptr_tbl
; (per record: VRAM address at +3, byte at +6, word at +7).
init_spawner_records:
        ldx  #<(spawner_records-80)          ; 84F5 A2 00                75F4 LDY #spawner_records
        stx  rRY                             ; 84F7 86 03
        ldx  #>(spawner_records-80)          ; 84F9 A2 30
        stx  rRY+1                           ; 84FB 86 04
        lda  stage_x2                        ; 84FD AD B9 2A             75F8 LDA <stage_x2
        ldx  #<(stage_door_ptr_tbl-80)       ; 8500 A2 F3                75FA LDU #stage_door_ptr_tbl
        stx  rRU                             ; 8502 86 05
        ldx  #>(stage_door_ptr_tbl-80)       ; 8504 A2 CE
        stx  rRU+1                           ; 8506 86 06
        tax                                  ; 8508 AA                   75FD LDU A,U
        clc                                  ; 8509 18
        adc  #81                             ; 850A 69 51
        tay                                  ; 850C A8
        txa                                  ; 850D 8A
        lda  (rRU),y                         ; 850E B1 05
        sec                                  ; 8510 38
        sbc  #80                             ; 8511 E9 50
        sta  rT                              ; 8513 85 09
        dey                                  ; 8515 88
        lda  (rRU),y                         ; 8516 B1 05
        sbc  #0                              ; 8518 E9 00
        sta  rRU+1                           ; 851A 85 06
        lda  rT                              ; 851C A5 09
        sta  rRU                             ; 851E 85 05
        lda  #$02                            ; 8520 A9 02                75FF LDA #$02
loc_8522:
        ldy  #81                             ; 8522 A0 51                7601 LDX ,U++
        tax                                  ; 8524 AA
        lda  (rRU),y                         ; 8525 B1 05
        sec                                  ; 8527 38
        sbc  #80                             ; 8528 E9 50
        sta  rT                              ; 852A 85 09
        dey                                  ; 852C 88
        lda  (rRU),y                         ; 852D B1 05
        sbc  #0                              ; 852F E9 00
        sta  rRX+1                           ; 8531 85 02
        lda  rT                              ; 8533 A5 09
        sta  rRX                             ; 8535 85 01
        sax                                  ; 8537 22
        tax                                  ; 8538 AA
        clc                                  ; 8539 18
        lda  rRU                             ; 853A A5 05
        adc  #2                              ; 853C 69 02
        sta  rRU                             ; 853E 85 05
        bcc  loc_8544                        ; 8540 90 02
        inc  rRU+1                           ; 8542 E6 06
loc_8544:
        txa                                  ; 8544 8A
        ldy  #84                             ; 8545 A0 54                7603 STX <<3,Y
        tax                                  ; 8547 AA
        clc                                  ; 8548 18
        lda  rRX                             ; 8549 A5 01
        adc  #80                             ; 854B 69 50
        sta  (rRY),y                         ; 854D 91 03
        dey                                  ; 854F 88
        lda  rRX+1                           ; 8550 A5 02
        adc  #0                              ; 8552 69 00
        sta  (rRY),y                         ; 8554 91 03
        sax                                  ; 8556 22
        ldy  #80                             ; 8557 A0 50                7605 LDB ,U+
        tax                                  ; 8559 AA
        lda  (rRU),y                         ; 855A B1 05
        sta  rB                              ; 855C 85 00
        sax                                  ; 855E 22
        inc  rRU                             ; 855F E6 05
        bne  loc_8565                        ; 8561 D0 02
        inc  rRU+1                           ; 8563 E6 06
loc_8565:
        ldy  #86                             ; 8565 A0 56                7607 STB <<6,Y
        tax                                  ; 8567 AA
        lda  rB                              ; 8568 A5 00
        sta  (rRY),y                         ; 856A 91 03
        sax                                  ; 856C 22
        ldy  #81                             ; 856D A0 51                7609 LDX ,U++
        tax                                  ; 856F AA
        lda  (rRU),y                         ; 8570 B1 05
        sec                                  ; 8572 38
        sbc  #80                             ; 8573 E9 50
        sta  rT                              ; 8575 85 09
        dey                                  ; 8577 88
        lda  (rRU),y                         ; 8578 B1 05
        sbc  #0                              ; 857A E9 00
        sta  rRX+1                           ; 857C 85 02
        lda  rT                              ; 857E A5 09
        sta  rRX                             ; 8580 85 01
        sax                                  ; 8582 22
        tax                                  ; 8583 AA
        clc                                  ; 8584 18
        lda  rRU                             ; 8585 A5 05
        adc  #2                              ; 8587 69 02
        sta  rRU                             ; 8589 85 05
        bcc  loc_858F                        ; 858B 90 02
        inc  rRU+1                           ; 858D E6 06
loc_858F:
        txa                                  ; 858F 8A
        ldy  #88                             ; 8590 A0 58                760B STX <<7,Y
        tax                                  ; 8592 AA
        clc                                  ; 8593 18
        lda  rRX                             ; 8594 A5 01
        adc  #80                             ; 8596 69 50
        sta  (rRY),y                         ; 8598 91 03
        dey                                  ; 859A 88
        lda  rRX+1                           ; 859B A5 02
        adc  #0                              ; 859D 69 00
        sta  (rRY),y                         ; 859F 91 03
        sax                                  ; 85A1 22
        tax                                  ; 85A2 AA                   760D LEAY <<$0B,Y
        clc                                  ; 85A3 18
        lda  rRY                             ; 85A4 A5 03
        adc  #11                             ; 85A6 69 0B
        sta  rRY                             ; 85A8 85 03
        bcc  loc_85AE                        ; 85AA 90 02
        inc  rRY+1                           ; 85AC E6 04
loc_85AE:
        txa                                  ; 85AE 8A
        dec  a                               ; 85AF 3A                   760F DECA
        beq  loc_85B5                        ; 85B0 F0 03                7610 BNE loc_7601
        jmp  loc_8522                        ; 85B2 4C 22 85
loc_85B5:
        rts                                  ; 85B5 60                   7612 RTS

; ---- player_frame_extra: player_update plus the calls to update_enemies and update_spawning.
player_frame_extra:
        jsr  player_update                   ; 85B6 20 BF 85             7613 JSR player_update
        jsr  update_enemies                  ; 85B9 20 D1 5E             7616 JSR update_enemies
        jmp  update_spawning                 ; 85BC 4C 40 59             7619 JMP update_spawning

; ---- player_update: per-frame player entry. Handles energy bar, item object, action state
; machine and the fly-by bonus object.
player_update:
        ldx  #<(pl_dead-80)                  ; 85BF A2 C0                761C LDX #pl_dead
        stx  rRX                             ; 85C1 86 01
        ldx  #>(pl_dead-80)                  ; 85C3 A2 30
        stx  rRX+1                           ; 85C5 86 02
        inc  a                               ; 85C7 1A                   761F INCA
        sta  pl_upper_on                     ; 85C8 8D 20 31             7620 STA pl_upper_on
        ldx  #<($0180)                       ; 85CB A2 80                7623 LDD #$0180   ; walk speed while holding the thrown-type item
        stx  rB                              ; 85CD 86 00
        lda  #>($0180)                       ; 85CF A9 01
        sta  pl_item_walk_speed              ; 85D1 8D 78 31             7626 STD pl_item_walk_speed
        ldx  rB                              ; 85D4 A6 00
        stx  pl_item_walk_speed+1            ; 85D6 8E 79 31
        jsr  player_energy_and_item          ; 85D9 20 F8 86             7629 JSR player_energy_and_item
        ldy  #65                             ; 85DC A0 41                762C LDA <<-$0F,X   ; one damage unit left: flash the player's colour
        lda  (rRX),y                         ; 85DE B1 01
        cmp  #$03                            ; 85E0 C9 03                762E CMPA #$03
        bne  loc_8613                        ; 85E2 D0 2F                7630 BNE loc_7650
        ldy  #73                             ; 85E4 A0 49                7632 LDA <<-7,X
        lda  (rRX),y                         ; 85E6 B1 01
        ora  #$02                            ; 85E8 09 02                7634 ORA #$02
        ldy  #73                             ; 85EA A0 49                7636 STA <<-7,X
        sta  (rRX),y                         ; 85EC 91 01
        sta  pl_limb_attr                    ; 85EE 8D 49 31             7638 STA pl_limb_attr
        sta  pl_upper_attr                   ; 85F1 8D 29 31             763B STA pl_upper_attr
        ldx  frame_count_lo                  ; 85F4 AE 20 2A             763E LDB <frame_count_lo
        stx  rB                              ; 85F7 86 00
        tax                                  ; 85F9 AA                   7640 ANDB #$04
        lda  rB                              ; 85FA A5 00
        and  #$04                            ; 85FC 29 04
        sta  rB                              ; 85FE 85 00
        sax                                  ; 8600 22
        beq  loc_8613                        ; 8601 F0 10                7642 BEQ loc_7650
        ldy  #73                             ; 8603 A0 49                7644 LDA <<-7,X
        lda  (rRX),y                         ; 8605 B1 01
        and  #$FC                            ; 8607 29 FC                7646 ANDA #$FC
        ldy  #73                             ; 8609 A0 49                7648 STA <<-7,X
        sta  (rRX),y                         ; 860B 91 01
        sta  pl_limb_attr                    ; 860D 8D 49 31             764A STA pl_limb_attr
        sta  pl_upper_attr                   ; 8610 8D 29 31             764D STA pl_upper_attr
loc_8613:
        inc  a                               ; 8613 1A                   7650 INCA
        sta  pl_body_on                      ; 8614 8D 00 31             7651 STA pl_body_on
        sta  pl_upper_on                     ; 8617 8D 20 31             7654 STA pl_upper_on
        lda  stage_phase                     ; 861A AD 9A 2A             7657 LDA <stage_phase   ; fly-by bonus: skipped when stage_phase set or already used
        beq  loc_8622                        ; 861D F0 03                7659 BNE loc_76D3
        jmp  loc_86D1                        ; 861F 4C D1 86
loc_8622:
        lda  flyby_state                     ; 8622 AD 9B 2A             765B LDA <flyby_state
        cmp  #$02                            ; 8625 C9 02                765D CMPA #$02
        bne  loc_862C                        ; 8627 D0 03                765F BEQ loc_76D3
        jmp  loc_86D1                        ; 8629 4C D1 86
loc_862C:
        lda  flyby_active                    ; 862C AD 34 31             7661 LDA flyby_active
        bne  flyby_move                      ; 862F D0 54                7664 BNE flyby_move
        lda  special_hit_count               ; 8631 AD 33 31             7666 LDA special_hit_count   ; needs two hits on the first enemy
        cmp  #$02                            ; 8634 C9 02                7669 CMPA #$02
        beq  loc_863B                        ; 8636 F0 03                766B BNE loc_76D3
        jmp  loc_86D1                        ; 8638 4C D1 86
loc_863B:
        sta  flyby_sprite                    ; 863B 8D E0 32             766D STA flyby_sprite   ; spawn bonus object at the left edge, at player height + 8
        lda  #$10                            ; 863E A9 10                7670 LDA #$10
        sta  boss_limb_x                     ; 8640 8D E4 32             7672 STA boss_limb_x
        lda  pl_y                            ; 8643 AD 06 31             7675 LDA pl_y
        clc                                  ; 8646 18                   7678 ADDA #$08
        adc  #$08                            ; 8647 69 08
        sta  boss_limb_y                     ; 8649 8D E6 32             767A STA boss_limb_y
        sta  spr3300_y                       ; 864C 8D 06 33             767D STA spr3300_y
        lda  #$80                            ; 864F A9 80                7680 LDA #$80
        sta  spr32E0_attr                    ; 8651 8D E9 32             7682 STA spr32E0_attr
        sta  spr3300_attr                    ; 8654 8D 09 33             7685 STA spr3300_attr
        lda  stage_in_loop                   ; 8657 AD 79 2A             7688 LDA <stage_in_loop
        ldx  #<(stage_flyby_code_tbl-80)     ; 865A A2 2F                768A LDU #stage_flyby_code_tbl
        stx  rRU                             ; 865C 86 05
        ldx  #>(stage_flyby_code_tbl-80)     ; 865E A2 CF
        stx  rRU+1                           ; 8660 86 06
        tax                                  ; 8662 AA                   768D LDB A,U
        clc                                  ; 8663 18
        adc  #80                             ; 8664 69 50
        tay                                  ; 8666 A8
        txa                                  ; 8667 8A
        lda  (rRU),y                         ; 8668 B1 05
        sta  rB                              ; 866A 85 00
        ldx  rB                              ; 866C A6 00                768F STB spr32E0_code
        stx  spr32E0_code                    ; 866E 8E E8 32
        lda  #$01                            ; 8671 A9 01                7692 LDA #$01
        sta  flyby_active                    ; 8673 8D 34 31             7694 STA flyby_active
        sta  flyby_state                     ; 8676 8D 9B 2A             7697 STA <flyby_state
        ldx  #<($0405)                       ; 8679 A2 05                7699 LDD #$0405   ; score task (4) index 5
        stx  rB                              ; 867B 86 00
        lda  #>($0405)                       ; 867D A9 04
        jsr  post_task                       ; 867F 20 37 FA             769C JSR post_task
        jsr  snd_sfx_15                      ; 8682 20 3A F9             769F JSR snd_sfx_15
flyby_move:
        ldx  boss_limb_x+1                   ; 8685 AE E5 32             76A2 LDD boss_limb_x
        stx  rB                              ; 8688 86 00
        lda  boss_limb_x                     ; 868A AD E4 32
        cmp  #$E8                            ; 868D C9 E8                76A5 CMPA #$E8
        beq  loc_8693                        ; 868F F0 02                76A7 BHI flyby_end
        bcs  flyby_end                       ; 8691 B0 20
loc_8693:
        tax                                  ; 8693 AA                   76A9 ADDD #$0140   ; move right until X > $E8
        clc                                  ; 8694 18
        lda  rB                              ; 8695 A5 00
        adc  #<($0140)                       ; 8697 69 40
        sta  rB                              ; 8699 85 00
        txa                                  ; 869B 8A
        adc  #>($0140)                       ; 869C 69 01
        sta  boss_limb_x                     ; 869E 8D E4 32             76AC STD boss_limb_x
        ldx  rB                              ; 86A1 A6 00
        stx  boss_limb_x+1                   ; 86A3 8E E5 32
        clc                                  ; 86A6 18                   76AF ADDA #$10
        adc  #$10                            ; 86A7 69 10
        sta  spr3300_x                       ; 86A9 8D 04 33             76B1 STD spr3300_x
        ldx  rB                              ; 86AC A6 00
        stx  spr3300_x+1                     ; 86AE 8E 05 33
        bra  loc_86D1                        ; 86B1 80 1E                76B4 BRA loc_76D3
flyby_end:
        lda  #$02                            ; 86B3 A9 02                76B6 LDA #$02
        sta  flyby_state                     ; 86B5 8D 9B 2A             76B8 STA <flyby_state
        cla                                  ; 86B8 62                   76BA CLRA
        sta  flyby_sprite                    ; 86B9 8D E0 32             76BB STA flyby_sprite
        sta  flyby_sprite2                   ; 86BC 8D 00 33             76BE STA flyby_sprite2
        sta  boss_limb_x                     ; 86BF 8D E4 32             76C1 STA boss_limb_x
        sta  boss_limb_y                     ; 86C2 8D E6 32             76C4 STA boss_limb_y
        sta  spr32E0_code                    ; 86C5 8D E8 32             76C7 STA spr32E0_code
        sta  spr32E0_attr                    ; 86C8 8D E9 32             76CA STA spr32E0_attr
        sta  flyby_active                    ; 86CB 8D 34 31             76CD STA flyby_active
        sta  special_hit_count               ; 86CE 8D 33 31             76D0 STA special_hit_count
loc_86D1:
        rts                                  ; 86D1 60                   76D3 RTS

; ---- flyby_collect: player attack touched the bonus object; show score sprite, add points once.
flyby_collect:
        lda  spr3300_code                    ; 86D2 AD 08 33             76D4 LDA spr3300_code
        cmp  #$50                            ; 86D5 C9 50                76D7 CMPA #$50
        beq  loc_86D1                        ; 86D7 F0 F8                76D9 BEQ loc_76D3
        jsr  snd_sfx_0d                      ; 86D9 20 2F F9             76DB JSR snd_sfx_0d
        ldx  #<($4650)                       ; 86DC A2 50                76DE LDD #$4650
        stx  rB                              ; 86DE 86 00
        lda  #>($4650)                       ; 86E0 A9 46
        sta  spr32E0_code                    ; 86E2 8D E8 32             76E1 STA spr32E0_code
        ldx  rB                              ; 86E5 A6 00                76E4 STB spr3300_code
        stx  spr3300_code                    ; 86E7 8E 08 33
        ldx  rB                              ; 86EA A6 00                76E7 STB flyby_sprite2
        stx  flyby_sprite2                   ; 86EC 8E 00 33
        ldx  #<($0407)                       ; 86EF A2 07                76EA LDD #$0407   ; score task (4) index 7
        stx  rB                              ; 86F1 86 00
        lda  #>($0407)                       ; 86F3 A9 04
        jmp  post_task                       ; 86F5 4C 37 FA             76ED JMP post_task

; ---- player_energy_and_item: low-energy sound, energy bar, then item / action handling.
player_energy_and_item:
        lda  clear_timer                     ; 86F8 AD 31 30             76F0 LDA clear_timer
        bne  energy_bar_draw                 ; 86FB D0 33                76F3 BNE energy_bar_draw
        ldy  #67                             ; 86FD A0 43                76F5 LDA <<-$0D,X
        lda  (rRX),y                         ; 86FF B1 01
        bne  energy_bar_draw                 ; 8701 D0 2D                76F7 BNE energy_bar_draw
        ldy  #65                             ; 8703 A0 41                76F9 LDA <<-$0F,X
        lda  (rRX),y                         ; 8705 B1 01
        cmp  #$03                            ; 8707 C9 03                76FB CMPA #$03   ; pl_damage = 3 (one unit left), only once
        bne  energy_bar_draw                 ; 8709 D0 25                76FD BNE energy_bar_draw
        ldy  #67                             ; 870B A0 43                76FF STA <<-$0D,X
        sta  (rRX),y                         ; 870D 91 01
        ldx  stage_x2                        ; 870F AE B9 2A             7701 LDB <stage_x2
        stx  rB                              ; 8712 86 00
        ldx  #<(stage_event_sound_tbl-80)    ; 8714 A2 34                7703 LDY #stage_event_sound_tbl
        stx  rRY                             ; 8716 86 03
        ldx  #>(stage_event_sound_tbl-80)    ; 8718 A2 CF
        stx  rRY+1                           ; 871A 86 04
        lda  rB                              ; 871C A5 00                7707 JSR [B,Y]   ; per-stage sound request (stage_event_sound_tbl)
        clc                                  ; 871E 18
        adc  #80                             ; 871F 69 50
        tay                                  ; 8721 A8
        lda  (rRY),y                         ; 8722 B1 03
        sta  rJ+1                            ; 8724 85 0C
        iny                                  ; 8726 C8
        lda  (rRY),y                         ; 8727 B1 03
        sta  rJ                              ; 8729 85 0B
        jsr  rcall_J                         ; 872B 20 98 E2
        bra  energy_bar_draw                 ; 872E 80 00                7709 BRA energy_bar_draw

; ---- energy bar: one colour-RAM cell per damage unit from $3A23 upward (step -$20);
; the newest one blinks with play tick bit 3.
energy_bar_draw:
        ldx  #$01                            ; 8730 A2 01                770B LDB #$01
        stx  rB                              ; 8732 86 00
        lda  frame_count_lo                  ; 8734 AD 20 2A             770D LDA <frame_count_lo
        and  #$08                            ; 8737 29 08                770F ANDA #$08
        beq  loc_873D                        ; 8739 F0 02                7711 BEQ loc_7715
        stz  rB                              ; 873B 64 00                7713 LDB #$00
loc_873D:
        ldy  #65                             ; 873D A0 41                7715 LDA <<-$0F,X
        lda  (rRX),y                         ; 873F B1 01
        beq  player_item_check               ; 8741 F0 49                7717 BEQ player_item_check
        ldy  #65                             ; 8743 A0 41                7719 LDA <<-$0F,X
        lda  (rRX),y                         ; 8745 B1 01
        cmp  #$04                            ; 8747 C9 04                771B CMPA #$04
        beq  loc_877E                        ; 8749 F0 33                771D BEQ loc_773A
        sta  tmp_51                          ; 874B 8D 51 2A             771F STA <tmp_51
        ldx  #<(vram_3E23-80)                ; 874E A2 D3                7721 LDY #vram_3E23
        stx  rRY                             ; 8750 86 03
        ldx  #>(vram_3E23-80)                ; 8752 A2 3D
        stx  rRY+1                           ; 8754 86 04
loc_8756:
        tax                                  ; 8756 AA                   7725 LEAY <-$20,Y
        sec                                  ; 8757 38
        lda  rRY                             ; 8758 A5 03
        sbc  #32                             ; 875A E9 20
        sta  rRY                             ; 875C 85 03
        bcs  loc_8762                        ; 875E B0 02
        dec  rRY+1                           ; 8760 C6 04
loc_8762:
        txa                                  ; 8762 8A
        dec  tmp_51                          ; 8763 CE 51 2A             7728 DEC <tmp_51
        beq  loc_8771                        ; 8766 F0 09                772A BEQ loc_7734
        lda  #$01                            ; 8768 A9 01                772C LDA #$01
        ldy  #80                             ; 876A A0 50                772E STA >-$400,Y
        jsr  vput4Y                          ; 876C 20 3A E5
        bra  loc_8756                        ; 876F 80 E5                7732 BRA loc_7725
loc_8771:
        ldy  #80                             ; 8771 A0 50                7734 STB >-$400,Y
        tax                                  ; 8773 AA
        lda  rB                              ; 8774 A5 00
        phx                                  ; 8776 DA
        jsr  vput4Y                          ; 8777 20 3A E5
        plx                                  ; 877A FA
        sax                                  ; 877B 22
        bra  player_item_check               ; 877C 80 0E                7738 BRA player_item_check
loc_877E:
        lda  #$01                            ; 877E A9 01                773A LDA #$01
        ldx  #<(cram_39C3)                   ; 8780 A2 C3                773C STA cram_39C3   ; fourth cell
        stx  rP                              ; 8782 86 07
        ldx  #>(cram_39C3)                   ; 8784 A2 39
        stx  rP+1                            ; 8786 86 08
        cly                                  ; 8788 C2
        jsr  vputP                           ; 8789 20 8F E5
player_item_check:
        ldy  #66                             ; 878C A0 42                773F LDA <<-$0E,X
        lda  (rRX),y                         ; 878E B1 01
        beq  loc_87A0                        ; 8790 F0 0E                7741 BEQ loc_774C
        cmp  #$6F                            ; 8792 C9 6F                7743 CMPA #$6F   ; item about to run low: restart walk animation
        bne  loc_879D                        ; 8794 D0 07                7745 BNE loc_7749
        ldy  #86                             ; 8796 A0 56                7747 INC <<6,X
        lda  (rRX),y                         ; 8798 B1 01
        inc  a                               ; 879A 1A
        sta  (rRX),y                         ; 879B 91 01
loc_879D:
        jmp  player_step_with_item           ; 879D 4C CB A2             7749 JMP player_step_with_item   ; holding an item
loc_87A0:
        ldy  #79                             ; 87A0 A0 4F                774C LDA <<-1,X   ; no item object in play
        lda  (rRX),y                         ; 87A2 B1 01
        bne  item_object_update              ; 87A4 D0 0D                774E BNE item_object_update
        cla                                  ; 87A6 62                   7750 CLRA
        sta  item_on                         ; 87A7 8D 60 31             7751 STA item_on
        sta  item_x                          ; 87AA 8D 64 31             7754 STA item_x
        sta  item_y                          ; 87AD 8D 66 31             7757 STA item_y
        jmp  item_done                       ; 87B0 4C 5F 8A             775A JMP item_done
item_object_update:
        ldx  rRX                             ; 87B3 A6 01                775D PSHS X
        phx                                  ; 87B5 DA
        ldx  rRX+1                           ; 87B6 A6 02
        phx                                  ; 87B8 DA
        ldx  #<(item_vel_y-80)               ; 87B9 A2 20                775F LDX #item_vel_y   ; X = item object ($3160 record + velocity and type)
        stx  rRX                             ; 87BB 86 01
        ldx  #>(item_vel_y-80)               ; 87BD A2 31
        stx  rRX+1                           ; 87BF 86 02
        lda  item_phase                      ; 87C1 AD 0F 31             7762 LDA item_phase
        cmp  #$01                            ; 87C4 C9 01                7765 CMPA #$01
        beq  item_launch                     ; 87C6 F0 11                7767 BEQ item_launch
        cmp  #$03                            ; 87C8 C9 03                7769 CMPA #$03
        beq  item_launch                     ; 87CA F0 0D                776B BEQ item_launch
        lda  item_mode                       ; 87CC AD 63 31             776D LDA item_mode
        cmp  #$01                            ; 87CF C9 01                7770 CMPA #$01
        bne  loc_87D6                        ; 87D1 D0 03                7772 LBEQ item_thrown_move
        jmp  item_thrown_move                ; 87D3 4C 32 89
loc_87D6:
        jmp  item_fly                        ; 87D6 4C 70 88             7776 BRA item_fly

; ---- item_launch: (item_phase 1 or 3) toss the item upward from the enemy that was hit;
; types 2/3 and an expired item start from the player instead.
item_launch:
        lda  pl_floor_y                      ; 87D9 AD 1B 31             7778 LDA pl_floor_y
        cmp  #$A0                            ; 87DC C9 A0                777B CMPA #$A0   ; weaker toss on the top floor
        bne  loc_87E6                        ; 87DE D0 06                777D BNE loc_7784
        stz  rB                              ; 87E0 64 00                777F LDD #$0500
        lda  #>($0500)                       ; 87E2 A9 05
        bra  loc_87EA                        ; 87E4 80 04                7782 BRA loc_7787
loc_87E6:
        stz  rB                              ; 87E6 64 00                7784 LDD #$0600
        lda  #>($0600)                       ; 87E8 A9 06
loc_87EA:
        ldy  #80                             ; 87EA A0 50                7787 STD ,X
        sta  (rRX),y                         ; 87EC 91 01
        iny                                  ; 87EE C8
        tax                                  ; 87EF AA
        lda  rB                              ; 87F0 A5 00
        sta  (rRX),y                         ; 87F2 91 01
        sax                                  ; 87F4 22
        ldy  #64                             ; 87F5 A0 40                7789 STA <<-$10,X
        sta  (rRX),y                         ; 87F7 91 01
        lda  item_phase                      ; 87F9 AD 0F 31             778B LDA item_phase
        cmp  #$03                            ; 87FC C9 03                778E CMPA #$03
        beq  loc_8810                        ; 87FE F0 10                7790 BEQ loc_779B
        ldx  last_hit_xy+1                   ; 8800 AE 73 31             7792 LDD last_hit_xy
        stx  rB                              ; 8803 86 00
        lda  last_hit_xy                     ; 8805 AD 72 31
        sta  item_x                          ; 8808 8D 64 31             7795 STA item_x
        ldx  rB                              ; 880B A6 00                7798 STB item_y
        stx  item_y                          ; 880D 8E 66 31
loc_8810:
        lda  item_type                       ; 8810 AD 75 31             779B LDA item_type
        cmp  #$02                            ; 8813 C9 02                779E CMPA #$02
        beq  loc_881B                        ; 8815 F0 04                77A0 BEQ loc_77A6
        cmp  #$03                            ; 8817 C9 03                77A2 CMPA #$03
        bne  item_launch_type                ; 8819 D0 10                77A4 BNE item_launch_type
loc_881B:
        lda  pl_x                            ; 881B AD 04 31             77A6 LDA pl_x
        ldx  pl_y                            ; 881E AE 06 31             77A9 LDB pl_y
        stx  rB                              ; 8821 86 00
        sta  item_x                          ; 8823 8D 64 31             77AC STA item_x
        ldx  rB                              ; 8826 A6 00                77AF STB item_y
        stx  item_y                          ; 8828 8E 66 31
item_launch_type:
        lda  pl_facing                       ; 882B AD 0D 31             77B2 LDA pl_facing
        ldy  #84                             ; 882E A0 54                77B5 STA <<4,X
        sta  (rRX),y                         ; 8830 91 01
        lda  item_type                       ; 8832 AD 75 31             77B7 LDA item_type
        beq  loc_883B                        ; 8835 F0 04                77BA BEQ loc_77C0
        cmp  #$04                            ; 8837 C9 04                77BC CMPA #$04
        bne  loc_8840                        ; 8839 D0 05                77BE BNE loc_77C5
loc_883B:
        lda  #$01                            ; 883B A9 01                77C0 LDA #$01
        sta  item_type                       ; 883D 8D 75 31             77C2 STA item_type
loc_8840:
        lda  item_type                       ; 8840 AD 75 31             77C5 LDA item_type
        ldx  #<(item_code_tbl-80)            ; 8843 A2 3E                77C8 LDU #item_code_tbl   ; sprite code per item type
        stx  rRU                             ; 8845 86 05
        ldx  #>(item_code_tbl-80)            ; 8847 A2 CF
        stx  rRU+1                           ; 8849 86 06
        tax                                  ; 884B AA                   77CB LDB A,U
        clc                                  ; 884C 18
        adc  #80                             ; 884D 69 50
        tay                                  ; 884F A8
        txa                                  ; 8850 8A
        lda  (rRU),y                         ; 8851 B1 05
        sta  rB                              ; 8853 85 00
        ldx  rB                              ; 8855 A6 00                77CD STB item_code
        stx  item_code                       ; 8857 8E 68 31
        lda  item_phase                      ; 885A AD 0F 31             77D0 LDA item_phase
        cmp  #$01                            ; 885D C9 01                77D3 CMPA #$01
        beq  loc_886D                        ; 885F F0 0C                77D5 BEQ loc_77E3
        jsr  snd_sfx_06                      ; 8861 20 ED F8             77D7 JSR snd_sfx_06
        inc  pl_walk_start                   ; 8864 EE 16 31             77DA INC pl_walk_start
        stz  orbit_started                   ; 8867 9C 6F 31             77DD CLR orbit_started
        stz  item_mode                       ; 886A 9C 63 31             77E0 CLR item_mode
loc_886D:
        inc  item_phase                      ; 886D EE 0F 31             77E3 INC item_phase

; ---- item_fly: move the airborne item (vertical velocity with gravity $30, sideways drift).
item_fly:
        ldy  #71                             ; 8870 A0 47                77E6 LDD <<-$0A,X
        lda  (rRX),y                         ; 8872 B1 01
        sta  rB                              ; 8874 85 00
        dey                                  ; 8876 88
        lda  (rRX),y                         ; 8877 B1 01
        cmp  #$F0                            ; 8879 C9 F0                77E8 CMPA #$F0
        bcc  loc_8884                        ; 887B 90 07                77EA BCS loc_77EE
        ldy  #64                             ; 887D A0 40                77EC CLR <<-$10,X
        tax                                  ; 887F AA
        cla                                  ; 8880 62
        sta  (rRX),y                         ; 8881 91 01
        sax                                  ; 8883 22
loc_8884:
        ldy  #80                             ; 8884 A0 50                77EE ADDA ,X
        clc                                  ; 8886 18
        adc  (rRX),y                         ; 8887 71 01
        ldy  #70                             ; 8889 A0 46                77F0 STD <<-$0A,X
        sta  (rRX),y                         ; 888B 91 01
        iny                                  ; 888D C8
        lda  rB                              ; 888E A5 00
        sta  (rRX),y                         ; 8890 91 01
        ldy  #81                             ; 8892 A0 51                77F2 LDD ,X
        lda  (rRX),y                         ; 8894 B1 01
        sta  rB                              ; 8896 85 00
        dey                                  ; 8898 88
        lda  (rRX),y                         ; 8899 B1 01
        tax                                  ; 889B AA                   77F4 SUBD #$0030
        sec                                  ; 889C 38
        lda  rB                              ; 889D A5 00
        sbc  #<($0030)                       ; 889F E9 30
        sta  rB                              ; 88A1 85 00
        txa                                  ; 88A3 8A
        sbc  #>($0030)                       ; 88A4 E9 00
        ldy  #80                             ; 88A6 A0 50                77F7 STD ,X
        sta  (rRX),y                         ; 88A8 91 01
        iny                                  ; 88AA C8
        lda  rB                              ; 88AB A5 00
        sta  (rRX),y                         ; 88AD 91 01
        lda  item_phase                      ; 88AF AD 0F 31             77F9 LDA item_phase
        cmp  #$04                            ; 88B2 C9 04                77FC CMPA #$04
        beq  loc_88D2                        ; 88B4 F0 1C                77FE BEQ loc_7810
        ldy  #68                             ; 88B6 A0 44                7800 LDA <<-$0C,X   ; phases below 4 drift 1 pixel per frame
        lda  (rRX),y                         ; 88B8 B1 01
        ldy  #84                             ; 88BA A0 54                7802 LDB <<4,X
        tax                                  ; 88BC AA
        lda  (rRX),y                         ; 88BD B1 01
        sta  rB                              ; 88BF 85 00
        sax                                  ; 88C1 22
        beq  loc_88C9                        ; 88C2 F0 05                7804 BEQ loc_780A
        clc                                  ; 88C4 18                   7806 ADDA #$01
        adc  #$01                            ; 88C5 69 01
        bra  loc_88CC                        ; 88C7 80 03                7808 BRA loc_780C
loc_88C9:
        sec                                  ; 88C9 38                   780A SUBA #$01
        sbc  #$01                            ; 88CA E9 01
loc_88CC:
        ldy  #68                             ; 88CC A0 44                780C STA <<-$0C,X
        sta  (rRX),y                         ; 88CE 91 01
        bra  loc_8917                        ; 88D0 80 45                780E BRA loc_782C
loc_88D2:
        ldy  #84                             ; 88D2 A0 54                7810 LDB <<4,X
        lda  (rRX),y                         ; 88D4 B1 01
        sta  rB                              ; 88D6 85 00
        beq  loc_88F0                        ; 88D8 F0 16                7812 BEQ loc_781B
        ldy  #69                             ; 88DA A0 45                7814 LDD <<-$0C,X   ; phase 4 (expired) leaves at 2 pixels per frame
        lda  (rRX),y                         ; 88DC B1 01
        sta  rB                              ; 88DE 85 00
        dey                                  ; 88E0 88
        lda  (rRX),y                         ; 88E1 B1 01
        tax                                  ; 88E3 AA                   7816 ADDD #$0200
        clc                                  ; 88E4 18
        lda  rB                              ; 88E5 A5 00
        adc  #<($0200)                       ; 88E7 69 00
        sta  rB                              ; 88E9 85 00
        txa                                  ; 88EB 8A
        adc  #>($0200)                       ; 88EC 69 02
        bra  loc_8904                        ; 88EE 80 14                7819 BRA loc_7820
loc_88F0:
        ldy  #69                             ; 88F0 A0 45                781B LDD <<-$0C,X
        lda  (rRX),y                         ; 88F2 B1 01
        sta  rB                              ; 88F4 85 00
        dey                                  ; 88F6 88
        lda  (rRX),y                         ; 88F7 B1 01
        tax                                  ; 88F9 AA                   781D SUBD #$0200
        sec                                  ; 88FA 38
        lda  rB                              ; 88FB A5 00
        sbc  #<($0200)                       ; 88FD E9 00
        sta  rB                              ; 88FF 85 00
        txa                                  ; 8901 8A
        sbc  #>($0200)                       ; 8902 E9 02
loc_8904:
        ldy  #68                             ; 8904 A0 44                7820 STD <<-$0C,X
        sta  (rRX),y                         ; 8906 91 01
        iny                                  ; 8908 C8
        lda  rB                              ; 8909 A5 00
        sta  (rRX),y                         ; 890B 91 01
        lda  item_type                       ; 890D AD 75 31             7822 LDA item_type
        cmp  #$02                            ; 8910 C9 02                7825 CMPA #$02
        bne  loc_8917                        ; 8912 D0 03                7827 BNE loc_782C
        stz  shot2_on                        ; 8914 9C 80 31             7829 CLR shot2_on
loc_8917:
        lda  #$80                            ; 8917 A9 80                782C LDA #$80
        ldy  #73                             ; 8919 A0 49                782E STA <<-7,X
        sta  (rRX),y                         ; 891B 91 01
        ldx  frame_count_lo                  ; 891D AE 20 2A             7830 LDB <frame_count_lo
        stx  rB                              ; 8920 86 00
        lda  rB                              ; 8922 A5 00                7832 ANDB #$03
        and  #$03                            ; 8924 29 03
        sta  rB                              ; 8926 85 00
        bne  item_offscreen_check            ; 8928 D0 6A                7834 BNE item_offscreen_check
        lda  #$82                            ; 892A A9 82                7836 LDA #$82
        ldy  #73                             ; 892C A0 49                7838 STA <<-7,X
        sta  (rRX),y                         ; 892E 91 01
        bra  item_offscreen_check            ; 8930 80 62                783A BRA item_offscreen_check
item_thrown_move:
        ldx  item_throw_timer                ; 8932 AE 59 31             783C LDB item_throw_timer   ; thrown item's lifetime
        stx  rB                              ; 8935 86 00
        bne  loc_8941                        ; 8937 D0 08                783F BNE loc_7849
        stz  pl_item_timer                   ; 8939 9C 02 31             7841 CLR pl_item_timer   ; ran out: drop it (item_phase 3)
        lda  #$03                            ; 893C A9 03                7844 LDA #$03
        sta  item_phase                      ; 893E 8D 0F 31             7846 STA item_phase
loc_8941:
        ldx  pl_facing                       ; 8941 AE 0D 31             7849 LDB pl_facing
        stx  rB                              ; 8944 86 00
        bne  loc_895E                        ; 8946 D0 16                784C BNE loc_7855
        ldy  #69                             ; 8948 A0 45                784E LDD <<-$0C,X
        lda  (rRX),y                         ; 894A B1 01
        sta  rB                              ; 894C 85 00
        dey                                  ; 894E 88
        lda  (rRX),y                         ; 894F B1 01
        tax                                  ; 8951 AA                   7850 ADDD #$0480
        clc                                  ; 8952 18
        lda  rB                              ; 8953 A5 00
        adc  #<($0480)                       ; 8955 69 80
        sta  rB                              ; 8957 85 00
        txa                                  ; 8959 8A
        adc  #>($0480)                       ; 895A 69 04
        bra  loc_8972                        ; 895C 80 14                7853 BRA loc_785A
loc_895E:
        ldy  #69                             ; 895E A0 45                7855 LDD <<-$0C,X
        lda  (rRX),y                         ; 8960 B1 01
        sta  rB                              ; 8962 85 00
        dey                                  ; 8964 88
        lda  (rRX),y                         ; 8965 B1 01
        tax                                  ; 8967 AA                   7857 SUBD #$0480
        sec                                  ; 8968 38
        lda  rB                              ; 8969 A5 00
        sbc  #<($0480)                       ; 896B E9 80
        sta  rB                              ; 896D 85 00
        txa                                  ; 896F 8A
        sbc  #>($0480)                       ; 8970 E9 04
loc_8972:
        ldy  #68                             ; 8972 A0 44                785A STD <<-$0C,X
        sta  (rRX),y                         ; 8974 91 01
        iny                                  ; 8976 C8
        lda  rB                              ; 8977 A5 00
        sta  (rRX),y                         ; 8979 91 01
        lda  #$02                            ; 897B A9 02                785C LDA #$02
        sta  hit_test_mode                   ; 897D 8D 61 31             785E STA hit_test_mode
        ldx  rRX                             ; 8980 A6 01                7861 PSHS X
        phx                                  ; 8982 DA
        ldx  rRX+1                           ; 8983 A6 02
        phx                                  ; 8985 DA
        lda  #$02                            ; 8986 A9 02                7863 LDA #$02
        sta  attack_source                   ; 8988 8D 55 31             7865 STA attack_source
        jsr  attack_test_enemies             ; 898B 20 98 8A             7868 JSR attack_test_enemies   ; thrown item hits enemies
        plx                                  ; 898E FA                   786B PULS X
        stx  rRX+1                           ; 898F 86 02
        plx                                  ; 8991 FA
        stx  rRX                             ; 8992 86 01
item_offscreen_check:
        ldy  #68                             ; 8994 A0 44                786D LDA <<-$0C,X
        lda  (rRX),y                         ; 8996 B1 01
        cmp  #$F8                            ; 8998 C9 F8                786F CMPA #$F8
        beq  loc_899E                        ; 899A F0 02                7871 BHI item_lost
        bcs  item_lost                       ; 899C B0 0E
loc_899E:
        cmp  #$08                            ; 899E C9 08                7873 CMPA #$08
        bcc  item_lost                       ; 89A0 90 0A                7875 BCS item_lost
        ldy  #70                             ; 89A2 A0 46                7877 LDA <<-$0A,X
        lda  (rRX),y                         ; 89A4 B1 01
        cmp  #$10                            ; 89A6 C9 10                7879 CMPA #$10
        beq  item_lost                       ; 89A8 F0 02                787B BHI item_catch_test
        bcs  item_catch_test                 ; 89AA B0 29
item_lost:
        inc  item_type                       ; 89AC EE 75 31             787D INC item_type   ; a missed item comes back as the next type
        cla                                  ; 89AF 62                   7880 CLRA
        stz  rB                              ; 89B0 64 00                7881 CLRB
        ldy  #64                             ; 89B2 A0 40                7882 STA <<-$10,X
        sta  (rRX),y                         ; 89B4 91 01
        ldy  #68                             ; 89B6 A0 44                7884 STD <<-$0C,X
        sta  (rRX),y                         ; 89B8 91 01
        iny                                  ; 89BA C8
        tax                                  ; 89BB AA
        lda  rB                              ; 89BC A5 00
        sta  (rRX),y                         ; 89BE 91 01
        sax                                  ; 89C0 22
        ldy  #70                             ; 89C1 A0 46                7886 STD <<-$0A,X
        sta  (rRX),y                         ; 89C3 91 01
        iny                                  ; 89C5 C8
        tax                                  ; 89C6 AA
        lda  rB                              ; 89C7 A5 00
        sta  (rRX),y                         ; 89C9 91 01
        sax                                  ; 89CB 22
        sta  item_phase                      ; 89CC 8D 0F 31             7888 STA item_phase
        sta  pl_item_timer                   ; 89CF 8D 02 31             788B STA pl_item_timer
        sta  item_mode                       ; 89D2 8D 63 31             788E STA item_mode
item_catch_test:
        plx                                  ; 89D5 FA                   7891 PULS X
        stx  rRX+1                           ; 89D6 86 02
        plx                                  ; 89D8 FA
        stx  rRX                             ; 89D9 86 01
        ldx  #<(item_vel_y-80)               ; 89DB A2 20                7893 LDU #item_vel_y
        stx  rRU                             ; 89DD 86 05
        ldx  #>(item_vel_y-80)               ; 89DF A2 31
        stx  rRU+1                           ; 89E1 86 06
        ldy  #80                             ; 89E3 A0 50                7896 LDA ,U   ; can only be caught while falling (negative velocity)
        lda  (rRU),y                         ; 89E5 B1 05
        bpl  item_done                       ; 89E7 10 76                7898 BPL item_done
        ldy  #68                             ; 89E9 A0 44                789A LDA <<-$0C,U
        lda  (rRU),y                         ; 89EB B1 05
        ldy  #68                             ; 89ED A0 44                789C SUBA <<-$0C,X
        sec                                  ; 89EF 38
        sbc  (rRX),y                         ; 89F0 F1 01
        clc                                  ; 89F2 18                   789E ADDA #$0D
        adc  #$0D                            ; 89F3 69 0D
        cmp  #$1A                            ; 89F5 C9 1A                78A0 CMPA #$1A
        bcc  loc_89FB                        ; 89F7 90 02                78A2 BCS loc_78A6
        bra  item_done                       ; 89F9 80 64                78A4 BRA item_done
loc_89FB:
        ldy  #70                             ; 89FB A0 46                78A6 LDA <<-$0A,U
        lda  (rRU),y                         ; 89FD B1 05
        ldy  #70                             ; 89FF A0 46                78A8 SUBA <<-$0A,X
        sec                                  ; 8A01 38
        sbc  (rRX),y                         ; 8A02 F1 01
        clc                                  ; 8A04 18                   78AA ADDA #$0D
        adc  #$0D                            ; 8A05 69 0D
        cmp  #$1A                            ; 8A07 C9 1A                78AC CMPA #$1A
        beq  loc_8A0D                        ; 8A09 F0 02                78AE BHI item_done
        bcs  item_done                       ; 8A0B B0 52
loc_8A0D:
        lda  item_type                       ; 8A0D AD 75 31             78B0 LDA item_type   ; type 2 catch while staggered cancels the stagger pose and unlocks contact
        cmp  #$02                            ; 8A10 C9 02                78B3 CMPA #$02
        bne  loc_8A2D                        ; 8A12 D0 19                78B5 BNE loc_78C9
        ldy  #90                             ; 8A14 A0 5A                78B7 LDA <<$0A,X
        lda  (rRX),y                         ; 8A16 B1 01
        cmp  #$0A                            ; 8A18 C9 0A                78B9 CMPA #$0A
        bne  loc_8A2D                        ; 8A1A D0 11                78BB BNE loc_78C9
        stz  contact_lock                    ; 8A1C 9C 32 30             78BD CLR contact_lock
        ldx  #<($0F07)                       ; 8A1F A2 07                78C0 LDD #$0F07
        stx  rB                              ; 8A21 86 00
        lda  #>($0F07)                       ; 8A23 A9 0F
        sta  pl_body_code                    ; 8A25 8D 08 31             78C3 STA pl_body_code
        ldx  rB                              ; 8A28 A6 00                78C6 STB pl_upper_code
        stx  pl_upper_code                   ; 8A2A 8E 28 31
loc_8A2D:
        lda  item_type                       ; 8A2D AD 75 31             78C9 LDA item_type
        cmp  #$01                            ; 8A30 C9 01                78CC CMPA #$01
        bne  loc_8A46                        ; 8A32 D0 12                78CE BNE loc_78E0
        lda  #$90                            ; 8A34 A9 90                78D0 LDA #$90   ; type 1: hold $90, throw lifetime $90
        ldy  #66                             ; 8A36 A0 42                78D2 STA <<-$0E,X
        sta  (rRX),y                         ; 8A38 91 01
        lda  item_throw_timer                ; 8A3A AD 59 31             78D4 LDA item_throw_timer
        bne  loc_8A4C                        ; 8A3D D0 0D                78D7 BNE loc_78E4
        lda  #$90                            ; 8A3F A9 90                78D9 LDA #$90
        sta  item_throw_timer                ; 8A41 8D 59 31             78DB STA item_throw_timer
        bra  loc_8A4C                        ; 8A44 80 06                78DE BRA loc_78E4
loc_8A46:
        lda  #$60                            ; 8A46 A9 60                78E0 LDA #$60   ; other types: hold $60
        ldy  #66                             ; 8A48 A0 42                78E2 STA <<-$0E,X
        sta  (rRX),y                         ; 8A4A 91 01
loc_8A4C:
        cla                                  ; 8A4C 62                   78E4 CLRA
        stz  rB                              ; 8A4D 64 00                78E5 CLRB
        ldy  #79                             ; 8A4F A0 4F                78E6 STA <<-1,X
        sta  (rRX),y                         ; 8A51 91 01
        sta  shot_fire_req                   ; 8A53 8D 54 31             78E8 STA shot_fire_req
        sta  item_on                         ; 8A56 8D 60 31             78EB STA item_on
        sta  item_mode                       ; 8A59 8D 63 31             78EE STA item_mode
        jsr  snd_sfx_0b                      ; 8A5C 20 0E F9             78F1 JSR snd_sfx_0b   ; pick-up sound
item_done:
        lda  item_type                       ; 8A5F AD 75 31             78F4 LDA item_type
        cmp  #$02                            ; 8A62 C9 02                78F7 CMPA #$02
        beq  loc_8A90                        ; 8A64 F0 2A                78F9 BEQ loc_790D
        ldy  #90                             ; 8A66 A0 5A                78FB LDA <<$0A,X   ; idle: preset jump velocities and remember the floor height
        lda  (rRX),y                         ; 8A68 B1 01
        bne  loc_8A90                        ; 8A6A D0 24                78FD BNE loc_790D
        stz  rB                              ; 8A6C 64 00                78FF LDD #$0300
        lda  #>($0300)                       ; 8A6E A9 03
        ldy  #92                             ; 8A70 A0 5C                7902 STD <<$0C,X   ; jump velocity 3.0
        sta  (rRX),y                         ; 8A72 91 01
        iny                                  ; 8A74 C8
        lda  rB                              ; 8A75 A5 00
        sta  (rRX),y                         ; 8A77 91 01
        ldx  #<($0580)                       ; 8A79 A2 80                7904 LDD #$0580
        stx  rB                              ; 8A7B 86 00
        lda  #>($0580)                       ; 8A7D A9 05
        ldy  #94                             ; 8A7F A0 5E                7907 STD <<$0E,X   ; floor-up velocity 5.5
        sta  (rRX),y                         ; 8A81 91 01
        iny                                  ; 8A83 C8
        lda  rB                              ; 8A84 A5 00
        sta  (rRX),y                         ; 8A86 91 01
        ldy  #70                             ; 8A88 A0 46                7909 LDA <<-$0A,X
        lda  (rRX),y                         ; 8A8A B1 01
        ldy  #91                             ; 8A8C A0 5B                790B STA <<$0B,X
        sta  (rRX),y                         ; 8A8E 91 01
loc_8A90:
        jmp  player_step                     ; 8A90 4C AA 93             790D JMP player_step
attack_test_foot:
        lda  #$01                            ; 8A93 A9 01                7910 LDA #$01
        sta  hit_test_mode                   ; 8A95 8D 61 31             7912 STA hit_test_mode

; ---- attack_test_enemies: test the player's foot (limb record) or item sprite against
; the enemy records (step $20; 17 records, or 6 in a boss round, then the boss test).
; A hit writes the reaction flags to record byte +$18 (from record base): bit7 kick,
; bit6 item, bit5 knock to the left.
attack_test_enemies:
        lda  round_end_flag                  ; 8A98 AD C2 2A             7915 LDA <round_end_flag
        beq  loc_8A9E                        ; 8A9B F0 01                7917 BEQ loc_791A
        rts                                  ; 8A9D 60                   7919 RTS
loc_8A9E:
        ldx  #<(pl_dead-80)                  ; 8A9E A2 C0                791A LDX #pl_dead
        stx  rRX                             ; 8AA0 86 01
        ldx  #>(pl_dead-80)                  ; 8AA2 A2 30
        stx  rRX+1                           ; 8AA4 86 02
        lda  boss_round                      ; 8AA6 AD 98 2A             791D LDA <boss_round
        bne  loc_8AAF                        ; 8AA9 D0 04                791F BNE loc_7925
        lda  #$11                            ; 8AAB A9 11                7921 LDA #$11
        bra  loc_8AB1                        ; 8AAD 80 02                7923 BRA loc_7927
loc_8AAF:
        lda  #$06                            ; 8AAF A9 06                7925 LDA #$06
loc_8AB1:
        sta  tmp_50                          ; 8AB1 8D 50 2A             7927 STA <tmp_50
        stz  tmp_52                          ; 8AB4 9C 52 2A             7929 CLR <tmp_52
        ldx  #<(enemy_ix-80)                 ; 8AB7 A2 60                792B LDU #enemy_ix
        stx  rRU                             ; 8AB9 86 05
        ldx  #>(enemy_ix-80)                 ; 8ABB A2 31
        stx  rRU+1                           ; 8ABD 86 06
        lda  hit_test_mode                   ; 8ABF AD 61 31             792E LDA hit_test_mode
        cmp  #$02                            ; 8AC2 C9 02                7931 CMPA #$02
        beq  loc_8ACC                        ; 8AC4 F0 06                7933 BEQ loc_7939
        ldy  #66                             ; 8AC6 A0 42                7935 LDA <<-$0E,X
        lda  (rRX),y                         ; 8AC8 B1 01
        beq  loc_8AD6                        ; 8ACA F0 0A                7937 BEQ loc_793F
loc_8ACC:
        ldx  #<(item_vel_y-80)               ; 8ACC A2 20                7939 LDY #item_vel_y
        stx  rRY                             ; 8ACE 86 03
        ldx  #>(item_vel_y-80)               ; 8AD0 A2 31
        stx  rRY+1                           ; 8AD2 86 04
        bra  item_scan_loop                  ; 8AD4 80 6B                793D BRA item_scan_loop
loc_8AD6:
        lda  item_mode                       ; 8AD6 AD 63 31             793F LDA item_mode
        cmp  #$01                            ; 8AD9 C9 01                7942 CMPA #$01
        beq  loc_8ACC                        ; 8ADB F0 EF                7944 BEQ loc_7939
        ldx  #<(spr3140_ix-80)               ; 8ADD A2 00                7946 LDY #spr3140_ix
        stx  rRY                             ; 8ADF 86 03
        ldx  #>(spr3140_ix-80)               ; 8AE1 A2 31
        stx  rRY+1                           ; 8AE3 86 04
foot_scan_loop:
        ldy  #68                             ; 8AE5 A0 44                794A LDA <<-$0C,U
        lda  (rRU),y                         ; 8AE7 B1 05
        ldy  #68                             ; 8AE9 A0 44                794C SUBA <<-$0C,Y
        sec                                  ; 8AEB 38
        sbc  (rRY),y                         ; 8AEC F1 03
        clc                                  ; 8AEE 18                   794E ADDA #$0E
        adc  #$0E                            ; 8AEF 69 0E
        cmp  #$1C                            ; 8AF1 C9 1C                7950 CMPA #$1C   ; |dx| < 14
        bcc  loc_8AF7                        ; 8AF3 90 02                7952 BCS loc_7956
        bra  loc_8B0A                        ; 8AF5 80 13                7954 BRA loc_7962
loc_8AF7:
        ldy  #70                             ; 8AF7 A0 46                7956 LDA <<-$0A,Y
        lda  (rRY),y                         ; 8AF9 B1 03
        sec                                  ; 8AFB 38                   7958 SUBA #$08
        sbc  #$08                            ; 8AFC E9 08
        ldy  #70                             ; 8AFE A0 46                795A SUBA <<-$0A,U
        sec                                  ; 8B00 38
        sbc  (rRU),y                         ; 8B01 F1 05
        clc                                  ; 8B03 18                   795C ADDA #$08
        adc  #$08                            ; 8B04 69 08
        cmp  #$10                            ; 8B06 C9 10                795E CMPA #$10
        bcc  loc_8B28                        ; 8B08 90 1E                7960 BCS loc_7972
loc_8B0A:
        tax                                  ; 8B0A AA                   7962 LEAU <$20,U
        clc                                  ; 8B0B 18
        lda  rRU                             ; 8B0C A5 05
        adc  #32                             ; 8B0E 69 20
        sta  rRU                             ; 8B10 85 05
        bcc  loc_8B16                        ; 8B12 90 02
        inc  rRU+1                           ; 8B14 E6 06
loc_8B16:
        txa                                  ; 8B16 8A
        dec  tmp_50                          ; 8B17 CE 50 2A             7965 DEC <tmp_50
        bne  foot_scan_loop                  ; 8B1A D0 C9                7967 BNE foot_scan_loop
        stz  tmp_51                          ; 8B1C 9C 51 2A             7969 CLR <tmp_51
        lda  boss_round                      ; 8B1F AD 98 2A             796B LDA <boss_round
        beq  loc_8B27                        ; 8B22 F0 03                796D LBNE boss_hit_test
        jmp  boss_hit_test                   ; 8B24 4C BA 91
loc_8B27:
        rts                                  ; 8B27 60                   7971 RTS
loc_8B28:
        ldy  #64                             ; 8B28 A0 40                7972 LDA <<-$10,U
        lda  (rRU),y                         ; 8B2A B1 05
        beq  loc_8B0A                        ; 8B2C F0 DC                7974 BEQ loc_7962
        ldy  #65                             ; 8B2E A0 41                7976 LDA <<-$0F,U
        lda  (rRU),y                         ; 8B30 B1 05
        cmp  #$07                            ; 8B32 C9 07                7978 CMPA #$07
        beq  loc_8B0A                        ; 8B34 F0 D4                797A BEQ loc_7962
        ldy  #88                             ; 8B36 A0 58                797C LDA <<8,U   ; already reacting
        lda  (rRU),y                         ; 8B38 B1 05
        bit  #$C0                            ; 8B3A 89 C0                797E BITA #$C0
        bne  loc_8B0A                        ; 8B3C D0 CC                7980 BNE loc_7962
        jmp  foot_hit                        ; 8B3E 4C CC 8B             7982 BRA foot_hit   ; hit
item_scan_loop:
        ldy  #68                             ; 8B41 A0 44                7984 LDA <<-$0C,U
        lda  (rRU),y                         ; 8B43 B1 05
        ldy  #68                             ; 8B45 A0 44                7986 SUBA <<-$0C,Y
        sec                                  ; 8B47 38
        sbc  (rRY),y                         ; 8B48 F1 03
        clc                                  ; 8B4A 18                   7988 ADDA #$0E
        adc  #$0E                            ; 8B4B 69 0E
        cmp  #$1C                            ; 8B4D C9 1C                798A CMPA #$1C   ; |dx| < 14, then |dy| < 14
        bcc  loc_8B53                        ; 8B4F 90 02                798C BCS loc_7990
        bra  loc_8B63                        ; 8B51 80 10                798E BRA loc_799A
loc_8B53:
        ldy  #70                             ; 8B53 A0 46                7990 LDA <<-$0A,U
        lda  (rRU),y                         ; 8B55 B1 05
        ldy  #70                             ; 8B57 A0 46                7992 SUBA <<-$0A,Y
        sec                                  ; 8B59 38
        sbc  (rRY),y                         ; 8B5A F1 03
        clc                                  ; 8B5C 18                   7994 ADDA #$0E
        adc  #$0E                            ; 8B5D 69 0E
        cmp  #$1C                            ; 8B5F C9 1C                7996 CMPA #$1C
        bcc  loc_8B81                        ; 8B61 90 1E                7998 BCS loc_79AA
loc_8B63:
        tax                                  ; 8B63 AA                   799A LEAU <$20,U
        clc                                  ; 8B64 18
        lda  rRU                             ; 8B65 A5 05
        adc  #32                             ; 8B67 69 20
        sta  rRU                             ; 8B69 85 05
        bcc  loc_8B6F                        ; 8B6B 90 02
        inc  rRU+1                           ; 8B6D E6 06
loc_8B6F:
        txa                                  ; 8B6F 8A
        dec  tmp_50                          ; 8B70 CE 50 2A             799D DEC <tmp_50
        bne  item_scan_loop                  ; 8B73 D0 CC                799F BNE item_scan_loop
        stz  tmp_51                          ; 8B75 9C 51 2A             79A1 CLR <tmp_51
        lda  boss_round                      ; 8B78 AD 98 2A             79A3 LDA <boss_round
        beq  loc_8B80                        ; 8B7B F0 03                79A5 LBNE boss_hit_test
        jmp  boss_hit_test                   ; 8B7D 4C BA 91
loc_8B80:
        rts                                  ; 8B80 60                   79A9 RTS
loc_8B81:
        ldy  #64                             ; 8B81 A0 40                79AA LDA <<-$10,U
        lda  (rRU),y                         ; 8B83 B1 05
        beq  loc_8B63                        ; 8B85 F0 DC                79AC BEQ loc_799A
        ldy  #65                             ; 8B87 A0 41                79AE LDA <<-$0F,U
        lda  (rRU),y                         ; 8B89 B1 05
        cmp  #$07                            ; 8B8B C9 07                79B0 CMPA #$07
        beq  loc_8B63                        ; 8B8D F0 D4                79B2 BEQ loc_799A
        ldy  #88                             ; 8B8F A0 58                79B4 LDA <<8,U
        lda  (rRU),y                         ; 8B91 B1 05
        bit  #$C0                            ; 8B93 89 C0                79B6 BITA #$C0
        bne  loc_8B63                        ; 8B95 D0 CC                79B8 BNE loc_799A
item_hit:
        ldy  #83                             ; 8B97 A0 53                79BA LDB <<3,X
        tax                                  ; 8B99 AA
        lda  (rRX),y                         ; 8B9A B1 01
        sta  rB                              ; 8B9C 85 00
        sax                                  ; 8B9E 22
        beq  hit_apply                       ; 8B9F F0 5D                79BC BEQ hit_apply
        inc  tmp_52                          ; 8BA1 EE 52 2A             79BE INC <tmp_52
        ldx  flyby_active                    ; 8BA4 AE 34 31             79C0 LDB flyby_active
        stx  rB                              ; 8BA7 86 00
        beq  loc_8BC9                        ; 8BA9 F0 1E                79C3 BEQ loc_79D7
        ; 79C5 LEAU ,U  (no code needed here)
        ldx  rRU+1                           ; 8BAB A6 06                79C7 CMPU #$32F0
        cpx  #>($32F0-80)                    ; 8BAD E0 32
        bne  loc_8BB5                        ; 8BAF D0 04
        ldx  rRU                             ; 8BB1 A6 05
        cpx  #<($32F0-80)                    ; 8BB3 E0 A0
loc_8BB5:
        bne  loc_8BBA                        ; 8BB5 D0 03                79CB LBEQ flyby_collect
        jmp  flyby_collect                   ; 8BB7 4C D2 86
loc_8BBA:
        ldx  rRU+1                           ; 8BBA A6 06                79CF CMPU #$3310
        cpx  #>($3310-80)                    ; 8BBC E0 32
        bne  loc_8BC4                        ; 8BBE D0 04
        ldx  rRU                             ; 8BC0 A6 05
        cpx  #<($3310-80)                    ; 8BC2 E0 C0
loc_8BC4:
        bne  loc_8BC9                        ; 8BC4 D0 03                79D3 LBEQ flyby_collect
        jmp  flyby_collect                   ; 8BC6 4C D2 86
loc_8BC9:
        jmp  hit_apply_item                  ; 8BC9 4C AA 8C             79D7 JMP hit_apply_item
foot_hit:
        ldx  flyby_active                    ; 8BCC AE 34 31             79DA LDB flyby_active
        stx  rB                              ; 8BCF 86 00
        beq  loc_8BF1                        ; 8BD1 F0 1E                79DD BEQ loc_79F1
        ; 79DF LEAU ,U  (no code needed here)
        ldx  rRU+1                           ; 8BD3 A6 06                79E1 CMPU #$32F0
        cpx  #>($32F0-80)                    ; 8BD5 E0 32
        bne  loc_8BDD                        ; 8BD7 D0 04
        ldx  rRU                             ; 8BD9 A6 05
        cpx  #<($32F0-80)                    ; 8BDB E0 A0
loc_8BDD:
        bne  loc_8BE2                        ; 8BDD D0 03                79E5 LBEQ flyby_collect
        jmp  flyby_collect                   ; 8BDF 4C D2 86
loc_8BE2:
        ldx  rRU+1                           ; 8BE2 A6 06                79E9 CMPU #$3310
        cpx  #>($3310-80)                    ; 8BE4 E0 32
        bne  loc_8BEC                        ; 8BE6 D0 04
        ldx  rRU                             ; 8BE8 A6 05
        cpx  #<($3310-80)                    ; 8BEA E0 C0
loc_8BEC:
        bne  loc_8BF1                        ; 8BEC D0 03                79ED LBEQ flyby_collect
        jmp  flyby_collect                   ; 8BEE 4C D2 86
loc_8BF1:
        ldy  #83                             ; 8BF1 A0 53                79F1 LDB <<3,X
        tax                                  ; 8BF3 AA
        lda  (rRX),y                         ; 8BF4 B1 01
        sta  rB                              ; 8BF6 85 00
        sax                                  ; 8BF8 22
        beq  hit_apply                       ; 8BF9 F0 03                79F3 BEQ hit_apply
        inc  tmp_52                          ; 8BFB EE 52 2A             79F5 INC <tmp_52
hit_apply:
        ldy  #66                             ; 8BFE A0 42                79F7 LDB <<-$0E,X   ; holding an item: item-hit flags
        tax                                  ; 8C00 AA
        lda  (rRX),y                         ; 8C01 B1 01
        sta  rB                              ; 8C03 85 00
        sax                                  ; 8C05 22
        beq  loc_8C0B                        ; 8C06 F0 03                79F9 BNE hit_apply_item
        jmp  hit_apply_item                  ; 8C08 4C AA 8C
loc_8C0B:
        ldy  #79                             ; 8C0B A0 4F                79FB LDB <<-1,X   ; item object already in play
        tax                                  ; 8C0D AA
        lda  (rRX),y                         ; 8C0E B1 01
        sta  rB                              ; 8C10 85 00
        sax                                  ; 8C12 22
        bne  loc_8C52                        ; 8C13 D0 3D                79FD BNE loc_7A20
        ldx  boss_round                      ; 8C15 AE 98 2A             79FF LDB <boss_round
        stx  rB                              ; 8C18 86 00
        bne  loc_8C29                        ; 8C1A D0 0D                7A01 BNE loc_7A09
        ldx  tmp_50                          ; 8C1C AE 50 2A             7A03 LDB <tmp_50
        stx  rB                              ; 8C1F 86 00
        ldx  rB                              ; 8C21 A6 00                7A05 CMPB #$06
        cpx  #$06                            ; 8C23 E0 06
        bcc  loc_8C52                        ; 8C25 90 2B                7A07 BLS loc_7A20
        beq  loc_8C52                        ; 8C27 F0 29
        ; 7A09 LEAU ,U  (no code needed here)
loc_8C29:
        ldx  rRU+1                           ; 8C29 A6 06                7A0B CMPU #$31B0   ; the first enemy's two records
        cpx  #>($31B0-80)                    ; 8C2B E0 31
        bne  loc_8C33                        ; 8C2D D0 04
        ldx  rRU                             ; 8C2F A6 05
        cpx  #<($31B0-80)                    ; 8C31 E0 60
loc_8C33:
        beq  loc_8C41                        ; 8C33 F0 0C                7A0F BEQ loc_7A17
        ldx  rRU+1                           ; 8C35 A6 06                7A11 CMPU #$31D0
        cpx  #>($31D0-80)                    ; 8C37 E0 31
        bne  loc_8C3F                        ; 8C39 D0 04
        ldx  rRU                             ; 8C3B A6 05
        cpx  #<($31D0-80)                    ; 8C3D E0 80
loc_8C3F:
        bne  loc_8C52                        ; 8C3F D0 11                7A15 BNE loc_7A20
loc_8C41:
        ldx  #$01                            ; 8C41 A2 01                7A17 LDB #$01
        stx  rB                              ; 8C43 86 00
        ldy  #79                             ; 8C45 A0 4F                7A19 STB <<-1,X   ; release the item
        tax                                  ; 8C47 AA
        lda  rB                              ; 8C48 A5 00
        sta  (rRX),y                         ; 8C4A 91 01
        sax                                  ; 8C4C 22
        inc  special_hit_count               ; 8C4D EE 33 31             7A1B INC special_hit_count
        bra  loc_8C66                        ; 8C50 80 14                7A1E BRA loc_7A2C
loc_8C52:
        ldy  #66                             ; 8C52 A0 42                7A20 LDB <<-$0E,X
        tax                                  ; 8C54 AA
        lda  (rRX),y                         ; 8C55 B1 01
        sta  rB                              ; 8C57 85 00
        sax                                  ; 8C59 22
        bne  loc_8C66                        ; 8C5A D0 0A                7A22 BNE loc_7A2C
        ldx  item_throw_timer                ; 8C5C AE 59 31             7A24 LDB item_throw_timer
        stx  rB                              ; 8C5F 86 00
        bne  loc_8C66                        ; 8C61 D0 03                7A27 BNE loc_7A2C
        stz  special_hit_count               ; 8C63 9C 33 31             7A29 CLR special_hit_count
loc_8C66:
        ldy  #77                             ; 8C66 A0 4D                7A2C LDB <<-3,X
        tax                                  ; 8C68 AA
        lda  (rRX),y                         ; 8C69 B1 01
        sta  rB                              ; 8C6B 85 00
        sax                                  ; 8C6D 22
        bne  loc_8C74                        ; 8C6E D0 04                7A2E BNE loc_7A34
        ora  #$90                            ; 8C70 09 90                7A30 ORA #$90   ; kick, facing right
        bra  loc_8C76                        ; 8C72 80 02                7A32 BRA loc_7A36
loc_8C74:
        ora  #$B0                            ; 8C74 09 B0                7A34 ORA #$B0   ; kick, facing left
loc_8C76:
        ldy  #88                             ; 8C76 A0 58                7A36 STA <<8,U
        sta  (rRU),y                         ; 8C78 91 05
        ldy  #83                             ; 8C7A A0 53                7A38 LDB <<3,X
        lda  (rRX),y                         ; 8C7C B1 01
        sta  rB                              ; 8C7E 85 00
        beq  loc_8C85                        ; 8C80 F0 03                7A3A BEQ loc_7A3E
        inc  tmp_52                          ; 8C82 EE 52 2A             7A3C INC <tmp_52
loc_8C85:
        lda  combo_timer                     ; 8C85 AD 30 31             7A3E LDA combo_timer   ; combo window
        bne  loc_8C94                        ; 8C88 D0 0A                7A41 BNE loc_7A4D
        lda  #$10                            ; 8C8A A9 10                7A43 LDA #$10
        sta  combo_timer                     ; 8C8C 8D 30 31             7A45 STA combo_timer
        stz  combo_hit                       ; 8C8F 9C 31 31             7A48 CLR combo_hit
        bra  loc_8C99                        ; 8C92 80 05                7A4B BRA loc_7A52
loc_8C94:
        lda  #$01                            ; 8C94 A9 01                7A4D LDA #$01
        sta  combo_hit                       ; 8C96 8D 31 31             7A4F STA combo_hit
loc_8C99:
        ldx  rRU                             ; 8C99 A6 05                7A52 PSHS U
        phx                                  ; 8C9B DA
        ldx  rRU+1                           ; 8C9C A6 06
        phx                                  ; 8C9E DA
        jsr  snd_sfx_0d                      ; 8C9F 20 2F F9             7A54 JSR snd_sfx_0d
        plx                                  ; 8CA2 FA                   7A57 PULS U
        stx  rRU+1                           ; 8CA3 86 06
        plx                                  ; 8CA5 FA
        stx  rRU                             ; 8CA6 86 05
        bra  hit_score_popup                 ; 8CA8 80 3D                7A59 BRA hit_score_popup
hit_apply_item:
        ldy  #77                             ; 8CAA A0 4D                7A5B LDB <<-3,X
        tax                                  ; 8CAC AA
        lda  (rRX),y                         ; 8CAD B1 01
        sta  rB                              ; 8CAF 85 00
        sax                                  ; 8CB1 22
        bne  loc_8CC7                        ; 8CB2 D0 13                7A5D BNE loc_7A6D
        ldx  hit_dir_unused                  ; 8CB4 AE 88 2A             7A5F LDB <hit_dir_unused
        stx  rB                              ; 8CB7 86 00
        bmi  loc_8CBF                        ; 8CB9 30 04                7A61 BMI loc_7A67
        ora  #$50                            ; 8CBB 09 50                7A63 ORA #$50
        bra  loc_8CC1                        ; 8CBD 80 02                7A65 BRA loc_7A69
loc_8CBF:
        ora  #$40                            ; 8CBF 09 40                7A67 ORA #$40
loc_8CC1:
        ldy  #88                             ; 8CC1 A0 58                7A69 STA <<8,U
        sta  (rRU),y                         ; 8CC3 91 05
        bra  hit_score_popup                 ; 8CC5 80 20                7A6B BRA hit_score_popup
loc_8CC7:
        ldx  hit_dir_unused                  ; 8CC7 AE 88 2A             7A6D LDB <hit_dir_unused
        stx  rB                              ; 8CCA 86 00
        bmi  loc_8CD2                        ; 8CCC 30 04                7A6F BMI loc_7A75
        ora  #$70                            ; 8CCE 09 70                7A71 ORA #$70
        bra  loc_8CD4                        ; 8CD0 80 02                7A73 BRA loc_7A77
loc_8CD2:
        ora  #$60                            ; 8CD2 09 60                7A75 ORA #$60
loc_8CD4:
        ldy  #88                             ; 8CD4 A0 58                7A77 STA <<8,U
        sta  (rRU),y                         ; 8CD6 91 05
        ldx  rRU                             ; 8CD8 A6 05                7A79 PSHS U
        phx                                  ; 8CDA DA
        ldx  rRU+1                           ; 8CDB A6 06
        phx                                  ; 8CDD DA
        jsr  snd_sfx_07_b                    ; 8CDE 20 19 F9             7A7B JSR snd_sfx_07_b
        plx                                  ; 8CE1 FA                   7A7E PULS U
        stx  rRU+1                           ; 8CE2 86 06
        plx                                  ; 8CE4 FA
        stx  rRU                             ; 8CE5 86 05

; ---- hit_score_popup: remember the hit position and choose the score index:
; 1 normal, 4 airborne hit, 6 second hit inside the combo window.
hit_score_popup:
        ldy  #68                             ; 8CE7 A0 44                7A80 LDA <<-$0C,U
        lda  (rRU),y                         ; 8CE9 B1 05
        ldy  #70                             ; 8CEB A0 46                7A82 LDB <<-$0A,U
        tax                                  ; 8CED AA
        lda  (rRU),y                         ; 8CEE B1 05
        sta  rB                              ; 8CF0 85 00
        sax                                  ; 8CF2 22
        sta  last_hit_xy                     ; 8CF3 8D 72 31             7A84 STD last_hit_xy
        ldx  rB                              ; 8CF6 A6 00
        stx  last_hit_xy+1                   ; 8CF8 8E 73 31
        tax                                  ; 8CFB AA                   7A87 ADDB #$10
        lda  rB                              ; 8CFC A5 00
        clc                                  ; 8CFE 18
        adc  #$10                            ; 8CFF 69 10
        sta  rB                              ; 8D01 85 00
        sax                                  ; 8D03 22
        tax                                  ; 8D04 AA                   7A89 TFR D,U
        sec                                  ; 8D05 38
        lda  rB                              ; 8D06 A5 00
        sbc  #80                             ; 8D08 E9 50
        sta  rRU                             ; 8D0A 85 05
        txa                                  ; 8D0C 8A
        sbc  #0                              ; 8D0D E9 00
        sta  rRU+1                           ; 8D0F 85 06
        lda  #$01                            ; 8D11 A9 01                7A8B LDA #$01
        ldx  tmp_52                          ; 8D13 AE 52 2A             7A8D LDB <tmp_52
        stx  rB                              ; 8D16 86 00
        beq  loc_8D1C                        ; 8D18 F0 02                7A8F BEQ loc_7A93
        lda  #$04                            ; 8D1A A9 04                7A91 LDA #$04
loc_8D1C:
        ldx  item_mode                       ; 8D1C AE 63 31             7A93 LDB item_mode
        stx  rB                              ; 8D1F 86 00
        ldx  rB                              ; 8D21 A6 00                7A96 CMPB #$01
        cpx  #$01                            ; 8D23 E0 01
        beq  award_points_at                 ; 8D25 F0 09                7A98 BEQ award_points_at
        ldx  combo_hit                       ; 8D27 AE 31 31             7A9A LDB combo_hit
        stx  rB                              ; 8D2A 86 00
        beq  award_points_at                 ; 8D2C F0 02                7A9D BEQ award_points_at
        lda  #$06                            ; 8D2E A9 06                7A9F LDA #$06

; ---- award_points_at: A = score index, U = X:Y. Shows the point value and impact sprites,
; then posts score task (4) with index A+1. Also used by the boss code ($9FF7).
; Original bug, seen at runtime: while a popup is shown (or during the time warning) the new index is dropped and
; the previous award is posted again. The 3000 points for beating the boss were replaced in 6 of 6 cases.
award_points_at:
        ldx  hurry_active                    ; 8D30 AE 68 30             7AA1 LDB hurry_active
        stx  rB                              ; 8D33 86 00
        beq  loc_8D3A                        ; 8D35 F0 03                7AA4 BNE loc_7B02
        jmp  loc_8E00                        ; 8D37 4C 00 8E
loc_8D3A:
        pha                                  ; 8D3A 48                   7AA6 PSHS A
        ldx  #<(popup_score_sprite-80)       ; 8D3B A2 70                7AA8 LDY #popup_score_sprite
        stx  rRY                             ; 8D3D 86 03
        ldx  #>(popup_score_sprite-80)       ; 8D3F A2 33
        stx  rRY+1                           ; 8D41 86 04
        ldx  #$02                            ; 8D43 A2 02                7AAC LDB #$02
        stx  rB                              ; 8D45 86 00
        lda  combo_hit                       ; 8D47 AD 31 31             7AAE LDA combo_hit
        bne  loc_8D58                        ; 8D4A D0 0C                7AB1 BNE loc_7ABB
        ldy  #80                             ; 8D4C A0 50                7AB3 LDA ,Y
        lda  (rRY),y                         ; 8D4E B1 03
        beq  loc_8D58                        ; 8D50 F0 06                7AB5 BEQ loc_7ABB
        plx                                  ; 8D52 FA                   7AB7 PULS B
        stx  rB                              ; 8D53 86 00
        jmp  loc_8E00                        ; 8D55 4C 00 8E             7AB9 BRA loc_7B02
loc_8D58:
        ldy  #80                             ; 8D58 A0 50                7ABB INC ,Y
        lda  (rRY),y                         ; 8D5A B1 03
        inc  a                               ; 8D5C 1A
        sta  (rRY),y                         ; 8D5D 91 03
        clc                                  ; 8D5F 18                   7ABD TFR U,D
        lda  rRU                             ; 8D60 A5 05
        adc  #80                             ; 8D62 69 50
        sta  rB                              ; 8D64 85 00
        lda  rRU+1                           ; 8D66 A5 06
        adc  #0                              ; 8D68 69 00
        ldy  #84                             ; 8D6A A0 54                7ABF STA <<4,Y
        sta  (rRY),y                         ; 8D6C 91 03
        ldy  #86                             ; 8D6E A0 56                7AC1 STB <<6,Y
        tax                                  ; 8D70 AA
        lda  rB                              ; 8D71 A5 00
        sta  (rRY),y                         ; 8D73 91 03
        sax                                  ; 8D75 22
        sta  popup_xy                        ; 8D76 8D 5C 2A             7AC3 STD <popup_xy
        ldx  rB                              ; 8D79 A6 00
        stx  popup_xy+1                      ; 8D7B 8E 5D 2A
        plx                                  ; 8D7E FA                   7AC5 PULS B
        stx  rB                              ; 8D7F 86 00
        lda  rB                              ; 8D81 A5 00                7AC7 TFR B,A
        ldx  #<(popup_code_tbl-80)           ; 8D83 A2 42                7AC9 LDU #popup_code_tbl   ; sprite code of the point value
        stx  rRU                             ; 8D85 86 05
        ldx  #>(popup_code_tbl-80)           ; 8D87 A2 CF
        stx  rRU+1                           ; 8D89 86 06
        tax                                  ; 8D8B AA                   7ACC LDA A,U
        clc                                  ; 8D8C 18
        adc  #80                             ; 8D8D 69 50
        tay                                  ; 8D8F A8
        txa                                  ; 8D90 8A
        lda  (rRU),y                         ; 8D91 B1 05
        ldy  #88                             ; 8D93 A0 58                7ACE STA <<8,Y
        sta  (rRY),y                         ; 8D95 91 03
        lda  #$80                            ; 8D97 A9 80                7AD0 LDA #$80
        ldy  #89                             ; 8D99 A0 59                7AD2 STA <<9,Y
        sta  (rRY),y                         ; 8D9B 91 03
        lda  #$20                            ; 8D9D A9 20                7AD4 LDA #$20
        ldy  #98                             ; 8D9F A0 62                7AD6 STA <$12,Y
        sta  (rRY),y                         ; 8DA1 91 03
        ldx  rB                              ; 8DA3 A6 00                7AD9 STB <popup_points_index
        stx  popup_points_index              ; 8DA5 8E 5E 2A
        lda  hurry_active                    ; 8DA8 AD 68 30             7ADB LDA hurry_active
        bne  loc_8E00                        ; 8DAB D0 53                7ADE BNE loc_7B02
        ldx  #<(popup_fx_sprite-80)          ; 8DAD A2 90                7AE0 LDY #popup_fx_sprite   ; second sprite: impact flash beside the hit
        stx  rRY                             ; 8DAF 86 03
        ldx  #>(popup_fx_sprite-80)          ; 8DB1 A2 33
        stx  rRY+1                           ; 8DB3 86 04
        ldy  #80                             ; 8DB5 A0 50                7AE4 INC ,Y
        lda  (rRY),y                         ; 8DB7 B1 03
        inc  a                               ; 8DB9 1A
        sta  (rRY),y                         ; 8DBA 91 03
        lda  #$20                            ; 8DBC A9 20                7AE6 LDA #$20
        ldy  #98                             ; 8DBE A0 62                7AE8 STA <$12,Y
        sta  (rRY),y                         ; 8DC0 91 03
        ldx  popup_xy+1                      ; 8DC2 AE 5D 2A             7AEB LDD <popup_xy
        stx  rB                              ; 8DC5 86 00
        lda  popup_xy                        ; 8DC7 AD 5C 2A
        tax                                  ; 8DCA AA                   7AED SUBB #$08
        lda  rB                              ; 8DCB A5 00
        sec                                  ; 8DCD 38
        sbc  #$08                            ; 8DCE E9 08
        sta  rB                              ; 8DD0 85 00
        sax                                  ; 8DD2 22
        ldy  #86                             ; 8DD3 A0 56                7AEF STB <<6,Y
        tax                                  ; 8DD5 AA
        lda  rB                              ; 8DD6 A5 00
        sta  (rRY),y                         ; 8DD8 91 03
        sax                                  ; 8DDA 22
        ldy  #77                             ; 8DDB A0 4D                7AF1 LDB <<-3,X
        tax                                  ; 8DDD AA
        lda  (rRX),y                         ; 8DDE B1 01
        sta  rB                              ; 8DE0 85 00
        sax                                  ; 8DE2 22
        bne  loc_8DEA                        ; 8DE3 D0 05                7AF3 BNE loc_7AF9
        clc                                  ; 8DE5 18                   7AF5 ADDA #$05
        adc  #$05                            ; 8DE6 69 05
        bra  loc_8DED                        ; 8DE8 80 03                7AF7 BRA loc_7AFB
loc_8DEA:
        sec                                  ; 8DEA 38                   7AF9 SUBA #$05
        sbc  #$05                            ; 8DEB E9 05
loc_8DED:
        ldy  #84                             ; 8DED A0 54                7AFB STA <<4,Y
        sta  (rRY),y                         ; 8DEF 91 03
        ldx  #<($2880)                       ; 8DF1 A2 80                7AFD LDD #$2880
        stx  rB                              ; 8DF3 86 00
        lda  #>($2880)                       ; 8DF5 A9 28
        ldy  #88                             ; 8DF7 A0 58                7B00 STD <<8,Y
        sta  (rRY),y                         ; 8DF9 91 03
        iny                                  ; 8DFB C8
        lda  rB                              ; 8DFC A5 00
        sta  (rRY),y                         ; 8DFE 91 03
loc_8E00:
        ldx  popup_points_index              ; 8E00 AE 5E 2A             7B02 LDB <popup_points_index
        stx  rB                              ; 8E03 86 00
        inc  rB                              ; 8E05 E6 00                7B04 INCB
        lda  #$04                            ; 8E07 A9 04                7B05 LDA #$04
        jsr  post_task                       ; 8E09 20 37 FA             7B07 JSR post_task
        stz  combo_hit                       ; 8E0C 9C 31 31             7B0A CLR combo_hit
        rts                                  ; 8E0F 60                   7B0D RTS

; ---- damage_popup: sprite above the player chosen by pl_damage (damage_popup_code_tbl), $30 frames.
damage_popup:
        ldy  #65                             ; 8E10 A0 41                7B0E LDA <<-$0F,X
        lda  (rRX),y                         ; 8E12 B1 01
        cmp  #$04                            ; 8E14 C9 04                7B10 CMPA #$04
        beq  loc_8E54                        ; 8E16 F0 3C                7B12 BEQ loc_7B37
        ldx  hurry_active                    ; 8E18 AE 68 30             7B14 LDB hurry_active
        stx  rB                              ; 8E1B 86 00
        bne  loc_8E54                        ; 8E1D D0 35                7B17 BNE loc_7B37
        ldx  #<(damage_popup_code_tbl-80)    ; 8E1F A2 4D                7B19 LDU #damage_popup_code_tbl
        stx  rRU                             ; 8E21 86 05
        ldx  #>(damage_popup_code_tbl-80)    ; 8E23 A2 CF
        stx  rRU+1                           ; 8E25 86 06
        tax                                  ; 8E27 AA                   7B1C LDA A,U
        clc                                  ; 8E28 18
        adc  #80                             ; 8E29 69 50
        tay                                  ; 8E2B A8
        txa                                  ; 8E2C 8A
        lda  (rRU),y                         ; 8E2D B1 05
        ldx  #$80                            ; 8E2F A2 80                7B1E LDB #$80
        stx  rB                              ; 8E31 86 00
        sta  spr33E0_code                    ; 8E33 8D E8 33             7B20 STD spr33E0_code
        ldx  rB                              ; 8E36 A6 00
        stx  spr33E0_code+1                  ; 8E38 8E E9 33
        lda  #$30                            ; 8E3B A9 30                7B23 LDA #$30
        sta  popup_fx_sprite                 ; 8E3D 8D E0 33             7B25 STA popup_fx_sprite
        sta  popup_fx_timer                  ; 8E40 8D F2 33             7B28 STA popup_fx_timer
        ldy  #68                             ; 8E43 A0 44                7B2B LDA <<-$0C,X
        lda  (rRX),y                         ; 8E45 B1 01
        sta  spr33E0_x                       ; 8E47 8D E4 33             7B2D STA spr33E0_x
        ldy  #70                             ; 8E4A A0 46                7B30 LDA <<-$0A,X
        lda  (rRX),y                         ; 8E4C B1 01
        clc                                  ; 8E4E 18                   7B32 ADDA #$20
        adc  #$20                            ; 8E4F 69 20
        sta  spr33E0_y                       ; 8E51 8D E6 33             7B34 STA spr33E0_y
loc_8E54:
        rts                                  ; 8E54 60                   7B37 RTS

; ---- round_clear_sequence: (jumped to from $6A86 / $A64D) pose the player, turn each
; remaining energy unit into a bonus (one per 16 frames, score index 7), then show the
; victory sprites; clear_timer counts down from $D0.
round_clear_sequence:
        jsr  update_enemies                  ; 8E55 20 D1 5E             7B38 JSR update_enemies
        jsr  scroll_camera                   ; 8E58 20 DE 77             7B3B JSR scroll_camera
        jsr  redraw_edge_column              ; 8E5B 20 1F E8             7B3E JSR redraw_edge_column
        ldx  #<(pl_dead-80)                  ; 8E5E A2 C0                7B41 LDX #pl_dead
        stx  rRX                             ; 8E60 86 01
        ldx  #>(pl_dead-80)                  ; 8E62 A2 30
        stx  rRX+1                           ; 8E64 86 02
        lda  clear_timer                     ; 8E66 AD 31 30             7B44 LDA clear_timer
        bne  clear_bonus_tick                ; 8E69 D0 3D                7B47 BNE clear_bonus_tick   ; first frame: set up
        lda  #$D0                            ; 8E6B A9 D0                7B49 LDA #$D0
        sta  clear_timer                     ; 8E6D 8D 31 30             7B4B STA clear_timer
        sta  contact_lock                    ; 8E70 8D 32 30             7B4E STA contact_lock
        ldy  #65                             ; 8E73 A0 41                7B51 LDA <<-$0F,X
        lda  (rRX),y                         ; 8E75 B1 01
        sta  clear_damage_saved              ; 8E77 8D 5C 31             7B53 STA clear_damage_saved
        ldx  #<($0F07)                       ; 8E7A A2 07                7B56 LDD #$0F07
        stx  rB                              ; 8E7C 86 00
        lda  #>($0F07)                       ; 8E7E A9 0F
        sta  pl_body_code                    ; 8E80 8D 08 31             7B59 STA pl_body_code
        ldx  rB                              ; 8E83 A6 00                7B5C STB pl_upper_code
        stx  pl_upper_code                   ; 8E85 8E 28 31
        lda  #$80                            ; 8E88 A9 80                7B5F LDA #$80
        sta  pl_body_attr                    ; 8E8A 8D 09 31             7B61 STA pl_body_attr
        sta  pl_upper_attr                   ; 8E8D 8D 29 31             7B64 STA pl_upper_attr
        lda  pl_x                            ; 8E90 AD 04 31             7B67 LDA pl_x
        sta  pl_upper_x                      ; 8E93 8D 24 31             7B6A STA pl_upper_x
        lda  pl_y                            ; 8E96 AD 06 31             7B6D LDA pl_y
        clc                                  ; 8E99 18                   7B70 ADDA #$10
        adc  #$10                            ; 8E9A 69 10
        sta  pl_upper_y                      ; 8E9C 8D 26 31             7B72 STA pl_upper_y
        stz  pl_limb_on                      ; 8E9F 9C 40 31             7B75 CLR pl_limb_on
        stz  item_on                         ; 8EA2 9C 60 31             7B78 CLR item_on
        stz  shot2_on                        ; 8EA5 9C 80 31             7B7B CLR shot2_on
clear_bonus_tick:
        ldx  #<(vram_3E23-80)                ; 8EA8 A2 D3                7B7E LDY #vram_3E23
        stx  rRY                             ; 8EAA 86 03
        ldx  #>(vram_3E23-80)                ; 8EAC A2 3D
        stx  rRY+1                           ; 8EAE 86 04
        ldx  #$01                            ; 8EB0 A2 01                7B82 LDB #$01
        stx  rB                              ; 8EB2 86 00
        ldy  #65                             ; 8EB4 A0 41                7B84 LDA <<-$0F,X
        lda  (rRX),y                         ; 8EB6 B1 01
        beq  loc_8EEB                        ; 8EB8 F0 31                7B86 BEQ loc_7BA6
        cmp  #$04                            ; 8EBA C9 04                7B88 CMPA #$04
        beq  loc_8ED9                        ; 8EBC F0 1B                7B8A BEQ loc_7B96
loc_8EBE:
        tax                                  ; 8EBE AA                   7B8C LEAY <-$20,Y
        sec                                  ; 8EBF 38
        lda  rRY                             ; 8EC0 A5 03
        sbc  #32                             ; 8EC2 E9 20
        sta  rRY                             ; 8EC4 85 03
        bcs  loc_8ECA                        ; 8EC6 B0 02
        dec  rRY+1                           ; 8EC8 C6 04
loc_8ECA:
        txa                                  ; 8ECA 8A
        ldy  #80                             ; 8ECB A0 50                7B8F STB >-$400,Y   ; recolour the used cells of the energy bar
        tax                                  ; 8ECD AA
        lda  rB                              ; 8ECE A5 00
        phx                                  ; 8ED0 DA
        jsr  vput4Y                          ; 8ED1 20 3A E5
        plx                                  ; 8ED4 FA
        sax                                  ; 8ED5 22
        dec  a                               ; 8ED6 3A                   7B93 DECA
        bne  loc_8EBE                        ; 8ED7 D0 E5                7B94 BNE loc_7B8C
loc_8ED9:
        ldy  #65                             ; 8ED9 A0 41                7B96 LDA <<-$0F,X
        lda  (rRX),y                         ; 8EDB B1 01
        cmp  #$04                            ; 8EDD C9 04                7B98 CMPA #$04
        beq  clear_victory                   ; 8EDF F0 4C                7B9A LBEQ clear_victory
        lda  frame_count_lo                  ; 8EE1 AD 20 2A             7B9E LDA <frame_count_lo
        and  #$0F                            ; 8EE4 29 0F                7BA0 ANDA #$0F
        beq  loc_8EEB                        ; 8EE6 F0 03                7BA2 LBNE loc_7C93
        jmp  loc_9036                        ; 8EE8 4C 36 90
loc_8EEB:
        ldx  #<(vram_3E23-80)                ; 8EEB A2 D3                7BA6 LDY #vram_3E23
        stx  rRY                             ; 8EED 86 03
        ldx  #>(vram_3E23-80)                ; 8EEF A2 3D
        stx  rRY+1                           ; 8EF1 86 04
        ldy  #65                             ; 8EF3 A0 41                7BAA INC <<-$0F,X   ; consume one energy unit
        lda  (rRX),y                         ; 8EF5 B1 01
        inc  a                               ; 8EF7 1A
        sta  (rRX),y                         ; 8EF8 91 01
        ldy  #65                             ; 8EFA A0 41                7BAC LDA <<-$0F,X
        lda  (rRX),y                         ; 8EFC B1 01
        cmp  #$04                            ; 8EFE C9 04                7BAE CMPA #$04
        beq  clear_victory                   ; 8F00 F0 2B                7BB0 BEQ clear_victory
        ldx  #$01                            ; 8F02 A2 01                7BB2 LDB #$01
        stx  rB                              ; 8F04 86 00
loc_8F06:
        tax                                  ; 8F06 AA                   7BB4 LEAY <-$20,Y
        sec                                  ; 8F07 38
        lda  rRY                             ; 8F08 A5 03
        sbc  #32                             ; 8F0A E9 20
        sta  rRY                             ; 8F0C 85 03
        bcs  loc_8F12                        ; 8F0E B0 02
        dec  rRY+1                           ; 8F10 C6 04
loc_8F12:
        txa                                  ; 8F12 8A
        dec  a                               ; 8F13 3A                   7BB7 DECA
        bne  loc_8F06                        ; 8F14 D0 F0                7BB8 BNE loc_7BB4
        ldy  #80                             ; 8F16 A0 50                7BBA STB >-$400,Y
        tax                                  ; 8F18 AA
        lda  rB                              ; 8F19 A5 00
        phx                                  ; 8F1B DA
        jsr  vput4Y                          ; 8F1C 20 3A E5
        plx                                  ; 8F1F FA
        sax                                  ; 8F20 22
        jsr  snd_stop_sfx_02                 ; 8F21 20 D7 F8             7BBE JSR snd_stop_sfx_02
        ldx  #<($0407)                       ; 8F24 A2 07                7BC1 LDD #$0407   ; score task (4) index 7
        stx  rB                              ; 8F26 86 00
        lda  #>($0407)                       ; 8F28 A9 04
        jmp  post_task                       ; 8F2A 4C 37 FA             7BC4 JMP post_task
clear_victory:
        dec  clear_timer                     ; 8F2D CE 31 30             7BC7 DEC clear_timer
        lda  clear_timer                     ; 8F30 AD 31 30             7BCA LDA clear_timer
        cmp  #$C0                            ; 8F33 C9 C0                7BCD CMPA #$C0
        beq  loc_8F3C                        ; 8F35 F0 05                7BCF LBHI loc_7C93
        bcc  loc_8F3C                        ; 8F37 90 03
        jmp  loc_9036                        ; 8F39 4C 36 90
loc_8F3C:
        lda  clear_damage_saved              ; 8F3C AD 5C 31             7BD3 LDA clear_damage_saved
        cmp  #$03                            ; 8F3F C9 03                7BD6 CMPA #$03   ; no bonus sprites when only one unit was left
        beq  clear_victory_pose              ; 8F41 F0 4F                7BD8 BEQ clear_victory_pose
        ldx  #<($70D0)                       ; 8F43 A2 D0                7BDA LDD #$70D0
        stx  rB                              ; 8F45 86 00
        lda  #>($70D0)                       ; 8F47 A9 70
        sta  spr3360_x                       ; 8F49 8D 64 33             7BDD STA spr3360_x
        ldx  rB                              ; 8F4C A6 00                7BE0 STB spr3360_y
        stx  spr3360_y                       ; 8F4E 8E 66 33
        ldx  rB                              ; 8F51 A6 00                7BE3 STB spr3380_y
        stx  spr3380_y                       ; 8F53 8E 86 33
        clc                                  ; 8F56 18                   7BE6 ADDA #$10
        adc  #$10                            ; 8F57 69 10
        sta  spr3380_x                       ; 8F59 8D 84 33             7BE8 STA spr3380_x
        sta  spr3360_on                      ; 8F5C 8D 60 33             7BEB STA spr3360_on
        sta  spr3380_on                      ; 8F5F 8D 80 33             7BEE STA spr3380_on
        sta  upper_hit_3136                  ; 8F62 8D 36 31             7BF1 STA upper_hit_3136
        lda  clear_damage_saved              ; 8F65 AD 5C 31             7BF4 LDA clear_damage_saved
        ldx  #<(clear_popup_code_tbl-80)     ; 8F68 A2 53                7BF7 LDU #clear_popup_code_tbl
        stx  rRU                             ; 8F6A 86 05
        ldx  #>(clear_popup_code_tbl-80)     ; 8F6C A2 CF
        stx  rRU+1                           ; 8F6E 86 06
        tax                                  ; 8F70 AA                   7BFA LDA A,U
        clc                                  ; 8F71 18
        adc  #80                             ; 8F72 69 50
        tay                                  ; 8F74 A8
        txa                                  ; 8F75 8A
        lda  (rRU),y                         ; 8F76 B1 05
        ldx  #$80                            ; 8F78 A2 80                7BFC LDB #$80
        stx  rB                              ; 8F7A 86 00
        sta  spr3360_code                    ; 8F7C 8D 68 33             7BFE STD spr3360_code
        ldx  rB                              ; 8F7F A6 00
        stx  spr3360_code+1                  ; 8F81 8E 69 33
        ldx  #<($5080)                       ; 8F84 A2 80                7C01 LDD #$5080
        stx  rB                              ; 8F86 86 00
        lda  #>($5080)                       ; 8F88 A9 50
        sta  spr3380_code                    ; 8F8A 8D 88 33             7C04 STD spr3380_code
        ldx  rB                              ; 8F8D A6 00
        stx  spr3380_code+1                  ; 8F8F 8E 89 33
clear_victory_pose:
        stz  shot2_on                        ; 8F92 9C 80 31             7C07 CLR shot2_on
        ldx  #<($1D15)                       ; 8F95 A2 15                7C0A LDD #$1D15
        stx  rB                              ; 8F97 86 00
        lda  #>($1D15)                       ; 8F99 A9 1D
        sta  pl_body_code                    ; 8F9B 8D 08 31             7C0D STA pl_body_code
        ldx  rB                              ; 8F9E A6 00                7C10 STB pl_upper_code
        stx  pl_upper_code                   ; 8FA0 8E 28 31
        lda  pl_limb_code                    ; 8FA3 AD 48 31             7C13 LDA pl_limb_code
        cmp  #$1E                            ; 8FA6 C9 1E                7C16 CMPA #$1E
        bne  loc_8FAD                        ; 8FA8 D0 03                7C18 BEQ loc_7C93   ; pose already set
        jmp  loc_9036                        ; 8FAA 4C 36 90
loc_8FAD:
        jsr  snd_sfx_10                      ; 8FAD 20 03 F9             7C1A JSR snd_sfx_10
        ldx  #<($1E16)                       ; 8FB0 A2 16                7C1D LDD #$1E16
        stx  rB                              ; 8FB2 86 00
        lda  #>($1E16)                       ; 8FB4 A9 1E
        sta  pl_limb_code                    ; 8FB6 8D 48 31             7C20 STA pl_limb_code
        ldx  rB                              ; 8FB9 A6 00                7C23 STB item_code
        stx  item_code                       ; 8FBB 8E 68 31
        ldx  #<($3132)                       ; 8FBE A2 32                7C26 LDD #$3132
        stx  rB                              ; 8FC0 86 00
        lda  #>($3132)                       ; 8FC2 A9 31
        sta  spr33C0_code                    ; 8FC4 8D C8 33             7C29 STA spr33C0_code
        ldx  rB                              ; 8FC7 A6 00                7C2C STB spr33E0_code
        stx  spr33E0_code                    ; 8FC9 8E E8 33
        lda  #$3B                            ; 8FCC A9 3B                7C2F LDA #$3B
        sta  spr33A0_code                    ; 8FCE 8D A8 33             7C31 STA spr33A0_code
        lda  #$80                            ; 8FD1 A9 80                7C34 LDA #$80
        sta  pl_limb_on                      ; 8FD3 8D 40 31             7C36 STA pl_limb_on
        sta  item_on                         ; 8FD6 8D 60 31             7C39 STA item_on
        sta  pl_limb_attr                    ; 8FD9 8D 49 31             7C3C STA pl_limb_attr
        sta  item_attr                       ; 8FDC 8D 69 31             7C3F STA item_attr
        sta  pl_body_attr                    ; 8FDF 8D 09 31             7C42 STA pl_body_attr
        sta  pl_upper_attr                   ; 8FE2 8D 29 31             7C45 STA pl_upper_attr
        sta  spr33A0_attr                    ; 8FE5 8D A9 33             7C48 STA spr33A0_attr
        sta  spr33C0_attr                    ; 8FE8 8D C9 33             7C4B STA spr33C0_attr
        sta  spr33E0_attr                    ; 8FEB 8D E9 33             7C4E STA spr33E0_attr
        sta  spr33A0_on                      ; 8FEE 8D A0 33             7C51 STA spr33A0_on
        sta  popup_score_sprite              ; 8FF1 8D C0 33             7C54 STA popup_score_sprite
        sta  popup_fx_sprite                 ; 8FF4 8D E0 33             7C57 STA popup_fx_sprite
        lda  pl_x                            ; 8FF7 AD 04 31             7C5A LDA pl_x
        sta  pl_upper_x                      ; 8FFA 8D 24 31             7C5D STA pl_upper_x
        clc                                  ; 8FFD 18                   7C60 ADDA #$10
        adc  #$10                            ; 8FFE 69 10
        sta  pl_limb_x                       ; 9000 8D 44 31             7C62 STA pl_limb_x
        sta  item_x                          ; 9003 8D 64 31             7C65 STA item_x
        lda  pl_x                            ; 9006 AD 04 31             7C68 LDA pl_x
        sec                                  ; 9009 38                   7C6B SUBA #$08
        sbc  #$08                            ; 900A E9 08
        sta  spr33C0_x                       ; 900C 8D C4 33             7C6D STA spr33C0_x
        clc                                  ; 900F 18                   7C70 ADDA #$10
        adc  #$10                            ; 9010 69 10
        sta  spr33E0_x                       ; 9012 8D E4 33             7C72 STA spr33E0_x
        clc                                  ; 9015 18                   7C75 ADDA #$10
        adc  #$10                            ; 9016 69 10
        sta  spr33A0_x                       ; 9018 8D A4 33             7C77 STA spr33A0_x
        lda  pl_y                            ; 901B AD 06 31             7C7A LDA pl_y
        sta  pl_limb_y                       ; 901E 8D 46 31             7C7D STA pl_limb_y
        clc                                  ; 9021 18                   7C80 ADDA #$10
        adc  #$10                            ; 9022 69 10
        sta  pl_upper_y                      ; 9024 8D 26 31             7C82 STA pl_upper_y
        sta  item_y                          ; 9027 8D 66 31             7C85 STA item_y
        clc                                  ; 902A 18                   7C88 ADDA #$10
        adc  #$10                            ; 902B 69 10
        sta  spr33A0_y                       ; 902D 8D A6 33             7C8A STA spr33A0_y
        sta  spr33C0_y                       ; 9030 8D C6 33             7C8D STA spr33C0_y
        sta  spr33E0_y                       ; 9033 8D E6 33             7C90 STA spr33E0_y
loc_9036:
        lda  clear_timer                     ; 9036 AD 31 30             7C93 LDA clear_timer
        cmp  #$A0                            ; 9039 C9 A0                7C96 CMPA #$A0
        bne  loc_9040                        ; 903B D0 03                7C98 BNE loc_7C9D
        jsr  snd_stop_music_06               ; 903D 20 A8 F9             7C9A JSR snd_stop_music_06   ; jingle at clear_timer $A0
loc_9040:
        rts                                  ; 9040 60                   7C9D RTS

; ---- shot_test_enemies: hit test of the orbiting item / fired shot 1 ($3160), then fired
; shot 2 ($3180), against the enemy records (|dx| < 11, dy -8..+7).
shot_test_enemies:
        lda  boss_round                      ; 9041 AD 98 2A             7C9E LDA <boss_round
        bne  loc_904A                        ; 9044 D0 04                7CA0 BNE loc_7CA6
        lda  #$11                            ; 9046 A9 11                7CA2 LDA #$11
        bra  loc_904C                        ; 9048 80 02                7CA4 BRA loc_7CA8
loc_904A:
        lda  #$06                            ; 904A A9 06                7CA6 LDA #$06
loc_904C:
        sta  tmp_50                          ; 904C 8D 50 2A             7CA8 STA <tmp_50
        stz  tmp_52                          ; 904F 9C 52 2A             7CAA CLR <tmp_52
        ldx  #<(enemy_ix-80)                 ; 9052 A2 60                7CAC LDU #enemy_ix
        stx  rRU                             ; 9054 86 05
        ldx  #>(enemy_ix-80)                 ; 9056 A2 31
        stx  rRU+1                           ; 9058 86 06
        ldx  #<(item_vel_y-80)               ; 905A A2 20                7CAF LDY #item_vel_y
        stx  rRY                             ; 905C 86 03
        ldx  #>(item_vel_y-80)               ; 905E A2 31
        stx  rRY+1                           ; 9060 86 04
loc_9062:
        ldy  #68                             ; 9062 A0 44                7CB3 LDA <<-$0C,U
        lda  (rRU),y                         ; 9064 B1 05
        ldy  #68                             ; 9066 A0 44                7CB5 SUBA <<-$0C,Y
        sec                                  ; 9068 38
        sbc  (rRY),y                         ; 9069 F1 03
        clc                                  ; 906B 18                   7CB7 ADDA #$0B
        adc  #$0B                            ; 906C 69 0B
        cmp  #$16                            ; 906E C9 16                7CB9 CMPA #$16
        bcc  loc_9074                        ; 9070 90 02                7CBB BCS loc_7CBF
        bra  loc_9084                        ; 9072 80 10                7CBD BRA loc_7CC9
loc_9074:
        ldy  #70                             ; 9074 A0 46                7CBF LDA <<-$0A,U
        lda  (rRU),y                         ; 9076 B1 05
        ldy  #70                             ; 9078 A0 46                7CC1 SUBA <<-$0A,Y
        sec                                  ; 907A 38
        sbc  (rRY),y                         ; 907B F1 03
        clc                                  ; 907D 18                   7CC3 ADDA #$08
        adc  #$08                            ; 907E 69 08
        cmp  #$10                            ; 9080 C9 10                7CC5 CMPA #$10
        bcc  loc_909B                        ; 9082 90 17                7CC7 BCS loc_7CD4
loc_9084:
        tax                                  ; 9084 AA                   7CC9 LEAU <$20,U
        clc                                  ; 9085 18
        lda  rRU                             ; 9086 A5 05
        adc  #32                             ; 9088 69 20
        sta  rRU                             ; 908A 85 05
        bcc  loc_9090                        ; 908C 90 02
        inc  rRU+1                           ; 908E E6 06
loc_9090:
        txa                                  ; 9090 8A
        dec  tmp_50                          ; 9091 CE 50 2A             7CCC DEC <tmp_50
        bne  loc_9062                        ; 9094 D0 CC                7CCE BNE loc_7CB3
        stz  tmp_51                          ; 9096 9C 51 2A             7CD0 CLR <tmp_51
        bra  loc_90D9                        ; 9099 80 3E                7CD2 BRA loc_7CFD
loc_909B:
        ldy  #64                             ; 909B A0 40                7CD4 LDA <<-$10,U
        lda  (rRU),y                         ; 909D B1 05
        beq  loc_9084                        ; 909F F0 E3                7CD6 BEQ loc_7CC9
        ldy  #65                             ; 90A1 A0 41                7CD8 LDA <<-$0F,U
        lda  (rRU),y                         ; 90A3 B1 05
        cmp  #$07                            ; 90A5 C9 07                7CDA CMPA #$07
        beq  loc_9084                        ; 90A7 F0 DB                7CDC BEQ loc_7CC9
        ldy  #88                             ; 90A9 A0 58                7CDE LDA <<8,U
        lda  (rRU),y                         ; 90AB B1 05
        bit  #$C0                            ; 90AD 89 C0                7CE0 BITA #$C0
        bne  loc_9084                        ; 90AF D0 D3                7CE2 BNE loc_7CC9
        ldx  flyby_active                    ; 90B1 AE 34 31             7CE4 LDB flyby_active
        stx  rB                              ; 90B4 86 00
        beq  loc_90D6                        ; 90B6 F0 1E                7CE7 BEQ loc_7CFB
        ; 7CE9 LEAU ,U  (no code needed here)
        ldx  rRU+1                           ; 90B8 A6 06                7CEB CMPU #$32F0
        cpx  #>($32F0-80)                    ; 90BA E0 32
        bne  loc_90C2                        ; 90BC D0 04
        ldx  rRU                             ; 90BE A6 05
        cpx  #<($32F0-80)                    ; 90C0 E0 A0
loc_90C2:
        bne  loc_90C7                        ; 90C2 D0 03                7CEF LBEQ flyby_collect
        jmp  flyby_collect                   ; 90C4 4C D2 86
loc_90C7:
        ldx  rRU+1                           ; 90C7 A6 06                7CF3 CMPU #$3310
        cpx  #>($3310-80)                    ; 90C9 E0 32
        bne  loc_90D1                        ; 90CB D0 04
        ldx  rRU                             ; 90CD A6 05
        cpx  #<($3310-80)                    ; 90CF E0 C0
loc_90D1:
        bne  loc_90D6                        ; 90D1 D0 03                7CF7 LBEQ flyby_collect
        jmp  flyby_collect                   ; 90D3 4C D2 86
loc_90D6:
        jmp  loc_916C                        ; 90D6 4C 6C 91             7CFB BRA loc_7D5E
loc_90D9:
        lda  item_mode                       ; 90D9 AD 63 31             7CFD LDA item_mode   ; mode 3 has no second shot
        cmp  #$03                            ; 90DC C9 03                7D00 CMPA #$03
        beq  loc_9138                        ; 90DE F0 58                7D02 BEQ loc_7D38
        lda  boss_round                      ; 90E0 AD 98 2A             7D04 LDA <boss_round
        bne  loc_90E9                        ; 90E3 D0 04                7D06 BNE loc_7D0C
        lda  #$11                            ; 90E5 A9 11                7D08 LDA #$11
        bra  loc_90EB                        ; 90E7 80 02                7D0A BRA loc_7D0E
loc_90E9:
        lda  #$06                            ; 90E9 A9 06                7D0C LDA #$06
loc_90EB:
        sta  tmp_50                          ; 90EB 8D 50 2A             7D0E STA <tmp_50
        stz  tmp_52                          ; 90EE 9C 52 2A             7D10 CLR <tmp_52
        ldx  #<(enemy_ix-80)                 ; 90F1 A2 60                7D12 LDU #enemy_ix
        stx  rRU                             ; 90F3 86 05
        ldx  #>(enemy_ix-80)                 ; 90F5 A2 31
        stx  rRU+1                           ; 90F7 86 06
        ldx  #<(spr3180_ix-80)               ; 90F9 A2 40                7D15 LDY #spr3180_ix
        stx  rRY                             ; 90FB 86 03
        ldx  #>(spr3180_ix-80)               ; 90FD A2 31
        stx  rRY+1                           ; 90FF 86 04
loc_9101:
        ldy  #68                             ; 9101 A0 44                7D19 LDA <<-$0C,U
        lda  (rRU),y                         ; 9103 B1 05
        ldy  #68                             ; 9105 A0 44                7D1B SUBA <<-$0C,Y
        sec                                  ; 9107 38
        sbc  (rRY),y                         ; 9108 F1 03
        clc                                  ; 910A 18                   7D1D ADDA #$0B
        adc  #$0B                            ; 910B 69 0B
        cmp  #$16                            ; 910D C9 16                7D1F CMPA #$16
        bcc  loc_9113                        ; 910F 90 02                7D21 BCS loc_7D25
        bra  loc_9123                        ; 9111 80 10                7D23 BRA loc_7D2F
loc_9113:
        ldy  #70                             ; 9113 A0 46                7D25 LDA <<-$0A,U
        lda  (rRU),y                         ; 9115 B1 05
        ldy  #70                             ; 9117 A0 46                7D27 SUBA <<-$0A,Y
        sec                                  ; 9119 38
        sbc  (rRY),y                         ; 911A F1 03
        clc                                  ; 911C 18                   7D29 ADDA #$08
        adc  #$08                            ; 911D 69 08
        cmp  #$10                            ; 911F C9 10                7D2B CMPA #$10
        bcc  loc_913E                        ; 9121 90 1B                7D2D BCS loc_7D3D
loc_9123:
        tax                                  ; 9123 AA                   7D2F LEAU <$20,U
        clc                                  ; 9124 18
        lda  rRU                             ; 9125 A5 05
        adc  #32                             ; 9127 69 20
        sta  rRU                             ; 9129 85 05
        bcc  loc_912F                        ; 912B 90 02
        inc  rRU+1                           ; 912D E6 06
loc_912F:
        txa                                  ; 912F 8A
        dec  tmp_50                          ; 9130 CE 50 2A             7D32 DEC <tmp_50
        bne  loc_9101                        ; 9133 D0 CC                7D34 BNE loc_7D19
        stz  tmp_51                          ; 9135 9C 51 2A             7D36 CLR <tmp_51
loc_9138:
        lda  boss_round                      ; 9138 AD 98 2A             7D38 LDA <boss_round
        bne  boss_hit_test                   ; 913B D0 7D                7D3A BNE boss_hit_test
        rts                                  ; 913D 60                   7D3C RTS
loc_913E:
        ldy  #64                             ; 913E A0 40                7D3D LDA <<-$10,U
        lda  (rRU),y                         ; 9140 B1 05
        beq  loc_9123                        ; 9142 F0 DF                7D3F BEQ loc_7D2F
        ldy  #65                             ; 9144 A0 41                7D41 LDA <<-$0F,U
        lda  (rRU),y                         ; 9146 B1 05
        cmp  #$07                            ; 9148 C9 07                7D43 CMPA #$07
        beq  loc_9123                        ; 914A F0 D7                7D45 BEQ loc_7D2F
        ldy  #88                             ; 914C A0 58                7D47 LDA <<8,U
        lda  (rRU),y                         ; 914E B1 05
        bit  #$C0                            ; 9150 89 C0                7D49 BITA #$C0
        bne  loc_9123                        ; 9152 D0 CF                7D4B BNE loc_7D2F
        ldx  flyby_active                    ; 9154 AE 34 31             7D4D LDB flyby_active
        stx  rB                              ; 9157 86 00
        beq  loc_916A                        ; 9159 F0 0F                7D50 BEQ loc_7D5C
        ; 7D52 LEAU ,U  (no code needed here)
        ldx  rRU+1                           ; 915B A6 06                7D54 CMPU #$32F0
        cpx  #>($32F0-80)                    ; 915D E0 32
        bne  loc_9165                        ; 915F D0 04
        ldx  rRU                             ; 9161 A6 05
        cpx  #<($32F0-80)                    ; 9163 E0 A0
loc_9165:
        bne  loc_916A                        ; 9165 D0 03                7D58 LBEQ flyby_collect
        jmp  flyby_collect                   ; 9167 4C D2 86
loc_916A:
        bra  loc_917D                        ; 916A 80 11                7D5C BRA loc_7D68
loc_916C:
        ldy  #83                             ; 916C A0 53                7D5E LDB <<3,X
        tax                                  ; 916E AA
        lda  (rRX),y                         ; 916F B1 01
        sta  rB                              ; 9171 85 00
        sax                                  ; 9173 22
        beq  loc_9179                        ; 9174 F0 03                7D60 BEQ loc_7D64
        inc  tmp_52                          ; 9176 EE 52 2A             7D62 INC <tmp_52
loc_9179:
        ora  #$B0                            ; 9179 09 B0                7D64 ORA #$B0
        bra  loc_918C                        ; 917B 80 0F                7D66 BRA loc_7D70
loc_917D:
        ldy  #83                             ; 917D A0 53                7D68 LDB <<3,X
        tax                                  ; 917F AA
        lda  (rRX),y                         ; 9180 B1 01
        sta  rB                              ; 9182 85 00
        sax                                  ; 9184 22
        beq  loc_918A                        ; 9185 F0 03                7D6A BEQ loc_7D6E
        inc  tmp_52                          ; 9187 EE 52 2A             7D6C INC <tmp_52
loc_918A:
        ora  #$90                            ; 918A 09 90                7D6E ORA #$90
loc_918C:
        ldy  #88                             ; 918C A0 58                7D70 STA <<8,U
        sta  (rRU),y                         ; 918E 91 05
        ldy  #83                             ; 9190 A0 53                7D72 LDB <<3,X
        lda  (rRX),y                         ; 9192 B1 01
        sta  rB                              ; 9194 85 00
        beq  loc_919B                        ; 9196 F0 03                7D74 BEQ loc_7D78
        inc  tmp_52                          ; 9198 EE 52 2A             7D76 INC <tmp_52
loc_919B:
        lda  item_mode                       ; 919B AD 63 31             7D78 LDA item_mode
        cmp  #$02                            ; 919E C9 02                7D7B CMPA #$02   ; shooting mode: the shot disappears on a hit (the orbiting item, mode 3, stays)
        bne  loc_91A7                        ; 91A0 D0 05                7D7D BNE loc_7D81
        ldy  #64                             ; 91A2 A0 40                7D7F CLR <<-$10,Y
        cla                                  ; 91A4 62
        sta  (rRY),y                         ; 91A5 91 03
loc_91A7:
        ldx  rRU                             ; 91A7 A6 05                7D81 PSHS U
        phx                                  ; 91A9 DA
        ldx  rRU+1                           ; 91AA A6 06
        phx                                  ; 91AC DA
        jsr  snd_sfx_0d                      ; 91AD 20 2F F9             7D83 JSR snd_sfx_0d
        plx                                  ; 91B0 FA                   7D86 PULS U
        stx  rRU+1                           ; 91B1 86 06
        plx                                  ; 91B3 FA
        stx  rRU                             ; 91B4 86 05
        jsr  hit_score_popup                 ; 91B6 20 E7 8C             7D88 JSR hit_score_popup
        rts                                  ; 91B9 60                   7D8B RTS

; ---- boss_hit_test: test the current attack (attack_source) against the records from $3260
; (|dx| < 10, |dy| < 10).
boss_hit_test:
        lda  boss_state                      ; 91BA AD A1 32             7D8C LDA boss_state
        cmp  #$06                            ; 91BD C9 06                7D8F CMPA #$06   ; boss already reacting / beaten
        bcc  loc_91C4                        ; 91BF 90 03                7D91 BLS loc_7D94
        beq  loc_91C4                        ; 91C1 F0 01
loc_91C3:
        rts                                  ; 91C3 60                   7D93 RTS
loc_91C4:
        lda  attack_source                   ; 91C4 AD 55 31             7D94 LDA attack_source
        cmp  #$01                            ; 91C7 C9 01                7D97 CMPA #$01
        bne  loc_91D8                        ; 91C9 D0 0D                7D99 BNE loc_7DA4
        sta  attack_source_count             ; 91CB 8D 56 31             7D9B STA attack_source_count
        ldx  #<(spr3140_ix-80)               ; 91CE A2 00                7D9E LDY #spr3140_ix
        stx  rRY                             ; 91D0 86 03
        ldx  #>(spr3140_ix-80)               ; 91D2 A2 31
        stx  rRY+1                           ; 91D4 86 04
        bra  boss_test_source                ; 91D6 80 2E                7DA2 BRA boss_test_source
loc_91D8:
        cmp  #$02                            ; 91D8 C9 02                7DA4 CMPA #$02
        bne  loc_91EB                        ; 91DA D0 0F                7DA6 BNE loc_7DB3
        lda  #$01                            ; 91DC A9 01                7DA8 LDA #$01
        sta  attack_source_count             ; 91DE 8D 56 31             7DAA STA attack_source_count
        ldx  #<(item_vel_y-80)               ; 91E1 A2 20                7DAD LDY #item_vel_y
        stx  rRY                             ; 91E3 86 03
        ldx  #>(item_vel_y-80)               ; 91E5 A2 31
        stx  rRY+1                           ; 91E7 86 04
        bra  boss_test_source                ; 91E9 80 1B                7DB1 BRA boss_test_source
loc_91EB:
        cmp  #$03                            ; 91EB C9 03                7DB3 CMPA #$03
        bne  loc_91C3                        ; 91ED D0 D4                7DB5 BNE loc_7D93
        lda  #$02                            ; 91EF A9 02                7DB7 LDA #$02
        sta  attack_source_count             ; 91F1 8D 56 31             7DB9 STA attack_source_count
        ldx  #<(item_vel_y-80)               ; 91F4 A2 20                7DBC LDY #item_vel_y
        stx  rRY                             ; 91F6 86 03
        ldx  #>(item_vel_y-80)               ; 91F8 A2 31
        stx  rRY+1                           ; 91FA 86 04
        bra  boss_test_source                ; 91FC 80 08                7DC0 BRA boss_test_source
loc_91FE:
        ldx  #<(spr3180_ix-80)               ; 91FE A2 40                7DC2 LDY #spr3180_ix
        stx  rRY                             ; 9200 86 03
        ldx  #>(spr3180_ix-80)               ; 9202 A2 31
        stx  rRY+1                           ; 9204 86 04
boss_test_source:
        lda  #$0B                            ; 9206 A9 0B                7DC6 LDA #$0B
        sta  tmp_50                          ; 9208 8D 50 2A             7DC8 STA <tmp_50
        stz  tmp_52                          ; 920B 9C 52 2A             7DCA CLR <tmp_52
        ldx  #<(boss_body_ix-80)             ; 920E A2 20                7DCC LDU #boss_body_ix
        stx  rRU                             ; 9210 86 05
        ldx  #>(boss_body_ix-80)             ; 9212 A2 32
        stx  rRU+1                           ; 9214 86 06
loc_9216:
        ldy  #68                             ; 9216 A0 44                7DCF LDA <<-$0C,U
        lda  (rRU),y                         ; 9218 B1 05
        ldy  #68                             ; 921A A0 44                7DD1 SUBA <<-$0C,Y
        sec                                  ; 921C 38
        sbc  (rRY),y                         ; 921D F1 03
        clc                                  ; 921F 18                   7DD3 ADDA #$0A
        adc  #$0A                            ; 9220 69 0A
        cmp  #$14                            ; 9222 C9 14                7DD5 CMPA #$14
        bcc  loc_9228                        ; 9224 90 02                7DD7 BCS loc_7DDB
        bra  loc_9238                        ; 9226 80 10                7DD9 BRA loc_7DE5
loc_9228:
        ldy  #70                             ; 9228 A0 46                7DDB LDA <<-$0A,U
        lda  (rRU),y                         ; 922A B1 05
        ldy  #70                             ; 922C A0 46                7DDD SUBA <<-$0A,Y
        sec                                  ; 922E 38
        sbc  (rRY),y                         ; 922F F1 03
        clc                                  ; 9231 18                   7DDF ADDA #$0A
        adc  #$0A                            ; 9232 69 0A
        cmp  #$14                            ; 9234 C9 14                7DE1 CMPA #$14
        bcc  loc_9253                        ; 9236 90 1B                7DE3 BCS loc_7DF4
loc_9238:
        tax                                  ; 9238 AA                   7DE5 LEAU <$20,U
        clc                                  ; 9239 18
        lda  rRU                             ; 923A A5 05
        adc  #32                             ; 923C 69 20
        sta  rRU                             ; 923E 85 05
        bcc  loc_9244                        ; 9240 90 02
        inc  rRU+1                           ; 9242 E6 06
loc_9244:
        txa                                  ; 9244 8A
        dec  tmp_50                          ; 9245 CE 50 2A             7DE8 DEC <tmp_50
        bne  loc_9216                        ; 9248 D0 CC                7DEA BNE loc_7DCF
        dec  attack_source_count             ; 924A CE 56 31             7DEC DEC attack_source_count
        bne  loc_91FE                        ; 924D D0 AF                7DEF BNE loc_7DC2
        stz  tmp_51                          ; 924F 9C 51 2A             7DF1 CLR <tmp_51
        rts                                  ; 9252 60                   7DF3 RTS
loc_9253:
        ldy  #64                             ; 9253 A0 40                7DF4 LDA <<-$10,U
        lda  (rRU),y                         ; 9255 B1 05
        beq  loc_9238                        ; 9257 F0 DF                7DF6 BEQ loc_7DE5
        lda  tmp_50                          ; 9259 AD 50 2A             7DF8 LDA <tmp_50
        cmp  #$06                            ; 925C C9 06                7DFA CMPA #$06   ; first five records are the boss itself
        bcs  loc_9263                        ; 925E B0 03                7DFC BLS boss_part_hit
        jmp  boss_part_hit                   ; 9260 4C 52 93
loc_9263:
        bne  loc_9268                        ; 9263 D0 03
        jmp  boss_part_hit                   ; 9265 4C 52 93
loc_9268:
        cla                                  ; 9268 62                   7DFE CLRA
        sta  boss_substate                   ; 9269 8D A3 32             7DFF STA boss_substate
        sta  boss_cooldown                   ; 926C 8D AB 32             7E02 STA boss_cooldown
        sta  boss_body_state                 ; 926F 8D 61 32             7E05 STA boss_body_state
        sta  boss_body_dir                   ; 9272 8D 6D 32             7E08 STA boss_body_dir
        ldx  rRU                             ; 9275 A6 05                7E0B PSHS U,X
        phx                                  ; 9277 DA
        ldx  rRU+1                           ; 9278 A6 06
        phx                                  ; 927A DA
        ldx  rRX                             ; 927B A6 01
        phx                                  ; 927D DA
        ldx  rRX+1                           ; 927E A6 02
        phx                                  ; 9280 DA
        ldx  #<(boss_body_ix-80)             ; 9281 A2 20                7E0D LDX #boss_body_ix
        stx  rRX                             ; 9283 86 01
        ldx  #>(boss_body_ix-80)             ; 9285 A2 32
        stx  rRX+1                           ; 9287 86 02
        jsr  set_anim_from_state             ; 9289 20 A7 FA             7E10 JSR set_anim_from_state
        jsr  set_velocity_for_dir            ; 928C 20 B1 6E             7E13 JSR set_velocity_for_dir
        ldy  #192                            ; 928F A0 C0                7E16 CLR <$70,X
        cla                                  ; 9291 62
        sta  (rRX),y                         ; 9292 91 01
        ldy  #224                            ; 9294 A0 E0                7E19 CLR >$90,X
        cla                                  ; 9296 62
        sta  (rRX),y                         ; 9297 91 01
        tax                                  ; 9299 AA                   7E1D CLR >$D0,X
        clc                                  ; 929A 18
        lda  rRX                             ; 929B A5 01
        adc  #<(208+80)                      ; 929D 69 20
        sta  rP                              ; 929F 85 07
        lda  rRX+1                           ; 92A1 A5 02
        adc  #>(208+80)                      ; 92A3 69 01
        sta  rP+1                            ; 92A5 85 08
        txa                                  ; 92A7 8A
        ldy  #0                              ; 92A8 A0 00
        cla                                  ; 92AA 62
        sta  (rP),y                          ; 92AB 91 07
        plx                                  ; 92AD FA                   7E21 PULS X,U
        stx  rRX+1                           ; 92AE 86 02
        plx                                  ; 92B0 FA
        stx  rRX                             ; 92B1 86 01
        plx                                  ; 92B3 FA
        stx  rRU+1                           ; 92B4 86 06
        plx                                  ; 92B6 FA
        stx  rRU                             ; 92B7 86 05
        ldx  rRU                             ; 92B9 A6 05                7E23 PSHS U
        phx                                  ; 92BB DA
        ldx  rRU+1                           ; 92BC A6 06
        phx                                  ; 92BE DA
        jsr  snd_sfx_12                      ; 92BF 20 AB F8             7E25 JSR snd_sfx_12
        plx                                  ; 92C2 FA                   7E28 PULS U
        stx  rRU+1                           ; 92C3 86 06
        plx                                  ; 92C5 FA
        stx  rRU                             ; 92C6 86 05
        inc  boss_hit_count                  ; 92C8 EE B4 32             7E2A INC boss_hit_count   ; count boss hits
        lda  boss_hit_count                  ; 92CB AD B4 32             7E2D LDA boss_hit_count
        cmp  #$05                            ; 92CE C9 05                7E30 CMPA #$05   ; fifth hit defeats the boss
        bcc  loc_9301                        ; 92D0 90 2F                7E32 BCS loc_7E4D
        ldx  rRU                             ; 92D2 A6 05                7E34 PSHS U
        phx                                  ; 92D4 DA
        ldx  rRU+1                           ; 92D5 A6 06
        phx                                  ; 92D7 DA
        jsr  snd_sfx_07                      ; 92D8 20 B6 F8             7E36 JSR snd_sfx_07
        plx                                  ; 92DB FA                   7E39 PULS U
        stx  rRU+1                           ; 92DC 86 06
        plx                                  ; 92DE FA
        stx  rRU                             ; 92DF 86 05
        lda  #$02                            ; 92E1 A9 02                7E3B LDA #$02
        sta  boss_round                      ; 92E3 8D 98 2A             7E3D STA <boss_round   ; boss_round = defeated
        ldx  rRX                             ; 92E6 A6 01                7E3F PSHS X
        phx                                  ; 92E8 DA
        ldx  rRX+1                           ; 92E9 A6 02
        phx                                  ; 92EB DA
        ldx  #<(boss_ctl_ix-80)              ; 92EC A2 60                7E41 LDX #boss_ctl_ix
        stx  rRX                             ; 92EE 86 01
        ldx  #>(boss_ctl_ix-80)              ; 92F0 A2 32
        stx  rRX+1                           ; 92F2 86 02
        jsr  boss_pose_stand                 ; 92F4 20 96 54             7E44 JSR boss_pose_stand
        plx                                  ; 92F7 FA                   7E47 PULS X
        stx  rRX+1                           ; 92F8 86 02
        plx                                  ; 92FA FA
        stx  rRX                             ; 92FB 86 01
        lda  #$08                            ; 92FD A9 08                7E49 LDA #$08
        bra  loc_9303                        ; 92FF 80 02                7E4B BRA loc_7E4F
loc_9301:
        lda  #$07                            ; 9301 A9 07                7E4D LDA #$07
loc_9303:
        sta  boss_state                      ; 9303 8D A1 32             7E4F STA boss_state
        lda  #$01                            ; 9306 A9 01                7E52 LDA #$01
        sta  hit_test_mode                   ; 9308 8D 61 31             7E54 STA hit_test_mode
        lda  attack_source                   ; 930B AD 55 31             7E57 LDA attack_source
        cmp  #$01                            ; 930E C9 01                7E5A CMPA #$01
        bne  loc_9328                        ; 9310 D0 16                7E5C BNE loc_7E6A
        lda  pl_limb_x                       ; 9312 AD 44 31             7E5E LDA pl_limb_x
        clc                                  ; 9315 18                   7E61 ADDA #$08
        adc  #$08                            ; 9316 69 08
        ldx  pl_limb_y                       ; 9318 AE 46 31             7E63 LDB pl_limb_y
        stx  rB                              ; 931B 86 00
        tax                                  ; 931D AA                   7E66 ADDB #$10
        lda  rB                              ; 931E A5 00
        clc                                  ; 9320 18
        adc  #$10                            ; 9321 69 10
        sta  rB                              ; 9323 85 00
        sax                                  ; 9325 22
        bra  loc_9340                        ; 9326 80 18                7E68 BRA loc_7E72
loc_9328:
        ldy  #68                             ; 9328 A0 44                7E6A LDA <<-$0C,U
        lda  (rRU),y                         ; 932A B1 05
        clc                                  ; 932C 18                   7E6C ADDA #$08
        adc  #$08                            ; 932D 69 08
        ldy  #70                             ; 932F A0 46                7E6E LDB <<-$0A,U
        tax                                  ; 9331 AA
        lda  (rRU),y                         ; 9332 B1 05
        sta  rB                              ; 9334 85 00
        sax                                  ; 9336 22
        tax                                  ; 9337 AA                   7E70 ADDB #$10
        lda  rB                              ; 9338 A5 00
        clc                                  ; 933A 18
        adc  #$10                            ; 933B 69 10
        sta  rB                              ; 933D 85 00
        sax                                  ; 933F 22
loc_9340:
        tax                                  ; 9340 AA                   7E72 TFR D,U
        sec                                  ; 9341 38
        lda  rB                              ; 9342 A5 00
        sbc  #80                             ; 9344 E9 50
        sta  rRU                             ; 9346 85 05
        txa                                  ; 9348 8A
        sbc  #0                              ; 9349 E9 00
        sta  rRU+1                           ; 934B 85 06
        lda  #$06                            ; 934D A9 06                7E74 LDA #$06   ; boss hit score index 6
        jmp  award_points_at                 ; 934F 4C 30 8D             7E76 JMP award_points_at

; Hit on one of the other records in the boss scan: flag it ($C0) and score index 4.
boss_part_hit:
        ldy  #88                             ; 9352 A0 58                7E79 LDA <<8,U
        lda  (rRU),y                         ; 9354 B1 05
        bit  #$C0                            ; 9356 89 C0                7E7B BITA #$C0
        beq  loc_935D                        ; 9358 F0 03                7E7D LBNE loc_7DE5
        jmp  loc_9238                        ; 935A 4C 38 92
loc_935D:
        ora  #$C0                            ; 935D 09 C0                7E81 ORA #$C0
        ldy  #88                             ; 935F A0 58                7E83 STA <<8,U
        sta  (rRU),y                         ; 9361 91 05
        lda  #$01                            ; 9363 A9 01                7E85 LDA #$01
        sta  hit_test_mode                   ; 9365 8D 61 31             7E87 STA hit_test_mode
        ldx  rRU                             ; 9368 A6 05                7E8A PSHS U,Y
        phx                                  ; 936A DA
        ldx  rRU+1                           ; 936B A6 06
        phx                                  ; 936D DA
        ldx  rRY                             ; 936E A6 03
        phx                                  ; 9370 DA
        ldx  rRY+1                           ; 9371 A6 04
        phx                                  ; 9373 DA
        jsr  snd_sfx_0d                      ; 9374 20 2F F9             7E8C JSR snd_sfx_0d
        plx                                  ; 9377 FA                   7E8F PULS Y,U
        stx  rRY+1                           ; 9378 86 04
        plx                                  ; 937A FA
        stx  rRY                             ; 937B 86 03
        plx                                  ; 937D FA
        stx  rRU+1                           ; 937E 86 06
        plx                                  ; 9380 FA
        stx  rRU                             ; 9381 86 05
        ldy  #68                             ; 9383 A0 44                7E91 LDA <<-$0C,U
        lda  (rRU),y                         ; 9385 B1 05
        ldy  #70                             ; 9387 A0 46                7E93 LDB <<-$0A,U
        tax                                  ; 9389 AA
        lda  (rRU),y                         ; 938A B1 05
        sta  rB                              ; 938C 85 00
        sax                                  ; 938E 22
        tax                                  ; 938F AA                   7E95 ADDB #$10
        lda  rB                              ; 9390 A5 00
        clc                                  ; 9392 18
        adc  #$10                            ; 9393 69 10
        sta  rB                              ; 9395 85 00
        sax                                  ; 9397 22
        tax                                  ; 9398 AA                   7E97 TFR D,U
        sec                                  ; 9399 38
        lda  rB                              ; 939A A5 00
        sbc  #80                             ; 939C E9 50
        sta  rRU                             ; 939E 85 05
        txa                                  ; 93A0 8A
        sbc  #0                              ; 93A1 E9 00
        sta  rRU+1                           ; 93A3 85 06
        lda  #$04                            ; 93A5 A9 04                7E99 LDA #$04
        jmp  award_points_at                 ; 93A7 4C 30 8D             7E9B JMP award_points_at
player_step:
        jsr  player_control                  ; 93AA 20 B0 93             7E9E JSR player_control
        jmp  item_blink                      ; 93AD 4C 54 A3             7EA1 JMP item_blink

; ---- player_control: orbit item (mode 3), fired shots (mode 2), then read the newly pressed
; controls and dispatch the action state (pl_action via player_state_tbl).
player_control:
        lda  item_type                       ; 93B0 AD 75 31             7EA4 LDA item_type
        cmp  #$03                            ; 93B3 C9 03                7EA7 CMPA #$03
        bne  shots_update                    ; 93B5 D0 44                7EA9 LBNE shots_update
        lda  item_phase                      ; 93B7 AD 0F 31             7EAD LDA item_phase
        bne  shots_update                    ; 93BA D0 3F                7EB0 BNE shots_update
        lda  item_mode                       ; 93BC AD 63 31             7EB2 LDA item_mode
        cmp  #$03                            ; 93BF C9 03                7EB5 CMPA #$03
        bne  shots_update                    ; 93C1 D0 38                7EB7 BNE shots_update
        lda  orbit_started                   ; 93C3 AD 6F 31             7EB9 LDA orbit_started   ; start the orbit once
        bne  loc_93E8                        ; 93C6 D0 20                7EBC BNE loc_7ED6
        cla                                  ; 93C8 62                   7EBE CLRA
        sta  orbit_angle                     ; 93C9 8D 7C 31             7EBF STA orbit_angle
        sta  orbit_quadrant                  ; 93CC 8D 7D 31             7EC2 STA orbit_quadrant
        lda  #$14                            ; 93CF A9 14                7EC5 LDA #$14
        sta  orbit_radius                    ; 93D1 8D 7E 31             7EC7 STA orbit_radius
        sta  orbit_started                   ; 93D4 8D 6F 31             7ECA STA orbit_started
        sta  item_on                         ; 93D7 8D 60 31             7ECD STA item_on
        ldx  #<($0580)                       ; 93DA A2 80                7ED0 LDD #$0580
        stx  rB                              ; 93DC 86 00
        lda  #>($0580)                       ; 93DE A9 05
        sta  item_code                       ; 93E0 8D 68 31             7ED3 STD item_code
        ldx  rB                              ; 93E3 A6 00
        stx  item_code+1                     ; 93E5 8E 69 31
loc_93E8:
        ldx  #<(item_vel_y-80)               ; 93E8 A2 20                7ED6 LDX #item_vel_y
        stx  rRX                             ; 93EA 86 01
        ldx  #>(item_vel_y-80)               ; 93EC A2 31
        stx  rRX+1                           ; 93EE 86 02
        jsr  update_orbit_object             ; 93F0 20 05 46             7ED9 JSR update_orbit_object   ; orbit motion around the player
        lda  #$02                            ; 93F3 A9 02                7EDC LDA #$02
        sta  attack_source                   ; 93F5 8D 55 31             7EDE STA attack_source
        jsr  shot_test_enemies               ; 93F8 20 41 90             7EE1 JSR shot_test_enemies
shots_update:
        lda  shot_fire_req                   ; 93FB AD 54 31             7EE4 LDA shot_fire_req
        bne  loc_9403                        ; 93FE D0 03                7EE7 LBEQ player_input
        jmp  player_input                    ; 9400 4C F9 94
loc_9403:
        lda  item_phase                      ; 9403 AD 0F 31             7EEB LDA item_phase
        beq  loc_940B                        ; 9406 F0 03                7EEE LBNE player_input
        jmp  player_input                    ; 9408 4C F9 94
loc_940B:
        lda  item_mode                       ; 940B AD 63 31             7EF2 LDA item_mode
        cmp  #$02                            ; 940E C9 02                7EF5 CMPA #$02
        beq  loc_9415                        ; 9410 F0 03                7EF7 LBNE player_input
        jmp  player_input                    ; 9412 4C F9 94
loc_9415:
        ldx  #$02                            ; 9415 A2 02                7EFB LDB #$02   ; two shots: record $3160 goes left, $3180 goes right
        stx  rB                              ; 9417 86 00
        ldx  rB                              ; 9419 A6 00                7EFD STB shot_loop_count
        stx  shot_loop_count                 ; 941B 8E 52 31
        ldx  #<(item_on-80)                  ; 941E A2 10                7F00 LDU #item_on
        stx  rRU                             ; 9420 86 05
        ldx  #>(item_on-80)                  ; 9422 A2 31
        stx  rRU+1                           ; 9424 86 06
loc_9426:
        ldy  #80                             ; 9426 A0 50                7F03 LDA ,U
        lda  (rRU),y                         ; 9428 B1 05
        bne  loc_9462                        ; 942A D0 36                7F05 BNE loc_7F21
        lda  pl_kick_req                     ; 942C AD 15 31             7F07 LDA pl_kick_req
        bne  loc_9434                        ; 942F D0 03                7F0A BEQ loc_7F68
        jmp  loc_94E1                        ; 9431 4C E1 94
loc_9434:
        lda  pl_x                            ; 9434 AD 04 31             7F0C LDA pl_x
        ldx  pl_y                            ; 9437 AE 06 31             7F0F LDB pl_y
        stx  rB                              ; 943A 86 00
        ldy  #84                             ; 943C A0 54                7F12 STA <<4,U
        sta  (rRU),y                         ; 943E 91 05
        lda  rB                              ; 9440 A5 00                7F14 ADDB #$0A
        clc                                  ; 9442 18
        adc  #$0A                            ; 9443 69 0A
        sta  rB                              ; 9445 85 00
        ldy  #86                             ; 9447 A0 56                7F16 STB <<6,U
        lda  rB                              ; 9449 A5 00
        sta  (rRU),y                         ; 944B 91 05
        ldy  #80                             ; 944D A0 50                7F18 STB ,U
        lda  rB                              ; 944F A5 00
        sta  (rRU),y                         ; 9451 91 05
        ldx  rRU                             ; 9453 A6 05                7F1A PSHS U
        phx                                  ; 9455 DA
        ldx  rRU+1                           ; 9456 A6 06
        phx                                  ; 9458 DA
        jsr  snd_sfx_0f                      ; 9459 20 7C F9             7F1C JSR snd_sfx_0f   ; shot sound
        plx                                  ; 945C FA                   7F1F PULS U
        stx  rRU+1                           ; 945D 86 06
        plx                                  ; 945F FA
        stx  rRU                             ; 9460 86 05
loc_9462:
        lda  shot_loop_count                 ; 9462 AD 52 31             7F21 LDA shot_loop_count
        cmp  #$01                            ; 9465 C9 01                7F24 CMPA #$01
        bne  loc_94A6                        ; 9467 D0 3D                7F26 BNE loc_7F49
        ldx  #<($2680)                       ; 9469 A2 80                7F28 LDD #$2680
        stx  rB                              ; 946B 86 00
        lda  #>($2680)                       ; 946D A9 26
        ldy  #88                             ; 946F A0 58                7F2B STD <<8,U
        sta  (rRU),y                         ; 9471 91 05
        iny                                  ; 9473 C8
        lda  rB                              ; 9474 A5 00
        sta  (rRU),y                         ; 9476 91 05
        ldy  #84                             ; 9478 A0 54                7F2D LDA <<4,U
        lda  (rRU),y                         ; 947A B1 05
        clc                                  ; 947C 18                   7F2F ADDA #$04
        adc  #$04                            ; 947D 69 04
        ldy  #84                             ; 947F A0 54                7F31 STA <<4,U
        sta  (rRU),y                         ; 9481 91 05
        ldx  rRU                             ; 9483 A6 05                7F33 PSHS U
        phx                                  ; 9485 DA
        ldx  rRU+1                           ; 9486 A6 06
        phx                                  ; 9488 DA
        lda  #$03                            ; 9489 A9 03                7F35 LDA #$03
        sta  attack_source                   ; 948B 8D 55 31             7F37 STA attack_source
        jsr  shot_test_enemies               ; 948E 20 41 90             7F3A JSR shot_test_enemies
        plx                                  ; 9491 FA                   7F3D PULS U
        stx  rRU+1                           ; 9492 86 06
        plx                                  ; 9494 FA
        stx  rRU                             ; 9495 86 05
        ldy  #84                             ; 9497 A0 54                7F3F LDA <<4,U
        lda  (rRU),y                         ; 9499 B1 05
        cmp  #$E8                            ; 949B C9 E8                7F41 CMPA #$E8
        bcc  loc_94E1                        ; 949D 90 42                7F43 BCS loc_7F68
        ldy  #80                             ; 949F A0 50                7F45 CLR ,U
        cla                                  ; 94A1 62
        sta  (rRU),y                         ; 94A2 91 05
        bra  loc_94E1                        ; 94A4 80 3B                7F47 BRA loc_7F68
loc_94A6:
        stz  rB                              ; 94A6 64 00                7F49 LDD #$2600
        lda  #>($2600)                       ; 94A8 A9 26
        ldy  #88                             ; 94AA A0 58                7F4C STD <<8,U
        sta  (rRU),y                         ; 94AC 91 05
        iny                                  ; 94AE C8
        lda  rB                              ; 94AF A5 00
        sta  (rRU),y                         ; 94B1 91 05
        ldy  #84                             ; 94B3 A0 54                7F4E LDA <<4,U
        lda  (rRU),y                         ; 94B5 B1 05
        sec                                  ; 94B7 38                   7F50 SUBA #$04
        sbc  #$04                            ; 94B8 E9 04
        ldy  #84                             ; 94BA A0 54                7F52 STA <<4,U
        sta  (rRU),y                         ; 94BC 91 05
        ldx  rRU                             ; 94BE A6 05                7F54 PSHS U
        phx                                  ; 94C0 DA
        ldx  rRU+1                           ; 94C1 A6 06
        phx                                  ; 94C3 DA
        lda  #$03                            ; 94C4 A9 03                7F56 LDA #$03
        sta  attack_source                   ; 94C6 8D 55 31             7F58 STA attack_source
        jsr  shot_test_enemies               ; 94C9 20 41 90             7F5B JSR shot_test_enemies
        plx                                  ; 94CC FA                   7F5E PULS U
        stx  rRU+1                           ; 94CD 86 06
        plx                                  ; 94CF FA
        stx  rRU                             ; 94D0 86 05
        ldy  #84                             ; 94D2 A0 54                7F60 LDA <<4,U
        lda  (rRU),y                         ; 94D4 B1 05
        cmp  #$10                            ; 94D6 C9 10                7F62 CMPA #$10   ; left edge
        beq  loc_94DC                        ; 94D8 F0 02                7F64 BHI loc_7F68
        bcs  loc_94E1                        ; 94DA B0 05
loc_94DC:
        ldy  #80                             ; 94DC A0 50                7F66 CLR ,U
        cla                                  ; 94DE 62
        sta  (rRU),y                         ; 94DF 91 05
loc_94E1:
        tax                                  ; 94E1 AA                   7F68 LEAU <$20,U
        clc                                  ; 94E2 18
        lda  rRU                             ; 94E3 A5 05
        adc  #32                             ; 94E5 69 20
        sta  rRU                             ; 94E7 85 05
        bcc  loc_94ED                        ; 94E9 90 02
        inc  rRU+1                           ; 94EB E6 06
loc_94ED:
        txa                                  ; 94ED 8A
        dec  shot_loop_count                 ; 94EE CE 52 31             7F6B DEC shot_loop_count
        beq  loc_94F6                        ; 94F1 F0 03                7F6E BNE loc_7F03
        jmp  loc_9426                        ; 94F3 4C 26 94
loc_94F6:
        stz  pl_kick_req                     ; 94F6 9C 15 31             7F70 CLR pl_kick_req
player_input:
        ldx  #<(pl_dead-80)                  ; 94F9 A2 C0                7F73 LDX #pl_dead
        stx  rRX                             ; 94FB 86 01
        ldx  #>(pl_dead-80)                  ; 94FD A2 30
        stx  rRX+1                           ; 94FF 86 02
        ldy  #71                             ; 9501 A0 47                7F76 LDD <<-$0A,X
        lda  (rRX),y                         ; 9503 B1 01
        sta  rB                              ; 9505 85 00
        dey                                  ; 9507 88
        lda  (rRX),y                         ; 9508 B1 01
        clc                                  ; 950A 18                   7F78 ADDA #$10
        adc  #$10                            ; 950B 69 10
        sta  pl_upper_y                      ; 950D 8D 26 31             7F7A STD pl_upper_y
        ldx  rB                              ; 9510 A6 00
        stx  pl_upper_y+1                    ; 9512 8E 27 31
        sta  pl_upper_on                     ; 9515 8D 20 31             7F7D STA pl_upper_on
        ldy  #90                             ; 9518 A0 5A                7F80 LDA <<$0A,X
        lda  (rRX),y                         ; 951A B1 01
        bne  loc_9548                        ; 951C D0 2A                7F82 BNE loc_7F96
        ldy  #83                             ; 951E A0 53                7F84 LDA <<3,X
        lda  (rRX),y                         ; 9520 B1 01
        bne  loc_9548                        ; 9522 D0 24                7F86 BNE loc_7F96
        stz  rB                              ; 9524 64 00                7F88 LDD #$0300
        lda  #>($0300)                       ; 9526 A9 03
        ldy  #92                             ; 9528 A0 5C                7F8B STD <<$0C,X
        sta  (rRX),y                         ; 952A 91 01
        iny                                  ; 952C C8
        lda  rB                              ; 952D A5 00
        sta  (rRX),y                         ; 952F 91 01
        ldx  #<($0580)                       ; 9531 A2 80                7F8D LDD #$0580
        stx  rB                              ; 9533 86 00
        lda  #>($0580)                       ; 9535 A9 05
        ldy  #94                             ; 9537 A0 5E                7F90 STD <<$0E,X
        sta  (rRX),y                         ; 9539 91 01
        iny                                  ; 953B C8
        lda  rB                              ; 953C A5 00
        sta  (rRX),y                         ; 953E 91 01
        ldy  #70                             ; 9540 A0 46                7F92 LDA <<-$0A,X
        lda  (rRX),y                         ; 9542 B1 01
        ldy  #91                             ; 9544 A0 5B                7F94 STA <<$0B,X
        sta  (rRX),y                         ; 9546 91 01
loc_9548:
        ldx  #$01                            ; 9548 A2 01                7F96 LDB #$01
        stx  rB                              ; 954A 86 00
        lda  ctrl_play_old                   ; 954C AD 39 2A             7F98 LDA <ctrl_play_old
        eor  #$FF                            ; 954F 49 FF                7F9A COMA   ; newly pressed = current AND NOT previous
        and  ctrl_play                       ; 9551 2D 38 2A             7F9B ANDA <ctrl_play
        bit  #$01                            ; 9554 89 01                7F9D BITA #$01
        beq  loc_9560                        ; 9556 F0 08                7F9F BEQ loc_7FA3
        ldy  #86                             ; 9558 A0 56                7FA1 STB <<6,X
        tax                                  ; 955A AA
        lda  rB                              ; 955B A5 00
        sta  (rRX),y                         ; 955D 91 01
        sax                                  ; 955F 22
loc_9560:
        bit  #$02                            ; 9560 89 02                7FA3 BITA #$02
        beq  loc_956C                        ; 9562 F0 08                7FA5 BEQ loc_7FA9
        ldy  #86                             ; 9564 A0 56                7FA7 STB <<6,X
        tax                                  ; 9566 AA
        lda  rB                              ; 9567 A5 00
        sta  (rRX),y                         ; 9569 91 01
        sax                                  ; 956B 22
loc_956C:
        bit  #$04                            ; 956C 89 04                7FA9 BITA #$04
        beq  loc_957C                        ; 956E F0 0C                7FAB BEQ loc_7FB1
        ldx  #$0A                            ; 9570 A2 0A                7FAD LDB #$0A
        stx  rB                              ; 9572 86 00
        ldy  #86                             ; 9574 A0 56                7FAF STB <<6,X
        tax                                  ; 9576 AA
        lda  rB                              ; 9577 A5 00
        sta  (rRX),y                         ; 9579 91 01
        sax                                  ; 957B 22
loc_957C:
        bit  #$08                            ; 957C 89 08                7FB1 BITA #$08
        beq  loc_958C                        ; 957E F0 0C                7FB3 BEQ loc_7FB9
        ldx  #$14                            ; 9580 A2 14                7FB5 LDB #$14
        stx  rB                              ; 9582 86 00
        ldy  #86                             ; 9584 A0 56                7FB7 STB <<6,X
        tax                                  ; 9586 AA
        lda  rB                              ; 9587 A5 00
        sta  (rRX),y                         ; 9589 91 01
        sax                                  ; 958B 22
loc_958C:
        bit  #$20                            ; 958C 89 20                7FB9 BITA #$20
        beq  loc_959C                        ; 958E F0 0C                7FBB BEQ loc_7FC1   ; button 2 = jump
        ldx  #$01                            ; 9590 A2 01                7FBD LDB #$01
        stx  rB                              ; 9592 86 00
        ldy  #84                             ; 9594 A0 54                7FBF STB <<4,X
        tax                                  ; 9596 AA
        lda  rB                              ; 9597 A5 00
        sta  (rRX),y                         ; 9599 91 01
        sax                                  ; 959B 22
loc_959C:
        bit  #$10                            ; 959C 89 10                7FC1 BITA #$10
        beq  loc_95A6                        ; 959E F0 06                7FC3 BEQ loc_7FC7   ; button 1 = kick
        ldy  #85                             ; 95A0 A0 55                7FC5 STB <<5,X
        lda  rB                              ; 95A2 A5 00
        sta  (rRX),y                         ; 95A4 91 01
loc_95A6:
        ldx  #<(player_state_tbl-80)         ; 95A6 A2 56                7FC7 LDU #player_state_tbl
        stx  rRU                             ; 95A8 86 05
        ldx  #>(player_state_tbl-80)         ; 95AA A2 CF
        stx  rRU+1                           ; 95AC 86 06
        ldy  #90                             ; 95AE A0 5A                7FCA LDA <<$0A,X
        lda  (rRX),y                         ; 95B0 B1 01
        asl  a                               ; 95B2 0A                   7FCC LSLA
        clc                                  ; 95B3 18                   7FCD JMP [A,U]
        adc  #80                             ; 95B4 69 50
        tay                                  ; 95B6 A8
        lda  (rRU),y                         ; 95B7 B1 05
        sta  rJ+1                            ; 95B9 85 0C
        iny                                  ; 95BB C8
        lda  (rRU),y                         ; 95BC B1 05
        sta  rJ                              ; 95BE 85 0B
        jmp  (rJ+$2000)                      ; 95C0 6C 0B 20

; ---- action 0: standing / walking on a floor.
act_idle_walk:
        lda  ctrl_play                       ; 95C3 AD 38 2A             7FCF LDA <ctrl_play
        bit  #$04                            ; 95C6 89 04                7FD1 BITA #$04   ; up
        bne  try_floor_up                    ; 95C8 D0 39                7FD3 BNE try_floor_up
        bit  #$08                            ; 95CA 89 08                7FD5 BITA #$08   ; down
        bne  try_floor_down                  ; 95CC D0 43                7FD7 BNE try_floor_down
        lda  ctrl_play                       ; 95CE AD 38 2A             7FD9 LDA <ctrl_play
        bit  #$01                            ; 95D1 89 01                7FDB BITA #$01
        beq  loc_95D8                        ; 95D3 F0 03                7FDD LBNE act_walk_left
        jmp  act_walk_left                   ; 95D5 4C B6 99
loc_95D8:
        bit  #$02                            ; 95D8 89 02                7FE1 BITA #$02   ; right
        beq  loc_95DF                        ; 95DA F0 03                7FE3 LBNE act_walk_right
        jmp  act_walk_right                  ; 95DC 4C 62 99
loc_95DF:
        ldy  #84                             ; 95DF A0 54                7FE7 LDA <<4,X
        lda  (rRX),y                         ; 95E1 B1 01
        beq  loc_95E8                        ; 95E3 F0 03                7FE9 LBNE act_jump
        jmp  act_jump                        ; 95E5 4C 87 9A
loc_95E8:
        ldy  #85                             ; 95E8 A0 55                7FED LDA <<5,X
        lda  (rRX),y                         ; 95EA B1 01
        beq  loc_95F1                        ; 95EC F0 03                7FEF LBNE act_kick
        jmp  act_kick                        ; 95EE 4C 2A 9D
loc_95F1:
        ldy  #68                             ; 95F1 A0 44                7FF3 LDA <<-$0C,X
        lda  (rRX),y                         ; 95F3 B1 01
        sta  pl_upper_x                      ; 95F5 8D 24 31             7FF5 STA pl_upper_x
        ldy  #70                             ; 95F8 A0 46                7FF8 LDA <<-$0A,X
        lda  (rRX),y                         ; 95FA B1 01
        clc                                  ; 95FC 18                   7FFA ADDA #$10
        adc  #$10                            ; 95FD 69 10
        sta  pl_upper_y                      ; 95FF 8D 26 31             7FFC STA pl_upper_y
        rts                                  ; 9602 60                   7FFF RTS
try_floor_up:
        ldy  #91                             ; 9603 A0 5B                8000 LDB <<$0B,X
        lda  (rRX),y                         ; 9605 B1 01
        sta  rB                              ; 9607 85 00
        ldx  rB                              ; 9609 A6 00                8002 CMPB #$A0   ; no floor above the top one
        cpx  #$A0                            ; 960B E0 A0
        bne  act_floor_up                    ; 960D D0 31                8004 BNE act_floor_up
        bra  loc_9638                        ; 960F 80 27                8006 BRA loc_801F
try_floor_down:
        ldy  #91                             ; 9611 A0 5B                8008 LDB <<$0B,X
        lda  (rRX),y                         ; 9613 B1 01
        sta  rB                              ; 9615 85 00
        ldx  rB                              ; 9617 A6 00                800A CMPB #$20   ; no floor below the bottom one
        cpx  #$20                            ; 9619 E0 20
        beq  loc_9620                        ; 961B F0 03                800C LBNE act_floor_down
        jmp  act_floor_down                  ; 961D 4C 87 97
loc_9620:
        ldy  #90                             ; 9620 A0 5A                8010 CLR <<$0A,X
        cla                                  ; 9622 62
        sta  (rRX),y                         ; 9623 91 01
        ldy  #84                             ; 9625 A0 54                8012 LDA <<4,X
        lda  (rRX),y                         ; 9627 B1 01
        beq  loc_962E                        ; 9629 F0 03                8014 LBNE act_jump
        jmp  act_jump                        ; 962B 4C 87 9A
loc_962E:
        ldy  #85                             ; 962E A0 55                8018 LDA <<5,X
        lda  (rRX),y                         ; 9630 B1 01
        beq  loc_9637                        ; 9632 F0 03                801A LBNE act_kick
        jmp  act_kick                        ; 9634 4C 2A 9D
loc_9637:
        rts                                  ; 9637 60                   801E RTS
loc_9638:
        ldy  #90                             ; 9638 A0 5A                801F CLR <<$0A,X
        cla                                  ; 963A 62
        sta  (rRX),y                         ; 963B 91 01
        jmp  act_jump                        ; 963D 4C 87 9A             8021 JMP act_jump

; ---- action 1: jump up to the floor above (velocity 5.5, gravity $38).
act_floor_up:
        ldy  #90                             ; 9640 A0 5A                8024 LDA <<$0A,X
        lda  (rRX),y                         ; 9642 B1 01
        bne  floor_up_move                   ; 9644 D0 29                8026 BNE floor_up_move
        ldx  #<($0B03)                       ; 9646 A2 03                8028 LDD #$0B03
        stx  rB                              ; 9648 86 00
        lda  #>($0B03)                       ; 964A A9 0B
        ldy  #72                             ; 964C A0 48                802B STA <<-8,X
        sta  (rRX),y                         ; 964E 91 01
        ldx  rB                              ; 9650 A6 00                802D STB pl_upper_code
        stx  pl_upper_code                   ; 9652 8E 28 31
        ldx  rB                              ; 9655 A6 00                8030 STB pl_upper_on
        stx  pl_upper_on                     ; 9657 8E 20 31
        lda  #$0C                            ; 965A A9 0C                8033 LDA #$0C
        sta  pl_limb_on                      ; 965C 8D 40 31             8035 STA pl_limb_on
        sta  pl_limb_code                    ; 965F 8D 48 31             8038 STA pl_limb_code
        ldy  #68                             ; 9662 A0 44                803B LDA <<-$0C,X
        lda  (rRX),y                         ; 9664 B1 01
        sta  pl_upper_x                      ; 9666 8D 24 31             803D STA pl_upper_x
        lda  #$01                            ; 9669 A9 01                8040 LDA #$01
        ldy  #90                             ; 966B A0 5A                8042 STA <<$0A,X
        sta  (rRX),y                         ; 966D 91 01
floor_up_move:
        lda  #$01                            ; 966F A9 01                8044 LDA #$01
        ldy  #83                             ; 9671 A0 53                8046 STA <<3,X
        sta  (rRX),y                         ; 9673 91 01
        ldy  #71                             ; 9675 A0 47                8048 LDD <<-$0A,X
        lda  (rRX),y                         ; 9677 B1 01
        sta  rB                              ; 9679 85 00
        dey                                  ; 967B 88
        lda  (rRX),y                         ; 967C B1 01
        ldy  #95                             ; 967E A0 5F                804A ADDD <<$0E,X
        tax                                  ; 9680 AA
        clc                                  ; 9681 18
        lda  rB                              ; 9682 A5 00
        adc  (rRX),y                         ; 9684 71 01
        sta  rB                              ; 9686 85 00
        txa                                  ; 9688 8A
        dey                                  ; 9689 88
        adc  (rRX),y                         ; 968A 71 01
        cmp  #$F0                            ; 968C C9 F0                804C CMPA #$F0
        beq  loc_9692                        ; 968E F0 02                804E BHI loc_805A
        bcs  loc_96B0                        ; 9690 B0 1E
loc_9692:
        ldy  #70                             ; 9692 A0 46                8050 STD <<-$0A,X
        sta  (rRX),y                         ; 9694 91 01
        iny                                  ; 9696 C8
        tax                                  ; 9697 AA
        lda  rB                              ; 9698 A5 00
        sta  (rRX),y                         ; 969A 91 01
        sax                                  ; 969C 22
        sta  pl_limb_y                       ; 969D 8D 46 31             8052 STD pl_limb_y
        ldx  rB                              ; 96A0 A6 00
        stx  pl_limb_y+1                     ; 96A2 8E 47 31
        clc                                  ; 96A5 18                   8055 ADDA #$10
        adc  #$10                            ; 96A6 69 10
        sta  pl_upper_y                      ; 96A8 8D 26 31             8057 STD pl_upper_y
        ldx  rB                              ; 96AB A6 00
        stx  pl_upper_y+1                    ; 96AD 8E 27 31
loc_96B0:
        ldy  #95                             ; 96B0 A0 5F                805A LDD <<$0E,X
        lda  (rRX),y                         ; 96B2 B1 01
        sta  rB                              ; 96B4 85 00
        dey                                  ; 96B6 88
        lda  (rRX),y                         ; 96B7 B1 01
        tax                                  ; 96B9 AA                   805C SUBD #$0038
        sec                                  ; 96BA 38
        lda  rB                              ; 96BB A5 00
        sbc  #<($0038)                       ; 96BD E9 38
        sta  rB                              ; 96BF 85 00
        txa                                  ; 96C1 8A
        sbc  #>($0038)                       ; 96C2 E9 00
        ldy  #94                             ; 96C4 A0 5E                805F STD <<$0E,X
        sta  (rRX),y                         ; 96C6 91 01
        iny                                  ; 96C8 C8
        lda  rB                              ; 96C9 A5 00
        sta  (rRX),y                         ; 96CB 91 01
        ldy  #68                             ; 96CD A0 44                8061 LDA <<-$0C,X
        lda  (rRX),y                         ; 96CF B1 01
        ldy  #77                             ; 96D1 A0 4D                8063 LDB <<-3,X
        tax                                  ; 96D3 AA
        lda  (rRX),y                         ; 96D4 B1 01
        sta  rB                              ; 96D6 85 00
        sax                                  ; 96D8 22
        bne  loc_96EF                        ; 96D9 D0 14                8065 BNE loc_8078
        clc                                  ; 96DB 18                   8067 ADDA #$10
        adc  #$10                            ; 96DC 69 10
        sta  pl_limb_x                       ; 96DE 8D 44 31             8069 STA pl_limb_x
        lda  #$80                            ; 96E1 A9 80                806C LDA #$80
        ldy  #73                             ; 96E3 A0 49                806E STA <<-7,X
        sta  (rRX),y                         ; 96E5 91 01
        sta  pl_upper_attr                   ; 96E7 8D 29 31             8070 STA pl_upper_attr
        sta  pl_limb_attr                    ; 96EA 8D 49 31             8073 STA pl_limb_attr
        bra  loc_9701                        ; 96ED 80 12                8076 BRA loc_8087
loc_96EF:
        sec                                  ; 96EF 38                   8078 SUBA #$10
        sbc  #$10                            ; 96F0 E9 10
        sta  pl_limb_x                       ; 96F2 8D 44 31             807A STA pl_limb_x
        lda  #$00                            ; 96F5 A9 00                807D LDA #$00
        ldy  #73                             ; 96F7 A0 49                807F STA <<-7,X
        sta  (rRX),y                         ; 96F9 91 01
        sta  pl_upper_attr                   ; 96FB 8D 29 31             8081 STA pl_upper_attr
        sta  pl_limb_attr                    ; 96FE 8D 49 31             8084 STA pl_limb_attr
loc_9701:
        ldy  #94                             ; 9701 A0 5E                8087 LDA <<$0E,X
        lda  (rRX),y                         ; 9703 B1 01
        bpl  loc_977D                        ; 9705 10 76                8089 LBPL loc_80C7
        jsr  find_floor_for_object           ; 9707 20 83 BF             808D JSR find_floor_for_object   ; look for a floor under the player while descending
        bcc  loc_977D                        ; 970A 90 71                8090 LBCC loc_80C7
        stz  rB                              ; 970C 64 00                8094 CLRB
        ldy  #84                             ; 970E A0 54                8095 STB <<4,X
        tax                                  ; 9710 AA
        lda  rB                              ; 9711 A5 00
        sta  (rRX),y                         ; 9713 91 01
        sax                                  ; 9715 22
        ldy  #83                             ; 9716 A0 53                8097 STB <<3,X
        tax                                  ; 9718 AA
        lda  rB                              ; 9719 A5 00
        sta  (rRX),y                         ; 971B 91 01
        sax                                  ; 971D 22
        ldy  #82                             ; 971E A0 52                8099 LDB <<2,X   ; kick pressed and not yet used: continue it on the ground
        tax                                  ; 9720 AA
        lda  (rRX),y                         ; 9721 B1 01
        sta  rB                              ; 9723 85 00
        sax                                  ; 9725 22
        bne  loc_9740                        ; 9726 D0 18                809B BNE loc_80A7
        ldy  #85                             ; 9728 A0 55                809D LDB <<5,X
        tax                                  ; 972A AA
        lda  (rRX),y                         ; 972B B1 01
        sta  rB                              ; 972D 85 00
        sax                                  ; 972F 22
        beq  loc_9740                        ; 9730 F0 0E                809F BEQ loc_80A7
        ldx  #$02                            ; 9732 A2 02                80A1 LDB #$02
        stx  rB                              ; 9734 86 00
        ldy  #85                             ; 9736 A0 55                80A3 STB <<5,X
        tax                                  ; 9738 AA
        lda  rB                              ; 9739 A5 00
        sta  (rRX),y                         ; 973B 91 01
        sax                                  ; 973D 22
        bra  loc_975A                        ; 973E 80 1A                80A5 BRA loc_80AE
loc_9740:
        stz  rB                              ; 9740 64 00                80A7 CLRB
        ldy  #90                             ; 9742 A0 5A                80A8 STB <<$0A,X
        tax                                  ; 9744 AA
        lda  rB                              ; 9745 A5 00
        sta  (rRX),y                         ; 9747 91 01
        sax                                  ; 9749 22
        ldy  #82                             ; 974A A0 52                80AA STB <<2,X
        tax                                  ; 974C AA
        lda  rB                              ; 974D A5 00
        sta  (rRX),y                         ; 974F 91 01
        sax                                  ; 9751 22
        ldy  #85                             ; 9752 A0 55                80AC STB <<5,X
        tax                                  ; 9754 AA
        lda  rB                              ; 9755 A5 00
        sta  (rRX),y                         ; 9757 91 01
        sax                                  ; 9759 22
loc_975A:
        ldy  #70                             ; 975A A0 46                80AE STA <<-$0A,X
        sta  (rRX),y                         ; 975C 91 01
        clc                                  ; 975E 18                   80B0 ADDA #$10
        adc  #$10                            ; 975F 69 10
        sta  pl_upper_y                      ; 9761 8D 26 31             80B2 STA pl_upper_y
        ldx  #<($0F07)                       ; 9764 A2 07                80B5 LDD #$0F07
        stx  rB                              ; 9766 86 00
        lda  #>($0F07)                       ; 9768 A9 0F
        ldy  #72                             ; 976A A0 48                80B8 STA <<-8,X
        sta  (rRX),y                         ; 976C 91 01
        ldx  rB                              ; 976E A6 00                80BA STB pl_upper_code
        stx  pl_upper_code                   ; 9770 8E 28 31
        cla                                  ; 9773 62                   80BD CLRA
        sta  pl_limb_on                      ; 9774 8D 40 31             80BE STA pl_limb_on
        sta  pl_limb_x                       ; 9777 8D 44 31             80C1 STA pl_limb_x
        sta  pl_limb_y                       ; 977A 8D 46 31             80C4 STA pl_limb_y
loc_977D:
        ldy  #85                             ; 977D A0 55                80C7 LDA <<5,X
        lda  (rRX),y                         ; 977F B1 01
        beq  loc_9786                        ; 9781 F0 03                80C9 LBNE jump_kick
        jmp  jump_kick                       ; 9783 4C FE 9B
loc_9786:
        rts                                  ; 9786 60                   80CD RTS

; ---- action 2: hop and drop to the floor below (velocity 1.0, gravity $30).
act_floor_down:
        ldy  #83                             ; 9787 A0 53                80CE LDA <<3,X
        lda  (rRX),y                         ; 9789 B1 01
        bne  floor_down_move                 ; 978B D0 31                80D0 BNE floor_down_move
        lda  #$02                            ; 978D A9 02                80D2 LDA #$02
        ldy  #90                             ; 978F A0 5A                80D4 STA <<$0A,X
        sta  (rRX),y                         ; 9791 91 01
        stz  rB                              ; 9793 64 00                80D6 LDD #$0100
        lda  #>($0100)                       ; 9795 A9 01
        ldy  #92                             ; 9797 A0 5C                80D9 STD <<$0C,X
        sta  (rRX),y                         ; 9799 91 01
        iny                                  ; 979B C8
        lda  rB                              ; 979C A5 00
        sta  (rRX),y                         ; 979E 91 01
        ldx  #<($0B03)                       ; 97A0 A2 03                80DB LDD #$0B03
        stx  rB                              ; 97A2 86 00
        lda  #>($0B03)                       ; 97A4 A9 0B
        ldy  #72                             ; 97A6 A0 48                80DE STA <<-8,X
        sta  (rRX),y                         ; 97A8 91 01
        ldx  rB                              ; 97AA A6 00                80E0 STB pl_upper_code
        stx  pl_upper_code                   ; 97AC 8E 28 31
        lda  #$0C                            ; 97AF A9 0C                80E3 LDA #$0C
        sta  pl_limb_on                      ; 97B1 8D 40 31             80E5 STA pl_limb_on
        sta  pl_limb_code                    ; 97B4 8D 48 31             80E8 STA pl_limb_code
        ldy  #68                             ; 97B7 A0 44                80EB LDA <<-$0C,X
        lda  (rRX),y                         ; 97B9 B1 01
        sta  pl_upper_x                      ; 97BB 8D 24 31             80ED STA pl_upper_x
floor_down_move:
        lda  #$01                            ; 97BE A9 01                80F0 LDA #$01
        ldy  #83                             ; 97C0 A0 53                80F2 STA <<3,X
        sta  (rRX),y                         ; 97C2 91 01
        ldy  #71                             ; 97C4 A0 47                80F4 LDD <<-$0A,X
        lda  (rRX),y                         ; 97C6 B1 01
        sta  rB                              ; 97C8 85 00
        dey                                  ; 97CA 88
        lda  (rRX),y                         ; 97CB B1 01
        ldy  #93                             ; 97CD A0 5D                80F6 ADDD <<$0C,X
        tax                                  ; 97CF AA
        clc                                  ; 97D0 18
        lda  rB                              ; 97D1 A5 00
        adc  (rRX),y                         ; 97D3 71 01
        sta  rB                              ; 97D5 85 00
        txa                                  ; 97D7 8A
        dey                                  ; 97D8 88
        adc  (rRX),y                         ; 97D9 71 01
        ldy  #70                             ; 97DB A0 46                80F8 STD <<-$0A,X
        sta  (rRX),y                         ; 97DD 91 01
        iny                                  ; 97DF C8
        tax                                  ; 97E0 AA
        lda  rB                              ; 97E1 A5 00
        sta  (rRX),y                         ; 97E3 91 01
        sax                                  ; 97E5 22
        sta  pl_limb_y                       ; 97E6 8D 46 31             80FA STD pl_limb_y
        ldx  rB                              ; 97E9 A6 00
        stx  pl_limb_y+1                     ; 97EB 8E 47 31
        clc                                  ; 97EE 18                   80FD ADDA #$10
        adc  #$10                            ; 97EF 69 10
        sta  pl_upper_y                      ; 97F1 8D 26 31             80FF STD pl_upper_y
        ldx  rB                              ; 97F4 A6 00
        stx  pl_upper_y+1                    ; 97F6 8E 27 31
        sta  pl_upper_on                     ; 97F9 8D 20 31             8102 STA pl_upper_on
        ldy  #93                             ; 97FC A0 5D                8105 LDD <<$0C,X
        lda  (rRX),y                         ; 97FE B1 01
        sta  rB                              ; 9800 85 00
        dey                                  ; 9802 88
        lda  (rRX),y                         ; 9803 B1 01
        tax                                  ; 9805 AA                   8107 SUBD #$0030
        sec                                  ; 9806 38
        lda  rB                              ; 9807 A5 00
        sbc  #<($0030)                       ; 9809 E9 30
        sta  rB                              ; 980B 85 00
        txa                                  ; 980D 8A
        sbc  #>($0030)                       ; 980E E9 00
        ldy  #92                             ; 9810 A0 5C                810A STD <<$0C,X
        sta  (rRX),y                         ; 9812 91 01
        iny                                  ; 9814 C8
        lda  rB                              ; 9815 A5 00
        sta  (rRX),y                         ; 9817 91 01
        ldy  #68                             ; 9819 A0 44                810C LDA <<-$0C,X
        lda  (rRX),y                         ; 981B B1 01
        ldy  #77                             ; 981D A0 4D                810E LDB <<-3,X
        tax                                  ; 981F AA
        lda  (rRX),y                         ; 9820 B1 01
        sta  rB                              ; 9822 85 00
        sax                                  ; 9824 22
        bne  loc_983B                        ; 9825 D0 14                8110 BNE loc_8124
        clc                                  ; 9827 18                   8112 ADDA #$10
        adc  #$10                            ; 9828 69 10
        sta  pl_limb_x                       ; 982A 8D 44 31             8114 STA pl_limb_x
        lda  #$80                            ; 982D A9 80                8117 LDA #$80
        ldy  #73                             ; 982F A0 49                8119 STA <<-7,X
        sta  (rRX),y                         ; 9831 91 01
        sta  pl_upper_attr                   ; 9833 8D 29 31             811B STA pl_upper_attr
        sta  pl_limb_attr                    ; 9836 8D 49 31             811E STA pl_limb_attr
        bra  loc_984D                        ; 9839 80 12                8121 LBRA loc_8133
loc_983B:
        sec                                  ; 983B 38                   8124 SUBA #$10
        sbc  #$10                            ; 983C E9 10
        sta  pl_limb_x                       ; 983E 8D 44 31             8126 STA pl_limb_x
        lda  #$00                            ; 9841 A9 00                8129 LDA #$00
        ldy  #73                             ; 9843 A0 49                812B STA <<-7,X
        sta  (rRX),y                         ; 9845 91 01
        sta  pl_upper_attr                   ; 9847 8D 29 31             812D STA pl_upper_attr
        sta  pl_limb_attr                    ; 984A 8D 49 31             8130 STA pl_limb_attr
loc_984D:
        ldy  #92                             ; 984D A0 5C                8133 LDA <<$0C,X
        lda  (rRX),y                         ; 984F B1 01
        bmi  loc_98B6                        ; 9851 30 63                8135 BMI loc_8171
        ldy  #91                             ; 9853 A0 5B                8137 LDA <<$0B,X   ; still near the starting floor
        lda  (rRX),y                         ; 9855 B1 01
        sec                                  ; 9857 38                   8139 SUBA #$08
        sbc  #$08                            ; 9858 E9 08
        ldy  #70                             ; 985A A0 46                813B CMPA <<-$0A,X
        cmp  (rRX),y                         ; 985C D1 01
        beq  loc_9862                        ; 985E F0 02                813D LBHI loc_8171
        bcs  loc_98B6                        ; 9860 B0 54
loc_9862:
        lda  ctrl_play                       ; 9862 AD 38 2A             8141 LDA <ctrl_play
        bit  #$08                            ; 9865 89 08                8143 BITA #$08   ; releasing down early cancels the drop
        beq  loc_986C                        ; 9867 F0 03                8145 LBNE loc_81C3
        jmp  loc_9961                        ; 9869 4C 61 99
loc_986C:
        ldy  #91                             ; 986C A0 5B                8149 LDA <<$0B,X
        lda  (rRX),y                         ; 986E B1 01
        ldy  #70                             ; 9870 A0 46                814B STA <<-$0A,X
        sta  (rRX),y                         ; 9872 91 01
        clc                                  ; 9874 18                   814D ADDA #$10
        adc  #$10                            ; 9875 69 10
        sta  pl_upper_y                      ; 9877 8D 26 31             814F STA pl_upper_y
        ldx  #<($0F07)                       ; 987A A2 07                8152 LDD #$0F07
        stx  rB                              ; 987C 86 00
        lda  #>($0F07)                       ; 987E A9 0F
        ldy  #72                             ; 9880 A0 48                8155 STA <<-8,X
        sta  (rRX),y                         ; 9882 91 01
        ldx  rB                              ; 9884 A6 00                8157 STB pl_upper_code
        stx  pl_upper_code                   ; 9886 8E 28 31
        cla                                  ; 9889 62                   815A CLRA
        sta  pl_limb_on                      ; 988A 8D 40 31             815B STA pl_limb_on
        sta  pl_limb_x                       ; 988D 8D 44 31             815E STA pl_limb_x
        sta  pl_limb_y                       ; 9890 8D 46 31             8161 STA pl_limb_y
        stz  rB                              ; 9893 64 00                8164 CLRB
        ldy  #84                             ; 9895 A0 54                8165 STB <<4,X
        lda  rB                              ; 9897 A5 00
        sta  (rRX),y                         ; 9899 91 01
        ldy  #83                             ; 989B A0 53                8167 STB <<3,X
        lda  rB                              ; 989D A5 00
        sta  (rRX),y                         ; 989F 91 01
        stz  rB                              ; 98A1 64 00                8169 CLRB
        ldy  #90                             ; 98A3 A0 5A                816A STB <<$0A,X
        lda  rB                              ; 98A5 A5 00
        sta  (rRX),y                         ; 98A7 91 01
        ldy  #82                             ; 98A9 A0 52                816C STB <<2,X
        lda  rB                              ; 98AB A5 00
        sta  (rRX),y                         ; 98AD 91 01
        ldy  #85                             ; 98AF A0 55                816E STB <<5,X
        lda  rB                              ; 98B1 A5 00
        sta  (rRX),y                         ; 98B3 91 01
        rts                                  ; 98B5 60                   8170 RTS
loc_98B6:
        ldy  #88                             ; 98B6 A0 58                8171 LDA <<8,X
        lda  (rRX),y                         ; 98B8 B1 01
        bne  loc_98BC                        ; 98BA D0 00                8173 BNE loc_8175   ; branch to the next instruction (no effect)
loc_98BC:
        ldy  #91                             ; 98BC A0 5B                8175 LDA <<$0B,X
        lda  (rRX),y                         ; 98BE B1 01
        ldy  #88                             ; 98C0 A0 58                8177 STA <<8,X
        sta  (rRX),y                         ; 98C2 91 01
        sec                                  ; 98C4 38                   8179 SUBA #$0D
        sbc  #$0D                            ; 98C5 E9 0D
        ldy  #70                             ; 98C7 A0 46                817B CMPA <<-$0A,X
        cmp  (rRX),y                         ; 98C9 D1 01
        bcs  loc_98D0                        ; 98CB B0 03                817D LBCS loc_81BD
        jmp  loc_9958                        ; 98CD 4C 58 99
loc_98D0:
        jsr  find_floor_for_object           ; 98D0 20 83 BF             8181 JSR find_floor_for_object
        bcs  loc_98D8                        ; 98D3 B0 03                8184 LBCC loc_81BD
        jmp  loc_9958                        ; 98D5 4C 58 99
loc_98D8:
        stz  rB                              ; 98D8 64 00                8188 CLRB
        ldy  #84                             ; 98DA A0 54                8189 STB <<4,X
        tax                                  ; 98DC AA
        lda  rB                              ; 98DD A5 00
        sta  (rRX),y                         ; 98DF 91 01
        sax                                  ; 98E1 22
        ldy  #83                             ; 98E2 A0 53                818B STB <<3,X
        tax                                  ; 98E4 AA
        lda  rB                              ; 98E5 A5 00
        sta  (rRX),y                         ; 98E7 91 01
        sax                                  ; 98E9 22
        ldy  #82                             ; 98EA A0 52                818D LDB <<2,X
        tax                                  ; 98EC AA
        lda  (rRX),y                         ; 98ED B1 01
        sta  rB                              ; 98EF 85 00
        sax                                  ; 98F1 22
        bne  loc_990C                        ; 98F2 D0 18                818F BNE loc_819B
        ldy  #85                             ; 98F4 A0 55                8191 LDB <<5,X
        tax                                  ; 98F6 AA
        lda  (rRX),y                         ; 98F7 B1 01
        sta  rB                              ; 98F9 85 00
        sax                                  ; 98FB 22
        beq  loc_990C                        ; 98FC F0 0E                8193 BEQ loc_819B
        ldx  #$02                            ; 98FE A2 02                8195 LDB #$02
        stx  rB                              ; 9900 86 00
        ldy  #85                             ; 9902 A0 55                8197 STB <<5,X
        tax                                  ; 9904 AA
        lda  rB                              ; 9905 A5 00
        sta  (rRX),y                         ; 9907 91 01
        sax                                  ; 9909 22
        bra  loc_992E                        ; 990A 80 22                8199 BRA loc_81A4
loc_990C:
        stz  rB                              ; 990C 64 00                819B CLRB
        ldy  #90                             ; 990E A0 5A                819C STB <<$0A,X
        tax                                  ; 9910 AA
        lda  rB                              ; 9911 A5 00
        sta  (rRX),y                         ; 9913 91 01
        sax                                  ; 9915 22
        ldy  #82                             ; 9916 A0 52                819E STB <<2,X
        tax                                  ; 9918 AA
        lda  rB                              ; 9919 A5 00
        sta  (rRX),y                         ; 991B 91 01
        sax                                  ; 991D 22
        ldy  #85                             ; 991E A0 55                81A0 STB <<5,X
        tax                                  ; 9920 AA
        lda  rB                              ; 9921 A5 00
        sta  (rRX),y                         ; 9923 91 01
        sax                                  ; 9925 22
        ldy  #88                             ; 9926 A0 58                81A2 STB <<8,X
        tax                                  ; 9928 AA
        lda  rB                              ; 9929 A5 00
        sta  (rRX),y                         ; 992B 91 01
        sax                                  ; 992D 22
loc_992E:
        ldy  #70                             ; 992E A0 46                81A4 STA <<-$0A,X
        sta  (rRX),y                         ; 9930 91 01
        clc                                  ; 9932 18                   81A6 ADDA #$10
        adc  #$10                            ; 9933 69 10
        sta  pl_upper_y                      ; 9935 8D 26 31             81A8 STA pl_upper_y
        ldx  #<($0F07)                       ; 9938 A2 07                81AB LDD #$0F07
        stx  rB                              ; 993A 86 00
        lda  #>($0F07)                       ; 993C A9 0F
        ldy  #72                             ; 993E A0 48                81AE STA <<-8,X
        sta  (rRX),y                         ; 9940 91 01
        ldx  rB                              ; 9942 A6 00                81B0 STB pl_upper_code
        stx  pl_upper_code                   ; 9944 8E 28 31
        stz  rB                              ; 9947 64 00                81B3 CLRB
        ldx  rB                              ; 9949 A6 00                81B4 STB pl_limb_on
        stx  pl_limb_on                      ; 994B 8E 40 31
        ldx  rB                              ; 994E A6 00                81B7 STB pl_limb_x
        stx  pl_limb_x                       ; 9950 8E 44 31
        ldx  rB                              ; 9953 A6 00                81BA STB pl_limb_y
        stx  pl_limb_y                       ; 9955 8E 46 31
loc_9958:
        ldy  #85                             ; 9958 A0 55                81BD LDA <<5,X
        lda  (rRX),y                         ; 995A B1 01
        beq  loc_9961                        ; 995C F0 03                81BF LBNE jump_kick
        jmp  jump_kick                       ; 995E 4C FE 9B
loc_9961:
        rts                                  ; 9961 60                   81C3 RTS

; ---- action 4: move right 1.5 pixels per frame (also steers a jump).
act_walk_right:
        ldy  #90                             ; 9962 A0 5A                81C4 LDA <<$0A,X
        lda  (rRX),y                         ; 9964 B1 01
        bne  walk_right_move                 ; 9966 D0 09                81C6 BNE walk_right_move
        lda  #$04                            ; 9968 A9 04                81C8 LDA #$04
        ldy  #90                             ; 996A A0 5A                81CA STA <<$0A,X
        sta  (rRX),y                         ; 996C 91 01
        sta  pl_upper_on                     ; 996E 8D 20 31             81CC STA pl_upper_on
walk_right_move:
        ldy  #77                             ; 9971 A0 4D                81CF CLR <<-3,X
        cla                                  ; 9973 62
        sta  (rRX),y                         ; 9974 91 01
        ldy  #69                             ; 9976 A0 45                81D1 LDD <<-$0C,X
        lda  (rRX),y                         ; 9978 B1 01
        sta  rB                              ; 997A 85 00
        dey                                  ; 997C 88
        lda  (rRX),y                         ; 997D B1 01
        sta  camera_target_x                 ; 997F 8D D2 2A             81D3 STA <camera_target_x
        cmp  #$E7                            ; 9982 C9 E7                81D5 CMPA #$E7   ; right limit
        beq  loc_998B                        ; 9984 F0 05                81D7 BHI walk_floor_check
        bcc  loc_998B                        ; 9986 90 03
        jmp  walk_floor_check                ; 9988 4C 2D 9A
loc_998B:
        tax                                  ; 998B AA                   81D9 ADDD #$0180
        clc                                  ; 998C 18
        lda  rB                              ; 998D A5 00
        adc  #<($0180)                       ; 998F 69 80
        sta  rB                              ; 9991 85 00
        txa                                  ; 9993 8A
        adc  #>($0180)                       ; 9994 69 01
        ldy  #68                             ; 9996 A0 44                81DC STD <<-$0C,X
        sta  (rRX),y                         ; 9998 91 01
        iny                                  ; 999A C8
        tax                                  ; 999B AA
        lda  rB                              ; 999C A5 00
        sta  (rRX),y                         ; 999E 91 01
        sax                                  ; 99A0 22
        sta  pl_upper_x                      ; 99A1 8D 24 31             81DE STD pl_upper_x
        ldx  rB                              ; 99A4 A6 00
        stx  pl_upper_x+1                    ; 99A6 8E 25 31
        clc                                  ; 99A9 18                   81E1 ADDA #$10
        adc  #$10                            ; 99AA 69 10
        sta  pl_limb_x                       ; 99AC 8D 44 31             81E3 STD pl_limb_x
        ldx  rB                              ; 99AF A6 00
        stx  pl_limb_x+1                     ; 99B1 8E 45 31
        bra  walk_anim                       ; 99B4 80 4E                81E6 BRA walk_anim

; ---- action 5: move left 1.5 pixels per frame (also steers a jump).
act_walk_left:
        ldy  #90                             ; 99B6 A0 5A                81E8 LDA <<$0A,X
        lda  (rRX),y                         ; 99B8 B1 01
        bne  walk_left_move                  ; 99BA D0 09                81EA BNE walk_left_move
        lda  #$05                            ; 99BC A9 05                81EC LDA #$05
        ldy  #90                             ; 99BE A0 5A                81EE STA <<$0A,X
        sta  (rRX),y                         ; 99C0 91 01
        sta  pl_upper_on                     ; 99C2 8D 20 31             81F0 STA pl_upper_on
walk_left_move:
        lda  #$02                            ; 99C5 A9 02                81F3 LDA #$02
        ldy  #77                             ; 99C7 A0 4D                81F5 STA <<-3,X
        sta  (rRX),y                         ; 99C9 91 01
        ldy  #69                             ; 99CB A0 45                81F7 LDD <<-$0C,X
        lda  (rRX),y                         ; 99CD B1 01
        sta  rB                              ; 99CF 85 00
        dey                                  ; 99D1 88
        lda  (rRX),y                         ; 99D2 B1 01
        sta  camera_target_x                 ; 99D4 8D D2 2A             81F9 STA <camera_target_x
        cmp  #$18                            ; 99D7 C9 18                81FB CMPA #$18   ; left limit
        bcc  walk_floor_check                ; 99D9 90 52                81FD BCS walk_floor_check
        tax                                  ; 99DB AA                   81FF SUBD #$0180
        sec                                  ; 99DC 38
        lda  rB                              ; 99DD A5 00
        sbc  #<($0180)                       ; 99DF E9 80
        sta  rB                              ; 99E1 85 00
        txa                                  ; 99E3 8A
        sbc  #>($0180)                       ; 99E4 E9 01
        ldy  #68                             ; 99E6 A0 44                8202 STD <<-$0C,X
        sta  (rRX),y                         ; 99E8 91 01
        iny                                  ; 99EA C8
        tax                                  ; 99EB AA
        lda  rB                              ; 99EC A5 00
        sta  (rRX),y                         ; 99EE 91 01
        sax                                  ; 99F0 22
        sta  pl_upper_x                      ; 99F1 8D 24 31             8204 STD pl_upper_x
        ldx  rB                              ; 99F4 A6 00
        stx  pl_upper_x+1                    ; 99F6 8E 25 31
        sec                                  ; 99F9 38                   8207 SUBA #$10
        sbc  #$10                            ; 99FA E9 10
        sta  pl_limb_x                       ; 99FC 8D 44 31             8209 STD pl_limb_x
        ldx  rB                              ; 99FF A6 00
        stx  pl_limb_x+1                     ; 9A01 8E 45 31
walk_anim:
        ldy  #83                             ; 9A04 A0 53                820C LDA <<3,X
        lda  (rRX),y                         ; 9A06 B1 01
        bne  walk_floor_check                ; 9A08 D0 23                820E BNE walk_floor_check
        ldy  #86                             ; 9A0A A0 56                8210 LDA <<6,X
        lda  (rRX),y                         ; 9A0C B1 01
        beq  walk_floor_check                ; 9A0E F0 1D                8212 BEQ walk_floor_check
        ldx  #<(player_anim_tbl-80)          ; 9A10 A2 82                8214 LDU #player_anim_tbl
        stx  rRU                             ; 9A12 86 05
        ldx  #>(player_anim_tbl-80)          ; 9A14 A2 CF
        stx  rRU+1                           ; 9A16 86 06
        ldy  #77                             ; 9A18 A0 4D                8217 LDB <<-3,X
        lda  (rRX),y                         ; 9A1A B1 01
        sta  rB                              ; 9A1C 85 00
        bne  loc_9A26                        ; 9A1E D0 06                8219 BNE loc_821F
        ldx  #$0B                            ; 9A20 A2 0B                821B LDB #$0B
        stx  rB                              ; 9A22 86 00
        bra  loc_9A2A                        ; 9A24 80 04                821D BRA loc_8221
loc_9A26:
        ldx  #$0C                            ; 9A26 A2 0C                821F LDB #$0C
        stx  rB                              ; 9A28 86 00
loc_9A2A:
        jsr  start_anim_2sprite              ; 9A2A 20 E9 FA             8221 JSR start_anim_2sprite
walk_floor_check:
        ldy  #83                             ; 9A2D A0 53                8224 LDA <<3,X
        lda  (rRX),y                         ; 9A2F B1 01
        bne  loc_9A49                        ; 9A31 D0 16                8226 BNE loc_8235
        jsr  find_floor_for_object           ; 9A33 20 83 BF             8228 JSR find_floor_for_object   ; walked off a floor edge: tumble
        bcs  loc_9A49                        ; 9A36 B0 11                822B BCS loc_8235
        stz  rB                              ; 9A38 64 00                822D CLRB
        ldy  #90                             ; 9A3A A0 5A                822E STB <<$0A,X
        lda  rB                              ; 9A3C A5 00
        sta  (rRX),y                         ; 9A3E 91 01
        ldy  #86                             ; 9A40 A0 56                8230 STB <<6,X
        lda  rB                              ; 9A42 A5 00
        sta  (rRX),y                         ; 9A44 91 01
        jmp  act_tumble                      ; 9A46 4C 86 9E             8232 JMP act_tumble
loc_9A49:
        ldy  #84                             ; 9A49 A0 54                8235 LDA <<4,X
        lda  (rRX),y                         ; 9A4B B1 01
        bne  walk_end                        ; 9A4D D0 0C                8237 BNE walk_end
        ldy  #85                             ; 9A4F A0 55                8239 LDA <<5,X
        lda  (rRX),y                         ; 9A51 B1 01
        bne  walk_end                        ; 9A53 D0 06                823B BNE walk_end
        jsr  step_anim_2sprite               ; 9A55 20 0C FB             823D JSR step_anim_2sprite
        stz  pl_limb_on                      ; 9A58 9C 40 31             8240 CLR pl_limb_on
walk_end:
        ldy  #84                             ; 9A5B A0 54                8243 LDA <<4,X
        lda  (rRX),y                         ; 9A5D B1 01
        bne  jump_move                       ; 9A5F D0 57                8245 BNE jump_move
        ldy  #85                             ; 9A61 A0 55                8247 LDA <<5,X
        lda  (rRX),y                         ; 9A63 B1 01
        cmp  #$02                            ; 9A65 C9 02                8249 CMPA #$02
        beq  jump_move                       ; 9A67 F0 4F                824B BEQ jump_move
        stz  rB                              ; 9A69 64 00                824D CLRB
        ldy  #90                             ; 9A6B A0 5A                824E STB <<$0A,X
        lda  rB                              ; 9A6D A5 00
        sta  (rRX),y                         ; 9A6F 91 01
        ldy  #83                             ; 9A71 A0 53                8250 STB <<3,X
        lda  rB                              ; 9A73 A5 00
        sta  (rRX),y                         ; 9A75 91 01
        ldy  #86                             ; 9A77 A0 56                8252 STB <<6,X
        lda  rB                              ; 9A79 A5 00
        sta  (rRX),y                         ; 9A7B 91 01
        ldy  #85                             ; 9A7D A0 55                8254 LDA <<5,X
        lda  (rRX),y                         ; 9A7F B1 01
        beq  loc_9A86                        ; 9A81 F0 03                8256 LBNE act_kick
        jmp  act_kick                        ; 9A83 4C 2A 9D
loc_9A86:
        rts                                  ; 9A86 60                   825A RTS

; ---- action 3/7: jump (velocity 3.0, gravity $28), steerable with left/right.
act_jump:
        ldy  #90                             ; 9A87 A0 5A                825B LDA <<$0A,X
        lda  (rRX),y                         ; 9A89 B1 01
        bne  loc_9A94                        ; 9A8B D0 07                825D BNE loc_8264
        ldy  #68                             ; 9A8D A0 44                825F LDA <<-$0C,X
        lda  (rRX),y                         ; 9A8F B1 01
        sta  pl_upper_x                      ; 9A91 8D 24 31             8261 STA pl_upper_x
loc_9A94:
        ldy  #90                             ; 9A94 A0 5A                8264 LDA <<$0A,X
        lda  (rRX),y                         ; 9A96 B1 01
        cmp  #$03                            ; 9A98 C9 03                8266 CMPA #$03
        beq  jump_move                       ; 9A9A F0 1C                8268 BEQ jump_move
        ldy  #90                             ; 9A9C A0 5A                826A LDA <<$0A,X
        lda  (rRX),y                         ; 9A9E B1 01
        cmp  #$04                            ; 9AA0 C9 04                826C CMPA #$04
        bne  loc_9AA7                        ; 9AA2 D0 03                826E LBEQ walk_right_move
        jmp  walk_right_move                 ; 9AA4 4C 71 99
loc_9AA7:
        cmp  #$05                            ; 9AA7 C9 05                8272 CMPA #$05
        bne  loc_9AAE                        ; 9AA9 D0 03                8274 LBEQ walk_left_move
        jmp  walk_left_move                  ; 9AAB 4C C5 99
loc_9AAE:
        cmp  #$07                            ; 9AAE C9 07                8278 CMPA #$07
        beq  jump_move                       ; 9AB0 F0 06                827A BEQ jump_move
        lda  #$03                            ; 9AB2 A9 03                827C LDA #$03
        ldy  #90                             ; 9AB4 A0 5A                827E STA <<$0A,X
        sta  (rRX),y                         ; 9AB6 91 01
jump_move:
        ldy  #83                             ; 9AB8 A0 53                8280 LDA <<3,X
        lda  (rRX),y                         ; 9ABA B1 01
        bne  jump_integrate                  ; 9ABC D0 4E                8282 BNE jump_integrate
        ldx  #<($0B03)                       ; 9ABE A2 03                8284 LDD #$0B03
        stx  rB                              ; 9AC0 86 00
        lda  #>($0B03)                       ; 9AC2 A9 0B
        ldy  #72                             ; 9AC4 A0 48                8287 STA <<-8,X
        sta  (rRX),y                         ; 9AC6 91 01
        ldx  rB                              ; 9AC8 A6 00                8289 STB pl_upper_code
        stx  pl_upper_code                   ; 9ACA 8E 28 31
        ldx  rB                              ; 9ACD A6 00                828C STB pl_upper_on
        stx  pl_upper_on                     ; 9ACF 8E 20 31
        lda  #$0C                            ; 9AD2 A9 0C                828F LDA #$0C
        sta  pl_limb_code                    ; 9AD4 8D 48 31             8291 STA pl_limb_code
        sta  pl_limb_on                      ; 9AD7 8D 40 31             8294 STA pl_limb_on
        ldy  #77                             ; 9ADA A0 4D                8297 LDA <<-3,X
        lda  (rRX),y                         ; 9ADC B1 01
        bne  loc_9AF7                        ; 9ADE D0 17                8299 BNE loc_82AF
        lda  #$80                            ; 9AE0 A9 80                829B LDA #$80
        sta  pl_limb_attr                    ; 9AE2 8D 49 31             829D STA pl_limb_attr
        sta  pl_body_attr                    ; 9AE5 8D 09 31             82A0 STA pl_body_attr
        sta  pl_upper_attr                   ; 9AE8 8D 29 31             82A3 STA pl_upper_attr
        ldy  #68                             ; 9AEB A0 44                82A6 LDA <<-$0C,X
        lda  (rRX),y                         ; 9AED B1 01
        clc                                  ; 9AEF 18                   82A8 ADDA #$10
        adc  #$10                            ; 9AF0 69 10
        sta  pl_limb_x                       ; 9AF2 8D 44 31             82AA STA pl_limb_x
        bra  jump_integrate                  ; 9AF5 80 15                82AD BRA jump_integrate
loc_9AF7:
        lda  #$00                            ; 9AF7 A9 00                82AF LDA #$00
        sta  pl_limb_attr                    ; 9AF9 8D 49 31             82B1 STA pl_limb_attr
        sta  pl_body_attr                    ; 9AFC 8D 09 31             82B4 STA pl_body_attr
        sta  pl_upper_attr                   ; 9AFF 8D 29 31             82B7 STA pl_upper_attr
        ldy  #68                             ; 9B02 A0 44                82BA LDA <<-$0C,X
        lda  (rRX),y                         ; 9B04 B1 01
        sec                                  ; 9B06 38                   82BC SUBA #$10
        sbc  #$10                            ; 9B07 E9 10
        sta  pl_limb_x                       ; 9B09 8D 44 31             82BE STA pl_limb_x
jump_integrate:
        lda  #$01                            ; 9B0C A9 01                82C1 LDA #$01
        ldy  #83                             ; 9B0E A0 53                82C3 STA <<3,X
        sta  (rRX),y                         ; 9B10 91 01
        ldy  #71                             ; 9B12 A0 47                82C5 LDD <<-$0A,X
        lda  (rRX),y                         ; 9B14 B1 01
        sta  rB                              ; 9B16 85 00
        dey                                  ; 9B18 88
        lda  (rRX),y                         ; 9B19 B1 01
        ldy  #93                             ; 9B1B A0 5D                82C7 ADDD <<$0C,X
        tax                                  ; 9B1D AA
        clc                                  ; 9B1E 18
        lda  rB                              ; 9B1F A5 00
        adc  (rRX),y                         ; 9B21 71 01
        sta  rB                              ; 9B23 85 00
        txa                                  ; 9B25 8A
        dey                                  ; 9B26 88
        adc  (rRX),y                         ; 9B27 71 01
        cmp  #$F0                            ; 9B29 C9 F0                82C9 CMPA #$F0
        beq  loc_9B2F                        ; 9B2B F0 02                82CB BHI loc_82D7
        bcs  loc_9B4D                        ; 9B2D B0 1E
loc_9B2F:
        ldy  #70                             ; 9B2F A0 46                82CD STD <<-$0A,X
        sta  (rRX),y                         ; 9B31 91 01
        iny                                  ; 9B33 C8
        tax                                  ; 9B34 AA
        lda  rB                              ; 9B35 A5 00
        sta  (rRX),y                         ; 9B37 91 01
        sax                                  ; 9B39 22
        sta  pl_limb_y                       ; 9B3A 8D 46 31             82CF STD pl_limb_y
        ldx  rB                              ; 9B3D A6 00
        stx  pl_limb_y+1                     ; 9B3F 8E 47 31
        clc                                  ; 9B42 18                   82D2 ADDA #$10
        adc  #$10                            ; 9B43 69 10
        sta  pl_upper_y                      ; 9B45 8D 26 31             82D4 STD pl_upper_y
        ldx  rB                              ; 9B48 A6 00
        stx  pl_upper_y+1                    ; 9B4A 8E 27 31
loc_9B4D:
        ldy  #93                             ; 9B4D A0 5D                82D7 LDD <<$0C,X
        lda  (rRX),y                         ; 9B4F B1 01
        sta  rB                              ; 9B51 85 00
        dey                                  ; 9B53 88
        lda  (rRX),y                         ; 9B54 B1 01
        tax                                  ; 9B56 AA                   82D9 SUBD #$0028
        sec                                  ; 9B57 38
        lda  rB                              ; 9B58 A5 00
        sbc  #<($0028)                       ; 9B5A E9 28
        sta  rB                              ; 9B5C 85 00
        txa                                  ; 9B5E 8A
        sbc  #>($0028)                       ; 9B5F E9 00
        ldy  #92                             ; 9B61 A0 5C                82DC STD <<$0C,X
        sta  (rRX),y                         ; 9B63 91 01
        iny                                  ; 9B65 C8
        lda  rB                              ; 9B66 A5 00
        sta  (rRX),y                         ; 9B68 91 01
        ldy  #92                             ; 9B6A A0 5C                82DE LDA <<$0C,X
        lda  (rRX),y                         ; 9B6C B1 01
        bmi  loc_9B73                        ; 9B6E 30 03                82E0 BPL jump_kick_check
        jmp  jump_kick_check                 ; 9B70 4C F7 9B
loc_9B73:
        jsr  find_floor_for_object           ; 9B73 20 83 BF             82E2 JSR find_floor_for_object   ; landing test
        bcc  jump_kick_check                 ; 9B76 90 7F                82E5 BCC jump_kick_check
        stz  rB                              ; 9B78 64 00                82E7 CLRB
        ldy  #83                             ; 9B7A A0 53                82E8 STB <<3,X
        tax                                  ; 9B7C AA
        lda  rB                              ; 9B7D A5 00
        sta  (rRX),y                         ; 9B7F 91 01
        sax                                  ; 9B81 22
        ldy  #84                             ; 9B82 A0 54                82EA STB <<4,X
        tax                                  ; 9B84 AA
        lda  rB                              ; 9B85 A5 00
        sta  (rRX),y                         ; 9B87 91 01
        sax                                  ; 9B89 22
        ldy  #82                             ; 9B8A A0 52                82EC LDB <<2,X
        tax                                  ; 9B8C AA
        lda  (rRX),y                         ; 9B8D B1 01
        sta  rB                              ; 9B8F 85 00
        sax                                  ; 9B91 22
        bne  loc_9BAC                        ; 9B92 D0 18                82EE BNE loc_82FA
        ldy  #85                             ; 9B94 A0 55                82F0 LDB <<5,X
        tax                                  ; 9B96 AA
        lda  (rRX),y                         ; 9B97 B1 01
        sta  rB                              ; 9B99 85 00
        sax                                  ; 9B9B 22
        beq  loc_9BAC                        ; 9B9C F0 0E                82F2 BEQ loc_82FA
        ldx  #$02                            ; 9B9E A2 02                82F4 LDB #$02
        stx  rB                              ; 9BA0 86 00
        ldy  #85                             ; 9BA2 A0 55                82F6 STB <<5,X
        tax                                  ; 9BA4 AA
        lda  rB                              ; 9BA5 A5 00
        sta  (rRX),y                         ; 9BA7 91 01
        sax                                  ; 9BA9 22
        bra  loc_9BD8                        ; 9BAA 80 2C                82F8 BRA loc_8309
loc_9BAC:
        stz  rB                              ; 9BAC 64 00                82FA CLRB
        ldy  #90                             ; 9BAE A0 5A                82FB STB <<$0A,X
        tax                                  ; 9BB0 AA
        lda  rB                              ; 9BB1 A5 00
        sta  (rRX),y                         ; 9BB3 91 01
        sax                                  ; 9BB5 22
        ldy  #82                             ; 9BB6 A0 52                82FD STB <<2,X
        tax                                  ; 9BB8 AA
        lda  rB                              ; 9BB9 A5 00
        sta  (rRX),y                         ; 9BBB 91 01
        sax                                  ; 9BBD 22
        ldy  #85                             ; 9BBE A0 55                82FF STB <<5,X
        tax                                  ; 9BC0 AA
        lda  rB                              ; 9BC1 A5 00
        sta  (rRX),y                         ; 9BC3 91 01
        sax                                  ; 9BC5 22
        ldy  #88                             ; 9BC6 A0 58                8301 STB <<8,X
        tax                                  ; 9BC8 AA
        lda  rB                              ; 9BC9 A5 00
        sta  (rRX),y                         ; 9BCB 91 01
        sax                                  ; 9BCD 22
        ldx  rB                              ; 9BCE A6 00                8303 STB pl_limb_on
        stx  pl_limb_on                      ; 9BD0 8E 40 31
        ldx  rB                              ; 9BD3 A6 00                8306 STB pl_limb_y
        stx  pl_limb_y                       ; 9BD5 8E 46 31
loc_9BD8:
        ldy  #70                             ; 9BD8 A0 46                8309 STA <<-$0A,X
        sta  (rRX),y                         ; 9BDA 91 01
        clc                                  ; 9BDC 18                   830B ADDA #$08
        adc  #$08                            ; 9BDD 69 08
        sta  pl_limb_y                       ; 9BDF 8D 46 31             830D STA pl_limb_y
        clc                                  ; 9BE2 18                   8310 ADDA #$08
        adc  #$08                            ; 9BE3 69 08
        sta  pl_upper_y                      ; 9BE5 8D 26 31             8312 STA pl_upper_y
        ldx  #<($0F07)                       ; 9BE8 A2 07                8315 LDD #$0F07
        stx  rB                              ; 9BEA 86 00
        lda  #>($0F07)                       ; 9BEC A9 0F
        ldy  #72                             ; 9BEE A0 48                8318 STA <<-8,X
        sta  (rRX),y                         ; 9BF0 91 01
        ldx  rB                              ; 9BF2 A6 00                831A STB pl_upper_code
        stx  pl_upper_code                   ; 9BF4 8E 28 31
jump_kick_check:
        ldy  #85                             ; 9BF7 A0 55                831D LDA <<5,X
        lda  (rRX),y                         ; 9BF9 B1 01
        bne  jump_kick                       ; 9BFB D0 01                831F BNE jump_kick
        rts                                  ; 9BFD 60                   8321 RTS

; ---- kick while airborne: timer $13; foot extends at $10..4 and is hit-tested; one per jump.
jump_kick:
        ldy  #89                             ; 9BFE A0 59                8322 LDA <<9,X
        lda  (rRX),y                         ; 9C00 B1 01
        bne  loc_9C0E                        ; 9C02 D0 0A                8324 BNE loc_832F
        lda  item_mode                       ; 9C04 AD 63 31             8326 LDA item_mode
        cmp  #$02                            ; 9C07 C9 02                8329 CMPA #$02
        bne  loc_9C0E                        ; 9C09 D0 03                832B LBEQ act_kick   ; shooting item: use the normal kick (fires)
        jmp  act_kick                        ; 9C0B 4C 2A 9D
loc_9C0E:
        ldy  #68                             ; 9C0E A0 44                832F LDA <<-$0C,X
        lda  (rRX),y                         ; 9C10 B1 01
        sta  pl_upper_x                      ; 9C12 8D 24 31             8331 STA pl_upper_x
        ldy  #82                             ; 9C15 A0 52                8334 LDA <<2,X
        lda  (rRX),y                         ; 9C17 B1 01
        beq  loc_9C1E                        ; 9C19 F0 03                8336 LBNE loc_83E6
        jmp  loc_9D29                        ; 9C1B 4C 29 9D
loc_9C1E:
        ldy  #89                             ; 9C1E A0 59                833A LDA <<9,X
        lda  (rRX),y                         ; 9C20 B1 01
        bne  loc_9C41                        ; 9C22 D0 1D                833C BNE loc_8352
        lda  #$13                            ; 9C24 A9 13                833E LDA #$13
        ldy  #89                             ; 9C26 A0 59                8340 STA <<9,X
        sta  (rRX),y                         ; 9C28 91 01
        ldx  #<($0B03)                       ; 9C2A A2 03                8342 LDD #$0B03
        stx  rB                              ; 9C2C 86 00
        lda  #>($0B03)                       ; 9C2E A9 0B
        ldy  #72                             ; 9C30 A0 48                8345 STA <<-8,X
        sta  (rRX),y                         ; 9C32 91 01
        ldx  rB                              ; 9C34 A6 00                8347 STB pl_upper_code
        stx  pl_upper_code                   ; 9C36 8E 28 31
        lda  #$0C                            ; 9C39 A9 0C                834A LDA #$0C
        sta  pl_limb_code                    ; 9C3B 8D 48 31             834C STA pl_limb_code
        jsr  snd_sfx_08                      ; 9C3E 20 50 F9             834F JSR snd_sfx_08
loc_9C41:
        ldy  #89                             ; 9C41 A0 59                8352 DEC <<9,X
        lda  (rRX),y                         ; 9C43 B1 01
        dec  a                               ; 9C45 3A
        sta  (rRX),y                         ; 9C46 91 01
        ldy  #89                             ; 9C48 A0 59                8354 LDA <<9,X
        lda  (rRX),y                         ; 9C4A B1 01
        cmp  #$10                            ; 9C4C C9 10                8356 CMPA #$10
        bcc  loc_9C55                        ; 9C4E 90 05                8358 BLS loc_835D
        beq  loc_9C55                        ; 9C50 F0 03
        jmp  loc_9D29                        ; 9C52 4C 29 9D             835A JMP loc_83E6
loc_9C55:
        ldy  #89                             ; 9C55 A0 59                835D LDA <<9,X
        lda  (rRX),y                         ; 9C57 B1 01
        cmp  #$03                            ; 9C59 C9 03                835F CMPA #$03
        bcc  jump_kick_retract               ; 9C5B 90 53                8361 BLS jump_kick_retract
        beq  jump_kick_retract               ; 9C5D F0 51
        ldx  #<($1A11)                       ; 9C5F A2 11                8363 LDD #$1A11   ; extended pose
        stx  rB                              ; 9C61 86 00
        lda  #>($1A11)                       ; 9C63 A9 1A
        ldy  #72                             ; 9C65 A0 48                8366 STA <<-8,X
        sta  (rRX),y                         ; 9C67 91 01
        ldx  rB                              ; 9C69 A6 00                8368 STB pl_upper_code
        stx  pl_upper_code                   ; 9C6B 8E 28 31
        lda  #$12                            ; 9C6E A9 12                836B LDA #$12
        sta  pl_limb_on                      ; 9C70 8D 40 31             836D STA pl_limb_on
        sta  pl_limb_code                    ; 9C73 8D 48 31             8370 STA pl_limb_code
        ldy  #70                             ; 9C76 A0 46                8373 LDA <<-$0A,X
        lda  (rRX),y                         ; 9C78 B1 01
        clc                                  ; 9C7A 18                   8375 ADDA #$08
        adc  #$08                            ; 9C7B 69 08
        sta  pl_limb_y                       ; 9C7D 8D 46 31             8377 STA pl_limb_y
        ldy  #68                             ; 9C80 A0 44                837A LDA <<-$0C,X
        lda  (rRX),y                         ; 9C82 B1 01
        ldy  #77                             ; 9C84 A0 4D                837C LDB <<-3,X
        tax                                  ; 9C86 AA
        lda  (rRX),y                         ; 9C87 B1 01
        sta  rB                              ; 9C89 85 00
        sax                                  ; 9C8B 22
        bne  loc_9C9B                        ; 9C8C D0 0D                837E BNE loc_838C
        clc                                  ; 9C8E 18                   8380 ADDA #$10
        adc  #$10                            ; 9C8F 69 10
        sta  pl_limb_x                       ; 9C91 8D 44 31             8382 STA pl_limb_x
        lda  #$80                            ; 9C94 A9 80                8385 LDA #$80
        sta  pl_limb_attr                    ; 9C96 8D 49 31             8387 STA pl_limb_attr
        bra  loc_9CA6                        ; 9C99 80 0B                838A BRA loc_8396
loc_9C9B:
        sec                                  ; 9C9B 38                   838C SUBA #$10
        sbc  #$10                            ; 9C9C E9 10
        sta  pl_limb_x                       ; 9C9E 8D 44 31             838E STA pl_limb_x
        lda  #$00                            ; 9CA1 A9 00                8391 LDA #$00
        sta  pl_limb_attr                    ; 9CA3 8D 49 31             8393 STA pl_limb_attr
loc_9CA6:
        lda  #$01                            ; 9CA6 A9 01                8396 LDA #$01
        sta  attack_source                   ; 9CA8 8D 55 31             8398 STA attack_source
        jsr  attack_test_foot                ; 9CAB 20 93 8A             839B JSR attack_test_foot
        bra  loc_9D29                        ; 9CAE 80 79                839E BRA loc_83E6
jump_kick_retract:
        ldy  #72                             ; 9CB0 A0 48                83A0 LDA <<-8,X
        lda  (rRX),y                         ; 9CB2 B1 01
        cmp  #$0B                            ; 9CB4 C9 0B                83A2 CMPA #$0B
        beq  loc_9CCC                        ; 9CB6 F0 14                83A4 BEQ loc_83B3
        ldx  #<($0B03)                       ; 9CB8 A2 03                83A6 LDD #$0B03
        stx  rB                              ; 9CBA 86 00
        lda  #>($0B03)                       ; 9CBC A9 0B
        ldy  #72                             ; 9CBE A0 48                83A9 STA <<-8,X
        sta  (rRX),y                         ; 9CC0 91 01
        ldx  rB                              ; 9CC2 A6 00                83AB STB pl_upper_code
        stx  pl_upper_code                   ; 9CC4 8E 28 31
        lda  #$0C                            ; 9CC7 A9 0C                83AE LDA #$0C
        sta  pl_limb_code                    ; 9CC9 8D 48 31             83B0 STA pl_limb_code
loc_9CCC:
        ldy  #89                             ; 9CCC A0 59                83B3 LDA <<9,X
        lda  (rRX),y                         ; 9CCE B1 01
        bne  loc_9D29                        ; 9CD0 D0 57                83B5 BNE loc_83E6
        ldy  #85                             ; 9CD2 A0 55                83B7 CLR <<5,X
        cla                                  ; 9CD4 62
        sta  (rRX),y                         ; 9CD5 91 01
        lda  #$01                            ; 9CD7 A9 01                83B9 LDA #$01
        ldy  #82                             ; 9CD9 A0 52                83BB STA <<2,X
        sta  (rRX),y                         ; 9CDB 91 01
        ldy  #83                             ; 9CDD A0 53                83BD LDA <<3,X
        lda  (rRX),y                         ; 9CDF B1 01
        bne  loc_9D15                        ; 9CE1 D0 32                83BF BNE loc_83D9
        ldx  #<($0F07)                       ; 9CE3 A2 07                83C1 LDD #$0F07
        stx  rB                              ; 9CE5 86 00
        lda  #>($0F07)                       ; 9CE7 A9 0F
        ldy  #72                             ; 9CE9 A0 48                83C4 STA <<-8,X
        sta  (rRX),y                         ; 9CEB 91 01
        ldx  rB                              ; 9CED A6 00                83C6 STB pl_upper_code
        stx  pl_upper_code                   ; 9CEF 8E 28 31
        cla                                  ; 9CF2 62                   83C9 CLRA
        stz  rB                              ; 9CF3 64 00                83CA CLRB
        sta  pl_limb_on                      ; 9CF5 8D 40 31             83CB STA pl_limb_on
        sta  pl_limb_x                       ; 9CF8 8D 44 31             83CE STD pl_limb_x
        ldx  rB                              ; 9CFB A6 00
        stx  pl_limb_x+1                     ; 9CFD 8E 45 31
        sta  pl_limb_y                       ; 9D00 8D 46 31             83D1 STD pl_limb_y
        ldx  rB                              ; 9D03 A6 00
        stx  pl_limb_y+1                     ; 9D05 8E 47 31
        ldy  #90                             ; 9D08 A0 5A                83D4 STB <<$0A,X
        lda  rB                              ; 9D0A A5 00
        sta  (rRX),y                         ; 9D0C 91 01
        ldy  #82                             ; 9D0E A0 52                83D6 STB <<2,X
        lda  rB                              ; 9D10 A5 00
        sta  (rRX),y                         ; 9D12 91 01
        rts                                  ; 9D14 60                   83D8 RTS
loc_9D15:
        ldx  #<($0B03)                       ; 9D15 A2 03                83D9 LDD #$0B03
        stx  rB                              ; 9D17 86 00
        lda  #>($0B03)                       ; 9D19 A9 0B
        ldy  #72                             ; 9D1B A0 48                83DC STA <<-8,X
        sta  (rRX),y                         ; 9D1D 91 01
        ldx  rB                              ; 9D1F A6 00                83DE STB pl_upper_code
        stx  pl_upper_code                   ; 9D21 8E 28 31
        lda  #$0C                            ; 9D24 A9 0C                83E1 LDA #$0C
        sta  pl_limb_code                    ; 9D26 8D 48 31             83E3 STA pl_limb_code
loc_9D29:
        rts                                  ; 9D29 60                   83E6 RTS

; ---- action 6: kick: timer $0C; foot extends at $0A..4 and is hit-tested. In item_mode 2
; the kick button instead requests a pair of shots.
act_kick:
        ldy  #68                             ; 9D2A A0 44                83E7 LDA <<-$0C,X
        lda  (rRX),y                         ; 9D2C B1 01
        sta  pl_upper_x                      ; 9D2E 8D 24 31             83E9 STA pl_upper_x
        lda  item_mode                       ; 9D31 AD 63 31             83EC LDA item_mode
        cmp  #$02                            ; 9D34 C9 02                83EF CMPA #$02
        bne  kick_ground                     ; 9D36 D0 31                83F1 LBNE kick_ground
        ldy  #89                             ; 9D38 A0 59                83F5 LDA <<9,X
        lda  (rRX),y                         ; 9D3A B1 01
        bne  kick_ground                     ; 9D3C D0 2B                83F7 LBNE kick_ground
        lda  #$01                            ; 9D3E A9 01                83FB LDA #$01   ; request shots
        sta  shot_fire_req                   ; 9D40 8D 54 31             83FD STA shot_fire_req
        ldy  #89                             ; 9D43 A0 59                8400 CLR <<9,X
        cla                                  ; 9D45 62
        sta  (rRX),y                         ; 9D46 91 01
        ldy  #77                             ; 9D48 A0 4D                8402 LDA <<-3,X
        lda  (rRX),y                         ; 9D4A B1 01
        ldx  item_on                         ; 9D4C AE 60 31             8404 LDB item_on
        stx  rB                              ; 9D4F 86 00
        bne  loc_9D58                        ; 9D51 D0 05                8407 BNE loc_840E
        sta  shot1_dir                       ; 9D53 8D 7F 31             8409 STA shot1_dir   ; remember facing per shot
        bra  loc_9D62                        ; 9D56 80 0A                840C BRA loc_8416
loc_9D58:
        ldx  shot2_on                        ; 9D58 AE 80 31             840E LDB shot2_on
        stx  rB                              ; 9D5B 86 00
        bne  loc_9D63                        ; 9D5D D0 04                8411 BNE loc_8417
        sta  shot2_dir                       ; 9D5F 8D 9F 31             8413 STA shot2_dir
loc_9D62:
        rts                                  ; 9D62 60                   8416 RTS
loc_9D63:
        ldy  #85                             ; 9D63 A0 55                8417 CLR <<5,X
        cla                                  ; 9D65 62
        sta  (rRX),y                         ; 9D66 91 01
        rts                                  ; 9D68 60                   8419 RTS
kick_ground:
        ldy  #90                             ; 9D69 A0 5A                841A LDA <<$0A,X
        lda  (rRX),y                         ; 9D6B B1 01
        bne  loc_9D8D                        ; 9D6D D0 1E                841C BNE loc_8431
        ldx  #<($1810)                       ; 9D6F A2 10                841E LDD #$1810
        stx  rB                              ; 9D71 86 00
        lda  #>($1810)                       ; 9D73 A9 18
        ldy  #72                             ; 9D75 A0 48                8421 STA <<-8,X
        sta  (rRX),y                         ; 9D77 91 01
        ldx  rB                              ; 9D79 A6 00                8423 STB pl_upper_code
        stx  pl_upper_code                   ; 9D7B 8E 28 31
        lda  #$0C                            ; 9D7E A9 0C                8426 LDA #$0C
        ldy  #89                             ; 9D80 A0 59                8428 STA <<9,X
        sta  (rRX),y                         ; 9D82 91 01
        lda  #$06                            ; 9D84 A9 06                842A LDA #$06
        ldy  #90                             ; 9D86 A0 5A                842C STA <<$0A,X
        sta  (rRX),y                         ; 9D88 91 01
        jsr  snd_sfx_08                      ; 9D8A 20 50 F9             842E JSR snd_sfx_08   ; kick sound
loc_9D8D:
        ldy  #89                             ; 9D8D A0 59                8431 DEC <<9,X
        lda  (rRX),y                         ; 9D8F B1 01
        dec  a                               ; 9D91 3A
        sta  (rRX),y                         ; 9D92 91 01
        ldy  #89                             ; 9D94 A0 59                8433 LDA <<9,X
        lda  (rRX),y                         ; 9D96 B1 01
        cmp  #$0A                            ; 9D98 C9 0A                8435 CMPA #$0A
        bcc  loc_9DA1                        ; 9D9A 90 05                8437 BLS loc_843C
        beq  loc_9DA1                        ; 9D9C F0 03
        jmp  loc_9E85                        ; 9D9E 4C 85 9E             8439 LBRA loc_84D3
loc_9DA1:
        ldy  #89                             ; 9DA1 A0 59                843C LDA <<9,X
        lda  (rRX),y                         ; 9DA3 B1 01
        cmp  #$03                            ; 9DA5 C9 03                843E CMPA #$03
        bcc  kick_retract                    ; 9DA7 90 67                8440 BLS kick_retract
        beq  kick_retract                    ; 9DA9 F0 65
        ldy  #72                             ; 9DAB A0 48                8442 LDA <<-8,X
        lda  (rRX),y                         ; 9DAD B1 01
        cmp  #$19                            ; 9DAF C9 19                8444 CMPA #$19
        beq  loc_9E06                        ; 9DB1 F0 53                8446 BEQ loc_8487
        ldx  #<($1911)                       ; 9DB3 A2 11                8448 LDD #$1911   ; extended pose
        stx  rB                              ; 9DB5 86 00
        lda  #>($1911)                       ; 9DB7 A9 19
        ldy  #72                             ; 9DB9 A0 48                844B STA <<-8,X
        sta  (rRX),y                         ; 9DBB 91 01
        ldx  rB                              ; 9DBD A6 00                844D STB pl_upper_code
        stx  pl_upper_code                   ; 9DBF 8E 28 31
        lda  #$12                            ; 9DC2 A9 12                8450 LDA #$12
        sta  pl_limb_on                      ; 9DC4 8D 40 31             8452 STA pl_limb_on
        sta  pl_limb_code                    ; 9DC7 8D 48 31             8455 STA pl_limb_code
        ldy  #70                             ; 9DCA A0 46                8458 LDA <<-$0A,X
        lda  (rRX),y                         ; 9DCC B1 01
        clc                                  ; 9DCE 18                   845A ADDA #$08
        adc  #$08                            ; 9DCF 69 08
        sta  pl_limb_y                       ; 9DD1 8D 46 31             845C STA pl_limb_y
        ldy  #68                             ; 9DD4 A0 44                845F LDA <<-$0C,X
        lda  (rRX),y                         ; 9DD6 B1 01
        ldy  #77                             ; 9DD8 A0 4D                8461 LDB <<-3,X
        tax                                  ; 9DDA AA
        lda  (rRX),y                         ; 9DDB B1 01
        sta  rB                              ; 9DDD 85 00
        sax                                  ; 9DDF 22
        bne  loc_9DF5                        ; 9DE0 D0 13                8463 BNE loc_8477
        clc                                  ; 9DE2 18                   8465 ADDA #$10
        adc  #$10                            ; 9DE3 69 10
        sta  pl_limb_x                       ; 9DE5 8D 44 31             8467 STA pl_limb_x
        lda  #$80                            ; 9DE8 A9 80                846A LDA #$80
        sta  pl_limb_attr                    ; 9DEA 8D 49 31             846C STA pl_limb_attr
        sta  pl_upper_attr                   ; 9DED 8D 29 31             846F STA pl_upper_attr
        sta  pl_body_attr                    ; 9DF0 8D 09 31             8472 STA pl_body_attr
        bra  loc_9E06                        ; 9DF3 80 11                8475 BRA loc_8487
loc_9DF5:
        sec                                  ; 9DF5 38                   8477 SUBA #$10
        sbc  #$10                            ; 9DF6 E9 10
        sta  pl_limb_x                       ; 9DF8 8D 44 31             8479 STA pl_limb_x
        lda  #$00                            ; 9DFB A9 00                847C LDA #$00
        sta  pl_limb_attr                    ; 9DFD 8D 49 31             847E STA pl_limb_attr
        sta  pl_upper_attr                   ; 9E00 8D 29 31             8481 STA pl_upper_attr
        sta  pl_body_attr                    ; 9E03 8D 09 31             8484 STA pl_body_attr
loc_9E06:
        lda  #$01                            ; 9E06 A9 01                8487 LDA #$01
        sta  attack_source                   ; 9E08 8D 55 31             8489 STA attack_source   ; hit test with the foot
        jsr  attack_test_foot                ; 9E0B 20 93 8A             848C JSR attack_test_foot
        bra  loc_9E85                        ; 9E0E 80 75                848F BRA loc_84D3
kick_retract:
        ldy  #72                             ; 9E10 A0 48                8491 LDA <<-8,X
        lda  (rRX),y                         ; 9E12 B1 01
        cmp  #$18                            ; 9E14 C9 18                8493 CMPA #$18
        beq  loc_9E3D                        ; 9E16 F0 25                8495 BEQ loc_84AA
        ldx  #<($1810)                       ; 9E18 A2 10                8497 LDD #$1810
        stx  rB                              ; 9E1A 86 00
        lda  #>($1810)                       ; 9E1C A9 18
        ldy  #72                             ; 9E1E A0 48                849A STA <<-8,X
        sta  (rRX),y                         ; 9E20 91 01
        ldx  rB                              ; 9E22 A6 00                849C STB pl_upper_code
        stx  pl_upper_code                   ; 9E24 8E 28 31
        cla                                  ; 9E27 62                   849F CLRA
        stz  rB                              ; 9E28 64 00                84A0 CLRB
        sta  pl_limb_on                      ; 9E2A 8D 40 31             84A1 STA pl_limb_on
        sta  pl_limb_x                       ; 9E2D 8D 44 31             84A4 STD pl_limb_x
        ldx  rB                              ; 9E30 A6 00
        stx  pl_limb_x+1                     ; 9E32 8E 45 31
        sta  pl_limb_y                       ; 9E35 8D 46 31             84A7 STD pl_limb_y
        ldx  rB                              ; 9E38 A6 00
        stx  pl_limb_y+1                     ; 9E3A 8E 47 31
loc_9E3D:
        stz  tmp_51                          ; 9E3D 9C 51 2A             84AA CLR <tmp_51
        ldy  #89                             ; 9E40 A0 59                84AC LDA <<9,X
        lda  (rRX),y                         ; 9E42 B1 01
        bne  loc_9E85                        ; 9E44 D0 3F                84AE BNE loc_84D3
        stz  rB                              ; 9E46 64 00                84B0 CLRB
        ldy  #85                             ; 9E48 A0 55                84B1 STB <<5,X
        lda  rB                              ; 9E4A A5 00
        sta  (rRX),y                         ; 9E4C 91 01
        ldy  #90                             ; 9E4E A0 5A                84B3 STB <<$0A,X
        lda  rB                              ; 9E50 A5 00
        sta  (rRX),y                         ; 9E52 91 01
        ldy  #89                             ; 9E54 A0 59                84B5 STB <<9,X
        lda  rB                              ; 9E56 A5 00
        sta  (rRX),y                         ; 9E58 91 01
        ldy  #77                             ; 9E5A A0 4D                84B7 LDB <<-3,X
        lda  (rRX),y                         ; 9E5C B1 01
        sta  rB                              ; 9E5E 85 00
        bne  loc_9E6D                        ; 9E60 D0 0B                84B9 BNE loc_84C4
        lda  #$80                            ; 9E62 A9 80                84BB LDA #$80
        ldy  #73                             ; 9E64 A0 49                84BD STA <<-7,X
        sta  (rRX),y                         ; 9E66 91 01
        sta  pl_upper_attr                   ; 9E68 8D 29 31             84BF STA pl_upper_attr
        bra  loc_9E76                        ; 9E6B 80 09                84C2 BRA loc_84CB
loc_9E6D:
        lda  #$00                            ; 9E6D A9 00                84C4 LDA #$00
        ldy  #73                             ; 9E6F A0 49                84C6 STA <<-7,X
        sta  (rRX),y                         ; 9E71 91 01
        sta  pl_upper_attr                   ; 9E73 8D 29 31             84C8 STA pl_upper_attr
loc_9E76:
        ldx  #<($0901)                       ; 9E76 A2 01                84CB LDD #$0901   ; back to standing pose
        stx  rB                              ; 9E78 86 00
        lda  #>($0901)                       ; 9E7A A9 09
        ldy  #72                             ; 9E7C A0 48                84CE STA <<-8,X
        sta  (rRX),y                         ; 9E7E 91 01
        ldx  rB                              ; 9E80 A6 00                84D0 STB pl_upper_code
        stx  pl_upper_code                   ; 9E82 8E 28 31
loc_9E85:
        rts                                  ; 9E85 60                   84D3 RTS

; ---- action 8: tumble after leaving a floor (walk-off or knocked off): hang $30 frames
; with an effect animation, fall (action 9), then recover; landing costs one damage unit.
act_tumble:
        ldy  #90                             ; 9E86 A0 5A                84D4 LDA <<$0A,X
        lda  (rRX),y                         ; 9E88 B1 01
        beq  loc_9E8F                        ; 9E8A F0 03                84D6 LBNE tumble_wait
        jmp  tumble_wait                     ; 9E8C 4C 93 9F
loc_9E8F:
        ldx  #<($2D25)                       ; 9E8F A2 25                84DA LDD #$2D25
        stx  rB                              ; 9E91 86 00
        lda  #>($2D25)                       ; 9E93 A9 2D
        sta  pl_body_code                    ; 9E95 8D 08 31             84DD STA pl_body_code
        ldx  rB                              ; 9E98 A6 00                84E0 STB pl_upper_code
        stx  pl_upper_code                   ; 9E9A 8E 28 31
        sta  pl_limb_on                      ; 9E9D 8D 40 31             84E3 STA pl_limb_on
        lda  #$01                            ; 9EA0 A9 01                84E6 LDA #$01
        ldy  #83                             ; 9EA2 A0 53                84E8 STA <<3,X
        sta  (rRX),y                         ; 9EA4 91 01
        sta  contact_lock                    ; 9EA6 8D 32 30             84EA STA contact_lock   ; no enemy contact while tumbling
        lda  #$30                            ; 9EA9 A9 30                84ED LDA #$30
        ldy  #89                             ; 9EAB A0 59                84EF STA <<9,X
        sta  (rRX),y                         ; 9EAD 91 01
        ldx  #<(spr3140_ix-80)               ; 9EAF A2 00                84F1 LDX #spr3140_ix
        stx  rRX                             ; 9EB1 86 01
        ldx  #>(spr3140_ix-80)               ; 9EB3 A2 31
        stx  rRX+1                           ; 9EB5 86 02
        lda  pl_x                            ; 9EB7 AD 04 31             84F4 LDA pl_x
        clc                                  ; 9EBA 18                   84F7 ADDA #$05
        adc  #$05                            ; 9EBB 69 05
        sta  pl_upper_x                      ; 9EBD 8D 24 31             84F9 STA pl_upper_x
        lda  pl_x                            ; 9EC0 AD 04 31             84FC LDA pl_x
        sec                                  ; 9EC3 38                   84FF SUBA #$05
        sbc  #$05                            ; 9EC4 E9 05
        sta  pl_limb_x                       ; 9EC6 8D 44 31             8501 STA pl_limb_x
        lda  pl_upper_y                      ; 9EC9 AD 26 31             8504 LDA pl_upper_y
        sec                                  ; 9ECC 38                   8507 SUBA #$04
        sbc  #$04                            ; 9ECD E9 04
        sta  pl_limb_y                       ; 9ECF 8D 46 31             8509 STA pl_limb_y
        lda  #$80                            ; 9ED2 A9 80                850C LDA #$80
        sta  pl_body_attr                    ; 9ED4 8D 09 31             850E STA pl_body_attr
        sta  pl_upper_attr                   ; 9ED7 8D 29 31             8511 STA pl_upper_attr
        sta  pl_limb_attr                    ; 9EDA 8D 49 31             8514 STA pl_limb_attr
        ldx  #<(player_anim_tbl-80)          ; 9EDD A2 82                8517 LDU #player_anim_tbl
        stx  rRU                             ; 9EDF 86 05
        ldx  #>(player_anim_tbl-80)          ; 9EE1 A2 CF
        stx  rRU+1                           ; 9EE3 86 06
        ldx  #$05                            ; 9EE5 A2 05                851A LDB #$05
        stx  rB                              ; 9EE7 86 00
        lda  pl_facing                       ; 9EE9 AD 0D 31             851C LDA pl_facing
        beq  loc_9F0F                        ; 9EEC F0 21                851F BEQ loc_853E
        lda  pl_x                            ; 9EEE AD 04 31             8521 LDA pl_x
        sec                                  ; 9EF1 38                   8524 SUBA #$05
        sbc  #$05                            ; 9EF2 E9 05
        sta  pl_upper_x                      ; 9EF4 8D 24 31             8526 STA pl_upper_x
        lda  pl_x                            ; 9EF7 AD 04 31             8529 LDA pl_x
        clc                                  ; 9EFA 18                   852C ADDA #$05
        adc  #$05                            ; 9EFB 69 05
        sta  pl_limb_x                       ; 9EFD 8D 44 31             852E STA pl_limb_x
        lda  #$00                            ; 9F00 A9 00                8531 LDA #$00
        sta  pl_body_attr                    ; 9F02 8D 09 31             8533 STA pl_body_attr
        sta  pl_upper_attr                   ; 9F05 8D 29 31             8536 STA pl_upper_attr
        sta  pl_limb_attr                    ; 9F08 8D 49 31             8539 STA pl_limb_attr
        ldx  #$06                            ; 9F0B A2 06                853C LDB #$06
        stx  rB                              ; 9F0D 86 00
loc_9F0F:
        jsr  start_anim_1sprite              ; 9F0F 20 AD FC             853E JSR start_anim_1sprite
        ldx  #<(pl_dead-80)                  ; 9F12 A2 C0                8541 LDX #pl_dead
        stx  rRX                             ; 9F14 86 01
        ldx  #>(pl_dead-80)                  ; 9F16 A2 30
        stx  rRX+1                           ; 9F18 86 02
        jsr  snd_sfx_03                      ; 9F1A 20 CC F8             8544 JSR snd_sfx_03
        ldy  #82                             ; 9F1D A0 52                8547 INC <<2,X
        lda  (rRX),y                         ; 9F1F B1 01
        inc  a                               ; 9F21 1A
        sta  (rRX),y                         ; 9F22 91 01
        lda  #$08                            ; 9F24 A9 08                8549 LDA #$08
        ldy  #90                             ; 9F26 A0 5A                854B STA <<$0A,X
        sta  (rRX),y                         ; 9F28 91 01
        bra  tumble_anim                     ; 9F2A 80 7D                854D BRA tumble_anim

; ---- action 9: fall until a floor at or below the starting one is found.
act_fall:
        ldy  #90                             ; 9F2C A0 5A                854F LDA <<$0A,X
        lda  (rRX),y                         ; 9F2E B1 01
        beq  loc_9F35                        ; 9F30 F0 03                8551 BNE fall_move
        jmp  fall_move                       ; 9F32 4C DB 9F
loc_9F35:
        stz  rB                              ; 9F35 64 00                8553 LDD #$0100
        lda  #>($0100)                       ; 9F37 A9 01
        ldy  #92                             ; 9F39 A0 5C                8556 STD <<$0C,X
        sta  (rRX),y                         ; 9F3B 91 01
        iny                                  ; 9F3D C8
        lda  rB                              ; 9F3E A5 00
        sta  (rRX),y                         ; 9F40 91 01
fall_start:
        ldy  #68                             ; 9F42 A0 44                8558 LDA <<-$0C,X
        lda  (rRX),y                         ; 9F44 B1 01
        sta  pl_upper_x                      ; 9F46 8D 24 31             855A STA pl_upper_x
        ldx  #<(player_anim_tbl-80)          ; 9F49 A2 82                855D LDU #player_anim_tbl
        stx  rRU                             ; 9F4B 86 05
        ldx  #>(player_anim_tbl-80)          ; 9F4D A2 CF
        stx  rRU+1                           ; 9F4F 86 06
        lda  boss_state                      ; 9F51 AD A1 32             8560 LDA boss_state
        cmp  #$09                            ; 9F54 C9 09                8563 CMPA #$09
        beq  loc_9F5E                        ; 9F56 F0 06                8565 BEQ loc_856B
        ldx  #$04                            ; 9F58 A2 04                8567 LDB #$04
        stx  rB                              ; 9F5A 86 00
        bra  loc_9F62                        ; 9F5C 80 04                8569 BRA loc_856D
loc_9F5E:
        ldx  #$0D                            ; 9F5E A2 0D                856B LDB #$0D
        stx  rB                              ; 9F60 86 00
loc_9F62:
        jsr  start_anim_2sprite              ; 9F62 20 E9 FA             856D JSR start_anim_2sprite
        lda  #$09                            ; 9F65 A9 09                8570 LDA #$09
        ldy  #90                             ; 9F67 A0 5A                8572 STA <<$0A,X
        sta  (rRX),y                         ; 9F69 91 01
        bra  fall_move                       ; 9F6B 80 6E                8574 BRA fall_move
fall_landed:
        ldy  #90                             ; 9F6D A0 5A                8576 LDA <<$0A,X
        lda  (rRX),y                         ; 9F6F B1 01
        bne  tumble_wait                     ; 9F71 D0 20                8578 BNE tumble_wait
        lda  #$20                            ; 9F73 A9 20                857A LDA #$20
        ldy  #89                             ; 9F75 A0 59                857C STA <<9,X
        sta  (rRX),y                         ; 9F77 91 01
        jsr  snd_sfx_05                      ; 9F79 20 A0 F8             857E JSR snd_sfx_05   ; landing sound
        ldy  #82                             ; 9F7C A0 52                8581 INC <<2,X   ; phase 2 = recovering
        lda  (rRX),y                         ; 9F7E B1 01
        inc  a                               ; 9F80 1A
        sta  (rRX),y                         ; 9F81 91 01
        lda  #$08                            ; 9F83 A9 08                8583 LDA #$08
        ldy  #90                             ; 9F85 A0 5A                8585 STA <<$0A,X
        sta  (rRX),y                         ; 9F87 91 01
        ldy  #65                             ; 9F89 A0 41                8587 INC <<-$0F,X   ; landing damage
        lda  (rRX),y                         ; 9F8B B1 01
        inc  a                               ; 9F8D 1A
        sta  (rRX),y                         ; 9F8E 91 01
        jsr  damage_popup                    ; 9F90 20 10 8E             8589 JSR damage_popup
tumble_wait:
        ldy  #65                             ; 9F93 A0 41                858C LDA <<-$0F,X   ; out of energy: die
        lda  (rRX),y                         ; 9F95 B1 01
        cmp  #$04                            ; 9F97 C9 04                858E CMPA #$04
        bne  tumble_anim                     ; 9F99 D0 0E                8590 BNE tumble_anim
        lda  #$01                            ; 9F9B A9 01                8592 LDA #$01
        ldy  #80                             ; 9F9D A0 50                8594 STA ,X
        sta  (rRX),y                         ; 9F9F 91 01
        ldy  #90                             ; 9FA1 A0 5A                8596 CLR <<$0A,X
        cla                                  ; 9FA3 62
        sta  (rRX),y                         ; 9FA4 91 01
        jmp  player_die                      ; 9FA6 4C AD A2             8598 JMP player_die
tumble_anim:
        ldx  #<(spr3140_ix-80)               ; 9FA9 A2 00                859B LDX #spr3140_ix
        stx  rRX                             ; 9FAB 86 01
        ldx  #>(spr3140_ix-80)               ; 9FAD A2 31
        stx  rRX+1                           ; 9FAF 86 02
        jsr  step_anim_1sprite               ; 9FB1 20 CC FC             859E JSR step_anim_1sprite
        ldx  #<(pl_dead-80)                  ; 9FB4 A2 C0                85A1 LDX #pl_dead
        stx  rRX                             ; 9FB6 86 01
        ldx  #>(pl_dead-80)                  ; 9FB8 A2 30
        stx  rRX+1                           ; 9FBA 86 02
        ldy  #89                             ; 9FBC A0 59                85A4 DEC <<9,X
        lda  (rRX),y                         ; 9FBE B1 01
        dec  a                               ; 9FC0 3A
        sta  (rRX),y                         ; 9FC1 91 01
        beq  loc_9FC8                        ; 9FC3 F0 03                85A6 BNE loc_8625
        jmp  loc_A0E7                        ; 9FC5 4C E7 A0
loc_9FC8:
        ldy  #82                             ; 9FC8 A0 52                85A8 LDA <<2,X
        lda  (rRX),y                         ; 9FCA B1 01
        cmp  #$02                            ; 9FCC C9 02                85AA CMPA #$02
        bne  loc_9FD3                        ; 9FCE D0 03                85AC BEQ tumble_recovered
        jmp  tumble_recovered                ; 9FD0 4C 67 A0
loc_9FD3:
        ldy  #90                             ; 9FD3 A0 5A                85AE CLR <<$0A,X
        cla                                  ; 9FD5 62
        sta  (rRX),y                         ; 9FD6 91 01
        jmp  act_fall                        ; 9FD8 4C 2C 9F             85B0 BRA act_fall
fall_move:
        stz  pl_limb_on                      ; 9FDB 9C 40 31             85B2 CLR pl_limb_on
        lda  #$01                            ; 9FDE A9 01                85B5 LDA #$01
        ldy  #83                             ; 9FE0 A0 53                85B7 STA <<3,X
        sta  (rRX),y                         ; 9FE2 91 01
        ldy  #71                             ; 9FE4 A0 47                85B9 LDD <<-$0A,X
        lda  (rRX),y                         ; 9FE6 B1 01
        sta  rB                              ; 9FE8 85 00
        dey                                  ; 9FEA 88
        lda  (rRX),y                         ; 9FEB B1 01
        ldy  #93                             ; 9FED A0 5D                85BB ADDD <<$0C,X
        tax                                  ; 9FEF AA
        clc                                  ; 9FF0 18
        lda  rB                              ; 9FF1 A5 00
        adc  (rRX),y                         ; 9FF3 71 01
        sta  rB                              ; 9FF5 85 00
        txa                                  ; 9FF7 8A
        dey                                  ; 9FF8 88
        adc  (rRX),y                         ; 9FF9 71 01
        ldy  #70                             ; 9FFB A0 46                85BD STD <<-$0A,X
        sta  (rRX),y                         ; 9FFD 91 01
        iny                                  ; 9FFF C8
        tax                                  ; A000 AA
        lda  rB                              ; A001 A5 00
        sta  (rRX),y                         ; A003 91 01
        sax                                  ; A005 22
        clc                                  ; A006 18                   85BF ADDA #$10
        adc  #$10                            ; A007 69 10
        sta  pl_upper_y                      ; A009 8D 26 31             85C1 STD pl_upper_y
        ldx  rB                              ; A00C A6 00
        stx  pl_upper_y+1                    ; A00E 8E 27 31
        ldy  #93                             ; A011 A0 5D                85C4 LDD <<$0C,X
        lda  (rRX),y                         ; A013 B1 01
        sta  rB                              ; A015 85 00
        dey                                  ; A017 88
        lda  (rRX),y                         ; A018 B1 01
        tax                                  ; A01A AA                   85C6 SUBD #$0030
        sec                                  ; A01B 38
        lda  rB                              ; A01C A5 00
        sbc  #<($0030)                       ; A01E E9 30
        sta  rB                              ; A020 85 00
        txa                                  ; A022 8A
        sbc  #>($0030)                       ; A023 E9 00
        ldy  #92                             ; A025 A0 5C                85C9 STD <<$0C,X
        sta  (rRX),y                         ; A027 91 01
        iny                                  ; A029 C8
        lda  rB                              ; A02A A5 00
        sta  (rRX),y                         ; A02C 91 01
        ldy  #84                             ; A02E A0 54                85CB CLR <<4,X
        cla                                  ; A030 62
        sta  (rRX),y                         ; A031 91 01
        ldy  #85                             ; A033 A0 55                85CD CLR <<5,X
        cla                                  ; A035 62
        sta  (rRX),y                         ; A036 91 01
        jsr  find_floor_for_object           ; A038 20 83 BF             85CF JSR find_floor_for_object
        bcc  loc_A063                        ; A03B 90 26                85D2 BCC loc_85E7
        ldy  #91                             ; A03D A0 5B                85D4 LDB <<$0B,X
        tax                                  ; A03F AA
        lda  (rRX),y                         ; A040 B1 01
        sta  rB                              ; A042 85 00
        sax                                  ; A044 22
        ldx  rB                              ; A045 A6 00                85D6 STB ,-S
        phx                                  ; A047 DA
        plx                                  ; A048 FA                   85D8 CMPA ,S+
        stx  rT                              ; A049 86 09
        cmp  rT                              ; A04B C5 09
        beq  loc_A051                        ; A04D F0 02                85DA BHI loc_85E7
        bcs  loc_A063                        ; A04F B0 12
loc_A051:
        ldy  #70                             ; A051 A0 46                85DC STA <<-$0A,X
        sta  (rRX),y                         ; A053 91 01
        clc                                  ; A055 18                   85DE ADDA #$10
        adc  #$10                            ; A056 69 10
        sta  pl_upper_y                      ; A058 8D 26 31             85E0 STA pl_upper_y
        ldy  #90                             ; A05B A0 5A                85E3 CLR <<$0A,X
        cla                                  ; A05D 62
        sta  (rRX),y                         ; A05E 91 01
        jmp  fall_landed                     ; A060 4C 6D 9F             85E5 BRA fall_landed
loc_A063:
        jsr  step_anim_2sprite               ; A063 20 0C FB             85E7 JSR step_anim_2sprite
        rts                                  ; A066 60                   85EA RTS
tumble_recovered:
        ldy  #68                             ; A067 A0 44                85EB LDA <<-$0C,X
        lda  (rRX),y                         ; A069 B1 01
        ldx  #<($0880)                       ; A06B A2 80                85ED LDD #$0880
        stx  rB                              ; A06D 86 00
        lda  #>($0880)                       ; A06F A9 08
        ldy  #72                             ; A071 A0 48                85F0 STD <<-8,X
        sta  (rRX),y                         ; A073 91 01
        iny                                  ; A075 C8
        lda  rB                              ; A076 A5 00
        sta  (rRX),y                         ; A078 91 01
        lda  #$00                            ; A07A A9 00                85F2 LDA #$00
        sta  pl_upper_code                   ; A07C 8D 28 31             85F4 STD pl_upper_code
        ldx  rB                              ; A07F A6 00
        stx  pl_upper_code+1                 ; A081 8E 29 31
        ldy  #77                             ; A084 A0 4D                85F7 LDB <<-3,X
        tax                                  ; A086 AA
        lda  (rRX),y                         ; A087 B1 01
        sta  rB                              ; A089 85 00
        sax                                  ; A08B 22
        beq  loc_A0A8                        ; A08C F0 1A                85F9 BEQ loc_8607
        clc                                  ; A08E 18                   85FB ADDA #$10
        adc  #$10                            ; A08F 69 10
        stz  rB                              ; A091 64 00                85FD LDD #$0800
        lda  #>($0800)                       ; A093 A9 08
        ldy  #72                             ; A095 A0 48                8600 STD <<-8,X
        sta  (rRX),y                         ; A097 91 01
        iny                                  ; A099 C8
        lda  rB                              ; A09A A5 00
        sta  (rRX),y                         ; A09C 91 01
        lda  #$00                            ; A09E A9 00                8602 LDA #$00
        sta  pl_upper_code                   ; A0A0 8D 28 31             8604 STD pl_upper_code
        ldx  rB                              ; A0A3 A6 00
        stx  pl_upper_code+1                 ; A0A5 8E 29 31
loc_A0A8:
        inc  a                               ; A0A8 1A                   8607 INCA
        ldy  #86                             ; A0A9 A0 56                8608 STA <<6,X
        sta  (rRX),y                         ; A0AB 91 01
        stz  rB                              ; A0AD 64 00                860A CLRB
        ldy  #90                             ; A0AF A0 5A                860B STB <<$0A,X
        lda  rB                              ; A0B1 A5 00
        sta  (rRX),y                         ; A0B3 91 01
        ldy  #82                             ; A0B5 A0 52                860D STB <<2,X
        lda  rB                              ; A0B7 A5 00
        sta  (rRX),y                         ; A0B9 91 01
        ldy  #83                             ; A0BB A0 53                860F STB <<3,X
        lda  rB                              ; A0BD A5 00
        sta  (rRX),y                         ; A0BF 91 01
        ldy  #89                             ; A0C1 A0 59                8611 STB <<9,X
        lda  rB                              ; A0C3 A5 00
        sta  (rRX),y                         ; A0C5 91 01
        ldy  #84                             ; A0C7 A0 54                8613 STB <<4,X
        lda  rB                              ; A0C9 A5 00
        sta  (rRX),y                         ; A0CB 91 01
        ldy  #85                             ; A0CD A0 55                8615 STB <<5,X
        lda  rB                              ; A0CF A5 00
        sta  (rRX),y                         ; A0D1 91 01
        ldx  rB                              ; A0D3 A6 00                8617 STB pl_hit_by_shot
        stx  pl_hit_by_shot                  ; A0D5 8E 5D 31
        ldx  rB                              ; A0D8 A6 00                861A STB pl_hit_event
        stx  pl_hit_event                    ; A0DA 8E 32 31
        ldx  rB                              ; A0DD A6 00                861D STB cleared_3034
        stx  cleared_3034                    ; A0DF 8E 34 30
        lda  #$20                            ; A0E2 A9 20                8620 LDA #$20   ; short grace period
        sta  pl_hit_grace                    ; A0E4 8D 58 31             8622 STA pl_hit_grace
loc_A0E7:
        rts                                  ; A0E7 60                   8625 RTS

; ---- player_take_hit: enemy or projectile touched the player (called from $99C6, $9A82,
; $B088, $B265; callers clear pl_action first).
player_take_hit:
        ldx  #<(pl_dead-80)                  ; A0E8 A2 C0                8626 LDX #pl_dead
        stx  rRX                             ; A0EA 86 01
        ldx  #>(pl_dead-80)                  ; A0EC A2 30
        stx  rRX+1                           ; A0EE 86 02
        lda  pl_hit_by_shot                  ; A0F0 AD 5D 31             8629 LDA pl_hit_by_shot
        beq  player_take_hit_check           ; A0F3 F0 1B                862C BEQ player_take_hit_check   ; forced knock-down: fall instead of stagger
        jsr  snd_sfx_14                      ; A0F5 20 71 F9             862E JSR snd_sfx_14
        ldx  #<($0280)                       ; A0F8 A2 80                8631 LDD #$0280
        stx  rB                              ; A0FA 86 00
        lda  #>($0280)                       ; A0FC A9 02
        ldy  #92                             ; A0FE A0 5C                8634 STD <<$0C,X
        sta  (rRX),y                         ; A100 91 01
        iny                                  ; A102 C8
        lda  rB                              ; A103 A5 00
        sta  (rRX),y                         ; A105 91 01
        lda  #$01                            ; A107 A9 01                8636 LDA #$01
        ldy  #82                             ; A109 A0 52                8638 STA <<2,X
        sta  (rRX),y                         ; A10B 91 01
        jmp  fall_start                      ; A10D 4C 42 9F             863A JMP fall_start
player_take_hit_check:
        ldy  #66                             ; A110 A0 42                863D LDA <<-$0E,X
        lda  (rRX),y                         ; A112 B1 01
        beq  loc_A119                        ; A114 F0 03                863F BEQ loc_8644   ; holding an item
        jmp  player_take_hit_item            ; A116 4C A0 AF             8641 JMP player_take_hit_item
loc_A119:
        ldy  #65                             ; A119 A0 41                8644 LDA <<-$0F,X   ; last unit: die
        lda  (rRX),y                         ; A11B B1 01
        cmp  #$03                            ; A11D C9 03                8646 CMPA #$03
        bne  loc_A124                        ; A11F D0 03                8648 LBEQ player_die
        jmp  player_die                      ; A121 4C AD A2
loc_A124:
        ldy  #90                             ; A124 A0 5A                864C LDA <<$0A,X
        lda  (rRX),y                         ; A126 B1 01
        bne  act_hit_stagger                 ; A128 D0 2F                864E BNE act_hit_stagger
        lda  #$10                            ; A12A A9 10                8650 LDA #$10
        ldy  #89                             ; A12C A0 59                8652 STA <<9,X
        sta  (rRX),y                         ; A12E 91 01
        stz  pl_limb_on                      ; A130 9C 40 31             8654 CLR pl_limb_on
        ldx  #<($1F17)                       ; A133 A2 17                8657 LDD #$1F17
        stx  rB                              ; A135 86 00
        lda  #>($1F17)                       ; A137 A9 1F
        ldy  #72                             ; A139 A0 48                865A STA <<-8,X
        sta  (rRX),y                         ; A13B 91 01
        ldx  rB                              ; A13D A6 00                865C STB pl_upper_code
        stx  pl_upper_code                   ; A13F 8E 28 31
        jsr  snd_sfx_0a                      ; A142 20 E2 F8             865F JSR snd_sfx_0a   ; hit sound
        ldy  #65                             ; A145 A0 41                8662 INC <<-$0F,X   ; one damage unit
        lda  (rRX),y                         ; A147 B1 01
        inc  a                               ; A149 1A
        sta  (rRX),y                         ; A14A 91 01
        lda  #$0A                            ; A14C A9 0A                8664 LDA #$0A
        ldy  #90                             ; A14E A0 5A                8666 STA <<$0A,X
        sta  (rRX),y                         ; A150 91 01
        ldy  #83                             ; A152 A0 53                8668 STA <<3,X
        sta  (rRX),y                         ; A154 91 01
        jsr  damage_popup                    ; A156 20 10 8E             866A JSR damage_popup

; ---- action 10: stagger: knocked sideways 3 pixels per frame for 8 frames, then blink
; for 8 frames and recover.
act_hit_stagger:
        ldy  #89                             ; A159 A0 59                866D LDA <<9,X
        lda  (rRX),y                         ; A15B B1 01
        cmp  #$08                            ; A15D C9 08                866F CMPA #$08
        bcs  loc_A164                        ; A15F B0 03                8671 BCS stagger_tick
        jmp  stagger_tick                    ; A161 4C 2F A2
loc_A164:
        ldx  hurry_active                    ; A164 AE 68 30             8673 LDB hurry_active
        stx  rB                              ; A167 86 00
        bne  loc_A172                        ; A169 D0 07                8676 BNE loc_867D
        ldy  #68                             ; A16B A0 44                8678 LDA <<-$0C,X
        lda  (rRX),y                         ; A16D B1 01
        sta  spr33E0_x                       ; A16F 8D E4 33             867A STA spr33E0_x
loc_A172:
        ldy  #81                             ; A172 A0 51                867D LDA <<1,X
        lda  (rRX),y                         ; A174 B1 01
        bne  knock_left                      ; A176 D0 4F                867F BNE knock_left
knock_right:
        stz  rB                              ; A178 64 00                8681 CLRB
        ldy  #77                             ; A17A A0 4D                8682 STB <<-3,X
        lda  rB                              ; A17C A5 00
        sta  (rRX),y                         ; A17E 91 01
        ldy  #81                             ; A180 A0 51                8684 STB <<1,X
        lda  rB                              ; A182 A5 00
        sta  (rRX),y                         ; A184 91 01
        ldy  #69                             ; A186 A0 45                8686 LDD <<-$0C,X
        lda  (rRX),y                         ; A188 B1 01
        sta  rB                              ; A18A 85 00
        dey                                  ; A18C 88
        lda  (rRX),y                         ; A18D B1 01
        sta  camera_target_x                 ; A18F 8D D2 2A             8688 STA <camera_target_x
        cmp  #$E7                            ; A192 C9 E7                868A CMPA #$E7
        beq  loc_A198                        ; A194 F0 02                868C BHI knock_left
        bcs  knock_left                      ; A196 B0 2F
loc_A198:
        tax                                  ; A198 AA                   868E ADDD #$0300
        clc                                  ; A199 18
        lda  rB                              ; A19A A5 00
        adc  #<($0300)                       ; A19C 69 00
        sta  rB                              ; A19E 85 00
        txa                                  ; A1A0 8A
        adc  #>($0300)                       ; A1A1 69 03
        ldy  #68                             ; A1A3 A0 44                8691 STD <<-$0C,X
        sta  (rRX),y                         ; A1A5 91 01
        iny                                  ; A1A7 C8
        tax                                  ; A1A8 AA
        lda  rB                              ; A1A9 A5 00
        sta  (rRX),y                         ; A1AB 91 01
        sax                                  ; A1AD 22
        clc                                  ; A1AE 18                   8693 ADDA #$08
        adc  #$08                            ; A1AF 69 08
        sta  pl_upper_x                      ; A1B1 8D 24 31             8695 STD pl_upper_x
        ldx  rB                              ; A1B4 A6 00
        stx  pl_upper_x+1                    ; A1B6 8E 25 31
        lda  #$80                            ; A1B9 A9 80                8698 LDA #$80
        ldy  #73                             ; A1BB A0 49                869A STA <<-7,X
        sta  (rRX),y                         ; A1BD 91 01
        sta  pl_upper_attr                   ; A1BF 8D 29 31             869C STA pl_upper_attr
        sta  pl_limb_attr                    ; A1C2 8D 49 31             869F STA pl_limb_attr
        bra  loc_A20D                        ; A1C5 80 46                86A2 BRA loc_86C5
knock_left:
        lda  #$02                            ; A1C7 A9 02                86A4 LDA #$02
        ldy  #77                             ; A1C9 A0 4D                86A6 STA <<-3,X
        sta  (rRX),y                         ; A1CB 91 01
        ldy  #81                             ; A1CD A0 51                86A8 STA <<1,X
        sta  (rRX),y                         ; A1CF 91 01
        ldy  #69                             ; A1D1 A0 45                86AA LDD <<-$0C,X
        lda  (rRX),y                         ; A1D3 B1 01
        sta  rB                              ; A1D5 85 00
        dey                                  ; A1D7 88
        lda  (rRX),y                         ; A1D8 B1 01
        sta  camera_target_x                 ; A1DA 8D D2 2A             86AC STA <camera_target_x
        cmp  #$18                            ; A1DD C9 18                86AE CMPA #$18
        bcc  knock_right                     ; A1DF 90 97                86B0 BCS knock_right
        tax                                  ; A1E1 AA                   86B2 SUBD #$0300
        sec                                  ; A1E2 38
        lda  rB                              ; A1E3 A5 00
        sbc  #<($0300)                       ; A1E5 E9 00
        sta  rB                              ; A1E7 85 00
        txa                                  ; A1E9 8A
        sbc  #>($0300)                       ; A1EA E9 03
        ldy  #68                             ; A1EC A0 44                86B5 STD <<-$0C,X
        sta  (rRX),y                         ; A1EE 91 01
        iny                                  ; A1F0 C8
        tax                                  ; A1F1 AA
        lda  rB                              ; A1F2 A5 00
        sta  (rRX),y                         ; A1F4 91 01
        sax                                  ; A1F6 22
        sec                                  ; A1F7 38                   86B7 SUBA #$08
        sbc  #$08                            ; A1F8 E9 08
        sta  pl_upper_x                      ; A1FA 8D 24 31             86B9 STD pl_upper_x
        ldx  rB                              ; A1FD A6 00
        stx  pl_upper_x+1                    ; A1FF 8E 25 31
        cla                                  ; A202 62                   86BC CLRA
        ldy  #73                             ; A203 A0 49                86BD STA <<-7,X
        sta  (rRX),y                         ; A205 91 01
        sta  pl_upper_attr                   ; A207 8D 29 31             86BF STA pl_upper_attr
        sta  pl_limb_attr                    ; A20A 8D 49 31             86C2 STA pl_limb_attr
loc_A20D:
        jsr  find_floor_for_object           ; A20D 20 83 BF             86C5 JSR find_floor_for_object   ; knocked off the floor: tumble
        bcs  stagger_tick                    ; A210 B0 1D                86C8 BCS stagger_tick
        stz  rB                              ; A212 64 00                86CA CLRB
        ldy  #90                             ; A214 A0 5A                86CB STB <<$0A,X
        lda  rB                              ; A216 A5 00
        sta  (rRX),y                         ; A218 91 01
        ldy  #86                             ; A21A A0 56                86CD STB <<6,X
        lda  rB                              ; A21C A5 00
        sta  (rRX),y                         ; A21E 91 01
        ldy  #89                             ; A220 A0 59                86CF STB <<9,X
        lda  rB                              ; A222 A5 00
        sta  (rRX),y                         ; A224 91 01
        ldy  #81                             ; A226 A0 51                86D1 STB <<1,X
        lda  rB                              ; A228 A5 00
        sta  (rRX),y                         ; A22A 91 01
        jmp  act_tumble                      ; A22C 4C 86 9E             86D3 JMP act_tumble
stagger_tick:
        ldy  #89                             ; A22F A0 59                86D6 DEC <<9,X
        lda  (rRX),y                         ; A231 B1 01
        dec  a                               ; A233 3A
        sta  (rRX),y                         ; A234 91 01
        ldy  #89                             ; A236 A0 59                86D8 LDA <<9,X
        lda  (rRX),y                         ; A238 B1 01
        cmp  #$08                            ; A23A C9 08                86DA CMPA #$08
        beq  loc_A240                        ; A23C F0 02                86DC BHI loc_8722
        bcs  loc_A2AC                        ; A23E B0 6C
loc_A240:
        lda  frame_count_lo                  ; A240 AD 20 2A             86DE LDA <frame_count_lo
        and  #$04                            ; A243 29 04                86E0 ANDA #$04
        beq  loc_A257                        ; A245 F0 10                86E2 BEQ loc_86EF
        ldx  #$80                            ; A247 A2 80                86E4 LDB #$80
        stx  rB                              ; A249 86 00
        ldy  #68                             ; A24B A0 44                86E6 LDA <<-$0C,X
        lda  (rRX),y                         ; A24D B1 01
        clc                                  ; A24F 18                   86E8 ADDA #$08
        adc  #$08                            ; A250 69 08
        sta  pl_upper_x                      ; A252 8D 24 31             86EA STA pl_upper_x
        bra  loc_A263                        ; A255 80 0C                86ED BRA loc_86F8
loc_A257:
        stz  rB                              ; A257 64 00                86EF LDB #$00
        ldy  #68                             ; A259 A0 44                86F1 LDA <<-$0C,X
        lda  (rRX),y                         ; A25B B1 01
        sec                                  ; A25D 38                   86F3 SUBA #$08
        sbc  #$08                            ; A25E E9 08
        sta  pl_upper_x                      ; A260 8D 24 31             86F5 STA pl_upper_x
loc_A263:
        ldy  #73                             ; A263 A0 49                86F8 STB <<-7,X
        lda  rB                              ; A265 A5 00
        sta  (rRX),y                         ; A267 91 01
        ldx  rB                              ; A269 A6 00                86FA STB pl_upper_attr
        stx  pl_upper_attr                   ; A26B 8E 29 31
        ldy  #89                             ; A26E A0 59                86FD LDA <<9,X
        lda  (rRX),y                         ; A270 B1 01
        bne  loc_A2AC                        ; A272 D0 38                86FF BNE loc_8722
        ldx  #<($0F07)                       ; A274 A2 07                8701 LDD #$0F07
        stx  rB                              ; A276 86 00
        lda  #>($0F07)                       ; A278 A9 0F
        ldy  #72                             ; A27A A0 48                8704 STA <<-8,X
        sta  (rRX),y                         ; A27C 91 01
        ldx  rB                              ; A27E A6 00                8706 STB pl_upper_code
        stx  pl_upper_code                   ; A280 8E 28 31
        ldy  #68                             ; A283 A0 44                8709 LDA <<-$0C,X
        lda  (rRX),y                         ; A285 B1 01
        sta  pl_upper_x                      ; A287 8D 24 31             870B STA pl_upper_x
        ldy  #86                             ; A28A A0 56                870E STA <<6,X
        sta  (rRX),y                         ; A28C 91 01
        cla                                  ; A28E 62                   8710 CLRA
        ldy  #90                             ; A28F A0 5A                8711 STA <<$0A,X
        sta  (rRX),y                         ; A291 91 01
        ldy  #89                             ; A293 A0 59                8713 STA <<9,X
        sta  (rRX),y                         ; A295 91 01
        ldy  #83                             ; A297 A0 53                8715 STA <<3,X
        sta  (rRX),y                         ; A299 91 01
        ldy  #81                             ; A29B A0 51                8717 STA <<1,X
        sta  (rRX),y                         ; A29D 91 01
        ldy  #84                             ; A29F A0 54                8719 STA <<4,X
        sta  (rRX),y                         ; A2A1 91 01
        ldy  #85                             ; A2A3 A0 55                871B STA <<5,X
        sta  (rRX),y                         ; A2A5 91 01
        lda  #$20                            ; A2A7 A9 20                871D LDA #$20
        sta  pl_hit_grace                    ; A2A9 8D 58 31             871F STA pl_hit_grace
loc_A2AC:
        rts                                  ; A2AC 60                   8722 RTS

; ---- player_die: set round_end_flag = 1 and clear item and contact lock.
player_die:
        stz  rB                              ; A2AD 64 00                8723 LDD #$0100
        lda  #>($0100)                       ; A2AF A9 01
        sta  round_end_flag                  ; A2B1 8D C2 2A             8726 STA <round_end_flag
        lda  boss_round                      ; A2B4 AD 98 2A             8728 LDA <boss_round
        cmp  #$02                            ; A2B7 C9 02                872A CMPA #$02
        bne  loc_A2C0                        ; A2B9 D0 05                872C BNE loc_8730
        ldx  rB                              ; A2BB A6 00                872E STB <boss_round   ; defeated-boss state reset
        stx  boss_round                      ; A2BD 8E 98 2A
loc_A2C0:
        ldx  rB                              ; A2C0 A6 00                8730 STB item_on
        stx  item_on                         ; A2C2 8E 60 31
        ldx  rB                              ; A2C5 A6 00                8733 STB contact_lock
        stx  contact_lock                    ; A2C7 8E 32 30
        rts                                  ; A2CA 60                   8736 RTS

; ---- item held: types 2 and 3 use the normal action table; type 1 is carried as a weapon
; with its own action table player_state_alt_tbl.
player_step_with_item:
        lda  item_type                       ; A2CB AD 75 31             8737 LDA item_type
        cmp  #$02                            ; A2CE C9 02                873A CMPA #$02
        beq  item_mode_shoot                 ; A2D0 F0 06                873C BEQ item_mode_shoot
        cmp  #$03                            ; A2D2 C9 03                873E CMPA #$03
        beq  item_mode_orbit                 ; A2D4 F0 0A                8740 BEQ item_mode_orbit
        bra  item_mode_carry                 ; A2D6 80 10                8742 BRA item_mode_carry
item_mode_shoot:
        lda  #$02                            ; A2D8 A9 02                8744 LDA #$02
        sta  item_mode                       ; A2DA 8D 63 31             8746 STA item_mode
        jmp  player_step                     ; A2DD 4C AA 93             8749 JMP player_step
item_mode_orbit:
        lda  #$03                            ; A2E0 A9 03                874C LDA #$03
        sta  item_mode                       ; A2E2 8D 63 31             874E STA item_mode
        jmp  player_step                     ; A2E5 4C AA 93             8751 JMP player_step
item_mode_carry:
        stz  pl_limb_on                      ; A2E8 9C 40 31             8754 CLR pl_limb_on
        ldx  #<(pl_dead-80)                  ; A2EB A2 C0                8757 LDX #pl_dead
        stx  rRX                             ; A2ED 86 01
        ldx  #>(pl_dead-80)                  ; A2EF A2 30
        stx  rRX+1                           ; A2F1 86 02
        lda  #$01                            ; A2F3 A9 01                875A LDA #$01
        sta  item_on                         ; A2F5 8D 60 31             875C STA item_on
        ldy  #70                             ; A2F8 A0 46                875F LDA <<-$0A,X
        lda  (rRX),y                         ; A2FA B1 01
        cmp  item_y                          ; A2FC CD 66 31             8761 CMPA item_y
        bne  loc_A30D                        ; A2FF D0 0C                8764 BNE loc_876E
        ldy  #83                             ; A301 A0 53                8766 LDA <<3,X
        lda  (rRX),y                         ; A303 B1 01
        bne  loc_A30D                        ; A305 D0 06                8768 BNE loc_876E
        ldy  #78                             ; A307 A0 4E                876A LDA <<-2,X   ; lagging item position still valid
        lda  (rRX),y                         ; A309 B1 01
        bne  loc_A351                        ; A30B D0 44                876C BNE loc_8798
loc_A30D:
        ldy  #77                             ; A30D A0 4D                876E LDA <<-3,X
        lda  (rRX),y                         ; A30F B1 01
        bne  item_follow_left                ; A311 D0 21                8770 BNE item_follow_left
item_follow_right:
        ldy  #68                             ; A313 A0 44                8772 LDA <<-$0C,X
        lda  (rRX),y                         ; A315 B1 01
        sec                                  ; A317 38                   8774 SUBA #$10
        sbc  #$10                            ; A318 E9 10
        sta  item_x                          ; A31A 8D 64 31             8776 STA item_x
        ldy  #70                             ; A31D A0 46                8779 LDA <<-$0A,X
        lda  (rRX),y                         ; A31F B1 01
        sta  item_y                          ; A321 8D 66 31             877B STA item_y
        ldx  #<($0480)                       ; A324 A2 80                877E LDD #$0480
        stx  rB                              ; A326 86 00
        lda  #>($0480)                       ; A328 A9 04
        sta  item_code                       ; A32A 8D 68 31             8781 STD item_code
        ldx  rB                              ; A32D A6 00
        stx  item_code+1                     ; A32F 8E 69 31
        bra  loc_A351                        ; A332 80 1D                8784 BRA loc_8798
item_follow_left:
        ldy  #68                             ; A334 A0 44                8786 LDA <<-$0C,X
        lda  (rRX),y                         ; A336 B1 01
        clc                                  ; A338 18                   8788 ADDA #$10
        adc  #$10                            ; A339 69 10
        sta  item_x                          ; A33B 8D 64 31             878A STA item_x
        ldy  #70                             ; A33E A0 46                878D LDA <<-$0A,X
        lda  (rRX),y                         ; A340 B1 01
        sta  item_y                          ; A342 8D 66 31             878F STA item_y
        stz  rB                              ; A345 64 00                8792 LDD #$0400
        lda  #>($0400)                       ; A347 A9 04
        sta  item_code                       ; A349 8D 68 31             8795 STD item_code
        ldx  rB                              ; A34C A6 00
        stx  item_code+1                     ; A34E 8E 69 31
loc_A351:
        jsr  item_action_dispatch            ; A351 20 A8 A3             8798 JSR item_action_dispatch

; ---- item_blink: in the last $20 units of pl_item_timer flash the item every 4th frame.
item_blink:
        lda  item_type                       ; A354 AD 75 31             879B LDA item_type
        ldx  item_attr                       ; A357 AE 69 31             879E LDB item_attr
        stx  rB                              ; A35A 86 00
        ldx  item_attr                       ; A35C AE 69 31             87A1 LDB item_attr   ; same load twice
        stx  rB                              ; A35F 86 00
        lda  rB                              ; A361 A5 00                87A4 ANDB #$80
        and  #$80                            ; A363 29 80
        sta  rB                              ; A365 85 00
        lda  rB                              ; A367 A5 00                87A6 ORB #$00   ; ORB #0 has no effect
        ora  #$00                            ; A369 09 00
        sta  rB                              ; A36B 85 00
        ldx  rB                              ; A36D A6 00                87A8 STB item_attr
        stx  item_attr                       ; A36F 8E 69 31
        ldy  #66                             ; A372 A0 42                87AB LDA <<-$0E,X
        lda  (rRX),y                         ; A374 B1 01
        cmp  #$20                            ; A376 C9 20                87AD CMPA #$20
        beq  loc_A37C                        ; A378 F0 02                87AF BHI loc_87C7
        bcs  loc_A3A7                        ; A37A B0 2B
loc_A37C:
        ldx  frame_count_lo                  ; A37C AE 20 2A             87B1 LDB <frame_count_lo
        stx  rB                              ; A37F 86 00
        lda  rB                              ; A381 A5 00                87B3 ANDB #$03
        and  #$03                            ; A383 29 03
        sta  rB                              ; A385 85 00
        bne  loc_A3A7                        ; A387 D0 1E                87B5 BNE loc_87C7
        lda  item_type                       ; A389 AD 75 31             87B7 LDA item_type
        ldx  item_attr                       ; A38C AE 69 31             87BA LDB item_attr
        stx  rB                              ; A38F 86 00
        ldx  item_attr                       ; A391 AE 69 31             87BD LDB item_attr
        stx  rB                              ; A394 86 00
        lda  rB                              ; A396 A5 00                87C0 ANDB #$80
        and  #$80                            ; A398 29 80
        sta  rB                              ; A39A 85 00
        lda  rB                              ; A39C A5 00                87C2 ORB #$02
        ora  #$02                            ; A39E 09 02
        sta  rB                              ; A3A0 85 00
        ldx  rB                              ; A3A2 A6 00                87C4 STB item_attr
        stx  item_attr                       ; A3A4 8E 69 31
loc_A3A7:
        rts                                  ; A3A7 60                   87C7 RTS

; ---- item_action_dispatch: latch newly pressed controls and dispatch pl_action via player_state_alt_tbl.
; The states mirror player_state_tbl.
item_action_dispatch:
        ldy  #90                             ; A3A8 A0 5A                87C8 LDA <<$0A,X
        lda  (rRX),y                         ; A3AA B1 01
        bne  loc_A3D2                        ; A3AC D0 24                87CA BNE loc_87DA
        stz  rB                              ; A3AE 64 00                87CC LDD #$0300
        lda  #>($0300)                       ; A3B0 A9 03
        ldy  #92                             ; A3B2 A0 5C                87CF STD <<$0C,X
        sta  (rRX),y                         ; A3B4 91 01
        iny                                  ; A3B6 C8
        lda  rB                              ; A3B7 A5 00
        sta  (rRX),y                         ; A3B9 91 01
        ldx  #<($0580)                       ; A3BB A2 80                87D1 LDD #$0580
        stx  rB                              ; A3BD 86 00
        lda  #>($0580)                       ; A3BF A9 05
        ldy  #94                             ; A3C1 A0 5E                87D4 STD <<$0E,X
        sta  (rRX),y                         ; A3C3 91 01
        iny                                  ; A3C5 C8
        lda  rB                              ; A3C6 A5 00
        sta  (rRX),y                         ; A3C8 91 01
        ldy  #70                             ; A3CA A0 46                87D6 LDA <<-$0A,X
        lda  (rRX),y                         ; A3CC B1 01
        ldy  #91                             ; A3CE A0 5B                87D8 STA <<$0B,X
        sta  (rRX),y                         ; A3D0 91 01
loc_A3D2:
        ldx  #$01                            ; A3D2 A2 01                87DA LDB #$01
        stx  rB                              ; A3D4 86 00
        lda  ctrl_play_old                   ; A3D6 AD 39 2A             87DC LDA <ctrl_play_old
        eor  #$FF                            ; A3D9 49 FF                87DE COMA
        and  ctrl_play                       ; A3DB 2D 38 2A             87DF ANDA <ctrl_play
        bit  #$01                            ; A3DE 89 01                87E1 BITA #$01
        beq  loc_A3EA                        ; A3E0 F0 08                87E3 BEQ loc_87E7
        ldy  #86                             ; A3E2 A0 56                87E5 STB <<6,X
        tax                                  ; A3E4 AA
        lda  rB                              ; A3E5 A5 00
        sta  (rRX),y                         ; A3E7 91 01
        sax                                  ; A3E9 22
loc_A3EA:
        bit  #$02                            ; A3EA 89 02                87E7 BITA #$02
        beq  loc_A3F6                        ; A3EC F0 08                87E9 BEQ loc_87ED
        ldy  #86                             ; A3EE A0 56                87EB STB <<6,X
        tax                                  ; A3F0 AA
        lda  rB                              ; A3F1 A5 00
        sta  (rRX),y                         ; A3F3 91 01
        sax                                  ; A3F5 22
loc_A3F6:
        bit  #$20                            ; A3F6 89 20                87ED BITA #$20
        beq  loc_A406                        ; A3F8 F0 0C                87EF BEQ loc_87F5
        ldx  #$01                            ; A3FA A2 01                87F1 LDB #$01
        stx  rB                              ; A3FC 86 00
        ldy  #84                             ; A3FE A0 54                87F3 STB <<4,X
        tax                                  ; A400 AA
        lda  rB                              ; A401 A5 00
        sta  (rRX),y                         ; A403 91 01
        sax                                  ; A405 22
loc_A406:
        bit  #$10                            ; A406 89 10                87F5 BITA #$10
        beq  loc_A410                        ; A408 F0 06                87F7 BEQ loc_87FB
        ldy  #85                             ; A40A A0 55                87F9 STB <<5,X
        lda  rB                              ; A40C A5 00
        sta  (rRX),y                         ; A40E 91 01
loc_A410:
        ldx  #<(player_state_alt_tbl-80)     ; A410 A2 6C                87FB LDU #player_state_alt_tbl
        stx  rRU                             ; A412 86 05
        ldx  #>(player_state_alt_tbl-80)     ; A414 A2 CF
        stx  rRU+1                           ; A416 86 06
        ldy  #90                             ; A418 A0 5A                87FE LDA <<$0A,X
        lda  (rRX),y                         ; A41A B1 01
        asl  a                               ; A41C 0A                   8800 LSLA
        clc                                  ; A41D 18                   8801 JMP [A,U]
        adc  #80                             ; A41E 69 50
        tay                                  ; A420 A8
        lda  (rRU),y                         ; A421 B1 05
        sta  rJ+1                            ; A423 85 0C
        iny                                  ; A425 C8
        lda  (rRU),y                         ; A426 B1 05
        sta  rJ                              ; A428 85 0B
        jmp  (rJ+$2000)                      ; A42A 6C 0B 20
itm_idle_walk:
        lda  ctrl_play                       ; A42D AD 38 2A             8803 LDA <ctrl_play
        bit  #$04                            ; A430 89 04                8805 BITA #$04
        bne  itm_try_floor_up                ; A432 D0 39                8807 BNE itm_try_floor_up
        bit  #$08                            ; A434 89 08                8809 BITA #$08
        bne  itm_try_floor_down              ; A436 D0 43                880B BNE itm_try_floor_down
        lda  ctrl_play                       ; A438 AD 38 2A             880D LDA <ctrl_play
        bit  #$01                            ; A43B 89 01                880F BITA #$01
        beq  loc_A442                        ; A43D F0 03                8811 LBNE itm_walk_left
        jmp  itm_walk_left                   ; A43F 4C F7 A7
loc_A442:
        bit  #$02                            ; A442 89 02                8815 BITA #$02
        beq  loc_A449                        ; A444 F0 03                8817 LBNE itm_walk_right
        jmp  itm_walk_right                  ; A446 4C 63 A7
loc_A449:
        ldy  #84                             ; A449 A0 54                881B LDA <<4,X
        lda  (rRX),y                         ; A44B B1 01
        beq  loc_A452                        ; A44D F0 03                881D LBNE itm_jump
        jmp  itm_jump                        ; A44F 4C F8 A8
loc_A452:
        ldy  #85                             ; A452 A0 55                8821 LDA <<5,X
        lda  (rRX),y                         ; A454 B1 01
        beq  loc_A45B                        ; A456 F0 03                8823 LBNE itm_swing
        jmp  itm_swing                       ; A458 4C EE AB
loc_A45B:
        ldy  #68                             ; A45B A0 44                8827 LDA <<-$0C,X
        lda  (rRX),y                         ; A45D B1 01
        sta  pl_upper_x                      ; A45F 8D 24 31             8829 STA pl_upper_x
        ldy  #70                             ; A462 A0 46                882C LDA <<-$0A,X
        lda  (rRX),y                         ; A464 B1 01
        clc                                  ; A466 18                   882E ADDA #$10
        adc  #$10                            ; A467 69 10
        sta  pl_upper_y                      ; A469 8D 26 31             8830 STA pl_upper_y
        rts                                  ; A46C 60                   8833 RTS
itm_try_floor_up:
        ldy  #91                             ; A46D A0 5B                8834 LDB <<$0B,X
        lda  (rRX),y                         ; A46F B1 01
        sta  rB                              ; A471 85 00
        ldx  rB                              ; A473 A6 00                8836 CMPB #$A0
        cpx  #$A0                            ; A475 E0 A0
        bne  itm_floor_up                    ; A477 D0 31                8838 BNE itm_floor_up
        bra  loc_A4A2                        ; A479 80 27                883A BRA loc_8853
itm_try_floor_down:
        ldy  #91                             ; A47B A0 5B                883C LDB <<$0B,X
        lda  (rRX),y                         ; A47D B1 01
        sta  rB                              ; A47F 85 00
        ldx  rB                              ; A481 A6 00                883E CMPB #$20
        cpx  #$20                            ; A483 E0 20
        beq  loc_A48A                        ; A485 F0 03                8840 LBNE itm_floor_down
        jmp  itm_floor_down                  ; A487 4C DC A5
loc_A48A:
        ldy  #90                             ; A48A A0 5A                8844 CLR <<$0A,X
        cla                                  ; A48C 62
        sta  (rRX),y                         ; A48D 91 01
        ldy  #84                             ; A48F A0 54                8846 LDA <<4,X
        lda  (rRX),y                         ; A491 B1 01
        beq  loc_A498                        ; A493 F0 03                8848 LBNE itm_jump
        jmp  itm_jump                        ; A495 4C F8 A8
loc_A498:
        ldy  #85                             ; A498 A0 55                884C LDA <<5,X
        lda  (rRX),y                         ; A49A B1 01
        beq  loc_A4A1                        ; A49C F0 03                884E LBNE itm_swing
        jmp  itm_swing                       ; A49E 4C EE AB
loc_A4A1:
        rts                                  ; A4A1 60                   8852 RTS
loc_A4A2:
        ldy  #90                             ; A4A2 A0 5A                8853 CLR <<$0A,X
        cla                                  ; A4A4 62
        sta  (rRX),y                         ; A4A5 91 01
        jmp  itm_jump                        ; A4A7 4C F8 A8             8855 JMP itm_jump
itm_floor_up:
        ldy  #90                             ; A4AA A0 5A                8858 LDA <<$0A,X
        lda  (rRX),y                         ; A4AC B1 01
        bne  loc_A4D2                        ; A4AE D0 22                885A BNE loc_8873
        stz  pl_limb_on                      ; A4B0 9C 40 31             885C CLR pl_limb_on
        ldx  #<($0A02)                       ; A4B3 A2 02                885F LDD #$0A02
        stx  rB                              ; A4B5 86 00
        lda  #>($0A02)                       ; A4B7 A9 0A
        ldy  #72                             ; A4B9 A0 48                8862 STA <<-8,X
        sta  (rRX),y                         ; A4BB 91 01
        ldx  rB                              ; A4BD A6 00                8864 STB pl_upper_code
        stx  pl_upper_code                   ; A4BF 8E 28 31
        ldx  rB                              ; A4C2 A6 00                8867 STB pl_upper_on
        stx  pl_upper_on                     ; A4C4 8E 20 31
        lda  #$04                            ; A4C7 A9 04                886A LDA #$04
        sta  item_code                       ; A4C9 8D 68 31             886C STA item_code
        lda  #$01                            ; A4CC A9 01                886F LDA #$01
        ldy  #90                             ; A4CE A0 5A                8871 STA <<$0A,X
        sta  (rRX),y                         ; A4D0 91 01
loc_A4D2:
        lda  #$01                            ; A4D2 A9 01                8873 LDA #$01
        ldy  #83                             ; A4D4 A0 53                8875 STA <<3,X
        sta  (rRX),y                         ; A4D6 91 01
        ldy  #70                             ; A4D8 A0 46                8877 LDA <<-$0A,X
        lda  (rRX),y                         ; A4DA B1 01
        cmp  #$F0                            ; A4DC C9 F0                8879 CMPA #$F0
        bcc  itm_floor_up_move               ; A4DE 90 26                887B BCS itm_floor_up_move
        ldy  #95                             ; A4E0 A0 5F                887D LDD <<$0E,X
        lda  (rRX),y                         ; A4E2 B1 01
        sta  rB                              ; A4E4 85 00
        dey                                  ; A4E6 88
        lda  (rRX),y                         ; A4E7 B1 01
        tax                                  ; A4E9 AA                   887F SUBD #$0038
        sec                                  ; A4EA 38
        lda  rB                              ; A4EB A5 00
        sbc  #<($0038)                       ; A4ED E9 38
        sta  rB                              ; A4EF 85 00
        txa                                  ; A4F1 8A
        sbc  #>($0038)                       ; A4F2 E9 00
        ldy  #94                             ; A4F4 A0 5E                8882 STD <<$0E,X
        sta  (rRX),y                         ; A4F6 91 01
        iny                                  ; A4F8 C8
        lda  rB                              ; A4F9 A5 00
        sta  (rRX),y                         ; A4FB 91 01
        ldy  #94                             ; A4FD A0 5E                8884 LDA <<$0E,X
        lda  (rRX),y                         ; A4FF B1 01
        bmi  itm_floor_up_move               ; A501 30 03                8886 LBPL loc_88DD
        jmp  loc_A5D2                        ; A503 4C D2 A5
itm_floor_up_move:
        ldy  #71                             ; A506 A0 47                888A LDD <<-$0A,X
        lda  (rRX),y                         ; A508 B1 01
        sta  rB                              ; A50A 85 00
        dey                                  ; A50C 88
        lda  (rRX),y                         ; A50D B1 01
        ldy  #95                             ; A50F A0 5F                888C ADDD <<$0E,X
        tax                                  ; A511 AA
        clc                                  ; A512 18
        lda  rB                              ; A513 A5 00
        adc  (rRX),y                         ; A515 71 01
        sta  rB                              ; A517 85 00
        txa                                  ; A519 8A
        dey                                  ; A51A 88
        adc  (rRX),y                         ; A51B 71 01
        ldy  #70                             ; A51D A0 46                888E STD <<-$0A,X
        sta  (rRX),y                         ; A51F 91 01
        iny                                  ; A521 C8
        tax                                  ; A522 AA
        lda  rB                              ; A523 A5 00
        sta  (rRX),y                         ; A525 91 01
        sax                                  ; A527 22
        sta  item_y                          ; A528 8D 66 31             8890 STD item_y
        ldx  rB                              ; A52B A6 00
        stx  item_y+1                        ; A52D 8E 67 31
        clc                                  ; A530 18                   8893 ADDA #$10
        adc  #$10                            ; A531 69 10
        sta  pl_upper_y                      ; A533 8D 26 31             8895 STD pl_upper_y
        ldx  rB                              ; A536 A6 00
        stx  pl_upper_y+1                    ; A538 8E 27 31
        ldy  #95                             ; A53B A0 5F                8898 LDD <<$0E,X
        lda  (rRX),y                         ; A53D B1 01
        sta  rB                              ; A53F 85 00
        dey                                  ; A541 88
        lda  (rRX),y                         ; A542 B1 01
        tax                                  ; A544 AA                   889A SUBD #$0038
        sec                                  ; A545 38
        lda  rB                              ; A546 A5 00
        sbc  #<($0038)                       ; A548 E9 38
        sta  rB                              ; A54A 85 00
        txa                                  ; A54C 8A
        sbc  #>($0038)                       ; A54D E9 00
        ldy  #94                             ; A54F A0 5E                889D STD <<$0E,X
        sta  (rRX),y                         ; A551 91 01
        iny                                  ; A553 C8
        lda  rB                              ; A554 A5 00
        sta  (rRX),y                         ; A556 91 01
        ldy  #94                             ; A558 A0 5E                889F LDA <<$0E,X
        lda  (rRX),y                         ; A55A B1 01
        bpl  loc_A5D2                        ; A55C 10 74                88A1 LBPL loc_88DD
        jsr  find_floor_for_object           ; A55E 20 83 BF             88A5 JSR find_floor_for_object
        bcc  loc_A5D2                        ; A561 90 6F                88A8 LBCC loc_88DD
        stz  rB                              ; A563 64 00                88AC CLRB
        ldy  #84                             ; A565 A0 54                88AD STB <<4,X
        tax                                  ; A567 AA
        lda  rB                              ; A568 A5 00
        sta  (rRX),y                         ; A56A 91 01
        sax                                  ; A56C 22
        ldy  #83                             ; A56D A0 53                88AF STB <<3,X
        tax                                  ; A56F AA
        lda  rB                              ; A570 A5 00
        sta  (rRX),y                         ; A572 91 01
        sax                                  ; A574 22
        ldy  #82                             ; A575 A0 52                88B1 LDB <<2,X
        tax                                  ; A577 AA
        lda  (rRX),y                         ; A578 B1 01
        sta  rB                              ; A57A 85 00
        sax                                  ; A57C 22
        bne  loc_A597                        ; A57D D0 18                88B3 BNE loc_88BF
        ldy  #85                             ; A57F A0 55                88B5 LDB <<5,X
        tax                                  ; A581 AA
        lda  (rRX),y                         ; A582 B1 01
        sta  rB                              ; A584 85 00
        sax                                  ; A586 22
        beq  loc_A597                        ; A587 F0 0E                88B7 BEQ loc_88BF
        ldx  #$02                            ; A589 A2 02                88B9 LDB #$02
        stx  rB                              ; A58B 86 00
        ldy  #85                             ; A58D A0 55                88BB STB <<5,X
        tax                                  ; A58F AA
        lda  rB                              ; A590 A5 00
        sta  (rRX),y                         ; A592 91 01
        sax                                  ; A594 22
        bra  loc_A5B1                        ; A595 80 1A                88BD BRA loc_88C6
loc_A597:
        stz  rB                              ; A597 64 00                88BF CLRB
        ldy  #90                             ; A599 A0 5A                88C0 STB <<$0A,X
        tax                                  ; A59B AA
        lda  rB                              ; A59C A5 00
        sta  (rRX),y                         ; A59E 91 01
        sax                                  ; A5A0 22
        ldy  #82                             ; A5A1 A0 52                88C2 STB <<2,X
        tax                                  ; A5A3 AA
        lda  rB                              ; A5A4 A5 00
        sta  (rRX),y                         ; A5A6 91 01
        sax                                  ; A5A8 22
        ldy  #85                             ; A5A9 A0 55                88C4 STB <<5,X
        tax                                  ; A5AB AA
        lda  rB                              ; A5AC A5 00
        sta  (rRX),y                         ; A5AE 91 01
        sax                                  ; A5B0 22
loc_A5B1:
        ldy  #70                             ; A5B1 A0 46                88C6 STA <<-$0A,X
        sta  (rRX),y                         ; A5B3 91 01
        sta  item_y                          ; A5B5 8D 66 31             88C8 STA item_y
        clc                                  ; A5B8 18                   88CB ADDA #$10
        adc  #$10                            ; A5B9 69 10
        sta  pl_upper_y                      ; A5BB 8D 26 31             88CD STA pl_upper_y
        ldx  #<($0901)                       ; A5BE A2 01                88D0 LDD #$0901
        stx  rB                              ; A5C0 86 00
        lda  #>($0901)                       ; A5C2 A9 09
        ldy  #72                             ; A5C4 A0 48                88D3 STA <<-8,X
        sta  (rRX),y                         ; A5C6 91 01
        ldx  rB                              ; A5C8 A6 00                88D5 STB pl_upper_code
        stx  pl_upper_code                   ; A5CA 8E 28 31
        lda  #$04                            ; A5CD A9 04                88D8 LDA #$04
        sta  item_code                       ; A5CF 8D 68 31             88DA STA item_code
loc_A5D2:
        ldy  #85                             ; A5D2 A0 55                88DD LDA <<5,X
        lda  (rRX),y                         ; A5D4 B1 01
        beq  loc_A5DB                        ; A5D6 F0 03                88DF LBNE itm_jump_attack
        jmp  itm_jump_attack                 ; A5D8 4C 45 AA
loc_A5DB:
        rts                                  ; A5DB 60                   88E3 RTS
itm_floor_down:
        ldy  #83                             ; A5DC A0 53                88E4 LDA <<3,X
        lda  (rRX),y                         ; A5DE B1 01
        bne  itm_floor_down_move             ; A5E0 D0 2F                88E6 BNE itm_floor_down_move
        stz  pl_limb_on                      ; A5E2 9C 40 31             88E8 CLR pl_limb_on
        lda  #$02                            ; A5E5 A9 02                88EB LDA #$02
        ldy  #90                             ; A5E7 A0 5A                88ED STA <<$0A,X
        sta  (rRX),y                         ; A5E9 91 01
        stz  rB                              ; A5EB 64 00                88EF LDD #$0100
        lda  #>($0100)                       ; A5ED A9 01
        ldy  #92                             ; A5EF A0 5C                88F2 STD <<$0C,X
        sta  (rRX),y                         ; A5F1 91 01
        iny                                  ; A5F3 C8
        lda  rB                              ; A5F4 A5 00
        sta  (rRX),y                         ; A5F6 91 01
        ldx  #<($0A02)                       ; A5F8 A2 02                88F4 LDD #$0A02
        stx  rB                              ; A5FA 86 00
        lda  #>($0A02)                       ; A5FC A9 0A
        ldy  #72                             ; A5FE A0 48                88F7 STA <<-8,X
        sta  (rRX),y                         ; A600 91 01
        ldx  rB                              ; A602 A6 00                88F9 STB pl_upper_code
        stx  pl_upper_code                   ; A604 8E 28 31
        ldx  rB                              ; A607 A6 00                88FC STB pl_upper_on
        stx  pl_upper_on                     ; A609 8E 20 31
        lda  #$04                            ; A60C A9 04                88FF LDA #$04
        sta  item_code                       ; A60E 8D 68 31             8901 STA item_code
itm_floor_down_move:
        lda  #$01                            ; A611 A9 01                8904 LDA #$01
        ldy  #83                             ; A613 A0 53                8906 STA <<3,X
        sta  (rRX),y                         ; A615 91 01
        ldy  #71                             ; A617 A0 47                8908 LDD <<-$0A,X
        lda  (rRX),y                         ; A619 B1 01
        sta  rB                              ; A61B 85 00
        dey                                  ; A61D 88
        lda  (rRX),y                         ; A61E B1 01
        ldy  #93                             ; A620 A0 5D                890A ADDD <<$0C,X
        tax                                  ; A622 AA
        clc                                  ; A623 18
        lda  rB                              ; A624 A5 00
        adc  (rRX),y                         ; A626 71 01
        sta  rB                              ; A628 85 00
        txa                                  ; A62A 8A
        dey                                  ; A62B 88
        adc  (rRX),y                         ; A62C 71 01
        ldy  #70                             ; A62E A0 46                890C STD <<-$0A,X
        sta  (rRX),y                         ; A630 91 01
        iny                                  ; A632 C8
        tax                                  ; A633 AA
        lda  rB                              ; A634 A5 00
        sta  (rRX),y                         ; A636 91 01
        sax                                  ; A638 22
        sta  item_y                          ; A639 8D 66 31             890E STD item_y
        ldx  rB                              ; A63C A6 00
        stx  item_y+1                        ; A63E 8E 67 31
        clc                                  ; A641 18                   8911 ADDA #$10
        adc  #$10                            ; A642 69 10
        sta  pl_upper_y                      ; A644 8D 26 31             8913 STD pl_upper_y
        ldx  rB                              ; A647 A6 00
        stx  pl_upper_y+1                    ; A649 8E 27 31
        ldy  #93                             ; A64C A0 5D                8916 LDD <<$0C,X
        lda  (rRX),y                         ; A64E B1 01
        sta  rB                              ; A650 85 00
        dey                                  ; A652 88
        lda  (rRX),y                         ; A653 B1 01
        tax                                  ; A655 AA                   8918 SUBD #$0030
        sec                                  ; A656 38
        lda  rB                              ; A657 A5 00
        sbc  #<($0030)                       ; A659 E9 30
        sta  rB                              ; A65B 85 00
        txa                                  ; A65D 8A
        sbc  #>($0030)                       ; A65E E9 00
        ldy  #92                             ; A660 A0 5C                891B STD <<$0C,X
        sta  (rRX),y                         ; A662 91 01
        iny                                  ; A664 C8
        lda  rB                              ; A665 A5 00
        sta  (rRX),y                         ; A667 91 01
        ldy  #92                             ; A669 A0 5C                891D LDA <<$0C,X
        lda  (rRX),y                         ; A66B B1 01
        bmi  loc_A6D0                        ; A66D 30 61                891F BMI loc_8957
        ldy  #91                             ; A66F A0 5B                8921 LDA <<$0B,X
        lda  (rRX),y                         ; A671 B1 01
        sec                                  ; A673 38                   8923 SUBA #$08
        sbc  #$08                            ; A674 E9 08
        ldy  #70                             ; A676 A0 46                8925 CMPA <<-$0A,X
        cmp  (rRX),y                         ; A678 D1 01
        beq  loc_A67E                        ; A67A F0 02                8927 LBHI loc_8957
        bcs  loc_A6D0                        ; A67C B0 52
loc_A67E:
        lda  ctrl_play                       ; A67E AD 38 2A             892B LDA <ctrl_play
        bit  #$08                            ; A681 89 08                892D BITA #$08
        beq  loc_A688                        ; A683 F0 03                892F BNE loc_89A1
        jmp  loc_A762                        ; A685 4C 62 A7
loc_A688:
        ldy  #91                             ; A688 A0 5B                8931 LDA <<$0B,X
        lda  (rRX),y                         ; A68A B1 01
        ldy  #70                             ; A68C A0 46                8933 STA <<-$0A,X
        sta  (rRX),y                         ; A68E 91 01
        sta  item_y                          ; A690 8D 66 31             8935 STA item_y
        clc                                  ; A693 18                   8938 ADDA #$10
        adc  #$10                            ; A694 69 10
        sta  pl_upper_y                      ; A696 8D 26 31             893A STA pl_upper_y
        ldx  #<($0901)                       ; A699 A2 01                893D LDD #$0901
        stx  rB                              ; A69B 86 00
        lda  #>($0901)                       ; A69D A9 09
        ldy  #72                             ; A69F A0 48                8940 STA <<-8,X
        sta  (rRX),y                         ; A6A1 91 01
        ldx  rB                              ; A6A3 A6 00                8942 STB pl_upper_code
        stx  pl_upper_code                   ; A6A5 8E 28 31
        lda  #$04                            ; A6A8 A9 04                8945 LDA #$04
        sta  item_code                       ; A6AA 8D 68 31             8947 STA item_code
        stz  rB                              ; A6AD 64 00                894A CLRB
        ldy  #84                             ; A6AF A0 54                894B STB <<4,X
        lda  rB                              ; A6B1 A5 00
        sta  (rRX),y                         ; A6B3 91 01
        ldy  #83                             ; A6B5 A0 53                894D STB <<3,X
        lda  rB                              ; A6B7 A5 00
        sta  (rRX),y                         ; A6B9 91 01
        stz  rB                              ; A6BB 64 00                894F CLRB
        ldy  #90                             ; A6BD A0 5A                8950 STB <<$0A,X
        lda  rB                              ; A6BF A5 00
        sta  (rRX),y                         ; A6C1 91 01
        ldy  #82                             ; A6C3 A0 52                8952 STB <<2,X
        lda  rB                              ; A6C5 A5 00
        sta  (rRX),y                         ; A6C7 91 01
        ldy  #85                             ; A6C9 A0 55                8954 STB <<5,X
        lda  rB                              ; A6CB A5 00
        sta  (rRX),y                         ; A6CD 91 01
        rts                                  ; A6CF 60                   8956 RTS
loc_A6D0:
        ldy  #91                             ; A6D0 A0 5B                8957 LDA <<$0B,X
        lda  (rRX),y                         ; A6D2 B1 01
        sec                                  ; A6D4 38                   8959 SUBA #$0D
        sbc  #$0D                            ; A6D5 E9 0D
        ldy  #70                             ; A6D7 A0 46                895B CMPA <<-$0A,X
        cmp  (rRX),y                         ; A6D9 D1 01
        bcc  loc_A759                        ; A6DB 90 7C                895D LBCS loc_899B
        jsr  find_floor_for_object           ; A6DD 20 83 BF             8961 JSR find_floor_for_object
        bcc  loc_A759                        ; A6E0 90 77                8964 LBCC loc_899B
        stz  rB                              ; A6E2 64 00                8968 CLRB
        ldy  #84                             ; A6E4 A0 54                8969 STB <<4,X
        tax                                  ; A6E6 AA
        lda  rB                              ; A6E7 A5 00
        sta  (rRX),y                         ; A6E9 91 01
        sax                                  ; A6EB 22
        ldy  #83                             ; A6EC A0 53                896B STB <<3,X
        tax                                  ; A6EE AA
        lda  rB                              ; A6EF A5 00
        sta  (rRX),y                         ; A6F1 91 01
        sax                                  ; A6F3 22
        ldy  #82                             ; A6F4 A0 52                896D LDB <<2,X
        tax                                  ; A6F6 AA
        lda  (rRX),y                         ; A6F7 B1 01
        sta  rB                              ; A6F9 85 00
        sax                                  ; A6FB 22
        bne  loc_A716                        ; A6FC D0 18                896F BNE loc_897B
        ldy  #85                             ; A6FE A0 55                8971 LDB <<5,X
        tax                                  ; A700 AA
        lda  (rRX),y                         ; A701 B1 01
        sta  rB                              ; A703 85 00
        sax                                  ; A705 22
        beq  loc_A716                        ; A706 F0 0E                8973 BEQ loc_897B
        ldx  #$02                            ; A708 A2 02                8975 LDB #$02
        stx  rB                              ; A70A 86 00
        ldy  #85                             ; A70C A0 55                8977 STB <<5,X
        tax                                  ; A70E AA
        lda  rB                              ; A70F A5 00
        sta  (rRX),y                         ; A711 91 01
        sax                                  ; A713 22
        bra  loc_A738                        ; A714 80 22                8979 BRA loc_8984
loc_A716:
        stz  rB                              ; A716 64 00                897B CLRB
        ldy  #90                             ; A718 A0 5A                897C STB <<$0A,X
        tax                                  ; A71A AA
        lda  rB                              ; A71B A5 00
        sta  (rRX),y                         ; A71D 91 01
        sax                                  ; A71F 22
        ldy  #82                             ; A720 A0 52                897E STB <<2,X
        tax                                  ; A722 AA
        lda  rB                              ; A723 A5 00
        sta  (rRX),y                         ; A725 91 01
        sax                                  ; A727 22
        ldy  #85                             ; A728 A0 55                8980 STB <<5,X
        tax                                  ; A72A AA
        lda  rB                              ; A72B A5 00
        sta  (rRX),y                         ; A72D 91 01
        sax                                  ; A72F 22
        ldy  #88                             ; A730 A0 58                8982 STB <<8,X
        tax                                  ; A732 AA
        lda  rB                              ; A733 A5 00
        sta  (rRX),y                         ; A735 91 01
        sax                                  ; A737 22
loc_A738:
        ldy  #70                             ; A738 A0 46                8984 STA <<-$0A,X
        sta  (rRX),y                         ; A73A 91 01
        sta  item_y                          ; A73C 8D 66 31             8986 STA item_y
        clc                                  ; A73F 18                   8989 ADDA #$10
        adc  #$10                            ; A740 69 10
        sta  pl_upper_y                      ; A742 8D 26 31             898B STA pl_upper_y
        ldx  #<($0901)                       ; A745 A2 01                898E LDD #$0901
        stx  rB                              ; A747 86 00
        lda  #>($0901)                       ; A749 A9 09
        ldy  #72                             ; A74B A0 48                8991 STA <<-8,X
        sta  (rRX),y                         ; A74D 91 01
        ldx  rB                              ; A74F A6 00                8993 STB pl_upper_code
        stx  pl_upper_code                   ; A751 8E 28 31
        lda  #$04                            ; A754 A9 04                8996 LDA #$04
        sta  item_code                       ; A756 8D 68 31             8998 STA item_code
loc_A759:
        ldy  #85                             ; A759 A0 55                899B LDA <<5,X
        lda  (rRX),y                         ; A75B B1 01
        beq  loc_A762                        ; A75D F0 03                899D LBNE itm_jump_attack
        jmp  itm_jump_attack                 ; A75F 4C 45 AA
loc_A762:
        rts                                  ; A762 60                   89A1 RTS

; ---- carried item trails behind the player; pl_walk_start freezes it for up to $10 pixels.
itm_walk_right:
        ldy  #90                             ; A763 A0 5A                89A2 LDA <<$0A,X
        lda  (rRX),y                         ; A765 B1 01
        bne  itm_walk_right_move             ; A767 D0 15                89A4 BNE itm_walk_right_move
        lda  #$80                            ; A769 A9 80                89A6 LDA #$80
        sta  item_attr                       ; A76B 8D 69 31             89A8 STA item_attr
        ldy  #70                             ; A76E A0 46                89AB LDA <<-$0A,X
        lda  (rRX),y                         ; A770 B1 01
        clc                                  ; A772 18                   89AD ADDA #$10
        adc  #$10                            ; A773 69 10
        sta  pl_upper_y                      ; A775 8D 26 31             89AF STA pl_upper_y
        lda  #$04                            ; A778 A9 04                89B2 LDA #$04
        ldy  #90                             ; A77A A0 5A                89B4 STA <<$0A,X
        sta  (rRX),y                         ; A77C 91 01
itm_walk_right_move:
        ldy  #77                             ; A77E A0 4D                89B6 CLR <<-3,X
        cla                                  ; A780 62
        sta  (rRX),y                         ; A781 91 01
        ldy  #69                             ; A783 A0 45                89B8 LDD <<-$0C,X
        lda  (rRX),y                         ; A785 B1 01
        sta  rB                              ; A787 85 00
        dey                                  ; A789 88
        lda  (rRX),y                         ; A78A B1 01
        sta  camera_target_x                 ; A78C 8D D2 2A             89BA STA <camera_target_x
        cmp  #$E7                            ; A78F C9 E7                89BC CMPA #$E7
        beq  loc_A798                        ; A791 F0 05                89BE LBHI itm_walk_floor_check
        bcc  loc_A798                        ; A793 90 03
        jmp  itm_walk_floor_check            ; A795 4C 97 A8
loc_A798:
        tax                                  ; A798 AA                   89C2 ADDD pl_item_walk_speed
        clc                                  ; A799 18
        lda  rB                              ; A79A A5 00
        adc  pl_item_walk_speed+1            ; A79C 6D 79 31
        sta  rB                              ; A79F 85 00
        txa                                  ; A7A1 8A
        adc  pl_item_walk_speed              ; A7A2 6D 78 31
        ldy  #68                             ; A7A5 A0 44                89C5 STD <<-$0C,X
        sta  (rRX),y                         ; A7A7 91 01
        iny                                  ; A7A9 C8
        tax                                  ; A7AA AA
        lda  rB                              ; A7AB A5 00
        sta  (rRX),y                         ; A7AD 91 01
        sax                                  ; A7AF 22
        sta  pl_upper_x                      ; A7B0 8D 24 31             89C7 STD pl_upper_x
        ldx  rB                              ; A7B3 A6 00
        stx  pl_upper_x+1                    ; A7B5 8E 25 31
        ldy  #86                             ; A7B8 A0 56                89CA LDA <<6,X
        lda  (rRX),y                         ; A7BA B1 01
        beq  loc_A7C8                        ; A7BC F0 0A                89CC BEQ loc_89D2
        ldy  #78                             ; A7BE A0 4E                89CE INC <<-2,X
        lda  (rRX),y                         ; A7C0 B1 01
        inc  a                               ; A7C2 1A
        sta  (rRX),y                         ; A7C3 91 01
        jmp  loc_A880                        ; A7C5 4C 80 A8             89D0 BRA loc_8A36
loc_A7C8:
        ldy  #78                             ; A7C8 A0 4E                89D2 LDA <<-2,X
        lda  (rRX),y                         ; A7CA B1 01
        beq  loc_A7E5                        ; A7CC F0 17                89D4 BEQ loc_89E3
        ldy  #68                             ; A7CE A0 44                89D6 LDA <<-$0C,X
        lda  (rRX),y                         ; A7D0 B1 01
        sec                                  ; A7D2 38                   89D8 SUBA item_x
        sbc  item_x                          ; A7D3 ED 64 31
        clc                                  ; A7D6 18                   89DB ADDA #$10
        adc  #$10                            ; A7D7 69 10
        cmp  #$20                            ; A7D9 C9 20                89DD CMPA #$20
        bcs  loc_A7E0                        ; A7DB B0 03                89DF BCS loc_8A36
        jmp  loc_A880                        ; A7DD 4C 80 A8
loc_A7E0:
        ldy  #78                             ; A7E0 A0 4E                89E1 CLR <<-2,X
        cla                                  ; A7E2 62
        sta  (rRX),y                         ; A7E3 91 01
loc_A7E5:
        ldy  #68                             ; A7E5 A0 44                89E3 LDA <<-$0C,X
        lda  (rRX),y                         ; A7E7 B1 01
        sec                                  ; A7E9 38                   89E5 SUBA #$10
        sbc  #$10                            ; A7EA E9 10
        sta  item_x                          ; A7EC 8D 64 31             89E7 STD item_x
        ldx  rB                              ; A7EF A6 00
        stx  item_x+1                        ; A7F1 8E 65 31
        jmp  loc_A880                        ; A7F4 4C 80 A8             89EA BRA loc_8A36
itm_walk_left:
        ldy  #90                             ; A7F7 A0 5A                89EC LDA <<$0A,X
        lda  (rRX),y                         ; A7F9 B1 01
        bne  itm_walk_left_move              ; A7FB D0 15                89EE BNE itm_walk_left_move
        lda  #$00                            ; A7FD A9 00                89F0 LDA #$00
        sta  item_attr                       ; A7FF 8D 69 31             89F2 STA item_attr
        ldy  #70                             ; A802 A0 46                89F5 LDA <<-$0A,X
        lda  (rRX),y                         ; A804 B1 01
        clc                                  ; A806 18                   89F7 ADDA #$10
        adc  #$10                            ; A807 69 10
        sta  pl_upper_y                      ; A809 8D 26 31             89F9 STA pl_upper_y
        lda  #$05                            ; A80C A9 05                89FC LDA #$05
        ldy  #90                             ; A80E A0 5A                89FE STA <<$0A,X
        sta  (rRX),y                         ; A810 91 01
itm_walk_left_move:
        lda  #$02                            ; A812 A9 02                8A00 LDA #$02
        ldy  #77                             ; A814 A0 4D                8A02 STA <<-3,X
        sta  (rRX),y                         ; A816 91 01
        ldy  #69                             ; A818 A0 45                8A04 LDD <<-$0C,X
        dey                                  ; A81A 88
        lda  (rRX),y                         ; A81B B1 01
        sta  camera_target_x                 ; A81D 8D D2 2A             8A06 STA <camera_target_x
        cmp  #$18                            ; A820 C9 18                8A08 CMPA #$18
        bcc  itm_walk_floor_check            ; A822 90 73                8A0A BCS itm_walk_floor_check
        ldy  #69                             ; A824 A0 45                8A0C LDD <<-$0C,X
        lda  (rRX),y                         ; A826 B1 01
        sta  rB                              ; A828 85 00
        dey                                  ; A82A 88
        lda  (rRX),y                         ; A82B B1 01
        tax                                  ; A82D AA                   8A0E SUBD pl_item_walk_speed
        sec                                  ; A82E 38
        lda  rB                              ; A82F A5 00
        sbc  pl_item_walk_speed+1            ; A831 ED 79 31
        sta  rB                              ; A834 85 00
        txa                                  ; A836 8A
        sbc  pl_item_walk_speed              ; A837 ED 78 31
        ldy  #68                             ; A83A A0 44                8A11 STD <<-$0C,X
        sta  (rRX),y                         ; A83C 91 01
        iny                                  ; A83E C8
        tax                                  ; A83F AA
        lda  rB                              ; A840 A5 00
        sta  (rRX),y                         ; A842 91 01
        sax                                  ; A844 22
        sta  pl_upper_x                      ; A845 8D 24 31             8A13 STD pl_upper_x
        ldx  rB                              ; A848 A6 00
        stx  pl_upper_x+1                    ; A84A 8E 25 31
        ldy  #86                             ; A84D A0 56                8A16 LDA <<6,X
        lda  (rRX),y                         ; A84F B1 01
        beq  loc_A85C                        ; A851 F0 09                8A18 BEQ loc_8A1E
        ldy  #78                             ; A853 A0 4E                8A1A INC <<-2,X
        lda  (rRX),y                         ; A855 B1 01
        inc  a                               ; A857 1A
        sta  (rRX),y                         ; A858 91 01
        bra  loc_A880                        ; A85A 80 24                8A1C BRA loc_8A36
loc_A85C:
        ldy  #78                             ; A85C A0 4E                8A1E LDA <<-2,X
        lda  (rRX),y                         ; A85E B1 01
        beq  loc_A876                        ; A860 F0 14                8A20 BEQ loc_8A2F
        lda  item_x                          ; A862 AD 64 31             8A22 LDA item_x
        ldy  #68                             ; A865 A0 44                8A25 SUBA <<-$0C,X
        sec                                  ; A867 38
        sbc  (rRX),y                         ; A868 F1 01
        clc                                  ; A86A 18                   8A27 ADDA #$10
        adc  #$10                            ; A86B 69 10
        cmp  #$20                            ; A86D C9 20                8A29 CMPA #$20
        bcc  loc_A880                        ; A86F 90 0F                8A2B BCS loc_8A36
        ldy  #78                             ; A871 A0 4E                8A2D CLR <<-2,X
        cla                                  ; A873 62
        sta  (rRX),y                         ; A874 91 01
loc_A876:
        ldy  #68                             ; A876 A0 44                8A2F LDA <<-$0C,X
        lda  (rRX),y                         ; A878 B1 01
        clc                                  ; A87A 18                   8A31 ADDA #$10
        adc  #$10                            ; A87B 69 10
        sta  item_x                          ; A87D 8D 64 31             8A33 STA item_x
loc_A880:
        ldy  #86                             ; A880 A0 56                8A36 LDA <<6,X
        lda  (rRX),y                         ; A882 B1 01
        beq  itm_walk_floor_check            ; A884 F0 11                8A38 BEQ itm_walk_floor_check
        ldx  #<(player_anim_tbl-80)          ; A886 A2 82                8A3A LDU #player_anim_tbl
        stx  rRU                             ; A888 86 05
        ldx  #>(player_anim_tbl-80)          ; A88A A2 CF
        stx  rRU+1                           ; A88C 86 06
        ldy  #77                             ; A88E A0 4D                8A3D LDB <<-3,X
        lda  (rRX),y                         ; A890 B1 01
        sta  rB                              ; A892 85 00
        jsr  start_anim_2sprite              ; A894 20 E9 FA             8A3F JSR start_anim_2sprite
itm_walk_floor_check:
        ldy  #83                             ; A897 A0 53                8A42 LDA <<3,X
        lda  (rRX),y                         ; A899 B1 01
        bne  loc_A8B8                        ; A89B D0 1B                8A44 BNE loc_8A58
        lda  #$04                            ; A89D A9 04                8A46 LDA #$04
        sta  item_code                       ; A89F 8D 68 31             8A48 STA item_code
        jsr  find_floor_for_object           ; A8A2 20 83 BF             8A4B JSR find_floor_for_object
        bcs  loc_A8BD                        ; A8A5 B0 16                8A4E BCS loc_8A5D
        stz  rB                              ; A8A7 64 00                8A50 CLRB
        ldy  #90                             ; A8A9 A0 5A                8A51 STB <<$0A,X
        lda  rB                              ; A8AB A5 00
        sta  (rRX),y                         ; A8AD 91 01
        ldy  #86                             ; A8AF A0 56                8A53 STB <<6,X
        lda  rB                              ; A8B1 A5 00
        sta  (rRX),y                         ; A8B3 91 01
        jmp  itm_tumble                      ; A8B5 4C D9 AC             8A55 JMP itm_tumble
loc_A8B8:
        lda  #$04                            ; A8B8 A9 04                8A58 LDA #$04
        sta  item_code                       ; A8BA 8D 68 31             8A5A STA item_code
loc_A8BD:
        ldy  #84                             ; A8BD A0 54                8A5D LDA <<4,X
        lda  (rRX),y                         ; A8BF B1 01
        bne  loc_A8CC                        ; A8C1 D0 09                8A5F BNE loc_8A68
        ldy  #85                             ; A8C3 A0 55                8A61 LDA <<5,X
        lda  (rRX),y                         ; A8C5 B1 01
        bne  loc_A8CC                        ; A8C7 D0 03                8A63 BNE loc_8A68
        jsr  step_anim_2sprite               ; A8C9 20 0C FB             8A65 JSR step_anim_2sprite
loc_A8CC:
        ldy  #84                             ; A8CC A0 54                8A68 LDA <<4,X
        lda  (rRX),y                         ; A8CE B1 01
        bne  loc_A91C                        ; A8D0 D0 4A                8A6A BNE loc_8A9C
        ldy  #85                             ; A8D2 A0 55                8A6C LDA <<5,X
        lda  (rRX),y                         ; A8D4 B1 01
        cmp  #$02                            ; A8D6 C9 02                8A6E CMPA #$02
        beq  loc_A91C                        ; A8D8 F0 42                8A70 BEQ loc_8A9C
        stz  rB                              ; A8DA 64 00                8A72 CLRB
        ldy  #90                             ; A8DC A0 5A                8A73 STB <<$0A,X
        lda  rB                              ; A8DE A5 00
        sta  (rRX),y                         ; A8E0 91 01
        ldy  #83                             ; A8E2 A0 53                8A75 STB <<3,X
        lda  rB                              ; A8E4 A5 00
        sta  (rRX),y                         ; A8E6 91 01
        ldy  #86                             ; A8E8 A0 56                8A77 STB <<6,X
        lda  rB                              ; A8EA A5 00
        sta  (rRX),y                         ; A8EC 91 01
        ldy  #85                             ; A8EE A0 55                8A79 LDA <<5,X
        lda  (rRX),y                         ; A8F0 B1 01
        beq  loc_A8F7                        ; A8F2 F0 03                8A7B LBNE itm_swing
        jmp  itm_swing                       ; A8F4 4C EE AB
loc_A8F7:
        rts                                  ; A8F7 60                   8A7F RTS
itm_jump:
        ldy  #90                             ; A8F8 A0 5A                8A80 LDA <<$0A,X
        lda  (rRX),y                         ; A8FA B1 01
        cmp  #$03                            ; A8FC C9 03                8A82 CMPA #$03
        beq  loc_A91C                        ; A8FE F0 1C                8A84 BEQ loc_8A9C
        ldy  #90                             ; A900 A0 5A                8A86 LDA <<$0A,X
        lda  (rRX),y                         ; A902 B1 01
        cmp  #$04                            ; A904 C9 04                8A88 CMPA #$04
        bne  loc_A90B                        ; A906 D0 03                8A8A LBEQ itm_walk_right_move
        jmp  itm_walk_right_move             ; A908 4C 7E A7
loc_A90B:
        cmp  #$05                            ; A90B C9 05                8A8E CMPA #$05
        bne  loc_A912                        ; A90D D0 03                8A90 LBEQ itm_walk_left_move
        jmp  itm_walk_left_move              ; A90F 4C 12 A8
loc_A912:
        cmp  #$07                            ; A912 C9 07                8A94 CMPA #$07
        beq  loc_A91C                        ; A914 F0 06                8A96 BEQ loc_8A9C
        lda  #$03                            ; A916 A9 03                8A98 LDA #$03
        ldy  #90                             ; A918 A0 5A                8A9A STA <<$0A,X
        sta  (rRX),y                         ; A91A 91 01
loc_A91C:
        ldy  #83                             ; A91C A0 53                8A9C LDA <<3,X
        lda  (rRX),y                         ; A91E B1 01
        bne  loc_A936                        ; A920 D0 14                8A9E BNE loc_8AAD
        ldx  #<($0A02)                       ; A922 A2 02                8AA0 LDD #$0A02
        stx  rB                              ; A924 86 00
        lda  #>($0A02)                       ; A926 A9 0A
        ldy  #72                             ; A928 A0 48                8AA3 STA <<-8,X
        sta  (rRX),y                         ; A92A 91 01
        ldx  rB                              ; A92C A6 00                8AA5 STB pl_upper_code
        stx  pl_upper_code                   ; A92E 8E 28 31
        lda  #$04                            ; A931 A9 04                8AA8 LDA #$04
        sta  item_code                       ; A933 8D 68 31             8AAA STA item_code
loc_A936:
        lda  #$01                            ; A936 A9 01                8AAD LDA #$01
        ldy  #83                             ; A938 A0 53                8AAF STA <<3,X
        sta  (rRX),y                         ; A93A 91 01
        ldy  #70                             ; A93C A0 46                8AB1 LDA <<-$0A,X
        lda  (rRX),y                         ; A93E B1 01
        cmp  #$F0                            ; A940 C9 F0                8AB3 CMPA #$F0
        bcc  loc_A96A                        ; A942 90 26                8AB5 BCS loc_8AC4
        ldy  #93                             ; A944 A0 5D                8AB7 LDD <<$0C,X
        lda  (rRX),y                         ; A946 B1 01
        sta  rB                              ; A948 85 00
        dey                                  ; A94A 88
        lda  (rRX),y                         ; A94B B1 01
        tax                                  ; A94D AA                   8AB9 SUBD #$0038
        sec                                  ; A94E 38
        lda  rB                              ; A94F A5 00
        sbc  #<($0038)                       ; A951 E9 38
        sta  rB                              ; A953 85 00
        txa                                  ; A955 8A
        sbc  #>($0038)                       ; A956 E9 00
        ldy  #92                             ; A958 A0 5C                8ABC STD <<$0C,X
        sta  (rRX),y                         ; A95A 91 01
        iny                                  ; A95C C8
        lda  rB                              ; A95D A5 00
        sta  (rRX),y                         ; A95F 91 01
        ldy  #92                             ; A961 A0 5C                8ABE LDA <<$0C,X
        lda  (rRX),y                         ; A963 B1 01
        bmi  loc_A96A                        ; A965 30 03                8AC0 LBPL loc_88DD
        jmp  loc_A5D2                        ; A967 4C D2 A5
loc_A96A:
        ldy  #71                             ; A96A A0 47                8AC4 LDD <<-$0A,X
        lda  (rRX),y                         ; A96C B1 01
        sta  rB                              ; A96E 85 00
        dey                                  ; A970 88
        lda  (rRX),y                         ; A971 B1 01
        ldy  #93                             ; A973 A0 5D                8AC6 ADDD <<$0C,X
        tax                                  ; A975 AA
        clc                                  ; A976 18
        lda  rB                              ; A977 A5 00
        adc  (rRX),y                         ; A979 71 01
        sta  rB                              ; A97B 85 00
        txa                                  ; A97D 8A
        dey                                  ; A97E 88
        adc  (rRX),y                         ; A97F 71 01
        ldy  #70                             ; A981 A0 46                8AC8 STD <<-$0A,X
        sta  (rRX),y                         ; A983 91 01
        iny                                  ; A985 C8
        tax                                  ; A986 AA
        lda  rB                              ; A987 A5 00
        sta  (rRX),y                         ; A989 91 01
        sax                                  ; A98B 22
        sta  item_y                          ; A98C 8D 66 31             8ACA STD item_y
        ldx  rB                              ; A98F A6 00
        stx  item_y+1                        ; A991 8E 67 31
        clc                                  ; A994 18                   8ACD ADDA #$10
        adc  #$10                            ; A995 69 10
        sta  pl_upper_y                      ; A997 8D 26 31             8ACF STD pl_upper_y
        ldx  rB                              ; A99A A6 00
        stx  pl_upper_y+1                    ; A99C 8E 27 31
        ldy  #93                             ; A99F A0 5D                8AD2 LDD <<$0C,X
        lda  (rRX),y                         ; A9A1 B1 01
        sta  rB                              ; A9A3 85 00
        dey                                  ; A9A5 88
        lda  (rRX),y                         ; A9A6 B1 01
        tax                                  ; A9A8 AA                   8AD4 SUBD #$0028
        sec                                  ; A9A9 38
        lda  rB                              ; A9AA A5 00
        sbc  #<($0028)                       ; A9AC E9 28
        sta  rB                              ; A9AE 85 00
        txa                                  ; A9B0 8A
        sbc  #>($0028)                       ; A9B1 E9 00
        ldy  #92                             ; A9B3 A0 5C                8AD7 STD <<$0C,X
        sta  (rRX),y                         ; A9B5 91 01
        iny                                  ; A9B7 C8
        lda  rB                              ; A9B8 A5 00
        sta  (rRX),y                         ; A9BA 91 01
        ldy  #92                             ; A9BC A0 5C                8AD9 LDA <<$0C,X
        lda  (rRX),y                         ; A9BE B1 01
        bpl  loc_AA3E                        ; A9C0 10 7C                8ADB BPL loc_8B15
        jsr  find_floor_for_object           ; A9C2 20 83 BF             8ADD JSR find_floor_for_object
        bcc  loc_AA3E                        ; A9C5 90 77                8AE0 BCC loc_8B15
        stz  rB                              ; A9C7 64 00                8AE2 CLRB
        ldy  #83                             ; A9C9 A0 53                8AE3 STB <<3,X
        tax                                  ; A9CB AA
        lda  rB                              ; A9CC A5 00
        sta  (rRX),y                         ; A9CE 91 01
        sax                                  ; A9D0 22
        ldy  #84                             ; A9D1 A0 54                8AE5 STB <<4,X
        tax                                  ; A9D3 AA
        lda  rB                              ; A9D4 A5 00
        sta  (rRX),y                         ; A9D6 91 01
        sax                                  ; A9D8 22
        ldy  #82                             ; A9D9 A0 52                8AE7 LDB <<2,X
        tax                                  ; A9DB AA
        lda  (rRX),y                         ; A9DC B1 01
        sta  rB                              ; A9DE 85 00
        sax                                  ; A9E0 22
        bne  loc_A9FB                        ; A9E1 D0 18                8AE9 BNE loc_8AF5
        ldy  #85                             ; A9E3 A0 55                8AEB LDB <<5,X
        tax                                  ; A9E5 AA
        lda  (rRX),y                         ; A9E6 B1 01
        sta  rB                              ; A9E8 85 00
        sax                                  ; A9EA 22
        beq  loc_A9FB                        ; A9EB F0 0E                8AED BEQ loc_8AF5
        ldx  #$02                            ; A9ED A2 02                8AEF LDB #$02
        stx  rB                              ; A9EF 86 00
        ldy  #85                             ; A9F1 A0 55                8AF1 STB <<5,X
        tax                                  ; A9F3 AA
        lda  rB                              ; A9F4 A5 00
        sta  (rRX),y                         ; A9F6 91 01
        sax                                  ; A9F8 22
        bra  loc_AA1D                        ; A9F9 80 22                8AF3 BRA loc_8AFE
loc_A9FB:
        stz  rB                              ; A9FB 64 00                8AF5 CLRB
        ldy  #90                             ; A9FD A0 5A                8AF6 STB <<$0A,X
        tax                                  ; A9FF AA
        lda  rB                              ; AA00 A5 00
        sta  (rRX),y                         ; AA02 91 01
        sax                                  ; AA04 22
        ldy  #82                             ; AA05 A0 52                8AF8 STB <<2,X
        tax                                  ; AA07 AA
        lda  rB                              ; AA08 A5 00
        sta  (rRX),y                         ; AA0A 91 01
        sax                                  ; AA0C 22
        ldy  #85                             ; AA0D A0 55                8AFA STB <<5,X
        tax                                  ; AA0F AA
        lda  rB                              ; AA10 A5 00
        sta  (rRX),y                         ; AA12 91 01
        sax                                  ; AA14 22
        ldy  #88                             ; AA15 A0 58                8AFC STB <<8,X
        tax                                  ; AA17 AA
        lda  rB                              ; AA18 A5 00
        sta  (rRX),y                         ; AA1A 91 01
        sax                                  ; AA1C 22
loc_AA1D:
        ldy  #70                             ; AA1D A0 46                8AFE STA <<-$0A,X
        sta  (rRX),y                         ; AA1F 91 01
        sta  item_y                          ; AA21 8D 66 31             8B00 STA item_y
        clc                                  ; AA24 18                   8B03 ADDA #$10
        adc  #$10                            ; AA25 69 10
        sta  pl_upper_y                      ; AA27 8D 26 31             8B05 STA pl_upper_y
        ldx  #<($0901)                       ; AA2A A2 01                8B08 LDD #$0901
        stx  rB                              ; AA2C 86 00
        lda  #>($0901)                       ; AA2E A9 09
        ldy  #72                             ; AA30 A0 48                8B0B STA <<-8,X
        sta  (rRX),y                         ; AA32 91 01
        ldx  rB                              ; AA34 A6 00                8B0D STB pl_upper_code
        stx  pl_upper_code                   ; AA36 8E 28 31
        lda  #$04                            ; AA39 A9 04                8B10 LDA #$04
        sta  item_code                       ; AA3B 8D 68 31             8B12 STA item_code
loc_AA3E:
        ldy  #85                             ; AA3E A0 55                8B15 LDA <<5,X
        lda  (rRX),y                         ; AA40 B1 01
        bne  itm_jump_attack                 ; AA42 D0 01                8B17 BNE itm_jump_attack
        rts                                  ; AA44 60                   8B19 RTS

; ---- weapon swing while airborne (timer $19), one per jump.
itm_jump_attack:
        ldy  #82                             ; AA45 A0 52                8B1A LDA <<2,X
        lda  (rRX),y                         ; AA47 B1 01
        beq  loc_AA4E                        ; AA49 F0 03                8B1C LBNE loc_8C33
        jmp  loc_ABED                        ; AA4B 4C ED AB
loc_AA4E:
        ldy  #89                             ; AA4E A0 59                8B20 LDA <<9,X
        lda  (rRX),y                         ; AA50 B1 01
        bne  loc_AA5D                        ; AA52 D0 09                8B22 BNE loc_8B2B
        lda  #$19                            ; AA54 A9 19                8B24 LDA #$19
        ldy  #89                             ; AA56 A0 59                8B26 STA <<9,X
        sta  (rRX),y                         ; AA58 91 01
        jsr  snd_sfx_0e                      ; AA5A 20 24 F9             8B28 JSR snd_sfx_0e   ; swing sound
loc_AA5D:
        ldy  #89                             ; AA5D A0 59                8B2B DEC <<9,X
        lda  (rRX),y                         ; AA5F B1 01
        dec  a                               ; AA61 3A
        sta  (rRX),y                         ; AA62 91 01
        ldy  #89                             ; AA64 A0 59                8B2D LDA <<9,X
        lda  (rRX),y                         ; AA66 B1 01
        cmp  #$16                            ; AA68 C9 16                8B2F CMPA #$16
        bcc  loc_AAB7                        ; AA6A 90 4B                8B31 BLS loc_8B66
        beq  loc_AAB7                        ; AA6C F0 49
        ldy  #70                             ; AA6E A0 46                8B33 LDA <<-$0A,X
        lda  (rRX),y                         ; AA70 B1 01
        clc                                  ; AA72 18                   8B35 ADDA #$10
        adc  #$10                            ; AA73 69 10
        sta  pl_upper_y                      ; AA75 8D 26 31             8B37 STA pl_upper_y
        sta  item_y                          ; AA78 8D 66 31             8B3A STA item_y
        ldx  #<($0A02)                       ; AA7B A2 02                8B3D LDD #$0A02
        stx  rB                              ; AA7D 86 00
        lda  #>($0A02)                       ; AA7F A9 0A
        ldy  #72                             ; AA81 A0 48                8B40 STA <<-8,X
        sta  (rRX),y                         ; AA83 91 01
        ldx  rB                              ; AA85 A6 00                8B42 STB pl_upper_code
        stx  pl_upper_code                   ; AA87 8E 28 31
        lda  #$04                            ; AA8A A9 04                8B45 LDA #$04
        sta  item_code                       ; AA8C 8D 68 31             8B47 STA item_code
        lda  #$02                            ; AA8F A9 02                8B4A LDA #$02
        sta  attack_source                   ; AA91 8D 55 31             8B4C STA attack_source
        jsr  attack_test_foot                ; AA94 20 93 8A             8B4F JSR attack_test_foot   ; hit test with the item sprite
        ldy  #68                             ; AA97 A0 44                8B52 LDA <<-$0C,X
        lda  (rRX),y                         ; AA99 B1 01
        ldy  #77                             ; AA9B A0 4D                8B54 LDB <<-3,X
        tax                                  ; AA9D AA
        lda  (rRX),y                         ; AA9E B1 01
        sta  rB                              ; AAA0 85 00
        sax                                  ; AAA2 22
        bne  loc_AAAE                        ; AAA3 D0 09                8B56 BNE loc_8B5F
        clc                                  ; AAA5 18                   8B58 ADDA #$10
        adc  #$10                            ; AAA6 69 10
        sta  item_x                          ; AAA8 8D 64 31             8B5A STA item_x
        jmp  loc_AB5B                        ; AAAB 4C 5B AB             8B5D BRA loc_8BD7
loc_AAAE:
        sec                                  ; AAAE 38                   8B5F SUBA #$10
        sbc  #$10                            ; AAAF E9 10
        sta  item_x                          ; AAB1 8D 64 31             8B61 STA item_x
        jmp  loc_AB5B                        ; AAB4 4C 5B AB             8B64 BRA loc_8BD7
loc_AAB7:
        ldy  #89                             ; AAB7 A0 59                8B66 LDA <<9,X
        lda  (rRX),y                         ; AAB9 B1 01
        cmp  #$13                            ; AABB C9 13                8B68 CMPA #$13
        bcc  loc_AAEC                        ; AABD 90 2D                8B6A BLS loc_8B8B
        beq  loc_AAEC                        ; AABF F0 2B
        ldy  #68                             ; AAC1 A0 44                8B6C LDA <<-$0C,X
        lda  (rRX),y                         ; AAC3 B1 01
        sta  item_x                          ; AAC5 8D 64 31             8B6E STA item_x
        ldy  #70                             ; AAC8 A0 46                8B71 LDA <<-$0A,X
        lda  (rRX),y                         ; AACA B1 01
        clc                                  ; AACC 18                   8B73 ADDA #$20
        adc  #$20                            ; AACD 69 20
        sta  item_y                          ; AACF 8D 66 31             8B75 STA item_y
        ldx  #<($0A02)                       ; AAD2 A2 02                8B78 LDD #$0A02
        stx  rB                              ; AAD4 86 00
        lda  #>($0A02)                       ; AAD6 A9 0A
        ldy  #72                             ; AAD8 A0 48                8B7B STA <<-8,X
        sta  (rRX),y                         ; AADA 91 01
        ldx  rB                              ; AADC A6 00                8B7D STB pl_upper_code
        stx  pl_upper_code                   ; AADE 8E 28 31
        lda  #$02                            ; AAE1 A9 02                8B80 LDA #$02
        sta  attack_source                   ; AAE3 8D 55 31             8B82 STA attack_source
        jsr  attack_test_foot                ; AAE6 20 93 8A             8B85 JSR attack_test_foot
        jmp  loc_ABED                        ; AAE9 4C ED AB             8B88 JMP loc_8C33
loc_AAEC:
        ldy  #89                             ; AAEC A0 59                8B8B LDA <<9,X
        lda  (rRX),y                         ; AAEE B1 01
        cmp  #$10                            ; AAF0 C9 10                8B8D CMPA #$10
        bcc  loc_AB1A                        ; AAF2 90 26                8B8F BLS loc_8BA9
        beq  loc_AB1A                        ; AAF4 F0 24
        ldx  #<($3435)                       ; AAF6 A2 35                8B91 LDD #$3435
        stx  rB                              ; AAF8 86 00
        lda  #>($3435)                       ; AAFA A9 34
        ldy  #72                             ; AAFC A0 48                8B94 STA <<-8,X
        sta  (rRX),y                         ; AAFE 91 01
        ldx  rB                              ; AB00 A6 00                8B96 STB pl_upper_code
        stx  pl_upper_code                   ; AB02 8E 28 31
        ldy  #70                             ; AB05 A0 46                8B99 LDA <<-$0A,X
        lda  (rRX),y                         ; AB07 B1 01
        sta  pl_upper_y                      ; AB09 8D 26 31             8B9B STA pl_upper_y
        clc                                  ; AB0C 18                   8B9E ADDA #$10
        adc  #$10                            ; AB0D 69 10
        sta  item_y                          ; AB0F 8D 66 31             8BA0 STA item_y
        ldy  #77                             ; AB12 A0 4D                8BA3 LDA <<-3,X
        lda  (rRX),y                         ; AB14 B1 01
        bne  loc_AB4B                        ; AB16 D0 33                8BA5 BNE loc_8BCB
        bra  loc_AB39                        ; AB18 80 1F                8BA7 BRA loc_8BBD
loc_AB1A:
        ldx  #<($3C3D)                       ; AB1A A2 3D                8BA9 LDD #$3C3D
        stx  rB                              ; AB1C 86 00
        lda  #>($3C3D)                       ; AB1E A9 3C
        ldy  #72                             ; AB20 A0 48                8BAC STA <<-8,X
        sta  (rRX),y                         ; AB22 91 01
        ldx  rB                              ; AB24 A6 00                8BAE STB pl_upper_code
        stx  pl_upper_code                   ; AB26 8E 28 31
        ldy  #70                             ; AB29 A0 46                8BB1 LDA <<-$0A,X
        lda  (rRX),y                         ; AB2B B1 01
        sta  pl_upper_y                      ; AB2D 8D 26 31             8BB3 STA pl_upper_y
        sta  item_y                          ; AB30 8D 66 31             8BB6 STA item_y
        ldy  #77                             ; AB33 A0 4D                8BB9 LDA <<-3,X
        lda  (rRX),y                         ; AB35 B1 01
        bne  loc_AB4B                        ; AB37 D0 12                8BBB BNE loc_8BCB
loc_AB39:
        ldy  #68                             ; AB39 A0 44                8BBD LDA <<-$0C,X
        lda  (rRX),y                         ; AB3B B1 01
        clc                                  ; AB3D 18                   8BBF ADDA #$10
        adc  #$10                            ; AB3E 69 10
        sta  pl_upper_x                      ; AB40 8D 24 31             8BC1 STA pl_upper_x
        clc                                  ; AB43 18                   8BC4 ADDA #$10
        adc  #$10                            ; AB44 69 10
        sta  item_x                          ; AB46 8D 64 31             8BC6 STA item_x
        bra  loc_AB5B                        ; AB49 80 10                8BC9 BRA loc_8BD7
loc_AB4B:
        ldy  #68                             ; AB4B A0 44                8BCB LDA <<-$0C,X
        lda  (rRX),y                         ; AB4D B1 01
        sec                                  ; AB4F 38                   8BCD SUBA #$10
        sbc  #$10                            ; AB50 E9 10
        sta  pl_upper_x                      ; AB52 8D 24 31             8BCF STA pl_upper_x
        sec                                  ; AB55 38                   8BD2 SUBA #$10
        sbc  #$10                            ; AB56 E9 10
        sta  item_x                          ; AB58 8D 64 31             8BD4 STA item_x
loc_AB5B:
        lda  #$02                            ; AB5B A9 02                8BD7 LDA #$02
        sta  attack_source                   ; AB5D 8D 55 31             8BD9 STA attack_source
        jsr  attack_test_foot                ; AB60 20 93 8A             8BDC JSR attack_test_foot
        ldy  #89                             ; AB63 A0 59                8BDF LDA <<9,X
        lda  (rRX),y                         ; AB65 B1 01
        beq  loc_AB6C                        ; AB67 F0 03                8BE1 BNE loc_8C33
        jmp  loc_ABED                        ; AB69 4C ED AB
loc_AB6C:
        ldy  #85                             ; AB6C A0 55                8BE3 CLR <<5,X
        cla                                  ; AB6E 62
        sta  (rRX),y                         ; AB6F 91 01
        ldy  #70                             ; AB71 A0 46                8BE5 LDA <<-$0A,X
        lda  (rRX),y                         ; AB73 B1 01
        sta  item_y                          ; AB75 8D 66 31             8BE7 STA item_y
        clc                                  ; AB78 18                   8BEA ADDA #$10
        adc  #$10                            ; AB79 69 10
        sta  pl_upper_y                      ; AB7B 8D 26 31             8BEC STA pl_upper_y
        ldy  #68                             ; AB7E A0 44                8BEF LDA <<-$0C,X
        lda  (rRX),y                         ; AB80 B1 01
        sta  pl_upper_x                      ; AB82 8D 24 31             8BF1 STA pl_upper_x
        ldy  #77                             ; AB85 A0 4D                8BF4 LDB <<-3,X
        tax                                  ; AB87 AA
        lda  (rRX),y                         ; AB88 B1 01
        sta  rB                              ; AB8A 85 00
        sax                                  ; AB8C 22
        bne  loc_AB9C                        ; AB8D D0 0D                8BF6 BNE loc_8C04
        sec                                  ; AB8F 38                   8BF8 SUBA #$10
        sbc  #$10                            ; AB90 E9 10
        sta  item_x                          ; AB92 8D 64 31             8BFA STA item_x
        lda  #$80                            ; AB95 A9 80                8BFD LDA #$80
        sta  item_attr                       ; AB97 8D 69 31             8BFF STA item_attr
        bra  loc_ABA7                        ; AB9A 80 0B                8C02 BRA loc_8C0E
loc_AB9C:
        clc                                  ; AB9C 18                   8C04 ADDA #$10
        adc  #$10                            ; AB9D 69 10
        sta  item_x                          ; AB9F 8D 64 31             8C06 STA item_x
        lda  #$00                            ; ABA2 A9 00                8C09 LDA #$00
        sta  item_attr                       ; ABA4 8D 69 31             8C0B STA item_attr
loc_ABA7:
        lda  #$01                            ; ABA7 A9 01                8C0E LDA #$01
        ldy  #82                             ; ABA9 A0 52                8C10 STA <<2,X
        sta  (rRX),y                         ; ABAB 91 01
        ldy  #83                             ; ABAD A0 53                8C12 LDA <<3,X
        lda  (rRX),y                         ; ABAF B1 01
        bne  loc_ABD7                        ; ABB1 D0 24                8C14 BNE loc_8C26
        ldx  #<($0901)                       ; ABB3 A2 01                8C16 LDD #$0901
        stx  rB                              ; ABB5 86 00
        lda  #>($0901)                       ; ABB7 A9 09
        ldy  #72                             ; ABB9 A0 48                8C19 STA <<-8,X
        sta  (rRX),y                         ; ABBB 91 01
        ldx  rB                              ; ABBD A6 00                8C1B STB pl_upper_code
        stx  pl_upper_code                   ; ABBF 8E 28 31
        stz  rB                              ; ABC2 64 00                8C1E CLRB
        ldy  #90                             ; ABC4 A0 5A                8C1F STB <<$0A,X
        lda  rB                              ; ABC6 A5 00
        sta  (rRX),y                         ; ABC8 91 01
        ldy  #82                             ; ABCA A0 52                8C21 STB <<2,X
        lda  rB                              ; ABCC A5 00
        sta  (rRX),y                         ; ABCE 91 01
        ldy  #88                             ; ABD0 A0 58                8C23 STB <<8,X
        lda  rB                              ; ABD2 A5 00
        sta  (rRX),y                         ; ABD4 91 01
        rts                                  ; ABD6 60                   8C25 RTS
loc_ABD7:
        ldx  #<($0A02)                       ; ABD7 A2 02                8C26 LDD #$0A02
        stx  rB                              ; ABD9 86 00
        lda  #>($0A02)                       ; ABDB A9 0A
        ldy  #72                             ; ABDD A0 48                8C29 STA <<-8,X
        sta  (rRX),y                         ; ABDF 91 01
        ldx  rB                              ; ABE1 A6 00                8C2B STB pl_upper_code
        stx  pl_upper_code                   ; ABE3 8E 28 31
        lda  #$04                            ; ABE6 A9 04                8C2E LDA #$04
        ldx  rB                              ; ABE8 A6 00                8C30 STB item_code
        stx  item_code                       ; ABEA 8E 68 31
loc_ABED:
        rts                                  ; ABED 60                   8C33 RTS

; ---- action 6 with item: swing (timer $0A); item type 1 is then thrown.
itm_swing:
        ldy  #90                             ; ABEE A0 5A                8C34 LDA <<$0A,X
        lda  (rRX),y                         ; ABF0 B1 01
        bne  loc_AC28                        ; ABF2 D0 34                8C36 BNE loc_8C5C
        ldx  #<($3F37)                       ; ABF4 A2 37                8C38 LDD #$3F37
        stx  rB                              ; ABF6 86 00
        lda  #>($3F37)                       ; ABF8 A9 3F
        ldy  #72                             ; ABFA A0 48                8C3B STA <<-8,X
        sta  (rRX),y                         ; ABFC 91 01
        ldx  rB                              ; ABFE A6 00                8C3D STB pl_upper_code
        stx  pl_upper_code                   ; AC00 8E 28 31
        lda  #$04                            ; AC03 A9 04                8C40 LDA #$04
        sta  item_code                       ; AC05 8D 68 31             8C42 STA item_code
        lda  #$0A                            ; AC08 A9 0A                8C45 LDA #$0A
        ldy  #89                             ; AC0A A0 59                8C47 STA <<9,X
        sta  (rRX),y                         ; AC0C 91 01
        lda  #$06                            ; AC0E A9 06                8C49 LDA #$06
        ldy  #90                             ; AC10 A0 5A                8C4B STA <<$0A,X
        sta  (rRX),y                         ; AC12 91 01
        ldy  #70                             ; AC14 A0 46                8C4D LDA <<-$0A,X
        lda  (rRX),y                         ; AC16 B1 01
        clc                                  ; AC18 18                   8C4F ADDA #$10
        adc  #$10                            ; AC19 69 10
        sta  pl_upper_y                      ; AC1B 8D 26 31             8C51 STA pl_upper_y
        ldy  #68                             ; AC1E A0 44                8C54 LDA <<-$0C,X
        lda  (rRX),y                         ; AC20 B1 01
        sta  pl_upper_x                      ; AC22 8D 24 31             8C56 STA pl_upper_x
        jsr  snd_sfx_0e                      ; AC25 20 24 F9             8C59 JSR snd_sfx_0e
loc_AC28:
        ldy  #89                             ; AC28 A0 59                8C5C DEC <<9,X
        lda  (rRX),y                         ; AC2A B1 01
        dec  a                               ; AC2C 3A
        sta  (rRX),y                         ; AC2D 91 01
        ldy  #89                             ; AC2F A0 59                8C5E LDA <<9,X
        lda  (rRX),y                         ; AC31 B1 01
        cmp  #$08                            ; AC33 C9 08                8C60 CMPA #$08
        bcc  loc_AC44                        ; AC35 90 0D                8C62 BLS loc_8C6F
        beq  loc_AC44                        ; AC37 F0 0B
        lda  #$02                            ; AC39 A9 02                8C64 LDA #$02
        sta  attack_source                   ; AC3B 8D 55 31             8C66 STA attack_source
        jsr  attack_test_foot                ; AC3E 20 93 8A             8C69 JSR attack_test_foot
        jmp  loc_ACD8                        ; AC41 4C D8 AC             8C6C JMP loc_8CD5
loc_AC44:
        ldy  #89                             ; AC44 A0 59                8C6F LDA <<9,X
        lda  (rRX),y                         ; AC46 B1 01
        cmp  #$05                            ; AC48 C9 05                8C71 CMPA #$05
        bcc  loc_AC78                        ; AC4A 90 2C                8C73 BLS loc_8C93
        beq  loc_AC78                        ; AC4C F0 2A
        lda  #$02                            ; AC4E A9 02                8C75 LDA #$02
        sta  attack_source                   ; AC50 8D 55 31             8C77 STA attack_source
        jsr  attack_test_foot                ; AC53 20 93 8A             8C7A JSR attack_test_foot
        ldx  #<($3E36)                       ; AC56 A2 36                8C7D LDD #$3E36
        stx  rB                              ; AC58 86 00
        lda  #>($3E36)                       ; AC5A A9 3E
        ldy  #72                             ; AC5C A0 48                8C80 STA <<-8,X
        sta  (rRX),y                         ; AC5E 91 01
        ldx  rB                              ; AC60 A6 00                8C82 STB pl_upper_code
        stx  pl_upper_code                   ; AC62 8E 28 31
        ldy  #68                             ; AC65 A0 44                8C85 LDA <<-$0C,X
        lda  (rRX),y                         ; AC67 B1 01
        sta  item_x                          ; AC69 8D 64 31             8C87 STA item_x
        ldy  #70                             ; AC6C A0 46                8C8A LDA <<-$0A,X
        lda  (rRX),y                         ; AC6E B1 01
        clc                                  ; AC70 18                   8C8C ADDA #$04
        adc  #$04                            ; AC71 69 04
        sta  item_y                          ; AC73 8D 66 31             8C8E STA item_y
        bra  loc_ACD8                        ; AC76 80 60                8C91 BRA loc_8CD5
loc_AC78:
        ldx  #<($3E36)                       ; AC78 A2 36                8C93 LDD #$3E36
        stx  rB                              ; AC7A 86 00
        lda  #>($3E36)                       ; AC7C A9 3E
        ldy  #72                             ; AC7E A0 48                8C96 STA <<-8,X
        sta  (rRX),y                         ; AC80 91 01
        ldx  rB                              ; AC82 A6 00                8C98 STB pl_upper_code
        stx  pl_upper_code                   ; AC84 8E 28 31
        ldy  #70                             ; AC87 A0 46                8C9B LDA <<-$0A,X
        lda  (rRX),y                         ; AC89 B1 01
        clc                                  ; AC8B 18                   8C9D ADDA #$08
        adc  #$08                            ; AC8C 69 08
        sta  item_y                          ; AC8E 8D 66 31             8C9F STA item_y
        ldy  #68                             ; AC91 A0 44                8CA2 LDA <<-$0C,X
        lda  (rRX),y                         ; AC93 B1 01
        ldy  #77                             ; AC95 A0 4D                8CA4 LDB <<-3,X
        tax                                  ; AC97 AA
        lda  (rRX),y                         ; AC98 B1 01
        sta  rB                              ; AC9A 85 00
        sax                                  ; AC9C 22
        bne  loc_ACA7                        ; AC9D D0 08                8CA6 BNE loc_8CAF
        clc                                  ; AC9F 18                   8CA8 ADDA #$10
        adc  #$10                            ; ACA0 69 10
        sta  item_x                          ; ACA2 8D 64 31             8CAA STA item_x
        bra  loc_ACAD                        ; ACA5 80 06                8CAD BRA loc_8CB4
loc_ACA7:
        sec                                  ; ACA7 38                   8CAF SUBA #$10
        sbc  #$10                            ; ACA8 E9 10
        sta  item_x                          ; ACAA 8D 64 31             8CB1 STA item_x
loc_ACAD:
        stz  tmp_51                          ; ACAD 9C 51 2A             8CB4 CLR <tmp_51
        lda  #$02                            ; ACB0 A9 02                8CB6 LDA #$02
        sta  attack_source                   ; ACB2 8D 55 31             8CB8 STA attack_source
        jsr  attack_test_foot                ; ACB5 20 93 8A             8CBB JSR attack_test_foot
        lda  item_type                       ; ACB8 AD 75 31             8CBE LDA item_type
        cmp  #$01                            ; ACBB C9 01                8CC1 CMPA #$01
        bne  loc_ACD8                        ; ACBD D0 19                8CC3 BNE loc_8CD5
        ldy  #66                             ; ACBF A0 42                8CC5 CLR <<-$0E,X   ; throw: item leaves the player's hand
        cla                                  ; ACC1 62
        sta  (rRX),y                         ; ACC2 91 01
        ldy  #89                             ; ACC4 A0 59                8CC7 CLR <<9,X
        cla                                  ; ACC6 62
        sta  (rRX),y                         ; ACC7 91 01
        ldy  #90                             ; ACC9 A0 5A                8CC9 CLR <<$0A,X
        cla                                  ; ACCB 62
        sta  (rRX),y                         ; ACCC 91 01
        lda  #$01                            ; ACCE A9 01                8CCB LDA #$01
        sta  item_mode                       ; ACD0 8D 63 31             8CCD STA item_mode   ; thrown
        lda  #$05                            ; ACD3 A9 05                8CD0 LDA #$05
        sta  item_phase                      ; ACD5 8D 0F 31             8CD2 STA item_phase   ; item_phase 5
loc_ACD8:
        rts                                  ; ACD8 60                   8CD5 RTS

; ---- tumbling loses the carried item (item_phase 3), then continues as act_tumble.
itm_tumble:
        ldy  #66                             ; ACD9 A0 42                8CD6 CLR <<-$0E,X
        cla                                  ; ACDB 62
        sta  (rRX),y                         ; ACDC 91 01
        lda  #$03                            ; ACDE A9 03                8CD8 LDA #$03
        ldy  #79                             ; ACE0 A0 4F                8CDA STA <<-1,X
        sta  (rRX),y                         ; ACE2 91 01
        jmp  act_tumble                      ; ACE4 4C 86 9E             8CDC JMP act_tumble

; ---- unreferenced item-carrying variant of act_tumble (preceded by a JMP, no reference found).
itm_tumble_unused:
        ldy  #68                             ; ACE7 A0 44                8CDF LDA <<-$0C,X
        lda  (rRX),y                         ; ACE9 B1 01
        sta  pl_upper_x                      ; ACEB 8D 24 31             8CE1 STA pl_upper_x
        ldy  #90                             ; ACEE A0 5A                8CE4 LDA <<$0A,X
        lda  (rRX),y                         ; ACF0 B1 01
        beq  loc_ACF7                        ; ACF2 F0 03                8CE6 LBNE itm_tumble_wait
        jmp  itm_tumble_wait                 ; ACF4 4C 28 AE
loc_ACF7:
        lda  #$01                            ; ACF7 A9 01                8CEA LDA #$01
        ldy  #83                             ; ACF9 A0 53                8CEC STA <<3,X
        sta  (rRX),y                         ; ACFB 91 01
        sta  contact_lock                    ; ACFD 8D 32 30             8CEE STA contact_lock
        lda  #$30                            ; AD00 A9 30                8CF1 LDA #$30
        ldy  #89                             ; AD02 A0 59                8CF3 STA <<9,X
        sta  (rRX),y                         ; AD04 91 01
        ldy  #68                             ; AD06 A0 44                8CF5 LDA <<-$0C,X
        lda  (rRX),y                         ; AD08 B1 01
        sec                                  ; AD0A 38                   8CF7 SUBA #$10
        sbc  #$10                            ; AD0B E9 10
        sta  item_x                          ; AD0D 8D 64 31             8CF9 STA item_x
        lda  #$80                            ; AD10 A9 80                8CFC LDA #$80
        sta  item_attr                       ; AD12 8D 69 31             8CFE STA item_attr
        lda  pl_x                            ; AD15 AD 04 31             8D01 LDA pl_x
        clc                                  ; AD18 18                   8D04 ADDA #$05
        adc  #$05                            ; AD19 69 05
        sta  pl_upper_x                      ; AD1B 8D 24 31             8D06 STA pl_upper_x
        lda  pl_x                            ; AD1E AD 04 31             8D09 LDA pl_x
        sec                                  ; AD21 38                   8D0C SUBA #$05
        sbc  #$05                            ; AD22 E9 05
        sta  pl_limb_x                       ; AD24 8D 44 31             8D0E STA pl_limb_x
        lda  pl_upper_y                      ; AD27 AD 26 31             8D11 LDA pl_upper_y
        sec                                  ; AD2A 38                   8D14 SUBA #$04
        sbc  #$04                            ; AD2B E9 04
        sta  pl_limb_y                       ; AD2D 8D 46 31             8D16 STA pl_limb_y
        lda  #$80                            ; AD30 A9 80                8D19 LDA #$80
        sta  pl_body_attr                    ; AD32 8D 09 31             8D1B STA pl_body_attr
        sta  pl_upper_attr                   ; AD35 8D 29 31             8D1E STA pl_upper_attr
        sta  pl_limb_attr                    ; AD38 8D 49 31             8D21 STA pl_limb_attr
        ldx  #<(player_anim_tbl-80)          ; AD3B A2 82                8D24 LDU #player_anim_tbl
        stx  rRU                             ; AD3D 86 05
        ldx  #>(player_anim_tbl-80)          ; AD3F A2 CF
        stx  rRU+1                           ; AD41 86 06
        ldx  #$05                            ; AD43 A2 05                8D27 LDB #$05
        stx  rB                              ; AD45 86 00
        ldy  #77                             ; AD47 A0 4D                8D29 LDA <<-3,X
        lda  (rRX),y                         ; AD49 B1 01
        beq  loc_AD7D                        ; AD4B F0 30                8D2B BEQ loc_8D56
        ldy  #68                             ; AD4D A0 44                8D2D LDA <<-$0C,X
        lda  (rRX),y                         ; AD4F B1 01
        clc                                  ; AD51 18                   8D2F ADDA #$10
        adc  #$10                            ; AD52 69 10
        sta  item_x                          ; AD54 8D 64 31             8D31 STA item_x
        lda  #$00                            ; AD57 A9 00                8D34 LDA #$00
        sta  item_attr                       ; AD59 8D 69 31             8D36 STA item_attr
        lda  pl_x                            ; AD5C AD 04 31             8D39 LDA pl_x
        sec                                  ; AD5F 38                   8D3C SUBA #$05
        sbc  #$05                            ; AD60 E9 05
        sta  pl_upper_x                      ; AD62 8D 24 31             8D3E STA pl_upper_x
        lda  pl_x                            ; AD65 AD 04 31             8D41 LDA pl_x
        clc                                  ; AD68 18                   8D44 ADDA #$05
        adc  #$05                            ; AD69 69 05
        sta  pl_limb_x                       ; AD6B 8D 44 31             8D46 STA pl_limb_x
        lda  #$00                            ; AD6E A9 00                8D49 LDA #$00
        sta  pl_body_attr                    ; AD70 8D 09 31             8D4B STA pl_body_attr
        sta  pl_upper_attr                   ; AD73 8D 29 31             8D4E STA pl_upper_attr
        sta  pl_limb_attr                    ; AD76 8D 49 31             8D51 STA pl_limb_attr
        ldx  #$06                            ; AD79 A2 06                8D54 LDB #$06
        stx  rB                              ; AD7B 86 00
loc_AD7D:
        ldx  #<(spr3140_ix-80)               ; AD7D A2 00                8D56 LDX #spr3140_ix
        stx  rRX                             ; AD7F 86 01
        ldx  #>(spr3140_ix-80)               ; AD81 A2 31
        stx  rRX+1                           ; AD83 86 02
        jsr  start_anim_1sprite              ; AD85 20 AD FC             8D59 JSR start_anim_1sprite
        ldx  #<(pl_dead-80)                  ; AD88 A2 C0                8D5C LDX #pl_dead
        stx  rRX                             ; AD8A 86 01
        ldx  #>(pl_dead-80)                  ; AD8C A2 30
        stx  rRX+1                           ; AD8E 86 02
        jsr  snd_sfx_03                      ; AD90 20 CC F8             8D5F JSR snd_sfx_03
        ldy  #82                             ; AD93 A0 52                8D62 INC <<2,X
        lda  (rRX),y                         ; AD95 B1 01
        inc  a                               ; AD97 1A
        sta  (rRX),y                         ; AD98 91 01
        lda  #$08                            ; AD9A A9 08                8D64 LDA #$08
        ldy  #90                             ; AD9C A0 5A                8D66 STA <<$0A,X
        sta  (rRX),y                         ; AD9E 91 01
        jmp  itm_tumble_anim                 ; ADA0 4C 3E AE             8D68 BRA itm_tumble_anim
itm_fall:
        ldy  #90                             ; ADA3 A0 5A                8D6A LDA <<$0A,X
        lda  (rRX),y                         ; ADA5 B1 01
        beq  loc_ADAC                        ; ADA7 F0 03                8D6C BNE itm_fall_move
        jmp  itm_fall_move                   ; ADA9 4C 70 AE
loc_ADAC:
        stz  rB                              ; ADAC 64 00                8D6E LDD #$0100
        lda  #>($0100)                       ; ADAE A9 01
        ldy  #92                             ; ADB0 A0 5C                8D71 STD <<$0C,X
        sta  (rRX),y                         ; ADB2 91 01
        iny                                  ; ADB4 C8
        lda  rB                              ; ADB5 A5 00
        sta  (rRX),y                         ; ADB7 91 01
itm_fall_start:
        stz  pl_limb_on                      ; ADB9 9C 40 31             8D73 CLR pl_limb_on
        ldy  #68                             ; ADBC A0 44                8D76 LDA <<-$0C,X
        lda  (rRX),y                         ; ADBE B1 01
        sta  item_x                          ; ADC0 8D 64 31             8D78 STA item_x
        sta  pl_upper_x                      ; ADC3 8D 24 31             8D7B STA pl_upper_x
        ldy  #70                             ; ADC6 A0 46                8D7E LDA <<-$0A,X
        lda  (rRX),y                         ; ADC8 B1 01
        clc                                  ; ADCA 18                   8D80 ADDA #$10
        adc  #$10                            ; ADCB 69 10
        sta  item_y                          ; ADCD 8D 66 31             8D82 STA item_y
        ldx  #<($0480)                       ; ADD0 A2 80                8D85 LDD #$0480
        stx  rB                              ; ADD2 86 00
        lda  #>($0480)                       ; ADD4 A9 04
        sta  item_code                       ; ADD6 8D 68 31             8D88 STD item_code
        ldx  rB                              ; ADD9 A6 00
        stx  item_code+1                     ; ADDB 8E 69 31
        ldx  #<(player_anim_tbl-80)          ; ADDE A2 82                8D8B LDU #player_anim_tbl
        stx  rRU                             ; ADE0 86 05
        ldx  #>(player_anim_tbl-80)          ; ADE2 A2 CF
        stx  rRU+1                           ; ADE4 86 06
        lda  boss_state                      ; ADE6 AD A1 32             8D8E LDA boss_state
        cmp  #$09                            ; ADE9 C9 09                8D91 CMPA #$09
        beq  loc_ADF3                        ; ADEB F0 06                8D93 BEQ loc_8D99
        ldx  #$04                            ; ADED A2 04                8D95 LDB #$04
        stx  rB                              ; ADEF 86 00
        bra  loc_ADF7                        ; ADF1 80 04                8D97 BRA loc_8D9B
loc_ADF3:
        ldx  #$0D                            ; ADF3 A2 0D                8D99 LDB #$0D
        stx  rB                              ; ADF5 86 00
loc_ADF7:
        jsr  start_anim_2sprite              ; ADF7 20 E9 FA             8D9B JSR start_anim_2sprite
        lda  #$09                            ; ADFA A9 09                8D9E LDA #$09
        ldy  #90                             ; ADFC A0 5A                8DA0 STA <<$0A,X
        sta  (rRX),y                         ; ADFE 91 01
        bra  itm_fall_move                   ; AE00 80 6E                8DA2 BRA itm_fall_move
itm_fall_landed:
        ldy  #90                             ; AE02 A0 5A                8DA4 LDA <<$0A,X
        lda  (rRX),y                         ; AE04 B1 01
        bne  itm_tumble_wait                 ; AE06 D0 20                8DA6 BNE itm_tumble_wait
        lda  #$20                            ; AE08 A9 20                8DA8 LDA #$20
        ldy  #89                             ; AE0A A0 59                8DAA STA <<9,X
        sta  (rRX),y                         ; AE0C 91 01
        jsr  snd_sfx_05                      ; AE0E 20 A0 F8             8DAC JSR snd_sfx_05
        ldy  #82                             ; AE11 A0 52                8DAF INC <<2,X
        lda  (rRX),y                         ; AE13 B1 01
        inc  a                               ; AE15 1A
        sta  (rRX),y                         ; AE16 91 01
        lda  #$08                            ; AE18 A9 08                8DB1 LDA #$08
        ldy  #90                             ; AE1A A0 5A                8DB3 STA <<$0A,X
        sta  (rRX),y                         ; AE1C 91 01
        ldy  #65                             ; AE1E A0 41                8DB5 INC <<-$0F,X   ; landing damage
        lda  (rRX),y                         ; AE20 B1 01
        inc  a                               ; AE22 1A
        sta  (rRX),y                         ; AE23 91 01
        jsr  damage_popup                    ; AE25 20 10 8E             8DB7 JSR damage_popup
itm_tumble_wait:
        ldy  #65                             ; AE28 A0 41                8DBA LDA <<-$0F,X
        lda  (rRX),y                         ; AE2A B1 01
        cmp  #$04                            ; AE2C C9 04                8DBC CMPA #$04
        bne  itm_tumble_anim                 ; AE2E D0 0E                8DBE BNE itm_tumble_anim
        lda  #$01                            ; AE30 A9 01                8DC0 LDA #$01
        ldy  #80                             ; AE32 A0 50                8DC2 STA ,X
        sta  (rRX),y                         ; AE34 91 01
        ldy  #90                             ; AE36 A0 5A                8DC4 CLR <<$0A,X
        cla                                  ; AE38 62
        sta  (rRX),y                         ; AE39 91 01
        jmp  player_die_item                 ; AE3B 4C 86 B1             8DC6 JMP player_die_item
itm_tumble_anim:
        ldx  #<(spr3140_ix-80)               ; AE3E A2 00                8DC9 LDX #spr3140_ix
        stx  rRX                             ; AE40 86 01
        ldx  #>(spr3140_ix-80)               ; AE42 A2 31
        stx  rRX+1                           ; AE44 86 02
        jsr  step_anim_1sprite               ; AE46 20 CC FC             8DCC JSR step_anim_1sprite
        ldx  #<(pl_dead-80)                  ; AE49 A2 C0                8DCF LDX #pl_dead
        stx  rRX                             ; AE4B 86 01
        ldx  #>(pl_dead-80)                  ; AE4D A2 30
        stx  rRX+1                           ; AE4F 86 02
        ldy  #89                             ; AE51 A0 59                8DD2 DEC <<9,X
        lda  (rRX),y                         ; AE53 B1 01
        dec  a                               ; AE55 3A
        sta  (rRX),y                         ; AE56 91 01
        beq  loc_AE5D                        ; AE58 F0 03                8DD4 LBNE loc_8E60
        jmp  loc_AF9F                        ; AE5A 4C 9F AF
loc_AE5D:
        ldy  #82                             ; AE5D A0 52                8DD8 LDA <<2,X
        lda  (rRX),y                         ; AE5F B1 01
        cmp  #$02                            ; AE61 C9 02                8DDA CMPA #$02
        bne  loc_AE68                        ; AE63 D0 03                8DDC BEQ itm_tumble_recovered
        jmp  itm_tumble_recovered            ; AE65 4C 02 AF
loc_AE68:
        ldy  #90                             ; AE68 A0 5A                8DDE CLR <<$0A,X
        cla                                  ; AE6A 62
        sta  (rRX),y                         ; AE6B 91 01
        jmp  itm_fall                        ; AE6D 4C A3 AD             8DE0 BRA itm_fall
itm_fall_move:
        lda  #$01                            ; AE70 A9 01                8DE2 LDA #$01
        ldy  #83                             ; AE72 A0 53                8DE4 STA <<3,X
        sta  (rRX),y                         ; AE74 91 01
        ldy  #71                             ; AE76 A0 47                8DE6 LDD <<-$0A,X
        lda  (rRX),y                         ; AE78 B1 01
        sta  rB                              ; AE7A 85 00
        dey                                  ; AE7C 88
        lda  (rRX),y                         ; AE7D B1 01
        ldy  #93                             ; AE7F A0 5D                8DE8 ADDD <<$0C,X
        tax                                  ; AE81 AA
        clc                                  ; AE82 18
        lda  rB                              ; AE83 A5 00
        adc  (rRX),y                         ; AE85 71 01
        sta  rB                              ; AE87 85 00
        txa                                  ; AE89 8A
        dey                                  ; AE8A 88
        adc  (rRX),y                         ; AE8B 71 01
        ldy  #70                             ; AE8D A0 46                8DEA STD <<-$0A,X
        sta  (rRX),y                         ; AE8F 91 01
        iny                                  ; AE91 C8
        tax                                  ; AE92 AA
        lda  rB                              ; AE93 A5 00
        sta  (rRX),y                         ; AE95 91 01
        sax                                  ; AE97 22
        tax                                  ; AE98 AA                   8DEC ADDD #$1000
        clc                                  ; AE99 18
        lda  rB                              ; AE9A A5 00
        adc  #<($1000)                       ; AE9C 69 00
        sta  rB                              ; AE9E 85 00
        txa                                  ; AEA0 8A
        adc  #>($1000)                       ; AEA1 69 10
        sta  pl_upper_y                      ; AEA3 8D 26 31             8DEF STD pl_upper_y
        ldx  rB                              ; AEA6 A6 00
        stx  pl_upper_y+1                    ; AEA8 8E 27 31
        sta  item_y                          ; AEAB 8D 66 31             8DF2 STD item_y
        ldx  rB                              ; AEAE A6 00
        stx  item_y+1                        ; AEB0 8E 67 31
        ldy  #93                             ; AEB3 A0 5D                8DF5 LDD <<$0C,X
        lda  (rRX),y                         ; AEB5 B1 01
        sta  rB                              ; AEB7 85 00
        dey                                  ; AEB9 88
        lda  (rRX),y                         ; AEBA B1 01
        tax                                  ; AEBC AA                   8DF7 SUBD #$0030
        sec                                  ; AEBD 38
        lda  rB                              ; AEBE A5 00
        sbc  #<($0030)                       ; AEC0 E9 30
        sta  rB                              ; AEC2 85 00
        txa                                  ; AEC4 8A
        sbc  #>($0030)                       ; AEC5 E9 00
        ldy  #92                             ; AEC7 A0 5C                8DFA STD <<$0C,X
        sta  (rRX),y                         ; AEC9 91 01
        iny                                  ; AECB C8
        lda  rB                              ; AECC A5 00
        sta  (rRX),y                         ; AECE 91 01
        jsr  find_floor_for_object           ; AED0 20 83 BF             8DFC JSR find_floor_for_object
        bcc  loc_AEFE                        ; AED3 90 29                8DFF BCC loc_8E17
        ldy  #91                             ; AED5 A0 5B                8E01 LDB <<$0B,X
        tax                                  ; AED7 AA
        lda  (rRX),y                         ; AED8 B1 01
        sta  rB                              ; AEDA 85 00
        sax                                  ; AEDC 22
        ldx  rB                              ; AEDD A6 00                8E03 STB ,-S
        phx                                  ; AEDF DA
        plx                                  ; AEE0 FA                   8E05 CMPA ,S+
        stx  rT                              ; AEE1 86 09
        cmp  rT                              ; AEE3 C5 09
        beq  loc_AEE9                        ; AEE5 F0 02                8E07 BHI loc_8E17
        bcs  loc_AEFE                        ; AEE7 B0 15
loc_AEE9:
        ldy  #70                             ; AEE9 A0 46                8E09 STA <<-$0A,X
        sta  (rRX),y                         ; AEEB 91 01
        clc                                  ; AEED 18                   8E0B ADDA #$10
        adc  #$10                            ; AEEE 69 10
        sta  pl_upper_y                      ; AEF0 8D 26 31             8E0D STA pl_upper_y
        sta  item_y                          ; AEF3 8D 66 31             8E10 STA item_y
        ldy  #90                             ; AEF6 A0 5A                8E13 CLR <<$0A,X
        cla                                  ; AEF8 62
        sta  (rRX),y                         ; AEF9 91 01
        jmp  itm_fall_landed                 ; AEFB 4C 02 AE             8E15 BRA itm_fall_landed
loc_AEFE:
        jsr  step_anim_2sprite               ; AEFE 20 0C FB             8E17 JSR step_anim_2sprite
        rts                                  ; AF01 60                   8E1A RTS
itm_tumble_recovered:
        ldy  #68                             ; AF02 A0 44                8E1B LDA <<-$0C,X
        lda  (rRX),y                         ; AF04 B1 01
        ldx  #<($0980-80)                    ; AF06 A2 30                8E1D LDY #$0980
        stx  rRY                             ; AF08 86 03
        ldx  #>($0980-80)                    ; AF0A A2 09
        stx  rRY+1                           ; AF0C 86 04
        ldx  #<($0180-80)                    ; AF0E A2 30                8E21 LDU #$0180
        stx  rRU                             ; AF10 86 05
        ldx  #>($0180-80)                    ; AF12 A2 01
        stx  rRU+1                           ; AF14 86 06
        ldy  #77                             ; AF16 A0 4D                8E24 LDB <<-3,X
        tax                                  ; AF18 AA
        lda  (rRX),y                         ; AF19 B1 01
        sta  rB                              ; AF1B 85 00
        sax                                  ; AF1D 22
        beq  loc_AF35                        ; AF1E F0 15                8E26 BEQ loc_8E33
        clc                                  ; AF20 18                   8E28 ADDA #$10
        adc  #$10                            ; AF21 69 10
        ldx  #<($0900-80)                    ; AF23 A2 B0                8E2A LDY #$0900
        stx  rRY                             ; AF25 86 03
        ldx  #>($0900-80)                    ; AF27 A2 08
        stx  rRY+1                           ; AF29 86 04
        ldx  #<($0100-80)                    ; AF2B A2 B0                8E2E LDU #$0100
        stx  rRU                             ; AF2D 86 05
        ldx  #>($0100-80)                    ; AF2F A2 00
        stx  rRU+1                           ; AF31 86 06
        bra  loc_AF38                        ; AF33 80 03                8E31 BRA loc_8E35
loc_AF35:
        sec                                  ; AF35 38                   8E33 SUBA #$10
        sbc  #$10                            ; AF36 E9 10
loc_AF38:
        sta  item_x                          ; AF38 8D 64 31             8E35 STA item_x
        ldy  #86                             ; AF3B A0 56                8E38 STA <<6,X
        sta  (rRX),y                         ; AF3D 91 01
        ldy  #73                             ; AF3F A0 49                8E3A STY <<-8,X
        clc                                  ; AF41 18
        lda  rRY                             ; AF42 A5 03
        adc  #80                             ; AF44 69 50
        sta  (rRX),y                         ; AF46 91 01
        dey                                  ; AF48 88
        lda  rRY+1                           ; AF49 A5 04
        adc  #0                              ; AF4B 69 00
        sta  (rRX),y                         ; AF4D 91 01
        clc                                  ; AF4F 18                   8E3D STU pl_upper_code
        lda  rRU                             ; AF50 A5 05
        adc  #80                             ; AF52 69 50
        sta  pl_upper_code+1                 ; AF54 8D 29 31
        lda  rRU+1                           ; AF57 A5 06
        adc  #0                              ; AF59 69 00
        sta  pl_upper_code                   ; AF5B 8D 28 31
        ldy  #70                             ; AF5E A0 46                8E40 LDA <<-$0A,X
        lda  (rRX),y                         ; AF60 B1 01
        sta  item_y                          ; AF62 8D 66 31             8E42 STA item_y
        stz  rB                              ; AF65 64 00                8E45 CLRB
        ldy  #90                             ; AF67 A0 5A                8E46 STB <<$0A,X
        lda  rB                              ; AF69 A5 00
        sta  (rRX),y                         ; AF6B 91 01
        ldy  #82                             ; AF6D A0 52                8E48 STB <<2,X
        lda  rB                              ; AF6F A5 00
        sta  (rRX),y                         ; AF71 91 01
        ldy  #83                             ; AF73 A0 53                8E4A STB <<3,X
        lda  rB                              ; AF75 A5 00
        sta  (rRX),y                         ; AF77 91 01
        ldy  #89                             ; AF79 A0 59                8E4C STB <<9,X
        lda  rB                              ; AF7B A5 00
        sta  (rRX),y                         ; AF7D 91 01
        ldy  #84                             ; AF7F A0 54                8E4E STB <<4,X
        lda  rB                              ; AF81 A5 00
        sta  (rRX),y                         ; AF83 91 01
        ldy  #85                             ; AF85 A0 55                8E50 STB <<5,X
        lda  rB                              ; AF87 A5 00
        sta  (rRX),y                         ; AF89 91 01
        ldx  rB                              ; AF8B A6 00                8E52 STB pl_hit_by_shot
        stx  pl_hit_by_shot                  ; AF8D 8E 5D 31
        ldx  rB                              ; AF90 A6 00                8E55 STB pl_hit_event
        stx  pl_hit_event                    ; AF92 8E 32 31
        ldx  rB                              ; AF95 A6 00                8E58 STB cleared_3034
        stx  cleared_3034                    ; AF97 8E 34 30
        lda  #$20                            ; AF9A A9 20                8E5B LDA #$20
        sta  pl_hit_grace                    ; AF9C 8D 58 31             8E5D STA pl_hit_grace
loc_AF9F:
        rts                                  ; AF9F 60                   8E60 RTS

; ---- player_take_hit for a held item (item_mode 2 uses the normal path).
player_take_hit_item:
        lda  item_mode                       ; AFA0 AD 63 31             8E61 LDA item_mode
        cmp  #$02                            ; AFA3 C9 02                8E64 CMPA #$02
        bne  loc_AFAA                        ; AFA5 D0 03                8E66 BNE loc_8E6B
        jmp  loc_A119                        ; AFA7 4C 19 A1             8E68 JMP loc_8644
loc_AFAA:
        ldx  #<(pl_dead-80)                  ; AFAA A2 C0                8E6B LDX #pl_dead
        stx  rRX                             ; AFAC 86 01
        ldx  #>(pl_dead-80)                  ; AFAE A2 30
        stx  rRX+1                           ; AFB0 86 02
        lda  pl_hit_by_shot                  ; AFB2 AD 5D 31             8E6E LDA pl_hit_by_shot
        beq  itm_take_hit_check              ; AFB5 F0 1B                8E71 BEQ itm_take_hit_check
        jsr  snd_sfx_14                      ; AFB7 20 71 F9             8E73 JSR snd_sfx_14
        ldx  #<($0280)                       ; AFBA A2 80                8E76 LDD #$0280
        stx  rB                              ; AFBC 86 00
        lda  #>($0280)                       ; AFBE A9 02
        ldy  #92                             ; AFC0 A0 5C                8E79 STD <<$0C,X
        sta  (rRX),y                         ; AFC2 91 01
        iny                                  ; AFC4 C8
        lda  rB                              ; AFC5 A5 00
        sta  (rRX),y                         ; AFC7 91 01
        lda  #$01                            ; AFC9 A9 01                8E7B LDA #$01
        ldy  #82                             ; AFCB A0 52                8E7D STA <<2,X
        sta  (rRX),y                         ; AFCD 91 01
        jmp  itm_fall_start                  ; AFCF 4C B9 AD             8E7F JMP itm_fall_start
itm_take_hit_check:
        ldy  #65                             ; AFD2 A0 41                8E82 LDA <<-$0F,X
        lda  (rRX),y                         ; AFD4 B1 01
        cmp  #$03                            ; AFD6 C9 03                8E84 CMPA #$03
        bne  loc_AFDD                        ; AFD8 D0 03                8E86 LBEQ player_die_item
        jmp  player_die_item                 ; AFDA 4C 86 B1
loc_AFDD:
        ldy  #90                             ; AFDD A0 5A                8E8A LDA <<$0A,X
        lda  (rRX),y                         ; AFDF B1 01
        bne  itm_hit_stagger                 ; AFE1 D0 32                8E8C BNE itm_hit_stagger
        lda  #$10                            ; AFE3 A9 10                8E8E LDA #$10
        ldy  #89                             ; AFE5 A0 59                8E90 STA <<9,X
        sta  (rRX),y                         ; AFE7 91 01
        sta  item_on                         ; AFE9 8D 60 31             8E92 STA item_on
        stz  pl_limb_on                      ; AFEC 9C 40 31             8E95 CLR pl_limb_on
        ldx  #<($1F17)                       ; AFEF A2 17                8E98 LDD #$1F17
        stx  rB                              ; AFF1 86 00
        lda  #>($1F17)                       ; AFF3 A9 1F
        ldy  #72                             ; AFF5 A0 48                8E9B STA <<-8,X
        sta  (rRX),y                         ; AFF7 91 01
        ldx  rB                              ; AFF9 A6 00                8E9D STB pl_upper_code
        stx  pl_upper_code                   ; AFFB 8E 28 31
        jsr  snd_sfx_0a                      ; AFFE 20 E2 F8             8EA0 JSR snd_sfx_0a
        ldy  #65                             ; B001 A0 41                8EA3 INC <<-$0F,X
        lda  (rRX),y                         ; B003 B1 01
        inc  a                               ; B005 1A
        sta  (rRX),y                         ; B006 91 01
        lda  #$0A                            ; B008 A9 0A                8EA5 LDA #$0A
        ldy  #90                             ; B00A A0 5A                8EA7 STA <<$0A,X
        sta  (rRX),y                         ; B00C 91 01
        ldy  #83                             ; B00E A0 53                8EA9 STA <<3,X
        sta  (rRX),y                         ; B010 91 01
        jsr  damage_popup                    ; B012 20 10 8E             8EAB JSR damage_popup
itm_hit_stagger:
        ldy  #89                             ; B015 A0 59                8EAE LDA <<9,X
        lda  (rRX),y                         ; B017 B1 01
        cmp  #$08                            ; B019 C9 08                8EB0 CMPA #$08
        bcs  loc_B020                        ; B01B B0 03                8EB2 BCS itm_stagger_tick
        jmp  itm_stagger_tick                ; B01D 4C 08 B1
loc_B020:
        lda  hurry_active                    ; B020 AD 68 30             8EB4 LDA hurry_active
        bne  loc_B02C                        ; B023 D0 07                8EB7 BNE loc_8EBE
        ldy  #68                             ; B025 A0 44                8EB9 LDA <<-$0C,X
        lda  (rRX),y                         ; B027 B1 01
        sta  spr33E0_x                       ; B029 8D E4 33             8EBB STA spr33E0_x
loc_B02C:
        ldy  #81                             ; B02C A0 51                8EBE LDA <<1,X
        lda  (rRX),y                         ; B02E B1 01
        bne  itm_knock_left                  ; B030 D0 5C                8EC0 BNE itm_knock_left
itm_knock_right:
        cla                                  ; B032 62                   8EC2 CLRA
        ldy  #77                             ; B033 A0 4D                8EC3 STA <<-3,X
        sta  (rRX),y                         ; B035 91 01
        ldy  #81                             ; B037 A0 51                8EC5 STA <<1,X
        sta  (rRX),y                         ; B039 91 01
        ldy  #69                             ; B03B A0 45                8EC7 LDD <<-$0C,X
        lda  (rRX),y                         ; B03D B1 01
        sta  rB                              ; B03F 85 00
        dey                                  ; B041 88
        lda  (rRX),y                         ; B042 B1 01
        sta  camera_target_x                 ; B044 8D D2 2A             8EC9 STA <camera_target_x
        cmp  #$E7                            ; B047 C9 E7                8ECB CMPA #$E7
        beq  loc_B04D                        ; B049 F0 02                8ECD BHI itm_knock_left
        bcs  itm_knock_left                  ; B04B B0 41
loc_B04D:
        tax                                  ; B04D AA                   8ECF ADDD #$0300
        clc                                  ; B04E 18
        lda  rB                              ; B04F A5 00
        adc  #<($0300)                       ; B051 69 00
        sta  rB                              ; B053 85 00
        txa                                  ; B055 8A
        adc  #>($0300)                       ; B056 69 03
        ldy  #68                             ; B058 A0 44                8ED2 STD <<-$0C,X
        sta  (rRX),y                         ; B05A 91 01
        iny                                  ; B05C C8
        tax                                  ; B05D AA
        lda  rB                              ; B05E A5 00
        sta  (rRX),y                         ; B060 91 01
        sax                                  ; B062 22
        clc                                  ; B063 18                   8ED4 ADDA #$08
        adc  #$08                            ; B064 69 08
        sta  pl_upper_x                      ; B066 8D 24 31             8ED6 STD pl_upper_x
        ldx  rB                              ; B069 A6 00
        stx  pl_upper_x+1                    ; B06B 8E 25 31
        sec                                  ; B06E 38                   8ED9 SUBA #$10
        sbc  #$10                            ; B06F E9 10
        sta  item_x                          ; B071 8D 64 31             8EDB STD item_x
        ldx  rB                              ; B074 A6 00
        stx  item_x+1                        ; B076 8E 65 31
        ldy  #70                             ; B079 A0 46                8EDE LDA <<-$0A,X
        lda  (rRX),y                         ; B07B B1 01
        sta  item_y                          ; B07D 8D 66 31             8EE0 STA item_y
        lda  #$80                            ; B080 A9 80                8EE3 LDA #$80
        ldy  #73                             ; B082 A0 49                8EE5 STA <<-7,X
        sta  (rRX),y                         ; B084 91 01
        sta  pl_upper_attr                   ; B086 8D 29 31             8EE7 STA pl_upper_attr
        sta  pl_limb_attr                    ; B089 8D 49 31             8EEA STA pl_limb_attr
        bra  loc_B0E6                        ; B08C 80 58                8EED BRA loc_8F1A
itm_knock_left:
        lda  #$02                            ; B08E A9 02                8EEF LDA #$02
        ldy  #77                             ; B090 A0 4D                8EF1 STA <<-3,X
        sta  (rRX),y                         ; B092 91 01
        ldy  #81                             ; B094 A0 51                8EF3 STA <<1,X
        sta  (rRX),y                         ; B096 91 01
        ldy  #69                             ; B098 A0 45                8EF5 LDD <<-$0C,X
        lda  (rRX),y                         ; B09A B1 01
        sta  rB                              ; B09C 85 00
        dey                                  ; B09E 88
        lda  (rRX),y                         ; B09F B1 01
        sta  camera_target_x                 ; B0A1 8D D2 2A             8EF7 STA <camera_target_x
        cmp  #$18                            ; B0A4 C9 18                8EF9 CMPA #$18
        bcc  itm_knock_right                 ; B0A6 90 8A                8EFB BCS itm_knock_right
        tax                                  ; B0A8 AA                   8EFD SUBD #$0300
        sec                                  ; B0A9 38
        lda  rB                              ; B0AA A5 00
        sbc  #<($0300)                       ; B0AC E9 00
        sta  rB                              ; B0AE 85 00
        txa                                  ; B0B0 8A
        sbc  #>($0300)                       ; B0B1 E9 03
        ldy  #68                             ; B0B3 A0 44                8F00 STD <<-$0C,X
        sta  (rRX),y                         ; B0B5 91 01
        iny                                  ; B0B7 C8
        tax                                  ; B0B8 AA
        lda  rB                              ; B0B9 A5 00
        sta  (rRX),y                         ; B0BB 91 01
        sax                                  ; B0BD 22
        sec                                  ; B0BE 38                   8F02 SUBA #$08
        sbc  #$08                            ; B0BF E9 08
        sta  pl_upper_x                      ; B0C1 8D 24 31             8F04 STD pl_upper_x
        ldx  rB                              ; B0C4 A6 00
        stx  pl_upper_x+1                    ; B0C6 8E 25 31
        sec                                  ; B0C9 38                   8F07 SUBA #$10
        sbc  #$10                            ; B0CA E9 10
        sta  item_x                          ; B0CC 8D 64 31             8F09 STD item_x
        ldx  rB                              ; B0CF A6 00
        stx  item_x+1                        ; B0D1 8E 65 31
        ldy  #70                             ; B0D4 A0 46                8F0C LDA <<-$0A,X
        lda  (rRX),y                         ; B0D6 B1 01
        sta  item_y                          ; B0D8 8D 66 31             8F0E STA item_y
        cla                                  ; B0DB 62                   8F11 CLRA
        ldy  #73                             ; B0DC A0 49                8F12 STA <<-7,X
        sta  (rRX),y                         ; B0DE 91 01
        sta  pl_upper_attr                   ; B0E0 8D 29 31             8F14 STA pl_upper_attr
        sta  pl_limb_attr                    ; B0E3 8D 49 31             8F17 STA pl_limb_attr
loc_B0E6:
        jsr  find_floor_for_object           ; B0E6 20 83 BF             8F1A JSR find_floor_for_object
        bcs  itm_stagger_tick                ; B0E9 B0 1D                8F1D BCS itm_stagger_tick
        stz  rB                              ; B0EB 64 00                8F1F CLRB
        ldy  #90                             ; B0ED A0 5A                8F20 STB <<$0A,X
        lda  rB                              ; B0EF A5 00
        sta  (rRX),y                         ; B0F1 91 01
        ldy  #86                             ; B0F3 A0 56                8F22 STB <<6,X
        lda  rB                              ; B0F5 A5 00
        sta  (rRX),y                         ; B0F7 91 01
        ldy  #89                             ; B0F9 A0 59                8F24 STB <<9,X
        lda  rB                              ; B0FB A5 00
        sta  (rRX),y                         ; B0FD 91 01
        ldy  #81                             ; B0FF A0 51                8F26 STB <<1,X
        lda  rB                              ; B101 A5 00
        sta  (rRX),y                         ; B103 91 01
        jmp  itm_tumble                      ; B105 4C D9 AC             8F28 JMP itm_tumble
itm_stagger_tick:
        ldy  #89                             ; B108 A0 59                8F2B DEC <<9,X
        lda  (rRX),y                         ; B10A B1 01
        dec  a                               ; B10C 3A
        sta  (rRX),y                         ; B10D 91 01
        ldy  #89                             ; B10F A0 59                8F2D LDA <<9,X
        lda  (rRX),y                         ; B111 B1 01
        cmp  #$08                            ; B113 C9 08                8F2F CMPA #$08
        beq  loc_B119                        ; B115 F0 02                8F31 BHI loc_8F77
        bcs  loc_B185                        ; B117 B0 6C
loc_B119:
        lda  frame_count_lo                  ; B119 AD 20 2A             8F33 LDA <frame_count_lo
        and  #$04                            ; B11C 29 04                8F35 ANDA #$04
        beq  loc_B130                        ; B11E F0 10                8F37 BEQ loc_8F44
        ldx  #$80                            ; B120 A2 80                8F39 LDB #$80
        stx  rB                              ; B122 86 00
        ldy  #68                             ; B124 A0 44                8F3B LDA <<-$0C,X
        lda  (rRX),y                         ; B126 B1 01
        clc                                  ; B128 18                   8F3D ADDA #$08
        adc  #$08                            ; B129 69 08
        sta  pl_upper_x                      ; B12B 8D 24 31             8F3F STA pl_upper_x
        bra  loc_B13C                        ; B12E 80 0C                8F42 BRA loc_8F4D
loc_B130:
        stz  rB                              ; B130 64 00                8F44 LDB #$00
        ldy  #68                             ; B132 A0 44                8F46 LDA <<-$0C,X
        lda  (rRX),y                         ; B134 B1 01
        sec                                  ; B136 38                   8F48 SUBA #$08
        sbc  #$08                            ; B137 E9 08
        sta  pl_upper_x                      ; B139 8D 24 31             8F4A STA pl_upper_x
loc_B13C:
        ldy  #73                             ; B13C A0 49                8F4D STB <<-7,X
        lda  rB                              ; B13E A5 00
        sta  (rRX),y                         ; B140 91 01
        ldx  rB                              ; B142 A6 00                8F4F STB pl_upper_attr
        stx  pl_upper_attr                   ; B144 8E 29 31
        ldy  #89                             ; B147 A0 59                8F52 LDA <<9,X
        lda  (rRX),y                         ; B149 B1 01
        bne  loc_B185                        ; B14B D0 38                8F54 BNE loc_8F77
        ldx  #<($0F07)                       ; B14D A2 07                8F56 LDD #$0F07
        stx  rB                              ; B14F 86 00
        lda  #>($0F07)                       ; B151 A9 0F
        ldy  #72                             ; B153 A0 48                8F59 STA <<-8,X
        sta  (rRX),y                         ; B155 91 01
        ldx  rB                              ; B157 A6 00                8F5B STB pl_upper_code
        stx  pl_upper_code                   ; B159 8E 28 31
        ldy  #68                             ; B15C A0 44                8F5E LDA <<-$0C,X
        lda  (rRX),y                         ; B15E B1 01
        sta  pl_upper_x                      ; B160 8D 24 31             8F60 STA pl_upper_x
        ldy  #86                             ; B163 A0 56                8F63 STA <<6,X
        sta  (rRX),y                         ; B165 91 01
        cla                                  ; B167 62                   8F65 CLRA
        ldy  #90                             ; B168 A0 5A                8F66 STA <<$0A,X
        sta  (rRX),y                         ; B16A 91 01
        ldy  #89                             ; B16C A0 59                8F68 STA <<9,X
        sta  (rRX),y                         ; B16E 91 01
        ldy  #83                             ; B170 A0 53                8F6A STA <<3,X
        sta  (rRX),y                         ; B172 91 01
        ldy  #81                             ; B174 A0 51                8F6C STA <<1,X
        sta  (rRX),y                         ; B176 91 01
        ldy  #84                             ; B178 A0 54                8F6E STA <<4,X
        sta  (rRX),y                         ; B17A 91 01
        ldy  #85                             ; B17C A0 55                8F70 STA <<5,X
        sta  (rRX),y                         ; B17E 91 01
        lda  #$20                            ; B180 A9 20                8F72 LDA #$20
        sta  pl_hit_grace                    ; B182 8D 58 31             8F74 STA pl_hit_grace
loc_B185:
        rts                                  ; B185 60                   8F77 RTS
player_die_item:
        stz  rB                              ; B186 64 00                8F78 LDD #$0100
        lda  #>($0100)                       ; B188 A9 01
        sta  round_end_flag                  ; B18A 8D C2 2A             8F7B STA <round_end_flag
        lda  boss_round                      ; B18D AD 98 2A             8F7D LDA <boss_round
        cmp  #$02                            ; B190 C9 02                8F7F CMPA #$02
        bne  loc_B199                        ; B192 D0 05                8F81 BNE loc_8F85
        ldx  rB                              ; B194 A6 00                8F83 STB <boss_round
        stx  boss_round                      ; B196 8E 98 2A
loc_B199:
        cla                                  ; B199 62                   8F85 CLRA
        sta  item_on                         ; B19A 8D 60 31             8F86 STA item_on
        sta  contact_lock                    ; B19D 8D 32 30             8F89 STA contact_lock
        rts                                  ; B1A0 60                   8F8C RTS
        jmp  player_take_hit_item            ; B1A1 4C A0 AF             8F8D JMP player_take_hit_item   ; unreachable (no reference found)
        bra  player_die_item                 ; B1A4 80 E0                8F90 BRA player_die_item   ; unreachable (no reference found)
