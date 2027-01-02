; CODE4: 아케이드 코드 B975 - BA2E 를 옮긴 것(원본: src/main/enemies_hall2.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- thrower_enter: 상태 1. 10프레임 동안 한 픽셀씩 화면 안으로 들어온다
thrower_enter:
        ; B975 DEC <<-$0D,X ; 다 나왔으면 조준으로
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
        dec a
        sta (rP)
        ; B977 BEQ loc_B987
        beq loc_B987
        ; B979 LDA <<-3,U ; 어느 쪽에서 나오는가
        tax
        clc
        lda z:rU
        adc #<(-3)
        sta z:rP
        lda z:rU+1
        adc #>(-3)
        sta z:rP+1
        txa
        lda (rP)
        ; B97B BEQ loc_B982
        beq loc_B982
        ; B97D DEC <<-$0C,X ; 오른쪽 끝에서 왼쪽으로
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
        dec a
        sta (rP)
        ; B97F DEC <<-$0C,U ; 든 물건도 함께
        tax
        clc
        lda z:rU
        adc #<(-12)
        sta z:rP
        lda z:rU+1
        adc #>(-12)
        sta z:rP+1
        txa
        lda (rP)
        dec a
        sta (rP)
        ; B981 RTS
        rts
loc_B982:
        ; B982 INC <<-$0C,X ; 왼쪽 끝에서 오른쪽으로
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
        inc a
        sta (rP)
        ; B984 INC <<-$0C,U
        tax
        clc
        lda z:rU
        adc #<(-12)
        sta z:rP
        lda z:rU+1
        adc #>(-12)
        sta z:rP+1
        txa
        lda (rP)
        inc a
        sta (rP)
        ; B986 RTS
        rts
loc_B987:
        ; B987 LDA #$40 ; $40프레임 동안 조준
        lda #$40
        ; B989 STA <<-$0D,X ; 조준 시간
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
        ; B98B INC <<-$0F,X ; 상태 2로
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
        inc a
        sta (rP)
        ; B98D RTS
        rts

; ---- thrown_fly: 상태 0. 화면 끝이나 정해진 장애물에 닿을 때까지 날아간다
thrown_fly:
        ; B9CA BSR thrown_move ; 이번 프레임의 이동
        jsr thrown_move
        ; B9CC LDA <<-$0C,U
        tax
        clc
        lda z:rU
        adc #<(-12)
        sta z:rP
        lda z:rU+1
        adc #>(-12)
        sta z:rP+1
        txa
        lda (rP)
        ; B9CE LDB <<-3,U ; 방향
        tax
        clc
        lda z:rU
        adc #<(-3)
        sta z:rP
        lda z:rU+1
        adc #>(-3)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sta z:rB
        sax
        ; B9D0 BNE loc_B9D8
        bne loc_B9D8
        ; B9D2 CMPA #$E8 ; 오른쪽으로: X $E8에서 끝
        cmp #$E8
        ; B9D4 BCS loc_B9DE ; 아직 끝이 아니면 장애물 검사
        bcc loc_B9DE
        ; B9D6 BRA thrown_break ; 화면 끝에 닿았다
        bra thrown_break
loc_B9D8:
        ; B9D8 CMPA #$18 ; 왼쪽으로: X $18에서 끝
        cmp #$18
        ; B9DA BHI loc_B9DE ; 아직 끝이 아니면 장애물 검사
        beq L547_
        bcs loc_B9DE
L547_:
        ; B9DC BRA thrown_break
        bra thrown_break
loc_B9DE:
        ; B9DE LDA <stage ; 방마다 물건이 걸리는 자리가 있다
        lda a:stage
        ; B9E0 CMPA #$01
        cmp #$01
        ; B9E2 BNE loc_BA0C
        beq *+5
        jmp loc_BA0C
        ; B9E4 LDX #thrown_stops_r1 ; 방 1의 장애물 세 곳
        ldx #<(thrown_stops_r1)
        stx z:rX
        ldx #>(thrown_stops_r1)
        stx z:rX+1
thrown_hit_check:
        ; B9E7 LDA #$03 ; 세 곳을 차례로 본다
        lda #$03
        ; B9E9 STA <tmp_50
        sta a:tmp_50
loc_B9EB:
        ; B9EB LDA <<-$0A,U ; 같은 높이인가
        tax
        clc
        lda z:rU
        adc #<(-10)
        sta z:rP
        lda z:rU+1
        adc #>(-10)
        sta z:rP+1
        txa
        lda (rP)
        ; B9ED CMPA <<1,X ; 장애물의 Y
        ldy #1
        cmp (rX),y
        ; B9EF BNE loc_BA05
        bne loc_BA05
        ; B9F1 LDB <<-$0C,U ; X 차이가
        tax
        clc
        lda z:rU
        adc #<(-12)
        sta z:rP
        lda z:rU+1
        adc #>(-12)
        sta z:rP+1
        txa
        lda (rP)
        sta z:rB
        ; B9F3 SUBB ,X ; 장애물의 X
        lda z:rB
        sec
        sbc (rX)
        sta z:rB
        ; B9F5 ADDB #$03 ; 3픽셀 이내인가
        lda z:rB
        clc
        adc #$03
        sta z:rB
        ; B9F7 CMPB #$06
        ldx z:rB
        cpx #$06
        ; B9F9 BHI loc_BA05 ; 아니면 다음 자리
        beq L548_
        bcs loc_BA05
L548_:
thrown_break:
        ; B9FB LDD #$40A0 ; $40프레임 동안 부딪힌 그림 $A0
        ldx #$A0
        stx z:rB
        lda #$40
        ; B9FE STA <<-$0D,U ; 부딪힌 그림을 보이는 시간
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
        ; BA00 STB <<-8,U
        tax
        clc
        lda z:rU
        adc #<(-8)
        sta z:rP
        lda z:rU+1
        adc #>(-8)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; BA02 INC <<-$0F,U ; 상태 1로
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
        inc a
        sta (rP)
        ; BA04 RTS
        rts
loc_BA05:
        ; BA05 LEAX <<2,X ; 다음 장애물
        inc z:rX
        bne L549_
        inc z:rX+1
L549_:
        inc z:rX
        bne L550_
        inc z:rX+1
L550_:
        ; BA07 DEC <tmp_50 ; 남은 자리 수
        dec a:tmp_50
        ; BA09 BNE loc_B9EB
        beq *+5
        jmp loc_B9EB
        ; BA0B RTS
        rts
loc_BA0C:
        ; BA0C LDX #thrown_stops_r3 ; 방 3의 장애물 세 곳
        ldx #<(thrown_stops_r3)
        stx z:rX
        ldx #>(thrown_stops_r3)
        stx z:rX+1
        ; BA0F BRA thrown_hit_check
        jmp thrown_hit_check

; ---- thrown_move: 물건을 진행 방향으로 옮긴다
; 보통은 프레임당 2.75픽셀. +$19가 켜지면(문에 맞은 경우, $C2EB) 5픽셀로 빨라진다.
thrown_move:
        ; BA11 LDD #$02C0 ; 속도 2.75픽셀 (8.8 고정소수점)
        ldx #$C0
        stx z:rB
        lda #$02
        ; BA14 STD <tmp_53
        sta a:tmp_53
        ldx z:rB
        stx a:tmp_53+1
        ; BA16 LDA <<9,U ; 문에 맞았는가
        ldy #9
        lda (rU),y
        ; BA18 BEQ loc_BA1F
        beq loc_BA1F
        ; BA1A LDD #$0500 ; 속도 5픽셀
        stz z:rB
        lda #$05
        ; BA1D STD <tmp_53
        sta a:tmp_53
        ldx z:rB
        stx a:tmp_53+1
loc_BA1F:
        ; BA1F LDD <<-$0C,U ; 지금 X
        tax
        clc
        lda z:rU
        adc #<(-12)
        sta z:rP
        lda z:rU+1
        adc #>(-12)
        sta z:rP+1
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
        ; BA21 TST <<-3,U ; 방향이 왼쪽이면 뺀다
        tax
        clc
        lda z:rU
        adc #<(-3)
        sta z:rP
        lda z:rU+1
        adc #>(-3)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sax
        ; BA23 BNE loc_BA2A
        bne loc_BA2A
        ; BA25 ADDD <tmp_53 ; 오른쪽으로
        tax
        clc
        lda z:rB
        adc a:tmp_53+1
        sta z:rB
        txa
        adc a:tmp_53
        ; BA27 STD <<-$0C,U ; 새 X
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
        lda z:rB
        ldy #1
        sta (rP),y
        ; BA29 RTS
        rts
loc_BA2A:
        ; BA2A SUBD <tmp_53 ; 왼쪽으로
        tax
        sec
        lda z:rB
        sbc a:tmp_53+1
        sta z:rB
        txa
        sbc a:tmp_53
        ; BA2C STD <<-$0C,U ; 새 X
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
        lda z:rB
        ldy #1
        sta (rP),y
        ; BA2E RTS
        rts
