; CODE3: 아케이드 코드 b0:6D1D - b0:6EE7 를 옮긴 것(원본: src/main/start_and_lives.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 게임 밖에서의 시작 버튼: 누를 때마다 크레디트 하나(무료 플레이면 없음). join_request 와 pN_joined 를 설정; 누가 참가했으면 두 점수를
; 명령으로 지우고 main_mode 를 하나 올리며(1에서 2로) 모든 단계를 0으로 한다. $86E3 은 게임이 끝날 때 이것을 다시 호출하고 main_mode 를 직접 설정한다
start_buttons:
        ; b0:6D1D LDB <credits ; 크레디트도 무료 플레이도 없음: 할 일 없음
        ldx a:credits
        stx z:rB
        ; b0:6D1F ORB <free_play
        lda z:rB
        ora z:free_play
        sta z:rB
        ; b0:6D21 LBEQ b0_loc_6D8F
        bne *+5
        jmp b0_loc_6D8F
        ; b0:6D25 CLR <tmp55 ; 이번 호출에서 아직 참가자 없음
        stz z:tmp55
        clc
        ; b0:6D27 LDB <credits ; 같은 검사를 한 번 더
        ldx a:credits
        stx z:rB
        ; b0:6D29 ORB <free_play
        lda z:rB
        ora z:free_play
        sta z:rB
        ; b0:6D2B LBEQ b0_loc_6D8F
        bne *+5
        jmp b0_loc_6D8F
        ; b0:6D2F LDA <sys_input
        lda z:sys_input
        ; b0:6D31 BITA #$08 ; 시작 1이 지금 눌림
        bit #$08
        ; b0:6D33 BEQ b0_loc_6D51
        beq b0_loc_6D51
        ; b0:6D35 LDA <sys_input_prev
        lda z:sys_input_prev
        ; b0:6D37 BITA #$08 ; 그리고 지난 프레임에는 안 눌림
        bit #$08
        ; b0:6D39 BNE b0_loc_6D51
        bne b0_loc_6D51
        ; b0:6D3B TST <free_play ; 무료 플레이는 비용 없음
        ldx z:free_play
        ; b0:6D3D BNE b0_loc_6D45
        bne b0_loc_6D45
        ; b0:6D3F TST <credits
        ldx a:credits
        ; b0:6D41 BEQ b0_loc_6D8F ; 남은 크레디트 없음
        beq b0_loc_6D8F
        ; b0:6D43 DEC <credits ; 지불
        dec a:credits
b0_loc_6D45:
        ; b0:6D45 INC <p1_joined ; 플레이어 1이 게임에 들어옴
        inc z:p1_joined
        ; b0:6D47 CLR <p1_lives ; 목숨은 나중에 준다, player_setup 참조
        stz z:p1_lives
        clc
        ; b0:6D49 LDA <join_request
        lda a:join_request
        ; b0:6D4B ORA #$01 ; b0 = 플레이어 1
        ora #$01
        ; b0:6D4D STA <join_request
        sta a:join_request
        ; b0:6D4F STA <tmp55 ; 누군가 참가했다
        sta z:tmp55
b0_loc_6D51:
        ; b0:6D51 LDA <sys_input
        lda z:sys_input
        ; b0:6D53 BITA #$10 ; 시작 2이 지금 눌림
        bit #$10
        ; b0:6D55 BEQ b0_loc_6D73
        beq b0_loc_6D73
        ; b0:6D57 LDA <sys_input_prev
        lda z:sys_input_prev
        ; b0:6D59 BITA #$10 ; 그리고 지난 프레임에는 안 눌림
        bit #$10
        ; b0:6D5B BNE b0_loc_6D73
        bne b0_loc_6D73
        ; b0:6D5D TST <free_play ; 무료 플레이
        ldx z:free_play
        ; b0:6D5F BNE b0_loc_6D67
        bne b0_loc_6D67
        ; b0:6D61 TST <credits
        ldx a:credits
        ; b0:6D63 BEQ b0_loc_6D73 ; 마지막 크레디트를 플레이어 1이 썼을 수 있다
        beq b0_loc_6D73
        ; b0:6D65 DEC <credits ; 지불
        dec a:credits
b0_loc_6D67:
        ; b0:6D67 INC <p2_joined ; 플레이어 2이 게임에 들어옴
        inc z:p2_joined
        ; b0:6D69 CLR <p2_lives
        stz z:p2_lives
        clc
        ; b0:6D6B LDA <join_request
        lda a:join_request
        ; b0:6D6D ORA #$02 ; b1 = 플레이어 2
        ora #$02
        ; b0:6D6F STA <join_request
        sta a:join_request
        ; b0:6D71 STA <tmp55
        sta z:tmp55
b0_loc_6D73:
        ; b0:6D73 LDA <tmp55
        lda z:tmp55
        ; b0:6D75 BEQ b0_loc_6D8F ; 아무도 시작을 누르지 않음
        beq b0_loc_6D8F
        ; b0:6D77 LDA #$01
        lda #$01
        ; b0:6D79 STA <game_running ; 더는 어트랙트 모드가 아님
        sta a:game_running
        ; b0:6D7B LDD #$0501 ; 명령 5: 플레이어 1의 점수를 지운다
        ldx #$01
        stx z:rB
        lda #$05
        ; b0:6D7E JSR cmd_add_b0
        jsr far_s_cmd_add_b0
        ; b0:6D81 INCB  ; 플레이어 2의 점수도
        inc z:rB
        ; b0:6D82 JSR cmd_add_b0
        jsr far_s_cmd_add_b0
        ; b0:6D85 CLR <attract_step ; 모든 단계를 처음부터
        stz a:attract_step
        ; b0:6D87 CLR <game_step
        stz a:game_step
        ; b0:6D89 CLR <sub_step
        stz a:sub_step
        ; b0:6D8B CLR <sub_step2
        stz a:sub_step2
        clc
        ; b0:6D8D INC <main_mode ; 어트랙트 모드에서 게임 모드로
        inc a:main_mode
b0_loc_6D8F:
        ; b0:6D8F LDA <credits
        lda a:credits
        ; b0:6D91 STA <credits_shown ; 새로 보일 것 없음
        sta a:credits_shown
        ; b0:6D93 RTS
        rts

; 활성 플레이어의 남은 목숨을 그린다
lives_draw_active:
        ; b0:6E5A LDA <players_active
        lda a:players_active
        ; b0:6E5C BITA #$01 ; 플레이어 1
        bit #$01
        ; b0:6E5E BEQ b0_loc_6E67
        beq b0_loc_6E67
        ; b0:6E60 LDX #K1_TILE_B+$304 ; 줄 4, 열 24: P 뒤
        ldx #$04
        stx z:rX
        ldx #$2F
        stx z:rX+1
        ; b0:6E63 LDB <p1_lives
        ldx z:p1_lives
        stx z:rB
        ; b0:6E65 BSR lives_draw_one
        jsr lives_draw_one
b0_loc_6E67:
        ; b0:6E67 LDA <players_active
        lda a:players_active
        ; b0:6E69 BITA #$02 ; 플레이어 2
        bit #$02
        ; b0:6E6B BEQ b0_loc_6E74
        beq b0_loc_6E74
        ; b0:6E6D LDX #K1_TILE_B+$A4 ; 줄 4, 열 5
        ldx #$A4
        stx z:rX
        ldx #$2C
        stx z:rX+1
        ; b0:6E70 LDB <p2_lives
        ldx z:p2_lives
        stx z:rB
        ; b0:6E72 BSR lives_draw_one
        jsr lives_draw_one
b0_loc_6E74:
        ; b0:6E74 RTS
        rts

; B - 1(BCD, 플레이 중인 목숨은 세지 않는다)을 두 자리로 그린다. 입력: X = 일의 자리의 화면 주소, B = 목숨
lives_draw_one:
        ; b0:6E75 DECB  ; 이진 감소
        dec z:rB
        ; b0:6E76 TFR B,A
        lda z:rB
        ; b0:6E78 ANDA #$0F
        and #$0F
        ; b0:6E7A CMPA #$09 ; BCD 빌림: 낮은 자리가 $F 가 되었다
        cmp #$09
        ; b0:6E7C BLS b0_loc_6E82
        bcc b0_loc_6E82
        beq b0_loc_6E82
        ; b0:6E7E ANDB #$F0
        lda z:rB
        and #$F0
        sta z:rB
        ; b0:6E80 ORB #$09 ; 9로 만든다
        lda z:rB
        ora #$09
        sta z:rB
b0_loc_6E82:
        ; b0:6E82 TFR B,A
        lda z:rB
        ; b0:6E84 ANDB #$0F ; 일의 자리
        tax
        lda z:rB
        and #$0F
        sta z:rB
        sax
        ; b0:6E86 STB ,X
        ldx #$00
        ldy #$00
        jsr vpokeBX
        ; b0:6E88 CLRB  ; 색 0
        stz z:rB
        ; b0:6E89 STB >-$400,X
        ldx #$00
        ldy #$FC
        jsr vpokeBX
        ; b0:6E8D LSRA  ; 십의 자리
        lsr a
        ; b0:6E8E LSRA
        lsr a
        ; b0:6E8F LSRA
        lsr a
        ; b0:6E90 LSRA
        lsr a
        ; b0:6E91 STA <$20,X ; 한 열 왼쪽
        ldx #$20
        ldy #$00
        jsr vpokeX
        ; b0:6E94 CLRA
        cla
        clc
        ; b0:6E95 STA >-$3E0,X
        ldx #$20
        ldy #$FC
        jsr vpokeX
        ; b0:6E99 LDA #$10 ; 일의 자리 오른쪽에 빈칸 두 개
        lda #$10
        ; b0:6E9B STA <-$20,X
        ldx #$E0
        ldy #$FF
        jsr vpokeX
        ; b0:6E9E STA <-$40,X
        ldx #$C0
        ldy #$FF
        jsr vpokeX
        ; b0:6EA1 RTS
        rts

; 크레디트 하나분의 목숨을 주고 모든 활성 플레이어의 목숨을 그린다. 입력: X = p1_score_rec 또는 p2_score_rec. X는 보존
lives_add_and_draw:
        ; b0:6EBD BSR lives_add ; 새 수도 그린다
        jsr lives_add
        ; b0:6EBF PSHS X
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ; b0:6EC1 JSR lives_draw_active ; 모든 활성 플레이어
        jsr lives_draw_active
        ; b0:6EC4 PULS X
        plx
        stx z:rX+1
        plx
        stx z:rX
        ; b0:6EC6 RTS
        rts

; 플레이어의 목숨에 lives_per_credit 을 더하고(BCD) 그린다. 입력: X = pN_score_rec
lives_add:
        ; b0:6EC7 CMPX #$1084 ; 플레이어 2?
        ldx z:rX+1
        cpx #>(p2_score_rec)
        bne L73_
        ldx z:rX
        cpx #<(p2_score_rec)
L73_:
        ; b0:6ECA BEQ b0_loc_6EDB
        beq b0_loc_6EDB
        ; b0:6ECC LDA <lives_per_credit ; 크레디트당 목숨
        lda z:lives_per_credit
        ; b0:6ECE ADDA <p1_lives
        sed
        clc
        adc z:p1_lives
        cld
        ; b0:6ED0 DAA  ; BCD
        ; b0:6ED1 STA <p1_lives
        sta z:p1_lives
        ; b0:6ED3 LDX #K1_TILE_B+$304 ; 줄 4, 열 24
        ldx #$04
        stx z:rX
        ldx #$2F
        stx z:rX+1
        ; b0:6ED6 LDB <p1_lives
        ldx z:p1_lives
        stx z:rB
        ; b0:6ED8 JMP lives_draw_one
        jmp lives_draw_one
b0_loc_6EDB:
        ; b0:6EDB LDA <lives_per_credit ; 플레이어 2도 같음
        lda z:lives_per_credit
        ; b0:6EDD ADDA <p2_lives
        sed
        clc
        adc z:p2_lives
        cld
        ; b0:6EDF DAA  ; BCD
        ; b0:6EE0 STA <p2_lives
        sta z:p2_lives
        ; b0:6EE2 LDX #K1_TILE_B+$A4 ; 줄 4, 열 5
        ldx #$A4
        stx z:rX
        ldx #$2C
        stx z:rX+1
        ; b0:6EE5 LDB <p2_lives
        ldx z:p2_lives
        stx z:rB
        ; b0:6EE7 JMP lives_draw_one
        jmp lives_draw_one
