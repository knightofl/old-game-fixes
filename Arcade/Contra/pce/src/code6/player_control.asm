; CODE6: 아케이드 코드 8E73 - 8FF6 를 옮긴 것(원본: src/main/player_control.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 총 각도 +$18 = 방향 +$15 x 4로 바로 설정한다.
player_set_gun:
        ; 8E73 LDA #$06
        lda #$06
        ; 8E75 STA IO_BANKSWITCH
        jsr setbank
        ; 8E78 JMP plr_aim_set
        jmp plr_aim_set

; 이전 위치에서 아래로 한 픽셀씩 내려가며 첫 바닥을 찾아 그 위에 선다.
player_fit_floor:
        ; 8F90 LDA <$1F,X
        ldy #31
        lda (rX),y
        ; 8F93 BNE loc_8FB5 ; 발판 물체에서는 하지 않음
        bne loc_8FB5
        ; 8F95 LDA <<-$0C,X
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
        ; 8F97 ADDA #$10
        clc
        adc #$10
        ; 8F99 LDB <<7,X ; 이동 전의 위치 바이트
        tax
        ldy #7
        lda (rX),y
        sta z:rB
        sax
        ; 8F9B INCB
        inc z:rB
        ; 8F9C STB <<7,X
        tax
        lda z:rB
        ldy #7
        sta (rX),y
        sax
        ; 8F9E ADDB #$1F ; 32 픽셀 아래 = 발
        tax
        lda z:rB
        clc
        adc #$1F
        sta z:rB
        sax
        ; 8FA0 STD <tmp54
        sta z:tmp54
        ldx z:rB
        stx z:tmp54+1
        ; 8FA2 JSR map_type_at
        jsr far_s_map_type_at
        ; 8FA5 BNE loc_8FAE ; 맵 바닥을 찾음
        bne loc_8FAE
        ; 8FA7 LDD <tmp54
        ldx z:tmp54+1
        stx z:rB
        lda z:tmp54
        ; 8FA9 JSR platform_find
        jsr far_s_platform_find
        ; 8FAC BEQ player_fit_floor ; 아직 없음: 다음 픽셀
        beq player_fit_floor
loc_8FAE:
        ; 8FAE LDA <<7,X
        ldy #7
        lda (rX),y
        ; 8FB0 CLRB
        stz z:rB
        ; 8FB1 SUBD <scroll_dx ; 이 프레임의 스크롤을 한 워드 dx:dy로 뺀다: 좌우 스크롤은 소수부에 들어가 발이 1픽셀 높게 선다(측정함)
        tax
        sec
        lda z:rB
        sbc z:scroll_dx+1
        sta z:rB
        txa
        sbc z:scroll_dx
        ; 8FB3 STD <<-$0A,X
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
loc_8FB5:
        ; 8FB5 RTS
        rts
player_fall_in_water:
        ; 8FDF JSR player_fit_floor ; 수면이 정확히 발 위치
        jsr player_fit_floor
        ; 8FE2 CLR <$23,X
        ldy #35
        cla
        sta (rX),y
        clc

; 상태 3으로 바꾼다, 12 프레임 동안 물보라.
player_enter_water:
        ; 8FE5 LDB #$37 ; 소리: 물
        ldx #$37
        stx z:rB
        ; 8FE7 JSR sound_request
        jsr far_s_sound_request
        ; 8FEA LDA #$03
        lda #$03
        ; 8FEC STA <<-$0F,X ; 상태 3
        tax
        clc
        lda z:rX
        adc #<(-15)
        sta z:rP
        lda z:rX+1
        adc #>(-15)
        sta z:rP+1
        txa
        sta (rP)
        ; 8FEE LDA #$0C
        lda #$0C
        ; 8FF0 STA <$1E,X
        ldy #30
        sta (rX),y
        ; 8FF3 LDU #player_splash ; 물보라 애니메이션
        ldx #<(player_splash)
        stx z:rU
        ldx #>(player_splash)
        stx z:rU+1
        ; 8FF6 JMP script_set_body
        jmp far_s_script_set_body
