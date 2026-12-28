; CODE3: translated from the arcade code b5:5807 - b5:5C93

; Look for a free item record. Out: carry set: X = record; carry clear: all 16 in use. A, B, Y, U kept.
item_find_free:
        ; b5:5807 PSHS U,Y,DP,B,A
        ldx z:rB
        phx
        pha
        ; b5:5809 LEAS <<-1,S
        phx
        ; b5:580B LDX #items
        ldx #<(items)
        stx z:rX
        ldx #>(items)
        stx z:rX+1
        ; b5:580E CLR ,S
        tsx
        stz a:$2101+0,x
b5_loc_5810:
        ; b5:5810 LDA ,X
        lda (rX)
        ; b5:5812 BMI b5_loc_5818 ; b7 = in use
        bmi b5_loc_5818
        ; b5:5814 ORCC #$01 ; carry set = found
        sec
        ; b5:5816 BRA b5_loc_5825
        bra b5_loc_5825
b5_loc_5818:
        ; b5:5818 LDB #$21 ; next record, $21 bytes
        ldx #$21
        stx z:rB
        ; b5:581A ABX
        tax
        clc
        lda z:rX
        adc z:rB
        sta z:rX
        bcc L557_
        inc z:rX+1
L557_:
        txa
        ; b5:581B INC ,S
        tsx
        inc a:$2101+0,x
        ; b5:581D LDA ,S
        tsx
        lda a:$2101+0,x
        ; b5:581F CMPA #$10
        cmp #$10
        ; b5:5821 BCS b5_loc_5810
        bcc b5_loc_5810
        ; b5:5823 ANDCC #$FE ; not reached in play: 16 items at the same time do not occur
        clc
b5_loc_5825:
        ; b5:5825 LEAS <<1,S
        plx
        ; b5:5827 PULS A,B,DP,Y,U,PC
        pla
        plx
        stx z:rB
        rts

; Mission 0: two breaking walls, the garage door
stage_items_m0:
        ; b5:583A CLR wall_slot ; slot 0 is never requested in mission 0
        stz a:wall_slot
        ; b5:583D JSR wall_break_spawn
        jsr wall_break_spawn
        ; b5:5840 INC wall_slot ; slot 1: wall 1
        inc a:wall_slot
        ; b5:5843 JSR wall_break_spawn
        jsr wall_break_spawn
        ; b5:5846 JSR door_spawn
        jsr door_spawn
        ; b5:5849 RTS
        rts

; Mission 2: door, two planks at the bridge
stage_items_m2:
        ; b5:5854 JSR door_spawn
        jsr door_spawn
        ; b5:5857 JSR item11_spawn
        jsr item11_spawn
        ; b5:585A RTS
        rts

; Mission 3: walls, door, stone blocks, statues, two pillars, the boss on his seat
stage_items_m3:
        ; b5:585B CLR wall_slot
        stz a:wall_slot
        ; b5:585E JSR wall_break_spawn
        jsr wall_break_spawn
        ; b5:5861 INC wall_slot
        inc a:wall_slot
        ; b5:5864 JSR wall_break_spawn
        jsr wall_break_spawn
        ; b5:5867 JSR door_spawn
        jsr door_spawn
        ; b5:586A CLR trap_slot ; block of player 1
        stz a:trap_slot
        ; b5:586D JSR trap_spawn
        jsr trap_spawn
        ; b5:5870 INC trap_slot ; block of player 2
        inc a:trap_slot
        ; b5:5873 JSR trap_spawn
        jsr trap_spawn
        ; b5:5876 JSR ambusher_spawn
        jsr ambusher_spawn
        ; b5:5879 JSR item12_spawn
        jsr item12_spawn
        ; b5:587C JSR boss_stand_in_spawn
        jsr boss_stand_in_spawn
        ; b5:587F RTS
        rts

; Serve wall_break_req[wall_slot]: b7 set (by b0:5935 or b0:59DD) = create item kind $0A, the breaking wall. The enemy behind it is created by bank 0.
wall_break_spawn:
        ; b5:5880 LEAS <<-4,S
        phx
        phx
        phx
        phx
        ; b5:5882 LDA <mission ; missions 0 and 3 only
        lda z:mission
        ; b5:5884 BEQ b5_loc_588A
        beq b5_loc_588A
        ; b5:5886 CMPA #$03
        cmp #$03
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:5888 BNE b5_loc_58CD
        bne b5_loc_58CD
b5_loc_588A:
        ; b5:588A JSR item_find_free
        jsr item_find_free
        ; b5:588D BCC b5_loc_58CD ; no free record: try again in the next frame
        bcc b5_loc_58CD
        ; b5:588F LDY #wall_break_req
        ldx #<(wall_break_req)
        stx z:rY
        ldx #>(wall_break_req)
        stx z:rY+1
        ; b5:5893 LDA wall_slot
        lda a:wall_slot
        ; b5:5896 LDA A,Y ; request of this slot
        tay
        lda (rY),y
        ; b5:5898 BITA #$80 ; b7 = request
        bit #$80
        ; b5:589A BEQ b5_loc_58CD
        beq b5_loc_58CD
        ; b5:589C LDB wall_slot
        ldx a:wall_slot
        stx z:rB
        ; b5:589F ANDA #$7F
        and #$7F
        ; b5:58A1 ORA #$40 ; b7 off, b6 on: running. The low bits are the wall number
        ora #$40
        ; b5:58A3 STA B,Y
        ldy z:rB
        sta (rY),y
        ; b5:58A5 STA <<2,S
        tsx
        sta a:$2101+2,x
        ; b5:58A7 LDY #wall_break_items ; record by wall number
        ldx #<(wall_break_items)
        stx z:rY
        ldx #>(wall_break_items)
        stx z:rY+1
        ; b5:58AB ANDA #$0F ; wall number ...
        and #$0F
        ; b5:58AD STA <$1E,X ; ... +$1E of the item, for the end of the animation
        ldy #30
        sta (rX),y
        ; b5:58B0 LSLA  ; 8 bytes per record
        asl a
        ; b5:58B1 LSLA
        asl a
        ; b5:58B2 LSLA
        asl a
        ; b5:58B3 LEAY A,Y
        clx
        tay
        bpl L558_
        dex
L558_:
        clc
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        ; b5:58B5 JSR item_init ; position, type, kind
        jsr item_init
        ; b5:58B8 CLR <$18,X ; step 0
        ldy #24
        cla
        sta (rX),y
        clc
        ; b5:58BB LDY #wall_break_pose ; first picture
        ldx #<(wall_break_pose)
        stx z:rY
        ldx #>(wall_break_pose)
        stx z:rY+1
        ; b5:58BF LDA ,Y
        lda (rY)
        ; b5:58C1 STA <<2,X
        ldy #2
        sta (rX),y
        ; b5:58C3 LDA #$04 ; 4 updates per picture = 8 frames
        lda #$04
        ; b5:58C5 STA <$19,X
        ldy #25
        sta (rX),y
        ; b5:58C8 LDA #$87 ; sound $87: wall breaks
        lda #$87
        ; b5:58CA JSR sound_play_b5
        jsr sound_play_b5
b5_loc_58CD:
        ; b5:58CD LEAS <<4,S
        plx
        plx
        plx
        plx
        ; b5:58CF RTS
        rts

; Mission 3: serve trap_req[trap_slot]: b7 set = create item kind $0B, a stone block that shoots out of the wall.
trap_spawn:
        ; b5:5900 LDA <mission
        lda z:mission
        ; b5:5902 CMPA #$03
        cmp #$03
        ; b5:5904 BNE b5_loc_5911
        bne b5_loc_5911
        ; b5:5906 LDA trap_slot ; slot = player
        lda a:trap_slot
        ; b5:5909 LDY #trap_req ; request of this slot
        ldx #<(trap_req)
        stx z:rY
        ldx #>(trap_req)
        stx z:rY+1
        ; b5:590D LDB A,Y
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; b5:590F BMI b5_loc_5912 ; b7 = request
        bmi b5_loc_5912
b5_loc_5911:
        ; b5:5911 RTS
        rts
b5_loc_5912:
        ; b5:5912 LEAS <<-1,S
        phx
        ; b5:5914 STB ,S
        tsx
        tay
        lda z:rB
        sta a:$2101+0,x
        say
        ; b5:5916 JSR item_find_free
        jsr item_find_free
        ; b5:5919 BCC b5_loc_5948 ; no free record: next frame
        bcc b5_loc_5948
        ; b5:591B LDB ,S
        tsx
        ldy a:$2101+0,x
        sty z:rB
        ; b5:591D ANDB #$1F ; number of the block
        tax
        lda z:rB
        and #$1F
        sta z:rB
        sax
        ; b5:591F ORB #$40 ; b6 = running
        tax
        lda z:rB
        ora #$40
        sta z:rB
        sax
        ; b5:5921 STB A,Y
        tay
        lda z:rB
        sta (rY),y
        ; b5:5923 ANDB #$1F
        lda z:rB
        and #$1F
        sta z:rB
        ; b5:5925 STB <$1E,X ; +$1E of the item: number, needed to free the slot
        lda z:rB
        ldy #30
        sta (rX),y
        ; b5:5928 LDY #trap_items ; record by number
        ldx #<(trap_items)
        stx z:rY
        ldx #>(trap_items)
        stx z:rY+1
        ; b5:592C LSLB  ; 8 bytes per record
        asl z:rB
        ; b5:592D LSLB
        asl z:rB
        ; b5:592E LSLB
        asl z:rB
        ; b5:592F CLRA
        cla
        ; b5:5930 LEAY D,Y
        tax
        clc
        lda z:rB
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        ; b5:5932 JSR item_init
        jsr item_init
        ; b5:5935 LDA #$02 ; pose 2 = just showing
        lda #$02
        ; b5:5937 STA <<2,X
        ldy #2
        sta (rX),y
        ; b5:5939 LDA #$02 ; 2 updates
        lda #$02
        ; b5:593B STA <$19,X
        ldy #25
        sta (rX),y
        ; b5:593E CLR <$18,X ; step 0, not mirrored
        ldy #24
        cla
        sta (rX),y
        ; b5:5941 CLR <<3,X
        ldy #3
        cla
        sta (rX),y
        clc
        ; b5:5943 LDA #$8B ; sound $8B
        lda #$8B
        ; b5:5945 JSR sound_play_b5
        jsr sound_play_b5
b5_loc_5948:
        ; b5:5948 LEAS <<1,S
        plx
        ; b5:594A RTS
        rts

; Serve door_request, set at b0:5249 (b7 = open) and b0:5388 (b6 = close), low bits 0 = garage of mission 0, 1 = door of mission 2.
; Creates item kind $0C for the movement. b5 = accepted.
door_spawn:
        ; b5:59DB LDA door_request
        lda a:door_request
        ; b5:59DE BMI b5_loc_59E5
        bmi b5_loc_59E5
        ; b5:59E0 BITA #$40
        bit #$40
        ; b5:59E2 BNE b5_loc_59F7
        bne b5_loc_59F7
b5_loc_59E4:
        ; b5:59E4 RTS
        rts
b5_loc_59E5:
        ; b5:59E5 JSR item_find_free ; open: steps count up from 0
        jsr item_find_free
        ; b5:59E8 BCC b5_loc_59E4 ; no free record: next frame
        bcc b5_loc_59E4
        ; b5:59EA LDA <$16,X ; +$16 b7 clear = opening
        ldy #22
        lda (rX),y
        ; b5:59ED ANDA #$7F
        and #$7F
        ; b5:59EF STA <$16,X
        ldy #22
        sta (rX),y
        ; b5:59F2 CLR <$18,X ; steps count up from 0
        ldy #24
        cla
        sta (rX),y
        ; b5:59F5 BRA door_spawn_create
        bra door_spawn_create
b5_loc_59F7:
        ; b5:59F7 JSR item_find_free ; close: +$16 b7, steps count down from 1
        jsr item_find_free
        ; b5:59FA BCC b5_loc_59E4
        bcc b5_loc_59E4
        ; b5:59FC LDA <$16,X ; +$16 b7 set = closing; for this kind the bit does not mean "carried"
        ldy #22
        lda (rX),y
        ; b5:59FF ORA #$80
        ora #$80
        ; b5:5A01 STA <$16,X
        ldy #22
        sta (rX),y
        ; b5:5A04 LDA #$01 ; steps count down from 1
        lda #$01
        ; b5:5A06 STA <$18,X
        ldy #24
        sta (rX),y
door_spawn_create:
        ; b5:5A09 LDA <$18,X ; first picture and time
        ldy #24
        lda (rX),y
        ; b5:5A0C LSLA
        asl a
        ; b5:5A0D LDY #door_steps
        ldx #<(door_steps)
        stx z:rY
        ldx #>(door_steps)
        stx z:rY+1
        ; b5:5A11 LDB A,Y
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; b5:5A13 STB <<2,X
        tax
        lda z:rB
        ldy #2
        sta (rX),y
        sax
        ; b5:5A15 INCA
        inc a
        ; b5:5A16 LDB A,Y
        tay
        lda (rY),y
        sta z:rB
        ; b5:5A18 STB <$19,X
        lda z:rB
        ldy #25
        sta (rX),y
        ; b5:5A1B LDA door_request
        lda a:door_request
        ; b5:5A1E ANDA #$0F ; number of the door
        and #$0F
        ; b5:5A20 TFR A,B
        sta z:rB
        ; b5:5A22 ORA #$20 ; b5 = accepted, the request bits are gone
        ora #$20
        ; b5:5A24 STA door_request
        sta a:door_request
        ; b5:5A27 LDY #door_items
        ldx #<(door_items)
        stx z:rY
        ldx #>(door_items)
        stx z:rY+1
        ; b5:5A2B LSLB  ; 8 bytes per record
        asl z:rB
        ; b5:5A2C LSLB
        asl z:rB
        ; b5:5A2D LSLB
        asl z:rB
        ; b5:5A2E LEAY B,Y ; record of this door
        lda z:rB
        clx
        tay
        bpl L559_
        dex
L559_:
        clc
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        ; b5:5A30 JSR item_init
        jsr item_init
        ; b5:5A33 RTS
        rts

; Mission 3, camera past $1610: three stone statues with spears (kind 9) are created one after the other when the camera passes their first word.
ambusher_spawn:
        ; b5:5B06 LEAS <<-1,S ; ,S = number of the statue
        phx
        ; b5:5B08 LDA <mission
        lda z:mission
        ; b5:5B0A CMPA #$03
        cmp #$03
        ; b5:5B0C BNE ambusher_spawn_exit
        bne ambusher_spawn_exit
        ; b5:5B0E LDD <cam_x
        ldx z:cam_x+1
        stx z:rB
        lda z:cam_x
        ; b5:5B10 CMPD #$1610
        cmp #$16
        bne L562_
        ldx z:rB
        cpx #$10
L562_:
        ; b5:5B14 BCC b5_loc_5B19
        bcs b5_loc_5B19
ambusher_spawn_exit:
        ; b5:5B16 LEAS <<1,S
        plx
        ; b5:5B18 RTS
        rts
b5_loc_5B19:
        ; b5:5B19 LDA ambusher_spawned ; b0-b2 = statues created
        lda a:ambusher_spawned
        ; b5:5B1C ANDA #$07 ; all three done
        and #$07
        ; b5:5B1E CMPA #$07
        cmp #$07
        ; b5:5B20 BEQ ambusher_spawn_exit ; all three done
        beq ambusher_spawn_exit
        ; b5:5B22 CLRB  ; count the 1 bits from b0 up
        stz z:rB
        ; b5:5B23 LSRA
        lsr a
        ; b5:5B24 BCC b5_loc_5B2B
        bcc b5_loc_5B2B
        ; b5:5B26 INCB
        inc z:rB
        ; b5:5B27 LSRA
        lsr a
        ; b5:5B28 BCC b5_loc_5B2B
        bcc b5_loc_5B2B
        ; b5:5B2A INCB
        inc z:rB
b5_loc_5B2B:
        ; b5:5B2B STB ,S ; number of the next one, 0-2
        tsx
        lda z:rB
        sta a:$2101+0,x
        ; b5:5B2D LDY #ambusher_items
        ldx #<(ambusher_items)
        stx z:rY
        ldx #>(ambusher_items)
        stx z:rY+1
        ; b5:5B31 LSLB  ; 10 bytes per record: * 8 + * 2
        asl z:rB
        ; b5:5B32 LSLB
        asl z:rB
        ; b5:5B33 LSLB
        asl z:rB
        ; b5:5B34 ADDB ,S
        tsx
        lda z:rB
        clc
        adc a:$2101+0,x
        sta z:rB
        ; b5:5B36 ADDB ,S
        tsx
        lda z:rB
        clc
        adc a:$2101+0,x
        sta z:rB
        ; b5:5B38 LEAY B,Y
        lda z:rB
        clx
        tay
        bpl L563_
        dex
L563_:
        clc
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        ; b5:5B3A LDD ,Y++
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        inc z:rY
        bne L564_
        inc z:rY+1
L564_:
        inc z:rY
        bne L565_
        inc z:rY+1
L565_:
        ; b5:5B3C CMPD <cam_x ; camera x must be past the first word
        cmp z:cam_x
        bne L566_
        ldx z:rB
        cpx z:cam_x+1
L566_:
        ; b5:5B3F BCC b5_loc_5B64
        bcs b5_loc_5B64
        ; b5:5B41 JSR item_find_free
        jsr item_find_free
        ; b5:5B44 BCC b5_loc_5B64 ; no free record: next frame
        bcc b5_loc_5B64
        ; b5:5B46 JSR item_init
        jsr item_init
        ; b5:5B49 CLR <$1B,X ; state 0
        ldy #27
        cla
        sta (rX),y
        ; b5:5B4C LDY #ambusher_facing
        ldx #<(ambusher_facing)
        stx z:rY
        ldx #>(ambusher_facing)
        stx z:rY+1
        ; b5:5B50 LDB ,S
        tsx
        ldy a:$2101+0,x
        sty z:rB
        ; b5:5B52 LDA B,Y ; looks right or left
        ldy z:rB
        lda (rY),y
        ; b5:5B54 STA <<3,X
        ldy #3
        sta (rX),y
        ; b5:5B56 ORA #$00
        ora #$00
        ; b5:5B58 STA <<2,X ; pose 0; the ORA #0 before it has no effect
        ldy #2
        sta (rX),y
        ; b5:5B5A LDA ambusher_spawned
        lda a:ambusher_spawned
        ; b5:5B5D LEAY B,Y
        sta z:rT
        lda z:rB
        clx
        tay
        bpl L567_
        dex
L567_:
        clc
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        lda z:rT
        ; b5:5B5F ORA <<3,Y ; its bit, second row of the table
        ldy #3
        ora (rY),y
        ; b5:5B61 STA ambusher_spawned
        sta a:ambusher_spawned
b5_loc_5B64:
        ; b5:5B64 LEAS <<1,S
        plx
        ; b5:5B66 RTS
        rts

; Mission 2: two wooden planks at the bridge (x $C51 and $D67), created at the camera positions $B31 and $C47. Items of kind $11 without code of their own.
item11_spawn:
        ; b5:5B8B LEAS <<-1,S
        phx
        ; b5:5B8D LDA #$80 ; bit of the first item
        lda #$80
        ; b5:5B8F STA ,S
        tsx
        sta a:$2101+0,x
        ; b5:5B91 LDA <mission
        lda z:mission
        ; b5:5B93 CMPA #$02
        cmp #$02
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:5B95 BNE b5_loc_5BC8
        bne b5_loc_5BC8
        ; b5:5B97 LDA item_spawned ; b7, b6 = items created
        lda a:item_spawned
        ; b5:5B9A ANDA #$C0
        and #$C0
        ; b5:5B9C CMPA #$C0
        cmp #$C0
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:5B9E BEQ b5_loc_5BC8 ; both done
        beq b5_loc_5BC8
        ; b5:5BA0 LDY #item11_items
        ldx #<(item11_items)
        stx z:rY
        ldx #>(item11_items)
        stx z:rY+1
        ; b5:5BA4 LSLA  ; b7 into the carry: first one done, take the second record
        asl a
        ; b5:5BA5 BCC b5_loc_5BAD
        bcc b5_loc_5BAD
        ; b5:5BA7 LEAY <<$0A,Y
        tay
        clc
        lda z:rY
        adc #10
        sta z:rY
        bcc L568_
        inc z:rY+1
L568_:
        tya
        ; b5:5BA9 LDA #$40
        lda #$40
        ; b5:5BAB STA ,S
        tsx
        sta a:$2101+0,x
b5_loc_5BAD:
        ; b5:5BAD LDD <cam_x
        ldx z:cam_x+1
        stx z:rB
        lda z:cam_x
        ; b5:5BAF CMPD ,Y++ ; camera not there yet
        cmp (rY)
        bne L569_
        tax
        lda z:rB
        ldy #1
        cmp (rY),y
        sax
L569_:
        php
        inc z:rY
        bne L570_
        inc z:rY+1
L570_:
        inc z:rY
        bne L571_
        inc z:rY+1
L571_:
        plp
        rol a
        eor #1
        ror a
        ; b5:5BB2 BCS b5_loc_5BC8
        bcs b5_loc_5BC8
        ; b5:5BB4 JSR item_find_free
        jsr item_find_free
        ; b5:5BB7 BCC b5_loc_5BC8 ; no free record: next frame
        bcc b5_loc_5BC8
        ; b5:5BB9 JSR item_init
        jsr item_init
        ; b5:5BBC LDA #$03 ; pose 3
        lda #$03
        ; b5:5BBE STA <<2,X
        ldy #2
        sta (rX),y
        ; b5:5BC0 LDA item_spawned ; remember it
        lda a:item_spawned
        ; b5:5BC3 ORA ,S
        tsx
        ora a:$2101+0,x
        ; b5:5BC5 STA item_spawned
        sta a:item_spawned
b5_loc_5BC8:
        ; b5:5BC8 LEAS <<1,S
        plx
        ; b5:5BCA RTS
        rts

; Fill item X from the 8 byte record at Y: x, y, z, type (+1, picture set), kind (+$17); active, state 0. b6 (can be hit) stays clear.
item_init:
        ; b5:5BDF LDD ,Y++
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        inc z:rY
        bne L572_
        inc z:rY+1
L572_:
        inc z:rY
        bne L573_
        inc z:rY+1
L573_:
        ; b5:5BE1 STD <<4,X
        ldy #4
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b5:5BE3 LDD ,Y++
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        inc z:rY
        bne L574_
        inc z:rY+1
L574_:
        inc z:rY
        bne L575_
        inc z:rY+1
L575_:
        ; b5:5BE5 STD <<6,X
        ldy #6
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b5:5BE7 LDD ,Y++
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        inc z:rY
        bne L576_
        inc z:rY+1
L576_:
        inc z:rY
        bne L577_
        inc z:rY+1
L577_:
        ; b5:5BE9 STD <<8,X
        ldy #8
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b5:5BEB LDA ,Y+
        lda (rY)
        inc z:rY
        bne L578_
        inc z:rY+1
L578_:
        ; b5:5BED STA <<1,X
        ldy #1
        sta (rX),y
        ; b5:5BEF LDA ,Y ; kind selects the handler at $BBEC and BC27
        lda (rY)
        ; b5:5BF1 STA <$17,X
        ldy #23
        sta (rX),y
        ; b5:5BF4 LDA ,X ; b7 = active
        lda (rX)
        ; b5:5BF6 ORA #$80
        ora #$80
        ; b5:5BF8 STA ,X
        sta (rX)
        ; b5:5BFA CLR <$1B,X
        ldy #27
        tax
        cla
        sta (rX),y
        clc
        sax
        ; b5:5BFD RTS
        rts
item12_spawn_exit:
        ; b5:5BFE LEAS <<1,S ; exit of b5:5C01
        plx
        ; b5:5C00 RTS
        rts

; Mission 3: the two stone pillars beside the niche of the boss (x $1B00 and $1B50), drawn as sprites over the same picture in the background, both
; created from camera x $1A01 on. Items of kind $12 without code of their own.
item12_spawn:
        ; b5:5C01 LEAS <<-1,S ; ,S = number of the item
        phx
        ; b5:5C03 LDA <mission
        lda z:mission
        ; b5:5C05 CMPA #$03
        cmp #$03
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:5C07 BNE item12_spawn_exit
        bne item12_spawn_exit
        ; b5:5C09 LDA item12_spawned ; b0, b1 = items created
        lda a:item12_spawned
        ; b5:5C0C ANDA #$03
        and #$03
        ; b5:5C0E CMPA #$03
        cmp #$03
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:5C10 BEQ item12_spawn_exit ; both done
        beq item12_spawn_exit
        ; b5:5C12 CLRB
        stz z:rB
        ; b5:5C13 LSRA  ; first one done: number 1
        lsr a
        ; b5:5C14 BCC b5_loc_5C17
        bcc b5_loc_5C17
        ; b5:5C16 INCB
        inc z:rB
b5_loc_5C17:
        ; b5:5C17 STB ,S
        tsx
        lda z:rB
        sta a:$2101+0,x
        ; b5:5C19 LDY #item12_items
        ldx #<(item12_items)
        stx z:rY
        ldx #>(item12_items)
        stx z:rY+1
        ; b5:5C1D LSLB  ; 10 bytes per record
        asl z:rB
        ; b5:5C1E LSLB
        asl z:rB
        ; b5:5C1F LSLB
        asl z:rB
        ; b5:5C20 ADDB ,S
        tsx
        lda z:rB
        clc
        adc a:$2101+0,x
        sta z:rB
        ; b5:5C22 ADDB ,S
        tsx
        lda z:rB
        clc
        adc a:$2101+0,x
        sta z:rB
        ; b5:5C24 LEAY B,Y
        lda z:rB
        clx
        tay
        bpl L579_
        dex
L579_:
        clc
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        ; b5:5C26 LDD ,Y++
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        inc z:rY
        bne L580_
        inc z:rY+1
L580_:
        inc z:rY
        bne L581_
        inc z:rY+1
L581_:
        ; b5:5C28 CMPD <cam_x ; camera must be past the first word
        cmp z:cam_x
        bne L582_
        ldx z:rB
        cpx z:cam_x+1
L582_:
        rol a
        eor #1
        ror a
        ; b5:5C2B BCC item12_spawn_exit
        bcs *+5
        jmp item12_spawn_exit
        ; b5:5C2D JSR item_find_free
        jsr item_find_free
        ; b5:5C30 BCC item12_spawn_exit ; no free record: next frame
        bcs *+5
        jmp item12_spawn_exit
        ; b5:5C32 JSR item_init
        jsr item_init
        ; b5:5C35 LDY #item12_pose ; pose table, then the bits
        ldx #<(item12_pose)
        stx z:rY
        ldx #>(item12_pose)
        stx z:rY+1
        ; b5:5C39 LDB ,S
        tsx
        ldy a:$2101+0,x
        sty z:rB
        ; b5:5C3B LDA B,Y ; left pillar 1, right pillar 0
        ldy z:rB
        lda (rY),y
        ; b5:5C3D STA <<2,X
        ldy #2
        sta (rX),y
        ; b5:5C3F LDA item12_spawned
        lda a:item12_spawned
        ; b5:5C42 LEAY B,Y
        php
        sta z:rT
        lda z:rB
        clx
        tay
        bpl L583_
        dex
L583_:
        clc
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        lda z:rT
        plp
        ; b5:5C44 ORA <<2,Y ; its bit, 2 bytes behind the pose
        ldy #2
        ora (rY),y
        ; b5:5C46 STA item12_spawned
        sta a:item12_spawned
        ; b5:5C49 LEAS <<1,S
        plx
        ; b5:5C4B RTS
        rts

; Camera x $1A70 and up, once: the last boss on his seat, a picture only (kind $13). The entry walk of the boss (b1:5591) removes it and the real enemy gets up.
boss_stand_in_spawn:
        ; b5:5C69 LDA item_spawned ; b4 = done
        lda a:item_spawned
        ; b5:5C6C BITA #$10
        bit #$10
        ; b5:5C6E BNE b5_loc_5C93
        bne b5_loc_5C93
        ; b5:5C70 LDD <cam_x
        ldx z:cam_x+1
        stx z:rB
        lda z:cam_x
        ; b5:5C72 CMPD #$1A70
        cmp #$1A
        bne L584_
        ldx z:rB
        cpx #$70
L584_:
        rol a
        eor #1
        ror a
        ; b5:5C76 BCS b5_loc_5C93
        bcs b5_loc_5C93
        ; b5:5C78 JSR item_find_free
        jsr item_find_free
        ; b5:5C7B BCC b5_loc_5C93 ; no free record: next frame
        bcc b5_loc_5C93
        ; b5:5C7D LDA item_spawned ; b4 = done
        lda a:item_spawned
        ; b5:5C80 ORA #$10
        ora #$10
        ; b5:5C82 STA item_spawned
        sta a:item_spawned
        ; b5:5C85 LDY #boss_stand_in_item
        ldx #<(boss_stand_in_item)
        stx z:rY
        ldx #>(boss_stand_in_item)
        stx z:rY+1
        ; b5:5C89 JSR item_init
        jsr item_init
        ; b5:5C8C LDA #$5C ; pose $5C of picture set 2 = the boss sitting
        lda #$5C
        ; b5:5C8E STA <<2,X
        ldy #2
        sta (rX),y
        ; b5:5C90 STX intro_prop ; pointer for b1:5591
        ldx z:rX
        stx a:intro_prop+1
        ldx z:rX+1
        stx a:intro_prop
b5_loc_5C93:
        ; b5:5C93 RTS
        rts
