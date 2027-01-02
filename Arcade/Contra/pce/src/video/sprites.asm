; 화면, 손으로 쓴 부분 - 스프라이트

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
