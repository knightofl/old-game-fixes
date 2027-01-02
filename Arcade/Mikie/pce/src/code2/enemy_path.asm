; CODE2: 아케이드 코드 AAD5 - AC25 를 옮긴 것(원본: src/main/enemy_path.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- choose_dir: 목표를 향해 장애물을 돌아가는 방향을 고른다
; 앞서 $AA8C가 목표 좌표(chase_x, chase_y)에서 want_dir_h, want_dir_v와 이동 구간(tmp_50-tmp_53), 꺾는 점($2954/$2955)을 만들어 둔다.
; 입력 X = 객체+$10. 결과는 -3,X(방향). 지금 방향으로 간 뒤 한 번 꺾는 길이 비어 있으면 방향을 바꾸지 않는다.
; tmp_50/51 = 구간의 큰/작은 X, tmp_52/53 = 큰/작은 Y.
choose_dir:
        ; AAD5 LDU #choose_dir_tbl ; 현재 방향별 처리
        ldx #<(choose_dir_tbl)
        stx z:rU
        ldx #>(choose_dir_tbl)
        stx z:rU+1
        ; AAD8 LDA <<-3,X ; 지금 가는 방향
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
        ; AADA LSLA
        asl a
        ; AADB JMP [A,U]
        tax
        jmp (T_AADB,x)

; ---- choose_right: 오른쪽으로 가는 중
choose_right:
        ; AAE5 LDA <<-$0C,X ; 자기 X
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
        ; AAE7 LDB <<-3,X ; 목표가 오른쪽이 아니면
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sta z:rB
        sax
        ; AAE9 CMPB <want_dir_h
        ldx z:rB
        cpx a:want_dir_h
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; AAEB BNE choose_right_turn ; 방향을 새로 고른다
        beq *+5
        jmp turn_dir
        ; AAED ADDA #$06 ; 6픽셀 앞을 살핀다
        clc
        adc #$06
        ; AAEF LDB <<-$0A,X ; 같은 높이에서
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
        ; AAF1 JSR point_blocked ; 벽이나 장애물인가
        jsr far_s_point_blocked
        ; AAF4 LBCS detour_v ; 막혔으면 위나 아래로 우회
        bcc *+5
        jmp detour_v
        ; AAF8 JSR leg_hits_left_edge ; 가로 구간에 장애물의 왼쪽 변이 걸리는가
        jsr leg_hits_left_edge
        ; AAFB BCS choose_keep ; 걸려도 닿을 때까지는 계속 간다
        bcc *+5
        jmp choose_keep
        ; AAFD JSR second_leg_v_blocked ; 꺾은 뒤의 세로 구간도 검사
        jsr second_leg_v_blocked
        ; AB00 BCC choose_keep ; 비어 있으면 방향 유지
        bcs *+5
        jmp choose_keep
choose_right_turn:
        ; AB02 JMP turn_dir ; 여기서 꺾는 것을 검토
        jmp turn_dir

; ---- choose_up: 위로 가는 중
choose_up:
        ; AB05 LDB <<-$0A,X ; 자기 Y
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
        sta z:rB
        ; AB07 LDA <<-3,X ; 목표가 위쪽인가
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
        ; AB09 CMPA <want_dir_v
        cmp a:want_dir_v
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; AB0B BNE choose_up_turn ; 아니면 방향을 새로 고른다
        beq *+5
        jmp turn_dir
        ; AB0D ADDB #$06 ; 6픽셀 위를 살핀다
        lda z:rB
        clc
        adc #$06
        sta z:rB
        ; AB0F LDA <<-$0C,X ; 같은 X에서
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
        ; AB11 JSR point_blocked ; 벽이나 장애물인가
        jsr far_s_point_blocked
        ; AB14 LBCS detour_h ; 막혔으면 좌우로 우회
        bcc *+5
        jmp detour_h
        ; AB18 JSR leg_up_blocked ; 세로 구간 검사
        jsr leg_up_blocked
        ; AB1B BCS choose_keep ; 멀리 있는 장애물이면 일단 그대로 간다
        bcs choose_keep
        ; AB1D JSR second_leg_h_blocked ; 꺾은 뒤의 가로 구간 검사
        jsr second_leg_h_blocked
        ; AB20 BCC choose_keep ; 비어 있으면 방향 유지
        bcc choose_keep
choose_up_turn:
        ; AB22 JMP turn_dir ; 여기서 꺾는 것을 검토
        jmp turn_dir

; ---- choose_left: 왼쪽으로 가는 중
choose_left:
        ; AB25 LDA <<-$0C,X ; 자기 X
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
        ; AB27 LDB <<-3,X ; 목표가 왼쪽인가
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sta z:rB
        sax
        ; AB29 CMPB <want_dir_h
        ldx z:rB
        cpx a:want_dir_h
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; AB2B BNE choose_left_turn ; 아니면 방향을 새로 고른다
        beq *+5
        jmp turn_dir
        ; AB2D ADDA #$FA ; 6픽셀 왼쪽을 살핀다
        clc
        adc #$FA
        ; AB2F LDB <<-$0A,X ; 같은 높이에서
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
        ; AB31 JSR point_blocked ; 벽이나 장애물인가
        jsr far_s_point_blocked
        ; AB34 LBCS detour_v ; 막혔으면 위나 아래로 우회
        bcc *+5
        jmp detour_v
        ; AB38 JSR leg_hits_right_edge ; 가로 구간 검사
        jsr leg_hits_right_edge
        ; AB3B BCS choose_keep ; 멀리 있는 장애물이면 일단 그대로 간다
        bcs choose_keep
        ; AB3D JSR second_leg_v_blocked ; 꺾은 뒤의 세로 구간 검사
        jsr second_leg_v_blocked
        ; AB40 BCC choose_keep ; 비어 있으면 방향 유지
        bcc choose_keep
choose_left_turn:
        ; AB42 JMP turn_dir ; 여기서 꺾는 것을 검토
        bra turn_dir
choose_keep:
        ; AB45 RTS
        rts

; ---- choose_down: 아래로 가는 중
choose_down:
        ; AB46 LDB <<-$0A,X ; 자기 Y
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
        sta z:rB
        ; AB48 LDA <<-3,X ; 목표가 아래쪽인가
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
        ; AB4A CMPA <want_dir_v
        cmp a:want_dir_v
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; AB4C BNE choose_down_turn ; 아니면 방향을 새로 고른다
        bne turn_dir
        ; AB4E ADDB #$FA ; 6픽셀 아래를 살핀다
        lda z:rB
        clc
        adc #$FA
        sta z:rB
        ; AB50 LDA <<-$0C,X ; 같은 X에서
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
        ; AB52 JSR point_blocked ; 벽이나 장애물인가
        jsr far_s_point_blocked
        ; AB55 LBCS detour_h ; 막혔으면 좌우로 우회
        bcc *+5
        jmp detour_h
        ; AB59 JSR leg_down_blocked ; 세로 구간 검사
        jsr leg_down_blocked
        ; AB5C BCS choose_keep ; 멀리 있는 장애물이면 일단 그대로 간다
        bcs choose_keep
        ; AB5E JSR second_leg_h_blocked ; 꺾은 뒤의 가로 구간 검사
        jsr second_leg_h_blocked
        ; AB61 BCC choose_keep ; 비어 있으면 방향 유지
        bcc choose_keep
choose_down_turn:
        ; AB63 JMP turn_dir ; 여기서 꺾는 것을 검토
        bra turn_dir

; ---- turn_dir: 가로로 가던 중이면 세로로, 세로면 가로로 꺾는다
; 꺾으려는 쪽 16픽셀 안에 장애물이 붙어 있으면 그 장애물(U)을 돌아가는 우회 루틴으로 넘긴다.
turn_dir:
        ; AC26 LDU <zone_ptr ; 이 방의 장애물 목록
        ldx a:zone_ptr+1
        stx z:rU
        ldx a:zone_ptr
        stx z:rU+1
        ; AC28 LDA <<-3,X ; 비트 0 = 세로 방향
        php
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
        plp
        ; AC2A RORA
        ror a
        ; AC2B BCS turn_horizontal ; 세로로 가던 중이면 가로로 꺾기
        bcc *+5
        jmp turn_horizontal
        ; AC2D LDA <want_dir_v ; 목표가 아래쪽인가
        lda a:want_dir_v
        ; AC2F CMPA #$01
        cmp #$01
        ; AC31 BNE turn_up_loop ; 위쪽이면 따로
        bne turn_up_loop
turn_down_loop:
        ; AC33 LDB <<-$0A,X ; 장애물 위쪽 변까지의 거리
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
        sta z:rB
        ; AC35 SUBB ,U
        lda z:rB
        sec
        sbc (rU)
        sta z:rB
        ; AC37 BCS turn_down_next ; 이미 위쪽 변보다 아래면 상관없다
        bcc turn_down_next
        ; AC39 CMPB #$10 ; 16픽셀 안에 붙어 있는가
        ldx z:rB
        cpx #$10
        ; AC3B BHI turn_down_next
        beq L475_
        bcs turn_down_next
L475_:
        ; AC3D LDA <<-$0C,X ; X가 장애물 폭 안에 있는가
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
        ; AC3F CMPA <<2,U ; 왼쪽 변과 비교
        ldy #2
        cmp (rU),y
        ; AC41 BCS turn_down_next
        bcc turn_down_next
        ; AC43 CMPA <<3,U ; 오른쪽 변과 비교
        ldy #3
        cmp (rU),y
        ; AC45 BHI turn_down_next
        beq L476_
        bcs turn_down_next
L476_:
        ; AC47 JMP detour_h ; 바로 아래가 장애물: 좌우 우회
        jmp detour_h
turn_down_next:
        ; AC4A LEAU <<4,U ; 다음 장애물
        tay
        clc
        lda z:rU
        adc #4
        sta z:rU
        bcc L477_
        inc z:rU+1
L477_:
        tya
        ; AC4C TST ,U
        lda (rU)
        ; AC4E BNE turn_down_loop ; 모든 장애물을 본다
        bne turn_down_loop
        ; AC50 LDA #$01 ; 비어 있으면 아래로
        lda #$01
        ; AC52 STA <<-3,X
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        sta (rP)
        ; AC54 RTS
        rts
turn_up_loop:
        ; AC55 LDB <<1,U ; 장애물 아래쪽 변까지의 거리
        ldy #1
        lda (rU),y
        sta z:rB
        ; AC57 SUBB <<-$0A,X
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
        sec
        sbc (rP)
        sta z:rB
        ; AC59 BCS turn_up_next ; 이미 아래쪽 변보다 위면 상관없다
        bcc turn_up_next
        ; AC5B CMPB #$10 ; 16픽셀 안에 붙어 있는가
        ldx z:rB
        cpx #$10
        ; AC5D BHI turn_up_next
        beq L478_
        bcs turn_up_next
L478_:
        ; AC5F LDA <<-$0C,X ; X가 장애물 폭 안에 있는가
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
        ; AC61 CMPA <<2,U ; 왼쪽 변과 비교
        ldy #2
        cmp (rU),y
        ; AC63 BCS turn_up_next
        bcc turn_up_next
        ; AC65 CMPA <<3,U ; 오른쪽 변과 비교
        ldy #3
        cmp (rU),y
        ; AC67 BHI turn_up_next
        beq L479_
        bcs turn_up_next
L479_:
        ; AC69 JMP detour_h ; 바로 위가 장애물: 좌우 우회
        jmp detour_h
turn_up_next:
        ; AC6C LEAU <<4,U ; 다음 장애물
        tay
        clc
        lda z:rU
        adc #4
        sta z:rU
        bcc L480_
        inc z:rU+1
L480_:
        tya
        ; AC6E TST ,U
        lda (rU)
        ; AC70 BNE turn_up_loop ; 모든 장애물을 본다
        bne turn_up_loop
        ; AC72 LDA #$03 ; 비어 있으면 위로
        lda #$03
        ; AC74 STA <<-3,X
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        sta (rP)
        ; AC76 RTS
        rts
turn_horizontal:
        ; AC77 LDA <want_dir_h ; 0 = 목표가 오른쪽
        lda a:want_dir_h
        ; AC79 BNE turn_left_loop ; 왼쪽이면 따로
        bne turn_left_loop
turn_right_loop:
        ; AC7B LDB <<2,U ; 장애물 왼쪽 변까지의 거리
        ldy #2
        lda (rU),y
        sta z:rB
        ; AC7D SUBB <<-$0C,X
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
        sec
        sbc (rP)
        sta z:rB
        ; AC7F BCS turn_right_next ; 이미 왼쪽 변을 지났으면 상관없다
        bcc turn_right_next
        ; AC81 CMPB #$10 ; 16픽셀 안에 붙어 있는가
        ldx z:rB
        cpx #$10
        ; AC83 BHI turn_right_next
        beq L481_
        bcs turn_right_next
L481_:
        ; AC85 LDA <<-$0A,X ; Y가 장애물 높이 안에 있는가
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
        ; AC87 CMPA ,U ; 위쪽 변과 비교
        cmp (rU)
        ; AC89 BHI turn_right_next
        beq L482_
        bcs turn_right_next
L482_:
        ; AC8B CMPA <<1,U ; 아래쪽 변과 비교
        ldy #1
        cmp (rU),y
        ; AC8D BCS turn_right_next
        bcc turn_right_next
        ; AC8F JMP detour_v ; 바로 오른쪽이 장애물: 상하 우회
        jmp detour_v
turn_right_next:
        ; AC92 LEAU <<4,U ; 다음 장애물
        tay
        clc
        lda z:rU
        adc #4
        sta z:rU
        bcc L483_
        inc z:rU+1
L483_:
        tya
        ; AC94 TST ,U
        lda (rU)
        ; AC96 BNE turn_right_loop ; 모든 장애물을 본다
        bne turn_right_loop
        ; AC98 CLR <<-3,X ; 비어 있으면 오른쪽으로
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        cla
        sta (rP)
        ; AC9A RTS
        rts
turn_left_loop:
        ; AC9B LDB <<-$0C,X ; 장애물 오른쪽 변까지의 거리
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
        sta z:rB
        ; AC9D SUBB <<3,U
        lda z:rB
        sec
        ldy #3
        sbc (rU),y
        sta z:rB
        ; AC9F BCS turn_left_next ; 이미 오른쪽 변을 지났으면 상관없다
        bcc turn_left_next
        ; ACA1 CMPB #$10 ; 16픽셀 안에 붙어 있는가
        ldx z:rB
        cpx #$10
        ; ACA3 BHI turn_left_next
        beq L484_
        bcs turn_left_next
L484_:
        ; ACA5 LDA <<-$0A,X ; Y가 장애물 높이 안에 있는가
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
        ; ACA7 CMPA ,U ; 위쪽 변과 비교
        cmp (rU)
        ; ACA9 BHI turn_left_next
        beq L485_
        bcs turn_left_next
L485_:
        ; ACAB CMPA <<1,U ; 아래쪽 변과 비교
        ldy #1
        cmp (rU),y
        ; ACAD BCS turn_left_next
        bcc turn_left_next
        ; ACAF JMP detour_v ; 바로 왼쪽이 장애물: 상하 우회
        jmp detour_v
turn_left_next:
        ; ACB2 LEAU <<4,U ; 다음 장애물
        tay
        clc
        lda z:rU
        adc #4
        sta z:rU
        bcc L486_
        inc z:rU+1
L486_:
        tya
        ; ACB4 TST ,U
        lda (rU)
        ; ACB6 BNE turn_left_loop ; 모든 장애물을 본다
        bne turn_left_loop
        ; ACB8 LDA #$02 ; 비어 있으면 왼쪽으로
        lda #$02
        ; ACBA STA <<-3,X
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        sta (rP)
        ; ACBC RTS
        rts

; ---- detour_h: 위아래가 막혔을 때 장애물 U의 왼쪽과 오른쪽 중 가까운 쪽으로 돈다
; 거리 = (자기 -> 변) + (변 -> 목표). 목표가 장애물 폭 밖이면 그냥 목표 쪽으로 간다.
; ? 벽 때문에 막혀 들어온 경우($AD25)에는 U가 장애물이 아니라 벽 표 등을 가리킨 채다.
detour_h:
        ; ACBD LDB <chase_x ; 목표 X
        ldx a:chase_x
        stx z:rB
        ; ACBF CMPB <<2,U ; 장애물의 왼쪽 변과 비교
        lda z:rB
        ldy #2
        cmp (rU),y
        ; ACC1 BCS detour_toward_h ; 목표가 장애물 왼쪽 바깥
        bcs *+5
        jmp detour_toward_h
        ; ACC3 CMPB <<3,U ; 장애물의 오른쪽 변과 비교
        lda z:rB
        ldy #3
        cmp (rU),y
        ; ACC5 BHI detour_toward_h ; 목표가 장애물 오른쪽 바깥
        beq L487_
        bcc *+5
        jmp detour_toward_h
L487_:
        ; ACC7 SUBB <<2,U ; 목표에서 왼쪽 변까지
        lda z:rB
        sec
        ldy #2
        sbc (rU),y
        sta z:rB
        ; ACC9 LDA <<-$0C,X ; 자기 자리에서 왼쪽 변까지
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
        ; ACCB SUBA <<2,U
        sec
        ldy #2
        sbc (rU),y
        ; ACCD STA <cost_a
        sta a:cost_a
        ; ACCF ADDB <cost_a ; 왼쪽으로 도는 거리
        lda z:rB
        clc
        adc a:cost_a
        sta z:rB
        ; ACD1 STB <cost_a
        ldx z:rB
        stx a:cost_a
        ; ACD3 LDA <<3,U ; 자기 자리에서 오른쪽 변까지
        ldy #3
        lda (rU),y
        ; ACD5 SUBA <<-$0C,X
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
        ; ACD7 LDB <<3,U ; 목표에서 오른쪽 변까지
        tax
        ldy #3
        lda (rU),y
        sta z:rB
        sax
        ; ACD9 SUBB <chase_x
        tax
        lda z:rB
        sec
        sbc a:chase_x
        sta z:rB
        sax
        ; ACDB STB <cost_b
        ldx z:rB
        stx a:cost_b
        ; ACDD ADDA <cost_b ; 오른쪽으로 도는 거리
        clc
        adc a:cost_b
        ; ACDF CMPA <cost_a ; 두 거리를 비교
        cmp a:cost_a
        ; ACE1 BHI detour_go_left ; 왼쪽이 더 짧다
        beq L488_
        bcs detour_go_left
L488_:
        ; ACE3 CLR <<-3,X ; 오른쪽으로
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        cla
        sta (rP)
        ; ACE5 RTS
        rts
detour_go_left:
        ; ACE6 LDA #$02 ; 왼쪽으로
        lda #$02
        ; ACE8 STA <<-3,X
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        sta (rP)
        ; ACEA RTS
        rts

; ---- detour_v: 좌우가 막혔을 때 장애물 U의 위와 아래 중 가까운 쪽으로 돈다
detour_v:
        ; ACEB LDB <chase_y ; 목표 Y
        ldx a:chase_y
        stx z:rB
        ; ACED CMPB <<1,U ; 장애물의 아래쪽 변과 비교
        lda z:rB
        ldy #1
        cmp (rU),y
        ; ACEF BCS detour_toward_v ; 목표가 장애물보다 아래
        bcs *+5
        jmp detour_toward_v
        ; ACF1 CMPB ,U ; 장애물의 위쪽 변과 비교
        lda z:rB
        cmp (rU)
        ; ACF3 BHI detour_toward_v ; 목표가 장애물보다 위
        beq L489_
        bcc *+5
        jmp detour_toward_v
L489_:
        ; ACF5 SUBB <<1,U ; 목표에서 아래쪽 변까지
        lda z:rB
        sec
        ldy #1
        sbc (rU),y
        sta z:rB
        ; ACF7 LDA <<-$0A,X ; 자기 자리에서 아래쪽 변까지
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
        ; ACF9 SUBA <<1,U
        sec
        ldy #1
        sbc (rU),y
        ; ACFB STA <cost_a
        sta a:cost_a
        ; ACFD ADDB <cost_a ; 아래로 도는 거리
        lda z:rB
        clc
        adc a:cost_a
        sta z:rB
        ; ACFF STB <cost_a
        ldx z:rB
        stx a:cost_a
        ; AD01 LDA ,U ; 자기 자리에서 위쪽 변까지
        lda (rU)
        ; AD03 SUBA <<-$0A,X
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
        ; AD05 LDB ,U ; 목표에서 위쪽 변까지
        tax
        lda (rU)
        sta z:rB
        sax
        ; AD07 SUBB <chase_y
        tax
        lda z:rB
        sec
        sbc a:chase_y
        sta z:rB
        sax
        ; AD09 STB <cost_b
        ldx z:rB
        stx a:cost_b
        ; AD0B ADDA <cost_b ; 위로 도는 거리
        clc
        adc a:cost_b
        ; AD0D CMPA <cost_a ; 두 거리를 비교
        cmp a:cost_a
        ; AD0F BHI detour_go_down ; 아래가 더 짧다
        beq L490_
        bcs detour_go_down
L490_:
        ; AD11 LDA #$03 ; 위로
        lda #$03
        ; AD13 STA <<-3,X
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        sta (rP)
        ; AD15 RTS
        rts
detour_go_down:
        ; AD16 LDA #$01 ; 아래로
        lda #$01
        ; AD18 STA <<-3,X
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        sta (rP)
        ; AD1A RTS
        rts
detour_toward_v:
        ; AD1B LDA <want_dir_v ; 목표 쪽 세로 방향 그대로
        lda a:want_dir_v
        ; AD1D STA <<-3,X
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        sta (rP)
        ; AD1F RTS
        rts
detour_toward_h:
        ; AD20 LDA <want_dir_h ; 목표 쪽 가로 방향 그대로
        lda a:want_dir_h
        ; AD22 STA <<-3,X
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        sta (rP)
        ; AD24 RTS
        rts

; ---- leg_hits_left_edge: 오른쪽으로 가는 가로 구간이 장애물의 왼쪽 변과 만나는가
; 장애물은 zone_ptr의 4바이트 항목 {위 Y, 아래 Y, 왼쪽 X, 오른쪽 X}, 0으로 끝난다. C = 1이면 만난다.
leg_hits_left_edge:
        ; AB66 LDU <zone_ptr ; 이 방의 장애물 목록
        ldx a:zone_ptr+1
        stx z:rU
        ldx a:zone_ptr
        stx z:rU+1
        ; AB68 LDA <tmp_55 ; 가로 구간의 Y
        lda a:tmp_55
leg_hits_left_edge_loop:
        ; AB6A CMPA ,U ; 장애물보다 위면 안 걸린다
        cmp (rU)
        ; AB6C BHI leg_hits_left_edge_next
        beq L458_
        bcs leg_hits_left_edge_next
L458_:
        ; AB6E CMPA <<1,U ; 장애물보다 아래면 안 걸린다
        ldy #1
        cmp (rU),y
        ; AB70 BCS leg_hits_left_edge_next
        bcc leg_hits_left_edge_next
        ; AB72 LDB <<2,U ; 왼쪽 변이 구간 안에 있는가
        tax
        ldy #2
        lda (rU),y
        sta z:rB
        sax
        ; AB74 CMPB <tmp_50 ; 구간의 오른쪽 끝과 비교
        ldx z:rB
        cpx a:tmp_50
        ; AB76 BHI leg_hits_left_edge_next
        beq L459_
        bcs leg_hits_left_edge_next
L459_:
        ; AB78 CMPB <tmp_51 ; 구간의 왼쪽 끝과 비교
        ldx z:rB
        cpx a:tmp_51
        ; AB7A BCS leg_hits_left_edge_next
        bcc leg_hits_left_edge_next
        ; AB7C COMA  ; C = 1: 막힘
        eor #$FF
        sec
        ; AB7D RTS
        rts
leg_hits_left_edge_next:
        ; AB7E LEAU <<4,U ; 다음 장애물
        tay
        clc
        lda z:rU
        adc #4
        sta z:rU
        bcc L460_
        inc z:rU+1
L460_:
        tya
        ; AB80 TST ,U
        tax
        lda (rU)
        sax
        ; AB82 BNE leg_hits_left_edge_loop ; 0이 나올 때까지
        bne leg_hits_left_edge_loop
        ; AB84 CLRA  ; C = 0: 비어 있음
        cla
        clc
        ; AB85 RTS
        rts

; ---- leg_hits_right_edge: 왼쪽으로 가는 가로 구간이 장애물의 오른쪽 변과 만나는가
; ? 원작 버그로 보인다: Y($2955)를 읽어야 할 자리에서 구간의 큰 X(tmp_50)를 읽어 Y 범위와 비교한다.
leg_hits_right_edge:
        ; AB86 LDU <zone_ptr ; 이 방의 장애물 목록
        ldx a:zone_ptr+1
        stx z:rU
        ldx a:zone_ptr
        stx z:rU+1
        ; AB88 LDA <tmp_50 ; ? $2955의 잘못으로 보임
        lda a:tmp_50
leg_hits_right_edge_loop:
        ; AB8A CMPA ,U ; X 값을 장애물의 위 Y와 비교하는 셈
        cmp (rU)
        ; AB8C BHI leg_hits_right_edge_next
        beq L461_
        bcs leg_hits_right_edge_next
L461_:
        ; AB8E CMPA <<1,U ; 아래 Y와 비교
        ldy #1
        cmp (rU),y
        ; AB90 BCS leg_hits_right_edge_next
        bcc leg_hits_right_edge_next
        ; AB92 LDB <<3,U ; 오른쪽 변이 구간 안에 있는가
        tax
        ldy #3
        lda (rU),y
        sta z:rB
        sax
        ; AB94 CMPB <tmp_50 ; 구간의 오른쪽 끝과 비교
        ldx z:rB
        cpx a:tmp_50
        ; AB96 BHI leg_hits_right_edge_next
        beq L462_
        bcs leg_hits_right_edge_next
L462_:
        ; AB98 CMPB <tmp_51 ; 구간의 왼쪽 끝과 비교
        ldx z:rB
        cpx a:tmp_51
        ; AB9A BCS leg_hits_right_edge_next
        bcc leg_hits_right_edge_next
        ; AB9C COMA  ; C = 1: 막힘
        eor #$FF
        sec
        ; AB9D RTS
        rts
leg_hits_right_edge_next:
        ; AB9E LEAU <<4,U ; 다음 장애물
        tay
        clc
        lda z:rU
        adc #4
        sta z:rU
        bcc L463_
        inc z:rU+1
L463_:
        tya
        ; ABA0 TST ,U
        tax
        lda (rU)
        sax
        ; ABA2 BNE leg_hits_right_edge_loop ; 0이 나올 때까지
        bne leg_hits_right_edge_loop
        ; ABA4 CLRA  ; C = 0: 비어 있음
        cla
        clc
        ; ABA5 RTS
        rts

; ---- leg_up_blocked: 위로 가는 세로 구간이 장애물과 만나는가
; ? 원작 버그로 보인다: $ABB0이 BHI가 아니라 BCS라서 X가 오른쪽 변 이상일 때만 걸린다.
leg_up_blocked:
        ; ABA6 LDU <zone_ptr ; 이 방의 장애물 목록
        ldx a:zone_ptr+1
        stx z:rU
        ldx a:zone_ptr
        stx z:rU+1
        ; ABA8 LDA <tmp_54 ; 세로 구간의 X
        lda a:tmp_54
leg_up_blocked_loop:
        ; ABAA CMPA <<2,U ; 왼쪽 변보다 왼쪽이면 안 걸린다
        ldy #2
        cmp (rU),y
        ; ABAC BCS leg_up_blocked_next
        bcc leg_up_blocked_next
        ; ABAE CMPA <<3,U ; 오른쪽 변과 비교
        ldy #3
        cmp (rU),y
        ; ABB0 BCS leg_up_blocked_next ; ? BHI여야 맞는 분기
        bcc leg_up_blocked_next
        ; ABB2 LDB ,U ; 위쪽 변이 구간 안에 있는가
        tax
        lda (rU)
        sta z:rB
        sax
        ; ABB4 CMPB <tmp_52 ; 구간의 위 끝과 비교
        ldx z:rB
        cpx a:tmp_52
        ; ABB6 BHI leg_up_blocked_next
        beq L464_
        bcs leg_up_blocked_next
L464_:
        ; ABB8 CMPB <tmp_53 ; 구간의 아래 끝과 비교
        ldx z:rB
        cpx a:tmp_53
        ; ABBA BCS leg_up_blocked_next
        bcc leg_up_blocked_next
        ; ABBC COMA  ; C = 1: 막힘
        eor #$FF
        sec
        ; ABBD RTS
        rts
leg_up_blocked_next:
        ; ABBE LEAU <<4,U ; 다음 장애물
        tay
        clc
        lda z:rU
        adc #4
        sta z:rU
        bcc L465_
        inc z:rU+1
L465_:
        tya
        ; ABC0 TST ,U
        tax
        lda (rU)
        sax
        ; ABC2 BNE leg_up_blocked_loop ; 0이 나올 때까지
        bne leg_up_blocked_loop
        ; ABC4 CLRA  ; C = 0: 비어 있음
        cla
        clc
        ; ABC5 RTS
        rts

; ---- leg_down_blocked: 아래로 가는 세로 구간이 장애물의 아래쪽 변과 만나는가
leg_down_blocked:
        ; ABC6 LDU <zone_ptr ; 이 방의 장애물 목록
        ldx a:zone_ptr+1
        stx z:rU
        ldx a:zone_ptr
        stx z:rU+1
        ; ABC8 LDA <tmp_54 ; 세로 구간의 X
        lda a:tmp_54
leg_down_blocked_loop:
        ; ABCA CMPA <<2,U ; 장애물의 왼쪽이면 안 걸린다
        ldy #2
        cmp (rU),y
        ; ABCC BCS leg_down_blocked_next
        bcc leg_down_blocked_next
        ; ABCE CMPA <<3,U ; 장애물의 오른쪽이면 안 걸린다
        ldy #3
        cmp (rU),y
        ; ABD0 BHI leg_down_blocked_next
        beq L466_
        bcs leg_down_blocked_next
L466_:
        ; ABD2 LDB <<1,U ; 아래쪽 변이 구간 안에 있는가
        tax
        ldy #1
        lda (rU),y
        sta z:rB
        sax
        ; ABD4 CMPB <tmp_52 ; 구간의 위 끝과 비교
        ldx z:rB
        cpx a:tmp_52
        ; ABD6 BHI leg_down_blocked_next
        beq L467_
        bcs leg_down_blocked_next
L467_:
        ; ABD8 CMPB <tmp_53 ; 구간의 아래 끝과 비교
        ldx z:rB
        cpx a:tmp_53
        ; ABDA BCS leg_down_blocked_next
        bcc leg_down_blocked_next
        ; ABDC COMA  ; C = 1: 막힘
        eor #$FF
        sec
        ; ABDD RTS
        rts
leg_down_blocked_next:
        ; ABDE LEAU <<4,U ; 다음 장애물
        tay
        clc
        lda z:rU
        adc #4
        sta z:rU
        bcc L468_
        inc z:rU+1
L468_:
        tya
        ; ABE0 TST ,U
        tax
        lda (rU)
        sax
        ; ABE2 BNE leg_down_blocked_loop ; 0이 나올 때까지
        bne leg_down_blocked_loop
        ; ABE4 CLRA  ; C = 0: 비어 있음
        cla
        clc
        ; ABE5 RTS
        rts

; ---- second_leg_v_blocked: 가로로 간 뒤 꺾어서 갈 세로 구간이 장애물의 위쪽 변과 만나는가
second_leg_v_blocked:
        ; ABE6 LDU <zone_ptr ; 이 방의 장애물 목록
        ldx a:zone_ptr+1
        stx z:rU
        ldx a:zone_ptr
        stx z:rU+1
        ; ABE8 LDA <tmp_54 ; 꺾는 점의 X(목표 X)
        lda a:tmp_54
second_leg_v_blocked_loop:
        ; ABEA CMPA <<2,U ; 장애물의 왼쪽이면 안 걸린다
        ldy #2
        cmp (rU),y
        ; ABEC BCS second_leg_v_blocked_next
        bcc second_leg_v_blocked_next
        ; ABEE CMPA <<3,U ; 장애물의 오른쪽이면 안 걸린다
        ldy #3
        cmp (rU),y
        ; ABF0 BHI second_leg_v_blocked_next
        beq L469_
        bcs second_leg_v_blocked_next
L469_:
        ; ABF2 LDB ,U ; 위쪽 변이 구간 안에 있는가
        tax
        lda (rU)
        sta z:rB
        sax
        ; ABF4 CMPB <tmp_52 ; 구간의 위 끝과 비교
        ldx z:rB
        cpx a:tmp_52
        ; ABF6 BHI second_leg_v_blocked_next
        beq L470_
        bcs second_leg_v_blocked_next
L470_:
        ; ABF8 CMPB <tmp_53 ; 구간의 아래 끝과 비교
        ldx z:rB
        cpx a:tmp_53
        ; ABFA BCS second_leg_v_blocked_next
        bcc second_leg_v_blocked_next
        ; ABFC COMA  ; C = 1: 막힘
        eor #$FF
        sec
        ; ABFD RTS
        rts
second_leg_v_blocked_next:
        ; ABFE LEAU <<4,U ; 다음 장애물
        tay
        clc
        lda z:rU
        adc #4
        sta z:rU
        bcc L471_
        inc z:rU+1
L471_:
        tya
        ; AC00 TST ,U
        tax
        lda (rU)
        sax
        ; AC02 BNE second_leg_v_blocked_loop ; 0이 나올 때까지
        bne second_leg_v_blocked_loop
        ; AC04 CLRA  ; C = 0: 비어 있음
        cla
        clc
        ; AC05 RTS
        rts

; ---- second_leg_h_blocked: 세로로 간 뒤 꺾어서 갈 가로 구간이 장애물의 왼쪽 변과 만나는가
second_leg_h_blocked:
        ; AC06 LDU <zone_ptr ; 이 방의 장애물 목록
        ldx a:zone_ptr+1
        stx z:rU
        ldx a:zone_ptr
        stx z:rU+1
        ; AC08 LDA <tmp_55 ; 꺾는 점의 Y(목표 Y)
        lda a:tmp_55
second_leg_h_blocked_loop:
        ; AC0A CMPA ,U ; 장애물보다 위면 안 걸린다
        cmp (rU)
        ; AC0C BHI second_leg_h_blocked_next
        beq L472_
        bcs second_leg_h_blocked_next
L472_:
        ; AC0E CMPA <<1,U ; 장애물보다 아래면 안 걸린다
        ldy #1
        cmp (rU),y
        ; AC10 BCS second_leg_h_blocked_next
        bcc second_leg_h_blocked_next
        ; AC12 LDB <<2,U ; 왼쪽 변이 구간 안에 있는가
        tax
        ldy #2
        lda (rU),y
        sta z:rB
        sax
        ; AC14 CMPB <tmp_50 ; 구간의 오른쪽 끝과 비교
        ldx z:rB
        cpx a:tmp_50
        ; AC16 BHI second_leg_h_blocked_next
        beq L473_
        bcs second_leg_h_blocked_next
L473_:
        ; AC18 CMPB <tmp_51 ; 구간의 왼쪽 끝과 비교
        ldx z:rB
        cpx a:tmp_51
        ; AC1A BCS second_leg_h_blocked_next
        bcc second_leg_h_blocked_next
        ; AC1C COMA  ; C = 1: 막힘
        eor #$FF
        sec
        ; AC1D RTS
        rts
second_leg_h_blocked_next:
        ; AC1E LEAU <<4,U ; 다음 장애물
        tay
        clc
        lda z:rU
        adc #4
        sta z:rU
        bcc L474_
        inc z:rU+1
L474_:
        tya
        ; AC20 TST ,U
        tax
        lda (rU)
        sax
        ; AC22 BNE second_leg_h_blocked_loop ; 0이 나올 때까지
        bne second_leg_h_blocked_loop
        ; AC24 CLRA  ; C = 0: 비어 있음
        cla
        clc
        ; AC25 RTS
        rts
