; =============================================================================================
; 뱅크 7 (OV_SYS): 구역에 들어갈 때의 초기화와 재시작
; game/main.s가 읽는 조각. 줄 끝 주석 = 원본 뱅크:주소, 원본 Z80 명령, 설명. 읽는 법은 README.md.
; =============================================================================================

.segment "OV_SYS"

; ---- reset_spawn_indices   원본 0:581B  (원본 파일 181Bh)
; 편대 목록과 객체 B 배치 목록의 색인을 0으로 한다. 파괴: A, HL. 호출: 57B8h의 점프 처리.
z_reset_spawn_indices:
    cla                             ; 0:581B xor a
    ldx #<g_formation_index         ; 0:581C ld hl,g_formation_index            편대 목록 색인
    stx zL0
    ldx #>g_formation_index
    stx zH0
    sta (zHL0)                      ; 0:581F ld (hl),a
    ldx #<g_spawn_index             ; 0:5820 ld hl,g_spawn_index                객체 B 배치 목록 색인
    stx zL0
    ldx #>g_spawn_index
    stx zH0
    sta (zHL0)                      ; 0:5823 ld (hl),a
    rts                             ; 0:5824 ret

; ---- clear_item_timers   원본 0:5D94  (원본 파일 1D94h)
; 아이템 효과 타이머 셋을 0으로 한다. 파괴: A, F. 호출: play_area_setup.
z_clear_item_timers:
    cla                             ; 0:5D94 xor a
    sta g_scroll_stop_timer         ; 0:5D95 ld (g_scroll_stop_timer),a         스크롤 정지
    sta g_invincible_timer          ; 0:5D98 ld (g_invincible_timer),a          무적
    sta g_ram_timer                 ; 0:5D9B ld (g_ram_timer),a                 몸통 공격
    rts                             ; 0:5D9E ret

; ---- set_default_scroll_speed   원본 0:5DE2  (원본 파일 1DE2h)
; 스크롤 속도를 기본값으로 한다. 파괴: HL. 호출: 지역 적재(5D49h).
; FF00h는 8.8로 -1.0이라 틱마다 한 픽셀씩 위로 진행한다.
z_set_default_scroll_speed:
    ldx #<$FF00                     ; 0:5DE2 ld hl,0ff00h                       8.8 고정소수점 -1.0
    stx zL0
    ldx #>$FF00
    stx zH0
    ldx zL0                         ; 0:5DE5 ld (g_scroll_speed),hl
    stx g_scroll_speed
    ldx zH0
    stx g_scroll_speed+1
    rts                             ; 0:5DE8 ret

; ---- clear_sat_buffer   원본 0:5DF1  (원본 파일 1DF1h)
; 스프라이트 속성 버퍼를 E0h로 채워 모두 화면 밖으로 보낸다. 파괴: BC, DE, HL.
; 80h바이트 버퍼보다 한 바이트 많은 E680h까지 쓴다. 호출: 지역 적재(5D49h).
z_clear_sat_buffer:
    ldx #<g_sprite_attrs            ; 0:5DF1 ld hl,g_sprite_attrs
    stx zL0
    ldx #>g_sprite_attrs
    stx zH0
    ldx #<g_sprite_attrs_x          ; 0:5DF4 ld de,g_sprite_attrs_x
    stx zE0
    ldx #>g_sprite_attrs_x
    stx zD0
    lda #$E0                        ; 0:5DF7 ld (hl),0e0h                       화면 밖의 Y값
    sta (zHL0)
    ldx #<$0080                     ; 0:5DF9 ld bc,00080h                       첫 바이트를 빼고 80h바이트
    stx zC0
    stz zB0
    jsr n_ldir0                     ; 0:5DFC ldir
    rts                             ; 0:5DFE ret

; ---- fill_zero_stride   원본 1:6150  (원본 파일 2150h)
; 일정한 간격으로 떨어진 바이트 B개를 0으로 지운다. 객체 배열의 첫 바이트(사용 표시)를 지우는 데 쓴다.
; 입력: HL = 시작, DE = 간격, B = 개수. 파괴: A, B, HL, F
; 호출: spawn_state_clear, 뱅크 2 player_init_from_restart_point
z_fill_zero_stride:
    cla                             ; 1:6150 xor a
z_L_6151:
    sta (zHL0)                      ; 1:6151 ld (hl),a                          현재 칸을 비운다
    clc                             ; 1:6152 add hl,de                          다음 칸
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
    dec zB0                         ; 1:6153 djnz L_6151
    bne z_L_6151
    rts                             ; 1:6155 ret

; ---- area_info_store   원본 1:65AE  (원본 파일 25AEh)
; 지역 정보를 전역 변수에 저장한다. area_info_lookup의 출력을 그대로 받는다.
; 입력: A = 열, D = 스테이지, E = 그룹. 파괴: A
; 호출: 뱅크 0 init_restart_point와 restart_area_from_stage_copy, demo_start, area_enter_after_gate 등
z_area_info_store:
    sta g_column                    ; 1:65AE ld (g_column),a                    열(0~2, 보스 구역은 3)
    lda zD0                         ; 1:65B1 ld a,d
    sta g_stage                     ; 1:65B2 ld (g_stage),a                     스테이지(1~6)
    sta g_stage_copy                ; 1:65B5 ld (g_stage_copy),a                화면 표시용 사본
    lda zE0                         ; 1:65B8 ld a,e
    sta g_area_group                ; 1:65B9 ld (g_area_group),a                타일·팔레트·음악을 고르는 그룹
    rts                             ; 1:65BC ret

; ---- area_info_lookup   원본 1:65BD  (원본 파일 25BDh)
; 지역 번호로 스테이지·그룹·열을 찾는다.
; 입력: A = 지역. 출력: D = 스테이지, E = 그룹, A = 열. 파괴: HL, F
z_area_info_lookup:
    ldx #<(d_tbl_area_info)         ; 1:65BD ld de,tbl_area_info
    stx zE0
    ldx #>(d_tbl_area_info)
    stx zD0
    sta zL0                         ; 1:65C0 ld l,a
    asl a                           ; 1:65C1 add a,a                            지역 x 2
    clc                             ; 1:65C2 add a,l                            지역 x 3
    adc zL0
    sta zL0                         ; 1:65C3 ld l,a
    stz zH0                         ; 1:65C4 ld h,000h
    clc                             ; 1:65C6 add hl,de                          HL = 표의 해당 항목
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    lda (zHL0)                      ; 1:65C7 ld d,(hl)                          +0 스테이지
    sta zD0
    inc zL0                         ; 1:65C8 inc hl
    bne m1_65C8
    inc zH0
m1_65C8:
    lda (zHL0)                      ; 1:65C9 ld e,(hl)                          +1 그룹
    sta zE0
    inc zL0                         ; 1:65CA inc hl
    bne m1_65CA
    inc zH0
m1_65CA:
    lda (zHL0)                      ; 1:65CB ld a,(hl)                          +2 열
    rts                             ; 1:65CC ret

; ---- play_latch_destroy_freeze_requests   원본 1:6654  (원본 파일 2654h)
; 플레이 틱마다 일괄 파괴와 스크롤 정지 요청을 받아 이번 틱의 상태 변수로 옮긴다.
; 출력: g_screen_clear_now, g_scroll_freeze, g_area_start_timer. 파괴: A, HL, F
; 호출: 뱅크 0 play_update, 뱅크 6 ending_update_objects
z_play_latch_destroy_freeze_requests:
    ldx #<g_area_start_timer        ; 1:6654 ld hl,g_area_start_timer           지역을 시작한 직후의 카운터(적재가 끝나면 2)
    stx zL0
    ldx #>g_area_start_timer
    stx zH0
    lda (zHL0)                      ; 1:6657 ld a,(hl)
                                    ; 1:6658 or a
    beq r1_6659                     ; 1:6659 call nz,area_start_timer_dec       0이 아니면 1 줄인다
    jsr z_area_start_timer_dec
r1_6659:
    cla                             ; 1:665C xor a
    sta g_screen_clear_now          ; 1:665D ld (g_screen_clear_now),a          지난 틱의 일괄 파괴를 끝낸다
    sta g_scroll_freeze             ; 1:6660 ld (g_scroll_freeze),a             지난 틱의 스크롤 정지를 푼다
    jsr z_mass_destroy_latch        ; 1:6663 call mass_destroy_latch            이번 틱에 일괄 파괴 요청이 있는가
    jsr z_scroll_freeze_latch       ; 1:6666 call scroll_freeze_latch           스크롤 정지 요청이 있는가
    rts                             ; 1:6669 ret

; ---- area_start_timer_dec   원본 1:666A  (원본 파일 266Ah)
; g_area_start_timer를 1 줄인다. 0이 아닌 동안 객체 B(얼굴·가면)가 플레이어 가까이에 있으면 없어진다.
; 입력: HL = 타이머 주소, A = 현재 값. 호출: play_latch_destroy_freeze_requests
z_area_start_timer_dec:
                                    ; 1:666A cp 001h                            결과를 쓰는 곳이 없는 비교
    lda (zHL0)                      ; 1:666C dec (hl)
    dec a
    sta (zHL0)
    rts                             ; 1:666D ret

; ---- mass_destroy_latch   원본 1:666E  (원본 파일 266Eh)
; 일괄 파괴 요청이 있으면 이번 한 틱만 유효한 g_screen_clear_now로 옮기고 효과음을 낸다.
; 호출: play_latch_destroy_freeze_requests. 파괴: A, HL, F
z_mass_destroy_latch:
    lda g_mass_destroy_req          ; 1:666E ld a,(g_mass_destroy_req)          아이템 02h 등이 켜는 요청
                                    ; 1:6671 or a
    bne r1_6672                     ; 1:6672 ret z                              요청이 없으면 끝
    rts
r1_6672:
    sta g_screen_clear_now          ; 1:6673 ld (g_screen_clear_now),a          이번 틱의 적 처리에 알린다
    cla                             ; 1:6676 xor a
    sta g_mass_destroy_req          ; 1:6677 ld (g_mass_destroy_req),a          요청은 한 번만 쓴다
    lda #$21                        ; 1:667A ld a,021h                          일괄 파괴 효과음
    jmp sound_request_filtered      ; 1:667C jp sound_request_filtered

; ---- scroll_freeze_latch   원본 1:667F  (원본 파일 267Fh)
; 스크롤 정지 요청이 있으면 이번 틱의 스크롤을 멈춘다. 요청 비트는 건 쪽이 지울 때까지 남는다.
; 호출: play_latch_destroy_freeze_requests. 파괴: A, F
z_scroll_freeze_latch:
    lda g_scroll_freeze_req         ; 1:667F ld a,(g_scroll_freeze_req)         bit0 보스, bit1 창 열림 등
                                    ; 1:6682 or a
    bne r1_6683                     ; 1:6683 ret z                              요청이 없으면 끝
    rts
r1_6683:
    sta g_scroll_freeze             ; 1:6684 ld (g_scroll_freeze),a             스크롤 갱신을 막는다
    cla                             ; 1:6687 xor a
    sta g_scroll_delta              ; 1:6688 ld (g_scroll_delta),a              이번 틱의 스크롤 이동량 = 0
    rts                             ; 1:668B ret

; ---- spawn_restore_window   원본 1:746E  (원본 파일 346Eh)
; 지역을 불러온 직후, 화면에 이미 들어와 있어야 할 객체 B를 되살린다.
; 위치를 33행 앞부터 현재까지 34번 진행하며, 한 행마다 배치 목록을 처음부터 훑고 객체를 8픽셀씩 내린다.
; 호출: stage_spawn_init. 파괴: 모든 주 레지스터
z_spawn_restore_window:
    ldx g_scroll_pos                ; 1:746E ld bc,(g_scroll_pos)               현재 스크롤 위치
    stx zC0
    ldx g_scroll_pos+1
    stx zB0
    ldx #<$FFDF                     ; 1:7472 ld hl,0ffdfh                       33행 앞 (-33)
    stx zL0
    ldx #>$FFDF
    stx zH0
    clc                             ; 1:7475 add hl,bc                          33행 앞의 위치
    lda zL0
    adc zC0
    sta zL0
    lda zH0
    adc zB0
    sta zH0
    jsr z_mod_192                   ; 1:7476 call mod_192                       0~191 범위로 맞춤 (지도는 192행에서 반복)
    ldx zH0                         ; 1:7479 ld b,h                             BC = 재생할 위치
    stx zB0
    ldx zL0                         ; 1:747A ld c,l
    stx zC0
    lda #$22                        ; 1:747B ld a,022h                          34행만큼 반복

; 재생 위치가 192에 이르면 0으로 되돌린다.
z_L_747D:
                                    ; 1:747D or a                               뺄셈을 위해 캐리를 지움
    ldx #<$00BF                     ; 1:747E ld hl,000bfh                       마지막 위치 191
    stx zL0
    stz zH0
    sec                             ; 1:7481 sbc hl,bc
    sax
    lda zL0
    sbc zC0
    lda zH0
    sbc zB0
    sax
    bcs z_L_748B                    ; 1:7483 jr nc,L_748B                       191 이하이면 그대로
    ldx #<$FF40                     ; 1:7485 ld hl,0ff40h                       한 바퀴인 192를 뺄 값
    stx zL0
    ldx #>$FF40
    stx zH0
    clc                             ; 1:7488 add hl,bc                          192를 뺀 위치
    sax
    lda zL0
    adc zC0
    sta zL0
    lda zH0
    adc zB0
    sta zH0
    sax
    ldx zH0                         ; 1:7489 ld b,h                             처음 위치로 되돌린 값
    stx zB0
    ldx zL0                         ; 1:748A ld c,l
    stx zC0

; 이 위치의 항목을 만들고 살아 있는 객체 B를 한 행만큼 내린다.
z_L_748B:
    ldx zB0                         ; 1:748B push bc
    phx
    ldx zC0
    phx
    pha                             ; 1:748C push af
    php
    ldx g_spawn_list                ; 1:748D ld hl,(g_spawn_list)               매번 목록의 처음부터 훑음
    stx zL0
    ldx g_spawn_list+1
    stx zH0
    jsr z_spawn_replay_at_pos       ; 1:7490 call spawn_replay_at_pos           이 위치의 항목을 생성
    jsr z_obj_b_replay_scroll_all   ; 1:7493 call obj_b_replay_scroll_all       객체 B를 8픽셀 아래로
    ply                             ; 1:7496 pop af
    pla
    plx                             ; 1:7497 pop bc
    stx zC0
    plx
    stx zB0
    inc zC0                         ; 1:7498 inc bc                             다음 위치
    bne m1_7498
    inc zB0
m1_7498:
    dec a                           ; 1:7499 dec a                              남은 행 수
    bne z_L_747D                    ; 1:749A jr nz,L_747D                       현재 위치까지 반복
    rts                             ; 1:749C ret

; ---- stage_spawn_init   원본 1:74C2  (원본 파일 34C2h)
; 지역을 시작할 때 객체 B 배치를 준비한다. 목록 주소를 정하고, 비우고, 화면에 보일 객체를 되살린다.
; 호출: 뱅크 0 5D68h. 되살리는 동안 늘어난 색인은 마지막에 0으로 되돌린다.
z_stage_spawn_init:
    jsr z_spawn_list_load           ; 1:74C2 call spawn_list_load               이 지역의 배치 목록 주소
    jsr z_spawn_state_clear         ; 1:74C5 call spawn_state_clear             객체 B와 아이템을 비움
    jsr z_spawn_restore_window      ; 1:74C8 call spawn_restore_window          33행 앞부터 재생하여 객체를 되살림
    ldx #<g_spawn_index             ; 1:74CB ld hl,g_spawn_index
    stx zL0
    ldx #>g_spawn_index
    stx zH0
    cla                             ; 1:74CE ld (hl),000h                       색인 0: 지난 항목은 다음 새 행에서 다시 건너뜀
    sta (zHL0)
    rts                             ; 1:74D0 ret

; ---- spawn_list_load   원본 1:74D1  (원본 파일 34D1h)
; 현재 지역의 객체 B 배치 목록 주소를 g_spawn_list에 넣는다. 표는 뱅크 9의 A130h에 있다.
z_spawn_list_load:
                                    ; 1:74D1 ld a,009h                          배치 목록이 있는 뱅크 9
                                    ; 1:74D3 call set_bank_A000
    ldx #<(d_tbl_spawn_object_b)    ; 1:74D6 ld hl,tbl_spawn_object_b           뱅크 9의 지역별 주소표
    stx zL0
    ldx #>(d_tbl_spawn_object_b)
    stx zH0
    lda g_area                      ; 1:74D9 ld a,(g_area)                      지역 번호 = 표 색인 (0부터)
    jsr z_read_word_table_hl        ; 1:74DC call read_word_table_hl            HL = 이 지역의 목록 주소
    ldx zL0                         ; 1:74DF ld (g_spawn_list),hl               나중에 항목을 읽을 때의 기준
    stx g_spawn_list
    ldx zH0
    stx g_spawn_list+1
                                    ; 1:74E2 ld a,003h                          기본 뱅크 3으로 되돌림
    rts                             ; 1:74E4 jp set_bank_A000

; ---- spawn_state_clear   원본 1:74E7  (원본 파일 34E7h)
; 객체 B와 아이템을 모두 비우고 배치 색인과 배경 저장 칸 표시를 지운다. 파괴: A, BC, DE, HL
; 호출: stage_spawn_init, 뱅크 6 B1E7h와 B35Bh(엔딩). 객체는 첫 바이트(종류·상태)만 0으로 한다.
z_spawn_state_clear:
    cla                             ; 1:74E7 xor a
    sta g_spawn_index               ; 1:74E8 ld (g_spawn_index),a               배치 목록의 처음부터
    ldx #<g_enemyB                  ; 1:74EB ld hl,g_enemyB                     객체 B 배열
    stx zL0
    ldx #>g_enemyB
    stx zH0
    ldx #<$0080                     ; 1:74EE ld de,00080h                       칸 간격 80h
    stx zE0
    stz zD0
    ldx #$08                        ; 1:74F1 ld b,008h                          8칸 모두
    stx zB0
    jsr z_fill_zero_stride          ; 1:74F3 call fill_zero_stride              종류를 0으로 = 빈 칸
    ldx #<g_items                   ; 1:74F6 ld hl,g_items                      아이템 배열
    stx zL0
    ldx #>g_items
    stx zH0
    ldx #<$0010                     ; 1:74F9 ld de,00010h                       칸 간격 10h
    stx zE0
    stz zD0
    ldx #$10                        ; 1:74FC ld b,010h                          16칸 모두
    stx zB0
    jsr z_fill_zero_stride          ; 1:74FE call fill_zero_stride              상태를 0으로 = 빈 칸
    ldx #<g_bg_save_slots           ; 1:7501 ld hl,g_bg_save_slots              배경 저장 칸 사용 표시
    stx zL0
    ldx #>g_bg_save_slots
    stx zH0
    ldx #<$0017                     ; 1:7504 ld bc,00017h                       18h바이트 (BC + 1)
    stx zC0
    stz zB0
    bra z_mem_clear_bc_plus_1       ; 1:7507 jp mem_clear_bc_plus_1             24칸을 모두 반납

; ---- mem_clear_bc_plus_1   원본 0:5DE9  (원본 파일 1DE9h)
; HL부터 BC + 1바이트를 0으로 지운다. 파괴: BC, DE, HL.
; BC가 0이면 ldir이 65536번 돌므로 1 이상이어야 한다. 뱅크 0·1·2·6에서 널리 쓴다.
z_mem_clear_bc_plus_1:
    ldx zL0                         ; 0:5DE9 ld e,l
    stx zE0
    ldx zH0                         ; 0:5DEA ld d,h
    stx zD0
    inc zE0                         ; 0:5DEB inc de                             한 바이트 뒤를 대상으로
    bne m0_5DEB
    inc zD0
m0_5DEB:
    cla                             ; 0:5DEC ld (hl),000h                       첫 바이트의 0을
    sta (zHL0)
    jsr n_ldir0                     ; 0:5DEE ldir                               뒤로 퍼뜨린다
    rts                             ; 0:5DF0 ret

; ---- obj_b_replay_scroll_all   원본 1:75A7  (원본 파일 35A7h)
; 초기 배치를 재생할 때 살아 있는 객체 B를 모두 한 행(8픽셀) 내린다. 호출: spawn_restore_window.
z_obj_b_replay_scroll_all:
    ldx #<g_enemyB                  ; 1:75A7 ld hl,g_enemyB                     0번 칸부터
    stx zL0
    ldx #>g_enemyB
    stx zH0
    ldx #$08                        ; 1:75AA ld b,008h                          8칸
    stx zB0
z_L_75AC:
    lda (zHL0)                      ; 1:75AC ld a,(hl)
                                    ; 1:75AD or a
    beq z_L_75B7                    ; 1:75AE jr z,L_75B7                        빈 칸은 건너뜀
    ldx zH0                         ; 1:75B0 push hl
    phx
    ldx zL0
    phx
    ldx zB0                         ; 1:75B1 push bc
    phx
    ldx zC0
    phx
    jsr z_obj_b_replay_scroll_8px   ; 1:75B2 call obj_b_replay_scroll_8px       8픽셀 내리고 화면을 벗어나면 비움
    plx                             ; 1:75B5 pop bc
    stx zC0
    plx
    stx zB0
    plx                             ; 1:75B6 pop hl
    stx zL0
    plx
    stx zH0
z_L_75B7:
    ldx #<$0080                     ; 1:75B7 ld de,00080h                       다음 칸까지의 간격
    stx zE0
    stz zD0
    clc                             ; 1:75BA add hl,de
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    dec zB0                         ; 1:75BB djnz L_75AC
    bne z_L_75AC
    rts                             ; 1:75BD ret

; ---- obj_b_replay_scroll_8px   원본 1:75BE  (원본 파일 35BEh)
; 객체 B 하나의 Y에 8을 더한다. 결과가 F0h~F8h이면 화면을 벗어난 것이므로 칸을 비운다.
; 입력: HL = 객체. 파괴: A, HL (칸을 비울 때는 B, DE도)
z_obj_b_replay_scroll_8px:
    lda #$08                        ; 1:75BE ld a,008h                          타일 한 행 = 8픽셀
    inc zL0                         ; 1:75C0 inc l                              HL = 객체 +3 (Y)
    inc zL0                         ; 1:75C1 inc l
    inc zL0                         ; 1:75C2 inc l
    clc                             ; 1:75C3 add a,(hl)
    adc (zHL0)
    sta (zHL0)                      ; 1:75C4 ld (hl),a                          Y를 8 늘림
    sec                             ; 1:75C5 sub 0f0h                           화면 아래 경계 F0h 기준
    sbc #$F0
    cmp #$09                        ; 1:75C7 cp 009h                            F0h~F8h인지 검사
    bcs *+5                         ; 1:75C9 jr c,L_75D1                        벗어났으면 해제
    jmp z_L_75D1
    rts                             ; 1:75CB ret

; ---- area_objects_reset   원본 1:7AD3  (원본 파일 3AD3h)
; 지역을 시작할 때 편대, 보스, 객체 A, 적 탄의 상태를 지운다. 뱅크 0의 지역 적재(5D65h)에서 부른다.
; 끝에서 7A8Fh로 점프해 스프라이트 항목 수를 정한다. 파괴: AF, BC, DE, HL.
z_area_objects_reset:
    cla                             ; 1:7AD3 xor a
    sta g_formation_index           ; 1:7AD4 ld (g_formation_index),a           편대 목록을 처음부터
    sta g_D400                      ; 1:7AD7 ld (g_D400),a                      진행 중인 보스 없음
    sta g_boss_dead                 ; 1:7ADA ld (g_boss_dead),a                 보스 격파 표시 해제
    sta g_type1a_kill_count         ; 1:7ADD ld (g_type1a_kill_count),a         타입 1Ah 격파 수
    jsr z_formation_slots_clear     ; 1:7AE0 call formation_slots_clear         편대 슬롯 10개
    jsr z_enemyA_array_clear        ; 1:7AE3 call enemyA_array_clear            객체 A 10칸
    jsr z_enemy_shot_array_clear    ; 1:7AE6 call enemy_shot_array_clear        적 탄 8칸
    bra z_set_sat_split_by_area     ; 1:7AE9 jr set_sat_split_by_area           지역별 스프라이트 배분으로

; 지역별로 객체 A와 적 탄이 쓸 스프라이트 항목 수를 정한다. area_objects_reset의 끝에서 이어진다.
z_set_sat_split_by_area:
    lda g_area                      ; 1:7A8F ld a,(g_area)                      지역 번호 0~23
    asl a                           ; 1:7A92 add a,a                            항목이 2바이트
    ldx #<(d_tbl_sat_split_by_area) ; 1:7A93 ld hl,tbl_sat_split_by_area        지역별 {객체 A, 적 탄} 표
    stx zL0
    ldx #>(d_tbl_sat_split_by_area)
    stx zH0
    jsr z_add_hl_a                  ; 1:7A96 call add_hl_a
    lda (zHL0)                      ; 1:7A99 ld a,(hl)
    sta g_enemyA_sat_count          ; 1:7A9A ld (g_enemyA_sat_count),a          첫 바이트: 객체 A의 항목 수
    inc zL0                         ; 1:7A9D inc hl
    bne m1_7A9D
    inc zH0
m1_7A9D:
    lda (zHL0)                      ; 1:7A9E ld a,(hl)
    sta g_enemy_shot_sat_count      ; 1:7A9F ld (g_enemy_shot_sat_count),a      둘째 바이트: 적 탄의 항목 수
    rts                             ; 1:7AA2 ret

; ---- reset_d413_d439   원본 1:7AEB  (원본 파일 3AEBh)
; g_unused_d413의 2바이트를 08h로, 적 무리 번호를 0으로 되돌린다. 뱅크 0 play_area_setup에서만 부른다.
; D413h/D414h를 읽는 코드는 찾지 못함(용도 미확인).
z_reset_d413_d439:
    lda #$08                        ; 1:7AEB ld a,008h
    ldx #<g_unused_d413             ; 1:7AED ld hl,g_unused_d413                D413h와 D414h 모두 08h
    stx zL0
    ldx #>g_unused_d413
    stx zH0
    sta (zHL0)                      ; 1:7AF0 ld (hl),a
    inc zL0                         ; 1:7AF1 inc hl                             다음 바이트 D414h
    bne m1_7AF1
    inc zH0
m1_7AF1:
    sta (zHL0)                      ; 1:7AF2 ld (hl),a
    cla                             ; 1:7AF3 xor a
    sta g_group_no                  ; 1:7AF4 ld (g_group_no),a                  적 무리 번호를 0번부터
    rts                             ; 1:7AF7 ret

; ---- formation_slots_clear   원본 1:7AF8  (원본 파일 3AF8h)
; 편대 슬롯 10개(D500h부터 A0h바이트)를 0으로 지운다.
z_formation_slots_clear:
    ldx #<g_formation_slots         ; 1:7AF8 ld hl,g_formation_slots
    stx zL0
    ldx #>g_formation_slots
    stx zH0
    ldx #<$009F                     ; 1:7AFB ld bc,0009fh                       첫 바이트를 뺀 길이: 10칸 × 10h - 1
    stx zC0
    stz zB0
    jmp z_mem_clear_bc_plus_1       ; 1:7AFE jp mem_clear_bc_plus_1

; ---- enemyA_array_clear   원본 1:7B01  (원본 파일 3B01h)
; 객체 A 배열 10칸(D700h부터 500h바이트)을 0으로 지운다. 뱅크 6의 엔딩에서도 부른다.
z_enemyA_array_clear:
    ldx #<g_enemyA                  ; 1:7B01 ld hl,g_enemyA
    stx zL0
    ldx #>g_enemyA
    stx zH0
    ldx #<$04FF                     ; 1:7B04 ld bc,004ffh                       10칸 × 80h - 1
    stx zC0
    ldx #>$04FF
    stx zB0
    jmp z_mem_clear_bc_plus_1       ; 1:7B07 jp mem_clear_bc_plus_1

; ---- enemy_shot_array_clear   원본 1:7B0A  (원본 파일 3B0Ah)
; 적 탄 배열 8칸(DC00h부터 400h바이트)을 0으로 지운다.
z_enemy_shot_array_clear:
    ldx #<g_enemy_shots             ; 1:7B0A ld hl,g_enemy_shots
    stx zL0
    ldx #>g_enemy_shots
    stx zH0
    ldx #<$03FF                     ; 1:7B0D ld bc,003ffh                       8칸 × 80h - 1
    stx zC0
    ldx #>$03FF
    stx zB0
    jmp z_mem_clear_bc_plus_1       ; 1:7B10 jp mem_clear_bc_plus_1

; ---- player_init_at_current_pos   원본 2:8E36  (원본 파일 4E36h)
; 플레이어를 현재 좌표에서 초기화한다: 높이를 지우고, 벽에서 밀어내고, 직전 좌표를 맞춘다.
; 이어서 아래 player_set_state_from_terrain으로 상태를 정한다. 파괴: AF, C, DE, HL.
; 호출: 뱅크 0 play_area_setup(g_player_init_state_too가 0이 아닐 때).
; 호출자는 바로 뒤에 player_init_from_restart_point도 늘 부르므로 x, y는 재시작 기록으로 다시 바뀐다.
z_player_init_at_current_pos:
    cla                             ; 2:8E36 xor a
    sta g_restart_height            ; 2:8E37 ld (g_restart_height),a
    sta g_player_height16           ; 2:8E3A ld (g_player_height16),a           높이의 소수부(하위 바이트)만 지운다
    jsr z_player_nudge_out_of_solid ; 2:8E3D call player_nudge_out_of_solid     벽 속이면 y를 옮겨 본다
    jsr z_player_save_prev_pos      ; 2:8E40 call player_save_prev_pos          직전 좌표 = 현재 좌표

; ---- player_set_state_from_terrain   원본 2:8E43  (원본 파일 4E43h)
; 발밑 지형으로 상태를 정한다: 속성 2xh(물)면 4(수영), 아니면 0(걷기).
; 파괴: AF, C, DE, HL. 상태 안의 단계(g_player_step)는 건드리지 않는다.
    lda g_player_y                  ; 2:8E43 ld a,(g_player_y)
    sta zE0                         ; 2:8E46 ld e,a                             검사할 y
    lda g_player_x                  ; 2:8E47 ld a,(g_player_x)
    sta zD0                         ; 2:8E4A ld d,a                             검사할 x
    jsr z_terrain_attr_at           ; 2:8E4B call terrain_attr_at               A = 지형 속성
    sta g_player_terrain            ; 2:8E4E ld (g_player_terrain),a
    and #$F0                        ; 2:8E51 and 0f0h                           상위 4비트 = 지형의 큰 분류
    cmp #$20                        ; 2:8E53 cp 020h                            2xh = 물
    php                             ; 2:8E55 ld a,004h                          땅: 서 있는 프레임 04h
    lda #$04
    plp
    stz zC0                         ; 2:8E57 ld c,000h                          땅: 상태 0
    bne z_L_8E5F                    ; 2:8E59 jr nz,L_8E5F                       물이 아니면 땅 값 그대로
    lda #$3C                        ; 2:8E5B ld a,03ch                          물: 수영 프레임 3Ch
    ldx #$04                        ; 2:8E5D ld c,004h                          물: 상태 4
    stx zC0
z_L_8E5F:
    sta g_player_anim_frame         ; 2:8E5F ld (g_player_anim_frame),a
    lda zC0                         ; 2:8E62 ld a,c
    sta g_player_state              ; 2:8E63 ld (g_player_state),a              단계 번호는 그대로 둔다
    rts                             ; 2:8E66 ret

; ---- player_init_from_restart_point   원본 2:8E67  (원본 파일 4E67h)
; 재시작 기록의 x, y로 플레이어를 놓고 체력, 점멸, 애니메이션, 탄 6칸을 초기화한다.
; 파괴: AF, B, DE, HL. 호출: 뱅크 0 play_area_setup. 상태 번호는 여기서 바꾸지 않는다.
z_player_init_from_restart_point:
    lda #$01                        ; 2:8E67 ld a,001h
    sta g_player_anim_timer         ; 2:8E69 ld (g_player_anim_timer),a         다음 틱에 바로 프레임을 고르게 한다
    lda g_restart_y                 ; 2:8E6C ld a,(g_restart_y)                 재시작 y
    sta g_player_y                  ; 2:8E6F ld (g_player_y),a
                                    ; 2:8E72 ld e,a                             E와 아래의 L은 쓰이지 않는다 (다음 루틴이 다시 읽음)
    lda g_restart_x                 ; 2:8E73 ld a,(g_restart_x)                 재시작 x
    sta g_player_x                  ; 2:8E76 ld (g_player_x),a
                                    ; 2:8E79 ld l,a
    jsr z_player_nudge_out_of_solid ; 2:8E7A call player_nudge_out_of_solid     벽 속이면 y를 옮겨 본다
    jsr z_player_save_prev_pos      ; 2:8E7D call player_save_prev_pos          직전 좌표 = 현재 좌표
    cla                             ; 2:8E80 ld a,000h                          남은 피격 허용 횟수
    sta g_player_hp                 ; 2:8E82 ld (g_player_hp),a                 0 = 한 번 맞으면 음수가 되어 사망
    cla                             ; 2:8E85 xor a
    sta g_player_blink_inv          ; 2:8E86 ld (g_player_blink_inv),a          무적 점멸 끔
    sta g_player_blink_ram          ; 2:8E89 ld (g_player_blink_ram),a          몸통 공격 점멸 끔
    sta g_player_anim_index         ; 2:8E8C ld (g_player_anim_index),a         애니메이션을 처음부터
    sta g_weapon_flag_c841          ; 2:8E8F ld (g_weapon_flag_c841),a          쓰기만 하는 값
    lda #$06                        ; 2:8E92 ld a,006h
    sta g_bullet_slots_free         ; 2:8E94 ld (g_bullet_slots_free),a         탄 6칸 모두 비어 있음
    ldx #<g_player_shots            ; 2:8E97 ld hl,g_player_shots
    stx zL0
    ldx #>g_player_shots
    stx zH0
    ldx #<$0020                     ; 2:8E9A ld de,00020h                       탄 한 칸 = 20h바이트
    stx zE0
    stz zD0
    ldx #$06                        ; 2:8E9D ld b,006h                          탄 6칸
    stx zB0
    jmp z_fill_zero_stride          ; 2:8E9F jp fill_zero_stride                각 칸의 첫 바이트(타입)만 0으로

; ---- player_nudge_out_of_solid   원본 2:8EBE  (원본 파일 4EBEh)
; 시작 자리가 벽이면 y를 8, 16픽셀 아래나 8픽셀 위로 옮긴다. x는 바꾸지 않는다.
; 파괴: AF, DE, HL. 호출: 플레이어 초기화 두 곳.
; 버그로 보임: 두 번째와 세 번째 검사는 terrain_solid_at이 돌려준 타일 번호를 속성처럼 비교한다.
; 그래서 타일 번호가 28h, 20h, 00h일 때만 통과로 보고, 대부분은 8픽셀 위로 간다.
z_player_nudge_out_of_solid:
    cla                             ; 2:8EBE xor a
    sta g_player_in_wall            ; 2:8EBF ld (g_player_in_wall),a            벽 충돌 처리를 켠 상태로 시작
    lda g_player_x                  ; 2:8EC2 ld a,(g_player_x)
    sta zD0                         ; 2:8EC5 ld d,a                             검사할 x
    lda g_player_y                  ; 2:8EC6 ld a,(g_player_y)
    sta zE0                         ; 2:8EC9 ld e,a                             검사할 y
    jsr z_terrain_attr_at           ; 2:8ECA call terrain_attr_at               A = 지형 속성
    jsr z_attr_is_passable          ; 2:8ECD call attr_is_passable              설 수 있는 지형인가 (Z)
    bne r2_8ED0                     ; 2:8ED0 ret z                              그대로 둔다
    rts
r2_8ED0:
    lda g_player_x                  ; 2:8ED1 ld a,(g_player_x)                  이번에는 아래쪽 자리를 본다
    sta zD0                         ; 2:8ED4 ld d,a
    lda g_player_y                  ; 2:8ED5 ld a,(g_player_y)
    clc                             ; 2:8ED8 add a,008h                         8픽셀 아래
    adc #$08
    sta zE0                         ; 2:8EDA ld e,a
    jsr z_terrain_solid_at          ; 2:8EDB call terrain_solid_at              A = 타일 번호 (속성은 D, 막힘은 carry)
    jsr z_attr_is_passable          ; 2:8EDE call attr_is_passable              속성이 아니라 타일 번호로 비교하게 된다
    beq z_L_8F19                    ; 2:8EE1 jr z,L_8F19                        통과면 y += 8
    lda g_player_x                  ; 2:8EE3 ld a,(g_player_x)                  더 아래쪽 자리를 본다
    sta zD0                         ; 2:8EE6 ld d,a
    lda g_player_y                  ; 2:8EE7 ld a,(g_player_y)
    clc                             ; 2:8EEA add a,010h                         16픽셀 아래
    adc #$10
    sta zE0                         ; 2:8EEC ld e,a
    jsr z_terrain_solid_at          ; 2:8EED call terrain_solid_at              여기서도 A = 타일 번호
    jsr z_attr_is_passable          ; 2:8EF0 call attr_is_passable
    beq z_L_8F10                    ; 2:8EF3 jr z,L_8F10                        통과면 y += 10h
    lda g_player_y                  ; 2:8EF5 ld a,(g_player_y)
    sec                             ; 2:8EF8 sub 008h                           둘 다 아니면 8픽셀 위
    sbc #$08
    sta g_player_y                  ; 2:8EFA ld (g_player_y),a
    sta zE0                         ; 2:8EFD ld e,a                             옮긴 자리의 y
    lda g_player_x                  ; 2:8EFE ld a,(g_player_x)
    sta zD0                         ; 2:8F01 ld d,a
    jsr z_terrain_attr_at           ; 2:8F02 call terrain_attr_at               옮긴 자리의 지형 속성
    sta g_player_terrain            ; 2:8F05 ld (g_player_terrain),a            발밑 지형 갱신
    ror a                           ; 2:8F08 rra                                bit0(막힘)을 carry로
    bcs r2_8F09                     ; 2:8F09 ret nc                             막히지 않았으면 끝
    rts
r2_8F09:
    lda #$01                        ; 2:8F0A ld a,001h
    sta g_player_in_wall            ; 2:8F0C ld (g_player_in_wall),a            벽 속에서 시작: 빠져나올 때까지 충돌 처리를 쉼
    rts                             ; 2:8F0F ret
z_L_8F10:
    lda g_player_y                  ; 2:8F10 ld a,(g_player_y)
    clc                             ; 2:8F13 add a,010h                         16픽셀 아래로 확정
    adc #$10
    sta g_player_y                  ; 2:8F15 ld (g_player_y),a
    rts                             ; 2:8F18 ret
z_L_8F19:
    lda g_player_y                  ; 2:8F19 ld a,(g_player_y)
    clc                             ; 2:8F1C add a,008h                         8픽셀 아래로 확정
    adc #$08
    sta g_player_y                  ; 2:8F1E ld (g_player_y),a
    rts                             ; 2:8F21 ret

; ---- attr_is_passable   원본 2:8F22  (원본 파일 4F22h)
; 지형 속성이 설 수 있는 것인지 검사한다: 28h(깊은 물), 20h(얕은 물), 00h(땅)면 Z.
; 입력: A. 출력: Z. 파괴: F.
z_attr_is_passable:
    cmp #$28                        ; 2:8F22 cp 028h                            깊은 물
    bne r2_8F24                     ; 2:8F24 ret z
    rts
r2_8F24:
    cmp #$20                        ; 2:8F25 cp 020h                            얕은 물
    bne r2_8F27                     ; 2:8F27 ret z
    rts
r2_8F27:
    cmp #$00                        ; 2:8F28 cp 000h                            보통 땅
    rts                             ; 2:8F2A ret

; ---- tbl_area_info   원본 1:6609-6653h  (원본 파일 2609h, 75바이트)
; 지역 25개의 정보. 항목 3바이트: 스테이지, 그룹, 열. 색인 = 지역 번호. area_info_lookup이 읽는다.
; 0~17: 스테이지 1~6 x 열 0~2, 그룹 = 스테이지 - 1. 18~23: 스테이지 1~6의 보스 구역(열 3), 그룹 6, 마지막만 7
; 24번 {0, 0, 0}: 관문 표의 14~17번이 가리키지만, 배치 자료는 관문 0~13만 쓴다. 쓰이는 경로를 찾지 못함
d_tbl_area_info:
    .byte $01,$00,$00                               ; 1:6609  지역 0: 스테이지 1 왼쪽 열
    .byte $01,$00,$01                               ; 1:660C  지역 1: 스테이지 1 가운데 열
    .byte $01,$00,$02                               ; 1:660F  지역 2: 스테이지 1 오른쪽 열
    .byte $02,$01,$00                               ; 1:6612  지역 3: 스테이지 2 왼쪽 열
    .byte $02,$01,$01                               ; 1:6615  지역 4: 스테이지 2 가운데 열
    .byte $02,$01,$02                               ; 1:6618  지역 5: 스테이지 2 오른쪽 열
    .byte $03,$02,$00                               ; 1:661B  지역 6: 스테이지 3 왼쪽 열
    .byte $03,$02,$01                               ; 1:661E  지역 7: 스테이지 3 가운데 열
    .byte $03,$02,$02                               ; 1:6621  [8]
    .byte $04,$03,$00                               ; 1:6624  [9]
    .byte $04,$03,$01                               ; 1:6627  [10]
    .byte $04,$03,$02                               ; 1:662A  [11]
    .byte $05,$04,$00                               ; 1:662D  [12]
    .byte $05,$04,$01                               ; 1:6630  [13]
    .byte $05,$04,$02                               ; 1:6633  [14]
    .byte $06,$05,$00                               ; 1:6636  [15]
    .byte $06,$05,$01                               ; 1:6639  [16]
    .byte $06,$05,$02                               ; 1:663C  [17]
    .byte $01,$06,$03                               ; 1:663F  [18]
    .byte $02,$06,$03                               ; 1:6642  [19]
    .byte $03,$06,$03                               ; 1:6645  [20]
    .byte $04,$06,$03                               ; 1:6648  [21]
    .byte $05,$06,$03                               ; 1:664B  [22]
    .byte $06,$07,$03                               ; 1:664E  [23]
    .byte $00,$00,$00                               ; 1:6651  [24]

; ---- tbl_sat_split_by_area   원본 1:7AA3-7AD2h  (원본 파일 3AA3h, 48바이트)
; 지역별 스프라이트 항목 배분. 지역 0~23마다 {객체 A, 적 탄}. 바로 위 7A8Fh가 읽는다.
; 지역 0~17은 10h,08h. 보스 구역은 지역 19만 0Eh,08h이고 18과 20~23은 14h,01h다(보스가 스프라이트를 많이 쓴다).
d_tbl_sat_split_by_area:
    .byte $10,$08                                   ; 1:7AA3  지역 0: 객체 A 16개, 적 탄 8개
    .byte $10,$08                                   ; 1:7AA5  지역 1
    .byte $10,$08                                   ; 1:7AA7  지역 2
    .byte $10,$08                                   ; 1:7AA9  지역 3
    .byte $10,$08                                   ; 1:7AAB  지역 4
    .byte $10,$08                                   ; 1:7AAD  지역 5
    .byte $10,$08                                   ; 1:7AAF  지역 6
    .byte $10,$08                                   ; 1:7AB1  지역 7
    .byte $10,$08                                   ; 1:7AB3  구역 8(스테이지 3, 3열)
    .byte $10,$08                                   ; 1:7AB5  구역 9(스테이지 4, 1열)
    .byte $10,$08                                   ; 1:7AB7  구역 10(스테이지 4, 2열)
    .byte $10,$08                                   ; 1:7AB9  구역 11(스테이지 4, 3열)
    .byte $10,$08                                   ; 1:7ABB  구역 12(스테이지 5, 1열)
    .byte $10,$08                                   ; 1:7ABD  구역 13(스테이지 5, 2열)
    .byte $10,$08                                   ; 1:7ABF  구역 14(스테이지 5, 3열)
    .byte $10,$08                                   ; 1:7AC1  구역 15(스테이지 6, 1열)
    .byte $10,$08                                   ; 1:7AC3  구역 16(스테이지 6, 2열)
    .byte $10,$08                                   ; 1:7AC5  구역 17(스테이지 6, 3열)
    .byte $14,$01                                   ; 1:7AC7  구역 18(스테이지 1 보스 구역)
    .byte $0E,$08                                   ; 1:7AC9  구역 19(스테이지 2 보스 구역)
    .byte $14,$01                                   ; 1:7ACB  구역 20(스테이지 3 보스 구역)
    .byte $14,$01                                   ; 1:7ACD  구역 21(스테이지 4 보스 구역)
    .byte $14,$01                                   ; 1:7ACF  구역 22(스테이지 5 보스 구역)
    .byte $14,$01                                   ; 1:7AD1  구역 23(스테이지 6 보스 구역)
