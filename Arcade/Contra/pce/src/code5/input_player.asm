; CODE5: 아케이드 코드 b6:6189 - b6:6603 를 옮긴 것(원본: src/main/input_player.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 빔 무기(종류 2): 바로 앞 슬롯의 조각을 복사해 다음 조각을 만든다.
; 입력: X = 플레이어, U = 빈 탄 슬롯(바로 앞 슬롯에 이전 조각이 있음).
shot_beam_copy:
        ; b6:6189 LDA #$80 ; 스테이지 유형 5: 활성이지만 "맞힐 수 있음" 비트는 없음
        lda #$80
        ; b6:618B LDB <stage_type
        ldx z:stage_type
        stx z:rB
        ; b6:618D CMPB #$05
        ldx z:rB
        cpx #$05
        ; b6:618F BEQ b6_loc_6193
        beq b6_loc_6193
        ; b6:6191 LDA #$C0 ; 활성이고 맞힐 수 있음
        lda #$C0
b6_loc_6193:
        ; b6:6193 STA <<-$10,U
        tax
        clc
        lda z:rU
        adc #<(-16)
        sta z:rP
        lda z:rU+1
        adc #>(-16)
        sta z:rP+1
        txa
        sta (rP)
        ; b6:6195 LDA <-$27,U ; 주인(앞 슬롯의 -$0F)
        tax
        clc
        lda z:rU
        adc #<(-39)
        sta z:rP
        lda z:rU+1
        adc #>(-39)
        sta z:rP+1
        txa
        lda (rP)
        ; b6:6198 STA <<-$0F,U
        tax
        clc
        lda z:rU
        adc #<(-15)
        sta z:rP
        lda z:rU+1
        adc #>(-15)
        sta z:rP+1
        txa
        sta (rP)
        ; b6:619A LDA <$32,X ; 수명(프레임)
        ldy #50
        lda (rX),y
        ; b6:619D STA <<-$0E,U
        tax
        clc
        lda z:rU
        adc #<(-14)
        sta z:rP
        lda z:rU+1
        adc #>(-14)
        sta z:rP+1
        txa
        sta (rP)
        ; b6:619F LDA <-$25,U ; 앞 슬롯의 -$0D
        tax
        clc
        lda z:rU
        adc #<(-37)
        sta z:rP
        lda z:rU+1
        adc #>(-37)
        sta z:rP+1
        txa
        lda (rP)
        ; b6:61A2 STA <<-$0D,U
        tax
        clc
        lda z:rU
        adc #<(-13)
        sta z:rP
        lda z:rU+1
        adc #>(-13)
        sta z:rP+1
        txa
        sta (rP)
        ; b6:61A4 LDA #$02 ; 종류 2 = 빔
        lda #$02
        ; b6:61A6 STA <<7,U
        ldy #7
        sta (rU),y
        ; b6:61A8 LDA <-$1B,U ; 앞 슬롯의 그림 방향
        tax
        clc
        lda z:rU
        adc #<(-27)
        sta z:rP
        lda z:rU+1
        adc #>(-27)
        sta z:rP+1
        txa
        lda (rP)
        ; b6:61AB STA <<-3,U
        tax
        clc
        lda z:rU
        adc #<(-3)
        sta z:rP
        lda z:rU+1
        adc #>(-3)
        sta z:rP+1
        txa
        sta (rP)
        ; b6:61AD LDA <$30,X ; 첫 조각의 시작점, y
        ldy #48
        lda (rX),y
        ; b6:61B0 STA <<-$0C,U
        tax
        clc
        lda z:rU
        adc #<(-12)
        sta z:rP
        lda z:rU+1
        adc #>(-12)
        sta z:rP+1
        txa
        sta (rP)
        ; b6:61B2 LDA <$31,X ; x
        ldy #49
        lda (rX),y
        ; b6:61B5 STA <<-$0A,U
        tax
        clc
        lda z:rU
        adc #<(-10)
        sta z:rP
        lda z:rU+1
        adc #>(-10)
        sta z:rP+1
        txa
        sta (rP)
        ; b6:61B7 LDD <$42,X ; 첫 조각의 속도, y
        ldy #67
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b6:61BA STD <<-2,U
        tax
        clc
        lda z:rU
        adc #<(-2)
        sta z:rP
        lda z:rU+1
        adc #>(-2)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
        ; b6:61BC LDD <$44,X ; x
        ldy #69
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b6:61BF STD ,U
        sta (rU)
        lda z:rB
        ldy #1
        sta (rU),y
        ; b6:61C1 RTS
        rts

; 나선 탄(무기 비트 4): 중심은 탄 속도의 절반으로 움직이고, 탄은 그 둘레를 한 바퀴 16 단계로 돈다.
; 입력: X = 탄, tmp54 = 탄 번호(0-17). +2 = 각도.
shot_spiral_move:
        ; b6:61C2 LDU #K2_SPRITES1+$310 ; 중심, 탄마다 4바이트
        ldx #<(demo_p2_delay+$02)
        stx z:rU
        ldx #>(demo_p2_delay+$02)
        stx z:rU+1
        ; b6:61C5 LDA <tmp54
        lda z:tmp54
        ; b6:61C7 LSLA
        asl a
        ; b6:61C8 LSLA
        asl a
        ; b6:61C9 LEAU A,U
        clx
        tay
        bpl L153_
        dex
L153_:
        clc
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        ; b6:61CB LDD <<-2,X ; y 속도의 절반
        tax
        clc
        lda z:rX
        adc #<(-2)
        sta z:rP
        lda z:rX+1
        adc #>(-2)
        sta z:rP+1
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
        ; b6:61CD ASRA
        cmp #$80
        ror a
        ; b6:61CE RORB
        ror z:rB
        ; b6:61CF ADDD ,U
        tax
        clc
        lda z:rB
        ldy #1
        adc (rU),y
        sta z:rB
        txa
        dey
        adc (rU),y
        ; b6:61D1 STD ,U
        sta (rU)
        lda z:rB
        ldy #1
        sta (rU),y
        ; b6:61D3 LDD ,X ; x 속도의 절반
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b6:61D5 ASRA
        cmp #$80
        ror a
        ; b6:61D6 RORB
        ror z:rB
        ; b6:61D7 ADDD <<2,U
        tax
        clc
        lda z:rB
        ldy #3
        adc (rU),y
        sta z:rB
        txa
        dey
        adc (rU),y
        ; b6:61D9 SUBA <scroll_dx ; 스크롤하는 배경과 함께 움직임
        sec
        sbc z:scroll_dx
        ; b6:61DB STD <<2,U
        ldy #2
        sta (rU),y
        lda z:rB
        iny
        sta (rU),y
        ; b6:61DD LDA <<2,X ; 각도
        ldy #2
        lda (rX),y
        ; b6:61DF JSR sine16 ; A = 오프셋, 최대 약 17 픽셀
        jsr sine16
        ; b6:61E2 ADDA ,U ; y = 중심 + 오프셋
        clc
        adc (rU)
        ; b6:61E4 STA <<-$0C,X
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        sta (rP)
        ; b6:61E6 LDA <<2,X
        ldy #2
        lda (rX),y
        ; b6:61E8 ADDA #$04 ; 4분의 1 바퀴 더
        clc
        adc #$04
        ; b6:61EA JSR sine16
        jsr sine16
        ; b6:61ED LDB <<3,X
        tax
        ldy #3
        lda (rX),y
        sta z:rB
        sax
        ; b6:61EF ANDB #$FE ; x의 비트 8을 빼낸다
        tax
        lda z:rB
        and #$FE
        sta z:rB
        sax
        ; b6:61F1 STB <tmpa0
        ldx z:rB
        stx z:tmpa0
        ; b6:61F3 TFR A,B ; 캐리를 위해 부호 있는 오프셋을 보관
        sta z:rB
        ; b6:61F5 ADDA <<2,U ; x = 중심 + 오프셋
        clc
        ldy #2
        adc (rU),y
        ; b6:61F7 STA <<-$0A,X
        php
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
        plp
        ; b6:61F9 SEX  ; 9비트 덧셈: 오프셋의 부호 ...
        cla
        ldx z:rB
        bpl L154_
        lda #$FF
L154_:
        ; b6:61FA ADCA <<3,X
        ldy #3
        adc (rX),y
        ; b6:61FC ANDA #$01 ; ... 와 캐리가 x의 비트 8을 만든다
        and #$01
        ; b6:61FE ORA <tmpa0
        ora z:tmpa0
        ; b6:6200 STA <<3,X
        ldy #3
        sta (rX),y
        ; b6:6202 LDU #shot_spiral_codes
        ldx #<(shot_spiral_codes)
        stx z:rU
        ldx #>(shot_spiral_codes)
        stx z:rU+1
        ; b6:6205 LDA <<2,X
        ldy #2
        lda (rX),y
        ; b6:6207 ANDA #$0F ; 각도별 그림: 멀리 있을 때 더 작음
        and #$0F
        ; b6:6209 LDA A,U
        tay
        lda (rU),y
        ; b6:620B STA <<-8,X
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
        ; b6:620D INC <<2,X ; 다음 각도
        ldy #2
        lda (rX),y
        inc a
        sta (rX),y
        ; b6:620F RTS
        rts

; 도는 스프라이트 하나. 입력: Y = 부분, tmp54 = 3, 2, 1.
orbit_part_init:
        ; b6:6256 LDA #$80 ; 보임
        lda #$80
        ; b6:6258 STA <<-$10,Y
        tax
        clc
        lda z:rY
        adc #<(-16)
        sta z:rP
        lda z:rY+1
        adc #>(-16)
        sta z:rP+1
        txa
        sta (rP)
        ; b6:625A LDU #orbit_start_angles
        ldx #<(orbit_start_angles)
        stx z:rU
        ldx #>(orbit_start_angles)
        stx z:rU+1
        ; b6:625D LDA <tmp54 ; 시작 각도, 원 위에 고르게 벌림
        lda z:tmp54
        ; b6:625F DECA
        dec a
        ; b6:6260 LDA A,U
        tay
        lda (rU),y
        ; b6:6262 STA <<2,Y
        ldy #2
        sta (rY),y

; 각도별 도는 스프라이트의 그림. 입력: Y = 부분, +2 = 각도.
orbit_part_picture:
        ; b6:6264 LDU #orbit_codes
        ldx #<(orbit_codes)
        stx z:rU
        ldx #>(orbit_codes)
        stx z:rU+1
        ; b6:6267 LDA <<2,Y
        ldy #2
        lda (rY),y
        ; b6:6269 ANDA #$0F ; 한 바퀴에 그림 16 개
        and #$0F
        ; b6:626B LDA A,U
        tay
        lda (rU),y
        ; b6:626D LDB #$01 ; 색 1
        ldx #$01
        stx z:rB
        ; b6:626F STD <<-8,Y
        tax
        clc
        lda z:rY
        adc #<(-8)
        sta z:rP
        lda z:rY+1
        adc #>(-8)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
        ; b6:6271 LDD #$800C ; 속성과 크기
        ldx #$0C
        stx z:rB
        lda #$80
        ; b6:6274 STD <<3,Y
        ldy #3
        sta (rY),y
        lda z:rB
        iny
        sta (rY),y
        ; b6:6276 RTS
        rts

; 도는 스프라이트 하나를 움직인다: y로는 원, x로는 납작한 타원이며 플레이어를 따라 아래로도 미끄러진다.
; 입력: X = 플레이어, Y = 부분.
orbit_part_move:
        ; b6:62A3 BSR orbit_part_picture
        jsr orbit_part_picture
        ; b6:62A5 LDA <<2,Y ; 각도
        ldy #2
        lda (rY),y
        ; b6:62A7 BSR sine16
        jsr sine16
        ; b6:62A9 ADDA <<-$0C,X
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
        ; b6:62AB ADDA #$09 ; 플레이어 가운데의 y
        clc
        adc #$09
        ; b6:62AD STA <<-$0C,Y
        tax
        clc
        lda z:rY
        adc #<(-12)
        sta z:rP
        lda z:rY+1
        adc #>(-12)
        sta z:rP+1
        txa
        sta (rP)
        ; b6:62AF LDA <<2,Y
        ldy #2
        lda (rY),y
        ; b6:62B1 ADDA #$04 ; 4분의 1 바퀴 더
        clc
        adc #$04
        ; b6:62B3 BSR sine16
        jsr sine16
        ; b6:62B5 ASRA  ; 높이는 4분의 1만
        cmp #$80
        ror a
        ; b6:62B6 ASRA
        cmp #$80
        ror a
        ; b6:62B7 LDB <<-$0F,X ; 플레이어 상태
        tax
        clc
        lda z:rX
        adc #<(-15)
        sta z:rP
        lda z:rX+1
        adc #>(-15)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sta z:rB
        sax
        ; b6:62B9 CMPB #$01
        ldx z:rB
        cpx #$01
        ; b6:62BB BHI b6_loc_62C5 ; 엎드림, 물속, 잠수: 더 좁은 범위
        beq L157_
        bcs b6_loc_62C5
L157_:
        ; b6:62BD ADDA #$F0 ; 서 있음: 16 픽셀 더 높음
        clc
        adc #$F0
        ; b6:62BF LDB <<2,Y ; 64 프레임에 32 픽셀을 미끄러짐
        tax
        ldy #2
        lda (rY),y
        sta z:rB
        sax
        ; b6:62C1 ANDB #$3F
        tax
        lda z:rB
        and #$3F
        sta z:rB
        sax
        ; b6:62C3 BRA b6_loc_62C9
        bra b6_loc_62C9
b6_loc_62C5:
        ; b6:62C5 LDB <<2,Y ; 32 프레임에 16 픽셀을 미끄러짐
        tax
        ldy #2
        lda (rY),y
        sta z:rB
        sax
        ; b6:62C7 ANDB #$1F
        tax
        lda z:rB
        and #$1F
        sta z:rB
        sax
b6_loc_62C9:
        ; b6:62C9 LSRB
        lsr z:rB
        ; b6:62CA STB <tmp55
        ldx z:rB
        stx z:tmp55
        ; b6:62CC ADDA <tmp55
        clc
        adc z:tmp55
        ; b6:62CE ADDA <<-$0A,X ; 플레이어의 x
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        clc
        adc (rP)
        ; b6:62D0 STA <<-$0A,Y
        tax
        clc
        lda z:rY
        adc #<(-10)
        sta z:rP
        lda z:rY+1
        adc #>(-10)
        sta z:rP+1
        txa
        sta (rP)
        ; b6:62D2 INC <<2,Y ; 다음 각도
        ldy #2
        lda (rY),y
        inc a
        sta (rY),y
        ; b6:62D4 RTS
        rts

; 사인, 한 바퀴 16 단계, 반지름 약 17. 입력: A = 각도(코사인은 4를 더함). 출력: A = 부호 있는 값. B를 변경.
sine16:
        ; b6:62D5 BITA #$08 ; 원의 뒤쪽 절반: 음수
        bit #$08
        ; b6:62D7 BEQ sine16_half
        beq sine16_half
        ; b6:62D9 BSR sine16_half
        jsr sine16_half
        ; b6:62DB NEGA
        eor #$FF
        inc a
        ; b6:62DC RTS
        rts

; 반파: 단계 4-7은 거꾸로 간다. 입력: A = 각도. 출력: A = 표의 두 항목 사이의 값.
sine16_half:
        ; b6:62DD BITA #$04
        bit #$04
        ; b6:62DF BEQ b6_loc_62E2 ; 올라가는 4분의 1
        beq b6_loc_62E2
        ; b6:62E1 COMA  ; 내려가는 4분의 1: 거울상 인덱스
        eor #$FF
b6_loc_62E2:
        ; b6:62E2 ANDA #$03
        and #$03
        ; b6:62E4 TFR A,B
        sta z:rB
        ; b6:62E6 INCB  ; 다음 항목
        inc z:rB
        ; b6:62E7 PSHS U
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; b6:62E9 LDU #sine16_table
        ldx #<(sine16_table)
        stx z:rU
        ldx #>(sine16_table)
        stx z:rU+1
        ; b6:62EC LDA A,U
        tay
        lda (rU),y
        ; b6:62EE ADDA B,U ; 둘의 합을 ...
        ldy z:rB
        clc
        adc (rU),y
        ; b6:62F0 RORA  ; ... 반으로
        ror a
        ; b6:62F1 PULS U
        plx
        stx z:rU+1
        plx
        stx z:rU
        ; b6:62F3 RTS
        rts

; 스테이지 유형 3: 화면이 오른쪽으로 스크롤한다(y가 작아짐).
plr_move_right:
        ; b6:63C5 LDA <<-2,X
        tax
        clc
        lda z:rX
        adc #<(-2)
        sta z:rP
        lda z:rX+1
        adc #>(-2)
        sta z:rP+1
        txa
        lda (rP)
        ; b6:63C7 BMI b6_loc_63D7 ; 오른쪽으로 감(속도가 0보다 작음)
        bmi b6_loc_63D7
        ; b6:63C9 LDD <<-$0C,X ; 왼쪽: 한계까지 움직임
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
        ; b6:63CB ADDD <<-2,X
        tax
        clc
        lda z:rX
        adc #<(-2)
        sta z:rP
        lda z:rX+1
        adc #>(-2)
        sta z:rP+1
        txa
        tax
        clc
        lda z:rB
        ldy #1
        adc (rP),y
        sta z:rB
        txa
        dey
        adc (rP),y
        ; b6:63CD CMPA <tmp55
        cmp z:tmp55
        ; b6:63CF BHI b6_loc_63D5
        beq L164_
        bcc *+5
        jmp b6_loc_63F3
L164_:
        ; b6:63D1 SUBA <scroll_dy ; 화면을 따라감
        sec
        sbc z:scroll_dy
        ; b6:63D3 STD <<-$0C,X
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
b6_loc_63D5:
        ; b6:63D5 BRA b6_loc_63F3
        jmp b6_loc_63F3
b6_loc_63D7:
        ; b6:63D7 LDD <<-$0C,X
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
        ; b6:63D9 ADDD <<-2,X
        tax
        clc
        lda z:rX
        adc #<(-2)
        sta z:rP
        lda z:rX+1
        adc #>(-2)
        sta z:rP+1
        txa
        tax
        clc
        lda z:rB
        ldy #1
        adc (rP),y
        sta z:rB
        txa
        dey
        adc (rP),y
        ; b6:63DB CMPA <tmp54
        cmp z:tmp54
        ; b6:63DD BHI b6_loc_63EF ; 아직 스크롤 선 왼쪽: 움직임
        beq L165_
        bcs b6_loc_63EF
L165_:
        ; b6:63DF LDA <players_active ; 두 플레이어: 다른 쪽이 왼쪽 한계에 있는 동안은 안 함
        lda a:players_active
        ; b6:63E1 CMPA #$03
        cmp #$03
        ; b6:63E3 BNE b6_loc_63EB
        bne b6_loc_63EB
        ; b6:63E5 LDA <<-$0C,Y ; 다른 플레이어가 ...
        tax
        clc
        lda z:rY
        adc #<(-12)
        sta z:rP
        lda z:rY+1
        adc #>(-12)
        sta z:rP+1
        txa
        lda (rP)
        ; b6:63E7 CMPA <tmp55
        cmp z:tmp55
        ; b6:63E9 BCC b6_loc_63F3 ; ... 왼쪽 가장자리에 있음: 스크롤도 이동도 안 함
        bcs b6_loc_63F3
b6_loc_63EB:
        ; b6:63EB BSR plr_scroll ; 움직이는 대신 스크롤
        jsr plr_scroll
        ; b6:63ED BRA b6_loc_63F3
        bra b6_loc_63F3
b6_loc_63EF:
        ; b6:63EF SUBA <scroll_dy ; 보통 이동
        sec
        sbc z:scroll_dy
        ; b6:63F1 STD <<-$0C,X
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
b6_loc_63F3:
        ; b6:63F3 LDA <<3,X ; 9비트 x: 비트 8을 빼낸다
        ldy #3
        lda (rX),y
        ; b6:63F5 ANDA #$FE
        and #$FE
        ; b6:63F7 STA <tmpa0
        sta z:tmpa0
        ; b6:63F9 LDD ,X
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b6:63FB ADDD <<-$0A,X ; 새 x, C = 캐리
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
        clc
        lda z:rB
        ldy #1
        adc (rP),y
        sta z:rB
        txa
        dey
        adc (rP),y
        ; b6:63FD STD <<-$0A,X
        php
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
        plp
        ; b6:63FF LDB ,X ; 속도의 부호
        lda (rX)
        sta z:rB
        ; b6:6401 SEX
        cla
        ldx z:rB
        bpl L166_
        lda #$FF
L166_:
        ; b6:6402 ADCA <<3,X ; 캐리를 더하면 x의 비트 8
        ldy #3
        adc (rX),y
        ; b6:6404 ANDA #$01
        and #$01
        ; b6:6406 ORA <tmpa0
        ora z:tmpa0
        ; b6:6408 STA <<3,X
        ldy #3
        sta (rX),y
        ; b6:640A ASRA  ; 비트 8이 1 = 화면 위쪽 바깥
        cmp #$80
        ror a
        ; b6:640B BCS plr_above_screen
        bcs plr_above_screen
        ; b6:640D LDA <$36,X ; 아직 깜박이는 중: 무적 유지
        ldy #54
        lda (rX),y
        ; b6:6410 LBNE b6_loc_641A
        bne b6_loc_641A
        ; b6:6414 LDA <<-$10,X ; 화면 안: 다시 맞을 수 있음. BUG: 잠수한 플레이어(상태 4)도 마찬가지, analysis/bugs/player.md
        tax
        clc
        lda z:rX
        adc #<(-16)
        sta z:rP
        lda z:rX+1
        adc #>(-16)
        sta z:rP+1
        txa
        lda (rP)
        ; b6:6416 ORA #$40
        ora #$40
        ; b6:6418 STA <<-$10,X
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
b6_loc_641A:
        ; b6:641A RTS
        rts
plr_above_screen:
        ; b6:641B LDA <<-$10,X ; 화면 밖: 맞지 않음
        tax
        clc
        lda z:rX
        adc #<(-16)
        sta z:rP
        lda z:rX+1
        adc #>(-16)
        sta z:rP+1
        txa
        lda (rP)
        ; b6:641D ANDA #$BF
        and #$BF
        ; b6:641F STA <<-$10,X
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
        ; b6:6421 LDA <$1B,X ; 플레이어의 다른 모든 부분에도 x의 비트 8을 켠다
        ldy #27
        lda (rX),y
        ; b6:6424 ORA #$01
        ora #$01
        ; b6:6426 STA <$1B,X
        ldy #27
        sta (rX),y
        ; b6:6429 STA <$33,X
        ldy #51
        sta (rX),y
        ; b6:642C STA <$4B,X
        ldy #75
        sta (rX),y
        ; b6:642F STA <$63,X
        ldy #99
        sta (rX),y
        ; b6:6432 STA <$7B,X
        ldy #123
        sta (rX),y
        ; b6:6435 STA >$93,X ; 7번째 부분
        ldy #147
        sta (rX),y
        ; b6:6439 RTS
        rts

; 플레이어의 속도로 화면을 스크롤한다, 프레임당 최대 한 번. 입력: X = 플레이어.
plr_scroll:
        ; b6:643A LDA <auto_scroll ; 화면이 스스로 스크롤함
        lda z:auto_scroll
        ; b6:643C BNE plr_scroll_none
        bne plr_scroll_none
        ; b6:643E LDA <fight_lock ; 스크롤이 잠겨 있음
        lda z:fight_lock
        ; b6:6440 BNE plr_scroll_none
        bne plr_scroll_none
        ; b6:6442 LDA K2_SPRITES1+$309 ; 다른 플레이어가 이미 했음
        lda a:room_exit_heading+$01
        ; b6:6445 BNE plr_scroll_none
        bne plr_scroll_none
        ; b6:6447 INC K2_SPRITES1+$309 ; $8B07 이 매 프레임 지움
        inc a:room_exit_heading+$01
        ; b6:644A LDU #plr_scroll_table
        ldx #<(plr_scroll_table)
        stx z:rU
        ldx #>(plr_scroll_table)
        stx z:rU+1
        ; b6:644D LDA <stage_type
        lda z:stage_type
        ; b6:644F LSLA
        asl a
        ; b6:6450 JMP [A,U]
        tax
        jmp (T_b6_6450,x)

; 이 스테이지 유형에서는 스크롤 없음.
plr_scroll_none:
        ; b6:645C RTS
        rts

; 스테이지 유형 1: 두 칩 모두 위로, 픽셀 단위, 프레임당 최대 3.
plr_scroll_up:
        ; b6:645D LDA ,X
        lda (rX)
        ; b6:645F CMPA #$FD ; 프레임당 최대 3 픽셀, 점프는 4로 시작함
        cmp #$FD
        ; b6:6461 BHI b6_loc_6465
        beq L167_
        bcs b6_loc_6465
L167_:
        ; b6:6463 LDA #$FD
        lda #$FD
b6_loc_6465:
        ; b6:6465 CLRB
        stz z:rB
        ; b6:6466 STD <tmp58
        sta z:tmp58
        ldx z:rB
        stx z:tmp58+1
        ; b6:6468 ADDD <scroll_x_want ; 첫째 칩의 스크롤 x, 다음 프레임
        tax
        clc
        lda z:rB
        adc z:scroll_x_want+1
        sta z:rB
        txa
        adc z:scroll_x_want
        ; b6:646A STD <scroll_x_want
        sta z:scroll_x_want
        ldx z:rB
        stx z:scroll_x_want+1
        ; b6:646C LDD <tmp58
        ldx z:tmp58+1
        stx z:rB
        lda z:tmp58
        ; b6:646E ADDD bg_scroll_x_want ; 둘째 칩의 스크롤 x
        tax
        clc
        lda z:rB
        adc a:bg_scroll_x_want+1
        sta z:rB
        txa
        adc a:bg_scroll_x_want
        ; b6:6471 STD bg_scroll_x_want
        sta a:bg_scroll_x_want
        ldx z:rB
        stx a:bg_scroll_x_want+1
        ; b6:6474 RTS
        rts

; 스테이지 유형 3: 첫째 칩은 플레이어의 속도로, 둘째 칩은 그 절반으로.
plr_scroll_right:
        ; b6:6475 LDD <scroll_y_want ; 첫째 칩의 스크롤 y
        ldx z:scroll_y_want+1
        stx z:rB
        lda z:scroll_y_want
        ; b6:6477 ADDD <<-2,X
        tax
        clc
        lda z:rX
        adc #<(-2)
        sta z:rP
        lda z:rX+1
        adc #>(-2)
        sta z:rP+1
        txa
        tax
        clc
        lda z:rB
        ldy #1
        adc (rP),y
        sta z:rB
        txa
        dey
        adc (rP),y
        ; b6:6479 STD <scroll_y_want
        sta z:scroll_y_want
        ldx z:rB
        stx z:scroll_y_want+1
        ; b6:647B LDD <<-2,X
        tax
        clc
        lda z:rX
        adc #<(-2)
        sta z:rP
        lda z:rX+1
        adc #>(-2)
        sta z:rP+1
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
        ; b6:647D ASRA  ; 절반 속도: 배경이 더 멀리 있음
        cmp #$80
        ror a
        ; b6:647E RORB
        ror z:rB
        ; b6:647F ADDD bg_scroll_y_want ; 둘째 칩의 스크롤 y
        tax
        clc
        lda z:rB
        adc a:bg_scroll_y_want+1
        sta z:rB
        txa
        adc a:bg_scroll_y_want
        ; b6:6482 STD bg_scroll_y_want
        sta a:bg_scroll_y_want
        ldx z:rB
        stx a:bg_scroll_y_want+1
        ; b6:6485 RTS
        rts

; 옆에서 보는 화면의 시작점: 플레이어에게서 8프레임 날아간 자리. 입력: X = 플레이어, Y = 속도가 정해진 탄.
shot_side_start:
        ; b6:65B6 LDD <<-2,Y
        tax
        clc
        lda z:rY
        adc #<(-2)
        sta z:rP
        lda z:rY+1
        adc #>(-2)
        sta z:rP+1
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
        ; b6:65B8 LSLB  ; 속도 * 8
        asl z:rB
        ; b6:65B9 ROLA
        rol a
        ; b6:65BA LSLB
        asl z:rB
        ; b6:65BB ROLA
        rol a
        ; b6:65BC LSLB
        asl z:rB
        ; b6:65BD ROLA
        rol a
        ; b6:65BE ADDA <<-$0C,X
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
        ; b6:65C0 ADDA #$0C ; 플레이어의 가운데
        clc
        adc #$0C
        ; b6:65C2 STA <<-$0C,Y
        tax
        clc
        lda z:rY
        adc #<(-12)
        sta z:rP
        lda z:rY+1
        adc #>(-12)
        sta z:rP+1
        txa
        sta (rP)
        ; b6:65C4 LDA <stage_type ; 아래 보정은 스테이지 유형 0에는 하지 않음
        lda z:stage_type
        ; b6:65C6 BEQ b6_loc_65E3
        beq b6_loc_65E3
        ; b6:65C8 LDA <$15,X ; 똑바로 위를 조준: 총구가 머리 옆
        ldy #21
        lda (rX),y
        ; b6:65CB CMPA #$06
        cmp #$06
        ; b6:65CD BNE b6_loc_65E3
        bne b6_loc_65E3
        ; b6:65CF LDA #$FA ; 오른쪽을 봄: 오른쪽으로 6 픽셀
        lda #$FA
        ; b6:65D1 LDB <<-3,X ; 바라보는 방향, b7 = 왼쪽
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sta z:rB
        sax
        ; b6:65D3 BPL b6_loc_65DF
        bpl b6_loc_65DF
        ; b6:65D5 LDA #$04 ; 왼쪽을 봄: 왼쪽으로 4 픽셀
        lda #$04
        ; b6:65D7 LDB <<5,X
        tax
        ldy #5
        lda (rX),y
        sta z:rB
        sax
        ; b6:65D9 ANDB #$02 ; 빔
        tax
        lda z:rB
        and #$02
        sta z:rB
        sax
        ; b6:65DB BEQ b6_loc_65DF
        beq b6_loc_65DF
        ; b6:65DD LDA #$FF ; 빔: 오른쪽으로 1 픽셀
        lda #$FF
b6_loc_65DF:
        ; b6:65DF ADDA <<-$0C,Y
        tax
        clc
        lda z:rY
        adc #<(-12)
        sta z:rP
        lda z:rY+1
        adc #>(-12)
        sta z:rP+1
        txa
        clc
        adc (rP)
        ; b6:65E1 STA <<-$0C,Y
        tax
        clc
        lda z:rY
        adc #<(-12)
        sta z:rP
        lda z:rY+1
        adc #>(-12)
        sta z:rP+1
        txa
        sta (rP)
b6_loc_65E3:
        ; b6:65E3 LDD ,Y ; x도 똑같이
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        ; b6:65E5 LSLB
        asl z:rB
        ; b6:65E6 ROLA
        rol a
        ; b6:65E7 LSLB
        asl z:rB
        ; b6:65E8 ROLA
        rol a
        ; b6:65E9 LSLB
        asl z:rB
        ; b6:65EA ROLA
        rol a
        ; b6:65EB ADDA <<-$0A,X
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        clc
        adc (rP)
        ; b6:65ED LDB <<-$0F,X ; 플레이어 상태
        tax
        clc
        lda z:rX
        adc #<(-15)
        sta z:rP
        lda z:rX+1
        adc #>(-15)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sta z:rB
        sax
        ; b6:65EF CMPB #$02
        ldx z:rB
        cpx #$02
        ; b6:65F1 BEQ b6_loc_65F7 ; 엎드림, 또는 (다음 검사) 물속
        beq b6_loc_65F7
        ; b6:65F3 CMPB #$03
        ldx z:rB
        cpx #$03
        ; b6:65F5 BNE b6_loc_65F9
        bne b6_loc_65F9
b6_loc_65F7:
        ; b6:65F7 ADDA #$12 ; 총이 18 픽셀 더 낮음
        clc
        adc #$12
b6_loc_65F9:
        ; b6:65F9 LDB <<5,X
        tax
        ldy #5
        lda (rX),y
        sta z:rB
        sax
        ; b6:65FB ANDB #$02 ; 레이저와 스프레드: 4 픽셀 더 높음
        tax
        lda z:rB
        and #$02
        sta z:rB
        sax
        ; b6:65FD BEQ b6_loc_6601
        beq b6_loc_6601
        ; b6:65FF ADDA #$FC ; 4 픽셀 더 높음
        clc
        adc #$FC
b6_loc_6601:
        ; b6:6601 STA <<-$0A,Y
        tax
        clc
        lda z:rY
        adc #<(-10)
        sta z:rP
        lda z:rY+1
        adc #>(-10)
        sta z:rP+1
        txa
        sta (rP)
        ; b6:6603 RTS
        rts
