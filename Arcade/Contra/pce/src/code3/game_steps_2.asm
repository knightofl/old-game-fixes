; CODE3: 아케이드 코드 b0:73AC - b0:7431 를 옮긴 것(원본: src/main/game_steps.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 게임 단계 6, 하위 단계 1의 끝(861C 에서 점프): 10 에서 0까지 센다; 플레이어가 참가하면(게임 단계가 이미 4) 화면이 끝난다.
continue_countdown_step:
        ; b0:73AC LDA <game_step
        lda a:game_step
        ; b0:73AE CMPA #$04 ; 861F 가 시작 버튼을 찾았다: 플레이 계속
        cmp #$04
        ; b0:73B0 BEQ b0_loc_73CD
        beq b0_loc_73CD
        ; b0:73B2 DEC continue_digit_timer ; 이 숫자의 남은 프레임
        dec a:continue_digit_timer
        ; b0:73B5 BNE b0_loc_73CC
        bne b0_loc_73CC
        ; b0:73B7 LDA #$40 ; 숫자당 $40 프레임
        lda #$40
        ; b0:73B9 STA continue_digit_timer
        sta a:continue_digit_timer
        ; b0:73BC DEC continue_digit
        dec a:continue_digit
        ; b0:73BF BPL countdown_draw ; 다음 숫자
        bmi *+5
        jmp countdown_draw
        ; b0:73C1 CLR <continue_count ; 0 미만: 아무도 컨티뉴하지 않음
        stz z:continue_count

; 숫자를 지우고(패턴 10 은 비어 있다) 다음 하위 단계로 간다.
continue_blank:
        ; b0:73C3 LDA #$0A ; 패턴 10: 점 없음
        lda #$0A
        ; b0:73C5 STA continue_digit
        sta a:continue_digit
        ; b0:73C8 BSR countdown_draw
        jsr countdown_draw
        ; b0:73CA INC <sub_step
        inc a:sub_step
b0_loc_73CC:
        ; b0:73CC RTS
        rts
b0_loc_73CD:
        ; b0:73CD INC <continue_count ; 이 스테이지의 컨티뉴를 센다
        inc z:continue_count
        ; b0:73CF BSR continue_blank ; 숫자 끔
        jsr continue_blank
        ; b0:73D1 LDU #soldiers ; 단어를 지운다: 기록 30 개의 상태 바이트 0
        ldx #<(soldiers)
        stx z:rU
        ldx #>(soldiers)
        stx z:rU+1
        ; b0:73D4 LDA #$1E
        lda #$1E
        ; b0:73D6 CLRB
        stz z:rB
b0_loc_73D7:
        ; b0:73D7 STB <<-$10,U
        tax
        clc
        lda z:rU
        adc #<(-16)
        sta z:rP
        lda z:rU+1
        adc #>(-16)
        sta z:rP+1
        txa
        tax
        lda z:rB
        sta (rP)
        sax
        ; b0:73D9 LEAU <$18,U
        tay
        clc
        lda z:rU
        adc #24
        sta z:rU
        bcc L94_
        inc z:rU+1
L94_:
        tya
        ; b0:73DC DECA
        dec a
        ; b0:73DD BNE b0_loc_73D7
        bne b0_loc_73D7
        ; b0:73DF LDA #$83 ; 다시 시작하는 플레이어의 상태 바이트
        lda #$83
        ; b0:73E1 LDX #p1_rec ; 점이 플레이어 기록을 썼으므로 복원
        ldx #<(p1_rec)
        stx z:rX
        ldx #>(p1_rec)
        stx z:rX+1
        ; b0:73E4 LDB <players_active
        ldx a:players_active
        stx z:rB
        ; b0:73E6 LSRB  ; 플레이어 1 활성?
        lsr z:rB
        ; b0:73E7 BCC b0_loc_73EB
        bcc b0_loc_73EB
        ; b0:73E9 BSR set_player_status
        jsr set_player_status
b0_loc_73EB:
        ; b0:73EB LSRB  ; 플레이어 2 활성?
        lsr z:rB
        ; b0:73EC BCC b0_loc_73CC
        bcc b0_loc_73CC
        ; b0:73EE LDX #p2_rec
        ldx #<(p2_rec)
        stx z:rX
        ldx #>(p2_rec)
        stx z:rX+1
set_player_status:
        ; b0:73F1 STA <<-$10,X ; 첫째 스프라이트 부분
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
        ; b0:73F3 STA <<8,X ; 둘째 부분
        ldy #8
        sta (rX),y
        ; b0:73F5 STA <$20,X ; 셋째 부분
        ldy #32
        sta (rX),y
        ; b0:73F8 RTS
        rts

; continue_digit 을 표시한다: 처음 점 24 개는 24 비트 패턴에 따라 보이거나 숨고, 마지막 6개("10"의 1 일부)는 끈다.
countdown_draw:
        ; b0:73F9 LDX #p1_rec
        ldx #<(p1_rec)
        stx z:rX
        ldx #>(p1_rec)
        stx z:rX+1
        ; b0:73FC LDU #digit_patterns
        ldx #<(digit_patterns)
        stx z:rU
        ldx #>(digit_patterns)
        stx z:rU+1
        ; b0:73FF LDA #$03 ; 숫자당 3바이트
        lda #$03
        ; b0:7401 LDB continue_digit
        ldx a:continue_digit
        stx z:rB
        ; b0:7404 MUL
        jsr mul8
        ; b0:7405 LEAU B,U
        lda z:rB
        clx
        tay
        bpl L95_
        dex
L95_:
        clc
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        ; b0:7407 LEAU <<3,U ; 항목 끝에서 거꾸로 읽는다
        tay
        clc
        lda z:rU
        adc #3
        sta z:rU
        bcc L96_
        inc z:rU+1
L96_:
        tya
        ; b0:7409 LDA #$03
        lda #$03
        ; b0:740B STA <tmp54
        sta z:tmp54
b0_loc_740D:
        ; b0:740D LDA ,-U ; 바이트당 점 8개, b0 먼저
        ldx z:rU
        bne L97_
        dec z:rU+1
L97_:
        dec z:rU
        lda (rU)
        ; b0:740F LDB #$08
        ldx #$08
        stx z:rB
        ; b0:7411 STB <tmp55
        ldx z:rB
        stx z:tmp55
b0_loc_7413:
        ; b0:7413 LDB #$81 ; 보임
        ldx #$81
        stx z:rB
        ; b0:7415 LSRA
        lsr a
        ; b0:7416 BCS b0_loc_7419 ; 비트 켜짐: 점 켬
        bcs b0_loc_7419
        ; b0:7418 CLRB
        stz z:rB
b0_loc_7419:
        ; b0:7419 STB <<-$10,X
        tax
        clc
        lda z:rX
        adc #<(-16)
        sta z:rP
        lda z:rX+1
        adc #>(-16)
        sta z:rP+1
        txa
        tax
        lda z:rB
        sta (rP)
        sax
        ; b0:741B LEAX <$18,X
        tay
        clc
        lda z:rX
        adc #24
        sta z:rX
        bcc L98_
        inc z:rX+1
L98_:
        tya
        ; b0:741E DEC <tmp55
        dec z:tmp55
        ; b0:7420 BNE b0_loc_7413
        bne b0_loc_7413
        ; b0:7422 DEC <tmp54
        dec z:tmp54
        ; b0:7424 BNE b0_loc_740D
        bne b0_loc_740D
        ; b0:7426 LDD #$0006 ; 나머지 점 6개 끔
        ldx #$06
        stx z:rB
        lda #$00
b0_loc_7429:
        ; b0:7429 STA <<-$10,X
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
        ; b0:742B LEAX <$18,X
        tay
        clc
        lda z:rX
        adc #24
        sta z:rX
        bcc L99_
        inc z:rX+1
L99_:
        tya
        ; b0:742E DECB
        dec z:rB
        ; b0:742F BNE b0_loc_7429
        bne b0_loc_7429
        ; b0:7431 RTS
        rts
