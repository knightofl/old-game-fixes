; CODE2: 아케이드 코드 9277 - 9404 를 옮긴 것(원본: src/main/player_shots.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 플레이어 탄 18 개를 모두 움직인다. 레이저, 스프레드, 그리고 아이템 b5(빠름)가 붙은 모든 탄은 프레임당 두 번 움직인다.
; 탄 기록: -$0F 플레이어, -$0E 시간 또는 통로의 목표 높이, -$0D 높이 등급 또는 착탄 단계, +2 레이저 길이 / 파이어 위상, +5/+6 판정 중심, +7 무기($08 = 착탄)
shots_update:
        ; 9277 LDX #p1_shots
        ldx #<(p1_shots)
        stx z:rX
        ldx #>(p1_shots)
        stx z:rX+1
        ; 927A CLR <tmp54 ; 탄 번호
        stz z:tmp54
loc_927C:
        ; 927C LDA <<-$10,X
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
        ; 927E BPL loc_928E ; 빈 기록
        bpl loc_928E
        ; 9280 BSR shot_run
        jsr shot_run
        ; 9282 LDA <<7,X
        ldy #7
        lda (rX),y
        ; 9284 CMPA #$08 ; 착탄: 두 번째 이동 없음
        cmp #$08
        ; 9286 BEQ loc_928E
        beq loc_928E
        ; 9288 ANDA #$2A ; b5 빠름, b3 스프레드, b1 레이저
        and #$2A
        ; 928A BEQ loc_928E
        beq loc_928E
        ; 928C BSR shot_move ; 두 번째 이동
        jsr shot_move
loc_928E:
        ; 928E LEAX <$18,X
        tay
        clc
        lda z:rX
        adc #24
        sta z:rX
        bcc L295_
        inc z:rX+1
L295_:
        tya
        ; 9291 INC <tmp54
        inc z:tmp54
        ; 9293 LDA <tmp54
        lda z:tmp54
        ; 9295 CMPA #$12
        cmp #$12
        ; 9297 BNE loc_927C
        bne loc_927C
        ; 9299 RTS
        rts
shot_impact_wall:
        ; 9380 DEC <<-$0E,X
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
        ; 9382 BNE loc_939A ; 3프레임
        beq *+5
        jmp loc_939A
        ; 9384 LDA #$80 ; 더는 맞힐 수 없음
        lda #$80
        ; 9386 STA <<-$10,X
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
        ; 9388 LDA #$04 ; 단계 4
        lda #$04
        ; 938A STA <<-$0D,X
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
        ; 938C LDA <<-$0C,X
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
        ; 938E ADDA #$04 ; 자국을 섬광의 중간으로 옮긴다
        clc
        adc #$04
        ; 9390 STA <<-$0C,X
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
        ; 9392 LDA <<-$0A,X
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
        ; 9394 SUBA #$02
        sec
        sbc #$02
        ; 9396 STA <<-$0A,X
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
        ; 9398 BRA shot_flash_corridor
        jmp shot_flash_corridor
loc_939A:
        ; 939A RTS
        rts

; 프레임 카운터로 정한 두 방향 중 하나로 3프레임 동안 튄다.
shot_ricochet_start:
        ; 939B INC <<-$0D,X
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
        ; 939D LDA #$03
        lda #$03
        ; 939F STA <<-$0E,X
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
        ; 93A1 LDA <frame_count
        lda a:frame_count
        ; 93A3 ANDA #$01
        and #$01
        ; 93A5 BEQ loc_93B2
        beq loc_93B2
        ; 93A7 LDD #$0300 ; 옆으로 3, 위로 2
        stz z:rB
        lda #$03
        ; 93AA STD <<-2,X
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
        ; 93AC LDD #$FE00
        stz z:rB
        lda #$FE
        ; 93AF STD ,X
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        ; 93B1 RTS
        rts
loc_93B2:
        ; 93B2 LDD #$0100 ; 옆으로 1, 위로 3
        stz z:rB
        lda #$01
        ; 93B5 STD <<-2,X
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
        ; 93B7 LDD #$FD00
        stz z:rB
        lda #$FD
        ; 93BA STD ,X ; 위로 3
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        ; 93BC RTS
        rts
shot_ricochet:
        ; 93BD LDD <<-$0C,X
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
        ; 93BF ADDD <<-2,X ; 속도를 더한다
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
        ; 93C1 STD <<-$0C,X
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
        ; 93C3 LDD <<-$0A,X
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
        ; 93C5 ADDD ,X
        tax
        clc
        lda z:rB
        ldy #1
        adc (rX),y
        sta z:rB
        txa
        dey
        adc (rX),y
        ; 93C7 STD <<-$0A,X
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
        ; 93C9 BSR shot_scroll ; 스크롤을 따라간다
        jsr shot_scroll
        ; 93CB DEC <<-$0E,X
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
        ; 93CD BNE loc_93D1
        bne loc_93D1
        ; 93CF INC <<-$0D,X ; 단계 2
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
loc_93D1:
        ; 93D1 RTS
        rts

; 섬광 시작, 32 프레임.
shot_flash_start:
        ; 93D2 INC <<-$0D,X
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
        ; 93D4 LDA #$20
        lda #$20
        ; 93D6 STA <<-$0E,X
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
        ; 93D8 LDU #pshot_flash_script ; 섬광 애니메이션
        ldx #<(pshot_flash_script)
        stx z:rU
        ldx #>(pshot_flash_script)
        stx z:rU+1
        ; 93DB JSR script_set
        jsr script_set
shot_scroll:
        ; 93DE LDA <<-$0C,X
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
        ; 93E0 SUBA <scroll_dy ; 두 축 모두 스크롤을 따라간다
        sec
        sbc z:scroll_dy
        ; 93E2 STA <<-$0C,X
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
        ; 93E4 LDA <<-$0A,X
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
        ; 93E6 SUBA <scroll_dx
        sec
        sbc z:scroll_dx
        ; 93E8 STA <<-$0A,X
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
        ; 93EA JMP shot_limits
        jmp shot_limits

; 탄 하나: 특수 무기의 색 효과, 그다음 이동.
shot_run:
        ; 929E LDA <<7,X
        ldy #7
        lda (rX),y
        ; 92A0 CMPA #$08
        cmp #$08
        ; 92A2 LBEQ shot_impact ; 착탄
        bne *+5
        jmp shot_impact
        ; 92A6 ANDA #$1A
        and #$1A
        ; 92A8 BEQ shot_move ; 소총과 기관총: 효과 없음
        bne *+5
        jmp shot_move
        ; 92AA LDB <<-7,X
        php
        tax
        clc
        lda z:rX
        adc #<(-7)
        sta z:rP
        lda z:rX+1
        adc #>(-7)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sta z:rB
        sax
        plp
        ; 92AC ANDB #$0F ; 색 니블을 지운다
        tax
        lda z:rB
        and #$0F
        sta z:rB
        sax
        ; 92AE STB <<-7,X
        php
        tax
        clc
        lda z:rX
        adc #<(-7)
        sta z:rP
        lda z:rX+1
        adc #>(-7)
        sta z:rP+1
        txa
        tax
        lda z:rB
        sta (rP)
        sax
        plp
        ; 92B0 BITA #$10
        bit #$10
        ; 92B2 BNE loc_92CC ; 파이어
        bne loc_92CC
        ; 92B4 ANDA #$08
        and #$08
        ; 92B6 BNE loc_92C5 ; 스프레드
        bne loc_92C5
        ; 92B8 LDU #laser_colours
        ldx #<(laser_colours)
        stx z:rU
        ldx #>(laser_colours)
        stx z:rU+1
        ; 92BB LDA <frame_count
        lda a:frame_count
        ; 92BD ANDA #$0C
        and #$0C
        ; 92BF LSRA
        lsr a
        ; 92C0 LSRA
        lsr a
        ; 92C1 LDA A,U ; 레이저 색
        tay
        lda (rU),y
        ; 92C3 BRA loc_92DA
        bra loc_92DA
loc_92C5:
        ; 92C5 JSR obj_animate ; 스프레드 탄이 커진다
        jsr obj_animate
        ; 92C8 BSR shot_flicker ; 색이 매 프레임 바뀐다
        jsr far_s_shot_flicker
        ; 92CA BRA loc_92DA
        bra loc_92DA
loc_92CC:
        ; 92CC BSR shot_flicker ; 파이어: 색이 매 프레임 바뀐다
        rol a
        eor #1
        ror a
        jsr far_s_shot_flicker
        ; 92CE RORA
        ror a
        ; 92CF RORA
        ror a
        ; 92D0 BRA loc_92DA
        bra loc_92DA
loc_92DA:
        ; 92DA ORA <<-7,X ; 새 색
        tax
        clc
        lda z:rX
        adc #<(-7)
        sta z:rP
        lda z:rX+1
        adc #>(-7)
        sta z:rP+1
        txa
        ora (rP)
        ; 92DC STA <<-7,X
        tax
        clc
        lda z:rX
        adc #<(-7)
        sta z:rP
        lda z:rX+1
        adc #>(-7)
        sta z:rP+1
        txa
        sta (rP)

; 이동하고, 판정 중심을 설정하고, 그림을 벗어난 탄을 없앤다.
shot_move:
        ; 92DE LDA <<7,X
        ldy #7
        lda (rX),y
        ; 92E0 CMPA #$08
        cmp #$08
        ; 92E2 LBEQ shot_impact ; 착탄
        bne *+5
        jmp shot_impact
        ; 92E6 ANDA #$1F
        and #$1F
        ; 92E8 CMPA #$14
        cmp #$14
        ; 92EA BEQ shot_fire_circle ; 파이어: 움직이는 중심 둘레를 돈다
        bne *+5
        jmp shot_fire_circle
        ; 92EC LDD <<-$0C,X ; 좌우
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
        ; 92EE ADDD <<-2,X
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
        ; 92F0 STD <<-$0C,X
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
        ; 92F2 LDA <<3,X
        ldy #3
        lda (rX),y
        ; 92F4 ANDA #$FE ; b0 = 높이의 상위 비트
        and #$FE
        ; 92F6 STA <tmpa0
        sta z:tmpa0
        ; 92F8 LDD ,X
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; 92FA ADDD <<-$0A,X ; 높이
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
        clc
        lda z:rB
        ldy #1
        adc (rP),y
        sta z:rB
        txa
        dey
        adc (rP),y
        ; 92FC STD <<-$0A,X
        php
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
        plp
        ; 92FE LDB ,X
        lda (rX)
        sta z:rB
        ; 9300 SEX  ; 속도의 부호
        cla
        ldx z:rB
        bpl L296_
        lda #$FF
L296_:
        ; 9301 ADCA <<3,X ; 9비트 덧셈
        ldy #3
        adc (rX),y
        ; 9303 ANDA #$01
        and #$01
        ; 9305 ORA <tmpa0
        ora z:tmpa0
        ; 9307 STA <<3,X
        ldy #3
        sta (rX),y
shot_hit_centre:
        ; 9309 LDA <stage_type
        lda z:stage_type
        ; 930B CMPA #$05 ; 통로 스테이지
        cmp #$05
        ; 930D BEQ loc_931F
        beq loc_931F
        ; 930F LDA <<7,X
        ldy #7
        lda (rX),y
        ; 9311 ANDA #$02 ; 레이저
        and #$02
        ; 9313 BNE loc_931A
        bne loc_931A
        ; 9315 LDD #$0404 ; 작은 탄의 중간 오프셋
        ldx #$04
        stx z:rB
        lda #$04
        ; 9318 BRA loc_9322
        bra loc_9322
loc_931A:
        ; 931A LDD #$0408 ; 레이저 조각은 높이 16 픽셀
        ldx #$08
        stx z:rB
        lda #$04
        ; 931D BRA loc_9322
        bra loc_9322
loc_931F:
        ; 931F LDD #$0804 ; 통로
        ldx #$04
        stx z:rB
        lda #$08
loc_9322:
        ; 9322 ADDA <<-$0C,X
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
        ; 9324 ADDB <<-$0A,X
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
        ; 9326 STD <<5,X
        ldy #5
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
shot_limits:
        ; 9328 LDA <<7,X
        ldy #7
        lda (rX),y
        ; 932A CMPA #$08
        cmp #$08
        ; 932C BEQ loc_9347
        beq loc_9347
        ; 932E LDA <stage_type
        lda z:stage_type
        ; 9330 CMPA #$05
        cmp #$05
        ; 9332 BEQ shot_corridor_end ; 통로: 목표에서 끝난다
        beq shot_corridor_end
        ; 9334 LDA <<-$0C,X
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
        ; 9336 ADDA #$05 ; 좌우 경계에서 5픽셀 이내(한 바퀴 돈 값)
        clc
        adc #$05
        ; 9338 CMPA #$0A
        cmp #$0A
        ; 933A BLS shot_remove
        bcc shot_remove
        beq shot_remove
        ; 933C LDA <<3,X
        ldy #3
        lda (rX),y
        ; 933E ASRA
        cmp #$80
        ror a
        ; 933F BCC loc_9347 ; 높이 상위 비트 0: 아직 안쪽
        bcc loc_9347

; 기록을 비운다; 판정 중심 0.
shot_remove:
        ; 9341 CLRA
        cla
        ; 9342 CLRB
        stz z:rB
        ; 9343 STA <<-$10,X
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
        ; 9345 STD <<5,X
        ldy #5
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
loc_9347:
        ; 9347 RTS
        rts
shot_corridor_end:
        ; 9348 LDA <<-$0A,X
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
        ; 934A CMPA <<-$0E,X ; 먼 벽에서의 목표 높이
        tax
        clc
        lda z:rX
        adc #<(-14)
        sta z:rP
        lda z:rX+1
        adc #>(-14)
        sta z:rP+1
        txa
        cmp (rP)
        ; 934C BHI loc_9347
        beq L297_
        bcs loc_9347
L297_:
        ; 934E LDA #$C0 ; 착탄, 맞힐 수 있음
        lda #$C0
        ; 9350 STA <<-$10,X
        php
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
        plp
        ; 9352 LDD #$03FF ; 3프레임, 착탄 단계 -1
        ldx #$FF
        stx z:rB
        lda #$03
        ; 9355 STD <<-$0E,X
        php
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
        lda z:rB
        ldy #1
        sta (rP),y
        plp
        ; 9357 LDA #$08 ; 착탄 자국
        lda #$08
        ; 9359 STA <<7,X
        ldy #7
        sta (rX),y
        ; 935B LDB #$14 ; 소리: 탄이 뒷벽에 맞음
        ldx #$14
        stx z:rB
        ; 935D JSR sound_request
        rol a
        eor #1
        ror a
        jsr sound_request
        ; 9360 RTS
        rts

; 파이어 탄: b6:61C2 가 중심을 옮기고 원 위의 위치를 설정한다.
shot_fire_circle:
        ; 9361 LDA #$06
        lda #$06
        ; 9363 STA IO_BANKSWITCH
        jsr setbank
        ; 9366 JSR shot_spiral_move
        jsr far_s_shot_spiral_move
        ; 9369 JMP shot_hit_centre
        jmp shot_hit_centre

; 탄의 착탄, 단계 -$0D: -1 통로 벽에서 대기, 0-1 도탄, 2 또는 4 섬광 시작, 3 섬광 진행.
shot_impact:
        ; 936C LDA <<-$0D,X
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
        ; 936E LSLA
        asl a
        ; 936F LDU #shot_impact_table
        ldx #<(shot_impact_table)
        stx z:rU
        ldx #>(shot_impact_table)
        stx z:rU+1
        ; 9372 JMP [A,U]
        tax
        inx
        inx
        jmp (T_9372,x)
shot_flash:
        ; 93ED DEC <<-$0E,X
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
        ; 93EF LBEQ shot_remove ; 시간 끝: 기록을 비운다
        bne *+5
        jmp shot_remove
        ; 93F3 JSR obj_animate
        jsr obj_animate
        ; 93F6 BRA shot_scroll
        jmp shot_scroll

; 단계 2와 같지만 단계 4로 온다: 단계 3으로 복귀.
shot_flash_corridor:
        ; 93F8 LDU #pshot_flash_script ; 섬광 애니메이션
        ldx #<(pshot_flash_script)
        stx z:rU
        ldx #>(pshot_flash_script)
        stx z:rU+1
        ; 93FB JSR script_set
        jsr script_set
        ; 93FE LDA #$20
        lda #$20
        ; 9400 STA <<-$0E,X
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
        ; 9402 DEC <<-$0D,X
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
        ; 9404 RTS
        rts
