; CODE1: translated from the arcade code b1:420B - b1:430D

; State 1 (knocked down) with reaction +$22 = 8: death on the spot. In: X player or enemy. Called once per pass from $A8B4.
; Waits until the object is on the ground, shows 4 poses for 8 calls each, then takes it out of play and notes the lost life.
react8_death:
        ; b1:420B PSHS U,Y,X,B,A
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ldx z:rB
        phx
        pha
        ; b1:420D LDY #react8_poses
        ldx #<(react8_poses)
        stx z:rY
        ldx #>(react8_poses)
        stx z:rY+1
        ; b1:4211 LDA <$1B,X ; b7 of the state set: poses are running
        ldy #27
        lda (rX),y
        ; b1:4214 BMI b1_loc_4247
        bmi b1_loc_4247
        ; b1:4216 LDA <$15,X
        ldy #21
        lda (rX),y
        ; b1:4219 BITA #$40 ; b6 = in the air: wait
        tax
        and #$40
        sax
        ; b1:421B LBNE b1_loc_4277
        beq *+5
        jmp b1_loc_4277
        ; b1:421F JSR far_state_begin ; clears step +$18 and timer +$19, sets b7 of the state
        jsr state_begin
        ; b1:4222 LDA ,Y ; first pose, facing in b7
        lda (rY)
        ; b1:4224 ORA <<3,X
        ldy #3
        ora (rX),y
        ; b1:4226 STA <<2,X
        ldy #2
        sta (rX),y
        ; b1:4228 LDA #$08 ; 8 calls per pose
        lda #$08
        ; b1:422A STA <$19,X
        ldy #25
        sta (rX),y
        ; b1:422D LDA <$21,X ; item code: drop what is carried
        ldy #33
        lda (rX),y
        ; b1:4230 BEQ b1_loc_423A
        beq b1_loc_423A
        ; b1:4232 JSR drop_held_item ; not reached: whoever gets here has dropped the item when he was knocked down before
        jsr drop_held_item
        ; b1:4235 LDA #$01 ; Y = the item: state 1
        lda #$01
        ; b1:4237 STA <$1B,Y
        ldy #27
        sta (rY),y
b1_loc_423A:
        ; b1:423A LDA <$16,X
        ldy #22
        lda (rX),y
        ; b1:423D ANDA #$F9 ; no longer drawn as part of a pair
        and #$F9
        ; b1:423F STA <$16,X
        ldy #22
        sta (rX),y
        ; b1:4242 LDA #$97 ; sound $97
        lda #$97
        ; b1:4244 JSR b1_sound_play
        jsr far_s_b1_sound_play
b1_loc_4247:
        ; b1:4247 DEC <$19,X
        ldy #25
        lda (rX),y
        dec a
        sta (rX),y
        ; b1:424A BNE b1_loc_4261 ; pose goes on
        bne b1_loc_4277
        ; b1:424C INC <$18,X
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; b1:424F LDA <$18,X
        ldy #24
        lda (rX),y
        ; b1:4252 CMPA #$04
        cmp #$04
        rol a
        eor #1
        ror a
        ; b1:4254 BCC b1_loc_4263 ; all four poses shown
        bcc b1_loc_4263
        ; b1:4256 LDB A,Y ; next pose
        tay
        lda (rY),y
        sta z:rB
        ; b1:4258 ORB <<3,X ; facing in b7
        lda z:rB
        ldy #3
        ora (rX),y
        sta z:rB
        ; b1:425A STB <<2,X
        lda z:rB
        ldy #2
        sta (rX),y
        ; b1:425C LDB #$08
        ldx #$08
        stx z:rB
        ; b1:425E STB <$19,X ; 8 calls for this one too
        lda z:rB
        ldy #25
        sta (rX),y
b1_loc_4261:
        ; b1:4261 BRA b1_loc_4277
        bra b1_loc_4277
b1_loc_4263:
        ; b1:4263 CLR ,X ; not active any more
        cla
        sta (rX)
        ; b1:4265 LDA <$4C,X ; +$4C is the status of a player; this reaction is only given to players (9D1C, b5:6E45), an enemy has no such byte
        ldy #76
        lda (rX),y
        ; b1:4268 ORA #$80 ; +$4C b7 = life lost, b5 = that was the last one
        ora #$80
        ; b1:426A TST <$48,X ; lives left
        ldy #72
        tax
        lda (rX),y
        sax
        ; b1:426D BNE b1_loc_4271
        bne b1_loc_4271
        ; b1:426F ORA #$20 ; b5: the player is out of the game, enters his name
        ora #$20
b1_loc_4271:
        ; b1:4271 STA <$4C,X
        ldy #76
        sta (rX),y
        ; b1:4274 JSR final_duel_check
        jsr final_duel_check
b1_loc_4277:
        ; b1:4277 PULS A,B,X,Y,U,PC
        php
        ply
        sty z:rT
        pla
        plx
        stx z:rB
        plx
        stx z:rY+1
        plx
        stx z:rY
        ldy z:rT
        phy
        plp
        rts

; The last fight, player against player. In: X = the player who has just died or left. Only in mission 3 behind section 0 with time left.
; If the other one is alive and not falling he wins the game. Out: carry set = decided; cur_player = index of X.
final_duel_check:
        ; b1:4279 PSHS Y,X
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ; b1:427B LDA <mission
        lda z:mission
        ; b1:427D CMPA #$03 ; mission 3 = the last one
        cmp #$03
        ; b1:427F BNE b1_loc_42C9
        beq *+5
        jmp b1_loc_42C9
        ; b1:4281 TST <section
        ldx z:section
        ; b1:4283 BEQ b1_loc_42C9 ; section 0: both players still fight the gang
        beq b1_loc_42C9
        ; b1:4285 CLR <cur_player ; reached only after both players have beaten the last boss together ($B0A8)
        stz z:cur_player
        ; b1:4287 LDD clock_hi
        ldx a:clock_hi+1
        stx z:rB
        lda a:clock_hi
        tax
        bne L237_
        ldx z:rB
        beq L237_
        ldx #1
L237_:
        ; b1:428A BEQ b1_loc_42C9 ; time is over: no duel
        beq b1_loc_42C9
        ; b1:428C CMPX #$03A2 ; time left
        ldx z:rX+1
        cpx #$03
        bne L238_
        ldx z:rX
        cpx #$A2
L238_:
        ; b1:428F BEQ b1_loc_4298 ; X was player 1: the other one is player 2
        beq b1_loc_4298
        ; b1:4291 INC <cur_player
        inc z:cur_player
        ; b1:4293 LDX #player1 ; X was player 2: the other one is player 1
        ldx #<(player1)
        stx z:rX
        ldx #>(player1)
        stx z:rX+1
        ; b1:4296 BRA b1_loc_429B
        bra b1_loc_429B
b1_loc_4298:
        ; b1:4298 LEAX <$5E,X ; X = the other player from here on
        tay
        clc
        lda z:rX
        adc #94
        sta z:rX
        bcc L239_
        inc z:rX+1
L239_:
        tya
b1_loc_429B:
        ; b1:429B TST <$4C,X
        ldy #76
        tax
        lda (rX),y
        sax
        ; b1:429E BMI b1_loc_42C9 ; he has lost a life as well
        bmi b1_loc_42C9
        ; b1:42A0 LDA <$1B,X ; the winner must not be in one of the states that end in death
        ldy #27
        lda (rX),y
        ; b1:42A3 ANDA #$3F
        and #$3F
        ; b1:42A5 CMPA #$0B ; state $0B (fall) or a death in progress (state 1, reaction 8): not a winner
        cmp #$0B
        ; b1:42A7 BEQ b1_loc_42C9
        beq b1_loc_42C9
        ; b1:42A9 CMPA #$01
        cmp #$01
        ; b1:42AB BNE b1_loc_42B4
        bne b1_loc_42B4
        ; b1:42AD LDA <$22,X ; reaction
        ldy #34
        lda (rX),y
        ; b1:42B0 CMPA #$08
        cmp #$08
        ; b1:42B2 BEQ b1_loc_42C9
        beq b1_loc_42C9
b1_loc_42B4:
        ; b1:42B4 LDA <$4C,X ; won (seen only with the death forced): b6 = stage finished, b5 = asks for the name entry
        ldy #76
        lda (rX),y
        ; b1:42B7 ORA #$60 ; +$4C b6 and b5 of the other player set
        ora #$60
        ; b1:42B9 STA <$4C,X
        ldy #76
        sta (rX),y
        ; b1:42BC LDA <cur_player ; index 0 / 1 becomes the mask 1 / 2
        lda z:cur_player
        ; b1:42BE INCA
        inc a
        ; b1:42BF EORA #$FF
        eor #$FF
        ; b1:42C1 ANDA <player_mask ; joined bit of the player who is out is cleared
        and z:player_mask
        ; b1:42C3 STA <player_mask
        sta z:player_mask
        tax
        ; b1:42C5 ORCC #$01 ; decided
        sec
        ; b1:42C7 BRA b1_loc_42CB
        bra b1_loc_42CB
b1_loc_42C9:
        ; b1:42C9 ANDCC #$FE ; not decided
        clc
b1_loc_42CB:
        ; b1:42CB PULS X,Y,PC
        php
        ply
        sty z:rT
        plx
        stx z:rX+1
        plx
        stx z:rX
        ldy z:rT
        phy
        plp
        rts

; State 1 with reaction +$22 = 9: a player in a jump kick (poses $1F, $3A) runs from the front into pose $26 of the last boss (list b0:731B).
; Poses $39 and $38 for 3 calls each, then state 0. Not seen in play.
react9_two_poses:
        ; b1:42D1 PSHS U,Y,X,B,A
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ldx z:rB
        phx
        pha
        ; b1:42D3 LDY #react9_poses
        ldx #<(react9_poses)
        stx z:rY
        ldx #>(react9_poses)
        stx z:rY+1
        ; b1:42D7 LDA <$1B,X
        ldy #27
        lda (rX),y
        ; b1:42DA BMI b1_loc_42EA ; poses are running
        bmi b1_loc_42EA
        ; b1:42DC JSR far_state_begin ; start: step and timer 0
        jsr state_begin
        ; b1:42DF LDA ,Y+
        lda (rY)
        inc z:rY
        bne L240_
        inc z:rY+1
L240_:
        ; b1:42E1 ORA <<3,X
        ldy #3
        ora (rX),y
        ; b1:42E3 STA <<2,X
        ldy #2
        sta (rX),y
        ; b1:42E5 LDA ,Y ; pose table entries are pose, time
        lda (rY)
        ; b1:42E7 STA <$19,X
        ldy #25
        sta (rX),y
b1_loc_42EA:
        ; b1:42EA DEC <$19,X ; calls left in this pose
        ldy #25
        lda (rX),y
        dec a
        sta (rX),y
        ; b1:42ED BNE b1_loc_430D
        bne b1_loc_430D
        ; b1:42EF INC <$18,X
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; b1:42F2 LDA <$18,X
        ldy #24
        lda (rX),y
        ; b1:42F5 CMPA #$02 ; two poses
        cmp #$02
        rol a
        eor #1
        ror a
        ; b1:42F7 BCC b1_loc_4308
        bcc b1_loc_4308
        ; b1:42F9 LSLA  ; 2 bytes per pose
        asl a
        ; b1:42FA LDB A,Y
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; b1:42FC ORB <<3,X ; pose with facing
        tax
        lda z:rB
        ldy #3
        ora (rX),y
        sta z:rB
        sax
        ; b1:42FE STB <<2,X
        tax
        lda z:rB
        ldy #2
        sta (rX),y
        sax
        ; b1:4300 INCA
        inc a
        ; b1:4301 LDB A,Y
        tay
        lda (rY),y
        sta z:rB
        ; b1:4303 STB <$19,X ; number of calls
        lda z:rB
        ldy #25
        sta (rX),y
        ; b1:4306 BRA b1_loc_430D
        bra b1_loc_430D
b1_loc_4308:
        ; b1:4308 LDA #$00 ; state 0
        lda #$00
        ; b1:430A STA <$1B,X
        ldy #27
        sta (rX),y
        tax
b1_loc_430D:
        ; b1:430D PULS A,B,X,Y,U,PC
        php
        ply
        sty z:rT
        pla
        plx
        stx z:rB
        plx
        stx z:rY+1
        plx
        stx z:rY
        ldy z:rT
        phy
        plp
        rts
