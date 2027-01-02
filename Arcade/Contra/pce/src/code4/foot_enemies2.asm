; CODE4: 아케이드 코드 A9A5 - AED6 를 옮긴 것(원본: src/main/foot_enemies2.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

foe7_fire:
        ; A9A5 JSR obj_animate
        jsr far_s_obj_animate
        ; A9A8 DEC <<5,X
        ldy #5
        lda (rX),y
        dec a
        sta (rX),y
        ; A9AA BNE loc_A9F3 ; 아직 열리는 중
        beq *+5
        jmp loc_A9F3
        ; A9AC JSR eshot_fire
        jsr eshot_fire
        ; A9AF BCC loc_A9E7 ; 쏠 수 없음
        bcs *+5
        jmp loc_A9E7
        ; A9B1 LDA #$03 ; 포탄: 공중에서 파편 셋으로 폭발
        lda #$03
        ; A9B3 STA <<-$0F,Y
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
        ; A9B5 LDD #$0020 ; 프레임당 1/8픽셀씩 오른쪽으로 흐른다
        ldx #$20
        stx z:rB
        lda #$00
        ; A9B8 STD <<-2,Y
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
        ; A9BA LDA <<-$0F,X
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
        ; A9BC CMPA #$11 ; 종류 $11 은 위치가 다르다:
        cmp #$11
        ; A9BE BNE loc_A9C5
        bne loc_A9C5
        ; A9C0 LDD #$FB00 ; 프레임당 -5픽셀
        stz z:rB
        lda #$FB
        ; A9C3 BRA loc_A9C8
        bra loc_A9C8
loc_A9C5:
        ; A9C5 LDD #$FA80 ; 종류 7: -5.5
        ldx #$80
        stx z:rB
        lda #$FA
loc_A9C8:
        ; A9C8 STD ,Y
        sta (rY)
        lda z:rB
        ldy #1
        sta (rY),y
        ; A9CA LDA <<-$0C,X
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
        ; A9CC ADDA #$0C ; 구멍 위: x + 12, y - 16
        clc
        adc #$0C
        ; A9CE STA <<-$0C,Y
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
        ; A9D0 LDA <<-$0A,X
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
        ; A9D2 SUBA #$10
        sec
        sbc #$10
        ; A9D4 STA <<-$0A,Y
        tax
        clc
        lda z:rY
        adc #<(-10)
        sta z:rP
        lda z:rY+1
        adc #>(-10)
        sta z:rP+1
        txa
        sta (rP)
        ; A9D6 PSHS U,Y,X
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ; A9D8 TFR Y,X
        ldx z:rY
        stx z:rX
        ldx z:rY+1
        stx z:rX+1
        ; A9DA LDU #foe7_shot_script ; 스크립트에 끝 표시가 없다(bA:7161 이 84 가 아니라 04), 영향 없음: eshot3_rise 는 탄을 애니메이션하지 않아 첫 그림만 표시된다
        ldx #<(foe7_shot_script)
        stx z:rU
        ldx #>(foe7_shot_script)
        stx z:rU+1
        ; A9DD JSR script_set
        jsr far_s_script_set
        ; A9E0 PULS X,Y,U
        plx
        stx z:rX+1
        plx
        stx z:rX
        plx
        stx z:rY+1
        plx
        stx z:rY
        plx
        stx z:rU+1
        plx
        stx z:rU
        ; A9E2 LDB #$11 ; 발사 소리
        ldx #$11
        stx z:rB
        ; A9E4 JSR sound_request
        jsr far_s_sound_request
loc_A9E7:
        ; A9E7 LDU #foe7_fired_script ; 발사 후 스크립트
        ldx #<(foe7_fired_script)
        stx z:rU
        ldx #>(foe7_fired_script)
        stx z:rU+1
        ; A9EA JSR script_set
        jsr far_s_script_set
        ; A9ED LDA #$18 ; 24 프레임 동안
        lda #$18
        ; A9EF STA <<5,X
        ldy #5
        sta (rX),y
        ; A9F1 INC <<-$0E,X ; 상태 3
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
loc_A9F3:
        ; A9F3 RTS
        rts
foe7_after_shot:
        ; A9F4 JSR obj_animate
        jsr far_s_obj_animate
        ; A9F7 DEC <<5,X
        ldy #5
        lda (rX),y
        dec a
        sta (rX),y
        ; A9F9 BNE loc_A9F3
        bne loc_A9F3
        ; A9FB LDA #$30 ; 48 프레임 안에 닫힌다
        lda #$30
        ; A9FD STA <<5,X
        ldy #5
        sta (rX),y
        ; A9FF INC <<-$0E,X ; 상태 4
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
        ; AA01 LDU #foe7_closing_script ; 닫히는 스크립트
        ldx #<(foe7_closing_script)
        stx z:rU
        ldx #>(foe7_closing_script)
        stx z:rU+1
        ; AA04 JMP script_set
        jmp far_s_script_set
foe7_close:
        ; AA07 JSR obj_animate
        jsr far_s_obj_animate
        ; AA0A DEC <<5,X
        ldy #5
        lda (rX),y
        dec a
        sta (rX),y
        ; AA0C BNE loc_A9F3
        bne loc_A9F3
        ; AA0E LDA #$C0 ; 192 프레임 대기
        lda #$C0
        ; AA10 STA <<5,X
        ldy #5
        sta (rX),y
        ; AA12 LDA #$01 ; 상태 1
        lda #$01
        ; AA14 STA <<-$0E,X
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
        ; AA16 LDU #foe7_closed_script ; 닫힌 스크립트
        ldx #<(foe7_closed_script)
        stx z:rU
        ldx #>(foe7_closed_script)
        stx z:rU+1
        ; AA19 JMP script_set
        jmp far_s_script_set

; 상태 2, 하위 상태별. 종류 $12 의 상태 1이기도 하다
foeB_throw:
        ; AAF2 LDU #foeB_throw_substates
        ldx #<(foeB_throw_substates)
        stx z:rU
        ldx #>(foeB_throw_substates)
        stx z:rU+1
        ; AAF5 LDA <<-$0D,X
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
        ; AAF7 LSLA
        asl a
        ; AAF8 JMP [A,U]
        tax
        jmp (T_AAF8,x)

; 탄 Y의 x 속도 = 프레임당 표적 U까지의 거리 / 64. y 속도 -3과 중력 $18/256 이면 64 프레임 뒤 탄이 원래 높이로 돌아온다.
foe_calc_lob_speed:
        ; AB3E CLRB  ; 피제수의 하위 바이트 = 0
        stz z:rB
        ; AB3F CLR target_side_x ; 부호 플래그
        stz a:target_side_x
        ; AB42 LDA <<-$0C,U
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
        ; AB44 SUBA <<-$0C,X ; x 거리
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
        ; AB46 BCC loc_AB4F
        bcs loc_AB4F
        ; AB48 INC target_side_x ; 표적이 왼쪽
        inc a:target_side_x
        ; AB4B INC target_side_x
        inc a:target_side_x
        ; AB4E NEGA
        eor #$FF
        inc a
loc_AB4F:
        ; AB4F STD <div_word ; |거리| * 256
        sta z:div_word
        ldx z:rB
        stx z:div_word+1
        ; AB51 LDD #$0040 ; 제수 64
        ldx #$40
        stx z:rB
        lda #$00
        ; AB54 JSR math_divide ; 뱅크 0: 007452 로 나눗셈
        jsr math_divide
        ; AB57 LDD <div_word
        ldx z:div_word+1
        stx z:rB
        lda z:div_word
        ; AB59 TST target_side_x
        ldx a:target_side_x
        ; AB5C BEQ loc_AB63 ; 오른쪽: 양수
        beq loc_AB63
        ; AB5E COMA  ; 부호 반전
        eor #$FF
        ; AB5F COMB
        tax
        lda z:rB
        eor #$FF
        sta z:rB
        sax
        ; AB60 ADDD #$0001
        tax
        clc
        lda z:rB
        adc #$01
        sta z:rB
        txa
        adc #$00
loc_AB63:
        ; AB63 STD <<-2,Y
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
        ; AB65 RTS
        rts
foeB_throw_now:
        ; AAFE DEC <<5,X
        ldy #5
        lda (rX),y
        dec a
        sta (rX),y
        ; AB00 BNE loc_AB3D ; 아직 아님
        beq *+5
        jmp loc_AB3D
        ; AB02 LDA #$1C ; 팔 동작 28 프레임
        lda #$1C
        ; AB04 STA <<5,X
        ldy #5
        sta (rX),y
        ; AB06 INC <<-$0D,X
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
        ; AB08 JSR eshot_fire
        jsr eshot_fire
        ; AB0B BCC loc_AB37 ; 쏠 수 없음
        bcs *+5
        jmp loc_AB37
        ; AB0D LDA <<-$0F,X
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
        ; AB0F CMPA #$12
        cmp #$12
        ; AB11 BEQ loc_AB1F ; 버그: 종류 $12 (스테이지 6)는 항상 겨누지만 분기가 표적 읽기를 건너뛴다: U가 아직 AAFA (AAF2 에서 옴)라서 h = $84 (AAEE 의 바이트)를 겨눈다
        beq loc_AB1F
        ; AB13 LDU <<9,X ; 표적 기록
        ldy #9
        lda (rX),y
        sta z:rU+1
        iny
        lda (rX),y
        sta z:rU
        ; AB15 LDA <<-$0A,U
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
        ; AB17 SUBA <<-$0A,X
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        sec
        sbc (rP)
        ; AB19 ADDA #$10
        clc
        adc #$10
        ; AB1B CMPA #$21 ; 표적이 자기 높이의 16 픽셀 이내?
        cmp #$21
        ; AB1D BHI foeB_fixed_throw ; 아니오: 고정된 투척
        beq L357_
        bcs foeB_fixed_throw
L357_:
loc_AB1F:
        ; AB1F BSR foe_calc_lob_speed ; 표적 U에 떨어지도록 하는 x 속도(종류 $12: 항상 h = $84, AB11 참고)
        jsr foe_calc_lob_speed
        ; AB21 LDD #$FD00 ; y 속도 -3
        stz z:rB
        lda #$FD
        ; AB24 STD ,Y
        sta (rY)
        lda z:rB
        ldy #1
        sta (rY),y
loc_AB26:
        ; AB26 LDD #$0200 ; 탄 종류 2, 상태 0
        stz z:rB
        lda #$02
        ; AB29 STD <<-$0F,Y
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
        lda z:rB
        ldy #1
        sta (rP),y
        ; AB2B PSHS Y,X
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ; AB2D TFR Y,X
        ldx z:rY
        stx z:rX
        ldx z:rY+1
        stx z:rX+1
        ; AB2F LDU #foeB_shot_script ; 던진 탄의 그림
        ldx #<(foeB_shot_script)
        stx z:rU
        ldx #>(foeB_shot_script)
        stx z:rU+1
        ; AB32 JSR script_set
        jsr far_s_script_set
        ; AB35 PULS X,Y
        plx
        stx z:rX+1
        plx
        stx z:rX
loc_AB37:
        ; AB37 LDU #foeB_throw_script ; 던지기 스크립트
        ldx #<(foeB_throw_script)
        stx z:rU
        ldx #>(foeB_throw_script)
        stx z:rU+1
        ; AB3A JSR script_set
        jsr far_s_script_set
loc_AB3D:
        ; AB3D RTS
        rts
foeB_fixed_throw:
        ; AB66 LDD #$FF00 ; 짧은 투척: y 속도 -1
        stz z:rB
        lda #$FF
        ; AB69 STD ,Y
        sta (rY)
        lda z:rB
        ldy #1
        sta (rY),y
        ; AB6B LDD #$0040 ; x 속도 +0.25, 보는 방향과 무관
        ldx #$40
        stx z:rB
        lda #$00
        ; AB6E STD <<-2,Y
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
        ; AB70 BRA loc_AB26
        bra loc_AB26
foeB_after_throw:
        ; AB72 JSR obj_animate
        jsr far_s_obj_animate
        ; AB75 DEC <<5,X
        ldy #5
        lda (rX),y
        dec a
        sta (rX),y
        ; AB77 BNE loc_AB3D ; 스크립트가 아직 실행 중
        bne loc_AB3D
        ; AB79 LDA #$20 ; 32 프레임 뒤 다음 투척
        lda #$20
        ; AB7B STA <<5,X
        ldy #5
        sta (rX),y
        ; AB7D LDU #foeB_stand_pic ; 서 있는 그림
        ldx #<(foeB_stand_pic)
        stx z:rU
        ldx #>(foeB_stand_pic)
        stx z:rU+1
        ; AB80 JSR script_set
        jsr far_s_script_set
        ; AB83 LDA <<-$0F,X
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
        ; AB85 CMPA #$12
        cmp #$12
        ; AB87 BEQ loc_AB9B ; 종류 $12 는 던지기를 멈추지 않는다
        beq loc_AB9B
        ; AB89 INC <<6,X ; 투척을 센다
        ldy #6
        lda (rX),y
        inc a
        sta (rX),y
        ; AB8B LDA <<6,X
        ldy #6
        lda (rX),y
        ; AB8D CMPA #$04 ; 4번 던진 뒤
        cmp #$04
        ; AB8F BCS loc_AB9B
        bcc loc_AB9B
        ; AB91 INC <<-$0E,X ; 상태 3 = foe_run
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
        ; AB93 CLR <<-$0D,X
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
        ; AB95 LDU #foe_run_script ; 달리기 스크립트
        ldx #<(foe_run_script)
        stx z:rU
        ldx #>(foe_run_script)
        stx z:rU+1
        ; AB98 JMP script_set
        jmp far_s_script_set
loc_AB9B:
        ; AB9B DEC <<-$0D,X ; 하위 상태 0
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
        ; AB9D RTS
        rts

; x에서 표적 +9가 있는 쪽. 출력: B와 target_side_x = 0 오른쪽, 1 같은 x, 2 왼쪽
foe_target_side_x:
        ; ABB5 LDB #$01
        ldx #$01
        stx z:rB
        ; ABB7 LDY <<9,X
        ldy #9
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; ABBA LDA <<-$0C,X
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
        ; ABBC SUBA <<-$0C,Y
        tax
        clc
        lda z:rY
        adc #<(-12)
        sta z:rP
        lda z:rY+1
        adc #>(-12)
        sta z:rP+1
        txa
        sec
        sbc (rP)
        ; ABBE BEQ loc_ABC8 ; 같은 x: 1
        beq loc_ABC8
        ; ABC0 BCC loc_ABC3 ; 표적이 왼쪽: 2
        bcs loc_ABC3
        ; ABC2 NEGB  ; 오른쪽: 0
        lda z:rB
        eor #$FF
        inc a
        sta z:rB
loc_ABC3:
        ; ABC3 INCB
        inc z:rB
        ; ABC4 STB target_side_x ; 결과를 보관
        ldx z:rB
        stx a:target_side_x
        ; ABC7 RTS
        rts
loc_ABC8:
        ; ABC8 STB target_side_x
        ldx z:rB
        stx a:target_side_x
        ; ABCB RTS
        rts
foeC_fire:
        ; ACAC DEC <<5,X
        ldy #5
        lda (rX),y
        dec a
        sta (rX),y
        ; ACAE BNE loc_ACE4
        beq *+5
        jmp loc_ACE4
        ; ACB0 LDU #foeC_fire_script ; 발사 스크립트
        ldx #<(foeC_fire_script)
        stx z:rU
        ldx #>(foeC_fire_script)
        stx z:rU+1
        ; ACB3 JSR script_set
        jsr far_s_script_set
        ; ACB6 CLR <<$0D,X ; 이제부터 맞을 수 있다
        ldy #13
        cla
        sta (rX),y
        ; ACB8 LDA #$1C ; 28프레임
        lda #$1C
        ; ACBA STA <<5,X
        ldy #5
        sta (rX),y
        ; ACBC INC <<-$0E,X ; 상태 2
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
        ; ACBE JSR eshot_fire
        jsr eshot_fire
        ; ACC1 BCC loc_ACE4 ; 쏠 수 없음
        bcs *+5
        jmp loc_ACE4
        ; ACC3 LDA <<-$0C,Y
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
        ; ACC5 ADDA #$0C ; 총구: 오른쪽 12, 아래 4
        clc
        adc #$0C
        ; ACC7 STA <<-$0C,Y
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
        ; ACC9 LDB <<-$0A,Y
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
        sta z:rB
        ; ACCB ADDB #$04
        lda z:rB
        clc
        adc #$04
        sta z:rB
        ; ACCD STB <<-$0A,Y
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
        ; ACCF LDA #$80 ; 탄을 오른쪽으로 나는 것으로 표시
        lda #$80
        ; ACD1 STA <<-3,Y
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
        ; ACD3 PSHS X
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ; ACD5 TFR Y,X
        ldx z:rY
        stx z:rX
        ldx z:rY+1
        stx z:rX+1
        ; ACD7 LDU #eshot_large_pic ; 탄 그림
        ldx #<(eshot_large_pic)
        stx z:rU
        ldx #>(eshot_large_pic)
        stx z:rU+1
        ; ACDA JSR script_set
        jsr far_s_script_set
        ; ACDD LDB #$0C ; 발사 소리
        ldx #$0C
        stx z:rB
        ; ACDF JSR sound_request
        jsr far_s_sound_request
        ; ACE2 PULS X
        plx
        stx z:rX+1
        plx
        stx z:rX
loc_ACE4:
        ; ACE4 RTS
        rts
foeC_after_shot:
        ; ACE5 JSR obj_animate
        jsr far_s_obj_animate
        ; ACE8 DEC <<5,X
        ldy #5
        lda (rX),y
        dec a
        sta (rX),y
        ; ACEA BNE loc_ACE4
        bne loc_ACE4
        ; ACEC LDA #$20 ; 32 프레임 뒤 다음 발
        lda #$20
        ; ACEE STA <<5,X
        ldy #5
        sta (rX),y
        ; ACF0 LDU #foeC_wait_pic ; 대기 그림
        ldx #<(foeC_wait_pic)
        stx z:rU
        ldx #>(foeC_wait_pic)
        stx z:rU+1
        ; ACF3 JSR script_set
        jsr far_s_script_set
        ; ACF6 DEC <<-$0E,X ; 상태 1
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
        ; ACF8 RTS
        rts

; 플레이어 탄 18 개(X = $1390)를 약점과 방패에 대해 검사한다
foeC_hit_test:
        ; ACF9 LDA <<$0D,X
        ldy #13
        lda (rX),y
        ; ACFB BNE loc_ACE4 ; 아직 쏘지 않음
        bne loc_ACE4
        ; ACFD LDU #p1_shots
        ldx #<(p1_shots)
        stx z:rU
        ldx #>(p1_shots)
        stx z:rU+1
        ; AD00 LDA #$12 ; 탄 18 개
        lda #$12
        ; AD02 STA <tmp54
        sta z:tmp54
        ; AD04 LDA <<-$0C,X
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
        ; AD06 ADDA #$0F ; 약점 x + 15, y + 15 를 tmp55 / tmp56 에
        clc
        adc #$0F
        ; AD08 LDB <<-$0A,X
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
        ; AD0A ADDB #$0F
        tax
        lda z:rB
        clc
        adc #$0F
        sta z:rB
        sax
        ; AD0C STD <tmp55
        sta z:tmp55
        ldx z:rB
        stx z:tmp55+1
        ; AD0E ADDA #$10 ; 방패는 16 픽셀 더 오른쪽
        clc
        adc #$10
        ; AD10 STA <tmp57
        sta z:tmp57
loc_AD12:
        ; AD12 LDB <<-$10,U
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
        sta z:rB
        ; AD14 CMPB #$C0 ; 탄이 활성 아님
        ldx z:rB
        cpx #$C0
        ; AD16 BCS loc_AD81
        bcs *+5
        jmp loc_AD81
        ; AD18 LDA <tmp55
        lda z:tmp55
        ; AD1A CMPA #$10 ; 왼쪽 경계(한 바퀴 돎): 방패만
        cmp #$10
        ; AD1C BCS loc_AD3A
        bcc loc_AD3A
        ; AD1E LDA <<5,U ; 탄의 x(+5)
        ldy #5
        lda (rU),y
        ; AD20 SUBA <tmp55
        sec
        sbc z:tmp55
        ; AD22 ADDA #$0B ; 11 픽셀 이내
        clc
        adc #$0B
        ; AD24 CMPA #$17
        cmp #$17
        ; AD26 BHI loc_AD3A
        beq L358_
        bcs loc_AD3A
L358_:
        ; AD28 LDB <<6,U ; 탄의 y(+6)
        ldy #6
        lda (rU),y
        sta z:rB
        ; AD2A SUBB <tmp56
        lda z:rB
        sec
        sbc z:tmp56
        sta z:rB
        ; AD2C ADDB #$0B ; 11 픽셀 이내
        lda z:rB
        clc
        adc #$0B
        sta z:rB
        ; AD2E CMPB #$17
        ldx z:rB
        cpx #$17
        ; AD30 BHI loc_AD3A
        beq L359_
        bcs loc_AD3A
L359_:
        ; AD32 CLR <<-$10,U ; 약점 명중: 탄을 제거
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
        ; AD34 LDD #$FF00 ; 그리고 죽는다(상태 -1)
        stz z:rB
        lda #$FF
        ; AD37 STD <<-$0E,X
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
        ; AD39 RTS
        rts
loc_AD3A:
        ; AD3A LDA <<5,U
        ldy #5
        lda (rU),y
        ; AD3C SUBA <tmp57
        sec
        sbc z:tmp57
        ; AD3E ADDA #$08 ; 방패에서 x로 8픽셀 이내이고
        clc
        adc #$08
        ; AD40 CMPA #$11
        cmp #$11
        ; AD42 BHI loc_AD81
        beq L360_
        bcc *+5
        jmp loc_AD81
L360_:
        ; AD44 LDA <<6,U
        ldy #6
        lda (rU),y
        ; AD46 SUBA <tmp56
        sec
        sbc z:tmp56
        ; AD48 ADDA #$0E ; y로 14 픽셀 이내?
        clc
        adc #$0E
        ; AD4A CMPA #$1D
        cmp #$1D
        ; AD4C BHI loc_AD81
        beq L361_
        bcc *+5
        jmp loc_AD81
L361_:
        ; AD4E PSHS U
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; AD50 LDB #$07 ; 방패 소리
        ldx #$07
        stx z:rB
        ; AD52 JSR sound_request
        rol a
        eor #1
        ror a
        jsr far_s_sound_request
        ; AD55 PULS U
        plx
        stx z:rU+1
        plx
        stx z:rU
        ; AD57 LDA <<-$10,U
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
        ; AD59 ANDA #$BF ; 탄은 소모됨
        and #$BF
        ; AD5B STA <<-$10,U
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
        ; AD5D LDA <<7,U
        ldy #7
        lda (rU),y
        ; AD5F CMPA #$02 ; 탄 유형 +7 = 2 는 다르게 끝난다
        cmp #$02
        ; AD61 BNE loc_AD6C
        bne loc_AD6C
        ; AD63 LDD #$03FF ; 탄의 상태 3, 단계 -1
        ldx #$FF
        stx z:rB
        lda #$03
        ; AD66 STD <<-$0E,U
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
        ; AD68 LDB #$08
        ldx #$08
        stx z:rB
        ; AD6A BRA loc_AD71
        bra loc_AD71
loc_AD6C:
        ; AD6C LDD #$0008 ; 단계 0. 둘 다: 충돌을 표시, +7 = 8
        ldx #$08
        stx z:rB
        lda #$00
        ; AD6F STA <<-$0D,U
        tax
        clc
        lda z:rU
        adc #<(-13)
        sta z:rP
        lda z:rU+1
        adc #>(-13)
        sta z:rP+1
        txa
        sta (rP)
loc_AD71:
        ; AD71 STB <<7,U
        lda z:rB
        ldy #7
        sta (rU),y
        ; AD73 INC <<$0F,X ; 방패 명중을 센다
        ldy #15
        lda (rX),y
        inc a
        sta (rX),y
        ; AD75 LDA <<$0F,X
        ldy #15
        lda (rX),y
        ; AD77 CMPA #$0F ; 15 번째도 죽인다
        cmp #$0F
        ; AD79 BNE loc_AD81
        bne loc_AD81
        ; AD7B LDD #$FF00 ; 상태 -1
        stz z:rB
        lda #$FF
        ; AD7E STD <<-$0E,X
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
        ; AD80 RTS
        rts
loc_AD81:
        ; AD81 LEAU <$18,U ; 다음 탄
        tay
        clc
        lda z:rU
        adc #24
        sta z:rU
        bcc L362_
        inc z:rU+1
L362_:
        tya
        ; AD84 DEC <tmp54
        dec z:tmp54
        ; AD86 BNE loc_AD12
        beq *+5
        jmp loc_AD12
        ; AD88 RTS
        rts
foeA_start:
        ; ADBB CLR <<7,X ; 아직 돌아온 적 없음
        ldy #7
        cla
        sta (rX),y

; foeA_dying 이 다시 들어온다
foeA_restart:
        ; ADBD LDA #$40
        lda #$40
        ; ADBF STA <<5,X ; 64 프레임 숨어 있음
        ldy #5
        sta (rX),y
        ; ADC1 LDA <<-$0C,X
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
        ; ADC3 LDB <<-$0A,X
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
        ; ADC5 STD <$30,X ; 원래 위치
        ldy #48
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; ADC8 LDU #foeE_open_script ; 종류 $0E 의 스크립트
        ldx #<(foeE_open_script)
        stx z:rU
        ldx #>(foeE_open_script)
        stx z:rU+1
        ; ADCB LDA <<-$0F,X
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
        ; ADCD CMPA #$0A
        cmp #$0A
        ; ADCF BNE loc_ADD9 ; 유형 $0E
        bne loc_ADD9
        ; ADD1 LDA #$80 ; 종류 $0A: 아직 맞지 않음
        lda #$80
        ; ADD3 JSR foe_set_status
        jsr far_s_foe_set_status
        ; ADD6 LDU #foeA_open_script ; 그 종류의 열리는 스크립트
        ldx #<(foeA_open_script)
        stx z:rU
        ldx #>(foeA_open_script)
        stx z:rU+1
loc_ADD9:
        ; ADD9 JSR script_set
        jsr far_s_script_set
        ; ADDC INC <<-$0E,X ; 상태 1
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
        ; ADDE CLR <<-$0D,X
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
        ; ADE0 RTS
        rts

; 상태 1, 하위 상태별
foeA_work:
        ; ADE1 LDU #foeA_substates
        ldx #<(foeA_substates)
        stx z:rU
        ldx #>(foeA_substates)
        stx z:rU+1
        ; ADE4 LDA <<-$0D,X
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
        ; ADE6 LSLA
        asl a
        ; ADE7 JMP [A,U]
        tax
        jmp (T_ADE7,x)
foeA_hidden:
        ; ADF1 DEC <<5,X
        ldy #5
        lda (rX),y
        dec a
        sta (rX),y
        ; ADF3 BNE loc_ADFC
        bne loc_ADFC
        ; ADF5 LDD #$2000 ; 32 프레임 열림, 0발
        stz z:rB
        lda #$20
        ; ADF8 STD <<5,X
        ldy #5
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; ADFA INC <<-$0D,X ; 하위 상태 1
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
loc_ADFC:
        ; ADFC RTS
        rts
foeA_fire:
        ; ADFD JSR obj_animate
        jsr far_s_obj_animate
        ; AE00 DEC <<5,X
        ldy #5
        lda (rX),y
        dec a
        sta (rX),y
        ; AE02 BNE loc_ADFC ; 아직 아님
        bne loc_ADFC
        ; AE04 LDA #$C1 ; 이제부터 맞을 수 있다
        lda #$C1
        ; AE06 STA <<-$10,X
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
        ; AE08 LDA <<-$0F,X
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
        ; AE0A CMPA #$0A
        cmp #$0A
        ; AE0C BNE foeE_fire ; 유형 $0E
        bne foeE_fire
        ; AE0E JSR foe_aim_at_target ; 표적의 섹터를 -3 에
        jsr foe_aim_at_target
        ; AE11 JSR eshot_fire
        jsr eshot_fire
        ; AE14 BCC loc_AE19 ; 쏠 수 없음
        bcc loc_AE19
        ; AE16 JSR eshot_take_aim_speed ; 조준 속도에 랭크 배율 적용
        jsr eshot_take_aim_speed
loc_AE19:
        ; AE19 LDU #foeA_fire_level_script ; 섹터 0의 발사 스크립트(수평, 오른쪽)
        ldx #<(foeA_fire_level_script)
        stx z:rU
        ldx #>(foeA_fire_level_script)
        stx z:rU+1
        ; AE1C LDA <<-3,X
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
        ; AE1E ANDA #$7F
        and #$7F
        ; AE20 BEQ loc_AE25 ; 섹터 0?
        beq foeA_fired
        ; AE22 LDU #foeA_fire_other_script ; 나머지 모든 섹터의 스크립트
        ldx #<(foeA_fire_other_script)
        stx z:rU
        ldx #>(foeA_fire_other_script)
        stx z:rU+1
loc_AE25:
        ; AE25 BRA foeA_fired
        bra foeA_fired
foeE_fire:
        ; AE27 JSR eshot_fire ; 이전 방향으로 직선탄
        jsr eshot_fire
        ; AE2A BCC loc_AE32
        bcc loc_AE32
        ; AE2C LDA #$06 ; 6 픽셀 더 낮음
        lda #$06
        ; AE2E ADDA <<-$0A,Y
        tax
        clc
        lda z:rY
        adc #<(-10)
        sta z:rP
        lda z:rY+1
        adc #>(-10)
        sta z:rP+1
        txa
        clc
        adc (rP)
        ; AE30 STA <<-$0A,Y
        tax
        clc
        lda z:rY
        adc #<(-10)
        sta z:rP
        lda z:rY+1
        adc #>(-10)
        sta z:rP+1
        txa
        sta (rP)
loc_AE32:
        ; AE32 JSR foe_face_target ; 이제야 표적 쪽으로 돈다
        jsr foe_face_target
        ; AE35 LDB #$04 ; 4 = 왼쪽
        ldx #$04
        stx z:rB
        ; AE37 LDA <<-3,X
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
        ; AE39 BPL loc_AE3D
        bpl loc_AE3D
        ; AE3B LDB #$80 ; $80 = 오른쪽
        ldx #$80
        stx z:rB
loc_AE3D:
        ; AE3D STB <<-3,X
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; AE3F LDU #foeE_fire_script ; 발사 스크립트
        ldx #<(foeE_fire_script)
        stx z:rU
        ldx #>(foeE_fire_script)
        stx z:rU+1
foeA_fired:
        ; AE42 JSR script_set
        jsr far_s_script_set
        ; AE45 LDA #$60 ; 다음 발까지 96 프레임,
        lda #$60
        ; AE47 LDB <difficulty
        ldx z:difficulty
        stx z:rB
        ; AE49 CMPB #$02
        ldx z:rB
        cpx #$02
        ; AE4B BLS loc_AE4F ; 난이도 3 이상: 48
        bcc loc_AE4F
        beq loc_AE4F
        ; AE4D LDA #$30
        lda #$30
loc_AE4F:
        ; AE4F STA <<5,X
        ldy #5
        sta (rX),y
        ; AE51 INC <<6,X ; 발수를 센다
        ldy #6
        lda (rX),y
        inc a
        sta (rX),y
        ; AE53 INC <<-$0D,X ; 하위 상태 2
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
        ; AE55 RTS
        rts
foeA_after_shot:
        ; AE56 JSR obj_animate
        jsr far_s_obj_animate
        ; AE59 DEC <<5,X
        ldy #5
        lda (rX),y
        dec a
        sta (rX),y
        ; AE5B BNE loc_AE9A
        beq *+5
        jmp loc_AE9A
        ; AE5D LDA #$30 ; 48 프레임 뒤 다음 발
        lda #$30
        ; AE5F STA <<5,X
        ldy #5
        sta (rX),y
        ; AE61 LDU #foeA_open_pic ; 열린 그림, 종류 $0A
        ldx #<(foeA_open_pic)
        stx z:rU
        ldx #>(foeA_open_pic)
        stx z:rU+1
        ; AE64 LDA <<-$0F,X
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
        ; AE66 CMPA #$0A
        cmp #$0A
        ; AE68 BEQ loc_AE6D
        beq loc_AE6D
        ; AE6A LDU #foeE_open_pic ; 유형 $0E
        ldx #<(foeE_open_pic)
        stx z:rU
        ldx #>(foeE_open_pic)
        stx z:rU+1
loc_AE6D:
        ; AE6D JSR script_set
        jsr far_s_script_set
        ; AE70 DEC <<-$0D,X ; 하위 상태 1: 다시 발사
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
        ; AE72 LDA <difficulty ; 연속 발수: 난이도 / 4 + 1
        lda z:difficulty
        ; AE74 LSRA
        lsr a
        ; AE75 LSRA
        lsr a
        ; AE76 INCA
        inc a
        ; AE77 STA <tmp55
        sta z:tmp55
        ; AE79 LDA <<6,X
        ldy #6
        lda (rX),y
        ; AE7B CMPA <tmp55
        cmp z:tmp55
        ; AE7D BCS loc_AE9A ; 아직 다 쏘지 않음
        bcc loc_AE9A
        ; AE7F LDA #$81 ; 더는 맞지 않음
        lda #$81
        ; AE81 STA <<-$10,X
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
        ; AE83 LDU #foeA_close_script ; 닫히는 스크립트, 종류 $0A
        ldx #<(foeA_close_script)
        stx z:rU
        ldx #>(foeA_close_script)
        stx z:rU+1
        ; AE86 LDA <<-$0F,X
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
        ; AE88 CMPA #$0A
        cmp #$0A
        ; AE8A BEQ loc_AE8F
        beq loc_AE8F
        ; AE8C LDU #foeE_close_script ; 유형 $0E
        ldx #<(foeE_close_script)
        stx z:rU
        ldx #>(foeE_close_script)
        stx z:rU+1
loc_AE8F:
        ; AE8F JSR script_set
        jsr far_s_script_set
        ; AE92 LDA #$16 ; 22프레임
        lda #$16
        ; AE94 STA <<5,X
        ldy #5
        sta (rX),y
        ; AE96 INC <<-$0D,X ; 하위 상태 1 + 2 = 3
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
        ; AE98 INC <<-$0D,X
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
loc_AE9A:
        ; AE9A RTS
        rts
foeA_close:
        ; AE9B JSR obj_animate
        jsr far_s_obj_animate
        ; AE9E DEC <<5,X
        ldy #5
        lda (rX),y
        dec a
        sta (rX),y
        ; AEA0 BNE loc_AE9A
        bne loc_AE9A
        ; AEA2 LDA #$40 ; 64 프레임 숨어 있음
        lda #$40
        ; AEA4 STA <<5,X
        ldy #5
        sta (rX),y
        ; AEA6 CLR <<-$0D,X ; 하위 상태 0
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
loc_AEA8:
        ; AEA8 RTS
        rts

; 상태 -2: 보통의 죽음. 기록이 비면 원래 위치에서 다시 쓴다
foeA_dying:
        ; AEA9 JSR foe_dying
        jsr far_s_foe_dying
        ; AEAC LDA <<-$10,X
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
        ; AEAE BNE loc_AEA8 ; 죽는 스크립트가 아직 실행 중
        bne loc_AEA8
        ; AEB0 LDA #$01 ; 내구력 1
        lda #$01
        ; AEB2 STA <$2E,X
        ldy #46
        sta (rX),y
        ; AEB5 LDD <$30,X ; 원래 위치
        ldy #49
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; AEB8 STA <<-$0C,X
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
        ; AEBA STB <<-$0A,X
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
        ; AEBC INC <<7,X ; 복귀를 센다
        ldy #7
        lda (rX),y
        inc a
        sta (rX),y
        ; AEBE LDA <<7,X
        ldy #7
        lda (rX),y
        ; AEC0 LDB <difficulty ; 난이도 / 4 + 1:
        ldx z:difficulty
        stx z:rB
        ; AEC2 LSRB
        lsr z:rB
        ; AEC3 LSRB
        lsr z:rB
        ; AEC4 INCB  ; 이만큼 죽으면 돌아오지 않는다
        inc z:rB
        ; AEC5 STB <tmp55
        ldx z:rB
        stx z:tmp55
        ; AEC7 CMPA <tmp55
        cmp z:tmp55
        ; AEC9 BCC loc_AEA8
        bcs loc_AEA8
        ; AECB LDA <auto_scroll ; auto_scroll 가 켜짐: 아무도 돌아오지 않는다
        lda z:auto_scroll
        ; AECD BNE loc_AEA8
        bne loc_AEA8
        ; AECF LDD #$8100 ; 표시됨, 맞지 않음
        stz z:rB
        lda #$81
        ; AED2 STA <<-$10,X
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
        ; AED4 STB <<-$0E,X
        tax
        clc
        lda z:rX
        adc #<(-14)
        sta z:rP
        lda z:rX+1
        adc #>(-14)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; AED6 JMP foeA_restart ; 상태 0과 같지만 카운터는 지우지 않는다
        jmp foeA_restart
