; 화면, 손으로 쓴 부분 - 색

; 아케이드 팔레트 RAM의 두 묶음(칩마다 뱅크를 고른다)에서 바뀐 색을 찾아 PC 엔진의 색 번호로 옮긴다
pal_update:
        stz z:kk                ; 1 = 바뀐 색이 있음
        inc pal_t               ; 두 칩을 번갈아 본다. 통째로 바뀐 때는 둘 다
        lda pal_t
        lsr a
        bcs @k2
        jsr @k1
        lda map_all
        beq @cmp
@k2:    lda R+shadow_k2_ctrl6
        ldx #32
        jsr pal_scan
        lda map_all
        beq @cmp
        jsr @k1
        bra @cmp
@k1:    lda R+shadow_k1_ctrl6   ; 칩 1: b4-5 = 32색짜리 뱅크
        ldx #0
        jmp pal_scan
@cmp:
        lda map_all
        bne pal_all
        lda z:kk
        bne :+
        rts
:
; 바뀐 색만: 네 칸씩 한꺼번에 본다. 검정 칸($FF)은 col_ch + 255 = 언제나 0인 col_zero 를 읽는다
.macro  pal_find map, hit
        clx
.local  l
l:      ldy map,x
        lda col_ch,y
        ldy map + 1,x
        ora col_ch,y
        ldy map + 2,x
        ora col_ch,y
        ldy map + 3,x
        ora col_ch,y
        beq :+
        jsr hit
:       inx
        inx
        inx
        inx
        bne l
.endmacro
        pal_find pal_map, pal_hit
        lda #<FONTBANK          ; 스프라이트 256칸: 표는 고정
        tam #$04
        pal_find $5000, pal_hits
        bra pal_clr
pal_all:clx                     ; 통째로: 배경 256칸, 스프라이트 256칸
@bg:    phx
        jsr pal_one
        plx
        inx
        bne @bg
        lda #<FONTBANK
        tam #$04
@sp:    ldy $5000,x
        cpy #$FF
        beq @sn
        phx
        sec
        jsr vq_add
        plx
@sn:    inx
        bne @sp
        stz map_all
pal_clr:ldx #63
:       stz col_ch,x
        dex
        bpl :-
@r:     rts
pal_hit:phx                     ; 배경의 칸 X-X+3 가운데 바뀐 것을 보낸다
        lda #4
        sta z:kj
@l:     ldy pal_map,x
        lda col_ch,y
        beq :+
        phx
        clc
        jsr vq_add
        plx
:       inx
        dec z:kj
        bne @l
        plx
        rts
pal_hits:
        phx                     ; 스프라이트 쪽도 같다
        lda #4
        sta z:kj
@l:     ldy $5000,x
        lda col_ch,y
        beq :+
        phx
        sec
        jsr vq_add
        plx
:       inx
        dec z:kj
        bne @l
        plx
        rts
pal_scan:                       ; 뱅크 A의 32색 -> 논리 색 X부터
        and #$30
        asl a
        asl a
        sta z:kp
        lda #>(R + PALETTE)
        sta z:kp+1
        lda #32
        sta z:kj
        cly
@l:     lda (kp),y
        iny
        cmp col_lo,x
        bne @ch
        lda (kp),y
        cmp col_hi,x
        beq @n
        bra @hi
@ch:    sta col_lo,x
        lda (kp),y
@hi:    sta col_hi,x
        lda #1
        sta col_ch,x
        sta z:kk
@n:     iny
        inx
        dec z:kj
        bne @l
        rts
; 5비트 -> 3비트. 앞의 32개는 반올림. 뒤의 32개는 빨강 = 초록 = 파랑인 회색에 쓴다: 7-8은 1, 9-10은 2, 11부터 3으로 경계를 조금 옮겨
; 스테이지 0의 바위(아케이드의 회색 8, 9, 10, 11)가 한 색으로 뭉치지 않게 한다. 색조는 변하지 않는다
to3:    .repeat 32, i
        .byte (i * 14 + 31) / 62
        .endrepeat
        .repeat 32, i
        .if i = 7 .or i = 8
        .byte 1
        .elseif i = 11
        .byte 3
        .else
        .byte (i * 14 + 31) / 62
        .endif
        .endrepeat
pal_one:ldy pal_map,x           ; 배경의 칸 X를 보낸다
        cpy #$FF
        clc                     ; 배경 쪽(cpy 가 캐리를 1로 만든다)
        beq vq_black
; 대기열에: X = 색 번호, 캐리 = 스프라이트 쪽, Y = 논리 색
vq_add: phx
        php
        lda col_lo,y            ; 아케이드 gggrrrrr -bbbbbgg -> PC 엔진 ggrrrbbb -------g. 초록: 위 2비트는 col_hi에
        asl a
        rol a
        rol a
        rol a
        and #7
        sta z:kt+1
        lda col_hi,y
        and #3
        asl a
        asl a
        asl a
        ora z:kt+1
        sta z:kt+1
        lda col_hi,y
        lsr a
        lsr a
        and #$1F
        sta z:kt                ; 파랑
        clx                     ; 회색이면 표의 뒤쪽 반: X = 32
        cmp z:kt+1
        bne :+
        lda col_lo,y
        and #$1F
        cmp z:kt
        bne :+
        ldx #32
:       stx col_g
        txa
        ora z:kt
        tax
        lda to3,x
        sta z:kt
        lda col_lo,y
        and #$1F
        ora col_g
        tax
        lda to3,x               ; 빨강 * 8
        asl a
        asl a
        asl a
        tsb z:kt
        lda z:kt+1
        ora col_g
        tax
        lda to3,x
        lsr a
        sta z:kt+1              ; 초록의 위 비트, 나머지 둘은 b7-6으로
        cla
        ror a
        lsr z:kt+1
        ror a
        tsb z:kt
        plp
        plx
        php
        bra vq_put
vq_black:
        php
        stz z:kt
        stz z:kt+1
vq_put: plp
        lda #0
        ror a
        tsb z:kt+1
        ldy vq_n
        cpy #64
        bcc :+
        phx                     ; 가득 참: 바로 보낸다(화면 전체를 바꿀 때만)
        sei
        jsr vq_flush
        cli
        plx
        cly
:       txa
        sta vq_i,y
        lda z:kt
        sta vq_l,y
        lda z:kt+1
        sta vq_h,y
        iny
        sty vq_n
        rts
        gfx_tables
        sky_tables
