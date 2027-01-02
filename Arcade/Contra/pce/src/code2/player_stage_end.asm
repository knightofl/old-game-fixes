; CODE2: 아케이드 코드 9B54 - 9DB2 를 옮긴 것(원본: src/main/player_stage_end.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 죽는 중, 스테이지 끝, 보통 플레이 중에서 고른다. 입력: X = 플레이어 기록.
player_dispatch:
        ; 9B54 LDA <<-$0F,X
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
        ; 9B56 CMPA #$FF
        cmp #$FF
        ; 9B58 LBEQ player_st_dying ; 죽는 과정은 어떤 상황에서도 계속된다
        bne *+5
        jmp player_st_dying
        ; 9B5C LDA <$37,X
        ldy #55
        lda (rX),y
        ; 9B5F LBNE stage_end_run ; 스테이지 밖으로 걷기가 시작됨
        beq *+5
        jmp stage_end_run
        ; 9B63 LDA boss_dead
        lda a:boss_dead
        ; 9B66 LBEQ player_play ; 스테이지가 끝나지 않음
        bne *+5
        jmp player_play
        ; 9B6A LDA #$81 ; 활성, 맞지 않음
        lda #$81
        ; 9B6C STA <<-$10,X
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
        ; 9B6E LDA <<-$0F,X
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
        ; 9B70 CMPA #$01
        cmp #$01
        ; 9B72 LBEQ player_play_mode ; 공중: 점프를 먼저 마친다
        bne *+5
        jmp player_play_mode
        ; 9B76 JSR weapon_save ; 다음 스테이지를 위해 무기를 보관
        jsr far_s_weapon_save
        ; 9B79 INC <$37,X ; 단계 1
        ldy #55
        lda (rX),y
        inc a
        sta (rX),y
        ; 9B7C INC <$1E,X
        ldy #30
        lda (rX),y
        inc a
        sta (rX),y
        ; 9B7F LDU #stage_end_start_table
        ldx #<(stage_end_start_table)
        stx z:rU
        ldx #>(stage_end_start_table)
        stx z:rU+1
        ; 9B82 LDA <stage
        lda z:stage
        ; 9B84 LSLA  ; 스테이지 번호 x 2
        asl a
        ; 9B85 JMP [A,U]
        tax
        jmp (T_9B85,x)

; 스테이지 0: 만들어 낸 조이스틱 입력: 오른쪽으로 달리고, 그림에서 낮은 곳에 있으면 점프하고, 아래 경계 밑으로 가면 끝.
stage_end_run_right:
        ; 9BA1 LDA #$02 ; 오른쪽
        lda #$02
        ; 9BA3 LDB <<-$0A,X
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
        ; 9BA5 CMPB #$F8
        ldx z:rB
        cpx #$F8
        ; 9BA7 LBHI stage_end_done ; 그림 밖: 끝
        beq L318_
        bcc *+5
        jmp stage_end_done
L318_:
        ; 9BAB CMPB #$C0 ; 그림의 위쪽: 달리기만
        ldx z:rB
        cpx #$C0
        ; 9BAD BLS loc_9BB1
        bcc loc_9BB1
        beq loc_9BB1
        ; 9BAF LDA #$22 ; 오른쪽과 점프
        lda #$22
loc_9BB1:
        ; 9BB1 STA <cur_input
        sta z:cur_input
        ; 9BB3 STA <cur_input_prev ; 이전 입력으로도 넣어 새로 누른 것이 없게 한다
        sta z:cur_input_prev
        ; 9BB5 JMP player_normal ; 보통 플레이 루틴
        jmp player_normal

; 스테이지 3: 가운데($74-$75)로 달려가 점프하고, 내려오는 중에 끝난다.
stage_end_run_middle:
        ; 9BB8 LDA #$02 ; 오른쪽
        lda #$02
        ; 9BBA LDB <<-$0C,X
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
        ; 9BBC CMPB #$74
        ldx z:rB
        cpx #$74
        ; 9BBE BEQ loc_9BCF ; 가운데에 있음
        beq loc_9BCF
        ; 9BC0 CMPB #$75
        ldx z:rB
        cpx #$75
        ; 9BC2 BEQ loc_9BCF
        beq loc_9BCF
        ; 9BC4 BHI loc_9BC8 ; 가운데의 왼쪽
        beq L319_
        bcs loc_9BC8
L319_:
        ; 9BC6 LDA #$01 ; 왼쪽
        lda #$01
loc_9BC8:
        ; 9BC8 STA <cur_input
        sta z:cur_input
        ; 9BCA STA <cur_input_prev
        sta z:cur_input_prev
        ; 9BCC JMP player_normal
        jmp player_normal
loc_9BCF:
        ; 9BCF LDA #$20 ; 점프 버튼만
        lda #$20
        ; 9BD1 STA <cur_input ; 조이스틱을 대신한다
        sta z:cur_input
        ; 9BD3 STA <cur_input_prev
        sta z:cur_input_prev
        ; 9BD5 LDA ,X
        lda (rX)
        ; 9BD7 LBEQ player_normal ; 아직 공중이 아님
        bne *+5
        jmp player_normal
        ; 9BDB LBMI player_normal ; 올라가는 중
        bpl *+5
        jmp player_normal
        ; 9BDF LDA <<-$0A,X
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
        ; 9BE1 CMPA #$90
        cmp #$90
        ; 9BE3 LBLS player_normal ; 아직 높이 $90 보다 위
        bcs *+5
        jmp player_normal
        bne *+5
        jmp player_normal
        ; 9BE7 JMP stage_end_done
        jmp stage_end_done

; 걸어 나가기의 이후 프레임, 단계 +$37.
stage_end_run:
        ; 9C65 CMPA #$03
        cmp #$03
        ; 9C67 LBEQ stage_end_wait ; 3 = 끝, 다른 플레이어를 기다린다
        bne *+5
        jmp stage_end_wait
        ; 9C6B LDU #stage_end_run_table
        ldx #<(stage_end_run_table)
        stx z:rU
        ldx #>(stage_end_run_table)
        stx z:rU+1
        ; 9C6E LDA <stage
        lda z:stage
        ; 9C70 LSLA
        asl a
        ; 9C71 JMP [A,U]
        tax
        jmp (T_9C71,x)

; 통로: 그림 위쪽으로 걷는다; $9CB2 의 각 선에서 열리는 벽의 다음 그림을 요청한다.
stage_end_walking_away:
        ; 9C82 JSR weapon_save ; 무기는 매 프레임 저장된다
        jsr far_s_weapon_save
        ; 9C85 LDU #walk_away_lines
        ldx #<(walk_away_lines)
        stx z:rU
        ldx #>(walk_away_lines)
        stx z:rU+1
        ; 9C88 LDA walk_away_step
        lda a:walk_away_step
        ; 9C8B LEAU A,U
        clx
        tay
        bpl L324_
        dex
L324_:
        clc
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        ; 9C8D LDD <<-$0C,X ; 좌우
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
        ; 9C8F ADDD <<-2,X
        tax
        clc
        lda z:rX
        adc #<(-2)
        sta z:rP
        lda z:rX+1
        adc #>(-2)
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
        ; 9C91 STD <<-$0C,X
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
        ; 9C93 LDD <<-$0A,X ; 높이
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
        ; 9C95 ADDD ,X
        tax
        clc
        lda z:rB
        ldy #1
        adc (rX),y
        sta z:rB
        txa
        dey
        adc (rX),y
        ; 9C97 CMPA #$80
        cmp #$80
        ; 9C99 LBLS stage_end_done ; 먼 벽에 닿음: 끝
        bcs *+5
        jmp stage_end_done
        bne *+5
        jmp stage_end_done
        ; 9C9D STD <<-$0A,X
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
        ; 9C9F CMPA ,U
        cmp (rU)
        ; 9CA1 LBHI obj_animate ; 아직 선에 닿지 않음
        beq L325_
        bcc *+5
        jmp obj_animate
L325_:
        ; 9CA5 INC walk_away_step
        inc a:walk_away_step
        ; 9CA8 INC <maze_walk ; 다음 방 그림을 그린다
        inc z:maze_walk
        ; 9CAA LDA room_exit_heading
        lda a:room_exit_heading
        ; 9CAD STA <maze_dir ; 방향을 유지
        sta z:maze_dir
        ; 9CAF JMP obj_animate
        jmp obj_animate

; 보스 방: 단계 1은 경계로 달린다; 그 뒤 스테이지 2는 승강기를 타고 올라가고(단계 2), 스테이지 5는 끝난다.
stage_end_to_lift:
        ; 9CB6 LDA <$37,X
        ldy #55
        lda (rX),y
        ; 9CB9 CMPA #$02
        cmp #$02
        ; 9CBB BEQ stage_end_on_lift ; 타고 있음
        bne *+5
        jmp stage_end_on_lift
        ; 9CBD LDD #$10CE ; 스테이지 2 경계: 오른쪽 $10, 왼쪽 $CE
        ldx #$CE
        stx z:rB
        lda #$10
        ; 9CC0 STA <tmp54
        sta z:tmp54
        ; 9CC2 LDA <stage
        lda z:stage
        ; 9CC4 CMPA #$02
        cmp #$02
        ; 9CC6 BEQ loc_9CCD
        beq loc_9CCD
        ; 9CC8 LDD #$08E8 ; 스테이지 5: 오른쪽 $08, 왼쪽 $E8
        ldx #$E8
        stx z:rB
        lda #$08
        ; 9CCB STA <tmp54
        sta z:tmp54
loc_9CCD:
        ; 9CCD STB <tmp55
        ldx z:rB
        stx z:tmp55
        ; 9CCF LDA <<-2,X ; 달리는 방향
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
        ; 9CD1 BPL loc_9CE0
        bpl loc_9CE0
        ; 9CD3 LDD <<-2,X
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
        ; 9CD5 ADDD <<-$0C,X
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
        ; 9CD7 CMPA <tmp54
        cmp z:tmp54
        ; 9CD9 BLS loc_9CEE ; 오른쪽 경계에 닿음
        bcc loc_9CEE
        beq loc_9CEE
        ; 9CDB STD <<-$0C,X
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
        ; 9CDD JMP obj_animate
        jmp obj_animate
loc_9CE0:
        ; 9CE0 LDD <<-2,X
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
        ; 9CE2 ADDD <<-$0C,X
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
        ; 9CE4 CMPA <tmp55
        cmp z:tmp55
        ; 9CE6 BHI loc_9CEE ; 왼쪽 경계에 닿음
        beq L326_
        bcs loc_9CEE
L326_:
        ; 9CE8 STD <<-$0C,X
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
        ; 9CEA JMP obj_animate
        jmp obj_animate
loc_9CEE:
        ; 9CEE LDA <stage
        lda z:stage
        ; 9CF0 CMPA #$05
        cmp #$05
        ; 9CF2 LBEQ stage_end_done ; 스테이지 5: 끝
        bne *+5
        jmp stage_end_done
        ; 9CF6 INC <$37,X ; 단계 2
        ldy #55
        lda (rX),y
        inc a
        sta (rX),y
        ; 9CF9 LDU #lift_left_go ; 왼쪽 승강기
        ldx #<(lift_left_go)
        stx z:rU
        ldx #>(lift_left_go)
        stx z:rU+1
        ; 9CFC LDA <<-$0C,X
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
        ; 9CFE BMI loc_9D03
        bmi loc_9D03
        ; 9D00 LDU #lift_right_go ; 오른쪽 승강기
        ldx #<(lift_right_go)
        stx z:rU
        ldx #>(lift_right_go)
        stx z:rU+1
loc_9D03:
        ; 9D03 INC ,U ; 플레이어가 올라섰음을 승강기 물체에 알린다
        lda (rU)
        inc a
        sta (rU)
        ; 9D05 CLRA
        cla
        ; 9D06 LDB <<-3,X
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
        ; 9D08 BMI loc_9D0C ; 방향을 바꿈
        bmi loc_9D0C
        ; 9D0A LDA #$84
        lda #$84
loc_9D0C:
        ; 9D0C STA <<-3,X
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
        ; 9D0E LDU #player_body_stand ; 몸통, 서기
        ldx #<(player_body_stand)
        stx z:rU
        ldx #>(player_body_stand)
        stx z:rU+1
        ; 9D11 JSR script_set_body
        jsr script_set_body
        ; 9D14 LDU #player_legs_stand ; 다리, 서기
        ldx #<(player_legs_stand)
        stx z:rU
        ldx #>(player_legs_stand)
        stx z:rU+1
        ; 9D17 JMP script_set_upper
        jmp script_set_upper
stage_end_on_lift:
        ; 9D1A LDU #lift_left_speed ; 왼쪽 승강기
        ldx #<(lift_left_speed)
        stx z:rU
        ldx #>(lift_left_speed)
        stx z:rU+1
        ; 9D1D LDA <<-$0C,X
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
        ; 9D1F BMI loc_9D24
        bmi loc_9D24
        ; 9D21 LDU #lift_right_speed ; 오른쪽 승강기
        ldx #<(lift_right_speed)
        stx z:rU
        ldx #>(lift_right_speed)
        stx z:rU+1
loc_9D24:
        ; 9D24 LDD ,U ; 승강기 물체의 속도
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; 9D26 STD <tmp54
        sta z:tmp54
        ldx z:rB
        stx z:tmp54+1
        ; 9D28 PSHS X
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ; 9D2A BSR lift_move ; 몸통
        jsr far_s_lift_move
        ; 9D2C LDA <<3,X
        ldy #3
        lda (rX),y
        ; 9D2E ANDA #$01
        and #$01
        ; 9D30 ORA <$63,X ; 높이의 상위 비트를 다른 모든 부분에
        ldy #99
        ora (rX),y
        ; 9D33 STA <$63,X
        ldy #99
        sta (rX),y
        ; 9D36 STA <$7B,X ; 다리의 스프라이트 부분
        ldy #123
        sta (rX),y
        ; 9D39 STA >$93,X
        ldy #147
        sta (rX),y
        ; 9D3D LEAX <$18,X ; 둘째 기록 그룹: 다리
        tay
        clc
        lda z:rX
        adc #24
        sta z:rX
        bcc L327_
        inc z:rX+1
L327_:
        tya
        ; 9D40 BSR lift_move
        jsr far_s_lift_move
        ; 9D42 LDA <<3,X
        ldy #3
        lda (rX),y
        ; 9D44 ANDA #$01
        and #$01
        ; 9D46 ORA <$1B,X ; 다리에도 같은 상위 비트
        ldy #27
        ora (rX),y
        ; 9D49 STA <$1B,X
        ldy #27
        sta (rX),y
        ; 9D4C STA <$33,X
        ldy #51
        sta (rX),y
        ; 9D4F STA <$4B,X ; 마지막 부분
        ldy #75
        sta (rX),y
        ; 9D52 PULS X
        plx
        stx z:rX+1
        plx
        stx z:rX
        ; 9D54 JMP obj_animate
        jmp obj_animate

; 이 플레이어는 나갔다: 몸을 숨긴다; 모든 플레이어가 나가면 스테이지가 끝난다(b6:6548 이 $10D9 를 설정).
stage_end_done:
        ; 9D6F LDA #$06
        lda #$06
        ; 9D71 STA IO_BANKSWITCH
        jsr setbank
        ; 9D74 JMP plr_leave_stage
        jmp far_s_plr_leave_stage
stage_end_wait:
        ; 9D77 LDA #$06
        lda #$06
        ; 9D79 STA IO_BANKSWITCH
        jsr setbank
        ; 9D7C JMP plr_wait_leave
        jmp far_s_plr_wait_leave

; 보통 플레이: 입력을 읽고, 저장된 무기를 새 기록에 준다.
player_play:
        ; 9D7F JSR player_get_input ; 조이스틱 또는 데모 데이터 -> cur_input, prev_input
        jsr player_get_input
        ; 9D82 LDA <<5,X
        ldy #5
        lda (rX),y
        ; 9D84 BNE player_play_mode ; 이미 무기가 있다
        bne player_play_mode
        ; 9D86 LDU #weapon_store
        ldx #<(weapon_store)
        stx z:rU
        ldx #>(weapon_store)
        stx z:rU+1
        ; 9D89 LDA <<-$0D,X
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
        ; 9D8B BEQ loc_9D8F
        beq loc_9D8F
        ; 9D8D LEAU <<2,U
        inc z:rU
        bne L329_
        inc z:rU+1
L329_:
        inc z:rU
        bne L330_
        inc z:rU+1
L330_:
loc_9D8F:
        ; 9D8F LDD ,U
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        tax
        ora z:rB
        sax
        ; 9D91 BNE loc_9D94
        bne loc_9D94
        ; 9D93 INCA  ; 저장된 것 없음: 소총
        inc a
loc_9D94:
        ; 9D94 STA <<5,X
        ldy #5
        sta (rX),y
        ; 9D96 STB <<$0A,X ; 남은 배리어 시간
        ldy #10
        lda z:rB
        sta (rX),y
        ; 9D98 BEQ player_play_mode
        beq player_play_mode
        ; 9D9A LEAY <$60,X ; 배리어 부분은 +$60 에 있다
        clc
        lda z:rX
        adc #<(96)
        sta z:rY
        lda z:rX+1
        adc #>(96)
        sta z:rY+1
        ; 9D9D JSR player_barrier_start
        jsr far_s_player_barrier_start
player_play_mode:
        ; 9DA0 LDA <$2D,X
        ldy #45
        lda (rX),y
        ; 9DA3 LBNE player_corridor ; 통로 루틴이 이미 선택됨
        beq *+5
        jmp player_corridor
        ; 9DA7 LDA <stage_type ; 통로 스테이지
        lda z:stage_type
        ; 9DA9 CMPA #$05
        cmp #$05
        ; 9DAB LBNE player_normal
        beq *+5
        jmp player_normal
        ; 9DAF INC <$2D,X ; 이제부터 통로 조작
        ldy #45
        lda (rX),y
        inc a
        sta (rX),y
        ; 9DB2 JMP player_corridor
        jmp player_corridor
