; CODE3: 아케이드 코드 b0:79A5 - b0:7AC9 를 옮긴 것(원본: src/main/aim_collision.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 스테이지 종류 5: 적탄($1540 부터 기록 12 개)과 두 플레이어를 판정한다(8A79 에서 점프).
hit_bullets_type5:
        ; b0:79A5 LDX #p1_rec
        ldx #<(p1_rec)
        stx z:rX
        ldx #>(p1_rec)
        stx z:rX+1
        ; b0:79A8 BSR hit_bullets_type5_player
        jsr hit_bullets_type5_player
        ; b0:79AA LDX #p2_rec ; 플레이어 2용 루틴으로 이어짐
        ldx #<(p2_rec)
        stx z:rX
        ldx #>(p2_rec)
        stx z:rX+1
hit_bullets_type5_player:
        ; b0:79AD LDU #enemy_shots
        ldx #<(enemy_shots)
        stx z:rU
        ldx #>(enemy_shots)
        stx z:rU+1
        ; b0:79B0 LDA #$0C ; 기록 12개
        lda #$0C
        ; b0:79B2 STA <tmp54
        sta z:tmp54
        ; b0:79B4 LDA <<-$10,X ; 플레이어가 맞을 수 있나?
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
        ; b0:79B6 CMPA #$C0
        cmp #$C0
        ; b0:79B8 BCS b0_loc_7A2B
        bcs *+5
        jmp b0_loc_7A2B
        ; b0:79BA LDA <<-$0C,X ; 플레이어의 중심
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
        ; b0:79BC ADDA #$0F
        clc
        adc #$0F
        ; b0:79BE LDB <<-$0A,X ; 세로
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
        ; b0:79C0 ADDB #$12
        tax
        lda z:rB
        clc
        adc #$12
        sta z:rB
        sax
        ; b0:79C2 STD <tmp55
        sta z:tmp55
        ldx z:rB
        stx z:tmp55+1
b0_loc_79C4:
        ; b0:79C4 LDA <<-$10,U ; 탄이 활성이고 위험한가?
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
        ; b0:79C6 CMPA #$C0
        cmp #$C0
        ; b0:79C8 BCS b0_loc_7A24
        bcs *+5
        jmp b0_loc_7A24
        ; b0:79CA LDA <<-$0F,U ; 종류 1은 엎드린 플레이어도 맞힌다
        tax
        clc
        lda z:rU
        adc #<(-15)
        sta z:rP
        lda z:rU+1
        adc #>(-15)
        sta z:rP+1
        txa
        lda (rP)
        ; b0:79CC CMPA #$01
        cmp #$01
        ; b0:79CE BEQ b0_loc_79DA
        beq b0_loc_79DA
        ; b0:79D0 LDA <<-$0F,X ; 플레이어 상태 2: 엎드림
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
        ; b0:79D2 CMPA #$02
        cmp #$02
        ; b0:79D4 BNE b0_loc_79DA
        bne b0_loc_79DA
        ; b0:79D6 LDA <<2,U ; +2 b7: 이 물체는 엎드린 플레이어도 맞힌다
        ldy #2
        lda (rU),y
        ; b0:79D8 BPL b0_loc_7A24
        bmi *+5
        jmp b0_loc_7A24
b0_loc_79DA:
        ; b0:79DA LDA <<-$0C,U ; 중심 사이의 가로 거리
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
        ; b0:79DC ADDA #$08
        clc
        adc #$08
        ; b0:79DE SUBA <tmp55
        sec
        sbc z:tmp55
        ; b0:79E0 LDB <<3,U ; 스프라이트 속성: 32 x 32 픽셀?
        tax
        ldy #3
        lda (rU),y
        sta z:rB
        sax
        ; b0:79E2 ANDB #$08
        tax
        lda z:rB
        and #$08
        sta z:rB
        sax
        ; b0:79E4 BEQ b0_loc_79EE
        beq b0_loc_79EE
        ; b0:79E6 ADDA #$16 ; 큼: 최대 22 픽셀
        clc
        adc #$16
        ; b0:79E8 CMPA #$2D
        cmp #$2D
        ; b0:79EA BHI b0_loc_7A24
        beq L119_
        bcc *+5
        jmp b0_loc_7A24
L119_:
        ; b0:79EC BRA b0_loc_79F4
        bra b0_loc_79F4
b0_loc_79EE:
        ; b0:79EE ADDA #$0A ; 작음: 최대 10픽셀
        clc
        adc #$0A
        ; b0:79F0 CMPA #$15
        cmp #$15
        ; b0:79F2 BHI b0_loc_7A24
        beq L120_
        bcc *+5
        jmp b0_loc_7A24
L120_:
b0_loc_79F4:
        ; b0:79F4 LDA <<-$0A,U ; 세로 거리
        tax
        clc
        lda z:rU
        adc #<(-10)
        sta z:rP
        lda z:rU+1
        adc #>(-10)
        sta z:rP+1
        txa
        lda (rP)
        ; b0:79F6 ADDA #$02
        clc
        adc #$02
        ; b0:79F8 SUBA <tmp56
        sec
        sbc z:tmp56
        ; b0:79FA LDB <<3,U ; 다시 큼 또는 작음
        tax
        ldy #3
        lda (rU),y
        sta z:rB
        sax
        ; b0:79FC ANDB #$08
        tax
        lda z:rB
        and #$08
        sta z:rB
        sax
        ; b0:79FE BEQ b0_loc_7A08
        beq b0_loc_7A08
        ; b0:7A00 ADDA #$16 ; 큼: 최대 22 픽셀
        clc
        adc #$16
        ; b0:7A02 CMPA #$2D
        cmp #$2D
        ; b0:7A04 BHI b0_loc_7A24
        beq L121_
        bcc *+5
        jmp b0_loc_7A24
L121_:
        ; b0:7A06 BRA b0_loc_7A0E
        bra b0_loc_7A0E
b0_loc_7A08:
        ; b0:7A08 ADDA #$0C ; 작음: 최대 12픽셀
        clc
        adc #$0C
        ; b0:7A0A CMPA #$19
        cmp #$19
        ; b0:7A0C BHI b0_loc_7A24
        beq L122_
        bcc *+5
        jmp b0_loc_7A24
L122_:
b0_loc_7A0E:
        ; b0:7A0E LDA <<5,X ; b7: 보호됨
        ldy #5
        lda (rX),y
        ; b0:7A10 BMI b0_loc_7A22
        bmi b0_loc_7A22
        ; b0:7A12 LDA <<-$10,X ; 플레이어 피격: 다시 맞지 않는다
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
        ; b0:7A14 ANDA #$BF
        and #$BF
        ; b0:7A16 STA <<-$10,X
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
        ; b0:7A18 LDA #$FF ; 플레이어 상태 -1: 죽는 중
        lda #$FF
        ; b0:7A1A STA <<-$0F,X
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
        ; b0:7A1C CLRA  ; 죽음의 단계 0
        cla
        ; b0:7A1D STA <<-$0E,X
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
        ; b0:7A1F STA <<-$10,U ; 탄을 없앤다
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
        ; b0:7A21 RTS
        rts
b0_loc_7A22:
        ; b0:7A22 CLR <<-$10,U ; 보호됨: 탄만 사라진다
        tax
        clc
        lda z:rU
        adc #<(-16)
        sta z:rP
        lda z:rU+1
        adc #>(-16)
        sta z:rP+1
        txa
        cla
        sta (rP)
b0_loc_7A24:
        ; b0:7A24 LEAU <$18,U ; 다음 탄
        tay
        clc
        lda z:rU
        adc #24
        sta z:rU
        bcc L123_
        inc z:rU+1
L123_:
        tya
        ; b0:7A27 DEC <tmp54
        dec z:tmp54
        ; b0:7A29 BNE b0_loc_79C4
        beq *+5
        jmp b0_loc_79C4
b0_loc_7A2B:
        ; b0:7A2B RTS
        rts

; 스테이지 종류 5: 플레이어 탄과 U = $1600 부터 기록에 있는 물체 4개($1540 의 12 개 중 마지막 4개)를 판정한다. 물체마다 5번 맞아야 한다.
hit_shots_objects:
        ; b0:7A2C LDX #p1_shots
        ldx #<(p1_shots)
        stx z:rX
        ldx #>(p1_shots)
        stx z:rX+1
        ; b0:7A2F LDA #$12 ; 플레이어 탄 18 개
        lda #$12
        ; b0:7A31 STA <tmp54
        sta z:tmp54
b0_loc_7A33:
        ; b0:7A33 LDA <<-$10,X ; 탄이 사용 중인가?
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
        ; b0:7A35 BPL b0_loc_7A8A
        bmi *+5
        jmp b0_loc_7A8A
        ; b0:7A37 LDA <<-$0D,X ; 단계 0: 아직 나는 중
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
        ; b0:7A39 BNE b0_loc_7A8A
        beq *+5
        jmp b0_loc_7A8A
        ; b0:7A3B LDU #enemy_shots_last4
        ldx #<(enemy_shots_last4)
        stx z:rU
        ldx #>(enemy_shots_last4)
        stx z:rU+1
        ; b0:7A3E LDA #$04 ; 물체 4개
        lda #$04
        ; b0:7A40 STA <tmp55
        sta z:tmp55
b0_loc_7A42:
        ; b0:7A42 LDA <<-$10,U ; 물체가 사용 중인가?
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
        ; b0:7A44 BPL b0_loc_7A83
        bmi *+5
        jmp b0_loc_7A83
        ; b0:7A46 LDA <<-$0E,U ; 음수 단계: 이미 폭발 중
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
        ; b0:7A48 BMI b0_loc_7A83
        bpl *+5
        jmp b0_loc_7A83
        ; b0:7A4A LDA <<-$0C,U ; 물체의 중심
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
        ; b0:7A4C ADDA #$08
        clc
        adc #$08
        ; b0:7A4E LDB <<-$0A,U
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
        ; b0:7A50 ADDB #$08
        tax
        lda z:rB
        clc
        adc #$08
        sta z:rB
        sax
        ; b0:7A52 SUBA <<5,X ; 가로: 최대 8픽셀
        sec
        ldy #5
        sbc (rX),y
        ; b0:7A54 ADDA #$08
        clc
        adc #$08
        ; b0:7A56 CMPA #$11
        cmp #$11
        ; b0:7A58 BHI b0_loc_7A83
        beq L124_
        bcc *+5
        jmp b0_loc_7A83
L124_:
        ; b0:7A5A SUBB <<6,X ; 세로: 최대 8픽셀
        lda z:rB
        sec
        ldy #6
        sbc (rX),y
        sta z:rB
        ; b0:7A5C ADDB #$08
        lda z:rB
        clc
        adc #$08
        sta z:rB
        ; b0:7A5E CMPB #$11
        ldx z:rB
        cpx #$11
        ; b0:7A60 BHI b0_loc_7A83
        beq L125_
        bcc *+5
        jmp b0_loc_7A83
L125_:
        ; b0:7A62 LDA #$08 ; 명중: 8프레임
        lda #$08
        ; b0:7A64 STA <<7,X
        ldy #7
        sta (rX),y
        ; b0:7A66 LDD #$01FF ; 탄 단계 -1, 상태 1
        ldx #$FF
        stx z:rB
        lda #$01
        ; b0:7A69 STD <<-$0E,X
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
        ; b0:7A6B INC <<-$0D,U ; 명중 수를 센다
        tax
        clc
        lda z:rU
        adc #<(-13)
        sta z:rP
        lda z:rU+1
        adc #>(-13)
        sta z:rP+1
        txa
        lda (rP)
        inc a
        sta (rP)
        ; b0:7A6D LDA <<-$0D,U
        tax
        clc
        lda z:rU
        adc #<(-13)
        sta z:rP
        lda z:rU+1
        adc #>(-13)
        sta z:rP+1
        txa
        lda (rP)
        ; b0:7A6F CMPA #$05 ; 다섯 번째에 파괴된다
        cmp #$05
        ; b0:7A71 BCS b0_loc_7A8A
        bcc b0_loc_7A8A
        ; b0:7A73 BSR object_explode
        jsr object_explode
        ; b0:7A75 LDD #$0485 ; 플레이어 2에게 2000점
        ldx #$85
        stx z:rB
        lda #$04
        ; b0:7A78 TST <<-$0F,X ; 탄의 주인
        tax
        clc
        lda z:rX
        adc #<(-15)
        sta z:rP
        lda z:rX+1
        adc #>(-15)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sax
        ; b0:7A7A BNE b0_loc_7A7E
        bne b0_loc_7A7E
        ; b0:7A7C LDB #$05 ; 플레이어 1에게 2000점
        ldx #$05
        stx z:rB
b0_loc_7A7E:
        ; b0:7A7E JSR cmd_add_b0
        jsr far_s_cmd_add_b0
        ; b0:7A81 BRA b0_loc_7A8A ; 탄 하나는 물체 하나만 맞힌다
        bra b0_loc_7A8A
b0_loc_7A83:
        ; b0:7A83 LEAU <$18,U ; 다음 물체
        tay
        clc
        lda z:rU
        adc #24
        sta z:rU
        bcc L126_
        inc z:rU+1
L126_:
        tya
        ; b0:7A86 DEC <tmp55
        dec z:tmp55
        ; b0:7A88 BNE b0_loc_7A42
        beq *+5
        jmp b0_loc_7A42
b0_loc_7A8A:
        ; b0:7A8A LEAX <$18,X ; 다음 탄
        tay
        clc
        lda z:rX
        adc #24
        sta z:rX
        bcc L127_
        inc z:rX+1
L127_:
        tya
        ; b0:7A8D DEC <tmp54
        dec z:tmp54
        ; b0:7A8F BNE b0_loc_7A33
        beq *+5
        jmp b0_loc_7A33
        ; b0:7A91 RTS
        rts

; 물체 U를 폭발시킨다; 사운드 $21.
; 시험 실행에서 한 번도 실행되지 않음: 물체 하나가 땅에 닿기 전에 5번 맞아야 한다(드묾).
object_explode:
        ; b0:7A92 LDD #$FE00 ; 단계 -2, 상태 0
        stz z:rB
        lda #$FE
        ; b0:7A95 STD <<-$0E,U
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
        ; b0:7A97 LDA #$20 ; $20프레임
        lda #$20
        ; b0:7A99 STA <<5,U
        ldy #5
        sta (rU),y
        ; b0:7A9B PSHS U
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; b0:7A9D LDB #$21 ; 사운드 $21
        ldx #$21
        stx z:rB
        ; b0:7A9F JSR sound_request_b0_mapped
        jsr sound_request_b0_mapped
        ; b0:7AA2 PULS U
        plx
        stx z:rU+1
        plx
        stx z:rU
        ; b0:7AA4 RTS
        rts

; 사운드 B를 요청한다, 고정 ROM의 89A3 과 같다. 번호는 모든 번호를 그대로 대응시키는 표 7ACA 를 거친다.
sound_request_b0_mapped:
        ; b0:7AA5 LDA <dsw3_inv ; DSW3 b2: 서비스 모드
        lda z:dsw3_inv
        ; b0:7AA7 BITA #$04
        bit #$04
        ; b0:7AA9 BNE b0_loc_7AB3
        bne b0_loc_7AB3
        ; b0:7AAB TST <demo_sound_on ; 데모 소리 켜짐
        ldx z:demo_sound_on
        ; b0:7AAD BNE b0_loc_7AB3
        bne b0_loc_7AB3
        ; b0:7AAF TST <game_running ; 어트랙트 모드에서는 무음
        ldx a:game_running
        ; b0:7AB1 BEQ b0_loc_7AC9
        beq b0_loc_7AC9
b0_loc_7AB3:
        ; b0:7AB3 LDU <snd_q_write
        ldx a:snd_q_write+1
        stx z:rU
        ldx a:snd_q_write
        stx z:rU+1
        ; b0:7AB5 LDY #sound_map_identity
        ldx #<(sound_map_identity)
        stx z:rY
        ldx #>(sound_map_identity)
        stx z:rY+1
        ; b0:7AB9 CLRA
        cla
        ; b0:7ABA LDB D,Y ; 항등: B는 그대로
        tax
        clc
        lda z:rB
        adc z:rY
        sta z:rP
        txa
        adc z:rY+1
        sta z:rP+1
        txa
        lda (rP)
        sta z:rB
        ; b0:7ABC STB ,U+
        lda z:rB
        sta (rU)
        inc z:rU
        bne L128_
        inc z:rU+1
L128_:
        ; b0:7ABE CMPU #$11EF ; 큐 끝에서 되감기
        ldx z:rU+1
        cpx #$11
        bne L129_
        ldx z:rU
        cpx #$EF
L129_:
        ; b0:7AC2 BLS b0_loc_7AC7
        bcc b0_loc_7AC7
        beq b0_loc_7AC7
        ; b0:7AC4 LDU #snd_queue
        ldx #<(snd_queue)
        stx z:rU
        ldx #>(snd_queue)
        stx z:rU+1
b0_loc_7AC7:
        ; b0:7AC7 STU <snd_q_write
        ldx z:rU
        stx a:snd_q_write+1
        ldx z:rU+1
        stx a:snd_q_write
b0_loc_7AC9:
        ; b0:7AC9 RTS
        rts
