; CODE1: 아케이드 코드 A3A8 - A936 를 옮긴 것(원본: src/main/foot_enemies.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 보병 10 개를 실행한다(X = $1660, 각 $48 바이트 = $18 짜리 스프라이트 부분 3개: 상태 바이트 -$10/+8/+$20, 코드 -8/+$10/+$28, 속성 +3/+$1B/+$33,
; x -$0C/+$0C/+$24, y -$0A/+$0E/+$26). 그 밖의 필드: -3 방향($80 오른쪽, 4 왼쪽, 하위 3비트 = 겨눈 섹터), +9 표적(플레이어 기록), +$2E 내구력.
; 핸들러는 B = 상태 -$0E 를 받는다. 상태 -1 = 방금 죽음, -2 = 죽는 중. 이 둘의 항목은 각 상태 표 앞에 있다.
foe_run_all:
        ; A3A8 JSR penalty_shots ; 종류 -1 탄을 한 번 더(이 프레임의 두 번째 호출)
        jsr penalty_shots
        ; A3AB LDA #$06
        lda #$06
        ; A3AD STA IO_BANKSWITCH
        jsr setbank
        ; A3B0 JSR boss_update ; $1D50 의 물체(뱅크 6)
        jsr boss_update
        ; A3B3 LDX #soldiers
        ldx #<(soldiers)
        stx z:rX
        ldx #>(soldiers)
        stx z:rX+1
        ; A3B6 LDA #$0A ; 기록 10개
        lda #$0A
        ; A3B8 STA <tmp58
        sta z:tmp58
loc_A3BA:
        ; A3BA LDA <<-$10,X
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
        ; A3BC BEQ loc_A3D7 ; 비어 있음
        beq loc_A3D7
        ; A3BE LDA <<-$0A,X ; 지난 프레임의 부분 1 y를 보관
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
        ; A3C0 STA <<$0B,X
        ldy #11
        sta (rX),y
        ; A3C2 LDA <<$0E,X ; 부분 2도 같음
        ldy #14
        lda (rX),y
        ; A3C4 STA <$1E,X
        ldy #30
        sta (rX),y
        ; A3C7 LDA <$26,X ; 그리고 부분 3
        ldy #38
        lda (rX),y
        ; A3CA STA <$36,X
        ldy #54
        sta (rX),y
        ; A3CD LDU #foe_type_table
        ldx #<(foe_type_table)
        stx z:rU
        ldx #>(foe_type_table)
        stx z:rU+1
        ; A3D0 LDD <<-$0F,X ; A = 종류, B = 상태
        tax
        clc
        lda z:rX
        adc #<(-15)
        sta z:rP
        lda z:rX+1
        adc #>(-15)
        sta z:rP+1
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
        ; A3D2 LSLA
        asl a
        ; A3D3 JSR [A,U] ; 종류별 핸들러
        tax
        jsr JT_A3D3
        ; A3D5 BSR foe_after_move ; 스크롤, 부분 배치, 경계에서 제거
        jsr foe_after_move
loc_A3D7:
        ; A3D7 LEAX <$48,X
        tay
        clc
        lda z:rX
        adc #72
        sta z:rX
        bcc L345_
        inc z:rX+1
L345_:
        tya
        ; A3DA DEC <tmp58
        dec z:tmp58
        ; A3DC BNE loc_A3BA
        bne loc_A3BA
        ; A3DE RTS
        rts

; 스크롤을 따라가고, 부분 2와 3을 부분 1 옆에 놓은 뒤 스테이지 종류별로 경계 검사
foe_after_move:
        ; A3DF JSR obj_follow_scroll
        jsr obj_follow_scroll
        ; A3E2 LDA <<-$0F,X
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
        ; A3E4 CMPA #$0D ; 종류 $0D 는 배치할 부분이 없다
        cmp #$0D
        ; A3E6 BEQ loc_A3F0
        beq loc_A3F0
        ; A3E8 LDA #$0A
        lda #$0A
        ; A3EA STA IO_BANKSWITCH
        jsr setbank
        ; A3ED JSR comp_place ; 스크립트 유형(+4)별 부분 위치
        jsr far_s_comp_place
loc_A3F0:
        ; A3F0 LDA <stage_type
        lda z:stage_type
        ; A3F2 LSLA
        asl a
        ; A3F3 LDU #foe_border_table
        ldx #<(foe_border_table)
        stx z:rU
        ldx #>(foe_border_table)
        stx z:rU+1
        ; A3F6 JMP [A,U] ; 스테이지 유형별
        tax
        jmp (T_A3F6,x)

; 세 부분의 y 비트 8; tmp54 = "위에서 왔다"고 보는 이전 y의 최솟값
foe_update_y_bit8:
        ; A44E LDA <<$0B,X ; 부분 1의 이전 y
        ldy #11
        lda (rX),y
        ; A450 LDB #$D0
        ldx #$D0
        stx z:rB
        ; A452 STB <tmp54
        ldx z:rB
        stx z:tmp54
        ; A454 BSR foe_part_y_bit8
        jsr foe_part_y_bit8
        ; A456 LEAX <$18,X
        tay
        clc
        lda z:rX
        adc #24
        sta z:rX
        bcc L348_
        inc z:rX+1
L348_:
        tya
        ; A459 LDA <<6,X ; +$18+6 = +$1E: 부분 2의 이전 y
        ldy #6
        lda (rX),y
        ; A45B LDB #$E0
        ldx #$E0
        stx z:rB
        ; A45D STB <tmp54
        ldx z:rB
        stx z:tmp54
        ; A45F BSR foe_part_y_bit8
        jsr foe_part_y_bit8
        ; A461 LEAX <$18,X
        tay
        clc
        lda z:rX
        adc #24
        sta z:rX
        bcc L349_
        inc z:rX+1
L349_:
        tya
        ; A464 LDA <<6,X ; +$36: 부분 3의 이전 y
        ldy #6
        lda (rX),y
        ; A466 LDB #$E0
        ldx #$E0
        stx z:rB
        ; A468 STB <tmp54
        ldx z:rB
        stx z:tmp54

; 한 부분. 입력: A = 이전 y, tmp54 = 한계, X = 부분
foe_part_y_bit8:
        ; A46A BITA #$F8
        bit #$F8
        ; A46C BNE loc_A479 ; 이전 y가 0-7이 아니었음
        bne loc_A479
        ; A46E LDB <<-$0A,X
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
        ; A470 BPL loc_A479 ; 새 y도 여전히 작다
        bpl loc_A479
        ; A472 LDA <<3,X
        ldy #3
        lda (rX),y
        ; A474 ORA #$01 ; 꼭대기를 넘어감: 비트 8 = 1
        ora #$01
        ; A476 STA <<3,X
        ldy #3
        sta (rX),y
        ; A478 RTS
        rts
loc_A479:
        ; A479 CMPA <tmp54
        cmp z:tmp54
        ; A47B BCS loc_A487 ; 이전 y가 중간에 있었음
        bcc loc_A487
        ; A47D LDB <<-$0A,X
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
        ; A47F BMI loc_A487 ; 꼭대기를 지나지 않음
        bmi loc_A487
        ; A481 LDA <<3,X
        ldy #3
        lda (rX),y
        ; A483 ANDA #$FE ; 꼭대기로 들어옴: 비트 8 = 0
        and #$FE
        ; A485 STA <<3,X
        ldy #3
        sta (rX),y
loc_A487:
        ; A487 RTS
        rts

; 종류 $16: 핸들러는 뱅크 6. 관찰: 스테이지 6 시작에서 비행 기계에서 뛰어내리는 병사(b6:6E72)
foe16_far:
        ; A4D8 LDA #$06
        lda #$06
        ; A4DA STA IO_BANKSWITCH
        jsr setbank
        ; A4DD JMP lander_update ; 뱅크 6에서 실행
        jmp lander_update

; 종류 $17: 핸들러는 뱅크 6. 관찰: 같은 기계에서 땅 위 높이 날아 나오는 병사(b6:6F4B)
foe17_far:
        ; A4E0 LDA #$06
        lda #$06
        ; A4E2 STA IO_BANKSWITCH
        jsr setbank
        ; A4E5 JMP diver_update ; 뱅크 6에서 실행
        jmp diver_update

; 종류 0: 달리고, 바닥이 끝나면 점프하며, 쏘지 않는다. 관찰: 배낭을 멘 달리는 병사, 스테이지 0, 3, 6
foe0_runner:
        ; A4E8 LDU #foe0_states
        ldx #<(foe0_states)
        stx z:rU
        ldx #>(foe0_states)
        stx z:rU+1
        ; A4EB LSLB
        asl z:rB
        ; A4EC JMP [B,U] ; B = 상태, -1과 -2는 앞의 두 워드를 쓴다
        ldx z:rB
        inx
        inx
        inx
        inx
        jmp (T_A4EC,x)

; 방향 -3 으로 달리기 시작: 속도, 상태 바이트, 스크립트; 다음 상태, 하위 상태 0
foe_start_run:
        ; A4F6 LDD #$00E0 ; 오른쪽으로 프레임당 +0.875 픽셀
        ldx #$E0
        stx z:rB
        lda #$00
        ; A4F9 TST <<-3,X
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
        sax
        ; A4FB BMI loc_A500 ; 오른쪽을 봄
        bmi loc_A500
        ; A4FD LDD #$FEC0 ; 왼쪽으로 -1.25
        ldx #$C0
        stx z:rB
        lda #$FE
loc_A500:
        ; A500 STD <<-2,X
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
        ; A502 LDD #$0000
        stz z:rB
        lda #$00
        ; A505 STD ,X ; y 속도 없음
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        ; A507 LDA #$C1 ; $C1: 표시됨, 맞을 수 있음
        lda #$C1
        ; A509 JSR foe_set_status
        jsr foe_set_status
        ; A50C LDU #foe_run_script ; 달리기 스크립트
        ldx #<(foe_run_script)
        stx z:rU
        ldx #>(foe_run_script)
        stx z:rU+1
        ; A50F JSR script_set
        jsr far_s_script_set
        ; A512 BSR foe_init_y_bit8 ; y의 비트 8
        jsr foe_init_y_bit8
        ; A514 INC <<-$0E,X ; 다음 상태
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
        ; A516 CLR <<-$0D,X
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
        ; A518 RTS
        rts

; 모든 부분의 y 비트 8을 정한다: y >= $E0 이면 1(화면 위에서 시작). X는 유지.
foe_init_y_bit8:
        ; A519 PSHS X
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ; A51B BSR foe_init_y_bit8_parts
        jsr far_s_foe_init_y_bit8_parts
        ; A51D PULS X
        plx
        stx z:rX+1
        plx
        stx z:rX
        ; A51F RTS
        rts

; 종류 1: 달린다. 플레이어 1의 64 픽셀 이내에서 엎드려 낮은 탄 3발을 쏘고 계속 달린다. 관찰: 스테이지 6
foe1_low_shooter:
        ; A5AE LDU #foe1_states
        ldx #<(foe1_states)
        stx z:rU
        ldx #>(foe1_states)
        stx z:rU+1
        ; A5B1 LSLB
        asl z:rB
        ; A5B2 JMP [B,U]
        ldx z:rB
        inx
        inx
        inx
        inx
        jmp (T_A5B2,x)

; 종류 2: 달린다. 표적 근처에서 멈춰 직선탄 4발을 쏘고 계속 달린다. 관찰: 소총수, 스테이지 6
foe2_shooter:
        ; A679 LDU #foe2_states
        ldx #<(foe2_states)
        stx z:rU
        ldx #>(foe2_states)
        stx z:rU+1
        ; A67C LSLB
        asl z:rB
        ; A67D JMP [B,U]
        ldx z:rB
        inx
        inx
        inx
        inx
        jmp (T_A67D,x)

; 종류 3 ($13 도 사용): 가만히 서서 표적 쪽으로 돌아 조준탄 6발을 쏘고 쉰다. 관찰: 서 있는 소총수, 스테이지 0, 3, 6
foe3_aimer:
        ; A76F LDU #foe3_states
        ldx #<(foe3_states)
        stx z:rU
        ldx #>(foe3_states)
        stx z:rU+1
        ; A772 LSLB
        asl z:rB
        ; A773 JMP [B,U]
        ldx z:rB
        inx
        inx
        inx
        inx
        jmp (T_A773,x)
foe3_start:
        ; A77F LDD #$2000 ; 첫 발은 32 프레임 뒤, 0발
        stz z:rB
        lda #$20
        ; A782 STD <<5,X
        ldy #5
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; A784 LDA #$C1 ; 표시됨, 맞을 수 있음
        lda #$C1
        ; A786 JSR foe_set_status
        jsr foe_set_status
        ; A789 INC <<-$0E,X ; 상태 1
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
        ; A78B LDU #foe_stand_pic
        ldx #<(foe_stand_pic)
        stx z:rU
        ldx #>(foe_stand_pic)
        stx z:rU+1
        ; A78E JSR script_set
        jsr far_s_script_set
        ; A791 JMP foe_init_y_bit8
        jmp foe_init_y_bit8

; 종류 5: 빈 핸들러, 실행되지 않는다. 만드는 코드가 없다(통로 밖에서는)
foe5_none:
        ; A936 RTS
        rts
