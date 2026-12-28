; CODE0: translated from the arcade code BB82 - C4D4

; One pass for the 16 item records ($21 bytes): a carried item without holder is freed, routine by kind, drawing, removal outside the picture
items_update:
        ; BB82 LEAS <<-1,S ; loop index on the stack
        phx
        ; BB84 CLR ,S
        tsx
        stz a:$2101+0,x
        ; BB86 LDX #items
        ldx #<(items)
        stx z:rX
        ldx #>(items)
        stx z:rX+1
loc_BB89:
        ; BB89 LDA ,X
        lda (rX)
        ; BB8B LBPL loc_BBD5 ; record free
        bpl loc_BBD5
        ; BB8F LDA ,S
        tsx
        lda a:$2101+0,x
        ; BB91 EORA <frame_count ; records with an even number on odd passes, the others on even ones
        eor z:frame_count
        ; BB93 ANDA #$01 ; each item is updated on every second frame
        and #$01
        ; BB95 BEQ loc_BBCA ; not its turn: only draw
        beq loc_BBCA
        ; BB97 LDA <$17,X
        ldy #23
        lda (rX),y
        ; BB9A CMPA #$0E ; kind $0E and kinds 3-7 can be carried; kind 0 too, but it is not checked here (kind < 3)
        cmp #$0E
        ; BB9C BEQ loc_BBA6
        beq loc_BBA6
        ; BB9E CMPA #$03
        cmp #$03
        ; BBA0 BCS loc_BBC1 ; kinds 1 and 2, but also kind 0
        bcc loc_BBC1
        ; BBA2 CMPA #$08
        cmp #$08
        ; BBA4 BCC loc_BBC1 ; kinds 8 and up
        bcs loc_BBC1
loc_BBA6:
        ; BBA6 LDB <$16,X ; b7 of +$16 = carried
        tax
        ldy #22
        lda (rX),y
        sta z:rB
        sax
        ; BBA9 BPL loc_BBC1 ; +$16 b7: bound to an owner
        bpl loc_BBC1
        ; BBAB LDY <$1F,X ; +$1F = record of the owner
        tax
        ldy #31
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        sax
        ; BBAF LDB <$21,Y ; +$21 = item code in the hand of the holder
        tax
        ldy #33
        lda (rY),y
        sta z:rB
        sax
        ; BBB2 BNE loc_BBC1 ; the owner has nothing in hand any more: remove the item
        bne loc_BBC1
        ; BBB4 LDD #$0000 ; safety net, never seen in play: the routines that empty a hand also release or free the item
        stz z:rB
        lda #$00
        ; BBB7 STA ,X
        sta (rX)
        ; BBB9 STA <$16,X ; not carried
        ldy #22
        sta (rX),y
        ; BBBC STD <$1F,X ; no holder
        ldy #31
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; BBBF BRA loc_BBD5
        bra loc_BBD5
loc_BBC1:
        ; BBC1 ANDA #$1F ; A = kind
        and #$1F
        ; BBC3 LDY #item_type_tbl
        ldx #<(item_type_tbl)
        stx z:rY
        ldx #>(item_type_tbl)
        stx z:rY+1
        ; BBC7 LSLA  ; 2 bytes per pointer
        asl a
        ; BBC8 JSR [A,Y]
        tax
        jsr JT_BBC8
loc_BBCA:
        ; BBCA JSR far_object_on_screen_fefb
        jsr object_on_screen
        ; BBCD BCS loc_BBD2 ; not on the screen
        bcs loc_BBD2
        ; BBCF JSR far_draw_list_add ; queue for drawing
        jsr far_draw_list_add
loc_BBD2:
        ; BBD2 JSR item_range_check ; free it when it is far outside the picture (b5:6A1B)
        jsr item_range_check
loc_BBD5:
        ; BBD5 LDB #$21 ; next record
        ldx #$21
        stx z:rB
        ; BBD7 ABX
        tax
        clc
        lda z:rX
        adc z:rB
        sta z:rX
        bcc L830_
        inc z:rX+1
L830_:
        txa
        ; BBD8 INC ,S
        tsx
        inc a:$2101+0,x
        ; BBDA LDA ,S
        tsx
        lda a:$2101+0,x
        ; BBDC CMPA #$10 ; 16 records
        cmp #$10
        ; BBDE BCS loc_BB89
        bcs *+5
        jmp loc_BB89
        ; BBE0 LDA <frame_count
        lda z:frame_count
        ; BBE2 ANDA #$01 ; player 1 on even passes, 2 on odd ones
        and #$01
        ; BBE4 STA <cur_player ; the player of this frame
        sta z:cur_player
        ; BBE6 JSR b5_trap_choose ; mission 3: start the spears of the hall
        rol a
        eor #1
        ror a
        jsr b5_trap_choose
        ; BBE9 LEAS <<1,S
        plx
        ; BBEB RTS
        rts

; Item types that are handled in bank 5
item_update_b5:
        ; BC14 JSR bank5_or
        jsr bank5_or
        ; BC17 LDA <$17,X
        ldy #23
        lda (rX),y
        ; BC1A ANDA #$1F ; item kind
        and #$1F
        ; BC1C LSLA
        asl a
        ; BC1D LDY #item_type_tbl_b5
        ldx #<(item_type_tbl_b5)
        stx z:rY
        ldx #>(item_type_tbl_b5)
        stx z:rY+1
        ; BC21 JSR [A,Y]
        tax
        jsr JT_BC21
        ; BC23 JSR bank0_select ; back to bank 0
        jsr bank0_select
        ; BC26 RTS
        rts

; Bank 5 $6A1B: compares the item position with the camera and the limits of the mission
item_range_check:
        ; BC4F JSR bank5_or
        jsr bank5_or
        ; BC52 JSR v_item_remove_offscreen
        jsr item_remove_offscreen
        ; BC55 JSR bank0_select ; runs on into the RTS below
        jsr bank0_select

; Item types $10-$13: nothing to do
item_nop:
        ; BC58 RTS
        rts

; Bank 5 $5709: in mission 3 requests the trap that is nearest to cur_player, at most once in 32 passes
b5_trap_choose:
        ; BC59 JSR bank5_or
        jsr bank5_or
        ; BC5C JSR v_trap_choose
        jsr trap_choose
        ; BC5F JSR bank0_select
        jsr bank0_select
        ; BC62 RTS
        rts

; Rock (kind 3, sprite type $0E): one update of the record. Two rocks lie in section 3 and three in section 4 of mission 3 (index 2).
; In: X = item record. Called by items_update for every second frame, so "update" in this file means 2 frames.
item3_update:
        ; C233 PSHS U,Y,X,DP,B,A
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ; C235 LBSR item3_state_init ; new state: set-up
        jsr far_s_item3_state_init
        ; C238 LBSR item_move ; move and test the map (not when held or at rest)
        jsr far_s_item_move
        ; C23B LBSR item3_animate ; pose for the state, may change the state
        jsr far_s_item3_animate
        ; C23E LBSR item_next_state ; state change by floor, wall, belt, edge and water
        jsr far_s_item_next_state
        ; C241 PULS A,B,DP,X,Y,U,PC
        plx
        stx z:rY+1
        plx
        stx z:rY
        rts

; Throwing knife (kind 6, sprite type $0F): one update of the record, X = item.
; Thrown it flies in a straight line and spins. Enemies throw a knife only while item6_free_n is 0, that is while no other knife is loose.
item6_update:
        ; C4C6 PSHS U,Y,X,DP,B,A
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ; C4C8 LBSR item6_state_init ; new state: set-up
        jsr far_s_item6_state_init
        ; C4CB LBSR item_move ; move and test the map (not when held or at rest)
        jsr far_s_item_move
        ; C4CE LBSR item6_animate ; pose for the state, may change the state
        jsr far_s_item6_animate
        ; C4D1 LBSR item_next_state ; state change by floor, wall, belt, edge and water
        jsr far_s_item_next_state
        ; C4D4 PULS A,B,DP,X,Y,U,PC
        plx
        stx z:rY+1
        plx
        stx z:rY
        rts
