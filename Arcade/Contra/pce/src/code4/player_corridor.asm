; CODE4: 아케이드 코드 9A55 - 9A9F 를 옮긴 것(원본: src/main/player_corridor.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 통로의 탄을 준비한다. 입력: X = 플레이어, Y = 탄. 속도는 총에서 먼 벽의 한 점을 향하도록 정한다.
corridor_shot_init:
        ; 9A55 LDA #$80 ; 활성, 먼 벽에 닿기 전에는 맞힐 수 없음
        lda #$80
        ; 9A57 STA <<-$10,Y
        tax
        clc
        lda z:rY
        adc #<(-16)
        sta z:rP
        lda z:rY+1
        adc #>(-16)
        sta z:rP+1
        txa
        sta (rP)
        ; 9A59 LDA <<-$0D,X ; 주인
        tax
        clc
        lda z:rX
        adc #<(-13)
        sta z:rP
        lda z:rX+1
        adc #>(-13)
        sta z:rP+1
        txa
        lda (rP)
        ; 9A5B STA <<-$0F,Y
        tax
        clc
        lda z:rY
        adc #<(-15)
        sta z:rP
        lda z:rY+1
        adc #>(-15)
        sta z:rP+1
        txa
        sta (rP)
        ; 9A5D LDU #corridor_shot_class
        ldx #<(corridor_shot_class)
        stx z:rU
        ldx #>(corridor_shot_class)
        stx z:rU+1
        ; 9A60 LDA <<-$0F,X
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
        ; 9A62 LDA A,U ; 상태별 높이 등급
        tay
        lda (rU),y
        ; 9A64 STA <<-$0D,Y ; 0 = 바닥에서 쏜 탄, 구르는 물체를 맞힐 수 있다($7A2C)
        tax
        clc
        lda z:rY
        adc #<(-13)
        sta z:rP
        lda z:rY+1
        adc #>(-13)
        sta z:rP+1
        txa
        sta (rP)
        ; 9A66 LDA <<5,X
        ldy #5
        lda (rX),y
        ; 9A68 ANDA #$3F ; 배리어와 점프 비트를 뺀 값
        and #$3F
        ; 9A6A STA <<7,Y
        ldy #7
        sta (rY),y
        ; 9A6C LDA #$06
        lda #$06
        ; 9A6E STA IO_BANKSWITCH
        jsr setbank
        ; 9A71 JSR shot_far_target ; U = 조준점, -$0E = 탄이 끝나는 높이
        jsr shot_far_target
        ; 9A74 CLRA
        cla
        ; 9A75 STA IO_BANKSWITCH
        jsr setbank
        ; 9A78 LDB <<-$0A,X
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
        sta z:rB
        ; 9A7A SUBB #$10 ; 총의 높이
        lda z:rB
        sec
        sbc #$10
        sta z:rB
        ; 9A7C LDA <<-$0F,X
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
        ; 9A7E CMPA #$02
        cmp #$02
        ; 9A80 BNE loc_9A84 ; 엎드림: 12 픽셀 아래
        bne loc_9A84
        ; 9A82 ADDB #$0C
        lda z:rB
        clc
        adc #$0C
        sta z:rB
loc_9A84:
        ; 9A84 LDA <<-$0C,X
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
        ; 9A86 ADDA #$08
        clc
        adc #$08
        ; 9A88 JSR aim_velocity ; A,B에서 U로 향하는 속도 워드
        jsr aim_velocity
        ; 9A8B LDD aim_speed_y
        ldx a:aim_speed_y+1
        stx z:rB
        lda a:aim_speed_y
        ; 9A8E ASRA  ; x 1.5
        cmp #$80
        ror a
        ; 9A8F RORB
        ror z:rB
        ; 9A90 ADDD aim_speed_y
        tax
        clc
        lda z:rB
        adc a:aim_speed_y+1
        sta z:rB
        txa
        adc a:aim_speed_y
        ; 9A93 STD <<-2,Y ; 좌우
        tax
        clc
        lda z:rY
        adc #<(-2)
        sta z:rP
        lda z:rY+1
        adc #>(-2)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
        ; 9A95 LDD aim_speed_x
        ldx a:aim_speed_x+1
        stx z:rB
        lda a:aim_speed_x
        ; 9A98 ASRA
        cmp #$80
        ror a
        ; 9A99 RORB
        ror z:rB
        ; 9A9A ADDD aim_speed_x
        tax
        clc
        lda z:rB
        adc a:aim_speed_x+1
        sta z:rB
        txa
        adc a:aim_speed_x
        ; 9A9D STD ,Y ; 높이
        sta (rY)
        lda z:rB
        ldy #1
        sta (rY),y
        ; 9A9F RTS
        rts
