; CODE1: 아케이드 코드 AC43 - AC7D 를 옮긴 것(원본: src/main/foot_enemies2.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 대부분 종류의 상태 -2: 32 프레임 떨어지고 48 프레임 뒤 기록을 비운다
foe_dying:
        ; AC43 JSR obj_animate
        jsr far_s_obj_animate
        ; AC46 LDA <<-$0F,X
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
        ; AC48 CMPA #$04 ; 종류 4만 색이 바뀐다
        cmp #$04
        ; AC4A BNE loc_AC71
        bne loc_AC71
        ; AC4C LDA <<-8,X
        tax
        clc
        lda z:rX
        adc #<(-8)
        sta z:rP
        lda z:rX+1
        adc #>(-8)
        sta z:rP+1
        txa
        lda (rP)
        ; AC4E CMPA #$24 ; 스크립트가 코드 $24 에 이르면
        cmp #$24
        ; AC50 BNE loc_AC71 ; 아직 아님
        bne loc_AC71
        ; AC52 LDB <<3,X
        ldy #3
        lda (rX),y
        sta z:rB
        ; AC54 ANDB #$31 ; 속성의 b5, b4, b0 을 유지하고 b7 과 b3 을 켠다
        lda z:rB
        and #$31
        sta z:rB
        ; AC56 ORB #$88
        lda z:rB
        ora #$88
        sta z:rB
        ; AC58 STB <<3,X
        lda z:rB
        ldy #3
        sta (rX),y
        ; AC5A LDA #$01 ; 모든 부분의 스프라이트 코드 비트 / 색 바이트 = 1
        lda #$01
        ; AC5C STA <<-7,X
        tax
        clc
        lda z:rX
        adc #<(-7)
        sta z:rP
        lda z:rX+1
        adc #>(-7)
        sta z:rP+1
        txa
        sta (rP)
        ; AC5E STA <$11,X
        ldy #17
        sta (rX),y
        ; AC61 STA <$29,X
        ldy #41
        sta (rX),y
        ; AC64 LDA <$1B,X ; 부분 2와 3의 속성
        ldy #27
        lda (rX),y
        ; AC67 ANDA #$21
        and #$21
        ; AC69 ORA #$80
        ora #$80
        ; AC6B STA <$1B,X
        ldy #27
        sta (rX),y
        ; AC6E STA <$33,X
        ldy #51
        sta (rX),y
loc_AC71:
        ; AC71 DEC <<5,X ; 48 프레임이 지남:
        ldy #5
        lda (rX),y
        dec a
        sta (rX),y
        ; AC73 LBEQ foe_free ; 기록을 비운다
        bne *+5
        jmp foe_free
        ; AC77 DEC <<6,X ; 이동은 32 프레임
        ldy #6
        lda (rX),y
        dec a
        sta (rX),y
        ; AC79 LBPL foe_fall ; 중력과 이동
        bmi *+5
        jmp foe_fall
        ; AC7D RTS
        rts
