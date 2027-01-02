; 화면, 손으로 쓴 부분 - 스프라이트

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
