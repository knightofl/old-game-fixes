; C64 Hangul editor (Dubeolsik and Sebeolsik 390, KSSM Johab text,
; saved as Johab or as KS X 1001 Wansung = EUC-KR)  - test version 0.7
; Key and automaton tables come from the Sebeolsik 390 conversion (V10) of
; MR-128 HANGUL (1988 Park.hy).  Fonts: Galmuri9, Mono9 and 7 (OFL 1.1).   Assemble with: python3 build.py (64tass)

; LAYOUT (set with -D) is the layout at start: 0 = Sebeolsik 390, $80 = Dubeolsik
ROWS    = 19                    ; 10 pixel lines each (190 of 192)
COLS    = 64                    ; 5 pixels each; a syllable takes two
STCOLS  = 40                    ; status line, 8x8 characters
BITMAP  = $e000
SCREEN  = $cc00                 ; colour matrix
SPRPTR  = SCREEN+$3f8
SPRDAT  = $cb80                 ; two sprite shapes
TXTEND  = $cb80                 ; end of text memory
SHADLO  = $d600                 ; RAM below the I/O area: lead byte (or ASCII)
SHADHI  = $db00                 ; and trail byte of each cell, 1216 bytes each
MARK    = $01                   ; right half of a wide character

SETLFS  = $ffba
SETNAM  = $ffbd
OPEN    = $ffc0
CLOSE   = $ffc3
CHKIN   = $ffc6
CHKOUT  = $ffc9
CLRCHN  = $ffcc
CHRIN   = $ffcf
CHROUT  = $ffd2
READST  = $ffb7
SETMSG  = $ff90
HANBOOT = $080d                 ; start of HANBASIC's loader
CLALL   = $ffe7

; ---- zero page (BASIC area only, KERNAL keeps $90-$ff)
*       = $02
ptr     .word ?                 ; walking pointer
gs      .word ?                 ; gap start = cursor
ge      .word ?                 ; gap end
top     .word ?                 ; first visible row (always <= gs)
buf     .word ?                 ; start of text
tend    .word ?                 ; end of text
target  .word ?
rs      .word ?
q       .word ?
g1      .word ?
g2      .word ?
g3      .word ?
d1      .word ?
d2      .word ?
d3      .word ?
d4      .word ?
sp      .word ?
col     .byte ?
row     .byte ?
w       .byte ?
ch      .byte ?
ch2     .byte ?
cidx    .word ?                 ; shadow index of row
crow    .byte ?
ccol    .byte ?
prow    .byte ?
pcol    .byte ?
goal    .byte ?
ctc     .byte ?                 ; 0 idle 1 cho 2 cho+jung 3 +jong 4 lone jung
cho     .byte ?
jung    .byte ?
jong    .byte ?
undo    .byte ?                 ; depth of composition history
key     .byte ?
mods    .byte ?
mode    .byte ?                 ; 0 english, $80 hangul
engset  .byte ?
layout  .byte ?                 ; 0 sebeolsik 390, $80 dubeolsik
dirty   .byte ?
vert    .byte ?
tmp     .byte ?
tmp2    .byte ?
cnt     .byte ?
msg     .word ?
dev     .byte ?
err     .byte ?
stat    .byte ?
kcode   .byte ?                 ; how files are written: 0 johab, 1 wansung
ci      .byte ?
vi      .byte ?
ti      .byte ?
n0      .byte ?
n1      .byte ?
elen    .byte ?
; irq
iq      .byte ?
iold    .fill 8
icur    .fill 8
imod    .byte ?
irep    .byte ?
irepc   .byte ?
irept   .byte ?
blink   .byte ?
sprcol  .byte ?                 ; cursor enabled
qh      .byte ?
qt      .byte ?
        .cerror * > $90, "zero page full"

*       = $0801
        .word nextl, 2026
        .null $9e, format("%d", start)
nextl   .word 0

start   sei
        cld
        ldx #$ff
        txs
        lda $ba                 ; drive we were loaded from
        cmp #8
        bcs +
        lda #8
+       pha
        ldx #0
        txa
-       sta $02,x
        inx
        cpx #$8e
        bne -
        pla
        sta dev
        lda #$36                ; BASIC ROM out, KERNAL + I/O in
        sta $01
        jsr $ff8a               ; drop hooks of Hangul BASIC, whose code we overwrite
        lda #<irqrom
        sta $0314
        lda #>irqrom
        sta $0315
        lda #<nmi
        sta $0318
        sta $fffa               ; RAM vectors for when KERNAL is banked out
        lda #>nmi
        sta $0319
        sta $fffb
        lda #<irqram
        sta $fffe
        lda #>irqram
        sta $ffff
        lda #0
        sta $d015
        jsr SETMSG
        lda #$34                ; move the KS tables below the I/O area
        sta $01
        ldx #0
-       .for i = 0, i < 6, i += 1
        lda KSLOAD+i*256,x
        sta $d000+i*256,x
        .next
        inx
        bne -
        lda #$36
        sta $01
        ldx #0
        txa
-       sta keyq,x
        sta keyq+128,x          ; may run into the still empty text area
        inx
        bne -
        lda #$ff
        sta irep
        ldx #7
-       sta iold,x
        dex
        bpl -
        sta $91
        lda #LAYOUT
        sta layout
        lda #$80
        sta mode
        jsr initvid
        jsr newdoc
        cli
        jsr help
        jsr status
main    jsr refresh
mainnr  jsr getkey
        jsr clrmsg
        jsr dokey
        jmp main

newdoc  lda #<TEXT
        sta buf
        sta gs
        sta top
        lda #>TEXT
        sta buf+1
        sta gs+1
        sta top+1
        lda #<TXTEND
        sta ge
        sta tend
        lda #>TXTEND
        sta ge+1
        sta tend+1
        lda #0
        sta ctc
        sta dirty
        sta goal
        sta fname
        sta rva
        rts

; ------------------------------------------------------------ video
initvid lda #0
        sta d1
        lda #>BITMAP
        sta d1+1
        ldy #0
        ldx #$1f
        tya
-       sta (d1),y
        iny
        bne -
        inc d1+1
        dex
        bne -
        ldy #$3f
-       sta $ff00,y
        dey
        bpl -
        ldx #0
-       lda #$01                ; black on white
        sta SCREEN,x
        sta SCREEN+$100,x
        sta SCREEN+$200,x
        sta SCREEN+$2c0,x
        inx
        bne -
        ldx #39
        lda #$16                ; white on blue
-       sta SCREEN+960,x
        dex
        bpl -
        jsr clrshad
        ldx #0
        txa
-       sta SPRDAT,x
        inx
        bpl -
        ldx #27                 ; shape 0: vertical bar, 2 px x 10
        lda #$c0
-       sta SPRDAT,x
        dex
        dex
        dex
        bpl -
        lda #$ff                ; shape 1: underline, 10 px
        sta SPRDAT+64+27
        sta SPRDAT+64+30
        lda #$c0
        sta SPRDAT+64+28
        sta SPRDAT+64+31
        lda #2
        sta $d027
        lda #0
        sta $d017
        sta $d01c
        sta $d01d
        lda #1
        sta $d01b               ; cursor behind the text
        lda #14
        sta $d020
        lda #1
        sta $d021
        lda $dd00
        and #$fc
        sta $dd00
        lda #$38
        sta $d018
        lda #$c8
        sta $d016
        lda #$3b
        sta $d011
        rts

clrshad sei
        lda #$34
        sta $01
        ldx #0                  ; matches the cleared bitmap
        lda #32
-       sta SHADLO,x
        sta SHADLO+$100,x
        sta SHADLO+$200,x
        sta SHADLO+$300,x
        sta SHADLO+ROWS*COLS-256,x
        inx
        bne -
        lda #$36
        sta $01
        rts

; ------------------------------------------------------------ interrupts
nmi     rti
irqram  pha
        txa
        pha
        tya
        pha
irqrom  lda $01
        pha
        lda #$35
        sta $01
        lda $dc0d
        ldx #7                  ; read the whole matrix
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
        lda #0
        sta imod
        lda icur+1
        and #$80
        beq +
        lda icur+6
        and #$10
        bne ++
+       lda #1
        sta imod
+       lda icur+7
        and #$20
        bne +
        lda imod
        ora #2                  ; C=
        sta imod
+       lda icur+7
        and #$04
        bne +
        lda imod
        ora #4                  ; CTRL
        sta imod
+       lda icur+1              ; hide modifier keys from the edge detector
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
        and iold,x              ; newly pressed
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
        lda #22
        sta irepc
        pla
+       iny
        cpy #8
        bne ibit
inext   lda icur,x
        sta iold,x
        dex
        bpl icol
        lda irep                ; auto repeat: cursor, DEL, SPACE only
        beq +
        cmp #2
        beq +
        cmp #7
        beq +
        cmp #60
        bne iblink
+       lsr a
        lsr a
        lsr a
        tax
        lda irep
        and #7
        tay
        lda bitm,y
        and icur,x
        bne istop               ; released
        dec irepc
        bne iblink
        lda #3
        sta irepc
        lda qh
        cmp qt
        bne iblink
        lda irep
        jsr ipush
        jmp iblink
istop   lda #$ff
        sta irep
iblink  inc blink
        ldy #0
        lda sprcol
        beq +
        lda blink
        and #$20
        bne +
        iny
+       sty $d015
        pla
        sta $01
        pla
        tay
        pla
        tax
        pla
        rti

ipush   pha                     ; A = matrix code
        lda qh
        clc
        adc #1
        and #15
        cmp qt
        beq ifull
        sty iq
        ldy qh
        sta qh
        pla
        sta keyq,y
        lda imod
        sta modq,y
        ldy iq
        rts
ifull   pla
        rts

colsel  .byte $fe,$fd,$fb,$f7,$ef,$df,$bf,$7f
bitm    .byte 1,2,4,8,16,32,64,128

; raw key -> A = code (1-31 command, 32-126 ASCII, >=$80 jamo)
getkey  ldy qt
        cpy qh
        beq getkey
        lda keyq,y
        sta key
        lda modq,y
        sta mods
        iny
        tya
        and #15
        sta qt
        lda mods
        and #4
        bne gkctrl
        lda mods
        and #2
        bne gkcbm
        lda mods
        and #1
        beq +
        lda #64
+       ora key
        tax
        bit mode
        bmi gkhan
gkeng   lda engset
        bne +
        lda K_PC,x
        jmp gkend
+       lda K_C64,x
        jmp gkend
gkhan   bit layout
        bpl +
        lda K_2B,x
        beq gkeng               ; not a letter: same symbols as in english mode
        rts
+       lda K_HAN,x
gkend   beq getkey
        rts
gkctrl  lda key
        cmp #37                 ; CTRL-K hangul / CTRL-A english, as on Apple
        bne +
        lda #21
        rts
+       cmp #10
        bne getkey
        lda #22
        rts
gkcbm   lda mods
        and #1
        tax
        lda key
        cmp #7
        bne +
        lda cbmcrs,x
        rts
+       cmp #51
        bne +
        lda cbmhom,x
        rts
+       cmp #62                 ; C=-Q
        bne +
        lda #24
        rts
+       cmp #60
        bne getkey
        lda #19
        rts
cbmcrs  .byte 11,12
cbmhom  .byte 7,10

; ------------------------------------------------------------ key dispatch
dokey   sta key
        cmp #32
        bcs +
        asl a
        tax
        lda cmds-2,x
        sta target
        lda cmds-1,x
        sta target+1
        cpx #8*2                ; DEL looks at the open syllable first
        beq dkgo
        lda #0
        sta ctc
dkgo    jmp (target)
+       cmp #$80
        bcc +
        jmp jamo
+       ldx #0
        stx ctc
insasc  pha                     ; insert one byte
        jsr room
        pla
        bcs insfull
        ldy #0
        sta (gs),y
        inc gs
        bne +
        inc gs+1
+       lda #1
        sta dirty
        rts
insfull lda #<s_full
        ldx #>s_full
        jmp setmsg

room    sec                     ; C=1 when fewer than 4 bytes are free
        lda ge
        sbc gs
        tax
        lda ge+1
        sbc gs+1
        bne +
        cpx #4
        bcs +
        sec
        rts
+       clc
        rts

cmds    .word c_right,c_left,c_down,c_up,c_home,c_end,c_top,c_del
        .word c_delf,c_bot,c_pgdn,c_pgup,c_ret,help,c_load,c_save
        .word c_lay,c_new,c_mode,c_eset,c_han,c_eng,c_code,c_quit,c_dir

c_code  lda kcode               ; F6: file code
        eor #1
        sta kcode
        jmp status

c_ret   lda #13
        jmp insasc
c_mode  lda mode
        eor #$80
-       sta mode
        jmp status
c_han   lda #$80
        bne -
c_eng   lda #0
        beq -
c_eset  lda engset
        eor #1
        sta engset
        lda #0
        beq -                   ; also switch to english so the change shows
c_lay   lda layout              ; F7: dubeolsik <-> sebeolsik 390
        eor #$80
        sta layout
        jmp c_han

; ------------------------------------------------------------ automaton
jamo    bit layout
        bpl jamo3
        cmp #$a0
        bcs dvow
; --- dubeolsik consonant: becomes a final whenever it can
        and #$1f
        sta tmp2
        tax
        lda ctc
        cmp #2
        beq dfin
        cmp #3
        bne dnew
        lda T_C2J,x             ; second half of a double final?
        beq dnew
        cmp jong
        beq dnew                ; doubled finals are typed with SHIFT here
        ora #$c0
        sta key
        lda jong
        ora #$c0
        jsr trycomb
        bcc dnew
        sta tmp2
        jsr push
        lda tmp2
        sta jong
        jmp jput
dfin    lda T_C2J,x
        beq dnew                ; no such final
        sta tmp2
        jsr push
        lda tmp2
        sta jong
        lda #3
        sta ctc
        jmp jput
dnew    jmp jnewc
; --- dubeolsik vowel: the final (or its second half) moves on
dvow    ldx ctc
        cpx #3
        bne dvgo
        jsr room
        bcc +
        jmp insfull
+       ldx jong
        lda T_REST,x
        sta jong
        lda T_MOVE,x
        pha
        jsr jput
        pla
        sta cho
        lda #2
        sta jung
        lda #1
        sta jong
        jsr jopen               ; the moved consonant, then the vowel joins it
dvgo    lda key

jamo3   pha
        and #$1f
        sta tmp2
        pla
        cmp #$a0
        bcc jcho
        cmp #$c0
        bcs jjong
; --- jungseong
        lda ctc
        cmp #1
        bne +
        jsr push
        lda tmp2
        sta jung
        lda #2
        sta ctc
        jmp jput
+       cmp #2
        beq +
        cmp #4
        bne jlonev
+       lda jung
        ora #$a0
        jsr trycomb
        bcc jlonev
        sta tmp2
        jsr push
        lda tmp2
        sta jung
        jmp jput
jlonev  ldx #1                  ; vowel alone
        stx cho
        stx jong
        lda tmp2
        sta jung
        lda #4
        jmp jopen
; --- choseong
jcho    lda ctc
        cmp #1
        bne jnewc
        lda cho
        ora #$80
        jsr trycomb
        bcc jnewc
        sta tmp2
        jsr push
        lda tmp2
        sta cho
        jmp jput
jnewc   lda tmp2
        sta cho
        lda #2
        sta jung
        lda #1
        sta jong
        bne jopen               ; state 1
; --- jongseong
jjong   lda ctc
        cmp #2
        bne +
        jsr push
        lda tmp2
        sta jong
        lda #3
        sta ctc
        jmp jput
+       cmp #3
        bne jlonet
        lda jong
        ora #$c0
        jsr trycomb
        bcc jlonet
        sta tmp2
        jsr push
        lda tmp2
        sta jong
        jmp jput
jlonet  ldx #1                  ; final alone: closed at once, never moves on
        stx jong
        lda #2
        sta jung
        ldy tmp2
        lda T_CHOOF,y
        bne +
        sty jong                ; clusters keep the final slot
        txa
+       sta cho
        lda #0
jopen   sta ctc
        lda #0
        sta undo
        jsr room
        bcc +
        lda #0
        sta ctc
        jmp insfull
+       clc
        lda gs
        adc #2
        sta gs
        bcc jput
        inc gs+1
jput    sec                     ; store the syllable just before the cursor
        lda gs
        sbc #2
        sta ptr
        lda gs+1
        sbc #0
        sta ptr+1
        lda jung
        lsr a
        lsr a
        lsr a
        sta tmp
        lda cho
        asl a
        asl a
        ora tmp
        ora #$80
        ldy #0
        sta (ptr),y
        lda jung
        asl a
        asl a
        asl a
        asl a
        asl a
        ora jong
        iny
        sta (ptr),y
        sty dirty
        rts

trycomb sta tmp                 ; A = old jamo (tagged), key = new one
        ldx #0
-       lda T_COMB,x
        beq tcno
        cmp tmp
        bne +
        lda T_COMB+1,x
        cmp key
        bne +
        lda T_COMB+2,x
        and #$1f
        sec
        rts
+       inx
        inx
        inx
        bne -
tcno    clc
        rts

push    ldx undo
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

c_del   lda ctc                 ; DEL
        beq delchar
        ldx undo
        beq delall
        dex
        stx undo
        lda u_ctc,x
        sta ctc
        lda u_cho,x
        sta cho
        lda u_jung,x
        sta jung
        lda u_jong,x
        sta jong
        jmp jput
delall  lda #0
        sta ctc
delchar jsr prevchar
        bcs +
        lda q
        sta gs
        lda q+1
        sta gs+1
        lda #1
        sta dirty
+       rts

c_delf  jsr nextw
        bcs +
        adc ge
        sta ge
        bcc +
        inc ge+1
+       lda #1
        sta dirty
        rts

; ------------------------------------------------------------ gap buffer
; width in bytes of the character after the cursor -> A (C=1 at end)
nextw   lda ge
        cmp tend
        bne +
        lda ge+1
        cmp tend+1
        beq nwend
+       ldy #0
        lda (ge),y
        sta ch
        asl a
        lda #1
        adc #0
        clc
        rts
nwend   sec
        rts

; q = start of the character before the cursor, C=1 at start of text
prevchar
        lda gs
        cmp buf
        bne +
        lda gs+1
        cmp buf+1
        bne +
        sec
        rts
+       lda gs
        sta ptr
        lda gs+1
        sta ptr+1
        jsr parast              ; ptr = start of paragraph
        lda ptr
        cmp gs
        bne pcwalk
        lda ptr+1
        cmp gs+1
        bne pcwalk
        sec                     ; previous character is CR
        lda gs
        sbc #1
        sta q
        lda gs+1
        sbc #0
        sta q+1
        clc
        rts
pcwalk  ldy #0
-       lda ptr
        sta q
        lda ptr+1
        sta q+1
        lda (ptr),y
        asl a
        lda ptr
        adc #0
        sta ptr
        bcc +
        inc ptr+1
+       inc ptr
        bne +
        inc ptr+1
+       lda ptr
        cmp gs
        bne -
        lda ptr+1
        cmp gs+1
        bne -
        clc
        rts

; ptr -> start of its paragraph
parast  ldy #0
-       lda ptr
        cmp buf
        bne +
        lda ptr+1
        cmp buf+1
        beq pardone
+       lda ptr
        bne +
        dec ptr+1
+       dec ptr
        lda (ptr),y
        cmp #13
        bne -
        inc ptr
        bne pardone
        inc ptr+1
pardone rts

; move the cursor one character right (C=1 at end)
right   jsr nextw
        bcs +
        sta w
        ldy #0
-       lda (ge),y
        sta (gs),y
        inc ge
        bne *+4
        inc ge+1
        inc gs
        bne *+4
        inc gs+1
        dec w
        bne -
        clc
+       rts

; move the cursor back to target (<= gs)
moveto  ldy #0
-       lda gs
        cmp target
        bne +
        lda gs+1
        cmp target+1
        beq mvdone
+       lda gs
        bne +
        dec gs+1
+       dec gs
        lda ge
        bne +
        dec ge+1
+       dec ge
        lda (gs),y
        sta (ge),y
        jmp -
mvdone  rts

left    jsr prevchar
        bcs +
        lda q
        sta target
        lda q+1
        sta target+1
        jsr moveto
        clc
+       rts

; ------------------------------------------------------------ rows
; fetch the character at ptr -> A/ch, ch2, w.  C=1 at end of text
fetch   lda ptr
        cmp gs
        bne +
        lda ptr+1
        cmp gs+1
        bne +
        lda ge
        sta ptr
        lda ge+1
        sta ptr+1
+       lda ptr
        cmp tend
        bne +
        lda ptr+1
        cmp tend+1
        beq fend
+       ldy #1
        lda (ptr),y
        sta ch2
        dey
        sty w
        lda (ptr),y
        sta ch
        asl a
        bcc +
        inc w
+       inc w
        lda ch
        clc
        rts
fend    sec
        rts

adv     lda ptr                 ; ptr += w
        clc
        adc w
        sta ptr
        bcc +
        inc ptr+1
+       rts

canon   lda ptr                 ; the cursor position is always written as gs
        cmp ge
        bne +
        lda ptr+1
        cmp ge+1
        bne +
        lda gs
        sta ptr
        lda gs+1
        sta ptr+1
+       rts

; ptr: row start -> next row start.  C=1 if the text ends in this row
rownext lda #0
        sta col
-       jsr fetch
        bcs rnend
        cmp #13
        beq rncr
        lda col
        clc
        adc w
        cmp #COLS+1
        bcs rnwrap
        sta col
        jsr adv
        jmp -
rncr    inc ptr
        bne rnwrap
        inc ptr+1
rnwrap  jsr canon
        clc
rnend   rts

; ptr (<= gs) -> start of the screen row that contains it
rowstart
        lda ptr
        sta target
        lda ptr+1
        sta target+1
        jsr parast
-       lda ptr
        sta q
        lda ptr+1
        sta q+1
        jsr rownext
        bcs rsq
        lda target
        cmp ptr
        lda target+1
        sbc ptr+1
        bcs -                   ; target >= next row
rsq     lda q
        sta ptr
        lda q+1
        sta ptr+1
        rts

; ptr = row start -> previous row start (C=1 if there is none)
prevrow lda ptr
        cmp buf
        bne +
        lda ptr+1
        cmp buf+1
        bne +
        sec
        rts
+       lda ptr
        bne +
        dec ptr+1
+       dec ptr
        jsr rowstart
        clc
        rts

currs   lda gs                  ; rs = row start of the cursor
        sta ptr
        lda gs+1
        sta ptr+1
        jsr rowstart
        sta rs+1
        lda ptr
        sta rs
        rts

; ------------------------------------------------------------ cursor keys
c_right jmp right
c_left  jmp left

c_up    inc vert
up      jsr currs
        jsr prevrow
        bcs updone
        lda #0
        sta col
-       jsr fetch               ; walk to the goal column
        bcs upset
        cmp #13
        beq upset
        lda col
        clc
        adc w
        cmp goal
        beq +
        bcs upset
+       sta col
        lda ptr
        sta q
        lda ptr+1
        sta q+1
        jsr adv
        lda ptr
        cmp rs
        bne -
        lda ptr+1
        cmp rs+1
        bne -
        lda q                   ; do not run into the next row
        sta ptr
        lda q+1
        sta ptr+1
upset   lda ptr
        sta target
        lda ptr+1
        sta target+1
        jsr moveto
        clc
updone  rts

c_down  inc vert
down    jsr currs
        jsr rownext
        bcs dndone
        lda ptr
        sta target
        lda ptr+1
        sta target+1
-       lda ge
        cmp target
        bne +
        lda ge+1
        cmp target+1
        beq dncol
+       jsr right
        jmp -
dncol   lda #0
        sta col
-       jsr nextw
        bcs dnok
        ldx ch
        cpx #13
        beq dnok
        clc
        adc col
        cmp #COLS+1
        bcs dnback              ; soft wrap: stay on this row
        cmp goal
        beq +
        bcs dnok
+       sta col
        jsr right
        jmp -
dnback  jsr left
dnok    clc
dndone  rts

c_pgup  lda #ROWS-1
        sta cnt
-       jsr c_up
        dec cnt
        bne -
        rts
c_pgdn  lda #ROWS-1
        sta cnt
-       jsr c_down
        dec cnt
        bne -
        rts

c_home  jsr currs
        lda rs
        sta target
        lda rs+1
        sta target+1
        jmp moveto

c_end   lda #COLS
        sta goal
        inc vert
        jsr currs
        lda rs
        sta target
        lda rs+1
        sta target+1
        jsr moveto
        jmp dncol

c_top   lda buf
        sta target
        lda buf+1
        sta target+1
        jmp moveto

c_bot   jsr right
        bcc c_bot
        rts

; ------------------------------------------------------------ display
refresh jsr ensure
        jsr render
        lda vert
        bne +
        lda ccol
        sta goal
+       lda #0
        sta vert
        jmp cursor

; choose top so that the cursor row is visible
ensure  jsr currs
        lda rva                 ; is this row on the screen already?  ral/rah hold
        beq enslow              ; the row starts of the last picture
        sec
        lda ge0
        sbc gs0
        sta g1
        lda ge0+1
        sbc gs0+1
        sta g1+1
        ldx #0
-       lda rah,x
        beq enslow
        sta d1+1
        lda ral,x
        sta d1
        cmp ge0
        lda d1+1
        sbc ge0+1
        bcc +
        lda d1                  ; it lay behind the gap: same place in the text
        sbc g1
        sta d1
        lda d1+1
        sbc g1+1
        sta d1+1
+       lda d1
        cmp rs
        bne +
        lda d1+1
        cmp rs+1
        beq ensrts
+       inx
        cpx #ROWS
        bne -
        lda d1                  ; below the last row: count from there
        cmp rs
        lda d1+1
        sbc rs+1
        bcs enslow
        lda #ROWS-1
        .byte $2c
enslow  lda #0
        sta ecnt
        lda top
        sta otop
        lda top+1
        sta otop+1
        lda #0
        sta blits
        lda d1
        sta ebase
        lda d1+1
        sta ebase+1
        jsr ensur2
        lda blits
        bne ensrts              ; scrolled, the row list with it
        lda top
        cmp otop
        bne +
        lda top+1
        cmp otop+1
        beq ensrts
+       lda #0
        sta rva
ensrts  rts

ensur2
        lda gs                  ; top must be a valid row start <= rs
        cmp top
        lda gs+1
        sbc top+1
        bcs +
        lda rs
        sta top
        lda rs+1
        sta top+1
+       lda top
        sta ptr
        lda top+1
        sta ptr+1
        jsr rowstart
        lda ptr
        sta top
        lda ptr+1
        sta top+1
        lda rs
        cmp top
        lda rs+1
        sbc top+1
        bcs ensdn
        lda rs                  ; cursor above the window
        sta ptr
        lda rs+1
        sta ptr+1
        jsr rownext
        lda ptr
        cmp top
        bne +
        lda ptr+1
        cmp top+1
        bne +
        jsr blitdn
+       lda rs
        sta top
        lda rs+1
        sta top+1
        rts
ensdn   lda top                 ; count rows from top to the cursor
        ldx top+1
        ldy ecnt
        beq +
        lda ebase
        ldx ebase+1
+       sta ptr
        stx ptr+1
        sty cnt
-       lda ptr
        cmp rs
        bne +
        lda ptr+1
        cmp rs+1
        beq ensct
+       lda cnt
        cmp #ROWS*2
        bcs ensfar
        jsr rownext
        inc cnt
        jmp -
ensct   lda cnt
        sec
        sbc #ROWS-1
        beq ensok
        bcc ensok
        sta cnt
        cmp #1
        bne +
        jsr blitup
+       lda top
        sta ptr
        lda top+1
        sta ptr+1
-       jsr rownext
        dec cnt
        bne -
        beq enset
ensfar  lda rs
        sta ptr
        lda rs+1
        sta ptr+1
        lda #ROWS-1
        sta cnt
-       jsr prevrow
        dec cnt
        bne -
enset   lda ptr
        sta top
        lda ptr+1
        sta top+1
ensok   rts

; lay out the text and draw only the cells that differ from the screen
render  lda #$34                ; shadow and bitmap are both hidden RAM
        sta $01
        lda top
        sta ptr
        sta ral
        lda top+1
        sta ptr+1
        sta rah
        ldx #0
        lda rva
        beq rfrom
        lda gs                  ; nothing changed before min(gs, gs0) - 2
        ldy gs+1
        cmp gs0
        tya
        sbc gs0+1
        bcc +
        lda gs0
        ldy gs0+1
        bne ++
+       lda gs
+       sec
        sbc #2
        sta d1
        tya
        sbc #0
        sta d1+1
-       inx                     ; find the row that contains this place
        cpx #ROWS
        beq +
        lda rah,x
        beq +
        lda d1
        cmp ral,x
        lda d1+1
        sbc rah,x
        bcs -
+       dex                     ; and start one row above it
        beq rfrom
        dex
        beq rfrom
        lda ral,x
        sta ptr
        lda rah,x
        sta ptr+1
rfrom   stx row
        lda #0
        sta stat                ; becomes 1 at end of text
        txa                     ; 64 cells per row
        lsr a
        lsr a
        clc
        adc #>SHADLO
        sta cidx+1
        txa
        and #3
        lsr a
        ror a
        ror a
        sta cidx
        .cerror COLS != 64 || (SHADLO & 255) != 0
rrow    ldx row
        lda #0
        sta col
        ldy stat
        beq +
        ldy rva                 ; below the text: was this row empty before?
        beq rnote
        ldy rah,x
        beq rdone
        bne rnote
+       lda rva
        beq rnew
        lda ptr                 ; behind the cursor and just where it was in the
        cmp ral,x               ; last picture: the rest cannot have changed
        bne rnew
        lda ptr+1
        cmp rah,x
        bne rnew
        lda ptr
        cmp ge
        lda ptr+1
        sbc ge+1
        bcc rnew
        lda ptr
        cmp ge0
        lda ptr+1
        sbc ge0+1
        bcs rdone
rnew    lda ptr
        sta ral,x
        lda ptr+1
rnote   sta rah,x
        lda stat
        bne rblank
rchar   lda ptr                 ; cursor here?
        cmp gs
        bne +
        lda ptr+1
        cmp gs+1
        bne +
        lda row
        sta crow
        lda col
        sta ccol
+       jsr fetch
        bcs reof
        cmp #13
        beq rcr
        lda col
        clc
        adc w
        cmp #COLS+1
        bcs rwrap
        lda row
        sta tmp
        ldy col
        jsr putcell
        jsr adv
        lda ptr
        cmp gs
        bne +
        lda ptr+1
        cmp gs+1
        bne +
        lda row
        sta prow
        lda col
        sta pcol
+       lda col
        clc
        adc w
        sta col
        bne rchar
reof    inc stat
        bne rblank
rcr     jsr adv
rwrap   jsr canon
rblank  lda #32                 ; clear the rest of the row
        sta ch
        lda #1
        sta w
-       ldy col
        cpy #COLS
        bcs +
        jsr putcell
        inc col
        bne -
+       clc
        lda cidx
        adc #COLS
        sta cidx
        bcc +
        inc cidx+1
+       inc row
        lda row
        cmp #ROWS
        beq rdone
        jmp rrow
rdone   lda gs
        sta gs0
        lda gs+1
        sta gs0+1
        lda ge
        sta ge0
        lda ge+1
        sta ge0+1
        lda #1
        sta rva
        lda #$36
        sta $01
        rts

; Y = column
putcell lda (cidx),y
        cmp ch
        bne pcdraw
        lda w
        cmp #1
        beq pcsame
        lda cidx                ; compare the trail byte too
        sta sp
        lda cidx+1
        clc
        adc #>(SHADHI-SHADLO)
        sta sp+1
        lda (sp),y
        cmp ch2
        bne pcdraw
pcsame  rts
pcdraw  lda ch
        sta (cidx),y
        ldx w
        dex
        beq pcnar
        iny
        lda #MARK
        sta (cidx),y
        dey
        lda cidx
        sta sp
        lda cidx+1
        clc
        adc #>(SHADHI-SHADLO)
        sta sp+1
        lda ch2
        sta (sp),y
        jsr wide
        ldx #8                  ; masks for 10 pixels
        bne plot
; --- 5x10 character
pcnar   ldx #9
        lda #0
        sta g1+1
-       sta gr,x
        dex
        bpl -
        lda ch
        sec
        sbc #32
        asl a
        sta g1                  ; 2n
        asl a
        rol g1+1
        asl a
        rol g1+1
        clc
        adc g1                  ; 10n
        bcc +
        inc g1+1
        clc
+       adc #<ASCFONT
        sta g1
        lda g1+1
        adc #>ASCFONT
        sta g1+1
        ldy #9
-       lda (g1),y
        sta gl,y
        dey
        bpl -
        ldx #0

; put gl/gr on the bitmap at row, col.  X = 0 half width, 8 full width
plot    stx tmp
        lda col
        and #7
        tax
        ora tmp
        sta tmp                 ; mask set
        lda shenh,x
        beq plshd               ; byte aligned
        sta plsj+2
        lda shent,x
        sta plsj+1
        ldx #9                  ; 9 pixels shifted by up to 7 fit in two bytes
-       lda gl,x
plsj    jmp plsh7               ; enters where the wanted number of shifts is left
plsh7   .for i = 0, i < 7, i += 1
        lsr a
        ror gr,x
        .next
plsend  sta gl,x
        dex
        bpl -
plshd   ldx row                 ; d1 + Y: lines in the upper character row
        ldy col                 ; d2 + Y: the rest
        lda rowlo,x
        clc
        adc colo,y
        sta d1
        lda rowhi,x
        adc cohi,y
        sta d1+1
        lda rowsp,x
        sta cnt2
        sta tmp2
        sec
        lda d1                  ; d2 = d1 + 320 - 8
        sbc #<(-312)
        sta d2
        lda d1+1
        sbc #>(-312)
        sta d2+1
        ldx tmp
        lda mask0,x
        sta mask
        lda #<gl
        jsr plcol
        ldx tmp
        lda mask1,x
        cmp #$ff
        beq pldone
        sta mask
        jsr plnext
        lda #<gr
        jsr plcol
        ldx tmp
        lda mask2,x
        cmp #$ff
        beq pldone
        sta mask
        jsr plnext
        lda #<gx
        jsr plcol
pldone  rts
plnext  lda d1
        clc
        adc #8
        sta d1
        bcc +
        inc d1+1
+       lda d2
        clc
        adc #8
        sta d2
        bcc +
        inc d2+1
+       rts
plcol   sta pl1+1               ; gl, gr and gx share one page
        sta pl2+1
        ldy #0
-       lda (d1),y
        and mask
pl1     ora gl,y
        sta (d1),y
        iny
        cpy cnt2
        bne -
-       lda (d2),y
        and mask
pl2     ora gl,y
        sta (d2),y
        iny
        cpy #10
        bne -
        rts
; bits to keep: 8 columns at half width, then at full width ($ff = done)
mask0   .byte $07,$f8,$c1,$fe,$f0,$83,$fc,$e0,$00,$f8,$c0,$fe,$f0,$80,$fc,$e0
mask1   .byte $ff,$3f,$ff,$0f,$7f,$ff,$1f,$ff,$3f,$01,$0f,$00,$03,$1f,$00,$07
mask2   .byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$7f,$ff,$ff,$ff,$ff
shent   .byte 0, <(plsh7+8), <(plsh7+20), <(plsh7+0), <(plsh7+12), <(plsh7+24), <(plsh7+4), <(plsh7+16)
shenh   .byte 0, >(plsh7+8), >(plsh7+20), >(plsh7+0), >(plsh7+12), >(plsh7+24), >(plsh7+4), >(plsh7+16)
colo    .byte <((range(COLS)*5)&$1f8)
cohi    .byte >((range(COLS)*5)&$1f8)
; d1 is chosen so that index 0 is the first line; rowsp = lines before the next character row
rowlo   .byte <(BITMAP+(range(ROWS)*10/8)*320+(range(ROWS)*10)%8)
rowhi   .byte >(BITMAP+(range(ROWS)*10/8)*320+(range(ROWS)*10)%8)
rowsp   .byte 8-(range(ROWS)*10)%8

; --- compose the syllable ch/ch2 in gl/gr
wide    lda #0
        ldx #11
-       sta gl,x
        sta gr,x
        dex
        bpl -
        lda ch
        cmp #$d4
        bcc +
        lda #51*2               ; symbols and Hanja: no glyphs, show a box
        jmp wone
+       lsr a
        lsr a
        and #$1f
        sta tmp                 ; initial code
        lda ch2
        rol a                   ; medial = low 2 bits of lead, high 3 of trail
        rol a
        rol a
        rol a
        and #7
        sta tmp2
        lda ch
        and #3
        asl a
        asl a
        asl a
        ora tmp2
        tay
        lda ch2
        and #$1f
        tax
        lda T_TI,x
        sta w3                  ; final 1-27, 0 none
        stx w1
        ldx tmp
        lda T_VI,y
        bmi wnov
        sta w2
        lda T_CI,x
        bpl wsyl
        lda w2                  ; medial alone
        clc
        adc #30
        asl a
        bne wone
wnov    lda T_CJ,x              ; initial alone
        bpl +
        ldx w1                  ; final alone
        lda T_TJ,x
+       asl a
wone    tax                     ; one stand-alone glyph
        lda JAMOPTR,x
        sta g1
        lda JAMOPTR+1,x
        sta g1+1
        jmp layer
wsyl    asl a
        sta w1                  ; initial * 2
        ldx w2
        lda w3
        beq wnox
        lda X_FIRST+1,x         ; common syllables that do not split exactly,
        sta tmp2                ; grouped by medial
        lda X_FIRST,x
        tax
-       cpx tmp2
        beq wnoex
        lda X_TRAIL,x
        cmp ch2
        bne +
        lda X_LEAD,x
        cmp ch
        bne +
        lda X_LO,x
        sta g1
        lda X_HI,x
        sta g1+1
        jmp layer
+       inx
        bne -
wnoex   ldx w2
wnox    lda clslo,x             ; shape class from medial and final
        sta g1
        lda clshi,x
        sta g1+1
        ldy w3
        beq +
        lda jrlo,x
        sta g3
        lda jrhi,x
        sta g3+1
+       lda (g1),y
        tax
        lda crlo,x
        sta g2
        lda crhi,x
        sta g2+1
        lda mplo,x
        sta g1
        lda mphi,x
        sta g1+1
        ldy #0
        jsr deref               ; medial
        lda g2
        sta g1
        lda g2+1
        sta g1+1
        ldy w1
        jsr deref               ; initial
        lda w3
        beq wret
        asl a
        tay
        lda g3
        sta g1
        lda g3+1
        sta g1+1                ; final
deref   lda (g1),y              ; g1 = word at g1+Y, then draw it
        tax
        iny
        lda (g1),y
        sta g1+1
        stx g1
layer   ldy #0                  ; OR the shape at g1 into gl/gr
        lda (g1),y
        beq wret
        tax
        and #$0f
        sta tmp
        txa
        lsr a
        lsr a
        lsr a
        lsr a
        cmp #15
        beq lraw
        clc
        adc #<(gl-1)
        sta ly1+1
        sta ly2+1
        adc #gr-gl
        sta ly3+1
        sta ly4+1
        iny
-       lda (g1),y
        tax
        lda T_ROWL,x
ly1     ora gl,y
ly2     sta gl,y
        lda T_ROWR,x
ly3     ora gr,y
ly4     sta gr,y
        iny
        dec tmp
        bne -
wret    rts
lraw    iny
        lda (g1),y
        tax
-       iny
        lda (g1),y
        ora gl,x
        sta gl,x
        iny
        lda (g1),y
        ora gr,x
        sta gr,x
        inx
        dec tmp
        bne -
        rts
clslo   .byte <(T_CLASS+28*range(21))
clshi   .byte >(T_CLASS+28*range(21))
crlo    .byte <(CHOPTR+38*range(84))
crhi    .byte >(CHOPTR+38*range(84))
mplo    .byte <(MEDPTR+2*range(84))
mphi    .byte >(MEDPTR+2*range(84))
jrlo    .byte <(JONGPTR-2+54*range(21))
jrhi    .byte >(JONGPTR-2+54*range(21))

; scroll the bitmap by one text row (10 lines).  Shadow and bitmap are hidden RAM.
blitup  inc blits
        ldx #0                  ; the row list moves too
-       lda ral+1,x
        sta ral,x
        lda rah+1,x
        sta rah,x
        inx
        cpx #ROWS-1
        bne -
        lda #0
        sta rah+ROWS-1
        lda #$34
        sta $01
        ldx #0                  ; unrolled for speed: 9.7 cycles per byte
-       .for r = 0, r < 22, r += 1
        .for h = 0, h < 2, h += 1
        .for i = 0, i < 8, i += 1
        lda BITMAP+(r+1)*320+h*160+[2,3,4,5,6,7,320,321][i],x
        sta BITMAP+r*320+h*160+i,x
        .next
        .next
        .next
        .for h = 0, h < 2, h += 1
        .for i = 0, i < 4, i += 1
        lda BITMAP+23*320+h*160+2+i,x
        sta BITMAP+22*320+h*160+i,x
        .next
        .next
        txa
        clc
        adc #8
        cmp #160
        beq +
        tax
        jmp -
+
        .for r = 0, r < 6, r += 1
        ldx #0
-       lda SHADLO+COLS+r*192,x
        sta SHADLO+r*192,x
        lda SHADHI+COLS+r*192,x
        sta SHADHI+r*192,x
        inx
        cpx #192
        bne -
        .next
        lda #$36
        sta $01
        rts
blitdn  inc blits
        ldx #ROWS-1
-       lda ral-1,x
        sta ral,x
        lda rah-1,x
        sta rah,x
        dex
        bne -
        lda #$34
        sta $01
        ldx #23
-       jsr blset
        sec
        lda d1                  ; lines 0-1 <- two rows up, lines 6-7
        sbc #<634
        sta g1
        lda d1+1
        sbc #>634
        sta g1+1
        sec                     ; lines 2-7 <- row above, lines 0-5
        lda d1
        sbc #<322
        sta g2
        lda d1+1
        sbc #>322
        sta g2+1
        cpx #1
        bne +
        lda d1                  ; the first text row keeps its lines
        sta g1
        lda d1+1
        sta g1+1
+       jsr bldhalf
        jsr bladd
        jsr bldhalf
        dex
        bne -
        ldx #23                 ; the two spare lines below the text stay blank
        jsr blset
        ldx #1
-       ldy #6
-       lda #0
        sta (d1),y
        iny
        sta (d1),y
        tya
        clc
        adc #7
        tay
        cpy #166
        bne -
        jsr bladd
        dex
        bpl --
        .for r = 5, r >= 0, r -= 1
        ldx #192
-       lda SHADLO-1+r*192,x
        sta SHADLO-1+COLS+r*192,x
        lda SHADHI-1+r*192,x
        sta SHADHI-1+COLS+r*192,x
        dex
        bne -
        .next
        lda #$36
        sta $01
        rts
blset   lda bllo,x
        sta d1
        lda blhi,x
        sta d1+1
        rts
bladd   clc
        .for zp in d1, g1, g2
        lda zp
        adc #160
        sta zp
        bcc +
        inc zp+1
        clc
+
        .next
        rts
bldhalf ldy #0
-       .for i = 0, i < 8, i += 1
        .if i < 2
        lda (g1),y
        .else
        lda (g2),y
        .endif
        sta (d1),y
        iny
        .next
        cpy #160
        bne -
        rts
bllo    .byte <(BITMAP+320*range(24))
blhi    .byte >(BITMAP+320*range(24))

; bar at the insertion point, or underline below the open syllable
cursor  lda ctc
        beq +
        ldx prow
        ldy pcol
        lda #(SPRDAT-$c000)/64+1
        bne ++
+       ldx crow
        ldy ccol
        lda #(SPRDAT-$c000)/64
+       sta SPRPTR
        lda rowy,x
        sta $d001
        lda sprlo,y
        sta $d000
        lda sprhi,y
        sta $d010
        lda #0
        sta blink
        lda #1
        sta sprcol
        rts

rowy    .byte 50+10*range(ROWS)
sprlo   .byte <(24+5*range(COLS)), <342     ; the last one stays inside the border
sprhi   .byte >(24+5*range(COLS)), >342

; ------------------------------------------------------------ status line
setmsg  sta msg
        stx msg+1
        jmp status
clrmsg  sta key
        lda msg+1
        beq +
        lda #0
        sta msg+1
        jsr status
+       lda key
        rts

puts    sta sp                  ; append string A/X to stbuf at stx
        stx sp+1
        ldy #0
-       lda (sp),y
        beq +
        jsr putch
        iny
        bne -
+       rts
putch   ldx stx_
        cpx #STCOLS
        bcs +
        sta stbuf,x
        inc stx_
+       rts

stclr   ldx #STCOLS-1
        lda #32
-       sta stbuf,x
        dex
        bpl -
        inx
        stx stx_
        rts

status  jsr stclr
        lda msg+1
        beq stnorm
        tax
        lda msg
        jsr puts
        lda msg                 ; error text gets its number appended
        cmp #<s_err
        bne +
        lda msg+1
        cmp #>s_err
        bne +
        lda err
        jsr putdec
+       jmp stdraw
stnorm  bit mode
        bpl +
        lda #<m_han
        ldx #>m_han
        bit layout
        bpl ++
        lda #<m_han2
        ldx #>m_han2
        bne ++
+       lda #<m_eng
        ldx #>m_eng
        ldy engset
        beq +
        lda #<m_eng2
        ldx #>m_eng2
+       jsr puts
        lda #9
        sta stx_
        lda #<fname
        ldx #>fname
        ldy fname
        bne +
        lda #<s_noname
        ldx #>s_noname
+       jsr puts
        lda #27
        sta stx_
        lda #<s_joh
        ldx #>s_joh
        ldy kcode
        beq +
        lda #<s_wan
        ldx #>s_wan
+       jsr puts
        lda #33
        sta stx_
        lda #<s_help
        ldx #>s_help
        jsr puts
stdraw  lda #<(BITMAP+24*320)
        sta d1
        lda #>(BITMAP+24*320)
        sta d1+1
        ldx #0
-       lda #0
        sta g1+1
        lda stbuf,x
        sec
        sbc #32
        asl a
        rol g1+1
        asl a
        rol g1+1
        asl a
        rol g1+1
        clc
        adc #<FONT8
        sta g1
        lda g1+1
        adc #>FONT8
        sta g1+1
        ldy #7
-       lda (g1),y
        sta (d1),y
        dey
        bpl -
        clc
        lda d1
        adc #8
        sta d1
        bcc +
        inc d1+1
+       inx
        cpx #STCOLS
        bne --
        rts

putdec  ldy #48
-       cmp #10
        bcc +
        sbc #10
        iny
        bne -
+       pha
        tya
        jsr putch
        pla
        ora #48
        jmp putch

; ask A/X, C=0 for yes
yesno   jsr setmsg
        lda #0
        sta sprcol
-       jsr rawkey
        cmp #25                 ; Y
        beq +
        cmp #39                 ; N
        beq ynno
        cmp #63                 ; RUN/STOP
        bne -
ynno    jsr clrmsg
        sec
        rts
+       jsr clrmsg
        clc
        rts

rawkey  ldy qt                  ; A = matrix code
        cpy qh
        beq rawkey
        lda modq,y
        sta mods
        lda keyq,y
        pha
        iny
        tya
        and #15
        sta qt
        pla
        rts

; file name prompt A/X -> inbuf/inlen, C=1 if cancelled
askname sta target
        stx target+1
        lda #0
        sta sprcol
        ldx #0
-       lda fname,x             ; start from the current name
        sta inbuf,x
        beq +
        inx
        bne -
+       stx inlen
andraw  jsr stclr
        lda target
        ldx target+1
        jsr puts
        lda #<inbuf
        ldx #>inbuf
        jsr puts
        lda #$5f
        jsr putch
        jsr stdraw
ankey   jsr rawkey
        cmp #63
        beq ancan
        cmp #1
        beq anok
        cmp #0
        bne +
        ldx inlen
        beq ankey
        dex
        stx inlen
        lda #0
        sta inbuf,x
        beq andraw
+       ldy mods                ; letters, digits, space, . and - only
        cpy #0
        bne ankey
        tax
        lda K_PC,x
        cmp #32
        beq anadd
        cmp #"-"
        beq anadd
        cmp #"."
        beq anadd
        cmp #"0"
        bcc ankey
        cmp #"9"+1
        bcc anadd
        cmp #97
        bcc ankey
        cmp #97+26
        bcs ankey
        sbc #31                 ; shown as capitals = unshifted PETSCII
anadd   ldx inlen
        cpx #16
        bcs ankey
        sta inbuf,x
        inx
        stx inlen
        lda #0
        sta inbuf,x
        jmp andraw
anok    lda inlen
        beq ancan
        clc
        rts
ancan   lda #<s_cancel
        ldx #>s_cancel
        jsr setmsg
        sec
        rts

; ------------------------------------------------------------ help
help    lda #0
        sta sprcol
        ldx #11                 ; borrow the renderer: point it at the help text
-       lda gs,x
        sta savep,x
        lda helpp,x
        sta gs,x
        dex
        bpl -
        lda #0
        sta rva
        jsr render
        lda #<s_anykey
        ldx #>s_anykey
        jsr setmsg
        jsr rawkey
        ldx #11
-       lda savep,x
        sta gs,x
        dex
        bpl -
        lda #0
        sta rva
        jmp clrmsg
helpp   .word HELPEND,HELPEND,HELPTX,HELPTX,HELPEND,0

; ------------------------------------------------------------ files
c_new   jsr losecheck
        bcs +
        jsr newdoc
        jmp status
+       rts
losecheck
        lda dirty
        beq +
        lda #<q_lose
        ldx #>q_lose
        jmp yesno
+       clc
        rts

; build "prefix" + name in cmdbuf.  cbstart, cbstr, cbname, cbch
cbstr   sta sp                  ; append zero-terminated A/X
        stx sp+1
        ldy #0
-       lda (sp),y
        beq +
        jsr cbch
        iny
        bne -
+       rts
cbch    ldx cblen
        sta cmdbuf,x
        inc cblen
        rts
cbstart ldy #0
        sty cblen
        jmp cbstr

setname lda cblen
        ldx #<cmdbuf
        ldy #>cmdbuf
        jmp SETNAM

; open the command channel; C=1 and message if no drive answers
opencmd jsr irqoff
        lda #$ff
        sta $91
        lda #0
        sta sprcol
        sta $90
        jsr SETNAM
        lda #15
        ldx dev
        tay
        jsr SETLFS
        jsr OPEN
        bcs nodev
        ldx #15                 ; talk to it: this is what really fails
        jsr CHKIN
        bcs nodev
        jsr drain
        lda $90
        bmi nodev
        clc
        rts
nodev   jsr closeall
        lda #<s_nodev
        ldx #>s_nodev
        jsr setmsg
        sec
        rts

drain   lda #0                  ; a stale EOF flag would make CHRIN return CR
        sta $90
        jsr CHRIN               ; "nn, text" -> err
        and #15
        sta err
        asl a
        asl a
        adc err
        asl a
        sta err
        jsr CHRIN
        and #15
        clc
        adc err
        sta err
-       lda $90
        bne +
        jsr CHRIN
        cmp #13
        bne -
+       jsr CLRCHN
        lda err
        rts
readerr ldx #15
        jsr CHKIN
        jmp drain

; send cmdbuf as a disk command, return drive status in A.
; Reopening channel 15 with the command as its name works on every drive and
; emulated device.  No data file may be open here (CLOSE 15 closes them all).
sendcmd lda #15
        jsr CLOSE
        jsr setname
        lda #15
        ldx dev
        tay
        jsr SETLFS
        jsr OPEN
        jmp readerr

openfile                        ; cmdbuf on channel A -> drive status in A
        pha
        jsr setname
        pla
        tay
        lda #2
        ldx dev
        jsr SETLFS
        jsr OPEN
        jmp readerr
closef  jsr CLRCHN
        lda #2
        jmp CLOSE
closeall
        jsr closef
        lda #15
        jsr CLOSE
irqon   lda #$81
        sta $dc0d
        rts
; The serial bus is timing critical and nothing here needs the keyboard,
; so the CIA interrupt stays masked while the drive is in use.
irqoff  lda #$7f
        sta $dc0d
        rts

diskerr pha                     ; A = drive error number
        jsr closeall
        pla
        sta err
        cmp #62
        bne +
        lda #<s_nofile
        ldx #>s_nofile
        jmp setmsg
+       lda #<s_err
        ldx #>s_err
        jmp setmsg

c_load  jsr losecheck
        bcs ldrts
        lda #<q_open
        ldx #>q_open
        jsr askname
        bcs ldrts
ldname  lda #<s_read
        ldx #>s_read
        jsr setmsg
        jsr opencmd
        bcs ldrts
        lda #<inbuf
        ldx #>inbuf
        jsr cbstart
        lda #2
        jsr openfile
        cmp #20
        bcs diskerr
        jsr newdoc              ; only now give up the old text
        ldx #2
        jsr CHKIN
        lda #0
        sta lastcr
        sta $90
ldloop  jsr CHRIN
        ldx $90
        stx stat
        jsr ldbyte
        bcs ldfull
        lda stat
        beq ldloop
        and #$bf
        bne ldbad
        lda #<s_loaded
        ldx #>s_loaded
        bne ldend
ldbad   jsr decode
        jsr closef
        jsr readerr
        jsr diskerr
        jmp ldpos
ldfull  lda #0
        sta stat
        lda #<s_full
        ldx #>s_full
ldend   sta msg
        stx msg+1
        jsr decode
        jsr closeall
        lda stat                ; a truncated text gets no name, so it cannot
        beq ldpos               ; silently replace the complete file
        jsr setfn
ldpos   jsr c_top
        lda #0
        sta dirty
        jsr status
ldrts   rts

; store one byte from the file: CR LF -> CR, TAB -> space, no other controls
ldbyte  cmp #127
        beq ldskip
        cmp #32
        bcs ldput
        cmp #9
        bne +
        lda #32
        bne ldput
+       cmp #10
        beq ldlf
        cmp #13
        bne ldskip
        sta lastcr
        jmp insraw
ldlf    lda lastcr              ; lone LF counts as a line end
        bne ldskip
        lda #13
ldput   ldx #0
        stx lastcr
insraw  pha
        jsr room
        pla
        bcs +
        ldy #0
        sta (gs),y
        inc gs
        bne +
        inc gs+1
        clc
+       rts
ldskip  lda #0
        sta lastcr
        clc
        rts

; ---- the loaded bytes buf..gs become johab in place.  The file is taken as
; wansung if every pair is a KS X 1001 pair; if both codes fit (a handful of
; characters) the current F6 setting decides.
decode  lda #$34                ; KS tables visible; the drive is idle, CIA masked
        sta $01
        lda #0
        sta n0                  ; pairs seen
        sta stx_                ; bit 0: not wansung, bit 1: not johab
        jsr dcfirst
-       jsr dcget
        bcs dcknow
        bcc dcpair              ; (always)
dcnext  jsr adv
        jmp -
dcpair  lda w
        cmp #2
        bne dcnext
        inc n0
        bne +
        dec n0                  ; saturate
+       lda ch                  ; wansung?
        cmp #$a1
        bcc dcnw
        lda ch2
        cmp #$a1
        bcc dcnw
        jsr e2j
        bcc +
dcnw    lda stx_
        ora #1
        sta stx_
+       lda ch                  ; johab?
        cmp #$84
        bcc dcnj
        cmp #$d4
        bcs +                   ; symbols: no opinion
        jsr jsplit
        jsr jmake               ; a real one survives taking apart and rebuilding
        lda o1
        cmp ch
        bne dcnj
        lda o2
        cmp ch2
        beq +
dcnj    lda stx_
        ora #2
        sta stx_
+       jmp dcnext
dcknow  lda n0
        beq dcgo                ; plain ASCII: keep the setting
        ldx #0
        lda stx_
        lsr a
        bcs +                   ; not wansung
        inx
        lsr a
        bcs +                   ; wansung only
        ldx kcode               ; both
+       stx kcode
; convert, reading at ptr and writing at target
dcgo    jsr dcfirst
        lda ptr
        sta target
        lda ptr+1
        sta target+1
dcloop  jsr dcget
        bcs dcend
        lda ch
        ldx w
        dex
        bne +
        cmp #$80
        bcc dcone
        lda #"?"                ; half a pair
dcone   ldy #0
        sta (target),y
        iny
        bne dcadv               ; (always)
+       lda kcode
        beq dcjoh
        jsr dcfill
        bcc dctwo
        jsr e2j
        bcc dctwo
dcbad   lda #"?"
        ldy ch2
        bmi dcone
        ldy #1                  ; the second byte is ordinary text
        sty w
        bne dcone
dcjoh   lda ch
        cmp #$84
        bcc dcbad
        lda ch2
        cmp #$31
        bcc dcbad
        sta o2
        lda ch
        sta o1
dctwo   ldy #0
        lda o1
        sta (target),y
        iny
        lda o2
        sta (target),y
        iny
dcadv   tya
        clc
        adc target
        sta target
        bcc +
        inc target+1
+       jsr adv
        jmp dcloop
dcend   lda target
        sta gs
        lda target+1
        sta gs+1
        lda #$36
        sta $01
        rts
dcfirst lda buf
        sta ptr
        lda buf+1
        sta ptr+1
        rts
; ch, ch2, w at ptr; C=1 at gs.  A high byte without a partner has w=1
dcget   lda ptr
        cmp gs
        bne +
        lda ptr+1
        cmp gs+1
        bne +
        sec
        rts
+       ldy #0
        lda (ptr),y
        sta ch
        ldx #1
        stx w
        asl a
        bcc dcg1
        iny
        lda (ptr),y
        sta ch2
        lda ptr                 ; last byte of the text?
        clc
        adc #1
        tax
        lda ptr+1
        adc #0
        cmp gs+1
        bne +
        cpx gs
        beq dcg1
+       lda ch2
        cmp #$31
        bcc dcg1
        inc w
dcg1    clc
        rts

; a4 d4 + three pairs = a syllable outside the 2350 ones.  C=0: o1/o2, w=8
dcfill  lda ch
        cmp #$a4
        bne dfno
        lda ch2
        cmp #$d4
        bne dfno
        lda gs                  ; eight bytes left?
        sec
        sbc ptr
        tax
        lda gs+1
        sbc ptr+1
        bne +
        cpx #8
        bcc dfno
+       ldy #2
        lda (ptr),y
        ldy #4
        and (ptr),y
        ldy #6
        and (ptr),y
        cmp #$a4
        bne dfno
        ldy #3
        lda (ptr),y
        sec
        sbc #$a1
        cmp #30
        bcs dfno
        tax
        lda T_J2C,x
        bmi dfno
        sta ci
        ldy #5
        lda (ptr),y
        sec
        sbc #$a1+30
        cmp #21
        bcs dfno
        sta vi
        ldy #7
        lda (ptr),y
        ldx #0
        cmp #$d4
        beq +
        sec
        sbc #$a1
        cmp #30
        bcs dfno
        tax
        lda T_J2T,x
        beq dfno
        tax
+       stx ti
        lda #8
        sta w
        jmp jmake
dfno    sec
        rts

; ci/vi/ti -> johab o1/o2, C=0.  ci or vi = $ff: missing
jmake   ldx vi
        lda #2
        cpx #$ff
        beq +
        lda T_IV,x
+       sta n1                  ; medial code
        lsr a
        lsr a
        lsr a
        sta o1
        ldx ci
        inx                     ; $ff -> 0 -> 1, else index + 2
        beq +
        inx
        txa
        bne ++
+       lda #1
+       asl a
        asl a
        ora o1
        ora #$80
        sta o1
        ldx ti
        lda n1
        asl a
        asl a
        asl a
        asl a
        asl a
        ora T_IT,x
        sta o2
        clc
        rts

; wansung ch/ch2 -> johab o1/o2.  C=1 if there is no such character
e2j     lda ch2
        cmp #$ff
        beq e2bad
        lda ch
        cmp #$a4
        bne +
        lda ch2
        cmp #$d4
        bcs e2sym
        jmp e2jam
+       cmp #$b0
        bcc e2sym
        cmp #$c9
        bcs e2sym
        sec                     ; rank = (lead-$b0)*94 + trail-$a1
        sbc #$b0
        tax
        lda ch2
        sec
        sbc #$a1
        ldy #0
        sty n1
        cpx #0
        beq +
-       clc
        adc #94
        bcc *+4
        inc n1
        dex
        bne -
+       sta o1
        ldx #18                 ; initial
-       lda o1
        cmp CUML,x
        lda n1
        sbc CUMH,x
        bcs +
        dex
        bpl -
+       stx ci
        lda o1
        sec
        sbc CUML,x
        sta o1
        lda n1
        sbc CUMH,x
        sta n1
        jsr grp                 ; g1 = its row of 21 groups
        ldy #0
-       lda (g1),y              ; medial
        tax
        lda n1
        bne +
        lda o1
        cmp MCNT,x
        bcc e2mask
+       lda o1
        sec
        sbc MCNT,x
        sta o1
        bcs *+4
        dec n1
        iny
        bne -
e2mask  sty vi
        jsr getmsk
        ldy #$ff                ; final = position of set bit number o1
-       iny
        jsr shmsk
        bcc -
        dec o1
        bpl -
        sty ti
        jmp jmake
e2bad   sec
        rts
e2jam   sec                     ; single jamo
        sbc #$a1
        ldx #$ff
        stx ci
        stx vi
        inx
        stx ti
        cmp #30
        bcc +
        sbc #30
        sta vi
        jmp jmake
+       tax
        lda T_J2C,x
        sta ci
        bpl +
        lda T_J2T,x
        sta ti
+       jmp jmake
e2sym   lda ch                  ; symbols a1-ac, Hanja ca-fd: a formula
        ldx #$d9
        ldy #$a1
        cmp #$ad
        bcc +
        cmp #$ca
        bcc e2bad
        cmp #$fe
        bcs e2bad
        ldx #$e0
        ldy #$ca
+       stx o1
        sty n1
        sec
        sbc n1
        lsr a
        php
        clc
        adc o1
        sta o1
        plp
        lda ch2
        bcs +
        sbc #$a1-$31-1          ; C=0 here
        cmp #$7f
        bcc +
        adc #$12-1
+       sta o2
        clc
        rts

grp     lda c21lo,x             ; g1 = MIDX + 21*X
        clc
        adc #<MIDX
        sta g1
        lda c21hi,x
        adc #>MIDX
        sta g1+1
        rts
c21lo   .byte <(21*range(19))
c21hi   .byte >(21*range(19))
getmsk  lda MSK0,x
        sta g2
        lda MSK1,x
        sta g2+1
        lda MSK2,x
        sta g3
        lda MSK3,x
        sta g3+1
        rts
shmsk   lsr g3+1
        ror g3
        ror g2+1
        ror g2
        rts

; johab ch/ch2 -> indices ci, vi ($ff: missing), ti
jsplit  lda ch
        lsr a
        lsr a
        and #$1f
        tax
        lda T_CI,x
        sta ci
        lda ch2
        rol a
        rol a
        rol a
        rol a
        and #7
        sta vi
        lda ch
        and #3
        asl a
        asl a
        asl a
        ora vi
        tax
        lda T_VI,x
        sta vi
        lda ch2
        and #$1f
        tax
        lda T_TI,x
        sta ti
        rts

; johab ch/ch2 -> wansung bytes ebuf, elen
j2e     lda #2
        sta elen
        lda ch
        cmp #$d9
        bcs jesym
        jsr jsplit
        lda ci
        bmi jelone
        lda vi
        bmi jecho
        ldx ci                  ; rank of the syllable
        lda CUML,x
        sta n0
        lda CUMH,x
        sta n1
        jsr grp
        ldy #0
-       lda (g1),y
        tax
        cpy vi
        beq +
        lda n0
        clc
        adc MCNT,x
        sta n0
        bcc *+4
        inc n1
        iny
        bne -
+       jsr getmsk
        ldy ti
-       jsr shmsk
        dey
        bmi +
        bcc -
        inc n0
        bne -
        inc n1
        bne -
+       bcc jefill
        ldx #$b0
-       lda n1
        bne +
        lda n0
        cmp #94
        bcc ++
+       lda n0
        sec
        sbc #94
        sta n0
        bcs *+4
        dec n1
        inx
        bne -
+       clc
        adc #$a1
        stx ebuf
        sta ebuf+1
        rts
jefill  lda #8                  ; not one of the 2350: filler sequence
        sta elen
        lda #$a4
        sta ebuf
        sta ebuf+2
        sta ebuf+4
        sta ebuf+6
        lda #$d4
        sta ebuf+1
        sta ebuf+7
        ldx ci
        jsr cijam
        sta ebuf+3
        lda vi
        clc
        adc #$a1+30
        sta ebuf+5
        ldy ti
        beq +
        jsr tijam
        sta ebuf+7
+       rts
jecho   ldx ci
        jsr cijam
        jmp jejam
jelone  lda vi
        bmi +
        clc
        adc #$a1+30
        bne jejam
+       ldy ti
        beq jebad
        jsr tijam
jejam   sta ebuf+1
        lda #$a4
        sta ebuf
        rts
cijam   lda T_CJ+2,x
        clc
        adc #$a1
        rts
tijam   ldx #29                 ; final index -> jamo row
-       tya
        cmp T_J2T,x
        beq +
        dex
        bpl -
+       txa
        clc
        adc #$a1
        rts
jebad   lda #"?"
        sta ebuf
        lda #1
        sta elen
        rts
jesym   ldx #$a1
        sec
        sbc #$d9
        cmp #6
        bcc +
        ldx #$ca
        sbc #$e0-$d9
        bcc jebad
        cmp #26
        bcs jebad
+       asl a
        stx ebuf
        clc
        adc ebuf
        sta ebuf
        lda ch2
        cmp #$a1
        bcc +
        inc ebuf
        bcs +++
+       cmp #$7f
        bcc +
        sbc #$12
+       clc
        adc #$a1-$31
+       sta ebuf+1
        rts

; ------------------------------------------------------------ directory (F4)
; The list is built as text in the gap: 28 bytes per file, shown by the
; normal renderer.   0 marker  1 name  19 type  23 blocks  27 CR
DREC    = 28
c_dir   lda #0
        sta sprcol
        sta dn
        sta dsel
        sta dfirst
        lda #<s_read
        ldx #>s_read
        jsr setmsg
        jsr opencmd
        bcc +
        rts
+       lda #<c_dol
        ldx #>c_dol
        jsr cbstart
        lda #0
        jsr openfile
        cmp #20
        bcc +
        jmp diskerr
+       ldx #2
        jsr CHKIN
        lda gs
        sta dbase
        sta target
        lda gs+1
        sta dbase+1
        sta target+1
        lda #1
        sta dtitle
        lda #0
        sta $90
        jsr CHRIN               ; load address
        jsr CHRIN
drline  jsr CHRIN               ; link, 0 = end
        sta tmp
        jsr CHRIN
        ora tmp
        beq drend
        lda $90
        bne drend
        lda ge                  ; room for this entry and the last line?
        sec
        sbc target
        tax
        lda ge+1
        sbc target+1
        bne +
        cpx #DREC*2+8
        bcc drend
+       jsr CHRIN
        sta dblk
        jsr CHRIN
        sta dblk+1
        ldy #DREC-1
        lda #13
        sta (target),y
        dey
        lda #32
-       sta (target),y
        dey
        bpl -
        lda #0
        sta dstate
drchar  jsr CHRIN
        cmp #0
        beq dreol
        ldy $90
        bne dreol
        ldx dstate
        beq drq                 ; before the name
        dex
        beq drname
        cmp #32                 ; type
        beq drchar
        ldy dpos
        cpy #22
        bcs drchar
        sta (target),y
        inc dpos
        bne drchar
drq     cmp #$22
        bne drchar
        ldy #1
drpos   sty dpos
        inc dstate
        bne drchar
drname  ldy #19
        cmp #$22
        beq drpos
        cmp #32
        bcc +
        cmp #$7f
        bcc ++
+       lda #"?"                ; also works as a wildcard when loading
+       ldy dpos
        cpy #17
        bcs drchar
        sta (target),y
        inc dpos
        bne drchar
dreol   lda dstate
        beq drline              ; "BLOCKS FREE": dblk is kept for the last line
        lda dtitle
        beq +
        dec dtitle              ; disk name
        bpl drline
+       ldy #23
        jsr putblk
        lda target
        clc
        adc #DREC
        sta target
        bcc +
        inc target+1
+       inc dn
        lda dn
        cmp #200
        bcc drline
drend   jsr closeall
        ldy #0
        lda #32
        sta (target),y
        iny
        jsr putblk              ; free blocks
        ldx #0
-       lda s_free,x
        beq +
        sta (target),y
        inx
        iny
        bne -
+       tya
        clc
        adc target
        sta dend
        lda target+1
        adc #0
        sta dend+1
        ldx #11                 ; borrow the renderer
-       lda gs,x
        sta savep,x
        dex
        bpl -
        lda dend
        sta gs
        sta ge
        sta tend
        lda dend+1
        sta gs+1
        sta ge+1
        sta tend+1
        lda dbase
        sta buf
        lda dbase+1
        sta buf+1
        lda #<s_dir
        ldx #>s_dir
        jsr setmsg
dshow   lda dfirst
        jsr daddr
        lda ptr
        sta top
        lda ptr+1
        sta top+1
        lda #">"
        jsr dmark
        lda #0
        sta rva
        jsr render
dkey    jsr rawkey
        cmp #63                 ; RUN/STOP
        beq dcancel
        cmp #1
        beq dpick
        cmp #7
        bne dkey
        lda mods
        and #1
        bne dup
        ldx dsel
        inx
        cpx dn
        bcs dkey
        jsr dunmark
        inc dsel
        lda dsel                ; keep one line below visible
        sec
        sbc #ROWS-2
        bcc dshow
        cmp dfirst
        bcc dshow
        sta dfirst
        bcs dshow
dup     lda dsel
        beq dkey
        jsr dunmark
        dec dsel
        lda dsel
        cmp dfirst
        bcs dshow
        sta dfirst
        bcc dshow
dcancel jsr drest
        jmp clrmsg
dpick   jsr drest
        jsr clrmsg
        lda dn
        beq dpret
        lda dsel
        jsr daddr
        ldy #19
        lda (ptr),y
        cmp #$53                ; SEQ and USR hold text
        beq +
        cmp #$55
        beq +
        lda #<s_nottx
        ldx #>s_nottx
        jmp setmsg
+       ldy #16                 ; name without trailing blanks
        ldx #0
        stx inlen
        lda #0
        sta inbuf,y
-       lda (ptr),y
        cpx #0
        bne +
        cmp #32
        beq ++
        sty inlen
        inx
+       sta inbuf-1,y
        dey
        bne -
        beq dpgo
+       lda #0
        sta inbuf-1,y
        dey
        bne -
dpgo    jsr losecheck
        bcs dpret
        jmp ldname
dpret   rts

drest   lda #0
        sta rva
        ldx #11
-       lda savep,x
        sta gs,x
        dex
        bpl -
        rts
daddr   tax                     ; ptr = entry A
        lda dbase
        sta ptr
        lda dbase+1
        sta ptr+1
        inx
-       dex
        beq +
        lda ptr
        clc
        adc #DREC
        sta ptr
        bcc -
        inc ptr+1
        bne -
+       rts
dunmark lda #32
dmark   pha
        lda dn
        beq +
        lda dsel
        jsr daddr
        pla
        ldy #0
        sta (ptr),y
        rts
+       pla
        rts
; dblk as four digits at (target),y
putblk  ldx #3
        lda #0
        sta dstate              ; nothing printed yet
-       lda #"0"
        sta tmp
-       lda dblk
        sec
        sbc p10l,x
        pha
        lda dblk+1
        sbc p10h,x
        bcc +
        sta dblk+1
        pla
        sta dblk
        inc tmp
        lda tmp
        cmp #"9"
        bcc -
        pha
+       pla
        lda tmp
        cmp #"0"
        bne +
        cpx #0
        beq +
        lda dstate
        bne +
        lda #32
        bne ++
+       lda tmp
        inc dstate
+       sta (target),y
        iny
        dex
        bpl --
        rts
p10l    .byte <1,<10,<100,<1000
p10h    .byte >1,>10,>100,>1000
c_dol   .null "$"

; ------------------------------------------------------------ leave (C=-Q)
; Bring the machine back to its power-up state, then start HANBASIC from the
; disk; without it this ends in the ordinary BASIC.
c_quit  jsr losecheck
        bcs dpret
        lda #<q_quit
        ldx #>q_quit
        jsr yesno
        bcs dpret
        sei
        lda #0
        sta $d015
        lda #$37
        sta $01
        ldx #$ff
        txs
        lda dev
        sta qtdev+1-QSTUB+qtcode
        jsr $ff84               ; IOINIT
        sei
        jsr $ff87               ; RAMTAS
        jsr $ff8a               ; RESTOR
        jsr $ff81               ; CINT
        ldx #qtend-QSTUB-1
-       lda qtcode,x
        sta QSTUB,x
        dex
        bpl -
        jmp QSTUB
qtcode  .logical $0334
QSTUB   cli
        jsr $e453               ; BASIC vectors
        jsr $e3bf               ; BASIC work area
        lda #$80
        jsr SETMSG
        lda #8
        ldx #<qtname
        ldy #>qtname
        jsr SETNAM
        lda #1
qtdev   ldx #8
        ldy #1
        jsr SETLFS
        lda #0
        jsr $ffd5               ; LOAD to its own address
        bcs +
        jmp HANBOOT
+       jmp ($a000)
qtname  .text $48,$41,$4e,$42,$41,$53,$49,$43   ; HANBASIC
qtend
        .here

setfn   ldx #16
-       lda inbuf,x
        sta fname,x
        dex
        bpl -
        rts

; Save goes to a temporary file first, so the old one survives an error.
c_save  lda #<q_save
        ldx #>q_save
        jsr askname
        bcc +
svrts   rts
+       lda #<s_write
        ldx #>s_write
        jsr setmsg
        jsr opencmd
        bcs svrts
        lda #0
        sta overw
        lda #<inbuf             ; does it exist?
        ldx #>inbuf
        jsr cbstart
        lda #2
        jsr openfile
        pha
        jsr closef
        pla
        cmp #62
        beq svnew
        cmp #20
        bcs sverr
        inc overw
        jsr irqon
        lda #<q_over
        ldx #>q_over
        jsr yesno
        bcc +
        jsr closeall
        lda #<s_cancel
        ldx #>s_cancel
        jmp setmsg
sverr   jmp diskerr
+       jsr irqoff
        lda #<s_write
        ldx #>s_write
        jsr setmsg
svnew   jsr scrtmp
        lda #<c_tmp
        ldx #>c_tmp
        jsr cbstart
        lda #<c_sw
        ldx #>c_sw
        jsr cbstr
        lda #2
        jsr openfile
        cmp #20
        bcs sverr
        lda #0                  ; forget the EOF of the error channel
        sta $90
        ldx #2
        jsr CHKOUT
        lda buf
        sta ptr
        lda buf+1
        sta ptr+1
svloop  jsr fetch
        bcs svdone
        lda w
        cmp #2
        bne svone
        lda kcode
        beq svone
        lda #$34                ; wansung: first byte here, the rest below
        sta $01
        jsr j2e
        lda #$36
        sta $01
        lda ebuf
        jsr CHROUT
        lda elen
        cmp #1
        beq svadv
        bne svpair
svone   lda ch
        jsr CHROUT
svpair
        lda ch
        cmp #13
        bne +
        lda #10
        jsr CHROUT
+       lda w
        cmp #2
        bne svadv
        lda kcode
        bne +
        lda ch2
        jsr CHROUT
        jmp svadv
+       ldx #1
svcode  stx cnt
        lda ebuf,x
        jsr CHROUT
        ldx cnt
        inx
        cpx elen
        bcc svcode
svadv   jsr adv
        lda $90
        beq svloop
svdone  jsr closef
        jsr readerr
        cmp #20
        bcs svfail
        lda overw
        beq +
        lda #<c_scr
        ldx #>c_scr
        jsr cbstart
        lda #<inbuf
        ldx #>inbuf
        jsr cbstr
        jsr sendcmd
        cmp #20
        bcs svfail
+       lda #<c_ren
        ldx #>c_ren
        jsr cbstart
        lda #<inbuf
        ldx #>inbuf
        jsr cbstr
        lda #<c_eqt
        ldx #>c_eqt
        jsr cbstr
        jsr sendcmd
        cmp #20
        bcs sverr2
        jsr closeall
        jsr setfn
        lda #0
        sta dirty
        lda #<s_saved
        ldx #>s_saved
        jmp setmsg
svfail  pha                     ; e.g. disk full: drop the temporary file
        jsr scrtmp
        pla
sverr2  jmp diskerr
scrtmp  lda #<c_scr
        ldx #>c_scr
        jsr cbstart
        lda #<c_tmp
        ldx #>c_tmp
        jsr cbstr
        jmp sendcmd

c_tmp   .null $48,$36,$34,$2e,$54,$4d,$50       ; H64.TMP
c_sw    .null $2c,$53,$2c,$57                   ; ,S,W
c_scr   .null $53,$30,$3a                       ; S0:
c_ren   .null $52,$30,$3a                       ; R0:
c_eqt   .null $3d,$48,$36,$34,$2e,$54,$4d,$50   ; =H64.TMP

; ------------------------------------------------------------ data
        .include "gen.inc"
ASCFONT .binary "ascii.bin"
FONT8   .binary "font8.bin"
HFONT   .binary "hfont.bin"

KSLOAD  .logical $d000          ; copied below the I/O area at startup
        .include "ks.inc"
        .cerror * > $d600, "ks tables too long"
        .here

; the variables and the text reuse the space of the tables above
*       = KSLOAD

; ---- variables (not in the file)
keyq    .fill 16
modq    .fill 16
        .align 64               ; the three columns of a cell, in one page
        .byte ?                 ; gl-1 must stay in the page too
gl      .fill 12
gr      .fill 12
gx      .fill 12
mask    .byte ?
cnt2    .byte ?
w1      .byte ?
w2      .byte ?
w3      .byte ?
u_ctc   .fill 8
u_cho   .fill 8
u_jung  .fill 8
u_jong  .fill 8
savep   .fill 12
stbuf   .fill STCOLS
stx_    .byte ?
fname   .fill 17
inbuf   .fill 17
inlen   .byte ?
cmdbuf  .fill 48
cblen   .byte ?
lastcr  .byte ?
o1      .byte ?
o2      .byte ?
ebuf    .fill 8
overw   .byte ?
dn      .byte ?                 ; directory: entries, selected, first shown
dsel    .byte ?
dfirst  .byte ?
dbase   .word ?
dend    .word ?
dblk    .word ?
dtitle  .byte ?
dstate  .byte ?
dpos    .byte ?
rva     .byte ?                 ; row list valid?
ral     .fill ROWS+1            ; start of each row in the last picture, 0 = empty
rah     .fill ROWS+1
gs0     .word ?                 ; the gap at that time
ge0     .word ?
otop    .word ?
blits   .byte ?
ecnt    .byte ?
ebase   .word ?
TEXT
        .cerror TEXT-keyq > 384, "startup does not clear all variables"
