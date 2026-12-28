; doors_hud - banks 1-5 at $4000-$DFFF, starts at $5940
        .segment "GAME"

; ---- update_spawning: start a door if enemies are queued, then run both doors
update_spawning:
        jsr  schedule_door                   ; 5940 20 46 59             A3F7 BSR schedule_door
        jmp  update_doors                    ; 5943 4C 2A 5A             A3F9 JMP update_doors

; ---- schedule_door: prefer the door farther from the player; consume one spawn_pending
schedule_door:
        lda  spawn_pending                   ; 5946 AD 66 30             A3FC LDA spawn_pending
        bne  loc_594E                        ; 5949 D0 03                A3FF BEQ loc_A443
        jmp  loc_5A29                        ; 594B 4C 29 5A
loc_594E:
        ldx  #<(door1-80)                    ; 594E A2 0B                A401 LDU #door1
        stx  rRU                             ; 5950 86 05
        ldx  #>(door1-80)                    ; 5952 A2 30
        stx  rRU+1                           ; 5954 86 06
        cla                                  ; 5956 62                   A404 CLRA
        ldx  pl_x                            ; 5957 AE 04 31             A405 LDB pl_x
        stx  rB                              ; 595A 86 00
        tax                                  ; 595C AA                   A408 ADDD <camera_x   ; player's world x
        clc                                  ; 595D 18
        lda  rB                              ; 595E A5 00
        adc  camera_x+1                      ; 5960 6D D1 2A
        sta  rB                              ; 5963 85 00
        txa                                  ; 5965 8A
        adc  camera_x                        ; 5966 6D D0 2A
        tax                                  ; 5969 AA                   A40A SUBD #$0010
        sec                                  ; 596A 38
        lda  rB                              ; 596B A5 00
        sbc  #<($0010)                       ; 596D E9 10
        sta  rB                              ; 596F 85 00
        txa                                  ; 5971 8A
        sbc  #>($0010)                       ; 5972 E9 00
        sta  tmp_52                          ; 5974 8D 52 2A             A40D STD <tmp_52
        ldx  rB                              ; 5977 A6 00
        stx  tmp_52+1                        ; 5979 8E 53 2A
        ldy  #75                             ; 597C A0 4B                A40F SUBD <<-6,U
        tax                                  ; 597E AA
        sec                                  ; 597F 38
        lda  rB                              ; 5980 A5 00
        sbc  (rRU),y                         ; 5982 F1 05
        sta  rB                              ; 5984 85 00
        txa                                  ; 5986 8A
        dey                                  ; 5987 88
        sbc  (rRU),y                         ; 5988 F1 05
        bcs  loc_59A1                        ; 598A B0 15                A411 BCC loc_A418
        eor  #$FF                            ; 598C 49 FF                A413 COMA
        tax                                  ; 598E AA                   A414 COMB
        lda  rB                              ; 598F A5 00
        eor  #$FF                            ; 5991 49 FF
        sta  rB                              ; 5993 85 00
        sax                                  ; 5995 22
        tax                                  ; 5996 AA                   A415 ADDD #$0001
        clc                                  ; 5997 18
        lda  rB                              ; 5998 A5 00
        adc  #<($0001)                       ; 599A 69 01
        sta  rB                              ; 599C 85 00
        txa                                  ; 599E 8A
        adc  #>($0001)                       ; 599F 69 00
loc_59A1:
        sta  tmp_54                          ; 59A1 8D 54 2A             A418 STD <tmp_54
        ldx  rB                              ; 59A4 A6 00
        stx  tmp_54+1                        ; 59A6 8E 55 2A
        ldx  tmp_52+1                        ; 59A9 AE 53 2A             A41A LDD <tmp_52
        stx  rB                              ; 59AC 86 00
        lda  tmp_52                          ; 59AE AD 52 2A
        ldy  #86                             ; 59B1 A0 56                A41C SUBD <<5,U
        tax                                  ; 59B3 AA
        sec                                  ; 59B4 38
        lda  rB                              ; 59B5 A5 00
        sbc  (rRU),y                         ; 59B7 F1 05
        sta  rB                              ; 59B9 85 00
        txa                                  ; 59BB 8A
        dey                                  ; 59BC 88
        sbc  (rRU),y                         ; 59BD F1 05
        bcs  loc_59D6                        ; 59BF B0 15                A41E BCC loc_A425
        eor  #$FF                            ; 59C1 49 FF                A420 COMA
        tax                                  ; 59C3 AA                   A421 COMB
        lda  rB                              ; 59C4 A5 00
        eor  #$FF                            ; 59C6 49 FF
        sta  rB                              ; 59C8 85 00
        sax                                  ; 59CA 22
        tax                                  ; 59CB AA                   A422 ADDD #$0001
        clc                                  ; 59CC 18
        lda  rB                              ; 59CD A5 00
        adc  #<($0001)                       ; 59CF 69 01
        sta  rB                              ; 59D1 85 00
        txa                                  ; 59D3 8A
        adc  #>($0001)                       ; 59D4 69 00
loc_59D6:
        cmp  tmp_54                          ; 59D6 CD 54 2A             A425 CMPD <tmp_54
        bne  loc_59E0                        ; 59D9 D0 05
        ldx  rB                              ; 59DB A6 00
        cpx  tmp_54+1                        ; 59DD EC 55 2A
loc_59E0:
        bcc  loc_59F9                        ; 59E0 90 17                A428 BLS loc_A432
        beq  loc_59F9                        ; 59E2 F0 15
        ldy  #80                             ; 59E4 A0 50                A42A LDA ,U
        lda  (rRU),y                         ; 59E6 B1 05
        beq  open_door                       ; 59E8 F0 35                A42C BEQ open_door
        tax                                  ; 59EA AA                   A42E LEAU <<-$0B,U
        sec                                  ; 59EB 38
        lda  rRU                             ; 59EC A5 05
        sbc  #11                             ; 59EE E9 0B
        sta  rRU                             ; 59F0 85 05
        bcs  loc_59F6                        ; 59F2 B0 02
        dec  rRU+1                           ; 59F4 C6 06
loc_59F6:
        txa                                  ; 59F6 8A
        bra  loc_5A19                        ; 59F7 80 20                A430 BRA loc_A43A
loc_59F9:
        tax                                  ; 59F9 AA                   A432 LEAU <<-$0B,U
        sec                                  ; 59FA 38
        lda  rRU                             ; 59FB A5 05
        sbc  #11                             ; 59FD E9 0B
        sta  rRU                             ; 59FF 85 05
        bcs  loc_5A05                        ; 5A01 B0 02
        dec  rRU+1                           ; 5A03 C6 06
loc_5A05:
        txa                                  ; 5A05 8A
        ldy  #80                             ; 5A06 A0 50                A434 LDA ,U
        lda  (rRU),y                         ; 5A08 B1 05
        beq  open_door                       ; 5A0A F0 13                A436 BEQ open_door
        tax                                  ; 5A0C AA                   A438 LEAU <<$0B,U
        clc                                  ; 5A0D 18
        lda  rRU                             ; 5A0E A5 05
        adc  #11                             ; 5A10 69 0B
        sta  rRU                             ; 5A12 85 05
        bcc  loc_5A18                        ; 5A14 90 02
        inc  rRU+1                           ; 5A16 E6 06
loc_5A18:
        txa                                  ; 5A18 8A
loc_5A19:
        ldy  #80                             ; 5A19 A0 50                A43A LDA ,U
        lda  (rRU),y                         ; 5A1B B1 05
        bne  loc_5A29                        ; 5A1D D0 0A                A43C BNE loc_A443
open_door:
        ldy  #80                             ; 5A1F A0 50                A43E INC ,U
        lda  (rRU),y                         ; 5A21 B1 05
        inc  a                               ; 5A23 1A
        sta  (rRU),y                         ; 5A24 91 05
        dec  spawn_pending                   ; 5A26 CE 66 30             A440 DEC spawn_pending
loc_5A29:
        rts                                  ; 5A29 60                   A443 RTS

; ---- update_doors: state machine per door record (byte 0)
update_doors:
        ldx  #<(spawner_records-80)          ; 5A2A A2 00                A444 LDU #spawner_records
        stx  rRU                             ; 5A2C 86 05
        ldx  #>(spawner_records-80)          ; 5A2E A2 30
        stx  rRU+1                           ; 5A30 86 06
        lda  #$02                            ; 5A32 A9 02                A447 LDA #$02
        sta  tmp_53                          ; 5A34 8D 53 2A             A449 STA <tmp_53
loc_5A37:
        ldx  #<(door_state_tbl-80)           ; 5A37 A2 A8                A44B LDY #door_state_tbl
        stx  rRY                             ; 5A39 86 03
        ldx  #>(door_state_tbl-80)           ; 5A3B A2 D8
        stx  rRY+1                           ; 5A3D 86 04
        ldy  #80                             ; 5A3F A0 50                A44F LDA ,U
        lda  (rRU),y                         ; 5A41 B1 05
        asl  a                               ; 5A43 0A                   A451 LSLA
        clc                                  ; 5A44 18                   A452 JSR [A,Y]
        adc  #80                             ; 5A45 69 50
        tay                                  ; 5A47 A8
        lda  (rRY),y                         ; 5A48 B1 03
        sta  rJ+1                            ; 5A4A 85 0C
        iny                                  ; 5A4C C8
        lda  (rRY),y                         ; 5A4D B1 03
        sta  rJ                              ; 5A4F 85 0B
        jsr  rcall_J                         ; 5A51 20 98 E2
        tax                                  ; 5A54 AA                   A454 LEAU <<$0B,U
        clc                                  ; 5A55 18
        lda  rRU                             ; 5A56 A5 05
        adc  #11                             ; 5A58 69 0B
        sta  rRU                             ; 5A5A 85 05
        bcc  loc_5A60                        ; 5A5C 90 02
        inc  rRU+1                           ; 5A5E E6 06
loc_5A60:
        txa                                  ; 5A60 8A
        dec  tmp_53                          ; 5A61 CE 53 2A             A456 DEC <tmp_53
        bne  loc_5A37                        ; 5A64 D0 D1                A458 BNE loc_A44B
        rts                                  ; 5A66 60                   A45A RTS
door_open:
        ldx  #<(door_gfx_a_ptr_tbl-80)       ; 5A67 A2 FF                A45B LDY #door_gfx_a_ptr_tbl
        stx  rRY                             ; 5A69 86 03
        ldx  #>(door_gfx_a_ptr_tbl-80)       ; 5A6B A2 D8
        stx  rRY+1                           ; 5A6D 86 04
        lda  stage_x2                        ; 5A6F AD B9 2A             A45F LDA <stage_x2
        tax                                  ; 5A72 AA                   A461 LDY A,Y
        clc                                  ; 5A73 18
        adc  #81                             ; 5A74 69 51
        tay                                  ; 5A76 A8
        txa                                  ; 5A77 8A
        lda  (rRY),y                         ; 5A78 B1 03
        sec                                  ; 5A7A 38
        sbc  #80                             ; 5A7B E9 50
        sta  rT                              ; 5A7D 85 09
        dey                                  ; 5A7F 88
        lda  (rRY),y                         ; 5A80 B1 03
        sbc  #0                              ; 5A82 E9 00
        sta  rRY+1                           ; 5A84 85 04
        lda  rT                              ; 5A86 A5 09
        sta  rRY                             ; 5A88 85 03
        jsr  draw_tile_rect                  ; 5A8A 20 10 5D             A464 JSR draw_tile_rect   ; draw the open-door tiles for this stage
        lda  #$20                            ; 5A8D A9 20                A467 LDA #$20
        ldy  #82                             ; 5A8F A0 52                A469 STA <<2,U
        sta  (rRU),y                         ; 5A91 91 05
        ldy  #80                             ; 5A93 A0 50                A46B INC ,U
        lda  (rRU),y                         ; 5A95 B1 05
        inc  a                               ; 5A97 1A
        sta  (rRU),y                         ; 5A98 91 05
door_idle:
        rts                                  ; 5A9A 60                   A46D RTS
door_wait_slot:
        ldy  #82                             ; 5A9B A0 52                A46E DEC <<2,U
        lda  (rRU),y                         ; 5A9D B1 05
        dec  a                               ; 5A9F 3A
        sta  (rRU),y                         ; 5AA0 91 05
        bne  loc_5AEF                        ; 5AA2 D0 4B                A470 BNE loc_A48E
        jsr  find_free_enemy_slot            ; 5AA4 20 DB 5C             A472 JSR find_free_enemy_slot   ; no free enemy slot: retry next frame
        bcc  loc_5AB1                        ; 5AA7 90 08                A475 BCC loc_A47A
        ldy  #82                             ; 5AA9 A0 52                A477 INC <<2,U
        lda  (rRU),y                         ; 5AAB B1 05
        inc  a                               ; 5AAD 1A
        sta  (rRU),y                         ; 5AAE 91 05
        rts                                  ; 5AB0 60                   A479 RTS
loc_5AB1:
        ldy  #90                             ; 5AB1 A0 5A                A47A STX <<9,U
        clc                                  ; 5AB3 18
        lda  rRX                             ; 5AB4 A5 01
        adc  #80                             ; 5AB6 69 50
        sta  (rRU),y                         ; 5AB8 91 05
        dey                                  ; 5ABA 88
        lda  rRX+1                           ; 5ABB A5 02
        adc  #0                              ; 5ABD 69 00
        sta  (rRU),y                         ; 5ABF 91 05
        ldx  #<($2080)                       ; 5AC1 A2 80                A47C LDD #$2080
        stx  rB                              ; 5AC3 86 00
        lda  #>($2080)                       ; 5AC5 A9 20
        ldy  #72                             ; 5AC7 A0 48                A47F STD <<-8,X
        sta  (rRX),y                         ; 5AC9 91 01
        iny                                  ; 5ACB C8
        lda  rB                              ; 5ACC A5 00
        sta  (rRX),y                         ; 5ACE 91 01
        ldx  #<($0107)                       ; 5AD0 A2 07                A481 LDD #$0107
        stx  rB                              ; 5AD2 86 00
        lda  #>($0107)                       ; 5AD4 A9 01
        ldy  #64                             ; 5AD6 A0 40                A484 STD <<-$10,X
        sta  (rRX),y                         ; 5AD8 91 01
        iny                                  ; 5ADA C8
        lda  rB                              ; 5ADB A5 00
        sta  (rRX),y                         ; 5ADD 91 01
        jsr  place_at_door                   ; 5ADF 20 FD 5B             A486 BSR place_at_door
        lda  #$40                            ; 5AE2 A9 40                A488 LDA #$40
        ldy  #82                             ; 5AE4 A0 52                A48A STA <<2,U
        sta  (rRU),y                         ; 5AE6 91 05
        ldy  #80                             ; 5AE8 A0 50                A48C INC ,U
        lda  (rRU),y                         ; 5AEA B1 05
        inc  a                               ; 5AEC 1A
        sta  (rRU),y                         ; 5AED 91 05
loc_5AEF:
        rts                                  ; 5AEF 60                   A48E RTS
door_blink:
        ldy  #90                             ; 5AF0 A0 5A                A48F LDX <<9,U
        lda  (rRU),y                         ; 5AF2 B1 05
        sec                                  ; 5AF4 38
        sbc  #80                             ; 5AF5 E9 50
        sta  rRX                             ; 5AF7 85 01
        dey                                  ; 5AF9 88
        lda  (rRU),y                         ; 5AFA B1 05
        sbc  #0                              ; 5AFC E9 00
        sta  rRX+1                           ; 5AFE 85 02
        ldy  #82                             ; 5B00 A0 52                A491 DEC <<2,U
        lda  (rRU),y                         ; 5B02 B1 05
        dec  a                               ; 5B04 3A
        sta  (rRU),y                         ; 5B05 91 05
        beq  door_release                    ; 5B07 F0 18                A493 BEQ door_release
        lda  #$05                            ; 5B09 A9 05                A495 LDA #$05
        ldx  frame_count_lo                  ; 5B0B AE 20 2A             A497 LDB <frame_count_lo
        stx  rB                              ; 5B0E 86 00
        tax                                  ; 5B10 AA                   A499 ANDB #$08
        lda  rB                              ; 5B11 A5 00
        and  #$08                            ; 5B13 29 08
        sta  rB                              ; 5B15 85 00
        sax                                  ; 5B17 22
        beq  loc_5B1C                        ; 5B18 F0 02                A49B BEQ loc_A49F
        lda  #$20                            ; 5B1A A9 20                A49D LDA #$20
loc_5B1C:
        ldy  #72                             ; 5B1C A0 48                A49F STA <<-8,X
        sta  (rRX),y                         ; 5B1E 91 01
        rts                                  ; 5B20 60                   A4A1 RTS
door_release:
        ldx  rRU                             ; 5B21 A6 05                A4A2 PSHS U,X
        phx                                  ; 5B23 DA
        ldx  rRU+1                           ; 5B24 A6 06
        phx                                  ; 5B26 DA
        ldx  rRX                             ; 5B27 A6 01
        phx                                  ; 5B29 DA
        ldx  rRX+1                           ; 5B2A A6 02
        phx                                  ; 5B2C DA
        jsr  enemy_slot_reset                ; 5B2D 20 5D 84             A4A4 JSR enemy_slot_reset
        plx                                  ; 5B30 FA                   A4A7 PULS X,U
        stx  rRX+1                           ; 5B31 86 02
        plx                                  ; 5B33 FA
        stx  rRX                             ; 5B34 86 01
        plx                                  ; 5B36 FA
        stx  rRU+1                           ; 5B37 86 06
        plx                                  ; 5B39 FA
        stx  rRU                             ; 5B3A 86 05
        lda  #$07                            ; 5B3C A9 07                A4A9 LDA #$07
        ldy  #65                             ; 5B3E A0 41                A4AB STA <<-$0F,X   ; state 7: emerging
        sta  (rRX),y                         ; 5B40 91 01
        jsr  place_at_door                   ; 5B42 20 FD 5B             A4AD BSR place_at_door
        lda  difficulty                      ; 5B45 AD 7C 2A             A4AF LDA <difficulty   ; delay threshold shrinks with difficulty
        eor  #$FF                            ; 5B48 49 FF                A4B1 COMA
        and  #$1F                            ; 5B4A 29 1F                A4B2 ANDA #$1F
        lsr  a                               ; 5B4C 4A                   A4B4 LSRA
        lsr  a                               ; 5B4D 4A                   A4B5 LSRA
        ldx  #$FF                            ; 5B4E A2 FF                A4B6 LDB #$FF
        stx  rB                              ; 5B50 86 00
        jsr  mul8                            ; 5B52 20 D4 E5             A4B8 MUL
        tax                                  ; 5B55 AA                   A4B9 ADDD #$000A
        clc                                  ; 5B56 18
        lda  rB                              ; 5B57 A5 00
        adc  #<($000A)                       ; 5B59 69 0A
        sta  rB                              ; 5B5B 85 00
        txa                                  ; 5B5D 8A
        adc  #>($000A)                       ; 5B5E 69 00
        sta  door_open_delay                 ; 5B60 8D 58 2A             A4BC STD <door_open_delay
        ldx  rB                              ; 5B63 A6 00
        stx  door_open_delay+1               ; 5B65 8E 59 2A
        ldx  stage_time_initial+1            ; 5B68 AE C7 2A             A4BE LDD <stage_time_initial   ; time elapsed in the round
        stx  rB                              ; 5B6B 86 00
        lda  stage_time_initial              ; 5B6D AD C6 2A
        tax                                  ; 5B70 AA                   A4C0 SUBD <stage_timer
        sec                                  ; 5B71 38
        lda  rB                              ; 5B72 A5 00
        sbc  stage_timer+1                   ; 5B74 ED 86 2A
        sta  rB                              ; 5B77 85 00
        txa                                  ; 5B79 8A
        sbc  stage_timer                     ; 5B7A ED 85 2A
        cmp  door_open_delay                 ; 5B7D CD 58 2A             A4C2 CMPD <door_open_delay
        bne  loc_5B87                        ; 5B80 D0 05
        ldx  rB                              ; 5B82 A6 00
        cpx  door_open_delay+1               ; 5B84 EC 59 2A
loc_5B87:
        bcc  door_emerge                     ; 5B87 90 4C                A4C5 BCS door_emerge
        cla                                  ; 5B89 62                   A4C7 CLRA
        ldx  pl_x                            ; 5B8A AE 04 31             A4C8 LDB pl_x
        stx  rB                              ; 5B8D 86 00
        tax                                  ; 5B8F AA                   A4CB ADDD <camera_x
        clc                                  ; 5B90 18
        lda  rB                              ; 5B91 A5 00
        adc  camera_x+1                      ; 5B93 6D D1 2A
        sta  rB                              ; 5B96 85 00
        txa                                  ; 5B98 8A
        adc  camera_x                        ; 5B99 6D D0 2A
        tax                                  ; 5B9C AA                   A4CD SUBD #$0010
        sec                                  ; 5B9D 38
        lda  rB                              ; 5B9E A5 00
        sbc  #<($0010)                       ; 5BA0 E9 10
        sta  rB                              ; 5BA2 85 00
        txa                                  ; 5BA4 8A
        sbc  #>($0010)                       ; 5BA5 E9 00
        ldy  #86                             ; 5BA7 A0 56                A4D0 CMPD <<5,U
        dey                                  ; 5BA9 88
        cmp  (rRU),y                         ; 5BAA D1 05
        bne  loc_5BB5                        ; 5BAC D0 07
        iny                                  ; 5BAE C8
        tax                                  ; 5BAF AA
        lda  rB                              ; 5BB0 A5 00
        cmp  (rRU),y                         ; 5BB2 D1 05
        sax                                  ; 5BB4 22
loc_5BB5:
        beq  loc_5BB9                        ; 5BB5 F0 02                A4D3 BHI loc_A4D9
        bcs  loc_5BBD                        ; 5BB7 B0 04
loc_5BB9:
        lda  #$02                            ; 5BB9 A9 02                A4D5 LDA #$02
        bra  loc_5BBE                        ; 5BBB 80 01                A4D7 BRA loc_A4DA
loc_5BBD:
        cla                                  ; 5BBD 62                   A4D9 CLRA
loc_5BBE:
        ldy  #77                             ; 5BBE A0 4D                A4DA STA <<-3,X   ; late in the round: jump out (direction 1 or 3) according to the player's side
        sta  (rRX),y                         ; 5BC0 91 01
        ldx  rRU                             ; 5BC2 A6 05                A4DC PSHS U
        phx                                  ; 5BC4 DA
        ldx  rRU+1                           ; 5BC5 A6 06
        phx                                  ; 5BC7 DA
        ldy  #77                             ; 5BC8 A0 4D                A4DE INC <<-3,X
        lda  (rRX),y                         ; 5BCA B1 01
        inc  a                               ; 5BCC 1A
        sta  (rRX),y                         ; 5BCD 91 01
        plx                                  ; 5BCF FA                   A4E0 PULS U
        stx  rRU+1                           ; 5BD0 86 06
        plx                                  ; 5BD2 FA
        stx  rRU                             ; 5BD3 86 05
door_emerge:
        ldy  #70                             ; 5BD5 A0 46                A4E2 LDA <<-$0A,X
        lda  (rRX),y                         ; 5BD7 B1 01
        clc                                  ; 5BD9 18                   A4E4 ADDA #$0C
        adc  #$0C                            ; 5BDA 69 0C
        ldy  #70                             ; 5BDC A0 46                A4E6 STA <<-$0A,X
        sta  (rRX),y                         ; 5BDE 91 01
        clc                                  ; 5BE0 18                   A4E8 ADDA #$10
        adc  #$10                            ; 5BE1 69 10
        ldy  #102                            ; 5BE3 A0 66                A4EA STA <$16,X
        sta  (rRX),y                         ; 5BE5 91 01
        ldy  #68                             ; 5BE7 A0 44                A4ED LDA <<-$0C,X
        lda  (rRX),y                         ; 5BE9 B1 01
        ldy  #100                            ; 5BEB A0 64                A4EF STA <$14,X
        sta  (rRX),y                         ; 5BED 91 01
        lda  #$0A                            ; 5BEF A9 0A                A4F2 LDA #$0A
        ldy  #82                             ; 5BF1 A0 52                A4F4 STA <<2,U
        sta  (rRU),y                         ; 5BF3 91 05
        ldy  #80                             ; 5BF5 A0 50                A4F6 INC ,U
        lda  (rRU),y                         ; 5BF7 B1 05
        inc  a                               ; 5BF9 1A
        sta  (rRU),y                         ; 5BFA 91 05
        rts                                  ; 5BFC 60                   A4F8 RTS

; ---- place_at_door: actor position from the door record
place_at_door:
        ldy  #86                             ; 5BFD A0 56                A4F9 LDD <<5,U
        lda  (rRU),y                         ; 5BFF B1 05
        sta  rB                              ; 5C01 85 00
        dey                                  ; 5C03 88
        lda  (rRU),y                         ; 5C04 B1 05
        tax                                  ; 5C06 AA                   A4FB SUBD <camera_x
        sec                                  ; 5C07 38
        lda  rB                              ; 5C08 A5 00
        sbc  camera_x+1                      ; 5C0A ED D1 2A
        sta  rB                              ; 5C0D 85 00
        txa                                  ; 5C0F 8A
        sbc  camera_x                        ; 5C10 ED D0 2A
        tax                                  ; 5C13 AA                   A4FD ADDD #$0010
        clc                                  ; 5C14 18
        lda  rB                              ; 5C15 A5 00
        adc  #<($0010)                       ; 5C17 69 10
        sta  rB                              ; 5C19 85 00
        txa                                  ; 5C1B 8A
        adc  #>($0010)                       ; 5C1C 69 00
        ldy  #68                             ; 5C1E A0 44                A500 STB <<-$0C,X
        lda  rB                              ; 5C20 A5 00
        sta  (rRX),y                         ; 5C22 91 01
        ldy  #87                             ; 5C24 A0 57                A502 LDA <<7,U
        lda  (rRU),y                         ; 5C26 B1 05
        ldy  #70                             ; 5C28 A0 46                A504 STA <<-$0A,X
        sta  (rRX),y                         ; 5C2A 91 01
        rts                                  ; 5C2C 60                   A506 RTS

; ---- unreferenced copy of the facing code above; dead code
unused_face_player:
        cla                                  ; 5C2D 62                   A507 CLRA
        ldx  pl_x                            ; 5C2E AE 04 31             A508 LDB pl_x
        stx  rB                              ; 5C31 86 00
        tax                                  ; 5C33 AA                   A50B ADDD <camera_x
        clc                                  ; 5C34 18
        lda  rB                              ; 5C35 A5 00
        adc  camera_x+1                      ; 5C37 6D D1 2A
        sta  rB                              ; 5C3A 85 00
        txa                                  ; 5C3C 8A
        adc  camera_x                        ; 5C3D 6D D0 2A
        tax                                  ; 5C40 AA                   A50D SUBD #$0010
        sec                                  ; 5C41 38
        lda  rB                              ; 5C42 A5 00
        sbc  #<($0010)                       ; 5C44 E9 10
        sta  rB                              ; 5C46 85 00
        txa                                  ; 5C48 8A
        sbc  #>($0010)                       ; 5C49 E9 00
        ldy  #86                             ; 5C4B A0 56                A510 CMPD <<5,U
        dey                                  ; 5C4D 88
        cmp  (rRU),y                         ; 5C4E D1 05
        bne  loc_5C59                        ; 5C50 D0 07
        iny                                  ; 5C52 C8
        tax                                  ; 5C53 AA
        lda  rB                              ; 5C54 A5 00
        cmp  (rRU),y                         ; 5C56 D1 05
        sax                                  ; 5C58 22
loc_5C59:
        beq  loc_5C5D                        ; 5C59 F0 02                A513 BHI loc_A519
        bcs  loc_5C61                        ; 5C5B B0 04
loc_5C5D:
        lda  #$02                            ; 5C5D A9 02                A515 LDA #$02
        bra  loc_5C62                        ; 5C5F 80 01                A517 BRA loc_A51A
loc_5C61:
        cla                                  ; 5C61 62                   A519 CLRA
loc_5C62:
        ldy  #77                             ; 5C62 A0 4D                A51A STA <<-3,X
        sta  (rRX),y                         ; 5C64 91 01
        ldx  rRU                             ; 5C66 A6 05                A51C PSHS U
        phx                                  ; 5C68 DA
        ldx  rRU+1                           ; 5C69 A6 06
        phx                                  ; 5C6B DA
        ldy  #77                             ; 5C6C A0 4D                A51E INC <<-3,X
        lda  (rRX),y                         ; 5C6E B1 01
        inc  a                               ; 5C70 1A
        sta  (rRX),y                         ; 5C71 91 01
        plx                                  ; 5C73 FA                   A520 PULS U
        stx  rRU+1                           ; 5C74 86 06
        plx                                  ; 5C76 FA
        stx  rRU                             ; 5C77 86 05
        rts                                  ; 5C79 60                   A522 RTS
door_close:
        ldy  #82                             ; 5C7A A0 52                A523 DEC <<2,U
        lda  (rRU),y                         ; 5C7C B1 05
        dec  a                               ; 5C7E 3A
        sta  (rRU),y                         ; 5C7F 91 05
        bne  loc_5CCB                        ; 5C81 D0 48                A525 BNE loc_A53D
        ldy  #90                             ; 5C83 A0 5A                A527 LDX <<9,U
        lda  (rRU),y                         ; 5C85 B1 05
        sec                                  ; 5C87 38
        sbc  #80                             ; 5C88 E9 50
        sta  rRX                             ; 5C8A 85 01
        dey                                  ; 5C8C 88
        lda  (rRU),y                         ; 5C8D B1 05
        sbc  #0                              ; 5C8F E9 00
        sta  rRX+1                           ; 5C91 85 02
        ldy  #65                             ; 5C93 A0 41                A529 CLR <<-$0F,X   ; the enemy becomes active
        cla                                  ; 5C95 62
        sta  (rRX),y                         ; 5C96 91 01
        ldx  #<(door_gfx_b_ptr_tbl-80)       ; 5C98 A2 B4                A52B LDY #door_gfx_b_ptr_tbl
        stx  rRY                             ; 5C9A 86 03
        ldx  #>(door_gfx_b_ptr_tbl-80)       ; 5C9C A2 D8
        stx  rRY+1                           ; 5C9E 86 04
        lda  stage_x2                        ; 5CA0 AD B9 2A             A52F LDA <stage_x2
        tax                                  ; 5CA3 AA                   A531 LDY A,Y
        clc                                  ; 5CA4 18
        adc  #81                             ; 5CA5 69 51
        tay                                  ; 5CA7 A8
        txa                                  ; 5CA8 8A
        lda  (rRY),y                         ; 5CA9 B1 03
        sec                                  ; 5CAB 38
        sbc  #80                             ; 5CAC E9 50
        sta  rT                              ; 5CAE 85 09
        dey                                  ; 5CB0 88
        lda  (rRY),y                         ; 5CB1 B1 03
        sbc  #0                              ; 5CB3 E9 00
        sta  rRY+1                           ; 5CB5 85 04
        lda  rT                              ; 5CB7 A5 09
        sta  rRY                             ; 5CB9 85 03
        jsr  draw_tile_rect                  ; 5CBB 20 10 5D             A534 JSR draw_tile_rect   ; draw the closed-door tiles
        lda  #$18                            ; 5CBE A9 18                A537 LDA #$18
        ldy  #82                             ; 5CC0 A0 52                A539 STA <<2,U
        sta  (rRU),y                         ; 5CC2 91 05
        ldy  #80                             ; 5CC4 A0 50                A53B INC ,U
        lda  (rRU),y                         ; 5CC6 B1 05
        inc  a                               ; 5CC8 1A
        sta  (rRU),y                         ; 5CC9 91 05
loc_5CCB:
        rts                                  ; 5CCB 60                   A53D RTS
door_cooldown:
        ldy  #82                             ; 5CCC A0 52                A53E DEC <<2,U
        lda  (rRU),y                         ; 5CCE B1 05
        dec  a                               ; 5CD0 3A
        sta  (rRU),y                         ; 5CD1 91 05
        bne  loc_5CDA                        ; 5CD3 D0 05                A540 BNE loc_A544
        ldy  #80                             ; 5CD5 A0 50                A542 CLR ,U
        cla                                  ; 5CD7 62
        sta  (rRU),y                         ; 5CD8 91 05
loc_5CDA:
        rts                                  ; 5CDA 60                   A544 RTS

; ---- find_free_enemy_slot: X = free slot, carry set if none
find_free_enemy_slot:
        ldx  #$03                            ; 5CDB A2 03                A545 LDB #$03
        stx  rB                              ; 5CDD 86 00
        lda  boss_round                      ; 5CDF AD 98 2A             A547 LDA <boss_round
        cmp  #$01                            ; 5CE2 C9 01                A549 CMPA #$01
        beq  loc_5CEA                        ; 5CE4 F0 04                A54B BEQ loc_A54F
        ldx  #$05                            ; 5CE6 A2 05                A54D LDB #$05
        stx  rB                              ; 5CE8 86 00
loc_5CEA:
        ldx  #<(enemy_ix-80)                 ; 5CEA A2 60                A54F LDX #enemy_ix
        stx  rRX                             ; 5CEC 86 01
        ldx  #>(enemy_ix-80)                 ; 5CEE A2 31
        stx  rRX+1                           ; 5CF0 86 02
loc_5CF2:
        ldy  #64                             ; 5CF2 A0 40                A552 LDA <<-$10,X
        lda  (rRX),y                         ; 5CF4 B1 01
        beq  loc_5D0D                        ; 5CF6 F0 15                A554 BEQ loc_A55E
        tax                                  ; 5CF8 AA                   A556 LEAX <$40,X
        clc                                  ; 5CF9 18
        lda  rRX                             ; 5CFA A5 01
        adc  #64                             ; 5CFC 69 40
        sta  rRX                             ; 5CFE 85 01
        bcc  loc_5D04                        ; 5D00 90 02
        inc  rRX+1                           ; 5D02 E6 02
loc_5D04:
        txa                                  ; 5D04 8A
        dec  rB                              ; 5D05 C6 00                A559 DECB
        bne  loc_5CF2                        ; 5D07 D0 E9                A55A BNE loc_A552
        eor  #$FF                            ; 5D09 49 FF                A55C COMA
        sec                                  ; 5D0B 38
        rts                                  ; 5D0C 60                   A55D RTS
loc_5D0D:
        cla                                  ; 5D0D 62                   A55E CLRA
        clc                                  ; 5D0E 18
        rts                                  ; 5D0F 60                   A55F RTS

; ---- draw_tile_rect: copy rows of width +8 from Y to the address at +3 (U), going up one
; row each time, until a 0 byte
draw_tile_rect:
        ldy  #84                             ; 5D10 A0 54                A560 LDX <<3,U
        lda  (rRU),y                         ; 5D12 B1 05
        sec                                  ; 5D14 38
        sbc  #80                             ; 5D15 E9 50
        sta  rRX                             ; 5D17 85 01
        dey                                  ; 5D19 88
        lda  (rRU),y                         ; 5D1A B1 05
        sbc  #0                              ; 5D1C E9 00
        sta  rRX+1                           ; 5D1E 85 02
loc_5D20:
        ldy  #88                             ; 5D20 A0 58                A562 LDA <<8,U
        lda  (rRU),y                         ; 5D22 B1 05
loc_5D24:
        ldy  #80                             ; 5D24 A0 50                A564 LDB ,Y+
        tax                                  ; 5D26 AA
        lda  (rRY),y                         ; 5D27 B1 03
        sta  rB                              ; 5D29 85 00
        sax                                  ; 5D2B 22
        inc  rRY                             ; 5D2C E6 03
        bne  loc_5D32                        ; 5D2E D0 02
        inc  rRY+1                           ; 5D30 E6 04
loc_5D32:
        ldy  #80                             ; 5D32 A0 50                A566 STB ,X+
        tax                                  ; 5D34 AA
        lda  rB                              ; 5D35 A5 00
        phx                                  ; 5D37 DA
        jsr  vputX                           ; 5D38 20 F6 E4
        plx                                  ; 5D3B FA
        sax                                  ; 5D3C 22
        inc  rRX                             ; 5D3D E6 01
        bne  loc_5D43                        ; 5D3F D0 02
        inc  rRX+1                           ; 5D41 E6 02
loc_5D43:
        dec  a                               ; 5D43 3A                   A568 DECA
        bne  loc_5D24                        ; 5D44 D0 DE                A569 BNE loc_A564
        ldy  #80                             ; 5D46 A0 50                A56B LDB ,Y
        lda  (rRY),y                         ; 5D48 B1 03
        sta  rB                              ; 5D4A 85 00
        beq  loc_5D6A                        ; 5D4C F0 1C                A56D BEQ loc_A578
        ldy  #88                             ; 5D4E A0 58                A56F LDA <<8,U
        lda  (rRU),y                         ; 5D50 B1 05
        clc                                  ; 5D52 18                   A571 ADDA #$20
        adc  #$20                            ; 5D53 69 20
        eor  #$FF                            ; 5D55 49 FF                A573 NEGA
        inc  a                               ; 5D57 1A
        clx                                  ; 5D58 82                   A574 LEAX A,X
        ora  #0                              ; 5D59 09 00
        bpl  loc_5D5E                        ; 5D5B 10 01
        dex                                  ; 5D5D CA
loc_5D5E:
        clc                                  ; 5D5E 18
        adc  rRX                             ; 5D5F 65 01
        sta  rRX                             ; 5D61 85 01
        txa                                  ; 5D63 8A
        adc  rRX+1                           ; 5D64 65 02
        sta  rRX+1                           ; 5D66 85 02
        bra  loc_5D20                        ; 5D68 80 B6                A576 BRA loc_A562
loc_5D6A:
        rts                                  ; 5D6A 60                   A578 RTS

; ---- update_time_warning: time warning banner of two sprites crossing the screen
update_time_warning:
        lda  hurry_active                    ; 5D6B AD 68 30             A579 LDA hurry_active
        bne  loc_5D73                        ; 5D6E D0 03                A57C BEQ loc_A5B7
        jmp  loc_5E11                        ; 5D70 4C 11 5E
loc_5D73:
        ldx  #<(spr33C0_ix-80)               ; 5D73 A2 80                A57E LDX #spr33C0_ix
        stx  rRX                             ; 5D75 86 01
        ldx  #>(spr33C0_ix-80)               ; 5D77 A2 33
        stx  rRX+1                           ; 5D79 86 02
        ldx  #<(time_warning_state_tbl-80)   ; 5D7B A2 4A                A581 LDU #time_warning_state_tbl
        stx  rRU                             ; 5D7D 86 05
        ldx  #>(time_warning_state_tbl-80)   ; 5D7F A2 D9
        stx  rRU+1                           ; 5D81 86 06
        lda  time_warning_step               ; 5D83 AD 69 30             A584 LDA time_warning_step
        asl  a                               ; 5D86 0A                   A587 LSLA
        clc                                  ; 5D87 18                   A588 JMP [A,U]
        adc  #80                             ; 5D88 69 50
        tay                                  ; 5D8A A8
        lda  (rRU),y                         ; 5D8B B1 05
        sta  rJ+1                            ; 5D8D 85 0C
        iny                                  ; 5D8F C8
        lda  (rRU),y                         ; 5D90 B1 05
        sta  rJ                              ; 5D92 85 0B
        jmp  (rJ+$2000)                      ; 5D94 6C 0B 20
warning_init:
        ldx  #<(time_warning_init_tbl-80)    ; 5D97 A2 50                A58A LDU #time_warning_init_tbl
        stx  rRU                             ; 5D99 86 05
        ldx  #>(time_warning_init_tbl-80)    ; 5D9B A2 D9
        stx  rRU+1                           ; 5D9D 86 06
        lda  #$02                            ; 5D9F A9 02                A58D LDA #$02
        sta  tmp_50                          ; 5DA1 8D 50 2A             A58F STA <tmp_50
loc_5DA4:
        ldy  #81                             ; 5DA4 A0 51                A591 LDD ,U++
        lda  (rRU),y                         ; 5DA6 B1 05
        sta  rB                              ; 5DA8 85 00
        dey                                  ; 5DAA 88
        lda  (rRU),y                         ; 5DAB B1 05
        tax                                  ; 5DAD AA
        clc                                  ; 5DAE 18
        lda  rRU                             ; 5DAF A5 05
        adc  #2                              ; 5DB1 69 02
        sta  rRU                             ; 5DB3 85 05
        bcc  loc_5DB9                        ; 5DB5 90 02
        inc  rRU+1                           ; 5DB7 E6 06
loc_5DB9:
        txa                                  ; 5DB9 8A
        ldy  #64                             ; 5DBA A0 40                A593 STA <<-$10,X
        sta  (rRX),y                         ; 5DBC 91 01
        ldy  #68                             ; 5DBE A0 44                A595 STA <<-$0C,X
        sta  (rRX),y                         ; 5DC0 91 01
        ldy  #84                             ; 5DC2 A0 54                A597 STA <<4,X
        sta  (rRX),y                         ; 5DC4 91 01
        ldy  #72                             ; 5DC6 A0 48                A599 STB <<-8,X
        lda  rB                              ; 5DC8 A5 00
        sta  (rRX),y                         ; 5DCA 91 01
        ldx  #<($9080)                       ; 5DCC A2 80                A59B LDD #$9080
        stx  rB                              ; 5DCE 86 00
        lda  #>($9080)                       ; 5DD0 A9 90
        ldy  #70                             ; 5DD2 A0 46                A59E STA <<-$0A,X
        sta  (rRX),y                         ; 5DD4 91 01
        ldy  #73                             ; 5DD6 A0 49                A5A0 STB <<-7,X
        lda  rB                              ; 5DD8 A5 00
        sta  (rRX),y                         ; 5DDA 91 01
        tax                                  ; 5DDC AA                   A5A2 LEAX <$20,X
        clc                                  ; 5DDD 18
        lda  rRX                             ; 5DDE A5 01
        adc  #32                             ; 5DE0 69 20
        sta  rRX                             ; 5DE2 85 01
        bcc  loc_5DE8                        ; 5DE4 90 02
        inc  rRX+1                           ; 5DE6 E6 02
loc_5DE8:
        txa                                  ; 5DE8 8A
        dec  tmp_50                          ; 5DE9 CE 50 2A             A5A5 DEC <tmp_50
        bne  loc_5DA4                        ; 5DEC D0 B6                A5A7 BNE loc_A591
        lda  game_active                     ; 5DEE AD 1E 2A             A5A9 LDA <game_active
        beq  loc_5E0E                        ; 5DF1 F0 1B                A5AB BEQ loc_A5B4
        ldx  #<(time_warning_tune_tbl-80)    ; 5DF3 A2 54                A5AD LDU #time_warning_tune_tbl
        stx  rRU                             ; 5DF5 86 05
        ldx  #>(time_warning_tune_tbl-80)    ; 5DF7 A2 D9
        stx  rRU+1                           ; 5DF9 86 06
        lda  stage_x2                        ; 5DFB AD B9 2A             A5B0 LDA <stage_x2
        clc                                  ; 5DFE 18                   A5B2 JSR [A,U]   ; stage-dependent sound
        adc  #80                             ; 5DFF 69 50
        tay                                  ; 5E01 A8
        lda  (rRU),y                         ; 5E02 B1 05
        sta  rJ+1                            ; 5E04 85 0C
        iny                                  ; 5E06 C8
        lda  (rRU),y                         ; 5E07 B1 05
        sta  rJ                              ; 5E09 85 0B
        jsr  rcall_J                         ; 5E0B 20 98 E2
loc_5E0E:
        inc  time_warning_step               ; 5E0E EE 69 30             A5B4 INC time_warning_step
loc_5E11:
        rts                                  ; 5E11 60                   A5B7 RTS
warning_enter:
        jsr  warning_scroll                  ; 5E12 20 25 5E             A5B8 BSR warning_scroll
        sec                                  ; 5E15 38                   A5BA SUBA #$A0   ; wait until it reaches the middle (x about $A0)
        sbc  #$A0                            ; 5E16 E9 A0
        clc                                  ; 5E18 18                   A5BC ADDA #$04
        adc  #$04                            ; 5E19 69 04
        cmp  #$08                            ; 5E1B C9 08                A5BE CMPA #$08
        beq  loc_5E21                        ; 5E1D F0 02                A5C0 BHI loc_A5C5
        bcs  loc_5E24                        ; 5E1F B0 03
loc_5E21:
        inc  time_warning_step               ; 5E21 EE 69 30             A5C2 INC time_warning_step
loc_5E24:
        rts                                  ; 5E24 60                   A5C5 RTS

; ---- warning_scroll: move the banner left by 1.5
warning_scroll:
        ldy  #85                             ; 5E25 A0 55                A5C6 LDD <<4,X
        lda  (rRX),y                         ; 5E27 B1 01
        sta  rB                              ; 5E29 85 00
        dey                                  ; 5E2B 88
        lda  (rRX),y                         ; 5E2C B1 01
        tax                                  ; 5E2E AA                   A5C8 SUBD #$0180
        sec                                  ; 5E2F 38
        lda  rB                              ; 5E30 A5 00
        sbc  #<($0180)                       ; 5E32 E9 80
        sta  rB                              ; 5E34 85 00
        txa                                  ; 5E36 8A
        sbc  #>($0180)                       ; 5E37 E9 01
        ldy  #84                             ; 5E39 A0 54                A5CB STD <<4,X
        sta  (rRX),y                         ; 5E3B 91 01
        iny                                  ; 5E3D C8
        tax                                  ; 5E3E AA
        lda  rB                              ; 5E3F A5 00
        sta  (rRX),y                         ; 5E41 91 01
        sax                                  ; 5E43 22
        ldy  #68                             ; 5E44 A0 44                A5CD STA <<-$0C,X
        sta  (rRX),y                         ; 5E46 91 01
        clc                                  ; 5E48 18                   A5CF ADDA #$10
        adc  #$10                            ; 5E49 69 10
        ldy  #100                            ; 5E4B A0 64                A5D1 STA <$14,X
        sta  (rRX),y                         ; 5E4D 91 01
        rts                                  ; 5E4F 60                   A5D4 RTS
warning_leave:
        jsr  warning_scroll                  ; 5E50 20 25 5E             A5D5 BSR warning_scroll
        cmp  #$08                            ; 5E53 C9 08                A5D7 CMPA #$08
        beq  loc_5E59                        ; 5E55 F0 02                A5D9 BHI loc_A5E7
        bcs  loc_5E68                        ; 5E57 B0 0F
loc_5E59:
        cla                                  ; 5E59 62                   A5DB CLRA
        ldy  #64                             ; 5E5A A0 40                A5DC STA <<-$10,X
        sta  (rRX),y                         ; 5E5C 91 01
        ldy  #96                             ; 5E5E A0 60                A5DE STA <$10,X
        sta  (rRX),y                         ; 5E60 91 01
        sta  hurry_active                    ; 5E62 8D 68 30             A5E1 STA hurry_active
        sta  time_warning_step               ; 5E65 8D 69 30             A5E4 STA time_warning_step
loc_5E68:
        rts                                  ; 5E68 60                   A5E7 RTS

; ---- draw_enemies_left: one icon ($4F) per 3 enemies plus a tile for the remainder
draw_enemies_left:
        ldx  #<(vram_3E62-80)                ; 5E69 A2 12                A5E8 LDX #vram_3E62
        stx  rRX                             ; 5E6B 86 01
        ldx  #>(vram_3E62-80)                ; 5E6D A2 3E
        stx  rRX+1                           ; 5E6F 86 02
        jsr  enemies_left_div3               ; 5E71 20 BB 5E             A5EB BSR enemies_left_div3
        sta  tmp_50                          ; 5E74 8D 50 2A             A5ED STA <tmp_50
        ldx  tmp_51                          ; 5E77 AE 51 2A             A5EF LDB <tmp_51
        stx  rB                              ; 5E7A 86 00
        beq  loc_5E96                        ; 5E7C F0 18                A5F1 BEQ loc_A5FD
        lda  #$4F                            ; 5E7E A9 4F                A5F3 LDA #$4F
loc_5E80:
        ldy  #80                             ; 5E80 A0 50                A5F5 STA ,X
        jsr  vputX                           ; 5E82 20 F6 E4
        tax                                  ; 5E85 AA                   A5F7 LEAX <-$20,X
        sec                                  ; 5E86 38
        lda  rRX                             ; 5E87 A5 01
        sbc  #32                             ; 5E89 E9 20
        sta  rRX                             ; 5E8B 85 01
        bcs  loc_5E91                        ; 5E8D B0 02
        dec  rRX+1                           ; 5E8F C6 02
loc_5E91:
        txa                                  ; 5E91 8A
        dec  rB                              ; 5E92 C6 00                A5FA DECB
        bne  loc_5E80                        ; 5E94 D0 EA                A5FB BNE loc_A5F5
loc_5E96:
        ldx  #<(enemy_count_tile_tbl-80)     ; 5E96 A2 5E                A5FD LDU #enemy_count_tile_tbl
        stx  rRU                             ; 5E98 86 05
        ldx  #>(enemy_count_tile_tbl-80)     ; 5E9A A2 D9
        stx  rRU+1                           ; 5E9C 86 06
        lda  tmp_50                          ; 5E9E AD 50 2A             A600 LDA <tmp_50
        tax                                  ; 5EA1 AA                   A602 LDA A,U
        clc                                  ; 5EA2 18
        adc  #80                             ; 5EA3 69 50
        tay                                  ; 5EA5 A8
        txa                                  ; 5EA6 8A
        lda  (rRU),y                         ; 5EA7 B1 05
        ldy  #80                             ; 5EA9 A0 50                A604 STA ,X
        jsr  vputX                           ; 5EAB 20 F6 E4
        lda  #$10                            ; 5EAE A9 10                A606 LDA #$10
        ldy  #48                             ; 5EB0 A0 30                A608 STA <-$20,X
        jsr  vputX                           ; 5EB2 20 F6 E4
        ldy  #16                             ; 5EB5 A0 10                A60B STA <-$40,X
        jsr  vputX                           ; 5EB7 20 F6 E4
loc_5EBA:
        rts                                  ; 5EBA 60                   A60E RTS
enemies_left_div3:
        stz  tmp_51                          ; 5EBB 9C 51 2A             A60F CLR <tmp_51
        lda  enemies_left                    ; 5EBE AD 87 2A             A611 LDA <enemies_left
loc_5EC1:
        ora  #0                              ; 5EC1 09 00                A613 TSTA
        beq  loc_5EBA                        ; 5EC3 F0 F5                A614 BEQ loc_A60E
        cmp  #$03                            ; 5EC5 C9 03                A616 CMPA #$03
        bcc  loc_5EBA                        ; 5EC7 90 F1                A618 BCS loc_A60E
        inc  tmp_51                          ; 5EC9 EE 51 2A             A61A INC <tmp_51
        sec                                  ; 5ECC 38                   A61C SUBA #$03
        sbc  #$03                            ; 5ECD E9 03
        bra  loc_5EC1                        ; 5ECF 80 F0                A61E BRA loc_A613
