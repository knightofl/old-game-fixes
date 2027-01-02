; CODE1: 아케이드 코드 BE90 - C273 를 옮긴 것(원본: src/main/stage_flow.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 플레이의 매 프레임: 시간에 따라 diff_level 을 올리고(최대 15), 하한은 절반 속도로 올리며, 플레이어를 잃으면 내린다.
; two_players 와 weapon_bits 도 설정한다.
difficulty_update:
        ; BE90 CLR two_players
        stz a:two_players
        ; BE93 LDA <players_active
        lda a:players_active
        ; BE95 ANDA #$03 ; 두 플레이어 비트
        and #$03
        ; BE97 CMPA #$03
        cmp #$03
        ; BE99 BNE loc_BE9E
        bne loc_BE9E
        ; BE9B INC two_players ; 플레이어 두 명
        inc a:two_players
loc_BE9E:
        ; BE9E CLRB
        stz z:rB
        ; BE9F LDA p1_obj ; 상태 바이트 b7: 플레이어 1이 살아서 플레이 중
        lda a:p1_obj
        ; BEA2 BPL loc_BEA7
        bpl loc_BEA7
        ; BEA4 ORB p1_weapon ; 플레이어 1의 무기(기록 +5)
        lda z:rB
        ora a:p1_weapon
        sta z:rB
loc_BEA7:
        ; BEA7 LDA p2_obj ; 플레이어 2도 같음
        lda a:p2_obj
        ; BEAA BPL loc_BEAF
        bpl loc_BEAF
        ; BEAC ORB p2_weapon
        lda z:rB
        ora a:p2_weapon
        sta z:rB
loc_BEAF:
        ; BEAF ANDB #$FE ; 무기 번호만, b0 은 다른 용도
        lda z:rB
        and #$FE
        sta z:rB
        ; BEB1 STB weapon_bits
        ldx z:rB
        stx a:weapon_bits
        ; BEB4 LDX diff_timer ; 다음 상승까지의 시간
        ldx a:diff_timer+1
        stx z:rX
        ldx a:diff_timer
        stx z:rX+1
        ; BEB7 LEAX <<-1,X
        ldx z:rX
        bne L414_
        dec z:rX+1
L414_:
        dec z:rX
        tay
        lda z:rX
        ora z:rX+1
        say
        ; BEB9 BNE loc_BECE
        bne loc_BECE
        ; BEBB LDA diff_level
        lda a:diff_level
        ; BEBE CMPA #$0F ; 이미 최대
        cmp #$0F
        ; BEC0 BEQ loc_BEC5
        beq loc_BEC5
        ; BEC2 INC diff_level ; 한 단계 어렵게
        inc a:diff_level
loc_BEC5:
        ; BEC5 LDU #diff_step_times ; DIP 설정의 간격을 다시 읽는다
        ldx #<(diff_step_times)
        stx z:rU
        ldx #>(diff_step_times)
        stx z:rU+1
        ; BEC8 LDA dip_difficulty
        lda a:dip_difficulty
        ; BECB LSLA
        asl a
        ; BECC LDX A,U
        tay
        lda (rU),y
        sta z:rX+1
        iny
        lda (rU),y
        sta z:rX
loc_BECE:
        ; BECE STX diff_timer
        ldx z:rX
        stx a:diff_timer+1
        ldx z:rX+1
        stx a:diff_timer
        ; BED1 LDX diff_floor_timer ; 하한에는 더 긴 자체 타이머가 있다
        ldx a:diff_floor_timer+1
        stx z:rX
        ldx a:diff_floor_timer
        stx z:rX+1
        ; BED4 LEAX <<-1,X
        ldx z:rX
        bne L415_
        dec z:rX+1
L415_:
        dec z:rX
        tay
        lda z:rX
        ora z:rX+1
        say
        ; BED6 BNE loc_BEEB
        bne loc_BEEB
        ; BED8 LDA diff_floor
        lda a:diff_floor
        ; BEDB CMPA #$0F ; 최대 15
        cmp #$0F
        ; BEDD BEQ loc_BEE2
        beq loc_BEE2
        ; BEDF INC diff_floor
        inc a:diff_floor
loc_BEE2:
        ; BEE2 LDU #diff_floor_times ; 다시 읽기
        ldx #<(diff_floor_times)
        stx z:rU
        ldx #>(diff_floor_times)
        stx z:rU+1
        ; BEE5 LDA dip_difficulty
        lda a:dip_difficulty
        ; BEE8 LSLA
        asl a
        ; BEE9 LDX A,U
        tay
        lda (rU),y
        sta z:rX+1
        iny
        lda (rU),y
        sta z:rX
loc_BEEB:
        ; BEEB STX diff_floor_timer
        ldx z:rX
        stx a:diff_floor_timer+1
        ldx z:rX+1
        stx a:diff_floor_timer
        ; BEEE LDA player_died ; 이 프레임에 목숨을 잃은 플레이어가 있나?
        lda a:player_died
        ; BEF1 BEQ loc_BF0F
        beq loc_BF0F
        ; BEF3 LDA diff_level
        lda a:diff_level
        ; BEF6 LDB two_players ; 2인: 1단계 내림, 1인: 2단계
        ldx a:two_players
        stx z:rB
        ; BEF9 BNE loc_BEFF
        bne loc_BEFF
        ; BEFB SUBA #$02
        sec
        sbc #$02
        ; BEFD BRA loc_BF01
        bra loc_BF01
loc_BEFF:
        ; BEFF SUBA #$01
        sec
        sbc #$01
loc_BF01:
        ; BF01 BCC loc_BF04 ; 빌림: 0 미만
        bcs loc_BF04
        ; BF03 CLRA  ; 가장 쉬운 설정에서 게임 초반에 목숨을 잃을 때만
        cla
loc_BF04:
        ; BF04 CMPA diff_floor ; 하한보다 낮지 않게
        cmp a:diff_floor
        ; BF07 BCC loc_BF0C
        bcs loc_BF0C
        ; BF09 LDA diff_floor
        lda a:diff_floor
loc_BF0C:
        ; BF0C STA diff_level ; 새 단계값
        sta a:diff_level
loc_BF0F:
        ; BF0F RTS
        rts

; 스테이지 플레이 한 프레임: 스크롤과 맵, 난이도, 적 배치와 모든 적(CD01).
stage_frame:
        ; BFCD BSR stage_scroll ; 스크롤한 뒤 새로 보이게 된 줄을 그린다
        jsr stage_scroll
        ; BFCF JSR difficulty_update ; 난이도의 타이머
        jsr difficulty_update
        ; BFD2 JMP enemy_update ; 스테이지의 적
        jmp enemy_update

; 스크롤 값을 원하는 값 -> 다음 값 -> 칩 레지스터 순서로 한 단계씩 옮겨, 맵이 보이기 한 프레임 전에 그려지게 하고,
; 움직인 양을 거리에 더한다. 스테이지 종류별 처리기로 이어진다.
stage_scroll:
        ; BFD5 JSR color_events ; 정해진 거리에서 팔레트와 음악 변경
        jsr color_events
        ; BFD8 JSR color_anim_step ; 팔레트 애니메이션
        jsr color_anim_step
        ; BFDB CLR <scroll_dx ; 다른 것이 발견되지 않는 한 움직임 없음
        stz z:scroll_dx
        ; BFDD CLR <scroll_dy
        stz z:scroll_dy
        ; BFDF CLR bg_scroll_dx
        stz a:bg_scroll_dx
        ; BFE2 CLR bg_scroll_dy
        stz a:bg_scroll_dy
        ; BFE5 LDA <scroll_done ; 스테이지 끝에 도달: 스크롤은 멈추고 처리기만 실행
        lda z:scroll_done
        ; BFE7 BNE stage_type_run
        beq *+5
        jmp stage_type_run
        ; BFE9 LDA <k1_scroll_x ; x: 지금까지 표시된 값
        lda z:k1_scroll_x
        ; BFEB STA <scroll_x_prev
        sta z:scroll_x_prev
        ; BFED LDA <scroll_x_next ; 지난 프레임에 그린 것을 이제 보인다
        lda z:scroll_x_next
        ; BFEF STA <k1_scroll_x
        sta z:k1_scroll_x
        ; BFF1 LDA <k1_scroll_y ; y도 같음
        lda z:k1_scroll_y
        ; BFF3 STA <scroll_y_prev
        sta z:scroll_y_prev
        ; BFF5 LDA <scroll_y_next ; 지난 프레임에 그린 y
        lda z:scroll_y_next
        ; BFF7 STA <k1_scroll_y
        sta z:k1_scroll_y
        ; BFF9 LDA <scroll_x_want ; 원하는 위치의 정수 픽셀
        lda z:scroll_x_want
        ; BFFB STA <scroll_x_next
        sta z:scroll_x_next
        ; BFFD LDA <scroll_y_want
        lda z:scroll_y_want
        ; BFFF STA <scroll_y_next
        sta z:scroll_y_next
        ; C001 LDB <scroll_x_next ; 이번 프레임의 움직임 = 새 값 - 표시된 값
        ldx z:scroll_x_next
        stx z:rB
        ; C003 SUBB <k1_scroll_x
        lda z:rB
        sec
        sbc z:k1_scroll_x
        sta z:rB
        ; C005 STB <scroll_dx ; 부호 있는 x 움직임
        ldx z:rB
        stx z:scroll_dx
        ; C007 BPL loc_C00A ; 거리는 어느 방향이든 늘어난다
        bpl loc_C00A
        ; C009 NEGB
        lda z:rB
        eor #$FF
        inc a
        sta z:rB
loc_C00A:
        ; C00A SEX  ; 여기서 B는 0-127 이므로 A = 0과 같다
        cla
        ldx z:rB
        bpl L416_
        lda #$FF
L416_:
        ; C00B ADDD <scroll_x_dist ; 거리는 모든 움직임을 센다
        tax
        clc
        lda z:rB
        adc z:scroll_x_dist+1
        sta z:rB
        txa
        adc z:scroll_x_dist
        ; C00D STD <scroll_x_dist
        sta z:scroll_x_dist
        ldx z:rB
        stx z:scroll_x_dist+1
        ; C00F LDB <scroll_y_next ; y도 같음
        ldx z:scroll_y_next
        stx z:rB
        ; C011 SUBB <k1_scroll_y
        lda z:rB
        sec
        sbc z:k1_scroll_y
        sta z:rB
        ; C013 STB <scroll_dy
        ldx z:rB
        stx z:scroll_dy
        ; C015 BPL loc_C018 ; 이미 양수
        bpl loc_C018
        ; C017 NEGB
        lda z:rB
        eor #$FF
        inc a
        sta z:rB
loc_C018:
        ; C018 SEX
        cla
        ldx z:rB
        bpl L417_
        lda #$FF
L417_:
        ; C019 ADDD <scroll_y_dist
        tax
        clc
        lda z:rB
        adc z:scroll_y_dist+1
        sta z:rB
        txa
        adc z:scroll_y_dist
        ; C01B STD <scroll_y_dist
        sta z:scroll_y_dist
        ldx z:rB
        stx z:scroll_y_dist+1
        ; C01D LDA bg_scroll_x_next ; 맵 B도 같은 순서(둘째 칩)
        lda a:bg_scroll_x_next
        ; C020 STA k2_scroll_x
        sta a:k2_scroll_x
        ; C023 LDA bg_scroll_y_next
        lda a:bg_scroll_y_next
        ; C026 STA k2_scroll_y
        sta a:k2_scroll_y
        ; C029 LDA bg_scroll_x_want ; 맵 B가 원하는 정수 픽셀
        lda a:bg_scroll_x_want
        ; C02C STA bg_scroll_x_next
        sta a:bg_scroll_x_next
        ; C02F LDA bg_scroll_y_want
        lda a:bg_scroll_y_want
        ; C032 STA bg_scroll_y_next
        sta a:bg_scroll_y_next
        ; C035 LDB bg_scroll_x_next ; 맵 B의 x 움직임
        ldx a:bg_scroll_x_next
        stx z:rB
        ; C038 SUBB k2_scroll_x
        lda z:rB
        sec
        sbc a:k2_scroll_x
        sta z:rB
        ; C03B STB bg_scroll_dx
        ldx z:rB
        stx a:bg_scroll_dx
        ; C03E BPL loc_C041
        bpl loc_C041
        ; C040 NEGB
        lda z:rB
        eor #$FF
        inc a
        sta z:rB
loc_C041:
        ; C041 SEX
        cla
        ldx z:rB
        bpl L418_
        lda #$FF
L418_:
        ; C042 ADDD bg_scroll_x_dist ; 맵 B의 x 거리
        tax
        clc
        lda z:rB
        adc a:bg_scroll_x_dist+1
        sta z:rB
        txa
        adc a:bg_scroll_x_dist
        ; C045 STD bg_scroll_x_dist
        sta a:bg_scroll_x_dist
        ldx z:rB
        stx a:bg_scroll_x_dist+1
        ; C048 LDB bg_scroll_y_next ; y로도 따라간다
        ldx a:bg_scroll_y_next
        stx z:rB
        ; C04B SUBB k2_scroll_y
        lda z:rB
        sec
        sbc a:k2_scroll_y
        sta z:rB
        ; C04E STB bg_scroll_dy
        ldx z:rB
        stx a:bg_scroll_dy
        ; C051 BPL loc_C054
        bpl loc_C054
        ; C053 NEGB
        lda z:rB
        eor #$FF
        inc a
        sta z:rB
loc_C054:
        ; C054 SEX
        cla
        ldx z:rB
        bpl L419_
        lda #$FF
L419_:
        ; C055 ADDD bg_scroll_y_dist ; 맵 B의 y 거리
        tax
        clc
        lda z:rB
        adc a:bg_scroll_y_dist+1
        sta z:rB
        txa
        adc a:bg_scroll_y_dist
        ; C058 STD bg_scroll_y_dist
        sta a:bg_scroll_y_dist
        ldx z:rB
        stx a:bg_scroll_y_dist+1

; 스테이지 종류별 처리기를 부른다. 입력: 없음. 처리기는 B = stage_step 을 받으며 플래그는 아직 설정되지 않았다.
stage_type_run:
        ; C05B LDB <stage_step
        ldx z:stage_step
        stx z:rB
        ; C05D LDA <stage_type
        lda z:stage_type
        ; C05F LSLA  ; 워드 인덱스
        asl a
        ; C060 LDU #stage_run_table
        ldx #<(stage_run_table)
        stx z:rU
        ldx #>(stage_run_table)
        stx z:rU+1
        ; C063 JMP [A,U] ; 표 F2B4: 정지, x, x, y, y, 미로
        tax
        jmp (T_C063,x)

; 스테이지 종류 0(스테이지 2와 5): 스크롤 없는 한 화면.
stage_run_still:
        ; C065 TSTB
        ldx z:rB
        ; C066 BNE loc_C076 ; 단계 1: 진행 중
        bne loc_C076
        ; C068 JSR stage_color_anim ; 스테이지의 팔레트 애니메이션
        jsr stage_color_anim
        ; C06B INC <stage_step
        inc z:stage_step
        ; C06D INC still_stage_new ; CD42 쪽에 적을 배치하라고 알린다
        inc a:still_stage_new
        ; C070 JSR still_draw_map_b ; 맵 B를 칩 1로
        jsr still_draw_map_b
        ; C073 JMP still_draw_map_a ; 맵 A를 블록 종류와 함께 칩 2로
        jmp far_s_still_draw_map_a
loc_C076:
        ; C076 LDA <stage_clear ; 적이나 플레이어 코드가 설정
        lda z:stage_clear
        ; C078 BNE loc_C07B
        bne loc_C07B
        ; C07A RTS
        rts
loc_C07B:
        ; C07B LDA #$05 ; 단계 5: 다음 스테이지
        lda #$05
        ; C07D STA <game_step
        sta a:game_step
        ; C07F CLR <sub_step ; 첫 하위 단계
        stz a:sub_step
        ; C081 RTS
        rts

; 스테이지 종류 1(스테이지 3, x 스크롤 감소)과 2(스테이지 7, x 스크롤 증가).
stage_run_scroll_x:
        ; C082 TSTB
        ldx z:rB
        ; C083 BNE loc_C098 ; 단계 0: 초기화
        bne loc_C098
        ; C085 JSR stage_color_anim
        jsr stage_color_anim
        ; C088 LDU #stage_lengths ; 스테이지마다 4바이트: 쓰이지 않는 워드, 길이
        ldx #<(stage_lengths)
        stx z:rU
        ldx #>(stage_lengths)
        stx z:rU+1
        ; C08B LDB <stage
        ldx z:stage
        stx z:rB
        ; C08D LSLB
        asl z:rB
        ; C08E LSLB
        asl z:rB
        ; C08F LEAU B,U
        lda z:rB
        clx
        tay
        bpl L420_
        dex
L420_:
        clc
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        ; C091 LDD <<2,U ; 스테이지가 끝나는 거리
        ldy #3
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; C093 STD <stage_length
        sta z:stage_length
        ldx z:rB
        stx z:stage_length+1
        ; C095 INC <stage_step ; 단계 1: 스크롤 중
        inc z:stage_step
        ; C097 RTS
        rts
loc_C098:
        ; C098 DECB  ; 단계 2: 끝에 도달
        dec z:rB
        ; C099 BNE stage_wait_clear
        beq *+5
        jmp stage_wait_clear
        ; C09B LDD <scroll_x_dist
        ldx z:scroll_x_dist+1
        stx z:rB
        lda z:scroll_x_dist
        ; C09D CMPD <stage_length
        cmp z:stage_length
        bne L421_
        ldx z:rB
        cpx z:stage_length+1
L421_:
        ; C0A0 BCC stage_scroll_end ; 맵의 끝
        bcc *+5
        jmp stage_scroll_end
        ; C0A2 LDA <scroll_dx ; 움직임 없음, 새로 그릴 것 없음
        lda z:scroll_dx
        ; C0A4 BEQ loc_C0C4
        beq loc_C0C4
        ; C0A6 STA <script_event ; 부호가 방향을 나타낸다
        sta z:script_event
        ; C0A8 LDD <map_next_col ; 다음 열의 거리
        ldx z:map_next_col+1
        stx z:rB
        lda z:map_next_col
        ; C0AA CMPD <scroll_x_dist
        cmp z:scroll_x_dist
        bne L422_
        ldx z:rB
        cpx z:scroll_x_dist+1
L422_:
        ; C0AD BHI loc_C0C4 ; 아직 도달하지 않음
        beq L423_
        bcs loc_C0C4
L423_:
        ; C0AF ADDD #$0008 ; 열의 폭은 8픽셀
        tax
        clc
        lda z:rB
        adc #$08
        sta z:rB
        txa
        adc #$00
        ; C0B2 STD <map_next_col
        sta z:map_next_col
        ldx z:rB
        stx z:map_next_col+1
        ; C0B4 LDD <scroll_x_dist ; D = 맵 위치
        ldx z:scroll_x_dist+1
        stx z:rB
        lda z:scroll_x_dist
        ; C0B6 JSR map_a_find_strip ; 띠를 찾는다
        jsr far_s_map_a_find_strip
        ; C0B9 JSR map_a_dest_col ; 타일 RAM의 열을 찾는다
        jsr far_s_map_a_dest_col
        ; C0BC JSR map_draw_col_chip1 ; 그린다
        jsr far_s_map_draw_col_chip1
        ; C0BF LDA #$01 ; BC40 의 검사용
        lda #$01
        ; C0C1 STA spawn_row_new
        sta a:spawn_row_new
loc_C0C4:
        ; C0C4 LDA bg_scroll_dx ; 이제 둘째 칩의 맵 B
        lda a:bg_scroll_dx
        ; C0C7 BEQ loc_C101
        beq loc_C101
        ; C0C9 STA <script_event
        sta z:script_event
        ; C0CB LDD bg_next_col ; 차례가 된 맵 B의 열
        ldx a:bg_next_col+1
        stx z:rB
        lda a:bg_next_col
        ; C0CE CMPD bg_scroll_x_dist
        cmp a:bg_scroll_x_dist
        bne L424_
        ldx z:rB
        cpx a:bg_scroll_x_dist+1
L424_:
        ; C0D2 BHI loc_C101 ; 차례 아님
        beq L425_
        bcs loc_C101
L425_:
        ; C0D4 ADDD #$0008
        tax
        clc
        lda z:rB
        adc #$08
        sta z:rB
        txa
        adc #$00
        ; C0D7 TST <bg_repeats ; 이 맵은 반복되는가?
        ldx z:bg_repeats
        ; C0D9 BEQ loc_C0F2
        beq loc_C0F2
        ; C0DB CMPD #$0308 ; 32 픽셀짜리 띠 24 개 = $300
        cmp #$03
        bne L426_
        ldx z:rB
        cpx #$08
L426_:
        ; C0DF BCS loc_C0F2
        bcc loc_C0F2
        ; C0E1 SUBD #$0300 ; 맵 B의 처음으로
        tax
        sec
        lda z:rB
        sbc #$00
        sta z:rB
        txa
        sbc #$03
        ; C0E4 STD bg_next_col ; 띠 24 개만큼 뒤로
        sta a:bg_next_col
        ldx z:rB
        stx a:bg_next_col+1
        ; C0E7 LDD bg_scroll_x_dist
        ldx a:bg_scroll_x_dist+1
        stx z:rB
        lda a:bg_scroll_x_dist
        ; C0EA SUBD #$0300 ; 다음 열과 거리를 함께
        tax
        sec
        lda z:rB
        sbc #$00
        sta z:rB
        txa
        sbc #$03
        ; C0ED STD bg_scroll_x_dist
        sta a:bg_scroll_x_dist
        ldx z:rB
        stx a:bg_scroll_x_dist+1
        ; C0F0 BRA loc_C0F8
        bra loc_C0F8
loc_C0F2:
        ; C0F2 STD bg_next_col
        sta a:bg_next_col
        ldx z:rB
        stx a:bg_next_col+1
        ; C0F5 LDD bg_scroll_x_dist
        ldx a:bg_scroll_x_dist+1
        stx z:rB
        lda a:bg_scroll_x_dist
loc_C0F8:
        ; C0F8 JSR map_b_find_strip ; 맵 B의 띠, 뱅크 9
        ; C0FB JSR map_b_dest_col ; 칩 2 타일 RAM의 열
        ; C0FE JSR map_draw_col_chip2 ; 이 층에는 블록 종류가 없다
loc_C101:
        ; C101 RTS
        rts

; 스크롤 구간의 끝: 자동 스크롤을 멈추고 위치를 고정, 단계 2.
stage_scroll_end:
        ; C102 CLR <auto_scroll
        stz z:auto_scroll
        ; C104 INC <scroll_done ; 이제부터 stage_scroll 은 아무것도 하지 않는다
        inc z:scroll_done
        ; C106 INC <stage_step
        inc z:stage_step

; 단계 2: 스테이지가 끝나기를 기다린다.
stage_wait_clear:
        ; C108 LDA <stage_clear
        lda z:stage_clear
        ; C10A BNE loc_C10D
        bne loc_C10D
        ; C10C RTS
        rts
loc_C10D:
        ; C10D LDA #$05 ; 단계 5: 다음 스테이지
        lda #$05
        ; C10F STA <game_step
        sta a:game_step
        ; C111 CLR <sub_step
        stz a:sub_step
        ; C113 RTS
        rts

; 스테이지 종류 3(스테이지 0과 6, y 스크롤 감소)과 4(스테이지 표에서 쓰이지 않음, y 스크롤 증가).
stage_run_scroll_y:
        ; C11C TSTB
        ldx z:rB
        ; C11D BNE loc_C132 ; 단계 0: 초기화
        bne loc_C132
        ; C11F JSR stage_color_anim
        jsr stage_color_anim
        ; C122 LDU #stage_lengths ; 표 F240, 둘째 워드 = 길이
        ldx #<(stage_lengths)
        stx z:rU
        ldx #>(stage_lengths)
        stx z:rU+1
        ; C125 LDB <stage
        ldx z:stage
        stx z:rB
        ; C127 LSLB
        asl z:rB
        ; C128 LSLB
        asl z:rB
        ; C129 LEAU B,U
        lda z:rB
        clx
        tay
        bpl L427_
        dex
L427_:
        clc
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        ; C12B LDD <<2,U
        ldy #3
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; C12D STD <stage_length
        sta z:stage_length
        ldx z:rB
        stx z:stage_length+1
        ; C12F INC <stage_step ; 단계 1: 스크롤 중
        inc z:stage_step
        ; C131 RTS
        rts
loc_C132:
        ; C132 DECB  ; 단계 2는 x 종류와 코드를 함께 쓴다
        dec z:rB
        ; C133 BNE stage_wait_clear
        bne stage_wait_clear
        ; C135 LDD <scroll_y_dist
        ldx z:scroll_y_dist+1
        stx z:rB
        lda z:scroll_y_dist
        ; C137 CMPD <stage_length
        cmp z:stage_length
        bne L428_
        ldx z:rB
        cpx z:stage_length+1
L428_:
        ; C13A BCC stage_scroll_end ; 맵의 끝
        bcs stage_scroll_end
        ; C13C LDA <scroll_dy ; 움직임 없음
        lda z:scroll_dy
        ; C13E BEQ loc_C159
        beq loc_C159
        ; C140 STA <script_event ; 방향
        sta z:script_event
        ; C142 LDD <map_next_row ; 다음 행
        ldx z:map_next_row+1
        stx z:rB
        lda z:map_next_row
        ; C144 CMPD <scroll_y_dist
        cmp z:scroll_y_dist
        bne L429_
        ldx z:rB
        cpx z:scroll_y_dist+1
L429_:
        ; C147 BHI loc_C159 ; 아직 도달하지 않음
        beq L430_
        bcs loc_C159
L430_:
        ; C149 ADDD #$0008 ; 행의 높이는 8픽셀
        tax
        clc
        lda z:rB
        adc #$08
        sta z:rB
        txa
        adc #$00
        ; C14C STD <map_next_row
        sta z:map_next_row
        ldx z:rB
        stx z:map_next_row+1
        ; C14E LDD <scroll_y_dist
        ldx z:scroll_y_dist+1
        stx z:rB
        lda z:scroll_y_dist
        ; C150 JSR map_a_find_strip ; 맵 A의 띠
        jsr far_s_map_a_find_strip
        ; C153 JSR map_a_dest_row ; 타일 RAM의 행
        jsr far_s_map_a_dest_row
        ; C156 JSR map_draw_row ; 타일과 블록 종류를 그린다
        jsr far_s_map_draw_row
loc_C159:
        ; C159 LDA bg_scroll_dy ; 이제 맵 B
        lda a:bg_scroll_dy
        ; C15C BEQ loc_C196
        beq loc_C196
        ; C15E STA <script_event
        sta z:script_event
        ; C160 LDD bg_next_row ; 차례가 된 맵 B의 행
        ldx a:bg_next_row+1
        stx z:rB
        lda a:bg_next_row
        ; C163 CMPD bg_scroll_y_dist
        cmp a:bg_scroll_y_dist
        bne L431_
        ldx z:rB
        cpx a:bg_scroll_y_dist+1
L431_:
        ; C167 BHI loc_C196 ; 차례 아님
        beq L432_
        bcs loc_C196
L432_:
        ; C169 ADDD #$0008
        tax
        clc
        lda z:rB
        adc #$08
        sta z:rB
        txa
        adc #$00
        ; C16C TST <bg_repeats
        ldx z:bg_repeats
        ; C16E BEQ loc_C187
        beq loc_C187
        ; C170 CMPD #$0308 ; $300 픽셀마다 반복
        cmp #$03
        bne L433_
        ldx z:rB
        cpx #$08
L433_:
        ; C174 BCS loc_C187
        bcc loc_C187
        ; C176 SUBD #$0300
        tax
        sec
        lda z:rB
        sbc #$00
        sta z:rB
        txa
        sbc #$03
        ; C179 STD bg_next_row
        sta a:bg_next_row
        ldx z:rB
        stx a:bg_next_row+1
        ; C17C LDD bg_scroll_y_dist ; 거리도 같은 양만큼 뒤로
        ldx a:bg_scroll_y_dist+1
        stx z:rB
        lda a:bg_scroll_y_dist
        ; C17F SUBD #$0300
        tax
        sec
        lda z:rB
        sbc #$00
        sta z:rB
        txa
        sbc #$03
        ; C182 STD bg_scroll_y_dist
        sta a:bg_scroll_y_dist
        ldx z:rB
        stx a:bg_scroll_y_dist+1
        ; C185 BRA loc_C18D
        bra loc_C18D
loc_C187:
        ; C187 STD bg_next_row ; 되돌림 없음: 다음 행을 저장
        sta a:bg_next_row
        ldx z:rB
        stx a:bg_next_row+1
        ; C18A LDD bg_scroll_y_dist
        ldx a:bg_scroll_y_dist+1
        stx z:rB
        lda a:bg_scroll_y_dist
loc_C18D:
        ; C18D JSR map_b_find_strip
        ; C190 JSR map_b_dest_row ; 칩 2 타일 RAM의 행
        ; C193 JSR map_draw_row ; 맵 B의 종류는 6800-6BFF, 즉 ROM으로 가게 된다: 효과 없음
loc_C196:
        ; C196 RTS
        rts

; 스테이지 종류 5(스테이지 1과 4): 뒤에서 본 방들이 11 x 16 칸의 미로로 이어진다. 이 종류에서는
; scroll_x_dist 와 scroll_y_dist 의 상위 바이트가 칸의 열(0-10)과 행(0-15)을 담는다.
stage_run_maze:
        ; C197 CLR maze_room_new ; 한 프레임짜리 펄스
        stz a:maze_room_new
        ; C19A LDU #maze_step_table
        ldx #<(maze_step_table)
        stx z:rU
        ldx #>(maze_step_table)
        stx z:rU+1
        ; C19D LDA <stage_step ; 표 F2C0: 초기화, 첫 방, 플레이, 끝
        lda z:stage_step
        ; C19F LSLA
        asl a
        ; C1A0 JMP [A,U]
        tax
        jmp (T_C1A0,x)

; 단계 0: 시작 칸, 시작 방향, 벽 그림.
maze_step_init:
        ; C1A2 JSR stage_color_anim
        jsr stage_color_anim
        ; C1A5 CLRB
        stz z:rB
        ; C1A6 STB <maze_byte_e2
        ldx z:rB
        stx z:maze_byte_e2
        ; C1A8 STB <maze_walk ; 방을 바꾸라는 요청 없음
        ldx z:rB
        stx z:maze_walk
        ; C1AA JSR scroll_distance_reset ; 스크롤 0
        jsr far_s_scroll_distance_reset
        ; C1AD LDU #maze_start_cells ; 변형별 시작 칸: 행, 열
        ldx #<(maze_start_cells)
        stx z:rU
        ldx #>(maze_start_cells)
        stx z:rU+1
        ; C1B0 LDA <stage_variant
        lda z:stage_variant
        ; C1B2 LSLA
        asl a
        ; C1B3 LDD A,U
        tay
        lda (rU),y
        tax
        iny
        lda (rU),y
        sta z:rB
        txa
        ; C1B5 STA <scroll_y_dist ; 행(상위 바이트만)
        sta z:scroll_y_dist
        ; C1B7 STB <scroll_x_dist ; 열
        ldx z:rB
        stx z:scroll_x_dist
        ; C1B9 LDU #maze_start_dirs ; 시작 방향, 두 변형 모두 0 또는 2
        ldx #<(maze_start_dirs)
        stx z:rU
        ldx #>(maze_start_dirs)
        stx z:rU+1
        ; C1BC LDA <stage_variant
        lda z:stage_variant
        ; C1BE LDA A,U
        tay
        lda (rU),y
        ; C1C0 STA <maze_dir
        sta z:maze_dir
        ; C1C2 JSR maze_draw_walls ; 방의 벽은 칩 1에
        jsr maze_draw_walls
        ; C1C5 INC <stage_step
        inc z:stage_step
        ; C1C7 RTS
        rts

; 단계 1: 시작 칸의 주소, 첫 방, 미로 평면도와 시계.
maze_step_first:
        ; C1C8 CLRA  ; A = 0, B = 행
        cla
        ; C1C9 LDB <scroll_y_dist
        ldx z:scroll_y_dist
        stx z:rB
        ; C1CB STD <tmpa4
        sta z:tmpa4
        ldx z:rB
        stx z:tmpa4+1
        ; C1CD LDB <scroll_x_dist
        ldx z:scroll_x_dist
        stx z:rB
        ; C1CF LDA #$10 ; 열마다 16 행
        lda #$10
        ; C1D1 MUL
        jsr mul8
        ; C1D2 ADDD <tmpa4 ; 칸 번호 = 열 * 16 + 행
        tax
        clc
        lda z:rB
        adc z:tmpa4+1
        sta z:rB
        txa
        adc z:tmpa4
        ; C1D4 LDU <map_a_ptr
        ldx z:map_a_ptr+1
        stx z:rU
        ldx z:map_a_ptr
        stx z:rU+1
        ; C1D6 LSLB  ; 칸마다 4바이트
        asl z:rB
        ; C1D7 ROLA
        rol a
        ; C1D8 LSLB
        asl z:rB
        ; C1D9 ROLA
        rol a
        ; C1DA LEAU D,U
        tax
        clc
        lda z:rB
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        txa
        ; C1DC STU <map_a_ptr ; 이제부터 현재 칸
        ldx z:rU
        stx z:map_a_ptr+1
        ldx z:rU+1
        stx z:map_a_ptr
        ; C1DE STA <saved_a
        sta z:saved_a
        ; C1E0 LDA <map_a_bank
        lda z:map_a_bank
        ; C1E2 STA IO_BANKSWITCH
        jsr setbank
        ; C1E5 LDA <saved_a
        lda z:saved_a
        ; C1E7 LDB <maze_dir ; 이 방향으로 보이는 모습
        ldx z:maze_dir
        stx z:rB
        ; C1E9 LDB B,U ; 방 그림, b7 = 핵이 있는 방
        ldy z:rB
        lda (rU),y
        sta z:rB
        ; C1EB JSR maze_draw_room
        jsr far_s_maze_draw_room
        ; C1EE JSR base_map_draw ; 미로 평면도는 칩 2에
        jsr far_s_base_map_draw
        ; C1F1 JSR base_timer_start ; 제한 시간 표시
        jsr far_s_base_timer_start
        ; C1F4 INC <stage_step
        inc z:stage_step
        ; C1F6 RTS
        rts

; 단계 3: 보스 파괴. 플레이어들이 방 4개를 더 걸어간다(9CA8). 평면도의 표지만 움직이고 그림은 그대로다(C2A3). 그다음 stage_clear 를 기다린다.
maze_step_end:
        ; C25E LDA <stage_clear
        lda z:stage_clear
        ; C260 BNE loc_C26D
        bne loc_C26D
        ; C262 LDA <maze_walk
        lda z:maze_walk
        ; C264 BEQ loc_C26C
        beq loc_C26C
        ; C266 CLR <maze_walk
        stz z:maze_walk
        ; C268 LDA <maze_dir ; 여기서는 벽 검사 없음
        lda z:maze_dir
        ; C26A BSR maze_go_forward
        jsr far_s_maze_go_forward
loc_C26C:
        ; C26C RTS
        rts
loc_C26D:
        ; C26D LDA #$05 ; 단계 5: 다음 스테이지
        lda #$05
        ; C26F STA <game_step
        sta a:game_step
        ; C271 CLR <sub_step
        stz a:sub_step
        ; C273 RTS
        rts
