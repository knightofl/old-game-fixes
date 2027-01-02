; CODE0: 아케이드 코드 8323 - 836D 를 옮긴 것(원본: src/main/player_stairs.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- turn_player_on_stairs: 주인공의 입력으로 turn_on_stairs를 부른다
turn_player_on_stairs:
        ; 8323 LDB <pad ; B = 방향 입력
        ldx a:pad
        stx z:rB
        ; 8325 ANDB #$0F
        lda z:rB
        and #$0F
        sta z:rB

; ---- turn_on_stairs: 계단 방에서 입력 B에 맞는 방향을 +$D에 넣는다. 방향이 바뀌었으면 C = 1
; 계단(구간 2-4)에서는 위아래 입력도 올라가고 내려가는 쪽의 좌우 방향으로 바꿔 그린다.
turn_on_stairs:
        ; 8327 LDA <<-$0E,X ; 구간 번호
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
        ; 8329 CMPA #$02 ; 0, 1은 층과 세로 길
        cmp #$02
        ; 832B BCS loc_8346
        bcc loc_8346
        ; 832D CMPA #$04 ; 5, 6도 층
        cmp #$04
        ; 832F BHI loc_8346
        beq L267_
        bcs loc_8346
L267_:
        ; 8331 CMPB #$02 ; 좌우 입력이면
        ldx z:rB
        cpx #$02
        ; 8333 BLS loc_8346 ; 그대로
        bcc loc_8346
        beq loc_8346
        ; 8335 LDA <stage ; 현재 방
        lda a:stage
        ; 8337 CMPA #$03 ; 방 3은 계단이 반대로 기울었다
        cmp #$03
        ; 8339 BEQ loc_833F
        beq loc_833F
        ; 833B LSRB  ; 방 1: 위(4)는 왼쪽(1)으로, 아래(8)는 오른쪽(2)으로
        lsr z:rB
        ; 833C LSRB
        lsr z:rB
        ; 833D BRA loc_8346
        bra loc_8346
loc_833F:
        ; 833F LSRB  ; 방 3: 위(4)는 오른쪽(2)으로
        lsr z:rB
        ; 8340 CMPB #$02
        ldx z:rB
        cpx #$02
        ; 8342 BEQ loc_8346
        beq loc_8346
        ; 8344 LDB #$01 ; 아래(8)는 왼쪽(1)으로
        ldx #$01
        stx z:rB
loc_8346:
        ; 8346 CMPB #$01 ; 왼쪽
        ldx z:rB
        cpx #$01
        ; 8348 BEQ loc_8358
        beq loc_8358
        ; 834A CMPB #$02 ; 오른쪽
        ldx z:rB
        cpx #$02
        ; 834C BEQ loc_835C
        beq loc_835C
        ; 834E CMPB #$04 ; 위
        ldx z:rB
        cpx #$04
        ; 8350 BEQ loc_8360
        beq loc_8360
        ; 8352 CMPB #$08 ; 아래
        ldx z:rB
        cpx #$08
        ; 8354 BEQ loc_8364
        beq loc_8364
loc_8356:
        ; 8356 CLRA  ; 대각선이나 입력 없음: 바뀐 것 없음
        cla
        clc
        ; 8357 RTS
        rts
loc_8358:
        ; 8358 LDB #$02 ; 왼쪽을 본다
        ldx #$02
        stx z:rB
        ; 835A BRA loc_8366
        bra loc_8366
loc_835C:
        ; 835C LDB #$00 ; 오른쪽을 본다
        stz z:rB
        ; 835E BRA loc_8366
        bra loc_8366
loc_8360:
        ; 8360 LDB #$03 ; 위를 본다
        ldx #$03
        stx z:rB
        ; 8362 BRA loc_8366
        bra loc_8366
loc_8364:
        ; 8364 LDB #$01 ; 아래를 본다
        ldx #$01
        stx z:rB
loc_8366:
        ; 8366 CMPB <<-3,X ; 지금 방향과 같은가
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
        lda z:rB
        cmp (rP)
        sax
        ; 8368 BEQ loc_8356
        beq loc_8356
        ; 836A STB <<-3,X ; 새 방향 저장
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
        lda z:rB
        sta (rP)
        sax
        ; 836C COMA  ; C = 1: 애니메이션을 바꿔야 한다
        eor #$FF
        sec
        ; 836D RTS
        rts
