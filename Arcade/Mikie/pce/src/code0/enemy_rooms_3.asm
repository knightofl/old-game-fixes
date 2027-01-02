; CODE0: 아케이드 코드 B0C7 - B41D 를 옮긴 것(원본: src/main/enemy_rooms.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- cook_wait: 던지기 0단계. 난이도별 간격이 찰 때까지 센다
cook_wait:
        ; B0C7 LDA <frame_lo
        lda a:frame_lo
        ; B0C9 ANDA #$03 ; 4프레임마다 센다
        and #$03
        ; B0CB BNE cook_animate
        beq *+5
        jmp anim_step
        ; B0CD INC <<-$0D,X ; 기다린 시간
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
        ; B0CF LDB #$05 ; 항목 5 = 던지는 간격
        ldx #$05
        stx z:rB
        ; B0D1 LDY #level_tbl_room5 ; 방 5의 난이도 표
        ldx #<(level_tbl_room5)
        stx z:rY
        ldx #>(level_tbl_room5)
        stx z:rY+1
        ; B0D5 JSR level_param
        jsr level_param
        ; B0D8 CMPB <<-$0D,X ; 간격이 찼는가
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
        cmp (rP)
        ; B0DA BHI cook_animate ; 아직 간격이 안 찼다
        beq L511_
        bcc *+5
        jmp anim_step
L511_:
        ; B0DC LDD #$DFD7 ; 팔을 든 그림
        ldx #$D7
        stx z:rB
        lda #$DF
        ; B0DF STA <<-8,X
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
        ; B0E1 STB <$20,X ; 위쪽 스프라이트의 타일
        lda z:rB
        ldy #32
        sta (rX),y
        ; B0E4 LDA #$20 ; $20프레임 유지
        lda #$20
        ; B0E6 STA <<-$0D,X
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
        ; B0E8 INC <<-$0E,X ; 다음 단계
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
cook_ret:
        ; B0EA RTS
        rts

; ---- cook_windup: 던지기 1단계. 두 번째 자세
cook_windup:
        ; B0EE DEC <<-$0D,X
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
        ; B0F0 BNE cook_ret ; 자세 유지
        bne cook_ret
        ; B0F2 LDA #$10 ; $10프레임 유지
        lda #$10
        ; B0F4 STA <<-$0D,X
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
        ; B0F6 LDD #$CCC4 ; 던지기 직전 그림
        ldx #$C4
        stx z:rB
        lda #$CC
        ; B0F9 STA <<-8,X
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
        ; B0FB STB <$20,X ; 위쪽 스프라이트의 타일
        lda z:rB
        ldy #32
        sta (rX),y
        ; B0FE INC <<-$0E,X ; 던지기 단계로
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
        ; B100 RTS
        rts

; ---- cook_release: 던지기 2단계. 빈 물건 객체(sub1, sub2)를 찾아 던진다
cook_release:
        ; B101 DEC <<-$0D,X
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
        ; B103 BNE cook_ret ; 자세 유지
        bne cook_ret
        ; B105 LDD #$CDC5 ; 던진 그림
        ldx #$C5
        stx z:rB
        lda #$CD
        ; B108 STA <<-8,X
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
        ; B10A STB <$20,X ; 위쪽 스프라이트의 타일
        lda z:rB
        ldy #32
        sta (rX),y
        ; B10D CLR <<-$0D,X ; 간격을 처음부터 다시 센다
        tax
        clc
        lda z:rX
        adc #<(-13)
        sta z:rP
        lda z:rX+1
        adc #>(-13)
        sta z:rP+1
        txa
        cla
        sta (rP)
        ; B10F CLR <<-$0E,X ; 다시 기다리는 단계로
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
        ; B111 LDX #sub1_ix ; 첫 물건 칸
        ldx #<(sub1_ix)
        stx z:rX
        ldx #>(sub1_ix)
        stx z:rX+1
        ; B114 LDB #$02 ; 동시에 두 개까지
        ldx #$02
        stx z:rB
cook_release_find:
        ; B116 LDA <<-$10,X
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
        ; B118 BNE cook_release_next ; 이미 날아가는 중
        beq *+5
        jmp cook_release_next
        ; B11A LDD #$A370 ; 타일 $A3, 속성 $70
        ldx #$70
        stx z:rB
        lda #$A3
        ; B11D STD <<-8,X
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
        tax
        lda z:rB
        ldy #1
        sta (rP),y
        sax
        ; B11F STA <<-$10,X ; 사용 중 표시(0이 아닌 값)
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
        ; B121 CLR <<-$0E,X ; 조준 단계부터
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
        ; B123 LDU #obj10_on2 ; 손 위치 = 두 번째 스프라이트
        ldx #<(obj10_on2)
        stx z:rU
        ldx #>(obj10_on2)
        stx z:rU+1
        ; B126 LDA <<4,U
        ldy #4
        lda (rU),y
        ; B128 ADDA #$04 ; X는 4픽셀 옆
        clc
        adc #$04
        ; B12A STA <<-$0C,X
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
        ; B12C LDA <<6,U ; Y도 4픽셀 옮긴 자리
        ldy #6
        lda (rU),y
        ; B12E ADDA #$04
        clc
        adc #$04
        ; B130 STA <<-$0A,X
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
        ; B132 LDA #$04 ; 종류 4: 맞는 소리를 고르는 번호
        lda #$04
        ; B134 STA <<-3,X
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
        ; B136 STU <<4,X ; 조준할 때 쓸 던진 쪽 좌표
        lda z:rU+1
        ldy #4
        sta (rX),y
        lda z:rU
        iny
        sta (rX),y
        ; B138 RTS
        rts
cook_release_next:
        ; B139 LEAX <$20,X ; 다음 물건 칸
        tay
        clc
        lda z:rX
        adc #32
        sta z:rX
        bcc L512_
        inc z:rX+1
L512_:
        tya
        ; B13C DECB
        dec z:rB
        ; B13D BNE cook_release_find
        beq *+5
        jmp cook_release_find
        ; B13F RTS
        rts

; ---- room5_shots: sub1, sub2의 던진 물건 처리
room5_shots:
        ; B140 LDX #sub1_ix ; 첫 물건 칸
        ldx #<(sub1_ix)
        stx z:rX
        ldx #>(sub1_ix)
        stx z:rX+1
room5_shots_loop:
        ; B143 LDA <<-$10,X ; 쓰지 않는 칸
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
        ; B145 BEQ room5_shots_next
        beq room5_shots_next
        ; B147 JSR shot_update ; 조준, 비행, 소멸
        jsr shot_update
room5_shots_next:
        ; B14A LEAX <$20,X
        tay
        clc
        lda z:rX
        adc #32
        sta z:rX
        bcc L513_
        inc z:rX+1
L513_:
        tya
        ; B14D CMPX #$3028 ; sub3부터는 다루지 않는다
        ldx z:rX+1
        cpx #$30
        bne L514_
        ldx z:rX
        cpx #$28
L514_:
        ; B150 BCS room5_shots_loop
        bcc room5_shots_loop
        ; B152 RTS
        rts

; ---- greedy_dir: 목표 쪽 두 방향 중 6픽셀 앞이 비어 있는 것을 고른다
; 지금 방향이 목표 쪽이고 앞이 비어 있으면 유지, 막히면 다른 축으로, 그것도 막히면 그 반대로 간다.
greedy_dir:
        ; B1A6 LDA obj0_x ; 목표 = 주인공
        lda a:obj0_x
        ; B1A9 LDB obj0_y
        ldx a:obj0_y
        stx z:rB
        ; B1AC STD <chase_x
        sta a:chase_x
        ldx z:rB
        stx a:chase_x+1
        ; B1AE JSR aim_target ; 목표 쪽 가로/세로 방향 계산
        jsr aim_target
        ; B1B1 LDA <<-3,X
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
        ; B1B3 ASRA  ; 비트 0 = 세로로 가는 중
        cmp #$80
        ror a
        ; B1B4 BCC greedy_dir_h ; 가로로 가는 중
        bcc greedy_dir_h
        ; B1B6 LDA <want_dir_v ; 같은 축에서 목표 쪽 방향
        lda a:want_dir_v
        ; B1B8 BRA greedy_dir_cmp
        bra greedy_dir_cmp
greedy_dir_h:
        ; B1BA LDA <want_dir_h
        lda a:want_dir_h
greedy_dir_cmp:
        ; B1BC CMPA <<-3,X
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        cmp (rP)
        ; B1BE BNE greedy_dir_away ; 목표에서 멀어지는 중
        bne greedy_dir_away
        ; B1C0 BSR ahead_point_dir ; 바로 앞의 점
        jsr ahead_point_dir
        ; B1C2 JSR point_blocked ; 막혔는가
        jsr point_blocked
        ; B1C5 BCC greedy_dir_ret ; 비어 있으면 그대로
        bcc greedy_dir_ret
        ; B1C7 BSR other_axis_dir ; 다른 축의 목표 쪽 방향
        jsr other_axis_dir
        ; B1C9 PSHS A
        pha
        ; B1CB BSR ahead_point_dir ; 그쪽 앞을 검사
        jsr ahead_point_dir
        ; B1CD JSR point_blocked ; 막혔는가
        jsr point_blocked
        ; B1D0 PULS A
        pla
        ; B1D2 BCC greedy_dir_set ; 비었으면 그쪽으로
        bcc greedy_dir_set
        ; B1D4 BSR reverse_dir ; 막혔으면 그 반대쪽
        jsr far_s_reverse_dir
greedy_dir_set:
        ; B1D6 STA <<-3,X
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
greedy_dir_ret:
        ; B1D8 RTS
        rts
greedy_dir_away:
        ; B1F6 BSR other_axis_dir ; 목표에서 멀어지는 중이면 먼저 다른 축을 본다
        jsr other_axis_dir
        ; B1F8 PSHS A
        pha
        ; B1FA BSR ahead_point_dir
        jsr ahead_point_dir
        ; B1FC JSR point_blocked ; 그쪽이 비었는가
        jsr point_blocked
        ; B1FF PULS A
        pla
        ; B201 BCC greedy_dir_store ; 비었으면 바로 꺾는다
        bcc greedy_dir_store
        ; B203 BSR ahead_point ; 아니면 가던 방향
        jsr ahead_point
        ; B205 JSR point_blocked ; 막혔는가
        jsr point_blocked
        ; B208 BCC greedy_dir_done ; 비었으면 유지
        bcc greedy_dir_done
        ; B20A BSR other_axis_dir ; 둘 다 막히면 다른 축의 반대쪽
        jsr other_axis_dir
        ; B20C BSR reverse_dir
        jsr far_s_reverse_dir
greedy_dir_store:
        ; B20E STA <<-3,X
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
greedy_dir_done:
        ; B210 RTS
        rts

; ---- ahead_point: 지금 방향으로 6픽셀 앞의 점 (A = X, B = Y)
ahead_point:
        ; B1D9 LDA <<-3,X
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

; ---- ahead_point_dir: 방향 A로 6픽셀 앞의 점
ahead_point_dir:
        ; B1DB LDU #ahead_offset ; 방향별 (dx, dy)
        ldx #<(ahead_offset)
        stx z:rU
        ldx #>(ahead_offset)
        stx z:rU+1
        ; B1DE LSLA
        asl a
        ; B1DF LDD A,U ; A = dx, B = dy
        tay
        lda (rU),y
        tax
        iny
        lda (rU),y
        sta z:rB
        txa
        ; B1E1 ADDA <<-$0C,X ; 자기 위치에 더한다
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
        ; B1E3 ADDB <<-$0A,X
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
        ; B1E5 RTS
        rts

; ---- other_axis_dir: 지금과 다른 축에서 목표 쪽 방향
other_axis_dir:
        ; B1E6 LDA <<-3,X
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
        ; B1E8 ASRA
        cmp #$80
        ror a
        ; B1E9 BCC other_axis_dir_v ; 가로로 가는 중이면 세로 방향을
        bcc other_axis_dir_v
        ; B1EB LDA <want_dir_h ; 세로로 가는 중이면 가로 방향을
        lda a:want_dir_h
        ; B1ED RTS
        rts
other_axis_dir_v:
        ; B1EE LDA <want_dir_v
        lda a:want_dir_v
        ; B1F0 RTS
        rts

; ---- room6_enemies: 방 6의 적 obj1, obj2, obj3과 장식 객체
room6_enemies:
        ; B211 LDB <frame_lo ; 프레임 수의 아래 바이트
        ldx a:frame_lo
        stx z:rB
        ; B213 ANDB #$FF ; 256프레임마다
        lda z:rB
        and #$FF
        sta z:rB
        ; B215 BNE room6_speed
        bne room6_speed
        ; B217 JSR snd_garden_ambient ; 배경 소리 $2C
        jsr far_s_snd_garden_ambient
room6_speed:
        ; B21A LDX #obj1_ix
        ldx #<(obj1_ix)
        stx z:rX
        ldx #>(obj1_ix)
        stx z:rX+1
        ; B21D LDD room_timer ; 방에 머문 시간
        ldx a:room_timer+1
        stx z:rB
        lda a:room_timer
        ; B220 CMPD #$0F00 ; 이 방은 $0F00프레임이면
        cmp #$0F
        bne L515_
        ldx z:rB
        cpx #$00
L515_:
        ; B224 BCS room6_move ; 아직 시간 전
        bcc room6_move
        ; B226 JSR set_max_speed ; 셋 모두 최고 속도
        jsr set_max_speed
        ; B229 LDX #obj2_ix
        ldx #<(obj2_ix)
        stx z:rX
        ldx #>(obj2_ix)
        stx z:rX+1
        ; B22C JSR set_max_speed
        jsr set_max_speed
        ; B22F LDX #obj3_ix
        ldx #<(obj3_ix)
        stx z:rX
        ldx #>(obj3_ix)
        stx z:rX+1
        ; B232 JSR set_max_speed
        jsr set_max_speed
room6_move:
        ; B235 JSR garden_scenery ; obj12, 13, sub0의 장식
        jsr far_s_garden_scenery
        ; B238 LDX #obj1_ix
        ldx #<(obj1_ix)
        stx z:rX
        ldx #>(obj1_ix)
        stx z:rX+1
        ; B23B JSR chase_player ; obj1은 곧장 추적
        jsr chase_player
        ; B23E LDX #obj2_ix
        ldx #<(obj2_ix)
        stx z:rX
        ldx #>(obj2_ix)
        stx z:rX+1
        ; B241 JSR chase_flank ; obj2는 주인공 위쪽으로 돌아온다
        jsr chase_flank
        ; B244 LDX #obj3_ix
        ldx #<(obj3_ix)
        stx z:rX
        ldx #>(obj3_ix)
        stx z:rX+1
        ; B247 JMP chase_player ; obj3도 곧장 추적
        jmp chase_player

; ---- shot_remove: 4단계. 물건 칸을 비운다
shot_remove:
        ; B2D3 LDD #$0000
        stz z:rB
        lda #$00
        ; B2D6 STA <<-$10,X ; 사용 안 함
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
        ; B2D8 STD <<-$0E,X ; 단계와 시간도 0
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
        tax
        lda z:rB
        ldy #1
        sta (rP),y
        sax
        ; B2DA STA <<3,X
        ldy #3
        sta (rX),y
        ; B2DC RTS
        rts

; ---- volley_update: 방 0에서 학생들이 한꺼번에 던지는 공격 (volley_step별 처리)
volley_update:
        ; B2DD LDA volley_step ; 진행 단계
        lda a:volley_step
        ; B2E0 LDU #volley_tbl
        ldx #<(volley_tbl)
        stx z:rU
        ldx #>(volley_tbl)
        stx z:rU+1
        ; B2E3 LSLA
        asl a
        ; B2E4 JMP [A,U]
        tax
        jmp (T_B2E4,x)

; ---- volley_aim: 1단계. 학생 한 명분의 속도 계산을 요청한다
volley_aim:
        ; B349 LDX aim_shot ; 결과를 받을 물건
        ldx a:aim_shot+1
        stx z:rX
        ldx a:aim_shot
        stx z:rX+1
        ; B34C LDU volley_src ; 던지는 학생
        ldx a:volley_src+1
        stx z:rU
        ldx a:volley_src
        stx z:rU+1
        ; B34F LDY #volley_src ; volley_src를 객체로 보면 +4/+6이 목표 좌표
        ldx #<(volley_src)
        stx z:rY
        ldx #>(volley_src)
        stx z:rY+1
        ; B353 JSR aim_setup ; 출발점과 목표 준비
        jsr far_s_aim_setup
        ; B356 LDD #$1000 ; 작업 $10 = 속도 계산
        stz z:rB
        lda #$10
        ; B359 STA <task_busy
        sta a:task_busy
        ; B35B JSR post_task
        jsr far_s_post_task
        ; B35E INC volley_step ; 결과 기다리기
        inc a:volley_step
        ; B361 RTS
        rts

; ---- volley_fly: 3단계. $D0프레임 동안 물건 네 개를 움직인다
volley_fly:
        ; B3E4 LDX #sub1_ix
        ldx #<(sub1_ix)
        stx z:rX
        ldx #>(sub1_ix)
        stx z:rX+1
        ; B3E7 DEC volley_time ; 공격 시간이 끝났는가
        dec a:volley_time
        ; B3EA BNE volley_fly_all ; 아직 공격 중
        bne volley_fly_all
        ; B3EC CLR volley_step ; 처음 단계로
        stz a:volley_step
        ; B3EF RTS
        rts
volley_fly_all:
        ; B3F0 LDA #$04 ; 물건 네 칸
        lda #$04
        ; B3F2 STA <tmp_50
        sta a:tmp_50
volley_fly_loop:
        ; B3F4 TST <<-$10,X ; 쓰지 않는 칸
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
        ; B3F6 BEQ volley_fly_next
        beq volley_fly_next
        ; B3F8 LDA <<-$0E,X ; 물건마다의 단계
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
        ; B3FA LSLA
        asl a
        ; B3FB LDY #volley_shot_tbl ; 비행, 멈춤, 소멸
        ldx #<(volley_shot_tbl)
        stx z:rY
        ldx #>(volley_shot_tbl)
        stx z:rY+1
        ; B3FF JSR [A,Y] ; 물건마다의 처리
        tax
        jsr JT_B3FF
        ; B401 BRA volley_fly_next
        bra volley_fly_next
volley_fly_next:
        ; B416 LEAX <$20,X ; 다음 물건 칸
        tay
        clc
        lda z:rX
        adc #32
        sta z:rX
        bcc L532_
        inc z:rX+1
L532_:
        tya
        ; B419 DEC <tmp_50
        dec a:tmp_50
        ; B41B BNE volley_fly_loop
        bne volley_fly_loop
        ; B41D RTS
        rts
