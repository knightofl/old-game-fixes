; CODE0: translated from the arcade code b5:7203 - b5:7257

; GO sign: flash it 4 times with sound $12 after sign_active was set (all enemies of a wave dead, b0:51AB). Once per pass from $83A9.
sign_update:
        ; b5:7203 TST sign_active ; nobody asked for it
        ldx a:sign_active
        ; b5:7206 BEQ b5_loc_7257
        beq b5_loc_7257
        ; b5:7208 LDA sign_active ; first call: start with the sign off
        lda a:sign_active
        ; b5:720B BMI b5_loc_721B
        bmi b5_loc_721B
        ; b5:720D ORA #$80 ; b7 = running
        ora #$80
        ; b5:720F STA sign_active
        sta a:sign_active
        ; b5:7212 LDD #$0000
        stz z:rB
        lda #$00
        ; b5:7215 STA sign_on ; not lit
        sta a:sign_on
        ; b5:7218 STD sign_timer ; clears sign_timer and, as its low byte, sign_count
        sta a:sign_timer
        ldx z:rB
        stx a:sign_timer+1
b5_loc_721B:
        ; b5:721B INC sign_timer ; one pass more in this phase
        inc a:sign_timer
        ; b5:721E LDB sign_timer
        ldx a:sign_timer
        stx z:rB
        ; b5:7221 LDY #sign_times
        ldx #<(sign_times)
        stx z:rY
        ldx #>(sign_times)
        stx z:rY+1
        ; b5:7225 LDA sign_on ; 0 = dark, 1 = lit
        lda a:sign_on
        ; b5:7228 CMPB A,Y ; length of the phase: $10 passes dark, $20 lit
        tay
        tax
        lda z:rB
        cmp (rY),y
        sax
        rol a
        eor #1
        ror a
        ; b5:722A BCS b5_loc_7257
        bcs b5_loc_7257
        ; b5:722C LDA sign_on
        lda a:sign_on
        ; b5:722F EORA #$01 ; other phase
        eor #$01
        ; b5:7231 STA sign_on
        sta a:sign_on
        ; b5:7234 CLR sign_timer
        stz a:sign_timer
        clc
        ; b5:7237 TSTA
        tax
        ; b5:7238 BEQ b5_loc_7246 ; now dark: erase it
        beq b5_loc_7246
        ; b5:723A INC sign_count ; lit once more
        inc a:sign_count
        ; b5:723D PSHS A
        pha
        ; b5:723F LDA #$12 ; sound $12
        lda #$12
        ; b5:7241 JSR sound_play_b5
        jsr far_s_sound_play_b5
        ; b5:7244 PULS A
        pla
b5_loc_7246:
        ; b5:7246 JSR sign_draw ; A = 1 draw, 0 erase
        jsr far_s_sign_draw
        ; b5:7249 LDA sign_count
        lda a:sign_count
        ; b5:724C CMPA #$04 ; four times lit: finished in the same pass, so the fourth time the sign is erased at once and only its sound is heard
        cmp #$04
        rol a
        eor #1
        ror a
        ; b5:724E BCS b5_loc_7257
        bcs b5_loc_7257
        ; b5:7250 CLR sign_active ; off
        stz a:sign_active
        ; b5:7253 CLRA  ; erase
        cla
        clc
        ; b5:7254 JSR sign_draw
        jsr far_s_sign_draw
b5_loc_7257:
        ; b5:7257 RTS
        rts
