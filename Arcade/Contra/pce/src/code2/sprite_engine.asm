; CODE2: 아케이드 코드 bA:72CA - bA:768B 를 옮긴 것(원본: src/main/sprite_engine.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 합성 스프라이트 스크립트. 물체는 스프라이트 1-4개이며 $18 바이트 간격이다(부분 0은 X, 1은 X+$18, 2는 +$30, 3은 +$48).
; 스크립트: 속성 바이트, 종류(b4-7)와 스프라이트 코드 비트 8-11(b0-3)이 든 바이트, 그다음 프레임들 = 부분마다 코드 하나 + 지속 시간.
; 지속 시간의 b7은 마지막 프레임 표시이며, 이 스크립트나 다른 스크립트의 다음 프레임을 가리키는 포인터가 뒤따른다.
; 종류: 0 2 5 F 부분 0-2 세 개 / 3 4 6 7 E 부분 1-3 세 개(하반신) / 8 9 A 부분 네 개 / 1 B C D 부분 하나.
; 물체 X에 스크립트 U를 시작한다. 출력: 코드, 속성, 타이머, 부분 위치가 설정됨.
comp_start:
        ; bA:72CA LEAU <<2,U ; 머리를 건너 첫 프레임으로
        inc z:rU
        bne L201_
        inc z:rU+1
L201_:
        inc z:rU
        bne L202_
        inc z:rU+1
L202_:

; 같은 일, U가 이미 첫 프레임을 가리킴
comp_start_frame:
        ; bA:72CC STU <<-6,X ; 물체의 스크립트 위치
        tax
        clc
        lda z:rX
        adc #<(-6)
        sta z:rP
        lda z:rX+1
        adc #>(-6)
        sta z:rP+1
        txa
        lda z:rU+1
        sta (rP)
        lda z:rU
        ldy #1
        sta (rP),y
        ; bA:72CE LDA <<-1,U ; 프레임 앞 머리 바이트의 종류
        tax
        clc
        lda z:rU
        adc #<(-1)
        sta z:rP
        lda z:rU+1
        adc #>(-1)
        sta z:rP+1
        txa
        lda (rP)
        ; bA:72D0 LSRA
        lsr a
        ; bA:72D1 LSRA
        lsr a
        ; bA:72D2 LSRA
        lsr a
        ; bA:72D3 LSRA
        lsr a
        ; bA:72D4 STA <<4,X ; 애니메이션과 배치를 위해 보관
        ldy #4
        sta (rX),y
        ; bA:72D6 LSLA  ; 종류의 두 배
        asl a
        ; bA:72D7 LDY #comp_load_table
        ldx #<(comp_load_table)
        stx z:rY
        ldx #>(comp_load_table)
        stx z:rY+1
        ; bA:72DB JSR [A,Y] ; 프레임 1을 불러온다
        tax
        jsr JT_bA_72DB
        ; bA:72DD JMP comp_place ; 부분을 배치
        jmp comp_place

; 방향에 따라 하반신을 시작한다. 입력: U = 스크립트 포인터 표, 인덱스 = -3(b7은 빠짐).
comp_start_lower_by_dir:
        ; bA:72E0 LDB <<-3,X
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        lda (rP)
        sta z:rB
        ; bA:72E2 LSLB  ; 포인터당 두 바이트, b7은 사라짐
        asl z:rB
        ; bA:72E3 LDU B,U
        ldy z:rB
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1

; 하반신(부분 1-3)에 스크립트 U를 시작한다: 전용 위치 +$12, 타이머 +$14, 종류 +$1C
comp_start_lower:
        ; bA:72E5 LEAU <<2,U ; 첫 프레임으로
        inc z:rU
        bne L203_
        inc z:rU+1
L203_:
        inc z:rU
        bne L204_
        inc z:rU+1
L204_:
comp_start_lower_frame:
        ; bA:72E7 STU <$12,X ; 둘째 스크립트 위치
        lda z:rU+1
        ldy #18
        sta (rX),y
        lda z:rU
        iny
        sta (rX),y
        ; bA:72EA LDA <<-1,U ; 하반신의 종류
        tax
        clc
        lda z:rU
        adc #<(-1)
        sta z:rP
        lda z:rU+1
        adc #>(-1)
        sta z:rP+1
        txa
        lda (rP)
        ; bA:72EC LSRA
        lsr a
        ; bA:72ED LSRA
        lsr a
        ; bA:72EE LSRA
        lsr a
        ; bA:72EF LSRA
        lsr a
        ; bA:72F0 STA <$1C,X ; +$1C 에 보관
        ldy #28
        sta (rX),y
        ; bA:72F3 LSLA
        asl a
        ; bA:72F4 LDY #comp_load_table
        ldx #<(comp_load_table)
        stx z:rY
        ldx #>(comp_load_table)
        stx z:rY+1
        ; bA:72F8 JSR [A,Y] ; 프레임 1을 불러온다
        tax
        jsr JT_bA_72F8
        ; bA:72FA JMP comp_place ; 부분을 배치
        jmp comp_place

; 종류 0, 2, 5, F: 부분 0-2. 입력: U = 첫 프레임.
comp_load_parts012:
        ; bA:731D LDA <<-2,U
        tax
        clc
        lda z:rU
        adc #<(-2)
        sta z:rP
        lda z:rU+1
        adc #>(-2)
        sta z:rP+1
        txa
        lda (rP)
        ; bA:731F ANDA #$F1 ; 부분 1과 2는 16 x 16: 크기 비트를 지움
        and #$F1
        ; bA:7321 LSR <$1B,X ; b0 = 좌표의 비트 8, 남겨야 함
        ldy #27
        tax
        lda (rX),y
        lsr a
        sta (rX),y
        sax
        ; bA:7324 BCC bA_loc_7327
        bcc bA_loc_7327
        ; bA:7326 INCA  ; 되돌려 넣는다
        inc a
bA_loc_7327:
        ; bA:7327 STA <$1B,X
        ldy #27
        sta (rX),y
        ; bA:732A STA <$33,X ; 부분 2도 같은 바이트
        ldy #51
        sta (rX),y
        ; bA:732D LDA <<3,U ; 지속 시간, 여기서는 b7 포함: 마지막으로 표시된 첫 프레임은 128 프레임 더 남음
        ldy #3
        lda (rU),y
        ; bA:732F STA <<-4,X
        tax
        clc
        lda z:rX
        adc #<(-4)
        sta z:rP
        lda z:rX+1
        adc #>(-4)
        sta z:rP+1
        txa
        sta (rP)
        ; bA:7331 LDA <<-2,U ; 부분 0은 머리에 적힌 크기를 유지
        tax
        clc
        lda z:rU
        adc #<(-2)
        sta z:rP
        lda z:rU+1
        adc #>(-2)
        sta z:rP+1
        txa
        lda (rP)
        ; bA:7333 LSR <<3,X ; 여기서도 b0을 지킴
        ldy #3
        tax
        lda (rX),y
        lsr a
        sta (rX),y
        sax
        ; bA:7335 BCC bA_loc_7338
        bcc bA_loc_7338
        ; bA:7337 INCA
        inc a
bA_loc_7338:
        ; bA:7338 STA <<3,X
        ldy #3
        sta (rX),y

; 프레임 U에서 부분 0-2의 코드
comp_put_codes012:
        ; bA:733A LDA ,U ; 부분 0의 코드
        lda (rU)
        ; bA:733C LDB <<-1,U ; 상위 코드 비트, 모든 부분 공통
        tax
        clc
        lda z:rU
        adc #<(-1)
        sta z:rP
        lda z:rU+1
        adc #>(-1)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sta z:rB
        sax
        ; bA:733E ANDB #$0F
        tax
        lda z:rB
        and #$0F
        sta z:rB
        sax
        ; bA:7340 STD <<-8,X
        tax
        clc
        lda z:rX
        adc #<(-8)
        sta z:rP
        lda z:rX+1
        adc #>(-8)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
        ; bA:7342 LDA <<1,U ; 부분 1
        ldy #1
        lda (rU),y
        ; bA:7344 STD <$10,X
        ldy #16
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; bA:7347 LDA <<2,U ; 부분 2
        ldy #2
        lda (rU),y
        ; bA:7349 STD <$28,X
        ldy #40
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; bA:734C RTS
        rts

; 종류 3, 4, 6, 7, E: 부분 1-3, 따로 노는 부분 0 아래의 하반신
comp_load_parts123:
        ; bA:734D LDA #$80 ; 부분 3 표시
        lda #$80
        ; bA:734F STA <$38,X
        ldy #56
        sta (rX),y
        ; bA:7352 LDA <<-2,U
        tax
        clc
        lda z:rU
        adc #<(-2)
        sta z:rP
        lda z:rU+1
        adc #>(-2)
        sta z:rP+1
        txa
        lda (rP)
        ; bA:7354 ANDA #$F1 ; 셋 다 16 x 16
        and #$F1
        ; bA:7356 STA <$1B,X
        ldy #27
        sta (rX),y
        ; bA:7359 STA <$33,X
        ldy #51
        sta (rX),y
        ; bA:735C STA <$4B,X
        ldy #75
        sta (rX),y
        ; bA:735F LDA <<3,U ; 지속 시간을 둘째 타이머로
        ldy #3
        lda (rU),y
        ; bA:7361 STA <$14,X
        ldy #20
        sta (rX),y
        ; bA:7364 LDA ,U ; 부분 1의 코드
        lda (rU)
        ; bA:7366 LDB <<-1,U ; 상위 코드 비트
        tax
        clc
        lda z:rU
        adc #<(-1)
        sta z:rP
        lda z:rU+1
        adc #>(-1)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sta z:rB
        sax
        ; bA:7368 ANDB #$0F
        tax
        lda z:rB
        and #$0F
        sta z:rB
        sax
        ; bA:736A STD <$10,X
        ldy #16
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; bA:736D LDA <<1,U ; 부분 2
        ldy #1
        lda (rU),y
        ; bA:736F STD <$28,X
        ldy #40
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; bA:7372 LDA <<2,U ; 부분 3
        ldy #2
        lda (rU),y
        ; bA:7374 STD <$40,X
        ldy #64
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; bA:7377 RTS
        rts

; 종류 8, 9, A: 네 부분 모두
comp_load_parts0123:
        ; bA:7378 LDA #$80 ; 부분 3 표시
        lda #$80
        ; bA:737A STA <$38,X
        ldy #56
        sta (rX),y
        ; bA:737D LDA <<-2,U
        tax
        clc
        lda z:rU
        adc #<(-2)
        sta z:rP
        lda z:rU+1
        adc #>(-2)
        sta z:rP+1
        txa
        lda (rP)
        ; bA:737F STA <<3,X ; 부분 0은 머리에 적힌 크기
        ldy #3
        sta (rX),y
        ; bA:7381 ANDA #$F1 ; 부분 1-3은 16 x 16
        and #$F1
        ; bA:7383 STA <$1B,X
        ldy #27
        sta (rX),y
        ; bA:7386 STA <$33,X
        ldy #51
        sta (rX),y
        ; bA:7389 STA <$4B,X
        ldy #75
        sta (rX),y
        ; bA:738C LDA <<4,U ; 코드 네 개 뒤의 지속 시간
        ldy #4
        lda (rU),y
        ; bA:738E STA <<-4,X
        tax
        clc
        lda z:rX
        adc #<(-4)
        sta z:rP
        lda z:rX+1
        adc #>(-4)
        sta z:rP+1
        txa
        sta (rP)
        ; bA:7390 BSR comp_put_codes012 ; 부분 0-2의 코드
        jsr comp_put_codes012
        ; bA:7392 LDA <<3,U ; 그리고 부분 3
        ldy #3
        lda (rU),y
        ; bA:7394 STD <$40,X
        ldy #64
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; bA:7397 RTS
        rts

; 종류 1, B, C, D: 스프라이트 하나
comp_load_part0:
        ; bA:7398 LDA <<1,U ; 코드 하나 뒤의 지속 시간
        ldy #1
        lda (rU),y
        ; bA:739A STA <<-4,X
        tax
        clc
        lda z:rX
        adc #<(-4)
        sta z:rP
        lda z:rX+1
        adc #>(-4)
        sta z:rP+1
        txa
        sta (rP)
        ; bA:739C LDA <<-2,U ; 크기가 든 속성
        tax
        clc
        lda z:rU
        adc #<(-2)
        sta z:rP
        lda z:rU+1
        adc #>(-2)
        sta z:rP+1
        txa
        lda (rP)
        ; bA:739E STA <<3,X
        ldy #3
        sta (rX),y
        ; bA:73A0 LDA ,U ; 코드
        lda (rU)
        ; bA:73A2 LDB <<-1,U ; 상위 코드 비트
        tax
        clc
        lda z:rU
        adc #<(-1)
        sta z:rP
        lda z:rU+1
        adc #>(-1)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sta z:rB
        sax
        ; bA:73A4 ANDB #$0F
        tax
        lda z:rB
        and #$0F
        sta z:rB
        sax
        ; bA:73A6 STD <<-8,X
        tax
        clc
        lda z:rX
        adc #<(-8)
        sta z:rP
        lda z:rX+1
        adc #>(-8)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
        ; bA:73A8 RTS
        rts

; 물체 X의 스크립트를 한 프레임 진행하고 부분을 배치한다
comp_animate:
        ; bA:73A9 LDA <<4,X
        ldy #4
        lda (rX),y
        ; bA:73AB CMPA #$01 ; 종류 1 = 상반신만: 하반신의 종류가 결정
        cmp #$01
        ; bA:73AD BNE bA_loc_73B5
        bne bA_loc_73B5
        ; bA:73AF JSR comp_flip_part0 ; 부분 0 좌우 반전
        rol a
        eor #1
        ror a
        jsr comp_flip_part0
        ; bA:73B2 LDA <$1C,X
        ldy #28
        lda (rX),y
bA_loc_73B5:
        ; bA:73B5 LSLA  ; 종류별 진행 루틴
        asl a
        ; bA:73B6 LDU #comp_step_table
        ldx #<(comp_step_table)
        stx z:rU
        ldx #>(comp_step_table)
        stx z:rU+1
        ; bA:73B9 JSR [A,U]
        tax
        jsr JT_bA_73B9
        ; bA:73BB JMP comp_place ; 부분을 배치
        jmp comp_place

; 종류 0, 2, 5, F: 타이머가 다하면 다음 프레임
comp_step_parts012:
        ; bA:73DE DEC <<-4,X ; 프레임이 아직 남음
        tax
        clc
        lda z:rX
        adc #<(-4)
        sta z:rP
        lda z:rX+1
        adc #>(-4)
        sta z:rP+1
        txa
        lda (rP)
        dec a
        sta (rP)
        ; bA:73E0 BNE bA_loc_740D
        beq *+5
        jmp bA_loc_740D
        ; bA:73E2 LDU <<-6,X
        tax
        clc
        lda z:rX
        adc #<(-6)
        sta z:rP
        lda z:rX+1
        adc #>(-6)
        sta z:rP+1
        txa
        lda (rP)
        sta z:rU+1
        ldy #1
        lda (rP),y
        sta z:rU
        ; bA:73E4 LEAU <<4,U ; 다음 프레임: 코드 3개와 지속 시간
        tay
        clc
        lda z:rU
        adc #4
        sta z:rU
        bcc L205_
        inc z:rU+1
L205_:
        tya
        ; bA:73E6 LDB <<-1,U ; 이전 프레임의 지속 시간: b7 = 마지막이었음
        tax
        clc
        lda z:rU
        adc #<(-1)
        sta z:rP
        lda z:rU+1
        adc #>(-1)
        sta z:rP+1
        txa
        lda (rP)
        sta z:rB
        ; bA:73E8 BPL bA_loc_73F9
        bpl bA_loc_73F9
        ; bA:73EA LDU ,U ; 포인터를 따라간다
        lda (rU)
        sta z:rT
        ldy #1
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        ; bA:73EC LDA <<-1,U ; 가리킨 곳 바로 앞의 바이트: 첫 프레임이면 종류
        tax
        clc
        lda z:rU
        adc #<(-1)
        sta z:rP
        lda z:rU+1
        adc #>(-1)
        sta z:rP+1
        txa
        lda (rP)
        ; bA:73EE ASRA  ; 부호 있는 시프트(실수): 종류 8-F는 $F8-$FF 가 되어 결코 맞지 않으므로 이 스크립트들은 늘 새로 불러온다. 눈에 보이는 영향은 없음
        cmp #$80
        ror a
        ; bA:73EF ASRA
        cmp #$80
        ror a
        ; bA:73F0 ASRA
        cmp #$80
        ror a
        ; bA:73F1 ASRA
        cmp #$80
        ror a
        ; bA:73F2 CMPA <<4,X ; 같은 종류인가?
        ldy #4
        cmp (rX),y
        ; bA:73F4 BEQ bA_loc_73F9
        beq bA_loc_73F9
        ; bA:73F6 JMP comp_start_frame ; 다른 스크립트: 전부 불러온다
        jmp comp_start_frame
bA_loc_73F9:
        ; bA:73F9 STU <<-6,X
        tax
        clc
        lda z:rX
        adc #<(-6)
        sta z:rP
        lda z:rX+1
        adc #>(-6)
        sta z:rP+1
        txa
        lda z:rU+1
        sta (rP)
        lda z:rU
        ldy #1
        sta (rP),y
        ; bA:73FB LDA <<3,U
        ldy #3
        lda (rU),y
        ; bA:73FD ANDA #$7F ; 끝 표시를 뺀 값
        and #$7F
        ; bA:73FF STA <<-4,X
        tax
        clc
        lda z:rX
        adc #<(-4)
        sta z:rP
        lda z:rX+1
        adc #>(-4)
        sta z:rP+1
        txa
        sta (rP)
        ; bA:7401 LDD ,U ; 부분 0과 1의 코드
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; bA:7403 STA <<-8,X
        tax
        clc
        lda z:rX
        adc #<(-8)
        sta z:rP
        lda z:rX+1
        adc #>(-8)
        sta z:rP+1
        txa
        sta (rP)
        ; bA:7405 STB <$10,X
        lda z:rB
        ldy #16
        sta (rX),y
        ; bA:7408 LDA <<2,U ; 부분 2
        ldy #2
        lda (rU),y
        ; bA:740A STA <$28,X
        ldy #40
        sta (rX),y
bA_loc_740D:
        ; bA:740D RTS
        rts

; 하반신으로서의 종류 1: 할 일 없음
comp_step_none:
        ; bA:740E RTS
        rts

; 종류 3, 4, 6, 7, E: 부분 0은 코드 하나짜리 자기 스크립트를, 부분 1-3은 둘째 스크립트를 돌린다
comp_step_two_scripts:
        ; bA:740F JSR comp_step_part0 ; 상반신 먼저
        jsr comp_step_part0
        ; bA:7412 DEC <$14,X ; 둘째 타이머
        ldy #20
        lda (rX),y
        dec a
        sta (rX),y
        ; bA:7415 BNE bA_loc_7447
        beq *+5
        jmp bA_loc_7447
        ; bA:7417 LDU <$12,X
        ldy #18
        lda (rX),y
        sta z:rU+1
        iny
        lda (rX),y
        sta z:rU
        ; bA:741A LEAU <<4,U ; 하반신의 다음 프레임
        tay
        clc
        lda z:rU
        adc #4
        sta z:rU
        bcc L206_
        inc z:rU+1
L206_:
        tya
        ; bA:741C LDB <<-1,U
        tax
        clc
        lda z:rU
        adc #<(-1)
        sta z:rP
        lda z:rU+1
        adc #>(-1)
        sta z:rP+1
        txa
        lda (rP)
        sta z:rB
        ; bA:741E BPL bA_loc_7430 ; 이전 프레임은 마지막이 아니었음
        bpl bA_loc_7430
        ; bA:7420 LDU ,U
        lda (rU)
        sta z:rT
        ldy #1
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        ; bA:7422 LDA <<-1,U
        tax
        clc
        lda z:rU
        adc #<(-1)
        sta z:rP
        lda z:rU+1
        adc #>(-1)
        sta z:rP+1
        txa
        lda (rP)
        ; bA:7424 ASRA  ; 가리킨 곳 앞의 종류, 위처럼 부호 있음
        cmp #$80
        ror a
        ; bA:7425 ASRA
        cmp #$80
        ror a
        ; bA:7426 ASRA
        cmp #$80
        ror a
        ; bA:7427 ASRA
        cmp #$80
        ror a
        ; bA:7428 CMPA <$1C,X
        ldy #28
        cmp (rX),y
        ; bA:742B BEQ bA_loc_7430
        beq bA_loc_7430
        ; bA:742D JMP comp_start_lower_frame ; 다른 종류: 전부 불러온다
        jmp comp_start_lower_frame
bA_loc_7430:
        ; bA:7430 STU <$12,X
        lda z:rU+1
        ldy #18
        sta (rX),y
        lda z:rU
        iny
        sta (rX),y
        ; bA:7433 LDA <<3,U ; 새 지속 시간
        ldy #3
        lda (rU),y
        ; bA:7435 ANDA #$7F
        and #$7F
        ; bA:7437 STA <$14,X
        ldy #20
        sta (rX),y
        ; bA:743A LDD ,U ; 부분 1과 2의 코드
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; bA:743C STA <$10,X
        ldy #16
        sta (rX),y
        ; bA:743F STB <$28,X
        lda z:rB
        ldy #40
        sta (rX),y
        ; bA:7442 LDA <<2,U ; 부분 3
        ldy #2
        lda (rU),y
        ; bA:7444 STA <$40,X
        ldy #64
        sta (rX),y
bA_loc_7447:
        ; bA:7447 RTS
        rts

; 종류 8, 9, A: 프레임당 코드 네 개
comp_step_parts0123:
        ; bA:7448 DEC <<-4,X ; 프레임이 아직 남음
        tax
        clc
        lda z:rX
        adc #<(-4)
        sta z:rP
        lda z:rX+1
        adc #>(-4)
        sta z:rP+1
        txa
        lda (rP)
        dec a
        sta (rP)
        ; bA:744A BNE bA_loc_747A
        beq *+5
        jmp bA_loc_747A
        ; bA:744C LDU <<-6,X
        tax
        clc
        lda z:rX
        adc #<(-6)
        sta z:rP
        lda z:rX+1
        adc #>(-6)
        sta z:rP+1
        txa
        lda (rP)
        sta z:rU+1
        ldy #1
        lda (rP),y
        sta z:rU
        ; bA:744E LEAU <<5,U ; 코드 4개와 지속 시간
        tay
        clc
        lda z:rU
        adc #5
        sta z:rU
        bcc L207_
        inc z:rU+1
L207_:
        tya
        ; bA:7450 LDB <<-1,U
        tax
        clc
        lda z:rU
        adc #<(-1)
        sta z:rP
        lda z:rU+1
        adc #>(-1)
        sta z:rP+1
        txa
        lda (rP)
        sta z:rB
        ; bA:7452 BPL bA_loc_7463 ; 이전 프레임은 마지막이 아니었음
        bpl bA_loc_7463
        ; bA:7454 LDU ,U ; 포인터를 따라간다
        lda (rU)
        sta z:rT
        ldy #1
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        ; bA:7456 LDA <<-1,U
        tax
        clc
        lda z:rU
        adc #<(-1)
        sta z:rP
        lda z:rU+1
        adc #>(-1)
        sta z:rP+1
        txa
        lda (rP)
        ; bA:7458 ASRA  ; 부호 있는 시프트: 종류 8-A는 결코 같지 않아 늘 전부 불러옴
        cmp #$80
        ror a
        ; bA:7459 ASRA
        cmp #$80
        ror a
        ; bA:745A ASRA
        cmp #$80
        ror a
        ; bA:745B ASRA
        cmp #$80
        ror a
        ; bA:745C CMPA <<4,X
        ldy #4
        cmp (rX),y
        ; bA:745E BEQ bA_loc_7463
        beq bA_loc_7463
        ; bA:7460 JMP comp_start_frame
        jmp comp_start_frame
bA_loc_7463:
        ; bA:7463 STU <<-6,X
        tax
        clc
        lda z:rX
        adc #<(-6)
        sta z:rP
        lda z:rX+1
        adc #>(-6)
        sta z:rP+1
        txa
        lda z:rU+1
        sta (rP)
        lda z:rU
        ldy #1
        sta (rP),y
        ; bA:7465 LDA <<4,U ; 새 지속 시간
        ldy #4
        lda (rU),y
        ; bA:7467 ANDA #$7F
        and #$7F
        ; bA:7469 STA <<-4,X
        tax
        clc
        lda z:rX
        adc #<(-4)
        sta z:rP
        lda z:rX+1
        adc #>(-4)
        sta z:rP+1
        txa
        sta (rP)
        ; bA:746B LDD ,U ; 부분 0과 1
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; bA:746D STA <<-8,X
        tax
        clc
        lda z:rX
        adc #<(-8)
        sta z:rP
        lda z:rX+1
        adc #>(-8)
        sta z:rP+1
        txa
        sta (rP)
        ; bA:746F STB <$10,X
        lda z:rB
        ldy #16
        sta (rX),y
        ; bA:7472 LDD <<2,U ; 부분 2과 3
        ldy #3
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; bA:7474 STA <$28,X
        ldy #40
        sta (rX),y
        ; bA:7477 STB <$40,X
        lda z:rB
        ldy #64
        sta (rX),y
bA_loc_747A:
        ; bA:747A RTS
        rts

; 종류 B, C, D와 따로 노는 모든 상반신: 프레임당 코드 하나, 종류 검사 없음
comp_step_part0:
        ; bA:747B DEC <<-4,X ; 프레임이 아직 남음
        tax
        clc
        lda z:rX
        adc #<(-4)
        sta z:rP
        lda z:rX+1
        adc #>(-4)
        sta z:rP+1
        txa
        lda (rP)
        dec a
        sta (rP)
        ; bA:747D BNE bA_loc_7495
        beq *+5
        jmp bA_loc_7495
        ; bA:747F LDU <<-6,X
        tax
        clc
        lda z:rX
        adc #<(-6)
        sta z:rP
        lda z:rX+1
        adc #>(-6)
        sta z:rP+1
        txa
        lda (rP)
        sta z:rU+1
        ldy #1
        lda (rP),y
        sta z:rU
        ; bA:7481 LEAU <<2,U ; 코드와 지속 시간
        inc z:rU
        bne L208_
        inc z:rU+1
L208_:
        inc z:rU
        bne L209_
        inc z:rU+1
L209_:
        ; bA:7483 LDB <<-1,U
        tax
        clc
        lda z:rU
        adc #<(-1)
        sta z:rP
        lda z:rU+1
        adc #>(-1)
        sta z:rP+1
        txa
        lda (rP)
        sta z:rB
        ; bA:7485 BPL bA_loc_7489 ; 이전 프레임은 마지막이 아니었음
        bpl bA_loc_7489
        ; bA:7487 LDU ,U
        lda (rU)
        sta z:rT
        ldy #1
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
bA_loc_7489:
        ; bA:7489 STU <<-6,X
        tax
        clc
        lda z:rX
        adc #<(-6)
        sta z:rP
        lda z:rX+1
        adc #>(-6)
        sta z:rP+1
        txa
        lda z:rU+1
        sta (rP)
        lda z:rU
        ldy #1
        sta (rP),y
        ; bA:748B LDA <<1,U ; 새 지속 시간
        ldy #1
        lda (rU),y
        ; bA:748D ANDA #$7F
        and #$7F
        ; bA:748F STA <<-4,X
        tax
        clc
        lda z:rX
        adc #<(-4)
        sta z:rP
        lda z:rX+1
        adc #>(-4)
        sta z:rP+1
        txa
        sta (rP)
        ; bA:7491 LDA ,U ; 새 코드
        lda (rU)
        ; bA:7493 STA <<-8,X
        tax
        clc
        lda z:rX
        adc #<(-8)
        sta z:rP
        lda z:rX+1
        adc #>(-8)
        sta z:rP+1
        txa
        sta (rP)
bA_loc_7495:
        ; bA:7495 RTS
        rts

; 종류와 바라보는 방향(-3의 b7)에 따라 부분 0을 기준으로 부분 1-3의 위치와 반전 비트를 정한다
comp_place:
        ; bA:7496 LDA <<4,X
        ldy #4
        lda (rX),y
        ; bA:7498 CMPA #$01 ; 상반신만: 하반신이 결정
        cmp #$01
        ; bA:749A BNE bA_loc_749F
        bne bA_loc_749F
        ; bA:749C LDA <$1C,X
        ldy #28
        lda (rX),y
bA_loc_749F:
        ; bA:749F LSLA  ; 종류별
        asl a
        ; bA:74A0 LDU #comp_place_table
        ldx #<(comp_place_table)
        stx z:rU
        ldx #>(comp_place_table)
        stx z:rU+1
        ; bA:74A3 JMP [A,U]
        tax
        jmp (T_bA_74A3,x)

; 종류 0
comp_place_0:
        ; bA:74C5 LDU #comp_offs_0
        ldx #<(comp_offs_0)
        stx z:rU
        ldx #>(comp_offs_0)
        stx z:rU+1

; 입력: U = 8바이트: 부분 1과 2의 오프셋(각각 -$0C, -$0A), 앞쪽은 -3의 b7이 0일 때, 뒤쪽은 b7이 1일 때
comp_place_parts12:
        ; bA:74C8 BSR comp_flip_parts012 ; 반전 비트. 필요하면 U가 뒤쪽 절반으로 옮겨 감
        jsr comp_flip_parts012
        ; bA:74CA LDD ,U++ ; 부분 1의 오프셋
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L210_
        inc z:rU+1
L210_:
        inc z:rU
        bne L211_
        inc z:rU+1
L211_:
        ; bA:74CC ADDA <<-$0C,X
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        clc
        adc (rP)
        ; bA:74CE STA <<$0C,X ; 부분 1의 -$0C 좌표
        ldy #12
        sta (rX),y
        ; bA:74D0 ADDB <<-$0A,X
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        lda z:rB
        clc
        adc (rP)
        sta z:rB
        ; bA:74D2 STB <<$0E,X ; 그 -$0A 좌표
        lda z:rB
        ldy #14
        sta (rX),y
        ; bA:74D4 LDD ,U ; 부분 2의 오프셋
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; bA:74D6 ADDA <<-$0C,X
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        clc
        adc (rP)
        ; bA:74D8 STA <$24,X
        ldy #36
        sta (rX),y
        ; bA:74DB ADDB <<-$0A,X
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
        lda z:rB
        clc
        adc (rP)
        sta z:rB
        sax
        ; bA:74DD STB <$26,X ; 비트 8은 부분들로 올려 주지 않음
        tax
        lda z:rB
        ldy #38
        sta (rX),y
        sax
        ; bA:74E0 RTS
        rts

; 부분 0-2의 반전 비트 $20 = -3의 b7. 출력: 켜져 있으면 U가 4만큼 더 나아감.
comp_flip_parts012:
        ; bA:74E1 LDA <<-3,X
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        lda (rP)
        ; bA:74E3 BPL bA_loc_74FE ; 반전 아님
        bpl bA_loc_74FE
        ; bA:74E5 LEAU <<4,U ; 오프셋 둘째 벌
        tay
        clc
        lda z:rU
        adc #4
        sta z:rU
        bcc L212_
        inc z:rU+1
L212_:
        tya
        ; bA:74E7 LDA <<3,X
        ldy #3
        lda (rX),y
        ; bA:74E9 ORA #$20 ; -$0C 방향으로 반전(돌려 놓은 모니터에서 좌우)
        ora #$20
        ; bA:74EB STA <<3,X
        ldy #3
        sta (rX),y
        ; bA:74ED LDA <$1B,X
        ldy #27
        lda (rX),y
        ; bA:74F0 ORA #$20 ; 부분 1
        ora #$20
        ; bA:74F2 STA <$1B,X
        ldy #27
        sta (rX),y
        ; bA:74F5 LDA <$33,X
        ldy #51
        lda (rX),y
        ; bA:74F8 ORA #$20 ; 부분 2
        ora #$20
        ; bA:74FA STA <$33,X
        ldy #51
        sta (rX),y
        ; bA:74FD RTS
        rts
bA_loc_74FE:
        ; bA:74FE LDA <<3,X
        ldy #3
        lda (rX),y
        ; bA:7500 ANDA #$DF ; 반전 아님: 비트를 지운다
        and #$DF
        ; bA:7502 STA <<3,X
        ldy #3
        sta (rX),y
        ; bA:7504 LDA <$1B,X
        ldy #27
        lda (rX),y
        ; bA:7507 ANDA #$DF ; 부분 1
        and #$DF
        ; bA:7509 STA <$1B,X
        ldy #27
        sta (rX),y
        ; bA:750C LDA <$33,X
        ldy #51
        lda (rX),y
        ; bA:750F ANDA #$DF ; 부분 2
        and #$DF
        ; bA:7511 STA <$33,X
        ldy #51
        sta (rX),y
        ; bA:7514 RTS
        rts

; 종류 1
comp_place_none:
        ; bA:751D RTS
        rts

; 종류 2(길고 납작한 몸): 부분 1과 2가 화면 가장자리를 넘어 반대편으로 돌아가면 숨긴다
comp_place_2:
        ; bA:751E LDU #comp_offs_2
        ldx #<(comp_offs_2)
        stx z:rU
        ldx #>(comp_offs_2)
        stx z:rU+1
        ; bA:7521 JSR comp_place_parts12
        jsr comp_place_parts12
        ; bA:7524 LDA <<-3,X
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        lda (rP)
        ; bA:7526 BMI bA_loc_753A ; 반전됨
        bmi bA_loc_753A
        ; bA:7528 LDA <<-$0C,X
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
        ; bA:752A ADDA #$10 ; 부분 0이 오른쪽 가장자리 바로 바깥(-$0C = $F0-$FF)인가?
        clc
        adc #$10
        ; bA:752C BMI bA_loc_7549
        bmi bA_loc_7549
        ; bA:752E LDB <<$0C,X ; 그리고 부분 1이 반대쪽 끝에 있음: 넘어간 것
        tax
        ldy #12
        lda (rX),y
        sta z:rB
        sax
        ; bA:7530 ADDB #$10
        tax
        lda z:rB
        clc
        adc #$10
        sta z:rB
        sax
        ; bA:7532 BPL bA_loc_7549
        bpl bA_loc_7549
        ; bA:7534 CLR <<8,X ; 부분 1과 2 끔
        ldy #8
        tax
        cla
        sta (rX),y
        sax
        ; bA:7536 CLR <$20,X
        ldy #32
        tax
        cla
        sta (rX),y
        clc
        sax
        ; bA:7539 RTS
        rts
bA_loc_753A:
        ; bA:753A LDA <<-$0C,X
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
        ; bA:753C ADDA #$10 ; 반전됨: 부분 0의 -$0C = $E0-$EF 인가?
        clc
        adc #$10
        ; bA:753E BPL bA_loc_7549
        bpl bA_loc_7549
        ; bA:7540 LDB <<$0C,X ; 부분 1이 낮은 쪽 끝으로 넘어감
        tax
        ldy #12
        lda (rX),y
        sta z:rB
        sax
        ; bA:7542 BMI bA_loc_7549
        bmi bA_loc_7549
        ; bA:7544 CLR <<8,X ; 부분 1과 2 끔
        ldy #8
        tax
        cla
        sta (rX),y
        sax
        ; bA:7546 CLR <$20,X
        ldy #32
        tax
        cla
        sta (rX),y
        clc
        sax
bA_loc_7549:
        ; bA:7549 RTS
        rts

; 종류 3
comp_place_3:
        ; bA:7552 LDU #comp_offs_347
        ldx #<(comp_offs_347)
        stx z:rU
        ldx #>(comp_offs_347)
        stx z:rU+1
        ; bA:7555 LDY #comp_offs_3 ; 부분 3의 오프셋
        ldx #<(comp_offs_3)
        stx z:rY
        ldx #>(comp_offs_3)
        stx z:rY+1
        ; bA:7559 JMP comp_place_parts123
        jmp comp_place_parts123

; 종류 4
comp_place_4:
        ; bA:7560 LDU #comp_offs_347
        ldx #<(comp_offs_347)
        stx z:rU
        ldx #>(comp_offs_347)
        stx z:rU+1
        ; bA:7563 LDY #comp_offs_4 ; 부분 3의 오프셋
        ldx #<(comp_offs_4)
        stx z:rY
        ldx #>(comp_offs_4)
        stx z:rY+1
        ; bA:7567 JMP comp_place_parts123
        jmp comp_place_parts123

; 종류 5
comp_place_5:
        ; bA:756E LDU #comp_offs_5
        ldx #<(comp_offs_5)
        stx z:rU
        ldx #>(comp_offs_5)
        stx z:rU+1
        ; bA:7571 JMP comp_place_parts12
        jmp comp_place_parts12

; 종류 F
comp_place_f:
        ; bA:757C LDU #comp_offs_f
        ldx #<(comp_offs_f)
        stx z:rU
        ldx #>(comp_offs_f)
        stx z:rU+1
        ; bA:757F JMP comp_place_parts12
        jmp comp_place_parts12

; 종류 6: 부분 3은 방향 전체에 따라 달라짐
comp_place_6:
        ; bA:758A LDU #comp_offs_6
        ldx #<(comp_offs_6)
        stx z:rU
        ldx #>(comp_offs_6)
        stx z:rU+1
        ; bA:758D JSR comp_place_parts12
        jsr comp_place_parts12
        ; bA:7590 BSR comp_flip_part3 ; 부분 3의 반전 비트(Y의 변화는 쓰지 않음)
        jsr comp_flip_part3
        ; bA:7592 LDU #comp_offs_6_part3 ; 방향별 부분 3의 오프셋
        ldx #<(comp_offs_6_part3)
        stx z:rU
        ldx #>(comp_offs_6_part3)
        stx z:rU+1

; 부분 3을 배치한다. 입력: U = 오프셋 쌍, 인덱스 = 방향 -3(b7은 빠짐)
comp_place_part3_dir:
        ; bA:7595 LDA <<-3,X
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        lda (rP)
        ; bA:7597 LSLA  ; 방향당 두 바이트
        asl a
        ; bA:7598 LDD A,U
        tay
        lda (rU),y
        tax
        iny
        lda (rU),y
        sta z:rB
        txa
        ; bA:759A ADDA <<-$0C,X
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        clc
        adc (rP)
        ; bA:759C STA <$3C,X ; 부분 3
        ldy #60
        sta (rX),y
        ; bA:759F ADDB <<-$0A,X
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
        lda z:rB
        clc
        adc (rP)
        sta z:rB
        sax
        ; bA:75A1 STB <$3E,X
        tax
        lda z:rB
        ldy #62
        sta (rX),y
        sax
        ; bA:75A4 RTS
        rts

; 부분 3의 반전 비트 = -3의 b7. 출력: 켜져 있으면 Y가 2만큼 더 나아감.
comp_flip_part3:
        ; bA:75A5 LDA <<-3,X
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        lda (rP)
        ; bA:75A7 BPL bA_loc_75B4
        bpl bA_loc_75B4
        ; bA:75A9 LEAY <<2,Y ; 둘째 오프셋 쌍
        inc z:rY
        bne L213_
        inc z:rY+1
L213_:
        inc z:rY
        bne L214_
        inc z:rY+1
L214_:
        ; bA:75AB LDA <$4B,X
        ldy #75
        lda (rX),y
        ; bA:75AE ORA #$20 ; 반전됨
        ora #$20
        ; bA:75B0 STA <$4B,X
        ldy #75
        sta (rX),y
        ; bA:75B3 RTS
        rts
bA_loc_75B4:
        ; bA:75B4 LDA <$4B,X
        ldy #75
        lda (rX),y
        ; bA:75B7 ANDA #$DF ; 반전 아님
        and #$DF
        ; bA:75B9 STA <$4B,X
        ldy #75
        sta (rX),y
        ; bA:75BC RTS
        rts

; 종류 7
comp_place_7:
        ; bA:75D5 LDU #comp_offs_347
        ldx #<(comp_offs_347)
        stx z:rU
        ldx #>(comp_offs_347)
        stx z:rU+1
        ; bA:75D8 LDY #comp_offs_7 ; 부분 3의 오프셋
        ldx #<(comp_offs_7)
        stx z:rY
        ldx #>(comp_offs_7)
        stx z:rY+1

; 입력: U = 부분 1과 2의 오프셋(8바이트), Y = 부분 3의 오프셋(4바이트)
comp_place_parts123:
        ; bA:75DC JSR comp_place_parts12
        jsr comp_place_parts12
        ; bA:75DF BSR comp_flip_part3 ; 부분 3을 반전하고 그 쌍을 고른다
        jsr comp_flip_part3
        ; bA:75E1 LDD ,Y ; 부분 3의 오프셋
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        ; bA:75E3 ADDA <<-$0C,X
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        clc
        adc (rP)
        ; bA:75E5 STA <$3C,X ; 그 위치
        ldy #60
        sta (rX),y
        ; bA:75E8 ADDB <<-$0A,X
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
        lda z:rB
        clc
        adc (rP)
        sta z:rB
        sax
        ; bA:75EA STB <$3E,X
        tax
        lda z:rB
        ldy #62
        sta (rX),y
        sax
        ; bA:75ED RTS
        rts

; 종류 8
comp_place_8:
        ; bA:75FA LDU #comp_offs_89a
        ldx #<(comp_offs_89a)
        stx z:rU
        ldx #>(comp_offs_89a)
        stx z:rU+1
        ; bA:75FD LDY #comp_offs_8 ; 부분 3의 오프셋
        ldx #<(comp_offs_8)
        stx z:rY
        ldx #>(comp_offs_8)
        stx z:rY+1
        ; bA:7601 BRA comp_place_parts123
        bra comp_place_parts123

; 종류 9
comp_place_9:
        ; bA:760F LDU #comp_offs_89a
        ldx #<(comp_offs_89a)
        stx z:rU
        ldx #>(comp_offs_89a)
        stx z:rU+1
        ; bA:7612 LDY #comp_offs_9 ; 부분 3의 오프셋
        ldx #<(comp_offs_9)
        stx z:rY
        ldx #>(comp_offs_9)
        stx z:rY+1
        ; bA:7616 BRA comp_place_parts123
        bra comp_place_parts123

; 종류 A
comp_place_a:
        ; bA:761C LDU #comp_offs_89a
        ldx #<(comp_offs_89a)
        stx z:rU
        ldx #>(comp_offs_89a)
        stx z:rU+1
        ; bA:761F LDY #comp_offs_a ; 부분 3의 오프셋
        ldx #<(comp_offs_a)
        stx z:rY
        ldx #>(comp_offs_a)
        stx z:rY+1
        ; bA:7623 BRA comp_place_parts123
        jmp comp_place_parts123

; 종류 E: 종류 6과 같고 오프셋만 다름
comp_place_e:
        ; bA:7629 LDU #comp_offs_e
        ldx #<(comp_offs_e)
        stx z:rU
        ldx #>(comp_offs_e)
        stx z:rU+1
        ; bA:762C JSR comp_place_parts12
        jsr comp_place_parts12
        ; bA:762F JSR comp_flip_part3 ; 부분 3 좌우 반전
        jsr comp_flip_part3
        ; bA:7632 LDU #comp_offs_e_part3 ; 방향별 부분 3
        ldx #<(comp_offs_e_part3)
        stx z:rU
        ldx #>(comp_offs_e_part3)
        stx z:rU+1
        ; bA:7635 JMP comp_place_part3_dir
        jmp comp_place_part3_dir

; 종류 B, C, D: 하나뿐인 부분의 반전 비트 = -3의 b7
comp_flip_part0:
        ; bA:7650 LDA <<-3,X
        php
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        lda (rP)
        jsr merge_carry
        ; bA:7652 BPL bA_loc_765B
        bpl bA_loc_765B
        ; bA:7654 LDA <<3,X
        ldy #3
        lda (rX),y
        ; bA:7656 ORA #$20 ; 반전됨
        ora #$20
        ; bA:7658 STA <<3,X
        ldy #3
        sta (rX),y
        ; bA:765A RTS
        rts
bA_loc_765B:
        ; bA:765B LDA <<3,X
        ldy #3
        lda (rX),y
        ; bA:765D ANDA #$DF ; 반전 아님
        and #$DF
        ; bA:765F STA <<3,X
        ldy #3
        sta (rX),y
        ; bA:7661 RTS
        rts

; 방향별 플레이어 탄 그림. 입력: U = 프레임 하나짜리 스크립트의 표, X = 탄, -3 = b0-3 인덱스, b4-5 반전 비트.
shot_set_picture:
        ; bA:7662 LDB <<-3,X
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        lda (rP)
        sta z:rB
        ; bA:7664 ANDB #$0F ; 그림의 인덱스
        lda z:rB
        and #$0F
        sta z:rB
        ; bA:7666 LSLB
        asl z:rB
        ; bA:7667 LDU B,U
        ldy z:rB
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        ; bA:7669 LEAU <<2,U ; 머리를 건너뜀
        inc z:rU
        bne L215_
        inc z:rU+1
L215_:
        inc z:rU
        bne L216_
        inc z:rU+1
L216_:
        ; bA:766B LDA <<-1,U
        tax
        clc
        lda z:rU
        adc #<(-1)
        sta z:rP
        lda z:rU+1
        adc #>(-1)
        sta z:rP+1
        txa
        lda (rP)
        ; bA:766D LSRA
        lsr a
        ; bA:766E LSRA
        lsr a
        ; bA:766F LSRA
        lsr a
        ; bA:7670 LSRA
        lsr a
        ; bA:7671 STA <<4,X ; 종류
        ldy #4
        sta (rX),y
        ; bA:7673 LDA <<1,U ; 지속 시간. 스크립트 위치는 저장하지 않음
        ldy #1
        lda (rU),y
        ; bA:7675 STA <<-4,X
        tax
        clc
        lda z:rX
        adc #<(-4)
        sta z:rP
        lda z:rX+1
        adc #>(-4)
        sta z:rP+1
        txa
        sta (rP)
        ; bA:7677 LDA <<-2,U ; 속성
        tax
        clc
        lda z:rU
        adc #<(-2)
        sta z:rP
        lda z:rU+1
        adc #>(-2)
        sta z:rP+1
        txa
        lda (rP)
        ; bA:7679 STA <<3,X
        ldy #3
        sta (rX),y
        ; bA:767B LDA ,U ; 코드와 상위 코드 비트
        lda (rU)
        ; bA:767D LDB <<-1,U
        tax
        clc
        lda z:rU
        adc #<(-1)
        sta z:rP
        lda z:rU+1
        adc #>(-1)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sta z:rB
        sax
        ; bA:767F ANDB #$0F
        tax
        lda z:rB
        and #$0F
        sta z:rB
        sax
        ; bA:7681 STD <<-8,X
        tax
        clc
        lda z:rX
        adc #<(-8)
        sta z:rP
        lda z:rX+1
        adc #>(-8)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
        ; bA:7683 LDA <<-3,X
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        lda (rP)
        ; bA:7685 ANDA #$30 ; 방향 값에 반전 비트가 들어 있음
        and #$30
        ; bA:7687 ORA <<3,X ; 속성에 더한다
        ldy #3
        ora (rX),y
        ; bA:7689 STA <<3,X
        ldy #3
        sta (rX),y
        ; bA:768B RTS
        rts
