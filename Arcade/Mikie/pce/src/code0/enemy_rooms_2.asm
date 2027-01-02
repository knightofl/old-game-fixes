; CODE0: 아케이드 코드 ADA4 - B0C6 를 옮긴 것(원본: src/main/enemy_rooms.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- step_students: 객체 2-10의 애니메이션을 한 단계 진행 (방 0)
step_students:
        ; ADA4 LDX #obj2_ix ; 객체 2부터
        ldx #<(obj2_ix)
        stx z:rX
        ldx #>(obj2_ix)
        stx z:rX+1
        ; ADA7 LDA #$09 ; 아홉 명
        lda #$09

; ---- step_objs: X부터 A개 객체의 애니메이션 진행. +$23이 0이 아닌 객체는 건너뛴다
step_objs:
        ; ADA9 STA <tmp_50
        sta a:tmp_50
step_objs_loop:
        ; ADAB TST <<-$10,X ; 쓰지 않는 객체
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
        ; ADAD BEQ step_objs_next
        beq step_objs_next
        ; ADAF TST <$13,X ; ? +$23 = 멈춰 있는 시간 등, 0이 아니면 그림을 그대로 둔다
        ldy #19
        lda (rX),y
        ; ADB2 BNE step_objs_next
        bne step_objs_next
        ; ADB4 JSR anim_step ; 그림 한 단계
        jsr anim_step
step_objs_next:
        ; ADB7 LEAX <$38,X ; 다음 객체($38바이트)
        tay
        clc
        lda z:rX
        adc #56
        sta z:rX
        bcc L499_
        inc z:rX+1
L499_:
        tya
        ; ADBA DEC <tmp_50
        dec a:tmp_50
        ; ADBC BNE step_objs_loop
        bne step_objs_loop
        ; ADBE RTS
        rts

; ---- level_param: 난이도에 맞는 값을 표에서 읽는다
; 입력 Y = 포인터 표, B = 항목 번호. 색인 = 현재 난이도($2974) / 2 + 항목별 보정($31E2+B), 최대 15. 결과 B.
level_param:
        ; ADBF LSLB
        asl z:rB
        ; ADC0 LDY B,Y ; 항목별 16바이트 표
        ldy z:rB
        lda (rY),y
        sta z:rT
        iny
        lda (rY),y
        sta z:rY
        lda z:rT
        sta z:rY+1
        ; ADC3 LDA <chase_level ; 시간이 지나면 올라가는 난이도
        lda a:chase_level
        ; ADC5 LSRA  ; 두 단계마다 표 한 칸
        lsr a
        ; ADC6 LDU #stage_timer_end ; $31E2부터의 항목별 보정값
        ldx #<(stage_timer_end)
        stx z:rU
        ldx #>(stage_timer_end)
        stx z:rU+1
        ; ADC9 LSRB
        lsr z:rB
        ; ADCA ADDA B,U ; 항목별 보정(홀수 난이도면 일부 항목이 1)
        ldy z:rB
        clc
        adc (rU),y
        ; ADCC CMPA #$10 ; 표의 마지막 칸을 넘지 않게
        cmp #$10
        ; ADCE BCS level_param_get
        bcc level_param_get
        ; ADD0 LDA #$0F ; 최대 난이도로 고정
        lda #$0F
level_param_get:
        ; ADD2 LDB A,Y ; 결과
        tay
        lda (rY),y
        sta z:rB
        ; ADD4 RTS
        rts

; ---- room1_enemies: 방 1(복도)의 적. 객체 2/3의 투척, 추적자 obj1, 추적자 obj13
room1_enemies:
        ; ADD5 JSR hall_thrower ; 문에서 나타나 던지는 적(객체 2, 3)
        jsr hall_thrower
        ; ADD8 LDX #obj1_ix
        ldx #<(obj1_ix)
        stx z:rX
        ldx #>(obj1_ix)
        stx z:rX+1
        ; ADDB LDU #room1_enter_tbl ; 추적자 1: 문에서 나오는 단계별 처리
        ldx #<(room1_enter_tbl)
        stx z:rU
        ldx #>(room1_enter_tbl)
        stx z:rU+1
        ; ADDE LDA <enter_step ; 등장 단계
        lda a:enter_step
        ; ADE0 LSLA
        asl a
        ; ADE1 JSR [A,U]
        tax
        jsr JT_ADE1
        ; ADE3 TST obj13_frozen ; 연출로 멈춰 있는 동안은 추적자 2도 쉰다
        ldx a:obj13_frozen
        ; ADE6 BNE room1_done
        bne room1_done
        ; ADE8 JMP corridor1_obj13 ; 추적자 2
        jmp corridor1_obj13

; ---- room1_obj1: 방 1에서 평상시의 obj1
room1_obj1:
        ; ADEB TST obj1_frozen ; 멈춤 표시
        ldx a:obj1_frozen
        ; ADEE BNE room1_done
        bne room1_done
        ; ADF0 JSR corridor1_obj1 ; 복도 추적
        jsr corridor1_obj1
room1_done:
        ; ADF3 RTS
        rts

; ---- room2_enemies: 방 2의 적. 순찰하다 쫓는 obj13, 춤추는 객체 3-11, 문에서 나온 obj1
room2_enemies:
        ; ADF4 BSR room2_patrol ; 순찰자
        jsr room2_patrol
        ; ADF6 BSR room2_dancers ; 춤추는 무리와 애니메이션
        jsr room2_dancers
        ; ADF8 LDX #obj1_ix
        ldx #<(obj1_ix)
        stx z:rX
        ldx #>(obj1_ix)
        stx z:rX+1
        ; ADFB LDU #room2_enter_tbl ; obj1의 단계별 처리
        ldx #<(room2_enter_tbl)
        stx z:rU
        ldx #>(room2_enter_tbl)
        stx z:rU+1
        ; ADFE LDA <enter_step ; 등장 단계
        lda a:enter_step
        ; AE00 LSLA
        asl a
        ; AE01 JMP [A,U]
        tax
        jmp (T_AE01,x)

; ---- enter_open_door: 등장 1단계. 문을 연다
enter_open_door:
        ; AE2F JSR open_entry_door ; 문 여는 연출 시작
        jsr far_s_open_entry_door
        ; AE32 LDA #$01 ; 1프레임 뒤 다음 단계
        lda #$01
enter_next:
        ; AE34 STA <<$0B,X ; +$1B = 단계 대기 시간 (4단계에서는 출발 Y)
        ldy #11
        sta (rX),y
        ; AE36 INC <enter_step ; 다음 등장 단계로
        inc a:enter_step
enter_ret:
        ; AE38 RTS
        rts

; ---- enter_wait: 등장 3단계. 문 안에 잠시 서 있다가 출발 Y를 적어 둔다
enter_wait:
        ; AE44 DEC <<$0B,X
        ldy #11
        lda (rX),y
        dec a
        sta (rX),y
        ; AE46 BNE enter_ret ; 아직 서 있는 중
        bne enter_ret
        ; AE48 LDA <<-$0A,X ; 걸은 거리를 재기 위한 출발 Y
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
        ; AE4A BRA enter_next
        bra enter_next

; ---- enter_walk: 등장 4단계. 8픽셀 내려온 뒤 문을 닫고 평상시로 돌아간다
enter_walk:
        ; AE4C LDD <<-$0A,X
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
        ; AE4E SUBD #$0040 ; 프레임마다 1/4픽셀 아래로
        tax
        sec
        lda z:rB
        sbc #$40
        sta z:rB
        txa
        sbc #$00
        ; AE51 STD <<-$0A,X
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
        ; AE53 ADDA #$10 ; 두 번째 스프라이트는 16픽셀 위
        clc
        adc #$10
        ; AE55 STA <$1E,X
        ldy #30
        sta (rX),y
        ; AE58 LDB <<$0B,X ; 출발 Y에서 내려온 거리
        ldy #11
        lda (rX),y
        sta z:rB
        ; AE5A SUBB <<-$0A,X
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
        sec
        sbc (rP)
        sta z:rB
        ; AE5C CMPB #$08 ; 8픽셀이면 충분
        ldx z:rB
        cpx #$08
        ; AE5E BCS enter_ret ; 아직 덜 내려왔다
        bcs *+5
        jmp enter_ret
        ; AE60 JSR close_entry_door ; 문 닫기
        jsr far_s_close_entry_door
        ; AE63 CLR <enter_step ; 등장 끝, 이제부터 추적
        stz a:enter_step
        ; AE65 RTS
        rts

; ---- room4_enemies: 방 4의 적 obj1, obj9, obj13 (방 5도 요리사 처리 뒤에 이리로 온다)
room4_enemies:
        ; AF1C LDX #obj1_ix
        ldx #<(obj1_ix)
        stx z:rX
        ldx #>(obj1_ix)
        stx z:rX+1
        ; AF1F CLRB  ; 항목 0 = obj1의 속도
        stz z:rB
        ; AF20 LDY #level_tbl_room4 ; 방 4의 난이도 표
        ldx #<(level_tbl_room4)
        stx z:rY
        ldx #>(level_tbl_room4)
        stx z:rY+1
        ; AF24 JSR set_actor_speed ; 난이도에 맞는 속도로
        jsr set_actor_speed
        ; AF27 LDU #room4_enter_tbl ; obj1의 단계별 처리
        ldx #<(room4_enter_tbl)
        stx z:rU
        ldx #>(room4_enter_tbl)
        stx z:rU+1
        ; AF2A LDA <enter_step ; 등장 단계
        lda a:enter_step
        ; AF2C LSLA
        asl a
        ; AF2D JSR [A,U]
        tax
        jsr JT_AF2D
        ; AF2F LDX #obj9_ix
        ldx #<(obj9_ix)
        stx z:rX
        ldx #>(obj9_ix)
        stx z:rX+1
        ; AF32 JSR chase_flank ; obj9는 주인공 위쪽으로 돌아서 온다
        jsr chase_flank
        ; AF35 LDX #obj13_ix
        ldx #<(obj13_ix)
        stx z:rX
        ldx #>(obj13_ix)
        stx z:rX+1
        ; AF38 BRA chase_player ; obj13은 곧장 추적
        jmp chase_player

; ---- set_max_speed: 객체의 속도 단계를 9로 올린다
set_max_speed:
        ; AF6C LDB <$17,X ; +$27: 비트 5-7 = 캐릭터 종류, 비트 0-3 = 속도 단계
        ldy #23
        lda (rX),y
        sta z:rB
        ; AF6F ANDB #$E0 ; 캐릭터 종류는 남긴다
        lda z:rB
        and #$E0
        sta z:rB
        ; AF71 ORB #$09 ; 속도 단계 9
        lda z:rB
        ora #$09
        sta z:rB
        ; AF73 STB <$17,X
        lda z:rB
        ldy #23
        sta (rX),y
        ; AF76 JMP set_dir_velocity ; 속도 성분 다시 계산
        jmp set_dir_velocity

; ---- chase_flank: 주인공의 $16픽셀 위를 먼저 노리고, 거기 닿으면 $18프레임 동안 곧장 쫓는다
; 방 4, 5의 obj9와 방 6의 obj2가 쓴다.
chase_flank:
        ; AFC7 LDA swoop_on ; 이미 직접 쫓는 중인가
        lda a:swoop_on
        ; AFCA BNE flank_swoop
        bne flank_swoop
        ; AFCC BSR move_above_player ; 위쪽 지점으로 이동
        jsr move_above_player
        ; AFCE LDA <<-$0C,X ; 지점과의 X 차이 4픽셀 안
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
        ; AFD0 SUBA obj0_x
        sec
        sbc a:obj0_x
        ; AFD3 ADDA #$04
        clc
        adc #$04
        ; AFD5 CMPA #$08
        cmp #$08
        ; AFD7 BHI flank_ret ; 아직 멀다
        beq L508_
        bcs flank_ret
L508_:
        ; AFD9 LDA obj0_y ; 지점과의 Y 차이 4픽셀 안
        lda a:obj0_y
        ; AFDC ADDA #$16 ; 노리는 지점은 $16픽셀 위
        clc
        adc #$16
        ; AFDE SUBA <<-$0A,X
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
        ; AFE0 ADDA #$04
        clc
        adc #$04
        ; AFE2 CMPA #$08
        cmp #$08
        ; AFE4 BHI flank_ret ; 아직 멀다
        beq L509_
        bcs flank_ret
L509_:
        ; AFE6 LDA #$18 ; $18프레임 직접 추적
        lda #$18
        ; AFE8 STA swoop_time
        sta a:swoop_time
        ; AFEB INC swoop_on ; 직접 추적 시작
        inc a:swoop_on
flank_ret:
        ; AFEE RTS
        rts
flank_swoop:
        ; B00C JSR chase_player ; 직접 추적
        jsr chase_player
        ; B00F DEC swoop_time ; 남은 시간
        dec a:swoop_time
        ; B012 BNE flank_ret ; 아직 직접 추적 중
        bne flank_ret
        ; B014 CLR swoop_on ; 다시 위쪽 지점을 노린다
        stz a:swoop_on
        ; B017 RTS
        rts

; ---- room5_enemies: 방 5의 적. 좌우로 움직이며 던지는 obj10(조리대의 요리사)을 처리한 뒤 방 4와 같은 추적자들을 돌린다
room5_enemies:
        ; B06E LDX #obj10_ix
        ldx #<(obj10_ix)
        stx z:rX
        ldx #>(obj10_ix)
        stx z:rX+1
        ; B071 LDA <<-$0F,X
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
        ; B073 CMPA #$0A ; obj10이 쓰러졌는가
        cmp #$0A
        ; B075 BEQ room5_cook_down ; 쓰러진 동안은 던지지 않는다
        beq room5_cook_down
        ; B077 BSR cook_throw ; 던지기 단계
        jsr cook_throw
        ; B079 BSR cook_move ; 좌우 이동
        jsr cook_move
room5_rest:
        ; B07B JSR room5_shots ; 던진 물건 두 개
        jsr room5_shots
        ; B07E JMP room4_enemies ; 추적자는 방 4와 같다
        jmp room4_enemies
room5_cook_down:
        ; B081 JSR enemy_down ; 쓰러짐/일어나기
        jsr enemy_down
        ; B084 BRA room5_rest
        bra room5_rest

; ---- cook_throw: obj10의 던지기 단계(+2) 처리
cook_throw:
        ; B086 LDX #obj10_ix
        ldx #<(obj10_ix)
        stx z:rX
        ldx #>(obj10_ix)
        stx z:rX+1
        ; B089 LDY #cook_throw_tbl
        ldx #<(cook_throw_tbl)
        stx z:rY
        ldx #>(cook_throw_tbl)
        stx z:rY+1
        ; B08D LDA <<-$0E,X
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
        ; B08F LSLA
        asl a
        ; B090 JMP [A,Y]
        tax
        jmp (T_B090,x)

; ---- cook_move: obj10의 좌우 왕복. 속도는 마친 바퀴 수로 정한다
cook_move:
        ; B092 BSR cook_turn ; 끝에 닿으면 방향 전환
        jsr cook_turn
        ; B094 LDU #cook_speed_tbl ; 마친 바퀴 수별 속도
        ldx #<(cook_speed_tbl)
        stx z:rU
        ldx #>(cook_speed_tbl)
        stx z:rU+1
        ; B097 LDA <loops_done ; 마친 바퀴 수, 최대 3
        lda a:loops_done
        ; B099 CMPA #$03
        cmp #$03
        ; B09B BLS cook_move_speed
        bcc cook_move_speed
        beq cook_move_speed
        ; B09D LDA #$03 ; 네 단계까지만
        lda #$03
cook_move_speed:
        ; B09F LSLA
        asl a
        ; B0A0 LDD A,U ; 16비트 속도
        tay
        lda (rU),y
        tax
        iny
        lda (rU),y
        sta z:rB
        txa
        ; B0A2 TST <<3,X ; +$13: 0 = 오른쪽, 아니면 왼쪽
        ldy #3
        tax
        lda (rX),y
        sax
        ; B0A4 BEQ cook_move_add
        beq cook_move_add
        ; B0A6 COMA  ; 왼쪽이면 부호를 바꾼다
        eor #$FF
        ; B0A7 COMB
        tax
        lda z:rB
        eor #$FF
        sta z:rB
        sax
        ; B0A8 ADDD #$0001 ; 2의 보수
        tax
        clc
        lda z:rB
        adc #$01
        sta z:rB
        txa
        adc #$00
cook_move_add:
        ; B0AB ADDD <<-$0C,X ; X 갱신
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
        ; B0AD STD <<-$0C,X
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
        ; B0AF STA <$1C,X ; 두 번째 스프라이트도 같은 X
        ldy #28
        sta (rX),y
cook_move_ret:
        ; B0B2 RTS
        rts

; ---- cook_turn: 왕복 범위 X = $64-$9C의 끝에서 방향을 뒤집는다
cook_turn:
        ; B0B3 LDA <<-$0C,X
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
        ; B0B5 LDB <<3,X ; 지금 방향
        tax
        ldy #3
        lda (rX),y
        sta z:rB
        sax
        ; B0B7 BNE cook_turn_left
        bne cook_turn_left
        ; B0B9 CMPA #$9C ; 오른쪽 끝
        cmp #$9C
        ; B0BB BCS cook_move_ret ; 아직 끝이 아니다
        bcc cook_move_ret
        ; B0BD STA <<3,X ; 0이 아닌 값 = 왼쪽으로
        ldy #3
        sta (rX),y
        ; B0BF RTS
        rts
cook_turn_left:
        ; B0C0 CMPA #$64 ; 왼쪽 끝
        cmp #$64
        ; B0C2 BHI cook_move_ret ; 아직 끝이 아니다
        beq L510_
        bcs cook_move_ret
L510_:
        ; B0C4 CLR <<3,X ; 오른쪽으로
        ldy #3
        cla
        sta (rX),y
        ; B0C6 RTS
        rts
