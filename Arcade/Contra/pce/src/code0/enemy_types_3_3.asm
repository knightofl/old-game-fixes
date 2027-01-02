; CODE0: 아케이드 코드 E83C - E888 를 옮긴 것(원본: src/main/enemy_types_3.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 국면 0: x 속도의 부호가 바뀌거나 y 속도가 $18/256 이하가 될 때까지 감속한다.
homing_brake:
        ; E83C LDA <<-2,X
        tax
        clc
        lda z:rX
        adc #<(-2)
        sta z:rP
        lda z:rX+1
        adc #>(-2)
        sta z:rP+1
        txa
        lda (rP)
        ; E83E EORA <$15,X ; 부호가 처음과 다르다
        ldy #21
        eor (rX),y
        ; E841 BMI loc_E852
        bmi loc_E852
        ; E843 LDD ,X
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        tax
        ; E845 BPL loc_E84C
        bpl loc_E84C
        ; E847 COMA  ; y 속도의 절댓값
        eor #$FF
        ; E848 COMB
        tax
        lda z:rB
        eor #$FF
        sta z:rB
        sax
        ; E849 ADDD #$0001
        tax
        clc
        lda z:rB
        adc #$01
        sta z:rB
        txa
        adc #$00
loc_E84C:
        ; E84C CMPD #$0018 ; 프레임당 $18/256 픽셀
        cmp #$00
        bne L701_
        ldx z:rB
        cpx #$18
L701_:
        ; E850 BHI loc_E866
        beq L702_
        bcs loc_E866
L702_:
loc_E852:
        ; E852 JSR accel_to_target ; 플레이어 쪽으로 새 가속도
        jsr accel_to_target
        ; E855 INC <<-3,X
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        lda (rP)
        inc a
        sta (rP)
        ; E857 LDU #homing_2e_fast_anims ; 유형 2E 의 빠른 그림
        ldx #<(homing_2e_fast_anims)
        stx z:rU
        ldx #>(homing_2e_fast_anims)
        stx z:rU+1
        ; E85A LDA <<-$0F,X
        tax
        clc
        lda z:rX
        adc #<(-15)
        sta z:rP
        lda z:rX+1
        adc #>(-15)
        sta z:rP+1
        txa
        lda (rP)
        ; E85C CMPA #$40 ; 유형 $40 에는 자체 그림이 있다
        cmp #$40
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; E85E BNE loc_E863
        beq *+5
        jmp enemy_anim_start
        ; E860 LDU #homing_40_fast_anims
        ldx #<(homing_40_fast_anims)
        stx z:rU
        ldx #>(homing_40_fast_anims)
        stx z:rU+1
loc_E863:
        ; E863 JMP enemy_anim_start
        jmp enemy_anim_start
loc_E866:
        ; E866 RTS
        rts

; 국면 1: 매 프레임 가장 가까운 플레이어 쪽으로 가속한다.
homing_follow:
        ; E867 JSR target_nearest_player
        jsr target_nearest_player
        ; E86A LDA homing_off ; 유형 42 가 전환함: 마지막 가속도를 유지한다
        lda a:homing_off
        ; E86D BEQ loc_E870
        beq loc_E870
        ; E86F RTS
        rts
loc_E870:
        ; E870 LDY <$1E,X
        ldy #30
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; E874 LDA <<-$10,Y
        tax
        clc
        lda z:rY
        adc #<(-16)
        sta z:rP
        lda z:rY+1
        adc #>(-16)
        sta z:rP+1
        txa
        lda (rP)
        ; E876 BITA #$40 ; 표적이 살아 있는가?
        bit #$40
        ; E878 BNE loc_E87B
        bne loc_E87B
        ; E87A RTS
        rts
loc_E87B:
        ; E87B JSR accel_to_target
        jsr accel_to_target
        ; E87E LDD <<6,X ; 효과 없음: 같은 워드를 읽어 그대로 저장한다(E882 도 같음)
        ldy #7
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; E880 STD <<6,X
        ldy #6
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; E882 LDD <$12,X
        ldy #19
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; E885 STD <$12,X
        ldy #18
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; E888 RTS
        rts
