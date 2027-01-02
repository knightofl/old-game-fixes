; CODE1: 아케이드 코드 9D8C - A0C6 를 옮긴 것(원본: src/main/hearts.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- pick_hearts: 주인공이 하트나 물건에 닿았는지 매 프레임 검사한다
; 방 0, 2, 5, 6: 바닥의 하트. 방 4: 객체 속의 하트. 방 5: 둘 다. 방 1, 3(복도): 물건 3개.
; 방 0, 2, 4, 5는 그 방의 방문 카운터($298D-$2990)가 1일 때만 검사한다.
; 한 프레임에 하트 하나만 처리한다.
pick_hearts:
        ; 9D8C LDA <stage ; 방마다 하트가 놓인 방식이 다르다
        lda a:stage
        ; 9D8E BEQ loc_9DAD ; 방 0
        beq loc_9DAD
        ; 9D90 CMPA #$01
        cmp #$01
        ; 9D92 LBEQ pick_hall ; 방 1: 복도
        bne *+5
        jmp pick_hall
        ; 9D96 CMPA #$03
        cmp #$03
        ; 9D98 LBEQ pick_hall ; 방 3: 복도
        bne *+5
        jmp pick_hall
        ; 9D9C CMPA #$04
        cmp #$04
        ; 9D9E BEQ loc_9DB4 ; 방 4: 객체 속의 하트
        beq loc_9DB4
        ; 9DA0 CMPA #$05
        cmp #$05
        ; 9DA2 BEQ loc_9DBD ; 방 5
        beq loc_9DBD
        ; 9DA4 CMPA #$02
        cmp #$02
        ; 9DA6 BEQ loc_9DC1 ; 방 2
        beq loc_9DC1
        ; 9DA8 CMPA #$06
        cmp #$06
        ; 9DAA BEQ pick_floor ; 방 6은 방문 카운터를 보지 않는다
        beq pick_floor
        ; 9DAC RTS  ; 방 7에는 하트가 없다
        rts
loc_9DAD:
        ; 9DAD LDA <visits_room0 ; 방 0의 방문 카운터
        lda a:visits_room0
pick_if_first:
        ; 9DAF CMPA #$01
        cmp #$01
        ; 9DB1 BEQ pick_floor ; 첫 방문일 때만 하트가 있다
        beq pick_floor
        ; 9DB3 RTS
        rts
loc_9DB4:
        ; 9DB4 LDA <visits_stage4 ; 방 4의 방문 카운터
        lda a:visits_stage4
        ; 9DB6 CMPA #$01
        cmp #$01
        ; 9DB8 LBEQ pick_objects ; 바닥 하트 없이 바로 객체 검사로
        bne *+5
        jmp pick_objects
        ; 9DBC RTS
        rts
loc_9DBD:
        ; 9DBD LDA <visits_room5 ; 방 5의 방문 카운터
        lda a:visits_room5
        ; 9DBF BRA pick_if_first
        bra pick_if_first
loc_9DC1:
        ; 9DC1 LDA <visits_stage2 ; 방 2의 방문 카운터
        lda a:visits_stage2
        ; 9DC3 BRA pick_if_first
        bra pick_if_first
pick_floor:
        ; 9DC5 LDB #$08 ; 바닥 하트는 방마다 8자리
        ldx #$08
        stx z:rB
        ; 9DC7 STB <tmp_54 ; 남은 자리 수
        ldx z:rB
        stx a:tmp_54
        ; 9DC9 LDY #item_taken ; 자리별 "주웠음" 표시 8바이트
        ldx #<(item_taken)
        stx z:rY
        ldx #>(item_taken)
        stx z:rY+1
        ; 9DCD LDX #obj0_ix ; 주인공
        ldx #<(obj0_ix)
        stx z:rX
        ldx #>(obj0_ix)
        stx z:rX+1
        ; 9DD0 LDU #heart_pos_tbl_a ; 첫 회의 하트 좌표표
        ldx #<(heart_pos_tbl_a)
        stx z:rU
        ldx #>(heart_pos_tbl_a)
        stx z:rU+1
        ; 9DD3 LDB <loops_done
        ldx a:loops_done
        stx z:rB
        ; 9DD5 BEQ loc_9DDA ; loops_done가 0이면 첫 회
        beq loc_9DDA
        ; 9DD7 LDU #heart_pos_tbl_b ; 2회째부터는 하트가 더 많은 좌표표
        ldx #<(heart_pos_tbl_b)
        stx z:rU
        ldx #>(heart_pos_tbl_b)
        stx z:rU+1
loc_9DDA:
        ; 9DDA LDA <stage
        lda a:stage
        ; 9DDC BNE loc_9DDF ; 표는 방 1부터 센다. 방 0은 방 1과 같은 첫 항목을 쓴다
        bne loc_9DDF
        ; 9DDE INCA  ; 방 0을 방 1로 바꾼다
        inc a
loc_9DDF:
        ; 9DDF DECA  ; 방 번호 - 1이 색인
        dec a
        ; 9DE0 LSLA  ; 포인터 하나가 2바이트
        asl a
        ; 9DE1 LDU A,U ; 이 방의 좌표 목록
        tay
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        ; 9DE3 LDB <stage
        ldx a:stage
        stx z:rB
        ; 9DE5 CMPB #$05
        ldx z:rB
        cpx #$05
        ; 9DE7 BNE pick_loop ; 방 5만 바닥 하트 수가 다르다
        bne pick_loop
        ; 9DE9 LDB #$06 ; 2회째부터 6개
        ldx #$06
        stx z:rB
        ; 9DEB STB <tmp_54
        ldx z:rB
        stx a:tmp_54
        ; 9DED LDB <loops_done
        ldx a:loops_done
        stx z:rB
        ; 9DEF BNE pick_loop ; 2회째부터는 6자리 그대로
        bne pick_loop
        ; 9DF1 LDB #$07 ; 첫 회는 7자리
        ldx #$07
        stx z:rB
        ; 9DF3 STB <tmp_54
        ldx z:rB
        stx a:tmp_54
pick_loop:
        ; 9DF5 LDA ,U ; 하트의 X좌표
        lda (rU)
        ; 9DF7 STA heart_x ; 점수와 연출에 쓸 좌표
        sta a:heart_x
        ; 9DFA SUBA <<-$0C,X ; 주인공 X와의 차이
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
        ; 9DFC ADDA #$08 ; -8..+7이면 겹친 것
        clc
        adc #$08
        ; 9DFE CMPA #$0F ; 범위 폭 16픽셀
        cmp #$0F
        ; 9E00 BHI pick_next ; X가 멀다
        beq L417_
        bcs pick_next
L417_:
        ; 9E02 CLRA  ; 하트의 VRAM 위치를 미리 계산: 줄 = X / 8
        cla
        ; 9E03 LDB ,U
        tax
        lda (rU)
        sta z:rB
        sax
        ; 9E05 ANDB #$F8 ; (X / 8) * 32 = (X & $F8) * 4
        tax
        lda z:rB
        and #$F8
        sta z:rB
        sax
        ; 9E07 LSLB
        asl z:rB
        ; 9E08 ROLA
        rol a
        ; 9E09 LSLB  ; 16비트로 두 번 민다
        asl z:rB
        ; 9E0A ROLA
        rol a
        ; 9E0B STD <tmp_50 ; 화면에서 지울 자리의 앞부분
        sta a:tmp_50
        ldx z:rB
        stx a:tmp_50+1
        ; 9E0D LDA <<1,U ; 하트의 Y좌표
        ldy #1
        lda (rU),y
        ; 9E0F STA heart_y ; 점수와 연출에 쓸 좌표
        sta a:heart_y
        ; 9E12 LDB <stage
        ldx a:stage
        stx z:rB
        ; 9E14 BNE loc_9E18 ; 방 0만 다르다
        bne loc_9E18
        ; 9E16 ADDA #$08 ; 방 0은 판정 위치가 8픽셀 위
        clc
        adc #$08
loc_9E18:
        ; 9E18 SUBA <<-$0A,X ; 주인공 Y와의 차이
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
        ; 9E1A ADDA #$08 ; 범위를 0부터로 옮겨 한 번에 비교
        clc
        adc #$08
        ; 9E1C CMPA #$0F
        cmp #$0F
        ; 9E1E BCS pick_got ; Y도 -8..+6이면 주웠다
        bcc pick_got
pick_next:
        ; 9E20 CLR heart_x ; 닿지 않았으니 좌표를 비운다
        stz a:heart_x
        ; 9E23 CLR heart_y ; Y도 비운다
        stz a:heart_y
        ; 9E26 LEAU <<2,U ; 다음 하트 좌표
        inc z:rU
        bne L418_
        inc z:rU+1
L418_:
        inc z:rU
        bne L419_
        inc z:rU+1
L419_:
        ; 9E28 LEAY <<1,Y ; 다음 표시
        inc z:rY
        bne L420_
        inc z:rY+1
L420_:
        ; 9E2A DEC <tmp_54
        dec a:tmp_54
        ; 9E2C BNE pick_loop ; 남은 자리가 있으면 계속
        beq *+5
        jmp pick_loop
        ; 9E2E LDA <stage ; 맞은 하트가 없었다
        lda a:stage
        ; 9E30 CMPA #$05
        cmp #$05
        ; 9E32 BEQ pick_objects ; 방 5는 이어서 물건 속 하트도 본다
        bne *+5
        jmp pick_objects
        ; 9E34 RTS  ; 방 5 외에는 끝
        rts
pick_got:
        ; 9E35 LDA ,Y
        lda (rY)
        ; 9E37 BNE pick_done ; 이미 주운 하트
        beq *+5
        jmp pick_done
        ; 9E39 LDA mark_x ; 돌아다니는 보너스 표시의 위치
        lda a:mark_x
        ; 9E3C LDB mark_y ; 표시의 Y좌표
        ldx a:mark_y
        stx z:rB
        ; 9E3F SUBA heart_x ; 하트와 표시의 X 차이
        sec
        sbc a:heart_x
        ; 9E42 ADDA #$08
        clc
        adc #$08
        ; 9E44 CMPA #$0F
        cmp #$0F
        ; 9E46 BHI pick_plain ; 표시와 겹치지 않았다
        beq L421_
        bcs pick_plain
L421_:
        ; 9E48 SUBB heart_y ; 하트와 표시의 Y 차이
        lda z:rB
        sec
        sbc a:heart_y
        sta z:rB
        ; 9E4B ADDB #$08
        lda z:rB
        clc
        adc #$08
        sta z:rB
        ; 9E4D CMPB #$0F
        ldx z:rB
        cpx #$0F
        ; 9E4F BHI pick_plain
        beq L422_
        bcs pick_plain
L422_:
        ; 9E51 INC bonus_hearts ; 보너스로 주운 하트 수
        inc a:bonus_hearts
        ; 9E54 INC pickup_match ; 이번 글자는 다른 색으로 나온다($8E0E)
        inc a:pickup_match
        ; 9E57 PSHS U,Y ; 목록과 표시 포인터를 보존
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ; 9E59 LDU heart_x ; 점수를 띄울 좌표
        ldx a:heart_x+1
        stx z:rU
        ldx a:heart_x
        stx z:rU+1
        ; 9E5C LDA #$04 ; 보너스 하트는 1000점
        lda #$04
        ; 9E5E JSR award_points ; 점수 스프라이트를 띄우고 점수를 더한다
        jsr award_points
        ; 9E61 BRA pick_mark ; 보너스가 아닌 경우를 건너뛴다
        bra pick_mark
pick_plain:
        ; 9E63 PSHS U,Y ; 목록과 표시 포인터를 보존
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ; 9E65 LDU heart_x ; 점수를 띄울 좌표
        ldx a:heart_x+1
        stx z:rU
        ldx a:heart_x
        stx z:rU+1
        ; 9E68 CLRA  ; 보통 하트는 200점
        cla
        ; 9E69 JSR award_points
        jsr award_points
pick_mark:
        ; 9E6C PULS Y,U
        plx
        stx z:rY+1
        plx
        stx z:rY
        plx
        stx z:rU+1
        plx
        stx z:rU
        ; 9E6E CLR letter_req ; 글자는 하트가 도착한 뒤에 나온다
        stz a:letter_req
        ; 9E71 LDA #$01 ; 날아가는 연출을 요청
        lda #$01
        ; 9E73 STA heart_fly
        sta a:heart_fly
        ; 9E76 STA ,Y+ ; 이 하트는 주웠음
        sta (rY)
        inc z:rY
        bne L423_
        inc z:rY+1
L423_:
        ; 9E78 LDA <<1,U ; 하트의 Y좌표
        ldy #1
        lda (rU),y
        ; 9E7A LSRA
        lsr a
        ; 9E7B LSRA
        lsr a
        ; 9E7C LSRA  ; Y / 8 = 줄 안의 칸
        lsr a
        ; 9E7D STA <tmp_52
        sta a:tmp_52
        ; 9E7F LDD <tmp_50 ; 앞에서 구한 줄 위치
        ldx a:tmp_50+1
        stx z:rB
        lda a:tmp_50
        ; 9E81 ADDB <tmp_52 ; 줄 위치 + 칸
        tax
        lda z:rB
        clc
        adc a:tmp_52
        sta z:rB
        sax
        ; 9E83 ADCA #$00 ; 올림수 처리
        adc #$00
        ; 9E85 STD heart_vram_ofs ; 하트가 있던 VRAM 자리($3C00 기준). 화면에서 지울 때 쓴다
        sta a:heart_vram_ofs
        ldx z:rB
        stx a:heart_vram_ofs+1
        ; 9E88 LDU #heart_flags_m1 ; 자리별 상태 배열
        ldx #<(heart_flags_m1)
        stx z:rU
        ldx #>(heart_flags_m1)
        stx z:rU+1
        ; 9E8B LDB <tmp_54 ; 남은 개수로 자리를 고른다
        ldx a:tmp_54
        stx z:rB
        ; 9E8D LEAU B,U ; 자리에 해당하는 칸
        lda z:rB
        clx
        tay
        bpl L424_
        dex
L424_:
        clc
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        ; 9E8F LDA ,U
        lda (rU)
        ; 9E91 BNE pick_done ; 이미 1 이상이면 그대로
        bne pick_done
        ; 9E93 INC ,U ; 1 = 주웠음, 화면 처리는 $8CEB에서
        lda (rU)
        inc a
        sta (rU)
pick_done:
        ; 9E95 LDA <stage
        lda a:stage
        ; 9E97 CMPA #$05
        cmp #$05
        ; 9E99 BEQ pick_objects ; 방 5는 물건 속 하트도 검사
        beq pick_objects
        ; 9E9B RTS  ; 방 5 외에는 끝
        rts
pick_objects:
        ; 9E9C LDA <stage ; 객체가 가지고 있던 하트를 줍는다 (방 4와 5)
        lda a:stage
        ; 9E9E CMPA #$05
        cmp #$05
        ; 9EA0 BNE pick_objects_4 ; 방 4
        bne pick_objects_4
        ; 9EA2 LDA <loops_done
        lda a:loops_done
        ; 9EA4 BNE pick_objects_5b ; 방 5의 2회째부터는 두 개
        bne pick_objects_5b
        ; 9EA6 LDU #heart_open_7 ; 첫 회는 물건이 하나
        ldx #<(heart_open_7)
        stx z:rU
        ldx #>(heart_open_7)
        stx z:rU+1
        ; 9EA9 LDX #heart_done_7 ; 주웠음 표시의 마지막 칸
        ldx #<(heart_done_7)
        stx z:rX
        ldx #>(heart_done_7)
        stx z:rX+1
        ; 9EAC LDY #heart_objs_5a ; 하트를 숨긴 객체 목록
        ldx #<(heart_objs_5a)
        stx z:rY
        ldx #>(heart_objs_5a)
        stx z:rY+1
        ; 9EB0 LDA #$01 ; 한 개만 검사
        lda #$01
        ; 9EB2 STA <tmp_50
        sta a:tmp_50
        ; 9EB4 BRA pick_obj_loop ; 검사 시작
        bra pick_obj_loop
pick_objects_5b:
        ; 9EB6 LDU #heart_open_6 ; 물건 두 개의 드러남 표시
        ldx #<(heart_open_6)
        stx z:rU
        ldx #>(heart_open_6)
        stx z:rU+1
        ; 9EB9 LDX #item_taken_6 ; 주웠음 표시의 마지막 두 칸
        ldx #<(item_taken_6)
        stx z:rX
        ldx #>(item_taken_6)
        stx z:rX+1
        ; 9EBC LDY #heart_objs_5b
        ldx #<(heart_objs_5b)
        stx z:rY
        ldx #>(heart_objs_5b)
        stx z:rY+1
        ; 9EC0 LDA #$02 ; 두 개 검사
        lda #$02
        ; 9EC2 STA <tmp_50
        sta a:tmp_50
        ; 9EC4 BRA pick_obj_loop ; 검사 시작
        bra pick_obj_loop
pick_objects_4:
        ; 9EC6 LDU #heart_state ; 방 4의 드러남 표시. 여러 번 건드린 객체에 생긴다($9343)
        ldx #<(heart_state)
        stx z:rU
        ldx #>(heart_state)
        stx z:rU+1
        ; 9EC9 LDX #item_taken
        ldx #<(item_taken)
        stx z:rX
        ldx #>(item_taken)
        stx z:rX+1
        ; 9ECC LDY #heart_objs_4a ; 첫 회는 객체 6개
        ldx #<(heart_objs_4a)
        stx z:rY
        ldx #>(heart_objs_4a)
        stx z:rY+1
        ; 9ED0 LDA #$06 ; 객체 수
        lda #$06
        ; 9ED2 STA <tmp_50
        sta a:tmp_50
        ; 9ED4 LDA <loops_done ; 첫 회인지 확인
        lda a:loops_done
        ; 9ED6 BEQ pick_obj_loop
        beq pick_obj_loop
        ; 9ED8 LDY #heart_objs_4b ; 2회째부터는 객체 8개
        ldx #<(heart_objs_4b)
        stx z:rY
        ldx #>(heart_objs_4b)
        stx z:rY+1
        ; 9EDC LDA #$08
        lda #$08
        ; 9EDE STA <tmp_50
        sta a:tmp_50
pick_obj_loop:
        ; 9EE0 LDA ,U+
        lda (rU)
        inc z:rU
        bne L425_
        inc z:rU+1
L425_:
        tax
        ; 9EE2 BNE pick_obj_got ; 하트가 드러난 객체
        bne pick_obj_got
pick_obj_next:
        ; 9EE4 LEAX <<1,X ; 다음 주웠음 표시
        inc z:rX
        bne L426_
        inc z:rX+1
L426_:
        ; 9EE6 LEAY <<2,Y ; 다음 객체 주소
        inc z:rY
        bne L427_
        inc z:rY+1
L427_:
        inc z:rY
        bne L428_
        inc z:rY+1
L428_:
        ; 9EE8 DEC <tmp_50
        dec a:tmp_50
        ; 9EEA BNE pick_obj_loop ; 모든 객체를 본다
        bne pick_obj_loop
        ; 9EEC RTS  ; 새로 주운 것 없음
        rts
pick_obj_got:
        ; 9EED LDA ,X
        lda (rX)
        ; 9EEF BNE pick_obj_next ; 이미 주웠다
        bne pick_obj_next
        ; 9EF1 LDA #$01 ; 주인공과의 거리는 보지 않는다. 드러나는 순간 주운 것이 된다
        lda #$01
        ; 9EF3 STA heart_fly ; 날아가는 연출을 요청
        sta a:heart_fly
        ; 9EF6 LDU ,Y ; 하트를 가진 객체
        lda (rY)
        sta z:rU+1
        ldy #1
        lda (rY),y
        sta z:rU
        ; 9EF8 LDA <<4,U ; 객체의 X좌표
        ldy #4
        lda (rU),y
        ; 9EFA LDB <<6,U ; 객체의 Y좌표
        tax
        ldy #6
        lda (rU),y
        sta z:rB
        sax
        ; 9EFC STD heart_x ; 날아가기 시작할 자리
        sta a:heart_x
        ldx z:rB
        stx a:heart_x+1
        ; 9EFF SUBA mark_x ; 보너스 표시와 X 비교
        sec
        sbc a:mark_x
        ; 9F02 ADDA #$08 ; -8..+7이면 겹침
        clc
        adc #$08
        ; 9F04 CMPA #$0F
        cmp #$0F
        ; 9F06 BHI pick_obj_plain ; 겹치지 않음
        beq L429_
        bcs pick_obj_plain
L429_:
        ; 9F08 SUBB mark_y ; 보너스 표시와 Y 비교
        lda z:rB
        sec
        sbc a:mark_y
        sta z:rB
        ; 9F0B ADDB #$08 ; Y도 -8..+7
        lda z:rB
        clc
        adc #$08
        sta z:rB
        ; 9F0D CMPB #$0F
        ldx z:rB
        cpx #$0F
        ; 9F0F BHI pick_obj_plain
        beq L430_
        bcs pick_obj_plain
L430_:
        ; 9F11 INC bonus_hearts ; 보너스로 얻은 하트 수
        inc a:bonus_hearts
        ; 9F14 INC pickup_match ; 글자 색을 바꾸게 한다
        inc a:pickup_match
        ; 9F17 PSHS U,X ; 객체와 표시 포인터를 보존
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ; 9F19 LDB heart_y ; 점수는 16픽셀 위에 띄우려 한 듯하지만
        ldx a:heart_y
        stx z:rB
        ; 9F1C ADDB #$10
        lda z:rB
        clc
        adc #$10
        sta z:rB
        ; 9F1E LDU heart_x ; ? 바로 U를 다시 읽으므로 계산한 B는 쓰이지 않는다
        ldx a:heart_x+1
        stx z:rU
        ldx a:heart_x
        stx z:rU+1
        ; 9F21 LDA #$04 ; 1000점
        lda #$04
        ; 9F23 JSR award_points
        jsr award_points
        ; 9F26 BRA pick_obj_end ; 보통 점수를 건너뛴다
        bra pick_obj_end
pick_obj_plain:
        ; 9F28 PSHS U,X ; 객체와 표시 포인터를 보존
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ; 9F2A LDB heart_y ; 위와 같이 쓰이지 않는 계산
        ldx a:heart_y
        stx z:rB
        ; 9F2D ADDB #$10
        lda z:rB
        clc
        adc #$10
        sta z:rB
        ; 9F2F LDU heart_x
        ldx a:heart_x+1
        stx z:rU
        ldx a:heart_x
        stx z:rU+1
        ; 9F32 LDA #$00 ; 200점
        lda #$00
        ; 9F34 JSR award_points
        jsr award_points
pick_obj_end:
        ; 9F37 PULS X,U
        plx
        stx z:rX+1
        plx
        stx z:rX
        plx
        stx z:rU+1
        plx
        stx z:rU
        ; 9F39 LDA #$01 ; 이 하트는 주웠음
        lda #$01
        ; 9F3B STA ,X
        sta (rX)
        ; 9F3D RTS  ; 한 프레임에 하나만
        rts
pick_hall:
        ; 9F3E LDA #$03 ; 복도에는 물건 3개
        lda #$03
        ; 9F40 STA <tmp_50
        sta a:tmp_50
        ; 9F42 LDX #items_hall1 ; 방 1의 주웠음 표시
        ldx #<(items_hall1)
        stx z:rX
        ldx #>(items_hall1)
        stx z:rX+1
        ; 9F45 LDY #hall_items ; 물건 스프라이트 3개의 주소
        ldx #<(hall_items)
        stx z:rY
        ldx #>(hall_items)
        stx z:rY+1
        ; 9F49 LDA <stage ; 방 1인지 방 3인지
        lda a:stage
        ; 9F4B CMPA #$01
        cmp #$01
        ; 9F4D BEQ pick_hall_loop
        beq pick_hall_loop
        ; 9F4F LDX #items_hall3 ; 방 3의 주웠음 표시
        ldx #<(items_hall3)
        stx z:rX
        ldx #>(items_hall3)
        stx z:rX+1
pick_hall_loop:
        ; 9F52 LDU ,Y++ ; 물건 스프라이트
        lda (rY)
        sta z:rU+1
        ldy #1
        lda (rY),y
        sta z:rU
        inc z:rY
        bne L431_
        inc z:rY+1
L431_:
        inc z:rY
        bne L432_
        inc z:rY+1
L432_:
        ; 9F54 LDA <<4,U ; 물건과 주인공의 X 차이
        ldy #4
        lda (rU),y
        ; 9F56 SUBA obj0_x
        sec
        sbc a:obj0_x
        ; 9F59 ADDA #$08 ; -8..+7이면 겹침
        clc
        adc #$08
        ; 9F5B CMPA #$0F
        cmp #$0F
        ; 9F5D BHI pick_hall_next
        beq L433_
        bcs pick_hall_next
L433_:
        ; 9F5F LDA <<6,U ; 물건과 주인공의 Y 차이
        ldy #6
        lda (rU),y
        ; 9F61 SUBA obj0_y
        sec
        sbc a:obj0_y
        ; 9F64 ADDA #$08 ; -8..+7이면 겹침
        clc
        adc #$08
        ; 9F66 CMPA #$0F
        cmp #$0F
        ; 9F68 BHI pick_hall_next ; Y가 멀다
        beq L434_
        bcs pick_hall_next
L434_:
        ; 9F6A LDA ,X
        lda (rX)
        ; 9F6C BNE pick_hall_next ; 이미 주웠다
        bne pick_hall_next
        ; 9F6E JSR snd_pickup ; 물건을 줍는 소리
        jsr snd_pickup
        ; 9F71 LDD #$0100 ; A = 주웠음, B = 스프라이트 끔
        stz z:rB
        lda #$01
        ; 9F74 STA ,X ; 다시 와도 나오지 않는다
        sta (rX)
        ; 9F76 STB ,U ; 화면에서 없앤다
        lda z:rB
        sta (rU)
        ; 9F78 LDA <<4,U
        ldy #4
        lda (rU),y
        ; 9F7A LDB <<6,U
        tax
        ldy #6
        lda (rU),y
        sta z:rB
        sax
        ; 9F7C ADDB #$10 ; 점수는 물건보다 16픽셀 위에
        tax
        lda z:rB
        clc
        adc #$10
        sta z:rB
        sax
        ; 9F7E TFR D,U
        ldx z:rB
        stx z:rU
        sta z:rU+1
        ; 9F80 LDA #$04 ; 1000점
        lda #$04
        ; 9F82 JSR award_points
        jsr award_points
        ; 9F85 RTS  ; 한 프레임에 하나만
        rts
pick_hall_next:
        ; 9F86 LEAX <<1,X ; 다음 표시
        inc z:rX
        bne L435_
        inc z:rX+1
L435_:
        ; 9F88 DEC <tmp_50
        dec a:tmp_50
        ; 9F8A BNE pick_hall_loop ; 세 개를 모두 본다
        bne pick_hall_loop
        ; 9F8C RTS
        rts

; ---- draw_hearts: 아직 줍지 않은 하트를 화면에 그리고 깜박인다
; 바닥 하트는 배경 타일 $B4, 객체 속 하트는 그 객체의 타일을 바꿔서, 복도의 물건은 스프라이트로 나타낸다.
; 방 번호에 따른 갈림은 pick_hearts와 같다. 방을 그릴 때($6804)와 게임 중 매 프레임 불린다.
draw_hearts:
        ; 9F8D LDA <stage
        lda a:stage
        ; 9F8F BEQ loc_9FAE ; 방 0
        beq loc_9FAE
        ; 9F91 CMPA #$01
        cmp #$01
        ; 9F93 LBEQ draw_hall ; 방 1: 복도
        bne *+5
        jmp draw_hall
        ; 9F97 CMPA #$03
        cmp #$03
        ; 9F99 LBEQ draw_hall ; 방 3: 복도
        bne *+5
        jmp draw_hall
        ; 9F9D CMPA #$04
        cmp #$04
        ; 9F9F BEQ loc_9FB5 ; 방 4
        beq loc_9FB5
        ; 9FA1 CMPA #$05
        cmp #$05
        ; 9FA3 BEQ loc_9FBC ; 방 5
        beq loc_9FBC
        ; 9FA5 CMPA #$02
        cmp #$02
        ; 9FA7 BEQ loc_9FC0 ; 방 2
        beq loc_9FC0
        ; 9FA9 CMPA #$06
        cmp #$06
        ; 9FAB BEQ draw_floor ; 방 6
        beq draw_floor
        ; 9FAD RTS  ; 방 7은 그릴 것이 없다
        rts
loc_9FAE:
        ; 9FAE LDA <visits_room0 ; 방 0의 방문 카운터
        lda a:visits_room0
draw_if_first:
        ; 9FB0 CMPA #$01
        cmp #$01
        ; 9FB2 BEQ draw_floor ; 첫 방문일 때만 그린다
        beq draw_floor
        ; 9FB4 RTS
        rts
loc_9FB5:
        ; 9FB5 LDA <visits_stage4 ; 방 4의 방문 카운터
        lda a:visits_stage4
        ; 9FB7 CMPA #$01
        cmp #$01
        ; 9FB9 BEQ draw_obj_hearts ; 객체 속 하트만 있다
        bne *+5
        jmp draw_obj_hearts
        ; 9FBB RTS
        rts
loc_9FBC:
        ; 9FBC LDA <visits_room5 ; 방 5의 방문 카운터
        lda a:visits_room5
        ; 9FBE BRA draw_if_first
        bra draw_if_first
loc_9FC0:
        ; 9FC0 LDA <visits_stage2 ; 방 2의 방문 카운터
        lda a:visits_stage2
        ; 9FC2 BRA draw_if_first
        bra draw_if_first
draw_floor:
        ; 9FC4 LDB <stage ; 방 5인지 확인
        ldx a:stage
        stx z:rB
        ; 9FC6 CMPB #$05
        ldx z:rB
        cpx #$05
        ; 9FC8 BNE loc_9FCF ; 방 5가 아니면 바로 바닥 하트로
        bne loc_9FCF
        ; 9FCA LDA items_placed
        lda a:items_placed
        ; 9FCD BEQ draw_obj_hearts ; 방 5는 물건 준비를 먼저 한 번 한다. 끝나면 여기로 돌아온다
        bne *+5
        jmp draw_obj_hearts
loc_9FCF:
        ; 9FCF LDU #heart_pos_tbl_a ; 첫 회의 좌표표
        ldx #<(heart_pos_tbl_a)
        stx z:rU
        ldx #>(heart_pos_tbl_a)
        stx z:rU+1
        ; 9FD2 LDB <loops_done
        ldx a:loops_done
        stx z:rB
        ; 9FD4 BEQ loc_9FD9
        beq loc_9FD9
        ; 9FD6 LDU #heart_pos_tbl_b ; 2회째부터의 좌표표
        ldx #<(heart_pos_tbl_b)
        stx z:rU
        ldx #>(heart_pos_tbl_b)
        stx z:rU+1
loc_9FD9:
        ; 9FD9 LDA <stage ; 방 번호로 좌표 목록을 고른다
        lda a:stage
        ; 9FDB BNE loc_9FDE ; 방 0은 방 1과 같은 항목
        bne loc_9FDE
        ; 9FDD INCA
        inc a
loc_9FDE:
        ; 9FDE DECA
        dec a
        ; 9FDF LSLA
        asl a
        ; 9FE0 LDU A,U ; 이 방의 하트 좌표 목록
        tay
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        ; 9FE2 LDB #$08 ; 8자리
        ldx #$08
        stx z:rB
        ; 9FE4 STB <tmp_54
        ldx z:rB
        stx a:tmp_54
        ; 9FE6 LDB <stage ; 방 5만 자리 수가 다르다
        ldx a:stage
        stx z:rB
        ; 9FE8 CMPB #$05
        ldx z:rB
        cpx #$05
        ; 9FEA BNE draw_loop
        bne draw_loop
        ; 9FEC LDB #$06 ; 방 5: 2회째부터 6자리
        ldx #$06
        stx z:rB
        ; 9FEE LDA <loops_done
        lda a:loops_done
        ; 9FF0 BNE loc_9FF4
        bne loc_9FF4
        ; 9FF2 LDB #$07 ; 방 5: 첫 회 7자리
        ldx #$07
        stx z:rB
loc_9FF4:
        ; 9FF4 STB <tmp_54 ; 자리 수를 바꾼다
        ldx z:rB
        stx a:tmp_54
draw_loop:
        ; 9FF6 CLRA
        cla
        ; 9FF7 LDB ,U+ ; X좌표
        tax
        lda (rU)
        sta z:rB
        sax
        inc z:rU
        bne L436_
        inc z:rU+1
L436_:
        ; 9FF9 ANDB #$F8
        tax
        lda z:rB
        and #$F8
        sta z:rB
        sax
        ; 9FFB LSLB  ; 화면 줄 = X / 8, VRAM에서는 $20 간격
        asl z:rB
        ; 9FFC ROLA
        rol a
        ; 9FFD LSLB
        asl z:rB
        ; 9FFE ROLA
        rol a
        ; 9FFF STD <tmp_50 ; 줄 위치를 잠시 보관
        sta a:tmp_50
        ldx z:rB
        stx a:tmp_50+1
        ; A001 LDA ,U+ ; Y좌표
        lda (rU)
        inc z:rU
        bne L437_
        inc z:rU+1
L437_:
        ; A003 LSRA  ; 화면 칸 = Y / 8
        lsr a
        ; A004 LSRA
        lsr a
        ; A005 LSRA
        lsr a
        ; A006 STA <tmp_52 ; 줄 위치에 칸을 더한다
        sta a:tmp_52
        ; A008 LDD <tmp_50
        ldx a:tmp_50+1
        stx z:rB
        lda a:tmp_50
        ; A00A ADDB <tmp_52
        tax
        lda z:rB
        clc
        adc a:tmp_52
        sta z:rB
        sax
        ; A00C ADCA #$00
        adc #$00
        ; A00E ADDD #$3C00 ; VRAM 시작 주소
        tax
        clc
        lda z:rB
        adc #$00
        sta z:rB
        txa
        adc #$3C
        ; A011 TFR D,X ; X = 이 하트의 VRAM 주소
        ldx z:rB
        stx z:rX
        sta z:rX+1
        ; A013 LDY #heart_flags_m1 ; 자리별 상태 배열
        ldx #<(heart_flags_m1)
        stx z:rY
        ldx #>(heart_flags_m1)
        stx z:rY+1
        ; A017 LDB <tmp_54 ; 남은 개수가 곧 배열 색인
        ldx a:tmp_54
        stx z:rB
        ; A019 LEAY B,Y
        lda z:rB
        clx
        tay
        bpl L438_
        dex
L438_:
        clc
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        ; A01B LDA ,Y
        lda (rY)
        ; A01D BNE loc_A031 ; 이미 주운 자리는 그리지 않는다
        bne loc_A031
        ; A01F LDB #$C0 ; 색 $C0과 $C1을
        ldx #$C0
        stx z:rB
        ; A021 LDA <frame_lo ; 8프레임마다 번갈아
        lda a:frame_lo
        ; A023 ANDA #$08
        and #$08
        ; A025 BEQ loc_A029
        beq loc_A029
        ; A027 LDB #$C1 ; 깜박임의 두 번째 색
        ldx #$C1
        stx z:rB
loc_A029:
        ; A029 LDA #$B4 ; 하트 타일
        lda #$B4
        ; A02B STA ,X
        jsr vstA_X0
        ; A02D STB >-$400,X ; 색 RAM
        ldx #$00
        ldy #$FC
        jsr vstB_X
loc_A031:
        ; A031 DEC <tmp_54
        dec a:tmp_54
        ; A033 BNE draw_loop ; 다음 자리
        beq *+5
        jmp draw_loop
        ; A035 RTS  ; 바닥 하트 끝
        rts
draw_obj_hearts:
        ; A036 LDA items_placed
        lda a:items_placed
        ; A039 BNE loc_A086 ; 이미 한 번 했다
        beq *+5
        jmp loc_A086
        ; A03B LDA #$F4 ; 방 4의 객체 타일 $F4
        lda #$F4
        ; A03D STA <tmp_51
        sta a:tmp_51
        ; A03F LDA <stage ; 방 4인지 5인지
        lda a:stage
        ; A041 CMPA #$05
        cmp #$05
        ; A043 BNE loc_A05D
        bne loc_A05D
        ; A045 LDA #$46 ; 방 5의 물건 타일 $46
        lda #$46
        ; A047 STA <tmp_51
        sta a:tmp_51
        ; A049 LDA #$01 ; 첫 회는 물건 1개
        lda #$01
        ; A04B STA <tmp_50
        sta a:tmp_50
        ; A04D LDU #heart_objs_5a
        ldx #<(heart_objs_5a)
        stx z:rU
        ldx #>(heart_objs_5a)
        stx z:rU+1
        ; A050 LDA <loops_done
        lda a:loops_done
        ; A052 BEQ draw_obj_loop
        beq draw_obj_loop
        ; A054 LDA #$02 ; 2회째부터 2개
        lda #$02
        ; A056 STA <tmp_50
        sta a:tmp_50
        ; A058 LDU #heart_objs_5b
        ldx #<(heart_objs_5b)
        stx z:rU
        ldx #>(heart_objs_5b)
        stx z:rU+1
        ; A05B BRA draw_obj_loop ; 목록을 읽으러 간다
        bra draw_obj_loop
loc_A05D:
        ; A05D LDA #$06 ; 방 4 첫 회는 6개
        lda #$06
        ; A05F STA <tmp_50
        sta a:tmp_50
        ; A061 LDU #heart_objs_4a
        ldx #<(heart_objs_4a)
        stx z:rU
        ldx #>(heart_objs_4a)
        stx z:rU+1
        ; A064 LDA <loops_done
        lda a:loops_done
        ; A066 BEQ draw_obj_loop
        beq draw_obj_loop
        ; A068 LDA #$08 ; 방 4 2회째부터 8개
        lda #$08
        ; A06A STA <tmp_50
        sta a:tmp_50
        ; A06C LDU #heart_objs_4b ; 2회째 객체 목록
        ldx #<(heart_objs_4b)
        stx z:rU
        ldx #>(heart_objs_4b)
        stx z:rU+1
draw_obj_loop:
        ; A06F LDX ,U++ ; 객체 주소
        lda (rU)
        sta z:rX+1
        ldy #1
        lda (rU),y
        sta z:rX
        inc z:rU
        bne L439_
        inc z:rU+1
L439_:
        inc z:rU
        bne L440_
        inc z:rU+1
L440_:
        ; A071 LDA <tmp_51
        lda a:tmp_51
        ; A073 STA <<8,X ; 그 객체의 타일을 바꾼다
        ldy #8
        sta (rX),y
        ; A075 DEC <tmp_50
        dec a:tmp_50
        ; A077 BNE draw_obj_loop
        bne draw_obj_loop
        ; A079 LDA #$01 ; 방마다 한 번만 한다
        lda #$01
        ; A07B STA items_placed ; 객체 준비 완료
        sta a:items_placed
        ; A07E LDA <stage
        lda a:stage
        ; A080 CMPA #$05
        cmp #$05
        ; A082 LBEQ draw_floor ; 방 5는 바닥 하트도 그린다
        bne *+5
        jmp draw_floor
loc_A086:
        ; A086 RTS  ; 방 4는 바닥 하트가 없다
        rts
draw_hall:
        ; A087 LDA hall_items_placed
        lda a:hall_items_placed
        ; A08A BNE loc_A0C6 ; 이미 놓았다
        beq *+5
        jmp loc_A0C6
        ; A08C LDA #$03 ; 물건 3개
        lda #$03
        ; A08E STA <tmp_50 ; 남은 물건 수
        sta a:tmp_50
        ; A090 LDX #items_hall1 ; 방 1의 주웠음 표시
        ldx #<(items_hall1)
        stx z:rX
        ldx #>(items_hall1)
        stx z:rX+1
        ; A093 LDU #hall_items ; 스프라이트 주소 목록 (첫 항목만 쓴다)
        ldx #<(hall_items)
        stx z:rU
        ldx #>(hall_items)
        stx z:rU+1
        ; A096 LDY #hall1_item_pos ; 방 1의 물건 좌표
        ldx #<(hall1_item_pos)
        stx z:rY
        ldx #>(hall1_item_pos)
        stx z:rY+1
        ; A09A LDA <stage ; 방 1인지 방 3인지
        lda a:stage
        ; A09C CMPA #$01
        cmp #$01
        ; A09E BEQ loc_A0A7
        beq loc_A0A7
        ; A0A0 LDX #items_hall3 ; 방 3의 주웠음 표시
        ldx #<(items_hall3)
        stx z:rX
        ldx #>(items_hall3)
        stx z:rX+1
        ; A0A3 LDY #hall3_item_pos ; 방 3의 물건 좌표
        ldx #<(hall3_item_pos)
        stx z:rY
        ldx #>(hall3_item_pos)
        stx z:rY+1
loc_A0A7:
        ; A0A7 LDU ,U ; 첫 물건 스프라이트 $2FB8
        lda (rU)
        sta z:rT
        ldy #1
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
draw_hall_loop:
        ; A0A9 LDD #$F970 ; 물건의 타일 $F9, 속성 $70
        ldx #$70
        stx z:rB
        lda #$F9
        ; A0AC STD <<8,U
        ldy #8
        sta (rU),y
        lda z:rB
        iny
        sta (rU),y
        ; A0AE LDD ,Y++ ; X, Y좌표
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        inc z:rY
        bne L441_
        inc z:rY+1
L441_:
        inc z:rY
        bne L442_
        inc z:rY+1
L442_:
        ; A0B0 STA <<4,U
        ldy #4
        sta (rU),y
        ; A0B2 STB <<6,U
        lda z:rB
        ldy #6
        sta (rU),y
        ; A0B4 LDA ,X+ ; 주웠는지 확인
        lda (rX)
        inc z:rX
        bne L443_
        inc z:rX+1
L443_:
        tax
        ; A0B6 BNE loc_A0BC ; 주운 물건은 켜지 않는다
        bne loc_A0BC
        ; A0B8 LDA #$01 ; 스프라이트를 켠다
        lda #$01
        ; A0BA STA ,U
        sta (rU)
loc_A0BC:
        ; A0BC LEAU <$20,U ; 작은 객체는 $20바이트 간격
        tay
        clc
        lda z:rU
        adc #32
        sta z:rU
        bcc L444_
        inc z:rU+1
L444_:
        tya
        ; A0BF DEC <tmp_50
        dec a:tmp_50
        ; A0C1 BNE draw_hall_loop ; 세 개를 모두 놓는다
        bne draw_hall_loop
        ; A0C3 STA hall_items_placed ; A는 여기서 항상 0이 아니다. 다시 놓지 않게 한다
        sta a:hall_items_placed
loc_A0C6:
        ; A0C6 RTS
        rts
