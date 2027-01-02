; 손으로 쓴 둘째 부분: 시작, 배경, 점수 줄, 스프라이트, 팔레트. 자료의 형식은 pce/tools/make_gfx.py
; 여기서는 입출력 페이지를 켜 둔 채 일한다. RAM 변수는 모두 $2000 쪽 주소이고, 아케이드의 변수는 R + 이름으로 부른다
; ---------------------------------------------------------------- 시작
boot:   io_on
        stz a:TIM_CTL
        lda #1
        sta a:IRQ_OFF           ; IRQ2(CD-ROM)만 끈다
        sta a:IRQ_ACK
        stz R+0
        tii R, R+1, $1FFF       ; RAM을 모두 지운다
        lda a:VDC_REG
        clx
@vdc:   lda vdc_init,x
        bmi @vd
        sta a:VDC_REG
        lda vdc_init+1,x
        sta a:VDC_LO
        lda vdc_init+2,x
        sta a:VDC_HI
        inx
        inx
        inx
        bra @vdc
@vd:    stz a:VCE_CTL           ; 5.37 MHz: 한 줄 256점, 그중 224점을 쓴다
        ldx #7
@tc:    lda tia_code,x
        sta ramcopy,x
        dex
        bpl @tc
        stz a:VCE_ADR           ; 모든 색을 검정으로
        stz a:VCE_ADR+1
        ldy #2
        clx
@bl:    stz a:VCE_DAT
        stz a:VCE_DAT+1
        inx
        bne @bl
        dey
        bne @bl
        lda #<FONTBANK          ; 글자 무늬
        tam #$04
        st0 #0
        st1 #<VR_FONT
        st2 #>VR_FONT
        st0 #2
        tia $4000, VDC_LO, 2048
        jsr snd_init
        jsr spr_reset
        jsr page_mode
        io_off
        lda #$FF
        sta io_system
        sta io_p1
        sta io_p2
        lda #$F0                ; 딥 스위치: 무료 플레이(아래 니블을 모두 닫음), 나머지는 공장 설정
        sta io_dsw1
        lda #$5A                ; 목숨 3, 보너스 30000 / 70000, 난이도 보통, 데모 소리 켬
        sta io_dsw2
        lda #$FF
        sta io_dsw3
        lda #CR_ON              ; 배경, 스프라이트, 인터럽트: 수직 귀선, 래스터, 한 줄의 스프라이트 넘침
        sta cr_want
        cla
        jsr setbank
        cli
        jsr far_s_c0_644C      ; 아케이드 초기화의 뒷부분: 대기열, 순위표, 딥 스위치, 첫 소리
        jmp main_loop
tia_code:
        tia $4000, VDC_LO, 32
        rts
vdc_init:                       ; 레지스터, 값: 224 x 240 화면, 64 x 32 칸의 맵
        .byte 5, $08, 0
        .byte 6, 0, 0
        .byte 7, 0, 0
        .byte 8, 0, 0
        .byte 9, $10, 0
        .byte 10, $02, $04      ; 가로 동기 3칸, 시작까지 5칸
        .byte 11, $1B, $06      ; 28칸 = 224점
        .byte 12, $02, $11      ; 세로 동기 3줄, 시작까지 19줄
        .byte 13, $EF, $00      ; 240줄
        .byte 14, $01, 0
        .byte 15, 0, 0
        .byte 19, <VR_SATB, >VR_SATB
        .byte $FF

; ---------------------------------------------------------------- 프레임의 끝
frame_end:
        io_on
        tma #$08                ; 아케이드 뱅크의 창을 빌린다
        pha
        jsr bg_update
        jsr hud_update
        lda vmode               ; 첫 화면만큼 그렸으면 켜도 된다
        beq :+
        lda bg_u+1
        beq :+
        sta scene_ok
:       jsr set_scroll          ; 배경에서 떼어 낸 스프라이트가 이 값을 쓴다
        lda spr_new
        beq :+
        stz spr_new
        jsr spr_build
:       jsr pal_update
        lda #1
        sta z:req
        lda cr_want             ; 꺼 둔 화면: 그림이 다 되었으면 이 그림부터 켠다
        bmi @lit
        lda scene_ok
        bne @on
        dec hold_n
        bne @lit
@on:    lda #CR_ON
        sta cr_want
@lit:   pla
        tam #$08
        lda #<TABBANK
        tam #$10
        io_off
        rts
; 화면을 끈다: 그림을 바꾸는 과정이 보이지 않게. 다음 수직 귀선까지 기다렸다 돌아온다. 입출력 페이지가 켜져 있어야 한다
CR_ON   = $CE
blank_on:
        lda cr_want
        bpl @r                  ; 이미 꺼졌다(시작할 때도)
        and #$3F
        sta cr_want
        lda frames
@w:     cmp frames
        beq @w
@r:     rts
set_scroll:
        ldx vmode
        dex
        bne @other
        lda R+scroll_dy         ; 가로 스크롤: 보이는 거리 = scroll_y_dist - |scroll_dy|, 화면의 왼쪽 끝은 그보다 224 앞
        bpl :+
        eor #$FF
        inc a
:       sta z:kt
        sec
        lda R+scroll_y_dist+1
        sbc z:kt
        tax
        lda R+scroll_y_dist
        sbc #0
        tay
        txa
        sec
        sbc #224
        sta bxr
        tya
        sbc #0
        sta bxr+1
        stz byr
        lda sky_rows            ; 하늘: 보이는 거리에서 하늘의 거리를 얻는다
        beq @hr
        lda bxr
        clc
        adc #224
        sta z:ku
        lda bxr+1
        adc #0
        sta z:ku+1
        jsr sky_dist
        lda z:ku
        sec
        sbc #224
        sta bxs
        lda z:ku+1
        sbc #0
        sta bxs+1
@hr:    rts
@other: lda page                ; 반쪽 32 = 256점
        beq :+
        lda #1
:       sta bxr+1
        lda R+k1_scroll_y       ; 세로 스크롤과 글자 화면: 칩의 y는 모니터의 왼쪽 방향
        eor #$FF
        inc a
        sta bxr
        lda R+k1_scroll_x
        clc
        adc pg_up
        sta byr
        rts

; 앞층의 거리 ku -> 하늘의 거리 ku. 구간(sg_*)마다 앞층과 같은 속도이거나 절반 속도이다
sky_dist:
        ldy R+stage
        ldx sky_segn,y
@f:     lda z:ku                ; 거리 - 구간의 시작
        sec
        sbc sg_dl,x
        sta z:kt
        lda z:ku+1
        sbc sg_dh,x
        bcs @hit
        dex
        bra @f
@hit:   ldy sg_half,x
        beq :+
        lsr a
        ror z:kt
:       tay
        lda z:kt
        clc
        adc sg_el,x
        sta z:ku
        tya
        adc sg_eh,x
        sta z:ku+1
        rts

; ---------------------------------------------------------------- 배경 타일
; 무늬 한 벌 A를 고른다
set_select:
        sta gset
        rts
; 장면이나 띠의 워드 하나(kt = 팔레트 << 12 | 무늬 번호)의 무늬를 VRAM에 올린다. 출력: kt = BAT 워드. $6000과 $8000의 창을 쓴다. X 유지
tile_up:phx
        ldx gset
        lda set_sbk,x           ; 슬롯 표
        clc
        adc #<SLOTBANK
        tam #$08
        lda z:kt+1
        and #$0F
        sta z:ku+1
        lda z:kt
        asl a
        rol z:ku+1
        clc
        adc set_slo,x
        sta z:kp
        lda z:ku+1
        adc set_shi,x
        sta z:kp+1
        lda z:kt                ; 무늬의 전체 번호 = 시작 + 번호
        clc
        adc set_plo,x
        sta z:ku
        lda z:kt+1
        and #$0F
        adc set_phi,x
        clc
        adc #<PATBANK
        tam #$10
        lda z:ku                ; 뱅크 안의 주소: 번호 * 32
        and #7
        lsr a
        ror a
        ror a
        ror a
        sta ramcopy+1
        lda z:ku
        lsr a
        lsr a
        lsr a
        ora #$80
        sta ramcopy+2
        lda (kp)                ; VRAM 타일 번호 -> 주소 * 16
        sta z:kt
        sta z:ku
        ldy #1
        lda (kp),y
        sta z:ku+1
        and #$0F
        sta z:kp
        lda z:kt+1
        and #$F0
        ora z:kp
        sta z:kt+1
        lda z:ku+1              ; b15: 폭포수의 무늬는 water_move 가 올린다
        bmi @done
        lda z:ku
        asl a
        rol z:ku+1
        asl a
        rol z:ku+1
        asl a
        rol z:ku+1
        asl a
        rol z:ku+1
        tax
        vreg 0
        stx a:VDC_LO
        lda z:ku+1
        sta a:VDC_HI
        vreg 2
        jsr ramcopy
@done:  plx
        rts

; 스테이지의 배경을 처음부터: 옮긴 코드의 stage_init_vars 에서
bg_reset_n:
        io_on
        jsr blank_on
        stz scene_ok            ; 그림이 다 될 때까지, 길어도 60프레임
        lda #60
        sta hold_n
        stz page
        stz pg_up
        ldx R+stage
        lda st_set,x
        jsr set_select
        lda st_pal,x
        jsr pal_scene
        ldx R+stage
        lda vm_tab,x
        sta vmode
        stz bg_u
        stz bg_u+1
        stz sky_u
        stz sky_u+1
        lda sky_sr,x
        sta sky_rows
        lda #$FF
        sta wat_s
        stz room_on
        jsr bat_clear
        io_off
        rts
vm_tab: .byte 1,3,3,2,3,3,1,2

; 줄이 차례가 되면 그린다. 아케이드와 같은 거리에서
bg_update:
        lda vmode
        beq @r
        cmp #3
        beq @r
        jsr @next
        lda sky_rows
        jne sky_update
        lda R+stage
        cmp #3
        jeq water_move
@r:     rts
@next:  ldx #<(R+scroll_y_dist)
        lda vmode
        dec a
        beq :+
        ldx #<(R+scroll_x_dist)
:       lda $01+R,x             ; 거리 - 다음 줄
        sec
        sbc bg_u
        lda $00+R,x
        sbc bg_u+1
        bcc @r
        jsr bg_line
        lda bg_u
        clc
        adc #8
        sta bg_u
        bcc @next
        inc bg_u+1
        bra @next

bg_line:lda bg_u+1              ; ki = 띠, kj = 띠 안의 줄 0-3
        sta z:ki
        lda bg_u
        ldx #5
:       lsr z:ki
        ror a
        dex
        bne :-
        sta z:ki
        ldx R+stage
        cmp st_n,x
        jcs bu_r
        lda bg_u
        lsr a
        lsr a
        lsr a
        and #3
        sta z:kj
        lda #<STRIPBANK         ; 띠의 기록: 24바이트, 모두 한 뱅크에
        tam #$08
        ldx R+stage
        txa
        asl a
        tax
        lda st_first,x          ; (첫 띠 + 띠) * 24
        clc
        adc z:ki
        sta z:kt
        lda st_first+1,x
        adc #0
        sta z:kt+1
        lda z:kt                ; * 3
        asl a
        sta z:kp
        lda z:kt+1
        rol a
        sta z:kp+1
        lda z:kp
        clc
        adc z:kt
        sta z:kp
        lda z:kp+1
        adc z:kt+1
        asl z:kp                ; * 8
        rol a
        asl z:kp
        rol a
        asl z:kp
        rol a
        ora #$60
        sta z:kp+1
        ldy #15
@row:   lda (kp),y
        sta prow,y
        dey
        bpl @row
        lda z:kj                ; 띠의 첫 줄: 팔레트의 변경
        bne @nopal
        ldy #16
        lda (kp),y
        sta z:kq
        iny
        lda (kp),y
        sta z:kq+1
        iny
        lda (kp),y
        clc
        adc #<PLOGBANK
        tam #$08
        lda (kq)
        beq @nopal
        sta z:kk
        ldy #1
@pl:    lda (kq),y
        tax
        iny
        lda (kq),y
        iny
        sta pal_map,x
        phy
        jsr pal_one
        ply
        dec z:kk
        bne @pl
@nopal: lda #8
        sta blk_n
        lda #60                 ; 보이는 줄: 가로는 0-29(하늘이 있으면 그 아래만), 세로는 2-29
        sta vis_hi
        lda sky_rows
        asl a
        ldx vmode
        dex
        beq :+
        lda #4
:       sta vis_lo
        lsr a                   ; 첫 블록
        lsr a
        lsr a
        jsr blocks
        lda bg_u+1              ; 줄 번호 u
        lsr a
        lda bg_u
        ror a
        lsr a
        lsr a
        ldx vmode
        dex
        jne bl_vert
        jmp col_put
; 띠의 블록 A부터 blk_n 앞까지의 타일 줄 kj -> colbuf. prow = 조합 번호. 무늬도 올린다
blocks: sta z:kk
        asl a                   ; colbuf 안의 위치 = 블록 * 8
        asl a
        asl a
        sta z:kl
@blk:   lda z:kk
        asl a
        tax
        lda prow,x              ; 조합 번호 -> 뱅크와 주소
        sta z:kq
        lda prow+1,x
        clc
        adc #<PAIRBANK
        tam #$04
        lda z:kj
        asl z:kq                ; (번호 & 255) * 32 + 줄 * 8
        rol z:kq+1
        asl z:kq
        rol z:kq+1
        asl z:kq
        rol z:kq+1
        asl z:kq
        rol z:kq+1
        asl z:kq
        rol z:kq+1
        asl a
        asl a
        asl a
        ora z:kq
        sta z:kq
        lda z:kq+1
        and #$1F
        ora #$40
        sta z:kq+1
        ldy #0
@t:     lda (kq),y
        sta z:kt
        iny
        lda (kq),y
        sta z:kt+1
        iny
        phy
        ldy z:kl                ; 보이지 않는 타일은 건너뛴다
        jsr bl_vis
        bcs @skip
        jsr tile_up
        ldy z:kl
        lda z:kt
        sta colbuf,y
        lda z:kt+1
        sta colbuf+1,y
@skip:  inc z:kl
        inc z:kl
        ply
        cpy #8
        bne @t
        inc z:kk
        lda z:kk
        cmp blk_n
        bne @blk
        rts
; colbuf의 vis_lo-vis_hi -> BAT의 열 A & 63
col_put:and #$3F
        sta z:ku
        lda vis_lo              ; 줄 * 64
        lsr a
        lsr a
        tay
        cla
        ror a
        sta z:kt
        tya
        lsr a
        tay
        lda z:kt
        ror a
        ora z:ku
        tax
        vreg 0
        stx a:VDC_LO
        sty a:VDC_HI
        lda #$10                ; 주소 증가 64
        jsr set_inc
        vreg 2
        ldx vis_lo
:       lda colbuf,x
        sta a:VDC_LO
        lda colbuf+1,x
        sta a:VDC_HI
        inx
        inx
        cpx vis_hi
        bne :-
        cla
        jmp set_inc
bl_vert:  ldx R+stage             ; 세로: 스테이지 3은 줄 31 - u(위로), 7은 30 + u(아래로)
        cpx #3
        bne :+
        eor #$FF
        bra @vr
:       clc
        adc #30
@vr:    and #$1F
        lsr a
        tay
        cla
        ror a
        lsr a
        tax
        tya
        lsr a
        tay
        bcc :+
        txa
        ora #$80
        tax
:       vreg 0
        jsr vert_adr
        vreg 2
        ldx #58                 ; 칩의 줄 29에서 2로 = 모니터의 왼쪽에서 오른쪽으로
:       lda colbuf,x
        sta a:VDC_LO
        lda colbuf+1,x
        sta a:VDC_HI
        dex
        dex
        cpx #2
        bne :-
bu_r:   rts
vert_adr:                       ; Y:X = 줄 * 64
        stx a:VDC_LO
        sty a:VDC_HI
        rts
bl_vis: cpy vis_hi              ; colbuf 위치 Y의 타일이 보이는가. 캐리 = 아니오
        bcs @r
        cpy vis_lo
        bcc @n
        clc
@r:     rts
@n:     sec
        rts
; 하늘의 줄이 차례가 되면 그린다: 화면 위의 sky_rows 줄. 앞층의 줄보다 뒤에 부른다(팔레트의 변경은 앞층의 띠에 들어 있다)
sky_update:
@next:  lda R+scroll_y_dist+1
        sta z:ku
        lda R+scroll_y_dist
        sta z:ku+1
        jsr sky_dist
        lda z:ku
        sec
        sbc sky_u
        lda z:ku+1
        sbc sky_u+1
        jcc @r
        lda sky_u+1             ; 띠 j = sky_u / 32
        sta z:kq+1
        lda sky_u
        ldx #5
:       lsr z:kq+1
        ror a
        dex
        bne :-
        ldy R+stage
        cmp sky_n,y
        bcs @r
        asl a                   ; 기록 = 8바이트: 조합 번호 셋
        rol z:kq+1
        asl a
        rol z:kq+1
        asl a
        rol z:kq+1
        sta z:kq
        tya
        asl a
        tay
        lda z:kq
        clc
        adc sky_at,y
        sta z:kq
        lda z:kq+1
        adc sky_at+1,y
        sta z:kq+1
        lda #<PLOGBANK
        tam #$08
        ldy #5
:       lda (kq),y
        sta prow,y
        dey
        bpl :-
        lda sky_u
        lsr a
        lsr a
        lsr a
        and #3
        sta z:kj
        lda #3
        sta blk_n
        stz vis_lo
        lda sky_rows
        asl a
        sta vis_hi
        cla
        jsr blocks
        lda sky_u+1
        lsr a
        lda sky_u
        ror a
        lsr a
        lsr a
        jsr col_put
        lda sky_u
        clc
        adc #8
        sta sky_u
        jcc @next
        inc sky_u+1
        jmp @next
@r:     rts
; 스테이지 3의 폭포수: 아케이드의 칩 2는 프레임마다 1픽셀씩 따로 흐른다. 여기서는 32 x 32 무늬의 타일 16개를 밀린 만큼 다시 올린다.
; 한 번에 다 올리면 프레임의 5%쯤 들므로 여덟 개씩 나눈다
water_move:
        lda R+k2_scroll_x
        sec
        sbc R+k1_scroll_x
        and #31
        ldx wat_s               ; 첫 번: 16개 모두
        sta wat_s
        inx
        beq @all
        ldx lost                ; 앞 그림이 늦었으면 이번에는 쉰다
        cpx wat_l0
        stx wat_l0
        bne @r
        lda wat_h0              ; 프레임마다 세로 두 칸씩 번갈아
        eor #8
        sta wat_h0
        tay
        clc
        adc #8
        bra @go
@all:   cly
        lda #16
@go:    sta wat_e
        lda #<FONTBANK + 1
        tam #$04
        lda #16
        sta ramcopy+5
@t:     tya                     ; 타일의 첫 줄 = (줄 * 8 + 밀린 수) & 31, 두 바이트씩
        and #3
        asl a
        asl a
        asl a
        clc
        adc wat_s
        and #31
        asl a
        sta z:kt
        tya                     ; 세로 칸마다 160바이트
        lsr a
        lsr a
        tax
        lda wat_cl,x
        clc
        adc z:kt
        sta ramcopy+1
        lda wat_ch,x
        adc #0
        sta ramcopy+2
        vreg 0
        lda wat_l,y
        sta a:VDC_LO
        lda wat_h,y
        sta a:VDC_HI
        vreg 2
        jsr ramcopy             ; 면 0-1
        lda ramcopy+1
        clc
        adc #80
        sta ramcopy+1
        bcc :+
        inc ramcopy+2
:       jsr ramcopy             ; 면 2-3
        iny
        cpy wat_e
        bne @t
        lda #32
        sta ramcopy+5
@r:     rts
WATER   = $4900                 ; 글자 뱅크의 둘째에서
wat_cl: .byte <WATER, <(WATER + 160), <(WATER + 320), <(WATER + 480)
wat_ch: .byte >WATER, >(WATER + 160), >(WATER + 320), >(WATER + 480)
set_inc:sei                     ; A = VDC 제어 레지스터의 위 바이트
        sta cr_hi
        ldx z:vdc_sel
        st0 #5
        pha
        lda cr_want
        sta a:VDC_LO
        pla
        sta a:VDC_HI
        stx a:VDC_REG
        cli
        rts
bat_clear:                      ; 맵을 빈 타일로
        vreg 0
        st1 #0
        st2 #0
        vreg 2
        ldx #8
        ldy #0
@l:     st1 #<(FONT0 + $10)
        st2 #>(FONT0 + $10)
        dey
        bne @l
        dex
        bne @l
        rts

; ---------------------------------------------------------------- 한 화면짜리 그림
sc_open:tax                     ; 장면 A의 자료 -> kq와 $4000의 창
        lda sc_bk,x
        clc
        adc #<SCENEBANK
        tam #$04
        lda sc_lo,x
        sta z:kq
        lda sc_hi,x
        sta z:kq+1
        rts
pal_scene:                      ; 장면 A = 팔레트 표 256바이트
        jsr sc_open
        cly
:       lda (kq),y
        sta pal_map,y
        iny
        bne :-
        lda #1
        sta map_all
        rts
; 장면 A를 칸 scx, scy에 폭 scw, 높이 sch로 그린다
scene_draw:
        jsr sc_open
@row:   clx
@t:     lda (kq)
        sta z:kt
        ldy #1
        lda (kq),y
        sta z:kt+1
        lda z:kq
        clc
        adc #2
        sta z:kq
        bcc :+
        inc z:kq+1
:       jsr tile_up
        lda z:kt
        sta colbuf,x
        lda z:kt+1
        sta colbuf+1,x
        inx
        inx
        txa
        lsr a
        cmp scw
        bne @t
        lda scy
        ldx scx
        jsr bat_at
        jsr @put
        lda scw                 ; 전체 그림은 숨은 반쪽에도
        cmp #28
        bne @one
        lda scx
        eor #32
        tax
        lda scy
        jsr bat_at
        jsr @put
@one:   inc scy
        dec sch
        jne @row
        rts
@put:   clx
:       lda colbuf,x
        sta a:VDC_LO
        lda colbuf+1,x
        sta a:VDC_HI
        inx
        inx
        txa
        lsr a
        cmp scw
        bne :-
        rts
bat_at: stz z:ku                ; BAT의 칸 X, 줄 A에 쓰기 시작
        lsr a
        ror z:ku
        lsr a
        ror z:ku
        sta z:ku+1
        txa
        ora z:ku
        tax
        vreg 0
        stx a:VDC_LO
        lda z:ku+1
        sta a:VDC_HI
        vreg 2
        rts
.macro  rect x0, y0, w, h
        lda #x0
        sta scx
        lda #y0
        sta scy
        lda #w
        sta scw
        lda #h
        sta sch
.endmacro
sc_enter:                       ; 옮긴 코드에서 불렸을 때: 창을 보존한다
        plx                     ; 복귀 주소
        ply
        tma #$08
        pha
        phy
        phx
        io_on
        rts
sc_leave:                       ; jmp 로 온다
        pla
        tam #$08
        lda #<TABBANK
        tam #$10
        io_off
        rts
still_n:jsr sc_enter
        rect 0, 0, 28, 30
        jsr stage_base          ; 기지는 방까지 그려야 끝
        beq :+
        cmp #2                  ; 첫 보스의 방은 어둠에서 밝아진다: 게임이 색을 어둡게 할 때까지 세 프레임 더
        bne @now
        lda #3
        sta hold_n
        bra :+
@now:   inc scene_ok
:
        ldx R+stage
        lda st_scene,x
        jsr scene_draw
        jmp sc_leave
walls_n:jsr sc_enter            ; 기지의 벽. 방이 이미 있으면 핵의 울타리를 지우는 것: 방을 다시 그린다
        lda room_on
        beq @fr
        dec a
        jsr room_go
        jmp sc_leave
@fr:    rect 0, 0, 28, 30
        ldx R+stage
        lda st_scene,x
        jsr scene_draw
        jmp sc_leave
room_n: jsr sc_enter
        lda R+maze_view
        ldx room_on             ; 방이 바뀌는 동안은 빈 화면: 무늬의 자리를 나눠 쓴다
        beq :+
        pha
        jsr room_blank
        pla
:       jsr room_go
        jmp sc_leave
stage_base:                     ; Z = 기지(스테이지 1, 4)
        lda R+stage
        cmp #1
        beq :+
        cmp #4
:       rts
room_blank:
        ldx #20
        ldy #10
@r:     phx
        tya
        phy
        pha
        lda page
        ora #2
        tax
        pla
        jsr bat_at
        ldx #24
:       st1 #<(FONT0 + $10)
        st2 #>(FONT0 + $10)
        dex
        bne :-
        ply
        iny
        plx
        dex
        bne @r
        rts
room_go:tax
        inc a
        sta room_on
        phx
        lda room_pal,x
        jsr pal_scene
        plx
        phx
        lda room_sc,x
        pha
        rect 2, 10, 24, 20
        lda page                ; 숨은 반쪽에 그리고 끝나면 뒤집는다
        eor #32
        ora scx
        sta scx
        pla
        jsr scene_draw
        lda page
        eor #32
        sta page
        lda #1
        sta scene_ok
        plx
        lda room_core,x         ; 핵이 있는 방: 울타리 그림의 무늬도 올려 둔다
        beq @r
        inc a
        jsr sc_open
        lda (kq)
        sta z:kk
        ldy #1
        lda (kq),y
        sta z:kl
@l:     lda z:kq                ; 다음 번호
        clc
        adc #2
        sta z:kq
        bcc :+
        inc z:kq+1
:       lda (kq)
        sta z:kt
        ldy #1
        lda (kq),y
        sta z:kt+1
        jsr tile_up
        lda z:kk
        bne :+
        dec z:kl
:       dec z:kk
        lda z:kk
        ora z:kl
        bne @l
@r:     rts
core_n: jsr sc_enter            ; 전기 울타리의 그림: core_anim_ptr 이 가리키는 7개는 3개의 되풀이
        ldx room_on
        beq @r
        lda room_core-1,x
        beq @r
        jsr sc_open
        lda R+core_anim_ptr+1
        sec
        sbc #<core_wall_pictures
:       cmp #30
        bcc :+
        sbc #30
        bra :-
:       cmp #10                 ; 그림마다 10바이트 -> 160바이트
        bcc @go
        ldx z:kq
        pha
        txa
        clc
        adc #160
        sta z:kq
        bcc :+
        inc z:kq+1
:       pla
        sec
        sbc #10
        bra :--
@go:    lda #22                 ; 줄 22-25, 열 4-23
@l:     pha
        lda page
        ora #4
        tax
        pla
        pha
        jsr bat_at
        cly
:       lda (kq),y
        sta a:VDC_LO
        iny
        lda (kq),y
        sta a:VDC_HI
        iny
        cpy #40
        bne :-
        tya
        clc
        adc z:kq
        sta z:kq
        bcc :+
        inc z:kq+1
:       pla
        inc a
        cmp #26
        bne @l
@r:     jmp sc_leave

; 블록 교체: 부서진 벽 등. tmpac = 아케이드 타일 주소, repl_index = 기록
repl_n: jsr sc_enter
        lda R+repl_index
        and #$0F
        sta z:kt
        lda R+stage
        asl a
        asl a
        asl a
        asl a
        ora z:kt
        clx
@find:  cmp rep_key,x
        bne :+
        ldy R+tmpac+1
        pha
        tya
        cmp rep_lo,x
        bne @no
        lda R+tmpac
        cmp rep_hi,x
        beq @hit
@no:    pla
:       inx
        cpx #NREP
        bne @find
        inc misc                ; 표에 없는 곳: 그리지 않고 센다
        jmp sc_leave
@hit:   pla
        lda rep_w,x
        sta scw
        lda rep_h,x
        sta sch
        lda rep_sc,x
        jsr sc_open
        lda R+tmpac+1           ; 칩의 열 C, 줄 R
        and #$1F
        sta scy
        lda R+tmpac
        and #3
        sta z:kt
        lda R+tmpac+1
        asl a
        rol z:kt
        asl a
        rol z:kt
        asl a
        rol z:kt
        lda z:kt
        sta scx
@col:   stz z:kj                ; 칩의 열마다 아래로 sch 타일
@t:     lda (kq)
        sta z:kt
        ldy #1
        lda (kq),y
        sta z:kt+1
        lda z:kq
        clc
        adc #2
        sta z:kq
        bcc :+
        inc z:kq+1
:       jsr tile_up
        lda scx                 ; R = 줄
        clc
        adc z:kj
        and #$1F
        ldx vmode
        dex
        beq @hor
        cmp #2                  ; x = 29 - R
        bcc @next
        cmp #30
        bcs @next
        eor #$FF
        clc
        adc #30
        bra @put
@hor:   eor #$FF                ; u = 1 - R (mod 32), 보이는 범위의 것
        clc
        adc #2
        and #$1F
        sta z:ki
        lda bg_u+1              ; 마지막으로 그린 줄
        lsr a
        lda bg_u
        ror a
        lsr a
        lsr a
        dec a
        sec
        sbc z:ki
        and #$20                ; 32 이상 뒤: 오른쪽 절반의 것
        ora z:ki
        ldx scy
        cpx sky_rows
        bcs @put
        sta z:ki                ; 하늘의 줄: 하늘은 앞층보다 (bxr - bxs) / 8 칸 뒤에 있다
        lda bxr
        sec
        sbc bxs
        sta z:kt
        lda bxr+1
        sbc bxs+1
        lsr a
        ror z:kt
        lsr a
        ror z:kt
        lsr a
        ror z:kt
        lda z:ki
        sec
        sbc z:kt
@put:   and #$3F
        tax
        lda scy
        jsr bat_at
        lda z:kt
        sta a:VDC_LO
        lda z:kt+1
        sta a:VDC_HI
@next:  inc z:kj
        lda z:kj
        cmp sch
        jne @t
        lda scy
        inc a
        and #$1F
        sta scy
        dec scw
        jne @col
        jmp sc_leave

; ---------------------------------------------------------------- 글자 화면
cmd_clear_screen:               ; 명령 0: 두 칩의 화면을 지운다
        io_on
        jsr page_mode
        io_off
        stz clear_busy
        rts
page_mode:
        jsr blank_on
        lda #1
        sta scene_ok
        stz page
        lda #16
        sta pg_up
        stz vmode
        stz sky_rows
        lda sat_old             ; 지난 화면의 스프라이트를 지운다. 게임이 새 목록을 만들 때까지 비어 있다
        beq :+
        stz sat_n
        jsr sat_home
        jsr sat_end
:
        lda #TITLE_PAL
        jsr pal_scene
        jsr bat_clear
        lda #<FONTBANK          ; 로고 등 번호 64-255의 타일: 배경 타일의 자리를 빌린다
        tam #$04
        vreg 0
        st1 #<(FONTX * 16)
        st2 #>(FONTX * 16)
        vreg 2
        tia $5100, VDC_LO, $0F00
        lda #<FONTBANK + 1
        tam #$04
        tia $4000, VDC_LO, $0900
        lda #$10                ; 점수 줄도 빈칸
        ldx #55
:       sta hud_t,x
        dex
        bpl :-
        ldx #13
        lda #1
:       sta hud_new,x
        dex
        bpl :-
        rts
title_draw_tiles:               ; 타이틀의 두 그림
        jsr sc_enter
        jsr blank_on
        stz pg_up               ; 그림은 화면을 꽉 채운다
        lda #TITLE_PAL
        jsr pal_scene
        lda #TITLE_SET
        jsr set_select
        rect 0, 0, 28, 25
        lda #TITLE_SC
        jsr scene_draw
        jmp sc_leave

; ---------------------------------------------------------------- 점수 줄: 글자 네 개(줄 1의 둘, 줄 4의 둘)가 16 x 16 스프라이트 하나
hud_update:
        ldx #13
@c:     lda hud_new,x
        beq @n
        sta z:kj                ; 2 = 색만 바뀜: 무늬는 그대로 둔다
        stz hud_new,x
        phx
        jsr hud_cell
        plx
@n:     dex
        bpl @c
        rts
hud_cell:                       ; 셀 X를 만든다
        txa
        asl a
        tay
        phx
        lda #$10
        cmp hud_t,y
        beq :+
        ldx hud_c,y
        bra @col
:       cmp hud_t+1,y
        beq :+
        ldx hud_c+1,y
        bra @col
:       cmp hud_t+28,y
        beq :+
        ldx hud_c+28,y
        bra @col
:       cmp hud_t+29,y
        jeq @blank
        ldx hud_c+29,y
@col:   txa
        and #7
        ora #8
        plx
        sta hud_pal,x
        lda z:kj
        cmp #2
        jeq @r
        phx                     ; 게임은 지웠다가 같은 숫자를 다시 쓰곤 한다: 그려진 글자 네 개와 같으면 끝
        clx
        lda hud_t,y
        cmp hud_s,y
        beq :+
        sta hud_s,y
        inx
:       lda hud_t+1,y
        cmp hud_s+1,y
        beq :+
        sta hud_s+1,y
        inx
:       lda hud_t+28,y
        cmp hud_s+28,y
        beq :+
        sta hud_s+28,y
        inx
:       lda hud_t+29,y
        cmp hud_s+29,y
        beq :+
        sta hud_s+29,y
        inx
:       txa
        plx
        cmp #0
        beq @r
        lda #<FONTBANK
        tam #$04
        txa                     ; VRAM 주소 = VR_HUD + 셀 * 64
        stz z:kt
        lsr a
        ror z:kt
        lsr a
        ror z:kt
        sta z:kt+1
        vreg 0
        lda z:kt
        clc
        adc #<VR_HUD
        sta a:VDC_LO
        lda z:kt+1
        adc #>VR_HUD
        sta a:VDC_HI
        vreg 2
        stz z:kl                ; 면 * 8
@pl:    lda hud_t,y
        ldx hud_t+1,y
        jsr hud_half
        lda hud_t+28,y
        ldx hud_t+29,y
        jsr hud_half
        lda z:kl
        clc
        adc #8
        sta z:kl
        cmp #32
        bne @pl
@r:     rts
@blank: plx
        stz hud_pal,x
        rts
hud_half:                       ; 왼쪽 글자 A, 오른쪽 글자 X의 한 면 8줄
        phy
        jsr @adr
        lda z:kp
        sta z:kq
        lda z:kp+1
        sta z:kq+1
        txa
        jsr @adr
        cly
:       lda (kp),y              ; 워드의 아래 바이트 = 오른쪽
        sta a:VDC_LO
        lda (kq),y
        sta a:VDC_HI
        iny
        cpy #8
        bne :-
        ply
        rts
@adr:   and #$3F                ; $4800 + 글자 * 32 + 면
        stz z:kp+1
        asl a
        asl a
        asl a
        rol z:kp+1
        asl a
        rol z:kp+1
        asl a
        rol z:kp+1
        ora z:kl
        sta z:kp
        lda z:kp+1
        ora #$48
        sta z:kp+1
        rts

; ---------------------------------------------------------------- 스프라이트
spr_reset:
        ldx #NBLK * 4
        lda #$FF
:       sta sp_th-1,x
        dex
        bne :-
        lda #4
        sta sp_sub
        rts
spr_build:
        inc sp_tick
        stz sat_n
        jsr sat_home
; 칩 2의 목록을 뒤에서부터: 뒤의 것이 앞에 보인다
        lda R+stage_type
        cmp #5
        bne @normal
        lda R+p1_state
        cmp #2
        beq @p1b                ; 플레이어 1이 뒤
        lda R+p2_state
        cmp #2
        bne @normal
        jsr sg_p1               ; 플레이어 2, 탄, 플레이어 1의 순서를 거꾸로
        jsr sg_sh
        jsr sg_p2
        bra @rest
@p1b:   lda R+p2_state
        cmp #2
        beq @both
        jsr sg_p2
        jsr sg_sh
        jsr sg_p1
        bra @rest
@both:  jsr sg_sh
        jsr sg_p2
        jsr sg_p1
        bra @rest
@normal:jsr sg_p2
        jsr sg_p1
        jsr sg_sh
@rest:  ldy #0
        jsr sg_run
        ldy #4
        jsr sg_run
        ldy #8
        jsr sg_run
        lda spr_ovf             ; 칩 1: 병사들. 앞 그림에서 한 줄 16칸을 넘었으면 순서를 번갈아 뒤집는다: 늘 같은 병사가 잘리는 대신 깜박인다
        beq @sold
        stz spr_ovf
        lda sp_tick
        lsr a
        bcc @sold
        jsr sg_fwd
        bra @ch1
@sold:  ldy #12
        jsr sg_run
@ch1:
        ldy #16
        jsr sg_run
        jsr sat_hud
        jsr props
sat_end:lda sat_n               ; 남은 칸을 감춘다
        tax
@hide:  cpx sat_old
        bcs @done
        st1 #0
        st2 #0
        st1 #0
        st2 #0
        st1 #0
        st2 #0
        st1 #0
        st2 #0
        inx
        bra @hide
@done:  lda sat_n
        sta sat_old
        sei                     ; 다음 수직 귀선에 표를 보낸다
        st0 #19
        st1 #<VR_SATB
        st2 #>VR_SATB
        lda z:vdc_sel
        sta a:VDC_REG
        cli
        rts
sat_hud:
        clx                     ; 점수 줄은 게임의 물체보다 뒤: 위 줄이 붐비면 물체 대신 숫자가 빠진다
@hud:   lda hud_pal,x
        beq @hn
        lda sat_n
        cmp #64
        bcs @hn
        st1 #64 + 2
        st2 #0
        txa
        asl a
        asl a
        asl a
        asl a
        clc
        adc #32
        sta a:VDC_LO
        cla
        adc #0
        sta a:VDC_HI
        txa                     ; 무늬 번호 = VR_HUD / 32 + 셀 * 2
        asl a
        clc
        adc #<(VR_HUD >> 5)
        sta a:VDC_LO
        lda #>(VR_HUD >> 5)
        adc #0
        sta a:VDC_HI
        lda hud_pal,x
        ora #$80
        sta a:VDC_LO
        st2 #0
        inc sat_n
@hn:    inx
        cpx #14
        bne @hud
        rts
; 스테이지 0의 철탑과 야자수 꼭대기: 하늘 앞에 서서 앞층과 함께 움직인다. 맨 뒤의 스프라이트
props:  lda R+stage
        jne @r
        lda sky_rows
        jeq @r
        lda bxr+1               ; 모두 지나갔다
        cmp #3
        bcs @r
        clx
@l:     lda prop_x,x            ; 표의 x = 거리의 x - 스크롤 + 32
        sec
        sbc bxr
        sta ssx
        lda prop_xh,x
        sbc bxr+1
        sta ssx+1
        lda ssx
        clc
        adc #32
        sta ssx
        lda ssx+1
        adc #0
        bne @n
        lda ssx
        cmp #17
        bcc @n
        ldy sat_n
        cpy #64
        bcs @r
        lda prop_c,x
        sta tag
        stz tag+1
        phx
        jsr spr_find
        plx
        bcs @n
        sta z:ku
        lda prop_y,x
        clc
        adc #64
        sta a:VDC_LO
        st2 #0
        lda ssx
        sta a:VDC_LO
        st2 #0
        lda z:ku
        asl a
        sta z:ku
        cla
        rol a
        sta z:ku+1
        lda z:ku
        clc
        adc #<(VR_SPR >> 5)
        sta a:VDC_LO
        lda z:ku+1
        adc #>(VR_SPR >> 5)
        sta a:VDC_HI
        lda prop_p,x
        sta a:VDC_LO
        st2 #0
        inc sat_n
@n:     inx
        cpx #NPROP
        bne @l
@r:     rts
sg_p1:  ldy #20
        bra sg_run
sg_p2:  ldy #24
        bra sg_run
sg_sh:  ldy #28
; 기록 묶음 Y: 마지막 기록부터 거꾸로
sg_run: lda sg_tab,y
        sta z:kr
        lda sg_tab+1,y
        sta z:kr+1
        lda sg_tab+2,y
        sta z:kk
        lda sg_tab+3,y          ; b4 = 칩
        sta z:kl
        ldx z:kk
        sec
@l:     lda (kr)                ; 빈 기록을 빨리 지나간다: 뺄셈이 빌리지 않는 동안 캐리는 1로 남는다
        bmi @on
@n:     lda z:kr
        sbc #$18
        sta z:kr
        bcc @hi
        dex
        bne @l
        rts
@hi:    dec z:kr+1
        sec
        dex
        bne @l
        rts
@on:    phx
        jsr spr_one
        plx
        sec
        bra @n
sg_fwd: lda #<(R + soldiers - $10) ; 병사의 기록 36개를 처음부터
        sta z:kr
        lda #>(R + soldiers - $10)
        sta z:kr+1
        lda #36
        sta z:kk
        stz z:kl
@l:     lda (kr)
        bpl @n
        jsr spr_one
@n:     lda z:kr
        clc
        adc #$18
        sta z:kr
        bcc :+
        inc z:kr+1
:       dec z:kk
        bne @l
        rts
.macro  sg base, n, chip        ; 마지막 기록의 첫 바이트, 수, 칩
        .word R + base - $10 + (n - 1) * $18
        .byte n, chip
.endmacro
sg_tab: sg enemy_shots_last4, 4, $10
        sg enemies, 12, $10
        sg boss_mid, 6, $10
        sg soldiers, 36, 0
        sg enemies_chip1, 26, 0
        sg p1_rec, 8, $10
        sg p2_rec, 8, $10
        sg p1_shots, 26, $10
sat_home:                       ; 표의 sat_n 번째 칸부터 쓴다
        lda sat_n
        asl a
        asl a
        stz z:kt
        rol z:kt
        tax
        vreg 0
        stx a:VDC_LO
        lda z:kt
        ora #>VR_SATB
        sta a:VDC_HI
        vreg 2
so_r:   rts
; 기록 하나(kr = 첫 바이트) -> 스프라이트
spr_one:ldy #4
        lda (kr),y              ; 칩의 y: 모니터의 왼쪽 방향
        cmp #$F0
        beq so_r                ; 감춘 것
        sta z:ku
        lda sat_n
        cmp #64
        bcs so_r
        ldy #6
        lda (kr),y              ; 칩의 x = 모니터의 y
        sta ssy
        ldy #$13
        lda (kr),y
        sta sfl
        lsr a
        cla
        bcc :+
        lda #$FF
:       sta ssy+1
        ldy #8
        lda (kr),y
        sta tag
        iny
        lda (kr),y
        sta z:kt
        and #3                  ; 코드의 위 부분
        sta tag+1
        lda sfl
        and #$C0
        lsr a
        lsr a
        lsr a
        lsr a
        ora tag+1
        ora z:kl                ; 칩
        sta tag+1
        lda z:kt                ; 팔레트: 칩 1은 색 0-1, 칩 2는 0-5
        lsr a
        lsr a
        lsr a
        lsr a
        ldx z:kl
        beq :+
        cmp #6
        bcs @c0
        adc #2
        bra @pal
:       and #1
        bra @pal
@c0:    lda #2
@pal:   ora #$80
        sta spl
        lda sfl
        and #$0E
        beq @s16
        cmp #8
        beq @s32
; 8 x 8: 코드의 b2-3이 셀 안의 어느 타일인가
        lda z:kt
        asl a
        asl a
        asl a
        and #$60
        ora #$80
        ora tag+1
        sta tag+1
        lda #8
        bra @size
@s32:   lda tag
        and #$FC
        sta tag
        lda tag+1
        ora #$20
        sta tag+1
        lda #32
        bra @size
@s16:   lda #16
@size:  sta z:kv                ; 크기
        lda #<(240 + 32)        ; 스프라이트 x = 240 - y - 크기 + 32
        sec
        sbc z:ku
        sta ssx
        lda #>(240 + 32)
        sbc #0
        sta ssx+1
        lda z:ku
        cmp #240
        bcc :+
        inc ssx+1               ; y - 256
:       lda ssx
        sec
        sbc z:kv
        sta ssx
        bcs :+
        dec ssx+1
:       lda z:kv
        cmp #8
        bne @nf
        lda sfl                 ; 8 x 8은 16 x 16 셀의 왼쪽 위: 뒤집으면 자리가 옮겨진다
        and #$20
        beq :+
        lda ssx
        sbc #7
        sta ssx
        bcs :+
        dec ssx+1
:       lda sfl
        and #$10
        beq @nf
        lda ssy
        sec
        sbc #8
        sta ssy
        bcs @nf
        dec ssy+1
@nf:    jsr spr_find            ; A = 캐시의 셀, 캐리 = 자리 없음
        jcs @r
        sta z:ku
        lda sfl                 ; 칩의 x 반전 = 모니터의 세로 반전(b7), y 반전 = 가로 반전(b3)
        and #$10
        beq :+
        lda #$80
:       tax
        lda sfl
        and #$20
        beq :+
        txa
        ora #$08
        tax
:       stx sp_at
        lda z:kv
        cmp #32
        beq @big
@fast:  lda ssy                 ; 셀 하나나 32 x 32 전체: 흔한 경우를 빠르게
        clc
        adc #64
        sta a:VDC_LO
        lda ssy+1
        adc #0
        sta a:VDC_HI
        lda ssx
        sta a:VDC_LO
        lda ssx+1
        sta a:VDC_HI
        lda z:ku
        asl a
        tax
        cla
        rol a
        tay
        txa
        clc
        adc #<(VR_SPR >> 5)
        sta a:VDC_LO
        tya
        adc #>(VR_SPR >> 5)
        sta a:VDC_HI
        lda spl
        sta a:VDC_LO
        lda sp_at
        sta a:VDC_HI
        inc sat_n
        rts
@full:  lda sp_at
        ora #$11
        sta sp_at
        bra @fast
; 32 x 32: 비어 있지 않은 셀만 덮는 조각 하나나 둘로. 한 줄의 칸을 아낀다(한계 16칸)
@big:   ldy z:ku
        ldx sp_tl+1,y           ; 채워진 셀: b0 왼쪽 위, b1 오른쪽 위, b2 왼쪽 아래, b3 오른쪽 아래
        cpx #15
        beq @full
        lda pc_b,x
        beq @one
        phx
        tax
        jsr spr_put
        plx
        lda sat_n
        cmp #64
        bcs @r
@one:   lda pc_a,x
        beq @r
        tax
        bra spr_put
@r:     rts
; 채워진 셀의 모양마다 조각 둘: b0 오른쪽 열에서, b1 아래 줄에서 시작, b2 두 칸 폭, b3 두 칸 높이, b7 = 있음
pc_a:   .byte 0, $80, $81, $84, $82, $88, $81, $88, $83, $80, $89, $89, $86, $88, $89, $8C
pc_b:   .byte 0, 0, 0, 0, 0, 0, $82, $81, 0, $83, 0, $80, 0, $83, $82, 0
; 표의 한 칸: 위치 ssx, ssy, 셀 ku, 속성 sp_at, 조각 X
spr_put:stx z:kt
        clx                     ; 조각의 y: 뒤집히면 위아래가 바뀐다
        lda z:kt
        bit #$08
        bne @y0
        lsr a
        ldy z:kv
        cpy #32
        bne @y0
        bit sp_at
        bpl :+
        eor #1
:       and #1
        beq @y0
        ldx #16
@y0:    txa
        clc
        adc #64
        sta z:ku+1
        lda ssy
        clc
        adc z:ku+1
        sta a:VDC_LO
        lda ssy+1
        adc #0
        sta a:VDC_HI
        clx                     ; x도 같음
        lda z:kt
        bit #$04
        bne @x0
        ldy z:kv
        cpy #32
        bne @x0
        and #1
        sta z:ku+1
        lda sp_at
        and #$08
        beq :+
        lda #1
:       eor z:ku+1
        beq @x0
        ldx #16
@x0:    txa
        clc
        adc ssx
        sta a:VDC_LO
        lda ssx+1
        adc #0
        sta a:VDC_HI
        lda z:kt                ; 무늬 번호 = (셀 + 조각의 첫 셀) * 2
        and #3
        clc
        adc z:ku
        asl a
        tax
        cla
        rol a
        tay
        txa
        clc
        adc #<(VR_SPR >> 5)
        sta a:VDC_LO
        tya
        adc #>(VR_SPR >> 5)
        sta a:VDC_HI
        lda spl
        sta a:VDC_LO
        ldx sp_at
        bbr2 kt, :+
        inx                     ; 두 칸 폭
:       txa
        bbr3 kt, :+
        ora #$10                ; 두 칸 높이
:       sta a:VDC_HI
        inc sat_n
        rts

; 셀 tag를 캐시에서 찾는다. 없으면 VRAM에 올린다. 출력: A = 셀 0-219
spr_find:
        lda tag+1               ; 섞기
        asl a
        asl a
        asl a
        eor tag+1
        eor tag
        tax
        ldy sp_hash,x
        cpy #NBLK * 4
        bcs @miss
        lda sp_tl,y
        cmp tag
        bne @miss
        lda sp_th,y
        cmp tag+1
        bne @miss
        tya
        lsr a
        lsr a
        tax
        lda sp_tick
        sta sp_use,x
        tya
        clc
        rts
@miss:  phx
        lda tag+1
        and #$E0
        cmp #$20
        beq @big
        lda sp_sub              ; 열린 묶음의 다음 셀
        cmp #4
        bcc @sub
        jsr spr_blk
        jcs @none
        stx sp_blk
        stz sp_sub
@sub:   lda sp_blk
        tax
        lda sp_tick
        sta sp_use,x
        txa
        asl a
        asl a
        ora sp_sub
        inc sp_sub
        tay
        jsr spr_tag
        phy
        lda tag+1
        bmi @t8
        jsr cell_code
        jsr cell_load
        bra @ok
@t8:    jsr cell_8
        bra @ok
@big:   jsr spr_blk
        bcs @none
        lda sp_tick
        sta sp_use,x
        txa
        asl a
        asl a
        tay
        jsr spr_tag
        phy
        stz sp_msk
        ldx #0                  ; 셀 네 개: 왼쪽 위, 오른쪽 위, 왼쪽 아래, 오른쪽 아래
@b:     phx
        jsr cell_code
        plx
        phx
        lda big_k,x
        ora cno
        sta cno
        jsr cell_load
        plx
        lda z:ki                ; 채워진 셀을 적어 둔다
        beq :+
        lda bit_k,x
        tsb sp_msk
:       ply
        iny
        phy
        inx
        cpx #4
        bne @b
        pla
        sec
        sbc #4
        pha
        tay
        lda sp_msk              ; 큰 묶음은 둘째 셀의 칸이 비어 있다
        sta sp_tl+1,y
@ok:    pla
        ply                     ; 섞은 값
        sta sp_hash,y
        pha
        jsr sat_home            ; 표의 쓰기 주소를 되돌린다
        pla
        clc
        rts
@none:  plx
        sec
        rts
big_k:  .byte 2, 0, 3, 1
bit_k:  .byte 1, 2, 4, 8
spr_tag:lda tag
        sta sp_tl,y
        lda tag+1
        sta sp_th,y
        rts
cell_code:                      ; cno = 셀의 번호: 칩 << 12 | 코드
        lda tag
        sta cno
        lda tag+1
        and #$1F
        sta cno+1
        rts
; 가장 오래 쓰지 않은 묶음 -> X, 비운다. 지금과 바로 앞의 그림에 쓰인 것은 안 된다. 캐리 = 없음
spr_blk:stz z:kt                ; 가장 큰 나이
        lda #NBLK               ; 지난번에 고른 것의 앞에서부터 돈다
        sta z:ki
        ldx sp_last
        bra @n
@l:     lda sp_tick
        sec
        sbc sp_use,x
        bpl :+
        lda sp_tick             ; 아주 오래된 것은 나이 127로 둔다
        sbc #127
        sta sp_use,x
        lda #127
:       cmp z:kt
        bcc @n
        cpx sp_blk
        bne :+
        ldy sp_sub              ; 채우고 있는 묶음은 두고
        cpy #4
        bcc @n
:       sta z:kt
        stx z:kt+1
        cmp #30                 ; 넉넉히 오래되었으면 더 찾지 않는다
        bcs @got
@n:     dex
        bpl :+
        ldx #NBLK - 1
:       dec z:ki
        bpl @l
        lda z:kt
        cmp #2
        bcc @no
@got:
        lda z:kt+1
        asl a
        asl a
        tax
        lda #$FF
        sta sp_th,x
        sta sp_th+1,x
        sta sp_th+2,x
        sta sp_th+3,x
        ldx z:kt+1
        stx sp_last
        clc
        rts
@no:    inc misc+1
        sec
        rts

; 셀 cno의 자료를 찾는다: kq = 주소($4000의 창), kv+1 = 첫 줄, ki = 줄 수(0 = 빈 셀). Y = 캐시의 셀 -> VRAM 쓰기 준비. X 유지
cell_open:
        phx
        tya                     ; VRAM = VR_SPR + 셀 * 64
        stz z:kt
        lsr a
        ror z:kt
        lsr a
        ror z:kt
        clc
        adc #>VR_SPR
        tay
        vreg 0
        lda z:kt
        sta a:VDC_LO
        sty a:VDC_HI
        vreg 2
        lda cno+1               ; 목록: 4바이트씩
        lsr a
        lsr a
        lsr a
        clc
        adc #<CDIRBANK
        tam #$04
        lda cno
        sta z:kp
        lda cno+1
        and #7
        asl z:kp
        rol a
        asl z:kp
        rol a
        ora #$40
        sta z:kp+1
        lda (kp)
        sta z:kq
        ldy #1
        lda (kp),y
        sta z:kq+1
        beq @empty
        iny
        lda (kp),y
        tax
        iny
        lda (kp),y
        pha
        and #$0F
        inc a
        sta z:ki
        pla
        lsr a
        lsr a
        lsr a
        lsr a
        sta z:kv+1
        txa
        clc
        adc #<CELLBANK
        tam #$04
        plx
        rts
@empty: stz z:ki
        stz z:kv+1
        plx
        rts
cell_load:
        jsr cell_open
        lda z:ki
        asl a
        sta z:kj                ; 한 면의 바이트 수
        ldx #4
@p:     ldy z:kv+1              ; 위의 빈 줄
        jsr @blank
        lda z:kj
        beq @e
        sta ramcopy+5
        lda z:kq
        sta ramcopy+1
        lda z:kq+1
        sta ramcopy+2
        jsr ramcopy
        lda z:kq
        clc
        adc z:kj
        sta z:kq
        bcc @e
        inc z:kq+1
@e:     lda #16                 ; 아래의 빈 줄
        sec
        sbc z:kv+1
        sec
        sbc z:ki
        tay
        jsr @blank
        dex
        bne @p
        lda #32
        sta ramcopy+5
        rts
@blank: beq @r
        st1 #0
@b:     st2 #0
        dey
        bne @b
@r:     rts
cell_8: jsr cell_code           ; 셀의 한 타일을 왼쪽 위에. tag의 b5 = 칩의 x(아래 절반), b6 = 칩의 y(왼쪽 절반)
        jsr cell_open
        lda z:kk                ; sg_run 이 세는 기록의 수: 여기서 빌려 쓰므로 보존한다
        pha
        ldx #4
@p:     lda tag+1
        and #$20
        lsr a
        lsr a
        sta z:kj                ; 자료의 줄 0-7 또는 8-15
        lda #8
        sta z:kk
@row:   lda z:kj
        sec
        sbc z:kv+1
        bcc @z
        cmp z:ki
        bcs @z
        asl a
        tay
        lda tag+1
        and #$40
        beq :+
        iny
:       st1 #0
        lda (kq),y
        sta a:VDC_HI
        bra @n
@z:     st1 #0
        st2 #0
@n:     inc z:kj
        dec z:kk
        bne @row
        ldy #8
        st1 #0
:       st2 #0
        dey
        bne :-
        lda z:ki                ; 다음 면
        asl a
        clc
        adc z:kq
        sta z:kq
        bcc :+
        inc z:kq+1
:       dex
        bne @p
        pla
        sta z:kk
        rts

; ---------------------------------------------------------------- 색
; 아케이드 팔레트 RAM의 두 묶음(칩마다 뱅크를 고른다)에서 바뀐 색을 찾아 PC 엔진의 색 번호로 옮긴다
pal_update:
        stz z:kk                ; 1 = 바뀐 색이 있음
        inc pal_t               ; 두 칩을 번갈아 본다. 통째로 바뀐 때는 둘 다
        lda pal_t
        lsr a
        bcs @k2
        jsr @k1
        lda map_all
        beq @cmp
@k2:    lda R+shadow_k2_ctrl6
        ldx #32
        jsr pal_scan
        lda map_all
        beq @cmp
        jsr @k1
        bra @cmp
@k1:    lda R+shadow_k1_ctrl6   ; 칩 1: b4-5 = 32색짜리 뱅크
        ldx #0
        jmp pal_scan
@cmp:
        lda map_all
        bne pal_all
        lda z:kk
        bne :+
        rts
:
; 바뀐 색만: 네 칸씩 한꺼번에 본다. 검정 칸($FF)은 col_ch + 255 = 언제나 0인 col_zero 를 읽는다
.macro  pal_find map, hit
        clx
.local  l
l:      ldy map,x
        lda col_ch,y
        ldy map + 1,x
        ora col_ch,y
        ldy map + 2,x
        ora col_ch,y
        ldy map + 3,x
        ora col_ch,y
        beq :+
        jsr hit
:       inx
        inx
        inx
        inx
        bne l
.endmacro
        pal_find pal_map, pal_hit
        lda #<FONTBANK          ; 스프라이트 256칸: 표는 고정
        tam #$04
        pal_find $5000, pal_hits
        bra pal_clr
pal_all:clx                     ; 통째로: 배경 256칸, 스프라이트 256칸
@bg:    phx
        jsr pal_one
        plx
        inx
        bne @bg
        lda #<FONTBANK
        tam #$04
@sp:    ldy $5000,x
        cpy #$FF
        beq @sn
        phx
        sec
        jsr vq_add
        plx
@sn:    inx
        bne @sp
        stz map_all
pal_clr:ldx #63
:       stz col_ch,x
        dex
        bpl :-
@r:     rts
pal_hit:phx                     ; 배경의 칸 X-X+3 가운데 바뀐 것을 보낸다
        lda #4
        sta z:kj
@l:     ldy pal_map,x
        lda col_ch,y
        beq :+
        phx
        clc
        jsr vq_add
        plx
:       inx
        dec z:kj
        bne @l
        plx
        rts
pal_hits:
        phx                     ; 스프라이트 쪽도 같다
        lda #4
        sta z:kj
@l:     ldy $5000,x
        lda col_ch,y
        beq :+
        phx
        sec
        jsr vq_add
        plx
:       inx
        dec z:kj
        bne @l
        plx
        rts
pal_scan:                       ; 뱅크 A의 32색 -> 논리 색 X부터
        and #$30
        asl a
        asl a
        sta z:kp
        lda #>(R + PALETTE)
        sta z:kp+1
        lda #32
        sta z:kj
        cly
@l:     lda (kp),y
        iny
        cmp col_lo,x
        bne @ch
        lda (kp),y
        cmp col_hi,x
        beq @n
        bra @hi
@ch:    sta col_lo,x
        lda (kp),y
@hi:    sta col_hi,x
        lda #1
        sta col_ch,x
        sta z:kk
@n:     iny
        inx
        dec z:kj
        bne @l
        rts
; 5비트 -> 3비트. 앞의 32개는 반올림. 뒤의 32개는 빨강 = 초록 = 파랑인 회색에 쓴다: 7-8은 1, 9-10은 2, 11부터 3으로 경계를 조금 옮겨
; 스테이지 0의 바위(아케이드의 회색 8, 9, 10, 11)가 한 색으로 뭉치지 않게 한다. 색조는 변하지 않는다
to3:    .repeat 32, i
        .byte (i * 14 + 31) / 62
        .endrepeat
        .repeat 32, i
        .if i = 7 .or i = 8
        .byte 1
        .elseif i = 11
        .byte 3
        .else
        .byte (i * 14 + 31) / 62
        .endif
        .endrepeat
pal_one:ldy pal_map,x           ; 배경의 칸 X를 보낸다
        cpy #$FF
        clc                     ; 배경 쪽(cpy 가 캐리를 1로 만든다)
        beq vq_black
; 대기열에: X = 색 번호, 캐리 = 스프라이트 쪽, Y = 논리 색
vq_add: phx
        php
        lda col_lo,y            ; 아케이드 gggrrrrr -bbbbbgg -> PC 엔진 ggrrrbbb -------g. 초록: 위 2비트는 col_hi에
        asl a
        rol a
        rol a
        rol a
        and #7
        sta z:kt+1
        lda col_hi,y
        and #3
        asl a
        asl a
        asl a
        ora z:kt+1
        sta z:kt+1
        lda col_hi,y
        lsr a
        lsr a
        and #$1F
        sta z:kt                ; 파랑
        clx                     ; 회색이면 표의 뒤쪽 반: X = 32
        cmp z:kt+1
        bne :+
        lda col_lo,y
        and #$1F
        cmp z:kt
        bne :+
        ldx #32
:       stx col_g
        txa
        ora z:kt
        tax
        lda to3,x
        sta z:kt
        lda col_lo,y
        and #$1F
        ora col_g
        tax
        lda to3,x               ; 빨강 * 8
        asl a
        asl a
        asl a
        tsb z:kt
        lda z:kt+1
        ora col_g
        tax
        lda to3,x
        lsr a
        sta z:kt+1              ; 초록의 위 비트, 나머지 둘은 b7-6으로
        cla
        ror a
        lsr z:kt+1
        ror a
        tsb z:kt
        plp
        plx
        php
        bra vq_put
vq_black:
        php
        stz z:kt
        stz z:kt+1
vq_put: plp
        lda #0
        ror a
        tsb z:kt+1
        ldy vq_n
        cpy #64
        bcc :+
        phx                     ; 가득 참: 바로 보낸다(화면 전체를 바꿀 때만)
        sei
        jsr vq_flush
        cli
        plx
        cly
:       txa
        sta vq_i,y
        lda z:kt
        sta vq_l,y
        lda z:kt+1
        sta vq_h,y
        iny
        sty vq_n
        rts
        gfx_tables
        sky_tables
