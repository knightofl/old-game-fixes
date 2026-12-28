; Sound: plays the original note data of the arcade sound ROM (format: src/sound/sound.asm) on the PSG, one step per vertical blank.
; Tracks 0-6 music, 7 effect. Channels 0-3 tones, 4 tones and percussion noise, 5 effect track or sample (timer interrupt).
; Everything runs in the interrupt with its own variables; the game only writes snd_buf / snd_w.
        .include "snd.inc"
; Track X = 0-7 in every routine. A track owns a PSG channel only while a note sounds.
        .zeropage
sp:     .res 2                  ; position in the note data, envelope entry, wave
sq:     .res 2                  ; header of a song
sc:     .res 1                  ; scratch
        .segment "BSS"
own:    .res 8                  ; song or effect that owns the track, 0 = free
plo:    .res 8                  ; next event; position in the note data
phi:    .res 8
tck:    .res 8                  ; ticks to the next event
gtl:    .res 8                  ; time to key off in timer periods
gth:    .res 8
gte:    .res 8                  ; not 0: gate time runs; a note may end before the next one begins
gpr:    .res 8                  ; periods per gate tick
lal:    .res 8                  ; loop marks, passes left; position behind mark A
lah:    .res 8
lbl_:   .res 8                  ; position behind mark B
lbh:    .res 8
lan:    .res 8                  ; passes left of loop A
lbn:    .res 8                  ; passes left of loop B
tra:    .res 8                  ; transpose; added to every note
ins:    .res 8                  ; voice; number of the voice (tables I_...)
lvl:    .res 8                  ; level 0-255
mut:    .res 8                  ; not 0: no level given since the voice was loaded
kon:    .res 8                  ; key is on
nte:    .res 8                  ; note after transposing
epl:    .res 8                  ; envelope entry; position in S_ENV
eph:    .res 8
ecn:    .res 8                  ; frames left in it, 0 = holds
att:    .res 8                  ; attenuation of the envelope entry, steps of 1.5 dB
rlo:    .res 8                  ; attenuation since key off, 8.8
rhi:    .res 8
vol:    .res 8                  ; loudness now, 0-31
pch:    .res 8                  ; PSG channel, $FF = none
newp:   .res 8                  ; pitch has changed
chown:  .res 6                  ; track on this channel, $FF = free
chwav:  .res 6                  ; wave in the channel, $FF = unknown
chvol:  .res 6                  ; volume in the channel, $FF = unknown
phase:  .res 2                  ; music, effect: timer periods since the last tick
pern:   .res 2                  ; periods per tick
tfrac:  .res 1                  ; fraction of the timer periods
tper:   .res 1                  ; timer periods in this frame
sbnk:   .res 1                  ; bank of the note data: 0 or 1
psg_cur:.res 1                  ; channel selected; the timer interrupt restores it
trkn:   .res 1                  ; number of the song being started
        .segment "KERNEL"
snd_init:
        lda #$FF                ; both sides loudest
        sta a:PSG_MAIN
        stz a:PSG_LFO           ; no modulation
        ldx #5                  ; all six channels
@c:     stx a:PSG_SEL
        stz a:PSG_NOISE         ; no noise
        stz a:PSG_CTL           ; silent
        lda #$FF
        sta a:PSG_PAN           ; middle
        sta chown,x             ; A = $FF: channel free, wave unknown
        sta chwav,x
        dex
        bpl @c
        ldx #7                  ; no track has a channel
@t:     sta pch,x
        dex
        bpl @t
        rts

; Called in the vertical blank with the I/O page mapped. Order: commands, key off, ticks, envelopes and output
snd_frame:
        tma #$04                ; the game banks at $4000 and $6000 are put back at the end
        pha
        tma #$08
        pha
        lda #<SNDBANK+2         ; tables, voices, short songs, effects
        tam #$04                ; at $4000
        lda sbnk                ; long songs lie in two banks
        clc
        adc #<SNDBANK
        tam #$08                ; at $6000
@q:     ldx snd_q               ; commands
        cpx snd_w
        beq @run                ; all done
        lda snd_buf,x
        inx
        cpx #8                  ; ring of 8
        bcc :+
        clx
:       stx snd_q
        jsr snd_do              ; A = command as sent to the sound CPU of the arcade
        bra @q
@run:   clc                     ; timer A of the YM2151: 16.70 periods per frame
        lda tfrac               ; the arcade counts everything in periods of this timer (1 ms)
        adc #178                ; 0.695 * 256
        sta tfrac
        lda #16                 ; whole periods; the carry adds one
        adc #0
        sta tper
        ldx #7                  ; key off first
@g:     lda own,x               ; track in use
        beq @gn
        lda gte,x               ; a gate time runs
        beq @gn
        sec                     ; less the periods of this frame
        lda gtl,x
        sbc tper
        sta gtl,x
        lda gth,x
        sbc #0
        sta gth,x
        bcs @gn                 ; not over
        stz gte,x
        stz kon,x               ; release begins
@gn:    dex
        bpl @g
; Music: all seven tracks share one tempo
        lda own                 ; ticks
        ora own+1
        ora own+2
        ora own+3
        ora own+4
        ora own+5
        ora own+6
        beq @fx                 ; no music
        clc
        lda phase
        adc tper                ; periods since the last tick
        sta phase
@m:     sec
        lda phase
        sbc pern                ; a tick is due when pern periods have passed
        bcc @fx
        sta phase
        clx
@mt:    jsr tick                ; one tick for every track
        inx
        cpx #7
        bne @mt
        bra @m                  ; fast tempo: more than one tick per frame
; Effect track, own tempo
@fx:    lda own+7
        beq @env
        clc                     ; periods since the last tick, as for the music
        lda phase+1
        adc tper                ; plus the periods of this frame
        sta phase+1
@f:     sec                     ; next tick due
        lda phase+1
        sbc pern+1
        bcc @env                ; no: go on with the envelopes
        sta phase+1
        ldx #7                  ; the effect is always track 7
        jsr tick
        bra @f                  ; perhaps one more tick
@env:   ldx #7
@e:     lda pch,x               ; track with a channel
        bmi @en
        jsr voice               ; envelope, volume, pitch, wave
@en:    dex
        bpl @e
        pla
        tam #$08
        pla
        tam #$04
        rts

; ---------------------------------------------------------------- commands
; A = command: 01-13 song or effect, 80-9A sample, F0-FC one track off, FD all off, FE effect off, FF music off
snd_do: cmp own                 ; that song is already on
        beq @r
        tax                     ; number for start
        bmi @high               ; 80 and up
        beq @r                  ; 0 = nothing
        cmp #20                 ; songs 01-13
        bcs @r
        jmp start
@high:  cmp #$FF                ; FF = music off
        beq music_off
        cmp #$FE                ; FE = effect off
        beq fx_off
        cmp #$FD                ; FD = everything off
        beq @all
        cmp #$F0                ; F0-FC = one track
        bcs @one
        cmp #$9B                ; 80-9A = samples
        bcs @r
        jmp sample              ; A = command
@all:   jsr music_off           ; FD: both
        bra fx_off
@one:   and #7                  ; track 0-7
        tax
        stz own,x
        stz kon,x
@r:     rts
music_off:
        ldx #6
@l:     stz own,x               ; key off: the release still sounds
        stz kon,x
        dex
        bpl @l
        rts
fx_off:
.ifdef FIXED
        stz own+7               ; the effect has no owner any more (drum_track: the arcade clears track 6, the drums)
.else
        stz own+6               ; as on the arcade: the owner of track 6 is cleared, not that of the effect
.endif
        stz kon+7
        rts

; Header: tracks (b7 = effect), periods per tick, then per track: address, voice
start:  asl a                   ; song X
        tay
        lda S_SONGS+1,y         ; songs that are not in the HuCard
        beq @r
        sta z:sq+1
        lda S_SONGS,y
        sta z:sq
        stx trkn
        lda (sq)                ; number of tracks
        bmi @fx                 ; b7 = effect
        sta z:sc                ; tracks
        phx
        jsr music_off           ; stops the old song
        plx
        lda S_SBANK,x           ; which music bank
        sta sbnk
        clc
        adc #<SNDBANK
        tam #$08                ; also for the ticks of this frame
        ldy #1
        lda (sq),y              ; periods per tick
        sta pern
        sta phase               ; first tick at once
        clx
        ldy #2
@t:     jsr track
        inx
        dec z:sc
        bne @t
@r:     rts
@fx:    jsr fx_off              ; one track, on track 7
        ldy #1
        lda (sq),y
        sta pern+1
        sta phase+1
        ldx #7
        ldy #2
; Track X starts: position, no loops, voice
track:  lda trkn                ; X = track, (sq),y = sequence, voice
        sta own,x               ; the song owns it
        lda (sq),y
        sta plo,x
        iny
        lda (sq),y
        sta phi,x
        iny
        lda #1                  ; first event with the next tick
        sta tck,x
        stz lan,x
        stz lbn,x
        stz gte,x
        phy                     ; position in the header
        ldy #1
        lda (sq),y              ; periods per tick - 1 per gate tick; gate time one period shorter than the ticks: a short gap between notes
        dec a
        bne :+                  ; but at least one
        inc a
:       sta gpr,x
        ply
        lda (sq),y              ; voice
        iny
; Numbers instead of the 27 byte records of the arcade ROM
voice_load:                     ; A = voice
        sta ins,x
        phy
        tay
        lda I_TR,y              ; transpose of the voice
        sta tra,x
        lda I_LVL,y             ; loudness of the voice
        sta lvl,x
        lda #1                  ; silent until the first level or velocity command, as on the arcade
        sta mut,x
        ply
        rts

; ---------------------------------------------------------------- track X: one tick
tick_r: rts
tick:   lda own,x               ; not in use
        beq tick_r
        dec tck,x               ; the note still lasts
        bne tick_r
        lda plo,x               ; position into the zero page
        sta z:sp
        lda phi,x
        sta z:sp+1
; One event: 00-7F note and duration, 80-8F command. Commands go on with the next event at once
event:  lda (sp)
        bpl note
        and #$0F                ; number of the command
        asl a
        tay
        lda cmdtab+1,y          ; (jump table with X in use); address - 1 on the stack, rts jumps there
        pha
        lda cmdtab,y
        pha
        ldy #1                  ; (sp),y = first argument
        rts
cmdtab: .word c_marka-1, c_markb-1, c_loopa-1, c_loopb-1, c_voice-1, c_level-1, c_trans-1, c_end-1, c_gate-1, c_vel-1
        .word c_end-1, c_end-1, c_end-1, c_end-1, c_end-1, c_end-1
; Next event behind a command with one argument
skip2:  lda #2
skip:   clc
        adc z:sp
        sta z:sp
        bcc event
        inc z:sp+1
        bra event

; Note: value (0 = rest), duration in ticks
note:   pha
        ldy #1
        lda (sp),y              ; duration
        pha
        bne :+
        lda #8                  ; 0 = 8 ticks
:       sta tck,x
        clc                     ; behind the note
        lda z:sp
        adc #2                  ; position of the next event
        sta plo,x
        lda z:sp+1
        adc #0
        sta phi,x
; Gate time in timer periods = duration x periods per gate tick: 8 x 8 bit multiplication
        pla                     ; gate = duration (0: 32 ticks) * periods
        bne :+                  ; not 0
        lda #32
:       sta z:sp
        lda gpr,x
        sta z:sp+1
        cla                     ; high byte
        ldy #8
        lsr z:sp                ; lowest bit of the duration
@mu:    bcc :+
        clc
        adc z:sp+1
:       ror a
        ror z:sp
        dey
        bne @mu
        sta gth,x               ; result, high byte
        lda z:sp
        sta gtl,x
        lda #1                  ; the gate time runs
        sta gte,x
        pla                     ; note value
        beq @r                  ; rest; rest: the key goes up by the gate time
        clc
        adc tra,x               ; transpose; negative values wrap
        bcs @wrap
        cmp #$5F                ; $5F is the highest note
        bcc @ok
        lda #$5F
        bra @ok
@wrap:  cmp #$5F                ; below 0 the arcade takes the highest, above the table the lowest note
        bcc @ok
        lda #1
@ok:    sta nte,x
        lda #1
        sta newp,x              ; voice will set the period
        lda kon,x
        bne @r                  ; the key is still down: only the pitch changes
        inc kon,x               ; key on
        ldy ins,x               ; envelope from its start
        lda I_ENVL,y
        sta epl,x
        sta z:sp
        lda I_ENVH,y
        sta eph,x
        sta z:sp+1
        lda (sp)                ; first entry: attenuation
        sta att,x
        ldy #1
        lda (sp),y              ; how long it lasts
        sta ecn,x
        stz rlo,x               ; release from 0
        stz rhi,x
        jmp alloc               ; find a channel
@r:     rts

; 80, 81: mark A, B: start of a loop is the next event
c_marka:lda z:sp
        inc a
        sta lal,x               ; address + 1
        lda z:sp
        cmp #$FF                ; carry of the increment
        lda z:sp+1              ; with the carry
        adc #0                  ; carry of the increment
        sta lah,x
        lda #1                  ; the command has no argument: 1 byte
        jmp skip
c_markb:lda z:sp                ; the same for mark B
        inc a
        sta lbl_,x
        lda z:sp                ; the low byte was $FF: carry
        cmp #$FF
        lda z:sp+1
        adc #0                  ; high byte
        sta lbh,x
        lda #1                  ; 1 byte
        jmp skip
; 82, 83: loop A, B: argument = passes, then back to the mark
c_loopa:lda lan,x
        bne :+
        lda (sp),y              ; first arrival; 0 = 256 passes
:       dec a                   ; one pass done
        sta lan,x
        bne :+                  ; more to go
        jmp skip2               ; loop finished
:                               ; back
        lda lal,x               ; position behind the mark
        sta z:sp
        lda lah,x
        sta z:sp+1
        jmp event               ; go on with the event there
c_loopb:lda lbn,x               ; passes left; 0 = loop starts now
        bne :+
        lda (sp),y              ; argument = number of passes
:       dec a                   ; one pass done
        sta lbn,x
        bne :+
        jmp skip2               ; finished: go on behind the command
:
        lda lbl_,x              ; position behind mark B
        sta z:sp
        lda lbh,x
        sta z:sp+1
        jmp event               ; go on with the event there
; 84: other voice
c_voice:lda (sp),y
        jsr voice_load
        lda pch,x               ; the wave of a sounding note stays until the next one
        jmp skip2
; 85: level
c_level:lda (sp),y
        sta lvl,x
        stz mut,x               ; now it can be heard
        jmp skip2
; 86: transpose, relative
c_trans:lda (sp),y
        clc
        adc tra,x
        sta tra,x
        jmp skip2
; 87: end of the track
c_end:  stz own,x
        stz kon,x
        stz gte,x
        rts
; 88: gate time
c_gate: lda (sp),y              ; b7-b6: gate tick shorter by p/2, p/4, p/8, 5
        rol a                   ; b7-6 become b1-0
        rol a
        rol a
        and #3
        tay
        phx
        cpx #7                  ; track 7 has the tempo of the effect
        clx
        bcc :+
        inx
:       lda pern,x
        plx
        sta z:sc                ; p = periods per tick
        dec a
        cpy #3                  ; 3: fixed 5 periods
        beq @five
@sh:    lsr a                   ; shorter by (p - 1) / 2, / 4, / 8
        dey
        bpl @sh
        cmp #0
        bne @sub                ; 0 would be no gap at all
@five:  lda #5
@sub:   eor #$FF                ; p - value
        sec
        adc z:sc
        beq :+
        bcs @st
:       lda #1                  ; never 0
@st:    sta gpr,x
        jmp skip2
; 89: velocity 0-255, of which 32 steps are used
c_vel:  lda (sp),y              ; add the velocity curve of the carrier to the level
        lsr a
        lsr a
        lsr a
        sta z:sc
        stz mut,x
        ldy ins,x
        lda I_CUR,y             ; curve of the voice, 0 = none
        beq @n
        dec a                   ; 32 bytes per curve
        asl a                   ; shift left five times
        asl a
        asl a
        asl a                   ; four done
        asl a
        ora z:sc                ; + velocity step
        tay
        lda S_CURVE,y           ; value of the curve
        clc
        adc lvl,x               ; added to the level
        bcc :+
        lda #$FF                ; at most 255
:       sta lvl,x
@n:     jmp skip2

; ---------------------------------------------------------------- PSG channel for the new note of track X
; The arcade has a FM voice for each track, the PSG only 5 usable channels: free one, else the softest
alloc:  lda pch,x
        cpx #7                  ; the effect
        beq @fx
        ldy ins,x
        lda I_NOISE,y           ; percussion wants the noise channel
        bne @noise
        lda pch,x               ; channel this track has already
        cmp #4
        beq @ch4                ; a channel that is held stays, but tones leave the noise channel when they can
        cmp #0
        bpl @keep
; look for a free channel 0-3
@ch4:   cly
@f:     lda chown,y
        bmi @take               ; $FF = free
        iny
        cpy #4
        bne @f
        lda pch,x               ; has one already (the noise channel)
        bpl @keep
        lda chown,y             ; channel 4 when nothing else is free
        bmi @take
        lda #32                 ; none free: the softest one; louder than everything
        sta z:sc
        ldy #4
        sty trkn
@s:     phx
        ldx chown,y             ; track on the channel
        lda vol,x               ; how loud it is
        plx
        cmp z:sc                ; softer than the best so far
        bcs :+
        sta z:sc
        sty trkn
:       dey                     ; channels 4 to 0
        bpl @s
        ldy trkn
; track X takes channel Y
@take:  phx                     ; channel Y: put the old track out
        phy
        lda pch,x               ; and leave the own one
        bmi :+
        tay                     ; the channel it had
        lda #$FF
        sta chown,y             ; is free now
        jsr chan_off            ; and silent
:       ply
        plx
        lda chown,y             ; track that had the new channel
        bmi :+
        phy
        tay
        lda #$FF
        sta pch,y               ; has none any more
        ply
:       txa
        sta chown,y             ; the channel belongs to X
        tya
        sta pch,x
@keep:  rts
; only channel 4 makes noise for music
@noise: ldy #4
        lda pch,x
        cmp #4                  ; has it already
        bne @take
        rts
; the effect track uses channel 5, unless a sample plays there
@fx:    lda z:smp_on
        bne @no
        ldy #5
        lda pch,x
        bmi @take
        rts
@no:    lda #$FF                ; no channel: the effect is not heard
        sta pch,x
        rts
chan_off:                       ; Y = channel
        sty psg_cur
        sty a:PSG_SEL
        cla
        sta a:PSG_CTL           ; volume 0, off
        sta chvol,y
        rts

; ---------------------------------------------------------------- envelope and output of track X (it has a channel)
; In: A = channel
voice:  tay
        sty psg_cur
        cpy #5                  ; channel 5
        bne :+
        lda z:smp_on            ; a sample has taken the channel
        beq :+
        lda #$FF                ; the effect has lost it
        sta pch,x
        sta chown+5             ; free
        sta chwav+5             ; wave memory was used by the sample
        rts
:       sty a:PSG_SEL           ; select the channel
        lda kon,x               ; key down
        beq @rel                ; no: release
        lda ecn,x               ; 0 = last entry, holds
        beq @lev
        dec ecn,x               ; frames left
        bne @lev
        clc                     ; next entry, 2 bytes
        lda epl,x               ; position in S_ENV + 2
        adc #2
        sta epl,x
        sta z:sp                ; pointer for this entry as well
        lda eph,x
        adc #0                  ; carry
        sta eph,x
        sta z:sp+1              ; pointer, high byte
        lda (sp)                ; attenuation
        sta att,x
        ldy #1
        lda (sp),y              ; frames
        sta ecn,x
        bra @lev
; release: attenuation grows by a constant per frame until nothing is left
@rel:   ldy ins,x
        clc
        lda rlo,x
        adc I_RELL,y            ; 1/256 steps
        sta rlo,x
        lda rhi,x
        adc I_RELH,y
        bcc :+                  ; too big
        lda #$FF
:       sta rhi,x
        cmp #31                 ; more than 31 steps: silent
        bcs @gone
@lev:   lda mut,x
        bne @zero               ; no level yet
        ldy ins,x               ; volume = constant - attenuation - release - (255 - level) / 4
        lda lvl,x
        eor #$FF
        lsr a                   ; level: 4 units = 1 step of 1.5 dB
        lsr a
        clc
        adc att,x               ; envelope
        clc
        adc rhi,x               ; release
        sta z:sc
        sec
        lda I_K,y               ; loudness constant of the voice
        sbc z:sc
        beq @zero               ; 0 or less: silent
        bcc @zero
        cmp #32                 ; at most 31
        bcc @set
        lda #31
        bra @set
@gone:  lda #$FF                ; released: free the channel
        ldy pch,x
        sta pch,x               ; track without a channel
        sta chown,y             ; channel free
        stz vol,x
        jmp chan_off
@zero:  cla
@set:   sta vol,x               ; remembered for alloc
        ldy ins,x
        lda I_NOISE,y
        beq @tone               ; 0 = tone
        sta a:PSG_NOISE         ; b7 on, noise frequency
        bra @vol
@tone:  lda pch,x
        cmp #4                  ; channel 4 may have been noise
        bcc :+
        stz a:PSG_NOISE
:       tay
        phy
        ldy ins,x
        lda I_WAVE,y            ; wave of the voice
        ply
        cmp chwav,y             ; already in the channel
        beq @pit
; 32 values from S_WAVE + 32 x number
        sta chwav,y             ; load the wave
        stz z:sp+1
        ldy #5
@w:     asl a                   ; 32 x number, 16 bit shift
        rol z:sp+1              ; high byte of the offset
        dey
        bne @w                  ; five times
        clc
        adc #<S_WAVE            ; plus the start of the waves
        sta z:sp
        lda z:sp+1
        adc #>S_WAVE
        sta z:sp+1
        lda #$40                ; direct output bit resets the write position
        sta a:PSG_CTL
        stz a:PSG_CTL           ; then off: ready for 32 values
@l:     lda (sp),y
        sta a:PSG_WAVE          ; one value
        iny
        cpy #32
        bne @l
        ldy pch,x
        lda #$FF
        sta chvol,y             ; channel was off: volume must be written again
        inc newp,x              ; and the pitch
@pit:   lda newp,x              ; new note
        beq @vol
        stz newp,x
        ldy ins,x
        lda nte,x               ; note
        clc
        adc I_SEMI,y            ; octave shift of the voice, + 36
        tay
        lda S_PERLO,y           ; period from the table
        sta a:PSG_FLO
        lda S_PERHI,y
        sta a:PSG_FHI
@vol:   ldy pch,x
        lda vol,x
        cmp chvol,y             ; volume has not changed
        beq :+
        sta chvol,y
        ora #$80                ; on
        sta a:PSG_CTL           ; volume
:       rts

; ---------------------------------------------------------------- samples: commands 80-9A
; One converter for all samples (two chips on the arcade): a new one ends the one before
sample: and #$7F
        tax                     ; number 0-26
        stz z:smp_on            ; the timer leaves the channel alone while this is set up
        stz a:TIM_CTL           ; stop the timer while the variables change
        lda S_SMPB,x            ; bank, position
        clc                     ; bank numbers in the table count from SNDBANK
        adc #<SNDBANK
        sta z:smp_bk
        lda S_SMPL,x            ; start address in the window at $6000
        sta z:smp
        lda S_SMPH,x
        sta z:smp+1
        stz z:smp_hi            ; low digit is next
        lda #5                  ; channel 5
        sta psg_cur
        sta a:PSG_SEL
        stz a:PSG_NOISE         ; no noise
        stz a:PSG_CTL
        lda #$DF                ; direct output; b7 on, b6 direct output, volume 31
        sta a:PSG_CTL
        lda #$FF                ; the wave memory is overwritten
        sta chwav+5
        lda #1
        sta z:smp_on            ; low digit first
        sta a:TIM_CNT           ; A = 1: an interrupt every (1 + 1) * 1024 cycles of 7.16 MHz = 3496 per second, one value each
        sta a:TIM_CTL           ; the timer runs
        rts
