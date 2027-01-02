; CODE5: 아케이드 코드 D713 - D754 를 옮긴 것(원본: src/main/enemy_types_1.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 아이템 24, 상태 0.
item24_init:
        ; D713 LDU #item24_init_data
        ldx #<(item24_init_data)
        stx z:rU
        ldx #>(item24_init_data)
        stx z:rU+1
        ; D716 LDD ,U++
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L603_
        inc z:rU+1
L603_:
        inc z:rU
        bne L604_
        inc z:rU+1
L604_:
        ; D718 STA <<$0D,X ; 접촉 판정 반폭 $1A
        ldy #13
        sta (rX),y
        ; D71A STB <<$0F,X ; 탄이 통과한다
        lda z:rB
        ldy #15
        sta (rX),y
        ; D71C LDA <<-$10,X
        tax
        clc
        lda z:rX
        adc #<(-16)
        sta z:rP
        lda z:rX+1
        adc #>(-16)
        sta z:rP+1
        txa
        lda (rP)
        ; D71E ANDA #$03 ; "사용 중" 비트 두 개만 유지
        and #$03
        ; D720 STA <<-$10,X
        tax
        clc
        lda z:rX
        adc #<(-16)
        sta z:rP
        lda z:rX+1
        adc #>(-16)
        sta z:rP+1
        txa
        sta (rP)
        ; D722 LDD ,U++
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L605_
        inc z:rU+1
L605_:
        inc z:rU
        bne L606_
        inc z:rU+1
L606_:
        ; D724 STD <<-2,X ; x 속도 -0.125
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
        ; D726 LDD ,U++
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L607_
        inc z:rU+1
L607_:
        inc z:rU
        bne L608_
        inc z:rU+1
L608_:
        ; D728 STD ,X ; y 속도 -1.75: 위로 튀어 오른다
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        ; D72A LDD ,U++
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L609_
        inc z:rU+1
L609_:
        inc z:rU
        bne L610_
        inc z:rU+1
L610_:
        ; D72C STD <$12,X ; 중력 $0010
        ldy #18
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; D72F LDA <<-$0C,X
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
        ; D731 ADDA #$10
        clc
        adc #$10
        ; D733 BPL loc_D73E ; x가 $70 미만: 계속 오른쪽으로 흐른다
        bpl loc_D73E
        ; D735 LDD <<-2,X
        tax
        clc
        lda z:rX
        adc #<(-2)
        sta z:rP
        lda z:rX+1
        adc #>(-2)
        sta z:rP+1
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
        ; D737 COMA  ; 아니면 왼쪽으로 흐른다
        eor #$FF
        ; D738 COMB
        tax
        lda z:rB
        eor #$FF
        sta z:rB
        sax
        ; D739 ADDD #$0001
        tax
        clc
        lda z:rB
        adc #$01
        sta z:rB
        txa
        adc #$00
        ; D73C STD <<-2,X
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
loc_D73E:
        ; D73E LDU #item_pickup_codes ; 변형별 획득 코드
        ldx #<(item_pickup_codes)
        stx z:rU
        ldx #>(item_pickup_codes)
        stx z:rU+1
        ; D741 LDB <$16,X
        ldy #22
        lda (rX),y
        sta z:rB
        ; D744 LDA B,U
        ldy z:rB
        lda (rU),y
        ; D746 STA <$17,X ; +$17 = 획득 코드
        ldy #23
        sta (rX),y
        ; D749 LDU #item24_appear_anims ; 나타나는 애니메이션, 구르는 애니메이션으로 이어진다
        ldx #<(item24_appear_anims)
        stx z:rU
        ldx #>(item24_appear_anims)
        stx z:rU+1
        ; D74C LSLB
        asl z:rB
        ; D74D LEAU B,U
        php
        sta z:rT
        lda z:rB
        clx
        tay
        bpl L611_
        dex
L611_:
        clc
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        lda z:rT
        plp
        ; D74F JSR enemy_anim_start
        jsr far_s_enemy_anim_start
        ; D752 INC <<-$0E,X
        tax
        clc
        lda z:rX
        adc #<(-14)
        sta z:rP
        lda z:rX+1
        adc #>(-14)
        sta z:rP+1
        txa
        tax
        lda (rP)
        inc a
        sta (rP)
        sax
        ; D754 JMP enemy_free_if_outside
        jmp far_s_enemy_free_if_outside
