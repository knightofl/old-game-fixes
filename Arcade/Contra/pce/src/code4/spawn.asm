; CODE4: 아케이드 코드 B82D - BBC2 를 옮긴 것(원본: src/main/spawn.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 보병 X의 +9 = 표적 플레이어 기록의 가운데. 2인이면 번갈아 맡는다
foe_choose_target:
        ; B82D LDA <players_active
        lda a:players_active
        ; B82F CMPA #$01 ; 플레이어 1만
        cmp #$01
        ; B831 BEQ loc_B842
        beq loc_B842
        ; B833 CMPA #$02 ; 플레이어 2만
        cmp #$02
        ; B835 BEQ loc_B848
        beq loc_B848
        ; B837 LDA target_toggle ; 지난번과 다른 플레이어
        lda a:target_toggle
        ; B83A EORA #$01
        eor #$01
        ; B83C STA target_toggle
        sta a:target_toggle
        ; B83F TSTA
        tax
        ; B840 BNE loc_B848
        bne loc_B848
loc_B842:
        ; B842 LDD #p1_rec ; 플레이어 1의 가운데
        ldx #<(p1_rec)
        stx z:rB
        lda #>(p1_rec)
        ; B845 STD <<9,X
        ldy #9
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; B847 RTS
        rts
loc_B848:
        ; B848 LDD #p2_rec ; 플레이어 2의 가운데
        ldx #<(p2_rec)
        stx z:rB
        lda #>(p2_rec)
        ; B84B STD <<9,X
        ldy #9
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; B84D RTS
        rts

; spawn_foe 와 같고 통로 스테이지의 기록 8개를 쓴다
spawn_foe_of_8:
        ; BA7B LDA #$08
        lda #$08

; 출현 지점 X에 보병을 만든다. 입력: A = 시도할 기록 수, B = 종류
spawn_foe:
        ; BA7D LDU #soldiers
        ldx #<(soldiers)
        stx z:rU
        ldx #>(soldiers)
        stx z:rU+1
        ; BA80 STA <tmp54
        sta z:tmp54
loc_BA82:
        ; BA82 LDA <<-$10,U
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
        ; BA84 BNE loc_BAB1 ; 사용 중
        beq *+5
        jmp loc_BAB1
        ; BA86 STB <<-$0F,U ; 유형
        tax
        clc
        lda z:rU
        adc #<(-15)
        sta z:rP
        lda z:rU+1
        adc #>(-15)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; BA88 PSHS X
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ; BA8A TFR U,X
        ldx z:rU
        stx z:rX
        ldx z:rU+1
        stx z:rX+1
        ; BA8C JSR foe_choose_target ; 표적 플레이어를 고른다
        jsr foe_choose_target
        ; BA8F PULS X
        plx
        stx z:rX+1
        plx
        stx z:rX
        ; BA91 LDA <<-$0C,X ; 출현 지점의 위치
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
        ; BA93 LDB <<-$0A,X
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
        ; BA95 STA <<-$0C,U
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
        ; BA97 STB <<-$0A,U
        tax
        clc
        lda z:rU
        adc #<(-10)
        sta z:rP
        lda z:rU+1
        adc #>(-10)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; BA99 LDD #$C100 ; 상태 바이트 $C1: 보임, 맞을 수 있음; 상태 0
        stz z:rB
        lda #$C1
        ; BA9C STA <<-$10,U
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
        ; BA9E STB <<-$0E,U
        tax
        clc
        lda z:rU
        adc #<(-14)
        sta z:rP
        lda z:rU+1
        adc #>(-14)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; BAA0 STB <<-$0D,U
        tax
        clc
        lda z:rU
        adc #<(-13)
        sta z:rP
        lda z:rU+1
        adc #>(-13)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; BAA2 INCB  ; 내구력 1
        inc z:rB
        ; BAA3 STB <$2E,U
        lda z:rB
        ldy #46
        sta (rU),y
        ; BAA6 LDB #$80 ; 오른쪽
        ldx #$80
        stx z:rB
        ; BAA8 LDA <<-3,X ; 출현 지점의 방향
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
        ; BAAA BMI loc_BAAE
        bmi loc_BAAE
        ; BAAC LDB #$04 ; 왼쪽
        ldx #$04
        stx z:rB
loc_BAAE:
        ; BAAE STB <<-3,U
        tax
        clc
        lda z:rU
        adc #<(-3)
        sta z:rP
        lda z:rU+1
        adc #>(-3)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; BAB0 RTS
        rts
loc_BAB1:
        ; BAB1 LEAU <$48,U ; 다음 기록
        tay
        clc
        lda z:rU
        adc #72
        sta z:rU
        bcc L398_
        inc z:rU+1
L398_:
        tya
        ; BAB4 DEC <tmp54
        dec z:tmp54
        ; BAB6 BNE loc_BA82
        beq *+5
        jmp loc_BA82
        ; BAB8 RTS  ; 빈 기록 없음; 플레이에서 관찰되지 않음
        rts

; X의 8픽셀 왼쪽, 32 위에 보병을 만든다. 입력: B = 종류, tmp59 = 쪽. 출력: 캐리 1이고 U = 기록, 또는 캐리 0
foe_new:
        ; BB5E LDU #soldiers
        ldx #<(soldiers)
        stx z:rU
        ldx #>(soldiers)
        stx z:rU+1
        ; BB61 PSHS B
        ldx z:rB
        phx
        ; BB63 LDA #$0A
        lda #$0A
        ; BB65 LDB <stage_type ; 기록 10개
        ldx z:stage_type
        stx z:rB
        ; BB67 CMPB #$01
        ldx z:rB
        cpx #$01
        ; BB69 BNE loc_BB75 ; 세로 스테이지가 아님
        bne loc_BB75
        ; BB6B LDA #$04 ; 세로 스테이지: 최고 랭크에서 보병 4명
        lda #$04
        ; BB6D LDB <rank
        ldx z:rank
        stx z:rB
        ; BB6F CMPB #$0F
        ldx z:rB
        cpx #$0F
        ; BB71 BEQ loc_BB75
        beq loc_BB75
        ; BB73 LDA #$03 ; 그 밖에는 3명
        lda #$03
loc_BB75:
        ; BB75 STA <tmp54
        sta z:tmp54
        ; BB77 PULS B
        plx
        stx z:rB
loc_BB79:
        ; BB79 LDA <<-$10,U ; 사용 중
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
        ; BB7B BNE loc_BBBA
        beq *+5
        jmp loc_BBBA
        ; BB7D STB <<-$0F,U ; 유형
        tax
        clc
        lda z:rU
        adc #<(-15)
        sta z:rP
        lda z:rU+1
        adc #>(-15)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; BB7F PSHS X
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ; BB81 TFR U,X
        ldx z:rU
        stx z:rX
        ldx z:rU+1
        stx z:rX+1
        ; BB83 JSR foe_choose_target ; 표적 플레이어를 고른다
        jsr foe_choose_target
        ; BB86 PULS X
        plx
        stx z:rX+1
        plx
        stx z:rX
        ; BB88 LDA <<-$0C,X ; 보병의 발을 바닥 점에 맞춘다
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
        ; BB8A SUBA #$08
        sec
        sbc #$08
        ; BB8C LDB <<-$0A,X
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
        ; BB8E SUBB #$20
        tax
        lda z:rB
        sec
        sbc #$20
        sta z:rB
        sax
        ; BB90 STA <<-$0C,U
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
        ; BB92 STB <<-$0A,U
        tax
        clc
        lda z:rU
        adc #<(-10)
        sta z:rP
        lda z:rU+1
        adc #>(-10)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; BB94 CLR <<-3,U ; 방향 왼쪽
        tax
        clc
        lda z:rU
        adc #<(-3)
        sta z:rP
        lda z:rU+1
        adc #>(-3)
        sta z:rP+1
        txa
        cla
        sta (rP)
        ; BB96 LDA <tmp59
        lda z:tmp59
        ; BB98 BNE loc_BBAC ; 오른쪽
        bne loc_BBAC
        ; BB9A LDB #$80 ; 버그: 왼쪽, 오른쪽으로 달림. 그런데 이것이 BBA1 에 필요한 B, 곧 보병의 높이를 덮어쓴다
        ldx #$80
        stx z:rB
        ; BB9C STB <<-3,U
        tax
        clc
        lda z:rU
        adc #<(-3)
        sta z:rP
        lda z:rU+1
        adc #>(-3)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; BB9E LDY <<9,U ; 그 표적
        ldy #9
        lda (rU),y
        sta z:rY+1
        iny
        lda (rU),y
        sta z:rY
        ; BBA1 SUBB <<-$0A,Y ; 의도: 표적이 보병과 비슷한 높이인가? BB9A 때문에 상수 $80 과 비교된다: 보병이 어디 있든 표적이 $70-$90 에 있어야 한다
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
        ; BBA3 ADDB #$10
        lda z:rB
        clc
        adc #$10
        sta z:rB
        ; BBA5 CMPB #$21 ; 16 픽셀 이내
        ldx z:rB
        cpx #$21
        ; BBA7 BCS loc_BBAC
        bcc loc_BBAC
        ; BBA9 CLRB  ; 아니오: 종류 0, 쏘지 않는다
        stz z:rB
        ; BBAA STB <<-$0F,U
        tax
        clc
        lda z:rU
        adc #<(-15)
        sta z:rP
        lda z:rU+1
        adc #>(-15)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
loc_BBAC:
        ; BBAC LDD #$0100 ; 내구력 1, 상태 바이트 1: 아직 보이지 않음
        stz z:rB
        lda #$01
        ; BBAF STA <$2E,U
        ldy #46
        sta (rU),y
        ; BBB2 BSR foe_set_status_u
        jsr far_s_foe_set_status_u
        ; BBB4 STB <<-$0E,U ; 상태와 하위 상태 0
        tax
        clc
        lda z:rU
        adc #<(-14)
        sta z:rP
        lda z:rU+1
        adc #>(-14)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; BBB6 STB <<-$0D,U
        tax
        clc
        lda z:rU
        adc #<(-13)
        sta z:rP
        lda z:rU+1
        adc #>(-13)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; BBB8 COMB  ; 만들었음
        lda z:rB
        eor #$FF
        sta z:rB
        sec
        ; BBB9 RTS
        rts
loc_BBBA:
        ; BBBA LEAU <$48,U ; 다음 기록
        tay
        clc
        lda z:rU
        adc #72
        sta z:rU
        bcc L400_
        inc z:rU+1
L400_:
        tya
        ; BBBD DEC <tmp54
        dec z:tmp54
        ; BBBF BNE loc_BB79
        beq *+5
        jmp loc_BB79
        ; BBC1 CLRB  ; 빈 것 없음
        stz z:rB
        clc
        ; BBC2 RTS
        rts
