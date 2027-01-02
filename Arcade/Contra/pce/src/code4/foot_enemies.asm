; CODE4: 아케이드 코드 A622 - A823 를 옮긴 것(원본: src/main/foot_enemies.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 상태 2, 하위 상태별
foe1_shoot:
        ; A622 LDU #foe1_shoot_substates
        ldx #<(foe1_shoot_substates)
        stx z:rU
        ldx #>(foe1_shoot_substates)
        stx z:rU+1
        ; A625 LDA <<-$0D,X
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
        ; A627 LSLA
        asl a
        ; A628 JMP [A,U]
        tax
        jmp (T_A628,x)
foe1_fire:
        ; A62E DEC <<5,X
        ldy #5
        lda (rX),y
        dec a
        sta (rX),y
        ; A630 BNE loc_A655 ; 발사까지 남은 시간
        beq *+5
        jmp loc_A655
        ; A632 LDA #$05 ; 반동 5 프레임
        lda #$05
        ; A634 STA <<5,X
        ldy #5
        sta (rX),y
        ; A636 INC <<-$0D,X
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
        ; A638 JSR eshot_fire
        jsr eshot_fire
        ; A63B BCC loc_A655 ; 쏠 수 없음
        bcc loc_A655
        ; A63D LDA #$0F ; 총구 보정, 오른쪽을 봄
        lda #$0F
        ; A63F LDB <<-3,X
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
        ; A641 BMI loc_A645
        bmi loc_A645
        ; A643 LDA #$C8 ; 왼쪽을 봄: -56
        lda #$C8
loc_A645:
        ; A645 ADDA <<-$0C,Y
        tax
        clc
        lda z:rY
        adc #<(-12)
        sta z:rP
        lda z:rY+1
        adc #>(-12)
        sta z:rP+1
        txa
        clc
        adc (rP)
        ; A647 STA <<-$0C,Y
        tax
        clc
        lda z:rY
        adc #<(-12)
        sta z:rP
        lda z:rY+1
        adc #>(-12)
        sta z:rP+1
        txa
        sta (rP)
        ; A649 LDA <<-$0A,Y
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
        ; A64B ADDA #$17 ; 보통 탄보다 23 픽셀 아래
        clc
        adc #$17
        ; A64D STA <<-$0A,Y
        tax
        clc
        lda z:rY
        adc #<(-10)
        sta z:rP
        lda z:rY+1
        adc #>(-10)
        sta z:rP+1
        txa
        sta (rP)
        ; A64F LDU #foe1_fire_pic ; 발사 그림
        ldx #<(foe1_fire_pic)
        stx z:rU
        ldx #>(foe1_fire_pic)
        stx z:rU+1
        ; A652 JMP script_set
        jmp far_s_script_set
loc_A655:
        ; A655 RTS
        rts
foe1_recoil:
        ; A656 DEC <<5,X
        ldy #5
        lda (rX),y
        dec a
        sta (rX),y
        ; A658 BNE loc_A655
        bne loc_A655
        ; A65A LDA #$40 ; 64 프레임 뒤 다음 발
        lda #$40
        ; A65C STA <<5,X
        ldy #5
        sta (rX),y
        ; A65E LDU #foe1_wait_pic ; 대기 그림으로 복귀
        ldx #<(foe1_wait_pic)
        stx z:rU
        ldx #>(foe1_wait_pic)
        stx z:rU+1
        ; A661 JSR script_set
        jsr far_s_script_set
        ; A664 INC <<6,X ; 발수를 센다
        ldy #6
        lda (rX),y
        inc a
        sta (rX),y
        ; A666 LDA <<6,X
        ldy #6
        lda (rX),y
        ; A668 CMPA #$03 ; 3발 쏜 뒤 계속 달린다
        cmp #$03
        ; A66A BCS loc_A676
        bcc loc_A676
        ; A66C INC <<-$0E,X ; 상태 3 = foe_run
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
        ; A66E CLR <<-$0D,X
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
        ; A670 LDU #foe_run_gunner_script ; 달리기 스크립트
        ldx #<(foe_run_gunner_script)
        stx z:rU
        ldx #>(foe_run_gunner_script)
        stx z:rU+1
        ; A673 JMP script_set
        jmp far_s_script_set
loc_A676:
        ; A676 DEC <<-$0D,X ; 하위 상태 0: 다음 발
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
        ; A678 RTS
        rts

; 상태 1, 하위 상태별
foe2_run:
        ; A692 LDU #foe2_run_substates
        ldx #<(foe2_run_substates)
        stx z:rU
        ldx #>(foe2_run_substates)
        stx z:rU+1
        ; A695 LDA <<-$0D,X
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
        ; A697 LSLA
        asl a
        ; A698 JMP [A,U]
        tax
        jmp (T_A698,x)

; 상태 2, 하위 상태별
foe2_shoot:
        ; A70A LDU #foe2_shoot_substates
        ldx #<(foe2_shoot_substates)
        stx z:rU
        ldx #>(foe2_shoot_substates)
        stx z:rU+1
        ; A70D LDA <<-$0D,X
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
        ; A70F LSLA
        asl a
        ; A710 JMP [A,U]
        tax
        jmp (T_A710,x)
foe2_run_ground:
        ; A69E JSR obj_animate
        jsr far_s_obj_animate
        ; A6A1 LDB #$60 ; 오른쪽을 봄: 96 픽셀 이내에서 멈춤,
        ldx #$60
        stx z:rB
        ; A6A3 LDA <<-3,X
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
        ; A6A5 BMI loc_A6A9
        bmi loc_A6A9
        ; A6A7 LDB #$40 ; 왼쪽을 봄: 64 픽셀 이내
        ldx #$40
        stx z:rB
loc_A6A9:
        ; A6A9 STB <tmp54
        ldx z:rB
        stx z:tmp54
        ; A6AB LSLB  ; 범위의 폭
        asl z:rB
        ; A6AC STB <tmp55
        ldx z:rB
        stx z:tmp55
        ; A6AE LDU <<9,X ; 표적 기록
        ldy #9
        lda (rX),y
        sta z:rU+1
        iny
        lda (rX),y
        sta z:rU
        ; A6B0 LDA <<-$0C,U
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
        ; A6B2 SUBA <<-$0C,X ; x 거리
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
        ; A6B4 ADDA <tmp54
        clc
        adc z:tmp54
        ; A6B6 CMPA <tmp55
        cmp z:tmp55
        ; A6B8 BHI loc_A6CA ; 너무 멂: 계속 달린다
        beq L354_
        bcs loc_A6CA
L354_:
        ; A6BA LDU #foe_stand_pic ; 서 있는 그림
        ldx #<(foe_stand_pic)
        stx z:rU
        ldx #>(foe_stand_pic)
        stx z:rU+1
        ; A6BD JSR script_set
        jsr far_s_script_set
        ; A6C0 LDD #$0500 ; 첫 발은 5프레임 뒤, +6 = 0발
        stz z:rB
        lda #$05
        ; A6C3 STD <<5,X
        ldy #5
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; A6C5 INC <<-$0E,X ; 상태 2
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
        ; A6C7 CLR <<-$0D,X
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
        ; A6C9 RTS
        rts
loc_A6CA:
        ; A6CA JSR obj_move
        jsr far_s_obj_move
        ; A6CD JSR foe_on_ground
        jsr far_s_foe_on_ground
        ; A6D0 BCS loc_A6DF ; 아직 바닥 위
        bcs loc_A6DF
        ; A6D2 LDD #$FD00 ; 점프, 프레임당 -3픽셀
        stz z:rB
        lda #$FD
        ; A6D5 STD ,X
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        ; A6D7 LDU #foe_jump_script ; 점프 스크립트
        ldx #<(foe_jump_script)
        stx z:rU
        ldx #>(foe_jump_script)
        stx z:rU+1
        ; A6DA JSR script_set
        jsr far_s_script_set
        ; A6DD INC <<-$0D,X ; 하위 상태 1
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
loc_A6DF:
        ; A6DF RTS
        rts
foe2_run_air:
        ; A6E0 JSR obj_animate
        jsr far_s_obj_animate
        ; A6E3 JSR foe_fall
        jsr far_s_foe_fall
        ; A6E6 BCC loc_A6DF ; 올라가는 중
        bcc loc_A6DF
        ; A6E8 JSR foe_on_ground ; A = 발밑의 맵 코드
        jsr far_s_foe_on_ground
        ; A6EB CMPA #$02
        cmp #$02
        ; A6ED BEQ loc_A705 ; 코드 2 = 물: 사라진다
        beq loc_A705
        ; A6EF CMPA #$01
        cmp #$01
        ; A6F1 BEQ loc_A6F7
        beq loc_A6F7
        ; A6F3 CMPA #$06
        cmp #$06
        ; A6F5 BNE loc_A704 ; 1과 6 = 바닥
        bne loc_A704
loc_A6F7:
        ; A6F7 LDU #foe_run_gunner_script ; 착지함: 계속 달린다
        ldx #<(foe_run_gunner_script)
        stx z:rU
        ldx #>(foe_run_gunner_script)
        stx z:rU+1
        ; A6FA JSR script_set
        jsr far_s_script_set
        ; A6FD LDD #$0000
        stz z:rB
        lda #$00
        ; A700 STD ,X ; 낙하 정지
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        ; A702 DEC <<-$0D,X ; 하위 상태 0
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
loc_A704:
        ; A704 RTS
        rts
loc_A705:
        ; A705 CLR <<-$0F,X ; 종류 0이 되고, 그 하위 상태 2가 제거한다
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
        ; A707 JMP foe_sink
        jmp far_s_foe_sink
foe2_fire:
        ; A716 DEC <<5,X
        ldy #5
        lda (rX),y
        dec a
        sta (rX),y
        ; A718 BNE loc_A704
        bne loc_A704
        ; A71A LDA #$1C ; 반동 28 프레임
        lda #$1C
        ; A71C STA <<5,X
        ldy #5
        sta (rX),y
        ; A71E INC <<-$0D,X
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
        ; A720 JSR eshot_fire ; 직선탄, 캐리는 무시
        jsr eshot_fire
        ; A723 LDU #foe3_fire_script_0 ; 발사 스크립트
        ldx #<(foe3_fire_script_0)
        stx z:rU
        ldx #>(foe3_fire_script_0)
        stx z:rU+1
        ; A726 JMP script_set
        jmp far_s_script_set
foe2_recoil:
        ; A729 JSR obj_animate
        jsr far_s_obj_animate
        ; A72C DEC <<5,X
        ldy #5
        lda (rX),y
        dec a
        sta (rX),y
        ; A72E BNE loc_A704
        bne loc_A704
        ; A730 LDA #$20 ; 32 프레임 뒤 다음 발
        lda #$20
        ; A732 STA <<5,X
        ldy #5
        sta (rX),y
        ; A734 LDU #foe_stand_pic ; 서 있는 그림
        ldx #<(foe_stand_pic)
        stx z:rU
        ldx #>(foe_stand_pic)
        stx z:rU+1
        ; A737 JSR script_set
        jsr far_s_script_set
        ; A73A INC <<6,X ; 발수를 센다
        ldy #6
        lda (rX),y
        inc a
        sta (rX),y
        ; A73C LDA <<6,X
        ldy #6
        lda (rX),y
        ; A73E CMPA #$04 ; 탄 4 개
        cmp #$04
        ; A740 BCS loc_A74C
        bcc loc_A74C
        ; A742 INC <<-$0E,X ; 상태 3 = foe_run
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
        ; A744 CLR <<-$0D,X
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
        ; A746 LDU #foe_run_gunner_script ; 달리기 스크립트
        ldx #<(foe_run_gunner_script)
        stx z:rU
        ldx #>(foe_run_gunner_script)
        stx z:rU+1
        ; A749 JMP script_set
        jmp far_s_script_set
loc_A74C:
        ; A74C DEC <<-$0D,X ; 하위 상태 0: 다음 발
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
        ; A74E RTS
        rts
foe3_fire:
        ; A794 BSR foe_face_target ; 표적을 향한다
        jsr foe_face_target
        ; A796 DEC <<5,X
        ldy #5
        lda (rX),y
        dec a
        sta (rX),y
        ; A798 BNE loc_A7DE ; 발사까지 남은 시간
        beq *+5
        jmp loc_A7DE
        ; A79A LDA <<-$0A,X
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
        ; A79C SUBA #$F0
        sec
        sbc #$F0
        ; A79E ADDA #$14 ; y가 $DC 와 $104 사이: 화면 경계,
        clc
        adc #$14
        ; A7A0 CMPA #$29
        cmp #$29
        ; A7A2 BCS loc_A7DF ; 거기서는 쏘지 않는다
        bcs *+5
        jmp loc_A7DF
        ; A7A4 JSR eshot_fire
        jsr eshot_fire
        ; A7A7 BCC loc_A7DE ; 거절됨: +5가 0으로 남아 다음 시도는 256 프레임 뒤(스테이지 3에서 관찰)
        bcs *+5
        jmp loc_A7DE
        ; A7A9 BSR foe_aim_at_target ; 표적의 섹터를 -3 에
        jsr foe_aim_at_target
        ; A7AB JSR eshot_set_muzzle ; 그 섹터의 총구 위치
        jsr eshot_set_muzzle
        ; A7AE CLRA
        cla
        ; A7AF STA IO_BANKSWITCH
        jsr setbank
        ; A7B2 LDU <<9,X ; 이번에는 총구에서 다시 겨눈다
        ldy #9
        lda (rX),y
        sta z:rU+1
        iny
        lda (rX),y
        sta z:rU
        ; A7B4 LDA <<-$0C,U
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
        ; A7B6 LDB <<-$0A,U
        tax
        clc
        lda z:rU
        adc #<(-10)
        sta z:rP
        lda z:rU+1
        adc #>(-10)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sta z:rB
        sax
        ; A7B8 TFR D,U ; U = 표적 x, y
        ldx z:rB
        stx z:rU
        sta z:rU+1
        ; A7BA LDA <<-$0C,Y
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
        ; A7BC LDB <<-$0A,Y
        tax
        clc
        lda z:rY
        adc #<(-10)
        sta z:rP
        lda z:rY+1
        adc #>(-10)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sta z:rB
        sax
        ; A7BE JSR aim_velocity ; 표적까지의 각도와 속도
        jsr aim_velocity
        ; A7C1 LDA #$0A
        lda #$0A
        ; A7C3 STA IO_BANKSWITCH
        jsr setbank
        ; A7C6 LDU #foe3_fire_by_dir ; 섹터별 발사 스크립트
        ldx #<(foe3_fire_by_dir)
        stx z:rU
        ldx #>(foe3_fire_by_dir)
        stx z:rU+1
        ; A7C9 LDA <<-3,X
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
        ; A7CB LSLA  ; b7 (보는 방향)은 시프트로 밀려난다
        asl a
        ; A7CC LDU A,U
        tay
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        ; A7CE PSHS Y
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ; A7D0 JSR script_set
        jsr far_s_script_set
        ; A7D3 PULS Y
        plx
        stx z:rY+1
        plx
        stx z:rY
        ; A7D5 LDA #$38 ; 반동 56 프레임
        lda #$38
        ; A7D7 STA <<5,X
        ldy #5
        sta (rX),y
        ; A7D9 JSR eshot_take_aim_speed ; 조준 루틴이 낸 속도에 랭크 배율 적용
        jsr eshot_take_aim_speed
        ; A7DC INC <<-$0E,X ; 상태 2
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
loc_A7DE:
        ; A7DE RTS
        rts
loc_A7DF:
        ; A7DF INC <<5,X ; 다음 프레임에 다시 시도
        ldy #5
        lda (rX),y
        inc a
        sta (rX),y
        ; A7E1 RTS
        rts

; 표적 +9가 물체의 오른쪽이면 방향의 b7 (오른쪽)을 켜고 아니면 끈다
foe_face_target:
        ; A7E2 JSR foe_target_side_x ; B = 0 표적이 오른쪽, 1 같은 x, 2 왼쪽
        jsr foe_target_side_x
        ; A7E5 LDA <<-3,X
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
        ; A7E7 CMPB #$01
        ldx z:rB
        cpx #$01
        ; A7E9 BCS loc_A7EF ; 오른쪽
        bcc loc_A7EF
        ; A7EB ANDA #$7F
        and #$7F
        ; A7ED BRA loc_A7F1
        bra loc_A7F1
loc_A7EF:
        ; A7EF ORA #$80
        ora #$80
loc_A7F1:
        ; A7F1 STA <<-3,X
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
        ; A7F3 RTS
        rts

; 물체 X에서 표적 +9로의 방향: -3 의 b7 은 유지, 하위 비트 = 섹터 0-7. 탄 속도는 $3334 / $3336 에 남는다.
foe_aim_at_target:
        ; A7F4 LDU <<9,X
        ldy #9
        lda (rX),y
        sta z:rU+1
        iny
        lda (rX),y
        sta z:rU
        ; A7F6 LDA <<-$0C,U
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
        ; A7F8 ADDA #$10 ; 표적의 가운데
        clc
        adc #$10
        ; A7FA LDB <<-$0A,U
        tax
        clc
        lda z:rU
        adc #<(-10)
        sta z:rP
        lda z:rU+1
        adc #>(-10)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sta z:rB
        sax
        ; A7FC ADDB #$10
        tax
        lda z:rB
        clc
        adc #$10
        sta z:rB
        sax

; 같음, 표적 점 D = x, y
foe_aim_at_point:
        ; A7FE TFR D,U ; U = 표적
        ldx z:rB
        stx z:rU
        sta z:rU+1
        ; A800 CLRA
        cla
        ; A801 STA IO_BANKSWITCH
        jsr setbank
        ; A804 LDA <<-$0C,X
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
        ; A806 ADDA #$10 ; 물체의 가운데
        clc
        adc #$10
        ; A808 LDB <<-$0A,X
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
        ; A80A ADDB #$10
        tax
        lda z:rB
        clc
        adc #$10
        sta z:rB
        sax
        ; A80C JSR aim_velocity ; 뱅크 0: 각도는 $3333, 속도는 $3334 / $3336
        jsr aim_velocity
        ; A80F LDA <<-3,X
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
        ; A811 ANDA #$80 ; 보는 방향 유지
        and #$80
        ; A813 STA <tmp54
        sta z:tmp54
        ; A815 LDB aim_angle ; 각도, 256 = 한 바퀴, 0 오른쪽, $40 위
        ldx a:aim_angle
        stx z:rB
        ; A818 ADDB #$10 ; 8개 섹터 중 가장 가까운 것으로 반올림
        lda z:rB
        clc
        adc #$10
        sta z:rB
        ; A81A LSRB
        lsr z:rB
        ; A81B LSRB
        lsr z:rB
        ; A81C LSRB
        lsr z:rB
        ; A81D LSRB
        lsr z:rB
        ; A81E LSRB
        lsr z:rB
        ; A81F ORB <tmp54 ; b7 에 보는 방향을 넣어
        lda z:rB
        ora z:tmp54
        sta z:rB
        ; A821 STB <<-3,X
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
        ; A823 RTS
        rts
