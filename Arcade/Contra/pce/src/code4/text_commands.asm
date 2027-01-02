; CODE4: 아케이드 코드 b0:65EB - b0:6D0F 를 옮긴 것(원본: src/main/text_commands.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 명령 1: text_table 의 문자열 B를 그린다. B b7 = 지운다(빈칸을 쓴다), B b6 = 느린 출력용으로 기록만 한다(그 기록을 읽는 곳은 없다).
; 문자열: 16 비트 타일 맵 주소, 문자들, $2F = 새 주소가 이어짐, $3F = 끝, 0 = 건너뜀. 타일 코드 = 문자 - $30, 따라서 $40 은 빈 타일 $10.
; 모니터를 돌려 놓았으므로 글은 맵 행이 줄어드는 쪽으로 나아간다(문자당 -$20); 주소의 하위 5비트가 줄이다.
; 속성(색 맵은 주소 - $400)은 text_attr
cmd_text:
        ; b0:65EB LSLB  ; b7은 캐리로, b6은 부호로, B = 인덱스 * 2
        asl z:rB
        ; b0:65EC BCS cmd_text_erase ; b7: 지우기
        bcc *+5
        jmp cmd_text_erase
        ; b0:65EE BMI cmd_text_slow ; b6: 느린 출력
        bpl *+5
        jmp cmd_text_slow
        ; b0:65F0 ANDB #$7F
        lda z:rB
        and #$7F
        sta z:rB
        ; b0:65F2 LDX #text_table
        ldx #<(text_table)
        stx z:rX
        ldx #>(text_table)
        stx z:rX+1
        ; b0:65F5 LDU B,X ; 문자열 시작
        ldy z:rB
        lda (rX),y
        sta z:rU+1
        iny
        lda (rX),y
        sta z:rU
        ; b0:65F7 LDA <text_attr ; 속성
        lda z:text_attr
b0_loc_65F9:
        ; b0:65F9 LDX ,U++ ; 화면 주소
        tax
        lda (rU)
        sta z:rX+1
        ldy #1
        lda (rU),y
        sta z:rX
        sax
        inc z:rU
        bne L17_
        inc z:rU+1
L17_:
        inc z:rU
        bne L18_
        inc z:rU+1
L18_:
b0_loc_65FB:
        ; b0:65FB LDB ,U+ ; 다음 문자
        tax
        lda (rU)
        sta z:rB
        sax
        inc z:rU
        bne L19_
        inc z:rU+1
L19_:
        ldx z:rB
        ; b0:65FD BEQ b0_loc_6612 ; 0: 건너뜀
        beq b0_loc_65FB
        ; b0:65FF CMPB #$3F ; 끝 표시
        ldx z:rB
        cpx #$3F
        ; b0:6601 BEQ b0_loc_6636
        bne *+5
        jmp b0_loc_6636
        ; b0:6603 CMPB #$2F ; 새 주소가 이어짐
        ldx z:rB
        cpx #$2F
        ; b0:6605 BEQ b0_loc_65F9
        beq b0_loc_65F9
        ; b0:6607 SUBB #$30 ; 문자를 타일 코드로
        tax
        lda z:rB
        sec
        sbc #$30
        sta z:rB
        sax
        ; b0:6609 STA >-$400,X ; 색 맵
        ldx #$00
        ldy #$FC
        jsr vpokeX
        ; b0:660D STB ,X
        ldx #$00
        ldy #$00
        jsr vpokeBX
        ; b0:660F LEAX <-$20,X ; 오른쪽 다음 열
        tay
        sec
        lda z:rX
        sbc #32
        sta z:rX
        bcs L20_
        dec z:rX+1
L20_:
        tya
b0_loc_6612:
        ; b0:6612 BRA b0_loc_65FB
        bra b0_loc_65FB
cmd_text_erase:
        ; b0:6614 LDX #text_table ; 인덱스는 부호가 있지만 b7은 밀려 나갔으므로 여전히 양수
        ldx #<(text_table)
        stx z:rX
        ldx #>(text_table)
        stx z:rX+1
        ; b0:6617 LDU B,X
        ldy z:rB
        lda (rX),y
        sta z:rU+1
        iny
        lda (rX),y
        sta z:rU
        ; b0:6619 LDA <text_attr ; 속성도 쓴다
        lda z:text_attr
b0_loc_661B:
        ; b0:661B LDX ,U++
        tax
        lda (rU)
        sta z:rX+1
        ldy #1
        lda (rU),y
        sta z:rX
        sax
        inc z:rU
        bne L21_
        inc z:rU+1
L21_:
        inc z:rU
        bne L22_
        inc z:rU+1
L22_:
b0_loc_661D:
        ; b0:661D LDB ,U+
        tax
        lda (rU)
        sta z:rB
        sax
        inc z:rU
        bne L23_
        inc z:rU+1
L23_:
        ldx z:rB
        ; b0:661F BEQ b0_loc_6634 ; 0: 건너뜀
        beq b0_loc_661D
        ; b0:6621 CMPB #$3F ; 끝 표시
        ldx z:rB
        cpx #$3F
        ; b0:6623 BEQ b0_loc_6636
        beq b0_loc_6636
        ; b0:6625 CMPB #$2F ; 새 주소가 이어짐
        ldx z:rB
        cpx #$2F
        ; b0:6627 BEQ b0_loc_661B
        beq b0_loc_661B
        ; b0:6629 LDB #$10 ; 문자 대신 빈칸
        ldx #$10
        stx z:rB
        ; b0:662B STA >-$400,X
        ldx #$00
        ldy #$FC
        jsr vpokeX
        ; b0:662F STB ,X
        ldx #$00
        ldy #$00
        jsr vpokeBX
        ; b0:6631 LEAX <-$20,X ; 오른쪽 다음 열
        tay
        sec
        lda z:rX
        sbc #32
        sta z:rX
        bcs L24_
        dec z:rX+1
L24_:
        tya
b0_loc_6634:
        ; b0:6634 BRA b0_loc_661D
        bra b0_loc_661D
b0_loc_6636:
        ; b0:6636 RTS
        rts

; 쓰이지 않음: 매개변수 $40-$7F; b6이 켜진 요청은 찾지 못했고 slow_text_* 는 읽는 곳 없음
cmd_text_slow:
        ; b0:6637 LDA #$01 ; 느린 출력 요청됨
        lda #$01
        ; b0:6639 STA <slow_text_flag
        sta z:slow_text_flag
        ; b0:663B LDX #text_table
        ldx #<(text_table)
        stx z:rX
        ldx #>(text_table)
        stx z:rX+1
        ; b0:663E ANDB #$7F
        lda z:rB
        and #$7F
        sta z:rB
        ; b0:6640 LDU B,X ; 문자열 시작
        ldy z:rB
        lda (rX),y
        sta z:rU+1
        iny
        lda (rX),y
        sta z:rU
        ; b0:6642 LDX ,U++
        lda (rU)
        sta z:rX+1
        ldy #1
        lda (rU),y
        sta z:rX
        inc z:rU
        bne L25_
        inc z:rU+1
L25_:
        inc z:rU
        bne L26_
        inc z:rU+1
L26_:
        ; b0:6644 STX <slow_text_pos ; 화면 주소
        ldx z:rX
        stx z:slow_text_pos+1
        ldx z:rX+1
        stx z:slow_text_pos
        ; b0:6646 STU <slow_text_ptr ; 첫 문자
        ldx z:rU
        stx z:slow_text_ptr+1
        ldx z:rU+1
        stx z:slow_text_ptr
        ; b0:6648 RTS
        rts

; 명령 2: 명령 1의 문자열용 속성
cmd_set_text_attr:
        ; b0:678A STB <text_attr ; 팔레트와 타일 뱅크 비트
        ldx z:rB
        stx z:text_attr
        ; b0:678C RTS
        rts

; 명령 3: 숫자용 속성. cmd_draw_credits 만 따른다, digit_put 참조
cmd_set_digit_attr:
        ; b0:678D STB <digit_attr ; digit_put 참조
        ldx z:rB
        stx z:digit_attr
        ; b0:678F RTS
        rts

; 명령 4: 점수를 더하고 그린다; 새 최고 점수면 복사해서 함께 그린다.
; 입력: B b7 = 플레이어(0 = 플레이어 1), b0-3 = score_value_table 의 인덱스. 어트랙트 모드에서는 무시
cmd_add_score:
        ; b0:67C8 LDA <game_running
        lda a:game_running
        ; b0:67CA BEQ b0_loc_683C ; 어트랙트 모드에서는 점수 없음
        bne *+5
        jmp b0_loc_683C
        ; b0:67CC STB <cmd_tmp ; 플레이어 비트 보존
        ldx z:rB
        stx z:cmd_tmp
        ; b0:67CE ANDB #$0F ; 값의 인덱스
        lda z:rB
        and #$0F
        sta z:rB
        ; b0:67D0 LSLB
        asl z:rB
        ; b0:67D1 LDY #score_value_table
        ldx #<(score_value_table)
        stx z:rY
        ldx #>(score_value_table)
        stx z:rY+1
        ; b0:67D5 LDY B,Y ; Y = 값의 뒤
        ldy z:rB
        lda (rY),y
        sta z:rT
        iny
        lda (rY),y
        sta z:rY
        lda z:rT
        sta z:rY+1
        ; b0:67D8 LDA #$02 ; 플레이어 2: 표 오프셋 2
        lda #$02
        ; b0:67DA LDB <cmd_tmp
        ldx z:cmd_tmp
        stx z:rB
        ; b0:67DC BMI b0_loc_67DF ; b7 = 플레이어 2
        bmi b0_loc_67DF
        ; b0:67DE CLRA  ; 플레이어 1: 오프셋 0
        cla
b0_loc_67DF:
        ; b0:67DF STA <cmd_tmp
        sta z:cmd_tmp
        ; b0:67E1 LDX #score_address_table
        ldx #<(score_address_table)
        stx z:rX
        ldx #>(score_address_table)
        stx z:rX+1
        ; b0:67E4 LDX A,X ; 이 플레이어의 점수
        tay
        lda (rX),y
        sta z:rT
        iny
        lda (rX),y
        sta z:rX
        lda z:rT
        sta z:rX+1
        ; b0:67E6 LEAX <<4,X ; 가장 낮은 바이트 뒤에서 시작
        tay
        clc
        lda z:rX
        adc #4
        sta z:rX
        bcc L27_
        inc z:rX+1
L27_:
        tya
        ; b0:67E8 LDA ,-X ; BCD 덧셈, 한 번에 두 자리
        ldx z:rX
        bne L28_
        dec z:rX+1
L28_:
        dec z:rX
        lda (rX)
        ; b0:67EA ADDA ,-Y
        ldx z:rY
        bne L29_
        dec z:rY+1
L29_:
        dec z:rY
        sed
        clc
        adc (rY)
        cld
        ; b0:67EC DAA
        ; b0:67ED STA ,X
        sta (rX)
        ; b0:67EF LDA ,-X
        ldx z:rX
        bne L30_
        dec z:rX+1
L30_:
        dec z:rX
        lda (rX)
        ; b0:67F1 ADCA ,-Y ; 캐리 포함
        ldx z:rY
        bne L31_
        dec z:rY+1
L31_:
        dec z:rY
        sed
        adc (rY)
        cld
        ; b0:67F3 DAA
        ; b0:67F4 STA ,X
        sta (rX)
        ; b0:67F6 LDA ,-X
        ldx z:rX
        bne L32_
        dec z:rX+1
L32_:
        dec z:rX
        lda (rX)
        ; b0:67F8 ADCA ,-Y ; 셋째 바이트
        ldx z:rY
        bne L33_
        dec z:rY+1
L33_:
        dec z:rY
        sed
        adc (rY)
        cld
        ; b0:67FA DAA
        ; b0:67FB STA ,X
        sta (rX)
        ; b0:67FD LDA ,-X
        ldx z:rX
        bne L34_
        dec z:rX+1
L34_:
        dec z:rX
        lda (rX)
        ; b0:67FF ADCA ,-Y ; 가장 높은 자리
        ldx z:rY
        bne L35_
        dec z:rY+1
L35_:
        dec z:rY
        sed
        adc (rY)
        cld
        ; b0:6801 DAA
        ; b0:6802 STA ,X
        sta (rX)
        ; b0:6804 LDD ,X ; 최고 점수와 비교, 상위 절반 먼저
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b0:6806 CMPD high_score
        cmp a:high_score
        bne L36_
        ldx z:rB
        cpx a:high_score+1
L36_:
        ; b0:680A BHI b0_loc_6816 ; 더 크다
        beq L37_
        bcs b0_loc_6816
L37_:
        ; b0:680C BCS b0_loc_682B ; 더 작다
        bcc b0_loc_682B
        ; b0:680E LDD <<2,X
        ldy #3
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b0:6810 CMPD high_score_lo ; 하위 절반
        cmp a:high_score_lo
        bne L38_
        ldx z:rB
        cpx a:high_score_lo+1
L38_:
        ; b0:6814 BCS b0_loc_682B
        bcc b0_loc_682B
b0_loc_6816:
        ; b0:6816 LDU #high_score ; 새 최고 점수
        ldx #<(high_score)
        stx z:rU
        ldx #>(high_score)
        stx z:rU+1
        ; b0:6819 LDD ,X
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b0:681B STD ,U
        sta (rU)
        lda z:rB
        ldy #1
        sta (rU),y
        ; b0:681D LDD <<2,X ; 하위 절반
        ldy #3
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b0:681F STD <<2,U
        ldy #2
        sta (rU),y
        lda z:rB
        iny
        sta (rU),y
        ; b0:6821 LDB #$01
        ldx #$01
        stx z:rB
        ; b0:6823 LDU #high_score
        ldx #<(high_score)
        stx z:rU
        ldx #>(high_score)
        stx z:rU+1
        ; b0:6826 LDX #K1_TILE_B+$261 ; 맨 윗줄 가운데
        ldx #$61
        stx z:rX
        ldx #$2E
        stx z:rX+1
        ; b0:6829 BSR number_draw ; 그린다
        jsr number_draw
b0_loc_682B:
        ; b0:682B LDA <cmd_tmp
        lda z:cmd_tmp
        ; b0:682D LDX #score_position_table ; 이 플레이어의 점수 위치
        ldx #<(score_position_table)
        stx z:rX
        ldx #>(score_position_table)
        stx z:rX+1
        ; b0:6830 LDX A,X
        tay
        tax
        lda (rX),y
        sta z:rT
        iny
        lda (rX),y
        sta z:rX
        lda z:rT
        sta z:rX+1
        sax
        ; b0:6832 LDU #score_address_table ; 이 플레이어의 점수
        ldx #<(score_address_table)
        stx z:rU
        ldx #>(score_address_table)
        stx z:rU+1
        ; b0:6835 LDU A,U
        tay
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        ; b0:6837 LDB #$01
        ldx #$01
        stx z:rB
        ; b0:6839 JMP number_draw ; 8자리
        bra number_draw
b0_loc_683C:
        ; b0:683C RTS
        rts

; U의 BCD 수(4바이트)를 앞자리 0은 빈칸으로 그린다. 처음 두 자리가 0이면 두 번 그린다. 즉 숫자가 number_draw 때보다
; number_draw보다 두 열 오른쪽에 놓인다. 입력: U = 수, X = 화면 주소
number_draw_10:
        ; b0:6845 LDA ,U ; 가장 높은 자리
        lda (rU)
        ; b0:6847 LSRA
        lsr a
        ; b0:6848 LSRA
        lsr a
        ; b0:6849 LSRA
        lsr a
        ; b0:684A LSRA
        lsr a
        ; b0:684B ANDA #$0F
        and #$0F
        ; b0:684D BNE b0_loc_68B6 ; 0이 아님: 빈칸 전혀 없음
        beq *+5
        jmp b0_loc_68B6
        ; b0:684F LDA #$10 ; 빈칸
        lda #$10
        ; b0:6851 JSR digit_put
        jsr digit_put
        ; b0:6854 LDA ,U ; 둘째 자리
        lda (rU)
        ; b0:6856 ANDA #$0F
        and #$0F
        ; b0:6858 BNE b0_loc_68C0 ; 처음으로 의미 있는 자리
        beq *+5
        jmp b0_loc_68C0
        ; b0:685A LDA #$10 ; 빈칸, 이어서 8자리 모두
        lda #$10
        ; b0:685C JSR digit_put
        jsr digit_put

; U의 BCD 수(4바이트, 8자리)를 앞자리 0은 빈칸으로 그린다; 마지막 자리는 항상 그린다. 입력: X = 화면 주소. B는 무시
number_draw:
        ; b0:685F LDA ,U ; 1번째 자리
        lda (rU)
        ; b0:6861 LSRA
        lsr a
        ; b0:6862 LSRA
        lsr a
        ; b0:6863 LSRA
        lsr a
        ; b0:6864 LSRA
        lsr a
        ; b0:6865 ANDA #$0F
        and #$0F
        ; b0:6867 BNE b0_loc_68B6 ; 여기부터 모든 자리를 그린다
        bne b0_loc_68B6
        ; b0:6869 LDA #$10 ; 빈칸
        lda #$10
        ; b0:686B JSR digit_put
        jsr digit_put
        ; b0:686E LDA ,U ; 2번째 자리
        lda (rU)
        ; b0:6870 ANDA #$0F
        and #$0F
        ; b0:6872 BNE b0_loc_68C0 ; 처음으로 의미 있는 자리
        bne b0_loc_68C0
        ; b0:6874 LDA #$10
        lda #$10
        ; b0:6876 BSR digit_put
        jsr digit_put
        ; b0:6878 LDA <<1,U ; 3번째 자리
        ldy #1
        lda (rU),y
        ; b0:687A LSRA
        lsr a
        ; b0:687B LSRA
        lsr a
        ; b0:687C LSRA
        lsr a
        ; b0:687D LSRA
        lsr a
        ; b0:687E ANDA #$0F
        and #$0F
        ; b0:6880 BNE b0_loc_68C6 ; 처음으로 의미 있는 자리
        bne b0_loc_68C6
        ; b0:6882 LDA #$10
        lda #$10
        ; b0:6884 BSR digit_put
        jsr digit_put
        ; b0:6886 LDA <<1,U ; 4번째 자리
        ldy #1
        lda (rU),y
        ; b0:6888 ANDA #$0F
        and #$0F
        ; b0:688A BNE b0_loc_68D0
        bne b0_loc_68D0
        ; b0:688C LDA #$10 ; 빈칸
        lda #$10
        ; b0:688E BSR digit_put
        jsr digit_put
        ; b0:6890 LDA <<2,U ; 5번째 자리
        ldy #2
        lda (rU),y
        ; b0:6892 LSRA
        lsr a
        ; b0:6893 LSRA
        lsr a
        ; b0:6894 LSRA
        lsr a
        ; b0:6895 LSRA
        lsr a
        ; b0:6896 ANDA #$0F
        and #$0F
        ; b0:6898 BNE b0_loc_68D6 ; 처음으로 의미 있는 자리
        bne b0_loc_68D6
        ; b0:689A LDA #$10
        lda #$10
        ; b0:689C BSR digit_put
        jsr digit_put
        ; b0:689E LDA <<2,U ; 6번째 자리
        ldy #2
        lda (rU),y
        ; b0:68A0 ANDA #$0F
        and #$0F
        ; b0:68A2 BNE b0_loc_68E0
        bne b0_loc_68E0
        ; b0:68A4 LDA #$10 ; 빈칸
        lda #$10
        ; b0:68A6 BSR digit_put
        jsr digit_put
        ; b0:68A8 LDA <<3,U ; 7번째 자리
        ldy #3
        lda (rU),y
        ; b0:68AA LSRA
        lsr a
        ; b0:68AB LSRA
        lsr a
        ; b0:68AC LSRA
        lsr a
        ; b0:68AD LSRA
        lsr a
        ; b0:68AE ANDA #$0F
        and #$0F
        ; b0:68B0 BNE b0_loc_68E6 ; 처음으로 의미 있는 자리
        bne b0_loc_68E6
        ; b0:68B2 LDA #$10
        lda #$10
        ; b0:68B4 BRA b0_loc_68EE ; 빈칸, 이어서 마지막 자리
        bra b0_loc_68EE
b0_loc_68B6:
        ; b0:68B6 LDA ,U ; 10000000 점부터만; 1번째 자리, 더는 0을 감추지 않음
        lda (rU)
        ; b0:68B8 LSRA
        lsr a
        ; b0:68B9 LSRA
        lsr a
        ; b0:68BA LSRA
        lsr a
        ; b0:68BB LSRA
        lsr a
        ; b0:68BC ANDA #$0F
        and #$0F
        ; b0:68BE BSR digit_put
        jsr digit_put
b0_loc_68C0:
        ; b0:68C0 LDA ,U ; 2번째 자리
        lda (rU)
        ; b0:68C2 ANDA #$0F
        and #$0F
        ; b0:68C4 BSR digit_put
        jsr digit_put
b0_loc_68C6:
        ; b0:68C6 LDA <<1,U ; 3번째 자리
        ldy #1
        lda (rU),y
        ; b0:68C8 LSRA
        lsr a
        ; b0:68C9 LSRA
        lsr a
        ; b0:68CA LSRA
        lsr a
        ; b0:68CB LSRA
        lsr a
        ; b0:68CC ANDA #$0F
        and #$0F
        ; b0:68CE BSR digit_put
        jsr digit_put
b0_loc_68D0:
        ; b0:68D0 LDA <<1,U ; 4번째 자리
        ldy #1
        lda (rU),y
        ; b0:68D2 ANDA #$0F
        and #$0F
        ; b0:68D4 BSR digit_put
        jsr digit_put
b0_loc_68D6:
        ; b0:68D6 LDA <<2,U ; 5번째 자리
        ldy #2
        lda (rU),y
        ; b0:68D8 LSRA
        lsr a
        ; b0:68D9 LSRA
        lsr a
        ; b0:68DA LSRA
        lsr a
        ; b0:68DB LSRA
        lsr a
        ; b0:68DC ANDA #$0F
        and #$0F
        ; b0:68DE BSR digit_put
        jsr digit_put
b0_loc_68E0:
        ; b0:68E0 LDA <<2,U ; 6번째 자리
        ldy #2
        lda (rU),y
        ; b0:68E2 ANDA #$0F
        and #$0F
        ; b0:68E4 BSR digit_put
        jsr digit_put
b0_loc_68E6:
        ; b0:68E6 LDA <<3,U ; 7번째 자리
        ldy #3
        lda (rU),y
        ; b0:68E8 LSRA
        lsr a
        ; b0:68E9 LSRA
        lsr a
        ; b0:68EA LSRA
        lsr a
        ; b0:68EB LSRA
        lsr a
        ; b0:68EC ANDA #$0F
        and #$0F
b0_loc_68EE:
        ; b0:68EE BSR digit_put
        jsr digit_put
        ; b0:68F0 LDA <<3,U ; 8번째 자리, digit_put 으로 이어짐
        ldy #3
        lda (rU),y
        ; b0:68F2 ANDA #$0F
        and #$0F

; X에 타일 A를 쓰고 다음 열로 간다. 여기서 B를 0으로 만들므로 호출한 쪽마다 싣는 속성(digit_attr)은 효과가 없다. 해는 없다: 명령 3은 0으로만 요청된다
digit_put:
        ; b0:68F4 LDB #$00 ; 항상 색 0
        stz z:rB
        ; b0:68F6 STB >-$400,X ; 색 맵
        ldx #$00
        ldy #$FC
        jsr vpokeBX
        ; b0:68FA STA ,X
        ldx #$00
        ldy #$00
        jsr vpokeX
        ; b0:68FC LEAX <-$20,X ; 오른쪽 다음 열
        tay
        sec
        lda z:rX
        sbc #32
        sta z:rX
        bcs L39_
        dec z:rX+1
L39_:
        tya
        ; b0:68FF RTS
        rts

; 명령 5: 점수를 지운다. B = 0 모두, 1 플레이어 1, 2 플레이어 2, 3 최고 점수. 어트랙트 모드에서는 항상 모두
cmd_clear_score:
        ; b0:6900 LDA <game_running ; 어트랙트 모드
        lda a:game_running
        ; b0:6902 BNE b0_loc_6905
        bne b0_loc_6905
        ; b0:6904 CLRB  ; 실행되지 않음, clear_all_scores 참조
        stz z:rB
b0_loc_6905:
        ; b0:6905 LSLB  ; 워드 표
        asl z:rB
        ; b0:6906 LDY #clear_score_table
        ldx #<(clear_score_table)
        stx z:rY
        ldx #>(clear_score_table)
        stx z:rY+1
        ; b0:690A JMP [B,Y]
        ldx z:rB
        jmp (T_b0_690A,x)

; 플레이어 1의 점수를 지운다
clear_score_p1:
        ; b0:6914 LDX #p1_score ; 플레이어 1
        ldx #<(p1_score)
        stx z:rX
        ldx #>(p1_score)
        stx z:rX+1
        ; b0:6917 BRA b0_loc_6929
        bra b0_loc_6929

; 플레이어 2의 점수를 지운다
clear_score_p2:
        ; b0:6919 LDX #p2_score ; 플레이어 2
        ldx #<(p2_score)
        stx z:rX
        ldx #>(p2_score)
        stx z:rX+1
        ; b0:691C BRA b0_loc_6929
        bra b0_loc_6929

; 최고 점수를 지운다
clear_high_score:
        ; b0:691E LDX #high_score ; 최고 점수
        ldx #<(high_score)
        stx z:rX
        ldx #>(high_score)
        stx z:rX+1
        ; b0:6921 BRA b0_loc_6929
        bra b0_loc_6929

; 두 점수와 최고 점수를 지운다
; 실행되지 않음: 0501 과 0502 만, 그것도 game_running 이 설정된 때만 요청되므로 최고 점수는 지워지지 않는다
clear_all_scores:
        ; b0:6923 BSR clear_score_p1
        jsr clear_score_p1
        ; b0:6925 BSR clear_score_p2
        jsr clear_score_p2
        ; b0:6927 BRA clear_high_score
        bra clear_high_score
b0_loc_6929:
        ; b0:6929 CLR ,X+ ; BCD 8자리
        cla
        sta (rX)
        inc z:rX
        bne L40_
        inc z:rX+1
L40_:
        ; b0:692B CLR ,X+
        cla
        sta (rX)
        inc z:rX
        bne L41_
        inc z:rX+1
L41_:
        ; b0:692D CLR ,X+
        cla
        sta (rX)
        inc z:rX
        bne L42_
        inc z:rX+1
L42_:
        ; b0:692F CLR ,X
        cla
        sta (rX)
        ; b0:6931 RTS
        rts

; 명령 6: 점수를 그린다. B = 0 모두, 1 플레이어 1, 2 플레이어 2, 3 최고 점수. 어트랙트 모드에서는 항상 모두
cmd_draw_score:
        ; b0:6932 LDA <game_running ; 어트랙트 모드
        lda a:game_running
        ; b0:6934 BNE b0_loc_6937
        bne b0_loc_6937
        ; b0:6936 CLRB  ; 모두
        stz z:rB
b0_loc_6937:
        ; b0:6937 LSLB  ; 워드 표
        asl z:rB
        ; b0:6938 LDY #draw_score_table
        ldx #<(draw_score_table)
        stx z:rY
        ldx #>(draw_score_table)
        stx z:rY+1
        ; b0:693C JMP [B,Y]
        ldx z:rB
        jmp (T_b0_693C,x)

; 두 점수와 최고 점수를 그린다
; 실행되지 않음, draw_high_score 참조
draw_all_scores:
        ; b0:6946 BSR draw_score_p1 ; 플레이어 1
        jsr draw_score_p1
        ; b0:6948 BSR draw_score_p2 ; 플레이어 2
        jsr draw_score_p2

; 최고 점수를 그린다. 실행되지 않음: 0601 과 0602 만 요청된다. 실행된다면 버그: number_draw_10 은 다른 곳보다 두 열 오른쪽에서 시작하므로, 다음에 보통으로 그리면 옛 숫자 두 자리가 남아 25800 이 2580000 으로 보인다(강제로 확인)
draw_high_score:
        ; b0:694A LDU #high_score
        ldx #<(high_score)
        stx z:rU
        ldx #>(high_score)
        stx z:rU+1
        ; b0:694D LDX #K1_TILE_B+$261 ; 줄 1, 열 19
        ldx #$61
        stx z:rX
        ldx #$2E
        stx z:rX+1
        ; b0:6950 LDB <digit_attr ; 효과 없음, digit_put 참조
        ldx z:digit_attr
        stx z:rB
        ; b0:6952 JSR number_draw_10
        jsr number_draw_10
        ; b0:6955 RTS
        rts

; 플레이어 1의 점수를 그린다
draw_score_p1:
        ; b0:6956 LDU #p1_score ; 게임은 점수를 명령 4와 10 으로 표시; 0601 / 0602 는 플레이어가 참가할 때만
        ldx #<(p1_score)
        stx z:rU
        ldx #>(p1_score)
        stx z:rU+1
        ; b0:6959 LDX #K1_TILE_B+$3A1 ; 줄 1, 열 29
        ldx #$A1
        stx z:rX
        ldx #$2F
        stx z:rX+1
        ; b0:695C LDB <digit_attr ; 효과 없음, digit_put 참조
        ldx z:digit_attr
        stx z:rB
        ; b0:695E JSR number_draw
        jsr number_draw
        ; b0:6961 RTS
        rts

; 플레이어 2의 점수를 그린다
draw_score_p2:
        ; b0:6962 LDU #p2_score
        ldx #<(p2_score)
        stx z:rU
        ldx #>(p2_score)
        stx z:rU+1
        ; b0:6965 LDX #K1_TILE_B+$121 ; 줄 1, 열 9
        ldx #$21
        stx z:rX
        ldx #$2D
        stx z:rX+1
        ; b0:6968 LDB <digit_attr ; 효과 없음, digit_put 참조
        ldx z:digit_attr
        stx z:rB
        ; b0:696A JSR number_draw
        jsr number_draw
        ; b0:696D RTS
        rts

; attr_text_table 의 문자열 B를 그린다; B b7 = 지운다. 문자열은 cmd_text 와 같지만 주소마다 속성 바이트가 뒤따른다
attr_text_draw:
        ; b0:6A2B LDX #attr_text_table
        ldx #<(attr_text_table)
        stx z:rX
        ldx #>(attr_text_table)
        stx z:rX+1
        ; b0:6A2E LSLB  ; b7을 캐리로
        asl z:rB
        ; b0:6A2F BCS b0_loc_6A51 ; 지우기
        bcs b0_loc_6A51
        ; b0:6A31 LDU B,X
        ldy z:rB
        lda (rX),y
        sta z:rU+1
        iny
        lda (rX),y
        sta z:rU
b0_loc_6A33:
        ; b0:6A33 LDX ,U++ ; 화면 주소
        lda (rU)
        sta z:rX+1
        ldy #1
        lda (rU),y
        sta z:rX
        inc z:rU
        bne L43_
        inc z:rU+1
L43_:
        inc z:rU
        bne L44_
        inc z:rU+1
L44_:
        ; b0:6A35 LDB ,U+ ; 속성
        lda (rU)
        sta z:rB
        inc z:rU
        bne L45_
        inc z:rU+1
L45_:
b0_loc_6A37:
        ; b0:6A37 LDA ,U+
        lda (rU)
        inc z:rU
        bne L46_
        inc z:rU+1
L46_:
        tax
        ; b0:6A39 BEQ b0_loc_6A4E ; 0: 건너뜀
        beq b0_loc_6A37
        ; b0:6A3B CMPA #$3F ; 끝 표시
        cmp #$3F
        ; b0:6A3D BEQ b0_loc_6A50
        beq b0_loc_6A50
        ; b0:6A3F CMPA #$2F ; 새 주소와 속성이 이어짐
        cmp #$2F
        ; b0:6A41 BEQ b0_loc_6A33
        beq b0_loc_6A33
        ; b0:6A43 SUBA #$30 ; 문자를 타일 코드로
        sec
        sbc #$30
        ; b0:6A45 STB >-$400,X ; 색 맵
        ldx #$00
        ldy #$FC
        jsr vpokeBX
        ; b0:6A49 STA ,X
        ldx #$00
        ldy #$00
        jsr vpokeX
        ; b0:6A4B LEAX <-$20,X ; 오른쪽 다음 열
        tay
        sec
        lda z:rX
        sbc #32
        sta z:rX
        bcs L47_
        dec z:rX+1
L47_:
        tya
b0_loc_6A4E:
        ; b0:6A4E BRA b0_loc_6A37
        bra b0_loc_6A37
b0_loc_6A50:
        ; b0:6A50 RTS
        rts
b0_loc_6A51:
        ; b0:6A51 LDU B,X ; 지우기 분기는 쓰이지 않음: b7을 켜는 호출이 없다
        ldy z:rB
        lda (rX),y
        sta z:rU+1
        iny
        lda (rX),y
        sta z:rU
b0_loc_6A53:
        ; b0:6A53 LDX ,U++
        lda (rU)
        sta z:rX+1
        ldy #1
        lda (rU),y
        sta z:rX
        inc z:rU
        bne L48_
        inc z:rU+1
L48_:
        inc z:rU
        bne L49_
        inc z:rU+1
L49_:
        ; b0:6A55 LDB ,U+ ; 속성
        lda (rU)
        sta z:rB
        inc z:rU
        bne L50_
        inc z:rU+1
L50_:
b0_loc_6A57:
        ; b0:6A57 LDA ,U+
        lda (rU)
        inc z:rU
        bne L51_
        inc z:rU+1
L51_:
        tax
        ; b0:6A59 BEQ b0_loc_6A6E ; 0: 건너뜀
        beq b0_loc_6A57
        ; b0:6A5B CMPA #$3F ; 끝 표시
        cmp #$3F
        ; b0:6A5D BEQ b0_loc_6A50
        beq b0_loc_6A50
        ; b0:6A5F CMPA #$2F ; 새 주소와 속성이 이어짐
        cmp #$2F
        ; b0:6A61 BEQ b0_loc_6A53
        beq b0_loc_6A53
        ; b0:6A63 LDA #$10 ; 빈칸
        lda #$10
        ; b0:6A65 STB >-$400,X
        ldx #$00
        ldy #$FC
        jsr vpokeBX
        ; b0:6A69 STA ,X
        ldx #$00
        ldy #$00
        jsr vpokeX
        ; b0:6A6B LEAX <-$20,X ; 오른쪽 다음 열
        tay
        sec
        lda z:rX
        sbc #32
        sta z:rX
        bcs L52_
        dec z:rX+1
L52_:
        tya
b0_loc_6A6E:
        ; b0:6A6E BRA b0_loc_6A57
        bra b0_loc_6A57

; 명령 8, 9, $0B, $0C: 아무 일도 안 함
cmd_nop:
        ; b0:6AFA RTS
        rts

; 명령 $0A: "CREDIT"과 크레디트 수, 또는 "FREE PLAY"를 그린다
cmd_draw_credits:
        ; b0:6AFB LDB #$04 ; FREE PLAY
        rts

; 명령 $0D: 최고 점수 화면: 제목, 이어서 rank_table 기록 8개의 글자와 점수
cmd_draw_ranking:
        ; b0:6B10 LDB #$01 ; 순위 번호와 열 제목
        ldx #$01
        stx z:rB
        ; b0:6B12 JSR attr_text_draw
        jsr attr_text_draw
        ; b0:6B15 LDB #$05 ; SCORE RANKING
        ldx #$05
        stx z:rB
        ; b0:6B17 JSR attr_text_draw
        jsr attr_text_draw
        ; b0:6B1A LDB #$08 ; 기록 8개
        ldx #$08
        stx z:rB
        ; b0:6B1C STB <cmd_tmp
        ldx z:rB
        stx z:cmd_tmp
        ; b0:6B1E CLR <cmd_tmp1 ; 기록 번호
        stz z:cmd_tmp1
b0_loc_6B20:
        ; b0:6B20 LDA <cmd_tmp1
        lda z:cmd_tmp1
        ; b0:6B22 LSLA  ; 표 항목당 5바이트
        asl a
        ; b0:6B23 LSLA
        asl a
        ; b0:6B24 ADDA <cmd_tmp1
        clc
        adc z:cmd_tmp1
        ; b0:6B26 LDY #ranking_line_table
        ldx #<(ranking_line_table)
        stx z:rY
        ldx #>(ranking_line_table)
        stx z:rY+1
        ; b0:6B2A LEAY A,Y
        clx
        tay
        bpl L53_
        dex
L53_:
        clc
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        ; b0:6B2C LDU ,Y++ ; 그 기록
        lda (rY)
        sta z:rU+1
        ldy #1
        lda (rY),y
        sta z:rU
        inc z:rY
        bne L54_
        inc z:rY+1
L54_:
        inc z:rY
        bne L55_
        inc z:rY+1
L55_:
        ; b0:6B2E LDX ,Y++ ; 화면 주소
        lda (rY)
        sta z:rX+1
        ldy #1
        lda (rY),y
        sta z:rX
        inc z:rY
        bne L56_
        inc z:rY+1
L56_:
        inc z:rY
        bne L57_
        inc z:rY+1
L57_:
        ; b0:6B30 LEAX <<2,X ; 두 줄 아래
        inc z:rX
        bne L58_
        inc z:rX+1
L58_:
        inc z:rX
        bne L59_
        inc z:rX+1
L59_:
        ; b0:6B32 LDB ,Y ; 속성, 1위는 7
        lda (rY)
        sta z:rB
        ; b0:6B34 STB >-$400,X ; 글자 세 개의 색
        ldx #$00
        ldy #$FC
        jsr vpokeBX
        ; b0:6B38 STB >-$420,X
        ldx #$E0
        ldy #$FB
        jsr vpokeBX
        ; b0:6B3C STB >-$440,X
        ldx #$C0
        ldy #$FB
        jsr vpokeBX
        ; b0:6B40 LDA ,U+ ; 첫째 글자, 이미 타일 코드
        lda (rU)
        inc z:rU
        bne L60_
        inc z:rU+1
L60_:
        ; b0:6B42 STA ,X
        ldx #$00
        ldy #$00
        jsr vpokeX
        ; b0:6B44 LDA ,U+ ; 둘째 글자
        lda (rU)
        inc z:rU
        bne L61_
        inc z:rU+1
L61_:
        ; b0:6B46 STA <-$20,X
        ldx #$E0
        ldy #$FF
        jsr vpokeX
        ; b0:6B49 LDA ,U+ ; 셋째 글자
        lda (rU)
        inc z:rU
        bne L62_
        inc z:rU+1
L62_:
        ; b0:6B4B STA <-$40,X
        ldx #$C0
        ldy #$FF
        jsr vpokeX
        ; b0:6B4E LEAX >-$A0,X ; 5열 더 가서: 점수
        tay
        sec
        lda z:rX
        sbc #160
        sta z:rX
        bcs L63_
        dec z:rX+1
L63_:
        tya
        ; b0:6B52 LEAU <<1,U ; 넷째 바이트는 표시하지 않는다
        inc z:rU
        bne L64_
        inc z:rU+1
L64_:
        ; b0:6B54 JSR number_draw_attr
        jsr number_draw_attr
        ; b0:6B57 INC <cmd_tmp1
        inc z:cmd_tmp1
        ; b0:6B59 DEC <cmd_tmp
        dec z:cmd_tmp
        ; b0:6B5B BNE b0_loc_6B20 ; 다음 순위
        beq *+5
        jmp b0_loc_6B20
        ; b0:6B5D RTS
        rts

; number_draw 와 같지만 속성은 B로 받는다
number_draw_attr:
        ; b0:6B5E LDA ,U ; 1번째 자리
        lda (rU)
        ; b0:6B60 LSRA
        lsr a
        ; b0:6B61 LSRA
        lsr a
        ; b0:6B62 LSRA
        lsr a
        ; b0:6B63 LSRA
        lsr a
        ; b0:6B64 ANDA #$0F
        and #$0F
        ; b0:6B66 BNE b0_loc_6BB5 ; 여기부터 모든 자리를 그린다
        bne b0_loc_6BB5
        ; b0:6B68 LDA #$10 ; 빈칸
        lda #$10
        ; b0:6B6A JSR digit_put_attr
        jsr digit_put_attr
        ; b0:6B6D LDA ,U ; 2번째 자리
        lda (rU)
        ; b0:6B6F ANDA #$0F
        and #$0F
        ; b0:6B71 BNE b0_loc_6BBF ; 처음으로 의미 있는 자리
        bne b0_loc_6BBF
        ; b0:6B73 LDA #$10
        lda #$10
        ; b0:6B75 BSR digit_put_attr
        jsr digit_put_attr
        ; b0:6B77 LDA <<1,U ; 3번째 자리
        ldy #1
        lda (rU),y
        ; b0:6B79 LSRA
        lsr a
        ; b0:6B7A LSRA
        lsr a
        ; b0:6B7B LSRA
        lsr a
        ; b0:6B7C LSRA
        lsr a
        ; b0:6B7D ANDA #$0F
        and #$0F
        ; b0:6B7F BNE b0_loc_6BC5 ; 처음으로 의미 있는 자리
        bne b0_loc_6BC5
        ; b0:6B81 LDA #$10
        lda #$10
        ; b0:6B83 BSR digit_put_attr
        jsr digit_put_attr
        ; b0:6B85 LDA <<1,U ; 4번째 자리
        ldy #1
        lda (rU),y
        ; b0:6B87 ANDA #$0F
        and #$0F
        ; b0:6B89 BNE b0_loc_6BCF
        bne b0_loc_6BCF
        ; b0:6B8B LDA #$10 ; 빈칸
        lda #$10
        ; b0:6B8D BSR digit_put_attr
        jsr digit_put_attr
        ; b0:6B8F LDA <<2,U ; 5번째 자리
        ldy #2
        lda (rU),y
        ; b0:6B91 LSRA
        lsr a
        ; b0:6B92 LSRA
        lsr a
        ; b0:6B93 LSRA
        lsr a
        ; b0:6B94 LSRA
        lsr a
        ; b0:6B95 ANDA #$0F
        and #$0F
        ; b0:6B97 BNE b0_loc_6BD5 ; 처음으로 의미 있는 자리
        bne b0_loc_6BD5
        ; b0:6B99 LDA #$10
        lda #$10
        ; b0:6B9B BSR digit_put_attr
        jsr digit_put_attr
        ; b0:6B9D LDA <<2,U ; 6번째 자리
        ldy #2
        lda (rU),y
        ; b0:6B9F ANDA #$0F
        and #$0F
        ; b0:6BA1 BNE b0_loc_6BDF
        bne b0_loc_6BDF
        ; b0:6BA3 LDA #$10 ; 빈칸
        lda #$10
        ; b0:6BA5 BSR digit_put_attr
        jsr digit_put_attr
        ; b0:6BA7 LDA <<3,U ; 7번째 자리
        ldy #3
        lda (rU),y
        ; b0:6BA9 LSRA
        lsr a
        ; b0:6BAA LSRA
        lsr a
        ; b0:6BAB LSRA
        lsr a
        ; b0:6BAC LSRA
        lsr a
        ; b0:6BAD ANDA #$0F
        and #$0F
        ; b0:6BAF BNE b0_loc_6BE5 ; 처음으로 의미 있는 자리
        bne b0_loc_6BE5
        ; b0:6BB1 LDA #$10
        lda #$10
        ; b0:6BB3 BRA b0_loc_6BED ; 빈칸, 이어서 마지막 자리
        bra b0_loc_6BED
b0_loc_6BB5:
        ; b0:6BB5 LDA ,U ; 1번째 자리, 여기부터 0도 그린다
        lda (rU)
        ; b0:6BB7 LSRA
        lsr a
        ; b0:6BB8 LSRA
        lsr a
        ; b0:6BB9 LSRA
        lsr a
        ; b0:6BBA LSRA
        lsr a
        ; b0:6BBB ANDA #$0F
        and #$0F
        ; b0:6BBD BSR digit_put_attr
        jsr digit_put_attr
b0_loc_6BBF:
        ; b0:6BBF LDA ,U ; 2번째 자리
        lda (rU)
        ; b0:6BC1 ANDA #$0F
        and #$0F
        ; b0:6BC3 BSR digit_put_attr
        jsr digit_put_attr
b0_loc_6BC5:
        ; b0:6BC5 LDA <<1,U ; 3번째 자리
        ldy #1
        lda (rU),y
        ; b0:6BC7 LSRA
        lsr a
        ; b0:6BC8 LSRA
        lsr a
        ; b0:6BC9 LSRA
        lsr a
        ; b0:6BCA LSRA
        lsr a
        ; b0:6BCB ANDA #$0F
        and #$0F
        ; b0:6BCD BSR digit_put_attr
        jsr digit_put_attr
b0_loc_6BCF:
        ; b0:6BCF LDA <<1,U ; 4번째 자리
        ldy #1
        lda (rU),y
        ; b0:6BD1 ANDA #$0F
        and #$0F
        ; b0:6BD3 BSR digit_put_attr
        jsr digit_put_attr
b0_loc_6BD5:
        ; b0:6BD5 LDA <<2,U ; 5번째 자리
        ldy #2
        lda (rU),y
        ; b0:6BD7 LSRA
        lsr a
        ; b0:6BD8 LSRA
        lsr a
        ; b0:6BD9 LSRA
        lsr a
        ; b0:6BDA LSRA
        lsr a
        ; b0:6BDB ANDA #$0F
        and #$0F
        ; b0:6BDD BSR digit_put_attr
        jsr digit_put_attr
b0_loc_6BDF:
        ; b0:6BDF LDA <<2,U ; 6번째 자리
        ldy #2
        lda (rU),y
        ; b0:6BE1 ANDA #$0F
        and #$0F
        ; b0:6BE3 BSR digit_put_attr
        jsr digit_put_attr
b0_loc_6BE5:
        ; b0:6BE5 LDA <<3,U ; 7번째 자리
        ldy #3
        lda (rU),y
        ; b0:6BE7 LSRA
        lsr a
        ; b0:6BE8 LSRA
        lsr a
        ; b0:6BE9 LSRA
        lsr a
        ; b0:6BEA LSRA
        lsr a
        ; b0:6BEB ANDA #$0F
        and #$0F
b0_loc_6BED:
        ; b0:6BED BSR digit_put_attr
        jsr digit_put_attr
        ; b0:6BEF LDA <<3,U ; 8번째 자리, digit_put_attr 로 이어짐
        ldy #3
        lda (rU),y
        ; b0:6BF1 ANDA #$0F
        and #$0F

; X에 타일 A를 속성 B로 쓰고 다음 열로 간다
digit_put_attr:
        ; b0:6BF3 STB >-$400,X
        ldx #$00
        ldy #$FC
        jsr vpokeBX
        ; b0:6BF7 STA ,X
        ldx #$00
        ldy #$00
        jsr vpokeX
        ; b0:6BF9 LEAX <-$20,X ; 오른쪽 다음 열
        tay
        sec
        lda z:rX
        sbc #32
        sta z:rX
        bcs L65_
        dec z:rX+1
L65_:
        tya
        ; b0:6BFC RTS
        rts

; 명령 $0E: "1ST BONUS AT n PTS", 보너스가 반복되면 "AND THEN EVERY n PTS"도. 점수는 cmd_tmp 에서 조립한다(BCD 4바이트)
cmd_draw_bonus_info:
        ; b0:6C25 TST <bonus_repeat ; 보너스 목숨 하나뿐
        ldx z:bonus_repeat
        ; b0:6C27 BNE b0_loc_6C45
        bne b0_loc_6C45
        ; b0:6C29 LDX txt_1st_bonus ; 글 줄의 주소, 문자열 자체에서 읽는다
        ldx a:txt_1st_bonus+1
        stx z:rX
        ldx a:txt_1st_bonus
        stx z:rX+1
        ; b0:6C2C LEAX >-$1A0,X ; 13 열 더 가서: 글 뒤
        tay
        clc
        lda z:rX
        adc #<(-416)
        sta z:rX
        lda z:rX+1
        adc #>(-416)
        sta z:rX+1
        tya
        ; b0:6C30 LDU #cmd_tmp ; 그릴 수
        ldx #<(cmd_tmp)
        stx z:rU
        ldx #>(cmd_tmp)
        stx z:rU+1
        ; b0:6C33 LDD <first_bonus ; 상위 4자리
        ldx z:first_bonus+1
        stx z:rB
        lda z:first_bonus
        ; b0:6C35 STD <cmd_tmp
        sta z:cmd_tmp
        ldx z:rB
        stx z:cmd_tmp+1

; 보너스 점수의 셋째 바이트는 여기서 버린다; 모든 설정에서 0이다
        ; b0:6C37 CLR <cmd_tmp2 ; 하위 4자리 0
        stz z:cmd_tmp2
        ; b0:6C39 CLR <cmd_tmp3
        stz z:cmd_tmp3
        ; b0:6C3B LDB #$00
        stz z:rB
        ; b0:6C3D JSR number_draw_10 ; 앞은 빈칸
        jsr number_draw_10
        ; b0:6C40 LDB #$06 ; 1ST BONUS AT
        ldx #$06
        stx z:rB
        ; b0:6C42 JMP attr_text_draw
        jmp attr_text_draw
b0_loc_6C45:
        ; b0:6C45 LDX txt_1st_bonus ; 반복 보너스: 먼저 첫 줄의 수
        ldx a:txt_1st_bonus+1
        stx z:rX
        ldx a:txt_1st_bonus
        stx z:rX+1
        ; b0:6C48 LEAX >-$1A0,X ; 글 뒤
        tay
        clc
        lda z:rX
        adc #<(-416)
        sta z:rX
        lda z:rX+1
        adc #>(-416)
        sta z:rX+1
        tya
        ; b0:6C4C LDU #cmd_tmp
        ldx #<(cmd_tmp)
        stx z:rU
        ldx #>(cmd_tmp)
        stx z:rU+1
        ; b0:6C4F LDD <first_bonus ; 첫 보너스
        ldx z:first_bonus+1
        stx z:rB
        lda z:first_bonus
        ; b0:6C51 STD <cmd_tmp
        sta z:cmd_tmp
        ldx z:rB
        stx z:cmd_tmp+1
        ; b0:6C53 CLR <cmd_tmp2 ; 하위 4자리 0
        stz z:cmd_tmp2
        ; b0:6C55 CLR <cmd_tmp3
        stz z:cmd_tmp3
        ; b0:6C57 LDB #$00
        stz z:rB
        ; b0:6C59 JSR number_draw_10
        jsr number_draw_10
        ; b0:6C5C LDX txt_then_every ; 둘째 줄
        ldx a:txt_then_every+1
        stx z:rX
        ldx a:txt_then_every
        stx z:rX+1
        ; b0:6C5F LEAX >-$1A0,X ; 글 뒤
        tay
        clc
        lda z:rX
        adc #<(-416)
        sta z:rX
        lda z:rX+1
        adc #>(-416)
        sta z:rX+1
        tya
        ; b0:6C63 LDU #cmd_tmp
        ldx #<(cmd_tmp)
        stx z:rU
        ldx #>(cmd_tmp)
        stx z:rU+1
        ; b0:6C66 LDD <bonus_interval ; 이후 보너스 목숨의 간격
        ldx z:bonus_interval+1
        stx z:rB
        lda z:bonus_interval
        ; b0:6C68 STD <cmd_tmp
        sta z:cmd_tmp
        ldx z:rB
        stx z:cmd_tmp+1
        ; b0:6C6A CLR <cmd_tmp2 ; 하위 4자리 0
        stz z:cmd_tmp2
        ; b0:6C6C CLR <cmd_tmp3
        stz z:cmd_tmp3
        ; b0:6C6E LDB #$00
        stz z:rB
        ; b0:6C70 JSR number_draw_10
        jsr number_draw_10
        ; b0:6C73 LDB #$07 ; 이 문자열은 6번 문자열로 이어진다
        ldx #$07
        stx z:rB
        ; b0:6C75 JMP attr_text_draw
        jmp attr_text_draw

; 명령 $0F: 아무 일도 안 함
cmd_nop_0f:
        ; b0:6CAC RTS
        rts

; 명령 $10: "HIGH", "1UP", "2UP"과 최고 점수를 그린다; B b0 = 플레이어 1의 점수도, b1 = 플레이어 2의 점수도
cmd_draw_top_line:
        ; b0:6CAD STB <cmd_tmp3 ; 플레이어 비트
        ldx z:rB
        stx z:cmd_tmp3
        ; b0:6CAF LDB #$00 ; 색 0
        stz z:rB
        ; b0:6CB1 LDY #txt_high
        ldx #<(txt_high)
        stx z:rY
        ldx #>(txt_high)
        stx z:rY+1
        ; b0:6CB5 LDX #K1_TILE_B+$220 ; 줄 0, 열 17
        ldx #$20
        stx z:rX
        ldx #$2E
        stx z:rX+1
        ; b0:6CB8 BSR label_draw
        jsr label_draw
        ; b0:6CBA LDB #$01 ; 효과 없음, digit_put 참조
        ldx #$01
        stx z:rB
        ; b0:6CBC LDU #high_score
        ldx #<(high_score)
        stx z:rU
        ldx #>(high_score)
        stx z:rU+1
        ; b0:6CBF LDX #K1_TILE_B+$261 ; 줄 1, 열 19
        ldx #$61
        stx z:rX
        ldx #$2E
        stx z:rX+1
        ; b0:6CC2 JSR number_draw
        jsr number_draw
        ; b0:6CC5 LDY #txt_1up ; 1UP
        ldx #<(txt_1up)
        stx z:rY
        ldx #>(txt_1up)
        stx z:rY+1
        ; b0:6CC9 LDX #K1_TILE_B+$340 ; 줄 0, 열 26
        ldx #$40
        stx z:rX
        ldx #$2F
        stx z:rX+1
        ; b0:6CCC LDB #$00
        stz z:rB
        ; b0:6CCE BSR label_draw
        jsr label_draw
        ; b0:6CD0 LDY #txt_2up ; 2UP
        ldx #<(txt_2up)
        stx z:rY
        ldx #>(txt_2up)
        stx z:rY+1
        ; b0:6CD4 LDX #K1_TILE_B+$E0 ; 줄 0, 열 7
        ldx #$E0
        stx z:rX
        ldx #$2C
        stx z:rX+1
        ; b0:6CD7 LDB #$00
        stz z:rB
        ; b0:6CD9 BSR label_draw
        jsr label_draw
        ; b0:6CDB LSR <cmd_tmp3 ; b0: 플레이어 1
        lsr z:cmd_tmp3
        ; b0:6CDD BCC b0_loc_6CE1
        bcc b0_loc_6CE1
        ; b0:6CDF BSR top_line_score_p1
        jsr top_line_score_p1
b0_loc_6CE1:
        ; b0:6CE1 LSR <cmd_tmp3 ; b1: 플레이어 2
        lsr z:cmd_tmp3
        ; b0:6CE3 BCS top_line_score_p2
        bcs top_line_score_p2
        ; b0:6CE5 RTS
        rts
top_line_score_p2:
        ; b0:6CF1 LDU #p2_score ; 플레이어 2의 점수
        ldx #<(p2_score)
        stx z:rU
        ldx #>(p2_score)
        stx z:rU+1
        ; b0:6CF4 LDB #$00
        stz z:rB
        ; b0:6CF6 LDX #K1_TILE_B+$121 ; 줄 1, 열 9
        ldx #$21
        stx z:rX
        ldx #$2D
        stx z:rX+1
        ; b0:6CF9 JMP number_draw
        jmp number_draw

; 맨 윗줄의 플레이어 1 점수
top_line_score_p1:
        ; b0:6CE6 LDU #p1_score
        ldx #<(p1_score)
        stx z:rU
        ldx #>(p1_score)
        stx z:rU+1
        ; b0:6CE9 LDB #$00
        stz z:rB
        ; b0:6CEB LDX #K1_TILE_B+$3A1 ; 줄 1, 열 29
        ldx #$A1
        stx z:rX
        ldx #$2F
        stx z:rX+1
        ; b0:6CEE JMP number_draw
        jmp number_draw

; Y의 문자들을 $3F 까지 그린다. 입력: X = 화면 주소, B = 속성
label_draw:
        ; b0:6CFC LDA ,Y+
        lda (rY)
        inc z:rY
        bne L66_
        inc z:rY+1
L66_:
        ; b0:6CFE CMPA #$3F ; 끝 표시
        cmp #$3F
        ; b0:6D00 BEQ b0_loc_6D0F
        beq b0_loc_6D0F
        ; b0:6D02 SUBA #$30 ; 문자를 타일 코드로
        sec
        sbc #$30
        ; b0:6D04 STB >-$400,X
        ldx #$00
        ldy #$FC
        jsr vpokeBX
        ; b0:6D08 STA ,X
        ldx #$00
        ldy #$00
        jsr vpokeX
        ; b0:6D0A LEAX <-$20,X ; 오른쪽 다음 열
        tay
        sec
        lda z:rX
        sbc #32
        sta z:rX
        bcs L67_
        dec z:rX+1
L67_:
        tya
        ; b0:6D0D BRA label_draw
        bra label_draw
b0_loc_6D0F:
        ; b0:6D0F RTS
        rts
