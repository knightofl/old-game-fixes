; CODE6: 아케이드 코드 b6:6134 - b6:6583 를 옮긴 것(원본: src/main/input_player.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 총을 새 방향으로 돌린다. 입력: X = 플레이어, +$15 = 원하는 조준(0-7), +$1A = 이전 조준(0-7).
; 이웃한 방향에는 단계로 도달한다: +$17 = +$19 씩 3단계(8프레임마다 하나, $8B59). 그 밖에는 조준이 바로 건너뛴다.
; 조준 +$18: 0-31, 0 = 왼쪽, 8 = 아래, 16 = 오른쪽, 24 = 위.
plr_aim_turn:
        ; b6:6134 LDB #$01 ; 단계 폭 +1
        ldx #$01
        stx z:rB
        ; b6:6136 LDA <$15,X ; 이전 방향이 원하는 방향보다 하나 작음: 각도가 단계로 커짐
        ldy #21
        lda (rX),y
        ; b6:6139 DECA
        dec a
        ; b6:613A ANDA #$07 ; 8방향, 끝에서 처음으로 돌아감
        and #$07
        ; b6:613C CMPA <$1A,X
        ldy #26
        cmp (rX),y
        ; b6:613F BEQ b6_loc_614E
        beq b6_loc_614E
        ; b6:6141 LDA <$15,X ; 하나 큼: 각도가 단계로 작아짐
        ldy #21
        lda (rX),y
        ; b6:6144 INCA
        inc a
        ; b6:6145 ANDA #$07
        and #$07
        ; b6:6147 CMPA <$1A,X
        ldy #26
        cmp (rX),y
        ; b6:614A BNE plr_aim_set ; 둘 이상 떨어짐: 건너뜀
        bne plr_aim_set
        ; b6:614C LDB #$FF ; 단계 폭 -1
        ldx #$FF
        stx z:rB
b6_loc_614E:
        ; b6:614E STB <$19,X
        lda z:rB
        ldy #25
        sta (rX),y
        ; b6:6151 LDA #$03 ; 첫 단계 뒤에 세 단계 더
        lda #$03
        ; b6:6153 STA <$17,X
        ldy #23
        sta (rX),y
        ; b6:6156 LDA <$1A,X ; 이전 방향을 ...
        ldy #26
        lda (rX),y
        ; b6:6159 LSLA  ; ... 원의 32분의 1 단위로
        asl a
        ; b6:615A LSLA
        asl a
        ; b6:615B ADDA <$19,X ; 첫 단계는 즉시
        clc
        ldy #25
        adc (rX),y
        ; b6:615E ANDA #$1F
        and #$1F
        ; b6:6160 STA <$18,X
        ldy #24
        sta (rX),y
        ; b6:6163 RTS
        rts

; 조준을 원하는 방향으로 바로 맞춘다. 입력: X = 플레이어.
plr_aim_set:
        ; b6:6164 CLR <$17,X ; 회전 중 아님
        ldy #23
        cla
        sta (rX),y
        ; b6:6167 LDA <$15,X
        ldy #21
        lda (rX),y
        ; b6:616A LSLA  ; 8방향을 원의 32분의 1 단위로
        asl a
        ; b6:616B LSLA
        asl a
        ; b6:616C ANDA #$1F
        and #$1F
        ; b6:616E STA <$18,X
        ldy #24
        sta (rX),y
        ; b6:6171 RTS
        rts

; 스테이지의 끝: 출구에 이른 플레이어를 화면에서 없앤다. 입력: X = 플레이어.
plr_leave_stage:
        ; b6:6548 LDA <<3,X
        ldy #3
        lda (rX),y
        ; b6:654A ORA #$01 ; x의 비트 8: 화면 밖
        ora #$01
        ; b6:654C STA <<3,X
        ldy #3
        sta (rX),y
        ; b6:654E CLRA
        cla
        ; b6:654F STA <<8,X ; 부분 2-7의 상태 바이트 = 0
        ldy #8
        sta (rX),y
        ; b6:6551 STA <$20,X
        ldy #32
        sta (rX),y
        ; b6:6554 STA <$38,X
        ldy #56
        sta (rX),y
        ; b6:6557 STA <$50,X
        ldy #80
        sta (rX),y
        ; b6:655A STA <$68,X
        ldy #104
        sta (rX),y
        ; b6:655D STA >$80,X
        ldy #128
        sta (rX),y
        ; b6:6561 STA <<-$0F,X ; 상태 0, x 속도 없음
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
        ; b6:6563 STA ,X
        sta (rX)
        ; b6:6565 STA <<1,X
        ldy #1
        sta (rX),y
        ; b6:6567 LDA #$03
        lda #$03
        ; b6:6569 STA <$37,X ; 스테이지 끝의 걷기가 끝남
        ldy #55
        sta (rX),y
        ; b6:656C LDA <<-$0D,X ; 플레이어 번호 + 1 = 그 비트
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
        ; b6:656E INCA
        inc a
        ; b6:656F ORA exit_players
        ora a:exit_players
        ; b6:6572 STA exit_players
        sta a:exit_players

; 모두 떠날 때까지 기다렸다가 스테이지를 끝낸다.
plr_wait_leave:
        ; b6:6575 LDA exit_players
        lda a:exit_players
        ; b6:6578 CMPA <players_active ; 활성 플레이어가 모두 떠남
        cmp a:players_active
        ; b6:657A BNE b6_loc_6583
        bne b6_loc_6583
        ; b6:657C CLR exit_players
        stz a:exit_players
        ; b6:657F LDA #$01
        lda #$01
        ; b6:6581 STA <stage_clear ; 스테이지 끝남, 스크롤 코드($C076)가 검사
        sta z:stage_clear
b6_loc_6583:
        ; b6:6583 RTS
        rts
