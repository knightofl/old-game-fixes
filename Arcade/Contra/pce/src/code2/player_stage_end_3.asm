; CODE2: 아케이드 코드 9DC8 - A02B 를 옮긴 것(원본: src/main/player_stage_end.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 모든 보통 스테이지의 버튼 1. 한 번 누르면 한 발; 기관총만 4프레임마다 반복한다.
player_shoot:
        ; 9DC8 LDA <cur_input_prev
        lda z:cur_input_prev
        ; 9DCA ANDA #$10
        and #$10
        ; 9DCC BEQ loc_9DE0 ; 새로 누름
        beq loc_9DE0
        ; 9DCE LDA <<5,X
        ldy #5
        lda (rX),y
        ; 9DD0 ANDA #$1F
        and #$1F
        ; 9DD2 CMPA #$04 ; 기관총
        cmp #$04
        ; 9DD4 LBNE player_no_shot
        beq *+5
        jmp player_no_shot
        ; 9DD8 LDA <frame_count
        lda a:frame_count
        ; 9DDA ANDA #$03
        and #$03
        ; 9DDC LBNE player_no_shot ; 4프레임마다
        beq *+5
        jmp player_no_shot
loc_9DE0:
        ; 9DE0 LDY #player_shot_ptrs
        ldx #<(player_shot_ptrs)
        stx z:rY
        ldx #>(player_shot_ptrs)
        stx z:rY+1
        ; 9DE4 LDA <<-$0D,X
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
        ; 9DE6 LSLA  ; 플레이어 번호 x 2
        asl a
        ; 9DE7 LDY A,Y
        tay
        lda (rY),y
        sta z:rT
        iny
        lda (rY),y
        sta z:rY
        lda z:rT
        sta z:rY+1
        ; 9DEA LDA <<5,X
        ldy #5
        lda (rX),y
        ; 9DEC BITA #$02
        bit #$02
        ; 9DEE LBNE shoot_laser ; 레이저 또는 스프레드
        beq *+5
        jmp shoot_laser
        ; 9DF2 CLR <tmp54
        stz z:tmp54
loc_9DF4:
        ; 9DF4 LDA <<-$10,Y
        tax
        clc
        lda z:rY
        adc #<(-16)
        sta z:rP
        lda z:rY+1
        adc #>(-16)
        sta z:rP+1
        txa
        lda (rP)
        ; 9DF6 BPL loc_9E0A ; 빈 기록
        bpl loc_9E0A
        ; 9DF8 LEAY <$18,Y
        tay
        clc
        lda z:rY
        adc #24
        sta z:rY
        bcc L333_
        inc z:rY+1
L333_:
        tya
        ; 9DFB INC <tmp54
        inc z:tmp54
        ; 9DFD LDA <tmp54
        lda z:tmp54
        ; 9DFF CMPA #$09 ; 플레이어마다 탄 9개
        cmp #$09
        ; 9E01 BNE loc_9DF4
        bne loc_9DF4
        ; 9E03 JMP player_no_shot ; 빈 것 없음
        jmp player_no_shot
loc_9E0A:
        ; 9E0A LDU #shot_flip_8
        ldx #<(shot_flip_8)
        stx z:rU
        ldx #>(shot_flip_8)
        stx z:rU+1
        ; 9E0D LDA <$18,X ; 총 각도 / 4 = 8방향
        ldy #24
        lda (rX),y
        ; 9E10 LSRA
        lsr a
        ; 9E11 LSRA
        lsr a
        ; 9E12 LDA A,U
        tay
        lda (rU),y
        ; 9E14 STA <<-3,Y ; 그림과 뒤집기 비트
        php
        tax
        clc
        lda z:rY
        adc #<(-3)
        sta z:rP
        lda z:rY+1
        adc #>(-3)
        sta z:rP+1
        txa
        sta (rP)
        plp
        ; 9E16 LDA <<5,X
        ldy #5
        lda (rX),y
        ; 9E18 BITA #$10
        bit #$10
        ; 9E1A BNE shoot_fire ; 파이어
        beq *+5
        jmp shoot_fire
        ; 9E1C ANDA #$04
        and #$04
        ; 9E1E BNE loc_9E38 ; 기관총
        bne loc_9E38
        ; 9E20 PSHS Y
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ; 9E22 LDB #$0F ; 소리: 소총
        ldx #$0F
        stx z:rB
        ; 9E24 JSR sound_request
        jsr sound_request
        ; 9E27 PULS Y
        plx
        stx z:rY+1
        plx
        stx z:rY
        ; 9E29 PSHS Y,X
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ; 9E2B TFR Y,X
        ldx z:rY
        stx z:rX
        ldx z:rY+1
        stx z:rX+1
        ; 9E2D LDU #pshot_rifle_pics ; 소총 그림, 3방향
        ldx #<(pshot_rifle_pics)
        stx z:rU
        ldx #>(pshot_rifle_pics)
        stx z:rU+1
        ; 9E30 JSR script_set_by_dir
        jsr script_set_by_dir
        ; 9E33 PULS X,Y
        plx
        stx z:rX+1
        plx
        stx z:rX
        plx
        stx z:rY+1
        plx
        stx z:rY
        ; 9E35 JMP shoot_start
        jmp shoot_start
loc_9E38:
        ; 9E38 PSHS Y
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ; 9E3A LDB #$11 ; 소리: 기관총
        ldx #$11
        stx z:rB
        ; 9E3C JSR sound_request
        jsr sound_request
        ; 9E3F PULS Y
        plx
        stx z:rY+1
        plx
        stx z:rY
        ; 9E41 PSHS Y,X
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ; 9E43 TFR Y,X
        ldx z:rY
        stx z:rX
        ldx z:rY+1
        stx z:rX+1
        ; 9E45 LDU #pshot_machine_gun_pics ; 기관총 그림
        ldx #<(pshot_machine_gun_pics)
        stx z:rU
        ldx #>(pshot_machine_gun_pics)
        stx z:rU+1
        ; 9E48 JSR script_set_by_dir
        jsr script_set_by_dir
        ; 9E4B PULS X,Y
        plx
        stx z:rX+1
        plx
        stx z:rX
        plx
        stx z:rY+1
        plx
        stx z:rY
        ; 9E4D JMP shoot_start
        jmp shoot_start

; 파이어: 똑바로 나는 중심 둘레를 돈다.
shoot_fire:
        ; 9E68 LDU #fire_phase_table
        ldx #<(fire_phase_table)
        stx z:rU
        ldx #>(fire_phase_table)
        stx z:rU+1
        ; 9E6B LDA <<-3,X ; 방향 0-7
        php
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
        plp
        ; 9E6D ANDA #$07
        and #$07
        ; 9E6F LDA A,U
        tay
        lda (rU),y
        ; 9E71 STA <<2,Y ; 원 위의 시작 위상
        ldy #2
        sta (rY),y
        ; 9E73 PSHS Y
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ; 9E75 LDB #$12 ; 소리: 파이어
        ldx #$12
        stx z:rB
        ; 9E77 JSR sound_request
        jsr sound_request
        ; 9E7A PULS Y
        plx
        stx z:rY+1
        plx
        stx z:rY
        ; 9E7C LDD #$3F01 ; 그림 코드와 색
        ldx #$01
        stx z:rB
        lda #$3F
        ; 9E7F STD <<-8,Y
        tax
        clc
        lda z:rY
        adc #<(-8)
        sta z:rP
        lda z:rY+1
        adc #>(-8)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
        ; 9E81 LDD #$800C ; +3 속성, +4 애니메이션 없는 한 장 그림
        ldx #$0C
        stx z:rB
        lda #$80
        ; 9E84 STD <<3,Y
        ldy #3
        sta (rY),y
        lda z:rB
        iny
        sta (rY),y
        ; 9E86 LDA #$06
        lda #$06
        ; 9E88 STA IO_BANKSWITCH
        jsr setbank
        ; 9E8B JSR shot_side_init ; 총 각도별 속도
        jsr shot_side_init
        ; 9E8E JSR shot_side_start ; 총구에서 시작
        jsr far_s_shot_side_start
        ; 9E91 LDU #K2_SPRITES1+$310 ; 중심 목록, 플레이어마다 $24 바이트
        ldx #<(demo_p2_delay+$02)
        stx z:rU
        ldx #>(demo_p2_delay+$02)
        stx z:rU+1
        ; 9E94 LDA <<-$0D,X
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
        ; 9E96 BEQ loc_9E9B
        beq loc_9E9B
        ; 9E98 LEAU <$24,U
        tay
        clc
        lda z:rU
        adc #36
        sta z:rU
        bcc L334_
        inc z:rU+1
L334_:
        tya
loc_9E9B:
        ; 9E9B LDA <tmp54 ; 탄 번호 x 4
        lda z:tmp54
        ; 9E9D LSLA
        asl a
        ; 9E9E LSLA  ; 탄마다 4바이트
        asl a
        ; 9E9F LEAU A,U
        clx
        tay
        bpl L335_
        dex
L335_:
        clc
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        ; 9EA1 LDD <<-2,Y ; 중심은 4단계 앞에서 시작
        tax
        clc
        lda z:rY
        adc #<(-2)
        sta z:rP
        lda z:rY+1
        adc #>(-2)
        sta z:rP+1
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
        ; 9EA3 LSLB
        asl z:rB
        ; 9EA4 ROLA
        rol a
        ; 9EA5 LSLB
        asl z:rB
        ; 9EA6 ROLA
        rol a
        ; 9EA7 ADDD <<-$0C,Y
        tax
        clc
        lda z:rY
        adc #<(-12)
        sta z:rP
        lda z:rY+1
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
        ; 9EA9 STD ,U
        sta (rU)
        lda z:rB
        ldy #1
        sta (rU),y
        ; 9EAB LDD ,Y ; 높이도 같다
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        ; 9EAD LSLB
        asl z:rB
        ; 9EAE ROLA
        rol a
        ; 9EAF LSLB
        asl z:rB
        ; 9EB0 ROLA
        rol a
        ; 9EB1 ADDD <<-$0A,Y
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
        clc
        lda z:rB
        ldy #1
        adc (rP),y
        sta z:rB
        txa
        dey
        adc (rP),y
        ; 9EB3 STD <<2,U
        ldy #2
        sta (rU),y
        lda z:rB
        iny
        sta (rU),y
        ; 9EB5 JMP player_shot_pose
        jmp player_shot_pose
shoot_laser:
        ; 9EC0 ANDA #$08
        and #$08
        ; 9EC2 BNE shoot_spread ; 스프레드
        beq *+5
        jmp shoot_spread
        ; 9EC4 PSHS Y
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ; 9EC6 LDD #$0009 ; 새 레이저는 이전 탄을 없앤다
        ldx #$09
        stx z:rB
        lda #$00
loc_9EC9:
        ; 9EC9 STA <<-$10,Y
        php
        tax
        clc
        lda z:rY
        adc #<(-16)
        sta z:rP
        lda z:rY+1
        adc #>(-16)
        sta z:rP+1
        txa
        sta (rP)
        plp
        ; 9ECB LEAY <$18,Y ; 다음 기록
        php
        tay
        clc
        lda z:rY
        adc #24
        sta z:rY
        bcc L336_
        inc z:rY+1
L336_:
        tya
        plp
        ; 9ECE DECB
        dec z:rB
        ; 9ECF BNE loc_9EC9
        bne loc_9EC9
        ; 9ED1 PULS Y
        plx
        stx z:rY+1
        plx
        stx z:rY
        ; 9ED3 LDA #$10 ; 16 단계 빔, $9213 참고
        lda #$10
        ; 9ED5 STA <<2,Y
        ldy #2
        sta (rY),y
        ; 9ED7 PSHS Y
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ; 9ED9 LDB #$10 ; 소리: 레이저
        ldx #$10
        stx z:rB
        ; 9EDB JSR sound_request
        jsr sound_request
        ; 9EDE PULS Y
        plx
        stx z:rY+1
        plx
        stx z:rY
        ; 9EE0 LDU #shot_flip_16 ; 16 방향
        ldx #<(shot_flip_16)
        stx z:rU
        ldx #>(shot_flip_16)
        stx z:rU+1
        ; 9EE3 LDA <$18,X
        ldy #24
        lda (rX),y
        ; 9EE6 LSRA
        lsr a
        ; 9EE7 LDA A,U
        tay
        lda (rU),y
        ; 9EE9 STA <<-3,Y
        tax
        clc
        lda z:rY
        adc #<(-3)
        sta z:rP
        lda z:rY+1
        adc #>(-3)
        sta z:rP+1
        txa
        sta (rP)
        ; 9EEB PSHS Y,X
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ; 9EED TFR Y,X
        ldx z:rY
        stx z:rX
        ldx z:rY+1
        stx z:rX+1
        ; 9EEF LDU #pshot_laser_pics ; 레이저 그림
        ldx #<(pshot_laser_pics)
        stx z:rU
        ldx #>(pshot_laser_pics)
        stx z:rU+1
        ; 9EF2 JSR script_set_by_dir
        jsr script_set_by_dir
        ; 9EF5 PULS X,Y
        plx
        stx z:rX+1
        plx
        stx z:rX
        ; 9EF7 LDA #$06
        lda #$06
        ; 9EF9 STA IO_BANKSWITCH
        jsr setbank
        ; 9EFC JSR shot_side_init ; 총 각도별 속도
        jsr shot_side_init
        ; 9EFF JSR shot_side_start
        jsr far_s_shot_side_start
        ; 9F02 LDA <<-$0C,Y ; 위치와 속도는 다음 마디들을 위해 보관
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
        ; 9F04 LDB <<-$0A,Y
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
        ; 9F06 STD <$30,X ; 시작 위치
        ldy #48
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; 9F09 LDD <<-2,Y
        tax
        clc
        lda z:rY
        adc #<(-2)
        sta z:rP
        lda z:rY+1
        adc #>(-2)
        sta z:rP+1
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
        ; 9F0B STD <$42,X ; 좌우 속도
        ldy #66
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; 9F0E LDD ,Y
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        ; 9F10 STD <$44,X ; 높이 속도
        ldy #68
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; 9F13 JMP player_shot_pose
        jmp player_shot_pose

; 스프레드: 빈 기록에 최대 5발, 각도 0, -1, +1, -2, +2(한 바퀴는 32 단계).
shoot_spread:
        ; 9F16 LDD #$0509 ; 탄 5발, 기록 9개
        ldx #$09
        stx z:rB
        lda #$05
        ; 9F19 STD <tmp55
        sta z:tmp55
        ldx z:rB
        stx z:tmp55+1
        ; 9F1B LDA <$18,X
        ldy #24
        lda (rX),y
        ; 9F1E STA <tmp57 ; 실제 총 각도, +$18 은 탄마다 바뀐다
        sta z:tmp57
        ; 9F20 PSHS Y
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ; 9F22 LDB #$13 ; 소리: 스프레드
        ldx #$13
        stx z:rB
        ; 9F24 JSR sound_request
        jsr sound_request
        ; 9F27 PULS Y
        plx
        stx z:rY+1
        plx
        stx z:rY
loc_9F29:
        ; 9F29 LDA <<-$10,Y
        tax
        clc
        lda z:rY
        adc #<(-16)
        sta z:rP
        lda z:rY+1
        adc #>(-16)
        sta z:rP+1
        txa
        lda (rP)
        ; 9F2B BMI loc_9F79 ; 쓰고 있는 기록
        bpl *+5
        jmp loc_9F79
        ; 9F2D LDU #shot_flip_8
        ldx #<(shot_flip_8)
        stx z:rU
        ldx #>(shot_flip_8)
        stx z:rU+1
        ; 9F30 LDA <$18,X
        ldy #24
        lda (rX),y
        ; 9F33 LSRA
        lsr a
        ; 9F34 LSRA
        lsr a
        ; 9F35 LDA A,U ; 그림과 뒤집기 비트
        tay
        lda (rU),y
        ; 9F37 STA <<-3,Y
        tax
        clc
        lda z:rY
        adc #<(-3)
        sta z:rP
        lda z:rY+1
        adc #>(-3)
        sta z:rP+1
        txa
        sta (rP)
        ; 9F39 PSHS Y,X
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ; 9F3B TFR Y,X
        ldx z:rY
        stx z:rX
        ldx z:rY+1
        stx z:rX+1
        ; 9F3D LDU #pshot_spread_script ; 커지는 탄 애니메이션
        ldx #<(pshot_spread_script)
        stx z:rU
        ldx #>(pshot_spread_script)
        stx z:rU+1
        ; 9F40 JSR script_set
        jsr script_set
        ; 9F43 PULS X,Y
        plx
        stx z:rX+1
        plx
        stx z:rX
        plx
        stx z:rY+1
        plx
        stx z:rY
        ; 9F45 LDA #$06
        lda #$06
        ; 9F47 STA IO_BANKSWITCH
        jsr setbank
        ; 9F4A JSR shot_side_init ; 바뀐 각도에 따른 속도
        jsr shot_side_init
        ; 9F4D LDA <tmp55
        lda z:tmp55
        ; 9F4F CMPA #$05 ; 다섯 중 첫 탄: 그 총구 위치를 나머지에도 쓴다
        cmp #$05
        ; 9F51 BEQ loc_9F5C
        beq loc_9F5C
        ; 9F53 LDD <$30,X ; 나머지는 같은 자리에서 시작
        ldy #49
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; 9F56 STA <<-$0C,Y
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
        ; 9F58 STB <<-$0A,Y
        tax
        clc
        lda z:rY
        adc #<(-10)
        sta z:rP
        lda z:rY+1
        adc #>(-10)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; 9F5A BRA loc_9F66
        bra loc_9F66
loc_9F5C:
        ; 9F5C JSR shot_side_start ; 첫 탄: 총구 위치
        jsr far_s_shot_side_start
        ; 9F5F LDA <<-$0C,Y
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
        ; 9F61 LDB <<-$0A,Y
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
        ; 9F63 STD <$30,X ; 나머지를 위해 보관
        ldy #48
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
loc_9F66:
        ; 9F66 LDU #spread_angles ; 다음 탄의 각도
        ldx #<(spread_angles)
        stx z:rU
        ldx #>(spread_angles)
        stx z:rU+1
        ; 9F69 LDA <tmp55
        lda z:tmp55
        ; 9F6B DECA
        dec a
        ; 9F6C LDA A,U
        tay
        lda (rU),y
        ; 9F6E ADDA <tmp57 ; 실제 각도 더하기 오프셋
        clc
        adc z:tmp57
        ; 9F70 ANDA #$1F
        and #$1F
        ; 9F72 STA <$18,X
        ldy #24
        sta (rX),y
        ; 9F75 DEC <tmp55
        dec z:tmp55
        ; 9F77 BEQ loc_9F82 ; 5발을 모두 만듦
        beq loc_9F82
loc_9F79:
        ; 9F79 LEAY <$18,Y
        tay
        clc
        lda z:rY
        adc #24
        sta z:rY
        bcc L337_
        inc z:rY+1
L337_:
        tya
        ; 9F7C DEC <tmp56
        dec z:tmp56
        ; 9F7E BEQ loc_9F82 ; 남은 기록 없음
        beq loc_9F82
        ; 9F80 BRA loc_9F29
        jmp loc_9F29
loc_9F82:
        ; 9F82 LDA <tmp57 ; 실제 총 각도로 되돌린다
        lda z:tmp57
        ; 9F84 STA <$18,X
        ldy #24
        sta (rX),y
        ; 9F87 LDA <tmp55
        lda z:tmp55
        ; 9F89 CMPA #$05
        cmp #$05
        ; 9F8B LBNE player_shot_pose ; 적어도 하나는 만들었다
        bne player_shot_pose
        ; 9F8F JMP player_no_shot
        jmp player_no_shot
shoot_start:
        ; 9F97 LDA #$06
        lda #$06
        ; 9F99 STA IO_BANKSWITCH
        jsr setbank
        ; 9F9C JSR shot_side_init ; 총 각도별 속도
        jsr shot_side_init
        ; 9F9F JSR shot_side_start ; 총구에서 시작
        jsr far_s_shot_side_start

; 탄 생성됨: 이미 진행 중인 자세가 없으면 표 $9FB1 에서 상태별 사격 자세를 고른다.
player_shot_pose:
        ; 9FA2 LDA <$1E,X
        ldy #30
        lda (rX),y
        ; 9FA5 LBNE player_move ; 자세 고정됨: 이동만
        beq *+5
        jmp player_move
        ; 9FA9 LDU #pl_anim_state_table
        ldx #<(pl_anim_state_table)
        stx z:rU
        ldx #>(pl_anim_state_table)
        stx z:rU+1
        ; 9FAC LDA <<-$0F,X ; 상태 -> 자세 처리 루틴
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
        ; 9FAE LSLA
        asl a
        ; 9FAF JMP [A,U]
        tax
        jmp (T_9FAF,x)

; 플레이어 상태 3: 표 $6260 / $627A 의 몸통과 다리 스크립트(둘째는 방향 -3으로도 인덱싱한다)
pl_anim_state3:
        ; 9FB9 LDU #pl_anim_body_water
        ldx #<(pl_anim_body_water)
        stx z:rU
        ldx #>(pl_anim_body_water)
        stx z:rU+1
        ; 9FBC JSR script_set_body ; 스프라이트 부분 1의 스크립트를 설정한다
        jsr script_set_body
        ; 9FBF LDU #pl_anim_legs_water_by_dir
        ldx #<(pl_anim_legs_water_by_dir)
        stx z:rU
        ldx #>(pl_anim_legs_water_by_dir)
        stx z:rU+1
        ; 9FC2 JSR script_set_upper_dir ; 부분 2과 3
        jsr script_set_upper_dir
        ; 9FC5 JMP player_move
        jmp player_move

; 플레이어 상태 0: 누르고 있는 방향 키에 따른 스크립트
pl_anim_ground:
        ; 9FC8 LDA <cur_input
        lda z:cur_input
        ; 9FCA BITA #$0F ; 좌, 우, 상, 하 중 하나가 눌림
        bit #$0F
        ; 9FCC BEQ pl_anim_idle
        beq pl_anim_idle
        ; 9FCE ANDA #$0B ; 위만 누른 경우는 따로 처리
        and #$0B
        ; 9FD0 BEQ pl_anim_up
        beq pl_anim_up
        ; 9FD2 LDU #pl_anim_legs_by_dir ; 좌, 우, 하가 든 방향: 방향 -3 으로 스크립트 선택
        ldx #<(pl_anim_legs_by_dir)
        stx z:rU
        ldx #>(pl_anim_legs_by_dir)
        stx z:rU+1
        ; 9FD5 JSR script_set_upper_dir
        jsr script_set_upper_dir
        ; 9FD8 JMP player_move
        jmp player_move
pl_anim_up:
        ; 9FDB LDA <stage_type
        lda z:stage_type
        ; 9FDD BEQ pl_anim_type0 ; 스테이지 종류 0은 공통 스크립트 하나를 쓴다
        beq pl_anim_type0
        ; 9FDF LDU #pl_anim_body_up ; 위만
        ldx #<(pl_anim_body_up)
        stx z:rU
        ldx #>(pl_anim_body_up)
        stx z:rU+1
        ; 9FE2 JSR script_set_body
        jsr script_set_body
        ; 9FE5 LDU #pl_anim_legs_up
        ldx #<(pl_anim_legs_up)
        stx z:rU
        ldx #>(pl_anim_legs_up)
        stx z:rU+1
        ; 9FE8 JSR script_set_upper
        jsr script_set_upper
        ; 9FEB JMP player_floor_object ; 스크롤 보정 후 플레이어 루틴의 공통 끝부분
        jmp player_floor_object
pl_anim_idle:
        ; 9FEE LDA <stage_type ; 방향키 없음: 서 있는 스크립트
        lda z:stage_type
        ; 9FF0 BEQ pl_anim_type0
        beq pl_anim_type0
        ; 9FF2 LDU #pl_anim_body_idle
        ldx #<(pl_anim_body_idle)
        stx z:rU
        ldx #>(pl_anim_body_idle)
        stx z:rU+1
        ; 9FF5 JSR script_set_body
        jsr script_set_body
        ; 9FF8 LDU #pl_anim_legs_idle ; 부분 2과 3
        ldx #<(pl_anim_legs_idle)
        stx z:rU
        ldx #>(pl_anim_legs_idle)
        stx z:rU+1
        ; 9FFB JSR script_set_upper
        jsr script_set_upper
        ; 9FFE JMP player_floor_object
        jmp player_floor_object

; 스테이지 종류 0, 키 없음 또는 위만
pl_anim_type0:
        ; A001 LDU #corridor_stand_fire
        ldx #<(corridor_stand_fire)
        stx z:rU
        ldx #>(corridor_stand_fire)
        stx z:rU+1
        ; A004 JSR script_set_body
        jsr script_set_body
        ; A007 JMP player_floor_object
        jmp player_floor_object

; 플레이어 상태 2: +$1E = 3 으로 고정, x 속도를 멈추고 스크립트를 고른다
pl_anim_state2:
        ; A00A LDA #$03
        lda #$03
        ; A00C STA <$1E,X ; +$1E 는 호출한 쪽(9FA2)이 검사하는 값
        ldy #30
        sta (rX),y
        ; A00F CLR <<-2,X ; x 속도의 상위 바이트
        tax
        clc
        lda z:rX
        adc #<(-2)
        sta z:rP
        lda z:rX+1
        adc #>(-2)
        sta z:rP+1
        txa
        cla
        sta (rP)
        ; A011 LDA <stage_type
        lda z:stage_type
        ; A013 BEQ loc_A01E ; 스테이지 종류 0은 +$1A 를 먼저 본다
        beq loc_A01E
loc_A015:
        ; A015 LDU #pl_anim_body_lying ; 보통 스크립트
        ldx #<(pl_anim_body_lying)
        stx z:rU
        ldx #>(pl_anim_body_lying)
        stx z:rU+1
        ; A018 JSR script_set_body
        jsr script_set_body
        ; A01B JMP player_floor_object
        jmp player_floor_object
loc_A01E:
        ; A01E LDB <$1A,X
        ldy #26
        lda (rX),y
        sta z:rB
        ; A021 CMPB #$06 ; +$1A = 6 은 전용 스크립트가 있다
        ldx z:rB
        cpx #$06
        ; A023 BNE loc_A015
        bne loc_A015
        ; A025 LDU #corridor_lying_fire ; 스테이지 종류 0이고 +$1A = 6
        ldx #<(corridor_lying_fire)
        stx z:rU
        ldx #>(corridor_lying_fire)
        stx z:rU+1
        ; A028 JSR script_set_body
        jsr script_set_body
        ; A02B JMP player_floor_object
        jmp player_floor_object
