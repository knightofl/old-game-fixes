post_task:
        ; 65F2 LDY <task_wr
        tax
        lda task_wr+1
        sec
        sbc #80
        sta rRY
        lda task_wr
        sbc #0
        sta rRY+1
        sax
        ; 65F5 STD ,Y++
        ldy #80
        sta (rRY),y
        iny
        tax
        lda rB
        sta (rRY),y
        sax
        tax
        clc
        lda rRY
        adc #2
        sta rRY
        bcc L10_
        inc rRY+1
L10_:
        txa
        ; 65F7 CMPY #$2B7F
        ldx rRY+1
        cpx #>($2B7F-80)
        bne L11_
        ldx rRY
        cpx #<($2B7F-80)
L11_:
        ; 65FB BLS loc_6601
        bcc loc_6601
        beq loc_6601
        ; 65FD LDY #task_queue
        ldx #<(task_queue-80)
        stx rRY
        ldx #>(task_queue-80)
        stx rRY+1
loc_6601:
        ; 6601 STY <task_wr
        tax
        clc
        lda rRY
        adc #80
        sta task_wr+1
        lda rRY+1
        adc #0
        sta task_wr
        sax
loc_6604:
        ; 6604 RTS 
        rts
post_task_list:
        ; 6605 LDD ,X++
        ldy #81
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        tax
        clc
        lda rRX
        adc #2
        sta rRX
        bcc L12_
        inc rRX+1
L12_:
        txa
        ; 6607 CMPA #$FF
        cmp #<($FF)
        ; 6609 BEQ loc_6604
        beq loc_6604
        ; 660B BSR post_task
        jsr post_task
        ; 660D BRA post_task_list
        bra post_task_list
set_anim_from_state:
        ; 660F LDB <<-3,X
        ldy #77
        lda (rRX),y
        sta rB
set_anim_from_type:
        ; 6611 LDA <<4,X
        ldy #84
        lda (rRX),y
set_anim:
        ; 6613 LSLA 
        asl a
        ; 6614 LDU #anim_set_tbl
        ldx #<(anim_set_tbl-80)
        stx rRU
        ldx #>(anim_set_tbl-80)
        stx rRU+1
        ; 6617 LDU A,U
        tax
        clc
        adc #81
        tay
        txa
        tax
        lda (rRU),y
        sec
        sbc #80
        sta rT
        dey
        lda (rRU),y
        sbc #0
        sta rRU+1
        lda rT
        sta rRU
        sax
        ; 6619 CMPA #$10
        cmp #<($10)
        ; 661B BEQ start_anim_1sprite
        jeq start_anim_1sprite
        ; 661D CMPA #$12
        cmp #<($12)
        ; 661F BEQ start_anim_1sprite
        jeq start_anim_1sprite
        ; 6621 BHI start_anim_4sprite
        beq L13_
        jcs start_anim_4sprite
L13_:
start_anim_2sprite:
        ; 6623 LSLB 
        asl rB
        ; 6624 LDD B,U
        tax
        lda rB
        clc
        adc #81
        tay
        txa
        lda (rRU),y
        sta rB
        dey
        lda (rRU),y
        ; 6626 STD <<-6,X
        ldy #74
        sta (rRX),y
        iny
        tax
        lda rB
        sta (rRX),y
        sax
        ; 6628 CLR <<-4,X
        ldy #76
        tax
        cla
        sta (rRX),y
        sax
step_anim_2sprite:
        ; 662A LDB <<-4,X
        ldy #76
        tax
        lda (rRX),y
        sta rB
        sax
        ; 662C BNE loc_664B
        jne loc_664B
        ; 662E LDY <<-6,X
        ldy #75
        lda (rRX),y
        sec
        sbc #80
        sta rRY
        dey
        lda (rRX),y
        sbc #0
        sta rRY+1
        ; 6631 LDD ,Y++
        jsr anim_null2
        ldy #81
        lda (rRY),y
        sta rB
        dey
        lda (rRY),y
        tax
        clc
        lda rRY
        adc #2
        sta rRY
        bcc L14_
        inc rRY+1
L14_:
        txa
        ; 6633 STA <<-8,X
        ldy #72
        sta (rRX),y
        ; 6635 STB <<-7,X
        ldy #73
        lda rB
        sta (rRX),y
        ; 6637 LDA ,Y+
        ldy #80
        lda (rRY),y
        inc rRY
        bne L15_
        inc rRY+1
L15_:
        ; 6639 STD <$18,X
        ldy #104
        sta (rRX),y
        iny
        tax
        lda rB
        sta (rRX),y
        sax
        ; 663C LDB ,Y+
        ldy #80
        tax
        lda (rRY),y
        sta rB
        sax
        inc rRY
        bne L16_
        inc rRY+1
L16_:
        ldx rB
        ; 663E BPL loc_6645
        bpl loc_6645
        ; 6640 LDY ,Y++
        ldy #81
        tax
        lda (rRY),y
        sec
        sbc #80
        sta rT
        dey
        lda (rRY),y
        sbc #0
        sta rRY+1
        lda rT
        sta rRY
        sax
        ; 6643 ANDB #$7F
        tax
        lda rB
        and #<($7F)
        sta rB
        sax
loc_6645:
        ; 6645 STB <<-4,X
        ldy #76
        tax
        lda rB
        sta (rRX),y
        sax
        ; 6647 STY <<-6,X
        ldy #75
        tax
        clc
        lda rRY
        adc #80
        sta (rRX),y
        dey
        lda rRY+1
        adc #0
        sta (rRX),y
        sax
        ; 664A RTS 
        rts
loc_664B:
        ; 664B DEC <<-4,X
        ldy #76
        tax
        lda (rRX),y
        dec a
        sta (rRX),y
        sax
        ; 664D RTS 
        rts
start_anim_4sprite:
        ; 664E LSLB 
        asl rB
        ; 664F LDD B,U
        tax
        lda rB
        clc
        adc #81
        tay
        txa
        lda (rRU),y
        sta rB
        dey
        lda (rRU),y
        ; 6651 STD <<-6,X
        ldy #74
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 6653 CLR <<-4,X
        ldy #76
        cla
        sta (rRX),y
step_anim_4sprite:
        ; 6655 LDB <<-4,X
        ldy #76
        lda (rRX),y
        sta rB
        ; 6657 BNE loc_668A
        jne loc_668A
        ; 6659 LDY <<-6,X
        ldy #75
        lda (rRX),y
        sec
        sbc #80
        sta rRY
        dey
        lda (rRX),y
        sbc #0
        sta rRY+1
        ; 665C LDD ,Y++
        jsr anim_null4
        ldy #81
        lda (rRY),y
        sta rB
        dey
        lda (rRY),y
        tax
        clc
        lda rRY
        adc #2
        sta rRY
        bcc L17_
        inc rRY+1
L17_:
        txa
        ; 665E STA <<-8,X
        ldy #72
        sta (rRX),y
        ; 6660 LDA <<-7,X
        ldy #73
        lda (rRX),y
        ; 6662 ANDA #$0F
        and #<($0F)
        ; 6664 STA <<-7,X
        ldy #73
        sta (rRX),y
        ; 6666 ANDB #$F0
        lda rB
        and #<($F0)
        sta rB
        ; 6668 ORB <<-7,X
        ldy #73
        lda rB
        ora (rRX),y
        sta rB
        ; 666A STB <<-7,X
        ldy #73
        lda rB
        sta (rRX),y
        ; 666C LDA ,Y+
        ldy #80
        lda (rRY),y
        inc rRY
        bne L18_
        inc rRY+1
L18_:
        ; 666E STD <$18,X
        ldy #104
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 6671 LDA ,Y+
        ldy #80
        lda (rRY),y
        inc rRY
        bne L19_
        inc rRY+1
L19_:
        ; 6673 STD <$38,X
        ldy #136
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 6676 LDA ,Y+
        ldy #80
        lda (rRY),y
        inc rRY
        bne L20_
        inc rRY+1
L20_:
        ; 6678 STD <$58,X
        ldy #168
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 667B LDB ,Y+
        ldy #80
        lda (rRY),y
        sta rB
        inc rRY
        bne L21_
        inc rRY+1
L21_:
        ldx rB
        ; 667D BPL loc_6684
        bpl loc_6684
        ; 667F LDY ,Y++
        ldy #81
        lda (rRY),y
        sec
        sbc #80
        sta rT
        dey
        lda (rRY),y
        sbc #0
        sta rRY+1
        lda rT
        sta rRY
        ; 6682 ANDB #$7F
        lda rB
        and #<($7F)
        sta rB
loc_6684:
        ; 6684 STB <<-4,X
        ldy #76
        lda rB
        sta (rRX),y
        ; 6686 STY <<-6,X
        ldy #75
        clc
        lda rRY
        adc #80
        sta (rRX),y
        dey
        lda rRY+1
        adc #0
        sta (rRX),y
        ; 6689 RTS 
        rts
loc_668A:
        ; 668A DEC <<-4,X
        ldy #76
        lda (rRX),y
        dec a
        sta (rRX),y
        ; 668C RTS 
        rts
start_anim_1sprite:
        ; 668D LSLB 
        asl rB
        ; 668E LDD B,U
        tax
        lda rB
        clc
        adc #81
        tay
        txa
        lda (rRU),y
        sta rB
        dey
        lda (rRU),y
        ; 6690 STD <<-6,X
        ldy #74
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 6692 CLR <<-4,X
        ldy #76
        cla
        sta (rRX),y
step_anim_1sprite:
        ; 6694 LDB <<-4,X
        ldy #76
        lda (rRX),y
        sta rB
        ; 6696 BNE loc_66B0
        bne loc_66B0
        ; 6698 LDY <<-6,X
        ldy #75
        lda (rRX),y
        sec
        sbc #80
        sta rRY
        dey
        lda (rRX),y
        sbc #0
        sta rRY+1
        ; 669B LDD ,Y++
        jsr anim_null1
        ldy #81
        lda (rRY),y
        sta rB
        dey
        lda (rRY),y
        tax
        clc
        lda rRY
        adc #2
        sta rRY
        bcc L22_
        inc rRY+1
L22_:
        txa
        ; 669D STA <<-8,X
        ldy #72
        sta (rRX),y
        ; 669F STB <<-7,X
        ldy #73
        lda rB
        sta (rRX),y
        ; 66A1 LDB ,Y+
        ldy #80
        lda (rRY),y
        sta rB
        inc rRY
        bne L23_
        inc rRY+1
L23_:
        ldx rB
        ; 66A3 BPL loc_66AA
        bpl loc_66AA
        ; 66A5 LDY ,Y++
        ldy #81
        lda (rRY),y
        sec
        sbc #80
        sta rT
        dey
        lda (rRY),y
        sbc #0
        sta rRY+1
        lda rT
        sta rRY
        ; 66A8 ANDB #$7F
        lda rB
        and #<($7F)
        sta rB
loc_66AA:
        ; 66AA STB <<-4,X
        ldy #76
        lda rB
        sta (rRX),y
        ; 66AC STY <<-6,X
        ldy #75
        clc
        lda rRY
        adc #80
        sta (rRX),y
        dey
        lda rRY+1
        adc #0
        sta (rRX),y
        ; 66AF RTS 
        rts
loc_66B0:
        ; 66B0 DEC <<-4,X
        ldy #76
        lda (rRX),y
        dec a
        sta (rRX),y
        ; 66B2 RTS 
        rts
print_hidden_message:
        ; 66B3 LDX ,U++
        ldy #81
        lda (rRU),y
        sec
        sbc #80
        sta rT
        dey
        lda (rRU),y
        sbc #0
        sta rRX+1
        lda rT
        sta rRX
        tax
        clc
        lda rRU
        adc #2
        sta rRU
        bcc L24_
        inc rRU+1
L24_:
        txa
        ; 66B5 LDB #$80
        ldx #<($80)
        stx rB
loc_66B7:
        ; 66B7 LDA ,U+
        ldy #80
        lda (rRU),y
        inc rRU
        bne L25_
        inc rRU+1
L25_:
        ; 66B9 CMPA #$3F
        cmp #<($3F)
        ; 66BB BEQ loc_66CA
        beq loc_66CA
        ; 66BD SUBA #$30
        sec
        sbc #<($30)
        ; 66BF STA ,X
        ldy #80
        jsr vputX
        ; 66C1 STB >-$400,X
        ldy #80
        tax
        lda rB
        phx
        jsr vput4X
        plx
        sax
        ; 66C5 LEAX <-$20,X
        tax
        sec
        lda rRX
        sbc #32
        sta rRX
        bcs L26_
        dec rRX+1
L26_:
        txa
        ; 66C8 BRA loc_66B7
        bra loc_66B7
loc_66CA:
        ; 66CA RTS 
        rts
