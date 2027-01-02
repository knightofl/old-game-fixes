; CODE3: 아케이드 코드 b0:7AFA - b0:7D60 를 옮긴 것(원본: src/main/hiscore_entry.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 게임 단계 7(마지막 게임 뒤), 하위 단계 2: 두 점수를 순위에 끼워 넣고, 표를 그리고, 글자 3개 입력을 준비한다.
; 작업 영역 $3300: 플레이어당 5바이트: +0 색(3 = 플레이어 1, 2 = 플레이어 2, 0 = 목록에 없음), +1 워드 순위표의 다음 글자, +3 워드 그 타일 주소. +$10 입력한 글자 수.
name_entry_init:
        ; b0:7AFA TST <clear_busy
        ldx z:clear_busy
        ; b0:7AFC LBNE b0_loc_7BC0 ; 아직 화면을 지우는 중
        beq *+5
        jmp b0_loc_7BC0
        ; b0:7B00 LDX #p1_score ; 플레이어 1의 점수
        ldx #<(p1_score)
        stx z:rX
        ldx #>(p1_score)
        stx z:rX+1
        ; b0:7B03 LDY #hs_p1_colour
        ldx #<(hs_p1_colour)
        stx z:rY
        ldx #>(hs_p1_colour)
        stx z:rY+1
        ; b0:7B07 LDU #rank_table_score ; 첫 순위 항목의 점수 부분
        ldx #<(rank_table_score)
        stx z:rU
        ldx #>(rank_table_score)
        stx z:rU+1
        ; b0:7B0A LDA #$02 ; 플레이어 1 = 2, 플레이어 2 = 1
        lda #$02
        ; b0:7B0C STA <tmp54
        sta z:tmp54
        ; b0:7B0E CLR <tmp55 ; tmp55: 순위 0-7
        stz z:tmp55
        ; b0:7B10 LDA #$0F ; 처음에는 느린 깜박임
        lda #$0F
        ; b0:7B12 STA <$11,Y
        ldy #17
        sta (rY),y
        ; b0:7B15 STA <$16,Y ; 순위 $0F: 목록에 없음
        ldy #22
        sta (rY),y
        ; b0:7B18 STA <$17,Y
        ldy #23
        sta (rY),y
b0_loc_7B1B:
        ; b0:7B1B LDD ,X ; BCD 4바이트 비교
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b0:7B1D SUBD ,U
        tax
        sec
        lda z:rB
        ldy #1
        sbc (rU),y
        sta z:rB
        txa
        dey
        sbc (rU),y
        tax
        ora z:rB
        sax
        ; b0:7B1F BCS b0_loc_7B29 ; 더 낮음: 다음 순위
        bcc b0_loc_7B29
        ; b0:7B21 BHI b0_loc_7B35 ; 더 높음: 여기에 끼워 넣는다
        beq L130_
        bcs b0_loc_7B35
L130_:
        ; b0:7B23 LDD <<2,X
        ldy #3
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b0:7B25 SUBD <<2,U
        tax
        sec
        lda z:rB
        ldy #3
        sbc (rU),y
        sta z:rB
        txa
        dey
        sbc (rU),y
        ; b0:7B27 BCC b0_loc_7B35 ; 같은 점수: 새것이 앞선다
        bcs b0_loc_7B35
b0_loc_7B29:
        ; b0:7B29 LEAU <<8,U ; 다음 항목
        tay
        clc
        lda z:rU
        adc #8
        sta z:rU
        bcc L131_
        inc z:rU+1
L131_:
        tya
        ; b0:7B2B INC <tmp55
        inc z:tmp55
        ; b0:7B2D LDA <tmp55
        lda z:tmp55
        ; b0:7B2F CMPA #$08 ; 항목 8개
        cmp #$08
        ; b0:7B31 BNE b0_loc_7B1B
        bne b0_loc_7B1B
        ; b0:7B33 BRA b0_loc_7B78 ; 점수가 모자람
        jmp b0_loc_7B78
b0_loc_7B35:
        ; b0:7B35 LEAU <<-4,U ; 항목의 시작: 이름
        tay
        sec
        lda z:rU
        sbc #4
        sta z:rU
        bcs L132_
        dec z:rU+1
L132_:
        tya
        ; b0:7B37 STU <<1,Y
        lda z:rU+1
        ldy #1
        sta (rY),y
        lda z:rU
        iny
        sta (rY),y
        ; b0:7B39 CMPU #$1158 ; 마지막 항목: 옮길 것 없음
        ldx z:rU+1
        cpx #$11
        bne L133_
        ldx z:rU
        cpx #$58
L133_:
        ; b0:7B3D BEQ b0_loc_7B4F
        beq b0_loc_7B4F
        ; b0:7B3F PSHS U
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; b0:7B41 LDU #rank_table_last ; 여기부터 모든 항목을 하나씩 아래로 옮긴다
        ldx #<(rank_table_last)
        stx z:rU
        ldx #>(rank_table_last)
        stx z:rU+1
b0_loc_7B44:
        ; b0:7B44 LDA ,-U
        ldx z:rU
        bne L134_
        dec z:rU+1
L134_:
        dec z:rU
        lda (rU)
        ; b0:7B46 STA <<8,U ; 마지막 항목은 빠진다
        ldy #8
        sta (rU),y
        ; b0:7B48 CMPU <<1,Y
        tax
        lda z:rU+1
        ldy #1
        cmp (rY),y
        bne L135_
        lda z:rU
        iny
        cmp (rY),y
L135_:
        sax
        ; b0:7B4B BHI b0_loc_7B44
        beq L136_
        bcs b0_loc_7B44
L136_:
        ; b0:7B4D PULS U
        plx
        stx z:rU+1
        plx
        stx z:rU
b0_loc_7B4F:
        ; b0:7B4F INC hs_players ; 이름을 입력할 플레이어 한 명 더
        inc a:hs_players
        ; b0:7B52 LDD #$1111 ; "AAA" (타일 $11 = A)
        ldx #$11
        stx z:rB
        lda #$11
        ; b0:7B55 STD ,U
        sta (rU)
        tax
        lda z:rB
        ldy #1
        sta (rU),y
        sax
        ; b0:7B57 STD <<2,U
        ldy #2
        sta (rU),y
        lda z:rB
        iny
        sta (rU),y
        ; b0:7B59 LDD ,X ; 점수를 복사
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b0:7B5B STD <<4,U
        ldy #4
        sta (rU),y
        lda z:rB
        iny
        sta (rU),y
        ; b0:7B5D LDD <<2,X
        ldy #3
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b0:7B5F STD <<6,U
        ldy #6
        sta (rU),y
        lda z:rB
        iny
        sta (rU),y
        ; b0:7B61 LDU #K1_TILE_A+$229 ; 1위 첫 글자의 타일
        ldx #$29
        stx z:rU
        ldx #$26
        stx z:rU+1
        ; b0:7B64 LDA <tmp55
        lda z:tmp55
        ; b0:7B66 LSLA  ; 순위당 2열
        asl a
        ; b0:7B67 LEAU A,U
        clx
        tay
        bpl L137_
        dex
L137_:
        clc
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        ; b0:7B69 STU <<3,Y
        lda z:rU+1
        ldy #3
        sta (rY),y
        lda z:rU
        iny
        sta (rY),y
        ; b0:7B6B LDA <tmp54 ; 색 3 또는 2
        lda z:tmp54
        ; b0:7B6D INCA
        inc a
        ; b0:7B6E STA ,Y
        sta (rY)
        ; b0:7B70 DECA
        dec a
        ; b0:7B71 DECA
        dec a
        ; b0:7B72 LSLA
        asl a
        ; b0:7B73 LDU #name_rank_table ; 0 = 플레이어 2, 1 = 플레이어 1
        ldx #<(name_rank_table)
        stx z:rU
        ldx #>(name_rank_table)
        stx z:rU+1
        ; b0:7B76 JSR [A,U]
        tax
        jsr JT_b0_7B76
b0_loc_7B78:
        ; b0:7B78 LEAX <<$0C,X ; 다음 플레이어
        tay
        clc
        lda z:rX
        adc #12
        sta z:rX
        bcc L138_
        inc z:rX+1
L138_:
        tya
        ; b0:7B7A LEAY <<5,Y
        tay
        clc
        lda z:rY
        adc #5
        sta z:rY
        bcc L139_
        inc z:rY+1
L139_:
        tya
        ; b0:7B7C LDU #rank_table_score ; 맨 위부터 다시 찾는다
        ldx #<(rank_table_score)
        stx z:rU
        ldx #>(rank_table_score)
        stx z:rU+1
        ; b0:7B7F CLR <tmp55
        stz z:tmp55
        ; b0:7B81 DEC <tmp54
        dec z:tmp54
        ; b0:7B83 BNE b0_loc_7B1B
        beq *+5
        jmp b0_loc_7B1B
        ; b0:7B85 LDA hs_players ; 목록에 든 사람이 있나?
        lda a:hs_players
        ; b0:7B88 BEQ b0_loc_7BBA
        beq b0_loc_7BBA
        ; b0:7B8A LDB #$45 ; 사운드 $45
        ldx #$45
        stx z:rB
        ; b0:7B8C JSR sound_request_b0
        jsr sound_request_b0
        ; b0:7B8F LDD #$0200 ; 글자 색 0
        stz z:rB
        lda #$02
        ; b0:7B92 JSR cmd_add_b0
        jsr far_s_cmd_add_b0
        ; b0:7B95 LDD #$0107 ; 메시지 7(그림 문자)
        ldx #$07
        stx z:rB
        lda #$01
        ; b0:7B98 JSR cmd_add_b0
        jsr far_s_cmd_add_b0
        ; b0:7B9B LDD #$0D00 ; 명령 $0D: 순위표
        stz z:rB
        lda #$0D
        ; b0:7B9E JSR cmd_add_b0
        jsr far_s_cmd_add_b0
        ; b0:7BA1 LDD #$010A ; 메시지 $0A
        ldx #$0A
        stx z:rB
        lda #$01
        ; b0:7BA4 JSR cmd_add_b0
        jsr far_s_cmd_add_b0
        ; b0:7BA7 LDD #$1003 ; 명령 $10: 두 점수와 최고 점수
        ldx #$03
        stx z:rB
        lda #$10
        ; b0:7BAA JSR cmd_add_b0
        jsr far_s_cmd_add_b0
        ; b0:7BAD LDY #hs_p1_colour ; 각 플레이어의 줄을 색칠한다
        ldx #<(hs_p1_colour)
        stx z:rY
        ldx #>(hs_p1_colour)
        stx z:rY+1
        ; b0:7BB1 BSR name_line_colour
        jsr name_line_colour
        ; b0:7BB3 LEAY <<5,Y
        tay
        clc
        lda z:rY
        adc #5
        sta z:rY
        bcc L140_
        inc z:rY+1
L140_:
        tya
        ; b0:7BB5 BSR name_line_colour
        jsr name_line_colour
        ; b0:7BB7 INC <sub_step ; 하위 단계 3: 이름 입력
        inc a:sub_step
        ; b0:7BB9 RTS
        rts
b0_loc_7BBA:
        ; b0:7BBA INC <sub_step ; 아무도 없음: 하위 단계 5, 어트랙트 모드로 돌아감
        inc a:sub_step
        ; b0:7BBC INC <sub_step
        inc a:sub_step
        ; b0:7BBE INC <sub_step
        inc a:sub_step
b0_loc_7BC0:
        ; b0:7BC0 RTS
        rts

; 플레이어 기록 Y의 순위 줄을 색칠한다, 20 글자.
name_line_colour:
        ; b0:7BC1 LDB #$14
        ldx #$14
        stx z:rB
        ; b0:7BC3 LDA ,Y ; 목록에 없음
        lda (rY)
        ; b0:7BC5 BEQ b0_loc_7BD7
        beq b0_loc_7BD7
        ; b0:7BC7 LDU <<3,Y
        tax
        ldy #3
        lda (rY),y
        sta z:rU+1
        iny
        lda (rY),y
        sta z:rU
        sax
        ; b0:7BC9 LEAU >$E0,U ; 이름에서 7글자 왼쪽
        tay
        clc
        lda z:rU
        adc #224
        sta z:rU
        bcc L141_
        inc z:rU+1
L141_:
        tya
b0_loc_7BCD:
        ; b0:7BCD STA >-$400,U ; 색 RAM
        ldx #$00
        ldy #$FC
        jsr vpokeU
        ; b0:7BD1 LEAU <-$20,U ; 오른쪽 다음 글자
        tay
        sec
        lda z:rU
        sbc #32
        sta z:rU
        bcs L142_
        dec z:rU+1
L142_:
        tya
        ; b0:7BD4 DECB
        dec z:rB
        ; b0:7BD5 BNE b0_loc_7BCD
        bne b0_loc_7BCD
b0_loc_7BD7:
        ; b0:7BD7 RTS
        rts

; 플레이어 1의 순위를 기억한다.
name_rank_p1:
        ; b0:7BDC LDA <tmp55
        lda z:tmp55
        ; b0:7BDE STA hs_p1_rank
        sta a:hs_p1_rank
        ; b0:7BE1 RTS
        rts

; 플레이어 2의 순위를 기억한다; 플레이어 1과 같거나 위면 그 항목이 하나 내려갔으므로 플레이어 1의 포인터도 옮긴다.
; 버그: 순위는 0-7인데 "목록에서 빠짐"을 8이 아니라 9로 검사한다: 마지막 자리에서 밀려난 플레이어 1이 표 뒤의 $1160 에 KONAMI 로고의 타일로 이름을 계속 입력한다(관찰, 점수는 강제; analysis/bugs/maps.md)
name_rank_p2:
        ; b0:7BE2 LDA <tmp55
        lda z:tmp55
        ; b0:7BE4 STA hs_p2_rank
        sta a:hs_p2_rank
        ; b0:7BE7 CMPA hs_p1_rank
        cmp a:hs_p1_rank
        ; b0:7BEA BHI b0_loc_7C0E ; 플레이어 2가 더 낮음: 바뀌는 것 없음
        beq L143_
        bcs b0_loc_7C0E
L143_:
        ; b0:7BEC LDD hs_p1_name_ptr ; 다음 순위 항목
        ldx a:hs_p1_name_ptr+1
        stx z:rB
        lda a:hs_p1_name_ptr
        ; b0:7BEF ADDD #$0008
        tax
        clc
        lda z:rB
        adc #$08
        sta z:rB
        txa
        adc #$00
        ; b0:7BF2 STD hs_p1_name_ptr
        sta a:hs_p1_name_ptr
        ldx z:rB
        stx a:hs_p1_name_ptr+1
        ; b0:7BF5 LDD hs_p1_tile_ptr ; 화면의 다음 줄
        ldx a:hs_p1_tile_ptr+1
        stx z:rB
        lda a:hs_p1_tile_ptr
        ; b0:7BF8 ADDD #$0002
        tax
        clc
        lda z:rB
        adc #$02
        sta z:rB
        txa
        adc #$00
        ; b0:7BFB STD hs_p1_tile_ptr
        sta a:hs_p1_tile_ptr
        ldx z:rB
        stx a:hs_p1_tile_ptr+1
        ; b0:7BFE INC hs_p1_rank ; 플레이어 1의 순위
        inc a:hs_p1_rank
        ; b0:7C01 LDA hs_p1_rank
        lda a:hs_p1_rank
        ; b0:7C04 CMPA #$09 ; 순위 7에서는 여기에 오지 않음(8이 됨)
        cmp #$09
        ; b0:7C06 BNE b0_loc_7C0E
        bne b0_loc_7C0E
        ; b0:7C08 CLR hs_p1_colour ; 플레이어 1이 목록 밖: 한계값이 잘못되어 여기에 오지 않음
        stz a:hs_p1_colour
        ; b0:7C0B DEC hs_players
        dec a:hs_players
b0_loc_7C0E:
        ; b0:7C0E RTS
        rts

; 게임 단계 7, 하위 단계 3: 이름 입력. 8프레임마다 스틱으로 글자를 바꾸고, 버튼(매 프레임 검사)으로 확정한다. 스타트 버튼이나 $FF * 8프레임 경과로 끝난다.
name_entry:
        ; b0:7C0F LDA <sys_input_prev
        lda z:sys_input_prev
        ; b0:7C11 COMA
        eor #$FF
        ; b0:7C12 ANDA <sys_input ; 스타트 1 또는 2가 새로 눌림
        and z:sys_input
        ; b0:7C14 ANDA #$18
        and #$18
        ; b0:7C16 LBNE b0_loc_7CD6 ; 이름 입력을 끝낸다
        beq *+5
        jmp b0_loc_7CD6
        ; b0:7C1A LDA <frame_count
        lda a:frame_count
        ; b0:7C1C ANDA #$07
        and #$07
        ; b0:7C1E CMPA #$07 ; 8프레임마다
        cmp #$07
        ; b0:7C20 BNE b0_loc_7C4E
        bne b0_loc_7C4E
        ; b0:7C22 LDY #hs_p1_colour ; 플레이어 1
        ldx #<(hs_p1_colour)
        stx z:rY
        ldx #>(hs_p1_colour)
        stx z:rY+1
        ; b0:7C26 LDX #p1_input
        ldx #<(p1_input)
        stx z:rX
        ldx #>(p1_input)
        stx z:rX+1
        ; b0:7C29 BSR name_change_letter
        jsr name_change_letter
        ; b0:7C2B LEAY <<5,Y ; 플레이어 2
        tay
        clc
        lda z:rY
        adc #5
        sta z:rY
        bcc L144_
        inc z:rY+1
L144_:
        tya
        ; b0:7C2D LDX #p2_input
        ldx #<(p2_input)
        stx z:rX
        ldx #>(p2_input)
        stx z:rX+1
        ; b0:7C30 BSR name_change_letter
        jsr name_change_letter
        ; b0:7C32 INC hs_time ; 8프레임 단위의 시간
        inc a:hs_time
        ; b0:7C35 LDA hs_time
        lda a:hs_time
        ; b0:7C38 CMPA #$FF ; 시간 지남
        cmp #$FF
        ; b0:7C3A LBEQ b0_loc_7CD6
        bne *+5
        jmp b0_loc_7CD6
        ; b0:7C3E ANDA #$C0 ; 시간의 4분의 1이 지날 때마다 ...
        and #$C0
        ; b0:7C40 CMPA hs_time_quarter
        cmp a:hs_time_quarter
        ; b0:7C43 LBEQ b0_loc_7CDA
        bne *+5
        jmp b0_loc_7CDA
        ; b0:7C47 STA hs_time_quarter ; ... 그것을 기억하고 ...
        sta a:hs_time_quarter
        ; b0:7C4A LSR hs_flash_mask ; ... 두 배 빠르게 깜박인다
        lsr a:hs_flash_mask
        ; b0:7C4D RTS
        rts
b0_loc_7C4E:
        ; b0:7C4E LDY #hs_p1_colour ; 그 밖의 프레임: 깜박임과 버튼만
        ldx #<(hs_p1_colour)
        stx z:rY
        ldx #>(hs_p1_colour)
        stx z:rY+1
        ; b0:7C52 LDX #p1_input
        ldx #<(p1_input)
        stx z:rX
        ldx #>(p1_input)
        stx z:rX+1
        ; b0:7C55 BSR name_flash_button
        jsr name_flash_button
        ; b0:7C57 LEAY <<5,Y
        tay
        clc
        lda z:rY
        adc #5
        sta z:rY
        bcc L145_
        inc z:rY+1
L145_:
        tya
        ; b0:7C59 LDX #p2_input ; 플레이어 2
        ldx #<(p2_input)
        stx z:rX
        ldx #>(p2_input)
        stx z:rX+1
        ; b0:7C5C BSR name_flash_button
        jsr name_flash_button
        ; b0:7C5E RTS
        rts

; Y = 플레이어의 기록, X = 입력 바이트. 스틱 오른쪽: 다음 글자, 왼쪽: 이전 글자.
name_change_letter:
        ; b0:7C5F LDA ,Y
        lda (rY)
        ; b0:7C61 LBEQ b0_loc_7CDA ; 이 플레이어는 입력하지 않음
        bne *+5
        jmp b0_loc_7CDA
        ; b0:7C65 JSR name_flash_letter ; 글자를 깜박인다
        jsr name_flash_letter
        ; b0:7C68 LDU <<3,Y
        ldy #3
        lda (rY),y
        sta z:rU+1
        iny
        lda (rY),y
        sta z:rU
        ; b0:7C6A LDA ,U ; 현재 글자의 타일
        ldx #0
        ldy #0
        jsr vpeekU
        ; b0:7C6C LDB ,X
        tax
        lda (rX)
        sta z:rB
        sax
        ; b0:7C6E BITB #$02 ; 오른쪽
        tax
        lda z:rB
        and #$02
        sax
        ; b0:7C70 BNE b0_loc_7C77
        bne b0_loc_7C77
        ; b0:7C72 BITB #$01 ; 왼쪽
        tax
        lda z:rB
        and #$01
        sax
        ; b0:7C74 BNE b0_loc_7C80
        bne b0_loc_7C80
        ; b0:7C76 RTS
        rts
b0_loc_7C77:
        ; b0:7C77 INCA
        inc a
        ; b0:7C78 CMPA #$2C ; 타일 $0D-$2B, 그다음은 처음으로
        cmp #$2C
        ; b0:7C7A BNE b0_loc_7C87
        bne b0_loc_7C87
        ; b0:7C7C LDA #$0D
        lda #$0D
        ; b0:7C7E BRA b0_loc_7C87
        bra b0_loc_7C87
b0_loc_7C80:
        ; b0:7C80 DECA
        dec a
        ; b0:7C81 CMPA #$0C ; 첫 글자보다 아래: 마지막 글자
        cmp #$0C
        ; b0:7C83 BNE b0_loc_7C87
        bne b0_loc_7C87
        ; b0:7C85 LDA #$2B
        lda #$2B
b0_loc_7C87:
        ; b0:7C87 STA ,U ; 표시한다
        ldx #$00
        ldy #$00
        jsr vpokeU
        ; b0:7C89 BRA b0_loc_7C91
        bra b0_loc_7C91
name_flash_button:
        ; b0:7C8B LDA ,Y
        lda (rY)
        ; b0:7C8D BEQ b0_loc_7CDA ; 이 플레이어는 입력하지 않음
        bne *+5
        jmp b0_loc_7CDA
        ; b0:7C8F BSR name_flash_letter
        jsr name_flash_letter
b0_loc_7C91:
        ; b0:7C91 LDA <<4,X ; +4: 이전 프레임의 입력
        ldy #4
        lda (rX),y
        ; b0:7C93 COMA
        eor #$FF
        ; b0:7C94 ANDA ,X
        and (rX)
        ; b0:7C96 ANDA #$30 ; 버튼 1 또는 2가 새로 눌림
        and #$30
        ; b0:7C98 BEQ b0_loc_7CDA
        bne *+5
        jmp b0_loc_7CDA
        ; b0:7C9A PSHS Y
        ; b0:7C9C LDB #$3A ; 사운드 $3A
        ldx #$3A
        stx z:rB
        ; b0:7C9E JSR sound_request_b0
        jsr sound_request_b0
        ; b0:7CA1 PULS Y
        ; b0:7CA3 LDU <<3,Y
        ldy #3
        lda (rY),y
        sta z:rU+1
        iny
        lda (rY),y
        sta z:rU
        ; b0:7CA5 CLR >-$400,U ; 확정된 글자: 색 0
        ldx #$00
        ldy #$FC
        jsr vpokeZU
        ; b0:7CA9 LDA ,U
        ldx #0
        ldy #0
        jsr vpeekU
        ; b0:7CAB LEAU <-$20,U ; 화면의 다음 위치
        tay
        sec
        lda z:rU
        sbc #32
        sta z:rU
        bcs L146_
        dec z:rU+1
L146_:
        tya
        ; b0:7CAE STU <<3,Y
        tax
        lda z:rU+1
        ldy #3
        sta (rY),y
        lda z:rU
        iny
        sta (rY),y
        txa
        ; b0:7CB0 LDU <<1,Y
        tax
        ldy #1
        lda (rY),y
        sta z:rU+1
        iny
        lda (rY),y
        sta z:rU
        sax
        ; b0:7CB2 STA ,U+ ; 글자를 순위표에 저장
        sta (rU)
        inc z:rU
        bne L147_
        inc z:rU+1
L147_:
        ; b0:7CB4 STU <<1,Y
        lda z:rU+1
        ldy #1
        sta (rY),y
        lda z:rU
        iny
        sta (rY),y
        ; b0:7CB6 INC <$10,Y ; 입력한 글자 수
        ldy #16
        lda (rY),y
        inc a
        sta (rY),y
        ; b0:7CB9 LDA <$10,Y
        ldy #16
        lda (rY),y
        ; b0:7CBC CMPA #$03 ; 세 글자
        cmp #$03
        ; b0:7CBE BNE b0_loc_7CDA
        bne b0_loc_7CDA
        ; b0:7CC0 LDA ,Y ; 마지막 깜박임에 쓸 색을 +1에 둔다
        lda (rY)
        ; b0:7CC2 STA <<1,Y
        ldy #1
        sta (rY),y
        ; b0:7CC4 CLR ,Y ; 이 플레이어는 끝남
        cla
        sta (rY)
        ; b0:7CC6 DEC hs_players
        dec a:hs_players
        ; b0:7CC9 BNE b0_loc_7CDA ; 다른 플레이어는 아직 입력 중
        bne b0_loc_7CDA
        ; b0:7CCB CLR hs_time ; 시간 카운터를 다시 시작
        stz a:hs_time
        ; b0:7CCE LDB #$80 ; 사운드 $80
        ldx #$80
        stx z:rB
        ; b0:7CD0 JSR sound_request_b0
        jsr sound_request_b0
        ; b0:7CD3 INC <sub_step ; 하위 단계 4: 마지막 깜박임
        inc a:sub_step
        ; b0:7CD5 RTS
        rts
b0_loc_7CD6:
        ; b0:7CD6 INC <sub_step ; 하위 단계 두 개 앞으로: 끝
        inc a:sub_step
        ; b0:7CD8 INC <sub_step
        inc a:sub_step
b0_loc_7CDA:
        ; b0:7CDA RTS
        rts

; 게임 단계 7, 하위 단계 4: 새 항목의 줄을 $D0 프레임 동안 또는 스타트 버튼을 누를 때까지 깜박인다. 그 뒤 874E 가 어트랙트 모드로 되돌린다.
name_entry_end:
        ; b0:7CDB LDY #hs_p1_colour
        ldx #<(hs_p1_colour)
        stx z:rY
        ldx #>(hs_p1_colour)
        stx z:rY+1
        ; b0:7CDF BSR name_flash_line ; 플레이어 1
        jsr name_flash_line
        ; b0:7CE1 LEAY <<5,Y
        tay
        clc
        lda z:rY
        adc #5
        sta z:rY
        bcc L148_
        inc z:rY+1
L148_:
        tya
        ; b0:7CE3 BSR name_flash_line ; 플레이어 2
        jsr name_flash_line
        ; b0:7CE5 LDA <sys_input_prev
        lda z:sys_input_prev
        ; b0:7CE7 COMA
        eor #$FF
        ; b0:7CE8 ANDA <sys_input ; 스타트 1 또는 2가 새로 눌림
        and z:sys_input
        ; b0:7CEA ANDA #$18
        and #$18
        ; b0:7CEC BNE b0_loc_7CF8
        bne b0_loc_7CF8
        ; b0:7CEE INC hs_time
        inc a:hs_time
        ; b0:7CF1 LDA hs_time
        lda a:hs_time
        ; b0:7CF4 CMPA #$D0 ; $D0프레임
        cmp #$D0
        ; b0:7CF6 BNE b0_loc_7CFA
        bne b0_loc_7CFA
b0_loc_7CF8:
        ; b0:7CF8 INC <sub_step ; 하위 단계 5
        inc a:sub_step
b0_loc_7CFA:
        ; b0:7CFA RTS
        rts

; frame_count 에서 hs_flash_mask 의 비트가 모두 1일 때마다 현재 글자의 색을 0과 플레이어 색 사이에서 바꾼다.
name_flash_letter:
        ; b0:7CFB LDA <frame_count
        lda a:frame_count
        ; b0:7CFD ANDA hs_flash_mask
        and a:hs_flash_mask
        ; b0:7D00 CMPA hs_flash_mask
        cmp a:hs_flash_mask
        ; b0:7D03 BNE b0_loc_7D42 ; 아직 아님
        beq *+5
        jmp b0_loc_7D42
        ; b0:7D05 LDU <<3,Y
        ldy #3
        lda (rY),y
        sta z:rU+1
        iny
        lda (rY),y
        sta z:rU
        ; b0:7D07 LDA >-$400,U ; 글자의 색
        ldx #0
        ldy #$FC
        jsr vpeekU
        ; b0:7D0B EORA ,Y ; 같음: 결과 0
        eor (rY)
        ; b0:7D0D BEQ b0_loc_7D11
        beq b0_loc_7D11
        ; b0:7D0F LDA ,Y ; 아니면 플레이어 색
        lda (rY)
b0_loc_7D11:
        ; b0:7D11 STA >-$400,U
        ldx #$00
        ldy #$FC
        jsr vpokeU
        ; b0:7D15 RTS
        rts

; 줄 전체(20 글자)에 같은 일을 8프레임마다 한다. 색은 +1에 있다. 4 이상 = 포인터, 이 플레이어는 아직 끝나지 않았다.
name_flash_line:
        ; b0:7D16 LDA <<1,Y ; 0: 목록에 든 적 없음
        ldy #1
        lda (rY),y
        ; b0:7D18 BEQ b0_loc_7D42
        beq b0_loc_7D42
        ; b0:7D1A CMPA #$04 ; 이름 입력이 끝나지 않음
        cmp #$04
        ; b0:7D1C BCC b0_loc_7D42
        bcs b0_loc_7D42
        ; b0:7D1E LDA <frame_count
        lda a:frame_count
        ; b0:7D20 ANDA #$07
        and #$07
        ; b0:7D22 CMPA #$07 ; 8프레임마다
        cmp #$07
        ; b0:7D24 BNE b0_loc_7D42
        bne b0_loc_7D42
        ; b0:7D26 LDB #$14
        ldx #$14
        stx z:rB
        ; b0:7D28 LDU <<3,Y
        ldy #3
        lda (rY),y
        sta z:rU+1
        iny
        lda (rY),y
        sta z:rU
        ; b0:7D2A LEAU >$140,U ; 이름 끝에서 왼쪽으로 10 글자
        tay
        clc
        lda z:rU
        adc #<(320)
        sta z:rU
        lda z:rU+1
        adc #>(320)
        sta z:rU+1
        tya
        ; b0:7D2E LDA >-$400,U ; 첫 글자가 전체를 결정
        ldx #0
        ldy #$FC
        jsr vpeekU
        ; b0:7D32 EORA <<1,Y
        ldy #1
        eor (rY),y
        ; b0:7D34 BEQ b0_loc_7D38
        beq b0_loc_7D38
        ; b0:7D36 LDA <<1,Y ; 플레이어 색
        ldy #1
        lda (rY),y
b0_loc_7D38:
        ; b0:7D38 STA >-$400,U
        ldx #$00
        ldy #$FC
        jsr vpokeU
        ; b0:7D3C LEAU <-$20,U ; 다음 문자
        tay
        sec
        lda z:rU
        sbc #32
        sta z:rU
        bcs L149_
        dec z:rU+1
L149_:
        tya
        ; b0:7D3F DECB
        dec z:rB
        ; b0:7D40 BNE b0_loc_7D38
        bne b0_loc_7D38
b0_loc_7D42:
        ; b0:7D42 RTS
        rts

; 소리 B를 요청한다. 고정 ROM의 89A3 과 같다.
sound_request_b0:
        ; b0:7D43 LDA <dsw3_inv
        lda z:dsw3_inv
        ; b0:7D45 BITA #$04 ; 서비스 모드
        bit #$04
        ; b0:7D47 BNE b0_loc_7D51
        bne b0_loc_7D51
        ; b0:7D49 TST <demo_sound_on ; 데모 소리 켜짐
        ldx z:demo_sound_on
        ; b0:7D4B BNE b0_loc_7D51
        bne b0_loc_7D51
        ; b0:7D4D TST <game_running ; 어트랙트 모드에서는 무음
        ldx a:game_running
        ; b0:7D4F BEQ b0_loc_7D60
        beq b0_loc_7D60
b0_loc_7D51:
        ; b0:7D51 LDU <snd_q_write
        ldx a:snd_q_write+1
        stx z:rU
        ldx a:snd_q_write
        stx z:rU+1
        ; b0:7D53 STB ,U+
        lda z:rB
        sta (rU)
        inc z:rU
        bne L150_
        inc z:rU+1
L150_:
        ; b0:7D55 CMPU #$11EF ; 큐 끝에서 되감기
        ldx z:rU+1
        cpx #$11
        bne L151_
        ldx z:rU
        cpx #$EF
L151_:
        ; b0:7D59 BLS b0_loc_7D5E
        bcc b0_loc_7D5E
        beq b0_loc_7D5E
        ; b0:7D5B LDU #snd_queue
        ldx #<(snd_queue)
        stx z:rU
        ldx #>(snd_queue)
        stx z:rU+1
b0_loc_7D5E:
        ; b0:7D5E STU <snd_q_write
        ldx z:rU
        stx a:snd_q_write+1
        ldx z:rU+1
        stx a:snd_q_write
b0_loc_7D60:
        ; b0:7D60 RTS
        rts
