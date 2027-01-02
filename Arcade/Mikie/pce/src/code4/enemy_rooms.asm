; CODE4: 아케이드 코드 B153 - B3D6 를 옮긴 것(원본: src/main/enemy_rooms.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- spawn_chaser: 주인공이 들어온 문 자리에 obj1을 만든다
spawn_chaser:
        ; B153 LDX #obj1_ix ; obj1을 추적자로 쓴다
        ldx #<(obj1_ix)
        stx z:rX
        ldx #>(obj1_ix)
        stx z:rX+1
        ; B156 INC <<-$10,X ; 두 스프라이트 모두 사용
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
        ; B158 INC <$18,X ; 두 번째 스프라이트
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; B15B INC <<-$0D,X ; 곧 방향을 정하도록 1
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
        inc a
        sta (rP)
        ; B15D LDD <entry_x ; 주인공이 들어온 문의 위치
        ldx a:entry_x+1
        stx z:rB
        lda a:entry_x
        ; B15F STA <<-$0C,X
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
        ; B161 STA <$1C,X ; 두 번째 스프라이트 X
        ldy #28
        sta (rX),y
        ; B164 STB <<-$0A,X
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
        ; B166 ADDB #$10 ; 두 번째 스프라이트는 16픽셀 위
        lda z:rB
        clc
        adc #$10
        sta z:rB
        ; B168 STB <$1E,X
        lda z:rB
        ldy #30
        sta (rX),y
        ; B16B LDA <stage ; 방에 따라 시작 값이 다르다
        lda a:stage
        ; B16D CMPA #$01 ; 복도(방 1, 3)인가
        cmp #$01
        ; B16F BNE spawn_chaser_room3 ; 아니면 방 3인지 본다
        bne spawn_chaser_room3
        ; B171 BRA spawn_chaser_corridor
        bra spawn_chaser_corridor
spawn_chaser_room3:
        ; B173 CMPA #$03
        cmp #$03
        ; B175 BNE spawn_chaser_speed ; 보통 방
        bne spawn_chaser_speed
spawn_chaser_corridor:
        ; B177 LDA #$08 ; 복도 추적은 아래로 가는 것부터 시작
        lda #$08
        ; B179 STA <<8,X ; 8 = 아래 비트
        ldy #8
        sta (rX),y
spawn_chaser_speed:
        ; B17B LDB <stage
        ldx a:stage
        stx z:rB
        ; B17D LSLB
        asl z:rB
        ; B17E LDY #room_level_tbl ; 방마다 다른 난이도 표
        ldx #<(room_level_tbl)
        stx z:rY
        ldx #>(room_level_tbl)
        stx z:rY+1
        ; B182 LDY B,Y ; 이 방의 난이도 표
        ldy z:rB
        lda (rY),y
        sta z:rT
        iny
        lda (rY),y
        sta z:rY
        lda z:rT
        sta z:rY+1
        ; B185 CLRB  ; 항목 0 = 추적자 속도
        stz z:rB
        ; B186 JSR level_param
        jsr far_s_level_param
        ; B189 ORB #$20 ; 캐릭터 종류 1
        lda z:rB
        ora #$20
        sta z:rB
        ; B18B STB <$17,X ; 종류와 속도를 함께 저장
        lda z:rB
        ldy #23
        sta (rX),y
        ; B18E LDA <entry_zone ; 복도에서 들어온 구간 번호
        lda a:entry_zone
        ; B190 STA <<-$0E,X ; 복도 구간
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
        ; B192 LDA #$01 ; +$17의 우회 방향 값
        lda #$01
        ; B194 STA <<7,X
        ldy #7
        sta (rX),y
        ; B196 STA <<-3,X ; 방향 = 아래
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
        ; B198 CLR <<-4,X ; 그림을 바로 바꾸도록 시간 0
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
        ; B19A LDD #$DF07 ; 아래로 걷는 그림
        ldx #$07
        stx z:rB
        lda #$DF
        ; B19D STD <<-6,X
        tax
        clc
        lda z:rX
        adc #<(-6)
        sta z:rP
        lda z:rX+1
        adc #>(-6)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
        ; B19F JSR anim_step
        jsr far_s_anim_step
        ; B1A2 JSR set_dir_velocity ; 속도 성분 계산
        jsr far_s_set_dir_velocity
        ; B1A5 RTS
        rts

; ---- volley_next: 2단계. 다음 학생이 있으면 다시 조준하고, 없으면 물건들을 한꺼번에 내보낸다
volley_next:
        ; B362 LDA <task_busy ; 아직 계산 중
        lda a:task_busy
        ; B364 BNE volley_next_ret ; 다음 프레임에 다시 확인
        beq *+5
        jmp volley_next_ret
        ; B366 LDU volley_src ; 방금 계산한 학생의 다음부터
        ldx a:volley_src+1
        stx z:rU
        ldx a:volley_src
        stx z:rU+1
        ; B369 LEAU <$38,U
        tay
        clc
        lda z:rU
        adc #56
        sta z:rU
        bcc L522_
        inc z:rU+1
L522_:
        tya
volley_next_find:
        ; B36C LDA ,U ; 없는 학생
        lda (rU)
        ; B36E BEQ volley_next_skip
        beq volley_next_skip
        ; B370 LDA <<3,U ; 던지지 않는 학생
        ldy #3
        lda (rU),y
        ; B372 BNE volley_next_skip
        bne volley_next_skip
        ; B374 LDX aim_shot ; 다음 물건 칸
        ldx a:aim_shot+1
        stx z:rX
        ldx a:aim_shot
        stx z:rX+1
        ; B377 LEAX <$20,X
        tay
        clc
        lda z:rX
        adc #32
        sta z:rX
        bcc L523_
        inc z:rX+1
L523_:
        tya
        ; B37A CMPX #$3088 ; ? 다섯 칸까지 계산하지만 아래에서는 네 개만 내보낸다
        ldx z:rX+1
        cpx #$30
        bne L524_
        ldx z:rX
        cpx #$88
L524_:
        ; B37D BCS volley_aim_again ; 칸이 남았으면 다시 조준
        bcs *+5
        jmp volley_aim_again
        ; B37F BRA volley_launch ; 칸이 다 찼으면 내보내기
        bra volley_launch
volley_next_skip:
        ; B381 LEAU <$38,U
        tay
        clc
        lda z:rU
        adc #56
        sta z:rU
        bcc L525_
        inc z:rU+1
L525_:
        tya
        ; B384 CMPU #obj11_on ; 객체 10까지
        ldx z:rU+1
        cpx #>(obj11_on)
        bne L526_
        ldx z:rU
        cpx #<(obj11_on)
L526_:
        ; B388 BCS volley_next_find ; 남은 학생 계속 찾기
        bcc volley_next_find
volley_launch:
        ; B38A LDX #sub1_on ; 이번에는 +0 기준 주소
        ldx #<(sub1_on)
        stx z:rX
        ldx #>(sub1_on)
        stx z:rX+1
        ; B38D LDU #obj2_on ; 학생을 처음부터 다시 훑는다
        ldx #<(obj2_on)
        stx z:rU
        ldx #>(obj2_on)
        stx z:rU+1
volley_launch_loop:
        ; B390 TST ,U ; 없는 학생
        lda (rU)
        ; B392 BEQ volley_launch_next
        beq volley_launch_next
        ; B394 TST <<3,U ; 던지지 않는 학생
        ldy #3
        lda (rU),y
        ; B396 BNE volley_launch_next
        bne volley_launch_next
        ; B398 INC ,X ; 물건 사용 시작
        lda (rX)
        inc a
        sta (rX)
        ; B39A LDA <$2C,U ; 출발점 = 학생의 두 번째 스프라이트
        ldy #44
        lda (rU),y
        ; B39D STA <<4,X
        ldy #4
        sta (rX),y
        ; B39F LDA <$2E,U ; 출발 Y
        ldy #46
        lda (rU),y
        ; B3A2 STA <<6,X
        ldy #6
        sta (rX),y
        ; B3A4 LDD #$A270 ; 타일 $A2, 속성 $70
        ldx #$70
        stx z:rB
        lda #$A2
        ; B3A7 STD <<8,X
        ldy #8
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; B3A9 CLR <<$0D,X ; 종류 0: 맞는 소리 $29
        ldy #13
        cla
        sta (rX),y
        ; B3AB LEAX <$20,X ; 다음 물건 칸
        tay
        clc
        lda z:rX
        adc #32
        sta z:rX
        bcc L527_
        inc z:rX+1
L527_:
        tya
        ; B3AE CMPX #popup_on ; ? 결과를 쓰지 않는 비교(바로 다음 비교로 덮인다)
        ldx z:rX+1
        cpx #>(popup_on)
        bne L528_
        ldx z:rX
        cpx #<(popup_on)
L528_:
        ; B3B1 CMPX #$3058 ; 네 개를 채우면 끝
        ldx z:rX+1
        cpx #$30
        bne L529_
        ldx z:rX
        cpx #$58
L529_:
        ; B3B4 BCS volley_launch_next
        bcc volley_launch_next
        ; B3B6 BRA volley_started
        bra volley_started
volley_launch_next:
        ; B3B8 LEAU <$38,U
        tay
        clc
        lda z:rU
        adc #56
        sta z:rU
        bcc L530_
        inc z:rU+1
L530_:
        tya
        ; B3BB CMPU #obj11_on ; 객체 10까지
        ldx z:rU+1
        cpx #>(obj11_on)
        bne L531_
        ldx z:rU
        cpx #<(obj11_on)
L531_:
        ; B3BF BCS volley_launch_loop ; 남은 학생 계속
        bcc volley_launch_loop
volley_started:
        ; B3C1 LDA #$D0 ; 공격이 이어지는 시간
        lda #$D0
        ; B3C3 STA volley_time
        sta a:volley_time
        ; B3C6 CLR aim_lock ; 조준 계산기를 놓아준다
        stz a:aim_lock
        ; B3C9 INC volley_step ; 비행 단계로
        inc a:volley_step
        ; B3CC RTS
        rts
volley_aim_again:
        ; B3CD STX aim_shot ; 다음 물건 칸
        ldx z:rX
        stx a:aim_shot+1
        ldx z:rX+1
        stx a:aim_shot
        ; B3D0 STU volley_src ; 다음 학생
        ldx z:rU
        stx a:volley_src+1
        ldx z:rU+1
        stx a:volley_src
        ; B3D3 DEC volley_step ; 조준 단계로 되돌아간다
        dec a:volley_step
volley_next_ret:
        ; B3D6 RTS
        rts
