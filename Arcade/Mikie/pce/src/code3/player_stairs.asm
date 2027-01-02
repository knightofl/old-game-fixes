; CODE3: 아케이드 코드 80B4 - 84C4 를 옮긴 것(원본: src/main/player_stairs.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- r1_mid_floor: 방 1 구간 0, 가운데 층 (y $5C / $52). 왼쪽 끝에서 아래로 가면 계단 쪽 길이다
; 위쪽 줄은 x $18-$EA, 아래쪽 줄은 x $68-$EA이다. 위쪽 줄의 x $1F-$67에서는 아래로 갈 수 없다.
r1_mid_floor:
        ; 80B4 LDU #r1_mid_limits ; 이 층의 한계
        ldx #<(r1_mid_limits)
        stx z:rU
        ldx #>(r1_mid_limits)
        stx z:rU+1
        ; 80B7 CMPB #$08 ; 아래
        ldx z:rB
        cpx #$08
        ; 80B9 BEQ loc_80FA
        bne *+5
        jmp loc_80FA
        ; 80BB CMPB #$01 ; 왼쪽
        ldx z:rB
        cpx #$01
        ; 80BD BEQ loc_80D0
        beq loc_80D0
        ; 80BF CMPB #$02 ; 오른쪽
        ldx z:rB
        cpx #$02
        ; 80C1 BEQ loc_80C8
        beq loc_80C8
        ; 80C3 CMPB #$04 ; 위
        ldx z:rB
        cpx #$04
        ; 80C5 BEQ loc_810F
        bne *+5
        jmp loc_810F
        ; 80C7 RTS
        rts
loc_80C8:
        ; 80C8 JSR snap_to_lane ; 줄 위에 있는가
        jsr snap_to_lane
        ; 80CB BCS loc_80F9 ; 두 줄 사이라면 옆으로 못 간다
        bcc *+5
        jmp loc_80F9
        ; 80CD JMP walk_right_edge ; 오른쪽 끝($EA)까지 이동
        jmp walk_right_edge
loc_80D0:
        ; 80D0 JSR snap_to_lane ; 줄 위에 있는가
        jsr snap_to_lane
        ; 80D3 BCS loc_80F9 ; 두 줄 사이라면 옆으로 못 간다
        bcc *+5
        jmp loc_80F9
        ; 80D5 PSHS U ; 한계 포인터를 지킨다
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; 80D7 JSR velocity_left ; 왼쪽 속도
        jsr far_s_velocity_left
        ; 80DA JSR move_actor ; 두 스프라이트를 함께 움직인다
        jsr move_actor
        ; 80DD PULS U ; 한계 포인터를 되찾는다
        plx
        stx z:rU+1
        plx
        stx z:rU
        ; 80DF LDA <<-$0C,X ; A = x, B = y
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
        ; 80E1 LDB <<-$0A,X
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
        ; 80E3 CMPB ,U ; 위쪽 줄인가
        tax
        lda z:rB
        cmp (rU)
        sax
        ; 80E5 BEQ loc_80F1 ; 위쪽 줄이면 화면 끝만 본다
        beq loc_80F1
        ; 80E7 CMPA <<3,U ; 아래쪽 줄은 계단 구멍의 오른쪽 끝에서
        ldy #3
        cmp (rU),y
        ; 80E9 BHI loc_80F9 ; 아직 여유가 있다
        beq L261_
        bcs loc_80F9
L261_:
        ; 80EB LDA <<3,U ; 구멍 바로 옆에
        ldy #3
        lda (rU),y
        ; 80ED INCA
        inc a
        ; 80EE STA <<-$0C,X ; 멈춘다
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
        ; 80F0 RTS
        rts
loc_80F1:
        ; 80F1 CMPA #$18 ; 위쪽 줄은 화면 왼쪽 끝 $18까지
        cmp #$18
        ; 80F3 BCC loc_80F9
        bcs loc_80F9
        ; 80F5 LDA #$18 ; 넘으면 $18로
        lda #$18
        ; 80F7 STA <<-$0C,X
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
loc_80F9:
        ; 80F9 RTS
        rts
loc_80FA:
        ; 80FA LDA <<-$0C,X ; 아래로 갈 때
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
        ; 80FC CMPA #$1E ; 왼쪽 끝의 계단 입구(x <= $1E)인가
        cmp #$1E
        ; 80FE BHI loc_8107
        beq L262_
        bcs loc_8107
L262_:
        ; 8100 INC <<-$0E,X ; 구간 1로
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
        ; 8102 LDA #$1E ; 세로 길의 한가운데에 맞춘다
        lda #$1E
        ; 8104 STA <<-$0C,X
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
loc_8106:
        ; 8106 RTS
        rts
loc_8107:
        ; 8107 JSR check_lane_down ; 이 자리에서 아래로 갈 수 있는가
        jsr check_lane_down
        ; 810A BCS loc_8106 ; 막혔다
        bcs loc_8106
        ; 810C JMP walk_down_to_lane ; 아래쪽 줄까지 내려간다
        jmp walk_down_to_lane
loc_810F:
        ; 810F JSR check_lane_up ; 위로 갈 수 있는가
        jsr check_lane_up
        ; 8112 BCS loc_8106 ; 막혔다
        bcs loc_8106
        ; 8114 JMP walk_up_to_lane ; 위쪽 줄까지 올라간다
        jmp walk_up_to_lane

; ---- r1_stair_top: 방 1 구간 1, 가운데 층과 계단을 잇는 짧은 세로 길 (x $1E, y $55-$5C)
r1_stair_top:
        ; 8117 CMPB #$01 ; 왼쪽
        ldx z:rB
        cpx #$01
        ; 8119 BEQ loc_8128
        beq loc_8128
        ; 811B CMPB #$02 ; 오른쪽
        ldx z:rB
        cpx #$02
        ; 811D BEQ loc_8155
        bne *+5
        jmp loc_8155
        ; 811F CMPB #$04 ; 위
        ldx z:rB
        cpx #$04
        ; 8121 BEQ r1_stair_top_up
        beq r1_stair_top_up
        ; 8123 CMPB #$08 ; 아래
        ldx z:rB
        cpx #$08
        ; 8125 BEQ loc_8145
        beq loc_8145
        ; 8127 RTS
        rts
loc_8128:
        ; 8128 BSR r1_stair_top_up ; 왼쪽도 위로 가는 것과 같다
        jsr r1_stair_top_up
        ; 812A LDA <<-$0A,X ; 지금 높이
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
        ; 812C CMPA #$5A ; 위쪽 끝 가까이 왔으면
        cmp #$5A
        ; 812E BCS loc_8136 ; 아직이면 그대로
        bcc loc_8136
        ; 8130 DEC <<-$0E,X ; 구간 0(가운데 층)으로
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
        dec a
        sta (rP)
        ; 8132 LDA #$5C ; 위쪽 줄에 맞춘다
        lda #$5C
        ; 8134 STA <<-$0A,X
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
loc_8136:
        ; 8136 RTS
        rts

; ---- r1_stair_top_up: 위로 움직이되 y $5C를 넘지 않는다
r1_stair_top_up:
        ; 8137 JSR step_up ; 위로 이동
        jsr step_up
        ; 813A LDA <<-$0A,X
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
        ; 813C CMPA #$5C ; 한계 안이면
        cmp #$5C
        ; 813E BLS loc_8136 ; 끝
        bcc loc_8136
        beq loc_8136
        ; 8140 LDA #$5C ; 넘으면 $5C로
        lda #$5C
        ; 8142 STA <<-$0A,X ; 한계에 맞춘다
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
        ; 8144 RTS
        rts
loc_8145:
        ; 8145 JSR step_down ; 아래로 이동
        jsr step_down
        ; 8148 LDA <<-$0A,X ; 지금 높이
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
        ; 814A CMPA #$55 ; 계단에 닿지 않았으면
        cmp #$55
        ; 814C BCC loc_8136 ; 끝
        bcs loc_8136
        ; 814E LDA #$55 ; 계단의 맨 윗단에 맞추고
        lda #$55
        ; 8150 STA <<-$0A,X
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
        ; 8152 INC <<-$0E,X ; 구간 2(계단)로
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
        ; 8154 RTS
        rts
loc_8155:
        ; 8155 LDA <<-$0A,X ; 오른쪽을 누르면 가까운 쪽 끝으로 나간다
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
        ; 8157 CMPA #$5A ; 위쪽 끝 가까이면
        cmp #$5A
        ; 8159 BCS loc_8161 ; 아니면 아래쪽 끝을 본다
        bcc loc_8161
        ; 815B DEC <<-$0E,X ; 구간 0(가운데 층)으로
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
        dec a
        sta (rP)
        ; 815D LDA #$5C ; 위쪽 줄에 맞춘다
        lda #$5C
        ; 815F BRA loc_8169
        bra loc_8169
loc_8161:
        ; 8161 CMPA #$57 ; 계단 가까이면
        cmp #$57
        ; 8163 BHI loc_816B
        beq L263_
        bcs loc_816B
L263_:
        ; 8165 INC <<-$0E,X ; 구간 2(계단)로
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
        ; 8167 LDA #$55 ; 계단의 맨 윗단에 맞춘다
        lda #$55
loc_8169:
        ; 8169 STA <<-$0A,X ; 정한 높이에 맞춘다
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
loc_816B:
        ; 816B RTS
        rts

; ---- r1_stairs_upper: 방 1 구간 2, 위쪽 계단. (x $1E, y $55)와 ($48, $2B) 사이의 비스듬한 길
r1_stairs_upper:
        ; 816C CMPB #$01 ; 왼쪽 = 올라가기
        ldx z:rB
        cpx #$01
        ; 816E BEQ loc_817D
        beq loc_817D
        ; 8170 CMPB #$02 ; 오른쪽 = 내려가기
        ldx z:rB
        cpx #$02
        ; 8172 BEQ loc_818F
        beq loc_818F
        ; 8174 CMPB #$04 ; 위 = 올라가기
        ldx z:rB
        cpx #$04
        ; 8176 BEQ loc_81A1
        beq loc_817D
        ; 8178 CMPB #$08 ; 아래 = 내려가기
        ldx z:rB
        cpx #$08
        ; 817A BEQ loc_81A3
        beq loc_818F
        ; 817C RTS
        rts
loc_817D:
        ; 817D BSR move_up_left ; 왼쪽 위로
        jsr move_up_left
        ; 817F LDA <<-$0C,X ; 지금 x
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
        ; 8181 CMPA #$1E ; 맨 윗단에 닿았는가
        cmp #$1E
        ; 8183 BCC loc_818E ; 아직 계단 위
        bcs loc_818E
        ; 8185 LDD #$1E55 ; 맨 윗단의 좌표
        ldx #$55
        stx z:rB
        lda #$1E
        ; 8188 STA <<-$0C,X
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
        ; 818A STB <<-$0A,X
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
        ; 818C DEC <<-$0E,X ; 구간 1(세로 길)로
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
        dec a
        sta (rP)
loc_818E:
        ; 818E RTS
        rts
loc_818F:
        ; 818F BSR move_down_right ; 오른쪽 아래로
        jsr move_down_right
        ; 8191 LDA <<-$0C,X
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
        ; 8193 CMPA #$48 ; 층계참에 닿았는가
        cmp #$48
        ; 8195 BLS loc_818E ; 아직 계단 위
        bcc loc_818E
        beq loc_818E
        ; 8197 INC <<-$0E,X ; 구간 3(층계참)으로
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
        ; 8199 LDD #$482B ; 층계참 왼쪽 끝의 좌표
        ldx #$2B
        stx z:rB
        lda #$48
        ; 819C STA <<-$0C,X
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
        ; 819E STB <<-$0A,X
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
        ; 81A0 RTS
        rts

; ---- move_up_left: 왼쪽 위로 비스듬히 한 프레임 움직인다 (축마다 0.75픽셀 x 배율)
move_up_left:
        ; 81A5 JSR slope_speed ; 한 축의 속도
        jsr slope_speed
        ; 81A8 STD ,X ; 위로는 양수
        sta (rX)
        tax
        lda z:rB
        ldy #1
        sta (rX),y
        sax
        ; 81AA COMA  ; 부호를 뒤집은 값이
        eor #$FF
        ; 81AB COMB
        tax
        lda z:rB
        eor #$FF
        sta z:rB
        sax
        ; 81AC ADDD #$0001
        tax
        clc
        lda z:rB
        adc #$01
        sta z:rB
        txa
        adc #$00
        ; 81AF STD <<-2,X ; 왼쪽으로는 음수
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
        ; 81B1 JMP move_actor ; 두 스프라이트를 움직인다
        jmp move_actor

; ---- move_down_right: 오른쪽 아래로 비스듬히 한 프레임 움직인다
move_down_right:
        ; 81B4 JSR slope_speed ; 한 축의 속도
        jsr slope_speed
        ; 81B7 STD <<-2,X ; 오른쪽으로는 양수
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
        ; 81B9 COMA  ; 부호를 뒤집은 값이
        eor #$FF
        ; 81BA COMB
        tax
        lda z:rB
        eor #$FF
        sta z:rB
        sax
        ; 81BB ADDD #$0001
        tax
        clc
        lda z:rB
        adc #$01
        sta z:rB
        txa
        adc #$00
        ; 81BE STD ,X ; 아래로는 음수
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        ; 81C0 JMP move_actor ; 두 스프라이트를 움직인다
        jmp move_actor

; ---- r1_landing: 방 1 구간 3, 층계참 (y $2B, x $48-$5C)
r1_landing:
        ; 81C3 CMPB #$01 ; 왼쪽
        ldx z:rB
        cpx #$01
        ; 81C5 BEQ loc_81D4
        beq loc_81D4
        ; 81C7 CMPB #$02 ; 오른쪽
        ldx z:rB
        cpx #$02
        ; 81C9 BEQ loc_81E7
        beq loc_81E7
        ; 81CB CMPB #$04 ; 위 = 위쪽 계단이 있는 왼쪽으로
        ldx z:rB
        cpx #$04
        ; 81CD BEQ loc_81FA
        beq loc_81D4
        ; 81CF CMPB #$08 ; 아래 = 아래쪽 계단이 있는 오른쪽으로
        ldx z:rB
        cpx #$08
        ; 81D1 BEQ loc_81FC
        beq loc_81E7
        ; 81D3 RTS
        rts
loc_81D4:
        ; 81D4 JSR velocity_left ; 왼쪽 속도
        jsr far_s_velocity_left
        ; 81D7 JSR move_actor ; 이동
        jsr move_actor
        ; 81DA LDA <<-$0C,X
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
        ; 81DC CMPA #$48 ; 위쪽 계단에 닿았는가
        cmp #$48
        ; 81DE BCC loc_81E6 ; 아직 층계참 위
        bcs loc_81E6
        ; 81E0 LDA #$48 ; 층계참 왼쪽 끝에 맞추고
        lda #$48
        ; 81E2 STA <<-$0C,X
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
        ; 81E4 DEC <<-$0E,X ; 구간 2(위쪽 계단)로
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
        dec a
        sta (rP)
loc_81E6:
        ; 81E6 RTS
        rts
loc_81E7:
        ; 81E7 JSR velocity_right ; 오른쪽 속도
        jsr far_s_velocity_right
        ; 81EA JSR move_actor ; 이동
        jsr move_actor
        ; 81ED LDA <<-$0C,X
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
        ; 81EF CMPA #$5C ; 아래쪽 계단에 닿았는가
        cmp #$5C
        ; 81F1 BLS loc_81E6 ; 아직 층계참 위
        bcc loc_81E6
        beq loc_81E6
        ; 81F3 LDA #$5C ; 층계참 오른쪽 끝에 맞추고
        lda #$5C
        ; 81F5 STA <<-$0C,X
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
        ; 81F7 INC <<-$0E,X ; 구간 4(아래쪽 계단)로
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
        ; 81F9 RTS
        rts

; ---- r1_stairs_lower: 방 1 구간 4, 아래쪽 계단. ($5C, $2B)에서 아래층 ($77, $10)까지
r1_stairs_lower:
        ; 81FE CMPB #$01 ; 왼쪽 = 올라가기
        ldx z:rB
        cpx #$01
        ; 8200 BEQ loc_820F
        beq loc_820F
        ; 8202 CMPB #$02 ; 오른쪽 = 내려가기
        ldx z:rB
        cpx #$02
        ; 8204 BEQ loc_8221
        beq loc_8221
        ; 8206 CMPB #$04 ; 위 = 올라가기
        ldx z:rB
        cpx #$04
        ; 8208 BEQ loc_8236
        beq loc_820F
        ; 820A CMPB #$08 ; 아래 = 내려가기
        ldx z:rB
        cpx #$08
        ; 820C BEQ loc_8234
        beq loc_8221
loc_820E:
        ; 820E RTS
        rts
loc_820F:
        ; 820F BSR move_up_left ; 왼쪽 위로
        jsr move_up_left
        ; 8211 LDA <<-$0C,X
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
        ; 8213 CMPA #$5C ; 층계참에 닿았는가
        cmp #$5C
        ; 8215 BCC loc_820E ; 아직 계단 위
        bcs loc_820E
        ; 8217 DEC <<-$0E,X ; 구간 3(층계참)으로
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
        dec a
        sta (rP)
        ; 8219 LDD #$5C2B ; 층계참 오른쪽 끝의 좌표
        ldx #$2B
        stx z:rB
        lda #$5C
        ; 821C STA <<-$0C,X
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
        ; 821E STB <<-$0A,X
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
        ; 8220 RTS
        rts
loc_8221:
        ; 8221 JSR move_down_right ; 오른쪽 아래로
        jsr move_down_right
        ; 8224 LDA <<-$0C,X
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
        ; 8226 CMPA #$75 ; 아래층에 닿았는가
        cmp #$75
        ; 8228 BLS loc_820E ; 아직 계단 위
        bcc loc_820E
        beq loc_820E
        ; 822A INC <<-$0E,X ; 구간 5(아래층)로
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
        ; 822C LDD #$7710 ; 아래층에서 시작하는 좌표
        ldx #$10
        stx z:rB
        lda #$77
        ; 822F STA <<-$0C,X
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
        ; 8231 STB <<-$0A,X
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
        ; 8233 RTS
        rts

; ---- r1_bottom_floor: 방 1 구간 5, 아래층 (y $12 / $0A)
; 위쪽 줄은 x $30-$74가 계단으로 끊겨 있다. 오른쪽에서 왼쪽으로 가다 끊긴 곳에 닿으면 계단으로 올라선다.
r1_bottom_floor:
        ; 8238 LDU #r1_bottom_limits ; 이 층의 한계
        ldx #<(r1_bottom_limits)
        stx z:rU
        ldx #>(r1_bottom_limits)
        stx z:rU+1
        ; 823B CMPB #$01 ; 왼쪽
        ldx z:rB
        cpx #$01
        ; 823D BEQ loc_824C
        beq loc_824C
        ; 823F CMPB #$02 ; 오른쪽
        ldx z:rB
        cpx #$02
        ; 8241 BEQ loc_827B
        bne *+5
        jmp loc_827B
        ; 8243 CMPB #$04 ; 위
        ldx z:rB
        cpx #$04
        ; 8245 BEQ loc_82A8
        bne *+5
        jmp loc_82A8
        ; 8247 CMPB #$08 ; 아래
        ldx z:rB
        cpx #$08
        ; 8249 BEQ loc_82B0
        bne *+5
        jmp loc_82B0
        ; 824B RTS
        rts
loc_824C:
        ; 824C JSR snap_to_lane ; 줄 위에 있는가
        jsr snap_to_lane
        ; 824F BCS loc_827A ; 두 줄 사이라면 옆으로 못 간다
        bcc *+5
        jmp loc_827A
        ; 8251 PSHS U
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; 8253 JSR velocity_left ; 왼쪽 속도
        jsr far_s_velocity_left
        ; 8256 JSR move_actor ; 이동
        jsr move_actor
        ; 8259 PULS U
        plx
        stx z:rU+1
        plx
        stx z:rU
        ; 825B LDA <<-$0C,X ; A = x, B = y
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
        ; 825D LDB <<-$0A,X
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
        ; 825F CMPB ,U ; 위쪽 줄에서만 계단에 닿는다
        tax
        lda z:rB
        cmp (rU)
        sax
        ; 8261 BNE loc_8272 ; 아래쪽 줄은 화면 끝만 본다
        bne loc_8272
        ; 8263 CMPA #$70 ; 계단 바로 오른쪽(x $70-$75)인가
        cmp #$70
        ; 8265 BCS loc_8272
        bcc loc_8272
        ; 8267 CMPA #$75 ; 아직 닿지 않았으면
        cmp #$75
        ; 8269 BHI loc_827A ; 그대로
        beq L264_
        bcs loc_827A
L264_:
        ; 826B LDA #$75 ; 계단의 맨 아랫단에 맞추고
        lda #$75
        ; 826D STA <<-$0C,X ; x를 $75로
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
        ; 826F DEC <<-$0E,X ; 구간 4(아래쪽 계단)로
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
        dec a
        sta (rP)
        ; 8271 RTS
        rts
loc_8272:
        ; 8272 CMPA #$18 ; 왼쪽 끝 $18까지
        cmp #$18
        ; 8274 BCC loc_827A
        bcs loc_827A
        ; 8276 LDA #$18 ; 넘으면 $18로
        lda #$18
        ; 8278 STA <<-$0C,X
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
loc_827A:
        ; 827A RTS
        rts
loc_827B:
        ; 827B JSR snap_to_lane ; 줄 위에 있는가
        jsr snap_to_lane
        ; 827E BCS loc_827A ; 두 줄 사이라면 옆으로 못 간다
        bcs loc_827A
        ; 8280 PSHS U
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; 8282 JSR velocity_right ; 오른쪽 속도
        jsr far_s_velocity_right
        ; 8285 JSR move_actor ; 이동
        jsr move_actor
        ; 8288 PULS U
        plx
        stx z:rU+1
        plx
        stx z:rU
        ; 828A LDA <<-$0C,X ; A = x, B = y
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
        ; 828C LDB <<-$0A,X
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
        ; 828E CMPB ,U ; 위쪽 줄에서만
        tax
        lda z:rB
        cmp (rU)
        sax
        ; 8290 BNE loc_829F ; 아래쪽 줄은 화면 끝만 본다
        bne loc_829F
        ; 8292 CMPA #$30 ; 계단의 왼쪽 옆면에 닿았는가
        cmp #$30
        ; 8294 BCS loc_827A ; 아직 아니다
        bcc loc_827A
        ; 8296 CMPA #$75 ; 계단보다 오른쪽이면
        cmp #$75
        ; 8298 BCC loc_829F ; 상관없다
        bcs loc_829F
        ; 829A LDA #$2F ; 계단 옆면에서 멈춘다
        lda #$2F
        ; 829C STA <<-$0C,X ; x를 $2F로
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
        ; 829E RTS
        rts
loc_829F:
        ; 829F CMPA #$EA ; 오른쪽 끝 $EA까지
        cmp #$EA
        ; 82A1 BLS loc_827A
        bcc loc_827A
        beq loc_827A
        ; 82A3 LDA #$EA ; 넘으면 $EA로
        lda #$EA
        ; 82A5 STA <<-$0C,X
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
        ; 82A7 RTS
        rts
loc_82A8:
        ; 82A8 JSR check_lane_up ; 위로 갈 수 있는가
        jsr check_lane_up
        ; 82AB BCS loc_827A ; 막혔다
        bcc *+5
        jmp loc_827A
        ; 82AD JMP walk_up_to_lane ; 위쪽 줄까지 올라간다
        jmp walk_up_to_lane
loc_82B0:
        ; 82B0 JSR check_lane_down ; 아래로 갈 수 있는가
        jsr check_lane_down
        ; 82B3 BCS loc_827A ; 막혔다
        bcc *+5
        jmp loc_827A
        ; 82B5 JMP walk_down_to_lane ; 아래쪽 줄까지 내려간다
        jmp walk_down_to_lane

; ---- r1_top_floor: 방 1 구간 6, 위층 (y $A4 / $9A). 계단과 이어지지 않는다
r1_top_floor:
        ; 82B8 LDU #r1_top_limits ; 이 층의 한계
        ldx #<(r1_top_limits)
        stx z:rU
        ldx #>(r1_top_limits)
        stx z:rU+1
        ; 82BB CMPB #$01 ; 왼쪽
        ldx z:rB
        cpx #$01
        ; 82BD BEQ loc_82CC
        beq loc_82CC
        ; 82BF CMPB #$02 ; 오른쪽
        ldx z:rB
        cpx #$02
        ; 82C1 BEQ loc_82D4
        beq loc_82D4
        ; 82C3 CMPB #$04 ; 위
        ldx z:rB
        cpx #$04
        ; 82C5 BEQ loc_82DC
        beq loc_82DC
        ; 82C7 CMPB #$08 ; 아래
        ldx z:rB
        cpx #$08
        ; 82C9 BEQ loc_82E4
        beq loc_82E4
loc_82CB:
        ; 82CB RTS
        rts
loc_82CC:
        ; 82CC JSR snap_to_lane ; 줄 위에 있는가
        jsr snap_to_lane
        ; 82CF BCS loc_82CB
        bcs loc_82CB
        ; 82D1 JMP walk_left_to_edge ; 왼쪽 끝 $18까지 이동
        bra walk_left_to_edge
loc_82D4:
        ; 82D4 JSR snap_to_lane ; 줄 위에 있는가
        jsr snap_to_lane
        ; 82D7 BCS loc_82CB
        bcs loc_82CB
        ; 82D9 JMP walk_right_edge ; 오른쪽 끝 $EA까지 이동
        jmp walk_right_edge
loc_82DC:
        ; 82DC JSR check_lane_up ; 위로 갈 수 있는가
        jsr check_lane_up
        ; 82DF BCS loc_82CB
        bcs loc_82CB
        ; 82E1 JMP walk_up_to_lane ; 위쪽 줄까지 올라간다
        jmp walk_up_to_lane
loc_82E4:
        ; 82E4 JSR check_lane_down ; 아래로 갈 수 있는가
        jsr check_lane_down
        ; 82E7 BCS loc_82CB
        bcs loc_82CB
        ; 82E9 JMP walk_down_to_lane ; 아래쪽 줄까지 내려간다
        jmp walk_down_to_lane

; ---- r3_top_floor: 방 3 구간 0, 위층 (y $A4 / $9A). 오른쪽 끝에서 아래로 가면 계단 쪽 길이다
; 위쪽 줄은 x $18-$EA, 아래쪽 줄은 x $18-$97이다. 위쪽 줄의 x $98-$E0에서는 아래로 갈 수 없다.
r3_top_floor:
        ; 836E LDU #r3_top_limits ; 이 층의 한계
        ldx #<(r3_top_limits)
        stx z:rU
        ldx #>(r3_top_limits)
        stx z:rU+1
        ; 8371 CMPB #$08 ; 아래
        ldx z:rB
        cpx #$08
        ; 8373 LBEQ loc_8402
        bne *+5
        jmp loc_8402
        ; 8377 CMPB #$01 ; 왼쪽
        ldx z:rB
        cpx #$01
        ; 8379 BEQ loc_8386
        beq loc_8386
        ; 837B CMPB #$02 ; 오른쪽
        ldx z:rB
        cpx #$02
        ; 837D BEQ loc_839B
        beq loc_839B
        ; 837F CMPB #$04 ; 위
        ldx z:rB
        cpx #$04
        ; 8381 LBEQ loc_8420
        bne *+5
        jmp loc_8420
        ; 8385 RTS
        rts
loc_8386:
        ; 8386 BSR snap_to_lane ; 줄 위에 있는가
        jsr snap_to_lane
        ; 8388 BCS loc_839A ; 두 줄 사이라면 옆으로 못 간다
        bcs loc_839A

; 왼쪽으로 움직이되 화면 왼쪽 끝 x $18에서 멈춘다. 다른 구간에서도 뛰어들어 쓴다.
walk_left_to_edge:
        ; 838A JSR velocity_left ; 왼쪽 속도
        jsr far_s_velocity_left
        ; 838D JSR move_actor ; 이동
        jsr move_actor
        ; 8390 LDA <<-$0C,X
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
        ; 8392 CMPA #$18 ; 왼쪽 끝
        cmp #$18
        ; 8394 BCC loc_839A
        bcs loc_839A
        ; 8396 LDA #$18 ; 넘으면 $18로
        lda #$18
        ; 8398 STA <<-$0C,X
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
loc_839A:
        ; 839A RTS
        rts
loc_839B:
        ; 839B BSR snap_to_lane ; 줄 위에 있는가
        jsr snap_to_lane
        ; 839D BCS loc_839A ; 두 줄 사이라면 옆으로 못 간다
        bcs loc_839A
        ; 839F PSHS U
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; 83A1 JSR velocity_right ; 오른쪽 속도
        jsr far_s_velocity_right
        ; 83A4 JSR move_actor ; 이동
        jsr move_actor
        ; 83A7 PULS U
        plx
        stx z:rU+1
        plx
        stx z:rU
        ; 83A9 LDA <<-$0C,X ; A = x, B = y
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
        ; 83AB LDB <<-$0A,X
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
        ; 83AD CMPB ,U ; 위쪽 줄인가
        tax
        lda z:rB
        cmp (rU)
        sax
        ; 83AF BEQ loc_83BB
        beq loc_83BB
        ; 83B1 CMPA <<2,U ; 아래쪽 줄은 계단 구멍의 왼쪽 끝까지
        ldy #2
        cmp (rU),y
        ; 83B3 BCS loc_839A
        bcc loc_839A
        ; 83B5 LDA <<2,U ; 구멍 바로 옆에
        ldy #2
        lda (rU),y
        ; 83B7 DECA
        dec a
        ; 83B8 STA <<-$0C,X ; 멈춘다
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
        ; 83BA RTS
        rts
loc_83BB:
        ; 83BB CMPA #$EA ; 위쪽 줄은 오른쪽 끝 $EA까지
        cmp #$EA
        ; 83BD BLS loc_839A
        bcc loc_839A
        beq loc_839A
        ; 83BF LDA #$EA ; 넘으면 $EA로
        lda #$EA
        ; 83C1 STA <<-$0C,X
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
        ; 83C3 RTS
        rts
loc_8402:
        ; 8402 LDA <<-$0C,X ; 방 3 위층에서 아래로 갈 때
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
        ; 8404 CMPA #$E1 ; 오른쪽 끝의 계단 입구(x >= $E1)인가
        cmp #$E1
        ; 8406 BCS loc_840F
        bcc loc_840F
        ; 8408 LDA #$E1 ; 세로 길에 맞추고
        lda #$E1
        ; 840A STA <<-$0C,X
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
        ; 840C INC <<-$0E,X ; 구간 1로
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
loc_840E:
        ; 840E RTS
        rts
loc_840F:
        ; 840F BSR check_lane_down ; 이 자리에서 아래로 갈 수 있는가
        jsr check_lane_down
        ; 8411 BCS loc_840E ; 막혔다
        bcs loc_840E

; 아래로 움직이되 아래쪽 줄(+1,U)에서 멈춘다. 여러 층에서 함께 쓴다.
walk_down_to_lane:
        ; 8413 BSR step_down ; 아래로 이동
        jsr step_down
        ; 8415 LDA <<-$0A,X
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
        ; 8417 CMPA <<1,U ; 아래쪽 줄을
        ldy #1
        cmp (rU),y
        ; 8419 BCC loc_841F ; 아직 줄 위쪽이면 그대로
        bcs loc_841F
        ; 841B LDA <<1,U ; 넘으면 줄에 맞춘다
        ldy #1
        lda (rU),y
        ; 841D STA <<-$0A,X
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
loc_841F:
        ; 841F RTS
        rts
loc_8420:
        ; 8420 BSR check_lane_up ; 위로 갈 수 있는가
        jsr check_lane_up
        ; 8422 BCS loc_840E ; 막혔다
        bcs loc_840E

; 위로 움직이되 위쪽 줄(+0,U)에서 멈춘다. 여러 층에서 함께 쓴다.
walk_up_to_lane:
        ; 8424 BSR step_up ; 위로 이동
        jsr step_up
        ; 8426 LDA <<-$0A,X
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
        ; 8428 CMPA ,U ; 위쪽 줄을
        cmp (rU)
        ; 842A BLS loc_8430 ; 아직 줄 아래쪽이면 그대로
        bcc loc_8430
        beq loc_8430
        ; 842C LDA ,U ; 넘으면 줄에 맞춘다
        lda (rU)
        ; 842E STA <<-$0A,X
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
loc_8430:
        ; 8430 RTS
        rts

; ---- check_lane_down: 층에서 아래로 갈 수 있는지 본다. C = 1이면 막힘
; U = 층의 한계 5바이트: +0 위쪽 줄 y, +1 아래쪽 줄 y, +2/+3 계단으로 끊긴 x 범위, +4 그 범위에서 위아래로 못 움직이는 줄의 y
check_lane_down:
        ; 83C4 LDB <<-$0A,X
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
        ; 83C6 CMPB <<1,U ; 이미 아래쪽 줄이면
        tax
        lda z:rB
        ldy #1
        cmp (rU),y
        sax
        ; 83C8 BEQ loc_83DC ; 막힘
        beq loc_83DC
loc_83CA:
        ; 83CA LDA <<2,U ; 계단으로 끊긴 곳이 있는 층인가
        ldy #2
        lda (rU),y
        ; 83CC BEQ loc_83DE ; 없으면 갈 수 있다
        beq loc_83DE
        ; 83CE LDA <<-$0C,X ; 지금 x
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
        ; 83D0 CMPA <<2,U ; 끊긴 범위의 왼쪽이면
        ldy #2
        cmp (rU),y
        ; 83D2 BCS loc_83DE ; 갈 수 있다
        bcc loc_83DE
        ; 83D4 CMPA <<3,U ; 끊긴 범위의 오른쪽이면
        ldy #3
        cmp (rU),y
        ; 83D6 BHI loc_83DE ; 갈 수 있다
        beq L268_
        bcs loc_83DE
L268_:
        ; 83D8 CMPB <<4,U ; 이 줄에서는 반대쪽 줄이 끊겨 있는가
        tax
        lda z:rB
        ldy #4
        cmp (rU),y
        sax
        ; 83DA BNE loc_83DE
        bne loc_83DE
loc_83DC:
        ; 83DC COMA  ; C = 1: 막힘
        eor #$FF
        sec
        ; 83DD RTS
        rts
loc_83DE:
        ; 83DE CLRA  ; C = 0: 갈 수 있다
        cla
        clc
        ; 83DF RTS
        rts

; ---- check_lane_up: 층에서 위로 갈 수 있는지 본다. C = 1이면 막힘 (U는 check_lane_down과 같다)
check_lane_up:
        ; 83E0 LDB <<-$0A,X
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
        ; 83E2 CMPB ,U ; 이미 위쪽 줄이면
        tax
        lda z:rB
        cmp (rU)
        sax
        ; 83E4 BEQ loc_83DC ; 막힘
        beq loc_83DC
        ; 83E6 BRA loc_83CA ; 끊긴 범위 검사는 같다
        bra loc_83CA

; ---- snap_to_lane: 옆으로 가기 전에 y를 가까운 줄에 맞춘다
; 줄에서 4픽셀 안이면 그 줄의 y로 맞추고 C = 0, 두 줄 사이에 있으면 C = 1을 돌려준다.
snap_to_lane:
        ; 83E8 LDD ,U ; A = 위쪽 줄, B = 아래쪽 줄
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; 83EA SUBA #$04 ; 위쪽 줄의 4픽셀 아래까지 허용
        sec
        sbc #$04
        ; 83EC CMPA <<-$0A,X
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
        ; 83EE BHI loc_83F6 ; 그보다 아래다
        beq L269_
        bcs loc_83F6
L269_:
        ; 83F0 LDA ,U ; 위쪽 줄에 맞춘다
        lda (rU)
loc_83F2:
        ; 83F2 CLRB  ; C = 0
        stz z:rB
        clc
        ; 83F3 STA <<-$0A,X ; 줄의 y로 맞춘다
        php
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
        plp
        ; 83F5 RTS
        rts
loc_83F6:
        ; 83F6 ADDB #$04 ; 아래쪽 줄의 4픽셀 위까지 허용
        lda z:rB
        clc
        adc #$04
        sta z:rB
        ; 83F8 CMPB <<-$0A,X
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
        cmp (rP)
        ; 83FA BCS loc_8400 ; 그보다 위면 두 줄 사이
        bcc loc_8400
        ; 83FC LDA <<1,U ; 아래쪽 줄에 맞춘다
        ldy #1
        lda (rU),y
        ; 83FE BRA loc_83F2
        bra loc_83F2
loc_8400:
        ; 8400 COMB  ; C = 1: 옆으로 갈 수 없다
        lda z:rB
        eor #$FF
        sta z:rB
        sec
        ; 8401 RTS
        rts

; ---- step_up: 똑바로 위로 한 프레임 움직인다 (U 보존)
step_up:
        ; 8431 PSHS U
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; 8433 JSR velocity_up_only ; 위쪽 속도
        jsr far_s_velocity_up_only
        ; 8436 CLR <<-2,X ; 옆으로는 움직이지 않는다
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
        ; 8438 CLR <<-1,X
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
        ; 843A JSR move_actor ; 두 스프라이트를 움직인다
        jsr move_actor
        ; 843D PULS U
        plx
        stx z:rU+1
        plx
        stx z:rU
        ; 843F RTS
        rts

; ---- step_down: 똑바로 아래로 한 프레임 움직인다 (U 보존)
step_down:
        ; 8440 PSHS U
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; 8442 JSR velocity_down_only ; 아래쪽 속도
        jsr far_s_velocity_down_only
        ; 8445 CLR <<-2,X ; 옆으로는 움직이지 않는다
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
        ; 8447 CLR <<-1,X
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
        ; 8449 JSR move_actor ; 두 스프라이트를 움직인다
        jsr move_actor
        ; 844C PULS U
        plx
        stx z:rU+1
        plx
        stx z:rU
        ; 844E RTS
        rts

; ---- r3_stair_top: 방 3 구간 1, 위층과 계단을 잇는 짧은 세로 길 (x $E1, y $9D-$A4)
r3_stair_top:
        ; 844F CMPB #$01 ; 왼쪽
        ldx z:rB
        cpx #$01
        ; 8451 BEQ loc_848B
        bne *+5
        jmp loc_848B
        ; 8453 CMPB #$02 ; 오른쪽
        ldx z:rB
        cpx #$02
        ; 8455 BEQ loc_8460
        beq loc_8460
        ; 8457 CMPB #$04 ; 위
        ldx z:rB
        cpx #$04
        ; 8459 BEQ r3_stair_top_up
        beq r3_stair_top_up
        ; 845B CMPB #$08 ; 아래
        ldx z:rB
        cpx #$08
        ; 845D BEQ loc_847C
        beq loc_847C
        ; 845F RTS
        rts
loc_8460:
        ; 8460 BSR r3_stair_top_up ; 오른쪽도 위로 가는 것과 같다
        jsr r3_stair_top_up
        ; 8462 LDA <<-$0A,X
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
        ; 8464 CMPA #$A2 ; 위쪽 끝 가까이 왔으면
        cmp #$A2
        ; 8466 BCS loc_846E ; 아직이면 그대로
        bcc loc_846E
        ; 8468 DEC <<-$0E,X ; 구간 0(위층)으로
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
        dec a
        sta (rP)
        ; 846A LDA #$A4 ; 위쪽 줄에 맞춘다
        lda #$A4
        ; 846C STA <<-$0A,X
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
loc_846E:
        ; 846E RTS
        rts

; ---- r3_stair_top_up: 위로 움직이되 y $A4를 넘지 않는다
r3_stair_top_up:
        ; 846F BSR step_up ; 위로 이동
        jsr step_up
        ; 8471 LDA <<-$0A,X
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
        ; 8473 CMPA #$A4 ; 한계 안이면 끝
        cmp #$A4
        ; 8475 BLS loc_847B
        bcc loc_847B
        beq loc_847B
        ; 8477 LDA #$A4 ; 넘으면 $A4로
        lda #$A4
        ; 8479 STA <<-$0A,X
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
loc_847B:
        ; 847B RTS
        rts
loc_847C:
        ; 847C BSR step_down ; 아래로 이동
        jsr step_down
        ; 847E LDA <<-$0A,X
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
        ; 8480 CMPA #$9D ; 계단에 닿지 않았으면 끝
        cmp #$9D
        ; 8482 BCC loc_847B
        bcs loc_847B
        ; 8484 LDA #$9D ; 계단의 맨 윗단에 맞추고
        lda #$9D
        ; 8486 STA <<-$0A,X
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
        ; 8488 INC <<-$0E,X ; 구간 2(계단)로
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
        ; 848A RTS
        rts
loc_848B:
        ; 848B LDA <<-$0A,X ; 왼쪽을 누르면 가까운 쪽 끝으로 나간다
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
        ; 848D CMPA #$A2 ; 위쪽 끝 가까이면
        cmp #$A2
        ; 848F BCS loc_8497 ; 아니면 아래쪽 끝을 본다
        bcc loc_8497
        ; 8491 DEC <<-$0E,X ; 구간 0(위층)으로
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
        dec a
        sta (rP)
        ; 8493 LDB #$A4 ; 위쪽 줄에 맞춘다
        ldx #$A4
        stx z:rB
        ; 8495 BRA loc_849F
        bra loc_849F
loc_8497:
        ; 8497 CMPA #$9F ; 계단 가까이면
        cmp #$9F
        ; 8499 BHI loc_84A1 ; 가운데쯤이면 그대로 둔다
        beq L270_
        bcs loc_84A1
L270_:
        ; 849B INC <<-$0E,X ; 구간 2(계단)로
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
        ; 849D LDB #$9D ; 계단의 맨 윗단에 맞춘다
        ldx #$9D
        stx z:rB
loc_849F:
        ; 849F STB <<-$0A,X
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
loc_84A1:
        ; 84A1 RTS
        rts

; ---- r3_stairs_upper: 방 3 구간 2, 위쪽 계단. ($E1, $9D)와 층계참 ($B7, $73) 사이의 비스듬한 길
r3_stairs_upper:
        ; 84A2 CMPB #$01 ; 왼쪽 = 내려가기
        ldx z:rB
        cpx #$01
        ; 84A4 BEQ loc_84B3
        beq loc_84B3
        ; 84A6 CMPB #$02 ; 오른쪽 = 올라가기
        ldx z:rB
        cpx #$02
        ; 84A8 BEQ loc_84E4
        beq loc_84E4
        ; 84AA CMPB #$04 ; 위 = 올라가기
        ldx z:rB
        cpx #$04
        ; 84AC BEQ loc_84F6
        beq loc_84E4
        ; 84AE CMPB #$08 ; 아래 = 내려가기
        ldx z:rB
        cpx #$08
        ; 84B0 BEQ loc_84F8
        beq loc_84B3
        ; 84B2 RTS
        rts
loc_84B3:
        ; 84B3 BSR move_down_left ; 왼쪽 아래로
        jsr move_down_left
        ; 84B5 LDA <<-$0C,X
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
        ; 84B7 CMPA #$B7 ; 층계참에 닿았는가
        cmp #$B7
        ; 84B9 BCC loc_84C4 ; 아직 계단 위
        bcs loc_84C4
        ; 84BB INC <<-$0E,X ; 구간 3(층계참)으로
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
        ; 84BD LDD #$B773 ; 층계참 오른쪽 끝의 좌표
        ldx #$73
        stx z:rB
        lda #$B7
        ; 84C0 STA <<-$0C,X ; x = $B7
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
        ; 84C2 STB <<-$0A,X ; y = $73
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
loc_84C4:
        ; 84C4 RTS
        rts
