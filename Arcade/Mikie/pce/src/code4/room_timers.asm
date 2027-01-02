; CODE4: 아케이드 코드 9D5D - 9D8B 를 옮긴 것(원본: src/main/room_timers.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- too_many_visits: 같은 방을 다섯 번째 들어오면 상대가 처음부터 방 안에 있다
; 방 시작 화면($9079)에서 매번 불린다. 횟수를 2로 되돌리므로 한 번 들어올 때 한 번만 일한다.
too_many_visits:
        ; 9D5D LDB <stage ; 방 번호
        ldx a:stage
        stx z:rB
        ; 9D5F CMPB #$06 ; 방 6에는 없다
        ldx z:rB
        cpx #$06
        ; 9D61 BCC loc_9D8B
        bcs loc_9D8B
        ; 9D63 CMPB #$01 ; 복도
        ldx z:rB
        cpx #$01
        ; 9D65 BEQ loc_9D8B
        beq loc_9D8B
        ; 9D67 CMPB #$03 ; 복도
        ldx z:rB
        cpx #$03
        ; 9D69 BEQ loc_9D8B
        beq loc_9D8B
        ; 9D6B LDU #visit_slot_tbl ; 방 번호를 방문 횟수 칸 번호로 바꾼다
        ldx #<(visit_slot_tbl)
        stx z:rU
        ldx #>(visit_slot_tbl)
        stx z:rU+1
        ; 9D6E LDX #visits_room0 ; 방별 방문 횟수 4칸
        ldx #<(visits_room0)
        stx z:rX
        ldx #>(visits_room0)
        stx z:rX+1
        ; 9D71 LDB B,U
        ldy z:rB
        lda (rU),y
        sta z:rB
        ; 9D73 LDA B,X ; 이 방의 방문 횟수
        ldy z:rB
        lda (rX),y
        ; 9D75 CMPA #$04 ; 네 번까지는 그대로
        cmp #$04
        ; 9D77 BLS loc_9D8B
        bcc loc_9D8B
        beq loc_9D8B
        ; 9D79 LDA #$02 ; 횟수를 2로 되돌린다
        lda #$02
        ; 9D7B STA B,X
        ldy z:rB
        sta (rX),y
        ; 9D7D JSR spawn_chaser ; 상대 obj1을 문 앞에 세운다
        jsr spawn_chaser
        ; 9D80 LDA <<-$0A,X ; 10픽셀 아래로 내려 세운다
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
        ; 9D82 SUBA #$0A
        sec
        sbc #$0A
        ; 9D84 STA <<-$0A,X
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
        ; 9D86 ADDA #$10 ; 두 번째 스프라이트는 16픽셀 위
        clc
        adc #$10
        ; 9D88 STA <$1E,X
        ldy #30
        sta (rX),y
loc_9D8B:
        ; 9D8B RTS
        rts
