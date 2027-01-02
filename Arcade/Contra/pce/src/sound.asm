; 소리: 아케이드 사운드 ROM의 음표 자료(tools/make_snd.py 가 포인터만 고침)를 수직 귀선마다 PSG로 연주한다. 모두 인터럽트 안에서 돈다.
; 채널 0-3 = 선율, 4 = 드럼(잡음) 또는 선율, 5 = 효과음(비어 있으면 여섯째 트랙). 효과음이 둘 겹치면 둘째는 채널 4를 잠시 빼앗는다.
; 게임은 snd_cmd 로 명령만 넣는다: 01-3B 효과음, 40-4D 음악, 80 음악을 서서히 끔, 00 모두 끔 (70, 71 은 스테레오 선택이라 무시)
        ; 표 S_... 와 I_...: rom_sound.asm
NTR     = 6                     ; 음악 트랙
        .zeropage
sp:     .res 2                  ; 음표 자료, 곡선, 스트림의 위치
sq:     .res 1                  ; 임시
sr:     .res 1
        .segment "BSS4"
t_on:   .res NTR                ; 트랙이 살아 있음
t_unit: .res NTR                ; 이벤트의 남은 단위 수
t_tick: .res NTR                ; 단위의 남은 틱(한 틱 = 2.0025 ms)
t_tempo:.res NTR                ; 단위 하나의 틱
t_lo:   .res NTR                ; 다음 자료
t_hi:   .res NTR
t_oct:  .res NTR                ; 옥타브 * 12
t_off:  .res NTR                ; 이 단위 수가 남았을 때 놓는다
t_gate: .res NTR                ; 놓는 비율 n / 256
t_vol:  .res NTR                ; 감쇠, 0.75 dB 단위
t_ins:  .res NTR                ; 음색
t_dm:   .res NTR                ; 드럼 모드
t_rep:  .res NTR                ; 반복 횟수
v_key:  .res NTR                ; 1 = 누르고 있음, 0 = 놓음, $FF = 소리 없음
v_att:  .res NTR                ; 곡선의 감쇠, 1.5 dB 단위
v_n:    .res NTR                ; 곡선의 이 값이 남은 프레임, 0 = 계속
        .segment "BSS3"
v_el:   .res NTR                ; 곡선의 다음 기록
v_eh:   .res NTR
v_rl:   .res NTR                ; 놓은 뒤의 감쇠, 1/8 단위
v_rh:   .res NTR
v_pl:   .res NTR                ; 주기
v_ph:   .res NTR
; 스트림 0 = 효과음(채널 5), 1 = 둘째 효과음(채널 4), 2 = 드럼(채널 4)
s_cmd:  .res 3                  ; 명령 번호 = 우선순위, 0 = 비었음
s_lo:   .res 3
s_hi:   .res 3
s_n:    .res 3                  ; 이 값의 남은 프레임
s_vol:  .res 3                  ; b7 = 잡음
s_pl:   .res 3                  ; 주기 또는 잡음의 높이
s_ph:   .res 3
s_wav:  .res 3
c_wave: .res 6                  ; 채널에 들어 있는 파형, $FF = 모름
c_vol:  .res 6                  ; 채널에 쓴 음량
snd_w:  .res 1                  ; 명령 고리
snd_r:  .res 1
snd_buf:.res 8
s_frac: .res 1                  ; 프레임당 틱 8.348 의 소수부
s_dt:   .res 1                  ; 이 프레임의 틱 수
fade_on:.res 1                  ; 1 = 음악이 작아지는 중
fade_a: .res 1                  ; 음악의 추가 감쇠, 1.5 dB 단위
fade_t: .res 1                  ; 다음 단계까지의 프레임
queued: .res 1                  ; 작아진 뒤에 시작할 곡 + 1
        .segment "KERNEL"
; ---------------------------------------------------------------- 처음
snd_init:
        lda #$FF
        sta a:PSG_MAIN
        stz a:PSG_LFO
        ldx #5
@c:     stx a:PSG_SEL
        stz a:PSG_NOISE
        stz a:PSG_CTL
        lda #$FF
        sta a:PSG_PAN
        sta c_wave,x
        sta v_key,x
        stz c_vol,x
        dex
        bpl @c
        rts
; ---------------------------------------------------------------- 수직 귀선마다(입출력 뱅크가 $0000에 있다)
snd_frame:
        tma #$04
        pha
        tma #$08
        pha
        lda #<SNDBANK           ; 표, 음색, 짧은 곡: $4000
        tam #$04
        lda #<SNDBANK + 1       ; 긴 곡: $6000
        tam #$08
@q:     ldx snd_r
        cpx snd_w
        beq @run
        lda snd_buf,x
        inx
        txa
        and #7
        tay
        lda snd_buf,x
        ldx snd_r
        lda snd_buf,x
        sty snd_r
        jsr snd_do
        bra @q
@run:   lda s_frac
        clc
        adc #89                 ; 0.348 * 256
        sta s_frac
        lda #8
        adc #0
        sta s_dt
        lda fade_on
        beq @tr
        jsr fade
@tr:    ldx #NTR - 1
@t:     lda t_on,x
        beq @n
        jsr track
@n:     dex
        bpl @t
        lda #<SNDFX             ; 스트림: $6000
        tam #$08
        ldx #2
@s:     lda s_cmd,x
        beq @sn
        jsr stream
@sn:    dex
        bpl @s
        ldx #5
@o:     jsr output
        dex
        bpl @o
        pla
        tam #$08
        pla
        tam #$04
        rts
; ---------------------------------------------------------------- 명령 A
snd_do: tax
        beq @all
        bmi @fade
        cmp #$3C
        bcc @fx
        cmp #$40
        bcc @r
        cmp #$4E
        bcs @r
        and #$0F                ; 음악
        tax
        stz queued
        stz fade_on
        cpx #3                  ; 스테이지 6의 이 두 곡은 앞의 곡이 작아진 뒤에 시작한다
        beq @wait
        cpx #8
        beq @wait
        jmp tune
@wait:  inx
        stx queued
@fade:  lda fade_on             ; 이미 작아지는 중이면 그대로
        bne @r
        inc fade_on
        stz fade_a
        lda #7
        sta fade_t
@r:     rts
@all:   jsr music_off
        stz s_cmd
        stz s_cmd+1
        rts
; 효과음: 번호가 우선순위다. 같은 것이 울리면 그 자리에서 다시, 아니면 번호가 작은 쪽을 밀어낸다
@fx:    lda S_FXH,x
        beq @r
        cly
        txa
        cmp s_cmd
        beq @go
        iny
        cmp s_cmd+1
        beq @go
        cly
        lda s_cmd+1
        cmp s_cmd
        bcs :+                  ; 둘 다 비었으면 채널 5
        iny
:       txa
        cmp s_cmd,y
        bcc @r
@go:    txa
        sta s_cmd,y
        lda S_FXL,x
        sta s_lo,y
        lda S_FXH,x
st_go:  sta s_hi,y              ; 스트림 Y를 처음부터
        lda #0
        sta s_n,y
        lda #$FF                ; 첫 바이트(파형)를 아직 읽지 않았다
        sta s_wav,y
        rts
music_off:
        ldx #NTR - 1
@l:     stz t_on,x
        lda v_key,x
        bmi :+
        stz v_key,x             ; 울리던 음은 놓는다
:       dex
        bpl @l
        stz s_cmd+2
        rts
fade:   dec fade_t              ; 60틱(7.2프레임)마다 1.5 dB
        bne @r
        lda #7
        sta fade_t
        inc fade_a
        lda fade_a
        ldx queued
        beq :+
        cmp #12
        bcc @r
        stz queued
        dex
        jmp tune
:       cmp #18
        bcc @r
        stz fade_on
        jmp music_off
@r:     rts
tune:   phx                     ; 곡 X를 시작한다
        jsr music_off
        plx
        stz fade_a
        stz fade_on
        lda S_TUNL,x
        sta z:sp
        lda S_TUNH,x
        beq @r
        sta z:sp+1
        cly
        clx
@t:     lda (sp),y
        sta t_lo,x
        iny
        lda (sp),y
        sta t_hi,x
        sta t_on,x              ; 0 = 이 채널에 트랙이 없음
        iny
        lda #1                  ; 첫 이벤트는 다음 틱에
        sta t_unit,x
        sta t_tick,x
        sta t_tempo,x
        stz t_dm,x
        stz t_rep,x
        stz t_gate,x
        stz t_vol,x
        stz t_oct,x
        inx
        cpx #NTR
        bne @t
@r:     rts
; ---------------------------------------------------------------- 트랙 X: 지난 틱만큼 나아간다
track:  sec
        lda t_tick,x
        sbc s_dt
        sta t_tick,x
        beq @u
        bpl @r
@u:     jsr unit
        lda t_on,x
        beq @r
        clc
        lda t_tick,x
        adc t_tempo,x
        sta t_tick,x
        beq @u
        bmi @u
@r:     rts
unit:   dec t_unit,x
        beq event0
        lda t_dm,x
        bne @r
        lda t_unit,x
        cmp t_off,x
        beq keyoff
@r:     rts
keyoff: lda v_key,x
        bmi :+
        stz v_key,x
:       rts
event0: lda t_lo,x
        sta z:sp
        lda t_hi,x
        sta z:sp+1
event:  lda (sp)
        jsr next
        cmp #$10
        bcs *+5
        .byte $4C             ; jmp, 번역 매크로를 거치지 않는다
        .addr command
        pha
        lsr a                   ; 위 니블 = 길이의 번호
        lsr a
        lsr a
        lsr a
        tay
        lda S_LEN,y
        sta t_unit,x
        lda z:sp
        sta t_lo,x
        lda z:sp+1
        sta t_hi,x
        pla
        and #$0F
        beq keyoff              ; 쉼표
        ldy t_dm,x
        bne @drum
        dec a                   ; 음 = 옥타브 * 12 + 1-15 (C부터)
        clc
        adc t_oct,x
        ldy t_ins,x
        clc
        adc I_SHIFT,y           ; 음색의 기본 주파수가 음보다 옥타브 등 다른 것
        clc
        adc #24
        tay
        lda S_PERL,y
        sta v_pl,x
        lda S_PERH,y
        sta v_ph,x
        jsr gate
        ldy t_ins,x             ; 누름: 곡선을 처음부터
        lda I_ENVL,y
        sta v_el,x
        lda I_ENVH,y
        sta v_eh,x
        lda #1
        sta v_key,x
        sta v_n,x
        stz v_rl,x
        stz v_rh,x
        rts
@drum:  tay                     ; 드럼 = 스트림 2
        cmp #15                 ; 타이틀의 징은 둘: 높은 쪽(드럼 12)은 효과음의 자리를 쓴다
        bne :+
        lda s_cmd
        bne :+
        phy
        lda S_DRL+12
        sta s_lo
        lda #1
        sta s_cmd
        lda S_DRH+12
        cly
        jsr st_go
        ply
:
        lda S_DRL,y
        sta s_lo+2
        lda S_DRH,y
        beq :+
        sta s_cmd+2
        ldy #2
        jmp st_go
:       rts
next:   inc z:sp                ; A는 그대로
        bne :+
        inc z:sp+1
:       rts
; 놓을 때의 남은 단위 수 = (단위 수 * 비율 + 128) / 256
gate:   lda t_gate,x
        sta z:sq
        cla
        ldy #8
        lsr z:sq
@l:     bcc :+
        clc
        adc t_unit,x
:       ror a
        ror z:sq
        dey
        bne @l
        asl z:sq                ; 반올림
        adc #0
        sta t_off,x
        rts
; 명령 01-07 옥타브, 08 드럼 모드, 09 템포, 0A 음량, 0B 놓는 비율, 0D 반복, 0E 음색, 0F 끝
command:cmp #8
        bcs @c8
        tay
        lda oct12-1,y
        sta t_oct,x
        jmp event
@c8:    beq @dm
        cmp #$0F
        beq @end
        cmp #$0D
        beq @rep
        cmp #9
        beq @tempo
        cmp #$0A
        beq @vol
        cmp #$0B
        beq @gate
        lda (sp)                ; 0E
        sta t_ins,x
@one:   jsr next
        jmp event
@dm:    lda (sp)
        sta t_dm,x
        bra @one
@tempo: lda (sp)
        sta t_tempo,x
        bra @one
@vol:   lda (sp)
        sta t_vol,x
        bra @one
@gate:  lda (sp)
        sta t_gate,x
        bra @one
@end:   stz t_on,x
        jmp keyoff
@rep:   lda (sp)                ; 횟수, 주소. 0 = 끝없이
        beq @jump
        inc t_rep,x
        cmp t_rep,x
        bne @jump
        stz t_rep,x
        jsr next
        jsr next
        bra @one
@jump:  ldy #1
        lda (sp),y
        pha
        iny
        lda (sp),y
        sta z:sp+1
        pla
        sta z:sp
        jmp event
oct12:  .byte 0, 12, 24, 36, 48, 60, 72
; ---------------------------------------------------------------- 스트림 X: 한 프레임
stream: lda s_n,x
        beq @new
        dec s_n,x
        bne @r
@new:   lda s_lo,x
        sta z:sp
        lda s_hi,x
        sta z:sp+1
        lda s_wav,x
        cmp #$FF
        bne :+
        lda (sp)
        sta s_wav,x
        jsr next
:       lda (sp)
        beq @end
        sta s_n,x
        ldy #1
        lda (sp),y
        sta s_vol,x
        iny
        lda (sp),y
        sta s_pl,x
        lda s_vol,x
        bmi :+
        iny
        lda (sp),y
        sta s_ph,x
:       iny
        tya
        clc
        adc z:sp
        sta s_lo,x
        cla
        adc z:sp+1
        sta s_hi,x
@r:     rts
@end:   stz s_cmd,x
        rts
; ---------------------------------------------------------------- 채널 X의 출력. X 유지
output: stx a:PSG_SEL
        cpx #4
        bcc @tone
        beq @four
        cly                     ; 채널 5: 효과음, 없으면 트랙
        lda s_cmd
        beq *+5
        .byte $4C             ; jmp, 번역 매크로를 거치지 않는다
        .addr @st
        bra @tone
@four:  ldy #1
        lda s_cmd+1
        beq *+5
        .byte $4C             ; jmp, 번역 매크로를 거치지 않는다
        .addr @st
        iny
        lda s_cmd+2
        beq *+5
        .byte $4C             ; jmp, 번역 매크로를 거치지 않는다
        .addr @st
@tone:  lda v_key,x             ; 음악의 음: 곡선과 놓은 뒤의 감쇠
        bmi @quiet
        bne @hold
        ldy t_ins,x
        clc
        lda v_rl,x
        adc I_REL,y
        sta v_rl,x
        bcc @hold
        inc v_rh,x
        lda v_rh,x
        cmp #2                  ; 64단계 = 들리지 않는다
        bcc @hold
        lda #$FF
        sta v_key,x
@quiet: cla
        bra @vol
@hold:  lda v_n,x
        beq @lev                ; 마지막 값은 계속
        dec v_n,x
        bne @lev
        lda v_el,x
        sta z:sp
        lda v_eh,x
        sta z:sp+1
        lda (sp)
        sta v_att,x
        ldy #1
        lda (sp),y
        sta v_n,x
        clc
        lda z:sp
        adc #2
        sta v_el,x
        bcc @lev
        inc v_eh,x
@lev:   lda v_rh,x              ; 놓은 뒤의 감쇠 / 8
        lsr a
        lda v_rl,x
        ror a
        lsr a
        lsr a
        clc
        adc v_att,x
        clc
        adc fade_a
        sta z:sq
        lda t_vol,x
        lsr a
        clc
        adc z:sq
        sta z:sq
        ldy t_ins,x
        sec
        lda I_LEV,y
        sbc z:sq
        bcc @quiet
        cmp #32
        bcc :+
        lda #31
:       pha
        lda I_WAVE,y
        jsr setwave
        cpx #4
        bcc :+
        stz a:PSG_NOISE
:       lda v_pl,x
        sta a:PSG_FLO
        lda v_ph,x
        sta a:PSG_FHI
        pla
@vol:   cmp c_vol,x             ; 음량이 같으면 쓰지 않는다
        beq @r
        sta c_vol,x
        cmp #0
        beq :+
        ora #$80
:       sta a:PSG_CTL
@r:     rts
@st:    lda s_vol,y             ; 스트림 Y
        bmi @noise
        lda s_wav,y
        phy
        jsr setwave
        ply
        stz a:PSG_NOISE
        lda s_pl,y
        sta a:PSG_FLO
        lda s_ph,y
        sta a:PSG_FHI
        lda s_vol,y
        bra @vol
@noise: lda s_pl,y
        ora #$80
        sta a:PSG_NOISE
        lda s_vol,y
        and #$1F
        bra @vol
; 채널 X에 파형 A를 넣는다(이미 있으면 그대로)
setwave:cmp c_wave,x
        beq @r
        sta c_wave,x
        stz z:sp+1
        asl a                   ; * 32
        rol z:sp+1
        asl a
        rol z:sp+1
        asl a
        rol z:sp+1
        asl a
        rol z:sp+1
        asl a
        rol z:sp+1
        clc
        adc #<S_WAVE
        sta z:sp
        lda z:sp+1
        adc #>S_WAVE
        sta z:sp+1
        lda #$40                ; 쓰기 위치를 처음으로
        sta a:PSG_CTL
        stz a:PSG_CTL
        cly
:       lda (sp),y
        sta a:PSG_WAVE
        iny
        cpy #32
        bne :-
        lda #$FF                ; 채널을 껐으므로 음량을 다시 쓴다
        sta c_vol,x
@r:     rts
