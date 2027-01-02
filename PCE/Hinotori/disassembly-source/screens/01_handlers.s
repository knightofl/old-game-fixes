; =============================================================================================
; 분기표에서 불리는 루틴: 객체 B의 부품, 엔딩 단계, 키워드 효과
; screens/main.s가 읽는 조각. 줄 끝 주석 = 원본 뱅크:주소, 원본 Z80 명령, 설명. 읽는 법은 README.md.
; =============================================================================================

.segment "SCRCODE"

; ---- add_hl_a   원본 0:40A4  (원본 파일 00A4h)
; HL에 A(0~255)를 더한다.
; 입력: HL, A. 출력: HL. 파괴: A, F. 뱅크 1, 2, 3, 6, 9에서도 부른다.
z_add_hl_a:
    clc                             ; 0:40A4 add a,l
    adc zL0
    sta zL0                         ; 0:40A5 ld l,a                             하위 바이트 합
    bcs r0_40A6                     ; 0:40A6 ret nc                             하위 바이트에서 자리올림이 없으면 끝
    rts
r0_40A6:
    inc zH0                         ; 0:40A7 inc h                              자리올림을 H에
    rts                             ; 0:40A8 ret

; ---- state16_nop   원본 0:427D  (원본 파일 027Dh)
; 상태 16. 아무 일도 하지 않는다. 이 상태 번호를 쓰는 코드는 찾지 못했다.
z_state16_nop:
    rts                             ; 0:427D ret
z_state16_nop_x:
    rts                             ; 0:427D ret

; ---- return_to_boot_seq   원본 0:4447  (원본 파일 0447h)
; 게임을 끝내고 부팅 로고(상태 0)로 돌아간다.
; 게임 오버 곡이 끝났을 때 위에서 이어지고, 엔딩 단계 표(뱅크 6)의 마지막 항목으로도 불린다.
z_return_to_boot_seq:
    ldx #<g_flags                   ; 0:4447 ld hl,g_flags
    stx zL0
    ldx #>g_flags
    stx zH0
    lda (zHL0)                      ; 0:444A ld a,(hl)
    and #$BF                        ; 0:444B and 0bfh                           g_flags bit6(게임 중)을 끈다
    sta (zHL0)                      ; 0:444D ld (hl),a
    jmp z_L_432D                    ; 0:444E jp L_432D                          상태 0

; ---- spawn_obj_b_kind_none   원본 1:73BC  (원본 파일 33BCh)
; 표의 빈 종류가 오는 곳. 아무것도 하지 않는다.
z_spawn_obj_b_kind_none:
    rts                             ; 1:73BC ret

; ---- obj_b_upd_none   원본 1:75A6  (원본 파일 35A6h)
; 표의 빈 종류가 오는 곳. 아무것도 하지 않는다.
z_obj_b_upd_none:
    rts                             ; 1:75A6 ret

; ---- obj_b_part_draw_none   원본 1:7661  (원본 파일 3661h)
; 부품 종류 1: 아무것도 그리지 않는다.
z_obj_b_part_draw_none:
    rmb0 zXP                        ; 1:7661 ret
    rts
z_obj_b_part_draw_none_x:
    smb0 zXP                        ; 1:7661 ret
    rts

; ---- obj_b_part_save_bg   원본 1:7662  (원본 파일 3662h)
; 부품 종류 2: 부품이 덮을 화면 영역을 VRAM 페이지 1의 저장 칸에 복사한다.
; 부품을 47h(종류 7 = 복원, bit7 꺼짐)로 바꾸고 화면 위치, 저장 위치, 칸 번호를 적어 둔다.
; 저장 칸 번호는 객체 +40h이며 g_bg_save_slots의 사용 표시는 켜지 않는다.
z_obj_b_part_save_bg:
                                    ; 1:7662 exx                                HL = 부품 +1
    ldx zH1                         ; 1:7663 push hl
    phx
    ldx zL1
    phx
                                    ; 1:7664 exx                                보조 쪽에서 저장 위치를 계산
    jsr z_bg_save_vram_pos_from_ix40 ; 1:7665 call bg_save_vram_pos_from_ix40    L = 저장 칸 번호, DE = 저장 위치 (D = X, E = Y)
                                    ; 1:7668 exx                                부품 주소를 다시 보관
    plx                             ; 1:7669 pop hl
    stx zL1
    plx
    stx zH1
    ldx zH1                         ; 1:766A push hl
    phx
    ldx zL1
    phx
                                    ; 1:766B exx
    ldx zH0                         ; 1:766C push hl                            저장 칸 번호를 보관
    phx
    ldx zL0
    phx
    ldx zD0                         ; 1:766D push de                            저장 위치를 보관
    phx
    ldx zE0
    phx
                                    ; 1:766E exx                                HL = 부품 +1
    jsr z_obj_b_part_read_copy_params_x ; 1:766F call obj_b_part_read_copy_params   DE = 화면 위치, BC = 크기
    lda #$04                        ; 1:7672 ld a,004h                          원본 페이지 0, 대상 페이지 1
    ldx zE1                         ; 1:7674 ex de,hl                           HL = 화면 위치 (복사 원본)
    stx zL1
    ldx zD1
    stx zH1
    plx                             ; 1:7675 pop de                             DE = 저장 위치 (복사 대상)
    stx zE1
    plx
    stx zD1
    ldx zD1                         ; 1:7676 push de
    phx
    ldx zE1
    phx
    ldx zH1                         ; 1:7677 push hl                            화면 위치를 뒤에서 쓰려고 보관
    phx
    ldx zL1
    phx
    jsr q_vdp_copy_rect_wrap_sy_x   ; 1:7678 call vdp_copy_rect_wrap_sy         원본 Y가 256을 넘으면 둘로 나누어 복사
    plx                             ; 1:767B pop bc                             BC = 화면 위치 (B = X, C = Y)
    stx zC1
    plx
    stx zB1
    plx                             ; 1:767C pop de                             DE = 저장 위치
    stx zE1
    plx
    stx zD1
    plx                             ; 1:767D pop hl
    stx zL1
    plx
    lda zL1                         ; 1:767E ld a,l                             A = 저장 칸 번호
    plx                             ; 1:767F pop hl                             HL = 부품 +1
    stx zL1
    plx
    stx zH1
    dec zL1                         ; 1:7680 dec l
    sax                             ; 1:7681 ld (hl),047h                       종류 7(복원) + bit6(배경을 저장해 둠)
    lda #$47
    sta (zHL1)
    sax
    inc zL1                         ; 1:7683 inc l
    sax                             ; 1:7684 ld (hl),c                          dy 자리에 VRAM Y (스크롤이 더해진 값)
    lda zC1
    sta (zHL1)
    sax
    inc zL1                         ; 1:7685 inc l
    sax                             ; 1:7686 ld (hl),b                          dx 자리에 화면 X
    lda zB1
    sta (zHL1)
    sax
    inc zL1                         ; 1:7687 inc l                              높이와 너비는 그대로 둠
    inc zL1                         ; 1:7688 inc l
    inc zL1                         ; 1:7689 inc l
    sax                             ; 1:768A ld (hl),e                          원본 Y 자리에 저장 위치 Y
    lda zE1
    sta (zHL1)
    sax
    inc zL1                         ; 1:768B inc l
    sax                             ; 1:768C ld (hl),d                          원본 X 자리에 저장 위치 X
    lda zD1
    sta (zHL1)
    sax
    inc zL1                         ; 1:768D inc l
    sta (zHL1)                      ; 1:768E ld (hl),a                          마지막 바이트에 저장 칸 번호
    smb0 zXP                        ; 1:768F ret
    rts

; ---- obj_b_part_copy_page1   원본 1:7690  (원본 파일 3690h)
; 부품 종류 3과 8: VRAM 페이지 1의 그림을 화면에 그대로 복사한다.
z_obj_b_part_copy_page1:
                                    ; 1:7690 exx                                HL = 부품 +1
    jsr z_obj_b_part_read_copy_params_x ; 1:7691 call obj_b_part_read_copy_params   DE = 화면 위치, BC = 크기, HL = 원본
    lda #$01                        ; 1:7694 ld a,001h                          원본 페이지 1, 대상 페이지 0
    smb0 zXP                        ; 1:7696 jp vdp_copy_rect_wrap_dy           대상 Y가 256을 넘으면 둘로 나누어 복사
    jmp q_vdp_copy_rect_wrap_dy_x

; ---- obj_b_part_copy_page1_transparent   원본 1:7699  (원본 파일 3699h)
; 부품 종류 4: VRAM 페이지 1의 그림을 투명색(색 0)을 빼고 복사한다.
z_obj_b_part_copy_page1_transparent:
                                    ; 1:7699 exx                                HL = 부품 +1
    jsr z_obj_b_part_read_copy_params_x ; 1:769A call obj_b_part_read_copy_params   DE = 화면 위치, BC = 크기, HL = 원본
    lda #$48                        ; 1:769D ld a,048h                          원본 페이지 1, 대상 페이지 0, 논리 연산 TIMP
    smb0 zXP                        ; 1:769F jp vdp_copy_logical_wrap_dy        LMMM 복사 (Y가 넘으면 둘로 나눔)
    jmp q_vdp_copy_logical_wrap_dy_x

; ---- obj_b_part_draw_scan_only   원본 1:76A2  (원본 파일 36A2h)
; 부품 종류 5와 6: 76F8h의 검색으로 간다. EXX 없이 가므로 HL은 부품이 아니라 이 코드의 주소이다.
; 메모리나 화면을 바꾸지 않으므로 효과가 없다.
z_obj_b_part_draw_scan_only:
    jmp z_L_76F8                    ; 1:76A2 jr L_76F8                          읽기만 하는 검색 루프
z_obj_b_part_draw_scan_only_x:
    jmp z_L_76F8_x                  ; 1:76A2 jr L_76F8

; ---- obj_b_part_restore_bg   원본 1:76A4  (원본 파일 36A4h)
; 부품 종류 7: 저장해 둔 배경을 화면에 되돌리고 저장 칸을 반납한다.
; 7662h가 적은 VRAM 위치를 그대로 쓰므로 객체의 현재 좌표나 스크롤을 더하지 않는다.
z_obj_b_part_restore_bg:
                                    ; 1:76A4 exx                                HL = 부품 +1
    lda (zHL1)                      ; 1:76A5 ld e,(hl)                          E = 저장해 둔 VRAM Y
    sta zE1
    inc zL1                         ; 1:76A6 inc l
    lda (zHL1)                      ; 1:76A7 ld d,(hl)                          D = 화면 X
    sta zD1
    inc zL1                         ; 1:76A8 inc l
    lda (zHL1)                      ; 1:76A9 ld c,(hl)                          C = 높이
    sta zC1
    inc zL1                         ; 1:76AA inc l
    lda (zHL1)                      ; 1:76AB ld b,(hl)                          B = 너비
    sta zB1
    inc zL1                         ; 1:76AC inc l
    ldx zD1                         ; 1:76AD push de                            화면 위치를 보관
    phx
    ldx zE1
    phx
    lda (zHL1)                      ; 1:76AE ld e,(hl)                          저장 위치 Y
    sta zE1
    inc zL1                         ; 1:76AF inc l
    lda (zHL1)                      ; 1:76B0 ld d,(hl)                          저장 위치 X
    sta zD1
    inc zL1                         ; 1:76B1 inc l
    lda (zHL1)                      ; 1:76B2 ld a,(hl)                          저장 칸 번호
    ldx zE1                         ; 1:76B3 ex de,hl                           HL = 저장 위치 (복사 원본)
    stx zL1
    ldx zD1
    stx zH1
    plx                             ; 1:76B4 pop de                             DE = 화면 위치 (복사 대상)
    stx zE1
    plx
    stx zD1
    pha                             ; 1:76B5 push af
    php
    lda #$01                        ; 1:76B6 ld a,001h                          원본 페이지 1, 대상 페이지 0
    jsr q_vdp_copy_rect_wrap_dy_x   ; 1:76B8 call vdp_copy_rect_wrap_dy         배경 복원
    ply                             ; 1:76BB pop af
    pla
    ora #$80                        ; 1:76BC or 080h                            칸 번호를 CB80h 배열의 하위 주소로
    sta zL1                         ; 1:76BE ld l,a
; [이식] 저장 칸 사용표가 RAM의 다른 페이지로 옮겨져서 상위 바이트를 새 자리로 바꿨다 (값은 어셈블러가 계산).
;        원본 1:76BF~76C0: ld h,0cbh
    ldx #>g_spawn_index             ; 1:76BF ld h,hi(0CB00h)
    stx zH1
    cla                             ; 1:76C1 ld (hl),000h                       0 = 빈 저장 칸
    sta (zHL1)
    smb0 zXP                        ; 1:76C3 ret
    rts

; ---- obj_b_part_draw_none_kind9   원본 1:76C4  (원본 파일 36C4h)
; 부품 종류 9: 아무것도 하지 않는다.
z_obj_b_part_draw_none_kind9:
    rmb0 zXP                        ; 1:76C4 ret
    rts
z_obj_b_part_draw_none_kind9_x:
    smb0 zXP                        ; 1:76C4 ret
    rts

; ---- obj_b_part_draw_none_kind10   원본 1:76C5  (원본 파일 36C5h)
; 부품 종류 0Ah: 아무것도 하지 않는다. 75FEh의 점프 대상이기도 하다.
z_obj_b_part_draw_none_kind10:
    rmb0 zXP                        ; 1:76C5 ret
    rts
z_obj_b_part_draw_none_kind10_x:
    smb0 zXP                        ; 1:76C5 ret
    rts

; ---- obj_b_part_fill_rect   원본 1:76D0  (원본 파일 36D0h)
; 부품 종류 0Bh: 사각형을 한 가지 색으로 칠한다. 원본 X 자리의 바이트가 색이다.
z_obj_b_part_fill_rect:
                                    ; 1:76D0 exx                                HL = 부품 +1
    jsr z_obj_b_part_read_copy_params_x ; 1:76D1 call obj_b_part_read_copy_params   DE = 화면 위치, BC = 크기, HL = 원본 필드
    ldx zL1                         ; 1:76D4 ex de,hl                           HL = 화면 위치, D = 원본 X 필드
    ldy zE1
    stx zE1
    sty zL1
    ldx zH1
    ldy zD1
    stx zD1
    sty zH1
    lda zD1                         ; 1:76D5 ld a,d                             색 바이트 (두 픽셀)
    stz zD1                         ; 1:76D6 ld d,000h                          대상 페이지 0
    smb0 zXP                        ; 1:76D8 jp vdp_fill_rect_wrap_dy           대상 Y가 256을 넘으면 둘로 나누어 칠함
    jmp q_vdp_fill_rect_wrap_dy_x

; ---- obj_b_part_fill_ring   원본 1:76DB  (원본 파일 36DBh)
; 부품 종류 0Ch: 배경 타일 링 버퍼의 사각형을 한 타일로 채운다. 원본 Y 자리의 바이트가 타일 번호이다.
; 화면 그림이 아니라 지형 판정에 쓰는 지도 자료를 바꾼다.
z_obj_b_part_fill_ring:
                                    ; 1:76DB exx                                HL = 부품 +1
    jsr z_obj_b_part_read_copy_params_x ; 1:76DC call obj_b_part_read_copy_params   DE = 화면 위치, BC = 크기, L = 타일 번호
    lda g_vscroll_px                ; 1:76DF ld a,(g_vscroll_px)                앞에서 더한 세로 스크롤
    eor #$FF                        ; 1:76E2 neg                                부호를 바꿈
    inc a
    clc                             ; 1:76E4 add a,e                            스크롤을 빼서 화면 기준 Y로 되돌림
    adc zE1
    sta zE1                         ; 1:76E5 ld e,a
    lda zB1                         ; 1:76E6 ld a,b                             너비 (픽셀)
    lsr a                           ; 1:76E7 rrca                               8로 나눔
    lsr a                           ; 1:76E8 rrca
    lsr a                           ; 1:76E9 rrca
    and #$1F                        ; 1:76EA and 01fh                           너비 (타일 수)
    sta zB1                         ; 1:76EC ld b,a
    lda zC1                         ; 1:76ED ld a,c                             높이 (픽셀)
    lsr a                           ; 1:76EE rrca                               8로 나눔
    lsr a                           ; 1:76EF rrca
    lsr a                           ; 1:76F0 rrca
    and #$1F                        ; 1:76F1 and 01fh                           높이 (타일 수)
    sta zC1                         ; 1:76F3 ld c,a
    lda zL1                         ; 1:76F4 ld a,l                             채울 타일 번호
    jmp z_ring_fill_tile_rect_x     ; 1:76F5 jp ring_fill_tile_rect             ring_fill_tile_rect가 스크롤을 다시 더함

; HL부터 4바이트 간격으로 B개를 읽어 A 이하인 첫 바이트를 찾는다.
; 부품 종류 5·6에서만 오고, 결과를 쓰는 곳이 없다.
z_L_76F8:
    ldx #<$0004                     ; 1:76F8 ld de,00004h                       읽는 간격 4바이트
    stx zE0
    stz zD0
z_L_76FB:
    cmp (zHL0)                      ; 1:76FB cp (hl)
    bcc r1_76FC                     ; 1:76FC ret nc                             값이 A 이하이면 끝
    rmb0 zXP
    rts
r1_76FC:
    clc                             ; 1:76FD add hl,de                          다음 바이트
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
    dec zB0                         ; 1:76FE djnz L_76FB
    bne z_L_76FB
    rmb0 zXP                        ; 1:7700 ret
    rts

; ---- ending_st0_setup_scene1   원본 6:AD2E  (원본 파일 CD2Eh)
; 엔딩 단계 0: 화면을 어둡게 한 뒤 비행 장면의 타일과 배경을 만든다.
; 페이드가 끝날 때까지 매 틱 다시 들어온다. 끝나면 대기 30을 넣고 다음 단계로 간다.
z_ending_st0_setup_scene1:
    jsr z_ending_transition         ; 6:AD2E call ending_transition             g_ending_fade_in = 0이므로 어두워지는 쪽
    lda g_ending_fade_done          ; 6:AD31 ld a,(g_ending_fade_done)          페이드가 끝났는지
                                    ; 6:AD34 or a
    bne r6_AD35                     ; 6:AD35 ret z                              아직 어두워지는 중
    rmb0 zXP
    rts
r6_AD35:
                                    ; 6:AD36 call map_setup                     스크롤 변수 초기화
    jsr z_screen_clear_and_enable   ; 6:AD39 call screen_clear_and_enable       화면을 지우고 표시를 켠다
    ldx #<$0F07                     ; 6:AD3C ld bc,00f07h                       R#7 = 0Fh: 화면 바깥 색을 15번으로
    stx zC0
    ldx #>$0F07
    stx zB0
    jsr q_WRTVDP                    ; 6:AD3F call WRTVDP
    jsr z_load_ending_tiles_picture1 ; 6:AD42 call load_ending_tiles_picture1    비행 장면의 타일을 페이지 1에 올린다
    lda #$05                        ; 6:AD45 ld a,005h                          복사 원본과 대상 모두 페이지 1
    sta g_vdp_copy_page             ; 6:AD47 ld (g_vdp_copy_page),a
    ldx #<(d_tilemap_ending_phoenix) ; 6:AD4A ld hl,tilemap_ending_phoenix       불사조 3장 그림의 타일 배치
    stx zL0
    ldx #>(d_tilemap_ending_phoenix)
    stx zH0
    ldx #<$1808                     ; 6:AD4D ld bc,01808h                       24열 x 8행
    stx zC0
    ldx #>$1808
    stx zB0
    ldx #<$0090                     ; 6:AD50 ld de,00090h                       놓을 자리 x=0, y=90h
    stx zE0
    stz zD0
    jsr z_draw_map_tile_rect        ; 6:AD53 call draw_map_tile_rect            페이지 1에 불사조 그림을 조립
    jsr z_ending_clear_map_ring     ; 6:AD56 call ending_clear_map_ring         배경 링 버퍼를 타일 0으로
    jsr z_ending_put_tile_strip_32x3 ; 6:AD59 call ending_put_tile_strip_32x3    아래쪽 띠 그림
    jsr z_blit_ring_to_screen       ; 6:AD5C call blit_ring_to_screen           링 버퍼 32x32타일을 화면에 그린다
    lda #$1E                        ; 6:AD5F ld a,01eh                          다음 단계의 대기 30틱
    bra z_b06_L_ADAE                ; 6:AD61 jr b06_L_ADAE

; ---- ending_st1_init_flight_objects   원본 6:AD63  (원본 파일 CD63h)
; 엔딩 단계 1: 30틱을 기다린 뒤 스프라이트 패턴을 올리고 비행 장면의 객체를 만든다.
z_ending_st1_init_flight_objects:
    ldx #<g_countdown               ; 6:AD63 ld hl,g_countdown                  단계 0이 넣은 30부터 감소
    stx zL0
    ldx #>g_countdown
    stx zH0
    lda (zHL0)                      ; 6:AD66 dec (hl)
    dec a
    sta (zHL0)
    beq r6_AD67                     ; 6:AD67 ret nz                             아직 대기 중
    rmb0 zXP
    rts
r6_AD67:
    ldx #<$0000                     ; 6:AD68 ld hl,spritescript_b07_604C        엔딩용 스프라이트 패턴 목록(뱅크 7)
    stx zL0
    ldx #>$0000
    stx zH0
    jsr q_sprite_script_run_banked  ; 6:AD6B call sprite_script_run_banked
    jsr z_ending_clear_type31_33_sprite_base ; 6:AD6E call ending_clear_type31_33_sprite_base 타입 31h~33h의 패턴 시작 번호 = 0
    jsr z_ending_init_objects       ; 6:AD71 call ending_init_objects           주인공과 별 8개, 타이머 준비
    bra z_ending_next_step          ; 6:AD74 jr ending_next_step                단계 2로

; ---- ending_st2_fade_in   원본 6:AD76  (원본 파일 CD76h)
; 엔딩 단계 2: 객체를 움직이면서 비행 장면의 팔레트로 밝아진다. 끝나면 단계 3.
z_ending_st2_fade_in:
    jsr z_ending_update_objects     ; 6:AD76 call ending_update_objects
    bbr0 zXP,*+4
    jmp z_i6_AD79_x
    ldx #<(d_palette_ending_B0A0)   ; 6:AD79 ld hl,palette_ending_B0A0          비행 장면의 목표 팔레트
    stx zL0
    ldx #>(d_palette_ending_B0A0)
    stx zH0
    jsr z_ending_transition_with_flag_cd83 ; 6:AD7C call ending_transition_with_flag_cd83
    lda g_ending_fade_done          ; 6:AD7F ld a,(g_ending_fade_done)          페이드가 끝났는지
                                    ; 6:AD82 or a
    bne r6_AD83                     ; 6:AD83 ret z                              아직 밝아지는 중
    rmb0 zXP
    rts
r6_AD83:
    bra z_ending_next_step          ; 6:AD84 jr ending_next_step                단계 3으로

; ---- ending_st3_flight   원본 6:AD86  (원본 파일 CD86h)
; 엔딩 단계 3: 비행 장면을 진행한다.
; 다음 단계로 넘기는 일은 비행 대본의 마지막 항목(명령 5 = ending_next_step)이 한다.
z_ending_st3_flight:
    jsr z_ending_flight_update      ; 6:AD86 call ending_flight_update          가속, 스크롤, 대본 처리
    jmp z_ending_update_objects     ; 6:AD89 jp ending_update_objects           객체 갱신과 스프라이트 표시

; ---- ending_st4_setup_scene2   원본 6:AD8C  (원본 파일 CD8Ch)
; 엔딩 단계 4: 어두워진 뒤 둘째 장면의 그림을 그리고 반짝이는 별을 만든다.
; 끝나면 15틱 대기를 넣고 단계 5로 간다.
z_ending_st4_setup_scene2:
    jsr z_ending_update_objects     ; 6:AD8C call ending_update_objects         어두워지는 동안에도 객체를 움직인다
    bbr0 zXP,*+4
    jmp z_i6_AD8F_x
    jsr z_ending_transition         ; 6:AD8F call ending_transition             어두워지는 쪽 페이드
    lda g_ending_fade_done          ; 6:AD92 ld a,(g_ending_fade_done)          페이드가 끝났는지
                                    ; 6:AD95 or a
    bne r6_AD96                     ; 6:AD96 ret z                              아직 어두워지는 중
    rmb0 zXP
    rts
r6_AD96:
                                    ; 6:AD97 call map_setup                     스크롤 변수 초기화
    jsr z_screen_clear_and_enable   ; 6:AD9A call screen_clear_and_enable       화면을 지우고 표시를 켠다
    jsr z_load_ending_tiles_picture2 ; 6:AD9D call load_ending_tiles_picture2    둘째 장면의 타일
    jsr z_ending_clear_map_ring     ; 6:ADA0 call ending_clear_map_ring         배경 링 버퍼를 타일 0으로
    jsr z_ending_put_tile_block_16x14 ; 6:ADA3 call ending_put_tile_block_16x14   16열 x 14행 그림을 놓는다
    jsr z_blit_ring_to_screen       ; 6:ADA6 call blit_ring_to_screen           링 버퍼 전체를 화면에 그린다
    jsr z_ending_spawn_sparkles     ; 6:ADA9 call ending_spawn_sparkles         타입 33h 객체 10개
    lda #$0F                        ; 6:ADAC ld a,00fh                          다음 단계의 대기 15틱

; 여러 단계가 함께 쓰는 끝부분: A를 대기 틱으로 넣고 다음 단계로 간다.
; A = 0이면 먼저 1을 빼는 방식이라 256틱을 기다린다.
z_b06_L_ADAE:
    sta g_countdown                 ; 6:ADAE ld (g_countdown),a                 A = 다음 단계의 대기 틱

; ---- ending_next_step   원본 6:ADB1  (원본 파일 CDB1h)
; 엔딩 단계를 1 올린다. 비행 대본의 명령 5로도 불린다. 파괴: HL, F.
z_ending_next_step:
    ldx #<g_ending_step             ; 6:ADB1 ld hl,g_ending_step
    stx zL0
    ldx #>g_ending_step
    stx zH0
    lda (zHL0)                      ; 6:ADB4 inc (hl)
    inc a
    sta (zHL0)
    rmb0 zXP                        ; 6:ADB5 ret
    rts

; ---- ending_st_wait_countdown   원본 6:ADB6  (원본 파일 CDB6h)
; 엔딩 단계 5·10·16: g_countdown이 0이 될 때까지 기다린 뒤 다음 단계로 간다.
; 단계 8의 끝에서도 이리로 점프한다.
z_ending_st_wait_countdown:
    ldx #<g_countdown               ; 6:ADB6 ld hl,g_countdown                  이 단계 직전에 넣은 값부터 감소
    stx zL0
    ldx #>g_countdown
    stx zH0
    lda (zHL0)                      ; 6:ADB9 dec (hl)
    dec a
    sta (zHL0)
    beq r6_ADBA                     ; 6:ADBA ret nz                             아직 대기 중
    rmb0 zXP
    rts
r6_ADBA:
    bra z_ending_next_step          ; 6:ADBB jr ending_next_step

; ---- ending_st6_fade_in_text1   원본 6:ADBD  (원본 파일 CDBDh)
; 엔딩 단계 6: 글 장면의 팔레트로 밝아진 뒤 글 1쪽을 그린다. 다음 대기는 256틱.
z_ending_st6_fade_in_text1:
    jsr z_ending_update_objects     ; 6:ADBD call ending_update_objects
    bbr0 zXP,*+4
    jmp z_i6_ADC0_x
    ldx #<(d_palette_ending_B0C0)   ; 6:ADC0 ld hl,palette_ending_B0C0          글 장면의 목표 팔레트
    stx zL0
    ldx #>(d_palette_ending_B0C0)
    stx zH0
    jsr z_ending_transition_with_flag_cd83 ; 6:ADC3 call ending_transition_with_flag_cd83
    lda g_ending_fade_done          ; 6:ADC6 ld a,(g_ending_fade_done)          페이드가 끝났는지
                                    ; 6:ADC9 or a
    bne r6_ADCA                     ; 6:ADCA ret z                              아직 밝아지는 중
    rmb0 zXP
    rts
r6_ADCA:
    ldx #<(d_text_b06_A9D1)         ; 6:ADCB ld hl,text_b06_A9D1                글 1쪽
    stx zL0
    ldx #>(d_text_b06_A9D1)
    stx zH0
    jsr z_draw_text_list_scrolled   ; 6:ADCE call draw_text_list_scrolled
    cla                             ; 6:ADD1 xor a                              0을 넣으면 256틱 대기
    bra z_b06_L_ADAE                ; 6:ADD2 jr b06_L_ADAE

; ---- ending_st7_page_text   원본 6:ADD4  (원본 파일 CDD4h)
; 엔딩 단계 7: 글을 어둡게 했다가 다음 쪽을 그려 밝게 하기를 두 번 한다.
; g_ending_substep: 0 = 읽을 시간 대기, 1 = 어두워지고 새 쪽 그리기, 2 = 밝아지기.
; 3쪽이 다 밝아진 다음 틱에 단계 8로 간다. 이때 g_countdown은 0이라 단계 8이 256틱 이어진다.
z_ending_st7_page_text:
    jsr z_ending_update_objects     ; 6:ADD4 call ending_update_objects
    bbr0 zXP,*+4
    jmp z_i6_ADD7_x
    lda g_ending_substep            ; 6:ADD7 ld a,(g_ending_substep)            글 넘기기의 부단계
    dec a                           ; 6:ADDA dec a                              부단계 1이면 0, 2면 양수, 0이면 음수
    beq z_b06_L_ADFC                ; 6:ADDB jr z,b06_L_ADFC                    부단계 1: 어둡게
    bpl z_b06_L_AE1B                ; 6:ADDD jp p,b06_L_AE1B                    부단계 2: 밝게
    lda g_ending_page               ; 6:ADE0 ld a,(g_ending_page)               부단계 0: 지금 보이는 쪽
    cmp #$02                        ; 6:ADE3 cp 002h                            마지막 쪽(3쪽)까지 보였는지
    beq z_ending_next_step          ; 6:ADE5 jr z,ending_next_step              다 보였으면 단계 8로
    ldx #<g_countdown               ; 6:ADE7 ld hl,g_countdown                  한 쪽을 256틱 동안 보인다
    stx zL0
    ldx #>g_countdown
    stx zH0
    lda (zHL0)                      ; 6:ADEA dec (hl)
    dec a
    sta (zHL0)
    beq r6_ADEB                     ; 6:ADEB ret nz                             아직 읽는 시간
    rmb0 zXP
    rts
r6_ADEB:
    ldx #<g_ending_color12          ; 6:ADEC ld hl,g_ending_color12             색 12의 현재값 = 흰색
    stx zL0
    ldx #>g_ending_color12
    stx zH0
    lda #$77                        ; 6:ADEF ld (hl),077h                       77h = 빨강 7, 파랑 7
    sta (zHL0)
    inc zL0                         ; 6:ADF1 inc hl
    bne m6_ADF1
    inc zH0
m6_ADF1:
    lda #$07                        ; 6:ADF2 ld (hl),007h                       07h = 초록 7
    sta (zHL0)

; 색 바꾸기 횟수를 7로 놓고 부단계를 올린다(0에서 1, 1에서 2).
z_b06_L_ADF4:
    lda #$07                        ; 6:ADF4 ld a,007h                          7단계면 흰색과 검은색 사이를 다 간다
    sta g_ending_color_count        ; 6:ADF6 ld (g_ending_color_count),a
    jmp z_b06_L_AEE3                ; 6:ADF9 jp b06_L_AEE3                      부단계를 1 올린다

; 부단계 1: 글자 색을 다 어둡게 했으면 글 자리를 지우고 다음 쪽을 그린다.
z_b06_L_ADFC:
    jsr z_ending_fade_out_color12   ; 6:ADFC call ending_fade_out_color12
    beq r6_ADFF                     ; 6:ADFF ret nz                             아직 어두워지는 중
    rmb0 zXP
    rts
r6_ADFF:
    ldx #<$0090                     ; 6:AE00 ld hl,00090h                       지울 자리 x=0, y=90h
    stx zL0
    stz zH0
    ldx #<$0040                     ; 6:AE03 ld bc,00040h                       폭 256(0), 높이 40h
    stx zC0
    stz zB0
    cla                             ; 6:AE06 ld a,000h                          색 0으로 지운다
    jsr z_fill_rect_scrolled        ; 6:AE08 call fill_rect_scrolled
    ldx #<g_ending_page             ; 6:AE0B ld hl,g_ending_page                다음 쪽 번호
    stx zL0
    ldx #>g_ending_page
    stx zH0
    lda (zHL0)                      ; 6:AE0E inc (hl)
    inc a
    sta (zHL0)
    lda (zHL0)                      ; 6:AE0F ld a,(hl)
    ldx #<(d_tbl_text_ptr_b06_A9CB) ; 6:AE10 ld hl,tbl_text_ptr_b06_A9CB        글 쪽 주소 표
    stx zL0
    ldx #>(d_tbl_text_ptr_b06_A9CB)
    stx zH0
    jsr z_read_word_table_hl        ; 6:AE13 call read_word_table_hl            HL = 새 쪽의 주소
    jsr z_draw_text_list_scrolled   ; 6:AE16 call draw_text_list_scrolled       색 12가 검은색이라 아직 보이지 않는다(추정)
    bra z_b06_L_ADF4                ; 6:AE19 jr b06_L_ADF4

; 부단계 2: 글자 색을 다 밝게 했으면 부단계 0으로 돌아가 다시 256틱을 기다린다.
z_b06_L_AE1B:
    jsr z_ending_fade_in_color12    ; 6:AE1B call ending_fade_in_color12
    beq r6_AE1E                     ; 6:AE1E ret nz                             아직 밝아지는 중
    rmb0 zXP
    rts
r6_AE1E:
    cla                             ; 6:AE1F xor a
    sta g_countdown                 ; 6:AE20 ld (g_countdown),a                 0 = 256틱 대기
    sta g_ending_substep            ; 6:AE23 ld (g_ending_substep),a            부단계 0으로
    rmb0 zXP                        ; 6:AE26 ret
    rts

; ---- ending_st8_wait_hidden_key   원본 6:AE27  (원본 파일 CE27h)
; 엔딩 단계 8: 256틱 동안 기다리며 HOME 키를 살핀다. 대기가 끝나면 단계 9로 간다.
; 숨은 메시지가 나오면 대기가 처음부터 다시 시작된다.
z_ending_st8_wait_hidden_key:
    jsr z_ending_update_objects     ; 6:AE27 call ending_update_objects
    bbr0 zXP,*+4
    jmp z_i6_AE2A_x
    lda g_ending_secret_shown       ; 6:AE2A ld a,(g_ending_secret_shown)       숨은 메시지를 이미 보였는지
                                    ; 6:AE2D and a
    bne r6_AE2E                     ; 6:AE2E call z,ending_hidden_message       아직이면 HOME 키 확인
    jsr z_ending_hidden_message
r6_AE2E:
    jmp z_ending_st_wait_countdown  ; 6:AE31 jp ending_st_wait_countdown        대기 1 감소, 0이면 다음 단계

; ---- ending_st9_setup_scene3   원본 6:AE5B  (원본 파일 CE5Bh)
; 엔딩 단계 9: 어두워진 뒤 제목 로고 화면을 만든다. 단계 10이 30틱 기다린다.
z_ending_st9_setup_scene3:
    jsr z_ending_transition         ; 6:AE5B call ending_transition             어두워지는 쪽 페이드
    lda g_ending_fade_done          ; 6:AE5E ld a,(g_ending_fade_done)          페이드가 끝났는지
                                    ; 6:AE61 or a
    bne r6_AE62                     ; 6:AE62 ret z                              아직 어두워지는 중
    rmb0 zXP
    rts
r6_AE62:
                                    ; 6:AE63 call map_setup                     스크롤 변수 초기화
    jsr z_screen_clear_and_enable   ; 6:AE66 call screen_clear_and_enable       화면을 지우고 표시를 켠다
    ldx #<$0006                     ; 6:AE69 ld hl,tilescript_title_logo        제목 로고 타일의 스크립트(뱅크 4)
    stx zL0
    ldx #>$0006
    stx zH0
                                    ; 6:AE6C ld a,004h                          타일을 올릴 위치: 페이지 1의 처음
    jsr q_load_tiles_at_block       ; 6:AE6E call load_tiles_at_block
    ldx #<$5020                     ; 6:AE71 ld de,05020h                       첫째 로고 「火の鳥」의 위치 x=50h, y=20h
    stx zE0
    ldx #>$5020
    stx zD0
    ldx #<$6050                     ; 6:AE74 ld hl,06050h                       둘째 로고 「鳳凰編」의 위치 x=60h, y=50h
    stx zL0
    ldx #>$6050
    stx zH0
    jsr z_draw_title_logo           ; 6:AE77 call draw_title_logo               두 로고를 화면에 그린다
    lda #$1E                        ; 6:AE7A ld a,01eh                          다음 단계의 대기 30틱
    jmp z_b06_L_ADAE                ; 6:AE7C jp b06_L_ADAE

; ---- ending_st11_fade_in_draw_block   원본 6:AE7F  (원본 파일 CE7Fh)
; 엔딩 단계 11: 화면이 밝아진 뒤 「完」을 그린다. 다음 대기는 256틱.
z_ending_st11_fade_in_draw_block:
    ldx #<(d_palette_ending_B0C0)   ; 6:AE7F ld hl,palette_ending_B0C0          글 장면과 같은 목표 팔레트
    stx zL0
    ldx #>(d_palette_ending_B0C0)
    stx zH0
    jsr z_ending_transition_with_flag_cd83 ; 6:AE82 call ending_transition_with_flag_cd83
    lda g_ending_fade_done          ; 6:AE85 ld a,(g_ending_fade_done)          페이드가 끝났는지
                                    ; 6:AE88 or a
    bne r6_AE89                     ; 6:AE89 ret z                              아직 밝아지는 중
    rmb0 zXP
    rts
r6_AE89:
    jsr z_ending_copy_32x32_block_to_screen ; 6:AE8A call ending_copy_32x32_block_to_screen 32x32픽셀 글자 「完」
    cla                             ; 6:AE8D xor a                              0 = 256틱 대기
    jmp z_b06_L_ADAE                ; 6:AE8E jp b06_L_ADAE

; ---- ending_st12_wait_queue_song67   원본 6:AE91  (원본 파일 CE91h)
; 엔딩 단계 12: 「完」을 256틱 보인다. 남은 틱이 90일 때 사운드 67h를 예약한다.
z_ending_st12_wait_queue_song67:
    ldx #<g_countdown               ; 6:AE91 ld hl,g_countdown                  0에서 시작해 256틱
    stx zL0
    ldx #>g_countdown
    stx zH0
    lda (zHL0)                      ; 6:AE94 dec (hl)
    dec a
    sta (zHL0)
    beq z_b06_L_AEA1                ; 6:AE95 jr z,b06_L_AEA1                    대기 끝
    lda (zHL0)                      ; 6:AE97 ld a,(hl)
    cmp #$5A                        ; 6:AE98 cp 05ah                            90틱이 남은 때인지
    beq r6_AE9A                     ; 6:AE9A ret nz                             그 밖의 틱은 할 일 없음
    rmb0 zXP
    rts
r6_AE9A:
    lda #$67                        ; 6:AE9B ld a,067h                          페이드아웃 뒤에 재생할 사운드
    sta g_snd_fade_next_id          ; 6:AE9D ld (g_snd_fade_next_id),a
    rmb0 zXP                        ; 6:AEA0 ret
    rts

; 대기가 끝나면 자막의 부단계를 0으로 하고 단계 13으로 간다.
z_b06_L_AEA1:
    cla                             ; 6:AEA1 xor a
    sta g_ending_substep            ; 6:AEA2 ld (g_ending_substep),a            자막 부단계 0부터
    lda #$08                        ; 6:AEA5 ld a,008h                          자막이 나오기 전의 대기 횟수 8 (32틱 단위)
    jmp z_b06_L_ADAE                ; 6:AEA7 jp b06_L_ADAE

; ---- ending_st13_scroll_credits   원본 6:AEAA  (원본 파일 CEAAh)
; 엔딩 단계 13: 제작진 자막을 매 틱 0.5픽셀씩 위로 올린다. 객체는 갱신하지 않는다.
; 32틱(16픽셀)마다 새 줄 자리를 지우고 부단계 하나를 처리한다.
z_ending_st13_scroll_credits:
    ldx g_scroll_fine               ; 6:AEAA ld hl,(g_scroll_fine)
    stx zL0
    ldx g_scroll_fine+1
    stx zH0
    ldx #<$0080                     ; 6:AEAD ld de,00080h                       0.5픽셀 (8.8 고정소수점)
    stx zE0
    stz zD0
    clc                             ; 6:AEB0 add hl,de
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    ldx zL0                         ; 6:AEB1 ld (g_scroll_fine),hl              스크롤 값이 늘면 그림이 위로 올라간다
    stx g_scroll_fine
    ldx zH0
    stx g_scroll_fine+1
                                    ; 6:AEB4 call vdp_apply_vscroll             세로 스크롤을 VDP에 반영
                                    ; 6:AEB7 call sprite_table_flip             스프라이트 표 교대
    jsr q_sprite_upload             ; 6:AEBA call sprite_upload
    lda g_play_frame_counter        ; 6:AEBD ld a,(g_play_frame_counter)        32틱에 한 번만
    and #$1F                        ; 6:AEC0 and 01fh
    beq r6_AEC2                     ; 6:AEC2 ret nz                             이번 틱은 스크롤만
    rmb0 zXP
    rts
r6_AEC2:
    ldx #<$00F0                     ; 6:AEC3 ld hl,000f0h                       x=0, y=F0h (화면 아래쪽 바깥)
    stx zL0
    stz zH0
    ldx #<$0010                     ; 6:AEC6 ld bc,00010h                       폭 256(0), 높이 16
    stx zC0
    stz zB0
    cla                             ; 6:AEC9 ld a,000h                          색 0으로 지운다
    jsr z_fill_rect_scrolled        ; 6:AECB call fill_rect_scrolled
    lda g_ending_substep            ; 6:AECE ld a,(g_ending_substep)            자막 부단계 0~4
    asl a                           ; 6:AED1 call jump_inline_table             바로 뒤 표의 A번째 주소로 점프
    tax
    jmp (t_6_AED1,x)

; ---- ending_credits_sub0_wait   원본 6:AEDE  (원본 파일 CEDEh)
; 자막 부단계 0: g_countdown번(8 x 32틱) 기다린 뒤 부단계를 올린다.
z_ending_credits_sub0_wait:
    ldx #<g_countdown               ; 6:AEDE ld hl,g_countdown                  32틱마다 1 감소
    stx zL0
    ldx #>g_countdown
    stx zH0
    lda (zHL0)                      ; 6:AEE1 dec (hl)
    dec a
    sta (zHL0)
    beq r6_AEE2                     ; 6:AEE2 ret nz                             아직 대기 중
    rmb0 zXP
    rts
r6_AEE2:

; g_ending_substep을 1 올린다. 단계 7의 글 넘기기도 함께 쓴다.
z_b06_L_AEE3:
    ldx #<g_ending_substep          ; 6:AEE3 ld hl,g_ending_substep
    stx zL0
    ldx #>g_ending_substep
    stx zH0
    lda (zHL0)                      ; 6:AEE6 inc (hl)
    inc a
    sta (zHL0)
    rmb0 zXP                        ; 6:AEE7 ret
    rts

; ---- ending_credits_sub1_print_list1   원본 6:AEE8  (원본 파일 CEE8h)
; 자막 부단계 1: 첫 묶음(STAFF~AND YOU)에서 다음 줄을 출력한다. 아래로 이어진다.
z_ending_credits_sub1_print_list1:
    ldx #<(d_tbl_credit_list1_base) ; 6:AEE8 ld hl,tbl_credit_list1_base        줄 번호가 1부터라 표보다 2바이트 앞이 기준
    stx zL0
    ldx #>(d_tbl_credit_list1_base)
    stx zH0

; ---- ending_print_next_credit_line   원본 6:AEEB  (원본 파일 CEEBh)
; 자막의 다음 줄을 화면 아래쪽(y=D8h)에 그린다. 묶음의 끝이면 부단계를 올린다.
; 입력: HL = 묶음의 기준 주소(항목 n = HL + 2n). 출력: g_credit_line + 1, g_countdown = 9.
; 호출: ending_credits_sub3_print_list2. ending_credits_sub1_print_list1에서도 이어진다.
z_ending_print_next_credit_line:
    lda g_credit_line               ; 6:AEEB ld a,(g_credit_line)               이번에 그릴 줄 번호 (1부터)
    inc a                           ; 6:AEEE inc a
    sta g_credit_line               ; 6:AEEF ld (g_credit_line),a
    jsr z_read_word_table_hl        ; 6:AEF2 call read_word_table_hl            HL = 문자열 주소, 끝이면 FFFFh
    lda zH0                         ; 6:AEF5 ld a,h
    inc a                           ; 6:AEF6 inc a                              상위 바이트 FFh면 0이 되어 Z
    php                             ; 6:AEF7 ld a,009h                          묶음이 끝난 뒤의 대기 9 (ld는 플래그를 바꾸지 않는다)
    lda #$09
    plp
    sta g_countdown                 ; 6:AEF9 ld (g_countdown),a
    beq z_b06_L_AEE3                ; 6:AEFC jr z,b06_L_AEE3                    묶음 끝: 다음 부단계
    lda (zHL0)                      ; 6:AEFE ld d,(hl)                          문자열 첫 바이트 = x
    sta zD0
    inc zL0                         ; 6:AEFF inc hl
    bne m6_AEFF
    inc zH0
m6_AEFF:
    ldx #$D8                        ; 6:AF00 ld e,0d8h                          y = D8h, 보이는 화면 바로 아래
    stx zE0
    ldx #$FF                        ; 6:AF02 ld c,0ffh                          글자를 그대로 그리는 마스크 (0이면 지우기)
    stx zC0
    jmp z_draw_text_run_scrolled    ; 6:AF04 jp draw_text_run_scrolled

; ---- ending_credits_sub2_wait_reset   원본 6:AF07  (원본 파일 CF07h)
; 자막 부단계 2: 9 x 32틱 기다린 뒤 줄 번호를 0으로 되돌려 둘째 묶음을 준비한다.
z_ending_credits_sub2_wait_reset:
    ldx #<g_countdown               ; 6:AF07 ld hl,g_countdown                  32틱마다 1 감소
    stx zL0
    ldx #>g_countdown
    stx zH0
    lda (zHL0)                      ; 6:AF0A dec (hl)
    dec a
    sta (zHL0)
    beq r6_AF0B                     ; 6:AF0B ret nz                             아직 대기 중
    rmb0 zXP
    rts
r6_AF0B:
    cla                             ; 6:AF0C xor a
    sta g_credit_line               ; 6:AF0D ld (g_credit_line),a               둘째 묶음도 1번 줄부터
    bra z_b06_L_AEE3                ; 6:AF10 jr b06_L_AEE3                      부단계 3으로

; ---- ending_credits_sub3_print_list2   원본 6:AF12  (원본 파일 CF12h)
; 자막 부단계 3: 둘째 묶음(PRESENTED~©KONAMI 1987)에서 다음 줄을 출력한다.
; 대기 횟수를 9 대신 5로 덮어쓰므로 묶음이 끝난 뒤 5 x 32틱을 기다린다.
z_ending_credits_sub3_print_list2:
    ldx #<(d_tbl_credit_list2_ptr)  ; 6:AF12 ld hl,tbl_credit_list2_ptr         첫 묶음의 끝표 자리가 기준
    stx zL0
    ldx #>(d_tbl_credit_list2_ptr)
    stx zH0
    jsr z_ending_print_next_credit_line ; 6:AF15 call ending_print_next_credit_line
    lda #$05                        ; 6:AF18 ld a,005h                          ending_print_next_credit_line이 넣은 9를 바꾼다
    sta g_countdown                 ; 6:AF1A ld (g_countdown),a
    rmb0 zXP                        ; 6:AF1D ret
    rts

; ---- ending_credits_sub4_wait_done   원본 6:AF1E  (원본 파일 CF1Eh)
; 자막 부단계 4: 5 x 32틱 기다린 뒤 대기 120을 넣고 단계 14로 간다. 스크롤은 멈춘다.
z_ending_credits_sub4_wait_done:
    ldx #<g_countdown               ; 6:AF1E ld hl,g_countdown                  32틱마다 1 감소
    stx zL0
    ldx #>g_countdown
    stx zH0
    lda (zHL0)                      ; 6:AF21 dec (hl)
    dec a
    sta (zHL0)
    beq r6_AF22                     ; 6:AF22 ret nz                             아직 대기 중
    rmb0 zXP
    rts
r6_AF22:
    lda #$78                        ; 6:AF23 ld a,078h                          다음 단계의 대기 120틱
    jmp z_b06_L_ADAE                ; 6:AF25 jp b06_L_ADAE

; ---- ending_st15_queue_song74   원본 6:AF28  (원본 파일 CF28h)
; 엔딩 단계 15: 페이드아웃 뒤에 재생할 사운드 74h를 예약하고 대기 90을 넣는다.
; 단계 16이 90틱을 기다리고, 단계 17이 부팅 순서로 돌아간다.
z_ending_st15_queue_song74:
    lda #$74                        ; 6:AF28 ld a,074h                          사운드 74h
    sta g_snd_fade_next_id          ; 6:AF2A ld (g_snd_fade_next_id),a
    lda #$5A                        ; 6:AF2D ld a,05ah                          다음 단계의 대기 90틱
    jmp z_b06_L_ADAE                ; 6:AF2F jp b06_L_ADAE

; ---- ending_st14_wait_after_credits   원본 6:AF32  (원본 파일 CF32h)
; 엔딩 단계 14: 마지막 자막이 멈춘 화면을 120틱 보인다.
; 끝에 넣는 대기값 10은 다음 틱에 단계 15가 90으로 덮어써 쓰이지 않는다.
z_ending_st14_wait_after_credits:
    ldx #<g_countdown               ; 6:AF32 ld hl,g_countdown                  단계 13이 넣은 120부터 감소
    stx zL0
    ldx #>g_countdown
    stx zH0
    lda (zHL0)                      ; 6:AF35 dec (hl)
    dec a
    sta (zHL0)
    beq r6_AF36                     ; 6:AF36 ret nz                             아직 대기 중
    rmb0 zXP
    rts
r6_AF36:
    lda #$0A                        ; 6:AF37 ld a,00ah                          쓰이지 않는 값
    jmp z_b06_L_ADAE                ; 6:AF39 jp b06_L_ADAE

; ---- ending_update_objects   원본 6:AF7A  (원본 파일 CF7Ah)
; 엔딩에서 매 틱 하는 객체 처리: 스크롤 반영, 객체 A와 B 갱신, 스프라이트 전송.
; 플레이 중의 갱신과 달리 플레이어, 탄, 아이템은 처리하지 않는다. 파괴: 전체로 보면 된다.
z_ending_update_objects:
                                    ; 6:AF7A call vdp_apply_vscroll             세로 스크롤을 VDP에 반영
                                    ; 6:AF7D call sprite_table_flip             스프라이트 표 교대
    jsr z_play_latch_destroy_freeze_requests ; 6:AF80 call play_latch_destroy_freeze_requests 일괄 파괴와 스크롤 정지 요청 정리
    jsr z_enemyA_update_slots       ; 6:AF83 call enemyA_update_slots           객체 A: 동작과 이동
    jsr z_enemyA_apply_shapes       ; 6:AF86 call enemyA_apply_shapes           객체 A: 모양 번호를 스프라이트 배치로
    jsr z_enemyA_sprites_to_sat     ; 6:AF89 call enemyA_sprites_to_sat         객체 A: 좌표를 스프라이트 속성으로
    jsr z_enemyB_update_all         ; 6:AF8C call enemyB_update_all             객체 B: 불사조
    jsr z_enemyB_draw_all           ; 6:AF8F call enemyB_draw_all               객체 B: 바뀐 부품을 화면에 그린다
    bbr0 zXP,*+4
    jmp z_i6_AF92_x
    jsr q_sprite_upload             ; 6:AF92 call sprite_upload                 스프라이트 속성을 VRAM으로
    rmb0 zXP                        ; 6:AF95 ret
    rts

; ---- ending_flight_spawn_objB09   원본 6:AFEB  (원본 파일 CFEBh)
; 비행 대본 명령 2: 객체 B 종류 9(불사조)를 만든다.
z_ending_flight_spawn_objB09:
    ldx #$09                        ; 6:AFEB ld b,009h                          객체 B 종류 9
    stx zB0
    jmp z_spawn_obj_b_kind_from_b   ; 6:AFED jp spawn_obj_b_kind_from_b

; ---- ending_flight_inc_objB09_state   원본 6:AFF0  (원본 파일 CFF0h)
; 비행 대본 명령 3·4: 불사조의 상태를 1 올린다(0 점멸, 1 표시, 2 퇴장).
; 객체 B가 불사조 하나뿐이라 항상 0번 칸이다.
z_ending_flight_inc_objB09_state:
    ldx #<g_enemyB_state            ; 6:AFF0 ld hl,g_enemyB_state               객체 B 0번 칸의 상태
    stx zL0
    ldx #>g_enemyB_state
    stx zH0
    lda (zHL0)                      ; 6:AFF3 inc (hl)
    inc a
    sta (zHL0)
    rts                             ; 6:AFF4 ret

; ---- objA_upd_31   원본 6:B125  (원본 파일 D125h)
; 객체 A 타입 31h(엔딩의 주인공)의 갱신. y = CCh - (작업 영역 0의 거리 - 작업 영역 1의 거리).
; 주인공 쪽이 8틱 먼저 가속하므로 그 차이만큼 화면 위로 떠오른다(계산하면 y = 약 4Bh까지).
; 입력: IX = 객체. 출력: ix+2/+3(y 8.8). 파괴: AF, BC, DE, HL과 보조 레지스터.
; 호출: 뱅크 1의 객체 A 갱신 표(뱅크 6이 매핑된 엔딩에서만).
z_objA_upd_31:
    ldx #<g_ending_obj0             ; 6:B125 ld hl,g_ending_obj0                주인공 쪽 작업 영역
    stx zL0
    ldx #>g_ending_obj0
    stx zH0
    ldx #<$0017                     ; 6:B128 ld de,00017h                       +17h~+19h: 움직인 거리 (24비트, 하위 8비트가 소수부)
    stx zE0
    stz zD0
    clc                             ; 6:B12B add hl,de
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
    sax                             ; 6:B12C ld e,(hl)                          C:DE = 주인공 쪽 거리
    lda (zHL0)
    sta zE0
    sax
    inc zL0                         ; 6:B12D inc hl
    bne m6_B12D
    inc zH0
m6_B12D:
    sax                             ; 6:B12E ld d,(hl)
    lda (zHL0)
    sta zD0
    sax
    inc zL0                         ; 6:B12F inc hl
    bne m6_B12F
    inc zH0
m6_B12F:
    sax                             ; 6:B130 ld c,(hl)                          최상위 바이트
    lda (zHL0)
    sta zC0
    sax
                                    ; 6:B131 exx
    ldx #<g_ending_obj1             ; 6:B132 ld hl,g_ending_obj1                배경 쪽 작업 영역
    stx zL1
    ldx #>g_ending_obj1
    stx zH1
    ldx #<$0017                     ; 6:B135 ld de,00017h
    stx zE1
    stz zD1
    clc                             ; 6:B138 add hl,de
    sax
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
    sax
    sax                             ; 6:B139 ld e,(hl)                          C':DE' = 배경 쪽 거리
    lda (zHL1)
    sta zE1
    sax
    inc zL1                         ; 6:B13A inc hl
    bne m6_B13A
    inc zH1
m6_B13A:
    sax                             ; 6:B13B ld d,(hl)
    lda (zHL1)
    sta zD1
    sax
    inc zL1                         ; 6:B13C inc hl
    bne m6_B13C
    inc zH1
m6_B13C:
    sax                             ; 6:B13D ld c,(hl)                          최상위 바이트
    lda (zHL1)
    sta zC1
    sax
                                    ; 6:B13E exx
    jsr z_sub24_c_de_minus_shadow   ; 6:B13F call sub24_c_de_minus_shadow       C:DE = 두 거리의 차
    ldx zB0                         ; 6:B142 push bc                            차를 보조 레지스터로 옮긴다
    phx
    ldx zC0
    phx
    ldx zD0                         ; 6:B143 push de
    phx
    ldx zE0
    phx
                                    ; 6:B144 exx
    plx                             ; 6:B145 pop de
    stx zE1
    plx
    stx zD1
    plx                             ; 6:B146 pop bc
    stx zC1
    plx
    stx zB1
                                    ; 6:B147 exx
    ldx #<$00CC                     ; 6:B148 ld hl,000cch                       기준 y = CCh
    stx zL0
    stz zH0
    stz zE0                         ; 6:B14B ld e,000h
    ldx zL0                         ; 6:B14D ld d,l                             C:DE = 00CC00h (기준 y를 24비트로)
    stx zD0
    ldx zH0                         ; 6:B14E ld c,h
    stx zC0
    jsr z_sub24_c_de_minus_shadow   ; 6:B14F call sub24_c_de_minus_shadow       기준 y에서 차를 뺀다
    ldy #$02                        ; 6:B152 ld (ix+002h),e                     +2 y의 소수부
    lda zE0
    sta (zIX),y
    ldy #$03                        ; 6:B155 ld (ix+003h),d                     +3 y의 정수부
    lda zD0
    sta (zIX),y
    ldy #$11                        ; 6:B158 ld a,(ix+011h)                     +11h: 8에서 1까지 되풀이하는 카운터 (읽어 쓰는 곳을 찾지 못함)
    lda (zIX),y
    dec a                           ; 6:B15B dec a
    sta (zIX),y                     ; 6:B15C ld (ix+011h),a
    beq r6_B15F                     ; 6:B15F ret nz                             0이 되면 다시 8
    rts
r6_B15F:
    lda #$08                        ; 6:B160 ld (ix+011h),008h
    sta (zIX),y
    rts                             ; 6:B164 ret

; ---- objA_upd_32   원본 6:B174  (원본 파일 D174h)
; 객체 A 타입 32h(비행 장면의 별)의 갱신. 8틱마다 색을 바꾸고 배경 속도로 아래로 흐른다.
; 화면 아래(y >= D4h)로 나가면 y = 0으로 되돌린다. 입력: IX. 호출: 뱅크 1의 객체 A 갱신 표.
z_objA_upd_32:
    ldx #$08                        ; 6:B174 ld b,008h                          위상의 bit3이 0인 8틱 동안
    stx zB0
    ldx #<(d_tbl_objA32_colors)     ; 6:B176 ld de,tbl_objA32_colors            이 색을 쓰고, 나머지 8틱은 기본 색
    stx zE0
    ldx #>(d_tbl_objA32_colors)
    stx zD0
    jsr z_anim_colors               ; 6:B179 call anim_colors
    ldx #<g_ending_obj1             ; 6:B17C ld hl,g_ending_obj1                배경 쪽 작업 영역
    stx zL0
    ldx #>g_ending_obj1
    stx zH0
    ldx #<$0007                     ; 6:B17F ld de,00007h                       +7/+8: 속도 (8.8)
    stx zE0
    stz zD0
    clc                             ; 6:B182 add hl,de
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    lda (zHL0)                      ; 6:B183 ld e,(hl)                          DE = 배경 쪽 속도
    sta zE0
    inc zL0                         ; 6:B184 inc hl
    bne m6_B184
    inc zH0
m6_B184:
    lda (zHL0)                      ; 6:B185 ld d,(hl)
    sta zD0
    jsr z_scale_de_by_7_8_per_object_slot ; 6:B186 call scale_de_by_7_8_per_object_slot 객체 칸마다 속도를 조금씩 다르게
    jsr z_set_vy                    ; 6:B189 call set_vy                        y 속도로 넣는다. 이동은 공통 처리가 한다
    ldy #$03                        ; 6:B18C ld a,(ix+003h)
    lda (zIX),y
    cmp #$D4                        ; 6:B18F cp 0d4h                            보이는 화면의 아래 끝(212)
    bcs r6_B191                     ; 6:B191 ret c                              아직 화면 안
    rts
r6_B191:
    cla                             ; 6:B192 xor a
    sta (zIX),y                     ; 6:B193 ld (ix+003h),a                     위쪽 끝에서 다시 시작
    rts                             ; 6:B196 ret

; ---- objA_init_32   원본 6:B1B6  (원본 파일 D1B6h)
; 객체 A 타입 32h의 초기화. 모양 53h를 정하고 b06_L_B392에서 색 변화의 위상을 정한다.
z_objA_init_32:
    ldy #$10                        ; 6:B1B6 ld (ix+010h),053h                  +10h 모양 번호
    lda #$53
    sta (zIX),y
    jmp z_b06_L_B392                ; 6:B1BA jp b06_L_B392                      색 변화 위상을 난수로

; ---- objA_init_31   원본 6:B1BD  (원본 파일 D1BDh)
; 객체 A 타입 31h의 초기화. 속도로 움직이는 공통 처리를 끄고 처음 y와 모양을 정한다.
z_objA_init_31:
    cla                             ; 6:B1BD xor a
    ldy #$06                        ; 6:B1BE ld (ix+006h),a                     +6 = 0: 좌표를 갱신 루틴이 직접 정한다
    sta (zIX),y
    ldy #$11                        ; 6:B1C1 ld (ix+011h),008h                  +11h 카운터 (용도 미확인)
    lda #$08
    sta (zIX),y
    ldy #$10                        ; 6:B1C5 ld (ix+010h),052h                  +10h 모양 번호
    lda #$52
    sta (zIX),y
    ldy #$03                        ; 6:B1C9 ld (ix+003h),0cch                  +3 처음 y
    lda #$CC
    sta (zIX),y
    rts                             ; 6:B1CD ret

; ---- ending_flight_start_accel_obj1   원본 6:B256  (원본 파일 D256h)
; 비행 대본 명령 0: 주인공 쪽 작업 영역의 가속을 시작한다.
z_ending_flight_start_accel_obj1:
    ldx #<g_ending_obj0             ; 6:B256 ld ix,g_ending_obj0                주인공 쪽
    stx zIX
    ldx #>g_ending_obj0
    stx zIX+1
    bra z_b06_L_B260                ; 6:B25A jr b06_L_B260

; ---- ending_flight_start_accel_obj2   원본 6:B25C  (원본 파일 D25Ch)
; 비행 대본 명령 1: 배경 쪽 작업 영역의 가속을 시작한다. 파괴: AF, HL, IX.
z_ending_flight_start_accel_obj2:
    ldx #<g_ending_obj1             ; 6:B25C ld ix,g_ending_obj1                배경 쪽
    stx zIX
    ldx #>g_ending_obj1
    stx zIX+1
z_b06_L_B260:
    ldx zIX+1                       ; 6:B260 push ix
    phx
    ldx zIX
    phx
    plx                             ; 6:B262 pop hl
    stx zL0
    plx
    stx zH0
    lda #$06                        ; 6:B263 ld a,006h                          +6: 이동 켜기 표시 (이 작업 영역에서는 읽지 않는다)
    clc                             ; 6:B265 add a,l
    adc zL0
    sta zL0                         ; 6:B266 ld l,a
    lda #$01                        ; 6:B267 ld (hl),001h
    sta (zHL0)
    lda #$05                        ; 6:B269 ld a,005h                          앞의 6에 5를 더해 +0Bh로
    clc                             ; 6:B26B add a,l
    adc zL0
    sta zL0                         ; 6:B26C ld l,a
    lda #$01                        ; 6:B26D ld (hl),001h                       가속 중 표시
    sta (zHL0)
    rts                             ; 6:B26F ret

; ---- objB_upd_09   원본 6:B270  (원본 파일 D270h)
; 객체 B 종류 9(엔딩 비행 장면의 불사조)의 갱신. +1의 상태로 나눠 처리한다.
; 호출: 뱅크 1의 객체 B 갱신 표 7568h(뱅크 6이 매핑된 엔딩에서만). 입력: IX = 객체.
z_objB_upd_09:
    jsr z_objB_flush_pending_parts  ; 6:B270 call objB_flush_pending_parts      +46h에 표시된 부품 중 화면 안의 것을 다시 그리게 한다
    ldy #$01                        ; 6:B273 ld a,(ix+001h)                     +1 상태 (비행 대본이 올린다)
    lda (zIX),y
    asl a                           ; 6:B276 call jump_inline_table             바로 뒤 표로 점프
    tax
    jmp (t_6_B276,x)

; ---- objB09_st0_blink   원본 6:B27F  (원본 파일 D27Fh)
; 불사조 상태 0: 2틱마다 불사조와 주인공을 함께 보였다 감췄다 한다.
; +46h는 다시 그릴 부품 표시. bit7·6 = 그림 위·아래 절반, bit5·4 = 지우기용 채우기.
z_objB09_st0_blink:
    jsr z_objB09_animate_4frames    ; 6:B27F call objB09_animate_4frames        날개 그림 갱신
    lda g_play_frame_counter        ; 6:B282 ld a,(g_play_frame_counter)
    lsr a                           ; 6:B285 rrca                               카운터의 bit1을 carry로
    bcc m6_B285
    ora #$80
m6_B285:
    lsr a                           ; 6:B286 rrca
    bcs z_b06_L_B293                ; 6:B287 jr c,b06_L_B293                    1이면 감추는 2틱
    lda #$01                        ; 6:B289 ld a,001h                          주인공(객체 A 0번 칸)의 표시를 켠다
    sta g_enemyA0_f14               ; 6:B28B ld (g_enemyA0_f14),a
    ldy #$46                        ; 6:B28E ld (ix+046h),0c0h                  불사조 위·아래 절반을 그린다
    lda #$C0
    sta (zIX),y
    rts                             ; 6:B292 ret

; 감추는 2틱.
z_b06_L_B293:
    cla                             ; 6:B293 xor a
    sta g_enemyA0_f14               ; 6:B294 ld (g_enemyA0_f14),a               +14h = 0이면 주인공을 그리지 않는다
    ldy #$46                        ; 6:B297 ld (ix+046h),030h                  불사조 자리를 색 FFh로 채워 지운다
    lda #$30
    sta (zIX),y
    rts                             ; 6:B29B ret

; ---- objB09_st1_show   원본 6:B29C  (원본 파일 D29Ch)
; 불사조 상태 1: 주인공은 감추고 불사조만 계속 보인다. 주인공이 불사조로 바뀐 모습이다.
z_objB09_st1_show:
    cla                             ; 6:B29C xor a
    sta g_enemyA0_f14               ; 6:B29D ld (g_enemyA0_f14),a               주인공을 감춘다
    jsr z_objB09_animate_4frames    ; 6:B2A0 call objB09_animate_4frames
    ldy #$46                        ; 6:B2A3 ld (ix+046h),0c0h                  위·아래 절반을 매 틱 다시 그린다
    lda #$C0
    sta (zIX),y
    rts                             ; 6:B2A7 ret

; ---- objB09_st2_leave_up   원본 6:B2A8  (원본 파일 D2A8h)
; 불사조 상태 2: 화면 전체를 틱마다 1픽셀 올리며 불사조를 화면 위로 내보낸다.
; 객체의 y도 1 줄여서 VRAM 안의 불사조 자리는 그대로이고 자취가 남지 않는다.
; bit7이나 bit6이 남아 있으면 그 절반이 화면 밖이라 그리지 못했다는 뜻이다.
; 알아 둘 점: obj_b_free로 가는 분기는 성립하지 않는다. 불사조는 y = FFh에서 멈춘 채 장면이 끝난다.
z_objB09_st2_leave_up:
    cla                             ; 6:B2A8 xor a
    sta g_enemyA0_f14               ; 6:B2A9 ld (g_enemyA0_f14),a               주인공을 감춘 채로 둔다
    ldy #$46                        ; 6:B2AC bit 7,(ix+046h)                    위 절반이 화면 밖인지
    lda (zIX),y
    and #$80
    beq r6_B2B0                     ; 6:B2B0 call nz,objB09_erase_all           밖이면 불사조 자리 전체를 지운다
    jsr z_objB09_erase_all
r6_B2B0:
    ldy #$46                        ; 6:B2B3 bit 6,(ix+046h)                    아래 절반도 화면 밖인지
    lda (zIX),y
    and #$40
    bne z_b06_L_B2E7                ; 6:B2B7 jr nz,b06_L_B2E7                   밖이면 더 움직이지 않는다
    lda (zIX),y                     ; 6:B2B9 ld a,(ix+046h)
    eor #$C0                        ; 6:B2BC xor 0c0h                           두 비트가 다 켜져 있으면 0
    bne *+5                         ; 6:B2BE jp z,obj_b_free                    bit6이 0일 때만 오므로 0이 될 수 없다
    jmp z_obj_b_free
    jsr z_objB09_animate_4frames    ; 6:B2C1 call objB09_animate_4frames
    ldy #$46                        ; 6:B2C4 ld (ix+046h),0c0h                  위·아래 절반을 다시 그린다
    sax
    lda #$C0
    sta (zIX),y
    sax
    ldx g_scroll_fine               ; 6:B2C8 ld hl,(g_scroll_fine)
    stx zL0
    ldx g_scroll_fine+1
    stx zH0
    stz zE0                         ; 6:B2CB ld de,00100h                       1픽셀 (8.8)
    ldx #>$0100
    stx zD0
    clc                             ; 6:B2CE add hl,de
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
    ldx zL0                         ; 6:B2CF ld (g_scroll_fine),hl              화면이 1픽셀 올라간다
    stx g_scroll_fine
    ldx zH0
    stx g_scroll_fine+1
    ldy #$03                        ; 6:B2D2 ld h,(ix+003h)                     HL = y 좌표 (8.8)
    sax
    lda (zIX),y
    sta zH0
    sax
    ldy #$02                        ; 6:B2D5 ld l,(ix+002h)
    sax
    lda (zIX),y
    sta zL0
    sax
                                    ; 6:B2D8 or a
    sec                             ; 6:B2D9 sbc hl,de                          y도 1픽셀 위로
    lda zL0
    sbc zE0
    sta zL0
    lda zH0
    sbc zD0
    sta zH0
    ldy #$03                        ; 6:B2DB ld (ix+003h),h
    lda zH0
    sta (zIX),y
    ldy #$02                        ; 6:B2DE ld (ix+002h),l
    lda zL0
    sta (zIX),y
    rts                             ; 6:B2E1 ret

; 아래 절반까지 화면 밖일 때. 부품 3(아래 절반 채우기)의 bit6을 켠다.
; 그리기는 bit7만 보므로 이 명령은 효과가 없다. bit7을 켜려던 실수로 보인다(추정).
z_b06_L_B2E7:
    ldy #$38                        ; 6:B2E7 set 6,(ix+038h)                    +38h 부품 3의 종류
    lda (zIX),y
    ora #$40
    sta (zIX),y
    rts                             ; 6:B2EB ret

; ---- objB_init_09   원본 6:B315  (원본 파일 D315h)
; 객체 B 종류 9(불사조)의 초기화. 위치를 정하고 부품 4개를 붙인다.
; 호출: 뱅크 1의 생성 표 737Eh(ending_flight_spawn_objB09가 만들 때). 입력: IX = 객체.
z_objB_init_09:
    jsr z_obj_b_init_slot           ; 6:B315 call obj_b_init_slot               객체 칸을 지우고 종류를 쓴다
    ldy #$05                        ; 6:B318 ld (ix+005h),060h                  +5 x (부품의 왼쪽 끝)
    lda #$60
    sta (zIX),y
    ldy #$03                        ; 6:B31C ld (ix+003h),060h                  +3 y (부품의 아래쪽 끝)
    lda #$60
    sta (zIX),y
    ldy #$06                        ; 6:B320 ld (ix+006h),001h                  +6 첫 갱신에서 바로 그림을 정하게
    lda #$01
    sta (zIX),y
    ldx #<(d_objB09_part_rec_0)     ; 6:B324 ld de,objB09_part_rec_0            부품 0: 그림 위 절반
    stx zE0
    ldx #>(d_objB09_part_rec_0)
    stx zD0
    jsr z_obj_b_load_part           ; 6:B327 call obj_b_load_part
    ldx #<(d_objB09_part_rec_1)     ; 6:B32A ld de,objB09_part_rec_1            부품 1: 그림 아래 절반
    stx zE0
    ldx #>(d_objB09_part_rec_1)
    stx zD0
    jsr z_obj_b_load_next_part      ; 6:B32D call obj_b_load_next_part
    ldx #<(d_objB09_part_rec_2)     ; 6:B330 ld de,objB09_part_rec_2            부품 2: 전체 지우기
    stx zE0
    ldx #>(d_objB09_part_rec_2)
    stx zD0
    jsr z_obj_b_load_next_part      ; 6:B333 call obj_b_load_next_part
    ldx #<(d_objB09_part_rec_3)     ; 6:B336 ld de,objB09_part_rec_3            부품 3: 아래 절반 지우기
    stx zE0
    ldx #>(d_objB09_part_rec_3)
    stx zD0
    jsr z_obj_b_load_next_part      ; 6:B339 call obj_b_load_next_part
    jmp z_obj_b_list_terminate      ; 6:B33C jp obj_b_list_terminate            부품 목록의 끝

; ---- objA_init_33   원본 6:B38A  (원본 파일 D38Ah)
; 객체 A 타입 33h의 초기화. 움직이지 않게 하고 모양 54h를 정한다.
z_objA_init_33:
    ldy #$06                        ; 6:B38A ld (ix+006h),000h                  +6 = 0: 이동하지 않음
    cla
    sta (zIX),y
    ldy #$10                        ; 6:B38E ld (ix+010h),054h                  +10h 모양 번호
    lda #$54
    sta (zIX),y

; 별이 저마다 다르게 반짝이도록 색 변화의 위상을 난수와 좌표로 정한다. 타입 32h도 함께 쓴다.
z_b06_L_B392:
    jsr z_rnd                       ; 6:B392 call rnd
    ldy #$03                        ; 6:B395 add a,(ix+003h)                    y를 더한다
    clc
    adc (zIX),y
    ldy #$05                        ; 6:B398 adc a,(ix+005h)                    x와 올림을 더한다
    adc (zIX),y
    ldy #$60                        ; 6:B39B ld (ix+060h),a                     +60h 색 변화 카운터
    sta (zIX),y
    rts                             ; 6:B39E ret

; ---- objA_upd_33   원본 6:B39F  (원본 파일 D39Fh)
; 객체 A 타입 33h(둘째 장면의 별)의 갱신. 8틱마다 색만 바꾼다.
; 호출: 뱅크 1의 객체 A 갱신 표(뱅크 6이 매핑된 엔딩에서만).
z_objA_upd_33:
    ldx #$08                        ; 6:B39F ld b,008h                          위상의 bit3으로 8틱씩 번갈아
    stx zB0
    ldx #<(d_tbl_objA33_colors)     ; 6:B3A1 ld de,tbl_objA33_colors            한쪽 8틱에 쓸 색, 나머지는 기본 색
    stx zE0
    ldx #>(d_tbl_objA33_colors)
    stx zD0
    jmp z_anim_colors               ; 6:B3A4 jp anim_colors

; SUPERBALL의 효과: C8DCh~C8EFh의 14h바이트를 1로 채운다. 채우기는 b06_L_B8EA를 함께 쓴다.
; [이식] 키워드 효과 코드의 시작.
;        원본 6:B8CC~B8CE: ld hl,g_item_hearts
z_P_KW16:
    ldx #<g_item_hearts             ; 6:B8CC ld hl,g_item_hearts
    stx zL0
    ldx #>g_item_hearts
    stx zH0
    ldx #<$0013                     ; 6:B8CF ld bc,00013h                       채울 바이트 수 - 1. 4바이트 칸 5개
    stx zC0
    stz zB0
    bra z_b06_L_B8EA                ; 6:B8D2 jr b06_L_B8EA                      1로 채우고 돌아감

; KINOOOIHITODANE의 효과: C88Ch~C8D3h의 48h바이트를 1로 채운다. 아래 채우기 코드로 이어진다.
; [이식] 키워드 효과 코드의 시작.
;        원본 6:B8E4~B8E6: ld hl,g_item_boss_door_keys
z_P_KW0:
    ldx #<g_item_boss_door_keys     ; 6:B8E4 ld hl,g_item_boss_door_keys
    stx zL0
    ldx #>g_item_boss_door_keys
    stx zH0
    ldx #<$0047                     ; 6:B8E7 ld bc,00047h                       채울 바이트 수 - 1. 4바이트 칸 18개
    stx zC0
    stz zB0

; HL부터 BC+1바이트를 1로 채운다. b06_L_B8EC로 들어오면 A의 값으로 채운다.
; 파괴: A, BC, DE, HL. 키워드 0, 6, 9, 16번의 효과가 함께 쓴다.
z_b06_L_B8EA:
    lda #$01                        ; 6:B8EA ld a,001h                          채울 값 = 1
z_b06_L_B8EC:
    ldx zH0                         ; 6:B8EC ld d,h                             DE = HL + 1 로 두고 겹치는 복사로 채운다
    stx zD0
    ldx zL0                         ; 6:B8ED ld e,l
    stx zE0
    inc zE0                         ; 6:B8EE inc de
    bne m6_B8EE
    inc zD0
m6_B8EE:
    sta (zHL0)                      ; 6:B8EF ld (hl),a                          첫 바이트를 써 두면
    jsr n_ldir0                     ; 6:B8F0 ldir                               뒤로 계속 복사됨
    rts                             ; 6:B8F2 ret

; z_P_KW1 = 원본 6:B902
; [이식] 키워드 효과 코드의 시작.
;        원본 6:B902~B903: ld a,001h
z_P_KW1:
    lda #$01                        ; 6:B902 ld a,001h
    sta g_cheat_big_pickups         ; 6:B904 ld (g_cheat_big_pickups),a         작은 것(타입 2Eh)도 큰 것(2Dh)으로 바뀜
    rts                             ; 6:B907 ret

; z_P_KW2 = 원본 6:B911
; [이식] 키워드 효과 코드의 시작.
;        원본 6:B911~B912: ld a,009h
z_P_KW2:
    lda #$09                        ; 6:B911 ld a,009h
    sta g_keep_equip_stock          ; 6:B913 ld (g_keep_equip_stock),a          장비 유지 횟수
    rts                             ; 6:B916 ret

; z_P_KW3 = 원본 6:B91D
; [이식] 키워드 효과 코드의 시작.
;        원본 6:B91D~B91E: ld a,003h
z_P_KW3:
    lda #$03                        ; 6:B91D ld a,003h
    sta g_item_speed_lv             ; 6:B91F ld (g_item_speed_lv),a             이동 속도 단계
    rts                             ; 6:B922 ret

; z_P_KW4 = 원본 6:B92E
; [이식] 키워드 효과 코드의 시작.
;        원본 6:B92E~B92F: ld a,0c8h
z_P_KW4:
    lda #$C8                        ; 6:B92E ld a,0c8h
    sta g_powerup_currency          ; 6:B930 ld (g_powerup_currency),a          무기 구입용 자원
    rts                             ; 6:B933 ret

; z_P_KW5 = 원본 6:B943
; [이식] 키워드 효과 코드의 시작.
;        원본 6:B943~B944: ld a,009h
z_P_KW5:
    lda #$09                        ; 6:B943 ld a,009h
    sta g_warp_tickets              ; 6:B945 ld (g_warp_tickets),a              스테이지 이동권
    rts                             ; 6:B948 ret

; z_P_KW6 = 원본 6:B958
; [이식] 키워드 효과 코드의 시작.
;        원본 6:B958~B95A: ld hl,g_item_speed_lv
z_P_KW6:
    ldx #<g_item_speed_lv           ; 6:B958 ld hl,g_item_speed_lv
    stx zL0
    ldx #>g_item_speed_lv
    stx zH0
    ldx #<$003B                     ; 6:B95B ld bc,0003bh                       채울 바이트 수 - 1. 4바이트 칸 15개
    stx zC0
    stz zB0
    bra z_b06_L_B8EA                ; 6:B95E jr b06_L_B8EA                      1로 채우고 돌아감

; z_P_KW7 = 원본 6:B96E
; [이식] 키워드 효과 코드의 시작.
;        원본 6:B96E~B970: ld a,(g_rest_bcd)
z_P_KW7:
    lda g_rest_bcd                  ; 6:B96E ld a,(g_rest_bcd)
    sed                             ; 6:B971 add a,010h                         BCD로 +10
    clc
    adc #$10
    cld
                                    ; 6:B973 daa                                십진 보정
    bcc r6_B974                     ; 6:B974 ret c                              100을 넘으면 저장하지 않음
    rts
r6_B974:
    sta g_rest_bcd                  ; 6:B975 ld (g_rest_bcd),a
    rts                             ; 6:B978 ret

; z_P_KW8 = 원본 6:B98A
; [이식] 키워드 효과 코드의 시작.
;        원본 6:B98A~B98C: ld hl,0000ch
z_P_KW8:
    ldx #<$000C                     ; 6:B98A ld hl,0000ch
    stx zL0
    stz zH0
    ldx zL0                         ; 6:B98D ld (g_next_state),hl               암호 화면이 끝날 때 g_state로 옮겨짐
    stx g_next_state
    ldx zH0
    stx g_next_state+1
    cla                             ; 6:B990 xor a
    sta g_scroll_delta              ; 6:B991 ld (g_scroll_delta),a              스크롤 이동량을 지움
    sta g_snd_save_lock             ; 6:B994 ld (g_snd_save_lock),a             일시정지 때 저장한 곡을 버림
    sta g_snd_saved0_id             ; 6:B997 ld (g_snd_saved0_id),a             저장된 채널 0~2도 비움
    sta g_snd_saved1_id             ; 6:B99A ld (g_snd_saved1_id),a             채널 1
    sta g_snd_saved2_id             ; 6:B99D ld (g_snd_saved2_id),a             채널 2
    lda #$14                        ; 6:B9A0 ld a,014h                          14h = 20개
    sta g_enemyA_sat_count          ; 6:B9A2 ld (g_enemyA_sat_count),a          객체 A에 줄 스프라이트 수. 엔딩 준비(뱅크 0 4633h)에서 다시 20h로 바뀜
    rts                             ; 6:B9A5 ret

; z_P_KW9 = 원본 6:B9AC
; [이식] 키워드 효과 코드의 시작.
;        원본 6:B9AC~B9AD: ld a,001h
z_P_KW9:
    lda #$01                        ; 6:B9AC ld a,001h
    sta g_cheat_C4D1                ; 6:B9AE ld (g_cheat_C4D1),a                피격 무효, 지도와 이동권을 매 틱 6으로 채움(뱅크 0 5C54h)
    ldx #<g_item_speed_lv           ; 6:B9B1 ld hl,g_item_speed_lv              아이템 01h의 칸부터
    stx zL0
    ldx #>g_item_speed_lv
    stx zH0
    ldx #<$00A7                     ; 6:B9B4 ld bc,000a7h                       채울 바이트 수 - 1. 4바이트 칸 42개
    stx zC0
    stz zB0
    lda #$03                        ; 6:B9B7 ld a,003h                          채울 값 = 3
    jmp z_b06_L_B8EC                ; 6:B9B9 jp b06_L_B8EC                      A를 유지한 채 채우기로

; z_P_KW10 = 원본 6:B9C7
; [이식] 키워드 효과 코드의 시작.
;        원본 6:B9C7~B9C8: ld a,006h
z_P_KW10:
    lda #$06                        ; 6:B9C7 ld a,006h
    sta g_area_map_uses             ; 6:B9C9 ld (g_area_map_uses),a             지역 지도 사용 횟수
    lda #$3F                        ; 6:B9CC ld a,03fh                          3Fh = 스테이지 1~6
    sta g_area_map_bits             ; 6:B9CE ld (g_area_map_bits),a             지역 지도를 얻은 스테이지 비트
    rts                             ; 6:B9D1 ret

; z_P_KW11 = 원본 6:B9E2
; [이식] 키워드 효과 코드의 시작.
;        원본 6:B9E2~B9E3: ld a,001h
z_P_KW11:
    lda #$01                        ; 6:B9E2 ld a,001h
    sta g_cheat_inf_rest            ; 6:B9E4 ld (g_cheat_inf_rest),a            잔기 유지
    rts                             ; 6:B9E7 ret

; z_P_KW12 = 원본 6:B9F1
; [이식] 키워드 효과 코드의 시작.
;        원본 6:B9F1~B9F2: ld a,003h
z_P_KW12:
    lda #$03                        ; 6:B9F1 ld a,003h
    sta g_shot_power                ; 6:B9F3 ld (g_shot_power),a                사격 단계
    sta g_cheat_autofire            ; 6:B9F6 ld (g_cheat_autofire),a            버튼을 누르고 있으면 8틱마다 발사
    jmp z_shot_power_apply          ; 6:B9F9 jp shot_power_apply                탄 수와 수명을 다시 정함. 단계 3은 표 밖의 06h, 00h를 읽음

; z_P_KW13 = 원본 6:BA0A
; [이식] 키워드 효과 코드의 시작.
;        원본 6:BA0A~BA0B: ld a,001h
z_P_KW13:
    lda #$01                        ; 6:BA0A ld a,001h
    sta g_cheat_invincible          ; 6:BA0C ld (g_cheat_invincible),a          피격 무효
    rts                             ; 6:BA0F ret

; z_P_KW14 = 원본 6:BA1C
; [이식] 키워드 효과 코드의 시작.
;        원본 6:BA1C~BA1D: ld a,006h
z_P_KW14:
    lda #$06                        ; 6:BA1C ld a,006h
    sta g_stage_map_count           ; 6:BA1E ld (g_stage_map_count),a           얻은 스테이지 지도의 수
    lda #$3F                        ; 6:BA21 ld a,03fh                          3Fh = 스테이지 1~6
    sta g_stage_map_bits            ; 6:BA23 ld (g_stage_map_bits),a            스테이지 지도를 얻은 스테이지 비트
    rts                             ; 6:BA26 ret

; z_P_KW15 = 원본 6:BA2E
; [이식] 키워드 효과 코드의 시작.
;        원본 6:BA2E~BA2F: ld a,003h
z_P_KW15:
    lda #$03                        ; 6:BA2E ld a,003h
    sta g_shot_power                ; 6:BA30 ld (g_shot_power),a                사격 단계
    jmp z_shot_power_apply          ; 6:BA33 jp shot_power_apply                탄 수와 수명을 다시 정함
z_L_432D:
    cla                             ; 0:432D xor a                              상태 0. return_to_boot_seq도 여기로 온다

; ---- set_state   원본 0:432E  (원본 파일 032Eh)
; 게임 상태를 A로 바꾼다. 단계 = 0, g_state_timer = 20h.
; 입력: A = 새 상태. 파괴: A(0이 됨), F. 새 처리기는 다음 틱에 불린다. 뱅크 1, 2, 3, 9에서도 부른다.
z_set_state:
    sta g_state                     ; 0:432E ld (g_state),a
    lda #$20                        ; 0:4331 ld a,020h                          기본 타이머 32틱
    sta g_state_timer               ; 0:4333 ld (g_state_timer),a
    bra z_L_4399                    ; 0:4336 jp L_4399                          단계를 0으로 하고 복귀
z_L_4399:
    cla                             ; 0:4399 xor a                              set_state도 여기로 와서 단계를 0으로 한다
    sta g_substate                  ; 0:439A ld (g_substate),a
    rmb0 zXP                        ; 0:439D ret
    rts

; ---- draw_text_run_scrolled   원본 0:4FC8  (원본 파일 0FC8h)
; 스크롤 좌표용 문자 반복부. 좌표를 직접 정한 호출자는 이곳으로 들어온다.
; 입력: HL = 문자열, D = x, E = y, C = 문자 마스크(FFh 그리기, 0 지우기)
; 제어 코드: FFh 끝, FEh 새 x,y, FDh 뒤의 두 바이트를 x, y에 더함.
; 데모 자막(뱅크 1), 엔딩 자막과 암호 화면(뱅크 6), 무기 구입 창(뱅크 9)이 바로 부른다.
z_draw_text_run_scrolled:
    lda (zHL0)                      ; 0:4FC8 ld a,(hl)                          다음 문자 또는 제어 코드
    inc zL0                         ; 0:4FC9 inc hl
    bne m0_4FC9
    inc zH0
m0_4FC9:
    sta zB0                         ; 0:4FCA ld b,a                             제어 코드 검사용 복사본
    inc zB0                         ; 0:4FCB inc b                              FFh 검사
    bne r0_4FCC                     ; 0:4FCC ret z                              FFh = 끝
    rmb0 zXP
    rts
r0_4FCC:
    inc zB0                         ; 0:4FCD inc b                              FEh 검사
    bne *+5                         ; 0:4FCE jr z,draw_text_list_scrolled       FEh = 새 좌표부터 다시 (마스크는 FFh가 됨)
    jmp z_draw_text_list_scrolled
    inc zB0                         ; 0:4FD0 inc b                              FDh 검사
    beq z_L_4FDD                    ; 0:4FD1 jr z,L_4FDD                        FDh = 상대 이동
    and zC0                         ; 0:4FD3 and c                              마스크 적용: 지우기면 0
    jsr z_draw_char_scrolled        ; 0:4FD4 call draw_char_scrolled            스크롤을 더해 한 글자 그리기
    lda zD0                         ; 0:4FD7 ld a,d
    clc                             ; 0:4FD8 add a,008h                         다음 글자 칸 (x += 8)
    adc #$08
    sta zD0                         ; 0:4FDA ld d,a
    bra z_draw_text_run_scrolled    ; 0:4FDB jr draw_text_run_scrolled          다음 문자로

; 제어 코드 FDh: 뒤따르는 dx, dy를 현재 좌표에 더한다. 8비트로 더하므로 음수 이동도 된다.
z_L_4FDD:
    lda (zHL0)                      ; 0:4FDD ld a,(hl)                          가로 이동량 dx
    clc                             ; 0:4FDE add a,d                            x에 dx를 더함
    adc zD0
    sta zD0                         ; 0:4FDF ld d,a
    inc zL0                         ; 0:4FE0 inc hl
    bne m0_4FE0
    inc zH0
m0_4FE0:
    lda (zHL0)                      ; 0:4FE1 ld a,(hl)                          세로 이동량 dy
    clc                             ; 0:4FE2 add a,e                            y에 dy를 더함
    adc zE0
    sta zE0                         ; 0:4FE3 ld e,a
    inc zL0                         ; 0:4FE4 inc hl
    bne m0_4FE4
    inc zH0
m0_4FE4:
    bra z_draw_text_run_scrolled    ; 0:4FE5 jr draw_text_run_scrolled          옮긴 좌표에서 이어서 처리

; ---- obj_b_list_terminate   원본 1:61CD  (원본 파일 21CDh)
; 파트나 충돌 상자 목록의 다음 자리에 0을 써서 목록을 끝낸다.
; 입력: HL = 끝낼 자리. 파괴: A, F. 호출: 뱅크 2·3·6의 objB_init_xx
z_obj_b_list_terminate:
    cla                             ; 1:61CD xor a
    sta (zHL0)                      ; 1:61CE ld (hl),a                          종류나 플래그가 0이면 목록의 끝
    rts                             ; 1:61CF ret

; ---- ring_fill_tile_rect   원본 1:631A  (원본 파일 231Ah)
; 지도 링 버퍼의 직사각형을 한 가지 타일로 채운다. VRAM은 바꾸지 않는다.
; 입력: A = 타일 번호, D/E = 화면 X/Y, B = 가로 타일 수, C = 세로 타일 수. 파괴: A, BC, DE, HL, AF'
; 세로는 링 끝에서 처음으로 돌지만 가로는 돌지 않는다. 오른쪽 끝을 넘으면 다음 행에 쓴다.
; 호출: obj_b_part_fill_ring, 뱅크 2 objB_door_clear_terrain(열린 문의 지형 제거)
z_ring_fill_tile_rect_x:
    sta zA2                         ; 1:631A ex af,af'                          타일 번호 보관
    jsr z_screen_to_ring_addr_x     ; 1:631B call screen_to_ring_addr           HL = 왼쪽 위 칸의 링 버퍼 주소
    lda zB1                         ; 1:631E ld a,b                             가로 수는 AF'에, 타일 번호는 A에 둔다
    ldx zA2                         ; 1:631F ex af,af'
    sta zA2
    txa
z_L_6320_x:
    ldx zA2                         ; 1:6320 ex af,af'                          행마다 가로 수를 꺼내
    sta zA2
    txa
    sta zB1                         ; 1:6321 ld b,a                             B에 다시 넣는다
    ldx zA2                         ; 1:6322 ex af,af'                          A = 타일 번호
    sta zA2
    txa
    ldx zH1                         ; 1:6323 push hl                            행의 첫 칸 보관
    phx
    ldx zL1
    phx
z_L_6324_x:
    sta (zHL1)                      ; 1:6324 ld (hl),a                          한 칸 채우기
    inc zL1                         ; 1:6325 inc hl
    bne m1_6325
    inc zH1
m1_6325:
    dec zB1                         ; 1:6326 djnz L_6324                        가로 수만큼 반복
    bne z_L_6324_x
    plx                             ; 1:6328 pop hl
    stx zL1
    plx
    stx zH1
    ldx #<$0020                     ; 1:6329 ld de,00020h                       링 버퍼 한 행 = 32칸
    stx zE1
    stz zD1
    clc                             ; 1:632C add hl,de
    sax
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
    sax
    rmb2 zH1                        ; 1:632D res 2,h                            E400h를 넘으면 E000h 쪽으로 되돌린다
    dec zC1                         ; 1:632F dec c                              남은 행 수
    bne z_L_6320_x                  ; 1:6330 jr nz,L_6320
    smb0 zXP                        ; 1:6332 ret
    rts
