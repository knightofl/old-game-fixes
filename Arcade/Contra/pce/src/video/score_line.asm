; 화면, 손으로 쓴 부분 - 점수 줄: 글자 네 개(줄 1의 둘, 줄 4의 둘)가 16 x 16 스프라이트 하나

hud_update:
        ldx #13
@c:     lda hud_new,x
        beq @n
        sta z:kj                ; 2 = 색만 바뀜: 무늬는 그대로 둔다
        stz hud_new,x
        phx
        jsr hud_cell
        plx
@n:     dex
        bpl @c
        rts
hud_cell:                       ; 셀 X를 만든다
        txa
        asl a
        tay
        phx
        lda #$10
        cmp hud_t,y
        beq :+
        ldx hud_c,y
        bra @col
:       cmp hud_t+1,y
        beq :+
        ldx hud_c+1,y
        bra @col
:       cmp hud_t+28,y
        beq :+
        ldx hud_c+28,y
        bra @col
:       cmp hud_t+29,y
        jeq @blank
        ldx hud_c+29,y
@col:   txa
        and #7
        ora #8
        plx
        sta hud_pal,x
        lda z:kj
        cmp #2
        jeq @r
        phx                     ; 게임은 지웠다가 같은 숫자를 다시 쓰곤 한다: 그려진 글자 네 개와 같으면 끝
        clx
        lda hud_t,y
        cmp hud_s,y
        beq :+
        sta hud_s,y
        inx
:       lda hud_t+1,y
        cmp hud_s+1,y
        beq :+
        sta hud_s+1,y
        inx
:       lda hud_t+28,y
        cmp hud_s+28,y
        beq :+
        sta hud_s+28,y
        inx
:       lda hud_t+29,y
        cmp hud_s+29,y
        beq :+
        sta hud_s+29,y
        inx
:       txa
        plx
        cmp #0
        beq @r
        lda #<FONTBANK
        tam #$04
        txa                     ; VRAM 주소 = VR_HUD + 셀 * 64
        stz z:kt
        lsr a
        ror z:kt
        lsr a
        ror z:kt
        sta z:kt+1
        vreg 0
        lda z:kt
        clc
        adc #<VR_HUD
        sta a:VDC_LO
        lda z:kt+1
        adc #>VR_HUD
        sta a:VDC_HI
        vreg 2
        stz z:kl                ; 면 * 8
@pl:    lda hud_t,y
        ldx hud_t+1,y
        jsr hud_half
        lda hud_t+28,y
        ldx hud_t+29,y
        jsr hud_half
        lda z:kl
        clc
        adc #8
        sta z:kl
        cmp #32
        bne @pl
@r:     rts
@blank: plx
        stz hud_pal,x
        rts
hud_half:                       ; 왼쪽 글자 A, 오른쪽 글자 X의 한 면 8줄
        phy
        jsr @adr
        lda z:kp
        sta z:kq
        lda z:kp+1
        sta z:kq+1
        txa
        jsr @adr
        cly
:       lda (kp),y              ; 워드의 아래 바이트 = 오른쪽
        sta a:VDC_LO
        lda (kq),y
        sta a:VDC_HI
        iny
        cpy #8
        bne :-
        ply
        rts
@adr:   and #$3F                ; $4800 + 글자 * 32 + 면
        stz z:kp+1
        asl a
        asl a
        asl a
        rol z:kp+1
        asl a
        rol z:kp+1
        asl a
        rol z:kp+1
        ora z:kl
        sta z:kp
        lda z:kp+1
        ora #$48
        sta z:kp+1
        rts
