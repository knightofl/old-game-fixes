; CODE5: 아케이드 코드 BDDD - BDF5 를 옮긴 것(원본: src/main/obj_script.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 플레이어의 몸 스크립트: 표 U, 그다음 플레이어 번호, 상태, 무기(+5 비트 1-2). 9176 과 98E6 에서 점프해 온다
player_set_body:
        ; BDDD LDA #$0A ; 뱅크 A에 스크립트가 있다
        lda #$0A
        ; BDDF STA IO_BANKSWITCH
        jsr setbank
        ; BDE2 LDA <<-$0D,X ; 첫째 인덱스: 플레이어 번호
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
        ; BDE4 LSLA
        asl a
        ; BDE5 LDU A,U
        tay
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        ; BDE7 LDA <<-$0F,X ; 둘째 인덱스: 종류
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
        ; BDE9 LSLA
        asl a
        ; BDEA LDU A,U
        tay
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        ; BDEC LDA <<5,X ; 셋째 인덱스: +5 비트 1-2
        ldy #5
        lda (rX),y
        ; BDEE ANDA #$06
        and #$06
        ; BDF0 LDU A,U
        tay
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        ; BDF2 CLR <$38,X ; 넷째 부분 없음
        ldy #56
        cla
        sta (rX),y
        ; BDF5 JMP script_set
        jmp far_s_script_set
