; Hangul for C64 BASIC - resident screen editor, test version 0.3
; Bitmap screen of 40x25 cells, one 8x8 syllable (Galmuri7) per cell, KS X 1001
; (EUC-KR) text in strings, REM and DATA "...".  Dubeolsik and Sebeolsik 390.
;
; $0400-$07e7 first byte of each cell   $d000 colour matrix   $d800 second byte
; $9800 tables   $a000 glyphs   $c000 code   $d400,$dc00 glyph parts   $e000 bitmap

; ---- KERNAL / BASIC locations shared with the ROMs
RVS     = $c7
NDX     = $c6
QTSW    = $d4
INSRT   = $d8
COL     = $d3
ROW     = $d6
CRSW    = $d0
DFLTN   = $99
DFLTO   = $9a
KEYD    = $0277
inbuf   = $0200                 ; BASIC copies a line onto itself, byte by byte
COLOR   = $0286
SHFLAG  = $028d
; ---- zero page the ROM screen editor owns; it is idle now
p1      = $d1
p2      = $f3
p3      = $f5
t0      = $d7
t1      = $ce
t2      = $cf
t3      = $d5

BITMAP  = $e000
MATRIX  = $d000
SHLO    = $0400
SHHI    = $d800

ram     .macro                  ; everything RAM (I/O hidden)
        lda $01
        and #$f8
        ora #$04
        sta $01
        .endm
rom     .macro                  ; normal BASIC map
        lda $01
        ora #$07
        sta $01
        .endm

; ============================================================ boot program
*       = $0801
        .word nextl, 2026
        .null $9e, format("%d", boot)
nextl   .word 0
boot    sei
        ram
        ldx #5                  ; move the parts to their places, last one first
-       lda bsl,x
        sta $fb
        lda bsh,x
        sta $fc
        lda bdh,x
        sta $fe
        lda #0
        sta $fd
        lda bpg,x
        sta $02
        ldy #0
-       lda ($fb),y
        sta ($fd),y
        iny
        bne -
        inc $fc
        inc $fe
        dec $02
        bne -
        dex
        bpl --
        rom
        lda #0                  ; NEW
        sta $0800
        sta $0801
        sta $0802
        lda #3
        sta $2d
        sta $2f
        sta $31
        lda #8
        sta $2e
        sta $30
        sta $32
        jsr start
        cli
        jmp ($a002)             ; BASIC warm start
bsl     .byte <P98,<PA0,<PC0,<PD4,<PDC,<PFF
bsh     .byte >P98,>PA0,>PC0,>PD4,>PDC,>PFF
bdh     .byte $98,$a0,$c0,$d4,$dc,$ff
bpg     .byte 8,32,16,4,4,1
        .align $100, 0

PD4     .logical $d400
        .include "font_d4.inc"
        .cerror * > $d800, "d400 part too long"
        .here
        .align $100, 0
PDC     .logical $dc00
        .include "font_dc.inc"

; copy row X to row Y (bitmap, colours, both cell bytes); keeps X.
; Only the part up to the last used column of either row has to move.
moverowx stx t0
        lda rwid,x
        cmp rwid,y
        bcs +
        lda rwid,y
+       sta t2
        lda rwid,x
        sta rwid,y
        lda t2
        beq mvret               ; both blank
        clc
        adc #7
        lsr a
        lsr a
        lsr a
        sta t1                  ; blocks of 8 cells
        asl a
        sta p1
        asl a
        adc p1                  ; * 6, C=0
        eor #$ff                ; enter the copy loop at mb + 30 - 6*blocks
        sec
        adc #<(mb+30)
        sta mbgo+1
        lda #>(mb+30)
        sbc #0
        sta mbgo+2
        .for b = 0, b < 5, b += 1
        clc
        lda bmlo,x
        adc #<(b*64)
        sta mb+(4-b)*6+1
        lda bmhi,x
        adc #>(b*64)
        sta mb+(4-b)*6+2
        clc
        lda bmlo,y
        adc #<(b*64)
        sta mb+(4-b)*6+4
        lda bmhi,y
        adc #>(b*64)
        sta mb+(4-b)*6+5
        .if b < 4
        dec t1
        beq mvcell
        .endif
        .next
mvcell  .for i in 0, 1, 2
        lda r40lo,x
        sta mc+i*6+1
        lda r40hi,x
        ora mbase+i
        sta mc+i*6+2
        lda r40lo,y
        sta mc+i*6+4
        lda r40hi,y
        ora mbase+i
        sta mc+i*6+5
        .next
        ldx #63
mbgo    jmp $ffff
mb      .for b = 0, b < 5, b += 1
        lda $ffff,x
        sta $ffff,x
        .next
        dex
        bpl mbgo
        ldx t2
        dex
mc      .for i = 0, i < 3, i += 1
        lda $ffff,x
        sta $ffff,x
        .next
        dex
        bpl mc
mvret   ldx t0
        rts
mbase   .byte >MATRIX,>SHLO,>SHHI
; gb -> bitmap cell at row drow, column t1
gdrawx  ldx drow
        lda t1
        asl a
        asl a
        asl a
        ldy #0
        bcc +
        iny
+       sty t0
        clc
        adc bmlo,x
        sta p1
        lda bmhi,x
        adc t0
        sta p1+1
        ldy #7
-       lda gb,y
        eor rv
        sta (p1),y
        dey
        bpl -
        rts
        .cerror * > $e000, "dc00 part too long"
        .here
        .align $100, 0
PFF     .logical $ff00
        .fill $40, 0            ; end of the bitmap
newbgx  sta bg
        ldx #0
-       .for j = 0, j < 4, j += 1
        lda MATRIX+j*250,x
        and #$f0
        ora bg
        sta MATRIX+j*250,x
        .next
        inx
        cpx #250
        bne -
        rts
; blank the used part of row X
clrrowx lda rwid,x
        beq crret
        sta t2
        lda #0
        sta rwid,x
        jsr rowaddr
        ldy t2
        dey
-       lda #32
        sta (p1),y
        lda #0
        sta (p2),y
        dey
        bpl -
        lda bmlo,x
        sta p1
        lda bmhi,x
        sta p1+1
        ldy #0
-       lda #0
        .for i = 0, i < 8, i += 1
        sta (p1),y
        iny
        .next
        bne +
        inc p1+1
+       dec t2
        bne -
crret   rts
bmlo    .byte <(BITMAP+320*range(25))
bmhi    .byte >(BITMAP+320*range(25))
        .cerror * > $fffa, "ff00 part too long"
        .here
        .align $100, 0
P98     .logical $9800
        .include "tab.inc"
        .include "small.inc"
        .cerror * > $a000, "9800 part too long"
        .here
        .align $100, 0
PC0     .logical $c000
; ============================================================ resident part
start   jmp install             ; SYS 49152

install sei
        jsr $ff8a               ; default KERNAL vectors first, then ours
        ldx #1
-       lda $0326,x
        sta oldout,x
        lda $0324,x
        sta oldin,x
        lda $032a,x
        sta oldget,x
        lda $0318,x
        sta oldnmi,x
        dex
        bpl -
        lda $0307
        cmp #>listh
        beq +                   ; already ours
        sta oldlist+1
        lda $0306
        sta oldlist
+       ldx #vecn-1
-       ldy vecw,x
        lda vecv,x
        sta $0300,y
        dex
        bpl -
        lda #0                  ; BASIC ends below our tables
        sta $37
        sta $33
        sta $35
        sta $0283
        lda #$98
        sta $38
        sta $34
        sta $36
        sta $0284
        ldx #varend-vars-1
        lda #0
-       sta vars,x
        dex
        cpx #$ff
        bne -
        sta NDX
        sta RVS
        sta QTSW
        sta INSRT
        sta CRSW
        ldx #7
        lda #$ff
        sta irep
-       sta iold,x
        dex
        bpl -
        lda #$80
        sta hmode
        ram
        lda #<nmi
        sta $fffa
        lda #>nmi
        sta $fffb
        lda #<irqram
        sta $fffe
        lda #>irqram
        sta $ffff
        rom
        lda $d021
        and #15
        sta bg
        sta bgnew
        jsr newbg
        ldx #24                 ; nothing is known about the old contents
        lda #40
-       sta rwid,x
        dex
        bpl -
        jsr clear
        lda $dd00
        and #$fc
        sta $dd00
        lda #$48
        sta $d018
        lda $d016
        and #$ef
        sta $d016
        lda $d011
        ora #$20
        and #$bf
        sta $d011
        cli
        lda #<BANNER
        ldx #>BANNER
        sta bp+1
        stx bp+2
-       ram
bp      ldx BANNER
        rom
        txa
        beq +
        jsr outch
        inc bp+1
        bne -
        inc bp+2
        bne -
+       rts
vecw    .byte $14,$15,$18,$19,$24,$25,$26,$27,$2a,$2b,$06,$07
vecv    .byte <irq,>irq,<nmi,>nmi,<basin,>basin,<bsout,>bsout,<getin,>getin,<listh,>listh
vecn    = *-vecv

; ------------------------------------------------------------ interrupts
nmi     pha                     ; run the ROM handler with the ROMs switched in
        lda $01
        pha
        ora #7
        sta $01
        lda #>nmir
        pha
        lda #<nmir
        pha
        php
        jmp (oldnmi)
nmir    pla
        sta $01
        pla
        rti

irqram  pha
        txa
        pha
        tya
        pha
irq     lda $01
        pha
        ora #7
        sta $01
        jsr $ffea               ; clock and STOP key
        jsr scan
        lda $dc0d
        lda $d021               ; POKE 53281 keeps working
        and #15
        cmp bg
        beq +
        sta bgnew
        jsr newbg
+       pla
        sta $01
        pla
        tay
        pla
        tax
        pla
        rti

scan    ldx #7
-       lda colsel,x
        sta $dc00
-       lda $dc01
        cmp $dc01
        bne -
        sta icur,x
        dex
        bpl --
        lda #$7f
        sta $dc00
        ldy #0
        lda icur+1
        bpl +
        lda icur+6
        and #$10
        bne ++
+       iny
+       lda icur+7
        and #$20
        bne +
        iny
        iny
+       lda icur+7
        and #$04
        bne +
        iny
        iny
        iny
        iny
+       sty SHFLAG
        lda icur+1              ; modifiers are not keys
        ora #$80
        sta icur+1
        lda icur+6
        ora #$10
        sta icur+6
        lda icur+7
        ora #$24
        sta icur+7
        ldx #7
icol    lda icur,x
        eor #$ff
        and iold,x
        beq inext
        ldy #0
ibit    lsr a
        bcc +
        pha
        txa
        asl a
        asl a
        asl a
        sty iq
        ora iq
        sta irep
        jsr ipush
        lda #20
        sta irepc
        pla
+       iny
        cpy #8
        bne ibit
inext   lda icur,x
        sta iold,x
        dex
        bpl icol
        lda irep                ; is the last key still down?
        bmi inokey
        lsr a
        lsr a
        lsr a
        tax
        lda irep
        and #7
        tay
        lda bitm,y
        and icur,x
        bne istop
        lda irep
        sta $cb
        sta $c5
        bit $028a               ; repeat all / cursor, DEL, SPACE only
        bmi +
        cmp #0
        beq +
        cmp #2
        beq +
        cmp #7
        beq +
        cmp #60
        bne iret
+       dec irepc
        bne iret
        lda #3
        sta irepc
        lda NDX
        bne iret
        lda irep
        jmp ipush
istop   lda #$ff
        sta irep
inokey  lda #64
        sta $cb
        sta $c5
iret    rts

; put key A (matrix code) into the KERNAL buffer, with its raw code alongside
ipush   stx iq+1
        sty iq+2
        sta iq
        tax
        lda SHFLAG
        and #4
        bne ipct
        lda SHFLAG
        and #2
        bne ipcb
        lda SHFLAG
        and #1
        beq +
        txa
        ora #64
        tax
+       lda symset
        bne +
        lda P_PC,x
        jmp ipgo
+       lda P_C64,x
        jmp ipgo
ipct    lda P_CTRL,x
        jmp ipgo
ipcb    lda P_CBM,x
ipgo    beq ipx
        ldx NDX
        cpx #10
        bcs ipx
        sta KEYD,x
        sta rawc,x
        lda iq
        sta rawk,x
        lda SHFLAG
        sta rawm,x
        inc NDX
ipx     ldx iq+1
        ldy iq+2
        rts
colsel  .byte $fe,$fd,$fb,$f7,$ef,$df,$bf,$7f
bitm    .byte 1,2,4,8,16,32,64,128

; take the first key: A = PETSCII, kraw/kmod = raw code ($ff if the byte was POKEd)
takekey php
        sei
        lda #$ff
        sta kraw
        lda KEYD
        sta kpet
        cmp rawc
        bne +
        lda rawk
        sta kraw
        lda rawm
        sta kmod
+       ldx #0
-       lda KEYD+1,x
        sta KEYD,x
        lda rawc+1,x
        sta rawc,x
        lda rawk+1,x
        sta rawk,x
        lda rawm+1,x
        sta rawm,x
        inx
        cpx #9
        bne -
        dec NDX
        lda #0
        sta rawc,x              ; a later POKE must not match old raw codes
        plp
        lda kpet
        rts

getin   lda DFLTN
        beq +
        jmp (oldget)
+       lda NDX
        beq +
        stx savx
        jsr takekey
        ldx savx
+       clc
        rts

; ------------------------------------------------------------ LIST
; high bytes after REM are text, not tokens
listh   cpy #4                  ; first byte of the line
        bne +
        ldx #0
        stx remf
+       ldx remf
        beq +
        tax
        bpl lsrom
        jmp $a6f3               ; print the byte as it is
+       cmp #$8f                ; REM
        bne lsrom
        bit $0f
        bmi lsrom               ; inside quotes
        inc remf
lsrom   ora #0                  ; flags as the ROM expects them
        jmp (oldlist)

; ------------------------------------------------------------ output
bsout   pha
        lda DFLTO
        cmp #3
        beq +
        pla
        jmp (oldout)
+       pla
        sta savo
        stx savx
        sty savy
        lda #0
        sta CRSW
        lda savo
        jsr outch
        ldx savx
        ldy savy
        lda savo
        clc
        rts

; A = PETSCII or half of a KS X 1001 pair
outch   ldx COL                 ; a program may have POKEd these
        cpx #40
        bcc +
        ldx #39
        stx COL
+       ldx ROW
        cpx #25
        bcc +
        ldx #24
        stx ROW
+       ldx pend
        beq ocnew
        ldy #0
        sty pend
        cmp #$a1
        bcc +
        cmp #$ff
        beq +
        stx clo                 ; a complete syllable
        sta chi
        jmp puthan
+       pha                     ; it was a graphics character after all
        txa
        jsr ocsing
        pla
ocnew   bit hmode
        bpl ocsing
        cmp #$a4                ; single jamo
        beq +
        cmp #$b0
        bcc ocsing
        cmp #$c9
        bcs ocsing
+       sta pend
        rts
ocflush lda pend
        beq +
        ldx #0
        stx pend
        jmp ocsing
+       rts

ocsing  tax                     ; one plain PETSCII character
        and #$7f
        cmp #$20
        bcs ocprt
        cpx #$0d
        beq newline
        cpx #$8d
        beq newline
        lda INSRT
        beq +
        cpx #$94
        bne ocrev
+       lda QTSW
        beq occtl
        cpx #$14
        beq occtl
ocrev   stx clo                 ; control code shown as a reversed character
        lda #1
        sta chi
        jmp put
ocprt   cpx #$22
        bne +
        lda QTSW
        eor #1
        sta QTSW
+       stx clo
        lda RVS
        beq +
        lda #1
+       sta chi
        jmp put
occtl   txa
        ldy #ctln-1
-       cmp ctlc,y
        beq +
        dey
        bpl -
        rts
+       cpy #16
        bcs +
        sty COLOR
        rts
+       tya
        asl a
        tay
        lda ctla-31,y
        pha
        lda ctla-32,y
        pha
        rts
ctlc    .byte $90,$05,$1c,$9f,$9c,$1e,$1f,$9e,$81,$95,$96,$97,$98,$99,$9a,$9b
        .byte $11,$91,$1d,$9d,$13,$93,$14,$94,$12,$92,$0e,$8e
ctln    = *-ctlc
ctla    .word down-1,up-1,rightk-1,leftk-1,home-1,clear-1,del-1,ins-1
        .word rvson-1,rvsoff-1,hanon-1,hanoff-1

rvson   lda #1
        .byte $2c
rvsoff  lda #0
        sta RVS
        rts
hanon   lda #$80
        .byte $2c
hanoff  lda #0
        sta hmode
        rts

newline lda #0
        sta COL
        sta QTSW
        sta INSRT
        sta RVS
-       jsr down
        ldx ROW
        lda link,x              ; past the rest of a long line
        bne -
        rts
down    ldx ROW
        cpx #24
        bcs scroll
        inc ROW
        rts
up      lda ROW
        beq +
        dec ROW
+       rts
rightk  inc COL
        lda COL
        cmp #40
        bcc +
        lda #0
        sta COL
        jmp down
+       rts
leftk   lda COL
        bne +
        lda ROW
        beq ++
        dec ROW
        lda #40
        sta COL
+       dec COL
+       rts
home    lda #0
        sta COL
        sta ROW
        rts

; whole screen up by one line; ROW stays at 24
scroll  ldx #1
-       ldy link,x
        tya
        sta link-1,x
        txa
        tay
        dey
        jsr moverow             ; row X -> row Y
        inx
        cpx #25
        bne -
        lda #0
        sta link
        sta link+24
        ldx #24
        jsr clrrow
        dec srow                ; where the input line began
        dec shead
        rts

colour  lda COLOR
        asl a
        asl a
        asl a
        asl a
        ora bg
        rts
rowaddr lda r40lo,x             ; p1 = first bytes, p2 = second bytes of row X
        sta p1
        sta p2
        lda r40hi,x
        ora #>SHLO
        sta p1+1
        lda r40hi,x
        ora #>SHHI
        sta p2+1
        rts

; these run in the RAM under the I/O area
newbg   ram
        lda bgnew
        jsr newbgx
        rom
        rts
clrrow  ram
        jsr clrrowx
        rom
        rts
moverow ram
        jsr moverowx
        rom
        rts
r40lo   .byte <(40*range(25))
r40hi   .byte >(40*range(25))

clear   ldx #24
-       lda #0
        sta link,x
        jsr clrrow
        dex
        bpl -
        jmp home

; ---- print the cell clo/chi at the cursor and move on
puthan  lda RVS
        beq put
        lda clo
        and #$7f                ; reversed syllable
        sta clo
put     jsr curpos
        jsr setcell
        lda INSRT
        beq +
        dec INSRT
        beq +
        lsr QTSW                ; no quote mode inside inserted space
+       inc COL
        lda COL
        cmp #40
        bcc +
        lda #0                  ; continue on the next row
        sta COL
        jmp extend
+       rts
curpos  ldx ROW
        ldy COL
        rts

; the cursor leaves ROW at the right edge: join the next row to this line
extend  jsr chain
        ldx ROW
        cpx #24
        bcc +
        jsr scroll
        ldx #24
        lda clen
        cmp #3
        bcs exnew
        lda #1
        sta link,x
exnew   rts
+       inx
        stx ROW
        lda link,x
        bne exnew               ; already joined
        lda clen
        ldy inedit
        bne exopen              ; typing: push the rest down like the ROM
        cmp #2
        bcc exjoin              ; output takes over the row below
        bne exnew
        jsr rowblank            ; third row: ours, so only where it cannot
        bne exnew               ; disturb the layout of a program
exjoin  ldx ROW
        lda #0
        sta link+1,x            ; what follows is a line of its own
        beq exlink
exopen  cmp #3
        bcs exnew
        jsr openrow
exlink  ldx ROW
        lda #1
        sta link,x
        rts

; clen = rows of the line up to and including ROW, chead = its first row
chain   ldx ROW
        ldy #1
-       lda link,x
        beq +
        dex
        iny
        bne -
+       stx chead
        sty clen
        rts
; X = last row of the line that contains row X
lastrow cpx #24
        beq +
        lda link+1,x
        beq +
        inx
        bne lastrow
+       rts
; Z=1 if row X is blank
rowblank
        jsr rowaddr
        ldy #39
-       lda (p1),y
        cmp #32
        bne +
        dey
        bpl -
        lda #0
+       rts
; make room: rows X.. move down, row X becomes blank
openrow stx t3
        ldx #23
-       cpx t3
        bcc +
        lda link,x
        sta link+1,x
        txa
        tay
        iny
        jsr moverow
        dex
        bpl -
+       ldx t3
        lda #0
        sta link,x
        jmp clrrow

; ------------------------------------------------------------ delete, insert
del     lda COL
        ora ROW
        beq dlret
        jsr leftk
        ldx ROW
        jsr lastrow
        stx elast
        ldx ROW
        ldy COL
dlloop  stx erow                ; each cell takes over its right neighbour
        sty ecol
        cpy #39
        bne +
        cpx elast
        beq dlend
        inx
        ldy #$ff
+       iny
        stx nrow
        sty ncol
        jsr getcell
        ldx erow
        ldy ecol
        jsr setcell
        ldx nrow
        ldy ncol
        jmp dlloop
dlend   lda #32
        sta clo
        lda #0
        sta chi
        jsr setcell
dlret   rts

ins     ldx ROW
        jsr lastrow
        stx elast
        ldy #39
        jsr getcell
        lda #0
        sta keepc
        lda clo
        cmp #32
        bne +
        lda chi
        bne +
        lda COL                 ; the cursor on the very last cell counts as full
        cmp #39
        bne isok
        lda ROW
        cmp elast
        bne isok
+       lda ROW                 ; last cell in use: the line needs another row
        pha
        lda elast
        sta ROW
        jsr chain
        lda clen
        cmp #3
        bcs isno
        lda elast
        cmp #24
        bne +
        jsr scroll
        pla
        sec
        sbc #1
        pha
        bcc isno
        ldx #24
        bne isjoin
+       tax
        inx
        jsr openrow
        ldx elast
        inx
isjoin  lda #1
        sta link,x
        stx elast
        pla
        sta ROW
isok    ldx elast
        ldy #39
isloop  cpx ROW
        bne +
        cpy COL
        beq isend
+       stx erow
        sty ecol
        dey
        bpl +
        dex
        ldy #39
+       stx nrow
        sty ncol
        jsr getcell
        ldx erow
        ldy ecol
        jsr setcell
        ldx nrow
        ldy ncol
        jmp isloop
isend   lda #32
        sta clo
        lda #0
        sta chi
        jsr setcell
        inc INSRT
        rts
isno    pla
        sta ROW
        rts

; ------------------------------------------------------------ cells
; getcell: clo/chi/ccol <- cell at row X, column Y
getcell jsr rowaddr
        ram
        lda (p1),y
        sta clo
        lda (p2),y
        sta chi
        lda p2+1
        sec
        sbc #>(SHHI-MATRIX)
        sta p2+1
        lda (p2),y
        sta ccolr
        rom
        lda #$80
        sta keepc
        rts
; setcell: store clo/chi at row X, column Y and draw it
setcell jsr rowaddr
        ram
        lda clo
        sta (p1),y
        lda chi
        sta (p2),y
        bne +                   ; remember how far the row is used
        lda clo
        cmp #32
        beq ++
+       tya
        cmp rwid,x
        bcc +
        adc #0                  ; column + 1
        sta rwid,x
+       rom
; draw clo/chi without storing it
draw    sty t1
        jsr glyph
        ldx drow
        rts

; glyph for clo/chi -> bitmap cell at row X, column t1
glyph   stx drow
        lda chi
        cmp #$a1
        bcs ghan
        jmp grom
ghan    lda #0
        sta rv
        lda clo
        bmi +
        ora #$80
        dec rv
+       tax
        ram
        txa
        cmp #$a4
        beq gjamo
        sec
        sbc #$b0
        tax
        lda x94lo,x             ; index = (lead-$b0)*94 + trail-$a1
        clc
        adc chi
        sta t0
        lda x94hi,x
        adc #0
        sta t2
        lda t0
        sec
        sbc #$a1
        sta t0
        sta p1
        bcs +
        dec t2
+       lda t2
        sta p1+1
        asl p1                  ; * 3
        rol p1+1
        clc
        lda p1
        adc t0
        sta p1
        lda p1+1
        adc t2
        clc
        adc #>GLY
        sta p1+1
        ram
        ldy #0
        lda (p1),y
        sta p2                  ; top part number, low
        iny
        lda (p1),y
        lsr a                   ; C = its bit 8
        tax
        lda MID,x
        sta gb+3
        lda #0
        adc #0
        sta p2+1
        iny
        lda (p1),y
        tax
        lda BOT0,x
        sta gb+4
        lda BOT1,x
        sta gb+5
        lda BOT2,x
        sta gb+6
        ldy #0
        .for i = 0, i < 3, i += 1
        clc
        lda p2
        adc #<([TOP0,TOP1,TOP2][i])
        sta p1
        lda p2+1
        adc #>([TOP0,TOP1,TOP2][i])
        sta p1+1
        lda (p1),y
        sta gb+i
        .next
        jmp gput
gjamo   lda chi
        sec
        sbc #$a1
        cmp #51
        bcc +
        lda #51                 ; not a glyph we have: blank
+       sta t0
        lda #0
        sta p1+1
        lda t0
        asl a
        asl a
        asl a
        rol p1+1
        sec
        sbc t0                  ; * 7
        bcs +
        dec p1+1
+       clc
        adc #<JAMOG
        sta p1
        lda p1+1
        adc #>JAMOG
        sta p1+1
        ram
        ldy #6
-       lda (p1),y
        sta gb,y
        dey
        bpl -
gput    lda #0
        sta gb+7
        jmp gdraw
; one PETSCII character from the character ROM
grom    lda chi
        beq +
        lda #$ff
+       sta rv
        ldy #$d0                ; upper case and graphics
        lda clo
        cmp #$ff
        bne +
        lda #$5e                ; pi
        bne gcode
+       bit hmode
        bpl +
        cmp #$61                ; $61-$7a are small letters in hangul mode
        bcc +
        cmp #$7b
        bcs +
        sbc #$5f
        ldy #$d8
        bne gcode
+       tax
        lsr a
        lsr a
        lsr a
        lsr a
        lsr a
        sta t0
        txa
        and #$1f
        ldx t0
        ora scrc,x
gcode   sty p1+1
        ldy #0
        sty t0
        asl a
        asl a
        rol t0
        asl a
        rol t0
        sta p1
        lda t0
        ora p1+1
        sta p1+1
        lda $01
        and #$f8
        ora #$03                ; character ROM visible
        sta $01
        ldy #7
-       lda (p1),y
        sta gb,y
        dey
        bpl -
        ram
gdraw   jsr gdrawx
        lda r40lo,x
        sta p1
        lda r40hi,x
        ora #>MATRIX
        sta p1+1
        bit keepc
        bpl +
        lda ccolr               ; moved cells keep their colour
        jmp ++
+       jsr colour
+       ldy t1
        sta (p1),y
        rom
        lda #0
        sta keepc
        rts
scrc    .byte $00,$20,$00,$40,$40,$60,$40,$60
; ------------------------------------------------------------ input
basin   lda DFLTN
        beq +
        cmp #3
        beq +
        jmp (oldin)
+       stx savx
        sty savy
        lda CRSW
        bne biget               ; still handing over a line
        lda DFLTN
        bne biline
        jsr edit
biline  jsr build
        lda #1
        sta CRSW
biget   ldx inpos
        cpx inlen
        bne +
        lda #0
        sta CRSW
        lda #$0d
        bne ++
+       inc inpos
        lda inbuf,x
+       ldx savx
        ldy savy
        clc
        rts

; let the user edit until RETURN
edit    jsr ocflush
        jsr chain
        lda chead
        sta shead
        lda ROW
        sta srow
        lda COL
        sta scol
        lda #0
        sta ctc
        inc inedit
edloop  jsr waitkey
        lda kraw
        bmi edplain
        lda kmod
        bne +
        lda kraw                ; F7: layout
        cmp #3
        bne edkey
        lda layout
        eor #$80
        sta layout
        lda #$80
        bne edim
+       cmp #1
        bne edplain             ; C= and CTRL combinations
        lda kraw
        cmp #60                 ; SHIFT+SPACE: hangul / english
        beq edtog
        cmp #4                  ; F2: symbol keys as on a PC / as on the C64
        bne edkey
        lda symset
        eor #1
        sta symset
        jmp edloop
edtog   lda imode
        eor #$80
edim    pha
        jsr commit
        pla
        sta imode
        jmp edloop
edkey   bit imode
        bpl edplain
        lda kraw
        ldx kmod
        beq +
        ora #64
+       tax
        bit layout
        bpl +
        lda K_2B,x
        jmp ++
+       lda K_HAN,x
+       beq edplain
        cmp #$ff
        beq +
        cmp #$80
        bcs edjamo
+       sta kpet                ; digits and signs of the 390 layout
edplain lda kpet
        cmp #$0d                ; SHIFT+RETURN only moves on
        beq edret
        cmp #$14
        bne +
        lda ctc
        beq +
        jsr undokey
        jmp edloop
+       jsr commit
        lda kpet
        ldx QTSW                ; small letters inside quotes
        beq +
        bit hmode
        bpl +
        cmp #$c1
        bcc +
        cmp #$db
        bcs +
        sbc #$5f
+       jsr ocsing
        jmp edloop
edjamo  sta key
        jsr jamo
        jmp edloop
edret   jsr commit
        dec inedit
        rts

; blink until a key arrives
waitkey lda #0
        sta cphase
-       lda $a2
        and #$10
        eor cphase
        bne +
        lda cphase              ; dark -> toggled when the clock bit changes
        eor #$10
        sta cphase
        jsr cursor
+       lda NDX
        beq -
        lda cphase
        and #$10
        beq +
        jsr cursor              ; leave the cell as it was
+       jmp takekey

cursor  ram
        ldx ROW
        lda COL
        asl a
        asl a
        asl a
        ldy #0
        bcc +
        iny
+       sty t0
        clc
        adc bmlo,x
        sta p1
        lda bmhi,x
        adc t0
        sta p1+1
        ldx #0                  ; english: block
        ldy #0
        bit imode
        bpl +
        ldy #6                  ; hangul: two lines at the bottom,
        ldx #1                  ; in three pieces for 390, in two for dubeolsik
        bit layout
        bpl +
        inx
+       lda cshape,x
        sta t0
-       lda (p1),y
        eor t0
        sta (p1),y
        iny
        cpy #8
        bne -
        rom
        rts
cshape  .byte $ff,%11011011,%11100111

; screen line -> inbuf
build   ldx ROW
-       lda link,x              ; first row of the line
        beq +
        dex
        bpl -
+       stx chead
        ldx ROW
        jsr lastrow
        stx elast
        ldy #0                  ; begin where the input began if that is this line
        lda shead
        cmp chead
        beq +
        ldx chead
        stx srow
        sty scol
+       lda DFLTN               ; reading the screen starts at the cursor
        beq +
        lda ROW
        sta srow
        lda COL
        sta scol
+       lda #0
        sta bdqt
        sta inpos
        sta inlen
        sta trim
        ldx srow
        ldy scol
bdloop  stx erow
        sty ecol
        jsr getcell
        lda chi
        cmp #$a1
        bcc bdone
        lda clo
        ora #$80
        jsr bdput
        lda chi
        jsr bdput
        jmp bdmark
bdone   lda clo
        cmp #$22
        bne +
        lda bdqt
        eor #1
        sta bdqt
+       lda clo                 ; control characters count only inside quotes,
        and #$60                ; elsewhere the ROM reads them as letters
        bne +
        lda bdqt
        bne +
        lda clo
        ora #$40
        sta clo
+       lda clo
        jsr bdput
        lda clo
        cmp #32
        beq bdnext
bdmark  lda inlen               ; everything up to here counts
        sta trim
bdnext  ldx erow
        ldy ecol
        iny
        cpy #40
        bcc bdloop
        ldy #0
        inx
        cpx elast
        bcc bdloop
        beq bdloop
        lda trim
        sta inlen
        ldx elast
        stx ROW
        lda #0
        sta QTSW
        sta INSRT
        sta RVS
        sta keepc
        lda #39
        sta COL
        rts
bdput   ldx inlen               ; 89 bytes make BASIC say STRING TOO LONG
        cpx #89
        bcs +
        sta inbuf,x
        inc inlen
+       rts

; ------------------------------------------------------------ composition
; cho 0-18/$ff, jung 0-20/$ff, jong 0-27.  ctc 0 idle 1 L 2 LV 3 LVT 4 V alone
commit  lda ctc
        beq cmret
        lda #0
        sta ctc
        jsr encode
        lda clo
        cmp #$c9
        beq cmsplit
cmput   jmp puthan
cmsplit lda jung                ; a syllable KS X 1001 does not have
        pha
        lda #$ff
        sta jung
        jsr encode
        jsr puthan
        lda #$ff
        sta cho
        pla
        sta jung
        jsr encode
        jmp puthan
cmret   rts

show    jsr encode              ; draw the open syllable at the cursor
        jsr curpos
        jmp draw

undokey ldx undo
        bne +
        lda #0                  ; nothing left: the old cell comes back
        sta ctc
        jsr curpos
        jsr getcell
        jsr curpos
        jmp draw
+       dex
        stx undo
        jsr popst
        jmp show
popst   lda u_ctc,x
        sta ctc
        lda u_cho,x
        sta cho
        lda u_jung,x
        sta jung
        lda u_jong,x
        sta jong
        rts
pushst  ldx undo
        lda ctc
        sta u_ctc,x
        lda cho
        sta u_cho,x
        lda jung
        sta u_jung,x
        lda jong
        sta u_jong,x
        inc undo
        rts
; after pushst and a change: keep it (C=0) or take it back (C=1)
try     jsr encode
        bcs +
        jsr curpos
        jsr draw
        clc
        rts
+       dec undo
        ldx undo
        jsr popst
        sec
        rts

jamo    lda key
        and #$1f
        sta knum
        lda key
        cmp #$a0
        bcc jcho
        cmp #$c0
        bcs jjong
; --- vowel
        bit layout
        bpl jvow
        lda ctc                 ; dubeolsik: the final moves on
        cmp #3
        bne jvow
        ldx jong
        lda T_MOVE,x
        pha
        lda T_REST,x
        sta jong
        jsr commit
        pla
        sta cho
        jsr newcho
jvow    lda ctc
        cmp #1
        bne +
        jsr pushst
        lda knum
        sta jung
        lda #2
        sta ctc
        jsr try
        bcs jvnew
        rts
+       cmp #2
        beq +
        cmp #4
        bne jvnew
+       lda jung
        ora #$a0
        ldx key
        jsr trycomb
        bcc jvnew
        jsr pushst
        lda res
        sta jung
        jsr try
        bcs jvnew
        rts
jvnew   jsr commit
        lda #$ff
        sta cho
        lda knum
        sta jung
        lda #4
        bne jopen
; --- initial (or any dubeolsik consonant)
jcho    bit layout
        bmi j2con
        lda ctc
        cmp #1
        bne jcnew
        lda cho
        ora #$80
        ldx key
        jsr trycomb
        bcc jcnew
        jsr pushst
        lda res
        sta cho
        jmp try
jcnew   jsr commit
        lda knum
        sta cho
newcho  lda #$ff
        sta jung
        lda #1
jopen   sta ctc
        lda #0
        sta jong
        sta undo
        jmp show
; --- final
jjong   lda ctc
        cmp #2
        bne +
        lda knum
jaddt   sta res
        jsr pushst
        lda res
        sta jong
        lda #3
        sta ctc
        jsr try
        bcs jtnew
        rts
+       cmp #3
        bne jtnew
        lda jong
        ora #$c0
        ldx key
        jsr trycomb
        bcc jtnew
        lda res
        jmp jaddt
jtnew   bit layout
        bmi jcnew
        jsr commit              ; 390: a final on its own is closed at once
        lda #$ff
        sta cho
        sta jung
        lda knum
        sta jong
        lda #1
        sta ctc
        jmp commit
j2con   lda ctc
        ldx knum
        cmp #2
        bne +
        lda T_C2J,x
        beq jcnew
        jmp jaddt
+       cmp #3
        bne jcnew
        lda T_C2J,x
        beq jcnew
        cmp jong
        beq jcnew               ; doubled finals are typed with SHIFT
        ora #$c0
        tax
        lda jong
        ora #$c0
        jsr trycomb
        bcc jcnew
        lda res
        jmp jaddt

trycomb sta t0                  ; A old, X new (tagged) -> res, C=1 if they combine
        stx t2
        ldx #0
-       lda T_COMB,x
        beq tcno
        cmp t0
        bne +
        lda T_COMB+1,x
        cmp t2
        bne +
        lda T_COMB+2,x
        and #$1f
        sta res
        sec
        rts
+       inx
        inx
        inx
        bne -
tcno    clc
        rts

; cho/jung/jong -> clo/chi.  C=1 if KS X 1001 has no such syllable
encode  ldx cho
        bmi enlone
        lda jung
        bpl ensyl
        lda T_CJ,x
        jmp enjam
enlone  lda jung
        bmi +
        clc
        adc #30
        bne enjam
+       ldx jong
        lda T_TJ,x
enjam   clc
        adc #$a1
        sta chi
        lda #$a4
        sta clo
        clc
        rts
ensyl   lda CUML,x
        sta t0
        lda CUMH,x
        sta t2
        lda c21hi,x             ; p3 = group row, 21 medials per initial
        sta p3+1
        lda c21lo,x
        clc
        adc #<MIDX
        sta p3
        lda p3+1
        adc #>MIDX
        sta p3+1
        ldy #0
-       lda (p3),y
        tax
        cpy jung
        beq +
        lda t0
        clc
        adc MCNT,x
        sta t0
        bcc *+4
        inc t2
        iny
        bne -
+       lda MSK0,x              ; bits below the final are syllables before it
        sta p3
        lda MSK1,x
        sta p3+1
        lda MSK2,x
        sta p1
        lda MSK3,x
        sta p1+1
        ldy jong
-       lsr p1+1
        ror p1
        ror p3+1
        ror p3
        dey
        bmi +
        bcc -
        inc t0
        bne -
        inc t2
        bne -
+       bcc enextra
        ldx #$b0                ; t2:t0 / 94
-       lda t2
        bne +
        lda t0
        cmp #94
        bcc ++
+       lda t0
        sec
        sbc #94
        sta t0
        bcs *+4
        dec t2
        inx
        bne -
+       stx clo
        clc
        adc #$a1
        sta chi
        clc
        rts
enextra lda jong                ; the five in-between forms
        bne enbad
        ldx #4
-       lda cho
        cmp XC,x
        bne +
        lda jung
        cmp XV,x
        beq ++
+       dex
        bpl -
enbad   sec
        rts
+       txa
        clc
        adc #$a1
        sta chi
        lda #$c9
        sta clo
        clc
        rts
c21lo   .byte <(21*range(19))
c21hi   .byte >(21*range(19))
T_CJ    .byte 0,1,3,6,7,8,16,17,18,20,21,22,23,24,25,26,27,28,29

; ---- variables
oldout  .word ?
oldin   .word ?
oldget  .word ?
oldnmi  .word ?
oldlist .word ?
rwid    .fill 25                ; used columns of each row
vars
link    .fill 26
rawc    .fill 11
rawk    .fill 11
rawm    .fill 11
iold    .fill 8
icur    .fill 8
iq      .fill 3
irep    .byte ?
irepc   .byte ?
bg      .byte ?
bgnew   .byte ?
symset  .byte ?
hmode   .byte ?                 ; $80: hangul pairs, small letters; 0: graphics
imode   .byte ?                 ; $80: typing hangul
layout  .byte ?                 ; $80: dubeolsik
kraw    .byte ?
kmod    .byte ?
kpet    .byte ?
savx    .byte ?
savy    .byte ?
savo    .byte ?
remf    .byte ?
pend    .byte ?
clo     .byte ?
chi     .byte ?
ccolr   .byte ?
keepc   .byte ?
rv      .byte ?
drow    .byte ?
gb      .fill 8
chead   .byte ?
clen    .byte ?
erow    .byte ?
ecol    .byte ?
nrow    .byte ?
ncol    .byte ?
elast   .byte ?
srow    .byte ?
shead   .byte ?
scol    .byte ?
cphase  .byte ?
inpos   .byte ?
inlen   .byte ?
trim    .byte ?
bdqt    .byte ?
ctc     .byte ?
inedit  .byte ?                 ; 1 while the user edits
cho     .byte ?
jung    .byte ?
jong    .byte ?
undo    .byte ?
key     .byte ?
knum    .byte ?
res     .byte ?
u_ctc   .fill 7
u_cho   .fill 7
u_jung  .fill 7
u_jong  .fill 7
varend
        .cerror * > $d000, "resident part too long"
rescend
        .here
        .align $100, 0
PA0     .logical $a000
        .include "font_a.inc"
        .include "banner.inc"
x94lo   .byte <(94*range(26))
x94hi   .byte >(94*range(26))

        .cerror * > $c000, "a000 part too long"
        .here
