; CODE6: 아케이드 코드 b6:66DD - b6:6CD5 를 옮긴 것(원본: src/main/boss_jumper.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 부분의 y가 처음 $F0-$FF 에 들어오면 보이게 하고(오른쪽 가장자리로 들어옴), 두 번째에는 숨긴다(왼쪽 가장자리).
boss_edge_check:
        ; b6:66DD LDB #$04 ; 네 부분
        ldx #$04
        stx z:rB
b6_loc_66DF:
        ; b6:66DF LDA <<4,X ; 한 프레임 전의 y
        ldy #4
        lda (rX),y
        ; b6:66E1 CMPA #$F0
        cmp #$F0
        ; b6:66E3 BCC b6_loc_66F7 ; 이미 거기 있었음
        bcs b6_loc_66F7
        ; b6:66E5 LDA <<-$0C,X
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
        ; b6:66E7 CMPA #$F0
        cmp #$F0
        ; b6:66E9 BCS b6_loc_66F7 ; 지금은 거기 없음
        bcc b6_loc_66F7
        ; b6:66EB INC <<2,X ; 지난 횟수를 센다
        ldy #2
        lda (rX),y
        inc a
        sta (rX),y
        ; b6:66ED LDA <<2,X
        ldy #2
        lda (rX),y
        ; b6:66EF CMPA #$01
        cmp #$01
        ; b6:66F1 BEQ b6_loc_66FE
        beq b6_loc_66FE
        ; b6:66F3 CMPA #$02
        cmp #$02
        ; b6:66F5 BEQ b6_loc_6706
        beq b6_loc_6706
b6_loc_66F7:
        ; b6:66F7 LEAX <$18,X ; 다음 부분
        tay
        clc
        lda z:rX
        adc #24
        sta z:rX
        bcc L170_
        inc z:rX+1
L170_:
        tya
        ; b6:66FA DECB
        dec z:rB
        ; b6:66FB BNE b6_loc_66DF
        bne b6_loc_66DF
        ; b6:66FD RTS
        rts
b6_loc_66FE:
        ; b6:66FE LDA <<-$10,X ; 첫 번째 지남: 보임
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
        ; b6:6700 ORA #$80
        ora #$80
        ; b6:6702 STA <<-$10,X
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
        ; b6:6704 BRA b6_loc_66F7
        bra b6_loc_66F7
b6_loc_6706:
        ; b6:6706 LDA #$01 ; 두 번째 지남: 더 그리지 않음
        lda #$01
        ; b6:6708 STA <<-$10,X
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
        ; b6:670A BRA b6_loc_66F7
        bra b6_loc_66F7

; 유형 $0A ($A165): 하나씩 이어서 던지는 공 세 개 중 하나. 번호에 따라 속도를 정하고 유형 1이 된다.
triple_begin:
        ; b6:6CA7 LDU #triple_speeds
        ldx #<(triple_speeds)
        stx z:rU
        ldx #>(triple_speeds)
        stx z:rU+1
        ; b6:6CAA LDA <<-$0D,X ; 번호, 0-2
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
        ; b6:6CAC BSR triple_middle_disc
        jsr triple_middle_disc
        ; b6:6CAE BCS b6_loc_6CC1 ; 원반이 되었음
        bcs b6_loc_6CC1
        ; b6:6CB0 LSLA
        asl a
        ; b6:6CB1 LSLA
        asl a
        ; b6:6CB2 LEAU A,U
        clx
        tay
        bpl L191_
        dex
L191_:
        clc
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        ; b6:6CB4 LDD ,U
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; b6:6CB6 STD <<-2,X ; y 속도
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
        ; b6:6CB8 LDD <<2,U
        ldy #3
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; b6:6CBA STD ,X ; x 속도
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        ; b6:6CBC LDD #$0102 ; 유형 1, 상태 2 ($A1A0)
        ldx #$02
        stx z:rB
        lda #$01
        ; b6:6CBF STD <<-$0F,X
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
        lda z:rB
        ldy #1
        sta (rP),y
b6_loc_6CC1:
        ; b6:6CC1 RTS
        rts

; 보스가 손상되었으면 번호 1은 원반이 된다. 입력: A = 번호. 출력: 바뀌었으면 C = 1.
triple_middle_disc:
        ; b6:6CC2 CMPA #$01
        cmp #$01
        ; b6:6CC4 BNE b6_loc_6CD4
        bne b6_loc_6CD4
        ; b6:6CC6 LDB boss_hits ; 남은 내구력
        ldx a:boss_hits
        stx z:rB
        ; b6:6CC9 CMPB #$0F
        ldx z:rB
        cpx #$0F
        ; b6:6CCB BHI b6_loc_6CD4 ; 16 이상
        beq L192_
        bcs b6_loc_6CD4
L192_:
        ; b6:6CCD LDU #$0900 ; 유형 9, 상태 0. 내구력을 14 로 고정하고 관찰(공 세 개 중 가운데 것이 원반이 됨)
        stz z:rU
        ldx #$09
        stx z:rU+1
        ; b6:6CD0 STU <<-$0F,X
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
        lda z:rU+1
        sta (rP)
        lda z:rU
        ldy #1
        sta (rP),y
        txa
        ; b6:6CD2 COMB  ; C = 1
        tax
        lda z:rB
        eor #$FF
        sta z:rB
        sax
        sec
        ; b6:6CD3 RTS
        rts
b6_loc_6CD4:
        ; b6:6CD4 CLRB
        stz z:rB
        clc
        ; b6:6CD5 RTS
        rts
