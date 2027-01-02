; CODE2: 아케이드 코드 872A - 8C95 를 옮긴 것(원본: src/main/item_throw.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- items_update: 방 4와 5에서 매 프레임 던질 물건을 처리한다
; 물건 자리 그림, 점멸, 줍기/던지기 입력, 그리고 obj2-obj4(손에 든 것과 날아가는 것)의 이동을 차례로 한다.
items_update:
        ; 872A JSR items_draw ; 개수에 맞춰 물건 자리를 다시 그린다
        jsr items_draw
        ; 872D JSR items_blink ; 남은 물건이 있는 자리를 점멸시킨다
        jsr items_blink
        ; 8730 BSR item_input ; 버튼을 보고 줍거나 던진다
        jsr item_input
        ; 8732 LDX #obj2_ix ; 물건 객체 3개: obj2, obj3, obj4
        ldx #<(obj2_ix)
        stx z:rX
        ldx #>(obj2_ix)
        stx z:rX+1
        ; 8735 LDA #$03 ; 객체 3개
        lda #$03
        ; 8737 STA <tmp_52
        sta a:tmp_52
loc_8739:
        ; 8739 BSR item_step ; 물건 하나 진행
        jsr item_step
        ; 873B LEAX <$38,X ; 다음 객체
        tay
        clc
        lda z:rX
        adc #56
        sta z:rX
        bcc L276_
        inc z:rX+1
L276_:
        tya
        ; 873E DEC <tmp_52
        dec a:tmp_52
        ; 8740 BNE loc_8739
        bne loc_8739
loc_8742:
        ; 8742 RTS
        rts

; ---- item_step: 물건 객체 하나를 한 프레임 진행
; +$13이 0이 아니면 날아가는 중, +$15가 0이 아니면 손에 들린 상태다.
item_step:
        ; 8743 LDA <<-$10,X ; 쓰지 않는 객체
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
        ; 8745 BEQ loc_8742
        beq loc_8742
        ; 8747 LDA <<3,X ; 던져진 물건인가
        ldy #3
        lda (rX),y
        ; 8749 BNE loc_8750
        bne loc_8750
        ; 874B LDA <<5,X ; 손에 들린 물건인가
        ldy #5
        lda (rX),y
        ; 874D BNE item_follow_hand ; 손에 들려 있으면 주인공을 따라간다
        bne item_follow_hand
        ; 874F RTS  ; 둘 다 아니면 그대로
        rts
loc_8750:
        ; 8750 LDU #item_fly_tbl ; 날아가는 물건의 단계별 처리
        ldx #<(item_fly_tbl)
        stx z:rU
        ldx #>(item_fly_tbl)
        stx z:rU+1
        ; 8753 LDA <<-$0E,X ; 단계 0 비행, 1 부딪힌 뒤 대기, 2 없애기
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
        ; 8755 LSLA
        asl a
        ; 8756 JMP [A,U]
        tax
        jmp (T_8756,x)
item_follow_hand:
        ; 8758 LDB #$08 ; 몸 중심에서 8픽셀 옆
        ldx #$08
        stx z:rB
        ; 875A LDA obj0_dir ; 주인공 방향
        lda a:obj0_dir
        ; 875D BITA #$02 ; 비트 1: 왼쪽(2)과 위(3)
        bit #$02
        ; 875F BEQ loc_8762
        beq loc_8762
        ; 8761 NEGB  ; 그때는 왼쪽 옆에 둔다
        lda z:rB
        eor #$FF
        inc a
        sta z:rB
loc_8762:
        ; 8762 ADDB obj0_x ; 주인공 위치를 따라다닌다
        lda z:rB
        clc
        adc a:obj0_x
        sta z:rB
        ; 8765 STB <<-$0C,X ; 물건의 X
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; 8767 LDA obj0_y ; 높이는 발에서 10픽셀 위
        lda a:obj0_y
        ; 876A ADDA #$0A
        clc
        adc #$0A
        ; 876C STA <<-$0A,X ; 물건의 Y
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
        ; 876E RTS
        rts

; ---- item_input: 버튼 1을 보고 물건을 줍거나, 들고 있으면 던지기 처리로 간다
item_input:
        ; 876F LDA obj0_flags ; 이미 물건을 들고 있나 (비트 6)
        lda a:obj0_flags
        ; 8772 BITA #$40
        bit #$40
        ; 8774 LBNE loc_87F7 ; 들고 있으면 던지기 쪽으로
        beq *+5
        jmp loc_87F7
        ; 8778 LDA <pad_old ; 이번 프레임에 새로 눌린 버튼만
        lda a:pad_old
        ; 877A COMA
        eor #$FF
        ; 877B ANDA <pad
        and a:pad
        ; 877D BITA #$10 ; 버튼 1
        bit #$10
        ; 877F BEQ loc_87B2
        bne *+5
        jmp loc_87B2
        ; 8781 BSR item_in_reach ; 가까이에 물건 자리가 있나
        jsr item_in_reach
        ; 8783 BCC loc_87B2 ; 없으면 끝
        bcs *+5
        jmp loc_87B2
        ; 8785 LDX #obj2_ix ; 빈 물건 객체를 찾는다
        ldx #<(obj2_ix)
        stx z:rX
        ldx #>(obj2_ix)
        stx z:rX+1
        ; 8788 LDA #$03 ; 객체 3개까지
        lda #$03
        ; 878A STA <tmp_53
        sta a:tmp_53
loc_878C:
        ; 878C LDA <<-$10,X ; 사용 중이면 다음 객체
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
        ; 878E BNE loc_87B3
        beq *+5
        jmp loc_87B3
        ; 8790 LDA <<3,Y ; 그 자리의 번호
        ldy #3
        lda (rY),y
        ; 8792 DEC A,U ; 남은 개수를 하나 줄인다
        tay
        lda (rU),y
        dec a
        sta (rU),y
        ; 8794 LDB <<2,Y ; 물건 종류
        ldy #2
        lda (rY),y
        sta z:rB
        ; 8796 STB <<-3,X ; 종류를 객체에 기록 (아래 4비트는 충돌음 선택에 쓴다)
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
        ; 8798 LDA #$01
        lda #$01
        ; 879A STA <<5,X ; 손에 들린 상태로
        ldy #5
        sta (rX),y
        ; 879C STA <<-$10,X ; 객체 사용 시작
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
        ; 879E LSRB  ; 종류의 위 4비트가 그림 번호
        lsr z:rB
        ; 879F LSRB
        lsr z:rB
        ; 87A0 LSRB
        lsr z:rB
        ; 87A1 LSRB
        lsr z:rB
        ; 87A2 LSLB  ; 타일과 속성 두 바이트씩
        asl z:rB
        ; 87A3 LDU #item_gfx ; 물건 그림표
        ldx #<(item_gfx)
        stx z:rU
        ldx #>(item_gfx)
        stx z:rU+1
        ; 87A6 LDD B,U
        ldy z:rB
        lda (rU),y
        tax
        iny
        lda (rU),y
        sta z:rB
        txa
        ; 87A8 STD <<-8,X ; 타일과 속성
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
        lda z:rB
        ldy #1
        sta (rP),y
        ; 87AA LDA obj0_flags ; 주인공에게 '들고 있음' 표시
        lda a:obj0_flags
        ; 87AD ORA #$40
        ora #$40
        ; 87AF STA obj0_flags ; 이제 물건을 든 상태
        sta a:obj0_flags
loc_87B2:
        ; 87B2 RTS
        rts
loc_87B3:
        ; 87B3 LEAX <$38,X ; 다음 객체
        tay
        clc
        lda z:rX
        adc #56
        sta z:rX
        bcc L277_
        inc z:rX+1
L277_:
        tya
        ; 87B6 DEC <tmp_53
        dec a:tmp_53
        ; 87B8 BNE loc_878C
        beq *+5
        jmp loc_878C
        ; 87BA RTS  ; 빈 객체가 없으면 못 줍는다
        rts
loc_87F7:
        ; 87F7 LDB #$03 ; 물건 객체 3개 중에서
        ldx #$03
        stx z:rB
        ; 87F9 LDX #obj2_ix
        ldx #<(obj2_ix)
        stx z:rX
        ldx #>(obj2_ix)
        stx z:rX+1
loc_87FC:
        ; 87FC LDA <<-$10,X ; 사용 중이고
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
        ; 87FE BEQ loc_8804
        beq loc_8804
        ; 8800 LDA <<5,X ; 손에 들린 것을 찾는다
        ldy #5
        lda (rX),y
        ; 8802 BNE loc_880B
        bne loc_880B
loc_8804:
        ; 8804 LEAX <$38,X ; 다음 객체
        tay
        clc
        lda z:rX
        adc #56
        sta z:rX
        bcc L281_
        inc z:rX+1
L281_:
        tya
        ; 8807 DECB
        dec z:rB
        ; 8808 BNE loc_87FC
        bne loc_87FC
        ; 880A RTS
        rts
loc_880B:
        ; 880B LDU #throw_step_tbl ; 던지기 단계별 처리
        ldx #<(throw_step_tbl)
        stx z:rU
        ldx #>(throw_step_tbl)
        stx z:rU+1
        ; 880E LDA <<-$0E,X ; 단계 0 버튼 대기, 1 조준 요청, 2 조준 계산이 끝나면 발사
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
        ; 8810 LSLA
        asl a
        ; 8811 JMP [A,U]
        tax
        jmp (T_8811,x)

; ---- item_in_reach: 물건이 남은 자리가 손 닿는 곳에 있는지 찾는다
; 결과: 캐리 = 있음, Y = 자리 항목(4바이트), U = 남은 개수 배열.
item_in_reach:
        ; 87BB LDA obj0_state ; 던지는 자세 중에는 줍지 못한다
        lda a:obj0_state
        ; 87BE CMPA #$07 ; 동작 7 = 던지기 자세
        cmp #$07
        ; 87C0 BEQ loc_87F5
        beq loc_87F5
        ; 87C2 LDY #item_spots ; 방별 물건 자리 목록
        ldx #<(item_spots)
        stx z:rY
        ldx #>(item_spots)
        stx z:rY+1
        ; 87C6 LDA <stage
        lda a:stage
        ; 87C8 LSLA
        asl a
        ; 87C9 LDY A,Y
        tay
        lda (rY),y
        sta z:rT
        iny
        lda (rY),y
        sta z:rY
        lda z:rT
        sta z:rY+1
        ; 87CC LDU #item_stock0 ; 자리별 남은 개수
        ldx #<(item_stock0)
        stx z:rU
        ldx #>(item_stock0)
        stx z:rU+1
loc_87CF:
        ; 87CF LDA <<3,Y ; 이 자리의 번호
        ldy #3
        lda (rY),y
        ; 87D1 LDA A,U
        tay
        lda (rU),y
        ; 87D3 BEQ loc_87ED ; 다 떨어진 자리는 건너뛴다
        beq loc_87ED
        ; 87D5 LDA obj0_x2 ; 가로 거리
        lda a:obj0_x2
        ; 87D8 SUBA ,Y
        sec
        sbc (rY)
        ; 87DA ADDA #$10 ; 좌우 16픽셀 안이면 통과
        clc
        adc #$10
        ; 87DC CMPA #$20
        cmp #$20
        ; 87DE BHI loc_87ED ; 멀면 다음 자리
        beq L278_
        bcs loc_87ED
L278_:
        ; 87E0 LDA obj0_y ; 세로 거리
        lda a:obj0_y
        ; 87E3 SUBA <<1,Y
        sec
        ldy #1
        sbc (rY),y
        ; 87E5 ADDA #$10 ; 위아래 16픽셀 안이면 통과
        clc
        adc #$10
        ; 87E7 CMPA #$20
        cmp #$20
        ; 87E9 BHI loc_87ED ; 멀면 다음 자리
        beq L279_
        bcs loc_87ED
L279_:
        ; 87EB COMA  ; 캐리 = 찾았다
        eor #$FF
        sec
        ; 87EC RTS
        rts
loc_87ED:
        ; 87ED LEAY <<4,Y ; 다음 자리 항목
        tay
        clc
        lda z:rY
        adc #4
        sta z:rY
        bcc L280_
        inc z:rY+1
L280_:
        tya
        ; 87EF LDA ,Y
        lda (rY)
        ; 87F1 CMPA #$FF ; $FF = 목록 끝
        cmp #$FF
        ; 87F3 BNE loc_87CF ; 목록이 끝날 때까지
        bne loc_87CF
loc_87F5:
        ; 87F5 CLRA  ; 캐리 없음 = 닿는 자리가 없다
        cla
        clc
        ; 87F6 RTS
        rts

; ---- throw_wait_button: 던지기 단계 0. 버튼 1을 누르면 던지는 자세를 잡는다
throw_wait_button:
        ; 8813 LDA obj0_state ; 박치기(동작 4) 중에는 던질 수 없다
        lda a:obj0_state
        ; 8816 CMPA #$04
        cmp #$04
        ; 8818 BEQ loc_8849
        beq loc_8849
        ; 881A LDA <pad_old ; 새로 눌린 버튼만
        lda a:pad_old
        ; 881C COMA
        eor #$FF
        ; 881D ANDA <pad
        and a:pad
        ; 881F BITA #$10 ; 버튼 1
        bit #$10
        ; 8821 BEQ loc_8849
        beq loc_8849
        ; 8823 LDU #throw_pose_tiles ; 방향별 던지는 자세 타일
        ldx #<(throw_pose_tiles)
        stx z:rU
        ldx #>(throw_pose_tiles)
        stx z:rU+1
        ; 8826 LDA obj0_dir ; 주인공 방향
        lda a:obj0_dir
        ; 8829 ANDA #$03
        and #$03
        ; 882B LSLA
        asl a
        ; 882C LDD A,U ; 첫째, 둘째 스프라이트 타일
        tay
        lda (rU),y
        tax
        iny
        lda (rU),y
        sta z:rB
        txa
        ; 882E STA obj0_tile ; 몸 아래쪽 스프라이트
        sta a:obj0_tile
        ; 8831 STB obj0_tile2 ; 몸 위쪽 스프라이트
        ldx z:rB
        stx a:obj0_tile2
        ; 8834 LDA obj0_state ; 지금 동작을 기억해 두고
        lda a:obj0_state
        ; 8837 LDB #$15 ; 자세 유지 시간 21프레임
        ldx #$15
        stx z:rB
        ; 8839 STD rank_ptr ; $31F3 = 되돌아갈 동작, $31F4 = 시간
        sta a:rank_ptr
        ldx z:rB
        stx a:rank_ptr+1
        ; 883C LDA #$07 ; 동작 7 = 던지기 자세
        lda #$07
        ; 883E STA obj0_state
        sta a:obj0_state
        ; 8841 LDA <pad ; 이 프레임의 버튼 2 입력은 버린다
        lda a:pad
        ; 8843 ANDA #$DF
        and #$DF
        ; 8845 STA <pad
        sta a:pad
        ; 8847 INC <<-$0E,X ; 조준 단계로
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
        inc a
        sta (rP)
loc_8849:
        ; 8849 RTS
        rts

; ---- throw_aim: 던지기 단계 1. 가장 가까운 상대 쪽으로 던질 속도를 계산하도록 요청한다
; 나눗셈이 오래 걸려서 메인 루프의 작업 $10에 맡기고, $3100과 task_busy로 겹치지 않게 한다.
throw_aim:
        ; 884A LDA aim_lock ; 다른 물체가 속도 계산을 쓰는 중이면 기다린다
        lda a:aim_lock
        ; 884D BNE loc_886A
        bne loc_886A
        ; 884F LDU #obj0_on2 ; 던지는 쪽 = 주인공
        ldx #<(obj0_on2)
        stx z:rU
        ldx #>(obj0_on2)
        stx z:rU+1
        ; 8852 PSHS X ; 물건 객체 포인터 보존
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ; 8854 BSR aim_nearest ; Y = 목표 객체
        jsr aim_nearest
        ; 8856 PULS X
        plx
        stx z:rX+1
        plx
        stx z:rX
        ; 8858 JSR aim_setup ; 두 점과 거리를 계산 칸에 넣는다
        jsr aim_setup
        ; 885B LDA #$03 ; 계산이 끝날 때까지 0이 아님
        lda #$03
        ; 885D STA <task_busy ; 작업이 끝나면 메인 루프가 0으로 만든다
        sta a:task_busy
        ; 885F STA aim_lock ; 속도 계산 칸 사용 중
        sta a:aim_lock
        ; 8862 LDD #$1000 ; 작업 $10 = 방향별 속도 계산
        stz z:rB
        lda #$10
        ; 8865 JSR post_task ; 메인 루프에 계산을 맡긴다
        jsr post_task
        ; 8868 INC <<-$0E,X ; 계산 결과를 기다리는 단계로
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
        inc a
        sta (rP)
loc_886A:
        ; 886A RTS
        rts

; ---- aim_nearest: 던질 목표를 고른다. Y = 목표 객체+$28
aim_nearest:
        ; 886B BSR aim_collect ; 후보와 거리를 모은다
        jsr aim_collect
        ; 886D LDA <tmp_52 ; 후보가 있으면 가장 가까운 것을 찾는다
        lda a:tmp_52
        ; 886F BNE loc_88CE
        bne loc_88CE
        ; 8871 LDY #obj13_on2 ; 후보가 없으면 obj13 쪽으로 던진다
        ldx #<(obj13_on2)
        stx z:rY
        ldx #>(obj13_on2)
        stx z:rY+1
        ; 8875 RTS
        rts
loc_88CE:
        ; 88CE LDX #aim_work ; 사본에서 가장 작은 거리를 끝으로 밀어 낸다
        ldx #<(aim_work)
        stx z:rX
        ldx #>(aim_work)
        stx z:rX+1
loc_88D1:
        ; 88D1 DEC <tmp_52 ; 비교할 이웃이 남았나
        dec a:tmp_52
        ; 88D3 BEQ loc_88E8 ; 다 비교했다
        beq loc_88E8
        ; 88D5 LDD ,X++ ; 앞쪽 거리
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        inc z:rX
        bne L284_
        inc z:rX+1
L284_:
        inc z:rX
        bne L285_
        inc z:rX+1
L285_:
        ; 88D7 CMPD ,X ; 뒤쪽이 작거나 같으면 그대로
        cmp (rX)
        bne L286_
        tax
        lda z:rB
        ldy #1
        cmp (rX),y
        sax
L286_:
        ; 88DA BCC loc_88D1
        bcs loc_88D1
        ; 88DC STD <tmp_50 ; 앞쪽이 작으면 둘을 바꿔 작은 값을 뒤로
        sta a:tmp_50
        ldx z:rB
        stx a:tmp_50+1
        ; 88DE LDD ,X
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; 88E0 STD <<-2,X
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
        ; 88E2 LDD <tmp_50 ; 바꾼 나머지 값
        ldx a:tmp_50+1
        stx z:rB
        lda a:tmp_50
        ; 88E4 STD ,X
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        ; 88E6 BRA loc_88D1
        bra loc_88D1
loc_88E8:
        ; 88E8 CLR <tmp_50 ; 원래 배열에서의 위치
        stz a:tmp_50
        ; 88EA LDD ,X ; 찾은 최소 거리
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; 88EC LDX #aim_dist ; 같은 거리가 몇 번째 후보인지 찾는다
        ldx #<(aim_dist)
        stx z:rX
        ldx #>(aim_dist)
        stx z:rX+1
loc_88EF:
        ; 88EF CMPD ,X++ ; 같은 값인가
        cmp (rX)
        bne L287_
        tax
        lda z:rB
        ldy #1
        cmp (rX),y
        sax
L287_:
        php
        inc z:rX
        bne L288_
        inc z:rX+1
L288_:
        inc z:rX
        bne L289_
        inc z:rX+1
L289_:
        plp
        ; 88F2 BEQ loc_88F8
        beq loc_88F8
        ; 88F4 INC <tmp_50 ; 다음 후보
        inc a:tmp_50
        ; 88F6 BRA loc_88EF
        bra loc_88EF
loc_88F8:
        ; 88F8 LDX #aim_obj ; 후보의 객체 주소 목록
        ldx #<(aim_obj)
        stx z:rX
        ldx #>(aim_obj)
        stx z:rX+1
        ; 88FB LDA <tmp_50
        lda a:tmp_50
        ; 88FD LSLA  ; 16비트 항목
        asl a
        ; 88FE LDY A,X ; Y = 가장 가까운 상대
        tay
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; 8901 RTS
        rts

; ---- aim_collect: 쫓아오는 상대 obj1, obj13, obj10, obj9까지의 거리를 모은다
; 상태(+1)가 $0A인 상대는 뺀다($0A는 넘어져 있는 상태로 보인다). 사용 중 여부(+0)는 검사하지 않는다.
aim_collect:
        ; 8876 CLR <tmp_52 ; 후보 수
        stz a:tmp_52
        ; 8878 LDX #aim_dist ; 거리 배열
        ldx #<(aim_dist)
        stx z:rX
        ldx #>(aim_dist)
        stx z:rX+1
        ; 887B LDY #obj1_on2 ; 후보 1: obj1
        ldx #<(obj1_on2)
        stx z:rY
        ldx #>(obj1_on2)
        stx z:rY+1
        ; 887F LDA <-$27,Y ; 그 객체의 상태(+1)
        tax
        clc
        lda z:rY
        adc #<(-39)
        sta z:rP
        lda z:rY+1
        adc #>(-39)
        sta z:rP+1
        txa
        lda (rP)
        ; 8882 CMPA #$0A ; $0A면 제외
        cmp #$0A
        ; 8884 BEQ loc_8888
        beq loc_8888
        ; 8886 BSR aim_add ; 거리 기록
        jsr aim_add
loc_8888:
        ; 8888 LDY #obj13_on2 ; 후보 2: obj13
        ldx #<(obj13_on2)
        stx z:rY
        ldx #>(obj13_on2)
        stx z:rY+1
        ; 888C LDA <-$27,Y ; 상태 확인
        tax
        clc
        lda z:rY
        adc #<(-39)
        sta z:rP
        lda z:rY+1
        adc #>(-39)
        sta z:rP+1
        txa
        lda (rP)
        ; 888F CMPA #$0A ; 넘어져 있으면 제외
        cmp #$0A
        ; 8891 BEQ loc_8895
        beq loc_8895
        ; 8893 BSR aim_add ; 거리 기록
        jsr aim_add
loc_8895:
        ; 8895 LDY #obj10_on2 ; 후보 3: obj10
        ldx #<(obj10_on2)
        stx z:rY
        ldx #>(obj10_on2)
        stx z:rY+1
        ; 8899 LDA <-$27,Y ; 상태 확인
        tax
        clc
        lda z:rY
        adc #<(-39)
        sta z:rP
        lda z:rY+1
        adc #>(-39)
        sta z:rP+1
        txa
        lda (rP)
        ; 889C CMPA #$0A ; 넘어져 있으면 제외
        cmp #$0A
        ; 889E BEQ loc_88A2
        beq loc_88A2
        ; 88A0 BSR aim_add ; 거리 기록
        jsr aim_add
loc_88A2:
        ; 88A2 LDY #obj9_on2 ; 후보 4: obj9
        ldx #<(obj9_on2)
        stx z:rY
        ldx #>(obj9_on2)
        stx z:rY+1
        ; 88A6 LDA <-$27,Y ; 상태 확인
        tax
        clc
        lda z:rY
        adc #<(-39)
        sta z:rP
        lda z:rY+1
        adc #>(-39)
        sta z:rP+1
        txa
        lda (rP)
        ; 88A9 CMPA #$0A ; 넘어져 있으면 제외
        cmp #$0A
        ; 88AB BEQ loc_88AF
        beq loc_88AF
        ; 88AD BSR aim_add ; 거리 기록
        jsr aim_add
loc_88AF:
        ; 88AF RTS
        rts

; ---- aim_add: U(주인공)와 Y(상대) 사이의 거리를 후보 목록에 덧붙인다
; 거리 = 가로 차이 + 세로 차이. X는 aim_dist의 다음 칸으로 나아간다.
aim_add:
        ; 88B0 CLRA  ; 거리는 16비트로 다룬다
        cla
        ; 88B1 LDB <<4,U ; 가로 차이
        tax
        ldy #4
        lda (rU),y
        sta z:rB
        sax
        ; 88B3 SUBB <<4,Y
        tax
        lda z:rB
        sec
        ldy #4
        sbc (rY),y
        sta z:rB
        sax
        ; 88B5 BCC loc_88B8
        bcs loc_88B8
        ; 88B7 NEGB  ; 절댓값
        tax
        lda z:rB
        eor #$FF
        inc a
        sta z:rB
        sax
loc_88B8:
        ; 88B8 STD <tmp_50 ; 가로 거리 보관
        sta a:tmp_50
        ldx z:rB
        stx a:tmp_50+1
        ; 88BA LDB <<6,U ; 세로 차이
        tax
        ldy #6
        lda (rU),y
        sta z:rB
        sax
        ; 88BC SUBB <<6,Y
        tax
        lda z:rB
        sec
        ldy #6
        sbc (rY),y
        sta z:rB
        sax
        ; 88BE BCC loc_88C1
        bcs loc_88C1
        ; 88C0 NEGB  ; 절댓값
        tax
        lda z:rB
        eor #$FF
        inc a
        sta z:rB
        sax
loc_88C1:
        ; 88C1 ADDD <tmp_50 ; 두 차이를 더한다
        tax
        clc
        lda z:rB
        adc a:tmp_50+1
        sta z:rB
        txa
        adc a:tmp_50
        ; 88C3 STD ,X++ ; aim_dist에 기록
        sta (rX)
        tax
        lda z:rB
        ldy #1
        sta (rX),y
        sax
        inc z:rX
        bne L282_
        inc z:rX+1
L282_:
        inc z:rX
        bne L283_
        inc z:rX+1
L283_:
        ; 88C5 STD <$12,X ; aim_work에도 같은 값 (정렬용 사본)
        ldy #18
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; 88C8 STY <<8,X ; aim_obj에 상대의 주소
        lda z:rY+1
        ldy #8
        sta (rX),y
        lda z:rY
        iny
        sta (rX),y
        ; 88CB INC <tmp_52 ; 후보 수 +1
        inc a:tmp_52
        ; 88CD RTS
        rts

; ---- throw_launch: 던지기 단계 2. 속도 계산이 끝나면 물건을 손에서 놓는다
throw_launch:
        ; 8902 LDA <task_busy ; 계산이 아직 안 끝났으면 기다린다
        lda a:task_busy
        ; 8904 BNE loc_8928
        bne loc_8928
        ; 8906 CLR aim_lock ; 속도 계산 칸을 돌려준다
        stz a:aim_lock
        ; 8909 INC <<-$10,X ; 사용 표시를 2로 (날아가는 중)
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
        inc a
        sta (rP)
        ; 890B LDA obj0_x2 ; 출발점은 주인공의 위쪽 스프라이트 위치
        lda a:obj0_x2
        ; 890E STA <<-$0C,X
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
        ; 8910 LDA obj0_y2 ; 출발 높이
        lda a:obj0_y2
        ; 8913 STA <<-$0A,X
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
        ; 8915 JSR snd_throw ; 던지는 소리 (명령 6)
        jsr far_s_snd_throw
        ; 8918 LDA #$01 ; 이제 날아가는 물건
        lda #$01
        ; 891A STA <<3,X
        ldy #3
        sta (rX),y
        ; 891C LDA obj0_flags ; '들고 있음' 표시를 지운다
        lda a:obj0_flags
        ; 891F ANDA #$BF ; 비트 6만 지운다
        and #$BF
        ; 8921 STA obj0_flags
        sta a:obj0_flags
        ; 8924 CLR <<-$0E,X ; 비행 단계 0부터
        tax
        clc
        lda z:rX
        adc #<(-14)
        sta z:rP
        lda z:rX+1
        adc #>(-14)
        sta z:rP+1
        txa
        cla
        sta (rP)
        ; 8926 CLR <<5,X ; 손에 들린 상태 해제
        ldy #5
        cla
        sta (rX),y
loc_8928:
        ; 8928 RTS
        rts

; ---- items_draw: 방 4, 5의 물건 자리 세 곳을 남은 개수에 맞게 다시 그린다
; 1개 남으면 하나짜리 그림, 0개면 빈 그림으로 바꾼다(2-3개는 방을 그릴 때의 그림 그대로).
; 다 떨어진 순간 그 자리 위에 표시 스프라이트(sub4)를 한 번 띄우고, empty_sign_timer가 $80이 되면 지운다.
; ? 원작 버그: 2-3개 남은 자리에서는 tmp_51을 줄이지 않아 뒤의 자리를 한 번 부를 때 두세 번 처리한다. 그 자리가 비었으면 표시 시간도 그만큼 빨리 간다.
items_draw:
        ; 8A1D LDA #$03 ; 처리할 자리 수
        lda #$03
        ; 8A1F STA <tmp_51
        sta a:tmp_51
        ; 8A21 LDA <stage ; 방 4와 5에만 물건이 있다
        lda a:stage
        ; 8A23 CMPA #$04
        cmp #$04
        ; 8A25 BEQ items_draw_room4 ; 방 4
        beq items_draw_room4
        ; 8A27 CMPA #$05
        cmp #$05
        ; 8A29 LBEQ items_draw_room5 ; 방 5는 자리 배치가 다르다
        bne *+5
        jmp items_draw_room5
        ; 8A2D RTS
        rts
items_draw_room4:
        ; 8A2E LDU #vram_item4_0 ; 방 4, 자리 0
        ldx #<(vram_item4_0)
        stx z:rU
        ldx #>(vram_item4_0)
        stx z:rU+1
        ; 8A31 LDA item_stock0 ; 남은 개수
        lda a:item_stock0
        ; 8A34 BNE loc_8A62 ; 남아 있으면 개수에 맞는 그림으로
        bne loc_8A62
        ; 8A36 LDA empty_sign_timer ; 표시가 뜬 지 128번째인가
        lda a:empty_sign_timer
        ; 8A39 CMPA #$80 ; $80번 세었으면
        cmp #$80
        ; 8A3B BNE loc_8A40
        bne loc_8A40
        ; 8A3D CLR sub4_on ; 표시를 지운다
        stz a:sub4_on
loc_8A40:
        ; 8A40 LDA sign_shown0 ; 이 자리의 표시를 이미 띄웠나
        lda a:sign_shown0
        ; 8A43 BNE loc_8A5F
        beq *+5
        jmp loc_8B92
        ; 8A45 CLR empty_sign_timer ; 표시 시간 시작
        stz a:empty_sign_timer
        ; 8A48 LDB #$01 ; 표시 스프라이트 켜기
        ldx #$01
        stx z:rB
        ; 8A4A STB sub4_on
        ldx z:rB
        stx a:sub4_on
        ; 8A4D LDD #$3870 ; 자리 0 위의 X $38, Y $70
        ldx #$70
        stx z:rB
        lda #$38
        ; 8A50 STA sub4_x
        sta a:sub4_x
        ; 8A53 STB sub4_y
        ldx z:rB
        stx a:sub4_y
        ; 8A56 LDD #$8D70 ; 타일 $8D, 속성 $70
        ldx #$70
        stx z:rB
        lda #$8D
        ; 8A59 STD sub4_tile ; 표시의 타일과 속성
        sta a:sub4_tile
        ldx z:rB
        stx a:sub4_tile+1
        ; 8A5C INC sign_shown0 ; 다시 띄우지 않는다
        inc a:sign_shown0
loc_8A5F:
        ; 8A5F LBRA loc_8B92 ; 빈 자리 그림
        jmp loc_8B92
loc_8A62:
        ; 8A62 CMPA #$01 ; 하나 남았나
        cmp #$01
        ; 8A64 LBEQ loc_8B89 ; 하나짜리 그림
        bne *+5
        jmp loc_8B89
items_draw4_2:
        ; 8A68 LDU #vram_item4_2 ; 방 4, 자리 2
        ldx #<(vram_item4_2)
        stx z:rU
        ldx #>(vram_item4_2)
        stx z:rU+1
        ; 8A6B LDA item_stock2 ; 남은 개수
        lda a:item_stock2
        ; 8A6E BNE loc_8A9C ; 남아 있으면 개수에 맞는 그림으로
        bne loc_8A9C
        ; 8A70 LDA empty_sign_timer ; 표시 시간이 끝났나
        lda a:empty_sign_timer
        ; 8A73 CMPA #$80 ; $80번 세었으면
        cmp #$80
        ; 8A75 BNE loc_8A7A
        bne loc_8A7A
        ; 8A77 CLR sub4_on ; 표시를 지운다
        stz a:sub4_on
loc_8A7A:
        ; 8A7A LDA sign_shown2 ; 이미 띄웠나
        lda a:sign_shown2
        ; 8A7D BNE loc_8A99
        beq *+5
        jmp loc_8B92
        ; 8A7F CLR empty_sign_timer ; 표시 시간 시작
        stz a:empty_sign_timer
        ; 8A82 LDB #$01 ; 표시 스프라이트 켜기
        ldx #$01
        stx z:rB
        ; 8A84 STB sub4_on
        ldx z:rB
        stx a:sub4_on
        ; 8A87 LDD #$8060 ; 자리 2 위의 X $80, Y $60
        ldx #$60
        stx z:rB
        lda #$80
        ; 8A8A STA sub4_x
        sta a:sub4_x
        ; 8A8D STB sub4_y
        ldx z:rB
        stx a:sub4_y
        ; 8A90 LDD #$8D70 ; 타일 $8D, 속성 $70
        ldx #$70
        stx z:rB
        lda #$8D
        ; 8A93 STD sub4_tile ; 표시의 타일과 속성
        sta a:sub4_tile
        ldx z:rB
        stx a:sub4_tile+1
        ; 8A96 INC sign_shown2 ; 다시 띄우지 않는다
        inc a:sign_shown2
loc_8A99:
        ; 8A99 LBRA loc_8B92 ; 빈 자리 그림
        jmp loc_8B92
loc_8A9C:
        ; 8A9C CMPA #$01 ; 하나 남았나
        cmp #$01
        ; 8A9E LBEQ loc_8B89
        bne *+5
        jmp loc_8B89
items_draw4_1:
        ; 8AA2 LDU #vram_item4_1 ; 방 4, 자리 1
        ldx #<(vram_item4_1)
        stx z:rU
        ldx #>(vram_item4_1)
        stx z:rU+1
        ; 8AA5 LDA item_stock1 ; 남은 개수
        lda a:item_stock1
        ; 8AA8 BNE loc_8AD6 ; 남아 있으면 개수에 맞는 그림으로
        bne loc_8AD6
        ; 8AAA LDA empty_sign_timer ; 표시 시간이 끝났나
        lda a:empty_sign_timer
        ; 8AAD CMPA #$80 ; $80번 세었으면
        cmp #$80
        ; 8AAF BNE loc_8AB4
        bne loc_8AB4
        ; 8AB1 CLR sub4_on ; 표시를 지운다
        stz a:sub4_on
loc_8AB4:
        ; 8AB4 LDA sign_shown1 ; 이미 띄웠나
        lda a:sign_shown1
        ; 8AB7 BNE loc_8AD3
        beq *+5
        jmp loc_8B92
        ; 8AB9 CLR empty_sign_timer ; 표시 시간 시작
        stz a:empty_sign_timer
        ; 8ABC LDB #$01 ; 표시 스프라이트 켜기
        ldx #$01
        stx z:rB
        ; 8ABE STB sub4_on
        ldx z:rB
        stx a:sub4_on
        ; 8AC1 LDD #$C770 ; 자리 1 위의 X $C7, Y $70
        ldx #$70
        stx z:rB
        lda #$C7
        ; 8AC4 STA sub4_x
        sta a:sub4_x
        ; 8AC7 STB sub4_y
        ldx z:rB
        stx a:sub4_y
        ; 8ACA LDD #$8D70 ; 타일 $8D, 속성 $70
        ldx #$70
        stx z:rB
        lda #$8D
        ; 8ACD STD sub4_tile ; 표시의 타일과 속성
        sta a:sub4_tile
        ldx z:rB
        stx a:sub4_tile+1
        ; 8AD0 INC sign_shown1 ; 다시 띄우지 않는다
        inc a:sign_shown1
loc_8AD3:
        ; 8AD3 LBRA loc_8B92 ; 빈 자리 그림
        jmp loc_8B92
loc_8AD6:
        ; 8AD6 CMPA #$01 ; 하나 남았나
        cmp #$01
        ; 8AD8 LBEQ loc_8B89
        bne *+5
        jmp loc_8B89
        ; 8ADC RTS  ; 두 개 이상이면 그대로 둔다
        rts
items_draw_room5:
        ; 8ADD LDU #vram_item5_0 ; 방 5, 자리 0
        ldx #<(vram_item5_0)
        stx z:rU
        ldx #>(vram_item5_0)
        stx z:rU+1
        ; 8AE0 LDA item_stock0 ; 남은 개수
        lda a:item_stock0
        ; 8AE3 BNE loc_8B14 ; 남아 있으면 개수에 맞는 그림으로
        bne loc_8B14
        ; 8AE5 LDA empty_sign_timer ; 표시 시간이 끝났나
        lda a:empty_sign_timer
        ; 8AE8 CMPA #$80 ; $80번 세었으면
        cmp #$80
        ; 8AEA BNE loc_8AEF
        bne loc_8AEF
        ; 8AEC CLR sub4_on ; 표시를 지운다
        stz a:sub4_on
loc_8AEF:
        ; 8AEF LDA sign_shown0 ; 이미 띄웠나
        lda a:sign_shown0
        ; 8AF2 BNE loc_8B11
        beq *+5
        jmp loc_8BA7
        ; 8AF4 CLR empty_sign_timer ; 표시 시간 시작
        stz a:empty_sign_timer
        ; 8AF7 LDB #$01 ; 표시 스프라이트 켜기
        ldx #$01
        stx z:rB
        ; 8AF9 STB sub4_on
        ldx z:rB
        stx a:sub4_on
        ; 8AFC LDD #$4060 ; 자리 0 위의 X $40, Y $60
        ldx #$60
        stx z:rB
        lda #$40
        ; 8AFF STA sub4_x
        sta a:sub4_x
        ; 8B02 STB sub4_y
        ldx z:rB
        stx a:sub4_y
        ; 8B05 LDD #$8D70 ; 타일 $8D, 속성 $70
        ldx #$70
        stx z:rB
        lda #$8D
        ; 8B08 STD sub4_tile ; 표시의 타일과 속성
        sta a:sub4_tile
        ldx z:rB
        stx a:sub4_tile+1
        ; 8B0B INC sign_shown0 ; 다시 띄우지 않는다
        inc a:sign_shown0
        ; 8B0E STD sub4_tile ; 바로 위와 같은 값을 또 쓴다 (불필요한 중복)
        sta a:sub4_tile
        ldx z:rB
        stx a:sub4_tile+1
loc_8B11:
        ; 8B11 LBRA loc_8BA7 ; 빈 자리 그림
        jmp loc_8BA7
loc_8B14:
        ; 8B14 CMPA #$01 ; 하나 남았나
        cmp #$01
        ; 8B16 LBEQ loc_8B9E
        bne *+5
        jmp loc_8B9E
items_draw5_2:
        ; 8B1A LDU #vram_item5_2 ; 방 5, 자리 2
        ldx #<(vram_item5_2)
        stx z:rU
        ldx #>(vram_item5_2)
        stx z:rU+1
        ; 8B1D LDA item_stock2 ; 남은 개수
        lda a:item_stock2
        ; 8B20 BNE loc_8B4D ; 남아 있으면 개수에 맞는 그림으로
        bne loc_8B4D
        ; 8B22 LDA empty_sign_timer ; 표시 시간이 끝났나
        lda a:empty_sign_timer
        ; 8B25 CMPA #$80 ; $80번 세었으면
        cmp #$80
        ; 8B27 BNE loc_8B2C
        bne loc_8B2C
        ; 8B29 CLR sub4_on ; 표시를 지운다
        stz a:sub4_on
loc_8B2C:
        ; 8B2C LDA sign_shown2 ; 이미 띄웠나
        lda a:sign_shown2
        ; 8B2F BNE loc_8B4B
        beq *+5
        jmp loc_8BA7
        ; 8B31 CLR empty_sign_timer ; 표시 시간 시작
        stz a:empty_sign_timer
        ; 8B34 LDB #$01 ; 표시 스프라이트 켜기
        ldx #$01
        stx z:rB
        ; 8B36 STB sub4_on
        ldx z:rB
        stx a:sub4_on
        ; 8B39 LDD #$B098 ; 자리 2 위의 X $B0, Y $98
        ldx #$98
        stx z:rB
        lda #$B0
        ; 8B3C STA sub4_x
        sta a:sub4_x
        ; 8B3F STB sub4_y
        ldx z:rB
        stx a:sub4_y
        ; 8B42 LDD #$8D70 ; 타일 $8D, 속성 $70
        ldx #$70
        stx z:rB
        lda #$8D
        ; 8B45 STD sub4_tile ; 표시의 타일과 속성
        sta a:sub4_tile
        ldx z:rB
        stx a:sub4_tile+1
        ; 8B48 INC sign_shown2 ; 다시 띄우지 않는다
        inc a:sign_shown2
loc_8B4B:
        ; 8B4B BRA loc_8BA7 ; 빈 자리 그림
        jmp loc_8BA7
loc_8B4D:
        ; 8B4D CMPA #$01 ; 하나 남았나
        cmp #$01
        ; 8B4F BEQ loc_8B9E
        bne *+5
        jmp loc_8B9E
items_draw5_1:
        ; 8B51 LDU #vram_item5_1 ; 방 5, 자리 1
        ldx #<(vram_item5_1)
        stx z:rU
        ldx #>(vram_item5_1)
        stx z:rU+1
        ; 8B54 LDA item_stock1 ; 남은 개수
        lda a:item_stock1
        ; 8B57 BNE loc_8B84 ; 남아 있으면 개수에 맞는 그림으로
        bne loc_8B84
        ; 8B59 LDA empty_sign_timer ; 표시 시간이 끝났나
        lda a:empty_sign_timer
        ; 8B5C CMPA #$80 ; $80번 세었으면
        cmp #$80
        ; 8B5E BNE loc_8B63
        bne loc_8B63
        ; 8B60 CLR sub4_on ; 표시를 지운다
        stz a:sub4_on
loc_8B63:
        ; 8B63 LDA sign_shown1 ; 이미 띄웠나
        lda a:sign_shown1
        ; 8B66 BNE loc_8B82
        bne loc_8BA7
        ; 8B68 CLR empty_sign_timer ; 표시 시간 시작
        stz a:empty_sign_timer
        ; 8B6B LDB #$01 ; 표시 스프라이트 켜기
        ldx #$01
        stx z:rB
        ; 8B6D STB sub4_on
        ldx z:rB
        stx a:sub4_on
        ; 8B70 LDD #$C060 ; 자리 1 위의 X $C0, Y $60
        ldx #$60
        stx z:rB
        lda #$C0
        ; 8B73 STA sub4_x
        sta a:sub4_x
        ; 8B76 STB sub4_y
        ldx z:rB
        stx a:sub4_y
        ; 8B79 LDD #$8D70 ; 타일 $8D, 속성 $70
        ldx #$70
        stx z:rB
        lda #$8D
        ; 8B7C STD sub4_tile ; 표시의 타일과 속성
        sta a:sub4_tile
        ldx z:rB
        stx a:sub4_tile+1
        ; 8B7F INC sign_shown1 ; 다시 띄우지 않는다
        inc a:sign_shown1
loc_8B82:
        ; 8B82 BRA loc_8BA7 ; 빈 자리 그림
        bra loc_8BA7
loc_8B84:
        ; 8B84 CMPA #$01 ; 하나 남았나
        cmp #$01
        ; 8B86 BEQ loc_8B9E
        beq loc_8B9E
        ; 8B88 RTS  ; 두 개 이상이면 그대로 둔다
        rts
loc_8B89:
        ; 8B89 LDX #item4_one_tiles ; 방 4, 하나 남은 그림의 타일
        ldx #<(item4_one_tiles)
        stx z:rX
        ldx #>(item4_one_tiles)
        stx z:rX+1
        ; 8B8C LDY #item4_one_attr ; 그 색 속성
        ldx #<(item4_one_attr)
        stx z:rY
        ldx #>(item4_one_attr)
        stx z:rY+1
        ; 8B90 BRA items_draw_2x2
        bra items_draw_2x2
loc_8B92:
        ; 8B92 LDX #item4_empty_tiles ; 방 4, 빈 자리의 타일
        ldx #<(item4_empty_tiles)
        stx z:rX
        ldx #>(item4_empty_tiles)
        stx z:rX+1
        ; 8B95 LDY #item4_empty_attr ; 그 색 속성
        ldx #<(item4_empty_attr)
        stx z:rY
        ldx #>(item4_empty_attr)
        stx z:rY+1
        ; 8B99 INC empty_sign_timer ; 표시 시간 +1 (빈 자리마다 더한다)
        inc a:empty_sign_timer
        ; 8B9C BRA items_draw_2x2
        bra items_draw_2x2
loc_8B9E:
        ; 8B9E LDX #item5_one_tiles ; 방 5, 하나 남은 그림의 타일
        ldx #<(item5_one_tiles)
        stx z:rX
        ldx #>(item5_one_tiles)
        stx z:rX+1
        ; 8BA1 LDY #item5_one_attr ; 그 색 속성
        ldx #<(item5_one_attr)
        stx z:rY
        ldx #>(item5_one_attr)
        stx z:rY+1
        ; 8BA5 BRA items_draw_2x2
        bra items_draw_2x2
loc_8BA7:
        ; 8BA7 LDX #item5_empty_tiles ; 방 5, 빈 자리의 타일
        ldx #<(item5_empty_tiles)
        stx z:rX
        ldx #>(item5_empty_tiles)
        stx z:rX+1
        ; 8BAA LDY #item5_empty_attr ; 그 색 속성
        ldx #<(item5_empty_attr)
        stx z:rY
        ldx #>(item5_empty_attr)
        stx z:rY+1
        ; 8BAE INC empty_sign_timer ; 표시 시간 +1
        inc a:empty_sign_timer
items_draw_2x2:
        ; 8BB1 LDA #$02 ; 가로 2칸
        lda #$02
        ; 8BB3 STA <tmp_50
        sta a:tmp_50
loc_8BB5:
        ; 8BB5 LDA #$02 ; 세로 2칸
        lda #$02
        ; 8BB7 STA <tmp_52
        sta a:tmp_52
loc_8BB9:
        ; 8BB9 LDA ,Y+ ; 색 속성
        lda (rY)
        inc z:rY
        bne L292_
        inc z:rY+1
L292_:
        ; 8BBB STA >-$400,U ; 색 RAM은 VRAM보다 $400 앞
        ldx #$00
        ldy #$FC
        jsr vstA_U
        ; 8BBF LDA ,X+ ; 타일 번호
        lda (rX)
        inc z:rX
        bne L293_
        inc z:rX+1
L293_:
        ; 8BC1 STA ,U ; 타일은 VRAM에
        jsr vstA_U0
        ; 8BC3 LEAU <<1,U ; 한 칸 위
        inc z:rU
        bne L294_
        inc z:rU+1
L294_:
        ; 8BC5 DEC <tmp_52
        dec a:tmp_52
        ; 8BC7 BNE loc_8BB9
        bne loc_8BB9
        ; 8BC9 LEAU <$1E,U ; 다음 세로줄의 아래 칸
        tay
        clc
        lda z:rU
        adc #30
        sta z:rU
        bcc L295_
        inc z:rU+1
L295_:
        tya
        ; 8BCC DEC <tmp_50
        dec a:tmp_50
        ; 8BCE BNE loc_8BB5
        bne loc_8BB5
        ; 8BD0 LDA <stage ; 방에 따라 돌아갈 곳이 다르다
        lda a:stage
        ; 8BD2 CMPA #$05
        cmp #$05
        ; 8BD4 BEQ loc_8BE7
        beq loc_8BE7
        ; 8BD6 DEC <tmp_51 ; 방 4: 자리 하나 끝
        dec a:tmp_51
        ; 8BD8 LDA <tmp_51
        lda a:tmp_51
        ; 8BDA BEQ loc_8BE6 ; 세 자리를 모두 그렸다
        beq loc_8BE6
        ; 8BDC CMPA #$02 ; 2 남음: 자리 2로
        cmp #$02
        ; 8BDE LBEQ items_draw4_2
        bne *+5
        jmp items_draw4_2
        ; 8BE2 LBCS items_draw4_1 ; 1 남음: 자리 1로
        bcs *+5
        jmp items_draw4_1
loc_8BE6:
        ; 8BE6 RTS
        rts
loc_8BE7:
        ; 8BE7 DEC <tmp_51 ; 방 5: 자리 하나 끝
        dec a:tmp_51
        ; 8BE9 LDA <tmp_51
        lda a:tmp_51
        ; 8BEB BEQ loc_8BF7 ; 세 자리를 모두 그렸다
        beq loc_8BF7
        ; 8BED CMPA #$02 ; 2 남음: 자리 2로
        cmp #$02
        ; 8BEF LBEQ items_draw5_2
        bne *+5
        jmp items_draw5_2
        ; 8BF3 LBCS items_draw5_1 ; 1 남음: 자리 1로
        bcs *+5
        jmp items_draw5_1
loc_8BF7:
        ; 8BF7 RTS
        rts

; ---- items_blink: 물건이 남은 자리를 8프레임마다 색을 바꿔 점멸시킨다
; 집을 수 있는 자리임을 알리는 효과로 보인다. 타일은 그대로 두고 색 RAM만 고친다.
items_blink:
        ; 8BF8 LDA #$03 ; 자리 세 곳
        lda #$03
        ; 8BFA STA <tmp_50
        sta a:tmp_50
        ; 8BFC LDA <stage ; 방 4와 5에만 있다
        lda a:stage
        ; 8BFE CMPA #$04
        cmp #$04
        ; 8C00 BEQ loc_8C07
        beq loc_8C07
        ; 8C02 CMPA #$05 ; 방 5
        cmp #$05
        ; 8C04 BEQ loc_8C24
        beq loc_8C24
        ; 8C06 RTS
        rts
loc_8C07:
        ; 8C07 LDU #vram_item4_0 ; 방 4, 자리 0
        ldx #<(vram_item4_0)
        stx z:rU
        ldx #>(vram_item4_0)
        stx z:rU+1
        ; 8C0A LDA item_stock0 ; 남은 물건이 있으면 점멸
        lda a:item_stock0
        ; 8C0D BNE loc_8C41
        bne loc_8C41
        ; 8C0F DEC <tmp_50 ; 빈 자리는 건너뛴다
        dec a:tmp_50
loc_8C11:
        ; 8C11 LDU #vram_item4_2 ; 방 4, 자리 2
        ldx #<(vram_item4_2)
        stx z:rU
        ldx #>(vram_item4_2)
        stx z:rU+1
        ; 8C14 LDA item_stock2 ; 남은 물건이 있으면 점멸
        lda a:item_stock2
        ; 8C17 BNE loc_8C41
        bne loc_8C41
        ; 8C19 DEC <tmp_50 ; 빈 자리는 건너뛴다
        dec a:tmp_50
loc_8C1B:
        ; 8C1B LDU #vram_item4_1 ; 방 4, 자리 1
        ldx #<(vram_item4_1)
        stx z:rU
        ldx #>(vram_item4_1)
        stx z:rU+1
        ; 8C1E LDA item_stock1 ; 남은 물건이 있으면 점멸
        lda a:item_stock1
        ; 8C21 BNE loc_8C41
        bne loc_8C41
        ; 8C23 RTS
        rts
loc_8C24:
        ; 8C24 LDU #vram_item5_0 ; 방 5, 자리 0
        ldx #<(vram_item5_0)
        stx z:rU
        ldx #>(vram_item5_0)
        stx z:rU+1
        ; 8C27 LDA item_stock0 ; 남은 물건이 있으면 점멸
        lda a:item_stock0
        ; 8C2A BNE loc_8C53
        bne loc_8C53
        ; 8C2C DEC <tmp_50 ; 빈 자리는 건너뛴다
        dec a:tmp_50
loc_8C2E:
        ; 8C2E LDU #vram_item5_2 ; 방 5, 자리 2
        ldx #<(vram_item5_2)
        stx z:rU
        ldx #>(vram_item5_2)
        stx z:rU+1
        ; 8C31 LDA item_stock2 ; 남은 물건이 있으면 점멸
        lda a:item_stock2
        ; 8C34 BNE loc_8C53
        bne loc_8C53
        ; 8C36 DEC <tmp_50 ; 빈 자리는 건너뛴다
        dec a:tmp_50
loc_8C38:
        ; 8C38 LDU #vram_item5_1 ; 방 5, 자리 1
        ldx #<(vram_item5_1)
        stx z:rU
        ldx #>(vram_item5_1)
        stx z:rU+1
        ; 8C3B LDA item_stock1 ; 남은 물건이 있으면 점멸
        lda a:item_stock1
        ; 8C3E BNE loc_8C53
        bne loc_8C53
        ; 8C40 RTS
        rts
loc_8C41:
        ; 8C41 CMPA #$01 ; 0이 아닐 때만 오므로 이 비교는 늘 통과한다
        cmp #$01
        ; 8C43 BCS loc_8C53
        bcc loc_8C53
        ; 8C45 LDX #item4_blink_a ; 방 4의 기본 색
        ldx #<(item4_blink_a)
        stx z:rX
        ldx #>(item4_blink_a)
        stx z:rX+1
        ; 8C48 LDA <frame_lo ; 8프레임마다 번갈아
        lda a:frame_lo
        ; 8C4A ANDA #$08
        and #$08
        ; 8C4C BEQ loc_8C5F
        beq loc_8C5F
        ; 8C4E LDX #item4_blink_b ; 방 4의 밝힌 색
        ldx #<(item4_blink_b)
        stx z:rX
        ldx #>(item4_blink_b)
        stx z:rX+1
        ; 8C51 BRA loc_8C5F
        bra loc_8C5F
loc_8C53:
        ; 8C53 LDX #item5_blink_a ; 방 5의 기본 색
        ldx #<(item5_blink_a)
        stx z:rX
        ldx #>(item5_blink_a)
        stx z:rX+1
        ; 8C56 LDA <frame_lo ; 8프레임마다 번갈아
        lda a:frame_lo
        ; 8C58 ANDA #$08
        and #$08
        ; 8C5A BEQ loc_8C5F
        beq loc_8C5F
        ; 8C5C LDX #item5_blink_b ; 방 5의 밝힌 색
        ldx #<(item5_blink_b)
        stx z:rX
        ldx #>(item5_blink_b)
        stx z:rX+1
loc_8C5F:
        ; 8C5F LDA #$02 ; 가로 2칸
        lda #$02
        ; 8C61 STA <tmp_51
        sta a:tmp_51
loc_8C63:
        ; 8C63 LDA #$02 ; 세로 2칸
        lda #$02
        ; 8C65 STA <tmp_52
        sta a:tmp_52
loc_8C67:
        ; 8C67 LDA ,X+ ; 색 속성만 바꾼다
        lda (rX)
        inc z:rX
        bne L296_
        inc z:rX+1
L296_:
        ; 8C69 STA >-$400,U ; 색 RAM에만 쓴다
        ldx #$00
        ldy #$FC
        jsr vstA_U
        ; 8C6D LEAU <<1,U ; 한 칸 위
        inc z:rU
        bne L297_
        inc z:rU+1
L297_:
        ; 8C6F DEC <tmp_52
        dec a:tmp_52
        ; 8C71 BNE loc_8C67
        bne loc_8C67
        ; 8C73 LEAU <$1E,U ; 다음 세로줄
        tay
        clc
        lda z:rU
        adc #30
        sta z:rU
        bcc L298_
        inc z:rU+1
L298_:
        tya
        ; 8C76 DEC <tmp_51
        dec a:tmp_51
        ; 8C78 BNE loc_8C63
        bne loc_8C63
        ; 8C7A DEC <tmp_50 ; 자리 하나 끝
        dec a:tmp_50
        ; 8C7C LDA <tmp_50
        lda a:tmp_50
        ; 8C7E BEQ loc_8C95 ; 세 자리를 모두 처리했다
        beq loc_8C95
        ; 8C80 LDB <stage ; 방에 따라 다음 자리의 주소가 다르다
        ldx a:stage
        stx z:rB
        ; 8C82 CMPB #$04
        ldx z:rB
        cpx #$04
        ; 8C84 BNE loc_8C8F
        bne loc_8C8F
        ; 8C86 CMPA #$02
        cmp #$02
        ; 8C88 LBEQ loc_8C11 ; 2 남음: 자리 2로
        bne *+5
        jmp loc_8C11
        ; 8C8C LBRA loc_8C1B ; 1 남음: 자리 1로
        jmp loc_8C1B
loc_8C8F:
        ; 8C8F CMPA #$02 ; 방 5도 같은 순서
        cmp #$02
        ; 8C91 BEQ loc_8C2E
        bne *+5
        jmp loc_8C2E
        ; 8C93 BRA loc_8C38
        jmp loc_8C38
loc_8C95:
        ; 8C95 RTS
        rts
