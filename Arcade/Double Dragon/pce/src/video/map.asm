; Video, hand written - map

; The two uses of the VRAM (font or tile slots) exclude each other
map_mode:                       ; map patterns replace the font
        jsr display_off
        jsr spr_reset
        jsr txt_reset           ; texts are sprites now
        ldx #BG_SLOTS
@s:     stz slot_k-1,x
        dex                     ; all slots empty
        bne @s
        stz font_ok             ; font is gone
        lda #1
        sta vmode               ; 1 = map
        rts
; Called by the game when a section begins
scroll_regs_write:              ; a new place: draw all of it
        io_on
        lda vmode
        cmp #1
        beq :+
        jsr map_mode
        bra @go
:       jsr display_off
@go:    stz novr                ; no changed tiles
        stz win_ok              ; draw all
        jsr clear_bat
        jsr map_scroll
        lda #14                 ; all texts at once
        jsr txt_scan
        jmp io_restore
; Called by the game in every pass. The map may only change when the picture before is on the screen
scroll_regs_request:            ; once per frame: follow the view
        io_on
        jsr wait_shown
        jsr map_scroll
        jmp io_restore

; The VRAM holds 32 x 16 tiles; the window of 18 x 16 tiles moves over it and rows and columns are drawn just before they are seen
map_scroll:
        clc                     ; scroll registers: x = view_x + 8, y = 16 - view_y
        lda view_x+R+1          ; low bytes lie at + 1
        adc #8
        sta bxr
        lda view_x+R
        adc #0
        and #1                  ; 512 dots
        sta bxr+1
        sec
        lda #16
        sbc view_y+R+1
        sta byr                 ; y counts upwards on the arcade
        lda view_x+R            ; window: 18 columns from view_x / 16, 16 rows from view_y / 16
        sta z:kx+1
        lda view_x+R+1
        ldx #4
@d:     lsr z:kx+1              ; / 16
        ror a
        dex
        bne @d
        sta z:kx
        lda view_y+R            ; the same with y
        sta z:ky+1
        lda view_y+R+1
        ldx #4
@e:     lsr z:ky+1
        ror a
        dex
        bne @e                  ; four times
        sta z:ky                ; lowest visible tile row
        lda win_ok              ; nothing drawn yet
        beq @all
        sec                     ; how far has the window moved
        lda z:kx
        sbc win_x
        sta z:kt
        lda z:kx+1
        sbc win_x+1
        beq @right              ; 0 or more to the right
        inc a                   ; less than one to the left
        bne @all
        lda z:kt
        cmp #$FF
        bne @all
        jsr new_x               ; one tile to the left: draw column kx; new position
        jsr drop_left           ; forget changes in the column that comes in
        cla                     ; leftmost column
        jsr map_col
        bra @vert
@right: lda z:kt
        beq @vert               ; not moved
        cmp #1
        bne @all                ; more than one tile: draw all
        jsr new_x
        jsr drop_right
        lda #17                 ; rightmost column
        jsr map_col
@vert:  sec                     ; the same for rows
        lda z:ky
        sbc win_y
        beq @done
        cmp #1                  ; one up
        beq @up
        cmp #$FF                ; one down
        bne @all
        lda z:ky                ; down: the lowest row is new
        sta win_y
        jsr drop_bottom
        cla                     ; lowest row
        jmp map_row
@up:    lda z:ky
        sta win_y
        jsr drop_top
        lda #15                 ; highest row
        jmp map_row
@done:  rts
@all:   jsr new_x               ; whole window
        lda z:ky                ; remember the place that is drawn now
        sta win_y
        lda #1
        sta win_ok              ; the window is valid from here on
        cla                     ; column 0 of the window
@c:     pha
        jsr map_col             ; one column of 16 tiles
        pla
        inc a                   ; next column
        cmp #18                 ; 18 columns
        bne @c
        rts
new_x:  lda z:kx
        sta win_x
        lda z:kx+1
        sta win_x+1
        rts
; 16 tiles from bottom to top
map_col:                        ; column A of the window
        clc
        adc win_x               ; world column
        sta tx
        lda win_x+1             ; high byte
        adc #0
        sta tx+1
        lda win_y               ; lowest row of the window
        sta ty
        lda #16                 ; 16 rows
        sta tcnt
@l:     jsr map_tile            ; tile at tx, ty
        inc ty                  ; one row higher
        dec tcnt
        bne @l
        rts
; 18 tiles from left to right
map_row:                        ; row A of the window
        clc
        adc win_y               ; world row
        sta ty
        lda win_x               ; leftmost column of the window
        sta tx
        lda win_x+1
        sta tx+1
        lda #18                 ; 18 columns
        sta tcnt
@l:     jsr map_tile
        inc tx                  ; one column to the right
        bne :+
        inc tx+1
:       dec tcnt                ; count
        bne @l
        rts

; Tiles come from the maps in the arcade ROM, except those changed by events
map_tile:                       ; world tile tx, ty -> VRAM
        ldx novr                ; changed by an event ?
        beq @map
        lda ty                  ; the list keeps row * 2 + bit 8 of the column
        asl a
        ora tx+1
        tay
@o:     tya                     ; look through the list
        cmp ov_y-1,x
        bne @on
        lda tx
        cmp ov_x-1,x
        bne @on
        lda ov_h-1,x            ; the changed tile
        sta z:kt+1
        lda ov_l-1,x
        sta z:kt
        jmp ram_word
@on:    dex
        bne @o
@map:   lda ty                  ; screen = (ty / 16) * 28 + tx / 16; 28 x 6 screens of 16 x 16 tiles
        lsr a
        lsr a
        lsr a
        lsr a
        cmp #6                  ; above the world
        bcs @void
        tax
        lda tx+1
        sta z:kt
        lda tx                  ; column / 16
        lsr z:kt
        ror a
        lsr a
        lsr a
        lsr a
        cmp #28                 ; right of the world
        bcs @void
        adc mul28,x             ; carry is clear
        tax
        lda screens+168,x       ; bank; 0 = no screen
        beq @void
        asl a                   ; two pages per arcade bank
        clc
        adc #<ARCBANK
        ldy screens,x           ; high byte of the address
        sty z:kp+1
        cpy #$60                ; second half of the bank
        bcc :+
        inc a
        pha
        tya
        sec
        sbc #$20                ; seen at $4000
        sta z:kp+1
        pla
:       tam #$04                ; $4000
        lda ty                  ; word (15 - ty) * 16 + tx; rows are stored from top to bottom
        eor #$0F
        asl a
        asl a
        asl a
        asl a
        sta z:kt
        lda tx                  ; column in the screen
        and #$0F
        ora z:kt
        asl a                   ; 2 bytes per tile
        sta z:kp
        bcc :+
        inc z:kp+1
:       lda (kp)                ; high byte first
        sta z:kt+1
        ldy #1
        lda (kp),y
        sta z:kt
        lda z:kt+1              ; map format: b7 mirrored, b6-4 colour
        and #$70                ; colour
        sta z:kk
        lda z:kt+1
        and #$80                ; mirrored
        bra tile_go
; Nothing there: empty tile
@void:  jsr bat_addr
        ldx #2                  ; two rows
@v:     st1 #<BLANK
        st2 #>BLANK             ; left cell
        st2 #>BLANK             ; right cell (low byte as before)
        phx
        jsr bat_next
        plx
        dex
        bne @v
        rts
ram_word:                       ; video RAM format: b6 mirrored, b5-3 colour
        lda z:kt+1
        asl a                   ; one place to the left
        and #$70
        sta z:kk
        lda z:kt+1
        asl a
        and #$80
; Each tile has a fixed VRAM slot, chosen so that tiles that can be seen together never share one (see README.md)
; tile kt (number), kk = colour << 4, A b7 = mirrored
tile_go:sta z:kj
        lda #<BGTAB             ; tables of the tiles
        tam #$04
        lda z:kt+1
        and #7
        ora #$48                ; $4800: high part of the first id
        sta z:kp+1
        stz z:kp
        ldy z:kt
        lda (kp),y              ; b7 first is mirrored, b6 both exist
        tax
        eor z:kj                ; is it mirrored as wanted
        and #$80
        beq @first
        txa
        and #$40                ; no other form in the ROM of the port
        beq @first
        ldy #1                  ; the second id
        bra :+
@first: cly
:       sty z:kj
        txa
        and #$0F                ; high part
        sta z:kn+1
        lda z:kp+1
        and #$47                ; $4000: low part
        sta z:kp+1
        ldy z:kt
        lda (kp),y
        clc
        adc z:kj
        sta z:kn                ; kn = id; the tile with its mirroring
        bcc :+
        inc z:kn+1
:       lda z:kn+1
        ora #$50                ; $5000: slot of the id
        sta z:kp+1
        ldy z:kn
        lda (kp),y
        sta z:ki                ; slot
        lda #<BGIDX+2           ; last page of the index
        tam #$04
        lda z:kn+1
        clc
        adc #$50                ; $5000
        sta z:kp+1
        lda (kp),y              ; which tile of the slot
        ldx z:ki
        cmp slot_k,x            ; already in VRAM
        beq @there
        sta slot_k,x
        jsr tile_load           ; no: load its four patterns
@there: jsr bat_addr            ; the four cells
        lda z:ki                ; pattern = VR_TILE / 16 + slot * 4; 4 patterns per slot
        stz z:kt+1              ; 16 bit shift left, twice
        asl a
        rol z:kt+1
        asl a
        rol z:kt+1
        clc                     ; plus the first pattern
        adc #<(VR_TILE >> 4)
        sta z:kt
        lda z:kt+1
        adc #>(VR_TILE >> 4)    ; high byte
        ora z:kk                ; palette
        sta z:kt+1
        jsr two                 ; upper two cells
        jsr bat_next            ; lower two cells
two:    ldx #2
@l:     lda z:kt                ; cell: pattern + palette
        sta a:VDC_LO            ; low byte of the map word
        lda z:kt+1
        sta a:VDC_HI            ; high byte: written
        inc z:kt                ; the next cell is the next pattern
        bne :+
        inc z:kt+1
:       dex
        bne @l
        rts
bat_addr:                       ; kq = VRAM cell of tx, ty
        lda ty
        eor #$0F                ; rows run downwards in the VRAM
        and #$0F
        lsr a                   ; row * 2 * 64; two rows of cells
        sta z:kq+1
        cla
        ror a
        sta z:kq
        lda tx
        and #$1F                ; 32 tiles wide
        asl a
        ora z:kq
        sta z:kq
        jmp vram_at
bat_next:                       ; the cell below
        phx
        clc
        lda z:kq
        adc #64                 ; 64 cells per row
        sta z:kq
        jsr vram_at
        plx
        rts
; A tile is made of 4 patterns of 8 x 8 dots; equal patterns are stored once
tile_load:                      ; id kn -> slot ki
        lda z:ki
        stz z:kq                ; slot * 64 words
        lsr a                   ; 16 bit shift right, twice: * 64 = / 4 of * 256
        ror z:kq
        lsr a
        ror z:kq
        clc                     ; plus the start of the slots
        adc #>VR_TILE
        sta z:kq+1
        jsr vram_at             ; write address
        lda z:kn+1              ; record of 8 bytes: bank id / 1024
        lsr a                   ; / 1024
        lsr a
        clc
        adc #<BGIDX
        tam #$04
        lda z:kn+1              ; rest * 8; b9-8 of the id
        and #3
        sta z:kp+1
        lda z:kn
        asl a
        rol z:kp+1              ; carry into the high byte
        asl a
        rol z:kp+1
        asl a
        rol z:kp+1              ; three shifts done
        sta z:kp
        lda z:kp+1
        ora #$40                ; the window is at $4000
        sta z:kp+1
        ldy #7                  ; record of 8 bytes, copied backwards
@c:     lda (kp),y              ; four numbers of patterns
        sta wdat,y
        dey
        bpl @c
        lda #32                 ; 32 bytes per pattern
        sta ramcopy+5
        stz ramcopy+6
        clx
@p:     lda wdat+1,x
        clc                     ; pattern / 256 = bank
        adc #<BGBANK
        tam #$04
        lda wdat,x
        stz z:kt+1
        ldy #5
@s:     asl a                   ; rest * 32
        rol z:kt+1
        dey
        bne @s
        sta ramcopy+1
        lda z:kt+1
        ora #$40
        sta ramcopy+2
        jsr ramcopy             ; into VRAM
        inx
        inx
        cpx #8                  ; 4 patterns
        bne @p
        rts
; Number of the first screen of each row
mul28:  .byte 0,28,56,84,112,140

; the arcade draws a column or row again when it scrolls in: forget its changed tiles
; In the arcade a changed tile lives in the video RAM until the column is written again. The list does the same, or doors would look wrong
drop_right:
        sec                     ; the column that has left the picture
        lda win_x
        sbc #1
        tay
        lda win_x+1
        sbc #0
        jsr drop_col            ; forget it
        lda drawn_right+R       ; column drawn_right / 16 - 1; and the column the arcade draws now
        sta z:kt
        lda drawn_right+R+1
        ldx #4
@d:     lsr z:kt
        ror a                   ; / 16
        dex                     ; four times
        bne @d
        sec                     ; one column further left
        sbc #1
        tay
        lda z:kt
        sbc #0                  ; borrow
        bra drop_col
drop_left:
        ldy win_x               ; column that has just come in on the left
        lda win_x+1
drop_col:                       ; column A, Y; column 0-511
        and #1
        sta z:kt
        sty z:kt+1
        ldx novr
        beq @r
@l:     lda ov_x-1,x            ; low byte
        cmp z:kt+1
        bne @n
        lda ov_y-1,x
        and #1                  ; b8
        cmp z:kt
        bne @n                  ; other column: keep the entry
        jsr drop                ; take it out
@n:     dex
        bne @l                  ; next entry
@r:     rts
drop_top:
        lda drawn_top+R         ; row the arcade draws now, at the top
        sta z:kt
        lda drawn_top+R+1
        ldx #4
@d:     lsr z:kt
        ror a                   ; / 16
        dex
        bne @d
        dec a                   ; the row above
        bra drop_row
drop_bottom:
        lda win_y
drop_row:
        and #$7F                ; row
        sta z:kt
        ldx novr
        beq @r
@l:     lda ov_y-1,x
        lsr a                   ; entry / 2 = row
        cmp z:kt
        bne @n
        jsr drop
@n:     dex
        bne @l
@r:     rts
drop:   ldy novr                ; entry X: the last one takes its place
        lda ov_x-1,y            ; column
        sta ov_x-1,x
        lda ov_y-1,y            ; row
        sta ov_y-1,x
        lda ov_h-1,y            ; tile, high byte
        sta ov_h-1,x
        lda ov_l-1,y            ; tile, low byte
        sta ov_l-1,x
        dec novr                ; one entry less
        rts

; Called through bg_put for every tile an event changes
bg_putn:                        ; tile changed by the game: A, rB = word, X = column, Y = row * 2 + bit 8
        sta z:kt+1              ; word in the format of the arcade video RAM
        lda z:rB
        sta z:kt
        io_on
        lda z:kj                ; only tiles in the part of the map the arcade has in its video RAM: 20 x 17
        lsr a                   ; row
        sta ty
        cla
        rol a                   ; bit 8 of the column
        sta tx+1
        sec                     ; column in the window; difference of the columns
        lda tx
        sbc win_x
        sta wincol
        lda tx+1
        sbc win_x+1             ; high byte
        and #1                  ; 9 bit columns
        bne @out0               ; far away
        lda wincol
        cmp #20                 ; the arcade keeps 20 columns
        bcs @out0
        sec
        lda ty
        sbc win_y
        sta winrow
        cmp #17                 ; and 17 rows
        bcc @in
@out0:  jmp io_restore
@in:    ldx novr                ; is there an entry already
        beq @new
@f:     lda ov_y-1,x
        cmp z:kj                ; same row
        bne @n
        lda ov_x-1,x
        cmp tx                  ; same column (its b8 is part of the row byte)
        beq @old
@n:     dex                     ; next entry
        bne @f
@new:   ldx novr                ; new entry
        cpx #48                 ; the list is full: draw it only
        bcs @draw
        inx
        stx novr
@old:   lda ov_h-1,x            ; nothing to do when it is there already
        cmp z:kt+1
        bne @set
        lda ov_l-1,x            ; low byte
        cmp z:kt
        bne @set
        lda ov_x-1,x            ; a new entry has old contents in its place
        cmp tx
        bne @set
        lda ov_y-1,x            ; row as well
        cmp z:kj
        beq @out                ; all the same
@set:   lda z:kt+1              ; fill in
        sta ov_h-1,x
        lda z:kt
        sta ov_l-1,x
        lda tx
        sta ov_x-1,x
        lda z:kj
        sta ov_y-1,x
@draw:  lda wincol              ; in the picture ?
        cmp #18                 ; 18 x 16 tiles are in the VRAM
        bcs @out
        lda winrow
        cmp #16
        bcs @out
        jsr ram_word            ; draw it
@out:   jmp io_restore
