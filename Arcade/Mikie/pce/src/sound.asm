; 소리: 아케이드의 사운드 CPU(Z80) 프로그램 src/sound 를 손으로 옮긴 것. 타이머 인터럽트마다 snd_tick 한 번(초당 874번, 아케이드의 메인 루프와 같다)
; 곡 자료와 음높이 표는 사운드 ROM(8 KB)을 $6000-$7FFF에 그대로 두고 읽는다: 원래 주소 | $6000
; 사운드 CPU의 RAM $4000-$40B3은 제로 페이지 snd_ram 에 같은 차례로 있다. 채널 기록은 "snd_ram + 항목, X"로 읽는다(X = 기록의 자리)
; SN76489 두 개(sn2 = 슬롯 1-3, sn1 = 슬롯 4-6)의 레지스터를 snd_reg, snd_vol 에 흉내 내고, 틱의 끝에 바뀐 채널만 PSG로 보낸다
S       = snd_ram
CUR     = S + $0C               ; 처리 중인 슬롯 1-6
STOPREQ = S + $0D               ; 되풀이를 끝내라는 요청(명령 $3F)
SEQ     = S + $86               ; 곡 표의 색인
T_PL    = snd_reg               ; 톤 주기, 슬롯마다: 아래 바이트
T_PH    = snd_reg + 6           ; 위 2비트
DIRTY   = S + $87               ; 슬롯마다 한 비트: 이번 틱에 바뀌었다(비트 0 = 슬롯 1)
V_NOISE = snd_vol + 6           ; 잡음의 감쇠: +6 = sn2, +7 = sn1
; 사운드 ROM의 표
KEYS_SN1= $65B7                 ; 조 번호 -> 음높이 표. sn1은 클록이 절반이라 표가 다르다
KEYS_SN2= $65D1
NOISES  = $66DF                 ; 음색 2의 잡음 높이
FX_TBL  = $688C                 ; 효과음 $01-$0A, $15-$20의 곡 포인터 두 개씩
SONG4   = $68E4                 ; 4채널 음악 $21-$29
SONG6   = $692C                 ; 6채널 음악 $2A-$2F

        .segment "SNDCODE"
; ---------------------------------------------------------------- 한 틱
snd_tick:
@cmd:   ldx snd_r               ; 메인 프로그램이 보낸 명령을 모두 받는다
        cpx snd_w
        beq @run
        lda snd_buf,x
        pha
        inx
        txa
        and #7
        sta snd_r
        pla
        jsr receive
        bra @cmd
@run:   lda #1                  ; 슬롯 1부터 6까지
@slot:  sta z:CUR
        dec a
        asl a
        tax
        ldy z:S,x               ; 명령 번호
        lda z:S+1,x             ; 진행 중인가
        bne @upd
        tya                     ; 새 명령: 시작 루틴. 0을 돌려주면 진행 중으로 표시한다
        asl a
        tax
        jsr @start
        tay
        bne @free
        lda z:CUR
        asl a
        tax
        lda #1
        sta z:S-1,x
        bra @next
@upd:   tya                     ; 진행 중: 갱신 루틴. 0이 아니면 끝난 소리다
        beq @next
        asl a
        tax
        jsr @update
        tay
        beq @next
@free:  lda z:CUR               ; 슬롯을 비운다
        dec a
        asl a
        tax
        stz z:S,x
        stz z:S+1,x
@next:  lda z:CUR
        inc a
        cmp #7
        bne @slot
        jmp output
@start: jmp (start_tbl,x)
@update:jmp (update_tbl,x)

; ---------------------------------------------------------------- 명령을 받는다. 번호가 큰 소리가 우선한다
; $00 모두 정지, $01-$0A와 $15-$20 효과음(슬롯 1, 6), $0B-$14 두 채널 효과음(홀수만), $21-$29 4채널 음악(슬롯 2-5),
; $2A-$2F 6채널 음악, $3F 되풀이 끝내기
receive:cmp #0
        beq stop_all
        and #$3F
        sta z:st0_
        cmp #$3F
        beq @loop
        cmp #$37
        bcs @r
        cmp #$0B
        bcc @low
        cmp #$15
        bcc @pair
        cmp #$21
        bcs @music
        sbc #$0B - 1            ; 여기서 캐리 = 0: $15-$20 -> 색인 10-21
        bra @fx
@low:   dec a
@fx:    clx                     ; 슬롯 1
@claim: sta z:SEQ
        lda z:st0_
        cmp z:S,x
        beq @again              ; 같은 번호이면 처음부터 다시
        bcc @r                  ; 더 큰 번호가 울리는 중이면 무시
        sta z:S,x
@again: stz z:S+1,x
@r:     rts
@music: cmp #$2A
        bcs @six
        sbc #$21 - 1
        ldx #2                  ; 4채널 음악은 슬롯 2부터. 슬롯 1과 6은 효과음에 남겨 둔다
        bra @claim
@six:   cmp #$30
        bcs @r
        sbc #$2A - 1
        bra @fx
@loop:  lda z:S                 ; $3F: 음악 $2A가 울리는 중일 때만
        cmp #$2A
        bne @r
        lda #$3F
        sta z:STOPREQ
        rts
@pair:  lsr a                   ; 짝수 번호는 혼자 쓸 수 없다
        bcc @r
        lda z:st0_
        cmp z:S
        beq @both
        bcc @r
        sta z:S
        inc a                   ; 둘째 채널 = 다음 번호, 슬롯 6
        sta z:S+10
@both:  stz z:S+1
        stz z:S+11
        rts
stop_all:                       ; 슬롯을 비운다. 톤은 명령 0의 시작 루틴이 이번 틱에 끈다
        ldx #13
@l:     stz z:S,x
        dex
        bpl @l
        lda #15
        sta V_NOISE
        sta V_NOISE+1
        smb2 DIRTY
        smb5 DIRTY
        rts

; ---------------------------------------------------------------- 칩에 쓰기. X는 그대로, Y는 바뀐다
set_tone:                       ; sp1 = 주기 10비트 -> 지금 슬롯의 톤
        ldy z:CUR
        lda z:sp1
        sta T_PL-1,y
        lda z:sp1+1
        and #3
        sta T_PH-1,y
mark:   lda slot_bit-1,y
        tsb z:DIRTY
        rts
set_volume:                     ; A = $90-$9F(감쇠 0-15) -> 지금 슬롯의 톤
        and #$0F
        ldy z:CUR
        sta snd_vol-1,y
        bra mark
set_noise_volume:               ; A = $90-$9F -> 슬롯 3은 sn2, 6은 sn1의 잡음. 원작은 다른 슬롯이면 엉뚱한 톤에 쓴다
        and #$0F
        phx
        ldy z:CUR
        ldx nvol_idx-1,y
        sta snd_vol,x
        plx
        lda nvol_bit-1,y
        tsb z:DIRTY
        rts
slot_bit:.byte 1, 2, 4, 8, 16, 32
nvol_idx:.byte 1, 2, 6, 0, 1, 7
nvol_bit:.byte 2, 4, 4, 1, 2, 32

mute_slot:                      ; 명령 0의 시작 루틴: 지금 슬롯의 톤을 끄고, 슬롯 3과 6은 잡음도 끈다
        lda #$9F
        jsr set_volume
        ldy z:CUR
        cpy #3
        beq @n
        cpy #6
        bne ok
@n:     lda #$9F
        jsr set_noise_volume
ok:     cla                     ; 0 = 계속
        rts
done:   lda #$FF                ; $FF = 끝, 슬롯을 비운다
        rts
mute_noise2:                    ; sn2의 잡음을 끈다
        lda #15
        sta V_NOISE
        smb2 DIRTY
        rts

; ---------------------------------------------------------------- 음악과 효과음의 시작
; sp1 = 포인터 표의 항목, X = 첫 채널 기록, Y = 채널 수. 기록 15바이트를 초기화하고 곡 포인터를 넣는다
load:   sty z:st1_
        cly
@rec:   lda #1                  ; +0과 +1이 1: 첫 틱에 바로 첫 자료를 읽는다
        sta z:S,x
        sta z:S+1,x
        lda (sp1),y
        iny
        sta z:S+2,x
        lda (sp1),y
        iny
        sta z:S+3,x
        phy
        ldy #11                 ; 나머지 11바이트는 0
@z:     stz z:S+4,x
        inx
        dey
        bne @z
        inx
        inx
        inx
        inx
        ply
        dec z:st1_
        bne @rec
        rts
.macro  songptr base, size      ; sp1 = base + 색인 x size
        lda z:SEQ
        asl a
        asl a
        .if size = 8
        asl a
        .elseif size = 12
        sta z:sp1
        asl a
        clc
        adc z:sp1
        .endif
        clc
        adc #<base
        sta z:sp1
        cla
        adc #>base
        sta z:sp1+1
.endmacro
start_song6:                    ; $2A-$2F: 슬롯 1은 이 명령이, 슬롯 2-6은 내부 명령 $31-$35가 맡는다
        songptr SONG6, 12
        ldx #$0E
        ldy #6
        jsr load
        ldx #2
        ldy #5
        lda #$31
fill:   sta z:S,x               ; 슬롯 Y개에 명령 A, A + 1, ...
        stz z:S+1,x
        inx
        inx
        inc a
        dey
        bne fill
start_channel:                  ; 내부 명령 $30, $32-$35
        jsr mute_noise2
        cla
        rts
start_song4_tone:               ; $21, $23, $24, $27, $28: 슬롯 3-5 = $31-$33
        jsr load_song4
        ldx #4
        ldy #3
        lda #$31
        bra fill
start_song4_noise:              ; $22, $25, $26, $29: 슬롯 3은 백색 잡음을 쓰는 $36
        jsr load_song4
        lda #$36
        sta z:S+4
        stz z:S+5
        ldx #6
        ldy #2
        lda #$32
        bra fill
load_song4:
        songptr SONG4, 8
        ldx #$0E
        ldy #4
        jmp load
start_fx2:                      ; $01-$0A, $15-$20: 슬롯 6은 내부 명령 $30. 효과음 전용 기록 두 개를 쓴다
        songptr FX_TBL, 4
        ldx #$68
        ldy #2
        jsr load
        lda #$30
        sta z:S+10
        stz z:S+11
        bra start_channel
; 내부 명령 $31, $36은 잡음의 종류(주기, 백색)를 정한다. 실제로 잡음을 쓰는 곡은 모두 $36이므로 PSG의 백색 잡음이면 된다
start_noise = ok

; ---------------------------------------------------------------- 곡 연주. X = 채널 기록
; +0 음의 남은 길이($FF = 곡 끝) +1 틱 +2/3 곡 포인터 +4/5 음높이 표 +6 시작 음량 +7 음량 +8 감쇠 방식(0 한 칸 걸러, 1 없음, 2 매 칸)
; +9 1 = 주기를 1 낮춤 +A 음색(0 톤, 1-3 잡음) +B 한 칸의 틱 +C 남은 되풀이 +D 되풀이 중 +E 조
update_rec1:  ldx #$0E
        bra update
update_rec2:  ldx #$1D
        bra update
update_rec3:  ldx #$2C
        bra update
update_rec4:  ldx #$3B
        bra update
update_rec5:  ldx #$4A
        bra update
update_rec6:  ldx #$59
        bra update
update_fxrec2:ldx #$77
        bra update
update_fxrec1:ldx #$68
update: lda z:S,x
        cmp #$FF                ; 끝난 채널: $FF를 돌려주어 슬롯을 비우게 한다
        beq @r
        dec z:S+1,x             ; 틱 카운터가 0이 될 때마다 한 칸
        bne @cont
        jsr step
@cont:  cla
@r:     rts
step:   lda z:S+$0B,x
        sta z:S+1,x
        lda z:S+$0A,x
        beq @tone
        cmp #2
        beq @pitched
        lda #$9F                ; 음색 1, 3: 타악기처럼 매 칸 두 단계씩 줄인다. 톤은 잡음의 높이만 정하고 소리는 없다
        jsr set_volume
        lda z:S+7,x
        clc
        adc #2
        bra @nstore
@pitched:                       ; 음색 2: 두 칸 걸러 한 단계씩
        lda #$9F
        jsr set_volume
        lda z:S,x
        and #2
        bne @nnote
        lda z:S+7,x
        inc a
@nstore:cmp #$A0
        bcs @nnote
        sta z:S+7,x
        jsr set_noise_volume
@nnote: dec z:S,x
        beq :+
        rts
:       lda #$9F                ; 음이 끝나면 잡음을 끈다
        jsr set_noise_volume
        jmp next_event
@tone:  lda z:S+8,x
        beq @every2
        cmp #1
        beq @note
        bra @decay
@every2:lda z:S,x               ; 방식 0: 남은 길이가 짝수일 때만
        lsr a
        bcs @note
@decay: lda z:S+7,x
        inc a
        cmp #$A0
        bcs @note
        sta z:S+7,x
        jsr set_volume
@note:  dec z:S,x
        beq next_event
        rts

; 다음 곡 자료. 비트 7-5가 0이면 명령(처리하고 다시 여기로), 아니면 음표
next_event:
        lda z:S+2,x
        sta z:sp0
        lda z:S+3,x
        ora #$60
        sta z:sp0+1
next_ptr:
        lda (sp0)
        sta z:st0_
        and #$1F
        jeq rest
        lda z:st0_
        cmp #$20
        jcs play_note
        inc z:sp0               ; 매개변수를 가리킨다
        bne :+
        inc z:sp0+1
:       asl a
        tay
        lda cmd_tbl-2,y
        sta z:sp1
        lda cmd_tbl-1,y
        sta z:sp1+1
        cpy #$11 * 2            ; 되풀이 명령은 진행 상태를 먼저 본다
        bcc cmd_go
        cpy #$19 * 2
        beq cmd_go
        lda z:S+$0C,x           ; 남은 횟수가 있으면 줄이고 되돌아간다
        bne repeat
        lda z:S+$0D,x           ; 횟수는 0이고 되풀이 중이면 마쳤다
        beq cmd_go
        stz z:S+$0D,x
skip2:  inc z:sp0               ; 주소를 건너뛴다
        bne cmd_done
        inc z:sp0+1
cmd_done:                       ; 매개변수 하나를 건너뛰고 다음 자료로
        inc z:sp0
        bne cmd_done0
        inc z:sp0+1
cmd_done0:                      ; 매개변수가 없는 명령의 끝
        lda z:sp0
        sta z:S+2,x
        lda z:sp0+1
        and #$1F
        sta z:S+3,x
        bra next_ptr
cmd_go: jmp (sp1+R)

c_repeat:                       ; $11-$18 주소: 1-8번 되돌아간다
        tya
        lsr a
        and #$0F
        sta z:S+$0D,x
repeat: dec a
        sta z:S+$0C,x
jump:   lda (sp0)               ; 곡 포인터를 옮긴다
        sta z:S+2,x
        ldy #1
        lda (sp0),y
        sta z:S+3,x
        bra next_event
c_loop: lda z:STOPREQ           ; $09 주소: 끝내기 요청이 없으면 그 주소로
        beq jump
        bra skip2
c_key:  lda (sp0)               ; $01 n: 조. $20 = 4 올림, $21 = 4 내림
        cmp #$20
        beq @up
        cmp #$21
        bne @set
        lda z:S+$0E,x
        sec
        sbc #4
        bra @set
@up:    lda z:S+$0E,x
        clc
        adc #4
@set:   sta z:S+$0E,x
        asl a
        tay
        lda z:CUR
        cmp #4
        bcs @sn1
        lda KEYS_SN2,y
        sta z:S+4,x
        lda KEYS_SN2+1,y
        bra @hi
@sn1:   lda KEYS_SN1,y
        sta z:S+4,x
        lda KEYS_SN1+1,y
@hi:    sta z:S+5,x
        bra cmd_done
c_tempo:lda (sp0)               ; $02 n: 한 칸의 틱 수
        sta z:S+$0B,x
        sta z:S+1,x
        bra cmd_done
c_timbre:
        lda (sp0)               ; $03 n: 음색
        sta z:S+$0A,x
        bra cmd_done
c_decay:lda decays-4*2,y        ; $04-$06: 감쇠 방식
        sta z:S+8,x
        bra cmd_done0
decays: .word 1, 0, 2
c_detune:                       ; $07 켬, $08 끔: 주기를 1 낮춰 다른 채널과 살짝 어긋나게
        lda decays-7*2,y
        sta z:S+9,x
        jmp cmd_done0
c_vol:  tya                     ; $0A-$0F: 시작 음량 = 감쇠 5-0, $10 = 무음
        lsr a
        cmp #$10
        beq @off
        eor #$9F                ; $9F - 번호
        bra @set
@off:   lda #$9F
@set:   sta z:S+6,x
        sta z:S+7,x
        jmp cmd_done0
c_end:  lda #$9F                ; $19: 곡 끝. 다음 틱에 슬롯이 비워진다
        jsr set_volume
        lda #$FF
        sta z:S,x
        rts
cmd_tbl:.addr c_key, c_tempo, c_timbre, c_decay, c_decay, c_decay, c_detune, c_detune, c_loop
        .addr c_vol, c_vol, c_vol, c_vol, c_vol, c_vol, c_vol
        .addr c_repeat, c_repeat, c_repeat, c_repeat, c_repeat, c_repeat, c_repeat, c_repeat, c_end

rest:   jsr note_length         ; 음 번호 0: 톤은 앞 음을 이어 가고 잡음은 쉰다
        lda z:S+$0A,x
        beq event_done
        lda #$9F
        sta z:S+7,x
        jsr set_volume
        lda #$9F
        jsr set_noise_volume
event_done:
        clc
        lda z:sp0
        adc #1
        sta z:S+2,x
        lda z:sp0+1
        adc #0
        and #$1F
        sta z:S+3,x
        rts
play_note:
        jsr note_length
        lda z:st0_
        and #$1F
        tay                     ; 음 번호, 1부터
        stz z:sp1+1
        lda z:S+$0A,x
        beq @tone
        cmp #2
        beq @pitched
        cmp #1
        beq @low
        lda #$01                ; 음색 3: 가장 높은 잡음
        bra @noise
@low:   lda #$18                ; 음색 1: 낮은 잡음
        bra @noise
@pitched:
        lda NOISES-1,y
@noise: sta z:sp1
        jsr set_tone            ; 톤 2의 주기가 잡음의 높이를 정한다
        lda z:S+6,x
        sta z:S+7,x
        jsr set_noise_volume
        bra event_done
@tone:  dey
        tya
        asl a
        tay
        lda z:S+4,x             ; 지금 조의 음높이 표
        sta z:sp1
        lda z:S+5,x
        ora #$60
        sta z:sp1+1
        lda (sp1),y
        pha
        iny
        lda (sp1),y
        sta z:sp1+1
        pla
        sta z:sp1
        lda z:S+9,x
        beq @play
        lda z:sp1               ; 주기 - 1
        bne :+
        dec z:sp1+1
:       dec z:sp1
@play:  jsr set_tone
        lda z:S+6,x
        sta z:S+7,x
        jsr set_volume
        bra event_done
note_length:                    ; 자료의 비트 7-5 -> 1, 2, 4, ... 64칸
        lda z:st0_
        lsr a
        lsr a
        lsr a
        lsr a
        lsr a
        tay
        lda lengths,y
        sta z:S,x
        rts
lengths:.byte $80, 1, 2, 4, 8, 16, 32, 64

; ---------------------------------------------------------------- 코드로 만드는 효과음 $0B-$14. X = 변수의 자리. 짝수 번호는 슬롯 6의 둘째 채널
; $0F-$12: 음을 조이며 사라진다. +0 단계의 시작 주기, +1 주기, +2 음량
fx0f_s: ldx #$89
        bra c0
fx10_s: ldx #$8E
c0:     lda #$C0
        bra sweep
fx11_s: ldx #$93
        bra e0
fx12_s: ldx #$98
e0:     lda #$E0
sweep:  sta z:S,x
        stz z:S+1,x
        lda #$90
        sta z:S+2,x
        jsr set_volume
        stz z:sp1               ; 첫 음은 주기 $200
        lda #2
        bra tone_hi
fx0f_u: ldx #$89
        bra s64
fx10_u: ldx #$8E
s64:    dec z:S+1,x             ; 매 틱 1씩 줄고 64틱마다 칩에 쓴다. $80이 되면 다음 단계
        lda z:S+1,x
        cmp #$80
        beq s64_next
        tay
        and #$3F
        bne fx_ok
tone_y: sty z:sp1
        cla
tone_hi:sta z:sp1+1
fx_tone:jsr set_tone
fx_ok:  cla
        rts
s64_next:
        lda z:S,x
        sec
        sbc #8                  ; 단계마다 8씩 짧게
sweep_next:
        sta z:S,x
        sta z:S+1,x
        inc z:S+2,x
        lda z:S+2,x
        cmp #$98                ; 여덟 단계면 끝
        beq fx_end
fx_vol: jsr set_volume
        cla
        rts
fx_end: lda #$FF
        rts
fx11_u: ldx #$93
        bra s32
fx12_u: ldx #$98
s32:    dec z:S+1,x             ; 32틱마다, 단계마다 10씩 짧게
        lda z:S+1,x
        cmp #$80
        beq @next
        tay
        and #$1F
        bne fx_ok
        bra tone_y
@next:  lda z:S,x
        sec
        sbc #$0A
        bra sweep_next

; $0D, $0E: 높은 음에서 내려갔다가 낮은 음에서 올라온다. +0 남은 시간, +1/+2 주기
fx0d_s: ldx #$9B
        bra slide
fx0e_s: ldx #$9E
slide:  lda #$38
        sta z:S+1,x
        stz z:S+2,x
        sta z:sp1
        stz z:sp1+1
        jsr set_tone
        lda #$C0
        sta z:S,x
        lda #$90
        bra fx_vol
fx0d_u: ldx #$9B
        bra slide_u
fx0e_u: ldx #$9E
slide_u:dec z:S,x
        beq fx_end
        cly
        lda z:S,x
        cmp #$78
        beq @turn
        bcc @up
        lda #8                  ; 앞쪽: 매 틱 +8
        bra add_period
@turn:  lda #$80                ; 주기를 $180으로 되돌린다(칩에는 다음 틱에)
        sta z:S+1,x
        lda #1
        sta z:S+2,x
        bra fx_ok
@up:    dey                     ; 뒤쪽: 매 틱 -4, 끝 무렵 -2
        cmp #$40
        lda #<-4
        bcs add_period
        lda #<-2
add_period:                     ; 주기(+1/+2) += Y:A, 칩에 쓴다
        clc
        adc z:S+1,x
        sta z:S+1,x
        sta z:sp1
        tya
        adc z:S+2,x
        sta z:S+2,x
        jmp tone_hi

; $13, $14: 뚝뚝 떨어지는 소리를 다섯 번. +0 카운터, +1 음량, +2/+3 주기
fx13_s: ldx #$A1
        bra drop
fx14_s: ldx #$A5
drop:   stz z:S,x
        lda #$90
        sta z:S+1,x
drop_v: jsr set_volume
        lda #$20
        sta z:S+2,x
        stz z:S+3,x
        tay
        jmp tone_y
fx13_u: ldx #$A1
        bra drop_u
fx14_u: ldx #$A5
drop_u: inc z:S,x
        lda z:S,x
        cmp #$61
        beq @again
        bit #$1F                ; 32틱마다 주기에 카운터 값을 더한다
        jne fx_ok
        cly
        inx                     ; 주기가 +2에 있다
        bra add_period
@again: stz z:S,x
        inc z:S+1,x
        lda z:S+1,x
        cmp #$95
        jeq fx_end
        bra drop_v

; $0B, $0C: 짧은 음을 묶음으로. +0 남은 시간, +1 남은 음, +2 남은 묶음, +3/+4 주기
; 원작은 남은 음이 짝수일 때 다른 음을 내고 마지막 묶음만 음을 8개로 하려 했으나, 비교 직전에 플래그($1D85의 DEC L)와 A($1DAF의
; CALL set_volume)가 바뀌어 그 갈래로 가지 않는다. 들리는 결과를 그대로 옮긴다
fx0c_s: ldx #$AE
        lda #$18
        sta z:sp1
        stz z:sp1+1
        jsr set_tone
        lda #$18
        bra bell
fx0b_s: ldx #$A9
        lda #$30
bell:   sta z:S+3,x
        stz z:S+4,x
        lda #1                  ; 첫 묶음은 음 하나, 작은 음량
        sta z:S+1,x
        lda #5
        sta z:S+2,x
        lda #$20
        sta z:S,x
        lda #$9A
        jmp fx_vol
fx0c_u: ldx #$AE
        bra bell_u
fx0b_u: ldx #$A9
bell_u: dec z:S,x
        beq @note
        lda z:S,x
        and #3                  ; 4틱마다 주기 -2
        bne @ok
        ldy #$FF
        lda #<-2
        inx                     ; 주기가 +3에 있다
        inx
        jmp add_period
@ok:    cla
        rts
@end:   lda #$FF
        rts
@note:  lda #$20                ; 다음 음: 32틱
        sta z:S,x
        dec z:S+1,x
        beq @group
        lda #$40
        bra @per
@group: cpx #$AE                ; 둘째 채널은 첫 음에서 끝난다(원작의 버그)
        beq @end
        dec z:S+2,x
        beq @end
        lda #4
        sta z:S+1,x
        lda #$30
@per:   sta z:S+3,x             ; 칩에는 다음 갱신에서 쓴다
        stz z:S+4,x
        lda #$90
        jmp fx_vol

start_tbl:                      ; 명령 $00-$36의 시작 루틴
        .addr mute_slot
        .repeat 10
        .addr start_fx2
        .endrepeat
        .addr fx0b_s, fx0c_s, fx0d_s, fx0e_s, fx0f_s, fx10_s, fx11_s, fx12_s, fx13_s, fx14_s
        .repeat 12
        .addr start_fx2
        .endrepeat
        .addr start_song4_tone, start_song4_noise, start_song4_tone, start_song4_tone, start_song4_noise
        .addr start_song4_noise, start_song4_tone, start_song4_tone, start_song4_noise
        .repeat 6
        .addr start_song6
        .endrepeat
        .addr start_channel, start_noise, start_channel, start_channel, start_channel, start_channel, start_noise
update_tbl:                     ; 갱신 루틴
        .addr ok
        .repeat 10
        .addr update_fxrec1
        .endrepeat
        .addr fx0b_u, fx0c_u, fx0d_u, fx0e_u, fx0f_u, fx10_u, fx11_u, fx12_u, fx13_u, fx14_u
        .repeat 12
        .addr update_fxrec1
        .endrepeat
        .repeat 15
        .addr update_rec1
        .endrepeat
        .addr update_fxrec2, update_rec2, update_rec3, update_rec4, update_rec5, update_rec6, update_rec2

; ---------------------------------------------------------------- 바뀐 슬롯을 PSG로
; PSG의 톤 = 3579545 / (32 x 주기). sn2는 같은 클록이라 주기를 그대로, sn1은 절반이라 두 배로 쓴다. 파형은 네모꼴이다
; 잡음은 슬롯 3만 쓴다. sn2의 잡음은 초당 111861 / 주기 번, PSG는 55930 / (31 - n) 번 바뀌므로 31 - n = 주기 / 2
output: ldx #5
@ch:    lda slot_bit,x          ; (HuC6280의 TRB는 지운 뒤의 값으로 Z를 정하므로 먼저 AND로 본다)
        and z:DIRTY
        beq @next
        trb z:DIRTY
        lda psg_ch,x
        sta a:PSG_SEL
        cpx #2
        bne @tone
        lda V_NOISE
        cmp #15
        bcs @quiet
        pha
        lda T_PL,x
        lsr a
        bne :+
        inc a
:       cmp #31
        bcc :+
        lda #31                 ; 이보다 낮은 잡음은 낼 수 없다
:       eor #$9F                ; $80 | (31 - 값)
        sta a:PSG_NOISE
        ply
        bra @vol
@quiet: stz a:PSG_NOISE
@tone:  lda T_PH,x
        sta z:st1_
        lda T_PL,x
        bne :+
        ldy z:st1_              ; SN76489의 주기 0은 $400이다
        bne :+
        ldy #4
        sty z:st1_
:       cpx #3
        bcc :+
        asl a
        rol z:st1_
:       sta a:PSG_FLO
        lda z:st1_
        sta a:PSG_FHI
        ldy snd_vol,x
@vol:   lda psg_vol,y
        sta a:PSG_CTL
@next:  dex
        bpl @ch
        rts
psg_ch: .byte 0, 1, 4, 2, 3, 5  ; 슬롯 3은 잡음을 낼 수 있는 채널 4
psg_vol:                        ; 감쇠 0-15(한 단계 2 dB) -> 채널 켬 + 음량(한 단계 1.5 dB)
        .repeat 15, i
        .byte $80 | (31 - (i * 4 + 1) / 3)
        .endrepeat
        .byte 0

        .segment "NATIVE"
snd_init:                       ; 네모 파형을 여섯 채널에 넣고 타이머를 켠다
        lda #$FF
        sta a:PSG_MAIN
        stz a:PSG_LFO
        ldx #5
@c:     stx a:PSG_SEL
        lda #$40                ; 파형의 쓰기 위치를 처음으로
        sta a:PSG_CTL
        stz a:PSG_CTL
        ldy #32
@w:     cla
        cpy #17
        bcc :+
        lda #31
:       sta a:PSG_WAVE
        dey
        bne @w
        stz a:PSG_NOISE
        lda #$FF
        sta a:PSG_PAN
        dex
        bpl @c
        ldx #7
        lda #15
@v:     sta snd_vol,x
        dex
        bpl @v
        lda #7                  ; 1024 x 8 사이클 = 초당 874번: 아케이드의 4096 클록(3.58 MHz)과 같다
        sta a:TIM_CNT
        lda #1
        sta a:TIM_CTL
        rts
