; CODE0: translated from the arcade code b5:55A9 - b5:55D2

; Two player game only: the walking player X takes hold of an enemy from behind, so that the other player can hit it.
; In: X = player, cur_player. Called in every frame of state 0 ($8C82). The second try, on the other player, can never succeed.
player_grab_from_behind:
        ; b5:55A9 PSHS U
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; b5:55AB LDA <player_mask ; both players must be joined
        lda z:player_mask
        ; b5:55AD ANDA #$03
        and #$03
        ; b5:55AF CMPA #$03
        cmp #$03
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:55B1 BNE b5_loc_55D2
        bne b5_loc_55D2
        ; b5:55B3 LDU <$3C,X ; +$3C of a player = pointer to the nearest enemy (rank 0)
        ldy #60
        lda (rX),y
        sta z:rU+1
        iny
        lda (rX),y
        sta z:rU
        ; b5:55B6 CMPU #$045E ; enemies; below = none
        ldx z:rU+1
        cpx #$04
        bne L541_
        ldx z:rU
        cpx #$5E
L541_:
        ; b5:55BA BCS b5_loc_55C1
        bcc b5_loc_55C1
        ; b5:55BC JSR grab_try
        jsr far_s_grab_try
        ; b5:55BF BCS b5_loc_55D2 ; done
        bcs b5_loc_55D2
b5_loc_55C1:
        ; b5:55C1 LDU #player1 ; now the other player: record = player1 + $5E * (1 - cur_player)
        ldx #<(player1)
        stx z:rU
        ldx #>(player1)
        stx z:rU+1
        ; b5:55C4 LDA <cur_player
        lda z:cur_player
        ; b5:55C6 ANDA #$01
        and #$01
        ; b5:55C8 EORA #$01
        eor #$01
        ; b5:55CA LDB #$5E
        ldx #$5E
        stx z:rB
        ; b5:55CC MUL
        jsr mul8
        ; b5:55CD LEAU D,U ; record of the other player
        tax
        clc
        lda z:rB
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        ; b5:55CF JSR grab_try ; never succeeds: b5:55FD refuses the types 0 and 1
        jsr far_s_grab_try
b5_loc_55D2:
        ; b5:55D2 PULS U,PC
        plx
        stx z:rU+1
        plx
        stx z:rU
        rts
