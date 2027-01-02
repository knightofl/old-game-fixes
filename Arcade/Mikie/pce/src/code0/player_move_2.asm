; CODE0: 아케이드 코드 7D1C - 7FE7 를 옮긴 것(원본: src/main/player_move.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- player_seated: 상태 1, 3. 자리 앞에 있을 때: 아래 = 앉기, 위 = 일어서기, 좌우 = 자리에서 벗어나기
; 의자 그림은 obj14다. 앉으면 끄고(앉은 모습의 그림으로 대신), 일어서면 다시 켠다.
player_seated:
        ; 7D1C BITB #$08 ; 아래: 앉는다
        lda z:rB
        and #$08
        ; 7D1E LBNE seat_down
        beq *+5
        jmp seat_down
        ; 7D22 BITB #$04 ; 위: 일어선다
        lda z:rB
        and #$04
        ; 7D24 LBNE stand_up
        beq *+5
        jmp stand_up
        ; 7D28 LDA <<2,X ; 앉아 있으면
        ldy #2
        lda (rX),y
        ; 7D2A BITA #$01
        bit #$01
        ; 7D2C BNE loc_7D4C ; 좌우 입력은 듣지 않는다
        bne loc_7D4C
        ; 7D2E BITB #$01
        lda z:rB
        and #$01
        ; 7D30 LBNE leave_seat_left ; 왼쪽으로 벗어나기
        beq *+5
        jmp leave_seat_left
        ; 7D34 BITB #$02
        lda z:rB
        and #$02
        ; 7D36 LBNE leave_seat_right ; 오른쪽으로 벗어나기
        beq *+5
        jmp leave_seat_right
        ; 7D3A BRA loc_7D4C ; 아무 입력도 없으면 그대로
        bra loc_7D4C

; ---- move_by_pad: 방향 입력 B대로 객체 X를 한 프레임 움직인다 (상태 0, 추격자도 함께 쓴다)
; 우선순위는 왼쪽, 오른쪽, 위, 아래. 방향이 바뀐 프레임에는 애니메이션과 속도를 다시 정한 뒤 움직인다.
; 방향 번호는 0 오른쪽, 1 아래, 2 왼쪽, 3 위. y는 클수록 화면 위쪽이다.
move_by_pad:
        ; 7D3C BITB #$01 ; 왼쪽
        lda z:rB
        and #$01
        ; 7D3E BNE loc_7D55
        bne loc_7D55
        ; 7D40 BITB #$02 ; 오른쪽
        lda z:rB
        and #$02
        ; 7D42 BNE loc_7D4D
        bne loc_7D4D
        ; 7D44 BITB #$04 ; 위
        lda z:rB
        and #$04
        ; 7D46 BNE loc_7D59
        bne loc_7D59
        ; 7D48 BITB #$08 ; 아래
        lda z:rB
        and #$08
        ; 7D4A BNE loc_7D51
        bne loc_7D51
loc_7D4C:
        ; 7D4C RTS
        rts
loc_7D4D:
        ; 7D4D LDB #$00 ; 오른쪽
        stz z:rB
        ; 7D4F BRA loc_7D5B
        bra loc_7D5B
loc_7D51:
        ; 7D51 LDB #$01 ; 아래
        ldx #$01
        stx z:rB
        ; 7D53 BRA loc_7D5B
        bra loc_7D5B
loc_7D55:
        ; 7D55 LDB #$02 ; 왼쪽
        ldx #$02
        stx z:rB
        ; 7D57 BRA loc_7D5B
        bra loc_7D5B
loc_7D59:
        ; 7D59 LDB #$03 ; 위
        ldx #$03
        stx z:rB
loc_7D5B:
        ; 7D5B CMPB <<-3,X ; 방향이 그대로면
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
        cmp (rP)
        ; 7D5D BEQ walk_step ; 속도를 다시 계산하지 않고 움직인다
        beq walk_step
        ; 7D5F STB <<-3,X ; 새 방향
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
        ; 7D61 CMPX #$2C10 ; 주인공인지 비교하지만
        ldx z:rX+1
        cpx #$2C
        bne L249_
        ldx z:rX
        cpx #$10
L249_:
        ; 7D64 BNE loc_7D66 ; 바로 다음 명령으로 가므로 아무 효과가 없다 (지워진 코드의 흔적)
        bne loc_7D66
loc_7D66:
        ; 7D66 BSR set_walk_anim ; 새 방향의 애니메이션
        jsr set_walk_anim
        ; 7D68 LBRA start_walk ; 속도를 정하고 움직인다
        jmp start_walk

; 속도만큼 움직이고 부딪힌 것을 처리한다.
walk_step:
        ; 7D7D LDD <<-$0C,X ; 새 x (8.8 고정 소수점)
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
        ; 7D7F ADDD <<-2,X
        tax
        clc
        lda z:rX
        adc #<(-2)
        sta z:rP
        lda z:rX+1
        adc #>(-2)
        sta z:rP+1
        txa
        tax
        clc
        lda z:rB
        ldy #1
        adc (rP),y
        sta z:rB
        txa
        dey
        adc (rP),y
        ; 7D81 CMPA <<-$0C,X ; x가 1픽셀이라도 바뀌었으면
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
        ; 7D83 BEQ loc_7D8F
        beq loc_7D8F
        ; 7D85 PSHS B,A
        pha
        ; 7D87 LDA #$02 ; +$12의 비트 1에 표시 (위아래 이동에서 막혔을 때 x를 되돌리는 데 쓴다)
        lda #$02
        ; 7D89 ORA <<2,X
        ldy #2
        ora (rX),y
        ; 7D8B STA <<2,X
        ldy #2
        sta (rX),y
        ; 7D8D PULS A,B ; 새 x를 되찾는다
        pla
loc_7D8F:
        ; 7D8F STD <<-$0C,X ; 두 스프라이트의 x는 같다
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
        tax
        lda z:rB
        ldy #1
        sta (rP),y
        sax
        ; 7D91 STD <$1C,X
        ldy #28
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; 7D94 LDD <<-$0A,X ; 새 y
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
        ; 7D96 ADDD ,X
        tax
        clc
        lda z:rB
        ldy #1
        adc (rX),y
        sta z:rB
        txa
        dey
        adc (rX),y
        ; 7D98 STD <<-$0A,X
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
        tax
        lda z:rB
        ldy #1
        sta (rP),y
        sax
        ; 7D9A ADDD #$1000 ; 둘째 스프라이트는 16픽셀 위
        tax
        clc
        lda z:rB
        adc #$00
        sta z:rB
        txa
        adc #$10
        ; 7D9D STD <$1E,X
        ldy #30
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; 7DA0 JSR anim_step ; 걷는 그림 진행
        jsr anim_step
        ; 7DA3 CMPX #$2C10 ; 여기도 결과를 쓰지 않는 비교
        ldx z:rX+1
        cpx #$2C
        bne L250_
        ldx z:rX
        cpx #$10
L250_:
        ; 7DA6 BNE loc_7DA8
        bne loc_7DA8
loc_7DA8:
        ; 7DA8 JSR check_furniture ; 가구와 자리 검사: C = 1 막힘, A = 닿은 자리 번호, U = 자리 기록
        jsr check_furniture
        ; 7DAB BCS loc_7DBA ; 막혔으면 이동을 되돌린다
        bcs loc_7DBA
        ; 7DAD CMPA #$00 ; 자리에 닿지 않았으면
        cmp #$00
        ; 7DAF BEQ loc_7DBE ; 벽 검사만
        beq loc_7DBE
        ; 7DB1 STU <<4,X ; +$14 = 자리의 구역 기록
        lda z:rU+1
        ldy #4
        sta (rX),y
        lda z:rU
        iny
        sta (rX),y
        ; 7DB3 JSR place_at_seat ; 의자를 그 자리로 옮기고 켠다
        jsr far_s_place_at_seat
        ; 7DB6 LDA #$01 ; 상태 1 = 자리 앞
        lda #$01
        ; 7DB8 STA <<-$0F,X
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
loc_7DBA:
        ; 7DBA LDA #$08 ; 표의 뒤쪽 네 항목 = 가구에 막힘
        lda #$08
        ; 7DBC BRA loc_7DC0
        bra loc_7DC0
loc_7DBE:
        ; 7DBE LDA #$00 ; 표의 앞쪽 네 항목 = 벽 한계 검사
        lda #$00
loc_7DC0:
        ; 7DC0 JSR resolve_block ; 방향별로 처리
        jsr resolve_block
        ; 7DC3 RTS
        rts

; 자리 앞에서 아래를 눌렀을 때: 의자에 앉는다.
seat_down:
        ; 7FE8 CLR obj14_on ; 따로 그리던 의자를 끈다
        stz a:obj14_on
        ; 7FEB LDB #$01 ; 아래쪽을 향한 것이 앉은 방향
        ldx #$01
        stx z:rB
        ; 7FED CMPB <<-3,X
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
        cmp (rP)
        ; 7FEF BEQ loc_801D ; 이미 앉아 있으면 끝
        bne *+5
        jmp loc_801D
        ; 7FF1 STB <<-3,X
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
        ; 7FF3 LDU #anim_player_sit ; 앉은 모습의 애니메이션 표, 1번
        ldx #<(anim_player_sit)
        stx z:rU
        ldx #>(anim_player_sit)
        stx z:rU+1
        ; 7FF6 JSR anim_set ; 애니메이션 시작
        jsr anim_set
        ; 7FF9 LDA <<-$0A,X ; 일어설 때 돌아갈 y를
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
        ; 7FFB STA <<$0D,X ; +$1D에 기억
        ldy #13
        sta (rX),y
        ; 7FFD LDA obj14_x ; 의자의 자리에 맞춰 앉는다
        lda a:obj14_x
        ; 8000 STA <<-$0C,X ; 두 스프라이트의 x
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
        ; 8002 STA <$1C,X
        ldy #28
        sta (rX),y
        ; 8005 LDA obj14_y ; 의자의 y에 맞춘다
        lda a:obj14_y
        ; 8008 STA <<-$0A,X ; 의자의 y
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
        ; 800A ADDA #$10 ; 둘째 스프라이트는 16픽셀 위
        clc
        adc #$10
        ; 800C STA <$1E,X
        ldy #30
        sta (rX),y
        ; 800F LDA #$01 ; +$12의 비트 0 = 앉음
        lda #$01
        ; 8011 ORA <<2,X
        ldy #2
        ora (rX),y
        ; 8013 BITA #$10 ; ? 비트 4가 켜져 있으면
        bit #$10
        ; 8015 BEQ loc_801B
        beq loc_801B
        ; 8017 ANDA #$EF ; 끈다
        and #$EF
        ; 8019 STA <<2,X
        ldy #2
        sta (rX),y
loc_801B:
        ; 801B STA <<2,X
        ldy #2
        sta (rX),y
loc_801D:
        ; 801D RTS
        rts

; 자리 앞에서 위를 눌렀을 때: 일어선다.
stand_up:
        ; 801E LDA #$01 ; 빈 의자를
        lda #$01
        ; 8020 STA obj14_on ; 다시 그린다
        sta a:obj14_on
        ; 8023 LDB #$03 ; 위쪽을 본다
        ldx #$03
        stx z:rB
        ; 8025 CMPB <<-3,X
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
        cmp (rP)
        ; 8027 BEQ loc_8044 ; 이미 위를 보고 있으면 끝
        beq loc_8044
        ; 8029 STB <<-3,X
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
        ; 802B LDU #anim_player ; 걷는 모습으로
        ldx #<(anim_player)
        stx z:rU
        ldx #>(anim_player)
        stx z:rU+1
        ; 802E JSR anim_set ; 애니메이션 시작
        jsr anim_set
        ; 8031 LDA <<2,X
        ldy #2
        lda (rX),y
        ; 8033 BITA #$01 ; 앉아 있던 것이 아니면
        bit #$01
        ; 8035 BEQ loc_8044 ; 방향만 바꾼다
        beq loc_8044
        ; 8037 ANDA #$FE ; 앉음 표시를 지운다
        and #$FE
        ; 8039 STA <<2,X
        ldy #2
        sta (rX),y
        ; 803B LDA <<$0D,X ; 앉기 전의 y로 돌아간다
        ldy #13
        lda (rX),y
        ; 803D STA <<-$0A,X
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
        ; 803F ADDA #$10 ; 둘째 스프라이트는 16픽셀 위
        clc
        adc #$10
        ; 8041 STA <$1E,X
        ldy #30
        sta (rX),y
loc_8044:
        ; 8044 RTS
        rts
leave_seat_left:
        ; 8045 LDB #$02 ; 왼쪽을 본다
        ldx #$02
        stx z:rB
        ; 8047 CMPB <<-3,X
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
        cmp (rP)
        ; 8049 BEQ loc_8056 ; 이미 왼쪽을 보고 있으면 이동만
        beq loc_8056
        ; 804B STB <<-3,X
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
        ; 804D LDU #anim_player ; 걷는 모습
        ldx #<(anim_player)
        stx z:rU
        ldx #>(anim_player)
        stx z:rU+1
        ; 8050 JSR anim_set
        jsr anim_set
        ; 8053 JSR velocity_left ; 왼쪽으로 가는 속도
        jsr velocity_left
loc_8056:
        ; 8056 LDU <<4,X ; 자리의 구역 기록
        ldy #4
        lda (rX),y
        sta z:rU+1
        iny
        lda (rX),y
        sta z:rU
        ; 8058 LDD <<-$0C,X
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
        ; 805A CMPA <<5,U ; 자리 구역의 왼쪽 끝
        ldy #5
        cmp (rU),y
        ; 805C BCS loc_807B ; 벗어났으면 자리 상태를 끝낸다
        bcc loc_807B
        ; 805E BRA loc_8080
        jmp loc_8080
leave_seat_right:
        ; 8060 LDB #$00 ; 오른쪽을 본다
        stz z:rB
        ; 8062 CMPB <<-3,X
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
        cmp (rP)
        ; 8064 BEQ loc_8071 ; 이미 오른쪽을 보고 있으면 이동만
        beq loc_8071
        ; 8066 STB <<-3,X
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
        ; 8068 LDU #anim_player ; 걷는 모습
        ldx #<(anim_player)
        stx z:rU
        ldx #>(anim_player)
        stx z:rU+1
        ; 806B JSR anim_set
        jsr anim_set
        ; 806E JSR velocity_right ; 오른쪽으로 가는 속도
        jsr velocity_right
loc_8071:
        ; 8071 LDU <<4,X ; 자리의 구역 기록
        ldy #4
        lda (rX),y
        sta z:rU+1
        iny
        lda (rX),y
        sta z:rU
        ; 8073 LDD <<-$0C,X
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
        ; 8075 CMPA <<6,U ; 자리 구역의 오른쪽 끝
        ldy #6
        cmp (rU),y
        ; 8077 BHI loc_807B ; 벗어났으면 자리 상태를 끝낸다
        beq L259_
        bcs loc_807B
L259_:
        ; 8079 BRA loc_8080
        bra loc_8080
loc_807B:
        ; 807B CLR <<-$0F,X ; 상태 0 = 보통 걷기로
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
        ; 807D CLR obj14_on ; 의자 그림을 끈다
        stz a:obj14_on
loc_8080:
        ; 8080 LDD <<-$0C,X ; 여기서는 벽 검사 없이 움직인다
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
        ; 8082 ADDD <<-2,X
        tax
        clc
        lda z:rX
        adc #<(-2)
        sta z:rP
        lda z:rX+1
        adc #>(-2)
        sta z:rP+1
        txa
        tax
        clc
        lda z:rB
        ldy #1
        adc (rP),y
        sta z:rB
        txa
        dey
        adc (rP),y
        ; 8084 STD <<-$0C,X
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
        tax
        lda z:rB
        ldy #1
        sta (rP),y
        sax
        ; 8086 STD <$1C,X ; 두 스프라이트의 x
        ldy #28
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; 8089 LDD <<-$0A,X ; y도 속도만큼
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
        ; 808B ADDD ,X
        tax
        clc
        lda z:rB
        ldy #1
        adc (rX),y
        sta z:rB
        txa
        dey
        adc (rX),y
        ; 808D STD <<-$0A,X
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
        tax
        lda z:rB
        ldy #1
        sta (rP),y
        sax
        ; 808F ADDD #$1000 ; 둘째 스프라이트는 16픽셀 위
        tax
        clc
        lda z:rB
        adc #$00
        sta z:rB
        txa
        adc #$10
        ; 8092 STD <$1E,X
        ldy #30
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; 8095 JSR anim_step ; 걷는 그림 진행
        jsr anim_step
        ; 8098 RTS
        rts

; ---- set_walk_anim: 캐릭터 종류(+$27의 비트 5-7)에 맞는 걷기 애니메이션을 시작한다 (B = 방향)
set_walk_anim:
        ; 7D6B LDU #walk_anim_tbl ; 종류별 애니메이션 표의 목록
        ldx #<(walk_anim_tbl)
        stx z:rU
        ldx #>(walk_anim_tbl)
        stx z:rU+1
        ; 7D6E LDA <$17,X ; 비트 5-7을
        ldy #23
        lda (rX),y
        ; 7D71 LSRA  ; 아래로 내려 종류 번호로
        lsr a
        ; 7D72 LSRA
        lsr a
        ; 7D73 LSRA
        lsr a
        ; 7D74 LSRA  ; 다섯 자리를 내린다
        lsr a
        ; 7D75 LSRA
        lsr a
        ; 7D76 LSLA  ; 2바이트 포인터 색인
        asl a
        ; 7D77 LDU A,U ; 이 캐릭터의 방향별 표
        tay
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        ; 7D79 JSR anim_set ; 방향 B의 애니메이션 시작
        jsr anim_set
        ; 7D7C RTS
        rts

; 계단 방에서는 위아래 속도를 0으로 둔다. 거기서는 구간 루틴이 위아래 이동을 맡는다.
start_walk:
        ; 7DC4 LDB <<-3,X ; B = 방향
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
        ; 7DC6 LDA <stage
        lda a:stage
        ; 7DC8 CMPA #$01 ; 방 1과
        cmp #$01
        ; 7DCA BEQ loc_7DD2
        beq loc_7DD2
        ; 7DCC CMPA #$03 ; 방 3이면
        cmp #$03
        ; 7DCE BEQ loc_7DD2
        beq loc_7DD2
        ; 7DD0 BRA loc_7DE3 ; 그 밖의 방
        bra loc_7DE3
loc_7DD2:
        ; 7DD2 CMPB #$01 ; 아래쪽이나
        ldx z:rB
        cpx #$01
        ; 7DD4 BEQ loc_7DDA
        beq loc_7DDA
        ; 7DD6 CMPB #$03 ; 위쪽 방향일 때
        ldx z:rB
        cpx #$03
        ; 7DD8 BNE loc_7DE3
        bne loc_7DE3
loc_7DDA:
        ; 7DDA LDD #$0000 ; 멈춘다
        stz z:rB
        lda #$00
        ; 7DDD STD ,X
        sta (rX)
        tax
        lda z:rB
        ldy #1
        sta (rX),y
        sax
        ; 7DDF STD <<-2,X ; 두 축 모두 0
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
        ; 7DE1 BRA loc_7DE6
        jmp walk_step
loc_7DE3:
        ; 7DE3 JSR set_dir_velocity ; 그 밖에는 방향대로 속도를 정한다
        jsr set_dir_velocity
loc_7DE6:
        ; 7DE6 JMP walk_step ; 움직임은 공통 처리
        jmp walk_step

; ---- set_dir_velocity: 방향(+$D)과 속도 번호에 맞춰 x속도(+$E)와 y속도(+$10)를 정한다
set_dir_velocity:
        ; 7DE9 LDU #dir_velocity_tbl ; 방향별 루틴 표
        ldx #<(dir_velocity_tbl)
        stx z:rU
        ldx #>(dir_velocity_tbl)
        stx z:rU+1
        ; 7DEC LDB <<-3,X ; 방향 0-3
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
        ; 7DEE LSLB  ; 2바이트 포인터 색인
        asl z:rB
        ; 7DEF JMP [B,U]
        ldx z:rB
        jmp (T_7DEF,x)

; ---- scale_dx: x속도에 속도 번호의 배율을 곱한 값을 D로 돌려준다 (저장하지 않음)
; 배율 표의 한 항목은 (n1, n2)다. 변화량 = v/2^n1, n2가 0이 아니면 여기에 v/2^(n1+n2)를 더한다.
; 속도 번호 0-4는 v에서 빼고(느림), 5는 그대로, 6-15는 더한다(빠름).
scale_dx:
        ; 7DF1 LDU #speed_ratio_tbl ; 배율 표
        ldx #<(speed_ratio_tbl)
        stx z:rU
        ldx #>(speed_ratio_tbl)
        stx z:rU+1
        ; 7DF4 LDA <$17,X ; +$27의 하위 4비트 = 속도 번호
        ldy #23
        lda (rX),y
        ; 7DF7 ANDA #$0F
        and #$0F
        ; 7DF9 LSLA
        asl a
        ; 7DFA CMPA #$0A ; 번호 5까지는
        cmp #$0A
        ; 7DFC BHI loc_7E02
        beq L251_
        bcs loc_7E02
L251_:
        ; 7DFE CLR <tmp_54 ; 빼는 쪽
        stz a:tmp_54
        ; 7E00 BRA loc_7E06
        bra loc_7E06
loc_7E02:
        ; 7E02 LDB #$80 ; 6부터는 더하는 쪽
        ldx #$80
        stx z:rB
        ; 7E04 STB <tmp_54
        ldx z:rB
        stx a:tmp_54
loc_7E06:
        ; 7E06 LEAU A,U ; 이 번호의 (n1, n2)
        clx
        tay
        bpl L252_
        dex
L252_:
        clc
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        ; 7E08 LDD ,U ; A = n1, B = n2
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; 7E0A TSTA  ; n1이 0이면 (번호 5)
        tax
        ; 7E0B BNE loc_7E10
        bne loc_7E10
        ; 7E0D LDD <<-2,X ; 원래 속도 그대로
        tax
        clc
        lda z:rX
        adc #<(-2)
        sta z:rP
        lda z:rX+1
        adc #>(-2)
        sta z:rP+1
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
        ; 7E0F RTS
        rts
loc_7E10:
        ; 7E10 STD <tmp_50 ; tmp_50 = n1, tmp_51 = n2
        sta a:tmp_50
        ldx z:rB
        stx a:tmp_50+1
        ; 7E12 LDD <<-2,X ; 원래 x속도
        tax
        clc
        lda z:rX
        adc #<(-2)
        sta z:rP
        lda z:rX+1
        adc #>(-2)
        sta z:rP+1
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
loc_7E14:
        ; 7E14 ASRA  ; 부호를 지키며 반으로
        cmp #$80
        ror a
        ; 7E15 RORB
        ror z:rB
        ; 7E16 DEC <tmp_50 ; n1번 되풀이
        dec a:tmp_50
        ; 7E18 BNE loc_7E14
        bne loc_7E14
        ; 7E1A STD <tmp_52 ; v/2^n1
        sta a:tmp_52
        ldx z:rB
        stx a:tmp_52+1
        ; 7E1C TST <tmp_51 ; 둘째 항이 있는가
        ldx a:tmp_51
        ; 7E1E BEQ loc_7E2A
        beq loc_7E2A
loc_7E20:
        ; 7E20 ASRA  ; 다시 n2번 반으로
        cmp #$80
        ror a
        ; 7E21 RORB
        ror z:rB
        ; 7E22 DEC <tmp_51 ; n2번 되풀이
        dec a:tmp_51
        ; 7E24 BNE loc_7E20
        bne loc_7E20
        ; 7E26 ADDD <tmp_52 ; 두 항을 더한 것이 변화량
        tax
        clc
        lda z:rB
        adc a:tmp_52+1
        sta z:rB
        txa
        adc a:tmp_52
        ; 7E28 STD <tmp_52
        sta a:tmp_52
        ldx z:rB
        stx a:tmp_52+1
loc_7E2A:
        ; 7E2A LDA <tmp_54 ; 빼기인가 더하기인가
        lda a:tmp_54
        ; 7E2C BMI loc_7E33
        bmi loc_7E33
        ; 7E2E LDD <<-2,X ; 느린 쪽: v - 변화량
        tax
        clc
        lda z:rX
        adc #<(-2)
        sta z:rP
        lda z:rX+1
        adc #>(-2)
        sta z:rP+1
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
        ; 7E30 SUBD <tmp_52
        tax
        sec
        lda z:rB
        sbc a:tmp_52+1
        sta z:rB
        txa
        sbc a:tmp_52
        ; 7E32 RTS
        rts
loc_7E33:
        ; 7E33 LDD <<-2,X ; 빠른 쪽: v + 변화량
        tax
        clc
        lda z:rX
        adc #<(-2)
        sta z:rP
        lda z:rX+1
        adc #>(-2)
        sta z:rP+1
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
        ; 7E35 ADDD <tmp_52
        tax
        clc
        lda z:rB
        adc a:tmp_52+1
        sta z:rB
        txa
        adc a:tmp_52
        ; 7E37 RTS
        rts

; ---- scale_dy: scale_dx와 같은 계산을 y속도에 한다. 결과는 D
scale_dy:
        ; 7E38 LDU #speed_ratio_tbl ; 배율 표
        ldx #<(speed_ratio_tbl)
        stx z:rU
        ldx #>(speed_ratio_tbl)
        stx z:rU+1
        ; 7E3B LDA <$17,X ; 속도 번호
        ldy #23
        lda (rX),y
        ; 7E3E ANDA #$0F
        and #$0F
        ; 7E40 LSLA
        asl a
        ; 7E41 CMPA #$0A ; 번호 5까지는
        cmp #$0A
        ; 7E43 BHI loc_7E49
        beq L253_
        bcs loc_7E49
L253_:
        ; 7E45 CLR <tmp_54 ; 빼는 쪽
        stz a:tmp_54
        ; 7E47 BRA loc_7E4D
        bra loc_7E4D
loc_7E49:
        ; 7E49 LDB #$80 ; 6부터는 더하는 쪽
        ldx #$80
        stx z:rB
        ; 7E4B STB <tmp_54
        ldx z:rB
        stx a:tmp_54
loc_7E4D:
        ; 7E4D LEAU A,U ; 이 번호의 (n1, n2)
        clx
        tay
        bpl L254_
        dex
L254_:
        clc
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        ; 7E4F LDD ,U ; A = n1, B = n2
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; 7E51 TSTA  ; n1이 0이면
        tax
        ; 7E52 BNE loc_7E57
        bne loc_7E57
        ; 7E54 LDD ,X ; 원래 속도 그대로
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; 7E56 RTS
        rts
loc_7E57:
        ; 7E57 STD <tmp_50 ; tmp_50 = n1, tmp_51 = n2
        sta a:tmp_50
        ldx z:rB
        stx a:tmp_50+1
        ; 7E59 LDD ,X
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
loc_7E5B:
        ; 7E5B ASRA  ; 부호를 지키며 반으로
        cmp #$80
        ror a
        ; 7E5C RORB
        ror z:rB
        ; 7E5D DEC <tmp_50 ; n1번 되풀이
        dec a:tmp_50
        ; 7E5F BNE loc_7E5B
        bne loc_7E5B
        ; 7E61 STD <tmp_52 ; v/2^n1
        sta a:tmp_52
        ldx z:rB
        stx a:tmp_52+1
        ; 7E63 TST <tmp_51 ; 둘째 항이 있는가
        ldx a:tmp_51
        ; 7E65 BEQ loc_7E71
        beq loc_7E71
loc_7E67:
        ; 7E67 ASRA  ; 다시 n2번 반으로
        cmp #$80
        ror a
        ; 7E68 RORB
        ror z:rB
        ; 7E69 DEC <tmp_51 ; n2번 되풀이
        dec a:tmp_51
        ; 7E6B BNE loc_7E67
        bne loc_7E67
        ; 7E6D ADDD <tmp_52 ; 두 항을 더한 것이 변화량
        tax
        clc
        lda z:rB
        adc a:tmp_52+1
        sta z:rB
        txa
        adc a:tmp_52
        ; 7E6F STD <tmp_52
        sta a:tmp_52
        ldx z:rB
        stx a:tmp_52+1
loc_7E71:
        ; 7E71 LDA <tmp_54 ; 빼기인가 더하기인가
        lda a:tmp_54
        ; 7E73 BMI loc_7E7A
        bmi loc_7E7A
        ; 7E75 LDD ,X ; 느린 쪽: v - 변화량
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; 7E77 SUBD <tmp_52
        tax
        sec
        lda z:rB
        sbc a:tmp_52+1
        sta z:rB
        txa
        sbc a:tmp_52
        ; 7E79 RTS
        rts
loc_7E7A:
        ; 7E7A LDD ,X ; 빠른 쪽: v + 변화량
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; 7E7C ADDD <tmp_52
        tax
        clc
        lda z:rB
        adc a:tmp_52+1
        sta z:rB
        txa
        adc a:tmp_52
        ; 7E7E RTS
        rts

; ---- velocity_right: 오른쪽. x속도 = 1픽셀 x 배율, y속도 = 0
velocity_right:
        ; 7E7F LDD #$0100 ; 프레임당 1.0픽셀
        stz z:rB
        lda #$01
        ; 7E82 STD <<-2,X ; 배율을 읽을 자리에 먼저 넣는다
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
        ; 7E84 JSR scale_dx ; 속도 번호의 배율
        jsr scale_dx
        ; 7E87 STD <<-2,X ; 배율을 곱한 속도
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
        tax
        lda z:rB
        ldy #1
        sta (rP),y
        sax
        ; 7E89 CLR ,X ; 위아래로는 움직이지 않는다
        tax
        cla
        sta (rX)
        sax
        ; 7E8B CLR <<1,X
        ldy #1
        tax
        cla
        sta (rX),y
        sax
        ; 7E8D RTS
        rts

; ---- velocity_left: 왼쪽. 오른쪽 속도의 부호를 바꾼다
velocity_left:
        ; 7E8E BSR velocity_right ; 오른쪽 속도를 구해서
        jsr velocity_right
        ; 7E90 COMA  ; 2의 보수로 뒤집는다
        eor #$FF
        ; 7E91 COMB
        tax
        lda z:rB
        eor #$FF
        sta z:rB
        sax
        ; 7E92 ADDD #$0001
        tax
        clc
        lda z:rB
        adc #$01
        sta z:rB
        txa
        adc #$00
        ; 7E95 STD <<-2,X ; 왼쪽은 음수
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
        ; 7E97 RTS
        rts

; ---- velocity_up: 위쪽. 원근에 맞춰 화면 가운데(x = $80)로 조금씩 모이며 올라간다
velocity_up:
        ; 7E98 BSR perspective_slope ; 가운데에서 벗어난 기울기(소수 8비트)
        jsr perspective_slope
        ; 7E9A CLRA  ; 정수부는 버린다
        cla
        ; 7E9B STD <<-2,X ; x속도에 기울기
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
        ; 7E9D JSR scale_dx ; x속도에도 같은 배율
        jsr scale_dx
        ; 7EA0 TST <<-$0C,X ; x < $80이면 오른쪽(가운데)으로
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
        sax
        ; 7EA2 BPL loc_7EA9
        bpl loc_7EA9
        ; 7EA4 COMA  ; 오른쪽 절반에서는 왼쪽으로
        eor #$FF
        ; 7EA5 COMB
        tax
        lda z:rB
        eor #$FF
        sta z:rB
        sax
        ; 7EA6 ADDD #$0001
        tax
        clc
        lda z:rB
        adc #$01
        sta z:rB
        txa
        adc #$00
loc_7EA9:
        ; 7EA9 STD <<-2,X ; 이어서 y속도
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

; ---- velocity_up_only: y속도만 위로 1픽셀 x 배율
velocity_up_only:
        ; 7EAB LDD #$0100 ; 프레임당 1.0픽셀
        stz z:rB
        lda #$01
        ; 7EAE STD ,X ; 배율을 읽을 자리에 먼저 넣는다
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        ; 7EB0 BSR scale_dy ; 속도 번호의 배율
        jsr scale_dy
        ; 7EB2 STD ,X ; y속도 저장
        sta (rX)
        tax
        lda z:rB
        ldy #1
        sta (rX),y
        sax
        ; 7EB4 RTS
        rts

; ---- velocity_down: 아래쪽. 원근에 맞춰 화면 가운데에서 바깥으로 벌어지며 내려간다
velocity_down:
        ; 7EB5 BSR perspective_slope ; 가운데에서 벗어난 기울기
        jsr perspective_slope
        ; 7EB7 CLRA  ; 정수부는 버린다
        cla
        ; 7EB8 STD <<-2,X ; x속도에 기울기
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
        ; 7EBA JSR scale_dx ; 배율 적용
        jsr scale_dx
        ; 7EBD TST <<-$0C,X ; x >= $80이면 오른쪽(바깥)으로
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
        sax
        ; 7EBF BMI loc_7EC6
        bmi loc_7EC6
        ; 7EC1 COMA  ; 왼쪽 절반에서는 왼쪽으로
        eor #$FF
        ; 7EC2 COMB
        tax
        lda z:rB
        eor #$FF
        sta z:rB
        sax
        ; 7EC3 ADDD #$0001
        tax
        clc
        lda z:rB
        adc #$01
        sta z:rB
        txa
        adc #$00
loc_7EC6:
        ; 7EC6 STD <<-2,X ; 이어서 y속도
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

; ---- velocity_down_only: y속도만 아래로 1픽셀 x 배율
velocity_down_only:
        ; 7EC8 BSR velocity_up_only ; 위쪽 속도를 구해서
        jsr velocity_up_only
        ; 7ECA COMA  ; 부호를 뒤집는다
        eor #$FF
        ; 7ECB COMB
        tax
        lda z:rB
        eor #$FF
        sta z:rB
        sax
        ; 7ECC ADDD #$0001
        tax
        clc
        lda z:rB
        adc #$01
        sta z:rB
        txa
        adc #$00
        ; 7ECF STD ,X ; 아래쪽은 음수
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        ; 7ED1 RTS
        rts

; ---- perspective_slope: 원근 기울기 |x - $80| / ($248 - y)를 소수 8비트로 구한다
; 소실점은 화면 밖 위쪽(x = $80, y = $248)이다. 나눗셈은 시프트와 빼기로 한 비트씩 한다. 결과는 D(tmp_53, tmp_54).
perspective_slope:
        ; 7ED2 LDA <<-$0C,X ; 가운데에서의 거리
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
        ; 7ED4 SUBA #$80
        sec
        sbc #$80
        ; 7ED6 BPL loc_7ED9 ; 왼쪽이면
        bpl loc_7ED9
        ; 7ED8 NEGA  ; 절댓값으로
        eor #$FF
        inc a
loc_7ED9:
        ; 7ED9 CLRB  ; 거리 x 256이 나뉘는 수
        stz z:rB
        ; 7EDA TFR D,U ; 잠시 U에 둔다
        ldx z:rB
        stx z:rU
        sta z:rU+1
        ; 7EDC LDB <<-$0A,X ; 객체의 y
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
        ; 7EDE STB <tmp_51
        ldx z:rB
        stx a:tmp_51
        ; 7EE0 CLR <tmp_50
        stz a:tmp_50
        ; 7EE2 LDD #$0248 ; 소실점의 높이
        ldx #$48
        stx z:rB
        lda #$02
        ; 7EE5 SUBD <tmp_50 ; 소실점까지 남은 높이가 나누는 수
        tax
        sec
        lda z:rB
        sbc a:tmp_50+1
        sta z:rB
        txa
        sbc a:tmp_50
        ; 7EE7 CMPD #$0000
        cmp #$00
        bne L255_
        ldx z:rB
        cpx #$00
L255_:
        ; 7EEB BEQ loc_7F18 ; 0이면 나누지 않는다 (y는 최대 $FF라서 실제로는 0이 되지 않는다)
        beq loc_7F18
        ; 7EED CLR <tmp_52 ; 자릿수
        stz a:tmp_52
        ; 7EEF CLR <tmp_53 ; 몫의 윗자리
        stz a:tmp_53
loc_7EF1:
        ; 7EF1 INC <tmp_52 ; 나누는 수를 왼쪽 끝까지 밀며
        inc a:tmp_52
        ; 7EF3 LSLB
        asl z:rB
        ; 7EF4 ROLA
        rol a
        ; 7EF5 BCC loc_7EF1 ; 자릿수를 센다
        bcc loc_7EF1
        ; 7EF7 RORA  ; 넘친 한 비트를 되돌린다
        ror a
        ; 7EF8 RORB
        ror z:rB
        ; 7EF9 STD <tmp_50 ; 맞춰진 나누는 수
        sta a:tmp_50
        ldx z:rB
        stx a:tmp_50+1
        ; 7EFB TFR U,D ; 나뉘는 수
        ldx z:rU
        stx z:rB
        lda z:rU+1
        ; 7EFD CLR <tmp_54 ; 몫의 아랫자리
        stz a:tmp_54
loc_7EFF:
        ; 7EFF LSL <tmp_54 ; 몫을 한 자리 올리고
        asl a:tmp_54
        ; 7F01 ROL <tmp_53
        rol a:tmp_53
        ; 7F03 CMPD <tmp_50 ; 뺄 수 있으면
        cmp a:tmp_50
        bne L256_
        ldx z:rB
        cpx a:tmp_50+1
L256_:
        ; 7F06 BCS loc_7F0C ; 뺄 수 없으면 몫의 비트는 0
        bcc loc_7F0C
        ; 7F08 SUBD <tmp_50 ; 빼고
        tax
        sec
        lda z:rB
        sbc a:tmp_50+1
        sta z:rB
        txa
        sbc a:tmp_50
        ; 7F0A INC <tmp_54 ; 몫의 비트를 1로
        inc a:tmp_54
loc_7F0C:
        ; 7F0C DEC <tmp_52 ; 자릿수만큼 했으면 끝
        dec a:tmp_52
        ; 7F0E BEQ loc_7F16
        beq loc_7F16
        ; 7F10 LSR <tmp_50 ; 나누는 수를 한 자리 내린다
        lsr a:tmp_50
        ; 7F12 ROR <tmp_51
        ror a:tmp_51
        ; 7F14 BRA loc_7EFF ; 다음 자리
        bra loc_7EFF
loc_7F16:
        ; 7F16 LDD <tmp_53 ; D = 몫
        ldx a:tmp_53+1
        stx z:rB
        lda a:tmp_53
loc_7F18:
        ; 7F18 RTS
        rts

; ---- resolve_block: 방향별로 벽 한계를 검사하거나(A = 0) 이동을 되돌린다(A = 8)
resolve_block:
        ; 7F19 LDB <<-3,X ; 방향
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
        ; 7F1B LSLB  ; 2바이트 포인터 색인
        asl z:rB
        ; 7F1C STA <tmp_54 ; A = 0 또는 8을
        sta a:tmp_54
        ; 7F1E ADDB <tmp_54 ; 색인에 더해 표의 앞뒤 절반을 고른다
        lda z:rB
        clc
        adc a:tmp_54
        sta z:rB
        ; 7F20 LDU #block_tbl
        ldx #<(block_tbl)
        stx z:rU
        ldx #>(block_tbl)
        stx z:rU+1
        ; 7F23 JMP [B,U] ; 방향별 루틴으로
        ldx z:rB
        jmp (T_7F23,x)

; ---- limit_right: 오른쪽 벽을 넘으면 x 이동을 되돌린다. 오른쪽 벽은 왼쪽 벽 표를 좌우로 뒤집어 쓴다
limit_right:
        ; 7F25 LDA <<-$0C,X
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
        ; 7F27 CMPA #$B8 ; x가 $B8 이하면 벽까지 갈 수 없다
        cmp #$B8
        ; 7F29 BLS loc_7F3F
        bcc loc_7F3F
        beq loc_7F3F
        ; 7F2B BSR room_wall_index ; U = 벽 표, B = y / 8
        jsr room_wall_index
        ; 7F2D LDB B,U ; 이 높이의 왼쪽 벽 x
        ldy z:rB
        tax
        lda (rU),y
        sta z:rB
        sax
        ; 7F2F NEGB  ; 부호를 바꾸면 오른쪽 벽 x
        tax
        lda z:rB
        eor #$FF
        inc a
        sta z:rB
        sax
        ; 7F30 STB <tmp_50
        ldx z:rB
        stx a:tmp_50
        ; 7F32 CMPA <tmp_50 ; 벽을 넘지 않았으면
        cmp a:tmp_50
        ; 7F34 BCS loc_7F3F ; 그대로 둔다
        bcc loc_7F3F

; ---- undo_right: 이번 프레임의 x 이동을 되돌린다
undo_right:
        ; 7F36 LDD <<-$0C,X ; 움직이기 전의 x로
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
        ; 7F38 SUBD <<-2,X ; 이번 프레임의 이동량을 뺀다
        tax
        clc
        lda z:rX
        adc #<(-2)
        sta z:rP
        lda z:rX+1
        adc #>(-2)
        sta z:rP+1
        txa
        tax
        sec
        lda z:rB
        ldy #1
        sbc (rP),y
        sta z:rB
        txa
        dey
        sbc (rP),y
        ; 7F3A STD <<-$0C,X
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
        tax
        lda z:rB
        ldy #1
        sta (rP),y
        sax
        ; 7F3C STA <$1C,X ; 둘째 스프라이트도 같은 x
        ldy #28
        sta (rX),y
loc_7F3F:
        ; 7F3F RTS
        rts

; ---- room_wall_index: U = 이 방의 왼쪽 벽 표, B = 객체의 y / 8 (A는 바꾸지 않음)
room_wall_index:
        ; 7F40 LDU #left_wall_x ; 보통 방의 벽
        ldx #<(left_wall_x)
        stx z:rU
        ldx #>(left_wall_x)
        stx z:rU+1
        ; 7F43 LDB <stage
        ldx a:stage
        stx z:rB
        ; 7F45 CMPB #$06 ; 방 6만
        ldx z:rB
        cpx #$06
        ; 7F47 BNE loc_7F4C
        bne loc_7F4C
        ; 7F49 LDU #left_wall_x_room6 ; 벽이 더 안쪽에 있다
        ldx #<(left_wall_x_room6)
        stx z:rU
        ldx #>(left_wall_x_room6)
        stx z:rU+1
loc_7F4C:
        ; 7F4C LDB <<-$0A,X ; 벽은 높이에 따라 비스듬하므로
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
        ; 7F4E ANDB #$F8 ; 8픽셀 단위로 찾는다
        tax
        lda z:rB
        and #$F8
        sta z:rB
        sax
        ; 7F50 LSRB
        lsr z:rB
        ; 7F51 LSRB
        lsr z:rB
        ; 7F52 LSRB
        lsr z:rB
        ; 7F53 RTS
        rts

; ---- limit_down: 화면 맨 아래(y = 0)를 넘지 못하게 한다
limit_down:
        ; 7F54 LDA <<-$0A,X ; y가 0이면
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
        ; 7F56 BNE loc_7F5D
        bne loc_7F5D
        ; 7F58 INC <<-$0A,X ; 1로 올린다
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
        inc a
        sta (rP)
        sax
        ; 7F5A INCA
        inc a
        ; 7F5B BRA loc_7F67
        bra loc_7F67
loc_7F5D:
        ; 7F5D CMPA #$F0 ; $F0 이상이면 0 아래로 넘어간 것
        cmp #$F0
        ; 7F5F BCS loc_7F70 ; 정상 범위
        bcc loc_7F70
        ; 7F61 LDD <<-$0A,X ; 이번 이동을 되돌린다
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
        ; 7F63 SUBD ,X ; 이번 프레임의 이동량
        tax
        sec
        lda z:rB
        ldy #1
        sbc (rX),y
        sta z:rB
        txa
        dey
        sbc (rX),y
        ; 7F65 STD <<-$0A,X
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
        tax
        lda z:rB
        ldy #1
        sta (rP),y
        sax
loc_7F67:
        ; 7F67 ADDA #$10 ; 둘째 스프라이트는 16픽셀 위
        clc
        adc #$10
        ; 7F69 STA <$1E,X
        ldy #30
        sta (rX),y
        ; 7F6C CLR <<-2,X ; 옆으로 벌어지는 속도도 없앤다
        tax
        clc
        lda z:rX
        adc #<(-2)
        sta z:rP
        lda z:rX+1
        adc #>(-2)
        sta z:rP+1
        txa
        cla
        sta (rP)
        ; 7F6E CLR <<-1,X
        tax
        clc
        lda z:rX
        adc #<(-1)
        sta z:rP
        lda z:rX+1
        adc #>(-1)
        sta z:rP+1
        txa
        cla
        sta (rP)
loc_7F70:
        ; 7F70 RTS
        rts

; ---- undo_down: 아래로 가다 가구에 막혔을 때 이동을 되돌린다
undo_down:
        ; 7F71 LDA <<2,X ; 이동 표시
        ldy #2
        lda (rX),y
        ; 7F73 BITA #$02 ; 이번에 x가 1픽셀 이상 바뀌었으면
        bit #$02
        ; 7F75 BEQ loc_7F86
        beq loc_7F86
        ; 7F77 LDD <<-$0C,X ; x도 되돌리고
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
        ; 7F79 SUBD <<-2,X
        tax
        clc
        lda z:rX
        adc #<(-2)
        sta z:rP
        lda z:rX+1
        adc #>(-2)
        sta z:rP+1
        txa
        tax
        sec
        lda z:rB
        ldy #1
        sbc (rP),y
        sta z:rB
        txa
        dey
        sbc (rP),y
        ; 7F7B STD <<-$0C,X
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
        tax
        lda z:rB
        ldy #1
        sta (rP),y
        sax
        ; 7F7D STA <$1C,X
        ldy #28
        sta (rX),y
        ; 7F80 LDA <<2,X ; 표시를
        ldy #2
        lda (rX),y
        ; 7F82 ANDA #$FD ; 지운다
        and #$FD
        ; 7F84 STA <<2,X
        ldy #2
        sta (rX),y
loc_7F86:
        ; 7F86 LDD <<-$0A,X ; y를 되돌린다
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
        ; 7F88 SUBD ,X ; 이번 프레임의 이동량
        tax
        sec
        lda z:rB
        ldy #1
        sbc (rX),y
        sta z:rB
        txa
        dey
        sbc (rX),y
        ; 7F8A STD <<-$0A,X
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
        tax
        lda z:rB
        ldy #1
        sta (rP),y
        sax
        ; 7F8C ADDA #$10 ; 둘째 스프라이트는 16픽셀 위
        clc
        adc #$10
        ; 7F8E STA <$1E,X
        ldy #30
        sta (rX),y
        ; 7F91 RTS
        rts

; ---- limit_up: 위쪽 벽(y = $AD, 방 6은 $90)을 넘지 못하게 한다
limit_up:
        ; 7F92 LDA #$AD ; 보통 방의 위쪽 한계
        lda #$AD
        ; 7F94 LDB <stage
        ldx a:stage
        stx z:rB
        ; 7F96 CMPB #$06 ; 방 6은
        ldx z:rB
        cpx #$06
        ; 7F98 BNE loc_7F9C
        bne loc_7F9C
        ; 7F9A LDA #$90 ; 한계가 더 아래에 있다
        lda #$90
loc_7F9C:
        ; 7F9C CMPA <<-$0A,X ; 한계보다 아래면
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        cmp (rP)
        ; 7F9E BHI loc_7FAF ; 그대로 둔다
        beq L257_
        bcs loc_7FAF
L257_:
        ; 7FA0 LDD <<-$0A,X ; y 이동을 되돌린다
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
        ; 7FA2 SUBD ,X ; 이번 프레임의 이동량
        tax
        sec
        lda z:rB
        ldy #1
        sbc (rX),y
        sta z:rB
        txa
        dey
        sbc (rX),y
        ; 7FA4 STD <<-$0A,X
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
        tax
        lda z:rB
        ldy #1
        sta (rP),y
        sax
        ; 7FA6 ADDA #$10 ; 둘째 스프라이트는 16픽셀 위
        clc
        adc #$10
        ; 7FA8 STA <$1E,X
        ldy #30
        sta (rX),y
        ; 7FAB CLR <<-2,X ; 가운데로 모이는 속도도 없앤다
        tax
        clc
        lda z:rX
        adc #<(-2)
        sta z:rP
        lda z:rX+1
        adc #>(-2)
        sta z:rP+1
        txa
        cla
        sta (rP)
        ; 7FAD CLR <<-1,X
        tax
        clc
        lda z:rX
        adc #<(-1)
        sta z:rP
        lda z:rX+1
        adc #>(-1)
        sta z:rP+1
        txa
        cla
        sta (rP)
loc_7FAF:
        ; 7FAF RTS
        rts

; ---- undo_up: 위로 가다 가구에 막혔을 때 이동을 되돌린다 (undo_down과 내용이 같다)
undo_up:
        ; 7FB0 LDA <<2,X ; 이동 표시
        ldy #2
        lda (rX),y
        ; 7FB2 BITA #$02 ; 이번에 x가 1픽셀 이상 바뀌었으면
        bit #$02
        ; 7FB4 BEQ loc_7FC5
        beq loc_7FC5
        ; 7FB6 LDD <<-$0C,X ; x도 되돌리고
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
        ; 7FB8 SUBD <<-2,X
        tax
        clc
        lda z:rX
        adc #<(-2)
        sta z:rP
        lda z:rX+1
        adc #>(-2)
        sta z:rP+1
        txa
        tax
        sec
        lda z:rB
        ldy #1
        sbc (rP),y
        sta z:rB
        txa
        dey
        sbc (rP),y
        ; 7FBA STD <<-$0C,X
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
        tax
        lda z:rB
        ldy #1
        sta (rP),y
        sax
        ; 7FBC STA <$1C,X
        ldy #28
        sta (rX),y
        ; 7FBF LDA <<2,X ; 표시를
        ldy #2
        lda (rX),y
        ; 7FC1 ANDA #$FD ; 지운다
        and #$FD
        ; 7FC3 STA <<2,X
        ldy #2
        sta (rX),y
loc_7FC5:
        ; 7FC5 LDD <<-$0A,X ; y를 되돌린다
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
        ; 7FC7 SUBD ,X ; 이번 프레임의 이동량
        tax
        sec
        lda z:rB
        ldy #1
        sbc (rX),y
        sta z:rB
        txa
        dey
        sbc (rX),y
        ; 7FC9 STD <<-$0A,X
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
        tax
        lda z:rB
        ldy #1
        sta (rP),y
        sax
        ; 7FCB ADDA #$10 ; 둘째 스프라이트는 16픽셀 위
        clc
        adc #$10
        ; 7FCD STA <$1E,X
        ldy #30
        sta (rX),y
        ; 7FD0 RTS
        rts

; ---- limit_left: 왼쪽 벽을 넘으면 x 이동을 되돌린다
limit_left:
        ; 7FD1 LDA <<-$0C,X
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
        ; 7FD3 CMPA #$48 ; x가 $48 이상이면 벽까지 갈 수 없다
        cmp #$48
        ; 7FD5 BCC loc_7FE7
        bcs loc_7FE7
        ; 7FD7 LBSR room_wall_index ; U = 벽 표, B = y / 8
        jsr room_wall_index
        ; 7FDA CMPA B,U ; 벽보다 오른쪽이면
        ldy z:rB
        cmp (rU),y
        ; 7FDC BHI loc_7FE7 ; 그대로 둔다
        beq L258_
        bcs loc_7FE7
L258_:

; ---- undo_left: 이번 프레임의 x 이동을 되돌린다 (undo_right와 내용이 같다)
undo_left:
        ; 7FDE LDD <<-$0C,X ; 움직이기 전의 x로
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
        ; 7FE0 SUBD <<-2,X ; 이번 프레임의 이동량을 뺀다
        tax
        clc
        lda z:rX
        adc #<(-2)
        sta z:rP
        lda z:rX+1
        adc #>(-2)
        sta z:rP+1
        txa
        tax
        sec
        lda z:rB
        ldy #1
        sbc (rP),y
        sta z:rB
        txa
        dey
        sbc (rP),y
        ; 7FE2 STD <<-$0C,X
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
        tax
        lda z:rB
        ldy #1
        sta (rP),y
        sax
        ; 7FE4 STA <$1C,X ; 둘째 스프라이트도 같은 x
        ldy #28
        sta (rX),y
loc_7FE7:
        ; 7FE7 RTS
        rts
