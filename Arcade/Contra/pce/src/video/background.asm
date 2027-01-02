; 화면, 손으로 쓴 부분 - 배경 타일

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
