; CODE6: 아케이드 코드 b0:6F36 - b0:6F72 를 옮긴 것(원본: src/main/start_and_lives.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 플레이어 기록의 처음 세 부분을 견본으로 채우고 스테이지 종류에 맞는 시작 위치를 설정한다.
; 입력: X = 기록 시작($1200 또는 $12C0), +3에 플레이어 번호
player_record_init:
        ; b0:6F36 PSHS X
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ; b0:6F38 LDB #$48 ; $18 바이트짜리 3부분
        ldx #$48
        stx z:rB
        ; b0:6F3A LDU #player_template_table
        ldx #<(player_template_table)
        stx z:rU
        ldx #>(player_template_table)
        stx z:rU+1
        ; b0:6F3D LDA <<3,X ; 플레이어 번호
        ldy #3
        lda (rX),y
        ; b0:6F3F LSLA
        asl a
        ; b0:6F40 LDU A,U ; 이 플레이어의 견본
        tay
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
b0_loc_6F42:
        ; b0:6F42 LDA ,U+ ; 복사
        lda (rU)
        inc z:rU
        bne L75_
        inc z:rU+1
L75_:
        ; b0:6F44 STA ,X+
        sta (rX)
        inc z:rX
        bne L76_
        inc z:rX+1
L76_:
        ; b0:6F46 DECB
        dec z:rB
        ; b0:6F47 BNE b0_loc_6F42
        bne b0_loc_6F42
        ; b0:6F49 PULS X
        plx
        stx z:rX+1
        plx
        stx z:rX
        ; b0:6F4B LDU #start_pos_table ; 시작 위치, 스테이지 종류별 x와 y
        ldx #<(start_pos_table)
        stx z:rU
        ldx #>(start_pos_table)
        stx z:rU+1
        ; b0:6F4E LDA <<3,X ; 플레이어 번호, 이제 견본에서 온 것
        ldy #3
        lda (rX),y
        ; b0:6F50 LSLA
        asl a
        ; b0:6F51 LDU A,U
        tay
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        ; b0:6F53 LDA <stage_type ; 스테이지 종류
        lda z:stage_type
        ; b0:6F55 LSLA
        asl a
        ; b0:6F56 LDD A,U ; A = x, B = y
        tay
        lda (rU),y
        tax
        iny
        lda (rU),y
        sta z:rB
        txa
        ; b0:6F58 STA <<4,X ; 부분 1: x
        ldy #4
        sta (rX),y
        ; b0:6F5A STA <$16,X ; 가운데의 +6, +7 워드도 x, y를 보관한다
        ldy #22
        sta (rX),y
        ; b0:6F5D STA <$34,X ; 부분 3: x
        ldy #52
        sta (rX),y
        ; b0:6F60 ADDA #$10 ; 16픽셀
        clc
        adc #$10
        ; b0:6F62 STA <$1C,X ; 부분 2: x + 16
        ldy #28
        sta (rX),y
        ; b0:6F65 STB <<6,X ; 부분 1: y
        lda z:rB
        ldy #6
        sta (rX),y
        ; b0:6F67 STB <$17,X ; 가운데 +7: y
        lda z:rB
        ldy #23
        sta (rX),y
        ; b0:6F6A SUBB #$10 ; 16픽셀
        lda z:rB
        sec
        sbc #$10
        sta z:rB
        ; b0:6F6C STB <$1E,X ; 부분 2: y - 16
        lda z:rB
        ldy #30
        sta (rX),y
        ; b0:6F6F STB <$36,X ; 부분 3: y - 16
        lda z:rB
        ldy #54
        sta (rX),y
        ; b0:6F72 RTS
        rts
