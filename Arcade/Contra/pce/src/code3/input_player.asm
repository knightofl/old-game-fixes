; CODE3: 아케이드 코드 b6:6000 - b6:6547 를 옮긴 것(원본: src/main/input_player.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 뱅크 6: 고정 ROM이 LDA #$06 / STA IO_BANKSWITCH 뒤에 호출하는 코드.
; 여기의 모든 물체 기록의 좌표: -$0C(속도 -2)는 칩의 y = 모니터의 가로, 클수록 왼쪽.
; -$0A(속도 0)는 칩의 x = 모니터의 세로, 클수록 아래. 둘 다 8.8 고정소수점이고 x의 비트 8은 +3의 비트 0이다.
; 플레이어 기록: -$0F 상태(0 땅, 1 공중, 2 엎드림, 3 물속, 4 잠수, $FF 죽는 중), -$0D 플레이어 번호, +5 무기(b0-b4 종류, b6, b7 주위를 도는 스프라이트), +$0A 도는 스프라이트의 워드 타이머,
; +$15 원하는 조준(0-7), +$17 남은 회전 단계, +$18 현재 조준(0-31), +$19 회전 단계 폭, +$1A 이전 조준(0-7), +$1D 발사함, +$21 화면 아래쪽에 있음, +$2F 발밑의 타일,
; +$30/+$31 과 +$32, +$42, +$44 마지막 빔의 시작점, 수명, 속도, +$35 깜박이는 중, +$36 깜박임 타이머, +$37 스테이지 끝에서 걷는 동작의 상태.
; ----
; IO_SYSTEM (코인, 서비스, 스타트)을 읽어 최근 네 번의 표본을 보관하고 코인과 크레디트를 처리한다. 인터럽트마다.
input_system:
        ; b6:6000 LDA <sys_input_prev2 ; 표본을 한 칸씩 민다: 1037 이 가장 오래됨
        lda z:sys_input_prev2
        ; b6:6002 STA <sys_input_prev3
        sta z:sys_input_prev3
        ; b6:6004 LDA <sys_input_prev
        lda z:sys_input_prev
        ; b6:6006 STA <sys_input_prev2
        sta z:sys_input_prev2
        ; b6:6008 LDA <sys_input ; 지난 프레임의 값
        lda z:sys_input
        ; b6:600A STA <sys_input_prev
        sta z:sys_input_prev
        ; b6:600C LDA >IO_SYSTEM
        lda a:io_system
        ; b6:600F COMA  ; 입력은 0이 활성
        eor #$FF
        ; b6:6010 STA <sys_input
        sta z:sys_input
        ; b6:6012 BSR coin_update ; 코인 카운터, 코인, 크레디트
        jsr coin_update
        ; b6:6014 RTS
        rts

; 두 코인 카운터를 움직이고, 새 코인을 찾고, 크레디트를 더한다.
coin_update:
        ; b6:6015 LDX #coin1_pulses ; 코인 투입구 1
        ldx #<(coin1_pulses)
        stx z:rX
        ldx #>(coin1_pulses)
        stx z:rX+1
        ; b6:6018 LDU #coin1_lamp
        ldx #<(coin1_lamp)
        stx z:rU
        ldx #>(coin1_lamp)
        stx z:rU+1
        ; b6:601B BSR coin_counter_pulse ; U의 램프 플래그를 정한다
        jsr coin_counter_pulse
        ; b6:601D LDB <shadow_coin
        ldx z:shadow_coin
        stx z:rB
        ; b6:601F TST ,U ; 카운터 1의 램프 플래그가 출력 포트의 b0을 결정
        lda (rU)
        ; b6:6021 BEQ b6_loc_6027
        beq b6_loc_6027
        ; b6:6023 ORB #$01 ; 카운터 1 켬
        lda z:rB
        ora #$01
        sta z:rB
        ; b6:6025 BRA b6_loc_6029
        bra b6_loc_6029
b6_loc_6027:
        ; b6:6027 ANDB #$FE ; 카운터 1 끔
        lda z:rB
        and #$FE
        sta z:rB
b6_loc_6029:
        ; b6:6029 STB <shadow_coin
        ldx z:rB
        stx z:shadow_coin
        ; b6:602B STB >IO_COIN_COUNTER ; 포트에 쓰고 사본을 보관
        ; b6:602E LEAX <<5,X ; 코인 슬롯 2 기록($1021)
        tay
        clc
        lda z:rX
        adc #5
        sta z:rX
        bcc L152_
        inc z:rX+1
L152_:
        tya
        ; b6:6030 LDU #coin2_lamp ; 카운터 2의 플래그
        ldx #<(coin2_lamp)
        stx z:rU
        ldx #>(coin2_lamp)
        stx z:rU+1
        ; b6:6033 BSR coin_counter_pulse
        jsr coin_counter_pulse
        ; b6:6035 LDB <shadow_coin
        ldx z:shadow_coin
        stx z:rB
        ; b6:6037 TST ,U ; 카운터 2도 똑같이
        lda (rU)
        ; b6:6039 BEQ b6_loc_603F
        beq b6_loc_603F
        ; b6:603B ORB #$02
        lda z:rB
        ora #$02
        sta z:rB
        ; b6:603D BRA b6_loc_6041
        bra b6_loc_6041
b6_loc_603F:
        ; b6:603F ANDB #$FD
        lda z:rB
        and #$FD
        sta z:rB
b6_loc_6041:
        ; b6:6041 STB <shadow_coin
        ldx z:rB
        stx z:shadow_coin
        ; b6:6043 STB >IO_COIN_COUNTER
        ; b6:6046 BSR coin_detect
        jsr coin_detect
        ; b6:6048 STB <coin_edges ; 이번 프레임에 감지한 코인
        ldx z:rB
        stx z:coin_edges
        ; b6:604A BSR coin_to_credit ; 크레디트로 바꾼다
        jsr coin_to_credit
        ; b6:604C RTS
        rts

; 기계식 코인 카운터 하나: 펄스마다 30 프레임 켜짐, 30 프레임 꺼짐.
; 입력: X = 코인 슬롯 기록, U = 켜짐/꺼짐 플래그.
coin_counter_pulse:
        ; b6:604D CLRA
        cla
        ; b6:604E LDB <<2,X ; 펄스 진행 중: 줄여 센다
        tax
        ldy #2
        lda (rX),y
        sta z:rB
        sax
        ; b6:6050 BEQ b6_loc_605C
        beq b6_loc_605C
        ; b6:6052 DECB
        dec z:rB
        ; b6:6053 STB <<2,X
        tax
        lda z:rB
        ldy #2
        sta (rX),y
        sax
        ; b6:6055 CMPB #$1E ; 30 프레임 남음: 뒤쪽 절반
        ldx z:rB
        cpx #$1E
        ; b6:6057 BNE b6_loc_6069
        bne b6_loc_6069
        ; b6:6059 STA ,U ; 꺼짐 (A = 0)
        sta (rU)
        ; b6:605B RTS
        rts
b6_loc_605C:
        ; b6:605C LDB ,X ; 더 줄 펄스
        tax
        lda (rX)
        sta z:rB
        sax
        ; b6:605E BEQ b6_loc_6069
        beq b6_loc_6069
        ; b6:6060 DEC ,X
        tax
        lda (rX)
        dec a
        sta (rX)
        sax
        ; b6:6062 INCA  ; A = 1
        inc a
        ; b6:6063 STA ,U
        sta (rU)
        ; b6:6065 LDB #$3C ; 펄스 전체에 60 프레임
        ldx #$3C
        stx z:rB
        ; b6:6067 STB <<2,X
        lda z:rB
        ldy #2
        sta (rX),y
b6_loc_6069:
        ; b6:6069 RTS
        rts

; 채터링 제거: 두 프레임 닫혀 있다가 두 프레임 열려 있으면 코인으로 친다.
; 출력: B = b0 코인 1, b1 코인 2, b2 서비스. 이번 프레임에 새로 들어온 것.
coin_detect:
        ; b6:606A LDB <sys_input
        ldx z:sys_input
        stx z:rB
        ; b6:606C ORB <sys_input_prev
        lda z:rB
        ora z:sys_input_prev
        sta z:rB
        ; b6:606E COMB  ; B = 지금과 한 프레임 전에 열림
        lda z:rB
        eor #$FF
        sta z:rB
        ; b6:606F ANDB <sys_input_prev2 ; ... 두 프레임 전과 세 프레임 전에는 닫힘
        lda z:rB
        and z:sys_input_prev2
        sta z:rB
        ; b6:6071 ANDB <sys_input_prev3
        lda z:rB
        and z:sys_input_prev3
        sta z:rB
        ; b6:6073 ANDB #$07 ; 코인 1, 코인 2, 서비스만
        lda z:rB
        and #$07
        sta z:rB
        ; b6:6075 BEQ b6_loc_60B5
        beq b6_loc_60B5
        ; b6:6077 PSHS B
        ; b6:6079 TST <game_running ; 쓰이지 않음: 검사가 효과 없음, 어느 쪽이든 같은 곳으로 간다
        ldx a:game_running
        ; b6:607B BNE b6_loc_607D
        bne b6_loc_607D
b6_loc_607D:
        ; b6:607D PULS B,PC
        rts

; coin_edges 의 코인을 슬롯에 더한다. 서비스 스위치는 바로 크레디트를 준다.
coin_to_credit:
        ; b6:607F LDB <coin_edges
        ldx z:coin_edges
        stx z:rB
        ; b6:6081 BITB #$01 ; 코인 투입구 1
        lda z:rB
        and #$01
        ; b6:6083 BEQ b6_loc_608A
        beq b6_loc_608A
        ; b6:6085 LDX #coin1_pulses
        ldx #<(coin1_pulses)
        stx z:rX
        ldx #>(coin1_pulses)
        stx z:rX+1
        ; b6:6088 BSR coin_accept
        jsr coin_accept
b6_loc_608A:
        ; b6:608A LDB <coin_edges
        ldx z:coin_edges
        stx z:rB
        ; b6:608C BITB #$02 ; 코인 투입구 2
        lda z:rB
        and #$02
        ; b6:608E BEQ b6_loc_6095
        beq b6_loc_6095
        ; b6:6090 LDX #coin2_pulses
        ldx #<(coin2_pulses)
        stx z:rX
        ldx #>(coin2_pulses)
        stx z:rX+1
        ; b6:6093 BSR coin_accept
        jsr coin_accept
b6_loc_6095:
        ; b6:6095 LDB <coin_edges
        ldx z:coin_edges
        stx z:rB
        ; b6:6097 BITB #$04 ; 서비스 코인
        lda z:rB
        and #$04
        ; b6:6099 BEQ b6_loc_60B5
        beq b6_loc_60B5
        ; b6:609B LDA #$01 ; 어트랙트 모드에 알림
        lda #$01
        ; b6:609D STA <credit_event
        sta z:credit_event
        ; b6:609F LDA <main_mode ; 게임 중에는 어트랙트 상태를 그대로 둔다
        lda a:main_mode
        ; b6:60A1 CMPA #$02
        cmp #$02
        ; b6:60A3 BEQ b6_loc_60AF
        beq b6_loc_60AF
        ; b6:60A5 LDA #$01 ; 어트랙트 단계 1 = 크레디트가 있는 타이틀
        lda #$01
        ; b6:60A7 CMPA <attract_step
        cmp a:attract_step
        ; b6:60A9 BEQ b6_loc_60AF
        beq b6_loc_60AF
        ; b6:60AB STA <attract_step
        sta a:attract_step
        ; b6:60AD CLR <sub_step ; 그 단계를 다시 시작
        stz a:sub_step
b6_loc_60AF:
        ; b6:60AF INC <credits ; 크레디트 하나 더, 255 에서 멈춤
        inc a:credits
        ; b6:60B1 BNE b6_loc_60B5
        bne b6_loc_60B5
        ; b6:60B3 DEC <credits ; 넘친 것을 되돌림
        dec a:credits
b6_loc_60B5:
        ; b6:60B5 RTS
        rts

; 슬롯의 코인 하나. 입력: X = 코인 슬롯 기록. 코인이 충분히 들어오면 크레디트를 더한다.
coin_accept:
        ; b6:60B6 INC ,X ; 기계식 카운터에 펄스 하나 더
        lda (rX)
        inc a
        sta (rX)
        ; b6:60B8 INC <<1,X ; 아직 크레디트가 안 된 코인
        ldy #1
        lda (rX),y
        inc a
        sta (rX),y
        ; b6:60BA LDA <<1,X
        ldy #1
        lda (rX),y
        ; b6:60BC CMPA <<3,X ; 크레디트가 될 만큼의 코인
        ldy #3
        cmp (rX),y
        ; b6:60BE BNE b6_loc_60B5
        bne b6_loc_60B5
        ; b6:60C0 LDA #$01
        lda #$01
        ; b6:60C2 STA <credit_event ; 어트랙트 모드에 알림
        sta z:credit_event
        ; b6:60C4 LDA <<4,X ; 그만큼의 코인에 주는 크레디트
        ldy #4
        lda (rX),y
        ; b6:60C6 ADDA <credits
        clc
        adc a:credits
        ; b6:60C8 BCS b6_loc_60CC ; 255 초과: 더하지 않음
        bcs b6_loc_60CC
        ; b6:60CA STA <credits
        sta a:credits
b6_loc_60CC:
        ; b6:60CC CLR <<1,X ; 다시 세기 시작
        ldy #1
        cla
        sta (rX),y
        ; b6:60CE RTS
        rts

; 두 조이스틱을 읽고 지난 프레임의 값을 보관한다. 인터럽트마다.
input_players:
        ; b6:60CF LDA <p1_input ; 지난 프레임의 값
        lda z:p1_input
        ; b6:60D1 STA <p1_input_prev
        sta z:p1_input_prev
        ; b6:60D3 LDA <p2_input
        lda z:p2_input
        ; b6:60D5 STA <p2_input_prev
        sta z:p2_input_prev
        ; b6:60D7 LDA >IO_P1
        lda a:io_p1
        ; b6:60DA COMA  ; 입력은 0이 활성
        eor #$FF
        ; b6:60DB LDB >IO_P2
        ldx a:io_p2
        stx z:rB
        ; b6:60DE COMB
        tax
        lda z:rB
        eor #$FF
        sta z:rB
        sax
        ; b6:60DF ANDA #$3F ; 방향 4개와 버튼 2개
        and #$3F
        ; b6:60E1 ANDB #$3F
        tax
        lda z:rB
        and #$3F
        sta z:rB
        sax
        ; b6:60E3 STD <p1_input ; 플레이어 1은 A, 플레이어 2는 B
        sta z:p1_input
        ldx z:rB
        stx z:p1_input+1
        ; b6:60E5 RTS
        rts

; 뒤에서 보는 스테이지의 탄 시작점. 입력: X = 플레이어, Y = 탄.
shot_far_start:
        ; b6:6533 LDA <<-$0C,X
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
        ; b6:6535 ADDA #$08 ; 플레이어의 가운데
        clc
        adc #$08
        ; b6:6537 STA <<-$0C,Y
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
        ; b6:6539 LDA <<-$0A,X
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
        ; b6:653B ADDA #$F0 ; 16 픽셀 위
        clc
        adc #$F0
        ; b6:653D LDB <<-$0F,X
        tax
        clc
        lda z:rX
        adc #<(-15)
        sta z:rP
        lda z:rX+1
        adc #>(-15)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sta z:rB
        sax
        ; b6:653F CMPB #$02 ; 엎드림: 총구가 12 픽셀 더 낮음
        ldx z:rB
        cpx #$02
        ; b6:6541 BNE b6_loc_6545
        bne b6_loc_6545
        ; b6:6543 ADDA #$0C ; 12 픽셀 더 낮음
        clc
        adc #$0C
b6_loc_6545:
        ; b6:6545 STA <<-$0A,Y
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
        ; b6:6547 RTS
        rts
