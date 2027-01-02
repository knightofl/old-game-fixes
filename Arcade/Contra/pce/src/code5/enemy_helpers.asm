; CODE5: 아케이드 코드 bB:6F84 - bB:7201 를 옮긴 것(원본: src/main/enemy_helpers.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 적탄 한 묶음을 시작한다. 입력: A = 유형, B = 개수, X = 쏘는 물체, $3B02/$3B04 = 위치 워드. X = $1540 부터의 목록에 빈 기록이 B개 연달아 있어야 한다.
; 출력: 캐리 1 = 시작함, Y = 첫 기록
shot_group_spawn:
        ; bB:6F84 STA spawn_type
        sta a:spawn_type
        ; bB:6F87 STB <tmpa2
        ldx z:rB
        stx z:tmpa2
        ; bB:6F89 LDY #enemy_shots ; 기록 12개
        ldx #<(enemy_shots)
        stx z:rY
        ldx #>(enemy_shots)
        stx z:rY+1
bB_loc_6F8D:
        ; bB:6F8D LDA <<-$10,Y
        tax
        clc
        lda z:rY
        adc #<(-16)
        sta z:rP
        lda z:rY+1
        adc #>(-16)
        sta z:rP+1
        txa
        lda (rP)
        ; bB:6F8F BEQ bB_loc_6F95 ; 비어 있음
        beq bB_loc_6F95
        ; bB:6F91 LDB <tmpa2 ; 사용 중: 처음부터 다시 센다
        ldx z:tmpa2
        stx z:rB
        ; bB:6F93 BRA bB_loc_6FD4
        jmp bB_loc_6FD4
bB_loc_6F95:
        ; bB:6F95 DECB  ; 연달아 하나 더
        dec z:rB
        ; bB:6F96 BNE bB_loc_6FD4
        beq *+5
        jmp bB_loc_6FD4
bB_loc_6F98:
        ; bB:6F98 LDA #$C3 ; 마지막 기록부터 거꾸로 채운다
        lda #$C3
        ; bB:6F9A STA <<-$10,Y
        tax
        clc
        lda z:rY
        adc #<(-16)
        sta z:rP
        lda z:rY+1
        adc #>(-16)
        sta z:rP+1
        txa
        sta (rP)
        ; bB:6F9C LDD spawn_type
        ldx a:spawn_type+1
        stx z:rB
        lda a:spawn_type
        ; bB:6F9F STA <<-$0F,Y ; 유형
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
        ; bB:6FA1 LDA #$01 ; +5 = 1
        lda #$01
        ; bB:6FA3 STA <<5,Y
        ldy #5
        sta (rY),y
        ; bB:6FA5 LDA <tmpa2
        lda z:tmpa2
        ; bB:6FA7 DECA
        dec a
        ; bB:6FA8 STA <<6,Y ; +6 = 묶음 안의 번호, 0 = 첫 기록
        ldy #6
        sta (rY),y
        ; bB:6FAA LDA <<-3,X ; 쏘는 물체의 방향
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
        ; bB:6FAC STA <<-3,Y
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
        ; bB:6FAE CLR <<-$0E,Y ; 상태 0
        tax
        clc
        lda z:rY
        adc #<(-14)
        sta z:rP
        lda z:rY+1
        adc #>(-14)
        sta z:rP+1
        txa
        cla
        sta (rP)
        ; bB:6FB0 LDD spawn_x
        ldx a:spawn_x+1
        stx z:rB
        lda a:spawn_x
        ; bB:6FB3 STD <<-$0D,Y ; 위치
        tax
        clc
        lda z:rY
        adc #<(-13)
        sta z:rP
        lda z:rY+1
        adc #>(-13)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
        ; bB:6FB5 CLR <<-$0B,Y
        tax
        clc
        lda z:rY
        adc #<(-11)
        sta z:rP
        lda z:rY+1
        adc #>(-11)
        sta z:rP+1
        txa
        cla
        sta (rP)
        ; bB:6FB7 LDD spawn_y
        ldx a:spawn_y+1
        stx z:rB
        lda a:spawn_y
        ; bB:6FBA STA <<3,Y ; 다른 좌표의 비트 8은 +3의 b0으로
        ldy #3
        sta (rY),y
        ; bB:6FBC STB <<-$0A,Y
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
        ; bB:6FBE CLR <<-9,Y
        tax
        clc
        lda z:rY
        adc #<(-9)
        sta z:rP
        lda z:rY+1
        adc #>(-9)
        sta z:rP+1
        txa
        cla
        sta (rP)
        ; bB:6FC0 LDD #$1F00 ; 시작할 때는 빈 그림 $1F
        stz z:rB
        lda #$1F
        ; bB:6FC3 STD <<-8,Y
        tax
        clc
        lda z:rY
        adc #<(-8)
        sta z:rP
        lda z:rY+1
        adc #>(-8)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
        ; bB:6FC5 LDA #$86 ; 8 x 8 스프라이트, 코드 비트 11
        lda #$86
        ; bB:6FC7 ORA <<3,Y
        ldy #3
        ora (rY),y
        ; bB:6FC9 STA <<3,Y
        ldy #3
        sta (rY),y
        ; bB:6FCB DEC <tmpa2 ; 모두 채움
        dec z:tmpa2
        ; bB:6FCD BEQ bB_loc_6FDF
        beq bB_loc_6FDF
        ; bB:6FCF LEAY <-$18,Y
        tay
        sec
        lda z:rY
        sbc #24
        sta z:rY
        bcs L225_
        dec z:rY+1
L225_:
        tya
        ; bB:6FD2 BRA bB_loc_6F98
        jmp bB_loc_6F98
bB_loc_6FD4:
        ; bB:6FD4 LEAY <$18,Y
        tay
        clc
        lda z:rY
        adc #24
        sta z:rY
        bcc L226_
        inc z:rY+1
L226_:
        tya
        ; bB:6FD7 CMPY #$1660 ; 기록의 끝
        ldx z:rY+1
        cpx #$16
        bne L227_
        ldx z:rY
        cpx #$60
L227_:
        ; bB:6FDB BNE bB_loc_6F8D
        beq *+5
        jmp bB_loc_6F8D
        ; bB:6FDD CLRA  ; 자리 없음: 캐리 0
        cla
        clc
        ; bB:6FDE RTS
        rts
bB_loc_6FDF:
        ; bB:6FDF COMA
        eor #$FF
        sec
        ; bB:6FE0 RTS
        rts

; 검은색으로 페이드, 호출당 8색: 16 번 호출하면 모든 색 성분이 한 단계 낮아진다. 출력: 128 색이 모두 검은색이면 script_event = 1.
fade_step:
        ; bB:6FE1 CLR <script_event
        stz z:script_event
        ; bB:6FE3 LDU fade_ptr
        ldx a:fade_ptr+1
        stx z:rU
        ldx a:fade_ptr
        stx z:rU+1
        ; bB:6FE6 LEAY <$10,U ; 이번 몫의 끝: 8색
        clc
        lda z:rU
        adc #<(16)
        sta z:rY
        lda z:rU+1
        adc #>(16)
        sta z:rY+1
        ; bB:6FE9 STY <tmpa6
        ldx z:rY
        stx z:tmpa6+1
        ldx z:rY+1
        stx z:tmpa6
        ; bB:6FEC CMPU #$0C00 ; 첫 색: 새 훑기 시작
        ldx z:rU+1
        cpx #$0C
        bne L228_
        ldx z:rU
        cpx #$00
L228_:
        ; bB:6FF0 BNE bB_loc_6FF7
        bne bB_loc_6FF7
        ; bB:6FF2 LDA #$01
        lda #$01
        ; bB:6FF4 STA fade_all_black
        sta a:fade_all_black
bB_loc_6FF7:
        ; bB:6FF7 LDB ,U ; 하드웨어는 하위 바이트를 먼저 둠
        lda (rU)
        sta z:rB
        ; bB:6FF9 LDA <<1,U
        ldy #1
        lda (rU),y
        ; bB:6FFB BITA #$7C ; 파랑이 남았나? b10-14
        bit #$7C
        ; bB:6FFD BEQ bB_loc_7002
        beq bB_loc_7002
        ; bB:6FFF SUBD #$0400
        tax
        sec
        lda z:rB
        sbc #$00
        sta z:rB
        txa
        sbc #$04
bB_loc_7002:
        ; bB:7002 BITA #$03 ; 초록이 남았나? b5-9는 두 바이트에 걸쳐 있음
        bit #$03
        ; bB:7004 BNE bB_loc_700A
        bne bB_loc_700A
        ; bB:7006 BITB #$E0
        tax
        lda z:rB
        and #$E0
        sax
        ; bB:7008 BEQ bB_loc_700D
        beq bB_loc_700D
bB_loc_700A:
        ; bB:700A SUBD #$0020
        tax
        sec
        lda z:rB
        sbc #$20
        sta z:rB
        txa
        sbc #$00
bB_loc_700D:
        ; bB:700D BITB #$1F ; 빨강이 남았나? b0-4
        tax
        lda z:rB
        and #$1F
        sax
        ; bB:700F BEQ bB_loc_7014
        beq bB_loc_7014
        ; bB:7011 SUBD #$0001
        tax
        sec
        lda z:rB
        sbc #$01
        sta z:rB
        txa
        sbc #$00
bB_loc_7014:
        ; bB:7014 STB ,U+ ; 다시 써 넣는다
        tax
        lda z:rB
        sta (rU)
        sax
        inc z:rU
        bne L229_
        inc z:rU+1
L229_:
        ; bB:7016 STA ,U+
        sta (rU)
        inc z:rU
        bne L230_
        inc z:rU+1
L230_:
        ; bB:7018 CMPD #$0000 ; 아직 검은색 아님: 한 번 더 훑어야 함
        cmp #$00
        bne L231_
        ldx z:rB
        cpx #$00
L231_:
        ; bB:701C BEQ bB_loc_7021
        beq bB_loc_7021
        ; bB:701E CLR fade_all_black
        stz a:fade_all_black
bB_loc_7021:
        ; bB:7021 CMPU <tmpa6
        ldx z:rU+1
        cpx z:tmpa6
        bne L232_
        ldx z:rU
        cpx z:tmpa6+1
L232_:
        ; bB:7024 BCS bB_loc_6FF7
        bcc bB_loc_6FF7
        ; bB:7026 STU fade_ptr
        ldx z:rU
        stx a:fade_ptr+1
        ldx z:rU+1
        stx a:fade_ptr
        ; bB:7029 CMPU #$0D00 ; 팔레트의 끝
        ldx z:rU+1
        cpx #$0D
        bne L233_
        ldx z:rU
        cpx #$00
L233_:
        ; bB:702D BNE bB_loc_703A
        bne bB_loc_703A
        ; bB:702F LDU #PALETTE ; 다음에는 처음부터
        ldx #<(PALETTE)
        stx z:rU
        ldx #>(PALETTE)
        stx z:rU+1
        ; bB:7032 STU fade_ptr
        ldx z:rU
        stx a:fade_ptr+1
        ldx z:rU+1
        stx a:fade_ptr
        ; bB:7035 LDA fade_all_black ; 훑기 전체의 결과
        lda a:fade_all_black
        ; bB:7038 STA <script_event
        sta z:script_event
bB_loc_703A:
        ; bB:703A RTS
        rts

; 표적 +$1E 를 향하는 부호 있는 워드 두 개, 가까울수록 크다: +6은 -$0C 축, +$12 는 -$0A 축. 호출한 쪽은 가속도로 쓴다.
en_speed_to_target:
        ; bB:71A3 LDY <$1E,X ; 표적
        ldy #30
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; bB:71A7 CLR <tmpa4
        stz z:tmpa4
        ; bB:71A9 LDA <<-$0C,X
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
        ; bB:71AB SUBA <<-$0C,Y ; -$0C 축의 거리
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
        ; bB:71AD BCC bB_loc_71B2
        bcs bB_loc_71B2
        ; bB:71AF NEGA
        eor #$FF
        inc a
        ; bB:71B0 INC <tmpa4 ; 표적의 좌표가 더 큼
        inc z:tmpa4
bB_loc_71B2:
        ; bB:71B2 STA <tmpa6
        sta z:tmpa6
        ; bB:71B4 CLR <tmpa5
        stz z:tmpa5
        ; bB:71B6 LDB <<-$0A,X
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
        ; bB:71B8 SUBB <<-$0A,Y ; -$0A 축의 거리
        tax
        clc
        lda z:rY
        adc #<(-10)
        sta z:rP
        lda z:rY+1
        adc #>(-10)
        sta z:rP+1
        txa
        tax
        lda z:rB
        sec
        sbc (rP)
        sta z:rB
        sax
        ; bB:71BA BCC bB_loc_71BF
        bcs bB_loc_71BF
        ; bB:71BC INC <tmpa5 ; 표적의 좌표가 더 큼
        inc z:tmpa5
        ; bB:71BE NEGB
        tax
        lda z:rB
        eor #$FF
        inc a
        sta z:rB
        sax
bB_loc_71BF:
        ; bB:71BF STB <tmp_a7
        ldx z:rB
        stx z:tmp_a7
        ; bB:71C1 LDU #pull_table ; 두 거리로 찾는 표, 16 픽셀 단위
        ldx #<(pull_table)
        stx z:rU
        ldx #>(pull_table)
        stx z:rU+1
        ; bB:71C4 ANDA #$F0 ; 자기 축 = 인덱스의 상위 절반
        and #$F0
        ; bB:71C6 LSRB
        lsr z:rB
        ; bB:71C7 LSRB
        lsr z:rB
        ; bB:71C8 LSRB
        lsr z:rB
        ; bB:71C9 LSRB
        lsr z:rB
        ; bB:71CA STB <tmpa0
        ldx z:rB
        stx z:tmpa0
        ; bB:71CC ADDA <tmpa0 ; 다른 축 = 하위 절반
        clc
        adc z:tmpa0
        ; bB:71CE TFR A,B
        sta z:rB
        ; bB:71D0 CLRA
        cla
        ; bB:71D1 LSLB  ; 워드
        asl z:rB
        ; bB:71D2 ROLA
        rol a
        ; bB:71D3 LDD D,U
        tax
        clc
        lda z:rB
        adc z:rU
        sta z:rP
        txa
        adc z:rU+1
        sta z:rP+1
        txa
        lda (rP)
        tax
        ldy #1
        lda (rP),y
        sta z:rB
        txa
        ; bB:71D5 TST <tmpa4 ; 표의 값은 양수
        ldx z:tmpa4
        ; bB:71D7 BNE bB_loc_71DE
        bne bB_loc_71DE
        ; bB:71D9 COMA  ; 표적의 좌표가 더 작음: 음수
        eor #$FF
        ; bB:71DA COMB
        tax
        lda z:rB
        eor #$FF
        sta z:rB
        sax
        ; bB:71DB ADDD #$0001
        tax
        clc
        lda z:rB
        adc #$01
        sta z:rB
        txa
        adc #$00
bB_loc_71DE:
        ; bB:71DE STD <<6,X ; -$0C 축의 결과
        ldy #6
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; bB:71E0 LDA <tmp_a7 ; 두 거리를 맞바꾸어 같은 표
        lda z:tmp_a7
        ; bB:71E2 LDB <tmpa6
        ldx z:tmpa6
        stx z:rB
        ; bB:71E4 ANDA #$F0
        and #$F0
        ; bB:71E6 LSRB  ; 이번에는 다른 거리가 하위 절반
        lsr z:rB
        ; bB:71E7 LSRB
        lsr z:rB
        ; bB:71E8 LSRB
        lsr z:rB
        ; bB:71E9 LSRB
        lsr z:rB
        ; bB:71EA STB <tmpa0
        ldx z:rB
        stx z:tmpa0
        ; bB:71EC ADDA <tmpa0
        clc
        adc z:tmpa0
        ; bB:71EE TFR A,B
        sta z:rB
        ; bB:71F0 CLRA
        cla
        ; bB:71F1 LSLB  ; 워드
        asl z:rB
        ; bB:71F2 ROLA
        rol a
        ; bB:71F3 LDD D,U
        tax
        clc
        lda z:rB
        adc z:rU
        sta z:rP
        txa
        adc z:rU+1
        sta z:rP+1
        txa
        lda (rP)
        tax
        ldy #1
        lda (rP),y
        sta z:rB
        txa
        ; bB:71F5 TST <tmpa5
        ldx z:tmpa5
        ; bB:71F7 BNE bB_loc_71FE
        bne bB_loc_71FE
        ; bB:71F9 COMA  ; 음수
        eor #$FF
        ; bB:71FA COMB
        tax
        lda z:rB
        eor #$FF
        sta z:rB
        sax
        ; bB:71FB ADDD #$0001
        tax
        clc
        lda z:rB
        adc #$01
        sta z:rB
        txa
        adc #$00
bB_loc_71FE:
        ; bB:71FE STD <$12,X ; -$0A 축의 결과
        ldy #18
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; bB:7201 RTS
        rts
