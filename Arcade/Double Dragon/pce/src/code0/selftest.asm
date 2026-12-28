; CODE0: translated from the arcade code B7B0 - B805

; Bank 3 $700C: move and draw the bullets (item kind $0F) of the last boss, mission 3 only
b3_item0f_update:
        ; B7B0 LDA <bank_shadow
        lda z:bank_shadow
        ; B7B2 ORA #$60 ; b6, b5: bank 3
        ora #$60
        ; B7B4 STA <bank_shadow
        sta z:bank_shadow
        ; B7B6 STA IO_BANKSWITCH
        jsr setbank
        ; B7B9 JSR b3_bullet_update
        jsr bullets_update
        ; B7BC JSR bank0_select ; back to bank 0
        jsr bank0_select
        ; B7BF RTS
        rts

; Bank 3 $74E7: the woman in the last hall (record $096B): places her when cam_x reaches $1900, then updates her
b3_ending_object_update:
        ; B7D3 LDA <bank_shadow
        lda z:bank_shadow
        ; B7D5 ORA #$60 ; bank 3
        ora #$60
        ; B7D7 STA <bank_shadow
        sta z:bank_shadow
        ; B7D9 STA IO_BANKSWITCH
        jsr setbank
        ; B7DC JSR b3_end_npc
        jsr end_npc_ingame
        ; B7DF JSR bank0_select
        jsr bank0_select
        ; B7E2 RTS
        rts

; Bank 3 $752B: the blinking markers above the players at the start of a mission (records $09AD and $09CE)
b3_player_markers:
        ; B7F0 LDA <bank_shadow
        lda z:bank_shadow
        ; B7F2 ORA #$60 ; bank 3
        ora #$60
        ; B7F4 STA <bank_shadow
        sta z:bank_shadow
        ; B7F6 STA IO_BANKSWITCH
        jsr setbank
        ; B7F9 JSR b3_markers
        jsr player_markers_update
        ; B7FC LDA <bank_shadow
        lda z:bank_shadow
        ; B7FE ANDA #$1F ; bank 0
        and #$1F
        ; B800 STA <bank_shadow
        sta z:bank_shadow
        ; B802 STA IO_BANKSWITCH
        jsr setbank
        ; B805 RTS
        rts
