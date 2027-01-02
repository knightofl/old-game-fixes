; CODE5: 아케이드 코드 C392 - C72C 를 옮긴 것(원본: src/main/map_draw.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 열 하나(타일 32 개)를 색과 함께 그린 뒤, 그 열의 블록 종류를 4800-4BFF 에 쓴다. 입력: X = strip_dest, Y = 띠.
; 블록 n: b3/b4/b5:6000 + n * 16 에 타일 코드 16 개(4개씩 4줄), 뱅크마다 블록 512 개. b5:64F0 + n 에 색 바이트.
; 종류: b8/b9:6000 + n * 8 에 4니블씩 4줄.
map_draw_col_chip1:
        ; C392 LDD #$2800 ; 칩 1 타일 RAM의 끝
        bra cf_C408
cf_C408:
        ; C408 LDB #$08 ; 둘째 단계: 바닥과 벽 검사용 종류
        ldx #$08
        stx z:rB
        ; C40A STB <tmpa2
        ldx z:rB
        stx z:tmpa2
        ; C40C LDY <strip_ptr ; 같은 블록 8개
        ldx z:strip_ptr+1
        stx z:rY
        ldx z:strip_ptr
        stx z:rY+1
        ; C40F LDX <strip_dest
        ldx z:strip_dest+1
        stx z:rX
        ldx z:strip_dest
        stx z:rX+1
        ; C411 LEAX >$2400,X ; +2400: 타일 RAM 2400 -> 종류 맵 4800. 칩 2는 6800, 즉 ROM이 되어 아무것도 저장되지 않는다
        tax
        clc
        lda z:rX
        adc #<(-7680)
        sta z:rX
        lda z:rX+1
        adc #>(-7680)
        sta z:rX+1
        txa
loc_C415:
        ; C415 STA <saved_a
        sta z:saved_a
        ; C417 LDA <strip_bank ; 다시 띠
        lda z:strip_bank
        ; C419 STA IO_BANKSWITCH
        jsr setbank
        ; C41C LDA <saved_a
        lda z:saved_a
        ; C41E LDD ,Y++
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        inc z:rY
        bne L445_
        inc z:rY+1
L445_:
        inc z:rY
        bne L446_
        inc z:rY+1
L446_:
        ; C420 STB <block_no_lo
        ldx z:rB
        stx z:block_no_lo
        ; C422 LDU #block_types_000 ; 블록 000-3FF
        ldx #<(block_types_000)
        stx z:rU
        ldx #>(block_types_000)
        stx z:rU+1
        ; C425 LDB #$08
        ldx #$08
        stx z:rB
        ; C427 BITA #$04
        bit #$04
        ; C429 BEQ loc_C432
        beq loc_C432
        ; C42B LDU #block_types_400 ; 블록 400 이상
        ldx #<(block_types_400)
        stx z:rU
        ldx #>(block_types_400)
        stx z:rU+1
        ; C42E LDB #$09
        ldx #$09
        stx z:rB
        ; C430 ANDA #$03
        and #$03
loc_C432:
        ; C432 STB IO_BANKSWITCH
        jsr setbankB
        ; C435 LDB <block_no_lo
        ldx z:block_no_lo
        stx z:rB
        ; C437 LSLB  ; * 8
        asl z:rB
        ; C438 ROLA
        rol a
        ; C439 LSLB
        asl z:rB
        ; C43A ROLA
        rol a
        ; C43B LSLB
        asl z:rB
        ; C43C ROLA
        rol a
        ; C43D LEAU D,U
        tax
        clc
        lda z:rB
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        ; C43F CLRA
        cla
        ; C440 LDB <strip_sub ; 열 0-3
        ldx z:strip_sub
        stx z:rB
        ; C442 LSRB  ; 한 바이트에 종류 둘: 홀수 열 = 하위 니블
        lsr z:rB
        ; C443 BCC loc_C446
        bcc loc_C446
        ; C445 INCA
        inc a
loc_C446:
        ; C446 STA <tmpa0
        sta z:tmpa0
        ; C448 LEAU B,U
        lda z:rB
        clx
        tay
        bpl L447_
        dex
L447_:
        clc
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        ; C44A LDB #$04
        ldx #$04
        stx z:rB
loc_C44C:
        ; C44C LDA ,U++ ; 줄마다 2바이트
        lda (rU)
        inc z:rU
        bne L448_
        inc z:rU+1
L448_:
        inc z:rU
        bne L449_
        inc z:rU+1
L449_:
        ; C44E TST <tmpa0
        ldx z:tmpa0
        ; C450 BNE loc_C456
        bne loc_C456
        ; C452 LSRA  ; 짝수 열: 상위 니블
        lsr a
        ; C453 LSRA
        lsr a
        ; C454 LSRA
        lsr a
        ; C455 LSRA
        lsr a
loc_C456:
        ; C456 ANDA #$0F ; 종류 0-15, 실제로는 0-3과 5-7이 나온다
        and #$0F
        ; C458 STA ,X
        sta (rX)
        ; C45A LEAX <$20,X ; 종류 맵의 다음 줄
        tay
        clc
        lda z:rX
        adc #32
        sta z:rX
        bcc L450_
        inc z:rX+1
L450_:
        tya
        ; C45D DECB
        dec z:rB
        ; C45E BNE loc_C44C
        bne loc_C44C
        ; C460 DEC <tmpa2
        dec z:tmpa2
        ; C462 BNE loc_C415
        beq *+5
        jmp loc_C415
        ; C464 RTS
        rts

; 정지 스테이지: 맵 A를 칩 2로, 그 종류를 4800 으로.
still_draw_map_a:
        ; C628 BSR still_draw_map_a_tiles ; 타일과 색
        jsr still_draw_map_a_tiles
        ; C62A JMP still_draw_types ; 종류
        bra still_draw_types

; 맵 A(8 x 8 블록)의 종류를 종류 맵 4800 에 쓴다.
still_draw_types:
        ; C6C4 LDY <map_a_ptr
        ldx z:map_a_ptr+1
        stx z:rY
        ldx z:map_a_ptr
        stx z:rY+1
        ; C6C7 LDX #K2_WORK
        ldx #<(K2_WORK)
        stx z:rX
        ldx #>(K2_WORK)
        stx z:rX+1
        ; C6CA LDB #$08 ; 블록 8개짜리 열 8개
        ldx #$08
        stx z:rB
        ; C6CC STB <tmpa3
        ldx z:rB
        stx z:tmpa3
loc_C6CE:
        ; C6CE LDB #$08
        ldx #$08
        stx z:rB
        ; C6D0 STB <tmpa2
        ldx z:rB
        stx z:tmpa2
loc_C6D2:
        ; C6D2 STA <saved_a
        sta z:saved_a
        ; C6D4 LDA <map_src_bank ; 다시 맵 A
        lda z:map_src_bank
        ; C6D6 STA IO_BANKSWITCH
        jsr setbank
        ; C6D9 LDA <saved_a
        lda z:saved_a
        ; C6DB LDD ,Y++
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        inc z:rY
        bne L473_
        inc z:rY+1
L473_:
        inc z:rY
        bne L474_
        inc z:rY+1
L474_:
        ; C6DD STB <block_no_lo
        ldx z:rB
        stx z:block_no_lo
        ; C6DF LDU #block_types_000 ; 블록 000-3FF
        ldx #<(block_types_000)
        stx z:rU
        ldx #>(block_types_000)
        stx z:rU+1
        ; C6E2 LDB #$08
        ldx #$08
        stx z:rB
        ; C6E4 BITA #$04
        bit #$04
        ; C6E6 BEQ loc_C6EF
        beq loc_C6EF
        ; C6E8 LDU #block_types_400 ; 블록 400 이상
        ldx #<(block_types_400)
        stx z:rU
        ldx #>(block_types_400)
        stx z:rU+1
        ; C6EB LDB #$09
        ldx #$09
        stx z:rB
        ; C6ED ANDA #$03
        and #$03
loc_C6EF:
        ; C6EF STB IO_BANKSWITCH
        jsr setbankB
        ; C6F2 LDB <block_no_lo ; * 8
        ldx z:block_no_lo
        stx z:rB
        ; C6F4 LSLB
        asl z:rB
        ; C6F5 ROLA
        rol a
        ; C6F6 LSLB
        asl z:rB
        ; C6F7 ROLA
        rol a
        ; C6F8 LSLB
        asl z:rB
        ; C6F9 ROLA
        rol a
        ; C6FA LEAU D,U
        tax
        clc
        lda z:rB
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        ; C6FC LDB #$04 ; 4줄, 각 2바이트
        ldx #$04
        stx z:rB
loc_C6FE:
        ; C6FE LDA ,U ; 상위 니블 = 왼쪽 타일
        lda (rU)
        ; C700 LSRA
        lsr a
        ; C701 LSRA
        lsr a
        ; C702 LSRA
        lsr a
        ; C703 LSRA
        lsr a
        ; C704 STA ,X
        sta (rX)
        ; C706 LDA ,U+
        lda (rU)
        inc z:rU
        bne L475_
        inc z:rU+1
L475_:
        ; C708 ANDA #$0F ; 하위 니블
        and #$0F
        ; C70A STA <<1,X
        ldy #1
        sta (rX),y
        ; C70C LDA ,U ; 둘째 바이트: 타일 3과 4
        lda (rU)
        ; C70E LSRA
        lsr a
        ; C70F LSRA
        lsr a
        ; C710 LSRA
        lsr a
        ; C711 LSRA
        lsr a
        ; C712 STA <<2,X
        ldy #2
        sta (rX),y
        ; C714 LDA ,U+
        lda (rU)
        inc z:rU
        bne L476_
        inc z:rU+1
L476_:
        ; C716 ANDA #$0F ; 하위 니블
        and #$0F
        ; C718 STA <<3,X
        ldy #3
        sta (rX),y
        ; C71A LEAX <$20,X
        tay
        clc
        lda z:rX
        adc #32
        sta z:rX
        bcc L477_
        inc z:rX+1
L477_:
        tya
        ; C71D DECB  ; 블록의 다음 줄
        dec z:rB
        ; C71E BNE loc_C6FE
        bne loc_C6FE
        ; C720 DEC <tmpa2
        dec z:tmpa2
        ; C722 BNE loc_C6D2
        beq *+5
        jmp loc_C6D2
        ; C724 LEAX >-$3FC,X ; 다음 블록 열
        tay
        clc
        lda z:rX
        adc #<(-1020)
        sta z:rX
        lda z:rX+1
        adc #>(-1020)
        sta z:rX+1
        tya
        ; C728 DEC <tmpa3
        dec z:tmpa3
        ; C72A BNE loc_C6CE
        beq *+5
        jmp loc_C6CE
        ; C72C RTS
        rts
