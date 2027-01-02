; CODE2: 아케이드 코드 b6:6172 - b6:65B5 를 옮긴 것(원본: src/main/input_player.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 플래그 +$21 = 플레이어가 화면 아래쪽에 있음. 입력: X = 플레이어.
plr_check_low:
        ; b6:6172 LDA <<-$0A,X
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
        ; b6:6174 CMPA #$AF ; x가 $AF 보다 큼 = 바닥 근처
        cmp #$AF
        ; b6:6176 BLS b6_loc_617E
        bcc b6_loc_617E
        beq b6_loc_617E
        ; b6:6178 LDA #$01
        lda #$01
        ; b6:617A STA <$21,X
        ldy #33
        sta (rX),y
        ; b6:617D RTS
        rts
b6_loc_617E:
        ; b6:617E LDA <$2F,X ; 발밑의 타일. 종류 6은 플래그를 직접 켠다($9051)
        ldy #47
        lda (rX),y
        ; b6:6181 CMPA #$06
        cmp #$06
        ; b6:6183 BEQ b6_loc_6188
        beq b6_loc_6188
        ; b6:6185 CLR <$21,X
        ldy #33
        cla
        sta (rX),y
b6_loc_6188:
        ; b6:6188 RTS
        rts

; 플레이어를 속도 -2(y)와 0(x)으로 한계 안에서 움직이고, 충분히 나아가면 화면을 스크롤한다.
; 입력: X = 플레이어. 둘이 할 때 Y = 다른 플레이어. tmp54-tmp56 = 한계.
plr_move:
        ; b6:632E LDU #plr_limits_locked
        ldx #<(plr_limits_locked)
        stx z:rU
        ldx #>(plr_limits_locked)
        stx z:rU+1
        ; b6:6331 LDA <fight_lock ; 스크롤 잠김(끝의 전투)
        lda z:fight_lock
        ; b6:6333 BNE b6_loc_6359
        bne b6_loc_6359
        ; b6:6335 LDA boss_dead ; 스테이지 승리
        lda a:boss_dead
        ; b6:6338 BNE b6_loc_6359
        bne b6_loc_6359
        ; b6:633A LDU #plr_limits_one
        ldx #<(plr_limits_one)
        stx z:rU
        ldx #>(plr_limits_one)
        stx z:rU+1
        ; b6:633D LDA <players_active ; 두 플레이어: 전용 한계, 위아래와 왼쪽으로 더 넓음
        lda a:players_active
        ; b6:633F CMPA #$03
        cmp #$03
        ; b6:6341 BNE b6_loc_6353
        bne b6_loc_6353
        ; b6:6343 LDU #plr_limits_two
        ldx #<(plr_limits_two)
        stx z:rU
        ldx #>(plr_limits_two)
        stx z:rU+1
        ; b6:6346 LDY #p2_rec
        ldx #<(p2_rec)
        stx z:rY
        ldx #>(p2_rec)
        stx z:rY+1
        ; b6:634A CMPX #$1210 ; Y = 다른 쪽
        ldx z:rX+1
        cpx #$12
        bne L158_
        ldx z:rX
        cpx #$10
L158_:
        ; b6:634D BEQ b6_loc_6353
        beq b6_loc_6353
        ; b6:634F LDY #p1_rec
        ldx #<(p1_rec)
        stx z:rY
        ldx #>(p1_rec)
        stx z:rY+1
b6_loc_6353:
        ; b6:6353 LDA <stage_type ; 스테이지 유형당 4바이트
        lda z:stage_type
        ; b6:6355 LSLA
        asl a
        ; b6:6356 LSLA
        asl a
        ; b6:6357 LEAU A,U
        clx
        tay
        bpl L159_
        dex
L159_:
        clc
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
b6_loc_6359:
        ; b6:6359 LDD ,U
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; b6:635B STD <tmp54 ; 최소와 최대 y
        sta z:tmp54
        ldx z:rB
        stx z:tmp54+1
        ; b6:635D LDD <<2,U
        ldy #3
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; b6:635F STD <tmp56 ; x의 스크롤 한계
        sta z:tmp56
        ldx z:rB
        stx z:tmp56+1
        ; b6:6361 LDU #plr_move_table
        ldx #<(plr_move_table)
        stx z:rU
        ldx #>(plr_move_table)
        stx z:rU+1
        ; b6:6364 LDA <stage_type
        lda z:stage_type
        ; b6:6366 LSLA
        asl a
        ; b6:6367 JMP [A,U] ; 스테이지 유형별
        tax
        jmp (T_b6_6367,x)

; 스테이지 유형 2와 4: 할 일 없음.
plr_move_none:
        ; b6:6373 RTS
        rts

; 스테이지 유형 0: 고정 화면, y는 한계 안, x는 자유.
plr_move_fixed:
        ; b6:6374 LDD <<-$0C,X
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
        ; b6:6376 ADDD <<-2,X ; 새 y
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
        ; b6:6378 CMPA <tmp54 ; 오른쪽 가장자리: 머무름
        cmp z:tmp54
        ; b6:637A BLS b6_loc_6382
        bcc b6_loc_6382
        beq b6_loc_6382
        ; b6:637C CMPA <tmp55 ; 왼쪽 가장자리: 머무름
        cmp z:tmp55
        ; b6:637E BHI b6_loc_6382
        beq L160_
        bcs b6_loc_6382
L160_:
        ; b6:6380 STD <<-$0C,X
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
b6_loc_6382:
        ; b6:6382 LDD <<-$0A,X ; x는 한계 없음(점프, 낙하)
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
        ; b6:6384 ADDD ,X
        tax
        clc
        lda z:rB
        ldy #1
        adc (rX),y
        sta z:rB
        txa
        dey
        adc (rX),y
        ; b6:6386 STD <<-$0A,X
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
        ; b6:6388 RTS
        rts

; 스테이지 유형 1: 화면이 위로 스크롤한다.
plr_move_up:
        ; b6:6389 LDA ,X ; 올라가는 중
        lda (rX)
        ; b6:638B BMI b6_loc_6397
        bmi b6_loc_6397
        ; b6:638D LDD <<-$0A,X ; 내려감: 움직이고 화면을 따라감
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
        ; b6:638F ADDD ,X
        tax
        clc
        lda z:rB
        ldy #1
        adc (rX),y
        sta z:rB
        txa
        dey
        adc (rX),y
        ; b6:6391 SUBA <scroll_dx ; 이번 프레임의 화면 이동량
        sec
        sbc z:scroll_dx
        ; b6:6393 STD <<-$0A,X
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
        ; b6:6395 BRA b6_loc_63B4
        bra b6_loc_63B4
b6_loc_6397:
        ; b6:6397 LDD <<-$0A,X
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
        ; b6:6399 ADDD ,X
        tax
        clc
        lda z:rB
        ldy #1
        adc (rX),y
        sta z:rB
        txa
        dey
        adc (rX),y
        ; b6:639B CMPA <tmp56 ; 스크롤 선보다 위: 움직이는 대신 스크롤
        cmp z:tmp56
        ; b6:639D BHI b6_loc_63B0
        beq L161_
        bcs b6_loc_63B0
L161_:
        ; b6:639F LDA <players_active ; 두 플레이어: 다른 쪽이 화면 아래로 벗어나게 되면 안 함
        lda a:players_active
        ; b6:63A1 CMPA #$03
        cmp #$03
        ; b6:63A3 BNE b6_loc_63AB
        bne b6_loc_63AB
        ; b6:63A5 LDA <<-$0A,Y ; 다른 플레이어가 ...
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
        ; b6:63A7 CMPA #$D0
        cmp #$D0
        ; b6:63A9 BHI b6_loc_63B4 ; ... 화면 아래로 벗어나게 됨: 스크롤도 이동도 안 함
        beq L162_
        bcs b6_loc_63B4
L162_:
b6_loc_63AB:
        ; b6:63AB JSR plr_scroll ; 움직이는 대신 스크롤
        jsr far_s_plr_scroll
        ; b6:63AE BRA b6_loc_63B4
        bra b6_loc_63B4
b6_loc_63B0:
        ; b6:63B0 SUBA <scroll_dx ; 아직 선 아래: 움직임
        sec
        sbc z:scroll_dx
        ; b6:63B2 STD <<-$0A,X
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
b6_loc_63B4:
        ; b6:63B4 LDD <<-$0C,X ; 새 y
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
        ; b6:63B6 ADDD <<-2,X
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
        ; b6:63B8 CMPA <tmp54
        cmp z:tmp54
        ; b6:63BA BLS b6_loc_63C4 ; 오른쪽 한계
        bcc b6_loc_63C4
        beq b6_loc_63C4
        ; b6:63BC CMPA <tmp55
        cmp z:tmp55
        ; b6:63BE BHI b6_loc_63C4 ; 왼쪽 한계
        beq L163_
        bcs b6_loc_63C4
L163_:
        ; b6:63C0 SUBA <scroll_dy ; 화면을 따라감
        sec
        sbc z:scroll_dy
        ; b6:63C2 STD <<-$0C,X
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
b6_loc_63C4:
        ; b6:63C4 RTS
        rts

; 옆에서 보는 화면의 새 탄: 상태, 주인, 무기, 조준에 따른 속도. 입력: X = 플레이어, Y = 탄.
shot_side_init:
        ; b6:6584 LDA #$C0 ; 활성이고 맞힐 수 있음
        lda #$C0
        ; b6:6586 STA <<-$10,Y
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
        ; b6:6588 LDA <<-$0D,X ; 주인 = 플레이어 번호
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
        ; b6:658A STA <<-$0F,Y
        tax
        clc
        lda z:rY
        adc #<(-15)
        sta z:rP
        lda z:rY+1
        adc #>(-15)
        sta z:rP+1
        txa
        sta (rP)
        ; b6:658C LDA #$01 ; 플레이어의 "발사함"
        lda #$01
        ; b6:658E STA <$1D,X
        ldy #29
        sta (rX),y
        ; b6:6591 LDA <<5,X
        ldy #5
        lda (rX),y
        ; b6:6593 ANDA #$3F ; 탄의 무기 종류
        and #$3F
        ; b6:6595 STA <<7,Y
        ldy #7
        sta (rY),y
        ; b6:6597 LDU #shot_speeds
        ldx #<(shot_speeds)
        stx z:rU
        ldx #>(shot_speeds)
        stx z:rU+1
        ; b6:659A LDA <$18,X ; 조준, 0-31
        ldy #24
        lda (rX),y
        ; b6:659D ANDA #$1F
        and #$1F
        ; b6:659F LDB <<5,X
        tax
        ldy #5
        lda (rX),y
        sta z:rB
        sax
        ; b6:65A1 ANDB #$1F
        tax
        lda z:rB
        and #$1F
        sta z:rB
        sax
        ; b6:65A3 CMPB #$02 ; 레이저: 각도를 하나 걸러만 씀, 16 방향
        ldx z:rB
        cpx #$02
        ; b6:65A5 BNE b6_loc_65A9
        bne b6_loc_65A9
        ; b6:65A7 ANDA #$1E ; 16 방향만
        and #$1E
b6_loc_65A9:
        ; b6:65A9 LSLA
        asl a
        ; b6:65AA LSLA
        asl a
        ; b6:65AB LEAU A,U
        clx
        tay
        bpl L169_
        dex
L169_:
        clc
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        ; b6:65AD LDD ,U
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; b6:65AF STD <<-2,Y ; y 속도
        tax
        clc
        lda z:rY
        adc #<(-2)
        sta z:rP
        lda z:rY+1
        adc #>(-2)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
        ; b6:65B1 LDD <<2,U
        ldy #3
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; b6:65B3 STD ,Y ; x 속도
        sta (rY)
        lda z:rB
        ldy #1
        sta (rY),y
        ; b6:65B5 RTS
        rts
