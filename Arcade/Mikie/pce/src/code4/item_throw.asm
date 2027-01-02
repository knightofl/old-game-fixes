; CODE4: 아케이드 코드 89CE - 8A1C 를 옮긴 것(원본: src/main/item_throw.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- player_caught_anim: 잡혀서 한 명을 잃을 때 쓰러지는 모습
; 잔기 상실 단계($69EE)가 매 프레임 부른다. 첫 호출에서 작은 객체를 모두 끄고 두 스프라이트를 옆으로 나란히 눕힌다.
player_caught_anim:
        ; 89CE LDA fall_timer ; 첫 호출인가
        lda a:fall_timer
        ; 89D1 BNE loc_8A16 ; 두 번째 호출부터는 애니메이션만
        beq *+5
        jmp loc_8A16
        ; 89D3 LDA #$0A ; 작은 객체 10개
        lda #$0A
        ; 89D5 STA <tmp_50
        sta a:tmp_50
        ; 89D7 LDY #sub0_on ; sub0부터
        ldx #<(sub0_on)
        stx z:rY
        ldx #>(sub0_on)
        stx z:rY+1
        ; 89DB LDA #$00
        lda #$00
loc_89DD:
        ; 89DD STA ,Y ; 객체 끄기
        sta (rY)
        ; 89DF LEAY <$20,Y ; 다음 작은 객체
        tay
        clc
        lda z:rY
        adc #32
        sta z:rY
        bcc L291_
        inc z:rY+1
L291_:
        tya
        ; 89E2 DEC <tmp_50
        dec a:tmp_50
        ; 89E4 BNE loc_89DD
        bne loc_89DD
        ; 89E6 INC fall_timer ; 준비 끝 표시
        inc a:fall_timer
        ; 89E9 LDU <<6,X ; 기준 객체 ($69E3에서 주인공 자신으로 정한다)
        ldy #6
        lda (rX),y
        sta z:rU+1
        iny
        lda (rX),y
        sta z:rU
        ; 89EB LDA <<4,U ; 기준 X좌표
        ldy #4
        lda (rU),y
        ; 89ED LDB caught_side ; 어느 쪽으로 넘어지나 (obj1의 방향값)
        ldx a:caught_side
        stx z:rB
        ; 89F0 BEQ loc_89FF
        beq loc_89FF
        ; 89F2 SUBA #$02 ; 왼쪽으로 2픽셀
        sec
        sbc #$02
        ; 89F4 STA <<-$0C,X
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
        ; 89F6 SUBA #$10 ; 머리 쪽은 16픽셀 더 왼쪽
        sec
        sbc #$10
        ; 89F8 STA <$1C,X
        ldy #28
        sta (rX),y
        ; 89FB LDB #$00 ; 왼쪽으로 쓰러진 그림
        stz z:rB
        ; 89FD BRA loc_8A0A
        bra loc_8A0A
loc_89FF:
        ; 89FF ADDA #$02 ; 오른쪽으로 2픽셀
        clc
        adc #$02
        ; 8A01 STA <<-$0C,X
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
        ; 8A03 ADDA #$10 ; 머리 쪽은 16픽셀 더 오른쪽
        clc
        adc #$10
        ; 8A05 STA <$1C,X
        ldy #28
        sta (rX),y
        ; 8A08 LDB #$01 ; 오른쪽으로 쓰러진 그림
        ldx #$01
        stx z:rB
loc_8A0A:
        ; 8A0A LDA <<-$0A,X ; 누웠으므로 두 스프라이트의 높이가 같다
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
        ; 8A0C STA <$1E,X
        ldy #30
        sta (rX),y
        ; 8A0F LDU #anim_player_caught ; 쓰러진 모습의 애니메이션 표
        ldx #<(anim_player_caught)
        stx z:rU
        ldx #>(anim_player_caught)
        stx z:rU+1
        ; 8A12 JSR anim_set
        jsr far_s_anim_set
        ; 8A15 RTS
        rts
loc_8A16:
        ; 8A16 INC fall_timer ; 지난 프레임 +1
        inc a:fall_timer
        ; 8A19 JSR anim_step ; 쓰러진 모습 진행
        jsr far_s_anim_step
        ; 8A1C RTS
        rts
