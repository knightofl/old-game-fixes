; 초기화와 프레임의 끝: 화면 배치, 스프라이트
; ---------------------------------------------------------------- 시작
boot:   stz a:TIM_CTL
        lda #1
        sta a:IRQ_OFF           ; IRQ2(CD-ROM)만 끈다
        sta a:IRQ_ACK
        stz $2000
        tii $2000, $2001, $1FFF ; RAM을 모두 지운다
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
@tc:    lda pal_code,x
        sta pal_src,x
        lda cel_code,x
        sta cel_src,x
        dex
        bpl @tc
        st0 #0                  ; BAT: 모든 칸을 빈칸 타일로
        st1 #0
        st2 #0
        st0 #2
        ldy #4
        clx
@bat:   st1 #<TILE0
        st2 #>TILE0
        inx
        bne @bat
        dey
        bne @bat
        lda #<TILEBANK          ; 배경 타일 전부. VRAM 주소는 BAT 바로 뒤로 이어진다
        ldx #(NTILE + 255) / 256
@tile:  tam #$04
        pha
        tia $4000, VDC_LO, $2000
        pla
        inc a
        dex
        bne @tile
        st0 #0                  ; 마스크 무늬. 색 번호 MASKPEN으로 채운 8줄
        st1 #<VR_MASK
        st2 #>VR_MASK
        st0 #2
        clx
@mask:  ldy #4                  ; 비트맵 네 장
        lda #MASKPEN
        sta z:kt
@pl:    lsr z:kt
        cla
        bcc :+
        lda #$FF
:       sta z:kq
        phy
        ldy #16
@ln:    lda z:kq
        cpy #9                  ; 위 8줄만
        bcs :+
        cla
:       pha
        and mask_r,x            ; 아래 바이트 = 오른쪽 8점
        sta a:VDC_LO
        pla
        and mask_l,x
        sta a:VDC_HI
        dey
        bne @ln
        ply
        dey
        bne @pl
        inx
        cpx #3
        bne @mask
        lda #<COMBOBANK         ; 보통 때 $4000에는 타일 조합 표
        tam #$04
        lda #$FF                ; 스프라이트 캐시를 비운다
        sta sp_slot
        tii sp_slot, sp_slot+1, 511
        sta own_hi
        tii own_hi, own_hi+1, NCEL-1
        lda #>VR_SATB
        sta sat_hi
        lda #2
        sta sp_tick
        lda #$FF
        sta io_system
        sta io_p1
        sta io_p2
        lda #$F0                ; 딥 스위치 1: 무료 플레이(아래 니블을 모두 닫음)
        sta io_dsw1
        lda #$7B                ; 딥 스위치 2: 공장 설정 = 목숨 3, 보너스 20000 / 50000, 난이도 쉬움, 데모 소리 켬
        sta io_dsw2
        lda #$FE                ; 딥 스위치 3: 화면 방향은 비트 0 = 0이 바로 선 그림(MAME의 공장 설정과 같다), 조작기 한 조
        sta io_dsw3
        lda #1
        sta pal_req
        lda #$CC                ; 배경, 스프라이트, 인터럽트: 수직 귀선과 래스터
        sta vis_on
        jsr snd_init
        cli
        jsr far_s_c_6097        ; 아케이드 초기화의 뒷부분: RAM, 작업 큐, 순위표, 딥 스위치
        jmp main_loop
pal_code:
        tia $4000, VCE_DAT, 1024
        rts
cel_code:
        tia $4000, VDC_LO, 32
        rts
mask_l: .byte $FF, $00, $FF     ; 마스크 무늬 0 = 왼쪽 칸, 1 = 오른쪽 칸, 2 = 두 칸
mask_r: .byte $00, $FF, $FF
vdc_init:                       ; 레지스터, 값: 224 x 240 화면, 32 x 32칸의 맵
        .byte 5, $08, 0
        .byte 6, 0, 0
        .byte 7, 0, 0
        .byte 8, 0, 0
        .byte 9, $00, 0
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
        jsr pick_layout
        jsr hud_row
        jsr spr_build
        lda #19                 ; 스프라이트 표의 주소. 미리 써 두면 VDC가 다음 귀선의 시작에 가져간다
        sta z:vdc_sel           ; (귀선 인터럽트에서 쓰면 그다음 귀선에야 가져가서 한 프레임 늦다)
        st0 #19
        st1 #0
        lda sat_hi
        sta a:VDC_HI
        lda #1
        sta z:req
        rts
; 화면 배치를 고른다. 게임 화면이면 하트 표시판이나 남은 수의 그림이 줄 1-3에 있다
pick_layout:
        ldx #1
        lda $3C5E               ; 줄 1, 칸 0: 남은 수의 깃발
        cmp #$10
        bne @set
        lda $397E               ; 줄 1, 칸 9: 표시판의 테두리는 앞쪽 타일
        and #$10
        bne @set
        clx
@set:   cpx layout
        beq @end
        stx layout
        txa
        bne @end
        stz z:ki                ; 글자 화면으로 돌아왔다: hud_row가 덮어쓴 줄 3의 여덟 칸을 RAM의 사본에서 되살린다
        lda #<$3C5C
        sta z:kp
        lda #>$3C5C
        sta z:kp+1
@old:   jsr vcell
        clc
        lda z:kp
        adc #$20
        sta z:kp
        bcc :+
        inc z:kp+1
:       inc z:ki
        lda z:ki
        cmp #8
        bne @old
@end:   rts
; 게임 화면에서는 줄 0이 보이지 않는다. 차례인 플레이어의 이름표와 점수(여덟 칸)를 줄 3의 왼쪽에 옮겨 그린다
hud_row:
        lda layout
        beq @end
        ldy #<$3C5F             ; 줄 0, 칸 0의 비디오 RAM: 1P
        lda #>$3C5F
        ldx cur_player
        beq :+
        ldy #<$3EDF             ; 칸 20: 2P
        lda #>$3EDF
:       sty z:kp
        sta z:kp+1
        stz z:ki
@l:     clc
        lda #3 * 32
        adc z:ki
        sta z:kt
        stz z:kt+1
        lda z:kp+1              ; 색 RAM
        and #$FB
        sta z:kc+1
        lda z:kp
        sta z:kc
        lda (kc)
        tax
        asl a
        asl a
        asl a
        asl a
        sta z:kq
        lda (kp)
        tay
        stz z:kc
        txa                     ; 비트 5-7(타일 비트 8과 뒤집기) = 조합 표의 쪽
        lsr a
        lsr a
        lsr a
        lsr a
        lsr a
        ora #$40
        sta z:kc+1
        lda (kc),y
        tax
        lda z:kc+1
        ora #$08
        sta z:kc+1
        lda (kc),y
        ora z:kq
        jsr bat_put
        clc
        lda z:kp
        adc #$20
        sta z:kp
        bcc :+
        inc z:kp+1
:       inc z:ki
        lda z:ki
        cmp #8
        bne @l
@end:   rts

; ---------------------------------------------------------------- 스프라이트
; 아케이드의 스프라이트 RAM $2800, 4바이트 x 36: +0 속성(b0-3 색, b4 0 = 상하 뒤집기, b5 좌우 뒤집기, b6 번호 b7),
; +1 Y($FC = 숨김), +2 번호(b6 = 묶음, b7 = 번호 b6), +3 X. 화면의 가로 = 228 - Y, 세로 = 240 - X. 뒤의 항목이 위에 보인다.
; PC 엔진은 표의 앞이 위에 보이므로 뒤에서부터 쓴다. 맨 앞에는 앞쪽 타일의 마스크를 둔다
spr_build:
        lda sat_hi              ; 보이고 있지 않은 표에 쓴다
        eor #$01
        sta sat_hi
        stz sat_n
        stz sat_seq
        inc sp_tick
        jsr masks
        lda #<($2800 + 35 * 4)
        sta z:kp
        lda #$28
        sta z:kp+1
@spr:   ldy #1
        lda (kp),y
        cmp #$FC
        beq @next
        sta z:ki                ; ki = Y, kj = X
        ldy #3
        lda (kp),y
        sta z:kj
        dey
        lda (kp),y              ; 번호: 묶음 -> kv+1, 아래 8비트 -> kv
        sta z:kt
        and #$3F
        sta z:kv
        lda (kp)
        sta z:kk                ; 속성
        and #$40
        asl a
        tsb z:kv
        stz z:kv+1
        bbr6 kt, :+
        inc z:kv+1
:       bbr7 kt, :+
        smb6 kv
:       jsr cell                ; A = 캐시의 칸
        cmp #$FF
        beq @next
        jsr put_spr
@next:  lda z:kp
        sec
        sbc #4
        sta z:kp
        cmp #$FC
        bne @spr
        stz z:ki                ; 남은 자리를 지운다: 표의 끝까지
@rest:  lda sat_n
        cmp #64
        bcs @end
        jsr sat_seek
@z:     st1 #0                  ; 세로 0 = 화면 밖
        st2 #0
        st1 #0
        st2 #0
        st1 #0
        st2 #0
        st1 #0
        st2 #0
        inc a
        cmp #64
        bne @z
@end:   rts

sat_seek:                       ; VRAM 쓰기 주소 = 표의 sat_n번째. A는 그대로
        ldx sat_seq
        bne @ok
        pha
        stz z:vdc_sel
        st0 #0
        lda sat_n
        asl a
        asl a
        sta a:VDC_LO
        lda sat_hi
        sta a:VDC_HI
        inc sat_seq
        lda #2
        sta z:vdc_sel
        st0 #2
        pla
@ok:    rts

; A = 캐시의 칸, ki = Y, kj = X, kk = 속성 -> 표에 한 항목
put_spr:
        sta z:kt
        jsr sat_seek
        lda #240                ; 세로: 화면의 y = 240 - X. 위쪽 부분과 아래쪽 부분이 밀린 만큼 뺀다
        sec
        sbc z:kj
        ldx layout
        cmp lay_edge,x
        bcc :+
        inx
        inx
:       ldy #0
        clc
        adc lay_off,x
        bcc :+
        iny
:       sta a:VDC_LO
        sty a:VDC_HI
        lda #228 + 32 - 256     ; 가로: 228 - Y + 32
        ldy #1
        sec
        sbc z:ki
        bcs :+
        dey
:       sta a:VDC_LO
        sty a:VDC_HI
        lda z:kt                ; 무늬 번호 = VRAM 주소 / 32
        stz z:kt+1
        asl a
        rol z:kt+1
        clc
        adc #<(VR_CELL / 32)
        sta a:VDC_LO
        lda z:kt+1
        adc #>(VR_CELL / 32)
        sta a:VDC_HI
        lda z:kk                ; 속성: b7 앞, b3-0 팔레트 / 위: b7 상하, b3 좌우 뒤집기
        and #$0F
        ora #$80
        sta a:VDC_LO
        cla
        bbr5 kk, :+
        ora #$08
:       bbs4 kk, :+
        ora #$80
:       sta a:VDC_HI
        inc sat_n
        rts
; 화면 배치마다(+0 글자 화면, +1 게임): 이 y부터는 아래쪽 부분. 더하는 값 = 64 - 밀린 줄 수(위쪽 0-1, 아래쪽 2-3)
lay_edge:.byte 17, 33
lay_off:.byte 64, 64 - 8, 64 - 16, 64 - 16

; kv = 스프라이트 번호 0-511 -> A = 캐시의 칸. 없으면 무늬를 올린다. $FF = 자리가 없다
cell:   ldx z:kv
        lda z:kv+1
        bne @hi
        lda sp_slot,x
        bra :+
@hi:    lda sp_slot+256,x
:       cmp #$FF
        beq @load
        tax
        lda sp_tick
        sta sp_use,x
        txa
        rts
@load:  ldy #NCEL
        ldx sp_next
@find:  inx                     ; 이번 그림과 앞의 두 그림이 쓰지 않은 칸
        cpx #NCEL
        bcc :+
        clx
:       lda sp_tick
        sec
        sbc sp_use,x
        cmp #3
        bcs @got
        dey
        bne @find
        inc miss
        lda #$FF
        rts
@got:   stx sp_next
        lda sp_tick
        sta sp_use,x
        ldy own_lo,x            ; 전 주인의 자리를 지운다
        lda own_hi,x
        bmi @new                ; $FF = 빈 칸이었다
        bne @o1
        lda #$FF
        sta sp_slot,y
        bra @new
@o1:    lda #$FF
        sta sp_slot+256,y
@new:   lda z:kv
        sta own_lo,x
        tay
        lda z:kv+1
        sta own_hi,x
        bne @n1
        txa
        sta sp_slot,y
        bra @up
@n1:    txa
        sta sp_slot+256,y
@up:    phx
        stz sat_seq             ; 쓰기 주소가 바뀐다
        txa                     ; VRAM 주소 = VR_CELL + 칸 x 64
        stz z:kt
        lsr a
        ror z:kt
        lsr a
        ror z:kt
        tax
        stz z:vdc_sel
        st0 #0
        clc
        lda z:kt
        adc #<VR_CELL
        sta a:VDC_LO
        txa
        adc #>VR_CELL
        sta a:VDC_HI
        lda #2
        sta z:vdc_sel
        st0 #2
        lda z:kv+1              ; ROM: 무늬 하나 128바이트, 뱅크 하나에 64개
        sta z:kt
        lda z:kv
        asl a
        rol z:kt
        asl a
        rol z:kt
        lda z:kt
        clc
        adc #<SPRBANK
        tam #$04
        lda z:kv                ; 뱅크 안의 자리 = (번호 & 63) x 128
        and #$3F
        lsr a
        ora #$40
        sta cel_src+2
        cla
        ror a
        sta cel_src+1
        ldx #4                  ; 32바이트씩: 긴 전송은 래스터 인터럽트를 늦춘다
@cp:    jsr cel_src
        lda cel_src+1
        clc
        adc #32
        sta cel_src+1
        dex
        bne @cp
        lda #<COMBOBANK
        tam #$04
        pla
        rts
        .segment "BSS"
cel_src:.res 8
        .segment "NATIVE"

; 앞쪽 타일: 배경 뒤 속성의 불투명한 스프라이트를 표의 맨 앞에 두면 그 뒤의 스프라이트가 가려지고, 마스크 자신은 배경에 가려진다.
; 배경의 0번 점(검정)으로는 마스크가 비쳐 보이므로 마스크도 검정이다. 표시판(줄 1-3)에는 두지 않는다
masks:  lda layout
        beq @end
        ldx #5 * 4
@byte:  lda prio,x
        bne @some
@nb:    inx
        cpx #32 * 4
        bne @byte
@end:   rts
@some:  sta z:kq                ; 두 칸씩 본다
        phx
        txa                     ; 가로 = (X & 3) x 64
        and #3
        asl a
        asl a
        asl a
        asl a
        asl a
        asl a
        sta z:kj
        txa
        and #$7C                ; 세로 = 줄 x 8
        asl a
        sta z:ki
        ldy #4
@pair:  lda z:kq
        and #$C0
        beq @nx
        ldx #0                  ; %10 = 왼쪽, %01 = 오른쪽, %11 = 두 칸
        cmp #$80
        beq :+
        inx
        cmp #$40
        beq :+
        inx
:       lda sat_n
        cmp #24                 ; 스프라이트 자리를 남겨 둔다
        bcs @nx
        phx
        jsr sat_seek
        plx
        lda z:ki
        clc
        adc #64 - 16
        sta a:VDC_LO
        cla
        rol a
        sta a:VDC_HI
        lda z:kj
        clc
        adc #32
        sta a:VDC_LO
        cla
        rol a
        sta a:VDC_HI
        txa
        asl a
        clc
        adc #<(VR_MASK / 32)
        sta a:VDC_LO
        cla
        adc #>(VR_MASK / 32)
        sta a:VDC_HI
        lda #MASKPAL            ; b7 = 0: 배경 뒤
        sta a:VDC_LO
        st2 #0
        inc sat_n
@nx:    asl z:kq
        asl z:kq
        lda z:kj
        clc
        adc #16
        sta z:kj
        dey
        bne @pair
        plx
        bra @nb
