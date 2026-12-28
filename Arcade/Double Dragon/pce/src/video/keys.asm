; Video, hand written - keys -> buttons of the arcade

; Called by read_pads (vertical blank interrupt) with only page $C000 of this bank in place: must stay in the second half
pad_keys:
        clx
@keys:  lda pad,x               ; state of the frame before
        sta padold,x
        lda pnow,x
        sta pad,x
        lda padold,x
        eor #$FF                ; new presses
        and pad,x
        ora padnew,x            ; collected until the game reads them
        sta padnew,x
        jsr fight_keys          ; btn = buttons of the arcade
        lda pad,x               ; directions
        lsr a                   ; the directions are in the high half of pad
        lsr a
        lsr a
        lsr a
        tay                     ; 0-15 = combination of the four directions
        lda dirtab,y            ; the same in the bit order of the arcade
        jsr pad_taps            ; or the stick movement SELECT makes
        ora btn,x               ; together with the buttons
        sta joy,x               ; what the game will read as its controller port
        inx                     ; second controller
        cpx #2
        bne @keys
        lda pad+1               ; without a multitap the second pad reads like the first one: not there until it differs
        cmp pad
        beq :+                  ; same: it may be a copy
        lda #1
        sta p2seen
:       lda p2seen
        bne :+
        stz pad+1
        stz padnew+1
        stz joy+1
:        lda pad                 ; RUN + SELECT + I + II: reset
        and #$0F                ; all four keys
        cmp #$0F
        bne :+
        jmp reset
:       rts
; SELECT of a 6 button pad = head butt: the arcade starts it when the stick is tapped twice to the same side within 8 passes. A = direction
pad_taps:
        pha
        lda dseq,x
        beq @off                ; nothing to do
        pla                     ; the real stick does not count meanwhile
        dec dseq,x
        lda dseq,x              ; 13-0: middle 2 frames, side 4, middle 4, side 4
        and #4
        bne @mid
        jsr pad_face
        bmi @left
        lda #8                  ; right
        rts
@left:  lda #4
        rts
@mid:   cla
        rts
@off:   pla
        rts
pad_face:                       ; N = player X looks to the left
        cpx #1                  ; Y = 0 or $55, the length of an object
        cly
        bcc :+
        ldy #$55
:       lda player1+R+3,y
        rts

; Buttons of pad X: I = punch (button 3 of the arcade), II = kick (button 1), jump (button 2) = SELECT, or I and II together.
; 6 button pad: III = jump, IV = elbow strike (2 + 3), V = turning jump kick (1 + 2), VI = jump kick (2, in the air 1 or 3), SELECT = head butt.
; The first press waits two frames for a second one, so that I + II need not be exact. A short press is made 7 frames long:
; the game collects presses for three passes and drops those that are over by then (8E60).
fight_keys:
        lda pad,x
        and #7                  ; I, II, SELECT
        sta ptmp                ; keys held: b0 punch, b1 kick, b2 jump; b3 IV or V, b4 VI
        lda pthere,x
        beq @old                ; no pad
        lda pext,x
        bpl @old                ; two buttons
        lda padold,x            ; SELECT: only a new press
        eor #$FF
        and ptmp
        and #4
        beq :+
        lda #14                 ; length of the two taps
        sta dseq,x
:       lda #4                  ; it is not the jump key here
        trb ptmp
        lda pext,x
        and #$0F
        tay
        lda sixtab,y
        cmp #5
        bcs @one
        tsb ptmp                ; III or nothing: goes together with I and II as SELECT does on the other pads
        bra @old
@one:   sta ptmp                ; one key for a whole attack: I and II do not count
        lda bold,x
        and #$18
        bne @old
        stz bold,x              ; all of it is new, also if I or II was down before
@old:   lda bold,x              ; keys of the frame before
        eor #$FF
        and ptmp
        beq @same               ; no new one
        ldy bwait,x
        bne @add                ; waiting for a partner: here it is
        ldy bold,x
        bne @emit               ; another key is still held: the new one alone, at once
        sta bacc,x              ; first key: wait
        lda #2
        sta bwait,x
        stz btn,x               ; a gap, so that the game sees a new press
        stz bhold,x
        bra @done
@add:   ora bacc,x
        sta bacc,x
@same:  lda bwait,x
        beq @rel
        dec bwait,x
        bne @done
        lda bacc,x              ; the wait is over: all keys that came
@emit:  sta bmask,x
        and #7
        tay
        lda btntab,y
        sta btn,x
        lda #7                  ; shortest length of a press
        sta bhold,x
        bra @done
@rel:   lda bhold,x
        beq @up
        dec bhold,x
        bra @done
@up:    lda bmask,x
        and #$10                ; VI: the jump has been given, now the kick
        beq :+
        lda #$20                ; belongs to no key: ends by itself
        sta bmask,x
        lda #20                 ; long enough for the take-off
        sta bhold,x
        jsr pad_face            ; button 1 kicks to the left, 3 to the right (950A)
        bmi @kl
        lda #$40
        bra @kick
@kl:    lda #$10
@kick:  sta btn,x
        bra @done
:       lda bmask,x             ; released as soon as one of its keys is up
        and ptmp
        cmp bmask,x
        beq @done
        stz btn,x
@done:  lda ptmp
        sta bold,x
        rts
; index b0 punch, b1 kick, b2 jump; value as in the game: b4 button 1 = kick, b5 button 2 = jump, b6 button 3 = punch
; kick + jump = turning jump kick, punch + jump = elbow strike; punch + kick means nothing on the arcade and is used as jump
btntab: .byte $00,$40,$10,$20,$20,$60,$30,$20
; index L D R U, value b0 down b1 up b2 left b3 right
dirtab: .byte 0,2,8,10, 1,1,9,9, 4,6,4,6, 5,5,5,5

; Every second interrupt gives a new value of 4 bits, low digit first; the channel works as a converter (direct output)
; keys VI V IV III of a 6 button pad -> keys held as above; the higher one wins
sixtab: .byte 0,4,$0D,$0D, $0E,$0E,$0E,$0E, $14,$14,$14,$14, $14,$14,$14,$14
        .assert pad_keys >= $C000, error, "pad_keys must lie in the second half of the bank"
