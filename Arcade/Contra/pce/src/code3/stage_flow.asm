; CODE3: 아케이드 코드 BE50 - C328 를 옮긴 것(원본: src/main/stage_flow.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 게임 시작: DIP 스위치에서 진행 난이도를 정한다. diff_level = diff_floor = 2 * 설정.
; 긴 스테이지(스테이지 6)의 일회성 플래그 3FC9-3FCD 와 3FE0 (엔딩의 상태)도 지운다.
difficulty_init:
        ; BE50 CLRA
        cla
        clc
        ; BE51 STA stage6_sect1_done ; CA92 가 쓰는 팔레트 / 음악 변경 플래그
        sta a:stage6_sect1_done
        ; BE54 STA stage6_sect2_done
        sta a:stage6_sect2_done
        ; BE57 STA stage6_sect3_done
        sta a:stage6_sect3_done
        ; BE5A STA stage6_at_6fe
        sta a:stage6_at_6fe
        ; BE5D STA stage6_at_10fe
        sta a:stage6_at_10fe
        ; BE60 STA ending_step ; 마지막 장면의 상태, 표 F344
        sta a:ending_step
        ; BE63 LDA <dsw2_inv ; b5-6 난이도, 이미 반전됨: 0 쉬움, 3 가장 어려움
        lda z:dsw2_inv
        ; BE65 ROLA  ; 캐리를 거쳐 네 번 회전: b5 -> b0, b6 -> b1
        rol a
        ; BE66 ROLA
        rol a
        ; BE67 ROLA
        rol a
        ; BE68 ROLA
        rol a
        ; BE69 ANDA #$03 ; 0-3
        and #$03
        ; BE6B STA dip_difficulty
        sta a:dip_difficulty
        ; BE6E LSLA  ; 설정의 두 배가 시작 단계값이다
        asl a
        ; BE6F STA diff_level
        sta a:diff_level
        ; BE72 STA diff_floor
        sta a:diff_floor
        ; BE75 LDU #diff_step_times ; 두 상승 사이의 초 * 60, 설정마다 워드 하나
        ldx #<(diff_step_times)
        stx z:rU
        ldx #>(diff_step_times)
        stx z:rU+1
        ; BE78 LDA dip_difficulty
        lda a:dip_difficulty
        ; BE7B LSLA
        asl a
        ; BE7C STA dip_difficulty_x2
        sta a:dip_difficulty_x2
        ; BE7F LDX A,U ; 3000 / 2700 / 2400 / 2100 프레임
        tay
        lda (rU),y
        sta z:rX+1
        iny
        lda (rU),y
        sta z:rX
        ; BE81 STX diff_timer
        ldx z:rX
        stx a:diff_timer+1
        ldx z:rX+1
        stx a:diff_timer
        ; BE84 LDU #diff_floor_times ; 하한도 같음
        ldx #<(diff_floor_times)
        stx z:rU
        ldx #>(diff_floor_times)
        stx z:rU+1
        ; BE87 LDA dip_difficulty_x2
        lda a:dip_difficulty_x2
        ; BE8A LDX A,U ; 6000 / 5400 / 4800 / 4200 프레임
        tay
        lda (rU),y
        sta z:rX+1
        iny
        lda (rU),y
        sta z:rX
        ; BE8C STX diff_floor_timer
        ldx z:rX
        stx a:diff_floor_timer+1
        ldx z:rX+1
        stx a:diff_floor_timer
        ; BE8F RTS
        rts

; 스테이지의 상수(스테이지 종류, 맵, 뱅크)를 읽고 거리, 플래그, stage_step 을 지운다.
stage_init_vars:
        ; BF10 LDU #stage_type_by_stage
        jsr bg_reset
        ldx #<(stage_type_by_stage)
        stx z:rU
        ldx #>(stage_type_by_stage)
        stx z:rU+1
        ; BF13 LDB <stage ; 표 인덱스: 스테이지 0-7
        ldx z:stage
        stx z:rB
        ; BF15 LDA B,U
        ldy z:rB
        lda (rU),y
        ; BF17 STA <stage_type ; 스크롤 방향과 핸들러를 고른다
        sta z:stage_type
        ; BF19 LDU #stage_variants
        ldx #<(stage_variants)
        stx z:rU
        ldx #>(stage_variants)
        stx z:rU+1
        ; BF1C LDA B,U
        ldy z:rB
        lda (rU),y
        ; BF1E STA <stage_variant ; 스테이지 4-6은 1
        sta z:stage_variant
        ; BF20 LDU #stage_bg_repeats
        ldx #<(stage_bg_repeats)
        stx z:rU
        ldx #>(stage_bg_repeats)
        stx z:rU+1
        ; BF23 LDA B,U
        ldy z:rB
        lda (rU),y
        ; BF25 STA <bg_repeats ; 스테이지 0과 3: 맵 B가 반복된다
        sta z:bg_repeats
        ; BF27 LDU #stage_map_a_ptrs
        ldx #<(stage_map_a_ptrs)
        stx z:rU
        ldx #>(stage_map_a_ptrs)
        stx z:rU+1
        ; BF2A LSLB  ; 워드 표
        asl z:rB
        ; BF2B LDY B,U ; 맵 A: 바닥과 벽이 있는 레이어
        ldy z:rB
        lda (rU),y
        sta z:rY+1
        iny
        lda (rU),y
        sta z:rY
        ; BF2E STY <map_a_ptr
        ldx z:rY
        stx z:map_a_ptr+1
        ldx z:rY+1
        stx z:map_a_ptr
        ; BF31 LDU #stage_map_b_ptrs
        ldx #<(stage_map_b_ptrs)
        stx z:rU
        ldx #>(stage_map_b_ptrs)
        stx z:rU+1
        ; BF34 LDY B,U ; 맵 B: 다른 레이어
        ldy z:rB
        lda (rU),y
        sta z:rY+1
        iny
        lda (rU),y
        sta z:rY
        ; BF37 STY map_b_ptr
        ldx z:rY
        stx a:map_b_ptr+1
        ldx z:rY+1
        stx a:map_b_ptr
        ; BF3B LDU #stage_map_a_banks
        ldx #<(stage_map_a_banks)
        stx z:rU
        ldx #>(stage_map_a_banks)
        stx z:rU+1
        ; BF3E LSRB  ; 바이트 인덱스로 되돌린다
        lsr z:rB
        ; BF3F LDA B,U
        ldy z:rB
        lda (rU),y
        ; BF41 STA <map_a_bank ; 뱅크 5, 미로 스테이지 1과 4는 9
        sta z:map_a_bank
        ; BF43 CLRA  ; 모든 카운터용으로 D = 0
        cla
        ; BF44 CLRB
        stz z:rB
        ; BF45 STD <scroll_y_dist
        sta z:scroll_y_dist
        ldx z:rB
        stx z:scroll_y_dist+1
        ; BF47 STD <map_next_row
        sta z:map_next_row
        ldx z:rB
        stx z:map_next_row+1
        ; BF49 STD <scroll_x_dist
        sta z:scroll_x_dist
        ldx z:rB
        stx z:scroll_x_dist+1
        ; BF4B STD <map_next_col ; 맵 A의 열 카운터
        sta z:map_next_col
        ldx z:rB
        stx z:map_next_col+1
        ; BF4D STD bg_scroll_y_dist
        sta a:bg_scroll_y_dist
        ldx z:rB
        stx a:bg_scroll_y_dist+1
        ; BF50 STD bg_next_row ; 맵 B의 값도
        sta a:bg_next_row
        ldx z:rB
        stx a:bg_next_row+1
        ; BF53 STD bg_scroll_x_dist
        sta a:bg_scroll_x_dist
        ldx z:rB
        stx a:bg_scroll_x_dist+1
        ; BF56 STD bg_next_col
        sta a:bg_next_col
        ldx z:rB
        stx a:bg_next_col+1
        ; BF59 STA <stage_clear ; stage_clear
        sta z:stage_clear
        ; BF5B STA <scroll_done
        sta z:scroll_done
        ; BF5D STA <auto_scroll
        sta z:auto_scroll
        ; BF5F STA <fight_lock ; 보스 없음
        sta z:fight_lock
        ; BF61 STA boss_dead ; boss_dead, kill_all_enemies
        sta a:boss_dead
        ; BF64 STA kill_all_enemies
        sta a:kill_all_enemies
        ; BF67 STA <stage_step ; 핸들러는 초기화 단계부터 시작
        sta z:stage_step
        ; BF69 STA spawn_list_pos ; 적 목록의 다음 항목
        sta a:spawn_list_pos
        ; BF6C STA maze_boss_new
        sta a:maze_boss_new
        ; BF6F STA still_stage_new
        sta a:still_stage_new
        ; BF72 RTS
        rts

; 화면이 꺼진 동안 스테이지를 준비한다: 변수, 스크롤 0, 스크롤하는 종류는 맵의 첫 화면.
stage_start:
        ; BF73 BSR stage_init_vars
        jsr stage_init_vars
        ; BF75 JSR scroll_distance_reset
        jsr scroll_distance_reset
        ; BF78 LDB <stage_type ; 종류 0: 정지 화면 하나, 핸들러가 그린다
        ldx z:stage_type
        stx z:rB
        ; BF7A BEQ loc_BF82
        beq loc_BF82
        ; BF7C CMPB #$05 ; 종류 5: 미로, 방은 핸들러가 그린다
        ldx z:rB
        cpx #$05
        ; BF7E BEQ loc_BF82
        beq loc_BF82
        ; BF80 BSR stage_draw_first ; 종류 1-4: 맵 256 픽셀을 그린다
        jsr stage_draw_first
loc_BF82:
        ; BF82 RTS
        rts

; 8픽셀 스크롤을 32 번 흉내 내며 매번 스테이지 핸들러를 실행해 화면을 채운다.
; 기록(F280, 스테이지 종류 - 1 별): scroll_dx 의 부호, scroll_dy 의 부호, 거리 A, 거리 B, 스크롤 A, 스크롤 B의 포인터, 스크롤 양(+8 또는 -8).
; 이후 거리를 지우지 않으므로 플레이는 거리 256 지점에서 시작한다.
stage_draw_first:
        ; BF83 LDU #first_draw_ptrs
        ldx #<(first_draw_ptrs)
        stx z:rU
        ldx #>(first_draw_ptrs)
        stx z:rU+1
        ; BF86 LDA <stage_type
        lda z:stage_type
        ; BF88 DECA  ; 종류 1이 첫 기록
        dec a
        ; BF89 LSLA
        asl a
        ; BF8A LDU A,U
        tay
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        ; BF8C LDD ,U ; 스크롤 부호, 방향만 의미가 있다
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; BF8E STA <scroll_dx
        sta z:scroll_dx
        ; BF90 STA bg_scroll_dx ; 두 층이 같은 쪽으로 움직인다
        sta a:bg_scroll_dx
        ; BF93 STB <scroll_dy
        ldx z:rB
        stx z:scroll_dy
        ; BF95 STB bg_scroll_dy
        ldx z:rB
        stx a:bg_scroll_dy
        ; BF98 LDB #$20 ; 8픽셀짜리 줄 32 개
        ldx #$20
        stx z:rB
        ; BF9A STB <turn_step
        ldx z:rB
        stx z:turn_step
        ; BF9C STU <tmp_ae ; 루프에 쓸 기록을 보존
        ldx z:rU
        stx z:tmp_ae+1
        ldx z:rU+1
        stx z:tmp_ae
        ; BF9E JSR stage_type_run ; stage_step 0: 처리기의 초기화 부분만 실행된다
        jsr far_s_stage_type_run
loc_BFA1:
        ; BFA1 JSR stage_type_run ; 차례가 된 행이나 열을 그린다
        jsr far_s_stage_type_run
        ; BFA4 LDU <tmp_ae
        ldx z:tmp_ae+1
        stx z:rU
        ldx z:tmp_ae
        stx z:rU+1
        ; BFA6 LDD [<2,U] ; 맵 A의 거리 + 8
        tax
        ldy #2
        lda (rU),y
        sta z:rP+1
        iny
        lda (rU),y
        sta z:rP
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
        ; BFA9 ADDD #$0008
        tax
        clc
        lda z:rB
        adc #$08
        sta z:rB
        txa
        adc #$00
        ; BFAC STD [<2,U]
        tax
        ldy #2
        lda (rU),y
        sta z:rP+1
        iny
        lda (rU),y
        sta z:rP
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
        ; BFAF LDD [<4,U] ; 맵 B의 거리 + 8
        tax
        ldy #4
        lda (rU),y
        sta z:rP+1
        iny
        lda (rU),y
        sta z:rP
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
        ; BFB2 ADDD #$0008
        tax
        clc
        lda z:rB
        adc #$08
        sta z:rB
        txa
        adc #$00
        ; BFB5 STD [<4,U]
        tax
        ldy #4
        lda (rU),y
        sta z:rP+1
        iny
        lda (rU),y
        sta z:rP
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
        ; BFB8 LDA [<6,U] ; 맵 A의 스크롤 레지스터 값, +8 또는 -8
        tax
        ldy #6
        lda (rU),y
        sta z:rP+1
        iny
        lda (rU),y
        sta z:rP
        txa
        lda (rP)
        ; BFBB ADDA <<$0A,U
        clc
        ldy #10
        adc (rU),y
        ; BFBD STA [<6,U]
        tax
        ldy #6
        lda (rU),y
        sta z:rP+1
        iny
        lda (rU),y
        sta z:rP
        txa
        sta (rP)
        ; BFC0 LDA [<8,U] ; 맵 B의 값도
        tax
        ldy #8
        lda (rU),y
        sta z:rP+1
        iny
        lda (rU),y
        sta z:rP
        txa
        lda (rP)
        ; BFC3 ADDA <<$0A,U
        clc
        ldy #10
        adc (rU),y
        ; BFC5 STA [<8,U]
        tax
        ldy #8
        lda (rU),y
        sta z:rP+1
        iny
        lda (rU),y
        sta z:rP
        txa
        sta (rP)
        ; BFC8 DEC <turn_step
        dec z:turn_step
        ; BFCA BNE loc_BFA1
        beq *+5
        jmp loc_BFA1
        ; BFCC RTS
        rts

; 단계 2: 시계와 보스 애니메이션. 플레이어들이 방을 나가면 다음 칸으로 가서 그것을 보인다.
maze_step_play:
        ; C207 JSR base_timer_tick ; 시계
        jsr base_timer_tick
        ; C20A JSR core_update ; 핵이 있는 방의 전기 울타리
        jsr core_update
        ; C20D LDA boss_dead ; 보스 파괴: 미로의 끝
        lda a:boss_dead
        ; C210 BNE loc_C25B
        beq *+5
        jmp loc_C25B
        ; C212 LDA <maze_walk ; b6:6129 와 9CA8 이 설정
        lda z:maze_walk
        ; C214 BNE loc_C217
        bne loc_C217
        ; C216 RTS
        rts
loc_C217:
        ; C217 CLR <maze_walk
        stz z:maze_walk
        ; C219 INC maze_room_new ; 이전 방의 적은 제거된다(D785)
        inc a:maze_room_new
        ; C21C STA <saved_a
        sta z:saved_a
        ; C21E LDA <map_a_bank ; 칸 배열의 뱅크
        lda z:map_a_bank
        ; C220 STA IO_BANKSWITCH
        jsr setbank
        ; C223 LDA <saved_a
        lda z:saved_a
        ; C225 LDU <map_a_ptr
        ldx z:map_a_ptr+1
        stx z:rU
        ldx z:map_a_ptr
        stx z:rU+1
        ; C227 LDA <maze_dir
        lda z:maze_dir
        ; C229 LDB A,U ; 떠나는 방
        tay
        tax
        lda (rU),y
        sta z:rB
        sax
        ; C22B CMPB #$04 ; 값 4는 어느 미로에도 없어 여기서 스테이지가 끝나는 일은 없다: 실행되지 않는 분기, analysis/bugs/maps.md
        ldx z:rB
        cpx #$04
        ; C22D BEQ loc_C25B
        beq loc_C25B

; 입력: A = 방향, U = 현재 칸. 칸, 평면도 위치, 방 그림을 바꾼다. 방향은 이동 전에 이미 바뀌어 있으므로 모퉁이에서 그림 0C / 0D (출구 쪽을 본 모습)는 절대 표시되지 않는다.
maze_go_forward:
        ; C22F LDY #maze_row_col_steps
        ldx #<(maze_row_col_steps)
        stx z:rY
        ldx #>(maze_row_col_steps)
        stx z:rY+1
        ; C233 LSLA
        asl a
        ; C234 LDD A,Y ; 행(A)과 열(B)의 이동량
        tay
        lda (rY),y
        tax
        iny
        lda (rY),y
        sta z:rB
        txa
        ; C236 ADDA <scroll_y_dist
        clc
        adc z:scroll_y_dist
        ; C238 STA <scroll_y_dist
        sta z:scroll_y_dist
        ; C23A ADDB <scroll_x_dist
        lda z:rB
        clc
        adc z:scroll_x_dist
        sta z:rB
        ; C23C STB <scroll_x_dist
        ldx z:rB
        stx z:scroll_x_dist
        ; C23E LDY #maze_cell_steps ; 칸 배열에서 -64, +64, +4, -4 바이트
        ldx #<(maze_cell_steps)
        stx z:rY
        ldx #>(maze_cell_steps)
        stx z:rY+1
        ; C242 LDA <maze_dir
        lda z:maze_dir
        ; C244 LDB A,Y
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; C246 LEAU B,U ; B는 부호 있음
        sta z:rT
        lda z:rB
        clx
        tay
        bpl L434_
        dex
L434_:
        clc
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        lda z:rT
        ; C248 STU <map_a_ptr
        ldx z:rU
        stx z:map_a_ptr+1
        ldx z:rU+1
        stx z:map_a_ptr
        ; C24A STA <saved_a
        sta z:saved_a
        ; C24C LDA <map_a_bank ; 칸 배열의 뱅크, A는 saved_a 에 보존
        lda z:map_a_bank
        ; C24E STA IO_BANKSWITCH
        jsr setbank
        ; C251 LDA <saved_a
        lda z:saved_a
        ; C253 LDB A,U ; 새 칸에서 같은 방향으로 보이는 것
        tay
        lda (rU),y
        sta z:rB
        ; C255 JSR maze_draw_room
        jsr maze_draw_room
        ; C258 JMP base_map_marker_place ; 평면도의 표지를 옮긴다
        jmp base_map_marker_place
loc_C25B:
        ; C25B INC <stage_step ; 단계 3
        inc z:stage_step
        ; C25D RTS
        rts

; 두 칩의 모든 스크롤 위치와 움직임을 0으로.
scroll_distance_reset:
        ; C274 CLRA
        cla
        ; C275 CLRB
        stz z:rB
        ; C276 STD <scroll_x_want ; 칩 1, x: 원하는 값, 다음, 표시된 값, 이전
        sta z:scroll_x_want
        ldx z:rB
        stx z:scroll_x_want+1
        ; C278 STD <scroll_x_next
        sta z:scroll_x_next
        ldx z:rB
        stx z:scroll_x_next+1
        ; C27A STD <k1_scroll_x
        sta z:k1_scroll_x
        ldx z:rB
        stx z:k1_scroll_x+1
        ; C27C STD <scroll_x_prev
        sta z:scroll_x_prev
        ldx z:rB
        stx z:scroll_x_prev+1
        ; C27E STD <scroll_y_want ; 칩 1, y
        sta z:scroll_y_want
        ldx z:rB
        stx z:scroll_y_want+1
        ; C280 STD <scroll_y_next
        sta z:scroll_y_next
        ldx z:rB
        stx z:scroll_y_next+1
        ; C282 STD <k1_scroll_y
        sta z:k1_scroll_y
        ldx z:rB
        stx z:k1_scroll_y+1
        ; C284 STD <scroll_y_prev
        sta z:scroll_y_prev
        ldx z:rB
        stx z:scroll_y_prev+1
        ; C286 STA <scroll_dx
        sta z:scroll_dx
        ; C288 STA <scroll_dy
        sta z:scroll_dy
        ; C28A STD bg_scroll_x_want ; 칩 2, x
        sta a:bg_scroll_x_want
        ldx z:rB
        stx a:bg_scroll_x_want+1
        ; C28D STD bg_scroll_x_next
        sta a:bg_scroll_x_next
        ldx z:rB
        stx a:bg_scroll_x_next+1
        ; C290 STD k2_scroll_x
        sta a:k2_scroll_x
        ldx z:rB
        stx a:k2_scroll_x+1
        ; C293 STD bg_scroll_y_want ; 칩 2, y
        sta a:bg_scroll_y_want
        ldx z:rB
        stx a:bg_scroll_y_want+1
        ; C296 STD bg_scroll_y_next
        sta a:bg_scroll_y_next
        ldx z:rB
        stx a:bg_scroll_y_next+1
        ; C299 STD k2_scroll_y
        sta a:k2_scroll_y
        ldx z:rB
        stx a:k2_scroll_y+1
        ; C29C STA bg_scroll_dx
        sta a:bg_scroll_dx
        ; C29F STA bg_scroll_dy
        sta a:bg_scroll_dy
        ; C2A2 RTS
        rts

; 입력: B = 방 그림 b0-5, b7 = 핵이 있는 방(마지막 방만이 아님). 방의 20 x 24 타일을 칩 2의 행 4, 열 10 위치에 그린다.
; 방 = b9:6280 의 24 바이트, 각각 줄 번호. 줄 = b7:6000 의 타일 코드 20 개와 b7:72D4 의 색 바이트 하나.
; 두 미로에서 b7이 켜진 칸 9개는 각 모퉁이 다음의 첫 방이다. 배치의 종류는 모두 10 이고 마지막 방(8B)만 11 이다. 두 미로의 경로: docs/mazes.md
maze_draw_room:
        ; C2A3 LDA boss_dead ; 보스 파괴: 그림 유지
        lda a:boss_dead
        ; C2A6 BEQ loc_C2A9
        beq loc_C2A9
        ; C2A8 RTS
        rts
loc_C2A9:
        ; C2A9 STB <tmpa4
        ldx z:rB
        stx z:tmpa4
        ; C2AB ANDB #$3F
        lda z:rB
        and #$3F
        sta z:rB
        ; C2AD STB maze_view ; 적 코드가 방 번호를 요구한다
        ldx z:rB
        stx a:maze_view
        ; C2B0 LDY #maze_rooms ; 방 표, 방 35 개
        jsr room_draw
        bra cf_C306
cf_C306:
        ; C306 LDB <tmpa4 ; b7: 핵이 있는 방
        ldx z:tmpa4
        stx z:rB
        ; C308 BMI loc_C31D
        bmi loc_C31D
        ; C30A CLR group1_part0 ; 아님: 전기 울타리의 스프라이트 여섯 개를 없앤다
        stz a:group1_part0
        ; C30D CLR group1_part1
        stz a:group1_part1
        ; C310 CLR group1_part2
        stz a:group1_part2
        ; C313 CLR group2_part0
        stz a:group2_part0
        ; C316 CLR group2_part1
        stz a:group2_part1
        ; C319 CLR group2_part2
        stz a:group2_part2
        ; C31C RTS
        rts
loc_C31D:
        ; C31D INC <fight_lock ; 핵이 있는 방: 핵이 파괴될 때까지 앞길이 없다(97AC)
        inc z:fight_lock
        ; C31F INC core_active ; 전기 울타리를 켠다
        inc a:core_active
        ; C322 INC maze_boss_new ; CDEC 에 적을 배치하라고 알린다
        inc a:maze_boss_new
        ; C325 CLR core_state
        stz a:core_state
        ; C328 RTS
        rts
