; CODE0: 아케이드 코드 99C7 - 9B6C 를 옮긴 것(원본: src/main/zone_check.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- check_furniture: 걸어간 자리가 가구와 겹치면 밀어낸다
; X = 움직이는 객체. 캐리 1 = 막힘. 캐리 0이고 A가 0이 아니면 빈 의자 번호이며 U가 그 좌석 항목을 가리킨다.
; 방 0은 좌석표(seat_front 등), 방 4-6은 zone_ptr의 장애물 표, 나머지 방은 검사하지 않는다.
check_furniture:
        ; 99C7 LDA <stage ; 방 번호
        lda a:stage
        ; 99C9 BEQ seat_check ; 방 0은 책상과 의자
        beq seat_check
        ; 99CB CMPA #$04 ; 방 4-6은 장애물 표
        cmp #$04
        ; 99CD LBEQ obstacle_room
        bne *+5
        jmp obstacle_room
        ; 99D1 CMPA #$05 ; 방 5
        cmp #$05
        ; 99D3 LBEQ obstacle_room
        bne *+5
        jmp obstacle_room
        ; 99D7 CMPA #$06 ; 방 6
        cmp #$06
        ; 99D9 LBEQ obstacle_room
        bne *+5
        jmp obstacle_room
        ; 99DD CLRA  ; 다른 방은 언제나 통과
        cla
        clc
        ; 99DE RTS
        rts
seat_check:
        ; 99DF LDU #seat_front ; Y로 책상 줄을 고른다. 맨 위는 교탁 줄
        ldx #<(seat_front)
        stx z:rU
        ldx #>(seat_front)
        stx z:rU+1
        ; 99E2 LDA <<-$0C,X ; A = X좌표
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
        ; 99E4 LDB <<-$0A,X ; B = Y좌표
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
        ; 99E6 CMPB #$90 ; $90보다 위
        ldx z:rB
        cpx #$90
        ; 99E8 BHI seat_loop
        beq L380_
        bcs seat_loop
L380_:
        ; 99EA LDU #seat_row1 ; 윗줄 책상 3개
        ldx #<(seat_row1)
        stx z:rU
        ldx #>(seat_row1)
        stx z:rU+1
        ; 99ED CMPB #$68 ; $68보다 위
        ldx z:rB
        cpx #$68
        ; 99EF BHI seat_loop
        beq L381_
        bcs seat_loop
L381_:
        ; 99F1 LDU #seat_row2 ; 가운뎃줄 책상 3개
        ldx #<(seat_row2)
        stx z:rU
        ldx #>(seat_row2)
        stx z:rU+1
        ; 99F4 CMPB #$40 ; $40보다 위
        ldx z:rB
        cpx #$40
        ; 99F6 BHI seat_loop
        beq L382_
        bcs seat_loop
L382_:
        ; 99F8 LDU #seat_row3 ; 아랫줄 책상 3개
        ldx #<(seat_row3)
        stx z:rU
        ldx #>(seat_row3)
        stx z:rU+1
seat_loop:
        ; 99FB CMPA <<1,U ; 왼쪽 끝보다 왼쪽
        ldy #1
        cmp (rU),y
        ; 99FD LBCS seat_next
        bcs *+5
        jmp seat_next
        ; 9A01 CMPA <<2,U ; 오른쪽 끝보다 오른쪽
        ldy #2
        cmp (rU),y
        ; 9A03 LBHI seat_next ; 이 책상과 겹치지 않는다
        beq L383_
        bcc *+5
        jmp seat_next
L383_:
        ; 9A07 CMPB <<3,U ; 위 끝보다 위
        tax
        lda z:rB
        ldy #3
        cmp (rU),y
        sax
        ; 9A09 BHI seat_outside
        beq L384_
        bcs seat_outside
L384_:
        ; 9A0B CMPB <<8,U ; 아래 끝보다 아래
        tax
        lda z:rB
        ldy #8
        cmp (rU),y
        sax
        ; 9A0D BCS seat_outside
        bcc seat_outside
        ; 9A0F CMPX #obj0_ix ; 주인공만
        ldx z:rX+1
        cpx #>(obj0_ix)
        bne L385_
        ldx z:rX
        cpx #<(obj0_ix)
L385_:
        ; 9A12 BNE seat_inside
        bne seat_inside
        ; 9A14 LDA #$04 ; +$12 비트 2 = 책상 범위 안
        lda #$04
        ; 9A16 ORA <<2,X ; 비트 2를 더한다
        ldy #2
        ora (rX),y
        ; 9A18 STA <<2,X ; 표시해 둔다
        ldy #2
        sta (rX),y
        ; 9A1A BRA seat_inside
        bra seat_inside
seat_outside:
        ; 9A1C CMPX #obj0_ix ; 주인공이 아니면 다음 책상
        ldx z:rX+1
        cpx #>(obj0_ix)
        bne L386_
        ldx z:rX
        cpx #<(obj0_ix)
L386_:
        ; 9A1F LBNE seat_next
        beq *+5
        jmp seat_next
        ; 9A23 LDA #$FB ; 범위 표시를 지운다
        lda #$FB
        ; 9A25 ANDA <<2,X
        ldy #2
        and (rX),y
        ; 9A27 STA <<2,X
        ldy #2
        sta (rX),y
        ; 9A29 LBRA seat_next
        jmp seat_next
seat_inside:
        ; 9A2C LDA <<-3,X ; 상하로 걷는 중이면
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
        ; 9A2E BITA #$01 ; 비트 0 = 상하 방향
        bit #$01
        ; 9A30 BNE seat_push ; 옆으로 밀어낸다
        beq *+5
        jmp seat_push
        ; 9A32 LDA ,U ; $FF = 앉을 수 없는 가구
        lda (rU)
        ; 9A34 CMPA #$FF ; 가구면 밀어낸다
        cmp #$FF
        ; 9A36 BEQ seat_push
        bne *+5
        jmp seat_push
        ; 9A38 CMPX #obj0_ix ; 주인공만 앉을 수 있다
        ldx z:rX+1
        cpx #>(obj0_ix)
        bne L387_
        ldx z:rX
        cpx #<(obj0_ix)
L387_:
        ; 9A3B BNE seat_push
        beq *+5
        jmp seat_push
        ; 9A3D CMPB <<7,U ; 아래쪽 의자 높이보다 위인가
        lda z:rB
        ldy #7
        cmp (rU),y
        ; 9A3F BHI seat_upper
        beq L388_
        bcs seat_upper
L388_:
        ; 9A41 LDA <<7,U ; 의자 높이에 맞춘다
        ldy #7
        lda (rU),y
        ; 9A43 INCA
        inc a
        ; 9A44 STA <<-$0A,X ; 1픽셀 위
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
        ; 9A46 BRA seat_enter
        bra seat_enter
seat_upper:
        ; 9A48 CMPB <<4,U ; 윗부분에 걸렸는가
        lda z:rB
        ldy #4
        cmp (rU),y
        ; 9A4A BCS seat_enter
        bcc seat_enter
        ; 9A4C SUBB #$04 ; 4픽셀 여유
        lda z:rB
        sec
        sbc #$04
        sta z:rB
        ; 9A4E CMPB <<4,U ; 그래도 위면 책상 뒤쪽
        lda z:rB
        ldy #4
        cmp (rU),y
        ; 9A50 BHI seat_top_edge
        beq L389_
        bcs seat_top_edge
L389_:
        ; 9A52 LDA <<4,U ; 의자 높이에 맞춘다
        ldy #4
        lda (rU),y
        ; 9A54 DECA
        dec a
        ; 9A55 STA <<-$0A,X ; 1픽셀 아래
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
seat_enter:
        ; 9A57 PSHS U ; 좌석 항목을 보관
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; 9A59 JSR find_student ; 이 자리에 학생이 있는가
        jsr far_s_find_student
        ; 9A5C PULS U
        plx
        stx z:rU+1
        plx
        stx z:rU
        ; 9A5E BCS seat_blocked ; 있으면 막힌다
        bcs seat_blocked
        ; 9A60 LDA ,U ; A = 의자 번호, 캐리 0. 호출한 쪽이 앉힌다($7DB1)
        lda (rU)
        ; 9A62 RTS
        rts
seat_blocked:
        ; 9A63 COMA  ; 캐리 1 = 막힘
        eor #$FF
        sec
        ; 9A64 RTS
        rts
seat_top_edge:
        ; 9A65 TFR B,A ; 위쪽 끝까지 6픽셀 이내면
        lda z:rB
        ; 9A67 ADDA #$0A ; -4 + 10 = 6픽셀
        clc
        adc #$0A
        ; 9A69 CMPA <<3,U
        ldy #3
        cmp (rU),y
        ; 9A6B BCS seat_blocked ; 멀면 막힘
        bcc seat_blocked
        ; 9A6D LDA <<3,U ; 책상 위쪽 가장자리로 비켜 준다
        ldy #3
        lda (rU),y
        ; 9A6F INCA
        inc a
        ; 9A70 STA <<-$0A,X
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
        ; 9A72 CLRA  ; 통과
        cla
        clc
        ; 9A73 RTS
        rts
seat_push:
        ; 9A74 LDA <<-3,X ; 걷는 방향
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
        ; 9A76 BITA #$01
        bit #$01
        ; 9A78 BNE seat_push_side ; 상하면 X를 고친다
        bne seat_push_side
        ; 9A7A LDA <<-$0A,X ; 좌우로 걷다가 부딪혔다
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
        ; 9A7C LDB <<3,U ; 위쪽 가장자리 + 1
        tax
        ldy #3
        lda (rU),y
        sta z:rB
        sax
        ; 9A7E INCB
        inc z:rB
        ; 9A7F ADDA #$06 ; 6픽셀 이내면
        clc
        adc #$06
        ; 9A81 CMPA <<3,U ; 위 가장자리까지의 거리
        ldy #3
        cmp (rU),y
        ; 9A83 BHI seat_push_y ; 위로 비켜 간다
        beq L390_
        bcs seat_push_y
L390_:
        ; 9A85 LDB <<8,U ; 아래쪽 가장자리 - 1
        tax
        ldy #8
        lda (rU),y
        sta z:rB
        sax
        ; 9A87 DECB
        dec z:rB
        ; 9A88 SUBA #$08 ; 6 - 8 = -2픽셀
        sec
        sbc #$08
        ; 9A8A CMPA <<8,U ; 아래 가장자리까지의 거리
        ldy #8
        cmp (rU),y
        ; 9A8C BHI seat_hit ; 가장자리에서 멀면 그대로 막힌다
        beq L391_
        bcc *+5
        jmp seat_hit
L391_:
seat_push_y:
        ; 9A8E STB <<-$0A,X ; 가장자리에 맞춘다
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
        lda z:rB
        sta (rP)
        sax
        ; 9A90 ADDB #$10
        tax
        lda z:rB
        clc
        adc #$10
        sta z:rB
        sax
        ; 9A92 STB <$1E,X ; 두 번째 스프라이트도
        tax
        lda z:rB
        ldy #30
        sta (rX),y
        sax
        ; 9A95 BRA seat_hit
        bra seat_hit
seat_push_side:
        ; 9A97 LDA <<-$0C,X ; 상하로 걷다가 부딪혔다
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
        ; 9A99 LDB <<1,U ; 왼쪽 가장자리 - 1
        tax
        ldy #1
        lda (rU),y
        sta z:rB
        sax
        ; 9A9B DECB
        dec z:rB
        ; 9A9C SUBA #$04 ; 4픽셀 이내면
        sec
        sbc #$04
        ; 9A9E CMPA <<1,U ; 왼쪽 가장자리까지의 거리
        ldy #1
        cmp (rU),y
        ; 9AA0 BCS seat_push_x ; 왼쪽으로 비켜 간다
        bcc seat_push_x
        ; 9AA2 LDB <<2,U ; 오른쪽 가장자리 + 1
        tax
        ldy #2
        lda (rU),y
        sta z:rB
        sax
        ; 9AA4 INCB
        inc z:rB
        ; 9AA5 ADDA #$08 ; -4 + 8 = 4픽셀
        clc
        adc #$08
        ; 9AA7 CMPA <<2,U ; 오른쪽 가장자리까지의 거리
        ldy #2
        cmp (rU),y
        ; 9AA9 BCS seat_hit ; 가장자리에서 멀면 그대로 막힌다
        bcc seat_hit
seat_push_x:
        ; 9AAB STB <<-$0C,X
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
        ; 9AAD STB <$1C,X ; 두 번째 스프라이트도
        tax
        lda z:rB
        ldy #28
        sta (rX),y
        sax
        ; 9AB0 BRA seat_hit
        bra seat_hit
seat_hit:
        ; 9AB2 COMA  ; 막힘
        eor #$FF
        sec
        ; 9AB3 RTS
        rts
seat_next:
        ; 9AB6 LEAU <<9,U ; 9바이트 항목
        tay
        clc
        lda z:rU
        adc #9
        sta z:rU
        bcc L392_
        inc z:rU+1
L392_:
        tya
        ; 9AB8 TST ,U ; 0 = 줄의 끝
        tax
        lda (rU)
        sax
        ; 9ABA LBNE seat_loop ; 다음 가구를 검사
        beq *+5
        jmp seat_loop
        ; 9ABE CLRA  ; 겹치는 가구가 없다
        cla
        clc
        ; 9ABF RTS
        rts
obstacle_room:
        ; 9B02 LDU <zone_ptr ; 이 방의 장애물 표
        ldx a:zone_ptr+1
        stx z:rU
        ldx a:zone_ptr
        stx z:rU+1

; ---- check_obstacles: 장애물 표(4바이트 항목: Y 위, Y 아래, X 왼쪽, X 오른쪽, 0으로 끝)와 겹치는지 검사한다
; 겹치면 캐리 1. 걷는 객체(+$27이 0이 아님)는 가까운 가장자리로 8픽셀까지 비켜 세운다.
check_obstacles:
        ; 9B04 TST ,U ; 표의 끝
        lda (rU)
        ; 9B06 BEQ obstacle_clear ; 끝이면 통과
        bne *+5
        jmp obstacle_clear
        ; 9B08 LDA <<-$0C,X ; A = X좌표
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
        ; 9B0A LDB <<-$0A,X ; B = Y좌표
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
        ; 9B0C CMPA <<2,U ; 왼쪽 끝보다 왼쪽
        ldy #2
        cmp (rU),y
        ; 9B0E BCS obstacle_next
        bcs *+5
        jmp obstacle_next
        ; 9B10 CMPA <<3,U ; 오른쪽 끝보다 오른쪽
        ldy #3
        cmp (rU),y
        ; 9B12 BHI obstacle_next
        beq L395_
        bcc *+5
        jmp obstacle_next
L395_:
        ; 9B14 CMPB ,U ; 위 끝보다 위
        lda z:rB
        cmp (rU)
        ; 9B16 BHI obstacle_next
        beq L396_
        bcc *+5
        jmp obstacle_next
L396_:
        ; 9B18 CMPB <<1,U ; 아래 끝보다 아래
        lda z:rB
        ldy #1
        cmp (rU),y
        ; 9B1A BCS obstacle_next
        bcs *+5
        jmp obstacle_next
        ; 9B1C LDA <$17,X ; +$27(종류와 속도)이 0이면 던져진 물건
        ldy #23
        lda (rX),y
        ; 9B1F BNE obstacle_push
        bne obstacle_push
        ; 9B21 COMA  ; 위치를 고치지 않고 닿음만 알린다
        eor #$FF
        sec
        ; 9B22 RTS
        rts
obstacle_push:
        ; 9B23 LDA <<-3,X ; 걷는 방향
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
        ; 9B25 BITA #$01 ; 비트 0 = 상하 방향
        bit #$01
        ; 9B27 BNE obstacle_push_side ; 상하면 X를 고친다
        bne obstacle_push_side
        ; 9B29 LDA <<-$0A,X ; 좌우로 걷다가 부딪혔다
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
        ; 9B2B LDB ,U ; 위쪽 가장자리 + 1
        tax
        lda (rU)
        sta z:rB
        sax
        ; 9B2D INCB
        inc z:rB
        ; 9B2E ADDA #$08 ; 8픽셀 이내면
        clc
        adc #$08
        ; 9B30 CMPA ,U ; 위 가장자리까지의 거리
        cmp (rU)
        ; 9B32 BHI obstacle_push_y ; 위로 비켜 간다
        beq L397_
        bcs obstacle_push_y
L397_:
        ; 9B34 LDB <<1,U ; 아래쪽 가장자리 - 1
        tax
        ldy #1
        lda (rU),y
        sta z:rB
        sax
        ; 9B36 DECB
        dec z:rB
        ; 9B37 SUBA #$10 ; 8 - 16 = -8픽셀
        sec
        sbc #$10
        ; 9B39 CMPA <<1,U ; 아래 가장자리까지의 거리
        ldy #1
        cmp (rU),y
        ; 9B3B BHI obstacle_hit ; 가장자리에서 멀면 그대로
        beq L398_
        bcc *+5
        jmp obstacle_hit
L398_:
obstacle_push_y:
        ; 9B3D STB <<-$0A,X ; 가장자리에 맞춘다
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
        lda z:rB
        sta (rP)
        sax
        ; 9B3F ADDB #$10
        tax
        lda z:rB
        clc
        adc #$10
        sta z:rB
        sax
        ; 9B41 STB <$1E,X ; 두 번째 스프라이트도
        tax
        lda z:rB
        ldy #30
        sta (rX),y
        sax
        ; 9B44 BRA obstacle_hit
        bra obstacle_hit
obstacle_push_side:
        ; 9B46 LDA <<-$0C,X ; 상하로 걷다가 부딪혔다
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
        ; 9B48 LDB <<2,U ; 왼쪽 가장자리 - 1
        tax
        ldy #2
        lda (rU),y
        sta z:rB
        sax
        ; 9B4A DECB
        dec z:rB
        ; 9B4B SUBA #$08 ; 8픽셀 이내면
        sec
        sbc #$08
        ; 9B4D CMPA <<2,U ; 왼쪽 가장자리까지의 거리
        ldy #2
        cmp (rU),y
        ; 9B4F BCS obstacle_push_x ; 왼쪽으로 비켜 간다
        bcc obstacle_push_x
        ; 9B51 LDB <<3,U ; 오른쪽 가장자리 + 1
        tax
        ldy #3
        lda (rU),y
        sta z:rB
        sax
        ; 9B53 INCB
        inc z:rB
        ; 9B54 ADDA #$10 ; -8 + 16 = 8픽셀
        clc
        adc #$10
        ; 9B56 CMPA <<3,U ; 오른쪽 가장자리까지의 거리
        ldy #3
        cmp (rU),y
        ; 9B58 BCS obstacle_hit ; 가장자리에서 멀면 그대로
        bcc obstacle_hit
obstacle_push_x:
        ; 9B5A STB <<-$0C,X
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
        ; 9B5C STB <$1C,X ; 두 번째 스프라이트도
        tax
        lda z:rB
        ldy #28
        sta (rX),y
        sax
        ; 9B5F BRA obstacle_hit
        bra obstacle_hit
obstacle_hit:
        ; 9B61 COMA  ; 막힘
        eor #$FF
        sec
        ; 9B62 RTS
        rts
obstacle_next:
        ; 9B65 LEAU <<4,U ; 다음 항목
        tay
        clc
        lda z:rU
        adc #4
        sta z:rU
        bcc L399_
        inc z:rU+1
L399_:
        tya
        ; 9B67 LDA ,U ; 끝 표시인가
        lda (rU)
        ; 9B69 BNE check_obstacles ; 0이 아니면 계속
        beq *+5
        jmp check_obstacles
obstacle_clear:
        ; 9B6B CLRA  ; 겹치지 않았다
        cla
        clc
        ; 9B6C RTS
        rts
