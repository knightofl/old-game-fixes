; boot_main - bank 0, always at $E000, starts at $F500
        .segment "KERNEL"

; ---- Run one queued task: A = task number, B = argument; the slot is freed first
run_task:
        and  #$7F                            ; F500 29 7F                61A9 ANDA #$7F   ; A holds task number * 2
        ldx  #<($FFFF-80)                    ; F502 A2 AF                61AB LDU #$FFFF
        stx  rRU                             ; F504 86 05
        ldx  #>($FFFF-80)                    ; F506 A2 FF
        stx  rRU+1                           ; F508 86 06
        ldy  #81                             ; F50A A0 51                61AE STU ,X++
        tax                                  ; F50C AA
        clc                                  ; F50D 18
        lda  rRU                             ; F50E A5 05
        adc  #80                             ; F510 69 50
        sta  (rRX),y                         ; F512 91 01
        dey                                  ; F514 88
        lda  rRU+1                           ; F515 A5 06
        adc  #0                              ; F517 69 00
        sta  (rRX),y                         ; F519 91 01
        sax                                  ; F51B 22
        tax                                  ; F51C AA
        clc                                  ; F51D 18
        lda  rRX                             ; F51E A5 01
        adc  #2                              ; F520 69 02
        sta  rRX                             ; F522 85 01
        bcc  loc_F528                        ; F524 90 02
        inc  rRX+1                           ; F526 E6 02
loc_F528:
        txa                                  ; F528 8A
        ldx  rRX+1                           ; F529 A6 02                61B0 CMPX #$2B7F
        cpx  #>($2B7F-80)                    ; F52B E0 2B
        bne  loc_F533                        ; F52D D0 04
        ldx  rRX                             ; F52F A6 01
        cpx  #<($2B7F-80)                    ; F531 E0 2F
loc_F533:
        bcc  loc_F53F                        ; F533 90 0A                61B3 BLS loc_61B8
        beq  loc_F53F                        ; F535 F0 08
        ldx  #<(task_queue-80)               ; F537 A2 F0                61B5 LDX #task_queue
        stx  rRX                             ; F539 86 01
        ldx  #>(task_queue-80)               ; F53B A2 2A
        stx  rRX+1                           ; F53D 86 02
loc_F53F:
        tax                                  ; F53F AA                   61B8 STX <task_rd
        clc                                  ; F540 18
        lda  rRX                             ; F541 A5 01
        adc  #80                             ; F543 69 50
        sta  task_rd+1                       ; F545 8D 15 2A
        lda  rRX+1                           ; F548 A5 02
        adc  #0                              ; F54A 69 00
        sta  task_rd                         ; F54C 8D 14 2A
        sax                                  ; F54F 22
        ldx  #<(task_table-80)               ; F550 A2 42                61BA LDX #task_table
        stx  rRX                             ; F552 86 01
        ldx  #>(task_table-80)               ; F554 A2 C8
        stx  rRX+1                           ; F556 86 02
        clc                                  ; F558 18                   61BD JSR [A,X]
        adc  #80                             ; F559 69 50
        tay                                  ; F55B A8
        lda  (rRX),y                         ; F55C B1 01
        sta  rJ+1                            ; F55E 85 0C
        iny                                  ; F560 C8
        lda  (rRX),y                         ; F561 B1 01
        sta  rJ                              ; F563 85 0B
        jsr  rcall_J                         ; F565 20 98 E2

; ---- Main loop: poll the task queue; bit 7 of the task byte set means the slot is empty
main_loop:
        lda  task_rd+1                       ; F568 AD 15 2A             61BF LDX <task_rd
        sec                                  ; F56B 38
        sbc  #80                             ; F56C E9 50
        sta  rRX                             ; F56E 85 01
        lda  task_rd                         ; F570 AD 14 2A
        sbc  #0                              ; F573 E9 00
        sta  rRX+1                           ; F575 85 02
        ldy  #81                             ; F577 A0 51                61C1 LDD ,X
        lda  (rRX),y                         ; F579 B1 01
        sta  rB                              ; F57B 85 00
        dey                                  ; F57D 88
        lda  (rRX),y                         ; F57E B1 01
        jsr  task_arg_again                  ; F580 20 E9 E5             61C3 LSLA
        asl  a                               ; F583 0A
        bcs  loc_F589                        ; F584 B0 03                61C4 BCC run_task
        jmp  run_task                        ; F586 4C 00 F5
loc_F589:
        jsr  blink_player_indicator          ; F589 20 8E F5             61C6 BSR blink_player_indicator
        bra  main_loop                       ; F58C 80 DA                61C8 BRA main_loop

; ---- Idle work: blink "1P" / "2P" next to the score of the player in turn (credited game only)
blink_player_indicator:
        ldx  game_active                     ; F58E AE 1E 2A             61CA TST <game_active
        beq  loc_F5FB                        ; F591 F0 68                61CC BEQ loc_61FE
        ldx  frame_count_lo                  ; F593 AE 20 2A             61CE LDB <frame_count_lo
        stx  rB                              ; F596 86 00
        lda  rB                              ; F598 A5 00                61D0 BITB #$0F
        and  #$0F                            ; F59A 29 0F
        beq  loc_F5FB                        ; F59C F0 5D                61D2 BEQ loc_61FE   ; only on frames where the low nibble is non-zero
        lda  rB                              ; F59E A5 00                61D4 BITB #$10   ; frame bit 4: off phase (blank tiles $10)
        and  #$10                            ; F5A0 29 10
        beq  loc_F5C6                        ; F5A2 F0 22                61D6 BEQ loc_61EA
        ldx  #<(vram_3FA0-80)                ; F5A4 A2 50                61D8 LDX #vram_3FA0
        stx  rRX                             ; F5A6 86 01
        ldx  #>(vram_3FA0-80)                ; F5A8 A2 3F
        stx  rRX+1                           ; F5AA 86 02
        ldx  cur_player                      ; F5AC AE 1C 2A             61DB TST <cur_player
        beq  loc_F5B9                        ; F5AF F0 08                61DD BEQ loc_61E2
        ldx  #<(vram_3D20-80)                ; F5B1 A2 D0                61DF LDX #vram_3D20
        stx  rRX                             ; F5B3 86 01
        ldx  #>(vram_3D20-80)                ; F5B5 A2 3C
        stx  rRX+1                           ; F5B7 86 02
loc_F5B9:
        lda  #$10                            ; F5B9 A9 10                61E2 LDA #$10
        ldy  #80                             ; F5BB A0 50                61E4 STA ,X
        jsr  vputX                           ; F5BD 20 F6 E4
        ldy  #48                             ; F5C0 A0 30                61E6 STA <-$20,X
        jsr  vputX                           ; F5C2 20 F6 E4
        rts                                  ; F5C5 60                   61E9 RTS
loc_F5C6:
        ldx  #<(vram_3FA0-80)                ; F5C6 A2 50                61EA LDX #vram_3FA0   ; on phase: player digit and tile $20 ('P')
        stx  rRX                             ; F5C8 86 01
        ldx  #>(vram_3FA0-80)                ; F5CA A2 3F
        stx  rRX+1                           ; F5CC 86 02
        ldx  #$01                            ; F5CE A2 01                61ED LDB #$01
        stx  rB                              ; F5D0 86 00
        ldx  cur_player                      ; F5D2 AE 1C 2A             61EF TST <cur_player
        beq  loc_F5E1                        ; F5D5 F0 0A                61F1 BEQ loc_61F7
        ldx  #<(vram_3D20-80)                ; F5D7 A2 D0                61F3 LDX #vram_3D20
        stx  rRX                             ; F5D9 86 01
        ldx  #>(vram_3D20-80)                ; F5DB A2 3C
        stx  rRX+1                           ; F5DD 86 02
        inc  rB                              ; F5DF E6 00                61F6 INCB
loc_F5E1:
        ldy  #80                             ; F5E1 A0 50                61F7 STB ,X
        tax                                  ; F5E3 AA
        lda  rB                              ; F5E4 A5 00
        phx                                  ; F5E6 DA
        jsr  vputX                           ; F5E7 20 F6 E4
        plx                                  ; F5EA FA
        sax                                  ; F5EB 22
        ldx  #$20                            ; F5EC A2 20                61F9 LDB #$20
        stx  rB                              ; F5EE 86 00
        ldy  #48                             ; F5F0 A0 30                61FB STB <-$20,X
        tax                                  ; F5F2 AA
        lda  rB                              ; F5F3 A5 00
        phx                                  ; F5F5 DA
        jsr  vputX                           ; F5F6 20 F6 E4
        plx                                  ; F5F9 FA
        sax                                  ; F5FA 22
loc_F5FB:
        rts                                  ; F5FB 60                   61FE RTS
