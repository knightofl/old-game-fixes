; CODE5: 아케이드 코드 EB4B - ECEB 를 옮긴 것(원본: src/main/enemy_types_4.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 유형 3A, 상태 7: 검정으로 페이드한 뒤 스테이지를 끝내고 엔딩을 시작한다.
boss_3a_fade:
        ; EB4B STA <saved_a
        sta z:saved_a
        ; EB4D LDA #$0B ; 페이드 루틴의 뱅크
        lda #$0B
        ; EB4F STA IO_BANKSWITCH
        jsr setbank
        ; EB52 LDA <saved_a
        lda z:saved_a
        ; EB54 JSR fade_step ; 프레임당 색 8개, 각 성분 - 1
        jsr fade_step
        ; EB57 LDA <script_event
        lda z:script_event
        ; EB59 BEQ loc_EB65 ; 0 = 아직 모든 색이 검정은 아니다
        beq loc_EB65
        ; EB5B LDA #$01
        lda #$01
        ; EB5D STA ending_step ; 엔딩 단계 1 (표 F344)
        sta a:ending_step
        ; EB60 INC <stage_clear ; 스테이지 끝
        inc z:stage_clear
        ; EB62 JMP enemy_free ; 기록을 비운다
        jmp far_s_enemy_free
loc_EB65:
        ; EB65 RTS
        rts

; 유형 38, 상태 1: 날아오르고 떨어진다. 지면에 닿으면 달리기 시작한다.
creature_38_fall:
        ; ECC1 LDA ,X
        lda (rX)
        ; ECC3 BMI creature_fly ; 아직 올라가는 중: 지면 검사 없음
        bpl *+5
        jmp creature_fly
        ; ECC5 LDA <<-$0C,X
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
        ; ECC7 LDB <<-$0A,X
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
        ; ECC9 ADDA #$10 ; 발밑의 점
        clc
        adc #$10
        ; ECCB ADDB #$20
        tax
        lda z:rB
        clc
        adc #$20
        sta z:rB
        sax

; 입력: A, B = 검사할 점. 유형 38 과 39 의 공통 부분: 공중이면 계속 날고, 지면이면 달린다.
creature_land_test:
        ; ECCD JSR map_type_at
        jsr far_s_map_type_at
        ; ECD0 TSTA  ; 배경 코드 0 = 공기
        tax
        ; ECD1 BEQ creature_fly
        beq creature_fly
        ; ECD3 CMPA #$03 ; 코드 3도 공기로 친다
        cmp #$03
        ; ECD5 BEQ creature_fly
        beq creature_fly
        ; ECD7 INC <<-$0E,X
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
        ; ECD9 LDD #$0180 ; 왼쪽으로 프레임당 1.5 픽셀
        ldx #$80
        stx z:rB
        lda #$01
        ; ECDC STD <<-2,X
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
        ; ECDE CLR ,X ; y 속도 0
        tax
        cla
        sta (rX)
        sax
        ; ECE0 CLR <<1,X
        ldy #1
        tax
        cla
        sta (rX),y
        sax
        ; ECE2 JMP creature_move
        jmp creature_move

; 애니메이션하고, y로 가속하고, 움직인다.
creature_fly:
        ; ECE5 JSR enemy_anim_step
        jsr far_s_enemy_anim_step
        ; ECE8 JSR enemy_accel_y_move
        jsr far_s_enemy_accel_y_move
        ; ECEB JMP enemy_free_if_outside
        jmp far_s_enemy_free_if_outside
