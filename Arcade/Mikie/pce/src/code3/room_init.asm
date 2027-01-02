; CODE3: 아케이드 코드 78FB - 7BAA 를 옮긴 것(원본: src/main/room_init.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- room3_init: 방 3(계단으로 이어진 층 구조)의 초기 배치
; obj16에 고정 그림 하나, obj13에 추격자 하나를 놓는다. 추격자의 나머지는 방 1과 같은 코드(hall_chaser_init)가 정한다.
room3_init:
        ; 78FB LDU #room3_prop16 ; 고정 그림(obj16)의 견본
        ldx #<(room3_prop16)
        stx z:rU
        ldx #>(room3_prop16)
        stx z:rU+1
        ; 78FE LDX #obj16_on
        ldx #<(obj16_on)
        stx z:rX
        ldx #>(obj16_on)
        stx z:rX+1
        ; 7901 JSR load_object ; 견본을 객체로 복사
        jsr load_object
        ; 7904 LDX #obj13_ix ; 추격자 obj13
        ldx #<(obj13_ix)
        stx z:rX
        ldx #>(obj13_ix)
        stx z:rX+1
        ; 7907 INC <<-$10,X ; 첫째 스프라이트 켜기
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
        ; 7909 INC <$18,X ; 둘째 스프라이트 켜기
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; 790C LDA <entry_y ; 들어온 문의 y를 기준으로
        lda a:entry_y
        ; 790E SUBA #$0C ; 문보다 $0C 아래(값이 작을수록 화면 아래)
        sec
        sbc #$0C
        ; 7910 STA <<-$0A,X ; 첫째 스프라이트의 y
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
        ; 7912 ADDA #$10 ; 둘째 스프라이트는 16픽셀 위
        clc
        adc #$10
        ; 7914 STA <$1E,X ; 둘째 스프라이트의 y
        ldy #30
        sta (rX),y
        ; 7917 LDA #$E0 ; 일단 오른쪽 끝에 둔다. 곧 $D5B5 표의 값으로 바뀐다
        lda #$E0
        ; 7919 STA <<-$0C,X ; 첫째 스프라이트의 x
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
        ; 791B STA <$1C,X
        ldy #28
        sta (rX),y
        ; 791E JMP hall_chaser_init ; 속도, 시작 x, 애니메이션은 방 1과 함께 처리
        jmp hall_chaser_init

; ---- room4_init: 방 4의 초기 배치
; 가로 2장짜리 고정 물체 5개(obj5-obj8, obj14)와 추격자 둘(obj9, obj13)을 놓고, 세 곳의 남은 개수를 채운다.
room4_init:
        ; 7921 LDU #room4_props ; 물체 5개의 좌표 (x1, y1, x2, y2)
        ldx #<(room4_props)
        stx z:rU
        ldx #>(room4_props)
        stx z:rU+1
        ; 7924 LDA #$05 ; 물체 5개
        lda #$05
        ; 7926 STA <tmp_50
        sta a:tmp_50
loc_7928:
        ; 7928 LDX #room4_prop_objs ; 어느 객체 칸을 쓸지 정한 포인터 표
        ldx #<(room4_prop_objs)
        stx z:rX
        ldx #>(room4_prop_objs)
        stx z:rX+1
        ; 792B LDA #$05 ; 5 - 남은 수 = 몇 번째 물체인지
        lda #$05
        ; 792D SUBA <tmp_50
        sec
        sbc a:tmp_50
        ; 792F LSLA
        asl a
        ; 7930 LDX A,X ; X = 그 객체의 +$10
        tay
        lda (rX),y
        sta z:rT
        iny
        lda (rX),y
        sta z:rX
        lda z:rT
        sta z:rX+1
        ; 7932 LDD ,U++ ; 첫째 스프라이트 좌표
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L218_
        inc z:rU+1
L218_:
        inc z:rU
        bne L219_
        inc z:rU+1
L219_:
        ; 7934 STA <<-$0C,X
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
        ; 7936 STB <<-$0A,X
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
        ; 7938 LDD ,U++ ; 둘째 스프라이트 좌표 (첫째의 오른쪽 16픽셀)
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L220_
        inc z:rU+1
L220_:
        inc z:rU
        bne L221_
        inc z:rU+1
L221_:
        ; 793A STA <$1C,X
        ldy #28
        sta (rX),y
        ; 793D STB <$1E,X
        lda z:rB
        ldy #30
        sta (rX),y
        ; 7940 LDA #$30 ; 속성 $30
        lda #$30
        ; 7942 STA <<-7,X
        tax
        clc
        lda z:rX
        adc #<(-7)
        sta z:rP
        lda z:rX+1
        adc #>(-7)
        sta z:rP+1
        txa
        sta (rP)
        ; 7944 STA <$21,X
        ldy #33
        sta (rX),y
        ; 7947 LDA #$E7 ; 두 장 모두 타일 $E7
        lda #$E7
        ; 7949 STA <<-8,X
        tax
        clc
        lda z:rX
        adc #<(-8)
        sta z:rP
        lda z:rX+1
        adc #>(-8)
        sta z:rP+1
        txa
        sta (rP)
        ; 794B STA <$20,X
        ldy #32
        sta (rX),y
        ; 794E INC <$18,X ; 둘째 스프라이트 켜기
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; 7951 INC <<-$10,X ; 첫째 스프라이트 켜기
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
        ; 7953 DEC <tmp_50 ; 다음 물체로
        dec a:tmp_50
        ; 7955 BNE loc_7928
        beq *+5
        jmp loc_7928
        ; 7957 LDX #obj9_on ; 추격자 1: obj9
        ldx #<(obj9_on)
        stx z:rX
        ldx #>(obj9_on)
        stx z:rX+1
        ; 795A LDB #$02 ; 속도 표에서 2번 줄
        ldx #$02
        stx z:rB
        ; 795C LDY #level_tbl_room4
        ldx #<(level_tbl_room4)
        stx z:rY
        ldx #>(level_tbl_room4)
        stx z:rY+1
        ; 7960 JSR level_param ; 난이도에 맞는 속도 번호를 B로 받는다
        jsr far_s_level_param
        ; 7963 ORB #$40 ; 애니메이션 표 2번($E0A9)을 쓰는 캐릭터
        lda z:rB
        ora #$40
        sta z:rB
        ; 7965 LDA #$01 ; +$26 = 1: 추적 방식 선택($AF8C에서 검사)
        lda #$01
        ; 7967 STD <$26,X ; +$26과 +$27을 함께 저장
        ldy #38
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; 796A LDU #room4_chaser9 ; 시작 위치와 모습
        ldx #<(room4_chaser9)
        stx z:rU
        ldx #>(room4_chaser9)
        stx z:rU+1
        ; 796D JSR load_object
        jsr load_object
        ; 7970 LDX #obj13_on ; 추격자 2: obj13
        ldx #<(obj13_on)
        stx z:rX
        ldx #>(obj13_on)
        stx z:rX+1
        ; 7973 LDB #$01 ; 속도 표에서 1번 줄
        ldx #$01
        stx z:rB
        ; 7975 LDY #level_tbl_room4
        ldx #<(level_tbl_room4)
        stx z:rY
        ldx #>(level_tbl_room4)
        stx z:rY+1
        ; 7979 JSR level_param
        jsr far_s_level_param
        ; 797C LDA #$01 ; +$26 = 1
        lda #$01
        ; 797E ORB #$60 ; 애니메이션 표 3번($DE73)
        tax
        lda z:rB
        ora #$60
        sta z:rB
        sax
        ; 7980 STD <$26,X
        ldy #38
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; 7983 LDU #room4_chaser13 ; obj13의 견본
        ldx #<(room4_chaser13)
        stx z:rU
        ldx #>(room4_chaser13)
        stx z:rU+1
        ; 7986 JSR load_object
        jsr load_object
        ; 7989 LDA #$03 ; 처음에는 위를 본다
        lda #$03
        ; 798B STA obj13_dir
        sta a:obj13_dir
        ; 798E LDA <visits_stage4 ; 방 4를 지금까지 얼마나 했는지에 따라
        lda a:visits_stage4
        ; 7990 CMPA #$02 ; 2 이상이면 아래 세 곳을 채우지 않는다
        cmp #$02
        ; 7992 BCC loc_799D
        bcs loc_799D

; ---- fill_three_stocks: 방 4, 5의 세 곳에 있는 남은 개수를 각각 3으로 채운다
; $2B0D-$2B0F는 $8A31 부근에서 0인지 검사되고, 방을 나갈 때($C385) 합계가 보너스 점수 표의 색인이 된다.
fill_three_stocks:
        ; 7994 LDD #$0303 ; 두 곳을 한 번에 3으로
        ldx #$03
        stx z:rB
        lda #$03
        ; 7997 STD item_stock0
        sta a:item_stock0
        ldx z:rB
        stx a:item_stock0+1
        ; 799A STA item_stock2 ; 나머지 한 곳도 3
        sta a:item_stock2
loc_799D:
        ; 799D RTS
        rts

; ---- room5_init: 방 5의 초기 배치
; 추격자 셋(obj9, obj13, obj10)과 고정 물체 다섯(obj5-obj8, obj14)을 놓는다.
room5_init:
        ; 799E LDX #obj9_on ; 추격자 1: obj9
        ldx #<(obj9_on)
        stx z:rX
        ldx #>(obj9_on)
        stx z:rX+1
        ; 79A1 LDB #$02 ; 속도 표에서 2번 줄
        ldx #$02
        stx z:rB
        ; 79A3 BSR set_room5_chaser_speed ; 속도와 애니메이션 종류
        jsr set_room5_chaser_speed
        ; 79A5 LDU #room5_chaser9 ; 시작 위치와 모습
        ldx #<(room5_chaser9)
        stx z:rU
        ldx #>(room5_chaser9)
        stx z:rU+1
        ; 79A8 JSR load_object
        jsr load_object
        ; 79AB LDX #obj13_on ; 추격자 2: obj13
        ldx #<(obj13_on)
        stx z:rX
        ldx #>(obj13_on)
        stx z:rX+1
        ; 79AE LDB #$01 ; 속도 표에서 1번 줄
        ldx #$01
        stx z:rB
        ; 79B0 BSR set_room5_chaser_speed
        jsr set_room5_chaser_speed
        ; 79B2 LDU #room5_chaser13 ; obj13의 견본
        ldx #<(room5_chaser13)
        stx z:rU
        ldx #>(room5_chaser13)
        stx z:rU+1
        ; 79B5 JSR load_object
        jsr load_object
        ; 79B8 TST <retry_flag ; 방을 처음부터 시작하는 때가 아니면
        ldx a:retry_flag
        ; 79BA BNE loc_79C1 ; 방향은 견본 그대로 둔다
        bne loc_79C1
        ; 79BC LDA #$03 ; 처음 시작이면 위를 본다
        lda #$03
        ; 79BE STA obj13_dir
        sta a:obj13_dir
loc_79C1:
        ; 79C1 LDA <visits_room5 ; 방 5의 진행 정도
        lda a:visits_room5
        ; 79C3 CMPA #$02 ; 2 미만일 때만
        cmp #$02
        ; 79C5 BCC loc_79C9
        bcs loc_79C9
        ; 79C7 BSR fill_three_stocks ; 세 곳에 3개씩 채운다
        jsr fill_three_stocks
loc_79C9:
        ; 79C9 LDX #obj10_on ; 추격자 3: obj10
        ldx #<(obj10_on)
        stx z:rX
        ldx #>(obj10_on)
        stx z:rX+1
        ; 79CC LDB #$04 ; 속도 표에서 4번 줄
        ldx #$04
        stx z:rB
        ; 79CE BSR set_room5_chaser_speed
        jsr set_room5_chaser_speed
        ; 79D0 LDU #room5_chaser10 ; obj10의 견본
        ldx #<(room5_chaser10)
        stx z:rU
        ldx #>(room5_chaser10)
        stx z:rU+1
        ; 79D3 JSR load_object
        jsr load_object
        ; 79D6 BRA loc_79E7 ; 이어서 고정 물체를 놓는다
        bra loc_79E7

; ---- set_room5_chaser_speed: 방 5 추격자의 +$26, +$27을 정한다
; 입력: X = 객체 시작, B = 속도 표($F08C)의 줄 번호
set_room5_chaser_speed:
        ; 79D8 LDY #level_tbl_room5
        ldx #<(level_tbl_room5)
        stx z:rY
        ldx #>(level_tbl_room5)
        stx z:rY+1
        ; 79DC JSR level_param ; 난이도에 맞는 속도 번호 -> B
        jsr far_s_level_param
        ; 79DF LDA #$01 ; +$26 = 1
        lda #$01
        ; 79E1 ORB #$40 ; 애니메이션 표 2번
        tax
        lda z:rB
        ora #$40
        sta z:rB
        sax
        ; 79E3 STD <$26,X ; +$26, +$27 저장
        ldy #38
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; 79E6 RTS
        rts
loc_79E7:
        ; 79E7 LDU #room5_props ; 고정 물체 5개의 좌표
        ldx #<(room5_props)
        stx z:rU
        ldx #>(room5_props)
        stx z:rU+1
        ; 79EA LDX #obj5_on ; 네 개는 obj5부터 연달아
        ldx #<(obj5_on)
        stx z:rX
        ldx #>(obj5_on)
        stx z:rX+1
        ; 79ED LDA #$04
        lda #$04
        ; 79EF BSR place_wide_props ; 네 개를 놓는다
        jsr place_wide_props
        ; 79F1 LDA #$01 ; 마지막 하나는
        lda #$01
        ; 79F3 LDX #obj14_on ; 떨어져 있는 obj14 칸에 놓고 끝낸다
        ldx #<(obj14_on)
        stx z:rX
        ldx #>(obj14_on)
        stx z:rX+1

; ---- place_wide_props: 좌우 대칭인 고정 물체를 A개 놓는다
; 입력: U = (x, y) 목록, X = 첫 객체의 시작, A = 개수. 같은 타일 $D3을 뒤집어 오른쪽 반쪽으로 쓴다.
place_wide_props:
        ; 79F6 STA <tmp_50 ; 남은 개수
        sta a:tmp_50
loc_79F8:
        ; 79F8 LDD ,U++ ; A = x, B = y
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L222_
        inc z:rU+1
L222_:
        inc z:rU
        bne L223_
        inc z:rU+1
L223_:
        ; 79FA STA ,X ; x가 0이 아니므로 그대로 사용 중 표시가 된다
        sta (rX)
        ; 79FC STA <$28,X ; 둘째 스프라이트도 켜기
        ldy #40
        sta (rX),y
        ; 79FF STA <<4,X
        ldy #4
        sta (rX),y
        ; 7A01 ADDA #$10 ; 오른쪽 반쪽은 16픽셀 옆
        clc
        adc #$10
        ; 7A03 STA <$2C,X
        ldy #44
        sta (rX),y
        ; 7A06 STB <<6,X ; 두 장의 y는 같다
        lda z:rB
        ldy #6
        sta (rX),y
        ; 7A08 STB <$2E,X
        lda z:rB
        ldy #46
        sta (rX),y
        ; 7A0B LDD #$D370 ; 타일 $D3, 속성 $70
        ldx #$70
        stx z:rB
        lda #$D3
        ; 7A0E STD <<8,X
        ldy #8
        sta (rX),y
        tax
        lda z:rB
        iny
        sta (rX),y
        sax
        ; 7A10 LDB #$50 ; 오른쪽은 속성 $50 (비트 5만 다르다)
        ldx #$50
        stx z:rB
        ; 7A12 STD <$30,X
        ldy #48
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; 7A15 LEAX <$38,X ; 다음 객체
        tay
        clc
        lda z:rX
        adc #56
        sta z:rX
        bcc L224_
        inc z:rX+1
L224_:
        tya
        ; 7A18 DEC <tmp_50 ; 개수만큼 되풀이
        dec a:tmp_50
        ; 7A1A BNE loc_79F8
        bne loc_79F8
        ; 7A1C RTS
        rts

; ---- room6_init: 방 6의 초기 배치
; 고정 물체 여섯(obj4-obj9)과 추격자 셋(obj1-obj3)을 놓는다.
room6_init:
        ; 7A1D LDU #room6_props ; 고정 물체의 (x, y) 목록
        ldx #<(room6_props)
        stx z:rU
        ldx #>(room6_props)
        stx z:rU+1
        ; 7A20 LDX #obj4_ix ; obj4부터
        ldx #<(obj4_ix)
        stx z:rX
        ldx #>(obj4_ix)
        stx z:rX+1
        ; 7A23 LDA #$06 ; 여섯 개
        lda #$06
        ; 7A25 STA <tmp_50
        sta a:tmp_50
loc_7A27:
        ; 7A27 BSR place_room6_prop ; 하나 놓고
        jsr place_room6_prop
        ; 7A29 LEAX <$38,X ; 다음 객체로
        tay
        clc
        lda z:rX
        adc #56
        sta z:rX
        bcc L225_
        inc z:rX+1
L225_:
        tya
        ; 7A2C DEC <tmp_50
        dec a:tmp_50
        ; 7A2E BNE loc_7A27
        bne loc_7A27
        ; 7A30 LDX #obj1_on ; 추격자 1: obj1
        ldx #<(obj1_on)
        stx z:rX
        ldx #>(obj1_on)
        stx z:rX+1
        ; 7A33 LDB #$02 ; 속도 표에서 2번 줄
        ldx #$02
        stx z:rB
        ; 7A35 LDY #level_tbl_room4
        ldx #<(level_tbl_room4)
        stx z:rY
        ldx #>(level_tbl_room4)
        stx z:rY+1
        ; 7A39 JSR level_param ; 난이도에 맞는 속도 번호
        jsr far_s_level_param
        ; 7A3C ORB #$A0 ; 애니메이션 표 5번($E12D)
        lda z:rB
        ora #$A0
        sta z:rB
        ; 7A3E CLRA  ; +$26 = 0
        cla
        ; 7A3F STD <$26,X
        ldy #38
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; 7A42 LDU #room6_chaser1 ; 시작 위치와 모습
        ldx #<(room6_chaser1)
        stx z:rU
        ldx #>(room6_chaser1)
        stx z:rU+1
        ; 7A45 JSR load_object
        jsr load_object
        ; 7A48 LDX #obj2_on ; 추격자 2: obj2
        ldx #<(obj2_on)
        stx z:rX
        ldx #>(obj2_on)
        stx z:rX+1
        ; 7A4B LDB #$01 ; 속도 표에서 1번 줄
        ldx #$01
        stx z:rB
        ; 7A4D LDY #level_tbl_room4
        ldx #<(level_tbl_room4)
        stx z:rY
        ldx #>(level_tbl_room4)
        stx z:rY+1
        ; 7A51 JSR level_param
        jsr far_s_level_param
        ; 7A54 CLRA  ; +$26 = 0
        cla
        ; 7A55 ORB #$A0 ; 애니메이션 표 5번
        tax
        lda z:rB
        ora #$A0
        sta z:rB
        sax
        ; 7A57 STD <$26,X
        ldy #38
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; 7A5A LDU #room6_chaser2 ; obj2의 견본
        ldx #<(room6_chaser2)
        stx z:rU
        ldx #>(room6_chaser2)
        stx z:rU+1
        ; 7A5D JSR load_object
        jsr load_object
        ; 7A60 LDX #obj3_on ; 추격자 3: obj3
        ldx #<(obj3_on)
        stx z:rX
        ldx #>(obj3_on)
        stx z:rX+1
        ; 7A63 LDB #$01 ; 속도 표에서 1번 줄
        ldx #$01
        stx z:rB
        ; 7A65 LDY #level_tbl_room4
        ldx #<(level_tbl_room4)
        stx z:rY
        ldx #>(level_tbl_room4)
        stx z:rY+1
        ; 7A69 JSR level_param
        jsr far_s_level_param
        ; 7A6C LDA #$01 ; 셋 중 이것만 +$26 = 1
        lda #$01
        ; 7A6E ORB #$A0 ; 애니메이션 표 5번
        tax
        lda z:rB
        ora #$A0
        sta z:rB
        sax
        ; 7A70 STD <$26,X
        ldy #38
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; 7A73 LDU #room6_chaser3 ; obj3의 견본
        ldx #<(room6_chaser3)
        stx z:rU
        ldx #>(room6_chaser3)
        stx z:rU+1
        ; 7A76 JSR load_object
        jsr load_object
        ; 7A79 RTS
        rts

; ---- place_room6_prop: 방 6의 고정 물체 하나를 놓는다 (X = 객체+$10, U = 좌표)
place_room6_prop:
        ; 7A7A LDD ,U++ ; A = x, B = y
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        inc z:rU
        bne L226_
        inc z:rU+1
L226_:
        inc z:rU
        bne L227_
        inc z:rU+1
L227_:
        ; 7A7C STA <<-$10,X ; x를 그대로 사용 중 표시로 쓴다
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
        ; 7A7E STA <$18,X
        ldy #24
        sta (rX),y
        ; 7A81 STA <<-$0C,X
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
        ; 7A83 ADDA #$10 ; 오른쪽 반쪽은 16픽셀 옆
        clc
        adc #$10
        ; 7A85 STA <$1C,X
        ldy #28
        sta (rX),y
        ; 7A88 STB <<-$0A,X ; 두 장의 y는 같다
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
        ; 7A8A STB <$1E,X
        lda z:rB
        ldy #30
        sta (rX),y
        ; 7A8D LDD #$F470 ; 타일 $F4, 속성 $70
        ldx #$70
        stx z:rB
        lda #$F4
        ; 7A90 STD <<-8,X
        tax
        clc
        lda z:rX
        adc #<(-8)
        sta z:rP
        lda z:rX+1
        adc #>(-8)
        sta z:rP+1
        txa
        sta (rP)
        tax
        lda z:rB
        ldy #1
        sta (rP),y
        sax
        ; 7A92 LDB #$50 ; 오른쪽 반쪽은 속성 $50으로 뒤집는다
        ldx #$50
        stx z:rB
        ; 7A94 STD <$20,X
        ldy #32
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; 7A97 RTS
        rts

; ---- player_room_init: 방을 시작할 때 문 표와 주인공을 준비한다
; 시작 위치는 세 가지다. (1) 방 0을 처음부터 시작: 7번 자리에 앉은 채. (2) 계단 방(1, 3)이거나 다른 방에서
; 걸어 들어온 때(retry_flag가 0이 아님): $D641 표의 문 앞. (3) 그 밖의 방을 다시 시작: 기억해 둔 문 앞(entry_x, entry_y).
player_room_init:
        ; 7A98 JSR init_door_table ; 문 22개의 표를 만든다
        jsr init_door_table
        ; 7A9B CLR <stage_ready ; 등장 연출이 아직 끝나지 않음
        stz a:stage_ready
        ; 7A9D LDB #$05 ; 속도 번호 5 = 기본 속도
        ldx #$05
        stx z:rB
        ; 7A9F LDA <obj11_joined ; ? obj11이 따라다니는 상태인가 (obj11_joined는 $98AD에서 켜진다)
        lda a:obj11_joined
        ; 7AA1 BEQ loc_7AB0
        beq loc_7AB0
        ; 7AA3 LDB #$04 ; 그렇다면 속도 번호 4 = 15/16 배로 조금 느리게
        ldx #$04
        stx z:rB
        ; 7AA5 LDA #$01 ; 두 스프라이트 모두 켠다
        lda #$01
        ; 7AA7 STA obj11_on ; obj11을 다시 켠다
        sta a:obj11_on
        ; 7AAA STA obj11_on2
        sta a:obj11_on2
        ; 7AAD CLR obj11_dir ; obj11은 오른쪽을 본다
        stz a:obj11_dir
loc_7AB0:
        ; 7AB0 STB obj0_speed ; 주인공의 속도 번호
        ldx z:rB
        stx a:obj0_speed
        ; 7AB3 LDX #obj0_on
        ldx #<(obj0_on)
        stx z:rX
        ldx #>(obj0_on)
        stx z:rX+1
        ; 7AB6 LDU #player_template ; 주인공 견본(앉아 있는 모습)
        ldx #<(player_template)
        stx z:rU
        ldx #>(player_template)
        stx z:rU+1
        ; 7AB9 LBSR load_object
        jsr load_object
        ; 7ABC TST <stage ; 자리가 있는 방 0만
        ldx a:stage
        ; 7ABE BNE loc_7AC9
        bne loc_7AC9
        ; 7AC0 LDX #obj14_on ; 빈 의자 그림(obj14)을
        ldx #<(obj14_on)
        stx z:rX
        ldx #>(obj14_on)
        stx z:rX+1
        ; 7AC3 LDU #chair_template ; 7번 자리에 준비한다
        ldx #<(chair_template)
        stx z:rU
        ldx #>(chair_template)
        stx z:rU+1
        ; 7AC6 LBSR load_sprite ; 둘째 스프라이트 없이 좌표와 타일만
        jsr load_sprite
loc_7AC9:
        ; 7AC9 LDX #obj0_ix ; 이제부터 X = 주인공+$10
        ldx #<(obj0_ix)
        stx z:rX
        ldx #>(obj0_ix)
        stx z:rX+1
        ; 7ACC LDD #$441B ; 7번 자리의 좌표 (x $44, y $1B)
        ldx #$1B
        stx z:rB
        lda #$44
        ; 7ACF STD <<$0E,X ; 마지막으로 앉은 자리의 좌표
        ldy #14
        sta (rX),y
        tax
        lda z:rB
        iny
        sta (rX),y
        sax
        ; 7AD1 STD <$12,X
        ldy #18
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; 7AD4 LDA #$07 ; ? 자리 번호 7
        lda #$07
        ; 7AD6 STA <$14,X
        ldy #20
        sta (rX),y
        ; 7AD9 LDA <retry_flag ; 이미 진행 중에 옮겨 온 방이면
        lda a:retry_flag
        ; 7ADB BNE loc_7B21 ; 문 앞에서 시작
        beq *+5
        jmp loc_7B21
        ; 7ADD LDA <stage ; 처음부터 시작하는 경우
        lda a:stage
        ; 7ADF CMPA #$01 ; 계단 방 1은
        cmp #$01
        ; 7AE1 BEQ loc_7B21 ; 항상 문 앞에서 시작
        bne *+5
        jmp loc_7B21
        ; 7AE3 CMPA #$03
        cmp #$03
        ; 7AE5 BEQ loc_7B21 ; 계단 방 3도 마찬가지
        bne *+5
        jmp loc_7B21
        ; 7AE7 CMPA #$00
        cmp #$00
        ; 7AE9 BNE loc_7AFD ; 방 2, 4, 5, 6은 기억해 둔 문 앞에서
        bne loc_7AFD
        ; 7AEB LDA #$01 ; 방 0: 상태 1 = 자리에 있음
        lda #$01
        ; 7AED STA <<-$0F,X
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
        ; 7AEF LDA #$05 ; 비트 0 = 앉음, 비트 2 = 자리 앞 구역 안
        lda #$05
        ; 7AF1 STA <<2,X
        ldy #2
        sta (rX),y
        ; 7AF3 LDD #seat_row3 ; 7번 자리의 구역 기록
        ldx #<(seat_row3)
        stx z:rB
        lda #>(seat_row3)
        ; 7AF6 STD <<4,X
        ldy #4
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; 7AF8 LDA #$1E ; 일어설 때 돌아갈 y
        lda #$1E
        ; 7AFA STA <<$0D,X
        ldy #13
        sta (rX),y
        ; 7AFC RTS
        rts
loc_7AFD:
        ; 7AFD LDB #$01 ; 화면 아래쪽을 보고
        ldx #$01
        stx z:rB
        ; 7AFF STB <<-3,X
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
        ; 7B01 LDU #anim_player ; 걷는 모습
        ldx #<(anim_player)
        stx z:rU
        ldx #>(anim_player)
        stx z:rU+1
        ; 7B04 JSR anim_set
        jsr far_s_anim_set
        ; 7B07 JSR set_dir_velocity ; 방향에 맞는 속도를 정한다
        jsr far_s_set_dir_velocity
        ; 7B0A JSR stub_8729 ; 빈 루틴 (아무 일도 하지 않음)
        jsr stub_8729
        ; 7B0D JSR stub_8728 ; 이것도 빈 루틴
        jsr stub_8728
        ; 7B10 LDD <entry_x ; A = 문의 x, B = 문의 y (entry_x, entry_y)
        ldx a:entry_x+1
        stx z:rB
        lda a:entry_x
        ; 7B12 STA <<-$0C,X ; 두 스프라이트의 x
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
        ; 7B14 STA <$1C,X
        ldy #28
        sta (rX),y
        ; 7B17 SUBB #$0A ; 문보다 10픽셀 아래
        lda z:rB
        sec
        sbc #$0A
        sta z:rB
        ; 7B19 STB <<-$0A,X ; 첫째 스프라이트의 y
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
        ; 7B1B ADDB #$10 ; 둘째 스프라이트는 16픽셀 위
        lda z:rB
        clc
        adc #$10
        sta z:rB
        ; 7B1D STB <$1E,X
        lda z:rB
        ldy #30
        sta (rX),y
        ; 7B20 RTS
        rts
loc_7B21:
        ; 7B21 LDX #obj0_ix
        ldx #<(obj0_ix)
        stx z:rX
        ldx #>(obj0_ix)
        stx z:rX+1
        ; 7B24 LDA <entry_pos ; 어느 문으로 들어왔는지
        lda a:entry_pos
        ; 7B26 ANDA #$0F ; 하위 4비트만 위치 번호
        and #$0F
        ; 7B28 LDU #door_front_pos ; 문 앞 좌표 표, 항목은 (y, x)
        ldx #<(door_front_pos)
        stx z:rU
        ldx #>(door_front_pos)
        stx z:rU+1
        ; 7B2B LSLA
        asl a
        ; 7B2C LEAU A,U
        clx
        tay
        bpl L228_
        dex
L228_:
        clc
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        ; 7B2E LDD ,U ; A = y, B = x
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; 7B30 STB <<-$0C,X ; 첫째 스프라이트의 x
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        tax
        lda z:rB
        sta (rP)
        sax
        ; 7B32 STA <<-$0A,X ; 첫째 스프라이트의 y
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
        ; 7B34 ADDA #$10 ; 둘째 스프라이트는 16픽셀 위
        clc
        adc #$10
        ; 7B36 STB <$1C,X
        tax
        lda z:rB
        ldy #28
        sta (rX),y
        sax
        ; 7B39 STA <$1E,X
        ldy #30
        sta (rX),y
        ; 7B3C LDB #$01 ; 화면 아래쪽을 본다
        ldx #$01
        stx z:rB
        ; 7B3E STB <<-3,X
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
        ; 7B40 LDU #anim_player
        ldx #<(anim_player)
        stx z:rU
        ldx #>(anim_player)
        stx z:rU+1
        ; 7B43 JSR anim_set
        jsr far_s_anim_set
        ; 7B46 JSR set_dir_velocity ; 방향에 맞는 속도
        jsr far_s_set_dir_velocity
        ; 7B49 JSR stub_8729 ; 빈 루틴
        jsr stub_8729
        ; 7B4C JSR stub_8728
        jsr stub_8728
        ; 7B4F LDA <entry_zone ; 들어온 문이 있는 층의 구간 번호
        lda a:entry_zone
        ; 7B51 STA <<-$0E,X ; 계단 방에서 쓰는 구간 번호(+2)로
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
        ; 7B53 RTS
        rts

; ---- init_student_params: 방 0의 자리 9개(obj2-obj10)에 밀기 관련 수치를 넣는다
; 마친 바퀴 수(최대 2)로 $D5D1 표에서 4바이트 묶음 두 개를 고른다. 1번과 9번 자리만 둘째 묶음을 쓴다.
init_student_params:
        ; 7B54 LDX #obj2_ix ; 1번 자리의 학생부터
        ldx #<(obj2_ix)
        stx z:rX
        ldx #>(obj2_ix)
        stx z:rX+1
        ; 7B57 LDU #student_param_tbl
        ldx #<(student_param_tbl)
        stx z:rU
        ldx #>(student_param_tbl)
        stx z:rU+1
        ; 7B5A LDA <loops_done ; 바퀴를 많이 돌았을수록
        lda a:loops_done
        ; 7B5C CMPA #$02 ; 세 단계까지만
        cmp #$02
        ; 7B5E BLS loc_7B62
        bcc loc_7B62
        beq loc_7B62
        ; 7B60 LDA #$02
        lda #$02
loc_7B62:
        ; 7B62 LSLA  ; 2바이트 포인터 색인
        asl a
        ; 7B63 LDU A,U
        tay
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        ; 7B65 TFR U,Y ; Y = 이 단계의 수치 묶음
        ldx z:rU
        stx z:rY
        ldx z:rU+1
        stx z:rY+1
        ; 7B67 LDA #$09 ; 자리 9개
        lda #$09
        ; 7B69 STA <tmp_50
        sta a:tmp_50
loc_7B6B:
        ; 7B6B TFR Y,U ; 묶음의 처음으로 되돌리고
        ldx z:rY
        stx z:rU
        ldx z:rY+1
        stx z:rU+1
        ; 7B6D LDA <tmp_50
        lda a:tmp_50
        ; 7B6F CMPA #$09 ; 9가 남음 = 1번 자리
        cmp #$09
        ; 7B71 BEQ loc_7B77
        beq loc_7B77
        ; 7B73 CMPA #$01 ; 1이 남음 = 9번 자리
        cmp #$01
        ; 7B75 BNE loc_7B79
        bne loc_7B79
loc_7B77:
        ; 7B77 LEAU <<4,U ; 두 자리는 덜 밀리는 둘째 묶음
        tay
        clc
        lda z:rU
        adc #4
        sta z:rU
        bcc L229_
        inc z:rU+1
L229_:
        tya
loc_7B79:
        ; 7B79 LDD ,U ; 앞 두 바이트
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; 7B7B STA <<3,X ; +$13, +$14: 밀릴 때 한 프레임에 움직이는 양(8.8)
        ldy #3
        sta (rX),y
        ; 7B7D STB <<4,X
        lda z:rB
        ldy #4
        sta (rX),y
        ; 7B7F LDD <<2,U ; 나머지 두 바이트
        ldy #3
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; 7B81 STA <<$0D,X ; +$1D: 밀쳐진 뒤 쉬는 시간의 한도
        ldy #13
        sta (rX),y
        ; 7B83 STB <<$0F,X ; +$1F: 용도 미확인
        lda z:rB
        ldy #15
        sta (rX),y
        ; 7B85 LEAX <$38,X ; 다음 자리
        tay
        clc
        lda z:rX
        adc #56
        sta z:rX
        bcc L230_
        inc z:rX+1
L230_:
        tya
        ; 7B88 DEC <tmp_50
        dec a:tmp_50
        ; 7B8A BNE loc_7B6B
        bne loc_7B6B
        ; 7B8C RTS
        rts

; ---- init_door_table: 문 22개의 상태 표($3120, 8바이트씩)를 만든다
; +0 문 번호(1부터), +1 열림, +2 열린 뒤 지난 시간, +3 색 RAM 주소. 끝 표시는 마지막 바이트의 비트 7.
init_door_table:
        ; 7B8D LDX #door_slots ; 문 표
        ldx #<(door_slots)
        stx z:rX
        ldx #>(door_slots)
        stx z:rX+1
        ; 7B90 LDU #door_color_addr ; 문마다의 색 RAM 주소
        ldx #<(door_color_addr)
        stx z:rU
        ldx #>(door_color_addr)
        stx z:rU+1
        ; 7B93 LDD #$0080 ; A = 문 번호, B = 끝 표시 $80
        ldx #$80
        stx z:rB
        lda #$00
loc_7B96:
        ; 7B96 INCA  ; 번호는 1부터
        inc a
        ; 7B97 CMPA #$17 ; 22개를 다 했으면 끝
        cmp #$17
        ; 7B99 BEQ loc_7BA7
        beq loc_7BA7
        ; 7B9B LDY ,U++
        tax
        lda (rU)
        sta z:rY+1
        ldy #1
        lda (rU),y
        sta z:rY
        sax
        inc z:rU
        bne L231_
        inc z:rU+1
L231_:
        inc z:rU
        bne L232_
        inc z:rU+1
L232_:
        ; 7B9E STY <<3,X ; 문이 그려진 위치
        tax
        lda z:rY+1
        ldy #3
        sta (rX),y
        lda z:rY
        iny
        sta (rX),y
        txa
        ; 7BA1 STA ,X ; 문 번호 저장
        sta (rX)
        ; 7BA3 LEAX <<8,X ; 8바이트씩
        tay
        clc
        lda z:rX
        adc #8
        sta z:rX
        bcc L233_
        inc z:rX+1
L233_:
        tya
        ; 7BA5 BRA loc_7B96
        bra loc_7B96
loc_7BA7:
        ; 7BA7 STB door_tbl_end ; 마지막 항목의 +7에 끝 표시
        ldx z:rB
        stx a:door_tbl_end
        ; 7BAA RTS
        rts
