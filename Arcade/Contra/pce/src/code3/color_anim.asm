; CODE3: 아케이드 코드 C9AC - CD00 를 옮긴 것(원본: src/main/color_anim.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 팔레트 애니메이션을 시작한다. 입력: U = 뱅크 B의 포인터 목록, B = 포인터 수. X는 유지.
; 각 포인터가 가리키는 것: 채널(b5 = 칩, b0-4 = 색), 이어서 프레임 + 색 항목들, 그다음 0, 플래그, 다음 항목의 포인터.
color_anim_start:
        ; C9AC PSHS X
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ; C9AE STA <saved_a
        sta z:saved_a
        ; C9B0 LDA #$0B
        lda #$0B
        ; C9B2 STA IO_BANKSWITCH ; 목록은 뱅크 B에 있다
        jsr setbank
        ; C9B5 LDA <saved_a
        lda z:saved_a
        ; C9B7 STB <tmpa2 ; 남은 포인터 수
        ldx z:rB
        stx z:tmpa2
loc_C9B9:
        ; C9B9 STU <tmpac ; 포인터 목록 안의 위치
        ldx z:rU
        stx z:tmpac+1
        ldx z:rU+1
        stx z:tmpac
        ; C9BB LDX #color_anim_tab ; color_anim_tab
        ldx #<(color_anim_tab)
        stx z:rX
        ldx #>(color_anim_tab)
        stx z:rX+1
        ; C9BE LDU ,U ; 애니메이션 하나
        lda (rU)
        sta z:rT
        ldy #1
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        ; C9C0 LDY #ctrl6_shadow_ptrs
        ldx #<(ctrl6_shadow_ptrs)
        stx z:rY
        ldx #>(ctrl6_shadow_ptrs)
        stx z:rY+1
        ; C9C4 LDB ,U
        lda (rU)
        sta z:rB
        ; C9C6 ANDB #$20 ; b5가 칩을 고른다
        lda z:rB
        and #$20
        sta z:rB
        ; C9C8 LSRB
        lsr z:rB
        ; C9C9 LSRB
        lsr z:rB
        ; C9CA LSRB
        lsr z:rB
        ; C9CB LSRB  ; $00 또는 $02: 워드 인덱스
        lsr z:rB
        ; C9CC LDB [B,Y] ; 그 칩의 제어 레지스터 6의 섀도
        tax
        ldy z:rB
        lda (rY),y
        sta z:rP+1
        iny
        lda (rY),y
        sta z:rP
        txa
        lda (rP)
        sta z:rB
        ; C9CE ANDB #$30 ; 사용 중인 팔레트 뱅크
        lda z:rB
        and #$30
        sta z:rB
        ; C9D0 LSRB
        lsr z:rB
        ; C9D1 LSRB
        lsr z:rB
        ; C9D2 LSRB  ; 뱅크 * 2
        lsr z:rB
        ; C9D3 LDY #color_anim_palettes
        ldx #<(color_anim_palettes)
        stx z:rY
        ldx #>(color_anim_palettes)
        stx z:rY+1
        ; C9D7 LDY B,Y ; 그 뱅크의 팔레트 RAM, 32 색
        ldy z:rB
        lda (rY),y
        sta z:rT
        iny
        lda (rY),y
        sta z:rY
        lda z:rT
        sta z:rY+1
        ; C9DA LDB ,U
        lda (rU)
        sta z:rB
        ; C9DC ANDB #$1F ; 뱅크 안의 색 번호
        lda z:rB
        and #$1F
        sta z:rB
        ; C9DE LSLB  ; 색마다 2바이트
        asl z:rB
        ; C9DF LEAY B,Y
        lda z:rB
        clx
        tay
        bpl L503_
        dex
L503_:
        clc
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        ; C9E1 LDB <<2,U ; ROM은 상위 바이트가 먼저, 팔레트 RAM은 하위 바이트가 먼저
        ldy #2
        lda (rU),y
        sta z:rB
        ; C9E3 LDA <<3,U
        ldy #3
        lda (rU),y
        ; C9E5 STD ,Y ; 첫 색을 표시
        sta (rY)
        lda z:rB
        ldy #1
        sta (rY),y
        ; C9E7 LDA ,U
        lda (rU)
        ; C9E9 LDB #$03 ; 채널 기록마다 3바이트
        ldx #$03
        stx z:rB
        ; C9EB MUL
        jsr mul8
        ; C9EC LEAX D,X
        php
        tax
        clc
        lda z:rB
        adc z:rX
        sta z:rX
        txa
        adc z:rX+1
        sta z:rX+1
        plp
        ; C9EE LDA <<1,U ; 첫 색의 프레임 수
        ldy #1
        lda (rU),y
        ; C9F0 STA ,X
        sta (rX)
        ; C9F2 LEAU <<4,U ; 스크립트의 다음 항목
        php
        tay
        clc
        lda z:rU
        adc #4
        sta z:rU
        bcc L504_
        inc z:rU+1
L504_:
        tya
        plp
        ; C9F4 STU <<1,X
        tax
        lda z:rU+1
        ldy #1
        sta (rX),y
        lda z:rU
        iny
        sta (rX),y
        txa
        ; C9F6 LDU <tmpac
        ldx z:tmpac+1
        stx z:rU
        ldx z:tmpac
        stx z:rU+1
        ; C9F8 LEAU <<2,U ; 다음 포인터
        inc z:rU
        bne L505_
        inc z:rU+1
L505_:
        inc z:rU
        bne L506_
        inc z:rU+1
L506_:
        ; C9FA DEC <tmpa2
        dec z:tmpa2
        ; C9FC BNE loc_C9B9
        beq *+5
        jmp loc_C9B9
        ; C9FE PULS X,PC
        plx
        stx z:rX+1
        plx
        stx z:rX
        rts

; 팔레트 애니메이션 채널 64 개를 모두 끈다.
color_anim_stop_all:
        ; CA63 LDX #color_anim_tab
        ldx #<(color_anim_tab)
        stx z:rX
        ldx #>(color_anim_tab)
        stx z:rX+1
        ; CA66 LDB #$40 ; 채널 64개
        ldx #$40
        stx z:rB
        ; CA68 CLRA
        cla
loc_CA69:
        ; CA69 STA ,X ; 0프레임 = 꺼짐
        sta (rX)
        ; CA6B LEAX <<3,X
        tay
        clc
        lda z:rX
        adc #3
        sta z:rX
        bcc L511_
        inc z:rX+1
L511_:
        tya
        ; CA6D DECB
        dec z:rB
        ; CA6E BNE loc_CA69
        bne loc_CA69
        ; CA70 RTS
        rts

; 기지 스테이지: 기지의 지도를 칩 2의 타일로 그리고 현재 방의 표지(적 종류 $0F, 슬롯 $1AE0)를 만든다.
base_map_draw:
        ; CB33 STA <saved_a
        bra cf_CB66
cf_CB66:
        ; CB66 LDX #enemies_chip1 ; 표지, 칩 1 풀의 첫 슬롯
        ldx #<(enemies_chip1)
        stx z:rX
        ldx #>(enemies_chip1)
        stx z:rX+1
        ; CB69 LDA #$03 ; 사용 중, 스프라이트 있음
        lda #$03
        ; CB6B STA <<-$10,X ; 상태 바이트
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
        ; CB6D LDA #$01
        lda #$01
        ; CB6F STA <<8,X ; 둘째 슬롯은 변수용으로 예약, 그리지 않음
        ldy #8
        sta (rX),y
        ; CB71 LDD #$0F00 ; 종류 $0F, 배치 0
        stz z:rB
        lda #$0F
        ; CB74 STA <<-$0F,X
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
        ; CB76 STB <<4,X
        lda z:rB
        ldy #4
        sta (rX),y
        ; CB78 LDA #$02
        lda #$02
        ; CB7A STA <<5,X ; 슬롯 2개
        ldy #5
        sta (rX),y
        ; CB7C CLR <<-$0E,X ; 상태 0, x 상위 = 0, y 상위 = 0
        tax
        clc
        lda z:rX
        adc #<(-14)
        sta z:rP
        lda z:rX+1
        adc #>(-14)
        sta z:rP+1
        txa
        cla
        sta (rP)
        ; CB7E CLR <<-$0D,X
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
        ; CB80 CLR <<3,X
        ldy #3
        cla
        sta (rX),y

; 표지를 현재 방에 놓는다. 기지 스테이지에서는 스크롤 거리의 상위 바이트가 방 좌표를 담는다.
base_map_marker_place:
        ; CB82 LDU #base_map_corners
        ldx #<(base_map_corners)
        stx z:rU
        ldx #>(base_map_corners)
        stx z:rU+1
        ; CB85 LDA <stage_variant ; 이 기지의 지도 모서리
        lda z:stage_variant
        ; CB87 LSLA
        asl a
        ; CB88 LEAU A,U
        clx
        tay
        bpl L521_
        dex
L521_:
        clc
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        ; CB8A LDX #enemies_chip1
        ldx #<(enemies_chip1)
        stx z:rX
        ldx #>(enemies_chip1)
        stx z:rX+1
        ; CB8D LDA #$0F ; 방은 지도의 반대쪽부터 센다
        lda #$0F
        ; CB8F SUBA <scroll_y_dist ; 방의 행, 0-15
        sec
        sbc z:scroll_y_dist
        ; CB91 LSLA  ; x로 방마다 8픽셀
        asl a
        ; CB92 LSLA
        asl a
        ; CB93 LSLA
        asl a
        ; CB94 ADDA ,U
        clc
        adc (rU)
        ; CB96 STA <<-$0C,X ; x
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
        ; CB98 LDB <scroll_x_dist ; 방의 열
        ldx z:scroll_x_dist
        stx z:rB
        ; CB9A LSLB  ; y로 방마다 4픽셀
        asl z:rB
        ; CB9B LSLB
        asl z:rB
        ; CB9C ADDB <<1,U
        lda z:rB
        clc
        ldy #1
        adc (rU),y
        sta z:rB
        ; CB9E STB <<-$0A,X ; y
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
        ; CBA0 RTS
        rts

; 기지 스테이지: 카운트다운을 시작하고 숫자 세 개(적 종류 $29)를 만든다.
base_timer_start:
        ; CBB1 PSHS X
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ; CBB3 CLR room_time_up ; 아직 끝나지 않음
        stz a:room_time_up
        ; CBB6 LDU #text_time_up_erase ; 빈칸 아홉 개로 이전 "TIME UP"을 지운다
        ldx #<(text_time_up_erase)
        stx z:rU
        ldx #>(text_time_up_erase)
        stx z:rU+1
        ; CBB9 LDX #K1_TILE_A+$28C ; 행 20, 열 12
        ldx #$8C
        stx z:rX
        ldx #$26
        stx z:rX+1
        ; CBBC JSR base_timer_text
        jsr base_timer_text
        ; CBBF LDU #base_timer_start_times ; 시작 시간, 기지마다 3바이트
        ldx #<(base_timer_start_times)
        stx z:rU
        ldx #>(base_timer_start_times)
        stx z:rU+1
        ; CBC2 LDB <stage_variant
        ldx z:stage_variant
        stx z:rB
        ; CBC4 LSLB  ; 기지 * 3
        asl z:rB
        ; CBC5 ADDB <stage_variant
        lda z:rB
        clc
        adc z:stage_variant
        sta z:rB
        ; CBC7 LEAU B,U
        lda z:rB
        clx
        tay
        bpl L522_
        dex
L522_:
        clc
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        ; CBC9 LDA ,U
        lda (rU)
        ; CBCB STA base_timer_min ; 분
        sta a:base_timer_min
        ; CBCE LDD <<1,U ; 초의 십의 자리와 일의 자리
        ldy #2
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; CBD0 STD base_timer_tens
        sta a:base_timer_tens
        ldx z:rB
        stx a:base_timer_tens+1
        ; CBD3 LDB #$3C ; 60프레임
        ldx #$3C
        stx z:rB
        ; CBD5 STB base_timer_frames
        ldx z:rB
        stx a:base_timer_frames
        ; CBD8 LDX #enemies ; 칩 2 풀의 첫 슬롯들
        ldx #<(enemies)
        stx z:rX
        ldx #>(enemies)
        stx z:rX+1
        ; CBDB CLR <tmpa2 ; 숫자 0-2: 분, 십의 자리, 일의 자리
        stz z:tmpa2
loc_CBDD:
        ; CBDD LDA #$03 ; 사용 중, 스프라이트 있음
        lda #$03
        ; CBDF STA <<-$10,X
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
        ; CBE1 LDA #$01 ; 둘째 슬롯은 예약
        lda #$01
        ; CBE3 STA <<8,X
        ldy #8
        sta (rX),y
        ; CBE5 LDA #$29 ; 유형 $29
        lda #$29
        ; CBE7 LDB #$00
        stz z:rB
        ; CBE9 STA <<-$0F,X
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
        ; CBEB STB <<4,X ; 배치 0
        lda z:rB
        ldy #4
        sta (rX),y
        ; CBED LDA #$02 ; 슬롯 2개
        lda #$02
        ; CBEF STA <<5,X
        ldy #5
        sta (rX),y
        ; CBF1 CLR <<-$0E,X ; 상태 0, x와 y 상위 = 0
        tax
        clc
        lda z:rX
        adc #<(-14)
        sta z:rP
        lda z:rX+1
        adc #>(-14)
        sta z:rP+1
        txa
        cla
        sta (rP)
        ; CBF3 CLR <<-$0D,X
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
        ; CBF5 CLR <<3,X
        ldy #3
        cla
        sta (rX),y
        ; CBF7 LDU #base_timer_digit_x ; 각 숫자의 x: 왼쪽부터 $38, $28, $20
        ldx #<(base_timer_digit_x)
        stx z:rU
        ldx #>(base_timer_digit_x)
        stx z:rU+1
        ; CBFA LDB <tmpa2
        ldx z:tmpa2
        stx z:rB
        ; CBFC LDA B,U
        ldy z:rB
        lda (rU),y
        ; CBFE STA <<-$0C,X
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
        ; CC00 LDA #$30 ; y, 모두 같다
        lda #$30
        ; CC02 STA <<-$0A,X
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
        ; CC04 LEAX <$30,X ; 숫자마다 슬롯 2개
        tay
        clc
        lda z:rX
        adc #48
        sta z:rX
        bcc L523_
        inc z:rX+1
L523_:
        tya
        ; CC07 INC <tmpa2
        inc z:tmpa2
        ; CC09 LDA <tmpa2
        lda z:tmpa2
        ; CC0B CMPA #$03 ; 3자리
        cmp #$03
        ; CC0D BCS loc_CBDD
        bcs *+5
        jmp loc_CBDD
        ; CC0F BSR base_timer_show ; 시작 시간을 표시
        jsr base_timer_show
        ; CC11 PULS X,PC
        plx
        stx z:rX+1
        plx
        stx z:rX
        rts

; 기지 스테이지의 매 프레임: 시간을 줄이고, 1초에 한 번 새 시간을 표시하고, 끝에 "TIME UP"을 쓴다.
base_timer_tick:
        ; CC13 LDA room_time_up
        lda a:room_time_up
        ; CC16 BNE loc_CC1D ; 이미 끝남
        bne loc_CC1D
        ; CC18 DEC base_timer_frames ; 이번 초의 프레임
        dec a:base_timer_frames
        ; CC1B BEQ loc_CC1E
        beq loc_CC1E
loc_CC1D:
        ; CC1D RTS
        rts
loc_CC1E:
        ; CC1E LDB #$3C ; 60프레임
        ldx #$3C
        stx z:rB
        ; CC20 STB base_timer_frames
        ldx z:rB
        stx a:base_timer_frames
        ; CC23 LDD base_timer_tens ; A = 십의 자리, B = 일의 자리
        ldx a:base_timer_tens+1
        stx z:rB
        lda a:base_timer_tens
        ; CC26 DECB
        dec z:rB
        ; CC27 BPL loc_CC35 ; 빌림 없음
        bpl loc_CC35
        ; CC29 LDB #$09 ; 일의 자리: 0 -> 9
        ldx #$09
        stx z:rB
        ; CC2B DECA
        dec a
        ; CC2C BPL loc_CC35 ; 빌림 없음
        bpl loc_CC35
        ; CC2E LDA #$05 ; 십의 자리: 0 -> 5
        lda #$05
        ; CC30 DEC base_timer_min
        dec a:base_timer_min
        ; CC33 BMI loc_CC57 ; 0:00 아래로 내려감
        bmi loc_CC57
loc_CC35:
        ; CC35 STD base_timer_tens ; 십의 자리와 일의 자리를 저장
        sta a:base_timer_tens
        ldx z:rB
        stx a:base_timer_tens+1

; 숫자 세 개에 각각 그 값의 애니메이션을 준다.
base_timer_show:
        ; CC38 LDX #enemies
        ldx #<(enemies)
        stx z:rX
        ldx #>(enemies)
        stx z:rX+1
        ; CC3B LDB base_timer_min ; 분
        ldx a:base_timer_min
        stx z:rB
        ; CC3E BSR base_timer_set_digit
        jsr base_timer_set_digit
        ; CC40 LDX #enemy_slot2
        ldx #<(enemy_slot2)
        stx z:rX
        ldx #>(enemy_slot2)
        stx z:rX+1
        ; CC43 LDB base_timer_tens ; 초의 십의 자리
        ldx a:base_timer_tens
        stx z:rB
        ; CC46 BSR base_timer_set_digit
        jsr base_timer_set_digit
        ; CC48 LDX #enemy_slot4
        ldx #<(enemy_slot4)
        stx z:rX
        ldx #>(enemy_slot4)
        stx z:rX+1
        ; CC4B LDB base_timer_ones ; 초의 일의 자리
        ldx a:base_timer_ones
        stx z:rB

; 입력: X = 숫자 적, B = 값 0-9.
base_timer_set_digit:
        ; CC4E LDU #digit_anims
        ldx #<(digit_anims)
        stx z:rU
        ldx #>(digit_anims)
        stx z:rU+1
        ; CC51 LSLB  ; 값마다 애니메이션 목록 하나
        asl z:rB
        ; CC52 LEAU B,U
        php
        sta z:rT
        lda z:rB
        clx
        tay
        bpl L524_
        dex
L524_:
        clc
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        lda z:rT
        plp
        ; CC54 JMP enemy_anim_start
        jmp far_s_enemy_anim_start
loc_CC57:
        ; CC57 INC room_time_up ; 시간 종료
        inc a:room_time_up
        ; CC5A LDU #text_time_up ; " TIME UP "
        ldx #<(text_time_up)
        stx z:rU
        ldx #>(text_time_up)
        stx z:rU+1
        ; CC5D LDX #K1_TILE_A+$28C
        ldx #$8C
        stx z:rX
        ldx #$26
        stx z:rX+1

; 모니터에서 왼쪽에서 오른쪽으로 글을 쓴다. 입력: U = $3F 로 끝나는 글, X = 칩 1의 첫 타일.
base_timer_text:
        ; CC60 CLRB  ; 속성 0
        stz z:rB
loc_CC61:
        ; CC61 LDA ,U+
        lda (rU)
        inc z:rU
        bne L525_
        inc z:rU+1
L525_:
        ; CC63 CMPA #$3F ; $3F 가 글을 끝낸다
        cmp #$3F
        ; CC65 BNE loc_CC68
        bne loc_CC68
        ; CC67 RTS
        rts
loc_CC68:
        ; CC68 SUBA #$30 ; 타일 번호: 문자 - $30, "@"는 빈칸
        sec
        sbc #$30
        ; CC6A STA ,X
        ldx #$00
        ldy #$00
        jsr vpokeX
        ; CC6C STB >-$400,X ; 속성 층
        ldx #$00
        ldy #$FC
        jsr vpokeBX
        ; CC70 LEAX <-$20,X ; 칩에서 한 행 위 = 모니터에서 오른쪽으로 8픽셀
        tay
        sec
        lda z:rX
        sbc #32
        sta z:rX
        bcs L526_
        dec z:rX+1
L526_:
        tya
        ; CC73 BRA loc_CC61
        bra loc_CC61

; 스테이지 0: 팔레트 애니메이션 8개.
stage0_color_anim:
        ; CC80 LDU #stage0_cycles_list
        ldx #<(stage0_cycles_list)
        stx z:rU
        ldx #>(stage0_cycles_list)
        stx z:rU+1
        ; CC83 LDB #$08
        ldx #$08
        stx z:rB
        ; CC85 JMP color_anim_start
        jmp color_anim_start

; 스테이지 1과 4(기지): 팔레트 애니메이션 1개.
base_color_anim:
        ; CC88 LDU #base_cycles_list
        ldx #<(base_cycles_list)
        stx z:rU
        ldx #>(base_cycles_list)
        stx z:rU+1
        ; CC8B LDB #$01
        ldx #$01
        stx z:rB
        ; CC8D JMP color_anim_start
        jmp color_anim_start

; 스테이지 2: 팔레트 애니메이션 20개.
stage2_color_anim:
        ; CC90 LDU #stage2_cycles_list
        ldx #<(stage2_cycles_list)
        stx z:rU
        ldx #>(stage2_cycles_list)
        stx z:rU+1
        ; CC93 LDB #$14 ; 그중 20 개
        ldx #$14
        stx z:rB
        ; CC95 JMP color_anim_start
        jmp color_anim_start

; 스테이지 3: 팔레트 애니메이션 8개.
stage3_color_anim:
        ; CC98 LDU #stage3_cycles_list
        ldx #<(stage3_cycles_list)
        stx z:rU
        ldx #>(stage3_cycles_list)
        stx z:rU+1
        ; CC9B LDB #$08
        ldx #$08
        stx z:rB
        ; CC9D JMP color_anim_start
        jmp color_anim_start

; 스테이지 5: 팔레트 애니메이션 4개.
stage5_color_anim:
        ; CCA0 LDU #stage5_cycles_list
        ldx #<(stage5_cycles_list)
        stx z:rU
        ldx #>(stage5_cycles_list)
        stx z:rU+1
        ; CCA3 LDB #$04
        ldx #$04
        stx z:rB
        ; CCA5 JMP color_anim_start
        jmp color_anim_start

; 스테이지 뒤의 게임 단계, ending_step 이 0이 아닐 때(화면이 페이드아웃되면 $EB5D 가 1로 만든다): 다시 그리고, 계속 스크롤하고, 엔딩으로 간다.
finale_run:
        ; CCA9 LDU #finale_table
        ldx #<(finale_table)
        stx z:rU
        ldx #>(finale_table)
        stx z:rU+1
        ; CCAC LDB ending_step
        ldx a:ending_step
        stx z:rB
        ; CCAF LSLB
        asl z:rB
        ; CCB0 JMP [B,U]
        ldx z:rB
        jmp (T_CCB0,x)

; 단계 0: 할 일 없음.
finale_off:
        ; CCB2 RTS  ; 실행된 적 없음: 유일한 호출한 쪽이 ending_step 을 먼저 검사한다
        rts

; 단계 1: b9:6DBE 표의 팔레트 세트 0을 올리고 스테이지를 다시 준비한다(호출한 쪽이 이미 다음 스테이지 번호로 넘어갔다).
finale_redraw:
        ; CCB3 LDY #palette_set_ending
        ldx #<(palette_set_ending)
        stx z:rY
        ldx #>(palette_set_ending)
        stx z:rY+1
        ; CCB7 CLRA  ; 첫 세트
        cla
        ; CCB8 JSR palette_load
        jsr palette_load
        ; CCBB JSR stage_start ; 스테이지 변수와 첫 화면
        jsr stage_start
        ; CCBE LDD #$1003 ; 명령 $10, 인자 3
        ldx #$03
        stx z:rB
        lda #$10
        ; CCC1 JSR cmd_add
        jsr cmd_add
        ; CCC4 INC ending_step ; 다음 단계
        inc a:ending_step
        ; CCC7 LDB #$49 ; 음악
        ldx #$49
        stx z:rB
        ; CCC9 JSR sound_request
        jsr far_s_sound_request
        ; CCCC RTS
        rts

; 단계 2: 거리 $5DE 까지 프레임마다 반 픽셀씩 스크롤한다.
finale_scroll:
        ; CCCD LDD <scroll_x_want
        ldx z:scroll_x_want+1
        stx z:rB
        lda z:scroll_x_want
        ; CCCF ADDD #$0080 ; $80/256 픽셀, 칩 1
        tax
        clc
        lda z:rB
        adc #$80
        sta z:rB
        txa
        adc #$00
        ; CCD2 STD <scroll_x_want
        sta z:scroll_x_want
        ldx z:rB
        stx z:scroll_x_want+1
        ; CCD4 LDD bg_scroll_x_want
        ldx a:bg_scroll_x_want+1
        stx z:rB
        lda a:bg_scroll_x_want
        ; CCD7 ADDD #$0080 ; 칩 2도
        tax
        clc
        lda z:rB
        adc #$80
        sta z:rB
        txa
        adc #$00
        ; CCDA STD bg_scroll_x_want
        sta a:bg_scroll_x_want
        ldx z:rB
        stx a:bg_scroll_x_want+1
        ; CCDD JSR stage_frame ; 스크롤 레지스터, 맵, 적
        jsr far_s_stage_frame
        ; CCE0 LDD <scroll_x_dist
        ldx z:scroll_x_dist+1
        stx z:rB
        lda z:scroll_x_dist
        ; CCE2 CMPD #$05DE ; $5DE픽셀
        cmp #$05
        bne L527_
        ldx z:rB
        cpx #$DE
L527_:
        ; CCE6 BCS loc_CCF0
        bcc loc_CCF0
        ; CCE8 LDA #$80 ; 그다음 128프레임 대기
        lda #$80
        ; CCEA STA finale_timer
        sta a:finale_timer
        ; CCED INC ending_step
        inc a:ending_step
loc_CCF0:
        ; CCF0 RTS
        rts

; 단계 3: 기다린 뒤 엔딩을 시작한다.
finale_wait:
        ; CCF1 DEC finale_timer
        dec a:finale_timer
        ; CCF4 BNE loc_CD00
        bne loc_CD00
        ; CCF6 LDA #$06 ; 게임 단계 6 ($85BD)
        lda #$06
        ; CCF8 STA <game_step
        sta a:game_step
        ; CCFA CLR <sub_step
        stz a:sub_step
        ; CCFC LDA #$03 ; 값이 3이면 $8607 은 곧바로 진행한다
        lda #$03
        ; CCFE STA <continue_count
        sta z:continue_count
loc_CD00:
        ; CD00 RTS
        rts
