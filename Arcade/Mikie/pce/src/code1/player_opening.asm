; CODE1: 아케이드 코드 6DEC - 6F6B 를 옮긴 것(원본: src/main/player_opening.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- open_push: 오프닝 3단계. 주인공이 학생을 세 번 밀어 의자에서 떨어뜨린다
; 32프레임이 한 번의 밀기다. 끝에서 check_konami_nam(복제 방지)으로 이어진다.
open_push:
        ; 6DEC LDX #obj0_ix
        ldx #<(obj0_ix)
        stx z:rX
        ldx #>(obj0_ix)
        stx z:rX+1
        ; 6DEF LDA open_timer2 ; 밀기 한 번 안에서 지난 프레임 수
        lda a:open_timer2
        ; 6DF2 INC open_timer2
        inc a:open_timer2
        ; 6DF5 CMPA #$10 ; 16프레임째: 부딪히는 순간
        cmp #$10
        ; 6DF7 BNE open_push_back
        bne open_push_back
        ; 6DF9 LDD #$2930 ; 주인공이 부딪히는 그림 (타일 $29/$21)
        ldx #$30
        stx z:rB
        lda #$29
        ; 6DFC STD <<-8,X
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
        ; 6DFE LDA #$21 ; 위쪽 타일. 속성 $30은 그대로
        lda #$21
        ; 6E00 STD <$20,X
        ldy #32
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; 6E03 LDD #$CFD2 ; 학생이 밀린 그림 (타일 $CF/$D2)
        ldx #$D2
        stx z:rB
        lda #$CF
        ; 6E06 STA obj2_tile ; 아래쪽
        sta a:obj2_tile
        ; 6E09 STB obj2_tile2 ; 위쪽
        ldx z:rB
        stx a:obj2_tile2
        ; 6E0C INC obj2_x ; 학생이 1픽셀 밀려난다
        inc a:obj2_x
        ; 6E0F INC obj2_x2
        inc a:obj2_x2
        ; 6E12 JSR snd_push_student ; 부딪히는 소리(사운드 4)
        jsr snd_push_student
        ; 6E15 BRA open_push_end ; 검사로
        jmp open_push_end
open_push_back:
        ; 6E17 CMPA #$20 ; 32프레임째: 물러난 자세
        cmp #$20
        ; 6E19 BNE open_push_end
        beq *+5
        jmp open_push_end
        ; 6E1B LDD #$2B10 ; 타일 $2B/$23, 속성 $10
        ldx #$10
        stx z:rB
        lda #$2B
        ; 6E1E STD <<-8,X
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
        ; 6E20 LDA #$23 ; 위쪽 타일
        lda #$23
        ; 6E22 STD <$20,X
        ldy #32
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; 6E25 LDD #$CEC6 ; 학생은 원래 앉은 그림 (타일 $CE/$C6)
        ldx #$C6
        stx z:rB
        lda #$CE
        ; 6E28 STA obj2_tile
        sta a:obj2_tile
        ; 6E2B STB obj2_tile2
        ldx z:rB
        stx a:obj2_tile2
        ; 6E2E CLR open_timer2 ; 다음 밀기를 위해 처음부터 센다
        stz a:open_timer2
        ; 6E31 INC open_repeat ; 밀어낸 횟수
        inc a:open_repeat
        ; 6E34 LDA open_repeat
        lda a:open_repeat
        ; 6E37 CMPA #$03 ; 세 번 밀었나?
        cmp #$03
        ; 6E39 BNE open_push_end
        bne open_push_end
        ; 6E3B LDD #$D150 ; 학생이 바닥에 쓰러진 그림 (타일 $D1/$D0, 속성 $50)
        ldx #$50
        stx z:rB
        lda #$D1
        ; 6E3E STD obj2_tile ; 왼쪽 반
        sta a:obj2_tile
        ldx z:rB
        stx a:obj2_tile+1
        ; 6E41 LDA #$D0
        lda #$D0
        ; 6E43 STD obj2_tile2 ; 오른쪽 반
        sta a:obj2_tile2
        ldx z:rB
        stx a:obj2_tile2+1
        ; 6E46 LDA obj2_x ; 의자 오른쪽으로 16픽셀 떨어진다
        lda a:obj2_x
        ; 6E49 ADDA #$10 ; 의자 폭만큼
        clc
        adc #$10
        ; 6E4B STA obj2_x
        sta a:obj2_x
        ; 6E4E ADDA #$10 ; 누운 그림이라 두 스프라이트를 옆으로 나란히 둔다
        clc
        adc #$10
        ; 6E50 STA obj2_x2
        sta a:obj2_x2
        ; 6E53 LDA obj2_y ; 의자 높이만큼
        lda a:obj2_y
        ; 6E56 SUBA #$08 ; 8픽셀 아래로
        sec
        sbc #$08
        ; 6E58 STA obj2_y
        sta a:obj2_y
        ; 6E5B STA obj2_y2 ; 두 스프라이트의 높이가 같다
        sta a:obj2_y2
        ; 6E5E INC <game_state ; 다음 단계로
        inc a:game_state
        ; 6E60 LDD #$0000 ; 장면 카운터 초기화
        stz z:rB
        lda #$00
        ; 6E63 STD open_timer
        sta a:open_timer
        ldx z:rB
        stx a:open_timer+1
        ; 6E66 STD open_repeat
        sta a:open_repeat
        ldx z:rB
        stx a:open_repeat+1
open_push_end:
        ; 6E69 JSR students_step ; 앉은 객체들의 공통 움직임 처리
        jsr students_step

; ---- check_konami_nam: 복제 방지. 화면의 "KONAMI" 가운데 N, A, M의 타일 합이 $4C인지 본다
; 다르면 데이터인 $D791(학생 초기값 표)로 뛰어 프로그램이 망가진다.
check_konami_nam:
        ; 6E6C LDX #scr_konami_nam ; 제목 줄에서 N이 있는 칸
        ldx #<(scr_konami_nam)
        stx z:rX
        ldx #>(scr_konami_nam)
        stx z:rX+1
        ; 6E6F LDA ,X ; N의 타일 $1E
        lda (rX)
        ; 6E71 LEAX <$20,X ; 오른쪽 다음 글자
        tay
        clc
        lda z:rX
        adc #32
        sta z:rX
        bcc L123_
        inc z:rX+1
L123_:
        tya
        ; 6E74 ADDA ,X ; A의 타일 $11
        clc
        adc (rX)
        ; 6E76 ADDA <$20,X ; M의 타일 $1D
        clc
        ldy #32
        adc (rX),y
        ; 6E79 CMPA #$4C ; $1E + $11 + $1D
        cmp #$4C
        ; 6E7B BEQ check_nam_ok ; 맞으면 정상 복귀
        beq check_nam_ok
        ; 6E7D LBSR anim_step ; 틀림: 엉뚱한 객체의 애니메이션을 건드리고
        rts
check_nam_ok:
        ; 6E83 RTS
        rts

; ---- open_walk_right: 오프닝 7단계. 숨은 입력을 판정하고 오른쪽 물건까지 73프레임 걷는다
open_walk_right:
        ; 6F1D LDA sub0_x ; 숨은 입력 횟수
        lda a:sub0_x
        ; 6F20 CMPA #$04 ; 정확히 네 번일 때만
        cmp #$04
        ; 6F22 BNE open_walk_step
        bne open_walk_step
        ; 6F24 LDA #$08 ; 다음 단계에서 문장을 7프레임 보여 주고 8프레임째에 지운다
        lda #$08
        ; 6F26 STA secret_timer
        sta a:secret_timer
open_walk_step:
        ; 6F29 LBSR check_konami_nam ; 복제 방지 검사
        jsr check_konami_nam
        ; 6F2C LDX #obj0_ix
        ldx #<(obj0_ix)
        stx z:rX
        ldx #>(obj0_ix)
        stx z:rX+1
        ; 6F2F LDA open_timer
        lda a:open_timer
        ; 6F32 INC open_timer ; 지난 프레임 수
        inc a:open_timer
        ; 6F35 CMPA #$14 ; 20프레임 뒤에는
        cmp #$14
        ; 6F37 BNE open_walk_move
        bne open_walk_move
        ; 6F39 CLR obj14_on ; 의자를 치운다
        stz a:obj14_on
open_walk_move:
        ; 6F3C INC <<-$0C,X ; 오른쪽으로 1픽셀
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        tax
        lda (rP)
        inc a
        sta (rP)
        sax
        ; 6F3E INC <$1C,X ; 위쪽 스프라이트도
        ldy #28
        tax
        lda (rX),y
        inc a
        sta (rX),y
        sax
        ; 6F41 CMPA #$48 ; 72프레임째에 도착
        cmp #$48
        ; 6F43 BNE open_walk_anim
        bne open_walk_anim
        ; 6F45 LDB #$03 ; 3 = 위쪽(뒷모습)을 보는 방향
        ldx #$03
        stx z:rB
        ; 6F47 STB <<-3,X
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; 6F49 LDU #anim_player ; 주인공 애니메이션 표
        ldx #<(anim_player)
        stx z:rU
        ldx #>(anim_player)
        stx z:rU+1
        ; 6F4C JSR anim_set
        jsr far_s_anim_set
        ; 6F4F LDD #$A059 ; 하트로 보이는 것을 오른쪽 물건 자리에 놓는다
        ldx #$59
        stx z:rB
        lda #$A0
        ; 6F52 STA obj16_x ; X = $A0
        sta a:obj16_x
        ; 6F55 STB obj16_y ; Y = $59
        ldx z:rB
        stx a:obj16_y
        ; 6F58 LDD #$9F30 ; 타일 $9F, 속성 $30
        ldx #$30
        stx z:rB
        lda #$9F
        ; 6F5B STD obj16_tile
        sta a:obj16_tile
        ldx z:rB
        stx a:obj16_tile+1
        ; 6F5E CLRA
        cla
        ; 6F5F CLRB
        stz z:rB
        ; 6F60 STD open_timer ; 장면 카운터 초기화
        sta a:open_timer
        ldx z:rB
        stx a:open_timer+1
        ; 6F63 STD open_repeat
        sta a:open_repeat
        ldx z:rB
        stx a:open_repeat+1
        ; 6F66 INC <game_state ; 다음 단계로
        inc a:game_state
open_walk_anim:
        ; 6F68 JSR anim_step ; 걷는 그림을 진행
        jsr far_s_anim_step
        ; 6F6B RTS
        rts
