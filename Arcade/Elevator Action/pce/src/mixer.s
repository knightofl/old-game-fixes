;==============================================================================
; 소리 섞기: 아케이드의 소리 칩 넷(AY-3-8910)과 파형 채널을 PC엔진의 여섯 채널로 옮긴다
;   사운드 CPU 의 프로그램(변환한 것)과 같은 뱅크에 있고, 화면 주사마다 한 번 돈다.
;
;   칩 0 = 배경음악(본체가 연주), 칩 1~3 = 효과음. 칩마다 목소리 셋이라 모두 열둘이다.
;   여섯 채널에 다 담을 수 없을 때는 tone_order 의 앞쪽부터 고른다.
;   잡음은 PC엔진의 4, 5번 채널에서만 나므로 칩마다 하나로 묶어 거기에 둔다.
;   동전, 도주 차, 맞는 소리, 적의 비명은 3번 채널에 파형을 바꿔 끼워 낸다.
;==============================================================================
snd_ch0   = $3F00       ; 본체의 배경음악 채널 구조체
MV        = $2360
m_acc     = MV          ; 36.62Hz 를 만드는 나눗셈의 나머지(2)
m_ers     = MV+2        ; 엔벨로프를 처음부터(칩마다)
m_elo     = MV+6        ; 엔벨로프 위치(칩마다, 아래/위). 위 바이트가 걸음 수
m_ehi     = MV+10
m_ilo     = MV+14       ; 화면 주사 한 번에 나아가는 양
m_ihi     = MV+18
m_plo     = MV+22       ; 그 양을 구한 엔벨로프 주기
m_phi     = MV+26
m_elv     = MV+30       ; 지금 엔벨로프의 세기 0~15
v_vol     = MV+34       ; 목소리 0~11 의 세기(0 은 없음), 12~15 는 칩마다의 잡음
v_sel     = MV+50       ; 이번에 고른 목소리
own       = MV+66       ; 채널이 맡은 목소리(FF 없음, 16 파형)
nown      = MV+72
d_ptr     = MV+78       ; 파형 소리 표의 위치(2)
d_dur     = MV+80
d_on      = MV+81
d_wv      = MV+82       ; 파형 번호 x 32 + 세기
d_flo     = MV+83
d_fhi     = MV+84
d_ld      = MV+85       ; 3번 채널에 들어 있는 파형(0 네모파)
m_ncnt    = MV+86       ; 칩마다 잡음을 내는 목소리의 수(4)
VID_DIG   = 16

zR   = zP2              ; 칩의 레지스터 자리(2)
zK   = zPT              ; 칩 번호
zV   = zPT+1            ; 목소리 번호
zN   = zCT
zF   = zOUT             ; 음높이 계산(2)
zG   = zP3              ; (2)
zM   = zCT+1

ay_lo:  .byte <(snd_ch0+SND_REG),<(ch1+SND_REG),<(ch2+SND_REG),<(ch3+SND_REG)
ay_hi:  .byte >(snd_ch0+SND_REG),>(ch1+SND_REG),>(ch2+SND_REG),>(ch3+SND_REG)

; 처음 한 번
snd_setup:
        ldx #0
@z:     stz dig,x               ; 사운드 CPU 의 램 4000h~415Bh 에 해당하는 자리와 섞기 변수
        stz dig+$100,x
        inx
        bne @z
        lda #$FF
        sta ch1+SND_REG7        ; 믹서는 모두 끔
        sta ch2+SND_REG7
        sta ch3+SND_REG7
        sta snd_ch0+SND_REG7
        ldx #5
@o:     sta own,x
        dex
        bpl @o
        lda #$FF
        sta PSG_BAL             ; 전체 세기
        stz PSG_LFOF
        stz PSG_LFOC
        ldx #5
@c:     stx PSG_SEL
        lda #$FF
        sta PSG_CBAL
        stz PSG_NOISE
        phx
        cla                     ; 네모파
        jsr load_wave
        plx
        dex
        bpl @c
        ldx #3                  ; 엔벨로프는 이미 끝난 상태에서 시작한다
@en:    lda #16
        sta m_ehi,x
        dec a                   ; 주기 0 에 해당하는 나아가는 양
        sta m_ihi,x
        dex
        bpl @en
        rts

; 고른 채널에 파형 A 를 넣는다(0 네모파)
load_wave:
        pha
        lda #$40                ; 쓰는 위치를 처음으로
        sta PSG_CTL
        stz PSG_CTL
        pla
        beq @sq
        dec a
        stz zG+1
        asl a
        asl a
        asl a
        asl a
        asl a
        clc
        adc #<dig_waves
        sta zG
        lda #0
        adc #>dig_waves
        sta zG+1
        cly
@l:     lda (zG),y
        sta PSG_WAVE
        iny
        cpy #32
        bne @l
        rts
@sq:    ldy #16
        lda #31
@a:     sta PSG_WAVE
        dey
        bne @a
        ldy #16
        lda #0
@b:     sta PSG_WAVE
        dey
        bne @b
        rts

; 화면 주사마다
snd_main:
        clc                     ; 36.62 / 59.83 = 0.6121
        lda m_acc
        adc #<40115
        sta m_acc
        lda m_acc+1
        adc #>40115
        sta m_acc+1
        bcc @nt
        jsr cmd_fetch           ; 사운드 CPU 의 타이머 인터럽트가 하던 일
        jsr snd_channels
        ldx #2                  ; 엔벨로프 모양 레지스터에 썼으면 처음부터
@e:     lda chofs,x
        tay
        lda ch1+SND_DIRTYHI,y
        and #$20
        beq @n
        lda #1
        sta m_ers+1,x
@n:     lda #0
        sta ch1+SND_DIRTYHI,y
        sta ch1+SND_DIRTYLO,y
        dex
        bpl @e
@nt:    jsr dig_step
        jsr voices
        jsr choose
        jmp output
chofs:  .byte 0,$60,$C0

;------------------------------------------------------------------------------
; 파형 소리
dig_step:
        lda dig+DIG_FLAGS
        lsr a
        bcc @run
        lda #2                  ; 새 소리
        sta dig+DIG_FLAGS
        lda dig+DIG_HDRLO
        sta zG
        lda dig+DIG_HDRHI
        sta zG+1
        lda (zG)
        sta dig+DIG_PRIO        ; 우선순위
        ldx #4
@f:     lda dig_hdr_lo,x
        cmp zG
        bne @g
        lda dig_hdr_hi,x
        cmp zG+1
        beq @h
@g:     dex
        bne @f
@h:     lda dig_tab_lo,x
        sta d_ptr
        lda dig_tab_hi,x
        sta d_ptr+1
        txa
        beq @stop               ; 0 은 멈춤
        bra @next
@run:   lda d_on
        beq @r
        dec d_dur
        bne @r
        clc
        lda d_ptr
        adc #4
        sta d_ptr
        bcc @next
        inc d_ptr+1
@next:  lda d_ptr
        sta zG
        lda d_ptr+1
        sta zG+1
        lda (zG)
        beq @stop
        cmp #255
        bne @ok
        ldy #1                  ; 되풀이
        sec
        lda d_ptr
        sbc (zG),y
        sta d_ptr
        bcs @next
        dec d_ptr+1
        bra @next
@ok:    sta d_dur
        ldy #1
        sty d_on
        lda (zG),y
        sta d_wv
        iny
        lda (zG),y
        sta d_flo
        iny
        lda (zG),y
        sta d_fhi
@r:     rts
@stop:  stz d_on
        stz dig+DIG_FLAGS
        rts

;------------------------------------------------------------------------------
; 칩 넷의 레지스터에서 목소리마다의 세기를 구한다
voices: ldx #15
@z:     stz v_vol,x
        dex
        bpl @z
        clx
@chip:  stx zK
        lda ay_lo,x
        sta zR
        lda ay_hi,x
        sta zR+1
        stz m_ncnt,x
        jsr envel               ; 쓰는 목소리가 없어도 칩 안에서는 늘 돌고 있다
        lda zK
        asl a
        adc zK
        sta zV                  ; 목소리 번호 = 칩 x 3
        ldy #7
        lda (zR),y
        sta zM                  ; 믹서(0 이면 켜짐): 비트0~2 음, 3~5 잡음
        lda #3
        sta zN
        ldy #8
@v:     lda (zR),y
        bit #$10
        beq @fx
        ldx zK
        lda m_elv,x
@fx:    and #15
        beq @nx
        tax
        lda voltab,x
        beq @nx
        tax                     ; X = 세기
        lda zK                  ; 배경음악 칩은 효과음 칩보다 2.3dB 여리게 섞여 있다(원본 녹음으로 잰 값)
        bne @sfx
        cpx #3
        bcc @sfx
        dex
        dex
@sfx:
        lda zM
        and #$09
        cmp #$09
        beq @nx                 ; 음도 잡음도 꺼짐
        bit #$08
        bne @tone
        ; 잡음
        phy
        pha
        ldy zK
        lda m_ncnt,y
        inc a
        sta m_ncnt,y
        txa
        cmp v_vol+12,y
        bcc @lo
        sta v_vol+12,y
@lo:    pla
        ply
        bit #$01
        bne @nx
        ; 잡음에 음이 곱해진 소리: 음은 조금 여리게 곁들인다
        dex
        dex
        dex
        dex
        beq @nx
        bmi @nx
@tone:  phy                     ; 주기가 너무 짧으면 들리지 않는 소리
        tya
        sec
        sbc #8
        asl a
        tay
        iny
        lda (zR),y
        and #15
        bne @au
        dey
        lda (zR),y
        cmp #5
        bcc @un
@au:    ldy zV
        txa
        sta v_vol,y
@un:    ply
@nx:    lsr zM
        iny
        inc zV
        dec zN
        bne @v
        ldx zK
        inx
        cpx #4
        beq @end
        jmp @chip
@end:   rts
; AY-3-8910 의 세기 16칸을 잰 값(전압비 1, .81, .64, .49, .37, .29, .21, .13, .11, ...)을 PC엔진의 세기(한 칸 1.5dB)로.
; 원본 녹음(MAME)과 파형 소리에 견줘 가장 큰 값을 24 로 둔다
voltab: .byte 0,1,1,2,4,6,8,11,12,15,17,18,20,21,23,24

;------------------------------------------------------------------------------
; 칩 zK 의 엔벨로프를 한 주사만큼 진행시키고 세기를 구한다
envel:  ldx zK
        lda m_ers,x
        beq @k
        stz m_ers,x
        stz m_elo,x
        stz m_ehi,x
@k:     ldy #11                 ; 주기가 바뀌었으면 나아가는 양을 다시 구한다
        lda (zR),y
        cmp m_plo,x
        bne @dv
        iny
        lda (zR),y
        cmp m_phi,x
        beq @lv
@dv:    jsr envdiv
@lv:    ldy #13
        lda (zR),y
        sta zM                  ; 모양: 3 이어짐, 2 오름, 1 번갈아, 0 멈춤
        lda m_ehi,x
        cmp #16
        bcs @after
        bbs2 zM,@set
@inv:   eor #15
@set:   and #15
        sta m_elv,x
        bra @adv
@after: bbr3 zM,@zero
        bbr0 zM,@cyc
        ; 멈춤: 오름과 번갈아가 다르면 15
        lda zM
        lsr a
        eor zM
        and #2                  ; 비트1 xor 비트2
        beq @zero
        lda #15
        bra @hold
@zero:  cla
@hold:  sta m_elv,x
        lda #16
        sta m_ehi,x
        rts
@cyc:   and #15                 ; 되풀이하는 모양
        tay
        lda m_ehi,x
        and #$10                ; 홀수 번째
        beq @ev
        bbr1 zM,@ev
        tya
        bbs2 zM,@inv
        bra @set
@ev:    tya
        bbs2 zM,@set
        bra @inv
@adv:   clc
        lda m_elo,x
        adc m_ilo,x
        sta m_elo,x
        lda m_ehi,x
        adc m_ihi,x
        bcs @max
        cmp #64
        bcc @st
@max:   and #31
        ora #32
@st:    cmp #48                 ; 번갈아 도는 모양을 위해 32~47, 16~31 은 짝을 지킨다
        bcc @s2
        sbc #32
@s2:    sta m_ehi,x
        rts

; 나아가는 양 = 256 x 16 / (256 x 주기 / 1.5MHz) / 59.83 = 401145 / 주기
envdiv: ldy #11
        lda (zR),y
        sta m_plo,x
        sta zF
        iny
        lda (zR),y
        sta m_phi,x
        sta zF+1
        ora zF
        bne @nz
        inc zF
@nz:    lda zF+1
        bne @ok
        lda zF
        cmp #8
        bcs @ok
        lda #$FF                ; 아주 빠르면 그냥 최대로
        sta m_ilo,x
        lda #15
        sta m_ihi,x
        rts
@ok:    lda #<401145            ; 24비트 / 16비트
        sta zG
        lda #>401145
        sta zG+1
        lda #^401145
        sta zN
        stz zT0                 ; 나머지
        stz zT1
        ldy #24
@l:     asl zG
        rol zG+1
        rol zN
        rol zT0
        rol zT1
        sec
        lda zT0
        sbc zF
        pha
        lda zT1
        sbc zF+1
        bcc @no
        sta zT1
        pla
        sta zT0
        inc zG
        bra @n
@no:    pla
@n:     dey
        bne @l
        lda zG
        sta m_ilo,x
        lda zG+1
        sta m_ihi,x
        rts

;------------------------------------------------------------------------------
; 채널을 나눈다
choose: ldx #5
        lda #$FF
@z:     sta nown,x
        dex
        bpl @z
        ldx #11
@z2:    stz v_sel,x
        dex
        bpl @z2
        lda #6
        sta zN                  ; 남은 채널 수
        lda d_on
        beq @nd
        lda #VID_DIG
        sta nown+3
        dec zN
@nd:    ; 잡음은 5, 4번 채널에 둘까지
        clx
@no:    ldy noise_order,x
        lda v_vol+12,y
        beq @nn
        tya
        clc
        adc #12
        cmp own+4               ; 하던 채널이 있으면 그대로
        beq @c4
        cmp own+5
        beq @c5
        ldy nown+5
        bmi @c5
@c4:    ldy nown+4
        bpl @alt
        sta nown+4
        dec zN
        bra @nn
@alt:   ldy nown+5
        bpl @nn
@c5:    ldy nown+5
        bpl @nn
        sta nown+5
        dec zN
@nn:    inx
        cpx #4
        bne @no
        ; 음 고르기
        clx
@t:     lda zN
        beq @td
        ldy tone_order,x
        lda v_vol,y
        beq @tn
        lda #1
        sta v_sel,y
        dec zN
@tn:    inx
        cpx #12
        bne @t
@td:    ; 하던 채널을 지킨다
        ldx #5
@k:     lda nown,x
        bpl @kn
        ldy own,x
        cpy #12
        bcs @kn
        lda v_sel,y
        beq @kn
        lda #0
        sta v_sel,y
        tya
        sta nown,x
@kn:    dex
        bpl @k
        ; 새 목소리는 빈 채널에
        cly
@p:     lda v_sel,y
        beq @pn
        clx
@f:     lda nown,x
        bmi @fd
        inx
        cpx #6
        bne @f
        bra @pn
@fd:    tya
        sta nown,x
@pn:    iny
        cpy #12
        bne @p
        rts
noise_order: .byte 3,1,2,0
; 채널이 모자랄 때 먼저 담는 차례: 효과음의 첫 목소리, 음악의 가락, 나머지
tone_order:  .byte 3,6,0,4,1,7,2,5,9,8,10,11

;------------------------------------------------------------------------------
; 여섯 채널에 쓴다
output: clx
@c:     stx PSG_SEL
        lda nown,x
        sta own,x
        bpl @on
        lda #$80
        sta PSG_CTL             ; 세기 0
        bra @n
@on:    cmp #VID_DIG
        beq @dig
        cmp #12
        bcs @noi
        pha
        cpx #4
        bcc @t1
        stz PSG_NOISE
@t1:    cpx #3
        bne @t2
        lda d_ld                ; 파형 소리가 끝난 뒤에는 네모파를 되돌린다
        beq @t2
        stz d_ld
        cla
        jsr load_wave
@t2:    pla
        jsr tone_freq           ; A = 목소리 -> zF = 음높이, Y 유지 안 됨
        lda zF
        sta PSG_FL
        lda zF+1
        sta PSG_FH
        ldy nown,x
        lda v_vol,y
        ora #$80
        sta PSG_CTL
@n:     inx
        cpx #6
        bne @c
        rts
@noi:   tay                     ; 12~15
        lda ay_lo-12,y
        sta zR
        lda ay_hi-12,y
        sta zR+1
        lda v_vol,y
        pha
        ldy #6
        lda (zR),y
        and #31
        tay
        lda noitab,y
        sta PSG_NOISE
        ldy nown,x
        pla
        phx                     ; 원본은 한 칩의 목소리 둘셋이 같은 잡음을 함께 낸다. 하나로 묶은 만큼 올린다
        ldx m_ncnt-12,y
        clc
        adc noiup,x
        plx
        ora #$80
        sta PSG_CTL
        bra @n
@dig:   lda d_wv
        lsr a
        lsr a
        lsr a
        lsr a
        lsr a
        cmp d_ld
        beq @same
        sta d_ld
        jsr load_wave
@same:  lda d_flo
        sta PSG_FL
        lda d_fhi
        sta PSG_FH
        lda d_wv
        and #31
        ora #$80
        sta PSG_CTL
        bra @n

; 목소리 A 의 주기 P(1.5MHz/16)를 PC엔진의 주기로: P x 1.19318 = P + P/8 + P/16 + P/256 + P/512
tone_freq:
        tay
        lda v_chip,y
        tay
        lda ay_lo,y
        sta zR
        lda ay_hi,y
        sta zR+1
        ldy nown,x
        lda v_reg,y
        tay
        lda (zR),y
        sta zF
        sta zG
        iny
        lda (zR),y
        and #15
        sta zF+1
        lsr a                   ; P / 8
        ror zG
        lsr a
        ror zG
        lsr a
        ror zG
        sta zG+1
        pha                     ; P/256 + P/512 은 위 바이트로 어림한다
        lda zF+1
        lsr a
        adc zF+1
        sta zM
        pla
        clc
        lda zF
        adc zG
        sta zF
        lda zF+1
        adc zG+1
        sta zF+1
        lsr zG+1                ; P / 16
        ror zG
        lda zF                  ; 반올림을 겸해 자리올림을 더한다
        adc zG
        sta zF
        lda zF+1
        adc zG+1
        sta zF+1
        clc
        lda zF
        adc zM
        sta zF
        bcc @a
        inc zF+1
@a:     lda zF+1
        cmp #16
        bcc @b
        lda #15                 ; 27Hz 보다 낮은 음은 가장 낮은 음으로
        sta zF+1
        lda #255
        sta zF
@b:     rts
v_chip: .byte 0,0,0,1,1,1,2,2,2,3,3,3
v_reg:  .byte 0,2,4,0,2,4,0,2,4,0,2,4
noiup:  .byte 0,0,4,5
; 잡음 높이: AY 는 93750/N Hz, PC엔진은 55930/(31-n) Hz. 비트7 은 켜기
noitab: .byte $9E,$9E,$9E,$9D,$9D,$9C,$9B,$9B,$9A,$9A,$99,$98,$98,$97,$97,$96,$95,$95,$94,$94,$93,$92,$92,$91,$91,$90,$8F,$8F,$8E,$8E,$8D,$8D
.segment "SNDD"
.include "dig.inc"
