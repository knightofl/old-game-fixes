; CODE4: translated from the arcade code b0:44DC - b0:5F5E

; Queue a palette change; the NMI handler writes it in the next vertical blank. In: tmp0 = pointer to the colours (words $0GRB), tmp2 = b0-1 group
; (0 sprites, 1 background, 2 text), b7 = whole row of 16, tmp3 = row, tmp4 = colour inside the row (single colour only).
; A full queue (16 entries) drops the request without a sign. All registers kept.
palette_queue_add:
        ; b0:44DC PSHS U,Y,X,B,A
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ldx z:rB
        phx
        ; b0:44DE LEAS <<-8,S
        tay
        tsx
        txa
        sec
        sbc #8
        tax
        txs
        tya
        ; b0:44E0 LDX <tmp0 ; X = source colours
        ldx z:tmp0+1
        stx z:rX
        ldx z:tmp0
        stx z:rX+1
        ; b0:44E2 LDA <tmp2
        lda z:tmp2
        ; b0:44E4 ANDA #$03 ; b0-1 = group
        and #$03
        ; b0:44E6 LDY #palette_group_tbl ; start address of the group
        ldx #<(palette_group_tbl)
        stx z:rY
        ldx #>(palette_group_tbl)
        stx z:rY+1
        ; b0:44EA LSLA
        asl a
        ; b0:44EB LDY A,Y ; palette address of the group
        tay
        lda (rY),y
        sta z:rT
        iny
        lda (rY),y
        sta z:rY
        lda z:rT
        sta z:rY+1
        ; b0:44EE TFR Y,U ; U = palette address, built up below
        ldx z:rY
        stx z:rU
        ldx z:rY+1
        stx z:rU+1
        ; b0:44F0 TST <tmp2 ; whole row or single colour
        ldx z:tmp2
        ; b0:44F2 BMI b0_loc_4528 ; b7 set: 16 colours
        bpl *+5
        jmp b0_loc_4528
        ; b0:44F4 LDA pal_queue_n
        lda a:pal_queue_n
        ; b0:44F7 CMPA #$10 ; 16 entries at most
        cmp #$10
        ; b0:44F9 LBCC b0_loc_455C ; full: drop it
        bcc *+5
        jmp b0_loc_455C
        ; b0:44FD INC pal_queue_n ; count first, fill in later: safe, the NMI handler copies only when the main loop waits for it
        inc a:pal_queue_n
        ; b0:4500 LDB #$04 ; 4 bytes per entry: address, two colour bytes
        ldx #$04
        stx z:rB
        ; b0:4502 MUL  ; Y = free entry
        jsr mul8
        ; b0:4503 LDY #pal_queue
        ldx #<(pal_queue)
        stx z:rY
        ldx #>(pal_queue)
        stx z:rY+1
        ; b0:4507 LEAY D,Y
        tax
        clc
        lda z:rB
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        ; b0:4509 LDA <tmp3 ; row * 16 + colour number
        lda z:tmp3
        ; b0:450B LDB #$10
        ldx #$10
        stx z:rB
        ; b0:450D MUL
        jsr mul8
        ; b0:450E LEAU D,U
        tax
        clc
        lda z:rB
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        ; b0:4510 LDA <tmp4
        lda z:tmp4
        ; b0:4512 LEAU A,U ; U = palette address of the colour
        clx
        tay
        bpl L3_
        dex
L3_:
        clc
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        ; b0:4514 STU ,Y++ ; address of the first palette plane
        lda z:rU+1
        sta (rY)
        lda z:rU
        ldy #1
        sta (rY),y
        inc z:rY
        bne L4_
        inc z:rY+1
L4_:
        inc z:rY
        bne L5_
        inc z:rY+1
L5_:
        ; b0:4516 LDD ,X++ ; D = $0G,$RB
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        inc z:rX
        bne L6_
        inc z:rX+1
L6_:
        inc z:rX
        bne L7_
        inc z:rX+1
L7_:
        ; b0:4518 PSHS B ; B = $RB, kept for the second plane: blue in b0-3, the rest is ignored by the hardware
        ldx z:rB
        phx
        ; b0:451A LSLB  ; shift by 4: A = $GR, the first plane
        asl z:rB
        ; b0:451B ROLA
        rol a
        ; b0:451C LSLB
        asl z:rB
        ; b0:451D ROLA
        rol a
        ; b0:451E LSLB
        asl z:rB
        ; b0:451F ROLA
        rol a
        ; b0:4520 LSLB
        asl z:rB
        ; b0:4521 ROLA
        rol a
        ; b0:4522 PULS B
        plx
        stx z:rB
        ; b0:4524 STD ,Y ; both bytes ready for the two planes
        sta (rY)
        lda z:rB
        ldy #1
        sta (rY),y
        ; b0:4526 BRA b0_loc_455C
        jmp b0_loc_455C
b0_loc_4528:
        ; b0:4528 LDA pal_queue16_n ; whole row of 16 colours
        lda a:pal_queue16_n
        ; b0:452B CMPA #$10
        cmp #$10
        ; b0:452D BCC b0_loc_455C ; full: drop it
        bcc *+5
        jmp b0_loc_455C
        ; b0:452F INC pal_queue16_n ; as above
        inc a:pal_queue16_n
        ; b0:4532 LDB #$22 ; $22 bytes per entry: address and 16 colours
        ldx #$22
        stx z:rB
        ; b0:4534 MUL  ; Y = free entry
        jsr mul8
        ; b0:4535 LDY #pal_queue16
        ldx #<(pal_queue16)
        stx z:rY
        ldx #>(pal_queue16)
        stx z:rY+1
        ; b0:4539 LEAY D,Y
        tax
        clc
        lda z:rB
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        ; b0:453B LDA <tmp3 ; row * 16
        lda z:tmp3
        ; b0:453D LDB #$10
        ldx #$10
        stx z:rB
        ; b0:453F MUL
        jsr mul8
        ; b0:4540 LEAU D,U
        tax
        clc
        lda z:rB
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        ; b0:4542 STU ,Y++ ; address of the first colour of the row
        lda z:rU+1
        sta (rY)
        lda z:rU
        ldy #1
        sta (rY),y
        inc z:rY
        bne L8_
        inc z:rY+1
L8_:
        inc z:rY
        bne L9_
        inc z:rY+1
L9_:
        ; b0:4544 LDA #$10 ; 16 colours
        lda #$10
        ; b0:4546 STA <<2,S
        tsx
        sta a:$2101+2,x
b0_loc_4548:
        ; b0:4548 LDD ,X++ ; next colour of the source
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        inc z:rX
        bne L10_
        inc z:rX+1
L10_:
        inc z:rX
        bne L11_
        inc z:rX+1
L11_:
        ; b0:454A PSHS B ; as at $4518
        ldx z:rB
        phx
        ; b0:454C LSLB
        asl z:rB
        ; b0:454D ROLA
        rol a
        ; b0:454E LSLB
        asl z:rB
        ; b0:454F ROLA  ; high plane keeps $RB, low plane gets $GR
        rol a
        ; b0:4550 LSLB
        asl z:rB
        ; b0:4551 ROLA
        rol a
        ; b0:4552 LSLB
        asl z:rB
        ; b0:4553 ROLA
        rol a
        ; b0:4554 PULS B
        plx
        stx z:rB
        ; b0:4556 STD ,Y++ ; first plane, second plane
        sta (rY)
        lda z:rB
        ldy #1
        sta (rY),y
        inc z:rY
        bne L12_
        inc z:rY+1
L12_:
        inc z:rY
        bne L13_
        inc z:rY+1
L13_:
        ; b0:4558 DEC <<2,S
        tsx
        dec a:$2101+2,x
        ; b0:455A BNE b0_loc_4548 ; 16 times
        bne b0_loc_4548
b0_loc_455C:
        ; b0:455C LEAS <<8,S
        tay
        tsx
        txa
        clc
        adc #8
        tax
        txs
        tya
        ; b0:455E PULS A,B,X,Y,U,PC
        plx
        stx z:rB
        plx
        stx z:rX+1
        plx
        stx z:rX
        plx
        stx z:rY+1
        plx
        stx z:rY
        plx
        stx z:rU+1
        plx
        stx z:rU
        rts

; Load the scroll area of the mission and forget its events. Called at every mission start; with area_no 0 it goes back to the first scroll area,
; otherwise (second part of mission 2, or a restart in it) area_index is kept.
areas_init:
        ; b0:4D9D LDB <area_no
        ldx z:area_no
        stx z:rB
        ; b0:4D9F BNE b0_loc_4DAD ; not the start of a mission: keep the scroll area
        bne b0_loc_4DAD
        ; b0:4DA1 CLR area_index ; first area of the mission
        stz a:area_index
        ; b0:4DA4 CLR scroll_script_flags ; flags of the scripted scrolling
        stz a:scroll_script_flags
        ; b0:4DA7 CLR gate_boss_flags
        stz a:gate_boss_flags
        ; b0:4DAA CLR gate_flags
        stz a:gate_flags
b0_loc_4DAD:
        ; b0:4DAD CLR <tmp0
        stz z:tmp0
        ; b0:4DAF CLR final_spawn_n ; the rest are the once-only flags of the mission events
        stz a:final_spawn_n
        ; b0:4DB2 CLR bg_anim_state ; animated background of mission 3
        stz a:bg_anim_state
        ; b0:4DB5 CLR gate_flags ; gate or lift
        stz a:gate_flags
        ; b0:4DB8 CLR door_flags ; door has not opened yet
        stz a:door_flags
        ; b0:4DBB CLR fade_state ; final fade
        stz a:fade_state
        ; b0:4DBE CLR credits_state ; staff roll
        stz a:credits_state
        ; b0:4DC1 CLR wall_enemies_counted ; enemies behind the walls of mission 3
        stz a:wall_enemies_counted
        ; b0:4DC4 CLR unused_0B1B ; $0B1B-$0B1E: cleared here and used nowhere
        stz a:unused_0B1B
        ; b0:4DC7 CLR unused_0B1C
        stz a:unused_0B1C
        ; b0:4DCA CLR unused_0B1D
        stz a:unused_0B1D
        ; b0:4DCD CLR unused_0B1E
        stz a:unused_0B1E
        ; b0:4DD0 CLR go_sign_shown ; go sign allowed
        stz a:go_sign_shown
        ; b0:4DD3 CLR mission3_music_done
        stz a:mission3_music_done
        ; b0:4DD6 CLR stage_pal_done ; palette change of mission 2
        stz a:stage_pal_done
        ; b0:4DD9 JSR area_load ; set mode and limits of the area
        jsr area_load
        ; b0:4DDC RTS
        rts

; Go to the next scroll area when area_done is set. Called at the start of the scrolling code, once per frame.
area_advance:
        ; b0:4E4B TST area_done
        ldx a:area_done
        ; b0:4E4E BEQ b0_loc_4E75 ; area not finished
        bne *+5
        jmp b0_loc_4E75
        ; b0:4E50 CLR area_done ; request accepted
        stz a:area_done
        ; b0:4E53 INC area_index ; falls into the loading of the next record
        inc a:area_index

; Copy the 5 byte record of area_index into scroll_mode, scroll_min_x and scroll_max_x. There is no check of the index: mission 2 has 13 records,
; and after its last area (seen in play) the first record of mission 3 is used, scrolling to the right without a useful limit.
area_load:
        ; b0:4E56 LDX #area_tbl
        ldx #<(area_tbl)
        stx z:rX
        ldx #>(area_tbl)
        stx z:rX+1
        ; b0:4E59 LDB <mission ; table by mission
        ldx z:mission
        stx z:rB
        ; b0:4E5B LSLB
        asl z:rB
        ; b0:4E5C LDX B,X ; X = list of the mission
        ldy z:rB
        lda (rX),y
        sta z:rT
        iny
        lda (rX),y
        sta z:rX
        lda z:rT
        sta z:rX+1
        ; b0:4E5E LDA #$05 ; 5 bytes per area
        lda #$05
        ; b0:4E60 LDB area_index
        ldx a:area_index
        stx z:rB
        ; b0:4E63 MUL
        jsr mul8
        ; b0:4E64 LEAX D,X ; X = record
        php
        tax
        clc
        lda z:rB
        adc z:rX
        sta z:rX
        txa
        adc z:rX+1
        sta z:rX+1
        plp
        ; b0:4E66 LDA ,X+
        lda (rX)
        inc z:rX
        bne L31_
        inc z:rX+1
L31_:
        ; b0:4E68 STA scroll_mode ; mode, see scroll_mode_apply
        sta a:scroll_mode
        ; b0:4E6B LDD ,X++
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        inc z:rX
        bne L32_
        inc z:rX+1
L32_:
        inc z:rX
        bne L33_
        inc z:rX+1
L33_:
        ; b0:4E6D STD scroll_min_x ; left limit
        sta a:scroll_min_x
        ldx z:rB
        stx a:scroll_min_x+1
        ; b0:4E70 LDD ,X++
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        inc z:rX
        bne L34_
        inc z:rX+1
L34_:
        inc z:rX
        bne L35_
        inc z:rX+1
L35_:
        ; b0:4E72 STD scroll_max_x ; right limit
        sta a:scroll_max_x
        ldx z:rB
        stx a:scroll_max_x+1
b0_loc_4E75:
        ; b0:4E75 RTS
        rts

; Limit the horizontal scroll speed (view_vx) by scroll_mode: 0 none, 1 right only, 2 left only, 3 free, 4 scripted. $FF (end of the lists) = free.
scroll_mode_apply:
        ; b0:4E76 LDB scroll_mode
        ldx a:scroll_mode
        stx z:rB
        ; b0:4E79 CMPB #$00 ; mode 0
        ldx z:rB
        cpx #$00
        ; b0:4E7B BNE b0_loc_4E85
        bne b0_loc_4E85
        ; b0:4E7D LDD #$0000 ; stand still: a wave has to be beaten
        stz z:rB
        lda #$00
        ; b0:4E80 STD view_vx ; no horizontal movement
        sta a:view_vx
        ldx z:rB
        stx a:view_vx+1
        ; b0:4E83 BRA b0_loc_4EBC
        bra b0_loc_4EBC
b0_loc_4E85:
        ; b0:4E85 LDB scroll_mode
        ldx a:scroll_mode
        stx z:rB
        ; b0:4E88 CMPB #$01 ; mode 1
        ldx z:rB
        cpx #$01
        ; b0:4E8A BNE b0_loc_4E99
        bne b0_loc_4E99
        ; b0:4E8C TST view_vx ; right only: a negative speed becomes 0
        ldx a:view_vx
        ; b0:4E8F BPL b0_loc_4EBC ; to the right or standing: allowed
        bpl b0_loc_4EBC
        ; b0:4E91 LDD #$0000
        stz z:rB
        lda #$00
        ; b0:4E94 STD view_vx
        sta a:view_vx
        ldx z:rB
        stx a:view_vx+1
        ; b0:4E97 BRA b0_loc_4EBC
        bra b0_loc_4EBC
b0_loc_4E99:
        ; b0:4E99 LDB scroll_mode
        ldx a:scroll_mode
        stx z:rB
        ; b0:4E9C CMPB #$02 ; mode 2
        ldx z:rB
        cpx #$02
        ; b0:4E9E BNE b0_loc_4EAD
        bne b0_loc_4EAD
        ; b0:4EA0 TST view_vx ; left only. Never executed: no area record has mode 2
        ldx a:view_vx
        ; b0:4EA3 BMI b0_loc_4EBC ; to the left: allowed
        bmi b0_loc_4EBC
        ; b0:4EA5 LDD #$0000
        stz z:rB
        lda #$00
        ; b0:4EA8 STD view_vx
        sta a:view_vx
        ldx z:rB
        stx a:view_vx+1
        ; b0:4EAB BRA b0_loc_4EBC
        bra b0_loc_4EBC
b0_loc_4EAD:
        ; b0:4EAD LDB scroll_mode
        ldx a:scroll_mode
        stx z:rB
        ; b0:4EB0 CMPB #$04 ; modes 3 and $FF: speed as wished by the players
        ldx z:rB
        cpx #$04
        ; b0:4EB2 BNE b0_loc_4EBC
        bne b0_loc_4EBC
        ; b0:4EB4 LDX #scroll_script_tbl ; mode 4: the mission moves the view itself
        ldx #<(scroll_script_tbl)
        stx z:rX
        ldx #>(scroll_script_tbl)
        stx z:rX+1
        ; b0:4EB7 LDB <mission
        ldx z:mission
        stx z:rB
        ; b0:4EB9 LSLB
        asl z:rB
        ; b0:4EBA JSR [B,X] ; routine by mission; it writes view_vx and view_vy
        ldx z:rB
        jsr JT_b0_4EBA
b0_loc_4EBC:
        ; b0:4EBC RTS
        rts

; Mission 0, way out: scroll right at 1.0 up to view_x $0500, then stop. The stage end sequence waits for the stop.
scroll_script_m0:
        ; b0:4EC5 LDD view_x
        ldx a:view_x+1
        stx z:rB
        lda a:view_x
        ; b0:4EC8 CMPD #$0500 ; end of the picture with the exit
        cmp #$05
        bne L36_
        ldx z:rB
        cpx #$00
L36_:
        ; b0:4ECC BCC b0_loc_4ED6 ; there
        bcs b0_loc_4ED6
        ; b0:4ECE LDD #$0100 ; 1 pixel per frame
        stz z:rB
        lda #$01
        ; b0:4ED1 STD view_vx
        sta a:view_vx
        ldx z:rB
        stx a:view_vx+1
        ; b0:4ED4 BRA b0_loc_4ED9
        bra b0_loc_4ED9
b0_loc_4ED6:
        ; b0:4ED6 CLR scroll_mode ; mode 0: the sequence at $AF5D goes on
        stz a:scroll_mode
b0_loc_4ED9:
        ; b0:4ED9 RTS
        rts

; Mission 1, way out: right to view_x $0800, down to view_y $0270, wait until both players stand on the lift, ride down to $0180, stop.
scroll_script_m1:
        ; b0:4EDA LDD #$0000
        stz z:rB
        lda #$00
        ; b0:4EDD STD view_vx ; the players do not move the view
        sta a:view_vx
        ldx z:rB
        stx a:view_vx+1
        ; b0:4EE0 STD view_vy ; the wish of the players is thrown away
        sta a:view_vy
        ldx z:rB
        stx a:view_vy+1
        ; b0:4EE3 LDD view_x
        ldx a:view_x+1
        stx z:rB
        lda a:view_x
        ; b0:4EE6 CMPD #$0800 ; the lift is at the right edge of this view
        cmp #$08
        bne L37_
        ldx z:rB
        cpx #$00
L37_:
        ; b0:4EEA BCC b0_loc_4EF4 ; arrived
        bcs b0_loc_4EF4
        ; b0:4EEC LDD #$0100 ; 1 pixel per frame to the right
        stz z:rB
        lda #$01
        ; b0:4EEF STD view_vx
        sta a:view_vx
        ldx z:rB
        stx a:view_vx+1
        ; b0:4EF2 BRA b0_loc_4F35
        bra b0_loc_4F35
b0_loc_4EF4:
        ; b0:4EF4 LDA scroll_script_flags
        lda a:scroll_script_flags
        ; b0:4EF7 BMI b0_loc_4EFE ; flag set already
        bmi b0_loc_4EFE
        ; b0:4EF9 ORA #$80 ; view has arrived; read by the stage end sequence ($AFBC)
        ora #$80
        ; b0:4EFB STA scroll_script_flags
        sta a:scroll_script_flags
b0_loc_4EFE:
        ; b0:4EFE LDD view_y
        ldx a:view_y+1
        stx z:rB
        lda a:view_y
        ; b0:4F01 CMPD #$0270 ; upper floor
        cmp #$02
        bne L38_
        ldx z:rB
        cpx #$70
L38_:
        ; b0:4F05 BLS scroll_m1_ride ; yes: wait for the players
        bcc scroll_m1_ride
        beq scroll_m1_ride
        ; b0:4F07 LDD #$FF00 ; view_y falls by 1 pixel per frame; only when the players bring the view in higher than $0270
        stz z:rB
        lda #$FF
        ; b0:4F0A STD view_vy
        sta a:view_vy
        ldx z:rB
        stx a:view_vy+1
        ; b0:4F0D BRA b0_loc_4F35
        bra b0_loc_4F35
scroll_m1_ride:
        ; b0:4F0F LDD view_x
        ldx a:view_x+1
        stx z:rB
        lda a:view_x
        ; b0:4F12 CMPD #$0800
        cmp #$08
        bne L39_
        ldx z:rB
        cpx #$00
L39_:
        ; b0:4F16 BCS b0_loc_4F35 ; never taken, view_x was tested above
        bcc b0_loc_4F35
        ; b0:4F18 LDA lift_flags ; b0/b1 = players 1 and 2 are on the lift ($AFC9)
        lda a:lift_flags
        ; b0:4F1B ANDA #$03 ; both bits needed, also when only one player is in the game (the missing one counts as arrived)
        and #$03
        ; b0:4F1D CMPA #$03
        cmp #$03
        ; b0:4F1F BNE b0_loc_4F35 ; wait for them
        bne b0_loc_4F35
        ; b0:4F21 LDD view_y
        ldx a:view_y+1
        stx z:rB
        lda a:view_y
        ; b0:4F24 CMPD #$0180 ; end of the ride
        cmp #$01
        bne L40_
        ldx z:rB
        cpx #$80
L40_:
        ; b0:4F28 BLS b0_loc_4F32 ; arrived
        bcc b0_loc_4F32
        beq b0_loc_4F32
        ; b0:4F2A LDD #$FF00 ; ride: 1 pixel per frame down
        stz z:rB
        lda #$FF
        ; b0:4F2D STD view_vy
        sta a:view_vy
        ldx z:rB
        stx a:view_vy+1
        ; b0:4F30 BRA b0_loc_4F35
        bra b0_loc_4F35
b0_loc_4F32:
        ; b0:4F32 CLR scroll_mode ; mode 0: the sequence at $AFEB goes on
        stz a:scroll_mode
b0_loc_4F35:
        ; b0:4F35 RTS
        rts

; Mission 2, way between its two parts: right to view_x $1102, then down to view_y $0128, then the next area.
scroll_script_m2:
        ; b0:4F36 LDA scroll_script_flags
        lda a:scroll_script_flags
        ; b0:4F39 BITA #$01 ; first part done
        bit #$01
        ; b0:4F3B BNE b0_loc_4F56
        bne b0_loc_4F56
        ; b0:4F3D LDD view_x
        ldx a:view_x+1
        stx z:rB
        lda a:view_x
        ; b0:4F40 CMPD #$1102 ; above the way down
        cmp #$11
        bne L41_
        ldx z:rB
        cpx #$02
L41_:
        ; b0:4F44 BCC b0_loc_4F4E ; arrived
        bcs b0_loc_4F4E
        ; b0:4F46 LDD #$0100 ; 1 pixel per frame to the right
        stz z:rB
        lda #$01
        ; b0:4F49 STD view_vx
        sta a:view_vx
        ldx z:rB
        stx a:view_vx+1
        ; b0:4F4C BRA b0_loc_4F6A
        bra b0_loc_4F6A
b0_loc_4F4E:
        ; b0:4F4E LDA scroll_script_flags ; reached: b0 = go on downwards
        lda a:scroll_script_flags
        ; b0:4F51 ORA #$01 ; first part done
        ora #$01
        ; b0:4F53 STA scroll_script_flags
        sta a:scroll_script_flags
b0_loc_4F56:
        ; b0:4F56 LDD view_y
        ldx a:view_y+1
        stx z:rB
        lda a:view_y
        ; b0:4F59 CMPD #$0128 ; lower level
        cmp #$01
        bne L42_
        ldx z:rB
        cpx #$28
L42_:
        ; b0:4F5D BLS b0_loc_4F67 ; arrived
        bcc b0_loc_4F67
        beq b0_loc_4F67
        ; b0:4F5F LDD #$FF00 ; 1 pixel per frame down. Not executed: scroll_mission2_auto_y ($E1F1) has brought view_y to $0127 long before
        stz z:rB
        lda #$FF
        ; b0:4F62 STD view_vy
        sta a:view_vy
        ldx z:rB
        stx a:view_vy+1
        ; b0:4F65 BRA b0_loc_4F6A
        bra b0_loc_4F6A
b0_loc_4F67:
        ; b0:4F67 COM area_done ; next area
        lda a:area_done
        eor #$FF
        sta a:area_done
b0_loc_4F6A:
        ; b0:4F6A RTS
        rts

; Mission 3, ending with one player: scroll left at 2.0 back to view_x $1A05, then the next area (mode 0). Started at $B0D2.
; Not executed in the recorded play, which has two players; seen with a forced start in the hall of the last boss.
scroll_script_m3:
        ; b0:4F6B LDD view_x
        ldx a:view_x+1
        stx z:rB
        lda a:view_x
        ; b0:4F6E CMPD #$1A05 ; where area 2 of this mission ended
        cmp #$1A
        bne L43_
        ldx z:rB
        cpx #$05
L43_:
        ; b0:4F72 BLS b0_loc_4F7C ; there
        bcc b0_loc_4F7C
        beq b0_loc_4F7C
        ; b0:4F74 LDD #$FE00 ; 2 pixels per frame to the left
        stz z:rB
        lda #$FE
        ; b0:4F77 STD view_vx
        sta a:view_vx
        ldx z:rB
        stx a:view_vx+1
        ; b0:4F7A BRA b0_loc_4F7F
        bra b0_loc_4F7F
b0_loc_4F7C:
        ; b0:4F7C COM area_done ; next area: stand still
        lda a:area_done
        eor #$FF
        sta a:area_done
b0_loc_4F7F:
        ; b0:4F7F RTS
        rts

; Clamp view_next_x to the limits of the area: mode 1 right limit, mode 2 left limit, mode 3 both. Called after the speed was added.
scroll_limit:
        ; b0:4F80 LDB scroll_mode
        ldx a:scroll_mode
        stx z:rB
        ; b0:4F83 CMPB #$01 ; right only: the left side is closed by the mode itself
        ldx z:rB
        cpx #$01
        ; b0:4F85 BNE b0_loc_4F8C
        bne b0_loc_4F8C
        ; b0:4F87 JSR scroll_limit_right ; mode 1
        jsr scroll_limit_right
        ; b0:4F8A BRA b0_loc_4F9F
        bra b0_loc_4F9F
b0_loc_4F8C:
        ; b0:4F8C CMPB #$02
        ldx z:rB
        cpx #$02
        ; b0:4F8E BNE b0_loc_4F95
        bne b0_loc_4F95
        ; b0:4F90 JSR scroll_limit_left ; never executed: no area record has mode 2
        jsr scroll_limit_left
        ; b0:4F93 BRA b0_loc_4F9F
        bra b0_loc_4F9F
b0_loc_4F95:
        ; b0:4F95 CMPB #$03 ; free between both limits
        ldx z:rB
        cpx #$03
        ; b0:4F97 BNE b0_loc_4F9F ; modes 0, 4 and $FF: no limit
        bne b0_loc_4F9F
        ; b0:4F99 JSR scroll_limit_right ; mode 3: right limit first
        jsr scroll_limit_right
        ; b0:4F9C JSR scroll_limit_left
        jsr scroll_limit_left
b0_loc_4F9F:
        ; b0:4F9F RTS
        rts

; view_next_x = min(view_next_x, scroll_max_x)
scroll_limit_right:
        ; b0:4FA0 LDD scroll_max_x
        ldx a:scroll_max_x+1
        stx z:rB
        lda a:scroll_max_x
        ; b0:4FA3 CMPD view_next_x
        cmp a:view_next_x
        bne L44_
        ldx z:rB
        cpx a:view_next_x+1
L44_:
        ; b0:4FA7 BCC b0_loc_4FAC ; still left of the limit
        bcs b0_loc_4FAC
        ; b0:4FA9 STD view_next_x ; stop at the limit
        sta a:view_next_x
        ldx z:rB
        stx a:view_next_x+1
b0_loc_4FAC:
        ; b0:4FAC RTS
        rts

; view_next_x = max(view_next_x, scroll_min_x)
scroll_limit_left:
        ; b0:4FAD LDD scroll_min_x
        ldx a:scroll_min_x+1
        stx z:rB
        lda a:scroll_min_x
        ; b0:4FB0 CMPD view_next_x
        cmp a:view_next_x
        bne L45_
        ldx z:rB
        cpx a:view_next_x+1
L45_:
        ; b0:4FB4 BLS b0_loc_4FB9 ; still right of the limit
        bcc b0_loc_4FB9
        beq b0_loc_4FB9
        ; b0:4FB6 STD view_next_x ; stop at the limit
        sta a:view_next_x
        ldx z:rB
        stx a:view_next_x+1
b0_loc_4FB9:
        ; b0:4FB9 RTS
        rts

; Area ends when view_x reaches $057C.
area_trig_view_057C:
        ; b0:5100 LDD view_x
        ldx a:view_x+1
        stx z:rB
        lda a:view_x
        ; b0:5103 CMPD #$057C
        cmp #$05
        bne L49_
        ldx z:rB
        cpx #$7C
L49_:
        rol a
        eor #1
        ror a
        ; b0:5107 BCS b0_loc_510C
        bcs b0_loc_510C
        ; b0:5109 COM area_done
        lda a:area_done
        eor #$FF
        sta a:area_done
        sec
b0_loc_510C:
        ; b0:510C RTS
        rts

; Run the current step of the door.
door_spawn_step_run:
        ; b0:5223 LDX #door_spawn_tbl
        ldx #<(door_spawn_tbl)
        stx z:rX
        ldx #>(door_spawn_tbl)
        stx z:rX+1
        ; b0:5226 LDB door_step
        ldx a:door_step
        stx z:rB
        ; b0:5229 LSLB
        asl z:rB
        ; b0:522A JSR [B,X] ; five steps
        ldx z:rB
        jsr JT_b0_522A
        ; b0:522C RTS
        rts

; Step 0: create the enemy behind the door and ask for the opening animation (b5:59DB). Tries again every frame while no enemy record is free.
door_step_open:
        ; b0:5237 LDA door_timer
        lda a:door_timer
        ; b0:523A BNE b0_loc_5254 ; door_timer is 0 here
        bne b0_loc_5254
        ; b0:523C JSR door_enemies_create
        jsr door_enemies_create
        ; b0:523F BCC b0_loc_5257 ; no free record: next frame again
        bcc b0_loc_5257
        ; b0:5241 LDA #$80 ; b7 = open, low bits = door number: 0 in mission 0, 1 in the others
        lda #$80
        ; b0:5243 LDB <mission
        ldx z:mission
        stx z:rB
        ; b0:5245 BEQ b0_loc_5249
        beq b0_loc_5249
        ; b0:5247 ORA #$01
        ora #$01
b0_loc_5249:
        ; b0:5249 STA door_request ; served by bank 5 in the same frame or the next
        sta a:door_request
        ; b0:524C INC door_step ; wait for the opening
        inc a:door_step
        ; b0:524F CLR door_timer
        stz a:door_timer
        clc
        ; b0:5252 BRA b0_loc_5257
        bra b0_loc_5257
b0_loc_5254:
        ; b0:5254 DEC door_timer ; never executed: nothing gives this step a waiting time
        dec a:door_timer
b0_loc_5257:
        ; b0:5257 RTS
        rts

; Create enemies behind the door in free records and list them at door_enemies. Out: carry set = at least one was created. They stand still (b6 of the flags
; clear) until step 1 releases them. Written for several enemies; the number is fixed to 1, so only the first type of a row and the first position are used.
door_enemies_create:
        ; b0:5258 LEAS <<-8,S ; 0,S type pointer, 2,S position pointer, 4,S enemies still to create
        tay
        tsx
        txa
        sec
        sbc #8
        tax
        txs
        tya
        ; b0:525A CLR door_enemy_n
        stz a:door_enemy_n
        ; b0:525D LDY #door_type_tbl ; table of types
        ldx #<(door_type_tbl)
        stx z:rY
        ldx #>(door_type_tbl)
        stx z:rY+1
        ; b0:5261 JSR random ; one of 8 rows of types; as every row begins with $0A, the enemy is always of type $0A
        jsr far_s_random
        ; b0:5264 ANDA #$07
        and #$07
        ; b0:5266 LDB #$03
        ldx #$03
        stx z:rB
        ; b0:5268 MUL
        jsr mul8
        ; b0:5269 LEAY D,Y ; Y = row
        tax
        clc
        lda z:rB
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        ; b0:526B STY ,S
        tsx
        lda z:rY
        sta a:$2101+1,x
        lda z:rY+1
        sta a:$2101+0,x
        ; b0:526E LDY #door_pos_tbl_m0 ; position by mission
        ldx #<(door_pos_tbl_m0)
        stx z:rY
        ldx #>(door_pos_tbl_m0)
        stx z:rY+1
        ; b0:5272 LDA <mission
        lda z:mission
        ; b0:5274 BEQ b0_loc_527A
        beq b0_loc_527A
        ; b0:5276 LDY #door_pos_tbl_m2 ; mission 2
        ldx #<(door_pos_tbl_m2)
        stx z:rY
        ldx #>(door_pos_tbl_m2)
        stx z:rY+1
b0_loc_527A:
        ; b0:527A STY <<2,S
        tsx
        lda z:rY
        sta a:$2101+3,x
        lda z:rY+1
        sta a:$2101+2,x
        ; b0:527D LDA #$01 ; number of enemies to create: 1
        lda #$01
        ; b0:527F STA <<4,S
        tsx
        sta a:$2101+4,x
        ; b0:5281 LDX #enemies ; first enemy record
        ldx #<(enemies)
        stx z:rX
        ldx #>(enemies)
        stx z:rX+1
b0_loc_5284:
        ; b0:5284 TST ,X ; look for a free record
        lda (rX)
        ; b0:5286 BPL b0_loc_5292 ; record is free
        bpl b0_loc_5292
        ; b0:5288 LEAX <$55,X ; enemy records are $55 bytes apart
        tay
        clc
        lda z:rX
        adc #85
        sta z:rX
        bcc L67_
        inc z:rX+1
L67_:
        tya
        ; b0:528B CMPX #$0706 ; end of the 8 normal records, the ninth at $0706 is for the boss
        ldx z:rX+1
        cpx #$07
        bne L68_
        ldx z:rX
        cpx #$06
L68_:
        ; b0:528E BNE b0_loc_5284
        bne b0_loc_5284
        ; b0:5290 BRA b0_loc_52F6 ; all records in use. Not reached in play: at the door there are never 8 enemies
        jmp b0_loc_52F6
b0_loc_5292:
        ; b0:5292 LDA #$81 ; active, motion mode 1, b6 clear = not in play yet
        lda #$81
        ; b0:5294 STA ,X
        sta (rX)
        ; b0:5296 JSR object_reset ; clears hold, carried item, last attacker and counters, sets pose 7
        jsr object_reset
        ; b0:5299 CLR <$45,X
        ldy #69
        cla
        sta (rX),y
        ; b0:529C LDY ,S ; next type of the row
        tsx
        ldy a:$2101+1,x
        sty z:rY
        ldy a:$2101+0,x
        sty z:rY+1
        ; b0:529F LDA ,Y+ ; type
        lda (rY)
        inc z:rY
        bne L69_
        inc z:rY+1
L69_:
        ; b0:52A1 STA <<1,X
        ldy #1
        sta (rX),y
        ; b0:52A3 JSR type_to_index
        jsr type_to_index
        ; b0:52A6 SUBA #$02
        sec
        sbc #$02
        ; b0:52A8 STA <$17,X ; +$17 = kind of enemy: type - 2, types $22 and $23 count as $0B and $0C
        ldy #23
        sta (rX),y
        ; b0:52AB STY ,S
        tsx
        lda z:rY
        sta a:$2101+1,x
        lda z:rY+1
        sta a:$2101+0,x
        ; b0:52AE LDA #$57 ; state $17 (comes in from outside), b6 set
        lda #$57
        ; b0:52B0 STA <$1B,X
        ldy #27
        sta (rX),y
        ; b0:52B3 LDY <<2,S
        tsx
        ldy a:$2101+3,x
        sty z:rY
        ldy a:$2101+2,x
        sty z:rY+1
        ; b0:52B6 LDD ,Y++ ; position X, Y, Z
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        inc z:rY
        bne L70_
        inc z:rY+1
L70_:
        inc z:rY
        bne L71_
        inc z:rY+1
L71_:
        ; b0:52B8 STD <<4,X
        ldy #4
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b0:52BA LDD ,Y++
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        inc z:rY
        bne L72_
        inc z:rY+1
L72_:
        inc z:rY
        bne L73_
        inc z:rY+1
L73_:
        ; b0:52BC STD <<6,X
        ldy #6
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b0:52BE LDD ,Y++
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        inc z:rY
        bne L74_
        inc z:rY+1
L74_:
        inc z:rY
        bne L75_
        inc z:rY+1
L75_:
        ; b0:52C0 STD <<8,X
        ldy #8
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b0:52C2 STY <<2,S
        tsx
        lda z:rY
        sta a:$2101+3,x
        lda z:rY+1
        sta a:$2101+2,x
        ; b0:52C5 LDA <<1,X ; energy by type, mission and difficulty
        ldy #1
        lda (rX),y
        ; b0:52C7 JSR enemy_energy
        jsr enemy_energy
        ; b0:52CA STB <$1F,X ; energy
        lda z:rB
        ldy #31
        sta (rX),y
        ; b0:52CD LDA door_enemy_n
        lda a:door_enemy_n
        ; b0:52D0 BNE b0_loc_52DE
        bne b0_loc_52DE
        ; b0:52D2 LDA <$17,X ; kind 8 (type $0A) gets item code 7, the whip; the first enemy only
        ldy #23
        lda (rX),y
        ; b0:52D5 CMPA #$08
        cmp #$08
        ; b0:52D7 BNE b0_loc_52DE
        bne b0_loc_52DE
        ; b0:52D9 LDA #$07
        lda #$07
        ; b0:52DB JSR give_item ; whip in the hand
        jsr give_item
b0_loc_52DE:
        ; b0:52DE LDA door_enemy_n ; list the record for the release
        lda a:door_enemy_n
        ; b0:52E1 LSLA
        asl a
        ; b0:52E2 LDY #door_enemies
        ldx #<(door_enemies)
        stx z:rY
        ldx #>(door_enemies)
        stx z:rY+1
        ; b0:52E6 LEAY A,Y
        clx
        tay
        bpl L76_
        dex
L76_:
        clc
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        ; b0:52E8 STX ,Y
        lda z:rX+1
        sta (rY)
        lda z:rX
        ldy #1
        sta (rY),y
        ; b0:52EA INC enemy_count ; counts as alive at once, so the wave cannot end before it has come out
        inc a:enemy_count
        ; b0:52ED INC door_enemy_n
        inc a:door_enemy_n
        ; b0:52F0 DEC <<4,S
        tsx
        dec a:$2101+4,x
        ; b0:52F2 LDA <<4,S
        tsx
        lda a:$2101+4,x
        ; b0:52F4 BNE b0_loc_5284 ; further enemies (never)
        beq *+5
        jmp b0_loc_5284
b0_loc_52F6:
        ; b0:52F6 LDA door_enemy_n ; carry set = there is an enemy
        lda a:door_enemy_n
        ; b0:52F9 BEQ b0_loc_52FF ; none created
        beq b0_loc_52FF
        ; b0:52FB ORCC #$01
        sec
        ; b0:52FD BRA b0_loc_5301
        bra b0_loc_5301
b0_loc_52FF:
        ; b0:52FF ANDCC #$FE ; never executed, see $5290
        clc
b0_loc_5301:
        ; b0:5301 LEAS <<8,S
        php
        ply
        sty z:rT
        tay
        tsx
        txa
        clc
        adc #8
        tax
        txs
        tya
        ldy z:rT
        phy
        plp
        ; b0:5303 RTS
        rts

; Step 1: when the door is open release the enemies, $20 frames apart if there are several.
door_step_release:
        ; b0:5340 LDA door_is_open
        lda a:door_is_open
        ; b0:5343 BITA #$01 ; b0 set by the door item of bank 5 when the animation has ended
        bit #$01
        ; b0:5345 BEQ b0_loc_537A ; still moving
        beq b0_loc_537A
        ; b0:5347 LDA door_timer
        lda a:door_timer
        ; b0:534A BNE b0_loc_536D ; pause between two enemies (never used)
        bne b0_loc_536D
        ; b0:534C LDX #door_enemies
        ldx #<(door_enemies)
        stx z:rX
        ldx #>(door_enemies)
        stx z:rX+1
        ; b0:534F LDA door_released_n
        lda a:door_released_n
        ; b0:5352 LSLA
        asl a
        ; b0:5353 LDX A,X ; next enemy of the list
        tay
        lda (rX),y
        sta z:rT
        iny
        lda (rX),y
        sta z:rX
        lda z:rT
        sta z:rX+1
        ; b0:5355 LDA ,X
        lda (rX)
        ; b0:5357 ORA #$40 ; b6: enemy is in play and may act
        ora #$40
        ; b0:5359 STA ,X
        sta (rX)
        ; b0:535B INC door_released_n ; one more is out
        inc a:door_released_n
        ; b0:535E LDA door_released_n
        lda a:door_released_n
        ; b0:5361 CMPA door_enemy_n ; all released
        cmp a:door_enemy_n
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b0:5364 BEQ b0_loc_5372
        beq b0_loc_5372
        ; b0:5366 LDA #$20 ; never executed: there is only one enemy. Pause before the next one
        lda #$20
        ; b0:5368 STA door_timer
        sta a:door_timer
        ; b0:536B BRA b0_loc_537A
        bra b0_loc_537A
b0_loc_536D:
        ; b0:536D DEC door_timer
        dec a:door_timer
        ; b0:5370 BRA b0_loc_537A
        bra b0_loc_537A
b0_loc_5372:
        ; b0:5372 INC door_step
        inc a:door_step
        ; b0:5375 LDA #$80 ; keep the door open for $80 frames
        lda #$80
        ; b0:5377 STA door_timer
        sta a:door_timer
b0_loc_537A:
        ; b0:537A RTS
        rts

; Step 2: wait, then ask for the closing animation.
door_step_close:
        ; b0:537B DEC door_timer
        dec a:door_timer
        ; b0:537E BNE b0_loc_538E ; $80 frames, see $5375
        bne b0_loc_538E
        ; b0:5380 LDA #$40 ; b6 = close, low bits = door number
        lda #$40
        ; b0:5382 LDB <mission
        ldx z:mission
        stx z:rB
        ; b0:5384 BEQ b0_loc_5388
        beq b0_loc_5388
        ; b0:5386 ORA #$01 ; door of mission 2
        ora #$01
b0_loc_5388:
        ; b0:5388 STA door_request
        sta a:door_request
        ; b0:538B INC door_step
        inc a:door_step
b0_loc_538E:
        ; b0:538E RTS
        rts

; Step 3: wait for the end of the closing animation.
door_step_wait_closed:
        ; b0:538F LDA door_is_open
        lda a:door_is_open
        ; b0:5392 BITA #$01 ; still open
        bit #$01
        ; b0:5394 BNE b0_loc_539E ; wait
        bne b0_loc_539E
        ; b0:5396 LDA #$FF ; $FF frames for step 4
        lda #$FF
        ; b0:5398 STA door_timer
        sta a:door_timer
        ; b0:539B INC door_step
        inc a:door_step
b0_loc_539E:
        ; b0:539E RTS
        rts

; Step 4: draw the closed door for $FF more frames, then mark it as finished.
door_step_end:
        ; b0:539F DEC door_timer
        dec a:door_timer
        ; b0:53A2 BNE b0_loc_53AF ; not over yet
        bne b0_loc_53AF
        ; b0:53A4 CLR door_step
        stz a:door_step
        clc
        ; b0:53A7 LDA door_flags ; b0 = finished, door_spawn_run does nothing from now on
        lda a:door_flags
        ; b0:53AA ORA #$01
        ora #$01
        ; b0:53AC STA door_flags
        sta a:door_flags
b0_loc_53AF:
        ; b0:53AF RTS
        rts

; Set the gate up when its wave begins; in missions 0-2 also run the entrance of the boss.
gate_boss_run:
        ; b0:54DB LDA gate_boss_flags
        lda a:gate_boss_flags
        ; b0:54DE BMI b0_loc_54FA ; set up already
        bmi b0_loc_54FA
        ; b0:54E0 LDD spawn_mission
        ldx a:spawn_mission+1
        stx z:rB
        lda a:spawn_mission
        ; b0:54E3 CMPD #$0301 ; the waves with a gate; 3/2 does not exist
        cmp #$03
        bne L83_
        ldx z:rB
        cpx #$01
L83_:
        ; b0:54E7 BEQ b0_loc_54F7
        beq b0_loc_54F7
        ; b0:54E9 CMPD #$0204 ; second part of mission 2
        cmp #$02
        bne L84_
        ldx z:rB
        cpx #$04
L84_:
        ; b0:54ED BEQ b0_loc_54F7
        beq b0_loc_54F7
        ; b0:54EF CMPD #$0302
        cmp #$03
        bne L85_
        ldx z:rB
        cpx #$02
L85_:
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b0:54F3 BEQ b0_loc_54F7
        beq b0_loc_54F7
        ; b0:54F5 BRA b0_loc_5509
        bra b0_loc_5509
b0_loc_54F7:
        ; b0:54F7 JSR gate_init ; first frame of the wave
        jsr gate_init
b0_loc_54FA:
        ; b0:54FA LDA <mission
        lda z:mission
        ; b0:54FC CMPA #$03 ; mission 3: the enemy code itself asks for the gate (b1:4949, b1:56B4)
        cmp #$03
        rol a
        eor #1
        ror a
        ; b0:54FE BCC b0_loc_5509
        bcc b0_loc_5509
        ; b0:5500 JSR gate_boss_trigger ; open the gate at the right moment
        jsr gate_boss_trigger
        ; b0:5503 JSR gate_boss_step_run ; let the boss out, close the gate
        jsr gate_boss_step_run
        ; b0:5506 JSR gate_animate ; gate_animate runs a second time in this frame from gate_run, so this gate opens in 32 frames instead of 64
        jsr gate_animate
b0_loc_5509:
        ; b0:5509 RTS
        rts

; Reset the gate variables and select the gate record by spawn_mission.
gate_init:
        ; b0:550A CLR gate_flags
        stz a:gate_flags
        ; b0:550D CLR gate_timer
        stz a:gate_timer
        ; b0:5510 CLR gate_frame
        stz a:gate_frame
        ; b0:5513 CLR gate_boss_step
        stz a:gate_boss_step
        ; b0:5516 LDX #gate_tbl ; gate_index_tbl gives the entry of gate_tbl
        ldx #<(gate_tbl)
        stx z:rX
        ldx #>(gate_tbl)
        stx z:rX+1
        ; b0:5519 LDB spawn_mission
        ldx a:spawn_mission
        stx z:rB
        ; b0:551C LDY #gate_index_tbl
        ldx #<(gate_index_tbl)
        stx z:rY
        ldx #>(gate_index_tbl)
        stx z:rY+1
        ; b0:5520 LDB B,Y
        ldy z:rB
        lda (rY),y
        sta z:rB
        ; b0:5522 LSLB
        asl z:rB
        ; b0:5523 LDX B,X
        ldy z:rB
        lda (rX),y
        sta z:rT
        iny
        lda (rX),y
        sta z:rX
        lda z:rT
        sta z:rX+1
        ; b0:5525 STX gate_rec ; gate_a or gate_b
        ldx z:rX
        stx a:gate_rec+1
        ldx z:rX+1
        stx a:gate_rec
        ; b0:5528 LDB spawn_mission ; mission 2 only
        ldx a:spawn_mission
        stx z:rB
        ; b0:552B CMPB #$02
        ldx z:rB
        cpx #$02
        ; b0:552D BNE b0_loc_5532 ; the boss of mission 3 was counted by boss_spawn (b0:64E0)
        bne b0_loc_5532
        ; b0:552F INC enemy_count ; the boss behind the gate counts as an enemy from now on
        inc a:enemy_count
b0_loc_5532:
        ; b0:5532 LDA #$80 ; b7 = set up
        lda #$80
        ; b0:5534 STA gate_boss_flags
        sta a:gate_boss_flags
        ; b0:5537 RTS
        rts

; Once: when the view has passed X = $1300 in mission 2 and at most 7 enemies are left, start song 3 and open the gate.
gate_boss_trigger:
        ; b0:553E LDA gate_boss_flags
        lda a:gate_boss_flags
        ; b0:5541 BITA #$40 ; b6 = done
        bit #$40
        ; b0:5543 BNE b0_loc_5572 ; done before
        bne b0_loc_5572
        ; b0:5545 LDA <mission
        lda z:mission
        ; b0:5547 CMPA #$02
        cmp #$02
        ; b0:5549 BNE b0_loc_5564 ; other missions: only mark it as done
        bne b0_loc_5564
        ; b0:554B LDD #$1300
        stz z:rB
        lda #$13
        ; b0:554E CMPD <cam_x
        cmp z:cam_x
        bne L86_
        ldx z:rB
        cpx z:cam_x+1
L86_:
        rol a
        eor #1
        ror a
        ; b0:5551 BCC b0_loc_5572 ; not there yet
        bcc b0_loc_5572
        ; b0:5553 LDA enemy_count
        lda a:enemy_count
        ; b0:5556 CMPA #$07
        cmp #$07
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b0:5558 BHI b0_loc_5572 ; too many enemies: wait
        beq L87_
        bcc b0_loc_5572
L87_:
        ; b0:555A LDA #$03 ; song 3, as for the boss of mission 0 at $64DA
        lda #$03
        ; b0:555C JSR sound_play
        jsr sound_play
        ; b0:555F LDA #$80 ; b7 = please move the gate
        lda #$80
        ; b0:5561 STA gate_flags
        sta a:gate_flags
b0_loc_5564:
        ; b0:5564 CLR gate_timer ; also ends a running count
        stz a:gate_timer
        ; b0:5567 CLR gate_boss_step
        stz a:gate_boss_step
        clc
        ; b0:556A LDA gate_boss_flags
        lda a:gate_boss_flags
        ; b0:556D ORA #$40 ; b6 = entrance started
        ora #$40
        ; b0:556F STA gate_boss_flags
        sta a:gate_boss_flags
b0_loc_5572:
        ; b0:5572 RTS
        rts

; Run the current step of the boss entrance.
gate_boss_step_run:
        ; b0:5573 LDA gate_boss_flags
        lda a:gate_boss_flags
        ; b0:5576 BPL b0_loc_5581 ; gate not set up
        bpl b0_loc_5581
        ; b0:5578 LDA gate_boss_step
        lda a:gate_boss_step
        ; b0:557B LSLA
        asl a
        ; b0:557C LDX #gate_boss_tbl ; create, close, wait for the end
        ldx #<(gate_boss_tbl)
        stx z:rX
        ldx #>(gate_boss_tbl)
        stx z:rX+1
        ; b0:557F JSR [A,X]
        tax
        jsr JT_b0_557F
b0_loc_5581:
        ; b0:5581 RTS
        rts

; Step 0: when the gate is open create the boss.
gate_boss_enter:
        ; b0:5588 LDA gate_flags
        lda a:gate_flags
        ; b0:558B BITA #$01 ; b0 = open
        bit #$01
        ; b0:558D BEQ b0_loc_559A ; still closed or moving
        beq b0_loc_559A
        ; b0:558F JSR boss_create
        jsr boss_create
        ; b0:5592 BCC b0_loc_559A ; ninth record in use: next frame again
        bcc b0_loc_559A
        ; b0:5594 INC gate_boss_step ; he is out: next step
        inc a:gate_boss_step
        ; b0:5597 CLR gate_timer
        stz a:gate_timer
        clc
b0_loc_559A:
        ; b0:559A RTS
        rts

; Step 1: after $80 frames move the gate again (close it).
gate_boss_wait:
        ; b0:559B INC gate_timer
        inc a:gate_timer
        ; b0:559E LDA gate_timer
        lda a:gate_timer
        ; b0:55A1 CMPA #$80 ; 128 frames for the boss to come out
        cmp #$80
        ; b0:55A3 BCS b0_loc_55B0
        bcc b0_loc_55B0
        ; b0:55A5 LDA gate_flags
        lda a:gate_flags
        ; b0:55A8 ORA #$80 ; b7 = please move the gate
        ora #$80
        ; b0:55AA STA gate_flags
        sta a:gate_flags
        ; b0:55AD INC gate_boss_step ; wait for the closing
        inc a:gate_boss_step
b0_loc_55B0:
        ; b0:55B0 RTS
        rol a
        eor #1
        ror a
        rts

; Step 2: when the gate is closed mark the entrance as finished. The step number stays 2.
gate_boss_end:
        ; b0:55B1 LDA gate_flags
        lda a:gate_flags
        ; b0:55B4 BITA #$01 ; still open
        bit #$01
        ; b0:55B6 BNE b0_loc_55C0 ; wait
        bne b0_loc_55C0
        ; b0:55B8 LDA gate_boss_flags
        lda a:gate_boss_flags
        ; b0:55BB ORA #$01 ; b0 = finished; no code reads it
        ora #$01
        ; b0:55BD STA gate_boss_flags
        sta a:gate_boss_flags
b0_loc_55C0:
        ; b0:55C0 RTS
        rts

; Create the boss of mission 2 from gate_boss_pos in the ninth enemy record. Out: carry set = created, clear = the record is in use.
boss_create:
        ; b0:55C1 PSHS Y,X
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ; b0:55C3 LDX #enemy9
        ldx #<(enemy9)
        stx z:rX
        ldx #>(enemy9)
        stx z:rX+1
        ; b0:55C6 TST ,X ; b7 = record in use
        lda (rX)
        ; b0:55C8 BPL b0_loc_55CE ; record is free
        bpl b0_loc_55CE
        ; b0:55CA ANDCC #$FE ; never executed: the record is always free here
        clc
        ; b0:55CC BRA b0_loc_560B
        jmp b0_loc_560B
b0_loc_55CE:
        ; b0:55CE LDY #gate_boss_pos
        ldx #<(gate_boss_pos)
        stx z:rY
        ldx #>(gate_boss_pos)
        stx z:rY+1
        ; b0:55D2 JSR object_reset ; clears hold, carried item and counters
        jsr object_reset
        ; b0:55D5 CLR <$45,X
        ldy #69
        cla
        sta (rX),y
        ; b0:55D8 LDA #$C1 ; active, in play, motion mode 1
        lda #$C1
        ; b0:55DA STA ,X
        sta (rX)
        ; b0:55DC LDA #$57
        lda #$57
        ; b0:55DE STA <$1B,X ; state $17, b6 set
        ldy #27
        sta (rX),y
        ; b0:55E1 LDA ,Y+ ; type 7
        lda (rY)
        inc z:rY
        bne L88_
        inc z:rY+1
L88_:
        ; b0:55E3 STA <<1,X
        ldy #1
        sta (rX),y
        ; b0:55E5 JSR type_to_index ; no change for type 7
        jsr type_to_index
        ; b0:55E8 SUBA #$02 ; +$17 = type - 2 = 5
        sec
        sbc #$02
        ; b0:55EA STA <$17,X
        ldy #23
        sta (rX),y
        ; b0:55ED LDD ,Y++ ; position X, Y, Z
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        inc z:rY
        bne L89_
        inc z:rY+1
L89_:
        inc z:rY
        bne L90_
        inc z:rY+1
L90_:
        ; b0:55EF STD <<4,X
        ldy #4
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b0:55F1 LDD ,Y++
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        inc z:rY
        bne L91_
        inc z:rY+1
L91_:
        inc z:rY
        bne L92_
        inc z:rY+1
L92_:
        ; b0:55F3 STD <<6,X
        ldy #6
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b0:55F5 LDD ,Y++
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        inc z:rY
        bne L93_
        inc z:rY+1
L93_:
        inc z:rY
        bne L94_
        inc z:rY+1
L94_:
        ; b0:55F7 STD <<8,X
        ldy #8
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b0:55F9 LDA <<1,X ; energy by type, mission and difficulty
        ldy #1
        lda (rX),y
        ; b0:55FB JSR enemy_energy
        jsr enemy_energy
        ; b0:55FE STB <$1F,X ; energy
        lda z:rB
        ldy #31
        sta (rX),y
        ; b0:5601 LDA <$17,X
        ldy #23
        lda (rX),y
        ; b0:5604 ORA #$80 ; b7 of +$17 = boss: his end finishes the mission
        ora #$80
        ; b0:5606 STA <$17,X
        ldy #23
        sta (rX),y
        ; b0:5609 ORCC #$01 ; created
        sec
b0_loc_560B:
        ; b0:560B PULS X,Y,PC
        plx
        stx z:rX+1
        plx
        stx z:rX
        plx
        stx z:rY+1
        plx
        stx z:rY
        rts

; Start and run the gate animation, once per frame (twice in mission 2). gate_flags: b7 = start request, b6 = running, b0 = open.
gate_animate:
        ; b0:5614 LDA gate_flags
        lda a:gate_flags
        ; b0:5617 BITA #$40 ; running
        bit #$40
        ; b0:5619 BNE b0_loc_562F ; go on with it
        bne b0_loc_562F
        ; b0:561B BITA #$80 ; no request
        bit #$80
        ; b0:561D BEQ b0_loc_5632 ; gate stands still
        beq b0_loc_5632
        ; b0:561F LDA gate_flags
        lda a:gate_flags
        ; b0:5622 ORA #$40 ; b6 = running
        ora #$40
        ; b0:5624 STA gate_flags
        sta a:gate_flags
        ; b0:5627 JSR gate_anim_reset ; first frame, first tick
        jsr gate_anim_reset
        ; b0:562A JSR gate_in_view
        jsr gate_in_view
        ; b0:562D BCC b0_loc_5632 ; out of the picture: the first tick is skipped, the later ones are not
        bcc b0_loc_5632
b0_loc_562F:
        ; b0:562F JSR gate_anim_step
        jsr gate_anim_step
b0_loc_5632:
        ; b0:5632 RTS
        rts

; Test the view. Out: carry set = the gate is inside it, X = gate record.
gate_in_view:
        ; b0:5633 LDX gate_rec
        ldx a:gate_rec+1
        stx z:rX
        ldx a:gate_rec
        stx z:rX+1
        ; b0:5636 LDD <cam_x
        ldx z:cam_x+1
        stx z:rB
        lda z:cam_x
        ; b0:5638 CMPD <<4,X ; right edge is left of the view
        ldy #4
        cmp (rX),y
        bne L95_
        tax
        lda z:rB
        iny
        cmp (rX),y
        sax
L95_:
        ; b0:563B BCC b0_loc_5649
        bcs b0_loc_5649
        ; b0:563D ADDD #$0100 ; right edge of the view, 256 pixels
        tax
        clc
        lda z:rB
        adc #$00
        sta z:rB
        txa
        adc #$01
        ; b0:5640 CMPD ,X
        cmp (rX)
        bne L96_
        tax
        lda z:rB
        ldy #1
        cmp (rX),y
        sax
L96_:
        ; b0:5643 BCS b0_loc_5649 ; left edge is right of the view
        bcc b0_loc_5649
        ; b0:5645 ORCC #$01 ; visible
        sec
        ; b0:5647 BRA b0_loc_564B
        bra b0_loc_564B
b0_loc_5649:
        ; b0:5649 ANDCC #$FE
        clc
b0_loc_564B:
        ; b0:564B RTS
        rts

; Reset the animation counters.
gate_anim_reset:
        ; b0:564C CLR gate_frame
        stz a:gate_frame
        ; b0:564F CLR gate_timer
        stz a:gate_timer
        ; b0:5652 RTS
        rts

; One tick of the animation: next frame after +6 ticks; after +7 frames toggle b0 (open/closed) and drop the other flags.
gate_anim_step:
        ; b0:5653 INC gate_timer
        inc a:gate_timer
        ; b0:5656 LDA gate_timer
        lda a:gate_timer
        ; b0:5659 LDX gate_rec
        ldx a:gate_rec+1
        stx z:rX
        ldx a:gate_rec
        stx z:rX+1
        ; b0:565C CMPA <<6,X ; ticks per frame
        ldy #6
        cmp (rX),y
        rol a
        eor #1
        ror a
        ; b0:565E BCS b0_loc_567A ; frame stays
        bcs b0_loc_567A
        ; b0:5660 CLR gate_timer
        stz a:gate_timer
        ; b0:5663 INC gate_frame ; next frame
        inc a:gate_frame
        ; b0:5666 LDA gate_frame
        lda a:gate_frame
        ; b0:5669 CMPA <<7,X ; number of frames
        ldy #7
        cmp (rX),y
        rol a
        eor #1
        ror a
        ; b0:566B BCS b0_loc_567A ; more frames to come
        bcs b0_loc_567A
        ; b0:566D LDA gate_flags ; last frame shown: the gate has changed its state
        lda a:gate_flags
        ; b0:5670 EORA #$01 ; closed to open or back
        eor #$01
        ; b0:5672 ANDA #$01 ; clears b7 and b6: ready for the next request
        and #$01
        ; b0:5674 STA gate_flags
        sta a:gate_flags
        ; b0:5677 CLR gate_frame ; the last frame of one direction is the first of the other
        stz a:gate_frame
        clc
b0_loc_567A:
        ; b0:567A RTS
        rts

; Every 4 frames write the tiles of the current gate frame into the background map, while the gate is visible.
gate_draw:
        ; b0:567B LEAS <<-$0F,S ; 1,S tile pointer, 3,S cell pointer, 5,S counter, 6,S tiles, 7,S left X, 9,S bottom Y, $0B,S X, $0D,S Y
        tay
        tsx
        txa
        sec
        sbc #15
        tax
        txs
        tya
        ; b0:567D LDA <frame_count
        lda z:frame_count
        ; b0:567F ANDA #$03 ; every fourth frame
        and #$03
        ; b0:5681 BNE b0_loc_56E9
        beq *+5
        jmp b0_loc_56E9
        ; b0:5683 JSR gate_in_view
        jsr gate_in_view
        ; b0:5686 BCC b0_loc_56E9 ; not visible
        bcs *+5
        jmp b0_loc_56E9
        ; b0:5688 LDX gate_rec
        ldx a:gate_rec+1
        stx z:rX
        ldx a:gate_rec
        stx z:rX+1
        ; b0:568B LDA gate_frame ; 0 when the gate stands still
        lda a:gate_frame
        ; b0:568E LDB gate_flags
        ldx a:gate_flags
        stx z:rB
        ; b0:5691 BITB #$01
        tax
        lda z:rB
        and #$01
        sax
        ; b0:5693 BEQ b0_loc_5698 ; closed or opening: frames in order
        beq b0_loc_5698
        ; b0:5695 COMA  ; open: number of frames - 1 - frame, so it stays on the last frame and closes backwards
        eor #$FF
        ; b0:5696 ADDA <<7,X
        clc
        ldy #7
        adc (rX),y
b0_loc_5698:
        ; b0:5698 STA ,S ; frame number to show
        tsx
        sta a:$2101+0,x
        ; b0:569A LSLA
        asl a
        ; b0:569B ADDA #$0B ; frame pointers start at +$0B
        clc
        adc #$0B
        ; b0:569D LDY A,X
        tay
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; b0:56A0 STY <<1,S ; tiles of the frame
        tsx
        lda z:rY
        sta a:$2101+2,x
        lda z:rY+1
        sta a:$2101+1,x
        ; b0:56A3 LDY <<9,X ; cell offsets
        ldy #9
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; b0:56A6 STY <<3,S
        tsx
        lda z:rY
        sta a:$2101+4,x
        lda z:rY+1
        sta a:$2101+3,x
        ; b0:56A9 CLR <<5,S
        tsx
        stz a:$2101+5,x
        ; b0:56AB LDA <<8,X ; tiles per frame
        ldy #8
        lda (rX),y
        ; b0:56AD STA <<6,S
        tsx
        sta a:$2101+6,x
        ; b0:56AF LDD ,X ; left X and bottom Y
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b0:56B1 STD <<7,S
        tsx
        sta a:$2101+7,x
        ldy z:rB
        say
        sta a:$2101+8,x
        say
        ; b0:56B3 LDD <<2,X
        ldy #3
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b0:56B5 STD <<9,S
        tsx
        sta a:$2101+9,x
        ldy z:rB
        say
        sta a:$2101+10,x
        say
b0_loc_56B7:
        ; b0:56B7 LDX <<3,S ; loop over the tiles
        tsx
        ldy a:$2101+4,x
        sty z:rX
        ldy a:$2101+3,x
        sty z:rX+1
        ; b0:56B9 CLRA
        cla
        ; b0:56BA LDB ,X
        tax
        lda (rX)
        sta z:rB
        sax
        ; b0:56BC ANDB #$F0 ; high nibble = X offset in tiles of 16 pixels
        tax
        lda z:rB
        and #$F0
        sta z:rB
        sax
        ; b0:56BE ADDD <<7,S ; plus left edge
        tsx
        tay
        clc
        lda z:rB
        adc a:$2101+8,x
        sta z:rB
        tya
        adc a:$2101+7,x
        ; b0:56C0 STD <<$0B,S
        tsx
        sta a:$2101+11,x
        ldy z:rB
        say
        sta a:$2101+12,x
        say
        ; b0:56C2 CLRA
        cla
        ; b0:56C3 LDB ,X+ ; low nibble = Y offset
        tax
        lda (rX)
        sta z:rB
        sax
        inc z:rX
        bne L97_
        inc z:rX+1
L97_:
        ; b0:56C5 LSLB
        asl z:rB
        ; b0:56C6 LSLB
        asl z:rB
        ; b0:56C7 LSLB
        asl z:rB
        ; b0:56C8 LSLB
        asl z:rB
        ; b0:56C9 ADDD <<9,S ; times 16 plus bottom edge
        tsx
        tay
        clc
        lda z:rB
        adc a:$2101+10,x
        sta z:rB
        tya
        adc a:$2101+9,x
        ; b0:56CB STD <<$0D,S
        tsx
        sta a:$2101+13,x
        ldy z:rB
        say
        sta a:$2101+14,x
        say
        ; b0:56CD STX <<3,S ; next cell
        tsx
        tay
        lda z:rX
        sta a:$2101+4,x
        lda z:rX+1
        sta a:$2101+3,x
        tya
        ; b0:56CF LDX <<$0B,S
        tsx
        ldy a:$2101+12,x
        sty z:rX
        ldy a:$2101+11,x
        sty z:rX+1
        ; b0:56D1 LDY <<$0D,S
        tsx
        ldy a:$2101+14,x
        sty z:rY
        ldy a:$2101+13,x
        sty z:rY+1
        ; b0:56D4 JSR far_bg_vram_address ; world position to background map address
        jsr bg_vram_address
        ; b0:56D7 TFR D,Y
        ldx z:rB
        stx z:rY
        sta z:rY+1
        ; b0:56D9 LDX <<1,S
        tsx
        ldy a:$2101+2,x
        sty z:rX
        ldy a:$2101+1,x
        sty z:rX+1
        ; b0:56DB LDD ,X++ ; next tile of the frame
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        inc z:rX
        bne L98_
        inc z:rX+1
L98_:
        inc z:rX
        bne L99_
        inc z:rX+1
L99_:
        ; b0:56DD STX <<1,S
        tsx
        tay
        lda z:rX
        sta a:$2101+2,x
        lda z:rX+1
        sta a:$2101+1,x
        tya
        ; b0:56DF STD ,Y ; put the tile into the map
        jsr bg_putY
        ; b0:56E1 INC <<5,S
        tsx
        inc a:$2101+5,x
        ; b0:56E3 LDA <<5,S
        tsx
        lda a:$2101+5,x
        ; b0:56E5 CMPA <<6,S ; all tiles
        tsx
        cmp a:$2101+6,x
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b0:56E7 BNE b0_loc_56B7
        beq *+5
        jmp b0_loc_56B7
b0_loc_56E9:
        ; b0:56E9 LEAS <<$0F,S
        php
        ply
        sty z:rT
        tay
        tsx
        txa
        clc
        adc #15
        tax
        txs
        tya
        ldy z:rT
        phy
        plp
        ; b0:56EB RTS
        rts

; Mission 0: break wall 1 as soon as a player stands within 40 pixels of it in x. In: tmp0 = wall number.
wall_event_m0:
        ; b0:58EA LDY #wall1_enemy_pos ; x of the wall enemy: $02E8
        ldx #<(wall1_enemy_pos)
        stx z:rY
        ldx #>(wall1_enemy_pos)
        stx z:rY+1
        ; b0:58EE LDX #player1 ; player 1 first
        ldx #<(player1)
        stx z:rX
        ldx #>(player1)
        stx z:rX+1
        ; b0:58F1 JSR wall_player_near
        jsr wall_player_near
        ; b0:58F4 BCC b0_loc_58FB ; player 1 is not there, or no free enemy record
        bcc b0_loc_58FB
        ; b0:58F6 JSR wall_break_start
        jsr wall_break_start
        ; b0:58F9 BRA b0_loc_5906 ; one player is enough
        bra b0_loc_5906
b0_loc_58FB:
        ; b0:58FB LDX #player2
        ldx #<(player2)
        stx z:rX
        ldx #>(player2)
        stx z:rX+1
        ; b0:58FE JSR wall_player_near
        jsr wall_player_near
        ; b0:5901 BCC b0_loc_5906 ; player 2 neither
        bcc b0_loc_5906
        ; b0:5903 JSR wall_break_start
        jsr wall_break_start
b0_loc_5906:
        ; b0:5906 RTS
        rts

; In: X player, Y position (x, y, z). Out: carry set = closer than 40 pixels in x and an enemy record is free, tmp1 = that record. X, Y kept.
; Neither the depth nor the state of the player is looked at.
wall_player_near:
        ; b0:5907 PSHS X
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ; b0:5909 LDD <<4,X
        ldy #5
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b0:590B SUBD ,Y ; distance in x
        tax
        sec
        lda z:rB
        ldy #1
        sbc (rY),y
        sta z:rB
        txa
        dey
        sbc (rY),y
        tax
        ; b0:590D BPL b0_loc_5914
        bpl b0_loc_5914
        ; b0:590F COMA  ; absolute value
        eor #$FF
        ; b0:5910 COMB
        tax
        lda z:rB
        eor #$FF
        sta z:rB
        sax
        ; b0:5911 ADDD #$0001
        tax
        clc
        lda z:rB
        adc #$01
        sta z:rB
        txa
        adc #$00
b0_loc_5914:
        ; b0:5914 CMPD #$0028 ; 40 pixels
        cmp #$00
        bne L102_
        ldx z:rB
        cpx #$28
L102_:
        ; b0:5918 BCC b0_loc_5931 ; too far away
        bcs b0_loc_5931
        ; b0:591A LDX #enemies ; look for a record for the enemy
        ldx #<(enemies)
        stx z:rX
        ldx #>(enemies)
        stx z:rX+1
b0_loc_591D:
        ; b0:591D TST ,X ; b7 = record in use
        lda (rX)
        ; b0:591F BPL b0_loc_592B
        bpl b0_loc_592B
        ; b0:5921 LEAX <$55,X
        tay
        clc
        lda z:rX
        adc #85
        sta z:rX
        bcc L103_
        inc z:rX+1
L103_:
        tya
        ; b0:5924 CMPX #$0706 ; records 0-7, the ninth is kept for the boss
        ldx z:rX+1
        cpx #$07
        bne L104_
        ldx z:rX
        cpx #$06
L104_:
        ; b0:5927 BNE b0_loc_591D ; try the next one
        bne b0_loc_591D
        ; b0:5929 BRA b0_loc_5931 ; all 8 records in use: no break in this pass. Not reached in play, mission 0 never has 8 enemies
        bra b0_loc_5931
b0_loc_592B:
        ; b0:592B STX <tmp1 ; result: the free record
        ldx z:rX
        stx z:tmp1+1
        ldx z:rX+1
        stx z:tmp1
        ; b0:592D ORCC #$01
        sec
        ; b0:592F BRA b0_loc_5933 ; X is restored, so the record is passed in tmp1
        bra b0_loc_5933
b0_loc_5931:
        ; b0:5931 ANDCC #$FE ; carry clear: do not start
        clc
b0_loc_5933:
        ; b0:5933 PULS X,PC
        plx
        stx z:rX+1
        plx
        stx z:rX
        rts

; Request the break of wall tmp0 (0 or 1) and create the enemy behind it in the record tmp1. In: Y is replaced. X, Y kept.
wall_break_start:
        ; b0:5935 PSHS Y,X
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ; b0:5937 LDX #wall_break_req ; tmp0 also selects the slot
        ldx #<(wall_break_req)
        stx z:rX
        ldx #>(wall_break_req)
        stx z:rX+1
        ; b0:593A LDA <tmp0
        lda z:tmp0
        ; b0:593C LEAX A,X ; request slot = wall number
        sta z:rT
        clx
        tay
        bpl L105_
        dex
L105_:
        clc
        adc z:rX
        sta z:rX
        txa
        adc z:rX+1
        sta z:rX+1
        lda z:rT
        ; b0:593E ANDA #$01 ; the number goes into the low bits
        and #$01
        ; b0:5940 ORA #$80 ; b7 = request; b5:5880 creates the breaking wall from it
        ora #$80
        ; b0:5942 STA ,X
        sta (rX)
        ; b0:5944 LDX #wall_rec1
        ldx #<(wall_rec1)
        stx z:rX
        ldx #>(wall_rec1)
        stx z:rX+1
        ; b0:5947 LDY #wall_rec_init1
        ldx #<(wall_rec_init1)
        stx z:rY
        ldx #>(wall_rec_init1)
        stx z:rY+1
        ; b0:594B LDA <tmp0
        lda z:tmp0
        ; b0:594D BEQ b0_loc_5956 ; wall 0
        beq b0_loc_5956
        ; b0:594F LDX #wall_rec2 ; wall 1
        ldx #<(wall_rec2)
        stx z:rX
        ldx #>(wall_rec2)
        stx z:rX+1
        ; b0:5952 LDY #wall_rec_init2
        ldx #<(wall_rec_init2)
        stx z:rY
        ldx #>(wall_rec_init2)
        stx z:rY+1
b0_loc_5956:
        ; b0:5956 LDA ,X ; b7 = the enemy exists already
        lda (rX)
        ; b0:5958 BMI b0_loc_5964 ; do not create it twice
        bmi b0_loc_5964
        ; b0:595A PSHS Y,X
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ; b0:595C LDY <<2,Y ; start position from the ROM record
        ldy #2
        lda (rY),y
        sta z:rT
        iny
        lda (rY),y
        sta z:rY
        lda z:rT
        sta z:rY+1
        ; b0:595F JSR wall_enemy_create
        jsr wall_enemy_create
        ; b0:5962 PULS X,Y
        plx
        stx z:rX+1
        plx
        stx z:rX
        plx
        stx z:rY+1
        plx
        stx z:rY
b0_loc_5964:
        ; b0:5964 LDA #$80 ; mark the enemy as created
        lda #$80
        ; b0:5966 STA ,X
        sta (rX)
        ; b0:5968 CLR <<1,X
        ldy #1
        cla
        sta (rX),y
        ; b0:596A LDA ,Y
        lda (rY)
        ; b0:596C STA <<2,X ; the other fields are only written, nobody reads them
        ldy #2
        sta (rX),y
        ; b0:596E LDA <<1,Y
        ldy #1
        lda (rY),y
        ; b0:5970 STA <<3,X
        ldy #3
        sta (rX),y
        ; b0:5972 CMPA #$01
        cmp #$01
        ; b0:5974 BLS b0_loc_597C ; always taken, the count is 1 in both records
        bcc b0_loc_597C
        beq b0_loc_597C
        ; b0:5976 LDA ,X
        lda (rX)
        ; b0:5978 ORA #$20 ; more than one enemy: b5. Not reached with the data of the ROM
        ora #$20
        ; b0:597A STA ,X
        sta (rX)
b0_loc_597C:
        ; b0:597C LDY <<2,Y ; position for a further enemy
        ldy #2
        lda (rY),y
        sta z:rT
        iny
        lda (rY),y
        sta z:rY
        lda z:rT
        sta z:rY+1
        ; b0:597F STY <<4,X
        lda z:rY+1
        ldy #4
        sta (rX),y
        lda z:rY
        iny
        sta (rX),y
        ; b0:5982 PULS X,Y,PC
        plx
        stx z:rX+1
        plx
        stx z:rX
        plx
        stx z:rY+1
        plx
        stx z:rY
        rol a
        eor #1
        ror a
        rts

; Create the enemy that comes through a wall. In: Y start position (x, y, z), tmp1 enemy record. Out: X = record. enemy_count is not changed (b0:588F did it).
wall_enemy_create:
        ; b0:599E LDX <tmp1 ; X = the free record
        ldx z:tmp1+1
        stx z:rX
        ldx z:tmp1
        stx z:rX+1
        ; b0:59A0 LDA #$C1 ; active, in play, motion mode 1
        lda #$C1
        ; b0:59A2 STA ,X
        sta (rX)
        ; b0:59A4 LDA #$04 ; mission 0: type 4
        lda #$04
        ; b0:59A6 LDB <mission
        ldx z:mission
        stx z:rB
        ; b0:59A8 BEQ b0_loc_59AC
        beq b0_loc_59AC
        ; b0:59AA LDA #$07 ; mission 3: type 7
        lda #$07
b0_loc_59AC:
        ; b0:59AC STA <<1,X
        ldy #1
        sta (rX),y
        ; b0:59AE SUBA #$02 ; +$17 = type index
        sec
        sbc #$02
        ; b0:59B0 STA <$17,X ; +$17 = index of the type, here type - 2
        ldy #23
        sta (rX),y
        ; b0:59B3 LDA #$17 ; state $17: poses $20/$21 in turn for 32 calls, then idle (b1:5061)
        lda #$17
        ; b0:59B5 STA <$1B,X
        ldy #27
        sta (rX),y
        ; b0:59B8 LDA #$00 ; looks to the right
        lda #$00
        ; b0:59BA STA <<3,X
        ldy #3
        sta (rX),y
        ; b0:59BC LDD ,Y++ ; x
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        inc z:rY
        bne L106_
        inc z:rY+1
L106_:
        inc z:rY
        bne L107_
        inc z:rY+1
L107_:
        ; b0:59BE STD <<4,X
        ldy #4
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b0:59C0 LDD ,Y++ ; depth
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        inc z:rY
        bne L108_
        inc z:rY+1
L108_:
        inc z:rY
        bne L109_
        inc z:rY+1
L109_:
        ; b0:59C2 STD <<6,X
        ldy #6
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b0:59C4 LDD ,Y++ ; height
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        inc z:rY
        bne L110_
        inc z:rY+1
L110_:
        inc z:rY
        bne L111_
        inc z:rY+1
L111_:
        ; b0:59C6 STD <<8,X
        ldy #8
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b0:59C8 CLR <<$0A,X ; fractions of the position
        ldy #10
        cla
        sta (rX),y
        ; b0:59CA CLR <<$0B,X
        ldy #11
        cla
        sta (rX),y
        ; b0:59CC CLR <<$0C,X
        ldy #12
        cla
        sta (rX),y
        ; b0:59CE LDA <<1,X
        ldy #1
        lda (rX),y
        ; b0:59D0 JSR enemy_energy ; B = energy for this type and mission
        jsr enemy_energy
        ; b0:59D3 STB <$1F,X ; energy
        lda z:rB
        ldy #31
        sta (rX),y
        ; b0:59D6 JSR object_reset
        jsr object_reset
        ; b0:59D9 CLR <$45,X ; not camera relative
        ldy #69
        cla
        sta (rX),y
        clc
        ; b0:59DC RTS
        rts

; First chosen wall: count its delay down, then create the enemy behind it and request the break.
wall_start_1:
        ; b0:5A91 LDA wall_delay1
        lda a:wall_delay1
        ; b0:5A94 BNE b0_loc_5AB7 ; still waiting
        bne b0_loc_5AB7
        ; b0:5A96 JSR enemy_find_free
        jsr enemy_find_free
        ; b0:5A99 BCC b0_loc_5ABA ; no free record: try again in the next pass
        bcc b0_loc_5ABA
        ; b0:5A9B STX <tmp1
        ldx z:rX
        stx z:tmp1+1
        ldx z:rX+1
        stx z:tmp1
        ; b0:5A9D LDY #wall_enemy_pos_tbl
        ldx #<(wall_enemy_pos_tbl)
        stx z:rY
        ldx #>(wall_enemy_pos_tbl)
        stx z:rY+1
        ; b0:5AA1 LDA wall_break_req
        lda a:wall_break_req
        ; b0:5AA4 ANDA #$07 ; wall number
        and #$07
        ; b0:5AA6 LSLA
        asl a
        ; b0:5AA7 LDY A,Y ; Y = position of the enemy behind this wall
        tay
        lda (rY),y
        sta z:rT
        iny
        lda (rY),y
        sta z:rY
        lda z:rT
        sta z:rY+1
        ; b0:5AAA JSR wall_enemy_create
        jsr wall_enemy_create
        ; b0:5AAD LDA wall_break_req
        lda a:wall_break_req
        ; b0:5AB0 ORA #$80 ; b7 = request, served by b5:5880 in the same pass or the next
        ora #$80
        ; b0:5AB2 STA wall_break_req
        sta a:wall_break_req
        ; b0:5AB5 BRA b0_loc_5ABA
        bra b0_loc_5ABA
b0_loc_5AB7:
        ; b0:5AB7 DEC wall_delay1 ; never executed: the delay of the first wall is always 0
        dec a:wall_delay1
b0_loc_5ABA:
        ; b0:5ABA RTS
        rts

; The same for the second chosen wall. Its enemy starts 128 passes after the first one.
wall_start_2:
        ; b0:5ABB LDA wall_delay2
        lda a:wall_delay2
        ; b0:5ABE BNE b0_loc_5AE1 ; still waiting
        bne b0_loc_5AE1
        ; b0:5AC0 JSR enemy_find_free
        jsr enemy_find_free
        ; b0:5AC3 BCC b0_loc_5AE4 ; no free record: try again in the next pass
        bcc b0_loc_5AE4
        ; b0:5AC5 STX <tmp1
        ldx z:rX
        stx z:tmp1+1
        ldx z:rX+1
        stx z:tmp1
        ; b0:5AC7 LDY #wall_enemy_pos_tbl
        ldx #<(wall_enemy_pos_tbl)
        stx z:rY
        ldx #>(wall_enemy_pos_tbl)
        stx z:rY+1
        ; b0:5ACB LDA wall_break_req2
        lda a:wall_break_req2
        ; b0:5ACE ANDA #$07 ; wall number
        and #$07
        ; b0:5AD0 LSLA
        asl a
        ; b0:5AD1 LDY A,Y ; Y = position of the enemy
        tay
        lda (rY),y
        sta z:rT
        iny
        lda (rY),y
        sta z:rY
        lda z:rT
        sta z:rY+1
        ; b0:5AD4 JSR wall_enemy_create
        jsr wall_enemy_create
        ; b0:5AD7 LDA wall_break_req2
        lda a:wall_break_req2
        ; b0:5ADA ORA #$80 ; b7 = request
        ora #$80
        ; b0:5ADC STA wall_break_req2
        sta a:wall_break_req2
        ; b0:5ADF BRA b0_loc_5AE4
        bra b0_loc_5AE4
b0_loc_5AE1:
        ; b0:5AE1 DEC wall_delay2 ; one pass less
        dec a:wall_delay2
b0_loc_5AE4:
        ; b0:5AE4 RTS
        rts

; Out: carry set and X = first free record of the enemies 0-7; carry clear = all in use. The ninth record is kept for the boss.
enemy_find_free:
        ; b0:5AE5 LDX #enemies
        ldx #<(enemies)
        stx z:rX
        ldx #>(enemies)
        stx z:rX+1
b0_loc_5AE8:
        ; b0:5AE8 TST ,X ; b7 = in use
        lda (rX)
        ; b0:5AEA BPL b0_loc_5AF8
        bpl b0_loc_5AF8
        ; b0:5AEC LEAX <$55,X
        tay
        clc
        lda z:rX
        adc #85
        sta z:rX
        bcc L115_
        inc z:rX+1
L115_:
        tya
        ; b0:5AEF CMPX #$0706 ; record 9 = boss
        ldx z:rX+1
        cpx #$07
        bne L116_
        ldx z:rX
        cpx #$06
L116_:
        ; b0:5AF2 BNE b0_loc_5AE8
        bne b0_loc_5AE8
        ; b0:5AF4 ANDCC #$FE ; all 8 in use. Not reached in play: few enemies are alive when the walls break
        clc
        ; b0:5AF6 BRA b0_loc_5AFA
        bra b0_loc_5AFA
b0_loc_5AF8:
        ; b0:5AF8 ORCC #$01
        sec
b0_loc_5AFA:
        ; b0:5AFA RTS
        rts

; In every 8th pass write the 3 x 5 background tiles of hole hole_index if its range is in the picture. In: hole_index. X, Y, U changed.
wall_hole_draw:
        ; b0:5B73 LEAS <<-6,S ; locals: 0 x, 2 y, 4 address in bg_vram
        phx
        phx
        phx
        phx
        phx
        phx
        ; b0:5B75 LDA <frame_count
        lda z:frame_count
        ; b0:5B77 ANDA #$07 ; every 8th pass is enough; also after a scroll redrew the wall
        and #$07
        ; b0:5B79 BNE b0_loc_5BE8
        beq *+5
        jmp b0_loc_5BE8
        ; b0:5B7B LDX #wall_hole_tbl
        ldx #<(wall_hole_tbl)
        stx z:rX
        ldx #>(wall_hole_tbl)
        stx z:rX+1
        ; b0:5B7E LDA hole_index
        lda a:hole_index
        ; b0:5B81 LSLA
        asl a
        ; b0:5B82 LDX A,X ; X = record of the hole
        tay
        lda (rX),y
        sta z:rT
        iny
        lda (rX),y
        sta z:rX
        lda z:rT
        sta z:rX+1
        ; b0:5B84 CLR hole_visible
        stz a:hole_visible
        ; b0:5B87 LDD <cam_x ; right edge of the picture
        ldx z:cam_x+1
        stx z:rB
        lda z:cam_x
        ; b0:5B89 ADDD #$0100
        tax
        clc
        lda z:rB
        adc #$00
        sta z:rB
        txa
        adc #$01
        ; b0:5B8C CMPD ,X ; against the left end of the range
        cmp (rX)
        bne L117_
        tax
        lda z:rB
        ldy #1
        cmp (rX),y
        sax
L117_:
        ; b0:5B8F BCS b0_loc_5B99 ; the hole is further right
        bcc b0_loc_5B99
        ; b0:5B91 LDA hole_visible
        lda a:hole_visible
        ; b0:5B94 ORA #$40 ; b6: left end is seen
        ora #$40
        ; b0:5B96 STA hole_visible
        sta a:hole_visible
b0_loc_5B99:
        ; b0:5B99 LDD <<2,X ; right end of the range
        ldy #3
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b0:5B9B CMPD <cam_x ; left edge of the picture
        cmp z:cam_x
        bne L118_
        ldx z:rB
        cpx z:cam_x+1
L118_:
        ; b0:5B9E BCS b0_loc_5BA8 ; the picture is past it
        bcc b0_loc_5BA8
        ; b0:5BA0 LDA hole_visible
        lda a:hole_visible
        ; b0:5BA3 ORA #$20 ; b5: right end is seen
        ora #$20
        ; b0:5BA5 STA hole_visible
        sta a:hole_visible
b0_loc_5BA8:
        ; b0:5BA8 LDA hole_visible
        lda a:hole_visible
        ; b0:5BAB EORA #$60 ; both must be set
        eor #$60
        ; b0:5BAD BNE b0_loc_5BE8 ; hole is outside of the picture
        beq *+5
        jmp b0_loc_5BE8
        ; b0:5BAF LDA <<6,X ; last tile number, $0E
        ldy #6
        lda (rX),y
        ; b0:5BB1 STA <tmp0
        sta z:tmp0
b0_loc_5BB3:
        ; b0:5BB3 LDY <<7,X ; loop over the tiles, last one first
        ldy #7
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; b0:5BB6 LDA <tmp0
        lda z:tmp0
        ; b0:5BB8 LSLA  ; 2 bytes per offset pair
        asl a
        ; b0:5BB9 LEAY A,Y
        clx
        tay
        bpl L119_
        dex
L119_:
        clc
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        ; b0:5BBB CLRA
        cla
        ; b0:5BBC LDB ,Y
        tax
        lda (rY)
        sta z:rB
        sax
        ; b0:5BBE ADDD ,X ; x of the tile
        tax
        clc
        lda z:rB
        ldy #1
        adc (rX),y
        sta z:rB
        txa
        dey
        adc (rX),y
        ; b0:5BC0 STD ,S
        tsx
        sta a:$2101+0,x
        ldy z:rB
        say
        sta a:$2101+1,x
        say
        ; b0:5BC2 CLRA
        cla
        ; b0:5BC3 LDB <<1,Y
        tax
        ldy #1
        lda (rY),y
        sta z:rB
        sax
        ; b0:5BC5 ADDD <<4,X ; y of the tile, counted upwards
        tax
        clc
        lda z:rB
        ldy #5
        adc (rX),y
        sta z:rB
        txa
        dey
        adc (rX),y
        ; b0:5BC7 STD <<2,S
        tsx
        sta a:$2101+2,x
        ldy z:rB
        say
        sta a:$2101+3,x
        say
        ; b0:5BC9 PSHU Y,X ; keep the pointers on the user stack
        php
        tay
        sec
        lda z:rU
        sbc #4
        sta z:rU
        bcs L120_
        dec z:rU+1
L120_:
        tya
        sta z:rT
        ldy #0
        lda z:rX+1
        sta (rU),y
        ldy #1
        lda z:rX
        sta (rU),y
        ldy #2
        lda z:rY+1
        sta (rU),y
        ldy #3
        lda z:rY
        sta (rU),y
        lda z:rT
        plp
        ; b0:5BCB LDX ,S
        tsx
        ldy a:$2101+1,x
        sty z:rX
        ldy a:$2101+0,x
        sty z:rX+1
        ; b0:5BCD LDY <<2,S
        tsx
        ldy a:$2101+3,x
        sty z:rY
        ldy a:$2101+2,x
        sty z:rY+1
        ; b0:5BD0 JSR far_bg_vram_address ; out: D = address in bg_vram
        jsr bg_vram_address
        ; b0:5BD3 STD <<4,S
        tsx
        sta a:$2101+4,x
        ldy z:rB
        say
        sta a:$2101+5,x
        say
        ; b0:5BD5 PULU X,Y
        ldy #0
        lda (rU),y
        sta z:rX+1
        ldy #1
        lda (rU),y
        sta z:rX
        ldy #2
        lda (rU),y
        sta z:rY+1
        ldy #3
        lda (rU),y
        sta z:rY
        lda z:rT
        tay
        clc
        lda z:rU
        adc #4
        sta z:rU
        bcc L121_
        inc z:rU+1
L121_:
        tya
        ; b0:5BD7 LDY <<9,X ; list of the tile words
        ldy #9
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; b0:5BDA LDA <tmp0
        lda z:tmp0
        ; b0:5BDC LSLA
        asl a
        ; b0:5BDD LDD A,Y ; attribute and tile number
        tay
        lda (rY),y
        tax
        iny
        lda (rY),y
        sta z:rB
        txa
        ; b0:5BDF LDY <<4,S
        tsx
        ldy a:$2101+5,x
        sty z:rY
        ldy a:$2101+4,x
        sty z:rY+1
        ; b0:5BE2 STD ,Y ; straight into the background map
        jsr bg_putY
        ; b0:5BE4 DEC <tmp0
        dec z:tmp0
        ; b0:5BE6 BPL b0_loc_5BB3 ; all 15 tiles
        bmi *+5
        jmp b0_loc_5BB3
b0_loc_5BE8:
        ; b0:5BE8 LEAS <<6,S
        tay
        tsx
        txa
        clc
        adc #6
        tax
        txs
        tya
        ; b0:5BEA RTS
        rts

; Mission 1, from cam_x $0750 on: enemies come up with the lift, 2 waves for one player and 3 for two. Called every pass by mission1_events.
; gate_flags: b7 initialised, b6 no enemies left, b4 step initialised, b2 all waves done, b1-0 wave.
; gate_frame = step 0-6, gate_boss_flags = floor lamp that is lit, 0-2, gate_timer = passes in the step.
lift_event:
        ; b0:5C93 LDA gate_flags
        lda a:gate_flags
        ; b0:5C96 BITA #$04 ; all waves are done
        bit #$04
        ; b0:5C98 BNE b0_loc_5CA5 ; nobody comes any more
        bne b0_loc_5CA5
        ; b0:5C9A LDA gate_flags
        lda a:gate_flags
        ; b0:5C9D BMI b0_loc_5CA2 ; initialised already
        bmi b0_loc_5CA2
        ; b0:5C9F JSR lift_event_init
        jsr lift_event_init
b0_loc_5CA2:
        ; b0:5CA2 JSR lift_event_run
        jsr lift_event_run
b0_loc_5CA5:
        ; b0:5CA5 RTS
        rts

; Step 0, lamp 0, wave 0.
lift_event_init:
        ; b0:5CA6 CLR gate_frame ; step 0
        stz a:gate_frame
        ; b0:5CA9 CLR gate_boss_flags ; lamp of the lowest floor
        stz a:gate_boss_flags
        ; b0:5CAC JSR lift_lamps
        jsr lift_lamps
        ; b0:5CAF LDA #$80 ; b7 = initialised, wave 0
        lda #$80
        ; b0:5CB1 STA gate_flags
        sta a:gate_flags
        ; b0:5CB4 RTS
        rts

; Refresh the lamps and, with the camera at the lift, run the current step.
lift_event_run:
        ; b0:5CB5 JSR lift_lamps
        jsr lift_lamps
        ; b0:5CB8 JSR lift_in_view
        jsr lift_in_view
        ; b0:5CBB BCC b0_loc_5CC6 ; camera is not there yet
        bcc b0_loc_5CC6
        ; b0:5CBD LDX #lift_steps
        ldx #<(lift_steps)
        stx z:rX
        ldx #>(lift_steps)
        stx z:rX+1
        ; b0:5CC0 LDA gate_frame
        lda a:gate_frame
        ; b0:5CC3 LSLA
        asl a
        ; b0:5CC4 JSR [A,X] ; one step per pass
        tax
        jsr JT_b0_5CC4
b0_loc_5CC6:
        ; b0:5CC6 RTS
        rts

; Put the lit floor lamp into b2-0 of lift_door_ctl (no reader found) and queue the lamp colours. Every pass.
lift_lamps:
        ; b0:5CD5 LDA lift_door_ctl
        lda a:lift_door_ctl
        ; b0:5CD8 ANDA #$F8 ; keep the door bits
        and #$F8
        ; b0:5CDA LDX #lift_lamp_bits
        ldx #<(lift_lamp_bits)
        stx z:rX
        ldx #>(lift_lamp_bits)
        stx z:rX+1
        ; b0:5CDD LDB gate_boss_flags
        ldx a:gate_boss_flags
        stx z:rB
        ; b0:5CE0 ORA B,X ; one bit per floor
        ldy z:rB
        ora (rX),y
        ; b0:5CE2 STA lift_door_ctl
        sta a:lift_door_ctl
        ; b0:5CE5 JSR lift_lamp_colors
        jsr lift_lamp_colors
        ; b0:5CE8 RTS
        rts

; Carry set = cam_x is $0750 or more.
lift_in_view:
        ; b0:5CEC LDD <cam_x
        ldx z:cam_x+1
        stx z:rB
        lda z:cam_x
        ; b0:5CEE CMPD #$0750 ; lift is at x $07E0
        cmp #$07
        bne L122_
        ldx z:rB
        cpx #$50
L122_:
        ; b0:5CF2 BCS b0_loc_5CF8 ; not at the lift yet
        bcc b0_loc_5CF8
        ; b0:5CF4 ORCC #$01
        sec
        ; b0:5CF6 BRA b0_loc_5CFA
        bra b0_loc_5CFA
b0_loc_5CF8:
        ; b0:5CF8 ANDCC #$FE
        clc
b0_loc_5CFA:
        ; b0:5CFA RTS
        rts

; Step 0: with 2 or fewer enemies alive create the next wave behind the closed door, active but not yet in play.
lift_step0_create:
        ; b0:5CFB LEAS <<-1,S ; local 0: size of the wave
        phx
        ; b0:5CFD LDA enemy_count
        lda a:enemy_count
        ; b0:5D00 CMPA #$02 ; wait until most of the others are beaten
        cmp #$02
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b0:5D02 BHI b0_loc_5D5C ; not yet: same step again in the next pass
        beq L123_
        bcs *+5
        jmp b0_loc_5D5C
L123_:
        ; b0:5D04 JSR lift_wave_size
        jsr lift_wave_size
        ; b0:5D07 STA ,S
        tsx
        sta a:$2101+0,x
        tax
        ; b0:5D09 BEQ b0_loc_5D5F ; no more waves
        bne *+5
        jmp b0_loc_5D5F
        ; b0:5D0B LDY #door_type_tbl ; the groups of the doors are used here too (b0:5304)
        ldx #<(door_type_tbl)
        stx z:rY
        ldx #>(door_type_tbl)
        stx z:rY+1
        ; b0:5D0F JSR random
        jsr far_s_random
        ; b0:5D12 ANDA #$07 ; one of 8 groups of three enemy types
        and #$07
        ; b0:5D14 LDB #$03 ; three bytes per group
        ldx #$03
        stx z:rB
        ; b0:5D16 MUL
        jsr mul8
        ; b0:5D17 LEAY D,Y
        tax
        clc
        lda z:rB
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        ; b0:5D19 STY <tmp0 ; tmp0 = list of the types
        ldx z:rY
        stx z:tmp0+1
        ldx z:rY+1
        stx z:tmp0
        ; b0:5D1C LDY #lift_enemy_x ; three x positions
        ldx #<(lift_enemy_x)
        stx z:rY
        ldx #>(lift_enemy_x)
        stx z:rY+1
        ; b0:5D20 STY <tmp2 ; tmp2 = list of the x positions
        ldx z:rY
        stx z:tmp2+1
        ldx z:rY+1
        stx z:tmp2
        ; b0:5D23 LDD #$0000
        stz z:rB
        lda #$00
        ; b0:5D26 STD lift_enemies ; forget the enemies of the last wave
        sta a:lift_enemies
        ldx z:rB
        stx a:lift_enemies+1
        ; b0:5D29 STD title_timer
        sta a:title_timer
        ldx z:rB
        stx a:title_timer+1
        ; b0:5D2C STD lift_enemies_3
        sta a:lift_enemies_3
        ldx z:rB
        stx a:lift_enemies_3+1
        ; b0:5D2F LDY #lift_enemies ; Y = next entry of the list
        ldx #<(lift_enemies)
        stx z:rY
        ldx #>(lift_enemies)
        stx z:rY+1
        ; b0:5D33 CLR lift_enemy_n
        stz a:lift_enemy_n
        ; b0:5D36 LDX #enemies
        ldx #<(enemies)
        stx z:rX
        ldx #>(enemies)
        stx z:rX+1
b0_loc_5D39:
        ; b0:5D39 TST ,X ; b7 = record in use
        lda (rX)
        ; b0:5D3B BMI b0_loc_5D4C ; yes: next one
        bmi b0_loc_5D4C
        ; b0:5D3D STX ,Y++ ; remember the enemy for step 3
        lda z:rX+1
        sta (rY)
        lda z:rX
        ldy #1
        sta (rY),y
        inc z:rY
        bne L124_
        inc z:rY+1
L124_:
        inc z:rY
        bne L125_
        inc z:rY+1
L125_:
        ; b0:5D3F JSR lift_enemy_create
        jsr lift_enemy_create
        ; b0:5D42 INC lift_enemy_n
        inc a:lift_enemy_n
        ; b0:5D45 LDA lift_enemy_n
        lda a:lift_enemy_n
        ; b0:5D48 CMPA ,S ; wave complete
        tsx
        cmp a:$2101+0,x
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b0:5D4A BEQ b0_loc_5D59
        beq b0_loc_5D59
b0_loc_5D4C:
        ; b0:5D4C LEAX <$55,X
        tay
        clc
        lda z:rX
        adc #85
        sta z:rX
        bcc L126_
        inc z:rX+1
L126_:
        tya
        ; b0:5D4F CMPX #$0706 ; the ninth record is kept for the boss
        ldx z:rX+1
        cpx #$07
        bne L127_
        ldx z:rX
        cpx #$06
L127_:
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b0:5D52 BNE b0_loc_5D39 ; next record
        bne b0_loc_5D39
        ; b0:5D54 LDA lift_enemy_n ; fewer records free than needed. Not reached: with 2 enemies alive at least 6 are free
        lda a:lift_enemy_n
        ; b0:5D57 BEQ b0_loc_5D5C
        beq b0_loc_5D5C
b0_loc_5D59:
        ; b0:5D59 INC gate_frame ; wave complete: step 1
        inc a:gate_frame
b0_loc_5D5C:
        ; b0:5D5C LEAS <<1,S
        plx
        ; b0:5D5E RTS
        rts
b0_loc_5D5F:
        ; b0:5D5F LDA gate_flags ; wave 2 with one player: only if the other one drops out between two waves; happens nowhere else
        lda a:gate_flags
        ; b0:5D62 ORA #$40 ; b6 = no enemies left
        ora #$40
        ; b0:5D64 STA gate_flags
        sta a:gate_flags
        ; b0:5D67 CLR gate_frame ; b2 is not set, so this runs again in every pass, without effect
        stz a:gate_frame
        ; b0:5D6A CLR lift_released_n
        stz a:lift_released_n
        clc
        ; b0:5D6D BRA b0_loc_5D5C
        bra b0_loc_5D5C

; Out: A = number of enemies of the wave gate_flags b1-0; 0 = no such wave. X kept.
lift_wave_size:
        ; b0:5D6F PSHS X
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ; b0:5D71 LDA <player_mask
        lda z:player_mask
        ; b0:5D73 EORA #$03
        eor #$03
        ; b0:5D75 ANDA #$03 ; 0 = both players take part
        and #$03
        ; b0:5D77 BEQ b0_loc_5D7E ; both players joined
        beq b0_loc_5D7E
        ; b0:5D79 LDX #lift_wave_sizes_1p
        ldx #<(lift_wave_sizes_1p)
        stx z:rX
        ldx #>(lift_wave_sizes_1p)
        stx z:rX+1
        ; b0:5D7C BRA b0_loc_5D81
        bra b0_loc_5D81
b0_loc_5D7E:
        ; b0:5D7E LDX #lift_wave_sizes_2p
        ldx #<(lift_wave_sizes_2p)
        stx z:rX
        ldx #>(lift_wave_sizes_2p)
        stx z:rX+1
b0_loc_5D81:
        ; b0:5D81 LDA gate_flags
        lda a:gate_flags
        ; b0:5D84 ANDA #$03 ; number of the wave
        and #$03
        ; b0:5D86 LDA A,X
        tay
        lda (rX),y
        ; b0:5D88 PULS X,PC
        plx
        stx z:rX+1
        plx
        stx z:rX
        rts

; Create enemy lift_enemy_n of the wave. In: tmp0 = type list, tmp2 = x position list, both are advanced. A, B, X, Y kept.
lift_enemy_create:
        ; b0:5D90 PSHS Y,X,B,A
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ldx z:rB
        phx
        ; b0:5D92 LDA lift_enemy_n
        lda a:lift_enemy_n
        ; b0:5D95 LSLA  ; 2 bytes per pointer
        asl a
        ; b0:5D96 LDX #lift_enemies
        ldx #<(lift_enemies)
        stx z:rX
        ldx #>(lift_enemies)
        stx z:rX+1
        ; b0:5D99 LDX A,X ; X = record chosen by the caller
        tay
        lda (rX),y
        sta z:rT
        iny
        lda (rX),y
        sta z:rX
        lda z:rT
        sta z:rX+1
        ; b0:5D9B LDA #$81 ; active, not in play
        lda #$81
        ; b0:5D9D STA ,X
        sta (rX)
        ; b0:5D9F INC enemy_count
        inc a:enemy_count
        ; b0:5DA2 PSHS Y
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ; b0:5DA4 LDY <tmp0
        ldx z:tmp0+1
        stx z:rY
        ldx z:tmp0
        stx z:rY+1
        ; b0:5DA7 LDA ,Y+ ; next type of the group
        lda (rY)
        inc z:rY
        bne L128_
        inc z:rY+1
L128_:
        ; b0:5DA9 STY <tmp0
        ldx z:rY
        stx z:tmp0+1
        ldx z:rY+1
        stx z:tmp0
        ; b0:5DAC PULS Y
        plx
        stx z:rY+1
        plx
        stx z:rY
        ; b0:5DAE STA <<1,X
        ldy #1
        sta (rX),y
        ; b0:5DB0 JSR type_to_index ; types $22 and up count on from $0B
        jsr type_to_index
        ; b0:5DB3 SUBA #$02 ; +$17 = type index, 0 = type 2
        sec
        sbc #$02
        ; b0:5DB5 STA <$17,X
        ldy #23
        sta (rX),y
        ; b0:5DB8 LDA #$57 ; state $17 with b6: skips the walk, idle as soon as it is in play
        lda #$57
        ; b0:5DBA STA <$1B,X
        ldy #27
        sta (rX),y
        ; b0:5DBD PSHS Y
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ; b0:5DBF LDY <tmp2
        ldx z:tmp2+1
        stx z:rY
        ldx z:tmp2
        stx z:rY+1
        ; b0:5DC2 LDD ,Y++ ; next x position
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        inc z:rY
        bne L129_
        inc z:rY+1
L129_:
        inc z:rY
        bne L130_
        inc z:rY+1
L130_:
        ; b0:5DC4 STY <tmp2
        ldx z:rY
        stx z:tmp2+1
        ldx z:rY+1
        stx z:tmp2
        ; b0:5DC7 PULS Y
        plx
        stx z:rY+1
        plx
        stx z:rY
        ; b0:5DC9 STD <<4,X
        ldy #4
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b0:5DCB LDD #$0140 ; depth inside the lift
        ldx #$40
        stx z:rB
        lda #$01
        ; b0:5DCE STD <<6,X
        ldy #6
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b0:5DD0 LDD #$01C0 ; height of the upper floor
        ldx #$C0
        stx z:rB
        lda #$01
        ; b0:5DD3 STD <<8,X
        ldy #8
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b0:5DD5 LDA <<1,X
        ldy #1
        lda (rX),y
        ; b0:5DD7 JSR enemy_energy
        jsr enemy_energy
        ; b0:5DDA STB <$1F,X ; energy
        lda z:rB
        ldy #31
        sta (rX),y
        ; b0:5DDD JSR object_reset
        jsr object_reset
        ; b0:5DE0 CLR <$45,X ; not camera relative
        ldy #69
        cla
        sta (rX),y
        ; b0:5DE3 CMPX lift_enemies ; only the first enemy of the wave can carry something
        ldx z:rX+1
        cpx a:lift_enemies
        bne L131_
        ldx z:rX
        cpx a:lift_enemies+1
L131_:
        ; b0:5DE6 BNE b0_loc_5DFD
        bne b0_loc_5DFD
        ; b0:5DE8 LDA gate_flags
        lda a:gate_flags
        ; b0:5DEB ANDA #$03
        and #$03
        ; b0:5DED CMPA #$02 ; waves 0 and 1 only
        cmp #$02
        ; b0:5DEF BCC b0_loc_5DFD ; the third wave brings none
        bcs b0_loc_5DFD
        ; b0:5DF1 LDA <$17,X
        ldy #23
        lda (rX),y
        ; b0:5DF4 CMPA #$08 ; +$17 = 8 is type $0A
        cmp #$08
        ; b0:5DF6 BNE b0_loc_5DFD
        bne b0_loc_5DFD
        ; b0:5DF8 LDA #$07 ; item code 7: the whip
        lda #$07
        ; b0:5DFA JSR give_item
        jsr give_item
b0_loc_5DFD:
        ; b0:5DFD PULS A,B,X,Y,PC
        plx
        stx z:rB
        plx
        stx z:rX+1
        plx
        stx z:rX
        rts

; Step 2: request the opening of the door. The RTS is missing: runs on into step 1 with gate_frame at 3 already. That sets b4 of
; gate_flags and gate_timer = 1, so step 3 skips its set-up and lets the first enemy out 47 passes after the door is open instead of at once.
lift_step2_open:
        ; b0:5E05 LDA lift_door_ctl
        lda a:lift_door_ctl
        ; b0:5E08 ANDA #$C7 ; no closing, not moving
        and #$C7
        ; b0:5E0A ORA #$10 ; b4 = open; served by b5:5EB4
        ora #$10
        ; b0:5E0C STA lift_door_ctl
        sta a:lift_door_ctl
        ; b0:5E0F INC gate_frame ; step 3
        inc a:gate_frame

; Step 1: light the next lamp every 24 passes; when lamp 2 is lit the lift has arrived: step 2.
lift_step1_up:
        ; b0:5E12 LDA gate_flags
        lda a:gate_flags
        ; b0:5E15 BITA #$10 ; b4 = step is set up
        bit #$10
        ; b0:5E17 BNE b0_loc_5E24
        bne b0_loc_5E24
        ; b0:5E19 CLR gate_timer
        stz a:gate_timer
        ; b0:5E1C LDA gate_flags
        lda a:gate_flags
        ; b0:5E1F ORA #$10 ; set-up done
        ora #$10
        ; b0:5E21 STA gate_flags
        sta a:gate_flags
b0_loc_5E24:
        ; b0:5E24 INC gate_timer
        inc a:gate_timer
        ; b0:5E27 LDA gate_timer
        lda a:gate_timer
        ; b0:5E2A CMPA #$18 ; 24 passes per floor
        cmp #$18
        ; b0:5E2C BCS b0_loc_5E46 ; lamp stays
        bcc b0_loc_5E46
        ; b0:5E2E CLR gate_timer
        stz a:gate_timer
        ; b0:5E31 INC gate_boss_flags ; next floor
        inc a:gate_boss_flags
        ; b0:5E34 LDA gate_boss_flags
        lda a:gate_boss_flags
        ; b0:5E37 CMPA #$02 ; the third lamp is the last
        cmp #$02
        ; b0:5E39 BCS b0_loc_5E46 ; not there yet
        bcc b0_loc_5E46
        ; b0:5E3B INC gate_frame ; step 2
        inc a:gate_frame
        ; b0:5E3E LDA gate_flags
        lda a:gate_flags
        ; b0:5E41 ANDA #$EF ; the next step has to set itself up
        and #$EF
        ; b0:5E43 STA gate_flags
        sta a:gate_flags
b0_loc_5E46:
        ; b0:5E46 RTS
        rol a
        eor #1
        ror a
        rts

; Step 3: with the door fully open put the enemies of the wave into play, one every 48 passes; after the last one step 4.
lift_step3_release:
        ; b0:5E47 LDA lift_enemy_n
        lda a:lift_enemy_n
        ; b0:5E4A BEQ b0_loc_5E97 ; no enemy was created
        beq b0_loc_5E97
        ; b0:5E4C LDA lift_door_ctl
        lda a:lift_door_ctl
        ; b0:5E4F BPL b0_loc_5E97 ; b7 = door fully open
        bpl b0_loc_5E97
        ; b0:5E51 LDA gate_flags
        lda a:gate_flags
        ; b0:5E54 BITA #$10 ; always set here, see b0:5E05
        bit #$10
        ; b0:5E56 BNE b0_loc_5E66
        bne b0_loc_5E66
        ; b0:5E58 CLR lift_released_n ; the set-up is never executed for that reason; lift_released_n was cleared by step 6
        stz a:lift_released_n
        ; b0:5E5B CLR gate_timer
        stz a:gate_timer
        ; b0:5E5E LDA gate_flags
        lda a:gate_flags
        ; b0:5E61 ORA #$10 ; set-up done
        ora #$10
        ; b0:5E63 STA gate_flags
        sta a:gate_flags
b0_loc_5E66:
        ; b0:5E66 LDA gate_timer
        lda a:gate_timer
        ; b0:5E69 BNE b0_loc_5E85 ; not yet time for the next one
        bne b0_loc_5E85
        ; b0:5E6B LDA lift_released_n
        lda a:lift_released_n
        ; b0:5E6E LSLA
        asl a
        ; b0:5E6F LDX #lift_enemies
        ldx #<(lift_enemies)
        stx z:rX
        ldx #>(lift_enemies)
        stx z:rX+1
        ; b0:5E72 LDX A,X ; X = enemy
        tay
        lda (rX),y
        sta z:rT
        iny
        lda (rX),y
        sta z:rX
        lda z:rT
        sta z:rX+1
        ; b0:5E74 LDA ,X
        lda (rX)
        ; b0:5E76 ORA #$40 ; b6 = in play; its state $17 with b6 turns idle at once
        ora #$40
        ; b0:5E78 STA ,X
        sta (rX)
        ; b0:5E7A INC lift_released_n
        inc a:lift_released_n
        ; b0:5E7D LDA lift_released_n
        lda a:lift_released_n
        ; b0:5E80 CMPA lift_enemy_n
        cmp a:lift_enemy_n
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b0:5E83 BEQ b0_loc_5E94 ; that was the last one
        beq b0_loc_5E94
b0_loc_5E85:
        ; b0:5E85 INC gate_timer
        inc a:gate_timer
        ; b0:5E88 LDA gate_timer
        lda a:gate_timer
        ; b0:5E8B CMPA #$30 ; 48 passes between two enemies
        cmp #$30
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b0:5E8D BNE b0_loc_5E97 ; not yet
        bne b0_loc_5E97
        ; b0:5E8F CLR gate_timer
        stz a:gate_timer
        clc
        ; b0:5E92 BRA b0_loc_5E97
        bra b0_loc_5E97
b0_loc_5E94:
        ; b0:5E94 INC gate_frame ; step 4
        inc a:gate_frame
b0_loc_5E97:
        ; b0:5E97 RTS
        rts

; Step 4: request the closing of the door, then step 5.
lift_step4_close:
        ; b0:5E98 LDA lift_door_ctl
        lda a:lift_door_ctl
        ; b0:5E9B ANDA #$C7 ; no opening, not moving
        and #$C7
        ; b0:5E9D ORA #$08 ; b3 = close
        ora #$08
        ; b0:5E9F STA lift_door_ctl
        sta a:lift_door_ctl
        ; b0:5EA2 INC gate_frame ; step 5
        inc a:gate_frame
        ; b0:5EA5 LDA gate_flags
        lda a:gate_flags
        ; b0:5EA8 ANDA #$EF
        and #$EF
        ; b0:5EAA STA gate_flags
        sta a:gate_flags
        ; b0:5EAD RTS
        rts

; Step 5: when the door is closed move the lamp back every 24 passes; past lamp 0 step 6.
lift_step5_down:
        ; b0:5EAE LDA lift_door_ctl
        lda a:lift_door_ctl
        ; b0:5EB1 BMI b0_loc_5EEB ; b7 = still open
        bmi b0_loc_5EEB
        ; b0:5EB3 LDA gate_flags
        lda a:gate_flags
        ; b0:5EB6 BITA #$10 ; b4 = step is set up
        bit #$10
        ; b0:5EB8 BNE b0_loc_5ECB
        bne b0_loc_5ECB
        ; b0:5EBA CLR gate_timer
        stz a:gate_timer
        ; b0:5EBD LDD #lift_rec
        ldx #<(lift_rec)
        stx z:rB
        lda #>(lift_rec)
        ; b0:5EC0 STD gate_rec ; no reader in mission 1
        sta a:gate_rec
        ldx z:rB
        stx a:gate_rec+1
        ; b0:5EC3 LDA gate_flags
        lda a:gate_flags
        ; b0:5EC6 ORA #$10 ; set-up done
        ora #$10
        ; b0:5EC8 STA gate_flags
        sta a:gate_flags
b0_loc_5ECB:
        ; b0:5ECB INC gate_timer
        inc a:gate_timer
        ; b0:5ECE LDA gate_timer
        lda a:gate_timer
        ; b0:5ED1 CMPA #$18 ; 24 passes per floor
        cmp #$18
        rol a
        eor #1
        ror a
        ; b0:5ED3 BCS b0_loc_5EEB ; lamp stays
        bcs b0_loc_5EEB
        ; b0:5ED5 CLR gate_timer
        stz a:gate_timer
        clc
        ; b0:5ED8 DEC gate_boss_flags ; one floor down
        dec a:gate_boss_flags
        ; b0:5EDB BPL b0_loc_5EEB ; below the lowest floor: done
        bpl b0_loc_5EEB
        ; b0:5EDD INC gate_frame ; step 6
        inc a:gate_frame
        ; b0:5EE0 CLR gate_boss_flags ; lamp 0 stays lit
        stz a:gate_boss_flags
        clc
        ; b0:5EE3 LDA gate_flags
        lda a:gate_flags
        ; b0:5EE6 ANDA #$EF
        and #$EF
        ; b0:5EE8 STA gate_flags
        sta a:gate_flags
b0_loc_5EEB:
        ; b0:5EEB RTS
        rts

; Step 6: count the wave; back to step 0, or b2 of gate_flags = all waves done.
lift_step6_next:
        ; b0:5EEC LEAS <<-1,S
        phx
        ; b0:5EEE INC gate_flags ; b1-0 = wave
        inc a:gate_flags
        ; b0:5EF1 LDA gate_flags
        lda a:gate_flags
        ; b0:5EF4 ANDA #$03
        and #$03
        ; b0:5EF6 CMPA #$03 ; 3 waves are the limit in any case
        cmp #$03
        ; b0:5EF8 BEQ b0_loc_5F08
        beq b0_loc_5F08
        ; b0:5EFA JSR lift_wave_count
        jsr lift_wave_count
        ; b0:5EFD STA ,S
        tsx
        sta a:$2101+0,x
        ; b0:5EFF LDA gate_flags
        lda a:gate_flags
        ; b0:5F02 ANDA #$03
        and #$03
        ; b0:5F04 CMPA ,S ; waves for this number of players
        tsx
        cmp a:$2101+0,x
        ; b0:5F06 BCS b0_loc_5F10 ; not all done
        bcc b0_loc_5F10
b0_loc_5F08:
        ; b0:5F08 LDA gate_flags
        lda a:gate_flags
        ; b0:5F0B ORA #$04 ; b2 = lift_event does nothing from now on
        ora #$04
        ; b0:5F0D STA gate_flags
        sta a:gate_flags
b0_loc_5F10:
        ; b0:5F10 CLR gate_frame ; step 0
        stz a:gate_frame
        ; b0:5F13 CLR lift_released_n
        stz a:lift_released_n
        clc
        ; b0:5F16 LEAS <<1,S
        plx
        ; b0:5F18 RTS
        rts

; Out: A = number of waves: 2 for one player, 3 for two. X kept.
lift_wave_count:
        ; b0:5F19 PSHS X
        ; b0:5F1B LDA <player_mask
        lda z:player_mask
        ; b0:5F1D EORA #$03
        eor #$03
        ; b0:5F1F ANDA #$03 ; 0 = both players take part
        and #$03
        ; b0:5F21 BEQ b0_loc_5F27
        beq b0_loc_5F27
        ; b0:5F23 LDA #$02
        lda #$02
        ; b0:5F25 BRA b0_loc_5F29
        bra b0_loc_5F29
b0_loc_5F27:
        ; b0:5F27 LDA #$03
        lda #$03
b0_loc_5F29:
        ; b0:5F29 PULS X,PC
        rts

; Queue the colours of the three lamps, every pass: background palette row 1, colours $0D-$0F.
lift_lamp_colors:
        ; b0:5F2B LEAS <<-1,S
        phx
        ; b0:5F2D LDA #$02 ; local 0: lamp 2, 1, 0
        lda #$02
        ; b0:5F2F STA ,S
        tsx
        sta a:$2101+0,x
b0_loc_5F31:
        ; b0:5F31 LDA #$01 ; one colour per call
        lda #$01
        ; b0:5F33 STA <tmp2
        sta z:tmp2
        ; b0:5F35 LDX #lift_lamp_entries
        ldx #<(lift_lamp_entries)
        stx z:rX
        ldx #>(lift_lamp_entries)
        stx z:rX+1
        ; b0:5F38 LDA ,S
        tsx
        lda a:$2101+0,x
        ; b0:5F3A LSLA  ; 2 bytes per entry
        asl a
        ; b0:5F3B LEAX A,X
        clx
        tay
        bpl L132_
        dex
L132_:
        clc
        adc z:rX
        sta z:rX
        txa
        adc z:rX+1
        sta z:rX+1
        ; b0:5F3D LDA ,X
        lda (rX)
        ; b0:5F3F STA <tmp3 ; palette row
        sta z:tmp3
        ; b0:5F41 LDA <<1,X
        ldy #1
        lda (rX),y
        ; b0:5F43 STA <tmp4 ; first colour
        sta z:tmp4
        ; b0:5F45 LDX #lift_lamp_color_tbl ; three words per lit lamp
        ldx #<(lift_lamp_color_tbl)
        stx z:rX
        ldx #>(lift_lamp_color_tbl)
        stx z:rX+1
        ; b0:5F48 LDA gate_boss_flags ; which lamp is lit
        lda a:gate_boss_flags
        ; b0:5F4B LSLA
        asl a
        ; b0:5F4C LDX A,X
        tay
        lda (rX),y
        sta z:rT
        iny
        lda (rX),y
        sta z:rX
        lda z:rT
        sta z:rX+1
        ; b0:5F4E LDA ,S ; colour of this lamp
        tsx
        lda a:$2101+0,x
        ; b0:5F50 LSLA
        asl a
        ; b0:5F51 LEAX A,X
        clx
        tay
        bpl L133_
        dex
L133_:
        clc
        adc z:rX
        sta z:rX
        txa
        adc z:rX+1
        sta z:rX+1
        ; b0:5F53 STX <tmp0 ; tmp0 = pointer to the colour word
        ldx z:rX
        stx z:tmp0+1
        ldx z:rX+1
        stx z:tmp0
        ; b0:5F55 JSR palette_queue_add ; out to the palette at the next blanking
        jsr palette_queue_add
        ; b0:5F58 DEC ,S
        tsx
        dec a:$2101+0,x
        ; b0:5F5A BPL b0_loc_5F31
        bpl b0_loc_5F31
        ; b0:5F5C LEAS <<1,S
        plx
        ; b0:5F5E RTS
        rts
