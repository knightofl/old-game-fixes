; CODE4: 아케이드 코드 AED9 - B73C 를 옮긴 것(원본: src/main/foes_corridor.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 스테이지나 보스의 끝: 출현 지점을 초기화하고 보병 10 개를 모두 상태 -1(죽는 중)로 만든다
foes_kill_all:
        ; AED9 PSHS X
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ; AEDB JSR generators_init ; 출현 지점의 초깃값
        jsr far_s_generators_init
        ; AEDE PULS X
        plx
        stx z:rX+1
        plx
        stx z:rX
        ; AEE0 LDU #soldiers
        ldx #<(soldiers)
        stx z:rU
        ldx #>(soldiers)
        stx z:rU+1
        ; AEE3 LDA #$0A ; 보병 기록 10 개
        lda #$0A
        ; AEE5 STA <tmp54
        sta z:tmp54
loc_AEE7:
        ; AEE7 LDA <<-$0E,U ; 상태
        php
        tax
        clc
        lda z:rU
        adc #<(-14)
        sta z:rP
        lda z:rU+1
        adc #>(-14)
        sta z:rP+1
        txa
        lda (rP)
        jsr merge_carry
        ; AEE9 BMI loc_AEF0 ; 음수: 이미 죽는 중
        bmi loc_AEF0
        ; AEEB LDD #$FF00 ; 상태 -1, 하위 상태 0
        stz z:rB
        lda #$FF
        ; AEEE STD <<-$0E,U
        php
        tax
        clc
        lda z:rU
        adc #<(-14)
        sta z:rP
        lda z:rU+1
        adc #>(-14)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
        plp
loc_AEF0:
        ; AEF0 LEAU <$48,U ; 다음 보병
        php
        tay
        clc
        lda z:rU
        adc #72
        sta z:rU
        bcc L364_
        inc z:rU+1
L364_:
        tya
        plp
        ; AEF3 DEC <tmp54
        dec z:tmp54
        ; AEF5 BNE loc_AEE7
        bne loc_AEE7
        ; AEF7 RTS
        rts
foe14_start:
        ; AF40 JSR foe_start_run ; 공통 시작: 상태 바이트, 속도, 상태 1
        jsr far_s_foe_start_run
        ; AF43 LDU #foe14_carrier_script
        ldx #<(foe14_carrier_script)
        stx z:rU
        ldx #>(foe14_carrier_script)
        stx z:rU+1
        ; AF46 JSR script_set
        jsr far_s_script_set
        ; AF49 LDD #$00C0 ; 오른쪽으로 속도 0.75 픽셀
        ldx #$C0
        stx z:rB
        lda #$00
        ; AF4C STD <<-2,X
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
        ; AF4E LDA #$07 ; 내구력 7
        lda #$07
        ; AF50 STA <$2E,X
        ldy #46
        sta (rX),y
        ; AF53 LDD #$0020 ; +$16 = 0: 흔들림 단계, +$17 = 32 프레임
        ldx #$20
        stx z:rB
        lda #$00
        ; AF56 STD <$16,X
        ldy #22
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; AF59 JSR foe_new ; 승객용 기록을 얻는다, U
        jsr foe_new
        ; AF5C BCC loc_AF7F ; 빈 기록 없음: 승객 없이 달린다
        bcs *+5
        jmp loc_AF7F
        ; AF5E STU <$18,X ; 양쪽으로 연결
        lda z:rU+1
        ldy #24
        sta (rX),y
        lda z:rU
        iny
        sta (rX),y
        ; AF61 STX <$18,U
        lda z:rX+1
        ldy #24
        sta (rU),y
        lda z:rX
        iny
        sta (rU),y
        ; AF64 LDB <<-$0C,X ; BB5E 가 읽은 자리보다 8픽셀 오른쪽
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
        ; AF66 ADDB #$08
        lda z:rB
        clc
        adc #$08
        sta z:rB
        ; AF68 STB <<-$0C,X
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; AF6A LDB <<-$0A,X ; 같은 높이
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
        ; AF6C STB <<-$0A,U
        tax
        clc
        lda z:rU
        adc #<(-10)
        sta z:rP
        lda z:rU+1
        adc #>(-10)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; AF6E LDB #$13 ; 승객 종류 $13
        ldx #$13
        stx z:rB
        ; AF70 LDA <<-$0F,X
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
        ; AF72 CMPA #$14
        cmp #$14
        ; AF74 BEQ loc_AF78
        beq loc_AF78
        ; AF76 LDB #$12 ; 승객 종류 $12
        ldx #$12
        stx z:rB
loc_AF78:
        ; AF78 STB <<-$0F,U
        tax
        clc
        lda z:rU
        adc #<(-15)
        sta z:rP
        lda z:rU+1
        adc #>(-15)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; AF7A LDB #$01 ; 내구력 1
        ldx #$01
        stx z:rB
        ; AF7C STB <$2E,U
        lda z:rB
        ldy #46
        sta (rU),y
loc_AF7F:
        ; AF7F RTS
        rts
cfoe0_walker:
        ; B157 LDU #cfoe0_states
        ldx #<(cfoe0_states)
        stx z:rU
        ldx #>(cfoe0_states)
        stx z:rU+1
        ; B15A LSLB
        asl z:rB
        ; B15B JMP [B,U]
        ldx z:rB
        inx
        inx
        inx
        inx
        jmp (T_B15B,x)
cfoe_start_walk:
        ; B165 LDD #$FE80 ; 왼쪽으로 속도 1.5픽셀
        ldx #$80
        stx z:rB
        lda #$FE

; 입력: D = 왼쪽 속도. 방향 -3 이 오른쪽이면 뒤집는다
cfoe_start_speed:
        ; B168 TST <<-3,X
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
        ; B16A BPL loc_B171
        bpl loc_B171
        ; B16C COMA  ; D의 부호 반전
        eor #$FF
        ; B16D COMB
        tax
        lda z:rB
        eor #$FF
        sta z:rB
        sax
        ; B16E ADDD #$0001
        tax
        clc
        lda z:rB
        adc #$01
        sta z:rB
        txa
        adc #$00
loc_B171:
        ; B171 STD <<-2,X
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
        ; B173 LDD #$0000 ; y 속도 없음
        stz z:rB
        lda #$00
        ; B176 STD ,X
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        ; B178 LDU #cfoe_walk_script
        ldx #<(cfoe_walk_script)
        stx z:rU
        ldx #>(cfoe_walk_script)
        stx z:rU+1
        ; B17B JSR script_set
        jsr far_s_script_set
        ; B17E LDA #$10 ; 16 프레임 뒤 첫 발
        lda #$10
        ; B180 STA <<5,X
        ldy #5
        sta (rX),y
        ; B182 INC <<-$0E,X ; 상태 1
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
        ; B184 RTS
        rts
cfoe0_walk:
        ; B185 JSR cfoe_walk_and_time ; 걷기; 캐리 = 타이머가 다 됨
        jsr cfoe_walk_and_time
        ; B188 BCC aimshot_speed_x1
        bcs *+5
        jmp aimshot_speed_x1
        ; B18A TSTA  ; 0 = 옆으로 너무 치우침
        tax
        ; B18B BEQ loc_B201
        bne *+5
        jmp loc_B201
        ; B18D JSR eshot_fire ; 새 탄, Y
        jsr eshot_fire
        ; B190 BCC aimshot_speed_x1 ; 없음: 타이머가 한 바퀴 돌아 다음 시도는 256 프레임 뒤. 보병은 그 전에 사라진다(강제로 확인; 플레이에서는 항상 빈 기록이 있었음)
        bcc aimshot_speed_x1
        ; B192 JSR cfoe_way_clear ; 앞에 무언가 있나?
        jsr cfoe_way_clear
        ; B195 BCC loc_B1B4 ; 막힘: 탄을 포물선으로 던진다
        bcc loc_B1B4
        ; B197 CLRB  ; 플레이어를 직접 겨눔, 표적 높이 $E0
        stz z:rB
        ; B198 STB <<2,Y
        lda z:rB
        ldy #2
        sta (rY),y

; 탄 Y를 겨누고, 다음 발까지 16 프레임, 탄을 출발시킨다
cfoe_fire_16:
        ; B19A BSR cshot_aim
        jsr cshot_aim
        ; B19C LDD #$1081 ; 16 프레임; 상태 바이트 $81: 날지만 아직 맞힐 수 없다
        ldx #$81
        stx z:rB
        lda #$10

; 입력: A = 다음 발까지의 프레임, B = 탄 Y의 상태 바이트
cfoe_fire_start:
        ; B19F STA <<5,X
        ldy #5
        sta (rX),y
        ; B1A1 STB <<-$10,Y ; 탄이 활성이 된다
        tax
        clc
        lda z:rY
        adc #<(-16)
        sta z:rP
        lda z:rY+1
        adc #>(-16)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)

; 마지막 조준 계산의 속도를 탄 Y에 복사하고 랭크 배율을 적용한다
eshot_take_aim_speed:
        ; B1A3 LDD aim_speed_y ; 계산의 y 워드가 여기서는 x
        ldx a:aim_speed_y+1
        stx z:rB
        lda a:aim_speed_y
        ; B1A6 STD <<-2,Y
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
        ; B1A8 LDD aim_speed_x
        ldx a:aim_speed_x+1
        stx z:rB
        lda a:aim_speed_x
        ; B1AB STD ,Y
        sta (rY)
        lda z:rB
        ldy #1
        sta (rY),y
        ; B1AD PSHS U
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; B1AF BSR aimshot_scale_speed ; 랭크가 높을수록 빠르다
        jsr aimshot_scale_speed
        ; B1B1 PULS U
        plx
        stx z:rU+1
        plx
        stx z:rU
aimshot_speed_x1:
        ; B1B3 RTS
        rts
loc_B1B4:
        ; B1B4 JSR cshot_make_lob ; 보병 위치에 탄 종류 1
        jsr cshot_make_lob
        ; B1B7 LDB <<-$0A,X ; 보통의 오프셋이 없는 높이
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
        ; B1B9 STB <<-$0A,Y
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
        ; B1BB RTS
        rts

; 랭크별 조준탄 속도 배율: 0-3 1, 4-7 1.25, 8-11 1.5, 12-15 2; 통로 스테이지에서는 쓰지 않음
aimshot_scale_speed:
        ; B1BC LDA <stage_type
        lda z:stage_type
        ; B1BE CMPA #$05 ; 통로: 일정한 속도
        cmp #$05
        ; B1C0 BEQ aimshot_speed_x1
        beq aimshot_speed_x1
        ; B1C2 LDU #aimshot_scale_table
        ldx #<(aimshot_scale_table)
        stx z:rU
        ldx #>(aimshot_scale_table)
        stx z:rU+1
        ; B1C5 LDA <rank
        lda z:rank
        ; B1C7 LSRA  ; 랭크 / 4 를 워드 인덱스로
        lsr a
        ; B1C8 ANDA #$FE
        and #$FE
        ; B1CA JMP [A,U]
        tax
        jmp (T_B1CA,x)
loc_B201:
        ; B201 LDA #$10 ; 16 프레임 뒤 다시 시도
        lda #$10
        ; B203 STA <<5,X
        ldy #5
        sta (rX),y
        ; B205 RTS
        rts
aimshot_speed_x5_4:
        ; B1D4 LDD <<-2,Y ; x 속도 / 4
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
        ; B1D6 ASRA
        cmp #$80
        ror a
        ; B1D7 RORB
        ror z:rB
        ; B1D8 ASRA
        cmp #$80
        ror a
        ; B1D9 RORB
        ror z:rB
        ; B1DA ADDD <<-2,Y ; 속도 자체를 더한다
        tax
        clc
        lda z:rY
        adc #<(-2)
        sta z:rP
        lda z:rY+1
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
        ; B1DC STD <<-2,Y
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
        ; B1DE LDD ,Y ; y도 같음
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        ; B1E0 ASRA
        cmp #$80
        ror a
        ; B1E1 RORB
        ror z:rB
loc_B1E2:
        ; B1E2 ASRA
        cmp #$80
        ror a
        ; B1E3 RORB
        ror z:rB
        ; B1E4 ADDD ,Y
        tax
        clc
        lda z:rB
        ldy #1
        adc (rY),y
        sta z:rB
        txa
        dey
        adc (rY),y
loc_B1E6:
        ; B1E6 STD ,Y
        sta (rY)
        tax
        lda z:rB
        ldy #1
        sta (rY),y
        sax
        ; B1E8 RTS
        rts
aimshot_speed_x3_2:
        ; B1E9 LDD <<-2,Y ; x 속도 / 2 + x 속도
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
        ; B1EB ASRA
        cmp #$80
        ror a
        ; B1EC RORB
        ror z:rB
        ; B1ED ADDD <<-2,Y
        tax
        clc
        lda z:rY
        adc #<(-2)
        sta z:rP
        lda z:rY+1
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
        ; B1EF STD <<-2,Y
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
        ; B1F1 LDD ,Y ; y도 같음
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        ; B1F3 BRA loc_B1E2
        jmp loc_B1E2
aimshot_speed_x2:
        ; B1F5 LDD <<-2,Y ; x 속도 * 2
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
        ; B1F7 LSLB
        asl z:rB
        ; B1F8 ROLA
        rol a
        ; B1F9 STD <<-2,Y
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
        ; B1FB LDD ,Y ; y 속도 * 2
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        ; B1FD LSLB
        asl z:rB
        ; B1FE ROLA
        rol a
        ; B1FF BRA loc_B1E6
        jmp loc_B1E6

; 탄 Y를 보병 X의 총구에 놓고 겨눈다. 탄의 +2, b0-6: 0 또는 1 = 표적 플레이어, 2 이상 = 맞은편에 있는 앞 가장자리의 점; b0 은 표적 높이 $E0 / $C0 선택; b7 = 느린 탄의 스크립트
cshot_aim:
        ; B206 LDA <<-$0C,X ; 총구: x + 8, y + 16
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
        ; B208 ADDA #$08
        clc
        adc #$08
        ; B20A LDB <<-$0A,X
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
        ; B20C ADDB #$10
        tax
        lda z:rB
        clc
        adc #$10
        sta z:rB
        sax
        ; B20E STA <<-$0C,Y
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
        ; B210 STB <<-$0A,Y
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
        ; B212 LDA <<2,Y ; 조준 유형
        ldy #2
        lda (rY),y
        ; B214 ANDA #$7F
        and #$7F
        ; B216 CMPA #$01
        cmp #$01
        ; B218 BHI loc_B222
        beq L373_
        bcs loc_B222
L373_:
        ; B21A LDU <<6,Y ; 이 표적을 가진 플레이어
        ldy #6
        lda (rY),y
        sta z:rU+1
        iny
        lda (rY),y
        sta z:rU
        ; B21C LDA <<-$0C,U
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
        ; B21E ADDA #$10 ; 플레이어의 가운데
        clc
        adc #$10
        ; B220 BRA loc_B235
        bra loc_B235
loc_B222:
        ; B222 LDA <<-$0C,X ; 안쪽 벽의 왼쪽 끝 $47 에서의 거리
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
        ; B224 SUBA #$47
        sec
        sbc #$47
        ; B226 LDB #$A0 ; * 160
        ldx #$A0
        stx z:rB
        ; B228 MUL
        jsr mul8
        ; B229 STD <div_word
        sta z:div_word
        ldx z:rB
        stx z:div_word+1
        ; B22B LDD #$0052 ; / 82: 안쪽 벽에서 앞 가장자리로
        ldx #$52
        stx z:rB
        lda #$00
        ; B22E JSR math_divide ; divide_word
        jsr math_divide
        ; B231 LDA <div_word_lo
        lda z:div_word_lo
        ; B233 ADDA #$30 ; 앞 가장자리는 $30 에서 시작
        clc
        adc #$30
loc_B235:
        ; B235 LDB <<2,Y ; b0: 어느 높이인지
        tax
        ldy #2
        lda (rY),y
        sta z:rB
        sax
        ; B237 LSRB
        lsr z:rB
        ; B238 BCC loc_B23E
        bcc loc_B23E
        ; B23A LDB #$C0 ; 실행되지 않음: +2의 b0 을 켜는 곳이 없다
        ldx #$C0
        stx z:rB
        ; B23C BRA loc_B240
        bra loc_B240
loc_B23E:
        ; B23E LDB #$E0
        ldx #$E0
        stx z:rB
loc_B240:
        ; B240 JSR foe_aim_at_point ; 속도와 방향
        jsr foe_aim_at_point
        ; B243 PSHS Y,X ; 탄의 스크립트
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ; B245 TFR Y,X
        ldx z:rY
        stx z:rX
        ldx z:rY+1
        stx z:rX+1
        ; B247 LDU #cshot_small_pic
        ldx #<(cshot_small_pic)
        stx z:rU
        ldx #>(cshot_small_pic)
        stx z:rU+1
        ; B24A LDA <<2,X
        ldy #2
        lda (rX),y
        ; B24C LSRA
        lsr a
        ; B24D BCC loc_B252
        bcc loc_B252
        ; B24F LDU #eshot_large_pic
        ldx #<(eshot_large_pic)
        stx z:rU
        ldx #>(eshot_large_pic)
        stx z:rU+1
loc_B252:
        ; B252 LDA <<2,X ; b7: 느린 탄
        ldy #2
        lda (rX),y
        ; B254 BPL loc_B25B
        bpl loc_B25B
        ; B256 CLR <<-$0D,X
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
        ; B258 LDU #cshot_slow_script
        ldx #<(cshot_slow_script)
        stx z:rU
        ldx #>(cshot_slow_script)
        stx z:rU+1
loc_B25B:
        ; B25B JSR script_set
        jsr far_s_script_set
        ; B25E PULS X,Y
        plx
        stx z:rX+1
        plx
        stx z:rX
        plx
        stx z:rY+1
        plx
        stx z:rY
        ; B260 RTS
        rts

; 이동, 애니메이션, 타이머 +5 세기. 출력: 캐리 0 = 타이머 진행 중; 캐리 1, A = 0 옆으로 너무 치우침, A = 1 쏘아도 됨
cfoe_walk_and_time:
        ; B261 JSR obj_move
        jsr far_s_obj_move
        ; B264 JSR obj_animate
        jsr far_s_obj_animate
        ; B267 DEC <<5,X ; 아직 아님
        ldy #5
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; B269 BNE loc_B27D
        bne loc_B27D

; 출력: 캐리 1; x가 $4B 와 $95 사이면 A = 1
cfoe_in_front:
        ; B26B LDA <<-$0C,X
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
        ; B26D CMPA #$95 ; 너무 오른쪽
        cmp #$95
        ; B26F BHI loc_B279
        beq L374_
        bcs loc_B279
L374_:
        ; B271 CMPA #$4B ; 너무 왼쪽
        cmp #$4B
        ; B273 BCS loc_B279
        bcc loc_B279
        ; B275 LDA #$01 ; COMB 앞의 LDA: A는 1로 남는다
        lda #$01
        ; B277 COMB
        tax
        lda z:rB
        eor #$FF
        sta z:rB
        sax
        sec
        ; B278 RTS
        rts
loc_B279:
        ; B279 LDA #$00
        lda #$00
        ; B27B COMB
        tax
        lda z:rB
        eor #$FF
        sta z:rB
        sax
        sec
        ; B27C RTS
        rts
loc_B27D:
        ; B27D CLRB  ; 캐리 0: 대기
        stz z:rB
        clc
        ; B27E RTS
        rts
cfoe1_start:
        ; B28F LDD #$FF00 ; 프레임당 1픽셀
        stz z:rB
        lda #$FF
        ; B292 TST <<-3,X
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
        ; B294 BPL loc_B29B ; 왼쪽으로 간다
        bpl loc_B29B
        ; B296 COMA  ; 오른쪽으로: 부호 반전
        eor #$FF
        ; B297 COMB
        tax
        lda z:rB
        eor #$FF
        sta z:rB
        sax
        ; B298 ADDD #$0001
        tax
        clc
        lda z:rB
        adc #$01
        sta z:rB
        txa
        adc #$00
loc_B29B:
        ; B29B STD <<-2,X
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
        ; B29D BSR cfoe_jump_speed ; 점프
        jsr cfoe_jump_speed
        ; B29F LDU #cfoe1_jump_script
        ldx #<(cfoe1_jump_script)
        stx z:rU
        ldx #>(cfoe1_jump_script)
        stx z:rU+1
        ; B2A2 JSR script_set
        jsr far_s_script_set
        ; B2A5 INC <<-$0E,X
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
        ; B2A7 RTS
        rts
cfoe_jump_speed:
        ; B2A8 LDD #$FE00 ; y 속도 -2 픽셀
        stz z:rB
        lda #$FE
        ; B2AB STD ,X
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        ; B2AD RTS
        rts
cfoe1_jump:
        ; B2AE JSR obj_animate
        jsr far_s_obj_animate
        ; B2B1 JSR foe_fall ; 중력
        jsr far_s_foe_fall
        ; B2B4 BCC loc_B2F2 ; 아직 올라가는 중
        bcs *+5
        jmp loc_B2F2
        ; B2B6 LDA <<-$0A,X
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
        ; B2B8 SUBA #$86 ; 바닥 위, y = $82-$8A 인가?
        sec
        sbc #$86
        ; B2BA ADDA #$04
        clc
        adc #$04
        ; B2BC CMPA #$09
        cmp #$09
        ; B2BE BHI loc_B2F2 ; 아니오
        beq L375_
        bcc *+5
        jmp loc_B2F2
L375_:
        ; B2C0 LDU #cfoe_stand_script
        ldx #<(cfoe_stand_script)
        stx z:rU
        ldx #>(cfoe_stand_script)
        stx z:rU+1
        ; B2C3 JSR script_set
        jsr far_s_script_set
        ; B2C6 LDD #$8404 ; 바닥선 y = $84, 4프레임 서 있음
        ldx #$04
        stx z:rB
        lda #$84
        ; B2C9 STA <<-$0A,X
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
        ; B2CB STB <<5,X
        lda z:rB
        ldy #5
        sta (rX),y
        ; B2CD BSR cfoe_in_front ; 두 문 사이인가?
        jsr cfoe_in_front
        ; B2CF TSTA
        tax
        ; B2D0 BEQ loc_B2EA ; 아니오: 계속 점프
        beq loc_B2EA
        ; B2D2 JSR cshot_new_if_clear ; 앞에 아무것도 없으면 새 탄
        jsr cshot_new_if_clear
        ; B2D5 BCC loc_B2EA
        bcc loc_B2EA
        ; B2D7 CLR <<2,Y ; 플레이어를 직접 겨눈다
        ldy #2
        cla
        sta (rY),y
        ; B2D9 JSR cshot_aim
        jsr cshot_aim
        ; B2DC INC <<-$0E,X ; 서 있기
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
        ; B2DE LDD #$1881 ; 24 프레임 서 있음
        ldx #$81
        stx z:rB
        lda #$18
        ; B2E1 JMP cfoe_fire_start
        jmp cfoe_fire_start
cfoe1_stand:
        ; B2E4 DEC <<5,X
        ldy #5
        lda (rX),y
        dec a
        sta (rX),y
        ; B2E6 BNE loc_B2F2
        bne loc_B2F2
        ; B2E8 DEC <<-$0E,X ; 상태 1 로 복귀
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
loc_B2EA:
        ; B2EA BSR cfoe_jump_speed ; 다음 점프
        jsr cfoe_jump_speed
        ; B2EC LDU #cfoe1_jump_script
        ldx #<(cfoe1_jump_script)
        stx z:rU
        ldx #>(cfoe1_jump_script)
        stx z:rU+1
        ; B2EF JSR script_set
        jsr far_s_script_set
loc_B2F2:
        ; B2F2 RTS
        rts

; 종류 2: 한 번의 출현이 다섯 명이 되어 한 줄로 달려와 멈추고, 쏘고, 자리를 바꾸고, 쏘고, 떠난다
cfoe2_group:
        ; B2F3 LDU #cfoe2_states
        ldx #<(cfoe2_states)
        stx z:rU
        ldx #>(cfoe2_states)
        stx z:rU+1
        ; B2F6 LSLB
        asl z:rB
        ; B2F7 JMP [B,U]
        ldx z:rB
        inx
        inx
        inx
        inx
        jmp (T_B2F7,x)
cfoe2_start:
        ; B309 PSHS X
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ; B30B BSR cfoe2_make_five
        jsr cfoe2_make_five
        ; B30D PULS X,PC
        plx
        stx z:rX+1
        plx
        stx z:rX
        rts

; 이 기록을 비우고 보병 기록 3-7을 설정한다
cfoe2_make_five:
        ; B30F LDA #$80 ; 256 프레임 동안 두 문에서 다른 보병이 나오지 않는다
        lda #$80
        ; B311 STA spawn_point0_timer
        sta a:spawn_point0_timer
        ; B314 STA spawn_point1_timer
        sta a:spawn_point1_timer
        ; B317 LDU #cfoe2_places_from_left ; 왼쪽에서 온 보병
        ldx #<(cfoe2_places_from_left)
        stx z:rU
        ldx #>(cfoe2_places_from_left)
        stx z:rU+1
        ; B31A LDD #$0120 ; 오른쪽으로 1.125 픽셀
        ldx #$20
        stx z:rB
        lda #$01
        ; B31D TST <<-3,X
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
        ; B31F BMI loc_B327
        bmi loc_B327
        ; B321 LDU #cfoe2_places_from_right ; 오른쪽에서 온 보병
        ldx #<(cfoe2_places_from_right)
        stx z:rU
        ldx #>(cfoe2_places_from_right)
        stx z:rU+1
        ; B324 LDD #$FEE0 ; 왼쪽으로 1.125 픽셀
        ldx #$E0
        stx z:rB
        lda #$FE
loc_B327:
        ; B327 CLR <<-$10,X ; 출현한 기록 자체는 쓰지 않는다
        tax
        clc
        lda z:rX
        adc #<(-16)
        sta z:rP
        lda z:rX+1
        adc #>(-16)
        sta z:rP+1
        txa
        tax
        cla
        sta (rP)
        sax
        ; B329 STD <tmp55 ; 속도
        sta z:tmp55
        ldx z:rB
        stx z:tmp55+1
        ; B32B LDX #soldier3 ; 기록 3
        ldx #<(soldier3)
        stx z:rX
        ldx #>(soldier3)
        stx z:rX+1
        ; B32E LDA #$05 ; 다섯 명
        lda #$05
        ; B330 STA <tmp54
        sta z:tmp54
loc_B332:
        ; B332 LDD #$C102 ; 상태 바이트 $C1, 종류 2
        ldx #$02
        stx z:rB
        lda #$C1
        ; B335 STD <<-$10,X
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
        lda z:rB
        ldy #1
        sta (rP),y
        ; B337 LDD #$0100 ; 상태 1, 하위 상태 0
        stz z:rB
        lda #$01
        ; B33A STD <<-$0E,X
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
        ; B33C CLRA  ; y 속도 없음
        cla
        ; B33D STD ,X
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        ; B33F JSR foe_choose_target ; 표적 플레이어를 고른다
        jsr foe_choose_target
        ; B342 LDD <tmp55
        ldx z:tmp55+1
        stx z:rB
        lda z:tmp55
        ; B344 STD <<-2,X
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
        ; B346 LDB #$84 ; 바닥선
        ldx #$84
        stx z:rB
        ; B348 LDA ,U+ ; 시작 x
        lda (rU)
        inc z:rU
        bne L376_
        inc z:rU+1
L376_:
        ; B34A STA <<-$0C,X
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
        ; B34C STB <<-$0A,X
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
        sta (rP)
        ; B34E LDD ,U++ ; 첫째와 둘째 자리
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L377_
        inc z:rU+1
L377_:
        inc z:rU
        bne L378_
        inc z:rU+1
L378_:
        ; B350 STD <$12,X
        ldy #18
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; B353 PSHS U
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; B355 LDU #cfoe2_run_script
        ldx #<(cfoe2_run_script)
        stx z:rU
        ldx #>(cfoe2_run_script)
        stx z:rU+1
        ; B358 JSR script_set
        jsr far_s_script_set
        ; B35B PULS U
        plx
        stx z:rU+1
        plx
        stx z:rU
        ; B35D LEAX <$48,X ; 다음 사람
        tay
        clc
        lda z:rX
        adc #72
        sta z:rX
        bcc L379_
        inc z:rX+1
L379_:
        tya
        ; B360 DEC <tmp54
        dec z:tmp54
        ; B362 BNE loc_B332
        beq *+5
        jmp loc_B332
        ; B364 RTS
        rts
cfoe2_to_place1:
        ; B387 JSR obj_move
        jsr far_s_obj_move
        ; B38A JSR obj_animate
        jsr far_s_obj_animate
        ; B38D LDA <<-$0C,X ; 첫째 자리까지의 거리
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
        ; B38F SUBA <$12,X
        sec
        ldy #18
        sbc (rX),y
        ; B392 ADDA #$02 ; 2 픽셀 이내
        clc
        adc #$02
        ; B394 CMPA #$05
        cmp #$05
        ; B396 BHI loc_B3A3
        beq L380_
        bcs loc_B3A3
L380_:
        ; B398 LDA <$12,X ; 정확히 그 자리
        ldy #18
        lda (rX),y
        ; B39B STA <<-$0C,X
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
        ; B39D LDA #$12 ; 18 프레임 대기
        lda #$12
        ; B39F STA <<5,X
        ldy #5
        sta (rX),y
        ; B3A1 INC <<-$0E,X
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
loc_B3A3:
        ; B3A3 RTS
        rts
cfoe2_shoot1:
        ; B3A4 DEC <<5,X
        ldy #5
        lda (rX),y
        dec a
        sta (rX),y
        ; B3A6 BNE loc_B3A3
        bne loc_B3A3
        ; B3A8 JSR cshot_new_if_clear ; 앞에 아무것도 없으면 새 탄
        jsr cshot_new_if_clear
        ; B3AB BCC loc_B3B4
        bcc loc_B3B4
        ; B3AD LDA #$02 ; 앞 가장자리의 맞은편 점을 겨눈다
        lda #$02
        ; B3AF STA <<2,Y
        ldy #2
        sta (rY),y
        ; B3B1 JSR cfoe_fire_16
        jsr cfoe_fire_16
loc_B3B4:
        ; B3B4 INC <<-$0E,X ; 둘째 자리로 간다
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
        ; B3B6 BSR cfoe2_turn_to_place2
        jsr cfoe2_turn_to_place2
        ; B3B8 RTS
        rts

; 둘째 자리로 향하는 속도와 방향을 정한다
; 자리가 같으면(가운데 사람, $70 과 $70): 속도는 왼쪽, 방향은 오른쪽. 보이는 영향 없음: 왼쪽으로 떠나고 스크립트에는 방향이 없다
cfoe2_turn_to_place2:
        ; B3B9 LDA <<-$0C,X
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
        ; B3BB CMPA <$13,X
        ldy #19
        cmp (rX),y
        ; B3BE BEQ loc_B3D5 ; 이미 그 자리에 있음
        beq loc_B3D5
        ; B3C0 BHI loc_B3CC
        beq L381_
        bcs loc_B3CC
L381_:
        ; B3C2 LDD #$0140 ; 오른쪽으로 1.25 픽셀
        ldx #$40
        stx z:rB
        lda #$01
loc_B3C5:
        ; B3C5 STD <<-2,X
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
        ; B3C7 LDA #$80 ; 방향 오른쪽
        lda #$80
loc_B3C9:
        ; B3C9 STA <<-3,X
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
        ; B3CB RTS
        rts
loc_B3CC:
        ; B3CC LDD #$FEC0 ; 왼쪽으로 1.25 픽셀
        ldx #$C0
        stx z:rB
        lda #$FE
        ; B3CF STD <<-2,X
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
        ; B3D1 LDA #$04 ; 방향 왼쪽
        lda #$04
        ; B3D3 BRA loc_B3C9
        bra loc_B3C9
loc_B3D5:
        ; B3D5 LDD #$FEC0
        ldx #$C0
        stx z:rB
        lda #$FE
        ; B3D8 BRA loc_B3C5
        bra loc_B3C5
cfoe2_to_place2:
        ; B3DA JSR obj_move
        jsr far_s_obj_move
        ; B3DD JSR obj_animate
        jsr far_s_obj_animate
        ; B3E0 LDA <<-$0C,X ; 둘째 자리까지의 거리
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
        ; B3E2 SUBA <$13,X
        sec
        ldy #19
        sbc (rX),y
        ; B3E5 ADDA #$02 ; 2 픽셀 이내
        clc
        adc #$02
        ; B3E7 CMPA #$05
        cmp #$05
        ; B3E9 BHI loc_B3F7
        beq L382_
        bcs loc_B3F7
L382_:
        ; B3EB LDA <$13,X ; 정확히 그 자리
        ldy #19
        lda (rX),y
        ; B3EE STA <<-$0C,X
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
        ; B3F0 LDD #$2800 ; 40 프레임 대기
        stz z:rB
        lda #$28
        ; B3F3 STD <<5,X
        ldy #5
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; B3F5 INC <<-$0E,X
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
loc_B3F7:
        ; B3F7 RTS
        rts
cfoe2_shoot2:
        ; B3F8 DEC <<5,X
        ldy #5
        lda (rX),y
        dec a
        sta (rX),y
        ; B3FA BNE loc_B3F7
        bne loc_B3F7
        ; B3FC JSR cshot_new_if_clear ; 앞에 아무것도 없으면 새 탄
        jsr cshot_new_if_clear
        ; B3FF BCC loc_B408
        bcc loc_B408
        ; B401 LDA #$02 ; 맞은편 점을 겨눈다
        lda #$02
        ; B403 STA <<2,Y
        ldy #2
        sta (rY),y
        ; B405 JSR cfoe_fire_16
        jsr cfoe_fire_16
loc_B408:
        ; B408 INC <<-$0E,X ; 떠남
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
        ; B40A RTS
        rts
cfoe2_leave:
        ; B40B JSR obj_animate
        jsr far_s_obj_animate
        ; B40E JSR obj_move ; 마지막 방향으로, 옆 검사가 비울 때까지
        jsr far_s_obj_move
        ; B411 RTS
        rts
cfoe3_walk:
        ; B423 JSR cfoe_walk_and_time ; 캐리 = 타이머가 다 됨
        jsr cfoe_walk_and_time
        ; B426 BCC loc_B45F
        bcs *+5
        jmp loc_B45F
        ; B428 TSTA  ; 0 = 옆으로 너무 치우침
        tax
        ; B429 BEQ loc_B460
        bne *+5
        jmp loc_B460
        ; B42B JSR cshot_new_if_clear ; 앞에 아무것도 없으면 새 탄
        jsr cshot_new_if_clear
        ; B42E BCC loc_B460
        bcs *+5
        jmp loc_B460
        ; B430 LDA maze_view ; 방의 맵 코드
        lda a:maze_view
        ; B433 CMPA #$0B ; 방 $0B
        cmp #$0B
        ; B435 BNE loc_B452
        beq *+5
        jmp loc_B452
        ; B437 LDU <<6,Y ; 쓰이지 않음
        ldy #6
        lda (rY),y
        sta z:rU+1
        iny
        lda (rY),y
        sta z:rU
        ; B439 LDA <p1_lives ; 두 플레이어의 목숨 합계
        lda z:p1_lives
        ; B43B ADDA <p2_lives
        clc
        adc z:p2_lives
        ; B43D CMPA #$02 ; 2 미만: 직선탄; 2 이상: 포물선, +5는 0으로 남음(두 번째 발 없음)
        cmp #$02
        ; B43F BCS loc_B452
        bcc loc_B452

; 탄 Y를 보병 X 총구의 포물선 탄(종류 1)으로 만든다
cshot_make_lob:
        ; B441 LDB #$01
        ldx #$01
        stx z:rB
        ; B443 STB <<-$0F,Y ; 유형 1
        tax
        clc
        lda z:rY
        adc #<(-15)
        sta z:rP
        lda z:rY+1
        adc #>(-15)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; B445 LDA <<-$0C,X ; x + 8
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
        ; B447 ADDA #$08
        clc
        adc #$08
        ; B449 LDB <<-$0A,X ; y + 16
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
        ; B44B ADDB #$10
        tax
        lda z:rB
        clc
        adc #$10
        sta z:rB
        sax
        ; B44D STA <<-$0C,Y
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
        ; B44F STB <<-$0A,Y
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
        ; B451 RTS
        rts
loc_B452:
        ; B452 LDA #$02 ; 앞 가장자리의 맞은편 점을 겨눈다
        lda #$02
        ; B454 STA <<2,Y
        ldy #2
        sta (rY),y
        ; B456 JSR cshot_aim
        jsr cshot_aim
        ; B459 LDD #$0C81 ; 12 프레임 뒤 다음 발
        ldx #$81
        stx z:rB
        lda #$0C
        ; B45C JSR cfoe_fire_start
        jsr cfoe_fire_start
loc_B45F:
        ; B45F RTS
        rts
loc_B460:
        ; B460 LDA #$0C ; 12 프레임 뒤 다시 시도
        lda #$0C
        ; B462 STA <<5,X
        ldy #5
        sta (rX),y
        ; B464 RTS
        rts
cfoe4_start:
        ; B4AD LDD #$FE00 ; 프레임당 2픽셀
        stz z:rB
        lda #$FE
        ; B4B0 JMP cfoe_start_speed
        jmp cfoe_start_speed
cfoe4_run:
        ; B4B3 JSR cfoe_walk_and_time
        jsr cfoe_walk_and_time
        ; B4B6 BCC loc_B4E1
        bcc loc_B4E1
        ; B4B8 TSTA  ; 0 = 옆으로 너무 치우침
        tax
        ; B4B9 LBEQ loc_B4E2
        beq loc_B4E2
        ; B4BD BSR cshot_new_shootable ; 마지막 탄 기록 4개 중 하나
        jsr cshot_new_shootable
        ; B4BF BCC loc_B4E1
        bcc loc_B4E1
        ; B4C1 LDA #$82 ; 맞은편 점, 느린 유형(b7)
        lda #$82
        ; B4C3 STA <<2,Y
        ldy #2
        sta (rY),y
        ; B4C5 JSR cshot_aim
        jsr cshot_aim
        ; B4C8 LDD #$0A81 ; 10 프레임 뒤 다음 것
        ldx #$81
        stx z:rB
        lda #$0A
        ; B4CB STA <<5,X
        ldy #5
        sta (rX),y
        ; B4CD STB <<-$10,Y
        tax
        clc
        lda z:rY
        adc #<(-16)
        sta z:rP
        lda z:rY+1
        adc #>(-16)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; B4CF LDD aim_speed_y ; 조준 계산의 속도 / 4
        ldx a:aim_speed_y+1
        stx z:rB
        lda a:aim_speed_y
        ; B4D2 ASRA
        cmp #$80
        ror a
        ; B4D3 RORB
        ror z:rB
        ; B4D4 ASRA
        cmp #$80
        ror a
        ; B4D5 RORB
        ror z:rB
        ; B4D6 STD <<-2,Y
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
        ; B4D8 LDD aim_speed_x ; y도 같음
        ldx a:aim_speed_x+1
        stx z:rB
        lda a:aim_speed_x
        ; B4DB ASRA
        cmp #$80
        ror a
        ; B4DC RORB
        ror z:rB
        ; B4DD ASRA
        cmp #$80
        ror a
        ; B4DE RORB
        ror z:rB
        ; B4DF STD ,Y
        sta (rY)
        lda z:rB
        ldy #1
        sta (rY),y
loc_B4E1:
        ; B4E1 RTS
        rts
loc_B4E2:
        ; B4E2 LDA #$0A ; 10 프레임 뒤 다시 시도
        lda #$0A
        ; B4E4 STA <<5,X
        ldy #5
        sta (rX),y
        ; B4E6 RTS
        rts

; 플레이어가 쏠 수 있는 기록을 얻는다. 출력: 캐리 1 = Y가 그 기록, 0 = 막혔거나 빈 기록 없음
cshot_new_shootable:
        ; B4E7 JSR cfoe_way_clear
        jsr cfoe_way_clear
        ; B4EA BCC loc_B4E1 ; 막힘
        bcc loc_B4E1
        ; B4EC LDY #enemy_shots_last4 ; 기록 8-11 만
        ldx #<(enemy_shots_last4)
        stx z:rY
        ldx #>(enemy_shots_last4)
        stx z:rY+1
        ; B4F0 LDA #$04
        lda #$04
        ; B4F2 JMP loc_A073 ; eshot_fire 의 안쪽
        jmp loc_A073

; 종류 5: 종류 1처럼 점프하지만 쏘지 않는다. 색 1의 핵이 있는 방마다 한 번 나온다
cfoe5_special:
        ; B4F5 LDU #cfoe5_states
        ldx #<(cfoe5_states)
        stx z:rU
        ldx #>(cfoe5_states)
        stx z:rU+1
        ; B4F8 LSLB
        asl z:rB
        ; B4F9 JSR [B,U]
        ldx z:rB
        inx
        inx
        inx
        inx
        jsr JT_B4F9
        ; B4FB LDA <<-7,X ; 스프라이트 색은 -7의 상위 니블
        tax
        clc
        lda z:rX
        adc #<(-7)
        sta z:rP
        lda z:rX+1
        adc #>(-7)
        sta z:rP+1
        txa
        lda (rP)
        ; B4FD LDB <<-$0E,X
        tax
        clc
        lda z:rX
        adc #<(-14)
        sta z:rP
        lda z:rX+1
        adc #>(-14)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sta z:rB
        sax
        ; B4FF BPL loc_B506 ; 살아 있음
        bpl loc_B506
        ; B501 ANDA #$0F ; 죽는 중: 색 0
        and #$0F
        ; B503 STA <<-7,X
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
        ; B505 RTS
        rts
loc_B506:
        ; B506 ANDA #$0F
        and #$0F
        ; B508 ORA #$10 ; 색 1
        ora #$10
        ; B50A STA <<-7,X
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
loc_B50C:
        ; B50C RTS
        rts
cfoe5_jump:
        ; B517 JSR obj_animate
        jsr far_s_obj_animate
        ; B51A JSR foe_fall ; 중력
        jsr far_s_foe_fall
        ; B51D BCC loc_B50C
        bcc loc_B50C
        ; B51F LDA <<-$0A,X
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
        ; B521 SUBA #$86 ; 바닥 위인가?
        sec
        sbc #$86
        ; B523 ADDA #$04
        clc
        adc #$04
        ; B525 CMPA #$09
        cmp #$09
        ; B527 BHI loc_B50C ; 아니오
        beq L383_
        bcs loc_B50C
L383_:
        ; B529 LDU #cfoe_stand_script
        ldx #<(cfoe_stand_script)
        stx z:rU
        ldx #>(cfoe_stand_script)
        stx z:rU+1
        ; B52C JSR script_set
        jsr far_s_script_set
        ; B52F LDD #$8410 ; 바닥선, 16 프레임 서 있음
        ldx #$10
        stx z:rB
        lda #$84
        ; B532 STA <<-$0A,X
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
        ; B534 STB <<5,X
        lda z:rB
        ldy #5
        sta (rX),y
        ; B536 INC <<-$0E,X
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
        ; B538 RTS
        rts

; 통로 보스의 끝: 쏠 수 있는 물체(기록 8-11)를 폭발시킨다
cshots_blow_up:
        ; B539 LDU #enemy_shots_last4
        ldx #<(enemy_shots_last4)
        stx z:rU
        ldx #>(enemy_shots_last4)
        stx z:rU+1
        ; B53C LDA #$04
        lda #$04
        ; B53E STA <tmp54
        sta z:tmp54
loc_B540:
        ; B540 LDA <<-$10,U ; 활성인가?
        php
        tax
        clc
        lda z:rU
        adc #<(-16)
        sta z:rP
        lda z:rU+1
        adc #>(-16)
        sta z:rP+1
        txa
        lda (rP)
        jsr merge_carry
        ; B542 BPL loc_B556
        bpl loc_B556
        ; B544 LDD #$FE00 ; 상태 -2: 폭발을 시작한다
        stz z:rB
        lda #$FE
        ; B547 STD <<-$0E,U
        php
        tax
        clc
        lda z:rU
        adc #<(-14)
        sta z:rP
        lda z:rU+1
        adc #>(-14)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
        plp
        ; B549 LDA #$20 ; 32프레임
        lda #$20
        ; B54B STA <<5,U
        ldy #5
        sta (rU),y
        ; B54D PSHS U
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; B54F LDB #$15
        ldx #$15
        stx z:rB
        ; B551 JSR sound_request
        jsr far_s_sound_request
        ; B554 PULS U
        plx
        stx z:rU+1
        plx
        stx z:rU
loc_B556:
        ; B556 LEAU <$18,U ; 다음 기록
        php
        tay
        clc
        lda z:rU
        adc #24
        sta z:rU
        bcc L384_
        inc z:rU+1
L384_:
        tya
        plp
        ; B559 DEC <tmp54
        dec z:tmp54
        ; B55B BNE loc_B540
        bne loc_B540
loc_B55D:
        ; B55D RTS
        rts

; 앞에 무언가 서 있지 않으면 보병 X의 새 탄 Y. 출력: 캐리 1 = 탄을 만듦
cshot_new_if_clear:
        ; B55E BSR cfoe_way_clear
        jsr cfoe_way_clear
        ; B560 BCC loc_B55D ; 막힘
        bcc loc_B55D
        ; B562 JMP eshot_fire
        jmp eshot_fire

; 출력: 캐리 0 = 종류 $1E 의 물체가 보병 X 앞에 있음, 캐리 1 = 비어 있음. U는 유지
cfoe_way_clear:
        ; B565 PSHS U
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; B567 BSR cfoe_way_clear_u
        jsr cfoe_way_clear_u
        ; B569 PULS U,PC
        plx
        stx z:rU+1
        plx
        stx z:rU
        rts
cfoe_way_clear_u:
        ; B56B LDU #enemies ; 스테이지 물체 기록을 하나씩 건너 6개
        ldx #<(enemies)
        stx z:rU
        ldx #>(enemies)
        stx z:rU+1
        ; B56E LDA #$06
        lda #$06
loc_B570:
        ; B570 LDB <<-$10,U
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
        ; B572 BEQ loc_B588
        beq loc_B588
        ; B574 LDB <<-$0F,U ; 유형
        tax
        clc
        lda z:rU
        adc #<(-15)
        sta z:rP
        lda z:rU+1
        adc #>(-15)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sta z:rB
        sax
        ; B576 CMPB #$1E ; 장갑판
        ldx z:rB
        cpx #$1E
        ; B578 BNE loc_B588
        bne loc_B588
        ; B57A LDB <<-$0C,X ; 보병의 가운데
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
        ; B57C ADDB #$10
        tax
        lda z:rB
        clc
        adc #$10
        sta z:rB
        sax
        ; B57E SUBB <<9,U ; 물체의 가운데
        tax
        lda z:rB
        sec
        ldy #9
        sbc (rU),y
        sta z:rB
        sax
        ; B580 ADDB #$0D ; 13 픽셀 이내
        tax
        lda z:rB
        clc
        adc #$0D
        sta z:rB
        sax
        ; B582 CMPB #$1B
        ldx z:rB
        cpx #$1B
        ; B584 BHI loc_B588
        beq L385_
        bcs loc_B588
L385_:
        ; B586 CLRB  ; 막힘
        stz z:rB
        clc
        ; B587 RTS
        rts
loc_B588:
        ; B588 LEAU <$30,U ; 기록 두 개 뒤로
        tay
        clc
        lda z:rU
        adc #48
        sta z:rU
        bcc L386_
        inc z:rU+1
L386_:
        tya
        ; B58B DECA
        dec a
        ; B58C BNE loc_B570
        beq *+5
        jmp loc_B570
        ; B58E COMB  ; 아무것도 찾지 못함
        lda z:rB
        eor #$FF
        sta z:rB
        sec
        ; B58F RTS
        rts
foe21_work:
        ; B626 LDA <<-$0D,X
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
        ; B628 LSLA
        asl a
        ; B629 LDU #foe21_substates
        ldx #<(foe21_substates)
        stx z:rU
        ldx #>(foe21_substates)
        stx z:rU+1
        ; B62C JMP [A,U]
        tax
        jmp (T_B62C,x)
foe21_run:
        ; B636 JSR obj_animate
        jsr far_s_obj_animate
        ; B639 JSR obj_move
        jsr far_s_obj_move
        ; B63C LDU #$3871 ; 오프셋과 폭: 56 픽셀 이내에서 멈춘다
        ldx #$71
        stx z:rU
        ldx #$38
        stx z:rU+1
        ; B63F LDA <<-$0A,X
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
        ; B641 CMPA #$60 ; 화면 위쪽인가?
        cmp #$60
        ; B643 BCS loc_B648
        bcc loc_B648
        ; B645 LDU #$2041 ; 더 아래: 32 픽셀 이내
        ldx #$41
        stx z:rU
        ldx #$20
        stx z:rU+1
loc_B648:
        ; B648 STU <tmp54
        ldx z:rU
        stx z:tmp54+1
        ldx z:rU+1
        stx z:tmp54
        ; B64A LDU <<9,X ; 그 표적
        ldy #9
        lda (rX),y
        sta z:rU+1
        iny
        lda (rX),y
        sta z:rU
        ; B64C LDA <<-$0C,U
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
        ; B64E SUBA <<-$0C,X ; x 거리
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
        ; B650 ADDA <tmp54
        clc
        adc z:tmp54
        ; B652 CMPA <tmp55
        cmp z:tmp55
        ; B654 BHI loc_B669 ; 너무 멂
        beq L388_
        bcs loc_B669
L388_:
        ; B656 LDB #$20 ; 첫 발은 표적보다 32 픽셀 뒤
        ldx #$20
        stx z:rB
        ; B658 LDA <<-3,X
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
        ; B65A BPL loc_B65D ; 왼쪽으로 달림: 표적의 오른쪽
        bpl loc_B65D
        ; B65C NEGB  ; 오른쪽으로 달림: 표적의 왼쪽
        lda z:rB
        eor #$FF
        inc a
        sta z:rB
loc_B65D:
        ; B65D ADDB <<-$0C,U
        tax
        clc
        lda z:rU
        adc #<(-12)
        sta z:rP
        lda z:rU+1
        adc #>(-12)
        sta z:rP+1
        txa
        lda z:rB
        clc
        adc (rP)
        sta z:rB
        ; B65F ADDB #$10 ; 플레이어의 가운데
        lda z:rB
        clc
        adc #$10
        sta z:rB
        ; B661 STB <<7,X ; +7 = 표적 점의 x
        lda z:rB
        ldy #7
        sta (rX),y
        ; B663 LDB #$08 ; 8프레임 뒤 발사
        ldx #$08
        stx z:rB
        ; B665 STB <<5,X
        lda z:rB
        ldy #5
        sta (rX),y
        ; B667 INC <<-$0D,X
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
loc_B669:
        ; B669 RTS
        rts
foe21_fire:
        ; B66A DEC <<5,X
        ldy #5
        lda (rX),y
        dec a
        sta (rX),y
        ; B66C BNE loc_B669
        bne loc_B669
        ; B66E JSR eshot_fire ; 새 탄, Y
        jsr eshot_fire
        ; B671 BCC loc_B6A7 ; 없음: 탄 없이 계속
        bcs *+5
        jmp loc_B6A7
        ; B673 CLRA  ; aim_velocity 용 뱅크 0
        cla
        ; B674 STA IO_BANKSWITCH
        jsr setbank
        ; B677 LDA <<7,X ; 표적 점: x = +7, y = $D8
        ldy #7
        lda (rX),y
        ; B679 LDB #$D8
        ldx #$D8
        stx z:rB
        ; B67B TFR D,U
        ldx z:rB
        stx z:rU
        sta z:rU+1
        ; B67D LDA <<-$0C,X ; 총구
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
        ; B67F ADDA #$10
        clc
        adc #$10
        ; B681 LDB <<-$0A,X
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
        ; B683 ADDB #$0F
        tax
        lda z:rB
        clc
        adc #$0F
        sta z:rB
        sax
        ; B685 STA <<-$0C,Y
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
        ; B687 STB <<-$0A,Y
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
        lda z:rB
        sta (rP)
        sax
        ; B689 JSR aim_velocity ; 속도
        jsr aim_velocity
        ; B68C JSR eshot_take_aim_speed ; 랭크 배율 적용
        jsr eshot_take_aim_speed
        ; B68F LDD <<-2,Y ; * 0.75: 1/2 ...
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
        ; B691 ASRA
        cmp #$80
        ror a
        ; B692 RORB
        ror z:rB
        ; B693 STD <tmp54
        sta z:tmp54
        ldx z:rB
        stx z:tmp54+1
        ; B695 ASRA  ; ... + 1/4
        cmp #$80
        ror a
        ; B696 RORB
        ror z:rB
        ; B697 ADDD <tmp54
        tax
        clc
        lda z:rB
        adc z:tmp54+1
        sta z:rB
        txa
        adc z:tmp54
        ; B699 STD <<-2,Y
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
        ; B69B LDD ,Y ; y도 같음
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        ; B69D ASRA
        cmp #$80
        ror a
        ; B69E RORB
        ror z:rB
        ; B69F STD <tmp54
        sta z:tmp54
        ldx z:rB
        stx z:tmp54+1
        ; B6A1 ASRA
        cmp #$80
        ror a
        ; B6A2 RORB
        ror z:rB
        ; B6A3 ADDD <tmp54
        tax
        clc
        lda z:rB
        adc z:tmp54+1
        sta z:rB
        txa
        adc z:tmp54
        ; B6A5 STD ,Y ; y 속도
        sta (rY)
        lda z:rB
        ldy #1
        sta (rY),y
loc_B6A7:
        ; B6A7 LDU #foe21_fire_script
        ldx #<(foe21_fire_script)
        stx z:rU
        ldx #>(foe21_fire_script)
        stx z:rU+1
        ; B6AA JSR script_set
        jsr far_s_script_set
        ; B6AD LDA #$16 ; 22프레임
        lda #$16
        ; B6AF STA <<5,X
        ldy #5
        sta (rX),y
        ; B6B1 INC <<-$0D,X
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
loc_B6B3:
        ; B6B3 RTS
        rts
foe21_after_shot:
        ; B6B4 JSR obj_animate
        jsr far_s_obj_animate
        ; B6B7 DEC <<5,X
        ldy #5
        lda (rX),y
        dec a
        sta (rX),y
        ; B6B9 BNE loc_B6B3
        bne loc_B6B3
        ; B6BB DEC <<6,X ; 남은 발수
        ldy #6
        lda (rX),y
        dec a
        sta (rX),y
        ; B6BD BNE loc_B6C8
        bne loc_B6C8
        ; B6BF LDU #foe21_run_script
        ldx #<(foe21_run_script)
        stx z:rU
        ldx #>(foe21_run_script)
        stx z:rU+1
        ; B6C2 JSR script_set
        jsr far_s_script_set
        ; B6C5 INC <<-$0D,X ; 계속 달린다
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
        ; B6C7 RTS
        rts
loc_B6C8:
        ; B6C8 LDB #$20 ; 다음 표적 점은 32 픽셀 더 앞
        ldx #$20
        stx z:rB
        ; B6CA LDA <<-3,X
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
        ; B6CC BMI loc_B6CF ; 보는 방향으로
        bmi loc_B6CF
        ; B6CE NEGB
        lda z:rB
        eor #$FF
        inc a
        sta z:rB
loc_B6CF:
        ; B6CF ADDB <<7,X
        lda z:rB
        clc
        ldy #7
        adc (rX),y
        sta z:rB
        ; B6D1 STB <<7,X
        lda z:rB
        ldy #7
        sta (rX),y
        ; B6D3 LDA #$14 ; 20 프레임 뒤 다음 발
        lda #$14
        ; B6D5 STA <<5,X
        ldy #5
        sta (rX),y
        ; B6D7 DEC <<-$0D,X ; 발사 상태로 복귀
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
        ; B6D9 RTS
        rts
foe21_leave:
        ; B6DA JSR obj_animate
        jsr far_s_obj_animate
        ; B6DD JMP obj_move
        jmp far_s_obj_move

; 상태 0: 속도 워드에 저장된 점(-2 = x, -1 = y)을 겨눈 뒤 직선으로 난다. 탄 종류 -1은 여기로 바로 온다
eshot_aimed:
        ; B6FD LDA <<-$0E,X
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
        ; B6FF BNE loc_B739 ; 이미 날고 있음
        beq *+5
        jmp loc_B739
        ; B701 LDU #eshot_aimed_script
        ldx #<(eshot_aimed_script)
        stx z:rU
        ldx #>(eshot_aimed_script)
        stx z:rU+1
        ; B704 JSR script_set
        jsr far_s_script_set
        ; B707 CLRA  ; aim_velocity 용 뱅크 0
        cla
        ; B708 STA IO_BANKSWITCH
        jsr setbank
        ; B70B INC <<-$0E,X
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
        ; B70D LDU <<-2,X ; 표적 점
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
        sta z:rU+1
        ldy #1
        lda (rP),y
        sta z:rU
        ; B70F LDA <<-$0C,X ; 자기 위치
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
        ; B711 ADDA #$08
        clc
        adc #$08
        ; B713 LDB <<-$0A,X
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
        ; B715 PSHS X
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ; B717 TFR X,Y ; Y = 탄
        ldx z:rX
        stx z:rY
        ldx z:rX+1
        stx z:rY+1
        ; B719 JSR aim_velocity
        jsr aim_velocity
        ; B71C JSR eshot_take_aim_speed ; 속도, 랭크 배율 적용
        jsr eshot_take_aim_speed
        ; B71F LDD <<-2,Y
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
        ; B721 TST <<-$0F,Y ; 종류 -1: * 2, 아니면 * 1.5
        tax
        clc
        lda z:rY
        adc #<(-15)
        sta z:rP
        lda z:rY+1
        adc #>(-15)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sax
        ; B723 BMI loc_B727
        bmi loc_B727
        ; B725 ASRA  ; 그 절반
        cmp #$80
        ror a
        ; B726 RORB
        ror z:rB
loc_B727:
        ; B727 ADDD <<-2,Y
        tax
        clc
        lda z:rY
        adc #<(-2)
        sta z:rP
        lda z:rY+1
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
        ; B729 STD <<-2,Y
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
        ; B72B LDD ,Y ; y도 같음
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        ; B72D TST <<-$0F,Y
        tax
        clc
        lda z:rY
        adc #<(-15)
        sta z:rP
        lda z:rY+1
        adc #>(-15)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sax
        ; B72F BMI loc_B733
        bmi loc_B733
        ; B731 ASRA
        cmp #$80
        ror a
        ; B732 RORB
        ror z:rB
loc_B733:
        ; B733 ADDD ,Y
        tax
        clc
        lda z:rB
        ldy #1
        adc (rY),y
        sta z:rB
        txa
        dey
        adc (rY),y
        ; B735 STD ,Y
        sta (rY)
        lda z:rB
        ldy #1
        sta (rY),y
        ; B737 PULS X,PC
        plx
        stx z:rX+1
        plx
        stx z:rX
        rts
loc_B739:
        ; B739 JSR obj_animate ; 애니메이션
        jsr far_s_obj_animate
        ; B73C JMP obj_move ; 일정한 속도
        jmp far_s_obj_move
