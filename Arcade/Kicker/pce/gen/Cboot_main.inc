run_task:
        ; 61A9 ANDA #$7F
        and #<($7F)
        ; 61AB LDU #$FFFF
        ldx #<($FFFF-80)
        stx rRU
        ldx #>($FFFF-80)
        stx rRU+1
        ; 61AE STU ,X++
        ldy #81
        tax
        clc
        lda rRU
        adc #80
        sta (rRX),y
        dey
        lda rRU+1
        adc #0
        sta (rRX),y
        sax
        tax
        clc
        lda rRX
        adc #2
        sta rRX
        bcc L1_
        inc rRX+1
L1_:
        txa
        ; 61B0 CMPX #$2B7F
        ldx rRX+1
        cpx #>($2B7F-80)
        bne L2_
        ldx rRX
        cpx #<($2B7F-80)
L2_:
        ; 61B3 BLS loc_61B8
        bcc loc_61B8
        beq loc_61B8
        ; 61B5 LDX #task_queue
        ldx #<(task_queue-80)
        stx rRX
        ldx #>(task_queue-80)
        stx rRX+1
loc_61B8:
        ; 61B8 STX <task_rd
        tax
        clc
        lda rRX
        adc #80
        sta task_rd+1
        lda rRX+1
        adc #0
        sta task_rd
        sax
        ; 61BA LDX #task_table
        ldx #<(task_table-80)
        stx rRX
        ldx #>(task_table-80)
        stx rRX+1
        ; 61BD JSR [A,X]
        clc
        adc #80
        tay
        lda (rRX),y
        sta rJ+1
        iny
        lda (rRX),y
        sta rJ
        jsr rcall_J
main_loop:
        ; 61BF LDX <task_rd
        lda task_rd+1
        sec
        sbc #80
        sta rRX
        lda task_rd
        sbc #0
        sta rRX+1
        ; 61C1 LDD ,X
        ldy #81
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 61C3 LSLA 
        jsr task_arg_again
        asl a
        ; 61C4 BCC run_task
        jcc run_task
        ; 61C6 BSR blink_player_indicator
        jsr blink_player_indicator
        ; 61C8 BRA main_loop
        bra main_loop
blink_player_indicator:
        ; 61CA TST <game_active
        ldx game_active
        ; 61CC BEQ loc_61FE
        beq loc_61FE
        ; 61CE LDB <frame_count_lo
        ldx frame_count_lo
        stx rB
        ; 61D0 BITB #$0F
        lda rB
        and #<($0F)
        ; 61D2 BEQ loc_61FE
        beq loc_61FE
        ; 61D4 BITB #$10
        lda rB
        and #<($10)
        ; 61D6 BEQ loc_61EA
        beq loc_61EA
        ; 61D8 LDX #vram_3FA0
        ldx #<(vram_3FA0-80)
        stx rRX
        ldx #>(vram_3FA0-80)
        stx rRX+1
        ; 61DB TST <cur_player
        ldx cur_player
        ; 61DD BEQ loc_61E2
        beq loc_61E2
        ; 61DF LDX #vram_3D20
        ldx #<(vram_3D20-80)
        stx rRX
        ldx #>(vram_3D20-80)
        stx rRX+1
loc_61E2:
        ; 61E2 LDA #$10
        lda #<($10)
        ; 61E4 STA ,X
        ldy #80
        jsr vputX
        ; 61E6 STA <-$20,X
        ldy #48
        jsr vputX
        ; 61E9 RTS 
        rts
loc_61EA:
        ; 61EA LDX #vram_3FA0
        ldx #<(vram_3FA0-80)
        stx rRX
        ldx #>(vram_3FA0-80)
        stx rRX+1
        ; 61ED LDB #$01
        ldx #<($01)
        stx rB
        ; 61EF TST <cur_player
        ldx cur_player
        ; 61F1 BEQ loc_61F7
        beq loc_61F7
        ; 61F3 LDX #vram_3D20
        ldx #<(vram_3D20-80)
        stx rRX
        ldx #>(vram_3D20-80)
        stx rRX+1
        ; 61F6 INCB 
        inc rB
loc_61F7:
        ; 61F7 STB ,X
        ldy #80
        tax
        lda rB
        phx
        jsr vputX
        plx
        sax
        ; 61F9 LDB #$20
        ldx #<($20)
        stx rB
        ; 61FB STB <-$20,X
        ldy #48
        tax
        lda rB
        phx
        jsr vputX
        plx
        sax
loc_61FE:
        ; 61FE RTS 
        rts
