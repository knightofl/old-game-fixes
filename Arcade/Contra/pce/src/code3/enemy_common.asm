; CODE3: 아케이드 코드 CE22 - D503 를 옮긴 것(원본: src/main/enemy_common.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 적을 만든다. 입력: A = 종류, B = 배치, 같은 쌍을 spawn_type / spawn_layout 에도. spawn_x, spawn_y.
; 출력: 캐리 설정, X = 그 기록(spawn_last 에도). 캐리 해제 = 자리 없음. U는 유지.
; 적 하나는 이웃한 슬롯 2-9개를 쓴다. 배치 0이면 둘째 슬롯은 스프라이트가 아니고 그 바이트(기록의 +8 ~ +$1F)에 변수를 담는다.
enemy_spawn:
        ; CE22 LDY #enemy_chips ; 어느 칩이 이 종류를 그리는가?
        ldx #<(enemy_chips)
        stx z:rY
        ldx #>(enemy_chips)
        stx z:rY+1
        ; CE26 LDA A,Y
        tay
        lda (rY),y
        ; CE28 BNE loc_CE88 ; 1 = 칩 1
        beq *+5
        jmp loc_CE88
        ; CE2A LDY #layout_slots ; 배치에 필요한 슬롯 수
        ldx #<(layout_slots)
        stx z:rY
        ldx #>(layout_slots)
        stx z:rY+1
        ; CE2E LDB B,Y
        ldy z:rB
        lda (rY),y
        sta z:rB
        ; CE30 STB spawn_slots
        ldx z:rB
        stx a:spawn_slots
        ; CE33 STB <tmpa2
        ldx z:rB
        stx z:tmpa2
        ; CE35 LDX #enemies ; 칩 2의 풀: 슬롯 12개
        ldx #<(enemies)
        stx z:rX
        ldx #>(enemies)
        stx z:rX+1
loc_CE38:
        ; CE38 LDA <<-$10,X ; 비었나?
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
        ; CE3A BEQ loc_CE40
        beq loc_CE40
        ; CE3C LDB <tmpa2 ; 아님: 이웃을 다시 센다
        ldx z:tmpa2
        stx z:rB
        ; CE3E BRA loc_CE70
        jmp loc_CE70
loc_CE40:
        ; CE40 DECB  ; 빈 이웃이 충분한가?
        dec z:rB
        ; CE41 BNE loc_CE70
        beq *+5
        jmp loc_CE70
loc_CE43:
        ; CE43 LDA #$03 ; X = 묶음의 마지막 슬롯, 거꾸로 채운다. 상태: 사용 중, 스프라이트 있음
        lda #$03
        ; CE45 STA <<-$10,X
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
        ; CE47 LDD spawn_type ; 모든 슬롯이 종류와 배치를 받는다
        ldx a:spawn_type+1
        stx z:rB
        lda a:spawn_type
        ; CE4A STA <<-$0F,X
        tax
        clc
        lda z:rX
        adc #<(-15)
        sta z:rP
        lda z:rX+1
        adc #>(-15)
        sta z:rP+1
        txa
        sta (rP)
        ; CE4C STB <<4,X
        lda z:rB
        ldy #4
        sta (rX),y
        ; CE4E LDA spawn_slots
        lda a:spawn_slots
        ; CE51 STA <<5,X ; 슬롯 수
        ldy #5
        sta (rX),y
        ; CE53 CLR <<-$0E,X ; 상태 0
        tax
        clc
        lda z:rX
        adc #<(-14)
        sta z:rP
        lda z:rX+1
        adc #>(-14)
        sta z:rP+1
        txa
        cla
        sta (rP)
        ; CE55 CLR <<2,X ; 플래그
        ldy #2
        cla
        sta (rX),y
        ; CE57 LDD spawn_x ; x와 그 소수부
        ldx a:spawn_x+1
        stx z:rB
        lda a:spawn_x
        ; CE5A STD <<-$0D,X
        tax
        clc
        lda z:rX
        adc #<(-13)
        sta z:rP
        lda z:rX+1
        adc #>(-13)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
        ; CE5C CLR <<-$0B,X
        tax
        clc
        lda z:rX
        adc #<(-11)
        sta z:rP
        lda z:rX+1
        adc #>(-11)
        sta z:rP+1
        txa
        cla
        sta (rP)
        ; CE5E LDD spawn_y
        ldx a:spawn_y+1
        stx z:rB
        lda a:spawn_y
        ; CE61 STA <<3,X ; b0 = y의 비트 8, 나머지 스프라이트 비트는 0
        ldy #3
        sta (rX),y
        ; CE63 STB <<-$0A,X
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
        sta (rP)
        ; CE65 CLR <<-9,X ; y의 소수부
        tax
        clc
        lda z:rX
        adc #<(-9)
        sta z:rP
        lda z:rX+1
        adc #>(-9)
        sta z:rP+1
        txa
        cla
        sta (rP)
        ; CE67 DEC <tmpa2 ; 첫 슬롯에 도달
        dec z:tmpa2
        ; CE69 BEQ loc_CE7A
        beq loc_CE7A
        ; CE6B LEAX <-$18,X ; 앞 슬롯
        tay
        sec
        lda z:rX
        sbc #24
        sta z:rX
        bcs L532_
        dec z:rX+1
L532_:
        tya
        ; CE6E BRA loc_CE43
        jmp loc_CE43
loc_CE70:
        ; CE70 LEAX <$18,X
        tay
        clc
        lda z:rX
        adc #24
        sta z:rX
        bcc L533_
        inc z:rX+1
L533_:
        tya
        ; CE73 CMPX #$1AE0 ; 칩 2 풀의 끝
        ldx z:rX+1
        cpx #$1A
        bne L534_
        ldx z:rX
        cpx #$E0
L534_:
        ; CE76 BNE loc_CE38
        beq *+5
        jmp loc_CE38
loc_CE78:
        ; CE78 CLRA  ; 캐리 해제: 실패
        cla
        clc
        ; CE79 RTS
        rts
loc_CE7A:
        ; CE7A STX spawn_last ; 호출한 쪽이 찾을 수 있게
        ldx z:rX
        stx a:spawn_last+1
        ldx z:rX+1
        stx a:spawn_last
        ; CE7D LDA spawn_layout
        lda a:spawn_layout
        ; CE80 BNE loc_CE86 ; 나머지 슬롯은 실제 부분
        bne loc_CE86
        ; CE82 LDA #$01 ; 배치 0: 둘째 슬롯은 사용 중이지만 스프라이트가 아니다
        lda #$01
        ; CE84 STA <<8,X
        ldy #8
        sta (rX),y
loc_CE86:
        ; CE86 COMA  ; 캐리 설정: 만들어짐
        eor #$FF
        sec
        ; CE87 RTS
        rts
loc_CE88:
        ; CE88 LDY #layout_slots ; 필요한 슬롯 수
        ldx #<(layout_slots)
        stx z:rY
        ldx #>(layout_slots)
        stx z:rY+1
        ; CE8C LDB B,Y
        ldy z:rB
        lda (rY),y
        sta z:rB
        ; CE8E STB spawn_slots
        ldx z:rB
        stx a:spawn_slots
        ; CE91 STB <tmpa2
        ldx z:rB
        stx z:tmpa2
        ; CE93 LDX #enemies_chip1 ; 칩 1의 풀: 슬롯 26개
        ldx #<(enemies_chip1)
        stx z:rX
        ldx #>(enemies_chip1)
        stx z:rX+1
loc_CE96:
        ; CE96 LDA <<-$10,X ; 비었나?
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
        ; CE98 BEQ loc_CE9E
        beq loc_CE9E
        ; CE9A LDB <tmpa2 ; 아님: 다시 센다
        ldx z:tmpa2
        stx z:rB
        ; CE9C BRA loc_CEA3
        bra loc_CEA3
loc_CE9E:
        ; CE9E DECB
        dec z:rB
        ; CE9F BNE loc_CEA3
        bne loc_CEA3
        ; CEA1 BRA loc_CE43 ; 찾음
        jmp loc_CE43
loc_CEA3:
        ; CEA3 LEAX <$18,X
        tay
        clc
        lda z:rX
        adc #24
        sta z:rX
        bcc L535_
        inc z:rX+1
L535_:
        tya
        ; CEA6 CMPX #$1D50 ; 풀의 끝
        ldx z:rX+1
        cpx #$1D
        bne L536_
        ldx z:rX
        cpx #$50
L536_:
        ; CEA9 BNE loc_CE96
        bne loc_CE96
        ; CEAB BRA loc_CE78
        bra loc_CE78

; 움직임 스크립트를 시작한다. 입력: U = 5바이트 단계들: 프레임, x 속도, y 속도. 끝: 0, 플래그, 포인터.
motion_script_start:
        ; D462 LDA ,U
        lda (rU)
        ; D464 STA <$1D,X ; 이 단계의 프레임 수
        ldy #29
        sta (rX),y
        ; D467 LDD <<1,U
        ldy #2
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; D469 STD <<-2,X ; x 속도
        php
        tax
        clc
        lda z:rX
        adc #<(-2)
        sta z:rP
        lda z:rX+1
        adc #>(-2)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
        plp
        ; D46B LDD <<3,U
        ldy #4
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; D46D STD ,X ; y 속도
        sta (rX)
        tax
        lda z:rB
        ldy #1
        sta (rX),y
        sax
        ; D46F LEAU <<5,U
        php
        tay
        clc
        lda z:rU
        adc #5
        sta z:rU
        bcc L578_
        inc z:rU+1
L578_:
        tya
        plp
        ; D471 STU <<6,X ; 다음 단계
        tax
        lda z:rU+1
        ldy #6
        sta (rX),y
        lda z:rU
        iny
        sta (rX),y
        txa
        ; D473 RTS
        rts

; 이 적이 만들 적들의 목록을 시작한다. 입력: U = 항목들: 지연, 종류, x 오프셋, y 오프셋(부호 있음). 지연 0이 목록을 끝낸다.
; 출력: script_event, spawn_script_step 과 같다. 첫 지연이 0이면 첫 적을 바로 만든다.
spawn_script_start:
        ; D480 CLR <script_event
        stz z:script_event
        ; D482 STU <<6,X ; 목록 안의 위치, x 가속도의 바이트를 쓴다
        lda z:rU+1
        ldy #6
        sta (rX),y
        lda z:rU
        iny
        sta (rX),y
        ; D484 LDA ,U ; 프레임 단위 지연
        lda (rU)
        ; D486 STA <$1D,X
        ldy #29
        sta (rX),y
        tax
        ; D489 BEQ loc_D49C ; 바로
        beq loc_D49C
        ; D48B RTS
        rts

; 목록이 진행되는 동안 매 프레임. 출력: script_event 0 = 대기 중, 1 = 적이 만들어짐(spawn_last), $FF = 목록이 끝남.
spawn_script_step:
        ; D48C CLR <script_event
        stz z:script_event
        clc
        ; D48E LDA <$1D,X ; 지연
        ldy #29
        lda (rX),y
        ; D491 BEQ loc_D499 ; 0 = 목록이 끝남
        beq loc_D499
        ; D493 DEC <$1D,X
        ldy #29
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; D496 BEQ loc_D49C ; 만들 때가 됨
        beq loc_D49C
        ; D498 RTS
        rts
loc_D499:
        ; D499 DEC <script_event ; $FF
        dec z:script_event
        ; D49B RTS
        rts
loc_D49C:
        ; D49C LDU <<6,X
        ldy #6
        lda (rX),y
        sta z:rU+1
        iny
        lda (rX),y
        sta z:rU
        ; D49E LDA <<1,U ; 유형
        ldy #1
        lda (rU),y
        ; D4A0 LDU #enemy_layouts ; 종류별 배치
        ldx #<(enemy_layouts)
        stx z:rU
        ldx #>(enemy_layouts)
        stx z:rU+1
        ; D4A3 LDB A,U
        tay
        tax
        lda (rU),y
        sta z:rB
        sax
        ; D4A5 STD spawn_type
        sta a:spawn_type
        ldx z:rB
        stx a:spawn_type+1
        ; D4A8 LDU <<6,X ; 다시 목록 항목
        ldy #6
        lda (rX),y
        sta z:rU+1
        iny
        lda (rX),y
        sta z:rU
        ; D4AA LDB <<2,U ; x 오프셋
        ldy #2
        lda (rU),y
        sta z:rB
        ; D4AC SEX  ; 부호 있음
        cla
        ldx z:rB
        bpl L579_
        lda #$FF
L579_:
        ; D4AD ADDD <<-$0D,X
        tax
        clc
        lda z:rX
        adc #<(-13)
        sta z:rP
        lda z:rX+1
        adc #>(-13)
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
        ; D4AF ANDA #$01 ; 9비트
        and #$01
        ; D4B1 STD spawn_x
        sta a:spawn_x
        ldx z:rB
        stx a:spawn_x+1
        ; D4B4 LDA <<3,X ; A = 속성, 그 b0 = y의 비트 8
        ldy #3
        lda (rX),y
        ; D4B6 LDB <<-$0A,X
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
        lda (rP)
        sta z:rB
        sax
        ; D4B8 STD <tmpa4
        sta z:tmpa4
        ldx z:rB
        stx z:tmpa4+1
        ; D4BA LDB <<3,U ; y 오프셋
        ldy #3
        lda (rU),y
        sta z:rB
        ; D4BC SEX
        cla
        ldx z:rB
        bpl L580_
        lda #$FF
L580_:
        ; D4BD ADDD <tmpa4
        tax
        clc
        lda z:rB
        adc z:tmpa4+1
        sta z:rB
        txa
        adc z:tmpa4
        ; D4BF ANDA #$01 ; 비트 8만 유지
        and #$01
        ; D4C1 STD spawn_y
        sta a:spawn_y
        ldx z:rB
        stx a:spawn_y+1
        ; D4C4 LDD spawn_type ; 종류와 배치
        ldx a:spawn_type+1
        stx z:rB
        lda a:spawn_type
        ; D4C7 STX <tmpa8 ; enemy_spawn 이 X를 바꾼다
        ldx z:rX
        stx z:tmpa8+1
        ldx z:rX+1
        stx z:tmpa8
        ; D4C9 JSR enemy_spawn
        jsr enemy_spawn
        ; D4CC BCS loc_D4D6 ; 만들었음
        bcs loc_D4D6
        ; D4CE LDX <tmpa8
        ldx z:tmpa8+1
        stx z:rX
        ldx z:tmpa8
        stx z:rX+1
        ; D4D0 LDA #$01 ; 빈 슬롯 없음: 다음 프레임에 다시 시도
        lda #$01
        ; D4D2 STA <$1D,X
        ldy #29
        sta (rX),y
        ; D4D5 RTS
        rts
loc_D4D6:
        ; D4D6 LDX <tmpa8
        ldx z:tmpa8+1
        stx z:rX
        ldx z:tmpa8
        stx z:rX+1
        ; D4D8 LDU <<6,X ; 다음 항목
        ldy #6
        lda (rX),y
        sta z:rU+1
        iny
        lda (rX),y
        sta z:rU
        ; D4DA LEAU <<4,U
        php
        tay
        clc
        lda z:rU
        adc #4
        sta z:rU
        bcc L581_
        inc z:rU+1
L581_:
        tya
        plp
        ; D4DC STU <<6,X
        lda z:rU+1
        ldy #6
        sta (rX),y
        lda z:rU
        iny
        sta (rX),y
        ; D4DE LDA ,U
        lda (rU)
        ; D4E0 STA <$1D,X ; 그 지연, 0이면 목록 끝
        ldy #29
        sta (rX),y
        ; D4E3 INC <script_event ; 1 = 만들어짐
        inc z:script_event
        ; D4E5 RTS
        rts

; 이 적 종류의 점수를 +2 의 플래그 b1이 가리키는 플레이어에게 준다.
enemy_score:
        ; D4F2 LDA <<2,X
        ldy #2
        lda (rX),y
        ; D4F4 LDB <<-$0F,X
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
        ; D4F6 LDU #enemy_scores ; 종류별 점수 번호
        ldx #<(enemy_scores)
        stx z:rU
        ldx #>(enemy_scores)
        stx z:rU+1
        ; D4F9 LDB B,U
        ldy z:rB
        tax
        lda (rU),y
        sta z:rB
        sax
        ; D4FB BITA #$02 ; 플레이어 2?
        bit #$02
        ; D4FD BEQ loc_D501
        beq loc_D501
        ; D4FF ORB #$80 ; 인자 b7 = 플레이어 2
        lda z:rB
        ora #$80
        sta z:rB
loc_D501:
        ; D501 LDA #$04 ; 명령 4: 점수를 더한다
        lda #$04
        ; D503 JMP cmd_add
        jmp cmd_add
