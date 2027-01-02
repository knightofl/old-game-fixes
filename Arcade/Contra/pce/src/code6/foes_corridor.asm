; CODE6: 아케이드 코드 AEF8 - B146 를 옮긴 것(원본: src/main/foes_corridor.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 종류 $10: 종류 0처럼 달린다. 막 턱을 넘어섰으면 거기 멈춰 종류 3이 된다. 게임에서는 만들어지지 않는다: 어느 출현 목록에도 없고 만드는 코드도 없다(강제로 만들면 동작함)
foe10_edge_stopper:
        ; AEF8 JSR foe0_runner ; 달리기
        jsr far_s_foe0_runner
        ; AEFB JSR foe_on_ground
        jsr far_s_foe_on_ground
        ; AEFE BCS loc_AF31 ; 아직 바닥 위
        bcc *+5
        jmp loc_AF31
        ; AF00 LDA <<-$0C,X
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
        ; AF02 ADDA #$10 ; 몸의 가운데
        clc
        adc #$10
        ; AF04 SUBA #$80
        sec
        sbc #$80
        ; AF06 ADDA #$3A
        clc
        adc #$3A
        ; AF08 CMPA #$B1 ; 화면 안쪽만: x = $36-$E7
        cmp #$B1
        ; AF0A BHI loc_AF31
        beq L365_
        bcc *+5
        jmp loc_AF31
L365_:
        ; AF0C LDA <<-$0C,X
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
        ; AF0E PSHS A ; x를 보관
        pha
        ; AF10 LDB #$04 ; 4픽셀 뒤의 점을 검사
        ldx #$04
        stx z:rB
        ; AF12 LDA <<-3,X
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
        ; AF14 BPL loc_AF17 ; 왼쪽으로 달림: 뒤쪽은 x가 큰 쪽
        bpl loc_AF17
        ; AF16 NEGB
        lda z:rB
        eor #$FF
        inc a
        sta z:rB
loc_AF17:
        ; AF17 ADDB <<-$0C,X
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
        ; AF19 STB <<-$0C,X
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
        ; AF1B JSR foe_on_ground ; 그 점의 맵 코드
        jsr far_s_foe_on_ground
        ; AF1E PULS B
        plx
        stx z:rB
        ; AF20 STB <<-$0C,X ; x 복원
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
        lda z:rB
        sta (rP)
        sax
        ; AF22 CMPA #$01 ; 1 또는 6 = 단단한 바닥: 턱이 바로 여기다
        cmp #$01
        ; AF24 BEQ loc_AF2A
        beq loc_AF2A
        ; AF26 CMPA #$06
        cmp #$06
        ; AF28 BNE loc_AF31
        bne loc_AF31
loc_AF2A:
        ; AF2A LDD #$0300 ; 유형 3, 상태 0
        stz z:rB
        lda #$03
        ; AF2D STD <<-$0F,X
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
        lda z:rB
        ldy #1
        sta (rP),y
        ; AF2F STB <<-$0D,X ; 하위 상태 0
        tax
        clc
        lda z:rX
        adc #<(-13)
        sta z:rP
        lda z:rX+1
        adc #>(-13)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
loc_AF31:
        ; AF31 RTS
        rts
cshot0_wait:
        ; B079 JSR obj_animate
        jsr far_s_obj_animate
        ; B07C DEC <<5,X ; 날아가기 전의 프레임
        ldy #5
        lda (rX),y
        dec a
        sta (rX),y
        ; B07E BNE loc_B082
        bne loc_B082
        ; B080 INC <<-$0E,X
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
loc_B082:
        ; B082 RTS
        rts
cshot0_fly:
        ; B083 JSR obj_animate
        jsr far_s_obj_animate
        ; B086 JSR obj_move ; 일정한 속도
        jsr far_s_obj_move
        ; B089 LDU #$DEDA ; $E0 을 겨눔: y = $DE 에서 끝, $DA 부터 위험
        ldx #$DA
        stx z:rU
        ldx #$DE
        stx z:rU+1
        ; B08C LDA <<2,X ; b0: 더 작은 y를 겨눈다
        ldy #2
        lda (rX),y
        ; B08E LSRA
        lsr a
        ; B08F BCC loc_B094
        bcc loc_B094
        ; B091 LDU #$C0BA ; $C0 을 겨눔: $C0 에서 끝, $BA 부터 위험
        ldx #$BA
        stx z:rU
        ldx #$C0
        stx z:rU+1
loc_B094:
        ; B094 LDA <<2,X ; b7: 다른 유형의 탄
        ldy #2
        lda (rX),y
        ; B096 BPL loc_B09B
        bpl loc_B09B
        ; B098 LDU #$DED6 ; $DE 에서 끝, $D6 부터 위험
        ldx #$D6
        stx z:rU
        ldx #$DE
        stx z:rU+1
loc_B09B:
        ; B09B STU <tmp55 ; tmp55 = 끝, tmp56 = 위험해지는 첫 y
        ldx z:rU
        stx z:tmp55+1
        ldx z:rU+1
        stx z:tmp55
        ; B09D LDA <<-$0A,X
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
        ; B09F CMPA <tmp55
        cmp z:tmp55
        ; B0A1 BCS loc_B0AA
        bcc loc_B0AA
        ; B0A3 LDA #$02 ; 2프레임 더
        lda #$02
        ; B0A5 STA <<5,X
        ldy #5
        sta (rX),y
        ; B0A7 INC <<-$0E,X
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
loc_B0A9:
        ; B0A9 RTS
        rts
loc_B0AA:
        ; B0AA CMPA <tmp56 ; 아직 플레이어 근처가 아님
        cmp z:tmp56
        ; B0AC BCS loc_B0A9
        bcc loc_B0A9
        ; B0AE LDA #$C1 ; 상태 바이트 $C1: 이제부터 맞힐 수 있다
        lda #$C1
        ; B0B0 STA <<-$10,X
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
        ; B0B2 RTS
        rts
cshot0_end:
        ; B0B3 DEC <<5,X
        ldy #5
        lda (rX),y
        dec a
        sta (rX),y
        ; B0B5 BNE loc_B0A9
        bne loc_B0A9
        ; B0B7 CLR <<-$10,X ; 비어 있음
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
        ; B0B9 RTS
        rts

; 보병이 통로 안쪽 끝을 벗어나면(x $3C-$A4) 비운다
cfoe_remove_at_side:
        ; B135 LDA <<-$0C,X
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
        ; B137 BPL loc_B140
        bpl loc_B140
        ; B139 CMPA #$A5 ; 오른쪽 문 너머
        cmp #$A5
        ; B13B BCS loc_B146
        bcc loc_B146
        ; B13D CLR <<-$10,X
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
        ; B13F RTS
        rts
loc_B140:
        ; B140 CMPA #$3B ; 왼쪽 문 너머
        cmp #$3B
        ; B142 BHI loc_B146
        beq L372_
        bcs loc_B146
L372_:
        ; B144 CLR <<-$10,X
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
loc_B146:
        ; B146 RTS
        rts
