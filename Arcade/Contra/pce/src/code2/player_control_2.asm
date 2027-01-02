; CODE2: 아케이드 코드 8B47 - 9086 를 옮긴 것(원본: src/main/player_control.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 통로 스테이지를 뺀 모든 스테이지의 보통 플레이; 스테이지 끝 걷기도 만들어 낸 입력으로 여기에 들어온다.
player_normal:
        ; 8B47 JSR player_bottom_flag ; 그림 아래쪽에서 +$21 = 1
        jsr player_bottom_flag
        ; 8B4A CLR <$1D,X ; 이 프레임에는 아직 쏘지 않음
        ldy #29
        cla
        sta (rX),y
        ; 8B4D LDA <<-3,X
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
        ; 8B4F ANDA #$0F
        and #$0F
        ; 8B51 STA <$1A,X ; 이 프레임 전의 방향, 총 회전에 필요
        ldy #26
        sta (rX),y
        ; 8B54 LDA <$17,X
        ldy #23
        lda (rX),y
        ; 8B57 BEQ loc_8B6D ; 총이 이미 원하는 방향을 향한다
        beq loc_8B6D
        ; 8B59 LDA <frame_count
        lda a:frame_count
        ; 8B5B ANDA #$07 ; 8프레임마다 한 단계 돈다
        and #$07
        ; 8B5D BNE loc_8B6D
        bne loc_8B6D
        ; 8B5F DEC <$17,X
        ldy #23
        lda (rX),y
        dec a
        sta (rX),y
        ; 8B62 LDA <$18,X
        ldy #24
        lda (rX),y
        ; 8B65 ADDA <$19,X ; 각도 32 개 중 하나, 위나 아래로
        clc
        ldy #25
        adc (rX),y
        ; 8B68 ANDA #$1F
        and #$1F
        ; 8B6A STA <$18,X
        ldy #24
        sta (rX),y
loc_8B6D:
        ; 8B6D LDU #player_state_table
        ldx #<(player_state_table)
        stx z:rU
        ldx #>(player_state_table)
        stx z:rU+1
        ; 8B70 LDA <<-$0F,X ; 상태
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
        ; 8B72 LSLA
        asl a
        ; 8B73 JMP [A,U]
        tax
        inx
        inx
        jmp (T_8B73,x)

; 이동(b6:632E) 뒤: 아래 경계에서 죽음, 그다음 발밑의 맵 코드에 반응한다.
player_after_move:
        ; 8EE8 LDA <<3,X
        ldy #3
        lda (rX),y
        ; 8EEA ASRA
        cmp #$80
        ror a
        ; 8EEB LBCS obj_animate ; 위 경계보다 위: 검사 없음
        bcc *+5
        jmp obj_animate
        ; 8EEF LDA <<-$0A,X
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
        ; 8EF1 CMPA #$E0 ; $E0 보다 아래 = 그림 밖으로 떨어짐
        cmp #$E0
        ; 8EF3 BLS loc_8EFF
        bcc loc_8EFF
        beq loc_8EFF
        ; 8EF5 LDA boss_dead
        lda a:boss_dead
        ; 8EF8 LBEQ player_kill ; 예: 죽는다, 스테이지가 끝난 경우는 제외
        bne *+5
        jmp player_kill
        ; 8EFC JMP obj_animate
        jmp obj_animate
loc_8EFF:
        ; 8EFF LDA <$1F,X
        ldy #31
        lda (rX),y
        ; 8F02 LBNE player_on_platform ; 발판 물체가 나르는 중
        beq *+5
        jmp player_on_platform
player_floor_test:
        ; 8F06 LDA <<-$0C,X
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
        ; 8F08 ADDA #$10 ; 몸의 중간
        clc
        adc #$10
        ; 8F0A LDB <<-$0A,X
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
        ; 8F0C ADDB #$20 ; 발
        tax
        lda z:rB
        clc
        adc #$20
        sta z:rB
        sax
        ; 8F0E STD <tmp54
        sta z:tmp54
        ldx z:rB
        stx z:tmp54+1
        ; 8F10 JSR map_type_at
        jsr map_type_at
        ; 8F13 BNE loc_8F1A ; 맵이 우선
        bne loc_8F1A
        ; 8F15 LDD <tmp54
        ldx z:tmp54+1
        stx z:rB
        lda z:tmp54
        ; 8F17 JSR platform_find ; 아니면 적 물체, 0 = 없음
        jsr platform_find
loc_8F1A:
        ; 8F1A STA <$2F,X ; 코드를 기억한다
        ldy #47
        sta (rX),y
        ; 8F1D LSLA
        asl a
        ; 8F1E LDU #floor_code_table
        ldx #<(floor_code_table)
        stx z:rU
        ldx #>(floor_code_table)
        stx z:rU+1
        ; 8F21 JMP [A,U]
        tax
        jmp (T_8F21,x)

; 코드 0: 떨어지기 시작.
floor_air:
        ; 8F33 CLR <$23,X ; 스테이지로 떨어져 들어오다 빈 공중에 이르렀다: 이제부터 바닥이 유효
        ldy #35
        cla
        sta (rX),y
player_in_air:
        ; 8F36 LDA ,X
        lda (rX)
        ; 8F38 BMI loc_8F3C ; 아직 올라가는 중
        bmi loc_8F3C
        ; 8F3A CLR <<9,X ; 내려가는 중: 착지할 수 있다
        ldy #9
        cla
        sta (rX),y
loc_8F3C:
        ; 8F3C JSR obj_animate
        jsr obj_animate
        ; 8F3F LDA <<-$0F,X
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
        ; 8F41 CMPA #$01
        cmp #$01
        ; 8F43 BNE loc_8F46 ; 이미 공중
        bne loc_8F46
        ; 8F45 RTS
        rts
loc_8F46:
        ; 8F46 LDA #$01
        lda #$01
        ; 8F48 LDB <<-3,X ; 가장자리를 넘어 걸었다: 보는 방향으로 프레임당 1픽셀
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
        lda (rP)
        sta z:rB
        sax
        ; 8F4A BMI loc_8F4E
        bmi loc_8F4E
        ; 8F4C LDA #$FF
        lda #$FF
loc_8F4E:
        ; 8F4E CLRB
        stz z:rB
        ; 8F4F STD <<-2,X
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
        ; 8F51 CLRA
        cla
        ; 8F52 STD ,X ; 낙하는 속도 0으로 시작
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y

; 회전 애니메이션을 하는 상태 1.
player_fall:
        ; 8F54 LDA #$01
        lda #$01
        ; 8F56 STA <<9,X ; +9 = 1, 발이 빈 칸 위에 올 때까지 바닥을 무시한다. 단순 낙하에는 버그: 첫 프레임에 되돌아서면 턱을 뚫고 가라앉는다(analysis/bugs/player.md)
        ldy #9
        sta (rX),y
        ; 8F58 STA <<-$0F,X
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
        ; 8F5A LDU #player_body_jump ; 점프 애니메이션, 몸통만
        ldx #<(player_body_jump)
        stx z:rU
        ldx #>(player_body_jump)
        stx z:rU+1
        ; 8F5D JMP script_set_body
        jmp script_set_body
player_land:
        ; 8F72 LDA <<9,X
        ldy #9
        lda (rX),y
        ; 8F74 LBNE obj_animate ; 올라가는 중: 아래에서 바닥을 통과한다
        beq *+5
        jmp obj_animate
        ; 8F78 JSR player_fit_floor ; 발을 정확히 바닥에 맞춘다
        jsr far_s_player_fit_floor
player_landed:
        ; 8F7B CLR <$23,X
        ldy #35
        cla
        sta (rX),y
        ; 8F7E CLR <<-$0F,X ; 상태 0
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
        clc
        ; 8F80 LDB #$05 ; 소리: 착지
        ldx #$05
        stx z:rB
        ; 8F82 JSR sound_request
        jsr sound_request
        ; 8F85 LDA #$03 ; 자세를 3프레임 고정
        lda #$03
        ; 8F87 STA <$1E,X
        ldy #30
        sta (rX),y
        ; 8F8A LDU #player_landing ; 착지 그림
        ldx #<(player_landing)
        stx z:rU
        ldx #>(player_landing)
        stx z:rU+1
        ; 8F8D JMP script_set_body
        jmp script_set_body

; 코드 2: 물.
floor_water:
        ; 8FC8 LDA boss_dead
        lda a:boss_dead
        ; 8FCB BNE loc_8FFA ; 스테이지 끝남: 헤엄치지 않고 뛰어넘는다
        bne loc_8FFA
        ; 8FCD LDU #floor_water_table
        ldx #<(floor_water_table)
        stx z:rU
        ldx #>(floor_water_table)
        stx z:rU+1
        ; 8FD0 LDA <<-$0F,X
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
        ; 8FD2 LSLA
        asl a
        ; 8FD3 JMP [A,U]
        tax
        jmp (T_8FD3,x)
loc_8FFA:
        ; 8FFA LDA <<-$0F,X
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
        ; 8FFC CMPA #$01
        cmp #$01
        ; 8FFE BEQ floor_step ; 점프 중: 코드 5처럼
        beq floor_step
        ; 9000 LDD #$FF00 ; 오른쪽으로 뛰어내린다: 옆으로 1픽셀, 위로 2픽셀
        stz z:rB
        lda #$FF
        ; 9003 STD <<-2,X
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
        ; 9005 LDA #$FE
        lda #$FE
        ; 9007 STD ,X
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        ; 9009 LDA #$01
        lda #$01
        ; 900B STA <<-$0F,X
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
        ; 900D LDU #player_body_jump ; 점프 애니메이션
        ldx #<(player_body_jump)
        stx z:rU
        ldx #>(player_body_jump)
        stx z:rU+1
        ; 9010 JMP script_set_body
        jmp script_set_body

; 코드 3: 벽. 좌우 이동을 되돌리고 다시 검사한다.
; 버그, 증명됨: 검사가 제한 없이 되풀이된다. 위에서 벽 속으로 가라앉으면 이전 위치도 벽이다: 워치독이 기계를 리셋할 때까지 무한 반복(스테이지 6, 거리 2F8 에서 관찰; analysis/bugs/player.md).
floor_wall:
        ; 9013 LDA <$23,X
        ldy #35
        lda (rX),y
        ; 9016 LBNE player_in_air ; 아직 스테이지로 떨어져 들어오는 중
        beq *+5
        jmp player_in_air
        ; 901A LDD <<6,X ; 이전 좌우 위치(이전 높이 바이트가 소수부가 된다)
        ldy #7
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; 901C SUBA <scroll_dy ; 스크롤을 뺀다
        sec
        sbc z:scroll_dy
        ; 901E STD <<-$0C,X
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
        lda z:rB
        ldy #1
        sta (rP),y
        ; 9020 JMP player_floor_test
        jmp player_floor_test

; 코드 5: 올라가는 중이 아니면 좌우 이동을 되돌리고 다시 검사한다, 많아야 한 번(+$34). 플레이 영역에 이 코드가 있는 맵은 없다; $8FFE 에서만 온다(스테이지를 깬 뒤 물로 점프).
floor_step:
        ; 9032 LDA <<9,X
        ldy #9
        lda (rX),y
        ; 9034 LBNE obj_animate ; 올라가는 중: 무시
        beq *+5
        jmp obj_animate
        ; 9038 LDD <<6,X ; 이전 좌우 위치
        ldy #7
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; 903A SUBA <scroll_dy
        sec
        sbc z:scroll_dy
        ; 903C STD <<-$0C,X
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
        lda z:rB
        ldy #1
        sta (rP),y
        ; 903E LDA <$34,X
        ldy #52
        lda (rX),y
        ; 9041 BNE loc_9049 ; 두 번째: 포기
        bne loc_9049
        ; 9043 INC <$34,X
        ldy #52
        lda (rX),y
        inc a
        sta (rX),y
        ; 9046 JMP player_floor_test ; 한 번 더 검사
        jmp player_floor_test
loc_9049:
        ; 9049 CLR <$34,X
        ldy #52
        cla
        sta (rX),y
        ; 904C JMP obj_animate
        jmp obj_animate

; 코드 7: 단단한 블록. 좌우 이동을 되돌리고, 올라가는 중이면 상하 이동도 되돌린다. 스테이지 6의 거리 DA3 에서 관찰: 격납고 벽에 대고 점프하면 거기서 멈춘다.
floor_block:
        ; 9057 LDA <$23,X
        ldy #35
        lda (rX),y
        ; 905A LBNE player_in_air ; 아직 스테이지로 떨어져 들어오는 중
        beq *+5
        jmp player_in_air
        ; 905E LDD <<6,X
        ldy #7
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; 9060 SUBA <scroll_dy
        sec
        sbc z:scroll_dy
        ; 9062 STD <<-$0C,X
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
        lda z:rB
        ldy #1
        sta (rP),y
        ; 9064 LDA ,X
        lda (rX)
        ; 9066 LBPL player_floor_test ; 떨어지는 중이거나 서 있음: 다시 검사
        bmi *+5
        jmp player_floor_test
        ; 906A LDD <<7,X ; 이전 높이
        ldy #8
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; 906C SUBA <scroll_dx
        sec
        sbc z:scroll_dx
        ; 906E STD <<-$0A,X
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
        lda z:rB
        ldy #1
        sta (rP),y
        ; 9070 JMP player_floor_test
        jmp player_floor_test

; 발판 물체 위에 서 있음(+$1F, $AFC1 이 설정).
player_on_platform:
        ; 9073 LDA <<-$0F,X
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
        ; 9075 BEQ loc_907C ; 이미 서 있다
        beq loc_907C
        ; 9077 CLR <<-$0F,X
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
        ; 9079 JMP player_landed ; 착지 소리와 그림
        jmp player_landed
loc_907C:
        ; 907C LDA <<-$0C,X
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
        ; 907E CMPA #$D8 ; 왼쪽 경계
        cmp #$D8
        ; 9080 BLS loc_9086
        bcs *+5
        jmp obj_animate
        bne *+5
        jmp obj_animate
        ; 9082 LDA #$D8
        lda #$D8
        ; 9084 STA <<-$0C,X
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
loc_9086:
        ; 9086 JMP obj_animate
        jmp obj_animate
