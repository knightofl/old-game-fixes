; CODE3: 아케이드 코드 B78A - BC6F 를 옮긴 것(원본: src/main/enemies_hall2.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- can_stand: 좌표가 길 위인지 검사한다
; 입력 A = X, B = Y, U = 길 기록. C = 1이면 갈 수 없는 곳.
can_stand:
        ; B78A CMPB ,U ; 윗길보다 위면 불가
        tax
        lda z:rB
        cmp (rU)
        sax
        ; B78C BHI loc_B7AC ; 윗길 위쪽
        beq L542_
        bcs loc_B7AC
L542_:
        ; B78E CMPB <<1,U ; 아랫길보다 아래면 불가
        tax
        lda z:rB
        ldy #1
        cmp (rU),y
        sax
        ; B790 BCS loc_B7AC ; 아랫길 아래쪽
        bcc loc_B7AC
        ; B792 CMPA #$18 ; 왼쪽 벽 $18
        cmp #$18
        ; B794 BCS loc_B7AC
        bcc loc_B7AC
        ; B796 CMPA #$EA ; 오른쪽 벽 $EA
        cmp #$EA
        ; B798 BHI loc_B7AC
        beq L543_
        bcs loc_B7AC
L543_:
        ; B79A TST <<2,U ; 막힌 구간이 없는 길이면 통과
        ldy #2
        tax
        lda (rU),y
        sax
        ; B79C BEQ loc_B7AA
        beq loc_B7AA
        ; B79E CMPB <<4,U ; 막힌 구간에서도 이 Y는 지나갈 수 있다
        tax
        lda z:rB
        ldy #4
        cmp (rU),y
        sax
        ; B7A0 BEQ loc_B7AA
        beq loc_B7AA
        ; B7A2 CMPA <<2,U ; 막힌 구간의 왼쪽이면 통과
        ldy #2
        cmp (rU),y
        ; B7A4 BCS loc_B7AA ; 막힌 구간 왼쪽은 통과
        bcc loc_B7AA
        ; B7A6 CMPA <<3,U ; 막힌 구간 안이면 불가
        ldy #3
        cmp (rU),y
        ; B7A8 BLS loc_B7AC
        bcc loc_B7AC
        beq loc_B7AC
loc_B7AA:
        ; B7AA CLRA  ; C = 0: 갈 수 있다
        cla
        clc
        ; B7AB RTS
        rts
loc_B7AC:
        ; B7AC COMA  ; C = 1: 갈 수 없다
        eor #$FF
        sec
        ; B7AD RTS
        rts

; ---- patrol_left: 왼쪽으로 순찰 중
; 길을 바꾼 곳에서 충분히 멀어졌으면(마친 바퀴가 많을수록 짧은 거리) 다른 길로 옮겨 간다.
patrol_left:
        ; B72E JSR step_ahead ; 두 픽셀 앞의 위치
        jsr step_ahead
        ; B731 BSR can_stand ; 그곳이 길 위인가
        jsr can_stand
        ; B733 BCS patrol_blocked ; 막혔으면 방향 전환
        bcs patrol_blocked
patrol_far_check:
        ; B735 LDY #obj13_turn_dist ; 길을 바꾸는 간격 표
        ldx #<(obj13_turn_dist)
        stx z:rY
        ldx #>(obj13_turn_dist)
        stx z:rY+1
        ; B739 LDA <<-$0C,X ; 마지막으로 길을 바꾼 X에서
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
        ; B73B SUBA <<$0B,X ; 얼마나 왔는지
        sec
        ldy #11
        sbc (rX),y
        ; B73D BCC loc_B740 ; 음수면
        bcs loc_B740
        ; B73F NEGA  ; 절댓값
        eor #$FF
        inc a
loc_B740:
        ; B740 LDB <loops_done ; 마친 바퀴 수를 색인으로
        ldx a:loops_done
        stx z:rB
        ; B742 CMPB #$04 ; 최대 3
        ldx z:rB
        cpx #$04
        ; B744 BCS loc_B748 ; 네 단계까지만
        bcc loc_B748
        ; B746 LDB #$03
        ldx #$03
        stx z:rB
loc_B748:
        ; B748 CMPA B,Y ; 간격보다 가까우면
        ldy z:rB
        cmp (rY),y
        ; B74A BCS patrol_keep ; 그대로 진행
        bcc patrol_keep
        ; B74C LDA <<-$0C,X ; 이 자리에서 길을 바꾼다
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
        ; B74E STA <<$0B,X ; 새 기준 위치로 기억
        ldy #11
        sta (rX),y
        ; B750 BRA patrol_change_aisle
        bra patrol_change_aisle

; 가로로 더 갈 수 없을 때: 가능하면 다른 길로, 안 되면 뒤로 돈다.
patrol_blocked:
        ; B752 LDA <<-$0A,X ; 윗길에 있는가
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
        ; B754 CMPA ,U ; (윗길 Y와 비교)
        cmp (rU)
        ; B756 BNE patrol_try_up ; 아니면 위로 올라가 본다
        bne patrol_try_up
        ; B758 JSR check_lane_down ; 아래로 내려갈 수 있는지 (C = 1이면 불가)
        jsr check_lane_down
        ; B75B BCC patrol_go_down ; 갈 수 있으면 아래로
        bcc patrol_go_down
patrol_turn_back:
        ; B75D LDB <<7,X ; 마지막 가로 방향을 뒤집는다: 1 -> 2
        ldy #7
        lda (rX),y
        sta z:rB
        ; B75F LSRB  ; 비트 0이 1이면 왼쪽이었다
        lsr z:rB
        ; B760 BCC loc_B764
        bcc loc_B764
        ; B762 LDB #$02 ; 왼쪽이었으면 오른쪽
        ldx #$02
        stx z:rB
loc_B764:
        ; B764 STB <<7,X ; 오른쪽이었으면 왼쪽(1)
        lda z:rB
        ldy #7
        sta (rX),y
        ; B766 RTS
        rts
patrol_keep:
        ; B767 LDB <<8,X ; 지금 방향 유지
        ldy #8
        lda (rX),y
        sta z:rB
        ; B769 RTS
        rts
patrol_go_down:
        ; B76A LDB #$08 ; 아래로
        ldx #$08
        stx z:rB
        ; B76C RTS
        rts
patrol_try_up:
        ; B76D JSR check_lane_up ; 위로 올라갈 수 있는지
        jsr check_lane_up
        ; B770 BCS patrol_turn_back ; 막혔으면 뒤로 돈다
        bcs patrol_turn_back
        ; B772 LDB #$04 ; 위로
        ldx #$04
        stx z:rB
        ; B774 RTS
        rts
patrol_change_aisle:
        ; B775 LDA <<-$0A,X ; 윗길이면 아래로, 아랫길이면 위로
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
        ; B777 CMPA ,U
        cmp (rU)
        ; B779 BNE loc_B782 ; 아랫길에 있으면 위로
        bne loc_B782
        ; B77B JSR check_lane_down ; 내려갈 수 있는지
        jsr check_lane_down
        ; B77E BCC patrol_go_down ; 갈 수 있으면 아래로
        bcc patrol_go_down
        ; B780 BRA patrol_keep ; 안 되면 계속 직진
        bra patrol_keep
loc_B782:
        ; B782 JSR check_lane_up ; 올라갈 수 있는지
        jsr check_lane_up
        ; B785 BCS patrol_keep ; 안 되면 계속 직진
        bcs patrol_keep
        ; B787 LDB #$04 ; 위로
        ldx #$04
        stx z:rB
        ; B789 RTS
        rts

; ---- patrol_right: 오른쪽으로 순찰 중. 처리는 patrol_left와 같다
patrol_right:
        ; B7AE BSR step_ahead ; 두 픽셀 오른쪽
        jsr step_ahead
        ; B7B0 BSR can_stand ; 길 위인가
        jsr can_stand
        ; B7B2 BCS patrol_blocked ; 막혔으면 방향 전환
        bcs patrol_blocked
        ; B7B4 JMP patrol_far_check ; 아니면 길을 바꿀 때인지 본다
        jmp patrol_far_check

; ---- patrol_vertical: 위아래로 옮겨 가는 중. 길 끝에 닿으면 다시 가로로 걷는다
patrol_vertical:
        ; B7B9 BSR step_ahead ; 진행 방향으로 두 픽셀 앞
        jsr step_ahead
        ; B7BB BSR can_stand ; 아직 두 길 사이면
        jsr can_stand
        ; B7BD BCS loc_B7C2
        bcs loc_B7C2
        ; B7BF LDB <<8,X ; 계속 간다
        ldy #8
        lda (rX),y
        sta z:rB
        ; B7C1 RTS
        rts
loc_B7C2:
        ; B7C2 LDA <<8,X ; 어느 길에 닿았는지: 위로 가던 중이면 윗길
        ldy #8
        lda (rX),y
        ; B7C4 CMPA #$04 ; 위(4)로 가던 중인가
        cmp #$04
        ; B7C6 BEQ loc_B7CC
        beq loc_B7CC
        ; B7C8 LDA <<1,U ; 아래로 가던 중이면 아랫길 Y
        ldy #1
        lda (rU),y
        ; B7CA BRA loc_B7CE
        bra loc_B7CE
loc_B7CC:
        ; B7CC LDA ,U ; 윗길 Y
        lda (rU)
loc_B7CE:
        ; B7CE STA <tmp_50 ; 도착한 길의 Y
        sta a:tmp_50
        ; B7D0 LDA <<7,X ; 전에 걷던 가로 방향으로
        ldy #7
        lda (rX),y
        ; B7D2 LSRA  ; 1은 0으로 바꿔 표의 위치로
        lsr a
        ; B7D3 LSLA
        asl a
        ; B7D4 BSR step_ahead ; 두 픽셀 앞의 X를 구하고
        jsr step_ahead
        ; B7D6 LDB <tmp_50 ; Y는 도착한 길로 바꿔
        ldx a:tmp_50
        stx z:rB
        ; B7D8 BSR can_stand ; 갈 수 있는지 본다
        jsr can_stand
        ; B7DA BCS patrol_turn_back ; 막혔으면 반대쪽으로
        bcc *+5
        jmp patrol_turn_back
        ; B7DC LDB <<7,X ; 전에 걷던 방향으로 계속
        ldy #7
        lda (rX),y
        sta z:rB
        ; B7DE RTS
        rts

; ---- step_ahead: 방향 A로 두 픽셀 앞의 좌표를 D(A = X, B = Y)로 구한다
step_ahead:
        ; B7DF LDY #obj13_probe_offset ; 방향별 (dx, dy) 표, 색인은 짝수 방향 값
        ldx #<(obj13_probe_offset)
        stx z:rY
        ldx #>(obj13_probe_offset)
        stx z:rY+1
        ; B7E3 LDD A,Y
        tay
        lda (rY),y
        tax
        iny
        lda (rY),y
        sta z:rB
        txa
        ; B7E5 ADDA <<-$0C,X ; X + dx
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        clc
        adc (rP)
        ; B7E7 ADDB <<-$0A,X ; Y + dy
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
        lda z:rB
        clc
        adc (rP)
        sta z:rB
        sax
        ; B7E9 RTS
        rts

; ---- chaser2_r1_seg0: 방 1 구간 0에 있는 obj13의 다음 방향
; 주인공도 구간 0이면 순찰(patrol_dir), 아니면 obj1과 같은 코드로 구간 출구를 향한다.
; X = 추적자, Y = 주인공. 돌려주는 B = 방향. chaser2의 표($F27D)에서 불린다.
chaser2_r1_seg0:
        ; B703 LDU #corridor1_obj13_lanes ; 구간 0의 두 갈래 길 좌표
        ldx #<(corridor1_obj13_lanes)
        stx z:rU
        ldx #>(corridor1_obj13_lanes)
        stx z:rU+1
        ; B706 LDA <<-$0E,Y ; 주인공의 구간 번호
        tax
        clc
        lda z:rY
        adc #<(-14)
        sta z:rP
        lda z:rY+1
        adc #>(-14)
        sta z:rP+1
        txa
        lda (rP)
        ; B708 BEQ patrol_dir ; 같은 구간이면 순찰
        beq patrol_dir
        ; B70A JMP corridor1_sec0_exit ; 다르면 다음 구간으로 가는 길 찾기
        jmp corridor1_sec0_exit

; ---- chaser2_r1_seg5: 방 1 구간 5에 있는 obj13의 다음 방향
chaser2_r1_seg5:
        ; B70D LDU #r1_bottom_limits ; 구간 5의 길 좌표
        ldx #<(r1_bottom_limits)
        stx z:rU
        ldx #>(r1_bottom_limits)
        stx z:rU+1
        ; B710 LDA <<-$0E,Y ; 주인공의 구간 번호
        tax
        clc
        lda z:rY
        adc #<(-14)
        sta z:rP
        lda z:rY+1
        adc #>(-14)
        sta z:rP+1
        txa
        lda (rP)
        ; B712 CMPA #$05 ; 주인공도 구간 5인가
        cmp #$05
        ; B714 BEQ patrol_dir ; 그렇다면 순찰
        beq patrol_dir
        ; B716 JMP corridor1_sec5_other ; 다른 구간이면 구간 5의 길 찾기로
        jmp corridor1_sec5_other

; ---- chaser2_r1_seg6: 방 1 구간 6에 있는 obj13의 다음 방향
; 이 구간에서는 주인공이 다른 곳에 있으면 쫓아가지 않고 멈춘다.
chaser2_r1_seg6:
        ; B719 LDU #r1_top_limits ; 구간 6의 길 좌표
        ldx #<(r1_top_limits)
        stx z:rU
        ldx #>(r1_top_limits)
        stx z:rU+1
        ; B71C LDA <<-$0E,Y ; 주인공의 구간 번호
        tax
        clc
        lda z:rY
        adc #<(-14)
        sta z:rP
        lda z:rY+1
        adc #>(-14)
        sta z:rP+1
        txa
        lda (rP)
        ; B71E CMPA #$06 ; 주인공도 구간 6인가
        cmp #$06
        ; B720 BEQ patrol_dir
        beq patrol_dir
        ; B722 CLRB  ; 아니면 정지
        stz z:rB
        ; B723 RTS
        rts

; ---- patrol_dir: 두 갈래 길을 오가는 순찰 방향을 정한다
; U = 길 기록 5바이트: 윗길 Y, 아랫길 Y, 막힌 구간의 X 시작과 끝(0 = 없음), 막힌 구간에서 지나갈 수 있는 Y.
; 주인공의 위치를 보지 않고 길을 따라 돌아다닌다. +$17 = 마지막 가로 방향, +$18 = 지금 방향, +$1B = 마지막으로 길을 바꾼 X.
; ? 원작 버그 후보: 방향이 0($B722, $B862에서 정지)이면 왼쪽 처리로 들어가고, +$1B에서 충분히 멀지 않으면 $B767이 0을 그대로 돌려줘 계속 서 있다.
patrol_dir:
        ; B724 LDA <<8,X ; 지금 가는 방향
        ldy #8
        lda (rX),y
        ; B726 LSRA  ; 1은 0으로, 나머지는 그대로 짝수로 만들어 표의 바이트 위치로 쓴다
        lsr a
        ; B727 LSLA
        asl a
        ; B728 LDY #obj13_roam_tbl ; 방향별 순찰 처리
        ldx #<(obj13_roam_tbl)
        stx z:rY
        ldx #>(obj13_roam_tbl)
        stx z:rY+1
        ; B72C JMP [A,Y]
        tax
        jmp (T_B72C,x)

; ---- chaser2_r3_seg0: 방 3 구간 0에 있는 obj13의 다음 방향
chaser2_r3_seg0:
        ; B83D LDU #corridor3_obj13_lanes ; 구간 0의 길 좌표
        ldx #<(corridor3_obj13_lanes)
        stx z:rU
        ldx #>(corridor3_obj13_lanes)
        stx z:rU+1
        ; B840 LDA <<-$0E,Y ; 주인공의 구간
        tax
        clc
        lda z:rY
        adc #<(-14)
        sta z:rP
        lda z:rY+1
        adc #>(-14)
        sta z:rP+1
        txa
        lda (rP)
        ; B842 LBEQ patrol_dir ; 같은 구간이면 순찰
        beq patrol_dir
        ; B846 JMP corridor3_sec0_exit ; 다르면 구간 출구로
        jmp corridor3_sec0_exit

; ---- chaser2_r3_seg5: 방 3 구간 5에 있는 obj13의 다음 방향
chaser2_r3_seg5:
        ; B849 LDU #r3_mid_limits ; 구간 5의 길 좌표
        ldx #<(r3_mid_limits)
        stx z:rU
        ldx #>(r3_mid_limits)
        stx z:rU+1
        ; B84C LDA <<-$0E,Y ; 주인공의 구간
        tax
        clc
        lda z:rY
        adc #<(-14)
        sta z:rP
        lda z:rY+1
        adc #>(-14)
        sta z:rP+1
        txa
        lda (rP)
        ; B84E CMPA #$05 ; 주인공도 구간 5인가
        cmp #$05
        ; B850 LBEQ patrol_dir ; 그렇다면 순찰
        beq patrol_dir
        ; B854 JMP corridor3_sec5_other
        jmp corridor3_sec5_other

; ---- chaser2_r3_seg6: 방 3 구간 6에 있는 obj13의 다음 방향. 주인공이 다른 곳이면 정지
chaser2_r3_seg6:
        ; B857 LDU #r3_bottom_limits ; 구간 6의 길 좌표
        ldx #<(r3_bottom_limits)
        stx z:rU
        ldx #>(r3_bottom_limits)
        stx z:rU+1
        ; B85A LDA <<-$0E,Y ; 주인공의 구간
        tax
        clc
        lda z:rY
        adc #<(-14)
        sta z:rP
        lda z:rY+1
        adc #>(-14)
        sta z:rP+1
        txa
        lda (rP)
        ; B85C CMPA #$06 ; 주인공도 구간 6인가
        cmp #$06
        ; B85E LBEQ patrol_dir ; 그렇다면 순찰
        beq patrol_dir
        ; B862 CLRB  ; 아니면 정지
        stz z:rB
        ; B863 RTS
        rts

; ---- thrower_wait: 상태 0. 다음 등장까지 기다렸다가 주인공이 있는 길의 화면 끝에 나타난다
thrower_wait:
        ; B876 LDA <frame_lo ; 두 프레임에 한 번만 센다
        lda a:frame_lo
        ; B878 ANDA #$01
        and #$01
        ; B87A BNE loc_B8CB ; 홀수 프레임은 쉰다
        beq *+5
        jmp loc_B8CB
        ; B87C DEC <<-$0D,X ; 등장까지 남은 시간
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
        ; B87E BNE loc_B8CB
        beq *+5
        jmp loc_B8CB
        ; B880 LDY #obj0_ix ; Y = 주인공
        ldx #<(obj0_ix)
        stx z:rY
        ldx #>(obj0_ix)
        stx z:rY+1
        ; B884 LDA #$01
        lda #$01
        ; B886 STA <<-$10,U ; 두 스프라이트를 모두 켠다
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
        ; B888 STA <<-$10,X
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
        ; B88A LDA <stage ; 방 1과 방 3은
        lda a:stage
        ; B88C CMPA #$01
        cmp #$01
        ; B88E LBNE loc_B91E ; 나타날 자리를 따로 정한다
        beq *+5
        jmp loc_B91E
        ; B892 BSR thrower_pos_r1 ; 방 1의 자리: tmp_50 = Y, tmp_51 = 0이면 왼쪽 끝
        jsr thrower_pos_r1
thrower_place:
        ; B894 LDA <tmp_50 ; 주인공이 다니는 길의 높이에 맞춘다
        lda a:tmp_50
        ; B896 STA <<-$0A,X ; 인물과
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
        ; B898 STA <<-$0A,U ; 물건의 Y
        tax
        clc
        lda z:rU
        adc #<(-10)
        sta z:rP
        lda z:rU+1
        adc #>(-10)
        sta z:rP+1
        txa
        sta (rP)
        ; B89A LDA <tmp_51 ; 어느 쪽 끝인가
        lda a:tmp_51
        ; B89C BNE loc_B8A9
        bne loc_B8A9
        ; B89E CLR <<-3,U ; 물건은 오른쪽으로 날아간다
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
        ; B8A0 LDA #$50 ; 오른쪽을 보는 그림
        lda #$50
        ; B8A2 STA <<-7,X
        tax
        clc
        lda z:rX
        adc #<(-7)
        sta z:rP
        lda z:rX+1
        adc #>(-7)
        sta z:rP+1
        txa
        sta (rP)
        ; B8A4 LDD #$0610 ; 인물 X = 6, 물건 X = $10
        ldx #$10
        stx z:rB
        lda #$06
        ; B8A7 BRA loc_B8B6
        bra loc_B8B6
loc_B8A9:
        ; B8A9 LDD #$FAF0 ; 오른쪽 끝: 인물 X = $FA, 물건 X = $F0
        ldx #$F0
        stx z:rB
        lda #$FA
        ; B8AC STA <<-3,U ; 물건은 왼쪽으로 날아간다
        tax
        clc
        lda z:rU
        adc #<(-3)
        sta z:rP
        lda z:rU+1
        adc #>(-3)
        sta z:rP+1
        txa
        sta (rP)
        ; B8AE PSHS A
        pha
        ; B8B0 LDA #$70 ; 왼쪽을 보는 그림
        lda #$70
        ; B8B2 STA <<-7,X
        tax
        clc
        lda z:rX
        adc #<(-7)
        sta z:rP
        lda z:rX+1
        adc #>(-7)
        sta z:rP+1
        txa
        sta (rP)
        ; B8B4 PULS A
        pla
loc_B8B6:
        ; B8B6 STA <<-$0C,X ; 인물과 물건의 X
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
        ; B8B8 STB <<-$0C,U
        tax
        clc
        lda z:rU
        adc #<(-12)
        sta z:rP
        lda z:rU+1
        adc #>(-12)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; B8BA LDD #$B4BC ; 든 자세 $B4, 물건 $BC
        ldx #$BC
        stx z:rB
        lda #$B4
        ; B8BD STA <<-8,X ; 인물의 타일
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
        ; B8BF STB <<-8,U ; 물건의 타일
        tax
        clc
        lda z:rU
        adc #<(-8)
        sta z:rP
        lda z:rU+1
        adc #>(-8)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; B8C1 LDA #$70 ; 물건의 속성
        lda #$70
        ; B8C3 STA <<-7,U
        tax
        clc
        lda z:rU
        adc #<(-7)
        sta z:rP
        lda z:rU+1
        adc #>(-7)
        sta z:rP+1
        txa
        sta (rP)
        ; B8C5 LDA #$0A ; 10프레임 동안 걸어 나온다
        lda #$0A
        ; B8C7 STA <<-$0D,X ; 나오는 시간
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
        ; B8C9 INC <<-$0F,X ; 상태 1로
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
loc_B8CB:
        ; B8CB RTS
        rts
loc_B91E:
        ; B91E BSR thrower_pos_r3 ; 방 3의 자리를 구해
        jsr thrower_pos_r3
        ; B920 JMP thrower_place ; 같은 방법으로 놓는다
        jmp thrower_place

; ---- thrower_pos_r1: 방 1에서 나타날 자리를 정한다
; 결과: tmp_50 = Y, tmp_51 = 0이면 왼쪽 끝, 아니면 오른쪽 끝. 주인공의 구간과 위치를 따른다.
thrower_pos_r1:
        ; B8CC LDA <<-$0E,Y ; 주인공의 구간
        tax
        clc
        lda z:rY
        adc #<(-14)
        sta z:rP
        lda z:rY+1
        adc #>(-14)
        sta z:rP+1
        txa
        lda (rP)
        ; B8CE BEQ loc_B8DE ; 구간 0
        beq loc_B8DE
        ; B8D0 CMPA #$06 ; 구간 6
        cmp #$06
        ; B8D2 BEQ loc_B906
        beq loc_B906
        ; B8D4 CMPA #$05 ; 구간 5
        cmp #$05
        ; B8D6 BEQ loc_B8EB
        beq loc_B8EB
        ; B8D8 LDD #$1201 ; 구간 1-4(층 사이): 아래층 Y $12의 오른쪽
        ldx #$01
        stx z:rB
        lda #$12
        ; B8DB STD <tmp_50 ; 두 값을 한 번에
        sta a:tmp_50
        ldx z:rB
        stx a:tmp_50+1
        ; B8DD RTS
        rts
loc_B8DE:
        ; B8DE LDA <<-$0A,Y ; 구간 0: 주인공이 아랫길($52)에 있으면 그 길
        tax
        clc
        lda z:rY
        adc #<(-10)
        sta z:rP
        lda z:rY+1
        adc #>(-10)
        sta z:rP+1
        txa
        lda (rP)
        ; B8E0 CMPA #$52
        cmp #$52
        ; B8E2 BEQ loc_B8E6
        beq loc_B8E6
        ; B8E4 LDA #$5C ; 아니면 윗길 $5C
        lda #$5C
loc_B8E6:
        ; B8E6 STA <tmp_50 ; 정한 Y를
        sta a:tmp_50
        ; B8E8 STA <tmp_51 ; 오른쪽 끝
        sta a:tmp_51
        ; B8EA RTS
        rts
loc_B8EB:
        ; B8EB LDA <<-$0A,Y ; 구간 5: 아랫길 $0A에 있으면
        tax
        clc
        lda z:rY
        adc #<(-10)
        sta z:rP
        lda z:rY+1
        adc #>(-10)
        sta z:rP+1
        txa
        lda (rP)
        ; B8ED CMPA #$0A ; 구간 5의 아랫길
        cmp #$0A
        ; B8EF BEQ loc_B901
        beq loc_B901
        ; B8F1 LDA #$12 ; 윗길 $12
        lda #$12
        ; B8F3 STA <tmp_50
        sta a:tmp_50
        ; B8F5 LDA <<-$0C,Y ; 주인공이 X $68보다 오른쪽이면 오른쪽 끝에서
        tax
        clc
        lda z:rY
        adc #<(-12)
        sta z:rP
        lda z:rY+1
        adc #>(-12)
        sta z:rP+1
        txa
        lda (rP)
        ; B8F7 CMPA #$68
        cmp #$68
        ; B8F9 BHI loc_B8FE
        beq L545_
        bcs loc_B8FE
L545_:
        ; B8FB CLR <tmp_51 ; 왼쪽 끝
        stz a:tmp_51
        ; B8FD RTS
        rts
loc_B8FE:
        ; B8FE STA <tmp_51 ; 오른쪽 끝
        sta a:tmp_51
        ; B900 RTS
        rts
loc_B901:
        ; B901 STA <tmp_50 ; 아랫길에서는 언제나 오른쪽 끝
        sta a:tmp_50
        ; B903 STA <tmp_51
        sta a:tmp_51
        ; B905 RTS
        rts
loc_B906:
        ; B906 LDA <<-$0A,Y ; 구간 6: 아랫길 $9A에 있으면 그 길
        tax
        clc
        lda z:rY
        adc #<(-10)
        sta z:rP
        lda z:rY+1
        adc #>(-10)
        sta z:rP+1
        txa
        lda (rP)
        ; B908 CMPA #$9A ; 구간 6의 아랫길
        cmp #$9A
        ; B90A BNE loc_B910
        bne loc_B910
        ; B90C STA <tmp_50
        sta a:tmp_50
        ; B90E BRA loc_B914
        bra loc_B914
loc_B910:
        ; B910 LDA #$A4 ; 아니면 윗길 $A4
        lda #$A4
        ; B912 STA <tmp_50
        sta a:tmp_50
loc_B914:
        ; B914 LDA <<-$0C,Y ; 주인공이 화면 오른쪽 절반(X >= $80)이면 오른쪽 끝에서
        tax
        clc
        lda z:rY
        adc #<(-12)
        sta z:rP
        lda z:rY+1
        adc #>(-12)
        sta z:rP+1
        txa
        lda (rP)
        ; B916 BPL loc_B91B
        bpl loc_B91B
        ; B918 STA <tmp_51
        sta a:tmp_51
        ; B91A RTS
        rts
loc_B91B:
        ; B91B CLR <tmp_51 ; 왼쪽 끝
        stz a:tmp_51
        ; B91D RTS
        rts

; ---- thrower_pos_r3: 방 3에서 나타날 자리를 정한다 (방 1과 좌우가 반대인 구조)
thrower_pos_r3:
        ; B923 LDA <<-$0E,Y ; 주인공의 구간
        tax
        clc
        lda z:rY
        adc #<(-14)
        sta z:rP
        lda z:rY+1
        adc #>(-14)
        sta z:rP+1
        txa
        lda (rP)
        ; B925 BEQ loc_B935 ; 구간 0
        beq loc_B935
        ; B927 CMPA #$06 ; 구간 6
        cmp #$06
        ; B929 BEQ loc_B95D
        beq loc_B95D
        ; B92B CMPA #$05 ; 구간 5
        cmp #$05
        ; B92D BEQ loc_B942
        beq loc_B942
        ; B92F LDD #$5A00 ; 구간 1-4: Y $5A의 왼쪽
        stz z:rB
        lda #$5A
        ; B932 STD <tmp_50
        sta a:tmp_50
        ldx z:rB
        stx a:tmp_50+1
        ; B934 RTS
        rts
loc_B935:
        ; B935 LDA <<-$0A,Y ; 구간 0: 아랫길 $9A
        tax
        clc
        lda z:rY
        adc #<(-10)
        sta z:rP
        lda z:rY+1
        adc #>(-10)
        sta z:rP+1
        txa
        lda (rP)
        ; B937 CMPA #$9A ; 구간 0의 아랫길
        cmp #$9A
        ; B939 BEQ loc_B93D
        beq loc_B93D
        ; B93B LDA #$A4 ; 또는 윗길 $A4
        lda #$A4
loc_B93D:
        ; B93D STA <tmp_50
        sta a:tmp_50
        ; B93F CLR <tmp_51 ; 언제나 왼쪽 끝
        stz a:tmp_51
        ; B941 RTS
        rts
loc_B942:
        ; B942 LDA <<-$0A,Y ; 구간 5: 아랫길 $52에 있으면
        tax
        clc
        lda z:rY
        adc #<(-10)
        sta z:rP
        lda z:rY+1
        adc #>(-10)
        sta z:rP+1
        txa
        lda (rP)
        ; B944 CMPA #$52 ; 구간 5의 아랫길
        cmp #$52
        ; B946 BEQ loc_B958
        beq loc_B958
        ; B948 LDA #$5A ; 윗길 $5A
        lda #$5A
        ; B94A STA <tmp_50
        sta a:tmp_50
        ; B94C LDA <<-$0C,Y ; 주인공이 X $98보다 오른쪽이면 오른쪽 끝에서
        tax
        clc
        lda z:rY
        adc #<(-12)
        sta z:rP
        lda z:rY+1
        adc #>(-12)
        sta z:rP+1
        txa
        lda (rP)
        ; B94E CMPA #$98
        cmp #$98
        ; B950 BHI loc_B955
        beq L546_
        bcs loc_B955
L546_:
        ; B952 CLR <tmp_51 ; 왼쪽 끝
        stz a:tmp_51
        ; B954 RTS
        rts
loc_B955:
        ; B955 STA <tmp_51 ; 오른쪽 끝
        sta a:tmp_51
        ; B957 RTS
        rts
loc_B958:
        ; B958 STA <tmp_50 ; 아랫길에서는 언제나 왼쪽 끝
        sta a:tmp_50
        ; B95A CLR <tmp_51
        stz a:tmp_51
        ; B95C RTS
        rts
loc_B95D:
        ; B95D LDA <<-$0A,Y ; 구간 6: 아랫길 $0A에 있으면 그 길
        tax
        clc
        lda z:rY
        adc #<(-10)
        sta z:rP
        lda z:rY+1
        adc #>(-10)
        sta z:rP+1
        txa
        lda (rP)
        ; B95F CMPA #$0A ; 구간 6의 아랫길
        cmp #$0A
        ; B961 BNE loc_B967
        bne loc_B967
        ; B963 STA <tmp_50
        sta a:tmp_50
        ; B965 BRA loc_B96B
        bra loc_B96B
loc_B967:
        ; B967 LDA #$12 ; 아니면 윗길 $12
        lda #$12
        ; B969 STA <tmp_50
        sta a:tmp_50
loc_B96B:
        ; B96B LDA <<-$0C,Y ; 화면 오른쪽 절반이면 오른쪽 끝에서
        tax
        clc
        lda z:rY
        adc #<(-12)
        sta z:rP
        lda z:rY+1
        adc #>(-12)
        sta z:rP+1
        txa
        lda (rP)
        ; B96D BPL loc_B972
        bpl loc_B972
        ; B96F STA <tmp_51
        sta a:tmp_51
        ; B971 RTS
        rts
loc_B972:
        ; B972 CLR <tmp_51 ; 왼쪽 끝
        stz a:tmp_51
        ; B974 RTS
        rts

; ---- dancer_kick: 방 2에서 주인공이 가까이 오면 춤추는 인물이 주인공 쪽으로 큰 동작을 한다
; 두 바퀴째(loops_done 0, 1)까지는 방에 들어온 지 $2000프레임(약 2분 15초)이 지나야 시작한다.
; obj2를 큰 동작의 바깥쪽 절반(? 뻗은 다리)으로 쓴다. 한 번에 한 명만 한다.
dancer_kick:
        ; BA3D JSR dancers_move ; 무리의 이동
        jsr dancers_move
        ; BA40 LDA <loops_done ; 마친 바퀴 수
        lda a:loops_done
        ; BA42 CMPA #$02 ; 둘 이상이면 바로
        cmp #$02
        ; BA44 BCC loc_BA4F ; 바로 시작
        bcs loc_BA4F
        ; BA46 LDD room_timer ; 방에 들어온 뒤의 프레임 수
        ldx a:room_timer+1
        stx z:rB
        lda a:room_timer
        ; BA49 CMPD #$2000 ; $2000 미만이면 아직
        cmp #$20
        bne L551_
        ldx z:rB
        cpx #$00
L551_:
        ; BA4D BCS loc_BABA
        bcs *+5
        jmp loc_BABA
loc_BA4F:
        ; BA4F LDX #obj3_ix ; X = 첫 번째 인물(obj3)
        ldx #<(obj3_ix)
        stx z:rX
        ldx #>(obj3_ix)
        stx z:rX+1
        ; BA52 LDU #obj2_ix ; U = 동작의 바깥쪽 절반(obj2)
        ldx #<(obj2_ix)
        stx z:rU
        ldx #>(obj2_ix)
        stx z:rU+1
        ; BA55 TST <<-$10,U ; 이미 누군가 하고 있으면 이어서 한다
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
        ; BA57 BNE kick_follow
        beq *+5
        jmp kick_follow
        ; BA59 LDA #$09 ; 아홉 명
        lda #$09
        ; BA5B STA <tmp_50 ; 남은 사람 수
        sta a:tmp_50
kick_find:
        ; BA5D LDA <<-$0C,X ; 가로로 $18픽셀 이내이고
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
        ; BA5F SUBA obj0_x ; 주인공 X
        sec
        sbc a:obj0_x
        ; BA62 ADDA #$18
        clc
        adc #$18
        ; BA64 CMPA #$30 ; (-$18..+$18)
        cmp #$30
        ; BA66 BHI loc_BAB3 ; 멀면 다음 사람
        beq L552_
        bcc *+5
        jmp loc_BAB3
L552_:
        ; BA68 LDA <<-$0A,X ; 세로로도 $18픽셀 이내인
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
        ; BA6A SUBA obj0_y ; 주인공 Y
        sec
        sbc a:obj0_y
        ; BA6D ADDA #$18 ; 사람을 찾는다
        clc
        adc #$18
        ; BA6F CMPA #$30
        cmp #$30
        ; BA71 BHI loc_BAB3 ; 멀면 다음 사람
        beq L553_
        bcc *+5
        jmp loc_BAB3
L553_:
        ; BA73 INC <<-$10,U ; 바깥쪽 절반을 켠다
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
        inc a
        sta (rP)
        ; BA75 INC <$18,U ; 위쪽 스프라이트도 켠다
        ldy #24
        lda (rU),y
        inc a
        sta (rU),y
        ; BA78 STX ,U ; 누가 하는지 기억
        lda z:rX+1
        sta (rU)
        lda z:rX
        ldy #1
        sta (rU),y
        ; BA7A LDB <<-$0A,X ; 높이를 그 사람에게 맞춘다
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
        ; BA7C STB <<-$0A,U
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
        ; BA7E ADDB #$10 ; 두 번째 스프라이트는 16픽셀 위
        lda z:rB
        clc
        adc #$10
        sta z:rB
        ; BA80 STB <$1E,U
        lda z:rB
        ldy #30
        sta (rU),y
        ; BA83 LDA #$F0 ; 기본은 16픽셀 왼쪽
        lda #$F0
        ; BA85 LDB <<-$0C,X ; 주인공이 어느 쪽인가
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
        sta z:rB
        sax
        ; BA87 CMPB obj0_x
        ldx z:rB
        cpx a:obj0_x
        ; BA8A BHI loc_BA90
        beq L554_
        bcs loc_BA90
L554_:
        ; BA8C NEGA  ; 주인공이 오른쪽이거나 같은 자리면 16픽셀 오른쪽
        eor #$FF
        inc a
        ; BA8D CLRB  ; 방향 0 = 오른쪽
        stz z:rB
        ; BA8E BRA loc_BA92
        bra loc_BA92
loc_BA90:
        ; BA90 LDB #$01 ; 방향 1 = 왼쪽
        ldx #$01
        stx z:rB
loc_BA92:
        ; BA92 STB <<-3,U ; 방향 기록
        tax
        clc
        lda z:rU
        adc #<(-3)
        sta z:rP
        lda z:rU+1
        adc #>(-3)
        sta z:rP+1
        txa
        tax
        lda z:rB
        sta (rP)
        sax
        ; BA94 STB <tmp_51 ; 바깥쪽 그림 번호로도 쓴다
        ldx z:rB
        stx a:tmp_51
        ; BA96 ADDA <<-$0C,X ; 바깥쪽 절반의 X
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        clc
        adc (rP)
        ; BA98 STA <<-$0C,U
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
        ; BA9A STA <$1C,U
        ldy #28
        sta (rU),y
        ; BA9D CLR <<-4,X ; 두 애니메이션을 처음부터 맞춰 시작
        tax
        clc
        lda z:rX
        adc #<(-4)
        sta z:rP
        lda z:rX+1
        adc #>(-4)
        sta z:rP+1
        txa
        cla
        sta (rP)
        ; BA9F CLR <<-4,U
        tax
        clc
        lda z:rU
        adc #<(-4)
        sta z:rP
        lda z:rU+1
        adc #>(-4)
        sta z:rP+1
        txa
        cla
        sta (rP)
        ; BAA1 PSHS U
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; BAA3 LDU #anim_room2_grab ; 인물 쪽 그림, 번호 = 방향
        ldx #<(anim_room2_grab)
        stx z:rU
        ldx #>(anim_room2_grab)
        stx z:rU+1
        ; BAA6 JSR anim_set
        jsr far_s_anim_set
        ; BAA9 PULS X ; X = obj2
        plx
        stx z:rX+1
        plx
        stx z:rX
        ; BAAB LDU #anim_room2_grab_2 ; 바깥쪽 그림
        ldx #<(anim_room2_grab_2)
        stx z:rU
        ldx #>(anim_room2_grab_2)
        stx z:rU+1
        ; BAAE LDB <tmp_51
        ldx a:tmp_51
        stx z:rB
        ; BAB0 JMP anim_set
        jmp far_s_anim_set
loc_BAB3:
        ; BAB3 LEAX <$38,X ; 다음 사람
        tay
        clc
        lda z:rX
        adc #56
        sta z:rX
        bcc L555_
        inc z:rX+1
L555_:
        tya
        ; BAB6 DEC <tmp_50
        dec a:tmp_50
        ; BAB8 BNE kick_find
        beq *+5
        jmp kick_find
loc_BABA:
        ; BABA RTS
        rts

; 이미 시작한 동작: 바깥쪽 절반을 인물에 붙여 움직이고 네 번 되풀이하면 끝낸다.
kick_follow:
        ; BABB LDX ,U ; X = 동작 중인 인물
        lda (rU)
        sta z:rX+1
        ldy #1
        lda (rU),y
        sta z:rX
        ; BABD LDA #$F0 ; 방향에 따라 16픽셀 왼쪽
        lda #$F0
        ; BABF TST <<-3,U
        tax
        clc
        lda z:rU
        adc #<(-3)
        sta z:rP
        lda z:rU+1
        adc #>(-3)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sax
        ; BAC1 BNE loc_BAC4
        bne loc_BAC4
        ; BAC3 NEGA  ; 또는 오른쪽
        eor #$FF
        inc a
loc_BAC4:
        ; BAC4 ADDA <<-$0C,X ; 인물의 좌표에 맞춘다
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        clc
        adc (rP)
        ; BAC6 LDB <<-$0A,X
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
        ; BAC8 STA <<-$0C,U ; obj2의 두 스프라이트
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
        ; BACA STA <$1C,U
        ldy #28
        sta (rU),y
        ; BACD STB <<-$0A,U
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
        ; BACF ADDB #$10 ; 위쪽 절반은 16픽셀 위
        lda z:rB
        clc
        adc #$10
        sta z:rB
        ; BAD1 STB <$1E,U
        lda z:rB
        ldy #30
        sta (rU),y
        ; BAD4 EXG U,X ; X = obj2, U = 인물
        ldx z:rU
        ldy z:rX
        stx z:rX
        sty z:rU
        ldx z:rU+1
        ldy z:rX+1
        stx z:rX+1
        sty z:rU+1
        ; BAD6 JSR anim_step ; 바깥쪽 그림만 진행 (인물은 $AE2B에서)
        jsr far_s_anim_step
        ; BAD9 LDA <<-8,U ; 인물이 마지막 그림(타일 $0A)이고
        tax
        clc
        lda z:rU
        adc #<(-8)
        sta z:rP
        lda z:rU+1
        adc #>(-8)
        sta z:rP+1
        txa
        lda (rP)
        ; BADB CMPA #$0A
        cmp #$0A
        ; BADD BNE loc_BAF7
        bne loc_BAF7
        ; BADF TST <<-4,U ; 그 시간도 끝났으면
        tax
        clc
        lda z:rU
        adc #<(-4)
        sta z:rP
        lda z:rU+1
        adc #>(-4)
        sta z:rP+1
        txa
        lda (rP)
        ; BAE1 BNE loc_BAF7
        bne loc_BAF7
        ; BAE3 INC <<2,X ; 한 번 한 것으로 센다
        ldy #2
        lda (rX),y
        inc a
        sta (rX),y
        ; BAE5 LDA <<2,X ; 되풀이한 횟수
        ldy #2
        lda (rX),y
        ; BAE7 CMPA #$04 ; 네 번 했는가
        cmp #$04
        ; BAE9 BNE loc_BAF7
        bne loc_BAF7
        ; BAEB CLR <<2,X ; 횟수를 지우고
        ldy #2
        cla
        sta (rX),y
        ; BAED CLR <<-$10,X ; obj2를 끈다
        tax
        clc
        lda z:rX
        adc #<(-16)
        sta z:rP
        lda z:rX+1
        adc #>(-16)
        sta z:rP+1
        txa
        cla
        sta (rP)
        ; BAEF CLR <$18,X
        ldy #24
        cla
        sta (rX),y
        ; BAF2 LDD #$E01D ; 인물은 평소의 춤으로 되돌린다
        ldx #$1D
        stx z:rB
        lda #$E0
        ; BAF5 STD <<-6,U
        tax
        clc
        lda z:rU
        adc #<(-6)
        sta z:rP
        lda z:rU+1
        adc #>(-6)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
loc_BAF7:
        ; BAF7 RTS
        rts

; ---- dancers_move: 춤추는 인물 아홉 명(obj3-obj11)의 이동
; +1 = 0이면 제자리(+$12, +$13)를 중심으로 +$14픽셀 안을 좌우로 오가고, 주인공이 가까우면 +1 = 1이 되어 원을 그리며 돈다.
; +$0D: 오갈 때는 0 오른쪽, 2 왼쪽. 원을 돌 때는 16방향 각도(0 위, 4 오른쪽, 8 아래, $0C 왼쪽).
dancers_move:
        ; BAF8 LDX #obj3_ix
        ldx #<(obj3_ix)
        stx z:rX
        ldx #>(obj3_ix)
        stx z:rX+1
        ; BAFB LDA #$09 ; 아홉 명
        lda #$09
        ; BAFD STA <tmp_50
        sta a:tmp_50
dancer_loop:
        ; BAFF TST <<-$10,X ; 없는 자리는 건너뛴다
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
        ; BB01 LBEQ dancer_next
        bne *+5
        jmp dancer_next
        ; BB05 LDA <<-$0F,X ; 원을 돌고 있는가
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
        ; BB07 BNE dancer_circle ; 그렇다면 원 처리로
        beq *+5
        jmp dancer_circle
        ; BB09 BSR dancer_sway ; 좌우로 한 걸음
        jsr dancer_sway
        ; BB0B LDA <<6,X ; 상태가 바뀐 뒤의 시간
        ldy #6
        lda (rX),y
        ; BB0D INCA
        inc a
        ; BB0E CMPA #$0A ; 10프레임 동안은 다시 바꾸지 않는다
        cmp #$0A
        ; BB10 BHI loc_BB17
        beq L556_
        bcs loc_BB17
L556_:
        ; BB12 STA <<6,X ; 시간만 기록
        ldy #6
        sta (rX),y
        ; BB14 JMP dancer_next
        jmp dancer_next
loc_BB17:
        ; BB17 JSR dancer_at_home ; 제자리에 왔을 때만
        jsr dancer_at_home
        ; BB1A LBCC dancer_next ; 원을 돌기 시작할 수 있다
        bcs *+5
        jmp dancer_next
        ; BB1E JSR dancer_near_player ; 주인공이 가까운가
        jsr dancer_near_player
        ; BB21 LBCC dancer_next ; 멀면 계속 오간다
        bcs *+5
        jmp dancer_next
        ; BB25 LDD <<2,X ; X를 제자리로 맞추고, B = 제자리 Y
        ldy #3
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; BB27 STA <<-$0C,X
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
        ; BB29 STA <$1C,X
        ldy #28
        sta (rX),y
        ; BB2C LDA <<-3,X ; 걷던 방향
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
        ; BB2E BNE loc_BB3C
        bne loc_BB3C
        ; BB30 LDA #$04 ; 오른쪽으로 걷던 중이면 각도 4에서 시작
        lda #$04
        ; BB32 STA <<-3,X ; 각도 4
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        sta (rP)
        ; BB34 CLRA
        cla
        ; BB35 CMPB obj0_y ; 주인공이 아래쪽이거나 같은 높이면 시계 방향
        ldx z:rB
        cpx a:obj0_y
        ; BB38 BCC loc_BB47
        bcs loc_BB47
        ; BB3A BRA loc_BB46 ; 위쪽이면 반시계 방향
        bra loc_BB46
loc_BB3C:
        ; BB3C LDA #$0C ; 왼쪽으로 걷던 중이면 각도 $0C에서 시작
        lda #$0C
        ; BB3E STA <<-3,X ; 각도 $0C
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        sta (rP)
        ; BB40 CLRA
        cla
        ; BB41 CMPB obj0_y ; 주인공이 위쪽이면 시계 방향
        ldx z:rB
        cpx a:obj0_y
        ; BB44 BCS loc_BB47
        bcc loc_BB47
loc_BB46:
        ; BB46 INCA  ; 반시계 방향
        inc a
loc_BB47:
        ; BB47 STA <<7,X ; 도는 방향: 0 시계, 1 반시계
        ldy #7
        sta (rX),y
        ; BB49 CLR <<5,X ; 각도를 바꿀 시간과
        ldy #5
        cla
        sta (rX),y
        ; BB4B CLR <<6,X ; 경과 시간을 처음부터
        ldy #6
        cla
        sta (rX),y
        ; BB4D INC <<-$0F,X ; 원을 도는 상태로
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
        ; BB4F JMP dancer_next
        jmp dancer_next

; 원을 도는 중: 제자리로 돌아왔을 때 주인공이 멀어졌으면 다시 좌우로 오간다.
dancer_circle:
        ; BB82 BSR dancer_circle_step ; 원을 따라 한 걸음
        jsr dancer_circle_step
        ; BB84 LDA <<6,X ; 돌기 시작한 뒤의 시간
        ldy #6
        lda (rX),y
        ; BB86 INCA
        inc a
        ; BB87 CMPA #$0A ; 10프레임 동안은 검사하지 않는다
        cmp #$0A
        ; BB89 BHI loc_BB8F ; 넘었으면 검사
        beq L557_
        bcs loc_BB8F
L557_:
        ; BB8B STA <<6,X
        ldy #6
        sta (rX),y
        ; BB8D BRA dancer_next
        bra dancer_next
loc_BB8F:
        ; BB8F BSR dancer_at_home ; 제자리에 왔는가
        jsr dancer_at_home
        ; BB91 BCC dancer_next
        bcc dancer_next
        ; BB93 BSR dancer_near_player ; 주인공이 아직 가까우면
        jsr dancer_near_player
        ; BB95 BCS dancer_next ; 한 바퀴 더
        bcs dancer_next
        ; BB97 LDD <<2,X ; 제자리에 정확히 맞춘다
        ldy #3
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; BB99 STA <<-$0C,X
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
        ; BB9B STA <$1C,X
        ldy #28
        sta (rX),y
        ; BB9E STB <<-$0A,X ; 높이도
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; BBA0 ADDB #$10 ; 위쪽 스프라이트
        lda z:rB
        clc
        adc #$10
        sta z:rB
        ; BBA2 STB <$1E,X
        lda z:rB
        ldy #30
        sta (rX),y
        ; BBA5 CLR <<-$0F,X ; 오가는 상태로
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
        ; BBA7 CLR <<6,X
        ldy #6
        cla
        sta (rX),y
        ; BBA9 LDA #$02 ; 왼쪽부터 걷기 시작
        lda #$02
        ; BBAB STA <<-3,X
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        sta (rP)
        ; BBAD BRA dancer_next
        bra dancer_next
dancer_next:
        ; BBD2 LEAX <$38,X ; 다음 사람
        tay
        clc
        lda z:rX
        adc #56
        sta z:rX
        bcc L558_
        inc z:rX+1
L558_:
        tya
        ; BBD5 DEC <tmp_50
        dec a:tmp_50
        ; BBD7 LBNE dancer_loop
        beq *+5
        jmp dancer_loop
        ; BBDB RTS
        rts

; ---- dancer_sway: 제자리를 중심으로 좌우로 오간다 (프레임당 3/8픽셀)
dancer_sway:
        ; BB52 LDA <<-3,X ; 방향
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
        ; BB54 BNE loc_BB6D
        beq *+5
        jmp loc_BB6D
        ; BB56 LDD #$0060 ; 오른쪽으로 $0060/256픽셀
        ldx #$60
        stx z:rB
        lda #$00
        ; BB59 ADDD <<-$0C,X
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
        clc
        lda z:rB
        ldy #1
        adc (rP),y
        sta z:rB
        txa
        dey
        adc (rP),y
        ; BB5B STD <<-$0C,X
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
        ; BB5D STA <$1C,X ; 위쪽 스프라이트도 함께
        ldy #28
        sta (rX),y
        ; BB60 LDB <<4,X ; 제자리 + 범위에
        ldy #4
        lda (rX),y
        sta z:rB
        ; BB62 ADDB <<2,X
        lda z:rB
        clc
        ldy #2
        adc (rX),y
        sta z:rB
        ; BB64 CMPB <<-$0C,X ; 닿았으면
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
        cmp (rP)
        ; BB66 BNE loc_BB81 ; 아직이면 그대로
        beq *+5
        jmp loc_BB81
        ; BB68 LDA #$02 ; 왼쪽으로 돌아선다
        lda #$02
        ; BB6A STA <<-3,X
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        sta (rP)
        ; BB6C RTS
        rts
loc_BB6D:
        ; BB6D LDD #$FFA0 ; 왼쪽으로 같은 속도
        ldx #$A0
        stx z:rB
        lda #$FF
        ; BB70 ADDD <<-$0C,X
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
        clc
        lda z:rB
        ldy #1
        adc (rP),y
        sta z:rB
        txa
        dey
        adc (rP),y
        ; BB72 STD <<-$0C,X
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
        ; BB74 STA <$1C,X ; 위쪽 스프라이트도 함께
        ldy #28
        sta (rX),y
        ; BB77 LDB <<2,X ; 제자리 - 범위에 닿으면
        ldy #2
        lda (rX),y
        sta z:rB
        ; BB79 SUBB <<4,X
        lda z:rB
        sec
        ldy #4
        sbc (rX),y
        sta z:rB
        ; BB7B CMPB <<-$0C,X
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
        cmp (rP)
        ; BB7D BNE loc_BB81
        bne loc_BB81
        ; BB7F CLR <<-3,X ; 오른쪽으로 돌아선다
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        cla
        sta (rP)
loc_BB81:
        ; BB81 RTS
        rts

; ---- dancer_circle_step: 정해진 프레임마다 각도를 1/16바퀴 돌리고 그 방향으로 움직인다
dancer_circle_step:
        ; BBAF LDB <<5,X ; 각도를 바꿀 때가 됐는가
        ldy #5
        lda (rX),y
        sta z:rB
        ; BBB1 BNE loc_BBCD
        bne loc_BBCD
        ; BBB3 INCB  ; 시계 방향이면 +1
        inc z:rB
        ; BBB4 TST <<7,X ; 도는 방향
        ldy #7
        lda (rX),y
        ; BBB6 BEQ loc_BBB9
        beq loc_BBB9
        ; BBB8 NEGB  ; 반시계 방향이면 -1
        lda z:rB
        eor #$FF
        inc a
        sta z:rB
loc_BBB9:
        ; BBB9 ADDB <<-3,X ; 새 각도 (0-15)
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
        clc
        adc (rP)
        sta z:rB
        ; BBBB ANDB #$0F
        lda z:rB
        and #$0F
        sta z:rB
        ; BBBD STB <<-3,X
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
        ; BBBF JSR set_circle_velocity ; 각도에 맞는 속도
        jsr set_circle_velocity
        ; BBC2 LDB #$04 ; 4번 항목 = 각도를 유지하는 시간 (길수록 큰 원)
        ldx #$04
        stx z:rB
        ; BBC4 LDY #level_tbl_room2 ; 방 2의 난이도 표
        ldx #<(level_tbl_room2)
        stx z:rY
        ldx #>(level_tbl_room2)
        stx z:rY+1
        ; BBC8 JSR level_param
        jsr far_s_level_param
        ; BBCB STB <<5,X ; 다음에 각도를 바꿀 시간
        lda z:rB
        ldy #5
        sta (rX),y
loc_BBCD:
        ; BBCD DEC <<5,X ; 남은 시간 감소
        ldy #5
        lda (rX),y
        dec a
        sta (rX),y
        ; BBCF JMP move_actor ; 속도만큼 이동
        jmp move_actor

; ---- dancer_at_home: 제자리에서 4픽셀 이내면 C = 1
dancer_at_home:
        ; BBDC LDA <<-$0C,X ; 제자리와의 가로 차이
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
        ; BBDE SUBA <<2,X
        sec
        ldy #2
        sbc (rX),y
        ; BBE0 ADDA #$04 ; -4..+4
        clc
        adc #$04
        ; BBE2 CMPA #$08
        cmp #$08
        ; BBE4 BHI loc_BBF2
        beq L559_
        bcs loc_BBF2
L559_:
        ; BBE6 LDB <<-$0A,X ; 세로 차이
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
        ; BBE8 SUBB <<3,X
        tax
        lda z:rB
        sec
        ldy #3
        sbc (rX),y
        sta z:rB
        sax
        ; BBEA ADDB #$04 ; -4..+4
        tax
        lda z:rB
        clc
        adc #$04
        sta z:rB
        sax
        ; BBEC CMPB #$08
        ldx z:rB
        cpx #$08
        ; BBEE BHI loc_BBF2
        beq L560_
        bcs loc_BBF2
L560_:
        ; BBF0 COMA  ; 제자리다
        eor #$FF
        sec
        ; BBF1 RTS
        rts
loc_BBF2:
        ; BBF2 CLRA  ; 제자리가 아니다
        cla
        clc
        ; BBF3 RTS
        rts

; ---- dancer_near_player: 주인공이 난이도에 따른 거리 안에 있으면 C = 1
dancer_near_player:
        ; BBF4 LDA <<-$0C,X ; 주인공과의 가로 차이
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
        ; BBF6 SUBA obj0_x
        sec
        sbc a:obj0_x
        ; BBF9 STA <want_dir_h
        sta a:want_dir_h
        ; BBFB LDB #$05 ; 5번 항목 = 알아차리는 거리
        ldx #$05
        stx z:rB
        ; BBFD LDY #level_tbl_room2 ; 방 2의 난이도 표
        ldx #<(level_tbl_room2)
        stx z:rY
        ldx #>(level_tbl_room2)
        stx z:rY+1
        ; BC01 JSR level_param
        jsr far_s_level_param
        ; BC04 STB <cost_a ; 거리 r
        ldx z:rB
        stx a:cost_a
        ; BC06 TFR B,A ; 거리의 두 배
        lda z:rB
        ; BC08 LSLA  ; 비교용 2r
        asl a
        ; BC09 STA <want_dir_v
        sta a:want_dir_v
        ; BC0B ADDB <want_dir_h ; -r..+r 안인가
        tax
        lda z:rB
        clc
        adc a:want_dir_h
        sta z:rB
        sax
        ; BC0D CMPB <want_dir_v
        ldx z:rB
        cpx a:want_dir_v
        ; BC0F BHI loc_BC1E
        beq L561_
        bcs loc_BC1E
L561_:
        ; BC11 LDB <<-$0A,X ; 세로 차이도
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
        ; BC13 SUBB obj0_y
        tax
        lda z:rB
        sec
        sbc a:obj0_y
        sta z:rB
        sax
        ; BC16 ADDB <cost_a ; 같은 방법으로
        tax
        lda z:rB
        clc
        adc a:cost_a
        sta z:rB
        sax
        ; BC18 CMPB <want_dir_v
        ldx z:rB
        cpx a:want_dir_v
        ; BC1A BHI loc_BC1E ; 세로로 멀다
        beq L562_
        bcs loc_BC1E
L562_:
        ; BC1C COMA  ; 가깝다
        eor #$FF
        sec
        ; BC1D RTS
        rts
loc_BC1E:
        ; BC1E CLRA  ; 멀다
        cla
        clc
        ; BC1F RTS
        rts

; ---- set_circle_velocity: 16방향 각도(B)를 속도(+$0E, +$10)로 바꾼다
; 4분의 1바퀴의 사인 표를 부호와 순서를 바꿔 네 번 쓴다. 최대 $80/256 = 프레임당 0.5픽셀.
set_circle_velocity:
        ; BC20 TFR B,A ; 사분면 안의 위치 0-3
        lda z:rB
        ; BC22 ANDA #$03 ; 0-3
        and #$03
        ; BC24 LSLA
        asl a
        ; BC25 LDU #quarter_sine ; (작은 성분, 큰 성분) 표
        ldx #<(quarter_sine)
        stx z:rU
        ldx #>(quarter_sine)
        stx z:rU+1
        ; BC28 LEAU A,U
        clx
        tay
        bpl L563_
        dex
L563_:
        clc
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        ; BC2A CLRA  ; 속도의 상위 바이트는 0
        cla
        ; BC2B LSRB  ; 사분면 번호
        lsr z:rB
        ; BC2C LSRB
        lsr z:rB
        ; BC2D BEQ loc_BC4B ; 0: 위에서 오른쪽으로
        beq loc_BC4B
        ; BC2F CMPB #$01 ; 1: 오른쪽에서 아래로
        ldx z:rB
        cpx #$01
        ; BC31 BEQ loc_BC54
        bne *+5
        jmp loc_BC54
        ; BC33 CMPB #$02 ; 2: 아래에서 왼쪽으로
        ldx z:rB
        cpx #$02
        ; BC35 BNE loc_BC62
        beq *+5
        jmp loc_BC62
        ; BC37 LDB ,U ; X 속도 = -표[0]
        tax
        lda (rU)
        sta z:rB
        sax
        ; BC39 COMA  ; 두 바이트 부호 바꾸기
        eor #$FF
        ; BC3A COMB
        tax
        lda z:rB
        eor #$FF
        sta z:rB
        sax
        ; BC3B ADDD #$0001
        tax
        clc
        lda z:rB
        adc #$01
        sta z:rB
        txa
        adc #$00
        ; BC3E STD <<-2,X ; X 속도 기록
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
        ; BC40 CLRA
        cla
        ; BC41 LDB <<1,U ; Y 속도 = -표[1]
        tax
        ldy #1
        lda (rU),y
        sta z:rB
        sax
        ; BC43 COMA  ; 부호 바꾸기
        eor #$FF
        ; BC44 COMB
        tax
        lda z:rB
        eor #$FF
        sta z:rB
        sax
        ; BC45 ADDD #$0001
        tax
        clc
        lda z:rB
        adc #$01
        sta z:rB
        txa
        adc #$00
        ; BC48 STD ,X ; Y 속도 기록
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        ; BC4A RTS
        rts
loc_BC4B:
        ; BC4B LDB ,U ; X 속도 = 표[0]
        tax
        lda (rU)
        sta z:rB
        sax
        ; BC4D STD <<-2,X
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
        ; BC4F LDB <<1,U ; Y 속도 = 표[1]
        tax
        ldy #1
        lda (rU),y
        sta z:rB
        sax
        ; BC51 STD ,X
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        ; BC53 RTS
        rts
loc_BC54:
        ; BC54 LDB <<1,U ; X 속도 = 표[1]
        tax
        ldy #1
        lda (rU),y
        sta z:rB
        sax
        ; BC56 STD <<-2,X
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
        ; BC58 LDB ,U ; Y 속도 = -표[0]
        tax
        lda (rU)
        sta z:rB
        sax
        ; BC5A COMA  ; 부호 바꾸기
        eor #$FF
        ; BC5B COMB
        tax
        lda z:rB
        eor #$FF
        sta z:rB
        sax
        ; BC5C ADDD #$0001
        tax
        clc
        lda z:rB
        adc #$01
        sta z:rB
        txa
        adc #$00
        ; BC5F STD ,X
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        ; BC61 RTS
        rts
loc_BC62:
        ; BC62 LDB ,U ; 사분면 3: Y 속도 = 표[0]
        tax
        lda (rU)
        sta z:rB
        sax
        ; BC64 STD ,X
        sta (rX)
        tax
        lda z:rB
        ldy #1
        sta (rX),y
        sax
        ; BC66 LDB <<1,U ; X 속도 = -표[1]
        tax
        ldy #1
        lda (rU),y
        sta z:rB
        sax
        ; BC68 COMA  ; 부호 바꾸기
        eor #$FF
        ; BC69 COMB
        tax
        lda z:rB
        eor #$FF
        sta z:rB
        sax
        ; BC6A ADDD #$0001
        tax
        clc
        lda z:rB
        adc #$01
        sta z:rB
        txa
        adc #$00
        ; BC6D STD <<-2,X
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
        ; BC6F RTS
        rts
