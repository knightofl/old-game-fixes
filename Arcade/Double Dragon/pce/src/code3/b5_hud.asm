; CODE3: translated from the arcade code b5:66E2 - b5:66F0

; Send sound A to the sound CPU; in attract mode only when DSW1 b2 is set. B is destroyed
sound_play_b5:
        ; b5:66E2 LDB <in_game
        ldx z:in_game
        stx z:rB
        ; b5:66E4 BNE b5_loc_66ED ; a game is running: always
        bne b5_loc_66ED
        ; b5:66E6 LDB IO_DSW1 ; not executed in play: only when no game runs, in the attract mode; DIP switch for sound there
        ldx a:io_dsw1
        stx z:rB
        ; b5:66E9 ANDB #$04 ; DIP switch for sound in attract mode
        tax
        lda z:rB
        and #$04
        sta z:rB
        sax
        ; b5:66EB BEQ b5_loc_66F0
        beq b5_loc_66F0
b5_loc_66ED:
        ; b5:66ED STA IO_SOUNDLATCH ; sound latch
        jsr snd_cmd
b5_loc_66F0:
        ; b5:66F0 RTS
        rts
