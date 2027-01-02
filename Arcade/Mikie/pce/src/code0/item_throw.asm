; CODE0: 아케이드 코드 8929 - 89CD 를 옮긴 것(원본: src/main/item_throw.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- state_knocked: 주인공 동작 6 = 밀려 넘어졌다가 일어나기
; +$16이 넘어뜨린 상대의 객체 주소, $31F0이 방향이다. 상대 옆으로 옮겨 놓고 $14프레임 뒤 자세를 바꾸며 $40프레임이 되면 다시 걷는다.
state_knocked:
        ; 8929 LDA fall_timer ; 시작한 뒤 지난 프레임
        lda a:fall_timer
        ; 892C BNE loc_8998
        beq *+5
        jmp loc_8998
        ; 892E INC fall_timer ; 첫 프레임에만 아래 준비를 한다
        inc a:fall_timer
        ; 8931 LDU <<6,X ; 넘어뜨린 상대
        ldy #6
        lda (rX),y
        sta z:rU+1
        iny
        lda (rX),y
        sta z:rU
        ; 8933 LDA <<4,U ; 상대의 X좌표
        ldy #4
        lda (rU),y
        ; 8935 LDB caught_side ; 어느 쪽으로 밀렸나
        ldx a:caught_side
        stx z:rB
        ; 8938 BEQ loc_8947
        beq loc_8947
        ; 893A SUBA #$15 ; 상대 왼쪽 21픽셀 자리
        sec
        sbc #$15
        ; 893C STA <<-$0C,X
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
        ; 893E SUBA #$04 ; 두 번째 스프라이트는 4픽셀 더 왼쪽
        sec
        sbc #$04
        ; 8940 STA <$1C,X
        ldy #28
        sta (rX),y
        ; 8943 LDB #$00 ; 왼쪽으로 넘어지는 그림
        stz z:rB
        ; 8945 BRA loc_8952
        bra loc_8952
loc_8947:
        ; 8947 ADDA #$15 ; 상대 오른쪽 21픽셀 자리
        clc
        adc #$15
        ; 8949 STA <<-$0C,X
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
        ; 894B ADDA #$04 ; 두 번째 스프라이트는 4픽셀 더 오른쪽
        clc
        adc #$04
        ; 894D STA <$1C,X
        ldy #28
        sta (rX),y
        ; 8950 LDB #$01 ; 오른쪽으로 넘어지는 그림
        ldx #$01
        stx z:rB
loc_8952:
        ; 8952 LDU #left_wall_x ; 높이별 벽 위치 표 (왼쪽 벽 기준)
        ldx #<(left_wall_x)
        stx z:rU
        ldx #>(left_wall_x)
        stx z:rU+1
        ; 8955 LDA <<-$0A,X ; Y좌표 8픽셀마다 한 칸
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
        ; 8957 LSRA
        lsr a
        ; 8958 LSRA
        lsr a
        ; 8959 LSRA
        lsr a
        ; 895A LDA A,U ; 이 높이에서 왼쪽 벽의 X
        tay
        lda (rU),y
        ; 895C CMPA <<-$0C,X ; 왼쪽 벽 안쪽이면 괜찮다
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        cmp (rP)
        ; 895E BCS loc_8969 ; 왼쪽 벽을 넘지 않았다
        bcc loc_8969
        ; 8960 STA <<-$0C,X ; 벽에 붙인다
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
        ; 8962 SUBA #$04 ; 두 번째 스프라이트도 함께
        sec
        sbc #$04
        ; 8964 STA <$1C,X
        ldy #28
        sta (rX),y
        ; 8967 BRA loc_8975
        bra loc_8975
loc_8969:
        ; 8969 NEGA  ; 부호를 바꾸면 좌우 대칭인 오른쪽 벽
        eor #$FF
        inc a
        ; 896A CMPA <<-$0C,X
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        cmp (rP)
        ; 896C BHI loc_8975 ; 오른쪽 벽도 넘지 않았다
        beq L290_
        bcs loc_8975
L290_:
        ; 896E STA <<-$0C,X ; 오른쪽 벽에 붙인다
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
        ; 8970 ADDA #$04 ; 두 번째 스프라이트도 함께
        clc
        adc #$04
        ; 8972 STA <$1C,X
        ldy #28
        sta (rX),y
loc_8975:
        ; 8975 LDA <<-$0A,X ; 두 번째 스프라이트는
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
        ; 8977 ADDA #$10 ; 16픽셀 위
        clc
        adc #$10
        ; 8979 STA <$1E,X
        ldy #30
        sta (rX),y
        ; 897C LDU #knocked_anims ; 넘어지는 그림 (0 왼쪽, 1 오른쪽, 2 쓰러짐)
        ldx #<(knocked_anims)
        stx z:rU
        ldx #>(knocked_anims)
        stx z:rU+1
        ; 897F JSR anim_set
        jsr anim_set
        ; 8982 RTS
        rts
loc_8983:
        ; 8983 LDB #$02 ; $14프레임째: 쓰러진 그림으로 바꾼다
        ldx #$02
        stx z:rB
        ; 8985 LDA <<-$0A,X ; 두 스프라이트를 다시 위아래로 맞춘다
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
        ; 8987 ADDA #$10
        clc
        adc #$10
        ; 8989 STA <$1E,X
        ldy #30
        sta (rX),y
        ; 898C LDA <<-$0C,X ; 가로 위치도 같게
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
        ; 898E STA <$1C,X
        ldy #28
        sta (rX),y
        ; 8991 LDU #knocked_anims ; 같은 그림표의 2번
        ldx #<(knocked_anims)
        stx z:rU
        ldx #>(knocked_anims)
        stx z:rU+1
        ; 8994 JSR anim_set
        jsr anim_set
        ; 8997 RTS
        rts
loc_8998:
        ; 8998 INC fall_timer ; 시간 +1
        inc a:fall_timer
        ; 899B CMPA #$14 ; 20프레임까지는 넘어지는 중
        cmp #$14
        ; 899D BCS loc_89CA
        bcs *+5
        jmp loc_89CA
        ; 899F BEQ loc_8983 ; 20프레임째에 그림 교체
        beq loc_8983
        ; 89A1 CMPA #$40 ; 64프레임까지 누워 있는다
        cmp #$40
        ; 89A3 BCS loc_89CA
        bcc loc_89CA
        ; 89A5 LDB #$01 ; 일어난다: 아래를 보고
        ldx #$01
        stx z:rB
        ; 89A7 STB <<-3,X ; 방향 1 = 아래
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
        ; 89A9 LDU #anim_player ; 걷기 애니메이션으로
        ldx #<(anim_player)
        stx z:rU
        ldx #>(anim_player)
        stx z:rU+1
        ; 89AC JSR anim_set
        jsr anim_set
        ; 89AF JSR set_dir_velocity ; 방향에 맞는 속도
        jsr set_dir_velocity
        ; 89B2 LDA <<-$0C,X ; 두 번째 스프라이트 위치 복구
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
        ; 89B4 STA <$1C,X
        ldy #28
        sta (rX),y
        ; 89B7 LDA <<-$0A,X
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
        ; 89B9 ADDA #$10 ; 16픽셀 위
        clc
        adc #$10
        ; 89BB STA <$1E,X
        ldy #30
        sta (rX),y
        ; 89BE LDA <obj11_joined ; ? 용도 미확인 표시($2984)
        lda a:obj11_joined
        ; 89C0 BEQ loc_89C8
        beq loc_89C8
        ; 89C2 JSR stub_8729 ; 둘 다 빈 루틴이라 효과가 없다
        jsr far_s_stub_8729
        ; 89C5 JSR stub_8728
        jsr far_s_stub_8728
loc_89C8:
        ; 89C8 CLR <<-$0F,X ; 동작 0 = 걷기로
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
loc_89CA:
        ; 89CA JSR anim_step ; 넘어진 모습 진행
        jsr anim_step
        ; 89CD RTS
        rts
