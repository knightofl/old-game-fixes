; CODE1: 아케이드 코드 b0:7752 - b0:79A4 를 옮긴 것(원본: src/main/aim_collision.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 플레이어 탄(X = $1390 부터 기록 18 개)과 U = $1660 부터 $48 바이트짜리 기록 10 개의 적을 판정한다. 5를 뺀 모든 스테이지 종류.
; 같은 루프에서 탄마다 $1D50 의 보스와도 검사한다(7805).
hit_shots_soldiers:
        ; b0:7752 LDX #p1_shots
        ldx #<(p1_shots)
        stx z:rX
        ldx #>(p1_shots)
        stx z:rX+1
        ; b0:7755 LDA #$12 ; 탄 18 개, 처음 9개는 플레이어 1의 것
        lda #$12
        ; b0:7757 STA <tmp54
        sta z:tmp54
b0_loc_7759:
        ; b0:7759 LDA <<-$10,X ; $C0: 활성이고 맞힐 수 있음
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
        ; b0:775B CMPA #$C0
        cmp #$C0
        ; b0:775D BCS b0_loc_77D1
        bcs *+5
        jmp b0_loc_77D1
        ; b0:775F LDU #soldiers
        ldx #<(soldiers)
        stx z:rU
        ldx #>(soldiers)
        stx z:rU+1
        ; b0:7762 LDA #$0A ; 적 10개
        lda #$0A
        ; b0:7764 STA <tmp55
        sta z:tmp55
b0_loc_7766:
        ; b0:7766 LDA <<-$10,U ; 적이 활성이고 맞을 수 있어야 한다
        tax
        clc
        lda z:rU
        adc #<(-16)
        sta z:rP
        lda z:rU+1
        adc #>(-16)
        sta z:rP+1
        txa
        lda (rP)
        ; b0:7768 CMPA #$C0
        cmp #$C0
        ; b0:776A BCS b0_loc_77C6
        bcs *+5
        jmp b0_loc_77C6
        ; b0:776C LDY #soldier_boxes ; +4의 그림 그룹으로 얻는 판정 상자
        ldx #<(soldier_boxes)
        stx z:rY
        ldx #>(soldier_boxes)
        stx z:rY+1
        ; b0:7770 LDA <<4,U
        ldy #4
        lda (rU),y
        ; b0:7772 LSLA
        asl a
        ; b0:7773 LDY A,Y
        tay
        lda (rY),y
        sta z:rT
        iny
        lda (rY),y
        sta z:rY
        lda z:rT
        sta z:rY+1
        ; b0:7776 LDA <<-$0C,U ; 적의 중심, 가로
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
        ; b0:7778 ADDA ,Y
        clc
        adc (rY)
        ; b0:777A LDB <<-$0A,U ; 중심, 세로
        tax
        clc
        lda z:rU
        adc #<(-10)
        sta z:rP
        lda z:rU+1
        adc #>(-10)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sta z:rB
        sax
        ; b0:777C ADDB <<1,Y
        tax
        lda z:rB
        clc
        ldy #1
        adc (rY),y
        sta z:rB
        sax
        ; b0:777E SUBA <<5,X ; 탄 위치 +5, +6까지의 거리
        sec
        ldy #5
        sbc (rX),y
        ; b0:7780 ADDA #$04 ; 4픽셀: 탄의 오프셋
        clc
        adc #$04
        ; b0:7782 ADDA <<2,Y ; + 반폭, 그러면 전체 폭과 부호 없는 비교 한 번으로 된다
        clc
        ldy #2
        adc (rY),y
        ; b0:7784 CMPA <<4,Y
        ldy #4
        cmp (rY),y
        ; b0:7786 BHI b0_loc_77C6 ; 너무 멀다: 다음 적
        beq L104_
        bcc *+5
        jmp b0_loc_77C6
L104_:
        ; b0:7788 SUBB <<6,X ; 세로도 같음
        lda z:rB
        sec
        ldy #6
        sbc (rX),y
        sta z:rB
        ; b0:778A ADDB #$04
        lda z:rB
        clc
        adc #$04
        sta z:rB
        ; b0:778C ADDB <<3,Y
        lda z:rB
        clc
        ldy #3
        adc (rY),y
        sta z:rB
        ; b0:778E CMPB <<5,Y
        lda z:rB
        ldy #5
        cmp (rY),y
        ; b0:7790 BHI b0_loc_77C6 ; 너무 멀다
        beq L105_
        bcc *+5
        jmp b0_loc_77C6
L105_:
        ; b0:7792 LDA <<-$10,X ; 명중: 이 탄은 다시 맞히지 못한다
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
        ; b0:7794 ANDA #$BF
        and #$BF
        ; b0:7796 STA <<-$10,X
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
        ; b0:7798 LDD #$0408 ; 탄 단계 4(착탄), 8프레임
        ldx #$08
        stx z:rB
        lda #$04
        ; b0:779B STA <<-$0D,X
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
        ; b0:779D STB <<7,X
        lda z:rB
        ldy #7
        sta (rX),y
        ; b0:779F DEC <$2E,U ; 적의 내구력
        ldy #46
        lda (rU),y
        dec a
        sta (rU),y
        ; b0:77A2 BNE b0_loc_77D1 ; 아직 안 죽음
        beq *+5
        jmp b0_loc_77D1
        ; b0:77A4 LDD #$FF00 ; 적 단계 -1: 죽는 중
        stz z:rB
        lda #$FF
        ; b0:77A7 STD <<-$0E,U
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
        lda z:rB
        ldy #1
        sta (rP),y
        ; b0:77A9 LDA <<-$10,U ; 다시 맞지 않는다
        tax
        clc
        lda z:rU
        adc #<(-16)
        sta z:rP
        lda z:rU+1
        adc #>(-16)
        sta z:rP+1
        txa
        lda (rP)
        ; b0:77AB ANDA #$BF
        and #$BF
        ; b0:77AD STA <<-$10,U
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
        ; b0:77AF PSHS U
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; b0:77B1 LDB #$27 ; 사운드 $27
        ldx #$27
        stx z:rB
        ; b0:77B3 JSR sound_request_b0_mapped
        jsr far_s_sound_request_b0_mapped
        ; b0:77B6 PULS U
        plx
        stx z:rU+1
        plx
        stx z:rU
        ; b0:77B8 LDD #$0482 ; 명령 4 항목 2: 플레이어 2에게 500 점(b7)
        ldx #$82
        stx z:rB
        lda #$04
        ; b0:77BB TST <<-$0F,X ; 탄의 주인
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
        sax
        ; b0:77BD BNE b0_loc_77C1
        bne b0_loc_77C1
        ; b0:77BF LDB #$02 ; 플레이어 1에게 500점
        ldx #$02
        stx z:rB
b0_loc_77C1:
        ; b0:77C1 JSR cmd_add_b0
        jsr cmd_add_b0
        ; b0:77C4 BRA b0_loc_77D1 ; 탄 하나는 적 하나만 맞힌다
        bra b0_loc_77D1

; 빗나간 적마다 그 뒤에 보스를 검사한다, 탄당 최대 10 번.
b0_loc_77C6:
        ; b0:77C6 BSR hit_shot_boss
        jsr hit_shot_boss
        ; b0:77C8 BCS b0_loc_77D1 ; 캐리: 명중, 탄 소모됨
        bcs b0_loc_77D1
        ; b0:77CA LEAU <$48,U ; 다음 적
        tay
        clc
        lda z:rU
        adc #72
        sta z:rU
        bcc L106_
        inc z:rU+1
L106_:
        tya
        ; b0:77CD DEC <tmp55
        dec z:tmp55
        ; b0:77CF BNE b0_loc_7766
        beq *+5
        jmp b0_loc_7766
b0_loc_77D1:
        ; b0:77D1 LEAX <$18,X ; 다음 탄
        tay
        clc
        lda z:rX
        adc #24
        sta z:rX
        bcc L107_
        inc z:rX+1
L107_:
        tya
        ; b0:77D4 DEC <tmp54
        dec z:tmp54
        ; b0:77D6 BNE b0_loc_7759
        beq *+5
        jmp b0_loc_7759
        ; b0:77D8 RTS
        rts

; 플레이어 탄 X 하나와 $1D50 의 보스를 판정한다(6090 이 여기부터 기록 6개를 그린다). 출력: 캐리 1 = 명중.
hit_shot_boss:
        ; b0:7805 LDY #boss_mid
        ldx #<(boss_mid)
        stx z:rY
        ldx #>(boss_mid)
        stx z:rY+1
        ; b0:7809 LDA <<-$10,Y ; 활성이고 맞을 수 있나?
        tax
        clc
        lda z:rY
        adc #<(-16)
        sta z:rP
        lda z:rY+1
        adc #>(-16)
        sta z:rP+1
        txa
        lda (rP)
        ; b0:780B CMPA #$C0
        cmp #$C0
        ; b0:780D BCS b0_loc_785A
        bcs *+5
        jmp b0_loc_785A
        ; b0:780F LDA <<-$0C,X ; 가로 거리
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
        ; b0:7811 SUBA <<-$0C,Y
        tax
        clc
        lda z:rY
        adc #<(-12)
        sta z:rP
        lda z:rY+1
        adc #>(-12)
        sta z:rP+1
        txa
        sec
        sbc (rP)
        ; b0:7813 ADDA <$54,Y ; 상자의 +$54 오프셋, +$55 너비
        clc
        ldy #84
        adc (rY),y
        ; b0:7816 CMPA <$55,Y
        ldy #85
        cmp (rY),y
        ; b0:7819 BHI b0_loc_785A
        beq L108_
        bcc *+5
        jmp b0_loc_785A
L108_:
        ; b0:781B LDB <<-$0A,X ; 세로 거리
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
        sta z:rB
        ; b0:781D SUBB <<-$0A,Y
        tax
        clc
        lda z:rY
        adc #<(-10)
        sta z:rP
        lda z:rY+1
        adc #>(-10)
        sta z:rP+1
        txa
        lda z:rB
        sec
        sbc (rP)
        sta z:rB
        ; b0:781F ADDB <$56,Y ; +$56 오프셋, +$57 높이
        lda z:rB
        clc
        ldy #86
        adc (rY),y
        sta z:rB
        ; b0:7822 CMPB <$57,Y
        lda z:rB
        ldy #87
        cmp (rY),y
        ; b0:7825 BHI b0_loc_785A
        beq L109_
        bcc *+5
        jmp b0_loc_785A
L109_:
        ; b0:7827 LDA #$80 ; 탄은 계속 보이지만 맞히지 못한다
        lda #$80
        ; b0:7829 STA <<-$10,X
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
        ; b0:782B LDD #$0408 ; 착탄 단계, 8프레임
        ldx #$08
        stx z:rB
        lda #$04
        ; b0:782E STA <<-$0D,X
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
        ; b0:7830 STB <<7,X
        tax
        lda z:rB
        ldy #7
        sta (rX),y
        sax
        ; b0:7832 DEC <$2F,Y ; 보스의 내구력
        ldy #47
        tax
        lda (rY),y
        dec a
        sta (rY),y
        sax
        ; b0:7835 BNE b0_loc_7858 ; 아직 파괴되지 않음
        beq *+5
        jmp b0_loc_7858
        ; b0:7837 PSHS U,Y
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ; b0:7839 LDB #$27 ; 사운드 $27
        ldx #$27
        stx z:rB
        ; b0:783B JSR sound_request_b0_mapped
        jsr far_s_sound_request_b0_mapped
        ; b0:783E PULS Y,U
        plx
        stx z:rY+1
        plx
        stx z:rY
        plx
        stx z:rU+1
        plx
        stx z:rU
        ; b0:7840 PSHS Y
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ; b0:7842 LDD #$0486 ; 5000점, 플레이어 2
        ldx #$86
        stx z:rB
        lda #$04
        ; b0:7845 TST <<-$0F,X ; 탄의 주인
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
        sax
        ; b0:7847 BNE b0_loc_784B
        bne b0_loc_784B
        ; b0:7849 LDB #$06 ; 5000점, 플레이어 1
        ldx #$06
        stx z:rB
b0_loc_784B:
        ; b0:784B JSR cmd_add_b0
        jsr cmd_add_b0
        ; b0:784E PULS Y
        plx
        stx z:rY+1
        plx
        stx z:rY
        ; b0:7850 LDA #$80 ; 보임, 맞지 않음
        lda #$80
        ; b0:7852 STA <<-$10,Y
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
        ; b0:7854 LDA #$FF ; 단계 -1: 파괴되는 중
        lda #$FF
        ; b0:7856 STA <<-$0E,Y
        tax
        clc
        lda z:rY
        adc #<(-14)
        sta z:rP
        lda z:rY+1
        adc #>(-14)
        sta z:rP+1
        txa
        sta (rP)
b0_loc_7858:
        ; b0:7858 COMA  ; 캐리 1: 명중
        eor #$FF
        sec
        ; b0:7859 RTS
        rts
b0_loc_785A:
        ; b0:785A CLRA  ; 캐리 0: 빗나감
        cla
        clc
        ; b0:785B RTS
        rts

; 적탄(U = $1540 부터 기록 12 개)과 두 플레이어를 판정한다, 5를 뺀 모든 스테이지 종류.
hit_bullets_players:
        ; b0:785C LDX #p1_rec
        ldx #<(p1_rec)
        stx z:rX
        ldx #>(p1_rec)
        stx z:rX+1
        ; b0:785F BSR hit_bullets_player
        jsr hit_bullets_player
        ; b0:7861 LDX #p2_rec ; 플레이어 2용 루틴으로 이어짐
        ldx #<(p2_rec)
        stx z:rX
        ldx #>(p2_rec)
        stx z:rX+1
hit_bullets_player:
        ; b0:7864 LDU #enemy_shots
        ldx #<(enemy_shots)
        stx z:rU
        ldx #>(enemy_shots)
        stx z:rU+1
        ; b0:7867 LDA #$0C ; 적탄 12 개
        lda #$0C
        ; b0:7869 STA <tmp54
        sta z:tmp54
        ; b0:786B LDD <<-$10,X ; 플레이어의 상태 바이트와 상태
        tax
        clc
        lda z:rX
        adc #<(-16)
        sta z:rP
        lda z:rX+1
        adc #>(-16)
        sta z:rP+1
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
        ; b0:786D CMPA #$C0 ; 플레이어가 맞을 수 있나?
        cmp #$C0
        ; b0:786F BCS b0_loc_78AC
        bcs *+5
        jmp b0_loc_78AC
        ; b0:7871 CMPB #$04 ; 상태 4: 맞지 않음
        ldx z:rB
        cpx #$04
        ; b0:7873 BEQ b0_loc_78AC
        bne *+5
        jmp b0_loc_78AC
        ; b0:7875 BSR player_box ; 플레이어의 상자를 tmp55-tmp58로
        jsr player_box
b0_loc_7877:
        ; b0:7877 LDA <<-$10,U ; 탄이 활성이고 위험한가?
        tax
        clc
        lda z:rU
        adc #<(-16)
        sta z:rP
        lda z:rU+1
        adc #>(-16)
        sta z:rP+1
        txa
        lda (rP)
        ; b0:7879 CMPA #$C0
        cmp #$C0
        ; b0:787B BCS b0_loc_78A5
        bcs *+5
        jmp b0_loc_78A5
        ; b0:787D BSR bullet_box ; 탄의 상자를 반폭에 더한다
        jsr bullet_box
        ; b0:787F SUBA <tmp55 ; 중심 사이의 가로 거리
        sec
        sbc z:tmp55
        ; b0:7881 ADDA <tmp59 ; +반폭, 전체 폭과 비교
        clc
        adc z:tmp59
        ; b0:7883 CMPA <tmp5a
        cmp z:tmp5a
        ; b0:7885 BHI b0_loc_78A5
        beq L110_
        bcc *+5
        jmp b0_loc_78A5
L110_:
        ; b0:7887 SUBB <tmp56 ; 세로 거리
        lda z:rB
        sec
        sbc z:tmp56
        sta z:rB
        ; b0:7889 ADDB <tmp5b
        lda z:rB
        clc
        adc z:tmp5b
        sta z:rB
        ; b0:788B CMPB <tmp5c
        ldx z:rB
        cpx z:tmp5c
        ; b0:788D BHI b0_loc_78A5
        beq L111_
        bcc *+5
        jmp b0_loc_78A5
L111_:
        ; b0:788F LDA <<5,X ; +5 b7: 플레이어 보호됨
        ldy #5
        lda (rX),y
        ; b0:7891 BMI b0_loc_78A3
        bmi b0_loc_78A3
        ; b0:7893 LDA <<-$10,X ; 플레이어 피격: 다시 맞지 않는다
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
        ; b0:7895 ANDA #$BF
        and #$BF
        ; b0:7897 STA <<-$10,X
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
        ; b0:7899 LDA #$FF ; 플레이어 상태 -1: 죽는 중
        lda #$FF
        ; b0:789B STA <<-$0F,X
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
        ; b0:789D CLRA  ; 죽음의 단계 0
        cla
        ; b0:789E STA <<-$0E,X
        tax
        clc
        lda z:rX
        adc #<(-14)
        sta z:rP
        lda z:rX+1
        adc #>(-14)
        sta z:rP+1
        txa
        sta (rP)
        ; b0:78A0 STA <<-$10,U ; 탄을 없앤다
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
        ; b0:78A2 RTS
        rts
b0_loc_78A3:
        ; b0:78A3 CLR <<-$10,U ; 보호됨: 탄만 사라진다
        tax
        clc
        lda z:rU
        adc #<(-16)
        sta z:rP
        lda z:rU+1
        adc #>(-16)
        sta z:rP+1
        txa
        cla
        sta (rP)
b0_loc_78A5:
        ; b0:78A5 LEAU <$18,U ; 다음 탄
        tay
        clc
        lda z:rU
        adc #24
        sta z:rU
        bcc L112_
        inc z:rU+1
L112_:
        tya
        ; b0:78A8 DEC <tmp54
        dec z:tmp54
        ; b0:78AA BNE b0_loc_7877
        beq *+5
        jmp b0_loc_7877
b0_loc_78AC:
        ; b0:78AC RTS
        rts

; 출력: tmp55, tmp56 = 플레이어 X의 중심, tmp57, tmp58 = 반폭, 플레이어 상태에 따름.
player_box:
        ; b0:78AD LDY #player_boxes
        ldx #<(player_boxes)
        stx z:rY
        ldx #>(player_boxes)
        stx z:rY+1
        ; b0:78B1 LDA <<-$0F,X ; 상태당 4바이트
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
        ; b0:78B3 LSLA
        asl a
        ; b0:78B4 LSLA
        asl a
        ; b0:78B5 LEAY A,Y
        clx
        tay
        bpl L113_
        dex
L113_:
        clc
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        ; b0:78B7 LDA <<-$0C,X ; 중심 가로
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
        ; b0:78B9 ADDA ,Y
        clc
        adc (rY)
        ; b0:78BB LDB <<-$0A,X ; 중심 세로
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
        ; b0:78BD ADDB <<1,Y
        tax
        lda z:rB
        clc
        ldy #1
        adc (rY),y
        sta z:rB
        sax
        ; b0:78BF STD <tmp55
        sta z:tmp55
        ldx z:rB
        stx z:tmp55+1
        ; b0:78C1 LDD <<2,Y ; 반폭
        ldy #3
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        ; b0:78C3 STD <tmp57
        sta z:tmp57
        ldx z:rB
        stx z:tmp57+1
        ; b0:78C5 RTS
        rts

; 출력: $1059 가로 반폭, $105A 가로 전체 폭, $105B, $105C 는 세로 = 적탄 U만큼 넓힌 플레이어 상자; A,B = 탄의 중심.
bullet_box:
        ; b0:78D6 LDA <<3,U ; 스프라이트 속성의 b3-2: 크기
        ldy #3
        lda (rU),y
        ; b0:78D8 ANDA #$0C
        and #$0C
        ; b0:78DA ASRA  ; 2배: 항목당 2바이트
        cmp #$80
        ror a
        ; b0:78DB LDY #bullet_boxes
        ldx #<(bullet_boxes)
        stx z:rY
        ldx #>(bullet_boxes)
        stx z:rY+1
        ; b0:78DF LEAY A,Y
        clx
        tay
        bpl L114_
        dex
L114_:
        clc
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        ; b0:78E1 LDA <tmp57 ; 플레이어 + 탄의 반폭, 가로
        lda z:tmp57
        ; b0:78E3 ADDA <<1,Y
        clc
        ldy #1
        adc (rY),y
        ; b0:78E5 STA <tmp59
        sta z:tmp59
        ; b0:78E7 LSLA  ; 전체 폭
        asl a
        ; b0:78E8 STA <tmp5a
        sta z:tmp5a
        ; b0:78EA LDA <tmp58 ; 세로
        lda z:tmp58
        ; b0:78EC ADDA <<1,Y
        clc
        ldy #1
        adc (rY),y
        ; b0:78EE STA <tmp5b
        sta z:tmp5b
        ; b0:78F0 LSLA  ; 전체 폭
        asl a
        ; b0:78F1 STA <tmp5c
        sta z:tmp5c
        ; b0:78F3 LDA <<-$0C,U ; 탄의 중심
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
        ; b0:78F5 ADDA ,Y
        clc
        adc (rY)
        ; b0:78F7 LDB <<-$0A,U
        tax
        clc
        lda z:rU
        adc #<(-10)
        sta z:rP
        lda z:rU+1
        adc #>(-10)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sta z:rB
        sax
        ; b0:78F9 ADDB ,Y
        tax
        lda z:rB
        clc
        adc (rY)
        sta z:rB
        sax
        ; b0:78FB RTS
        rts

; 몸체와 두 플레이어를 판정한다, 5를 뺀 모든 스테이지 종류: 먼저 $1D50 의 보스, 이어서 $1660 의 기록 10 개.
hit_soldiers_players:
        ; b0:7902 BSR hit_boss_players ; $1D50 의 보스
        jsr hit_boss_players
        ; b0:7904 LDX #p1_rec
        ldx #<(p1_rec)
        stx z:rX
        ldx #>(p1_rec)
        stx z:rX+1
        ; b0:7907 BSR hit_soldiers_player
        jsr hit_soldiers_player
        ; b0:7909 LDX #p2_rec ; 플레이어 2용 루틴으로 이어짐
        ldx #<(p2_rec)
        stx z:rX
        ldx #>(p2_rec)
        stx z:rX+1
hit_soldiers_player:
        ; b0:790C LDU #soldiers
        ldx #<(soldiers)
        stx z:rU
        ldx #>(soldiers)
        stx z:rU+1
        ; b0:790F LDA #$0A ; 적 10개
        lda #$0A
        ; b0:7911 STA <tmp54
        sta z:tmp54
        ; b0:7913 LDA <<-$10,X ; 플레이어가 맞을 수 있나?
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
        ; b0:7915 CMPA #$C0
        cmp #$C0
        ; b0:7917 BCS b0_loc_7974
        bcs *+5
        jmp b0_loc_7974
b0_loc_7919:
        ; b0:7919 LDA <<-$10,U ; 적이 활성이고 위험한가?
        tax
        clc
        lda z:rU
        adc #<(-16)
        sta z:rP
        lda z:rU+1
        adc #>(-16)
        sta z:rP+1
        txa
        lda (rP)
        ; b0:791B CMPA #$C0
        cmp #$C0
        ; b0:791D BCS b0_loc_796D
        bcs *+5
        jmp b0_loc_796D
        ; b0:791F LDA <<-$0C,U ; 적의 중심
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
        ; b0:7921 ADDA #$10
        clc
        adc #$10
        ; b0:7923 SUBA <$2A,X ; +$2A: 플레이어의 중심, 8B2F 에서
        sec
        ldy #42
        sbc (rX),y
        ; b0:7926 ADDA #$10
        clc
        adc #$10
        ; b0:7928 CMPA #$21 ; 최대 16픽셀 간격
        cmp #$21
        ; b0:792A BHI b0_loc_796D
        beq L115_
        bcc *+5
        jmp b0_loc_796D
L115_:
        ; b0:792C LDA <<-$0A,U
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
        ; b0:792E ADDA #$10
        clc
        adc #$10
        ; b0:7930 SUBA <$2B,X ; +$2B: 중심 세로, 엎드리면 16 아래
        sec
        ldy #43
        sbc (rX),y
        ; b0:7933 ADDA #$0C
        clc
        adc #$0C
        ; b0:7935 CMPA #$19 ; 최대 12픽셀 간격
        cmp #$19
        ; b0:7937 BHI b0_loc_796D
        beq L116_
        bcc *+5
        jmp b0_loc_796D
L116_:

; 플레이어 X가 적 U에 닿음: 플레이어가 죽고, 보호 중이면 적이 죽는다.
; 버그: 79A2 에서 $1D50 의 보스용으로도 들어오는데, 이때 U와 tmp54 는 7864 에서 남은 값이다: 플레이어 2가 맞을 수 없으면 $1540 / 12, 아니면 $1660 / 0. 그러면 보호된 플레이어(배리어)가 첫 적탄을
; 죽는 중(상태 $FF)으로 표시한다; 그 탄이 종류 1이면 탄 코드가 A196 앞의 워드를 거쳐 6ED6 으로 점프해 기계가 리셋된다(관찰). 그 밖에는 접촉한 프레임마다 500 점. 원리, 범위, 수정: analysis/bugs/maps.md
body_touch:
        ; b0:7939 LDA <<5,X ; b7: 보호됨
        ldy #5
        lda (rX),y
        ; b0:793B BPL b0_loc_795F
        bmi *+5
        jmp b0_loc_795F
        ; b0:793D LDD #$FF00 ; 적 단계 -1: 죽는 중
        stz z:rB
        lda #$FF
        ; b0:7940 STD <<-$0E,U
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
        lda z:rB
        ldy #1
        sta (rP),y
        ; b0:7942 LDA <<-$10,U ; 다시 맞지 않는다
        tax
        clc
        lda z:rU
        adc #<(-16)
        sta z:rP
        lda z:rU+1
        adc #>(-16)
        sta z:rP+1
        txa
        lda (rP)
        ; b0:7944 ANDA #$BF
        and #$BF
        ; b0:7946 STA <<-$10,U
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
        ; b0:7948 PSHS U
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; b0:794A LDB #$27 ; 사운드 $27
        ldx #$27
        stx z:rB
        ; b0:794C JSR sound_request_b0_mapped
        jsr far_s_sound_request_b0_mapped
        ; b0:794F PULS U
        plx
        stx z:rU+1
        plx
        stx z:rU
        ; b0:7951 LDD #$0482 ; 플레이어 2에게 500점
        ldx #$82
        stx z:rB
        lda #$04
        ; b0:7954 TST <<-$0D,X ; 플레이어 번호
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
        lda (rP)
        sax
        ; b0:7956 BNE b0_loc_795A
        bne b0_loc_795A
        ; b0:7958 LDB #$02 ; 플레이어 1에게 500점
        ldx #$02
        stx z:rB
b0_loc_795A:
        ; b0:795A JSR cmd_add_b0
        jsr cmd_add_b0
        ; b0:795D BRA b0_loc_796D
        bra b0_loc_796D
b0_loc_795F:
        ; b0:795F LDA <<-$10,X ; 플레이어 피격: 다시 맞지 않는다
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
        ; b0:7961 ANDA #$BF
        and #$BF
        ; b0:7963 STA <<-$10,X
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
        ; b0:7965 LDA #$FF ; 플레이어 상태 -1: 죽는 중
        lda #$FF
        ; b0:7967 STA <<-$0F,X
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
        ; b0:7969 CLRA  ; 죽음의 단계 0
        cla
        ; b0:796A STA <<-$0E,X
        tax
        clc
        lda z:rX
        adc #<(-14)
        sta z:rP
        lda z:rX+1
        adc #>(-14)
        sta z:rP+1
        txa
        sta (rP)
        ; b0:796C RTS
        rts
b0_loc_796D:
        ; b0:796D LEAU <$48,U ; 다음 적
        tay
        clc
        lda z:rU
        adc #72
        sta z:rU
        bcc L117_
        inc z:rU+1
L117_:
        tya
        ; b0:7970 DEC <tmp54
        dec z:tmp54
        ; b0:7972 BNE b0_loc_7919
        beq *+5
        jmp b0_loc_7919
b0_loc_7974:
        ; b0:7974 RTS
        rts

; $1D50 의 보스와 두 플레이어를 판정한다.
hit_boss_players:
        ; b0:7975 LDX #p1_rec
        ldx #<(p1_rec)
        stx z:rX
        ldx #>(p1_rec)
        stx z:rX+1
        ; b0:7978 BSR hit_boss_player
        jsr hit_boss_player
        ; b0:797A LDX #p2_rec ; 플레이어 2용 루틴으로 이어짐
        ldx #<(p2_rec)
        stx z:rX
        ldx #>(p2_rec)
        stx z:rX+1
hit_boss_player:
        ; b0:797D LDA <<-$10,X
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
        ; b0:797F CMPA #$C0 ; 플레이어가 맞을 수 있나?
        cmp #$C0
        ; b0:7981 BCS b0_loc_79A4
        bcc b0_loc_79A4
        ; b0:7983 LDB boss_obj
        ldx a:boss_obj
        stx z:rB
        ; b0:7986 CMPB #$C0 ; 보스가 활성이고 위험한가?
        ldx z:rB
        cpx #$C0
        ; b0:7988 BCS b0_loc_79A4
        bcc b0_loc_79A4
        ; b0:798A LDA <<-$0C,X ; 가로: 최대 28픽셀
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
        ; b0:798C ADDA #$10
        clc
        adc #$10
        ; b0:798E SUBA boss_y
        sec
        sbc a:boss_y
        ; b0:7991 ADDA #$1C
        clc
        adc #$1C
        ; b0:7993 CMPA #$39
        cmp #$39
        ; b0:7995 BHI b0_loc_79A4
        beq L118_
        bcs b0_loc_79A4
L118_:
        ; b0:7997 LDA <<-$0A,X ; 세로: 최대 36픽셀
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
        ; b0:7999 ADDA #$10
        clc
        adc #$10
        ; b0:799B SUBA boss_x
        sec
        sbc a:boss_x
        ; b0:799E ADDA #$24
        clc
        adc #$24
        ; b0:79A0 CMPA #$49
        cmp #$49
        ; b0:79A2 BLS body_touch ; 접촉: 여기서 U는 설정되지 않는다, 7939 참조
        bcs *+5
        jmp body_touch
        bne *+5
        jmp body_touch
b0_loc_79A4:
        ; b0:79A4 RTS
        rts
