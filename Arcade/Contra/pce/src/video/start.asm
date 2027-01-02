; 화면, 손으로 쓴 부분 - 시작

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
