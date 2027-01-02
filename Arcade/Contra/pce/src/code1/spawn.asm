; CODE1: 아케이드 코드 B73F - BDA9 를 옮긴 것(원본: src/main/spawn.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 통로 제외: 스테이지가 $39 단위(약 4분) 지속되면 128 프레임마다 옆에서 조준탄 4발
penalty_shots:
        ; B73F LDA <stage_type
        lda z:stage_type
        ; B741 CMPA #$05 ; 통로: 자체 시계가 있다
        cmp #$05
        ; B743 BEQ loc_B7A9
        bne *+5
        jmp loc_B7A9
        ; B745 LDA <stage_time
        lda a:stage_time
        ; B747 CMPA #$39 ; $39 * 256 프레임
        cmp #$39
        ; B749 BCS loc_B7A9
        bcs *+5
        jmp loc_B7A9
        ; B74B LDB <frame_count
        ldx a:frame_count
        stx z:rB
        ; B74D ANDB #$7F ; 128 프레임마다
        lda z:rB
        and #$7F
        sta z:rB
        ; B74F BNE loc_B7A9
        beq *+5
        jmp loc_B7A9
        ; B751 LDX #enemy_shots ; 기록 0과 1: 오른쪽, y = $40 과 $C0
        ldx #<(enemy_shots)
        stx z:rX
        ldx #>(enemy_shots)
        stx z:rX+1
        ; B754 LDD #$E840
        ldx #$40
        stx z:rB
        lda #$E8
        ; B757 BSR penalty_shot_pair
        jsr penalty_shot_pair
        ; B759 LDX #enemy_shot2 ; 기록 2와 3: 왼쪽, y = $50 과 $D0
        ldx #<(enemy_shot2)
        stx z:rX
        ldx #>(enemy_shot2)
        stx z:rX+1
        ; B75C LDD #$0850
        ldx #$50
        stx z:rB
        lda #$08

; 입력: X = 두 탄 기록 중 첫째, A = x, B = y. 둘째는 128 픽셀 아래에서 시작
penalty_shot_pair:
        ; B75F STD <tmp55
        sta z:tmp55
        ldx z:rB
        stx z:tmp55+1
        ; B761 LDA #$02 ; 탄 2발
        lda #$02
        ; B763 STA <tmp54
        sta z:tmp54
loc_B765:
        ; B765 LDA <<-$10,X ; 쓰고 있는 기록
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
        ; B767 BNE loc_B7A2
        beq *+5
        jmp loc_B7A2
        ; B769 LDD #$C0FF ; 상태 바이트 $C0, 종류 -1 = 조준탄
        ldx #$FF
        stx z:rB
        lda #$C0
        ; B76C STD <<-$10,X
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
        lda z:rB
        ldy #1
        sta (rP),y
        ; B76E CLR <<-$0E,X ; 상태 0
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
        ; B770 LDD #$4004 ; 속성, 스크립트 유형
        ldx #$04
        stx z:rB
        lda #$40
        ; B773 STD <<3,X
        ldy #3
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; B775 LDA #$02 ; 스프라이트 코드, 상위 부분
        lda #$02
        ; B777 STA <<-7,X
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
        ; B779 LDD <tmp55 ; 위치
        ldx z:tmp55+1
        stx z:rB
        lda z:tmp55
        ; B77B STA <<-$0C,X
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
        ; B77D STB <<-$0A,X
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
        ; B77F ADDB #$80 ; 화면의 다른 쪽 절반
        lda z:rB
        clc
        adc #$80
        sta z:rB
        ; B781 STB <tmp56
        ldx z:rB
        stx z:tmp56
        ; B783 LDA p1_obj ; 플레이어 1이 게임 중인가?
        lda a:p1_obj
        ; B786 BEQ loc_B796
        beq loc_B796
        ; B788 LDA p1_pos_h ; 표적 = 플레이어 1의 가운데
        lda a:p1_pos_h
        ; B78B ADDA #$10
        clc
        adc #$10
        ; B78D LDB p1_pos_v
        ldx a:p1_pos_v
        stx z:rB
        ; B790 ADDB #$0C
        tax
        lda z:rB
        clc
        adc #$0C
        sta z:rB
        sax
        ; B792 STD <<-2,X ; 상태 0이 속도 워드에서 읽는다
        tax
        clc
        lda z:rX
        adc #<(-2)
        sta z:rP
        lda z:rX+1
        adc #>(-2)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
        ; B794 BRA loc_B7A2
        bra loc_B7A2
loc_B796:
        ; B796 LDA p2_pos_h ; 아니면 플레이어 2
        lda a:p2_pos_h
        ; B799 ADDA #$10
        clc
        adc #$10
        ; B79B LDB p2_pos_v
        ldx a:p2_pos_v
        stx z:rB
        ; B79E ADDB #$0C
        tax
        lda z:rB
        clc
        adc #$0C
        sta z:rB
        sax
        ; B7A0 STD <<-2,X
        tax
        clc
        lda z:rX
        adc #<(-2)
        sta z:rP
        lda z:rX+1
        adc #>(-2)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
loc_B7A2:
        ; B7A2 LEAX <$18,X ; 다음 기록
        tay
        clc
        lda z:rX
        adc #24
        sta z:rX
        bcc L389_
        inc z:rX+1
L389_:
        tya
        ; B7A5 DEC <tmp54
        dec z:tmp54
        ; B7A7 BNE loc_B765
        beq *+5
        jmp loc_B765
loc_B7A9:
        ; B7A9 RTS
        rts

; 가로 스테이지: 출현 목록의 위치에 도달한 보병을 만든다. 입력: X = 첫 보병 기록, B = 기록 수
; 목록: 256 픽셀 단위의 페이지. 항목은 3바이트: b0 1 = 반대쪽에서 나옴, b3-7 위치 / y / b0-1 최소 난이도 / 2, b2-7 종류. 0 바이트가 페이지를 끝낸다
; x가 0 근처면 모니터의 오른쪽 경계(거기서 x는 왼쪽으로 커진다): 이 파일의 주석에서 "오른쪽"은 x가 큰 쪽을 뜻한다
spawn_from_list_h:
        ; B7AA LDU spawn_list_ptr ; 다음 항목
        ldx a:spawn_list_ptr+1
        stx z:rU
        ldx a:spawn_list_ptr
        stx z:rU+1
        ; B7AD STB <tmp54 ; 시도할 빈 기록 수
        ldx z:rB
        stx z:tmp54
        ; B7AF LDD <scroll_y_dist ; 화면의 위치 + 15
        ldx z:scroll_y_dist+1
        stx z:rB
        lda z:scroll_y_dist
        ; B7B1 ADDD #$000F
        tax
        clc
        lda z:rB
        adc #$0F
        sta z:rB
        txa
        adc #$00
        ; B7B4 STD <tmp55
        sta z:tmp55
        ldx z:rB
        stx z:tmp55+1
        ; B7B6 LDA spawn_list_page ; 항목의 위치, 8의 배수
        lda a:spawn_list_page
        ; B7B9 LDB ,U
        tax
        lda (rU)
        sta z:rB
        sax
        ; B7BB ANDB #$F8
        tax
        lda z:rB
        and #$F8
        sta z:rB
        sax
        ; B7BD STD spawn_entry_pos
        sta a:spawn_entry_pos
        ldx z:rB
        stx a:spawn_entry_pos+1
        ; B7C0 CMPD <tmp55 ; 도달했나?
        cmp z:tmp55
        bne L390_
        ldx z:rB
        cpx z:tmp55+1
L390_:
        ; B7C3 BHI loc_B82C ; 아직 아님
        beq L391_
        bcc *+5
        jmp loc_B82C
L391_:
loc_B7C5:
        ; B7C5 LDB ,U ; 빈 페이지
        lda (rU)
        sta z:rB
        ; B7C7 BEQ loc_B80B
        bne *+5
        jmp loc_B80B
        ; B7C9 LDB <<2,U ; 항목에 필요한 난이도
        ldy #2
        lda (rU),y
        sta z:rB
        ; B7CB ANDB #$03
        lda z:rB
        and #$03
        sta z:rB
        ; B7CD LSLB
        asl z:rB
        ; B7CE CMPB <difficulty ; 이 설정에는 너무 어려움
        ldx z:rB
        cpx z:difficulty
        ; B7D0 BHI loc_B80B
        beq L392_
        bcc *+5
        jmp loc_B80B
L392_:
        ; B7D2 LDB <<-$10,X ; 이 기록이 비었나?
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
        sta z:rB
        ; B7D4 BNE loc_B823
        beq *+5
        jmp loc_B823
        ; B7D6 BSR foe_choose_target ; 표적 플레이어를 고른다
        jsr far_s_foe_choose_target
        ; B7D8 LDD <tmp55 ; 얼마나 늦었는지
        ldx z:tmp55+1
        stx z:rB
        lda z:tmp55
        ; B7DA SUBD spawn_entry_pos
        tax
        sec
        lda z:rB
        sbc a:spawn_entry_pos+1
        sta z:rB
        txa
        sbc a:spawn_entry_pos
        ; B7DD SUBB #$0B ; 오른쪽 경계 바로 바깥
        lda z:rB
        sec
        sbc #$0B
        sta z:rB
        ; B7DF STB <<-$0C,X
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; B7E1 LDD #$0100 ; 내구력 1, 상태 바이트 1: 아직 보이지 않음
        stz z:rB
        lda #$01
        ; B7E4 STA <$2E,X
        ldy #46
        sta (rX),y
        ; B7E7 JSR foe_set_status ; 세 부분 모두의 상태 바이트
        jsr foe_set_status
        ; B7EA STB <<-$0E,X ; 상태와 하위 상태 0
        tax
        clc
        lda z:rX
        adc #<(-14)
        sta z:rP
        lda z:rX+1
        adc #>(-14)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; B7EC STB <<-$0D,X
        tax
        clc
        lda z:rX
        adc #<(-13)
        sta z:rP
        lda z:rX+1
        adc #>(-13)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; B7EE LDB #$80 ; 방향 오른쪽
        ldx #$80
        stx z:rB
        ; B7F0 STB <<-3,X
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
        ; B7F2 LDD <<1,U ; A = y, B = 종류와 난이도
        ldy #2
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; B7F4 ANDA #$F8
        and #$F8
        ; B7F6 STA <<-$0A,X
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
        ; B7F8 LSRB  ; b2-7 = 종류
        lsr z:rB
        ; B7F9 LSRB
        lsr z:rB
        ; B7FA STB <<-$0F,X
        tax
        clc
        lda z:rX
        adc #<(-15)
        sta z:rP
        lda z:rX+1
        adc #>(-15)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; B7FC LDA ,U ; b0: 다른 유형
        lda (rU)
        ; B7FE LSRA
        lsr a
        ; B7FF BCC loc_B80B
        bcc loc_B80B
        ; B801 LDA <<-$0C,X ; 8픽셀 더 왼쪽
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
        ; B803 SUBA #$08
        sec
        sbc #$08
        ; B805 STA <<-$0C,X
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
        ; B807 LDA #$04 ; 방향 왼쪽
        lda #$04
        ; B809 STA <<-3,X
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        sta (rP)
loc_B80B:
        ; B80B LEAU <<3,U ; 다음 항목
        tay
        clc
        lda z:rU
        adc #3
        sta z:rU
        bcc L393_
        inc z:rU+1
L393_:
        tya
        ; B80D LDA ,U ; 페이지 끝
        lda (rU)
        ; B80F BEQ loc_B81A
        beq loc_B81A
        ; B811 CMPA <<-3,U ; 같은 위치: 이 프레임에 보병 하나 더
        tax
        clc
        lda z:rU
        adc #<(-3)
        sta z:rP
        lda z:rU+1
        adc #>(-3)
        sta z:rP+1
        txa
        cmp (rP)
        ; B813 BNE loc_B81F
        bne loc_B81F
        ; B815 STU spawn_list_ptr
        ldx z:rU
        stx a:spawn_list_ptr+1
        ldx z:rU+1
        stx a:spawn_list_ptr
        ; B818 BRA loc_B823
        bra loc_B823
loc_B81A:
        ; B81A INC spawn_list_page ; 다음 페이지
        inc a:spawn_list_page
        ; B81D LEAU <<1,U
        inc z:rU
        bne L394_
        inc z:rU+1
L394_:
loc_B81F:
        ; B81F STU spawn_list_ptr
        ldx z:rU
        stx a:spawn_list_ptr+1
        ldx z:rU+1
        stx a:spawn_list_ptr
        ; B822 RTS
        rts
loc_B823:
        ; B823 LEAX <$48,X ; 다음 기록
        tay
        clc
        lda z:rX
        adc #72
        sta z:rX
        bcc L395_
        inc z:rX+1
L395_:
        tya
        ; B826 DEC <tmp54
        dec z:tmp54
        ; B828 BNE loc_B7C5
        beq *+5
        jmp loc_B7C5
        ; B82A BRA loc_B80B ; 남은 기록 없음: 이 항목은 잃는다
        bra loc_B80B
loc_B82C:
        ; B82C RTS
        rts

; 새 보병을 만든다, 스테이지 종류별
spawn_update:
        ; B9B7 LDU #spawn_update_table
        ldx #<(spawn_update_table)
        stx z:rU
        ldx #>(spawn_update_table)
        stx z:rU+1
        ; B9BA LDA <stage_type
        lda z:stage_type
        ; B9BC LSLA
        asl a
        ; B9BD JMP [A,U]
        tax
        jmp (T_B9BD,x)

; 스테이지 종류 0, 둘째 변형만(스테이지 5): 싸움 내내 양쪽에서 종류 $20 과 $21 보병이 달려온다
spawn_type0:
        ; B9CB LDA <stage_variant
        lda z:stage_variant
        ; B9CD BEQ loc_B9EE ; 이 종류의 둘째 스테이지에서만
        beq loc_B9EE
        ; B9CF LDA boss_dead ; 스테이지를 이겼음
        lda a:boss_dead
        ; B9D2 BNE loc_B9EE
        bne loc_B9EE
        ; B9D4 LDA spawning_off ; 출현이 꺼짐
        lda a:spawning_off
        ; B9D7 BNE loc_B9EE
        bne loc_B9EE
        ; B9D9 LDX #spawn_points ; 왼쪽 출현 지점
        ldx #<(spawn_points)
        stx z:rX
        ldx #>(spawn_points)
        stx z:rX+1
        ; B9DC BSR spawn_type0_side
        jsr spawn_type0_side
        ; B9DE LDX #spawn_points_right ; 오른쪽 출현 지점
        ldx #<(spawn_points_right)
        stx z:rX
        ldx #>(spawn_points_right)
        stx z:rX+1
spawn_type0_side:
        ; B9E1 LDA #$04 ; 출현 지점 4개
        lda #$04
        ; B9E3 STA <tmp55
        sta z:tmp55
loc_B9E5:
        ; B9E5 BSR spawn_type0_point
        jsr spawn_type0_point
        ; B9E7 LEAX <$18,X
        tay
        clc
        lda z:rX
        adc #24
        sta z:rX
        bcc L396_
        inc z:rX+1
L396_:
        tya
        ; B9EA DEC <tmp55
        dec z:tmp55
        ; B9EC BNE loc_B9E5
        bne loc_B9E5
loc_B9EE:
        ; B9EE RTS
        rts

; 스테이지 종류 2와 4: 할 일 없음
spawn_none:
        ; BA36 RTS
        rts

; 통로 스테이지: 벽이 닫혀 있는 동안 두 문에서 보병이 나온다
spawn_corridor:
        ; BA37 LDA <fight_lock
        lda z:fight_lock
        ; BA39 BEQ loc_BA50 ; 벽이 열림: 아무도 나오지 않는다
        beq loc_BA50
        ; BA3B LDA spawning_off ; 출현이 꺼짐
        lda a:spawning_off
        ; BA3E BNE loc_BA50
        bne loc_BA50
        ; BA40 LDX #spawn_points ; 문 두 개
        ldx #<(spawn_points)
        stx z:rX
        ldx #>(spawn_points)
        stx z:rX+1
        ; BA43 LDA #$02
        lda #$02
        ; BA45 STA <tmp55
        sta z:tmp55
loc_BA47:
        ; BA47 BSR spawn_corridor_door
        jsr spawn_corridor_door
        ; BA49 LEAX <$18,X
        tay
        clc
        lda z:rX
        adc #24
        sta z:rX
        bcc L397_
        inc z:rX+1
L397_:
        tya
        ; BA4C DEC <tmp55
        dec z:tmp55
        ; BA4E BNE loc_BA47
        bne loc_BA47
loc_BA50:
        ; BA50 RTS
        rts
spawn_type0_point:
        ; B9EF LDA <frame_count ; 타이머는 두 프레임마다 센다
        lda a:frame_count
        ; B9F1 ANDA #$01
        and #$01
        ; B9F3 BEQ loc_BA63
        beq loc_BA63
        ; B9F5 DEC <<5,X ; 아직 아님
        ldy #5
        lda (rX),y
        dec a
        sta (rX),y
        ; B9F7 BNE loc_BA63
        bne loc_BA63
        ; B9F9 LDU #spawn_type0_intervals ; 유형과 랭크별 간격
        ldx #<(spawn_type0_intervals)
        stx z:rU
        ldx #>(spawn_type0_intervals)
        stx z:rU+1
        ; B9FC LDA <<4,X ; 출현 지점의 유형
        ldy #4
        lda (rX),y
        ; B9FE LSLA
        asl a
        ; B9FF LDU A,U
        tay
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        ; BA01 LDB <rank ; 랭크 / 2
        ldx z:rank
        stx z:rB
        ; BA03 LSRB
        lsr z:rB
        ; BA04 LDA B,U
        ldy z:rB
        lda (rU),y
        ; BA06 STA <<5,X ; 이 지점의 다음 보병
        ldy #5
        sta (rX),y
        ; BA08 BSR spawn_type0_pick ; B = 종류
        jsr far_s_spawn_type0_pick
        ; BA0A LDA #$0A ; 기록 10개
        lda #$0A
        ; BA0C BSR spawn_foe
        jsr far_s_spawn_foe
        ; BA0E RTS
        rts
spawn_corridor_door:
        ; BA51 LDA <frame_count ; 두 프레임마다
        lda a:frame_count
        ; BA53 ANDA #$01
        and #$01
        ; BA55 BEQ loc_BA63
        beq loc_BA63
        ; BA57 DEC <<5,X ; 문 타이머
        ldy #5
        lda (rX),y
        dec a
        sta (rX),y
        ; BA59 BNE loc_BA63
        bne loc_BA63
        ; BA5B LDA #$50 ; 다음 것까지 160 프레임
        lda #$50
        ; BA5D STA <<5,X
        ldy #5
        sta (rX),y
        ; BA5F BSR spawn_corridor_pick ; B = 종류
        jsr far_s_spawn_corridor_pick
        ; BA61 BSR spawn_foe_of_8
        jsr far_s_spawn_foe_of_8
loc_BA63:
        ; BA63 RTS
        rts

; 스테이지 종류 3: 목록의 보병, 출현 지점의 보병, 큰 물체
spawn_horizontal:
        ; BAB9 LDA <auto_scroll ; 자동 스크롤 중: 새 보병 없음
        lda z:auto_scroll
        ; BABB BNE loc_BACB
        bne loc_BACB
        ; BABD LDX #soldiers ; 보병 기록 10 개
        ldx #<(soldiers)
        stx z:rX
        ldx #>(soldiers)
        stx z:rX+1
        ; BAC0 LDB #$0A
        ldx #$0A
        stx z:rB
        ; BAC2 JSR spawn_from_list_h
        jsr spawn_from_list_h
        ; BAC5 JSR spawn_h_points
        jsr spawn_h_points
        ; BAC8 JSR big_obj_trigger
        jsr big_obj_trigger
loc_BACB:
        ; BACB RTS
        rts
spawn_h_points:
        ; BACC LDA spawning_off ; 출현이 꺼짐
        lda a:spawning_off
        ; BACF BNE loc_BACB
        bne loc_BACB
        ; BAD1 LDA boss_obj ; 큰 물체가 있는 동안은 안 함
        lda a:boss_obj
        ; BAD4 BNE loc_BACB
        bne loc_BACB
        ; BAD6 BSR spawn_h_left ; 왼쪽, 다음에 오른쪽
        jsr spawn_h_left
        ; BAD8 JMP spawn_h_right
        jmp spawn_h_right
spawn_h_left:
        ; BADB CLR <tmp59 ; 쪽 0 = 왼쪽
        stz z:tmp59
        ; BADD LDX #spawn_points
        ldx #<(spawn_points)
        stx z:rX
        ldx #>(spawn_points)
        stx z:rX+1

; 입력: X = 출현 지점 4개 중 첫째, tmp59 = 쪽
spawn_h_side:
        ; BAE0 LDA #$04
        lda #$04
        ; BAE2 STA <tmp55
        sta z:tmp55
loc_BAE4:
        ; BAE4 BSR spawn_point_ready ; 때가 됐고 거기 바닥이 있나?
        jsr spawn_point_ready
        ; BAE6 BCC loc_BAEE
        bcc loc_BAEE
        ; BAE8 BSR spawn_h_set_timer ; 다음 간격
        jsr far_s_spawn_h_set_timer
        ; BAEA BSR spawn_h_pick ; B = 종류
        jsr far_s_spawn_h_pick
        ; BAEC BSR foe_new ; 보병을 만든다
        jsr far_s_foe_new
loc_BAEE:
        ; BAEE LEAX <$18,X ; 다음 지점
        tay
        clc
        lda z:rX
        adc #24
        sta z:rX
        bcc L399_
        inc z:rX+1
L399_:
        tya
        ; BAF1 DEC <tmp55
        dec z:tmp55
        ; BAF3 BNE loc_BAE4
        bne loc_BAE4
        ; BAF5 RTS
        rts

; 출력: 캐리 1 = 출현 지점 X의 타이머가 다 됐고 그 8픽셀 안쪽에 바닥이 있다
spawn_point_ready:
        ; BAF6 LDA <frame_count ; 타이머는 네 프레임마다 센다
        lda a:frame_count
        ; BAF8 ANDA #$03
        and #$03
        ; BAFA BNE loc_BB1A
        bne loc_BB1A
        ; BAFC DEC <<5,X ; 아직 아님
        ldy #5
        lda (rX),y
        dec a
        sta (rX),y
        ; BAFE BNE loc_BB1A
        bne loc_BB1A
        ; BB00 LDA #$08 ; 안쪽으로 8픽셀
        lda #$08
        ; BB02 TST <tmp59 ; 오른쪽: 반대 방향
        ldx z:tmp59
        ; BB04 BEQ loc_BB07
        beq loc_BB07
        ; BB06 NEGA
        eor #$FF
        inc a
loc_BB07:
        ; BB07 ADDA <<-$0C,X
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        clc
        adc (rP)
        ; BB09 LDB <<-$0A,X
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
        ; BB0B JSR map_type_at ; 이 점의 맵 코드
        jsr far_s_map_type_at
        ; BB0E CMPA #$01 ; 1 또는 6 = 바닥
        cmp #$01
        ; BB10 BEQ loc_BB16
        beq loc_BB16
        ; BB12 CMPA #$06
        cmp #$06
        ; BB14 BNE loc_BB18
        bne loc_BB18
loc_BB16:
        ; BB16 COMA  ; 준비됨
        eor #$FF
        sec
        ; BB17 RTS
        rts
loc_BB18:
        ; BB18 INC <<5,X ; 바닥 없음: 4프레임 뒤 다시 시도
        ldy #5
        lda (rX),y
        inc a
        sta (rX),y
loc_BB1A:
        ; BB1A CLRA
        cla
        clc
        ; BB1B RTS
        rts

; 보병 U의 세 부분에 상태 바이트 A
foe_set_status_u:
        ; BBC3 STA <<-$10,U
        tax
        clc
        lda z:rU
        adc #<(-16)
        sta z:rP
        lda z:rU+1
        adc #>(-16)
        sta z:rP+1
        txa
        sta (rP)
        ; BBC5 STA <<8,U
        ldy #8
        sta (rU),y
        ; BBC7 STA <$20,U
        ldy #32
        sta (rU),y
loc_BBCA:
        ; BBCA RTS
        rts

; 오른쪽: 첫째 변형은 난이도 6이거나 $2D 시간 단위 뒤에만; 둘째 변형은 구간 1과 2에서는 안 나옴
spawn_h_right:
        ; BBCB LDA <stage_variant
        lda z:stage_variant
        ; BBCD BNE loc_BBE5 ; 둘째 변형
        bne loc_BBE5
        ; BBCF LDA <stage_time
        lda a:stage_time
        ; BBD1 CMPA #$2D ; $2D * 256 프레임, 약 3분
        cmp #$2D
        ; BBD3 BCC loc_BBDB
        bcs loc_BBDB
        ; BBD5 LDA <difficulty
        lda z:difficulty
        ; BBD7 CMPA #$04 ; 난이도 6만
        cmp #$04
        ; BBD9 BLS loc_BBCA
        bcc loc_BBCA
        beq loc_BBCA
loc_BBDB:
        ; BBDB LDA #$01 ; 쪽 1 = 오른쪽
        lda #$01
        ; BBDD STA <tmp59
        sta z:tmp59
        ; BBDF LDX #spawn_points_right
        ldx #<(spawn_points_right)
        stx z:rX
        ldx #>(spawn_points_right)
        stx z:rX+1
        ; BBE2 JMP spawn_h_side
        jmp spawn_h_side
loc_BBE5:
        ; BBE5 LDA stage6_section ; 스테이지의 구간(팔레트 변경 횟수)
        lda a:stage6_section
        ; BBE8 DECA
        dec a
        ; BBE9 CMPA #$01 ; 구간 1과 2: 이쪽에서는 아무도 안 나옴
        cmp #$01
        ; BBEB BLS loc_BBCA
        bcc loc_BBCA
        beq loc_BBCA
        ; BBED LDA boss_obj ; 큰 물체가 있는 동안은 안 함
        lda a:boss_obj
        ; BBF0 BEQ loc_BBDB
        beq loc_BBDB
        ; BBF2 RTS
        rts

; 스테이지 종류 3의 둘째 변형: 스테이지의 세 위치에서 큰 물체를 시작한다
big_obj_trigger:
        ; BBF3 LDA <stage_variant
        lda z:stage_variant
        ; BBF5 BEQ loc_BC2A
        beq loc_BC2A
        ; BBF7 LDA boss_obj ; 이미 하나 있음
        lda a:boss_obj
        ; BBFA BNE loc_BC2A
        bne loc_BC2A
        ; BBFC LDU #big_obj_list
        ldx #<(big_obj_list)
        stx z:rU
        ldx #>(big_obj_list)
        stx z:rU+1
        ; BBFF LDA big_obj_index ; 다음 항목
        lda a:big_obj_index
        ; BC02 LSLA  ; 항목당 4바이트
        asl a
        ; BC03 LSLA
        asl a
        ; BC04 LEAU A,U
        clx
        tay
        bpl L401_
        dex
L401_:
        clc
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        ; BC06 LDD <scroll_y_dist ; 스크롤 위치
        ldx z:scroll_y_dist+1
        stx z:rB
        lda z:scroll_y_dist
        ; BC08 SUBD ,U
        tax
        sec
        lda z:rB
        ldy #1
        sbc (rU),y
        sta z:rB
        txa
        dey
        sbc (rU),y
        ; BC0A ADDD #$0003
        tax
        clc
        lda z:rB
        adc #$03
        sta z:rB
        txa
        adc #$00
        ; BC0D CMPD #$0007 ; 3 픽셀 이내
        cmp #$00
        bne L402_
        ldx z:rB
        cpx #$07
L402_:
        ; BC11 BHI loc_BC2A
        beq L403_
        bcs loc_BC2A
L403_:
        ; BC13 INC big_obj_index ; 다음번에는 다음 항목
        inc a:big_obj_index
        ; BC16 LDA big_obj_index
        lda a:big_obj_index
        ; BC19 CMPA #$03 ; 셋째 다음은 다시 첫째
        cmp #$03
        ; BC1B BCS loc_BC20
        bcc loc_BC20
        ; BC1D CLR big_obj_index
        stz a:big_obj_index
loc_BC20:
        ; BC20 LDA <<2,U ; 그 유형
        ldy #2
        lda (rU),y
        ; BC22 STA boss_variant
        sta a:boss_variant
        ; BC25 LDA #$01 ; 상태 바이트 1; 나머지는 뱅크 6이 한다
        lda #$01
        ; BC27 STA boss_obj
        sta a:boss_obj
loc_BC2A:
        ; BC2A RTS
        rts

; 스테이지 종류 1: 화면이 스크롤되는 동안 맵에서 출현 지점을 찾는다
spawn_vertical:
        ; BC37 BSR spawn_v_find_points ; 새 출현 지점
        jsr spawn_v_find_points
        ; BC39 BSR spawn_v_move_points ; 출현 지점을 화면과 함께 옮긴다
        jsr spawn_v_move_points
        ; BC3B BSR spawn_from_list_v ; 목록의 보병
        jsr spawn_from_list_v
        ; BC3D JMP spawn_v_points ; 출현 지점의 보병
        jmp spawn_v_points

; 8픽셀 스크롤 뒤: 왼쪽이나 오른쪽 경계에 바닥이 있나? 있으면 출현 지점을 만든다
spawn_v_find_points:
        ; BC40 LDA spawn_row_new ; 새 줄이 들어왔을 때만
        lda a:spawn_row_new
        ; BC43 BEQ loc_BC86
        bne *+5
        jmp loc_BC86
        ; BC45 CLR spawn_row_new
        stz a:spawn_row_new
        ; BC48 LDD #$1332 ; 왼쪽 경계: x = $13, y = $32
        ldx #$32
        stx z:rB
        lda #$13
        ; BC4B JSR map_type_at
        jsr far_s_map_type_at
        ; BC4E CMPA #$01 ; 1 = 바닥
        cmp #$01
        ; BC50 BNE loc_BC5E
        bne loc_BC5E
        ; BC52 LDX #spawn_points ; 왼쪽 묶음
        ldx #<(spawn_points)
        stx z:rX
        ldx #>(spawn_points)
        stx z:rX+1
        ; BC55 LDA #$04
        lda #$04
        ; BC57 STA <tmp54
        sta z:tmp54
        ; BC59 LDD #$0A32 ; 새 지점의 위치
        ldx #$32
        stx z:rB
        lda #$0A
        ; BC5C BSR spawn_v_add_point
        jsr spawn_v_add_point
loc_BC5E:
        ; BC5E LDD #$EA32 ; 오른쪽 경계: x = $EA, y = $32
        ldx #$32
        stx z:rB
        lda #$EA
        ; BC61 JSR map_type_at
        jsr far_s_map_type_at
        ; BC64 CMPA #$01
        cmp #$01
        ; BC66 BNE loc_BC86
        bne loc_BC86
        ; BC68 LDX #spawn_points_right ; 오른쪽 묶음
        ldx #<(spawn_points_right)
        stx z:rX
        ldx #>(spawn_points_right)
        stx z:rX+1
        ; BC6B LDA #$04
        lda #$04
        ; BC6D STA <tmp54
        sta z:tmp54
        ; BC6F LDD #$F412 ; 버그: y = $12. 양쪽 모두 y = $32 를 검사하는데 왼쪽은 $32 다. 지점 아래에 바닥이 없어 스테이지 3에서는 이쪽에서 보병이 거의 나오지 않는다(42-91 대 0-9)
        ldx #$12
        stx z:rB
        lda #$F4

; 입력: X = 묶음의 첫 출현 지점, A = x, B = y, tmp54 = 시도할 기록 수
spawn_v_add_point:
        ; BC72 TST <<-$10,X ; 비었나?
        tax
        clc
        lda z:rX
        adc #<(-16)
        sta z:rP
        lda z:rX+1
        adc #>(-16)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sax
        ; BC74 BNE loc_BC7F
        bne loc_BC7F
        ; BC76 STA <<-$0C,X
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
        ; BC78 STB <<-$0A,X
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
        ; BC7A LDA #$01 ; 이제 사용 중
        lda #$01
        ; BC7C STA <<-$10,X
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
        ; BC7E RTS
        rts
loc_BC7F:
        ; BC7F LEAX <$18,X ; 다음 기록
        tay
        clc
        lda z:rX
        adc #24
        sta z:rX
        bcc L404_
        inc z:rX+1
L404_:
        tya
        ; BC82 DEC <tmp54
        dec z:tmp54
        ; BC84 BNE spawn_v_add_point
        bne spawn_v_add_point
loc_BC86:
        ; BC86 RTS
        rts

; 출현 지점 12 개를 스크롤하고, 화면 아래로 벗어난 것을 비운다
spawn_v_move_points:
        ; BC87 LDX #spawn_points
        ldx #<(spawn_points)
        stx z:rX
        ldx #>(spawn_points)
        stx z:rX+1
        ; BC8A LDA #$0C ; 기록 12개
        lda #$0C
        ; BC8C STA <tmp54
        sta z:tmp54
loc_BC8E:
        ; BC8E LDB <<-$10,X ; 사용 중인가?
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
        sta z:rB
        ; BC90 BEQ loc_BC9D
        beq loc_BC9D
        ; BC92 JSR obj_follow_scroll ; 스크롤을 따라간다
        jsr obj_follow_scroll
        ; BC95 LDA <<-$0A,X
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
        ; BC97 CMPA #$E6 ; 아래쪽 끝
        cmp #$E6
        ; BC99 BCS loc_BC9D
        bcc loc_BC9D
        ; BC9B CLR <<-$10,X
        tax
        clc
        lda z:rX
        adc #<(-16)
        sta z:rP
        lda z:rX+1
        adc #>(-16)
        sta z:rP+1
        txa
        cla
        sta (rP)
loc_BC9D:
        ; BC9D LEAX <$18,X ; 다음 지점
        tay
        clc
        lda z:rX
        adc #24
        sta z:rX
        bcc L405_
        inc z:rX+1
L405_:
        tya
        ; BCA0 DEC <tmp54
        dec z:tmp54
        ; BCA2 BNE loc_BC8E
        bne loc_BC8E
loc_BCA4:
        ; BCA4 RTS
        rts

; 세로 스테이지: spawn_from_list_h 와 같지만 목록의 위치가 스크롤 높이이고 바이트 1이 x다
spawn_from_list_v:
        ; BCA5 LDX #soldiers
        ldx #<(soldiers)
        stx z:rX
        ldx #>(soldiers)
        stx z:rX+1
        ; BCA8 LDB #$05 ; 앞의 보병 기록 5개만
        ldx #$05
        stx z:rB
        ; BCAA LDU spawn_list_ptr
        ldx a:spawn_list_ptr+1
        stx z:rU
        ldx a:spawn_list_ptr
        stx z:rU+1
        ; BCAD STB <tmp54
        ldx z:rB
        stx z:tmp54
        ; BCAF LDD <scroll_x_dist ; 화면의 위치
        ldx z:scroll_x_dist+1
        stx z:rB
        lda z:scroll_x_dist
        ; BCB1 STD <tmp55
        sta z:tmp55
        ldx z:rB
        stx z:tmp55+1
        ; BCB3 LDA spawn_list_page ; 항목의 위치
        lda a:spawn_list_page
        ; BCB6 LDB ,U
        tax
        lda (rU)
        sta z:rB
        sax
        ; BCB8 ANDB #$F8
        tax
        lda z:rB
        and #$F8
        sta z:rB
        sax
        ; BCBA STD spawn_entry_pos
        sta a:spawn_entry_pos
        ldx z:rB
        stx a:spawn_entry_pos+1
        ; BCBD CMPD <scroll_x_dist ; 도달했나?
        cmp z:scroll_x_dist
        bne L406_
        ldx z:rB
        cpx z:scroll_x_dist+1
L406_:
        ; BCC0 BHI loc_BCA4
        beq L407_
        bcs loc_BCA4
L407_:
loc_BCC2:
        ; BCC2 LDB ,U ; 빈 페이지
        lda (rU)
        sta z:rB
        ; BCC4 BEQ loc_BD18
        bne *+5
        jmp loc_BD18
        ; BCC6 LDB <<2,U ; 항목에 필요한 난이도
        ldy #2
        lda (rU),y
        sta z:rB
        ; BCC8 ANDB #$03
        lda z:rB
        and #$03
        sta z:rB
        ; BCCA LSLB
        asl z:rB
        ; BCCB CMPB <difficulty
        ldx z:rB
        cpx z:difficulty
        ; BCCD BHI loc_BD18 ; 이 설정에는 너무 어려움
        beq L408_
        bcc *+5
        jmp loc_BD18
L408_:
        ; BCCF LDB <<-$10,X ; 이 기록이 비었나?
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
        sta z:rB
        ; BCD1 BNE loc_BD30
        beq *+5
        jmp loc_BD30
        ; BCD3 JSR foe_choose_target ; 표적 플레이어를 고른다
        jsr far_s_foe_choose_target
        ; BCD6 LDD <tmp55
        ldx z:tmp55+1
        stx z:rB
        lda z:tmp55
        ; BCD8 SUBD spawn_entry_pos ; 얼마나 늦었는지
        tax
        sec
        lda z:rB
        sbc a:spawn_entry_pos+1
        sta z:rB
        txa
        sbc a:spawn_entry_pos
        ; BCDB SUBB #$18 ; 화면보다 24 픽셀 위
        lda z:rB
        sec
        sbc #$18
        sta z:rB
        ; BCDD STB <<-$0A,X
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
        ; BCDF LDA #$01 ; 아직 위쪽: y 비트 8을 켠다
        lda #$01
        ; BCE1 CMPB #$D0
        ldx z:rB
        cpx #$D0
        ; BCE3 BHI loc_BCE6
        beq L409_
        bcs loc_BCE6
L409_:
        ; BCE5 CLRA  ; 화면 안
        cla
loc_BCE6:
        ; BCE6 STA <<3,X ; 세 부분에
        ldy #3
        sta (rX),y
        ; BCE8 STA <$1B,X
        ldy #27
        sta (rX),y
        ; BCEB STA <$33,X
        ldy #51
        sta (rX),y
        ; BCEE LDD #$0100 ; 내구력 1, 상태 바이트 1: 아직 보이지 않음
        stz z:rB
        lda #$01
        ; BCF1 STA <$2E,X
        ldy #46
        sta (rX),y
        ; BCF4 JSR foe_set_status
        jsr foe_set_status
        ; BCF7 STB <<-$0E,X ; 상태와 하위 상태 0
        tax
        clc
        lda z:rX
        adc #<(-14)
        sta z:rP
        lda z:rX+1
        adc #>(-14)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; BCF9 STB <<-$0D,X
        tax
        clc
        lda z:rX
        adc #<(-13)
        sta z:rP
        lda z:rX+1
        adc #>(-13)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; BCFB LDB #$80 ; 방향 오른쪽
        ldx #$80
        stx z:rB
        ; BCFD STB <<-3,X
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
        ; BCFF LDD <<1,U ; A = x, B = 종류와 난이도
        ldy #2
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; BD01 ANDA #$F8
        and #$F8
        ; BD03 STA <<-$0C,X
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
        ; BD05 LSRB
        lsr z:rB
        ; BD06 LSRB
        lsr z:rB
        ; BD07 STB <<-$0F,X ; b2-7 = 종류
        tax
        clc
        lda z:rX
        adc #<(-15)
        sta z:rP
        lda z:rX+1
        adc #>(-15)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; BD09 LDA ,U
        lda (rU)
        ; BD0B LSRA  ; b0: 다른 유형
        lsr a
        ; BD0C BCC loc_BD18
        bcc loc_BD18
        ; BD0E LDA <<-$0A,X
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
        ; BD10 SUBA #$08 ; 8 픽셀 더 높음
        sec
        sbc #$08
        ; BD12 STA <<-$0A,X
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
        ; BD14 LDA #$04 ; 방향 왼쪽
        lda #$04
        ; BD16 STA <<-3,X
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        sta (rP)
loc_BD18:
        ; BD18 LEAU <<3,U ; 다음 항목
        tay
        clc
        lda z:rU
        adc #3
        sta z:rU
        bcc L410_
        inc z:rU+1
L410_:
        tya
        ; BD1A LDA ,U
        lda (rU)
        ; BD1C BEQ loc_BD27 ; 페이지 끝
        beq loc_BD27
        ; BD1E CMPA <<-3,U ; 같은 위치: 이 프레임에 보병 하나 더
        tax
        clc
        lda z:rU
        adc #<(-3)
        sta z:rP
        lda z:rU+1
        adc #>(-3)
        sta z:rP+1
        txa
        cmp (rP)
        ; BD20 BNE loc_BD2C
        bne loc_BD2C
        ; BD22 STU spawn_list_ptr
        ldx z:rU
        stx a:spawn_list_ptr+1
        ldx z:rU+1
        stx a:spawn_list_ptr
        ; BD25 BRA loc_BD30
        bra loc_BD30
loc_BD27:
        ; BD27 INC spawn_list_page ; 다음 페이지
        inc a:spawn_list_page
        ; BD2A LEAU <<1,U
        inc z:rU
        bne L411_
        inc z:rU+1
L411_:
loc_BD2C:
        ; BD2C STU spawn_list_ptr
        ldx z:rU
        stx a:spawn_list_ptr+1
        ldx z:rU+1
        stx a:spawn_list_ptr
        ; BD2F RTS
        rts
loc_BD30:
        ; BD30 LEAX <$48,X ; 다음 기록
        tay
        clc
        lda z:rX
        adc #72
        sta z:rX
        bcc L412_
        inc z:rX+1
L412_:
        tya
        ; BD33 DEC <tmp54
        dec z:tmp54
        ; BD35 BNE loc_BCC2
        beq *+5
        jmp loc_BCC2
        ; BD37 BRA loc_BD18 ; 남은 기록 없음: 이 항목은 잃는다
        bra loc_BD18
spawn_v_points:
        ; BD39 LDA spawning_off ; 출현이 꺼짐
        lda a:spawning_off
        ; BD3C BNE loc_BD6C
        bne loc_BD6C
        ; BD3E BSR spawn_v_left ; 왼쪽, 다음에 오른쪽
        jsr spawn_v_left
        ; BD40 JMP spawn_v_right
        bra spawn_v_right
spawn_v_left:
        ; BD43 CLR <tmp59 ; 쪽 0 = 왼쪽
        stz z:tmp59
        ; BD45 LDX #spawn_points
        ldx #<(spawn_points)
        stx z:rX
        ldx #>(spawn_points)
        stx z:rX+1
spawn_v_side:
        ; BD48 LDA #$05 ; 출현 지점 5개(여섯째는 여기서 쓰이지 않는다)
        lda #$05
        ; BD4A STA <tmp55
        sta z:tmp55
loc_BD4C:
        ; BD4C LDA <<-$10,X ; 사용 중인가?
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
        ; BD4E BEQ loc_BD65
        beq loc_BD65
        ; BD50 JSR spawn_point_ready ; 때가 됐고 거기 바닥이 있나?
        jsr spawn_point_ready
        ; BD53 BCC loc_BD65
        bcc loc_BD65
        ; BD55 PSHS U
        ; BD57 BSR spawn_v_set_timer ; 다음 간격
        jsr far_s_spawn_v_set_timer
        ; BD59 PULS U
        ; BD5B BSR spawn_v_get_x ; B는 아래에서 덮어쓴다
        jsr far_s_spawn_v_get_x
        ; BD5D JSR foe_new ; 보병을 만든다
        jsr far_s_foe_new
        ; BD60 BCC loc_BD65
        bcc loc_BD65
        ; BD62 CLRB  ; 항상 종류 0
        stz z:rB
        ; BD63 STB <<-$0F,U
        tax
        clc
        lda z:rU
        adc #<(-15)
        sta z:rP
        lda z:rU+1
        adc #>(-15)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
loc_BD65:
        ; BD65 LEAX <$18,X ; 다음 지점
        tay
        clc
        lda z:rX
        adc #24
        sta z:rX
        bcc L413_
        inc z:rX+1
L413_:
        tya
        ; BD68 DEC <tmp55
        dec z:tmp55
        ; BD6A BNE loc_BD4C
        bne loc_BD4C
loc_BD6C:
        ; BD6C RTS
        rts
spawn_v_right:
        ; BDA2 LDA #$01 ; 쪽 1 = 오른쪽
        lda #$01
        ; BDA4 STA <tmp59
        sta z:tmp59
        ; BDA6 LDX #spawn_points_right ; 오른쪽 묶음
        ldx #<(spawn_points_right)
        stx z:rX
        ldx #>(spawn_points_right)
        stx z:rX+1
        ; BDA9 JMP spawn_v_side
        bra spawn_v_side
