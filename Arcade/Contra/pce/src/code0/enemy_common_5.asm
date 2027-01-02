; CODE0: 아케이드 코드 CFC9 - D587 를 옮긴 것(원본: src/main/enemy_common.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 적이 x -$50..$F0 / y -$60..$F0 (9비트 값) 밖에 있으면 해제한다. 적 처리기의 보통 마무리.
enemy_free_if_outside:
        ; CFC9 STA <saved_a
        sta z:saved_a
        ; CFCB LDA #$0B
        lda #$0B
        ; CFCD STA IO_BANKSWITCH
        jsr setbank
        ; CFD0 LDA <saved_a
        lda z:saved_a
        ; CFD2 JMP en_free_if_outside ; 코드는 뱅크 B에 있다
        jmp en_free_if_outside

; 적 X의 슬롯을 모두 해제한다.
enemy_free:
        ; CFD5 STA <saved_a
        sta z:saved_a
        ; CFD7 LDA #$0B
        lda #$0B
        ; CFD9 STA IO_BANKSWITCH
        jsr setbank
        ; CFDC LDA <saved_a
        lda z:saved_a
        ; CFDE JMP en_free ; 코드는 뱅크 B에 있다
        jmp en_free

; 상태 1: 닫힘, 화면 안쪽으로 충분히 들어올 때까지 기다린다.
weapon_box_closed:
        ; D526 JSR in_window_middle ; 창 안인가?
        jsr in_window_middle
        ; D529 BCC loc_D533 ; 아니오
        bcc enemy_free_if_outside
        ; D52B LDU #weapon_box_colors ; 방패가 붉은 독수리가 있는 파랑에서 초록과 어두운 빨강으로 바뀐다
        ldx #<(weapon_box_colors)
        stx z:rU
        ldx #>(weapon_box_colors)
        stx z:rU+1
        ; D52E JSR enemy_color_start
        jsr enemy_color_start
        ; D531 INC <<-$0E,X ; 상태 2: 열기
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
        inc a
        sta (rP)
        sax
loc_D533:
        ; D533 JMP enemy_free_if_outside
        bra enemy_free_if_outside

; 상태 2: 열리는 애니메이션.
weapon_box_opening:
        ; D536 JSR enemy_color_step
        jsr enemy_color_step
        ; D539 JSR enemy_anim_step
        jsr enemy_anim_step
        ; D53C LDA <script_event
        lda z:script_event
        ; D53E BEQ loc_D555 ; 이벤트 없음
        beq enemy_free_if_outside
        ; D540 BMI loc_D549 ; b7: 열림
        bmi loc_D549
        ; D542 LDA #$01 ; 이벤트 1: 이제부터 한 번 맞으면 충분하다
        lda #$01
        ; D544 STA <$1A,X
        ldy #26
        sta (rX),y
        ; D547 BRA loc_D555
        bra enemy_free_if_outside
loc_D549:
        ; D549 LDA #$40 ; 64 프레임 동안 열림
        lda #$40
        ; D54B STA <$15,X
        ldy #21
        sta (rX),y
        ; D54E LDB #$2F
        ldx #$2F
        stx z:rB
        ; D550 JSR sound_request
        jsr far_s_sound_request
        ; D553 INC <<-$0E,X ; 상태 3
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
        inc a
        sta (rP)
        sax
loc_D555:
        ; D555 JMP enemy_free_if_outside
        bra enemy_free_if_outside

; 상태 3: 열림. 64 프레임 뒤나 화면 가장자리 근처에서 닫힌다.
weapon_box_open:
        ; D558 JSR in_window_middle
        jsr in_window_middle
        ; D55B BCC loc_D565 ; 창을 벗어남: 닫는다
        bcc loc_D565
        ; D55D JSR enemy_color_step
        jsr enemy_color_step
        ; D560 DEC <$15,X ; 시간이 다 됐나?
        ldy #21
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; D563 BNE loc_D56D
        beq *+5
        jmp enemy_free_if_outside
loc_D565:
        ; D565 LDU #weapon_box_closing_anims ; 닫히는 애니메이션
        ldx #<(weapon_box_closing_anims)
        stx z:rU
        ldx #>(weapon_box_closing_anims)
        stx z:rU+1
        ; D568 JSR enemy_anim_start
        jsr enemy_anim_start
        ; D56B INC <<-$0E,X ; 상태 4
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
        inc a
        sta (rP)
        sax
loc_D56D:
        ; D56D JMP enemy_free_if_outside
        jmp enemy_free_if_outside

; 상태 4: 닫히는 애니메이션, 그다음 다시 상태 1.
weapon_box_closing:
        ; D570 JSR enemy_color_step
        jsr enemy_color_step
        ; D573 JSR enemy_anim_step
        jsr enemy_anim_step
        ; D576 LDA <script_event
        lda z:script_event
        ; D578 BEQ loc_D587 ; 이벤트 없음
        bne *+5
        jmp enemy_free_if_outside
        ; D57A BMI loc_D583 ; b7: 닫힘
        bmi loc_D583
        ; D57C LDA #$FF ; 이벤트 1: 다시 장갑 있음
        lda #$FF
        ; D57E STA <$1A,X
        ldy #26
        sta (rX),y
        ; D581 BRA loc_D587
        jmp enemy_free_if_outside
loc_D583:
        ; D583 LDA #$01 ; 상태 1 로 복귀
        lda #$01
        ; D585 STA <<-$0E,X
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
loc_D587:
        ; D587 JMP enemy_free_if_outside
        jmp enemy_free_if_outside
