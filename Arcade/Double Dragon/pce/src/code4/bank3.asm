; CODE4: translated from the arcade code b3:7209 - b3:7E6B

; First frame of a new state (+$1B b7 clear): preparation of the state, counters cleared. In: X = record
end_npc_state_begin:
        ; b3:7209 LDA <$1B,X
        ldy #27
        lda (rX),y
        ; b3:720C BMI b3_loc_7228 ; state already running
        bmi b3_loc_7228
        ; b3:720E ORA #$80
        ora #$80
        ; b3:7210 STA <$1B,X
        ldy #27
        sta (rX),y
        ; b3:7213 LDB #$81 ; active, movement mode 1
        ldx #$81
        stx z:rB
        ; b3:7215 STB ,X
        tax
        lda z:rB
        sta (rX)
        sax
        ; b3:7217 CLR <<$0E,X ; speed 0
        ldy #14
        tax
        cla
        sta (rX),y
        sax
        ; b3:7219 ANDA #$7F ; state number
        and #$7F
        ; b3:721B LSLA
        asl a
        ; b3:721C LDY #end_npc_begin_tbl
        ldx #<(end_npc_begin_tbl)
        stx z:rY
        ldx #>(end_npc_begin_tbl)
        stx z:rY+1
        ; b3:7220 JSR [A,Y] ; may change mode and speed
        tax
        jsr JT_b3_7220
        ; b3:7222 CLR <$19,X ; frame counter, picture step
        ldy #25
        tax
        cla
        sta (rX),y
        sax
        ; b3:7225 CLR <$18,X
        ldy #24
        tax
        cla
        sta (rX),y
        clc
        sax
b3_loc_7228:
        ; b3:7228 RTS
        rts

; States 2, 4, 5, 7: nothing to prepare
end_npc_begin_nop:
        ; b3:7239 RTS
        rts

; State 0: no effect, b0 of +$31 of this record is not read
end_npc_begin_0:
        ; b3:723A LDA <$31,X
        ldy #49
        lda (rX),y
        ; b3:723D ORA #$01 ; b0 of +$31
        ora #$01
        ; b3:723F STA <$31,X
        ldy #49
        sta (rX),y
        ; b3:7242 RTS
        rts

; States 1 and 6: start falling from rest. Movement mode 2: each frame the speed grows by the word at +$0D = $0020, 1/8 pixel
end_npc_begin_fall:
        ; b3:7243 LDA ,X
        lda (rX)
        ; b3:7245 ANDA #$F0
        and #$F0
        ; b3:7247 ORA #$02 ; movement mode 2 = free fall
        ora #$02
        ; b3:7249 STA ,X
        sta (rX)
        ; b3:724B LDD #$0000 ; speed in X
        stz z:rB
        lda #$00
        ; b3:724E STD <<$0F,X
        ldy #15
        sta (rX),y
        tax
        lda z:rB
        iny
        sta (rX),y
        sax
        ; b3:7250 STD <$11,X ; speed in Z
        ldy #17
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b3:7253 LDD #$0020 ; gravity
        ldx #$20
        stx z:rB
        lda #$00
        ; b3:7256 STD <<$0D,X
        ldy #13
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b3:7258 LDA <$1B,X ; which of the two states
        ldy #27
        lda (rX),y
        ; b3:725B ANDA #$7F
        and #$7F
        ; b3:725D CMPA #$06
        cmp #$06
        ; b3:725F BNE b3_loc_7266
        bne b3_loc_7266
        ; b3:7261 LDA #$80 ; state 6: opens the trap door zone (map box type 7, b4:7358). State 6 is never set (b3:7393); in play the zone is opened by a leftover of mission 2 instead (b4:4277)
        lda #$80
        ; b3:7263 STA trap_door_flags
        sta a:trap_door_flags
b3_loc_7266:
        ; b3:7266 RTS
        rts

; State 3: walks right with speed 4 (measured: 1/2 pixel per pass), sound 06 (music of the ending)
end_npc_begin_walk:
        ; b3:7267 LDA #$04
        lda #$04
        ; b3:7269 STA <<$0E,X
        ldy #14
        sta (rX),y
        ; b3:726B LDA #$40 ; angle: to the right
        lda #$40
        ; b3:726D STA <<$0D,X
        ldy #13
        sta (rX),y
        ; b3:726F LDA #$06
        lda #$06
        ; b3:7271 LBSR b3_sound_play
        jsr b3_sound_play
        ; b3:7274 RTS
        rts

; State 5: four pictures of both together, 32, 32, 255 and 32 frames; the player himself is not drawn (b3:71DE).
; Sound $9A at frame 20 of the second picture, $FE (music off) at frame 16 of the third
end_npc_together:
        ; b3:7329 LDA <$18,X
        ldy #24
        lda (rX),y
        ; b3:732C CMPA #$01 ; second picture
        cmp #$01
        ; b3:732E BNE b3_loc_733C
        bne b3_loc_733C
        ; b3:7330 LDA <$19,X
        ldy #25
        lda (rX),y
        ; b3:7333 CMPA #$14 ; frame 20
        cmp #$14
        ; b3:7335 BNE b3_loc_733C
        bne b3_loc_733C
        ; b3:7337 LDA #$9A ; sound $9A
        lda #$9A
        ; b3:7339 LBSR b3_sound_play
        jsr b3_sound_play
b3_loc_733C:
        ; b3:733C LDA <$18,X
        ldy #24
        lda (rX),y
        ; b3:733F CMPA #$02 ; third picture
        cmp #$02
        ; b3:7341 BNE b3_loc_734F
        bne b3_loc_734F
        ; b3:7343 LDA <$19,X
        ldy #25
        lda (rX),y
        ; b3:7346 CMPA #$10 ; frame 16
        cmp #$10
        ; b3:7348 BNE b3_loc_734F
        bne b3_loc_734F
        ; b3:734A LDA #$FE ; music off
        lda #$FE
        ; b3:734C LBSR b3_sound_play
        jsr b3_sound_play
b3_loc_734F:
        ; b3:734F LDY #end_npc_poses_p1 ; pictures for player 1
        ldx #<(end_npc_poses_p1)
        stx z:rY
        ldx #>(end_npc_poses_p1)
        stx z:rY+1
        ; b3:7353 LDA <$13,X
        ldy #19
        lda (rX),y
        ; b3:7356 BEQ b3_loc_735C ; +$13: number of the player
        beq b3_loc_735C
        ; b3:7358 LDY #end_npc_poses_p2 ; not in the logs: only when player 2 is the survivor
        ldx #<(end_npc_poses_p2)
        stx z:rY
        ldx #>(end_npc_poses_p2)
        stx z:rY+1
b3_loc_735C:
        ; b3:735C LDB <$18,X ; picture of the step
        ldy #24
        lda (rX),y
        sta z:rB
        ; b3:735F LDA B,Y
        ldy z:rB
        lda (rY),y
        ; b3:7361 STA <<2,X
        ldy #2
        sta (rX),y
        ; b3:7363 INC <$19,X ; frame counter
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; b3:7366 LDY #end_npc_pose_times
        ldx #<(end_npc_pose_times)
        stx z:rY
        ldx #>(end_npc_pose_times)
        stx z:rY+1
        ; b3:736A LDB <$18,X ; time of the step
        ldy #24
        lda (rX),y
        sta z:rB
        ; b3:736D LDA <$19,X
        ldy #25
        lda (rX),y
        ; b3:7370 CMPA B,Y ; shown long enough
        ldy z:rB
        cmp (rY),y
        ; b3:7372 BCS b3_loc_7386
        bcc b3_loc_7386
        ; b3:7374 CLR <$19,X ; next picture
        ldy #25
        cla
        sta (rX),y
        ; b3:7377 INC <$18,X
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; b3:737A LDA <$18,X
        ldy #24
        lda (rX),y
        ; b3:737D CMPA #$04 ; 4 pictures
        cmp #$04
        ; b3:737F BCS b3_loc_7386
        bcc b3_loc_7386
        ; b3:7381 LDA #$07 ; scene over
        lda #$07
        ; b3:7383 STA <$1B,X
        ldy #27
        sta (rX),y
b3_loc_7386:
        ; b3:7386 RTS
        rts

; Sound A, silent in attract mode unless DIP switch 1 b2 is set
b3_sound_play:
        ; b3:7E5D LDB <in_game
        ldx z:in_game
        stx z:rB
        ; b3:7E5F BNE b3_loc_7E68 ; in a game: always
        bne b3_loc_7E68
        ; b3:7E61 LDB IO_DSW1 ; not in the logs: the callers in this bank run only while a game is on
        ldx a:io_dsw1
        stx z:rB
        ; b3:7E64 ANDB #$04
        tax
        lda z:rB
        and #$04
        sta z:rB
        sax
        ; b3:7E66 BEQ b3_loc_7E6B ; off: silent
        beq b3_loc_7E6B
b3_loc_7E68:
        ; b3:7E68 STA IO_SOUNDLATCH ; the sound CPU is told
        jsr snd_cmd
b3_loc_7E6B:
        ; b3:7E6B RTS
        rts
