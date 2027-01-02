; CODE5: 아케이드 코드 b6:6D64 - b6:713E 를 옮긴 것(원본: src/main/boss_dropper.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 변형 1(투하형): 위쪽에 머물며 유형 1 물체를 떨어뜨리고 물체 $16 과 $17 을 내보낸다. 상태별 처리, 그다음 색.
; 전용 필드: +$1F 다음 투하까지의 프레임. 발사대 A: +$2A 단계, +$35 타이머, +$19 그림. 발사대 B: +$2B 단계, +$2D 타이머, +$18 그림.
dropper_update:
        ; b6:6D64 LDA <<-$0F,X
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
        ; b6:6D66 LSLA
        asl a
        ; b6:6D67 LDU #dropper_state_table
        ldx #<(dropper_state_table)
        stx z:rU
        ldx #>(dropper_state_table)
        stx z:rU+1
        ; b6:6D6A JSR [A,U] ; 상태 루틴
        tax
        jsr JT_b6_6D6A
        ; b6:6D6C LDD <<-8,X ; 부분 1의 코드와 색
        tax
        clc
        lda z:rX
        adc #<(-8)
        sta z:rP
        lda z:rX+1
        adc #>(-8)
        sta z:rP+1
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
        ; b6:6D6E CMPA #$C0 ; 코드 $C0 은 팔레트 2(여기의 애니메이션 중 이 코드를 쓰는 것은 없음)
        cmp #$C0
        ; b6:6D70 BEQ b6_loc_6D77
        beq b6_loc_6D77
        ; b6:6D72 ANDB #$0F ; 팔레트 번호 0: 이 변형은 번쩍이지 않음
        lda z:rB
        and #$0F
        sta z:rB
        ; b6:6D74 JMP boss_set_color
        jmp boss_set_color
b6_loc_6D77:
        ; b6:6D77 ORB #$20
        lda z:rB
        ora #$20
        sta z:rB
        ; b6:6D79 JMP boss_set_color
        jmp boss_set_color

; 상태 0.
dropper_setup:
        ; b6:6D82 JSR boss_setup
        jsr boss_setup
        ; b6:6D85 LDD #$1429 ; 피격 상자: y - $14 ... + $29
        ldx #$29
        stx z:rB
        lda #$14
        ; b6:6D88 STD <$54,X
        ldy #84
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b6:6D8B LDD #$162D ; x - $16 ... + $2D
        ldx #$2D
        stx z:rB
        lda #$16
        ; b6:6D8E STD <$56,X
        ldy #86
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b6:6D91 LDA #$0E ; 내구력 14 + 난이도 스위치에 따라 0, 2, 4 또는 6
        lda #$0E
        ; b6:6D93 ADDA <difficulty
        clc
        adc z:difficulty
        ; b6:6D95 STA <$2F,X
        ldy #47
        sta (rX),y
        ; b6:6D98 LDA #$20 ; x = $20: 위쪽 근처
        lda #$20
        ; b6:6D9A STA <<-$0A,X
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
        ; b6:6D9C LDU #dropper_anim
        ldx #<(dropper_anim)
        stx z:rU
        ldx #>(dropper_anim)
        stx z:rU+1
        ; b6:6D9F JMP anim4_start
        jmp anim4_start

; 상태 1: 점프형처럼 들어온 뒤 타이머들을 시작한다.
dropper_move_in:
        ; b6:6DA2 JSR boss_walk_in
        jsr boss_walk_in
        ; b6:6DA5 LDA <<-$0F,X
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
        ; b6:6DA7 CMPA #$02 ; 도착했나?
        cmp #$02
        ; b6:6DA9 BNE b6_loc_6DBF
        bne b6_loc_6DBF
        ; b6:6DAB CLR <$2A,X ; 두 발사대 모두 단계 0
        ldy #42
        cla
        sta (rX),y
        ; b6:6DAE CLR <$2B,X
        ldy #43
        cla
        sta (rX),y
        ; b6:6DB1 LDA #$01 ; 첫 투하는 다음 프레임
        lda #$01
        ; b6:6DB3 STA <$1F,X
        ldy #31
        sta (rX),y
        ; b6:6DB6 LDD #$1030 ; 발사대 A는 16 프레임 뒤, 발사대 B는 48 프레임 뒤
        ldx #$30
        stx z:rB
        lda #$10
        ; b6:6DB9 STA <$35,X
        ldy #53
        sta (rX),y
        ; b6:6DBC STB <$2D,X
        lda z:rB
        ldy #45
        sta (rX),y
b6_loc_6DBF:
        ; b6:6DBF RTS
        rts

; 상태 2.
dropper_fight:
        ; b6:6DC0 BSR dropper_flutter ; 그림
        jsr dropper_flutter
        ; b6:6DC2 LDA <frame_count
        lda a:frame_count
        ; b6:6DC4 ANDA #$FF ; 256 프레임에 한 번
        and #$FF
        ; b6:6DC6 BNE b6_loc_6DCB
        bne b6_loc_6DCB
        ; b6:6DC8 INC <$4F,X ; 시간 + 1
        ldy #79
        lda (rX),y
        inc a
        sta (rX),y
b6_loc_6DCB:
        ; b6:6DCB LDU #dropper_action_table
        ldx #<(dropper_action_table)
        stx z:rU
        ldx #>(dropper_action_table)
        stx z:rU+1
        ; b6:6DCE LDA <<-$0E,X ; 동작: 0, -1 파괴됨, -2 폭발 중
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
        ; b6:6DD0 LSLA
        asl a
        ; b6:6DD1 JSR [A,U]
        tax
        inx
        inx
        inx
        inx
        jsr JT_b6_6DD1
        ; b6:6DD3 JMP boss_place_parts
        jmp boss_place_parts

; 아래 두 부분: 그림 두 개, 4프레임씩.
dropper_flutter:
        ; b6:6DDC LDA <<-$0E,X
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
        ; b6:6DDE BMI b6_loc_6DEE ; 폭발 중에는 안 함
        bmi b6_loc_6DEE
        ; b6:6DE0 LDA <frame_count
        lda a:frame_count
        ; b6:6DE2 ANDA #$04 ; 4 프레임마다
        and #$04
        ; b6:6DE4 BEQ b6_loc_6DEF
        beq b6_loc_6DEF
        ; b6:6DE6 LDD #$E0E4
        ldx #$E4
        stx z:rB
        lda #$E0
b6_loc_6DE9:
        ; b6:6DE9 STA <<-8,X ; 부분 1과 2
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
        ; b6:6DEB STB <$10,X
        lda z:rB
        ldy #16
        sta (rX),y
b6_loc_6DEE:
        ; b6:6DEE RTS
        rts
b6_loc_6DEF:
        ; b6:6DEF LDD #$E8EC ; 다른 그림
        ldx #$EC
        stx z:rB
        lda #$E8
        ; b6:6DF2 BRA b6_loc_6DE9
        bra b6_loc_6DE9

; 동작 0: 투하, 두 발사대, 끝에는 느린 이동.
dropper_action:
        ; b6:6DFE BSR dropper_drop
        jsr dropper_drop
        ; b6:6E00 BSR launch_a_update
        jsr launch_a_update
        ; b6:6E02 JSR launch_b_update
        jsr launch_b_update
        ; b6:6E05 LDA <$4F,X ; 시간
        ldy #79
        lda (rX),y
        ; b6:6E08 CMPA #$04
        cmp #$04
        ; b6:6E0A BCS b6_loc_6E36 ; 4 * 256 프레임 미만
        bcs *+5
        jmp b6_loc_6E36
        ; b6:6E0C LDD #$0030 ; 그다음 왼쪽으로 떠남, 프레임당 0.19 픽셀
        ldx #$30
        stx z:rB
        lda #$00
        ; b6:6E0F STD <<-2,X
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
        ; b6:6E11 JMP obj_add_speed
        jmp obj_add_speed

; 16 프레임마다 유형 1 물체(상태 4: 떨어짐)를 떨어뜨린다.
dropper_drop:
        ; b6:6E14 DEC <$1F,X
        ldy #31
        lda (rX),y
        dec a
        sta (rX),y
        ; b6:6E17 BNE b6_loc_6E36
        bne b6_loc_6E36
        ; b6:6E19 JSR boss_throw ; 슬롯을 잡음. 있었으면 C = 1
        jsr boss_throw
        ; b6:6E1C BCC b6_loc_6E31
        bcc b6_loc_6E31
        ; b6:6E1E LDA boss_y ; 부분 1의 오른쪽으로 16 픽셀
        lda a:boss_y
        ; b6:6E21 SUBA #$10
        sec
        sbc #$10
        ; b6:6E23 STA <<-$0C,U
        tax
        clc
        lda z:rU
        adc #<(-12)
        sta z:rP
        lda z:rU+1
        adc #>(-12)
        sta z:rP+1
        txa
        sta (rP)
        ; b6:6E25 LDA boss_x
        lda a:boss_x
        ; b6:6E28 ADDA #$20 ; 32 픽셀 아래
        clc
        adc #$20
        ; b6:6E2A STA <<-$0A,U
        tax
        clc
        lda z:rU
        adc #<(-10)
        sta z:rP
        lda z:rU+1
        adc #>(-10)
        sta z:rP+1
        txa
        sta (rP)
        ; b6:6E2C LDD #$0104 ; 유형 1, 상태 4 ($A1BA)
        ldx #$04
        stx z:rB
        lda #$01
        ; b6:6E2F STD <<-$0F,U
        tax
        clc
        lda z:rU
        adc #<(-15)
        sta z:rP
        lda z:rU+1
        adc #>(-15)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
b6_loc_6E31:
        ; b6:6E31 LDA #$10 ; 다음 것까지 16 프레임
        lda #$10
        ; b6:6E33 STA <$1F,X
        ldy #31
        sta (rX),y
b6_loc_6E36:
        ; b6:6E36 RTS
        rts

; 발사대 A, 단계별.
launch_a_update:
        ; b6:6E37 LDU #launch_a_steps
        ldx #<(launch_a_steps)
        stx z:rU
        ldx #>(launch_a_steps)
        stx z:rU+1
        ; b6:6E3A LDA <$2A,X
        ldy #42
        lda (rX),y
        ; b6:6E3D LSLA
        asl a
        ; b6:6E3E JMP [A,U]
        tax
        jmp (T_b6_6E3E,x)

; 단계 0: 닫힌 채 기다림.
launch_a_wait:
        ; b6:6E46 DEC <$35,X
        ldy #53
        lda (rX),y
        dec a
        sta (rX),y
        ; b6:6E49 BNE b6_loc_6E56
        bne b6_loc_6E56
        ; b6:6E4B CLR <$19,X ; 그림 0
        ldy #25
        cla
        sta (rX),y
        ; b6:6E4E INC <$2A,X ; 단계 1
        ldy #42
        lda (rX),y
        inc a
        sta (rX),y
b6_loc_6E51:
        ; b6:6E51 LDA #$03 ; 그림당 3프레임
        lda #$03
        ; b6:6E53 STA <$35,X
        ldy #53
        sta (rX),y
b6_loc_6E56:
        ; b6:6E56 RTS
        rts

; 단계 1: 열림. 유형 $16의 제트팩 병사가 나온다.
launch_a_open:
        ; b6:6E57 DEC <$35,X
        ldy #53
        lda (rX),y
        dec a
        sta (rX),y
        ; b6:6E5A BNE b6_loc_6E56
        bne b6_loc_6E56
        ; b6:6E5C LDU #launch_a_codes
        ldx #<(launch_a_codes)
        stx z:rU
        ldx #>(launch_a_codes)
        stx z:rU+1
        ; b6:6E5F INC <$19,X ; 다음 그림
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; b6:6E62 LDA <$19,X
        ldy #25
        lda (rX),y
        ; b6:6E65 LDB A,U
        tay
        tax
        lda (rU),y
        sta z:rB
        sax
        ; b6:6E67 STB <$40,X ; 부분 4
        tax
        lda z:rB
        ldy #64
        sta (rX),y
        sax
        ; b6:6E6A CMPA #$04 ; 다 열렸나?
        cmp #$04
        ; b6:6E6C BNE b6_loc_6E51
        bne b6_loc_6E51
        ; b6:6E6E BSR launch_new_enemy ; 새 적 물체
        jsr launch_new_enemy
        ; b6:6E70 BCC b6_loc_6E76 ; 빈 슬롯 없음
        bcc b6_loc_6E76
        ; b6:6E72 LDA #$16 ; 유형 $16
        lda #$16
        ; b6:6E74 STA <<-$0F,U
        tax
        clc
        lda z:rU
        adc #<(-15)
        sta z:rP
        lda z:rU+1
        adc #>(-15)
        sta z:rP+1
        txa
        sta (rP)
b6_loc_6E76:
        ; b6:6E76 LDA #$08 ; 8프레임 동안 열려 있음
        lda #$08
        ; b6:6E78 STA <$35,X
        ldy #53
        sta (rX),y
        ; b6:6E7B INC <$2A,X
        ldy #42
        lda (rX),y
        inc a
        sta (rX),y
        ; b6:6E7E RTS
        rts

; 단계 2: 닫힘. 쉬는 시간은 난이도에 따라 다르다.
launch_a_close:
        ; b6:6E7F DEC <$35,X
        ldy #53
        lda (rX),y
        dec a
        sta (rX),y
        ; b6:6E82 BNE b6_loc_6EA0
        bne b6_loc_6EA0
        ; b6:6E84 LDU #launch_a_codes
        ldx #<(launch_a_codes)
        stx z:rU
        ldx #>(launch_a_codes)
        stx z:rU+1
        ; b6:6E87 DEC <$19,X ; 이전 그림
        ldy #25
        lda (rX),y
        dec a
        sta (rX),y
        ; b6:6E8A LDA <$19,X
        ldy #25
        lda (rX),y
        ; b6:6E8D LDB A,U
        tay
        tax
        lda (rU),y
        sta z:rB
        sax
        ; b6:6E8F STB <$40,X
        tax
        lda z:rB
        ldy #64
        sta (rX),y
        sax
        ; b6:6E92 TSTA
        tax
        ; b6:6E93 BNE b6_loc_6E51 ; 아직 닫히지 않음
        beq *+5
        jmp b6_loc_6E51
        ; b6:6E95 LDU #launch_a_pauses ; 멈춤
        ldx #<(launch_a_pauses)
        stx z:rU
        ldx #>(launch_a_pauses)
        stx z:rU+1
        ; b6:6E98 BSR launch_pause
        jsr launch_pause
        ; b6:6E9A STB <$35,X
        lda z:rB
        ldy #53
        sta (rX),y
        ; b6:6E9D CLR <$2A,X ; 단계 0
        ldy #42
        cla
        sta (rX),y
b6_loc_6EA0:
        ; b6:6EA0 RTS
        rts

; 난이도별 멈춤 시간, 플레이어에게 더 좋은 무기가 있으면 4프레임 짧다. 입력: U = 표. 출력: B = 프레임 수.
launch_pause:
        ; b6:6EA5 LDB <difficulty
        ldx z:difficulty
        stx z:rB
        ; b6:6EA7 LSRB  ; 0, 2, 4, 6을 0-3으로
        lsr z:rB
        ; b6:6EA8 LDB B,U
        ldy z:rB
        lda (rU),y
        sta z:rB
        ; b6:6EAA LDA p1_weapon
        lda a:p1_weapon
        ; b6:6EAD ANDA #$FE ; 플레이어 1의 무기, 비트 0은 따지지 않음
        and #$FE
        ; b6:6EAF STA <tmp54
        sta z:tmp54
        ; b6:6EB1 LDA p2_weapon
        lda a:p2_weapon
        ; b6:6EB4 ANDA #$FE ; 플레이어 2
        and #$FE
        ; b6:6EB6 ORA <tmp54
        ora z:tmp54
        ; b6:6EB8 BEQ b6_loc_6EBC
        beq b6_loc_6EBC
        ; b6:6EBA SUBB #$04 ; 4프레임 짧게
        lda z:rB
        sec
        sbc #$04
        sta z:rB
b6_loc_6EBC:
        ; b6:6EBC RTS
        rts

; 적 목록(X = $1660, $48 바이트 기록 10 개)에서 자리 하나를 잡는다. 출력: C = 1이고 U = 물체, 빈 자리가 없으면 C = 0.
launch_new_enemy:
        ; b6:6EBD LDU #soldiers
        ldx #<(soldiers)
        stx z:rU
        ldx #>(soldiers)
        stx z:rU+1
        ; b6:6EC0 LDA #$0A ; 슬롯 10개
        lda #$0A
b6_loc_6EC2:
        ; b6:6EC2 LDB <<-$10,U
        tax
        clc
        lda z:rU
        adc #<(-16)
        sta z:rP
        lda z:rU+1
        adc #>(-16)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sta z:rB
        sax
        ; b6:6EC4 BNE b6_loc_6EE6 ; 사용 중
        beq *+5
        jmp b6_loc_6EE6
        ; b6:6EC6 LDD #$0100 ; 상태 바이트 1: 사용 중, 보이지 않음; 상태 0
        stz z:rB
        lda #$01
        ; b6:6EC9 STA <<-$10,U
        tax
        clc
        lda z:rU
        adc #<(-16)
        sta z:rP
        lda z:rU+1
        adc #>(-16)
        sta z:rP+1
        txa
        sta (rP)
        ; b6:6ECB STB <<-$0E,U
        tax
        clc
        lda z:rU
        adc #<(-14)
        sta z:rP
        lda z:rU+1
        adc #>(-14)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; b6:6ECD LDA <<-$0C,X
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
        ; b6:6ECF SUBA #$24 ; 부분 1의 오른쪽으로 36 픽셀
        sec
        sbc #$24
        ; b6:6ED1 STA <<-$0C,U
        tax
        clc
        lda z:rU
        adc #<(-12)
        sta z:rP
        lda z:rU+1
        adc #>(-12)
        sta z:rP+1
        txa
        sta (rP)
        ; b6:6ED3 LDA <<-$0A,X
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
        ; b6:6ED5 SUBA #$1E ; 30 픽셀 더 높음
        sec
        sbc #$1E
        ; b6:6ED7 STA <<-$0A,U
        tax
        clc
        lda z:rU
        adc #<(-10)
        sta z:rP
        lda z:rU+1
        adc #>(-10)
        sta z:rP+1
        txa
        sta (rP)
        ; b6:6ED9 LDA #$01 ; 남은 명중 1회(b0:779F 에서 줄임)
        lda #$01
        ; b6:6EDB STA <$2E,U
        ldy #46
        sta (rU),y
        ; b6:6EDE PSHS U
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; b6:6EE0 BSR launch_choose_target ; 어느 플레이어를 노리는지
        jsr launch_choose_target
        ; b6:6EE2 PULS U
        plx
        stx z:rU+1
        plx
        stx z:rU
        ; b6:6EE4 COMA  ; C = 1: 만듦
        eor #$FF
        sec
        ; b6:6EE5 RTS
        rts
b6_loc_6EE6:
        ; b6:6EE6 LEAU <$48,U ; 다음 슬롯
        tay
        clc
        lda z:rU
        adc #72
        sta z:rU
        bcc L196_
        inc z:rU+1
L196_:
        tya
        ; b6:6EE9 DECA
        dec a
        ; b6:6EEA BNE b6_loc_6EC2
        beq *+5
        jmp b6_loc_6EC2
        ; b6:6EEC CLRA  ; C = 0; 관찰 안 됨: 늘 빈 자리가 있었음
        cla
        clc
        ; b6:6EED RTS
        rts

; 새 적의 표적 플레이어: +9 = $1210 또는 $12D0, 두 명이면 번갈아. 입력: U = 물체. (X를 쓰는 $B82D 와 같다.)
launch_choose_target:
        ; b6:6EEE LDA <players_active
        lda a:players_active
        ; b6:6EF0 CMPA #$01 ; 플레이어 1 혼자
        cmp #$01
        ; b6:6EF2 BEQ b6_loc_6F03
        beq b6_loc_6F03
        ; b6:6EF4 CMPA #$02 ; 플레이어 2 혼자
        cmp #$02
        ; b6:6EF6 BEQ b6_loc_6F09
        beq b6_loc_6F09
        ; b6:6EF8 LDA target_toggle
        lda a:target_toggle
        ; b6:6EFB EORA #$01 ; 둘 다: 지난번과 다른 쪽
        eor #$01
        ; b6:6EFD STA target_toggle
        sta a:target_toggle
        ; b6:6F00 TSTA
        tax
        ; b6:6F01 BNE b6_loc_6F09
        bne b6_loc_6F09
b6_loc_6F03:
        ; b6:6F03 LDD #$1210 ; 플레이어 1의 기록
        ldx #$10
        stx z:rB
        lda #$12
        ; b6:6F06 STD <<9,U
        ldy #9
        sta (rU),y
        tax
        lda z:rB
        iny
        sta (rU),y
        sax
        ; b6:6F08 RTS
        rts
b6_loc_6F09:
        ; b6:6F09 LDD #$12D0 ; 플레이어 2의 기록
        ldx #$D0
        stx z:rB
        lda #$12
        ; b6:6F0C STD <<9,U
        ldy #9
        sta (rU),y
        tax
        lda z:rB
        iny
        sta (rU),y
        sax
        ; b6:6F0E RTS
        rts

; 단계별 발사대 B.
launch_b_update:
        ; b6:6F0F LDU #launch_b_steps
        ldx #<(launch_b_steps)
        stx z:rU
        ldx #>(launch_b_steps)
        stx z:rU+1
        ; b6:6F12 LDA <$2B,X
        ldy #43
        lda (rX),y
        ; b6:6F15 LSLA
        asl a
        ; b6:6F16 JMP [A,U]
        tax
        jmp (T_b6_6F16,x)

; 단계 0: 닫힌 채 기다림.
launch_b_wait:
        ; b6:6F1E DEC <$2D,X
        ldy #45
        lda (rX),y
        dec a
        sta (rX),y
        ; b6:6F21 BNE b6_loc_6F2E
        bne b6_loc_6F2E
        ; b6:6F23 CLR <$18,X ; 그림 0
        ldy #24
        cla
        sta (rX),y
        ; b6:6F26 INC <$2B,X ; 단계 1
        ldy #43
        lda (rX),y
        inc a
        sta (rX),y
b6_loc_6F29:
        ; b6:6F29 LDA #$03 ; 그림당 3프레임
        lda #$03
        ; b6:6F2B STA <$2D,X
        ldy #45
        sta (rX),y
b6_loc_6F2E:
        ; b6:6F2E RTS
        rts

; 단계 1: 열림. 유형 $17의 제트팩 병사가 나온다.
launch_b_open:
        ; b6:6F2F DEC <$2D,X
        ldy #45
        lda (rX),y
        dec a
        sta (rX),y
        ; b6:6F32 BNE b6_loc_6F57
        bne b6_loc_6F57
        ; b6:6F34 LDU #launch_b_codes
        ldx #<(launch_b_codes)
        stx z:rU
        ldx #>(launch_b_codes)
        stx z:rU+1
        ; b6:6F37 INC <$18,X ; 다음 그림
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; b6:6F3A LDA <$18,X
        ldy #24
        lda (rX),y
        ; b6:6F3D LDB A,U
        tay
        tax
        lda (rU),y
        sta z:rB
        sax
        ; b6:6F3F STB <$28,X ; 부분 3
        tax
        lda z:rB
        ldy #40
        sta (rX),y
        sax
        ; b6:6F42 CMPA #$04 ; 다 열렸나?
        cmp #$04
        ; b6:6F44 BNE b6_loc_6F29
        bne b6_loc_6F29
        ; b6:6F46 JSR launch_new_enemy
        jsr launch_new_enemy
        ; b6:6F49 BCC b6_loc_6F4F ; 빈 슬롯 없음
        bcc b6_loc_6F4F
        ; b6:6F4B LDA #$17 ; 유형 $17
        lda #$17
        ; b6:6F4D STA <<-$0F,U
        tax
        clc
        lda z:rU
        adc #<(-15)
        sta z:rP
        lda z:rU+1
        adc #>(-15)
        sta z:rP+1
        txa
        sta (rP)
b6_loc_6F4F:
        ; b6:6F4F LDA #$08 ; 8프레임 동안 열려 있음
        lda #$08
        ; b6:6F51 STA <$2D,X
        ldy #45
        sta (rX),y
        ; b6:6F54 INC <$2B,X
        ldy #43
        lda (rX),y
        inc a
        sta (rX),y
b6_loc_6F57:
        ; b6:6F57 RTS
        rts

; 단계 2: 닫힌다.
launch_b_close:
        ; b6:6F58 DEC <$2D,X
        ldy #45
        lda (rX),y
        dec a
        sta (rX),y
        ; b6:6F5B BNE b6_loc_6F57
        bne b6_loc_6F57
        ; b6:6F5D LDU #launch_b_codes
        ldx #<(launch_b_codes)
        stx z:rU
        ldx #>(launch_b_codes)
        stx z:rU+1
        ; b6:6F60 DEC <$18,X ; 이전 그림
        ldy #24
        lda (rX),y
        dec a
        sta (rX),y
        ; b6:6F63 LDA <$18,X
        ldy #24
        lda (rX),y
        ; b6:6F66 LDB A,U
        tay
        tax
        lda (rU),y
        sta z:rB
        sax
        ; b6:6F68 STB <$28,X
        tax
        lda z:rB
        ldy #40
        sta (rX),y
        sax
        ; b6:6F6B TSTA
        tax
        ; b6:6F6C BNE b6_loc_6F29 ; 아직 닫히지 않음
        beq *+5
        jmp b6_loc_6F29
        ; b6:6F6E LDU #launch_b_pauses ; 멈춤
        ldx #<(launch_b_pauses)
        stx z:rU
        ldx #>(launch_b_pauses)
        stx z:rU+1
        ; b6:6F71 JSR launch_pause
        jsr launch_pause
        ; b6:6F74 STB <$2D,X
        lda z:rB
        ldy #45
        sta (rX),y
        ; b6:6F77 CLR <$2B,X ; 단계 0
        ldy #43
        cla
        sta (rX),y
        ; b6:6F7A RTS
        rts

; 상태 0: 준비.
lander_begin:
        ; b6:6F9E LDU #lander_anim_fall
        ldx #<(lander_anim_fall)
        stx z:rU
        ldx #>(lander_anim_fall)
        stx z:rU+1
        ; b6:6FA1 JSR anim1_start
        jsr anim1_start
        ; b6:6FA4 LDA #$C0 ; 보임, 맞을 수 있음
        lda #$C0
        ; b6:6FA6 STA <<-$10,X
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
        ; b6:6FA8 LDD #$FF80 ; 프레임당 반 픽셀 위로
        ldx #$80
        stx z:rB
        lda #$FF
        ; b6:6FAB STD ,X
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        ; b6:6FAD LDD #$0000 ; y 속도 0
        stz z:rB
        lda #$00
        ; b6:6FB0 STD <<-2,X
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
        ; b6:6FB2 INC <<-$0E,X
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
        ; b6:6FB4 RTS
        rts

; 상태 1: 떨어진다.
lander_fall:
        ; b6:6FB5 JSR anim1_update
        jsr anim1_update
        ; b6:6FB8 LDD ,X
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b6:6FBA ADDD #$0028 ; 중력
        tax
        clc
        lda z:rB
        adc #$28
        sta z:rB
        txa
        adc #$00
        ; b6:6FBD STD ,X
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        ; b6:6FBF JSR obj_add_speed
        jsr obj_add_speed
        ; b6:6FC2 LDA <<-$0A,X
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
        ; b6:6FC4 CMPA #$70 ; 땅은 x = $70
        cmp #$70
        ; b6:6FC6 BCS b6_loc_6FF5
        bcs *+5
        jmp b6_loc_6FF5
        ; b6:6FC8 LDU #lander_speeds
        ldx #<(lander_speeds)
        stx z:rU
        ldx #>(lander_speeds)
        stx z:rU+1
        ; b6:6FCB LDA p1_weapon
        lda a:p1_weapon
        ; b6:6FCE ANDA #$FE ; 플레이어 1의 무기가 더 좋은가?
        and #$FE
        ; b6:6FD0 STA <tmp54
        sta z:tmp54
        ; b6:6FD2 LDA p2_weapon
        lda a:p2_weapon
        ; b6:6FD5 ANDA #$FE ; 플레이어 2?
        and #$FE
        ; b6:6FD7 ORA <tmp54
        ora z:tmp54
        ; b6:6FD9 BEQ b6_loc_6FDF
        beq b6_loc_6FDF
        ; b6:6FDB LDA #$08 ; 그러면 최고 속도
        lda #$08
        ; b6:6FDD BRA b6_loc_6FE1
        bra b6_loc_6FE1
b6_loc_6FDF:
        ; b6:6FDF LDA <difficulty ; 아니면 난이도 스위치대로, 0, 2, 4, 6
        lda z:difficulty
b6_loc_6FE1:
        ; b6:6FE1 LDD A,U ; y 속도: 왼쪽으로
        tay
        lda (rU),y
        tax
        iny
        lda (rU),y
        sta z:rB
        txa
        ; b6:6FE3 STD <<-2,X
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
        ; b6:6FE5 LDA #$80 ; 왼쪽을 봄
        lda #$80
        ; b6:6FE7 STA <<-3,X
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

; 바닥에 닿음: 달리는 그림, 8프레임, 다음 상태. 유형 $17 도 쓴다.
lander_land:
        ; b6:6FE9 LDU #lander_anim_ground
        ldx #<(lander_anim_ground)
        stx z:rU
        ldx #>(lander_anim_ground)
        stx z:rU+1
        ; b6:6FEC JSR anim1_start
        jsr anim1_start
        ; b6:6FEF LDA #$08
        lda #$08
        ; b6:6FF1 STA <<5,X
        ldy #5
        sta (rX),y
        ; b6:6FF3 INC <<-$0E,X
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
b6_loc_6FF5:
        ; b6:6FF5 RTS
        rts

; 상태 2(유형 $17 은 3): 바닥에서 8프레임, 그 뒤 x 속도 없음.
lander_settle:
        ; b6:7000 DEC <<5,X
        ldy #5
        lda (rX),y
        dec a
        sta (rX),y
        ; b6:7002 BNE b6_loc_6FF5
        bne b6_loc_6FF5
        ; b6:7004 LDA #$C0 ; 192, 유형 $17 이 타이머로 씀
        lda #$C0
        ; b6:7006 STA <<5,X
        ldy #5
        sta (rX),y
        ; b6:7008 LDD #$0000 ; x 속도 0
        stz z:rB
        lda #$00
        ; b6:700B STD ,X
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        ; b6:700D INC <<-$0E,X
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
        ; b6:700F RTS
        rts

; 상태 3: 화면을 벗어날 때까지 계속 달린다.
lander_run:
        ; b6:7010 JSR anim1_update ; 그림
        jsr anim1_update
        ; b6:7013 JMP obj_add_speed ; 이동
        jmp obj_add_speed

; 상태 0: 준비.
diver_begin:
        ; b6:702E INC <<-$0E,X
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
        ; b6:7030 LDD #$80C0 ; 방향 0 = 왼쪽; 보임, 맞을 수 있음
        ldx #$C0
        stx z:rB
        lda #$80
        ; b6:7033 STA <<-3,X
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
        ; b6:7035 STB <<-$10,X
        tax
        clc
        lda z:rX
        adc #<(-16)
        sta z:rP
        lda z:rX+1
        adc #>(-16)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; b6:7037 LDA <<-$0C,X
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
        ; b6:7039 ADDA #$28 ; launch_new_enemy 가 놓은 곳보다 40 픽셀 더 왼쪽
        clc
        adc #$28
        ; b6:703B STA <<-$0C,X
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
        ; b6:703D LDU #diver_anim_fly
        ldx #<(diver_anim_fly)
        stx z:rU
        ldx #>(diver_anim_fly)
        stx z:rU+1
        ; b6:7040 JSR anim1_start
        jsr anim1_start
        ; b6:7043 JSR obj_speed_dir16
        jsr obj_speed_dir16
        ; b6:7046 BRA obj_half_speed ; 절반 속도
        jmp obj_half_speed

; 상태 1: y = $A0 이 될 때까지 왼쪽으로 난다.
diver_fly:
        ; b6:7048 JSR anim1_update
        jsr anim1_update
        ; b6:704B JSR obj_add_speed
        jsr obj_add_speed
        ; b6:704E LDA <<-$0C,X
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
        ; b6:7050 CMPA #$A0 ; 아직 덜 감
        cmp #$A0
        ; b6:7052 BCS b6_loc_7061
        bcc b6_loc_7061
        ; b6:7054 INC <<-$0E,X ; 상태 2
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

; 방향을 한 칸 더 아래로, 새 속도, 다음 회전까지 8프레임.
diver_turn:
        ; b6:7056 BSR diver_dir_next
        jsr diver_dir_next
        ; b6:7058 JSR obj_speed_dir16
        jsr obj_speed_dir16
        ; b6:705B BSR obj_half_speed
        jsr obj_half_speed
        ; b6:705D LDA #$08 ; 프레임 수
        lda #$08
        ; b6:705F STA <<5,X
        ldy #5
        sta (rX),y
b6_loc_7061:
        ; b6:7061 RTS
        rts

; 방향 + 1, 최대 4 = 똑바로 아래.
diver_dir_next:
        ; b6:7062 INC <<-3,X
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
        inc a
        sta (rP)
        ; b6:7064 LDA <<-3,X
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
        ; b6:7066 CMPA #$85 ; 4를 넘음
        cmp #$85
        ; b6:7068 BCS b6_loc_706C
        bcc b6_loc_706C
        ; b6:706A DEC <<-3,X ; 다시 4로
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
        dec a
        sta (rP)
b6_loc_706C:
        ; b6:706C RTS
        rts

; 두 속도를 모두 반으로 줄인다. 입력: X = 물체.
obj_half_speed:
        ; b6:706D LDD <<-2,X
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
        ; b6:706F ASRA  ; y
        cmp #$80
        ror a
        ; b6:7070 RORB
        ror z:rB
        ; b6:7071 STD <<-2,X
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
        ; b6:7073 LDD ,X
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b6:7075 ASRA  ; x
        cmp #$80
        ror a
        ; b6:7076 RORB
        ror z:rB
        ; b6:7077 STD ,X
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        ; b6:7079 RTS
        rts

; 상태 2: 바닥에 닿을 때까지 8프레임마다 아래로 돈다.
diver_dive:
        ; b6:707A JSR anim1_update
        jsr anim1_update
        ; b6:707D JSR obj_add_speed
        jsr obj_add_speed
        ; b6:7080 JSR diver_tile_at_player ; 여기서 찾은 타일은 쓰지 않음(없앤 검사의 무해한 흔적)
        jsr diver_tile_at_player
        ; b6:7083 LDA <<-$0A,X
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
        ; b6:7085 CMPA #$71 ; 땅은 x = $72
        cmp #$71
        ; b6:7087 BHI b6_loc_7090
        beq L197_
        bcs b6_loc_7090
L197_:
        ; b6:7089 DEC <<5,X
        ldy #5
        lda (rX),y
        dec a
        sta (rX),y
        ; b6:708B BNE b6_loc_708F
        bne b6_loc_708F
        ; b6:708D BSR diver_turn ; 다음 방향
        jsr diver_turn
b6_loc_708F:
        ; b6:708F RTS
        rts
b6_loc_7090:
        ; b6:7090 LDD #$FF00 ; 착지: 프레임당 1픽셀 오른쪽으로
        stz z:rB
        lda #$FF
        ; b6:7093 STD <<-2,X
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
        ; b6:7095 CLR <<-3,X ; 오른쪽을 봄
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        cla
        sta (rP)
        ; b6:7097 JMP lander_land ; 상태 3
        jmp lander_land

; 상태 4: 384 프레임 동안 달린 뒤 그림을 바꾸고 떠오른다.
diver_roll:
        ; b6:709A JSR lander_run
        jsr lander_run
        ; b6:709D LDA <frame_count ; 한 프레임 걸러
        lda a:frame_count
        ; b6:709F ANDA #$01
        and #$01
        ; b6:70A1 BNE b6_loc_70B0
        bne b6_loc_70B0
        ; b6:70A3 DEC <<5,X ; 192 단계, lander_settle 이 설정
        ldy #5
        lda (rX),y
        dec a
        sta (rX),y
        ; b6:70A5 BNE b6_loc_70B0
        bne b6_loc_70B0
        ; b6:70A7 LDA #$B8 ; 다른 그림
        lda #$B8
        ; b6:70A9 STA <<-8,X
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
        ; b6:70AB LDD #$FF80 ; 프레임당 반 픽셀 위로
        ldx #$80
        stx z:rB
        lda #$FF
        ; b6:70AE STD ,X
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
b6_loc_70B0:
        ; b6:70B0 RTS
        rts

; 상태 -1, 유형 $16, $17: 파괴됨, 폭발을 시작한다.
launch_explode_start:
        ; b6:70B1 LDU #launch_anim_explode
        ldx #<(launch_anim_explode)
        stx z:rU
        ldx #>(launch_anim_explode)
        stx z:rU+1
        ; b6:70B4 JSR anim1_start
        jsr anim1_start
        ; b6:70B7 LDA #$20 ; 32프레임
        lda #$20
        ; b6:70B9 STA <<5,X
        ldy #5
        sta (rX),y
        ; b6:70BB DEC <<-$0E,X ; 상태 -2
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
        ; b6:70BD RTS
        rts

; 상태 -2: 폭발, 그 뒤 자리가 빈다.
launch_explode:
        ; b6:70BE JSR anim1_update
        jsr anim1_update
        ; b6:70C1 DEC <<5,X
        ldy #5
        lda (rX),y
        dec a
        sta (rX),y
        ; b6:70C3 BNE b6_loc_70C7
        bne b6_loc_70C7
        ; b6:70C5 CLR <<-$10,X ; 비어 있음
        tax
        clc
        lda z:rX
        adc #<(-16)
        sta z:rP
        lda z:rX+1
        adc #>(-16)
        sta z:rP+1
        txa
        cla
        sta (rP)
b6_loc_70C7:
        ; b6:70C7 RTS
        rts

; 머리가 있는 한 부분짜리 애니메이션을 시작한다. 입력: X = 물체, U = 데이터(속성, 색, 항목들).
anim1_start:
        ; b6:70F2 LEAU <<2,U ; 첫 항목
        inc z:rU
        bne L198_
        inc z:rU+1
L198_:
        inc z:rU
        bne L199_
        inc z:rU+1
L199_:
        ; b6:70F4 STU <<-6,X
        tax
        clc
        lda z:rX
        adc #<(-6)
        sta z:rP
        lda z:rX+1
        adc #>(-6)
        sta z:rP+1
        txa
        lda z:rU+1
        sta (rP)
        lda z:rU
        ldy #1
        sta (rP),y
        ; b6:70F6 LDA #$0B ; +4 = $0B
        lda #$0B
        ; b6:70F8 STA <<4,X
        ldy #4
        sta (rX),y
        ; b6:70FA LDA <<-2,U ; 속성
        tax
        clc
        lda z:rU
        adc #<(-2)
        sta z:rP
        lda z:rU+1
        adc #>(-2)
        sta z:rP+1
        txa
        lda (rP)
        ; b6:70FC STA <<3,X
        ldy #3
        sta (rX),y
        ; b6:70FE LDA <<1,U ; 프레임 수, b7 = 끝 표시
        ldy #1
        lda (rU),y
        ; b6:7100 ANDA #$7F
        and #$7F
        ; b6:7102 STA <<-4,X
        tax
        clc
        lda z:rX
        adc #<(-4)
        sta z:rP
        lda z:rX+1
        adc #>(-4)
        sta z:rP+1
        txa
        sta (rP)
        ; b6:7104 LDA ,U ; 스프라이트 코드
        lda (rU)
        ; b6:7106 LDB <<-1,U ; 색, 팔레트 번호 0
        tax
        clc
        lda z:rU
        adc #<(-1)
        sta z:rP
        lda z:rU+1
        adc #>(-1)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sta z:rB
        sax
        ; b6:7108 ANDB #$0F
        tax
        lda z:rB
        and #$0F
        sta z:rB
        sax
        ; b6:710A STD <<-8,X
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
        lda z:rB
        ldy #1
        sta (rP),y
        ; b6:710C RTS
        rts

; 표적 플레이어가 x로 16 픽셀 안에 있을 때 물체 아래의 타일 종류. 입력: X = 물체, +9 = 표적. 출력: A = $4800 맵의 종류, 가깝지 않으면 0.
diver_tile_at_player:
        ; b6:710D LDA <<-$0A,X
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
        ; b6:710F LDU <<9,X ; 표적 플레이어
        tax
        ldy #9
        lda (rX),y
        sta z:rU+1
        iny
        lda (rX),y
        sta z:rU
        sax
        ; b6:7111 SUBA <<-$0A,U
        tax
        clc
        lda z:rU
        adc #<(-10)
        sta z:rP
        lda z:rU+1
        adc #>(-10)
        sta z:rP+1
        txa
        sec
        sbc (rP)
        ; b6:7113 ADDA #$10
        clc
        adc #$10
        ; b6:7115 CMPA #$21
        cmp #$21
        ; b6:7117 BHI b6_loc_713D ; 높이가 다름
        beq L200_
        bcc *+5
        jmp b6_loc_713D
L200_:
        ; b6:7119 LDA <<-$0C,X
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
        ; b6:711B ADDA #$10 ; 물체의 가운데, y
        clc
        adc #$10
        ; b6:711D LDB <<-$0A,X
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
        ; b6:711F ADDB #$20 ; x
        tax
        lda z:rB
        clc
        adc #$20
        sta z:rB
        sax
        ; b6:7121 LDU #K2_WORK
        ldx #<(K2_WORK)
        stx z:rU
        ldx #>(K2_WORK)
        stx z:rU+1
        ; b6:7124 STD <tmpa4
        sta z:tmpa4
        ldx z:rB
        stx z:tmpa4+1
        ; b6:7126 CLRA
        cla
        ; b6:7127 LDB <scroll_y_next ; 다음 프레임의 스크롤 y
        ldx z:scroll_y_next
        stx z:rB
        ; b6:7129 ADDB <tmpa4
        tax
        lda z:rB
        clc
        adc z:tmpa4
        sta z:rB
        sax
        ; b6:712B ANDB #$F8 ; 행당 8픽셀 ...
        tax
        lda z:rB
        and #$F8
        sta z:rB
        sax
        ; b6:712D LSLB  ; ... * 4 = 행당 타일 32 개
        asl z:rB
        ; b6:712E ROLA
        rol a
        ; b6:712F LSLB
        asl z:rB
        ; b6:7130 ROLA
        rol a
        ; b6:7131 ANDA #$03 ; 맵은 32 행마다 처음으로 돌아감
        and #$03
        ; b6:7133 LEAU D,U
        tax
        clc
        lda z:rB
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        ; b6:7135 LDB <tmpa5
        ldx z:tmpa5
        stx z:rB
        ; b6:7137 LSRB  ; x / 8 = 열
        lsr z:rB
        ; b6:7138 LSRB
        lsr z:rB
        ; b6:7139 LSRB
        lsr z:rB
        ; b6:713A LDA B,U ; 타일 종류
        ldy z:rB
        lda (rU),y
        ; b6:713C RTS
        rts
b6_loc_713D:
        ; b6:713D CLRA  ; A = 0: 아무것도 없음
        cla
        ; b6:713E RTS
        rts
