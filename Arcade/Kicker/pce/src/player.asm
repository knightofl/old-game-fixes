; player - banks 1-5 at $4000-$DFFF, starts at $8216
        .segment "GAME"

; ---- round_init_layout1: stage_setup_tbl entry for stage_x2 = 2 only.
; Presets byte pairs ($80,$40) ($50,$40) ($20,$40) at $3048/$304B/$304E (never read back at runtime), then common init.
; Purpose unknown: no reader in the listing and none at runtime.
round_init_layout1:
        ldx  #<(layout_pairs_m1-80)          ; 8216 A2 F7                74B4 LDU #layout_pairs_m1
        stx  rRU                             ; 8218 86 05
        ldx  #>(layout_pairs_m1-80)          ; 821A A2 2F
        stx  rRU+1                           ; 821C 86 06
        ldx  #<($8040)                       ; 821E A2 40                74B7 LDD #$8040
        stx  rB                              ; 8220 86 00
        lda  #>($8040)                       ; 8222 A9 80
        ldy  #81                             ; 8224 A0 51                74BA STA <<1,U
        sta  (rRU),y                         ; 8226 91 05
        ldy  #82                             ; 8228 A0 52                74BC STB <<2,U
        lda  rB                              ; 822A A5 00
        sta  (rRU),y                         ; 822C 91 05
        ldy  #85                             ; 822E A0 55                74BE STB <<5,U
        lda  rB                              ; 8230 A5 00
        sta  (rRU),y                         ; 8232 91 05
        ldy  #88                             ; 8234 A0 58                74C0 STB <<8,U
        lda  rB                              ; 8236 A5 00
        sta  (rRU),y                         ; 8238 91 05
        ldx  #<($5020)                       ; 823A A2 20                74C2 LDD #$5020
        stx  rB                              ; 823C 86 00
        lda  #>($5020)                       ; 823E A9 50
        ldy  #84                             ; 8240 A0 54                74C5 STA <<4,U
        sta  (rRU),y                         ; 8242 91 05
        ldy  #87                             ; 8244 A0 57                74C7 STB <<7,U
        lda  rB                              ; 8246 A5 00
        sta  (rRU),y                         ; 8248 91 05
        bra  round_init_enemies              ; 824A 80 00                74C9 BRA round_init_enemies

; ---- round_init_enemies: place the on-screen enemies at round start.
; Up to 5 enemies (3 in a boss round), limited by enemies_left. Each enemy is $40 bytes
; (two sprite records, X register = base+$10), starting at base $31A0.
round_init_enemies:
        lda  boss_round                      ; 824C AD 98 2A             74CB LDA <boss_round
        cmp  #$01                            ; 824F C9 01                74CD CMPA #$01
        bne  loc_825C                        ; 8251 D0 09                74CF BNE loc_74D8
        jsr  init_boss                       ; 8253 20 E1 44             74D1 JSR init_boss   ; boss round: set up the boss
        ldx  #$03                            ; 8256 A2 03                74D4 LDB #$03
        stx  rB                              ; 8258 86 00
        bra  loc_8260                        ; 825A 80 04                74D6 BRA loc_74DA
loc_825C:
        ldx  #$05                            ; 825C A2 05                74D8 LDB #$05
        stx  rB                              ; 825E 86 00
loc_8260:
        ldx  rB                              ; 8260 A6 00                74DA CMPB <enemies_left
        cpx  enemies_left                    ; 8262 EC 87 2A
        bcc  loc_8273                        ; 8265 90 0C                74DC BLS loc_74E4
        beq  loc_8273                        ; 8267 F0 0A
        ldx  enemies_left                    ; 8269 AE 87 2A             74DE LDB <enemies_left
        stx  rB                              ; 826C 86 00
        bne  loc_8273                        ; 826E D0 03                74E0 LBEQ loc_7576
        jmp  loc_83D2                        ; 8270 4C D2 83
loc_8273:
        ldx  rB                              ; 8273 A6 00                74E4 STB <tmp_51
        stx  tmp_51                          ; 8275 8E 51 2A
        ldx  #<(enemy_ix-80)                 ; 8278 A2 60                74E6 LDX #enemy_ix
        stx  rRX                             ; 827A 86 01
        ldx  #>(enemy_ix-80)                 ; 827C A2 31
        stx  rRX+1                           ; 827E 86 02
        ldx  #<(spawn_pos_tbl-80)            ; 8280 A2 D8                74E9 LDY #spawn_pos_tbl   ; (X, Y) start position per enemy
        stx  rRY                             ; 8282 86 03
        ldx  #>(spawn_pos_tbl-80)            ; 8284 A2 CE
        stx  rRY+1                           ; 8286 86 04
loc_8288:
        ldy  #81                             ; 8288 A0 51                74ED LDD ,Y++
        lda  (rRY),y                         ; 828A B1 03
        sta  rB                              ; 828C 85 00
        dey                                  ; 828E 88
        lda  (rRY),y                         ; 828F B1 03
        tax                                  ; 8291 AA
        clc                                  ; 8292 18
        lda  rRY                             ; 8293 A5 03
        adc  #2                              ; 8295 69 02
        sta  rRY                             ; 8297 85 03
        bcc  loc_829D                        ; 8299 90 02
        inc  rRY+1                           ; 829B E6 04
loc_829D:
        txa                                  ; 829D 8A
        ldy  #68                             ; 829E A0 44                74EF STA <<-$0C,X
        sta  (rRX),y                         ; 82A0 91 01
        ldy  #100                            ; 82A2 A0 64                74F1 STA <$14,X
        sta  (rRX),y                         ; 82A4 91 01
        ldy  #70                             ; 82A6 A0 46                74F4 STB <<-$0A,X
        lda  rB                              ; 82A8 A5 00
        sta  (rRX),y                         ; 82AA 91 01
        ldy  #85                             ; 82AC A0 55                74F6 STB <<5,X
        lda  rB                              ; 82AE A5 00
        sta  (rRX),y                         ; 82B0 91 01
        lda  rB                              ; 82B2 A5 00                74F8 ADDB #$10
        clc                                  ; 82B4 18
        adc  #$10                            ; 82B5 69 10
        sta  rB                              ; 82B7 85 00
        ldy  #102                            ; 82B9 A0 66                74FA STB <$16,X
        lda  rB                              ; 82BB A5 00
        sta  (rRX),y                         ; 82BD 91 01
        ldy  #64                             ; 82BF A0 40                74FD INC <<-$10,X   ; activate both sprite records
        lda  (rRX),y                         ; 82C1 B1 01
        inc  a                               ; 82C3 1A
        sta  (rRX),y                         ; 82C4 91 01
        ldy  #96                             ; 82C6 A0 60                74FF INC <$10,X
        lda  (rRX),y                         ; 82C8 B1 01
        inc  a                               ; 82CA 1A
        sta  (rRX),y                         ; 82CB 91 01
        stz  rB                              ; 82CD 64 00                7502 LDD #$0000
        lda  #>($0000)                       ; 82CF A9 00
        ldy  #65                             ; 82D1 A0 41                7505 STD <<-$0F,X
        sta  (rRX),y                         ; 82D3 91 01
        iny                                  ; 82D5 C8
        tax                                  ; 82D6 AA
        lda  rB                              ; 82D7 A5 00
        sta  (rRX),y                         ; 82D9 91 01
        sax                                  ; 82DB 22
        ldy  #67                             ; 82DC A0 43                7507 STA <<-$0D,X
        sta  (rRX),y                         ; 82DE 91 01
        ldy  #78                             ; 82E0 A0 4E                7509 STD <<-2,X
        sta  (rRX),y                         ; 82E2 91 01
        iny                                  ; 82E4 C8
        tax                                  ; 82E5 AA
        lda  rB                              ; 82E6 A5 00
        sta  (rRX),y                         ; 82E8 91 01
        sax                                  ; 82EA 22
        ldy  #80                             ; 82EB A0 50                750B STD ,X
        sta  (rRX),y                         ; 82ED 91 01
        iny                                  ; 82EF C8
        tax                                  ; 82F0 AA
        lda  rB                              ; 82F1 A5 00
        sta  (rRX),y                         ; 82F3 91 01
        sax                                  ; 82F5 22
        ldy  #88                             ; 82F6 A0 58                750D STA <<8,X
        sta  (rRX),y                         ; 82F8 91 01
        ldy  #120                            ; 82FA A0 78                750F STA <$28,X
        sta  (rRX),y                         ; 82FC 91 01
        inc  a                               ; 82FE 1A                   7512 INCA
        ldy  #77                             ; 82FF A0 4D                7513 STA <<-3,X
        sta  (rRX),y                         ; 8301 91 01
        ldx  #<($8080)                       ; 8303 A2 80                7515 LDD #$8080
        stx  rB                              ; 8305 86 00
        lda  #>($8080)                       ; 8307 A9 80
        ldy  #86                             ; 8309 A0 56                7518 STD <<6,X
        sta  (rRX),y                         ; 830B 91 01
        iny                                  ; 830D C8
        lda  rB                              ; 830E A5 00
        sta  (rRX),y                         ; 8310 91 01
        lda  #$02                            ; 8312 A9 02                751A LDA #$02
        ldy  #95                             ; 8314 A0 5F                751C STA <<$0F,X
        sta  (rRX),y                         ; 8316 91 01
        ldx  rRX+1                           ; 8318 A6 02                751E CMPX #$31B0   ; first enemy is marked (+$14 = 7): hitting it releases the item
        cpx  #>($31B0-80)                    ; 831A E0 31
        bne  loc_8322                        ; 831C D0 04
        ldx  rRX                             ; 831E A6 01
        cpx  #<($31B0-80)                    ; 8320 E0 60
loc_8322:
        bne  loc_832A                        ; 8322 D0 06                7521 BNE loc_7527
        lda  #$07                            ; 8324 A9 07                7523 LDA #$07
        ldy  #84                             ; 8326 A0 54                7525 STA <<4,X
        sta  (rRX),y                         ; 8328 91 01
loc_832A:
        ldx  rRY                             ; 832A A6 03                7527 PSHS Y
        phx                                  ; 832C DA
        ldx  rRY+1                           ; 832D A6 04
        phx                                  ; 832F DA
        jsr  set_anim_from_state             ; 8330 20 A7 FA             7529 JSR set_anim_from_state
        plx                                  ; 8333 FA                   752C PULS Y
        stx  rRY+1                           ; 8334 86 04
        plx                                  ; 8336 FA
        stx  rRY                             ; 8337 86 03
        tax                                  ; 8339 AA                   752E LEAX <$40,X
        clc                                  ; 833A 18
        lda  rRX                             ; 833B A5 01
        adc  #64                             ; 833D 69 40
        sta  rRX                             ; 833F 85 01
        bcc  loc_8345                        ; 8341 90 02
        inc  rRX+1                           ; 8343 E6 02
loc_8345:
        txa                                  ; 8345 8A
        dec  tmp_51                          ; 8346 CE 51 2A             7531 DEC <tmp_51
        beq  loc_834E                        ; 8349 F0 03                7533 BNE loc_74ED
        jmp  loc_8288                        ; 834B 4C 88 82
loc_834E:
        jsr  assign_enemy_attr2              ; 834E 20 D3 83             7535 JSR assign_enemy_attr2   ; assign second per-type attribute, then fall into type assignment

; ---- assign_enemy_types: distribute enemy types over the active slots.
; Difficulty record (get_difficulty_record) byte 0 selects an 8-byte count list in formation_behaviour_tbl:
; entry n = how many enemies get type n (stored at slot +$12).
assign_enemy_types:
        ldx  #<(enemy_ix-80)                 ; 8351 A2 60                7538 LDX #enemy_ix
        stx  rRX                             ; 8353 86 01
        ldx  #>(enemy_ix-80)                 ; 8355 A2 31
        stx  rRX+1                           ; 8357 86 02
        jsr  get_difficulty_record           ; 8359 20 12 49             753B JSR get_difficulty_record
        ldy  #80                             ; 835C A0 50                753E LDA ,U
        lda  (rRU),y                         ; 835E B1 05
        ldx  #$08                            ; 8360 A2 08                7540 LDB #$08
        stx  rB                              ; 8362 86 00
        jsr  mul8                            ; 8364 20 D4 E5             7542 MUL
        ldx  #<(formation_behaviour_tbl-80)  ; 8367 A2 BF                7543 LDU #formation_behaviour_tbl
        stx  rRU                             ; 8369 86 05
        ldx  #>(formation_behaviour_tbl-80)  ; 836B A2 D5
        stx  rRU+1                           ; 836D 86 06
        tax                                  ; 836F AA                   7546 LEAU D,U
        clc                                  ; 8370 18
        lda  rB                              ; 8371 A5 00
        adc  rRU                             ; 8373 65 05
        sta  rRU                             ; 8375 85 05
        txa                                  ; 8377 8A
        adc  rRU+1                           ; 8378 65 06
        sta  rRU+1                           ; 837A 85 06
        ldx  #$03                            ; 837C A2 03                7548 LDB #$03
        stx  rB                              ; 837E 86 00
        lda  boss_round                      ; 8380 AD 98 2A             754A LDA <boss_round
        cmp  #$01                            ; 8383 C9 01                754C CMPA #$01
        beq  loc_838B                        ; 8385 F0 04                754E BEQ loc_7552
        ldx  #$05                            ; 8387 A2 05                7550 LDB #$05
        stx  rB                              ; 8389 86 00
loc_838B:
        ldx  rB                              ; 838B A6 00                7552 STB <tmp_50
        stx  tmp_50                          ; 838D 8E 50 2A
        stz  rB                              ; 8390 64 00                7554 CLRB
loc_8392:
        ldy  #80                             ; 8392 A0 50                7555 LDA ,U+
        lda  (rRU),y                         ; 8394 B1 05
        inc  rRU                             ; 8396 E6 05
        bne  loc_839C                        ; 8398 D0 02
        inc  rRU+1                           ; 839A E6 06
loc_839C:
        sta  tmp_51                          ; 839C 8D 51 2A             7557 STA <tmp_51
        ora  #0                              ; 839F 09 00
        beq  loc_83CE                        ; 83A1 F0 2B                7559 BEQ loc_7573
loc_83A3:
        lda  assign_all_slots                ; 83A3 AD 3F 30             755B LDA assign_all_slots   ; include inactive slots when assign_all_slots is set
        bne  loc_83AE                        ; 83A6 D0 06                755E BNE loc_7564
        ldy  #64                             ; 83A8 A0 40                7560 LDA <<-$10,X
        lda  (rRX),y                         ; 83AA B1 01
        beq  loc_83B7                        ; 83AC F0 09                7562 BEQ loc_7568
loc_83AE:
        ldy  #82                             ; 83AE A0 52                7564 STB <<2,X
        lda  rB                              ; 83B0 A5 00
        sta  (rRX),y                         ; 83B2 91 01
        dec  tmp_51                          ; 83B4 CE 51 2A             7566 DEC <tmp_51
loc_83B7:
        tax                                  ; 83B7 AA                   7568 LEAX <$40,X
        clc                                  ; 83B8 18
        lda  rRX                             ; 83B9 A5 01
        adc  #64                             ; 83BB 69 40
        sta  rRX                             ; 83BD 85 01
        bcc  loc_83C3                        ; 83BF 90 02
        inc  rRX+1                           ; 83C1 E6 02
loc_83C3:
        txa                                  ; 83C3 8A
        dec  tmp_50                          ; 83C4 CE 50 2A             756B DEC <tmp_50
        beq  loc_83D2                        ; 83C7 F0 09                756D BEQ loc_7576
        ldx  tmp_51                          ; 83C9 AE 51 2A             756F TST <tmp_51
        bne  loc_83A3                        ; 83CC D0 D5                7571 BNE loc_755B
loc_83CE:
        inc  rB                              ; 83CE E6 00                7573 INCB
        bra  loc_8392                        ; 83D0 80 C0                7574 BRA loc_7555
loc_83D2:
        rts                                  ; 83D2 60                   7576 RTS

; ---- assign_enemy_attr2: same scheme with difficulty record byte 1 and 7-byte
; lists in formation_attack_tbl; stores at slot +$13. That byte is the attack style ($9325).
assign_enemy_attr2:
        ldx  #<(enemy_ix-80)                 ; 83D3 A2 60                7577 LDX #enemy_ix
        stx  rRX                             ; 83D5 86 01
        ldx  #>(enemy_ix-80)                 ; 83D7 A2 31
        stx  rRX+1                           ; 83D9 86 02
        jsr  get_difficulty_record           ; 83DB 20 12 49             757A JSR get_difficulty_record
        ldy  #81                             ; 83DE A0 51                757D LDA <<1,U
        lda  (rRU),y                         ; 83E0 B1 05
        ldx  #$07                            ; 83E2 A2 07                757F LDB #$07
        stx  rB                              ; 83E4 86 00
        jsr  mul8                            ; 83E6 20 D4 E5             7581 MUL
        ldx  #<(formation_attack_tbl-80)     ; 83E9 A2 0F                7582 LDU #formation_attack_tbl
        stx  rRU                             ; 83EB 86 05
        ldx  #>(formation_attack_tbl-80)     ; 83ED A2 D6
        stx  rRU+1                           ; 83EF 86 06
        tax                                  ; 83F1 AA                   7585 LEAU D,U
        clc                                  ; 83F2 18
        lda  rB                              ; 83F3 A5 00
        adc  rRU                             ; 83F5 65 05
        sta  rRU                             ; 83F7 85 05
        txa                                  ; 83F9 8A
        adc  rRU+1                           ; 83FA 65 06
        sta  rRU+1                           ; 83FC 85 06
        ldx  #$03                            ; 83FE A2 03                7587 LDB #$03
        stx  rB                              ; 8400 86 00
        lda  boss_round                      ; 8402 AD 98 2A             7589 LDA <boss_round
        cmp  #$01                            ; 8405 C9 01                758B CMPA #$01
        beq  loc_840D                        ; 8407 F0 04                758D BEQ loc_7591
        ldx  #$05                            ; 8409 A2 05                758F LDB #$05
        stx  rB                              ; 840B 86 00
loc_840D:
        ldx  rB                              ; 840D A6 00                7591 STB <tmp_50
        stx  tmp_50                          ; 840F 8E 50 2A
        stz  rB                              ; 8412 64 00                7593 CLRB
loc_8414:
        ldy  #80                             ; 8414 A0 50                7594 LDA ,U+
        lda  (rRU),y                         ; 8416 B1 05
        inc  rRU                             ; 8418 E6 05
        bne  loc_841E                        ; 841A D0 02
        inc  rRU+1                           ; 841C E6 06
loc_841E:
        sta  tmp_51                          ; 841E 8D 51 2A             7596 STA <tmp_51
        ora  #0                              ; 8421 09 00
        beq  loc_8450                        ; 8423 F0 2B                7598 BEQ loc_75B2
loc_8425:
        lda  assign_all_slots                ; 8425 AD 3F 30             759A LDA assign_all_slots
        bne  loc_8430                        ; 8428 D0 06                759D BNE loc_75A3
        ldy  #64                             ; 842A A0 40                759F LDA <<-$10,X
        lda  (rRX),y                         ; 842C B1 01
        beq  loc_8439                        ; 842E F0 09                75A1 BEQ loc_75A7
loc_8430:
        ldy  #83                             ; 8430 A0 53                75A3 STB <<3,X
        lda  rB                              ; 8432 A5 00
        sta  (rRX),y                         ; 8434 91 01
        dec  tmp_51                          ; 8436 CE 51 2A             75A5 DEC <tmp_51
loc_8439:
        tax                                  ; 8439 AA                   75A7 LEAX <$40,X
        clc                                  ; 843A 18
        lda  rRX                             ; 843B A5 01
        adc  #64                             ; 843D 69 40
        sta  rRX                             ; 843F 85 01
        bcc  loc_8445                        ; 8441 90 02
        inc  rRX+1                           ; 8443 E6 02
loc_8445:
        txa                                  ; 8445 8A
        dec  tmp_50                          ; 8446 CE 50 2A             75AA DEC <tmp_50
        beq  loc_8454                        ; 8449 F0 09                75AC BEQ loc_75B5
        ldx  tmp_51                          ; 844B AE 51 2A             75AE TST <tmp_51
        bne  loc_8425                        ; 844E D0 D5                75B0 BNE loc_759A
loc_8450:
        inc  rB                              ; 8450 E6 00                75B2 INCB
        bra  loc_8414                        ; 8452 80 C0                75B3 BRA loc_7594
loc_8454:
        rts                                  ; 8454 60                   75B5 RTS

; ---- enemy_slot_reset: (re)initialise the enemy at X (both sprite records) at Y=$20.
; Called from the spawner code at $A4A4.
enemy_slot_reset:
        ldx  #$20                            ; 8455 A2 20                75B6 LDB #$20
        stx  rB                              ; 8457 86 00
        ldy  #85                             ; 8459 A0 55                75B8 STB <<5,X
        lda  rB                              ; 845B A5 00
        sta  (rRX),y                         ; 845D 91 01
        lda  rB                              ; 845F A5 00                75BA ADDB #$10
        clc                                  ; 8461 18
        adc  #$10                            ; 8462 69 10
        sta  rB                              ; 8464 85 00
        ldy  #102                            ; 8466 A0 66                75BC STB <$16,X
        lda  rB                              ; 8468 A5 00
        sta  (rRX),y                         ; 846A 91 01
        ldy  #64                             ; 846C A0 40                75BF INC <<-$10,X
        lda  (rRX),y                         ; 846E B1 01
        inc  a                               ; 8470 1A
        sta  (rRX),y                         ; 8471 91 01
        ldy  #96                             ; 8473 A0 60                75C1 INC <$10,X
        lda  (rRX),y                         ; 8475 B1 01
        inc  a                               ; 8477 1A
        sta  (rRX),y                         ; 8478 91 01
        stz  rB                              ; 847A 64 00                75C4 LDD #$0000
        lda  #>($0000)                       ; 847C A9 00
        ldy  #65                             ; 847E A0 41                75C7 STD <<-$0F,X
        sta  (rRX),y                         ; 8480 91 01
        iny                                  ; 8482 C8
        tax                                  ; 8483 AA
        lda  rB                              ; 8484 A5 00
        sta  (rRX),y                         ; 8486 91 01
        sax                                  ; 8488 22
        ldy  #67                             ; 8489 A0 43                75C9 STA <<-$0D,X
        sta  (rRX),y                         ; 848B 91 01
        ldy  #78                             ; 848D A0 4E                75CB STD <<-2,X
        sta  (rRX),y                         ; 848F 91 01
        iny                                  ; 8491 C8
        tax                                  ; 8492 AA
        lda  rB                              ; 8493 A5 00
        sta  (rRX),y                         ; 8495 91 01
        sax                                  ; 8497 22
        ldy  #80                             ; 8498 A0 50                75CD STD ,X
        sta  (rRX),y                         ; 849A 91 01
        iny                                  ; 849C C8
        tax                                  ; 849D AA
        lda  rB                              ; 849E A5 00
        sta  (rRX),y                         ; 84A0 91 01
        sax                                  ; 84A2 22
        ldy  #88                             ; 84A3 A0 58                75CF STA <<8,X
        sta  (rRX),y                         ; 84A5 91 01
        ldy  #120                            ; 84A7 A0 78                75D1 STA <$28,X
        sta  (rRX),y                         ; 84A9 91 01
        ldx  rRX+1                           ; 84AB A6 02                75D4 CMPX #$31B0   ; the first enemy slot keeps the item-carrier mark
        cpx  #>($31B0-80)                    ; 84AD E0 31
        bne  loc_84B5                        ; 84AF D0 04
        ldx  rRX                             ; 84B1 A6 01
        cpx  #<($31B0-80)                    ; 84B3 E0 60
loc_84B5:
        bne  loc_84B9                        ; 84B5 D0 02                75D7 BNE loc_75DB
        lda  #$07                            ; 84B7 A9 07                75D9 LDA #$07
loc_84B9:
        ldy  #84                             ; 84B9 A0 54                75DB STA <<4,X
        sta  (rRX),y                         ; 84BB 91 01
        ldx  #<(respawn_bytes_tbl-80)        ; 84BD A2 E2                75DD LDU #respawn_bytes_tbl
        stx  rRU                             ; 84BF 86 05
        ldx  #>(respawn_bytes_tbl-80)        ; 84C1 A2 CE
        stx  rRU+1                           ; 84C3 86 06
        inc  spawn_dir_cycle                 ; 84C5 EE 3B 30             75E0 INC spawn_dir_cycle   ; cycle through four initial direction pairs (respawn_bytes_tbl)
        lda  spawn_dir_cycle                 ; 84C8 AD 3B 30             75E3 LDA spawn_dir_cycle
        and  #$03                            ; 84CB 29 03                75E6 ANDA #$03
        asl  a                               ; 84CD 0A                   75E8 LSLA
        tax                                  ; 84CE AA                   75E9 LDD A,U
        clc                                  ; 84CF 18
        adc  #81                             ; 84D0 69 51
        tay                                  ; 84D2 A8
        txa                                  ; 84D3 8A
        lda  (rRU),y                         ; 84D4 B1 05
        sta  rB                              ; 84D6 85 00
        dey                                  ; 84D8 88
        lda  (rRU),y                         ; 84D9 B1 05
        ldy  #86                             ; 84DB A0 56                75EB STD <<6,X
        sta  (rRX),y                         ; 84DD 91 01
        iny                                  ; 84DF C8
        lda  rB                              ; 84E0 A5 00
        sta  (rRX),y                         ; 84E2 91 01
        cla                                  ; 84E4 62                   75ED CLRA
        inc  a                               ; 84E5 1A                   75EE INCA
        ldy  #77                             ; 84E6 A0 4D                75EF STA <<-3,X
        sta  (rRX),y                         ; 84E8 91 01
        jmp  set_anim_from_state             ; 84EA 4C A7 FA             75F1 JMP set_anim_from_state

; ---- init_spawner_records: fill the two records at $3050 from the per-stage table stage_door_ptr_tbl
; (per record: VRAM address at +3, byte at +6, word at +7).
init_spawner_records:
        ldx  #<(spawner_records-80)          ; 84ED A2 00                75F4 LDY #spawner_records
        stx  rRY                             ; 84EF 86 03
        ldx  #>(spawner_records-80)          ; 84F1 A2 30
        stx  rRY+1                           ; 84F3 86 04
        lda  stage_x2                        ; 84F5 AD B9 2A             75F8 LDA <stage_x2
        ldx  #<(stage_door_ptr_tbl-80)       ; 84F8 A2 EA                75FA LDU #stage_door_ptr_tbl
        stx  rRU                             ; 84FA 86 05
        ldx  #>(stage_door_ptr_tbl-80)       ; 84FC A2 CE
        stx  rRU+1                           ; 84FE 86 06
        tax                                  ; 8500 AA                   75FD LDU A,U
        clc                                  ; 8501 18
        adc  #81                             ; 8502 69 51
        tay                                  ; 8504 A8
        txa                                  ; 8505 8A
        lda  (rRU),y                         ; 8506 B1 05
        sec                                  ; 8508 38
        sbc  #80                             ; 8509 E9 50
        sta  rT                              ; 850B 85 09
        dey                                  ; 850D 88
        lda  (rRU),y                         ; 850E B1 05
        sbc  #0                              ; 8510 E9 00
        sta  rRU+1                           ; 8512 85 06
        lda  rT                              ; 8514 A5 09
        sta  rRU                             ; 8516 85 05
        lda  #$02                            ; 8518 A9 02                75FF LDA #$02
loc_851A:
        ldy  #81                             ; 851A A0 51                7601 LDX ,U++
        tax                                  ; 851C AA
        lda  (rRU),y                         ; 851D B1 05
        sec                                  ; 851F 38
        sbc  #80                             ; 8520 E9 50
        sta  rT                              ; 8522 85 09
        dey                                  ; 8524 88
        lda  (rRU),y                         ; 8525 B1 05
        sbc  #0                              ; 8527 E9 00
        sta  rRX+1                           ; 8529 85 02
        lda  rT                              ; 852B A5 09
        sta  rRX                             ; 852D 85 01
        sax                                  ; 852F 22
        tax                                  ; 8530 AA
        clc                                  ; 8531 18
        lda  rRU                             ; 8532 A5 05
        adc  #2                              ; 8534 69 02
        sta  rRU                             ; 8536 85 05
        bcc  loc_853C                        ; 8538 90 02
        inc  rRU+1                           ; 853A E6 06
loc_853C:
        txa                                  ; 853C 8A
        ldy  #84                             ; 853D A0 54                7603 STX <<3,Y
        tax                                  ; 853F AA
        clc                                  ; 8540 18
        lda  rRX                             ; 8541 A5 01
        adc  #80                             ; 8543 69 50
        sta  (rRY),y                         ; 8545 91 03
        dey                                  ; 8547 88
        lda  rRX+1                           ; 8548 A5 02
        adc  #0                              ; 854A 69 00
        sta  (rRY),y                         ; 854C 91 03
        sax                                  ; 854E 22
        ldy  #80                             ; 854F A0 50                7605 LDB ,U+
        tax                                  ; 8551 AA
        lda  (rRU),y                         ; 8552 B1 05
        sta  rB                              ; 8554 85 00
        sax                                  ; 8556 22
        inc  rRU                             ; 8557 E6 05
        bne  loc_855D                        ; 8559 D0 02
        inc  rRU+1                           ; 855B E6 06
loc_855D:
        ldy  #86                             ; 855D A0 56                7607 STB <<6,Y
        tax                                  ; 855F AA
        lda  rB                              ; 8560 A5 00
        sta  (rRY),y                         ; 8562 91 03
        sax                                  ; 8564 22
        ldy  #81                             ; 8565 A0 51                7609 LDX ,U++
        tax                                  ; 8567 AA
        lda  (rRU),y                         ; 8568 B1 05
        sec                                  ; 856A 38
        sbc  #80                             ; 856B E9 50
        sta  rT                              ; 856D 85 09
        dey                                  ; 856F 88
        lda  (rRU),y                         ; 8570 B1 05
        sbc  #0                              ; 8572 E9 00
        sta  rRX+1                           ; 8574 85 02
        lda  rT                              ; 8576 A5 09
        sta  rRX                             ; 8578 85 01
        sax                                  ; 857A 22
        tax                                  ; 857B AA
        clc                                  ; 857C 18
        lda  rRU                             ; 857D A5 05
        adc  #2                              ; 857F 69 02
        sta  rRU                             ; 8581 85 05
        bcc  loc_8587                        ; 8583 90 02
        inc  rRU+1                           ; 8585 E6 06
loc_8587:
        txa                                  ; 8587 8A
        ldy  #88                             ; 8588 A0 58                760B STX <<7,Y
        tax                                  ; 858A AA
        clc                                  ; 858B 18
        lda  rRX                             ; 858C A5 01
        adc  #80                             ; 858E 69 50
        sta  (rRY),y                         ; 8590 91 03
        dey                                  ; 8592 88
        lda  rRX+1                           ; 8593 A5 02
        adc  #0                              ; 8595 69 00
        sta  (rRY),y                         ; 8597 91 03
        sax                                  ; 8599 22
        tax                                  ; 859A AA                   760D LEAY <<$0B,Y
        clc                                  ; 859B 18
        lda  rRY                             ; 859C A5 03
        adc  #11                             ; 859E 69 0B
        sta  rRY                             ; 85A0 85 03
        bcc  loc_85A6                        ; 85A2 90 02
        inc  rRY+1                           ; 85A4 E6 04
loc_85A6:
        txa                                  ; 85A6 8A
        dec  a                               ; 85A7 3A                   760F DECA
        beq  loc_85AD                        ; 85A8 F0 03                7610 BNE loc_7601
        jmp  loc_851A                        ; 85AA 4C 1A 85
loc_85AD:
        rts                                  ; 85AD 60                   7612 RTS

; ---- player_frame_extra: player_update plus the calls to update_enemies and update_spawning.
player_frame_extra:
        jsr  player_update                   ; 85AE 20 B7 85             7613 JSR player_update
        jsr  update_enemies                  ; 85B1 20 C9 5E             7616 JSR update_enemies
        jmp  update_spawning                 ; 85B4 4C 38 59             7619 JMP update_spawning

; ---- player_update: per-frame player entry. Handles energy bar, item object, action state
; machine and the fly-by bonus object.
player_update:
        ldx  #<(pl_dead-80)                  ; 85B7 A2 C0                761C LDX #pl_dead
        stx  rRX                             ; 85B9 86 01
        ldx  #>(pl_dead-80)                  ; 85BB A2 30
        stx  rRX+1                           ; 85BD 86 02
        inc  a                               ; 85BF 1A                   761F INCA
        sta  pl_upper_on                     ; 85C0 8D 20 31             7620 STA pl_upper_on
        ldx  #<($0180)                       ; 85C3 A2 80                7623 LDD #$0180   ; walk speed while holding the thrown-type item
        stx  rB                              ; 85C5 86 00
        lda  #>($0180)                       ; 85C7 A9 01
        sta  pl_item_walk_speed              ; 85C9 8D 78 31             7626 STD pl_item_walk_speed
        ldx  rB                              ; 85CC A6 00
        stx  pl_item_walk_speed+1            ; 85CE 8E 79 31
        jsr  player_energy_and_item          ; 85D1 20 F0 86             7629 JSR player_energy_and_item
        ldy  #65                             ; 85D4 A0 41                762C LDA <<-$0F,X   ; one damage unit left: flash the player's colour
        lda  (rRX),y                         ; 85D6 B1 01
        cmp  #$03                            ; 85D8 C9 03                762E CMPA #$03
        bne  loc_860B                        ; 85DA D0 2F                7630 BNE loc_7650
        ldy  #73                             ; 85DC A0 49                7632 LDA <<-7,X
        lda  (rRX),y                         ; 85DE B1 01
        ora  #$02                            ; 85E0 09 02                7634 ORA #$02
        ldy  #73                             ; 85E2 A0 49                7636 STA <<-7,X
        sta  (rRX),y                         ; 85E4 91 01
        sta  pl_limb_attr                    ; 85E6 8D 49 31             7638 STA pl_limb_attr
        sta  pl_upper_attr                   ; 85E9 8D 29 31             763B STA pl_upper_attr
        ldx  frame_count_lo                  ; 85EC AE 20 2A             763E LDB <frame_count_lo
        stx  rB                              ; 85EF 86 00
        tax                                  ; 85F1 AA                   7640 ANDB #$04
        lda  rB                              ; 85F2 A5 00
        and  #$04                            ; 85F4 29 04
        sta  rB                              ; 85F6 85 00
        sax                                  ; 85F8 22
        beq  loc_860B                        ; 85F9 F0 10                7642 BEQ loc_7650
        ldy  #73                             ; 85FB A0 49                7644 LDA <<-7,X
        lda  (rRX),y                         ; 85FD B1 01
        and  #$FC                            ; 85FF 29 FC                7646 ANDA #$FC
        ldy  #73                             ; 8601 A0 49                7648 STA <<-7,X
        sta  (rRX),y                         ; 8603 91 01
        sta  pl_limb_attr                    ; 8605 8D 49 31             764A STA pl_limb_attr
        sta  pl_upper_attr                   ; 8608 8D 29 31             764D STA pl_upper_attr
loc_860B:
        inc  a                               ; 860B 1A                   7650 INCA
        sta  pl_body_on                      ; 860C 8D 00 31             7651 STA pl_body_on
        sta  pl_upper_on                     ; 860F 8D 20 31             7654 STA pl_upper_on
        lda  stage_phase                     ; 8612 AD 9A 2A             7657 LDA <stage_phase   ; fly-by bonus: skipped when stage_phase set or already used
        beq  loc_861A                        ; 8615 F0 03                7659 BNE loc_76D3
        jmp  loc_86C9                        ; 8617 4C C9 86
loc_861A:
        lda  flyby_state                     ; 861A AD 9B 2A             765B LDA <flyby_state
        cmp  #$02                            ; 861D C9 02                765D CMPA #$02
        bne  loc_8624                        ; 861F D0 03                765F BEQ loc_76D3
        jmp  loc_86C9                        ; 8621 4C C9 86
loc_8624:
        lda  flyby_active                    ; 8624 AD 34 31             7661 LDA flyby_active
        bne  flyby_move                      ; 8627 D0 54                7664 BNE flyby_move
        lda  special_hit_count               ; 8629 AD 33 31             7666 LDA special_hit_count   ; needs two hits on the first enemy
        cmp  #$02                            ; 862C C9 02                7669 CMPA #$02
        beq  loc_8633                        ; 862E F0 03                766B BNE loc_76D3
        jmp  loc_86C9                        ; 8630 4C C9 86
loc_8633:
        sta  flyby_sprite                    ; 8633 8D E0 32             766D STA flyby_sprite   ; spawn bonus object at the left edge, at player height + 8
        lda  #$10                            ; 8636 A9 10                7670 LDA #$10
        sta  boss_limb_x                     ; 8638 8D E4 32             7672 STA boss_limb_x
        lda  pl_y                            ; 863B AD 06 31             7675 LDA pl_y
        clc                                  ; 863E 18                   7678 ADDA #$08
        adc  #$08                            ; 863F 69 08
        sta  boss_limb_y                     ; 8641 8D E6 32             767A STA boss_limb_y
        sta  spr3300_y                       ; 8644 8D 06 33             767D STA spr3300_y
        lda  #$80                            ; 8647 A9 80                7680 LDA #$80
        sta  spr32E0_attr                    ; 8649 8D E9 32             7682 STA spr32E0_attr
        sta  spr3300_attr                    ; 864C 8D 09 33             7685 STA spr3300_attr
        lda  stage_in_loop                   ; 864F AD 79 2A             7688 LDA <stage_in_loop
        ldx  #<(stage_flyby_code_tbl-80)     ; 8652 A2 26                768A LDU #stage_flyby_code_tbl
        stx  rRU                             ; 8654 86 05
        ldx  #>(stage_flyby_code_tbl-80)     ; 8656 A2 CF
        stx  rRU+1                           ; 8658 86 06
        tax                                  ; 865A AA                   768D LDB A,U
        clc                                  ; 865B 18
        adc  #80                             ; 865C 69 50
        tay                                  ; 865E A8
        txa                                  ; 865F 8A
        lda  (rRU),y                         ; 8660 B1 05
        sta  rB                              ; 8662 85 00
        ldx  rB                              ; 8664 A6 00                768F STB spr32E0_code
        stx  spr32E0_code                    ; 8666 8E E8 32
        lda  #$01                            ; 8669 A9 01                7692 LDA #$01
        sta  flyby_active                    ; 866B 8D 34 31             7694 STA flyby_active
        sta  flyby_state                     ; 866E 8D 9B 2A             7697 STA <flyby_state
        ldx  #<($0405)                       ; 8671 A2 05                7699 LDD #$0405   ; score task (4) index 5
        stx  rB                              ; 8673 86 00
        lda  #>($0405)                       ; 8675 A9 04
        jsr  post_task                       ; 8677 20 37 FA             769C JSR post_task
        jsr  snd_sfx_15                      ; 867A 20 3A F9             769F JSR snd_sfx_15
flyby_move:
        ldx  boss_limb_x+1                   ; 867D AE E5 32             76A2 LDD boss_limb_x
        stx  rB                              ; 8680 86 00
        lda  boss_limb_x                     ; 8682 AD E4 32
        cmp  #$E8                            ; 8685 C9 E8                76A5 CMPA #$E8
        beq  loc_868B                        ; 8687 F0 02                76A7 BHI flyby_end
        bcs  flyby_end                       ; 8689 B0 20
loc_868B:
        tax                                  ; 868B AA                   76A9 ADDD #$0140   ; move right until X > $E8
        clc                                  ; 868C 18
        lda  rB                              ; 868D A5 00
        adc  #<($0140)                       ; 868F 69 40
        sta  rB                              ; 8691 85 00
        txa                                  ; 8693 8A
        adc  #>($0140)                       ; 8694 69 01
        sta  boss_limb_x                     ; 8696 8D E4 32             76AC STD boss_limb_x
        ldx  rB                              ; 8699 A6 00
        stx  boss_limb_x+1                   ; 869B 8E E5 32
        clc                                  ; 869E 18                   76AF ADDA #$10
        adc  #$10                            ; 869F 69 10
        sta  spr3300_x                       ; 86A1 8D 04 33             76B1 STD spr3300_x
        ldx  rB                              ; 86A4 A6 00
        stx  spr3300_x+1                     ; 86A6 8E 05 33
        bra  loc_86C9                        ; 86A9 80 1E                76B4 BRA loc_76D3
flyby_end:
        lda  #$02                            ; 86AB A9 02                76B6 LDA #$02
        sta  flyby_state                     ; 86AD 8D 9B 2A             76B8 STA <flyby_state
        cla                                  ; 86B0 62                   76BA CLRA
        sta  flyby_sprite                    ; 86B1 8D E0 32             76BB STA flyby_sprite
        sta  flyby_sprite2                   ; 86B4 8D 00 33             76BE STA flyby_sprite2
        sta  boss_limb_x                     ; 86B7 8D E4 32             76C1 STA boss_limb_x
        sta  boss_limb_y                     ; 86BA 8D E6 32             76C4 STA boss_limb_y
        sta  spr32E0_code                    ; 86BD 8D E8 32             76C7 STA spr32E0_code
        sta  spr32E0_attr                    ; 86C0 8D E9 32             76CA STA spr32E0_attr
        sta  flyby_active                    ; 86C3 8D 34 31             76CD STA flyby_active
        sta  special_hit_count               ; 86C6 8D 33 31             76D0 STA special_hit_count
loc_86C9:
        rts                                  ; 86C9 60                   76D3 RTS

; ---- flyby_collect: player attack touched the bonus object; show score sprite, add points once.
flyby_collect:
        lda  spr3300_code                    ; 86CA AD 08 33             76D4 LDA spr3300_code
        cmp  #$50                            ; 86CD C9 50                76D7 CMPA #$50
        beq  loc_86C9                        ; 86CF F0 F8                76D9 BEQ loc_76D3
        jsr  snd_sfx_0d                      ; 86D1 20 2F F9             76DB JSR snd_sfx_0d
        ldx  #<($4650)                       ; 86D4 A2 50                76DE LDD #$4650
        stx  rB                              ; 86D6 86 00
        lda  #>($4650)                       ; 86D8 A9 46
        sta  spr32E0_code                    ; 86DA 8D E8 32             76E1 STA spr32E0_code
        ldx  rB                              ; 86DD A6 00                76E4 STB spr3300_code
        stx  spr3300_code                    ; 86DF 8E 08 33
        ldx  rB                              ; 86E2 A6 00                76E7 STB flyby_sprite2
        stx  flyby_sprite2                   ; 86E4 8E 00 33
        ldx  #<($0407)                       ; 86E7 A2 07                76EA LDD #$0407   ; score task (4) index 7
        stx  rB                              ; 86E9 86 00
        lda  #>($0407)                       ; 86EB A9 04
        jmp  post_task                       ; 86ED 4C 37 FA             76ED JMP post_task

; ---- player_energy_and_item: low-energy sound, energy bar, then item / action handling.
player_energy_and_item:
        lda  clear_timer                     ; 86F0 AD 31 30             76F0 LDA clear_timer
        bne  energy_bar_draw                 ; 86F3 D0 33                76F3 BNE energy_bar_draw
        ldy  #67                             ; 86F5 A0 43                76F5 LDA <<-$0D,X
        lda  (rRX),y                         ; 86F7 B1 01
        bne  energy_bar_draw                 ; 86F9 D0 2D                76F7 BNE energy_bar_draw
        ldy  #65                             ; 86FB A0 41                76F9 LDA <<-$0F,X
        lda  (rRX),y                         ; 86FD B1 01
        cmp  #$03                            ; 86FF C9 03                76FB CMPA #$03   ; pl_damage = 3 (one unit left), only once
        bne  energy_bar_draw                 ; 8701 D0 25                76FD BNE energy_bar_draw
        ldy  #67                             ; 8703 A0 43                76FF STA <<-$0D,X
        sta  (rRX),y                         ; 8705 91 01
        ldx  stage_x2                        ; 8707 AE B9 2A             7701 LDB <stage_x2
        stx  rB                              ; 870A 86 00
        ldx  #<(stage_event_sound_tbl-80)    ; 870C A2 2B                7703 LDY #stage_event_sound_tbl
        stx  rRY                             ; 870E 86 03
        ldx  #>(stage_event_sound_tbl-80)    ; 8710 A2 CF
        stx  rRY+1                           ; 8712 86 04
        lda  rB                              ; 8714 A5 00                7707 JSR [B,Y]   ; per-stage sound request (stage_event_sound_tbl)
        clc                                  ; 8716 18
        adc  #80                             ; 8717 69 50
        tay                                  ; 8719 A8
        lda  (rRY),y                         ; 871A B1 03
        sta  rJ+1                            ; 871C 85 0C
        iny                                  ; 871E C8
        lda  (rRY),y                         ; 871F B1 03
        sta  rJ                              ; 8721 85 0B
        jsr  rcall_J                         ; 8723 20 98 E2
        bra  energy_bar_draw                 ; 8726 80 00                7709 BRA energy_bar_draw

; ---- energy bar: one colour-RAM cell per damage unit from $3A23 upward (step -$20);
; the newest one blinks with play tick bit 3.
energy_bar_draw:
        ldx  #$01                            ; 8728 A2 01                770B LDB #$01
        stx  rB                              ; 872A 86 00
        lda  frame_count_lo                  ; 872C AD 20 2A             770D LDA <frame_count_lo
        and  #$08                            ; 872F 29 08                770F ANDA #$08
        beq  loc_8735                        ; 8731 F0 02                7711 BEQ loc_7715
        stz  rB                              ; 8733 64 00                7713 LDB #$00
loc_8735:
        ldy  #65                             ; 8735 A0 41                7715 LDA <<-$0F,X
        lda  (rRX),y                         ; 8737 B1 01
        beq  player_item_check               ; 8739 F0 49                7717 BEQ player_item_check
        ldy  #65                             ; 873B A0 41                7719 LDA <<-$0F,X
        lda  (rRX),y                         ; 873D B1 01
        cmp  #$04                            ; 873F C9 04                771B CMPA #$04
        beq  loc_8776                        ; 8741 F0 33                771D BEQ loc_773A
        sta  tmp_51                          ; 8743 8D 51 2A             771F STA <tmp_51
        ldx  #<(vram_3E23-80)                ; 8746 A2 D3                7721 LDY #vram_3E23
        stx  rRY                             ; 8748 86 03
        ldx  #>(vram_3E23-80)                ; 874A A2 3D
        stx  rRY+1                           ; 874C 86 04
loc_874E:
        tax                                  ; 874E AA                   7725 LEAY <-$20,Y
        sec                                  ; 874F 38
        lda  rRY                             ; 8750 A5 03
        sbc  #32                             ; 8752 E9 20
        sta  rRY                             ; 8754 85 03
        bcs  loc_875A                        ; 8756 B0 02
        dec  rRY+1                           ; 8758 C6 04
loc_875A:
        txa                                  ; 875A 8A
        dec  tmp_51                          ; 875B CE 51 2A             7728 DEC <tmp_51
        beq  loc_8769                        ; 875E F0 09                772A BEQ loc_7734
        lda  #$01                            ; 8760 A9 01                772C LDA #$01
        ldy  #80                             ; 8762 A0 50                772E STA >-$400,Y
        jsr  vput4Y                          ; 8764 20 3A E5
        bra  loc_874E                        ; 8767 80 E5                7732 BRA loc_7725
loc_8769:
        ldy  #80                             ; 8769 A0 50                7734 STB >-$400,Y
        tax                                  ; 876B AA
        lda  rB                              ; 876C A5 00
        phx                                  ; 876E DA
        jsr  vput4Y                          ; 876F 20 3A E5
        plx                                  ; 8772 FA
        sax                                  ; 8773 22
        bra  player_item_check               ; 8774 80 0E                7738 BRA player_item_check
loc_8776:
        lda  #$01                            ; 8776 A9 01                773A LDA #$01
        ldx  #<(cram_39C3)                   ; 8778 A2 C3                773C STA cram_39C3   ; fourth cell
        stx  rP                              ; 877A 86 07
        ldx  #>(cram_39C3)                   ; 877C A2 39
        stx  rP+1                            ; 877E 86 08
        cly                                  ; 8780 C2
        jsr  vputP                           ; 8781 20 8F E5
player_item_check:
        ldy  #66                             ; 8784 A0 42                773F LDA <<-$0E,X
        lda  (rRX),y                         ; 8786 B1 01
        beq  loc_8798                        ; 8788 F0 0E                7741 BEQ loc_774C
        cmp  #$6F                            ; 878A C9 6F                7743 CMPA #$6F   ; item about to run low: restart walk animation
        bne  loc_8795                        ; 878C D0 07                7745 BNE loc_7749
        ldy  #86                             ; 878E A0 56                7747 INC <<6,X
        lda  (rRX),y                         ; 8790 B1 01
        inc  a                               ; 8792 1A
        sta  (rRX),y                         ; 8793 91 01
loc_8795:
        jmp  player_step_with_item           ; 8795 4C C2 A2             7749 JMP player_step_with_item   ; holding an item
loc_8798:
        ldy  #79                             ; 8798 A0 4F                774C LDA <<-1,X   ; no item object in play
        lda  (rRX),y                         ; 879A B1 01
        bne  item_object_update              ; 879C D0 0D                774E BNE item_object_update
        cla                                  ; 879E 62                   7750 CLRA
        sta  item_on                         ; 879F 8D 60 31             7751 STA item_on
        sta  item_x                          ; 87A2 8D 64 31             7754 STA item_x
        sta  item_y                          ; 87A5 8D 66 31             7757 STA item_y
        jmp  item_done                       ; 87A8 4C 57 8A             775A JMP item_done
item_object_update:
        ldx  rRX                             ; 87AB A6 01                775D PSHS X
        phx                                  ; 87AD DA
        ldx  rRX+1                           ; 87AE A6 02
        phx                                  ; 87B0 DA
        ldx  #<(item_vel_y-80)               ; 87B1 A2 20                775F LDX #item_vel_y   ; X = item object ($3160 record + velocity and type)
        stx  rRX                             ; 87B3 86 01
        ldx  #>(item_vel_y-80)               ; 87B5 A2 31
        stx  rRX+1                           ; 87B7 86 02
        lda  item_phase                      ; 87B9 AD 0F 31             7762 LDA item_phase
        cmp  #$01                            ; 87BC C9 01                7765 CMPA #$01
        beq  item_launch                     ; 87BE F0 11                7767 BEQ item_launch
        cmp  #$03                            ; 87C0 C9 03                7769 CMPA #$03
        beq  item_launch                     ; 87C2 F0 0D                776B BEQ item_launch
        lda  item_mode                       ; 87C4 AD 63 31             776D LDA item_mode
        cmp  #$01                            ; 87C7 C9 01                7770 CMPA #$01
        bne  loc_87CE                        ; 87C9 D0 03                7772 LBEQ item_thrown_move
        jmp  item_thrown_move                ; 87CB 4C 2A 89
loc_87CE:
        jmp  item_fly                        ; 87CE 4C 68 88             7776 BRA item_fly

; ---- item_launch: (item_phase 1 or 3) toss the item upward from the enemy that was hit;
; types 2/3 and an expired item start from the player instead.
item_launch:
        lda  pl_floor_y                      ; 87D1 AD 1B 31             7778 LDA pl_floor_y
        cmp  #$A0                            ; 87D4 C9 A0                777B CMPA #$A0   ; weaker toss on the top floor
        bne  loc_87DE                        ; 87D6 D0 06                777D BNE loc_7784
        stz  rB                              ; 87D8 64 00                777F LDD #$0500
        lda  #>($0500)                       ; 87DA A9 05
        bra  loc_87E2                        ; 87DC 80 04                7782 BRA loc_7787
loc_87DE:
        stz  rB                              ; 87DE 64 00                7784 LDD #$0600
        lda  #>($0600)                       ; 87E0 A9 06
loc_87E2:
        ldy  #80                             ; 87E2 A0 50                7787 STD ,X
        sta  (rRX),y                         ; 87E4 91 01
        iny                                  ; 87E6 C8
        tax                                  ; 87E7 AA
        lda  rB                              ; 87E8 A5 00
        sta  (rRX),y                         ; 87EA 91 01
        sax                                  ; 87EC 22
        ldy  #64                             ; 87ED A0 40                7789 STA <<-$10,X
        sta  (rRX),y                         ; 87EF 91 01
        lda  item_phase                      ; 87F1 AD 0F 31             778B LDA item_phase
        cmp  #$03                            ; 87F4 C9 03                778E CMPA #$03
        beq  loc_8808                        ; 87F6 F0 10                7790 BEQ loc_779B
        ldx  last_hit_xy+1                   ; 87F8 AE 73 31             7792 LDD last_hit_xy
        stx  rB                              ; 87FB 86 00
        lda  last_hit_xy                     ; 87FD AD 72 31
        sta  item_x                          ; 8800 8D 64 31             7795 STA item_x
        ldx  rB                              ; 8803 A6 00                7798 STB item_y
        stx  item_y                          ; 8805 8E 66 31
loc_8808:
        lda  item_type                       ; 8808 AD 75 31             779B LDA item_type
        cmp  #$02                            ; 880B C9 02                779E CMPA #$02
        beq  loc_8813                        ; 880D F0 04                77A0 BEQ loc_77A6
        cmp  #$03                            ; 880F C9 03                77A2 CMPA #$03
        bne  item_launch_type                ; 8811 D0 10                77A4 BNE item_launch_type
loc_8813:
        lda  pl_x                            ; 8813 AD 04 31             77A6 LDA pl_x
        ldx  pl_y                            ; 8816 AE 06 31             77A9 LDB pl_y
        stx  rB                              ; 8819 86 00
        sta  item_x                          ; 881B 8D 64 31             77AC STA item_x
        ldx  rB                              ; 881E A6 00                77AF STB item_y
        stx  item_y                          ; 8820 8E 66 31
item_launch_type:
        lda  pl_facing                       ; 8823 AD 0D 31             77B2 LDA pl_facing
        ldy  #84                             ; 8826 A0 54                77B5 STA <<4,X
        sta  (rRX),y                         ; 8828 91 01
        lda  item_type                       ; 882A AD 75 31             77B7 LDA item_type
        beq  loc_8833                        ; 882D F0 04                77BA BEQ loc_77C0
        cmp  #$04                            ; 882F C9 04                77BC CMPA #$04
        bne  loc_8838                        ; 8831 D0 05                77BE BNE loc_77C5
loc_8833:
        lda  #$01                            ; 8833 A9 01                77C0 LDA #$01
        sta  item_type                       ; 8835 8D 75 31             77C2 STA item_type
loc_8838:
        lda  item_type                       ; 8838 AD 75 31             77C5 LDA item_type
        ldx  #<(item_code_tbl-80)            ; 883B A2 35                77C8 LDU #item_code_tbl   ; sprite code per item type
        stx  rRU                             ; 883D 86 05
        ldx  #>(item_code_tbl-80)            ; 883F A2 CF
        stx  rRU+1                           ; 8841 86 06
        tax                                  ; 8843 AA                   77CB LDB A,U
        clc                                  ; 8844 18
        adc  #80                             ; 8845 69 50
        tay                                  ; 8847 A8
        txa                                  ; 8848 8A
        lda  (rRU),y                         ; 8849 B1 05
        sta  rB                              ; 884B 85 00
        ldx  rB                              ; 884D A6 00                77CD STB item_code
        stx  item_code                       ; 884F 8E 68 31
        lda  item_phase                      ; 8852 AD 0F 31             77D0 LDA item_phase
        cmp  #$01                            ; 8855 C9 01                77D3 CMPA #$01
        beq  loc_8865                        ; 8857 F0 0C                77D5 BEQ loc_77E3
        jsr  snd_sfx_06                      ; 8859 20 ED F8             77D7 JSR snd_sfx_06
        inc  pl_walk_start                   ; 885C EE 16 31             77DA INC pl_walk_start
        stz  orbit_started                   ; 885F 9C 6F 31             77DD CLR orbit_started
        stz  item_mode                       ; 8862 9C 63 31             77E0 CLR item_mode
loc_8865:
        inc  item_phase                      ; 8865 EE 0F 31             77E3 INC item_phase

; ---- item_fly: move the airborne item (vertical velocity with gravity $30, sideways drift).
item_fly:
        ldy  #71                             ; 8868 A0 47                77E6 LDD <<-$0A,X
        lda  (rRX),y                         ; 886A B1 01
        sta  rB                              ; 886C 85 00
        dey                                  ; 886E 88
        lda  (rRX),y                         ; 886F B1 01
        cmp  #$F0                            ; 8871 C9 F0                77E8 CMPA #$F0
        bcc  loc_887C                        ; 8873 90 07                77EA BCS loc_77EE
        ldy  #64                             ; 8875 A0 40                77EC CLR <<-$10,X
        tax                                  ; 8877 AA
        cla                                  ; 8878 62
        sta  (rRX),y                         ; 8879 91 01
        sax                                  ; 887B 22
loc_887C:
        ldy  #80                             ; 887C A0 50                77EE ADDA ,X
        clc                                  ; 887E 18
        adc  (rRX),y                         ; 887F 71 01
        ldy  #70                             ; 8881 A0 46                77F0 STD <<-$0A,X
        sta  (rRX),y                         ; 8883 91 01
        iny                                  ; 8885 C8
        lda  rB                              ; 8886 A5 00
        sta  (rRX),y                         ; 8888 91 01
        ldy  #81                             ; 888A A0 51                77F2 LDD ,X
        lda  (rRX),y                         ; 888C B1 01
        sta  rB                              ; 888E 85 00
        dey                                  ; 8890 88
        lda  (rRX),y                         ; 8891 B1 01
        tax                                  ; 8893 AA                   77F4 SUBD #$0030
        sec                                  ; 8894 38
        lda  rB                              ; 8895 A5 00
        sbc  #<($0030)                       ; 8897 E9 30
        sta  rB                              ; 8899 85 00
        txa                                  ; 889B 8A
        sbc  #>($0030)                       ; 889C E9 00
        ldy  #80                             ; 889E A0 50                77F7 STD ,X
        sta  (rRX),y                         ; 88A0 91 01
        iny                                  ; 88A2 C8
        lda  rB                              ; 88A3 A5 00
        sta  (rRX),y                         ; 88A5 91 01
        lda  item_phase                      ; 88A7 AD 0F 31             77F9 LDA item_phase
        cmp  #$04                            ; 88AA C9 04                77FC CMPA #$04
        beq  loc_88CA                        ; 88AC F0 1C                77FE BEQ loc_7810
        ldy  #68                             ; 88AE A0 44                7800 LDA <<-$0C,X   ; phases below 4 drift 1 pixel per frame
        lda  (rRX),y                         ; 88B0 B1 01
        ldy  #84                             ; 88B2 A0 54                7802 LDB <<4,X
        tax                                  ; 88B4 AA
        lda  (rRX),y                         ; 88B5 B1 01
        sta  rB                              ; 88B7 85 00
        sax                                  ; 88B9 22
        beq  loc_88C1                        ; 88BA F0 05                7804 BEQ loc_780A
        clc                                  ; 88BC 18                   7806 ADDA #$01
        adc  #$01                            ; 88BD 69 01
        bra  loc_88C4                        ; 88BF 80 03                7808 BRA loc_780C
loc_88C1:
        sec                                  ; 88C1 38                   780A SUBA #$01
        sbc  #$01                            ; 88C2 E9 01
loc_88C4:
        ldy  #68                             ; 88C4 A0 44                780C STA <<-$0C,X
        sta  (rRX),y                         ; 88C6 91 01
        bra  loc_890F                        ; 88C8 80 45                780E BRA loc_782C
loc_88CA:
        ldy  #84                             ; 88CA A0 54                7810 LDB <<4,X
        lda  (rRX),y                         ; 88CC B1 01
        sta  rB                              ; 88CE 85 00
        beq  loc_88E8                        ; 88D0 F0 16                7812 BEQ loc_781B
        ldy  #69                             ; 88D2 A0 45                7814 LDD <<-$0C,X   ; phase 4 (expired) leaves at 2 pixels per frame
        lda  (rRX),y                         ; 88D4 B1 01
        sta  rB                              ; 88D6 85 00
        dey                                  ; 88D8 88
        lda  (rRX),y                         ; 88D9 B1 01
        tax                                  ; 88DB AA                   7816 ADDD #$0200
        clc                                  ; 88DC 18
        lda  rB                              ; 88DD A5 00
        adc  #<($0200)                       ; 88DF 69 00
        sta  rB                              ; 88E1 85 00
        txa                                  ; 88E3 8A
        adc  #>($0200)                       ; 88E4 69 02
        bra  loc_88FC                        ; 88E6 80 14                7819 BRA loc_7820
loc_88E8:
        ldy  #69                             ; 88E8 A0 45                781B LDD <<-$0C,X
        lda  (rRX),y                         ; 88EA B1 01
        sta  rB                              ; 88EC 85 00
        dey                                  ; 88EE 88
        lda  (rRX),y                         ; 88EF B1 01
        tax                                  ; 88F1 AA                   781D SUBD #$0200
        sec                                  ; 88F2 38
        lda  rB                              ; 88F3 A5 00
        sbc  #<($0200)                       ; 88F5 E9 00
        sta  rB                              ; 88F7 85 00
        txa                                  ; 88F9 8A
        sbc  #>($0200)                       ; 88FA E9 02
loc_88FC:
        ldy  #68                             ; 88FC A0 44                7820 STD <<-$0C,X
        sta  (rRX),y                         ; 88FE 91 01
        iny                                  ; 8900 C8
        lda  rB                              ; 8901 A5 00
        sta  (rRX),y                         ; 8903 91 01
        lda  item_type                       ; 8905 AD 75 31             7822 LDA item_type
        cmp  #$02                            ; 8908 C9 02                7825 CMPA #$02
        bne  loc_890F                        ; 890A D0 03                7827 BNE loc_782C
        stz  shot2_on                        ; 890C 9C 80 31             7829 CLR shot2_on
loc_890F:
        lda  #$80                            ; 890F A9 80                782C LDA #$80
        ldy  #73                             ; 8911 A0 49                782E STA <<-7,X
        sta  (rRX),y                         ; 8913 91 01
        ldx  frame_count_lo                  ; 8915 AE 20 2A             7830 LDB <frame_count_lo
        stx  rB                              ; 8918 86 00
        lda  rB                              ; 891A A5 00                7832 ANDB #$03
        and  #$03                            ; 891C 29 03
        sta  rB                              ; 891E 85 00
        bne  item_offscreen_check            ; 8920 D0 6A                7834 BNE item_offscreen_check
        lda  #$82                            ; 8922 A9 82                7836 LDA #$82
        ldy  #73                             ; 8924 A0 49                7838 STA <<-7,X
        sta  (rRX),y                         ; 8926 91 01
        bra  item_offscreen_check            ; 8928 80 62                783A BRA item_offscreen_check
item_thrown_move:
        ldx  item_throw_timer                ; 892A AE 59 31             783C LDB item_throw_timer   ; thrown item's lifetime
        stx  rB                              ; 892D 86 00
        bne  loc_8939                        ; 892F D0 08                783F BNE loc_7849
        stz  pl_item_timer                   ; 8931 9C 02 31             7841 CLR pl_item_timer   ; ran out: drop it (item_phase 3)
        lda  #$03                            ; 8934 A9 03                7844 LDA #$03
        sta  item_phase                      ; 8936 8D 0F 31             7846 STA item_phase
loc_8939:
        ldx  pl_facing                       ; 8939 AE 0D 31             7849 LDB pl_facing
        stx  rB                              ; 893C 86 00
        bne  loc_8956                        ; 893E D0 16                784C BNE loc_7855
        ldy  #69                             ; 8940 A0 45                784E LDD <<-$0C,X
        lda  (rRX),y                         ; 8942 B1 01
        sta  rB                              ; 8944 85 00
        dey                                  ; 8946 88
        lda  (rRX),y                         ; 8947 B1 01
        tax                                  ; 8949 AA                   7850 ADDD #$0480
        clc                                  ; 894A 18
        lda  rB                              ; 894B A5 00
        adc  #<($0480)                       ; 894D 69 80
        sta  rB                              ; 894F 85 00
        txa                                  ; 8951 8A
        adc  #>($0480)                       ; 8952 69 04
        bra  loc_896A                        ; 8954 80 14                7853 BRA loc_785A
loc_8956:
        ldy  #69                             ; 8956 A0 45                7855 LDD <<-$0C,X
        lda  (rRX),y                         ; 8958 B1 01
        sta  rB                              ; 895A 85 00
        dey                                  ; 895C 88
        lda  (rRX),y                         ; 895D B1 01
        tax                                  ; 895F AA                   7857 SUBD #$0480
        sec                                  ; 8960 38
        lda  rB                              ; 8961 A5 00
        sbc  #<($0480)                       ; 8963 E9 80
        sta  rB                              ; 8965 85 00
        txa                                  ; 8967 8A
        sbc  #>($0480)                       ; 8968 E9 04
loc_896A:
        ldy  #68                             ; 896A A0 44                785A STD <<-$0C,X
        sta  (rRX),y                         ; 896C 91 01
        iny                                  ; 896E C8
        lda  rB                              ; 896F A5 00
        sta  (rRX),y                         ; 8971 91 01
        lda  #$02                            ; 8973 A9 02                785C LDA #$02
        sta  hit_test_mode                   ; 8975 8D 61 31             785E STA hit_test_mode
        ldx  rRX                             ; 8978 A6 01                7861 PSHS X
        phx                                  ; 897A DA
        ldx  rRX+1                           ; 897B A6 02
        phx                                  ; 897D DA
        lda  #$02                            ; 897E A9 02                7863 LDA #$02
        sta  attack_source                   ; 8980 8D 55 31             7865 STA attack_source
        jsr  attack_test_enemies             ; 8983 20 90 8A             7868 JSR attack_test_enemies   ; thrown item hits enemies
        plx                                  ; 8986 FA                   786B PULS X
        stx  rRX+1                           ; 8987 86 02
        plx                                  ; 8989 FA
        stx  rRX                             ; 898A 86 01
item_offscreen_check:
        ldy  #68                             ; 898C A0 44                786D LDA <<-$0C,X
        lda  (rRX),y                         ; 898E B1 01
        cmp  #$F8                            ; 8990 C9 F8                786F CMPA #$F8
        beq  loc_8996                        ; 8992 F0 02                7871 BHI item_lost
        bcs  item_lost                       ; 8994 B0 0E
loc_8996:
        cmp  #$08                            ; 8996 C9 08                7873 CMPA #$08
        bcc  item_lost                       ; 8998 90 0A                7875 BCS item_lost
        ldy  #70                             ; 899A A0 46                7877 LDA <<-$0A,X
        lda  (rRX),y                         ; 899C B1 01
        cmp  #$10                            ; 899E C9 10                7879 CMPA #$10
        beq  item_lost                       ; 89A0 F0 02                787B BHI item_catch_test
        bcs  item_catch_test                 ; 89A2 B0 29
item_lost:
        inc  item_type                       ; 89A4 EE 75 31             787D INC item_type   ; a missed item comes back as the next type
        cla                                  ; 89A7 62                   7880 CLRA
        stz  rB                              ; 89A8 64 00                7881 CLRB
        ldy  #64                             ; 89AA A0 40                7882 STA <<-$10,X
        sta  (rRX),y                         ; 89AC 91 01
        ldy  #68                             ; 89AE A0 44                7884 STD <<-$0C,X
        sta  (rRX),y                         ; 89B0 91 01
        iny                                  ; 89B2 C8
        tax                                  ; 89B3 AA
        lda  rB                              ; 89B4 A5 00
        sta  (rRX),y                         ; 89B6 91 01
        sax                                  ; 89B8 22
        ldy  #70                             ; 89B9 A0 46                7886 STD <<-$0A,X
        sta  (rRX),y                         ; 89BB 91 01
        iny                                  ; 89BD C8
        tax                                  ; 89BE AA
        lda  rB                              ; 89BF A5 00
        sta  (rRX),y                         ; 89C1 91 01
        sax                                  ; 89C3 22
        sta  item_phase                      ; 89C4 8D 0F 31             7888 STA item_phase
        sta  pl_item_timer                   ; 89C7 8D 02 31             788B STA pl_item_timer
        sta  item_mode                       ; 89CA 8D 63 31             788E STA item_mode
item_catch_test:
        plx                                  ; 89CD FA                   7891 PULS X
        stx  rRX+1                           ; 89CE 86 02
        plx                                  ; 89D0 FA
        stx  rRX                             ; 89D1 86 01
        ldx  #<(item_vel_y-80)               ; 89D3 A2 20                7893 LDU #item_vel_y
        stx  rRU                             ; 89D5 86 05
        ldx  #>(item_vel_y-80)               ; 89D7 A2 31
        stx  rRU+1                           ; 89D9 86 06
        ldy  #80                             ; 89DB A0 50                7896 LDA ,U   ; can only be caught while falling (negative velocity)
        lda  (rRU),y                         ; 89DD B1 05
        bpl  item_done                       ; 89DF 10 76                7898 BPL item_done
        ldy  #68                             ; 89E1 A0 44                789A LDA <<-$0C,U
        lda  (rRU),y                         ; 89E3 B1 05
        ldy  #68                             ; 89E5 A0 44                789C SUBA <<-$0C,X
        sec                                  ; 89E7 38
        sbc  (rRX),y                         ; 89E8 F1 01
        clc                                  ; 89EA 18                   789E ADDA #$0D
        adc  #$0D                            ; 89EB 69 0D
        cmp  #$1A                            ; 89ED C9 1A                78A0 CMPA #$1A
        bcc  loc_89F3                        ; 89EF 90 02                78A2 BCS loc_78A6
        bra  item_done                       ; 89F1 80 64                78A4 BRA item_done
loc_89F3:
        ldy  #70                             ; 89F3 A0 46                78A6 LDA <<-$0A,U
        lda  (rRU),y                         ; 89F5 B1 05
        ldy  #70                             ; 89F7 A0 46                78A8 SUBA <<-$0A,X
        sec                                  ; 89F9 38
        sbc  (rRX),y                         ; 89FA F1 01
        clc                                  ; 89FC 18                   78AA ADDA #$0D
        adc  #$0D                            ; 89FD 69 0D
        cmp  #$1A                            ; 89FF C9 1A                78AC CMPA #$1A
        beq  loc_8A05                        ; 8A01 F0 02                78AE BHI item_done
        bcs  item_done                       ; 8A03 B0 52
loc_8A05:
        lda  item_type                       ; 8A05 AD 75 31             78B0 LDA item_type   ; type 2 catch while staggered cancels the stagger pose and unlocks contact
        cmp  #$02                            ; 8A08 C9 02                78B3 CMPA #$02
        bne  loc_8A25                        ; 8A0A D0 19                78B5 BNE loc_78C9
        ldy  #90                             ; 8A0C A0 5A                78B7 LDA <<$0A,X
        lda  (rRX),y                         ; 8A0E B1 01
        cmp  #$0A                            ; 8A10 C9 0A                78B9 CMPA #$0A
        bne  loc_8A25                        ; 8A12 D0 11                78BB BNE loc_78C9
        stz  contact_lock                    ; 8A14 9C 32 30             78BD CLR contact_lock
        ldx  #<($0F07)                       ; 8A17 A2 07                78C0 LDD #$0F07
        stx  rB                              ; 8A19 86 00
        lda  #>($0F07)                       ; 8A1B A9 0F
        sta  pl_body_code                    ; 8A1D 8D 08 31             78C3 STA pl_body_code
        ldx  rB                              ; 8A20 A6 00                78C6 STB pl_upper_code
        stx  pl_upper_code                   ; 8A22 8E 28 31
loc_8A25:
        lda  item_type                       ; 8A25 AD 75 31             78C9 LDA item_type
        cmp  #$01                            ; 8A28 C9 01                78CC CMPA #$01
        bne  loc_8A3E                        ; 8A2A D0 12                78CE BNE loc_78E0
        lda  #$90                            ; 8A2C A9 90                78D0 LDA #$90   ; type 1: hold $90, throw lifetime $90
        ldy  #66                             ; 8A2E A0 42                78D2 STA <<-$0E,X
        sta  (rRX),y                         ; 8A30 91 01
        lda  item_throw_timer                ; 8A32 AD 59 31             78D4 LDA item_throw_timer
        bne  loc_8A44                        ; 8A35 D0 0D                78D7 BNE loc_78E4
        lda  #$90                            ; 8A37 A9 90                78D9 LDA #$90
        sta  item_throw_timer                ; 8A39 8D 59 31             78DB STA item_throw_timer
        bra  loc_8A44                        ; 8A3C 80 06                78DE BRA loc_78E4
loc_8A3E:
        lda  #$60                            ; 8A3E A9 60                78E0 LDA #$60   ; other types: hold $60
        ldy  #66                             ; 8A40 A0 42                78E2 STA <<-$0E,X
        sta  (rRX),y                         ; 8A42 91 01
loc_8A44:
        cla                                  ; 8A44 62                   78E4 CLRA
        stz  rB                              ; 8A45 64 00                78E5 CLRB
        ldy  #79                             ; 8A47 A0 4F                78E6 STA <<-1,X
        sta  (rRX),y                         ; 8A49 91 01
        sta  shot_fire_req                   ; 8A4B 8D 54 31             78E8 STA shot_fire_req
        sta  item_on                         ; 8A4E 8D 60 31             78EB STA item_on
        sta  item_mode                       ; 8A51 8D 63 31             78EE STA item_mode
        jsr  snd_sfx_0b                      ; 8A54 20 0E F9             78F1 JSR snd_sfx_0b   ; pick-up sound
item_done:
        lda  item_type                       ; 8A57 AD 75 31             78F4 LDA item_type
        cmp  #$02                            ; 8A5A C9 02                78F7 CMPA #$02
        beq  loc_8A88                        ; 8A5C F0 2A                78F9 BEQ loc_790D
        ldy  #90                             ; 8A5E A0 5A                78FB LDA <<$0A,X   ; idle: preset jump velocities and remember the floor height
        lda  (rRX),y                         ; 8A60 B1 01
        bne  loc_8A88                        ; 8A62 D0 24                78FD BNE loc_790D
        stz  rB                              ; 8A64 64 00                78FF LDD #$0300
        lda  #>($0300)                       ; 8A66 A9 03
        ldy  #92                             ; 8A68 A0 5C                7902 STD <<$0C,X   ; jump velocity 3.0
        sta  (rRX),y                         ; 8A6A 91 01
        iny                                  ; 8A6C C8
        lda  rB                              ; 8A6D A5 00
        sta  (rRX),y                         ; 8A6F 91 01
        ldx  #<($0580)                       ; 8A71 A2 80                7904 LDD #$0580
        stx  rB                              ; 8A73 86 00
        lda  #>($0580)                       ; 8A75 A9 05
        ldy  #94                             ; 8A77 A0 5E                7907 STD <<$0E,X   ; floor-up velocity 5.5
        sta  (rRX),y                         ; 8A79 91 01
        iny                                  ; 8A7B C8
        lda  rB                              ; 8A7C A5 00
        sta  (rRX),y                         ; 8A7E 91 01
        ldy  #70                             ; 8A80 A0 46                7909 LDA <<-$0A,X
        lda  (rRX),y                         ; 8A82 B1 01
        ldy  #91                             ; 8A84 A0 5B                790B STA <<$0B,X
        sta  (rRX),y                         ; 8A86 91 01
loc_8A88:
        jmp  player_step                     ; 8A88 4C A1 93             790D JMP player_step
attack_test_foot:
        lda  #$01                            ; 8A8B A9 01                7910 LDA #$01
        sta  hit_test_mode                   ; 8A8D 8D 61 31             7912 STA hit_test_mode

; ---- attack_test_enemies: test the player's foot (limb record) or item sprite against
; the enemy records (step $20; 17 records, or 6 in a boss round, then the boss test).
; A hit writes the reaction flags to record byte +$18 (from record base): bit7 kick,
; bit6 item, bit5 knock to the left.
attack_test_enemies:
        lda  round_end_flag                  ; 8A90 AD C2 2A             7915 LDA <round_end_flag
        beq  loc_8A96                        ; 8A93 F0 01                7917 BEQ loc_791A
        rts                                  ; 8A95 60                   7919 RTS
loc_8A96:
        ldx  #<(pl_dead-80)                  ; 8A96 A2 C0                791A LDX #pl_dead
        stx  rRX                             ; 8A98 86 01
        ldx  #>(pl_dead-80)                  ; 8A9A A2 30
        stx  rRX+1                           ; 8A9C 86 02
        lda  boss_round                      ; 8A9E AD 98 2A             791D LDA <boss_round
        bne  loc_8AA7                        ; 8AA1 D0 04                791F BNE loc_7925
        lda  #$11                            ; 8AA3 A9 11                7921 LDA #$11
        bra  loc_8AA9                        ; 8AA5 80 02                7923 BRA loc_7927
loc_8AA7:
        lda  #$06                            ; 8AA7 A9 06                7925 LDA #$06
loc_8AA9:
        sta  tmp_50                          ; 8AA9 8D 50 2A             7927 STA <tmp_50
        stz  tmp_52                          ; 8AAC 9C 52 2A             7929 CLR <tmp_52
        ldx  #<(enemy_ix-80)                 ; 8AAF A2 60                792B LDU #enemy_ix
        stx  rRU                             ; 8AB1 86 05
        ldx  #>(enemy_ix-80)                 ; 8AB3 A2 31
        stx  rRU+1                           ; 8AB5 86 06
        lda  hit_test_mode                   ; 8AB7 AD 61 31             792E LDA hit_test_mode
        cmp  #$02                            ; 8ABA C9 02                7931 CMPA #$02
        beq  loc_8AC4                        ; 8ABC F0 06                7933 BEQ loc_7939
        ldy  #66                             ; 8ABE A0 42                7935 LDA <<-$0E,X
        lda  (rRX),y                         ; 8AC0 B1 01
        beq  loc_8ACE                        ; 8AC2 F0 0A                7937 BEQ loc_793F
loc_8AC4:
        ldx  #<(item_vel_y-80)               ; 8AC4 A2 20                7939 LDY #item_vel_y
        stx  rRY                             ; 8AC6 86 03
        ldx  #>(item_vel_y-80)               ; 8AC8 A2 31
        stx  rRY+1                           ; 8ACA 86 04
        bra  item_scan_loop                  ; 8ACC 80 6B                793D BRA item_scan_loop
loc_8ACE:
        lda  item_mode                       ; 8ACE AD 63 31             793F LDA item_mode
        cmp  #$01                            ; 8AD1 C9 01                7942 CMPA #$01
        beq  loc_8AC4                        ; 8AD3 F0 EF                7944 BEQ loc_7939
        ldx  #<(spr3140_ix-80)               ; 8AD5 A2 00                7946 LDY #spr3140_ix
        stx  rRY                             ; 8AD7 86 03
        ldx  #>(spr3140_ix-80)               ; 8AD9 A2 31
        stx  rRY+1                           ; 8ADB 86 04
foot_scan_loop:
        ldy  #68                             ; 8ADD A0 44                794A LDA <<-$0C,U
        lda  (rRU),y                         ; 8ADF B1 05
        ldy  #68                             ; 8AE1 A0 44                794C SUBA <<-$0C,Y
        sec                                  ; 8AE3 38
        sbc  (rRY),y                         ; 8AE4 F1 03
        clc                                  ; 8AE6 18                   794E ADDA #$0E
        adc  #$0E                            ; 8AE7 69 0E
        cmp  #$1C                            ; 8AE9 C9 1C                7950 CMPA #$1C   ; |dx| < 14
        bcc  loc_8AEF                        ; 8AEB 90 02                7952 BCS loc_7956
        bra  loc_8B02                        ; 8AED 80 13                7954 BRA loc_7962
loc_8AEF:
        ldy  #70                             ; 8AEF A0 46                7956 LDA <<-$0A,Y
        lda  (rRY),y                         ; 8AF1 B1 03
        sec                                  ; 8AF3 38                   7958 SUBA #$08
        sbc  #$08                            ; 8AF4 E9 08
        ldy  #70                             ; 8AF6 A0 46                795A SUBA <<-$0A,U
        sec                                  ; 8AF8 38
        sbc  (rRU),y                         ; 8AF9 F1 05
        clc                                  ; 8AFB 18                   795C ADDA #$08
        adc  #$08                            ; 8AFC 69 08
        cmp  #$10                            ; 8AFE C9 10                795E CMPA #$10
        bcc  loc_8B20                        ; 8B00 90 1E                7960 BCS loc_7972
loc_8B02:
        tax                                  ; 8B02 AA                   7962 LEAU <$20,U
        clc                                  ; 8B03 18
        lda  rRU                             ; 8B04 A5 05
        adc  #32                             ; 8B06 69 20
        sta  rRU                             ; 8B08 85 05
        bcc  loc_8B0E                        ; 8B0A 90 02
        inc  rRU+1                           ; 8B0C E6 06
loc_8B0E:
        txa                                  ; 8B0E 8A
        dec  tmp_50                          ; 8B0F CE 50 2A             7965 DEC <tmp_50
        bne  foot_scan_loop                  ; 8B12 D0 C9                7967 BNE foot_scan_loop
        stz  tmp_51                          ; 8B14 9C 51 2A             7969 CLR <tmp_51
        lda  boss_round                      ; 8B17 AD 98 2A             796B LDA <boss_round
        beq  loc_8B1F                        ; 8B1A F0 03                796D LBNE boss_hit_test
        jmp  boss_hit_test                   ; 8B1C 4C B1 91
loc_8B1F:
        rts                                  ; 8B1F 60                   7971 RTS
loc_8B20:
        ldy  #64                             ; 8B20 A0 40                7972 LDA <<-$10,U
        lda  (rRU),y                         ; 8B22 B1 05
        beq  loc_8B02                        ; 8B24 F0 DC                7974 BEQ loc_7962
        ldy  #65                             ; 8B26 A0 41                7976 LDA <<-$0F,U
        lda  (rRU),y                         ; 8B28 B1 05
        cmp  #$07                            ; 8B2A C9 07                7978 CMPA #$07
        beq  loc_8B02                        ; 8B2C F0 D4                797A BEQ loc_7962
        ldy  #88                             ; 8B2E A0 58                797C LDA <<8,U   ; already reacting
        lda  (rRU),y                         ; 8B30 B1 05
        bit  #$C0                            ; 8B32 89 C0                797E BITA #$C0
        bne  loc_8B02                        ; 8B34 D0 CC                7980 BNE loc_7962
        jmp  foot_hit                        ; 8B36 4C C4 8B             7982 BRA foot_hit   ; hit
item_scan_loop:
        ldy  #68                             ; 8B39 A0 44                7984 LDA <<-$0C,U
        lda  (rRU),y                         ; 8B3B B1 05
        ldy  #68                             ; 8B3D A0 44                7986 SUBA <<-$0C,Y
        sec                                  ; 8B3F 38
        sbc  (rRY),y                         ; 8B40 F1 03
        clc                                  ; 8B42 18                   7988 ADDA #$0E
        adc  #$0E                            ; 8B43 69 0E
        cmp  #$1C                            ; 8B45 C9 1C                798A CMPA #$1C   ; |dx| < 14, then |dy| < 14
        bcc  loc_8B4B                        ; 8B47 90 02                798C BCS loc_7990
        bra  loc_8B5B                        ; 8B49 80 10                798E BRA loc_799A
loc_8B4B:
        ldy  #70                             ; 8B4B A0 46                7990 LDA <<-$0A,U
        lda  (rRU),y                         ; 8B4D B1 05
        ldy  #70                             ; 8B4F A0 46                7992 SUBA <<-$0A,Y
        sec                                  ; 8B51 38
        sbc  (rRY),y                         ; 8B52 F1 03
        clc                                  ; 8B54 18                   7994 ADDA #$0E
        adc  #$0E                            ; 8B55 69 0E
        cmp  #$1C                            ; 8B57 C9 1C                7996 CMPA #$1C
        bcc  loc_8B79                        ; 8B59 90 1E                7998 BCS loc_79AA
loc_8B5B:
        tax                                  ; 8B5B AA                   799A LEAU <$20,U
        clc                                  ; 8B5C 18
        lda  rRU                             ; 8B5D A5 05
        adc  #32                             ; 8B5F 69 20
        sta  rRU                             ; 8B61 85 05
        bcc  loc_8B67                        ; 8B63 90 02
        inc  rRU+1                           ; 8B65 E6 06
loc_8B67:
        txa                                  ; 8B67 8A
        dec  tmp_50                          ; 8B68 CE 50 2A             799D DEC <tmp_50
        bne  item_scan_loop                  ; 8B6B D0 CC                799F BNE item_scan_loop
        stz  tmp_51                          ; 8B6D 9C 51 2A             79A1 CLR <tmp_51
        lda  boss_round                      ; 8B70 AD 98 2A             79A3 LDA <boss_round
        beq  loc_8B78                        ; 8B73 F0 03                79A5 LBNE boss_hit_test
        jmp  boss_hit_test                   ; 8B75 4C B1 91
loc_8B78:
        rts                                  ; 8B78 60                   79A9 RTS
loc_8B79:
        ldy  #64                             ; 8B79 A0 40                79AA LDA <<-$10,U
        lda  (rRU),y                         ; 8B7B B1 05
        beq  loc_8B5B                        ; 8B7D F0 DC                79AC BEQ loc_799A
        ldy  #65                             ; 8B7F A0 41                79AE LDA <<-$0F,U
        lda  (rRU),y                         ; 8B81 B1 05
        cmp  #$07                            ; 8B83 C9 07                79B0 CMPA #$07
        beq  loc_8B5B                        ; 8B85 F0 D4                79B2 BEQ loc_799A
        ldy  #88                             ; 8B87 A0 58                79B4 LDA <<8,U
        lda  (rRU),y                         ; 8B89 B1 05
        bit  #$C0                            ; 8B8B 89 C0                79B6 BITA #$C0
        bne  loc_8B5B                        ; 8B8D D0 CC                79B8 BNE loc_799A
item_hit:
        ldy  #83                             ; 8B8F A0 53                79BA LDB <<3,X
        tax                                  ; 8B91 AA
        lda  (rRX),y                         ; 8B92 B1 01
        sta  rB                              ; 8B94 85 00
        sax                                  ; 8B96 22
        beq  hit_apply                       ; 8B97 F0 5D                79BC BEQ hit_apply
        inc  tmp_52                          ; 8B99 EE 52 2A             79BE INC <tmp_52
        ldx  flyby_active                    ; 8B9C AE 34 31             79C0 LDB flyby_active
        stx  rB                              ; 8B9F 86 00
        beq  loc_8BC1                        ; 8BA1 F0 1E                79C3 BEQ loc_79D7
        ; 79C5 LEAU ,U  (no code needed here)
        ldx  rRU+1                           ; 8BA3 A6 06                79C7 CMPU #$32F0
        cpx  #>($32F0-80)                    ; 8BA5 E0 32
        bne  loc_8BAD                        ; 8BA7 D0 04
        ldx  rRU                             ; 8BA9 A6 05
        cpx  #<($32F0-80)                    ; 8BAB E0 A0
loc_8BAD:
        bne  loc_8BB2                        ; 8BAD D0 03                79CB LBEQ flyby_collect
        jmp  flyby_collect                   ; 8BAF 4C CA 86
loc_8BB2:
        ldx  rRU+1                           ; 8BB2 A6 06                79CF CMPU #$3310
        cpx  #>($3310-80)                    ; 8BB4 E0 32
        bne  loc_8BBC                        ; 8BB6 D0 04
        ldx  rRU                             ; 8BB8 A6 05
        cpx  #<($3310-80)                    ; 8BBA E0 C0
loc_8BBC:
        bne  loc_8BC1                        ; 8BBC D0 03                79D3 LBEQ flyby_collect
        jmp  flyby_collect                   ; 8BBE 4C CA 86
loc_8BC1:
        jmp  hit_apply_item                  ; 8BC1 4C A2 8C             79D7 JMP hit_apply_item
foot_hit:
        ldx  flyby_active                    ; 8BC4 AE 34 31             79DA LDB flyby_active
        stx  rB                              ; 8BC7 86 00
        beq  loc_8BE9                        ; 8BC9 F0 1E                79DD BEQ loc_79F1
        ; 79DF LEAU ,U  (no code needed here)
        ldx  rRU+1                           ; 8BCB A6 06                79E1 CMPU #$32F0
        cpx  #>($32F0-80)                    ; 8BCD E0 32
        bne  loc_8BD5                        ; 8BCF D0 04
        ldx  rRU                             ; 8BD1 A6 05
        cpx  #<($32F0-80)                    ; 8BD3 E0 A0
loc_8BD5:
        bne  loc_8BDA                        ; 8BD5 D0 03                79E5 LBEQ flyby_collect
        jmp  flyby_collect                   ; 8BD7 4C CA 86
loc_8BDA:
        ldx  rRU+1                           ; 8BDA A6 06                79E9 CMPU #$3310
        cpx  #>($3310-80)                    ; 8BDC E0 32
        bne  loc_8BE4                        ; 8BDE D0 04
        ldx  rRU                             ; 8BE0 A6 05
        cpx  #<($3310-80)                    ; 8BE2 E0 C0
loc_8BE4:
        bne  loc_8BE9                        ; 8BE4 D0 03                79ED LBEQ flyby_collect
        jmp  flyby_collect                   ; 8BE6 4C CA 86
loc_8BE9:
        ldy  #83                             ; 8BE9 A0 53                79F1 LDB <<3,X
        tax                                  ; 8BEB AA
        lda  (rRX),y                         ; 8BEC B1 01
        sta  rB                              ; 8BEE 85 00
        sax                                  ; 8BF0 22
        beq  hit_apply                       ; 8BF1 F0 03                79F3 BEQ hit_apply
        inc  tmp_52                          ; 8BF3 EE 52 2A             79F5 INC <tmp_52
hit_apply:
        ldy  #66                             ; 8BF6 A0 42                79F7 LDB <<-$0E,X   ; holding an item: item-hit flags
        tax                                  ; 8BF8 AA
        lda  (rRX),y                         ; 8BF9 B1 01
        sta  rB                              ; 8BFB 85 00
        sax                                  ; 8BFD 22
        beq  loc_8C03                        ; 8BFE F0 03                79F9 BNE hit_apply_item
        jmp  hit_apply_item                  ; 8C00 4C A2 8C
loc_8C03:
        ldy  #79                             ; 8C03 A0 4F                79FB LDB <<-1,X   ; item object already in play
        tax                                  ; 8C05 AA
        lda  (rRX),y                         ; 8C06 B1 01
        sta  rB                              ; 8C08 85 00
        sax                                  ; 8C0A 22
        bne  loc_8C4A                        ; 8C0B D0 3D                79FD BNE loc_7A20
        ldx  boss_round                      ; 8C0D AE 98 2A             79FF LDB <boss_round
        stx  rB                              ; 8C10 86 00
        bne  loc_8C21                        ; 8C12 D0 0D                7A01 BNE loc_7A09
        ldx  tmp_50                          ; 8C14 AE 50 2A             7A03 LDB <tmp_50
        stx  rB                              ; 8C17 86 00
        ldx  rB                              ; 8C19 A6 00                7A05 CMPB #$06
        cpx  #$06                            ; 8C1B E0 06
        bcc  loc_8C4A                        ; 8C1D 90 2B                7A07 BLS loc_7A20
        beq  loc_8C4A                        ; 8C1F F0 29
        ; 7A09 LEAU ,U  (no code needed here)
loc_8C21:
        ldx  rRU+1                           ; 8C21 A6 06                7A0B CMPU #$31B0   ; the first enemy's two records
        cpx  #>($31B0-80)                    ; 8C23 E0 31
        bne  loc_8C2B                        ; 8C25 D0 04
        ldx  rRU                             ; 8C27 A6 05
        cpx  #<($31B0-80)                    ; 8C29 E0 60
loc_8C2B:
        beq  loc_8C39                        ; 8C2B F0 0C                7A0F BEQ loc_7A17
        ldx  rRU+1                           ; 8C2D A6 06                7A11 CMPU #$31D0
        cpx  #>($31D0-80)                    ; 8C2F E0 31
        bne  loc_8C37                        ; 8C31 D0 04
        ldx  rRU                             ; 8C33 A6 05
        cpx  #<($31D0-80)                    ; 8C35 E0 80
loc_8C37:
        bne  loc_8C4A                        ; 8C37 D0 11                7A15 BNE loc_7A20
loc_8C39:
        ldx  #$01                            ; 8C39 A2 01                7A17 LDB #$01
        stx  rB                              ; 8C3B 86 00
        ldy  #79                             ; 8C3D A0 4F                7A19 STB <<-1,X   ; release the item
        tax                                  ; 8C3F AA
        lda  rB                              ; 8C40 A5 00
        sta  (rRX),y                         ; 8C42 91 01
        sax                                  ; 8C44 22
        inc  special_hit_count               ; 8C45 EE 33 31             7A1B INC special_hit_count
        bra  loc_8C5E                        ; 8C48 80 14                7A1E BRA loc_7A2C
loc_8C4A:
        ldy  #66                             ; 8C4A A0 42                7A20 LDB <<-$0E,X
        tax                                  ; 8C4C AA
        lda  (rRX),y                         ; 8C4D B1 01
        sta  rB                              ; 8C4F 85 00
        sax                                  ; 8C51 22
        bne  loc_8C5E                        ; 8C52 D0 0A                7A22 BNE loc_7A2C
        ldx  item_throw_timer                ; 8C54 AE 59 31             7A24 LDB item_throw_timer
        stx  rB                              ; 8C57 86 00
        bne  loc_8C5E                        ; 8C59 D0 03                7A27 BNE loc_7A2C
        stz  special_hit_count               ; 8C5B 9C 33 31             7A29 CLR special_hit_count
loc_8C5E:
        ldy  #77                             ; 8C5E A0 4D                7A2C LDB <<-3,X
        tax                                  ; 8C60 AA
        lda  (rRX),y                         ; 8C61 B1 01
        sta  rB                              ; 8C63 85 00
        sax                                  ; 8C65 22
        bne  loc_8C6C                        ; 8C66 D0 04                7A2E BNE loc_7A34
        ora  #$90                            ; 8C68 09 90                7A30 ORA #$90   ; kick, facing right
        bra  loc_8C6E                        ; 8C6A 80 02                7A32 BRA loc_7A36
loc_8C6C:
        ora  #$B0                            ; 8C6C 09 B0                7A34 ORA #$B0   ; kick, facing left
loc_8C6E:
        ldy  #88                             ; 8C6E A0 58                7A36 STA <<8,U
        sta  (rRU),y                         ; 8C70 91 05
        ldy  #83                             ; 8C72 A0 53                7A38 LDB <<3,X
        lda  (rRX),y                         ; 8C74 B1 01
        sta  rB                              ; 8C76 85 00
        beq  loc_8C7D                        ; 8C78 F0 03                7A3A BEQ loc_7A3E
        inc  tmp_52                          ; 8C7A EE 52 2A             7A3C INC <tmp_52
loc_8C7D:
        lda  combo_timer                     ; 8C7D AD 30 31             7A3E LDA combo_timer   ; combo window
        bne  loc_8C8C                        ; 8C80 D0 0A                7A41 BNE loc_7A4D
        lda  #$10                            ; 8C82 A9 10                7A43 LDA #$10
        sta  combo_timer                     ; 8C84 8D 30 31             7A45 STA combo_timer
        stz  combo_hit                       ; 8C87 9C 31 31             7A48 CLR combo_hit
        bra  loc_8C91                        ; 8C8A 80 05                7A4B BRA loc_7A52
loc_8C8C:
        lda  #$01                            ; 8C8C A9 01                7A4D LDA #$01
        sta  combo_hit                       ; 8C8E 8D 31 31             7A4F STA combo_hit
loc_8C91:
        ldx  rRU                             ; 8C91 A6 05                7A52 PSHS U
        phx                                  ; 8C93 DA
        ldx  rRU+1                           ; 8C94 A6 06
        phx                                  ; 8C96 DA
        jsr  snd_sfx_0d                      ; 8C97 20 2F F9             7A54 JSR snd_sfx_0d
        plx                                  ; 8C9A FA                   7A57 PULS U
        stx  rRU+1                           ; 8C9B 86 06
        plx                                  ; 8C9D FA
        stx  rRU                             ; 8C9E 86 05
        bra  hit_score_popup                 ; 8CA0 80 3D                7A59 BRA hit_score_popup
hit_apply_item:
        ldy  #77                             ; 8CA2 A0 4D                7A5B LDB <<-3,X
        tax                                  ; 8CA4 AA
        lda  (rRX),y                         ; 8CA5 B1 01
        sta  rB                              ; 8CA7 85 00
        sax                                  ; 8CA9 22
        bne  loc_8CBF                        ; 8CAA D0 13                7A5D BNE loc_7A6D
        ldx  hit_dir_unused                  ; 8CAC AE 88 2A             7A5F LDB <hit_dir_unused
        stx  rB                              ; 8CAF 86 00
        bmi  loc_8CB7                        ; 8CB1 30 04                7A61 BMI loc_7A67
        ora  #$50                            ; 8CB3 09 50                7A63 ORA #$50
        bra  loc_8CB9                        ; 8CB5 80 02                7A65 BRA loc_7A69
loc_8CB7:
        ora  #$40                            ; 8CB7 09 40                7A67 ORA #$40
loc_8CB9:
        ldy  #88                             ; 8CB9 A0 58                7A69 STA <<8,U
        sta  (rRU),y                         ; 8CBB 91 05
        bra  hit_score_popup                 ; 8CBD 80 20                7A6B BRA hit_score_popup
loc_8CBF:
        ldx  hit_dir_unused                  ; 8CBF AE 88 2A             7A6D LDB <hit_dir_unused
        stx  rB                              ; 8CC2 86 00
        bmi  loc_8CCA                        ; 8CC4 30 04                7A6F BMI loc_7A75
        ora  #$70                            ; 8CC6 09 70                7A71 ORA #$70
        bra  loc_8CCC                        ; 8CC8 80 02                7A73 BRA loc_7A77
loc_8CCA:
        ora  #$60                            ; 8CCA 09 60                7A75 ORA #$60
loc_8CCC:
        ldy  #88                             ; 8CCC A0 58                7A77 STA <<8,U
        sta  (rRU),y                         ; 8CCE 91 05
        ldx  rRU                             ; 8CD0 A6 05                7A79 PSHS U
        phx                                  ; 8CD2 DA
        ldx  rRU+1                           ; 8CD3 A6 06
        phx                                  ; 8CD5 DA
        jsr  snd_sfx_07_b                    ; 8CD6 20 19 F9             7A7B JSR snd_sfx_07_b
        plx                                  ; 8CD9 FA                   7A7E PULS U
        stx  rRU+1                           ; 8CDA 86 06
        plx                                  ; 8CDC FA
        stx  rRU                             ; 8CDD 86 05

; ---- hit_score_popup: remember the hit position and choose the score index:
; 1 normal, 4 airborne hit, 6 second hit inside the combo window.
hit_score_popup:
        ldy  #68                             ; 8CDF A0 44                7A80 LDA <<-$0C,U
        lda  (rRU),y                         ; 8CE1 B1 05
        ldy  #70                             ; 8CE3 A0 46                7A82 LDB <<-$0A,U
        tax                                  ; 8CE5 AA
        lda  (rRU),y                         ; 8CE6 B1 05
        sta  rB                              ; 8CE8 85 00
        sax                                  ; 8CEA 22
        sta  last_hit_xy                     ; 8CEB 8D 72 31             7A84 STD last_hit_xy
        ldx  rB                              ; 8CEE A6 00
        stx  last_hit_xy+1                   ; 8CF0 8E 73 31
        tax                                  ; 8CF3 AA                   7A87 ADDB #$10
        lda  rB                              ; 8CF4 A5 00
        clc                                  ; 8CF6 18
        adc  #$10                            ; 8CF7 69 10
        sta  rB                              ; 8CF9 85 00
        sax                                  ; 8CFB 22
        tax                                  ; 8CFC AA                   7A89 TFR D,U
        sec                                  ; 8CFD 38
        lda  rB                              ; 8CFE A5 00
        sbc  #80                             ; 8D00 E9 50
        sta  rRU                             ; 8D02 85 05
        txa                                  ; 8D04 8A
        sbc  #0                              ; 8D05 E9 00
        sta  rRU+1                           ; 8D07 85 06
        lda  #$01                            ; 8D09 A9 01                7A8B LDA #$01
        ldx  tmp_52                          ; 8D0B AE 52 2A             7A8D LDB <tmp_52
        stx  rB                              ; 8D0E 86 00
        beq  loc_8D14                        ; 8D10 F0 02                7A8F BEQ loc_7A93
        lda  #$04                            ; 8D12 A9 04                7A91 LDA #$04
loc_8D14:
        ldx  item_mode                       ; 8D14 AE 63 31             7A93 LDB item_mode
        stx  rB                              ; 8D17 86 00
        ldx  rB                              ; 8D19 A6 00                7A96 CMPB #$01
        cpx  #$01                            ; 8D1B E0 01
        beq  award_points_at                 ; 8D1D F0 09                7A98 BEQ award_points_at
        ldx  combo_hit                       ; 8D1F AE 31 31             7A9A LDB combo_hit
        stx  rB                              ; 8D22 86 00
        beq  award_points_at                 ; 8D24 F0 02                7A9D BEQ award_points_at
        lda  #$06                            ; 8D26 A9 06                7A9F LDA #$06

; ---- award_points_at: A = score index, U = X:Y. Shows the point value and impact sprites,
; then posts score task (4) with index A+1. Also used by the boss code ($9FF7).
; Original bug, seen at runtime: while a popup is shown (or during the time warning) the new index is dropped and
; the previous award is posted again. The 3000 points for beating the boss were replaced in 6 of 6 cases.
award_points_at:
        sta  popup_points_index              ; 8D28 8D 5E 2A             7AA0 STA <popup_points_index
        ldx  hurry_active                    ; 8D2B AE 68 30             7AA1 LDB hurry_active
        stx  rB                              ; 8D2E 86 00
        beq  loc_8D35                        ; 8D30 F0 03                7AA2 BNE loc_7B02
        jmp  loc_8DF7                        ; 8D32 4C F7 8D
loc_8D35:
        pha                                  ; 8D35 48                   7AA3 PSHS A
        ldx  #<(popup_score_sprite-80)       ; 8D36 A2 70                7AA4 LDY #popup_score_sprite
        stx  rRY                             ; 8D38 86 03
        ldx  #>(popup_score_sprite-80)       ; 8D3A A2 33
        stx  rRY+1                           ; 8D3C 86 04
        lda  combo_hit                       ; 8D3E AD 31 31             7AAE LDA combo_hit
        bne  loc_8D4F                        ; 8D41 D0 0C                7AB1 BNE loc_7ABB
        ldy  #80                             ; 8D43 A0 50                7AB3 LDA ,Y
        lda  (rRY),y                         ; 8D45 B1 03
        beq  loc_8D4F                        ; 8D47 F0 06                7AB5 BEQ loc_7ABB
        plx                                  ; 8D49 FA                   7AB7 PULS B
        stx  rB                              ; 8D4A 86 00
        jmp  loc_8DF7                        ; 8D4C 4C F7 8D             7AB9 BRA loc_7B02
loc_8D4F:
        ldy  #80                             ; 8D4F A0 50                7ABB INC ,Y
        lda  (rRY),y                         ; 8D51 B1 03
        inc  a                               ; 8D53 1A
        sta  (rRY),y                         ; 8D54 91 03
        clc                                  ; 8D56 18                   7ABD TFR U,D
        lda  rRU                             ; 8D57 A5 05
        adc  #80                             ; 8D59 69 50
        sta  rB                              ; 8D5B 85 00
        lda  rRU+1                           ; 8D5D A5 06
        adc  #0                              ; 8D5F 69 00
        ldy  #84                             ; 8D61 A0 54                7ABF STA <<4,Y
        sta  (rRY),y                         ; 8D63 91 03
        ldy  #86                             ; 8D65 A0 56                7AC1 STB <<6,Y
        tax                                  ; 8D67 AA
        lda  rB                              ; 8D68 A5 00
        sta  (rRY),y                         ; 8D6A 91 03
        sax                                  ; 8D6C 22
        sta  popup_xy                        ; 8D6D 8D 5C 2A             7AC3 STD <popup_xy
        ldx  rB                              ; 8D70 A6 00
        stx  popup_xy+1                      ; 8D72 8E 5D 2A
        plx                                  ; 8D75 FA                   7AC5 PULS B
        stx  rB                              ; 8D76 86 00
        lda  rB                              ; 8D78 A5 00                7AC7 TFR B,A
        ldx  #<(popup_code_tbl-80)           ; 8D7A A2 39                7AC9 LDU #popup_code_tbl   ; sprite code of the point value
        stx  rRU                             ; 8D7C 86 05
        ldx  #>(popup_code_tbl-80)           ; 8D7E A2 CF
        stx  rRU+1                           ; 8D80 86 06
        tax                                  ; 8D82 AA                   7ACC LDA A,U
        clc                                  ; 8D83 18
        adc  #80                             ; 8D84 69 50
        tay                                  ; 8D86 A8
        txa                                  ; 8D87 8A
        lda  (rRU),y                         ; 8D88 B1 05
        ldy  #88                             ; 8D8A A0 58                7ACE STA <<8,Y
        sta  (rRY),y                         ; 8D8C 91 03
        lda  #$80                            ; 8D8E A9 80                7AD0 LDA #$80
        ldy  #89                             ; 8D90 A0 59                7AD2 STA <<9,Y
        sta  (rRY),y                         ; 8D92 91 03
        lda  #$20                            ; 8D94 A9 20                7AD4 LDA #$20
        ldy  #98                             ; 8D96 A0 62                7AD6 STA <$12,Y
        sta  (rRY),y                         ; 8D98 91 03
        ldx  rB                              ; 8D9A A6 00                7AD9 STB <popup_points_index
        stx  popup_points_index              ; 8D9C 8E 5E 2A
        lda  hurry_active                    ; 8D9F AD 68 30             7ADB LDA hurry_active
        bne  loc_8DF7                        ; 8DA2 D0 53                7ADE BNE loc_7B02
        ldx  #<(popup_fx_sprite-80)          ; 8DA4 A2 90                7AE0 LDY #popup_fx_sprite   ; second sprite: impact flash beside the hit
        stx  rRY                             ; 8DA6 86 03
        ldx  #>(popup_fx_sprite-80)          ; 8DA8 A2 33
        stx  rRY+1                           ; 8DAA 86 04
        ldy  #80                             ; 8DAC A0 50                7AE4 INC ,Y
        lda  (rRY),y                         ; 8DAE B1 03
        inc  a                               ; 8DB0 1A
        sta  (rRY),y                         ; 8DB1 91 03
        lda  #$20                            ; 8DB3 A9 20                7AE6 LDA #$20
        ldy  #98                             ; 8DB5 A0 62                7AE8 STA <$12,Y
        sta  (rRY),y                         ; 8DB7 91 03
        ldx  popup_xy+1                      ; 8DB9 AE 5D 2A             7AEB LDD <popup_xy
        stx  rB                              ; 8DBC 86 00
        lda  popup_xy                        ; 8DBE AD 5C 2A
        tax                                  ; 8DC1 AA                   7AED SUBB #$08
        lda  rB                              ; 8DC2 A5 00
        sec                                  ; 8DC4 38
        sbc  #$08                            ; 8DC5 E9 08
        sta  rB                              ; 8DC7 85 00
        sax                                  ; 8DC9 22
        ldy  #86                             ; 8DCA A0 56                7AEF STB <<6,Y
        tax                                  ; 8DCC AA
        lda  rB                              ; 8DCD A5 00
        sta  (rRY),y                         ; 8DCF 91 03
        sax                                  ; 8DD1 22
        ldy  #77                             ; 8DD2 A0 4D                7AF1 LDB <<-3,X
        tax                                  ; 8DD4 AA
        lda  (rRX),y                         ; 8DD5 B1 01
        sta  rB                              ; 8DD7 85 00
        sax                                  ; 8DD9 22
        bne  loc_8DE1                        ; 8DDA D0 05                7AF3 BNE loc_7AF9
        clc                                  ; 8DDC 18                   7AF5 ADDA #$05
        adc  #$05                            ; 8DDD 69 05
        bra  loc_8DE4                        ; 8DDF 80 03                7AF7 BRA loc_7AFB
loc_8DE1:
        sec                                  ; 8DE1 38                   7AF9 SUBA #$05
        sbc  #$05                            ; 8DE2 E9 05
loc_8DE4:
        ldy  #84                             ; 8DE4 A0 54                7AFB STA <<4,Y
        sta  (rRY),y                         ; 8DE6 91 03
        ldx  #<($2880)                       ; 8DE8 A2 80                7AFD LDD #$2880
        stx  rB                              ; 8DEA 86 00
        lda  #>($2880)                       ; 8DEC A9 28
        ldy  #88                             ; 8DEE A0 58                7B00 STD <<8,Y
        sta  (rRY),y                         ; 8DF0 91 03
        iny                                  ; 8DF2 C8
        lda  rB                              ; 8DF3 A5 00
        sta  (rRY),y                         ; 8DF5 91 03
loc_8DF7:
        ldx  popup_points_index              ; 8DF7 AE 5E 2A             7B02 LDB <popup_points_index
        stx  rB                              ; 8DFA 86 00
        inc  rB                              ; 8DFC E6 00                7B04 INCB
        lda  #$04                            ; 8DFE A9 04                7B05 LDA #$04
        jsr  post_task                       ; 8E00 20 37 FA             7B07 JSR post_task
        stz  combo_hit                       ; 8E03 9C 31 31             7B0A CLR combo_hit
        rts                                  ; 8E06 60                   7B0D RTS

; ---- damage_popup: sprite above the player chosen by pl_damage (damage_popup_code_tbl), $30 frames.
damage_popup:
        ldy  #65                             ; 8E07 A0 41                7B0E LDA <<-$0F,X
        lda  (rRX),y                         ; 8E09 B1 01
        cmp  #$04                            ; 8E0B C9 04                7B10 CMPA #$04
        beq  loc_8E4B                        ; 8E0D F0 3C                7B12 BEQ loc_7B37
        ldx  hurry_active                    ; 8E0F AE 68 30             7B14 LDB hurry_active
        stx  rB                              ; 8E12 86 00
        bne  loc_8E4B                        ; 8E14 D0 35                7B17 BNE loc_7B37
        ldx  #<(damage_popup_code_tbl-80)    ; 8E16 A2 44                7B19 LDU #damage_popup_code_tbl
        stx  rRU                             ; 8E18 86 05
        ldx  #>(damage_popup_code_tbl-80)    ; 8E1A A2 CF
        stx  rRU+1                           ; 8E1C 86 06
        tax                                  ; 8E1E AA                   7B1C LDA A,U
        clc                                  ; 8E1F 18
        adc  #80                             ; 8E20 69 50
        tay                                  ; 8E22 A8
        txa                                  ; 8E23 8A
        lda  (rRU),y                         ; 8E24 B1 05
        ldx  #$80                            ; 8E26 A2 80                7B1E LDB #$80
        stx  rB                              ; 8E28 86 00
        sta  spr33E0_code                    ; 8E2A 8D E8 33             7B20 STD spr33E0_code
        ldx  rB                              ; 8E2D A6 00
        stx  spr33E0_code+1                  ; 8E2F 8E E9 33
        lda  #$30                            ; 8E32 A9 30                7B23 LDA #$30
        sta  popup_fx_sprite                 ; 8E34 8D E0 33             7B25 STA popup_fx_sprite
        sta  popup_fx_timer                  ; 8E37 8D F2 33             7B28 STA popup_fx_timer
        ldy  #68                             ; 8E3A A0 44                7B2B LDA <<-$0C,X
        lda  (rRX),y                         ; 8E3C B1 01
        sta  spr33E0_x                       ; 8E3E 8D E4 33             7B2D STA spr33E0_x
        ldy  #70                             ; 8E41 A0 46                7B30 LDA <<-$0A,X
        lda  (rRX),y                         ; 8E43 B1 01
        clc                                  ; 8E45 18                   7B32 ADDA #$20
        adc  #$20                            ; 8E46 69 20
        sta  spr33E0_y                       ; 8E48 8D E6 33             7B34 STA spr33E0_y
loc_8E4B:
        rts                                  ; 8E4B 60                   7B37 RTS

; ---- round_clear_sequence: (jumped to from $6A86 / $A64D) pose the player, turn each
; remaining energy unit into a bonus (one per 16 frames, score index 7), then show the
; victory sprites; clear_timer counts down from $D0.
round_clear_sequence:
        jsr  update_enemies                  ; 8E4C 20 C9 5E             7B38 JSR update_enemies
        jsr  scroll_camera                   ; 8E4F 20 D6 77             7B3B JSR scroll_camera
        jsr  redraw_edge_column              ; 8E52 20 1F E8             7B3E JSR redraw_edge_column
        ldx  #<(pl_dead-80)                  ; 8E55 A2 C0                7B41 LDX #pl_dead
        stx  rRX                             ; 8E57 86 01
        ldx  #>(pl_dead-80)                  ; 8E59 A2 30
        stx  rRX+1                           ; 8E5B 86 02
        lda  clear_timer                     ; 8E5D AD 31 30             7B44 LDA clear_timer
        bne  clear_bonus_tick                ; 8E60 D0 3D                7B47 BNE clear_bonus_tick   ; first frame: set up
        lda  #$D0                            ; 8E62 A9 D0                7B49 LDA #$D0
        sta  clear_timer                     ; 8E64 8D 31 30             7B4B STA clear_timer
        sta  contact_lock                    ; 8E67 8D 32 30             7B4E STA contact_lock
        ldy  #65                             ; 8E6A A0 41                7B51 LDA <<-$0F,X
        lda  (rRX),y                         ; 8E6C B1 01
        sta  clear_damage_saved              ; 8E6E 8D 5C 31             7B53 STA clear_damage_saved
        ldx  #<($0F07)                       ; 8E71 A2 07                7B56 LDD #$0F07
        stx  rB                              ; 8E73 86 00
        lda  #>($0F07)                       ; 8E75 A9 0F
        sta  pl_body_code                    ; 8E77 8D 08 31             7B59 STA pl_body_code
        ldx  rB                              ; 8E7A A6 00                7B5C STB pl_upper_code
        stx  pl_upper_code                   ; 8E7C 8E 28 31
        lda  #$80                            ; 8E7F A9 80                7B5F LDA #$80
        sta  pl_body_attr                    ; 8E81 8D 09 31             7B61 STA pl_body_attr
        sta  pl_upper_attr                   ; 8E84 8D 29 31             7B64 STA pl_upper_attr
        lda  pl_x                            ; 8E87 AD 04 31             7B67 LDA pl_x
        sta  pl_upper_x                      ; 8E8A 8D 24 31             7B6A STA pl_upper_x
        lda  pl_y                            ; 8E8D AD 06 31             7B6D LDA pl_y
        clc                                  ; 8E90 18                   7B70 ADDA #$10
        adc  #$10                            ; 8E91 69 10
        sta  pl_upper_y                      ; 8E93 8D 26 31             7B72 STA pl_upper_y
        stz  pl_limb_on                      ; 8E96 9C 40 31             7B75 CLR pl_limb_on
        stz  item_on                         ; 8E99 9C 60 31             7B78 CLR item_on
        stz  shot2_on                        ; 8E9C 9C 80 31             7B7B CLR shot2_on
clear_bonus_tick:
        ldx  #<(vram_3E23-80)                ; 8E9F A2 D3                7B7E LDY #vram_3E23
        stx  rRY                             ; 8EA1 86 03
        ldx  #>(vram_3E23-80)                ; 8EA3 A2 3D
        stx  rRY+1                           ; 8EA5 86 04
        ldx  #$01                            ; 8EA7 A2 01                7B82 LDB #$01
        stx  rB                              ; 8EA9 86 00
        ldy  #65                             ; 8EAB A0 41                7B84 LDA <<-$0F,X
        lda  (rRX),y                         ; 8EAD B1 01
        beq  loc_8EE2                        ; 8EAF F0 31                7B86 BEQ loc_7BA6
        cmp  #$04                            ; 8EB1 C9 04                7B88 CMPA #$04
        beq  loc_8ED0                        ; 8EB3 F0 1B                7B8A BEQ loc_7B96
loc_8EB5:
        tax                                  ; 8EB5 AA                   7B8C LEAY <-$20,Y
        sec                                  ; 8EB6 38
        lda  rRY                             ; 8EB7 A5 03
        sbc  #32                             ; 8EB9 E9 20
        sta  rRY                             ; 8EBB 85 03
        bcs  loc_8EC1                        ; 8EBD B0 02
        dec  rRY+1                           ; 8EBF C6 04
loc_8EC1:
        txa                                  ; 8EC1 8A
        ldy  #80                             ; 8EC2 A0 50                7B8F STB >-$400,Y   ; recolour the used cells of the energy bar
        tax                                  ; 8EC4 AA
        lda  rB                              ; 8EC5 A5 00
        phx                                  ; 8EC7 DA
        jsr  vput4Y                          ; 8EC8 20 3A E5
        plx                                  ; 8ECB FA
        sax                                  ; 8ECC 22
        dec  a                               ; 8ECD 3A                   7B93 DECA
        bne  loc_8EB5                        ; 8ECE D0 E5                7B94 BNE loc_7B8C
loc_8ED0:
        ldy  #65                             ; 8ED0 A0 41                7B96 LDA <<-$0F,X
        lda  (rRX),y                         ; 8ED2 B1 01
        cmp  #$04                            ; 8ED4 C9 04                7B98 CMPA #$04
        beq  clear_victory                   ; 8ED6 F0 4C                7B9A LBEQ clear_victory
        lda  frame_count_lo                  ; 8ED8 AD 20 2A             7B9E LDA <frame_count_lo
        and  #$0F                            ; 8EDB 29 0F                7BA0 ANDA #$0F
        beq  loc_8EE2                        ; 8EDD F0 03                7BA2 LBNE loc_7C93
        jmp  loc_902D                        ; 8EDF 4C 2D 90
loc_8EE2:
        ldx  #<(vram_3E23-80)                ; 8EE2 A2 D3                7BA6 LDY #vram_3E23
        stx  rRY                             ; 8EE4 86 03
        ldx  #>(vram_3E23-80)                ; 8EE6 A2 3D
        stx  rRY+1                           ; 8EE8 86 04
        ldy  #65                             ; 8EEA A0 41                7BAA INC <<-$0F,X   ; consume one energy unit
        lda  (rRX),y                         ; 8EEC B1 01
        inc  a                               ; 8EEE 1A
        sta  (rRX),y                         ; 8EEF 91 01
        ldy  #65                             ; 8EF1 A0 41                7BAC LDA <<-$0F,X
        lda  (rRX),y                         ; 8EF3 B1 01
        cmp  #$04                            ; 8EF5 C9 04                7BAE CMPA #$04
        beq  clear_victory                   ; 8EF7 F0 2B                7BB0 BEQ clear_victory
        ldx  #$01                            ; 8EF9 A2 01                7BB2 LDB #$01
        stx  rB                              ; 8EFB 86 00
loc_8EFD:
        tax                                  ; 8EFD AA                   7BB4 LEAY <-$20,Y
        sec                                  ; 8EFE 38
        lda  rRY                             ; 8EFF A5 03
        sbc  #32                             ; 8F01 E9 20
        sta  rRY                             ; 8F03 85 03
        bcs  loc_8F09                        ; 8F05 B0 02
        dec  rRY+1                           ; 8F07 C6 04
loc_8F09:
        txa                                  ; 8F09 8A
        dec  a                               ; 8F0A 3A                   7BB7 DECA
        bne  loc_8EFD                        ; 8F0B D0 F0                7BB8 BNE loc_7BB4
        ldy  #80                             ; 8F0D A0 50                7BBA STB >-$400,Y
        tax                                  ; 8F0F AA
        lda  rB                              ; 8F10 A5 00
        phx                                  ; 8F12 DA
        jsr  vput4Y                          ; 8F13 20 3A E5
        plx                                  ; 8F16 FA
        sax                                  ; 8F17 22
        jsr  snd_stop_sfx_02                 ; 8F18 20 D7 F8             7BBE JSR snd_stop_sfx_02
        ldx  #<($0407)                       ; 8F1B A2 07                7BC1 LDD #$0407   ; score task (4) index 7
        stx  rB                              ; 8F1D 86 00
        lda  #>($0407)                       ; 8F1F A9 04
        jmp  post_task                       ; 8F21 4C 37 FA             7BC4 JMP post_task
clear_victory:
        dec  clear_timer                     ; 8F24 CE 31 30             7BC7 DEC clear_timer
        lda  clear_timer                     ; 8F27 AD 31 30             7BCA LDA clear_timer
        cmp  #$C0                            ; 8F2A C9 C0                7BCD CMPA #$C0
        beq  loc_8F33                        ; 8F2C F0 05                7BCF LBHI loc_7C93
        bcc  loc_8F33                        ; 8F2E 90 03
        jmp  loc_902D                        ; 8F30 4C 2D 90
loc_8F33:
        lda  clear_damage_saved              ; 8F33 AD 5C 31             7BD3 LDA clear_damage_saved
        cmp  #$03                            ; 8F36 C9 03                7BD6 CMPA #$03   ; no bonus sprites when only one unit was left
        beq  clear_victory_pose              ; 8F38 F0 4F                7BD8 BEQ clear_victory_pose
        ldx  #<($70D0)                       ; 8F3A A2 D0                7BDA LDD #$70D0
        stx  rB                              ; 8F3C 86 00
        lda  #>($70D0)                       ; 8F3E A9 70
        sta  spr3360_x                       ; 8F40 8D 64 33             7BDD STA spr3360_x
        ldx  rB                              ; 8F43 A6 00                7BE0 STB spr3360_y
        stx  spr3360_y                       ; 8F45 8E 66 33
        ldx  rB                              ; 8F48 A6 00                7BE3 STB spr3380_y
        stx  spr3380_y                       ; 8F4A 8E 86 33
        clc                                  ; 8F4D 18                   7BE6 ADDA #$10
        adc  #$10                            ; 8F4E 69 10
        sta  spr3380_x                       ; 8F50 8D 84 33             7BE8 STA spr3380_x
        sta  spr3360_on                      ; 8F53 8D 60 33             7BEB STA spr3360_on
        sta  spr3380_on                      ; 8F56 8D 80 33             7BEE STA spr3380_on
        sta  upper_hit_3136                  ; 8F59 8D 36 31             7BF1 STA upper_hit_3136
        lda  clear_damage_saved              ; 8F5C AD 5C 31             7BF4 LDA clear_damage_saved
        ldx  #<(clear_popup_code_tbl-80)     ; 8F5F A2 4A                7BF7 LDU #clear_popup_code_tbl
        stx  rRU                             ; 8F61 86 05
        ldx  #>(clear_popup_code_tbl-80)     ; 8F63 A2 CF
        stx  rRU+1                           ; 8F65 86 06
        tax                                  ; 8F67 AA                   7BFA LDA A,U
        clc                                  ; 8F68 18
        adc  #80                             ; 8F69 69 50
        tay                                  ; 8F6B A8
        txa                                  ; 8F6C 8A
        lda  (rRU),y                         ; 8F6D B1 05
        ldx  #$80                            ; 8F6F A2 80                7BFC LDB #$80
        stx  rB                              ; 8F71 86 00
        sta  spr3360_code                    ; 8F73 8D 68 33             7BFE STD spr3360_code
        ldx  rB                              ; 8F76 A6 00
        stx  spr3360_code+1                  ; 8F78 8E 69 33
        ldx  #<($5080)                       ; 8F7B A2 80                7C01 LDD #$5080
        stx  rB                              ; 8F7D 86 00
        lda  #>($5080)                       ; 8F7F A9 50
        sta  spr3380_code                    ; 8F81 8D 88 33             7C04 STD spr3380_code
        ldx  rB                              ; 8F84 A6 00
        stx  spr3380_code+1                  ; 8F86 8E 89 33
clear_victory_pose:
        stz  shot2_on                        ; 8F89 9C 80 31             7C07 CLR shot2_on
        ldx  #<($1D15)                       ; 8F8C A2 15                7C0A LDD #$1D15
        stx  rB                              ; 8F8E 86 00
        lda  #>($1D15)                       ; 8F90 A9 1D
        sta  pl_body_code                    ; 8F92 8D 08 31             7C0D STA pl_body_code
        ldx  rB                              ; 8F95 A6 00                7C10 STB pl_upper_code
        stx  pl_upper_code                   ; 8F97 8E 28 31
        lda  pl_limb_code                    ; 8F9A AD 48 31             7C13 LDA pl_limb_code
        cmp  #$1E                            ; 8F9D C9 1E                7C16 CMPA #$1E
        bne  loc_8FA4                        ; 8F9F D0 03                7C18 BEQ loc_7C93   ; pose already set
        jmp  loc_902D                        ; 8FA1 4C 2D 90
loc_8FA4:
        jsr  snd_sfx_10                      ; 8FA4 20 03 F9             7C1A JSR snd_sfx_10
        ldx  #<($1E16)                       ; 8FA7 A2 16                7C1D LDD #$1E16
        stx  rB                              ; 8FA9 86 00
        lda  #>($1E16)                       ; 8FAB A9 1E
        sta  pl_limb_code                    ; 8FAD 8D 48 31             7C20 STA pl_limb_code
        ldx  rB                              ; 8FB0 A6 00                7C23 STB item_code
        stx  item_code                       ; 8FB2 8E 68 31
        ldx  #<($3132)                       ; 8FB5 A2 32                7C26 LDD #$3132
        stx  rB                              ; 8FB7 86 00
        lda  #>($3132)                       ; 8FB9 A9 31
        sta  spr33C0_code                    ; 8FBB 8D C8 33             7C29 STA spr33C0_code
        ldx  rB                              ; 8FBE A6 00                7C2C STB spr33E0_code
        stx  spr33E0_code                    ; 8FC0 8E E8 33
        lda  #$3B                            ; 8FC3 A9 3B                7C2F LDA #$3B
        sta  spr33A0_code                    ; 8FC5 8D A8 33             7C31 STA spr33A0_code
        lda  #$80                            ; 8FC8 A9 80                7C34 LDA #$80
        sta  pl_limb_on                      ; 8FCA 8D 40 31             7C36 STA pl_limb_on
        sta  item_on                         ; 8FCD 8D 60 31             7C39 STA item_on
        sta  pl_limb_attr                    ; 8FD0 8D 49 31             7C3C STA pl_limb_attr
        sta  item_attr                       ; 8FD3 8D 69 31             7C3F STA item_attr
        sta  pl_body_attr                    ; 8FD6 8D 09 31             7C42 STA pl_body_attr
        sta  pl_upper_attr                   ; 8FD9 8D 29 31             7C45 STA pl_upper_attr
        sta  spr33A0_attr                    ; 8FDC 8D A9 33             7C48 STA spr33A0_attr
        sta  spr33C0_attr                    ; 8FDF 8D C9 33             7C4B STA spr33C0_attr
        sta  spr33E0_attr                    ; 8FE2 8D E9 33             7C4E STA spr33E0_attr
        sta  spr33A0_on                      ; 8FE5 8D A0 33             7C51 STA spr33A0_on
        sta  popup_score_sprite              ; 8FE8 8D C0 33             7C54 STA popup_score_sprite
        sta  popup_fx_sprite                 ; 8FEB 8D E0 33             7C57 STA popup_fx_sprite
        lda  pl_x                            ; 8FEE AD 04 31             7C5A LDA pl_x
        sta  pl_upper_x                      ; 8FF1 8D 24 31             7C5D STA pl_upper_x
        clc                                  ; 8FF4 18                   7C60 ADDA #$10
        adc  #$10                            ; 8FF5 69 10
        sta  pl_limb_x                       ; 8FF7 8D 44 31             7C62 STA pl_limb_x
        sta  item_x                          ; 8FFA 8D 64 31             7C65 STA item_x
        lda  pl_x                            ; 8FFD AD 04 31             7C68 LDA pl_x
        sec                                  ; 9000 38                   7C6B SUBA #$08
        sbc  #$08                            ; 9001 E9 08
        sta  spr33C0_x                       ; 9003 8D C4 33             7C6D STA spr33C0_x
        clc                                  ; 9006 18                   7C70 ADDA #$10
        adc  #$10                            ; 9007 69 10
        sta  spr33E0_x                       ; 9009 8D E4 33             7C72 STA spr33E0_x
        clc                                  ; 900C 18                   7C75 ADDA #$10
        adc  #$10                            ; 900D 69 10
        sta  spr33A0_x                       ; 900F 8D A4 33             7C77 STA spr33A0_x
        lda  pl_y                            ; 9012 AD 06 31             7C7A LDA pl_y
        sta  pl_limb_y                       ; 9015 8D 46 31             7C7D STA pl_limb_y
        clc                                  ; 9018 18                   7C80 ADDA #$10
        adc  #$10                            ; 9019 69 10
        sta  pl_upper_y                      ; 901B 8D 26 31             7C82 STA pl_upper_y
        sta  item_y                          ; 901E 8D 66 31             7C85 STA item_y
        clc                                  ; 9021 18                   7C88 ADDA #$10
        adc  #$10                            ; 9022 69 10
        sta  spr33A0_y                       ; 9024 8D A6 33             7C8A STA spr33A0_y
        sta  spr33C0_y                       ; 9027 8D C6 33             7C8D STA spr33C0_y
        sta  spr33E0_y                       ; 902A 8D E6 33             7C90 STA spr33E0_y
loc_902D:
        lda  clear_timer                     ; 902D AD 31 30             7C93 LDA clear_timer
        cmp  #$A0                            ; 9030 C9 A0                7C96 CMPA #$A0
        bne  loc_9037                        ; 9032 D0 03                7C98 BNE loc_7C9D
        jsr  snd_stop_music_06               ; 9034 20 A8 F9             7C9A JSR snd_stop_music_06   ; jingle at clear_timer $A0
loc_9037:
        rts                                  ; 9037 60                   7C9D RTS

; ---- shot_test_enemies: hit test of the orbiting item / fired shot 1 ($3160), then fired
; shot 2 ($3180), against the enemy records (|dx| < 11, dy -8..+7).
shot_test_enemies:
        lda  boss_round                      ; 9038 AD 98 2A             7C9E LDA <boss_round
        bne  loc_9041                        ; 903B D0 04                7CA0 BNE loc_7CA6
        lda  #$11                            ; 903D A9 11                7CA2 LDA #$11
        bra  loc_9043                        ; 903F 80 02                7CA4 BRA loc_7CA8
loc_9041:
        lda  #$06                            ; 9041 A9 06                7CA6 LDA #$06
loc_9043:
        sta  tmp_50                          ; 9043 8D 50 2A             7CA8 STA <tmp_50
        stz  tmp_52                          ; 9046 9C 52 2A             7CAA CLR <tmp_52
        ldx  #<(enemy_ix-80)                 ; 9049 A2 60                7CAC LDU #enemy_ix
        stx  rRU                             ; 904B 86 05
        ldx  #>(enemy_ix-80)                 ; 904D A2 31
        stx  rRU+1                           ; 904F 86 06
        ldx  #<(item_vel_y-80)               ; 9051 A2 20                7CAF LDY #item_vel_y
        stx  rRY                             ; 9053 86 03
        ldx  #>(item_vel_y-80)               ; 9055 A2 31
        stx  rRY+1                           ; 9057 86 04
loc_9059:
        ldy  #68                             ; 9059 A0 44                7CB3 LDA <<-$0C,U
        lda  (rRU),y                         ; 905B B1 05
        ldy  #68                             ; 905D A0 44                7CB5 SUBA <<-$0C,Y
        sec                                  ; 905F 38
        sbc  (rRY),y                         ; 9060 F1 03
        clc                                  ; 9062 18                   7CB7 ADDA #$0B
        adc  #$0B                            ; 9063 69 0B
        cmp  #$16                            ; 9065 C9 16                7CB9 CMPA #$16
        bcc  loc_906B                        ; 9067 90 02                7CBB BCS loc_7CBF
        bra  loc_907B                        ; 9069 80 10                7CBD BRA loc_7CC9
loc_906B:
        ldy  #70                             ; 906B A0 46                7CBF LDA <<-$0A,U
        lda  (rRU),y                         ; 906D B1 05
        ldy  #70                             ; 906F A0 46                7CC1 SUBA <<-$0A,Y
        sec                                  ; 9071 38
        sbc  (rRY),y                         ; 9072 F1 03
        clc                                  ; 9074 18                   7CC3 ADDA #$08
        adc  #$08                            ; 9075 69 08
        cmp  #$10                            ; 9077 C9 10                7CC5 CMPA #$10
        bcc  loc_9092                        ; 9079 90 17                7CC7 BCS loc_7CD4
loc_907B:
        tax                                  ; 907B AA                   7CC9 LEAU <$20,U
        clc                                  ; 907C 18
        lda  rRU                             ; 907D A5 05
        adc  #32                             ; 907F 69 20
        sta  rRU                             ; 9081 85 05
        bcc  loc_9087                        ; 9083 90 02
        inc  rRU+1                           ; 9085 E6 06
loc_9087:
        txa                                  ; 9087 8A
        dec  tmp_50                          ; 9088 CE 50 2A             7CCC DEC <tmp_50
        bne  loc_9059                        ; 908B D0 CC                7CCE BNE loc_7CB3
        stz  tmp_51                          ; 908D 9C 51 2A             7CD0 CLR <tmp_51
        bra  loc_90D0                        ; 9090 80 3E                7CD2 BRA loc_7CFD
loc_9092:
        ldy  #64                             ; 9092 A0 40                7CD4 LDA <<-$10,U
        lda  (rRU),y                         ; 9094 B1 05
        beq  loc_907B                        ; 9096 F0 E3                7CD6 BEQ loc_7CC9
        ldy  #65                             ; 9098 A0 41                7CD8 LDA <<-$0F,U
        lda  (rRU),y                         ; 909A B1 05
        cmp  #$07                            ; 909C C9 07                7CDA CMPA #$07
        beq  loc_907B                        ; 909E F0 DB                7CDC BEQ loc_7CC9
        ldy  #88                             ; 90A0 A0 58                7CDE LDA <<8,U
        lda  (rRU),y                         ; 90A2 B1 05
        bit  #$C0                            ; 90A4 89 C0                7CE0 BITA #$C0
        bne  loc_907B                        ; 90A6 D0 D3                7CE2 BNE loc_7CC9
        ldx  flyby_active                    ; 90A8 AE 34 31             7CE4 LDB flyby_active
        stx  rB                              ; 90AB 86 00
        beq  loc_90CD                        ; 90AD F0 1E                7CE7 BEQ loc_7CFB
        ; 7CE9 LEAU ,U  (no code needed here)
        ldx  rRU+1                           ; 90AF A6 06                7CEB CMPU #$32F0
        cpx  #>($32F0-80)                    ; 90B1 E0 32
        bne  loc_90B9                        ; 90B3 D0 04
        ldx  rRU                             ; 90B5 A6 05
        cpx  #<($32F0-80)                    ; 90B7 E0 A0
loc_90B9:
        bne  loc_90BE                        ; 90B9 D0 03                7CEF LBEQ flyby_collect
        jmp  flyby_collect                   ; 90BB 4C CA 86
loc_90BE:
        ldx  rRU+1                           ; 90BE A6 06                7CF3 CMPU #$3310
        cpx  #>($3310-80)                    ; 90C0 E0 32
        bne  loc_90C8                        ; 90C2 D0 04
        ldx  rRU                             ; 90C4 A6 05
        cpx  #<($3310-80)                    ; 90C6 E0 C0
loc_90C8:
        bne  loc_90CD                        ; 90C8 D0 03                7CF7 LBEQ flyby_collect
        jmp  flyby_collect                   ; 90CA 4C CA 86
loc_90CD:
        jmp  loc_9163                        ; 90CD 4C 63 91             7CFB BRA loc_7D5E
loc_90D0:
        lda  item_mode                       ; 90D0 AD 63 31             7CFD LDA item_mode   ; mode 3 has no second shot
        cmp  #$03                            ; 90D3 C9 03                7D00 CMPA #$03
        beq  loc_912F                        ; 90D5 F0 58                7D02 BEQ loc_7D38
        lda  boss_round                      ; 90D7 AD 98 2A             7D04 LDA <boss_round
        bne  loc_90E0                        ; 90DA D0 04                7D06 BNE loc_7D0C
        lda  #$11                            ; 90DC A9 11                7D08 LDA #$11
        bra  loc_90E2                        ; 90DE 80 02                7D0A BRA loc_7D0E
loc_90E0:
        lda  #$06                            ; 90E0 A9 06                7D0C LDA #$06
loc_90E2:
        sta  tmp_50                          ; 90E2 8D 50 2A             7D0E STA <tmp_50
        stz  tmp_52                          ; 90E5 9C 52 2A             7D10 CLR <tmp_52
        ldx  #<(enemy_ix-80)                 ; 90E8 A2 60                7D12 LDU #enemy_ix
        stx  rRU                             ; 90EA 86 05
        ldx  #>(enemy_ix-80)                 ; 90EC A2 31
        stx  rRU+1                           ; 90EE 86 06
        ldx  #<(spr3180_ix-80)               ; 90F0 A2 40                7D15 LDY #spr3180_ix
        stx  rRY                             ; 90F2 86 03
        ldx  #>(spr3180_ix-80)               ; 90F4 A2 31
        stx  rRY+1                           ; 90F6 86 04
loc_90F8:
        ldy  #68                             ; 90F8 A0 44                7D19 LDA <<-$0C,U
        lda  (rRU),y                         ; 90FA B1 05
        ldy  #68                             ; 90FC A0 44                7D1B SUBA <<-$0C,Y
        sec                                  ; 90FE 38
        sbc  (rRY),y                         ; 90FF F1 03
        clc                                  ; 9101 18                   7D1D ADDA #$0B
        adc  #$0B                            ; 9102 69 0B
        cmp  #$16                            ; 9104 C9 16                7D1F CMPA #$16
        bcc  loc_910A                        ; 9106 90 02                7D21 BCS loc_7D25
        bra  loc_911A                        ; 9108 80 10                7D23 BRA loc_7D2F
loc_910A:
        ldy  #70                             ; 910A A0 46                7D25 LDA <<-$0A,U
        lda  (rRU),y                         ; 910C B1 05
        ldy  #70                             ; 910E A0 46                7D27 SUBA <<-$0A,Y
        sec                                  ; 9110 38
        sbc  (rRY),y                         ; 9111 F1 03
        clc                                  ; 9113 18                   7D29 ADDA #$08
        adc  #$08                            ; 9114 69 08
        cmp  #$10                            ; 9116 C9 10                7D2B CMPA #$10
        bcc  loc_9135                        ; 9118 90 1B                7D2D BCS loc_7D3D
loc_911A:
        tax                                  ; 911A AA                   7D2F LEAU <$20,U
        clc                                  ; 911B 18
        lda  rRU                             ; 911C A5 05
        adc  #32                             ; 911E 69 20
        sta  rRU                             ; 9120 85 05
        bcc  loc_9126                        ; 9122 90 02
        inc  rRU+1                           ; 9124 E6 06
loc_9126:
        txa                                  ; 9126 8A
        dec  tmp_50                          ; 9127 CE 50 2A             7D32 DEC <tmp_50
        bne  loc_90F8                        ; 912A D0 CC                7D34 BNE loc_7D19
        stz  tmp_51                          ; 912C 9C 51 2A             7D36 CLR <tmp_51
loc_912F:
        lda  boss_round                      ; 912F AD 98 2A             7D38 LDA <boss_round
        bne  boss_hit_test                   ; 9132 D0 7D                7D3A BNE boss_hit_test
        rts                                  ; 9134 60                   7D3C RTS
loc_9135:
        ldy  #64                             ; 9135 A0 40                7D3D LDA <<-$10,U
        lda  (rRU),y                         ; 9137 B1 05
        beq  loc_911A                        ; 9139 F0 DF                7D3F BEQ loc_7D2F
        ldy  #65                             ; 913B A0 41                7D41 LDA <<-$0F,U
        lda  (rRU),y                         ; 913D B1 05
        cmp  #$07                            ; 913F C9 07                7D43 CMPA #$07
        beq  loc_911A                        ; 9141 F0 D7                7D45 BEQ loc_7D2F
        ldy  #88                             ; 9143 A0 58                7D47 LDA <<8,U
        lda  (rRU),y                         ; 9145 B1 05
        bit  #$C0                            ; 9147 89 C0                7D49 BITA #$C0
        bne  loc_911A                        ; 9149 D0 CF                7D4B BNE loc_7D2F
        ldx  flyby_active                    ; 914B AE 34 31             7D4D LDB flyby_active
        stx  rB                              ; 914E 86 00
        beq  loc_9161                        ; 9150 F0 0F                7D50 BEQ loc_7D5C
        ; 7D52 LEAU ,U  (no code needed here)
        ldx  rRU+1                           ; 9152 A6 06                7D54 CMPU #$32F0
        cpx  #>($32F0-80)                    ; 9154 E0 32
        bne  loc_915C                        ; 9156 D0 04
        ldx  rRU                             ; 9158 A6 05
        cpx  #<($32F0-80)                    ; 915A E0 A0
loc_915C:
        bne  loc_9161                        ; 915C D0 03                7D58 LBEQ flyby_collect
        jmp  flyby_collect                   ; 915E 4C CA 86
loc_9161:
        bra  loc_9174                        ; 9161 80 11                7D5C BRA loc_7D68
loc_9163:
        ldy  #83                             ; 9163 A0 53                7D5E LDB <<3,X
        tax                                  ; 9165 AA
        lda  (rRX),y                         ; 9166 B1 01
        sta  rB                              ; 9168 85 00
        sax                                  ; 916A 22
        beq  loc_9170                        ; 916B F0 03                7D60 BEQ loc_7D64
        inc  tmp_52                          ; 916D EE 52 2A             7D62 INC <tmp_52
loc_9170:
        ora  #$B0                            ; 9170 09 B0                7D64 ORA #$B0
        bra  loc_9183                        ; 9172 80 0F                7D66 BRA loc_7D70
loc_9174:
        ldy  #83                             ; 9174 A0 53                7D68 LDB <<3,X
        tax                                  ; 9176 AA
        lda  (rRX),y                         ; 9177 B1 01
        sta  rB                              ; 9179 85 00
        sax                                  ; 917B 22
        beq  loc_9181                        ; 917C F0 03                7D6A BEQ loc_7D6E
        inc  tmp_52                          ; 917E EE 52 2A             7D6C INC <tmp_52
loc_9181:
        ora  #$90                            ; 9181 09 90                7D6E ORA #$90
loc_9183:
        ldy  #88                             ; 9183 A0 58                7D70 STA <<8,U
        sta  (rRU),y                         ; 9185 91 05
        ldy  #83                             ; 9187 A0 53                7D72 LDB <<3,X
        lda  (rRX),y                         ; 9189 B1 01
        sta  rB                              ; 918B 85 00
        beq  loc_9192                        ; 918D F0 03                7D74 BEQ loc_7D78
        inc  tmp_52                          ; 918F EE 52 2A             7D76 INC <tmp_52
loc_9192:
        lda  item_mode                       ; 9192 AD 63 31             7D78 LDA item_mode
        cmp  #$02                            ; 9195 C9 02                7D7B CMPA #$02   ; shooting mode: the shot disappears on a hit (the orbiting item, mode 3, stays)
        bne  loc_919E                        ; 9197 D0 05                7D7D BNE loc_7D81
        ldy  #64                             ; 9199 A0 40                7D7F CLR <<-$10,Y
        cla                                  ; 919B 62
        sta  (rRY),y                         ; 919C 91 03
loc_919E:
        ldx  rRU                             ; 919E A6 05                7D81 PSHS U
        phx                                  ; 91A0 DA
        ldx  rRU+1                           ; 91A1 A6 06
        phx                                  ; 91A3 DA
        jsr  snd_sfx_0d                      ; 91A4 20 2F F9             7D83 JSR snd_sfx_0d
        plx                                  ; 91A7 FA                   7D86 PULS U
        stx  rRU+1                           ; 91A8 86 06
        plx                                  ; 91AA FA
        stx  rRU                             ; 91AB 86 05
        jsr  hit_score_popup                 ; 91AD 20 DF 8C             7D88 JSR hit_score_popup
        rts                                  ; 91B0 60                   7D8B RTS

; ---- boss_hit_test: test the current attack (attack_source) against the records from $3260
; (|dx| < 10, |dy| < 10).
boss_hit_test:
        lda  boss_state                      ; 91B1 AD A1 32             7D8C LDA boss_state
        cmp  #$06                            ; 91B4 C9 06                7D8F CMPA #$06   ; boss already reacting / beaten
        bcc  loc_91BB                        ; 91B6 90 03                7D91 BLS loc_7D94
        beq  loc_91BB                        ; 91B8 F0 01
loc_91BA:
        rts                                  ; 91BA 60                   7D93 RTS
loc_91BB:
        lda  attack_source                   ; 91BB AD 55 31             7D94 LDA attack_source
        cmp  #$01                            ; 91BE C9 01                7D97 CMPA #$01
        bne  loc_91CF                        ; 91C0 D0 0D                7D99 BNE loc_7DA4
        sta  attack_source_count             ; 91C2 8D 56 31             7D9B STA attack_source_count
        ldx  #<(spr3140_ix-80)               ; 91C5 A2 00                7D9E LDY #spr3140_ix
        stx  rRY                             ; 91C7 86 03
        ldx  #>(spr3140_ix-80)               ; 91C9 A2 31
        stx  rRY+1                           ; 91CB 86 04
        bra  boss_test_source                ; 91CD 80 2E                7DA2 BRA boss_test_source
loc_91CF:
        cmp  #$02                            ; 91CF C9 02                7DA4 CMPA #$02
        bne  loc_91E2                        ; 91D1 D0 0F                7DA6 BNE loc_7DB3
        lda  #$01                            ; 91D3 A9 01                7DA8 LDA #$01
        sta  attack_source_count             ; 91D5 8D 56 31             7DAA STA attack_source_count
        ldx  #<(item_vel_y-80)               ; 91D8 A2 20                7DAD LDY #item_vel_y
        stx  rRY                             ; 91DA 86 03
        ldx  #>(item_vel_y-80)               ; 91DC A2 31
        stx  rRY+1                           ; 91DE 86 04
        bra  boss_test_source                ; 91E0 80 1B                7DB1 BRA boss_test_source
loc_91E2:
        cmp  #$03                            ; 91E2 C9 03                7DB3 CMPA #$03
        bne  loc_91BA                        ; 91E4 D0 D4                7DB5 BNE loc_7D93
        lda  #$02                            ; 91E6 A9 02                7DB7 LDA #$02
        sta  attack_source_count             ; 91E8 8D 56 31             7DB9 STA attack_source_count
        ldx  #<(item_vel_y-80)               ; 91EB A2 20                7DBC LDY #item_vel_y
        stx  rRY                             ; 91ED 86 03
        ldx  #>(item_vel_y-80)               ; 91EF A2 31
        stx  rRY+1                           ; 91F1 86 04
        bra  boss_test_source                ; 91F3 80 08                7DC0 BRA boss_test_source
loc_91F5:
        ldx  #<(spr3180_ix-80)               ; 91F5 A2 40                7DC2 LDY #spr3180_ix
        stx  rRY                             ; 91F7 86 03
        ldx  #>(spr3180_ix-80)               ; 91F9 A2 31
        stx  rRY+1                           ; 91FB 86 04
boss_test_source:
        lda  #$0B                            ; 91FD A9 0B                7DC6 LDA #$0B
        sta  tmp_50                          ; 91FF 8D 50 2A             7DC8 STA <tmp_50
        stz  tmp_52                          ; 9202 9C 52 2A             7DCA CLR <tmp_52
        ldx  #<(boss_body_ix-80)             ; 9205 A2 20                7DCC LDU #boss_body_ix
        stx  rRU                             ; 9207 86 05
        ldx  #>(boss_body_ix-80)             ; 9209 A2 32
        stx  rRU+1                           ; 920B 86 06
loc_920D:
        ldy  #68                             ; 920D A0 44                7DCF LDA <<-$0C,U
        lda  (rRU),y                         ; 920F B1 05
        ldy  #68                             ; 9211 A0 44                7DD1 SUBA <<-$0C,Y
        sec                                  ; 9213 38
        sbc  (rRY),y                         ; 9214 F1 03
        clc                                  ; 9216 18                   7DD3 ADDA #$0A
        adc  #$0A                            ; 9217 69 0A
        cmp  #$14                            ; 9219 C9 14                7DD5 CMPA #$14
        bcc  loc_921F                        ; 921B 90 02                7DD7 BCS loc_7DDB
        bra  loc_922F                        ; 921D 80 10                7DD9 BRA loc_7DE5
loc_921F:
        ldy  #70                             ; 921F A0 46                7DDB LDA <<-$0A,U
        lda  (rRU),y                         ; 9221 B1 05
        ldy  #70                             ; 9223 A0 46                7DDD SUBA <<-$0A,Y
        sec                                  ; 9225 38
        sbc  (rRY),y                         ; 9226 F1 03
        clc                                  ; 9228 18                   7DDF ADDA #$0A
        adc  #$0A                            ; 9229 69 0A
        cmp  #$14                            ; 922B C9 14                7DE1 CMPA #$14
        bcc  loc_924A                        ; 922D 90 1B                7DE3 BCS loc_7DF4
loc_922F:
        tax                                  ; 922F AA                   7DE5 LEAU <$20,U
        clc                                  ; 9230 18
        lda  rRU                             ; 9231 A5 05
        adc  #32                             ; 9233 69 20
        sta  rRU                             ; 9235 85 05
        bcc  loc_923B                        ; 9237 90 02
        inc  rRU+1                           ; 9239 E6 06
loc_923B:
        txa                                  ; 923B 8A
        dec  tmp_50                          ; 923C CE 50 2A             7DE8 DEC <tmp_50
        bne  loc_920D                        ; 923F D0 CC                7DEA BNE loc_7DCF
        dec  attack_source_count             ; 9241 CE 56 31             7DEC DEC attack_source_count
        bne  loc_91F5                        ; 9244 D0 AF                7DEF BNE loc_7DC2
        stz  tmp_51                          ; 9246 9C 51 2A             7DF1 CLR <tmp_51
        rts                                  ; 9249 60                   7DF3 RTS
loc_924A:
        ldy  #64                             ; 924A A0 40                7DF4 LDA <<-$10,U
        lda  (rRU),y                         ; 924C B1 05
        beq  loc_922F                        ; 924E F0 DF                7DF6 BEQ loc_7DE5
        lda  tmp_50                          ; 9250 AD 50 2A             7DF8 LDA <tmp_50
        cmp  #$06                            ; 9253 C9 06                7DFA CMPA #$06   ; first five records are the boss itself
        bcs  loc_925A                        ; 9255 B0 03                7DFC BLS boss_part_hit
        jmp  boss_part_hit                   ; 9257 4C 49 93
loc_925A:
        bne  loc_925F                        ; 925A D0 03
        jmp  boss_part_hit                   ; 925C 4C 49 93
loc_925F:
        cla                                  ; 925F 62                   7DFE CLRA
        sta  boss_substate                   ; 9260 8D A3 32             7DFF STA boss_substate
        sta  boss_cooldown                   ; 9263 8D AB 32             7E02 STA boss_cooldown
        sta  boss_body_state                 ; 9266 8D 61 32             7E05 STA boss_body_state
        sta  boss_body_dir                   ; 9269 8D 6D 32             7E08 STA boss_body_dir
        ldx  rRU                             ; 926C A6 05                7E0B PSHS U,X
        phx                                  ; 926E DA
        ldx  rRU+1                           ; 926F A6 06
        phx                                  ; 9271 DA
        ldx  rRX                             ; 9272 A6 01
        phx                                  ; 9274 DA
        ldx  rRX+1                           ; 9275 A6 02
        phx                                  ; 9277 DA
        ldx  #<(boss_body_ix-80)             ; 9278 A2 20                7E0D LDX #boss_body_ix
        stx  rRX                             ; 927A 86 01
        ldx  #>(boss_body_ix-80)             ; 927C A2 32
        stx  rRX+1                           ; 927E 86 02
        jsr  set_anim_from_state             ; 9280 20 A7 FA             7E10 JSR set_anim_from_state
        jsr  set_velocity_for_dir            ; 9283 20 A9 6E             7E13 JSR set_velocity_for_dir
        ldy  #192                            ; 9286 A0 C0                7E16 CLR <$70,X
        cla                                  ; 9288 62
        sta  (rRX),y                         ; 9289 91 01
        ldy  #224                            ; 928B A0 E0                7E19 CLR >$90,X
        cla                                  ; 928D 62
        sta  (rRX),y                         ; 928E 91 01
        tax                                  ; 9290 AA                   7E1D CLR >$D0,X
        clc                                  ; 9291 18
        lda  rRX                             ; 9292 A5 01
        adc  #<(208+80)                      ; 9294 69 20
        sta  rP                              ; 9296 85 07
        lda  rRX+1                           ; 9298 A5 02
        adc  #>(208+80)                      ; 929A 69 01
        sta  rP+1                            ; 929C 85 08
        txa                                  ; 929E 8A
        ldy  #0                              ; 929F A0 00
        cla                                  ; 92A1 62
        sta  (rP),y                          ; 92A2 91 07
        plx                                  ; 92A4 FA                   7E21 PULS X,U
        stx  rRX+1                           ; 92A5 86 02
        plx                                  ; 92A7 FA
        stx  rRX                             ; 92A8 86 01
        plx                                  ; 92AA FA
        stx  rRU+1                           ; 92AB 86 06
        plx                                  ; 92AD FA
        stx  rRU                             ; 92AE 86 05
        ldx  rRU                             ; 92B0 A6 05                7E23 PSHS U
        phx                                  ; 92B2 DA
        ldx  rRU+1                           ; 92B3 A6 06
        phx                                  ; 92B5 DA
        jsr  snd_sfx_12                      ; 92B6 20 AB F8             7E25 JSR snd_sfx_12
        plx                                  ; 92B9 FA                   7E28 PULS U
        stx  rRU+1                           ; 92BA 86 06
        plx                                  ; 92BC FA
        stx  rRU                             ; 92BD 86 05
        inc  boss_hit_count                  ; 92BF EE B4 32             7E2A INC boss_hit_count   ; count boss hits
        lda  boss_hit_count                  ; 92C2 AD B4 32             7E2D LDA boss_hit_count
        cmp  #$05                            ; 92C5 C9 05                7E30 CMPA #$05   ; fifth hit defeats the boss
        bcc  loc_92F8                        ; 92C7 90 2F                7E32 BCS loc_7E4D
        ldx  rRU                             ; 92C9 A6 05                7E34 PSHS U
        phx                                  ; 92CB DA
        ldx  rRU+1                           ; 92CC A6 06
        phx                                  ; 92CE DA
        jsr  snd_sfx_07                      ; 92CF 20 B6 F8             7E36 JSR snd_sfx_07
        plx                                  ; 92D2 FA                   7E39 PULS U
        stx  rRU+1                           ; 92D3 86 06
        plx                                  ; 92D5 FA
        stx  rRU                             ; 92D6 86 05
        lda  #$02                            ; 92D8 A9 02                7E3B LDA #$02
        sta  boss_round                      ; 92DA 8D 98 2A             7E3D STA <boss_round   ; boss_round = defeated
        ldx  rRX                             ; 92DD A6 01                7E3F PSHS X
        phx                                  ; 92DF DA
        ldx  rRX+1                           ; 92E0 A6 02
        phx                                  ; 92E2 DA
        ldx  #<(boss_ctl_ix-80)              ; 92E3 A2 60                7E41 LDX #boss_ctl_ix
        stx  rRX                             ; 92E5 86 01
        ldx  #>(boss_ctl_ix-80)              ; 92E7 A2 32
        stx  rRX+1                           ; 92E9 86 02
        jsr  boss_pose_stand                 ; 92EB 20 8E 54             7E44 JSR boss_pose_stand
        plx                                  ; 92EE FA                   7E47 PULS X
        stx  rRX+1                           ; 92EF 86 02
        plx                                  ; 92F1 FA
        stx  rRX                             ; 92F2 86 01
        lda  #$08                            ; 92F4 A9 08                7E49 LDA #$08
        bra  loc_92FA                        ; 92F6 80 02                7E4B BRA loc_7E4F
loc_92F8:
        lda  #$07                            ; 92F8 A9 07                7E4D LDA #$07
loc_92FA:
        sta  boss_state                      ; 92FA 8D A1 32             7E4F STA boss_state
        lda  #$01                            ; 92FD A9 01                7E52 LDA #$01
        sta  hit_test_mode                   ; 92FF 8D 61 31             7E54 STA hit_test_mode
        lda  attack_source                   ; 9302 AD 55 31             7E57 LDA attack_source
        cmp  #$01                            ; 9305 C9 01                7E5A CMPA #$01
        bne  loc_931F                        ; 9307 D0 16                7E5C BNE loc_7E6A
        lda  pl_limb_x                       ; 9309 AD 44 31             7E5E LDA pl_limb_x
        clc                                  ; 930C 18                   7E61 ADDA #$08
        adc  #$08                            ; 930D 69 08
        ldx  pl_limb_y                       ; 930F AE 46 31             7E63 LDB pl_limb_y
        stx  rB                              ; 9312 86 00
        tax                                  ; 9314 AA                   7E66 ADDB #$10
        lda  rB                              ; 9315 A5 00
        clc                                  ; 9317 18
        adc  #$10                            ; 9318 69 10
        sta  rB                              ; 931A 85 00
        sax                                  ; 931C 22
        bra  loc_9337                        ; 931D 80 18                7E68 BRA loc_7E72
loc_931F:
        ldy  #68                             ; 931F A0 44                7E6A LDA <<-$0C,U
        lda  (rRU),y                         ; 9321 B1 05
        clc                                  ; 9323 18                   7E6C ADDA #$08
        adc  #$08                            ; 9324 69 08
        ldy  #70                             ; 9326 A0 46                7E6E LDB <<-$0A,U
        tax                                  ; 9328 AA
        lda  (rRU),y                         ; 9329 B1 05
        sta  rB                              ; 932B 85 00
        sax                                  ; 932D 22
        tax                                  ; 932E AA                   7E70 ADDB #$10
        lda  rB                              ; 932F A5 00
        clc                                  ; 9331 18
        adc  #$10                            ; 9332 69 10
        sta  rB                              ; 9334 85 00
        sax                                  ; 9336 22
loc_9337:
        tax                                  ; 9337 AA                   7E72 TFR D,U
        sec                                  ; 9338 38
        lda  rB                              ; 9339 A5 00
        sbc  #80                             ; 933B E9 50
        sta  rRU                             ; 933D 85 05
        txa                                  ; 933F 8A
        sbc  #0                              ; 9340 E9 00
        sta  rRU+1                           ; 9342 85 06
        lda  #$06                            ; 9344 A9 06                7E74 LDA #$06   ; boss hit score index 6
        jmp  award_points_at                 ; 9346 4C 28 8D             7E76 JMP award_points_at

; Hit on one of the other records in the boss scan: flag it ($C0) and score index 4.
boss_part_hit:
        ldy  #88                             ; 9349 A0 58                7E79 LDA <<8,U
        lda  (rRU),y                         ; 934B B1 05
        bit  #$C0                            ; 934D 89 C0                7E7B BITA #$C0
        beq  loc_9354                        ; 934F F0 03                7E7D LBNE loc_7DE5
        jmp  loc_922F                        ; 9351 4C 2F 92
loc_9354:
        ora  #$C0                            ; 9354 09 C0                7E81 ORA #$C0
        ldy  #88                             ; 9356 A0 58                7E83 STA <<8,U
        sta  (rRU),y                         ; 9358 91 05
        lda  #$01                            ; 935A A9 01                7E85 LDA #$01
        sta  hit_test_mode                   ; 935C 8D 61 31             7E87 STA hit_test_mode
        ldx  rRU                             ; 935F A6 05                7E8A PSHS U,Y
        phx                                  ; 9361 DA
        ldx  rRU+1                           ; 9362 A6 06
        phx                                  ; 9364 DA
        ldx  rRY                             ; 9365 A6 03
        phx                                  ; 9367 DA
        ldx  rRY+1                           ; 9368 A6 04
        phx                                  ; 936A DA
        jsr  snd_sfx_0d                      ; 936B 20 2F F9             7E8C JSR snd_sfx_0d
        plx                                  ; 936E FA                   7E8F PULS Y,U
        stx  rRY+1                           ; 936F 86 04
        plx                                  ; 9371 FA
        stx  rRY                             ; 9372 86 03
        plx                                  ; 9374 FA
        stx  rRU+1                           ; 9375 86 06
        plx                                  ; 9377 FA
        stx  rRU                             ; 9378 86 05
        ldy  #68                             ; 937A A0 44                7E91 LDA <<-$0C,U
        lda  (rRU),y                         ; 937C B1 05
        ldy  #70                             ; 937E A0 46                7E93 LDB <<-$0A,U
        tax                                  ; 9380 AA
        lda  (rRU),y                         ; 9381 B1 05
        sta  rB                              ; 9383 85 00
        sax                                  ; 9385 22
        tax                                  ; 9386 AA                   7E95 ADDB #$10
        lda  rB                              ; 9387 A5 00
        clc                                  ; 9389 18
        adc  #$10                            ; 938A 69 10
        sta  rB                              ; 938C 85 00
        sax                                  ; 938E 22
        tax                                  ; 938F AA                   7E97 TFR D,U
        sec                                  ; 9390 38
        lda  rB                              ; 9391 A5 00
        sbc  #80                             ; 9393 E9 50
        sta  rRU                             ; 9395 85 05
        txa                                  ; 9397 8A
        sbc  #0                              ; 9398 E9 00
        sta  rRU+1                           ; 939A 85 06
        lda  #$04                            ; 939C A9 04                7E99 LDA #$04
        jmp  award_points_at                 ; 939E 4C 28 8D             7E9B JMP award_points_at
player_step:
        jsr  player_control                  ; 93A1 20 A7 93             7E9E JSR player_control
        jmp  item_blink                      ; 93A4 4C 4B A3             7EA1 JMP item_blink

; ---- player_control: orbit item (mode 3), fired shots (mode 2), then read the newly pressed
; controls and dispatch the action state (pl_action via player_state_tbl).
player_control:
        lda  item_type                       ; 93A7 AD 75 31             7EA4 LDA item_type
        cmp  #$03                            ; 93AA C9 03                7EA7 CMPA #$03
        bne  shots_update                    ; 93AC D0 44                7EA9 LBNE shots_update
        lda  item_phase                      ; 93AE AD 0F 31             7EAD LDA item_phase
        bne  shots_update                    ; 93B1 D0 3F                7EB0 BNE shots_update
        lda  item_mode                       ; 93B3 AD 63 31             7EB2 LDA item_mode
        cmp  #$03                            ; 93B6 C9 03                7EB5 CMPA #$03
        bne  shots_update                    ; 93B8 D0 38                7EB7 BNE shots_update
        lda  orbit_started                   ; 93BA AD 6F 31             7EB9 LDA orbit_started   ; start the orbit once
        bne  loc_93DF                        ; 93BD D0 20                7EBC BNE loc_7ED6
        cla                                  ; 93BF 62                   7EBE CLRA
        sta  orbit_angle                     ; 93C0 8D 7C 31             7EBF STA orbit_angle
        sta  orbit_quadrant                  ; 93C3 8D 7D 31             7EC2 STA orbit_quadrant
        lda  #$14                            ; 93C6 A9 14                7EC5 LDA #$14
        sta  orbit_radius                    ; 93C8 8D 7E 31             7EC7 STA orbit_radius
        sta  orbit_started                   ; 93CB 8D 6F 31             7ECA STA orbit_started
        sta  item_on                         ; 93CE 8D 60 31             7ECD STA item_on
        ldx  #<($0580)                       ; 93D1 A2 80                7ED0 LDD #$0580
        stx  rB                              ; 93D3 86 00
        lda  #>($0580)                       ; 93D5 A9 05
        sta  item_code                       ; 93D7 8D 68 31             7ED3 STD item_code
        ldx  rB                              ; 93DA A6 00
        stx  item_code+1                     ; 93DC 8E 69 31
loc_93DF:
        ldx  #<(item_vel_y-80)               ; 93DF A2 20                7ED6 LDX #item_vel_y
        stx  rRX                             ; 93E1 86 01
        ldx  #>(item_vel_y-80)               ; 93E3 A2 31
        stx  rRX+1                           ; 93E5 86 02
        jsr  update_orbit_object             ; 93E7 20 05 46             7ED9 JSR update_orbit_object   ; orbit motion around the player
        lda  #$02                            ; 93EA A9 02                7EDC LDA #$02
        sta  attack_source                   ; 93EC 8D 55 31             7EDE STA attack_source
        jsr  shot_test_enemies               ; 93EF 20 38 90             7EE1 JSR shot_test_enemies
shots_update:
        lda  shot_fire_req                   ; 93F2 AD 54 31             7EE4 LDA shot_fire_req
        bne  loc_93FA                        ; 93F5 D0 03                7EE7 LBEQ player_input
        jmp  player_input                    ; 93F7 4C F0 94
loc_93FA:
        lda  item_phase                      ; 93FA AD 0F 31             7EEB LDA item_phase
        beq  loc_9402                        ; 93FD F0 03                7EEE LBNE player_input
        jmp  player_input                    ; 93FF 4C F0 94
loc_9402:
        lda  item_mode                       ; 9402 AD 63 31             7EF2 LDA item_mode
        cmp  #$02                            ; 9405 C9 02                7EF5 CMPA #$02
        beq  loc_940C                        ; 9407 F0 03                7EF7 LBNE player_input
        jmp  player_input                    ; 9409 4C F0 94
loc_940C:
        ldx  #$02                            ; 940C A2 02                7EFB LDB #$02   ; two shots: record $3160 goes left, $3180 goes right
        stx  rB                              ; 940E 86 00
        ldx  rB                              ; 9410 A6 00                7EFD STB shot_loop_count
        stx  shot_loop_count                 ; 9412 8E 52 31
        ldx  #<(item_on-80)                  ; 9415 A2 10                7F00 LDU #item_on
        stx  rRU                             ; 9417 86 05
        ldx  #>(item_on-80)                  ; 9419 A2 31
        stx  rRU+1                           ; 941B 86 06
loc_941D:
        ldy  #80                             ; 941D A0 50                7F03 LDA ,U
        lda  (rRU),y                         ; 941F B1 05
        bne  loc_9459                        ; 9421 D0 36                7F05 BNE loc_7F21
        lda  pl_kick_req                     ; 9423 AD 15 31             7F07 LDA pl_kick_req
        bne  loc_942B                        ; 9426 D0 03                7F0A BEQ loc_7F68
        jmp  loc_94D8                        ; 9428 4C D8 94
loc_942B:
        lda  pl_x                            ; 942B AD 04 31             7F0C LDA pl_x
        ldx  pl_y                            ; 942E AE 06 31             7F0F LDB pl_y
        stx  rB                              ; 9431 86 00
        ldy  #84                             ; 9433 A0 54                7F12 STA <<4,U
        sta  (rRU),y                         ; 9435 91 05
        lda  rB                              ; 9437 A5 00                7F14 ADDB #$0A
        clc                                  ; 9439 18
        adc  #$0A                            ; 943A 69 0A
        sta  rB                              ; 943C 85 00
        ldy  #86                             ; 943E A0 56                7F16 STB <<6,U
        lda  rB                              ; 9440 A5 00
        sta  (rRU),y                         ; 9442 91 05
        ldy  #80                             ; 9444 A0 50                7F18 STB ,U
        lda  rB                              ; 9446 A5 00
        sta  (rRU),y                         ; 9448 91 05
        ldx  rRU                             ; 944A A6 05                7F1A PSHS U
        phx                                  ; 944C DA
        ldx  rRU+1                           ; 944D A6 06
        phx                                  ; 944F DA
        jsr  snd_sfx_0f                      ; 9450 20 7C F9             7F1C JSR snd_sfx_0f   ; shot sound
        plx                                  ; 9453 FA                   7F1F PULS U
        stx  rRU+1                           ; 9454 86 06
        plx                                  ; 9456 FA
        stx  rRU                             ; 9457 86 05
loc_9459:
        lda  shot_loop_count                 ; 9459 AD 52 31             7F21 LDA shot_loop_count
        cmp  #$01                            ; 945C C9 01                7F24 CMPA #$01
        bne  loc_949D                        ; 945E D0 3D                7F26 BNE loc_7F49
        ldx  #<($2680)                       ; 9460 A2 80                7F28 LDD #$2680
        stx  rB                              ; 9462 86 00
        lda  #>($2680)                       ; 9464 A9 26
        ldy  #88                             ; 9466 A0 58                7F2B STD <<8,U
        sta  (rRU),y                         ; 9468 91 05
        iny                                  ; 946A C8
        lda  rB                              ; 946B A5 00
        sta  (rRU),y                         ; 946D 91 05
        ldy  #84                             ; 946F A0 54                7F2D LDA <<4,U
        lda  (rRU),y                         ; 9471 B1 05
        clc                                  ; 9473 18                   7F2F ADDA #$04
        adc  #$04                            ; 9474 69 04
        ldy  #84                             ; 9476 A0 54                7F31 STA <<4,U
        sta  (rRU),y                         ; 9478 91 05
        ldx  rRU                             ; 947A A6 05                7F33 PSHS U
        phx                                  ; 947C DA
        ldx  rRU+1                           ; 947D A6 06
        phx                                  ; 947F DA
        lda  #$03                            ; 9480 A9 03                7F35 LDA #$03
        sta  attack_source                   ; 9482 8D 55 31             7F37 STA attack_source
        jsr  shot_test_enemies               ; 9485 20 38 90             7F3A JSR shot_test_enemies
        plx                                  ; 9488 FA                   7F3D PULS U
        stx  rRU+1                           ; 9489 86 06
        plx                                  ; 948B FA
        stx  rRU                             ; 948C 86 05
        ldy  #84                             ; 948E A0 54                7F3F LDA <<4,U
        lda  (rRU),y                         ; 9490 B1 05
        cmp  #$E8                            ; 9492 C9 E8                7F41 CMPA #$E8
        bcc  loc_94D8                        ; 9494 90 42                7F43 BCS loc_7F68
        ldy  #80                             ; 9496 A0 50                7F45 CLR ,U
        cla                                  ; 9498 62
        sta  (rRU),y                         ; 9499 91 05
        bra  loc_94D8                        ; 949B 80 3B                7F47 BRA loc_7F68
loc_949D:
        stz  rB                              ; 949D 64 00                7F49 LDD #$2600
        lda  #>($2600)                       ; 949F A9 26
        ldy  #88                             ; 94A1 A0 58                7F4C STD <<8,U
        sta  (rRU),y                         ; 94A3 91 05
        iny                                  ; 94A5 C8
        lda  rB                              ; 94A6 A5 00
        sta  (rRU),y                         ; 94A8 91 05
        ldy  #84                             ; 94AA A0 54                7F4E LDA <<4,U
        lda  (rRU),y                         ; 94AC B1 05
        sec                                  ; 94AE 38                   7F50 SUBA #$04
        sbc  #$04                            ; 94AF E9 04
        ldy  #84                             ; 94B1 A0 54                7F52 STA <<4,U
        sta  (rRU),y                         ; 94B3 91 05
        ldx  rRU                             ; 94B5 A6 05                7F54 PSHS U
        phx                                  ; 94B7 DA
        ldx  rRU+1                           ; 94B8 A6 06
        phx                                  ; 94BA DA
        lda  #$03                            ; 94BB A9 03                7F56 LDA #$03
        sta  attack_source                   ; 94BD 8D 55 31             7F58 STA attack_source
        jsr  shot_test_enemies               ; 94C0 20 38 90             7F5B JSR shot_test_enemies
        plx                                  ; 94C3 FA                   7F5E PULS U
        stx  rRU+1                           ; 94C4 86 06
        plx                                  ; 94C6 FA
        stx  rRU                             ; 94C7 86 05
        ldy  #84                             ; 94C9 A0 54                7F60 LDA <<4,U
        lda  (rRU),y                         ; 94CB B1 05
        cmp  #$10                            ; 94CD C9 10                7F62 CMPA #$10   ; left edge
        beq  loc_94D3                        ; 94CF F0 02                7F64 BHI loc_7F68
        bcs  loc_94D8                        ; 94D1 B0 05
loc_94D3:
        ldy  #80                             ; 94D3 A0 50                7F66 CLR ,U
        cla                                  ; 94D5 62
        sta  (rRU),y                         ; 94D6 91 05
loc_94D8:
        tax                                  ; 94D8 AA                   7F68 LEAU <$20,U
        clc                                  ; 94D9 18
        lda  rRU                             ; 94DA A5 05
        adc  #32                             ; 94DC 69 20
        sta  rRU                             ; 94DE 85 05
        bcc  loc_94E4                        ; 94E0 90 02
        inc  rRU+1                           ; 94E2 E6 06
loc_94E4:
        txa                                  ; 94E4 8A
        dec  shot_loop_count                 ; 94E5 CE 52 31             7F6B DEC shot_loop_count
        beq  loc_94ED                        ; 94E8 F0 03                7F6E BNE loc_7F03
        jmp  loc_941D                        ; 94EA 4C 1D 94
loc_94ED:
        stz  pl_kick_req                     ; 94ED 9C 15 31             7F70 CLR pl_kick_req
player_input:
        ldx  #<(pl_dead-80)                  ; 94F0 A2 C0                7F73 LDX #pl_dead
        stx  rRX                             ; 94F2 86 01
        ldx  #>(pl_dead-80)                  ; 94F4 A2 30
        stx  rRX+1                           ; 94F6 86 02
        ldy  #71                             ; 94F8 A0 47                7F76 LDD <<-$0A,X
        lda  (rRX),y                         ; 94FA B1 01
        sta  rB                              ; 94FC 85 00
        dey                                  ; 94FE 88
        lda  (rRX),y                         ; 94FF B1 01
        clc                                  ; 9501 18                   7F78 ADDA #$10
        adc  #$10                            ; 9502 69 10
        sta  pl_upper_y                      ; 9504 8D 26 31             7F7A STD pl_upper_y
        ldx  rB                              ; 9507 A6 00
        stx  pl_upper_y+1                    ; 9509 8E 27 31
        sta  pl_upper_on                     ; 950C 8D 20 31             7F7D STA pl_upper_on
        ldy  #90                             ; 950F A0 5A                7F80 LDA <<$0A,X
        lda  (rRX),y                         ; 9511 B1 01
        bne  loc_953F                        ; 9513 D0 2A                7F82 BNE loc_7F96
        ldy  #83                             ; 9515 A0 53                7F84 LDA <<3,X
        lda  (rRX),y                         ; 9517 B1 01
        bne  loc_953F                        ; 9519 D0 24                7F86 BNE loc_7F96
        stz  rB                              ; 951B 64 00                7F88 LDD #$0300
        lda  #>($0300)                       ; 951D A9 03
        ldy  #92                             ; 951F A0 5C                7F8B STD <<$0C,X
        sta  (rRX),y                         ; 9521 91 01
        iny                                  ; 9523 C8
        lda  rB                              ; 9524 A5 00
        sta  (rRX),y                         ; 9526 91 01
        ldx  #<($0580)                       ; 9528 A2 80                7F8D LDD #$0580
        stx  rB                              ; 952A 86 00
        lda  #>($0580)                       ; 952C A9 05
        ldy  #94                             ; 952E A0 5E                7F90 STD <<$0E,X
        sta  (rRX),y                         ; 9530 91 01
        iny                                  ; 9532 C8
        lda  rB                              ; 9533 A5 00
        sta  (rRX),y                         ; 9535 91 01
        ldy  #70                             ; 9537 A0 46                7F92 LDA <<-$0A,X
        lda  (rRX),y                         ; 9539 B1 01
        ldy  #91                             ; 953B A0 5B                7F94 STA <<$0B,X
        sta  (rRX),y                         ; 953D 91 01
loc_953F:
        ldx  #$01                            ; 953F A2 01                7F96 LDB #$01
        stx  rB                              ; 9541 86 00
        lda  ctrl_play_old                   ; 9543 AD 39 2A             7F98 LDA <ctrl_play_old
        eor  #$FF                            ; 9546 49 FF                7F9A COMA   ; newly pressed = current AND NOT previous
        and  ctrl_play                       ; 9548 2D 38 2A             7F9B ANDA <ctrl_play
        bit  #$01                            ; 954B 89 01                7F9D BITA #$01
        beq  loc_9557                        ; 954D F0 08                7F9F BEQ loc_7FA3
        ldy  #86                             ; 954F A0 56                7FA1 STB <<6,X
        tax                                  ; 9551 AA
        lda  rB                              ; 9552 A5 00
        sta  (rRX),y                         ; 9554 91 01
        sax                                  ; 9556 22
loc_9557:
        bit  #$02                            ; 9557 89 02                7FA3 BITA #$02
        beq  loc_9563                        ; 9559 F0 08                7FA5 BEQ loc_7FA9
        ldy  #86                             ; 955B A0 56                7FA7 STB <<6,X
        tax                                  ; 955D AA
        lda  rB                              ; 955E A5 00
        sta  (rRX),y                         ; 9560 91 01
        sax                                  ; 9562 22
loc_9563:
        bit  #$04                            ; 9563 89 04                7FA9 BITA #$04
        beq  loc_9573                        ; 9565 F0 0C                7FAB BEQ loc_7FB1
        ldx  #$0A                            ; 9567 A2 0A                7FAD LDB #$0A
        stx  rB                              ; 9569 86 00
        ldy  #86                             ; 956B A0 56                7FAF STB <<6,X
        tax                                  ; 956D AA
        lda  rB                              ; 956E A5 00
        sta  (rRX),y                         ; 9570 91 01
        sax                                  ; 9572 22
loc_9573:
        bit  #$08                            ; 9573 89 08                7FB1 BITA #$08
        beq  loc_9583                        ; 9575 F0 0C                7FB3 BEQ loc_7FB9
        ldx  #$14                            ; 9577 A2 14                7FB5 LDB #$14
        stx  rB                              ; 9579 86 00
        ldy  #86                             ; 957B A0 56                7FB7 STB <<6,X
        tax                                  ; 957D AA
        lda  rB                              ; 957E A5 00
        sta  (rRX),y                         ; 9580 91 01
        sax                                  ; 9582 22
loc_9583:
        bit  #$20                            ; 9583 89 20                7FB9 BITA #$20
        beq  loc_9593                        ; 9585 F0 0C                7FBB BEQ loc_7FC1   ; button 2 = jump
        ldx  #$01                            ; 9587 A2 01                7FBD LDB #$01
        stx  rB                              ; 9589 86 00
        ldy  #84                             ; 958B A0 54                7FBF STB <<4,X
        tax                                  ; 958D AA
        lda  rB                              ; 958E A5 00
        sta  (rRX),y                         ; 9590 91 01
        sax                                  ; 9592 22
loc_9593:
        bit  #$10                            ; 9593 89 10                7FC1 BITA #$10
        beq  loc_959D                        ; 9595 F0 06                7FC3 BEQ loc_7FC7   ; button 1 = kick
        ldy  #85                             ; 9597 A0 55                7FC5 STB <<5,X
        lda  rB                              ; 9599 A5 00
        sta  (rRX),y                         ; 959B 91 01
loc_959D:
        ldx  #<(player_state_tbl-80)         ; 959D A2 4D                7FC7 LDU #player_state_tbl
        stx  rRU                             ; 959F 86 05
        ldx  #>(player_state_tbl-80)         ; 95A1 A2 CF
        stx  rRU+1                           ; 95A3 86 06
        ldy  #90                             ; 95A5 A0 5A                7FCA LDA <<$0A,X
        lda  (rRX),y                         ; 95A7 B1 01
        asl  a                               ; 95A9 0A                   7FCC LSLA
        clc                                  ; 95AA 18                   7FCD JMP [A,U]
        adc  #80                             ; 95AB 69 50
        tay                                  ; 95AD A8
        lda  (rRU),y                         ; 95AE B1 05
        sta  rJ+1                            ; 95B0 85 0C
        iny                                  ; 95B2 C8
        lda  (rRU),y                         ; 95B3 B1 05
        sta  rJ                              ; 95B5 85 0B
        jmp  (rJ+$2000)                      ; 95B7 6C 0B 20

; ---- action 0: standing / walking on a floor.
act_idle_walk:
        lda  ctrl_play                       ; 95BA AD 38 2A             7FCF LDA <ctrl_play
        bit  #$04                            ; 95BD 89 04                7FD1 BITA #$04   ; up
        bne  try_floor_up                    ; 95BF D0 39                7FD3 BNE try_floor_up
        bit  #$08                            ; 95C1 89 08                7FD5 BITA #$08   ; down
        bne  try_floor_down                  ; 95C3 D0 43                7FD7 BNE try_floor_down
        lda  ctrl_play                       ; 95C5 AD 38 2A             7FD9 LDA <ctrl_play
        bit  #$01                            ; 95C8 89 01                7FDB BITA #$01
        beq  loc_95CF                        ; 95CA F0 03                7FDD LBNE act_walk_left
        jmp  act_walk_left                   ; 95CC 4C AD 99
loc_95CF:
        bit  #$02                            ; 95CF 89 02                7FE1 BITA #$02   ; right
        beq  loc_95D6                        ; 95D1 F0 03                7FE3 LBNE act_walk_right
        jmp  act_walk_right                  ; 95D3 4C 59 99
loc_95D6:
        ldy  #84                             ; 95D6 A0 54                7FE7 LDA <<4,X
        lda  (rRX),y                         ; 95D8 B1 01
        beq  loc_95DF                        ; 95DA F0 03                7FE9 LBNE act_jump
        jmp  act_jump                        ; 95DC 4C 7E 9A
loc_95DF:
        ldy  #85                             ; 95DF A0 55                7FED LDA <<5,X
        lda  (rRX),y                         ; 95E1 B1 01
        beq  loc_95E8                        ; 95E3 F0 03                7FEF LBNE act_kick
        jmp  act_kick                        ; 95E5 4C 21 9D
loc_95E8:
        ldy  #68                             ; 95E8 A0 44                7FF3 LDA <<-$0C,X
        lda  (rRX),y                         ; 95EA B1 01
        sta  pl_upper_x                      ; 95EC 8D 24 31             7FF5 STA pl_upper_x
        ldy  #70                             ; 95EF A0 46                7FF8 LDA <<-$0A,X
        lda  (rRX),y                         ; 95F1 B1 01
        clc                                  ; 95F3 18                   7FFA ADDA #$10
        adc  #$10                            ; 95F4 69 10
        sta  pl_upper_y                      ; 95F6 8D 26 31             7FFC STA pl_upper_y
        rts                                  ; 95F9 60                   7FFF RTS
try_floor_up:
        ldy  #91                             ; 95FA A0 5B                8000 LDB <<$0B,X
        lda  (rRX),y                         ; 95FC B1 01
        sta  rB                              ; 95FE 85 00
        ldx  rB                              ; 9600 A6 00                8002 CMPB #$A0   ; no floor above the top one
        cpx  #$A0                            ; 9602 E0 A0
        bne  act_floor_up                    ; 9604 D0 31                8004 BNE act_floor_up
        bra  loc_962F                        ; 9606 80 27                8006 BRA loc_801F
try_floor_down:
        ldy  #91                             ; 9608 A0 5B                8008 LDB <<$0B,X
        lda  (rRX),y                         ; 960A B1 01
        sta  rB                              ; 960C 85 00
        ldx  rB                              ; 960E A6 00                800A CMPB #$20   ; no floor below the bottom one
        cpx  #$20                            ; 9610 E0 20
        beq  loc_9617                        ; 9612 F0 03                800C LBNE act_floor_down
        jmp  act_floor_down                  ; 9614 4C 7E 97
loc_9617:
        ldy  #90                             ; 9617 A0 5A                8010 CLR <<$0A,X
        cla                                  ; 9619 62
        sta  (rRX),y                         ; 961A 91 01
        ldy  #84                             ; 961C A0 54                8012 LDA <<4,X
        lda  (rRX),y                         ; 961E B1 01
        beq  loc_9625                        ; 9620 F0 03                8014 LBNE act_jump
        jmp  act_jump                        ; 9622 4C 7E 9A
loc_9625:
        ldy  #85                             ; 9625 A0 55                8018 LDA <<5,X
        lda  (rRX),y                         ; 9627 B1 01
        beq  loc_962E                        ; 9629 F0 03                801A LBNE act_kick
        jmp  act_kick                        ; 962B 4C 21 9D
loc_962E:
        rts                                  ; 962E 60                   801E RTS
loc_962F:
        ldy  #90                             ; 962F A0 5A                801F CLR <<$0A,X
        cla                                  ; 9631 62
        sta  (rRX),y                         ; 9632 91 01
        jmp  act_jump                        ; 9634 4C 7E 9A             8021 JMP act_jump

; ---- action 1: jump up to the floor above (velocity 5.5, gravity $38).
act_floor_up:
        ldy  #90                             ; 9637 A0 5A                8024 LDA <<$0A,X
        lda  (rRX),y                         ; 9639 B1 01
        bne  floor_up_move                   ; 963B D0 29                8026 BNE floor_up_move
        ldx  #<($0B03)                       ; 963D A2 03                8028 LDD #$0B03
        stx  rB                              ; 963F 86 00
        lda  #>($0B03)                       ; 9641 A9 0B
        ldy  #72                             ; 9643 A0 48                802B STA <<-8,X
        sta  (rRX),y                         ; 9645 91 01
        ldx  rB                              ; 9647 A6 00                802D STB pl_upper_code
        stx  pl_upper_code                   ; 9649 8E 28 31
        ldx  rB                              ; 964C A6 00                8030 STB pl_upper_on
        stx  pl_upper_on                     ; 964E 8E 20 31
        lda  #$0C                            ; 9651 A9 0C                8033 LDA #$0C
        sta  pl_limb_on                      ; 9653 8D 40 31             8035 STA pl_limb_on
        sta  pl_limb_code                    ; 9656 8D 48 31             8038 STA pl_limb_code
        ldy  #68                             ; 9659 A0 44                803B LDA <<-$0C,X
        lda  (rRX),y                         ; 965B B1 01
        sta  pl_upper_x                      ; 965D 8D 24 31             803D STA pl_upper_x
        lda  #$01                            ; 9660 A9 01                8040 LDA #$01
        ldy  #90                             ; 9662 A0 5A                8042 STA <<$0A,X
        sta  (rRX),y                         ; 9664 91 01
floor_up_move:
        lda  #$01                            ; 9666 A9 01                8044 LDA #$01
        ldy  #83                             ; 9668 A0 53                8046 STA <<3,X
        sta  (rRX),y                         ; 966A 91 01
        ldy  #71                             ; 966C A0 47                8048 LDD <<-$0A,X
        lda  (rRX),y                         ; 966E B1 01
        sta  rB                              ; 9670 85 00
        dey                                  ; 9672 88
        lda  (rRX),y                         ; 9673 B1 01
        ldy  #95                             ; 9675 A0 5F                804A ADDD <<$0E,X
        tax                                  ; 9677 AA
        clc                                  ; 9678 18
        lda  rB                              ; 9679 A5 00
        adc  (rRX),y                         ; 967B 71 01
        sta  rB                              ; 967D 85 00
        txa                                  ; 967F 8A
        dey                                  ; 9680 88
        adc  (rRX),y                         ; 9681 71 01
        cmp  #$F0                            ; 9683 C9 F0                804C CMPA #$F0
        beq  loc_9689                        ; 9685 F0 02                804E BHI loc_805A
        bcs  loc_96A7                        ; 9687 B0 1E
loc_9689:
        ldy  #70                             ; 9689 A0 46                8050 STD <<-$0A,X
        sta  (rRX),y                         ; 968B 91 01
        iny                                  ; 968D C8
        tax                                  ; 968E AA
        lda  rB                              ; 968F A5 00
        sta  (rRX),y                         ; 9691 91 01
        sax                                  ; 9693 22
        sta  pl_limb_y                       ; 9694 8D 46 31             8052 STD pl_limb_y
        ldx  rB                              ; 9697 A6 00
        stx  pl_limb_y+1                     ; 9699 8E 47 31
        clc                                  ; 969C 18                   8055 ADDA #$10
        adc  #$10                            ; 969D 69 10
        sta  pl_upper_y                      ; 969F 8D 26 31             8057 STD pl_upper_y
        ldx  rB                              ; 96A2 A6 00
        stx  pl_upper_y+1                    ; 96A4 8E 27 31
loc_96A7:
        ldy  #95                             ; 96A7 A0 5F                805A LDD <<$0E,X
        lda  (rRX),y                         ; 96A9 B1 01
        sta  rB                              ; 96AB 85 00
        dey                                  ; 96AD 88
        lda  (rRX),y                         ; 96AE B1 01
        tax                                  ; 96B0 AA                   805C SUBD #$0038
        sec                                  ; 96B1 38
        lda  rB                              ; 96B2 A5 00
        sbc  #<($0038)                       ; 96B4 E9 38
        sta  rB                              ; 96B6 85 00
        txa                                  ; 96B8 8A
        sbc  #>($0038)                       ; 96B9 E9 00
        ldy  #94                             ; 96BB A0 5E                805F STD <<$0E,X
        sta  (rRX),y                         ; 96BD 91 01
        iny                                  ; 96BF C8
        lda  rB                              ; 96C0 A5 00
        sta  (rRX),y                         ; 96C2 91 01
        ldy  #68                             ; 96C4 A0 44                8061 LDA <<-$0C,X
        lda  (rRX),y                         ; 96C6 B1 01
        ldy  #77                             ; 96C8 A0 4D                8063 LDB <<-3,X
        tax                                  ; 96CA AA
        lda  (rRX),y                         ; 96CB B1 01
        sta  rB                              ; 96CD 85 00
        sax                                  ; 96CF 22
        bne  loc_96E6                        ; 96D0 D0 14                8065 BNE loc_8078
        clc                                  ; 96D2 18                   8067 ADDA #$10
        adc  #$10                            ; 96D3 69 10
        sta  pl_limb_x                       ; 96D5 8D 44 31             8069 STA pl_limb_x
        lda  #$80                            ; 96D8 A9 80                806C LDA #$80
        ldy  #73                             ; 96DA A0 49                806E STA <<-7,X
        sta  (rRX),y                         ; 96DC 91 01
        sta  pl_upper_attr                   ; 96DE 8D 29 31             8070 STA pl_upper_attr
        sta  pl_limb_attr                    ; 96E1 8D 49 31             8073 STA pl_limb_attr
        bra  loc_96F8                        ; 96E4 80 12                8076 BRA loc_8087
loc_96E6:
        sec                                  ; 96E6 38                   8078 SUBA #$10
        sbc  #$10                            ; 96E7 E9 10
        sta  pl_limb_x                       ; 96E9 8D 44 31             807A STA pl_limb_x
        lda  #$00                            ; 96EC A9 00                807D LDA #$00
        ldy  #73                             ; 96EE A0 49                807F STA <<-7,X
        sta  (rRX),y                         ; 96F0 91 01
        sta  pl_upper_attr                   ; 96F2 8D 29 31             8081 STA pl_upper_attr
        sta  pl_limb_attr                    ; 96F5 8D 49 31             8084 STA pl_limb_attr
loc_96F8:
        ldy  #94                             ; 96F8 A0 5E                8087 LDA <<$0E,X
        lda  (rRX),y                         ; 96FA B1 01
        bpl  loc_9774                        ; 96FC 10 76                8089 LBPL loc_80C7
        jsr  find_floor_for_object           ; 96FE 20 7A BF             808D JSR find_floor_for_object   ; look for a floor under the player while descending
        bcc  loc_9774                        ; 9701 90 71                8090 LBCC loc_80C7
        stz  rB                              ; 9703 64 00                8094 CLRB
        ldy  #84                             ; 9705 A0 54                8095 STB <<4,X
        tax                                  ; 9707 AA
        lda  rB                              ; 9708 A5 00
        sta  (rRX),y                         ; 970A 91 01
        sax                                  ; 970C 22
        ldy  #83                             ; 970D A0 53                8097 STB <<3,X
        tax                                  ; 970F AA
        lda  rB                              ; 9710 A5 00
        sta  (rRX),y                         ; 9712 91 01
        sax                                  ; 9714 22
        ldy  #82                             ; 9715 A0 52                8099 LDB <<2,X   ; kick pressed and not yet used: continue it on the ground
        tax                                  ; 9717 AA
        lda  (rRX),y                         ; 9718 B1 01
        sta  rB                              ; 971A 85 00
        sax                                  ; 971C 22
        bne  loc_9737                        ; 971D D0 18                809B BNE loc_80A7
        ldy  #85                             ; 971F A0 55                809D LDB <<5,X
        tax                                  ; 9721 AA
        lda  (rRX),y                         ; 9722 B1 01
        sta  rB                              ; 9724 85 00
        sax                                  ; 9726 22
        beq  loc_9737                        ; 9727 F0 0E                809F BEQ loc_80A7
        ldx  #$02                            ; 9729 A2 02                80A1 LDB #$02
        stx  rB                              ; 972B 86 00
        ldy  #85                             ; 972D A0 55                80A3 STB <<5,X
        tax                                  ; 972F AA
        lda  rB                              ; 9730 A5 00
        sta  (rRX),y                         ; 9732 91 01
        sax                                  ; 9734 22
        bra  loc_9751                        ; 9735 80 1A                80A5 BRA loc_80AE
loc_9737:
        stz  rB                              ; 9737 64 00                80A7 CLRB
        ldy  #90                             ; 9739 A0 5A                80A8 STB <<$0A,X
        tax                                  ; 973B AA
        lda  rB                              ; 973C A5 00
        sta  (rRX),y                         ; 973E 91 01
        sax                                  ; 9740 22
        ldy  #82                             ; 9741 A0 52                80AA STB <<2,X
        tax                                  ; 9743 AA
        lda  rB                              ; 9744 A5 00
        sta  (rRX),y                         ; 9746 91 01
        sax                                  ; 9748 22
        ldy  #85                             ; 9749 A0 55                80AC STB <<5,X
        tax                                  ; 974B AA
        lda  rB                              ; 974C A5 00
        sta  (rRX),y                         ; 974E 91 01
        sax                                  ; 9750 22
loc_9751:
        ldy  #70                             ; 9751 A0 46                80AE STA <<-$0A,X
        sta  (rRX),y                         ; 9753 91 01
        clc                                  ; 9755 18                   80B0 ADDA #$10
        adc  #$10                            ; 9756 69 10
        sta  pl_upper_y                      ; 9758 8D 26 31             80B2 STA pl_upper_y
        ldx  #<($0F07)                       ; 975B A2 07                80B5 LDD #$0F07
        stx  rB                              ; 975D 86 00
        lda  #>($0F07)                       ; 975F A9 0F
        ldy  #72                             ; 9761 A0 48                80B8 STA <<-8,X
        sta  (rRX),y                         ; 9763 91 01
        ldx  rB                              ; 9765 A6 00                80BA STB pl_upper_code
        stx  pl_upper_code                   ; 9767 8E 28 31
        cla                                  ; 976A 62                   80BD CLRA
        sta  pl_limb_on                      ; 976B 8D 40 31             80BE STA pl_limb_on
        sta  pl_limb_x                       ; 976E 8D 44 31             80C1 STA pl_limb_x
        sta  pl_limb_y                       ; 9771 8D 46 31             80C4 STA pl_limb_y
loc_9774:
        ldy  #85                             ; 9774 A0 55                80C7 LDA <<5,X
        lda  (rRX),y                         ; 9776 B1 01
        beq  loc_977D                        ; 9778 F0 03                80C9 LBNE jump_kick
        jmp  jump_kick                       ; 977A 4C F5 9B
loc_977D:
        rts                                  ; 977D 60                   80CD RTS

; ---- action 2: hop and drop to the floor below (velocity 1.0, gravity $30).
act_floor_down:
        ldy  #83                             ; 977E A0 53                80CE LDA <<3,X
        lda  (rRX),y                         ; 9780 B1 01
        bne  floor_down_move                 ; 9782 D0 31                80D0 BNE floor_down_move
        lda  #$02                            ; 9784 A9 02                80D2 LDA #$02
        ldy  #90                             ; 9786 A0 5A                80D4 STA <<$0A,X
        sta  (rRX),y                         ; 9788 91 01
        stz  rB                              ; 978A 64 00                80D6 LDD #$0100
        lda  #>($0100)                       ; 978C A9 01
        ldy  #92                             ; 978E A0 5C                80D9 STD <<$0C,X
        sta  (rRX),y                         ; 9790 91 01
        iny                                  ; 9792 C8
        lda  rB                              ; 9793 A5 00
        sta  (rRX),y                         ; 9795 91 01
        ldx  #<($0B03)                       ; 9797 A2 03                80DB LDD #$0B03
        stx  rB                              ; 9799 86 00
        lda  #>($0B03)                       ; 979B A9 0B
        ldy  #72                             ; 979D A0 48                80DE STA <<-8,X
        sta  (rRX),y                         ; 979F 91 01
        ldx  rB                              ; 97A1 A6 00                80E0 STB pl_upper_code
        stx  pl_upper_code                   ; 97A3 8E 28 31
        lda  #$0C                            ; 97A6 A9 0C                80E3 LDA #$0C
        sta  pl_limb_on                      ; 97A8 8D 40 31             80E5 STA pl_limb_on
        sta  pl_limb_code                    ; 97AB 8D 48 31             80E8 STA pl_limb_code
        ldy  #68                             ; 97AE A0 44                80EB LDA <<-$0C,X
        lda  (rRX),y                         ; 97B0 B1 01
        sta  pl_upper_x                      ; 97B2 8D 24 31             80ED STA pl_upper_x
floor_down_move:
        lda  #$01                            ; 97B5 A9 01                80F0 LDA #$01
        ldy  #83                             ; 97B7 A0 53                80F2 STA <<3,X
        sta  (rRX),y                         ; 97B9 91 01
        ldy  #71                             ; 97BB A0 47                80F4 LDD <<-$0A,X
        lda  (rRX),y                         ; 97BD B1 01
        sta  rB                              ; 97BF 85 00
        dey                                  ; 97C1 88
        lda  (rRX),y                         ; 97C2 B1 01
        ldy  #93                             ; 97C4 A0 5D                80F6 ADDD <<$0C,X
        tax                                  ; 97C6 AA
        clc                                  ; 97C7 18
        lda  rB                              ; 97C8 A5 00
        adc  (rRX),y                         ; 97CA 71 01
        sta  rB                              ; 97CC 85 00
        txa                                  ; 97CE 8A
        dey                                  ; 97CF 88
        adc  (rRX),y                         ; 97D0 71 01
        ldy  #70                             ; 97D2 A0 46                80F8 STD <<-$0A,X
        sta  (rRX),y                         ; 97D4 91 01
        iny                                  ; 97D6 C8
        tax                                  ; 97D7 AA
        lda  rB                              ; 97D8 A5 00
        sta  (rRX),y                         ; 97DA 91 01
        sax                                  ; 97DC 22
        sta  pl_limb_y                       ; 97DD 8D 46 31             80FA STD pl_limb_y
        ldx  rB                              ; 97E0 A6 00
        stx  pl_limb_y+1                     ; 97E2 8E 47 31
        clc                                  ; 97E5 18                   80FD ADDA #$10
        adc  #$10                            ; 97E6 69 10
        sta  pl_upper_y                      ; 97E8 8D 26 31             80FF STD pl_upper_y
        ldx  rB                              ; 97EB A6 00
        stx  pl_upper_y+1                    ; 97ED 8E 27 31
        sta  pl_upper_on                     ; 97F0 8D 20 31             8102 STA pl_upper_on
        ldy  #93                             ; 97F3 A0 5D                8105 LDD <<$0C,X
        lda  (rRX),y                         ; 97F5 B1 01
        sta  rB                              ; 97F7 85 00
        dey                                  ; 97F9 88
        lda  (rRX),y                         ; 97FA B1 01
        tax                                  ; 97FC AA                   8107 SUBD #$0030
        sec                                  ; 97FD 38
        lda  rB                              ; 97FE A5 00
        sbc  #<($0030)                       ; 9800 E9 30
        sta  rB                              ; 9802 85 00
        txa                                  ; 9804 8A
        sbc  #>($0030)                       ; 9805 E9 00
        ldy  #92                             ; 9807 A0 5C                810A STD <<$0C,X
        sta  (rRX),y                         ; 9809 91 01
        iny                                  ; 980B C8
        lda  rB                              ; 980C A5 00
        sta  (rRX),y                         ; 980E 91 01
        ldy  #68                             ; 9810 A0 44                810C LDA <<-$0C,X
        lda  (rRX),y                         ; 9812 B1 01
        ldy  #77                             ; 9814 A0 4D                810E LDB <<-3,X
        tax                                  ; 9816 AA
        lda  (rRX),y                         ; 9817 B1 01
        sta  rB                              ; 9819 85 00
        sax                                  ; 981B 22
        bne  loc_9832                        ; 981C D0 14                8110 BNE loc_8124
        clc                                  ; 981E 18                   8112 ADDA #$10
        adc  #$10                            ; 981F 69 10
        sta  pl_limb_x                       ; 9821 8D 44 31             8114 STA pl_limb_x
        lda  #$80                            ; 9824 A9 80                8117 LDA #$80
        ldy  #73                             ; 9826 A0 49                8119 STA <<-7,X
        sta  (rRX),y                         ; 9828 91 01
        sta  pl_upper_attr                   ; 982A 8D 29 31             811B STA pl_upper_attr
        sta  pl_limb_attr                    ; 982D 8D 49 31             811E STA pl_limb_attr
        bra  loc_9844                        ; 9830 80 12                8121 LBRA loc_8133
loc_9832:
        sec                                  ; 9832 38                   8124 SUBA #$10
        sbc  #$10                            ; 9833 E9 10
        sta  pl_limb_x                       ; 9835 8D 44 31             8126 STA pl_limb_x
        lda  #$00                            ; 9838 A9 00                8129 LDA #$00
        ldy  #73                             ; 983A A0 49                812B STA <<-7,X
        sta  (rRX),y                         ; 983C 91 01
        sta  pl_upper_attr                   ; 983E 8D 29 31             812D STA pl_upper_attr
        sta  pl_limb_attr                    ; 9841 8D 49 31             8130 STA pl_limb_attr
loc_9844:
        ldy  #92                             ; 9844 A0 5C                8133 LDA <<$0C,X
        lda  (rRX),y                         ; 9846 B1 01
        bmi  loc_98AD                        ; 9848 30 63                8135 BMI loc_8171
        ldy  #91                             ; 984A A0 5B                8137 LDA <<$0B,X   ; still near the starting floor
        lda  (rRX),y                         ; 984C B1 01
        sec                                  ; 984E 38                   8139 SUBA #$08
        sbc  #$08                            ; 984F E9 08
        ldy  #70                             ; 9851 A0 46                813B CMPA <<-$0A,X
        cmp  (rRX),y                         ; 9853 D1 01
        beq  loc_9859                        ; 9855 F0 02                813D LBHI loc_8171
        bcs  loc_98AD                        ; 9857 B0 54
loc_9859:
        lda  ctrl_play                       ; 9859 AD 38 2A             8141 LDA <ctrl_play
        bit  #$08                            ; 985C 89 08                8143 BITA #$08   ; releasing down early cancels the drop
        beq  loc_9863                        ; 985E F0 03                8145 LBNE loc_81C3
        jmp  loc_9958                        ; 9860 4C 58 99
loc_9863:
        ldy  #91                             ; 9863 A0 5B                8149 LDA <<$0B,X
        lda  (rRX),y                         ; 9865 B1 01
        ldy  #70                             ; 9867 A0 46                814B STA <<-$0A,X
        sta  (rRX),y                         ; 9869 91 01
        clc                                  ; 986B 18                   814D ADDA #$10
        adc  #$10                            ; 986C 69 10
        sta  pl_upper_y                      ; 986E 8D 26 31             814F STA pl_upper_y
        ldx  #<($0F07)                       ; 9871 A2 07                8152 LDD #$0F07
        stx  rB                              ; 9873 86 00
        lda  #>($0F07)                       ; 9875 A9 0F
        ldy  #72                             ; 9877 A0 48                8155 STA <<-8,X
        sta  (rRX),y                         ; 9879 91 01
        ldx  rB                              ; 987B A6 00                8157 STB pl_upper_code
        stx  pl_upper_code                   ; 987D 8E 28 31
        cla                                  ; 9880 62                   815A CLRA
        sta  pl_limb_on                      ; 9881 8D 40 31             815B STA pl_limb_on
        sta  pl_limb_x                       ; 9884 8D 44 31             815E STA pl_limb_x
        sta  pl_limb_y                       ; 9887 8D 46 31             8161 STA pl_limb_y
        stz  rB                              ; 988A 64 00                8164 CLRB
        ldy  #84                             ; 988C A0 54                8165 STB <<4,X
        lda  rB                              ; 988E A5 00
        sta  (rRX),y                         ; 9890 91 01
        ldy  #83                             ; 9892 A0 53                8167 STB <<3,X
        lda  rB                              ; 9894 A5 00
        sta  (rRX),y                         ; 9896 91 01
        stz  rB                              ; 9898 64 00                8169 CLRB
        ldy  #90                             ; 989A A0 5A                816A STB <<$0A,X
        lda  rB                              ; 989C A5 00
        sta  (rRX),y                         ; 989E 91 01
        ldy  #82                             ; 98A0 A0 52                816C STB <<2,X
        lda  rB                              ; 98A2 A5 00
        sta  (rRX),y                         ; 98A4 91 01
        ldy  #85                             ; 98A6 A0 55                816E STB <<5,X
        lda  rB                              ; 98A8 A5 00
        sta  (rRX),y                         ; 98AA 91 01
        rts                                  ; 98AC 60                   8170 RTS
loc_98AD:
        ldy  #88                             ; 98AD A0 58                8171 LDA <<8,X
        lda  (rRX),y                         ; 98AF B1 01
        bne  loc_98B3                        ; 98B1 D0 00                8173 BNE loc_8175   ; branch to the next instruction (no effect)
loc_98B3:
        ldy  #91                             ; 98B3 A0 5B                8175 LDA <<$0B,X
        lda  (rRX),y                         ; 98B5 B1 01
        ldy  #88                             ; 98B7 A0 58                8177 STA <<8,X
        sta  (rRX),y                         ; 98B9 91 01
        sec                                  ; 98BB 38                   8179 SUBA #$0D
        sbc  #$0D                            ; 98BC E9 0D
        ldy  #70                             ; 98BE A0 46                817B CMPA <<-$0A,X
        cmp  (rRX),y                         ; 98C0 D1 01
        bcs  loc_98C7                        ; 98C2 B0 03                817D LBCS loc_81BD
        jmp  loc_994F                        ; 98C4 4C 4F 99
loc_98C7:
        jsr  find_floor_for_object           ; 98C7 20 7A BF             8181 JSR find_floor_for_object
        bcs  loc_98CF                        ; 98CA B0 03                8184 LBCC loc_81BD
        jmp  loc_994F                        ; 98CC 4C 4F 99
loc_98CF:
        stz  rB                              ; 98CF 64 00                8188 CLRB
        ldy  #84                             ; 98D1 A0 54                8189 STB <<4,X
        tax                                  ; 98D3 AA
        lda  rB                              ; 98D4 A5 00
        sta  (rRX),y                         ; 98D6 91 01
        sax                                  ; 98D8 22
        ldy  #83                             ; 98D9 A0 53                818B STB <<3,X
        tax                                  ; 98DB AA
        lda  rB                              ; 98DC A5 00
        sta  (rRX),y                         ; 98DE 91 01
        sax                                  ; 98E0 22
        ldy  #82                             ; 98E1 A0 52                818D LDB <<2,X
        tax                                  ; 98E3 AA
        lda  (rRX),y                         ; 98E4 B1 01
        sta  rB                              ; 98E6 85 00
        sax                                  ; 98E8 22
        bne  loc_9903                        ; 98E9 D0 18                818F BNE loc_819B
        ldy  #85                             ; 98EB A0 55                8191 LDB <<5,X
        tax                                  ; 98ED AA
        lda  (rRX),y                         ; 98EE B1 01
        sta  rB                              ; 98F0 85 00
        sax                                  ; 98F2 22
        beq  loc_9903                        ; 98F3 F0 0E                8193 BEQ loc_819B
        ldx  #$02                            ; 98F5 A2 02                8195 LDB #$02
        stx  rB                              ; 98F7 86 00
        ldy  #85                             ; 98F9 A0 55                8197 STB <<5,X
        tax                                  ; 98FB AA
        lda  rB                              ; 98FC A5 00
        sta  (rRX),y                         ; 98FE 91 01
        sax                                  ; 9900 22
        bra  loc_9925                        ; 9901 80 22                8199 BRA loc_81A4
loc_9903:
        stz  rB                              ; 9903 64 00                819B CLRB
        ldy  #90                             ; 9905 A0 5A                819C STB <<$0A,X
        tax                                  ; 9907 AA
        lda  rB                              ; 9908 A5 00
        sta  (rRX),y                         ; 990A 91 01
        sax                                  ; 990C 22
        ldy  #82                             ; 990D A0 52                819E STB <<2,X
        tax                                  ; 990F AA
        lda  rB                              ; 9910 A5 00
        sta  (rRX),y                         ; 9912 91 01
        sax                                  ; 9914 22
        ldy  #85                             ; 9915 A0 55                81A0 STB <<5,X
        tax                                  ; 9917 AA
        lda  rB                              ; 9918 A5 00
        sta  (rRX),y                         ; 991A 91 01
        sax                                  ; 991C 22
        ldy  #88                             ; 991D A0 58                81A2 STB <<8,X
        tax                                  ; 991F AA
        lda  rB                              ; 9920 A5 00
        sta  (rRX),y                         ; 9922 91 01
        sax                                  ; 9924 22
loc_9925:
        ldy  #70                             ; 9925 A0 46                81A4 STA <<-$0A,X
        sta  (rRX),y                         ; 9927 91 01
        clc                                  ; 9929 18                   81A6 ADDA #$10
        adc  #$10                            ; 992A 69 10
        sta  pl_upper_y                      ; 992C 8D 26 31             81A8 STA pl_upper_y
        ldx  #<($0F07)                       ; 992F A2 07                81AB LDD #$0F07
        stx  rB                              ; 9931 86 00
        lda  #>($0F07)                       ; 9933 A9 0F
        ldy  #72                             ; 9935 A0 48                81AE STA <<-8,X
        sta  (rRX),y                         ; 9937 91 01
        ldx  rB                              ; 9939 A6 00                81B0 STB pl_upper_code
        stx  pl_upper_code                   ; 993B 8E 28 31
        stz  rB                              ; 993E 64 00                81B3 CLRB
        ldx  rB                              ; 9940 A6 00                81B4 STB pl_limb_on
        stx  pl_limb_on                      ; 9942 8E 40 31
        ldx  rB                              ; 9945 A6 00                81B7 STB pl_limb_x
        stx  pl_limb_x                       ; 9947 8E 44 31
        ldx  rB                              ; 994A A6 00                81BA STB pl_limb_y
        stx  pl_limb_y                       ; 994C 8E 46 31
loc_994F:
        ldy  #85                             ; 994F A0 55                81BD LDA <<5,X
        lda  (rRX),y                         ; 9951 B1 01
        beq  loc_9958                        ; 9953 F0 03                81BF LBNE jump_kick
        jmp  jump_kick                       ; 9955 4C F5 9B
loc_9958:
        rts                                  ; 9958 60                   81C3 RTS

; ---- action 4: move right 1.5 pixels per frame (also steers a jump).
act_walk_right:
        ldy  #90                             ; 9959 A0 5A                81C4 LDA <<$0A,X
        lda  (rRX),y                         ; 995B B1 01
        bne  walk_right_move                 ; 995D D0 09                81C6 BNE walk_right_move
        lda  #$04                            ; 995F A9 04                81C8 LDA #$04
        ldy  #90                             ; 9961 A0 5A                81CA STA <<$0A,X
        sta  (rRX),y                         ; 9963 91 01
        sta  pl_upper_on                     ; 9965 8D 20 31             81CC STA pl_upper_on
walk_right_move:
        ldy  #77                             ; 9968 A0 4D                81CF CLR <<-3,X
        cla                                  ; 996A 62
        sta  (rRX),y                         ; 996B 91 01
        ldy  #69                             ; 996D A0 45                81D1 LDD <<-$0C,X
        lda  (rRX),y                         ; 996F B1 01
        sta  rB                              ; 9971 85 00
        dey                                  ; 9973 88
        lda  (rRX),y                         ; 9974 B1 01
        sta  camera_target_x                 ; 9976 8D D2 2A             81D3 STA <camera_target_x
        cmp  #$E7                            ; 9979 C9 E7                81D5 CMPA #$E7   ; right limit
        beq  loc_9982                        ; 997B F0 05                81D7 BHI walk_floor_check
        bcc  loc_9982                        ; 997D 90 03
        jmp  walk_floor_check                ; 997F 4C 24 9A
loc_9982:
        tax                                  ; 9982 AA                   81D9 ADDD #$0180
        clc                                  ; 9983 18
        lda  rB                              ; 9984 A5 00
        adc  #<($0180)                       ; 9986 69 80
        sta  rB                              ; 9988 85 00
        txa                                  ; 998A 8A
        adc  #>($0180)                       ; 998B 69 01
        ldy  #68                             ; 998D A0 44                81DC STD <<-$0C,X
        sta  (rRX),y                         ; 998F 91 01
        iny                                  ; 9991 C8
        tax                                  ; 9992 AA
        lda  rB                              ; 9993 A5 00
        sta  (rRX),y                         ; 9995 91 01
        sax                                  ; 9997 22
        sta  pl_upper_x                      ; 9998 8D 24 31             81DE STD pl_upper_x
        ldx  rB                              ; 999B A6 00
        stx  pl_upper_x+1                    ; 999D 8E 25 31
        clc                                  ; 99A0 18                   81E1 ADDA #$10
        adc  #$10                            ; 99A1 69 10
        sta  pl_limb_x                       ; 99A3 8D 44 31             81E3 STD pl_limb_x
        ldx  rB                              ; 99A6 A6 00
        stx  pl_limb_x+1                     ; 99A8 8E 45 31
        bra  walk_anim                       ; 99AB 80 4E                81E6 BRA walk_anim

; ---- action 5: move left 1.5 pixels per frame (also steers a jump).
act_walk_left:
        ldy  #90                             ; 99AD A0 5A                81E8 LDA <<$0A,X
        lda  (rRX),y                         ; 99AF B1 01
        bne  walk_left_move                  ; 99B1 D0 09                81EA BNE walk_left_move
        lda  #$05                            ; 99B3 A9 05                81EC LDA #$05
        ldy  #90                             ; 99B5 A0 5A                81EE STA <<$0A,X
        sta  (rRX),y                         ; 99B7 91 01
        sta  pl_upper_on                     ; 99B9 8D 20 31             81F0 STA pl_upper_on
walk_left_move:
        lda  #$02                            ; 99BC A9 02                81F3 LDA #$02
        ldy  #77                             ; 99BE A0 4D                81F5 STA <<-3,X
        sta  (rRX),y                         ; 99C0 91 01
        ldy  #69                             ; 99C2 A0 45                81F7 LDD <<-$0C,X
        lda  (rRX),y                         ; 99C4 B1 01
        sta  rB                              ; 99C6 85 00
        dey                                  ; 99C8 88
        lda  (rRX),y                         ; 99C9 B1 01
        sta  camera_target_x                 ; 99CB 8D D2 2A             81F9 STA <camera_target_x
        cmp  #$18                            ; 99CE C9 18                81FB CMPA #$18   ; left limit
        bcc  walk_floor_check                ; 99D0 90 52                81FD BCS walk_floor_check
        tax                                  ; 99D2 AA                   81FF SUBD #$0180
        sec                                  ; 99D3 38
        lda  rB                              ; 99D4 A5 00
        sbc  #<($0180)                       ; 99D6 E9 80
        sta  rB                              ; 99D8 85 00
        txa                                  ; 99DA 8A
        sbc  #>($0180)                       ; 99DB E9 01
        ldy  #68                             ; 99DD A0 44                8202 STD <<-$0C,X
        sta  (rRX),y                         ; 99DF 91 01
        iny                                  ; 99E1 C8
        tax                                  ; 99E2 AA
        lda  rB                              ; 99E3 A5 00
        sta  (rRX),y                         ; 99E5 91 01
        sax                                  ; 99E7 22
        sta  pl_upper_x                      ; 99E8 8D 24 31             8204 STD pl_upper_x
        ldx  rB                              ; 99EB A6 00
        stx  pl_upper_x+1                    ; 99ED 8E 25 31
        sec                                  ; 99F0 38                   8207 SUBA #$10
        sbc  #$10                            ; 99F1 E9 10
        sta  pl_limb_x                       ; 99F3 8D 44 31             8209 STD pl_limb_x
        ldx  rB                              ; 99F6 A6 00
        stx  pl_limb_x+1                     ; 99F8 8E 45 31
walk_anim:
        ldy  #83                             ; 99FB A0 53                820C LDA <<3,X
        lda  (rRX),y                         ; 99FD B1 01
        bne  walk_floor_check                ; 99FF D0 23                820E BNE walk_floor_check
        ldy  #86                             ; 9A01 A0 56                8210 LDA <<6,X
        lda  (rRX),y                         ; 9A03 B1 01
        beq  walk_floor_check                ; 9A05 F0 1D                8212 BEQ walk_floor_check
        ldx  #<(player_anim_tbl-80)          ; 9A07 A2 79                8214 LDU #player_anim_tbl
        stx  rRU                             ; 9A09 86 05
        ldx  #>(player_anim_tbl-80)          ; 9A0B A2 CF
        stx  rRU+1                           ; 9A0D 86 06
        ldy  #77                             ; 9A0F A0 4D                8217 LDB <<-3,X
        lda  (rRX),y                         ; 9A11 B1 01
        sta  rB                              ; 9A13 85 00
        bne  loc_9A1D                        ; 9A15 D0 06                8219 BNE loc_821F
        ldx  #$0B                            ; 9A17 A2 0B                821B LDB #$0B
        stx  rB                              ; 9A19 86 00
        bra  loc_9A21                        ; 9A1B 80 04                821D BRA loc_8221
loc_9A1D:
        ldx  #$0C                            ; 9A1D A2 0C                821F LDB #$0C
        stx  rB                              ; 9A1F 86 00
loc_9A21:
        jsr  start_anim_2sprite              ; 9A21 20 E9 FA             8221 JSR start_anim_2sprite
walk_floor_check:
        ldy  #83                             ; 9A24 A0 53                8224 LDA <<3,X
        lda  (rRX),y                         ; 9A26 B1 01
        bne  loc_9A40                        ; 9A28 D0 16                8226 BNE loc_8235
        jsr  find_floor_for_object           ; 9A2A 20 7A BF             8228 JSR find_floor_for_object   ; walked off a floor edge: tumble
        bcs  loc_9A40                        ; 9A2D B0 11                822B BCS loc_8235
        stz  rB                              ; 9A2F 64 00                822D CLRB
        ldy  #90                             ; 9A31 A0 5A                822E STB <<$0A,X
        lda  rB                              ; 9A33 A5 00
        sta  (rRX),y                         ; 9A35 91 01
        ldy  #86                             ; 9A37 A0 56                8230 STB <<6,X
        lda  rB                              ; 9A39 A5 00
        sta  (rRX),y                         ; 9A3B 91 01
        jmp  act_tumble                      ; 9A3D 4C 7D 9E             8232 JMP act_tumble
loc_9A40:
        ldy  #84                             ; 9A40 A0 54                8235 LDA <<4,X
        lda  (rRX),y                         ; 9A42 B1 01
        bne  walk_end                        ; 9A44 D0 0C                8237 BNE walk_end
        ldy  #85                             ; 9A46 A0 55                8239 LDA <<5,X
        lda  (rRX),y                         ; 9A48 B1 01
        bne  walk_end                        ; 9A4A D0 06                823B BNE walk_end
        jsr  step_anim_2sprite               ; 9A4C 20 0C FB             823D JSR step_anim_2sprite
        stz  pl_limb_on                      ; 9A4F 9C 40 31             8240 CLR pl_limb_on
walk_end:
        ldy  #84                             ; 9A52 A0 54                8243 LDA <<4,X
        lda  (rRX),y                         ; 9A54 B1 01
        bne  jump_move                       ; 9A56 D0 57                8245 BNE jump_move
        ldy  #85                             ; 9A58 A0 55                8247 LDA <<5,X
        lda  (rRX),y                         ; 9A5A B1 01
        cmp  #$02                            ; 9A5C C9 02                8249 CMPA #$02
        beq  jump_move                       ; 9A5E F0 4F                824B BEQ jump_move
        stz  rB                              ; 9A60 64 00                824D CLRB
        ldy  #90                             ; 9A62 A0 5A                824E STB <<$0A,X
        lda  rB                              ; 9A64 A5 00
        sta  (rRX),y                         ; 9A66 91 01
        ldy  #83                             ; 9A68 A0 53                8250 STB <<3,X
        lda  rB                              ; 9A6A A5 00
        sta  (rRX),y                         ; 9A6C 91 01
        ldy  #86                             ; 9A6E A0 56                8252 STB <<6,X
        lda  rB                              ; 9A70 A5 00
        sta  (rRX),y                         ; 9A72 91 01
        ldy  #85                             ; 9A74 A0 55                8254 LDA <<5,X
        lda  (rRX),y                         ; 9A76 B1 01
        beq  loc_9A7D                        ; 9A78 F0 03                8256 LBNE act_kick
        jmp  act_kick                        ; 9A7A 4C 21 9D
loc_9A7D:
        rts                                  ; 9A7D 60                   825A RTS

; ---- action 3/7: jump (velocity 3.0, gravity $28), steerable with left/right.
act_jump:
        ldy  #90                             ; 9A7E A0 5A                825B LDA <<$0A,X
        lda  (rRX),y                         ; 9A80 B1 01
        bne  loc_9A8B                        ; 9A82 D0 07                825D BNE loc_8264
        ldy  #68                             ; 9A84 A0 44                825F LDA <<-$0C,X
        lda  (rRX),y                         ; 9A86 B1 01
        sta  pl_upper_x                      ; 9A88 8D 24 31             8261 STA pl_upper_x
loc_9A8B:
        ldy  #90                             ; 9A8B A0 5A                8264 LDA <<$0A,X
        lda  (rRX),y                         ; 9A8D B1 01
        cmp  #$03                            ; 9A8F C9 03                8266 CMPA #$03
        beq  jump_move                       ; 9A91 F0 1C                8268 BEQ jump_move
        ldy  #90                             ; 9A93 A0 5A                826A LDA <<$0A,X
        lda  (rRX),y                         ; 9A95 B1 01
        cmp  #$04                            ; 9A97 C9 04                826C CMPA #$04
        bne  loc_9A9E                        ; 9A99 D0 03                826E LBEQ walk_right_move
        jmp  walk_right_move                 ; 9A9B 4C 68 99
loc_9A9E:
        cmp  #$05                            ; 9A9E C9 05                8272 CMPA #$05
        bne  loc_9AA5                        ; 9AA0 D0 03                8274 LBEQ walk_left_move
        jmp  walk_left_move                  ; 9AA2 4C BC 99
loc_9AA5:
        cmp  #$07                            ; 9AA5 C9 07                8278 CMPA #$07
        beq  jump_move                       ; 9AA7 F0 06                827A BEQ jump_move
        lda  #$03                            ; 9AA9 A9 03                827C LDA #$03
        ldy  #90                             ; 9AAB A0 5A                827E STA <<$0A,X
        sta  (rRX),y                         ; 9AAD 91 01
jump_move:
        ldy  #83                             ; 9AAF A0 53                8280 LDA <<3,X
        lda  (rRX),y                         ; 9AB1 B1 01
        bne  jump_integrate                  ; 9AB3 D0 4E                8282 BNE jump_integrate
        ldx  #<($0B03)                       ; 9AB5 A2 03                8284 LDD #$0B03
        stx  rB                              ; 9AB7 86 00
        lda  #>($0B03)                       ; 9AB9 A9 0B
        ldy  #72                             ; 9ABB A0 48                8287 STA <<-8,X
        sta  (rRX),y                         ; 9ABD 91 01
        ldx  rB                              ; 9ABF A6 00                8289 STB pl_upper_code
        stx  pl_upper_code                   ; 9AC1 8E 28 31
        ldx  rB                              ; 9AC4 A6 00                828C STB pl_upper_on
        stx  pl_upper_on                     ; 9AC6 8E 20 31
        lda  #$0C                            ; 9AC9 A9 0C                828F LDA #$0C
        sta  pl_limb_code                    ; 9ACB 8D 48 31             8291 STA pl_limb_code
        sta  pl_limb_on                      ; 9ACE 8D 40 31             8294 STA pl_limb_on
        ldy  #77                             ; 9AD1 A0 4D                8297 LDA <<-3,X
        lda  (rRX),y                         ; 9AD3 B1 01
        bne  loc_9AEE                        ; 9AD5 D0 17                8299 BNE loc_82AF
        lda  #$80                            ; 9AD7 A9 80                829B LDA #$80
        sta  pl_limb_attr                    ; 9AD9 8D 49 31             829D STA pl_limb_attr
        sta  pl_body_attr                    ; 9ADC 8D 09 31             82A0 STA pl_body_attr
        sta  pl_upper_attr                   ; 9ADF 8D 29 31             82A3 STA pl_upper_attr
        ldy  #68                             ; 9AE2 A0 44                82A6 LDA <<-$0C,X
        lda  (rRX),y                         ; 9AE4 B1 01
        clc                                  ; 9AE6 18                   82A8 ADDA #$10
        adc  #$10                            ; 9AE7 69 10
        sta  pl_limb_x                       ; 9AE9 8D 44 31             82AA STA pl_limb_x
        bra  jump_integrate                  ; 9AEC 80 15                82AD BRA jump_integrate
loc_9AEE:
        lda  #$00                            ; 9AEE A9 00                82AF LDA #$00
        sta  pl_limb_attr                    ; 9AF0 8D 49 31             82B1 STA pl_limb_attr
        sta  pl_body_attr                    ; 9AF3 8D 09 31             82B4 STA pl_body_attr
        sta  pl_upper_attr                   ; 9AF6 8D 29 31             82B7 STA pl_upper_attr
        ldy  #68                             ; 9AF9 A0 44                82BA LDA <<-$0C,X
        lda  (rRX),y                         ; 9AFB B1 01
        sec                                  ; 9AFD 38                   82BC SUBA #$10
        sbc  #$10                            ; 9AFE E9 10
        sta  pl_limb_x                       ; 9B00 8D 44 31             82BE STA pl_limb_x
jump_integrate:
        lda  #$01                            ; 9B03 A9 01                82C1 LDA #$01
        ldy  #83                             ; 9B05 A0 53                82C3 STA <<3,X
        sta  (rRX),y                         ; 9B07 91 01
        ldy  #71                             ; 9B09 A0 47                82C5 LDD <<-$0A,X
        lda  (rRX),y                         ; 9B0B B1 01
        sta  rB                              ; 9B0D 85 00
        dey                                  ; 9B0F 88
        lda  (rRX),y                         ; 9B10 B1 01
        ldy  #93                             ; 9B12 A0 5D                82C7 ADDD <<$0C,X
        tax                                  ; 9B14 AA
        clc                                  ; 9B15 18
        lda  rB                              ; 9B16 A5 00
        adc  (rRX),y                         ; 9B18 71 01
        sta  rB                              ; 9B1A 85 00
        txa                                  ; 9B1C 8A
        dey                                  ; 9B1D 88
        adc  (rRX),y                         ; 9B1E 71 01
        cmp  #$F0                            ; 9B20 C9 F0                82C9 CMPA #$F0
        beq  loc_9B26                        ; 9B22 F0 02                82CB BHI loc_82D7
        bcs  loc_9B44                        ; 9B24 B0 1E
loc_9B26:
        ldy  #70                             ; 9B26 A0 46                82CD STD <<-$0A,X
        sta  (rRX),y                         ; 9B28 91 01
        iny                                  ; 9B2A C8
        tax                                  ; 9B2B AA
        lda  rB                              ; 9B2C A5 00
        sta  (rRX),y                         ; 9B2E 91 01
        sax                                  ; 9B30 22
        sta  pl_limb_y                       ; 9B31 8D 46 31             82CF STD pl_limb_y
        ldx  rB                              ; 9B34 A6 00
        stx  pl_limb_y+1                     ; 9B36 8E 47 31
        clc                                  ; 9B39 18                   82D2 ADDA #$10
        adc  #$10                            ; 9B3A 69 10
        sta  pl_upper_y                      ; 9B3C 8D 26 31             82D4 STD pl_upper_y
        ldx  rB                              ; 9B3F A6 00
        stx  pl_upper_y+1                    ; 9B41 8E 27 31
loc_9B44:
        ldy  #93                             ; 9B44 A0 5D                82D7 LDD <<$0C,X
        lda  (rRX),y                         ; 9B46 B1 01
        sta  rB                              ; 9B48 85 00
        dey                                  ; 9B4A 88
        lda  (rRX),y                         ; 9B4B B1 01
        tax                                  ; 9B4D AA                   82D9 SUBD #$0028
        sec                                  ; 9B4E 38
        lda  rB                              ; 9B4F A5 00
        sbc  #<($0028)                       ; 9B51 E9 28
        sta  rB                              ; 9B53 85 00
        txa                                  ; 9B55 8A
        sbc  #>($0028)                       ; 9B56 E9 00
        ldy  #92                             ; 9B58 A0 5C                82DC STD <<$0C,X
        sta  (rRX),y                         ; 9B5A 91 01
        iny                                  ; 9B5C C8
        lda  rB                              ; 9B5D A5 00
        sta  (rRX),y                         ; 9B5F 91 01
        ldy  #92                             ; 9B61 A0 5C                82DE LDA <<$0C,X
        lda  (rRX),y                         ; 9B63 B1 01
        bmi  loc_9B6A                        ; 9B65 30 03                82E0 BPL jump_kick_check
        jmp  jump_kick_check                 ; 9B67 4C EE 9B
loc_9B6A:
        jsr  find_floor_for_object           ; 9B6A 20 7A BF             82E2 JSR find_floor_for_object   ; landing test
        bcc  jump_kick_check                 ; 9B6D 90 7F                82E5 BCC jump_kick_check
        stz  rB                              ; 9B6F 64 00                82E7 CLRB
        ldy  #83                             ; 9B71 A0 53                82E8 STB <<3,X
        tax                                  ; 9B73 AA
        lda  rB                              ; 9B74 A5 00
        sta  (rRX),y                         ; 9B76 91 01
        sax                                  ; 9B78 22
        ldy  #84                             ; 9B79 A0 54                82EA STB <<4,X
        tax                                  ; 9B7B AA
        lda  rB                              ; 9B7C A5 00
        sta  (rRX),y                         ; 9B7E 91 01
        sax                                  ; 9B80 22
        ldy  #82                             ; 9B81 A0 52                82EC LDB <<2,X
        tax                                  ; 9B83 AA
        lda  (rRX),y                         ; 9B84 B1 01
        sta  rB                              ; 9B86 85 00
        sax                                  ; 9B88 22
        bne  loc_9BA3                        ; 9B89 D0 18                82EE BNE loc_82FA
        ldy  #85                             ; 9B8B A0 55                82F0 LDB <<5,X
        tax                                  ; 9B8D AA
        lda  (rRX),y                         ; 9B8E B1 01
        sta  rB                              ; 9B90 85 00
        sax                                  ; 9B92 22
        beq  loc_9BA3                        ; 9B93 F0 0E                82F2 BEQ loc_82FA
        ldx  #$02                            ; 9B95 A2 02                82F4 LDB #$02
        stx  rB                              ; 9B97 86 00
        ldy  #85                             ; 9B99 A0 55                82F6 STB <<5,X
        tax                                  ; 9B9B AA
        lda  rB                              ; 9B9C A5 00
        sta  (rRX),y                         ; 9B9E 91 01
        sax                                  ; 9BA0 22
        bra  loc_9BCF                        ; 9BA1 80 2C                82F8 BRA loc_8309
loc_9BA3:
        stz  rB                              ; 9BA3 64 00                82FA CLRB
        ldy  #90                             ; 9BA5 A0 5A                82FB STB <<$0A,X
        tax                                  ; 9BA7 AA
        lda  rB                              ; 9BA8 A5 00
        sta  (rRX),y                         ; 9BAA 91 01
        sax                                  ; 9BAC 22
        ldy  #82                             ; 9BAD A0 52                82FD STB <<2,X
        tax                                  ; 9BAF AA
        lda  rB                              ; 9BB0 A5 00
        sta  (rRX),y                         ; 9BB2 91 01
        sax                                  ; 9BB4 22
        ldy  #85                             ; 9BB5 A0 55                82FF STB <<5,X
        tax                                  ; 9BB7 AA
        lda  rB                              ; 9BB8 A5 00
        sta  (rRX),y                         ; 9BBA 91 01
        sax                                  ; 9BBC 22
        ldy  #88                             ; 9BBD A0 58                8301 STB <<8,X
        tax                                  ; 9BBF AA
        lda  rB                              ; 9BC0 A5 00
        sta  (rRX),y                         ; 9BC2 91 01
        sax                                  ; 9BC4 22
        ldx  rB                              ; 9BC5 A6 00                8303 STB pl_limb_on
        stx  pl_limb_on                      ; 9BC7 8E 40 31
        ldx  rB                              ; 9BCA A6 00                8306 STB pl_limb_y
        stx  pl_limb_y                       ; 9BCC 8E 46 31
loc_9BCF:
        ldy  #70                             ; 9BCF A0 46                8309 STA <<-$0A,X
        sta  (rRX),y                         ; 9BD1 91 01
        clc                                  ; 9BD3 18                   830B ADDA #$08
        adc  #$08                            ; 9BD4 69 08
        sta  pl_limb_y                       ; 9BD6 8D 46 31             830D STA pl_limb_y
        clc                                  ; 9BD9 18                   8310 ADDA #$08
        adc  #$08                            ; 9BDA 69 08
        sta  pl_upper_y                      ; 9BDC 8D 26 31             8312 STA pl_upper_y
        ldx  #<($0F07)                       ; 9BDF A2 07                8315 LDD #$0F07
        stx  rB                              ; 9BE1 86 00
        lda  #>($0F07)                       ; 9BE3 A9 0F
        ldy  #72                             ; 9BE5 A0 48                8318 STA <<-8,X
        sta  (rRX),y                         ; 9BE7 91 01
        ldx  rB                              ; 9BE9 A6 00                831A STB pl_upper_code
        stx  pl_upper_code                   ; 9BEB 8E 28 31
jump_kick_check:
        ldy  #85                             ; 9BEE A0 55                831D LDA <<5,X
        lda  (rRX),y                         ; 9BF0 B1 01
        bne  jump_kick                       ; 9BF2 D0 01                831F BNE jump_kick
        rts                                  ; 9BF4 60                   8321 RTS

; ---- kick while airborne: timer $13; foot extends at $10..4 and is hit-tested; one per jump.
jump_kick:
        ldy  #89                             ; 9BF5 A0 59                8322 LDA <<9,X
        lda  (rRX),y                         ; 9BF7 B1 01
        bne  loc_9C05                        ; 9BF9 D0 0A                8324 BNE loc_832F
        lda  item_mode                       ; 9BFB AD 63 31             8326 LDA item_mode
        cmp  #$02                            ; 9BFE C9 02                8329 CMPA #$02
        bne  loc_9C05                        ; 9C00 D0 03                832B LBEQ act_kick   ; shooting item: use the normal kick (fires)
        jmp  act_kick                        ; 9C02 4C 21 9D
loc_9C05:
        ldy  #68                             ; 9C05 A0 44                832F LDA <<-$0C,X
        lda  (rRX),y                         ; 9C07 B1 01
        sta  pl_upper_x                      ; 9C09 8D 24 31             8331 STA pl_upper_x
        ldy  #82                             ; 9C0C A0 52                8334 LDA <<2,X
        lda  (rRX),y                         ; 9C0E B1 01
        beq  loc_9C15                        ; 9C10 F0 03                8336 LBNE loc_83E6
        jmp  loc_9D20                        ; 9C12 4C 20 9D
loc_9C15:
        ldy  #89                             ; 9C15 A0 59                833A LDA <<9,X
        lda  (rRX),y                         ; 9C17 B1 01
        bne  loc_9C38                        ; 9C19 D0 1D                833C BNE loc_8352
        lda  #$13                            ; 9C1B A9 13                833E LDA #$13
        ldy  #89                             ; 9C1D A0 59                8340 STA <<9,X
        sta  (rRX),y                         ; 9C1F 91 01
        ldx  #<($0B03)                       ; 9C21 A2 03                8342 LDD #$0B03
        stx  rB                              ; 9C23 86 00
        lda  #>($0B03)                       ; 9C25 A9 0B
        ldy  #72                             ; 9C27 A0 48                8345 STA <<-8,X
        sta  (rRX),y                         ; 9C29 91 01
        ldx  rB                              ; 9C2B A6 00                8347 STB pl_upper_code
        stx  pl_upper_code                   ; 9C2D 8E 28 31
        lda  #$0C                            ; 9C30 A9 0C                834A LDA #$0C
        sta  pl_limb_code                    ; 9C32 8D 48 31             834C STA pl_limb_code
        jsr  snd_sfx_08                      ; 9C35 20 50 F9             834F JSR snd_sfx_08
loc_9C38:
        ldy  #89                             ; 9C38 A0 59                8352 DEC <<9,X
        lda  (rRX),y                         ; 9C3A B1 01
        dec  a                               ; 9C3C 3A
        sta  (rRX),y                         ; 9C3D 91 01
        ldy  #89                             ; 9C3F A0 59                8354 LDA <<9,X
        lda  (rRX),y                         ; 9C41 B1 01
        cmp  #$10                            ; 9C43 C9 10                8356 CMPA #$10
        bcc  loc_9C4C                        ; 9C45 90 05                8358 BLS loc_835D
        beq  loc_9C4C                        ; 9C47 F0 03
        jmp  loc_9D20                        ; 9C49 4C 20 9D             835A JMP loc_83E6
loc_9C4C:
        ldy  #89                             ; 9C4C A0 59                835D LDA <<9,X
        lda  (rRX),y                         ; 9C4E B1 01
        cmp  #$03                            ; 9C50 C9 03                835F CMPA #$03
        bcc  jump_kick_retract               ; 9C52 90 53                8361 BLS jump_kick_retract
        beq  jump_kick_retract               ; 9C54 F0 51
        ldx  #<($1A11)                       ; 9C56 A2 11                8363 LDD #$1A11   ; extended pose
        stx  rB                              ; 9C58 86 00
        lda  #>($1A11)                       ; 9C5A A9 1A
        ldy  #72                             ; 9C5C A0 48                8366 STA <<-8,X
        sta  (rRX),y                         ; 9C5E 91 01
        ldx  rB                              ; 9C60 A6 00                8368 STB pl_upper_code
        stx  pl_upper_code                   ; 9C62 8E 28 31
        lda  #$12                            ; 9C65 A9 12                836B LDA #$12
        sta  pl_limb_on                      ; 9C67 8D 40 31             836D STA pl_limb_on
        sta  pl_limb_code                    ; 9C6A 8D 48 31             8370 STA pl_limb_code
        ldy  #70                             ; 9C6D A0 46                8373 LDA <<-$0A,X
        lda  (rRX),y                         ; 9C6F B1 01
        clc                                  ; 9C71 18                   8375 ADDA #$08
        adc  #$08                            ; 9C72 69 08
        sta  pl_limb_y                       ; 9C74 8D 46 31             8377 STA pl_limb_y
        ldy  #68                             ; 9C77 A0 44                837A LDA <<-$0C,X
        lda  (rRX),y                         ; 9C79 B1 01
        ldy  #77                             ; 9C7B A0 4D                837C LDB <<-3,X
        tax                                  ; 9C7D AA
        lda  (rRX),y                         ; 9C7E B1 01
        sta  rB                              ; 9C80 85 00
        sax                                  ; 9C82 22
        bne  loc_9C92                        ; 9C83 D0 0D                837E BNE loc_838C
        clc                                  ; 9C85 18                   8380 ADDA #$10
        adc  #$10                            ; 9C86 69 10
        sta  pl_limb_x                       ; 9C88 8D 44 31             8382 STA pl_limb_x
        lda  #$80                            ; 9C8B A9 80                8385 LDA #$80
        sta  pl_limb_attr                    ; 9C8D 8D 49 31             8387 STA pl_limb_attr
        bra  loc_9C9D                        ; 9C90 80 0B                838A BRA loc_8396
loc_9C92:
        sec                                  ; 9C92 38                   838C SUBA #$10
        sbc  #$10                            ; 9C93 E9 10
        sta  pl_limb_x                       ; 9C95 8D 44 31             838E STA pl_limb_x
        lda  #$00                            ; 9C98 A9 00                8391 LDA #$00
        sta  pl_limb_attr                    ; 9C9A 8D 49 31             8393 STA pl_limb_attr
loc_9C9D:
        lda  #$01                            ; 9C9D A9 01                8396 LDA #$01
        sta  attack_source                   ; 9C9F 8D 55 31             8398 STA attack_source
        jsr  attack_test_foot                ; 9CA2 20 8B 8A             839B JSR attack_test_foot
        bra  loc_9D20                        ; 9CA5 80 79                839E BRA loc_83E6
jump_kick_retract:
        ldy  #72                             ; 9CA7 A0 48                83A0 LDA <<-8,X
        lda  (rRX),y                         ; 9CA9 B1 01
        cmp  #$0B                            ; 9CAB C9 0B                83A2 CMPA #$0B
        beq  loc_9CC3                        ; 9CAD F0 14                83A4 BEQ loc_83B3
        ldx  #<($0B03)                       ; 9CAF A2 03                83A6 LDD #$0B03
        stx  rB                              ; 9CB1 86 00
        lda  #>($0B03)                       ; 9CB3 A9 0B
        ldy  #72                             ; 9CB5 A0 48                83A9 STA <<-8,X
        sta  (rRX),y                         ; 9CB7 91 01
        ldx  rB                              ; 9CB9 A6 00                83AB STB pl_upper_code
        stx  pl_upper_code                   ; 9CBB 8E 28 31
        lda  #$0C                            ; 9CBE A9 0C                83AE LDA #$0C
        sta  pl_limb_code                    ; 9CC0 8D 48 31             83B0 STA pl_limb_code
loc_9CC3:
        ldy  #89                             ; 9CC3 A0 59                83B3 LDA <<9,X
        lda  (rRX),y                         ; 9CC5 B1 01
        bne  loc_9D20                        ; 9CC7 D0 57                83B5 BNE loc_83E6
        ldy  #85                             ; 9CC9 A0 55                83B7 CLR <<5,X
        cla                                  ; 9CCB 62
        sta  (rRX),y                         ; 9CCC 91 01
        lda  #$01                            ; 9CCE A9 01                83B9 LDA #$01
        ldy  #82                             ; 9CD0 A0 52                83BB STA <<2,X
        sta  (rRX),y                         ; 9CD2 91 01
        ldy  #83                             ; 9CD4 A0 53                83BD LDA <<3,X
        lda  (rRX),y                         ; 9CD6 B1 01
        bne  loc_9D0C                        ; 9CD8 D0 32                83BF BNE loc_83D9
        ldx  #<($0F07)                       ; 9CDA A2 07                83C1 LDD #$0F07
        stx  rB                              ; 9CDC 86 00
        lda  #>($0F07)                       ; 9CDE A9 0F
        ldy  #72                             ; 9CE0 A0 48                83C4 STA <<-8,X
        sta  (rRX),y                         ; 9CE2 91 01
        ldx  rB                              ; 9CE4 A6 00                83C6 STB pl_upper_code
        stx  pl_upper_code                   ; 9CE6 8E 28 31
        cla                                  ; 9CE9 62                   83C9 CLRA
        stz  rB                              ; 9CEA 64 00                83CA CLRB
        sta  pl_limb_on                      ; 9CEC 8D 40 31             83CB STA pl_limb_on
        sta  pl_limb_x                       ; 9CEF 8D 44 31             83CE STD pl_limb_x
        ldx  rB                              ; 9CF2 A6 00
        stx  pl_limb_x+1                     ; 9CF4 8E 45 31
        sta  pl_limb_y                       ; 9CF7 8D 46 31             83D1 STD pl_limb_y
        ldx  rB                              ; 9CFA A6 00
        stx  pl_limb_y+1                     ; 9CFC 8E 47 31
        ldy  #90                             ; 9CFF A0 5A                83D4 STB <<$0A,X
        lda  rB                              ; 9D01 A5 00
        sta  (rRX),y                         ; 9D03 91 01
        ldy  #82                             ; 9D05 A0 52                83D6 STB <<2,X
        lda  rB                              ; 9D07 A5 00
        sta  (rRX),y                         ; 9D09 91 01
        rts                                  ; 9D0B 60                   83D8 RTS
loc_9D0C:
        ldx  #<($0B03)                       ; 9D0C A2 03                83D9 LDD #$0B03
        stx  rB                              ; 9D0E 86 00
        lda  #>($0B03)                       ; 9D10 A9 0B
        ldy  #72                             ; 9D12 A0 48                83DC STA <<-8,X
        sta  (rRX),y                         ; 9D14 91 01
        ldx  rB                              ; 9D16 A6 00                83DE STB pl_upper_code
        stx  pl_upper_code                   ; 9D18 8E 28 31
        lda  #$0C                            ; 9D1B A9 0C                83E1 LDA #$0C
        sta  pl_limb_code                    ; 9D1D 8D 48 31             83E3 STA pl_limb_code
loc_9D20:
        rts                                  ; 9D20 60                   83E6 RTS

; ---- action 6: kick: timer $0C; foot extends at $0A..4 and is hit-tested. In item_mode 2
; the kick button instead requests a pair of shots.
act_kick:
        ldy  #68                             ; 9D21 A0 44                83E7 LDA <<-$0C,X
        lda  (rRX),y                         ; 9D23 B1 01
        sta  pl_upper_x                      ; 9D25 8D 24 31             83E9 STA pl_upper_x
        lda  item_mode                       ; 9D28 AD 63 31             83EC LDA item_mode
        cmp  #$02                            ; 9D2B C9 02                83EF CMPA #$02
        bne  kick_ground                     ; 9D2D D0 31                83F1 LBNE kick_ground
        ldy  #89                             ; 9D2F A0 59                83F5 LDA <<9,X
        lda  (rRX),y                         ; 9D31 B1 01
        bne  kick_ground                     ; 9D33 D0 2B                83F7 LBNE kick_ground
        lda  #$01                            ; 9D35 A9 01                83FB LDA #$01   ; request shots
        sta  shot_fire_req                   ; 9D37 8D 54 31             83FD STA shot_fire_req
        ldy  #89                             ; 9D3A A0 59                8400 CLR <<9,X
        cla                                  ; 9D3C 62
        sta  (rRX),y                         ; 9D3D 91 01
        ldy  #77                             ; 9D3F A0 4D                8402 LDA <<-3,X
        lda  (rRX),y                         ; 9D41 B1 01
        ldx  item_on                         ; 9D43 AE 60 31             8404 LDB item_on
        stx  rB                              ; 9D46 86 00
        bne  loc_9D4F                        ; 9D48 D0 05                8407 BNE loc_840E
        sta  shot1_dir                       ; 9D4A 8D 7F 31             8409 STA shot1_dir   ; remember facing per shot
        bra  loc_9D59                        ; 9D4D 80 0A                840C BRA loc_8416
loc_9D4F:
        ldx  shot2_on                        ; 9D4F AE 80 31             840E LDB shot2_on
        stx  rB                              ; 9D52 86 00
        bne  loc_9D5A                        ; 9D54 D0 04                8411 BNE loc_8417
        sta  shot2_dir                       ; 9D56 8D 9F 31             8413 STA shot2_dir
loc_9D59:
        rts                                  ; 9D59 60                   8416 RTS
loc_9D5A:
        ldy  #85                             ; 9D5A A0 55                8417 CLR <<5,X
        cla                                  ; 9D5C 62
        sta  (rRX),y                         ; 9D5D 91 01
        rts                                  ; 9D5F 60                   8419 RTS
kick_ground:
        ldy  #90                             ; 9D60 A0 5A                841A LDA <<$0A,X
        lda  (rRX),y                         ; 9D62 B1 01
        bne  loc_9D84                        ; 9D64 D0 1E                841C BNE loc_8431
        ldx  #<($1810)                       ; 9D66 A2 10                841E LDD #$1810
        stx  rB                              ; 9D68 86 00
        lda  #>($1810)                       ; 9D6A A9 18
        ldy  #72                             ; 9D6C A0 48                8421 STA <<-8,X
        sta  (rRX),y                         ; 9D6E 91 01
        ldx  rB                              ; 9D70 A6 00                8423 STB pl_upper_code
        stx  pl_upper_code                   ; 9D72 8E 28 31
        lda  #$0C                            ; 9D75 A9 0C                8426 LDA #$0C
        ldy  #89                             ; 9D77 A0 59                8428 STA <<9,X
        sta  (rRX),y                         ; 9D79 91 01
        lda  #$06                            ; 9D7B A9 06                842A LDA #$06
        ldy  #90                             ; 9D7D A0 5A                842C STA <<$0A,X
        sta  (rRX),y                         ; 9D7F 91 01
        jsr  snd_sfx_08                      ; 9D81 20 50 F9             842E JSR snd_sfx_08   ; kick sound
loc_9D84:
        ldy  #89                             ; 9D84 A0 59                8431 DEC <<9,X
        lda  (rRX),y                         ; 9D86 B1 01
        dec  a                               ; 9D88 3A
        sta  (rRX),y                         ; 9D89 91 01
        ldy  #89                             ; 9D8B A0 59                8433 LDA <<9,X
        lda  (rRX),y                         ; 9D8D B1 01
        cmp  #$0A                            ; 9D8F C9 0A                8435 CMPA #$0A
        bcc  loc_9D98                        ; 9D91 90 05                8437 BLS loc_843C
        beq  loc_9D98                        ; 9D93 F0 03
        jmp  loc_9E7C                        ; 9D95 4C 7C 9E             8439 LBRA loc_84D3
loc_9D98:
        ldy  #89                             ; 9D98 A0 59                843C LDA <<9,X
        lda  (rRX),y                         ; 9D9A B1 01
        cmp  #$03                            ; 9D9C C9 03                843E CMPA #$03
        bcc  kick_retract                    ; 9D9E 90 67                8440 BLS kick_retract
        beq  kick_retract                    ; 9DA0 F0 65
        ldy  #72                             ; 9DA2 A0 48                8442 LDA <<-8,X
        lda  (rRX),y                         ; 9DA4 B1 01
        cmp  #$19                            ; 9DA6 C9 19                8444 CMPA #$19
        beq  loc_9DFD                        ; 9DA8 F0 53                8446 BEQ loc_8487
        ldx  #<($1911)                       ; 9DAA A2 11                8448 LDD #$1911   ; extended pose
        stx  rB                              ; 9DAC 86 00
        lda  #>($1911)                       ; 9DAE A9 19
        ldy  #72                             ; 9DB0 A0 48                844B STA <<-8,X
        sta  (rRX),y                         ; 9DB2 91 01
        ldx  rB                              ; 9DB4 A6 00                844D STB pl_upper_code
        stx  pl_upper_code                   ; 9DB6 8E 28 31
        lda  #$12                            ; 9DB9 A9 12                8450 LDA #$12
        sta  pl_limb_on                      ; 9DBB 8D 40 31             8452 STA pl_limb_on
        sta  pl_limb_code                    ; 9DBE 8D 48 31             8455 STA pl_limb_code
        ldy  #70                             ; 9DC1 A0 46                8458 LDA <<-$0A,X
        lda  (rRX),y                         ; 9DC3 B1 01
        clc                                  ; 9DC5 18                   845A ADDA #$08
        adc  #$08                            ; 9DC6 69 08
        sta  pl_limb_y                       ; 9DC8 8D 46 31             845C STA pl_limb_y
        ldy  #68                             ; 9DCB A0 44                845F LDA <<-$0C,X
        lda  (rRX),y                         ; 9DCD B1 01
        ldy  #77                             ; 9DCF A0 4D                8461 LDB <<-3,X
        tax                                  ; 9DD1 AA
        lda  (rRX),y                         ; 9DD2 B1 01
        sta  rB                              ; 9DD4 85 00
        sax                                  ; 9DD6 22
        bne  loc_9DEC                        ; 9DD7 D0 13                8463 BNE loc_8477
        clc                                  ; 9DD9 18                   8465 ADDA #$10
        adc  #$10                            ; 9DDA 69 10
        sta  pl_limb_x                       ; 9DDC 8D 44 31             8467 STA pl_limb_x
        lda  #$80                            ; 9DDF A9 80                846A LDA #$80
        sta  pl_limb_attr                    ; 9DE1 8D 49 31             846C STA pl_limb_attr
        sta  pl_upper_attr                   ; 9DE4 8D 29 31             846F STA pl_upper_attr
        sta  pl_body_attr                    ; 9DE7 8D 09 31             8472 STA pl_body_attr
        bra  loc_9DFD                        ; 9DEA 80 11                8475 BRA loc_8487
loc_9DEC:
        sec                                  ; 9DEC 38                   8477 SUBA #$10
        sbc  #$10                            ; 9DED E9 10
        sta  pl_limb_x                       ; 9DEF 8D 44 31             8479 STA pl_limb_x
        lda  #$00                            ; 9DF2 A9 00                847C LDA #$00
        sta  pl_limb_attr                    ; 9DF4 8D 49 31             847E STA pl_limb_attr
        sta  pl_upper_attr                   ; 9DF7 8D 29 31             8481 STA pl_upper_attr
        sta  pl_body_attr                    ; 9DFA 8D 09 31             8484 STA pl_body_attr
loc_9DFD:
        lda  #$01                            ; 9DFD A9 01                8487 LDA #$01
        sta  attack_source                   ; 9DFF 8D 55 31             8489 STA attack_source   ; hit test with the foot
        jsr  attack_test_foot                ; 9E02 20 8B 8A             848C JSR attack_test_foot
        bra  loc_9E7C                        ; 9E05 80 75                848F BRA loc_84D3
kick_retract:
        ldy  #72                             ; 9E07 A0 48                8491 LDA <<-8,X
        lda  (rRX),y                         ; 9E09 B1 01
        cmp  #$18                            ; 9E0B C9 18                8493 CMPA #$18
        beq  loc_9E34                        ; 9E0D F0 25                8495 BEQ loc_84AA
        ldx  #<($1810)                       ; 9E0F A2 10                8497 LDD #$1810
        stx  rB                              ; 9E11 86 00
        lda  #>($1810)                       ; 9E13 A9 18
        ldy  #72                             ; 9E15 A0 48                849A STA <<-8,X
        sta  (rRX),y                         ; 9E17 91 01
        ldx  rB                              ; 9E19 A6 00                849C STB pl_upper_code
        stx  pl_upper_code                   ; 9E1B 8E 28 31
        cla                                  ; 9E1E 62                   849F CLRA
        stz  rB                              ; 9E1F 64 00                84A0 CLRB
        sta  pl_limb_on                      ; 9E21 8D 40 31             84A1 STA pl_limb_on
        sta  pl_limb_x                       ; 9E24 8D 44 31             84A4 STD pl_limb_x
        ldx  rB                              ; 9E27 A6 00
        stx  pl_limb_x+1                     ; 9E29 8E 45 31
        sta  pl_limb_y                       ; 9E2C 8D 46 31             84A7 STD pl_limb_y
        ldx  rB                              ; 9E2F A6 00
        stx  pl_limb_y+1                     ; 9E31 8E 47 31
loc_9E34:
        stz  tmp_51                          ; 9E34 9C 51 2A             84AA CLR <tmp_51
        ldy  #89                             ; 9E37 A0 59                84AC LDA <<9,X
        lda  (rRX),y                         ; 9E39 B1 01
        bne  loc_9E7C                        ; 9E3B D0 3F                84AE BNE loc_84D3
        stz  rB                              ; 9E3D 64 00                84B0 CLRB
        ldy  #85                             ; 9E3F A0 55                84B1 STB <<5,X
        lda  rB                              ; 9E41 A5 00
        sta  (rRX),y                         ; 9E43 91 01
        ldy  #90                             ; 9E45 A0 5A                84B3 STB <<$0A,X
        lda  rB                              ; 9E47 A5 00
        sta  (rRX),y                         ; 9E49 91 01
        ldy  #89                             ; 9E4B A0 59                84B5 STB <<9,X
        lda  rB                              ; 9E4D A5 00
        sta  (rRX),y                         ; 9E4F 91 01
        ldy  #77                             ; 9E51 A0 4D                84B7 LDB <<-3,X
        lda  (rRX),y                         ; 9E53 B1 01
        sta  rB                              ; 9E55 85 00
        bne  loc_9E64                        ; 9E57 D0 0B                84B9 BNE loc_84C4
        lda  #$80                            ; 9E59 A9 80                84BB LDA #$80
        ldy  #73                             ; 9E5B A0 49                84BD STA <<-7,X
        sta  (rRX),y                         ; 9E5D 91 01
        sta  pl_upper_attr                   ; 9E5F 8D 29 31             84BF STA pl_upper_attr
        bra  loc_9E6D                        ; 9E62 80 09                84C2 BRA loc_84CB
loc_9E64:
        lda  #$00                            ; 9E64 A9 00                84C4 LDA #$00
        ldy  #73                             ; 9E66 A0 49                84C6 STA <<-7,X
        sta  (rRX),y                         ; 9E68 91 01
        sta  pl_upper_attr                   ; 9E6A 8D 29 31             84C8 STA pl_upper_attr
loc_9E6D:
        ldx  #<($0901)                       ; 9E6D A2 01                84CB LDD #$0901   ; back to standing pose
        stx  rB                              ; 9E6F 86 00
        lda  #>($0901)                       ; 9E71 A9 09
        ldy  #72                             ; 9E73 A0 48                84CE STA <<-8,X
        sta  (rRX),y                         ; 9E75 91 01
        ldx  rB                              ; 9E77 A6 00                84D0 STB pl_upper_code
        stx  pl_upper_code                   ; 9E79 8E 28 31
loc_9E7C:
        rts                                  ; 9E7C 60                   84D3 RTS

; ---- action 8: tumble after leaving a floor (walk-off or knocked off): hang $30 frames
; with an effect animation, fall (action 9), then recover; landing costs one damage unit.
act_tumble:
        ldy  #90                             ; 9E7D A0 5A                84D4 LDA <<$0A,X
        lda  (rRX),y                         ; 9E7F B1 01
        beq  loc_9E86                        ; 9E81 F0 03                84D6 LBNE tumble_wait
        jmp  tumble_wait                     ; 9E83 4C 8A 9F
loc_9E86:
        ldx  #<($2D25)                       ; 9E86 A2 25                84DA LDD #$2D25
        stx  rB                              ; 9E88 86 00
        lda  #>($2D25)                       ; 9E8A A9 2D
        sta  pl_body_code                    ; 9E8C 8D 08 31             84DD STA pl_body_code
        ldx  rB                              ; 9E8F A6 00                84E0 STB pl_upper_code
        stx  pl_upper_code                   ; 9E91 8E 28 31
        sta  pl_limb_on                      ; 9E94 8D 40 31             84E3 STA pl_limb_on
        lda  #$01                            ; 9E97 A9 01                84E6 LDA #$01
        ldy  #83                             ; 9E99 A0 53                84E8 STA <<3,X
        sta  (rRX),y                         ; 9E9B 91 01
        sta  contact_lock                    ; 9E9D 8D 32 30             84EA STA contact_lock   ; no enemy contact while tumbling
        lda  #$30                            ; 9EA0 A9 30                84ED LDA #$30
        ldy  #89                             ; 9EA2 A0 59                84EF STA <<9,X
        sta  (rRX),y                         ; 9EA4 91 01
        ldx  #<(spr3140_ix-80)               ; 9EA6 A2 00                84F1 LDX #spr3140_ix
        stx  rRX                             ; 9EA8 86 01
        ldx  #>(spr3140_ix-80)               ; 9EAA A2 31
        stx  rRX+1                           ; 9EAC 86 02
        lda  pl_x                            ; 9EAE AD 04 31             84F4 LDA pl_x
        clc                                  ; 9EB1 18                   84F7 ADDA #$05
        adc  #$05                            ; 9EB2 69 05
        sta  pl_upper_x                      ; 9EB4 8D 24 31             84F9 STA pl_upper_x
        lda  pl_x                            ; 9EB7 AD 04 31             84FC LDA pl_x
        sec                                  ; 9EBA 38                   84FF SUBA #$05
        sbc  #$05                            ; 9EBB E9 05
        sta  pl_limb_x                       ; 9EBD 8D 44 31             8501 STA pl_limb_x
        lda  pl_upper_y                      ; 9EC0 AD 26 31             8504 LDA pl_upper_y
        sec                                  ; 9EC3 38                   8507 SUBA #$04
        sbc  #$04                            ; 9EC4 E9 04
        sta  pl_limb_y                       ; 9EC6 8D 46 31             8509 STA pl_limb_y
        lda  #$80                            ; 9EC9 A9 80                850C LDA #$80
        sta  pl_body_attr                    ; 9ECB 8D 09 31             850E STA pl_body_attr
        sta  pl_upper_attr                   ; 9ECE 8D 29 31             8511 STA pl_upper_attr
        sta  pl_limb_attr                    ; 9ED1 8D 49 31             8514 STA pl_limb_attr
        ldx  #<(player_anim_tbl-80)          ; 9ED4 A2 79                8517 LDU #player_anim_tbl
        stx  rRU                             ; 9ED6 86 05
        ldx  #>(player_anim_tbl-80)          ; 9ED8 A2 CF
        stx  rRU+1                           ; 9EDA 86 06
        ldx  #$05                            ; 9EDC A2 05                851A LDB #$05
        stx  rB                              ; 9EDE 86 00
        lda  pl_facing                       ; 9EE0 AD 0D 31             851C LDA pl_facing
        beq  loc_9F06                        ; 9EE3 F0 21                851F BEQ loc_853E
        lda  pl_x                            ; 9EE5 AD 04 31             8521 LDA pl_x
        sec                                  ; 9EE8 38                   8524 SUBA #$05
        sbc  #$05                            ; 9EE9 E9 05
        sta  pl_upper_x                      ; 9EEB 8D 24 31             8526 STA pl_upper_x
        lda  pl_x                            ; 9EEE AD 04 31             8529 LDA pl_x
        clc                                  ; 9EF1 18                   852C ADDA #$05
        adc  #$05                            ; 9EF2 69 05
        sta  pl_limb_x                       ; 9EF4 8D 44 31             852E STA pl_limb_x
        lda  #$00                            ; 9EF7 A9 00                8531 LDA #$00
        sta  pl_body_attr                    ; 9EF9 8D 09 31             8533 STA pl_body_attr
        sta  pl_upper_attr                   ; 9EFC 8D 29 31             8536 STA pl_upper_attr
        sta  pl_limb_attr                    ; 9EFF 8D 49 31             8539 STA pl_limb_attr
        ldx  #$06                            ; 9F02 A2 06                853C LDB #$06
        stx  rB                              ; 9F04 86 00
loc_9F06:
        jsr  start_anim_1sprite              ; 9F06 20 AD FC             853E JSR start_anim_1sprite
        ldx  #<(pl_dead-80)                  ; 9F09 A2 C0                8541 LDX #pl_dead
        stx  rRX                             ; 9F0B 86 01
        ldx  #>(pl_dead-80)                  ; 9F0D A2 30
        stx  rRX+1                           ; 9F0F 86 02
        jsr  snd_sfx_03                      ; 9F11 20 CC F8             8544 JSR snd_sfx_03
        ldy  #82                             ; 9F14 A0 52                8547 INC <<2,X
        lda  (rRX),y                         ; 9F16 B1 01
        inc  a                               ; 9F18 1A
        sta  (rRX),y                         ; 9F19 91 01
        lda  #$08                            ; 9F1B A9 08                8549 LDA #$08
        ldy  #90                             ; 9F1D A0 5A                854B STA <<$0A,X
        sta  (rRX),y                         ; 9F1F 91 01
        bra  tumble_anim                     ; 9F21 80 7D                854D BRA tumble_anim

; ---- action 9: fall until a floor at or below the starting one is found.
act_fall:
        ldy  #90                             ; 9F23 A0 5A                854F LDA <<$0A,X
        lda  (rRX),y                         ; 9F25 B1 01
        beq  loc_9F2C                        ; 9F27 F0 03                8551 BNE fall_move
        jmp  fall_move                       ; 9F29 4C D2 9F
loc_9F2C:
        stz  rB                              ; 9F2C 64 00                8553 LDD #$0100
        lda  #>($0100)                       ; 9F2E A9 01
        ldy  #92                             ; 9F30 A0 5C                8556 STD <<$0C,X
        sta  (rRX),y                         ; 9F32 91 01
        iny                                  ; 9F34 C8
        lda  rB                              ; 9F35 A5 00
        sta  (rRX),y                         ; 9F37 91 01
fall_start:
        ldy  #68                             ; 9F39 A0 44                8558 LDA <<-$0C,X
        lda  (rRX),y                         ; 9F3B B1 01
        sta  pl_upper_x                      ; 9F3D 8D 24 31             855A STA pl_upper_x
        ldx  #<(player_anim_tbl-80)          ; 9F40 A2 79                855D LDU #player_anim_tbl
        stx  rRU                             ; 9F42 86 05
        ldx  #>(player_anim_tbl-80)          ; 9F44 A2 CF
        stx  rRU+1                           ; 9F46 86 06
        lda  boss_state                      ; 9F48 AD A1 32             8560 LDA boss_state
        cmp  #$09                            ; 9F4B C9 09                8563 CMPA #$09
        beq  loc_9F55                        ; 9F4D F0 06                8565 BEQ loc_856B
        ldx  #$04                            ; 9F4F A2 04                8567 LDB #$04
        stx  rB                              ; 9F51 86 00
        bra  loc_9F59                        ; 9F53 80 04                8569 BRA loc_856D
loc_9F55:
        ldx  #$0D                            ; 9F55 A2 0D                856B LDB #$0D
        stx  rB                              ; 9F57 86 00
loc_9F59:
        jsr  start_anim_2sprite              ; 9F59 20 E9 FA             856D JSR start_anim_2sprite
        lda  #$09                            ; 9F5C A9 09                8570 LDA #$09
        ldy  #90                             ; 9F5E A0 5A                8572 STA <<$0A,X
        sta  (rRX),y                         ; 9F60 91 01
        bra  fall_move                       ; 9F62 80 6E                8574 BRA fall_move
fall_landed:
        ldy  #90                             ; 9F64 A0 5A                8576 LDA <<$0A,X
        lda  (rRX),y                         ; 9F66 B1 01
        bne  tumble_wait                     ; 9F68 D0 20                8578 BNE tumble_wait
        lda  #$20                            ; 9F6A A9 20                857A LDA #$20
        ldy  #89                             ; 9F6C A0 59                857C STA <<9,X
        sta  (rRX),y                         ; 9F6E 91 01
        jsr  snd_sfx_05                      ; 9F70 20 A0 F8             857E JSR snd_sfx_05   ; landing sound
        ldy  #82                             ; 9F73 A0 52                8581 INC <<2,X   ; phase 2 = recovering
        lda  (rRX),y                         ; 9F75 B1 01
        inc  a                               ; 9F77 1A
        sta  (rRX),y                         ; 9F78 91 01
        lda  #$08                            ; 9F7A A9 08                8583 LDA #$08
        ldy  #90                             ; 9F7C A0 5A                8585 STA <<$0A,X
        sta  (rRX),y                         ; 9F7E 91 01
        ldy  #65                             ; 9F80 A0 41                8587 INC <<-$0F,X   ; landing damage
        lda  (rRX),y                         ; 9F82 B1 01
        inc  a                               ; 9F84 1A
        sta  (rRX),y                         ; 9F85 91 01
        jsr  damage_popup                    ; 9F87 20 07 8E             8589 JSR damage_popup
tumble_wait:
        ldy  #65                             ; 9F8A A0 41                858C LDA <<-$0F,X   ; out of energy: die
        lda  (rRX),y                         ; 9F8C B1 01
        cmp  #$04                            ; 9F8E C9 04                858E CMPA #$04
        bne  tumble_anim                     ; 9F90 D0 0E                8590 BNE tumble_anim
        lda  #$01                            ; 9F92 A9 01                8592 LDA #$01
        ldy  #80                             ; 9F94 A0 50                8594 STA ,X
        sta  (rRX),y                         ; 9F96 91 01
        ldy  #90                             ; 9F98 A0 5A                8596 CLR <<$0A,X
        cla                                  ; 9F9A 62
        sta  (rRX),y                         ; 9F9B 91 01
        jmp  player_die                      ; 9F9D 4C A4 A2             8598 JMP player_die
tumble_anim:
        ldx  #<(spr3140_ix-80)               ; 9FA0 A2 00                859B LDX #spr3140_ix
        stx  rRX                             ; 9FA2 86 01
        ldx  #>(spr3140_ix-80)               ; 9FA4 A2 31
        stx  rRX+1                           ; 9FA6 86 02
        jsr  step_anim_1sprite               ; 9FA8 20 CC FC             859E JSR step_anim_1sprite
        ldx  #<(pl_dead-80)                  ; 9FAB A2 C0                85A1 LDX #pl_dead
        stx  rRX                             ; 9FAD 86 01
        ldx  #>(pl_dead-80)                  ; 9FAF A2 30
        stx  rRX+1                           ; 9FB1 86 02
        ldy  #89                             ; 9FB3 A0 59                85A4 DEC <<9,X
        lda  (rRX),y                         ; 9FB5 B1 01
        dec  a                               ; 9FB7 3A
        sta  (rRX),y                         ; 9FB8 91 01
        beq  loc_9FBF                        ; 9FBA F0 03                85A6 BNE loc_8625
        jmp  loc_A0DE                        ; 9FBC 4C DE A0
loc_9FBF:
        ldy  #82                             ; 9FBF A0 52                85A8 LDA <<2,X
        lda  (rRX),y                         ; 9FC1 B1 01
        cmp  #$02                            ; 9FC3 C9 02                85AA CMPA #$02
        bne  loc_9FCA                        ; 9FC5 D0 03                85AC BEQ tumble_recovered
        jmp  tumble_recovered                ; 9FC7 4C 5E A0
loc_9FCA:
        ldy  #90                             ; 9FCA A0 5A                85AE CLR <<$0A,X
        cla                                  ; 9FCC 62
        sta  (rRX),y                         ; 9FCD 91 01
        jmp  act_fall                        ; 9FCF 4C 23 9F             85B0 BRA act_fall
fall_move:
        stz  pl_limb_on                      ; 9FD2 9C 40 31             85B2 CLR pl_limb_on
        lda  #$01                            ; 9FD5 A9 01                85B5 LDA #$01
        ldy  #83                             ; 9FD7 A0 53                85B7 STA <<3,X
        sta  (rRX),y                         ; 9FD9 91 01
        ldy  #71                             ; 9FDB A0 47                85B9 LDD <<-$0A,X
        lda  (rRX),y                         ; 9FDD B1 01
        sta  rB                              ; 9FDF 85 00
        dey                                  ; 9FE1 88
        lda  (rRX),y                         ; 9FE2 B1 01
        ldy  #93                             ; 9FE4 A0 5D                85BB ADDD <<$0C,X
        tax                                  ; 9FE6 AA
        clc                                  ; 9FE7 18
        lda  rB                              ; 9FE8 A5 00
        adc  (rRX),y                         ; 9FEA 71 01
        sta  rB                              ; 9FEC 85 00
        txa                                  ; 9FEE 8A
        dey                                  ; 9FEF 88
        adc  (rRX),y                         ; 9FF0 71 01
        ldy  #70                             ; 9FF2 A0 46                85BD STD <<-$0A,X
        sta  (rRX),y                         ; 9FF4 91 01
        iny                                  ; 9FF6 C8
        tax                                  ; 9FF7 AA
        lda  rB                              ; 9FF8 A5 00
        sta  (rRX),y                         ; 9FFA 91 01
        sax                                  ; 9FFC 22
        clc                                  ; 9FFD 18                   85BF ADDA #$10
        adc  #$10                            ; 9FFE 69 10
        sta  pl_upper_y                      ; A000 8D 26 31             85C1 STD pl_upper_y
        ldx  rB                              ; A003 A6 00
        stx  pl_upper_y+1                    ; A005 8E 27 31
        ldy  #93                             ; A008 A0 5D                85C4 LDD <<$0C,X
        lda  (rRX),y                         ; A00A B1 01
        sta  rB                              ; A00C 85 00
        dey                                  ; A00E 88
        lda  (rRX),y                         ; A00F B1 01
        tax                                  ; A011 AA                   85C6 SUBD #$0030
        sec                                  ; A012 38
        lda  rB                              ; A013 A5 00
        sbc  #<($0030)                       ; A015 E9 30
        sta  rB                              ; A017 85 00
        txa                                  ; A019 8A
        sbc  #>($0030)                       ; A01A E9 00
        ldy  #92                             ; A01C A0 5C                85C9 STD <<$0C,X
        sta  (rRX),y                         ; A01E 91 01
        iny                                  ; A020 C8
        lda  rB                              ; A021 A5 00
        sta  (rRX),y                         ; A023 91 01
        ldy  #84                             ; A025 A0 54                85CB CLR <<4,X
        cla                                  ; A027 62
        sta  (rRX),y                         ; A028 91 01
        ldy  #85                             ; A02A A0 55                85CD CLR <<5,X
        cla                                  ; A02C 62
        sta  (rRX),y                         ; A02D 91 01
        jsr  find_floor_for_object           ; A02F 20 7A BF             85CF JSR find_floor_for_object
        bcc  loc_A05A                        ; A032 90 26                85D2 BCC loc_85E7
        ldy  #91                             ; A034 A0 5B                85D4 LDB <<$0B,X
        tax                                  ; A036 AA
        lda  (rRX),y                         ; A037 B1 01
        sta  rB                              ; A039 85 00
        sax                                  ; A03B 22
        ldx  rB                              ; A03C A6 00                85D6 STB ,-S
        phx                                  ; A03E DA
        plx                                  ; A03F FA                   85D8 CMPA ,S+
        stx  rT                              ; A040 86 09
        cmp  rT                              ; A042 C5 09
        beq  loc_A048                        ; A044 F0 02                85DA BHI loc_85E7
        bcs  loc_A05A                        ; A046 B0 12
loc_A048:
        ldy  #70                             ; A048 A0 46                85DC STA <<-$0A,X
        sta  (rRX),y                         ; A04A 91 01
        clc                                  ; A04C 18                   85DE ADDA #$10
        adc  #$10                            ; A04D 69 10
        sta  pl_upper_y                      ; A04F 8D 26 31             85E0 STA pl_upper_y
        ldy  #90                             ; A052 A0 5A                85E3 CLR <<$0A,X
        cla                                  ; A054 62
        sta  (rRX),y                         ; A055 91 01
        jmp  fall_landed                     ; A057 4C 64 9F             85E5 BRA fall_landed
loc_A05A:
        jsr  step_anim_2sprite               ; A05A 20 0C FB             85E7 JSR step_anim_2sprite
        rts                                  ; A05D 60                   85EA RTS
tumble_recovered:
        ldy  #68                             ; A05E A0 44                85EB LDA <<-$0C,X
        lda  (rRX),y                         ; A060 B1 01
        ldx  #<($0880)                       ; A062 A2 80                85ED LDD #$0880
        stx  rB                              ; A064 86 00
        lda  #>($0880)                       ; A066 A9 08
        ldy  #72                             ; A068 A0 48                85F0 STD <<-8,X
        sta  (rRX),y                         ; A06A 91 01
        iny                                  ; A06C C8
        lda  rB                              ; A06D A5 00
        sta  (rRX),y                         ; A06F 91 01
        lda  #$00                            ; A071 A9 00                85F2 LDA #$00
        sta  pl_upper_code                   ; A073 8D 28 31             85F4 STD pl_upper_code
        ldx  rB                              ; A076 A6 00
        stx  pl_upper_code+1                 ; A078 8E 29 31
        ldy  #77                             ; A07B A0 4D                85F7 LDB <<-3,X
        tax                                  ; A07D AA
        lda  (rRX),y                         ; A07E B1 01
        sta  rB                              ; A080 85 00
        sax                                  ; A082 22
        beq  loc_A09F                        ; A083 F0 1A                85F9 BEQ loc_8607
        clc                                  ; A085 18                   85FB ADDA #$10
        adc  #$10                            ; A086 69 10
        stz  rB                              ; A088 64 00                85FD LDD #$0800
        lda  #>($0800)                       ; A08A A9 08
        ldy  #72                             ; A08C A0 48                8600 STD <<-8,X
        sta  (rRX),y                         ; A08E 91 01
        iny                                  ; A090 C8
        lda  rB                              ; A091 A5 00
        sta  (rRX),y                         ; A093 91 01
        lda  #$00                            ; A095 A9 00                8602 LDA #$00
        sta  pl_upper_code                   ; A097 8D 28 31             8604 STD pl_upper_code
        ldx  rB                              ; A09A A6 00
        stx  pl_upper_code+1                 ; A09C 8E 29 31
loc_A09F:
        inc  a                               ; A09F 1A                   8607 INCA
        ldy  #86                             ; A0A0 A0 56                8608 STA <<6,X
        sta  (rRX),y                         ; A0A2 91 01
        stz  rB                              ; A0A4 64 00                860A CLRB
        ldy  #90                             ; A0A6 A0 5A                860B STB <<$0A,X
        lda  rB                              ; A0A8 A5 00
        sta  (rRX),y                         ; A0AA 91 01
        ldy  #82                             ; A0AC A0 52                860D STB <<2,X
        lda  rB                              ; A0AE A5 00
        sta  (rRX),y                         ; A0B0 91 01
        ldy  #83                             ; A0B2 A0 53                860F STB <<3,X
        lda  rB                              ; A0B4 A5 00
        sta  (rRX),y                         ; A0B6 91 01
        ldy  #89                             ; A0B8 A0 59                8611 STB <<9,X
        lda  rB                              ; A0BA A5 00
        sta  (rRX),y                         ; A0BC 91 01
        ldy  #84                             ; A0BE A0 54                8613 STB <<4,X
        lda  rB                              ; A0C0 A5 00
        sta  (rRX),y                         ; A0C2 91 01
        ldy  #85                             ; A0C4 A0 55                8615 STB <<5,X
        lda  rB                              ; A0C6 A5 00
        sta  (rRX),y                         ; A0C8 91 01
        ldx  rB                              ; A0CA A6 00                8617 STB pl_hit_by_shot
        stx  pl_hit_by_shot                  ; A0CC 8E 5D 31
        ldx  rB                              ; A0CF A6 00                861A STB pl_hit_event
        stx  pl_hit_event                    ; A0D1 8E 32 31
        ldx  rB                              ; A0D4 A6 00                861D STB cleared_3034
        stx  cleared_3034                    ; A0D6 8E 34 30
        lda  #$20                            ; A0D9 A9 20                8620 LDA #$20   ; short grace period
        sta  pl_hit_grace                    ; A0DB 8D 58 31             8622 STA pl_hit_grace
loc_A0DE:
        rts                                  ; A0DE 60                   8625 RTS

; ---- player_take_hit: enemy or projectile touched the player (called from $99C6, $9A82,
; $B088, $B265; callers clear pl_action first).
player_take_hit:
        ldx  #<(pl_dead-80)                  ; A0DF A2 C0                8626 LDX #pl_dead
        stx  rRX                             ; A0E1 86 01
        ldx  #>(pl_dead-80)                  ; A0E3 A2 30
        stx  rRX+1                           ; A0E5 86 02
        lda  pl_hit_by_shot                  ; A0E7 AD 5D 31             8629 LDA pl_hit_by_shot
        beq  player_take_hit_check           ; A0EA F0 1B                862C BEQ player_take_hit_check   ; forced knock-down: fall instead of stagger
        jsr  snd_sfx_14                      ; A0EC 20 71 F9             862E JSR snd_sfx_14
        ldx  #<($0280)                       ; A0EF A2 80                8631 LDD #$0280
        stx  rB                              ; A0F1 86 00
        lda  #>($0280)                       ; A0F3 A9 02
        ldy  #92                             ; A0F5 A0 5C                8634 STD <<$0C,X
        sta  (rRX),y                         ; A0F7 91 01
        iny                                  ; A0F9 C8
        lda  rB                              ; A0FA A5 00
        sta  (rRX),y                         ; A0FC 91 01
        lda  #$01                            ; A0FE A9 01                8636 LDA #$01
        ldy  #82                             ; A100 A0 52                8638 STA <<2,X
        sta  (rRX),y                         ; A102 91 01
        jmp  fall_start                      ; A104 4C 39 9F             863A JMP fall_start
player_take_hit_check:
        ldy  #66                             ; A107 A0 42                863D LDA <<-$0E,X
        lda  (rRX),y                         ; A109 B1 01
        beq  loc_A110                        ; A10B F0 03                863F BEQ loc_8644   ; holding an item
        jmp  player_take_hit_item            ; A10D 4C 97 AF             8641 JMP player_take_hit_item
loc_A110:
        ldy  #65                             ; A110 A0 41                8644 LDA <<-$0F,X   ; last unit: die
        lda  (rRX),y                         ; A112 B1 01
        cmp  #$03                            ; A114 C9 03                8646 CMPA #$03
        bne  loc_A11B                        ; A116 D0 03                8648 LBEQ player_die
        jmp  player_die                      ; A118 4C A4 A2
loc_A11B:
        ldy  #90                             ; A11B A0 5A                864C LDA <<$0A,X
        lda  (rRX),y                         ; A11D B1 01
        bne  act_hit_stagger                 ; A11F D0 2F                864E BNE act_hit_stagger
        lda  #$10                            ; A121 A9 10                8650 LDA #$10
        ldy  #89                             ; A123 A0 59                8652 STA <<9,X
        sta  (rRX),y                         ; A125 91 01
        stz  pl_limb_on                      ; A127 9C 40 31             8654 CLR pl_limb_on
        ldx  #<($1F17)                       ; A12A A2 17                8657 LDD #$1F17
        stx  rB                              ; A12C 86 00
        lda  #>($1F17)                       ; A12E A9 1F
        ldy  #72                             ; A130 A0 48                865A STA <<-8,X
        sta  (rRX),y                         ; A132 91 01
        ldx  rB                              ; A134 A6 00                865C STB pl_upper_code
        stx  pl_upper_code                   ; A136 8E 28 31
        jsr  snd_sfx_0a                      ; A139 20 E2 F8             865F JSR snd_sfx_0a   ; hit sound
        ldy  #65                             ; A13C A0 41                8662 INC <<-$0F,X   ; one damage unit
        lda  (rRX),y                         ; A13E B1 01
        inc  a                               ; A140 1A
        sta  (rRX),y                         ; A141 91 01
        lda  #$0A                            ; A143 A9 0A                8664 LDA #$0A
        ldy  #90                             ; A145 A0 5A                8666 STA <<$0A,X
        sta  (rRX),y                         ; A147 91 01
        ldy  #83                             ; A149 A0 53                8668 STA <<3,X
        sta  (rRX),y                         ; A14B 91 01
        jsr  damage_popup                    ; A14D 20 07 8E             866A JSR damage_popup

; ---- action 10: stagger: knocked sideways 3 pixels per frame for 8 frames, then blink
; for 8 frames and recover.
act_hit_stagger:
        ldy  #89                             ; A150 A0 59                866D LDA <<9,X
        lda  (rRX),y                         ; A152 B1 01
        cmp  #$08                            ; A154 C9 08                866F CMPA #$08
        bcs  loc_A15B                        ; A156 B0 03                8671 BCS stagger_tick
        jmp  stagger_tick                    ; A158 4C 26 A2
loc_A15B:
        ldx  hurry_active                    ; A15B AE 68 30             8673 LDB hurry_active
        stx  rB                              ; A15E 86 00
        bne  loc_A169                        ; A160 D0 07                8676 BNE loc_867D
        ldy  #68                             ; A162 A0 44                8678 LDA <<-$0C,X
        lda  (rRX),y                         ; A164 B1 01
        sta  spr33E0_x                       ; A166 8D E4 33             867A STA spr33E0_x
loc_A169:
        ldy  #81                             ; A169 A0 51                867D LDA <<1,X
        lda  (rRX),y                         ; A16B B1 01
        bne  knock_left                      ; A16D D0 4F                867F BNE knock_left
knock_right:
        stz  rB                              ; A16F 64 00                8681 CLRB
        ldy  #77                             ; A171 A0 4D                8682 STB <<-3,X
        lda  rB                              ; A173 A5 00
        sta  (rRX),y                         ; A175 91 01
        ldy  #81                             ; A177 A0 51                8684 STB <<1,X
        lda  rB                              ; A179 A5 00
        sta  (rRX),y                         ; A17B 91 01
        ldy  #69                             ; A17D A0 45                8686 LDD <<-$0C,X
        lda  (rRX),y                         ; A17F B1 01
        sta  rB                              ; A181 85 00
        dey                                  ; A183 88
        lda  (rRX),y                         ; A184 B1 01
        sta  camera_target_x                 ; A186 8D D2 2A             8688 STA <camera_target_x
        cmp  #$E7                            ; A189 C9 E7                868A CMPA #$E7
        beq  loc_A18F                        ; A18B F0 02                868C BHI knock_left
        bcs  knock_left                      ; A18D B0 2F
loc_A18F:
        tax                                  ; A18F AA                   868E ADDD #$0300
        clc                                  ; A190 18
        lda  rB                              ; A191 A5 00
        adc  #<($0300)                       ; A193 69 00
        sta  rB                              ; A195 85 00
        txa                                  ; A197 8A
        adc  #>($0300)                       ; A198 69 03
        ldy  #68                             ; A19A A0 44                8691 STD <<-$0C,X
        sta  (rRX),y                         ; A19C 91 01
        iny                                  ; A19E C8
        tax                                  ; A19F AA
        lda  rB                              ; A1A0 A5 00
        sta  (rRX),y                         ; A1A2 91 01
        sax                                  ; A1A4 22
        clc                                  ; A1A5 18                   8693 ADDA #$08
        adc  #$08                            ; A1A6 69 08
        sta  pl_upper_x                      ; A1A8 8D 24 31             8695 STD pl_upper_x
        ldx  rB                              ; A1AB A6 00
        stx  pl_upper_x+1                    ; A1AD 8E 25 31
        lda  #$80                            ; A1B0 A9 80                8698 LDA #$80
        ldy  #73                             ; A1B2 A0 49                869A STA <<-7,X
        sta  (rRX),y                         ; A1B4 91 01
        sta  pl_upper_attr                   ; A1B6 8D 29 31             869C STA pl_upper_attr
        sta  pl_limb_attr                    ; A1B9 8D 49 31             869F STA pl_limb_attr
        bra  loc_A204                        ; A1BC 80 46                86A2 BRA loc_86C5
knock_left:
        lda  #$02                            ; A1BE A9 02                86A4 LDA #$02
        ldy  #77                             ; A1C0 A0 4D                86A6 STA <<-3,X
        sta  (rRX),y                         ; A1C2 91 01
        ldy  #81                             ; A1C4 A0 51                86A8 STA <<1,X
        sta  (rRX),y                         ; A1C6 91 01
        ldy  #69                             ; A1C8 A0 45                86AA LDD <<-$0C,X
        lda  (rRX),y                         ; A1CA B1 01
        sta  rB                              ; A1CC 85 00
        dey                                  ; A1CE 88
        lda  (rRX),y                         ; A1CF B1 01
        sta  camera_target_x                 ; A1D1 8D D2 2A             86AC STA <camera_target_x
        cmp  #$18                            ; A1D4 C9 18                86AE CMPA #$18
        bcc  knock_right                     ; A1D6 90 97                86B0 BCS knock_right
        tax                                  ; A1D8 AA                   86B2 SUBD #$0300
        sec                                  ; A1D9 38
        lda  rB                              ; A1DA A5 00
        sbc  #<($0300)                       ; A1DC E9 00
        sta  rB                              ; A1DE 85 00
        txa                                  ; A1E0 8A
        sbc  #>($0300)                       ; A1E1 E9 03
        ldy  #68                             ; A1E3 A0 44                86B5 STD <<-$0C,X
        sta  (rRX),y                         ; A1E5 91 01
        iny                                  ; A1E7 C8
        tax                                  ; A1E8 AA
        lda  rB                              ; A1E9 A5 00
        sta  (rRX),y                         ; A1EB 91 01
        sax                                  ; A1ED 22
        sec                                  ; A1EE 38                   86B7 SUBA #$08
        sbc  #$08                            ; A1EF E9 08
        sta  pl_upper_x                      ; A1F1 8D 24 31             86B9 STD pl_upper_x
        ldx  rB                              ; A1F4 A6 00
        stx  pl_upper_x+1                    ; A1F6 8E 25 31
        cla                                  ; A1F9 62                   86BC CLRA
        ldy  #73                             ; A1FA A0 49                86BD STA <<-7,X
        sta  (rRX),y                         ; A1FC 91 01
        sta  pl_upper_attr                   ; A1FE 8D 29 31             86BF STA pl_upper_attr
        sta  pl_limb_attr                    ; A201 8D 49 31             86C2 STA pl_limb_attr
loc_A204:
        jsr  find_floor_for_object           ; A204 20 7A BF             86C5 JSR find_floor_for_object   ; knocked off the floor: tumble
        bcs  stagger_tick                    ; A207 B0 1D                86C8 BCS stagger_tick
        stz  rB                              ; A209 64 00                86CA CLRB
        ldy  #90                             ; A20B A0 5A                86CB STB <<$0A,X
        lda  rB                              ; A20D A5 00
        sta  (rRX),y                         ; A20F 91 01
        ldy  #86                             ; A211 A0 56                86CD STB <<6,X
        lda  rB                              ; A213 A5 00
        sta  (rRX),y                         ; A215 91 01
        ldy  #89                             ; A217 A0 59                86CF STB <<9,X
        lda  rB                              ; A219 A5 00
        sta  (rRX),y                         ; A21B 91 01
        ldy  #81                             ; A21D A0 51                86D1 STB <<1,X
        lda  rB                              ; A21F A5 00
        sta  (rRX),y                         ; A221 91 01
        jmp  act_tumble                      ; A223 4C 7D 9E             86D3 JMP act_tumble
stagger_tick:
        ldy  #89                             ; A226 A0 59                86D6 DEC <<9,X
        lda  (rRX),y                         ; A228 B1 01
        dec  a                               ; A22A 3A
        sta  (rRX),y                         ; A22B 91 01
        ldy  #89                             ; A22D A0 59                86D8 LDA <<9,X
        lda  (rRX),y                         ; A22F B1 01
        cmp  #$08                            ; A231 C9 08                86DA CMPA #$08
        beq  loc_A237                        ; A233 F0 02                86DC BHI loc_8722
        bcs  loc_A2A3                        ; A235 B0 6C
loc_A237:
        lda  frame_count_lo                  ; A237 AD 20 2A             86DE LDA <frame_count_lo
        and  #$04                            ; A23A 29 04                86E0 ANDA #$04
        beq  loc_A24E                        ; A23C F0 10                86E2 BEQ loc_86EF
        ldx  #$80                            ; A23E A2 80                86E4 LDB #$80
        stx  rB                              ; A240 86 00
        ldy  #68                             ; A242 A0 44                86E6 LDA <<-$0C,X
        lda  (rRX),y                         ; A244 B1 01
        clc                                  ; A246 18                   86E8 ADDA #$08
        adc  #$08                            ; A247 69 08
        sta  pl_upper_x                      ; A249 8D 24 31             86EA STA pl_upper_x
        bra  loc_A25A                        ; A24C 80 0C                86ED BRA loc_86F8
loc_A24E:
        stz  rB                              ; A24E 64 00                86EF LDB #$00
        ldy  #68                             ; A250 A0 44                86F1 LDA <<-$0C,X
        lda  (rRX),y                         ; A252 B1 01
        sec                                  ; A254 38                   86F3 SUBA #$08
        sbc  #$08                            ; A255 E9 08
        sta  pl_upper_x                      ; A257 8D 24 31             86F5 STA pl_upper_x
loc_A25A:
        ldy  #73                             ; A25A A0 49                86F8 STB <<-7,X
        lda  rB                              ; A25C A5 00
        sta  (rRX),y                         ; A25E 91 01
        ldx  rB                              ; A260 A6 00                86FA STB pl_upper_attr
        stx  pl_upper_attr                   ; A262 8E 29 31
        ldy  #89                             ; A265 A0 59                86FD LDA <<9,X
        lda  (rRX),y                         ; A267 B1 01
        bne  loc_A2A3                        ; A269 D0 38                86FF BNE loc_8722
        ldx  #<($0F07)                       ; A26B A2 07                8701 LDD #$0F07
        stx  rB                              ; A26D 86 00
        lda  #>($0F07)                       ; A26F A9 0F
        ldy  #72                             ; A271 A0 48                8704 STA <<-8,X
        sta  (rRX),y                         ; A273 91 01
        ldx  rB                              ; A275 A6 00                8706 STB pl_upper_code
        stx  pl_upper_code                   ; A277 8E 28 31
        ldy  #68                             ; A27A A0 44                8709 LDA <<-$0C,X
        lda  (rRX),y                         ; A27C B1 01
        sta  pl_upper_x                      ; A27E 8D 24 31             870B STA pl_upper_x
        ldy  #86                             ; A281 A0 56                870E STA <<6,X
        sta  (rRX),y                         ; A283 91 01
        cla                                  ; A285 62                   8710 CLRA
        ldy  #90                             ; A286 A0 5A                8711 STA <<$0A,X
        sta  (rRX),y                         ; A288 91 01
        ldy  #89                             ; A28A A0 59                8713 STA <<9,X
        sta  (rRX),y                         ; A28C 91 01
        ldy  #83                             ; A28E A0 53                8715 STA <<3,X
        sta  (rRX),y                         ; A290 91 01
        ldy  #81                             ; A292 A0 51                8717 STA <<1,X
        sta  (rRX),y                         ; A294 91 01
        ldy  #84                             ; A296 A0 54                8719 STA <<4,X
        sta  (rRX),y                         ; A298 91 01
        ldy  #85                             ; A29A A0 55                871B STA <<5,X
        sta  (rRX),y                         ; A29C 91 01
        lda  #$20                            ; A29E A9 20                871D LDA #$20
        sta  pl_hit_grace                    ; A2A0 8D 58 31             871F STA pl_hit_grace
loc_A2A3:
        rts                                  ; A2A3 60                   8722 RTS

; ---- player_die: set round_end_flag = 1 and clear item and contact lock.
player_die:
        stz  rB                              ; A2A4 64 00                8723 LDD #$0100
        lda  #>($0100)                       ; A2A6 A9 01
        sta  round_end_flag                  ; A2A8 8D C2 2A             8726 STA <round_end_flag
        lda  boss_round                      ; A2AB AD 98 2A             8728 LDA <boss_round
        cmp  #$02                            ; A2AE C9 02                872A CMPA #$02
        bne  loc_A2B7                        ; A2B0 D0 05                872C BNE loc_8730
        ldx  rB                              ; A2B2 A6 00                872E STB <boss_round   ; defeated-boss state reset
        stx  boss_round                      ; A2B4 8E 98 2A
loc_A2B7:
        ldx  rB                              ; A2B7 A6 00                8730 STB item_on
        stx  item_on                         ; A2B9 8E 60 31
        ldx  rB                              ; A2BC A6 00                8733 STB contact_lock
        stx  contact_lock                    ; A2BE 8E 32 30
        rts                                  ; A2C1 60                   8736 RTS

; ---- item held: types 2 and 3 use the normal action table; type 1 is carried as a weapon
; with its own action table player_state_alt_tbl.
player_step_with_item:
        lda  item_type                       ; A2C2 AD 75 31             8737 LDA item_type
        cmp  #$02                            ; A2C5 C9 02                873A CMPA #$02
        beq  item_mode_shoot                 ; A2C7 F0 06                873C BEQ item_mode_shoot
        cmp  #$03                            ; A2C9 C9 03                873E CMPA #$03
        beq  item_mode_orbit                 ; A2CB F0 0A                8740 BEQ item_mode_orbit
        bra  item_mode_carry                 ; A2CD 80 10                8742 BRA item_mode_carry
item_mode_shoot:
        lda  #$02                            ; A2CF A9 02                8744 LDA #$02
        sta  item_mode                       ; A2D1 8D 63 31             8746 STA item_mode
        jmp  player_step                     ; A2D4 4C A1 93             8749 JMP player_step
item_mode_orbit:
        lda  #$03                            ; A2D7 A9 03                874C LDA #$03
        sta  item_mode                       ; A2D9 8D 63 31             874E STA item_mode
        jmp  player_step                     ; A2DC 4C A1 93             8751 JMP player_step
item_mode_carry:
        stz  pl_limb_on                      ; A2DF 9C 40 31             8754 CLR pl_limb_on
        ldx  #<(pl_dead-80)                  ; A2E2 A2 C0                8757 LDX #pl_dead
        stx  rRX                             ; A2E4 86 01
        ldx  #>(pl_dead-80)                  ; A2E6 A2 30
        stx  rRX+1                           ; A2E8 86 02
        lda  #$01                            ; A2EA A9 01                875A LDA #$01
        sta  item_on                         ; A2EC 8D 60 31             875C STA item_on
        ldy  #70                             ; A2EF A0 46                875F LDA <<-$0A,X
        lda  (rRX),y                         ; A2F1 B1 01
        cmp  item_y                          ; A2F3 CD 66 31             8761 CMPA item_y
        bne  loc_A304                        ; A2F6 D0 0C                8764 BNE loc_876E
        ldy  #83                             ; A2F8 A0 53                8766 LDA <<3,X
        lda  (rRX),y                         ; A2FA B1 01
        bne  loc_A304                        ; A2FC D0 06                8768 BNE loc_876E
        ldy  #78                             ; A2FE A0 4E                876A LDA <<-2,X   ; lagging item position still valid
        lda  (rRX),y                         ; A300 B1 01
        bne  loc_A348                        ; A302 D0 44                876C BNE loc_8798
loc_A304:
        ldy  #77                             ; A304 A0 4D                876E LDA <<-3,X
        lda  (rRX),y                         ; A306 B1 01
        bne  item_follow_left                ; A308 D0 21                8770 BNE item_follow_left
item_follow_right:
        ldy  #68                             ; A30A A0 44                8772 LDA <<-$0C,X
        lda  (rRX),y                         ; A30C B1 01
        sec                                  ; A30E 38                   8774 SUBA #$10
        sbc  #$10                            ; A30F E9 10
        sta  item_x                          ; A311 8D 64 31             8776 STA item_x
        ldy  #70                             ; A314 A0 46                8779 LDA <<-$0A,X
        lda  (rRX),y                         ; A316 B1 01
        sta  item_y                          ; A318 8D 66 31             877B STA item_y
        ldx  #<($0480)                       ; A31B A2 80                877E LDD #$0480
        stx  rB                              ; A31D 86 00
        lda  #>($0480)                       ; A31F A9 04
        sta  item_code                       ; A321 8D 68 31             8781 STD item_code
        ldx  rB                              ; A324 A6 00
        stx  item_code+1                     ; A326 8E 69 31
        bra  loc_A348                        ; A329 80 1D                8784 BRA loc_8798
item_follow_left:
        ldy  #68                             ; A32B A0 44                8786 LDA <<-$0C,X
        lda  (rRX),y                         ; A32D B1 01
        clc                                  ; A32F 18                   8788 ADDA #$10
        adc  #$10                            ; A330 69 10
        sta  item_x                          ; A332 8D 64 31             878A STA item_x
        ldy  #70                             ; A335 A0 46                878D LDA <<-$0A,X
        lda  (rRX),y                         ; A337 B1 01
        sta  item_y                          ; A339 8D 66 31             878F STA item_y
        stz  rB                              ; A33C 64 00                8792 LDD #$0400
        lda  #>($0400)                       ; A33E A9 04
        sta  item_code                       ; A340 8D 68 31             8795 STD item_code
        ldx  rB                              ; A343 A6 00
        stx  item_code+1                     ; A345 8E 69 31
loc_A348:
        jsr  item_action_dispatch            ; A348 20 9F A3             8798 JSR item_action_dispatch

; ---- item_blink: in the last $20 units of pl_item_timer flash the item every 4th frame.
item_blink:
        lda  item_type                       ; A34B AD 75 31             879B LDA item_type
        ldx  item_attr                       ; A34E AE 69 31             879E LDB item_attr
        stx  rB                              ; A351 86 00
        ldx  item_attr                       ; A353 AE 69 31             87A1 LDB item_attr   ; same load twice
        stx  rB                              ; A356 86 00
        lda  rB                              ; A358 A5 00                87A4 ANDB #$80
        and  #$80                            ; A35A 29 80
        sta  rB                              ; A35C 85 00
        lda  rB                              ; A35E A5 00                87A6 ORB #$00   ; ORB #0 has no effect
        ora  #$00                            ; A360 09 00
        sta  rB                              ; A362 85 00
        ldx  rB                              ; A364 A6 00                87A8 STB item_attr
        stx  item_attr                       ; A366 8E 69 31
        ldy  #66                             ; A369 A0 42                87AB LDA <<-$0E,X
        lda  (rRX),y                         ; A36B B1 01
        cmp  #$20                            ; A36D C9 20                87AD CMPA #$20
        beq  loc_A373                        ; A36F F0 02                87AF BHI loc_87C7
        bcs  loc_A39E                        ; A371 B0 2B
loc_A373:
        ldx  frame_count_lo                  ; A373 AE 20 2A             87B1 LDB <frame_count_lo
        stx  rB                              ; A376 86 00
        lda  rB                              ; A378 A5 00                87B3 ANDB #$03
        and  #$03                            ; A37A 29 03
        sta  rB                              ; A37C 85 00
        bne  loc_A39E                        ; A37E D0 1E                87B5 BNE loc_87C7
        lda  item_type                       ; A380 AD 75 31             87B7 LDA item_type
        ldx  item_attr                       ; A383 AE 69 31             87BA LDB item_attr
        stx  rB                              ; A386 86 00
        ldx  item_attr                       ; A388 AE 69 31             87BD LDB item_attr
        stx  rB                              ; A38B 86 00
        lda  rB                              ; A38D A5 00                87C0 ANDB #$80
        and  #$80                            ; A38F 29 80
        sta  rB                              ; A391 85 00
        lda  rB                              ; A393 A5 00                87C2 ORB #$02
        ora  #$02                            ; A395 09 02
        sta  rB                              ; A397 85 00
        ldx  rB                              ; A399 A6 00                87C4 STB item_attr
        stx  item_attr                       ; A39B 8E 69 31
loc_A39E:
        rts                                  ; A39E 60                   87C7 RTS

; ---- item_action_dispatch: latch newly pressed controls and dispatch pl_action via player_state_alt_tbl.
; The states mirror player_state_tbl.
item_action_dispatch:
        ldy  #90                             ; A39F A0 5A                87C8 LDA <<$0A,X
        lda  (rRX),y                         ; A3A1 B1 01
        bne  loc_A3C9                        ; A3A3 D0 24                87CA BNE loc_87DA
        stz  rB                              ; A3A5 64 00                87CC LDD #$0300
        lda  #>($0300)                       ; A3A7 A9 03
        ldy  #92                             ; A3A9 A0 5C                87CF STD <<$0C,X
        sta  (rRX),y                         ; A3AB 91 01
        iny                                  ; A3AD C8
        lda  rB                              ; A3AE A5 00
        sta  (rRX),y                         ; A3B0 91 01
        ldx  #<($0580)                       ; A3B2 A2 80                87D1 LDD #$0580
        stx  rB                              ; A3B4 86 00
        lda  #>($0580)                       ; A3B6 A9 05
        ldy  #94                             ; A3B8 A0 5E                87D4 STD <<$0E,X
        sta  (rRX),y                         ; A3BA 91 01
        iny                                  ; A3BC C8
        lda  rB                              ; A3BD A5 00
        sta  (rRX),y                         ; A3BF 91 01
        ldy  #70                             ; A3C1 A0 46                87D6 LDA <<-$0A,X
        lda  (rRX),y                         ; A3C3 B1 01
        ldy  #91                             ; A3C5 A0 5B                87D8 STA <<$0B,X
        sta  (rRX),y                         ; A3C7 91 01
loc_A3C9:
        ldx  #$01                            ; A3C9 A2 01                87DA LDB #$01
        stx  rB                              ; A3CB 86 00
        lda  ctrl_play_old                   ; A3CD AD 39 2A             87DC LDA <ctrl_play_old
        eor  #$FF                            ; A3D0 49 FF                87DE COMA
        and  ctrl_play                       ; A3D2 2D 38 2A             87DF ANDA <ctrl_play
        bit  #$01                            ; A3D5 89 01                87E1 BITA #$01
        beq  loc_A3E1                        ; A3D7 F0 08                87E3 BEQ loc_87E7
        ldy  #86                             ; A3D9 A0 56                87E5 STB <<6,X
        tax                                  ; A3DB AA
        lda  rB                              ; A3DC A5 00
        sta  (rRX),y                         ; A3DE 91 01
        sax                                  ; A3E0 22
loc_A3E1:
        bit  #$02                            ; A3E1 89 02                87E7 BITA #$02
        beq  loc_A3ED                        ; A3E3 F0 08                87E9 BEQ loc_87ED
        ldy  #86                             ; A3E5 A0 56                87EB STB <<6,X
        tax                                  ; A3E7 AA
        lda  rB                              ; A3E8 A5 00
        sta  (rRX),y                         ; A3EA 91 01
        sax                                  ; A3EC 22
loc_A3ED:
        bit  #$20                            ; A3ED 89 20                87ED BITA #$20
        beq  loc_A3FD                        ; A3EF F0 0C                87EF BEQ loc_87F5
        ldx  #$01                            ; A3F1 A2 01                87F1 LDB #$01
        stx  rB                              ; A3F3 86 00
        ldy  #84                             ; A3F5 A0 54                87F3 STB <<4,X
        tax                                  ; A3F7 AA
        lda  rB                              ; A3F8 A5 00
        sta  (rRX),y                         ; A3FA 91 01
        sax                                  ; A3FC 22
loc_A3FD:
        bit  #$10                            ; A3FD 89 10                87F5 BITA #$10
        beq  loc_A407                        ; A3FF F0 06                87F7 BEQ loc_87FB
        ldy  #85                             ; A401 A0 55                87F9 STB <<5,X
        lda  rB                              ; A403 A5 00
        sta  (rRX),y                         ; A405 91 01
loc_A407:
        ldx  #<(player_state_alt_tbl-80)     ; A407 A2 63                87FB LDU #player_state_alt_tbl
        stx  rRU                             ; A409 86 05
        ldx  #>(player_state_alt_tbl-80)     ; A40B A2 CF
        stx  rRU+1                           ; A40D 86 06
        ldy  #90                             ; A40F A0 5A                87FE LDA <<$0A,X
        lda  (rRX),y                         ; A411 B1 01
        asl  a                               ; A413 0A                   8800 LSLA
        clc                                  ; A414 18                   8801 JMP [A,U]
        adc  #80                             ; A415 69 50
        tay                                  ; A417 A8
        lda  (rRU),y                         ; A418 B1 05
        sta  rJ+1                            ; A41A 85 0C
        iny                                  ; A41C C8
        lda  (rRU),y                         ; A41D B1 05
        sta  rJ                              ; A41F 85 0B
        jmp  (rJ+$2000)                      ; A421 6C 0B 20
itm_idle_walk:
        lda  ctrl_play                       ; A424 AD 38 2A             8803 LDA <ctrl_play
        bit  #$04                            ; A427 89 04                8805 BITA #$04
        bne  itm_try_floor_up                ; A429 D0 39                8807 BNE itm_try_floor_up
        bit  #$08                            ; A42B 89 08                8809 BITA #$08
        bne  itm_try_floor_down              ; A42D D0 43                880B BNE itm_try_floor_down
        lda  ctrl_play                       ; A42F AD 38 2A             880D LDA <ctrl_play
        bit  #$01                            ; A432 89 01                880F BITA #$01
        beq  loc_A439                        ; A434 F0 03                8811 LBNE itm_walk_left
        jmp  itm_walk_left                   ; A436 4C EE A7
loc_A439:
        bit  #$02                            ; A439 89 02                8815 BITA #$02
        beq  loc_A440                        ; A43B F0 03                8817 LBNE itm_walk_right
        jmp  itm_walk_right                  ; A43D 4C 5A A7
loc_A440:
        ldy  #84                             ; A440 A0 54                881B LDA <<4,X
        lda  (rRX),y                         ; A442 B1 01
        beq  loc_A449                        ; A444 F0 03                881D LBNE itm_jump
        jmp  itm_jump                        ; A446 4C EF A8
loc_A449:
        ldy  #85                             ; A449 A0 55                8821 LDA <<5,X
        lda  (rRX),y                         ; A44B B1 01
        beq  loc_A452                        ; A44D F0 03                8823 LBNE itm_swing
        jmp  itm_swing                       ; A44F 4C E5 AB
loc_A452:
        ldy  #68                             ; A452 A0 44                8827 LDA <<-$0C,X
        lda  (rRX),y                         ; A454 B1 01
        sta  pl_upper_x                      ; A456 8D 24 31             8829 STA pl_upper_x
        ldy  #70                             ; A459 A0 46                882C LDA <<-$0A,X
        lda  (rRX),y                         ; A45B B1 01
        clc                                  ; A45D 18                   882E ADDA #$10
        adc  #$10                            ; A45E 69 10
        sta  pl_upper_y                      ; A460 8D 26 31             8830 STA pl_upper_y
        rts                                  ; A463 60                   8833 RTS
itm_try_floor_up:
        ldy  #91                             ; A464 A0 5B                8834 LDB <<$0B,X
        lda  (rRX),y                         ; A466 B1 01
        sta  rB                              ; A468 85 00
        ldx  rB                              ; A46A A6 00                8836 CMPB #$A0
        cpx  #$A0                            ; A46C E0 A0
        bne  itm_floor_up                    ; A46E D0 31                8838 BNE itm_floor_up
        bra  loc_A499                        ; A470 80 27                883A BRA loc_8853
itm_try_floor_down:
        ldy  #91                             ; A472 A0 5B                883C LDB <<$0B,X
        lda  (rRX),y                         ; A474 B1 01
        sta  rB                              ; A476 85 00
        ldx  rB                              ; A478 A6 00                883E CMPB #$20
        cpx  #$20                            ; A47A E0 20
        beq  loc_A481                        ; A47C F0 03                8840 LBNE itm_floor_down
        jmp  itm_floor_down                  ; A47E 4C D3 A5
loc_A481:
        ldy  #90                             ; A481 A0 5A                8844 CLR <<$0A,X
        cla                                  ; A483 62
        sta  (rRX),y                         ; A484 91 01
        ldy  #84                             ; A486 A0 54                8846 LDA <<4,X
        lda  (rRX),y                         ; A488 B1 01
        beq  loc_A48F                        ; A48A F0 03                8848 LBNE itm_jump
        jmp  itm_jump                        ; A48C 4C EF A8
loc_A48F:
        ldy  #85                             ; A48F A0 55                884C LDA <<5,X
        lda  (rRX),y                         ; A491 B1 01
        beq  loc_A498                        ; A493 F0 03                884E LBNE itm_swing
        jmp  itm_swing                       ; A495 4C E5 AB
loc_A498:
        rts                                  ; A498 60                   8852 RTS
loc_A499:
        ldy  #90                             ; A499 A0 5A                8853 CLR <<$0A,X
        cla                                  ; A49B 62
        sta  (rRX),y                         ; A49C 91 01
        jmp  itm_jump                        ; A49E 4C EF A8             8855 JMP itm_jump
itm_floor_up:
        ldy  #90                             ; A4A1 A0 5A                8858 LDA <<$0A,X
        lda  (rRX),y                         ; A4A3 B1 01
        bne  loc_A4C9                        ; A4A5 D0 22                885A BNE loc_8873
        stz  pl_limb_on                      ; A4A7 9C 40 31             885C CLR pl_limb_on
        ldx  #<($0A02)                       ; A4AA A2 02                885F LDD #$0A02
        stx  rB                              ; A4AC 86 00
        lda  #>($0A02)                       ; A4AE A9 0A
        ldy  #72                             ; A4B0 A0 48                8862 STA <<-8,X
        sta  (rRX),y                         ; A4B2 91 01
        ldx  rB                              ; A4B4 A6 00                8864 STB pl_upper_code
        stx  pl_upper_code                   ; A4B6 8E 28 31
        ldx  rB                              ; A4B9 A6 00                8867 STB pl_upper_on
        stx  pl_upper_on                     ; A4BB 8E 20 31
        lda  #$04                            ; A4BE A9 04                886A LDA #$04
        sta  item_code                       ; A4C0 8D 68 31             886C STA item_code
        lda  #$01                            ; A4C3 A9 01                886F LDA #$01
        ldy  #90                             ; A4C5 A0 5A                8871 STA <<$0A,X
        sta  (rRX),y                         ; A4C7 91 01
loc_A4C9:
        lda  #$01                            ; A4C9 A9 01                8873 LDA #$01
        ldy  #83                             ; A4CB A0 53                8875 STA <<3,X
        sta  (rRX),y                         ; A4CD 91 01
        ldy  #70                             ; A4CF A0 46                8877 LDA <<-$0A,X
        lda  (rRX),y                         ; A4D1 B1 01
        cmp  #$F0                            ; A4D3 C9 F0                8879 CMPA #$F0
        bcc  itm_floor_up_move               ; A4D5 90 26                887B BCS itm_floor_up_move
        ldy  #95                             ; A4D7 A0 5F                887D LDD <<$0E,X
        lda  (rRX),y                         ; A4D9 B1 01
        sta  rB                              ; A4DB 85 00
        dey                                  ; A4DD 88
        lda  (rRX),y                         ; A4DE B1 01
        tax                                  ; A4E0 AA                   887F SUBD #$0038
        sec                                  ; A4E1 38
        lda  rB                              ; A4E2 A5 00
        sbc  #<($0038)                       ; A4E4 E9 38
        sta  rB                              ; A4E6 85 00
        txa                                  ; A4E8 8A
        sbc  #>($0038)                       ; A4E9 E9 00
        ldy  #94                             ; A4EB A0 5E                8882 STD <<$0E,X
        sta  (rRX),y                         ; A4ED 91 01
        iny                                  ; A4EF C8
        lda  rB                              ; A4F0 A5 00
        sta  (rRX),y                         ; A4F2 91 01
        ldy  #94                             ; A4F4 A0 5E                8884 LDA <<$0E,X
        lda  (rRX),y                         ; A4F6 B1 01
        bmi  itm_floor_up_move               ; A4F8 30 03                8886 LBPL loc_88DD
        jmp  loc_A5C9                        ; A4FA 4C C9 A5
itm_floor_up_move:
        ldy  #71                             ; A4FD A0 47                888A LDD <<-$0A,X
        lda  (rRX),y                         ; A4FF B1 01
        sta  rB                              ; A501 85 00
        dey                                  ; A503 88
        lda  (rRX),y                         ; A504 B1 01
        ldy  #95                             ; A506 A0 5F                888C ADDD <<$0E,X
        tax                                  ; A508 AA
        clc                                  ; A509 18
        lda  rB                              ; A50A A5 00
        adc  (rRX),y                         ; A50C 71 01
        sta  rB                              ; A50E 85 00
        txa                                  ; A510 8A
        dey                                  ; A511 88
        adc  (rRX),y                         ; A512 71 01
        ldy  #70                             ; A514 A0 46                888E STD <<-$0A,X
        sta  (rRX),y                         ; A516 91 01
        iny                                  ; A518 C8
        tax                                  ; A519 AA
        lda  rB                              ; A51A A5 00
        sta  (rRX),y                         ; A51C 91 01
        sax                                  ; A51E 22
        sta  item_y                          ; A51F 8D 66 31             8890 STD item_y
        ldx  rB                              ; A522 A6 00
        stx  item_y+1                        ; A524 8E 67 31
        clc                                  ; A527 18                   8893 ADDA #$10
        adc  #$10                            ; A528 69 10
        sta  pl_upper_y                      ; A52A 8D 26 31             8895 STD pl_upper_y
        ldx  rB                              ; A52D A6 00
        stx  pl_upper_y+1                    ; A52F 8E 27 31
        ldy  #95                             ; A532 A0 5F                8898 LDD <<$0E,X
        lda  (rRX),y                         ; A534 B1 01
        sta  rB                              ; A536 85 00
        dey                                  ; A538 88
        lda  (rRX),y                         ; A539 B1 01
        tax                                  ; A53B AA                   889A SUBD #$0038
        sec                                  ; A53C 38
        lda  rB                              ; A53D A5 00
        sbc  #<($0038)                       ; A53F E9 38
        sta  rB                              ; A541 85 00
        txa                                  ; A543 8A
        sbc  #>($0038)                       ; A544 E9 00
        ldy  #94                             ; A546 A0 5E                889D STD <<$0E,X
        sta  (rRX),y                         ; A548 91 01
        iny                                  ; A54A C8
        lda  rB                              ; A54B A5 00
        sta  (rRX),y                         ; A54D 91 01
        ldy  #94                             ; A54F A0 5E                889F LDA <<$0E,X
        lda  (rRX),y                         ; A551 B1 01
        bpl  loc_A5C9                        ; A553 10 74                88A1 LBPL loc_88DD
        jsr  find_floor_for_object           ; A555 20 7A BF             88A5 JSR find_floor_for_object
        bcc  loc_A5C9                        ; A558 90 6F                88A8 LBCC loc_88DD
        stz  rB                              ; A55A 64 00                88AC CLRB
        ldy  #84                             ; A55C A0 54                88AD STB <<4,X
        tax                                  ; A55E AA
        lda  rB                              ; A55F A5 00
        sta  (rRX),y                         ; A561 91 01
        sax                                  ; A563 22
        ldy  #83                             ; A564 A0 53                88AF STB <<3,X
        tax                                  ; A566 AA
        lda  rB                              ; A567 A5 00
        sta  (rRX),y                         ; A569 91 01
        sax                                  ; A56B 22
        ldy  #82                             ; A56C A0 52                88B1 LDB <<2,X
        tax                                  ; A56E AA
        lda  (rRX),y                         ; A56F B1 01
        sta  rB                              ; A571 85 00
        sax                                  ; A573 22
        bne  loc_A58E                        ; A574 D0 18                88B3 BNE loc_88BF
        ldy  #85                             ; A576 A0 55                88B5 LDB <<5,X
        tax                                  ; A578 AA
        lda  (rRX),y                         ; A579 B1 01
        sta  rB                              ; A57B 85 00
        sax                                  ; A57D 22
        beq  loc_A58E                        ; A57E F0 0E                88B7 BEQ loc_88BF
        ldx  #$02                            ; A580 A2 02                88B9 LDB #$02
        stx  rB                              ; A582 86 00
        ldy  #85                             ; A584 A0 55                88BB STB <<5,X
        tax                                  ; A586 AA
        lda  rB                              ; A587 A5 00
        sta  (rRX),y                         ; A589 91 01
        sax                                  ; A58B 22
        bra  loc_A5A8                        ; A58C 80 1A                88BD BRA loc_88C6
loc_A58E:
        stz  rB                              ; A58E 64 00                88BF CLRB
        ldy  #90                             ; A590 A0 5A                88C0 STB <<$0A,X
        tax                                  ; A592 AA
        lda  rB                              ; A593 A5 00
        sta  (rRX),y                         ; A595 91 01
        sax                                  ; A597 22
        ldy  #82                             ; A598 A0 52                88C2 STB <<2,X
        tax                                  ; A59A AA
        lda  rB                              ; A59B A5 00
        sta  (rRX),y                         ; A59D 91 01
        sax                                  ; A59F 22
        ldy  #85                             ; A5A0 A0 55                88C4 STB <<5,X
        tax                                  ; A5A2 AA
        lda  rB                              ; A5A3 A5 00
        sta  (rRX),y                         ; A5A5 91 01
        sax                                  ; A5A7 22
loc_A5A8:
        ldy  #70                             ; A5A8 A0 46                88C6 STA <<-$0A,X
        sta  (rRX),y                         ; A5AA 91 01
        sta  item_y                          ; A5AC 8D 66 31             88C8 STA item_y
        clc                                  ; A5AF 18                   88CB ADDA #$10
        adc  #$10                            ; A5B0 69 10
        sta  pl_upper_y                      ; A5B2 8D 26 31             88CD STA pl_upper_y
        ldx  #<($0901)                       ; A5B5 A2 01                88D0 LDD #$0901
        stx  rB                              ; A5B7 86 00
        lda  #>($0901)                       ; A5B9 A9 09
        ldy  #72                             ; A5BB A0 48                88D3 STA <<-8,X
        sta  (rRX),y                         ; A5BD 91 01
        ldx  rB                              ; A5BF A6 00                88D5 STB pl_upper_code
        stx  pl_upper_code                   ; A5C1 8E 28 31
        lda  #$04                            ; A5C4 A9 04                88D8 LDA #$04
        sta  item_code                       ; A5C6 8D 68 31             88DA STA item_code
loc_A5C9:
        ldy  #85                             ; A5C9 A0 55                88DD LDA <<5,X
        lda  (rRX),y                         ; A5CB B1 01
        beq  loc_A5D2                        ; A5CD F0 03                88DF LBNE itm_jump_attack
        jmp  itm_jump_attack                 ; A5CF 4C 3C AA
loc_A5D2:
        rts                                  ; A5D2 60                   88E3 RTS
itm_floor_down:
        ldy  #83                             ; A5D3 A0 53                88E4 LDA <<3,X
        lda  (rRX),y                         ; A5D5 B1 01
        bne  itm_floor_down_move             ; A5D7 D0 2F                88E6 BNE itm_floor_down_move
        stz  pl_limb_on                      ; A5D9 9C 40 31             88E8 CLR pl_limb_on
        lda  #$02                            ; A5DC A9 02                88EB LDA #$02
        ldy  #90                             ; A5DE A0 5A                88ED STA <<$0A,X
        sta  (rRX),y                         ; A5E0 91 01
        stz  rB                              ; A5E2 64 00                88EF LDD #$0100
        lda  #>($0100)                       ; A5E4 A9 01
        ldy  #92                             ; A5E6 A0 5C                88F2 STD <<$0C,X
        sta  (rRX),y                         ; A5E8 91 01
        iny                                  ; A5EA C8
        lda  rB                              ; A5EB A5 00
        sta  (rRX),y                         ; A5ED 91 01
        ldx  #<($0A02)                       ; A5EF A2 02                88F4 LDD #$0A02
        stx  rB                              ; A5F1 86 00
        lda  #>($0A02)                       ; A5F3 A9 0A
        ldy  #72                             ; A5F5 A0 48                88F7 STA <<-8,X
        sta  (rRX),y                         ; A5F7 91 01
        ldx  rB                              ; A5F9 A6 00                88F9 STB pl_upper_code
        stx  pl_upper_code                   ; A5FB 8E 28 31
        ldx  rB                              ; A5FE A6 00                88FC STB pl_upper_on
        stx  pl_upper_on                     ; A600 8E 20 31
        lda  #$04                            ; A603 A9 04                88FF LDA #$04
        sta  item_code                       ; A605 8D 68 31             8901 STA item_code
itm_floor_down_move:
        lda  #$01                            ; A608 A9 01                8904 LDA #$01
        ldy  #83                             ; A60A A0 53                8906 STA <<3,X
        sta  (rRX),y                         ; A60C 91 01
        ldy  #71                             ; A60E A0 47                8908 LDD <<-$0A,X
        lda  (rRX),y                         ; A610 B1 01
        sta  rB                              ; A612 85 00
        dey                                  ; A614 88
        lda  (rRX),y                         ; A615 B1 01
        ldy  #93                             ; A617 A0 5D                890A ADDD <<$0C,X
        tax                                  ; A619 AA
        clc                                  ; A61A 18
        lda  rB                              ; A61B A5 00
        adc  (rRX),y                         ; A61D 71 01
        sta  rB                              ; A61F 85 00
        txa                                  ; A621 8A
        dey                                  ; A622 88
        adc  (rRX),y                         ; A623 71 01
        ldy  #70                             ; A625 A0 46                890C STD <<-$0A,X
        sta  (rRX),y                         ; A627 91 01
        iny                                  ; A629 C8
        tax                                  ; A62A AA
        lda  rB                              ; A62B A5 00
        sta  (rRX),y                         ; A62D 91 01
        sax                                  ; A62F 22
        sta  item_y                          ; A630 8D 66 31             890E STD item_y
        ldx  rB                              ; A633 A6 00
        stx  item_y+1                        ; A635 8E 67 31
        clc                                  ; A638 18                   8911 ADDA #$10
        adc  #$10                            ; A639 69 10
        sta  pl_upper_y                      ; A63B 8D 26 31             8913 STD pl_upper_y
        ldx  rB                              ; A63E A6 00
        stx  pl_upper_y+1                    ; A640 8E 27 31
        ldy  #93                             ; A643 A0 5D                8916 LDD <<$0C,X
        lda  (rRX),y                         ; A645 B1 01
        sta  rB                              ; A647 85 00
        dey                                  ; A649 88
        lda  (rRX),y                         ; A64A B1 01
        tax                                  ; A64C AA                   8918 SUBD #$0030
        sec                                  ; A64D 38
        lda  rB                              ; A64E A5 00
        sbc  #<($0030)                       ; A650 E9 30
        sta  rB                              ; A652 85 00
        txa                                  ; A654 8A
        sbc  #>($0030)                       ; A655 E9 00
        ldy  #92                             ; A657 A0 5C                891B STD <<$0C,X
        sta  (rRX),y                         ; A659 91 01
        iny                                  ; A65B C8
        lda  rB                              ; A65C A5 00
        sta  (rRX),y                         ; A65E 91 01
        ldy  #92                             ; A660 A0 5C                891D LDA <<$0C,X
        lda  (rRX),y                         ; A662 B1 01
        bmi  loc_A6C7                        ; A664 30 61                891F BMI loc_8957
        ldy  #91                             ; A666 A0 5B                8921 LDA <<$0B,X
        lda  (rRX),y                         ; A668 B1 01
        sec                                  ; A66A 38                   8923 SUBA #$08
        sbc  #$08                            ; A66B E9 08
        ldy  #70                             ; A66D A0 46                8925 CMPA <<-$0A,X
        cmp  (rRX),y                         ; A66F D1 01
        beq  loc_A675                        ; A671 F0 02                8927 LBHI loc_8957
        bcs  loc_A6C7                        ; A673 B0 52
loc_A675:
        lda  ctrl_play                       ; A675 AD 38 2A             892B LDA <ctrl_play
        bit  #$08                            ; A678 89 08                892D BITA #$08
        beq  loc_A67F                        ; A67A F0 03                892F BNE loc_89A1
        jmp  loc_A759                        ; A67C 4C 59 A7
loc_A67F:
        ldy  #91                             ; A67F A0 5B                8931 LDA <<$0B,X
        lda  (rRX),y                         ; A681 B1 01
        ldy  #70                             ; A683 A0 46                8933 STA <<-$0A,X
        sta  (rRX),y                         ; A685 91 01
        sta  item_y                          ; A687 8D 66 31             8935 STA item_y
        clc                                  ; A68A 18                   8938 ADDA #$10
        adc  #$10                            ; A68B 69 10
        sta  pl_upper_y                      ; A68D 8D 26 31             893A STA pl_upper_y
        ldx  #<($0901)                       ; A690 A2 01                893D LDD #$0901
        stx  rB                              ; A692 86 00
        lda  #>($0901)                       ; A694 A9 09
        ldy  #72                             ; A696 A0 48                8940 STA <<-8,X
        sta  (rRX),y                         ; A698 91 01
        ldx  rB                              ; A69A A6 00                8942 STB pl_upper_code
        stx  pl_upper_code                   ; A69C 8E 28 31
        lda  #$04                            ; A69F A9 04                8945 LDA #$04
        sta  item_code                       ; A6A1 8D 68 31             8947 STA item_code
        stz  rB                              ; A6A4 64 00                894A CLRB
        ldy  #84                             ; A6A6 A0 54                894B STB <<4,X
        lda  rB                              ; A6A8 A5 00
        sta  (rRX),y                         ; A6AA 91 01
        ldy  #83                             ; A6AC A0 53                894D STB <<3,X
        lda  rB                              ; A6AE A5 00
        sta  (rRX),y                         ; A6B0 91 01
        stz  rB                              ; A6B2 64 00                894F CLRB
        ldy  #90                             ; A6B4 A0 5A                8950 STB <<$0A,X
        lda  rB                              ; A6B6 A5 00
        sta  (rRX),y                         ; A6B8 91 01
        ldy  #82                             ; A6BA A0 52                8952 STB <<2,X
        lda  rB                              ; A6BC A5 00
        sta  (rRX),y                         ; A6BE 91 01
        ldy  #85                             ; A6C0 A0 55                8954 STB <<5,X
        lda  rB                              ; A6C2 A5 00
        sta  (rRX),y                         ; A6C4 91 01
        rts                                  ; A6C6 60                   8956 RTS
loc_A6C7:
        ldy  #91                             ; A6C7 A0 5B                8957 LDA <<$0B,X
        lda  (rRX),y                         ; A6C9 B1 01
        sec                                  ; A6CB 38                   8959 SUBA #$0D
        sbc  #$0D                            ; A6CC E9 0D
        ldy  #70                             ; A6CE A0 46                895B CMPA <<-$0A,X
        cmp  (rRX),y                         ; A6D0 D1 01
        bcc  loc_A750                        ; A6D2 90 7C                895D LBCS loc_899B
        jsr  find_floor_for_object           ; A6D4 20 7A BF             8961 JSR find_floor_for_object
        bcc  loc_A750                        ; A6D7 90 77                8964 LBCC loc_899B
        stz  rB                              ; A6D9 64 00                8968 CLRB
        ldy  #84                             ; A6DB A0 54                8969 STB <<4,X
        tax                                  ; A6DD AA
        lda  rB                              ; A6DE A5 00
        sta  (rRX),y                         ; A6E0 91 01
        sax                                  ; A6E2 22
        ldy  #83                             ; A6E3 A0 53                896B STB <<3,X
        tax                                  ; A6E5 AA
        lda  rB                              ; A6E6 A5 00
        sta  (rRX),y                         ; A6E8 91 01
        sax                                  ; A6EA 22
        ldy  #82                             ; A6EB A0 52                896D LDB <<2,X
        tax                                  ; A6ED AA
        lda  (rRX),y                         ; A6EE B1 01
        sta  rB                              ; A6F0 85 00
        sax                                  ; A6F2 22
        bne  loc_A70D                        ; A6F3 D0 18                896F BNE loc_897B
        ldy  #85                             ; A6F5 A0 55                8971 LDB <<5,X
        tax                                  ; A6F7 AA
        lda  (rRX),y                         ; A6F8 B1 01
        sta  rB                              ; A6FA 85 00
        sax                                  ; A6FC 22
        beq  loc_A70D                        ; A6FD F0 0E                8973 BEQ loc_897B
        ldx  #$02                            ; A6FF A2 02                8975 LDB #$02
        stx  rB                              ; A701 86 00
        ldy  #85                             ; A703 A0 55                8977 STB <<5,X
        tax                                  ; A705 AA
        lda  rB                              ; A706 A5 00
        sta  (rRX),y                         ; A708 91 01
        sax                                  ; A70A 22
        bra  loc_A72F                        ; A70B 80 22                8979 BRA loc_8984
loc_A70D:
        stz  rB                              ; A70D 64 00                897B CLRB
        ldy  #90                             ; A70F A0 5A                897C STB <<$0A,X
        tax                                  ; A711 AA
        lda  rB                              ; A712 A5 00
        sta  (rRX),y                         ; A714 91 01
        sax                                  ; A716 22
        ldy  #82                             ; A717 A0 52                897E STB <<2,X
        tax                                  ; A719 AA
        lda  rB                              ; A71A A5 00
        sta  (rRX),y                         ; A71C 91 01
        sax                                  ; A71E 22
        ldy  #85                             ; A71F A0 55                8980 STB <<5,X
        tax                                  ; A721 AA
        lda  rB                              ; A722 A5 00
        sta  (rRX),y                         ; A724 91 01
        sax                                  ; A726 22
        ldy  #88                             ; A727 A0 58                8982 STB <<8,X
        tax                                  ; A729 AA
        lda  rB                              ; A72A A5 00
        sta  (rRX),y                         ; A72C 91 01
        sax                                  ; A72E 22
loc_A72F:
        ldy  #70                             ; A72F A0 46                8984 STA <<-$0A,X
        sta  (rRX),y                         ; A731 91 01
        sta  item_y                          ; A733 8D 66 31             8986 STA item_y
        clc                                  ; A736 18                   8989 ADDA #$10
        adc  #$10                            ; A737 69 10
        sta  pl_upper_y                      ; A739 8D 26 31             898B STA pl_upper_y
        ldx  #<($0901)                       ; A73C A2 01                898E LDD #$0901
        stx  rB                              ; A73E 86 00
        lda  #>($0901)                       ; A740 A9 09
        ldy  #72                             ; A742 A0 48                8991 STA <<-8,X
        sta  (rRX),y                         ; A744 91 01
        ldx  rB                              ; A746 A6 00                8993 STB pl_upper_code
        stx  pl_upper_code                   ; A748 8E 28 31
        lda  #$04                            ; A74B A9 04                8996 LDA #$04
        sta  item_code                       ; A74D 8D 68 31             8998 STA item_code
loc_A750:
        ldy  #85                             ; A750 A0 55                899B LDA <<5,X
        lda  (rRX),y                         ; A752 B1 01
        beq  loc_A759                        ; A754 F0 03                899D LBNE itm_jump_attack
        jmp  itm_jump_attack                 ; A756 4C 3C AA
loc_A759:
        rts                                  ; A759 60                   89A1 RTS

; ---- carried item trails behind the player; pl_walk_start freezes it for up to $10 pixels.
itm_walk_right:
        ldy  #90                             ; A75A A0 5A                89A2 LDA <<$0A,X
        lda  (rRX),y                         ; A75C B1 01
        bne  itm_walk_right_move             ; A75E D0 15                89A4 BNE itm_walk_right_move
        lda  #$80                            ; A760 A9 80                89A6 LDA #$80
        sta  item_attr                       ; A762 8D 69 31             89A8 STA item_attr
        ldy  #70                             ; A765 A0 46                89AB LDA <<-$0A,X
        lda  (rRX),y                         ; A767 B1 01
        clc                                  ; A769 18                   89AD ADDA #$10
        adc  #$10                            ; A76A 69 10
        sta  pl_upper_y                      ; A76C 8D 26 31             89AF STA pl_upper_y
        lda  #$04                            ; A76F A9 04                89B2 LDA #$04
        ldy  #90                             ; A771 A0 5A                89B4 STA <<$0A,X
        sta  (rRX),y                         ; A773 91 01
itm_walk_right_move:
        ldy  #77                             ; A775 A0 4D                89B6 CLR <<-3,X
        cla                                  ; A777 62
        sta  (rRX),y                         ; A778 91 01
        ldy  #69                             ; A77A A0 45                89B8 LDD <<-$0C,X
        lda  (rRX),y                         ; A77C B1 01
        sta  rB                              ; A77E 85 00
        dey                                  ; A780 88
        lda  (rRX),y                         ; A781 B1 01
        sta  camera_target_x                 ; A783 8D D2 2A             89BA STA <camera_target_x
        cmp  #$E7                            ; A786 C9 E7                89BC CMPA #$E7
        beq  loc_A78F                        ; A788 F0 05                89BE LBHI itm_walk_floor_check
        bcc  loc_A78F                        ; A78A 90 03
        jmp  itm_walk_floor_check            ; A78C 4C 8E A8
loc_A78F:
        tax                                  ; A78F AA                   89C2 ADDD pl_item_walk_speed
        clc                                  ; A790 18
        lda  rB                              ; A791 A5 00
        adc  pl_item_walk_speed+1            ; A793 6D 79 31
        sta  rB                              ; A796 85 00
        txa                                  ; A798 8A
        adc  pl_item_walk_speed              ; A799 6D 78 31
        ldy  #68                             ; A79C A0 44                89C5 STD <<-$0C,X
        sta  (rRX),y                         ; A79E 91 01
        iny                                  ; A7A0 C8
        tax                                  ; A7A1 AA
        lda  rB                              ; A7A2 A5 00
        sta  (rRX),y                         ; A7A4 91 01
        sax                                  ; A7A6 22
        sta  pl_upper_x                      ; A7A7 8D 24 31             89C7 STD pl_upper_x
        ldx  rB                              ; A7AA A6 00
        stx  pl_upper_x+1                    ; A7AC 8E 25 31
        ldy  #86                             ; A7AF A0 56                89CA LDA <<6,X
        lda  (rRX),y                         ; A7B1 B1 01
        beq  loc_A7BF                        ; A7B3 F0 0A                89CC BEQ loc_89D2
        ldy  #78                             ; A7B5 A0 4E                89CE INC <<-2,X
        lda  (rRX),y                         ; A7B7 B1 01
        inc  a                               ; A7B9 1A
        sta  (rRX),y                         ; A7BA 91 01
        jmp  loc_A877                        ; A7BC 4C 77 A8             89D0 BRA loc_8A36
loc_A7BF:
        ldy  #78                             ; A7BF A0 4E                89D2 LDA <<-2,X
        lda  (rRX),y                         ; A7C1 B1 01
        beq  loc_A7DC                        ; A7C3 F0 17                89D4 BEQ loc_89E3
        ldy  #68                             ; A7C5 A0 44                89D6 LDA <<-$0C,X
        lda  (rRX),y                         ; A7C7 B1 01
        sec                                  ; A7C9 38                   89D8 SUBA item_x
        sbc  item_x                          ; A7CA ED 64 31
        clc                                  ; A7CD 18                   89DB ADDA #$10
        adc  #$10                            ; A7CE 69 10
        cmp  #$20                            ; A7D0 C9 20                89DD CMPA #$20
        bcs  loc_A7D7                        ; A7D2 B0 03                89DF BCS loc_8A36
        jmp  loc_A877                        ; A7D4 4C 77 A8
loc_A7D7:
        ldy  #78                             ; A7D7 A0 4E                89E1 CLR <<-2,X
        cla                                  ; A7D9 62
        sta  (rRX),y                         ; A7DA 91 01
loc_A7DC:
        ldy  #68                             ; A7DC A0 44                89E3 LDA <<-$0C,X
        lda  (rRX),y                         ; A7DE B1 01
        sec                                  ; A7E0 38                   89E5 SUBA #$10
        sbc  #$10                            ; A7E1 E9 10
        sta  item_x                          ; A7E3 8D 64 31             89E7 STD item_x
        ldx  rB                              ; A7E6 A6 00
        stx  item_x+1                        ; A7E8 8E 65 31
        jmp  loc_A877                        ; A7EB 4C 77 A8             89EA BRA loc_8A36
itm_walk_left:
        ldy  #90                             ; A7EE A0 5A                89EC LDA <<$0A,X
        lda  (rRX),y                         ; A7F0 B1 01
        bne  itm_walk_left_move              ; A7F2 D0 15                89EE BNE itm_walk_left_move
        lda  #$00                            ; A7F4 A9 00                89F0 LDA #$00
        sta  item_attr                       ; A7F6 8D 69 31             89F2 STA item_attr
        ldy  #70                             ; A7F9 A0 46                89F5 LDA <<-$0A,X
        lda  (rRX),y                         ; A7FB B1 01
        clc                                  ; A7FD 18                   89F7 ADDA #$10
        adc  #$10                            ; A7FE 69 10
        sta  pl_upper_y                      ; A800 8D 26 31             89F9 STA pl_upper_y
        lda  #$05                            ; A803 A9 05                89FC LDA #$05
        ldy  #90                             ; A805 A0 5A                89FE STA <<$0A,X
        sta  (rRX),y                         ; A807 91 01
itm_walk_left_move:
        lda  #$02                            ; A809 A9 02                8A00 LDA #$02
        ldy  #77                             ; A80B A0 4D                8A02 STA <<-3,X
        sta  (rRX),y                         ; A80D 91 01
        ldy  #69                             ; A80F A0 45                8A04 LDD <<-$0C,X
        dey                                  ; A811 88
        lda  (rRX),y                         ; A812 B1 01
        sta  camera_target_x                 ; A814 8D D2 2A             8A06 STA <camera_target_x
        cmp  #$18                            ; A817 C9 18                8A08 CMPA #$18
        bcc  itm_walk_floor_check            ; A819 90 73                8A0A BCS itm_walk_floor_check
        ldy  #69                             ; A81B A0 45                8A0C LDD <<-$0C,X
        lda  (rRX),y                         ; A81D B1 01
        sta  rB                              ; A81F 85 00
        dey                                  ; A821 88
        lda  (rRX),y                         ; A822 B1 01
        tax                                  ; A824 AA                   8A0E SUBD pl_item_walk_speed
        sec                                  ; A825 38
        lda  rB                              ; A826 A5 00
        sbc  pl_item_walk_speed+1            ; A828 ED 79 31
        sta  rB                              ; A82B 85 00
        txa                                  ; A82D 8A
        sbc  pl_item_walk_speed              ; A82E ED 78 31
        ldy  #68                             ; A831 A0 44                8A11 STD <<-$0C,X
        sta  (rRX),y                         ; A833 91 01
        iny                                  ; A835 C8
        tax                                  ; A836 AA
        lda  rB                              ; A837 A5 00
        sta  (rRX),y                         ; A839 91 01
        sax                                  ; A83B 22
        sta  pl_upper_x                      ; A83C 8D 24 31             8A13 STD pl_upper_x
        ldx  rB                              ; A83F A6 00
        stx  pl_upper_x+1                    ; A841 8E 25 31
        ldy  #86                             ; A844 A0 56                8A16 LDA <<6,X
        lda  (rRX),y                         ; A846 B1 01
        beq  loc_A853                        ; A848 F0 09                8A18 BEQ loc_8A1E
        ldy  #78                             ; A84A A0 4E                8A1A INC <<-2,X
        lda  (rRX),y                         ; A84C B1 01
        inc  a                               ; A84E 1A
        sta  (rRX),y                         ; A84F 91 01
        bra  loc_A877                        ; A851 80 24                8A1C BRA loc_8A36
loc_A853:
        ldy  #78                             ; A853 A0 4E                8A1E LDA <<-2,X
        lda  (rRX),y                         ; A855 B1 01
        beq  loc_A86D                        ; A857 F0 14                8A20 BEQ loc_8A2F
        lda  item_x                          ; A859 AD 64 31             8A22 LDA item_x
        ldy  #68                             ; A85C A0 44                8A25 SUBA <<-$0C,X
        sec                                  ; A85E 38
        sbc  (rRX),y                         ; A85F F1 01
        clc                                  ; A861 18                   8A27 ADDA #$10
        adc  #$10                            ; A862 69 10
        cmp  #$20                            ; A864 C9 20                8A29 CMPA #$20
        bcc  loc_A877                        ; A866 90 0F                8A2B BCS loc_8A36
        ldy  #78                             ; A868 A0 4E                8A2D CLR <<-2,X
        cla                                  ; A86A 62
        sta  (rRX),y                         ; A86B 91 01
loc_A86D:
        ldy  #68                             ; A86D A0 44                8A2F LDA <<-$0C,X
        lda  (rRX),y                         ; A86F B1 01
        clc                                  ; A871 18                   8A31 ADDA #$10
        adc  #$10                            ; A872 69 10
        sta  item_x                          ; A874 8D 64 31             8A33 STA item_x
loc_A877:
        ldy  #86                             ; A877 A0 56                8A36 LDA <<6,X
        lda  (rRX),y                         ; A879 B1 01
        beq  itm_walk_floor_check            ; A87B F0 11                8A38 BEQ itm_walk_floor_check
        ldx  #<(player_anim_tbl-80)          ; A87D A2 79                8A3A LDU #player_anim_tbl
        stx  rRU                             ; A87F 86 05
        ldx  #>(player_anim_tbl-80)          ; A881 A2 CF
        stx  rRU+1                           ; A883 86 06
        ldy  #77                             ; A885 A0 4D                8A3D LDB <<-3,X
        lda  (rRX),y                         ; A887 B1 01
        sta  rB                              ; A889 85 00
        jsr  start_anim_2sprite              ; A88B 20 E9 FA             8A3F JSR start_anim_2sprite
itm_walk_floor_check:
        ldy  #83                             ; A88E A0 53                8A42 LDA <<3,X
        lda  (rRX),y                         ; A890 B1 01
        bne  loc_A8AF                        ; A892 D0 1B                8A44 BNE loc_8A58
        lda  #$04                            ; A894 A9 04                8A46 LDA #$04
        sta  item_code                       ; A896 8D 68 31             8A48 STA item_code
        jsr  find_floor_for_object           ; A899 20 7A BF             8A4B JSR find_floor_for_object
        bcs  loc_A8B4                        ; A89C B0 16                8A4E BCS loc_8A5D
        stz  rB                              ; A89E 64 00                8A50 CLRB
        ldy  #90                             ; A8A0 A0 5A                8A51 STB <<$0A,X
        lda  rB                              ; A8A2 A5 00
        sta  (rRX),y                         ; A8A4 91 01
        ldy  #86                             ; A8A6 A0 56                8A53 STB <<6,X
        lda  rB                              ; A8A8 A5 00
        sta  (rRX),y                         ; A8AA 91 01
        jmp  itm_tumble                      ; A8AC 4C D0 AC             8A55 JMP itm_tumble
loc_A8AF:
        lda  #$04                            ; A8AF A9 04                8A58 LDA #$04
        sta  item_code                       ; A8B1 8D 68 31             8A5A STA item_code
loc_A8B4:
        ldy  #84                             ; A8B4 A0 54                8A5D LDA <<4,X
        lda  (rRX),y                         ; A8B6 B1 01
        bne  loc_A8C3                        ; A8B8 D0 09                8A5F BNE loc_8A68
        ldy  #85                             ; A8BA A0 55                8A61 LDA <<5,X
        lda  (rRX),y                         ; A8BC B1 01
        bne  loc_A8C3                        ; A8BE D0 03                8A63 BNE loc_8A68
        jsr  step_anim_2sprite               ; A8C0 20 0C FB             8A65 JSR step_anim_2sprite
loc_A8C3:
        ldy  #84                             ; A8C3 A0 54                8A68 LDA <<4,X
        lda  (rRX),y                         ; A8C5 B1 01
        bne  loc_A913                        ; A8C7 D0 4A                8A6A BNE loc_8A9C
        ldy  #85                             ; A8C9 A0 55                8A6C LDA <<5,X
        lda  (rRX),y                         ; A8CB B1 01
        cmp  #$02                            ; A8CD C9 02                8A6E CMPA #$02
        beq  loc_A913                        ; A8CF F0 42                8A70 BEQ loc_8A9C
        stz  rB                              ; A8D1 64 00                8A72 CLRB
        ldy  #90                             ; A8D3 A0 5A                8A73 STB <<$0A,X
        lda  rB                              ; A8D5 A5 00
        sta  (rRX),y                         ; A8D7 91 01
        ldy  #83                             ; A8D9 A0 53                8A75 STB <<3,X
        lda  rB                              ; A8DB A5 00
        sta  (rRX),y                         ; A8DD 91 01
        ldy  #86                             ; A8DF A0 56                8A77 STB <<6,X
        lda  rB                              ; A8E1 A5 00
        sta  (rRX),y                         ; A8E3 91 01
        ldy  #85                             ; A8E5 A0 55                8A79 LDA <<5,X
        lda  (rRX),y                         ; A8E7 B1 01
        beq  loc_A8EE                        ; A8E9 F0 03                8A7B LBNE itm_swing
        jmp  itm_swing                       ; A8EB 4C E5 AB
loc_A8EE:
        rts                                  ; A8EE 60                   8A7F RTS
itm_jump:
        ldy  #90                             ; A8EF A0 5A                8A80 LDA <<$0A,X
        lda  (rRX),y                         ; A8F1 B1 01
        cmp  #$03                            ; A8F3 C9 03                8A82 CMPA #$03
        beq  loc_A913                        ; A8F5 F0 1C                8A84 BEQ loc_8A9C
        ldy  #90                             ; A8F7 A0 5A                8A86 LDA <<$0A,X
        lda  (rRX),y                         ; A8F9 B1 01
        cmp  #$04                            ; A8FB C9 04                8A88 CMPA #$04
        bne  loc_A902                        ; A8FD D0 03                8A8A LBEQ itm_walk_right_move
        jmp  itm_walk_right_move             ; A8FF 4C 75 A7
loc_A902:
        cmp  #$05                            ; A902 C9 05                8A8E CMPA #$05
        bne  loc_A909                        ; A904 D0 03                8A90 LBEQ itm_walk_left_move
        jmp  itm_walk_left_move              ; A906 4C 09 A8
loc_A909:
        cmp  #$07                            ; A909 C9 07                8A94 CMPA #$07
        beq  loc_A913                        ; A90B F0 06                8A96 BEQ loc_8A9C
        lda  #$03                            ; A90D A9 03                8A98 LDA #$03
        ldy  #90                             ; A90F A0 5A                8A9A STA <<$0A,X
        sta  (rRX),y                         ; A911 91 01
loc_A913:
        ldy  #83                             ; A913 A0 53                8A9C LDA <<3,X
        lda  (rRX),y                         ; A915 B1 01
        bne  loc_A92D                        ; A917 D0 14                8A9E BNE loc_8AAD
        ldx  #<($0A02)                       ; A919 A2 02                8AA0 LDD #$0A02
        stx  rB                              ; A91B 86 00
        lda  #>($0A02)                       ; A91D A9 0A
        ldy  #72                             ; A91F A0 48                8AA3 STA <<-8,X
        sta  (rRX),y                         ; A921 91 01
        ldx  rB                              ; A923 A6 00                8AA5 STB pl_upper_code
        stx  pl_upper_code                   ; A925 8E 28 31
        lda  #$04                            ; A928 A9 04                8AA8 LDA #$04
        sta  item_code                       ; A92A 8D 68 31             8AAA STA item_code
loc_A92D:
        lda  #$01                            ; A92D A9 01                8AAD LDA #$01
        ldy  #83                             ; A92F A0 53                8AAF STA <<3,X
        sta  (rRX),y                         ; A931 91 01
        ldy  #70                             ; A933 A0 46                8AB1 LDA <<-$0A,X
        lda  (rRX),y                         ; A935 B1 01
        cmp  #$F0                            ; A937 C9 F0                8AB3 CMPA #$F0
        bcc  loc_A961                        ; A939 90 26                8AB5 BCS loc_8AC4
        ldy  #93                             ; A93B A0 5D                8AB7 LDD <<$0C,X
        lda  (rRX),y                         ; A93D B1 01
        sta  rB                              ; A93F 85 00
        dey                                  ; A941 88
        lda  (rRX),y                         ; A942 B1 01
        tax                                  ; A944 AA                   8AB9 SUBD #$0038
        sec                                  ; A945 38
        lda  rB                              ; A946 A5 00
        sbc  #<($0038)                       ; A948 E9 38
        sta  rB                              ; A94A 85 00
        txa                                  ; A94C 8A
        sbc  #>($0038)                       ; A94D E9 00
        ldy  #92                             ; A94F A0 5C                8ABC STD <<$0C,X
        sta  (rRX),y                         ; A951 91 01
        iny                                  ; A953 C8
        lda  rB                              ; A954 A5 00
        sta  (rRX),y                         ; A956 91 01
        ldy  #92                             ; A958 A0 5C                8ABE LDA <<$0C,X
        lda  (rRX),y                         ; A95A B1 01
        bmi  loc_A961                        ; A95C 30 03                8AC0 LBPL loc_88DD
        jmp  loc_A5C9                        ; A95E 4C C9 A5
loc_A961:
        ldy  #71                             ; A961 A0 47                8AC4 LDD <<-$0A,X
        lda  (rRX),y                         ; A963 B1 01
        sta  rB                              ; A965 85 00
        dey                                  ; A967 88
        lda  (rRX),y                         ; A968 B1 01
        ldy  #93                             ; A96A A0 5D                8AC6 ADDD <<$0C,X
        tax                                  ; A96C AA
        clc                                  ; A96D 18
        lda  rB                              ; A96E A5 00
        adc  (rRX),y                         ; A970 71 01
        sta  rB                              ; A972 85 00
        txa                                  ; A974 8A
        dey                                  ; A975 88
        adc  (rRX),y                         ; A976 71 01
        ldy  #70                             ; A978 A0 46                8AC8 STD <<-$0A,X
        sta  (rRX),y                         ; A97A 91 01
        iny                                  ; A97C C8
        tax                                  ; A97D AA
        lda  rB                              ; A97E A5 00
        sta  (rRX),y                         ; A980 91 01
        sax                                  ; A982 22
        sta  item_y                          ; A983 8D 66 31             8ACA STD item_y
        ldx  rB                              ; A986 A6 00
        stx  item_y+1                        ; A988 8E 67 31
        clc                                  ; A98B 18                   8ACD ADDA #$10
        adc  #$10                            ; A98C 69 10
        sta  pl_upper_y                      ; A98E 8D 26 31             8ACF STD pl_upper_y
        ldx  rB                              ; A991 A6 00
        stx  pl_upper_y+1                    ; A993 8E 27 31
        ldy  #93                             ; A996 A0 5D                8AD2 LDD <<$0C,X
        lda  (rRX),y                         ; A998 B1 01
        sta  rB                              ; A99A 85 00
        dey                                  ; A99C 88
        lda  (rRX),y                         ; A99D B1 01
        tax                                  ; A99F AA                   8AD4 SUBD #$0028
        sec                                  ; A9A0 38
        lda  rB                              ; A9A1 A5 00
        sbc  #<($0028)                       ; A9A3 E9 28
        sta  rB                              ; A9A5 85 00
        txa                                  ; A9A7 8A
        sbc  #>($0028)                       ; A9A8 E9 00
        ldy  #92                             ; A9AA A0 5C                8AD7 STD <<$0C,X
        sta  (rRX),y                         ; A9AC 91 01
        iny                                  ; A9AE C8
        lda  rB                              ; A9AF A5 00
        sta  (rRX),y                         ; A9B1 91 01
        ldy  #92                             ; A9B3 A0 5C                8AD9 LDA <<$0C,X
        lda  (rRX),y                         ; A9B5 B1 01
        bpl  loc_AA35                        ; A9B7 10 7C                8ADB BPL loc_8B15
        jsr  find_floor_for_object           ; A9B9 20 7A BF             8ADD JSR find_floor_for_object
        bcc  loc_AA35                        ; A9BC 90 77                8AE0 BCC loc_8B15
        stz  rB                              ; A9BE 64 00                8AE2 CLRB
        ldy  #83                             ; A9C0 A0 53                8AE3 STB <<3,X
        tax                                  ; A9C2 AA
        lda  rB                              ; A9C3 A5 00
        sta  (rRX),y                         ; A9C5 91 01
        sax                                  ; A9C7 22
        ldy  #84                             ; A9C8 A0 54                8AE5 STB <<4,X
        tax                                  ; A9CA AA
        lda  rB                              ; A9CB A5 00
        sta  (rRX),y                         ; A9CD 91 01
        sax                                  ; A9CF 22
        ldy  #82                             ; A9D0 A0 52                8AE7 LDB <<2,X
        tax                                  ; A9D2 AA
        lda  (rRX),y                         ; A9D3 B1 01
        sta  rB                              ; A9D5 85 00
        sax                                  ; A9D7 22
        bne  loc_A9F2                        ; A9D8 D0 18                8AE9 BNE loc_8AF5
        ldy  #85                             ; A9DA A0 55                8AEB LDB <<5,X
        tax                                  ; A9DC AA
        lda  (rRX),y                         ; A9DD B1 01
        sta  rB                              ; A9DF 85 00
        sax                                  ; A9E1 22
        beq  loc_A9F2                        ; A9E2 F0 0E                8AED BEQ loc_8AF5
        ldx  #$02                            ; A9E4 A2 02                8AEF LDB #$02
        stx  rB                              ; A9E6 86 00
        ldy  #85                             ; A9E8 A0 55                8AF1 STB <<5,X
        tax                                  ; A9EA AA
        lda  rB                              ; A9EB A5 00
        sta  (rRX),y                         ; A9ED 91 01
        sax                                  ; A9EF 22
        bra  loc_AA14                        ; A9F0 80 22                8AF3 BRA loc_8AFE
loc_A9F2:
        stz  rB                              ; A9F2 64 00                8AF5 CLRB
        ldy  #90                             ; A9F4 A0 5A                8AF6 STB <<$0A,X
        tax                                  ; A9F6 AA
        lda  rB                              ; A9F7 A5 00
        sta  (rRX),y                         ; A9F9 91 01
        sax                                  ; A9FB 22
        ldy  #82                             ; A9FC A0 52                8AF8 STB <<2,X
        tax                                  ; A9FE AA
        lda  rB                              ; A9FF A5 00
        sta  (rRX),y                         ; AA01 91 01
        sax                                  ; AA03 22
        ldy  #85                             ; AA04 A0 55                8AFA STB <<5,X
        tax                                  ; AA06 AA
        lda  rB                              ; AA07 A5 00
        sta  (rRX),y                         ; AA09 91 01
        sax                                  ; AA0B 22
        ldy  #88                             ; AA0C A0 58                8AFC STB <<8,X
        tax                                  ; AA0E AA
        lda  rB                              ; AA0F A5 00
        sta  (rRX),y                         ; AA11 91 01
        sax                                  ; AA13 22
loc_AA14:
        ldy  #70                             ; AA14 A0 46                8AFE STA <<-$0A,X
        sta  (rRX),y                         ; AA16 91 01
        sta  item_y                          ; AA18 8D 66 31             8B00 STA item_y
        clc                                  ; AA1B 18                   8B03 ADDA #$10
        adc  #$10                            ; AA1C 69 10
        sta  pl_upper_y                      ; AA1E 8D 26 31             8B05 STA pl_upper_y
        ldx  #<($0901)                       ; AA21 A2 01                8B08 LDD #$0901
        stx  rB                              ; AA23 86 00
        lda  #>($0901)                       ; AA25 A9 09
        ldy  #72                             ; AA27 A0 48                8B0B STA <<-8,X
        sta  (rRX),y                         ; AA29 91 01
        ldx  rB                              ; AA2B A6 00                8B0D STB pl_upper_code
        stx  pl_upper_code                   ; AA2D 8E 28 31
        lda  #$04                            ; AA30 A9 04                8B10 LDA #$04
        sta  item_code                       ; AA32 8D 68 31             8B12 STA item_code
loc_AA35:
        ldy  #85                             ; AA35 A0 55                8B15 LDA <<5,X
        lda  (rRX),y                         ; AA37 B1 01
        bne  itm_jump_attack                 ; AA39 D0 01                8B17 BNE itm_jump_attack
        rts                                  ; AA3B 60                   8B19 RTS

; ---- weapon swing while airborne (timer $19), one per jump.
itm_jump_attack:
        ldy  #82                             ; AA3C A0 52                8B1A LDA <<2,X
        lda  (rRX),y                         ; AA3E B1 01
        beq  loc_AA45                        ; AA40 F0 03                8B1C LBNE loc_8C33
        jmp  loc_ABE4                        ; AA42 4C E4 AB
loc_AA45:
        ldy  #89                             ; AA45 A0 59                8B20 LDA <<9,X
        lda  (rRX),y                         ; AA47 B1 01
        bne  loc_AA54                        ; AA49 D0 09                8B22 BNE loc_8B2B
        lda  #$19                            ; AA4B A9 19                8B24 LDA #$19
        ldy  #89                             ; AA4D A0 59                8B26 STA <<9,X
        sta  (rRX),y                         ; AA4F 91 01
        jsr  snd_sfx_0e                      ; AA51 20 24 F9             8B28 JSR snd_sfx_0e   ; swing sound
loc_AA54:
        ldy  #89                             ; AA54 A0 59                8B2B DEC <<9,X
        lda  (rRX),y                         ; AA56 B1 01
        dec  a                               ; AA58 3A
        sta  (rRX),y                         ; AA59 91 01
        ldy  #89                             ; AA5B A0 59                8B2D LDA <<9,X
        lda  (rRX),y                         ; AA5D B1 01
        cmp  #$16                            ; AA5F C9 16                8B2F CMPA #$16
        bcc  loc_AAAE                        ; AA61 90 4B                8B31 BLS loc_8B66
        beq  loc_AAAE                        ; AA63 F0 49
        ldy  #70                             ; AA65 A0 46                8B33 LDA <<-$0A,X
        lda  (rRX),y                         ; AA67 B1 01
        clc                                  ; AA69 18                   8B35 ADDA #$10
        adc  #$10                            ; AA6A 69 10
        sta  pl_upper_y                      ; AA6C 8D 26 31             8B37 STA pl_upper_y
        sta  item_y                          ; AA6F 8D 66 31             8B3A STA item_y
        ldx  #<($0A02)                       ; AA72 A2 02                8B3D LDD #$0A02
        stx  rB                              ; AA74 86 00
        lda  #>($0A02)                       ; AA76 A9 0A
        ldy  #72                             ; AA78 A0 48                8B40 STA <<-8,X
        sta  (rRX),y                         ; AA7A 91 01
        ldx  rB                              ; AA7C A6 00                8B42 STB pl_upper_code
        stx  pl_upper_code                   ; AA7E 8E 28 31
        lda  #$04                            ; AA81 A9 04                8B45 LDA #$04
        sta  item_code                       ; AA83 8D 68 31             8B47 STA item_code
        lda  #$02                            ; AA86 A9 02                8B4A LDA #$02
        sta  attack_source                   ; AA88 8D 55 31             8B4C STA attack_source
        jsr  attack_test_foot                ; AA8B 20 8B 8A             8B4F JSR attack_test_foot   ; hit test with the item sprite
        ldy  #68                             ; AA8E A0 44                8B52 LDA <<-$0C,X
        lda  (rRX),y                         ; AA90 B1 01
        ldy  #77                             ; AA92 A0 4D                8B54 LDB <<-3,X
        tax                                  ; AA94 AA
        lda  (rRX),y                         ; AA95 B1 01
        sta  rB                              ; AA97 85 00
        sax                                  ; AA99 22
        bne  loc_AAA5                        ; AA9A D0 09                8B56 BNE loc_8B5F
        clc                                  ; AA9C 18                   8B58 ADDA #$10
        adc  #$10                            ; AA9D 69 10
        sta  item_x                          ; AA9F 8D 64 31             8B5A STA item_x
        jmp  loc_AB52                        ; AAA2 4C 52 AB             8B5D BRA loc_8BD7
loc_AAA5:
        sec                                  ; AAA5 38                   8B5F SUBA #$10
        sbc  #$10                            ; AAA6 E9 10
        sta  item_x                          ; AAA8 8D 64 31             8B61 STA item_x
        jmp  loc_AB52                        ; AAAB 4C 52 AB             8B64 BRA loc_8BD7
loc_AAAE:
        ldy  #89                             ; AAAE A0 59                8B66 LDA <<9,X
        lda  (rRX),y                         ; AAB0 B1 01
        cmp  #$13                            ; AAB2 C9 13                8B68 CMPA #$13
        bcc  loc_AAE3                        ; AAB4 90 2D                8B6A BLS loc_8B8B
        beq  loc_AAE3                        ; AAB6 F0 2B
        ldy  #68                             ; AAB8 A0 44                8B6C LDA <<-$0C,X
        lda  (rRX),y                         ; AABA B1 01
        sta  item_x                          ; AABC 8D 64 31             8B6E STA item_x
        ldy  #70                             ; AABF A0 46                8B71 LDA <<-$0A,X
        lda  (rRX),y                         ; AAC1 B1 01
        clc                                  ; AAC3 18                   8B73 ADDA #$20
        adc  #$20                            ; AAC4 69 20
        sta  item_y                          ; AAC6 8D 66 31             8B75 STA item_y
        ldx  #<($0A02)                       ; AAC9 A2 02                8B78 LDD #$0A02
        stx  rB                              ; AACB 86 00
        lda  #>($0A02)                       ; AACD A9 0A
        ldy  #72                             ; AACF A0 48                8B7B STA <<-8,X
        sta  (rRX),y                         ; AAD1 91 01
        ldx  rB                              ; AAD3 A6 00                8B7D STB pl_upper_code
        stx  pl_upper_code                   ; AAD5 8E 28 31
        lda  #$02                            ; AAD8 A9 02                8B80 LDA #$02
        sta  attack_source                   ; AADA 8D 55 31             8B82 STA attack_source
        jsr  attack_test_foot                ; AADD 20 8B 8A             8B85 JSR attack_test_foot
        jmp  loc_ABE4                        ; AAE0 4C E4 AB             8B88 JMP loc_8C33
loc_AAE3:
        ldy  #89                             ; AAE3 A0 59                8B8B LDA <<9,X
        lda  (rRX),y                         ; AAE5 B1 01
        cmp  #$10                            ; AAE7 C9 10                8B8D CMPA #$10
        bcc  loc_AB11                        ; AAE9 90 26                8B8F BLS loc_8BA9
        beq  loc_AB11                        ; AAEB F0 24
        ldx  #<($3435)                       ; AAED A2 35                8B91 LDD #$3435
        stx  rB                              ; AAEF 86 00
        lda  #>($3435)                       ; AAF1 A9 34
        ldy  #72                             ; AAF3 A0 48                8B94 STA <<-8,X
        sta  (rRX),y                         ; AAF5 91 01
        ldx  rB                              ; AAF7 A6 00                8B96 STB pl_upper_code
        stx  pl_upper_code                   ; AAF9 8E 28 31
        ldy  #70                             ; AAFC A0 46                8B99 LDA <<-$0A,X
        lda  (rRX),y                         ; AAFE B1 01
        sta  pl_upper_y                      ; AB00 8D 26 31             8B9B STA pl_upper_y
        clc                                  ; AB03 18                   8B9E ADDA #$10
        adc  #$10                            ; AB04 69 10
        sta  item_y                          ; AB06 8D 66 31             8BA0 STA item_y
        ldy  #77                             ; AB09 A0 4D                8BA3 LDA <<-3,X
        lda  (rRX),y                         ; AB0B B1 01
        bne  loc_AB42                        ; AB0D D0 33                8BA5 BNE loc_8BCB
        bra  loc_AB30                        ; AB0F 80 1F                8BA7 BRA loc_8BBD
loc_AB11:
        ldx  #<($3C3D)                       ; AB11 A2 3D                8BA9 LDD #$3C3D
        stx  rB                              ; AB13 86 00
        lda  #>($3C3D)                       ; AB15 A9 3C
        ldy  #72                             ; AB17 A0 48                8BAC STA <<-8,X
        sta  (rRX),y                         ; AB19 91 01
        ldx  rB                              ; AB1B A6 00                8BAE STB pl_upper_code
        stx  pl_upper_code                   ; AB1D 8E 28 31
        ldy  #70                             ; AB20 A0 46                8BB1 LDA <<-$0A,X
        lda  (rRX),y                         ; AB22 B1 01
        sta  pl_upper_y                      ; AB24 8D 26 31             8BB3 STA pl_upper_y
        sta  item_y                          ; AB27 8D 66 31             8BB6 STA item_y
        ldy  #77                             ; AB2A A0 4D                8BB9 LDA <<-3,X
        lda  (rRX),y                         ; AB2C B1 01
        bne  loc_AB42                        ; AB2E D0 12                8BBB BNE loc_8BCB
loc_AB30:
        ldy  #68                             ; AB30 A0 44                8BBD LDA <<-$0C,X
        lda  (rRX),y                         ; AB32 B1 01
        clc                                  ; AB34 18                   8BBF ADDA #$10
        adc  #$10                            ; AB35 69 10
        sta  pl_upper_x                      ; AB37 8D 24 31             8BC1 STA pl_upper_x
        clc                                  ; AB3A 18                   8BC4 ADDA #$10
        adc  #$10                            ; AB3B 69 10
        sta  item_x                          ; AB3D 8D 64 31             8BC6 STA item_x
        bra  loc_AB52                        ; AB40 80 10                8BC9 BRA loc_8BD7
loc_AB42:
        ldy  #68                             ; AB42 A0 44                8BCB LDA <<-$0C,X
        lda  (rRX),y                         ; AB44 B1 01
        sec                                  ; AB46 38                   8BCD SUBA #$10
        sbc  #$10                            ; AB47 E9 10
        sta  pl_upper_x                      ; AB49 8D 24 31             8BCF STA pl_upper_x
        sec                                  ; AB4C 38                   8BD2 SUBA #$10
        sbc  #$10                            ; AB4D E9 10
        sta  item_x                          ; AB4F 8D 64 31             8BD4 STA item_x
loc_AB52:
        lda  #$02                            ; AB52 A9 02                8BD7 LDA #$02
        sta  attack_source                   ; AB54 8D 55 31             8BD9 STA attack_source
        jsr  attack_test_foot                ; AB57 20 8B 8A             8BDC JSR attack_test_foot
        ldy  #89                             ; AB5A A0 59                8BDF LDA <<9,X
        lda  (rRX),y                         ; AB5C B1 01
        beq  loc_AB63                        ; AB5E F0 03                8BE1 BNE loc_8C33
        jmp  loc_ABE4                        ; AB60 4C E4 AB
loc_AB63:
        ldy  #85                             ; AB63 A0 55                8BE3 CLR <<5,X
        cla                                  ; AB65 62
        sta  (rRX),y                         ; AB66 91 01
        ldy  #70                             ; AB68 A0 46                8BE5 LDA <<-$0A,X
        lda  (rRX),y                         ; AB6A B1 01
        sta  item_y                          ; AB6C 8D 66 31             8BE7 STA item_y
        clc                                  ; AB6F 18                   8BEA ADDA #$10
        adc  #$10                            ; AB70 69 10
        sta  pl_upper_y                      ; AB72 8D 26 31             8BEC STA pl_upper_y
        ldy  #68                             ; AB75 A0 44                8BEF LDA <<-$0C,X
        lda  (rRX),y                         ; AB77 B1 01
        sta  pl_upper_x                      ; AB79 8D 24 31             8BF1 STA pl_upper_x
        ldy  #77                             ; AB7C A0 4D                8BF4 LDB <<-3,X
        tax                                  ; AB7E AA
        lda  (rRX),y                         ; AB7F B1 01
        sta  rB                              ; AB81 85 00
        sax                                  ; AB83 22
        bne  loc_AB93                        ; AB84 D0 0D                8BF6 BNE loc_8C04
        sec                                  ; AB86 38                   8BF8 SUBA #$10
        sbc  #$10                            ; AB87 E9 10
        sta  item_x                          ; AB89 8D 64 31             8BFA STA item_x
        lda  #$80                            ; AB8C A9 80                8BFD LDA #$80
        sta  item_attr                       ; AB8E 8D 69 31             8BFF STA item_attr
        bra  loc_AB9E                        ; AB91 80 0B                8C02 BRA loc_8C0E
loc_AB93:
        clc                                  ; AB93 18                   8C04 ADDA #$10
        adc  #$10                            ; AB94 69 10
        sta  item_x                          ; AB96 8D 64 31             8C06 STA item_x
        lda  #$00                            ; AB99 A9 00                8C09 LDA #$00
        sta  item_attr                       ; AB9B 8D 69 31             8C0B STA item_attr
loc_AB9E:
        lda  #$01                            ; AB9E A9 01                8C0E LDA #$01
        ldy  #82                             ; ABA0 A0 52                8C10 STA <<2,X
        sta  (rRX),y                         ; ABA2 91 01
        ldy  #83                             ; ABA4 A0 53                8C12 LDA <<3,X
        lda  (rRX),y                         ; ABA6 B1 01
        bne  loc_ABCE                        ; ABA8 D0 24                8C14 BNE loc_8C26
        ldx  #<($0901)                       ; ABAA A2 01                8C16 LDD #$0901
        stx  rB                              ; ABAC 86 00
        lda  #>($0901)                       ; ABAE A9 09
        ldy  #72                             ; ABB0 A0 48                8C19 STA <<-8,X
        sta  (rRX),y                         ; ABB2 91 01
        ldx  rB                              ; ABB4 A6 00                8C1B STB pl_upper_code
        stx  pl_upper_code                   ; ABB6 8E 28 31
        stz  rB                              ; ABB9 64 00                8C1E CLRB
        ldy  #90                             ; ABBB A0 5A                8C1F STB <<$0A,X
        lda  rB                              ; ABBD A5 00
        sta  (rRX),y                         ; ABBF 91 01
        ldy  #82                             ; ABC1 A0 52                8C21 STB <<2,X
        lda  rB                              ; ABC3 A5 00
        sta  (rRX),y                         ; ABC5 91 01
        ldy  #88                             ; ABC7 A0 58                8C23 STB <<8,X
        lda  rB                              ; ABC9 A5 00
        sta  (rRX),y                         ; ABCB 91 01
        rts                                  ; ABCD 60                   8C25 RTS
loc_ABCE:
        ldx  #<($0A02)                       ; ABCE A2 02                8C26 LDD #$0A02
        stx  rB                              ; ABD0 86 00
        lda  #>($0A02)                       ; ABD2 A9 0A
        ldy  #72                             ; ABD4 A0 48                8C29 STA <<-8,X
        sta  (rRX),y                         ; ABD6 91 01
        ldx  rB                              ; ABD8 A6 00                8C2B STB pl_upper_code
        stx  pl_upper_code                   ; ABDA 8E 28 31
        lda  #$04                            ; ABDD A9 04                8C2E LDA #$04
        ldx  rB                              ; ABDF A6 00                8C30 STB item_code
        stx  item_code                       ; ABE1 8E 68 31
loc_ABE4:
        rts                                  ; ABE4 60                   8C33 RTS

; ---- action 6 with item: swing (timer $0A); item type 1 is then thrown.
itm_swing:
        ldy  #90                             ; ABE5 A0 5A                8C34 LDA <<$0A,X
        lda  (rRX),y                         ; ABE7 B1 01
        bne  loc_AC1F                        ; ABE9 D0 34                8C36 BNE loc_8C5C
        ldx  #<($3F37)                       ; ABEB A2 37                8C38 LDD #$3F37
        stx  rB                              ; ABED 86 00
        lda  #>($3F37)                       ; ABEF A9 3F
        ldy  #72                             ; ABF1 A0 48                8C3B STA <<-8,X
        sta  (rRX),y                         ; ABF3 91 01
        ldx  rB                              ; ABF5 A6 00                8C3D STB pl_upper_code
        stx  pl_upper_code                   ; ABF7 8E 28 31
        lda  #$04                            ; ABFA A9 04                8C40 LDA #$04
        sta  item_code                       ; ABFC 8D 68 31             8C42 STA item_code
        lda  #$0A                            ; ABFF A9 0A                8C45 LDA #$0A
        ldy  #89                             ; AC01 A0 59                8C47 STA <<9,X
        sta  (rRX),y                         ; AC03 91 01
        lda  #$06                            ; AC05 A9 06                8C49 LDA #$06
        ldy  #90                             ; AC07 A0 5A                8C4B STA <<$0A,X
        sta  (rRX),y                         ; AC09 91 01
        ldy  #70                             ; AC0B A0 46                8C4D LDA <<-$0A,X
        lda  (rRX),y                         ; AC0D B1 01
        clc                                  ; AC0F 18                   8C4F ADDA #$10
        adc  #$10                            ; AC10 69 10
        sta  pl_upper_y                      ; AC12 8D 26 31             8C51 STA pl_upper_y
        ldy  #68                             ; AC15 A0 44                8C54 LDA <<-$0C,X
        lda  (rRX),y                         ; AC17 B1 01
        sta  pl_upper_x                      ; AC19 8D 24 31             8C56 STA pl_upper_x
        jsr  snd_sfx_0e                      ; AC1C 20 24 F9             8C59 JSR snd_sfx_0e
loc_AC1F:
        ldy  #89                             ; AC1F A0 59                8C5C DEC <<9,X
        lda  (rRX),y                         ; AC21 B1 01
        dec  a                               ; AC23 3A
        sta  (rRX),y                         ; AC24 91 01
        ldy  #89                             ; AC26 A0 59                8C5E LDA <<9,X
        lda  (rRX),y                         ; AC28 B1 01
        cmp  #$08                            ; AC2A C9 08                8C60 CMPA #$08
        bcc  loc_AC3B                        ; AC2C 90 0D                8C62 BLS loc_8C6F
        beq  loc_AC3B                        ; AC2E F0 0B
        lda  #$02                            ; AC30 A9 02                8C64 LDA #$02
        sta  attack_source                   ; AC32 8D 55 31             8C66 STA attack_source
        jsr  attack_test_foot                ; AC35 20 8B 8A             8C69 JSR attack_test_foot
        jmp  loc_ACCF                        ; AC38 4C CF AC             8C6C JMP loc_8CD5
loc_AC3B:
        ldy  #89                             ; AC3B A0 59                8C6F LDA <<9,X
        lda  (rRX),y                         ; AC3D B1 01
        cmp  #$05                            ; AC3F C9 05                8C71 CMPA #$05
        bcc  loc_AC6F                        ; AC41 90 2C                8C73 BLS loc_8C93
        beq  loc_AC6F                        ; AC43 F0 2A
        lda  #$02                            ; AC45 A9 02                8C75 LDA #$02
        sta  attack_source                   ; AC47 8D 55 31             8C77 STA attack_source
        jsr  attack_test_foot                ; AC4A 20 8B 8A             8C7A JSR attack_test_foot
        ldx  #<($3E36)                       ; AC4D A2 36                8C7D LDD #$3E36
        stx  rB                              ; AC4F 86 00
        lda  #>($3E36)                       ; AC51 A9 3E
        ldy  #72                             ; AC53 A0 48                8C80 STA <<-8,X
        sta  (rRX),y                         ; AC55 91 01
        ldx  rB                              ; AC57 A6 00                8C82 STB pl_upper_code
        stx  pl_upper_code                   ; AC59 8E 28 31
        ldy  #68                             ; AC5C A0 44                8C85 LDA <<-$0C,X
        lda  (rRX),y                         ; AC5E B1 01
        sta  item_x                          ; AC60 8D 64 31             8C87 STA item_x
        ldy  #70                             ; AC63 A0 46                8C8A LDA <<-$0A,X
        lda  (rRX),y                         ; AC65 B1 01
        clc                                  ; AC67 18                   8C8C ADDA #$04
        adc  #$04                            ; AC68 69 04
        sta  item_y                          ; AC6A 8D 66 31             8C8E STA item_y
        bra  loc_ACCF                        ; AC6D 80 60                8C91 BRA loc_8CD5
loc_AC6F:
        ldx  #<($3E36)                       ; AC6F A2 36                8C93 LDD #$3E36
        stx  rB                              ; AC71 86 00
        lda  #>($3E36)                       ; AC73 A9 3E
        ldy  #72                             ; AC75 A0 48                8C96 STA <<-8,X
        sta  (rRX),y                         ; AC77 91 01
        ldx  rB                              ; AC79 A6 00                8C98 STB pl_upper_code
        stx  pl_upper_code                   ; AC7B 8E 28 31
        ldy  #70                             ; AC7E A0 46                8C9B LDA <<-$0A,X
        lda  (rRX),y                         ; AC80 B1 01
        clc                                  ; AC82 18                   8C9D ADDA #$08
        adc  #$08                            ; AC83 69 08
        sta  item_y                          ; AC85 8D 66 31             8C9F STA item_y
        ldy  #68                             ; AC88 A0 44                8CA2 LDA <<-$0C,X
        lda  (rRX),y                         ; AC8A B1 01
        ldy  #77                             ; AC8C A0 4D                8CA4 LDB <<-3,X
        tax                                  ; AC8E AA
        lda  (rRX),y                         ; AC8F B1 01
        sta  rB                              ; AC91 85 00
        sax                                  ; AC93 22
        bne  loc_AC9E                        ; AC94 D0 08                8CA6 BNE loc_8CAF
        clc                                  ; AC96 18                   8CA8 ADDA #$10
        adc  #$10                            ; AC97 69 10
        sta  item_x                          ; AC99 8D 64 31             8CAA STA item_x
        bra  loc_ACA4                        ; AC9C 80 06                8CAD BRA loc_8CB4
loc_AC9E:
        sec                                  ; AC9E 38                   8CAF SUBA #$10
        sbc  #$10                            ; AC9F E9 10
        sta  item_x                          ; ACA1 8D 64 31             8CB1 STA item_x
loc_ACA4:
        stz  tmp_51                          ; ACA4 9C 51 2A             8CB4 CLR <tmp_51
        lda  #$02                            ; ACA7 A9 02                8CB6 LDA #$02
        sta  attack_source                   ; ACA9 8D 55 31             8CB8 STA attack_source
        jsr  attack_test_foot                ; ACAC 20 8B 8A             8CBB JSR attack_test_foot
        lda  item_type                       ; ACAF AD 75 31             8CBE LDA item_type
        cmp  #$01                            ; ACB2 C9 01                8CC1 CMPA #$01
        bne  loc_ACCF                        ; ACB4 D0 19                8CC3 BNE loc_8CD5
        ldy  #66                             ; ACB6 A0 42                8CC5 CLR <<-$0E,X   ; throw: item leaves the player's hand
        cla                                  ; ACB8 62
        sta  (rRX),y                         ; ACB9 91 01
        ldy  #89                             ; ACBB A0 59                8CC7 CLR <<9,X
        cla                                  ; ACBD 62
        sta  (rRX),y                         ; ACBE 91 01
        ldy  #90                             ; ACC0 A0 5A                8CC9 CLR <<$0A,X
        cla                                  ; ACC2 62
        sta  (rRX),y                         ; ACC3 91 01
        lda  #$01                            ; ACC5 A9 01                8CCB LDA #$01
        sta  item_mode                       ; ACC7 8D 63 31             8CCD STA item_mode   ; thrown
        lda  #$05                            ; ACCA A9 05                8CD0 LDA #$05
        sta  item_phase                      ; ACCC 8D 0F 31             8CD2 STA item_phase   ; item_phase 5
loc_ACCF:
        rts                                  ; ACCF 60                   8CD5 RTS

; ---- tumbling loses the carried item (item_phase 3), then continues as act_tumble.
itm_tumble:
        ldy  #66                             ; ACD0 A0 42                8CD6 CLR <<-$0E,X
        cla                                  ; ACD2 62
        sta  (rRX),y                         ; ACD3 91 01
        lda  #$03                            ; ACD5 A9 03                8CD8 LDA #$03
        ldy  #79                             ; ACD7 A0 4F                8CDA STA <<-1,X
        sta  (rRX),y                         ; ACD9 91 01
        jmp  act_tumble                      ; ACDB 4C 7D 9E             8CDC JMP act_tumble

; ---- unreferenced item-carrying variant of act_tumble (preceded by a JMP, no reference found).
itm_tumble_unused:
        ldy  #68                             ; ACDE A0 44                8CDF LDA <<-$0C,X
        lda  (rRX),y                         ; ACE0 B1 01
        sta  pl_upper_x                      ; ACE2 8D 24 31             8CE1 STA pl_upper_x
        ldy  #90                             ; ACE5 A0 5A                8CE4 LDA <<$0A,X
        lda  (rRX),y                         ; ACE7 B1 01
        beq  loc_ACEE                        ; ACE9 F0 03                8CE6 LBNE itm_tumble_wait
        jmp  itm_tumble_wait                 ; ACEB 4C 1F AE
loc_ACEE:
        lda  #$01                            ; ACEE A9 01                8CEA LDA #$01
        ldy  #83                             ; ACF0 A0 53                8CEC STA <<3,X
        sta  (rRX),y                         ; ACF2 91 01
        sta  contact_lock                    ; ACF4 8D 32 30             8CEE STA contact_lock
        lda  #$30                            ; ACF7 A9 30                8CF1 LDA #$30
        ldy  #89                             ; ACF9 A0 59                8CF3 STA <<9,X
        sta  (rRX),y                         ; ACFB 91 01
        ldy  #68                             ; ACFD A0 44                8CF5 LDA <<-$0C,X
        lda  (rRX),y                         ; ACFF B1 01
        sec                                  ; AD01 38                   8CF7 SUBA #$10
        sbc  #$10                            ; AD02 E9 10
        sta  item_x                          ; AD04 8D 64 31             8CF9 STA item_x
        lda  #$80                            ; AD07 A9 80                8CFC LDA #$80
        sta  item_attr                       ; AD09 8D 69 31             8CFE STA item_attr
        lda  pl_x                            ; AD0C AD 04 31             8D01 LDA pl_x
        clc                                  ; AD0F 18                   8D04 ADDA #$05
        adc  #$05                            ; AD10 69 05
        sta  pl_upper_x                      ; AD12 8D 24 31             8D06 STA pl_upper_x
        lda  pl_x                            ; AD15 AD 04 31             8D09 LDA pl_x
        sec                                  ; AD18 38                   8D0C SUBA #$05
        sbc  #$05                            ; AD19 E9 05
        sta  pl_limb_x                       ; AD1B 8D 44 31             8D0E STA pl_limb_x
        lda  pl_upper_y                      ; AD1E AD 26 31             8D11 LDA pl_upper_y
        sec                                  ; AD21 38                   8D14 SUBA #$04
        sbc  #$04                            ; AD22 E9 04
        sta  pl_limb_y                       ; AD24 8D 46 31             8D16 STA pl_limb_y
        lda  #$80                            ; AD27 A9 80                8D19 LDA #$80
        sta  pl_body_attr                    ; AD29 8D 09 31             8D1B STA pl_body_attr
        sta  pl_upper_attr                   ; AD2C 8D 29 31             8D1E STA pl_upper_attr
        sta  pl_limb_attr                    ; AD2F 8D 49 31             8D21 STA pl_limb_attr
        ldx  #<(player_anim_tbl-80)          ; AD32 A2 79                8D24 LDU #player_anim_tbl
        stx  rRU                             ; AD34 86 05
        ldx  #>(player_anim_tbl-80)          ; AD36 A2 CF
        stx  rRU+1                           ; AD38 86 06
        ldx  #$05                            ; AD3A A2 05                8D27 LDB #$05
        stx  rB                              ; AD3C 86 00
        ldy  #77                             ; AD3E A0 4D                8D29 LDA <<-3,X
        lda  (rRX),y                         ; AD40 B1 01
        beq  loc_AD74                        ; AD42 F0 30                8D2B BEQ loc_8D56
        ldy  #68                             ; AD44 A0 44                8D2D LDA <<-$0C,X
        lda  (rRX),y                         ; AD46 B1 01
        clc                                  ; AD48 18                   8D2F ADDA #$10
        adc  #$10                            ; AD49 69 10
        sta  item_x                          ; AD4B 8D 64 31             8D31 STA item_x
        lda  #$00                            ; AD4E A9 00                8D34 LDA #$00
        sta  item_attr                       ; AD50 8D 69 31             8D36 STA item_attr
        lda  pl_x                            ; AD53 AD 04 31             8D39 LDA pl_x
        sec                                  ; AD56 38                   8D3C SUBA #$05
        sbc  #$05                            ; AD57 E9 05
        sta  pl_upper_x                      ; AD59 8D 24 31             8D3E STA pl_upper_x
        lda  pl_x                            ; AD5C AD 04 31             8D41 LDA pl_x
        clc                                  ; AD5F 18                   8D44 ADDA #$05
        adc  #$05                            ; AD60 69 05
        sta  pl_limb_x                       ; AD62 8D 44 31             8D46 STA pl_limb_x
        lda  #$00                            ; AD65 A9 00                8D49 LDA #$00
        sta  pl_body_attr                    ; AD67 8D 09 31             8D4B STA pl_body_attr
        sta  pl_upper_attr                   ; AD6A 8D 29 31             8D4E STA pl_upper_attr
        sta  pl_limb_attr                    ; AD6D 8D 49 31             8D51 STA pl_limb_attr
        ldx  #$06                            ; AD70 A2 06                8D54 LDB #$06
        stx  rB                              ; AD72 86 00
loc_AD74:
        ldx  #<(spr3140_ix-80)               ; AD74 A2 00                8D56 LDX #spr3140_ix
        stx  rRX                             ; AD76 86 01
        ldx  #>(spr3140_ix-80)               ; AD78 A2 31
        stx  rRX+1                           ; AD7A 86 02
        jsr  start_anim_1sprite              ; AD7C 20 AD FC             8D59 JSR start_anim_1sprite
        ldx  #<(pl_dead-80)                  ; AD7F A2 C0                8D5C LDX #pl_dead
        stx  rRX                             ; AD81 86 01
        ldx  #>(pl_dead-80)                  ; AD83 A2 30
        stx  rRX+1                           ; AD85 86 02
        jsr  snd_sfx_03                      ; AD87 20 CC F8             8D5F JSR snd_sfx_03
        ldy  #82                             ; AD8A A0 52                8D62 INC <<2,X
        lda  (rRX),y                         ; AD8C B1 01
        inc  a                               ; AD8E 1A
        sta  (rRX),y                         ; AD8F 91 01
        lda  #$08                            ; AD91 A9 08                8D64 LDA #$08
        ldy  #90                             ; AD93 A0 5A                8D66 STA <<$0A,X
        sta  (rRX),y                         ; AD95 91 01
        jmp  itm_tumble_anim                 ; AD97 4C 35 AE             8D68 BRA itm_tumble_anim
itm_fall:
        ldy  #90                             ; AD9A A0 5A                8D6A LDA <<$0A,X
        lda  (rRX),y                         ; AD9C B1 01
        beq  loc_ADA3                        ; AD9E F0 03                8D6C BNE itm_fall_move
        jmp  itm_fall_move                   ; ADA0 4C 67 AE
loc_ADA3:
        stz  rB                              ; ADA3 64 00                8D6E LDD #$0100
        lda  #>($0100)                       ; ADA5 A9 01
        ldy  #92                             ; ADA7 A0 5C                8D71 STD <<$0C,X
        sta  (rRX),y                         ; ADA9 91 01
        iny                                  ; ADAB C8
        lda  rB                              ; ADAC A5 00
        sta  (rRX),y                         ; ADAE 91 01
itm_fall_start:
        stz  pl_limb_on                      ; ADB0 9C 40 31             8D73 CLR pl_limb_on
        ldy  #68                             ; ADB3 A0 44                8D76 LDA <<-$0C,X
        lda  (rRX),y                         ; ADB5 B1 01
        sta  item_x                          ; ADB7 8D 64 31             8D78 STA item_x
        sta  pl_upper_x                      ; ADBA 8D 24 31             8D7B STA pl_upper_x
        ldy  #70                             ; ADBD A0 46                8D7E LDA <<-$0A,X
        lda  (rRX),y                         ; ADBF B1 01
        clc                                  ; ADC1 18                   8D80 ADDA #$10
        adc  #$10                            ; ADC2 69 10
        sta  item_y                          ; ADC4 8D 66 31             8D82 STA item_y
        ldx  #<($0480)                       ; ADC7 A2 80                8D85 LDD #$0480
        stx  rB                              ; ADC9 86 00
        lda  #>($0480)                       ; ADCB A9 04
        sta  item_code                       ; ADCD 8D 68 31             8D88 STD item_code
        ldx  rB                              ; ADD0 A6 00
        stx  item_code+1                     ; ADD2 8E 69 31
        ldx  #<(player_anim_tbl-80)          ; ADD5 A2 79                8D8B LDU #player_anim_tbl
        stx  rRU                             ; ADD7 86 05
        ldx  #>(player_anim_tbl-80)          ; ADD9 A2 CF
        stx  rRU+1                           ; ADDB 86 06
        lda  boss_state                      ; ADDD AD A1 32             8D8E LDA boss_state
        cmp  #$09                            ; ADE0 C9 09                8D91 CMPA #$09
        beq  loc_ADEA                        ; ADE2 F0 06                8D93 BEQ loc_8D99
        ldx  #$04                            ; ADE4 A2 04                8D95 LDB #$04
        stx  rB                              ; ADE6 86 00
        bra  loc_ADEE                        ; ADE8 80 04                8D97 BRA loc_8D9B
loc_ADEA:
        ldx  #$0D                            ; ADEA A2 0D                8D99 LDB #$0D
        stx  rB                              ; ADEC 86 00
loc_ADEE:
        jsr  start_anim_2sprite              ; ADEE 20 E9 FA             8D9B JSR start_anim_2sprite
        lda  #$09                            ; ADF1 A9 09                8D9E LDA #$09
        ldy  #90                             ; ADF3 A0 5A                8DA0 STA <<$0A,X
        sta  (rRX),y                         ; ADF5 91 01
        bra  itm_fall_move                   ; ADF7 80 6E                8DA2 BRA itm_fall_move
itm_fall_landed:
        ldy  #90                             ; ADF9 A0 5A                8DA4 LDA <<$0A,X
        lda  (rRX),y                         ; ADFB B1 01
        bne  itm_tumble_wait                 ; ADFD D0 20                8DA6 BNE itm_tumble_wait
        lda  #$20                            ; ADFF A9 20                8DA8 LDA #$20
        ldy  #89                             ; AE01 A0 59                8DAA STA <<9,X
        sta  (rRX),y                         ; AE03 91 01
        jsr  snd_sfx_05                      ; AE05 20 A0 F8             8DAC JSR snd_sfx_05
        ldy  #82                             ; AE08 A0 52                8DAF INC <<2,X
        lda  (rRX),y                         ; AE0A B1 01
        inc  a                               ; AE0C 1A
        sta  (rRX),y                         ; AE0D 91 01
        lda  #$08                            ; AE0F A9 08                8DB1 LDA #$08
        ldy  #90                             ; AE11 A0 5A                8DB3 STA <<$0A,X
        sta  (rRX),y                         ; AE13 91 01
        ldy  #65                             ; AE15 A0 41                8DB5 INC <<-$0F,X   ; landing damage
        lda  (rRX),y                         ; AE17 B1 01
        inc  a                               ; AE19 1A
        sta  (rRX),y                         ; AE1A 91 01
        jsr  damage_popup                    ; AE1C 20 07 8E             8DB7 JSR damage_popup
itm_tumble_wait:
        ldy  #65                             ; AE1F A0 41                8DBA LDA <<-$0F,X
        lda  (rRX),y                         ; AE21 B1 01
        cmp  #$04                            ; AE23 C9 04                8DBC CMPA #$04
        bne  itm_tumble_anim                 ; AE25 D0 0E                8DBE BNE itm_tumble_anim
        lda  #$01                            ; AE27 A9 01                8DC0 LDA #$01
        ldy  #80                             ; AE29 A0 50                8DC2 STA ,X
        sta  (rRX),y                         ; AE2B 91 01
        ldy  #90                             ; AE2D A0 5A                8DC4 CLR <<$0A,X
        cla                                  ; AE2F 62
        sta  (rRX),y                         ; AE30 91 01
        jmp  player_die_item                 ; AE32 4C 7D B1             8DC6 JMP player_die_item
itm_tumble_anim:
        ldx  #<(spr3140_ix-80)               ; AE35 A2 00                8DC9 LDX #spr3140_ix
        stx  rRX                             ; AE37 86 01
        ldx  #>(spr3140_ix-80)               ; AE39 A2 31
        stx  rRX+1                           ; AE3B 86 02
        jsr  step_anim_1sprite               ; AE3D 20 CC FC             8DCC JSR step_anim_1sprite
        ldx  #<(pl_dead-80)                  ; AE40 A2 C0                8DCF LDX #pl_dead
        stx  rRX                             ; AE42 86 01
        ldx  #>(pl_dead-80)                  ; AE44 A2 30
        stx  rRX+1                           ; AE46 86 02
        ldy  #89                             ; AE48 A0 59                8DD2 DEC <<9,X
        lda  (rRX),y                         ; AE4A B1 01
        dec  a                               ; AE4C 3A
        sta  (rRX),y                         ; AE4D 91 01
        beq  loc_AE54                        ; AE4F F0 03                8DD4 LBNE loc_8E60
        jmp  loc_AF96                        ; AE51 4C 96 AF
loc_AE54:
        ldy  #82                             ; AE54 A0 52                8DD8 LDA <<2,X
        lda  (rRX),y                         ; AE56 B1 01
        cmp  #$02                            ; AE58 C9 02                8DDA CMPA #$02
        bne  loc_AE5F                        ; AE5A D0 03                8DDC BEQ itm_tumble_recovered
        jmp  itm_tumble_recovered            ; AE5C 4C F9 AE
loc_AE5F:
        ldy  #90                             ; AE5F A0 5A                8DDE CLR <<$0A,X
        cla                                  ; AE61 62
        sta  (rRX),y                         ; AE62 91 01
        jmp  itm_fall                        ; AE64 4C 9A AD             8DE0 BRA itm_fall
itm_fall_move:
        lda  #$01                            ; AE67 A9 01                8DE2 LDA #$01
        ldy  #83                             ; AE69 A0 53                8DE4 STA <<3,X
        sta  (rRX),y                         ; AE6B 91 01
        ldy  #71                             ; AE6D A0 47                8DE6 LDD <<-$0A,X
        lda  (rRX),y                         ; AE6F B1 01
        sta  rB                              ; AE71 85 00
        dey                                  ; AE73 88
        lda  (rRX),y                         ; AE74 B1 01
        ldy  #93                             ; AE76 A0 5D                8DE8 ADDD <<$0C,X
        tax                                  ; AE78 AA
        clc                                  ; AE79 18
        lda  rB                              ; AE7A A5 00
        adc  (rRX),y                         ; AE7C 71 01
        sta  rB                              ; AE7E 85 00
        txa                                  ; AE80 8A
        dey                                  ; AE81 88
        adc  (rRX),y                         ; AE82 71 01
        ldy  #70                             ; AE84 A0 46                8DEA STD <<-$0A,X
        sta  (rRX),y                         ; AE86 91 01
        iny                                  ; AE88 C8
        tax                                  ; AE89 AA
        lda  rB                              ; AE8A A5 00
        sta  (rRX),y                         ; AE8C 91 01
        sax                                  ; AE8E 22
        tax                                  ; AE8F AA                   8DEC ADDD #$1000
        clc                                  ; AE90 18
        lda  rB                              ; AE91 A5 00
        adc  #<($1000)                       ; AE93 69 00
        sta  rB                              ; AE95 85 00
        txa                                  ; AE97 8A
        adc  #>($1000)                       ; AE98 69 10
        sta  pl_upper_y                      ; AE9A 8D 26 31             8DEF STD pl_upper_y
        ldx  rB                              ; AE9D A6 00
        stx  pl_upper_y+1                    ; AE9F 8E 27 31
        sta  item_y                          ; AEA2 8D 66 31             8DF2 STD item_y
        ldx  rB                              ; AEA5 A6 00
        stx  item_y+1                        ; AEA7 8E 67 31
        ldy  #93                             ; AEAA A0 5D                8DF5 LDD <<$0C,X
        lda  (rRX),y                         ; AEAC B1 01
        sta  rB                              ; AEAE 85 00
        dey                                  ; AEB0 88
        lda  (rRX),y                         ; AEB1 B1 01
        tax                                  ; AEB3 AA                   8DF7 SUBD #$0030
        sec                                  ; AEB4 38
        lda  rB                              ; AEB5 A5 00
        sbc  #<($0030)                       ; AEB7 E9 30
        sta  rB                              ; AEB9 85 00
        txa                                  ; AEBB 8A
        sbc  #>($0030)                       ; AEBC E9 00
        ldy  #92                             ; AEBE A0 5C                8DFA STD <<$0C,X
        sta  (rRX),y                         ; AEC0 91 01
        iny                                  ; AEC2 C8
        lda  rB                              ; AEC3 A5 00
        sta  (rRX),y                         ; AEC5 91 01
        jsr  find_floor_for_object           ; AEC7 20 7A BF             8DFC JSR find_floor_for_object
        bcc  loc_AEF5                        ; AECA 90 29                8DFF BCC loc_8E17
        ldy  #91                             ; AECC A0 5B                8E01 LDB <<$0B,X
        tax                                  ; AECE AA
        lda  (rRX),y                         ; AECF B1 01
        sta  rB                              ; AED1 85 00
        sax                                  ; AED3 22
        ldx  rB                              ; AED4 A6 00                8E03 STB ,-S
        phx                                  ; AED6 DA
        plx                                  ; AED7 FA                   8E05 CMPA ,S+
        stx  rT                              ; AED8 86 09
        cmp  rT                              ; AEDA C5 09
        beq  loc_AEE0                        ; AEDC F0 02                8E07 BHI loc_8E17
        bcs  loc_AEF5                        ; AEDE B0 15
loc_AEE0:
        ldy  #70                             ; AEE0 A0 46                8E09 STA <<-$0A,X
        sta  (rRX),y                         ; AEE2 91 01
        clc                                  ; AEE4 18                   8E0B ADDA #$10
        adc  #$10                            ; AEE5 69 10
        sta  pl_upper_y                      ; AEE7 8D 26 31             8E0D STA pl_upper_y
        sta  item_y                          ; AEEA 8D 66 31             8E10 STA item_y
        ldy  #90                             ; AEED A0 5A                8E13 CLR <<$0A,X
        cla                                  ; AEEF 62
        sta  (rRX),y                         ; AEF0 91 01
        jmp  itm_fall_landed                 ; AEF2 4C F9 AD             8E15 BRA itm_fall_landed
loc_AEF5:
        jsr  step_anim_2sprite               ; AEF5 20 0C FB             8E17 JSR step_anim_2sprite
        rts                                  ; AEF8 60                   8E1A RTS
itm_tumble_recovered:
        ldy  #68                             ; AEF9 A0 44                8E1B LDA <<-$0C,X
        lda  (rRX),y                         ; AEFB B1 01
        ldx  #<($0980-80)                    ; AEFD A2 30                8E1D LDY #$0980
        stx  rRY                             ; AEFF 86 03
        ldx  #>($0980-80)                    ; AF01 A2 09
        stx  rRY+1                           ; AF03 86 04
        ldx  #<($0180-80)                    ; AF05 A2 30                8E21 LDU #$0180
        stx  rRU                             ; AF07 86 05
        ldx  #>($0180-80)                    ; AF09 A2 01
        stx  rRU+1                           ; AF0B 86 06
        ldy  #77                             ; AF0D A0 4D                8E24 LDB <<-3,X
        tax                                  ; AF0F AA
        lda  (rRX),y                         ; AF10 B1 01
        sta  rB                              ; AF12 85 00
        sax                                  ; AF14 22
        beq  loc_AF2C                        ; AF15 F0 15                8E26 BEQ loc_8E33
        clc                                  ; AF17 18                   8E28 ADDA #$10
        adc  #$10                            ; AF18 69 10
        ldx  #<($0900-80)                    ; AF1A A2 B0                8E2A LDY #$0900
        stx  rRY                             ; AF1C 86 03
        ldx  #>($0900-80)                    ; AF1E A2 08
        stx  rRY+1                           ; AF20 86 04
        ldx  #<($0100-80)                    ; AF22 A2 B0                8E2E LDU #$0100
        stx  rRU                             ; AF24 86 05
        ldx  #>($0100-80)                    ; AF26 A2 00
        stx  rRU+1                           ; AF28 86 06
        bra  loc_AF2F                        ; AF2A 80 03                8E31 BRA loc_8E35
loc_AF2C:
        sec                                  ; AF2C 38                   8E33 SUBA #$10
        sbc  #$10                            ; AF2D E9 10
loc_AF2F:
        sta  item_x                          ; AF2F 8D 64 31             8E35 STA item_x
        ldy  #86                             ; AF32 A0 56                8E38 STA <<6,X
        sta  (rRX),y                         ; AF34 91 01
        ldy  #73                             ; AF36 A0 49                8E3A STY <<-8,X
        clc                                  ; AF38 18
        lda  rRY                             ; AF39 A5 03
        adc  #80                             ; AF3B 69 50
        sta  (rRX),y                         ; AF3D 91 01
        dey                                  ; AF3F 88
        lda  rRY+1                           ; AF40 A5 04
        adc  #0                              ; AF42 69 00
        sta  (rRX),y                         ; AF44 91 01
        clc                                  ; AF46 18                   8E3D STU pl_upper_code
        lda  rRU                             ; AF47 A5 05
        adc  #80                             ; AF49 69 50
        sta  pl_upper_code+1                 ; AF4B 8D 29 31
        lda  rRU+1                           ; AF4E A5 06
        adc  #0                              ; AF50 69 00
        sta  pl_upper_code                   ; AF52 8D 28 31
        ldy  #70                             ; AF55 A0 46                8E40 LDA <<-$0A,X
        lda  (rRX),y                         ; AF57 B1 01
        sta  item_y                          ; AF59 8D 66 31             8E42 STA item_y
        stz  rB                              ; AF5C 64 00                8E45 CLRB
        ldy  #90                             ; AF5E A0 5A                8E46 STB <<$0A,X
        lda  rB                              ; AF60 A5 00
        sta  (rRX),y                         ; AF62 91 01
        ldy  #82                             ; AF64 A0 52                8E48 STB <<2,X
        lda  rB                              ; AF66 A5 00
        sta  (rRX),y                         ; AF68 91 01
        ldy  #83                             ; AF6A A0 53                8E4A STB <<3,X
        lda  rB                              ; AF6C A5 00
        sta  (rRX),y                         ; AF6E 91 01
        ldy  #89                             ; AF70 A0 59                8E4C STB <<9,X
        lda  rB                              ; AF72 A5 00
        sta  (rRX),y                         ; AF74 91 01
        ldy  #84                             ; AF76 A0 54                8E4E STB <<4,X
        lda  rB                              ; AF78 A5 00
        sta  (rRX),y                         ; AF7A 91 01
        ldy  #85                             ; AF7C A0 55                8E50 STB <<5,X
        lda  rB                              ; AF7E A5 00
        sta  (rRX),y                         ; AF80 91 01
        ldx  rB                              ; AF82 A6 00                8E52 STB pl_hit_by_shot
        stx  pl_hit_by_shot                  ; AF84 8E 5D 31
        ldx  rB                              ; AF87 A6 00                8E55 STB pl_hit_event
        stx  pl_hit_event                    ; AF89 8E 32 31
        ldx  rB                              ; AF8C A6 00                8E58 STB cleared_3034
        stx  cleared_3034                    ; AF8E 8E 34 30
        lda  #$20                            ; AF91 A9 20                8E5B LDA #$20
        sta  pl_hit_grace                    ; AF93 8D 58 31             8E5D STA pl_hit_grace
loc_AF96:
        rts                                  ; AF96 60                   8E60 RTS

; ---- player_take_hit for a held item (item_mode 2 uses the normal path).
player_take_hit_item:
        lda  item_mode                       ; AF97 AD 63 31             8E61 LDA item_mode
        cmp  #$02                            ; AF9A C9 02                8E64 CMPA #$02
        bne  loc_AFA1                        ; AF9C D0 03                8E66 BNE loc_8E6B
        jmp  loc_A110                        ; AF9E 4C 10 A1             8E68 JMP loc_8644
loc_AFA1:
        ldx  #<(pl_dead-80)                  ; AFA1 A2 C0                8E6B LDX #pl_dead
        stx  rRX                             ; AFA3 86 01
        ldx  #>(pl_dead-80)                  ; AFA5 A2 30
        stx  rRX+1                           ; AFA7 86 02
        lda  pl_hit_by_shot                  ; AFA9 AD 5D 31             8E6E LDA pl_hit_by_shot
        beq  itm_take_hit_check              ; AFAC F0 1B                8E71 BEQ itm_take_hit_check
        jsr  snd_sfx_14                      ; AFAE 20 71 F9             8E73 JSR snd_sfx_14
        ldx  #<($0280)                       ; AFB1 A2 80                8E76 LDD #$0280
        stx  rB                              ; AFB3 86 00
        lda  #>($0280)                       ; AFB5 A9 02
        ldy  #92                             ; AFB7 A0 5C                8E79 STD <<$0C,X
        sta  (rRX),y                         ; AFB9 91 01
        iny                                  ; AFBB C8
        lda  rB                              ; AFBC A5 00
        sta  (rRX),y                         ; AFBE 91 01
        lda  #$01                            ; AFC0 A9 01                8E7B LDA #$01
        ldy  #82                             ; AFC2 A0 52                8E7D STA <<2,X
        sta  (rRX),y                         ; AFC4 91 01
        jmp  itm_fall_start                  ; AFC6 4C B0 AD             8E7F JMP itm_fall_start
itm_take_hit_check:
        ldy  #65                             ; AFC9 A0 41                8E82 LDA <<-$0F,X
        lda  (rRX),y                         ; AFCB B1 01
        cmp  #$03                            ; AFCD C9 03                8E84 CMPA #$03
        bne  loc_AFD4                        ; AFCF D0 03                8E86 LBEQ player_die_item
        jmp  player_die_item                 ; AFD1 4C 7D B1
loc_AFD4:
        ldy  #90                             ; AFD4 A0 5A                8E8A LDA <<$0A,X
        lda  (rRX),y                         ; AFD6 B1 01
        bne  itm_hit_stagger                 ; AFD8 D0 32                8E8C BNE itm_hit_stagger
        lda  #$10                            ; AFDA A9 10                8E8E LDA #$10
        ldy  #89                             ; AFDC A0 59                8E90 STA <<9,X
        sta  (rRX),y                         ; AFDE 91 01
        sta  item_on                         ; AFE0 8D 60 31             8E92 STA item_on
        stz  pl_limb_on                      ; AFE3 9C 40 31             8E95 CLR pl_limb_on
        ldx  #<($1F17)                       ; AFE6 A2 17                8E98 LDD #$1F17
        stx  rB                              ; AFE8 86 00
        lda  #>($1F17)                       ; AFEA A9 1F
        ldy  #72                             ; AFEC A0 48                8E9B STA <<-8,X
        sta  (rRX),y                         ; AFEE 91 01
        ldx  rB                              ; AFF0 A6 00                8E9D STB pl_upper_code
        stx  pl_upper_code                   ; AFF2 8E 28 31
        jsr  snd_sfx_0a                      ; AFF5 20 E2 F8             8EA0 JSR snd_sfx_0a
        ldy  #65                             ; AFF8 A0 41                8EA3 INC <<-$0F,X
        lda  (rRX),y                         ; AFFA B1 01
        inc  a                               ; AFFC 1A
        sta  (rRX),y                         ; AFFD 91 01
        lda  #$0A                            ; AFFF A9 0A                8EA5 LDA #$0A
        ldy  #90                             ; B001 A0 5A                8EA7 STA <<$0A,X
        sta  (rRX),y                         ; B003 91 01
        ldy  #83                             ; B005 A0 53                8EA9 STA <<3,X
        sta  (rRX),y                         ; B007 91 01
        jsr  damage_popup                    ; B009 20 07 8E             8EAB JSR damage_popup
itm_hit_stagger:
        ldy  #89                             ; B00C A0 59                8EAE LDA <<9,X
        lda  (rRX),y                         ; B00E B1 01
        cmp  #$08                            ; B010 C9 08                8EB0 CMPA #$08
        bcs  loc_B017                        ; B012 B0 03                8EB2 BCS itm_stagger_tick
        jmp  itm_stagger_tick                ; B014 4C FF B0
loc_B017:
        lda  hurry_active                    ; B017 AD 68 30             8EB4 LDA hurry_active
        bne  loc_B023                        ; B01A D0 07                8EB7 BNE loc_8EBE
        ldy  #68                             ; B01C A0 44                8EB9 LDA <<-$0C,X
        lda  (rRX),y                         ; B01E B1 01
        sta  spr33E0_x                       ; B020 8D E4 33             8EBB STA spr33E0_x
loc_B023:
        ldy  #81                             ; B023 A0 51                8EBE LDA <<1,X
        lda  (rRX),y                         ; B025 B1 01
        bne  itm_knock_left                  ; B027 D0 5C                8EC0 BNE itm_knock_left
itm_knock_right:
        cla                                  ; B029 62                   8EC2 CLRA
        ldy  #77                             ; B02A A0 4D                8EC3 STA <<-3,X
        sta  (rRX),y                         ; B02C 91 01
        ldy  #81                             ; B02E A0 51                8EC5 STA <<1,X
        sta  (rRX),y                         ; B030 91 01
        ldy  #69                             ; B032 A0 45                8EC7 LDD <<-$0C,X
        lda  (rRX),y                         ; B034 B1 01
        sta  rB                              ; B036 85 00
        dey                                  ; B038 88
        lda  (rRX),y                         ; B039 B1 01
        sta  camera_target_x                 ; B03B 8D D2 2A             8EC9 STA <camera_target_x
        cmp  #$E7                            ; B03E C9 E7                8ECB CMPA #$E7
        beq  loc_B044                        ; B040 F0 02                8ECD BHI itm_knock_left
        bcs  itm_knock_left                  ; B042 B0 41
loc_B044:
        tax                                  ; B044 AA                   8ECF ADDD #$0300
        clc                                  ; B045 18
        lda  rB                              ; B046 A5 00
        adc  #<($0300)                       ; B048 69 00
        sta  rB                              ; B04A 85 00
        txa                                  ; B04C 8A
        adc  #>($0300)                       ; B04D 69 03
        ldy  #68                             ; B04F A0 44                8ED2 STD <<-$0C,X
        sta  (rRX),y                         ; B051 91 01
        iny                                  ; B053 C8
        tax                                  ; B054 AA
        lda  rB                              ; B055 A5 00
        sta  (rRX),y                         ; B057 91 01
        sax                                  ; B059 22
        clc                                  ; B05A 18                   8ED4 ADDA #$08
        adc  #$08                            ; B05B 69 08
        sta  pl_upper_x                      ; B05D 8D 24 31             8ED6 STD pl_upper_x
        ldx  rB                              ; B060 A6 00
        stx  pl_upper_x+1                    ; B062 8E 25 31
        sec                                  ; B065 38                   8ED9 SUBA #$10
        sbc  #$10                            ; B066 E9 10
        sta  item_x                          ; B068 8D 64 31             8EDB STD item_x
        ldx  rB                              ; B06B A6 00
        stx  item_x+1                        ; B06D 8E 65 31
        ldy  #70                             ; B070 A0 46                8EDE LDA <<-$0A,X
        lda  (rRX),y                         ; B072 B1 01
        sta  item_y                          ; B074 8D 66 31             8EE0 STA item_y
        lda  #$80                            ; B077 A9 80                8EE3 LDA #$80
        ldy  #73                             ; B079 A0 49                8EE5 STA <<-7,X
        sta  (rRX),y                         ; B07B 91 01
        sta  pl_upper_attr                   ; B07D 8D 29 31             8EE7 STA pl_upper_attr
        sta  pl_limb_attr                    ; B080 8D 49 31             8EEA STA pl_limb_attr
        bra  loc_B0DD                        ; B083 80 58                8EED BRA loc_8F1A
itm_knock_left:
        lda  #$02                            ; B085 A9 02                8EEF LDA #$02
        ldy  #77                             ; B087 A0 4D                8EF1 STA <<-3,X
        sta  (rRX),y                         ; B089 91 01
        ldy  #81                             ; B08B A0 51                8EF3 STA <<1,X
        sta  (rRX),y                         ; B08D 91 01
        ldy  #69                             ; B08F A0 45                8EF5 LDD <<-$0C,X
        lda  (rRX),y                         ; B091 B1 01
        sta  rB                              ; B093 85 00
        dey                                  ; B095 88
        lda  (rRX),y                         ; B096 B1 01
        sta  camera_target_x                 ; B098 8D D2 2A             8EF7 STA <camera_target_x
        cmp  #$18                            ; B09B C9 18                8EF9 CMPA #$18
        bcc  itm_knock_right                 ; B09D 90 8A                8EFB BCS itm_knock_right
        tax                                  ; B09F AA                   8EFD SUBD #$0300
        sec                                  ; B0A0 38
        lda  rB                              ; B0A1 A5 00
        sbc  #<($0300)                       ; B0A3 E9 00
        sta  rB                              ; B0A5 85 00
        txa                                  ; B0A7 8A
        sbc  #>($0300)                       ; B0A8 E9 03
        ldy  #68                             ; B0AA A0 44                8F00 STD <<-$0C,X
        sta  (rRX),y                         ; B0AC 91 01
        iny                                  ; B0AE C8
        tax                                  ; B0AF AA
        lda  rB                              ; B0B0 A5 00
        sta  (rRX),y                         ; B0B2 91 01
        sax                                  ; B0B4 22
        sec                                  ; B0B5 38                   8F02 SUBA #$08
        sbc  #$08                            ; B0B6 E9 08
        sta  pl_upper_x                      ; B0B8 8D 24 31             8F04 STD pl_upper_x
        ldx  rB                              ; B0BB A6 00
        stx  pl_upper_x+1                    ; B0BD 8E 25 31
        sec                                  ; B0C0 38                   8F07 SUBA #$10
        sbc  #$10                            ; B0C1 E9 10
        sta  item_x                          ; B0C3 8D 64 31             8F09 STD item_x
        ldx  rB                              ; B0C6 A6 00
        stx  item_x+1                        ; B0C8 8E 65 31
        ldy  #70                             ; B0CB A0 46                8F0C LDA <<-$0A,X
        lda  (rRX),y                         ; B0CD B1 01
        sta  item_y                          ; B0CF 8D 66 31             8F0E STA item_y
        cla                                  ; B0D2 62                   8F11 CLRA
        ldy  #73                             ; B0D3 A0 49                8F12 STA <<-7,X
        sta  (rRX),y                         ; B0D5 91 01
        sta  pl_upper_attr                   ; B0D7 8D 29 31             8F14 STA pl_upper_attr
        sta  pl_limb_attr                    ; B0DA 8D 49 31             8F17 STA pl_limb_attr
loc_B0DD:
        jsr  find_floor_for_object           ; B0DD 20 7A BF             8F1A JSR find_floor_for_object
        bcs  itm_stagger_tick                ; B0E0 B0 1D                8F1D BCS itm_stagger_tick
        stz  rB                              ; B0E2 64 00                8F1F CLRB
        ldy  #90                             ; B0E4 A0 5A                8F20 STB <<$0A,X
        lda  rB                              ; B0E6 A5 00
        sta  (rRX),y                         ; B0E8 91 01
        ldy  #86                             ; B0EA A0 56                8F22 STB <<6,X
        lda  rB                              ; B0EC A5 00
        sta  (rRX),y                         ; B0EE 91 01
        ldy  #89                             ; B0F0 A0 59                8F24 STB <<9,X
        lda  rB                              ; B0F2 A5 00
        sta  (rRX),y                         ; B0F4 91 01
        ldy  #81                             ; B0F6 A0 51                8F26 STB <<1,X
        lda  rB                              ; B0F8 A5 00
        sta  (rRX),y                         ; B0FA 91 01
        jmp  itm_tumble                      ; B0FC 4C D0 AC             8F28 JMP itm_tumble
itm_stagger_tick:
        ldy  #89                             ; B0FF A0 59                8F2B DEC <<9,X
        lda  (rRX),y                         ; B101 B1 01
        dec  a                               ; B103 3A
        sta  (rRX),y                         ; B104 91 01
        ldy  #89                             ; B106 A0 59                8F2D LDA <<9,X
        lda  (rRX),y                         ; B108 B1 01
        cmp  #$08                            ; B10A C9 08                8F2F CMPA #$08
        beq  loc_B110                        ; B10C F0 02                8F31 BHI loc_8F77
        bcs  loc_B17C                        ; B10E B0 6C
loc_B110:
        lda  frame_count_lo                  ; B110 AD 20 2A             8F33 LDA <frame_count_lo
        and  #$04                            ; B113 29 04                8F35 ANDA #$04
        beq  loc_B127                        ; B115 F0 10                8F37 BEQ loc_8F44
        ldx  #$80                            ; B117 A2 80                8F39 LDB #$80
        stx  rB                              ; B119 86 00
        ldy  #68                             ; B11B A0 44                8F3B LDA <<-$0C,X
        lda  (rRX),y                         ; B11D B1 01
        clc                                  ; B11F 18                   8F3D ADDA #$08
        adc  #$08                            ; B120 69 08
        sta  pl_upper_x                      ; B122 8D 24 31             8F3F STA pl_upper_x
        bra  loc_B133                        ; B125 80 0C                8F42 BRA loc_8F4D
loc_B127:
        stz  rB                              ; B127 64 00                8F44 LDB #$00
        ldy  #68                             ; B129 A0 44                8F46 LDA <<-$0C,X
        lda  (rRX),y                         ; B12B B1 01
        sec                                  ; B12D 38                   8F48 SUBA #$08
        sbc  #$08                            ; B12E E9 08
        sta  pl_upper_x                      ; B130 8D 24 31             8F4A STA pl_upper_x
loc_B133:
        ldy  #73                             ; B133 A0 49                8F4D STB <<-7,X
        lda  rB                              ; B135 A5 00
        sta  (rRX),y                         ; B137 91 01
        ldx  rB                              ; B139 A6 00                8F4F STB pl_upper_attr
        stx  pl_upper_attr                   ; B13B 8E 29 31
        ldy  #89                             ; B13E A0 59                8F52 LDA <<9,X
        lda  (rRX),y                         ; B140 B1 01
        bne  loc_B17C                        ; B142 D0 38                8F54 BNE loc_8F77
        ldx  #<($0F07)                       ; B144 A2 07                8F56 LDD #$0F07
        stx  rB                              ; B146 86 00
        lda  #>($0F07)                       ; B148 A9 0F
        ldy  #72                             ; B14A A0 48                8F59 STA <<-8,X
        sta  (rRX),y                         ; B14C 91 01
        ldx  rB                              ; B14E A6 00                8F5B STB pl_upper_code
        stx  pl_upper_code                   ; B150 8E 28 31
        ldy  #68                             ; B153 A0 44                8F5E LDA <<-$0C,X
        lda  (rRX),y                         ; B155 B1 01
        sta  pl_upper_x                      ; B157 8D 24 31             8F60 STA pl_upper_x
        ldy  #86                             ; B15A A0 56                8F63 STA <<6,X
        sta  (rRX),y                         ; B15C 91 01
        cla                                  ; B15E 62                   8F65 CLRA
        ldy  #90                             ; B15F A0 5A                8F66 STA <<$0A,X
        sta  (rRX),y                         ; B161 91 01
        ldy  #89                             ; B163 A0 59                8F68 STA <<9,X
        sta  (rRX),y                         ; B165 91 01
        ldy  #83                             ; B167 A0 53                8F6A STA <<3,X
        sta  (rRX),y                         ; B169 91 01
        ldy  #81                             ; B16B A0 51                8F6C STA <<1,X
        sta  (rRX),y                         ; B16D 91 01
        ldy  #84                             ; B16F A0 54                8F6E STA <<4,X
        sta  (rRX),y                         ; B171 91 01
        ldy  #85                             ; B173 A0 55                8F70 STA <<5,X
        sta  (rRX),y                         ; B175 91 01
        lda  #$20                            ; B177 A9 20                8F72 LDA #$20
        sta  pl_hit_grace                    ; B179 8D 58 31             8F74 STA pl_hit_grace
loc_B17C:
        rts                                  ; B17C 60                   8F77 RTS
player_die_item:
        stz  rB                              ; B17D 64 00                8F78 LDD #$0100
        lda  #>($0100)                       ; B17F A9 01
        sta  round_end_flag                  ; B181 8D C2 2A             8F7B STA <round_end_flag
        lda  boss_round                      ; B184 AD 98 2A             8F7D LDA <boss_round
        cmp  #$02                            ; B187 C9 02                8F7F CMPA #$02
        bne  loc_B190                        ; B189 D0 05                8F81 BNE loc_8F85
        ldx  rB                              ; B18B A6 00                8F83 STB <boss_round
        stx  boss_round                      ; B18D 8E 98 2A
loc_B190:
        cla                                  ; B190 62                   8F85 CLRA
        sta  item_on                         ; B191 8D 60 31             8F86 STA item_on
        sta  contact_lock                    ; B194 8D 32 30             8F89 STA contact_lock
        rts                                  ; B197 60                   8F8C RTS
        jmp  player_take_hit_item            ; B198 4C 97 AF             8F8D JMP player_take_hit_item   ; unreachable (no reference found)
        bra  player_die_item                 ; B19B 80 E0                8F90 BRA player_die_item   ; unreachable (no reference found)
