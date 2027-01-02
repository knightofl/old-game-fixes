; CODE0: 아케이드 코드 6679 - 66AD 를 옮긴 것(원본: src/main/game_flow.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- anim_set: 새 애니메이션을 시작한다. X = 객체+$10, U = 포인터 표, B = 번호
; 첫 프레임을 바로 적용하기 위해 anim_step으로 이어진다.
anim_set:
        ; 6679 LSLB  ; 포인터는 2바이트
        asl z:rB
        ; 667A LDD B,U ; 프레임 열의 주소
        ldy z:rB
        lda (rU),y
        tax
        iny
        lda (rU),y
        sta z:rB
        txa
        ; 667C STD <<-6,X ; 객체 +$0A: 애니메이션 포인터
        tax
        clc
        lda z:rX
        adc #<(-6)
        sta z:rP
        lda z:rX+1
        adc #>(-6)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
        ; 667E CLR <<-4,X ; 시간을 0으로 하여 바로 첫 프레임을 읽는다
        tax
        clc
        lda z:rX
        adc #<(-4)
        sta z:rP
        lda z:rX+1
        adc #>(-4)
        sta z:rP+1
        txa
        cla
        sta (rP)

; ---- anim_step: 애니메이션을 한 프레임 진행한다. X = 객체+$10
; 프레임 형식: 타일1, 속성, 타일2, 시간. 시간의 비트 7이 1이면 뒤의 2바이트가 다음 프레임 주소(반복).
; 한 프레임은 시간+1번의 호출 동안 유지된다.
anim_step:
        ; 6680 LDB <<-4,X ; 남은 시간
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
        sta z:rB
        ; 6682 BNE loc_66AB ; 남았으면 줄이기만 한다
        beq *+5
        jmp loc_66AB
        ; 6684 LDY <<-6,X ; 다음 프레임 데이터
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
        sta z:rY+1
        ldy #1
        lda (rP),y
        sta z:rY
        ; 6687 LDD ,Y++ ; A = 첫 스프라이트 타일, B = 속성
        ldx z:rY+1
        cpx #$40
        bcs *+5
        jmp anim_null
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        inc z:rY
        bne L71_
        inc z:rY+1
L71_:
        inc z:rY
        bne L72_
        inc z:rY+1
L72_:
        ; 6689 STA <<-8,X ; +8: 타일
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
        ; 668B LDA <<-7,X ; 색(하위 4비트)은 객체가 가진 값을 지킨다
        tax
        clc
        lda z:rX
        adc #<(-7)
        sta z:rP
        lda z:rX+1
        adc #>(-7)
        sta z:rP+1
        txa
        lda (rP)
        ; 668D ANDA #$0F
        and #$0F
        ; 668F STA <<-7,X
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
        ; 6691 ANDB #$F0 ; 뒤집기와 타일 비트만 데이터에서 가져온다
        lda z:rB
        and #$F0
        sta z:rB
        ; 6693 ORB <<-7,X
        tax
        clc
        lda z:rX
        adc #<(-7)
        sta z:rP
        lda z:rX+1
        adc #>(-7)
        sta z:rP+1
        txa
        lda z:rB
        ora (rP)
        sta z:rB
        ; 6695 STB <<-7,X ; +9: 합친 속성
        tax
        clc
        lda z:rX
        adc #<(-7)
        sta z:rP
        lda z:rX+1
        adc #>(-7)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; 6697 LDA ,Y+ ; 둘째 스프라이트 타일
        lda (rY)
        inc z:rY
        bne L73_
        inc z:rY+1
L73_:
        ; 6699 STD <$20,X ; +$30, +$31: 타일과 같은 속성
        ldy #32
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; 669C LDB ,Y+ ; 이 프레임의 시간
        lda (rY)
        sta z:rB
        inc z:rY
        bne L74_
        inc z:rY+1
L74_:
        ldx z:rB
        ; 669E BPL loc_66A5 ; 비트 7이 0이면 다음 데이터가 이어진다
        bpl loc_66A5
        ; 66A0 LDY ,Y++ ; 반복할 프레임의 주소
        lda (rY)
        sta z:rT
        ldy #1
        lda (rY),y
        sta z:rY
        lda z:rT
        sta z:rY+1
        ; 66A3 ANDB #$7F ; 시간 값만 남긴다
        lda z:rB
        and #$7F
        sta z:rB
loc_66A5:
        ; 66A5 STB <<-4,X ; +$0C: 남은 시간
        tax
        clc
        lda z:rX
        adc #<(-4)
        sta z:rP
        lda z:rX+1
        adc #>(-4)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; 66A7 STY <<-6,X ; +$0A: 다음에 읽을 곳
        tax
        clc
        lda z:rX
        adc #<(-6)
        sta z:rP
        lda z:rX+1
        adc #>(-6)
        sta z:rP+1
        txa
        lda z:rY+1
        sta (rP)
        lda z:rY
        ldy #1
        sta (rP),y
        ; 66AA RTS
        rts
loc_66AB:
        ; 66AB DEC <<-4,X ; 1프레임 지남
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
        ; 66AD RTS
        rts
