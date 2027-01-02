; CODE0: 아케이드 코드 AE03 - B06B 를 옮긴 것(원본: src/main/enemy_rooms.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- room2_obj1: 방 2에서 평상시의 obj1. 장애물을 돌아 주인공을 쫓는다
room2_obj1:
        ; AE03 LDX #obj1_ix
        ldx #<(obj1_ix)
        stx z:rX
        ldx #>(obj1_ix)
        stx z:rX+1
        ; AE06 LDA <<-$10,X ; 사용 중인가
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
        ; AE08 BEQ enemy_idle ; 아직 나오지 않음
        beq enemy_idle
        ; AE0A LDA <<-$0F,X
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
        ; AE0C CMPA #$0A ; 쓰러진 상태인가
        cmp #$0A
        ; AE0E LBEQ enemy_down ; 일어나기 처리
        bne *+5
        jmp enemy_down
        ; AE12 LDA <$12,X ; +$22 비트 0 = 박치기를 맞아 비틀거리는 중
        ldy #18
        lda (rX),y
        ; AE15 BITA #$01
        bit #$01
        ; AE17 BNE enemy_idle ; 비틀거리면 제자리
        bne enemy_idle
        ; AE19 JMP chase_step ; 주인공 추적(6프레임마다 방향 결정)
        jmp chase_step

; ---- room2_dancers: 춤추는 객체의 이동과 애니메이션
room2_dancers:
        ; AE1C JSR dancer_kick ; 객체 3-11의 회전 이동과 주인공 붙잡기
        jsr far_s_dancer_kick
        ; AE1F LDX #obj13_ix
        ldx #<(obj13_ix)
        stx z:rX
        ldx #>(obj13_ix)
        stx z:rX+1
        ; AE22 LDA #$01 ; obj13 하나
        lda #$01
        ; AE24 BSR step_objs
        jsr step_objs
        ; AE26 LDX #obj3_ix
        ldx #<(obj3_ix)
        stx z:rX
        ldx #>(obj3_ix)
        stx z:rX+1
        ; AE29 LDA #$09 ; 객체 3부터 아홉 개
        lda #$09
        ; AE2B JSR step_objs
        jsr step_objs
enemy_idle:
        ; AE2E RTS
        rts

; ---- enter_spawn: 등장 2단계. 문 자리에 obj1을 만든다
enter_spawn:
        ; AE39 DEC <<$0B,X
        ldy #11
        lda (rX),y
        dec a
        sta (rX),y
        ; AE3B BNE enemy_idle ; 아직 문이 열리는 중
        bne enemy_idle
        ; AE3D JSR spawn_chaser ; 문 위치에 추적자 만들기
        jsr far_s_spawn_chaser
        ; AE40 LDA #$20 ; $20프레임 서 있는다
        lda #$20
        ; AE42 BRA enter_next
        jmp enter_next

; ---- room2_patrol: 방 2의 obj13. 두 지점 ($58,$9C)와 ($A8,$9C)를 오가다가 주인공이 가까이 오면 쫓는다
; 주인공 Y가 난이도별 경계보다 위이거나 방에 오래 있으면 추적으로 바뀐다.
room2_patrol:
        ; AE66 LDD room_timer ; 방에 머문 시간
        ldx a:room_timer+1
        stx z:rB
        lda a:room_timer
        ; AE69 CMPD #$2007 ; 약 2분 15초
        cmp #$20
        bne L500_
        ldx z:rB
        cpx #$07
L500_:
        ; AE6D BCS room2_patrol_state ; 아직 시간 전
        bcc room2_patrol_state
        ; AE6F LDX #obj1_ix ; 그 뒤로는 추적자 1도 최고 속도
        ldx #<(obj1_ix)
        stx z:rX
        ldx #>(obj1_ix)
        stx z:rX+1
        ; AE72 JSR set_max_speed
        jsr set_max_speed
        ; AE75 LDX #obj13_ix ; obj13도 최고 속도
        ldx #<(obj13_ix)
        stx z:rX
        ldx #>(obj13_ix)
        stx z:rX+1
        ; AE78 JSR set_max_speed
        jsr set_max_speed
room2_patrol_state:
        ; AE7B LDX #obj13_ix
        ldx #<(obj13_ix)
        stx z:rX
        ldx #>(obj13_ix)
        stx z:rX+1
        ; AE7E LDA <<-$0F,X ; 객체 상태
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
        ; AE80 CMPA #$0A ; 쓰러진 상태
        cmp #$0A
        ; AE82 LBEQ enemy_down ; 일어나기 처리
        bne *+5
        jmp enemy_down
        ; AE86 LDD room_timer
        ldx a:room_timer+1
        stx z:rB
        lda a:room_timer
        ; AE89 CMPD #$2002 ; 시간이 넘으면 순찰하지 않고
        cmp #$20
        bne L501_
        ldx z:rB
        cpx #$02
L501_:
        ; AE8D LBHI chase_greedy ; 계속 추적
        beq L502_
        bcc *+5
        jmp chase_greedy
L502_:
        ; AE91 LDB #$03 ; 항목 3 = 추적을 시작하는 Y 경계
        ldx #$03
        stx z:rB
        ; AE93 LDY #level_tbl_room2 ; 방 2의 난이도 표
        ldx #<(level_tbl_room2)
        stx z:rY
        ldx #>(level_tbl_room2)
        stx z:rY+1
        ; AE97 JSR level_param
        jsr level_param
        ; AE9A CMPB obj0_y ; 주인공이 경계보다 위에 있으면
        ldx z:rB
        cpx a:obj0_y
        ; AE9D LBCS chase_greedy ; 추적
        bcs *+5
        jmp chase_greedy
        ; AEA1 LDA patrol_leg ; 지금 향하는 지점
        lda a:patrol_leg
        ; AEA4 BNE room2_patrol_right ; 1이면 오른쪽 지점으로
        bne room2_patrol_right
        ; AEA6 LDA <<-3,X ; 방향이 바뀌는지 알기 위해 이전 방향 보관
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
        ; AEA8 PSHS A
        pha
        ; AEAA LDD #$589C ; 왼쪽 순찰 지점
        ldx #$9C
        stx z:rB
        lda #$58
        ; AEAD STD <chase_x
        sta a:chase_x
        ldx z:rB
        stx a:chase_x+1
        ; AEAF JSR aim_target ; 목표 방향과 구간 계산
        jsr aim_target
        ; AEB2 JSR choose_dir ; 장애물을 피해 방향 결정
        jsr far_s_choose_dir
        ; AEB5 PULS A
        pla
        ; AEB7 JSR move_new_dir ; 그 방향으로 이동
        jsr move_new_dir
        ; AEBA LDA <<-$0C,X ; 지점에 닿았는지: X는 8픽셀 안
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
        ; AEBC SUBA #$58 ; 왼쪽 지점의 X
        sec
        sbc #$58
        ; AEBE ADDA #$08
        clc
        adc #$08
        ; AEC0 CMPA #$10
        cmp #$10
        ; AEC2 BHI room2_patrol_ret
        beq L503_
        bcs room2_patrol_ret
L503_:
        ; AEC4 LDA <<-$0A,X ; Y는 4픽셀 안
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
        ; AEC6 SUBA #$9C ; 순찰 지점의 Y
        sec
        sbc #$9C
        ; AEC8 ADDA #$04
        clc
        adc #$04
        ; AECA CMPA #$08
        cmp #$08
        ; AECC BHI room2_patrol_ret ; 아직 멀다
        beq L504_
        bcs room2_patrol_ret
L504_:
        ; AECE INC patrol_leg ; 다음은 오른쪽 지점
        inc a:patrol_leg
room2_patrol_ret:
        ; AED1 RTS
        rts
room2_patrol_right:
        ; AED2 LDA <<-3,X ; 이전 방향 보관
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
        ; AED4 PSHS A
        pha
        ; AED6 LDD #$A89C ; 오른쪽 순찰 지점
        ldx #$9C
        stx z:rB
        lda #$A8
        ; AED9 STD <chase_x
        sta a:chase_x
        ldx z:rB
        stx a:chase_x+1
        ; AEDB JSR aim_target ; 목표 방향과 구간 계산
        jsr aim_target
        ; AEDE JSR choose_dir ; 장애물을 피해 방향 결정
        jsr far_s_choose_dir
        ; AEE1 PULS A
        pla
        ; AEE3 JSR move_new_dir ; 그 방향으로 이동
        jsr move_new_dir
        ; AEE6 LDA <<-$0C,X ; 지점에 닿았는지: X는 8픽셀 안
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
        ; AEE8 SUBA #$A8 ; 오른쪽 지점의 X
        sec
        sbc #$A8
        ; AEEA ADDA #$08
        clc
        adc #$08
        ; AEEC CMPA #$10
        cmp #$10
        ; AEEE BHI enemies_ret
        beq L505_
        bcs enemies_ret
L505_:
        ; AEF0 LDA <<-$0A,X ; Y는 4픽셀 안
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
        ; AEF2 SUBA #$9C ; 순찰 지점의 Y
        sec
        sbc #$9C
        ; AEF4 ADDA #$04
        clc
        adc #$04
        ; AEF6 CMPA #$08
        cmp #$08
        ; AEF8 BHI enemies_ret ; 아직 멀다
        beq L506_
        bcs enemies_ret
L506_:
        ; AEFA CLR patrol_leg ; 다음은 왼쪽 지점
        stz a:patrol_leg
enemies_ret:
        ; AEFD RTS
        rts

; ---- room3_enemies: 방 3(복도)의 적. 방 1과 같은 구성이고 길 표만 좌우가 바뀐다
room3_enemies:
        ; AEFE JSR hall_thrower ; 문에서 나타나 던지는 적(객체 2, 3)
        jsr hall_thrower
        ; AF01 LDX #obj1_ix
        ldx #<(obj1_ix)
        stx z:rX
        ldx #>(obj1_ix)
        stx z:rX+1
        ; AF04 LDU #room3_enter_tbl ; 추적자 1의 단계별 처리
        ldx #<(room3_enter_tbl)
        stx z:rU
        ldx #>(room3_enter_tbl)
        stx z:rU+1
        ; AF07 LDA <enter_step ; 등장 단계
        lda a:enter_step
        ; AF09 LSLA
        asl a
        ; AF0A JSR [A,U]
        tax
        jsr JT_AF0A
        ; AF0C LDA obj13_frozen ; 연출로 멈춰 있는 동안은 쉰다
        lda a:obj13_frozen
        ; AF0F BNE enemies_ret
        bne enemies_ret
        ; AF11 JMP room3_chaser2 ; 추적자 2
        jmp room3_chaser2

; ---- room3_obj1: 방 3에서 평상시의 obj1
room3_obj1:
        ; AF14 TST obj1_frozen ; 멈춤 표시
        ldx a:obj1_frozen
        ; AF17 BNE enemies_ret
        bne enemies_ret
        ; AF19 JMP corridor3_obj1 ; 복도 추적
        jmp corridor3_obj1

; ---- room4_obj1: 방 4와 5에서 평상시의 obj1. 던지기를 겸한 추적
room4_obj1:
        ; AF3A LDX #obj1_ix
        ldx #<(obj1_ix)
        stx z:rX
        ldx #>(obj1_ix)
        stx z:rX+1
        ; AF3D LDD room_timer ; 방에 머문 시간
        ldx a:room_timer+1
        stx z:rB
        lda a:room_timer
        ; AF40 CMPD #$2001 ; $2001프레임을 넘으면
        cmp #$20
        bne L507_
        ldx z:rB
        cpx #$01
L507_:
        ; AF44 BCS room4_obj1_throw ; 아직 시간 전
        bcc room4_obj1_throw
        ; AF46 BSR set_max_speed ; 세 추적자 모두 최고 속도
        jsr set_max_speed
        ; AF48 LDX #obj9_ix
        ldx #<(obj9_ix)
        stx z:rX
        ldx #>(obj9_ix)
        stx z:rX+1
        ; AF4B JSR set_max_speed
        jsr set_max_speed
        ; AF4E LDX #obj13_ix
        ldx #<(obj13_ix)
        stx z:rX
        ldx #>(obj13_ix)
        stx z:rX+1
        ; AF51 JSR set_max_speed ; 이때 X는 obj13에 남는다
        jsr set_max_speed
room4_obj1_throw:
        ; AF54 LDA <<-$10,X ; ? 시간이 지난 뒤에는 obj1이 아니라 obj13의 사용 여부를 보게 된다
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
        ; AF56 BEQ enemies_ret
        beq enemies_ret
        ; AF58 JSR update_throw ; 던지기 처리(객체 sub0)
        jsr update_throw
        ; AF5B LDX #obj1_ix
        ldx #<(obj1_ix)
        stx z:rX
        ldx #>(obj1_ix)
        stx z:rX+1
        ; AF5E LDA <<-$0F,X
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
        ; AF60 CMPA #$0A ; 쓰러진 상태
        cmp #$0A
        ; AF62 LBEQ enemy_down ; 일어나기 처리
        bne *+5
        jmp enemy_down
        ; AF66 LDA throwing ; 던지는 자세 중
        lda a:throwing
        ; AF69 BEQ chase_active ; 아니면 추적
        beq chase_active
        ; AF6B RTS
        rts

; ---- chase_player: 장애물을 돌아 주인공을 쫓는 기본 추적
; X = 객체+$10. 3프레임마다 방향을 정한다. +$26이 0이 아니면 단순 추적(chase_greedy)을 쓴다.
chase_player:
        ; AF79 LDA <<-$10,X ; 없는 객체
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
        ; AF7B BEQ move_ret
        bne *+5
        jmp move_ret
        ; AF7D LDA <<-$0F,X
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
        ; AF7F CMPA #$0A ; 쓰러진 상태
        cmp #$0A
        ; AF81 LBEQ enemy_down ; 일어나기 처리
        bne *+5
        jmp enemy_down
chase_active:
        ; AF85 LDA <$12,X ; 비틀거리는 중이면 멈춤
        ldy #18
        lda (rX),y
        ; AF88 BITA #$01
        bit #$01
        ; AF8A BNE move_ret ; 제자리
        beq *+5
        jmp move_ret
        ; AF8C LDA <$16,X ; 추적 방식
        ldy #22
        lda (rX),y
        ; AF8F BEQ chase_smart
        beq chase_smart
        ; AF91 JMP chase_greedy ; 단순 추적
        jmp chase_greedy
chase_smart:
        ; AF94 DEC <<-$0D,X ; 방향 결정까지 남은 프레임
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
        ; AF96 BNE move_same_dir ; 이번 프레임은 가던 대로
        beq *+5
        jmp move_same_dir
        ; AF98 LDA #$03 ; 3프레임마다
        lda #$03
        ; AF9A STA <<-$0D,X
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
        ; AF9C LDA <<-3,X ; 이전 방향 보관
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
        ; AF9E PSHS A
        pha
        ; AFA0 LDA obj0_x ; 목표 = 주인공
        lda a:obj0_x
        ; AFA3 LDB obj0_y
        ldx a:obj0_y
        stx z:rB
chase_to_point:
        ; AFA6 STD <chase_x ; 목표 좌표 저장
        sta a:chase_x
        ldx z:rB
        stx a:chase_x+1
        ; AFA8 JSR aim_target ; 목표 방향과 구간 계산
        jsr aim_target
        ; AFAB JSR choose_dir ; 장애물을 피해 방향 결정
        jsr far_s_choose_dir
chase_apply:
        ; AFAE PULS A ; A = 이전 방향
        pla

; ---- move_new_dir: 새 방향(-3,X)과 이전 방향(A)으로 이동 루틴을 부른다
; 방향이 바뀌면 -3,X를 이전 값으로 되돌려 두어 이동 루틴이 변화를 알아채고 그림을 바꾸게 한다.
move_new_dir:
        ; AFB0 CMPA <<-3,X ; 방향이 그대로인가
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
        ; AFB2 BEQ move_dir ; 그대로면 바로 이동
        beq move_dir
        ; AFB4 TFR A,B
        sta z:rB
        ; AFB6 LDA <<-3,X ; A = 새 방향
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
        ; AFB8 STB <<-3,X ; 이전 방향으로 되돌려 둔다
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
        lda z:rB
        sta (rP)
        sax
move_dir:
        ; AFBA LDU #dir_to_pad ; 방향 번호를 조이스틱 비트로
        ldx #<(dir_to_pad)
        stx z:rU
        ldx #>(dir_to_pad)
        stx z:rU+1
        ; AFBD LDB A,U ; 2 오른쪽, 8 아래, 1 왼쪽, 4 위
        tay
        lda (rU),y
        sta z:rB
        ; AFBF JSR move_by_pad ; 이동, 벽 처리, 애니메이션
        jsr move_by_pad
move_ret:
        ; AFC2 RTS
        rts
move_same_dir:
        ; AFC3 LDA <<-3,X ; 결정하지 않는 프레임은 가던 대로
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
        ; AFC5 BRA move_dir
        bra move_dir

; ---- move_above_player: 주인공 위쪽 지점을 목표로 이동. 그 지점이 막혔으면 곧장 추적
move_above_player:
        ; AFEF LDA obj0_x
        lda a:obj0_x
        ; AFF2 LDB obj0_y ; $16픽셀 위
        ldx a:obj0_y
        stx z:rB
        ; AFF5 ADDB #$16
        tax
        lda z:rB
        clc
        adc #$16
        sta z:rB
        sax
        ; AFF7 JSR point_blocked ; 갈 수 있는 곳인가
        jsr point_blocked
        ; AFFA LBCS chase_player ; 막혔으면 기본 추적
        bcc *+5
        jmp chase_player
        ; AFFE LDA <<-$0F,X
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
        ; B000 CMPA #$0A ; 쓰러진 상태
        cmp #$0A
        ; B002 BEQ enemy_down ; 일어나기 처리
        beq enemy_down
        ; B004 LDA <<-3,X ; 이전 방향 보관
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
        ; B006 PSHS A
        pha
        ; B008 LDD <probe_x ; 검사했던 점이 목표
        ldx a:probe_x+1
        stx z:rB
        lda a:probe_x
        ; B00A BRA chase_to_point ; 그 점을 향해 추적
        jmp chase_to_point

; ---- enemy_down: 쓰러진 적(+1 = $0A). 시간이 다 되면 일어난다
enemy_down:
        ; B018 DEC <<-$0D,X ; 누워 있는 시간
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
        ; B01A BNE enemy_down_step ; 아직 누워 있다
        beq *+5
        jmp enemy_down_step
        ; B01C CLR <<-$0F,X ; 평상시로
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
        ; B01E CLR <<-4,X ; 새 그림부터 시작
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
        ; B020 LDB <<-$0C,X ; 두 번째 스프라이트를 다시 몸 위로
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
        sta z:rB
        ; B022 STB <$1C,X
        lda z:rB
        ldy #28
        sta (rX),y
        ; B025 LDB <<-$0A,X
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
        ; B027 ADDB #$10 ; 16픽셀 위
        lda z:rB
        clc
        adc #$10
        sta z:rB
        ; B029 STB <$1E,X
        lda z:rB
        ldy #30
        sta (rX),y
        ; B02C LDB <<-3,X ; 가던 방향의 걷는 그림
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
        ; B02E JSR set_walk_anim
        jsr set_walk_anim
        ; B031 LDA <<-$0A,X ; 두 번째 스프라이트 Y를 다시 맞춘다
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
        ; B033 ADDA #$10
        clc
        adc #$10
        ; B035 STA <$1E,X
        ldy #30
        sta (rX),y
        ; B038 INC <<-$0D,X ; 다음 프레임에 방향 결정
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
        ; B03A RTS
        rts
enemy_down_step:
        ; B03B JSR anim_step ; 쓰러지는 애니메이션
        jsr anim_step
        ; B03E LDA <$12,X ; +$22 비트 1이 켜진 경우에만
        ldy #18
        lda (rX),y
        ; B041 BITA #$02
        bit #$02
        ; B043 BEQ enemy_down_ret ; 옆으로 눕는 처리가 필요 없다
        beq enemy_down_ret
        ; B045 LDU <<-6,X ; 다음에 쓸 그림 데이터
        tax
        clc
        lda z:rX
        adc #<(-6)
        sta z:rP
        lda z:rX+1
        adc #>(-6)
        sta z:rP+1
        txa
        lda (rP)
        sta z:rU+1
        ldy #1
        lda (rP),y
        sta z:rU
        ; B047 LDA <<3,U
        ldy #3
        lda (rU),y
        ; B049 BITA #$80 ; 비트 7 = 마지막 그림(되돌아가는 프레임)
        bit #$80
        ; B04B BEQ enemy_down_ret ; 아직 넘어지는 중
        beq enemy_down_ret
        ; B04D LDA <<-$0C,X ; 누운 그림: 두 번째 스프라이트를 옆으로 16픽셀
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
        ; B04F ADDA #$10
        clc
        adc #$10
        ; B051 STA <$1C,X
        ldy #28
        sta (rX),y
        ; B054 LDB <<-$0A,X ; Y는 같은 높이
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
        ; B056 STB <$1E,X
        lda z:rB
        ldy #30
        sta (rX),y
enemy_down_ret:
        ; B059 RTS
        rts

; ---- chase_greedy: 6픽셀 앞만 살피며 쫓는 단순 추적. 8프레임마다 방향을 정한다
chase_greedy:
        ; B05A DEC <<-$0D,X ; 방향 결정까지 남은 프레임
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
        ; B05C LBNE move_same_dir ; 가던 대로
        beq *+5
        jmp move_same_dir
        ; B060 LDA #$08 ; 8프레임마다
        lda #$08
        ; B062 STA <<-$0D,X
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
        ; B064 LDA <<-3,X ; 이전 방향 보관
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
        ; B066 PSHS A
        pha
        ; B068 JSR greedy_dir ; 방향 결정
        jsr greedy_dir
        ; B06B JMP chase_apply ; 이동
        jmp chase_apply
