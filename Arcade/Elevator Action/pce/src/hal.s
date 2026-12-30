; 엘리베이터 액션 PC엔진판: 화면, 인터럽트, 조작 처리(손으로 쓴 부분)
;
; 아케이드는 타일맵 세 장(글자 > 스프라이트 > 건물 > 엘리베이터)을 겹치지만 PC엔진의 배경은 한 장이다.
;   - 글자 층은 화면 위 16줄과 아래 32줄에만 있고 불투명하다. 화면을 세 토막으로 나눠 그 자리에 글자 층을 보인다.
;   - 건물과 엘리베이터는 한 장에 합친다. 엘리베이터 통로 21열은 건물 타일과, 세로로 어긋난 엘리베이터
;     타일 두 개를 겹친 결과를 미리 만들어 두고(tools/gfx.py) 틱마다 골라 넣는다.
;   - 건물은 색 1~7, 엘리베이터는 색 9~15 를 써서 한 팔레트에 함께 들어간다.
.setcpu "huc6280"
.include "pce.inc"
.include "equ.inc"
.include "zp.inc"
.include "hal.inc"
.import irq_main, boot

BAT_W     = 128                 ; 배경 128 x 32칸: 0~31열 건물, 64~95열 글자, 127열은 31열의 사본
V_TILE    = $1000               ; 타일 256개(글자와 건물)  타일 번호 $100~
V_COMP    = $2000               ; 겹친 타일                타일 번호 $200~
V_SATB    = $5F00
V_SPR     = $6000               ; 스프라이트 128개
BK_MAP    = 8                   ; 지도, 팔레트, 매연 글꼴
BK_TG     = 9
BK_TT     = 10
BK_CG     = 21
BK_CT     = 13
BK_XG     = 15
BK_XT     = 16
BK_SPR    = 17
WIN       = $C000               ; 자료 뱅크를 끼우는 자리(6번 페이지)
X_CLS     = WIN                 ; 건물 타일의 종류(0 불투명, 1 빈 타일, 2~ 테두리)
X_ID3     = WIN+$100            ; 엘리베이터 타일의 짧은 번호
X_RLO     = WIN+$200
X_RHI     = WIN+$240
X_TAB     = WIN+$300

satbuf    = $3200               ; 스프라이트 표 48칸 x 8 은 못 들어가므로 32칸 x 8
rampool   = $3310               ; 램에서 도는 복사 명령
cbuf      = $3400               ; 짜 둔 통로 타일(열마다 46바이트)
tia_op    = rampool             ; tia 원본, $0002, 길이 / rts
tia_src   = rampool+1
tia_len   = rampool+5

.macro vreg n
        lda #n
        sta zVREG
        sta a:VDC_AR
.endmacro

.segment "HAL"
;==============================================================================
; [파일] video/boot.s  전원을 켠 뒤의 준비
;==============================================================================
;------------------------------------------------------------------------------
; 전원을 켜면
;   HuC6280 은 전원이 들어오면 7번 페이지($E000~$FFFF)에 롬의 0번 뱅크만 보인다. 이 파일들이 그 뱅크에 있다.
;   페이지마다 8KB 이고 tam 명령으로 뱅크를 끼운다. 이 게임의 배치는 이렇다.
;     0번 $0000  하드웨어(FFh 뱅크)          1번 $2000  램 8KB(F8h 뱅크). 제로 페이지 $2000, 스택 $2100
;     2~5번 $4000~$BFFF 1~4번 뱅크: 늘 보이는 게임 코드(FIX)
;     6번 $C000  바꿔 끼우는 자리: 5, 6, 7번 뱅크의 게임 코드(OVA, OVB, OVC)와 그림, 지도 자료
;     7번 $E000  0번 뱅크: 화면, 인터럽트, 조작(여기)
.export hal_reset
hal_reset:
        sei
        csh                     ; CPU 를 7.16MHz 로
        cld                     ; 10진 계산은 필요한 곳에서만 켠다
        lda #$FF
        tam #$01                ; 0번 페이지 = 하드웨어
        tax
        lda #$F8
        tam #$02                ; 1번 페이지 = 램
        txs
        lda #1                  ; 1~4번 뱅크를 $4000~$BFFF 에 늘 끼워 둔다
        tam #$04
        lda #2
        tam #$08
        lda #3
        tam #$10
        lda #4
        tam #$20
        lda #6                  ; 6번 뱅크(첫 화면 준비 코드)를 $C000 에
        tam #$40
        lda #$07
        sta IRQ_MASK            ; 인터럽트를 모두 막는다
        stz TIMER_CTL           ; 타이머는 쓰지 않는다
        stz $2000               ; 램 8KB 를 비운다
        tii $2000,$2001,$1FFF
        lda #$E3                ; tia 명령을 램에 만든다
        sta tia_op
        lda #<VDC_DL
        sta tia_op+3
        lda #>VDC_DL
        sta tia_op+4
        stz tia_len+1
        lda #$60
        sta tia_len+2
        ; tia 는 HuC6280 의 묶음 옮기기 명령이다. 원본 주소와 길이가 명령 속에 박혀 있어서, 램에 만들어 놓고
        ; 원본(tia_src)과 길이(tia_len)만 고쳐 가며 부른다. 받는 곳은 늘 비디오 램의 자료 창구($0002)다
        ; VDC
        lda a:VDC_AR            ; 까닭을 읽는다. 읽으면 요청이 지워진다
        clx
@v:     lda vdc_init,x
        cmp #$FF                ; FF 가 끝 표시
        beq @v1
        sta a:VDC_AR
        inx
        lda vdc_init,x          ; (레지스터 번호, 아래, 위) 세 바이트씩
        sta a:VDC_DL
        inx
        lda vdc_init,x
        sta a:VDC_DH
        inx
        bra @v
@v1:    lda #$04                ; 점 클럭 5.37MHz, 262줄
        sta VCE_CR
        ; 비디오 램을 비운다
        st0 #0
        st1 #0
        st2 #0
        st0 #2
        ldx #$80
        cly
@c:     st1 #0
        st2 #0
        iny
        bne @c
        dex
        bne @c
        ; 스프라이트 그림은 한 번만 올린다
        lda #<V_SPR
        ldy #>V_SPR
        jsr vset
        lda #BK_SPR
        ldx #$40                ; 32바이트 x 256 = 8KB 씩 두 번
        jsr vbank
        lda #BK_SPR+1
        jsr vbank
        ; 팔레트를 모두 검정으로
        stz VCE_AL
        stz VCE_AH
        cly
        clx
@p:     stz VCE_DL
        stz VCE_DH
        iny
        bne @p
        inx
        cpx #2
        bne @p
        lda #$FF
        sta h_cb1
        sta h_cb2
        sta IN_P1
        sta IN_P2
        sta IN_SYS
        lda #$EF
        sta IN_MISC             ; 서비스 동전은 없고 기울지도 않았음
        stz h_pal
        sta h_gset
        jsr hal_snd_init
        lda #6
        tam #$40
        lda #$0C
        sta h_crm
        sta h_crt
        st0 #5                  ; 화면 주사와 줄 인터럽트를 켠다
        st1 #$0C
        st2 #0
        lda #$05
        sta IRQ_MASK            ; IRQ1 만 받는다
        cli
        jmp boot

; VDC 레지스터의 처음 값: 번호, 아래 바이트, 위 바이트
vdc_init:
        .byte $05,$00,$00       ; 화면과 인터럽트를 모두 끈다
        .byte $06,$00,$00       ; 줄 인터럽트 자리
        .byte $07,$00,$02       ; 가로 위치 512점 = 64열(글자 층)부터 보인다
        .byte $08,$10,$00       ; 세로 위치 16. 아케이드 화면은 16번 줄부터 보인다
        .byte $09,$30,$00       ; 배경 128 x 32칸
        .byte $0A,$02,$02       ; 가로 256점
        .byte $0B,$1F,$04       ; 가로 32칸
        .byte $0C,$02,$17       ; 세로 224줄
        .byte $0D,$DF,$00       ; 보이는 줄 수 - 1
        .byte $0E,$0C,$00       ; 화면 아래의 여백
        .byte $0F,$00,$00       ; 묶음 옮기기(DMA)는 쓰지 않는다
        .byte $13,<V_SATB,>V_SATB ; 스프라이트 표의 자리
        .byte $FF

;------------------------------------------------------------------------------
; 비디오 램에 쓸 자리를 정한다(A 아래, Y 위)
;   zVREG 에는 지금 고른 VDC 레지스터 번호를 늘 적어 둔다. 인터럽트가 다른 레지스터를 만진 뒤 이 값을 보고 되돌린다
;   0번 = 쓸 주소, 2번 = 자료. 부른 뒤에는 자료 창구(VDC_DL, VDC_DH)에 쓰기만 하면 된다
vset:
        pha
        lda #0
        sta zVREG
        sta a:VDC_AR
        pla
        sta a:VDC_DL
        sty a:VDC_DH
        lda #2
        sta zVREG
        sta a:VDC_AR
        rts
; 뱅크 A 의 8KB 를 비디오 램에 올린다
vbank:
        tam #$40
        clx                     ; 256번
        ; X = 32바이트 묶음 수(0 이면 256), 자료는 $C000 부터
vblk:
        lda #<WIN
        sta tia_src
        lda #>WIN
        sta tia_src+1
        lda #32
        sta tia_len
@l:     jsr tia_op              ; 32바이트씩 끊어서 줄 인터럽트를 오래 막지 않는다
        clc
        lda tia_src
        adc #32
        sta tia_src
        bcc @k
        inc tia_src+1
@k:     dex
        bne @l
        rts

;------------------------------------------------------------------------------
;==============================================================================
; [파일] video/load.s  그림, 팔레트 벌, 지도 읽기
;==============================================================================
;------------------------------------------------------------------------------
; 그림 묶음 A(0 게임, 1 제목)를 비디오 램에 올린다. 본 흐름에서 화면이 꺼진 채 부른다
;   타일 256개(8KB)와, 엘리베이터 통로에 쓰는 겹친 타일(게임 824개, 제목 463개)을 함께 올린다.
;   올리는 동안 h_vlock 을 켜 두면 화면 주사 처리가 비디오 램을 건드리지 않는다.
hal_load_gfx:
        and #1
        cmp h_gset              ; 이미 올라가 있으면 그대로
        beq @same
        sta h_gset
        tax
        lda #1
        sta h_vlock
        tma #$40
        pha
        phx
        lda #<V_TILE
        ldy #>V_TILE
        jsr vset
        plx
        phx
        lda gs_tile,x
        jsr vbank
        lda #<V_COMP
        ldy #>V_COMP
        jsr vset
        plx
        phx
        lda gs_comp,x           ; 꽉 찬 뱅크들(zFJ 는 인터럽트가 지켜 준다)
        sta zFJ
        lda gs_cful,x
        sta zFJ+1
@b:     lda zFJ
        jsr vbank
        inc zFJ
        dec zFJ+1
        bne @b
        plx
        lda zFJ
        tam #$40
        lda gs_clen,x           ; 마지막 뱅크의 남은 묶음
        tax
        beq @n
        jsr vblk
@n:     pla
        tam #$40
        stz h_vlock
@same:  jmp hal_dirty_all
gs_tile:.byte BK_TG,BK_TT
gs_comp:.byte BK_CG,BK_CT
.include "gfx.inc"
gs_cful:.byte COMPG_B,COMPT_B
gs_clen:.byte COMPG_N,COMPT_N

; 매연 글꼴 타일 13개(글자 $E0~)
hal_smoke_font:
        lda #1
        sta h_vlock
        tma #$40
        pha
        lda #<(V_TILE+$E0*16)
        ldy #>(V_TILE+$E0*16)
        jsr vset
        lda #BK_MAP
        tam #$40
        lda #<(WIN+$1B00+640)
        sta tia_src
        lda #>(WIN+$1B00+640)
        sta tia_src+1
        lda #32
        sta tia_len
        ldx #13
@l:     jsr tia_op
        clc
        lda tia_src
        adc #32
        sta tia_src
        bcc @k
        inc tia_src+1
@k:     dex
        bne @l
        pla
        tam #$40
        lda #$FE                ; 그림이 바뀌었으니 다음에 묶음을 다시 올리게 한다
        sta h_gset
        stz h_vlock
        rts

; 팔레트 벌 번호를 정한다. 색은 다음 화면 주사 때 up_pal 이 넣는다
hal_set_palette:
        sta h_pal
        rts

;------------------------------------------------------------------------------
; 건물 지도에서 한 줄(32칸)을 읽는다. zHL = 줄 x 32 (그대로 돌려준다)
hal_maprow_read:
        tma #$40
        pha
        lda #BK_MAP
        tam #$40
        lda zL
        sta zE
        clc
        lda zH
        adc #>WIN
        sta zD
        ldy #31
@l:     lda (zE),y
        sta maprow_buf,y
        dey
        bpl @l
        pla
        tam #$40
        rts

;==============================================================================
; [파일] video/dirty.s  게임 코드가 부르는 화면 쓰기
;==============================================================================
;------------------------------------------------------------------------------
; 게임 코드는 아케이드처럼 '화면 메모리' 에 타일 번호를 쓴다. 다만 그 자리가 PC엔진에서는 램이다.
;   타일맵 1(글자) = $2400, 타일맵 2(건물) = $2800, 타일맵 3(엘리베이터) = $2C00. 저마다 32 x 32칸, 1바이트씩.
;   쓴 다음에는 그 줄에 표시를 남기고(dirty_txt, dirty_map), 화면 주사 때 up_rows 가 표시된 줄만 비디오 램에 올린다.
;   엘리베이터 층은 표시가 필요 없다. 통로 열은 틱마다 새로 짜기 때문이다(compose).
; 지도 한 줄을 [zHL] 에서 타일맵 2 의 [zDE] 로 옮기고 표시한다
hal_map_row:
        ldy #31
@l:     lda (zL),y
        sta (zE),y
        dey
        bpl @l
; zDE 가 가리키는 줄을 다시 올리게 표시한다. 레지스터를 모두 지킨다
hal_dirty_de:
        pha
        lda zD
        ldy zE
        bra dirty
hal_dirty_hl:
        pha
        lda zH
        ldy zL
dirty:                          ; A = 주소 위, Y = 주소 아래
        cmp #$2C
        bcs @out
        cmp #$28                ; $24xx~$27xx 는 글자 층, $28xx~$2Bxx 는 건물 층
        php                     ; 돌려받은 플래그를 지킨다. 부른 쪽이 캐리나 0 을 볼 수 있다
        and #3                  ; 줄 번호 = 주소의 비트9~5
        asl a
        asl a
        asl a
        sta zT9
        tya
        lsr a
        lsr a
        lsr a
        lsr a
        lsr a
        ora zT9
        tay
        lda h_busy              ; 본 흐름이 쓰면 두 번 올린다(쓰는 도중에 올렸을 수도 있어서)
        eor #1                  ; 화면 주사 처리 안에서 쓰면 한 번이면 된다
        inc a
        plp
        bcs @m
        sta dirty_txt,y
        pla
        rts
@m:     sta dirty_map,y
@out:   pla
        rts
hal_dirty_credit:               ; 크레딧과 목숨이 있는 29번 줄
        pha
        lda #2
        sta dirty_txt+29
        pla
        rts
hal_dirty_map12:
        pha
        lda #2
        sta dirty_map+12
        pla
        rts
hal_dirty_action:               ; ACTION 글자가 놓이는 줄
        pha
        phx
        lda #2
        ldx #8
@l:     sta dirty_map+13,x
        dex
        bpl @l
        plx
        pla
        rts
hal_dirty_all:
        pha
        phx
        lda #2
        ldx #63
@l:     sta dirty_txt,x
        dex
        bpl @l
        plx
        pla
        rts
; 타일 두 개를 [zHL] 에서 타일맵 2 의 [zDE] 로. zHL, zDE 는 2씩 늘어난다
hal_map_tile2:
        jsr hal_dirty_de
        lda (zL)
        sta (zE)
        ldy #1
        lda (zL),y
        sta (zE),y
        clc
        lda zL
        adc #2
        sta zL
        bcc @a
        inc zH
@a:     clc
        lda zE
        adc #2
        sta zE
        bcc @b
        inc zD
@b:     rts
; 옥상 장면의 줄 타일 두 개
hal_rope_put:
        ldx rope_vram1
        stx zL
        ldx rope_vram1+1
        stx zH
        jsr hal_dirty_hl
        lda rope_tile1
        sta (zL)
        ldx rope_vram2
        stx zL
        ldx rope_vram2+1
        stx zH
        jsr hal_dirty_hl
        lda rope_tile2
        sta (zL)
        rts
; 점수 줄 26글자. 바뀐 글자가 있을 때만 다시 올린다
hal_score_line:
        ldx #25
        cly
@l:     lda score_text,x
        cmp VRAM_TXT+$63,x
        beq @s
        sta VRAM_TXT+$63,x
        iny
@s:     dex
        bpl @l
        tya
        beq @n
        lda #2
        sta dirty_txt+3
@n:     rts
; BCD 3바이트 더하기: [zDE] += [zHL]
hal_bcd_add3:
        clc
        sed
        lda (zE)
        adc (zL)
        sta (zE)
        ldy #1
        lda (zE),y
        adc (zL),y
        sta (zE),y
        iny
        lda (zE),y
        adc (zL),y
        sta (zE),y
        cld
        stz zB
        rts
; 스프라이트 24칸을 하드웨어 순서로 옮긴다. 첫 칸이 맨 앞이다
hal_spr_copy:
        tii spr_sorted,SPRRAM+$7C,4
        tii spr_sorted+4,SPRRAM,32          ; 한 번에 옮기면 400사이클 동안 줄 인터럽트가 막혀 화면 나누기가 늦을 수 있다
        tii spr_sorted+36,SPRRAM+32,32
        tii spr_sorted+68,SPRRAM+$60,28
        rts
; [숨은 글자] 위와 총을 누르고 있는 동안 TAITO 를 보인다
hal_secret:
        jsr sec_held
        bne @r
        ldx #4
@l:     lda sec_txt,x
        sta VRAM_TXT+$22E,x
        dex
        bpl @l
        lda #2
        sta dirty_txt+17
@w:     jsr sec_held
        beq @w
        ldx #4
@c:     stz VRAM_TXT+$22E,x
        dex
        bpl @c
        lda #2
        sta dirty_txt+17
@r:     rts
sec_held:
        lda IN_P1
        ora #$C0
        cmp #$E7
        rts
sec_txt:.byte $31,$1C,$2C,$31,$2F

;------------------------------------------------------------------------------
; 아케이드 CPU(Z80)의 명령 가운데 여러 바이트가 드는 것: 뒷면 레지스터 맞바꾸기와 묶음 옮기기
rt_exx:
        ldx zC
        ldy zC2
        stx zC2
        sty zC
        ldx zB
        ldy zB2
        stx zB2
        sty zB
        ldx zE
        ldy zE2
        stx zE2
        sty zE
        ldx zD
        ldy zD2
        stx zD2
        sty zD
        ldx zL
        ldy zL2
        stx zL2
        sty zL
        ldx zH
        ldy zH2
        stx zH2
        sty zH
        rts
rt_ldir:
        lda (zL)
        sta (zE)
        inc zL
        bne @a
        inc zH
@a:     inc zE
        bne @b
        inc zD
@b:     lda zC
        bne @c
        dec zB
@c:     dec zC
        bne rt_ldir
        lda zB
        bne rt_ldir
        rts
rt_lddr:
        lda (zL)
        sta (zE)
        lda zL
        bne @a
        dec zH
@a:     dec zL
        lda zE
        bne @b
        dec zD
@b:     dec zE
        lda zC
        bne @c
        dec zB
@c:     dec zC
        bne rt_lddr
        lda zB
        bne rt_lddr
        rts

;------------------------------------------------------------------------------
;==============================================================================
; [파일] video/far.s  뱅크를 넘는 부르기
;==============================================================================
;------------------------------------------------------------------------------
; 다른 뱅크의 루틴 부르기. X = 번호. A 와 플래그, 제로 페이지의 레지스터(zBC, zDE, zHL ...)를 그대로 전한다
;   게임 코드는 32KB 가 넘어서 5, 6, 7번 뱅크로 나누어 $C000 에 바꿔 끼운다. 다른 뱅크의 루틴을 부를 때는
;   F_이름 을 부른다. F_이름 은 X 에 번호를 넣고 여기로 뛰며, 여기서 뱅크를 끼우고 부른 뒤 되돌린다.
.export far_do
far_do:
        sta zFA
        tma #$40
        pha
        lda far_bank,x
        tam #$40
        lda far_lo,x
        sta zFJ
        lda far_hi,x
        sta zFJ+1
        lda zFA
        jsr @j                  ; 루틴을 부른다
        sta zFA
        php
        pla
        sta zFP
        pla
        tam #$40
        lda zFP
        pha
        lda zFA
        plp
        rts
@j:     jmp ($2000+zFJ)
.include "far_tab.inc"

;------------------------------------------------------------------------------
;==============================================================================
; [파일] video/irq.s  인터럽트와 화면 나누기
;==============================================================================
;------------------------------------------------------------------------------
; IRQ1: 줄 인터럽트와 화면 주사
;   PC엔진은 배경이 한 장뿐이라 화면을 위에서부터 세 토막으로 나누어 보인다.
;     0~15줄    글자 층(점수). 배경의 64열부터
;     16~191줄  건물 층. 배경의 0열에서 한 점 오른쪽, 세로 위치는 건물 스크롤
;     192~223줄 글자 층(목숨, 크레딧)
;   토막이 바뀌는 줄에서 줄 인터럽트가 걸리고, raster 가 가로세로 위치와 스프라이트 켜기를 바꾼다.
;   글자 토막에서는 스프라이트를 끈다. 아케이드에서도 글자 층이 스프라이트를 가린다.
hal_irq1:
        pha
        phx
        phy
        cld
        lda a:VDC_AR
        bit #$04
        beq @novr
        jsr raster
        bra @out1
@novr:  bit #$20
        bne vblank
@out1:  lda zVREG
        sta a:VDC_AR
        ply
        plx
        pla
hal_rti:
        rti

SPL1    = 16                    ; 가운데 화면의 첫 줄
SPL2    = 192                   ; 아래 글자 토막의 첫 줄
; 화면 나누기: 정한 줄의 바로 앞 줄에서 걸리고, 바꾼 값은 다음 줄부터 듣는다
;   한 줄은 455사이클이다. 인터럽트를 막는 시간이 220사이클을 넘으면 값이 한 줄 늦게 들어가 화면이 한 줄 떨린다.
;   그래서 묶음 옮기기는 32바이트(209사이클)까지만 하고, 인터럽트를 막는 구간도 짧게 둔다.
;   zRS 가 0 이면 첫째 나누기(16줄), 1 이면 둘째 나누기(192줄)다.
raster:
        ldy #17                 ; 줄 인터럽트는 그 줄을 그리기 직전에 걸린다. 100사이클쯤 기다려
@w:     dey                     ; 그 줄이 시작된 다음에 써야 언제나 다음 줄부터 듣는다
        bne @w
        lda zRS
        bne @r2
        inc zRS
        lda h_mid
        beq @txt
        st0 #7                  ; 가로 위치
        st1 #<1023              ; 건물 층은 한 점 오른쪽으로 밀려 있다
        st2 #>1023
        st0 #8                  ; 세로 위치 = 스크롤 + 이 줄의 번호 + 16 - 1
        clc
        lda h_scr
        adc #SPL1+16-1
        sta a:VDC_DL
        stz a:VDC_DH
        st0 #5                  ; 가운데 토막은 스프라이트도 켠다
        lda h_crm
        sta a:VDC_DL
@txt:   st0 #6                  ; 다음 줄 인터럽트를 192줄 앞에 건다
        st1 #<(64+SPL2-1)
        st2 #>(64+SPL2-1)
        rts
@r2:    st0 #7
        st1 #<512
        st2 #>512
        st0 #8
        st1 #<(SPL2+16-1)
        st2 #0
        st0 #5
        lda h_crt
        sta a:VDC_DL
        rts

; 화면 주사가 끝났을 때
;   먼저 첫 토막(글자 층)에 쓸 값을 넣고 줄 인터럽트를 다시 건다. 그다음 vb_main 이 길게 일하는 동안에는
;   인터럽트를 열어 두므로 줄 인터럽트가 그 가운데로 끼어들 수 있다. vb_main 이 한 주사를 넘기면(h_busy)
;   겹쳐 들어온 화면 주사는 화면 값만 바꾸고 돌아간다.
vblank:
        stz zRS
        st0 #7
        st1 #<512
        st2 #>512
        st0 #8
        st1 #16
        st2 #0
        st0 #6
        st1 #<(64+SPL1-1)
        st2 #>(64+SPL1-1)
        st0 #5
        lda h_crt
        sta a:VDC_DL
        inc h_frame
        lda h_busy
        bne @late               ; 앞의 처리가 아직 안 끝났다. 세어 두었다가 끝나는 대로 이어서 한다
        inc h_busy
        lda zVREG
        pha
        ldx #zFT
@s:     lda $2000,x             ; 제로 페이지의 레지스터를 스택에 맡긴다
        pha
        dex
        bpl @s
        lda zFA
        pha
        lda zFP
        pha
        lda zFJ
        pha
        lda zFJ+1
        pha
        lda zT9
        pha
        tma #$40
        pha
        cli
        jsr vb_all             ; 되돌리는 동안에도 줄 인터럽트는 받는다. 막으면 화면 나누기가 한 줄 늦는다
        pla
        tam #$40
        pla
        sta zT9
        pla
        sta zFJ+1
        pla
        sta zFJ
        pla
        sta zFP
        pla
        sta zFA
        clx
@l:     pla
        sta $2000,x
        inx
        cpx #zFT+1
        bne @l
        sei
        pla
        sta zVREG
        stz h_busy
        bra @skip
@late:  lda h_late
        cmp #3
        bcs @skip
        inc h_late
@skip:  lda zVREG
        sta a:VDC_AR
        ply
        plx
        pla
        rti

;------------------------------------------------------------------------------
; 화면 주사 때 하는 일(줄 인터럽트는 받는다)
;   차례: 1) 앞서 짜 둔 그림을 비디오 램에 올린다  2) 화면을 켤지 정한다  3) 소리  4) 패드
;         5) 아케이드의 화면 주사 처리(irq_main)  6) 게임이 한 틱을 마쳤으면(h_tick) 다음 그림을 램에 짜 둔다
;   비디오 램에 올리는 일은 주사가 끝난 직후에만 하므로 그리는 도중의 그림이 보이지 않는다.
;   그림을 짜는 주사는 할 일이 많아 다음 주사까지 넘어갈 때가 있다(땅 가까운 층이 그렇다). 그때 놓친 주사를
;   그냥 버리면 게임은 네 주사에 한 틱이 아니라 다섯 주사에 한 틱이 되고 음악도 그만큼 느려진다.
;   그래서 놓친 수(h_late)만큼 3)~6)을 곧바로 더 돌려 소리와 틱 세기를 따라잡는다.
vb_all: jsr vb_main
@a:     lda h_late
        beq @r
        dec h_late
        jsr vb_work
        bra @a
@r:     rts
vb_main:
        lda h_hold
        pha
        lda h_vlock
        bne @nov
        jsr upload
@nov:   pla                     ; 꺼져 있던 화면은 다 올린 다음, 다시 올릴 줄도 없을 때 켠다
        bpl @nr
        lda h_mrow
        cmp #4
        bcs @nr
        stz h_hold
        vreg 5                  ; 이번 화면의 윗줄부터 켜지게 바로 써 둔다
        lda #$8C
        sta a:VDC_DL
@nr:    ; 화면 켜기
        lda VIDMODE
        and #$F0
        sta h_disp
        bne @hold
        inc a                   ; 화면이 꺼졌었다: 다음 틱의 그림을 다 올릴 때까지 켜지 않는다
        sta h_hold              ; (안 그러면 통로가 빈 건물이 몇 장 보인다)
        bra @off
@hold:  lda h_hold
        beq @lit
        stz h_disp
        bra @off
@lit:
        lda #$CC                ; 배경 + 스프라이트 + 인터럽트
        sta h_crm
        lda #$8C                ; 배경만
        sta h_crt
        bra @on
@off:   lda #$0C
        sta h_crm
        sta h_crt
@on:
vb_work = *
        jsr hal_snd_frame
        jsr pads
        jsr irq_main          ; 옮겨 온 원래의 화면 주사 처리
        lda h_tick
        beq @done
        lda h_vlock             ; 본 흐름이 비디오 램을 쓰는 중이면 다음 주사로 미룬다
        bne @done
        stz h_tick
        ldx screen_mode
        cpx #7                  ; 스테이지 준비 중에는 엘리베이터가 아직 없다. 첫 진짜 틱을 기다린다
        beq @done
        lda mid_tab,x
        sta h_nmid
        beq @txt
        jsr compose
        jsr sprites
        bra @rdy
@txt:   jsr spr_off
@rdy:   lda COLBANK1
        sta h_ncb1
        lda COLBANK2
        sta h_ncb2
        lda #1
        sta h_ready
@done:  rts
; h_hold: 화면을 다시 켜기 전의 기다림. 1 = 첫 틱의 그림을 기다림, $80 = 그림을 올렸고 남은 줄만 올리면 됨, 0 = 켬
mid_tab:.byte 0,1,0,0,1,1,1,1,0,0       ; 화면 상태마다 가운데에 보일 층

;------------------------------------------------------------------------------
;==============================================================================
; [파일] video/upload.s  비디오 램에 올리기
;==============================================================================
;------------------------------------------------------------------------------
; 짜 둔 화면을 비디오 램에 올린다
upload:
        lda h_disp              ; 화면이 꺼져 있으면 아직 그리는 중이다
        bne @go
        lda h_ready
        bne @go
        rts
@go:    inc h_noup              ; 색은 짜 둔 그림과 함께 바꾼다. 먼저 바꾸면 정전 때 배경만 먼저 어두워진다
        lda h_disp
        beq @now
        ldx h_ncb1
        ldy h_ncb2
        lda h_ready
        bne @pal
        lda h_noup              ; 그림을 짜지 않는 화면이면 바로 바꾼다
        cmp #8
        bcc @rows
        dec h_noup
@now:   ldx COLBANK1
        ldy COLBANK2
@pal:   jsr up_pal
@rows:  jsr up_rows
        lda h_ready
        beq @old
        stz h_ready
        stz h_noup
        lda h_hold              ; 꺼져 있던 화면을 켤 준비가 됐다
        beq @nh
        lda #$80
        sta h_hold
@nh:    lda h_nmid
        sta h_mid
        lda h_nscr
        sta h_scr
        lda h_mid
        beq @r
        jmp up_cols
@old:   lda h_mrow              ; 건물 줄이 통로의 겹친 타일을 덮었으면 앞서 짠 것을 다시 올린다
        beq @r
        lda h_mid
        beq @r
        jmp up_cols
@r:     rts

; 고친 줄 올리기: 표시가 남은 줄을 32칸씩 올린다. 표시는 올릴 횟수다(1 이나 2)
;   배경 한 칸은 2바이트: 타일 번호(12비트)와 팔레트(4비트). 아케이드 타일 n 은 비디오 램 타일 $100+n 이다.
up_rows:
        stz h_mrow
        ldx #63
@l:     lda dirty_txt,x
        bne @d
@n:     dex
        bpl @l
        rts
@d:     dec dirty_txt,x
        phx
        txa
        and #31                 ; 줄 번호
        tay
        ; 원본: 글자 $2400 + 줄 x 32, 건물 $2800 + 줄 x 32
        stz zQ
        lsr a
        ror zQ
        lsr a
        ror zQ
        lsr a
        ror zQ
        cpx #32
        bcs @map
        adc #$24
        sta zQ+1
        tya                     ; 배경 주소 = 줄 x 128 + 64
        lsr a
        tay
        lda #0
        ror a
        ora #64
        jsr vset
        ldx #1                  ; 팔레트 0, 타일 $100~
        jsr row32
        plx
        bra @n
@map:   inc h_mrow
        clc
        adc #$28
        sta zQ+1
        tya
        lsr a
        tay
        lda #0
        ror a
        phy
        pha
        jsr vset
        ldx #$11                ; 팔레트 1
        jsr row32
        pla
        ply
        ora #127                ; 31열의 사본(왼쪽 끝 한 점)
        jsr vset
        ldy #31
        lda (zQ),y
        sta a:VDC_DL
        stx a:VDC_DH
        plx
        bra @n
row32:  cly
@a:     lda (zQ),y
        sta a:VDC_DL
        stx a:VDC_DH
        iny
        lda (zQ),y
        sta a:VDC_DL
        stx a:VDC_DH
        iny
        lda (zQ),y
        sta a:VDC_DL
        stx a:VDC_DH
        iny
        lda (zQ),y
        sta a:VDC_DL
        stx a:VDC_DH
        iny
        cpy #32
        bne @a
        rts

; 통로 열 올리기: 세로로 쓰도록 비디오 램 증가를 128 로
;   compose 가 cbuf 에 짜 둔 열(23칸 x 2바이트)을 세로로 한 번에 쓴다. 게임은 21열, 제목은 16열이다.
;   배경은 세로로 32칸에서 돌기 때문에, 첫 줄(h_ur0)이 9 를 넘으면 아래쪽과 위쪽 두 토막으로 나누어 쓴다.
up_cols:
        lda h_upd
        beq @x
        vreg 5
        st2 #$18                ; R5 의 위 바이트: 한 칸 쓸 때마다 주소가 128(한 줄) 늘어난다
        lda #<cbuf
        sta tia_src
        lda #>cbuf
        sta tia_src+1
        ; 첫 토막 = min(23, 32 - 첫 줄)
        sec
        lda #32
        sbc h_ur0
        cmp #23
        bcc @m
        lda #23
@m:     asl a
        sta zN1
        sec
        lda #46
        sbc zN1
        sta zN2
        lda h_ur0               ; 첫 줄 x 128
        lsr a
        sta zT1
        lda #0
        ror a
        sta zT0
        clx
@c:     phx
        lda h_ctab
        beq @t
        lda cols_title,x
        bra @cc
@t:     lda cols_game,x
@cc:    sta zCOL
        ora zT0
        ldy zT1
        jsr vset
        lda zN1
        jsr tia_col
        lda zN2
        beq @nx
        lda zCOL
        cly
        jsr vset
        lda zN2
        jsr tia_col
@nx:    plx
        inx
        cpx h_upd
        bne @c
        vreg 5
        st2 #0
@x:     rts
; A 바이트를 옮긴다. 줄 인터럽트를 오래 막지 않게 24바이트씩 끊는다
tia_col:cmp #25
        bcc @s
        pha
        lda #24
        sta tia_len
        jsr tia_op
        jsr adv
        pla
        sec
        sbc #24
@s:     sta tia_len
        jsr tia_op
adv:    clc
        lda tia_src
        adc tia_len
        sta tia_src
        bcc @a
        inc tia_src+1
@a:     rts

;------------------------------------------------------------------------------
; 색 묶음이나 팔레트 벌이 바뀌었으면 색을 다시 넣는다
;   아케이드는 색 묶음(8색) 8벌을 COLBANK1, COLBANK2 로 골라 쓴다. 층은 저마다 0번 색이 투명하다.
;   PC엔진에서는 배경 팔레트 1 하나에 건물(색 1~7)과 엘리베이터(색 9~15)를 함께 넣는다. 타일 그림도
;   엘리베이터 쪽은 색 번호에 8 을 더해 만들어 두었다. 이래야 두 층을 한 칸에 겹칠 수 있다.
;   팔레트 자료는 아케이드의 9비트 색을 PC엔진의 9비트 색으로 옮긴 것이라 색이 정확히 같다.
up_pal: cpx h_cb1               ; X, Y = 쓸 색 묶음
        bne @go
        cpy h_cb2
        bne @go
        lda h_pal
        cmp h_palc
        bne @go
        rts
@go:    stx h_cb1
        sty h_cb2
        lda h_pal
        sta h_palc
        tma #$40
        pha
        lda #BK_MAP
        tam #$40
        ; 자료 = $C000 + $1B00 + 벌 x 128
        lda h_palc
        lsr a
        tax
        lda #0
        ror a
        clc
        adc #<(WIN+$1B00)
        sta zQ
        txa
        adc #>(WIN+$1B00)
        sta zQ+1
        stz VCE_AL
        stz VCE_AH
        ; 배경 팔레트 0: 글자 층. 0번 색은 맨 뒤 바탕색(엘리베이터 묶음의 0번)
        lda h_cb1
        jsr pal8b
        jsr pal8z
        ; 배경 팔레트 1: 1~7 건물, 9~15 엘리베이터
        lda h_cb1
        lsr a
        lsr a
        lsr a
        lsr a
        jsr pal8b
        lda h_cb2
        jsr pal8b
        stz VCE_AL              ; 스프라이트 팔레트 0, 1
        lda #1
        sta VCE_AH
        lda h_cb2
        lsr a
        lsr a
        lsr a
        and #6
        pha
        jsr pal8
        jsr pal8z
        pla
        inc a
        jsr pal8
        jsr pal8z
        lda h_cb1               ; 스프라이트 팔레트 2: 글자 층의 색(보너스 큰 글자용)
        and #7
        jsr pal8
        jsr pal8z
        stz VCE_AL              ; 화면 둘레는 검정
        lda #1
        sta VCE_AH
        stz VCE_DL
        stz VCE_DH
        pla
        tam #$40
        rts
pal8b:  and #7                  ; 0번 색만 바탕색으로 바꿔 넣는다
        pha
        lda h_cb2
        and #7
        asl a
        asl a
        asl a
        asl a
        tay
        lda (zQ),y
        sta VCE_DL
        iny
        lda (zQ),y
        sta VCE_DH
        pla
        asl a
        asl a
        asl a
        asl a
        tay
        iny
        iny
        ldx #7
        bra pal8c
pal8:   asl a
        asl a
        asl a
        asl a
        tay
        ldx #8
pal8c:  lda (zQ),y
        sta VCE_DL
        iny
        lda (zQ),y
        sta VCE_DH
        iny
        dex
        bne pal8c
        rts
pal8z:  ldx #8
@l:     stz VCE_DL
        stz VCE_DH
        dex
        bne @l
        rts

;------------------------------------------------------------------------------
;==============================================================================
; [파일] video/compose.s  건물 층과 엘리베이터 층 합치기
;==============================================================================
;------------------------------------------------------------------------------
; 건물과 엘리베이터를 겹쳐 통로 열의 타일을 짠다
;   아케이드는 엘리베이터를 뒤쪽 타일맵 3에 그리고 열마다 따로 세로 스크롤한다. 앞쪽 건물 층의 뚫린 곳으로
;   엘리베이터가 비쳐 보인다. PC엔진에는 그런 배경이 없으므로, 보일 결과를 칸마다 미리 만든 타일로 고른다.
;
;   칸 하나에는 엘리베이터 타일 두 개가 세로로 걸친다(위 = zIDA, 아래 = zIDB). 걸친 정도가 어긋남(0~7)이다.
;   엘리베이터는 한 틱에 2점씩 움직이므로 게임 중의 어긋남은 0, 2, 4, 6 네 가지뿐이다.
;   건물 타일은 뚫린 모양에 따라 일곱 종류로 나뉜다(X_CLS). 0 은 막힌 타일이라 겹칠 것이 없다.
;
;   찾는 차례
;     1) X_CLS[건물 타일] 이 0 이거나 뒤에 아무것도 없으면 건물 타일을 그대로 쓴다.
;     2) 짝 번호 = X_RLO/X_RHI[위 타일] 의 줄에서 아래 타일 칸. 쓰지 않는 짝이면 FF(@miss).
;     3) X_TAB 의 ((종류-1) x 4 + 어긋남 번호)쪽에서 짝 번호로 배경 값(타일 번호와 팔레트) 2바이트를 얻는다.
;   표와 타일은 tools/gfx.py 가 만들었다. 게임에서 나올 수 있는 짝을 모두 넣었고, 시험에서 @miss 는 한 번도 없었다.
;   결과는 cbuf 에 열마다 23칸 x 2바이트로 쌓이고, 다음 화면 주사 때 up_cols 가 올린다.
compose:
        lda COLSCR+$20
        sta h_nscr
        sta zS2
        clc
        adc #32                 ; 가운데 화면 첫 줄 = 타일맵의 (스크롤 + 32)번째 줄
        lsr a
        lsr a
        lsr a
        sta zR0
        sta h_ur0
        ldx gfx_set
        stx h_ctab
        lda gs_x,x
        tam #$40
        lda ncols,x
        sta h_upd
        lda #<cbuf
        sta zOUT
        lda #>cbuf
        sta zOUT+1
        stz zCIX
@col:   ldx zCIX
        cpx h_upd
        bne @go
        rts
@go:    inc zCIX
        lda h_ctab
        beq @g
        lda cols_title,x
        bra @gg
@g:     lda cols_game,x
@gg:    sta zCOL
        tax
        ; 어긋남 = (통로 스크롤 - 건물 스크롤)
        sec
        lda COLSCR+$40,x
        sbc zS2
        tay
        and #7
        sta zPH
        ldx h_ctab
        bne @ti
        lsr a
@ti:    sta zPHI
        tya
        lsr a
        lsr a
        lsr a
        clc
        adc zR0
        and #31
        ; 엘리베이터 타일 자리 = $2C00 + 줄 x 32 + 열
        stz zP3
        lsr a
        ror zP3
        lsr a
        ror zP3
        lsr a
        ror zP3
        adc #$2C
        sta zP3+1
        lda zP3
        ora zCOL
        sta zP3
        lda zR0
        stz zP2
        lsr a
        ror zP2
        lsr a
        ror zP2
        lsr a
        ror zP2
        adc #$28
        sta zP2+1
        lda zP2
        ora zCOL
        sta zP2
        lda (zP3)
        tax
        lda X_ID3,x
        sta zIDA
        lda #23
        sta zCNT
@row:   ; 바로 아래 칸의 엘리베이터 타일
        clc
        lda zP3
        adc #32
        sta zP3
        bcc @p3
        lda zP3+1
        inc a
        cmp #$30
        bne @p3a
        lda #$2C
@p3a:   sta zP3+1
@p3:    lda (zP3)
        tax
        lda X_ID3,x
        sta zIDB
        lda (zP2)
        tax
        ldy X_CLS,x
        beq @dir                ; 불투명한 건물 타일
        ldy zIDA
        lda zPH
        beq @ph0
        tya
        ora zIDB
        beq @dir                ; 뒤에 아무것도 없다
        lda X_RLO,y
        sta zPT
        lda X_RHI,y
        sta zPT+1
        ldy zIDB
        bra @look
@ph0:   tya
        beq @dir
        lda X_RLO,y
        sta zPT
        lda X_RHI,y
        sta zPT+1
        cly
@look:  lda (zPT),y
        bmi @miss
        sta zT0
        lda X_CLS,x             ; 표 = X_TAB + ((종류-1) x 4 + 어긋남 번호) x 256
        dec a                   ; (게임은 어긋남/2, 제목은 종류가 하나뿐이라 어긋남 그대로)
        asl a
        asl a
        adc zPHI
        adc #>X_TAB
        sta zCT+1
        ldy zT0
        stz zCT
        lda (zCT),y
        sta (zOUT)
        tya
        ora #$80
        tay
        lda (zCT),y
        beq @miss
        bra @put
@miss:  inc h_miss
@dir:   txa
        sta (zOUT)
        lda #$11
@put:   ldy #1
        sta (zOUT),y
        clc
        lda zOUT
        adc #2
        sta zOUT
        bcc @o
        inc zOUT+1
@o:     lda zIDB
        sta zIDA
        clc
        lda zP2
        adc #32
        sta zP2
        bcc @p2
        lda zP2+1
        inc a
        cmp #$2C
        bne @p2a
        lda #$28
@p2a:   sta zP2+1
@p2:    dec zCNT
        beq @cend
        jmp @row
@cend:  jmp @col
; 그림 묶음(게임, 제목)마다: 표가 있는 뱅크, 열의 수, 통로가 있는 열 번호
gs_x:   .byte BK_XG,BK_XT
ncols:  .byte 21,16
cols_game:
        .byte 2,3,4,6,7,8,10,11,12,14,15,16,18,19,20,22,23,24,26,27,28
cols_title:
        .byte 8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23

;------------------------------------------------------------------------------
;==============================================================================
; [파일] video/sprites.s  스프라이트
;==============================================================================
;------------------------------------------------------------------------------
; 스프라이트 표를 만들어 비디오 램에 올린다. 다음 화면 주사 때 하드웨어가 가져간다
;   아케이드의 스프라이트 메모리(SPRRAM, 32칸 x 4바이트: x, 240-y, 속성, 그림)는 앞쪽 칸이 위에 그려진다.
;   다만 31번 칸이 맨 앞이고 0~15번, 24~30번이 뒤를 잇는다. 이 차례대로 PC엔진의 표(한 칸 8바이트: y, x, 그림, 속성)에
;   옮겨 담으면 겹치는 차례가 같아진다. PC엔진은 한 줄에 16칸까지 그리는데, 가장 붐빌 때도 15칸이었다.
sprites:
        cly                     ; 표 안의 위치
        ldx screen_mode
        cpx #6
        bne @nb
        jsr bonus               ; 보너스 글자는 스프라이트보다 앞이라 먼저 놓는다
@nb:
        ldx #$7C                ; 맨 앞은 31번 칸
        jsr one
        clx
@a:     jsr one
        cpx #64                 ; 0~15번 칸까지(16~23번은 그려지지 않는 자리)
        bne @a
        ldx #$60
@b:     jsr one
        cpx #$7C
        bne @b
        bra spfill
spr_off:
        cly
spfill: cla                     ; 남은 칸은 화면 밖으로
@f:     cpy #0
        beq @put0
@f1:    sta satbuf,y
        iny
        bne @f1
        bra @send
@put0:  lda h_nspr              ; Y 가 0: 하나도 없거나 256바이트를 다 썼거나
        bne @send
        cla
@f2:    sta satbuf,y
        iny
        bne @f2
@send:  stz h_nspr
        lda #<V_SATB
        ldy #>V_SATB
        jsr vset
        lda #<satbuf
        sta tia_src
        lda #>satbuf
        sta tia_src+1
        lda #32
        sta tia_len
        ldx #8
@s:     jsr tia_op
        lda tia_src
        clc
        adc #32
        sta tia_src
        dex
        bne @s
        vreg $13
        st1 #<V_SATB
        st2 #>V_SATB
        rts
; 스프라이트 하나(SPRRAM+X). X 는 4 늘어난다
one:
        sec
        lda #240                ; 화면 위 y = 240 - 값
        sbc SPRRAM+1,x
        cmp #240
        bcs @no
        cmp #1
        bcc @no
        sta zT0
        sxy
        cpx #0
        bne @k
        lda h_nspr              ; 표가 가득 찼다
        beq @k
        sxy
@no:    inx
        inx
        inx
        inx
        rts
@k:     sxy
        inc h_nspr
        lda zT0
        clc
        adc #48                 ; PC엔진 좌표는 64 부터, 화면은 아케이드의 16번 줄부터
        sta satbuf,y
        cla
        adc #0
        sta satbuf+1,y
        lda SPRRAM,x
        dec a
        clc
        adc #32
        sta satbuf+2,y
        cla
        adc #0
        sta satbuf+3,y
        lda SPRRAM+3,x          ; 그림 번호 x 2 + $300
        asl a
        sta satbuf+4,y
        lda #3
        sta satbuf+5,y
        lda SPRRAM+2,x          ; 비트0 좌우, 비트1 위아래, 비트2 색
        lsr a
        lsr a
        and #1
        ora #$80
        sta satbuf+6,y
        lda SPRRAM+2,x
        and #3
        phx
        tax
        lda flips,x
        plx
        sta satbuf+7,y
        ; 오른쪽 끝을 넘으면 왼쪽에서 이어 나온다
        lda SPRRAM,x
        dec a
        cmp #241
        bcc @w
        jsr wrap
@w:     tya
        clc
        adc #8
        tay
        inx
        inx
        inx
        inx
        rts
wrap:   ; 같은 그림을 256 왼쪽에 한 번 더
        cpy #$F8
        beq @r
        phx
        ldx #8
@c:     lda satbuf,y
        sta satbuf+8,y
        iny
        dex
        bne @c
        lda satbuf+2,y          ; x - 256
        lda satbuf+3,y
        dec a
        sta satbuf+3,y
        plx
@r:     rts
flips:  .byte $00,$08,$80,$88

;------------------------------------------------------------------------------
;==============================================================================
; [파일] video/pads.s  조작
;==============================================================================
;------------------------------------------------------------------------------
; 패드를 읽어 아케이드의 조작 비트로 바꾼다
;   II = 총, I = 점프(발차기), 방향 = 조종간, SELECT = 동전, RUN = 1인용 시작,
;   I 를 누른 채 RUN 또는 2번 패드의 RUN = 2인용 시작.
;   아케이드의 입력은 누르면 0 이다. 결과는 IN_P1, IN_P2, IN_SYS 에 넣고, 게임 코드는 그 자리를 하드웨어처럼 읽는다.
;   서서 하는 기계로 맞춰 두었으므로 게임 코드는 두 사람 모두 IN_P1 만 읽는다. 그래서 2번 플레이어의 차례에는
;   2번 패드의 단추를 IN_P1 에 더해 준다.
pads:
        lda h_pad2
        sta h_pad2p
        ldx h_pad
        stx h_padp
        lda #$FF                ; $FF = 아직 제대로 못 읽었음
        sta h_pad
        sta h_pad2
        jsr scan
        ldx h_pad               ; 둘 다 제대로 읽혔으면 끝, 아니면 한 번 더 훑는다
        inx
        beq @again
        ldx h_pad2
        inx
        bne @ok
@again: lda #1                  ; SEL 을 한 번 더 올렸다 내려, 올린 횟수로 반쪽을 바꾸는 패드(에뮬레이터)도 다른 반쪽을 내놓게 한다
        sta JOYPAD
        pha
        pla
        stz JOYPAD
        pha
        pla
        jsr scan
        ldx h_pad               ; 두 번 다 방향 넷이 눌린 것으로 나오면 그 자리에는 패드가 없다
        inx
        bne @g1
        stz h_pad
@g1:    ldx h_pad2
        inx
        bne @ok
        stz h_pad2
@ok:    lda h_pad2
        cmp h_pad               ; 멀티탭이 없으면 1번 패드가 한 번 더 읽힌다. 값이 같으면 2번은 없는 것으로 친다
        bne @tap
        stz h_pad2
@tap:
        lda h_pad
        ldx cur_player          ; 2번 플레이어의 차례에는 2번 패드로도 할 수 있다(1번 패드도 그대로 듣는다)
        beq @p1
        ora h_pad2
@p1:    jsr conv
        sta IN_P1
        lda h_pad2
        jsr conv
        sta IN_P2
        ; 동전과 시작 버튼
        lda #$FF
        sta zT0
        lda h_pad
        ora h_pad2
        bit #$04                ; SELECT = 동전
        beq @a
        rmb5 zT0
@a:     lda h_pad
        bit #$08                ; RUN = 1인용 시작
        beq @b
        bit #$01                ; I 를 누른 채 RUN = 2인용 시작(패드가 하나뿐일 때)
        beq @one
        rmb7 zT0
        bra @c
@one:   rmb6 zT0
        ldx credits             ; 크레딧이 없을 때의 RUN 은 동전도 넣어 준다
        bne @b
        ldx screen_mode
        lda coinok,x
        beq @b
        rmb5 zT0
@b:     lda h_pad2              ; 두 주사 내리 눌려 있어야 친다. 멀티탭이 없을 때 1번 패드를 두 번 읽는 사이에
        and h_pad2p             ; 단추가 막 눌리면 한 주사 동안 2번만 눌린 것처럼 보이기 때문이다
        bit #$08                ; 2번 패드의 RUN = 2인용 시작
        beq @c
        rmb7 zT0
@c:     lda zT0
        sta IN_SYS
        rts
; 화면 상태마다: RUN 이 동전도 넣어도 되는가(시작 화면과 제목, 데모)
coinok: .byte 0,1,0,0,0,1,0,0,0,1
; 패드 둘을 한 번 훑는다. 아직 못 읽은 패드만 채운다.
;   6버튼 패드는 훑을 때마다 두 가지를 번갈아 내놓는다. 한 번은 방향과 I, II, SELECT, RUN 이고, 다음 번은 방향 넷이 모두
;   눌린 것처럼 나오면서 단추 자리에 III~VI 가 온다. 방향 넷이 함께 눌리는 일은 없으므로 그런 값은 버린다.
;   빈 멀티탭 자리도 모두 눌린 것으로 읽히는 일이 있어 같은 방법으로 걸러진다.
scan:   lda #1                  ; SEL 을 올린 채 CLR 을 올렸다 내리면 1번 패드부터 다시 읽는다
        sta JOYPAD
        lda #3
        sta JOYPAD
        nop
        nop
        jsr pad1
        bcs @s1
        ldx h_pad
        inx
        bne @s1
        sta h_pad
@s1:    jsr pad1
        bcs @s2
        ldx h_pad2
        inx
        bne @s2
        sta h_pad2
@s2:    rts
; 패드 하나를 읽는다. 돌아올 때 캐리 = 방향 넷이 모두 눌림(버릴 값). SEL 을 1 로 하면 방향, 0 으로 하면 단추가 나온다. SEL 이 0 에서 1 로 바뀔 때 다음 패드로 넘어간다
pad1:   lda #1
        sta JOYPAD
        pha
        pla
        nop
        nop
        lda JOYPAD
        asl a
        asl a
        asl a
        asl a
        sta zT0
        stz JOYPAD
        pha
        pla
        nop
        nop
        lda JOYPAD
        and #$0F
        ora zT0
        eor #$FF                ; 누르면 1: 0 I, 1 II, 2 SELECT, 3 RUN, 4 위, 5 오른쪽, 6 아래, 7 왼쪽
        cmp #$F0                ; 윗자리 넷이 모두 1 이면 캐리가 선다
        rts
; 패드 비트(누르면 1)를 아케이드의 비트 차례(누르면 0)로 바꾼다
conv:   sta zT0
        lda #$FF
        bbr7 zT0,@1
        and #$FE
@1:     bbr5 zT0,@2
        and #$FD
@2:     bbr6 zT0,@3
        and #$FB
@3:     bbr4 zT0,@4
        and #$F7
@4:     bbr1 zT0,@5             ; II = 총
        and #$EF
@5:     bbr0 zT0,@6             ; I = 점프
        and #$DF
@6:     rts

;==============================================================================
; [파일] video/bonus.s  스테이지 끝의 큰 글자와 매연
;==============================================================================
;------------------------------------------------------------------------------
; 스테이지 끝의 BONUS 큰 글자와 매연. 원본은 글자 층 22~23행에 찍지만 PC엔진은 배경이 한 장이라
; 두 칸씩 묶어 16x16 스프라이트 열셋으로 그린다. 그림은 비디오 램 $5B00 에 틱마다 다시 만든다
bonus:  ldx #24                 ; 칸 번호(짝수)
@l:     lda VRAM_TXT+$2C1,x
        jsr isblank
        bcc @do
        lda VRAM_TXT+$2C2,x
        jsr isblank
        bcs @nx
@do:    phy
        lda VRAM_TXT+$2C1,x
        jsr glyph
        lda zT0
        sta zP2
        lda zT1
        sta zP2+1
        lda VRAM_TXT+$2C2,x
        jsr glyph
        ; 그림 자리 = $5B00 + 칸 x 32
        phx
        txa
        lsr a
        lsr a
        lsr a
        clc
        adc #$5B
        tay
        txa
        asl a
        asl a
        asl a
        asl a
        asl a
        jsr vset
        ldy #0
@p:     lda (zT0),y             ; 오른쪽 반이 아래 바이트
        sta a:VDC_DL
        lda (zP2),y
        sta a:VDC_DH
        iny
        cpy #48
        bne @p
        ldx #16                 ; 넷째 면은 비운다
@z:     st1 #0
        st2 #0
        dex
        bne @z
        plx
        ply
        inc h_nspr
        lda #64+160
        sta satbuf,y
        lda #0
        sta satbuf+1,y
        sta satbuf+7,y
        txa                     ; x = 32 + 8 x (칸 + 1)
        inc a
        asl a
        asl a
        asl a
        clc
        adc #32
        sta satbuf+2,y
        lda #0
        adc #0
        sta satbuf+3,y
        txa
        clc
        adc #$D8
        sta satbuf+4,y
        lda #2
        sta satbuf+5,y
        lda #$82
        sta satbuf+6,y
        tya
        clc
        adc #8
        tay
@nx:    dex
        dex
        bmi @e
        jmp @l
@e:     rts
; 빈 칸($C6~$FB 밖)이면 자리올림이 선다
isblank:cmp #$C6
        bcc @b
        cmp #$FC
        rts
@b:     sec
        rts
; 글자 A 의 반쪽 그림 주소를 zT0 에
glyph:  jsr isblank
        bcs @b
        sec
        sbc #$C6                ; 짝 번호 x 48 = (글자 - $C6) x 24
        stz zT1
        asl a
        rol zT1
        asl a
        rol zT1
        asl a
        rol zT1                 ; x 8
        sta zT0
        pha
        lda zT1
        pha
        asl zT0
        rol zT1                 ; x 16
        pla
        sta zP3
        pla
        clc
        adc zT0
        sta zT0
        lda zT1
        adc zP3
        sta zT1
        clc
        lda zT0
        adc #<bonus_gfx
        sta zT0
        lda zT1
        adc #>bonus_gfx
        sta zT1
        rts
@b:     lda #<bonus_zero
        sta zT0
        lda #>bonus_zero
        sta zT1
        rts
bonus_gfx: .incbin "../build/bonus.bin"
bonus_zero: .res 48,0

;------------------------------------------------------------------------------
;==============================================================================
; [파일] video/sound_link.s  소리 처리와의 연결
;==============================================================================
;------------------------------------------------------------------------------
; 소리: 19번 뱅크($C000)에 연주 프로그램과 섞기, 20번 뱅크($A000)에 자료가 있다
.import snd_setup, snd_main
BK_SND  = 19
.macro sndbank
        tma #$40
        pha
        tma #$20
        pha
        lda #BK_SND
        tam #$40
        inc a
        tam #$20
.endmacro
.macro sndback
        pla
        tam #$20
        pla
        tam #$40
.endmacro
hal_snd_init:
        sndbank
        jsr snd_setup
        sndback
        rts
hal_snd_frame:
        sndbank
        jsr snd_main
        sndback
        rts
; 본체가 사운드 CPU 로 보내던 명령(A 는 그대로 남긴다). 사운드 CPU 의 NMI 가 하던 일
; 줄 인터럽트가 늦지 않도록 뱅크를 바꾸지 않고 바로 넣는다. 끼어들기를 막는 시간은 60사이클쯤이다
snd_qh  = $2340
snd_qt  = $2341
snd_qb  = $2342
hal_snd_cmd:
        php
        phx
        pha
        sei
        lda snd_qh
        inc a
        and #15
        cmp snd_qt              ; 가득 찼으면 버린다
        beq @x
        tax
        pla
        pha
        sta snd_qb,x
        stx snd_qh
@x:     pla
        plx
        plp
        rts
; 배경음악의 AY 레지스터는 섞기가 채널 구조체에서 바로 읽는다. 엔벨로프를 새로 거는지만 알린다
m_ers0  = $2362
hal_ay0_write:
        lda snd_ch+14           ; SND_DIRTYHI 의 비트5 = 13번 레지스터
        and #$20
        beq @n
        lda #1
        sta m_ers0
@n:     stz snd_ch+13
        stz snd_ch+14
        rts

.segment "VECTORS"
        .word hal_rti           ; IRQ2
        .word hal_irq1
        .word hal_rti           ; 타이머
        .word hal_rti           ; NMI
        .word hal_reset
