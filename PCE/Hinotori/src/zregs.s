; 변환 코드가 쓰는 제로 페이지와 보조 루틴
.setcpu "huc6280"
.include "zregs.inc"
.segment "ZEROPAGE"
zA2: .res 1
zR:  .res 1
zXP: .res 1
zIX: .res 2
zIY: .res 2
zC0: .res 1
zB0: .res 1
zE0: .res 1
zD0: .res 1
zL0: .res 1
zH0: .res 1
zC1: .res 1
zB1: .res 1
zE1: .res 1
zD1: .res 1
zL1: .res 1
zH1: .res 1
.segment "KERNEL"
; Z80 LDIR. 길이 제한 없음(원본은 적 배열을 500h바이트까지 지운다). 앞에서부터 한 바이트씩이라 겹치는 채우기도 된다. 파괴: A, Y (X는 부른 쪽이 A를 피해 두는 데 쓴다)
.macro LDIRW bc, de, hl, hb, hh, hd
.local pg, lp, n1, n2, rest
    lda hb                  ; 256바이트씩 앞에서부터, 그다음 나머지
    beq rest
    cly
pg: lda (hl),y
    sta (de),y
    iny
    bne pg
    inc hh
    inc hd
    dec hb
    bne pg
rest:
    ldy bc
    beq n2
    cly
lp: lda (hl),y
    sta (de),y
    iny
    cpy bc
    bne lp
    tya
    clc
    adc hl
    sta hl
    bcc n1
    inc hh
n1: tya
    clc
    adc de
    sta de
    bcc n2
    inc hd
n2: stz bc
    stz hb
    rts
.endmacro
n_ldir0: LDIRW zC0, zE0, zL0, zB0, zH0, zD0
n_ldir1: LDIRW zC1, zE1, zL1, zB1, zH1, zD1
