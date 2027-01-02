; CODE3: 아케이드 코드 D5A1 - D709 를 옮긴 것(원본: src/main/enemy_types_1.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 비행체, 상태 0: 플레이어들의 +5 비트(무기)가 통틀어 0 또는 $20 일 때만 만들어지고, 두 비행 방향 중 하나를 택한다.
flyer_init:
        ; D5A1 LDA weapon_bits ; 두 플레이어 +5 의 OR(b0 제외), BE9E 에서 만든다
        lda a:weapon_bits
        ; D5A4 BEQ loc_D5AD
        beq loc_D5AD
        ; D5A6 CMPA #$20 ; $20 = 연사. 다른 무기나 배리어($80)가 있으면 비행체가 나오지 않는다
        cmp #$20
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; D5A8 BEQ loc_D5AD
        beq loc_D5AD
        ; D5AA JMP enemy_free ; 아니면 기록을 바로 해제
        jmp far_s_enemy_free
loc_D5AD:
        ; D5AD LDU #flyer_00_anims ; 애니메이션: 코드 F0, F4, 각 8프레임
        ldx #<(flyer_00_anims)
        stx z:rU
        ldx #>(flyer_00_anims)
        stx z:rU+1
        ; D5B0 JSR enemy_anim_start
        jsr far_s_enemy_anim_start
        ; D5B3 LDU #flyer_init_data ; 크기 0 / $0C, 내구력 1. 상태도 다음으로 넘긴다
        ldx #<(flyer_init_data)
        stx z:rU
        ldx #>(flyer_init_data)
        stx z:rU+1
        ; D5B6 JSR set_sizes_hp
        jsr set_sizes_hp
        ; D5B9 LDA <stage_type
        lda z:stage_type
        ; D5BB CMPA #$01 ; 스테이지 종류 1은 모니터 아래쪽으로 스크롤한다
        cmp #$01
        ; D5BD BEQ loc_D5DE
        bne *+5
        jmp loc_D5DE
        ; D5BF LDD ,U++ ; 다른 스테이지: x 속도 -1.5픽셀(오른쪽으로)
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L582_
        inc z:rU+1
L582_:
        inc z:rU
        bne L583_
        inc z:rU+1
L583_:
        ; D5C1 STD <<-2,X
        tax
        clc
        lda z:rX
        adc #<(-2)
        sta z:rP
        lda z:rX+1
        adc #>(-2)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
        ; D5C3 CLR ,X ; y 속도는 0에서 시작
        cla
        sta (rX)
        ; D5C5 CLR <<1,X
        ldy #1
        cla
        sta (rX),y
        ; D5C7 LDD ,U++
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L584_
        inc z:rU+1
L584_:
        inc z:rU
        bne L585_
        inc z:rU+1
L585_:
        ; D5C9 STD <$12,X ; y 가속도 $0026
        ldy #18
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; D5CC LDD ,U++
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L586_
        inc z:rU+1
L586_:
        inc z:rU
        bne L587_
        inc z:rU+1
L587_:
        ; D5CE STD <$1E,X ; y 속도의 한계: 프레임마다 3픽셀
        ldy #30
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; D5D1 LDA <<-$0A,X
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        lda (rP)
        ; D5D3 ANDA #$07 ; 시작 y의 하위 3비트가 아이템을 고른다
        and #$07
        ; D5D5 STA <$16,X ; +$16 = 아이템 변형
        ldy #22
        sta (rX),y
        ; D5D8 LDD #$00F0 ; x = $F0, 왼쪽 끝에서 시작
        ldx #$F0
        stx z:rB
        lda #$00
        ; D5DB STD <<-$0D,X
        tax
        clc
        lda z:rX
        adc #<(-13)
        sta z:rP
        lda z:rX+1
        adc #>(-13)
        sta z:rP+1
        txa
        sta (rP)
        tax
        lda z:rB
        ldy #1
        sta (rP),y
        sax
        ; D5DD RTS
        rts
loc_D5DE:
        ; D5DE LDD ,U++ ; 스테이지 종류 1: y 속도 -1.5픽셀(위로)
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L588_
        inc z:rU+1
L588_:
        inc z:rU
        bne L589_
        inc z:rU+1
L589_:
        ; D5E0 STD ,X
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        ; D5E2 CLR <<-2,X ; x 속도는 0에서 시작
        tax
        clc
        lda z:rX
        adc #<(-2)
        sta z:rP
        lda z:rX+1
        adc #>(-2)
        sta z:rP+1
        txa
        cla
        sta (rP)
        ; D5E4 CLR <<-1,X
        tax
        clc
        lda z:rX
        adc #<(-1)
        sta z:rP
        lda z:rX+1
        adc #>(-1)
        sta z:rP+1
        txa
        cla
        sta (rP)
        ; D5E6 LDD ,U++
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L590_
        inc z:rU+1
L590_:
        inc z:rU
        bne L591_
        inc z:rU+1
L591_:
        ; D5E8 STD <<6,X ; x 가속도
        ldy #6
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; D5EA LDD ,U++
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L592_
        inc z:rU+1
L592_:
        inc z:rU
        bne L593_
        inc z:rU+1
L593_:
        ; D5EC STD <$1E,X ; x 속도의 한계
        ldy #30
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; D5EF LDA <<-$0C,X ; 시작 x의 하위 3비트가 아이템을 고른다
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        lda (rP)
        ; D5F1 ANDA #$07
        and #$07
        ; D5F3 STA <$16,X
        ldy #22
        sta (rX),y
        ; D5F6 LDA <<3,X
        ldy #3
        lda (rX),y
        ; D5F8 ANDA #$FE ; y의 b8을 지운다
        and #$FE
        ; D5FA LDB #$E0 ; y = $E0, 맨 아래에서 시작
        ldx #$E0
        stx z:rB
        ; D5FC STA <<3,X
        ldy #3
        sta (rX),y
        ; D5FE STB <<-$0A,X
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        tax
        lda z:rB
        sta (rP)
        sax
        ; D600 RTS
        rts

; 보병의 자리에 종류 24 아이템을 만든다. 입력: A = 변형(호출한 쪽 8AE0: 난수 1-4), U = 보병 기록. X는 유지.
item_drop_24:
        ; D6E9 PSHS X
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ; D6EB STA <tmpa0 ; 변형
        sta z:tmpa0
        ; D6ED CLRA
        cla
        ; D6EE LDB <<-$0C,U
        tax
        clc
        lda z:rU
        adc #<(-12)
        sta z:rP
        lda z:rU+1
        adc #>(-12)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sta z:rB
        sax
        ; D6F0 STD spawn_x ; 새 물체의 x
        sta a:spawn_x
        ldx z:rB
        stx a:spawn_x+1
        ; D6F3 LDB <<-$0A,U
        tax
        clc
        lda z:rU
        adc #<(-10)
        sta z:rP
        lda z:rU+1
        adc #>(-10)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sta z:rB
        sax
        ; D6F5 STD spawn_y ; y
        sta a:spawn_y
        ldx z:rB
        stx a:spawn_y+1
        ; D6F8 LDA #$24 ; 유형 $24
        lda #$24
        ; D6FA LDB #$00 ; 한 부분짜리 물체
        stz z:rB
        ; D6FC STD spawn_type
        sta a:spawn_type
        ldx z:rB
        stx a:spawn_type+1
        ; D6FF JSR enemy_spawn
        jsr enemy_spawn
        ; D702 BCC loc_D709 ; 빈 기록 없음: 아이템 없음
        bcc loc_D709
        ; D704 LDA <tmpa0
        lda z:tmpa0
        ; D706 STA <$16,X ; +$16 = 변형
        ldy #22
        sta (rX),y
loc_D709:
        ; D709 PULS X,PC
        plx
        stx z:rX+1
        plx
        stx z:rX
        rts
