; 화면, 손으로 쓴 부분 - 프레임의 끝

frame_end:
        io_on
        tma #$08                ; 아케이드 뱅크의 창을 빌린다
        pha
        jsr bg_update
        jsr hud_update
        lda vmode               ; 첫 화면만큼 그렸으면 켜도 된다
        beq :+
        lda bg_u+1
        beq :+
        sta scene_ok
:       jsr set_scroll          ; 배경에서 떼어 낸 스프라이트가 이 값을 쓴다
        lda spr_new
        beq :+
        stz spr_new
        jsr spr_build
:       jsr pal_update
        lda #1
        sta z:req
        lda cr_want             ; 꺼 둔 화면: 그림이 다 되었으면 이 그림부터 켠다
        bmi @lit
        lda scene_ok
        bne @on
        dec hold_n
        bne @lit
@on:    lda #CR_ON
        sta cr_want
@lit:   pla
        tam #$08
        lda #<TABBANK
        tam #$10
        io_off
        rts
; 화면을 끈다: 그림을 바꾸는 과정이 보이지 않게. 다음 수직 귀선까지 기다렸다 돌아온다. 입출력 페이지가 켜져 있어야 한다
CR_ON   = $CE
blank_on:
        lda cr_want
        bpl @r                  ; 이미 꺼졌다(시작할 때도)
        and #$3F
        sta cr_want
        lda frames
@w:     cmp frames
        beq @w
@r:     rts
set_scroll:
        ldx vmode
        dex
        bne @other
        lda R+scroll_dy         ; 가로 스크롤: 보이는 거리 = scroll_y_dist - |scroll_dy|, 화면의 왼쪽 끝은 그보다 224 앞
        bpl :+
        eor #$FF
        inc a
:       sta z:kt
        sec
        lda R+scroll_y_dist+1
        sbc z:kt
        tax
        lda R+scroll_y_dist
        sbc #0
        tay
        txa
        sec
        sbc #224
        sta bxr
        tya
        sbc #0
        sta bxr+1
        stz byr
        lda sky_rows            ; 하늘: 보이는 거리에서 하늘의 거리를 얻는다
        beq @hr
        lda bxr
        clc
        adc #224
        sta z:ku
        lda bxr+1
        adc #0
        sta z:ku+1
        jsr sky_dist
        lda z:ku
        sec
        sbc #224
        sta bxs
        lda z:ku+1
        sbc #0
        sta bxs+1
@hr:    rts
@other: lda page                ; 반쪽 32 = 256점
        beq :+
        lda #1
:       sta bxr+1
        lda R+k1_scroll_y       ; 세로 스크롤과 글자 화면: 칩의 y는 모니터의 왼쪽 방향
        eor #$FF
        inc a
        sta bxr
        lda R+k1_scroll_x
        clc
        adc pg_up
        sta byr
        rts

; 앞층의 거리 ku -> 하늘의 거리 ku. 구간(sg_*)마다 앞층과 같은 속도이거나 절반 속도이다
sky_dist:
        ldy R+stage
        ldx sky_segn,y
@f:     lda z:ku                ; 거리 - 구간의 시작
        sec
        sbc sg_dl,x
        sta z:kt
        lda z:ku+1
        sbc sg_dh,x
        bcs @hit
        dex
        bra @f
@hit:   ldy sg_half,x
        beq :+
        lsr a
        ror z:kt
:       tay
        lda z:kt
        clc
        adc sg_el,x
        sta z:ku
        tya
        adc sg_eh,x
        sta z:ku+1
        rts
