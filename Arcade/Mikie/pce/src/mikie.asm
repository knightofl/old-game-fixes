; 마이키 PC 엔진판: 커널. 게임 자체는 src/main 의 6809 소스를 옮긴 것이다(pce/tools/translate.py)
        .setcpu "HuC6280"
        .macpack longbranch
        .include "gfx.inc"
        .include "hw.inc"
        .include "ram.inc"
        .import CODEBANK, NATIVEBANK, COMBOBANK, PALBANK, TILEBANK, SPRBANK, SNDBANK, SNDCODE

; 메모리(논리 주소)
;   $0000 입출력, $2000 작업 RAM, $4000 그래픽 자료의 창(보통은 타일 조합 표), $6000 소리(타이머 인터럽트 안에서만)
;   $8000-$BFFF 옮긴 코드의 세그먼트, $C000-$FFFF 언제나 보이는 두 뱅크
;   $C000-$CF58, $FB79-$FFF5 = 이 커널. $CF59-$FB78 = 아케이드 ROM의 자료(주소도 내용도 아케이드 그대로)
; RAM: $2000-$20FF 제로 페이지, $2100-$21FF 스택, $2200-$27FF 커널, $2800-$3FFF 아케이드의 RAM(주소 그대로. $3800-$3FFF는 색 RAM과 비디오 RAM의 사본)
        .zeropage
; 옮긴 코드의 레지스터
rB:     .res 1                  ; B. A는 HuC6280의 A이고, HuC6280의 X와 Y는 옮긴 코드가 임시로 쓴다
rX:     .res 2                  ; X
rY:     .res 2                  ; Y
rU:     .res 2                  ; U
rP:     .res 2                  ; 간접 피연산자의 포인터
rT:     .res 2                  ; 임시: 곱셈, 16비트 연산
rJ:     .res 2                  ; 계산된 점프의 목적지
; 커널
vdc_sel:.res 1                  ; 본 프로그램이 고른 VDC 레지스터. 인터럽트가 끝날 때 다시 고른다
req:    .res 1                  ; 1 = 완성된 그림이 다음 수직 귀선을 기다린다
kp:     .res 2                  ; 화면 RAM의 주소
kc:     .res 2                  ; 같은 칸의 색 RAM 주소, 조합 표의 포인터
kv:     .res 2                  ; 쓸 값
kt:     .res 2                  ; 임시
ki:     .res 1                  ; 세는 값
kj:     .res 1
kk:     .res 1
kq:     .res 2                  ; 포인터
; 소리(타이머 인터럽트가 쓴다)
sp0:    .res 2
sp1:    .res 2
st0_:   .res 1
st1_:   .res 1
st2_:   .res 1
snd_ram:.res $B4                ; 사운드 CPU의 변수 $4000-$40B3

        .segment "BSS"          ; $2200-$27FF
sp_slot:.res 512                ; 스프라이트 번호 -> 캐시의 칸, $FF = 없음. 앞 256 = 묶음 0
own_lo: .res NCEL               ; 칸의 주인: 스프라이트 번호
own_hi: .res NCEL               ; 위 비트, $FF = 빈 칸
sp_use: .res NCEL               ; 칸을 마지막으로 쓴 그림의 번호
prio:   .res 128                ; 앞쪽 타일(색 RAM 비트 4)의 지도: 화면 줄마다 4바이트, b7 = 왼쪽
sp_tick:.res 1                  ; 그림의 번호
sp_next:.res 1                  ; 다음에 내줄 칸
sat_hi: .res 1                  ; 만들고 있는 스프라이트 표의 주소 위 바이트
sat_n:  .res 1                  ; 쓴 스프라이트의 수
sat_seq:.res 1                  ; 0 = VRAM 쓰기 주소를 다시 정해야 한다
layout: .res 1                  ; 화면 배치: 0 글자 화면, 1 게임(위 세 줄 + 방)
lay_now:.res 1                  ; 보이는 그림의 배치
pal_req:.res 1                  ; 색 뱅크 + 1, 0 = 바꾸지 않음
vis_on: .res 1                  ; VDC 제어 레지스터의 값
joy:    .res 2                  ; 키: b7 왼 b6 아래 b5 오른 b4 위 b3 RUN b2 SEL b1 II b0 I. 1 = 눌림
joyold: .res 2
joynew: .res 2                  ; 게임이 본 뒤로 새로 눌린 키
io_system: .res 1               ; 아케이드 입력 포트를 대신하는 값, 0 = 눌림
io_p1:  .res 1
io_p2:  .res 1
io_dsw1:.res 1
io_dsw2:.res 1
io_dsw3:.res 1
frames: .res 1                  ; 수직 귀선을 센다
lost:   .res 2                  ; 새 그림 없이 지나간 수직 귀선(시험용)
steps:  .res 2                  ; 처리한 게임 프레임의 수(시험용)
miss:   .res 2                  ; 캐시가 모자라 그리지 못한 스프라이트(시험용)
paused: .res 1
num_d:  .res 6                  ; 십진수 여섯 자리
snd_w:  .res 1                  ; 소리 명령의 고리: 쓸 자리와 읽을 자리
snd_r:  .res 1
snd_buf:.res 8
snd_reg:.res 12                 ; 흉내 내는 SN76489 두 개: 톤 주기 아래 6, 위 6
snd_vol:.res 8                  ; 감쇠: 톤 6개, 잡음 2개
snd_busy:.res 1

        .segment "KERNEL"
; BRK: 정상 실행에서는 일어나지 않는다. 멈춰 서서 스택을 남긴다(시험용: X = 그때의 스택 위치)
brk_stop:
        tsx
        bra brk_stop

; ---------------------------------------------------------------- 프레임
; 아케이드에서는 수직 귀선 인터럽트(irq_handler)가 게임을 한 단계 진행하고, 남은 시간에 task_loop 가 작업 큐를 비운다.
; 여기서는 둘을 차례로 부르고 그림을 만든다. 게임의 계산은 앞 그림이 화면에 나가기를 기다리지 않는다
main_loop:
        jsr game_step
        jsr far_s_task_loop
        jsr show_frame
        bra main_loop
game_step:
        jsr pads_to_ports
        inc steps
        bne :+
        inc steps+1
:       jmp far_s_irq_handler
show_frame:
        lda z:req               ; 앞 그림이 화면에 나갈 때까지
        bne show_frame
        jmp far_n_frame_end
; CWAI 대신: 작업 루틴이 다음 프레임을 기다린다. 레지스터는 모두 그대로
frame_wait:
        pha
        lda z:rB
        pha
        clx
@save:  lda z:rX,x
        pha
        inx
        cpx #6
        bne @save
        jsr show_frame
        jsr game_step
        ldx #5
@load:  pla
        sta z:rX,x
        dex
        bpl @load
        pla
        sta z:rB
        pla
        rts

; ---------------------------------------------------------------- 먼 호출
        .include "far_calls.asm"
; 드물게 쓰는 대상은 표로 부른다. 입력: Y = 번호, A = 인자
far_small:
        tax
        lda fs_lo,y
        sta z:rJ
        lda fs_hi,y
        sta z:rJ+1
        tma #$10                ; 지금의 뱅크는 far_ret 이 되돌린다
        pha
        lda fs_bank,y
        tam #$10
        inc a
        tam #$20
        txa
        jsr call_rJ
far_ret:                        ; 부른 세그먼트로. A와 플래그는 그대로
        php
        tay
        pla
        tax
        pla
        tam #$10
        inc a
        tam #$20
        phx
        tya
        plp
        rts
call_rJ:jmp (rJ+R)              ; 제로 페이지는 $2000에 있다
no_state:
        rts

; ---------------------------------------------------------------- 옮긴 코드의 작은 도우미
mul8:   sta z:rT                ; A * rB -> A(위), rB(아래)
        cla
        ldx #8
        lsr z:rB
@l:     bcc :+
        clc
        adc z:rT
:       ror a
        ror z:rB
        dex
        bne @l
        rts
; LD, ST, TST 등은 6809에서 캐리를 건드리지 않는다. 뒤에 옛 캐리가 필요하면 변환기가 P를 쌓고, 연산 뒤 이것을 부른다
merge_carry:                    ; 스택: 복귀 주소, 그 아래에 전의 P(캐리를 쓴다). N Z는 지금 것
        php
        sta z:rT
        plx                     ; 지금의 P
        pla
        sta z:rT+1
        ply
        pla                     ; 전의 P
        phy
        ldy z:rT+1
        phy
        and #1
        sta z:rP
        txa
        and #$FE
        ora z:rP
        pha
        lda z:rT
        plp
        rts
; 두 플레이어의 상태 블록($2970, $2AC0, 56바이트)을 맞바꾼다
swap_player_states:
        ldx #55
@l:     lda player_state,x
        ldy other_player,x
        sta other_player,x
        tya
        sta player_state,x
        dex
        bpl @l
        rts
; anim_step에서 애니메이션 포인터가 0 근처일 때: 아케이드에서는 0이 든 RAM을 읽는다. 타일 0, 시간 0으로 하고 포인터를 4 늘린다
anim_null:
        sec
        lda z:rX
        sbc #8
        sta z:rP
        lda z:rX+1
        sbc #0
        sta z:rP+1
        ldy #1                  ; +9 속성: 색만 남긴다
        lda (rP),y
        and #$0F
        sta (rP),y
        ldy #$29                ; 둘째 스프라이트의 속성
        sta (rP),y
        dey
        cla
        sta (rP),y              ; 두 스프라이트의 타일
        sta (rP)
        ldy #4                  ; 남은 시간
        sta (rP),y
        stz z:rB
        dey                     ; 포인터 += 4
        clc
        lda (rP),y
        adc #4
        sta (rP),y
        sta z:rY
        dey
        lda (rP),y
        adc #0
        sta (rP),y
        sta z:rY+1
        rts
; 이진수 A:rB -> 십진수 여섯 자리 num_d (높은 자리부터)
to_digits:
        sta z:kt+1
        lda z:rB
        sta z:kt
        stz num_d
        ldy #4
        ldx #1
@dig:   stz num_d,x
@sub:   sec
        lda z:kt
        sbc p10l,y
        pha
        lda z:kt+1
        sbc p10h,y
        bcc @less
        sta z:kt+1
        pla
        sta z:kt
        inc num_d,x
        bra @sub
@less:  pla
        inx
        dey
        bpl @dig
        rts
p10l:   .byte <1, <10, <100, <1000, <10000
p10h:   .byte >1, >10, >100, >1000, >10000
next_col:                       ; rX = 오른쪽 칸
        clc
        lda z:rX
        adc #$20
        sta z:rX
        bcc :+
        inc z:rX+1
:       rts
prev_cols:                      ; rX = 여섯 칸 왼쪽
        sec
        lda z:rX
        sbc #$C0
        sta z:rX
        bcs :+
        dec z:rX+1
:       rts
put_at_x:                       ; A = 타일을 rX의 칸에
        jmp vstA_X0
color_at_x:                     ; A = 색을 rX의 칸에
        ldx #$00
        ldy #$FC
        jmp vstA_X
; A:rB의 값을 rX부터 왼쪽 맞춤으로 쓴다(색 = num_color). 여섯 칸을 먼저 비운다. 끝나면 rX = 마지막 숫자의 다음 칸
print_number:
        jsr to_digits
        ldx #6
@clr:   phx
        lda #$10                ; 빈칸 타일
        jsr put_at_x
        lda num_color
        jsr color_at_x
        jsr next_col
        plx
        dex
        bne @clr
        jsr prev_cols
        clx
@skip:  lda num_d,x             ; 앞에 오는 0은 버린다
        bne @put
        inx
        cpx #6
        bne @skip
        jmp put_at_x            ; 모두 0이면 0 하나만
@put:   lda num_d,x
        phx
        jsr put_at_x
        jsr next_col
        plx
        inx
        cpx #6
        bne @put
        rts
; 순위 항목의 STEP 값(rU의 2바이트)을 오른쪽 맞춤 네 자리로 쓴다. rB = 색. 끝나면 rU += 2, rX += 네 칸.
; 원본의 계산을 그대로 따른다: 아래 바이트가 7 미만이면 값 + 1, 아니면 위 바이트 x 5 + 아래 바이트 - 5
print_rank_step:
        lda z:rB
        pha
        ldy #1
        lda (rU),y
        cmp #7
        bcs :+
        sta z:rB
        cla
        bra @add1
:       tax
        lda (rU)
        cpx #10
        bcc :+
        dec a
:       ldy #5
        sty z:rB
        phx
        jsr mul8                ; A:rB = 위 바이트 x 5
        tay
        pla
        sec
        sbc #6
        clc
        adc z:rB
        sta z:rB
        tya
        adc #0
@add1:  inc z:rB
        bne :+
        inc a
:       jsr to_digits
        ldx #2                  ; 네 자리만 쓴다
@skip:  lda num_d,x
        bne @go
        lda #$10
        phx
        jsr put_at_x            ; 앞의 0은 빈칸으로. 색은 칠하지 않는다
        jsr next_col
        plx
        inx
        cpx #6
        bne @skip
@go:    cpx #6
        beq @end
        lda num_d,x
        phx
        jsr put_at_x
        plx
        pla
        pha
        phx
        jsr color_at_x
        jsr next_col
        plx
        inx
        bra @go
@end:   pla
        sta z:rB
        clc
        lda z:rU
        adc #2
        sta z:rU
        bcc :+
        inc z:rU+1
:       rts

; ---------------------------------------------------------------- 화면 RAM 쓰기
; 6809의 STA/STB/STD/STU가 색 RAM($3800)이나 비디오 RAM($3C00)을 가리킬 때 변환기가 부른다.
; 이름: vst + 값(A B D U) + _ + 바탕(X Y U, 0 = 절대 주소) + 0(오프셋 없음). 오프셋은 X(아래)와 Y(위). A와 제로 페이지의 레지스터는 그대로
.macro  vst_base name, z
        .ident(.concat("vstA_", name)):
        sta z:kv
        bra :+
        .ident(.concat("vstB_", name)):
        sta z:kv+1
        lda z:rB
        sta z:kv
        clc
        txa
        adc z:z
        sta z:kp
        tya
        adc z:z+1
        sta z:kp+1
        jsr vput
        lda z:kv+1
        rts
:       clc
        txa
        adc z:z
        sta z:kp
        tya
        adc z:z+1
        sta z:kp+1
        jmp vputA
        .ident(.concat("vstA_", .concat(name, "0"))):
        sta z:kv
        ldx z:z
        stx z:kp
        ldx z:z+1
        stx z:kp+1
        jmp vputA
        .ident(.concat("vstB_", .concat(name, "0"))):
        sta z:kv+1
        lda z:rB
        sta z:kv
        lda z:z
        sta z:kp
        lda z:z+1
        sta z:kp+1
        jsr vput
        lda z:kv+1
        rts
.endmacro
        vst_base "X", rX
        vst_base "U", rU
vstA_Y: sta z:kv
        clc
        txa
        adc z:rY
        sta z:kp
        tya
        adc z:rY+1
        sta z:kp+1
        jmp vputA
vstA_Y0:sta z:kv
        ldx z:rY
        stx z:kp
        ldx z:rY+1
        stx z:kp+1
        jmp vputA
vstB_Y0:pha
        lda z:rB
        ldx z:rY
        ldy z:rY+1
        bra :+
vstB_0: pha
        lda z:rB
:       stx z:kp
        sty z:kp+1
        sta z:kv
        jsr vput
        pla
        rts
vstA_0: sta z:kv
        stx z:kp
        sty z:kp+1
vputA:  jsr vput                ; kv -> kp. A는 그대로
        lda z:kv
        rts
vstD_X: pha                     ; STD: A, 이어서 B
        clc
        txa
        adc z:rX
        sta z:kp
        tya
        adc z:rX+1
        sta z:kp+1
        pla
        bra vstD
vstD_X0:ldx z:rX
        stx z:kp
        ldx z:rX+1
        stx z:kp+1
vstD:   sta z:kv
        jsr vput
        lda z:kv
        pha
        lda z:rB
vst2:   sta z:kv
        inc z:kp
        bne :+
        inc z:kp+1
:       jsr vput
        pla
        rts
vstU_X0:ldx z:rX
        stx z:kp
        ldx z:rX+1
        bra vstU
vstU_Y0:ldx z:rY
        stx z:kp
        ldx z:rY+1
vstU:   stx z:kp+1
        pha
        lda z:rU+1
        sta z:kv
        jsr vput
        lda z:rU
        bra vst2

; kv를 kp에 쓰고, 값이 달라졌으면 그 칸을 BAT에도 쓴다
vput:   lda z:kv
        cmp (kp)
        bne :+
        rts
:       sta (kp)
; kp(비디오 RAM이나 색 RAM의 주소)의 칸을 BAT에 쓴다
vcell:  lda z:kp                ; 가로 칸 = 주소 / 32 - 2
        and #$1F
        tay                     ; Y = 31 - 세로 줄
        lda z:kp+1
        asl a
        asl a
        asl a
        and #$18
        sta z:kt
        lda z:kp
        lsr a
        lsr a
        lsr a
        lsr a
        lsr a
        ora z:kt
        sec
        sbc #2
        cmp #28
        bcs vc_out              ; 화면 밖의 칸
        tax                     ; X = 가로 칸
        ora bat_lo,y
        sta z:kt                ; kt = VRAM 주소
        lda bat_hi,y
        sta z:kt+1
        lda z:kp
        sta z:kc
        lda z:kp+1
        and #$FB
        sta z:kc+1
        lda (kc)                ; 색 RAM
        pha
        and #$10
        jsr set_prio
        lda z:kc+1
        ora #$04
        sta z:kc+1
        lda (kc)                ; 타일 번호
        tay
        pla
        tax
        lsr a                   ; 색 RAM 비트 5-7 = 조합 표의 쪽
        lsr a
        lsr a
        lsr a
        lsr a
        ora #$40
        sta z:kc+1
        stz z:kc
        txa
        asl a
        asl a
        asl a
        asl a
        sta z:kq
        lda (kc),y              ; BAT 워드의 아래
        tax
        lda z:kc+1
        ora #$08
        sta z:kc+1
        lda (kc),y
        ora z:kq                ; 위: 팔레트와 타일 번호
bat_put:                        ; kt = VRAM 주소, A:X = 워드
        stz z:vdc_sel
        st0 #0                  ; 쓰기 주소
        ldy z:kt
        sty a:VDC_LO
        ldy z:kt+1
        sty a:VDC_HI
        ldy #2
        sty z:vdc_sel
        st0 #2
        stx a:VDC_LO
        sta a:VDC_HI
vc_out: rts
bat_lo: .repeat 32, i
        .byte <((31 - i) * 32)
        .endrepeat
bat_hi: .repeat 32, i
        .byte >((31 - i) * 32)
        .endrepeat
; 앞쪽 타일의 지도를 고친다. A = 0이면 지운다. X = 가로 칸, Y = 31 - 세로 줄
set_prio:
        sta z:kq
        txa
        and #7
        sta z:kq+1
        txa
        lsr a
        lsr a
        lsr a
        ora prio_y,y
        tax
        ldy z:kq+1
        lda bits,y
        ldy z:kq
        bne :+
        eor #$FF
        and prio,x
        sta prio,x
        rts
:       ora prio,x
        sta prio,x
        rts
prio_y: .repeat 32, i
        .byte (31 - i) * 4
        .endrepeat
bits:   .byte $80, $40, $20, $10, $08, $04, $02, $01

set_palbankB:                   ; STB IO_PALBANK
        pha
        lda z:rB
        jsr set_palbank
        pla
        rts
set_palbank:                    ; A = 색 뱅크 0-7. 색은 다음 귀선에 옮긴다
        pha
        and #7
        inc a
        sta pal_req
        pla
        rts

snd_cmdB:                       ; STB IO_SOUNDLATCH. 사운드 CPU로 가는 명령을 고리에 넣는다
        phx
        pha
        ldx snd_w
        lda z:rB
        sta snd_buf,x
        inx
        txa
        and #7
        sta snd_w
        pla
        plx
        rts

        .include "small_tables.asm"  ; 아케이드에서 코드 사이에 있던 작은 표

        .segment "KERNEL2"
; ---------------------------------------------------------------- 리셋: ROM의 첫 뱅크가 $E000에 있는 채로 시작한다
reset:  sei
        csh                     ; 7.16 MHz
        cld
        lda #$FF                ; 하드웨어를 $0000에, 작업 RAM을 $2000에
        tam #$01
        lda #$F8
        tam #$02
        lda #1                  ; ROM 뱅크 1 = $C000
        tam #$40
        ldx #$FF                ; 스택 $21FF부터 아래로
        txs
        lda #<NATIVEBANK
        tam #$10
        inc a
        tam #$20
        jmp boot                ; video.s

; ---------------------------------------------------------------- 인터럽트
irq_vdc:pha
        phx
        lda a:VDC_REG           ; 상태를 읽으면 인터럽트가 풀린다
        bit #$04                ; 래스터: 위쪽 부분의 끝
        beq @vbl
        pha
        ; 인터럽트는 줄의 끝에서 오고, 그다음 줄의 스크롤은 130-145 사이클 뒤에 정해진다. 그 전에 쓰면 아래쪽 그림이
        ; 한 줄 먼저 나오고, 455 사이클이 더 지나면 한 줄 늦게 나온다. 그래서 정해진 뒤 90 사이클쯤에 쓴다:
        ; 타일 전송이나 소리의 타이머 때문에 인터럽트가 300 사이클 늦게 시작해도 괜찮다(tools/mame/raster.lua로 잰다)
        ldx #30
@wait:  dex
        bne @wait
        ldx lay_now
        st0 #8                  ; 아래쪽 부분의 세로 스크롤
        lda split_y,x
        sta a:VDC_LO
        st2 #0
        ldx z:vdc_sel
        stx a:VDC_REG
        pla
@vbl:   and #$20
        beq @out
        phy
        inc frames
        lda z:req
        bne @new
        inc lost
        bne @scr
        inc lost+1
        bra @scr
@new:   stz z:req               ; 새 그림: 배치와 색을 넘겨받는다
        lda layout
        sta lay_now
        lda pal_req
        beq @scr
        stz pal_req
        jsr load_pal
@scr:   ldx lay_now
        st0 #8
        lda top_y,x
        sta a:VDC_LO
        st2 #0
        st0 #6                  ; 래스터 줄. 쓴 스크롤 값은 그다음 줄부터 듣는다
        lda split_at,x
        sta a:VDC_LO
        st2 #0
        st0 #5
        lda vis_on
        sta a:VDC_LO
        st2 #0
        lda z:vdc_sel
        sta a:VDC_REG
        cli                     ; 소리의 타이머가 패드 읽기를 기다리지 않게
        jsr read_pads
        ply
@out:   plx
        pla
irq_none:
        rti
; 화면 배치마다: 위쪽 부분의 스크롤, 나누는 줄 + 63, 아래쪽 부분의 첫 줄 - 1(쓴 값은 다음 줄에서 1 늘어난 채로 쓰인다)
;   0 글자 화면: 점수 줄(줄 0) 다음에 줄 3부터 31까지.  1 게임: 줄 1-3 다음에 줄 5부터 31까지
top_y:  .byte 0, 8
split_at:.byte 64 + 8 - 1, 64 + 24 - 1
split_y:.byte 24 - 1, 40 - 1
load_pal:                       ; A = 뱅크 + 1: 512색을 VCE로
        dec a
        asl a
        asl a                   ; x 1024
        ora #$40
        sta pal_src+2
        tma #$04
        pha
        lda #<PALBANK
        tam #$04
        stz a:VCE_ADR
        stz a:VCE_ADR+1
        jsr pal_src
        pla
        tam #$04
        rts

read_pads:                      ; pad = 눌린 키, padnew = 게임이 본 뒤로 새로 눌린 키
        lda #1
        sta a:PAD
        lda #3                  ; CLR: 멀티탭의 첫 패드부터
        sta a:PAD
        jsr @wait
        clx
@pad:   lda #1                  ; 방향
        sta a:PAD
        jsr @wait
        lda a:PAD
        asl a
        asl a
        asl a
        asl a
        sta z:joy_t
        stz a:PAD               ; 버튼
        jsr @wait
        lda a:PAD
        and #$0F
        ora z:joy_t
        eor #$FF
        cmp #$F0                ; 네 방향이 모두 눌림 = 6버튼 패드의 둘째 묶음: 앞의 값을 둔다
        bcs :+
        sta joy,x
:       lda joyold,x
        eor #$FF
        and joy,x
        ora joynew,x
        sta joynew,x
        lda joy,x
        sta joyold,x
        inx
        cpx #2
        bne @pad
@wait:  nop
        nop
        nop
        nop
        rts
irq_timer:
        pha
        phx
        phy
        sta a:IRQ_ACK
        lda snd_busy
        ora paused
        bne @out
        inc snd_busy
        cli                     ; 래스터 인터럽트를 막지 않는다
        tma #$04
        pha
        tma #$08
        pha
        lda #<SNDCODE
        tam #$04
        lda #<SNDBANK
        tam #$08
        jsr snd_tick
        pla
        tam #$08
        pla
        tam #$04
        stz snd_busy
@out:   ply
        plx
        pla
        rti

; 패드 -> 아케이드 입력 포트. 스틱 b0 왼쪽 b1 오른쪽 b2 위 b3 아래, b4 버튼 1(II), b5 버튼 2(I). 대기 화면: RUN = 1인용, SELECT = 2인용. 게임: RUN = 일시 정지
pads_to_ports:
        lda game_active
        beq @run
        lda joynew
        and #$08
        beq @run
        stz joynew
        lda #1
        sta paused              ; 소리도 멈춘다
        stz a:PSG_MAIN
@hold:  lda joynew              ; 다시 RUN을 누를 때까지
        and #$08
        beq @hold
        lda #$FF
        sta a:PSG_MAIN
        stz paused
        stz joynew
@run:   lda joy
        ldx cur_player          ; 2인용의 둘째 차례에는 어느 패드로도 움직일 수 있다
        beq :+
        ora joy+1
:       jsr conv_pad
        sta io_p1
        lda joy+1
        jsr conv_pad
        sta io_p2
        ldy #$FF
        lda game_active
        bne :++
        lda joynew
        bit #$08                ; RUN
        beq :+
        ldy #$F7                ; b3 = 시작 1
:       and #$04                ; SELECT
        beq :+
        ldy #$EF                ; b4 = 시작 2
:       sty io_system
        stz joynew
        stz joynew+1
        rts
conv_pad:
        sta z:kt                ; b7 왼쪽 b6 아래 b5 오른쪽 b4 위 b3 RUN b2 SEL b1 II b0 I
        cla
        bbr7 kt, :+
        ora #$01
:       bbr5 kt, :+
        ora #$02
:       bbr4 kt, :+
        ora #$04
:       bbr6 kt, :+
        ora #$08
:       bbr1 kt, :+
        ora #$10
:       bbr0 kt, :+
        ora #$20
:       eor #$FF
        rts

        .segment "VECTORS"
        .word brk_stop, irq_vdc, irq_timer, irq_none, reset
        .zeropage
joy_t:  .res 1
        .segment "BSS"
pal_src:.res 8                  ; tia $4000+뱅크 x 1024, VCE_DAT, 1024 / rts
        .include "sound.asm"
        .segment "NATIVE"
        .include "video/start.asm"
        .include "video/frame.asm"
        .include "video/sprites.asm"
; 옮긴 게임: 6809 명령마다 그것을 대신하는 HuC6280 코드 위에 주석으로 남아 있다
        .segment "CODE0"             ; 뱅크 2-3, $8000-$BFFF
        .include "code0/game_flow.asm"
        .include "code0/stage_intro.asm"
        .include "code0/game_flow_2.asm"
        .include "code0/game_over.asm"
        .include "code0/player_opening.asm"
        .include "code0/room_init.asm"
        .include "code0/player_move.asm"
        .include "code0/player_stairs.asm"
        .include "code0/player_move_2.asm"
        .include "code0/player_stairs_2.asm"
        .include "code0/player_lane.asm"
        .include "code0/item_throw.asm"
        .include "code0/headbutt.asm"
        .include "code0/sprite_build.asm"
        .include "code0/zone_check.asm"
        .include "code0/room_timers.asm"
        .include "code0/teacher.asm"
        .include "code0/enemy_rooms.asm"
        .include "code0/teacher_2.asm"
        .include "code0/enemy_path.asm"
        .include "code0/enemy_rooms_2.asm"
        .include "code0/game_flow_3.asm"
        .include "code0/enemy_rooms_3.asm"
        .include "code0/teacher_3.asm"
        .include "code0/enemy_rooms_4.asm"
        .include "code0/enemy_corridor.asm"
        .include "code0/enemies_hall2.asm"
        .include "code0/scene_ending.asm"
        .include "code0/jump_tables.asm"

        .segment "CODE1"             ; 뱅크 4-5, $8000-$BFFF
        .include "code1/game_flow.asm"
        .include "code1/game_over.asm"
        .include "code1/player_opening.asm"
        .include "code1/heart_goal.asm"
        .include "code1/headbutt.asm"
        .include "code1/zone_check.asm"
        .include "code1/hearts.asm"
        .include "code1/door_events.asm"
        .include "code1/enemy_rooms.asm"
        .include "code1/sound_request.asm"
        .include "code1/room_step.asm"
        .include "code1/sound_request_2.asm"
        .include "code1/room_step_2.asm"
        .include "code1/room_events.asm"
        .include "code1/jump_tables.asm"

        .segment "CODE2"             ; 뱅크 6-7, $8000-$BFFF
        .include "code2/boot_main.asm"
        .include "code2/attract_mode.asm"
        .include "code2/game_flow.asm"
        .include "code2/game_over.asm"
        .include "code2/player_opening.asm"
        .include "code2/game_over_2.asm"
        .include "code2/player_opening_2.asm"
        .include "code2/screen_tasks.asm"
        .include "code2/room_init.asm"
        .include "code2/item_throw.asm"
        .include "code2/heart_goal.asm"
        .include "code2/enemy_path.asm"
        .include "code2/enemy_rooms.asm"
        .include "code2/sound_request.asm"
        .include "code2/scene_ending.asm"
        .include "code2/jump_tables.asm"

        .segment "CODE3"             ; 뱅크 8-9, $8000-$BFFF
        .include "code3/boot_main.asm"
        .include "code3/game_flow.asm"
        .include "code3/screen_tasks.asm"
        .include "code3/room_init.asm"
        .include "code3/player_stairs.asm"
        .include "code3/player_lane.asm"
        .include "code3/stage_intro.asm"
        .include "code3/headbutt.asm"
        .include "code3/teacher.asm"
        .include "code3/enemy_corridor.asm"
        .include "code3/enemies_hall2.asm"
        .include "code3/room_events.asm"
        .include "code3/jump_tables.asm"

        .segment "CODE4"             ; 뱅크 10-11, $8000-$BFFF
        .include "code4/game_flow.asm"
        .include "code4/player_lane.asm"
        .include "code4/item_throw.asm"
        .include "code4/headbutt.asm"
        .include "code4/room_timers.asm"
        .include "code4/teacher.asm"
        .include "code4/enemy_rooms.asm"
        .include "code4/enemies_hall2.asm"
        .include "code4/sound_request.asm"

; 아케이드 ROM의 자료, 그림, 소리
        .include "arcade_data/data_flow.asm"
        .include "arcade_data/data_messages.asm"
        .include "arcade_data/data_setup.asm"
        .include "arcade_data/data_action.asm"
        .include "arcade_data/data_collision.asm"
        .include "arcade_data/data_anim.asm"
        .include "arcade_data/data_seats.asm"
        .include "arcade_data/data_events.asm"
        .include "arcade_data/data_rooms.asm"
        .include "arcade_data/data_enemies.asm"
        .include "arcade_data/data_scenes.asm"
        .include "arcade_data/data_misc.asm"
        .include "rom_gfx.asm"
        .include "rom_sound.asm"
