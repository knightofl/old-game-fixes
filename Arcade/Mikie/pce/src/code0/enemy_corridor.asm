; CODE0: 아케이드 코드 B42B - B702 를 옮긴 것(원본: src/main/enemy_corridor.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- corridor1_obj1: 방 1에서 obj1이 주인공을 쫓는다
; 복도는 구간 번호(+2)로 나뉜다: 0 가운데 층, 1-4 층을 잇는 통로, 5 아래층, 6 위층.
; 방향은 조이스틱 비트(1 왼쪽, 2 오른쪽, 4 위, 8 아래)로 +$18에 둔다. 구간별 루틴이 새 방향을 B로 돌려준다.
corridor1_obj1:
        ; B42B LDX #obj1_ix
        ldx #<(obj1_ix)
        stx z:rX
        ldx #>(obj1_ix)
        stx z:rX+1
        ; B42E TST <<-$10,X ; 없는 객체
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
        ; B430 BEQ corridor1_none
        bne *+5
        jmp corridor1_none
        ; B432 LDA <<-$0F,X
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
        ; B434 CMPA #$0A ; 쓰러진 상태
        cmp #$0A
        ; B436 LBEQ enemy_down ; 일어나기 처리
        bne *+5
        jmp enemy_down
        ; B43A LDA <<3,X ; +$13 = 잠시 멈춤
        ldy #3
        lda (rX),y
        ; B43C BEQ corridor1_decide ; 멈춤이 아니면 방향 결정으로
        beq corridor1_decide
        ; B43E DEC <<4,X ; 멈춤 시간
        ldy #4
        lda (rX),y
        dec a
        sta (rX),y
        ; B440 BNE corridor1_obj1_ret ; 아직 머뭇거리는 중
        bne corridor1_obj1_ret
        ; B442 CLR <<3,X ; 다시 움직인다
        ldy #3
        cla
        sta (rX),y
corridor1_obj1_ret:
        ; B444 RTS
        rts
corridor1_decide:
        ; B445 DEC <<-$0D,X ; 방향 결정까지 남은 프레임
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
        ; B447 BNE corridor1_walk ; 가던 대로
        beq *+5
        jmp corridor1_walk
        ; B449 LDA #$0C ; 12프레임마다
        lda #$0C
        ; B44B STA <<-$0D,X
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
        ; B44D LDU #corridor1_obj1_tbl ; 구간별 방향 결정
        ldx #<(corridor1_obj1_tbl)
        stx z:rU
        ldx #>(corridor1_obj1_tbl)
        stx z:rU+1
        ; B450 LDY #obj0_ix ; 목표 = 주인공
        ldx #<(obj0_ix)
        stx z:rY
        ldx #>(obj0_ix)
        stx z:rY+1
        ; B454 LDA <<8,X ; 이전 방향 보관
        ldy #8
        lda (rX),y
        ; B456 PSHS A
        pha
        ; B458 LDA <<-$0E,X ; 추적자가 있는 구간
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
        ; B45A LSLA
        asl a
        ; B45B JSR [A,U]
        tax
        jsr JT_B45B
        ; B45D PULS A
        pla
        ; B45F BITA #$0C ; 원래 위아래로 가던 중이면 그대로
        bit #$0C
        ; B461 BNE corridor1_turn ; 머뭇거리지 않는다
        bne corridor1_turn
        ; B463 BITB #$0C ; 새로 위아래로 꺾는가
        lda z:rB
        and #$0C
        ; B465 BEQ corridor1_turn ; 좌우로 가는 것이면 바로
        beq corridor1_turn
        ; B467 PSHS B
        ldx z:rB
        phx
        ; B469 LDB #$02 ; 항목 2 = 꺾기 전에 머뭇거리는 시간
        ldx #$02
        stx z:rB
        ; B46B LDY #level_tbl_corridor ; 복도의 난이도 표
        ldx #<(level_tbl_corridor)
        stx z:rY
        ldx #>(level_tbl_corridor)
        stx z:rY+1
        ; B46F JSR level_param
        jsr level_param
        ; B472 STB <<4,X ; 멈출 시간
        lda z:rB
        ldy #4
        sta (rX),y
        ; B474 PULS B
        plx
        stx z:rB
        ; B476 LDA #$01 ; 멈춤 시작
        lda #$01
        ; B478 STA <<3,X
        ldy #3
        sta (rX),y
corridor1_turn:
        ; B47A STB <<8,X ; 새 방향 비트
        lda z:rB
        ldy #8
        sta (rX),y
        ; B47C JSR turn_on_stairs ; 방향이 바뀌었는가(C = 1)
        jsr turn_on_stairs
        ; B47F BCC corridor1_walk ; 그림은 그대로
        bcc corridor1_walk
        ; B481 JSR set_walk_anim ; 새 방향의 그림
        jsr set_walk_anim
corridor1_walk:
        ; B484 LDB <<8,X ; 지금 방향 비트
        ldy #8
        lda (rX),y
        sta z:rB
        ; B486 JSR stairs_room1_move ; 방 1의 구간 규칙으로 이동
        jsr stairs_room1_move
corridor1_none:
        ; B489 RTS
        rts

; ---- corridor3_obj1: 방 3에서 obj1이 주인공을 쫓는다 (corridor1_obj1과 같은 구조)
; 구간: 0 위층, 1-4 통로, 5 가운데 층, 6 아래층.
corridor3_obj1:
        ; B594 LDX #obj1_ix
        ldx #<(obj1_ix)
        stx z:rX
        ldx #>(obj1_ix)
        stx z:rX+1
        ; B597 TST <<-$10,X ; 없는 객체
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
        ; B599 BEQ corridor3_none
        bne *+5
        jmp corridor3_none
        ; B59B LDA <<-$0F,X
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
        ; B59D CMPA #$0A ; 쓰러진 상태
        cmp #$0A
        ; B59F LBEQ enemy_down ; 일어나기 처리
        bne *+5
        jmp enemy_down
        ; B5A3 LDA <<3,X ; 잠시 멈춤
        ldy #3
        lda (rX),y
        ; B5A5 BEQ corridor3_decide ; 멈춤이 아니면 방향 결정으로
        beq corridor3_decide
        ; B5A7 DEC <<4,X ; 멈춤 시간
        ldy #4
        lda (rX),y
        dec a
        sta (rX),y
        ; B5A9 BNE corridor3_obj1_ret ; 아직 머뭇거리는 중
        bne corridor3_obj1_ret
        ; B5AB CLR <<3,X ; 다시 움직인다
        ldy #3
        cla
        sta (rX),y
corridor3_obj1_ret:
        ; B5AD RTS
        rts
corridor3_decide:
        ; B5AE DEC <<-$0D,X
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
        ; B5B0 BNE corridor3_keep ; 가던 대로
        beq *+5
        jmp corridor3_keep
        ; B5B2 LDA #$0C ; 12프레임마다 방향 결정
        lda #$0C
        ; B5B4 STA <<-$0D,X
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
        ; B5B6 LDU #corridor3_obj1_tbl ; 구간별 방향 결정
        ldx #<(corridor3_obj1_tbl)
        stx z:rU
        ldx #>(corridor3_obj1_tbl)
        stx z:rU+1
        ; B5B9 LDY #obj0_ix ; 목표 = 주인공
        ldx #<(obj0_ix)
        stx z:rY
        ldx #>(obj0_ix)
        stx z:rY+1
        ; B5BD LDA <<8,X ; 이전 방향 보관
        ldy #8
        lda (rX),y
        ; B5BF PSHS A
        pha
        ; B5C1 LDA <<-$0E,X ; 추적자가 있는 구간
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
        ; B5C3 LSLA
        asl a
        ; B5C4 JSR [A,U]
        tax
        jsr JT_B5C4
        ; B5C6 PULS A
        pla
        ; B5C8 BITA #$0C ; 원래 위아래로 가던 중이면 그대로
        bit #$0C
        ; B5CA BNE corridor3_turn ; 머뭇거리지 않는다
        bne corridor3_turn
        ; B5CC BITB #$0C ; 새로 위아래로 꺾는가
        lda z:rB
        and #$0C
        ; B5CE BEQ corridor3_turn ; 좌우로 가는 것이면 바로
        beq corridor3_turn
        ; B5D0 PSHS B
        ldx z:rB
        phx
        ; B5D2 LDB #$02 ; 항목 2 = 머뭇거리는 시간
        ldx #$02
        stx z:rB
        ; B5D4 LDY #level_tbl_corridor ; 복도의 난이도 표
        ldx #<(level_tbl_corridor)
        stx z:rY
        ldx #>(level_tbl_corridor)
        stx z:rY+1
        ; B5D8 JSR level_param
        jsr level_param
        ; B5DB STB <<4,X ; 멈출 시간
        lda z:rB
        ldy #4
        sta (rX),y
        ; B5DD PULS B
        plx
        stx z:rB
        ; B5DF LDA #$01 ; 멈춤 시작
        lda #$01
        ; B5E1 STA <<3,X
        ldy #3
        sta (rX),y
corridor3_turn:
        ; B5E3 STB <<8,X ; 새 방향 비트
        lda z:rB
        ldy #8
        sta (rX),y
        ; B5E5 JSR turn_on_stairs ; 방향이 바뀌었는가(C = 1)
        jsr turn_on_stairs
        ; B5E8 BCC corridor3_walk ; 그림은 그대로
        bcc corridor3_walk
        ; B5EA JSR set_walk_anim ; 새 방향의 그림
        jsr set_walk_anim
corridor3_walk:
        ; B5ED JSR stairs_room3_move ; 방 3의 구간 규칙으로 이동
        jsr stairs_room3_move
corridor3_none:
        ; B5F0 RTS
        rts
corridor3_keep:
        ; B5F1 LDB <<8,X ; 결정하지 않는 프레임은 가던 대로
        ldy #8
        lda (rX),y
        sta z:rB
        ; B5F3 JMP stairs_room3_move
        jmp stairs_room3_move

; ---- corridor1_obj13: 방 1의 두 번째 추적자. 방에 들어오고 $20프레임쯤 뒤에 움직이기 시작하고, 매 프레임 방향을 정한다
corridor1_obj13:
        ; B6B0 LDX #obj13_ix
        ldx #<(obj13_ix)
        stx z:rX
        ldx #>(obj13_ix)
        stx z:rX+1
        ; B6B3 TST <<-$10,X ; 없는 객체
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
        ; B6B5 BEQ corridor1_obj13_none
        bne *+5
        jmp corridor1_obj13_none
        ; B6B7 LDA <<-$0F,X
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
        ; B6B9 CMPA #$0A ; 쓰러진 상태
        cmp #$0A
        ; B6BB LBEQ enemy_down ; 일어나기 처리
        bne *+5
        jmp enemy_down
        ; B6BF LDA <<$0C,X ; 출발을 늦추는 카운터
        ldy #12
        lda (rX),y
        ; B6C1 CMPA #$20
        cmp #$20
        ; B6C3 BHI corridor1_obj13_go ; 기다림이 끝났다
        beq L541_
        bcs corridor1_obj13_go
L541_:
        ; B6C5 INC <<$0C,X ; 아직 기다리는 중
        ldy #12
        lda (rX),y
        inc a
        sta (rX),y
        ; B6C7 RTS
        rts
corridor1_obj13_go:
        ; B6C8 LDA <<3,X ; 잠시 멈춤
        ldy #3
        lda (rX),y
        ; B6CA BEQ corridor1_obj13_decide ; 멈춤이 아니면 방향 결정으로
        beq corridor1_obj13_decide
        ; B6CC DEC <<4,X ; 멈춤 시간
        ldy #4
        lda (rX),y
        dec a
        sta (rX),y
        ; B6CE BNE corridor1_obj13_ret
        bne corridor1_obj13_ret
        ; B6D0 CLR <<3,X ; 다시 움직인다
        ldy #3
        cla
        sta (rX),y
corridor1_obj13_ret:
        ; B6D2 RTS
        rts
corridor1_obj13_decide:
        ; B6D3 LDY #obj0_ix ; 목표 = 주인공
        ldx #<(obj0_ix)
        stx z:rY
        ldx #>(obj0_ix)
        stx z:rY+1
        ; B6D7 LDU #corridor1_obj13_tbl ; obj13 전용 구간별 루틴
        ldx #<(corridor1_obj13_tbl)
        stx z:rU
        ldx #>(corridor1_obj13_tbl)
        stx z:rU+1
        ; B6DA LDA <<8,X ; 이전 방향 보관
        ldy #8
        lda (rX),y
        ; B6DC PSHS A
        pha
        ; B6DE LDA <<-$0E,X ; 추적자가 있는 구간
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
        ; B6E0 LSLA
        asl a
        ; B6E1 JSR [A,U]
        tax
        jsr JT_B6E1
        ; B6E3 PULS A
        pla
        ; B6E5 BITA #$0C ; 원래 위아래로 가던 중이면 그대로
        bit #$0C
        ; B6E7 BNE corridor1_obj13_turn ; 머뭇거리지 않는다
        bne corridor1_obj13_turn
        ; B6E9 BITB #$0C ; 새로 위아래로 꺾는가
        lda z:rB
        and #$0C
        ; B6EB BEQ corridor1_obj13_turn
        beq corridor1_obj13_turn
        ; B6ED LDA #$20 ; 꺾기 전에 $20프레임 멈춘다
        lda #$20
        ; B6EF STA <<4,X
        ldy #4
        sta (rX),y
        ; B6F1 STA <<3,X ; 멈춤 시작
        ldy #3
        sta (rX),y
corridor1_obj13_turn:
        ; B6F3 STB <<8,X ; 새 방향 비트
        lda z:rB
        ldy #8
        sta (rX),y
        ; B6F5 JSR turn_on_stairs ; 방향이 바뀌었는가(C = 1)
        jsr turn_on_stairs
        ; B6F8 BCC corridor1_obj13_walk ; 그림은 그대로
        bcc corridor1_obj13_walk
        ; B6FA JSR set_walk_anim ; 새 방향의 그림
        jsr set_walk_anim
corridor1_obj13_walk:
        ; B6FD LDB <<8,X
        ldy #8
        lda (rX),y
        sta z:rB
        ; B6FF JSR stairs_room1_move ; 방 1의 구간 규칙으로 이동
        jsr stairs_room1_move
corridor1_obj13_none:
        ; B702 RTS
        rts
