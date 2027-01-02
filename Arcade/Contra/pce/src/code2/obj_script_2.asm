; CODE2: 아케이드 코드 BDF8 - BE46 를 옮긴 것(원본: src/main/obj_script.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; X의 부분 2와 3의 스크립트를 시작한다. 입력: U = 표; 인덱스는 -$0D, 다음 +5 비트 1-2, 다음 방향 -3
script_set_upper_dir:
        ; BDF8 LDA #$0A
        lda #$0A
        ; BDFA STA IO_BANKSWITCH
        jsr setbank
        ; BDFD LDA <<-$0D,X ; 플레이어 번호 / 유형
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
        ; BDFF LSLA
        asl a
        ; BE00 LDU A,U
        tay
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        ; BE02 LDA <<5,X ; 무기 비트 1-2
        ldy #5
        lda (rX),y
        ; BE04 ANDA #$06
        and #$06
        ; BE06 LDU A,U
        tay
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        ; BE08 JMP comp_start_lower_by_dir ; 방향별, 둘째 타이머 +$14
        jmp comp_start_lower_by_dir

; 방향 없는 script_set_upper_dir
script_set_upper:
        ; BE0B LDA #$0A
        lda #$0A
        ; BE0D STA IO_BANKSWITCH
        jsr setbank
        ; BE10 LDA <<-$0D,X ; 첫째 인덱스: 플레이어 번호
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
        ; BE12 LSLA
        asl a
        ; BE13 LDU A,U
        tay
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        ; BE15 LDA <<5,X ; 둘째 인덱스: +5 비트 1-2
        ldy #5
        lda (rX),y
        ; BE17 ANDA #$06
        and #$06
        ; BE19 LDU A,U
        tay
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        ; BE1B JMP comp_start_lower
        jmp comp_start_lower

; X의 첫 부분(또는 전체)의 스크립트를 시작한다. 입력: U = 표; 인덱스는 -$0D, 다음 +5 비트 1-2
script_set_body:
        ; BE1E LDA #$0A
        lda #$0A
        ; BE20 STA IO_BANKSWITCH
        jsr setbank
        ; BE23 LDA <<-$0D,X ; 첫째 인덱스: 플레이어 번호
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
        ; BE25 LSLA
        asl a
        ; BE26 LDU A,U
        tay
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        ; BE28 LDA <<5,X ; 둘째 인덱스: +5 비트 1-2
        ldy #5
        lda (rX),y
        ; BE2A ANDA #$06
        and #$06
        ; BE2C LDU A,U
        tay
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        ; BE2E CLR <$38,X ; 넷째 부분 없음; script_set 에서 이어진다
        ldy #56
        cla
        sta (rX),y

; 물체 X에 스크립트 U(뱅크 A)를 시작한다. 스크립트: 속성, 유형 / 코드 상위, 그다음 코드와 시간의 항목들. +3, +4, -4, -6과 코드를 설정. A, B, U, Y를 파괴; 뱅크 A가 선택된 채로 남는다
script_set:
        ; BE31 LDA #$0A
        lda #$0A
        ; BE33 STA IO_BANKSWITCH
        jsr setbank
        ; BE36 JMP comp_start
        jmp comp_start

; 표 U가 방향(-3, b0-3)에 주는 스크립트를 시작한다. -3의 b4-5 를 속성에 더한다
script_set_by_dir:
        ; BE41 LDA #$0A
        lda #$0A
        ; BE43 STA IO_BANKSWITCH
        jsr setbank
        ; BE46 JMP shot_set_picture
        jmp shot_set_picture
