; CODE3: 아케이드 코드 A824 - A933 를 옮긴 것(원본: src/main/foot_enemies.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

foe3_recoil:
        ; A824 JSR obj_animate
        jsr far_s_obj_animate
        ; A827 DEC <<5,X
        ldy #5
        lda (rX),y
        dec a
        sta (rX),y
        ; A829 BNE loc_A844
        bne loc_A844
        ; A82B LDU #foe_stand_pic ; 서 있는 그림
        ldx #<(foe_stand_pic)
        stx z:rU
        ldx #>(foe_stand_pic)
        stx z:rU+1
        ; A82E JSR script_set
        jsr far_s_script_set
        ; A831 LDA #$10 ; 16 프레임 뒤 다음 발
        lda #$10
        ; A833 STA <<5,X
        ldy #5
        sta (rX),y
        ; A835 INC <<6,X ; 발수를 센다
        ldy #6
        lda (rX),y
        inc a
        sta (rX),y
        ; A837 LDA <<6,X
        ldy #6
        lda (rX),y
        ; A839 CMPA #$06 ; 6발 뒤
        cmp #$06
        ; A83B BCS loc_A842
        bcc loc_A842
        ; A83D LDD #$4000 ; 64 프레임 쉼, 발수 = 0
        stz z:rB
        lda #$40
        ; A840 STD <<5,X
        ldy #5
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
loc_A842:
        ; A842 DEC <<-$0E,X ; 상태 1 로 복귀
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
loc_A844:
        ; A844 RTS
        rts

; 종류 4: 헤엄쳐 와서 물 밖으로 뛰어올라 착지한 뒤 옆의 플레이어를 거듭 공격한다. 관찰: 잠수병, 스테이지 0, 난이도 4와 6에서만
foe4_leaper:
        ; A845 LDU #foe4_states
        ldx #<(foe4_states)
        stx z:rU
        ldx #>(foe4_states)
        stx z:rU+1
        ; A848 LSLB
        asl z:rB
        ; A849 JSR [B,U] ; 상태 핸들러
        ldx z:rB
        inx
        inx
        inx
        inx
        jsr JT_A849
        ; A84B LDA <<-8,X ; 스프라이트 코드 $AC = 타격 그림
        tax
        clc
        lda z:rX
        adc #<(-8)
        sta z:rP
        lda z:rX+1
        adc #>(-8)
        sta z:rP+1
        txa
        lda (rP)
        ; A84D CMPA #$AC
        cmp #$AC
        ; A84F BNE loc_A844 ; 다른 그림은 모두 무해
        bne loc_A844
        ; A851 LDU #p1_rec
        ldx #<(p1_rec)
        stx z:rU
        ldx #>(p1_rec)
        stx z:rU+1
        ; A854 BSR foe4_hit_player ; 플레이어 1, 다음 플레이어 2
        jsr foe4_hit_player
        ; A856 LDU #p2_rec
        ldx #<(p2_rec)
        stx z:rU
        ldx #>(p2_rec)
        stx z:rU+1

; 플레이어의 피격점(+$2A, +$2B)이 타격점의 12 픽셀 이내면 플레이어 U를 죽인다
; 버그: 다른 모든 명중 검사와 달리 플레이어의 배리어(+5 b7)를 검사하지 않는다. 타격이 보호 중인 플레이어도 죽인다(강제로 확인)
foe4_hit_player:
        ; A859 LDA <<-$10,U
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
        ; A85B CMPA #$C0
        cmp #$C0
        ; A85D BCS loc_A844 ; 플레이어가 맞을 수 없는 상태
        bcc loc_A844
        ; A85F LDA <<-$0C,X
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
        ; A861 ADDA #$0A ; 타격점: x + 10, y - 12
        clc
        adc #$0A
        ; A863 LDB <<-$0A,X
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
        ; A865 SUBB #$0C
        tax
        lda z:rB
        sec
        sbc #$0C
        sta z:rB
        sax
        ; A867 SUBA <$2A,U ; x 거리
        sec
        ldy #42
        sbc (rU),y
        ; A86A ADDA #$0C
        clc
        adc #$0C
        ; A86C CMPA #$19 ; 좌우 12 픽셀
        cmp #$19
        ; A86E BHI loc_A844
        beq L355_
        bcc *+5
        jmp loc_A844
L355_:
        ; A870 SUBB <$2B,U ; y 거리
        lda z:rB
        sec
        ldy #43
        sbc (rU),y
        sta z:rB
        ; A873 ADDB #$0C
        lda z:rB
        clc
        adc #$0C
        sta z:rB
        ; A875 CMPB #$19 ; 상하 12 픽셀
        ldx z:rB
        cpx #$19
        ; A877 BHI loc_A844
        beq L356_
        bcc *+5
        jmp loc_A844
L356_:
        ; A879 LDA <<-$10,U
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
        ; A87B ANDA #$BF ; 플레이어는 더 맞을 수 없다
        and #$BF
        ; A87D STA <<-$10,U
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
        ; A87F LDD #$FF00 ; 플레이어 상태 -1, 단계 0: 죽음
        stz z:rB
        lda #$FF
        ; A882 STA <<-$0F,U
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
        ; A884 STB <<-$0E,U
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
        ; A886 RTS
        rts
foe4_start:
        ; A897 LDA #$30 ; 48 프레임 동안 이동
        lda #$30
        ; A899 STA <<5,X
        ldy #5
        sta (rX),y
        ; A89B LDD #$0100 ; 오른쪽으로 프레임당 1픽셀
        stz z:rB
        lda #$01
        ; A89E STD <<-2,X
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
        ; A8A0 LDD #$0000
        stz z:rB
        lda #$00
        ; A8A3 STD ,X ; y 속도 0
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        ; A8A5 LDU #foe7_closed_script
        ldx #<(foe7_closed_script)
        stx z:rU
        ldx #>(foe7_closed_script)
        stx z:rU+1
        ; A8A8 JSR script_set
        jsr far_s_script_set
        ; A8AB INC <<-$0E,X ; 상태 1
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
loc_A8AD:
        ; A8AD RTS
        rts
foe4_move_in:
        ; A8AE JSR obj_animate
        jsr far_s_obj_animate
        ; A8B1 JSR obj_move
        jsr far_s_obj_move
        ; A8B4 DEC <<5,X ; 이동 끝
        ldy #5
        lda (rX),y
        dec a
        sta (rX),y
        ; A8B6 BNE loc_A8AD
        bne loc_A8AD
        ; A8B8 LDA #$C1 ; 이제부터 맞을 수 있다
        lda #$C1
        ; A8BA JSR foe_set_status
        jsr far_s_foe_set_status
        ; A8BD INC <<-$0E,X ; 상태 2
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
        ; A8BF LDU #foe4_before_jump_script ; 점프 전 스크립트, 코드 $9C 로 끝난다
        ldx #<(foe4_before_jump_script)
        stx z:rU
        ldx #>(foe4_before_jump_script)
        stx z:rU+1
        ; A8C2 JSR script_set
        jsr far_s_script_set
        ; A8C5 LDB #$06 ; 소리
        ldx #$06
        stx z:rB
        ; A8C7 JMP sound_request
        jmp far_s_sound_request
foe4_before_jump:
        ; A8CA JSR obj_animate
        jsr far_s_obj_animate
        ; A8CD LDA <<-8,X
        tax
        clc
        lda z:rX
        adc #<(-8)
        sta z:rP
        lda z:rX+1
        adc #>(-8)
        sta z:rP+1
        txa
        lda (rP)
        ; A8CF CMPA #$9C ; 스크립트의 마지막 그림에 이르렀나?
        cmp #$9C
        ; A8D1 BNE loc_A8E1
        bne loc_A8E1
        ; A8D3 LDD #$FAC0 ; 점프, 프레임당 -5.25 픽셀
        ldx #$C0
        stx z:rB
        lda #$FA
        ; A8D6 STD ,X
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        ; A8D8 LDD #$0000
        stz z:rB
        lda #$00
        ; A8DB STD <<-2,X ; 수직으로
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
        tax
        lda z:rB
        ldy #1
        sta (rP),y
        sax
        ; A8DD STA <<-$0D,X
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
        ; A8DF INC <<-$0E,X ; 상태 3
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
loc_A8E1:
        ; A8E1 RTS
        rts
foe4_jump:
        ; A8E2 JSR foe_fall
        jsr far_s_foe_fall
        ; A8E5 BCC loc_A8E1 ; 올라가는 중
        bcc loc_A8E1
        ; A8E7 LDA <<-$0C,X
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
        ; A8E9 LDB <<-$0A,X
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
        ; A8EB JSR map_type_at ; 그 위치의 맵 코드
        jsr far_s_map_type_at
        ; A8EE CMPA #$01 ; 1과 6 = 바닥
        cmp #$01
        ; A8F0 BEQ loc_A8F6
        beq loc_A8F6
        ; A8F2 CMPA #$06
        cmp #$06
        ; A8F4 BNE loc_A8E1
        bne loc_A8E1
loc_A8F6:
        ; A8F6 INC <<-$0E,X ; 상태 4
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
        ; A8F8 LDA #$10 ; 16 프레임 동안
        lda #$10
        ; A8FA STA <<5,X
        ldy #5
        sta (rX),y
        ; A8FC LDU #foe4_landing_pic ; 착지 그림
        ldx #<(foe4_landing_pic)
        stx z:rU
        ldx #>(foe4_landing_pic)
        stx z:rU+1
        ; A8FF JMP script_set
        jmp far_s_script_set
foe4_wait:
        ; A902 DEC <<5,X
        ldy #5
        lda (rX),y
        dec a
        sta (rX),y
        ; A904 BNE loc_A8E1
        bne loc_A8E1
        ; A906 LDA #$10 ; 타격 16 프레임
        lda #$10
        ; A908 STA <<5,X
        ldy #5
        sta (rX),y
        ; A90A INC <<-$0E,X ; 상태 5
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
        ; A90C CLR <<-$0D,X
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
        ; A90E LDU #foe4_strike_script ; 타격 스크립트(코드 $AC 포함)
        ldx #<(foe4_strike_script)
        stx z:rU
        ldx #>(foe4_strike_script)
        stx z:rU+1
        ; A911 JMP script_set
        jmp far_s_script_set
foe4_strike:
        ; A914 LDA <<-$0D,X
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
        ; A916 BNE loc_A926 ; 하위 상태 1: 쉼
        bne loc_A926
        ; A918 JSR obj_animate
        jsr far_s_obj_animate
        ; A91B DEC <<5,X
        ldy #5
        lda (rX),y
        dec a
        sta (rX),y
        ; A91D BNE loc_A8E1 ; 타격이 이어짐
        beq *+5
        jmp loc_A8E1
        ; A91F LDA #$30 ; 그 뒤 48 프레임 쉼
        lda #$30
        ; A921 STA <<5,X
        ldy #5
        sta (rX),y
        ; A923 INC <<-$0D,X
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
loc_A925:
        ; A925 RTS
        rts
loc_A926:
        ; A926 DEC <<5,X
        ldy #5
        lda (rX),y
        dec a
        sta (rX),y
        ; A928 BNE loc_A925 ; 쉼이 이어짐
        bne loc_A925
        ; A92A LDA #$10 ; 다음 타격, 16 프레임
        lda #$10
        ; A92C STA <<5,X
        ldy #5
        sta (rX),y
        ; A92E CLR <<-$0D,X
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
        ; A930 LDU #foe4_strike_script ; 스크립트를 다시 시작
        ldx #<(foe4_strike_script)
        stx z:rU
        ldx #>(foe4_strike_script)
        stx z:rU+1
        ; A933 JMP script_set
        jmp far_s_script_set
