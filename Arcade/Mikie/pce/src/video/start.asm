; 화면, 손으로 쓴 부분 - 시작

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
