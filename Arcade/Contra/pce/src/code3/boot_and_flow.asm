; CODE3: 아케이드 코드 80EC - 8106 를 옮긴 것(원본: src/main/boot_and_flow.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 전원 투입 초기화의 끝(뱅크 0에서 들어옴): 사운드 CPU에 모노/스테레오를 알리고, 팔레트를 넣고, 인터럽트를 허용하고, 명령 루프로 들어간다.
main_start:
        ; 80EC LDB #$70 ; 소리 70 = 스테레오
        ldx #$70
        stx z:rB
        ; 80EE LDA <dsw3_inv
        lda z:dsw3_inv
        ; 80F0 BITA #$08 ; DSW3 b3, 반전: 섬 = 모노
        bit #$08
        ; 80F2 BEQ loc_80F6
        beq loc_80F6
        ; 80F4 LDB #$71 ; 소리 71 = 모노
        ldx #$71
        stx z:rB
loc_80F6:
        ; 80F6 JSR sound_request
        jsr far_s_sound_request
        ; 80F9 BSR palette_load_stage ; 여기서 stage_palette 는 0: 첫 스테이지의 세트
        jsr palette_load_stage
        ; 80FB LDA <shadow_ctrl7
        ; 80FD ORA #$12 ; b1 = 수직 귀선 인터럽트; b4는 참고 자료에 의미가 없음
        ora #$12
        ; 80FF STA <shadow_ctrl7
        sta z:shadow_ctrl7
        ; 8101 STA >K1_CTRL7
        ; 8104 ANDCC #$EF ; 여기부터 CPU가 IRQ를 받음
        ; 8106 BRA cmd_loop
        rts
