; boss - banks 1-5 at $4000-$DFFF, starts at $4440
        .segment "GAME"

; ---- compact_enemy_slots: move live enemies into the first three slots
compact_enemy_slots:
        ldx  #<(spr31A0_on-80)               ; 4440 A2 50                9B60 LDX #spr31A0_on
        stx  rRX                             ; 4442 86 01
        ldx  #>(spr31A0_on-80)               ; 4444 A2 31
        stx  rRX+1                           ; 4446 86 02
        tax                                  ; 4448 AA                   9B63 LEAU <$40,X
        clc                                  ; 4449 18
        lda  rRX                             ; 444A A5 01
        adc  #64                             ; 444C 69 40
        sta  rRU                             ; 444E 85 05
        lda  rRX+1                           ; 4450 A5 02
        adc  #>(64)                          ; 4452 69 00
        sta  rRU+1                           ; 4454 85 06
        txa                                  ; 4456 8A
        lda  #$02                            ; 4457 A9 02                9B66 LDA #$02
        sta  tmp_50                          ; 4459 8D 50 2A             9B68 STA <tmp_50
loc_445C:
        ldy  #80                             ; 445C A0 50                9B6A LDA ,X
        lda  (rRX),y                         ; 445E B1 01
        bne  loc_44BE                        ; 4460 D0 5C                9B6C BNE loc_9B8E
loc_4462:
        ldy  #80                             ; 4462 A0 50                9B6E LDA ,U
        lda  (rRU),y                         ; 4464 B1 05
        bne  loc_447C                        ; 4466 D0 14                9B70 BNE loc_9B7B
        tax                                  ; 4468 AA                   9B72 LEAU <$40,U
        clc                                  ; 4469 18
        lda  rRU                             ; 446A A5 05
        adc  #64                             ; 446C 69 40
        sta  rRU                             ; 446E 85 05
        bcc  loc_4474                        ; 4470 90 02
        inc  rRU+1                           ; 4472 E6 06
loc_4474:
        txa                                  ; 4474 8A
        dec  tmp_50                          ; 4475 CE 50 2A             9B75 DEC <tmp_50
        bne  loc_4462                        ; 4478 D0 E8                9B77 BNE loc_9B6E
        bra  loc_44E0                        ; 447A 80 64                9B79 BRA loc_9B98
loc_447C:
        lda  #$20                            ; 447C A9 20                9B7B LDA #$20
        sta  tmp_51                          ; 447E 8D 51 2A             9B7D STA <tmp_51
loc_4481:
        ldy  #81                             ; 4481 A0 51                9B7F LDD ,U++
        lda  (rRU),y                         ; 4483 B1 05
        sta  rB                              ; 4485 85 00
        dey                                  ; 4487 88
        lda  (rRU),y                         ; 4488 B1 05
        tax                                  ; 448A AA
        clc                                  ; 448B 18
        lda  rRU                             ; 448C A5 05
        adc  #2                              ; 448E 69 02
        sta  rRU                             ; 4490 85 05
        bcc  loc_4496                        ; 4492 90 02
        inc  rRU+1                           ; 4494 E6 06
loc_4496:
        txa                                  ; 4496 8A
        ldy  #80                             ; 4497 A0 50                9B81 STD ,X++
        sta  (rRX),y                         ; 4499 91 01
        iny                                  ; 449B C8
        lda  rB                              ; 449C A5 00
        sta  (rRX),y                         ; 449E 91 01
        tax                                  ; 44A0 AA
        clc                                  ; 44A1 18
        lda  rRX                             ; 44A2 A5 01
        adc  #2                              ; 44A4 69 02
        sta  rRX                             ; 44A6 85 01
        bcc  loc_44AC                        ; 44A8 90 02
        inc  rRX+1                           ; 44AA E6 02
loc_44AC:
        txa                                  ; 44AC 8A
        dec  tmp_51                          ; 44AD CE 51 2A             9B83 DEC <tmp_51
        bne  loc_4481                        ; 44B0 D0 CF                9B85 BNE loc_9B7F
        ldy  #48                             ; 44B2 A0 30                9B87 CLR <-$20,U
        cla                                  ; 44B4 62
        sta  (rRU),y                         ; 44B5 91 05
        ldy  #80                             ; 44B7 A0 50                9B8A CLR ,U
        cla                                  ; 44B9 62
        sta  (rRU),y                         ; 44BA 91 05
        bra  loc_44D8                        ; 44BC 80 1A                9B8C BRA loc_9B94
loc_44BE:
        tax                                  ; 44BE AA                   9B8E LEAU <$40,U
        clc                                  ; 44BF 18
        lda  rRU                             ; 44C0 A5 05
        adc  #64                             ; 44C2 69 40
        sta  rRU                             ; 44C4 85 05
        bcc  loc_44CA                        ; 44C6 90 02
        inc  rRU+1                           ; 44C8 E6 06
loc_44CA:
        txa                                  ; 44CA 8A
        tax                                  ; 44CB AA                   9B91 LEAX <$40,X
        clc                                  ; 44CC 18
        lda  rRX                             ; 44CD A5 01
        adc  #64                             ; 44CF 69 40
        sta  rRX                             ; 44D1 85 01
        bcc  loc_44D7                        ; 44D3 90 02
        inc  rRX+1                           ; 44D5 E6 02
loc_44D7:
        txa                                  ; 44D7 8A
loc_44D8:
        dec  tmp_50                          ; 44D8 CE 50 2A             9B94 DEC <tmp_50
        beq  loc_44E0                        ; 44DB F0 03                9B96 BNE loc_9B6A
        jmp  loc_445C                        ; 44DD 4C 5C 44
loc_44E0:
        rts                                  ; 44E0 60                   9B98 RTS

; ---- init_boss: boss_round = 1, type $0A+stage, top of the screen, 4 body sprites
init_boss:
        lda  #$01                            ; 44E1 A9 01                9B99 LDA #$01
        sta  boss_round                      ; 44E3 8D 98 2A             9B9B STA <boss_round
        jsr  compact_enemy_slots             ; 44E6 20 40 44             9B9D JSR compact_enemy_slots
        ldx  #<(boss_body_ix-80)             ; 44E9 A2 20                9BA0 LDX #boss_body_ix
        stx  rRX                             ; 44EB 86 01
        ldx  #>(boss_body_ix-80)             ; 44ED A2 32
        stx  rRX+1                           ; 44EF 86 02
        ldx  #<($0000-80)                    ; 44F1 A2 B0                9BA3 LDU #$0000
        stx  rRU                             ; 44F3 86 05
        ldx  #>($0000-80)                    ; 44F5 A2 FF
        stx  rRU+1                           ; 44F7 86 06
        ldx  #$60                            ; 44F9 A2 60                9BA6 LDB #$60
        stx  rB                              ; 44FB 86 00
loc_44FD:
        ldy  #81                             ; 44FD A0 51                9BA8 STU ,X++
        clc                                  ; 44FF 18
        lda  rRU                             ; 4500 A5 05
        adc  #80                             ; 4502 69 50
        sta  (rRX),y                         ; 4504 91 01
        dey                                  ; 4506 88
        lda  rRU+1                           ; 4507 A5 06
        adc  #0                              ; 4509 69 00
        sta  (rRX),y                         ; 450B 91 01
        tax                                  ; 450D AA
        clc                                  ; 450E 18
        lda  rRX                             ; 450F A5 01
        adc  #2                              ; 4511 69 02
        sta  rRX                             ; 4513 85 01
        bcc  loc_4519                        ; 4515 90 02
        inc  rRX+1                           ; 4517 E6 02
loc_4519:
        txa                                  ; 4519 8A
        dec  rB                              ; 451A C6 00                9BAA DECB
        bne  loc_44FD                        ; 451C D0 DF                9BAB BNE loc_9BA8
        ldx  #<(boss_body_ix-80)             ; 451E A2 20                9BAD LDX #boss_body_ix
        stx  rRX                             ; 4520 86 01
        ldx  #>(boss_body_ix-80)             ; 4522 A2 32
        stx  rRX+1                           ; 4524 86 02
        lda  stage_in_loop                   ; 4526 AD 79 2A             9BB0 LDA <stage_in_loop
        clc                                  ; 4529 18                   9BB2 ADDA #$0A
        adc  #$0A                            ; 452A 69 0A
        ldy  #84                             ; 452C A0 54                9BB4 STA <<4,X
        sta  (rRX),y                         ; 452E 91 01
        ldy  #83                             ; 4530 A0 53                9BB6 STA <<3,X
        sta  (rRX),y                         ; 4532 91 01
        cla                                  ; 4534 62                   9BB8 CLRA
        ldy  #77                             ; 4535 A0 4D                9BB9 STA <<-3,X
        sta  (rRX),y                         ; 4537 91 01
        jsr  set_anim_from_state             ; 4539 20 A7 FA             9BBB JSR set_anim_from_state
        ldy  #64                             ; 453C A0 40                9BBE INC <<-$10,X
        lda  (rRX),y                         ; 453E B1 01
        inc  a                               ; 4540 1A
        sta  (rRX),y                         ; 4541 91 01
        ldy  #96                             ; 4543 A0 60                9BC0 INC <$10,X
        lda  (rRX),y                         ; 4545 B1 01
        inc  a                               ; 4547 1A
        sta  (rRX),y                         ; 4548 91 01
        ldy  #128                            ; 454A A0 80                9BC3 INC <$30,X
        lda  (rRX),y                         ; 454C B1 01
        inc  a                               ; 454E 1A
        sta  (rRX),y                         ; 454F 91 01
        ldy  #160                            ; 4551 A0 A0                9BC6 INC <$50,X
        lda  (rRX),y                         ; 4553 B1 01
        inc  a                               ; 4555 1A
        sta  (rRX),y                         ; 4556 91 01
        lda  #$00                            ; 4558 A9 00                9BC9 LDA #$00
        ldy  #82                             ; 455A A0 52                9BCB STA <<2,X
        sta  (rRX),y                         ; 455C 91 01
        cla                                  ; 455E 62                   9BCD CLRA
        ldy  #65                             ; 455F A0 41                9BCE STA <<-$0F,X
        sta  (rRX),y                         ; 4561 91 01
        ldy  #88                             ; 4563 A0 58                9BD0 STA <<8,X
        sta  (rRX),y                         ; 4565 91 01
        ldy  #78                             ; 4567 A0 4E                9BD2 STA <<-2,X
        sta  (rRX),y                         ; 4569 91 01
        ldy  #80                             ; 456B A0 50                9BD4 STA ,X
        sta  (rRX),y                         ; 456D 91 01
        lda  #$01                            ; 456F A9 01                9BD6 LDA #$01
        ldy  #95                             ; 4571 A0 5F                9BD8 STA <<$0F,X
        sta  (rRX),y                         ; 4573 91 01
        ldx  #<($80C0)                       ; 4575 A2 C0                9BDA LDD #$80C0
        stx  rB                              ; 4577 86 00
        lda  #>($80C0)                       ; 4579 A9 80
        ldy  #68                             ; 457B A0 44                9BDD STA <<-$0C,X
        sta  (rRX),y                         ; 457D 91 01
        ldy  #70                             ; 457F A0 46                9BDF STB <<-$0A,X
        lda  rB                              ; 4581 A5 00
        sta  (rRX),y                         ; 4583 91 01
        ldx  #<($E0B0)                       ; 4585 A2 B0                9BE1 LDD #$E0B0
        stx  rB                              ; 4587 86 00
        lda  #>($E0B0)                       ; 4589 A9 E0
        ldy  #86                             ; 458B A0 56                9BE4 STD <<6,X
        sta  (rRX),y                         ; 458D 91 01
        iny                                  ; 458F C8
        lda  rB                              ; 4590 A5 00
        sta  (rRX),y                         ; 4592 91 01
        jsr  place_boss_sprites              ; 4594 20 98 45             9BE6 JSR place_boss_sprites
        rts                                  ; 4597 60                   9BE9 RTS

; ---- place_boss_sprites: body as 2x2 sprites from (boss_x, boss_y), plus the limb
place_boss_sprites:
        ldx  #<(boss_body_ix-80)             ; 4598 A2 20                9BEA LDU #boss_body_ix
        stx  rRU                             ; 459A 86 05
        ldx  #>(boss_body_ix-80)             ; 459C A2 32
        stx  rRU+1                           ; 459E 86 06
        ldy  #68                             ; 45A0 A0 44                9BED LDA <<-$0C,U
        lda  (rRU),y                         ; 45A2 B1 05
        ldy  #100                            ; 45A4 A0 64                9BEF STA <$14,U
        sta  (rRU),y                         ; 45A6 91 05
        clc                                  ; 45A8 18                   9BF2 ADDA #$10
        adc  #$10                            ; 45A9 69 10
        ldy  #132                            ; 45AB A0 84                9BF4 STA <$34,U
        sta  (rRU),y                         ; 45AD 91 05
        ldy  #164                            ; 45AF A0 A4                9BF7 STA <$54,U
        sta  (rRU),y                         ; 45B1 91 05
        ldy  #70                             ; 45B3 A0 46                9BFA LDA <<-$0A,U
        lda  (rRU),y                         ; 45B5 B1 05
        ldy  #134                            ; 45B7 A0 86                9BFC STA <$36,U
        sta  (rRU),y                         ; 45B9 91 05
        clc                                  ; 45BB 18                   9BFF ADDA #$10
        adc  #$10                            ; 45BC 69 10
        ldy  #102                            ; 45BE A0 66                9C01 STA <$16,U
        sta  (rRU),y                         ; 45C0 91 05
        ldy  #166                            ; 45C2 A0 A6                9C04 STA <$56,U
        sta  (rRU),y                         ; 45C4 91 05
        ldy  #68                             ; 45C6 A0 44                9C07 LDB <<-$0C,U
        lda  (rRU),y                         ; 45C8 B1 05
        sta  rB                              ; 45CA 85 00
        ldy  #130                            ; 45CC A0 82                9C09 LDA <$32,U
        lda  (rRU),y                         ; 45CE B1 05
        beq  loc_45DF                        ; 45D0 F0 0D                9C0C BEQ loc_9C11
        tax                                  ; 45D2 AA                   9C0E LEAU <$40,U
        clc                                  ; 45D3 18
        lda  rRU                             ; 45D4 A5 05
        adc  #64                             ; 45D6 69 40
        sta  rRU                             ; 45D8 85 05
        bcc  loc_45DE                        ; 45DA 90 02
        inc  rRU+1                           ; 45DC E6 06
loc_45DE:
        txa                                  ; 45DE 8A
loc_45DF:
        ldy  #77                             ; 45DF A0 4D                9C11 LDA <<-3,U
        lda  (rRU),y                         ; 45E1 B1 05
        beq  loc_45EE                        ; 45E3 F0 09                9C13 BEQ loc_9C19
        lda  rB                              ; 45E5 A5 00                9C15 SUBB #$10
        sec                                  ; 45E7 38
        sbc  #$10                            ; 45E8 E9 10
        sta  rB                              ; 45EA 85 00
        bra  loc_45F5                        ; 45EC 80 07                9C17 BRA loc_9C1B
loc_45EE:
        lda  rB                              ; 45EE A5 00                9C19 ADDB #$20
        clc                                  ; 45F0 18
        adc  #$20                            ; 45F1 69 20
        sta  rB                              ; 45F3 85 00
loc_45F5:
        ldx  rB                              ; 45F5 A6 00                9C1B STB boss_limb_x
        stx  boss_limb_x                     ; 45F7 8E E4 32
        ldy  #70                             ; 45FA A0 46                9C1E LDA <<-$0A,U
        lda  (rRU),y                         ; 45FC B1 05
        clc                                  ; 45FE 18                   9C20 ADDA #$08
        adc  #$08                            ; 45FF 69 08
        sta  boss_limb_y                     ; 4601 8D E6 32             9C22 STA boss_limb_y
        rts                                  ; 4604 60                   9C25 RTS

; ---- update_orbit_object: circle of radius $20 around the player (+$C angle, +$D quadrant,
; +$E step; offsets from X). Used by item type 3.
update_orbit_object:
        lda  pl_x                            ; 4605 AD 04 31             9C26 LDA pl_x
        ldx  pl_y                            ; 4608 AE 06 31             9C29 LDB pl_y
        stx  rB                              ; 460B 86 00
        tax                                  ; 460D AA                   9C2C ADDB #$0A
        lda  rB                              ; 460E A5 00
        clc                                  ; 4610 18
        adc  #$0A                            ; 4611 69 0A
        sta  rB                              ; 4613 85 00
        sax                                  ; 4615 22
        sta  tmp_50                          ; 4616 8D 50 2A             9C2E STD <tmp_50
        ldx  rB                              ; 4619 A6 00
        stx  tmp_50+1                        ; 461B 8E 51 2A
        lda  #$20                            ; 461E A9 20                9C30 LDA #$20
        sta  tmp_52                          ; 4620 8D 52 2A             9C32 STA <tmp_52
        ldy  #92                             ; 4623 A0 5C                9C34 LDA <<$0C,X
        lda  (rRX),y                         ; 4625 B1 01
        ldy  #94                             ; 4627 A0 5E                9C36 ADDA <<$0E,X
        clc                                  ; 4629 18
        adc  (rRX),y                         ; 462A 71 01
        ldy  #92                             ; 462C A0 5C                9C38 STA <<$0C,X
        sta  (rRX),y                         ; 462E 91 01
        cmp  #$40                            ; 4630 C9 40                9C3A CMPA #$40
        bcc  loc_465C                        ; 4632 90 28                9C3C BCS loc_9C53
        bmi  loc_463A                        ; 4634 30 04                9C3E BMI loc_9C44
        lda  #$3F                            ; 4636 A9 3F                9C40 LDA #$3F
        bra  loc_463B                        ; 4638 80 01                9C42 BRA loc_9C45
loc_463A:
        cla                                  ; 463A 62                   9C44 CLRA
loc_463B:
        ldy  #92                             ; 463B A0 5C                9C45 STA <<$0C,X
        sta  (rRX),y                         ; 463D 91 01
        ldy  #94                             ; 463F A0 5E                9C47 NEG <<$0E,X
        lda  #0                              ; 4641 A9 00
        sec                                  ; 4643 38
        sbc  (rRX),y                         ; 4644 F1 01
        sta  (rRX),y                         ; 4646 91 01
        ldy  #93                             ; 4648 A0 5D                9C49 INC <<$0D,X
        lda  (rRX),y                         ; 464A B1 01
        inc  a                               ; 464C 1A
        sta  (rRX),y                         ; 464D 91 01
        ldy  #93                             ; 464F A0 5D                9C4B LDA <<$0D,X
        lda  (rRX),y                         ; 4651 B1 01
        cmp  #$04                            ; 4653 C9 04                9C4D CMPA #$04
        bne  loc_465C                        ; 4655 D0 05                9C4F BNE loc_9C53
        ldy  #93                             ; 4657 A0 5D                9C51 CLR <<$0D,X
        cla                                  ; 4659 62
        sta  (rRX),y                         ; 465A 91 01
loc_465C:
        ldy  #93                             ; 465C A0 5D                9C53 LDA <<$0D,X
        lda  (rRX),y                         ; 465E B1 01
        ldx  #<(orbit_quadrant_tbl-80)       ; 4660 A2 BC                9C55 LDU #orbit_quadrant_tbl
        stx  rRU                             ; 4662 86 05
        ldx  #>(orbit_quadrant_tbl-80)       ; 4664 A2 D4
        stx  rRU+1                           ; 4666 86 06
        asl  a                               ; 4668 0A                   9C58 LSLA
        clc                                  ; 4669 18                   9C59 JSR [A,U]
        adc  #80                             ; 466A 69 50
        tay                                  ; 466C A8
        lda  (rRU),y                         ; 466D B1 05
        sta  rJ+1                            ; 466F 85 0C
        iny                                  ; 4671 C8
        lda  (rRU),y                         ; 4672 B1 05
        sta  rJ                              ; 4674 85 0B
        jsr  rcall_J                         ; 4676 20 98 E2
        lda  frame_count_lo                  ; 4679 AD 20 2A             9C5B LDA <frame_count_lo   ; test and branch without effect
        bit  #$01                            ; 467C 89 01                9C5D BITA #$01
        bne  loc_4680                        ; 467E D0 00                9C5F BNE loc_9C61
loc_4680:
        rts                                  ; 4680 60                   9C61 RTS
orbit_quadrant_0:
        ldy  #92                             ; 4681 A0 5C                9C62 LDA <<$0C,X
        lda  (rRX),y                         ; 4683 B1 01
        ldx  #<(sine_tbl-80)                 ; 4685 A2 12                9C64 LDU #sine_tbl
        stx  rRU                             ; 4687 86 05
        ldx  #>(sine_tbl-80)                 ; 4689 A2 DA
        stx  rRU+1                           ; 468B 86 06
        tax                                  ; 468D AA                   9C67 LDA A,U
        clc                                  ; 468E 18
        adc  #80                             ; 468F 69 50
        tay                                  ; 4691 A8
        txa                                  ; 4692 8A
        lda  (rRU),y                         ; 4693 B1 05
        ldx  tmp_52                          ; 4695 AE 52 2A             9C69 LDB <tmp_52
        stx  rB                              ; 4698 86 00
        jsr  mul8                            ; 469A 20 D4 E5             9C6B MUL
        clc                                  ; 469D 18                   9C6C ADDA <tmp_50
        adc  tmp_50                          ; 469E 6D 50 2A
        ldy  #68                             ; 46A1 A0 44                9C6E STA <<-$0C,X
        sta  (rRX),y                         ; 46A3 91 01
        lda  #$3F                            ; 46A5 A9 3F                9C70 LDA #$3F
        ldy  #92                             ; 46A7 A0 5C                9C72 SUBA <<$0C,X
        sec                                  ; 46A9 38
        sbc  (rRX),y                         ; 46AA F1 01
        tax                                  ; 46AC AA                   9C74 LDA A,U
        clc                                  ; 46AD 18
        adc  #80                             ; 46AE 69 50
        tay                                  ; 46B0 A8
        txa                                  ; 46B1 8A
        lda  (rRU),y                         ; 46B2 B1 05
        ldx  tmp_52                          ; 46B4 AE 52 2A             9C76 LDB <tmp_52
        stx  rB                              ; 46B7 86 00
        jsr  mul8                            ; 46B9 20 D4 E5             9C78 MUL
        clc                                  ; 46BC 18                   9C79 ADDA <tmp_51
        adc  tmp_51                          ; 46BD 6D 51 2A
        ldy  #70                             ; 46C0 A0 46                9C7B STA <<-$0A,X
        sta  (rRX),y                         ; 46C2 91 01
        rts                                  ; 46C4 60                   9C7D RTS
orbit_quadrant_1:
        ldy  #92                             ; 46C5 A0 5C                9C7E LDA <<$0C,X
        lda  (rRX),y                         ; 46C7 B1 01
        ldx  #<(sine_tbl-80)                 ; 46C9 A2 12                9C80 LDU #sine_tbl
        stx  rRU                             ; 46CB 86 05
        ldx  #>(sine_tbl-80)                 ; 46CD A2 DA
        stx  rRU+1                           ; 46CF 86 06
        tax                                  ; 46D1 AA                   9C83 LDA A,U
        clc                                  ; 46D2 18
        adc  #80                             ; 46D3 69 50
        tay                                  ; 46D5 A8
        txa                                  ; 46D6 8A
        lda  (rRU),y                         ; 46D7 B1 05
        ldx  tmp_52                          ; 46D9 AE 52 2A             9C85 LDB <tmp_52
        stx  rB                              ; 46DC 86 00
        jsr  mul8                            ; 46DE 20 D4 E5             9C87 MUL
        clc                                  ; 46E1 18                   9C88 ADDA <tmp_50
        adc  tmp_50                          ; 46E2 6D 50 2A
        ldy  #68                             ; 46E5 A0 44                9C8A STA <<-$0C,X
        sta  (rRX),y                         ; 46E7 91 01
        lda  #$3F                            ; 46E9 A9 3F                9C8C LDA #$3F
        ldy  #92                             ; 46EB A0 5C                9C8E SUBA <<$0C,X
        sec                                  ; 46ED 38
        sbc  (rRX),y                         ; 46EE F1 01
        tax                                  ; 46F0 AA                   9C90 LDA A,U
        clc                                  ; 46F1 18
        adc  #80                             ; 46F2 69 50
        tay                                  ; 46F4 A8
        txa                                  ; 46F5 8A
        lda  (rRU),y                         ; 46F6 B1 05
        ldx  tmp_52                          ; 46F8 AE 52 2A             9C92 LDB <tmp_52
        stx  rB                              ; 46FB 86 00
        jsr  mul8                            ; 46FD 20 D4 E5             9C94 MUL
        eor  #$FF                            ; 4700 49 FF                9C95 NEGA
        inc  a                               ; 4702 1A
        clc                                  ; 4703 18                   9C96 ADDA <tmp_51
        adc  tmp_51                          ; 4704 6D 51 2A
        ldy  #70                             ; 4707 A0 46                9C98 STA <<-$0A,X
        sta  (rRX),y                         ; 4709 91 01
        rts                                  ; 470B 60                   9C9A RTS
orbit_quadrant_2:
        ldy  #92                             ; 470C A0 5C                9C9B LDA <<$0C,X
        lda  (rRX),y                         ; 470E B1 01
        ldx  #<(sine_tbl-80)                 ; 4710 A2 12                9C9D LDU #sine_tbl
        stx  rRU                             ; 4712 86 05
        ldx  #>(sine_tbl-80)                 ; 4714 A2 DA
        stx  rRU+1                           ; 4716 86 06
        tax                                  ; 4718 AA                   9CA0 LDA A,U
        clc                                  ; 4719 18
        adc  #80                             ; 471A 69 50
        tay                                  ; 471C A8
        txa                                  ; 471D 8A
        lda  (rRU),y                         ; 471E B1 05
        ldx  tmp_52                          ; 4720 AE 52 2A             9CA2 LDB <tmp_52
        stx  rB                              ; 4723 86 00
        jsr  mul8                            ; 4725 20 D4 E5             9CA4 MUL
        eor  #$FF                            ; 4728 49 FF                9CA5 NEGA
        inc  a                               ; 472A 1A
        clc                                  ; 472B 18                   9CA6 ADDA <tmp_50
        adc  tmp_50                          ; 472C 6D 50 2A
        ldy  #68                             ; 472F A0 44                9CA8 STA <<-$0C,X
        sta  (rRX),y                         ; 4731 91 01
        lda  #$3F                            ; 4733 A9 3F                9CAA LDA #$3F
        ldy  #92                             ; 4735 A0 5C                9CAC SUBA <<$0C,X
        sec                                  ; 4737 38
        sbc  (rRX),y                         ; 4738 F1 01
        tax                                  ; 473A AA                   9CAE LDA A,U
        clc                                  ; 473B 18
        adc  #80                             ; 473C 69 50
        tay                                  ; 473E A8
        txa                                  ; 473F 8A
        lda  (rRU),y                         ; 4740 B1 05
        ldx  tmp_52                          ; 4742 AE 52 2A             9CB0 LDB <tmp_52
        stx  rB                              ; 4745 86 00
        jsr  mul8                            ; 4747 20 D4 E5             9CB2 MUL
        eor  #$FF                            ; 474A 49 FF                9CB3 NEGA
        inc  a                               ; 474C 1A
        clc                                  ; 474D 18                   9CB4 ADDA <tmp_51
        adc  tmp_51                          ; 474E 6D 51 2A
        ldy  #70                             ; 4751 A0 46                9CB6 STA <<-$0A,X
        sta  (rRX),y                         ; 4753 91 01
        rts                                  ; 4755 60                   9CB8 RTS
orbit_quadrant_3:
        ldy  #92                             ; 4756 A0 5C                9CB9 LDA <<$0C,X
        lda  (rRX),y                         ; 4758 B1 01
        ldx  #<(sine_tbl-80)                 ; 475A A2 12                9CBB LDU #sine_tbl
        stx  rRU                             ; 475C 86 05
        ldx  #>(sine_tbl-80)                 ; 475E A2 DA
        stx  rRU+1                           ; 4760 86 06
        tax                                  ; 4762 AA                   9CBE LDA A,U
        clc                                  ; 4763 18
        adc  #80                             ; 4764 69 50
        tay                                  ; 4766 A8
        txa                                  ; 4767 8A
        lda  (rRU),y                         ; 4768 B1 05
        ldx  tmp_52                          ; 476A AE 52 2A             9CC0 LDB <tmp_52
        stx  rB                              ; 476D 86 00
        jsr  mul8                            ; 476F 20 D4 E5             9CC2 MUL
        eor  #$FF                            ; 4772 49 FF                9CC3 NEGA
        inc  a                               ; 4774 1A
        clc                                  ; 4775 18                   9CC4 ADDA <tmp_50
        adc  tmp_50                          ; 4776 6D 50 2A
        ldy  #68                             ; 4779 A0 44                9CC6 STA <<-$0C,X
        sta  (rRX),y                         ; 477B 91 01
        lda  #$3F                            ; 477D A9 3F                9CC8 LDA #$3F
        ldy  #92                             ; 477F A0 5C                9CCA SUBA <<$0C,X
        sec                                  ; 4781 38
        sbc  (rRX),y                         ; 4782 F1 01
        tax                                  ; 4784 AA                   9CCC LDA A,U
        clc                                  ; 4785 18
        adc  #80                             ; 4786 69 50
        tay                                  ; 4788 A8
        txa                                  ; 4789 8A
        lda  (rRU),y                         ; 478A B1 05
        ldx  tmp_52                          ; 478C AE 52 2A             9CCE LDB <tmp_52
        stx  rB                              ; 478F 86 00
        jsr  mul8                            ; 4791 20 D4 E5             9CD0 MUL
        clc                                  ; 4794 18                   9CD1 ADDA <tmp_51
        adc  tmp_51                          ; 4795 6D 51 2A
        ldy  #70                             ; 4798 A0 46                9CD3 STA <<-$0A,X
        sta  (rRX),y                         ; 479A 91 01
        rts                                  ; 479C 60                   9CD5 RTS

; ---- update_wave_flight: sine-wave path used by hazard type 8
update_wave_flight:
        ldy  #83                             ; 479D A0 53                9CD6 LDD <<2,X
        lda  (rRX),y                         ; 479F B1 01
        sta  rB                              ; 47A1 85 00
        dey                                  ; 47A3 88
        lda  (rRX),y                         ; 47A4 B1 01
        ldy  #86                             ; 47A6 A0 56                9CD8 ADDD <<5,X
        tax                                  ; 47A8 AA
        clc                                  ; 47A9 18
        lda  rB                              ; 47AA A5 00
        adc  (rRX),y                         ; 47AC 71 01
        sta  rB                              ; 47AE 85 00
        txa                                  ; 47B0 8A
        dey                                  ; 47B1 88
        adc  (rRX),y                         ; 47B2 71 01
        ldy  #82                             ; 47B4 A0 52                9CDA STD <<2,X
        sta  (rRX),y                         ; 47B6 91 01
        iny                                  ; 47B8 C8
        tax                                  ; 47B9 AA
        lda  rB                              ; 47BA A5 00
        sta  (rRX),y                         ; 47BC 91 01
        sax                                  ; 47BE 22
        cmp  #$40                            ; 47BF C9 40                9CDC CMPA #$40
        bcc  loc_480A                        ; 47C1 90 47                9CDE BCS loc_9CFC
        bmi  loc_47CB                        ; 47C3 30 06                9CE0 BMI loc_9CE7
        stz  rB                              ; 47C5 64 00                9CE2 LDD #$3F00
        lda  #>($3F00)                       ; 47C7 A9 3F
        bra  loc_47CF                        ; 47C9 80 04                9CE5 BRA loc_9CEA
loc_47CB:
        stz  rB                              ; 47CB 64 00                9CE7 LDD #$0000
        lda  #>($0000)                       ; 47CD A9 00
loc_47CF:
        ldy  #82                             ; 47CF A0 52                9CEA STD <<2,X
        sta  (rRX),y                         ; 47D1 91 01
        iny                                  ; 47D3 C8
        lda  rB                              ; 47D4 A5 00
        sta  (rRX),y                         ; 47D6 91 01
        ldy  #86                             ; 47D8 A0 56                9CEC LDD <<5,X
        lda  (rRX),y                         ; 47DA B1 01
        sta  rB                              ; 47DC 85 00
        dey                                  ; 47DE 88
        lda  (rRX),y                         ; 47DF B1 01
        eor  #$FF                            ; 47E1 49 FF                9CEE COMA
        tax                                  ; 47E3 AA                   9CEF COMB
        lda  rB                              ; 47E4 A5 00
        eor  #$FF                            ; 47E6 49 FF
        sta  rB                              ; 47E8 85 00
        sax                                  ; 47EA 22
        tax                                  ; 47EB AA                   9CF0 ADDD #$0001
        clc                                  ; 47EC 18
        lda  rB                              ; 47ED A5 00
        adc  #<($0001)                       ; 47EF 69 01
        sta  rB                              ; 47F1 85 00
        txa                                  ; 47F3 8A
        adc  #>($0001)                       ; 47F4 69 00
        ldy  #85                             ; 47F6 A0 55                9CF3 STD <<5,X
        sta  (rRX),y                         ; 47F8 91 01
        iny                                  ; 47FA C8
        lda  rB                              ; 47FB A5 00
        sta  (rRX),y                         ; 47FD 91 01
        ldy  #87                             ; 47FF A0 57                9CF5 LDA <<7,X
        lda  (rRX),y                         ; 4801 B1 01
        inc  a                               ; 4803 1A                   9CF7 INCA
        and  #$03                            ; 4804 29 03                9CF8 ANDA #$03
        ldy  #87                             ; 4806 A0 57                9CFA STA <<7,X
        sta  (rRX),y                         ; 4808 91 01
loc_480A:
        ldy  #87                             ; 480A A0 57                9CFC LDA <<7,X
        lda  (rRX),y                         ; 480C B1 01
        ldx  #<(sine_quadrant_tbl-80)        ; 480E A2 C4                9CFE LDU #sine_quadrant_tbl
        stx  rRU                             ; 4810 86 05
        ldx  #>(sine_quadrant_tbl-80)        ; 4812 A2 D4
        stx  rRU+1                           ; 4814 86 06
        asl  a                               ; 4816 0A                   9D01 LSLA
        clc                                  ; 4817 18                   9D02 JSR [A,U]
        adc  #80                             ; 4818 69 50
        tay                                  ; 481A A8
        lda  (rRU),y                         ; 481B B1 05
        sta  rJ+1                            ; 481D 85 0C
        iny                                  ; 481F C8
        lda  (rRU),y                         ; 4820 B1 05
        sta  rJ                              ; 4822 85 0B
        jsr  rcall_J                         ; 4824 20 98 E2
        ldy  #69                             ; 4827 A0 45                9D04 LDD <<-$0C,X
        lda  (rRX),y                         ; 4829 B1 01
        sta  rB                              ; 482B 85 00
        dey                                  ; 482D 88
        lda  (rRX),y                         ; 482E B1 01
        ldy  #79                             ; 4830 A0 4F                9D06 ADDD <<-2,X
        tax                                  ; 4832 AA
        clc                                  ; 4833 18
        lda  rB                              ; 4834 A5 00
        adc  (rRX),y                         ; 4836 71 01
        sta  rB                              ; 4838 85 00
        txa                                  ; 483A 8A
        dey                                  ; 483B 88
        adc  (rRX),y                         ; 483C 71 01
        ldy  #68                             ; 483E A0 44                9D08 STD <<-$0C,X
        sta  (rRX),y                         ; 4840 91 01
        iny                                  ; 4842 C8
        lda  rB                              ; 4843 A5 00
        sta  (rRX),y                         ; 4845 91 01
        ldy  #95                             ; 4847 A0 5F                9D0A LDD <<$0E,X
        lda  (rRX),y                         ; 4849 B1 01
        sta  rB                              ; 484B 85 00
        dey                                  ; 484D 88
        lda  (rRX),y                         ; 484E B1 01
        ldy  #81                             ; 4850 A0 51                9D0C ADDD ,X
        tax                                  ; 4852 AA
        clc                                  ; 4853 18
        lda  rB                              ; 4854 A5 00
        adc  (rRX),y                         ; 4856 71 01
        sta  rB                              ; 4858 85 00
        txa                                  ; 485A 8A
        dey                                  ; 485B 88
        adc  (rRX),y                         ; 485C 71 01
        ldy  #94                             ; 485E A0 5E                9D0E STD <<$0E,X
        sta  (rRX),y                         ; 4860 91 01
        iny                                  ; 4862 C8
        lda  rB                              ; 4863 A5 00
        sta  (rRX),y                         ; 4865 91 01
        rts                                  ; 4867 60                   9D10 RTS
wave_quadrant_0:
        ldy  #82                             ; 4868 A0 52                9D11 LDA <<2,X
        lda  (rRX),y                         ; 486A B1 01
        ldx  #<(sine_tbl-80)                 ; 486C A2 12                9D13 LDU #sine_tbl
        stx  rRU                             ; 486E 86 05
        ldx  #>(sine_tbl-80)                 ; 4870 A2 DA
        stx  rRU+1                           ; 4872 86 06
        tax                                  ; 4874 AA                   9D16 LDA A,U
        clc                                  ; 4875 18
        adc  #80                             ; 4876 69 50
        tay                                  ; 4878 A8
        txa                                  ; 4879 8A
        lda  (rRU),y                         ; 487A B1 05
        ldy  #93                             ; 487C A0 5D                9D18 LDB <<$0D,X
        tax                                  ; 487E AA
        lda  (rRX),y                         ; 487F B1 01
        sta  rB                              ; 4881 85 00
        sax                                  ; 4883 22
        jsr  mul8                            ; 4884 20 D4 E5             9D1A MUL
        ldy  #94                             ; 4887 A0 5E                9D1B ADDA <<$0E,X
        clc                                  ; 4889 18
        adc  (rRX),y                         ; 488A 71 01
        ldy  #70                             ; 488C A0 46                9D1D STA <<-$0A,X
        sta  (rRX),y                         ; 488E 91 01
        rts                                  ; 4890 60                   9D1F RTS
wave_quadrant_1:
        ldy  #82                             ; 4891 A0 52                9D20 LDA <<2,X
        lda  (rRX),y                         ; 4893 B1 01
        ldx  #<(sine_tbl-80)                 ; 4895 A2 12                9D22 LDU #sine_tbl
        stx  rRU                             ; 4897 86 05
        ldx  #>(sine_tbl-80)                 ; 4899 A2 DA
        stx  rRU+1                           ; 489B 86 06
        tax                                  ; 489D AA                   9D25 LDA A,U
        clc                                  ; 489E 18
        adc  #80                             ; 489F 69 50
        tay                                  ; 48A1 A8
        txa                                  ; 48A2 8A
        lda  (rRU),y                         ; 48A3 B1 05
        ldy  #93                             ; 48A5 A0 5D                9D27 LDB <<$0D,X
        tax                                  ; 48A7 AA
        lda  (rRX),y                         ; 48A8 B1 01
        sta  rB                              ; 48AA 85 00
        sax                                  ; 48AC 22
        jsr  mul8                            ; 48AD 20 D4 E5             9D29 MUL
        ldy  #94                             ; 48B0 A0 5E                9D2A ADDA <<$0E,X
        clc                                  ; 48B2 18
        adc  (rRX),y                         ; 48B3 71 01
        ldy  #70                             ; 48B5 A0 46                9D2C STA <<-$0A,X
        sta  (rRX),y                         ; 48B7 91 01
        rts                                  ; 48B9 60                   9D2E RTS
wave_quadrant_2:
        ldy  #82                             ; 48BA A0 52                9D2F LDA <<2,X
        lda  (rRX),y                         ; 48BC B1 01
        ldx  #<(sine_tbl-80)                 ; 48BE A2 12                9D31 LDU #sine_tbl
        stx  rRU                             ; 48C0 86 05
        ldx  #>(sine_tbl-80)                 ; 48C2 A2 DA
        stx  rRU+1                           ; 48C4 86 06
        tax                                  ; 48C6 AA                   9D34 LDA A,U
        clc                                  ; 48C7 18
        adc  #80                             ; 48C8 69 50
        tay                                  ; 48CA A8
        txa                                  ; 48CB 8A
        lda  (rRU),y                         ; 48CC B1 05
        ldy  #93                             ; 48CE A0 5D                9D36 LDB <<$0D,X
        tax                                  ; 48D0 AA
        lda  (rRX),y                         ; 48D1 B1 01
        sta  rB                              ; 48D3 85 00
        sax                                  ; 48D5 22
        jsr  mul8                            ; 48D6 20 D4 E5             9D38 MUL
        eor  #$FF                            ; 48D9 49 FF                9D39 NEGA
        inc  a                               ; 48DB 1A
        ldy  #94                             ; 48DC A0 5E                9D3A ADDA <<$0E,X
        clc                                  ; 48DE 18
        adc  (rRX),y                         ; 48DF 71 01
        ldy  #70                             ; 48E1 A0 46                9D3C STA <<-$0A,X
        sta  (rRX),y                         ; 48E3 91 01
        rts                                  ; 48E5 60                   9D3E RTS
wave_quadrant_3:
        ldy  #82                             ; 48E6 A0 52                9D3F LDA <<2,X
        lda  (rRX),y                         ; 48E8 B1 01
        ldx  #<(sine_tbl-80)                 ; 48EA A2 12                9D41 LDU #sine_tbl
        stx  rRU                             ; 48EC 86 05
        ldx  #>(sine_tbl-80)                 ; 48EE A2 DA
        stx  rRU+1                           ; 48F0 86 06
        tax                                  ; 48F2 AA                   9D44 LDA A,U
        clc                                  ; 48F3 18
        adc  #80                             ; 48F4 69 50
        tay                                  ; 48F6 A8
        txa                                  ; 48F7 8A
        lda  (rRU),y                         ; 48F8 B1 05
        ldy  #93                             ; 48FA A0 5D                9D46 LDB <<$0D,X
        tax                                  ; 48FC AA
        lda  (rRX),y                         ; 48FD B1 01
        sta  rB                              ; 48FF 85 00
        sax                                  ; 4901 22
        jsr  mul8                            ; 4902 20 D4 E5             9D48 MUL
        eor  #$FF                            ; 4905 49 FF                9D49 NEGA
        inc  a                               ; 4907 1A
        ldy  #94                             ; 4908 A0 5E                9D4A ADDA <<$0E,X
        clc                                  ; 490A 18
        adc  (rRX),y                         ; 490B 71 01
        ldy  #70                             ; 490D A0 46                9D4C STA <<-$0A,X
        sta  (rRX),y                         ; 490F 91 01
        rts                                  ; 4911 60                   9D4E RTS

; ---- get_difficulty_record: U = $E089 + difficulty*7 (byte0 route mix, byte1 attack
; style mix, byte3 attack period)
get_difficulty_record:
        ldx  #<(difficulty_tbl-80)           ; 4912 A2 CC                9D4F LDU #difficulty_tbl
        stx  rRU                             ; 4914 86 05
        ldx  #>(difficulty_tbl-80)           ; 4916 A2 D4
        stx  rRU+1                           ; 4918 86 06
        lda  difficulty                      ; 491A AD 7C 2A             9D52 LDA <difficulty
        cmp  #$1F                            ; 491D C9 1F                9D54 CMPA #$1F
        bcc  loc_4925                        ; 491F 90 04                9D56 BLS loc_9D5A
        beq  loc_4925                        ; 4921 F0 02
        lda  #$1F                            ; 4923 A9 1F                9D58 LDA #$1F
loc_4925:
        ldx  #$07                            ; 4925 A2 07                9D5A LDB #$07
        stx  rB                              ; 4927 86 00
        jsr  mul8                            ; 4929 20 D4 E5             9D5C MUL
        tax                                  ; 492C AA                   9D5D LEAU D,U
        clc                                  ; 492D 18
        lda  rB                              ; 492E A5 00
        adc  rRU                             ; 4930 65 05
        sta  rRU                             ; 4932 85 05
        txa                                  ; 4934 8A
        adc  rRU+1                           ; 4935 65 06
        sta  rRU+1                           ; 4937 85 06
        rts                                  ; 4939 60                   9D5F RTS

; ---- update_boss_logic: range check, run state, choose attack, flash
update_boss_logic:
        jsr  boss_check_player_range         ; 493A 20 E6 55             9D60 JSR boss_check_player_range
        jsr  run_boss_state                  ; 493D 20 46 49             9D63 BSR run_boss_state
        jsr  boss_choose_attack              ; 4940 20 50 56             9D65 JSR boss_choose_attack
        jmp  boss_flash_last_hit             ; 4943 4C C3 57             9D68 JMP boss_flash_last_hit

; ---- run_boss_state: dispatch boss_state
run_boss_state:
        ldx  #<(boss_ctl_ix-80)              ; 4946 A2 60                9D6B LDX #boss_ctl_ix
        stx  rRX                             ; 4948 86 01
        ldx  #>(boss_ctl_ix-80)              ; 494A A2 32
        stx  rRX+1                           ; 494C 86 02
        ldy  #65                             ; 494E A0 41                9D6E LDA <<-$0F,X
        lda  (rRX),y                         ; 4950 B1 01
        asl  a                               ; 4952 0A                   9D70 LSLA
        ldx  #<(boss_state_tbl-80)           ; 4953 A2 F0                9D71 LDU #boss_state_tbl
        stx  rRU                             ; 4955 86 05
        ldx  #>(boss_state_tbl-80)           ; 4957 A2 D6
        stx  rRU+1                           ; 4959 86 06
        clc                                  ; 495B 18                   9D74 JMP [A,U]
        adc  #80                             ; 495C 69 50
        tay                                  ; 495E A8
        lda  (rRU),y                         ; 495F B1 05
        sta  rJ+1                            ; 4961 85 0C
        iny                                  ; 4963 C8
        lda  (rRU),y                         ; 4964 B1 05
        sta  rJ                              ; 4966 85 0B
        jmp  (rJ+$2000)                      ; 4968 6C 0B 20
boss_idle:
        ldy  #75                             ; 496B A0 4B                9D76 LDB <<-5,X
        lda  (rRX),y                         ; 496D B1 01
        sta  rB                              ; 496F 85 00
        inc  rB                              ; 4971 E6 00                9D78 INCB   ; cooldown saturates at $FF
        bne  loc_4977                        ; 4973 D0 02                9D79 BNE loc_9D7C
        dec  rB                              ; 4975 C6 00                9D7B DECB
loc_4977:
        ldy  #75                             ; 4977 A0 4B                9D7C STB <<-5,X
        lda  rB                              ; 4979 A5 00
        sta  (rRX),y                         ; 497B 91 01
        rts                                  ; 497D 60                   9D7E RTS

; ---- state 1: walk to the player and strike
boss_st_approach:
        ldy  #67                             ; 497E A0 43                9D7F LDA <<-$0D,X
        lda  (rRX),y                         ; 4980 B1 01
        asl  a                               ; 4982 0A                   9D81 LSLA
        ldx  #<(boss_st1_step_tbl-80)        ; 4983 A2 08                9D82 LDU #boss_st1_step_tbl
        stx  rRU                             ; 4985 86 05
        ldx  #>(boss_st1_step_tbl-80)        ; 4987 A2 D7
        stx  rRU+1                           ; 4989 86 06
        clc                                  ; 498B 18                   9D85 JMP [A,U]
        adc  #80                             ; 498C 69 50
        tay                                  ; 498E A8
        lda  (rRU),y                         ; 498F B1 05
        sta  rJ+1                            ; 4991 85 0C
        iny                                  ; 4993 C8
        lda  (rRU),y                         ; 4994 B1 05
        sta  rJ                              ; 4996 85 0B
        jmp  (rJ+$2000)                      ; 4998 6C 0B 20
approach_init:
        ldy  #67                             ; 499B A0 43                9D87 INC <<-$0D,X
        lda  (rRX),y                         ; 499D B1 01
        inc  a                               ; 499F 1A
        sta  (rRX),y                         ; 49A0 91 01
        jsr  boss_side_of_player             ; 49A2 20 78 4B             9D89 JSR boss_side_of_player
        ldx  #<(boss_body_ix-80)             ; 49A5 A2 20                9D8C LDX #boss_body_ix
        stx  rRX                             ; 49A7 86 01
        ldx  #>(boss_body_ix-80)             ; 49A9 A2 32
        stx  rRX+1                           ; 49AB 86 02
        ldy  #77                             ; 49AD A0 4D                9D8F STB <<-3,X
        lda  rB                              ; 49AF A5 00
        sta  (rRX),y                         ; 49B1 91 01
        stz  rB                              ; 49B3 64 00                9D91 LDD #$0200
        lda  #>($0200)                       ; 49B5 A9 02
        ldy  #77                             ; 49B7 A0 4D                9D94 TST <<-3,X
        tax                                  ; 49B9 AA
        lda  (rRX),y                         ; 49BA B1 01
        sax                                  ; 49BC 22
        beq  loc_49D4                        ; 49BD F0 15                9D96 BEQ loc_9D9D
        eor  #$FF                            ; 49BF 49 FF                9D98 COMA
        tax                                  ; 49C1 AA                   9D99 COMB
        lda  rB                              ; 49C2 A5 00
        eor  #$FF                            ; 49C4 49 FF
        sta  rB                              ; 49C6 85 00
        sax                                  ; 49C8 22
        tax                                  ; 49C9 AA                   9D9A ADDD #$0001
        clc                                  ; 49CA 18
        lda  rB                              ; 49CB A5 00
        adc  #<($0001)                       ; 49CD 69 01
        sta  rB                              ; 49CF 85 00
        txa                                  ; 49D1 8A
        adc  #>($0001)                       ; 49D2 69 00
loc_49D4:
        ldy  #78                             ; 49D4 A0 4E                9D9D STD <<-2,X
        sta  (rRX),y                         ; 49D6 91 01
        iny                                  ; 49D8 C8
        lda  rB                              ; 49D9 A5 00
        sta  (rRX),y                         ; 49DB 91 01
        ldy  #68                             ; 49DD A0 44                9D9F LDA <<-$0C,X
        lda  (rRX),y                         ; 49DF B1 01
        clc                                  ; 49E1 18                   9DA1 ADDA #$08
        adc  #$08                            ; 49E2 69 08
        sec                                  ; 49E4 38                   9DA3 SUBA pl_x
        sbc  pl_x                            ; 49E5 ED 04 31
        clc                                  ; 49E8 18                   9DA6 ADDA #$1E
        adc  #$1E                            ; 49E9 69 1E
        cmp  #$3C                            ; 49EB C9 3C                9DA8 CMPA #$3C
        beq  loc_49F4                        ; 49ED F0 05                9DAA LBHI set_anim_from_state
        bcc  loc_49F4                        ; 49EF 90 03
        jmp  set_anim_from_state             ; 49F1 4C A7 FA
loc_49F4:
        rts                                  ; 49F4 60                   9DAE RTS
approach_walk:
        ldx  #<(boss_body_ix-80)             ; 49F5 A2 20                9DAF LDX #boss_body_ix
        stx  rRX                             ; 49F7 86 01
        ldx  #>(boss_body_ix-80)             ; 49F9 A2 32
        stx  rRX+1                           ; 49FB 86 02
        ldy  #68                             ; 49FD A0 44                9DB2 LDA <<-$0C,X
        lda  (rRX),y                         ; 49FF B1 01
        clc                                  ; 4A01 18                   9DB4 ADDA #$08
        adc  #$08                            ; 4A02 69 08
        sec                                  ; 4A04 38                   9DB6 SUBA pl_x
        sbc  pl_x                            ; 4A05 ED 04 31
        clc                                  ; 4A08 18                   9DB9 ADDA #$1E
        adc  #$1E                            ; 4A09 69 1E
        cmp  #$3C                            ; 4A0B C9 3C                9DBB CMPA #$3C
        bcc  loc_4A37                        ; 4A0D 90 28                9DBD BLS loc_9DCB
        beq  loc_4A37                        ; 4A0F F0 26
        jsr  step_anim_4sprite               ; 4A11 20 D5 FB             9DBF JSR step_anim_4sprite
        ldy  #79                             ; 4A14 A0 4F                9DC2 LDD <<-2,X
        lda  (rRX),y                         ; 4A16 B1 01
        sta  rB                              ; 4A18 85 00
        dey                                  ; 4A1A 88
        lda  (rRX),y                         ; 4A1B B1 01
        ldy  #69                             ; 4A1D A0 45                9DC4 ADDD <<-$0C,X
        tax                                  ; 4A1F AA
        clc                                  ; 4A20 18
        lda  rB                              ; 4A21 A5 00
        adc  (rRX),y                         ; 4A23 71 01
        sta  rB                              ; 4A25 85 00
        txa                                  ; 4A27 8A
        dey                                  ; 4A28 88
        adc  (rRX),y                         ; 4A29 71 01
        ldy  #68                             ; 4A2B A0 44                9DC6 STD <<-$0C,X
        sta  (rRX),y                         ; 4A2D 91 01
        iny                                  ; 4A2F C8
        lda  rB                              ; 4A30 A5 00
        sta  (rRX),y                         ; 4A32 91 01
        jmp  place_boss_sprites              ; 4A34 4C 98 45             9DC8 JMP place_boss_sprites
loc_4A37:
        ldx  #<(boss_ctl_ix-80)              ; 4A37 A2 60                9DCB LDX #boss_ctl_ix
        stx  rRX                             ; 4A39 86 01
        ldx  #>(boss_ctl_ix-80)              ; 4A3B A2 32
        stx  rRX+1                           ; 4A3D 86 02
        lda  #$16                            ; 4A3F A9 16                9DCE LDA #$16
        ldy  #74                             ; 4A41 A0 4A                9DD0 STA <<-6,X
        sta  (rRX),y                         ; 4A43 91 01
        lda  boss_body_dir                   ; 4A45 AD 6D 32             9DD2 LDA boss_body_dir
        ldy  #77                             ; 4A48 A0 4D                9DD5 STA <<-3,X
        sta  (rRX),y                         ; 4A4A 91 01
        ldy  #67                             ; 4A4C A0 43                9DD7 INC <<-$0D,X
        lda  (rRX),y                         ; 4A4E B1 01
        inc  a                               ; 4A50 1A
        sta  (rRX),y                         ; 4A51 91 01
        lda  #$01                            ; 4A53 A9 01                9DD9 LDA #$01
        ldy  #83                             ; 4A55 A0 53                9DDB STA <<3,X
        sta  (rRX),y                         ; 4A57 91 01
        jmp  set_boss_pose                   ; 4A59 4C 9B 54             9DDD JMP set_boss_pose
approach_recover:
        ldy  #74                             ; 4A5C A0 4A                9DE0 DEC <<-6,X
        lda  (rRX),y                         ; 4A5E B1 01
        dec  a                               ; 4A60 3A
        sta  (rRX),y                         ; 4A61 91 01
        bne  loc_4A78                        ; 4A63 D0 13                9DE2 BNE loc_9DF1
        cla                                  ; 4A65 62                   9DE4 CLRA
        ldy  #65                             ; 4A66 A0 41                9DE5 STA <<-$0F,X
        sta  (rRX),y                         ; 4A68 91 01
        ldy  #67                             ; 4A6A A0 43                9DE7 STA <<-$0D,X
        sta  (rRX),y                         ; 4A6C 91 01
        ldy  #75                             ; 4A6E A0 4B                9DE9 STA <<-5,X
        sta  (rRX),y                         ; 4A70 91 01
        sta  flyby_sprite                    ; 4A72 8D E0 32             9DEB STA flyby_sprite
        jmp  boss_pose_stand                 ; 4A75 4C 96 54             9DEE JMP boss_pose_stand
loc_4A78:
        rts                                  ; 4A78 60                   9DF1 RTS

; ---- state 2: step back about $0A from the player's attack
boss_st_dodge:
        ldy  #67                             ; 4A79 A0 43                9DF2 LDA <<-$0D,X
        lda  (rRX),y                         ; 4A7B B1 01
        asl  a                               ; 4A7D 0A                   9DF4 LSLA
        ldx  #<(boss_st2_step_tbl-80)        ; 4A7E A2 0E                9DF5 LDU #boss_st2_step_tbl
        stx  rRU                             ; 4A80 86 05
        ldx  #>(boss_st2_step_tbl-80)        ; 4A82 A2 D7
        stx  rRU+1                           ; 4A84 86 06
        clc                                  ; 4A86 18                   9DF8 JMP [A,U]
        adc  #80                             ; 4A87 69 50
        tay                                  ; 4A89 A8
        lda  (rRU),y                         ; 4A8A B1 05
        sta  rJ+1                            ; 4A8C 85 0C
        iny                                  ; 4A8E C8
        lda  (rRU),y                         ; 4A8F B1 05
        sta  rJ                              ; 4A91 85 0B
        jmp  (rJ+$2000)                      ; 4A93 6C 0B 20
dodge_init:
        ldy  #68                             ; 4A96 A0 44                9DFA LDA <<-$0C,X
        lda  (rRX),y                         ; 4A98 B1 01
        ldy  #85                             ; 4A9A A0 55                9DFC STA <<5,X
        sta  (rRX),y                         ; 4A9C 91 01
        ldy  #67                             ; 4A9E A0 43                9DFE INC <<-$0D,X
        lda  (rRX),y                         ; 4AA0 B1 01
        inc  a                               ; 4AA2 1A
        sta  (rRX),y                         ; 4AA3 91 01
        stz  rB                              ; 4AA5 64 00                9E00 LDD #$0200
        lda  #>($0200)                       ; 4AA7 A9 02
        ldx  pl_facing                       ; 4AA9 AE 0D 31             9E03 TST pl_facing
        beq  loc_4AC3                        ; 4AAC F0 15                9E06 BEQ loc_9E0D
        eor  #$FF                            ; 4AAE 49 FF                9E08 COMA
        tax                                  ; 4AB0 AA                   9E09 COMB
        lda  rB                              ; 4AB1 A5 00
        eor  #$FF                            ; 4AB3 49 FF
        sta  rB                              ; 4AB5 85 00
        sax                                  ; 4AB7 22
        tax                                  ; 4AB8 AA                   9E0A ADDD #$0001
        clc                                  ; 4AB9 18
        lda  rB                              ; 4ABA A5 00
        adc  #<($0001)                       ; 4ABC 69 01
        sta  rB                              ; 4ABE 85 00
        txa                                  ; 4AC0 8A
        adc  #>($0001)                       ; 4AC1 69 00
loc_4AC3:
        ldy  #78                             ; 4AC3 A0 4E                9E0D STD <<-2,X
        sta  (rRX),y                         ; 4AC5 91 01
        iny                                  ; 4AC7 C8
        lda  rB                              ; 4AC8 A5 00
        sta  (rRX),y                         ; 4ACA 91 01
        rts                                  ; 4ACC 60                   9E0F RTS
dodge_move:
        ldy  #79                             ; 4ACD A0 4F                9E10 LDD <<-2,X
        lda  (rRX),y                         ; 4ACF B1 01
        sta  rB                              ; 4AD1 85 00
        dey                                  ; 4AD3 88
        lda  (rRX),y                         ; 4AD4 B1 01
        ldy  #69                             ; 4AD6 A0 45                9E12 ADDD <<-$0C,X
        tax                                  ; 4AD8 AA
        clc                                  ; 4AD9 18
        lda  rB                              ; 4ADA A5 00
        adc  (rRX),y                         ; 4ADC 71 01
        sta  rB                              ; 4ADE 85 00
        txa                                  ; 4AE0 8A
        dey                                  ; 4AE1 88
        adc  (rRX),y                         ; 4AE2 71 01
        ldy  #68                             ; 4AE4 A0 44                9E14 STD <<-$0C,X
        sta  (rRX),y                         ; 4AE6 91 01
        iny                                  ; 4AE8 C8
        lda  rB                              ; 4AE9 A5 00
        sta  (rRX),y                         ; 4AEB 91 01
        ldx  #<(boss_body_ix-80)             ; 4AED A2 20                9E16 LDX #boss_body_ix
        stx  rRX                             ; 4AEF 86 01
        ldx  #>(boss_body_ix-80)             ; 4AF1 A2 32
        stx  rRX+1                           ; 4AF3 86 02
        jsr  place_boss_sprites              ; 4AF5 20 98 45             9E19 JSR place_boss_sprites
        ldx  #<(boss_ctl_ix-80)              ; 4AF8 A2 60                9E1C LDX #boss_ctl_ix
        stx  rRX                             ; 4AFA 86 01
        ldx  #>(boss_ctl_ix-80)              ; 4AFC A2 32
        stx  rRX+1                           ; 4AFE 86 02
        ldy  #68                             ; 4B00 A0 44                9E1F LDA <<-$0C,X
        lda  (rRX),y                         ; 4B02 B1 01
        ldy  #85                             ; 4B04 A0 55                9E21 SUBA <<5,X
        sec                                  ; 4B06 38
        sbc  (rRX),y                         ; 4B07 F1 01
        clc                                  ; 4B09 18                   9E23 ADDA #$0A
        adc  #$0A                            ; 4B0A 69 0A
        cmp  #$14                            ; 4B0C C9 14                9E25 CMPA #$14
        bcc  loc_4B1F                        ; 4B0E 90 0F                9E27 BCS loc_9E2F
        ldy  #65                             ; 4B10 A0 41                9E29 CLR <<-$0F,X
        cla                                  ; 4B12 62
        sta  (rRX),y                         ; 4B13 91 01
        ldy  #67                             ; 4B15 A0 43                9E2B CLR <<-$0D,X
        cla                                  ; 4B17 62
        sta  (rRX),y                         ; 4B18 91 01
        ldy  #75                             ; 4B1A A0 4B                9E2D CLR <<-5,X
        cla                                  ; 4B1C 62
        sta  (rRX),y                         ; 4B1D 91 01
loc_4B1F:
        rts                                  ; 4B1F 60                   9E2F RTS

; ---- state 3: strike in place (pose 2)
boss_st_strike_a:
        ldy  #67                             ; 4B20 A0 43                9E30 LDA <<-$0D,X
        lda  (rRX),y                         ; 4B22 B1 01
        asl  a                               ; 4B24 0A                   9E32 LSLA
        ldx  #<(boss_st3_step_tbl-80)        ; 4B25 A2 12                9E33 LDU #boss_st3_step_tbl
        stx  rRU                             ; 4B27 86 05
        ldx  #>(boss_st3_step_tbl-80)        ; 4B29 A2 D7
        stx  rRU+1                           ; 4B2B 86 06
        clc                                  ; 4B2D 18                   9E36 JMP [A,U]
        adc  #80                             ; 4B2E 69 50
        tay                                  ; 4B30 A8
        lda  (rRU),y                         ; 4B31 B1 05
        sta  rJ+1                            ; 4B33 85 0C
        iny                                  ; 4B35 C8
        lda  (rRU),y                         ; 4B36 B1 05
        sta  rJ                              ; 4B38 85 0B
        jmp  (rJ+$2000)                      ; 4B3A 6C 0B 20
strike_a_init:
        jsr  boss_side_of_player             ; 4B3D 20 78 4B             9E38 BSR boss_side_of_player
        ldy  #77                             ; 4B40 A0 4D                9E3A STB <<-3,X
        lda  rB                              ; 4B42 A5 00
        sta  (rRX),y                         ; 4B44 91 01
        lda  #$16                            ; 4B46 A9 16                9E3C LDA #$16
        ldy  #74                             ; 4B48 A0 4A                9E3E STA <<-6,X
        sta  (rRX),y                         ; 4B4A 91 01
        ldy  #67                             ; 4B4C A0 43                9E40 INC <<-$0D,X
        lda  (rRX),y                         ; 4B4E B1 01
        inc  a                               ; 4B50 1A
        sta  (rRX),y                         ; 4B51 91 01
        lda  #$02                            ; 4B53 A9 02                9E42 LDA #$02
        ldy  #83                             ; 4B55 A0 53                9E44 STA <<3,X
        sta  (rRX),y                         ; 4B57 91 01
        jmp  set_boss_pose                   ; 4B59 4C 9B 54             9E46 JMP set_boss_pose
strike_a_wait:
        ldy  #74                             ; 4B5C A0 4A                9E49 DEC <<-6,X
        lda  (rRX),y                         ; 4B5E B1 01
        dec  a                               ; 4B60 3A
        sta  (rRX),y                         ; 4B61 91 01
        bne  loc_4B77                        ; 4B63 D0 12                9E4B BNE loc_9E56
        ldy  #67                             ; 4B65 A0 43                9E4D CLR <<-$0D,X
        cla                                  ; 4B67 62
        sta  (rRX),y                         ; 4B68 91 01
        ldy  #65                             ; 4B6A A0 41                9E4F CLR <<-$0F,X
        cla                                  ; 4B6C 62
        sta  (rRX),y                         ; 4B6D 91 01
        ldy  #75                             ; 4B6F A0 4B                9E51 CLR <<-5,X
        cla                                  ; 4B71 62
        sta  (rRX),y                         ; 4B72 91 01
        jmp  boss_pose_stand                 ; 4B74 4C 96 54             9E53 JMP boss_pose_stand
loc_4B77:
        rts                                  ; 4B77 60                   9E56 RTS

; ---- boss_side_of_player: B = 1 if pl_x <= boss_x + 8, else 0
boss_side_of_player:
        stz  rB                              ; 4B78 64 00                9E57 CLRB
        lda  boss_x                          ; 4B7A AD 64 32             9E58 LDA boss_x
        clc                                  ; 4B7D 18                   9E5B ADDA #$08
        adc  #$08                            ; 4B7E 69 08
        sec                                  ; 4B80 38                   9E5D SUBA pl_x
        sbc  pl_x                            ; 4B81 ED 04 31
        bcc  loc_4B88                        ; 4B84 90 02                9E60 BCS loc_9E63
        inc  rB                              ; 4B86 E6 00                9E62 INCB
loc_4B88:
        rts                                  ; 4B88 60                   9E63 RTS

; ---- state 4: jump straight up attacking
boss_st_jump_up:
        ldy  #67                             ; 4B89 A0 43                9E64 LDA <<-$0D,X
        lda  (rRX),y                         ; 4B8B B1 01
        asl  a                               ; 4B8D 0A                   9E66 LSLA
        ldx  #<(boss_st4_step_tbl-80)        ; 4B8E A2 16                9E67 LDU #boss_st4_step_tbl
        stx  rRU                             ; 4B90 86 05
        ldx  #>(boss_st4_step_tbl-80)        ; 4B92 A2 D7
        stx  rRU+1                           ; 4B94 86 06
        clc                                  ; 4B96 18                   9E6A JMP [A,U]
        adc  #80                             ; 4B97 69 50
        tay                                  ; 4B99 A8
        lda  (rRU),y                         ; 4B9A B1 05
        sta  rJ+1                            ; 4B9C 85 0C
        iny                                  ; 4B9E C8
        lda  (rRU),y                         ; 4B9F B1 05
        sta  rJ                              ; 4BA1 85 0B
        jmp  (rJ+$2000)                      ; 4BA3 6C 0B 20
boss_jump_init:
        jsr  boss_side_of_player             ; 4BA6 20 78 4B             9E6C BSR boss_side_of_player
        ldy  #77                             ; 4BA9 A0 4D                9E6E STB <<-3,X
        lda  rB                              ; 4BAB A5 00
        sta  (rRX),y                         ; 4BAD 91 01
        ldy  #67                             ; 4BAF A0 43                9E70 INC <<-$0D,X
        lda  (rRX),y                         ; 4BB1 B1 01
        inc  a                               ; 4BB3 1A
        sta  (rRX),y                         ; 4BB4 91 01
        ldx  #<($0360)                       ; 4BB6 A2 60                9E72 LDD #$0360
        stx  rB                              ; 4BB8 86 00
        lda  #>($0360)                       ; 4BBA A9 03
        ldy  #80                             ; 4BBC A0 50                9E75 STD ,X
        sta  (rRX),y                         ; 4BBE 91 01
        iny                                  ; 4BC0 C8
        lda  rB                              ; 4BC1 A5 00
        sta  (rRX),y                         ; 4BC3 91 01
        lda  #$04                            ; 4BC5 A9 04                9E77 LDA #$04
        ldy  #83                             ; 4BC7 A0 53                9E79 STA <<3,X
        sta  (rRX),y                         ; 4BC9 91 01
        jmp  set_boss_pose                   ; 4BCB 4C 9B 54             9E7B JMP set_boss_pose
boss_jump_fall:
        ldy  #71                             ; 4BCE A0 47                9E7E LDD <<-$0A,X
        lda  (rRX),y                         ; 4BD0 B1 01
        sta  rB                              ; 4BD2 85 00
        dey                                  ; 4BD4 88
        lda  (rRX),y                         ; 4BD5 B1 01
        ldy  #81                             ; 4BD7 A0 51                9E80 ADDD ,X
        tax                                  ; 4BD9 AA
        clc                                  ; 4BDA 18
        lda  rB                              ; 4BDB A5 00
        adc  (rRX),y                         ; 4BDD 71 01
        sta  rB                              ; 4BDF 85 00
        txa                                  ; 4BE1 8A
        dey                                  ; 4BE2 88
        adc  (rRX),y                         ; 4BE3 71 01
        ldy  #70                             ; 4BE5 A0 46                9E82 STD <<-$0A,X
        sta  (rRX),y                         ; 4BE7 91 01
        iny                                  ; 4BE9 C8
        lda  rB                              ; 4BEA A5 00
        sta  (rRX),y                         ; 4BEC 91 01
        jsr  find_floor_for_object           ; 4BEE 20 83 BF             9E84 JSR find_floor_for_object
        bcc  loc_4C16                        ; 4BF1 90 23                9E87 BCC loc_9E9E
        sta  boss_y                          ; 4BF3 8D 66 32             9E89 STA boss_y
        sta  boss_floor_y                    ; 4BF6 8D 75 32             9E8C STA boss_floor_y
        ldy  #67                             ; 4BF9 A0 43                9E8F CLR <<-$0D,X
        cla                                  ; 4BFB 62
        sta  (rRX),y                         ; 4BFC 91 01
        ldy  #65                             ; 4BFE A0 41                9E91 CLR <<-$0F,X
        cla                                  ; 4C00 62
        sta  (rRX),y                         ; 4C01 91 01
        ldy  #75                             ; 4C03 A0 4B                9E93 CLR <<-5,X
        cla                                  ; 4C05 62
        sta  (rRX),y                         ; 4C06 91 01
        jsr  boss_pose_stand                 ; 4C08 20 96 54             9E95 JSR boss_pose_stand
        ldx  #<(boss_body_ix-80)             ; 4C0B A2 20                9E98 LDX #boss_body_ix
        stx  rRX                             ; 4C0D 86 01
        ldx  #>(boss_body_ix-80)             ; 4C0F A2 32
        stx  rRX+1                           ; 4C11 86 02
        jmp  place_boss_sprites              ; 4C13 4C 98 45             9E9B JMP place_boss_sprites
loc_4C16:
        ldy  #81                             ; 4C16 A0 51                9E9E LDD ,X
        lda  (rRX),y                         ; 4C18 B1 01
        sta  rB                              ; 4C1A 85 00
        dey                                  ; 4C1C 88
        lda  (rRX),y                         ; 4C1D B1 01
        tax                                  ; 4C1F AA                   9EA0 SUBD #$0030
        sec                                  ; 4C20 38
        lda  rB                              ; 4C21 A5 00
        sbc  #<($0030)                       ; 4C23 E9 30
        sta  rB                              ; 4C25 85 00
        txa                                  ; 4C27 8A
        sbc  #>($0030)                       ; 4C28 E9 00
        ldy  #80                             ; 4C2A A0 50                9EA3 STD ,X
        sta  (rRX),y                         ; 4C2C 91 01
        iny                                  ; 4C2E C8
        lda  rB                              ; 4C2F A5 00
        sta  (rRX),y                         ; 4C31 91 01
        ldy  #70                             ; 4C33 A0 46                9EA5 LDA <<-$0A,X
        lda  (rRX),y                         ; 4C35 B1 01
        ldy  #68                             ; 4C37 A0 44                9EA7 LDB <<-$0C,X
        tax                                  ; 4C39 AA
        lda  (rRX),y                         ; 4C3A B1 01
        sta  rB                              ; 4C3C 85 00
        sax                                  ; 4C3E 22
        tax                                  ; 4C3F AA                   9EA9 SUBB #$10
        lda  rB                              ; 4C40 A5 00
        sec                                  ; 4C42 38
        sbc  #$10                            ; 4C43 E9 10
        sta  rB                              ; 4C45 85 00
        sax                                  ; 4C47 22
        ldx  #<(boss_body_ix-80)             ; 4C48 A2 20                9EAB LDX #boss_body_ix
        stx  rRX                             ; 4C4A 86 01
        ldx  #>(boss_body_ix-80)             ; 4C4C A2 32
        stx  rRX+1                           ; 4C4E 86 02
        ldy  #70                             ; 4C50 A0 46                9EAE STA <<-$0A,X
        sta  (rRX),y                         ; 4C52 91 01
        ldy  #68                             ; 4C54 A0 44                9EB0 STB <<-$0C,X
        lda  rB                              ; 4C56 A5 00
        sta  (rRX),y                         ; 4C58 91 01
        jmp  place_boss_sprites              ; 4C5A 4C 98 45             9EB2 JMP place_boss_sprites

; ---- state 5: jump toward the player, kick on the way down
boss_st_jump_kick:
        ldy  #67                             ; 4C5D A0 43                9EB5 LDA <<-$0D,X
        lda  (rRX),y                         ; 4C5F B1 01
        asl  a                               ; 4C61 0A                   9EB7 LSLA
        ldx  #<(boss_st5_step_tbl-80)        ; 4C62 A2 1A                9EB8 LDU #boss_st5_step_tbl
        stx  rRU                             ; 4C64 86 05
        ldx  #>(boss_st5_step_tbl-80)        ; 4C66 A2 D7
        stx  rRU+1                           ; 4C68 86 06
        clc                                  ; 4C6A 18                   9EBB JMP [A,U]
        adc  #80                             ; 4C6B 69 50
        tay                                  ; 4C6D A8
        lda  (rRU),y                         ; 4C6E B1 05
        sta  rJ+1                            ; 4C70 85 0C
        iny                                  ; 4C72 C8
        lda  (rRU),y                         ; 4C73 B1 05
        sta  rJ                              ; 4C75 85 0B
        jmp  (rJ+$2000)                      ; 4C77 6C 0B 20
jump_kick_init:
        jmp  boss_jump_init                  ; 4C7A 4C A6 4B             9EBD BRA boss_jump_init
jump_kick_fly:
        ldx  #<($01C0)                       ; 4C7D A2 C0                9EBF LDD #$01C0
        stx  rB                              ; 4C7F 86 00
        lda  #>($01C0)                       ; 4C81 A9 01
        ldy  #77                             ; 4C83 A0 4D                9EC2 TST <<-3,X
        tax                                  ; 4C85 AA
        lda  (rRX),y                         ; 4C86 B1 01
        sax                                  ; 4C88 22
        beq  loc_4CA0                        ; 4C89 F0 15                9EC4 BEQ loc_9ECB
        eor  #$FF                            ; 4C8B 49 FF                9EC6 COMA
        tax                                  ; 4C8D AA                   9EC7 COMB
        lda  rB                              ; 4C8E A5 00
        eor  #$FF                            ; 4C90 49 FF
        sta  rB                              ; 4C92 85 00
        sax                                  ; 4C94 22
        tax                                  ; 4C95 AA                   9EC8 ADDD #$0001
        clc                                  ; 4C96 18
        lda  rB                              ; 4C97 A5 00
        adc  #<($0001)                       ; 4C99 69 01
        sta  rB                              ; 4C9B 85 00
        txa                                  ; 4C9D 8A
        adc  #>($0001)                       ; 4C9E 69 00
loc_4CA0:
        ldy  #69                             ; 4CA0 A0 45                9ECB ADDD <<-$0C,X
        tax                                  ; 4CA2 AA
        clc                                  ; 4CA3 18
        lda  rB                              ; 4CA4 A5 00
        adc  (rRX),y                         ; 4CA6 71 01
        sta  rB                              ; 4CA8 85 00
        txa                                  ; 4CAA 8A
        dey                                  ; 4CAB 88
        adc  (rRX),y                         ; 4CAC 71 01
        ldy  #68                             ; 4CAE A0 44                9ECD STD <<-$0C,X
        sta  (rRX),y                         ; 4CB0 91 01
        iny                                  ; 4CB2 C8
        lda  rB                              ; 4CB3 A5 00
        sta  (rRX),y                         ; 4CB5 91 01
        ldy  #80                             ; 4CB7 A0 50                9ECF LDA ,X
        lda  (rRX),y                         ; 4CB9 B1 01
        bmi  loc_4CC0                        ; 4CBB 30 03                9ED1 BPL boss_jump_fall
        jmp  boss_jump_fall                  ; 4CBD 4C CE 4B
loc_4CC0:
        lda  #$01                            ; 4CC0 A9 01                9ED3 LDA #$01
        ldy  #83                             ; 4CC2 A0 53                9ED5 STA <<3,X
        sta  (rRX),y                         ; 4CC4 91 01
        ldx  rRX                             ; 4CC6 A6 01                9ED7 PSHS X
        phx                                  ; 4CC8 DA
        ldx  rRX+1                           ; 4CC9 A6 02
        phx                                  ; 4CCB DA
        jsr  set_boss_pose                   ; 4CCC 20 9B 54             9ED9 JSR set_boss_pose
        plx                                  ; 4CCF FA                   9EDC PULS X
        stx  rRX+1                           ; 4CD0 86 02
        plx                                  ; 4CD2 FA
        stx  rRX                             ; 4CD3 86 01
        jmp  boss_jump_fall                  ; 4CD5 4C CE 4B             9EDE BRA boss_jump_fall

; ---- state 6: strike in place (pose 3)
boss_st_strike_b:
        ldy  #67                             ; 4CD8 A0 43                9EE0 LDA <<-$0D,X
        lda  (rRX),y                         ; 4CDA B1 01
        asl  a                               ; 4CDC 0A                   9EE2 LSLA
        ldx  #<(boss_st6_step_tbl-80)        ; 4CDD A2 1E                9EE3 LDU #boss_st6_step_tbl
        stx  rRU                             ; 4CDF 86 05
        ldx  #>(boss_st6_step_tbl-80)        ; 4CE1 A2 D7
        stx  rRU+1                           ; 4CE3 86 06
        clc                                  ; 4CE5 18                   9EE6 JMP [A,U]
        adc  #80                             ; 4CE6 69 50
        tay                                  ; 4CE8 A8
        lda  (rRU),y                         ; 4CE9 B1 05
        sta  rJ+1                            ; 4CEB 85 0C
        iny                                  ; 4CED C8
        lda  (rRU),y                         ; 4CEE B1 05
        sta  rJ                              ; 4CF0 85 0B
        jmp  (rJ+$2000)                      ; 4CF2 6C 0B 20
strike_b_init:
        jsr  boss_side_of_player             ; 4CF5 20 78 4B             9EE8 JSR boss_side_of_player
        ldy  #77                             ; 4CF8 A0 4D                9EEB STB <<-3,X
        lda  rB                              ; 4CFA A5 00
        sta  (rRX),y                         ; 4CFC 91 01
        lda  #$16                            ; 4CFE A9 16                9EED LDA #$16
        ldy  #74                             ; 4D00 A0 4A                9EEF STA <<-6,X
        sta  (rRX),y                         ; 4D02 91 01
        ldy  #67                             ; 4D04 A0 43                9EF1 INC <<-$0D,X
        lda  (rRX),y                         ; 4D06 B1 01
        inc  a                               ; 4D08 1A
        sta  (rRX),y                         ; 4D09 91 01
        lda  #$03                            ; 4D0B A9 03                9EF3 LDA #$03
        ldy  #83                             ; 4D0D A0 53                9EF5 STA <<3,X
        sta  (rRX),y                         ; 4D0F 91 01
        jmp  set_boss_pose                   ; 4D11 4C 9B 54             9EF7 JMP set_boss_pose
strike_b_wait:
        ldy  #74                             ; 4D14 A0 4A                9EFA DEC <<-6,X
        lda  (rRX),y                         ; 4D16 B1 01
        dec  a                               ; 4D18 3A
        sta  (rRX),y                         ; 4D19 91 01
        bne  loc_4D2F                        ; 4D1B D0 12                9EFC BNE loc_9F07
        ldy  #67                             ; 4D1D A0 43                9EFE CLR <<-$0D,X
        cla                                  ; 4D1F 62
        sta  (rRX),y                         ; 4D20 91 01
        ldy  #65                             ; 4D22 A0 41                9F00 CLR <<-$0F,X
        cla                                  ; 4D24 62
        sta  (rRX),y                         ; 4D25 91 01
        ldy  #75                             ; 4D27 A0 4B                9F02 CLR <<-5,X
        cla                                  ; 4D29 62
        sta  (rRX),y                         ; 4D2A 91 01
        jmp  boss_pose_stand                 ; 4D2C 4C 96 54             9F04 JMP boss_pose_stand
loc_4D2F:
        rts                                  ; 4D2F 60                   9F07 RTS

; ---- state 7: boss hit; thrown back, slides, shakes
boss_st_hurt:
        ldx  #<(boss_ctl_ix-80)              ; 4D30 A2 60                9F08 LDX #boss_ctl_ix
        stx  rRX                             ; 4D32 86 01
        ldx  #>(boss_ctl_ix-80)              ; 4D34 A2 32
        stx  rRX+1                           ; 4D36 86 02
        ldy  #67                             ; 4D38 A0 43                9F0B LDA <<-$0D,X
        lda  (rRX),y                         ; 4D3A B1 01
        asl  a                               ; 4D3C 0A                   9F0D LSLA
        ldx  #<(boss_st7_step_tbl-80)        ; 4D3D A2 22                9F0E LDU #boss_st7_step_tbl
        stx  rRU                             ; 4D3F 86 05
        ldx  #>(boss_st7_step_tbl-80)        ; 4D41 A2 D7
        stx  rRU+1                           ; 4D43 86 06
        clc                                  ; 4D45 18                   9F11 JMP [A,U]
        adc  #80                             ; 4D46 69 50
        tay                                  ; 4D48 A8
        lda  (rRU),y                         ; 4D49 B1 05
        sta  rJ+1                            ; 4D4B 85 0C
        iny                                  ; 4D4D C8
        lda  (rRU),y                         ; 4D4E B1 05
        sta  rJ                              ; 4D50 85 0B
        jmp  (rJ+$2000)                      ; 4D52 6C 0B 20
hurt_init:
        ldy  #68                             ; 4D55 A0 44                9F13 LDA <<-$0C,X
        lda  (rRX),y                         ; 4D57 B1 01
        ldy  #85                             ; 4D59 A0 55                9F15 STA <<5,X
        sta  (rRX),y                         ; 4D5B 91 01
        stz  rB                              ; 4D5D 64 00                9F17 LDD #$0000
        lda  #>($0000)                       ; 4D5F A9 00
        ldy  #80                             ; 4D61 A0 50                9F1A STD ,X
        sta  (rRX),y                         ; 4D63 91 01
        iny                                  ; 4D65 C8
        lda  rB                              ; 4D66 A5 00
        sta  (rRX),y                         ; 4D68 91 01
        stz  rB                              ; 4D6A 64 00                9F1C LDD #$0400
        lda  #>($0400)                       ; 4D6C A9 04
        ldx  rB                              ; 4D6E A6 00                9F1F PSHS B,A
        phx                                  ; 4D70 DA
        pha                                  ; 4D71 48
        jsr  boss_side_of_player             ; 4D72 20 78 4B             9F21 JSR boss_side_of_player
        ldx  rB                              ; 4D75 A6 00                9F24 TSTB
        php                                  ; 4D77 08                   9F25 PULS A,B
        pla                                  ; 4D78 68
        sta  rT                              ; 4D79 85 09
        pla                                  ; 4D7B 68
        plx                                  ; 4D7C FA
        stx  rB                              ; 4D7D 86 00
        ldx  rT                              ; 4D7F A6 09
        phx                                  ; 4D81 DA
        plp                                  ; 4D82 28
        bne  loc_4D9A                        ; 4D83 D0 15                9F27 BNE loc_9F2E
        eor  #$FF                            ; 4D85 49 FF                9F29 COMA   ; away from the player
        tax                                  ; 4D87 AA                   9F2A COMB
        lda  rB                              ; 4D88 A5 00
        eor  #$FF                            ; 4D8A 49 FF
        sta  rB                              ; 4D8C 85 00
        sax                                  ; 4D8E 22
        tax                                  ; 4D8F AA                   9F2B ADDD #$0001
        clc                                  ; 4D90 18
        lda  rB                              ; 4D91 A5 00
        adc  #<($0001)                       ; 4D93 69 01
        sta  rB                              ; 4D95 85 00
        txa                                  ; 4D97 8A
        adc  #>($0001)                       ; 4D98 69 00
loc_4D9A:
        ldy  #78                             ; 4D9A A0 4E                9F2E STD <<-2,X
        sta  (rRX),y                         ; 4D9C 91 01
        iny                                  ; 4D9E C8
        lda  rB                              ; 4D9F A5 00
        sta  (rRX),y                         ; 4DA1 91 01
        ldy  #67                             ; 4DA3 A0 43                9F30 INC <<-$0D,X
        lda  (rRX),y                         ; 4DA5 B1 01
        inc  a                               ; 4DA7 1A
        sta  (rRX),y                         ; 4DA8 91 01
        ldx  #<(boss_body_ix-80)             ; 4DAA A2 20                9F32 LDX #boss_body_ix
        stx  rRX                             ; 4DAC 86 01
        ldx  #>(boss_body_ix-80)             ; 4DAE A2 32
        stx  rRX+1                           ; 4DB0 86 02
        lda  #$05                            ; 4DB2 A9 05                9F35 LDA #$05
        stz  rB                              ; 4DB4 64 00                9F37 CLRB
loc_4DB6:
        ldy  #69                             ; 4DB6 A0 45                9F38 STB <<-$0B,X
        tax                                  ; 4DB8 AA
        lda  rB                              ; 4DB9 A5 00
        sta  (rRX),y                         ; 4DBB 91 01
        sax                                  ; 4DBD 22
        ldy  #71                             ; 4DBE A0 47                9F3A STB <<-9,X
        tax                                  ; 4DC0 AA
        lda  rB                              ; 4DC1 A5 00
        sta  (rRX),y                         ; 4DC3 91 01
        sax                                  ; 4DC5 22
        tax                                  ; 4DC6 AA                   9F3C LEAX <$20,X
        clc                                  ; 4DC7 18
        lda  rRX                             ; 4DC8 A5 01
        adc  #32                             ; 4DCA 69 20
        sta  rRX                             ; 4DCC 85 01
        bcc  loc_4DD2                        ; 4DCE 90 02
        inc  rRX+1                           ; 4DD0 E6 02
loc_4DD2:
        txa                                  ; 4DD2 8A
        dec  a                               ; 4DD3 3A                   9F3F DECA
        bne  loc_4DB6                        ; 4DD4 D0 E0                9F40 BNE loc_9F38
        rts                                  ; 4DD6 60                   9F42 RTS
hurt_slide:
        ldx  #<(boss_body_ix-80)             ; 4DD7 A2 20                9F43 LDX #boss_body_ix
        stx  rRX                             ; 4DD9 86 01
        ldx  #>(boss_body_ix-80)             ; 4DDB A2 32
        stx  rRX+1                           ; 4DDD 86 02
        lda  #$05                            ; 4DDF A9 05                9F46 LDA #$05
        sta  tmp_50                          ; 4DE1 8D 50 2A             9F48 STA <tmp_50
loc_4DE4:
        ldy  #69                             ; 4DE4 A0 45                9F4A LDD <<-$0C,X
        lda  (rRX),y                         ; 4DE6 B1 01
        sta  rB                              ; 4DE8 85 00
        dey                                  ; 4DEA 88
        lda  (rRX),y                         ; 4DEB B1 01
        tax                                  ; 4DED AA                   9F4C ADDD boss_vx   ; boss_vx
        clc                                  ; 4DEE 18
        lda  rB                              ; 4DEF A5 00
        adc  boss_vx+1                       ; 4DF1 6D AF 32
        sta  rB                              ; 4DF4 85 00
        txa                                  ; 4DF6 8A
        adc  boss_vx                         ; 4DF7 6D AE 32
        ldy  #68                             ; 4DFA A0 44                9F4F STD <<-$0C,X
        sta  (rRX),y                         ; 4DFC 91 01
        iny                                  ; 4DFE C8
        lda  rB                              ; 4DFF A5 00
        sta  (rRX),y                         ; 4E01 91 01
        ldy  #71                             ; 4E03 A0 47                9F51 LDD <<-$0A,X
        lda  (rRX),y                         ; 4E05 B1 01
        sta  rB                              ; 4E07 85 00
        dey                                  ; 4E09 88
        lda  (rRX),y                         ; 4E0A B1 01
        tax                                  ; 4E0C AA                   9F53 ADDD boss_ctl_ix   ; boss y velocity (same address as boss_ctl_ix)
        clc                                  ; 4E0D 18
        lda  rB                              ; 4E0E A5 00
        adc  boss_ctl_ix+1                   ; 4E10 6D B1 32
        sta  rB                              ; 4E13 85 00
        txa                                  ; 4E15 8A
        adc  boss_ctl_ix                     ; 4E16 6D B0 32
        ldy  #70                             ; 4E19 A0 46                9F56 STD <<-$0A,X
        sta  (rRX),y                         ; 4E1B 91 01
        iny                                  ; 4E1D C8
        lda  rB                              ; 4E1E A5 00
        sta  (rRX),y                         ; 4E20 91 01
        tax                                  ; 4E22 AA                   9F58 LEAX <$20,X
        clc                                  ; 4E23 18
        lda  rRX                             ; 4E24 A5 01
        adc  #32                             ; 4E26 69 20
        sta  rRX                             ; 4E28 85 01
        bcc  loc_4E2E                        ; 4E2A 90 02
        inc  rRX+1                           ; 4E2C E6 02
loc_4E2E:
        txa                                  ; 4E2E 8A
        dec  tmp_50                          ; 4E2F CE 50 2A             9F5B DEC <tmp_50
        bne  loc_4DE4                        ; 4E32 D0 B0                9F5D BNE loc_9F4A
        ldx  #<(boss_ctl_ix-80)              ; 4E34 A2 60                9F5F LDX #boss_ctl_ix
        stx  rRX                             ; 4E36 86 01
        ldx  #>(boss_ctl_ix-80)              ; 4E38 A2 32
        stx  rRX+1                           ; 4E3A 86 02
        ldy  #81                             ; 4E3C A0 51                9F62 LDD ,X
        lda  (rRX),y                         ; 4E3E B1 01
        sta  rB                              ; 4E40 85 00
        dey                                  ; 4E42 88
        lda  (rRX),y                         ; 4E43 B1 01
        tax                                  ; 4E45 AA                   9F64 SUBD #$0050
        sec                                  ; 4E46 38
        lda  rB                              ; 4E47 A5 00
        sbc  #<($0050)                       ; 4E49 E9 50
        sta  rB                              ; 4E4B 85 00
        txa                                  ; 4E4D 8A
        sbc  #>($0050)                       ; 4E4E E9 00
        ldy  #80                             ; 4E50 A0 50                9F67 STD ,X
        sta  (rRX),y                         ; 4E52 91 01
        iny                                  ; 4E54 C8
        lda  rB                              ; 4E55 A5 00
        sta  (rRX),y                         ; 4E57 91 01
        jsr  find_floor_for_object           ; 4E59 20 83 BF             9F69 JSR find_floor_for_object
        bcc  loc_4EA6                        ; 4E5C 90 48                9F6C BCC loc_9F97
        ldy  #80                             ; 4E5E A0 50                9F6E CLR ,X
        tax                                  ; 4E60 AA
        cla                                  ; 4E61 62
        sta  (rRX),y                         ; 4E62 91 01
        sax                                  ; 4E64 22
        ldy  #81                             ; 4E65 A0 51                9F70 CLR <<1,X
        tax                                  ; 4E67 AA
        cla                                  ; 4E68 62
        sta  (rRX),y                         ; 4E69 91 01
        sax                                  ; 4E6B 22
        ldy  #70                             ; 4E6C A0 46                9F72 STA <<-$0A,X
        sta  (rRX),y                         ; 4E6E 91 01
        ldy  #6                              ; 4E70 A0 06                9F74 STA <-$4A,X
        sta  (rRX),y                         ; 4E72 91 01
        sta  boss_floor_y                    ; 4E74 8D 75 32             9F77 STA boss_floor_y
        clc                                  ; 4E77 18                   9F7A ADDA #$10
        adc  #$10                            ; 4E78 69 10
        ldy  #102                            ; 4E7A A0 66                9F7C STA <$16,X
        sta  (rRX),y                         ; 4E7C 91 01
        ldy  #38                             ; 4E7E A0 26                9F7F STA <-$2A,X
        sta  (rRX),y                         ; 4E80 91 01
        sec                                  ; 4E82 38                   9F82 SUBA #$08
        sbc  #$08                            ; 4E83 E9 08
        ldy  #166                            ; 4E85 A0 A6                9F84 STA <$56,X
        sta  (rRX),y                         ; 4E87 91 01
        ldy  #68                             ; 4E89 A0 44                9F87 LDA <<-$0C,X
        lda  (rRX),y                         ; 4E8B B1 01
        ldy  #85                             ; 4E8D A0 55                9F89 SUBA <<5,X
        sec                                  ; 4E8F 38
        sbc  (rRX),y                         ; 4E90 F1 01
        clc                                  ; 4E92 18                   9F8B ADDA #$30
        adc  #$30                            ; 4E93 69 30
        cmp  #$60                            ; 4E95 C9 60                9F8D CMPA #$60   ; keep sliding until at least $30 from where it started
        bcc  loc_4EA6                        ; 4E97 90 0D                9F8F BCS loc_9F97
        lda  #$0A                            ; 4E99 A9 0A                9F91 LDA #$0A
        ldy  #74                             ; 4E9B A0 4A                9F93 STA <<-6,X
        sta  (rRX),y                         ; 4E9D 91 01
        ldy  #67                             ; 4E9F A0 43                9F95 INC <<-$0D,X
        lda  (rRX),y                         ; 4EA1 B1 01
        inc  a                               ; 4EA3 1A
        sta  (rRX),y                         ; 4EA4 91 01
loc_4EA6:
        rts                                  ; 4EA6 60                   9F97 RTS
hurt_shake:
        ldy  #74                             ; 4EA7 A0 4A                9F98 DEC <<-6,X
        lda  (rRX),y                         ; 4EA9 B1 01
        dec  a                               ; 4EAB 3A
        sta  (rRX),y                         ; 4EAC 91 01
        beq  loc_4EF3                        ; 4EAE F0 43                9F9A BEQ loc_9FB8
        ldx  #<(boss_body_ix-80)             ; 4EB0 A2 20                9F9C LDX #boss_body_ix
        stx  rRX                             ; 4EB2 86 01
        ldx  #>(boss_body_ix-80)             ; 4EB4 A2 32
        stx  rRX+1                           ; 4EB6 86 02
        lda  #$05                            ; 4EB8 A9 05                9F9F LDA #$05
        sta  tmp_50                          ; 4EBA 8D 50 2A             9FA1 STA <tmp_50
loc_4EBD:
        ldx  #$01                            ; 4EBD A2 01                9FA3 LDB #$01
        stx  rB                              ; 4EBF 86 00
        lda  frame_count_lo                  ; 4EC1 AD 20 2A             9FA5 LDA <frame_count_lo
        and  #$02                            ; 4EC4 29 02                9FA7 ANDA #$02
        bne  loc_4ED1                        ; 4EC6 D0 09                9FA9 BNE loc_9FAC
        tax                                  ; 4EC8 AA                   9FAB NEGB
        lda  rB                              ; 4EC9 A5 00
        eor  #$FF                            ; 4ECB 49 FF
        inc  a                               ; 4ECD 1A
        sta  rB                              ; 4ECE 85 00
        sax                                  ; 4ED0 22
loc_4ED1:
        ldy  #68                             ; 4ED1 A0 44                9FAC ADDB <<-$0C,X
        lda  rB                              ; 4ED3 A5 00
        clc                                  ; 4ED5 18
        adc  (rRX),y                         ; 4ED6 71 01
        sta  rB                              ; 4ED8 85 00
        ldy  #68                             ; 4EDA A0 44                9FAE STB <<-$0C,X
        lda  rB                              ; 4EDC A5 00
        sta  (rRX),y                         ; 4EDE 91 01
        tax                                  ; 4EE0 AA                   9FB0 LEAX <$20,X
        clc                                  ; 4EE1 18
        lda  rRX                             ; 4EE2 A5 01
        adc  #32                             ; 4EE4 69 20
        sta  rRX                             ; 4EE6 85 01
        bcc  loc_4EEC                        ; 4EE8 90 02
        inc  rRX+1                           ; 4EEA E6 02
loc_4EEC:
        txa                                  ; 4EEC 8A
        dec  tmp_50                          ; 4EED CE 50 2A             9FB3 DEC <tmp_50
        bne  loc_4EBD                        ; 4EF0 D0 CB                9FB5 BNE loc_9FA3
        rts                                  ; 4EF2 60                   9FB7 RTS
loc_4EF3:
        ldy  #65                             ; 4EF3 A0 41                9FB8 CLR <<-$0F,X
        cla                                  ; 4EF5 62
        sta  (rRX),y                         ; 4EF6 91 01
        ldy  #67                             ; 4EF8 A0 43                9FBA CLR <<-$0D,X
        cla                                  ; 4EFA 62
        sta  (rRX),y                         ; 4EFB 91 01
        lda  difficulty                      ; 4EFD AD 7C 2A             9FBC LDA <difficulty   ; preset exactly 7 frames below the limit tested at $A39E, whatever the difficulty
        eor  #$FF                            ; 4F00 49 FF                9FBE COMA
        and  #$1F                            ; 4F02 29 1F                9FBF ANDA #$1F
        ldy  #75                             ; 4F04 A0 4B                9FC1 STA <<-5,X
        sta  (rRX),y                         ; 4F06 91 01
        jmp  boss_pose_stand                 ; 4F08 4C 96 54             9FC3 JMP boss_pose_stand

; ---- state 8: boss defeated; flies off the screen
boss_st_defeated:
        ldy  #67                             ; 4F0B A0 43                9FC6 LDA <<-$0D,X
        lda  (rRX),y                         ; 4F0D B1 01
        asl  a                               ; 4F0F 0A                   9FC8 LSLA
        ldx  #<(boss_st8_step_tbl-80)        ; 4F10 A2 28                9FC9 LDU #boss_st8_step_tbl
        stx  rRU                             ; 4F12 86 05
        ldx  #>(boss_st8_step_tbl-80)        ; 4F14 A2 D7
        stx  rRU+1                           ; 4F16 86 06
        clc                                  ; 4F18 18                   9FCC JMP [A,U]
        adc  #80                             ; 4F19 69 50
        tay                                  ; 4F1B A8
        lda  (rRU),y                         ; 4F1C B1 05
        sta  rJ+1                            ; 4F1E 85 0C
        iny                                  ; 4F20 C8
        lda  (rRU),y                         ; 4F21 B1 05
        sta  rJ                              ; 4F23 85 0B
        jmp  (rJ+$2000)                      ; 4F25 6C 0B 20
defeated_init:
        ldx  #<($0180)                       ; 4F28 A2 80                9FCE LDD #$0180
        stx  rB                              ; 4F2A 86 00
        lda  #>($0180)                       ; 4F2C A9 01
        ldx  pl_facing                       ; 4F2E AE 0D 31             9FD1 TST pl_facing
        beq  loc_4F48                        ; 4F31 F0 15                9FD4 BEQ loc_9FDB
        eor  #$FF                            ; 4F33 49 FF                9FD6 COMA
        tax                                  ; 4F35 AA                   9FD7 COMB
        lda  rB                              ; 4F36 A5 00
        eor  #$FF                            ; 4F38 49 FF
        sta  rB                              ; 4F3A 85 00
        sax                                  ; 4F3C 22
        tax                                  ; 4F3D AA                   9FD8 ADDD #$0001
        clc                                  ; 4F3E 18
        lda  rB                              ; 4F3F A5 00
        adc  #<($0001)                       ; 4F41 69 01
        sta  rB                              ; 4F43 85 00
        txa                                  ; 4F45 8A
        adc  #>($0001)                       ; 4F46 69 00
loc_4F48:
        ldy  #78                             ; 4F48 A0 4E                9FDB STD <<-2,X
        sta  (rRX),y                         ; 4F4A 91 01
        iny                                  ; 4F4C C8
        lda  rB                              ; 4F4D A5 00
        sta  (rRX),y                         ; 4F4F 91 01
        ldy  #67                             ; 4F51 A0 43                9FDD INC <<-$0D,X
        lda  (rRX),y                         ; 4F53 B1 01
        inc  a                               ; 4F55 1A
        sta  (rRX),y                         ; 4F56 91 01
        ldx  #<($02C0)                       ; 4F58 A2 C0                9FDF LDD #$02C0
        stx  rB                              ; 4F5A 86 00
        lda  #>($02C0)                       ; 4F5C A9 02
        ldy  #80                             ; 4F5E A0 50                9FE2 STD ,X
        sta  (rRX),y                         ; 4F60 91 01
        iny                                  ; 4F62 C8
        lda  rB                              ; 4F63 A5 00
        sta  (rRX),y                         ; 4F65 91 01
        ldx  rRX                             ; 4F67 A6 01                9FE4 PSHS X
        phx                                  ; 4F69 DA
        ldx  rRX+1                           ; 4F6A A6 02
        phx                                  ; 4F6C DA
        jsr  boss_pose_stand                 ; 4F6D 20 96 54             9FE6 JSR boss_pose_stand
        plx                                  ; 4F70 FA                   9FE9 PULS X
        stx  rRX+1                           ; 4F71 86 02
        plx                                  ; 4F73 FA
        stx  rRX                             ; 4F74 86 01
        ldy  #68                             ; 4F76 A0 44                9FEB LDA <<-$0C,X
        lda  (rRX),y                         ; 4F78 B1 01
        sec                                  ; 4F7A 38                   9FED SUBA #$07
        sbc  #$07                            ; 4F7B E9 07
        ldy  #70                             ; 4F7D A0 46                9FEF LDB <<-$0A,X
        tax                                  ; 4F7F AA
        lda  (rRX),y                         ; 4F80 B1 01
        sta  rB                              ; 4F82 85 00
        sax                                  ; 4F84 22
        tax                                  ; 4F85 AA                   9FF1 ADDB #$26
        lda  rB                              ; 4F86 A5 00
        clc                                  ; 4F88 18
        adc  #$26                            ; 4F89 69 26
        sta  rB                              ; 4F8B 85 00
        sax                                  ; 4F8D 22
        tax                                  ; 4F8E AA                   9FF3 TFR D,U
        sec                                  ; 4F8F 38
        lda  rB                              ; 4F90 A5 00
        sbc  #80                             ; 4F92 E9 50
        sta  rRU                             ; 4F94 85 05
        txa                                  ; 4F96 8A
        sbc  #0                              ; 4F97 E9 00
        sta  rRU+1                           ; 4F99 85 06
        lda  #$08                            ; 4F9B A9 08                9FF5 LDA #$08
        jmp  award_points_at                 ; 4F9D 4C 30 8D             9FF7 JMP award_points_at   ; score popup above the boss
defeated_fly:
        ldy  #69                             ; 4FA0 A0 45                9FFA LDD <<-$0C,X
        lda  (rRX),y                         ; 4FA2 B1 01
        sta  rB                              ; 4FA4 85 00
        dey                                  ; 4FA6 88
        lda  (rRX),y                         ; 4FA7 B1 01
        ldy  #79                             ; 4FA9 A0 4F                9FFC ADDD <<-2,X
        tax                                  ; 4FAB AA
        clc                                  ; 4FAC 18
        lda  rB                              ; 4FAD A5 00
        adc  (rRX),y                         ; 4FAF 71 01
        sta  rB                              ; 4FB1 85 00
        txa                                  ; 4FB3 8A
        dey                                  ; 4FB4 88
        adc  (rRX),y                         ; 4FB5 71 01
        ldy  #68                             ; 4FB7 A0 44                9FFE STD <<-$0C,X
        sta  (rRX),y                         ; 4FB9 91 01
        iny                                  ; 4FBB C8
        lda  rB                              ; 4FBC A5 00
        sta  (rRX),y                         ; 4FBE 91 01
        ldy  #68                             ; 4FC0 A0 44                A000 LDA <<-$0C,X
        lda  (rRX),y                         ; 4FC2 B1 01
        sec                                  ; 4FC4 38                   A002 SUBA #$07
        sbc  #$07                            ; 4FC5 E9 07
        cmp  #$02                            ; 4FC7 C9 02                A004 CMPA #$02
        bcc  remove_boss                     ; 4FC9 90 2E                A006 BLS remove_boss
        beq  remove_boss                     ; 4FCB F0 2C
        cmp  #$FE                            ; 4FCD C9 FE                A008 CMPA #$FE
        bcs  remove_boss                     ; 4FCF B0 28                A00A BCC remove_boss
        ldy  #71                             ; 4FD1 A0 47                A00C LDD <<-$0A,X
        lda  (rRX),y                         ; 4FD3 B1 01
        sta  rB                              ; 4FD5 85 00
        dey                                  ; 4FD7 88
        lda  (rRX),y                         ; 4FD8 B1 01
        ldy  #81                             ; 4FDA A0 51                A00E ADDD ,X
        tax                                  ; 4FDC AA
        clc                                  ; 4FDD 18
        lda  rB                              ; 4FDE A5 00
        adc  (rRX),y                         ; 4FE0 71 01
        sta  rB                              ; 4FE2 85 00
        txa                                  ; 4FE4 8A
        dey                                  ; 4FE5 88
        adc  (rRX),y                         ; 4FE6 71 01
        ldy  #70                             ; 4FE8 A0 46                A010 STD <<-$0A,X
        sta  (rRX),y                         ; 4FEA 91 01
        iny                                  ; 4FEC C8
        tax                                  ; 4FED AA
        lda  rB                              ; 4FEE A5 00
        sta  (rRX),y                         ; 4FF0 91 01
        sax                                  ; 4FF2 22
        cmp  #$08                            ; 4FF3 C9 08                A012 CMPA #$08
        beq  remove_boss                     ; 4FF5 F0 02                A014 BHI loc_A034
        bcs  loc_502C                        ; 4FF7 B0 33
remove_boss:
        ldx  #<(spr3260_on-80)               ; 4FF9 A2 10                A016 LDX #spr3260_on
        stx  rRX                             ; 4FFB 86 01
        ldx  #>(spr3260_on-80)               ; 4FFD A2 32
        stx  rRX+1                           ; 4FFF 86 02
        ldx  #<($00A0)                       ; 5001 A2 A0                A019 LDD #$00A0
        stx  rB                              ; 5003 86 00
        lda  #>($00A0)                       ; 5005 A9 00
loc_5007:
        ldy  #80                             ; 5007 A0 50                A01C STA ,X+
        sta  (rRX),y                         ; 5009 91 01
        inc  rRX                             ; 500B E6 01
        bne  loc_5011                        ; 500D D0 02
        inc  rRX+1                           ; 500F E6 02
loc_5011:
        dec  rB                              ; 5011 C6 00                A01E DECB
        bne  loc_5007                        ; 5013 D0 F2                A01F BNE loc_A01C
        stz  boss_round                      ; 5015 9C 98 2A             A021 CLR <boss_round
        lda  enemies_left                    ; 5018 AD 87 2A             A023 LDA <enemies_left   ; return 0..2 enemies to the spawn queue
        cmp  #$03                            ; 501B C9 03                A025 CMPA #$03
        bcc  loc_502B                        ; 501D 90 0C                A027 BLS loc_A033
        beq  loc_502B                        ; 501F F0 0A
        cmp  #$04                            ; 5021 C9 04                A029 CMPA #$04
        beq  loc_5028                        ; 5023 F0 03                A02B BEQ loc_A030
        inc  spawn_pending                   ; 5025 EE 66 30             A02D INC spawn_pending
loc_5028:
        inc  spawn_pending                   ; 5028 EE 66 30             A030 INC spawn_pending
loc_502B:
        rts                                  ; 502B 60                   A033 RTS
loc_502C:
        ldy  #81                             ; 502C A0 51                A034 LDD ,X
        lda  (rRX),y                         ; 502E B1 01
        sta  rB                              ; 5030 85 00
        dey                                  ; 5032 88
        lda  (rRX),y                         ; 5033 B1 01
        tax                                  ; 5035 AA                   A036 SUBD #$0030
        sec                                  ; 5036 38
        lda  rB                              ; 5037 A5 00
        sbc  #<($0030)                       ; 5039 E9 30
        sta  rB                              ; 503B 85 00
        txa                                  ; 503D 8A
        sbc  #>($0030)                       ; 503E E9 00
        ldy  #80                             ; 5040 A0 50                A039 STD ,X
        sta  (rRX),y                         ; 5042 91 01
        iny                                  ; 5044 C8
        lda  rB                              ; 5045 A5 00
        sta  (rRX),y                         ; 5047 91 01
        ldy  #70                             ; 5049 A0 46                A03B LDA <<-$0A,X
        lda  (rRX),y                         ; 504B B1 01
        ldy  #68                             ; 504D A0 44                A03D LDB <<-$0C,X
        tax                                  ; 504F AA
        lda  (rRX),y                         ; 5050 B1 01
        sta  rB                              ; 5052 85 00
        sax                                  ; 5054 22
        tax                                  ; 5055 AA                   A03F SUBB #$10
        lda  rB                              ; 5056 A5 00
        sec                                  ; 5058 38
        sbc  #$10                            ; 5059 E9 10
        sta  rB                              ; 505B 85 00
        sax                                  ; 505D 22
        ldx  #<(boss_body_ix-80)             ; 505E A2 20                A041 LDX #boss_body_ix
        stx  rRX                             ; 5060 86 01
        ldx  #>(boss_body_ix-80)             ; 5062 A2 32
        stx  rRX+1                           ; 5064 86 02
        ldy  #70                             ; 5066 A0 46                A044 STA <<-$0A,X
        sta  (rRX),y                         ; 5068 91 01
        ldy  #68                             ; 506A A0 44                A046 STB <<-$0C,X
        lda  rB                              ; 506C A5 00
        sta  (rRX),y                         ; 506E 91 01
        jmp  place_boss_sprites              ; 5070 4C 98 45             A048 JMP place_boss_sprites

; ---- state 9: weapon attack A, sprites extending in front of the boss
; Seen at runtime: the stage 3 and stage 5 bosses breathing fire (3 flame parts, growing per frame).
boss_st_weapon_a:
        ldy  #67                             ; 5073 A0 43                A04B LDA <<-$0D,X
        lda  (rRX),y                         ; 5075 B1 01
        asl  a                               ; 5077 0A                   A04D LSLA
        ldx  #<(boss_st9_step_tbl-80)        ; 5078 A2 2C                A04E LDU #boss_st9_step_tbl
        stx  rRU                             ; 507A 86 05
        ldx  #>(boss_st9_step_tbl-80)        ; 507C A2 D7
        stx  rRU+1                           ; 507E 86 06
        clc                                  ; 5080 18                   A051 JMP [A,U]
        adc  #80                             ; 5081 69 50
        tay                                  ; 5083 A8
        lda  (rRU),y                         ; 5084 B1 05
        sta  rJ+1                            ; 5086 85 0C
        iny                                  ; 5088 C8
        lda  (rRU),y                         ; 5089 B1 05
        sta  rJ                              ; 508B 85 0B
        jmp  (rJ+$2000)                      ; 508D 6C 0B 20
weapon_a_frame0:
        jsr  boss_side_of_player             ; 5090 20 78 4B             A053 JSR boss_side_of_player
        ldy  #77                             ; 5093 A0 4D                A056 STB <<-3,X
        lda  rB                              ; 5095 A5 00
        sta  (rRX),y                         ; 5097 91 01
        lda  #$04                            ; 5099 A9 04                A058 LDA #$04
        ldy  #74                             ; 509B A0 4A                A05A STA <<-6,X
        sta  (rRX),y                         ; 509D 91 01
        sta  shot0_borrowed                  ; 509F 8D 59 33             A05C STA shot0_borrowed   ; colour of hazard record $3350
        ldy  #67                             ; 50A2 A0 43                A05F INC <<-$0D,X
        lda  (rRX),y                         ; 50A4 B1 01
        inc  a                               ; 50A6 1A
        sta  (rRX),y                         ; 50A7 91 01
        jsr  boss_pose_stand                 ; 50A9 20 96 54             A061 JSR boss_pose_stand
        stz  rB                              ; 50AC 64 00                A064 CLRB

; ---- draw_weapon_a: B = frame, Y = 3 sprite codes per frame; records $32E0, $3300, $3340
; Note: the entry from $A053 does not load Y (still $3270 from set_boss_pose), unlike the
; other two frames (original bug, seen at runtime: codes 0,0,0 instead of 65,00,00, first flame frame missing)
draw_weapon_a:
        ldx  rB                              ; 50AE A6 00                A065 STB <tmp_51
        stx  tmp_51                          ; 50B0 8E 51 2A
        ldx  #<(spr32E0_ix-80)               ; 50B3 A2 A0                A067 LDU #spr32E0_ix
        stx  rRU                             ; 50B5 86 05
        ldx  #>(spr32E0_ix-80)               ; 50B7 A2 32
        stx  rRU+1                           ; 50B9 86 06
        ldx  #<(boss_ctl_ix-80)              ; 50BB A2 60                A06A LDX #boss_ctl_ix
        stx  rRX                             ; 50BD 86 01
        ldx  #>(boss_ctl_ix-80)              ; 50BF A2 32
        stx  rRX+1                           ; 50C1 86 02
        lda  #$10                            ; 50C3 A9 10                A06D LDA #$10
        ldx  #$80                            ; 50C5 A2 80                A06F LDB #$80
        stx  rB                              ; 50C7 86 00
        ldx  boss_dir                        ; 50C9 AE AD 32             A071 TST boss_dir
        beq  loc_50D3                        ; 50CC F0 05                A074 BEQ loc_A078
        stz  rB                              ; 50CE 64 00                A076 CLRB
        eor  #$FF                            ; 50D0 49 FF                A077 NEGA
        inc  a                               ; 50D2 1A
loc_50D3:
        sta  tmp_50                          ; 50D3 8D 50 2A             A078 STA <tmp_50
        lda  #$0C                            ; 50D6 A9 0C                A07A LDA #$0C
        ldx  boss_dir                        ; 50D8 AE AD 32             A07C TST boss_dir
        beq  loc_50E0                        ; 50DB F0 03                A07F BEQ loc_A082
        eor  #$FF                            ; 50DD 49 FF                A081 NEGA
        inc  a                               ; 50DF 1A
loc_50E0:
        sta  tmp_52                          ; 50E0 8D 52 2A             A082 STA <tmp_52
        ldy  #68                             ; 50E3 A0 44                A084 LDA <<-$0C,X
        lda  (rRX),y                         ; 50E5 B1 01
        sec                                  ; 50E7 38                   A086 SUBA #$07
        sbc  #$07                            ; 50E8 E9 07
        clc                                  ; 50EA 18                   A088 ADDA <tmp_52
        adc  tmp_52                          ; 50EB 6D 52 2A
        ldy  #68                             ; 50EE A0 44                A08A STA <<-$0C,U
        sta  (rRU),y                         ; 50F0 91 05
        ldy  #64                             ; 50F2 A0 40                A08C STA <<-$10,U
        sta  (rRU),y                         ; 50F4 91 05
        clc                                  ; 50F6 18                   A08E ADDA <tmp_50
        adc  tmp_50                          ; 50F7 6D 50 2A
        ldy  #100                            ; 50FA A0 64                A090 STA <$14,U
        sta  (rRU),y                         ; 50FC 91 05
        ldy  #96                             ; 50FE A0 60                A093 STA <$10,U
        sta  (rRU),y                         ; 5100 91 05
        clc                                  ; 5102 18                   A096 ADDA <tmp_50
        adc  tmp_50                          ; 5103 6D 50 2A
        ldy  #164                            ; 5106 A0 A4                A098 STA <$54,U
        sta  (rRU),y                         ; 5108 91 05
        ldy  #160                            ; 510A A0 A0                A09B STA <$50,U
        sta  (rRU),y                         ; 510C 91 05
        ldy  #70                             ; 510E A0 46                A09E LDA <<-$0A,X
        lda  (rRX),y                         ; 5110 B1 01
        clc                                  ; 5112 18                   A0A0 ADDA #$0E
        adc  #$0E                            ; 5113 69 0E
        ldy  #70                             ; 5115 A0 46                A0A2 STA <<-$0A,U
        sta  (rRU),y                         ; 5117 91 05
        ldy  #102                            ; 5119 A0 66                A0A4 STA <$16,U
        sta  (rRU),y                         ; 511B 91 05
        ldy  #166                            ; 511D A0 A6                A0A7 STA <$56,U
        sta  (rRU),y                         ; 511F 91 05
        ldx  rRU                             ; 5121 A6 05                A0AA PSHS U
        phx                                  ; 5123 DA
        ldx  rRU+1                           ; 5124 A6 06
        phx                                  ; 5126 DA
        ldx  #<(boss_part_attr_tbl-80)       ; 5127 A2 34                A0AC LDU #boss_part_attr_tbl
        stx  rRU                             ; 5129 86 05
        ldx  #>(boss_part_attr_tbl-80)       ; 512B A2 D7
        stx  rRU+1                           ; 512D 86 06
        lda  stage_in_loop                   ; 512F AD 79 2A             A0AF LDA <stage_in_loop
        tax                                  ; 5132 AA                   A0B1 ORB A,U
        clc                                  ; 5133 18
        adc  #80                             ; 5134 69 50
        tay                                  ; 5136 A8
        txa                                  ; 5137 8A
        lda  rB                              ; 5138 A5 00
        ora  (rRU),y                         ; 513A 11 05
        sta  rB                              ; 513C 85 00
        plx                                  ; 513E FA                   A0B3 PULS U
        stx  rRU+1                           ; 513F 86 06
        plx                                  ; 5141 FA
        stx  rRU                             ; 5142 86 05
        ldx  rB                              ; 5144 A6 00                A0B5 PSHS B
        phx                                  ; 5146 DA
        ldx  tmp_51                          ; 5147 AE 51 2A             A0B7 LDB <tmp_51
        stx  rB                              ; 514A 86 00
        lda  #$03                            ; 514C A9 03                A0B9 LDA #$03
        jsr  mul8                            ; 514E 20 D4 E5             A0BB MUL
        lda  rB                              ; 5151 A5 00                A0BC LEAY B,Y
        clx                                  ; 5153 82
        ora  #0                              ; 5154 09 00
        bpl  loc_5159                        ; 5156 10 01
        dex                                  ; 5158 CA
loc_5159:
        clc                                  ; 5159 18
        adc  rRY                             ; 515A 65 03
        sta  rRY                             ; 515C 85 03
        txa                                  ; 515E 8A
        adc  rRY+1                           ; 515F 65 04
        sta  rRY+1                           ; 5161 85 04
        plx                                  ; 5163 FA                   A0BE PULS B
        stx  rB                              ; 5164 86 00
        ldy  #80                             ; 5166 A0 50                A0C0 LDA ,Y+
        lda  (rRY),y                         ; 5168 B1 03
        inc  rRY                             ; 516A E6 03
        bne  loc_5170                        ; 516C D0 02
        inc  rRY+1                           ; 516E E6 04
loc_5170:
        ldy  #72                             ; 5170 A0 48                A0C2 STD <<-8,U
        sta  (rRU),y                         ; 5172 91 05
        iny                                  ; 5174 C8
        tax                                  ; 5175 AA
        lda  rB                              ; 5176 A5 00
        sta  (rRU),y                         ; 5178 91 05
        sax                                  ; 517A 22
        ora  #0                              ; 517B 09 00                A0C4 TSTA
        bne  loc_5184                        ; 517D D0 05                A0C5 BNE loc_A0C9
        ldy  #64                             ; 517F A0 40                A0C7 CLR <<-$10,U   ; code 0: sprite off
        cla                                  ; 5181 62
        sta  (rRU),y                         ; 5182 91 05
loc_5184:
        ldy  #80                             ; 5184 A0 50                A0C9 LDA ,Y+
        lda  (rRY),y                         ; 5186 B1 03
        inc  rRY                             ; 5188 E6 03
        bne  loc_518E                        ; 518A D0 02
        inc  rRY+1                           ; 518C E6 04
loc_518E:
        ldy  #104                            ; 518E A0 68                A0CB STD <$18,U
        sta  (rRU),y                         ; 5190 91 05
        iny                                  ; 5192 C8
        tax                                  ; 5193 AA
        lda  rB                              ; 5194 A5 00
        sta  (rRU),y                         ; 5196 91 05
        sax                                  ; 5198 22
        ora  #0                              ; 5199 09 00                A0CE TSTA
        bne  loc_51A2                        ; 519B D0 05                A0CF BNE loc_A0D4
        ldy  #96                             ; 519D A0 60                A0D1 CLR <$10,U
        cla                                  ; 519F 62
        sta  (rRU),y                         ; 51A0 91 05
loc_51A2:
        ldy  #80                             ; 51A2 A0 50                A0D4 LDA ,Y
        lda  (rRY),y                         ; 51A4 B1 03
        ldy  #168                            ; 51A6 A0 A8                A0D6 STD <$58,U
        sta  (rRU),y                         ; 51A8 91 05
        iny                                  ; 51AA C8
        tax                                  ; 51AB AA
        lda  rB                              ; 51AC A5 00
        sta  (rRU),y                         ; 51AE 91 05
        sax                                  ; 51B0 22
        ora  #0                              ; 51B1 09 00                A0D9 TSTA
        bne  loc_51BA                        ; 51B3 D0 05                A0DA BNE loc_A0DF
        ldy  #160                            ; 51B5 A0 A0                A0DC CLR <$50,U
        cla                                  ; 51B7 62
        sta  (rRU),y                         ; 51B8 91 05
loc_51BA:
        jmp  snd_sfx_09                      ; 51BA 4C F8 F8             A0DF JMP snd_sfx_09
weapon_a_frame1:
        ldy  #74                             ; 51BD A0 4A                A0E2 DEC <<-6,X
        lda  (rRX),y                         ; 51BF B1 01
        dec  a                               ; 51C1 3A
        sta  (rRX),y                         ; 51C2 91 01
        bne  loc_51E2                        ; 51C4 D0 1C                A0E4 BNE loc_A0F5
        lda  #$04                            ; 51C6 A9 04                A0E6 LDA #$04
        ldy  #74                             ; 51C8 A0 4A                A0E8 STA <<-6,X
        sta  (rRX),y                         ; 51CA 91 01
        ldy  #67                             ; 51CC A0 43                A0EA INC <<-$0D,X
        lda  (rRX),y                         ; 51CE B1 01
        inc  a                               ; 51D0 1A
        sta  (rRX),y                         ; 51D1 91 01
        ldx  #<(boss_st9_parts-80)           ; 51D3 A2 39                A0EC LDY #boss_st9_parts
        stx  rRY                             ; 51D5 86 03
        ldx  #>(boss_st9_parts-80)           ; 51D7 A2 D7
        stx  rRY+1                           ; 51D9 86 04
        ldx  #$01                            ; 51DB A2 01                A0F0 LDB #$01
        stx  rB                              ; 51DD 86 00
        jmp  draw_weapon_a                   ; 51DF 4C AE 50             A0F2 JMP draw_weapon_a
loc_51E2:
        rts                                  ; 51E2 60                   A0F5 RTS
weapon_a_frame2:
        ldy  #74                             ; 51E3 A0 4A                A0F6 DEC <<-6,X
        lda  (rRX),y                         ; 51E5 B1 01
        dec  a                               ; 51E7 3A
        sta  (rRX),y                         ; 51E8 91 01
        bne  loc_5208                        ; 51EA D0 1C                A0F8 BNE loc_A109
        lda  #$18                            ; 51EC A9 18                A0FA LDA #$18
        ldy  #74                             ; 51EE A0 4A                A0FC STA <<-6,X
        sta  (rRX),y                         ; 51F0 91 01
        ldy  #67                             ; 51F2 A0 43                A0FE INC <<-$0D,X
        lda  (rRX),y                         ; 51F4 B1 01
        inc  a                               ; 51F6 1A
        sta  (rRX),y                         ; 51F7 91 01
        ldx  #<(boss_st9_parts-80)           ; 51F9 A2 39                A100 LDY #boss_st9_parts
        stx  rRY                             ; 51FB 86 03
        ldx  #>(boss_st9_parts-80)           ; 51FD A2 D7
        stx  rRY+1                           ; 51FF 86 04
        ldx  #$02                            ; 5201 A2 02                A104 LDB #$02
        stx  rB                              ; 5203 86 00
        jmp  draw_weapon_a                   ; 5205 4C AE 50             A106 JMP draw_weapon_a
loc_5208:
        rts                                  ; 5208 60                   A109 RTS
weapon_a_end:
        ldy  #74                             ; 5209 A0 4A                A10A DEC <<-6,X
        lda  (rRX),y                         ; 520B B1 01
        dec  a                               ; 520D 3A
        sta  (rRX),y                         ; 520E 91 01
        bne  loc_522B                        ; 5210 D0 19                A10C BNE loc_A121
        cla                                  ; 5212 62                   A10E CLRA
        ldy  #65                             ; 5213 A0 41                A10F STA <<-$0F,X
        sta  (rRX),y                         ; 5215 91 01
        ldy  #75                             ; 5217 A0 4B                A111 STA <<-5,X
        sta  (rRX),y                         ; 5219 91 01
        ldy  #67                             ; 521B A0 43                A113 STA <<-$0D,X
        sta  (rRX),y                         ; 521D 91 01
        sta  flyby_sprite                    ; 521F 8D E0 32             A115 STA flyby_sprite
        sta  flyby_sprite2                   ; 5222 8D 00 33             A118 STA flyby_sprite2
        sta  spr3340_on                      ; 5225 8D 40 33             A11B STA spr3340_on
        sta  shot0_borrowed                  ; 5228 8D 59 33             A11E STA shot0_borrowed
loc_522B:
        rts                                  ; 522B 60                   A121 RTS

; ---- state $0A: longer and faster jump kick
boss_st_long_jump:
        ldy  #67                             ; 522C A0 43                A122 LDA <<-$0D,X
        lda  (rRX),y                         ; 522E B1 01
        asl  a                               ; 5230 0A                   A124 LSLA
        ldx  #<(boss_st10_step_tbl-80)       ; 5231 A2 42                A125 LDU #boss_st10_step_tbl
        stx  rRU                             ; 5233 86 05
        ldx  #>(boss_st10_step_tbl-80)       ; 5235 A2 D7
        stx  rRU+1                           ; 5237 86 06
        clc                                  ; 5239 18                   A128 JMP [A,U]
        adc  #80                             ; 523A 69 50
        tay                                  ; 523C A8
        lda  (rRU),y                         ; 523D B1 05
        sta  rJ+1                            ; 523F 85 0C
        iny                                  ; 5241 C8
        lda  (rRU),y                         ; 5242 B1 05
        sta  rJ                              ; 5244 85 0B
        jmp  (rJ+$2000)                      ; 5246 6C 0B 20
long_jump_init:
        jsr  boss_side_of_player             ; 5249 20 78 4B             A12A JSR boss_side_of_player
        ldy  #77                             ; 524C A0 4D                A12D STB <<-3,X
        lda  rB                              ; 524E A5 00
        sta  (rRX),y                         ; 5250 91 01
        ldy  #67                             ; 5252 A0 43                A12F INC <<-$0D,X
        lda  (rRX),y                         ; 5254 B1 01
        inc  a                               ; 5256 1A
        sta  (rRX),y                         ; 5257 91 01
        ldx  #<($0220)                       ; 5259 A2 20                A131 LDD #$0220
        stx  rB                              ; 525B 86 00
        lda  #>($0220)                       ; 525D A9 02
        ldy  #80                             ; 525F A0 50                A134 STD ,X
        sta  (rRX),y                         ; 5261 91 01
        iny                                  ; 5263 C8
        lda  rB                              ; 5264 A5 00
        sta  (rRX),y                         ; 5266 91 01
        lda  #$04                            ; 5268 A9 04                A136 LDA #$04
        ldy  #83                             ; 526A A0 53                A138 STA <<3,X
        sta  (rRX),y                         ; 526C 91 01
        jmp  set_boss_pose                   ; 526E 4C 9B 54             A13A JMP set_boss_pose
long_jump_fly:
        ldx  #<($0280)                       ; 5271 A2 80                A13D LDD #$0280
        stx  rB                              ; 5273 86 00
        lda  #>($0280)                       ; 5275 A9 02
        ldy  #77                             ; 5277 A0 4D                A140 TST <<-3,X
        tax                                  ; 5279 AA
        lda  (rRX),y                         ; 527A B1 01
        sax                                  ; 527C 22
        beq  loc_5294                        ; 527D F0 15                A142 BEQ loc_A149
        eor  #$FF                            ; 527F 49 FF                A144 COMA
        tax                                  ; 5281 AA                   A145 COMB
        lda  rB                              ; 5282 A5 00
        eor  #$FF                            ; 5284 49 FF
        sta  rB                              ; 5286 85 00
        sax                                  ; 5288 22
        tax                                  ; 5289 AA                   A146 ADDD #$0001
        clc                                  ; 528A 18
        lda  rB                              ; 528B A5 00
        adc  #<($0001)                       ; 528D 69 01
        sta  rB                              ; 528F 85 00
        txa                                  ; 5291 8A
        adc  #>($0001)                       ; 5292 69 00
loc_5294:
        ldy  #69                             ; 5294 A0 45                A149 ADDD <<-$0C,X
        tax                                  ; 5296 AA
        clc                                  ; 5297 18
        lda  rB                              ; 5298 A5 00
        adc  (rRX),y                         ; 529A 71 01
        sta  rB                              ; 529C 85 00
        txa                                  ; 529E 8A
        dey                                  ; 529F 88
        adc  (rRX),y                         ; 52A0 71 01
        ldy  #68                             ; 52A2 A0 44                A14B STD <<-$0C,X
        sta  (rRX),y                         ; 52A4 91 01
        iny                                  ; 52A6 C8
        lda  rB                              ; 52A7 A5 00
        sta  (rRX),y                         ; 52A9 91 01
        ldy  #80                             ; 52AB A0 50                A14D LDA ,X
        lda  (rRX),y                         ; 52AD B1 01
        bmi  loc_52B4                        ; 52AF 30 03                A14F LBPL boss_jump_fall
        jmp  boss_jump_fall                  ; 52B1 4C CE 4B
loc_52B4:
        lda  #$01                            ; 52B4 A9 01                A153 LDA #$01
        ldy  #83                             ; 52B6 A0 53                A155 STA <<3,X
        sta  (rRX),y                         ; 52B8 91 01
        ldx  rRX                             ; 52BA A6 01                A157 PSHS X
        phx                                  ; 52BC DA
        ldx  rRX+1                           ; 52BD A6 02
        phx                                  ; 52BF DA
        jsr  set_boss_pose                   ; 52C0 20 9B 54             A159 JSR set_boss_pose
        plx                                  ; 52C3 FA                   A15C PULS X
        stx  rRX+1                           ; 52C4 86 02
        plx                                  ; 52C6 FA
        stx  rRX                             ; 52C7 86 01
        jmp  boss_jump_fall                  ; 52C9 4C CE 4B             A15E JMP boss_jump_fall

; ---- state $0B: stage 4 boss throws an iron ball on a chain (up to 3 links)
boss_st_weapon_b:
        ldy  #67                             ; 52CC A0 43                A161 LDA <<-$0D,X
        lda  (rRX),y                         ; 52CE B1 01
        asl  a                               ; 52D0 0A                   A163 LSLA
        ldx  #<(boss_st11_step_tbl-80)       ; 52D1 A2 46                A164 LDU #boss_st11_step_tbl
        stx  rRU                             ; 52D3 86 05
        ldx  #>(boss_st11_step_tbl-80)       ; 52D5 A2 D7
        stx  rRU+1                           ; 52D7 86 06
        clc                                  ; 52D9 18                   A167 JMP [A,U]
        adc  #80                             ; 52DA 69 50
        tay                                  ; 52DC A8
        lda  (rRU),y                         ; 52DD B1 05
        sta  rJ+1                            ; 52DF 85 0C
        iny                                  ; 52E1 C8
        lda  (rRU),y                         ; 52E2 B1 05
        sta  rJ                              ; 52E4 85 0B
        jmp  (rJ+$2000)                      ; 52E6 6C 0B 20
weapon_b_frame0:
        jsr  boss_side_of_player             ; 52E9 20 78 4B             A169 JSR boss_side_of_player
        ldy  #77                             ; 52EC A0 4D                A16C STB <<-3,X
        lda  rB                              ; 52EE A5 00
        sta  (rRX),y                         ; 52F0 91 01
        lda  #$04                            ; 52F2 A9 04                A16E LDA #$04
        ldy  #74                             ; 52F4 A0 4A                A170 STA <<-6,X
        sta  (rRX),y                         ; 52F6 91 01
        sta  shot0_borrowed                  ; 52F8 8D 59 33             A172 STA shot0_borrowed
        ldy  #67                             ; 52FB A0 43                A175 INC <<-$0D,X
        lda  (rRX),y                         ; 52FD B1 01
        inc  a                               ; 52FF 1A
        sta  (rRX),y                         ; 5300 91 01
        lda  #$03                            ; 5302 A9 03                A177 LDA #$03
        ldy  #83                             ; 5304 A0 53                A179 STA <<3,X
        sta  (rRX),y                         ; 5306 91 01
        jsr  set_boss_pose                   ; 5308 20 9B 54             A17B JSR set_boss_pose
        stz  rB                              ; 530B 64 00                A17E CLRB
draw_weapon_b:
        ldx  rB                              ; 530D A6 00                A17F STB <tmp_51
        stx  tmp_51                          ; 530F 8E 51 2A
        ldx  #<(spr32E0_ix-80)               ; 5312 A2 A0                A181 LDU #spr32E0_ix
        stx  rRU                             ; 5314 86 05
        ldx  #>(spr32E0_ix-80)               ; 5316 A2 32
        stx  rRU+1                           ; 5318 86 06
        ldx  #<(boss_ctl_ix-80)              ; 531A A2 60                A184 LDX #boss_ctl_ix
        stx  rRX                             ; 531C 86 01
        ldx  #>(boss_ctl_ix-80)              ; 531E A2 32
        stx  rRX+1                           ; 5320 86 02
        ldx  #<(boss_st11_parts-80)          ; 5322 A2 4E                A187 LDY #boss_st11_parts
        stx  rRY                             ; 5324 86 03
        ldx  #>(boss_st11_parts-80)          ; 5326 A2 D7
        stx  rRY+1                           ; 5328 86 04
        lda  #$10                            ; 532A A9 10                A18B LDA #$10
        ldx  #$80                            ; 532C A2 80                A18D LDB #$80
        stx  rB                              ; 532E 86 00
        ldx  boss_dir                        ; 5330 AE AD 32             A18F TST boss_dir
        beq  loc_533A                        ; 5333 F0 05                A192 BEQ loc_A196
        stz  rB                              ; 5335 64 00                A194 CLRB
        eor  #$FF                            ; 5337 49 FF                A195 NEGA
        inc  a                               ; 5339 1A
loc_533A:
        sta  tmp_50                          ; 533A 8D 50 2A             A196 STA <tmp_50
        lda  #$17                            ; 533D A9 17                A198 LDA #$17
        ldx  boss_dir                        ; 533F AE AD 32             A19A TST boss_dir
        beq  loc_5347                        ; 5342 F0 03                A19D BEQ loc_A1A0
        eor  #$FF                            ; 5344 49 FF                A19F NEGA
        inc  a                               ; 5346 1A
loc_5347:
        sta  tmp_52                          ; 5347 8D 52 2A             A1A0 STA <tmp_52
        ldy  #68                             ; 534A A0 44                A1A2 LDA <<-$0C,X
        lda  (rRX),y                         ; 534C B1 01
        sec                                  ; 534E 38                   A1A4 SUBA #$07
        sbc  #$07                            ; 534F E9 07
        clc                                  ; 5351 18                   A1A6 ADDA <tmp_52
        adc  tmp_52                          ; 5352 6D 52 2A
        ldy  #68                             ; 5355 A0 44                A1A8 STA <<-$0C,U
        sta  (rRU),y                         ; 5357 91 05
        ldy  #64                             ; 5359 A0 40                A1AA STA <<-$10,U
        sta  (rRU),y                         ; 535B 91 05
        clc                                  ; 535D 18                   A1AC ADDA <tmp_50
        adc  tmp_50                          ; 535E 6D 50 2A
        ldy  #100                            ; 5361 A0 64                A1AE STA <$14,U
        sta  (rRU),y                         ; 5363 91 05
        ldy  #96                             ; 5365 A0 60                A1B1 STA <$10,U
        sta  (rRU),y                         ; 5367 91 05
        clc                                  ; 5369 18                   A1B4 ADDA <tmp_50
        adc  tmp_50                          ; 536A 6D 50 2A
        ldy  #164                            ; 536D A0 A4                A1B6 STA <$54,U
        sta  (rRU),y                         ; 536F 91 05
        ldy  #160                            ; 5371 A0 A0                A1B9 STA <$50,U
        sta  (rRU),y                         ; 5373 91 05
        ldy  #70                             ; 5375 A0 46                A1BC LDA <<-$0A,X
        lda  (rRX),y                         ; 5377 B1 01
        clc                                  ; 5379 18                   A1BE ADDA #$08
        adc  #$08                            ; 537A 69 08
        ldy  #70                             ; 537C A0 46                A1C0 STA <<-$0A,U
        sta  (rRU),y                         ; 537E 91 05
        ldy  #102                            ; 5380 A0 66                A1C2 STA <$16,U
        sta  (rRU),y                         ; 5382 91 05
        ldy  #166                            ; 5384 A0 A6                A1C5 STA <$56,U
        sta  (rRU),y                         ; 5386 91 05
        ldx  rRU                             ; 5388 A6 05                A1C8 PSHS U
        phx                                  ; 538A DA
        ldx  rRU+1                           ; 538B A6 06
        phx                                  ; 538D DA
        ldx  #<(boss_part_attr_tbl-80)       ; 538E A2 34                A1CA LDU #boss_part_attr_tbl
        stx  rRU                             ; 5390 86 05
        ldx  #>(boss_part_attr_tbl-80)       ; 5392 A2 D7
        stx  rRU+1                           ; 5394 86 06
        lda  stage_in_loop                   ; 5396 AD 79 2A             A1CD LDA <stage_in_loop
        tax                                  ; 5399 AA                   A1CF ORB A,U
        clc                                  ; 539A 18
        adc  #80                             ; 539B 69 50
        tay                                  ; 539D A8
        txa                                  ; 539E 8A
        lda  rB                              ; 539F A5 00
        ora  (rRU),y                         ; 53A1 11 05
        sta  rB                              ; 53A3 85 00
        plx                                  ; 53A5 FA                   A1D1 PULS U
        stx  rRU+1                           ; 53A6 86 06
        plx                                  ; 53A8 FA
        stx  rRU                             ; 53A9 86 05
        ldx  rB                              ; 53AB A6 00                A1D3 PSHS B
        phx                                  ; 53AD DA
        ldx  tmp_51                          ; 53AE AE 51 2A             A1D5 LDB <tmp_51
        stx  rB                              ; 53B1 86 00
        lda  #$03                            ; 53B3 A9 03                A1D7 LDA #$03
        jsr  mul8                            ; 53B5 20 D4 E5             A1D9 MUL
        lda  rB                              ; 53B8 A5 00                A1DA LEAY B,Y
        clx                                  ; 53BA 82
        ora  #0                              ; 53BB 09 00
        bpl  loc_53C0                        ; 53BD 10 01
        dex                                  ; 53BF CA
loc_53C0:
        clc                                  ; 53C0 18
        adc  rRY                             ; 53C1 65 03
        sta  rRY                             ; 53C3 85 03
        txa                                  ; 53C5 8A
        adc  rRY+1                           ; 53C6 65 04
        sta  rRY+1                           ; 53C8 85 04
        plx                                  ; 53CA FA                   A1DC PULS B
        stx  rB                              ; 53CB 86 00
        ldy  #80                             ; 53CD A0 50                A1DE LDA ,Y+
        lda  (rRY),y                         ; 53CF B1 03
        inc  rRY                             ; 53D1 E6 03
        bne  loc_53D7                        ; 53D3 D0 02
        inc  rRY+1                           ; 53D5 E6 04
loc_53D7:
        ldy  #72                             ; 53D7 A0 48                A1E0 STD <<-8,U
        sta  (rRU),y                         ; 53D9 91 05
        iny                                  ; 53DB C8
        tax                                  ; 53DC AA
        lda  rB                              ; 53DD A5 00
        sta  (rRU),y                         ; 53DF 91 05
        sax                                  ; 53E1 22
        ora  #0                              ; 53E2 09 00                A1E2 TSTA
        bne  loc_53EB                        ; 53E4 D0 05                A1E3 BNE loc_A1E7
        ldy  #64                             ; 53E6 A0 40                A1E5 CLR <<-$10,U
        cla                                  ; 53E8 62
        sta  (rRU),y                         ; 53E9 91 05
loc_53EB:
        ldy  #80                             ; 53EB A0 50                A1E7 LDA ,Y+
        lda  (rRY),y                         ; 53ED B1 03
        inc  rRY                             ; 53EF E6 03
        bne  loc_53F5                        ; 53F1 D0 02
        inc  rRY+1                           ; 53F3 E6 04
loc_53F5:
        ldy  #104                            ; 53F5 A0 68                A1E9 STD <$18,U
        sta  (rRU),y                         ; 53F7 91 05
        iny                                  ; 53F9 C8
        tax                                  ; 53FA AA
        lda  rB                              ; 53FB A5 00
        sta  (rRU),y                         ; 53FD 91 05
        sax                                  ; 53FF 22
        ora  #0                              ; 5400 09 00                A1EC TSTA
        bne  loc_5409                        ; 5402 D0 05                A1ED BNE loc_A1F2
        ldy  #96                             ; 5404 A0 60                A1EF CLR <$10,U
        cla                                  ; 5406 62
        sta  (rRU),y                         ; 5407 91 05
loc_5409:
        ldy  #80                             ; 5409 A0 50                A1F2 LDA ,Y
        lda  (rRY),y                         ; 540B B1 03
        ldy  #168                            ; 540D A0 A8                A1F4 STD <$58,U
        sta  (rRU),y                         ; 540F 91 05
        iny                                  ; 5411 C8
        tax                                  ; 5412 AA
        lda  rB                              ; 5413 A5 00
        sta  (rRU),y                         ; 5415 91 05
        sax                                  ; 5417 22
        ora  #0                              ; 5418 09 00                A1F7 TSTA
        bne  loc_5421                        ; 541A D0 05                A1F8 BNE loc_A1FD
        ldy  #160                            ; 541C A0 A0                A1FA CLR <$50,U
        cla                                  ; 541E 62
        sta  (rRU),y                         ; 541F 91 05
loc_5421:
        jmp  snd_sfx_17                      ; 5421 4C 87 F9             A1FD JMP snd_sfx_17
weapon_b_frame1:
        ldy  #74                             ; 5424 A0 4A                A200 DEC <<-6,X
        lda  (rRX),y                         ; 5426 B1 01
        dec  a                               ; 5428 3A
        sta  (rRX),y                         ; 5429 91 01
        bne  loc_5449                        ; 542B D0 1C                A202 BNE loc_A213
        lda  #$04                            ; 542D A9 04                A204 LDA #$04
        ldy  #74                             ; 542F A0 4A                A206 STA <<-6,X
        sta  (rRX),y                         ; 5431 91 01
        ldy  #67                             ; 5433 A0 43                A208 INC <<-$0D,X
        lda  (rRX),y                         ; 5435 B1 01
        inc  a                               ; 5437 1A
        sta  (rRX),y                         ; 5438 91 01
        ldx  #<(boss_st11_parts-80)          ; 543A A2 4E                A20A LDY #boss_st11_parts
        stx  rRY                             ; 543C 86 03
        ldx  #>(boss_st11_parts-80)          ; 543E A2 D7
        stx  rRY+1                           ; 5440 86 04
        ldx  #$01                            ; 5442 A2 01                A20E LDB #$01
        stx  rB                              ; 5444 86 00
        jmp  draw_weapon_b                   ; 5446 4C 0D 53             A210 JMP draw_weapon_b
loc_5449:
        rts                                  ; 5449 60                   A213 RTS
weapon_b_frame2:
        ldy  #74                             ; 544A A0 4A                A214 DEC <<-6,X
        lda  (rRX),y                         ; 544C B1 01
        dec  a                               ; 544E 3A
        sta  (rRX),y                         ; 544F 91 01
        bne  loc_546F                        ; 5451 D0 1C                A216 BNE loc_A227
        lda  #$10                            ; 5453 A9 10                A218 LDA #$10
        ldy  #74                             ; 5455 A0 4A                A21A STA <<-6,X
        sta  (rRX),y                         ; 5457 91 01
        ldy  #67                             ; 5459 A0 43                A21C INC <<-$0D,X
        lda  (rRX),y                         ; 545B B1 01
        inc  a                               ; 545D 1A
        sta  (rRX),y                         ; 545E 91 01
        ldx  #<(boss_st11_parts-80)          ; 5460 A2 4E                A21E LDY #boss_st11_parts
        stx  rRY                             ; 5462 86 03
        ldx  #>(boss_st11_parts-80)          ; 5464 A2 D7
        stx  rRY+1                           ; 5466 86 04
        ldx  #$02                            ; 5468 A2 02                A222 LDB #$02
        stx  rB                              ; 546A 86 00
        jmp  draw_weapon_b                   ; 546C 4C 0D 53             A224 JMP draw_weapon_b
loc_546F:
        rts                                  ; 546F 60                   A227 RTS
weapon_b_end:
        ldy  #74                             ; 5470 A0 4A                A228 DEC <<-6,X
        lda  (rRX),y                         ; 5472 B1 01
        dec  a                               ; 5474 3A
        sta  (rRX),y                         ; 5475 91 01
        bne  loc_5495                        ; 5477 D0 1C                A22A BNE loc_A242
        cla                                  ; 5479 62                   A22C CLRA
        ldy  #65                             ; 547A A0 41                A22D STA <<-$0F,X
        sta  (rRX),y                         ; 547C 91 01
        ldy  #75                             ; 547E A0 4B                A22F STA <<-5,X
        sta  (rRX),y                         ; 5480 91 01
        ldy  #67                             ; 5482 A0 43                A231 STA <<-$0D,X
        sta  (rRX),y                         ; 5484 91 01
        sta  flyby_sprite                    ; 5486 8D E0 32             A233 STA flyby_sprite
        sta  flyby_sprite2                   ; 5489 8D 00 33             A236 STA flyby_sprite2
        sta  spr3340_on                      ; 548C 8D 40 33             A239 STA spr3340_on
        sta  shot0_borrowed                  ; 548F 8D 59 33             A23C STA shot0_borrowed
        jsr  boss_pose_stand                 ; 5492 20 96 54             A23F JSR boss_pose_stand
loc_5495:
        rts                                  ; 5495 60                   A242 RTS

; ---- boss_pose_stand: pose 0
boss_pose_stand:
        cla                                  ; 5496 62                   A243 CLRA
        ldy  #83                             ; 5497 A0 53                A244 STA <<3,X
        sta  (rRX),y                         ; 5499 91 01

; ---- set_boss_pose: pose +$13 (boss_ctl_ix+3) of the stage's pose list at $E314,
; 6 bytes per facing: 4 body codes, limb code, limb x offset. Code $33 = empty.
set_boss_pose:
        ldx  #<(boss_ctl_ix-80)              ; 549B A2 60                A246 LDX #boss_ctl_ix
        stx  rRX                             ; 549D 86 01
        ldx  #>(boss_ctl_ix-80)              ; 549F A2 32
        stx  rRX+1                           ; 54A1 86 02
        ldx  #<(boss_body_ix-80)             ; 54A3 A2 20                A249 LDY #boss_body_ix
        stx  rRY                             ; 54A5 86 03
        ldx  #>(boss_body_ix-80)             ; 54A7 A2 32
        stx  rRY+1                           ; 54A9 86 04
        ldx  #<(boss_pose_ptr_tbl-80)        ; 54AB A2 57                A24D LDU #boss_pose_ptr_tbl
        stx  rRU                             ; 54AD 86 05
        ldx  #>(boss_pose_ptr_tbl-80)        ; 54AF A2 D7
        stx  rRU+1                           ; 54B1 86 06
        ldy  #84                             ; 54B3 A0 54                A250 LDA <<4,Y
        lda  (rRY),y                         ; 54B5 B1 03
        and  #$7F                            ; 54B7 29 7F                A252 ANDA #$7F
        sec                                  ; 54B9 38                   A254 SUBA #$0A
        sbc  #$0A                            ; 54BA E9 0A
        asl  a                               ; 54BC 0A                   A256 LSLA
        tax                                  ; 54BD AA                   A257 LDU A,U
        clc                                  ; 54BE 18
        adc  #81                             ; 54BF 69 51
        tay                                  ; 54C1 A8
        txa                                  ; 54C2 8A
        lda  (rRU),y                         ; 54C3 B1 05
        sec                                  ; 54C5 38
        sbc  #80                             ; 54C6 E9 50
        sta  rT                              ; 54C8 85 09
        dey                                  ; 54CA 88
        lda  (rRU),y                         ; 54CB B1 05
        sbc  #0                              ; 54CD E9 00
        sta  rRU+1                           ; 54CF 85 06
        lda  rT                              ; 54D1 A5 09
        sta  rRU                             ; 54D3 85 05
        lda  #$0C                            ; 54D5 A9 0C                A259 LDA #$0C
        ldy  #83                             ; 54D7 A0 53                A25B LDB <<3,X
        tax                                  ; 54D9 AA
        lda  (rRX),y                         ; 54DA B1 01
        sta  rB                              ; 54DC 85 00
        sax                                  ; 54DE 22
        jsr  mul8                            ; 54DF 20 D4 E5             A25D MUL
        lda  rB                              ; 54E2 A5 00                A25E LEAU B,U
        clx                                  ; 54E4 82
        ora  #0                              ; 54E5 09 00
        bpl  loc_54EA                        ; 54E7 10 01
        dex                                  ; 54E9 CA
loc_54EA:
        clc                                  ; 54EA 18
        adc  rRU                             ; 54EB 65 05
        sta  rRU                             ; 54ED 85 05
        txa                                  ; 54EF 8A
        adc  rRU+1                           ; 54F0 65 06
        sta  rRU+1                           ; 54F2 85 06
        ldy  #77                             ; 54F4 A0 4D                A260 LDA <<-3,X
        lda  (rRX),y                         ; 54F6 B1 01
        beq  loc_5507                        ; 54F8 F0 0D                A262 BEQ loc_A266
        tax                                  ; 54FA AA                   A264 LEAU <<6,U
        clc                                  ; 54FB 18
        lda  rRU                             ; 54FC A5 05
        adc  #6                              ; 54FE 69 06
        sta  rRU                             ; 5500 85 05
        bcc  loc_5506                        ; 5502 90 02
        inc  rRU+1                           ; 5504 E6 06
loc_5506:
        txa                                  ; 5506 8A
loc_5507:
        ldy  #81                             ; 5507 A0 51                A266 LDD ,U++
        lda  (rRU),y                         ; 5509 B1 05
        sta  rB                              ; 550B 85 00
        dey                                  ; 550D 88
        lda  (rRU),y                         ; 550E B1 05
        tax                                  ; 5510 AA
        clc                                  ; 5511 18
        lda  rRU                             ; 5512 A5 05
        adc  #2                              ; 5514 69 02
        sta  rRU                             ; 5516 85 05
        bcc  loc_551C                        ; 5518 90 02
        inc  rRU+1                           ; 551A E6 06
loc_551C:
        txa                                  ; 551C 8A
        ldy  #72                             ; 551D A0 48                A268 STA <<-8,X
        sta  (rRX),y                         ; 551F 91 01
        ldy  #104                            ; 5521 A0 68                A26A STB <$18,X
        lda  rB                              ; 5523 A5 00
        sta  (rRX),y                         ; 5525 91 01
        ldy  #68                             ; 5527 A0 44                A26D LDA <<-$0C,X
        lda  (rRX),y                         ; 5529 B1 01
        ldy  #100                            ; 552B A0 64                A26F STA <$14,X
        sta  (rRX),y                         ; 552D 91 01
        sec                                  ; 552F 38                   A272 SUBA #$10
        sbc  #$10                            ; 5530 E9 10
        ldy  #100                            ; 5532 A0 64                A274 STA <$14,Y
        sta  (rRY),y                         ; 5534 91 03
        ldy  #96                             ; 5536 A0 60                A277 STA <$10,X
        sta  (rRX),y                         ; 5538 91 01
        ldy  #96                             ; 553A A0 60                A27A STA <$10,Y
        sta  (rRY),y                         ; 553C 91 03
        ldy  #70                             ; 553E A0 46                A27D LDA <<-$0A,X
        lda  (rRX),y                         ; 5540 B1 01
        clc                                  ; 5542 18                   A27F ADDA #$10
        adc  #$10                            ; 5543 69 10
        ldy  #102                            ; 5545 A0 66                A281 STA <$16,X
        sta  (rRX),y                         ; 5547 91 01
        ldy  #102                            ; 5549 A0 66                A284 STA <$16,Y
        sta  (rRY),y                         ; 554B 91 03
        ldy  #81                             ; 554D A0 51                A287 LDD ,U++
        lda  (rRU),y                         ; 554F B1 05
        sta  rB                              ; 5551 85 00
        dey                                  ; 5553 88
        lda  (rRU),y                         ; 5554 B1 05
        tax                                  ; 5556 AA
        clc                                  ; 5557 18
        lda  rRU                             ; 5558 A5 05
        adc  #2                              ; 555A 69 02
        sta  rRU                             ; 555C 85 05
        bcc  loc_5562                        ; 555E 90 02
        inc  rRU+1                           ; 5560 E6 06
loc_5562:
        txa                                  ; 5562 8A
        ldy  #72                             ; 5563 A0 48                A289 STA <<-8,Y
        sta  (rRY),y                         ; 5565 91 03
        ldy  #104                            ; 5567 A0 68                A28B STB <$18,Y
        lda  rB                              ; 5569 A5 00
        sta  (rRY),y                         ; 556B 91 03
        ldy  #81                             ; 556D A0 51                A28E LDD ,U++
        lda  (rRU),y                         ; 556F B1 05
        sta  rB                              ; 5571 85 00
        dey                                  ; 5573 88
        lda  (rRU),y                         ; 5574 B1 05
        tax                                  ; 5576 AA
        clc                                  ; 5577 18
        lda  rRU                             ; 5578 A5 05
        adc  #2                              ; 557A 69 02
        sta  rRU                             ; 557C 85 05
        bcc  loc_5582                        ; 557E 90 02
        inc  rRU+1                           ; 5580 E6 06
loc_5582:
        txa                                  ; 5582 8A
        ldy  #136                            ; 5583 A0 88                A290 STA <$38,X
        sta  (rRX),y                         ; 5585 91 01
        ldy  #68                             ; 5587 A0 44                A293 ADDB <<-$0C,X
        lda  rB                              ; 5589 A5 00
        clc                                  ; 558B 18
        adc  (rRX),y                         ; 558C 71 01
        sta  rB                              ; 558E 85 00
        ldy  #128                            ; 5590 A0 80                A295 STB <$30,X
        lda  rB                              ; 5592 A5 00
        sta  (rRX),y                         ; 5594 91 01
        ldy  #132                            ; 5596 A0 84                A298 STB <$34,X
        lda  rB                              ; 5598 A5 00
        sta  (rRX),y                         ; 559A 91 01
        ldy  #70                             ; 559C A0 46                A29B LDA <<-$0A,X
        lda  (rRX),y                         ; 559E B1 01
        clc                                  ; 55A0 18                   A29D ADDA #$08
        adc  #$08                            ; 55A1 69 08
        ldy  #134                            ; 55A3 A0 86                A29F STA <$36,X
        sta  (rRX),y                         ; 55A5 91 01
        lda  #$05                            ; 55A7 A9 05                A2A2 LDA #$05
        sta  tmp_52                          ; 55A9 8D 52 2A             A2A4 STA <tmp_52
        stz  rB                              ; 55AC 64 00                A2A6 CLRB
        ldy  #77                             ; 55AE A0 4D                A2A7 LDA <<-3,X
        lda  (rRX),y                         ; 55B0 B1 01
        bne  loc_55B8                        ; 55B2 D0 04                A2A9 BNE loc_A2AD
        ldx  #$80                            ; 55B4 A2 80                A2AB LDB #$80   ; sprite x-flip attribute by facing
        stx  rB                              ; 55B6 86 00
loc_55B8:
        ldx  #<(boss_body_ix-80)             ; 55B8 A2 20                A2AD LDX #boss_body_ix
        stx  rRX                             ; 55BA 86 01
        ldx  #>(boss_body_ix-80)             ; 55BC A2 32
        stx  rRX+1                           ; 55BE 86 02
loc_55C0:
        ldy  #73                             ; 55C0 A0 49                A2B0 STB <<-7,X
        lda  rB                              ; 55C2 A5 00
        sta  (rRX),y                         ; 55C4 91 01
        ldy  #72                             ; 55C6 A0 48                A2B2 LDA <<-8,X
        lda  (rRX),y                         ; 55C8 B1 01
        cmp  #$33                            ; 55CA C9 33                A2B4 CMPA #$33
        bne  loc_55D3                        ; 55CC D0 05                A2B6 BNE loc_A2BA
        ldy  #64                             ; 55CE A0 40                A2B8 CLR <<-$10,X
        cla                                  ; 55D0 62
        sta  (rRX),y                         ; 55D1 91 01
loc_55D3:
        tax                                  ; 55D3 AA                   A2BA LEAX <$20,X
        clc                                  ; 55D4 18
        lda  rRX                             ; 55D5 A5 01
        adc  #32                             ; 55D7 69 20
        sta  rRX                             ; 55D9 85 01
        bcc  loc_55DF                        ; 55DB 90 02
        inc  rRX+1                           ; 55DD E6 02
loc_55DF:
        txa                                  ; 55DF 8A
        dec  tmp_52                          ; 55E0 CE 52 2A             A2BD DEC <tmp_52
        bne  loc_55C0                        ; 55E3 D0 DB                A2BF BNE loc_A2B0
        rts                                  ; 55E5 60                   A2C1 RTS

; ---- boss_check_player_range: idle boss on the player's level within $3F sets boss_in_range
boss_check_player_range:
        ldx  #<(boss_ctl_ix-80)              ; 55E6 A2 60                A2C2 LDX #boss_ctl_ix
        stx  rRX                             ; 55E8 86 01
        ldx  #>(boss_ctl_ix-80)              ; 55EA A2 32
        stx  rRX+1                           ; 55EC 86 02
        stz  rB                              ; 55EE 64 00                A2C5 CLRB
        ldy  #65                             ; 55F0 A0 41                A2C6 LDA <<-$0F,X
        lda  (rRX),y                         ; 55F2 B1 01
        bne  loc_5623                        ; 55F4 D0 2D                A2C8 BNE loc_A2E9
        lda  pl_floor_y                      ; 55F6 AD 1B 31             A2CA LDA pl_floor_y
        cmp  boss_floor_y                    ; 55F9 CD 75 32             A2CD CMPA boss_floor_y
        bne  boss_out_of_range               ; 55FC D0 39                A2D0 BNE boss_out_of_range
        lda  boss_body_state                 ; 55FE AD 61 32             A2D2 LDA boss_body_state
        bne  boss_out_of_range               ; 5601 D0 34                A2D5 BNE boss_out_of_range
        ldy  #68                             ; 5603 A0 44                A2D7 LDA <<-$0C,X
        lda  (rRX),y                         ; 5605 B1 01
        sec                                  ; 5607 38                   A2D9 SUBA #$07
        sbc  #$07                            ; 5608 E9 07
        sec                                  ; 560A 38                   A2DB SUBA pl_x
        sbc  pl_x                            ; 560B ED 04 31
        bcs  loc_5613                        ; 560E B0 03                A2DE BCC loc_A2E1
        eor  #$FF                            ; 5610 49 FF                A2E0 NEGA
        inc  a                               ; 5612 1A
loc_5613:
        cmp  #$3F                            ; 5613 C9 3F                A2E1 CMPA #$3F
        beq  loc_5619                        ; 5615 F0 02                A2E3 BHI boss_out_of_range
        bcs  boss_out_of_range               ; 5617 B0 1E
loc_5619:
        ldx  #$01                            ; 5619 A2 01                A2E5 LDB #$01
        stx  rB                              ; 561B 86 00
        ldy  #66                             ; 561D A0 42                A2E7 STB <<-$0E,X
        lda  rB                              ; 561F A5 00
        sta  (rRX),y                         ; 5621 91 01
loc_5623:
        lda  frame_count_lo                  ; 5623 AD 20 2A             A2E9 LDA <frame_count_lo   ; rewrites byte +$12; no reader found in this range
        and  #$03                            ; 5626 29 03                A2EB ANDA #$03
        bne  loc_562E                        ; 5628 D0 04                A2ED BNE loc_A2F1
        ldy  #82                             ; 562A A0 52                A2EF LDA <<2,X
        lda  (rRX),y                         ; 562C B1 01
loc_562E:
        inc  a                               ; 562E 1A                   A2F1 INCA
        bne  loc_5632                        ; 562F D0 01                A2F2 BNE loc_A2F5
        dec  a                               ; 5631 3A                   A2F4 DECA
loc_5632:
        ldy  #82                             ; 5632 A0 52                A2F5 STA <<2,X
        sta  (rRX),y                         ; 5634 91 01
        rts                                  ; 5636 60                   A2F7 RTS
boss_out_of_range:
        ldy  #66                             ; 5637 A0 42                A2F8 STB <<-$0E,X
        lda  rB                              ; 5639 A5 00
        sta  (rRX),y                         ; 563B 91 01
        ldy  #82                             ; 563D A0 52                A2FA STB <<2,X
        lda  rB                              ; 563F A5 00
        sta  (rRX),y                         ; 5641 91 01
        inc  rB                              ; 5643 E6 00                A2FC INCB
        ldx  rB                              ; 5645 A6 00                A2FD STB spr3280_on
        stx  spr3280_on                      ; 5647 8E 80 32
        ldx  rB                              ; 564A A6 00                A300 STB spr32C0_on
        stx  spr32C0_on                      ; 564C 8E C0 32
loc_564F:
        rts                                  ; 564F 60                   A303 RTS

; ---- boss_choose_attack: when idle and in range, react to the player
boss_choose_attack:
        ldx  #<(boss_ctl_ix-80)              ; 5650 A2 60                A304 LDX #boss_ctl_ix
        stx  rRX                             ; 5652 86 01
        ldx  #>(boss_ctl_ix-80)              ; 5654 A2 32
        stx  rRX+1                           ; 5656 86 02
        ldy  #66                             ; 5658 A0 42                A307 LDD <<-$0F,X
        lda  (rRX),y                         ; 565A B1 01
        sta  rB                              ; 565C 85 00
        dey                                  ; 565E 88
        lda  (rRX),y                         ; 565F B1 01
        ldx  rB                              ; 5661 A6 00                A309 TSTB
        beq  loc_564F                        ; 5663 F0 EA                A30A BEQ loc_A303
        ora  #0                              ; 5665 09 00                A30C TSTA
        bne  loc_564F                        ; 5667 D0 E6                A30D BNE loc_A303
        lda  pl_action                       ; 5669 AD 1A 31             A30F LDA pl_action
        cmp  #$06                            ; 566C C9 06                A312 CMPA #$06   ; player action 6 (kick) while facing the boss: dodge
        bne  loc_5686                        ; 566E D0 16                A314 BNE loc_A325
        jsr  boss_side_of_player             ; 5670 20 78 4B             A316 JSR boss_side_of_player
        lda  rB                              ; 5673 A5 00                A319 EORB #$01
        eor  #$01                            ; 5675 49 01
        sta  rB                              ; 5677 85 00
        asl  rB                              ; 5679 06 00                A31B LSLB
        ldx  rB                              ; 567B A6 00                A31C CMPB pl_facing
        cpx  pl_facing                       ; 567D EC 0D 31
        bne  loc_5686                        ; 5680 D0 04                A31F BNE loc_A325
        lda  #$02                            ; 5682 A9 02                A321 LDA #$02
        bra  loc_56B0                        ; 5684 80 2A                A323 BRA loc_A34B
loc_5686:
        lda  pl_airborne                     ; 5686 AD 13 31             A325 LDA pl_airborne   ; airborne player: answer by pl_action with state 3 or 4
        bne  loc_568E                        ; 5689 D0 03                A328 BEQ loc_A373
        jmp  loc_5722                        ; 568B 4C 22 57
loc_568E:
        jsr  boss_side_of_player             ; 568E 20 78 4B             A32A JSR boss_side_of_player
        lda  pl_action                       ; 5691 AD 1A 31             A32D LDA pl_action
        ldx  rB                              ; 5694 A6 00                A330 TSTB
        beq  loc_56A0                        ; 5696 F0 08                A331 BEQ loc_A33B
        cmp  #$04                            ; 5698 C9 04                A333 CMPA #$04
        bne  loc_56A8                        ; 569A D0 0C                A335 BNE loc_A343
        bra  loc_56A4                        ; 569C 80 06                A337 BRA loc_A33F
        bra  loc_56B0                        ; 569E 80 10                A339 BRA loc_A34B   ; unreachable
loc_56A0:
        cmp  #$05                            ; 56A0 C9 05                A33B CMPA #$05
        bne  loc_56A8                        ; 56A2 D0 04                A33D BNE loc_A343
loc_56A4:
        lda  #$03                            ; 56A4 A9 03                A33F LDA #$03
        bra  loc_56B0                        ; 56A6 80 08                A341 BRA loc_A34B
loc_56A8:
        cmp  #$03                            ; 56A8 C9 03                A343 CMPA #$03
        bne  loc_5722                        ; 56AA D0 76                A345 BNE loc_A373
        lda  #$04                            ; 56AC A9 04                A347 LDA #$04
        bra  loc_56B0                        ; 56AE 80 00                A349 BRA loc_A34B
loc_56B0:
        ldx  #<(boss_counter_range_tbl-80)   ; 56B0 A2 9F                A34B LDU #boss_counter_range_tbl   ; table $E45C: (min dx, max dx, action)
        stx  rRU                             ; 56B2 86 05
        ldx  #>(boss_counter_range_tbl-80)   ; 56B4 A2 D8
        stx  rRU+1                           ; 56B6 86 06
loc_56B8:
        ldy  #82                             ; 56B8 A0 52                A34E CMPA <<2,U
        cmp  (rRU),y                         ; 56BA D1 05
        bne  loc_5713                        ; 56BC D0 55                A350 BNE loc_A36F
        ldy  #68                             ; 56BE A0 44                A352 LDB <<-$0C,X
        tax                                  ; 56C0 AA
        lda  (rRX),y                         ; 56C1 B1 01
        sta  rB                              ; 56C3 85 00
        sax                                  ; 56C5 22
        tax                                  ; 56C6 AA                   A354 SUBB #$07
        lda  rB                              ; 56C7 A5 00
        sec                                  ; 56C9 38
        sbc  #$07                            ; 56CA E9 07
        sta  rB                              ; 56CC 85 00
        sax                                  ; 56CE 22
        tax                                  ; 56CF AA                   A356 SUBB pl_x
        lda  rB                              ; 56D0 A5 00
        sec                                  ; 56D2 38
        sbc  pl_x                            ; 56D3 ED 04 31
        sta  rB                              ; 56D6 85 00
        sax                                  ; 56D8 22
        bcs  loc_56E4                        ; 56D9 B0 09                A359 BCC loc_A35C
        tax                                  ; 56DB AA                   A35B NEGB
        lda  rB                              ; 56DC A5 00
        eor  #$FF                            ; 56DE 49 FF
        inc  a                               ; 56E0 1A
        sta  rB                              ; 56E1 85 00
        sax                                  ; 56E3 22
loc_56E4:
        ldy  #80                             ; 56E4 A0 50                A35C CMPB ,U
        tax                                  ; 56E6 AA
        lda  rB                              ; 56E7 A5 00
        cmp  (rRU),y                         ; 56E9 D1 05
        sax                                  ; 56EB 22
        bcc  loc_5722                        ; 56EC 90 34                A35E BCS loc_A373
        ldy  #81                             ; 56EE A0 51                A360 CMPB <<1,U
        tax                                  ; 56F0 AA
        lda  rB                              ; 56F1 A5 00
        cmp  (rRU),y                         ; 56F3 D1 05
        sax                                  ; 56F5 22
        beq  loc_56FA                        ; 56F6 F0 02                A362 BHI loc_A373
        bcs  loc_5722                        ; 56F8 B0 28
loc_56FA:
        ldx  frame_count_lo                  ; 56FA AE 20 2A             A364 LDB <frame_count_lo
        stx  rB                              ; 56FD 86 00
        tax                                  ; 56FF AA                   A366 ANDB #$01
        lda  rB                              ; 5700 A5 00
        and  #$01                            ; 5702 29 01
        sta  rB                              ; 5704 85 00
        sax                                  ; 5706 22
        bne  loc_5722                        ; 5707 D0 19                A368 BNE loc_A373
        ldy  #65                             ; 5709 A0 41                A36A STA <<-$0F,X
        sta  (rRX),y                         ; 570B 91 01
        ldy  #82                             ; 570D A0 52                A36C CLR <<2,X
        cla                                  ; 570F 62
        sta  (rRX),y                         ; 5710 91 01
        rts                                  ; 5712 60                   A36E RTS
loc_5713:
        tax                                  ; 5713 AA                   A36F LEAU <<3,U
        clc                                  ; 5714 18
        lda  rRU                             ; 5715 A5 05
        adc  #3                              ; 5717 69 03
        sta  rRU                             ; 5719 85 05
        bcc  loc_571F                        ; 571B 90 02
        inc  rRU+1                           ; 571D E6 06
loc_571F:
        txa                                  ; 571F 8A
        bra  loc_56B8                        ; 5720 80 96                A371 BRA loc_A34E
loc_5722:
        lda  #$06                            ; 5722 A9 06                A373 LDA #$06   ; else pick by distance from table $E44A: (min, max, state)
        sta  tmp_50                          ; 5724 8D 50 2A             A375 STA <tmp_50
        ldy  #68                             ; 5727 A0 44                A377 LDA <<-$0C,X
        lda  (rRX),y                         ; 5729 B1 01
        sec                                  ; 572B 38                   A379 SUBA #$08
        sbc  #$08                            ; 572C E9 08
        sec                                  ; 572E 38                   A37B SUBA pl_x
        sbc  pl_x                            ; 572F ED 04 31
        bcs  loc_5737                        ; 5732 B0 03                A37E BCC loc_A381
        eor  #$FF                            ; 5734 49 FF                A380 NEGA
        inc  a                               ; 5736 1A
loc_5737:
        ldx  #<(boss_action_range_tbl-80)    ; 5737 A2 8D                A381 LDU #boss_action_range_tbl
        stx  rRU                             ; 5739 86 05
        ldx  #>(boss_action_range_tbl-80)    ; 573B A2 D8
        stx  rRU+1                           ; 573D 86 06
loc_573F:
        ldy  #80                             ; 573F A0 50                A384 CMPA ,U
        cmp  (rRU),y                         ; 5741 D1 05
        bcc  loc_5753                        ; 5743 90 0E                A386 BCS loc_A390
        ldy  #81                             ; 5745 A0 51                A388 CMPA <<1,U
        cmp  (rRU),y                         ; 5747 D1 05
        beq  loc_574D                        ; 5749 F0 02                A38A BHI loc_A390
        bcs  loc_5753                        ; 574B B0 06
loc_574D:
        ldy  #82                             ; 574D A0 52                A38C LDA <<2,U
        lda  (rRU),y                         ; 574F B1 05
        bra  loc_5766                        ; 5751 80 13                A38E BRA loc_A397
loc_5753:
        tax                                  ; 5753 AA                   A390 LEAU <<3,U
        clc                                  ; 5754 18
        lda  rRU                             ; 5755 A5 05
        adc  #3                              ; 5757 69 03
        sta  rRU                             ; 5759 85 05
        bcc  loc_575F                        ; 575B 90 02
        inc  rRU+1                           ; 575D E6 06
loc_575F:
        txa                                  ; 575F 8A
        dec  tmp_50                          ; 5760 CE 50 2A             A392 DEC <tmp_50
        bne  loc_573F                        ; 5763 D0 DA                A394 BNE loc_A384
        rts                                  ; 5765 60                   A396 RTS
loc_5766:
        ldx  difficulty                      ; 5766 AE 7C 2A             A397 LDB <difficulty   ; wait until the cooldown allows: longer at low difficulty
        stx  rB                              ; 5769 86 00
        tax                                  ; 576B AA                   A399 COMB
        lda  rB                              ; 576C A5 00
        eor  #$FF                            ; 576E 49 FF
        sta  rB                              ; 5770 85 00
        sax                                  ; 5772 22
        tax                                  ; 5773 AA                   A39A ANDB #$1F
        lda  rB                              ; 5774 A5 00
        and  #$1F                            ; 5776 29 1F
        sta  rB                              ; 5778 85 00
        sax                                  ; 577A 22
        tax                                  ; 577B AA                   A39C ADDB #$07
        lda  rB                              ; 577C A5 00
        clc                                  ; 577E 18
        adc  #$07                            ; 577F 69 07
        sta  rB                              ; 5781 85 00
        sax                                  ; 5783 22
        ldy  #75                             ; 5784 A0 4B                A39E CMPB <<-5,X
        tax                                  ; 5786 AA
        lda  rB                              ; 5787 A5 00
        cmp  (rRX),y                         ; 5789 D1 01
        sax                                  ; 578B 22
        beq  loc_5790                        ; 578C F0 02                A3A0 BHI loc_A3BF
        bcs  loc_57BB                        ; 578E B0 2B
loc_5790:
        cmp  #$09                            ; 5790 C9 09                A3A2 CMPA #$09   ; distance entry 9 = special attack, depends on stage
        bne  loc_57B2                        ; 5792 D0 1E                A3A4 BNE loc_A3BB
        ldx  stage_in_loop                   ; 5794 AE 79 2A             A3A6 LDB <stage_in_loop
        stx  rB                              ; 5797 86 00
        ldx  rB                              ; 5799 A6 00                A3A8 CMPB #$02
        cpx  #$02                            ; 579B E0 02
        beq  loc_57AF                        ; 579D F0 10                A3AA BEQ loc_A3B8
        ldx  rB                              ; 579F A6 00                A3AC CMPB #$04
        cpx  #$04                            ; 57A1 E0 04
        beq  loc_57AF                        ; 57A3 F0 0A                A3AE BEQ loc_A3B8
        ldx  rB                              ; 57A5 A6 00                A3B0 CMPB #$03
        cpx  #$03                            ; 57A7 E0 03
        beq  loc_57BC                        ; 57A9 F0 11                A3B2 BEQ loc_A3C0
        lda  #$0A                            ; 57AB A9 0A                A3B4 LDA #$0A
        bra  loc_57B2                        ; 57AD 80 03                A3B6 BRA loc_A3BB
loc_57AF:
        stz  shot0_pending                   ; 57AF 9C 56 33             A3B8 CLR shot0_pending
loc_57B2:
        ldy  #65                             ; 57B2 A0 41                A3BB STA <<-$0F,X
        sta  (rRX),y                         ; 57B4 91 01
        ldy  #82                             ; 57B6 A0 52                A3BD CLR <<2,X
        cla                                  ; 57B8 62
        sta  (rRX),y                         ; 57B9 91 01
loc_57BB:
        rts                                  ; 57BB 60                   A3BF RTS
loc_57BC:
        lda  #$0B                            ; 57BC A9 0B                A3C0 LDA #$0B
        stz  shot0_pending                   ; 57BE 9C 56 33             A3C2 CLR shot0_pending
        bra  loc_57AF                        ; 57C1 80 EC                A3C5 BRA loc_A3B8

; ---- boss_flash_last_hit: after 4 hits the boss colour alternates
boss_flash_last_hit:
        ldx  #<(boss_ctl_ix-80)              ; 57C3 A2 60                A3C7 LDX #boss_ctl_ix
        stx  rRX                             ; 57C5 86 01
        ldx  #>(boss_ctl_ix-80)              ; 57C7 A2 32
        stx  rRX+1                           ; 57C9 86 02
        ldy  #84                             ; 57CB A0 54                A3CA LDA <<4,X
        lda  (rRX),y                         ; 57CD B1 01
        cmp  #$04                            ; 57CF C9 04                A3CC CMPA #$04
        bne  loc_581C                        ; 57D1 D0 49                A3CE BNE loc_A3F6
        ldy  #73                             ; 57D3 A0 49                A3D0 LDB <<-7,X
        lda  (rRX),y                         ; 57D5 B1 01
        sta  rB                              ; 57D7 85 00
        lda  rB                              ; 57D9 A5 00                A3D2 ANDB #$F0
        and  #$F0                            ; 57DB 29 F0
        sta  rB                              ; 57DD 85 00
        lda  frame_count_lo                  ; 57DF AD 20 2A             A3D4 LDA <frame_count_lo
        and  #$02                            ; 57E2 29 02                A3D6 ANDA #$02
        bne  loc_57EC                        ; 57E4 D0 06                A3D8 BNE loc_A3DC
        lda  rB                              ; 57E6 A5 00                A3DA ORB #$02
        ora  #$02                            ; 57E8 09 02
        sta  rB                              ; 57EA 85 00
loc_57EC:
        ldy  #73                             ; 57EC A0 49                A3DC STB <<-7,X
        lda  rB                              ; 57EE A5 00
        sta  (rRX),y                         ; 57F0 91 01
        ldy  #105                            ; 57F2 A0 69                A3DE STB <$19,X
        lda  rB                              ; 57F4 A5 00
        sta  (rRX),y                         ; 57F6 91 01
        ldy  #137                            ; 57F8 A0 89                A3E1 STB <$39,X
        lda  rB                              ; 57FA A5 00
        sta  (rRX),y                         ; 57FC 91 01
        ldy  #41                             ; 57FE A0 29                A3E4 STB <-$27,X
loc_5800:
        lda  rB                              ; 5800 A5 00
        sta  (rRX),y                         ; 5802 91 01
        ldy  #9                              ; 5804 A0 09                A3E7 STB <-$47,X
        lda  rB                              ; 5806 A5 00
        sta  (rRX),y                         ; 5808 91 01
        ldy  #65                             ; 580A A0 41                A3EA LDA <<-$0F,X
        lda  (rRX),y                         ; 580C B1 01
        cmp  #$0B                            ; 580E C9 0B                A3EC CMPA #$0B
        bne  loc_581C                        ; 5810 D0 0A                A3EE BNE loc_A3F6
        ldx  rB                              ; 5812 A6 00                A3F0 STB spr3300_attr   ; state $0B also colours the weapon sprites
        stx  spr3300_attr                    ; 5814 8E 09 33
        ldx  rB                              ; 5817 A6 00                A3F3 STB spr3340_attr
        stx  spr3340_attr                    ; 5819 8E 49 33
loc_581C:
        rts                                  ; 581C 60                   A3F6 RTS
