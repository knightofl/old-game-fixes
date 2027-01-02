; CODE1: 아케이드 코드 CA00 - CA62 를 옮긴 것(원본: src/main/color_anim.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 매 프레임: 팔레트 애니메이션 채널 64 개를 모두 진행한다. 먼저 칩 1의 32 개, 이어서 칩 2의 32 개.
color_anim_step:
        ; CA00 STA <saved_a
        sta z:saved_a
        ; CA02 LDA #$0B
        lda #$0B
        ; CA04 STA IO_BANKSWITCH
        jsr setbank
        ; CA07 LDA <saved_a
        lda z:saved_a
        ; CA09 CLR <script_event ; 끝난 스크립트의 플래그를 모은다
        stz z:script_event
        ; CA0B CLR <tmpa3 ; 칩 0 또는 1
        stz z:tmpa3
        ; CA0D LDX #color_anim_tab ; color_anim_tab
        ldx #<(color_anim_tab)
        stx z:rX
        ldx #>(color_anim_tab)
        stx z:rX+1
loc_CA10:
        ; CA10 LDU #ctrl6_shadow_ptrs ; 제어 레지스터 6 섀도의 주소
        ldx #<(ctrl6_shadow_ptrs)
        stx z:rU
        ldx #>(ctrl6_shadow_ptrs)
        stx z:rU+1
        ; CA13 LDB <tmpa3
        ldx z:tmpa3
        stx z:rB
        ; CA15 LSLB
        asl z:rB
        ; CA16 LDB [B,U]
        tax
        ldy z:rB
        lda (rU),y
        sta z:rP+1
        iny
        lda (rU),y
        sta z:rP
        txa
        lda (rP)
        sta z:rB
        ; CA18 ANDB #$30 ; 사용 중인 팔레트 뱅크
        lda z:rB
        and #$30
        sta z:rB
        ; CA1A LSRB
        lsr z:rB
        ; CA1B LSRB
        lsr z:rB
        ; CA1C LSRB
        lsr z:rB
        ; CA1D LDY #color_anim_palettes
        ldx #<(color_anim_palettes)
        stx z:rY
        ldx #>(color_anim_palettes)
        stx z:rY+1
        ; CA21 LDY B,Y ; 그 칩의 팔레트 RAM
        ldy z:rB
        lda (rY),y
        sta z:rT
        iny
        lda (rY),y
        sta z:rY
        lda z:rT
        sta z:rY+1
        ; CA24 LDB #$20 ; 뱅크마다 32 색
        ldx #$20
        stx z:rB
        ; CA26 STB <tmpa2
        ldx z:rB
        stx z:tmpa2
loc_CA28:
        ; CA28 LDA ,X ; 남은 프레임
        lda (rX)
        ; CA2A BEQ loc_CA52 ; 0 = 채널 꺼짐
        bne *+5
        jmp loc_CA52
        ; CA2C DEC ,X
        lda (rX)
        dec a
        sta (rX)
        ; CA2E BNE loc_CA52 ; 색 그대로
        bne loc_CA52
        ; CA30 LDU <<1,X ; 스크립트 포인터
        ldy #1
        lda (rX),y
        sta z:rU+1
        iny
        lda (rX),y
        sta z:rU
        ; CA32 LDA ,U ; 다음 색의 프레임 수
        lda (rU)
        ; CA34 BNE loc_CA44 ; 스크립트의 끝이 아님
        bne loc_CA44
        ; CA36 LDB <<1,U ; 끝 기록: 플래그 바이트
        ldy #1
        lda (rU),y
        sta z:rB
        ; CA38 BEQ loc_CA3E
        beq loc_CA3E
        ; CA3A ADDB <script_event ; 보고한다. 실행된 적 없음: 모든 스테이지 스크립트의 플래그가 0이다
        lda z:rB
        clc
        adc z:script_event
        sta z:rB
        ; CA3C STB <script_event
        ldx z:rB
        stx z:script_event
loc_CA3E:
        ; CA3E LDU <<2,U ; 이어서 진행할 항목의 포인터, 보통 첫 항목
        ldy #2
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        ; CA40 LDA ,U
        lda (rU)
        ; CA42 BEQ loc_CA4E ; 또 0: 채널이 멈춘다
        beq loc_CA4E
loc_CA44:
        ; CA44 LDB <<2,U ; 팔레트 RAM은 하위 바이트 먼저
        tax
        ldy #2
        lda (rU),y
        sta z:rB
        sax
        ; CA46 STB ,Y
        tax
        lda z:rB
        sta (rY)
        sax
        ; CA48 LDB <<1,U
        tax
        ldy #1
        lda (rU),y
        sta z:rB
        sax
        ; CA4A STB <<1,Y
        tax
        lda z:rB
        ldy #1
        sta (rY),y
        sax
        ; CA4C LEAU <<3,U ; 다음 항목
        tay
        clc
        lda z:rU
        adc #3
        sta z:rU
        bcc L507_
        inc z:rU+1
L507_:
        tya
loc_CA4E:
        ; CA4E STA ,X ; 새 프레임 수
        sta (rX)
        ; CA50 STU <<1,X
        lda z:rU+1
        ldy #1
        sta (rX),y
        lda z:rU
        iny
        sta (rX),y
loc_CA52:
        ; CA52 LEAX <<3,X ; 다음 채널, 다음 색
        tay
        clc
        lda z:rX
        adc #3
        sta z:rX
        bcc L508_
        inc z:rX+1
L508_:
        tya
        ; CA54 LEAY <<2,Y
        inc z:rY
        bne L509_
        inc z:rY+1
L509_:
        inc z:rY
        bne L510_
        inc z:rY+1
L510_:
        ; CA56 DEC <tmpa2
        dec z:tmpa2
        ; CA58 BNE loc_CA28
        beq *+5
        jmp loc_CA28
        ; CA5A INC <tmpa3 ; 둘째 칩
        inc z:tmpa3
        ; CA5C LDB <tmpa3
        ldx z:tmpa3
        stx z:rB
        ; CA5E CMPB #$02
        ldx z:rB
        cpx #$02
        ; CA60 BNE loc_CA10
        beq *+5
        jmp loc_CA10
        ; CA62 RTS
        rts
