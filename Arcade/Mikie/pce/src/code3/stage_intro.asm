; CODE3: 아케이드 코드 9146 - 91BC 를 옮긴 것(원본: src/main/stage_intro.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- state_headbutt: 주인공 동작 4 = 박치기
; 첫 프레임에 자세를 잡고 부딪힌 것을 모두 검사한다. 16프레임 뒤 $31F7에 적어 둔 동작으로 돌아간다.
state_headbutt:
        ; 9146 LDA name_tick ; 첫 프레임인가 ($31F8 = 지난 시간)
        lda a:name_tick
        ; 9149 BNE loc_919C
        beq *+5
        jmp loc_919C
        ; 914B LDD #$2820 ; 좌우 박치기 그림 (아래, 위 타일)
        ldx #$20
        stx z:rB
        lda #$28
        ; 914E STA <<-8,X ; 첫 번째 스프라이트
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
        ; 9150 STB <$20,X ; 두 번째 스프라이트
        lda z:rB
        ldy #32
        sta (rX),y
        ; 9153 LDA <<-$0C,X ; 두 번째 스프라이트의 기준 X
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
        ; 9155 LDB <<-3,X ; 방향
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
        ; 9157 BEQ loc_9178 ; 0 = 오른쪽
        beq loc_9178
        ; 9159 CMPB #$02 ; 2 = 왼쪽
        ldx z:rB
        cpx #$02
        ; 915B BEQ loc_9172
        beq loc_9172
        ; 915D LDU #$1A12 ; 위를 볼 때의 그림
        ldx #$12
        stx z:rU
        ldx #$1A
        stx z:rU+1
        ; 9160 CMPB #$03 ; 3 = 위
        ldx z:rB
        cpx #$03
        ; 9162 BEQ loc_9167
        beq loc_9167
        ; 9164 LDU #$1B13 ; 아래를 볼 때의 그림
        ldx #$13
        stx z:rU
        ldx #$1B
        stx z:rU+1
loc_9167:
        ; 9167 TFR U,D ; 앞뒤 그림의 타일 둘
        ldx z:rU
        stx z:rB
        lda z:rU+1
        ; 9169 STA <<-8,X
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
        ; 916B STB <$20,X
        lda z:rB
        ldy #32
        sta (rX),y
        ; 916E LDB #$70 ; 앞뒤를 볼 때의 속성
        ldx #$70
        stx z:rB
        ; 9170 BRA loc_9186
        bra loc_9186
loc_9172:
        ; 9172 LDB #$30 ; 왼쪽을 볼 때의 속성
        ldx #$30
        stx z:rB
        ; 9174 SUBA #$06 ; 머리를 왼쪽으로 6픽셀 내민다
        sec
        sbc #$06
        ; 9176 BRA loc_917C
        bra loc_917C
loc_9178:
        ; 9178 LDB #$10 ; 오른쪽을 볼 때의 속성
        ldx #$10
        stx z:rB
        ; 917A ADDA #$06 ; 머리를 오른쪽으로 6픽셀 내민다
        clc
        adc #$06
loc_917C:
        ; 917C STA <$1C,X ; 머리 위치
        ldy #28
        sta (rX),y
        ; 917F LDA <<-$0A,X ; 머리는 평소보다 4픽셀 낮은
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
        ; 9181 ADDA #$0C ; 12픽셀 위
        clc
        adc #$0C
        ; 9183 STA <$1E,X
        ldy #30
        sta (rX),y
loc_9186:
        ; 9186 STB <<-7,X ; 두 스프라이트에 같은 속성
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
        ; 9188 STB <$21,X
        lda z:rB
        ldy #33
        sta (rX),y
        ; 918B JSR headbutt_enemies ; 쫓아오는 상대를 맞혔나
        jsr headbutt_enemies
        ; 918E JSR headbutt_room4 ; 방 4의 물건을 맞혔나
        jsr headbutt_room4
        ; 9191 JSR headbutt_room5 ; 방 5의 물건을 맞혔나
        jsr headbutt_room5
        ; 9194 JSR headbutt_secret ; 방별 숨은 보너스를 맞혔나
        jsr headbutt_secret
        ; 9197 JSR snd_headbutt ; 박치기 소리 (명령 $1D)
        jsr far_s_snd_headbutt
        ; 919A BRA loc_91B9
        bra loc_91B9
loc_919C:
        ; 919C CMPA #$10 ; 16프레임 동안 자세를 유지
        cmp #$10
        ; 919E BCS loc_91B9
        bcc loc_91B9
        ; 91A0 LDA name_col ; 박치기 전의 동작으로 돌아간다
        lda a:name_col
        ; 91A3 STA <<-$0F,X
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
        ; 91A5 LDA <<-$0C,X ; 머리 위치를 원래대로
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
        ; 91A7 STA <$1C,X
        ldy #28
        sta (rX),y
        ; 91AA LDA <<-$0A,X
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
        ; 91AC ADDA #$10 ; 16픽셀 위
        clc
        adc #$10
        ; 91AE STA <$1E,X
        ldy #30
        sta (rX),y
        ; 91B1 LDB <<-3,X ; 지금 방향의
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
        ; 91B3 LDU #anim_player ; 걷기 애니메이션으로 되돌린다
        ldx #<(anim_player)
        stx z:rU
        ldx #>(anim_player)
        stx z:rU+1
        ; 91B6 JSR anim_set
        jsr far_s_anim_set
loc_91B9:
        ; 91B9 INC name_tick ; 시간 +1
        inc a:name_tick
        ; 91BC RTS
        rts
