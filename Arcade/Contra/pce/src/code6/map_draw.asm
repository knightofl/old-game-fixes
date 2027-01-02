; CODE6: 아케이드 코드 C336 - C57F 를 옮긴 것(원본: src/main/map_draw.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 입력: D = 거리, script_event = 움직임(부호). 출력: Y = strip_ptr = 띠의 블록 번호 8개, 뱅크 선택됨(strip_bank),
; strip_sub = 32 픽셀 띠 안의 8픽셀 줄.
; 맵 = 거리 32 픽셀마다 워드 하나: 띠 번호. 띠 = b1:6000 의 16 바이트: 화면을 가로지르는 블록 번호(워드) 8개.
map_a_find_strip:
        ; C336 STD <tmpa4
        sta z:tmpa4
        ldx z:rB
        stx z:tmpa4+1
        ; C338 STA <saved_a
        sta z:saved_a
        ; C33A LDA <map_a_bank ; 맵 A의 뱅크
        lda z:map_a_bank
        ; C33C STA IO_BANKSWITCH
        jsr setbank
        ; C33F LDA <saved_a
        lda z:saved_a
        ; C341 LDY <map_a_ptr
        ldx z:map_a_ptr+1
        stx z:rY
        ldx z:map_a_ptr
        stx z:rY+1
map_find_strip:
        ; C344 LDD <tmpa4
        ldx z:tmpa4+1
        stx z:rB
        lda z:tmpa4
        ; C346 ANDB #$E0 ; 32 의 배수
        tax
        lda z:rB
        and #$E0
        sta z:rB
        sax
        ; C348 LSRA  ; / 16 = 거리 / 32 의 워드 인덱스
        lsr a
        ; C349 RORB
        ror z:rB
        ; C34A LSRA
        lsr a
        ; C34B RORB
        ror z:rB
        ; C34C LSRA
        lsr a
        ; C34D RORB
        ror z:rB
        ; C34E LSRA
        lsr a
        ; C34F RORB
        ror z:rB
        ; C350 LDD D,Y ; 띠 번호
        tax
        clc
        lda z:rB
        adc z:rY
        sta z:rP
        txa
        adc z:rY+1
        sta z:rP+1
        txa
        lda (rP)
        tax
        ldy #1
        lda (rP),y
        sta z:rB
        txa
        ; C352 STD <strip_no
        sta z:strip_no
        ldx z:rB
        stx z:strip_no+1
        ; C354 LDB <tmpa5 ; 하위 바이트: 띠 안의 위치
        ldx z:tmpa5
        stx z:rB
        ; C356 LDA <script_event ; 스크롤 값이 줄어드는가?
        lda z:script_event
        ; C358 BPL loc_C35B
        bpl loc_C35B
        ; C35A COMB  ; 그러면 블록에 반대쪽 끝부터 들어간다
        lda z:rB
        eor #$FF
        sta z:rB
loc_C35B:
        ; C35B ANDB #$1F
        lda z:rB
        and #$1F
        sta z:rB
        ; C35D LSRB  ; / 8: 타일 줄 0-3
        lsr z:rB
        ; C35E LSRB
        lsr z:rB
        ; C35F LSRB
        lsr z:rB
        ; C360 STB <strip_sub
        ldx z:rB
        stx z:strip_sub
        ; C362 LDD <strip_no ; A = 띠 번호의 상위 바이트
        ldx z:strip_no+1
        stx z:rB
        lda z:strip_no
        ; C364 STB <block_no_lo
        ldx z:rB
        stx z:block_no_lo
        ; C366 LDY #map_strips ; 띠 000-1FF
        ldx #<(map_strips)
        stx z:rY
        ldx #>(map_strips)
        stx z:rY+1
        ; C36A LDB #$01
        ldx #$01
        stx z:rB
        ; C36C BITA #$02
        bit #$02
        ; C36E BEQ loc_C378
        beq loc_C378
        ; C370 LDY #unused_6000 ; 띠 200 이상은 뱅크 2가 된다. 맵은 00-FF 만 쓴다
        ldx #<(unused_6000)
        stx z:rY
        ldx #>(unused_6000)
        stx z:rY+1
        ; C374 LDB #$02
        ldx #$02
        stx z:rB
        ; C376 ANDA #$01
        and #$01
loc_C378:
        ; C378 STB IO_BANKSWITCH
        jsr setbankB
        ; C37B STB <strip_bank
        ldx z:rB
        stx z:strip_bank
        ; C37D LDB <block_no_lo ; 띠 번호 * 16
        ldx z:block_no_lo
        stx z:rB
        ; C37F LSLB
        asl z:rB
        ; C380 ROLA
        rol a
        ; C381 LSLB
        asl z:rB
        ; C382 ROLA
        rol a
        ; C383 LSLB  ; D를 왼쪽으로 네 번 시프트
        asl z:rB
        ; C384 ROLA
        rol a
        ; C385 LSLB
        asl z:rB
        ; C386 ROLA
        rol a
        ; C387 LEAY D,Y
        tax
        clc
        lda z:rB
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        ; C389 STY <strip_ptr ; 블록 종류에 다시 쓴다
        ldx z:rY
        stx z:strip_ptr+1
        ldx z:rY+1
        stx z:strip_ptr
        ; C38C RTS
        rts

; 행 하나(타일 32 개)를 색과 함께 그린 뒤 그 블록 종류를 쓴다. 입력: X = strip_dest, Y = 띠. 데이터 형식은 map_draw_col_chip1 참조.
map_draw_row:
        ; C465 LDB #$08 ; 가로로 블록 8개
        bra cf_C4CB
cf_C4CB:
        ; C4CB LDB #$08 ; 둘째 단계: 종류
        ldx #$08
        stx z:rB
        ; C4CD STB <tmpa2
        ldx z:rB
        stx z:tmpa2
        ; C4CF LDY <strip_ptr
        ldx z:strip_ptr+1
        stx z:rY
        ldx z:strip_ptr
        stx z:rY+1
        ; C4D2 LDX <strip_dest
        ldx z:strip_dest+1
        stx z:rX
        ldx z:strip_dest
        stx z:rX+1
        ; C4D4 LEAX >$2400,X ; +2400: 종류 맵 4800 (칩 2: 6800 = ROM, 효과 없음)
        tax
        clc
        lda z:rX
        adc #<(-7680)
        sta z:rX
        lda z:rX+1
        adc #>(-7680)
        sta z:rX+1
        txa
loc_C4D8:
        ; C4D8 STA <saved_a
        sta z:saved_a
        ; C4DA LDA <strip_bank ; 다시 띠
        lda z:strip_bank
        ; C4DC STA IO_BANKSWITCH
        jsr setbank
        ; C4DF LDA <saved_a
        lda z:saved_a
        ; C4E1 LDD ,Y++
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        inc z:rY
        bne L456_
        inc z:rY+1
L456_:
        inc z:rY
        bne L457_
        inc z:rY+1
L457_:
        ; C4E3 STB <block_no_lo
        ldx z:rB
        stx z:block_no_lo
        ; C4E5 LDU #block_types_000 ; 블록 000-3FF
        ldx #<(block_types_000)
        stx z:rU
        ldx #>(block_types_000)
        stx z:rU+1
        ; C4E8 LDB #$08
        ldx #$08
        stx z:rB
        ; C4EA BITA #$04
        bit #$04
        ; C4EC BEQ loc_C4F5
        beq loc_C4F5
        ; C4EE LDU #block_types_400 ; 블록 400 이상
        ldx #<(block_types_400)
        stx z:rU
        ldx #>(block_types_400)
        stx z:rU+1
        ; C4F1 LDB #$09
        ldx #$09
        stx z:rB
        ; C4F3 ANDA #$03
        and #$03
loc_C4F5:
        ; C4F5 STB IO_BANKSWITCH
        jsr setbankB
        ; C4F8 LDB <block_no_lo
        ldx z:block_no_lo
        stx z:rB
        ; C4FA LSLB  ; * 8
        asl z:rB
        ; C4FB ROLA
        rol a
        ; C4FC LSLB
        asl z:rB
        ; C4FD ROLA
        rol a
        ; C4FE LSLB
        asl z:rB
        ; C4FF ROLA
        rol a
        ; C500 LEAU D,U
        tax
        clc
        lda z:rB
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        ; C502 LDB <strip_sub ; 블록의 줄, 각 2바이트
        ldx z:strip_sub
        stx z:rB
        ; C504 LSLB
        asl z:rB
        ; C505 LEAU B,U
        lda z:rB
        clx
        tay
        bpl L458_
        dex
L458_:
        clc
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        ; C507 LDB #$02 ; 2바이트 = 종류 4개
        ldx #$02
        stx z:rB
loc_C509:
        ; C509 LDA ,U
        lda (rU)
        ; C50B LSRA  ; 상위 니블 먼저
        lsr a
        ; C50C LSRA
        lsr a
        ; C50D LSRA
        lsr a
        ; C50E LSRA
        lsr a
        ; C50F STA ,X+ ; 왼쪽 타일
        sta (rX)
        inc z:rX
        bne L459_
        inc z:rX+1
L459_:
        ; C511 LDA ,U+
        lda (rU)
        inc z:rU
        bne L460_
        inc z:rU+1
L460_:
        ; C513 ANDA #$0F ; 하위 니블
        and #$0F
        ; C515 STA ,X+ ; 오른쪽 타일
        sta (rX)
        inc z:rX
        bne L461_
        inc z:rX+1
L461_:
        ; C517 DECB
        dec z:rB
        ; C518 BNE loc_C509
        bne loc_C509
        ; C51A DEC <tmpa2
        dec z:tmpa2
        ; C51C BNE loc_C4D8
        beq *+5
        jmp loc_C4D8
        ; C51E RTS
        rts

; 출력: strip_dest = 보이게 될 열의 맨 위 타일, 칩 1.
map_a_dest_col:
        ; C51F LDX #K1_TILE_A+$1F ; 스크롤 감소: 화면 앞의 한 열
        ldx #$1F
        stx z:rX
        ldx #$24
        stx z:rX+1
        ; C522 LDA <scroll_dx
        lda z:scroll_dx
        ; C524 BMI loc_C529
        bmi loc_C529
        ; C526 LDX #K1_TILE_A+$1E ; 스크롤 증가: 마지막 열 뒤
        ldx #$1E
        stx z:rX
        ldx #$24
        stx z:rX+1
loc_C529:
        ; C529 LDB <scroll_x_next
        ldx z:scroll_x_next
        stx z:rB
        ; C52B ADDB #$07 ; 타일 단위로 올림
        lda z:rB
        clc
        adc #$07
        sta z:rB
        ; C52D LSRB
        lsr z:rB
        ; C52E LSRB
        lsr z:rB
        ; C52F LSRB
        lsr z:rB
        ; C530 LEAX B,X
        lda z:rB
        clx
        tay
        bpl L462_
        dex
L462_:
        clc
        adc z:rX
        sta z:rX
        txa
        adc z:rX+1
        sta z:rX+1
        ; C532 CMPX #$2420 ; 첫 줄의 끝을 넘음: 맵은 고리 모양이다
        ldx z:rX+1
        cpx #$24
        bne L463_
        ldx z:rX
        cpx #$20
L463_:
        ; C535 BCS loc_C53A
        bcc loc_C53A
        ; C537 LEAX <-$20,X
        tay
        sec
        lda z:rX
        sbc #32
        sta z:rX
        bcs L464_
        dec z:rX+1
L464_:
        tya
loc_C53A:
        ; C53A STX <strip_dest
        ldx z:rX
        stx z:strip_dest+1
        ldx z:rX+1
        stx z:strip_dest
        ; C53C RTS
        rts

; 출력: strip_dest = 보이게 될 행의 첫 타일, 칩 1.
; 실행된 적 없음: C564 와 C588 (스크롤 증가): 종류 4인 스테이지가 없다.
map_a_dest_row:
        ; C55D LDX #K1_TILE_A+$20 ; 스크롤 감소: 줄 1(칩의 줄 0-15 는 보이지 않는다)
        ldx #$20
        stx z:rX
        ldx #$24
        stx z:rX+1
        ; C560 LDA <scroll_dy
        lda z:scroll_dy
        ; C562 BMI loc_C567
        bmi loc_C567
        ; C564 LDX #K1_TILE_A+$3C0 ; 스크롤 증가: 줄 30
        ldx #$C0
        stx z:rX
        ldx #$27
        stx z:rX+1
loc_C567:
        ; C567 LDB <scroll_y_next
        ldx z:scroll_y_next
        stx z:rB
        ; C569 ADDB #$07 ; 타일 단위로 올림
        lda z:rB
        clc
        adc #$07
        sta z:rB
        ; C56B CLRA
        cla
        ; C56C ANDB #$F8 ; 타일 줄 * 8
        tax
        lda z:rB
        and #$F8
        sta z:rB
        sax
        ; C56E LSLB  ; * 한 줄의 타일 32 개
        asl z:rB
        ; C56F ROLA
        rol a
        ; C570 LSLB
        asl z:rB
        ; C571 ROLA
        rol a
        ; C572 LEAX D,X
        tax
        clc
        lda z:rB
        adc z:rX
        sta z:rX
        txa
        adc z:rX+1
        sta z:rX+1
        txa
        ; C574 CMPX #$2800 ; 32 줄의 고리
        ldx z:rX+1
        cpx #$28
        bne L468_
        ldx z:rX
        cpx #$00
L468_:
        ; C577 BCS loc_C57D
        bcc loc_C57D
        ; C579 LEAX >-$400,X
        tay
        clc
        lda z:rX
        adc #<(-1024)
        sta z:rX
        lda z:rX+1
        adc #>(-1024)
        sta z:rX+1
        tya
loc_C57D:
        ; C57D STX <strip_dest
        ldx z:rX
        stx z:strip_dest+1
        ldx z:rX+1
        stx z:strip_dest
        ; C57F RTS
        rts
