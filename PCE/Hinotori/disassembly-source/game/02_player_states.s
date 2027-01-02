; =============================================================================================
; 분기표에서 불리는 루틴 2: 플레이어의 상태(걷기, 헤엄, 점프, 끌려감)와 무기별 탄
; game/main.s가 읽는 조각. 줄 끝 주석 = 원본 뱅크:주소, 원본 Z80 명령, 설명. 읽는 법은 README.md.
; =============================================================================================

.segment "ZCODE"

; ---- player_st5_reset   원본 2:869A  (원본 파일 469Ah)
; 상태 5: 상태를 0(걷기)으로 바꾸기만 한다. 단계(g_player_step)는 건드리지 않는다.
z_player_st5_reset:
    cla                             ; 2:869A xor a
    sta g_player_state              ; 2:869B ld (g_player_state),a              다음 틱부터 걷기
    rts                             ; 2:869E ret

; ---- player_st0_walk   원본 2:86A5  (원본 파일 46A5h)
; 상태 0(걷기): 버튼 B로 점프를 시작하고, 아니면 방향대로 움직인다.
; 이동 뒤 지형이 물(속성 2xh)이면 헤엄 상태로 바꾼다. 끌려갈 조건이면 player_enter_drawn_in로 간다.
z_player_st0_walk:
    lda g_input_pressed             ; 2:86A5 ld a,(g_input_pressed)             새로 눌린 입력만 본다
    and #$20                        ; 2:86A8 and 020h                           bit5 = 버튼 B
    beq z_L_86B5                    ; 2:86AA jr z,L_86B5
    ldx #<$0001                     ; 2:86AC ld hl,00001h                       상태 1(점프), 단계 0
    stx zL0
    stz zH0
    jsr z_player_set_state          ; 2:86AF call player_set_state
    jmp z_player_jump_st0_takeoff   ; 2:86B2 jp player_jump_st0_takeoff         이번 틱에 바로 도약

; 방향과 속도 단계로 속도를 정해 움직인다.
z_L_86B5:
    jsr z_player_read_direction     ; 2:86B5 call player_read_direction         g_player_dir = 방향 (0 정지, 1~8)
    ldx #<(d_tbl_walk_speed_ptr)    ; 2:86B8 ld hl,tbl_walk_speed_ptr
    stx zL0
    ldx #>(d_tbl_walk_speed_ptr)
    stx zH0
    lda g_ram_timer                 ; 2:86BB ld a,(g_ram_timer)                 몸통 공격 중인가
                                    ; 2:86BE or a
    php                             ; 2:86BF ld a,003h                          몸통 공격 중에는 가장 빠른 단계 3 (플래그는 유지)
    lda #$03
    plp
    bne z_L_86C6                    ; 2:86C1 jr nz,L_86C6
    lda g_item_speed_lv             ; 2:86C3 ld a,(g_item_speed_lv)             평소에는 아이템으로 얻은 속도 단계
z_L_86C6:
    jsr z_read_word_table_hl        ; 2:86C6 call read_word_table_hl            HL = 그 단계의 방향별 속도 표
    jsr z_player_set_velocity_from_dir ; 2:86C9 call player_set_velocity_from_dir  vx, vy를 정함
    jsr z_player_integrate_position ; 2:86CC call player_integrate_position     위치에 속도와 외력을 더함
    jsr z_player_terrain_collide    ; 2:86CF call player_terrain_collide        벽이면 되돌리고 지형 속성을 다시 읽음
    jsr z_cond_player_drawn_in      ; 2:86D2 call cond_player_drawn_in          zero = 끌려갈 조건 (E810h = 40h)
    bne *+5                         ; 2:86D5 jp z,player_enter_drawn_in         상태 3으로
    jmp z_player_enter_drawn_in
    lda g_scroll_freeze             ; 2:86D8 ld a,(g_scroll_freeze)             스크롤이 멈춰 있고
                                    ; 2:86DB or a
    beq z_L_86EF                    ; 2:86DC jr z,L_86EF
    lda g_player_dir                ; 2:86DE ld a,(g_player_dir)
                                    ; 2:86E1 or a
    bne z_L_86EF                    ; 2:86E2 jr nz,L_86EF                       방향 입력도 없으면
    lda #$04                        ; 2:86E4 ld a,004h                          가운데 그림으로 서 있는 자세
    sta g_player_anim_frame         ; 2:86E6 ld (g_player_anim_frame),a
    lda #$02                        ; 2:86E9 ld a,002h                          다시 움직이면 2틱 뒤 다음 그림
    sta g_player_anim_timer         ; 2:86EB ld (g_player_anim_timer),a
    rts                             ; 2:86EE ret

; 걷는 그림을 넘기고 물에 들어갔는지 본다.
z_L_86EF:
    ldx #<(d_anim_walk)             ; 2:86EF ld hl,anim_walk                    걷기 그림 목록
    stx zL0
    ldx #>(d_anim_walk)
    stx zH0
    ldx #$05                        ; 2:86F2 ld c,005h                          그림마다 5틱
    stx zC0
    jsr z_player_anim_tick          ; 2:86F4 call player_anim_tick
    lda g_player_terrain            ; 2:86F7 ld a,(g_player_terrain)
    and #$F0                        ; 2:86FA and 0f0h                           상위 4비트 = 지형 종류
    cmp #$28                        ; 2:86FC cp 028h                            하위 4비트를 지운 뒤라 28h와는 같을 수 없음
    beq z_L_8703                    ; 2:86FE jr z,L_8703
    cmp #$20                        ; 2:8700 cp 020h                            2xh = 물
    beq r2_8702                     ; 2:8702 ret nz                             물이 아니면 계속 걷기
    rts
r2_8702:
z_L_8703:
    ldx #<$0004                     ; 2:8703 ld hl,00004h                       상태 4(헤엄), 단계 0
    stx zL0
    stz zH0
    jmp z_player_set_state          ; 2:8706 jp player_set_state

; ---- player_st4_swim   원본 2:8709  (원본 파일 4709h)
; 상태 4(헤엄): 걷기와 비슷하지만 깊은 물(28h)에서는 점프할 수 없고 가장 느린 속도로 움직인다.
; 물에서 벗어나면 걷기로 돌아간다.
z_player_st4_swim:
    lda g_input_pressed             ; 2:8709 ld a,(g_input_pressed)
    and #$20                        ; 2:870C and 020h                           bit5 = 버튼 B
    beq z_L_8720                    ; 2:870E jr z,L_8720
    lda g_player_terrain            ; 2:8710 ld a,(g_player_terrain)
    cmp #$28                        ; 2:8713 cp 028h                            28h = 깊은 물
    beq z_L_8720                    ; 2:8715 jr z,L_8720                        깊은 물에서는 점프 불가
    ldx #<$0001                     ; 2:8717 ld hl,00001h                       상태 1(점프), 단계 0
    stx zL0
    stz zH0
    jsr z_player_set_state          ; 2:871A call player_set_state
    bra z_player_jump_st0_takeoff   ; 2:871D jp player_jump_st0_takeoff         이번 틱에 바로 도약

; 물의 깊이에 맞는 속도로 움직인다.
z_L_8720:
    jsr z_player_read_direction     ; 2:8720 call player_read_direction         g_player_dir = 방향
    ldx #<(d_tbl_speed_lv0)         ; 2:8723 ld hl,tbl_speed_lv0                깊은 물의 속도 = 단계 0
    stx zL0
    ldx #>(d_tbl_speed_lv0)
    stx zH0
    lda g_player_terrain            ; 2:8726 ld a,(g_player_terrain)
    and #$0F                        ; 2:8729 and 00fh                           하위 4비트 = 물의 깊이
    cmp #$08                        ; 2:872B cp 008h                            8 = 깊은 물
    beq z_L_8740                    ; 2:872D jr z,L_8740                        몸통 공격이나 속도 아이템도 듣지 않음
    ldx #<(d_tbl_walk_speed_ptr)    ; 2:872F ld hl,tbl_walk_speed_ptr
    stx zL0
    ldx #>(d_tbl_walk_speed_ptr)
    stx zH0
    lda g_ram_timer                 ; 2:8732 ld a,(g_ram_timer)                 얕은 물은 걷기와 같은 규칙
                                    ; 2:8735 or a
    php                             ; 2:8736 ld a,003h                          몸통 공격 중에는 단계 3
    lda #$03
    plp
    bne z_L_873D                    ; 2:8738 jr nz,L_873D
    lda g_item_speed_lv             ; 2:873A ld a,(g_item_speed_lv)             평소에는 아이템으로 얻은 속도 단계
z_L_873D:
    jsr z_read_word_table_hl        ; 2:873D call read_word_table_hl            HL = 방향별 속도 표
z_L_8740:
    jsr z_player_set_velocity_from_dir ; 2:8740 call player_set_velocity_from_dir  vx, vy를 정함
    jsr z_player_integrate_position ; 2:8743 call player_integrate_position     위치에 속도와 외력을 더함
    jsr z_player_terrain_collide    ; 2:8746 call player_terrain_collide        벽 처리, 지형 속성을 다시 읽음
    ldx #<(d_anim_swim)             ; 2:8749 ld hl,anim_swim                    헤엄 그림 목록
    stx zL0
    ldx #>(d_anim_swim)
    stx zH0
    ldx #$05                        ; 2:874C ld c,005h                          그림마다 5틱
    stx zC0
    jsr z_player_anim_tick          ; 2:874E call player_anim_tick
    lda g_player_terrain            ; 2:8751 ld a,(g_player_terrain)
    eor #$28                        ; 2:8754 xor 028h                           2xh면 상위 4비트가 0이 됨
    and #$F0                        ; 2:8756 and 0f0h
    bne r2_8758                     ; 2:8758 ret z                              아직 물속
    rts
r2_8758:
    stz zL0                         ; 2:8759 ld hl,00000h                       상태 0(걷기), 단계 0
    stz zH0
    jmp z_player_set_state          ; 2:875C jp player_set_state

; ---- player_st1_jump   원본 2:875F  (원본 파일 475Fh)
; 상태 1(점프): 단계(g_player_step)로 바로 뒤의 표를 골라 뛴다.
z_player_st1_jump:
    lda g_player_step               ; 2:875F ld a,(g_player_step)
    asl a                           ; 2:8762 call jump_inline_table             뒤따르는 표로 분기
    tax
    jmp (t_2_8762,x)

; ---- player_jump_st0_takeoff   원본 2:876D  (원본 파일 476Dh)
; 점프 단계 0: 속도와 그림을 정하고 단계를 올린 뒤 같은 틱에 공중 처리로 이어진다.
; 지형 속성 bit1이면 첫 호출이 상태를 0으로 되돌리지만 여기서 멈추지는 않는다.
; 그래서 소리와 첫 공중 처리는 실행되고, 다음 틱에 걷기로 돌아간다.
z_player_jump_st0_takeoff:
    jsr z_player_jump_cancel_on_attr_bit1 ; 2:876D call player_jump_cancel_on_attr_bit1 점프할 수 없는 지형이면 상태를 걷기로
    lda #$0B                        ; 2:8770 ld a,00bh                          0Bh = 점프 효과음
    jsr sound_request               ; 2:8772 call sound_request
    jsr z_player_read_direction     ; 2:8775 call player_read_direction         뛰는 순간의 방향이 끝까지 유지됨
    ldx #<(d_tbl_jump_velocity)     ; 2:8778 ld hl,tbl_jump_velocity            첫 워드 = 점프 속도 0540h, 이어서 방향별 vx, vy
    stx zL0
    ldx #>(d_tbl_jump_velocity)
    stx zH0
    jsr z_player_load_jump_velocity ; 2:877B call player_load_jump_velocity
    lda #$04                        ; 2:877E ld a,004h                          4 = 그림 프레임
    sta g_player_anim_frame         ; 2:8780 ld (g_player_anim_frame),a
    cla                             ; 2:8783 xor a
    sta g_player_anim_index         ; 2:8784 ld (g_player_anim_index),a         그림 목록의 처음부터
    inc a                           ; 2:8787 inc a
    sta g_player_anim_timer         ; 2:8788 ld (g_player_anim_timer),a         다음 갱신 때 바로 다음 그림
    jsr z_player_next_substate      ; 2:878B call player_next_substate          단계 1(공중)

; ---- player_jump_st1_airborne   원본 2:878E  (원본 파일 478Eh)
; 점프 단계 1: 중력을 적용하며 움직이다가 높이가 0 아래로 내려가면 착지 단계로 간다.
z_player_jump_st1_airborne:
    jsr z_player_add_scroll_to_y    ; 2:878E call player_add_scroll_to_y        스크롤된 틱이면 Y를 1 내려 지형을 따라감
    jsr z_player_anim_jump          ; 2:8791 call player_anim_jump
    jsr z_player_apply_jump_gravity ; 2:8794 call player_apply_jump_gravity     점프 속도를 줄이고 높이와 X, Y를 갱신
    jsr z_player_terrain_collide    ; 2:8797 call player_terrain_collide        벽이면 되돌림. 못 되돌리면 g_player_stuck
    lda g_player_height             ; 2:879A ld a,(g_player_height)             높이 정수부
                                    ; 2:879D or a
    bmi r2_879E                     ; 2:879E ret p                              아직 0 이상이면 공중
    rts
r2_879E:
    jsr z_cond_player_drawn_in      ; 2:879F call cond_player_drawn_in          zero = 끌려갈 조건 (E810h = 40h)
    bne *+5                         ; 2:87A2 jp z,player_enter_drawn_in         상태 3으로
    jmp z_player_enter_drawn_in
    jsr z_player_clear_jump_height  ; 2:87A5 call player_clear_jump_height      높이와 점프 속도를 0으로
    bra z_player_next_substate      ; 2:87A8 jr player_next_substate            단계 2(착지)

; ---- player_jump_st2_touchdown   원본 2:87AA  (원본 파일 47AAh)
; 점프 단계 2: 착지한 첫 틱. 점프할 때의 vx, vy로 한 번 더 움직이고 단계 3으로 간다.
z_player_jump_st2_touchdown:
    jsr z_player_add_scroll_to_y    ; 2:87AA call player_add_scroll_to_y        스크롤된 틱이면 Y를 1 내림
    lda #$01                        ; 2:87AD ld a,001h
    sta g_player_delay              ; 2:87AF ld (g_player_delay),a              쓰기만 하며 점프의 다음 단계는 이 값을 보지 않음
    jsr z_player_integrate_position ; 2:87B2 call player_integrate_position     남은 속도로 한 번 더 이동
    jsr z_player_terrain_collide    ; 2:87B5 call player_terrain_collide
    bra z_player_next_substate      ; 2:87B8 jr player_next_substate            단계 3

; ---- player_jump_st3_land_result   원본 2:87BA  (원본 파일 47BAh)
; 점프 단계 3: 내린 곳에 따라 다음 상태를 정한다. 땅은 걷기, 물은 헤엄, 벽 속이면 사망.
z_player_jump_st3_land_result:
    jsr z_player_add_scroll_to_y    ; 2:87BA call player_add_scroll_to_y        스크롤된 틱이면 Y를 1 내림
    lda #$01                        ; 2:87BD ld a,001h
    sta g_player_anim_timer         ; 2:87BF ld (g_player_anim_timer),a         다음 갱신 때 바로 그림을 바꿈
    lda #$01                        ; 2:87C2 ld a,001h
    sta g_player_anim_index         ; 2:87C4 ld (g_player_anim_index),a         목록의 첫 그림부터
    jsr z_player_integrate_position ; 2:87C7 call player_integrate_position     한 번 더 이동
    jsr z_player_terrain_collide    ; 2:87CA call player_terrain_collide        g_player_terrain도 다시 읽음
    lda g_player_stuck              ; 2:87CD ld a,(g_player_stuck)              점프 중 벽에 끼였는가
                                    ; 2:87D0 or a
    bne z_L_87F4                    ; 2:87D1 jr nz,L_87F4                       끼였으면 사망
    lda g_player_terrain            ; 2:87D3 ld a,(g_player_terrain)
    cmp #$28                        ; 2:87D6 cp 028h                            28h = 깊은 물
    beq z_L_87E9                    ; 2:87D8 jr z,L_87E9
    cmp #$20                        ; 2:87DA cp 020h                            20h = 얕은 물
    beq z_L_87E9                    ; 2:87DC jr z,L_87E9
    lda #$0D                        ; 2:87DE ld a,00dh                          0Dh = 착지 효과음
    jsr sound_request               ; 2:87E0 call sound_request
    stz zL0                         ; 2:87E3 ld hl,00000h                       상태 0(걷기), 단계 0
    stz zH0
    bra z_player_set_state          ; 2:87E6 jp player_set_state

; 물에 내렸을 때.
z_L_87E9:
    lda #$0C                        ; 2:87E9 ld a,00ch                          0Ch = 물에 들어가는 효과음
    jsr sound_request               ; 2:87EB call sound_request
    ldx #<$0004                     ; 2:87EE ld hl,00004h                       상태 4(헤엄), 단계 0
    stx zL0
    stz zH0
    bra z_player_set_state          ; 2:87F1 jp player_set_state

; 벽에 끼인 채 내렸을 때.
z_L_87F4:
    ldx #<$0002                     ; 2:87F4 ld hl,00002h                       상태 2(사망), 단계 0
    stx zL0
    stz zH0
    bra z_player_set_state          ; 2:87F7 jp player_set_state

; ---- player_next_substate   원본 2:87FA  (원본 파일 47FAh)
; 플레이어 상태 안의 단계를 1 올린다. 파괴: HL, F
z_player_next_substate:
    ldx #<g_player_step             ; 2:87FA ld hl,g_player_step                g_player_state 바로 다음 바이트
    stx zL0
    ldx #>g_player_step
    stx zH0
    lda (zHL0)                      ; 2:87FD inc (hl)
    inc a
    sta (zHL0)
    rts                             ; 2:87FE ret

; ---- player_set_state   원본 2:87FF  (원본 파일 47FFh)
; 플레이어 상태와 단계를 함께 바꾼다. 입력: L = 상태, H = 단계.
z_player_set_state:
    ldx zL0                         ; 2:87FF ld (g_player_state),hl             워드로 써서 g_player_step까지 바꿈
    stx g_player_state
    ldx zH0
    stx g_player_state+1
    rts                             ; 2:8802 ret

; ---- player_st2_death   원본 2:8803  (원본 파일 4803h)
; 상태 2(사망) 단계 0: 재시작 위치를 정하고 사망 연출을 시작한다. 단계 1은 player_death_wait에 있다.
z_player_st2_death:
    lda g_player_step               ; 2:8803 ld a,(g_player_step)
    dec a                           ; 2:8806 dec a                              단계 1인가
    beq z_player_death_wait         ; 2:8807 jp z,player_death_wait             이미 시작했으면 연출 계속
    cla                             ; 2:880A xor a
    sta g_player_stuck              ; 2:880B ld (g_player_stuck),a              벽에 끼임 표시 해제
    jsr z_player_set_restart_after_death ; 2:880E call player_set_restart_after_death 재시작할 지역과 좌표를 기록
    cla                             ; 2:8811 xor a
    sta g_snd_resume_req            ; 2:8812 ld (g_snd_resume_req),a            저장한 음악을 되살리지 않음
    sta g_snd_save_lock             ; 2:8815 ld (g_snd_save_lock),a             채널 저장 잠금 해제
    sta g_player_anim_index         ; 2:8818 ld (g_player_anim_index),a         사망 그림 목록의 처음부터
    inc a                           ; 2:881B inc a
    sta g_player_anim_timer         ; 2:881C ld (g_player_anim_timer),a         다음 갱신 때 바로 다음 그림
    lda #$5A                        ; 2:881F ld a,05ah                          90틱
    sta g_player_death_timer        ; 2:8821 ld (g_player_death_timer),a
    jsr z_player_next_substate      ; 2:8824 call player_next_substate          단계 1
    lda #$6A                        ; 2:8827 ld a,06ah                          6Ah = 사망 음악
    jmp sound_request_filtered      ; 2:8829 jp sound_request_filtered

; 상태 2(사망) 단계 1: 사망 그림을 넘기며 90틱을 기다린 뒤 플레이를 끝낸다.
z_player_death_wait:
    jsr z_player_anim_death         ; 2:889E call player_anim_death             땅과 물에서 다른 그림 목록을 씀
    ldx #<g_player_death_timer      ; 2:88A1 ld hl,g_player_death_timer         사망 연출 카운터
    stx zL0
    ldx #>g_player_death_timer
    stx zH0
    lda (zHL0)                      ; 2:88A4 dec (hl)
    dec a
    sta (zHL0)
    beq r2_88A5                     ; 2:88A5 ret nz                             아직 연출 중
    rts
r2_88A5:
    cla                             ; 2:88A6 xor a
    sta g_play_active               ; 2:88A7 ld (g_play_active),a               0 = 플레이 종료. 메인 쪽이 잔기 처리로 넘어감
    rts                             ; 2:88AA ret

; 상태 3(지형에 끌려감)으로 들어간다. 걷기와 점프에서 cond_player_drawn_in이 zero일 때 온다.
; 그 조건은 E810h = 40h인데, 일부러 40h를 쓰는 코드를 찾지 못했다. 실제로 일어나는지는 미확인.
; X 속도만 0으로 하고 Y 속도(g_player_vy)는 남긴다.
z_player_enter_drawn_in:
    lda #$01                        ; 2:88AD ld a,001h
    sta g_player_delay              ; 2:88AF ld (g_player_delay),a              지연 카운터 (단계 2에서 0Ah로 다시 정함)
    sta g_weapon_flag_c841          ; 2:88B2 ld (g_weapon_flag_c841),a          쓰기만 하는 바이트
    stz zL0                         ; 2:88B5 ld hl,00000h
    stz zH0
    ldx zL0                         ; 2:88B8 ld (g_player_vx),hl                옆으로는 움직이지 않음
    stx g_player_vx
    ldx zH0
    stx g_player_vx+1
    ldx #$03                        ; 2:88BB ld l,003h                          L = 상태 3, H = 단계 0
    stx zL0
    cla                             ; 2:88BD xor a
    sta g_player_anim_index         ; 2:88BE ld (g_player_anim_index),a         그림 목록의 처음부터
    inc a                           ; 2:88C1 inc a
    sta g_player_anim_timer         ; 2:88C2 ld (g_player_anim_timer),a         다음 갱신 때 바로 다음 그림
    jsr z_player_set_state          ; 2:88C5 call player_set_state
    rts                             ; 2:88C8 ret

; ---- player_st3_drawn_in   원본 2:88C9  (원본 파일 48C9h)
; 상태 3(지형에 끌려감). 단계 0 떨어짐, 1 몸이 아래부터 가려짐, 2 대기 뒤 관문 0으로 이동.
; 단계 0: 지형 속성 40h 위에 있는 동안 그리는 위치를 아래로 내린다.
z_player_st3_drawn_in:
    lda g_player_step               ; 2:88C9 ld a,(g_player_step)
    dec a                           ; 2:88CC dec a                              단계 1이면 zero, 2 이상이면 양수
    beq z_L_8906                    ; 2:88CD jr z,L_8906                        단계 1로
    bmi *+5                         ; 2:88CF jp p,L_894C                        단계 2로
    jmp z_L_894C
    jsr z_player_anim_drawn_in      ; 2:88D2 call player_anim_drawn_in
    ldx g_player_vz                 ; 2:88D5 ld hl,(g_player_vz)
    stx zL0
    ldx g_player_vz+1
    stx zH0
    ldx #<$FAC0                     ; 2:88D8 ld de,0fac0h                       낙하 속도 한계 -0540h (-5.25)
    stx zE0
    ldx #>$FAC0
    stx zD0
    jsr z_cp_hl_de                  ; 2:88DB call cp_hl_de                      부호 없는 비교
    bcc z_L_88E1                    ; 2:88DE jr nc,L_88E1                       FAC0h 이상이면 그대로
    ldx zE0                         ; 2:88E0 ex de,hl                           작으면(양수도 포함) FAC0h로. 낙하 속도의 한계가 된다
    stx zL0
    ldx zD0
    stx zH0

; 떨어지는 속도로 높이를 줄여 화면에서 내려가게 한다.
z_L_88E1:
    ldx zL0                         ; 2:88E1 ld (g_player_vz),hl
    stx g_player_vz
    ldx zH0
    stx g_player_vz+1
    jsr z_player_apply_jump_gravity ; 2:88E4 call player_apply_jump_gravity     높이가 음수로 커져 그리는 Y가 내려감
    jsr z_player_update_screen_pos  ; 2:88E7 call player_update_screen_pos      그리는 X, Y 계산
    lda g_player_draw_x             ; 2:88EA ld a,(g_player_draw_x)
    sta zD0                         ; 2:88ED ld d,a                             D = 그리는 X
    lda g_player_draw_y             ; 2:88EE ld a,(g_player_draw_y)
    sta g_player_drag_y             ; 2:88F1 ld (g_player_drag_y),a             단계 1에서 고정할 Y
    cmp #$F1                        ; 2:88F4 cp 0f1h                            화면 아래를 벗어났으면
    bcc *+5                         ; 2:88F6 jp nc,player_next_substate         단계 1로
    jmp z_player_next_substate
    clc                             ; 2:88F9 add a,008h                         8픽셀 아래의 지형을 본다
    adc #$08
    sta zE0                         ; 2:88FB ld e,a
    jsr z_terrain_solid_at          ; 2:88FC call terrain_solid_at              D = 지형 속성
    lda zD0                         ; 2:88FF ld a,d
    cmp #$40                        ; 2:8900 cp 040h                            40h = 끌어들이는 지형
    bne r2_8902                     ; 2:8902 ret z                              아직 그 위면 계속 떨어짐
    rts
r2_8902:
    jmp z_player_next_substate      ; 2:8903 jp player_next_substate            가장자리에 닿으면 단계 1

; 단계 1: 그리는 Y는 고정하고, 더 내려간 깊이에 따라 세 가지 그림으로 바꾼다.
; 깊이 0~4는 14h, 5~9는 18h, 0Ah~0Eh는 1Ch, 0Fh 이상이면 숨기고 단계 2로 간다.
z_L_8906:
    jsr z_player_apply_jump_gravity ; 2:8906 call player_apply_jump_gravity     보이지 않는 높이는 계속 내려감
    jsr z_player_update_screen_pos  ; 2:8909 call player_update_screen_pos
    lda g_player_drag_y             ; 2:890C ld a,(g_player_drag_y)             단계 0에서 멈춘 Y
    sta zD0                         ; 2:890F ld d,a
    lda g_player_draw_y             ; 2:8910 ld a,(g_player_draw_y)
    sec                             ; 2:8913 sub d                              멈춘 뒤 내려간 깊이
    sbc zD0
    cmp #$05                        ; 2:8914 cp 005h                            깊이 0~4
    bcs z_L_891C                    ; 2:8916 jr nc,L_891C
    ldx #$14                        ; 2:8918 ld c,014h                          첫 번째 그림
    stx zC0
    bra z_L_893C                    ; 2:891A jr L_893C

; 깊이 5~9인지 본다.
z_L_891C:
    cmp #$0A                        ; 2:891C cp 00ah                            깊이 5~9
    bcs z_L_8924                    ; 2:891E jr nc,L_8924
    ldx #$18                        ; 2:8920 ld c,018h                          두 번째 그림
    stx zC0
    bra z_L_893C                    ; 2:8922 jr L_893C

; 깊이 0Ah~0Eh인지 본다.
z_L_8924:
    cmp #$0F                        ; 2:8924 cp 00fh                            깊이 0Ah~0Eh
    bcs z_L_892C                    ; 2:8926 jr nc,L_892C
    ldx #$1C                        ; 2:8928 ld c,01ch                          세 번째 그림
    stx zC0
    bra z_L_893C                    ; 2:892A jr L_893C

; 완전히 들어감: 화면 밖으로 숨기고 10틱 대기를 건다.
z_L_892C:
    lda #$F0                        ; 2:892C ld a,0f0h                          화면 아래 바깥
    sta g_player_draw_y             ; 2:892E ld (g_player_draw_y),a
    lda #$02                        ; 2:8931 ld a,002h                          단계 2
    sta g_player_step               ; 2:8933 ld (g_player_step),a
    lda #$0A                        ; 2:8936 ld a,00ah                          10틱
    sta g_player_delay              ; 2:8938 ld (g_player_delay),a
    rts                             ; 2:893B ret

; 그리는 Y를 고정하고, 목표 그림 C보다 앞선 그림이면 C로 바꾼다.
z_L_893C:
    lda zD0                         ; 2:893C ld a,d                             D = 단계 0에서 멈춘 Y
    sta g_player_draw_y             ; 2:893D ld (g_player_draw_y),a
    lda g_player_anim_frame         ; 2:8940 ld a,(g_player_anim_frame)
    and #$7E                        ; 2:8943 and 07eh                           bit0(패턴 전송 완료 표시)을 뺀 프레임 번호
    cmp zC0                         ; 2:8945 cp c
    bcc r2_8946                     ; 2:8946 ret nc                             이미 그 그림이거나 더 뒤의 그림
    rts
r2_8946:
    lda zC0                         ; 2:8947 ld a,c
    sta g_player_anim_frame         ; 2:8948 ld (g_player_anim_frame),a         새 그림. bit0 = 0이라 패턴을 다시 전송
    rts                             ; 2:894B ret

; 단계 2: 10틱 뒤 현재 위치를 돌아올 위치로 기록하고 관문 0의 목적지(지역 14h)로 옮긴다.
z_L_894C:
    jsr z_player_delay_tick         ; 2:894C call player_delay_tick             zero = 대기 끝
    beq r2_894F                     ; 2:894F ret nz
    rts
r2_894F:
    jsr z_player_save_return_record ; 2:8950 call player_save_return_record     g_return_*에 지역, 스크롤 위치, 좌표를 기록
    cla                             ; 2:8953 ld a,000h                          관문 0
    jsr z_gate_warp_by_index        ; 2:8955 call gate_warp_by_index            지역 변경 요청
    lda g_stage                     ; 2:8958 ld a,(g_stage)
    cmp #$08                        ; 2:895B cp 008h                            스테이지 번호는 1~6이라 8이 되는 경우를 찾지 못함
    stz zL0                         ; 2:895D ld hl,00000h                       상태 0(걷기), 단계 0
    stz zH0
    bne z_L_8964                    ; 2:8960 jr nz,L_8964
    inc zL0                         ; 2:8962 inc l                              스테이지 8이면 상태 2(사망)
    inc zL0                         ; 2:8963 inc l

; 정한 상태로 바꾸고 끝낸다.
z_L_8964:
    jmp z_player_set_state          ; 2:8964 jp player_set_state

; ---- player_shot15_init_then_move   원본 2:91C2  (원본 파일 51C2h)
; 무기 6(広)의 탄. 첫 틱에 발사 순번으로 속도를 정하고, 다음 틱부터 player_shot_move_xy로 움직인다.
; 입력: IX = 탄 칸. 첫 틱에는 움직이지 않는다.
z_player_shot15_init_then_move:
    ldy #$01                        ; 2:91C2 ld a,(ix+001h)                     +1 = 속도를 정했는지
    lda (zIX),y
                                    ; 2:91C5 or a
    bne z_player_shot_move_xy       ; 2:91C6 jr nz,player_shot_move_xy          이미 정했으면 이동
    lda g_weapon6_angle             ; 2:91C8 ld a,(g_weapon6_angle)             발사 순번
    and #$07                        ; 2:91CB and 007h                           8가지 방향
    asl a                           ; 2:91CD add a,a                            항목이 4바이트라 워드 색인으로 2배
    ldx #<(d_tbl_shot6_speed)       ; 2:91CE ld de,tbl_shot6_speed              순번별 속도 표
    stx zE0
    ldx #>(d_tbl_shot6_speed)
    stx zD0
    jsr z_read_word_table_de        ; 2:91D1 call read_word_table_de            DE = vy, HL = vy의 상위 바이트 주소
    ldy #$06                        ; 2:91D4 ld (ix+006h),e                     +6, +7 = y 속도
    lda zE0
    sta (zIX),y
    ldy #$07                        ; 2:91D7 ld (ix+007h),d
    lda zD0
    sta (zIX),y
    inc zL0                         ; 2:91DA inc hl                             이어지는 vx 워드
    bne m2_91DA
    inc zH0
m2_91DA:
    lda (zHL0)                      ; 2:91DB ld e,(hl)
    sta zE0
    inc zL0                         ; 2:91DC inc hl
    bne m2_91DC
    inc zH0
m2_91DC:
    lda (zHL0)                      ; 2:91DD ld d,(hl)
    sta zD0
    ldy #$08                        ; 2:91DE ld (ix+008h),e                     +8, +9 = x 속도
    lda zE0
    sta (zIX),y
    ldy #$09                        ; 2:91E1 ld (ix+009h),d
    lda zD0
    sta (zIX),y
    ldy #$01                        ; 2:91E4 inc (ix+001h)                      속도를 정했다는 표시
    lda (zIX),y
    inc a
    sta (zIX),y
    rmb0 zXP                        ; 2:91E7 ret
    rts

; ---- player_shot_move_stop_vx_at_wall   원본 2:91E8  (원본 파일 51E8h)
; 무기 3(散)의 좌우 탄. 이동한 뒤 두 틱 앞이 벽이면 x 속도를 0으로 해 벽을 따라 곧게 날게 한다.
z_player_shot_move_stop_vx_at_wall:
    jsr z_player_shot_move_xy       ; 2:91E8 call player_shot_move_xy           DE = 새 y, BC = y 속도로 돌아온다
    jmp z_L_921E_x                  ; 2:91EB jr L_921E

; ---- player_shot_move_xy   원본 2:91ED  (원본 파일 51EDh)
; 탄을 x, y 속도로 옮긴다. 옮기기 전에 지금 자리의 지형(부서지는 타일, 벽)을 처리한다.
; 입력: IX = 탄 칸, 보조 HL = 탄 칸. 출력: DE = 새 y, BC = y 속도, g_scratch = 새 x, E802h = x 속도,
; E804h = x 속도 칸의 주소. E806h의 옛 x는 이 뱅크에서 읽는 곳이 없다.
z_player_shot_move_xy:
                                    ; 2:91ED exx                                HL = 탄 칸
    ldx zH1                         ; 2:91EE push hl
    phx
    ldx zL1
    phx
    jsr z_player_shot_terrain_interact_x ; 2:91EF call player_shot_terrain_interact  부서지는 타일과 벽 처리
    plx                             ; 2:91F2 pop hl
    stx zL1
    plx
    stx zH1
    inc zL1                         ; 2:91F3 inc l                              +4로
    inc zL1                         ; 2:91F4 inc l
    inc zL1                         ; 2:91F5 inc l
    inc zL1                         ; 2:91F6 inc l
    lda (zHL1)                      ; 2:91F7 ld e,(hl)                          DE = 현재 x (8.8)
    sta zE1
    inc zL1                         ; 2:91F8 inc l
    lda (zHL1)                      ; 2:91F9 ld d,(hl)                          DE의 상위 = x 정수부
    sta zD1
    inc zL1                         ; 2:91FA inc l                              +8로
    inc zL1                         ; 2:91FB inc l
    inc zL1                         ; 2:91FC inc l
    ldx zL1                         ; 2:91FD ld (0e804h),hl                     x 속도 칸의 주소를 보관
    stx g_scratch+4
    ldx zH1
    stx g_scratch+4+1
    ldx zE1                         ; 2:9200 ld (0e806h),de
    stx g_scratch+6
    ldx zD1
    stx g_scratch+6+1
    lda (zHL1)                      ; 2:9204 ld c,(hl)                          BC = x 속도
    sta zC1
    inc zL1                         ; 2:9205 inc l
    lda (zHL1)                      ; 2:9206 ld b,(hl)
    sta zB1
    ldx zL1                         ; 2:9207 ex de,hl
    ldy zE1
    stx zE1
    sty zL1
    ldx zH1
    ldy zD1
    stx zD1
    sty zH1
    clc                             ; 2:9208 add hl,bc                          새 x = x + x 속도
    lda zL1
    adc zC1
    sta zL1
    lda zH1
    adc zB1
    sta zH1
    ldx zL1                         ; 2:9209 ex de,hl
    ldy zE1
    stx zE1
    sty zL1
    ldx zH1
    ldy zD1
    stx zD1
    sty zH1
    dec zL1                         ; 2:920A dec l                              +5로 되돌아감
    dec zL1                         ; 2:920B dec l
    dec zL1                         ; 2:920C dec l
    dec zL1                         ; 2:920D dec l
    lda zD1                         ; 2:920E ld (hl),d                          새 x 저장
    sta (zHL1)
    dec zL1                         ; 2:920F dec l
    lda zE1                         ; 2:9210 ld (hl),e
    sta (zHL1)
    dec zL1                         ; 2:9211 dec l                              +2로
    dec zL1                         ; 2:9212 dec l
    ldx zE1                         ; 2:9213 ld (g_scratch),de                  새 x
    stx g_scratch
    ldx zD1
    stx g_scratch+1
    ldx zC1                         ; 2:9217 ld (0e802h),bc                     x 속도
    stx g_scratch+2
    ldx zB1
    stx g_scratch+2+1
    bra z_player_shot_add_y_velocity_x ; 2:921B jp player_shot_add_y_velocity      y 속도를 더하고 복귀

; 散의 좌우 탄: 두 틱 뒤의 자리에 벽이 있으면 x 속도를 지운다.
; 입력: DE = 새 y, BC = y 속도, 임시 영역 = 새 x와 x 속도.
z_L_921E_x:
    ldx zB1                         ; 2:921E ld h,b
    stx zH1
    ldx zC1                         ; 2:921F ld l,c
    stx zL1
    asl zL1                         ; 2:9220 add hl,hl                          y 속도의 두 배
    rol zH1
    clc                             ; 2:9221 add hl,de                          두 틱 뒤의 y
    lda zL1
    adc zE1
    lda zH1
    adc zD1
    sta zH1
    lda zH1                         ; 2:9222 ld a,h
    clc                             ; 2:9223 add a,008h                         그보다 8픽셀 아래를 본다
    adc #$08
    ldx g_scratch                   ; 2:9225 ld de,(g_scratch)                  새 x
    stx zE1
    ldx g_scratch+1
    stx zD1
    ldx g_scratch+2                 ; 2:9229 ld hl,(0e802h)                     x 속도
    stx zL1
    ldx g_scratch+2+1
    stx zH1
    asl zL1                         ; 2:922C add hl,hl                          x 속도의 두 배
    rol zH1
    clc                             ; 2:922D add hl,de                          두 틱 뒤의 x
    sax
    lda zL1
    adc zE1
    lda zH1
    adc zD1
    sta zH1
    sax
    ldx zH1                         ; 2:922E ld d,h                             D = 검사할 x
    stx zD1
    sta zE1                         ; 2:922F ld e,a                             E = 검사할 y
    jsr z_terrain_shot_block_at_x   ; 2:9230 call terrain_shot_block_at         carry = 탄을 막는 지형 (속성 bit2)
    bcs r2_9233                     ; 2:9233 ret nc                             막지 않으면 그대로
    smb0 zXP
    rts
r2_9233:
    ldx g_scratch+4                 ; 2:9234 ld hl,(0e804h)                     +8 = x 속도 칸
    stx zL1
    ldx g_scratch+4+1
    stx zH1
    cla                             ; 2:9237 xor a
    sta (zHL1)                      ; 2:9238 ld (hl),a                          x 속도를 0으로
    inc zL1                         ; 2:9239 inc l
    sta (zHL1)                      ; 2:923A ld (hl),a
    smb0 zXP                        ; 2:923B ret
    rts

; ---- player_shot_move_vertical   원본 2:923C  (원본 파일 523Ch)
; 탄을 y 속도로만 옮기고, 새 자리가 탄을 막는 지형이면 없앤다(bit6 탄은 예외).
; 입력: IX = 탄 칸, 보조 HL = 탄 칸. 타입 1이 쓰고, 타입 2~4와 8도 먼저 부른다.
z_player_shot_move_vertical:
                                    ; 2:923C exx                                HL = 탄 칸
    inc zL1                         ; 2:923D inc l                              +2로
    inc zL1                         ; 2:923E inc l
    jsr z_player_shot_add_y_velocity_x ; 2:923F call player_shot_add_y_velocity
    jmp z_L_927E_x                  ; 2:9242 jr L_927E                          지형 검사

; ---- player_shot_add_y_velocity   원본 2:9244  (원본 파일 5244h)
; 탄의 y에 y 속도를 더한다 (8.8).
; 입력: HL = 탄 칸 + 2. 출력: DE = 새 y, BC = y 속도, HL = 처음 값. 파괴: F.
z_player_shot_add_y_velocity_x:
    lda (zHL1)                      ; 2:9244 ld e,(hl)                          DE = 현재 y (8.8)
    sta zE1
    inc zL1                         ; 2:9245 inc l
    lda (zHL1)                      ; 2:9246 ld d,(hl)
    sta zD1
    inc zL1                         ; 2:9247 inc l                              +6으로
    inc zL1                         ; 2:9248 inc l
    inc zL1                         ; 2:9249 inc l
    lda (zHL1)                      ; 2:924A ld c,(hl)                          BC = y 속도
    sta zC1
    inc zL1                         ; 2:924B inc l
    lda (zHL1)                      ; 2:924C ld b,(hl)                          상위 바이트
    sta zB1
    ldx zL1                         ; 2:924D ex de,hl
    ldy zE1
    stx zE1
    sty zL1
    ldx zH1
    ldy zD1
    stx zD1
    sty zH1
    clc                             ; 2:924E add hl,bc                          새 y = y + y 속도
    lda zL1
    adc zC1
    sta zL1
    lda zH1
    adc zB1
    sta zH1
    ldx zL1                         ; 2:924F ex de,hl
    ldy zE1
    stx zE1
    sty zL1
    ldx zH1
    ldy zD1
    stx zD1
    sty zH1
    dec zL1                         ; 2:9250 dec l                              +3으로 되돌아감
    dec zL1                         ; 2:9251 dec l
    dec zL1                         ; 2:9252 dec l
    dec zL1                         ; 2:9253 dec l
    lda zD1                         ; 2:9254 ld (hl),d                          새 y 저장
    sta (zHL1)
    dec zL1                         ; 2:9255 dec l
    lda zE1                         ; 2:9256 ld (hl),e
    sta (zHL1)
    smb0 zXP                        ; 2:9257 ret
    rts

; ---- player_shot_orbit_player   원본 2:9258  (원본 파일 5258h)
; 무기 4(円)의 회전 탄. 매 틱 플레이어 주위 8자리를 차례로 돈다. 지형은 검사하지 않는다.
; 입력: IX = 탄 칸, 보조 HL = 탄 칸. 80h틱이 지나거나 수명이 끝나면 사라진다.
z_player_shot_orbit_player:
                                    ; 2:9258 exx                                HL = 탄 칸
    inc zL1                         ; 2:9259 inc l
    lda (zHL1)                      ; 2:925A inc (hl)                           +1 회전 카운터
    inc a
    sta (zHL1)
    lda (zHL1)                      ; 2:925B ld a,(hl)
    cmp #$80                        ; 2:925C cp 080h                            80h틱이 지났는가
    beq z_L_928D_x                  ; 2:925E jp z,L_928D                        지났으면 소멸
    and #$07                        ; 2:9261 and 007h                           8자리
    ldx zH1                         ; 2:9263 push hl
    phx
    ldx zL1
    phx
    ldx #<(d_tbl_shot_orbit_offset) ; 2:9264 ld de,tbl_shot_orbit_offset        8자리의 상대 좌표 표
    stx zE1
    ldx #>(d_tbl_shot_orbit_offset)
    stx zD1
    jsr z_read_word_table_de_x      ; 2:9267 call read_word_table_de            E = 상대 y, D = 상대 x
    plx                             ; 2:926A pop hl
    stx zL1
    plx
    stx zH1
    inc zL1                         ; 2:926B inc l                              +3 = y로
    inc zL1                         ; 2:926C inc l
    lda g_player_draw_y             ; 2:926D ld a,(g_player_draw_y)
    clc                             ; 2:9270 add a,e                            플레이어를 그린 y + 상대 y
    adc zE1
    clc                             ; 2:9271 add a,0fch                         4픽셀 위로 보정
    adc #$FC
    sta (zHL1)                      ; 2:9273 ld (hl),a                          새 y
                                    ; 2:9274 ld e,a
    inc zL1                         ; 2:9275 inc l                              +5 = x로
    inc zL1                         ; 2:9276 inc l
    lda g_player_draw_x             ; 2:9277 ld a,(g_player_draw_x)
    clc                             ; 2:927A add a,d                            플레이어를 그린 x + 상대 x
    adc zD1
    sta (zHL1)                      ; 2:927B ld (hl),a                          새 x
                                    ; 2:927C ld d,a
    smb0 zXP                        ; 2:927D ret
    rts

; 새 자리의 지형이 탄을 막으면 없앤다. 점프 높이 7 이상에서 쏜 탄은 막히지 않는다.
z_L_927E_x:
    lda (zIX)                       ; 2:927E bit 6,(ix+000h)                    bit6 = 높은 곳에서 쏨 (소멸 대기 FFh도 해당)
    and #$40
    beq r2_9282                     ; 2:9282 ret nz
    smb0 zXP
    rts
r2_9282:
    ldy #$05                        ; 2:9283 ld d,(ix+005h)                     검사할 x (정수부)
    lda (zIX),y
    sta zD1
    ldy #$03                        ; 2:9286 ld e,(ix+003h)                     검사할 y (정수부)
    lda (zIX),y
    sta zE1
    jsr z_terrain_shot_block_at_x   ; 2:9289 call terrain_shot_block_at         탄을 막는 지형이면 carry (속성 bit2)
    bcs r2_928C                     ; 2:928C ret nc
    smb0 zXP
    rts
r2_928C:
z_L_928D_x:
    lda #$FF                        ; 2:928D ld (ix+000h),0ffh                  소멸 대기 표시
    sta (zIX)
    smb0 zXP                        ; 2:9291 ret
    rts

; ---- player_shot_move_vert_break_tiles   원본 2:9292  (원본 파일 5292h)
; 타입 2, 3, 4, 8: 위아래로 옮긴 뒤 아래로 이어져 부서지는 타일을 처리한다.
z_player_shot_move_vert_break_tiles:
    jsr z_player_shot_move_vertical ; 2:9292 call player_shot_move_vertical     벽에 막혀 소멸 표시가 되어도 아래 처리는 한다

; ---- player_shot_terrain_interact   원본 2:9295  (원본 파일 5295h)
; 탄이 있는 타일과 바로 아래 타일을 보고, 부서지는 지형을 다른 타일로 바꾼다.
; 아래 타일의 속성이 50h면 바꾸고, 탄 자리의 속성이 51h나 61h면 관통 횟수를 1 줄이고 바꾼다.
; 그 밖에 탄을 막는 지형(bit2)이면 탄을 없앤다(bit6 탄은 예외).
; 새 타일 번호 C440h, C442h는 쓰는 코드의 호출자를 찾지 못해 늘 0으로 보인다(추정).
; 입력: IX = 탄 칸. 파괴: 주·보조 AF, BC, DE, HL. 임시: E830h 좌표, E812h와 E814h {타일, 속성}.
z_player_shot_terrain_interact_x:
    ldy #$03                        ; 2:9295 ld a,(ix+003h)
    lda (zIX),y
    sta zE1                         ; 2:9298 ld e,a                             탄의 y
    ldy #$05                        ; 2:9299 ld a,(ix+005h)
    lda (zIX),y
    sta zD1                         ; 2:929C ld d,a                             탄의 x
    ldx zE1                         ; 2:929D ld (0e830h),de                     좌표 보관
    stx $3F30
    ldx zD1
    stx $3F30+1
    jsr z_screen_to_ring_addr_x     ; 2:92A1 call screen_to_ring_addr           HL = 링 버퍼에서 탄 자리의 타일
    lda (zHL1)                      ; 2:92A4 ld e,(hl)                          타일 번호
    sta zE1
; [이식] 지형 속성표 tbl_tile_attr의 상위 바이트를 새 자리로 바꿨다.
;        원본 2:92A5~92A6: ld d,0c9h
    ldx #>tbl_tile_attr             ; 2:92A5 ld d,hi(0C900h)
    stx zD1
    lda (zDE1)                      ; 2:92A7 ld a,(de)                          탄 자리의 속성
    sta zD1                         ; 2:92A8 ld d,a
    ldx zE1                         ; 2:92A9 ld (0e812h),de                     E812h = 타일, E813h = 속성
    stx g_scratch+18
    ldx zD1
    stx g_scratch+18+1
    ldx #<$0020                     ; 2:92AD ld de,00020h                       한 행 = 20h바이트
    stx zE1
    stz zD1
    clc                             ; 2:92B0 add hl,de
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
    rmb2 zH1                        ; 2:92B1 res 2,h                            링 버퍼 끝(E400h)을 넘으면 E000h로
    lda (zHL1)                      ; 2:92B3 ld e,(hl)                          바로 아래 타일
    sta zE1
; [이식] 지형 속성표 tbl_tile_attr의 상위 바이트를 새 자리로 바꿨다.
;        원본 2:92B4~92B5: ld d,0c9h
    ldx #>tbl_tile_attr             ; 2:92B4 ld d,hi(0C900h)
    stx zD1
    lda (zDE1)                      ; 2:92B6 ld a,(de)
    sta zD1                         ; 2:92B7 ld d,a
    ldx zE1                         ; 2:92B8 ld (0e814h),de                     E814h = 타일, E815h = 속성
    stx g_scratch+20
    ldx zD1
    stx g_scratch+20+1
    lda zD1                         ; 2:92BC ld a,d
    cmp #$50                        ; 2:92BD cp 050h                            아래가 50h: 51h 블록의 아래쪽으로 보임 (추정)
    bne z_L_92E6_x                  ; 2:92BF jr nz,L_92E6
    ldx $3F30                       ; 2:92C1 ld de,(0e830h)                     탄의 좌표
    stx zE1
    ldx $3F30+1
    stx zD1
    lda zE1                         ; 2:92C5 ld a,e
    clc                             ; 2:92C6 add a,008h                         8픽셀 아래의 좌표
    adc #$08
    sta zE1                         ; 2:92C8 ld e,a
    ldx zD1                         ; 2:92C9 push de
    phx
    ldx zE1
    phx
    lda g_break_tile_50             ; 2:92CA ld a,(g_break_tile_50)             대신 놓을 타일 번호
    jsr z_ring_set_tile_x           ; 2:92CD call ring_set_tile                 지도 버퍼의 타일 교체
    plx                             ; 2:92D0 pop de
    stx zE1
    plx
    stx zD1
    ldx #<$00B8                     ; 2:92D1 ld hl,000b8h                       원본 그림 (0, B8h)
    stx zL1
    stz zH1
    jsr r_reg                       ; 2:92D4 ld a,r                             R 레지스터를 난수로 쓴다
    lsr a                           ; 2:92D6 rrca
    bcs z_L_92DB_x                  ; 2:92D7 jr c,L_92DB                        bit0이 1이면 그대로
    smb3 zH1                        ; 2:92D9 set 3,h                            0이면 원본 x = 8 (두 그림 가운데 하나)
z_L_92DB_x:
    jsr z_screen_pos_align8_scrolled_x ; 2:92DB call screen_pos_align8_scrolled    화면의 타일 칸에 맞춘 대상 좌표
    lda #$01                        ; 2:92DE ld a,001h                          원본 페이지 1, 대상 페이지 0
    ldx #<$0808                     ; 2:92E0 ld bc,00808h                       크기 8x8
    stx zC1
    ldx #>$0808
    stx zB1
    jsr vdp_copy_rect_wrap_dy_x     ; 2:92E3 call vdp_copy_rect_wrap_dy         바뀐 타일을 화면에 그린다
z_L_92E6_x:
    lda g_scratch+19                ; 2:92E6 ld a,(0e813h)                      탄 자리의 속성
    cmp #$61                        ; 2:92E9 cp 061h                            61h = 부서지는 지형
    beq z_L_92F1_x                  ; 2:92EB jr z,L_92F1
    cmp #$51                        ; 2:92ED cp 051h                            51h = 부서지는 지형
    bne z_L_9314_x                  ; 2:92EF jr nz,L_9314                       둘 다 아니면 벽 검사로
z_L_92F1_x:
    ldy #$0A                        ; 2:92F1 dec (ix+00ah)                      +0Ah 관통 횟수
    lda (zIX),y
    dec a
    sta (zIX),y
    jsr z_player_shot_expire_if_negative_0a_x ; 2:92F4 call player_shot_expire_if_negative_0a 음수가 되면 탄 소멸
    lda g_break_tile_51             ; 2:92F7 ld a,(g_break_tile_51)             대신 놓을 타일 번호
    ldx $3F30                       ; 2:92FA ld de,(0e830h)
    stx zE1
    ldx $3F30+1
    stx zD1
    jsr z_ring_set_tile_x           ; 2:92FE call ring_set_tile                 탄이 사라져도 타일은 바꾼다
    ldx $3F30                       ; 2:9301 ld de,(0e830h)                     탄의 좌표
    stx zE1
    ldx $3F30+1
    stx zD1
    ldx #<$18B8                     ; 2:9305 ld hl,018b8h                       원본 그림 (18h, B8h)
    stx zL1
    ldx #>$18B8
    stx zH1
    jsr z_screen_pos_align8_scrolled_x ; 2:9308 call screen_pos_align8_scrolled    화면의 타일 칸에 맞춘 대상 좌표
    lda #$01                        ; 2:930B ld a,001h                          원본 페이지 1, 대상 페이지 0
    ldx #<$0808                     ; 2:930D ld bc,00808h                       크기 8x8
    stx zC1
    ldx #>$0808
    stx zB1
    jsr vdp_copy_rect_wrap_dy_x     ; 2:9310 call vdp_copy_rect_wrap_dy         바뀐 타일을 화면에 그린다
    smb0 zXP                        ; 2:9313 ret
    rts
z_L_9314_x:
    lda (zIX)                       ; 2:9314 bit 6,(ix+000h)                    높은 곳에서 쏜 탄은 벽을 무시
    and #$40
    beq r2_9318                     ; 2:9318 ret nz
    smb0 zXP
    rts
r2_9318:
    lda g_scratch+19                ; 2:9319 ld a,(0e813h)                      탄 자리의 속성
    lsr a                           ; 2:931C rrca                               세 번 돌려 bit2(탄을 막음)를 carry로
    bcc m2_931C
    ora #$80
m2_931C:
    lsr a                           ; 2:931D rrca
    bcc m2_931D
    ora #$80
m2_931D:
    lsr a                           ; 2:931E rrca
    bcs r2_931F                     ; 2:931F ret nc                             막지 않으면 끝
    smb0 zXP
    rts
r2_931F:
    bra z_L_9333_x                  ; 2:9320 jr L_9333                          탄 소멸

; 탄을 소멸 대기로 표시한다. 수명 끝, 벽 충돌도 이곳으로 온다.
z_L_9333_x:
    lda #$FF                        ; 2:9333 ld (ix+000h),0ffh                  FFh = 소멸 대기. 그리기 루틴이 칸을 비운다
    sta (zIX)
    smb0 zXP                        ; 2:9337 ret
    rts
