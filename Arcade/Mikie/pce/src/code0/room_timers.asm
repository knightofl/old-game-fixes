; CODE0: 아케이드 코드 9B6D - 9D5C 를 옮긴 것(원본: src/main/room_timers.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- room_common: 게임 중 매 프레임 하는 공통 처리 ($6866에서 부른다)
room_common:
        ; 9B6D BSR enter_countdown ; 상대가 들어올 때까지의 시간
        jsr enter_countdown
        ; 9B6F LBSR room_clock ; 방 경과 시간과 난이도
        jsr room_clock
        ; 9B72 BSR caught_check ; 붙잡혔는가
        jsr caught_check
        ; 9B74 BSR bonus_life ; 보너스 잔기
        jsr bonus_life
        ; 9B76 BSR chaser_flinch ; 가까이 선 상대의 멈칫
        jsr chaser_flinch
        ; 9B78 RTS
        rts

; ---- enter_countdown: 쫓아오는 상대가 방에 들어오기까지 $2989를 센다
enter_countdown:
        ; 9B79 LDA <chase_delay ; 기다리는 중이 아니면 끝
        lda a:chase_delay
        ; 9B7B BEQ enter_countdown_rts
        beq enter_countdown_rts
        ; 9B7D DEC <chase_delay ; 1프레임 지났다
        dec a:chase_delay
        ; 9B7F BNE enter_countdown_rts
        bne enter_countdown_rts
        ; 9B81 LDA #$01 ; 시간이 되면
        lda #$01
        ; 9B83 STA <enter_step ; 들어오는 동작을 시작($2986 = 1)
        sta a:enter_step
enter_countdown_rts:
        ; 9B85 RTS
        rts

; ---- caught_check: 충돌 판정 $C520이 $29B2를 세우면 주인공이 잡힌 장면으로 넘긴다
caught_check:
        ; 9B86 LDB <player_caught ; 잡혔는가
        ldx a:player_caught
        stx z:rB
        ; 9B88 BEQ caught_rts
        beq caught_rts
        ; 9B8A JSR on_player_caught ; game_state를 6으로 바꾼다
        jsr far_s_on_player_caught
caught_rts:
        ; 9B8D RTS
        rts

; ---- bonus_life: 점수가 다음 보너스 점수에 닿으면 잔기를 하나 준다
; bonus_repeat가 0이면 한 번만 준다. 0이 아니면 bonus_step씩 올려 가며 계속 준다.
; 비교하는 것은 점수의 상위 2바이트(만 점 단위, BCD)뿐이다.
; ? next_bonus가 9999를 넘으면 자리올림이 사라져 매 프레임 잔기가 늘 수 있다(점수 99,990,000 이상에서만).
bonus_life:
        ; 9B8E TST <game_active ; 데모에서는 주지 않는다
        ldx a:game_active
        ; 9B90 BEQ bonus_life_rts
        beq bonus_life_rts
        ; 9B92 LDX #score
        ldx #<(score)
        stx z:rX
        ldx #>(score)
        stx z:rX+1
        ; 9B95 LDD ,X ; 점수 상위 2바이트
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; 9B97 CMPD <next_bonus ; 다음 보너스 점수와 비교
        cmp a:next_bonus
        bne L400_
        ldx z:rB
        cpx a:next_bonus+1
L400_:
        ; 9B9A BCS bonus_life_rts
        bcc bonus_life_rts
        ; 9B9C TST <bonus_repeat ; 되풀이 설정인가
        ldx a:bonus_repeat
        ; 9B9E BNE bonus_life_give
        bne bonus_life_give
        ; 9BA0 TST <bonus_given ; 한 번만 주는 설정이면 이미 줬는지 본다
        ldx a:bonus_given
        ; 9BA2 BNE bonus_life_rts
        bne bonus_life_rts
bonus_life_give:
        ; 9BA4 LDA #$01 ; 줬다고 표시
        lda #$01
        ; 9BA6 STA <bonus_given
        sta a:bonus_given
        ; 9BA8 JSR snd_extra_life ; 잔기 추가 효과음 (사운드 $12)
        jsr far_s_snd_extra_life
        ; 9BAB INC <player_state ; 잔기 +1
        inc a:player_state
        ; 9BAD LDD #$0B00 ; 작업 $0B 요청. 잔기 표시를 다시 그린다
        stz z:rB
        lda #$0B
        ; 9BB0 JSR post_task
        jsr far_s_post_task
        ; 9BB3 TST <bonus_repeat ; 한 번만 주는 설정이면 끝
        ldx a:bonus_repeat
        ; 9BB5 BEQ bonus_life_rts
        beq bonus_life_rts
        ; 9BB7 LDA <next_bonus_lo ; 다음 보너스 점수를 BCD로 더한다
        lda a:next_bonus_lo
        ; 9BB9 ADDA <bonus_step_lo ; 간격 하위
        sed
        clc
        adc a:bonus_step_lo
        cld
        ; 9BBB DAA
        ; 9BBC STA <next_bonus_lo
        sta a:next_bonus_lo
        ; 9BBE LDA <next_bonus ; 상위 바이트와 자리올림
        lda a:next_bonus
        ; 9BC0 ADCA <extend_step ; 간격 상위
        sed
        adc a:extend_step
        cld
        ; 9BC2 DAA
        ; 9BC3 STA <next_bonus
        sta a:next_bonus
bonus_life_rts:
        ; 9BC5 RTS
        rts

; ---- chaser_flinch: 상대(obj1)가 주인공과 정해진 거리만큼 떨어지면 56프레임 동안 멈칫하게 한다
; 두 사람이 같은 방향이나 정반대 방향을 볼 때만, 거리가 flinch_dist_x/flinch_dist_y의 한 값과 같을 때만 걸린다.
; 멈칫하는 동안(+$22 비트 0) 상대의 추적 처리는 건너뛰고($A751 등) 두 그림을 번갈아 보여준다. ? 화내거나 손을 뻗는 동작으로 보인다.
; 방 1, 3, 6에는 없다.
chaser_flinch:
        ; 9BC6 LDA <stage
        lda a:stage
        ; 9BC8 CMPA #$01 ; 복도
        cmp #$01
        ; 9BCA BEQ bonus_life_rts
        beq bonus_life_rts
        ; 9BCC CMPA #$03 ; 복도
        cmp #$03
        ; 9BCE BEQ bonus_life_rts
        beq bonus_life_rts
        ; 9BD0 CMPA #$06 ; 방 6
        cmp #$06
        ; 9BD2 BEQ bonus_life_rts
        beq bonus_life_rts
        ; 9BD4 LDX #obj1_ix ; X = 상대
        ldx #<(obj1_ix)
        stx z:rX
        ldx #>(obj1_ix)
        stx z:rX+1
        ; 9BD7 LDU #obj0_ix ; U = 주인공
        ldx #<(obj0_ix)
        stx z:rU
        ldx #>(obj0_ix)
        stx z:rU+1
        ; 9BDA LDA <<-$10,X ; 상대가 없으면 끝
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
        ; 9BDC BEQ bonus_life_rts
        beq bonus_life_rts
        ; 9BDE LDA <$12,X ; 이미 멈칫하는 중인가
        ldy #18
        lda (rX),y
        ; 9BE1 BITA #$01
        bit #$01
        ; 9BE3 LBNE flinch_anim ; 그림을 바꾸러
        beq *+5
        jmp flinch_anim
        ; 9BE7 LDA <<-$0F,X ; 기절해 있으면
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
        ; 9BE9 CMPA #$0A
        cmp #$0A
        ; 9BEB BEQ bonus_life_rts ; 하지 않는다
        beq bonus_life_rts
        ; 9BED LDA throwing ; 물건을 던지는 중이면
        lda a:throwing
        ; 9BF0 BNE bonus_life_rts ; 하지 않는다
        bne bonus_life_rts
        ; 9BF2 LDB <<-3,U ; 주인공의 방향
        tax
        clc
        lda z:rU
        adc #<(-3)
        sta z:rP
        lda z:rU+1
        adc #>(-3)
        sta z:rP+1
        txa
        lda (rP)
        sta z:rB
        ; 9BF4 CMPB <<-3,X ; 상대와 같은 방향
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
        ; 9BF6 BEQ flinch_same_dir
        beq flinch_same_dir
        ; 9BF8 ADDB #$02 ; 정반대 방향으로 바꿔 비교
        lda z:rB
        clc
        adc #$02
        sta z:rB
        ; 9BFA ANDB #$03
        lda z:rB
        and #$03
        sta z:rB
        ; 9BFC CMPB <<-3,X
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
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; 9BFE BNE bonus_life_rts ; 둘 다 아니면 끝
        beq *+5
        jmp bonus_life_rts
        ; 9C00 LDB #$02 ; 거리표의 둘째 쌍(마주 보거나 등질 때)
        ldx #$02
        stx z:rB
        ; 9C02 BRA flinch_distance
        bra flinch_distance
flinch_same_dir:
        ; 9C04 CLRB  ; 첫째 쌍(같은 방향)
        stz z:rB
        clc
flinch_distance:
        ; 9C05 LDA <<-3,U ; 상하 방향인가
        php
        tax
        clc
        lda z:rU
        adc #<(-3)
        sta z:rP
        lda z:rU+1
        adc #>(-3)
        sta z:rP+1
        txa
        lda (rP)
        plp
        ; 9C07 RORA
        ror a
        ; 9C08 BCS flinch_vertical ; 세로 거리로 잰다
        bcc *+5
        jmp flinch_vertical
        ; 9C0A LDA <<-$0C,U ; 가로 거리
        tax
        clc
        lda z:rU
        adc #<(-12)
        sta z:rP
        lda z:rU+1
        adc #>(-12)
        sta z:rP+1
        txa
        lda (rP)
        ; 9C0C LDY #flinch_dist_x ; 가로용 거리표
        ldx #<(flinch_dist_x)
        stx z:rY
        ldx #>(flinch_dist_x)
        stx z:rY+1
        ; 9C10 LEAY B,Y
        sta z:rT
        lda z:rB
        clx
        tay
        bpl L401_
        dex
L401_:
        clc
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        lda z:rT
        ; 9C12 SUBA <<-$0C,X
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        sec
        sbc (rP)
        ; 9C14 BCC flinch_check_x ; 절댓값으로
        bcs flinch_check_x
        ; 9C16 NEGA
        eor #$FF
        inc a
flinch_check_x:
        ; 9C17 CMPA ,Y+ ; 상한보다 멀다
        cmp (rY)
        php
        inc z:rY
        bne L402_
        inc z:rY+1
L402_:
        plp
        ; 9C19 BHI flinch_rts
        beq L403_
        bcc *+5
        jmp flinch_rts
L403_:
        ; 9C1B CMPA ,Y ; 하한보다 가깝다
        cmp (rY)
        ; 9C1D BLS flinch_rts
        bcs *+5
        jmp flinch_rts
        bne *+5
        jmp flinch_rts
        ; 9C1F LDA <<-$0A,U ; 높이 차이는 12픽셀 이내
        tax
        clc
        lda z:rU
        adc #<(-10)
        sta z:rP
        lda z:rU+1
        adc #>(-10)
        sta z:rP+1
        txa
        lda (rP)
        ; 9C21 SUBA <<-$0A,X
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        sec
        sbc (rP)
        ; 9C23 ADDA #$0C
        clc
        adc #$0C
        ; 9C25 CMPA #$18
        cmp #$18
        ; 9C27 BHI flinch_rts ; 벗어났다
        beq L404_
        bcc *+5
        jmp flinch_rts
L404_:
        ; 9C29 BRA flinch_start
        jmp flinch_start
flinch_vertical:
        ; 9C2B LDA <<-$0A,U ; 세로 거리
        tax
        clc
        lda z:rU
        adc #<(-10)
        sta z:rP
        lda z:rU+1
        adc #>(-10)
        sta z:rP+1
        txa
        lda (rP)
        ; 9C2D LDY #flinch_dist_y ; 세로용 거리표
        ldx #<(flinch_dist_y)
        stx z:rY
        ldx #>(flinch_dist_y)
        stx z:rY+1
        ; 9C31 LEAY B,Y
        sta z:rT
        lda z:rB
        clx
        tay
        bpl L405_
        dex
L405_:
        clc
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        lda z:rT
        ; 9C33 SUBA <<-$0A,X
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        sec
        sbc (rP)
        ; 9C35 BCC flinch_check_y ; 절댓값으로
        bcs flinch_check_y
        ; 9C37 NEGA
        eor #$FF
        inc a
flinch_check_y:
        ; 9C38 CMPA ,Y+ ; 상한보다 멀다
        cmp (rY)
        php
        inc z:rY
        bne L406_
        inc z:rY+1
L406_:
        plp
        ; 9C3A BHI flinch_rts
        beq L407_
        bcs flinch_rts
L407_:
        ; 9C3C CMPA ,Y ; 하한보다 가깝다
        cmp (rY)
        ; 9C3E BLS flinch_rts
        bcc flinch_rts
        beq flinch_rts
        ; 9C40 LDA <<-$0C,U ; 가로 차이는 16픽셀 이내
        tax
        clc
        lda z:rU
        adc #<(-12)
        sta z:rP
        lda z:rU+1
        adc #>(-12)
        sta z:rP+1
        txa
        lda (rP)
        ; 9C42 SUBA <<-$0C,X
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        sec
        sbc (rP)
        ; 9C44 ADDA #$10
        clc
        adc #$10
        ; 9C46 CMPA #$20
        cmp #$20
        ; 9C48 BHI flinch_rts ; 벗어났다
        beq L408_
        bcs flinch_rts
L408_:
flinch_start:
        ; 9C4A LDA <frame_lo ; 8프레임에 한 번만 걸린다
        lda a:frame_lo
        ; 9C4C ANDA #$07
        and #$07
        ; 9C4E BNE flinch_rts
        bne flinch_rts
        ; 9C50 LDB #$38 ; 56프레임 동안
        ldx #$38
        stx z:rB
        ; 9C52 LDA #$01 ; 비트 0 = 멈칫하는 중
        lda #$01
        ; 9C54 STD <$12,X ; +$22 상태와 +$23 시간
        ldy #18
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
flinch_rts:
        ; 9C57 RTS
        rts
flinch_anim:
        ; 9C58 DEC <$13,X ; 남은 시간
        ldy #19
        lda (rX),y
        dec a
        sta (rX),y
        ; 9C5B BEQ flinch_end
        beq flinch_end
        ; 9C5D LDA <frame_lo ; 8프레임마다
        lda a:frame_lo
        ; 9C5F ANDA #$08
        and #$08
        ; 9C61 LSRA  ; 0 또는 2로 만든다
        lsr a
        ; 9C62 LSRA
        lsr a
        ; 9C63 LDU #flinch_tiles ; 번갈아 보일 그림
        ldx #<(flinch_tiles)
        stx z:rU
        ldx #>(flinch_tiles)
        stx z:rU+1
        ; 9C66 LDD A,U
        tay
        lda (rU),y
        tax
        iny
        lda (rU),y
        sta z:rB
        txa
        ; 9C68 STA <<-8,X ; 아래 타일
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
        ; 9C6A STB <$20,X ; 위 타일
        lda z:rB
        ldy #32
        sta (rX),y
        ; 9C6D RTS
        rts
flinch_end:
        ; 9C6E LDA <$12,X ; 다시 쫓아온다
        ldy #18
        lda (rX),y
        ; 9C71 ANDA #$FE ; 비트 0을 지운다
        and #$FE
        ; 9C73 STA <$12,X
        ldy #18
        sta (rX),y
        ; 9C76 RTS
        rts

; ---- room_clock: 방에서 보낸 시간을 세고 시간에 따라 난이도를 올린다
; 시간은 두 개다. $30AB는 $FEFF에서 멈추고 여러 루틴이 읽는다. $31E0은 $FFFF에서 멈추고 난이도에만 쓴다.
; 라운드 난이도가 홀수이면 $31E0은 $0100에서 시작한다($77A8). 그만큼 일찍 어려워진다.
room_clock:
        ; 9C7B LDD room_timer ; 방 경과 시간(프레임)
        ldx a:room_timer+1
        stx z:rB
        lda a:room_timer
        ; 9C7E ADDD #$0001
        tax
        clc
        lda z:rB
        adc #$01
        sta z:rB
        txa
        adc #$00
        ; 9C81 CMPD #$FF00 ; 끝까지 가면 더 세지 않는다
        cmp #$FF
        bne L409_
        ldx z:rB
        cpx #$00
L409_:
        ; 9C85 BCS room_clock_store
        bcc room_clock_store
        ; 9C87 SUBD #$0001 ; 되돌린다
        tax
        sec
        lda z:rB
        sbc #$01
        sta z:rB
        txa
        sbc #$00
room_clock_store:
        ; 9C8A STD room_timer
        sta a:room_timer
        ldx z:rB
        stx a:room_timer+1
        ; 9C8D CMPD #$1E00 ; 7680프레임(약 127초)이 되면
        cmp #$1E
        bne L410_
        ldx z:rB
        cpx #$00
L410_:
        ; 9C91 BNE room_clock_level
        bne room_clock_level
        ; 9C93 JSR snd_time_warning ; 재촉하는 소리 (사운드 $11)
        jsr far_s_snd_time_warning
room_clock_level:
        ; 9C96 LDX #stage_timer_end ; 난이도용 시간 $31E0의 바로 뒤
        ldx #<(stage_timer_end)
        stx z:rX
        ldx #>(stage_timer_end)
        stx z:rX+1
        ; 9C99 LDD <<-2,X ; 1프레임 지났다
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
        ; 9C9B ADDD #$0001
        tax
        clc
        lda z:rB
        adc #$01
        sta z:rB
        txa
        adc #$00
        tax
        ora z:rB
        sax
        ; 9C9E BEQ room_clock_jump ; 넘치면 $FFFF에 둔다
        beq room_clock_jump
        ; 9CA0 STD <<-2,X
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
room_clock_jump:
        ; 9CA2 LDA <stage ; 방별 처리로
        lda a:stage
        ; 9CA4 LSLA
        asl a
        ; 9CA5 LDU #clock_tbl ; 방 번호로 고른다
        ldx #<(clock_tbl)
        stx z:rU
        ldx #>(clock_tbl)
        stx z:rU+1
        ; 9CA8 JMP [A,U]
        tax
        jmp (T_9CA8,x)

; ---- hall_clock: 방 1, 3(복도). 난이도를 올리고 두 상대의 속도를 다시 정한다
hall_clock:
        ; 9CF4 BSR level_after_640 ; 시간이 됐으면 난이도를 올린다
        jsr level_after_640
        ; 9CF6 LDX #obj1_ix ; 첫 번째 상대
        ldx #<(obj1_ix)
        stx z:rX
        ldx #>(obj1_ix)
        stx z:rX+1
        ; 9CF9 CLRB  ; 속도표 0
        stz z:rB
        ; 9CFA BSR set_hall_speed
        jsr set_hall_speed
        ; 9CFC LDB #$01 ; 속도표 1
        ldx #$01
        stx z:rB
        ; 9CFE LDX #obj13_ix ; 두 번째 상대. 아래로 이어져 실행된다
        ldx #<(obj13_ix)
        stx z:rX
        ldx #>(obj13_ix)
        stx z:rX+1

; ---- set_hall_speed: X의 상대 속도를 현재 난이도에 맞는 값으로 바꾼다 (B = 속도표 번호)
set_hall_speed:
        ; 9D01 LDY #level_tbl_corridor ; 복도용 속도표 묶음
        ldx #<(level_tbl_corridor)
        stx z:rY
        ldx #>(level_tbl_corridor)
        stx z:rY+1
        ; 9D05 JSR level_param ; 난이도로 속도를 고른다 (결과 B)
        jsr level_param
        ; 9D08 LDA <$17,X ; +$27 상위 3비트는 캐릭터 종류
        ldy #23
        lda (rX),y
        ; 9D0B ANDA #$E0
        and #$E0
        ; 9D0D STA <tmp_50
        sta a:tmp_50
        ; 9D0F ORB <tmp_50 ; 하위 비트에 속도를 넣는다
        lda z:rB
        ora a:tmp_50
        sta z:rB
        ; 9D11 STB <$17,X
        lda z:rB
        ldy #23
        sta (rX),y
        ; 9D14 RTS
        rts

; ---- room0_clock: 방 0의 난이도 상승. 정해진 시간이 지난 뒤부터 128프레임마다 $2974를 1씩 올린다
; DIP 난이도 상위 비트가 켜졌거나 두 번째 방문부터는 기다리지 않고 바로 오르기 시작한다.
room0_clock:
        ; 9CAA LDD room0_timer ; 방 0 전용 시간
        ldx a:room0_timer+1
        stx z:rB
        lda a:room0_timer
        ; 9CAD ADDD #$0001
        tax
        clc
        lda z:rB
        adc #$01
        sta z:rB
        txa
        adc #$00
        ; 9CB0 CMPD #$F000 ; $EFFF에서 멈춘다
        cmp #$F0
        bne L411_
        ldx z:rB
        cpx #$00
L411_:
        ; 9CB4 BCS room0_clock_store
        bcc room0_clock_store
        ; 9CB6 SUBD #$0001 ; 되돌린다
        tax
        sec
        lda z:rB
        sbc #$01
        sta z:rB
        txa
        sbc #$00
room0_clock_store:
        ; 9CB9 STD room0_timer
        sta a:room0_timer
        ldx z:rB
        stx a:room0_timer+1
        ; 9CBC LDA IO_DSW2 ; DIP 스위치
        lda a:io_dsw2
        ; 9CBF COMA
        eor #$FF
        ; 9CC0 ANDA #$40 ; 비트 6이 ON(어려운 두 단계)이면
        and #$40
        ; 9CC2 BNE level_up ; 바로 오른다
        bne level_up
        ; 9CC4 LDA <visits_room0 ; 방 0에 들어온 횟수
        lda a:visits_room0
        ; 9CC6 CMPA #$02 ; 두 번째 방문부터는
        cmp #$02
        ; 9CC8 BCC level_up ; 바로 오른다
        bcs level_up
        ; 9CCA LDY #room0_level_times ; 회차별 시작 시간
        ldx #<(room0_level_times)
        stx z:rY
        ldx #>(room0_level_times)
        stx z:rY+1
        ; 9CCE LDB <loops_done
        ldx a:loops_done
        stx z:rB
        ; 9CD0 ANDB #$03 ; 네 가지를 되풀이
        lda z:rB
        and #$03
        sta z:rB
        ; 9CD2 LSLB
        asl z:rB
        ; 9CD3 LDU <<-2,X ; 난이도용 시간
        tax
        clc
        lda z:rX
        adc #<(-2)
        sta z:rP
        lda z:rX+1
        adc #>(-2)
        sta z:rP+1
        txa
        lda (rP)
        sta z:rU+1
        ldy #1
        lda (rP),y
        sta z:rU
        ; 9CD5 CMPU B,Y
        ldy z:rB
        tax
        lda z:rU+1
        cmp (rY),y
        bne L412_
        lda z:rU
        iny
        cmp (rY),y
L412_:
        sax
        ; 9CD8 BCS level_up_rts ; 아직 이르다
        bcc level_up_rts

; ---- level_up: 128프레임마다 현재 난이도 $2974를 1 올린다 (최대 $1F)
level_up:
        ; 9CDA LDA <frame_lo ; 128프레임에 한 번
        lda a:frame_lo
        ; 9CDC ANDA #$7F
        and #$7F
        ; 9CDE BNE level_up_rts
        bne level_up_rts
        ; 9CE0 LDA <chase_level ; 현재 난이도
        lda a:chase_level
        ; 9CE2 INCA
        inc a
        ; 9CE3 CMPA #$1F ; 최대 $1F
        cmp #$1F
        ; 9CE5 BLS level_up_store
        bcc level_up_store
        beq level_up_store
        ; 9CE7 LDA #$1F ; 더 오르지 않는다
        lda #$1F
level_up_store:
        ; 9CE9 STA <chase_level
        sta a:chase_level
level_up_rts:
        ; 9CEB RTS
        rts

; ---- level_after_640: 640프레임이 지나면 난이도를 올리기 시작한다
level_after_640:
        ; 9D15 LDD <<-2,X ; 난이도용 시간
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
        ; 9D17 CMPD #$0280 ; $280 = 640프레임
        cmp #$02
        bne L413_
        ldx z:rB
        cpx #$80
L413_:
        ; 9D1B BCC level_up ; level_up에서 돌아간다
        bcs level_up
        ; 9D1D RTS
        rts

; ---- room2_clock: 방 2(6)의 난이도 상승. 두 번째 방문이거나 640프레임이 지나면 오른다
room2_clock:
        ; 9D1E LDA <visits_stage2 ; 방 2에 들어온 횟수
        lda a:visits_stage2
        ; 9D20 CMPA #$02 ; 두 번째 방문부터는 바로
        cmp #$02
        ; 9D22 BCC level_up
        bcs level_up
        ; 9D24 LDD <<-2,X ; 난이도용 시간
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
        ; 9D26 CMPD #$0280 ; 640프레임
        cmp #$02
        bne L414_
        ldx z:rB
        cpx #$80
L414_:
        ; 9D2A BCC level_up
        bcs level_up
        ; 9D2C RTS
        rts

; ---- room4_clock: 방 4의 난이도 상승. 어려운 DIP 설정, 두 번째 방문, 640프레임 경과 가운데 하나면 오른다
room4_clock:
        ; 9D2D LDA IO_DSW2 ; DIP 스위치
        lda a:io_dsw2
        ; 9D30 COMA
        eor #$FF
        ; 9D31 ANDA #$40 ; 비트 6이 ON(어려운 두 단계)
        and #$40
        ; 9D33 BNE level_up
        bne level_up
        ; 9D35 LDA <visits_stage4 ; 방 4에 들어온 횟수
        lda a:visits_stage4
        ; 9D37 CMPA #$02 ; 두 번째 방문부터는 바로
        cmp #$02
        ; 9D39 BCC level_up
        bcs level_up
        ; 9D3B LDD <<-2,X ; 난이도용 시간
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
        ; 9D3D CMPD #$0280 ; 640프레임
        cmp #$02
        bne L415_
        ldx z:rB
        cpx #$80
L415_:
        ; 9D41 BCC level_up
        bcc *+5
        jmp level_up
        ; 9D43 RTS
        rts

; ---- room5_clock: 방 5의 난이도 상승. room4_clock과 같고 기다리는 시간만 896프레임이다
room5_clock:
        ; 9D44 LDA IO_DSW2 ; DIP 스위치
        lda a:io_dsw2
        ; 9D47 COMA
        eor #$FF
        ; 9D48 ANDA #$40 ; 비트 6이 ON(어려운 두 단계)
        and #$40
        ; 9D4A BNE level_up
        beq *+5
        jmp level_up
        ; 9D4C LDA <visits_room5 ; 방 5에 들어온 횟수
        lda a:visits_room5
        ; 9D4E CMPA #$02 ; 두 번째 방문부터는 바로
        cmp #$02
        ; 9D50 BCC level_up
        bcc *+5
        jmp level_up
        ; 9D52 LDD <<-2,X ; 난이도용 시간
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
        ; 9D54 CMPD #$0380 ; $380 = 896프레임
        cmp #$03
        bne L416_
        ldx z:rB
        cpx #$80
L416_:
        ; 9D58 LBCC level_up
        bcc *+5
        jmp level_up
        ; 9D5C RTS
        rts
