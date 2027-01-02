; 콘트라 PC 엔진판: 커널. 게임 자체는 src/main 의 6809 소스를 옮긴 것이다(pce/tools/translate.py)
        .setcpu "HuC6280"
        .macpack longbranch
        .include "gfx.inc"
        .include "hw.inc"
        .include "ram.inc"
        .import CODEBANK, NATIVEBANK, TABBANK, ARCBANK, PATBANK, SLOTBANK, PAIRBANK, STRIPBANK, PLOGBANK, SCENEBANK, CELLBANK, CDIRBANK, FONTBANK, SNDBANK, SNDFX

; 메모리(논리 주소): $0000 RAM 또는 입출력, $2000 RAM, $4000 그래픽 자료의 창, $6000 아케이드 자료 뱅크의 창, $8000 고정 ROM의 표, $A000-$DFFF 코드 세그먼트, $E000 커널
; 제로 페이지 $00-$2A. $2B-$FF 는 아케이드의 다이렉트 페이지 변수 $102B-$10FF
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
vdc_sel:.res 1                  ; 본 프로그램이 고른 VDC 레지스터
req:    .res 1                  ; 1 = 완성된 그림이 다음 수직 귀선을 기다린다
kp:     .res 2                  ; kp, kq, kr: 포인터
kq:     .res 2
kr:     .res 2
kt:     .res 2                  ; kt, ku, kv: 16비트 임시
ku:     .res 2
kv:     .res 2
ki:     .res 1                  ; ki, kj, kk, kl: 세는 값
kj:     .res 1
kk:     .res 1
kl:     .res 1

; RAM 변수. 모두 $2000 쪽 주소로 부르므로 입출력 페이지가 켜져 있어도 보인다
        .segment "BSS"          ; $0A00-$0BFF
pal_map:.res 256                ; 배경 팔레트의 칸 -> 논리 색(0-63), $FF = 검정
hud_t:  .res 56                 ; 점수 줄의 글자: 줄 1의 28칸, 줄 4의 28칸
hud_s:  .res 56                 ; 무늬로 그려진 글자(0 = 아직 없음)
hud_c:  .res 56                 ; 그 색
hud_new:.res 14                 ; 1 = 다시 그릴 셀, 2 = 색만 바뀐 셀
hud_pal:.res 14                 ; 셀의 팔레트, 0 = 빈 셀
prow:   .res 16                 ; 그리는 띠의 조합 번호 8개
vmode:  .res 1                  ; 0 글자 화면, 1 가로 스크롤, 2 세로 스크롤, 3 한 화면
gset:   .res 1                  ; 쓰고 있는 무늬 한 벌
bg_u:   .res 2                  ; 다음에 그릴 줄의 거리(8의 배수)
room_on:.res 1                  ; 기지: 그려진 방의 번호 + 1
bxr:    .res 2                  ; 다음 그림의 스크롤
byr:    .res 1
bxr_now:.res 2                  ; 보이는 그림의 스크롤
byr_now:.res 1
bxs:    .res 2                  ; 하늘(먼 층)의 스크롤: 다음 그림과 보이는 그림
bxs_now:.res 2
sky_rows:.res 1                 ; 화면 위에서 하늘이 차지하는 타일 줄의 수, 0 = 나누지 않음
sky_u:  .res 2                  ; 다음에 그릴 하늘의 줄의 거리(8의 배수)
rcr_now:.res 1                  ; 래스터 인터럽트의 줄 + 64, 0 = 없음
vis_lo: .res 1                  ; colbuf에서 쓰는 범위(바이트)
vis_hi: .res 1
blk_n:  .res 1                  ; 그릴 블록의 끝
cr_want:.res 1                  ; VDC 제어 레지스터
cr_hi:  .res 1                  ; 그 위 바이트: b3-4 = 주소 증가
pad:    .res 2                  ; 키: I II SEL RUN U R D L 를 b0부터가 아니라 b7-4 = 왼 아래 오른 위, b3-0 = RUN SEL II I. 1 = 눌림
padold: .res 2
padnew: .res 2                  ; 게임이 본 뒤로 새로 눌린 키
io_system: .res 1               ; 아케이드 입력 포트를 대신하는 값, 0 = 눌림
io_p1:  .res 1
io_p2:  .res 1
io_dsw1:.res 1
io_dsw2:.res 1
io_dsw3:.res 1
paused: .res 1
pal_t:  .res 1                  ; 색을 볼 칩의 차례
col_g:  .res 1                  ; 32 = 바꾸는 색이 회색
frames: .res 1                  ; 수직 귀선을 센다
lost:   .res 2                  ; 새 그림 없이 지나간 수직 귀선(시험용)
        .segment "BSS2"         ; $0D00-$0FFF
sp_hash:.res 256                ; 태그의 섞은 값 -> 캐시의 셀
sp_tl:  .res NBLK * 4           ; 셀의 내용: 스프라이트 코드의 아래 바이트
sp_th:  .res NBLK * 4           ; 위 니블, b4 칩, b7-5 종류. $FF = 빈 셀
col_hi: .res 64
        .segment "BSS3"         ; $1E00-$1FFF. 앞의 여섯은 이 차례와 크기를 지켜야 한다: col_zero = col_ch + 255
col_ch: .res 64                 ; 1 = 이 프레임에 바뀜
vq_i:   .res 64                 ; 다음 수직 귀선에 보낼 색: 번호
vq_l:   .res 64                 ; 색의 아래 바이트
sp_use: .res NBLK               ; 묶음을 마지막으로 쓴 때
misc:   .res 8                  ; 표에 없는 교체 등 시험용 계수
col_zero:.res 1                 ; 언제나 0: 검정 칸($FF)이 "바뀌지 않음"으로 읽힌다
vq_h:   .res 64                 ; b0 = 색의 b8, b7 = 번호의 b8
col_lo: .res 64                 ; 논리 색의 현재 값(아케이드 형식). 위 바이트 col_hi 는 BSS2
        .assert col_zero = col_ch + 255, error, "col_zero"
        .segment "BSS4"         ; $102B-$10FF
colbuf: .res 64                 ; BAT 워드
ramcopy:.res 8                  ; tia 자료, VDC, 길이 / rts
vq_n:   .res 1
map_all:.res 1                  ; 1 = 팔레트 표가 통째로 바뀜
sp_tick:.res 1
sp_last:.res 1                  ; 마지막으로 내준 묶음
sp_blk: .res 1                  ; 16 x 16 셀을 채우고 있는 묶음
sp_sub: .res 1                  ; 그 안의 다음 셀
sat_n:  .res 1                  ; 쓴 스프라이트의 수
sat_old:.res 1
spr_new:.res 1                  ; 1 = 게임이 이 프레임에 스프라이트 목록을 만들었다
spr_ovf:.res 1                  ; 0이 아님 = 스프라이트가 한 줄에 16칸을 넘었다
sp_at:  .res 1                  ; 스프라이트 속성의 위 바이트: 반전
sp_msk: .res 1                  ; 32 x 32에서 채워진 셀
tag:    .res 2                  ; 찾는 셀
cno:    .res 2                  ; 셀 번호
sfl:    .res 1                  ; 스프라이트의 다섯째 바이트
spl:    .res 1                  ; 팔레트
ssx:    .res 2                  ; 화면 위치
ssy:    .res 2
scw:    .res 1                  ; 장면의 폭
sch:    .res 1                  ; 높이
scx:    .res 1
scy:    .res 1
scb:    .res 1                  ; 장면의 ROM 뱅크
        .segment "BSS5"         ; $05D0-$05FF
pg_up:  .res 1                  ; 글자 화면을 올리는 줄 수: 아랫줄의 글자가 텔레비전의 가장자리에 잘리지 않게
page:   .res 1                  ; 한 화면짜리 그림: 보이는 반쪽의 첫 열, 0 또는 32
scene_ok:.res 1                 ; 1 = 스테이지의 그림이 다 그려졌다: 화면을 켜도 된다
hold_n: .res 1                  ; 그림을 기다리며 화면을 꺼 둘 프레임의 한도
wat_s:  .res 1                  ; 폭포수의 무늬가 밀린 줄 수, $FF = 아직 안 그림
wat_h0: .res 1                  ; 이번에 올린 절반의 첫 타일: 0 또는 8
wat_e:  .res 1                  ; 올릴 타일의 끝
wat_l0: .res 1                  ; 지난번의 lost

        .segment "KERNEL"
; BRK: 정상 실행에서는 일어나지 않는다. 멈춰 서서 스택을 남긴다(시험용: X = 그때의 스택 위치)
brk_stop:
        tsx
        bra brk_stop
; ---------------------------------------------------------------- 리셋: ROM의 첫 뱅크가 $E000에 있는 채로 시작한다
reset:  sei
        csh                     ; 7.16 MHz
        cld
        lda #$F8                ; 작업 RAM을 $0000과 $2000에
        tam #$03
        ldx #$FF                ; 스택 $01FF부터 아래로
        txs
        lda #<NATIVEBANK
        tam #$20
        inc a
        tam #$40
        lda #<TABBANK
        tam #$10
        jmp boot                ; video.s

; 한 프레임: 아케이드의 수직 귀선 처리기(게임 한 프레임)와 본 프로그램의 명령 대기열을 차례로 부르고 그림을 만든다.
; 게임의 계산은 앞 그림이 화면에 나가기를 기다리지 않는다. 그래서 한 프레임이 조금 길어도 다음 프레임이 짧으면 따라잡는다
main_loop:
        jsr pads_to_ports
        jsr far_s_irq_handler
        cla                     ; 명령 대기열은 뱅크 0에서 돈다
        jsr setbank
        jsr far_s_cmd_loop
wait_req:
        lda z:req               ; 앞 그림이 화면에 나갈 때까지
        bne wait_req
        jsr far_n_frame_end
        bra main_loop

; ---------------------------------------------------------------- 먼 호출
        .include "far_calls.asm"
; 드물게 쓰는 대상은 표로 부른다. 입력: Y = 번호, A = 인자
far_small1:
        tax
        lda fs_lo+256,y
        sta z:rJ
        lda fs_hi+256,y
        sta z:rJ+1
        tma #$20
        pha
        lda fs_bank+256,y
        bra fs_go
far_small:
        tax
        lda fs_lo,y
        sta z:rJ
        lda fs_hi,y
        sta z:rJ+1
        tma #$20                ; 지금의 뱅크는 far_ret 이 되돌린다
        pha
        lda fs_bank,y
fs_go:  tam #$20
        inc a
        tam #$40
        txa
        jsr call_rJ
far_ret:                        ; 부른 세그먼트로. A와 플래그는 그대로
        php
        tay
        pla
        tax
        pla
        tam #$20
        inc a
        tam #$40
        phx
        tya
        plp
        rts
call_rJ:jmp (rJ+R)              ; 제로 페이지는 $2000에 있다

; 처리기를 부른 곳으로 돌아가지 않고 그 바깥으로 돌아간다: LEAS 2,S / RTS. 먼 호출이었으면 뱅크도 되돌린다
leave_handler:
        tay
@next:  pla                     ; 처리기의 복귀 주소를 버린다
        pla
        cmp #$E0                ; 커널 안 = far_ret 로 돌아갈 참이었다. 먼 꼬리 호출이 겹치면 여러 겹이다
        bcc @out
        pla                     ; 부른 세그먼트
        tam #$20
        inc a
        tam #$40
        bra @next
@out:   tya
no_state:
        rts
still_draw_map_a_tiles:         ; 정지 스테이지의 맵 A는 still_draw_map_b 가 함께 그린다. 뒤의 still_draw_types 가 뱅크를 본다
        ldx #5
        stx z:map_src_bank
mode_service:
        rts

; ---------------------------------------------------------------- 옮긴 코드의 작은 도우미
setbank:tax                     ; A = 아케이드의 ROM 뱅크 0-15 -> $6000. A는 그대로
        lda arcmap,x
        tam #$08
        txa
        rts
arcmap: .repeat 12, i           ; 뱅크 2(서비스 모드)와 3, 4(타일 번호)는 ROM에 넣지 않았다
        .if i < 2
        .byte <(ARCBANK + i)
        .elseif i < 5
        .byte <ARCBANK
        .else
        .byte <(ARCBANK + i - 3)
        .endif
        .endrepeat
setbankB:                       ; STB IO_BANKSWITCH
        pha
        lda z:rB
        jsr setbank
        pla
        rts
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
; 16비트 나눗셈(007452 칩). 입력: A:rB = 제수, div_word = 피제수(위 바이트 먼저). 출력: div_word = 몫, A:rB = 나머지
divide_word:
        sta z:rT+1
        lda z:rB
        sta z:rT
        stz z:rP
        stz z:rP+1
        ldy #16
@l:     asl z:div_word+1
        rol z:div_word
        rol z:rP
        rol z:rP+1
        sec
        lda z:rP
        sbc z:rT
        tax
        lda z:rP+1
        sbc z:rT+1
        bcc :+
        stx z:rP
        sta z:rP+1
        inc z:div_word+1
:       dey
        bne @l
        lda z:rP
        sta z:rB
        lda z:rP+1
        rts
; 큰 지우기 루프의 대신: 재배치한 부분만
clear_work:                     ; 아케이드 3300-34FF, 3B00-3FBF 중 쓰는 곳
        stz R+$0200
        tii R+$0200, R+$0201, $01FF
        stz R+$0400
        tii R+$0400, R+$0401, $013F
        rts
clear_carry:                    ; 아케이드 5B00-5B5F
        stz R+$0570
        tii R+$0570, R+$0571, $005F
        rts
; 스프라이트 목록은 frame_end 가 물체 기록에서 바로 만든다. 여기서는 만들 때가 되었다는 표시만
sprite_list_build:
        lda #1
        sta spr_new
        rts

; ---------------------------------------------------------------- 글자 층
; STA/STB/CLR n,X|U 가 비디오 RAM을 가리킬 때. 입력: A, X = 오프셋 아래, Y = 오프셋 위. A는 유지
vpokeBX:pha
        lda z:rB
        bra vp_x
vpokeX: pha
vp_x:   sta z:kl
        txa
        clc
        adc z:rX
        sta z:kp
        tya
        adc z:rX+1
        bra vp_go
vpokeZU:pha
        cla
        bra vp_u
vpokeU: pha
vp_u:   sta z:kl
        jsr adr_u
vp_go:  sta z:kp+1
        jsr v_cell
        pla
        rts
adr_u:  txa
        clc
        adc z:rU
        sta z:kp
        tya
        adc z:rU+1
        rts
; kp = 아케이드 주소 $2000-$2FFF, kl = 값. 모니터의 글자 칸 x = 29 - 칩의 줄, y = 칩의 열
v_xy:   lda z:kp                ; ki = x, kj = y
        and #$1F
        sta z:kj
        lda z:kp+1
        and #$03
        sta z:kt
        lda z:kp
        asl a
        rol z:kt
        asl a
        rol z:kt
        asl a
        rol z:kt
        lda #29
        sec
        sbc z:kt
        sta z:ki
        rts
row8:   .byte 0, 8, 16, 24
v_cell: lda z:kp+1
        and #$08
        beq @layer_a
        ldx #29                 ; 점수 줄: 줄 1과 4만 보인다
        lda z:kp
        and #$1F
        cmp #1
        beq :+
        cmp #4
        bne @no
        ldx #29 + 28
:       stx z:kt
        lda z:kp+1              ; 칩의 줄 = 주소 / 32
        and #3
        tax
        lda z:kp
        lsr a
        lsr a
        lsr a
        lsr a
        lsr a
        ora row8,x
        cmp #2
        bcc @no                 ; 모니터의 칸 28, 29는 화면 밖
        eor #$FF
        sec
        adc z:kt
        tax
        lda z:kl
        ldy z:kp+1
        cpy #$2C
        bcs @tile
        cmp hud_c,x
        beq @no
        sta hud_c,x
        ldy #2                  ; 색만
        bra @mark
@tile:  cmp hud_t,x
        beq @no
        sta hud_t,x
        ldy #1                  ; 글자가 바뀜: 무늬도
@mark:  txa
        cmp #28
        bcc :+
        sbc #28
:       lsr a
        tax
        tya
        lsr a                   ; 1 -> 캐리. 색만(2)은 이미 표시가 있으면 그대로
        bcs :+
        lda hud_new,x
        bne @no
:       tya
        sta hud_new,x
@no:    rts
@layer_a:
        jsr v_xy
        jsr v_bat               ; 맵의 칸을 읽는다: kt = 지금의 워드
        lda z:kp+1
        cmp #$24
        bcs @code
        lda vmode               ; 플레이 중의 글자는 팔레트 15
        bne @no
        lda z:kl                ; 색: 팔레트 0-7
        asl a
        asl a
        asl a
        asl a
        and #$70
        sta z:kj
        lda z:kt+1
        and #$0F
        ora z:kj
        sta z:kt+1
        bra @put
@code:  lda z:kt+1
        and #$F0
        ldx vmode
        beq :+
        lda #$F0
:       ora #>FONT0
        sta z:kt+1
        lda z:kl
        cmp #$40
        bcs @ext
        adc #<FONT0
        sta z:kt
        bcc @put
        inc z:kt+1
        bra @put
@ext:   sbc #$40
        clc
        adc #<FONTX
        sta z:kt
        lda z:kt+1
        and #$F0
        adc #>FONTX
        sta z:kt+1
@put:   jsr v_put
        lda vmode
        beq :+
        cmp #3                  ; 한 화면짜리 그림: 숨은 반쪽에도 써 두어야 뒤집을 때 남는다
        bne v_done
:
        lda z:kq                ; 글자 화면은 256점마다 되풀이되게 오른쪽 절반에도
        eor #32
        sta z:kq
v_put:  io_on
        stz z:vdc_sel           ; 기록을 먼저: 사이에 인터럽트가 들어와도 같은 레지스터로 돌아온다
        st0 #0                  ; 쓰기 주소
        ldx z:kq
        stx a:VDC_LO
        ldy z:kq+1
        sty a:VDC_HI
        lda #2
        sta z:vdc_sel
        st0 #2
        lda z:kt
        sta a:VDC_LO
        lda z:kt+1
        sta a:VDC_HI
        io_off
v_done: rts
v_bat:  jsr bat_xy              ; kq = VRAM 주소, kt = 그 워드
        io_on
        lda #1
        sta z:vdc_sel
        st0 #1                  ; 읽기 주소
        lda z:kq
        sta a:VDC_LO
        lda z:kq+1
        sta a:VDC_HI
        lda #2
        sta z:vdc_sel
        st0 #2
        lda a:VDC_LO
        sta z:kt
        lda a:VDC_HI
        sta z:kt+1
        io_off
        rts
bat_xy: lda z:ki                ; 칸 ki, kj -> kq. 스크롤 중이면 화면의 왼쪽 위를 더한다
        ldx vmode
        dex
        bne :++
        lda z:kj
        cmp sky_rows            ; 하늘의 줄은 하늘의 스크롤을 따른다
        bcs :+
        lda bxs+1
        lsr a
        lda bxs
        bra @x
:       lda bxr+1
        lsr a
        lda bxr
@x:     ror a
        lsr a
        lsr a
        clc
        adc z:ki
:       clc
        adc page
        and #$3F
        sta z:kq
        lda z:kj
        cpx #1                  ; 세로 스크롤
        bne :+
        lda byr
        lsr a
        lsr a
        lsr a
        clc
        adc z:kj
        and #$1F
:       lsr a                   ; y * 64
        ror z:kt
        lsr a
        ror z:kt
        sta z:kq+1
        lda z:kt
        and #$C0
        ora z:kq
        sta z:kq
        rts
vpeekU: jsr adr_u               ; LDA n,U: 글자 화면의 칸 -> 글자 코드
        sta z:kp+1
        jsr v_xy
        jsr v_bat
        lda z:kt
        sec
        sbc #<FONT0
        and #$3F
        rts
; 이진수 A:rB를 앞자리 0 없이 rX에 그린다, 색은 digit_attr. 5자리까지
number_draw_bin:
        sta z:kr+1
        lda z:rB
        sta z:kr
        stz z:kk                ; 1 = 숫자가 시작됨
        ldy #4
@dig:   phy
        clx
@sub:   lda z:kr
        sec
        sbc p10l,y
        pha
        lda z:kr+1
        sbc p10h,y
        bcc @less
        sta z:kr+1
        pla
        sta z:kr
        inx
        bra @sub
@less:  pla
        txa
        bne @show
        ldx z:kk
        bne @show
        cpy #0                  ; 마지막 자리는 0도 그린다
        bne @skip
@show:  inc z:kk
        pha
        lda digit_attr
        ldx #0
        ldy #$FC                ; 색 RAM
        jsr vpokeX
        pla
        ldx #0
        ldy #0
        jsr vpokeX
        lda z:rX                ; 오른쪽 다음 칸
        sec
        sbc #$20
        sta z:rX
        bcs @skip
        dec z:rX+1
@skip:  ply
        dey
        bpl @dig
        lda #$10                ; 자릿수가 줄었을 때 옛 숫자를 지운다
        ldx #0
        ldy #0
        jmp vpokeX
p10l:   .byte <1, <10, <100, <1000, <10000
p10h:   .byte >1, >10, >100, >1000, >10000

; ---------------------------------------------------------------- 배경: 옮긴 코드가 부르는 곳. 일은 video.s 가 한다
bg_reset:
        jmp far_n_bg_reset_n
still_draw_map_b:
        jmp far_n_still_n
maze_draw_walls:
        ldx #9
        stx z:map_src_bank
        jmp far_n_walls_n
room_draw:
        jmp far_n_room_n
core_draw:
        jmp far_n_core_n
bg_replace:
        jmp far_n_repl_n

snd_cmdB:                       ; STB IO_SOUNDLATCH
        pha
        lda z:rB
        jsr snd_cmd
        pla
        rts
snd_cmd:pha                     ; A = 소리 명령
        phx
        ldx snd_w
        sta snd_buf,x
        inx
        txa
        and #7
        sta snd_w
        plx
        pla
        rts

; ---------------------------------------------------------------- 인터럽트
irq_vdc:pha
        phx
        phy
        tma #$01                ; $0000에 RAM이 있을 수도 하드웨어가 있을 수도 있다
        pha
        io_on
        lda a:VDC_REG           ; 상태를 읽으면 인터럽트가 풀린다
        tax
        and #$02                ; 스프라이트 넘침
        beq :+
        sta spr_ovf
:       txa
        and #$04                ; 래스터: 하늘의 아래 끝. 여기부터 앞층의 스크롤
        beq @vbl
        st0 #7
        lda bxr_now
        sta a:VDC_LO
        lda bxr_now+1
        sta a:VDC_HI
        lda z:vdc_sel
        sta a:VDC_REG
@vbl:   txa
        and #$20
        jeq @out
        inc frames
        lda z:req
        bne @new
        inc lost
        bne @scr
        inc lost+1
        bra @scr
@new:   stz z:req               ; 새 그림: 스크롤과 색을 넘겨받는다
        lda bxr
        sta bxr_now
        lda bxr+1
        sta bxr_now+1
        lda byr
        sta byr_now
        lda bxs
        sta bxs_now
        lda bxs+1
        sta bxs_now+1
        lda sky_rows            ; 래스터 줄 = 64 + 타일 줄 * 8. 쓴 값은 그다음 줄부터 듣는다
        beq :+
        asl a
        asl a
        asl a
        adc #64
:       sta rcr_now
        jsr vq_flush
@scr:   st0 #6
        lda rcr_now
        sta a:VDC_LO
        st2 #0
        st0 #7                  ; 화면의 위는 하늘이 있으면 하늘의 스크롤로 시작한다
        ldx rcr_now
        bne @sky
        lda bxr_now
        ldx bxr_now+1
        bra @bx
@sky:   lda bxs_now
        ldx bxs_now+1
@bx:    sta a:VDC_LO
        stx a:VDC_HI
        st0 #8
        lda byr_now
        sta a:VDC_LO
        st2 #0
        st0 #5                  ; 제어: 스프라이트와 맵, 인터럽트. 위 바이트(주소 증가)는 본 프로그램의 것
        lda cr_want
        sta a:VDC_LO
        lda cr_hi
        sta a:VDC_HI
        lda z:vdc_sel
        sta a:VDC_REG
        jsr read_pads
        jsr snd_frame
@out:   pla
        tam #$01
        ply
        plx
        pla
irq_none:
        rti
vq_flush:                       ; 모아 둔 색을 VCE로. 하드웨어 페이지가 켜져 있어야 한다
        lda vq_n
        beq @e
        cly                     ; 넣은 차례대로: 같은 칸이 두 번 있으면 나중 것이 남아야 한다
@l:     lda vq_i,y
        sta a:VCE_ADR
        lda vq_h,y
        asl a
        cla
        rol a
        sta a:VCE_ADR+1
        lda vq_l,y
        sta a:VCE_DAT
        lda vq_h,y
        and #1
        sta a:VCE_DAT+1
        iny
        cpy vq_n
        bne @l
        stz vq_n
@e:     rts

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
        sta z:sq
        stz a:PAD               ; 버튼
        jsr @wait
        lda a:PAD
        and #$0F
        ora z:sq
        eor #$FF
        cmp #$F0                ; 네 방향이 모두 눌림 = 6버튼 패드의 둘째 묶음: 앞의 값을 둔다
        bcs :+
        sta pad,x
:       lda padold,x
        eor #$FF
        and pad,x
        ora padnew,x
        sta padnew,x
        lda pad,x
        sta padold,x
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
        tma #$01
        pha
        io_on
        sta a:IRQ_ACK
        pla
        tam #$01
        pla
        rti
; 패드 -> 아케이드 입력 포트. 스틱 b0 왼쪽 b1 오른쪽 b2 위 b3 아래, b4 발사(II), b5 점프(I). 시작 = RUN. SELECT = 일시 정지
pads_to_ports:
        lda padnew
        and #$04
        beq @run
        lda a:game_running+R
        beq @run
        stz padnew
        lda #1
        sta paused
@hold:  lda padnew              ; 다시 SELECT 를 누를 때까지
        and #$0C
        beq @hold
        stz paused
        stz padnew
@run:   clx
        jsr @conv
        sta io_p1
        ldx #1
        jsr @conv
        sta io_p2
        ldy #$FF
        lda padnew
        and #$08                ; RUN
        beq :+
        ldy #$F7                ; b3 = 시작 1
:       lda padnew+1
        and #$08
        beq :+
        tya
        and #$EF                ; b4 = 시작 2
        tay
:       sty io_system
        stz padnew
        stz padnew+1
        rts
@conv:  ldy pad,x
        cla
        sty z:kt                ; b7 왼쪽 b6 아래 b5 오른쪽 b4 위 b3 RUN b2 SEL b1 II b0 I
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

        .include "sound.asm"

        .segment "VECTORS"
        .word brk_stop, irq_vdc, irq_timer, irq_none, reset
        .segment "TABLES"
        .include "tables.asm"
        .segment "NATIVE"
        .include "video/start.asm"
        .include "video/frame.asm"
        .include "video/background.asm"
        .include "video/scenes.asm"
        .include "video/text_pages.asm"
        .include "video/score_line.asm"
        .include "video/sprites.asm"
        .include "video/colors.asm"
; 옮긴 게임: 6809 명령마다 그것을 대신하는 HuC6280 코드 위에 주석으로 남아 있다
        .segment "CODE0"             ; 뱅크 4-5, $A000-$DFFF
        .include "code0/enemy_helpers.asm"
        .include "code0/boot_and_flow.asm"
        .include "code0/color_anim.asm"
        .include "code0/enemy_common.asm"
        .include "code0/enemy_types_1.asm"
        .include "code0/enemy_types_2.asm"
        .include "code0/enemy_common_2.asm"
        .include "code0/enemy_types_1_2.asm"
        .include "code0/enemy_types_2_2.asm"
        .include "code0/enemy_types_3.asm"
        .include "code0/enemy_common_3.asm"
        .include "code0/enemy_types_2_3.asm"
        .include "code0/enemy_types_3_2.asm"
        .include "code0/enemy_common_4.asm"
        .include "code0/enemy_types_3_3.asm"
        .include "code0/enemy_types_4.asm"
        .include "code0/enemy_common_5.asm"
        .include "code0/enemy_types_1_3.asm"
        .include "code0/enemy_types_2_4.asm"
        .include "code0/enemy_types_3_4.asm"
        .include "code0/enemy_types_4_2.asm"
        .include "code0/data_stage.asm"
        .include "code0/jump_tables.asm"

        .segment "CODE1"             ; 뱅크 6-7, $A000-$DFFF
        .include "code1/start_and_lives.asm"
        .include "code1/game_steps.asm"
        .include "code1/aim_collision.asm"
        .include "code1/input_player.asm"
        .include "code1/boss_jumper.asm"
        .include "code1/boss_dropper.asm"
        .include "code1/enemy_helpers.asm"
        .include "code1/boot_and_flow.asm"
        .include "code1/color_anim.asm"
        .include "code1/boot_and_flow_2.asm"
        .include "code1/play_frame.asm"
        .include "code1/player_control.asm"
        .include "code1/player_shots.asm"
        .include "code1/enemy_shots.asm"
        .include "code1/foot_enemies.asm"
        .include "code1/foot_enemies2.asm"
        .include "code1/foes_corridor.asm"
        .include "code1/enemy_shots_2.asm"
        .include "code1/foot_enemies_2.asm"
        .include "code1/foot_enemies2_2.asm"
        .include "code1/foes_corridor_2.asm"
        .include "code1/spawn.asm"
        .include "code1/stage_flow.asm"
        .include "code1/color_anim_2.asm"
        .include "code1/enemy_common.asm"
        .include "code1/enemy_types_1.asm"
        .include "code1/enemy_types_2.asm"
        .include "code1/enemy_types_3.asm"
        .include "code1/enemy_types_4.asm"
        .include "code1/jump_tables.asm"

        .segment "CODE2"             ; 뱅크 8-9, $A000-$DFFF
        .include "code2/input_player.asm"
        .include "code2/sprite_engine.asm"
        .include "code2/play_frame.asm"
        .include "code2/player_control.asm"
        .include "code2/player_shots.asm"
        .include "code2/player_corridor.asm"
        .include "code2/player_control_2.asm"
        .include "code2/player_shots_2.asm"
        .include "code2/player_corridor_2.asm"
        .include "code2/player_stage_end.asm"
        .include "code2/obj_script.asm"
        .include "code2/player_stage_end_2.asm"
        .include "code2/player_control_3.asm"
        .include "code2/player_shots_3.asm"
        .include "code2/player_stage_end_3.asm"
        .include "code2/foot_enemies.asm"
        .include "code2/foot_enemies2.asm"
        .include "code2/obj_script_2.asm"
        .include "code2/map_draw.asm"
        .include "code2/enemy_common.asm"
        .include "code2/jump_tables.asm"

        .segment "CODE3"             ; 뱅크 10-11, $A000-$DFFF
        .include "code3/power_on.asm"
        .include "code3/boot_and_flow.asm"
        .include "code3/power_on_2.asm"
        .include "code3/start_and_lives.asm"
        .include "code3/game_steps.asm"
        .include "code3/aim_collision.asm"
        .include "code3/hiscore_entry.asm"
        .include "code3/input_player.asm"
        .include "code3/boot_and_flow_2.asm"
        .include "code3/game_steps_2.asm"
        .include "code3/boot_and_flow_3.asm"
        .include "code3/play_frame.asm"
        .include "code3/player_shots.asm"
        .include "code3/foot_enemies.asm"
        .include "code3/foot_enemies2.asm"
        .include "code3/obj_script.asm"
        .include "code3/stage_flow.asm"
        .include "code3/map_draw.asm"
        .include "code3/color_anim.asm"
        .include "code3/enemy_common.asm"
        .include "code3/enemy_types_1.asm"
        .include "code3/enemy_types_2.asm"
        .include "code3/enemy_types_3.asm"
        .include "code3/enemy_types_4.asm"
        .include "code3/data_enemies_2.asm"
        .include "code3/jump_tables.asm"

        .segment "CODE4"             ; 뱅크 12-13, $A000-$DFFF
        .include "code4/text_commands.asm"
        .include "code4/aim_collision.asm"
        .include "code4/input_player.asm"
        .include "code4/boot_and_flow.asm"
        .include "code4/play_frame.asm"
        .include "code4/player_corridor.asm"
        .include "code4/player_stage_end.asm"
        .include "code4/enemy_shots.asm"
        .include "code4/foot_enemies.asm"
        .include "code4/foot_enemies2.asm"
        .include "code4/foes_corridor.asm"
        .include "code4/spawn.asm"
        .include "code4/enemy_common.asm"
        .include "code4/enemy_types_1.asm"
        .include "code4/enemy_types_2.asm"
        .include "code4/enemy_types_3.asm"
        .include "code4/enemy_types_4.asm"
        .include "code4/jump_tables.asm"

        .segment "CODE5"             ; 뱅크 14-15, $A000-$DFFF
        .include "code5/input_player.asm"
        .include "code5/boss_jumper.asm"
        .include "code5/boss_dropper.asm"
        .include "code5/enemy_helpers.asm"
        .include "code5/player_control.asm"
        .include "code5/player_shots.asm"
        .include "code5/player_corridor.asm"
        .include "code5/player_stage_end.asm"
        .include "code5/enemy_shots.asm"
        .include "code5/foot_enemies.asm"
        .include "code5/foot_enemies2.asm"
        .include "code5/foes_corridor.asm"
        .include "code5/obj_script.asm"
        .include "code5/map_draw.asm"
        .include "code5/enemy_types_1.asm"
        .include "code5/enemy_types_3.asm"
        .include "code5/enemy_types_4.asm"
        .include "code5/data_enemies_2.asm"
        .include "code5/enemy_types_4_2.asm"
        .include "code5/data_enemies_2_2.asm"
        .include "code5/enemy_types_4_3.asm"
        .include "code5/data_enemies_2_3.asm"
        .include "code5/jump_tables.asm"

        .segment "CODE6"             ; 뱅크 16-17, $A000-$DFFF
        .include "code6/start_and_lives.asm"
        .include "code6/input_player.asm"
        .include "code6/boss_jumper.asm"
        .include "code6/player_control.asm"
        .include "code6/player_shots.asm"
        .include "code6/player_corridor.asm"
        .include "code6/player_stage_end.asm"
        .include "code6/enemy_shots.asm"
        .include "code6/foot_enemies.asm"
        .include "code6/foot_enemies2.asm"
        .include "code6/foes_corridor.asm"
        .include "code6/spawn.asm"
        .include "code6/stage_flow.asm"
        .include "code6/map_draw.asm"
        .include "code6/enemy_common.asm"
        .include "code6/enemy_types_1.asm"
        .include "code6/enemy_types_2.asm"
        .include "code6/enemy_types_3.asm"
        .include "code6/enemy_types_4.asm"

; 아케이드 ROM의 자료, 그림, 소리
        .include "arcade_rom/bank0.asm"
        .include "arcade_rom/bank1.asm"
        .include "arcade_rom/bank5.asm"
        .include "arcade_rom/bank6.asm"
        .include "arcade_rom/bank7.asm"
        .include "arcade_rom/bank8.asm"
        .include "arcade_rom/bank9.asm"
        .include "arcade_rom/bankA.asm"
        .include "arcade_rom/bankB.asm"
        .include "rom_gfx.asm"
        .include "rom_sound.asm"
