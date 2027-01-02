; CODE2: 아케이드 코드 C5A5 - C5F8 를 옮긴 것(원본: src/main/map_draw.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 한 점의 맵 종류를 읽는다. 입력: A = y, B = x (칩 좌표, 스프라이트 시스템의 오프셋 +$10 과 +$20 은 호출한 쪽이 더해 둔다).
; 출력: A = 종류, 플래그 설정됨, U = 종류 맵 4800 안의 주소. 0 = 빈 곳, 1과 6 = A1DB, A8EB, BB0B 의 물체에게 바닥, 3은 D6AA, ECD3 에서 통과할 수 있다.
; B, U, Y가 바뀐다.
map_type_at:
        ; C5A5 LDU #K2_WORK ; 바닥이 있는 층의 종류 맵
        ldx #<(K2_WORK)
        stx z:rU
        ldx #>(K2_WORK)
        stx z:rU+1

; 임의의 층에 대해 같은 일을 한다. 입력: U = 32 x 32 맵(타일 또는 종류)의 시작. 출력: U = 칸의 주소, A = 그 값.
map_cell_at:
        ; C5A8 STD <tmpa4
        sta z:tmpa4
        ldx z:rB
        stx z:tmpa4+1
        ; C5AA LDY #map_cell_table
        ldx #<(map_cell_table)
        stx z:rY
        ldx #>(map_cell_table)
        stx z:rY+1
        ; C5AE LDB <stage_type
        ldx z:stage_type
        stx z:rB
        ; C5B0 LSLB
        asl z:rB
        ; C5B1 JMP [B,Y] ; 표 F2DD, 스테이지 종류별
        ldx z:rB
        jmp (T_C5B1,x)

; 종류 0: 스크롤 없음.
map_cell_still:
        ; C5B3 CLRA
        cla
        ; C5B4 LDB <tmpa4
        ldx z:tmpa4
        stx z:rB
        ; C5B6 ANDB #$F8 ; 타일 줄 * 8
        tax
        lda z:rB
        and #$F8
        sta z:rB
        sax
        ; C5B8 LSLB  ; * 4 = 줄 * 32
        asl z:rB
        ; C5B9 ROLA
        rol a
        ; C5BA LSLB
        asl z:rB
        ; C5BB ROLA
        rol a
        ; C5BC LEAU D,U
        tax
        clc
        lda z:rB
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        ; C5BE LDB <tmpa5
        ldx z:tmpa5
        stx z:rB
        ; C5C0 LSRB  ; / 8 = 열
        lsr z:rB
        ; C5C1 LSRB
        lsr z:rB
        ; C5C2 LSRB
        lsr z:rB
        ; C5C3 LEAU B,U
        lda z:rB
        clx
        tay
        bpl L470_
        dex
L470_:
        clc
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        ; C5C5 LDA ,U ; 값과 플래그
        lda (rU)
        ; C5C7 RTS
        rts

; 종류 1과 2: x 스크롤을 더하고 256 에서 되돌아간다.
map_cell_scroll_x:
        ; C5C8 CLRA
        cla
        ; C5C9 LDB <tmpa4
        ldx z:tmpa4
        stx z:rB
        ; C5CB ANDB #$F8
        tax
        lda z:rB
        and #$F8
        sta z:rB
        sax
        ; C5CD LSLB  ; 줄 * 32
        asl z:rB
        ; C5CE ROLA
        rol a
        ; C5CF LSLB
        asl z:rB
        ; C5D0 ROLA
        rol a
        ; C5D1 LEAU D,U
        tax
        clc
        lda z:rB
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        ; C5D3 LDB <scroll_x_next ; 32 열 고리 안의 위치
        ldx z:scroll_x_next
        stx z:rB
        ; C5D5 ADDB <tmpa5
        lda z:rB
        clc
        adc z:tmpa5
        sta z:rB
        ; C5D7 LSRB
        lsr z:rB
        ; C5D8 LSRB
        lsr z:rB
        ; C5D9 LSRB
        lsr z:rB
        ; C5DA LEAU B,U
        lda z:rB
        clx
        tay
        bpl L471_
        dex
L471_:
        clc
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        ; C5DC LDA ,U
        lda (rU)
        ; C5DE RTS
        rts

; 종류 3과 4: y 스크롤을 더한다.
map_cell_scroll_y:
        ; C5DF CLRA
        cla
        ; C5E0 LDB <scroll_y_next ; 32 줄 고리 안의 위치
        ldx z:scroll_y_next
        stx z:rB
        ; C5E2 ADDB <tmpa4
        tax
        lda z:rB
        clc
        adc z:tmpa4
        sta z:rB
        sax
        ; C5E4 ANDB #$F8
        tax
        lda z:rB
        and #$F8
        sta z:rB
        sax
        ; C5E6 LSLB  ; 줄 * 32
        asl z:rB
        ; C5E7 ROLA
        rol a
        ; C5E8 LSLB
        asl z:rB
        ; C5E9 ROLA
        rol a
        ; C5EA ANDA #$03 ; $400 안에서 되돌아간다
        and #$03
        ; C5EC LEAU D,U
        tax
        clc
        lda z:rB
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        ; C5EE LDB <tmpa5
        ldx z:tmpa5
        stx z:rB
        ; C5F0 LSRB
        lsr z:rB
        ; C5F1 LSRB
        lsr z:rB
        ; C5F2 LSRB
        lsr z:rB
        ; C5F3 LEAU B,U
        lda z:rB
        clx
        tay
        bpl L472_
        dex
L472_:
        clc
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        ; C5F5 LDA ,U
        lda (rU)
        ; C5F7 RTS
        rts

; 종류 5(미로): 검사 없음. A는 여전히 y 좌표이므로 결과는 종류가 아니다.
; 실행된 적 없음: 기지에서는 아무것도 맵을 검사하지 않는다.
map_cell_none:
        ; C5F8 RTS
        rts
