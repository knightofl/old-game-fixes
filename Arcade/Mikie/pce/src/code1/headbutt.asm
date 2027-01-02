; CODE1: 아케이드 코드 93FD - 97F4 를 옮긴 것(원본: src/main/headbutt.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- secret_room4_near: 방 4의 숨은 보너스 자리 앞에 오면 효과음을 한 번 낸다
; 매 프레임 불린다($C0F3). 자리의 X는 회차마다 다르다(secret_room4_x). 자리를 떠나면 다시 울릴 수 있다.
secret_room4_near:
        ; 93FD LDX #obj0_ix ; X = 주인공
        ldx #<(obj0_ix)
        stx z:rX
        ldx #>(obj0_ix)
        stx z:rX+1
        ; 9400 LDA <stage ; 방 4만
        lda a:stage
        ; 9402 CMPA #$04
        cmp #$04
        ; 9404 BNE secret_near_reset
        bne secret_near_reset
        ; 9406 LDA <<-$0A,X ; 위쪽 벽 가까이(Y $A5 이상)에 있어야 한다
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        lda (rP)
        ; 9408 CMPA #$A5
        cmp #$A5
        ; 940A BCS secret_near_reset
        bcc secret_near_reset
        ; 940C LDA <loops_done ; 회차 0-3에 따라
        lda a:loops_done
        ; 940E ANDA #$03 ; 네 가지를 되풀이
        and #$03
        ; 9410 LDU #secret_room4_x ; 숨은 자리의 X가 바뀐다
        ldx #<(secret_room4_x)
        stx z:rU
        ldx #>(secret_room4_x)
        stx z:rU+1
        ; 9413 LDA A,U ; 자리의 X
        tay
        lda (rU),y
        ; 9415 SUBA <<-$0C,X ; 좌우 5픽셀 이내
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        sec
        sbc (rP)
        ; 9417 ADDA #$05
        clc
        adc #$05
        ; 9419 CMPA #$0A
        cmp #$0A
        ; 941B BHI secret_near_reset
        beq L347_
        bcs secret_near_reset
L347_:
        ; 941D LDA <secret_flags ; 이미 얻었으면 울리지 않는다
        lda a:secret_flags
        ; 941F BITA #$20
        bit #$20
        ; 9421 BNE secret_near_reset
        bne secret_near_reset
        ; 9423 LDA secret_near ; 이미 울렸으면 떠날 때까지 조용히
        lda a:secret_near
        ; 9426 BNE secret_near_rts
        bne secret_near_rts
        ; 9428 INC secret_near ; 울렸다고 표시
        inc a:secret_near
        ; 942B JSR snd_secret_near ; 힌트 효과음 (사운드 $26)
        jsr snd_secret_near
secret_near_rts:
        ; 942E RTS
        rts
secret_near_reset:
        ; 942F CLR secret_near ; 자리를 벗어났다
        stz a:secret_near
        ; 9432 RTS
        rts

; ---- hip_bump: 주인공 상태 8. 옆에 앉은 학생을 엉덩이로 밀어 의자에서 떨어뜨린다 (방 0)
; X = 주인공, B = pad. 첫 프레임($19 카운터 0)에 모든 일을 하고 16프레임 동안 자세를 유지한다.
; 학생(U) 필드: +$15 생김새 종류, +$13 한 번에 밀리는 거리(16비트), +$20 떨어지는 X 한계, +$23 밀려남, +$24 점수를 이미 줌.
; 학생은 밀 때마다 조금씩 움직이고, 한계를 넘으면 의자에서 떨어진다.
; 점수는 책상 줄에 따라 다르고(뒤쪽 = 위쪽 줄이 높다) 학생마다 한 번뿐이다.
hip_bump:
        ; 957C LDA <<9,X ; 첫 프레임인가
        ldy #9
        lda (rX),y
        ; 957E LBNE hip_hold ; 자세 유지 중
        beq *+5
        jmp hip_hold
        ; 9582 LDA #$29 ; 엉덩이를 내민 아래쪽 타일
        lda #$29
        ; 9584 STA <<-8,X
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
        ; 9586 LDA #$21 ; 위쪽 타일
        lda #$21
        ; 9588 STA <$20,X
        ldy #32
        sta (rX),y
        ; 958B LDU #$F804 ; 왼쪽이면 X -8, Y +4
        ldx #$04
        stx z:rU
        ldx #$F8
        stx z:rU+1
        ; 958E LDA #$10 ; 속성(색 0, 좌우 방향)
        lda #$10
        ; 9590 BITB #$01 ; 왼쪽 입력인가
        tax
        lda z:rB
        and #$01
        sax
        ; 9592 BNE hip_pose
        bne hip_pose
        ; 9594 LDU #$0804 ; 오른쪽이면 X +8, Y +4
        ldx #$04
        stx z:rU
        ldx #$08
        stx z:rU+1
        ; 9597 LDA #$30
        lda #$30
hip_pose:
        ; 9599 STU sec_frames ; X, Y 이동량을 한꺼번에 저장
        ldx z:rU
        stx a:sec_frames+1
        ldx z:rU+1
        stx a:sec_frames
        ; 959C STA <<-7,X ; 두 스프라이트의 속성
        tax
        clc
        lda z:rX
        adc #<(-7)
        sta z:rP
        lda z:rX+1
        adc #>(-7)
        sta z:rP+1
        txa
        sta (rP)
        ; 959E STA <$21,X
        ldy #33
        sta (rX),y
        ; 95A1 LDA <<-$0C,X ; 학생 쪽으로 8픽셀 다가간다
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
        ; 95A3 ADDA sec_frames
        clc
        adc a:sec_frames
        ; 95A6 STA <<-$0C,X ; 두 스프라이트의 X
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
        ; 95A8 STA <$1C,X
        ldy #28
        sta (rX),y
        ; 95AB JSR snd_push_student ; 엉덩이 미는 효과음 (사운드 4)
        jsr snd_push_student
        ; 95AE LDA <stage ; 방 2에는
        lda a:stage
        ; 95B0 CMPA #$02
        cmp #$02
        ; 95B2 LBEQ hip_check_desk ; 밀 학생이 없다
        bne *+5
        jmp hip_check_desk
        ; 95B6 JSR find_student ; 가까운 학생을 찾아 U로
        jsr find_student
        ; 95B9 LBCC hip_check_desk ; 없으면 헛동작
        bcs *+5
        jmp hip_check_desk
        ; 95BD LDA <$23,U ; 이미 밀려난 학생이면
        ldy #35
        lda (rU),y
        ; 95C0 LBNE hip_check_desk ; 헛동작
        beq *+5
        jmp hip_check_desk
        ; 95C4 LDA <$15,U ; 학생의 생김새: 짝수 / 1 / 3
        ldy #21
        lda (rU),y
        ; 95C7 BITA #$01
        bit #$01
        ; 95C9 BEQ hip_type_even ; 짝수
        beq hip_type_even
        ; 95CB CMPA #$03 ; 종류 3인가
        cmp #$03
        ; 95CD BEQ hip_type3
        beq hip_type3
        ; 95CF LDD #$8BC8 ; 종류 1의 버티는 모양
        ldx #$C8
        stx z:rB
        lda #$8B
        ; 95D2 BRA hip_push_pose
        bra hip_push_pose
hip_type3:
        ; 95D4 LDD #$CFD2 ; 종류 3의 버티는 모양
        ldx #$D2
        stx z:rB
        lda #$CF
        ; 95D7 BRA hip_push_pose
        bra hip_push_pose
hip_type_even:
        ; 95D9 LDD #$88C0 ; 짝수 종류의 버티는 모양
        ldx #$C0
        stx z:rB
        lda #$88
hip_push_pose:
        ; 95DC STA <<8,U ; 아래 타일
        ldy #8
        sta (rU),y
        ; 95DE STB <$30,U ; 위 타일
        lda z:rB
        ldy #48
        sta (rU),y
        ; 95E1 LDA #$0F ; 15프레임 동안 이 모양을 유지
        lda #$0F
        ; 95E3 STA <<$0C,U
        ldy #12
        sta (rU),y
        ; 95E5 LDA <<9,U ; 색만 남기고
        ldy #9
        lda (rU),y
        ; 95E7 ANDA #$0F
        and #$0F
        ; 95E9 STA <<9,U
        ldy #9
        sta (rU),y
        ; 95EB LDA #$70 ; 방향 비트를 새로 넣는다
        lda #$70
        ; 95ED LDB <<-3,X ; 오른쪽으로 미는가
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
        ; 95EF BEQ hip_push_attr
        beq hip_push_attr
        ; 95F1 LDA #$50 ; 왼쪽으로 밀 때의 속성
        lda #$50
hip_push_attr:
        ; 95F3 ORA <<9,U
        ldy #9
        ora (rU),y
        ; 95F5 STA <<9,U
        ldy #9
        sta (rU),y
        ; 95F7 STA <$31,U ; 두 스프라이트 모두
        ldy #49
        sta (rU),y
        ; 95FA LDA <<-3,X ; 미는 방향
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
        ; 95FC BNE hip_push_left
        bne hip_push_left
        ; 95FE LDD <<4,U ; 오른쪽으로 민다
        ldy #5
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; 9600 ADDD <$13,U ; 학생별 이동 거리만큼
        tax
        clc
        lda z:rB
        ldy #20
        adc (rU),y
        sta z:rB
        txa
        dey
        adc (rU),y
        ; 9603 STD <<4,U
        ldy #4
        sta (rU),y
        tax
        lda z:rB
        iny
        sta (rU),y
        sax
        ; 9605 STD <$2C,U ; 두 번째 스프라이트도
        ldy #44
        sta (rU),y
        tax
        lda z:rB
        iny
        sta (rU),y
        sax
        ; 9608 SUBA #$04 ; 4픽셀 여유를 두고
        sec
        sbc #$04
        ; 960A CMPA <$20,U ; 의자 끝을 넘었는가
        ldy #32
        cmp (rU),y
        ; 960D LBCS hip_check_desk ; 아직 버틴다
        bcs *+5
        jmp hip_check_desk
        ; 9611 BRA hip_knock_off ; 떨어졌다
        bra hip_knock_off
hip_push_left:
        ; 9613 LDD <<4,U ; 왼쪽으로 민다
        ldy #5
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; 9615 SUBD <$13,U
        tax
        sec
        lda z:rB
        ldy #20
        sbc (rU),y
        sta z:rB
        txa
        dey
        sbc (rU),y
hip_push_left_set:
        ; 9618 STD <<4,U
        ldy #4
        sta (rU),y
        tax
        lda z:rB
        iny
        sta (rU),y
        sax
        ; 961A STD <$2C,U
        ldy #44
        sta (rU),y
        tax
        lda z:rB
        iny
        sta (rU),y
        sax
        ; 961D ADDA #$04 ; 4픽셀 여유를 두고
        clc
        adc #$04
        ; 961F CMPA <$20,U ; 의자 왼쪽 끝을 넘었는가
        ldy #32
        cmp (rU),y
        ; 9622 BHI hip_check_desk ; 아직 버틴다
        beq L352_
        bcc *+5
        jmp hip_check_desk
L352_:
hip_knock_off:
        ; 9624 LDA <<-3,X ; 떨어지는 방향을 기억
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
        ; 9626 STA <$1A,U
        ldy #26
        sta (rU),y
        ; 9629 LDD #student_slide_path ; 떨어지는 움직임 데이터 $DA79 (X, Y 이동량 열)
        ldx #<(student_slide_path)
        stx z:rB
        lda #>(student_slide_path)
        ; 962C STD <$1B,U
        ldy #27
        sta (rU),y
        lda z:rB
        iny
        sta (rU),y
        ; 962F LDA <$15,U ; 생김새에 따라 떨어진 모양을 고른다
        ldy #21
        lda (rU),y
        ; 9632 BITA #$01
        bit #$01
        ; 9634 BEQ hip_fall_type_even
        beq hip_fall_type_even
        ; 9636 CMPA #$03
        cmp #$03
        ; 9638 BEQ hip_fall_type3
        beq hip_fall_type3
        ; 963A LDD #$9A99 ; 종류 1
        ldx #$99
        stx z:rB
        lda #$9A
        ; 963D BRA hip_fall_pose
        bra hip_fall_pose
hip_fall_type3:
        ; 963F LDD #$D1D0 ; 종류 3
        ldx #$D0
        stx z:rB
        lda #$D1
        ; 9642 BRA hip_fall_pose
        bra hip_fall_pose
hip_fall_type_even:
        ; 9644 LDD #$9291 ; 짝수 종류
        ldx #$91
        stx z:rB
        lda #$92
hip_fall_pose:
        ; 9647 STA <<8,U ; 아래 타일
        ldy #8
        sta (rU),y
        ; 9649 STB <$30,U ; 위 타일
        lda z:rB
        ldy #48
        sta (rU),y
        ; 964C LDA <<9,U ; 색만 남기고
        ldy #9
        lda (rU),y
        ; 964E ANDA #$0F
        and #$0F
        ; 9650 STA <<9,U
        ldy #9
        sta (rU),y
        ; 9652 LDA #$70 ; 왼쪽으로 떨어질 때
        lda #$70
        ; 9654 LDB <<-3,X ; 방향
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
        ; 9656 BNE hip_fall_attr
        bne hip_fall_attr
        ; 9658 LDA #$50 ; 오른쪽으로 떨어질 때 (버틸 때와 반대쪽을 본다)
        lda #$50
hip_fall_attr:
        ; 965A ORA <<9,U
        ldy #9
        ora (rU),y
        ; 965C STA <<9,U
        ldy #9
        sta (rU),y
        ; 965E STA <$31,U ; 두 스프라이트 모두
        ldy #49
        sta (rU),y
        ; 9661 LDA #$01 ; 밀려났다. 당분간 다시 밀 수 없다
        lda #$01
        ; 9663 STA <$23,U
        ldy #35
        sta (rU),y
        ; 9666 STA bump_flag ; ? 용도 미확인
        sta a:bump_flag
        ; 9669 CLR <$16,U ; 앉아 있음 표시를 지운다
        ldy #22
        cla
        sta (rU),y
        ; 966C LDA <visits_room0 ; 방 0에 들어온 횟수
        lda a:visits_room0
        ; 966E CMPA #$02 ; 두 번째 방문부터는 점수를 주지 않는다
        cmp #$02
        ; 9670 BCC hip_fall_sound
        bcs hip_fall_sound
        ; 9672 LDA <$24,U ; 이 학생으로 이미 점수를 받았으면
        ldy #36
        lda (rU),y
        ; 9675 BNE hip_fall_sound ; 다시 주지 않는다
        bne hip_fall_sound
        ; 9677 INC <$24,U ; 받았다고 표시
        ldy #36
        lda (rU),y
        inc a
        sta (rU),y
        ; 967A LDA <<4,U ; 점수 위치: 학생 머리 위
        ldy #4
        lda (rU),y
        ; 967C LDB <<6,U
        tax
        ldy #6
        lda (rU),y
        sta z:rB
        sax
        ; 967E ADDB #$20 ; 32픽셀 위
        tax
        lda z:rB
        clc
        adc #$20
        sta z:rB
        sax
        ; 9680 TFR D,U
        ldx z:rB
        stx z:rU
        sta z:rU+1
        ; 9682 LDA #$03 ; 맨 윗줄은 종류 3 = 800점
        lda #$03
        ; 9684 CMPB #$80 ; 점수 위치 Y로 줄을 구분
        ldx z:rB
        cpx #$80
        ; 9686 BHI hip_award
        beq L353_
        bcs hip_award
L353_:
        ; 9688 LDA #$02 ; 가운데 줄은 종류 2 = 600점
        lda #$02
        ; 968A CMPB #$58
        ldx z:rB
        cpx #$58
        ; 968C BHI hip_award
        beq L354_
        bcs hip_award
L354_:
        ; 968E LDA #$01 ; 아랫줄은 종류 1 = 400점
        lda #$01
hip_award:
        ; 9690 JSR award_points
        jsr award_points
hip_fall_sound:
        ; 9693 JSR snd_knock_away ; 떨어지는 효과음 (사운드 5)
        jsr snd_knock_away
        ; 9696 BRA hip_step_back
        bra hip_step_back
hip_check_desk:
        ; 9698 JSR check_furniture ; 다가간 자리가 책상과 겹치는가
        jsr far_s_check_furniture
        ; 969B BCC hip_raise ; 겹치지 않으면 그대로
        bcc hip_raise
hip_step_back:
        ; 969D LDA #$08 ; 왼쪽을 보면 오른쪽으로 8
        lda #$08
        ; 969F LDB <<-3,X ; 방향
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
        ; 96A1 CMPB #$00
        ldx z:rB
        cpx #$00
        ; 96A3 BNE hip_back_x
        bne hip_back_x
        ; 96A5 LDA #$F8 ; 오른쪽을 보면 왼쪽으로 8: 다가간 만큼 되돌린다
        lda #$F8
hip_back_x:
        ; 96A7 ADDA <<-$0C,X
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
        ; 96A9 STA <<-$0C,X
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
        ; 96AB STA <$1C,X ; 두 번째 스프라이트도
        ldy #28
        sta (rX),y
hip_raise:
        ; 96AE LDA <<-$0A,X
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        lda (rP)
        ; 96B0 ADDA sec_count ; 몸을 4픽셀 올린다
        clc
        adc a:sec_count
        ; 96B3 STA <<-$0A,X ; 새 높이를 쓴다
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
        ; 96B5 ADDA #$10 ; 두 번째 스프라이트는 16픽셀 위
        clc
        adc #$10
        ; 96B7 STA <$1E,X
        ldy #30
        sta (rX),y
        ; 96BA BRA hip_count
        bra hip_count
hip_hold:
        ; 96BC CMPA #$10 ; 16프레임이 지났는가
        cmp #$10
        ; 96BE BCS hip_count ; 아직이면 세기만 한다
        bcc hip_count
        ; 96C0 LDB <<-3,X ; 끝나면 걷는 모양으로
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
        ; 96C2 LDU #anim_player ; 걷는 동작 표
        ldx #<(anim_player)
        stx z:rU
        ldx #>(anim_player)
        stx z:rU+1
        ; 96C5 JSR anim_set
        jsr far_s_anim_set
        ; 96C8 CLR <<-$0F,X ; 주인공 상태를 0(보통)으로
        tax
        clc
        lda z:rX
        adc #<(-15)
        sta z:rP
        lda z:rX+1
        adc #>(-15)
        sta z:rP+1
        txa
        cla
        sta (rP)
        ; 96CA LDA <<-$0A,X
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        lda (rP)
        ; 96CC SUBA #$04 ; 올렸던 4픽셀을 되돌린다
        sec
        sbc #$04
        ; 96CE STA <<-$0A,X ; 새 높이를 쓴다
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
        ; 96D0 ADDA #$10 ; 두 번째 스프라이트
        clc
        adc #$10
        ; 96D2 STA <$1E,X
        ldy #30
        sta (rX),y
hip_count:
        ; 96D5 INC <<9,X ; 자세 유지 프레임 수
        ldy #9
        lda (rX),y
        inc a
        sta (rX),y
        ; 96D7 RTS
        rts

; ---- award_points: 점수를 더하고 그 자리에 점수 글자를 128프레임 동안 띄운다
; A = 점수 종류, U = 좌표(상위 X, 하위 Y).
; 종류 0 = 200, 1 = 400, 2 = 600, 3 = 800, 4 = 1000, 5 = 1200, 6 = 1500, 7 = 5000, 8 = 2000, 9 = 3000, $0A = 100점 (작업 4의 표 $D33F에서 확인).
; 글자는 sub6-sub8 세 자리를 돌려 쓴다. 자리가 없으면 점수만 더한다.
; sub8은 숨은 보너스 물건도 쓰므로, 점수를 먼저 띄우는 방 2에서는 글자와 물건이 같은 자리를 쓸 수 있다.
award_points:
        ; 96D8 PSHS A ; 점수 종류를 보관
        pha
        ; 96DA LDY #popup_on ; 점수 글자 자리
        ldx #<(popup_on)
        stx z:rY
        ldx #>(popup_on)
        stx z:rY+1
        ; 96DE LDB #$03 ; 3개
        ldx #$03
        stx z:rB
award_find:
        ; 96E0 LDA ,Y ; 비어 있는가
        lda (rY)
        ; 96E2 BEQ award_popup
        beq award_popup
        ; 96E4 LEAY <$20,Y ; 다음 자리
        tay
        clc
        lda z:rY
        adc #32
        sta z:rY
        bcc L355_
        inc z:rY+1
L355_:
        tya
        ; 96E7 DECB
        dec z:rB
        ; 96E8 BNE award_find
        bne award_find
        ; 96EA PULS B ; 빈자리가 없다. 점수만 준다
        plx
        stx z:rB
        ; 96EC BRA award_task
        bra award_task
award_popup:
        ; 96EE INC ,Y ; 자리를 쓴다
        lda (rY)
        inc a
        sta (rY)
        ; 96F0 TFR U,D ; 좌표를 풀어
        ldx z:rU
        stx z:rB
        lda z:rU+1
        ; 96F2 STA <<4,Y ; X
        ldy #4
        sta (rY),y
        ; 96F4 STB <<6,Y ; Y
        lda z:rB
        ldy #6
        sta (rY),y
        ; 96F6 PULS B ; 점수 종류
        plx
        stx z:rB
        ; 96F8 TFR B,A
        lda z:rB
        ; 96FA LDU #popup_tiles ; 종류별 글자 타일
        ldx #<(popup_tiles)
        stx z:rU
        ldx #>(popup_tiles)
        stx z:rU+1
        ; 96FD LDA A,U
        tay
        lda (rU),y
        ; 96FF STA <<8,Y ; 타일
        ldy #8
        sta (rY),y
        ; 9701 LDA #$70 ; 속성 $70
        lda #$70
        ; 9703 STA <<9,Y
        ldy #9
        sta (rY),y
        ; 9705 LDA #$80 ; 128프레임 뒤에 사라진다
        lda #$80
        ; 9707 STA <$12,Y ; 남은 표시 시간
        ldy #18
        sta (rY),y
award_task:
        ; 970A INCB  ; 작업 인자는 종류 + 1
        inc z:rB
        ; 970B LDA #$04 ; 작업 4 = 점수 더하기
        lda #$04
        ; 970D JMP post_task
        jmp far_s_post_task

; ---- last_heart_students: 하트가 하나 남으면 밀려났던 학생들을 모두 다시 밀 수 있게 한다
; 매 프레임 불린다($C0F0). $31F6 = 이 방의 하트 수 + 1, $31F5 = 찾은 수 + 1 ($8D1F에서 계산).
last_heart_students:
        ; 9710 LDA heart_goal
        lda a:heart_goal
        ; 9713 SUBA rank_row ; 남은 하트 수
        sec
        sbc a:rank_row
        ; 9716 CMPA #$01 ; 하나 남았을 때만
        cmp #$01
        ; 9718 BNE last_heart_rts
        bne last_heart_rts
        ; 971A LDB #$09 ; 학생 9명
        ldx #$09
        stx z:rB
        ; 971C LDU #obj2_bumped ; 학생의 +$23
        ldx #<(obj2_bumped)
        stx z:rU
        ldx #>(obj2_bumped)
        stx z:rU+1
last_heart_loop:
        ; 971F LDA <<-$0D,U ; +$16: 자리에 앉아 있는가
        tax
        clc
        lda z:rU
        adc #<(-13)
        sta z:rP
        lda z:rU+1
        adc #>(-13)
        sta z:rP+1
        txa
        lda (rP)
        ; 9721 BEQ last_heart_next
        beq last_heart_next
        ; 9723 CLR ,U ; 다시 밀 수 있다
        cla
        sta (rU)
last_heart_next:
        ; 9725 LEAU <$38,U ; 다음 학생
        tay
        clc
        lda z:rU
        adc #56
        sta z:rU
        bcc L356_
        inc z:rU+1
L356_:
        tya
        ; 9728 DECB
        dec z:rB
        ; 9729 BNE last_heart_loop
        bne last_heart_loop
last_heart_rts:
        ; 972B RTS
        rts

; ---- blink_and_mark: 물건을 깜박이게 하고 보너스 표시를 옮긴다
; 앞부분: 8프레임마다 방 4의 물건 5쌍 또는 방 5의 물건 1쌍의 색을 바꾼다.
; 뒷부분: 96프레임마다 보너스 표시(sub9, 타일 $27)를 하트 자리 가운데 하나로 옮긴다.
; 표시가 있는 자리의 하트를 주우면 200점이 아니라 1000점이다($9E39, $9EFF).
blink_and_mark:
        ; 972C LDA <frame_lo ; 8프레임에 한 번
        lda a:frame_lo
        ; 972E ANDA #$07
        and #$07
        ; 9730 CMPA #$07 ; 마지막 프레임에서
        cmp #$07
        ; 9732 BNE mark_check
        bne mark_check
        ; 9734 LDA mark_attr ; 보너스 표시의 색도
        lda a:mark_attr
        ; 9737 EORA #$02 ; 두 가지를 번갈아
        eor #$02
        ; 9739 STA mark_attr ; 새 속성을 쓴다
        sta a:mark_attr
        ; 973C LDU #blink_items ; 색을 바꿀 물건 목록
        ldx #<(blink_items)
        stx z:rU
        ldx #>(blink_items)
        stx z:rU+1
        ; 973F LDA #$01 ; 방 4는 색 비트 0
        lda #$01
        ; 9741 STA <tmp_50
        sta a:tmp_50
        ; 9743 LDA <stage
        lda a:stage
        ; 9745 CMPA #$04 ; 방 4인가
        cmp #$04
        ; 9747 BNE blink_room5
        bne blink_room5
        ; 9749 LDB #$05 ; 5쌍
        ldx #$05
        stx z:rB
        ; 974B BRA item_blink_loop
        bra item_blink_loop
blink_room5:
        ; 974D CMPA #$05 ; 방 5인가
        cmp #$05
        ; 974F BNE mark_check
        bne mark_check
        ; 9751 LDB #$01 ; 1쌍
        ldx #$01
        stx z:rB
        ; 9753 INC <tmp_50 ; 방 5는 색 비트 1
        inc a:tmp_50
item_blink_loop:
        ; 9755 LDY ,U++ ; Y = 물건의 속성 주소
        lda (rU)
        sta z:rY+1
        ldy #1
        lda (rU),y
        sta z:rY
        inc z:rU
        bne L357_
        inc z:rU+1
L357_:
        inc z:rU
        bne L358_
        inc z:rU+1
L358_:
        ; 9758 LDA ,Y ; 첫 번째 스프라이트
        lda (rY)
        ; 975A EORA <tmp_50 ; 색 비트를 뒤집는다
        eor a:tmp_50
        ; 975C STA ,Y
        sta (rY)
        ; 975E LDA <$28,Y ; 두 번째 스프라이트
        ldy #40
        lda (rY),y
        ; 9761 EORA <tmp_50
        eor a:tmp_50
        ; 9763 STA <$28,Y
        ldy #40
        sta (rY),y
        ; 9766 DECB  ; 다음 물건
        dec z:rB
        ; 9767 BNE item_blink_loop
        bne item_blink_loop
mark_check:
        ; 9769 LDA mark_timer ; 보너스 표시 카운터
        lda a:mark_timer
        ; 976C CMPA #$60 ; 96프레임이 지났는가
        cmp #$60
        ; 976E BNE mark_count
        beq *+5
        jmp mark_count
        ; 9770 CLR mark_timer ; 다시 센다
        stz a:mark_timer
        ; 9773 LDA <stage ; 복도(방 1, 3)에는 없다
        lda a:stage
        ; 9775 CMPA #$01
        cmp #$01
        ; 9777 BEQ mark_rts
        beq mark_rts
        ; 9779 CMPA #$03
        cmp #$03
        ; 977B BEQ mark_rts
        beq mark_rts
        ; 977D LDB <loops_done ; 두 번째 회부터는
        ldx a:loops_done
        stx z:rB
        ; 977F BEQ mark_table
        beq mark_table
        ; 9781 ADDA #$07 ; 표의 뒤쪽 7칸을 쓴다
        clc
        adc #$07
mark_table:
        ; 9783 LSLA
        asl a
        ; 9784 LDU #mark_pos_tbl ; 방별 하트 위치표
        ldx #<(mark_pos_tbl)
        stx z:rU
        ldx #>(mark_pos_tbl)
        stx z:rU+1
        ; 9787 LDU A,U ; U = 이 방의 위치 8개
        tay
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
mark_next:
        ; 9789 INC mark_index ; 다음 자리
        inc a:mark_index
        ; 978C LDA mark_index ; 자리 번호
        lda a:mark_index
        ; 978F CMPA #$08 ; 8자리를 돌면
        cmp #$08
        ; 9791 BNE mark_place
        bne mark_place
        ; 9793 CLR mark_index ; 처음으로
        stz a:mark_index
mark_place:
        ; 9796 LDA mark_index
        lda a:mark_index
        ; 9799 LSLA
        asl a
        ; 979A LDD A,U ; A = X, B = Y
        tay
        lda (rU),y
        tax
        iny
        lda (rU),y
        sta z:rB
        txa
        ; 979C TSTA
        tax
        ; 979D BEQ mark_next ; X가 0인 칸은 쓰지 않는 자리
        beq mark_next
        ; 979F STA mark_x ; 표시의 X
        sta a:mark_x
        ; 97A2 LDA <stage ; 방 4가 아니면
        lda a:stage
        ; 97A4 CMPA #$04
        cmp #$04
        ; 97A6 BEQ mark_show
        beq mark_show
        ; 97A8 SUBB #$04 ; 4픽셀 아래
        lda z:rB
        sec
        sbc #$04
        sta z:rB
mark_show:
        ; 97AA STB mark_y ; 표시의 Y
        ldx z:rB
        stx a:mark_y
        ; 97AD LDD #$2770 ; 타일 $27, 속성 $70
        ldx #$70
        stx z:rB
        lda #$27
        ; 97B0 STD mark_tile
        sta a:mark_tile
        ldx z:rB
        stx a:mark_tile+1
        ; 97B3 LDA #$01 ; 표시를 켠다
        lda #$01
        ; 97B5 STA mark_on
        sta a:mark_on
mark_count:
        ; 97B8 INC mark_timer
        inc a:mark_timer
mark_rts:
        ; 97BB RTS
        rts

; ---- scene_hide: 단계 0. 주인공을 숨기고 두 상대를 기절시켜 멈춘다
scene_hide:
        ; 97C9 CLR <<-$10,X ; 주인공을 감춘다
        tax
        clc
        lda z:rX
        adc #<(-16)
        sta z:rP
        lda z:rX+1
        adc #>(-16)
        sta z:rP+1
        txa
        cla
        sta (rP)
        ; 97CB INC duo_step ; 다음 단계로
        inc a:duo_step
        ; 97CE LDU #obj1_ix ; 첫 번째 상대
        ldx #<(obj1_ix)
        stx z:rU
        ldx #>(obj1_ix)
        stx z:rU+1
        ; 97D1 LDA #$FF ; 멈추는 시간을 최대로. stun이 다시 정한다
        lda #$FF
        ; 97D3 STA <<-$0D,U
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
        ; 97D5 LDA <<-$0F,U ; 이미 기절했으면 그대로
        tax
        clc
        lda z:rU
        adc #<(-15)
        sta z:rP
        lda z:rU+1
        adc #>(-15)
        sta z:rP+1
        txa
        lda (rP)
        ; 97D7 CMPA #$0A
        cmp #$0A
        ; 97D9 BEQ scene_hide_2
        beq scene_hide_2
        ; 97DB JSR knock_down ; 기절시킨다
        jsr knock_down
scene_hide_2:
        ; 97DE LDU #obj13_ix ; 두 번째 상대
        ldx #<(obj13_ix)
        stx z:rU
        ldx #>(obj13_ix)
        stx z:rU+1
        ; 97E1 LDA #$FF ; 같은 처리
        lda #$FF
        ; 97E3 STA <<-$0D,U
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
        ; 97E5 LDA <<-$0F,U
        tax
        clc
        lda z:rU
        adc #<(-15)
        sta z:rP
        lda z:rU+1
        adc #>(-15)
        sta z:rP+1
        txa
        lda (rP)
        ; 97E7 CMPA #$0A ; 이미 기절했으면 그대로
        cmp #$0A
        ; 97E9 BEQ scene_freeze
        beq scene_freeze
        ; 97EB JSR knock_down
        jsr knock_down
scene_freeze:
        ; 97EE INC obj1_frozen ; 두 상대의 이동 처리를 멈춘다
        inc a:obj1_frozen
        ; 97F1 INC obj13_frozen
        inc a:obj13_frozen
        ; 97F4 RTS
        rts
