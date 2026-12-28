; doors_hud - banks 1-5 at $4000-$DFFF, starts at $5938
        .segment "GAME"

; ---- update_spawning: start a door if enemies are queued, then run both doors
update_spawning:
        jsr  schedule_door                   ; 5938 20 3E 59             A3F7 BSR schedule_door
        jmp  update_doors                    ; 593B 4C 22 5A             A3F9 JMP update_doors

; ---- schedule_door: prefer the door farther from the player; consume one spawn_pending
schedule_door:
        lda  spawn_pending                   ; 593E AD 66 30             A3FC LDA spawn_pending
        bne  loc_5946                        ; 5941 D0 03                A3FF BEQ loc_A443
        jmp  loc_5A21                        ; 5943 4C 21 5A
loc_5946:
        ldx  #<(door1-80)                    ; 5946 A2 0B                A401 LDU #door1
        stx  rRU                             ; 5948 86 05
        ldx  #>(door1-80)                    ; 594A A2 30
        stx  rRU+1                           ; 594C 86 06
        cla                                  ; 594E 62                   A404 CLRA
        ldx  pl_x                            ; 594F AE 04 31             A405 LDB pl_x
        stx  rB                              ; 5952 86 00
        tax                                  ; 5954 AA                   A408 ADDD <camera_x   ; player's world x
        clc                                  ; 5955 18
        lda  rB                              ; 5956 A5 00
        adc  camera_x+1                      ; 5958 6D D1 2A
        sta  rB                              ; 595B 85 00
        txa                                  ; 595D 8A
        adc  camera_x                        ; 595E 6D D0 2A
        tax                                  ; 5961 AA                   A40A SUBD #$0010
        sec                                  ; 5962 38
        lda  rB                              ; 5963 A5 00
        sbc  #<($0010)                       ; 5965 E9 10
        sta  rB                              ; 5967 85 00
        txa                                  ; 5969 8A
        sbc  #>($0010)                       ; 596A E9 00
        sta  tmp_52                          ; 596C 8D 52 2A             A40D STD <tmp_52
        ldx  rB                              ; 596F A6 00
        stx  tmp_52+1                        ; 5971 8E 53 2A
        ldy  #75                             ; 5974 A0 4B                A40F SUBD <<-6,U
        tax                                  ; 5976 AA
        sec                                  ; 5977 38
        lda  rB                              ; 5978 A5 00
        sbc  (rRU),y                         ; 597A F1 05
        sta  rB                              ; 597C 85 00
        txa                                  ; 597E 8A
        dey                                  ; 597F 88
        sbc  (rRU),y                         ; 5980 F1 05
        bcs  loc_5999                        ; 5982 B0 15                A411 BCC loc_A418
        eor  #$FF                            ; 5984 49 FF                A413 COMA
        tax                                  ; 5986 AA                   A414 COMB
        lda  rB                              ; 5987 A5 00
        eor  #$FF                            ; 5989 49 FF
        sta  rB                              ; 598B 85 00
        sax                                  ; 598D 22
        tax                                  ; 598E AA                   A415 ADDD #$0001
        clc                                  ; 598F 18
        lda  rB                              ; 5990 A5 00
        adc  #<($0001)                       ; 5992 69 01
        sta  rB                              ; 5994 85 00
        txa                                  ; 5996 8A
        adc  #>($0001)                       ; 5997 69 00
loc_5999:
        sta  tmp_54                          ; 5999 8D 54 2A             A418 STD <tmp_54
        ldx  rB                              ; 599C A6 00
        stx  tmp_54+1                        ; 599E 8E 55 2A
        ldx  tmp_52+1                        ; 59A1 AE 53 2A             A41A LDD <tmp_52
        stx  rB                              ; 59A4 86 00
        lda  tmp_52                          ; 59A6 AD 52 2A
        ldy  #86                             ; 59A9 A0 56                A41C SUBD <<5,U
        tax                                  ; 59AB AA
        sec                                  ; 59AC 38
        lda  rB                              ; 59AD A5 00
        sbc  (rRU),y                         ; 59AF F1 05
        sta  rB                              ; 59B1 85 00
        txa                                  ; 59B3 8A
        dey                                  ; 59B4 88
        sbc  (rRU),y                         ; 59B5 F1 05
        bcs  loc_59CE                        ; 59B7 B0 15                A41E BCC loc_A425
        eor  #$FF                            ; 59B9 49 FF                A420 COMA
        tax                                  ; 59BB AA                   A421 COMB
        lda  rB                              ; 59BC A5 00
        eor  #$FF                            ; 59BE 49 FF
        sta  rB                              ; 59C0 85 00
        sax                                  ; 59C2 22
        tax                                  ; 59C3 AA                   A422 ADDD #$0001
        clc                                  ; 59C4 18
        lda  rB                              ; 59C5 A5 00
        adc  #<($0001)                       ; 59C7 69 01
        sta  rB                              ; 59C9 85 00
        txa                                  ; 59CB 8A
        adc  #>($0001)                       ; 59CC 69 00
loc_59CE:
        cmp  tmp_54                          ; 59CE CD 54 2A             A425 CMPD <tmp_54
        bne  loc_59D8                        ; 59D1 D0 05
        ldx  rB                              ; 59D3 A6 00
        cpx  tmp_54+1                        ; 59D5 EC 55 2A
loc_59D8:
        bcc  loc_59F1                        ; 59D8 90 17                A428 BLS loc_A432
        beq  loc_59F1                        ; 59DA F0 15
        ldy  #80                             ; 59DC A0 50                A42A LDA ,U
        lda  (rRU),y                         ; 59DE B1 05
        beq  open_door                       ; 59E0 F0 35                A42C BEQ open_door
        tax                                  ; 59E2 AA                   A42E LEAU <<-$0B,U
        sec                                  ; 59E3 38
        lda  rRU                             ; 59E4 A5 05
        sbc  #11                             ; 59E6 E9 0B
        sta  rRU                             ; 59E8 85 05
        bcs  loc_59EE                        ; 59EA B0 02
        dec  rRU+1                           ; 59EC C6 06
loc_59EE:
        txa                                  ; 59EE 8A
        bra  loc_5A11                        ; 59EF 80 20                A430 BRA loc_A43A
loc_59F1:
        tax                                  ; 59F1 AA                   A432 LEAU <<-$0B,U
        sec                                  ; 59F2 38
        lda  rRU                             ; 59F3 A5 05
        sbc  #11                             ; 59F5 E9 0B
        sta  rRU                             ; 59F7 85 05
        bcs  loc_59FD                        ; 59F9 B0 02
        dec  rRU+1                           ; 59FB C6 06
loc_59FD:
        txa                                  ; 59FD 8A
        ldy  #80                             ; 59FE A0 50                A434 LDA ,U
        lda  (rRU),y                         ; 5A00 B1 05
        beq  open_door                       ; 5A02 F0 13                A436 BEQ open_door
        tax                                  ; 5A04 AA                   A438 LEAU <<$0B,U
        clc                                  ; 5A05 18
        lda  rRU                             ; 5A06 A5 05
        adc  #11                             ; 5A08 69 0B
        sta  rRU                             ; 5A0A 85 05
        bcc  loc_5A10                        ; 5A0C 90 02
        inc  rRU+1                           ; 5A0E E6 06
loc_5A10:
        txa                                  ; 5A10 8A
loc_5A11:
        ldy  #80                             ; 5A11 A0 50                A43A LDA ,U
        lda  (rRU),y                         ; 5A13 B1 05
        bne  loc_5A21                        ; 5A15 D0 0A                A43C BNE loc_A443
open_door:
        ldy  #80                             ; 5A17 A0 50                A43E INC ,U
        lda  (rRU),y                         ; 5A19 B1 05
        inc  a                               ; 5A1B 1A
        sta  (rRU),y                         ; 5A1C 91 05
        dec  spawn_pending                   ; 5A1E CE 66 30             A440 DEC spawn_pending
loc_5A21:
        rts                                  ; 5A21 60                   A443 RTS

; ---- update_doors: state machine per door record (byte 0)
update_doors:
        ldx  #<(spawner_records-80)          ; 5A22 A2 00                A444 LDU #spawner_records
        stx  rRU                             ; 5A24 86 05
        ldx  #>(spawner_records-80)          ; 5A26 A2 30
        stx  rRU+1                           ; 5A28 86 06
        lda  #$02                            ; 5A2A A9 02                A447 LDA #$02
        sta  tmp_53                          ; 5A2C 8D 53 2A             A449 STA <tmp_53
loc_5A2F:
        ldx  #<(door_state_tbl-80)           ; 5A2F A2 9F                A44B LDY #door_state_tbl
        stx  rRY                             ; 5A31 86 03
        ldx  #>(door_state_tbl-80)           ; 5A33 A2 D8
        stx  rRY+1                           ; 5A35 86 04
        ldy  #80                             ; 5A37 A0 50                A44F LDA ,U
        lda  (rRU),y                         ; 5A39 B1 05
        asl  a                               ; 5A3B 0A                   A451 LSLA
        clc                                  ; 5A3C 18                   A452 JSR [A,Y]
        adc  #80                             ; 5A3D 69 50
        tay                                  ; 5A3F A8
        lda  (rRY),y                         ; 5A40 B1 03
        sta  rJ+1                            ; 5A42 85 0C
        iny                                  ; 5A44 C8
        lda  (rRY),y                         ; 5A45 B1 03
        sta  rJ                              ; 5A47 85 0B
        jsr  rcall_J                         ; 5A49 20 98 E2
        tax                                  ; 5A4C AA                   A454 LEAU <<$0B,U
        clc                                  ; 5A4D 18
        lda  rRU                             ; 5A4E A5 05
        adc  #11                             ; 5A50 69 0B
        sta  rRU                             ; 5A52 85 05
        bcc  loc_5A58                        ; 5A54 90 02
        inc  rRU+1                           ; 5A56 E6 06
loc_5A58:
        txa                                  ; 5A58 8A
        dec  tmp_53                          ; 5A59 CE 53 2A             A456 DEC <tmp_53
        bne  loc_5A2F                        ; 5A5C D0 D1                A458 BNE loc_A44B
        rts                                  ; 5A5E 60                   A45A RTS
door_open:
        ldx  #<(door_gfx_a_ptr_tbl-80)       ; 5A5F A2 F6                A45B LDY #door_gfx_a_ptr_tbl
        stx  rRY                             ; 5A61 86 03
        ldx  #>(door_gfx_a_ptr_tbl-80)       ; 5A63 A2 D8
        stx  rRY+1                           ; 5A65 86 04
        lda  stage_x2                        ; 5A67 AD B9 2A             A45F LDA <stage_x2
        tax                                  ; 5A6A AA                   A461 LDY A,Y
        clc                                  ; 5A6B 18
        adc  #81                             ; 5A6C 69 51
        tay                                  ; 5A6E A8
        txa                                  ; 5A6F 8A
        lda  (rRY),y                         ; 5A70 B1 03
        sec                                  ; 5A72 38
        sbc  #80                             ; 5A73 E9 50
        sta  rT                              ; 5A75 85 09
        dey                                  ; 5A77 88
        lda  (rRY),y                         ; 5A78 B1 03
        sbc  #0                              ; 5A7A E9 00
        sta  rRY+1                           ; 5A7C 85 04
        lda  rT                              ; 5A7E A5 09
        sta  rRY                             ; 5A80 85 03
        jsr  draw_tile_rect                  ; 5A82 20 08 5D             A464 JSR draw_tile_rect   ; draw the open-door tiles for this stage
        lda  #$20                            ; 5A85 A9 20                A467 LDA #$20
        ldy  #82                             ; 5A87 A0 52                A469 STA <<2,U
        sta  (rRU),y                         ; 5A89 91 05
        ldy  #80                             ; 5A8B A0 50                A46B INC ,U
        lda  (rRU),y                         ; 5A8D B1 05
        inc  a                               ; 5A8F 1A
        sta  (rRU),y                         ; 5A90 91 05
door_idle:
        rts                                  ; 5A92 60                   A46D RTS
door_wait_slot:
        ldy  #82                             ; 5A93 A0 52                A46E DEC <<2,U
        lda  (rRU),y                         ; 5A95 B1 05
        dec  a                               ; 5A97 3A
        sta  (rRU),y                         ; 5A98 91 05
        bne  loc_5AE7                        ; 5A9A D0 4B                A470 BNE loc_A48E
        jsr  find_free_enemy_slot            ; 5A9C 20 D3 5C             A472 JSR find_free_enemy_slot   ; no free enemy slot: retry next frame
        bcc  loc_5AA9                        ; 5A9F 90 08                A475 BCC loc_A47A
        ldy  #82                             ; 5AA1 A0 52                A477 INC <<2,U
        lda  (rRU),y                         ; 5AA3 B1 05
        inc  a                               ; 5AA5 1A
        sta  (rRU),y                         ; 5AA6 91 05
        rts                                  ; 5AA8 60                   A479 RTS
loc_5AA9:
        ldy  #90                             ; 5AA9 A0 5A                A47A STX <<9,U
        clc                                  ; 5AAB 18
        lda  rRX                             ; 5AAC A5 01
        adc  #80                             ; 5AAE 69 50
        sta  (rRU),y                         ; 5AB0 91 05
        dey                                  ; 5AB2 88
        lda  rRX+1                           ; 5AB3 A5 02
        adc  #0                              ; 5AB5 69 00
        sta  (rRU),y                         ; 5AB7 91 05
        ldx  #<($2080)                       ; 5AB9 A2 80                A47C LDD #$2080
        stx  rB                              ; 5ABB 86 00
        lda  #>($2080)                       ; 5ABD A9 20
        ldy  #72                             ; 5ABF A0 48                A47F STD <<-8,X
        sta  (rRX),y                         ; 5AC1 91 01
        iny                                  ; 5AC3 C8
        lda  rB                              ; 5AC4 A5 00
        sta  (rRX),y                         ; 5AC6 91 01
        ldx  #<($0107)                       ; 5AC8 A2 07                A481 LDD #$0107
        stx  rB                              ; 5ACA 86 00
        lda  #>($0107)                       ; 5ACC A9 01
        ldy  #64                             ; 5ACE A0 40                A484 STD <<-$10,X
        sta  (rRX),y                         ; 5AD0 91 01
        iny                                  ; 5AD2 C8
        lda  rB                              ; 5AD3 A5 00
        sta  (rRX),y                         ; 5AD5 91 01
        jsr  place_at_door                   ; 5AD7 20 F5 5B             A486 BSR place_at_door
        lda  #$40                            ; 5ADA A9 40                A488 LDA #$40
        ldy  #82                             ; 5ADC A0 52                A48A STA <<2,U
        sta  (rRU),y                         ; 5ADE 91 05
        ldy  #80                             ; 5AE0 A0 50                A48C INC ,U
        lda  (rRU),y                         ; 5AE2 B1 05
        inc  a                               ; 5AE4 1A
        sta  (rRU),y                         ; 5AE5 91 05
loc_5AE7:
        rts                                  ; 5AE7 60                   A48E RTS
door_blink:
        ldy  #90                             ; 5AE8 A0 5A                A48F LDX <<9,U
        lda  (rRU),y                         ; 5AEA B1 05
        sec                                  ; 5AEC 38
        sbc  #80                             ; 5AED E9 50
        sta  rRX                             ; 5AEF 85 01
        dey                                  ; 5AF1 88
        lda  (rRU),y                         ; 5AF2 B1 05
        sbc  #0                              ; 5AF4 E9 00
        sta  rRX+1                           ; 5AF6 85 02
        ldy  #82                             ; 5AF8 A0 52                A491 DEC <<2,U
        lda  (rRU),y                         ; 5AFA B1 05
        dec  a                               ; 5AFC 3A
        sta  (rRU),y                         ; 5AFD 91 05
        beq  door_release                    ; 5AFF F0 18                A493 BEQ door_release
        lda  #$05                            ; 5B01 A9 05                A495 LDA #$05
        ldx  frame_count_lo                  ; 5B03 AE 20 2A             A497 LDB <frame_count_lo
        stx  rB                              ; 5B06 86 00
        tax                                  ; 5B08 AA                   A499 ANDB #$08
        lda  rB                              ; 5B09 A5 00
        and  #$08                            ; 5B0B 29 08
        sta  rB                              ; 5B0D 85 00
        sax                                  ; 5B0F 22
        beq  loc_5B14                        ; 5B10 F0 02                A49B BEQ loc_A49F
        lda  #$20                            ; 5B12 A9 20                A49D LDA #$20
loc_5B14:
        ldy  #72                             ; 5B14 A0 48                A49F STA <<-8,X
        sta  (rRX),y                         ; 5B16 91 01
        rts                                  ; 5B18 60                   A4A1 RTS
door_release:
        ldx  rRU                             ; 5B19 A6 05                A4A2 PSHS U,X
        phx                                  ; 5B1B DA
        ldx  rRU+1                           ; 5B1C A6 06
        phx                                  ; 5B1E DA
        ldx  rRX                             ; 5B1F A6 01
        phx                                  ; 5B21 DA
        ldx  rRX+1                           ; 5B22 A6 02
        phx                                  ; 5B24 DA
        jsr  enemy_slot_reset                ; 5B25 20 55 84             A4A4 JSR enemy_slot_reset
        plx                                  ; 5B28 FA                   A4A7 PULS X,U
        stx  rRX+1                           ; 5B29 86 02
        plx                                  ; 5B2B FA
        stx  rRX                             ; 5B2C 86 01
        plx                                  ; 5B2E FA
        stx  rRU+1                           ; 5B2F 86 06
        plx                                  ; 5B31 FA
        stx  rRU                             ; 5B32 86 05
        lda  #$07                            ; 5B34 A9 07                A4A9 LDA #$07
        ldy  #65                             ; 5B36 A0 41                A4AB STA <<-$0F,X   ; state 7: emerging
        sta  (rRX),y                         ; 5B38 91 01
        jsr  place_at_door                   ; 5B3A 20 F5 5B             A4AD BSR place_at_door
        lda  difficulty                      ; 5B3D AD 7C 2A             A4AF LDA <difficulty   ; delay threshold shrinks with difficulty
        eor  #$FF                            ; 5B40 49 FF                A4B1 COMA
        and  #$1F                            ; 5B42 29 1F                A4B2 ANDA #$1F
        lsr  a                               ; 5B44 4A                   A4B4 LSRA
        lsr  a                               ; 5B45 4A                   A4B5 LSRA
        ldx  #$FF                            ; 5B46 A2 FF                A4B6 LDB #$FF
        stx  rB                              ; 5B48 86 00
        jsr  mul8                            ; 5B4A 20 D4 E5             A4B8 MUL
        tax                                  ; 5B4D AA                   A4B9 ADDD #$000A
        clc                                  ; 5B4E 18
        lda  rB                              ; 5B4F A5 00
        adc  #<($000A)                       ; 5B51 69 0A
        sta  rB                              ; 5B53 85 00
        txa                                  ; 5B55 8A
        adc  #>($000A)                       ; 5B56 69 00
        sta  door_open_delay                 ; 5B58 8D 58 2A             A4BC STD <door_open_delay
        ldx  rB                              ; 5B5B A6 00
        stx  door_open_delay+1               ; 5B5D 8E 59 2A
        ldx  stage_time_initial+1            ; 5B60 AE C7 2A             A4BE LDD <stage_time_initial   ; time elapsed in the round
        stx  rB                              ; 5B63 86 00
        lda  stage_time_initial              ; 5B65 AD C6 2A
        tax                                  ; 5B68 AA                   A4C0 SUBD <stage_timer
        sec                                  ; 5B69 38
        lda  rB                              ; 5B6A A5 00
        sbc  stage_timer+1                   ; 5B6C ED 86 2A
        sta  rB                              ; 5B6F 85 00
        txa                                  ; 5B71 8A
        sbc  stage_timer                     ; 5B72 ED 85 2A
        cmp  door_open_delay                 ; 5B75 CD 58 2A             A4C2 CMPD <door_open_delay
        bne  loc_5B7F                        ; 5B78 D0 05
        ldx  rB                              ; 5B7A A6 00
        cpx  door_open_delay+1               ; 5B7C EC 59 2A
loc_5B7F:
        bcc  door_emerge                     ; 5B7F 90 4C                A4C5 BCS door_emerge
        cla                                  ; 5B81 62                   A4C7 CLRA
        ldx  pl_x                            ; 5B82 AE 04 31             A4C8 LDB pl_x
        stx  rB                              ; 5B85 86 00
        tax                                  ; 5B87 AA                   A4CB ADDD <camera_x
        clc                                  ; 5B88 18
        lda  rB                              ; 5B89 A5 00
        adc  camera_x+1                      ; 5B8B 6D D1 2A
        sta  rB                              ; 5B8E 85 00
        txa                                  ; 5B90 8A
        adc  camera_x                        ; 5B91 6D D0 2A
        tax                                  ; 5B94 AA                   A4CD SUBD #$0010
        sec                                  ; 5B95 38
        lda  rB                              ; 5B96 A5 00
        sbc  #<($0010)                       ; 5B98 E9 10
        sta  rB                              ; 5B9A 85 00
        txa                                  ; 5B9C 8A
        sbc  #>($0010)                       ; 5B9D E9 00
        ldy  #86                             ; 5B9F A0 56                A4D0 CMPD <<5,U
        dey                                  ; 5BA1 88
        cmp  (rRU),y                         ; 5BA2 D1 05
        bne  loc_5BAD                        ; 5BA4 D0 07
        iny                                  ; 5BA6 C8
        tax                                  ; 5BA7 AA
        lda  rB                              ; 5BA8 A5 00
        cmp  (rRU),y                         ; 5BAA D1 05
        sax                                  ; 5BAC 22
loc_5BAD:
        beq  loc_5BB1                        ; 5BAD F0 02                A4D3 BHI loc_A4D9
        bcs  loc_5BB5                        ; 5BAF B0 04
loc_5BB1:
        lda  #$02                            ; 5BB1 A9 02                A4D5 LDA #$02
        bra  loc_5BB6                        ; 5BB3 80 01                A4D7 BRA loc_A4DA
loc_5BB5:
        cla                                  ; 5BB5 62                   A4D9 CLRA
loc_5BB6:
        ldy  #77                             ; 5BB6 A0 4D                A4DA STA <<-3,X   ; late in the round: jump out (direction 1 or 3) according to the player's side
        sta  (rRX),y                         ; 5BB8 91 01
        ldx  rRU                             ; 5BBA A6 05                A4DC PSHS U
        phx                                  ; 5BBC DA
        ldx  rRU+1                           ; 5BBD A6 06
        phx                                  ; 5BBF DA
        ldy  #77                             ; 5BC0 A0 4D                A4DE INC <<-3,X
        lda  (rRX),y                         ; 5BC2 B1 01
        inc  a                               ; 5BC4 1A
        sta  (rRX),y                         ; 5BC5 91 01
        plx                                  ; 5BC7 FA                   A4E0 PULS U
        stx  rRU+1                           ; 5BC8 86 06
        plx                                  ; 5BCA FA
        stx  rRU                             ; 5BCB 86 05
door_emerge:
        ldy  #70                             ; 5BCD A0 46                A4E2 LDA <<-$0A,X
        lda  (rRX),y                         ; 5BCF B1 01
        clc                                  ; 5BD1 18                   A4E4 ADDA #$0C
        adc  #$0C                            ; 5BD2 69 0C
        ldy  #70                             ; 5BD4 A0 46                A4E6 STA <<-$0A,X
        sta  (rRX),y                         ; 5BD6 91 01
        clc                                  ; 5BD8 18                   A4E8 ADDA #$10
        adc  #$10                            ; 5BD9 69 10
        ldy  #102                            ; 5BDB A0 66                A4EA STA <$16,X
        sta  (rRX),y                         ; 5BDD 91 01
        ldy  #68                             ; 5BDF A0 44                A4ED LDA <<-$0C,X
        lda  (rRX),y                         ; 5BE1 B1 01
        ldy  #100                            ; 5BE3 A0 64                A4EF STA <$14,X
        sta  (rRX),y                         ; 5BE5 91 01
        lda  #$0A                            ; 5BE7 A9 0A                A4F2 LDA #$0A
        ldy  #82                             ; 5BE9 A0 52                A4F4 STA <<2,U
        sta  (rRU),y                         ; 5BEB 91 05
        ldy  #80                             ; 5BED A0 50                A4F6 INC ,U
        lda  (rRU),y                         ; 5BEF B1 05
        inc  a                               ; 5BF1 1A
        sta  (rRU),y                         ; 5BF2 91 05
        rts                                  ; 5BF4 60                   A4F8 RTS

; ---- place_at_door: actor position from the door record
place_at_door:
        ldy  #86                             ; 5BF5 A0 56                A4F9 LDD <<5,U
        lda  (rRU),y                         ; 5BF7 B1 05
        sta  rB                              ; 5BF9 85 00
        dey                                  ; 5BFB 88
        lda  (rRU),y                         ; 5BFC B1 05
        tax                                  ; 5BFE AA                   A4FB SUBD <camera_x
        sec                                  ; 5BFF 38
        lda  rB                              ; 5C00 A5 00
        sbc  camera_x+1                      ; 5C02 ED D1 2A
        sta  rB                              ; 5C05 85 00
        txa                                  ; 5C07 8A
        sbc  camera_x                        ; 5C08 ED D0 2A
        tax                                  ; 5C0B AA                   A4FD ADDD #$0010
        clc                                  ; 5C0C 18
        lda  rB                              ; 5C0D A5 00
        adc  #<($0010)                       ; 5C0F 69 10
        sta  rB                              ; 5C11 85 00
        txa                                  ; 5C13 8A
        adc  #>($0010)                       ; 5C14 69 00
        ldy  #68                             ; 5C16 A0 44                A500 STB <<-$0C,X
        lda  rB                              ; 5C18 A5 00
        sta  (rRX),y                         ; 5C1A 91 01
        ldy  #87                             ; 5C1C A0 57                A502 LDA <<7,U
        lda  (rRU),y                         ; 5C1E B1 05
        ldy  #70                             ; 5C20 A0 46                A504 STA <<-$0A,X
        sta  (rRX),y                         ; 5C22 91 01
        rts                                  ; 5C24 60                   A506 RTS

; ---- unreferenced copy of the facing code above; dead code
unused_face_player:
        cla                                  ; 5C25 62                   A507 CLRA
        ldx  pl_x                            ; 5C26 AE 04 31             A508 LDB pl_x
        stx  rB                              ; 5C29 86 00
        tax                                  ; 5C2B AA                   A50B ADDD <camera_x
        clc                                  ; 5C2C 18
        lda  rB                              ; 5C2D A5 00
        adc  camera_x+1                      ; 5C2F 6D D1 2A
        sta  rB                              ; 5C32 85 00
        txa                                  ; 5C34 8A
        adc  camera_x                        ; 5C35 6D D0 2A
        tax                                  ; 5C38 AA                   A50D SUBD #$0010
        sec                                  ; 5C39 38
        lda  rB                              ; 5C3A A5 00
        sbc  #<($0010)                       ; 5C3C E9 10
        sta  rB                              ; 5C3E 85 00
        txa                                  ; 5C40 8A
        sbc  #>($0010)                       ; 5C41 E9 00
        ldy  #86                             ; 5C43 A0 56                A510 CMPD <<5,U
        dey                                  ; 5C45 88
        cmp  (rRU),y                         ; 5C46 D1 05
        bne  loc_5C51                        ; 5C48 D0 07
        iny                                  ; 5C4A C8
        tax                                  ; 5C4B AA
        lda  rB                              ; 5C4C A5 00
        cmp  (rRU),y                         ; 5C4E D1 05
        sax                                  ; 5C50 22
loc_5C51:
        beq  loc_5C55                        ; 5C51 F0 02                A513 BHI loc_A519
        bcs  loc_5C59                        ; 5C53 B0 04
loc_5C55:
        lda  #$02                            ; 5C55 A9 02                A515 LDA #$02
        bra  loc_5C5A                        ; 5C57 80 01                A517 BRA loc_A51A
loc_5C59:
        cla                                  ; 5C59 62                   A519 CLRA
loc_5C5A:
        ldy  #77                             ; 5C5A A0 4D                A51A STA <<-3,X
        sta  (rRX),y                         ; 5C5C 91 01
        ldx  rRU                             ; 5C5E A6 05                A51C PSHS U
        phx                                  ; 5C60 DA
        ldx  rRU+1                           ; 5C61 A6 06
        phx                                  ; 5C63 DA
        ldy  #77                             ; 5C64 A0 4D                A51E INC <<-3,X
        lda  (rRX),y                         ; 5C66 B1 01
        inc  a                               ; 5C68 1A
        sta  (rRX),y                         ; 5C69 91 01
        plx                                  ; 5C6B FA                   A520 PULS U
        stx  rRU+1                           ; 5C6C 86 06
        plx                                  ; 5C6E FA
        stx  rRU                             ; 5C6F 86 05
        rts                                  ; 5C71 60                   A522 RTS
door_close:
        ldy  #82                             ; 5C72 A0 52                A523 DEC <<2,U
        lda  (rRU),y                         ; 5C74 B1 05
        dec  a                               ; 5C76 3A
        sta  (rRU),y                         ; 5C77 91 05
        bne  loc_5CC3                        ; 5C79 D0 48                A525 BNE loc_A53D
        ldy  #90                             ; 5C7B A0 5A                A527 LDX <<9,U
        lda  (rRU),y                         ; 5C7D B1 05
        sec                                  ; 5C7F 38
        sbc  #80                             ; 5C80 E9 50
        sta  rRX                             ; 5C82 85 01
        dey                                  ; 5C84 88
        lda  (rRU),y                         ; 5C85 B1 05
        sbc  #0                              ; 5C87 E9 00
        sta  rRX+1                           ; 5C89 85 02
        ldy  #65                             ; 5C8B A0 41                A529 CLR <<-$0F,X   ; the enemy becomes active
        cla                                  ; 5C8D 62
        sta  (rRX),y                         ; 5C8E 91 01
        ldx  #<(door_gfx_b_ptr_tbl-80)       ; 5C90 A2 AB                A52B LDY #door_gfx_b_ptr_tbl
        stx  rRY                             ; 5C92 86 03
        ldx  #>(door_gfx_b_ptr_tbl-80)       ; 5C94 A2 D8
        stx  rRY+1                           ; 5C96 86 04
        lda  stage_x2                        ; 5C98 AD B9 2A             A52F LDA <stage_x2
        tax                                  ; 5C9B AA                   A531 LDY A,Y
        clc                                  ; 5C9C 18
        adc  #81                             ; 5C9D 69 51
        tay                                  ; 5C9F A8
        txa                                  ; 5CA0 8A
        lda  (rRY),y                         ; 5CA1 B1 03
        sec                                  ; 5CA3 38
        sbc  #80                             ; 5CA4 E9 50
        sta  rT                              ; 5CA6 85 09
        dey                                  ; 5CA8 88
        lda  (rRY),y                         ; 5CA9 B1 03
        sbc  #0                              ; 5CAB E9 00
        sta  rRY+1                           ; 5CAD 85 04
        lda  rT                              ; 5CAF A5 09
        sta  rRY                             ; 5CB1 85 03
        jsr  draw_tile_rect                  ; 5CB3 20 08 5D             A534 JSR draw_tile_rect   ; draw the closed-door tiles
        lda  #$18                            ; 5CB6 A9 18                A537 LDA #$18
        ldy  #82                             ; 5CB8 A0 52                A539 STA <<2,U
        sta  (rRU),y                         ; 5CBA 91 05
        ldy  #80                             ; 5CBC A0 50                A53B INC ,U
        lda  (rRU),y                         ; 5CBE B1 05
        inc  a                               ; 5CC0 1A
        sta  (rRU),y                         ; 5CC1 91 05
loc_5CC3:
        rts                                  ; 5CC3 60                   A53D RTS
door_cooldown:
        ldy  #82                             ; 5CC4 A0 52                A53E DEC <<2,U
        lda  (rRU),y                         ; 5CC6 B1 05
        dec  a                               ; 5CC8 3A
        sta  (rRU),y                         ; 5CC9 91 05
        bne  loc_5CD2                        ; 5CCB D0 05                A540 BNE loc_A544
        ldy  #80                             ; 5CCD A0 50                A542 CLR ,U
        cla                                  ; 5CCF 62
        sta  (rRU),y                         ; 5CD0 91 05
loc_5CD2:
        rts                                  ; 5CD2 60                   A544 RTS

; ---- find_free_enemy_slot: X = free slot, carry set if none
find_free_enemy_slot:
        ldx  #$03                            ; 5CD3 A2 03                A545 LDB #$03
        stx  rB                              ; 5CD5 86 00
        lda  boss_round                      ; 5CD7 AD 98 2A             A547 LDA <boss_round
        cmp  #$01                            ; 5CDA C9 01                A549 CMPA #$01
        beq  loc_5CE2                        ; 5CDC F0 04                A54B BEQ loc_A54F
        ldx  #$05                            ; 5CDE A2 05                A54D LDB #$05
        stx  rB                              ; 5CE0 86 00
loc_5CE2:
        ldx  #<(enemy_ix-80)                 ; 5CE2 A2 60                A54F LDX #enemy_ix
        stx  rRX                             ; 5CE4 86 01
        ldx  #>(enemy_ix-80)                 ; 5CE6 A2 31
        stx  rRX+1                           ; 5CE8 86 02
loc_5CEA:
        ldy  #64                             ; 5CEA A0 40                A552 LDA <<-$10,X
        lda  (rRX),y                         ; 5CEC B1 01
        beq  loc_5D05                        ; 5CEE F0 15                A554 BEQ loc_A55E
        tax                                  ; 5CF0 AA                   A556 LEAX <$40,X
        clc                                  ; 5CF1 18
        lda  rRX                             ; 5CF2 A5 01
        adc  #64                             ; 5CF4 69 40
        sta  rRX                             ; 5CF6 85 01
        bcc  loc_5CFC                        ; 5CF8 90 02
        inc  rRX+1                           ; 5CFA E6 02
loc_5CFC:
        txa                                  ; 5CFC 8A
        dec  rB                              ; 5CFD C6 00                A559 DECB
        bne  loc_5CEA                        ; 5CFF D0 E9                A55A BNE loc_A552
        eor  #$FF                            ; 5D01 49 FF                A55C COMA
        sec                                  ; 5D03 38
        rts                                  ; 5D04 60                   A55D RTS
loc_5D05:
        cla                                  ; 5D05 62                   A55E CLRA
        clc                                  ; 5D06 18
        rts                                  ; 5D07 60                   A55F RTS

; ---- draw_tile_rect: copy rows of width +8 from Y to the address at +3 (U), going up one
; row each time, until a 0 byte
draw_tile_rect:
        ldy  #84                             ; 5D08 A0 54                A560 LDX <<3,U
        lda  (rRU),y                         ; 5D0A B1 05
        sec                                  ; 5D0C 38
        sbc  #80                             ; 5D0D E9 50
        sta  rRX                             ; 5D0F 85 01
        dey                                  ; 5D11 88
        lda  (rRU),y                         ; 5D12 B1 05
        sbc  #0                              ; 5D14 E9 00
        sta  rRX+1                           ; 5D16 85 02
loc_5D18:
        ldy  #88                             ; 5D18 A0 58                A562 LDA <<8,U
        lda  (rRU),y                         ; 5D1A B1 05
loc_5D1C:
        ldy  #80                             ; 5D1C A0 50                A564 LDB ,Y+
        tax                                  ; 5D1E AA
        lda  (rRY),y                         ; 5D1F B1 03
        sta  rB                              ; 5D21 85 00
        sax                                  ; 5D23 22
        inc  rRY                             ; 5D24 E6 03
        bne  loc_5D2A                        ; 5D26 D0 02
        inc  rRY+1                           ; 5D28 E6 04
loc_5D2A:
        ldy  #80                             ; 5D2A A0 50                A566 STB ,X+
        tax                                  ; 5D2C AA
        lda  rB                              ; 5D2D A5 00
        phx                                  ; 5D2F DA
        jsr  vputX                           ; 5D30 20 F6 E4
        plx                                  ; 5D33 FA
        sax                                  ; 5D34 22
        inc  rRX                             ; 5D35 E6 01
        bne  loc_5D3B                        ; 5D37 D0 02
        inc  rRX+1                           ; 5D39 E6 02
loc_5D3B:
        dec  a                               ; 5D3B 3A                   A568 DECA
        bne  loc_5D1C                        ; 5D3C D0 DE                A569 BNE loc_A564
        ldy  #80                             ; 5D3E A0 50                A56B LDB ,Y
        lda  (rRY),y                         ; 5D40 B1 03
        sta  rB                              ; 5D42 85 00
        beq  loc_5D62                        ; 5D44 F0 1C                A56D BEQ loc_A578
        ldy  #88                             ; 5D46 A0 58                A56F LDA <<8,U
        lda  (rRU),y                         ; 5D48 B1 05
        clc                                  ; 5D4A 18                   A571 ADDA #$20
        adc  #$20                            ; 5D4B 69 20
        eor  #$FF                            ; 5D4D 49 FF                A573 NEGA
        inc  a                               ; 5D4F 1A
        clx                                  ; 5D50 82                   A574 LEAX A,X
        ora  #0                              ; 5D51 09 00
        bpl  loc_5D56                        ; 5D53 10 01
        dex                                  ; 5D55 CA
loc_5D56:
        clc                                  ; 5D56 18
        adc  rRX                             ; 5D57 65 01
        sta  rRX                             ; 5D59 85 01
        txa                                  ; 5D5B 8A
        adc  rRX+1                           ; 5D5C 65 02
        sta  rRX+1                           ; 5D5E 85 02
        bra  loc_5D18                        ; 5D60 80 B6                A576 BRA loc_A562
loc_5D62:
        rts                                  ; 5D62 60                   A578 RTS

; ---- update_time_warning: time warning banner of two sprites crossing the screen
update_time_warning:
        lda  hurry_active                    ; 5D63 AD 68 30             A579 LDA hurry_active
        bne  loc_5D6B                        ; 5D66 D0 03                A57C BEQ loc_A5B7
        jmp  loc_5E09                        ; 5D68 4C 09 5E
loc_5D6B:
        ldx  #<(spr33C0_ix-80)               ; 5D6B A2 80                A57E LDX #spr33C0_ix
        stx  rRX                             ; 5D6D 86 01
        ldx  #>(spr33C0_ix-80)               ; 5D6F A2 33
        stx  rRX+1                           ; 5D71 86 02
        ldx  #<(time_warning_state_tbl-80)   ; 5D73 A2 41                A581 LDU #time_warning_state_tbl
        stx  rRU                             ; 5D75 86 05
        ldx  #>(time_warning_state_tbl-80)   ; 5D77 A2 D9
        stx  rRU+1                           ; 5D79 86 06
        lda  time_warning_step               ; 5D7B AD 69 30             A584 LDA time_warning_step
        asl  a                               ; 5D7E 0A                   A587 LSLA
        clc                                  ; 5D7F 18                   A588 JMP [A,U]
        adc  #80                             ; 5D80 69 50
        tay                                  ; 5D82 A8
        lda  (rRU),y                         ; 5D83 B1 05
        sta  rJ+1                            ; 5D85 85 0C
        iny                                  ; 5D87 C8
        lda  (rRU),y                         ; 5D88 B1 05
        sta  rJ                              ; 5D8A 85 0B
        jmp  (rJ+$2000)                      ; 5D8C 6C 0B 20
warning_init:
        ldx  #<(time_warning_init_tbl-80)    ; 5D8F A2 47                A58A LDU #time_warning_init_tbl
        stx  rRU                             ; 5D91 86 05
        ldx  #>(time_warning_init_tbl-80)    ; 5D93 A2 D9
        stx  rRU+1                           ; 5D95 86 06
        lda  #$02                            ; 5D97 A9 02                A58D LDA #$02
        sta  tmp_50                          ; 5D99 8D 50 2A             A58F STA <tmp_50
loc_5D9C:
        ldy  #81                             ; 5D9C A0 51                A591 LDD ,U++
        lda  (rRU),y                         ; 5D9E B1 05
        sta  rB                              ; 5DA0 85 00
        dey                                  ; 5DA2 88
        lda  (rRU),y                         ; 5DA3 B1 05
        tax                                  ; 5DA5 AA
        clc                                  ; 5DA6 18
        lda  rRU                             ; 5DA7 A5 05
        adc  #2                              ; 5DA9 69 02
        sta  rRU                             ; 5DAB 85 05
        bcc  loc_5DB1                        ; 5DAD 90 02
        inc  rRU+1                           ; 5DAF E6 06
loc_5DB1:
        txa                                  ; 5DB1 8A
        ldy  #64                             ; 5DB2 A0 40                A593 STA <<-$10,X
        sta  (rRX),y                         ; 5DB4 91 01
        ldy  #68                             ; 5DB6 A0 44                A595 STA <<-$0C,X
        sta  (rRX),y                         ; 5DB8 91 01
        ldy  #84                             ; 5DBA A0 54                A597 STA <<4,X
        sta  (rRX),y                         ; 5DBC 91 01
        ldy  #72                             ; 5DBE A0 48                A599 STB <<-8,X
        lda  rB                              ; 5DC0 A5 00
        sta  (rRX),y                         ; 5DC2 91 01
        ldx  #<($9080)                       ; 5DC4 A2 80                A59B LDD #$9080
        stx  rB                              ; 5DC6 86 00
        lda  #>($9080)                       ; 5DC8 A9 90
        ldy  #70                             ; 5DCA A0 46                A59E STA <<-$0A,X
        sta  (rRX),y                         ; 5DCC 91 01
        ldy  #73                             ; 5DCE A0 49                A5A0 STB <<-7,X
        lda  rB                              ; 5DD0 A5 00
        sta  (rRX),y                         ; 5DD2 91 01
        tax                                  ; 5DD4 AA                   A5A2 LEAX <$20,X
        clc                                  ; 5DD5 18
        lda  rRX                             ; 5DD6 A5 01
        adc  #32                             ; 5DD8 69 20
        sta  rRX                             ; 5DDA 85 01
        bcc  loc_5DE0                        ; 5DDC 90 02
        inc  rRX+1                           ; 5DDE E6 02
loc_5DE0:
        txa                                  ; 5DE0 8A
        dec  tmp_50                          ; 5DE1 CE 50 2A             A5A5 DEC <tmp_50
        bne  loc_5D9C                        ; 5DE4 D0 B6                A5A7 BNE loc_A591
        lda  game_active                     ; 5DE6 AD 1E 2A             A5A9 LDA <game_active
        beq  loc_5E06                        ; 5DE9 F0 1B                A5AB BEQ loc_A5B4
        ldx  #<(time_warning_tune_tbl-80)    ; 5DEB A2 4B                A5AD LDU #time_warning_tune_tbl
        stx  rRU                             ; 5DED 86 05
        ldx  #>(time_warning_tune_tbl-80)    ; 5DEF A2 D9
        stx  rRU+1                           ; 5DF1 86 06
        lda  stage_x2                        ; 5DF3 AD B9 2A             A5B0 LDA <stage_x2
        clc                                  ; 5DF6 18                   A5B2 JSR [A,U]   ; stage-dependent sound
        adc  #80                             ; 5DF7 69 50
        tay                                  ; 5DF9 A8
        lda  (rRU),y                         ; 5DFA B1 05
        sta  rJ+1                            ; 5DFC 85 0C
        iny                                  ; 5DFE C8
        lda  (rRU),y                         ; 5DFF B1 05
        sta  rJ                              ; 5E01 85 0B
        jsr  rcall_J                         ; 5E03 20 98 E2
loc_5E06:
        inc  time_warning_step               ; 5E06 EE 69 30             A5B4 INC time_warning_step
loc_5E09:
        rts                                  ; 5E09 60                   A5B7 RTS
warning_enter:
        jsr  warning_scroll                  ; 5E0A 20 1D 5E             A5B8 BSR warning_scroll
        sec                                  ; 5E0D 38                   A5BA SUBA #$A0   ; wait until it reaches the middle (x about $A0)
        sbc  #$A0                            ; 5E0E E9 A0
        clc                                  ; 5E10 18                   A5BC ADDA #$04
        adc  #$04                            ; 5E11 69 04
        cmp  #$08                            ; 5E13 C9 08                A5BE CMPA #$08
        beq  loc_5E19                        ; 5E15 F0 02                A5C0 BHI loc_A5C5
        bcs  loc_5E1C                        ; 5E17 B0 03
loc_5E19:
        inc  time_warning_step               ; 5E19 EE 69 30             A5C2 INC time_warning_step
loc_5E1C:
        rts                                  ; 5E1C 60                   A5C5 RTS

; ---- warning_scroll: move the banner left by 1.5
warning_scroll:
        ldy  #85                             ; 5E1D A0 55                A5C6 LDD <<4,X
        lda  (rRX),y                         ; 5E1F B1 01
        sta  rB                              ; 5E21 85 00
        dey                                  ; 5E23 88
        lda  (rRX),y                         ; 5E24 B1 01
        tax                                  ; 5E26 AA                   A5C8 SUBD #$0180
        sec                                  ; 5E27 38
        lda  rB                              ; 5E28 A5 00
        sbc  #<($0180)                       ; 5E2A E9 80
        sta  rB                              ; 5E2C 85 00
        txa                                  ; 5E2E 8A
        sbc  #>($0180)                       ; 5E2F E9 01
        ldy  #84                             ; 5E31 A0 54                A5CB STD <<4,X
        sta  (rRX),y                         ; 5E33 91 01
        iny                                  ; 5E35 C8
        tax                                  ; 5E36 AA
        lda  rB                              ; 5E37 A5 00
        sta  (rRX),y                         ; 5E39 91 01
        sax                                  ; 5E3B 22
        ldy  #68                             ; 5E3C A0 44                A5CD STA <<-$0C,X
        sta  (rRX),y                         ; 5E3E 91 01
        clc                                  ; 5E40 18                   A5CF ADDA #$10
        adc  #$10                            ; 5E41 69 10
        ldy  #100                            ; 5E43 A0 64                A5D1 STA <$14,X
        sta  (rRX),y                         ; 5E45 91 01
        rts                                  ; 5E47 60                   A5D4 RTS
warning_leave:
        jsr  warning_scroll                  ; 5E48 20 1D 5E             A5D5 BSR warning_scroll
        cmp  #$08                            ; 5E4B C9 08                A5D7 CMPA #$08
        beq  loc_5E51                        ; 5E4D F0 02                A5D9 BHI loc_A5E7
        bcs  loc_5E60                        ; 5E4F B0 0F
loc_5E51:
        cla                                  ; 5E51 62                   A5DB CLRA
        ldy  #64                             ; 5E52 A0 40                A5DC STA <<-$10,X
        sta  (rRX),y                         ; 5E54 91 01
        ldy  #96                             ; 5E56 A0 60                A5DE STA <$10,X
        sta  (rRX),y                         ; 5E58 91 01
        sta  hurry_active                    ; 5E5A 8D 68 30             A5E1 STA hurry_active
        sta  time_warning_step               ; 5E5D 8D 69 30             A5E4 STA time_warning_step
loc_5E60:
        rts                                  ; 5E60 60                   A5E7 RTS

; ---- draw_enemies_left: one icon ($4F) per 3 enemies plus a tile for the remainder
draw_enemies_left:
        ldx  #<(vram_3E62-80)                ; 5E61 A2 12                A5E8 LDX #vram_3E62
        stx  rRX                             ; 5E63 86 01
        ldx  #>(vram_3E62-80)                ; 5E65 A2 3E
        stx  rRX+1                           ; 5E67 86 02
        jsr  enemies_left_div3               ; 5E69 20 B3 5E             A5EB BSR enemies_left_div3
        sta  tmp_50                          ; 5E6C 8D 50 2A             A5ED STA <tmp_50
        ldx  tmp_51                          ; 5E6F AE 51 2A             A5EF LDB <tmp_51
        stx  rB                              ; 5E72 86 00
        beq  loc_5E8E                        ; 5E74 F0 18                A5F1 BEQ loc_A5FD
        lda  #$4F                            ; 5E76 A9 4F                A5F3 LDA #$4F
loc_5E78:
        ldy  #80                             ; 5E78 A0 50                A5F5 STA ,X
        jsr  vputX                           ; 5E7A 20 F6 E4
        tax                                  ; 5E7D AA                   A5F7 LEAX <-$20,X
        sec                                  ; 5E7E 38
        lda  rRX                             ; 5E7F A5 01
        sbc  #32                             ; 5E81 E9 20
        sta  rRX                             ; 5E83 85 01
        bcs  loc_5E89                        ; 5E85 B0 02
        dec  rRX+1                           ; 5E87 C6 02
loc_5E89:
        txa                                  ; 5E89 8A
        dec  rB                              ; 5E8A C6 00                A5FA DECB
        bne  loc_5E78                        ; 5E8C D0 EA                A5FB BNE loc_A5F5
loc_5E8E:
        ldx  #<(enemy_count_tile_tbl-80)     ; 5E8E A2 55                A5FD LDU #enemy_count_tile_tbl
        stx  rRU                             ; 5E90 86 05
        ldx  #>(enemy_count_tile_tbl-80)     ; 5E92 A2 D9
        stx  rRU+1                           ; 5E94 86 06
        lda  tmp_50                          ; 5E96 AD 50 2A             A600 LDA <tmp_50
        tax                                  ; 5E99 AA                   A602 LDA A,U
        clc                                  ; 5E9A 18
        adc  #80                             ; 5E9B 69 50
        tay                                  ; 5E9D A8
        txa                                  ; 5E9E 8A
        lda  (rRU),y                         ; 5E9F B1 05
        ldy  #80                             ; 5EA1 A0 50                A604 STA ,X
        jsr  vputX                           ; 5EA3 20 F6 E4
        lda  #$10                            ; 5EA6 A9 10                A606 LDA #$10
        ldy  #48                             ; 5EA8 A0 30                A608 STA <-$20,X
        jsr  vputX                           ; 5EAA 20 F6 E4
        ldy  #16                             ; 5EAD A0 10                A60B STA <-$40,X
        jsr  vputX                           ; 5EAF 20 F6 E4
loc_5EB2:
        rts                                  ; 5EB2 60                   A60E RTS
enemies_left_div3:
        stz  tmp_51                          ; 5EB3 9C 51 2A             A60F CLR <tmp_51
        lda  enemies_left                    ; 5EB6 AD 87 2A             A611 LDA <enemies_left
loc_5EB9:
        ora  #0                              ; 5EB9 09 00                A613 TSTA
        beq  loc_5EB2                        ; 5EBB F0 F5                A614 BEQ loc_A60E
        cmp  #$03                            ; 5EBD C9 03                A616 CMPA #$03
        bcc  loc_5EB2                        ; 5EBF 90 F1                A618 BCS loc_A60E
        inc  tmp_51                          ; 5EC1 EE 51 2A             A61A INC <tmp_51
        sec                                  ; 5EC4 38                   A61C SUBA #$03
        sbc  #$03                            ; 5EC5 E9 03
        bra  loc_5EB9                        ; 5EC7 80 F0                A61E BRA loc_A613
