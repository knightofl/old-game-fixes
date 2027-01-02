; CODE4: 아케이드 코드 97F5 - 98D7 를 옮긴 것(원본: src/main/headbutt.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- scene_appear: 단계 1. 32프레임 뒤 주인공과 obj11을 나란히 보여준다
scene_appear:
        ; 97F5 INC duo_step_time ; 프레임 수 +1
        inc a:duo_step_time
        ; 97F8 LDA duo_step_time ; 단계 안의 프레임 수
        lda a:duo_step_time
        ; 97FB CMPA #$20 ; 32프레임 기다린다
        cmp #$20
        ; 97FD BCS scene_appear_rts
        bcs *+5
        jmp scene_appear_rts
        ; 97FF LDU #anim_player_scene ; 장면용 동작
        ldx #<(anim_player_scene)
        stx z:rU
        ldx #>(anim_player_scene)
        stx z:rU+1
        ; 9802 LDB #$01 ; 아래쪽
        ldx #$01
        stx z:rB
        ; 9804 STB <<-3,X ; 방향을 바꾼다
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
        ; 9806 JSR anim_set
        jsr far_s_anim_set
        ; 9809 CLR duo_step_time ; 다음 단계의 시간을 0부터
        stz a:duo_step_time
        ; 980C INC duo_step ; 다음 단계로
        inc a:duo_step
        ; 980F LDA <<-$0C,X ; obj11은 32픽셀 오른쪽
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
        ; 9811 ADDA #$20
        clc
        adc #$20
        ; 9813 STA obj11_x ; 두 스프라이트의 X
        sta a:obj11_x
        ; 9816 STA obj11_x2
        sta a:obj11_x2
        ; 9819 LDA <<-$0A,X ; 높이는 8픽셀 아래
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
        ; 981B SUBA #$08
        sec
        sbc #$08
        ; 981D STA obj11_y ; 아래 스프라이트의 Y
        sta a:obj11_y
        ; 9820 ADDA #$10 ; 두 번째 스프라이트는 16픽셀 위
        clc
        adc #$10
        ; 9822 STA obj11_y2
        sta a:obj11_y2
        ; 9825 CLR <obj11_joined ; obj11 동행 표시를 끈다
        stz a:obj11_joined
        ; 9827 LDU #obj11_scene_frames ; obj11의 동작
        ldx #<(obj11_scene_frames)
        stx z:rU
        ldx #>(obj11_scene_frames)
        stx z:rU+1
        ; 982A STU obj11_anim
        ldx z:rU
        stx a:obj11_anim+1
        ldx z:rU+1
        stx a:obj11_anim
        ; 982D INC <<-$10,X ; 주인공을 다시 보인다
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
        inc a
        sta (rP)
scene_appear_rts:
        ; 982F RTS
        rts

; ---- scene_wait: 단계 2. 160프레임 동안 제자리에서 움직인다
; $30과의 비교는 양쪽이 같은 곳으로 가므로 아무 효과가 없다.
scene_wait:
        ; 9830 INC duo_step_time ; 프레임 수 +1
        inc a:duo_step_time
        ; 9833 LDA duo_step_time ; 단계 안의 프레임 수
        lda a:duo_step_time
        ; 9836 CMPA #$30 ; 효과 없는 검사
        cmp #$30
        ; 9838 BNE scene_wait_long
        bne scene_wait_long
        ; 983A BRA scene_wait_anim
        bra scene_wait_anim
scene_wait_long:
        ; 983C CMPA #$A0 ; 160프레임
        cmp #$A0
        ; 983E BCS scene_wait_anim
        bcc scene_wait_anim
        ; 9840 LDU #anim_player_scene ; 다음은 왼쪽으로 걷는 동작
        ldx #<(anim_player_scene)
        stx z:rU
        ldx #>(anim_player_scene)
        stx z:rU+1
        ; 9843 LDB #$02 ; 방향 2 = 왼쪽
        ldx #$02
        stx z:rB
        ; 9845 STB <<-3,X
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
        ; 9847 JSR anim_set ; 동작을 바꾼다
        jsr far_s_anim_set
        ; 984A CLR duo_step_time
        stz a:duo_step_time
        ; 984D INC duo_step ; 다음 단계
        inc a:duo_step
scene_wait_anim:
        ; 9850 JSR anim_step
        jsr far_s_anim_step
        ; 9853 RTS
        rts

; ---- scene_walk_left: 단계 3, 5. 48프레임 동안 한 프레임에 1픽셀씩 왼쪽으로 걷는다
scene_walk_left:
        ; 9854 INC duo_step_time ; 프레임 수 +1
        inc a:duo_step_time
        ; 9857 LDA duo_step_time ; 단계 안의 프레임 수
        lda a:duo_step_time
        ; 985A CMPA #$30 ; 48프레임
        cmp #$30
        ; 985C BCS scene_left_step
        bcc scene_left_step
        ; 985E LDU #anim_player_scene ; 다음은 오른쪽으로 걷는 동작
        ldx #<(anim_player_scene)
        stx z:rU
        ldx #>(anim_player_scene)
        stx z:rU+1
        ; 9861 CLRB  ; 방향 0 = 오른쪽
        stz z:rB
        ; 9862 STB <<-3,X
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
        ; 9864 JSR anim_set ; 동작을 바꾼다
        jsr far_s_anim_set
        ; 9867 CLR duo_step_time
        stz a:duo_step_time
        ; 986A INC duo_step ; 다음 단계
        inc a:duo_step
        ; 986D BRA scene_left_rts
        bra scene_left_rts
scene_left_step:
        ; 986F DEC <<-$0C,X ; 두 스프라이트를 1픽셀 왼쪽으로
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
        dec a
        sta (rP)
        ; 9871 DEC <$1C,X
        ldy #28
        lda (rX),y
        dec a
        sta (rX),y
        ; 9874 JSR anim_step ; 걷는 그림을 진행
        jsr far_s_anim_step
scene_left_rts:
        ; 9877 RTS
        rts

; ---- scene_walk_right: 단계 4. 96프레임 동안 오른쪽으로 걷는다
scene_walk_right:
        ; 9878 INC duo_step_time ; 프레임 수 +1
        inc a:duo_step_time
        ; 987B LDA duo_step_time ; 단계 안의 프레임 수
        lda a:duo_step_time
        ; 987E CMPA #$60 ; 96프레임
        cmp #$60
        ; 9880 BCS scene_right_step
        bcc scene_right_step
        ; 9882 LDU #anim_player_scene ; 다음은 다시 왼쪽
        ldx #<(anim_player_scene)
        stx z:rU
        ldx #>(anim_player_scene)
        stx z:rU+1
        ; 9885 LDB #$02 ; 방향 2 = 왼쪽
        ldx #$02
        stx z:rB
        ; 9887 STB <<-3,X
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
        ; 9889 JSR anim_set ; 동작을 바꾼다
        jsr far_s_anim_set
        ; 988C CLR duo_step_time
        stz a:duo_step_time
        ; 988F INC duo_step ; 다음 단계
        inc a:duo_step
        ; 9892 BRA scene_right_rts
        bra scene_right_rts
scene_right_step:
        ; 9894 INC <<-$0C,X ; 두 스프라이트를 1픽셀 오른쪽으로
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
        inc a
        sta (rP)
        ; 9896 INC <$1C,X
        ldy #28
        lda (rX),y
        inc a
        sta (rX),y
        ; 9899 JSR anim_step ; 걷는 그림을 진행
        jsr far_s_anim_step
scene_right_rts:
        ; 989C RTS
        rts

; ---- scene_end: 단계 6. 보통 상태로 돌아간다. obj11이 주인공 곁에 붙는다
scene_end:
        ; 989D LDU #anim_player ; 걷는 동작, 아래쪽
        ldx #<(anim_player)
        stx z:rU
        ldx #>(anim_player)
        stx z:rU+1
        ; 98A0 LDB #$01
        ldx #$01
        stx z:rB
        ; 98A2 STB <<-3,X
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
        ; 98A4 JSR anim_set ; 동작을 바꾼다
        jsr far_s_anim_set
        ; 98A7 CLR duo_step_time ; 장면 변수를 비운다
        stz a:duo_step_time
        ; 98AA CLR duo_step
        stz a:duo_step
        ; 98AD INC <obj11_joined ; obj11 동행 표시 (다음 방 준비 $7A9F가 본다)
        inc a:obj11_joined
        ; 98AF LDU #obj11_ix ; U = obj11
        ldx #<(obj11_ix)
        stx z:rU
        ldx #>(obj11_ix)
        stx z:rU+1
        ; 98B2 LDA <<-$0C,X ; obj11은 주인공보다 8픽셀 오른쪽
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
        ; 98B4 ADDA #$08
        clc
        adc #$08
        ; 98B6 STA <<-$0C,U ; 새 위치
        tax
        clc
        lda z:rU
        adc #<(-12)
        sta z:rP
        lda z:rU+1
        adc #>(-12)
        sta z:rP+1
        txa
        sta (rP)
        ; 98B8 STA <$1C,U ; 두 번째 스프라이트도
        ldy #28
        sta (rU),y
        ; 98BB LDA <<-$0A,X ; 2픽셀 위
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
        ; 98BD ADDA #$02
        clc
        adc #$02
        ; 98BF STA <<-$0A,U ; 새 높이
        tax
        clc
        lda z:rU
        adc #<(-10)
        sta z:rP
        lda z:rU+1
        adc #>(-10)
        sta z:rP+1
        txa
        sta (rP)
        ; 98C1 ADDA #$10 ; 두 번째 스프라이트는 16픽셀 위
        clc
        adc #$10
        ; 98C3 STA <$1E,U
        ldy #30
        sta (rU),y
        ; 98C6 CLR obj1_frozen ; 두 상대를 다시 움직이게 한다
        stz a:obj1_frozen
        ; 98C9 CLR obj13_frozen
        stz a:obj13_frozen
        ; 98CC CLR obj3_on ; ? obj3을 없앤다
        stz a:obj3_on
        ; 98CF LDA <secret_flags ; 장면을 끝냈다고 표시
        lda a:secret_flags
        ; 98D1 ORA #$40
        ora #$40
        ; 98D3 STA <secret_flags
        sta a:secret_flags
        ; 98D5 CLR <<-$0F,X ; 주인공 상태를 보통으로
        tax
        clc
        lda z:rX
        adc #<(-15)
        sta z:rP
        lda z:rX+1
        adc #>(-15)
        sta z:rP+1
        txa
        cla
        sta (rP)
        ; 98D7 RTS
        rts
