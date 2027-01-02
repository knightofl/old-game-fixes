; CODE0: 아케이드 코드 bB:6F18 - bB:71A1 를 옮긴 것(원본: src/main/enemy_helpers.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 물체가 범위 안에 있나? 입력: U = 워드 두 쌍(최소, 최대): 스테이지 유형 3-5는 첫 쌍을 -$0D/-$0C 에, 유형 0-2는 둘째 쌍을 +3의 b0 / -$0A 에 쓴다.
; 출력: 캐리 1 = 최소 <= 값 <= 최대. script_event 는 지워짐
en_in_range:
        ; bB:6F18 LDY #en_range_offsets
        ldx #<(en_range_offsets)
        stx z:rY
        ldx #>(en_range_offsets)
        stx z:rY+1
        ; bB:6F1C CLRB
        stz z:rB
        ; bB:6F1D STB <script_event
        ldx z:rB
        stx z:script_event
        ; bB:6F1F LDA <stage_type
        lda z:stage_type
        ; bB:6F21 CMPA #$03 ; 스테이지가 스크롤하는 축
        cmp #$03
        ; bB:6F23 BCC bB_loc_6F29
        bcs bB_loc_6F29
        ; bB:6F25 LDB #$02 ; 유형 0-2: 다른 좌표
        ldx #$02
        stx z:rB
        ; bB:6F27 LEAU <<4,U
        tay
        clc
        lda z:rU
        adc #4
        sta z:rU
        bcc L217_
        inc z:rU+1
L217_:
        tya
bB_loc_6F29:
        ; bB:6F29 LDD B,Y ; 기록 안에서 상위 바이트와 하위 바이트의 오프셋
        ldy z:rB
        lda (rY),y
        tax
        iny
        lda (rY),y
        sta z:rB
        txa
        ; bB:6F2B LDA A,X
        clx
        tay
        bpl *+3
        dex
        clc
        adc z:rX
        sta z:rP
        txa
        adc z:rX+1
        sta z:rP+1
        lda (rP)
        ; bB:6F2D ANDA #$01 ; 9비트 좌표
        and #$01
        ; bB:6F2F LDB B,X
        tay
        clc
        lda z:rB
        adc z:rX
        sta z:rP
        lda z:rX+1
        adc #$FF
        sta z:rP+1
        lda (rP)
        sta z:rB
        tya
        ; bB:6F31 CMPD ,U ; 최솟값보다 작음
        cmp (rU)
        bne L218_
        tax
        lda z:rB
        ldy #1
        cmp (rU),y
        sax
L218_:
        ; bB:6F34 BCC bB_loc_6F38
        bcs bB_loc_6F38
bB_loc_6F36:
        ; bB:6F36 CLRA
        cla
        clc
        ; bB:6F37 RTS
        rts
bB_loc_6F38:
        ; bB:6F38 CMPD <<2,U ; 최댓값 자체는 범위 안
        ldy #2
        cmp (rU),y
        bne L219_
        tax
        lda z:rB
        iny
        cmp (rU),y
        sax
L219_:
        ; bB:6F3B BHI bB_loc_6F36
        beq L220_
        bcs bB_loc_6F36
L220_:
        ; bB:6F3D COMA  ; 캐리 1: 안에 있음
        eor #$FF
        sec
        ; bB:6F3E RTS
        rts

; 플레이어가 물체에 닿았나? 닿았으면 물체 상태의 b5를 켜고 물체의 +$17 을 플레이어의 +$22 에 넣는다.
item_touch_player:
        ; bB:6F43 LDY #p1_rec ; 플레이어 1 먼저
        ldx #<(p1_rec)
        stx z:rY
        ldx #>(p1_rec)
        stx z:rY+1
        ; bB:6F47 LDB #$02
        ldx #$02
        stx z:rB
        ; bB:6F49 STB <tmpa2
        ldx z:rB
        stx z:tmpa2
bB_loc_6F4B:
        ; bB:6F4B LDA <<-$10,Y ; 플레이어가 활성이 아님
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
        ; bB:6F4D BPL bB_loc_6F7B
        bmi *+5
        jmp bB_loc_6F7B
        ; bB:6F4F LDA <<-$0F,Y ; 플레이어가 죽는 중: 상태가 음수
        tax
        clc
        lda z:rY
        adc #<(-15)
        sta z:rP
        lda z:rY+1
        adc #>(-15)
        sta z:rP+1
        txa
        lda (rP)
        ; bB:6F51 BMI bB_loc_6F7B
        bpl *+5
        jmp bB_loc_6F7B
        ; bB:6F53 LDD <<9,X ; 물체의 중심
        ldy #10
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; bB:6F55 SUBB <$2B,Y ; 플레이어 중심까지의 거리
        tax
        lda z:rB
        sec
        ldy #43
        sbc (rY),y
        sta z:rB
        sax
        ; bB:6F58 BHI bB_loc_6F5B
        beq L221_
        bcs bB_loc_6F5B
L221_:
        ; bB:6F5A NEGB
        tax
        lda z:rB
        eor #$FF
        inc a
        sta z:rB
        sax
bB_loc_6F5B:
        ; bB:6F5B CMPB <<$0D,X ; +$D = 닿는 거리
        tax
        lda z:rB
        ldy #13
        cmp (rX),y
        sax
        ; bB:6F5D BHI bB_loc_6F7B
        beq L222_
        bcs bB_loc_6F7B
L222_:
        ; bB:6F5F SUBA <$2A,Y ; 다른 축
        sec
        ldy #42
        sbc (rY),y
        ; bB:6F62 BHI bB_loc_6F65
        beq L223_
        bcs bB_loc_6F65
L223_:
        ; bB:6F64 NEGA
        eor #$FF
        inc a
bB_loc_6F65:
        ; bB:6F65 CMPA <<$0D,X ; 같은 닿는 거리
        ldy #13
        cmp (rX),y
        ; bB:6F67 BHI bB_loc_6F7B
        beq L224_
        bcs bB_loc_6F7B
L224_:
        ; bB:6F69 LDA <<$0D,X ; 닿는 거리 0: 닿을 수 없음
        ldy #13
        lda (rX),y
        ; bB:6F6B BEQ bB_loc_6F7B
        beq bB_loc_6F7B
        ; bB:6F6D LDA <<-$10,X ; 닿음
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
        ; bB:6F6F ORA #$20
        ora #$20
        ; bB:6F71 STA <<-$10,X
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
        ; bB:6F73 LDA <$17,X ; 플레이어가 얻는 것
        ldy #23
        lda (rX),y
        ; bB:6F76 STA <$22,Y
        ldy #34
        sta (rY),y
        ; bB:6F79 BRA bB_loc_6F83
        bra bB_loc_6F83
bB_loc_6F7B:
        ; bB:6F7B LDY #p2_rec ; 플레이어 2
        ldx #<(p2_rec)
        stx z:rY
        ldx #>(p2_rec)
        stx z:rY+1
        ; bB:6F7F DEC <tmpa2
        dec z:tmpa2
        ; bB:6F81 BNE bB_loc_6F4B
        beq *+5
        jmp bB_loc_6F4B
bB_loc_6F83:
        ; bB:6F83 RTS
        rts

; 어느 축으로든 화면을 벗어난 물체를 비운다
en_free_if_outside:
        ; bB:703B LDA <<-$0D,X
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
        ; bB:703D LDB <<-$0C,X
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
        ; bB:703F CMPD #$00F0 ; 0-$F0 은 화면 안
        cmp #$00
        bne L234_
        ldx z:rB
        cpx #$F0
L234_:
        ; bB:7043 BLS bB_loc_7058
        bcc bB_loc_7058
        beq bB_loc_7058
        ; bB:7045 CMPD #$01B0 ; $1B0-$1FF = 가장자리 앞 80 픽셀까지
        cmp #$01
        bne L235_
        ldx z:rB
        cpx #$B0
L235_:
        ; bB:7049 BCC bB_loc_7058
        bcs bB_loc_7058

; 물체의 기록 +5개를 모두 비운다
en_free:
        ; bB:704B LDB <<5,X
        tax
        ldy #5
        lda (rX),y
        sta z:rB
        sax
        ; bB:704D LEAY ,X
        ldx z:rX
        stx z:rY
        ldx z:rX+1
        stx z:rY+1
bB_loc_704F:
        ; bB:704F CLR <<-$10,Y ; 상태 0 = 비어 있음
        tax
        clc
        lda z:rY
        adc #<(-16)
        sta z:rP
        lda z:rY+1
        adc #>(-16)
        sta z:rP+1
        txa
        tax
        cla
        sta (rP)
        clc
        sax
        ; bB:7051 LEAY <$18,Y
        php
        tay
        clc
        lda z:rY
        adc #24
        sta z:rY
        bcc L236_
        inc z:rY+1
L236_:
        tya
        plp
        ; bB:7054 DECB
        dec z:rB
        ; bB:7055 BNE bB_loc_704F
        bne bB_loc_704F
        ; bB:7057 RTS
        rts
bB_loc_7058:
        ; bB:7058 LDA <<3,X ; 다른 축도 같은 검사
        ldy #3
        lda (rX),y
        ; bB:705A ANDA #$01
        and #$01
        ; bB:705C LDB <<-$0A,X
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
        ; bB:705E CMPD #$00F0 ; 0-$F0 은 화면 안
        cmp #$00
        bne L237_
        ldx z:rB
        cpx #$F0
L237_:
        ; bB:7062 BLS bB_loc_706A
        bcc bB_loc_706A
        beq bB_loc_706A
        ; bB:7064 CMPD #$01A0 ; $1A0-$1FF 도 안(96 픽셀), $F1-$19F 는 바깥
        cmp #$01
        bne L238_
        ldx z:rB
        cpx #$A0
L238_:
        ; bB:7068 BCS en_free
        bcc en_free
bB_loc_706A:
        ; bB:706A RTS
        rol a
        eor #1
        ror a
        rts

; 속도(-2를 -$0C 에, 0을 -$0A 에. 부호 있음, 1/256 픽셀)를 9비트 위치에 더한다
en_move:
        ; bB:7092 LDD <<-2,X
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
        ; bB:7094 ADDD <<-$0C,X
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
        ; bB:7096 STD <<-$0C,X
        php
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
        plp
        ; bB:7098 LDB <<-2,X ; 속도의 부호를 비트 8로
        php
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
        sta z:rB
        plp
        ; bB:709A SEX
        cla
        ldx z:rB
        bpl L241_
        lda #$FF
L241_:
        ; bB:709B ADCA <<-$0D,X
        php
        tax
        clc
        lda z:rX
        adc #<(-13)
        sta z:rP
        lda z:rX+1
        adc #>(-13)
        sta z:rP+1
        txa
        plp
        adc (rP)
        ; bB:709D ANDA #$01 ; 512 에서 처음으로 돌아감
        and #$01
        ; bB:709F STA <<-$0D,X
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
        ; bB:70A1 LDA <<3,X ; 속성의 다른 비트
        ldy #3
        lda (rX),y
        ; bB:70A3 ANDA #$FE
        and #$FE
        ; bB:70A5 STA <tmpa0
        sta z:tmpa0
        ; bB:70A7 LDD ,X ; 다른 축
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; bB:70A9 ADDD <<-$0A,X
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
        ; bB:70AB STD <<-$0A,X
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
        ; bB:70AD LDB ,X
        lda (rX)
        sta z:rB
        ; bB:70AF SEX
        cla
        ldx z:rB
        bpl L242_
        lda #$FF
L242_:
        ; bB:70B0 ADCA <<3,X ; 캐리와 부호
        ldy #3
        adc (rX),y
        ; bB:70B2 ANDA #$01
        and #$01
        ; bB:70B4 ORA <tmpa0 ; b0만 바뀜
        ora z:tmpa0
        ; bB:70B6 STA <<3,X
        ldy #3
        sta (rX),y
        ; bB:70B8 RTS
        rts

; 물체에서 그 표적(+$1E = 플레이어 기록)으로 가는 방향. 출력: +$18 = 0-15. 0 = -$0A 가 작아지는 쪽, 4 = -$0C 가 작아지는 쪽, 8 = -$0A 가 커지는 쪽, $C = -$0C 가 커지는 쪽.
; 표적을 맞힐 수 없으면(상태 b6이 0) 그대로 둔다
en_direction_to_target:
        ; bB:70B9 LDY <$1E,X
        ldy #30
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; bB:70BD LDA <<-$10,Y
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
        ; bB:70BF BITA #$40 ; b6: 맞힐 수 있음
        bit #$40
        ; bB:70C1 BEQ bB_loc_7122
        bne *+5
        jmp bB_loc_7122
        ; bB:70C3 LDU #angle_table ; 16 픽셀 단위 거리로 구한 사분면 안의 각도
        ldx #<(angle_table)
        stx z:rU
        ldx #>(angle_table)
        stx z:rU+1
        ; bB:70C6 CLRA
        cla
        ; bB:70C7 STA <tmpa4 ; 사분면 번호와 음수인 거리의 수
        sta z:tmpa4
        ; bB:70C9 STA <tmpa5
        sta z:tmpa5
        ; bB:70CB LDB <<-$0D,X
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
        sta z:rB
        ; bB:70CD LDA <<9,X
        ldy #9
        lda (rX),y
        ; bB:70CF SUBA <$2A,Y ; -$0C 축의 거리, 9비트
        sec
        ldy #42
        sbc (rY),y
        ; bB:70D2 ADCB #$00
        rol a
        eor #1
        ror a
        tax
        lda z:rB
        adc #$00
        sta z:rB
        sax
        ; bB:70D4 LSRB
        lsr z:rB
        ; bB:70D5 BCC bB_loc_70DD
        bcc bB_loc_70DD
        ; bB:70D7 LDB #$02 ; 표적의 좌표가 더 큼: 사분면 b1
        ldx #$02
        stx z:rB
        ; bB:70D9 STB <tmpa4
        ldx z:rB
        stx z:tmpa4
        ; bB:70DB INC <tmpa5
        inc z:tmpa5
bB_loc_70DD:
        ; bB:70DD LDB <<9,X
        tax
        ldy #9
        lda (rX),y
        sta z:rB
        sax
        ; bB:70DF CMPB <$2A,Y ; 거리를 양수로 만든다
        tax
        lda z:rB
        ldy #42
        cmp (rY),y
        sax
        ; bB:70E2 BCC bB_loc_70E5
        bcs bB_loc_70E5
        ; bB:70E4 NEGA
        eor #$FF
        inc a
bB_loc_70E5:
        ; bB:70E5 ANDA #$F0 ; 표 인덱스의 상위 절반
        and #$F0
        ; bB:70E7 STA <tmpa0
        sta z:tmpa0
        ; bB:70E9 LDA <<3,X
        ldy #3
        lda (rX),y
        ; bB:70EB ANDA #$01
        and #$01
        ; bB:70ED LDB <<$0A,X
        tax
        ldy #10
        lda (rX),y
        sta z:rB
        sax
        ; bB:70EF SUBB <$2B,Y ; -$0A 축의 거리
        tax
        lda z:rB
        sec
        ldy #43
        sbc (rY),y
        sta z:rB
        sax
        ; bB:70F2 ADCA #$00
        rol a
        eor #1
        ror a
        adc #$00
        ; bB:70F4 LSRA
        lsr a
        ; bB:70F5 BCC bB_loc_70FB
        bcc bB_loc_70FB
        ; bB:70F7 INC <tmpa4 ; 사분면 b0
        inc z:tmpa4
        ; bB:70F9 INC <tmpa5
        inc z:tmpa5
bB_loc_70FB:
        ; bB:70FB LDA <<$0A,X
        ldy #10
        lda (rX),y
        ; bB:70FD CMPA <$2B,Y ; 양수로 만든다
        ldy #43
        cmp (rY),y
        ; bB:7100 BCC bB_loc_7103
        bcs bB_loc_7103
        ; bB:7102 NEGB
        lda z:rB
        eor #$FF
        inc a
        sta z:rB
bB_loc_7103:
        ; bB:7103 LSRB  ; 인덱스의 하위 절반
        lsr z:rB
        ; bB:7104 LSRB
        lsr z:rB
        ; bB:7105 LSRB
        lsr z:rB
        ; bB:7106 LSRB
        lsr z:rB
        ; bB:7107 ADDB <tmpa0
        lda z:rB
        clc
        adc z:tmpa0
        sta z:rB
        ; bB:7109 CLRA
        cla
        ; bB:710A LDB D,U ; 0 = -$0A 방향 ... 4 = -$0C 방향
        tax
        clc
        lda z:rB
        adc z:rU
        sta z:rP
        txa
        adc z:rU+1
        sta z:rP+1
        txa
        lda (rP)
        sta z:rB
        ; bB:710C DEC <tmpa5 ; 음수인 거리가 꼭 하나: 각도를 반대로 센다
        dec z:tmpa5
        ; bB:710E BNE bB_loc_7116
        bne bB_loc_7116
        ; bB:7110 STB <tmpa5
        ldx z:rB
        stx z:tmpa5
        ; bB:7112 LDB #$04
        ldx #$04
        stx z:rB
        ; bB:7114 SUBB <tmpa5 ; 4 - 각도
        lda z:rB
        sec
        sbc z:tmpa5
        sta z:rB
bB_loc_7116:
        ; bB:7116 LDU #en_quadrant_base
        ldx #<(en_quadrant_base)
        stx z:rU
        ldx #>(en_quadrant_base)
        stx z:rU+1
        ; bB:7119 LDA <tmpa4 ; 사분면의 첫 방향
        lda z:tmpa4
        ; bB:711B ADDB A,U
        tay
        tax
        lda z:rB
        clc
        adc (rU),y
        sta z:rB
        sax
        ; bB:711D ANDB #$0F ; 16 방향
        tax
        lda z:rB
        and #$0F
        sta z:rB
        sax
        ; bB:711F STB <$18,X
        tax
        lda z:rB
        ldy #24
        sta (rX),y
        sax
bB_loc_7122:
        ; bB:7122 RTS
        rts

; 이동 스크립트: 단계마다 한 쌍의 속도를 몇 프레임 동안 유지한다. +$1D = 타이머, +6 = 스크립트 위치.
; 단계: 프레임 수, -2의 속도(워드), 0의 속도(워드). 끝: 0, 플래그, 다음 단계의 포인터. 플래그: b4는 속도 -2를, b5는 속도 0을 지우고 나머지는 script_event 로 간다.
en_move_script:
        ; bB:7127 CLR <script_event
        stz z:script_event
        ; bB:7129 LDA <$1D,X ; 타이머 0: 스크립트가 멈춰 있음
        ldy #29
        lda (rX),y
        ; bB:712C BEQ bB_loc_7166
        bne *+5
        jmp bB_loc_7166
        ; bB:712E DEC <$1D,X
        ldy #29
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; bB:7131 BNE bB_loc_7166
        beq *+5
        jmp bB_loc_7166
        ; bB:7133 LDU <<6,X ; 단계가 끝남
        ldy #6
        lda (rX),y
        sta z:rU+1
        iny
        lda (rX),y
        sta z:rU
        ; bB:7135 LDA ,U
        lda (rU)
        ; bB:7137 BNE bB_loc_7155 ; 보통 단계
        bne bB_loc_7155
        ; bB:7139 LDB <<1,U ; 끝 기록: 플래그
        ldy #1
        lda (rU),y
        sta z:rB
        ; bB:713B BITB #$10 ; b4: 한 축을 멈춤
        lda z:rB
        and #$10
        ; bB:713D BEQ bB_loc_7143
        beq bB_loc_7143
        ; bB:713F CLR <<-2,X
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
        ; bB:7141 CLR <<-1,X
        tax
        clc
        lda z:rX
        adc #<(-1)
        sta z:rP
        lda z:rX+1
        adc #>(-1)
        sta z:rP+1
        txa
        cla
        sta (rP)
bB_loc_7143:
        ; bB:7143 BITB #$20 ; b5: 다른 축을 멈춤
        lda z:rB
        and #$20
        ; bB:7145 BEQ bB_loc_714B
        beq bB_loc_714B
        ; bB:7147 CLR ,X
        cla
        sta (rX)
        ; bB:7149 CLR <<1,X
        ldy #1
        cla
        sta (rX),y
bB_loc_714B:
        ; bB:714B ANDB #$8F ; 나머지 플래그를 알림
        lda z:rB
        and #$8F
        sta z:rB
        ; bB:714D ORB <script_event
        lda z:rB
        ora z:script_event
        sta z:rB
        ; bB:714F STB <script_event
        ldx z:rB
        stx z:script_event
        ; bB:7151 LDU <<2,U ; 다음 단계. 시간이 0이면 스크립트는 거기서 멈춤
        ldy #2
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        ; bB:7153 LDA ,U
        lda (rU)
bB_loc_7155:
        ; bB:7155 STA <$1D,X
        ldy #29
        sta (rX),y
        tax
        ; bB:7158 BEQ bB_loc_7164
        beq bB_loc_7164
        ; bB:715A LDD <<1,U ; 이 단계의 속도
        ldy #2
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; bB:715C STD <<-2,X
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
        ; bB:715E LDD <<3,U
        ldy #4
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; bB:7160 STD ,X
        sta (rX)
        tax
        lda z:rB
        ldy #1
        sta (rX),y
        sax
        ; bB:7162 LEAU <<5,U
        tay
        clc
        lda z:rU
        adc #5
        sta z:rU
        bcc L243_
        inc z:rU+1
L243_:
        tya
bB_loc_7164:
        ; bB:7164 STU <<6,X ; 그다음 단계의 위치
        tax
        lda z:rU+1
        ldy #6
        sta (rX),y
        lda z:rU
        iny
        sta (rX),y
        txa
bB_loc_7166:
        ; bB:7166 RTS
        rts

; -$0C 방향으로 점점 크게 흔든다. +$12 = 지난 오프셋(부호 있음), +$13 = 최대 진폭. 출력: 최대 진폭에 이르면 script_event = 1.
en_shake_grow:
        ; bB:7167 CLR <script_event
        stz z:script_event
        ; bB:7169 LDA <$12,X
        ldy #18
        lda (rX),y
        ; bB:716C LDB <$12,X
        tax
        ldy #18
        lda (rX),y
        sta z:rB
        sax
        ; bB:716F BPL bB_loc_7172 ; 지난 오프셋의 크기
        bpl bB_loc_7172
        ; bB:7171 NEGA
        eor #$FF
        inc a
bB_loc_7172:
        ; bB:7172 CMPA <$13,X ; 이미 한계인가?
        ldy #19
        cmp (rX),y
        ; bB:7175 BCS bB_loc_717B
        bcc bB_loc_717B
        ; bB:7177 INC <script_event ; 예: 진폭 유지
        inc z:script_event
        ; bB:7179 BRA en_shake_apply
        bra en_shake_apply
bB_loc_717B:
        ; bB:717B LDB <$12,X
        ldy #18
        lda (rX),y
        sta z:rB
        ; bB:717E BMI bB_loc_7184 ; 한 픽셀 더
        bmi bB_loc_7184
        ; bB:7180 ADDB #$01
        lda z:rB
        clc
        adc #$01
        sta z:rB
        ; bB:7182 BRA en_shake_apply
        bra en_shake_apply
bB_loc_7184:
        ; bB:7184 ADDB #$FF
        lda z:rB
        clc
        adc #$FF
        sta z:rB
en_shake_apply:
        ; bB:7186 NEGB  ; 이번에는 반대 방향
        lda z:rB
        eor #$FF
        inc a
        sta z:rB
        ; bB:7187 STB <$12,X
        lda z:rB
        ldy #18
        sta (rX),y
        ; bB:718A ADDB <<-$0C,X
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
        clc
        adc (rP)
        sta z:rB
        ; bB:718C STB <<-$0C,X
        php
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
        plp
        ; bB:718E RTS
        rts

; -$0C 방향으로 호출마다 한 픽셀씩 작아지게 흔든다. 출력: 멈추면 script_event = 1.
en_shake_shrink:
        ; bB:718F CLR <script_event
        stz z:script_event
        clc
        ; bB:7191 LDB <$12,X
        ldy #18
        lda (rX),y
        sta z:rB
        ; bB:7194 BNE bB_loc_7199 ; 진폭 0
        bne bB_loc_7199
        ; bB:7196 INC <script_event
        inc z:script_event
        ; bB:7198 RTS
        rts
bB_loc_7199:
        ; bB:7199 BMI bB_loc_719F
        bmi bB_loc_719F
        ; bB:719B ADDB #$FF ; 한 픽셀 덜
        lda z:rB
        clc
        adc #$FF
        sta z:rB
        ; bB:719D BRA en_shake_apply
        bra en_shake_apply
bB_loc_719F:
        ; bB:719F ADDB #$01 ; 한 픽셀 덜, 음수 쪽
        lda z:rB
        clc
        adc #$01
        sta z:rB
        ; bB:71A1 BRA en_shake_apply
        bra en_shake_apply
