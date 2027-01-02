; 사운드 드라이버. 원본 뱅크 14의 snd_request(9400h), snd_tick(9497h)을 옮긴 것.
; 채널 구조체와 변수는 원본과 같은 자리($22xx = C0xxh)에 두고, 자료는 원본의 뱅크 14·15를
; 같은 주소($8000~$BFFF)에 띄워 읽는다. PSG 레지스터는 가상 레지스터(psg)에 쓴 뒤 snd_out이 PC 엔진 PSG로 바꾼다.
; 부르는 쪽이 인터럽트를 막고 $8000/$A000 창에 자료 뱅크를 올려 둔다. X = 채널 구조체의 위치(0, 20h, 40h, 60h).
.segment "ZEROPAGE"
sP:     .res 2          ; HL: 시퀀스를 읽는 위치
sC:     .res 1          ; C: 1/3/5 = PSG A/B/C, 7 = 효과음 채널
sB:     .res 1
sD:     .res 1
sE:     .res 1
sT:     .res 1
sTn:    .res 1
sX:     .res 1          ; snd_tick이 도는 채널
sN:     .res 1
psg:    .res 14         ; R0~R13
sEnvT:  .res 1          ; 1 = R13에 썼음 (포락선 다시 시작)
sEnvA:  .res 2          ; 포락선 진행 (정수부 = 단계)
sEnvL:  .res 1          ; 포락선이 정한 음량 0~15
sEnvS:  .res 1          ; 1 = 소리로 들리는 빠른 되풀이 포락선
sNoi:   .res 1
.exportzp psg, sEnvT

CHB = $2210
ch0_id   = $2212
; 채널 구조체의 칸 (원본과 같음):
;   +00 남은 틱       +01 음의 길이      +02 사운드 번호     +03/04 읽기 위치
;   +05 믹서와 포락선 +06 박자 단위      +07 시작 음량       +08 지금 음량
;   +09 옥타브        +0A 감쇠 카운터    +0B 반복 횟수       +0C 감쇠 시간 d
;   +0D 릴리스 틱 r   +0E 1 = 음악 모드  +0F bit0 비브라토 시작, bit2 비브라토, bit3 디튠
;   +10 리듬 세트     +11/12 타악의 위치 +13 타악의 남은 틱  +14 타악 단계의 길이
;   +15/16 톤 주기    +17 낼 음량        +18/19 돌아갈 위치  +1A~1C 비브라토 카운터, 방향, 값
ch2_id   = $2252            ; 채널 구조체 (채널마다 20h바이트)
ch3_id   = $2272            ; 채널 0에서 울리는 번호
mixer    = $22F0
resume   = $22F1            ; 채널 3 = 효과음
savelock = $22F2            ; PSG R7에 쓸 값
restored = $22F3            ; 1 = 보관한 음악을 되살려라
fadenext = $22F4            ; 1 = 보관해 둔 것을 덮지 않음
fadetick = $22F5            ; 이번 틱에 되살렸음
fadeatt  = $22F6            ; 페이드가 끝나면 낼 소리
snd_hold = $22F7            ; 페이드의 틱 수
SND_TAB  = $9C47        ; 원본 자료 뱅크 안의 표
RHY_TAB  = $9974            ; 1 = 새 음을 내지 않음
NOTE_TAB = $9854

.macro INCP
    inc sP                  ; 사운드 번호 → 시퀀스 주소 (번호 1부터)
    bne *+4                 ; 리듬 세트 표
    inc sP+1                ; 한 옥타브 12음의 톤 주기
.endmacro

.segment "OV_SYS"
snd_request:                    ; A = 사운드 번호
    sta sC                  ; 번호를 보관
    lda savelock            ; 이미 잠근 상태면 다시 보관하지 않는다
    bne @go
    lda sC
    cmp #$70                    ; 70h: 지금의 음악을 보관, 4Ch: 보관하고 잠금
    beq @save
    cmp #$4C
    bne @go
    lda #1
    sta savelock
@save:
    tii CHB, $2290, $60     ; 음악 채널 셋을 옆에 보관
    stz resume
@go:
    clx                     ; 첫 채널 0, 채널 수 1부터
    ldy #1
    lda sC
    cmp #$37                ; 37h보다 작으면 효과음
    bcc @fx
    cmp #$70                ; 70h 이상은 채널 넷
    bcc :+
    iny
:   iny                     ; 음악은 채널 셋
    iny
    cmp #$52                ; 52h 이상의 음악은 효과음도 끈다
    bcc @set
    stz ch3_id
    bra @set
@fx:
    ldx #$60                ; 효과음은 채널 3
    lda ch2_id              ; 52h 이상의 음악이 울리면 효과음을 받지 않는다
    cmp #$52
    bcs @ret
    lda ch3_id              ; 지금 울리는 효과음의 번호 = 우선순위
    sta sE
    ldy ch0_id
    cpy #$43                ; 음악 43h가 울릴 때 효과음 0Dh는
    bne :+
    cmp #$0D
    bne :+
    lda #$0B                ; 우선순위를 0Bh로 본다
    sta sE
:   ldy #1
    lda sC
    cmp sE                  ; 지금 것보다 번호가 작으면 무시
    bcc @ret
@set:
    sty sN
    lda sC                  ; 주소 표의 자리 = SND_TAB + 번호 x 2
    asl a
    clc
    adc #<SND_TAB
    sta sP
    lda #>SND_TAB
    adc #0
    sta sP+1
@l: lda #1                  ; 남은 틱 1: 다음 틱에 첫 명령을 읽는다
    sta CHB+$00,x
    sta CHB+$0E,x           ; 음악 모드로 시작
    lda sC
    sta CHB+$02,x
    lda (sP)                ; 채널마다 시퀀스가 하나씩 이어진다
    sta CHB+$03,x
    INCP
    lda (sP)
    sta CHB+$04,x
    INCP
    stz CHB+$0B,x           ; 반복, 비브라토, 리듬, 돌아갈 주소를 지운다
    stz CHB+$0F,x
    stz CHB+$10,x
    stz CHB+$19,x
    txa
    clc                     ; 다음 채널
    adc #$20
    tax
    dec sN
    bne @l
@ret:
    rts

; 사운드의 한 틱. 귀선마다 한 번 (초당 60번)
snd_tick:
    lda mixer
    sta psg+7
    stz restored
    lda resume              ; 되살리라는 요청이 있으면
    beq :+
    tii $2290, CHB, $60     ; 보관한 세 채널을 되돌린다
    stz resume
    stz savelock
    lda #1                  ; 이번 틱에는 PSG를 모두 다시 쓴다
    sta restored
:   lda fadenext            ; 페이드아웃 중이면 진행
    beq :+
    jsr fade_step
:   clx
    lda #1                  ; 채널 0 = PSG A
    sta sC
@l: stx sX
    lda CHB+$02,x           ; 쉬는 채널인가
    beq @idle
    jsr ch_step
    bra @n
@idle:
    lda sC
    cmp #7                  ; 효과음 채널은 쉬면 그만
    beq @n
    jsr end_or_return       ; 쉬는 음악 채널은 무음을 쓴다
@n: lda sX
    lsr a                   ; X / 16 = 0, 2, 4, 6
    lsr a
    lsr a
    lsr a
    clc
    adc #3
    sta sC                      ; C += 2
    lda sX
    clc
    adc #$20
    tax
    bpl @l                  ; 채널 0~3
    rts

; 채널 하나의 한 틱. X = 채널, sC = 1, 3, 5, 7
ch_step:
    lda CHB+$0E,x           ; 음악 모드인가
    beq :+
    jmp music_tick
:   stz CHB+$10,x           ; 효과음은 리듬 세트를 쓰지 않는다
    dec CHB+$00,x           ; 이 단계의 남은 틱
    beq read_cmd
    jmp refresh             ; 이어지는 동안은 되살린 틱에만 다시 쓴다
read_cmd:
    lda CHB+$03,x           ; 시퀀스의 읽기 위치
    sta sP
    lda CHB+$04,x
    sta sP+1
    lda (sP)
    cmp #$FE                ; FEh = 제어 명령, FFh = 끝
    bcc parse
    bne :+
    jmp cmd_FE
:   jmp end_or_return
parse:
    lda CHB+$0E,x
    beq parse_raw
    jmp parse_music

; 효과음과 타악의 한 단계: {20h~2Fh 믹서와 길이}, {10h~1Fh 노이즈 주기}, {음량 | 주기 상위, 주기 하위}
parse_raw:
    lda (sP)
    and #$F0
    cmp #$20                ; 2xh: 소리의 종류와 길이
    bne @noise
    lda (sP)
    sta CHB+$05,x           ; 믹서 비트
    INCP
    lda (sP)                ; 길이
    ldy CHB+$10,x           ; 타악이면 음의 길이를 덮지 않는다
    bne :+
    sta CHB+$01,x
:   sta CHB+$14,x
    INCP
    lda CHB+$05,x
    cmp #$20                ; 20h = 무음
    bne :+
    lda sP                      ; 무음 단계
    bne @d
    dec sP+1
@d: dec sP
    stz sB
    stz sD
    stz sE
    bra @store
:   and #$0C
    cmp #$08                    ; bit3만: 포락선 주기 두 바이트
    bne @noise
    lda (sP)                ; R12: 포락선 주기의 상위
    sta psg+12
    INCP
    lda (sP)                ; R11: 하위
    sta psg+11
    INCP
@noise:
    lda (sP)
    and #$F0
    cmp #$10                ; 1xh: 노이즈 주기
    bne @vol
    lda sC
    cmp #5                  ; 채널 C의 음악은
    bne :+
    lda ch3_id              ; 효과음이 울리면 노이즈를 건드리지 않는다
    bne @ns
:   lda (sP)
    and #$0F
    asl a                   ; x 2 = R6
    sta psg+6
@ns:
    INCP
@vol:
    lda (sP)
    and #$F0                ; 상위 4비트 = 음량
    sta sB
    eor (sP)                ; 하위 4비트 = 톤 주기의 상위
    sta sD
    stz sE
    lda CHB+$05,x
    and #3                  ; 노이즈만이면 톤 주기의 하위가 없다
    cmp #1
    beq @store
    INCP
    lda (sP)                ; 톤 주기의 하위
    sta sE
@store:
    lda CHB+$10,x           ; 타악은 위치를 +11h에 따로 둔다
    beq :+
    INCP
    lda sP
    sta CHB+$11,x
    lda sP+1
    sta CHB+$12,x
    bra @out
:   jsr set_ptr
@out:
    lda sE
    sta CHB+$15,x           ; 톤 주기
    lda sD
    sta CHB+$16,x
    jsr tone_gated
    lda sB
    lsr a
    lsr a
    lsr a
    lsr a
    sta CHB+$17,x           ; 음량
    lda CHB+$10,x
    beq :+
    lda CHB+$14,x
    sta CHB+$13,x           ; 타악: 이 단계의 길이
    jmp vol_gated
:   lda CHB+$01,x           ; 효과음: 단계의 길이를 남은 틱으로
    sta CHB+$00,x
    jmp vol_gated

; 음악 채널의 한 틱: 음의 길이, 타악, 비브라토, 감쇠
music_tick:
    dec CHB+$00,x           ; 음이 끝났으면 다음 음
    bne :+
    jmp read_cmd
:   lda snd_hold            ; 정지 중이면 시간만 간다
    beq :+
    rts
:   lda CHB+$10,x           ; 타악 채널인가
    beq :+
    jmp drum_tick
:   lda CHB+$0F,x
    and #4                  ; bit2 = 비브라토
    beq :+
    jsr vibrato
:   dec CHB+$0A,x           ; 감쇠 카운터
    lda CHB+$0A,x
    cmp CHB+$00,x           ; 남은 틱과 같아지면 줄이기를 쉬고
    bne @dec
    sta sE
    lda CHB+$0D,x           ; 릴리스 틱 안으로 들어오면 다시 줄인다
    cmp sE
    bcs @rel
    jmp refresh
@dec:
    dec CHB+$0A,x           ; 감쇠 중에는 한 틱에 2씩
@rel:
    lda CHB+$08,x           ; 음량을 1 내린다
    dec a
    bmi @ref                ; 이미 0
    sta CHB+$08,x
    sta CHB+$17,x
    jmp vol_gated
@ref:
    jmp refresh

; 비브라토: 10틱 기다린 뒤, 값의 상위 4비트 틱마다 주기를 하위 4비트만큼 더하고 뺀다
vibrato:
    lda CHB+$0F,x
    lsr a                   ; bit0 = 기다리기가 끝남
    bcs @on
    lda CHB+$1A,x
    inc a
    cmp #10
    bcc @st
    inc CHB+$0F,x           ; bit0을 켠다
    cla
@st:
    sta CHB+$1A,x
    rts
@on:
    lda CHB+$1C,x           ; 전환 간격
    lsr a
    lsr a
    lsr a
    lsr a
    sta sE
    lda CHB+$1A,x
    inc a
    cmp sE
    bcc @st
    lda CHB+$1C,x           ; 폭
    and #$0F
    sta sB
    lda CHB+$1B,x           ; 방향을 뒤집는다
    eor #$FF
    sta CHB+$1B,x
    bne @sub
    lda CHB+$15,x           ; 주기를 늘리거나
    clc
    adc sB
    sta CHB+$15,x
    bcc @w
    inc CHB+$16,x
    bra @w
@sub:
    lda CHB+$15,x           ; 줄인다
    sec
    sbc sB
    sta CHB+$15,x
    bcs @w
    dec CHB+$16,x
@w: jsr tone_gated          ; 바뀐 주기를 PSG에
    stz CHB+$1A,x
    rts

; 음악의 명령: Dx 박자 단위, Fx yz 음량과 감쇠, E0~E7 옥타브, E8 디튠, EC 비브라토, EF 끔, 그 밖의 Ex는 리듬 세트, 0x~Cx 음표
parse_music:
    lda (sP)
    and #$F0
    cmp #$D0                ; Dx: 박자 단위(틱)
    bne @f
    lda (sP)
    and #$0F
    sta CHB+$06,x
    INCP
@f: lda (sP)
    cmp #$F0                ; Fx: 시작 음량 = x + 1
    bcc @e
    and #$0F
    inc a
    sta CHB+$07,x
    INCP
    lda (sP)                ; 감쇠 시간 d와 릴리스 r
    lsr a
    lsr a
    lsr a
    lsr a
    sta CHB+$0C,x
    lda (sP)
    and #$0F
    sta CHB+$0D,x
    INCP
    lda (sP)
@e: cmp #$E0                ; Ex
    bcc @note
    and #$0F
    cmp #8                  ; E0~E7 = 옥타브
    bcc @oct
    beq @det                ; E8 = 디튠
    cmp #$0C
    beq @vib                ; EC = 비브라토
    cmp #$0F
    beq @off                ; EF = 비브라토, 디튠, 리듬을 끔
    INCP                        ; 리듬 세트
    lda (sP)
    sta CHB+$10,x
    bra @nx
@off:
    stz CHB+$0F,x
    stz CHB+$10,x
    INCP
    lda snd_hold            ; 정지 중이면 무음도 쓴다
    beq parse_music
    stz CHB+$05,x
    stz CHB+$17,x
    jsr vol_gated
    bra parse_music
@vib:
    lda CHB+$0F,x
    ora #4                  ; bit2 = 비브라토
    sta CHB+$0F,x
    INCP
    lda (sP)                ; 간격과 폭
    sta CHB+$1C,x
    bra @c
@det:
    lda CHB+$0F,x
    ora #8                  ; bit3 = 디튠 (주기 + 1)
    sta CHB+$0F,x
@c: INCP
    jmp parse_music
@oct:
    sta CHB+$09,x
@nx:INCP
    lda (sP)
@note:
    and #$0F                ; 하위 4비트 = 길이 - 1
    tay
    lda CHB+$06,x           ; 길이 = 박자 단위 x (n + 1)
    cpy #0
    beq :++
:   clc
    adc CHB+$06,x
    dey
    bne :-
:   sta CHB+$01,x
    lda (sP)                ; 상위 4비트 = 음
    lsr a
    lsr a
    lsr a
    lsr a
    sta sB
    jsr set_ptr
    lda CHB+$10,x           ; 리듬 세트가 있으면 타악
    bne drum_start
    lda sB
    cmp #12                 ; 12 = 쉼표
    bne :+
    jmp rest
:   lda CHB+$07,x           ; 시작 음량
    sta CHB+$08,x
    sta CHB+$17,x
    lda CHB+$0F,x
    and #$FE                ; 비브라토를 처음부터
    sta CHB+$0F,x
    stz CHB+$1A,x
    stz CHB+$1B,x
    lda CHB+$01,x           ; 음의 길이
    sta CHB+$00,x
    ldy snd_hold            ; 정지 중이면 소리는 내지 않는다
    beq :+
    rts
:   clc
    adc CHB+$0C,x           ; 감쇠 카운터 = d + 길이
    sta CHB+$0A,x
    ldy sB
    stz CHB+$16,x
    lda NOTE_TAB,y          ; 맨 아래 옥타브의 주기
    ldy CHB+$09,x           ; 옥타브 수만큼 두 배로
    beq :++
:   asl a
    rol CHB+$16,x
    dey
    bne :-
:   sta CHB+$15,x
    jsr tone_gated
    jmp vol_gated

drum_start:                     ; A = 리듬 세트, sB = 타악 번호
    asl a
    tay
    lda RHY_TAB,y           ; 세트의 주소
    sta sP
    lda RHY_TAB+1,y
    sta sP+1
    lda CHB+$01,x           ; 음의 길이
    sta CHB+$00,x
    lda snd_hold
    beq :+
    rts
:   lda sB
    asl a                   ; 타악 번호 x 2
    tay
    lda (sP),y
    pha
    iny
    lda (sP),y              ; 타악 단계의 주소
    sta sP+1
    sta CHB+$12,x
    pla
    sta sP
    sta CHB+$11,x
    jmp parse_raw           ; 첫 단계를 바로 읽는다

; 타악의 다음 단계로
drum_tick:
    dec CHB+$13,x           ; 이 단계의 남은 틱
    beq :+
    rts
:   lda CHB+$11,x
    sta sP
    lda CHB+$12,x
    sta sP+1
    lda (sP)
    cmp #$FF                ; FFh = 타악의 끝
    beq :+
    jmp parse_raw
:   stz CHB+$05,x           ; 남은 시간은 무음
    stz CHB+$17,x
    jmp vol_gated

; 쉼표: 주기와 음량을 0으로
rest:
    stz CHB+$15,x
    stz CHB+$16,x
    stz CHB+$17,x
    lda CHB+$01,x
    sta CHB+$00,x
    jsr tone_gated
    jmp vol_gated

; 시퀀스의 끝(FFh). 호출한 곳이 있으면 돌아가고, 없으면 채널을 쉰다
end_or_return:
    lda CHB+$19,x           ; 돌아갈 주소가 있는가
    beq @end
    sta CHB+$04,x
    lda CHB+$18,x
    sta CHB+$03,x
    stz CHB+$19,x
    lda #1                  ; 바로 이어서 읽는다
    sta CHB+$00,x
    jmp ch_step
@end:
    stz CHB+$02,x           ; 채널을 비운다
    stz CHB+$05,x
    stz CHB+$0B,x
    stz CHB+$10,x
    stz CHB+$15,x
    stz CHB+$16,x
    stz CHB+$17,x
    stz CHB+$1B,x
    lda sC
    cmp #7
    bcc vol_gated
    dec sC                      ; 효과음이 끝남: PSG C를 음악 채널 2에 돌려준다
    dec sC
    ldx #$40                ; 음악 채널 2
    lda #8                  ; 음량 8에서 이어 간다
    sta CHB+$17,x
    jsr write_tone
    bra write_vol

; 되살린 틱에만 주기와 음량을 다시 쓴다
refresh:
    lda restored
    bne :+
    rts
:   jsr tone_gated
    ; 아래로 이어진다
; 음량을 쓴다. PSG C는 효과음이 먼저다
vol_gated:
    lda sC
    cmp #5                  ; 채널 A, B는 그대로
    bcc write_vol
    bne :+                  ; 7 = 효과음 채널
    lda ch3_id              ; 채널 C의 음악: 효과음이 울리면 쓰지 않는다
    beq write_vol
    rts
:   lda ch3_id
    beq vg_ret
    dec sC                  ; 효과음은 PSG C(5)에 쓴다
    dec sC
write_vol:
    jsr set_mixer           ; 톤과 노이즈를 켜고 끈다
    lda CHB+$17,x
    sta sT
    lda CHB+$0E,x           ; 효과음은 페이드하지 않는다
    beq @raw
    lda fadeatt             ; 페이드로 뺄 양
    beq @raw
    lda sT
    sec
    sbc fadeatt
    bmi vg_ret
    sta sT
    lda CHB+$05,x           ; 포락선을 쓰는 음은 페이드하지 않는다
    and #8
    bne vg_ret
@raw:
    lda CHB+$05,x           ; bit3 = 포락선
    and #8
    beq @w
    lda CHB+$05,x           ; bit2 = 이미 시작한 포락선을 이어 쓴다
    and #4
    bne vg_ret
    lda sT                  ; R13 = 포락선 모양
    sta psg+13
    lda #1                  ; 포락선을 처음부터
    sta sEnvT
    lda #$10                ; 음량 대신 포락선을 쓴다는 표시
    sta sT
@w: lda sC                  ; 1, 3, 5 → 0, 1, 2
    lsr a
    tay
    lda sT
    sta psg+8+$2000,y       ; R8~R10
vg_ret:
    rts

; 톤 주기를 쓴다. 효과음과 겹치는 규칙은 vol_gated와 같다
tone_gated:
    lda sC
    cmp #5
    bcc write_tone
    bne :+
    lda ch3_id
    beq write_tone
    rts
:   lda ch3_id
    beq vg_ret
    dec sC
    dec sC
    jsr write_tone
    inc sC
    inc sC
    rts

write_tone:
    ldy sC
    lda CHB+$0F,x
    and #8                  ; 디튠이면 1을 더한다
    beq :+
    lda #1
:   clc
    adc CHB+$15,x
    sta psg-1+$2000,y       ; R0, R2, R4
    lda CHB+$16,x
    adc #0
    sta psg+$2000,y         ; R1, R3, R5
    lda CHB+$10,x
    ora #0
    bne @x
    lda CHB+$0E,x           ; 음악의 음표면
    beq @x
    lda #2                  ; 톤만 켠다
    sta CHB+$05,x
@x: rts

; 페이드아웃: 16틱마다 음량을 1씩 내리고, 9가 되면 정해 둔 소리를 낸다
fade_step:
    inc fadetick
    lda fadetick
    cmp #$10                ; 16틱마다
    bcc @x
    stz fadetick
    inc fadeatt
    lda fadeatt
    cmp #9                  ; 다 줄었는가
    bcc @x
    lda fadenext            ; 이어서 낼 소리
    stz fadenext
    stz fadetick
    stz fadeatt
    jmp snd_request
@x: rts

; 제어 명령 FEh: 00 = 음악과 효과음 형식 바꾸기, FF 주소 = 부르기, n 주소 = n번 되풀이
cmd_FE:
    INCP
    lda (sP)
    beq @mode
    inc a
    beq @call
    lda CHB+$0B,x
    inc a                   ; 반복 횟수
    cmp (sP)                ; 정한 수만큼 했으면 다음으로
    beq @done
    bmi :+
    dec a                   ; n이 아주 크면(82h 이상) 횟수를 늘리지 않아 끝없이 되풀이한다
:   sta CHB+$0B,x
    INCP                    ; 되풀이할 주소
    lda (sP)
    sta CHB+$03,x
    INCP
    lda (sP)
    sta CHB+$04,x
    bra @again
@done:
    INCP                    ; 주소를 건너뛴다
    INCP
    stz CHB+$0B,x
@next:
    jsr set_ptr
@again:                     ; 이번 틱에 이어서 읽도록
    inc CHB+$00,x
    jmp ch_step
@mode:
    lda CHB+$0E,x           ; 모드를 뒤집는다
    eor #1
    sta CHB+$0E,x
    bra @next
@call:
    INCP                    ; 부를 주소
    lda (sP)
    sta CHB+$03,x
    pha
    INCP
    lda (sP)
    sta CHB+$04,x
    INCP
    lda sP                  ; 돌아올 위치를 적어 둔다
    sta CHB+$18,x
    lda sP+1
    sta CHB+$19,x
    lda CHB+$04,x
    sta sP+1
    pla
    sta sP                  ; 부른 곳에서 바로 읽는다
    jmp parse

; 읽던 자리의 다음을 채널에 적는다
set_ptr:
    INCP
    lda sP
    sta CHB+$03,x
    lda sP+1
    sta CHB+$04,x
    rts

set_mixer:                      ; +05h bit0 = 노이즈, bit1 = 톤. 믹서는 1 = 끔
    ldy sC                  ; 1, 3, 5
    cpy #1
    beq :+
    dey                     ; 1, 2, 4 = 톤 비트
:   sty sT
    tya                     ; x 8 = 노이즈 비트
    asl a
    asl a
    asl a
    sta sTn                     ; 노이즈 비트
    ora sT
    ora mixer                   ; 둘 다 끈 뒤
    sta sD
    lda CHB+$05,x           ; 이 음이 쓰는 것
    lsr a
    bcc :+
    pha
    lda sD                  ; 노이즈를 켠다
    eor sTn
    sta sD
    pla
:   lsr a
    bcc :+
    lda sD                  ; 톤을 켠다
    eor sT
    sta sD
:   lda sD
    sta mixer               ; R7
    sta psg+7
    rts

; ---- 가상 PSG 레지스터 → PC 엔진 PSG
; 채널 0~2 = 톤 A~C (사각파, 주기는 그대로), 3 = 빠른 포락선(감쇠 톱니파), 4 = 노이즈
; AY의 음량 한 단계는 3dB, PC 엔진은 1.5dB라 두 배로 한다. 크기는 원본과 비슷하다(사용자가 openMSX와 들어 비교)
ENV_STEP = 621                  ; 1/60초에 나아가는 단계 x 256 = 1789772 / 60 / (16 x 300h). 느린 포락선은 이 주기 하나뿐이다
snd_out:
    lda sEnvT               ; 포락선을 새로 시작했는가
    beq @noenv
    stz sEnvT
    stz sEnvA               ; 처음(가장 큰 소리)부터
    stz sEnvA+1
    stz sEnvS
    lda psg+12              ; 주기의 상위가 0이 아니면 느린 포락선
    bne @noenv
    inc sEnvS                   ; 주기가 짧아 되풀이 자체가 소리로 들린다
@noenv:
    lda #15                 ; 음량 = 15 - 단계
    sec
    sbc sEnvA+1
    bcs :+
    cla
:   sta sEnvL
    lda sEnvA+1             ; 끝까지 내려갔으면 멈춘다
    cmp #15
    bcs :+
    lda sEnvA               ; 이번 프레임만큼 나아간다
    clc
    adc #<ENV_STEP
    sta sEnvA
    lda sEnvA+1
    adc #>ENV_STEP
    sta sEnvA+1
:   stz sNoi
    stz sN                      ; 포락선 소리를 쓰는가
    clx                     ; 톤 채널 셋
@ch:
    stx $0800               ; 채널 고르기
    lda psg+8,x             ; R8~R10
    and #$1F
    cmp #$10                ; 10h = 포락선
    bcc :+
    lda sEnvS               ; 빠른 포락선은 채널 3이 낸다
    beq @env
    inc sN
    bra @off
@env:
    lda sEnvL               ; 느린 포락선의 지금 음량
:   and #$0F
    beq @off
    asl a                   ; x 2 + 1
    inc a
    sta sT                      ; PC 엔진 음량
    lda psg+7
    and bitn,x
    bne @tone                   ; 노이즈 꺼짐
    lda psg+7               ; 톤도 켜져 있는가
    and bitt,x
    beq @both
    lda sT                  ; 노이즈만: 노이즈 채널이 낸다
    jsr @nmax
    bra @off
@both:                          ; 톤과 노이즈가 서로 끊는다(AND): 톤 -6dB, 노이즈 -3dB
    lda sT
    dec a
    dec a
    jsr @nmax
    lda sT
    sec
    sbc #4
    bcs :+
    cla
:   sta sT
@tone:
    lda psg+7               ; 톤이 꺼졌으면 소리 끔
    and bitt,x
    bne @off
    txa
    asl a
    tay
    lda psg+1+$2000,y       ; 톤 주기의 상위
    and #$0F
    sta sD
    bne :+
    lda psg+$2000,y
    cmp #5                      ; 22kHz보다 높은 톤은 들리지 않는다
    bcc @off
:   lda psg+$2000,y         ; 주기는 그대로 쓸 수 있다
    sta $0802
    lda sD
    sta $0803
    lda sT
    ora #$80                ; bit7 = 채널 켬
    sta $0804
    bra @n
@off:
    lda #$80                ; 음량 0
    sta $0804
@n: inx
    cpx #3
    bne @ch
    ; 포락선 소리: 한 번 도는 데 256 x 주기 cycle = 32샘플 x (주기 x 16)
    stx $0800               ; 채널 3
    lda #$80
    ldy sN
    beq @es                 ; 빠른 포락선을 쓰지 않으면 끔
    lda psg+11              ; 포락선 주기 x 16
    stz sT
    ldy #4
:   asl a
    rol sT
    dey
    bne :-
    sta $0802
    lda sT
    sta $0803
    lda #$80+27                 ; 톤 주기 0은 평균하면 절반 = -6dB
@es:
    sta $0804
    inx
    stx $0800               ; 채널 4 = 노이즈
    lda psg+6               ; 노이즈 주기 / 2
    lsr a
    and #$0F
    eor #$1F                    ; 간격 (31 - 값) x 64 = AY의 노이즈 주기 x 32
    ora #$80                ; bit7 = 노이즈 켬
    sta $0807
    lda sNoi                ; 노이즈를 쓰는 채널 가운데 가장 큰 음량
    ora #$80
    sta $0804
    rts
; 노이즈의 음량을 더 큰 쪽으로. A = 음량
@nmax:
    bmi :+
    cmp sNoi
    bcc :+
    sta sNoi
:   rts
bitt: .byte $01,$02,$04     ; R7의 톤 비트
bitn: .byte $08,$10,$20     ; R7의 노이즈 비트

snd_init:                       ; 파형을 넣고 모두 끈다
    stz $0800
    stz $0808                   ; LFO 끔
    stz $0809
    lda #$FF                ; 전체 음량 최대
    sta $0801
    ldx #5                  ; 채널 5부터 0까지
@c: stx $0800
    stz $0804
    stz $0807
    lda #$FF
    sta $0805               ; 좌우 모두 최대
    lda #$40                    ; 파형 위치를 처음으로
    sta $0804
    stz $0804
    cly
@w: lda saw,y               ; 채널 3은 톱니파
    cpx #3
    beq :+                  ; 나머지는 앞 절반 0, 뒤 절반 31의 사각파
    cla
    cpy #16
    bcs :+
    lda #31
:   sta $0806
    iny
    cpy #32
    bne @w
    lda #$80                ; 켠 채 음량 0
    sta $0804
    dex
    bpl @c
    lda #$B8                    ; 원본의 처음 값: 톤만 켬
    sta mixer
    sta psg+7
    rts
saw:                            ; 31 x 10^(-0.15 x 단계): 포락선 모양 8의 한 바퀴
    .byte 31,31,22,22,16,16,11,11,8,8,6,6,4,4,3,3,2,2,1,1,1,1,1,1,0,0,0,0,0,0,0,0
