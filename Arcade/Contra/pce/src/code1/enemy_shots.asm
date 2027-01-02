; CODE1: 아케이드 코드 A02E - A3A2 를 옮긴 것(원본: src/main/enemy_shots.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 프레임마다 한 번: 스테이지의 적 생성기, 모든 보병(X = $1660), 모든 적 탄(X = $1540)을 실행한다.
; 여기서 쓰는 기록 오프셋, X = 가운데: -$10 상태 바이트(b7 표시됨, b6 명중시키거나 맞을 수 있음, 0 빈 기록), -$0F 종류, -$0E 상태, -$0D 하위 상태,
; -$0C/-$0B x 워드, -$0A/-9 y 워드(y는 아래로 증가), -8/-7 스프라이트 코드, -6 스크립트 포인터, -4 스크립트 타이머, -3 방향,
; -2 x 속도, 0 y 속도(부호 있음, 프레임당 1/256 픽셀), +3 스프라이트 속성(b0 = y의 비트 8), +4 스크립트 유형, +5 타이머, +6 카운터 또는 포인터.
foes_update:
        ; A02E LDA #$0A ; 뱅크 A에 스크립트가 있다. 생성기도 목록을 거기서 읽는다
        lda #$0A
        ; A030 STA IO_BANKSWITCH
        jsr setbank
        ; A033 JSR spawn_update ; 스테이지 종류별 생성기
        jsr spawn_update
        ; A036 LDU #foes_update_table
        ldx #<(foes_update_table)
        stx z:rU
        ldx #>(foes_update_table)
        stx z:rU+1
        ; A039 LDA <stage_type
        lda z:stage_type
        ; A03B LSLA
        asl a
        ; A03C JMP [A,U] ; 나머지도 스테이지 종류별
        tax
        jmp (T_A03C,x)

; 스테이지 종류 5는 적과 탄 루틴이 따로 있다
foes_update_type5:
        ; A04A JSR cfoes_update ; 적 8개, 종류는 $B147
        jsr cfoes_update
        ; A04D JMP cshots_update ; 탄 12 개, 종류는 $B065
        jmp cshots_update

; 스테이지 종류 0-4
foes_update_normal:
        ; A050 JSR penalty_shots ; stage_time >= $39 부터 128 프레임마다: 양쪽에서 종류 -1 탄
        jsr penalty_shots
        ; A053 JSR foe_run_all ; 보병 10 개
        jsr foe_run_all
        ; A056 JMP eshots_update ; 다음은 탄 12 개
        bra eshots_update

; 적 탄 12 개를 실행한다
eshots_update:
        ; A121 LDX #enemy_shots
        ldx #<(enemy_shots)
        stx z:rX
        ldx #>(enemy_shots)
        stx z:rX+1
        ; A124 LDA #$0C ; $18 바이트 기록 12 개
        lda #$0C
        ; A126 STA <tmp54
        sta z:tmp54
loc_A128:
        ; A128 LDA <<-$10,X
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
        ; A12A BEQ loc_A138 ; 빈 기록
        beq loc_A138
        ; A12C LDA <<-$0F,X ; 유형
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
        ; A12E LSLA
        asl a
        ; A12F LDU #eshot_type_table
        ldx #<(eshot_type_table)
        stx z:rU
        ldx #>(eshot_type_table)
        stx z:rU+1
        ; A132 JSR [A,U] ; 종류별 핸들러
        tax
        jsr JT_A132
        ; A134 BSR obj_follow_scroll ; 스크롤을 따라간다
        jsr obj_follow_scroll
        ; A136 BSR eshot_remove_at_border ; 경계에서 제거
        jsr eshot_remove_at_border
loc_A138:
        ; A138 LEAX <$18,X
        tay
        clc
        lda z:rX
        adc #24
        sta z:rX
        bcc L340_
        inc z:rX+1
L340_:
        tya
        ; A13B DEC <tmp54
        dec z:tmp54
        ; A13D BNE loc_A128
        bne loc_A128
        ; A13F RTS
        rts

; 물체 X를 이번 프레임의 스크롤 반대로 옮긴다(x는 scroll_dy, y는 scroll_dx)
obj_follow_scroll:
        ; A140 LDA <scroll_dy
        lda z:scroll_dy
        ; A142 NEGA
        eor #$FF
        inc a
        ; A143 ADDA <<-$0C,X ; x - 스크롤 양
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
        ; A145 STA <<-$0C,X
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
        ; A147 LDA <scroll_dx
        lda z:scroll_dx
        ; A149 NEGA
        eor #$FF
        inc a
        ; A14A ADDA <<-$0A,X ; y - 스크롤 양
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        clc
        adc (rP)
        ; A14C STA <<-$0A,X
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
        ; A14E RTS
        rts

; 탄 X가 경계에 있으면 비운다: x = $FC-$03 또는 y = $F4-$FB
eshot_remove_at_border:
        ; A179 LDA <<-$0C,X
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
        ; A17B ADDA #$04 ; x가 0 근처(한 바퀴 돎)?
        clc
        adc #$04
        ; A17D CMPA #$08
        cmp #$08
        ; A17F BCS loc_A18B
        bcc loc_A18B
        ; A181 LDA <<-$0A,X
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
        ; A183 SUBA #$F8
        sec
        sbc #$F8
        ; A185 ADDA #$04 ; y - $F4 가 8 미만?
        clc
        adc #$04
        ; A187 CMPA #$08
        cmp #$08
        ; A189 BCC loc_A18D
        bcs loc_A18D
loc_A18B:
        ; A18B CLR <<-$10,X ; 기록을 비운다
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
loc_A18D:
        ; A18D RTS
        rts

; 탄 종류 1: 떨어지거나 바닥을 튀며 가고(상태는 만든 쪽이 정함) 착지하면 폭발한다. 관찰: 스테이지 6 비행 보스의 갈색 폭탄(b6:6E2C, 상태 4)
eshot1_roller:
        ; A18E LDU #eshot1_states
        ldx #<(eshot1_states)
        stx z:rU
        ldx #>(eshot1_states)
        stx z:rU+1

; 표 U에서 상태 -$0E 의 핸들러로 점프
eshot_run_state:
        ; A191 LDA <<-$0E,X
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
        ; A193 LSLA
        asl a
        ; A194 JMP [A,U]
        tay
        bmi eshot_explode
        lda (rU),y
        sta z:rJ
        iny
        lda (rU),y
        sta z:rJ+1
        jmp (rJ+$2000)

; 폭발: +5 = 남은 프레임. 마지막 22 프레임만 위험하다
eshot_explode:
        ; A201 JSR obj_animate
        jsr far_s_obj_animate
        ; A204 DEC <<5,X
        ldy #5
        lda (rX),y
        dec a
        sta (rX),y
        ; A206 BEQ loc_A213 ; 끝남
        beq loc_A213
        ; A208 LDA <<5,X
        ldy #5
        lda (rX),y
        ; A20A CMPA #$16 ; 그림이 최대 크기가 됨
        cmp #$16
        ; A20C BNE loc_A215
        bne loc_A215
        ; A20E LDA #$C0 ; 상태 바이트 $C0: 이제 플레이어를 맞힐 수 있다
        lda #$C0
        ; A210 STA <<-$10,X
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
        ; A212 RTS
        rts
loc_A213:
        ; A213 CLR <<-$10,X ; 기록을 비운다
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
loc_A215:
        ; A215 RTS
        rts

; 탄 종류 2: 표적을 향해 포물선으로 던지고, 표적 높이 근처의 바닥에서 폭발한다. 관찰: 막대 수류탄
eshot2_lob:
        ; A216 LDU #eshot2_states
        ldx #<(eshot2_states)
        stx z:rU
        ldx #>(eshot2_states)
        stx z:rU+1
        ; A219 JMP eshot_run_state
        bra eshot_run_state

; 탄 종류 3: 위로 올라가 경로 꼭대기에서 종류 4의 파편 셋으로 터진다. 관찰: 작은 빨간 로켓, 스테이지 3과 6
eshot3_shell:
        ; A23D LDU #eshot3_states
        ldx #<(eshot3_states)
        stx z:rU
        ldx #>(eshot3_states)
        stx z:rU+1
        ; A240 JMP eshot_run_state
        bra eshot_run_state

; 탄 종류 4: 포탄 파편. 떨어지다 표적 높이 근처의 바닥에서 폭발한다
eshot4_piece:
        ; A2CA LDU #eshot4_states
        ldx #<(eshot4_states)
        stx z:rU
        ldx #>(eshot4_states)
        stx z:rU+1
        ; A2CD JMP eshot_run_state
        jmp eshot_run_state

; 탄 종류 5: 만든 쪽이 정한 속도로 +5 프레임 난 뒤 종류 4처럼 떨어진다. 관찰: 스테이지 0 끝 관문의 둥근 포탄
eshot5_delayed:
        ; A30A LDU #eshot5_states
        ldx #<(eshot5_states)
        stx z:rU
        ldx #>(eshot5_states)
        stx z:rU+1
        ; A30D JMP eshot_run_state
        jmp eshot_run_state

; 탄 종류 8 (foe8_dropper 가 만듦): 위로 조금 던져진 뒤 착지할 때까지 떨어진다. 관찰: 스테이지 6 시작의 구르는 포탄
eshot8_dropped:
        ; A34A LDU #eshot8_states
        ldx #<(eshot8_states)
        stx z:rU
        ldx #>(eshot8_states)
        stx z:rU+1
        ; A34D JMP eshot_run_state
        jmp eshot_run_state
eshot8_fly:
        ; A36D JSR obj_animate
        jsr far_s_obj_animate
        ; A370 LDA #$08 ; 오르는 동안은 약한 중력,
        lda #$08
        ; A372 LDB ,X
        tax
        lda (rX)
        sta z:rB
        sax
        ; A374 BMI loc_A378
        bmi loc_A378
        ; A376 LDA #$18 ; 떨어질 때는 $18/256
        lda #$18
loc_A378:
        ; A378 JSR obj_fall
        jsr obj_fall
        ; A37B BCC loc_A394 ; 상승 중: 위험하지 않음
        bcc loc_A394
        ; A37D LDA #$C1 ; 하강 중: 위험
        lda #$C1
        ; A37F STA <<-$10,X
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
        ; A381 JSR eshot_land ; 바닥 검사
        jsr far_s_eshot_land
        ; A384 LDA <<-$0E,X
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
        ; A386 CMPA #$02 ; 상태 2 = 착지함
        cmp #$02
        ; A388 BNE loc_A394
        bne loc_A394
        ; A38A LDU #eshot_explosion_script
        ldx #<(eshot_explosion_script)
        stx z:rU
        ldx #>(eshot_explosion_script)
        stx z:rU+1
        ; A38D JSR script_set
        jsr far_s_script_set
        ; A390 LDA #$2C ; 44 프레임 폭발
        lda #$2C
        ; A392 STA <<5,X
        ldy #5
        sta (rX),y
loc_A394:
        ; A394 RTS
        rts

; 탄 종류 9: 거인의 원반, 핸들러는 뱅크 6
eshot9_far:
        ; A395 LDA #$06
        lda #$06
        ; A397 STA IO_BANKSWITCH
        jsr setbank
        ; A39A JMP disc_update ; 뱅크 6에서 실행
        jmp far_s_disc_update

; 탄 종류 $0A: 핸들러는 뱅크 6. 종류 1(상태 2) 또는 9가 된다. 드묾: 변형 2의 거인만 만든다(동작 5, 던질 때 4번마다). 거인의 내구력을 14 로 고정하고 관찰함
eshotA_far:
        ; A39D LDA #$06
        lda #$06
        ; A39F STA IO_BANKSWITCH
        jsr setbank
        ; A3A2 JMP triple_begin ; 뱅크 6에서 실행
        jmp far_s_triple_begin
