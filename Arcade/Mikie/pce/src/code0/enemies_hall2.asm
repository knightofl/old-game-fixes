; CODE0: 아케이드 코드 B7EA - BA3C 를 옮긴 것(원본: src/main/enemies_hall2.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- room3_chaser2: 방 3의 obj13 (방 1의 $B6B0과 같은 구성)
; 들어온 뒤 $20프레임은 움직이지 않고, 가로에서 세로로 방향을 바꿀 때도 $20프레임 멈춘다.
room3_chaser2:
        ; B7EA LDX #obj13_ix
        ldx #<(obj13_ix)
        stx z:rX
        ldx #>(obj13_ix)
        stx z:rX+1
        ; B7ED TST <<-$10,X ; 없으면 끝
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
        ; B7EF BEQ loc_B83C ; 끝
        bne *+5
        jmp loc_B83C
        ; B7F1 LDA <<-$0F,X ; 상태 $0A = 문이나 박치기에 맞아 쓰러진 상태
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
        ; B7F3 CMPA #$0A
        cmp #$0A
        ; B7F5 LBEQ enemy_down ; 일어날 때까지 기다리는 처리로
        bne *+5
        jmp enemy_down
        ; B7F9 LDA <<$0C,X ; 등장 직후의 대기 시간
        ldy #12
        lda (rX),y
        ; B7FB CMPA #$20 ; $20프레임이 지났는가
        cmp #$20
        ; B7FD BHI loc_B802
        beq L544_
        bcs loc_B802
L544_:
        ; B7FF INC <<$0C,X ; 아직이면 세기만 한다
        ldy #12
        lda (rX),y
        inc a
        sta (rX),y
        ; B801 RTS
        rts
loc_B802:
        ; B802 LDA <<3,X ; 방향 전환 뒤 멈춰 있는가
        ldy #3
        lda (rX),y
        ; B804 BEQ loc_B80D
        beq loc_B80D
        ; B806 DEC <<4,X ; 멈춤 시간 감소
        ldy #4
        lda (rX),y
        dec a
        sta (rX),y
        ; B808 BNE loc_B80C ; 아직 멈춰 있다
        bne loc_B80C
        ; B80A CLR <<3,X ; 다 지났으면 다시 움직인다
        ldy #3
        cla
        sta (rX),y
loc_B80C:
        ; B80C RTS
        rts
loc_B80D:
        ; B80D LDU #corridor3_obj13_tbl ; 방 3의 구간별 처리 표
        ldx #<(corridor3_obj13_tbl)
        stx z:rU
        ldx #>(corridor3_obj13_tbl)
        stx z:rU+1
        ; B810 LDY #obj0_ix ; Y = 주인공
        ldx #<(obj0_ix)
        stx z:rY
        ldx #>(obj0_ix)
        stx z:rY+1
        ; B814 LDA <<8,X ; 이전 방향을 보관
        ldy #8
        lda (rX),y
        ; B816 PSHS A
        pha
        ; B818 LDA <<-$0E,X ; 자기 구간 번호로
        tax
        clc
        lda z:rX
        adc #<(-14)
        sta z:rP
        lda z:rX+1
        adc #>(-14)
        sta z:rP+1
        txa
        lda (rP)
        ; B81A LSLA
        asl a
        ; B81B JSR [A,U] ; 새 방향을 B로 얻는다
        tax
        jsr JT_B81B
        ; B81D PULS A ; A = 이전 방향, B = 새 방향
        pla
        ; B81F BITA #$0C ; 이전이 세로 방향이었으면 멈추지 않는다
        bit #$0C
        ; B821 BNE loc_B82D
        bne loc_B82D
        ; B823 BITB #$0C ; 새 방향이 가로여도 멈추지 않는다
        lda z:rB
        and #$0C
        ; B825 BEQ loc_B82D
        beq loc_B82D
        ; B827 LDA #$20 ; 가로에서 세로로 바뀌면 $20프레임 멈춤
        lda #$20
        ; B829 STA <<4,X
        ldy #4
        sta (rX),y
        ; B82B STA <<3,X
        ldy #3
        sta (rX),y
loc_B82D:
        ; B82D STB <<8,X ; 새 방향 기록
        lda z:rB
        ldy #8
        sta (rX),y
        ; B82F JSR turn_on_stairs ; 보는 방향이 달라졌는지
        jsr turn_on_stairs
        ; B832 BCC loc_B837
        bcc loc_B837
        ; B834 JSR set_walk_anim ; 달라졌으면 그 방향의 걷기 그림으로
        jsr set_walk_anim
loc_B837:
        ; B837 LDB <<8,X ; 이동 방향
        ldy #8
        lda (rX),y
        sta z:rB
        ; B839 JSR stairs_room3_move ; 방 3의 구간 규칙에 따라 이동
        jsr stairs_room3_move
loc_B83C:
        ; B83C RTS
        rts

; ---- hall_thrower: 복도에서 물건을 던지는 인물(obj2)과 날아가는 물건(obj3)을 처리한다
; obj2 상태(+1): 0 대기, 1 화면 끝에서 걸어 나옴, 2 조준, 3 던진 뒤. +3 = 남은 시간.
; obj3 상태(+1): 0 날아감, 1 부딪혀 멈춤. +$0D는 진행 방향(0 = 오른쪽).
hall_thrower:
        ; B864 LDX #obj2_ix ; X = 던지는 인물
        ldx #<(obj2_ix)
        stx z:rX
        ldx #>(obj2_ix)
        stx z:rX+1
        ; B867 LDU #obj3_ix ; U = 물건
        ldx #<(obj3_ix)
        stx z:rU
        ldx #>(obj3_ix)
        stx z:rU+1
        ; B86A LDY #corridor_thrower_tbl
        ldx #<(corridor_thrower_tbl)
        stx z:rY
        ldx #>(corridor_thrower_tbl)
        stx z:rY+1
        ; B86E LDA <<-$0F,X ; 상태별 처리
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
        ; B870 LSLA
        asl a
        ; B871 JSR [A,Y]
        tax
        jsr JT_B871
        ; B873 JMP thrown_step ; 이어서 물건을 움직인다
        jmp thrown_step

; ---- thrower_aim: 상태 2. 조준이 끝나면 던진다
thrower_aim:
        ; B98E DEC <<-$0D,X ; 조준 시간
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
        ; B990 BNE loc_B9A1
        bne loc_B9A1
        ; B992 JSR snd_hall_throw ; 던지는 소리
        jsr far_s_snd_hall_throw
        ; B995 LDA #$B5 ; 던진 자세
        lda #$B5
        ; B997 STA <<-8,X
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
        ; B999 LDA #$80 ; $80프레임 뒤에 사라진다
        lda #$80
        ; B99B STA <<-$0D,X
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
        ; B99D STA <<2,U ; 물건의 +$12를 켜서 날아가게 한다
        ldy #2
        sta (rU),y
        ; B99F INC <<-$0F,X ; 상태 3으로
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
loc_B9A1:
        ; B9A1 RTS
        rts

; ---- thrower_leave: 상태 3. 잠시 서 있다가 사라지고, 난이도에 따라 다음 등장 시각을 정한다
thrower_leave:
        ; B9A2 DEC <<-$0D,X ; 남은 시간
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
        ; B9A4 BNE loc_B9A1
        bne loc_B9A1
        ; B9A6 LDB #$03 ; 3번 항목 = 다음 등장까지의 시간
        ldx #$03
        stx z:rB
        ; B9A8 LDY #level_tbl_corridor ; 방 1의 난이도 표
        ldx #<(level_tbl_corridor)
        stx z:rY
        ldx #>(level_tbl_corridor)
        stx z:rY+1
        ; B9AC JSR level_param
        jsr level_param
        ; B9AF STB <<-$0D,X ; 다음 등장까지 (두 프레임에 1씩 준다)
        tax
        clc
        lda z:rX
        adc #<(-13)
        sta z:rP
        lda z:rX+1
        adc #>(-13)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; B9B1 CLRA
        cla
        ; B9B2 STA <<-$10,X ; 인물을 지운다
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
        ; B9B4 STA <<-$0F,X ; 상태 0으로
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
        ; B9B6 STA <<9,X
        ldy #9
        sta (rX),y
        ; B9B8 RTS
        rts

; ---- thrown_step: 날아가는 물건(obj3)의 상태별 처리
thrown_step:
        ; B9B9 LDA <<-$10,U ; 물건이 없으면 끝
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
        ; B9BB BEQ loc_B9A1
        beq loc_B9A1
        ; B9BD LDA <<2,U ; 아직 손에 들려 있으면 끝
        ldy #2
        lda (rU),y
        ; B9BF BEQ loc_B9A1 ; 아직 손에 있다
        bne *+5
        jmp loc_B9A1
        ; B9C1 LDY #corridor_missile_tbl ; 상태별 처리 표
        ldx #<(corridor_missile_tbl)
        stx z:rY
        ldx #>(corridor_missile_tbl)
        stx z:rY+1
        ; B9C5 LDA <<-$0F,U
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
        ; B9C7 LSLA
        asl a
        ; B9C8 JMP [A,Y]
        tax
        jmp (T_B9C8,x)

; ---- thrown_end: 상태 1. $40프레임 뒤에 물건을 지운다
thrown_end:
        ; BA2F DEC <<-$0D,U ; 부딪힌 그림을 보이는 시간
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
        dec a
        sta (rP)
        ; BA31 BNE loc_BA3C
        bne loc_BA3C
        ; BA33 CLRA
        cla
        ; BA34 STA <<-$10,U ; 물건을 끄고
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
        ; BA36 STA <<-$0F,U ; 상태와 표시를 처음으로
        tax
        clc
        lda z:rU
        adc #<(-15)
        sta z:rP
        lda z:rU+1
        adc #>(-15)
        sta z:rP+1
        txa
        sta (rP)
        ; BA38 STA <<2,U ; 다시 손에 들린 상태
        ldy #2
        sta (rU),y
        ; BA3A STA <<9,U
        ldy #9
        sta (rU),y
loc_BA3C:
        ; BA3C RTS
        rts
