; CODE2: 아케이드 코드 A94B - AA51 를 옮긴 것(원본: src/main/foot_enemies2.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; X의 발밑에 바닥이 있나? 출력: 캐리 1 = 있음(맵 코드 1 또는 6), A = 맵 코드
foe_on_ground:
        ; A94B LDA <<-$0C,X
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
        ; A94D LDB <<-$0A,X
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
        lda (rP)
        sta z:rB
        sax
        ; A94F ADDA #$10 ; 위치에서 오른쪽 16, 아래 32 인 점
        clc
        adc #$10
        ; A951 ADDB #$20
        tax
        lda z:rB
        clc
        adc #$20
        sta z:rB
        sax
        ; A953 JSR map_type_at ; 그 점의 맵 코드
        jsr map_type_at
        ; A956 CMPA #$01 ; 단단한 바닥
        cmp #$01
        ; A958 BEQ loc_A960
        beq loc_A960
        ; A95A CMPA #$06
        cmp #$06
        ; A95C BEQ loc_A960
        beq loc_A960
        ; A95E CLRB  ; 캐리 0: 바닥 없음
        stz z:rB
        clc
        ; A95F RTS
        rts
loc_A960:
        ; A960 COMB  ; 캐리 1
        tax
        lda z:rB
        eor #$FF
        sta z:rB
        sax
        sec
        ; A961 RTS
        rts
foe7_start:
        ; A97C LDU #foe7_closed_script
        ldx #<(foe7_closed_script)
        stx z:rU
        ldx #>(foe7_closed_script)
        stx z:rU+1
        ; A97F JSR script_set
        jsr script_set
        ; A982 LDD #$C108 ; 상태 바이트 $C1, 8프레임 뒤 열린다
        ldx #$08
        stx z:rB
        lda #$C1
        ; A985 STB <<5,X
        tax
        lda z:rB
        ldy #5
        sta (rX),y
        sax
        ; A987 JSR foe_set_status
        jsr far_s_foe_set_status
        ; A98A INC <<-$0E,X ; 상태 1
        tax
        clc
        lda z:rX
        adc #<(-14)
        sta z:rP
        lda z:rX+1
        adc #>(-14)
        sta z:rP+1
        txa
        lda (rP)
        inc a
        sta (rP)
loc_A98C:
        ; A98C RTS
        rts
foe7_wait:
        ; A98D JSR obj_animate
        jsr obj_animate
        ; A990 DEC <<5,X
        ldy #5
        lda (rX),y
        dec a
        sta (rX),y
        ; A992 BNE loc_A98C ; 아직 아님
        bne loc_A98C

; 열기 시작: 32 프레임 뒤 발사
foe7_open:
        ; A994 LDA #$20
        lda #$20
        ; A996 STA <<5,X
        ldy #5
        sta (rX),y
        ; A998 LDU #foe7_opening_script ; 열리는 스크립트
        ldx #<(foe7_opening_script)
        stx z:rU
        ldx #>(foe7_opening_script)
        stx z:rU+1
        ; A99B JSR script_set
        jsr script_set
        ; A99E INC <<-$0E,X ; 상태 2
        php
        tax
        clc
        lda z:rX
        adc #<(-14)
        sta z:rP
        lda z:rX+1
        adc #>(-14)
        sta z:rP+1
        txa
        lda (rP)
        inc a
        sta (rP)
        plp
        ; A9A0 LDB #$06 ; 소리
        ldx #$06
        stx z:rB
        ; A9A2 JMP sound_request
        jmp sound_request
foe11_wait:
        ; AA42 JSR obj_animate
        jsr obj_animate
        ; AA45 LDA <<-$0A,X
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
        ; AA47 SUBA #$C0
        sec
        sbc #$C0
        ; AA49 ADDA #$04
        clc
        adc #$04
        ; AA4B CMPA #$09 ; y = $BC-$C4
        cmp #$09
        ; AA4D LBCS foe7_open ; 열림
        bcc foe7_open
        ; AA51 RTS
        rts
