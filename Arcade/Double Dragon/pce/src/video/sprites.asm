; Video, hand written - sprites

; kq = start of the table that is being written
sat_home:
        lda #<VR_SATB
        sta z:kq
        lda sat_hi
        sta z:kq+1
        jmp vram_at
; Called before a new picture is written
sat_swap:                       ; two sprite tables: the other one may still be waiting for the vertical blank
        lda sat_hi
        eor #>VR_SATB ^ >VR_SATB2; $08 or $7F
        sta sat_hi
        lda sat_old             ; their lengths change places as well
        ldx sat_old2
        sta sat_old2
        stx sat_old
        rts
; When another page begins
spr_reset:                      ; no sprites, empty cache
        lda #>VR_SATB2
        jsr @zero               ; fill with 0: y = 0 is above the picture
        lda #>VR_SATB
        jsr @zero
        ldx #31
        lda #$FF                ; all entries free
@e:     sta ent_hi,x
        dex
        bpl @e
; all blocks into one chain
        ldx #0
@b:     txa                     ; block X points to X + 1
        inc a
        sta blk_nx,x            ; link
        tax
        cpx #NBLK               ; all blocks linked
        bne @b
        lda #$FF
        sta blk_nx+NBLK-1       ; end of the chain
        stz blk_fr
        lda #NBLK
        sta blk_nf
        stz sat_n               ; nothing drawn
        stz sat_old
        stz sat_old2
        stz sat_base
        rts
@zero:  sta sat_hi
        jsr sat_home
        ldx #0                  ; 256 words
@z:     st1 #0
        st2 #0
        dex
        bne @z
        rts

; Replaces b1:411E and the whole sprite CPU. Input: draw_list, the addresses of the objects to show.
; Order in the table = priority: texts, then objects from the nearest to the farthest
draw_list_send:                 ; objects of the draw list -> sprite table
        io_on                   ; the game sees RAM here
        jsr sat_swap            ; the table shown now stays untouched
        lda #2                  ; two of the 14 pairs of rows per picture: a change shows after 7 pictures at most
        jsr txt_scan
        lda txt_max
        sta txt_end
        sta txt_tail
        jsr txt_sat
        inc sprtick             ; clock of the cache
        stz dl_n
        lda draw_list_n+R       ; 2 bytes per object
        jeq @end
        lsr a
        sta dl_n
        sta dl_i                ; number of objects
        clx                     ; the sprite CPU sorts by y, largest first, equal ones keep their order: insertion sort
@ins:   phx                     ; X = object; object to be put in
        txa
        asl a
        tay
        lda draw_list+R,y       ; its address, high byte first
        ora #>R
        sta z:kp+1
        lda draw_list+R+1,y
        sta z:kp
        ldy #7                  ; depth y, low byte
        lda (kp),y
        sta z:kt
        dey                     ; high byte
        lda (kp),y
        sta z:kt+1
@cmp:   dex                     ; compare with those before
        bmi @here
        lda sort_lo,x         ; earlier one smaller ?; earlier y - this y
        cmp z:kt
        lda sort_hi,x
        sbc z:kt+1
        bcs @here               ; the earlier one is as far away or farther: here
        lda sort_lo,x         ; move it up; else move it up by one
        sta sort_lo+1,x         ; depth, low byte
        lda sort_hi,x
        sta sort_hi+1,x         ; depth, high byte
        lda sort_pl,x
        sta sort_pl+1,x         ; address of the object, low byte
        lda sort_ph,x
        sta sort_ph+1,x         ; address, high byte
        bra @cmp                ; compare with the next one before
@here:  inx                     ; the free place
        lda z:kt                ; put in: depth
        sta sort_lo,x
        lda z:kt+1
        sta sort_hi,x
        lda z:kp                ; and address
        sta sort_pl,x
        lda z:kp+1
        sta sort_ph,x
        plx                     ; position in draw_list
        inx                     ; next object
        cpx dl_i
        bne @ins
@obj:   dec dl_i                ; the nearest one first: PC Engine sprites are drawn over the later ones; from the end of the list
        ldx dl_i
        lda sort_pl,x
        sta z:kp
        lda sort_ph,x
        sta z:kp+1
        jsr one_object          ; its sprites into the table
        lda dl_i
        bne @obj
@end:   lda sat_n               ; hide what is left of the last list; the table before in this place was longer
        cmp sat_old
        bcs @ok
        jsr sat_at
        ldx sat_n
@h:     st1 #0                  ; y = 0
        st2 #0
        st2 #0                  ; x and the rest
        st2 #0
        st2 #0
        inx
        cpx sat_old
        bne @h
@ok:    lda sat_n
        sta sat_old
        sta sat_base            ; where texts of a waiting page may follow
        lda #1
        sta sub_done+R          ; the game waits for this mark of the sprite CPU
        stz draw_list_n+R       ; list is used up
        jmp io_restore
sat_at: sta z:kq                ; VRAM address of sprite A; 4 words each
        cla
        asl z:kq
        asl z:kq
        clc
        adc sat_hi
        sta z:kq+1
        jmp vram_at

; The first half finds out which pictures and colours are used, step by step as in the arcade. kt = type (b7 = colours of player 2), kt+1 = pose
; one object of the game (kp): type, pose and place as in b1:411E
one_object:
        ldy #1
        lda (kp),y
        sta z:kt                ; type
        iny
        lda (kp),y
        sta z:kt+1              ; pose
        ldy #$2D                ; +$2D: partner in a hold
        lda (kp),y
        ora #>R
        sta z:kq+1
        iny
        lda (kp),y
        sta z:kq                ; partner
        ldy #$16                ; +$16: b2 = the pair is one picture
        lda (kp),y
        and #6
        sta z:kk
        beq @own
        ldy #1                  ; type of the partner: its pictures show both
        lda (kq),y
        sta z:kt
        lda z:kk
        and #2                  ; b1: pose of the partner as well, never set in the game
        beq @own
        iny
        lda (kq),y
        sta z:kt+1
@own:   ldy #$1B                ; state
        lda (kp),y
        and #$3F
        cmp #6                  ; holds somebody
        beq @hold
        cmp #$0A                ; is held
        beq @hold
        cmp #8                  ; attack during a hold
        beq @hold
        cmp #7                  ; attack: only types 4-7 appear with a partner
        bne @self
        ldy #1
        lda (kp),y
        cmp #4
        bcc @self
        cmp #8
        bcs @self
@hold:  ldy #1                  ; which of the two is a player
        lda (kp),y
        cmp #2
        bcs @part               ; the object is an enemy
        lda z:kk
        beq @self               ; a player without a hold
        lda (kp),y
        bra @t0
@part:  lda (kq),y              ; type of the partner
        beq :+                  ; player 1: normal colours
        smb7 kt                 ; player 2
:       ldy #1                  ; X = partner now
        lda (kq),y
        cmp #2
        bcs @place
        ldy #$2D                ; partner of the partner
        lda (kq),y
        ora #>R                 ; pointers of the game are arcade addresses: + $2000
        sta z:kr+1              ; kr = partner of the partner
        iny
        lda (kq),y
        sta z:kr
        ldy #1                  ; its type
        lda (kr),y
        cmp #2                  ; two players: plain colours
        bcs @place
        rmb7 kt
        bra @place
@t0:    beq @self               ; player 1
        smb7 kt
@self:  ldy #1                  ; two players, or a player alone
        lda (kp),y
        cmp #2
        bcs @place
        lda (kq),y
        cmp #2
        bcs @place
        rmb7 kt                 ; plain colours
@place: ldy #5                  ; xb = x - cam_x + 16; now the place on the screen
        sec                     ; 16 bit subtraction: position - camera
        lda (kp),y
        sbc cam_x+R+1           ; low byte
        sta xb                  ; keep it, the offset comes next
        dey
        lda (kp),y
        sbc cam_x+R             ; high byte with the borrow
        sta xb+1
        clc                     ; now the fixed offset
        lda xb
        adc #16                 ; 32 = left edge for the VDC, less the 16 dots that are not shown and the centre of the object
        sta xb
        bcc :+
        inc xb+1
:       ldy #7                  ; yb = 287 - (y + z - cam_y); on the arcade y and z count upwards
        clc                     ; y + z
        lda (kp),y              ; y, low byte
        ldy #9
        adc (kp),y              ; z, low byte
        sta yb
        ldy #6
        lda (kp),y              ; y, high byte
        ldy #8
        adc (kp),y              ; z, high byte with the carry
        sta yb+1
        sec                     ; now less the camera
        lda yb                  ; less the camera
        sbc cam_y+R+1
        sta yb
        lda yb+1
        sbc cam_y+R
        sta yb+1
        sec
        lda #<287               ; line = 287 - height
        sbc yb
        sta yb
        lda #>287
        sbc yb+1
        sta yb+1
        lda z:kt+1
        and #$80
        sta mirror              ; b7 of the pose = looks to the left
        lda z:kt
        and #$7F
        cmp #36                 ; 36 sets exist
        bcc :+
        rts
:       sta z:ki                ; set
        asl a                   ; three colours of the set
        adc z:ki                ; set * 3
        tax
        cly
@col:   lda setcol,x            ; colour group in the high digit
        lsr a
        lsr a
        lsr a
        lsr a
        cmp #2                  ; groups 0 and 1 are the players
        bcs :+
        bbr7 kt, :+             ; colours of player 2 wanted
        eor #1                  ; exchange them
:       ora #$80                ; b7 = in front of the map
        sta pal3,y
        inx
        iny
        cpy #3
        bne @col
        ldx z:ki                ; number of the pose; first pose of the set + pose
        lda z:kt+1
        and #$7F
        clc
        adc setlo,x             ; low byte
        sta z:ku
        lda sethi,x             ; high byte
        adc #0
        sta z:ku+1
        clc                     ; pose record -> kr, bank in the 6000 window
        adc #>posebk            ; three tables of 1024 bytes: bank, high, low part of the address
        sta z:kr+1
        stz z:kr
        ldy z:ku
        lda (kr),y
        clc
        adc #<POSEBANK          ; bank of the record
        tam #$08                ; $6000
        sec
        lda z:kr+1
        sbc #4                  ; table of the high bytes
        sta z:kr+1
        lda (kr),y
        ora #$60
        tax
        sec
        lda z:kr+1
        sbc #4                  ; table of the low bytes
        sta z:kr+1
        lda (kr),y
        sta z:kr
        stx z:kr+1
; Record: number of blocks, number of sprites, 4 cell numbers per block, then 6 bytes per sprite
        ldy #1
        lda (kr),y
        bne :+
        rts                     ; no picture
:       sta z:kn                ; sprites
        lda (kr)
        sta z:kn+1              ; blocks
        jsr pose_vram           ; patterns into VRAM
        bcc :+
        rts                     ; no room: the object is missing in this picture
:       clc                     ; first sprite record
        lda z:kn+1
        asl a                   ; 8 bytes per block
        asl a
        asl a
        adc #2                  ; behind the two numbers
        adc z:kr
        sta z:kr
        bcc :+
        inc z:kr+1
:       lda sat_n
        jsr sat_at
@spr:   lda sat_n
        cmp #64                 ; the table is full
        jcs @out
        ldy #3                  ; line; signed offset
        lda (kr),y
        clx                     ; extend the sign
        bit #$80
        beq :+
        dex
:       clc
        adc yb                  ; + line of the object
        sta z:kx
        txa
        adc yb+1
        sta z:kx+1
        beq :+
        cmp #1                  ; lines 256 and up
        jne @next
        lda z:kx
        cmp #<(64+224)          ; below the picture
        jcs @next
        bra @vis
:       lda z:kx
        cmp #33                 ; 32 lines high at most: above the picture
        bcc @next
@vis:   ldy #4                  ; offset to the right
        lda mirror
        beq :+
        iny                     ; the one for the mirrored picture
:       lda (kr),y
        clx
        bit #$80
        beq :+
        dex
:       clc
        adc xb                  ; + column of the object
        sta z:ky
        txa                     ; sign of the offset
        adc xb+1
        sta z:ky+1
        beq :+                  ; 0-255: on the screen or left of it
        cmp #1                  ; 256-511
        bne @next               ; 512 and more or negative: not visible
        lda z:ky
        cmp #<(32+240)          ; right of the picture
        bcs @next
        bra @put
:       lda z:ky
        beq @next               ; column 0
@put:   lda z:kx                ; y
        sta a:VDC_LO
        lda z:kx+1
        sta a:VDC_HI
        lda z:ky                ; x
        sta a:VDC_LO
        lda z:ky+1
        sta a:VDC_HI
        lda (kr)                ; block * 8 + cell * 2; place of the pattern in the pose: block, cell
        tay
        lsr a                   ; / 8 = block
        lsr a
        lsr a
        tax
        lda eb,x                ; block in VRAM
        tax
        tya
        and #6                  ; cell * 2
        clc
        adc blklo,x             ; pattern number of the block
        sta a:VDC_LO
        lda blkhi,x
        sta a:VDC_HI
        ldy #2                  ; which of the three palettes
        lda (kr),y
        tax
        lda pal3,x
        sta a:VDC_LO
        dey                     ; size and mirroring
        lda (kr),y
        ldx mirror
        beq :+
        eor #$08                ; b3 = mirrored
:       sta a:VDC_HI
        inc sat_n
@next:  clc                     ; next record
        lda z:kr
        adc #6
        sta z:kr
        bcc :+
        inc z:kr+1
:       dec z:kn                ; number of sprites
        jne @spr
@out:   rts

; pose ku with kn+1 blocks: find it in the cache or load it. eb = blocks. Carry set = no room
; The cache makes it possible to load only new poses: a walk needs a few poses again and again
pose_vram:
        ldx #31                 ; 32 entries
        ldy z:ku+1
        lda z:ku
@f:     cmp ent_lo,x            ; the same number
        beq @m
@fn:    dex
        bpl @f
        bra @load
@m:     tya
        cmp ent_hi,x            ; high byte
        beq @hit
        lda z:ku
        bra @fn
@hit:   lda sprtick             ; in use in this picture
        sta ent_use,x
        ldy ent_blk,x
        clx                     ; list its blocks
@h:     tya                     ; block Y belongs to the pose
        sta eb,x
        lda blk_nx,y            ; next one of the chain
        tay
        inx
        cpx z:kn+1              ; kn + 1 blocks
        bcc @h
        clc                     ; carry clear = pattern is in VRAM
        rts
@load:  ldx #31                 ; free entry, else the one not used for the longest time
@e:     lda ent_hi,x            ; free entry
        bmi @have
        dex
        bpl @e
        jsr evict               ; none: free one
        bcs @fail
@have:  stx z:kk                ; entry
@room:  lda blk_nf              ; enough blocks
        cmp z:kn+1
        bcs @take
        jsr evict
        bcc @room               ; free more
@fail:  sec
        rts
@take:  ldx z:kk                ; fill in the entry
        lda z:ku
        sta ent_lo,x
        lda z:ku+1
        sta ent_hi,x
        lda sprtick
        sta ent_use,x
        lda blk_fr              ; first block of the free chain
        sta ent_blk,x
        clx
        ldy blk_fr
@t:     tya                     ; take kn+1 blocks from the chain
        sta eb,x
        sty z:kj
        lda blk_nx,y
        tay
        inx
        cpx z:kn+1
        bne @t
        sty blk_fr              ; the rest stays free
        ldx z:kj
        lda #$FF                ; end of the own chain
        sta blk_nx,x
        sec                     ; count them
        lda blk_nf
        sbc z:kn+1
        sta blk_nf
        ldy #2                  ; cells; cell numbers begin behind the two numbers
        stz z:ki
@b:     ldx z:ki                ; VRAM address = block * 256 words
        lda eb,x
        tax
        stz z:kq
        txa
        clc
        adc #>VR_SPR
        sta z:kq+1
        lda #4                  ; 4 cells
        sta z:kj
@c:     lda (kr),y              ; number of the cell
        sta z:kt
        iny
        lda (kr),y
        iny
        sta z:kt+1
        cmp #$FF                ; not used
        beq @skip
        phy
        jsr put_cell            ; 64 words
        ply
@skip:  clc
        lda z:kq
        adc #64                 ; next cell
        sta z:kq
        dec z:kj
        bne @c
        inc z:ki
        lda z:ki
        cmp z:kn+1
        bne @b                  ; next block
        clc
        rts
put_cell:                       ; cell kt -> VRAM kq; the ROM has only the rows from the first to the last used one
; A cell is 16 x 16 dots: 4 planes of 16 words. Empty rows above and below are not stored
        jsr vram_at
        lda #<CELLIX            ; table of addresses
        tam #$04
        lda z:kt
        sta z:kp
        lda z:kt+1
        ora #$40
        sta z:kp+1              ; $4000
        lda (kp)                ; address / 8; low byte
        sta ramcopy+1
        lda z:kp+1
        clc
        adc #$0E                ; high bytes $E00 behind
        sta z:kp+1
        lda (kp)
        tax
        lsr a                   ; / 1024 = bank
        lsr a
        clc
        adc #<CELLBANK
        tam #$04
        txa
        and #3
        ora #$08                ; b3 becomes $40
        asl ramcopy+1           ; * 8
        rol a
        asl ramcopy+1
        rol a
        asl ramcopy+1
        rol a
        sta ramcopy+2
        clc                     ; first used row and number of rows
        lda z:kt                ; number of the cell + start of cellhdr
        adc #<cellhdr
        sta z:kp
        lda z:kt+1
        adc #>cellhdr
        sta z:kp+1
        lda (kp)                ; high digit = first used row, low digit = number of rows - 1
        tax
        and #$0F                ; number - 1
        inc a
        sta z:kt                ; rows
        asl a                   ; 2 bytes per row
        sta ramcopy+5
        stz ramcopy+6
        txa
        lsr a
        lsr a
        lsr a
        lsr a
        sta z:kp                ; empty rows above, below; rows above
        eor #$0F                ; 15 - first
        inc a                   ; + 1
        sec
        sbc z:kt                ; - rows = rows below
        sta z:kp+1
        ldy #4                  ; 4 planes
@l:     ldx z:kp
        beq @d
@a:     st1 #0                  ; empty words
        st2 #0
        dex
        bne @a
@d:     jsr ramcopy             ; the stored rows
        ldx z:kp+1
        beq @n
@b:     st1 #0
        st2 #0
        dex
        bne @b
@n:     clc                     ; next plane
        lda ramcopy+1           ; the source goes on by the bytes of one plane
        adc ramcopy+5
        sta ramcopy+1
        bcc :+                  ; no carry
        inc ramcopy+2
:       dey                     ; four planes
        bne @l
        rts
; Pictures whose sprites are shown now or wait to be shown must keep their patterns
evict:                          ; X = freed entry (the oldest that is not on the screen); carry set = none
        ldy #1                  ; age that must be exceeded
        lda z:req               ; the last picture still waits: the one before it is on the screen
        beq :+
        iny                     ; 2 pictures old at least
:       sty z:kj
        ldy #$FF                ; none found yet
        ldx #31
@l:     lda ent_hi,x            ; free already
        bmi @n
        sec                     ; age
        lda sprtick
        sbc ent_use,x
        cmp z:kj
        bcc @n                  ; younger than the best
        beq @n
        sta z:kj                ; the oldest so far
        phx
        ply
@n:     dex
        bpl @l
        cpy #$FF                ; found one
        bne :+
        lda z:kj                ; nothing: try again when the last picture is shown
        cmp #2
        bne @no
        jsr wait_shown
        bra evict
@no:    sec                     ; give up
        rts
:       phy
        lda #$FF
        sta ent_hi,y            ; entry is free
        lda blk_fr              ; the free chain goes behind its blocks
        pha
        lda ent_blk,y
        sta blk_fr
        tax
@c:     inc blk_nf              ; follow the chain and count
        lda blk_nx,x
        bmi @e                  ; last block
        tax
        bra @c
@e:     pla
        sta blk_nx,x            ; append the old free chain
        plx
        clc
        rts
; Pattern number (VRAM address / 32) of each block
blklo:  .repeat NBLK, i
        .byte <((VR_SPR >> 5) + i * 8)
        .endrepeat
blkhi:  .repeat NBLK, i
        .byte >((VR_SPR >> 5) + i * 8)
        .endrepeat

; The arcade shows its text layer over everything. Here a group of 4 x 2 characters becomes one sprite of 32 x 16 per colour.
; 14 pairs of rows x 8 groups = 112 groups; for each a checksum tells whether something has changed
